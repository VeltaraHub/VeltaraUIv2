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
local ink, dim, bg, panel, line = rgb(244,246,252), rgb(182,188,209), rgb(17,17,24), rgb(29,30,42), rgb(49,51,68)
local sizes = {Small=56, Medium=68, Large=80}
local palette = {blue,rgb(110,225,185),rgb(255,186,115),rgb(193,160,255),rgb(255,140,172)}
-- One animation per target. Reversals start at the current value.
local active=setmetatable({},{__mode="kv"})
local function move(win,obj,seconds,goal,delay,done)
	local prior=active[obj]
	if prior then
		active[obj]=nil
		prior:Cancel()
	end
	if win.ReduceMotion or seconds<=0 then
		for key,value in goal do obj[key]=value end
		if done then done() end
		return
	end
	local flying=(obj==win.Main or obj==win.Scale) and win.Flying
	local style=if flying then Enum.EasingStyle.Sine else Enum.EasingStyle.Cubic
	local direction=if flying and win.Minimized then Enum.EasingDirection.InOut else Enum.EasingDirection.Out
	local tween=Tween:Create(obj,TweenInfo.new(seconds,style,direction,0,false,delay or 0),goal)
	active[obj]=tween
	tween.Completed:Once(function(state)
		if active[obj]~=tween then return end
		active[obj]=nil
		if state==Enum.PlaybackState.Completed and not win.Dead and done then done() end
	end)
	tween:Play()
end
local function feedback(win,b,accent)
	local marks=nil
	local base,opacity=b.BackgroundColor3,b.BackgroundTransparency
	local inside,down=false,false
	local function update()
		local t=if down then .25 elseif inside then .13 else 0
		if not marks then
			marks={}
			for _,child in b:GetChildren() do
				if child.Name=="Icon" and child:IsA("Frame") then
					for _,part in child:GetChildren() do
						if part:IsA("Path2D") then
							table.insert(marks,{Path=part,Base=part.Color3,Weight=part.Thickness})
						end
					end
				end
			end
		end
		for _,mark in marks do
			local tint=if down then ink elseif inside then accent or win.Accent else mark.Base
			move(win,mark.Path,if down then .08 else .17,{
				Color3=tint,Thickness=mark.Weight+(if down then .45 elseif inside then .22 else 0),
			})
		end
		if b.Name=="Settings" and b:FindFirstChild("Icon") then
			move(win,b.Icon,.23,{Rotation=if down then 38 elseif inside then 22.5 else 0})
		end
		move(win,b,if down then .07 else .16,{
			BackgroundColor3=base:Lerp(accent or win.Accent,t),
			BackgroundTransparency=if t>0 then math.min(opacity,.6) else opacity,
		})
	end
	b.MouseEnter:Connect(function() inside=true update() end)
	b.MouseLeave:Connect(function() inside=false down=false update() end)
	b.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			down=true update()
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			down=false
			if i.UserInputType==Enum.UserInputType.Touch then inside=false end
			update()
		end
	end)
end
local function finish(win)
	if not win.Flying and not win.Intro then return end
	win.Intro=nil
	win.Flying=nil
	move(win,win.Scale,0,{Scale=1})
	move(win,win.Main,0,{Position=win.Rest})
	win.Main.Visible=not win.Minimized
	win.Gem.Visible=win.Minimized==true
	win.Main.Interactable=true
end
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
		TextSize=size or 13,Font=if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium,
		TextXAlignment=if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
		TextWrapped=wrap or false,TextTruncate=if wrap then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd})
	return place(o,x,y,w,h)
end
local function measure(s,width,size)
	return Text:GetTextSize(s,size or 13,Enum.Font.GothamMedium,Vector2.new(math.max(1,width-4),10000)).Y+6
end
local function picture(p,id,x,y,w,h)
	return place(make("ImageLabel",p,{BackgroundTransparency=1,Image=id,ScaleType=Enum.ScaleType.Fit}),x,y,w,h)
end
-- Prism icons use a shared 24-unit grid. A curve stores two handles and its end.
local function loop(...)
	local path={...}
	path.closed=true
	return path
end
local function circle(x,y,r)
	local k=r*.552285
	return loop(x,y-r,{x+k,y-r,x+r,y-k,x+r,y},{x+r,y+k,x+k,y+r,x,y+r},
		{x-k,y+r,x-r,y+k,x-r,y},{x-r,y-k,x-k,y-r,x,y-r})
end
local function rect(x,y,w,h,r)
	local u,v=x+w,y+h
	local k=r*.45
	return loop(x+r,y,u-r,y,{u-k,y,u,y+k,u,y+r},u,v-r,{u,v-k,u-k,v,u-r,v},
		x+r,v,{x+k,v,x,v-k,x,v-r},x,y+r,{x,y+k,x+k,y,x+r,y})
end
local paths={
	Sidebar={rect(2.5,3.5,19,17,3),{9,4,9,20}},
	Expand={{3,9,3,5,{3,4,4,3,5,3},9,3},{15,3,19,3,{20,3,21,4,21,5},21,9},
		{21,15,21,19,{21,20,20,21,19,21},15,21},{9,21,5,21,{4,21,3,20,3,19},3,15}},
	Close={{5,5,19,19},{19,5,5,19}},
	Minus={{4,12,20,12}},
	Down={{5,9,12,16,19,9}},
	Right={{9,5,16,12,9,19}},
	Bell={loop(5,11,{5,6,7.5,3,12,3},{16.5,3,19,6,19,11},{19,14,20,15,21,17},3,17,{4,15,5,14,5,11}),
		{9.5,20,{10.5,22,13.5,22,14.5,20}}},
	Home={loop(3,10,10.5,3.5,{11.5,2.6,12.5,2.6,13.5,3.5},21,10,21,18,
		{21,20,20,21,18,21},15,21,15,14,9,14,9,21,6,21,{4,21,3,20,3,18})},
	Dashboard={rect(3,3,7,7,1.6),rect(14,3,7,7,1.6),rect(3,14,7,7,1.6),rect(14,14,7,7,1.6)},
	Star={loop(10,3,{11,10,12,11,18,12},{12,13,11,14,10,21},{9,14,8,13,2,12},{8,11,9,10,10,3}),
		{19,2,19,8},{16,5,22,5}},
	Display={rect(2,3,20,14,2.5),{12,17,12,21},{7,21,17,21}},
	Controls={{2,6,5,6},{11,6,22,6},circle(8,6,2.7),{2,17,13,17},{19,17,22,17},circle(16,17,2.7)},
	Gift={rect(2,8,20,5,1.3),{4,13,4,21,20,21,20,13},{12,8,12,21},
		{12,8,{1,9,5,-5,12,8},{19,-5,23,9,12,8}}},
	Bag={loop(4,7,20,7,21,19,{21,20,20,21,19,21},5,21,{4,21,3,20,3,19}),
		{8,10,8,6,{8,1,16,1,16,6},16,10}},
	Shield={loop(12,2,{15,4,18,5,21,5},21,10,{21,16,17,20,12,22},{7,20,3,16,3,10},3,5,{6,5,9,4,12,2})},
	Layers={loop(2,7,12,2,22,7,12,12),{2,12,12,17,22,12},{2,17,12,22,22,17}},
	Info={circle(12,12,9.5),{12,11,12,17},{12,7,12,8}},
	Audio={{3,10,3,14},{7.5,6,7.5,18},{12,2,12,22},{16.5,8,16.5,16},{21,5,21,19}},
	Check={circle(12,12,9.5),{7,12,10.5,15.5,17,9}},
	Search={circle(10.5,10.5,7.5),{16,16,21.5,21.5}},
	Reset={{3,4,3,10,9,10},{3,10,{5,1,19,0,21,10},{24,21,9,25,4,17}}},
	Player={circle(12,7,4.3),{3,21,{3,12,21,12,21,21}}},
	Flame={loop(11,2,{23,9,22,21,12,22},{5,22,1,14,7,8},{7,10,8,11,9,12},{11,9,12,6,11,2})},
	Eye={loop(2,12,{7,2,17,2,22,12},{17,22,7,22,2,12}),circle(12,12,3)},
	Settings={circle(12,12,3.4)},
	Camera={loop(3,7,7,7,9,4,15,4,17,7,21,7,{22,7,22,8,22,9},22,18,{22,20,21,20,20,20},4,20,{2,20,2,19,2,18},2,9,{2,8,2,7,3,7}),circle(12,13,3.8)},
	Folder={loop(2,6,{2,4,3,4,5,4},9,4,12,7,20,7,{22,7,22,8,22,10},22,18,{22,20,21,20,19,20},4,20,{2,20,2,19,2,17})},
	Clock={circle(12,12,9.5),{12,6,12,12,16,15}},
	Target={circle(12,12,8),circle(12,12,3),{12,1,12,5},{12,19,12,23},{1,12,5,12},{19,12,23,12}},
	Box={loop(3,7,12,2,21,7,21,17,12,22,3,17),{3,7,12,12,21,7},{12,12,12,22},{7.5,4.5,16.5,9.5}},
	Map={loop(2,6,8,3,16,6,22,3,22,18,16,21,8,18,2,21),{8,3,8,18},{16,6,16,21}},
	Location={loop(12,22,{9,19,4,14,4,10},{4,-.5,20,-.5,20,10},{20,14,15,19,12,22}),circle(12,10,2.8)},
	Tasks={rect(4,3,16,18,2.5),{8,8,16,8},{8,12,16,12},{8,16,12,16}},
	Mining={{3,21,15,9},{5,6,{10,1,14,2,18,6},{22,10,22,15,18,19},{17,13,11,7,5,6}}},
	Sword={loop(7,14,18,3,21,3,21,6,10,17),{4,11,13,20},{8,16,3,21}},
	Keyboard={rect(2,5,20,14,2),{7,15,17,15},{6,10,7,10},{10,10,11,10},{14,10,15,10},{18,10,19,10}},
	Link={{10,13,{14,17,17,12,20,9},{25,4,18,-1,14,4},12,6},{14,11,{10,7,7,12,4,15},{-1,20,6,25,10,20},12,18}},
	Bolt={loop(14,2,4,14,11,14,10,22,20,10,13,10)},
}
local gear=loop()
for i=0,7 do
	for j,radius in {8.1,10.3,10.3,8.1} do
		local angle=(i+(j-2.5)*.23)*math.pi/4
		table.insert(gear,12+math.cos(angle)*radius)
		table.insert(gear,12+math.sin(angle)*radius)
	end
end
table.insert(paths.Settings,gear)
local aliases={["⚙"]="Settings",["♫"]="Audio",["✓"]="Check",["×"]="Close",i="Info",
	Inventory="Box",Quest="Tasks",Shop="Bag",Event="Star",Teleport="Location",Forge="Flame",Visual="Eye",Music="Audio",
	Gear="Settings",Monitor="Display",User="Player",Sliders="Controls",Sparkles="Star",
	["chevron-down"]="Down",["chevron-right"]="Right",["shopping-bag"]="Bag"}
for name in paths do aliases[string.lower(name)]=name end
local names={}
for key,val in aliases do names[string.lower(key)]=val end
function Veltara.GetIcons()
	local result={}
	for name in paths do table.insert(result,name) end
	table.sort(result)
	return result
end

local compiled={}
local function compileStroke(stroke)
	local nodes={{stroke[1],stroke[2]}}
	local i=3
	while i<=#stroke do
		local part=stroke[i]
		if type(part)=="table" then
			local prev=nodes[#nodes]
			prev[5],prev[6]=part[1]-prev[1],part[2]-prev[2]
			table.insert(nodes,{part[5],part[6],part[3]-part[5],part[4]-part[6]})
			i+=1
		else
			table.insert(nodes,{part,stroke[i+1]})
			i+=2
		end
	end
	if stroke.closed and nodes[1][1]==nodes[#nodes][1] and nodes[1][2]==nodes[#nodes][2] then
		local last=table.remove(nodes)
		nodes[1][3],nodes[1][4]=last[3],last[4]
	end
	local points={}
	for _,n in nodes do
		table.insert(points,Path2DControlPoint.new(UDim2.fromScale(n[1]/24,n[2]/24),
			UDim2.fromScale((n[3] or 0)/24,(n[4] or 0)/24),UDim2.fromScale((n[5] or 0)/24,(n[6] or 0)/24)))
	end
	return points
end
local function icon(p,name,x,y,w,h,color)
	name=names[string.lower(tostring(name))] or name
	local strokes=paths[name]
	if not strokes then
		if type(name)=="string" and string.match(name,"^rbxassetid://%d+$") then
			local img=picture(p,name,x+(w-18)/2,y+(h-18)/2,18,18)
			img.ImageColor3=color
			return img
		end
		return label(p,tostring(name),x,y,w,h,color,15,true,true)
	end
	local small=name=="Down" or name=="Right"
	local d=if small or name=="Reset" then 16 else 20
	local holder=box(p,x+w/2,y+h/2,d,d,nil)
	holder.AnchorPoint=Vector2.new(.5,.5)
	holder.Name="Icon"
	for _,stroke in strokes do
		if not compiled[stroke] then compiled[stroke]=compileStroke(stroke) end
		local path=make("Path2D",holder,{Color3=color,Thickness=if small then 1.9 else 2,Closed=stroke.closed or false,Visible=true})
		path:SetControlPoints(compiled[stroke])
	end
	return holder
end
local function logo(p,id,x,y,d)
	if id and id~="" then
		picture(p,id,x-d*.31,y-d*.33,d*1.65,d*1.65)
		return
	end
	-- The gap, the four-point star and both facets share a single transparent surface.
	x,y=math.round(x),math.round(y)
	for i=0,d-1 do
		local t=(i+.5)/d
		local function span(left,right,c)
			local a,b=left*d,right*d
			if b<=a then return end
			local first,last=math.floor(a),math.ceil(b)
			local width=last-first
			local strip=box(p,x+first,y+i,width,1,c)
			if width==1 then
				strip.BackgroundTransparency=1-math.clamp(b-a,0,1)
			else
				local keys={NumberSequenceKeypoint.new(0,math.clamp((a-first)*1.55,0,1))}
				if width>=3 then
					table.insert(keys,NumberSequenceKeypoint.new(1.4/width,0))
					table.insert(keys,NumberSequenceKeypoint.new(1-1.4/width,0))
				end
				table.insert(keys,NumberSequenceKeypoint.new(1,math.clamp((last-b)*1.55,0,1)))
				make("UIGradient",strip,{Transparency=NumberSequence.new(keys)})
			end
		end
		if t<.72 then
			span(.52*t,math.min(.2+.52*t,.75-.52*t),rgb(250,252,255):Lerp(rgb(181,202,224),t))
		end
		span(math.max(.8-.52*t,.52*t-.04),1-.52*t,rgb(117,224,255):Lerp(rgb(15,146,223),t))
		if t<.29 then
			local half=math.max(.55/d,.15*(1-math.abs(2*i/math.floor(.29*d)-1))^2)
			span(.5-half,.5+half,ink)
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
function Veltara.Layout(width,height,custom,collapsed)
	local w=math.max(1,math.min(if custom then custom.X else 860,math.floor(width)-16))
	local h=math.max(1,math.min(if custom then custom.Y else 620,math.floor(height)-16))
	local narrow=w<600
	local side=if narrow then 0 elseif collapsed then 56 else math.clamp(math.floor(w*.2375),128,204)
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
	if self.Window.Reflow and self.Parent==self.Window.Displayed then
		self.Window.Reflow()
	else
		self.Window:_queue()
	end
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
	self:_queue()
end
function Window:SetGemSize(name)
	assert(sizes[name],"Expected Small, Medium or Large")
	self.GemSize=name
	self:_gem()
end
function Window:Minimize(value)
	local hide=value~=false
	if self.Dead or hide==(self.Minimized==true) then return end
	local redraw=self.Open or self.Binding or self.Modal or self.Settings
	self.Modal=nil
	self.Settings=false
	self.Open=nil
	self.Binding=nil
	if self.Drag and self.Drag.Finish then self.Drag.Finish() end
	self.Drag=nil
	if self.Intro then finish(self) end
	self.Minimized=hide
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
	move(self,self.Scale,duration,{Scale=if hide then ratio else 1},0,function()
		finish(self)
		if redraw then self:_queue() end
	end)
end
function Window:Restore() self:Minimize(false) end
function Window:Destroy()
	if self.Dead then return end
	self.Dead=true
	finish(self)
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
	local b=box(p,x,y,w,h,if selected then panel:Lerp(accent,.2) else rgb(39,41,50),7,cb)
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
local function row(win,p,c,y,w)
	if c.Hidden then return 0 end
	local k,o=c.Kind,c.Options
	local x=12
	local title=o.Title or ""
	local a=win.Accent
	local h=if Input.TouchEnabled then 44 else 39
	if k=="Divider" then box(p,x,y+6,w,1,line) return 13 end
	if k=="Image" then
		picture(p,o.Image,x,y+4,w,o.Height or 86)
		return (o.Height or 86)+8
	end
	if k=="Label" or k=="Paragraph" then
		local offset=if o.Icon then 29 else 0
		local n=math.max(32,measure(title,w-offset,13))
		if o.Icon then icon(p,o.Icon,x,y+4,20,n,a) end
		label(p,title,x+offset,y+4,w-offset,n,if k=="Label" then dim else ink,13,k=="Paragraph",false,true)
		return n+8
	end
	if k=="Button" then
		local n=math.max(h,measure(title,w-10)+16)
		local b=box(p,x,y+4,w,n-8,panel:Lerp(a,.13),7,function() if o.Callback then task.spawn(o.Callback) end end)
		outline(b,panel:Lerp(a,.32))
		feedback(win,b)
		label(b,title,5,0,w-10,n-8,ink,13,true,true,true)
		return n
	end
	local dropdown=k=="Dropdown" or k=="MultiDropdown"
	local small=k=="Toggle" or k=="ColorPicker"
	local cw=if small then 36 elseif k=="Slider" then 66 else math.min(132,math.floor(w*.53))
	local stacked=not small and k~="Slider" and (w<215 or measure(title,w-cw-10)>33)
	local tw=if stacked then w else w-cw-10
	local th=measure(title,tw)
	local hh=if stacked then th+6 else math.max(h,th+8)
	label(p,title,x,y,tw,hh,ink,13,false,false,true)
	if stacked then cw=w end
	local cx=x+w-cw
	local cy=if stacked then y+hh else y+math.floor((hh-30)/2)
	local total=hh+(if stacked then 38 else 0)
	if k=="Toggle" then
		local b=box(p,x,y,w,hh,nil,nil,function() c:Set(not c.Value) end)
		local rail=box(b,w-36,(hh-20)/2,36,20,line,10)
		local knob=box(rail,3,3,14,14,ink,7)
		local function paint(animate)
			local t=if animate then .18 else 0
			move(win,rail,t,{BackgroundColor3=if c.Value then a else rgb(65,70,87)})
			move(win,knob,t,{Position=px(if c.Value then 19 else 3,3),BackgroundColor3=if c.Value then bg else ink})
		end
		paint(false)
		c.Paint=function() paint(true) end
	elseif k=="Slider" then
		local pill=box(p,cx,y+(hh-23)/2,cw,23,panel:Lerp(a,.105),7)
		local out=label(pill,"",0,0,cw,23,a,12,true,true)
		local hit=box(p,x,y+hh-7,w,26,nil,nil,function() end)
		local rail=box(hit,0,10,w,5,line,3)
		local fill=box(rail,0,0,1,5,a,3)
		local knob=box(hit,0,6,13,13,a,7)
		box(knob,4,4,5,5,ink,3)
		local first=true
		c.Paint=function()
			local f=math.clamp((c.Value-o.Min)/(o.Max-o.Min),0,1)
			out.Text=string.format("%.5g",c.Value)..(o.Suffix or "")
			local t=if first or win.Drag then 0 else .15
			move(win,fill,t,{Size=px(math.round(f*w),5)})
			move(win,knob,t,{Position=px(math.round(f*(w-13)),6)})
			first=false
		end
		c.Paint()
		local function slide(pos)
			local f=math.clamp((pos.X-hit.AbsolutePosition.X)/math.max(1,hit.AbsoluteSize.X),0,1)
			c:Set(o.Min+(o.Max-o.Min)*f)
		end
		hit.InputBegan:Connect(function(i) if pointer(i) then first=true slide(i.Position) end end)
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
			local prev=win.Open
			win.Open=if prev==c then nil else c
			if prev and prev~=c and prev.Paint then prev.Paint() end
			if c.Paint then c.Paint() else win:_queue() end
		end
		if dropdown then
			local s=if k=="MultiDropdown" then table.concat(c.Value,", ") else c.Value
			local b=box(p,cx,cy,cw,30,rgb(36,39,53),7,toggle)
			outline(b,if win.Open==c then a else line)
			feedback(win,b)
			label(b,if s=="" then "Select..." else s,8,0,cw-28,30,ink,12)
			icon(b,if win.Open==c then "Right" else "Down",cw-21,0,18,30,a)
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
							if c.Value==item then toggle() else win.Open=nil c:Set(item) end
						end
					end)
					feedback(win,option)
					label(option,item,8,0,w-16,n-3,if selected then a else ink,13,false,false,true)
					total+=n
				end
			else
				for i,color in o.Colors or palette do
					local per=math.max(1,math.floor(w/36))
					local b=box(p,x+(i-1)%per*36,y+total+math.floor((i-1)/per)*36,30,30,color,15,function()
						if c.Value==color then toggle() else win.Open=nil c:Set(color) end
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
local function slideIn(win,pane,cover)
	pane.Active=true
	if win.ReduceMotion then return end
	local dest=pane.Position
	pane.Position=dest-px(0,12)
	cover.BackgroundTransparency=1
	move(win,cover,.16,{BackgroundTransparency=.32})
	move(win,pane,.2,{Position=dest})
end
local function drawSection(win,parent,section,x,w,col)
	local o=section.Options
	local card=box(parent,x,0,w,1,panel,12)
	card.Name=o.Title
	card.ClipsDescendants=true
	outline(card)
	make("UIGradient",card,{Color=ColorSequence.new(ink,rgb(214,220,238)),Rotation=75})
	local h=math.max(44,measure(o.Title,w-65,15)+14)
	local head=box(card,0,0,w,h,nil,8,function() section:SetCollapsed(not section.Collapsed) end)
	feedback(win,head)
	local badge=box(head,11,(h-24)/2,24,24,panel:Lerp(win.Accent,.15),7)
	icon(badge,o.Icon or "Star",0,0,24,24,win.Accent)
	label(head,o.Title,43,0,w-70,h,ink,14,true,false,true)
	local arrow=box(head,w-21,h/2,18,18,nil)
	arrow.AnchorPoint=Vector2.new(.5,.5)
	icon(arrow,"Down",0,0,18,18,dim)
	local rows={}
	for _,c in section.Children do
		if c.Hidden then continue end
		local slot=box(card,0,h,w,0,nil)
		slot.ClipsDescendants=true
		local item={Slot=slot}
		local function render()
			slot:ClearAllChildren()
			if c.Kind~="Divider" then box(slot,12,0,w-24,1,line).BackgroundTransparency=.35 end
			item.Height=row(win,slot,c,0,w-24)
		end
		render()
		if c.Kind=="Dropdown" or c.Kind=="MultiDropdown" or c.Kind=="ColorPicker" then
			c.Paint=function()
				render()
				if win.Reflow then win.Reflow() end
			end
		end
		table.insert(rows,item)
	end
	local function layout(y,duration)
		local height=h
		local function update(obj,props)
			for key,value in props do
				if obj[key]~=value or active[obj] then move(win,obj,duration,props) break end
			end
		end
		update(arrow,{Rotation=if section.Collapsed then -90 else 0})
		for _,item in rows do
			update(item.Slot,{Position=px(0,height),Size=px(w,item.Height)})
			height+=item.Height
		end
		height=if section.Collapsed then h else height+7
		update(card,{Position=px(x,y),Size=px(w,height)})
		return height
	end
	return {Layout=layout,Column=col}
end

local function sections(win,tab,l,base)
	local cards={}
	win.Displayed=tab
	if tab then
		for i,section in tab.Children do
			local col=if l.Cols==1 then 1 else section.Options.Column or (i-1)%2+1
			if col=="Left" then col=1 elseif col=="Right" then col=2 end
			local x=1+(col-1)*(l.Column+12)
			table.insert(cards,drawSection(win,win.Scroll,section,x,l.Column,col))
		end
	end
	local function reflow(instant)
		local heights={base,base}
		local t=if instant then 0 else .21
		for _,card in cards do
			local col=card.Column
			heights[col]+=card.Layout(heights[col],t)+12
		end
		local height=math.max(heights[1],heights[2])
		move(win,win.Scroll,t,{CanvasSize=px(0,height),Position=px(l.Side+l.Pad,l.Top)})
		return height
	end
	win.Reflow=reflow
	return reflow(true)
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
	s.Name="TabStrip"
	s.ScrollingDirection=Enum.ScrollingDirection.X
	s.ScrollBarThickness=2
	place(s,x+(w-actual)/2,y,actual,h)
	s.CanvasSize=px(total+4,0)
	local win=current and current.Window
	local group=current and current.Parent
	local offset=4
	for i,t in items do
		local selected=current==t
		if selected then
			local dest=px(offset,2)
			local size=px(widths[i],h-5)
			local marker=box(s,offset,2,widths[i],h-5,panel:Lerp(accent,.20),8)
			marker.Name="Indicator"
			outline(marker,panel:Lerp(accent,.37))
			local prev=group.Marker
			if prev and prev.Width==actual and win.Enter then
				marker.Position=prev.Pos
				marker.Size=prev.Size
				move(win,marker,.22,{Position=dest,Size=size})
			end
			group.Marker={Pos=dest,Size=size,Width=actual}
			s.CanvasPosition=Vector2.new(math.clamp(offset-(actual-widths[i])/2,0,math.max(0,total+4-actual)),0)
		end
		local button=box(s,offset,2,widths[i],h-5,nil,8,function() t:Select() end)
		label(button,t.Options.Title,2,0,widths[i]-4,h-5,if selected then accent else dim,13,true,true)
		if win then feedback(win,button) end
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
	slideIn(self,pane,cover)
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
local function textWidth(s,size)
	return Text:GetTextSize(s,size,Enum.Font.GothamBold,Vector2.new(10000,100)).X
end

function Window:Notify(title,message)
	table.insert(self.Inbox,1,{Title=title,Text=message or ""})
	if #self.Inbox>12 then table.remove(self.Inbox) end
	self.Unread=true
	self:_queue()
end

local function overlay(win,l)
	local cover=box(win.Chrome,0,0,l.W,l.H,bg,14,function() win.Modal=nil win:_queue() end)
	cover.BackgroundTransparency=.28
	local w=math.min(324,l.W-16)
	local close=win.Modal=="Close"
	local h=math.min(if close then 126 else 250,l.H-16)
	local pane=box(cover,l.W-w-8,math.min(l.Header,l.H-h-6),w,h,panel,12)
	outline(pane)
	slideIn(win,pane,cover)
	label(pane,if close then "Close window?" else "Notifications",14,0,w-60,42,ink,15,true)
	local function cancel() win.Modal=nil win:_queue() end
	chip(pane,"×",w-42,6,32,30,false,win.Accent,cancel)
	if close then
		label(pane,"This will unload the interface.",14,39,w-28,28,dim,12)
		chip(pane,"Cancel",14,h-46,(w-38)/2,34,false,win.Accent,cancel)
		chip(pane,"Close",w/2+5,h-46,(w-38)/2,34,true,win.Accent,function() win:Destroy() end)
	else
		local list=scroll(pane)
		place(list,12,44,w-24,h-54)
		local y=0
		if #win.Inbox==0 then label(list,"No notifications yet",2,0,w-36,32,dim,13) end
		for _,item in win.Inbox do
			local n=measure(item.Title,w-38,15)
			label(list,item.Title,2,y,w-36,n,win.Accent,13,true,false,true)
			y+=n
			n=measure(item.Text,w-36,13)
			label(list,item.Text,2,y,w-36,n,ink,13,false,false,true)
			y+=n+10
		end
		list.CanvasSize=px(0,y)
	end
end

local function drawSidebar(win,l,chrome,sideOld)
	local side,bar,h,a=l.Side,l.Header,l.H,win.Accent
	win.Side.Visible=side>0
	if side==0 then
		strip(chrome,win.Children,win.Page,4,bar+2,l.W-8,40,a)
		return
	end
	local compact=side<100
	local search=not compact and h>=390
	local footer=not compact and h>=450
	local top=bar+(if search then 56 else 6)
	local view=h-top-(if footer then 62 else 7)
	place(win.Side,0,top,side,view)
	box(chrome,side,bar,1,h-bar,line)
	local function populate(query,old)
		win.Side:ClearAllChildren()
		local y,last=2,nil
		for _,page in win.Children do
			local o=page.Options
			local target=nil
			if query~="" and not string.find(string.lower(o.Title),query,1,true) then
				for _,t in page.Children do
					if string.find(string.lower(t.Options.Title),query,1,true) then target=t break end
				end
				if not target then continue end
			end
			if not compact and o.Group and o.Group~=last then
				label(win.Side,string.upper(o.Group),15,y,side-24,28,dim,11,true)
				last=o.Group
				y+=28
			end
			local active=page==win.Page
			local name=if target then o.Title.." / "..target.Options.Title else o.Title
			local ph=if compact then 40 else math.max(37,measure(name,side-60,14)+10)
			local b=box(win.Side,10,y,side-20,ph,if active then bg:Lerp(a,.155) else nil,7,function()
				win.Query=""
				if target then target:Select() else page:Select() end
			end)
			b.Name=o.Title
			feedback(win,b)
			if active then
				local edge=box(b,0,(ph-18)/2,3,18,a,2)
				if win.Enter and win.LastSideY and query=="" then
					local goal=edge.Position
					edge.Position=goal+px(0,win.LastSideY-y)
					move(win,edge,.22,{Position=goal})
					local color=b.BackgroundColor3
					b.BackgroundColor3=bg
					move(win,b,.19,{BackgroundColor3=color})
				end
				if query=="" then win.LastSideY=y end
			end
			icon(b,o.Icon or "Star",7,0,22,ph,if active then a else dim)
			if not compact then label(b,name,34,0,side-59,ph,if active then a else ink,13,active,false,true) end
			y+=ph+3
		end
		if y==2 then label(win.Side,"No matches",12,0,side-24,32,dim,12) end
		resizeCanvas(win.Side,side,y+4,view,old)
	end
	populate(if search then win.Query else "",sideOld)
	if search then
		local field=box(chrome,12,bar+12,side-24,34,panel,8)
		outline(field)
		icon(field,"Search",6,0,20,34,dim)
		local input=make("TextBox",field,{Name="Search",Text=win.Query,PlaceholderText="Search tabs",
			Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=ink,PlaceholderColor3=dim,
			BackgroundTransparency=1,ClearTextOnFocus=false,ClipsDescendants=true,TextXAlignment=Enum.TextXAlignment.Left})
		place(input,31,0,side-62,34)
		input:GetPropertyChangedSignal("Text"):Connect(function()
			win.Query=string.lower(input.Text)
			populate(win.Query,0)
		end)
	end
	if footer then
		box(chrome,14,h-60,side-28,1,line)
		label(chrome,win.Options.Footer or "Prism Blue",16,h-54,side-30,22,a,13,true)
		label(chrome,win.Options.FooterText or Players.LocalPlayer.DisplayName,16,h-32,side-30,19,dim,12)
	end
end

local function dashboard(win,l,page)
	local o=page.Options.Banner
	local w,a=l.Body-8,win.Accent
	local small=w<360
	local tw=w-(if small then 90 else 142)
	local title=o.Title or page.Options.Title
	local subtitle=o.Subtitle or ""
	local th=math.max(30,measure(title,tw,22))
	local sh=measure(subtitle,tw,13)
	local h=math.max(130,th+sh+68)
	local banner=box(win.Scroll,1,2,w,h,Color3.new(1,1,1),12)
	banner.Name="Banner"
	outline(banner,line)
	make("UIGradient",banner,{Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,rgb(14,24,45)),
		ColorSequenceKeypoint.new(.6,bg:Lerp(a,.18)),
		ColorSequenceKeypoint.new(1,bg:Lerp(a,.38)),
	}),Rotation=16})
	banner.ClipsDescendants=true
	local d=if small then 46 else 64
	local cx,cy=w-(if small then 40 else 78),math.floor(h/2)
	for i=1,3 do
		local r=d/2+i*18
		local ring=box(banner,cx-r,cy-r,r*2,r*2,nil,r)
		outline(ring,a).Transparency=.65+i*.08
	end
	for i=1,20 do
		local n=if i%6==0 then 3 else 1
		local star=box(banner,w-10-(i*47)%math.floor(w*.43),8+(i*71)%(h-16),n,n,ink,2)
		star.BackgroundTransparency=.32+.11*(i%5)
	end
	local badge=box(banner,16,16,math.min(133,w-32),22,bg:Lerp(a,.14),11)
	outline(badge,a).Transparency=.58
	label(badge,o.Badge or "VELTARA  /  PRISM",4,0,math.min(125,w-40),22,a,11,true,true)
	label(banner,title,16,45,tw,th,ink,20,true,false,true)
	label(banner,subtitle,16,51+th,tw,sh,dim,13,false,false,true)
	local tile=box(banner,cx-d/2,cy-d/2,d,d,rgb(17,24,39),16)
	outline(tile,panel:Lerp(a,.56))
	if o.Image then picture(tile,o.Image,4,4,d-8,d-8) else logo(tile,win.Options.Logo,d*.19,d*.19,math.floor(d*.62)) end
	if win.Enter and not win.ReduceMotion then
		local dest=tile.Position
		tile.Position=dest+px(10,0)
		move(win,tile,.36,{Position=dest})
	end
	local y=h+14
	local stats=o.Stats
	if stats==nil then
		local count=0
		for _,p in win.Children do count+=#p.Children end
		stats={{Title="Pages",Value=#win.Children},{Title="Tabs",Value=count},{Title="Gem",Value=win.GemSize},{Title="Layout",Value=l.Cols.." col"}}
	end
	if stats and #stats>0 then
		local cols=math.min(if w<465 then 2 else 4,#stats)
		local n=math.ceil(#stats/cols)*62
		local bar=box(win.Scroll,1,y,w,n,panel,10)
		bar.Name="Stats"
		outline(bar)
		for i,v in stats do
			local width=math.floor(w/cols)
			local x,sy=(i-1)%cols*width,math.floor((i-1)/cols)*62
			if x>0 then box(bar,x,sy+14,1,34,line) end
			label(bar,string.upper(v.Title),x+12,sy+8,width-20,19,dim,11,true)
			label(bar,tostring(v.Value),x+12,sy+27,width-20,24,v.Color or (if i%2==1 then a else ink),15,true)
		end
		y+=n+12
	end
	if o.QuickJump~=false and #win.Children>1 then
		local jumps=box(win.Scroll,1,y,w,1,panel,10)
		jumps.Name="QuickJump"
		outline(jumps)
		label(jumps,"Quick Jump",14,4,w-28,34,ink,15,true)
		local cols=if w<344 then 1 else 2
		local width=math.floor((w-24-8*(cols-1))/cols)
		local n,offset=0,40
		local height=42
		for _,p in win.Children do
			if p==page then continue end
			local x=12+(n%cols)*(width+8)
			local b=box(jumps,x,offset,width,height,bg,7,function() p:Select() end)
			outline(b)
			feedback(win,b)
			icon(b,p.Options.Icon or "Star",8,0,22,height,a)
			label(b,p.Options.Title,36,0,width-66,height,ink,13,true)
			icon(b,"Right",width-27,0,18,height,dim)
			n+=1
			if n%cols==0 then offset+=height+7 end
		end
		if n%cols~=0 then offset+=height+7 end
		jumps.Size=px(w,offset+6)
		y+=offset+18
	end
	return y
end

function Window:_draw()
	finish(self)
	local size=self.Root.AbsoluteSize
	if size.X<1 or size.Y<1 then return end
	local l=Veltara.Layout(size.X,size.Y,if self.Full then size else self.CustomSize,self.Collapsed)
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
	self.Reflow=nil
	self.Chrome:ClearAllChildren()
	self.Scroll:ClearAllChildren()
	self.Side:ClearAllChildren()
	local pos=self.Pos or (size-Vector2.new(w,h))/2
	place(self.Main,math.clamp(pos.X,0,math.max(0,size.X-w)),math.clamp(pos.Y,0,math.max(0,size.Y-h)),w,h)
	self.Rest=self.Main.Position
	if not self.Started and not self.ReduceMotion and not self.Minimized then
		self.Intro=true
		self.Scale.Scale=.965
		self.Main.Position=self.Rest+px(w*.0175,h*.0175+8)
		move(self,self.Main,.28,{Position=self.Rest})
		move(self,self.Scale,.28,{Scale=1},0,function() finish(self) end)
	end
	self.Started=true
	local chrome=self.Chrome
	chrome.Size=px(w,h)
	local head=box(chrome,0,0,w,bar,Color3.new(1,1,1),14)
	make("UIGradient",head,{Color=ColorSequence.new(bg:Lerp(a,.09),rgb(21,22,32))})
	local origin
	local right=w-9
	local function tool(name,action,mark)
		right-=35
		local b=box(head,right,(bar-34)/2,33,34,nil,7,action)
		b.Name=name
		feedback(self,b,if name=="Close" then rgb(255,108,134) else a)
		icon(b,name,0,0,33,34,if mark then a else dim)
		if name=="Bell" and self.Unread then box(b,23,6,6,6,a,4) end
	end
	tool("Close",function() self.Modal="Close" self.Settings=false self:_queue() end)
	if w>=420 then tool("Expand",function() self.Full=not self.Full self.Pos=nil self:_queue() end,self.Full) end
	tool("Minus",function() self:Minimize() end)
	tool("Settings",function() self.Modal=nil self.Settings=not self.Settings self:_queue() end,self.Settings)
	if w>=360 then tool("Bell",function() self.Modal="Inbox" self.Unread=false self.Settings=false self:_queue() end,self.Unread) end
	if l.Side>0 then tool("Sidebar",function() self.Collapsed=not self.Collapsed self:_queue() end,self.Collapsed) end
	local drag=box(head,0,0,right,bar,nil,nil,function() end)
	self:_drag(drag,function(_,delta)
		if self.Intro then finish(self) end
		origin=origin or self.Main.AbsolutePosition-self.Root.AbsolutePosition
		self.Pos=Vector2.new(math.clamp(origin.X+delta.X,0,math.max(0,size.X-w)),math.clamp(origin.Y+delta.Y,0,math.max(0,size.Y-h)))
		self.Main.Position=px(self.Pos.X,self.Pos.Y)
		self.Rest=self.Main.Position
	end,function() origin=nil end)
	logo(drag,self.Options.Logo,16,(bar-26)/2,26)
	local title=self.Options.Title or "VELTARA  02"
	local tw=math.min(right-53,textWidth(title,16)+6)
	label(drag,title,52,0,tw,bar,ink,15,true)
	if right-tw>166 then label(drag,self.Options.Subtitle or "Prism Blue  ·  v2.3",tw+60,0,right-tw-68,bar,dim,13) end
	box(chrome,0,bar-1,w,1,line)
	drawSidebar(self,l,chrome,sideOld)
	local page=self.Page
	if not page then return end
	local left=l.Side+l.Pad
	local tab=page.Tab
	local margin=if l.Side>0 then math.max(86,textWidth(page.Options.Title,18)+16) else 0
	local separate=l.Body-margin*2<math.min(255,80*#page.Children)
	if separate and l.H>=425 and margin>0 then
		l.Top+=36
		l.View-=36
	elseif separate then margin=0 end
	if margin>0 then
		local ty=if separate then bar+1 else l.Top-45
		local titleLabel=label(chrome,page.Options.Title,left,ty,if separate then l.Body-80 else margin-6,36,ink,18,true)
		if separate and margin>l.Body-80 then
			titleLabel.TextScaled=true
			make("UITextSizeConstraint",titleLabel,{MinTextSize=11,MaxTextSize=18})
		end
		titleLabel.Name="PageTitle"
		local reset=chip(chrome,"Reset",left+l.Body-66,ty+2,65,32,false,a,function()
			if tab then
				for _,section in tab.Children do
					for _,c in section.Children do
						if c.Initial~=nil then c:Set(c.Initial) end
					end
				end
			end
			self:_navigate()
		end)
		reset.Name="Reset"
		feedback(self,reset)
	end
	local inset=if separate then 0 else margin
	strip(chrome,page.Children,tab,left+inset,l.Top-44,l.Body-2*inset,38,a)
	place(self.Scroll,left,l.Top,l.Body,l.View)
	local base=if page.Options.Banner then dashboard(self,l,page) else 2
	local height=sections(self,tab,l,base)
	if not self.ReduceMotion and self.PrevSide and self.PrevSide~=l.Side and self.PrevWidth==w then
		local target=self.Scroll.Position
		self.Scroll.Position=target+px(math.sign(self.PrevSide-l.Side)*24,0)
		move(self,self.Scroll,.21,{Position=target,CanvasSize=px(0,height)})
	end
	self.PrevSide,self.PrevWidth=l.Side,w
	resizeCanvas(self.Scroll,l.Body,height,l.View,old)
	if self.Enter and not self.ReduceMotion then
		for i,card in self.Scroll:GetChildren() do
			if card:IsA("Frame") and card.Position.Y.Offset<l.View then
				local dest=card.Position
				card.Position=dest+px(0,10)
				move(self,card,.23,{Position=dest},math.min(i-1,4)*.022)
			end
		end
	end
	self.Enter=false
	if not self.Full and size.X>=620 and size.Y>=410 then
		local grip=box(chrome,w-20,h-19,20,19,nil,nil,function() end)
		grip.Name="Resize"
		for i=1,3 do
			for j=1,i do box(grip,15-(j-1)*4,3+i*4,2,2,dim) end
		end
		local frame
		self:_drag(grip,function(_,delta)
			if not frame then
				self.Pos=self.Main.AbsolutePosition-self.Root.AbsolutePosition
				frame=box(self.Root,self.Pos.X,self.Pos.Y,w,h,a,14)
				frame.BackgroundTransparency=.92
				outline(frame,a)
			end
			frame.Size=px(math.clamp(w+delta.X,600,math.max(w,size.X-self.Pos.X-8)),
				math.clamp(h+delta.Y,380,math.max(h,size.Y-self.Pos.Y-8)))
		end,function()
			if frame then
				self.CustomSize=Vector2.new(frame.Size.X.Offset,frame.Size.Y.Offset)
				frame:Destroy()
				frame=nil
				self:_queue()
			end
		end)
	end
	if self.Settings then self:_settings(l) elseif self.Modal then overlay(self,l) end
end

function Veltara:CreateWindow(options)
	options=options or {}
	local self=setmetatable({Options=options,Children={},Connections={},Accent=options.Accent or blue,
		GemSize=options.GemSize or "Small",ReduceMotion=options.ReduceMotion or false},Window)
	assert(sizes[self.GemSize],"Invalid GemSize")
	self.Window=self
	self.Query=""
	self.Enter=true
	self.Inbox={}
	self.Gui=make("ScreenGui",options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"),{
		Name="VeltaraUI",ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ResetOnSpawn=false,
		DisplayOrder=options.DisplayOrder or 10,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	self.Root=box(self.Gui,0,0,1,1)
	self.Root.Size=UDim2.fromScale(1,1)
	self.Main=box(self.Root,0,0,1,1,bg,14)
	self.Scale=make("UIScale",self.Main,{Scale=1})
	self.Main.BackgroundTransparency=math.clamp(options.Transparency or .045,0,.45)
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
		if self.Drag and self.Drag.Finish then self.Drag.Finish() end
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
	Title = "VeltaraHub",
	Subtitle = "Prism Blue  ·  v2.3",
	ToggleKey = Enum.KeyCode.RightShift,
	-- Logo = "rbxassetid://YOUR_UPLOADED_IMAGE_ID",
	-- Defaults: Accent = Color3.fromRGB(96,180,255), GemSize = "Small"
})
local function log(name)
	return function(value)
		print("[Veltara]",name,if type(value)=="table" then table.concat(value,", ") else value)
	end
end

local home=window:CreatePage({Title="Dashboard",Group="Home",Icon="Dashboard",
	Banner={Title="Welcome back, "..game:GetService("Players").LocalPlayer.DisplayName,
		Subtitle="Prism Blue  ·  Component gallery",Badge="VELTARA HUB"}})
local overview=home:CreateTab({Title="Overview"})
local quick=overview:CreateSection({Title="Quick settings",Icon="Controls"})
local notifications=quick:CreateToggle({Title="Notifications",Default=true,Callback=log("Notifications")})
quick:CreateButton({Title="Test notification",Callback=function()
	if notifications:Get() then window:Notify("Prism Blue","Your demo notification is here.") end
end})
quick:CreateButton({Title="Minimize to Gem",Callback=function() window:Minimize() end})
local about=overview:CreateSection({Title="Welcome",Icon="Info"})
about:CreateParagraph({Title="Click the gear to change the accent or Gem size. Drag the header or the Gem to reposition it."})
about:CreateLabel({Title="Right Shift toggles the window on PC."})

local event=window:CreatePage({Title="Event",Group="Game",Icon="Star"})
local winter=event:CreateTab({Title="Winter"})
local rewards=event:CreateTab({Title="Rewards"})
local shop=event:CreateTab({Title="Shop"})
local forge=winter:CreateSection({Title="Forge Warmth",Icon="Flame",Column=1})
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
local audio=window:CreatePage({Title="Audio",Icon="Audio"}):CreateTab({Title="Mixer"})
audio:CreateSection({Title="Volume"}):CreateSlider({Title="Master",Min=0,Max=100,Default=80,Suffix="%",Callback=log("Volume")})
audio:CreateSection({Title="Output"}):CreateToggle({Title="Mute",Callback=log("Mute")})
local controls=window:CreatePage({Title="Controls",Icon="Controls"}):CreateTab({Title="Input"})
controls:CreateSection({Title="Keyboard"}):CreateKeybind({Title="Toggle health",Default=Enum.KeyCode.H,Callback=log("Key"),
	OnPressed=function() health:Set(not health:Get()) end})
controls:CreateSection({Title="Touch"}):CreateButton({Title="Toggle health",Callback=function() health:Set(not health:Get()) end})
local interface=window:CreatePage({Title="Interface",Group="System",Icon="Layers"})
local style=interface:CreateTab({Title="Appearance"})
local icons=interface:CreateTab({Title="Icons"})
local names=VeltaraUI.GetIcons()
local mid=math.ceil(#names/2)
for col=1,2 do
	local first,last=(col-1)*mid+1,math.min(col*mid,#names)
	local gallery=icons:CreateSection({Title=names[first].." – "..names[last],Icon="Layers",Column=col})
	for i=first,last do
		gallery:CreateLabel({Title=names[i],Icon=names[i]})
	end
end
local theme=style:CreateSection({Title="Theme"})
theme:CreateColorPicker({Title="Accent",Callback=function(color) window:SetAccent(color) end})
theme:CreateDropdown({Title="Gem size",Items={"Small","Medium","Large"},Callback=function(size) window:SetGemSize(size) end})
local info=style:CreateSection({Title="Component API"})
local note=info:CreateParagraph({Title="Controls can be updated with Set, read with Get, or hidden with SetVisible."})
info:CreateToggle({Title="Show hint",Default=true,Callback=function(v) note:SetVisible(v) end})
local access=window:CreatePage({Title="Access",Icon="Check"}):CreateTab({Title="Text"})
access:CreateSection({Title="Long labels"}):CreateToggle({Title="Tampilkan pemberitahuan ketika hadiah musiman sudah tersedia",Description="Contoh teks panjang yang membungkus mengikuti lebar layar.",Callback=log("Long label")})
access:CreateSection({Title="Navigation"}):CreateButton({Title="Back to Winter",Callback=function() winter:Select() end})
home:Select()

return window
