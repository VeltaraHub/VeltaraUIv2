-- Luau | Settings.luau | Roblox client | Prism Blue window preferences
function Window:_settings(l)
	local function close()
		self.Binding=nil self.Settings=false
		self.GearScroll=nil
		self:_queue()
	end
	local cover=box(self.Chrome,0,0,l.W,l.H,bg,14,close)
	self.Cover=cover
	cover.BackgroundTransparency=.26
	local w=math.min(l.W-12,308)
	local h=math.min(l.H-12,490)
	local pane=box(cover,l.W-w-6,math.min(l.Header,l.H-h-6),w,h,panel,12)
	pane.Name="WindowSettings"
	outline(pane)
	if self.GearScroll==nil then slideIn(self,pane,cover) else pane.Active=true end
	label(pane,"Window settings",14,0,w-60,42,ink,15,true)
	chip(pane,"×",w-42,6,32,30,false,self.Accent,close)
	box(pane,12,42,w-24,1,line)
	local s=scroll(pane)
	place(s,0,44,w,h-50)
	local inner=w-28
	local tw=math.floor((inner-6)/2)
	local y=7
	local function heading(title)
		label(s,title,12,y,inner,23,dim,12,true)
		y+=26
	end
	local function pair(left,right,activeLeft,activeRight,a,b)
		chip(s,left,12,y,tw,33,activeLeft,self.Accent,a)
		chip(s,right,18+tw,y,tw,33,activeRight,self.Accent,b)
		y+=40
	end
	pair("Configs","Search everything",false,false,function() self:OpenConfigs() end,function() self:OpenSearch() end)
	heading("Gem size")
	local bw=math.floor((inner-12)/3)
	for i,n in {"Small","Medium","Large"} do
		chip(s,n,12+(i-1)*(bw+6),y,bw,33,self.GemSize==n,self.Accent,function()
			self:SetGemSize(n)
			self:_queue()
		end)
	end
	y+=40
	heading("Accent")
	local gap=math.min(42,(inner-32)/math.max(1,#palette-1))
	for i,col in palette do
		local b=box(s,13+(i-1)*gap,y,30,30,col,15,function() self:SetAccent(col) end)
		if col==self.Accent then outline(b,ink).Thickness=2 end
	end
	y+=39
	heading("Theme")
	local names=Veltara.GetThemes()
	for i,n in names do
		local active=self.Theme==n
		local b=box(s,12+(i-1)%2*(tw+6),y+math.floor((i-1)/2)*38,tw,32,
			if active then panel:Lerp(self.Accent,.16) else panel:Lerp(line,.55),7,function() self:SetTheme(n) end)
		box(b,10,11,10,10,themes[n][1],5)
		label(b,n,27,0,tw-32,32,ink,12,active)
		if active then outline(b,self.Accent) end
		feedback(self,b)
	end
	y+=math.ceil(#names/2)*38+3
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
	pair(if self.Blur then "Blur on" else "Blur off","Reduce motion",self.Blur,self.ReduceMotion,function()
		self:SetBlur(not self.Blur)
		self:_queue()
	end,function()
		self.ReduceMotion=not self.ReduceMotion
		self:_changed()
		self:_queue()
	end)
	heading("Font")
	pair("Gotham","Source Sans",self.Font=="Gotham",self.Font=="SourceSans",function() self:SetFont("Gotham") end,function() self:SetFont("SourceSans") end)
	pair("Roboto","Code",self.Font=="Roboto",self.Font=="Code",function() self:SetFont("Roboto") end,function() self:SetFont("Code") end)
	heading("Layout and motion")
	local function stepper(title,display,fn)
		local x=w-158
		label(s,title,12,y,x-16,33,ink,12)
		local offsets={0,37,110}
		for i,text in {"−",display,"+"} do
			local delta=i-2
			local b=chip(s,text,x+offsets[i],y,if delta==0 then 69 else 33,33,false,self.Accent,function() fn(delta) end)
			if delta==0 then tooltip(self,b,"Reset "..string.lower(title)) end
		end
		y+=40
	end
	local scale=self.UIScale or 1
	stepper("UI scale",math.round(scale*100).."%",function(d)
		self:SetScale(if d==0 then 1 else (math.round(scale*100)+d*5)/100)
	end)
	stepper("Sidebar width",if self.SidebarWidth then self.SidebarWidth.." px" else "Auto",function(d)
		local base=self.SidebarWidth or math.clamp(math.floor(l.W*.2375),128,204)
		self:SetSidebarWidth(if d==0 then nil else base+8*d)
	end)
	local speed=self.AnimationSpeed or 1
	stepper("Animation",string.format("%.1f×",speed),function(d)
		self:SetAnimationSpeed(if d==0 then 1 else (math.round(speed*10)+d)/10)
	end)
	if Input.KeyboardEnabled then
		local key=self.Options.ToggleKey
		label(s,"Window shortcut",12,y,tw,33,ink,12)
		local b=chip(s,if self.Binding==self then "Press a key" elseif key then key.Name else "Unbound",
			18+tw,y,tw,33,self.Binding==self,self.Accent,function()
				self.Binding=if self.Binding==self then nil else self
				self:_queue()
			end)
		tooltip(self,b,"Press a key to bind. Escape cancels.")
		y+=40
	end
	s.CanvasSize=px(0,y+3)
	s.CanvasPosition=Vector2.new(0,math.clamp(self.GearScroll or 0,0,math.max(0,y+3-(h-50))))
	self.GearScroll=s.CanvasPosition.Y
	s:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if s.Parent and self.Settings then self.GearScroll=s.CanvasPosition.Y end
	end)
end
