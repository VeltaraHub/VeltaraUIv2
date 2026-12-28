-- Luau | Bindings.luau | Roblox client | Keyboard, pointer and touch shortcuts
do
local function modName(key)
	local n=key and key.Name or ""
	if n=="LeftControl" or n=="RightControl" then return "Ctrl" end
	if n=="LeftAlt" or n=="RightAlt" then return "Alt" end
	if n=="LeftShift" or n=="RightShift" then return "Shift" end
end
local function formatMods(set)
	local out={}
	for _,m in {"Ctrl","Alt","Shift"} do if set[m] then table.insert(out,m) end end
	return table.concat(out,"+")
end
local function held(key)
	return formatMods({
		Ctrl=modName(key)~="Ctrl" and (Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl)),
		Alt=modName(key)~="Alt" and (Input:IsKeyDown(Enum.KeyCode.LeftAlt) or Input:IsKeyDown(Enum.KeyCode.RightAlt)),
		Shift=modName(key)~="Shift" and (Input:IsKeyDown(Enum.KeyCode.LeftShift) or Input:IsKeyDown(Enum.KeyCode.RightShift)),
	})
end
local function isMouse(key)
	return key==Enum.UserInputType.MouseButton1 or key==Enum.UserInputType.MouseButton2 or key==Enum.UserInputType.MouseButton3
end
function Veltara.ParseBinding(value,mods)
	if value==nil or value=="" then return nil,"" end
	local flags={}
	local key=value
	if type(value)=="string" then
		local prefix,last=value:match("^(.*)%+([^+]+)$")
		if prefix then mods=prefix end
		local name=(last or value):gsub("%s","")
		if #name==1 then name=string.upper(name) end
		local mouse=name:match("^M([123])$") or name:match("^MouseButton([123])$")
		local ok,parsed=pcall(function()
			return if mouse then Enum.UserInputType["MouseButton"..mouse] else Enum.KeyCode[name]
		end)
		if not ok or not parsed then return nil,nil,"Invalid key" end
		key=parsed
	end
	if not isMouse(key) and not (typeof(key)=="EnumItem" and key.EnumType==Enum.KeyCode) and not (type(key)=="table" and key.Name) then
		return nil,nil,"Invalid key"
	end
	if mods~=nil and type(mods)~="string" then return nil,nil,"Invalid modifier" end
	for part in (mods or ""):gmatch("[^+%s]+") do
		local flag=({ctrl="Ctrl",control="Ctrl",alt="Alt",shift="Shift"})[part:lower()]
		if not flag or flag==modName(key) then return nil,nil,"Invalid modifier" end
		flags[flag]=true
	end
	return key,formatMods(flags)
end
local function keyOfControl(win,c)
	if c==win then return win.Options.ToggleKey end
	return if c.Kind=="Keybind" then c.Value else c.Key
end
local function bindingText(key,mods)
	if not key or key==Enum.KeyCode.Unknown then return "Unbound" end
	local name=key.Name:gsub("^MouseButton","M"):gsub("^LeftShift$","LShift"):gsub("^RightShift$","RShift")
	return if mods and mods~="" then mods.."+"..name else name
end
local function all(win)
	local entries={win}
	for _,c in win.Shortcuts do
		if not c.Destroyed and (c.Kind=="Keybind" or c.Options.Keybind~=false) then table.insert(entries,c) end
	end
	return entries
end
local function title(win,c)
	if c==win then return "Window" end
	return c.Options.Title or c.Kind
end
function Window:GetBindingLabel(c)
	c=c or self
	return bindingText(keyOfControl(self,c),c.Modifiers)
end
Window.ShortcutText=Window.GetBindingLabel
function Window:GetBindingConflicts()
	local seen={["Ctrl+K"]="Search"}
	local conflicts={}
	for _,c in all(self) do
		local id=self:GetBindingLabel(c)
		if id~="Unbound" then
			if seen[id] then table.insert(conflicts,{Shortcut=id,First=seen[id],Second=c}) end
			seen[id]=c
		end
	end
	return conflicts
end
local function assign(win,c,key,mods)
	local old=keyOfControl(win,c)
	if c==win then
		win.Options.ToggleKey=key
	elseif c.Kind=="Keybind" then
		if c.Options.Mode=="Hold" and c.Active then c:_press(false) end
		c.Value=key or Enum.KeyCode.Unknown
	else
		c.Key=key
	end
	local changed=old~=keyOfControl(win,c) or (c.Modifiers or "")~=mods
	c.Modifiers=mods
	if c~=win then
		c:_refresh()
		if changed and c.Kind=="Keybind" then
			if not c.Options.Mode and c.Options.Callback then task.spawn(safeCall,c.Options.Callback,c.Value,mods) end
			if c.Options.ChangedCallback then task.spawn(safeCall,c.Options.ChangedCallback,c.Value,mods) end
			c:_emit(c.Value,mods)
		end
	end
	if changed and (c==win or c.Options.Save~=false) then win:_changed() end
end
function Window:SetBinding(c,spec,mods)
	if self.Dead or not c or c.Window~=self or c.Destroyed or (c~=self and c.Kind~="Keybind" and (c.Kind~="Toggle" or c.Options.Keybind==false)) then
		return false,"Not bindable"
	end
	local key,m,err=Veltara.ParseBinding(spec,mods)
	if err then return false,err end
	if key==Enum.KeyCode.Unknown then key=nil m="" end
	if key then
		local id=bindingText(key,m)
		if id=="Ctrl+K" then return false,"Ctrl+K opens search" end
		for _,other in all(self) do
			if other~=c and self:GetBindingLabel(other)==id then return false,id.." in use by "..title(self,other) end
		end
	end
	assign(self,c,key,m)
	self:_syncBindings()
	return true
end
Window.BindShortcut=Window.SetBinding
function Window:ResetBindings()
	for _,c in all(self) do
		local key=if c==self then self.InitialToggleKey elseif c.Kind=="Keybind" then c.Initial else c.InitialKey
		assign(self,c,key,c.InitialModifiers or "")
	end
	self:_syncBindings()
end
function Window:_syncBindings()
	if self.KeyList then self.KeyList:Destroy() self.KeyList=nil end
	if not self.Options.KeybindList or self.Dead or self.Settings or self.Modal or self.Main.Size.X.Offset<250 then return end
	local w=210
	local maxH=math.min(210,self.Main.Size.Y.Offset-86)
	if maxH<65 then return end
	local list=box(self.Main,self.Main.Size.X.Offset-w-10,61,w,maxH,surface,9)
	list.Name="KeybindList"
	list.ZIndex=4
	self.KeyList=list
	outline(list)
	label(list,"Shortcuts",10,1,w-48,30,ink,13,true)
	chip(list,"×",w-32,1,30,29,false,self.Accent,function() self:SetKeybindList(false) end)
	local body=scroll(list)
	local y=0
	for _,c in all(self) do
		local text=self:GetBindingLabel(c)
		if text=="Unbound" then continue end
		label(body,title(self,c),8,y,92,26,dim,12)
		local value=label(body,text,100,y,94,26,ink,12,true)
		value.TextXAlignment=Enum.TextXAlignment.Right
		y+=26
	end
	if y==0 then label(body,"No shortcuts",8,0,180,26,dim,12) y=26 end
	local h=math.min(y,maxH-38)
	place(body,2,31,w-4,h)
	body.CanvasSize=px(0,y)
	list.Size=px(w,h+38)
end
function Window:SetKeybindList(visible)
	self.Options.KeybindList=visible==true
	self:_syncBindings()
end
function Window:OpenKeybinds(target)
	self.Binding=nil
	local pane,w,h=self:_float(nil,416,442,"Shortcuts")
	local veil=self.Floating
	local filter=inputBox(pane,"Filter","Find a shortcut",12,40,w-24,32)
	local line1=label(pane,"",14,75,w-28,32,dim,12,false,false,true)
	local list=scroll(pane)
	list.Name="Shortcuts"
	place(list,8,109,w-16,h-164)
	local capture=target
	local refresh
	local function commit(spec,mods)
		if not capture then return end
		local ok,err=self:SetBinding(capture,spec,mods)
		if ok then capture=nil end
		refresh(err)
	end
	local function closeCapture()
		capture=nil
		refresh()
	end
	self.ManagerKey=function(key,mods)
		if self.Floating~=veil or not capture then return false end
		if key==Enum.KeyCode.Escape then closeCapture()
		elseif key==Enum.KeyCode.Backspace then commit(nil)
		else commit(key,mods) end
		return true
	end
	local handler=self.ManagerKey
	veil.Destroying:Once(function()
		if self.ManagerKey==handler then self.ManagerKey=nil end
	end)
	local reset=false
	refresh=function(message)
		if self.Floating~=veil then return end
		local old=list.CanvasPosition.Y
		list:ClearAllChildren()
		local count=#self:GetBindingConflicts()
		line1.TextColor3=if message or count>0 then (if bg.R>.5 then rgb(150,60,30) else rgb(255,167,126)) else dim
		line1.Text=message or (if capture then "Press a key · Esc cancels · Backspace clears" elseif count>0 then count.." conflicting shortcuts" else "Tap an action to run it or a key to change it.")
		local y=0
		local q=filter.Text:lower()
		for _,c in all(self) do
			local name=title(self,c)
			local text=self:GetBindingLabel(c)
			if not (name.." "..text):lower():find(q,1,true) then continue end
			local isHold=c.Kind=="Keybind" and c.Options.Mode=="Hold"
			local b=box(list,2,y,w-24,44,if capture==c then panel:Lerp(self.Accent,.14) else panel,7)
			local tw=math.max(46,w-182)
			local run=box(b,0,0,tw,44,nil,nil,function()
				if isHold or capture or c.Locked or c.Destroyed or c.Disabled or c.Loading then return end
				if c==self then self:_dismiss() self:Minimize()
				elseif c.Kind=="Toggle" then c:Toggle()
				else c:_press(true) end
			end)
			label(run,name,8,1,tw-10,23,ink,12,true)
			label(run,if c==self then "Minimize" else c.Options.Mode or (if c.Kind=="Toggle" then "Toggle" else "Press"),8,22,tw-10,18,dim,11)
			if isHold then
				local finger
				local function release()
					if finger then finger=nil c:_press(false) end
				end
				run.InputBegan:Connect(function(i)
					if pointer(i) and not capture and not c.Disabled and not c.Loading and not c.Destroyed then finger=i c:_press(true) end
				end)
				run.InputEnded:Connect(function(i) if finger==i then release() end end)
				run.Destroying:Connect(release)
			end
			chip(b,if capture==c then "Press key" else text,tw+2,5,112,34,capture==c,self.Accent,function()
				capture=if capture==c then nil else c
				refresh()
			end)
			chip(b,"×",w-61,5,32,34,false,self.Accent,function() capture=c commit(nil) end)
			y+=48
			if capture==c then
				for i=1,3 do
					chip(list,"Mouse "..i,2+(i-1)*(w-20)/3,y,(w-30)/3,32,false,self.Accent,function()
						commit(Enum.UserInputType["MouseButton"..i],held(nil))
					end)
				end
				y+=38
			end
		end
		if y==0 then label(list,"No matches",0,0,w-24,36,dim,13,false,true) end
		resizeCanvas(list,w-16,y,list.Size.Y.Offset,old)
	end
	filter:GetPropertyChangedSignal("Text"):Connect(function() capture=nil refresh() end)
	local half=(w-30)/2
	local listButton
	listButton=chip(pane,if self.Options.KeybindList then "Hide list" else "Show list",12,h-44,half,34,false,self.Accent,function()
		self:SetKeybindList(not self.Options.KeybindList)
		listButton.TextLabel.Text=if self.Options.KeybindList then "Hide list" else "Show list"
	end)
	local resetButton
	resetButton=chip(pane,"Reset all",18+half,h-44,half,34,false,self.Accent,function()
		if not reset then reset=true resetButton.TextLabel.Text="Confirm reset" return end
		reset=false resetButton.TextLabel.Text="Reset all"
		capture=nil self:ResetBindings() refresh()
	end)
	refresh()
	if target then
		local index=table.find(all(self),target)
		if index then list.CanvasPosition=Vector2.new(0,math.max(0,(index-1)*48-12)) end
	end
	return pane
end
function Window:CaptureKey(c) return self:OpenKeybinds(c or self) end
function Control:CaptureKey() return self.Window:CaptureKey(self) end

function Window:_bindInput(connect)
	self.InitialToggleKey=self.Options.ToggleKey
	self.InitialModifiers=self.Modifiers or ""
	local pending
	local function process(key,mods,processed)
		if self.Floating then
			if self.ManagerKey and self.ManagerKey(key,mods) then return end
			if key==Enum.KeyCode.Escape then self:_dismiss() end
			return
		end
		if self.Binding then
			local c=self.Binding
			self.Binding=nil
			if key~=Enum.KeyCode.Escape then
				local ok,msg=self:SetBinding(c,if key==Enum.KeyCode.Backspace then nil else key,mods)
				if not ok then self:Notify({Type="Warning",Title=msg}) end
			end
			self:_queue()
			return
		end
		if processed then return end
		if not self.Minimized and key==Enum.KeyCode.K and mods=="Ctrl" then self:OpenSearch() return end
		if key==self.Options.ToggleKey and mods==(self.Modifiers or "") then self:Minimize(not self.Minimized) return end
		for _,c in self.Shortcuts do
			if c.Destroyed or c.Locked or c.Disabled or c.Loading then continue end
			if key==keyOfControl(self,c) and mods==(c.Modifiers or "") then
				if c.Kind=="Keybind" then c:_press(true) else c:Toggle() end
			end
		end
	end
	local function getKey(i)
		if i.UserInputType==Enum.UserInputType.Keyboard and i.KeyCode~=Enum.KeyCode.Unknown then return i.KeyCode end
		if isMouse(i.UserInputType) then return i.UserInputType end
	end
	if Input.WindowFocusReleased then
		connect(Input.WindowFocusReleased,function()
			pending=nil
			for _,c in self.Shortcuts do if c.Kind=="Keybind" and c.Options.Mode=="Hold" then c:_press(false) end end
		end)
	end
	connect(Input.InputBegan,function(i,processed)
		local key=getKey(i)
		if not key or self.Restoring or self.Dead then return end
		pending=nil
		local focused=Input:GetFocusedTextBox()
		if focused and key~=Enum.KeyCode.Escape then
			if focused==self.PaletteInput and self.PaletteKey and (key==Enum.KeyCode.Up or key==Enum.KeyCode.Down or key==Enum.KeyCode.Return or key==Enum.KeyCode.KeypadEnter) then self.PaletteKey(key) end
			return
		end
		if isMouse(key) and processed then return end
		local mods=held(key)
		-- Defer a standalone modifier until release so Ctrl+G never fires Ctrl first.
		if modName(key) then
			if not processed and not self.Floating and not self.Binding then
				for _,c in self.Shortcuts do
					if c.Kind=="Keybind" and c.Options.Mode=="Hold" and c.Value==key and (c.Modifiers or "")==mods then
						process(key,mods,false)
						return
					end
				end
			end
			pending={Key=key,Mods=mods,Processed=processed}
			return
		end
		process(key,mods,processed)
	end)
	connect(Input.InputEnded,function(i)
		local key=getKey(i)
		if not key then return end
		if pending and pending.Key==key then
			local event=pending
			pending=nil
			if not self.Dead and not Input:GetFocusedTextBox() then process(key,event.Mods,event.Processed) end
		end
		for _,c in self.Shortcuts do
			if c.Kind=="Keybind" and c.Options.Mode=="Hold" and c.Active then
				local modifier=modName(key)
				if c.Value==key or (modifier and (c.Modifiers or ""):find(modifier,1,true)) then c:_press(false) end
			end
		end
	end)
end
end
