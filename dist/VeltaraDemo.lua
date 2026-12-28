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
	if o.Save~=false and (self.Kind~="Textbox" or o.Save==true) then self.Window:_changed() end
	if self.Paint then self.Paint() else self.Window:_queue() end
	if o.Callback and not silent then task.spawn(o.Callback,self:Get()) end
end
function Control:SetKeybind(key)
	assert(self.Kind=="Toggle" and (key==nil or (typeof(key)=="EnumItem" and key.EnumType==Enum.KeyCode)),"Expected a toggle and a KeyCode")
	if key and (key==self.Window.Options.ToggleKey or self.Options.Keybind==false) then return false end
	self.Key=key
	if self.Options.Save~=false then self.Window:_changed() end
	self.Window:_queue()
end
function Control:GetKeybind() return self.Key end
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
	if kind=="Toggle" and typeof(o.Keybind)=="EnumItem" then t.Key=o.Keybind end
	return t
end
for _,kind in {"Toggle","Slider","Dropdown","MultiDropdown","Textbox","Keybind","ColorPicker","Button","Label","Paragraph","Divider","Image"} do
	Section["Create"..kind]=function(self,o) return create(self,kind,o or {}) end
end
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
	move(self,self.Scale,duration,{Scale=if hide then ratio else 1},0,function()
		finish(self)
		if redraw then self:_queue() end
	end)
end
function Window:Restore() self:Minimize(false) end
function Window:Destroy()
	if self.Dead then return end
	if self.Dirty then self:FlushConfig() end
	self.Dead=true
	if self.Effect then self.Effect:Destroy() self.Effect=nil end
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

function Window:_dropdown(c,anchor)
	local o=c.Options
	local multi=c.Kind=="MultiDropdown"
	local pane,w,h=self:_float(anchor,288,math.min(344,94+math.max(1,#o.Items)*38)+(if multi then 40 else 0),o.Title or "Select")
	self.Open=c
	local search=inputBox(pane,"Filter","Search options…",12,40,w-24,32)
	local list=scroll(pane)
	list.Name="Options"
	place(list,10,80,w-20,h-90-(if multi then 40 else 0))
	local done
	if multi then done=chip(pane,"Done",12,h-43,w-24,33,true,self.Accent,function() self:_dismiss() end) end
	local function refresh(reset)
		if not pane.Parent then return end
		local old=if reset then 0 else list.CanvasPosition.Y
		local query=string.lower(search.Text)
		list:ClearAllChildren()
		local y=0
		for _,item in o.Items do
			if not string.find(string.lower(tostring(item)),query,1,true) then continue end
			local selected=if multi then table.find(c.Value,item)~=nil else item==c.Value
			local n=math.max(38,measure(tostring(item),w-70)+12)
			local b=box(list,1,y,w-27,n-3,if selected then panel:Lerp(self.Accent,.16) else bg,7,function()
				if multi then
					local values=c:Get()
					local i=table.find(values,item)
					if i then table.remove(values,i) else table.insert(values,item) end
					c:Set(values)
					refresh(false)
				else
					self:_dismiss()
					c:Set(item)
				end
			end)
			b.Name=tostring(item)
			feedback(self,b)
			label(b,tostring(item),10,0,w-70,n-3,if selected then self.Accent else ink,13,false,false,true)
			if selected then icon(b,"Check",w-56,0,22,n-3,self.Accent) end
			y+=n
		end
		if done then done.TextLabel.Text="Done  ·  "..#c.Value.." selected" end
		if y==0 then label(list,"No matches",0,0,w-24,36,dim,13,false,true) end
		resizeCanvas(list,w-20,y,list.Size.Y.Offset,old)
	end
	search:GetPropertyChangedSignal("Text"):Connect(function() refresh(true) end)
	refresh(true)
end

local function parseHex(s)
	local hex=type(s)=="string" and s:match("^%s*#?(%x%x%x%x%x%x)%s*$")
	return if hex then Color3.fromHex(hex) else nil
end
function Window:_color(c,anchor)
	local pane,w,h=self:_float(anchor,292,332,c.Options.Title or "Color")
	self.Open=c
	local body=scroll(pane)
	place(body,0,38,w,h-42)
	local white=rgb(255,255,255)
	local hue,sat,val=c.Value:ToHSV()
	local sw=w-28
	local sh=math.clamp(h-203,78,139)
	local sv=box(body,12,8,sw,sh,white,6)
	local light=box(sv,0,0,sw,sh,white,6)
	make("UIGradient",light,{Transparency=NumberSequence.new(0,1)})
	local shade=box(sv,0,0,sw,sh,rgb(0,0,0),6)
	make("UIGradient",shade,{Transparency=NumberSequence.new(1,0),Rotation=90})
	local thumb=box(sv,0,0,11,11,nil,6)
	thumb.AnchorPoint=Vector2.new(.5,.5)
	outline(thumb,white).Thickness=2
	local track=box(body,12,sh+16,sw,17,white,6)
	local keys={}
	for i=0,6 do table.insert(keys,ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1))) end
	make("UIGradient",track,{Color=ColorSequence.new(keys)})
	local handle=box(track,0,-2,6,21,white,3)
	handle.AnchorPoint=Vector2.new(.5,0)
	outline(handle,bg)
	local sample=box(body,12,sh+46,34,32,c.Value,7)
	local hex=inputBox(body,"Hex","#RRGGBB",54,sh+46,104,32)
	local stats=label(body,"",164,sh+42,w-180,40,dim,11,false,true,true)
	local function paint(exact)
		sv.BackgroundColor3=Color3.fromHSV(hue,1,1)
		thumb.Position=UDim2.fromScale(sat,1-val)
		handle.Position=UDim2.new(hue,0,0,-2)
		sample.BackgroundColor3=exact or Color3.fromHSV(hue,sat,val)
		hex.Text="#"..sample.BackgroundColor3:ToHex():upper()
		hex.TextColor3=ink
		stats.Text=string.format("H %d°\nS %d  V %d",math.round(hue*360),math.round(sat*100),math.round(val*100))
	end
	local function choose(color)
		hue,sat,val=color:ToHSV()
		paint(color)
	end
	local function applyHex()
		local color=parseHex(hex.Text)
		if not color then hex.TextColor3=rgb(255,128,143) return false end
		if color:ToHex()~=sample.BackgroundColor3:ToHex() then choose(color) end
		return true
	end
	hex.FocusLost:Connect(applyHex)
	local function bind(target,isHue)
		local hit=box(target,0,0,sw,if isHue then 17 else sh,nil,nil,function() end)
		hit.Name=if isHue then "Hue" else "SV"
		local function update(pos)
			local origin=hit.AbsolutePosition
			local x=math.clamp((pos.X-origin.X)/sw,0,1)
			if isHue then hue=x else sat=x val=1-math.clamp((pos.Y-origin.Y)/sh,0,1) end
			paint()
		end
		hit.InputBegan:Connect(function(i)
			if pointer(i) then body.ScrollingEnabled=false update(i.Position) end
		end)
		self:_drag(hit,update,function() body.ScrollingEnabled=true end)
	end
	bind(sv,false)
	bind(track,true)
	local per=math.max(1,math.floor(sw/31))
	local colors=c.Options.Colors or palette
	for i,col in colors do
		local b=box(body,14+(i-1)%per*31,sh+87+math.floor((i-1)/per)*32,24,24,col,12,function() choose(col) end)
		outline(b,line)
	end
	local bottom=sh+87+math.ceil(#colors/per)*32
	local function apply()
		if not applyHex() then return end
		local color=sample.BackgroundColor3
		self:_dismiss()
		c:Set(color)
	end
	self.Picker={Apply=apply,Choose=choose}
	chip(body,"Cancel",12,bottom,(sw-8)/2,32,false,self.Accent,function() self:_dismiss() end)
	chip(body,"Apply",16+sw/2,bottom,(sw-8)/2,32,true,self.Accent,apply)
	body.CanvasSize=px(0,bottom+39)
	paint(c.Value)
end
local function tooltip(win,target,text)
	if not text or text=="" then return end
	local function hide()
		if win.TipTarget~=target then return end
		win.TipTarget=nil
		if win.Tip then win.Tip:Destroy() win.Tip=nil end
	end
	local function show()
		if win.Tip then win.Tip:Destroy() win.Tip=nil end
		win.TipTarget=target
		task.delay(win.Options.TooltipDelay or .48,function()
			if win.Dead or win.TipTarget~=target or not target.Parent or win.Minimized or win.Floating then return end
			local root=win.Root
			local pos=target.AbsolutePosition-root.AbsolutePosition
			local limit=root.AbsoluteSize
			local w=math.min(250,limit.X-12,Text:GetTextSize(text,12,Enum.Font.GothamMedium,Vector2.new(10000,100)).X+26)
			local h=measure(text,w-16,12)+10
			local y=if pos.Y>h+12 then pos.Y-h-7 else pos.Y+target.AbsoluteSize.Y+6
			local tip=box(root,math.clamp(pos.X,5,limit.X-w-5),math.clamp(y,4,math.max(4,limit.Y-h-4)),w,h,panel,8)
			tip.Name="Tooltip"
			tip.ZIndex=25
			win.Tip=tip
			outline(tip,line)
			label(tip,text,8,0,w-16,h,ink,12,false,true,true)
		end)
	end
	target.MouseEnter:Connect(show)
	target.MouseLeave:Connect(hide)
	target.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.Touch then show() elseif pointer(i) then hide() end
	end)
	target.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then hide() end end)
	target.Destroying:Connect(hide)
end

local function restack(win)
	local size=win.Root.AbsoluteSize
	local bottom=size.Y-12
	for _,toast in win.Toasts do
		local card=toast.Card
		toast.Resize(size.X)
		bottom-=card.Size.Y.Offset
		card.Visible=bottom>=4
		move(win,card,.22,{Position=px(size.X-card.Size.X.Offset-12,bottom)})
		bottom-=8
	end
end

function Window:Notify(title,message,duration)
	if self.Dead then return end
	if type(title)=="table" then
		local o=title
		title,message,duration=o.Title,o.Message or o.Content,o.Duration
	end
	title,message=tostring(title or "Veltara"),tostring(message or "")
	duration=math.clamp(tonumber(duration) or 4,.5,60)
	table.insert(self.Inbox,1,{Title=title,Text=message})
	if #self.Inbox>12 then table.remove(self.Inbox) end
	self.Unread=self.Modal~="Inbox"
	if self.BellDot then self.BellDot.Visible=self.Unread end
	if not self.Unread and not self.Floating then self:_queue() end
	local size=self.Root.AbsoluteSize
	local w=math.clamp(size.X-24,112,320)
	local h=math.min(126,math.max(76,measure(message,w-64,12)+43))
	local card=box(self.Root,size.X+4,size.Y-h-12,w,h,panel,12)
	card.Name="Toast"
	card.ZIndex=15
	outline(card,self.Accent:Lerp(panel,.54))
	icon(card,"Bell",10,8,24,24,self.Accent)
	local heading=label(card,title,42,5,w-85,27,ink,14,true)
	local content=label(card,message,42,30,w-56,h-41,dim,12,false,false,true)
	local bar=box(card,12,h-7,w-24,3,line,2)
	local progress=box(bar,0,0,w-24,3,self.Accent,2)
	progress.Name="Progress"
	progress.Size=UDim2.fromScale(1,1)
	local item={Card=card}
	local function dismiss()
		local idx=table.find(self.Toasts,item)
		if not idx or self.Dead then return end
		table.remove(self.Toasts,idx)
		restack(self)
		move(self,card,.16,{Position=px(self.Root.AbsoluteSize.X+8,card.Position.Y.Offset)},0,function() card:Destroy() end)
	end
	item.Dismiss=dismiss
	local close=chip(card,"×",w-37,6,29,27,false,self.Accent,dismiss)
	item.Resize=function(width)
		local nextWidth=math.clamp(width-24,112,320)
		if nextWidth==w then return end
		w=nextWidth
		h=math.clamp(measure(message,w-64,12)+43,76,126)
		card.Size=px(w,h)
		heading.Size=px(w-85,27)
		content.Size=px(w-56,h-41)
		place(bar,12,h-7,w-24,3)
		close.Position=px(w-37,6)
	end
	table.insert(self.Toasts,1,item)
	while #self.Toasts>3 do self.Toasts[#self.Toasts].Dismiss() end
	restack(self)
	if not self.ReduceMotion then
		Tween:Create(progress,TweenInfo.new(duration,Enum.EasingStyle.Linear),{Size=UDim2.fromScale(0,1)}):Play()
	else
		bar.Visible=false
	end
	task.delay(duration,dismiss)
	return item
end

function Window:_splash()
	if self.ReduceMotion or not self.Options.Loading or self.Minimized then return end
	local s=self.Main.Size
	local w,h=s.X.Offset,s.Y.Offset
	local plate=box(self.Main,0,0,w,h,bg,14,nil)
	plate.Active=true
	plate.Name="Loading"
	plate.ZIndex=18
	local y=math.floor(h/2)
	logo(plate,self.Options.Logo,w/2-25,y-54,50)
	label(plate,self.Options.Title or "VELTARA",0,y+4,w,31,ink,17,true,true)
	local track=box(plate,w/2-73,y+46,146,3,line,2)
	local progress=box(track,0,0,0,3,self.Accent,2)
	move(self,progress,.62,{Size=px(146,3)},0,function()
		if not plate.Parent then return end
		plate.ClipsDescendants=true
		move(self,plate,.22,{Size=px(w,0)},0,function() plate:Destroy() end)
	end)
end

function Window:SetBlur(enabled)
	if self.Blur~=(enabled==true) then self:_changed() end
	self.Blur=enabled==true
	if self.Blur and not self.Effect then
		self.Effect=make("BlurEffect",game:GetService("Lighting"),{Name="VeltaraBlur",Size=0})
	end
	if self.Effect then
		move(self,self.Effect,.18,{Size=if self.Blur and not self.Minimized then 12 else 0})
	end
end
function Window:SetTransparency(value)
	self.Transparency=math.clamp(value,0,.45)
	self:_changed()
	self.Main.BackgroundTransparency=self.Transparency
end
local themes={
	Prism={blue,bg,panel},Midnight={rgb(175,150,255),rgb(17,13,32),rgb(37,29,57)},
	Lagoon={rgb(82,228,201),rgb(9,23,29),rgb(19,42,48)},Ember={rgb(255,172,106),rgb(30,19,20),rgb(51,34,34)},
}
function Window:SetTheme(name)
	assert(themes[name],"Unknown theme")
	self.Theme=name
	self:SetAccent(themes[name][1])
end
local Http=game:GetService("HttpService")
local function controls(win,callback)
	for _,page in win.Children do
		for _,tab in page.Children do
			for _,section in tab.Children do
				for _,c in section.Children do callback(c,section,tab,page) end
			end
		end
	end
end
local function configEntries(win,callback)
	local counts={}
	controls(win,function(c,s,t,p)
		if c.Value==nil or c.Options.Save==false or (c.Kind=="Textbox" and c.Options.Save~=true) then return end
		local key=tostring(c.Options.Flag or table.concat({p.Options.Title,t.Options.Title,s.Options.Title,c.Kind,c.Options.Title or ""},"/"))
		counts[key]=(counts[key] or 0)+1
		callback(c,if counts[key]==1 then key else key.."#"..counts[key])
	end)
end
function Window:ExportConfig()
	local data={Version=1,Theme=self.Theme,Accent=self.Accent:ToHex(),Gem=self.GemSize,Motion=self.ReduceMotion,
		Blur=self.Blur,Transparency=self.Transparency,Values={},Keys={}}
	configEntries(self,function(c,k)
		local v=c:Get()
		if c.Kind=="ColorPicker" then v=v:ToHex() elseif c.Kind=="Keybind" then v=v.Name end
		data.Values[k]=v
		if c.Kind=="Toggle" then data.Keys[k]=if c.Key then c.Key.Name else "" end
	end)
	return Http:JSONEncode(data)
end

local function keyOf(name)
	if type(name)~="string" then return nil end
	local ok,key=pcall(function() return Enum.KeyCode[name] end)
	return if ok and typeof(key)=="EnumItem" then key else nil
end
local function validValue(c,v)
	local k=c.Kind
	if k=="Toggle" then return type(v)=="boolean"
	elseif k=="Textbox" then return type(v)=="string"
	elseif k=="Slider" then return type(v)=="number" and math.abs(v)<math.huge
	elseif k=="Dropdown" then return table.find(c.Options.Items,v)~=nil
	elseif k=="MultiDropdown" and type(v)=="table" then
		local seen={}
		for i,x in v do
			if type(i)~="number" or i>#v or not table.find(c.Options.Items,x) or seen[x] then return false end
			seen[x]=true
		end
		return true
	end
	return false
end
function Window:ImportConfig(json,silent)
	local pending={}
	local ok,data=pcall(function()
		assert(type(json)=="string" and #json<=100000,"JSON too large")
		local d=Http:JSONDecode(json)
		assert(d.Version==1 and type(d.Values)=="table" and type(d.Keys)=="table" and themes[d.Theme]
			and parseHex(d.Accent) and sizes[d.Gem] and type(d.Motion)=="boolean" and type(d.Blur)=="boolean"
			and type(d.Transparency)=="number" and d.Transparency>=0 and d.Transparency<=.45,"Invalid preset")
		configEntries(self,function(c,k)
			local value=d.Values[k]
			if value==nil then return end
			if c.Kind=="ColorPicker" then value=assert(parseHex(value),"Invalid color")
			elseif c.Kind=="Keybind" then value=assert(keyOf(value),"Invalid key")
			else assert(validValue(c,value),"Invalid value for "..k) end
			local key=nil
			if c.Kind=="Toggle" and c.Options.Keybind~=false and d.Keys[k]~=nil and d.Keys[k]~="" then
				key=assert(keyOf(d.Keys[k]),"Invalid binding")
				assert(key~=self.Options.ToggleKey,"Reserved key")
			end
			table.insert(pending,{Control=c,Value=value,Key=key})
		end)
		return d
	end)
	if not ok then return false,"Invalid or incompatible JSON" end
	self:_dismiss()
	self.Settings=false
	self.ReduceMotion=data.Motion
	self:SetBlur(data.Blur)
	self:SetTransparency(data.Transparency)
	for _,entry in pending do
		local c=entry.Control
		c.Key=entry.Key
		c:Set(entry.Value,silent)
	end
	self.Theme=data.Theme
	self.Accent=parseHex(data.Accent)
	self.GemSize=data.Gem
	self:_changed()
	self:_queue()
	return true
end

-- Persist only the active state. Never replace an unreadable snapshot with defaults.
local function storage(win)
	local opt=win.Options
	local id=tostring(opt.ConfigId or opt.Title or "VeltaraUI")
	if opt.ConfigStorage then return opt.ConfigStorage,id end
	local remote=game:GetService("ReplicatedStorage"):FindFirstChild("VeltaraPreferences")
	if remote and remote:IsA("RemoteFunction") then
		return {
			Name="DataStore",
			Read=function(key)
				local ok,value=remote:InvokeServer(key)
				assert(ok,value or "Load failed")
				return value
			end,
			Write=function(key,json)
				local ok,msg=remote:InvokeServer(key,json)
				assert(ok,msg or "Save failed")
			end,
		},id
	end
	if type(isfile)=="function" and type(readfile)=="function" and type(writefile)=="function" then
		local slug=id:gsub("[^%w%-]",function(c) return string.format("_%02X",string.byte(c)) end)
		local universe=if game.GameId~=0 then game.GameId else game.PlaceId
		local path="Veltara_"..universe.."_"..Players.LocalPlayer.UserId.."_"..slug..".json"
		return {
			Name="Local file",
			Read=function(key) if isfile(key) then return readfile(key) end end,
			Write=function(key,json)
				writefile(key,json)
				assert(readfile(key)==json,"File verification failed")
			end,
		},path
	end
end

function Window:GetConfigStatus()
	return self.ConfigStatus or "Session",self.ConfigError
end
function Window:_status(state,reason)
	self.ConfigStatus=state
	self.ConfigError=reason
	if self.StorageLabel and self.StorageLabel.Parent then self.StorageLabel.Text=state end
	if reason then warn("[VeltaraUI] "..reason) end
end
function Window:FlushConfig()
	if not self.Store or self.Restoring or self.Saving then return false end
	if not self.Dirty then return true end
	self.Saving=true
	self.Dirty=false
	local ok=pcall(function()
		local json=self:ExportConfig()
		assert(#json<=100000)
		assert(self.Store.Write(self.StoreKey,json)~=false)
	end)
	self.Saving=false
	if not ok then
		self.Dirty=true
		self:_status("Save failed","Could not save preferences")
		return false
	end
	if self.Dirty and not self.SaveQueued then self:_changed() end
	self:_status(self.Store.Name or "Saved")
	return true
end
function Window:_changed()
	if not self.Store or self.Restoring or self.Dead then return end
	self.Dirty=true
	if self.SaveQueued then return end
	self.SaveQueued=true
	local waitTime=math.max(0,(self.NextSave or 0)-os.clock())
	task.delay(waitTime,function()
		self.SaveQueued=false
		self.NextSave=os.clock()+.3
		if not self.Dead then self:FlushConfig() end
	end)
end
function Window:_startConfig()
	if self.Options.AutoSave==false then self:_status("Off") return end
	local store,key=storage(self)
	if not store then return end
	self.Restoring=true
	task.delay(10,function()
		if self.Restoring and not self.Dead then
			self.Restoring=false
			self:_status("Load timeout","Preferences unavailable. Autosave paused.")
			self:_queue()
		end
	end)
	local ok,json=pcall(store.Read,key)
	if self.Dead or not self.Restoring then return end
	if ok and json~=nil then
		local applied,valid=pcall(self.ImportConfig,self,json,self.Options.SilentLoad==true)
		ok=applied and valid
	end
	self.Restoring=false
	self:_queue()
	if not ok then
		self:_status("Load failed","Preferences unreadable. Autosave paused to protect the saved copy.")
		return
	end
	self.Store,self.StoreKey=store,key
	self:_status(store.Name or "Ready")
end

-- Client-local storage survives reloading the UI in this session. JSON is portable.
function Window:_profiles()
	local parent=self.Gui.Parent
	local folder=parent:FindFirstChild("VeltaraProfiles")
	if not folder then folder=make("Folder",parent,{Name="VeltaraProfiles"}) end
	local id=self.Options.ConfigId or self.Options.Title or "VeltaraUI"
	return folder:FindFirstChild(id) or make("Folder",folder,{Name=id})
end
function Window:SaveConfig(name)
	if type(name)~="string" or not name:match("%S") or #name>40 then return false,"Use 1–40 characters" end
	local ok,json=pcall(self.ExportConfig,self)
	if not ok or #json>100000 then return false,"Cannot encode preset or exceeds 100 KB" end
	local folder=self:_profiles()
	local value=folder:FindFirstChild(name) or make("StringValue",folder,{Name=name})
	value.Value=json
	return true
end
function Window:LoadConfig(name,silent)
	local file=self:_profiles():FindFirstChild(name)
	if not file then return false,"Preset not found" end
	return self:ImportConfig(file.Value,silent)
end
function Window:DeleteConfig(name)
	local file=self:_profiles():FindFirstChild(name)
	if not file then return false,"Preset not found" end
	file:Destroy()
	return true
end
function Window:ListConfigs()
	local names={}
	for _,file in self:_profiles():GetChildren() do table.insert(names,file.Name) end
	table.sort(names)
	return names
end
function Window:OpenConfigs()
	local pane,w,h=self:_float(nil,340,376,"Configs")
	self.StorageLabel=label(pane,self:GetConfigStatus(),w-168,1,122,37,self.Accent,12,true,true)
	local s=scroll(pane)
	place(s,0,40,w,h-46)
	local width=w-28
	local name=inputBox(s,"Name","Preset name",12,3,width,32)
	name.Text=self.LastProfile or "Default"
	local status=label(s,"Session presets  ·  Export JSON to keep a copy",12,41,width,34,dim,12,false,false,true)
	local json=inputBox(s,"JSON","Paste JSON here",12,126,width,44)
	local function report(ok,msg)
		status.TextColor3=if ok then self.Accent else rgb(255,130,148)
		status.Text=msg
	end
	local function showProfiles()
		local old=s:FindFirstChild("Profiles")
		if old then old:Destroy() end
		local entries=self:ListConfigs()
		local list=box(s,12,226,width,#entries*35,nil)
		list.Name="Profiles"
		for i,n in entries do
			chip(list,n,0,(i-1)*35,width,31,n==name.Text,self.Accent,function()
				name.Text=n
				self.LastProfile=n
				showProfiles()
			end)
		end
		s.CanvasSize=px(0,228+#entries*35)
	end
	local function loaded(ok,msg)
		if ok then self:Notify("Preferences applied","Preset loaded.") else report(false,msg) end
	end
	local confirm
	local size=math.floor((width-12)/3)
	chip(s,"Save",12,81,size,34,true,self.Accent,function()
		local ok,msg=self:SaveConfig(name.Text)
		if ok then self.LastProfile=name.Text showProfiles() end
		report(ok,msg or "Saved in this session")
	end)
	chip(s,"Load",18+size,81,size,34,false,self.Accent,function() loaded(self:LoadConfig(name.Text)) end)
	chip(s,"Delete",24+2*size,81,size,34,false,self.Accent,function()
		if confirm~=name.Text then confirm=name.Text report(false,"Press Delete again to confirm") return end
		local ok,msg=self:DeleteConfig(name.Text)
		confirm=nil
		showProfiles()
		report(ok,msg or "Deleted")
	end)
	chip(s,"Export JSON",12,181,width/2-4,34,false,self.Accent,function()
		json.Text=self:ExportConfig()
		json:CaptureFocus()
		json.CursorPosition=#json.Text+1
		json.SelectionStart=1
		report(true,"Copy the selected JSON")
	end)
	chip(s,"Import JSON",16+width/2,181,width/2-4,34,false,self.Accent,function() loaded(self:ImportConfig(json.Text)) end)
	showProfiles()
end
local function findMatches(win,query)
	local matches={}
	query=string.lower(query)
	local function addResult(name,p,t,s,c)
		if name and name~="" and string.find(string.lower(name),query,1,true) then
			table.insert(matches,{Name=name,Page=p,Tab=t,Section=s,Control=c})
		end
	end
	for _,p in win.Children do
		addResult(p.Options.Title,p)
		for _,t in p.Children do
			addResult(t.Options.Title,p,t)
			for _,s in t.Children do
				addResult(s.Options.Title,p,t,s)
				for _,c in s.Children do
					if not c.Hidden then addResult(c.Options.Title,p,t,s,c) end
				end
			end
		end
	end
	return matches
end
local function jump(win,match)
	win:_dismiss()
	if match.Section then match.Section.Collapsed=false end
	win.FocusResult=match
	if match.Tab then match.Tab:Select() else match.Page:Select() end
end
local function results(win,parent,width,query,view)
	local y=2
	local matches=findMatches(win,query)
	for _,match in matches do
		local b=box(parent,6,y,width-16,49,nil,6,function() jump(win,match) end)
		b.Name=match.Page.Options.Title
		feedback(win,b)
		label(b,match.Name,8,2,width-32,23,ink,12,true)
		local hint=match.Page.Options.Title
		if match.Tab then hint..=" / "..match.Tab.Options.Title end
		if match.Control then hint..=" / "..match.Section.Options.Title end
		label(b,hint,8,24,width-32,19,win.Accent,11)
		y+=50
	end
	if #matches==0 then label(parent,"No matches",8,4,width-20,30,dim,12) end
	resizeCanvas(parent,width,y,view,0)
	return matches
end
function Window:OpenSearch()
	local pane,w,h=self:_float(nil,380,365,"Search everything")
	local input=inputBox(pane,"Query","Page, tab, section or control",12,40,w-24,34)
	local list=scroll(pane)
	place(list,4,81,w-8,h-90)
	local matches
	local function update()
		list:ClearAllChildren()
		matches=results(self,list,w-8,input.Text,h-90)
	end
	input:GetPropertyChangedSignal("Text"):Connect(update)
	input.FocusLost:Connect(function(enter)
		if enter and matches[1] then jump(self,matches[1]) end
	end)
	update()
	input:CaptureFocus()
end
local function focusMatch(win,match)
	local obj=if match.Control then match.Control.Slot elseif match.Section then match.Section.Card else nil
	if not obj or not obj.Parent then return end
	local offset=match.Section.Card.Position.Y.Offset
	if match.Control then offset+=obj.Position.Y.Offset end
	win.Scroll.CanvasPosition=Vector2.new(0,math.clamp(offset-10,0,math.max(0,win.Scroll.CanvasSize.Y.Offset-win.Scroll.Size.Y.Offset)))
	local glow=box(obj,1,0,3,obj.Size.Y.Offset,win.Accent,2)
	glow.ZIndex=4
	task.delay(1.4,function()
		if glow.Parent then move(win,glow,.25,{BackgroundTransparency=1},0,function() glow:Destroy() end) end
	end)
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
	local bindable=k=="Toggle" and o.Keybind~=false and Input.KeyboardEnabled
	local cw=if bindable then 97 elseif small then 36 elseif k=="Slider" then 66 else math.min(132,math.floor(w*.53))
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
		local offset=if bindable then 61 else 0
		if bindable then
			local key=chip(p,if win.Binding==c then "…" elseif c.Key then c.Key.Name else "Bind",cx,cy+2,53,26,win.Binding==c,a,function()
				win.Binding=if win.Binding==c then nil else c
				win:_queue()
			end)
			key.Name="Bind"
			tooltip(win,key,"Press a key · Backspace to clear · Esc to cancel")
		end
		local b=box(p,x+offset,y,w-offset,hh,nil,nil,function() c:Set(not c.Value) end)
		if bindable then
			b.Position=px(x,y)
			b.Size=px(tw,hh)
			local target=box(p,x+w-43,y,43,hh,nil,nil,function() c:Set(not c.Value) end)
			b=target
		end
		local rail=box(b,if bindable then 7 else w-36,(hh-20)/2,36,20,line,10)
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
		local b
		if dropdown then
			local value=if k=="MultiDropdown" then table.concat(c.Value,", ") else tostring(c.Value or "")
			b=box(p,cx,cy,cw,30,rgb(36,39,53),7,function() win:_dropdown(c,b) end)
			b.Name="Dropdown"
			feedback(win,b)
			outline(b)
			label(b,if value=="" then "Select…" else value,8,0,cw-28,30,ink,12)
			icon(b,"Down",cw-21,0,18,30,a)
		else
			b=box(p,cx+4,cy+3,32,24,c.Value,7,function() win:_color(c,b) end)
			b.Name="Swatch"
			outline(b)
		end
		c.Anchor=b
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
	local card=box(parent,x,0,w,1,themes[win.Theme][3],12)
	card.Name=o.Title
	section.Card=card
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
		c.Slot=slot
		if c.Options.Tooltip then tooltip(win,slot,c.Options.Tooltip) end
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
	local h=math.min(l.H-12,452)
	local pane=box(cover,l.W-w-6,math.min(l.Header,l.H-h-6),w,h,panel,12)
	outline(pane)
	slideIn(self,pane,cover)
	local s=scroll(pane)
	place(s,0,0,w,h)
	s.CanvasSize=px(0,446)
	s.CanvasPosition=Vector2.new(0,self.GearScroll or 0)
	s:GetPropertyChangedSignal("CanvasPosition"):Connect(function() self.GearScroll=s.CanvasPosition.Y end)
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
	label(s,"Theme",14,169,w-28,22,dim,12)
	local tw=math.floor((w-32)/2)
	for i,n in {"Prism","Midnight","Lagoon","Ember"} do
		chip(s,n,12+(i-1)%2*(tw+6),196+math.floor((i-1)/2)*37,tw,32,self.Theme==n,themes[n][1],function() self:SetTheme(n) end)
	end
	local value=label(s,"",12,272,w-24,23,ink,13)
	local track=box(s,14,297,w-32,26,nil,nil,function() end)
	local rail=box(track,0,10,w-32,5,line,3)
	local fill=box(rail,0,0,0,5,self.Accent,3)
	local knob=box(track,0,6,13,13,ink,7)
	local function paint(pos)
		if pos then self:SetTransparency(.45*math.clamp((pos.X-track.AbsolutePosition.X)/(w-32),0,1)) end
		local ratio=self.Transparency/.45
		value.Text="Transparency  ·  "..math.round(self.Transparency*100).."%"
		fill.Size=px((w-32)*ratio,5)
		knob.Position=px((w-45)*ratio,6)
	end
	paint()
	track.InputBegan:Connect(function(i) if pointer(i) then paint(i.Position) end end)
	self:_drag(track,paint)
	chip(s,if self.Blur then "Blur: On" else "Blur: Off",12,328,tw,32,self.Blur,self.Accent,function()
		self:SetBlur(not self.Blur)
		self:_queue()
	end)
	chip(s,"Configs",18+tw,328,tw,32,false,self.Accent,function() self:OpenConfigs() end)
	chip(s,"Search everything",12,366,w-24,32,false,self.Accent,function() self:OpenSearch() end)
	chip(s,if self.ReduceMotion then "Reduced motion: On" else "Reduced motion: Off",12,404,w-24,32,self.ReduceMotion,self.Accent,function()
		self.ReduceMotion=not self.ReduceMotion
		self:_changed()
		self:_queue()
	end)
end
local function textWidth(s,size)
	return Text:GetTextSize(s,size,Enum.Font.GothamBold,Vector2.new(10000,100)).X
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
		if query~="" then results(win,win.Side,side,query,view) return end
		local y,last=2,nil
		for _,page in win.Children do
			local o=page.Options
			if not compact and o.Group and o.Group~=last then
				label(win.Side,string.upper(o.Group),15,y,side-24,28,dim,11,true)
				last=o.Group
				y+=28
			end
			local active=page==win.Page
			local name=o.Title
			local ph=if compact then 40 else math.max(37,measure(name,side-60,14)+10)
			local b=box(win.Side,10,y,side-20,ph,if active then bg:Lerp(a,.155) else nil,7,function()
				win.Query=""
				page:Select()
			end)
			b.Name=o.Title
			if compact then tooltip(win,b,o.Title) end
			feedback(win,b)
			if active then
				if win.Enter then old=math.clamp(old,math.max(0,y+ph-view),y) end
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
		local input=make("TextBox",field,{Name="Search",Text=win.Query,PlaceholderText="Search all…",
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
	if self.Floating then self:_dismiss() end
	if self.Tip then self.Tip:Destroy() self.Tip=nil end
	self.TipTarget=nil
	self.Main.BackgroundColor3=themes[self.Theme][2]
	self.Main.BackgroundTransparency=self.Transparency
	self.BellDot=nil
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
	if not self.Started then self:_splash() end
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
		tooltip(self,b,if name=="Minus" then "Minimize" elseif name=="Bell" then "Notifications" else name)
		if name=="Bell" then
			self.BellDot=box(b,23,6,6,6,a,4)
			self.BellDot.Visible=self.Unread==true
		end
	end
	tool("Close",function() self.Modal="Close" self.Settings=false self:_queue() end)
	if w>=420 then tool("Expand",function() self.Full=not self.Full self.Pos=nil self:_queue() end,self.Full) end
	tool("Minus",function() self:Minimize() end)
	tool("Settings",function() self.Modal=nil self.Settings=not self.Settings self:_queue() end,self.Settings)
	if w>=360 then tool("Bell",function() self.Modal="Inbox" self.Unread=false self.Settings=false self:_queue() end,self.Unread) end
	if l.Side<100 or h<390 then tool("Search",function() self:OpenSearch() end) end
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
	if right-tw>166 then label(drag,self.Options.Subtitle or "Prism Blue  ·  v2.4",tw+60,0,right-tw-68,bar,dim,13) end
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
	if self.FocusResult then
		focusMatch(self,self.FocusResult)
		self.FocusResult=nil
	elseif self.Enter and not self.ReduceMotion then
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
	self.Toasts={}
	self.Theme=options.Theme or "Prism"
	assert(themes[self.Theme],"Unknown theme")
	self.Accent=options.Accent or themes[self.Theme][1]
	self.Transparency=math.clamp(options.Transparency or .045,0,.45)
	self.Gui=make("ScreenGui",options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"),{
		Name="VeltaraUI",ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ResetOnSpawn=false,
		DisplayOrder=options.DisplayOrder or 10,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	self.Root=box(self.Gui,0,0,1,1)
	self.Root.Size=UDim2.fromScale(1,1)
	self.Main=box(self.Root,0,0,1,1,bg,14)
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
		if i.UserInputType~=Enum.UserInputType.Keyboard then return end
		if Input:GetFocusedTextBox() and i.KeyCode~=Enum.KeyCode.Escape then return end
		if self.Floating then
			if i.KeyCode==Enum.KeyCode.Escape then self:_dismiss() end
			return
		end
		if self.Binding then
			local c=self.Binding
			self.Binding=nil
			if i.KeyCode~=Enum.KeyCode.Escape and i.KeyCode~=options.ToggleKey then
				if c.Kind=="Toggle" then
					c:SetKeybind(if i.KeyCode==Enum.KeyCode.Backspace then nil else i.KeyCode)
				else c:Set(i.KeyCode) end
			end
			self:_queue()
		elseif not processed then
			if not self.Minimized and i.KeyCode==Enum.KeyCode.K and (Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl)) then self:OpenSearch() return end
			if i.KeyCode==options.ToggleKey then self:Minimize(not self.Minimized) return end
			for _,page in self.Children do
				for _,tab in page.Children do
					for _,section in tab.Children do
						for _,c in section.Children do
							if c.Kind=="Toggle" and c.Key==i.KeyCode then c:Set(not c.Value) end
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
		for _,c in self.Connections do c:Disconnect() end
	end)
	-- Defer until synchronous scripts have registered their sections and controls.
	task.defer(function()
		if not self.Dead then self:_startConfig() end
	end)
	self:_queue()
	return self
end
return Veltara

end)()
local window = VeltaraUI:CreateWindow({
	Title = "VeltaraHub",
	Subtitle = "Prism Blue  ·  v2.4.1",
	ConfigId = "PrismGallery",
	AutoSave = true,
	Loading = true,
	TooltipDelay = .45,
	Theme = "Prism",
	Transparency = .06,
	Blur = false,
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
local notifications=quick:CreateToggle({Title="Notifications",Default=true,Flag="demo.notifications",
	Keybind=Enum.KeyCode.G,Tooltip="Press G to toggle demo notifications. Click the key to rebind.",Callback=log("Notifications")})
quick:CreateButton({Title="Test notification",Callback=function()
	if notifications:Get() then
		window:Notify({Title="Prism Blue",Message="This preview closes after four seconds.",Duration=4})
	end
end})
quick:CreateButton({Title="Search all controls",Tooltip="Ctrl + K",Callback=function() window:OpenSearch() end})
quick:CreateButton({Title="Minimize to Gem",Callback=function() window:Minimize() end})
local about=overview:CreateSection({Title="Welcome",Icon="Info"})
about:CreateParagraph({Title="Open the gear for themes, transparency, blur and Gem size. Try Interface → Appearance to mix an accent or save a preset."})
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
wish:CreateMultiDropdown({Title="Wish ore",Items={"Ancientite","Moonstone","Quartz","Eclipse crystal","Rose quartz","Star sapphire","Sunstone","Opal","Amethyst"},
	Default={"Quartz"},Tooltip="Search for quartz and select multiple ores.",Callback=log("Ores")})
wish:CreateToggle({Title="Notify when ready",Default=true,Callback=log("Wish")})
local daily=rewards:CreateSection({Title="Daily Gifts"})
daily:CreateTextbox({Title="Reminder",Placeholder="Enter message",Save=true,Tooltip="Included in exported presets.",Callback=log("Reminder")})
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
theme:CreateColorPicker({Title="Accent",Tooltip="Drag to preview a color or paste a HEX value. Press Apply to confirm.",
	Callback=function(color) window:SetAccent(color) end})
theme:CreateDropdown({Title="Gem size",Items={"Small","Medium","Large"},Callback=function(size) window:SetGemSize(size) end})
local presets=style:CreateSection({Title="Presets",Icon="Layers",Column=2})
presets:CreateParagraph({Title="Check autosave status in Configs. Named presets last for this session."})
presets:CreateButton({Title="Manage presets",Callback=function() window:OpenConfigs() end})
local info=style:CreateSection({Title="Component API"})
local note=info:CreateParagraph({Title="Controls can be updated with Set, read with Get, or hidden with SetVisible."})
info:CreateToggle({Title="Show hint",Default=true,Callback=function(v) note:SetVisible(v) end})
local access=window:CreatePage({Title="Access",Icon="Check"}):CreateTab({Title="Text"})
access:CreateSection({Title="Long labels"}):CreateToggle({Title="Tampilkan pemberitahuan ketika hadiah musiman sudah tersedia",Description="Contoh teks panjang yang membungkus mengikuti lebar layar.",Callback=log("Long label")})
access:CreateSection({Title="Navigation"}):CreateButton({Title="Back to Winter",Callback=function() winter:Select() end})
home:Select()

return window
