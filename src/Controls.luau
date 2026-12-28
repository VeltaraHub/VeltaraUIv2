-- Luau | Controls.luau | Roblox client | Control state and API adapters
function Control:_refresh()
	if self.RefreshRow then self.RefreshRow() end
end
function Control:Get()
	return if type(self.Value)=="table" and self.Kind=="MultiDropdown" then table.clone(self.Value) else self.Value
end
function Control:OnChanged(callback)
	assert(type(callback)=="function","Expected callback")
	local listeners=self.Listeners
	local connection={Connected=true}
	listeners[connection]=callback
	function connection:Disconnect()
		self.Connected=false
		listeners[self]=nil
	end
	return connection
end
function Control:_emit(...)
	for connection,fn in table.clone(self.Listeners) do
		if connection.Connected then task.spawn(safeCall,fn,...) end
	end
end
local function finiteNumber(value)
	local n=tonumber(value)
	return n~=nil and math.abs(n)<math.huge
end
local function sameSelection(a,b)
	if #a~=#b then return false end
	for i,v in a do if v~=b[i] then return false end end
	return true
end
function Control:Set(v,silent,alpha)
	local o,k=self.Options,self.Kind
	if k=="Label" then return self:SetText(v)
	elseif k=="Paragraph" then return self:SetContent(v)
	elseif k=="Slider" or k=="Progress" then
		if not finiteNumber(v) then return false end
		v=tonumber(v)
		if k=="Slider" then v=o.Min+math.round((v-o.Min)/o.Step)*o.Step end
		v=math.clamp(v,o.Min,o.Max)
	elseif k=="Textbox" then
		v=tostring(v or "")
		if o.Numeric and v~="" and not finiteNumber(v) then return false end
	elseif k=="MultiDropdown" then
		assert(type(v)=="table","Expected a list of choices")
		if sameSelection(self.Value,v) then return false end
		v=table.clone(v)
	elseif k=="Dropdown" or k=="Segmented" then
		assert((v==nil and (o.AllowNull or #o.Items==0)) or table.find(o.Items,v),"Unknown dropdown item")
	elseif k=="ColorPicker" then
		alpha=math.clamp(alpha or self.Alpha,0,1)
	elseif k=="Keybind" and type(v)=="string" then
		v=Enum.KeyCode[v]
	end
	if self.Value==v and (k~="ColorPicker" or self.Alpha==alpha) then return false end
	if k=="ColorPicker" then self.Alpha=alpha end
	if k=="Keybind" and o.Mode=="Hold" and self.Active then self:_press(false) end
	self.Value=v
	if o.Save~=false and (k~="Textbox" or o.Save==true) then self.Window:_changed() end
	if self.Paint then self.Paint() elseif self.Window.Displayed==self.Parent.Parent then self:_refresh() end
	if not silent then
		local function notify(...)
			if o.Callback and not (k=="Keybind" and o.Mode) then task.spawn(safeCall,o.Callback,...) end
			if o.ChangedCallback then task.spawn(safeCall,o.ChangedCallback,...) end
			self:_emit(...)
		end
		if k=="ColorPicker" and o.AllowAlpha then notify(v,alpha) else notify(self:Get()) end
	end
	return true
end
Control.SetValue=Control.Set
Control.GetValue=Control.Get
function Control:GetAlpha() return self.Alpha end
function Control:SetAlpha(value,silent) return self:Set(self.Value,silent,value) end
function Control:SetKeybind(key)
	assert(self.Kind=="Toggle" and (key==nil or (typeof(key)=="EnumItem" and key.EnumType==Enum.KeyCode)),"Expected a toggle and a KeyCode")
	if key and (key==self.Window.Options.ToggleKey or self.Options.Keybind==false) then return false end
	self.Key=key
	if self.Options.Save~=false then self.Window:_changed() end
	self:_refresh()
	return true
end
function Control:GetKeybind() return self.Key end
function Control:GetState()
	return if self.Kind=="Keybind" then self.Active==true else self.Value
end
function Control:_press(down)
	local o=self.Options
	if self.Locked or self.Window.Dead then return end
	if down and o.OnPressed then task.spawn(safeCall,o.OnPressed) end
	if o.Mode=="Always" or (not down and o.Mode~="Hold") then return end
	local active=if o.Mode=="Hold" then down else not self.Active
	if self.Active==active then return end
	self.Active=active
	if o.Mode and o.Callback then task.spawn(safeCall,o.Callback,active,self.Value) end
end
function Control:Toggle(silent)
	if self.Kind~="Toggle" or self.Locked then return false end
	return self:Set(not self.Value,silent)
end
function Control:Fire(...)
	if self.Kind~="Button" or self.Locked or self.Window.Dead then return false end
	if self.Options.Callback then task.spawn(safeCall,self.Options.Callback,...) end
	self:_emit(...)
	return true
end
function Control:SetVisible(v)
	if not v then
		if self.Window.Open==self then self.Window:_dismiss() end
		if self.Window.Binding==self then self.Window.Binding=nil end
	end
	self.Hidden=not v
	self:_refresh()
end
function Control:SetLocked(v,reason)
	if v and self.Kind=="Keybind" and self.Options.Mode=="Hold" and self.Active then self:_press(false) end
	if v and self.Window.Open==self then self.Window:_dismiss() end
	self.Locked=v==true
	self.Options.LockReason=reason
	if v and self.Window.Binding==self then self.Window.Binding=nil end
	self:_refresh()
end
function Control:SetTitle(text)
	self.Options.Title=tostring(text or "")
	if self.UpdateTitle and self.UpdateTitle(self.Options.Title) then return end
	self:_refresh()
end
function Control:SetText(text)
	if self.Kind=="Badge" then return self:Set(text) end
	self:SetTitle(text)
end
function Control:SetDescription(text)
	self.Options.Description=text
	self:_refresh()
end
function Control:SetContent(text)
	self.Options.Content=tostring(text or "")
	self:_refresh()
end
function Control:SetColor(color)
	self.Options.Color=color
	self:_refresh()
end
function Control:Refresh(items,clear)
	assert(type(items)=="table","Expected a list")
	local o=self.Options
	local function filter(value)
		if self.Kind=="MultiDropdown" then
			local result={}
			if not clear then
				for _,item in value do if table.find(items,item) then table.insert(result,item) end end
			end
			return result
		end
		if not clear and value~=nil and table.find(items,value) then return value end
		return if o.AllowNull then nil else items[1]
	end
	o.Items=table.clone(items)
	self.Initial=filter(self.Initial)
	local win=self.Window
	local open=win.Open==self
	if self.Kind=="Segmented" then self:_refresh() end
	if open then win:_dismiss() end
	if not self:Set(filter(self.Value)) then
		if self.Paint then self.Paint() else win:_queue() end
	end
	if open and self.Anchor and self.Anchor.Parent then win:_dropdown(self,self.Anchor) end
end
local function create(section,kind,options)
	local o=if type(options)=="string" then {Title=options} else table.clone(options or {})
	o.Title=o.Title or o.Name or (kind=="Label" and o.Text or nil)
	o.Description=o.Description or o.Subtitle or o.SubTitle
	o.ChangedCallback=o.ChangedCallback or o.OnChanged
	if o.Default==nil then o.Default=o.CurrentValue end
	if kind=="Dropdown" and (o.Multi==true or o.MultipleOptions==true) then kind="MultiDropdown" end
	if kind=="Slider" or kind=="Progress" then
		local range=o.Range or {}
		o.Min=o.Min or range[1] or 0
		o.Max=o.Max or range[2] or 100
		o.Step=o.Step or o.Increment or 1
		o.Suffix=o.Suffix or o.SuffixName
		assert(o.Max>o.Min and o.Step>0,"Invalid slider bounds")
	elseif kind=="Dropdown" or kind=="MultiDropdown" or kind=="Segmented" then
		o.Items=table.clone(o.Items or o.Values or o.Options or {})
		if o.Default==nil then o.Default=o.CurrentOption end
		if kind=="MultiDropdown" then
			if o.Default~=nil and type(o.Default)~="table" then o.Default={o.Default} end
			if o.Default then o.Default=table.clone(o.Default) end
		elseif type(o.Default)=="table" then o.Default=o.Default[1] end
	elseif kind=="Textbox" then
		o.Placeholder=o.Placeholder or o.PlaceholderText
		if o.Default~=nil then o.Default=tostring(o.Default) end
		if o.Numeric and o.Default~="" and not finiteNumber(o.Default) then o.Default="" end
	elseif kind=="Keybind" then
		o.Default=o.Default or o.CurrentKeybind or o.CurrentBind
		if type(o.Default)=="string" then o.Default=Enum.KeyCode[o.Default] end
		if o.HoldToInteract then o.Mode="Hold" end
		if o.Mode then assert(o.Mode=="Hold" or o.Mode=="Toggle" or o.Mode=="Always","Unknown keybind mode") end
	elseif kind=="ColorPicker" then
		o.Default=o.Default or o.Color
	elseif kind=="Paragraph" then
		o.Content=o.Content or o.Text or o.Description
	end
	if kind=="Progress" or kind=="Badge" then
		o.Save=false
		if o.Default==nil then o.Default=o.Value end
	end
	local t=add(section,section.Children,Control,o)
	t.Kind=kind
	if kind=="Toggle" or kind=="Keybind" then table.insert(t.Window.Shortcuts,t) end
	t.ConfigTitle=o.Title or ""
	t.Listeners={}
	t.Locked=o.Locked==true
	t.Hidden=o.Visible==false
	local defaults={Toggle=false,Slider=o.Min,Dropdown=if o.AllowNull then nil else o.Items and o.Items[1],MultiDropdown={},Textbox="",ColorPicker=blue,Keybind=Enum.KeyCode.Unknown,Progress=o.Min,Badge=o.Text or "",Segmented=o.Items and o.Items[1]}
	t.Value=if o.Default~=nil then o.Default else defaults[kind]
	t.Initial=t:Get()
	if kind=="ColorPicker" then
		t.Alpha=math.clamp(o.Alpha or (1-(o.Transparency or 0)),0,1)
		t.InitialAlpha=t.Alpha
	elseif kind=="Toggle" and typeof(o.Keybind)=="EnumItem" then t.Key=o.Keybind
	elseif kind=="Keybind" then
		t.Active=o.Mode=="Always"
		if t.Active and o.Callback then task.defer(function()
			if not t.Window.Dead and not t.Locked then task.spawn(safeCall,o.Callback,true,t.Value) end
		end) end
	end
	return t
end
for _,kind in {"Toggle","Slider","Dropdown","MultiDropdown","Textbox","Keybind","ColorPicker","Button","Label","Paragraph","Divider","Image","Badge","Progress","Segmented"} do
	local method=function(self,o) return create(self,kind,o) end
	Section["Create"..kind]=method
	Section["Add"..kind]=method
end
for alias,kind in {Input="Textbox",TextBox="Textbox",ProgressBar="Progress",StatusBadge="Badge",SegmentedControl="Segmented"} do
	Section["Create"..alias]=Section["Create"..kind]
	Section["Add"..alias]=Section["Add"..kind]
end
