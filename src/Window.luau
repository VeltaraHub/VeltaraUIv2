function Window:_queue()
	if self.Pending or self.Dead or self.Restoring then return end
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
	self.Open=nil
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
	local redraw=self.Open or self.Binding or self.Modal or self.Settings
	self.Modal=nil
	self.Settings=false
	self.Open=nil
	self.Binding=nil
	if self.Drag and self.Drag.Finish then self.Drag.Finish() end
	self.Drag=nil
	if self.Intro then finish(self) end
	self.Minimized=hide
	self:SetBlur(self.Blur)
	if self.ReduceMotion or not self.Rest or self.Pending or redraw then
		finish(self)
		self.Main.Visible=not hide
		self.Gem.Visible=hide
		if redraw then self:_queue() end
		return
	end
	local target=self.GemPos+Vector2.new(self.Gem.Size.X.Offset,self.Gem.Size.Y.Offset)/2
	local size=Vector2.new(self.Main.Size.X.Offset,self.Main.Size.Y.Offset)
	local ratio=math.min(.18,self.Gem.Size.X.Offset/math.max(1,size.X))
	local dest=target-size*ratio/2
	if not self.Flying and not hide then
		self.Main.Position=px(dest.X,dest.Y)
		self.Scale.Scale=ratio
	end
	self.Flying=true
	self.Main.Interactable=false
	self.Main.Visible=true
	self.Gem.Visible=false
	local duration=if hide then .24 else .27
	move(self,self.Main,duration,{Position=if hide then px(dest.X,dest.Y) else self.Rest})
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
		clear(self.Connections)
		for obj,tween in active do active[obj]=nil tween:Cancel() end
		for _,page in self.Children do
			for _,tab in page.Children do
				for _,sec in tab.Children do
					for _,c in sec.Children do
						if c.Listeners then for conn in table.clone(c.Listeners) do conn:Disconnect() end end
						c.Paint=nil c.Anchor=nil c.Slot=nil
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
function Window:_gem()
	local w=sizes[self.GemSize]
	local d=math.floor(w/1.22)
	local g=self.Gem
	g:ClearAllChildren()
	local s=self.Root.AbsoluteSize
	local pos=self.GemPos or Vector2.new(16,math.floor((s.Y-w)/2))
	self.GemPos=Vector2.new(math.clamp(pos.X,0,math.max(0,s.X-w)),math.clamp(pos.Y,0,math.max(0,s.Y-w)))
	place(g,self.GemPos.X,self.GemPos.Y,w,w)
	local face=box(g,(w-d)/2,(w-d)/2,d,d,Color3.new(1,1,1),math.round(d*.25))
	face.Rotation=45
	outline(face,self.Accent:Lerp(bg,.32))
	make("UIGradient",face,{Color=ColorSequence.new(self.Accent:Lerp(rgb(19,33,57),.69),rgb(8,19,36)),Rotation=35})
	local mark=math.floor(w*.51)
	logo(g,self.Options.Logo,(w-mark)/2,(w-mark)/2,mark)
end
local function chip(p,s,x,y,w,h,selected,accent,cb)
	local b=box(p,x,y,w,h,if selected then panel:Lerp(accent,.2) else panel:Lerp(line,.55),7,cb)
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
	outline(field)
	return place(field,x,y,w,h)
end

function Window:_dismiss()
	if self.Drag and self.Drag.Finish then self.Drag.Finish() end
	if self.Floating then self.Floating:Destroy() end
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
	local pane=box(veil,x,y,w,h,panel,12)
	pane.Name="Panel"
	pane.Active=true
	outline(pane,self.Accent:Lerp(panel,.58))
	label(pane,title,13,1,w-62,37,ink,14,true)
	chip(pane,"×",w-40,4,33,30,false,self.Accent,function() self:_dismiss() end)
	pane.Position=px(x,y+8)
	move(self,pane,.16,{Position=px(x,y)})
	return pane,w,h
end
