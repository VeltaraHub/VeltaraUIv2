-- Luau | Developer.luau | Window customization and control lifecycle
do
local function option(win,field,value,allowed)
	assert(table.find(allowed,value),"Unsupported "..field)
	if win[field]~=value then win[field]=value win:_changed() win:_queue() end
end
function Window:SetSliderStyle(v) option(self,"SliderStyle",v,{"Classic","Fill","Center","Ticks","Minimal"}) end
function Window:SetMinimizeMode(v)
	option(self,"MinimizeMode",v,{"Gem","Widget","Bar","Logo"})
	if not self.Flying and self.Rest then self:_gem() end
end
function Window:SetDensity(v)
	option(self,"Density",v,{"Compact","Comfortable","Spacious"})
	self.RowHeight=({Compact=34,Comfortable=40,Spacious=48})[v]
end
function Window:SetCornerStyle(v) option(self,"CornerStyle",v,{"Sharp","Soft","Rounded"}) end
function Window:SetAnimationPreset(v)
	local speed=({Instant=1,Snappy=1.4,Smooth=1,Relaxed=.75})[v]
	assert(speed,"Unknown motion preset")
	self.ReduceMotion=v=="Instant"
	self:SetAnimationSpeed(speed)
end
function Window:GetControl(flag) return self.Flags[flag] end
function Window:GetValues()
	local out={}
	for flag,c in self.Flags do out[flag]=c:Get() end
	return out
end
function Window:Batch(fn)
	if self.BatchRows then return fn(self) end
	self.BatchRows={}
	local ok,res=pcall(fn,self)
	local rows=self.BatchRows
	self.BatchRows=nil
	local reflow=self.Reflow
	self.Reflow=nil
	for c in rows do if not c.Destroyed then c:_refresh() end end
	self.Reflow=reflow
	if reflow then reflow(true) end
	if self.BatchDraw then self.BatchDraw=nil self:_queue() end
	if not ok then error(res,2) end
	return res
end
function Window:SetValues(values,silent)
	self:Batch(function()
		for flag,v in values do
			local c=self.Flags[flag]
			if c then c:Set(v,silent) end
		end
	end)
end
function Window:_remember(c)
	if self.Restoring or self.Applying or self.Undoing or c.Options.Save==false or c.Destroyed or c.Kind=="Textbox" and not c.Options.Save then return end
	local stack=self.UndoStack
	local now=os.clock()
	local prev=stack[#stack]
	if prev and prev.Control==c and now-prev.At<.4 and (c.Kind=="Slider" or c.Kind=="RangeSlider") then
		prev.At=now
		return
	end
	table.insert(stack,{Control=c,Value=c:Get(),Alpha=c.Alpha,Modifiers=c.Modifiers,At=now})
	if #stack>32 then table.remove(stack,1) end
end
function Window:Undo()
	while #self.UndoStack>0 do
		local prev=table.remove(self.UndoStack)
		local c=prev.Control
		if not c.Destroyed then
			self.Undoing=true
			local ok,changed=pcall(c.Set,c,prev.Value,false,prev.Alpha,prev.Modifiers)
			self.Undoing=false
			if ok and changed then return true end
		end
	end
	return false
end
function Control:Reset(silent)
	if self.Initial~=nil or self.Options.AllowNull then
		if self.Kind=="Toggle" then self.Key=self.InitialKey end
		self.Modifiers=self.InitialModifiers or ""
		local result=self:Set(self.Initial,silent,self.InitialAlpha,self.InitialModifiers)
		if self.Kind=="Toggle" or self.Kind=="Keybind" then self:_refresh() self.Window:_changed() end
		return result
	end
end
local function reset(group,silent)
	group.Window:Batch(function()
		for _,child in group.Children do
			if not child.Kind or child.Initial~=nil or child.Options.AllowNull then child:Reset(silent) end
		end
	end)
end
Window.Reset=reset
Section.Reset=reset
Page.Reset=reset
Tab.Reset=reset
function Page:SetBadge(text)
	self.Options.Badge=text
	self.Window.Revision=(self.Window.Revision or 0)+1
	self.Window:_queue()
end
function Section:SetVisible(v)
	self.Hidden=not v
	if self.Card then self.Card.Visible=not self.Hidden end
	local win=self.Window
	if self.Hidden and win.Open and win.Open.Parent==self then win:_dismiss() end
	if win.Reflow then win.Reflow() end
end
local function release(c)
	if c.Kind=="Keybind" and c.Options.Mode=="Hold" and c.Active then c:_press(false) end
end
function Control:SetDisabled(v)
	if v then release(self) end
	self.Disabled=v==true
	if self.Disabled and self.Window.Open==self then self.Window:_dismiss() end
	self:_refresh()
end
function Control:SetLoading(v)
	if v then release(self) end
	self.Loading=v==true
	if self.Loading and self.Window.Open==self then self.Window:_dismiss() end
	self:_refresh()
end
function Control:SetError(text)
	self.Error=if text and text~="" then tostring(text) else nil
	self:_refresh()
end
local function bind(target,source,apply)
	if type(source)=="string" then source=target.Window:GetControl(source) end
	assert(source and source~=target and source.Window==target.Window and not source.Destroyed,"Invalid dependency")
	source.Dependents=source.Dependents or {}
	target.Subscriptions=target.Subscriptions or {}
	local busy=false
	local function update(v)
		if busy or target.Destroyed then return end
		busy=true
		safeCall(apply,v)
		busy=false
	end
	source.Dependents[update]=true
	local handle={}
	function handle:Disconnect()
		source.Dependents[update]=nil
		target.Subscriptions[self]=nil
	end
	target.Subscriptions[handle]=true
	update(source:Get())
	return handle
end
function Control:VisibleWhen(source,expected)
	if expected==nil then expected=true end
	return bind(self,source,function(value)
		self:SetVisible(if type(expected)=="function" then expected(value) else value==expected)
	end)
end
Section.VisibleWhen=Control.VisibleWhen
function Control:BindTo(source,transform)
	return bind(self,source,function(v) self:Set(if transform then transform(v) else v) end)
end
function Control:Destroy()
	if self.Destroyed then return end
	local w=self.Window
	if w.Open==self then w:_dismiss() end
	if w.Binding==self then w.Binding=nil end
	release(self)
	self.Destroyed=true
	if self.Options.Flag and w.Flags[self.Options.Flag]==self then w.Flags[self.Options.Flag]=nil end
	for _,list in {self.Parent.Children,w.Shortcuts} do
		local i=table.find(list,self)
		if i then table.remove(list,i) end
	end
	for handle in table.clone(self.Listeners) do handle:Disconnect() end
	for handle in table.clone(self.Subscriptions or {}) do handle:Disconnect() end
	if self.Dependents then table.clear(self.Dependents) end
	for i=#w.UndoStack,1,-1 do if w.UndoStack[i].Control==self then table.remove(w.UndoStack,i) end end
	self.Paint=nil self.UpdateTitle=nil self.RefreshRow=nil self.Slot=nil self.Anchor=nil
	w.Revision=(w.Revision or 0)+1
	w:_queue()
	w:_changed()
end
end
