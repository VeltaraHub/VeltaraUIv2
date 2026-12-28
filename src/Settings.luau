-- Luau | Settings.luau | Roblox client | Prism Blue window preferences
function Window:_settings(l)
	local function close()
		self.Binding=nil
		self.Settings=false
		self.GearScroll=nil
		self:_queue()
	end
	local cover=box(self.Chrome,0,0,l.W,l.H,bg,14,close)
	self.Cover=cover
	cover.BackgroundTransparency=.26
	local w,h=math.min(l.W-12,338),math.min(l.H-12,492)
	local pane=box(cover,l.W-w-6,math.min(l.Header,l.H-h-6),w,h,panel,12)
	pane.Name="WindowSettings"
	outline(pane)
	if self.GearScroll==nil then slideIn(self,pane,cover) else pane.Active=true end
	label(pane,"Window settings",14,0,w-60,42,ink,15,true)
	chip(pane,"×",w-42,6,32,30,false,self.Accent,close)
	local category=self.GearCategory or "General"
	self.GearCategory=category
	local tabWidth=(w-16)/4
	box(pane,10,79,w-20,1,line)
	for i,name in {"General","Theme","Layout","Mini"} do
		local selected=category==name
		local button=box(pane,8+(i-1)*tabWidth,41,tabWidth,37,nil,6,function()
			if self.GearCategory==name then return end
			self.GearCategory=name
			self.GearScroll=0
			self:_queue()
		end)
		button.Name="Gear"..name
		label(button,name,0,0,tabWidth,35,if selected then self.Accent else dim,12,selected,true)
		if selected then box(button,8,36,tabWidth-16,2,self.Accent,1) end
		feedback(self,button)
	end
	local s=scroll(pane)
	place(s,0,82,w,h-88)
	local inner=w-28
	local tw=math.floor((inner-6)/2)
	local y=8
	local rowH=if Input.TouchEnabled then 39 else 33
	local function heading(title)
		label(s,title,12,y,inner,24,dim,12,true)
		y+=26
	end
	local function choices(items,selected,columns,fn)
		local width=math.floor((inner-(columns-1)*5)/columns)
		for i,name in items do
			local x=12+(i-1)%columns*(width+5)
			local top=y+math.floor((i-1)/columns)*(rowH+5)
			local button=chip(s,if name=="SourceSans" then "Source Sans" else name,x,top,width,rowH,selected==name,self.Accent,function() fn(name) end)
			button.Name="Choice"..name
		end
		y+=math.ceil(#items/columns)*(rowH+5)+4
	end
	local function toggle(title,on,fn)
		label(s,title,12,y,inner-65,rowH,ink,13)
		chip(s,if on then "On" else "Off",12+inner-58,y,58,rowH,on,self.Accent,function()
			fn(not on)
			self:_changed()
			self:_queue()
		end)
		y+=rowH+6
	end
	local function stepper(title,display,fn)
		local x=w-158
		label(s,title,12,y,x-16,rowH,ink,12)
		local offsets={0,37,110}
		for i,text in {"−",display,"+"} do
			local delta=i-2
			local b=chip(s,text,x+offsets[i],y,if delta==0 then 69 else 33,rowH,false,self.Accent,function() fn(delta) end)
			if delta==0 then tooltip(self,b,"Reset "..string.lower(title)) end
		end
		y+=rowH+6
	end
	if category=="General" then
		chip(s,"Configs",12,y,tw,rowH,false,self.Accent,function() self:OpenConfigs() end)
		chip(s,"Command palette",18+tw,y,tw,rowH,false,self.Accent,function() self:OpenSearch() end)
		y+=rowH+7
		chip(s,"Manage shortcuts",12,y,inner,rowH,false,self.Accent,function() self:OpenKeybinds() end)
		y+=rowH+9
		if Input.KeyboardEnabled then
			label(s,"Window shortcut",12,y,tw,rowH,ink,12)
			chip(s,self:GetBindingLabel(self),18+tw,y,tw,rowH,false,self.Accent,function() self:OpenKeybinds(self) end)
			y+=rowH+6
		end
		toggle("Shortcut list",self.Options.KeybindList==true,function(v) self:SetKeybindList(v) end)
		heading("Motion")
		local speed=self.AnimationSpeed or 1
		local preset=if self.ReduceMotion then "Instant" elseif speed==1.4 then "Snappy" elseif speed==1 then "Smooth" elseif speed==.75 then "Relaxed" else nil
		choices({"Instant","Snappy","Smooth","Relaxed"},preset,if inner<288 then 2 else 4,function(v) self:SetAnimationPreset(v) end)
		stepper("Animation speed",string.format("%.3g×",speed),function(d)
			self.ReduceMotion=false
			self:SetAnimationSpeed(if d==0 then 1 else (math.round(speed*10)+d)/10)
		end)
		toggle("Reduce motion",self.ReduceMotion,function(v) self.ReduceMotion=v end)
	elseif category=="Theme" then
		heading("Accent")
		local gap=math.min(48,(inner-34)/math.max(1,#palette-1))
		for i,col in palette do
			local b=box(s,14+(i-1)*gap,y,30,30,col,15,function() self:SetAccent(col) end)
			if col==self.Accent then outline(b,ink).Thickness=2 end
		end
		y+=39
		heading("Color scheme")
		local names=Veltara.GetThemes()
		for i,n in names do
			local active=self.Theme==n
			local b=box(s,12+(i-1)%2*(tw+6),y+math.floor((i-1)/2)*(rowH+5),tw,rowH,
				if active then panel:Lerp(self.Accent,.16) else panel:Lerp(line,.55),7,function() self:SetTheme(n) end)
			box(b,10,(rowH-10)/2,10,10,themes[n][1],5)
			label(b,n,27,0,tw-32,rowH,ink,12,active)
			if active then outline(b,self.Accent) end
			feedback(self,b)
		end
		y+=math.ceil(#names/2)*(rowH+5)+3
		local value=label(s,"",12,y,inner,23,ink,13)
		local track=box(s,12,y+23,inner,28,nil,nil,function() end)
		local rail=box(track,0,11,inner,5,line,3)
		local fill=box(rail,0,0,0,5,self.Accent,3)
		local knob=box(track,0,7,13,13,ink,7)
		local function paint(pos)
			if pos then
				local ratio=(pos.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X)
				self:SetTransparency(.45*math.clamp(ratio,0,1))
			end
			local ratio=self.Transparency/.45
			value.Text="Transparency  ·  "..math.round(self.Transparency*100).."%"
			fill.Size=px(inner*ratio,5)
			knob.Position=px((inner-13)*ratio,7)
		end
		paint()
		track.InputBegan:Connect(function(i) if pointer(i) then s.ScrollingEnabled=false paint(i.Position) end end)
		self:_drag(track,paint,function() s.ScrollingEnabled=true end)
		y+=56
		toggle("Background blur",self.Blur,function(v) self:SetBlur(v) end)
	elseif category=="Layout" then
		heading("Density")
		choices({"Compact","Comfortable","Spacious"},self.Density,if inner<280 then 2 else 3,function(v) self:SetDensity(v) end)
		heading("Slider style")
		choices({"Classic","Fill","Ticks","Center","Minimal"},self.SliderStyle,3,function(v) self:SetSliderStyle(v) end)
		heading("Corners")
		choices({"Sharp","Soft","Rounded"},self.CornerStyle,3,function(v) self:SetCornerStyle(v) end)
		heading("Font")
		choices({"Gotham","SourceSans","Roboto","Code"},self.Font,2,function(v) self:SetFont(v) end)
		local scale=self.UIScale or 1
		stepper("UI scale",math.round(scale*100).."%",function(d)
			self:SetScale(if d==0 then 1 else (math.round(scale*100)+d*5)/100)
		end)
		stepper("Sidebar width",if self.SidebarWidth then self.SidebarWidth.." px" else "Auto",function(d)
			local base=self.SidebarWidth or math.clamp(math.floor(l.W*.2375),128,204)
			self:SetSidebarWidth(if d==0 then nil else base+8*d)
		end)
	else
		local opts=self.Options
		local function widgetOption(key,value)
			opts[key]=value
			self:_gem()
			self:_changed()
			self:_queue()
		end
		heading("When minimized")
		choices({"Gem","Widget","Bar","Logo"},self.MinimizeMode,if inner<280 then 2 else 4,function(v) self:SetMinimizeMode(v) end)
		if self.MinimizeMode=="Widget" then
			heading("Veltara and live FPS")
			local scale=opts.WidgetScale or 1
			local alpha=opts.WidgetTransparency or .06
			stepper("Widget scale",math.round(scale*100).."%",function(d)
				widgetOption("WidgetScale",if d==0 then 1 else math.clamp((math.round(scale*100)+5*d)/100,.75,1.5))
			end)
			stepper("Transparency",math.round(alpha*100).."%",function(d)
				widgetOption("WidgetTransparency",if d==0 then .06 else math.clamp((math.round(alpha*100)+5*d)/100,0,.65))
			end)
			toggle("Dim when idle",opts.WidgetAutoHide==true,function(v)
				opts.WidgetAutoHide=v
				self.GemSignature=nil
				self:_gem()
			end)
		elseif self.MinimizeMode=="Gem" or self.MinimizeMode=="Logo" then
			heading(self.MinimizeMode.." size")
			choices({"Small","Medium","Large"},self.GemSize,3,function(v) self:SetGemSize(v) self:_queue() end)
		end
		heading("Placement")
		toggle("Snap to edge",opts.GemSnap==true,function(v) opts.GemSnap=v end)
		toggle("Remember position",opts.RememberGemPosition~=false,function(v) opts.RememberGemPosition=v end)
		chip(s,"Minimize now",12,y,inner,rowH,true,self.Accent,function() self:Minimize() end)
		y+=rowH+6
	end
	s.CanvasSize=px(0,y+3)
	s.CanvasPosition=Vector2.new(0,math.clamp(self.GearScroll or 0,0,math.max(0,y+3-(h-88))))
	self.GearScroll=s.CanvasPosition.Y
	s:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if s.Parent and self.Settings and self.GearCategory==category then self.GearScroll=s.CanvasPosition.Y end
	end)
end
