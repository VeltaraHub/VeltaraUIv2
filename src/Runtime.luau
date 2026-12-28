function Veltara:CreateWindow(options)
	options=table.clone(options or {})
	options.Title=options.Title or options.Name
	options.Subtitle=options.Subtitle or options.SubTitle
	options.ConfigId=options.ConfigId or options.Title or "VeltaraUI"
	if options.Loading==nil then options.Loading=options.LoadingEnabled or options.Splash end
	if type(options.ToggleKey)=="string" then options.ToggleKey=Enum.KeyCode[options.ToggleKey] end
	local self=setmetatable({Options=options,Children={},Connections={},RenderConnections={},Shortcuts={},Accent=options.Accent or blue,
		GemSize=options.GemSize or "Small",ReduceMotion=options.ReduceMotion or false},Window)
	assert(sizes[self.GemSize],"Invalid GemSize")
	self.Window=self
	self.Font=if fonts[options.Font] then options.Font else "Gotham"
	self.UIScale=math.clamp(options.UIScale or options.Scale or 1,.75,1.4)
	self.AnimationSpeed=math.clamp(options.AnimationSpeed or 1,.5,2)
	self.SidebarWidth=if options.SidebarWidth then math.clamp(options.SidebarWidth,128,280) else nil
	if typeof(options.Size)=="Vector2" then self.CustomSize=options.Size end
	self.Query=""
	self.Enter=true
	self.Inbox={}
	self.Toasts={}
	self.Theme=options.Theme or "Prism"
	assert(themes[self.Theme],"Unknown theme")
	paletteFor(self)
	self.Accent=options.Accent or themes[self.Theme][1]
	self.Transparency=math.clamp(options.Transparency or .045,0,.45)
	self.Gui=make("ScreenGui",options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"),{
		Name="VeltaraUI",ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ResetOnSpawn=false,
		DisplayOrder=options.DisplayOrder or 10,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	self.Root=box(self.Gui,0,0,1,1)
	self.Root.Size=UDim2.fromScale(1,1)
	self.Main=make("CanvasGroup",self.Root,{Name="Window",Size=px(1,1),BackgroundColor3=bg,BorderSizePixel=0})
	make("UICorner",self.Main,{CornerRadius=UDim.new(0,14)})
	self.Scale=make("UIScale",self.Main,{Scale=1})
	self.Main.BackgroundTransparency=self.Transparency
	self:SetBlur(options.Blur)
	outline(self.Main,line)
	self.Side=scroll(self.Main)
	self.Side.Name="Pages"
	self.Scroll=scroll(self.Main)
	self.Scroll.Name="Sections"
	self.Chrome=box(self.Main,0,0,1,1)
	self.Chrome.ZIndex=3
	self.Gem=box(self.Root,0,0,1,1,nil,nil,function()
		if not self.Moved then self:Restore() end
	end)
	self.Gem.Name="Gem"
	self.Gem.Visible=false
	local function connect(signal,fn) self:Track(signal:Connect(fn)) end
	local gemStart
	self:_drag(self.Gem,function(_,delta)
		gemStart=gemStart or self.GemPos
		if delta.Magnitude>5 then self.Moved=true end
		if self.Moved then
			local limit=self.Root.AbsoluteSize-self.Gem.AbsoluteSize
			self.GemPos=Vector2.new(math.clamp(gemStart.X+delta.X,0,math.max(0,limit.X)),math.clamp(gemStart.Y+delta.Y,0,math.max(0,limit.Y)))
			self.Gem.Position=px(self.GemPos.X,self.GemPos.Y)
		end
	end,function()
		gemStart=nil
		self:_pressGem(false)
		if self.Moved then self:_saveGem() end
	end)
	self.Gem.InputBegan:Connect(function(i)
		if pointer(i) and not self.Flying then
			move(self,self.Gem,0,{Position=self.Gem.Position})
			self.GemPos=self.Gem.AbsolutePosition-self.Root.AbsolutePosition
			self.Moved=false
			self:_pressGem(true)
		end
	end)
	if Input.TouchEnabled then
		connect(Input:GetPropertyChangedSignal("PreferredInput"),function()
			for _,c in self.Shortcuts do
				if c.Kind=="Toggle" then c:_refresh() end
			end
		end)
	end
	connect(Input.InputChanged,function(i)
		local d=self.Drag
		if d and (i==d.Input or (d.Input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
			local pos=Vector2.new(i.Position.X,i.Position.Y)
			d.Move(pos,pos-d.Start)
		end
	end)
	connect(Input.InputEnded,function(i)
		if i.UserInputType==Enum.UserInputType.Keyboard then
			for _,c in self.Shortcuts do if c.Kind=="Keybind" and c.Value==i.KeyCode then c:_press(false) end end
		end
		local d=self.Drag
		if d and i==d.Input then
			self.Drag=nil
			if d.Finish then d.Finish() end
		end
	end)
	if Input.WindowFocusReleased then
		connect(Input.WindowFocusReleased,function()
			for _,c in self.Shortcuts do if c.Kind=="Keybind" and c.Options.Mode=="Hold" then c:_press(false) end end
		end)
	end
	connect(Input.InputBegan,function(i,processed)
		if i.UserInputType~=Enum.UserInputType.Keyboard or self.Restoring then return end
		if Input:GetFocusedTextBox() and i.KeyCode~=Enum.KeyCode.Escape then return end
		if self.Floating then
			if i.KeyCode==Enum.KeyCode.Escape then self:_dismiss() end
			return
		end
		if self.Binding then
			local c=self.Binding
			self.Binding=nil
			if i.KeyCode~=Enum.KeyCode.Escape and i.KeyCode~=options.ToggleKey then
				if c==self then
					if not self:SetToggleKey(if i.KeyCode==Enum.KeyCode.Backspace then nil else i.KeyCode) then self:Notify({Type="Warning",Title="Key already in use"}) end
				elseif c.Kind=="Toggle" then
					c:SetKeybind(if i.KeyCode==Enum.KeyCode.Backspace then nil else i.KeyCode)
				else c:Set(i.KeyCode) end
			end
			self:_queue()
		elseif not processed then
			if not self.Minimized and i.KeyCode==Enum.KeyCode.K and (Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl)) then self:OpenSearch() return end
			if i.KeyCode==options.ToggleKey then self:Minimize(not self.Minimized) return end
			for _,c in self.Shortcuts do
				if c.Kind=="Toggle" and c.Key==i.KeyCode then c:Toggle() end
				if c.Kind=="Keybind" and c.Value==i.KeyCode then c:_press(true) end
			end
		end
	end)
	connect(self.Root:GetPropertyChangedSignal("AbsoluteSize"),function()
		if self.Drag and self.Drag.Finish then self.Drag.Finish() end
		self.Pos=nil
		restack(self)
		self.Drag=nil
		self:_queue()
	end)
	connect(Players.PlayerRemoving,function(player)
		if player==Players.LocalPlayer and self.Dirty then self:FlushConfig() end
	end)
	connect(self.Gui.Destroying,function()
		if self.Dirty then self:FlushConfig() end
		self.Dead=true
		if self.Effect then self.Effect:Destroy() self.Effect=nil end
		self:_clean()
	end)
	-- Defer until synchronous scripts have registered their sections and controls.
	task.defer(function()
		if not self.Dead then self:_startConfig() end
	end)
	self:_queue()
	return self
end
