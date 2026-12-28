-- Luau | Sliders.luau | Roblox client | Shared single and dual slider renderer
local function sliderRow(win,p,c,y,w)
	local o=c.Options
	local dual=c.Kind=="RangeSlider"
	local count=if dual then 2 else 1
	local style=o.Style or win.SliderStyle or "Classic"
	local ticks,fillStyle,center,minimal=style=="Ticks",style=="Fill",style=="Center",style=="Minimal"
	local span=o.Max-o.Min
	local accent=win.Accent
	local suffix=tostring(o.Suffix or "")
	local touch=Input.TouchEnabled
	local fieldH=if touch then 38 else 30
	local hitH=if touch then 40 elseif minimal then 22 else 26
	local x=12
	local title=o.Title or ""
	local function formatted(v)
		return string.format("%.7g",v)..suffix
	end
	local function read(i)
		return if dual then c.Value[i] else c.Value
	end
	local function set(i,value)
		if not dual then c:Set(value)
		elseif i==1 then c:Set({math.min(value,c.Value[2]),c.Value[2]})
		else c:Set({c.Value[1],math.max(value,c.Value[1])}) end
	end
	local function fraction(v)
		return math.clamp((v-o.Min)/span,0,1)
	end
	local function textWidth(v)
		return Text:GetTextSize(formatted(v),13,regular,Vector2.new(2000,40)).X
	end
	local gap=if dual then 14 else 0
	local desired=math.max(if dual then 48 else 66,textWidth(o.Min)+8,textWidth(o.Max)+8)
	local fw=math.min(desired,math.floor((w-gap)/count))
	local block=fw*count+gap
	local titleWidth=w-block-8
	local stacked=title~="" and titleWidth<76
	local titleH=if stacked then measure(title,w)+5 else 0
	local hh=if stacked then fieldH else math.max(fieldH+6,measure(title,titleWidth)+8)
	if title~="" then
		label(p,title,x,y,if stacked then w else titleWidth,if stacked then titleH else hh,ink,13,false,false,true)
	end
	local start=x+w-block
	local fy=y+titleH+(hh-fieldH)/2
	if dual then label(p,"–",start+fw,fy,gap,fieldH,dim,12,false,true) end
	local fields={}
	local function display(i,v)
		local field=fields[i]
		if field.Parent and not field:IsFocused() then field.Text=formatted(v) end
	end
	for i=1,count do
		local align=if dual then Enum.TextXAlignment.Center else Enum.TextXAlignment.Right
		local field=make("TextBox",p,{
			Name=if not dual then "SliderValue" elseif i==1 then "SliderLow" else "SliderHigh",
			Text="",TextColor3=ink,BackgroundTransparency=1,ClearTextOnFocus=false,ClipsDescendants=true,
			Font=Enum.Font.GothamMedium,TextSize=13,TextXAlignment=align,
		})
		fields[i]=field
		place(field,start+(i-1)*(fw+gap),fy,fw,fieldH)
		make("UICorner",field,{CornerRadius=UDim.new(0,5)})
		ringFor(field)
		field.Focused:Connect(function()
			field.TextXAlignment=Enum.TextXAlignment.Center
			field.Text=string.format("%.10g",read(i))
			field.CursorPosition=#field.Text+1
			field.SelectionStart=1
		end)
		field.FocusLost:Connect(function()
			if not field.Parent then return end
			field.TextXAlignment=align
			if finiteNumber(field.Text) then set(i,tonumber(field.Text)) end
			display(i,read(i))
		end)
	end

	local hit=box(p,x,y+titleH+hh-3,w,hitH,nil,nil,function() end)
	hit.Name="SliderTrack"
	local thickness=if fillStyle then 12 elseif minimal or ticks then 2 else 4
	local inset=if minimal then 5 else 9
	local length=math.max(1,w-2*inset)
	local rail=box(hit,inset,(hitH-thickness)/2,length,thickness,line:Lerp(dim,.16),thickness/2)
	local selected=box(rail,0,0,0,thickness,if fillStyle then accent:Lerp(panel,.22) else accent,thickness/2)
	selected.Name="SelectedRange"
	-- Center spans the neutral value for bipolar controls and the midpoint otherwise.
	local origin=if center then (if o.Min<0 and o.Max>0 then fraction(0) else .5) else 0
	if center then
		local mark=box(rail,0,0,2,14,dim,1)
		mark.AnchorPoint=Vector2.new(.5,.5)
		mark.Position=UDim2.fromScale(origin,.5)
	elseif ticks then
		local steps=span/o.Step
		local limit=math.max(2,math.floor(length/14))
		local divisions=if steps<=limit and steps%1==0 then steps else math.min(10,limit)
		for j=0,divisions do
			local tick=box(rail,0,0,2,if j==0 or j==divisions or j*2==divisions then 12 else 7,dim,1)
			tick.AnchorPoint=Vector2.new(.5,.5)
			tick.Position=UDim2.fromScale(j/divisions,.5)
		end
	end
	local thumbs={}
	local idleW=if fillStyle then 5 elseif minimal then 3 elseif ticks then 10 else 14
	local idleH=if fillStyle then 18 elseif minimal then 12 else 14
	for i=1,count do
		local knob=box(rail,0,0,idleW,idleH,if fillStyle then ink else accent,
			if ticks or minimal or fillStyle then 2 else 10)
		knob.Name=if not dual then "Thumb" elseif i==1 then "Low" else "High"
		knob.AnchorPoint=Vector2.new(.5,.5)
		knob.Position=UDim2.fromScale(fraction(read(i)),.5)
		if not (minimal or fillStyle or ticks) then
			local dot=box(knob,0,0,if center then 7 else 4,if center then 7 else 4,bg,4)
			dot.AnchorPoint=Vector2.new(.5,.5)
			dot.Position=UDim2.fromScale(.5,.5)
		end
		thumbs[i]=knob
	end
	local held,over=nil,false
	local function resize()
		for i,thumb in thumbs do
			local size=if held==i then 5 elseif over and not held then 2 else 0
			move(win,thumb,if held then .08 else .14,{Size=px(idleW+size,idleH+size)})
		end
	end
	hit.MouseEnter:Connect(function() if Input.MouseEnabled and not held then over=true resize() end end)
	hit.MouseLeave:Connect(function() over=false resize() end)
	-- Use carriage position as the shared animation clock for track and readouts.
	local carriages={}
	local function sync()
		local first=if dual then carriages[1].Position.X.Scale else origin
		local last=carriages[count].Position.X.Scale
		selected.Position=UDim2.fromScale(math.min(first,last),0)
		selected.Size=UDim2.new(math.abs(last-first),0,0,thickness)
	end
	for i,thumb in thumbs do
		local carriage=box(rail,0,0,0,0,nil)
		carriage.Position=thumb.Position
		thumb.Parent=carriage
		thumb.Position=px(0,0)
		carriages[i]=carriage
	end
	local animating={}
	for i,carriage in carriages do
		carriage:GetPropertyChangedSignal("Position"):Connect(function()
			if not rail.Parent then return end
			sync()
			if animating[i] then
				local v=o.Min+math.round(carriage.Position.X.Scale*span/o.Step)*o.Step
				display(i,math.clamp(v,o.Min,o.Max))
			end
		end)
	end
	local initial=true
	c.Paint=function()
		local duration=if initial or held or win.ReduceMotion then 0 else .15
		for i,carriage in carriages do
			local target=UDim2.fromScale(fraction(read(i)),.5)
			animating[i]=duration>0
			move(win,carriage,duration,{Position=target},0,function()
				animating[i]=false
				display(i,read(i))
			end)
		end
		if duration==0 then sync() end
		initial=false
	end
	c.Paint()
	local function relative(pos)
		return math.clamp((pos.X-rail.AbsolutePosition.X)/math.max(1,rail.AbsoluteSize.X),0,1)
	end
	local chooseSide=false
	local function slide(pos)
		if not held or not hit.Parent or not c.Paint then return end
		local f=relative(pos)
		if chooseSide then
			held=if f<=fraction(read(1)) then 1 else 2
			resize()
		end
		set(held,o.Min+span*f)
		if dual and read(1)~=read(2) then chooseSide=false end
	end
	hit.InputBegan:Connect(function(input)
		if not pointer(input) or not c.Paint then return end
		if input.UserInputType==Enum.UserInputType.Touch then over=false end
		local f=relative(input.Position)
		held=if dual and f>(fraction(read(1))+fraction(read(2)))/2 then 2 else 1
		chooseSide=dual and read(1)==read(2)
		resize()
		slide(input.Position)
		if animating[1] or animating[2] then c.Paint() end
	end)
	win:_drag(hit,slide,function()
		held=nil
		if hit.Parent then resize() end
	end)
	local height=titleH+hh+hitH-3
	if o.Description and o.Description~="" then
		local n=measure(o.Description,w,12)
		label(p,o.Description,x,y+height,w,n,dim,12,false,false,true)
		height+=n+6
	end
	return height
end
