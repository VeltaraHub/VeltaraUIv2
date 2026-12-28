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
	Down={{5,9,11,15,{11.6,15.6,12.4,15.6,13,15},19,9}},
	Right={{9,5,15,11,{15.6,11.6,15.6,12.4,15,13},9,19}},
	Bell={loop(5,11,{5,6,7.5,3,12,3},{16.5,3,19,6,19,11},{19,14,20,15,21,17},3,17,{4,15,5,14,5,11}),
		{9.5,20,{10.5,22,13.5,22,14.5,20}}},
	Home={loop(3,10,10.5,3.5,{11.5,2.6,12.5,2.6,13.5,3.5},21,10,21,18,
		{21,20,20,21,18,21},15,21,15,14,9,14,9,21,6,21,{4,21,3,20,3,18})},
	Dashboard={rect(3,3,7,7,1.6),rect(14,3,7,7,1.6),rect(3,14,7,7,1.6),rect(14,14,7,7,1.6)},
	Star={loop(10,3,{11,10,12,11,18,12},{12,13,11,14,10,21},{9,14,8,13,2,12},{8,11,9,10,10,3}),
		{19,2,19,8},{16,5,22,5}},
	Display={rect(2,3,20,14,2.5),{12,17,12,21},{7,21,17,21}},
	Controls={{2,6.5,5,6.5},{11,6.5,22,6.5},circle(8,6.5,3),{2,17.5,13,17.5},{19,17.5,22,17.5},circle(16,17.5,3)},
	Gift={rect(2,8,20,5,1.4),{4,13,4,19,{4,20.1,4.9,21,6,21},18,21,{19.1,21,20,20.1,20,19},20,13},{12,8,12,21},
		{8,8,{3,8,5,1,8.5,3},{10,3.8,11,6,12,8},{13,6,14,3.8,15.5,3},{19,1,21,8,16,8}}},
	Bag={loop(4,7,20,7,21,19,{21,20,20,21,19,21},5,21,{4,21,3,20,3,19}),
		{8,10,8,6,{8,1,16,1,16,6},16,10}},
	Shield={loop(12,2,{15,4,18,5,21,5},21,10,{21,16,17,20,12,22},{7,20,3,16,3,10},3,5,{6,5,9,4,12,2})},
	Layers={loop(2,7,12,2,22,7,12,12),{2,12,12,17,22,12},{2,17,12,22,22,17}},
	Info={circle(12,12,9.5),{12,11,12,17},{12,7,12,8}},
	Audio={{3,10,3,14},{7.5,6,7.5,18},{12,2,12,22},{16.5,8,16.5,16},{21,5,21,19}},
	Check={circle(12,12,9.5),{7,12,10.5,15.5,17,9}},
	Search={circle(10.5,10.5,7.5),{15.8,15.8,21.5,21.5}},
	Reset={{3,4,3,10,9,10},{3,10,{4,5.8,7.6,3,12,3},{17,3,21,7,21,12},{21,17,17,21,12,21},{8.5,21,5.7,19.3,4,16.5}}},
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
	Keyboard={rect(2,5,20,14,2),{7,15,17,15},{5,10,7,10},{9,10,11,10},{13,10,15,10},{17,10,19,10}},
	Link={{10,13,{14,17,17,12,20,9},{25,4,18,-1,14,4},12,6},{14,11,{10,7,7,12,4,15},{-1,20,6,25,10,20},12,18}},
	Bolt={loop(14,2,4,14,11,14,10,22,20,10,13,10)},
}
-- Round the crest and root of each tooth to avoid flashing sharp corners on rotation.
local gear=loop()
for i=0,7 do
	local theta=i*math.pi/4
	local c,s=math.cos(theta),math.sin(theta)
	local function point(x,y) return 12+x*c-y*s,12+x*s+y*c end
	local function curve(x1,y1,x2,y2,x3,y3)
		local a,b=point(x1,y1)
		local u,v=point(x2,y2)
		table.insert(gear,{a,b,u,v,point(x3,y3)})
	end
	local x,y=point(8,-2.5)
	table.insert(gear,x)
	table.insert(gear,y)
	curve(8.5,-1.7,10.3,-2.2,10.3,-1)
	curve(10.4,-.5,10.4,.5,10.3,1)
	curve(10.3,2.2,8.5,1.7,8,2.5)
end
table.insert(paths.Settings,gear)
local aliases={["⚙"]="Settings",["♫"]="Audio",["✓"]="Check",["×"]="Close",i="Info",
	Inventory="Box",Quest="Tasks",Shop="Bag",Event="Star",Teleport="Location",Forge="Flame",Visual="Eye",Music="Audio",
	Gear="Settings",Monitor="Display",User="Player",Sliders="Controls",Sparkles="Star",
	["chevron-down"]="Down",["chevron-right"]="Right",["shopping-bag"]="Bag"}
for name in paths do aliases[string.lower(name)]=name end
local names={}
for key,val in aliases do names[string.lower(key)]=val end
function Veltara:RegisterIcons(map)
	for name,id in map do
		local asset=tostring(id)
		if asset:match("^%d+$") then asset="rbxassetid://"..asset end
		assert(asset:match("^rbxassetid://%d+$"),"Expected an image asset ID")
		userIcons[name]=asset
	end
end
function Veltara:RegisterIcon(name,id) self:RegisterIcons({[name]=id}) end
function Veltara.GetIcons()
	local result={}
	for name in paths do table.insert(result,name) end
	for name in userIcons do if not paths[name] then table.insert(result,name) end end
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
-- Keep the small gaps in dense paths open on a 20 px canvas.
local fine={Settings=true,Dashboard=true,Gift=true,Keyboard=true,Tasks=true,Box=true,Audio=true,Map=true}
local function icon(p,name,x,y,w,h,color)
	name=userIcons[name] or names[string.lower(tostring(name))] or name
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
	local holder=box(p,math.round(x+w/2),math.round(y+h/2),d,d,nil)
	holder.AnchorPoint=Vector2.new(.5,.5)
	holder.Name="Icon"
	for _,stroke in strokes do
		if not compiled[stroke] then compiled[stroke]=compileStroke(stroke) end
		local path=make("Path2D",holder,{Color3=color,Thickness=if fine[name] or d==16 then 1.65 else 1.85,Closed=stroke.closed or false,Visible=true})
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
