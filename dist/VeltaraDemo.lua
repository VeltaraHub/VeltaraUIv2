-- Luau | VeltaraDemo.lua | Standalone Prism Blue gallery
local VeltaraUI = (function()
-- Luau | VeltaraUI.luau | Roblox client | Veltara 02 Prism Blue
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Text = game:GetService("TextService")
local Tween = game:GetService("TweenService")
local Veltara = {}
local Window, Page, Tab, Section, Control = {}, {}, {}, {}, {}
for _, t in {Window, Page, Tab, Section, Control} do t.__index = t end

local rgb, px = Color3.fromRGB, UDim2.fromOffset
local blue = rgb(96,180,255)
local ink, dim, bg, panel, line = rgb(244,246,252), rgb(173,178,193), rgb(17,18,22), rgb(27,28,34), rgb(49,51,61)
local sizes = {Small=56, Medium=68, Large=80}
local palette = {blue,rgb(110,225,185),rgb(255,186,115),rgb(193,160,255),rgb(255,140,172)}
local function make(class,parent,props)
	local obj = Instance.new(class)
	for k,v in props do obj[k]=v end
	obj.Parent=parent
	return obj
end
local function place(o,x,y,w,h)
	o.Position=px(math.round(x),math.round(y))
	o.Size=px(math.max(0,math.floor(w)),math.max(0,math.floor(h)))
	return o
end
local function box(p,x,y,w,h,c,r,click)
	local o=make(if click then "TextButton" else "Frame",p,{
		BorderSizePixel=0,BackgroundTransparency=if c then 0 else 1,BackgroundColor3=c or bg})
	if click then
		o.Text=""
		o.AutoButtonColor=false
		o.Activated:Connect(click)
	end
	if r then make("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
	return place(o,x,y,w,h)
end
local function outline(o,c)
	return make("UIStroke",o,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=c or line,Thickness=1})
end
local function label(p,s,x,y,w,h,c,size,bold,center,wrap)
	local o=make("TextLabel",p,{BackgroundTransparency=1,Text=s,TextColor3=c or ink,
		TextSize=size or 13,Font=if bold then Enum.Font.GothamBold else Enum.Font.Gotham,
		TextXAlignment=if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
		TextWrapped=wrap or false,TextTruncate=if wrap then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd})
	return place(o,x,y,w,h)
end
local function measure(s,width,size)
	return Text:GetTextSize(s,size or 13,Enum.Font.Gotham,Vector2.new(math.max(1,width-4),10000)).Y+6
end
local function picture(p,id,x,y,w,h)
	return place(make("ImageLabel",p,{BackgroundTransparency=1,Image=id,ScaleType=Enum.ScaleType.Fit}),x,y,w,h)
end
local paths={
	Home={{2,8,8,2,14,8},{4,7,4,14,12,14,12,7}},
	Star={{8,1,10,6,15,8,10,10,8,15,6,10,1,8,6,6,8,1}},
	Display={{1,2,15,2,15,11,1,11,1,2},{8,11,8,14},{5,14,11,14}},
	Controls={{2,3,14,3},{2,8,14,8},{2,13,14,13},{5,1,5,5},{11,6,11,10},{7,11,7,15}},
	Gift={{2,5,14,5,14,8,2,8,2,5},{3,8,3,14,13,14,13,8},{8,5,8,14},{8,5,4,2,6,1,8,5,10,1,12,2,8,5}},
	Bag={{3,5,13,5,14,14,2,14,3,5},{6,6,6,2,10,2,10,6}},
	Shield={{8,1,14,4,13,11,8,15,3,11,2,4,8,1}},
	Layers={{1,5,8,1,15,5,8,9,1,5},{1,9,8,13,15,9}},
}
local function icon(p,name,x,y,w,h,color)
	local strokes=paths[name]
	if not strokes then label(p,name,x,y,w,h,color,15,true,true) return end
	for _,points in strokes do
		for i=1,#points-2,2 do
			local dx,dy=points[i+2]-points[i],points[i+3]-points[i+1]
			local length=math.sqrt(dx*dx+dy*dy)
			local segment=box(p,0,0,length+1,1,color)
			segment.AnchorPoint=Vector2.new(.5,.5)
			segment.Position=px(x+w/2-8+points[i]+dx/2,y+h/2-8+points[i+1]+dy/2)
			segment.Rotation=math.deg(math.atan2(dy,dx))
		end
	end
end
local function logo(p,id,x,y,d)
	if id and id~="" then
		picture(p,id,x-d*.31,y-d*.33,d*1.65,d*1.65)
		return
	end
	-- Draw the two facets directly on the surface, with no backing tile.
	x,y=math.floor(x),math.floor(y)
	for i=0,d-1 do
		local t=i/d
		if t<.71 then
			local left=.51*t
			box(p,x+d*left,y+i,math.max(1,d*math.min(.21,.72-t)),1,rgb(250,252,255):Lerp(rgb(185,201,220),t))
		end
		local right=1-.5*t
		local width=math.min(.21,(1-t)*.65)
		box(p,x+d*(right-width),y+i,math.max(1,d*width),1,rgb(112,221,255):Lerp(rgb(0,130,212),t))
		if t<.27 then
			local half=math.max(0,.13-math.abs(t-.13))*.94
			box(p,x+d*(.5-half),y+i,math.max(1,2*d*half),1,ink)
		end
	end
end
local function scroll(p)
	return make("ScrollingFrame",p,{Name="Viewport",BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=3,ScrollBarImageColor3=rgb(109,117,141),ScrollingDirection=Enum.ScrollingDirection.Y,
		CanvasSize=px(0,0),ClipsDescendants=true,ElasticBehavior=Enum.ElasticBehavior.Never})
end
local function resizeCanvas(o,w,h,viewH,old)
	o.CanvasSize=px(0,h)
	o.CanvasPosition=Vector2.new(0,math.clamp(old,0,math.max(0,h-viewH)))
end

-- Pure geometry also runs in the offline test harness.
function Veltara.Layout(width,height)
	local w=math.max(1,math.min(884,math.floor(width)-16))
	local h=math.max(1,math.min(584,math.floor(height)-16))
	local narrow=w<600
	local side=if narrow then 0 else math.clamp(math.floor(w*.205),122,180)
	local pad=if narrow then 10 else 16
	local body=w-side-2*pad
	local cols=if body>=452 then 2 else 1
	local header=if h<390 then 44 else 54
	local top=header+(if narrow then 44 else 0)+(if h<390 then 46 else 54)
	return {W=w,H=h,Side=side,Pad=pad,Body=body,Cols=cols,Header=header,Top=top,
		View=math.max(1,h-top-8),Column=math.floor((body-6-12*(cols-1))/cols)}
end
local function add(owner,list,proto,opt)
	local t=setmetatable({Options=opt,Window=owner.Window,Children={},Parent=owner},proto)
	table.insert(list,t)
	owner.Window:_queue()
	return t
end
function Window:CreatePage(o)
	local t=add(self,self.Children,Page,o)
	self.Page=self.Page or t
	return t
end
function Page:CreateTab(o)
	local t=add(self,self.Children,Tab,o)
	self.Tab=self.Tab or t
	return t
end
function Page:Select()
	self.Window.Page=self
	self.Window:_navigate()
end
function Tab:Select()
	self.Parent.Tab=self
	self.Parent:Select()
end
function Tab:CreateSection(o)
	local section=add(self,self.Children,Section,o)
	section.Collapsed=o.Collapsed==true
	return section
end
function Section:SetCollapsed(v)
	self.Collapsed=v
	self.Window:_queue()
end
function Control:Get()
	return if type(self.Value)=="table" then table.clone(self.Value) else self.Value
end
function Control:Set(v,silent)
	local o=self.Options
	if self.Kind=="Slider" then
		local step=o.Step or 1
		v=math.clamp(o.Min+math.round((v-o.Min)/step)*step,o.Min,o.Max)
	elseif self.Kind=="MultiDropdown" then
		v=table.clone(v)
	elseif self.Kind=="Dropdown" then
		assert(table.find(o.Items,v),"Unknown dropdown item")
	end
	if self.Value==v then return end
	self.Value=v
	if self.Paint then self.Paint() else self.Window:_queue() end
	if o.Callback and not silent then task.spawn(o.Callback,self:Get()) end
end
function Control:SetVisible(v)
	self.Hidden=not v
	self.Window:_queue()
end
local function create(section,kind,o)
	if kind=="Slider" then assert(o.Max>o.Min and (o.Step or 1)>0,"Invalid slider bounds") end
	local t=add(section,section.Children,Control,o)
	t.Kind=kind
	local defaults={Toggle=false,Slider=o.Min,Dropdown=o.Items and o.Items[1],MultiDropdown={},Textbox="",ColorPicker=blue,Keybind=Enum.KeyCode.Unknown}
	t.Value=if o.Default~=nil then o.Default else defaults[kind]
	t.Initial=t:Get()
	return t
end
for _,kind in {"Toggle","Slider","Dropdown","MultiDropdown","Textbox","Keybind","ColorPicker","Button","Label","Paragraph","Divider","Image"} do
	Section["Create"..kind]=function(self,o) return create(self,kind,o or {}) end
end
function Window:_queue()
	if self.Pending or self.Dead then return end
	self.Pending=true
	task.defer(function()
		self.Pending=false
		if not self.Dead then self:_draw() end
	end)
end
function Window:_navigate()
	self.Scroll.CanvasPosition=Vector2.zero
	self.Open=nil
	self.Binding=nil
	self.Settings=false
	self:_queue()
end
function Window:SetAccent(c)
	self.Accent=c
	self:_queue()
end
function Window:SetGemSize(name)
	assert(sizes[name],"Expected Small, Medium or Large")
	self.GemSize=name
	self:_gem()
end
function Window:Minimize(value)
	self.Minimized=value~=false
	self.Settings=false
	self.Open=nil
	self.Binding=nil
	self.Drag=nil
	self.Main.Visible=not self.Minimized
	self.Gem.Visible=self.Minimized
	self:_queue()
end
function Window:Restore() self:Minimize(false) end
function Window:Destroy()
	if self.Dead then return end
	self.Dead=true
	for _,c in self.Connections do c:Disconnect() end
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
	local d=sizes[self.GemSize]
	local g=self.Gem
	g:ClearAllChildren()
	local s=self.Root.AbsoluteSize
	local w=math.ceil(d*1.42)
	local pos=self.GemPos or Vector2.new(16,math.floor((s.Y-w)/2))
	self.GemPos=Vector2.new(math.clamp(pos.X,0,math.max(0,s.X-w)),math.clamp(pos.Y,0,math.max(0,s.Y-w)))
	place(g,self.GemPos.X,self.GemPos.Y,w,w)
	local face=box(g,(w-d)/2,(w-d)/2,d,d,Color3.new(1,1,1),math.round(d*.25))
	face.Rotation=45
	outline(face,self.Accent:Lerp(bg,.32))
	make("UIGradient",face,{Color=ColorSequence.new(self.Accent:Lerp(rgb(19,33,57),.69),rgb(8,19,36)),Rotation=35})
	local mark=math.floor(d*.64)
	logo(g,self.Options.Logo,(w-mark)/2,(w-mark)/2,mark)
end
local function chip(p,s,x,y,w,h,selected,accent,cb)
	local b=box(p,x,y,w,h,if selected then panel:Lerp(accent,.2) else rgb(39,41,50),7,cb)
	label(b,s,4,0,w-8,h,if selected then accent else ink,12,true,true)
	return b
end
local function row(win,p,c,y,w)
	c.Paint=nil
	if c.Hidden then return 0 end
	local k,o=c.Kind,c.Options
	local x=12
	local title=o.Title or ""
	local a=win.Accent
	local h=if Input.TouchEnabled then 46 else 40
	if k=="Divider" then box(p,x,y+6,w,1,line) return 13 end
	if k=="Image" then
		picture(p,o.Image,x,y+4,w,o.Height or 86)
		return (o.Height or 86)+8
	end
	if k=="Label" or k=="Paragraph" then
		local n=measure(title,w,13)
		label(p,title,x,y+4,w,n,if k=="Label" then dim else ink,13,k=="Paragraph",false,true)
		return n+8
	end
	if k=="Button" then
		local n=math.max(h,measure(title,w-10)+16)
		local b=box(p,x,y+4,w,n-8,a,7,function() if o.Callback then task.spawn(o.Callback) end end)
		label(b,title,5,0,w-10,n-8,bg,13,true,true,true)
		return n
	end
	local dropdown=k=="Dropdown" or k=="MultiDropdown"
	local small=k=="Toggle" or k=="ColorPicker"
	local cw=if small then 36 elseif k=="Slider" then 66 else math.min(132,math.floor(w*.53))
	local stacked=not small and k~="Slider" and (w<215 or measure(title,w-cw-10)>33)
	local tw=if stacked then w else w-cw-10
	local th=measure(title,tw)
	local hh=if stacked then th+6 else math.max(h,th+8)
	label(p,title,x,y,tw,hh,dim,13,false,false,true)
	if stacked then cw=w end
	local cx=x+w-cw
	local cy=if stacked then y+hh else y+math.floor((hh-30)/2)
	local total=hh+(if stacked then 38 else 0)
	if k=="Toggle" then
		local b=box(p,x,y,w,hh,nil,nil,function() c:Set(not c.Value) end)
		local rail=box(b,w-36,(hh-20)/2,36,20,line,10)
		local knob=box(rail,3,3,14,14,ink,7)
		local function paint(animate)
			rail.BackgroundColor3=if c.Value then a else rgb(68,70,82)
			knob.BackgroundColor3=if c.Value then bg else ink
			local pos=px(if c.Value then 19 else 3,3)
			if animate and not win.ReduceMotion then
				Tween:Create(knob,TweenInfo.new(.12),{Position=pos}):Play()
			else knob.Position=pos end
		end
		paint(false)
		c.Paint=function() paint(true) end
	elseif k=="Slider" then
		local out=label(p,"",cx,y,cw,hh,a,12,true,true)
		local hit=box(p,x,y+hh-7,w,26,nil,nil,function() end)
		local rail=box(hit,0,10,w,5,line,3)
		local fill=box(rail,0,0,1,5,a,3)
		local knob=box(hit,0,6,13,13,a,7)
		c.Paint=function()
			local f=math.clamp((c.Value-o.Min)/(o.Max-o.Min),0,1)
			out.Text=string.format("%.5g",c.Value)..(o.Suffix or "")
			fill.Size=px(math.round(f*w),5)
			knob.Position=px(math.round(f*(w-13)),6)
		end
		c.Paint()
		local function slide(pos)
			local f=math.clamp((pos.X-hit.AbsolutePosition.X)/math.max(1,hit.AbsoluteSize.X),0,1)
			c:Set(o.Min+(o.Max-o.Min)*f)
		end
		hit.InputBegan:Connect(function(i) if pointer(i) then slide(i.Position) end end)
		win:_drag(hit,slide)
		total+=22
	elseif k=="Textbox" then
		local field=make("TextBox",p,{Text=c.Value,PlaceholderText=o.Placeholder or "",ClearTextOnFocus=false,
			TextSize=12,Font=Enum.Font.Gotham,TextColor3=ink,BackgroundColor3=line,BorderSizePixel=0,ClipsDescendants=true})
		place(field,cx,cy,cw,30)
		make("UICorner",field,{CornerRadius=UDim.new(0,6)})
		c.Paint=function() field.Text=c.Value end
		field.FocusLost:Connect(function() c:Set(field.Text) end)
	elseif k=="Keybind" then
		chip(p,if win.Binding==c then "Press key" else c.Value.Name,cx,cy,cw,30,win.Binding==c,a,function()
			win.Binding=if win.Binding==c then nil else c
			win:_queue()
		end)
	elseif dropdown or k=="ColorPicker" then
		local function toggle()
			win.Open=if win.Open==c then nil else c
			win:_queue()
		end
		if dropdown then
			local s=if k=="MultiDropdown" then table.concat(c.Value,", ") else c.Value
			local b=box(p,cx,cy,cw,30,rgb(38,40,49),6,toggle)
			label(b,if s=="" then "Select..." else s,8,0,cw-28,30,ink,12)
			label(b,if win.Open==c then "−" else "+",cw-21,0,18,30,a,14,true,true)
		else
			outline(box(p,cx+4,cy+3,32,24,c.Value,7,toggle))
		end
		if win.Open==c then
			if dropdown then
				for _,item in o.Items do
					local multi=k=="MultiDropdown"
					local selected=if multi then table.find(c.Value,item)~=nil else item==c.Value
					local n=math.max(36,measure(item,w-20)+12)
					local option=box(p,x,y+total,w,n-3,if selected then panel:Lerp(a,.22) else line,6,function()
						if multi then
							local list=c:Get()
							local idx=table.find(list,item)
							if idx then table.remove(list,idx) else table.insert(list,item) end
							c:Set(list)
						else
							win.Open=nil
							c:Set(item)
							win:_queue()
						end
					end)
					label(option,item,8,0,w-16,n-3,if selected then a else ink,13,false,false,true)
					total+=n
				end
			else
				for i,color in o.Colors or palette do
					local per=math.max(1,math.floor(w/36))
					local b=box(p,x+(i-1)%per*36,y+total+math.floor((i-1)/per)*36,30,30,color,15,function()
						win.Open=nil
						c:Set(color)
						win:_queue()
					end)
					if color==c.Value then outline(b,ink) end
				end
				total+=36*math.ceil(#(o.Colors or palette)/math.max(1,math.floor(w/36)))
			end
		end
	end
	if o.Description then
		local n=measure(o.Description,w,12)
		label(p,o.Description,x,y+total,w,n,dim,12,false,false,true)
		total+=n+6
	end
	return total
end
local function drawSection(win,parent,section,x,y,w)
	local o=section.Options
	local card=box(parent,x,y,w,1,panel,12)
	card.Name=o.Title
	outline(card)
	local h=math.max(44,measure(o.Title,w-65,15)+14)
	local head=box(card,0,0,w,h,nil,nil,function() section:SetCollapsed(not section.Collapsed) end)
	local badge=box(head,11,(h-24)/2,24,24,panel:Lerp(win.Accent,.13),7)
	icon(badge,o.Icon or "Star",0,0,24,24,win.Accent)
	label(head,o.Title,43,0,w-69,h,ink,14,true,false,true)
	label(head,if section.Collapsed then "+" else "−",w-29,0,22,h,dim,17,false,true)
	if not section.Collapsed then
		for _,c in section.Children do
			if not c.Hidden then
				if c.Kind~="Divider" then box(card,12,h,w-24,1,line) end
				h+=row(win,card,c,h,w-24)
			end
		end
		h+=7
	end
	card.Size=px(w,h)
	return h
end
local function strip(parent,items,current,x,y,w,h,accent)
	local widths,total={},0
	for i,t in items do
		local text=t.Options.Title
		widths[i]=math.max(68,Text:GetTextSize(text,13,Enum.Font.GothamBold,Vector2.new(2000,40)).X+22)
		total+=widths[i]+4
	end
	local actual=math.min(total+4,w)
	local s=scroll(parent)
	s.ScrollingDirection=Enum.ScrollingDirection.X
	s.ScrollBarThickness=2
	place(s,x+(w-actual)/2,y,actual,h)
	s.CanvasSize=px(total+4,0)
	local offset=4
	for i,t in items do
		chip(s,t.Options.Title,offset,2,widths[i],h-5,current==t,accent,function() t:Select() end)
		if current==t then s.CanvasPosition=Vector2.new(math.clamp(offset-(actual-widths[i])/2,0,math.max(0,total+4-actual)),0) end
		offset+=widths[i]+4
	end
end
function Window:_settings(l)
	local cover=box(self.Chrome,0,0,l.W,l.H,bg,14,function() self.Settings=false self:_queue() end)
	cover.BackgroundTransparency=.26
	local w=math.min(l.W-12,282)
	local h=math.min(l.H-12,241)
	local pane=box(cover,l.W-w-6,math.min(l.Header,l.H-h-6),w,h,panel,12)
	outline(pane)
	local s=scroll(pane)
	place(s,0,0,w,h)
	s.CanvasSize=px(0,230)
	label(s,"Window settings",14,0,w-60,40,ink,15,true)
	chip(s,"×",w-42,6,32,30,false,self.Accent,function() self.Settings=false self:_queue() end)
	label(s,"Gem size",14,38,w-28,22,dim,12)
	local bw=math.floor((w-36)/3)
	for i,n in {"Small","Medium","Large"} do
		chip(s,n,12+(i-1)*(bw+5),64,bw,34,self.GemSize==n,self.Accent,function()
			self:SetGemSize(n)
			self:_queue()
		end)
	end
	label(s,"Accent",14,104,w-28,22,dim,12)
	for i,col in palette do
		local b=box(s,14+(i-1)*39,131,30,30,col,15,function() self:SetAccent(col) end)
		if col==self.Accent then outline(b,ink) end
	end
	chip(s,if self.ReduceMotion then "Reduced motion: On" else "Reduced motion: Off",12,179,w-24,36,self.ReduceMotion,self.Accent,function()
		self.ReduceMotion=not self.ReduceMotion
		self:_queue()
	end)
end
function Window:_draw()
	local size=self.Root.AbsoluteSize
	if size.X<1 or size.Y<1 then return end
	local l=Veltara.Layout(size.X,size.Y)
	local w,h,bar=l.W,l.H,l.Header
	local a=self.Accent
	self:_gem()
	local old=self.Scroll.CanvasPosition.Y
	local sideOld=self.Side.CanvasPosition.Y
	for _,page in self.Children do
		for _,tab in page.Children do
			for _,section in tab.Children do
				for _,c in section.Children do c.Paint=nil end
			end
		end
	end
	self.Chrome:ClearAllChildren()
	self.Scroll:ClearAllChildren()
	self.Side:ClearAllChildren()
	local pos=self.Pos or (size-Vector2.new(w,h))/2
	place(self.Main,math.clamp(pos.X,0,math.max(0,size.X-w)),math.clamp(pos.Y,0,math.max(0,size.Y-h)),w,h)
	local chrome=self.Chrome
	chrome.Size=px(w,h)
	local head=box(chrome,0,0,w,bar,rgb(26,27,33),14)
	head.Active=true
	local origin
	self:_drag(head,function(_,delta)
		origin=origin or self.Main.AbsolutePosition-self.Root.AbsolutePosition
		self.Pos=Vector2.new(math.clamp(origin.X+delta.X,0,size.X-w),math.clamp(origin.Y+delta.Y,0,size.Y-h))
		self.Main.Position=px(self.Pos.X,self.Pos.Y)
	end,function() origin=nil end)
	logo(head,self.Options.Logo,15,(bar-28)/2,28)
	label(head,self.Options.Title or "VELTARA  02",52,0,w-151,bar,ink,15,true)
	if w>=490 then label(head,Players.LocalPlayer.DisplayName,w-235,0,133,bar,dim,12,false,true) end
	chip(head,"⚙",w-88,(bar-34)/2,34,34,false,a,function() self.Settings=not self.Settings self:_queue() end)
	chip(head,"−",w-46,(bar-34)/2,34,34,false,a,function() self:Minimize() end)
	box(chrome,0,bar-1,w,1,line)
	self.Side.Visible=l.Side>0
	if l.Side>0 then
		place(self.Side,0,bar,l.Side,h-bar-4)
		local y,last=6,nil
		for _,page in self.Children do
			local o=page.Options
			if o.Group and o.Group~=last then
				label(self.Side,string.upper(o.Group),16,y,l.Side-22,29,dim,11,true)
				last=o.Group
				y+=29
			end
			local active=page==self.Page
			local ph=math.max(38,measure(o.Title,l.Side-57)+12)
			local b=box(self.Side,8,y,l.Side-16,ph,if active then bg:Lerp(a,.16) else nil,8,function() page:Select() end)
			icon(b,o.Icon or "Star",5,0,22,ph,if active then a else dim)
			label(b,o.Title,30,0,l.Side-52,ph,if active then a else dim,13,false,false,true)
			y+=ph+4
		end
		resizeCanvas(self.Side,l.Side,y+8,h-bar-4,sideOld)
		box(chrome,l.Side,bar,1,h-bar,line)
	else
		strip(chrome,self.Children,self.Page,4,bar+2,w-8,40,a)
	end
	local page=self.Page
	if not page then return end
	local left=l.Side+l.Pad
	local tab=page.Tab
	local margin=if l.Body>=535 then 104 else 0
	if margin>0 then
		label(chrome,page.Options.Title,left,l.Top-46,margin-6,36,ink,17,true)
		chip(chrome,"Reset",left+l.Body-66,l.Top-44,65,32,false,a,function()
			if tab then
				for _,section in tab.Children do
					for _,c in section.Children do
						if c.Initial~=nil then c:Set(c.Initial) end
					end
				end
			end
			self:_navigate()
		end)
	end
	strip(chrome,page.Children,tab,left+margin,l.Top-43,l.Body-2*margin,38,a)
	place(self.Scroll,left,l.Top,l.Body,l.View)
	local heights={2,2}
	if page.Options.Banner then
		local o=page.Options.Banner
		local banner=box(self.Scroll,1,2,l.Body-7,95,Color3.new(1,1,1),11)
		make("UIGradient",banner,{Color=ColorSequence.new(rgb(12,25,52),a:Lerp(bg,.36)),Rotation=20})
		if o.Image then picture(banner,o.Image,l.Body-122,0,106,95) else logo(banner,self.Options.Logo,l.Body-94,19,56) end
		label(banner,o.Title,15,10,l.Body-130,40,ink,18,true,false,true)
		label(banner,o.Subtitle or "",15,49,l.Body-130,38,ink,12,false,false,true)
		heights={109,109}
	end
	if tab then
		for i,section in tab.Children do
			local col=if l.Cols==1 then 1 else section.Options.Column or (i-1)%2+1
			local x=1+(col-1)*(l.Column+12)
			heights[col]+=drawSection(self,self.Scroll,section,x,heights[col],l.Column)+12
		end
	end
	resizeCanvas(self.Scroll,l.Body,math.max(heights[1],heights[2]),l.View,old)
	if self.Settings then self:_settings(l) end
end

function Veltara:CreateWindow(options)
	options=options or {}
	local self=setmetatable({Options=options,Children={},Connections={},Accent=options.Accent or blue,
		GemSize=options.GemSize or "Small",ReduceMotion=options.ReduceMotion or false},Window)
	assert(sizes[self.GemSize],"Invalid GemSize")
	self.Window=self
	self.Gui=make("ScreenGui",options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"),{
		Name="VeltaraUI",ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ResetOnSpawn=false,
		DisplayOrder=options.DisplayOrder or 10,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	self.Root=box(self.Gui,0,0,1,1)
	self.Root.Size=UDim2.fromScale(1,1)
	self.Main=box(self.Root,0,0,1,1,bg,14)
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
	local function connect(signal,fn) table.insert(self.Connections,signal:Connect(fn)) end
	local gemStart
	self:_drag(self.Gem,function(_,delta)
		gemStart=gemStart or self.GemPos
		if delta.Magnitude>5 then self.Moved=true end
		if self.Moved then
			local limit=self.Root.AbsoluteSize-self.Gem.AbsoluteSize
			self.GemPos=Vector2.new(math.clamp(gemStart.X+delta.X,0,math.max(0,limit.X)),math.clamp(gemStart.Y+delta.Y,0,math.max(0,limit.Y)))
			self.Gem.Position=px(self.GemPos.X,self.GemPos.Y)
		end
	end,function() gemStart=nil end)
	self.Gem.InputBegan:Connect(function(i) if pointer(i) then self.Moved=false end end)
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
	connect(Input.InputBegan,function(i,processed)
		if i.UserInputType~=Enum.UserInputType.Keyboard or Input:GetFocusedTextBox() then return end
		if self.Binding then
			local c=self.Binding
			self.Binding=nil
			if i.KeyCode~=Enum.KeyCode.Escape then c:Set(i.KeyCode) end
			self:_queue()
		elseif not processed then
			if i.KeyCode==options.ToggleKey then self:Minimize(not self.Minimized) return end
			for _,page in self.Children do
				for _,tab in page.Children do
					for _,section in tab.Children do
						for _,c in section.Children do
							if c.Kind=="Keybind" and c.Value==i.KeyCode and c.Options.OnPressed then task.spawn(c.Options.OnPressed) end
						end
					end
				end
			end
		end
	end)
	connect(self.Root:GetPropertyChangedSignal("AbsoluteSize"),function()
		self.Pos=nil
		self.Drag=nil
		self:_queue()
	end)
	connect(self.Gui.Destroying,function()
		self.Dead=true
		for _,c in self.Connections do c:Disconnect() end
	end)
	self:_queue()
	return self
end
return Veltara

end)()
local window = VeltaraUI:CreateWindow({
	Title = "VELTARA  02",
	ToggleKey = Enum.KeyCode.RightShift,
	-- Logo = "rbxassetid://YOUR_UPLOADED_IMAGE_ID",
	-- Defaults: Accent = Color3.fromRGB(96,180,255), GemSize = "Small"
})
local function log(name)
	return function(value)
		print("[Veltara]",name,if type(value)=="table" then table.concat(value,", ") else value)
	end
end

local home=window:CreatePage({Title="Dashboard",Group="Home",Icon="Home",
	Banner={Title="Veltara Hub",Subtitle="Prism Blue • Component gallery"}})
local overview=home:CreateTab({Title="Overview"})
local quick=overview:CreateSection({Title="Quick settings",Icon="Star"})
quick:CreateToggle({Title="Notifications",Default=true,Callback=log("Notifications")})
quick:CreateButton({Title="Minimize to Gem",Callback=function() window:Minimize() end})
local about=overview:CreateSection({Title="Welcome",Icon="i"})
about:CreateParagraph({Title="Click the gear to change the accent or Gem size. Drag the header or the Gem to reposition it."})
about:CreateLabel({Title="Right Shift toggles the window on PC."})

local event=window:CreatePage({Title="Event",Group="Game",Icon="Star"})
local winter=event:CreateTab({Title="Winter"})
local rewards=event:CreateTab({Title="Rewards"})
local shop=event:CreateTab({Title="Shop"})
local forge=winter:CreateSection({Title="Forge Warmth",Icon="Star",Column=1})
forge:CreateToggle({Title="Auto claim",Default=true,Callback=log("Auto claim")})
forge:CreateDropdown({Title="Claim interval",Items={"5 minutes","10 minutes","30 minutes"},Callback=log("Interval")})
forge:CreateToggle({Title="Notify on claim",Callback=log("Notify")})
forge:CreateLabel({Title="Collect warmth when the reward is ready."})
local armor=winter:CreateSection({Title="Armor",Icon="Shield",Column=2})
armor:CreateToggle({Title="Auto upgrade",Callback=log("Upgrade")})
armor:CreateDropdown({Title="Armor name",Items={"Select armor","Frost Guard","Snowbound"},Callback=log("Armor")})
armor:CreateToggle({Title="Keep equipped",Default=true,Callback=log("Equip")})
armor:CreateLabel({Title="Choose the armor to upgrade during the event."})
local gift=winter:CreateSection({Title="Gift Pulls",Icon="Gift"})
gift:CreateDropdown({Title="Pull amount",Items={"1 × 100 stars","5 × 100 stars"},Callback=log("Pull")})
gift:CreateDropdown({Title="Stop on reward",Items={"Any rare","Legendary","Never"},Callback=log("Stop")})
gift:CreateToggle({Title="Auto pull",Callback=log("Auto pull")})
gift:CreateSlider({Title="Save stars",Min=0,Max=100,Default=35,Suffix="%",Callback=log("Save")})
local items=winter:CreateSection({Title="Christmas Shop",Icon="Bag"})
items:CreateDropdown({Title="Shop item",Items={"Snowflake","Gift box","Winter key"},Callback=log("Item")})
items:CreateDropdown({Title="Quantity",Items={"1 item","5 items","10 items"},Callback=log("Quantity")})
items:CreateToggle({Title="Auto purchase",Callback=log("Purchase")})
items:CreateSlider({Title="Star budget",Min=0,Max=100,Default=65,Suffix="%",Callback=log("Budget")})

local wish=rewards:CreateSection({Title="Santa’s Wish"})
wish:CreateMultiDropdown({Title="Wish ore",Items={"Ancientite","Moonstone","Quartz","Eclipse crystal"},Default={"Quartz"},Callback=log("Ores")})
wish:CreateToggle({Title="Notify when ready",Default=true,Callback=log("Wish")})
local daily=rewards:CreateSection({Title="Daily Gifts"})
daily:CreateTextbox({Title="Reminder",Placeholder="Enter message",Callback=log("Reminder")})
daily:CreateButton({Title="View shop",Callback=function() shop:Select() end})
local order=shop:CreateSection({Title="Order details"})
local amount=order:CreateSlider({Title="Quantity",Min=1,Max=20,Step=1,Default=3,Callback=log("Units")})
order:CreateButton({Title="Reset quantity",Callback=function() amount:Set(3) end})
shop:CreateSection({Title="Preview"}):CreateButton({Title="Print order",Callback=function() print("Preview only:",amount:Get()) end})

local display=window:CreatePage({Title="Display",Icon="Display"})
local hud=display:CreateTab({Title="HUD"})
local status=hud:CreateSection({Title="Player HUD"})
local health=status:CreateToggle({Title="Health bar",Default=true,Callback=log("Health")})
status:CreateToggle({Title="Stamina bar",Default=true,Callback=log("Stamina")})
status:CreateDivider()
status:CreateSlider({Title="HUD scale",Min=70,Max=120,Step=5,Default=100,Suffix="%",Callback=log("Scale")})
local preview=hud:CreateSection({Title="Image preview"})
preview:CreateImage({Image="rbxasset://textures/ui/GuiImagePlaceholder.png",Height=84})
preview:CreateLabel({Title="Replace Image with your own Roblox image ID."})
for _,name in {"Camera","Lighting","Effects"} do
	local tab=display:CreateTab({Title=name})
	tab:CreateSection({Title=name}):CreateSlider({Title="Intensity",Min=0,Max=1,Step=.05,Default=.5,Callback=log(name)})
	tab:CreateSection({Title="Preferences"}):CreateToggle({Title="Enabled",Default=true,Callback=log(name)})
end
local audio=window:CreatePage({Title="Audio",Icon="♫"}):CreateTab({Title="Mixer"})
audio:CreateSection({Title="Volume"}):CreateSlider({Title="Master",Min=0,Max=100,Default=80,Suffix="%",Callback=log("Volume")})
audio:CreateSection({Title="Output"}):CreateToggle({Title="Mute",Callback=log("Mute")})
local controls=window:CreatePage({Title="Controls",Icon="Controls"}):CreateTab({Title="Input"})
controls:CreateSection({Title="Keyboard"}):CreateKeybind({Title="Toggle health",Default=Enum.KeyCode.H,Callback=log("Key"),
	OnPressed=function() health:Set(not health:Get()) end})
controls:CreateSection({Title="Touch"}):CreateButton({Title="Toggle health",Callback=function() health:Set(not health:Get()) end})
local style=window:CreatePage({Title="Interface",Group="System",Icon="Layers"}):CreateTab({Title="Appearance"})
local theme=style:CreateSection({Title="Theme"})
theme:CreateColorPicker({Title="Accent",Callback=function(color) window:SetAccent(color) end})
theme:CreateDropdown({Title="Gem size",Items={"Small","Medium","Large"},Callback=function(size) window:SetGemSize(size) end})
local info=style:CreateSection({Title="Component API"})
local note=info:CreateParagraph({Title="Controls can be updated with Set, read with Get, or hidden with SetVisible."})
info:CreateToggle({Title="Show hint",Default=true,Callback=function(v) note:SetVisible(v) end})
local access=window:CreatePage({Title="Access",Icon="✓"}):CreateTab({Title="Text"})
access:CreateSection({Title="Long labels"}):CreateToggle({Title="Tampilkan pemberitahuan ketika hadiah musiman sudah tersedia",Description="Contoh teks panjang yang membungkus mengikuti lebar layar.",Callback=log("Long label")})
access:CreateSection({Title="Navigation"}):CreateButton({Title="Back to Winter",Callback=function() winter:Select() end})
winter:Select()

return window
