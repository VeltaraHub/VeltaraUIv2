function Window:_queue()
	if self.Pending or self.Dead or self.Restoring then return end
	if self.BatchRows then self.BatchDraw=true return end
	self.Pending=true
	task.defer(function()
		self.Pending=false
		if not self.Dead and not self.Restoring then self:_draw() end
	end)
end
function Window:_navigate()
	self.Modal=nil
	self.Enter=true
	self.Query=""
	self.Scroll.CanvasPosition=Vector2.zero
	if self.Floating then self:_dismiss() end
	self.Binding=nil
	self.Settings=false
	self:_queue()
end
function Window:SetAccent(c)
	self.Accent=c
	self:_changed()
	self:_queue()
end
function Window:SetGemSize(name)
	assert(sizes[name],"Expected Small, Medium or Large")
	self.GemSize=name
	self:_changed()
	self:_gem()
end
function Window:Minimize(value)
	local hide=value~=false
	if self.Dead or hide==(self.Minimized==true) then return end
	self:_dismiss()
	local redraw=self.Binding or self.Modal or self.Settings
	self.Modal=nil
	self.Settings=false
	self.Open=nil
	self.Binding=nil
	if self.Drag and self.Drag.Finish then self.Drag.Finish() end
	self.Drag=nil
	if self.Intro then finish(self) end
	if self.GemVisual then self:_pressGem(false) end
	self.Minimized=hide
	self:SetBlur(self.Blur)
	if self.ReduceMotion or not self.Rest or self.Pending or redraw then
		finish(self)
		self.Main.Visible=not hide
		self.Gem.Visible=hide
		if redraw then self:_queue() end
		return
	end
	-- Hold the last rendered position if an edge snap was still in flight.
	move(self,self.Gem,0,{Position=self.Gem.Position})
	local target=self.Gem.AbsolutePosition-self.Root.AbsolutePosition+self.Gem.AbsoluteSize/2
	local size=Vector2.new(self.Main.Size.X.Offset,self.Main.Size.Y.Offset)
	local ratio=math.min(.18,self.Gem.Size.X.Offset/math.max(1,size.X))
	local dest=target-size*ratio/2
	if not self.Flying and not hide then
		self.Main.Position=px(dest.X,dest.Y)
		self.Main.GroupTransparency=1
		self.Scale.Scale=ratio
	end
	local progress=math.clamp(math.abs(self.Scale.Scale-(if hide then ratio else self.AppliedScale))
		/math.max(.01,self.AppliedScale-ratio),.25,1)
	local duration=(if hide then .28 else .32)*progress
	if not self.Flying then self.GemVisual.GroupTransparency=if hide then 1 else 0 end
	self.Flying=true
	self.Main.Interactable=false
	self.Main.Visible=true
	self.Gem.Visible=true
	self.Gem.Interactable=false
	-- Fade to an independent, full-resolution mark rather than shrinking its strokes.
	move(self,self.GemVisual,duration*.45,{GroupTransparency=if hide then 0 else 1},if hide then duration*.55 else 0)
	move(self,self.Main,duration,{Position=if hide then px(dest.X,dest.Y) else self.Rest,GroupTransparency=if hide then 1 else 0})
	move(self,self.Scale,duration,{Scale=if hide then ratio else (self.AppliedScale or 1)},0,function()
		finish(self)
		if redraw then self:_queue() end
	end)
end
function Window:Restore() self:Minimize(false) end
function Window:Track(connection,redraw)
	table.insert(if redraw then self.RenderConnections else self.Connections,connection)
	return connection
end
function Window:_clean(redraw)
	local function clear(list)
		for _,c in list do c:Disconnect() end
		table.clear(list)
	end
	clear(self.RenderConnections)
	if not redraw then
		if self.WidgetCleanup then self.WidgetCleanup() end
		clear(self.Connections)
		for obj,tween in active do active[obj]=nil tween:Cancel() end
		for _,page in self.Children do
			for _,tab in page.Children do
				for _,sec in tab.Children do
					for _,c in sec.Children do
						if c.Kind=="Keybind" and c.Active and c.Options.Mode=="Hold" then c:_press(false) end
						if c.Listeners then for conn in table.clone(c.Listeners) do conn:Disconnect() end end
						c.UpdateTitle=nil c.Paint=nil c.Anchor=nil c.Slot=nil c.RefreshRow=nil c.Chevron=nil
					end
				end
			end
		end
	end
end
function Window:Destroy()
	if self.Dead then return end
	if self.Dirty then self:FlushConfig() end
	self.Dead=true
	if self.Effect then self.Effect:Destroy() self.Effect=nil end
	finish(self)
	self:_clean()
	self.Gui:Destroy()
end
local function pointer(i)
	return i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch
end
function Window:_drag(o,move,finish)
	o.InputBegan:Connect(function(i)
		if pointer(i) then
			self.Drag={Input=i,Start=Vector2.new(i.Position.X,i.Position.Y),Move=move,Finish=finish}
		end
	end)
end
function Window:_pressGem(down)
	if not self.GemPress then return end
	move(self,self.GemPress,if down then .08 else .16,{Scale=if down then .96 else 1})
end
function Window:_finishGem()
	self.Gem.Interactable=true
	if self.GemVisual then move(self,self.GemVisual,0,{GroupTransparency=0}) end
end
function Window:_saveGem()
	local g=self.Gem
	local size=self.Root.AbsoluteSize-g.AbsoluteSize
	local width,height=math.max(0,size.X),math.max(0,size.Y)
	local x,y=math.clamp(self.GemPos.X,0,width),math.clamp(self.GemPos.Y,0,height)
	if self.Options.GemSnap==true then
		local left,right,top,bottom=x,width-x,y,height-y
		local nearest=math.min(left,right,top,bottom)
		if nearest==left then x=math.min(8,width)
		elseif nearest==right then x=math.max(0,width-8)
		elseif nearest==top then y=math.min(8,height)
		else y=math.max(0,height-8) end
		move(self,g,.18,{Position=px(x,y)})
	end
	self.GemPos=Vector2.new(x,y)
	self.GemFraction=Vector2.new(x/math.max(1,width),y/math.max(1,height))
	if self.Options.RememberGemPosition~=false then self:_changed() end
end
local function widgetMeter(win,body,w,h,scale,opacity)
	local g=win.Gem
	local fh=math.round(34*scale)
	local face=box(body,2,(h-fh)/2,w-4,fh,panel,math.round(10*scale))
	face.BackgroundTransparency=opacity
	outline(face,line:Lerp(win.Accent,.18))
	local pad=math.round(12*scale)
	local half=math.floor((w-4)/2)
	label(face,"Veltara",pad,0,half-pad,fh,ink,math.round(13*scale),true)
	local fps=label(face,"— FPS",half,0,half-pad,fh,win.Accent,math.round(12*scale),true)
	fps.TextXAlignment=Enum.TextXAlignment.Right
	fps.Name="FPS"
	local frames,elapsed,idle=0,0,0
	local hovered,dimmed=false,false
	local ticker
	local function wake()
		idle=0
		if dimmed and not win.Flying then move(win,body,.12,{GroupTransparency=0}) end
		dimmed=false
	end
	local function tick(dt)
		if win.Dead or not g.Visible or win.Flying then return end
		frames+=1
		elapsed+=dt
		if elapsed>=.5 then
			fps.Text=math.round(frames/elapsed).." FPS"
			frames,elapsed=0,0
		end
		if win.Options.WidgetAutoHide and not dimmed and not hovered and not win.Drag then
			idle+=dt
			if idle>=3 then
				dimmed=true
				move(win,body,.18,{GroupTransparency=.76})
			end
		end
	end
	local function sync()
		if ticker then ticker:Disconnect() ticker=nil end
		frames,elapsed,idle=0,0,0
		dimmed,hovered=false,false
		if g.Visible and not win.Dead then
			if not win.Flying then move(win,body,0,{GroupTransparency=0}) end
			ticker=game:GetService("RunService").PreRender:Connect(tick)
		end
	end
	local hooks={
		g:GetPropertyChangedSignal("Visible"):Connect(sync),
		g.MouseEnter:Connect(function() hovered=Input.MouseEnabled wake() end),
		g.MouseLeave:Connect(function() hovered=false wake() end),
		g.InputBegan:Connect(function(i) if pointer(i) then wake() end end),
	}
	win.WidgetCleanup=function()
		if ticker then ticker:Disconnect() ticker=nil end
		for _,connection in hooks do connection:Disconnect() end
		win.WidgetCleanup=nil
	end
	sync()
end
function Window:_gem()
	local mode=self.MinimizeMode or "Gem"
	local scale=math.clamp(self.Options.WidgetScale or 1,.75,1.5)
	local opacity=math.clamp(self.Options.WidgetTransparency or .06,0,.65)
	local w,h=sizes[self.GemSize],sizes[self.GemSize]
	if mode=="Widget" then
		w,h=math.round(158*scale),math.max(44,math.round(40*scale))
	elseif mode=="Bar" then
		w,h=154,44
	end
	local d=math.floor(w/1.27)
	local g=self.Gem
	local s=self.Root.AbsoluteSize
	local pos=if self.GemFraction then self.GemFraction*(s-Vector2.new(w,h)) else self.GemPos or Vector2.new(16,math.floor((s.Y-h)/2))
	self.GemPos=Vector2.new(math.clamp(pos.X,0,math.max(0,s.X-w)),math.clamp(pos.Y,0,math.max(0,s.Y-h)))
	move(self,g,0,{Position=px(self.GemPos.X,self.GemPos.Y)})
	place(g,self.GemPos.X,self.GemPos.Y,w,h)
	local signature=table.concat({mode,w,h,self.Theme,self.Font,self.Accent:ToHex(),opacity,self.Options.Title or ""},"|")
	if self.GemVisual and self.GemSignature==signature then return end
	if self.WidgetCleanup then self.WidgetCleanup() end
	g:ClearAllChildren()
	self.GemSignature=signature
	local body=make("CanvasGroup",g,{Name="Prism",Size=UDim2.fromScale(1,1),Position=UDim2.fromScale(.5,.5),
		AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1})
	self.GemVisual=body
	self.GemPress=make("UIScale",body,{Scale=1})
	if mode=="Widget" then
		widgetMeter(self,body,w,h,scale,opacity)
		return
	elseif mode=="Bar" then
		local face=box(body,2,4,w-4,h-8,panel,10)
		outline(face,line)
		logo(face,self.Options.Logo,10,8,20)
		label(face,self.Options.Title or "Veltara",38,0,w-52,h-8,ink,13,true)
		return
	elseif mode=="Logo" then
		local mark=math.floor(w*.61)
		logo(body,self.Options.Logo,(w-mark)/2,(h-mark)/2,mark)
		return
	end
	local shadow=box(body,(w-d)/2,(w-d)/2+2,d,d,rgb(3,8,16),math.round(d*.25))
	shadow.Rotation=45
	shadow.BackgroundTransparency=.54
	local face=box(body,(w-d)/2,(w-d)/2,d,d,Color3.new(1,1,1),math.round(d*.25))
	face.Rotation=45
	outline(face,self.Accent:Lerp(bg,.32))
	make("UIGradient",face,{Color=ColorSequence.new(self.Accent:Lerp(rgb(19,33,57),.69),rgb(8,19,36)),Rotation=35})
	local mark=math.floor(w*.51)
	logo(body,self.Options.Logo,(w-mark)/2,(w-mark)/2,mark)
end
local function chip(p,s,x,y,w,h,selected,accent,cb)
	local b=box(p,x,y,w,h,if selected then panel:Lerp(accent,.2) else panel:Lerp(line,.55),7,cb)
	if themeWindow and s~="Reset" then feedback(themeWindow,b) end
	if s=="×" then
		icon(b,"Close",0,0,w,h,dim)
	elseif s=="Reset" then
		icon(b,"Reset",2,0,22,h,dim)
		label(b,s,25,0,w-28,h,ink,11,true,true)
	else
		label(b,s,4,0,w-8,h,if selected then accent else ink,12,true,true)
	end
	return b
end
local function inputBox(p,name,placeholder,x,y,w,h)
	local field=make("TextBox",p,{Name=name,Text="",PlaceholderText=placeholder,TextColor3=ink,
		PlaceholderColor3=dim,Font=Enum.Font.GothamMedium,TextSize=13,BorderSizePixel=0,
		BackgroundColor3=bg,ClearTextOnFocus=false,ClipsDescendants=true})
	make("UICorner",field,{CornerRadius=UDim.new(0,7)})
	ringFor(field)
	return place(field,x,y,w,h)
end

function Window:_dismiss()
	self.ManagerKey=nil
	self.PaletteInput=nil
	self.PaletteKey=nil
	if self.Drag and self.Drag.Finish then self.Drag.Finish() end
	if self.Open and self.Open.Chevron then move(self,self.Open.Chevron,.15,{Rotation=0}) end
	if self.Retiring then self.Retiring:Destroy() self.Retiring=nil end
	if self.Floating then
		local veil=self.Floating
		local pane=veil:FindFirstChild("Panel")
		if self.ReduceMotion or not pane or self.Dead then veil:Destroy() else
			veil.Interactable=false
			veil.Active=false
			veil.Name="Closing"
			self.Retiring=veil
			move(self,veil,.13,{BackgroundTransparency=1})
			move(self,pane,.13,{GroupTransparency=1,Position=pane.Position+px(0,self.FloatOffset or 4)},0,function()
				if self.Retiring==veil then self.Retiring=nil end
				veil:Destroy()
			end)
		end
	end
	self.Floating=nil
	self.Open=nil
	self.Picker=nil
	self.Drag=nil
end

-- A sibling of Main stays outside every ScrollingFrame clipping rectangle.
function Window:_float(anchor,width,height,title)
	self:_dismiss()
	local root=self.Root
	local size=root.AbsoluteSize
	local w,h=math.min(width,size.X-16),math.min(height,size.Y-16)
	local x,y=(size.X-w)/2,(size.Y-h)/2
	if anchor and size.X>=540 then
		local pos=anchor.AbsolutePosition-root.AbsolutePosition
		x=pos.X+anchor.AbsoluteSize.X-w
		y=pos.Y+anchor.AbsoluteSize.Y+6
		if y+h>size.Y-8 then y=pos.Y-h-6 end
	end
	x,y=math.clamp(x,8,size.X-w-8),math.clamp(y,8,size.Y-h-8)
	local veil=box(root,0,0,size.X,size.Y,bg,nil,function() self:_dismiss() end)
	veil.Name="Floating"
	veil.ZIndex=20
	veil.BackgroundTransparency=.68
	self.Floating=veil
	local pane=make("CanvasGroup",veil,{BackgroundColor3=surface,BorderSizePixel=0,GroupTransparency=1})
	make("UICorner",pane,{CornerRadius=UDim.new(0,10)})
	place(pane,x,y,w,h)
	pane.Name="Panel"
	pane.Active=true
	outline(pane,self.Accent:Lerp(panel,.58))
	label(pane,title,13,1,w-62,37,ink,14,true)
	chip(pane,"×",w-40,4,33,30,false,self.Accent,function() self:_dismiss() end)
	self.FloatOffset=if anchor and y>anchor.AbsolutePosition.Y-root.AbsolutePosition.Y then -6 else 6
	pane.Position=px(x,y+self.FloatOffset)
	veil.BackgroundTransparency=1
	move(self,veil,.16,{BackgroundTransparency=.68})
	move(self,pane,.18,{Position=px(x,y),GroupTransparency=0})
	return pane,w,h
end
