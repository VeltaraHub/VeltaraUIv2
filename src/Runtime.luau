function Veltara:CreateWindow(options)
	options=table.clone(options or {})
	options.GemSnap=options.GemSnap==true
	options.Title=options.Title or options.Name
	options.Subtitle=options.Subtitle or options.SubTitle
	options.ConfigId=options.ConfigId or options.Title or "VeltaraUI"
	if options.Loading==nil then options.Loading=options.LoadingEnabled or options.Splash end
	local modifiers=""
	if type(options.ToggleKey)=="string" then options.ToggleKey,modifiers=Veltara.ParseBinding(options.ToggleKey) end
	local self=setmetatable({Options=options,Children={},Connections={},RenderConnections={},Shortcuts={},Accent=options.Accent or blue,
		GemSize=options.GemSize or "Small",ReduceMotion=options.ReduceMotion or false},Window)
	assert(sizes[self.GemSize],"Invalid GemSize")
	self.Window=self
	self.Modifiers=modifiers
	self.Flags={}
	self.SidebarGroups={}
	self.UndoStack={}
	self.MinimizeMode=options.MinimizeMode or "Widget"
	self.SliderStyle=options.SliderStyle or "Ticks"
	self.CornerStyle=options.CornerStyle or "Soft"
	self.Density=options.Density or "Comfortable"
	self.RowHeight=({Compact=34,Comfortable=40,Spacious=48})[self.Density] or 34
	self.Font=if fonts[options.Font] then options.Font else "SourceSans"
	self.UIScale=math.clamp(options.UIScale or options.Scale or 1,.75,1.4)
	self.AnimationSpeed=math.clamp(options.AnimationSpeed or 1,.5,2)
	self.SidebarWidth=if options.SidebarWidth then math.clamp(options.SidebarWidth,128,280) else nil
	if typeof(options.Size)=="Vector2" then self.CustomSize=options.Size end
	self.Query=""
	self.Enter=true
	self.Inbox={}
	self.Toasts={}
	self.Theme=options.Theme or "Obsidian"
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
	self:SetBlur(options.Blur~=false)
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
		local d=self.Drag
		if d and i==d.Input then
			self.Drag=nil
			if d.Finish then d.Finish() end
		end
	end)
	self:_bindInput(connect)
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
	if options.AnimationPreset then self:SetAnimationPreset(options.AnimationPreset) end
	self:_queue()
	return self
end
