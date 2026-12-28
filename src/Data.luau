-- Luau | Data.luau | Roblox client | Compact readouts and async states
local function spinner(win,p,x,y,size)
	local ring=box(p,x,y,size,size,nil)
	ring.Name="Spinner"
	local arc=make("Path2D",ring,{Color3=win.Accent,Thickness=2,Visible=true})
	local points={}
	for i=0,18 do
		local a=i*math.pi/12
		points[i+1]=Path2DControlPoint.new(UDim2.fromScale(.5+.4*math.cos(a),.5+.4*math.sin(a)),px(0,0),px(0,0))
	end
	arc:SetControlPoints(points)
	local track
	local function sync()
		if not ring.Parent then return end
		if win.ReduceMotion or not win.Main.Visible then
			if track then track:Cancel() track=nil end
		elseif not track then
			track=Tween:Create(ring,TweenInfo.new(.9/(win.AnimationSpeed or 1),Enum.EasingStyle.Linear,Enum.EasingDirection.In,-1),{Rotation=360})
			track:Play()
		end
	end
	local visibility=win.Main:GetPropertyChangedSignal("Visible"):Connect(sync)
	ring.Destroying:Connect(function()
		visibility:Disconnect()
		if track then track:Cancel() end
	end)
	sync()
	return ring
end

local function dataRow(win,p,c,y,w)
	local o,k=c.Options,c.Kind
	local title=o.Title or ""
	local typeStyle=toastStyles[string.lower(o.Type or "accent")] or toastStyles.accent
	local tint=o.Color or (if bg.R>.5 then typeStyle[4] else typeStyle[3]) or win.Accent
	local x,h=12,5
	local function lineText(text,offset,color,size,bold)
		if not text or text=="" then return end
		text=tostring(text)
		local n=measure(text,w-offset,size)+2
		label(p,text,x+offset,y+h,w-offset,n,color,size,bold,false,true)
		h+=n
	end
	if k=="Status" then
		local text=tostring(c.Value or "")
		local width=math.min(w,18+Text:GetTextSize(text,12,regular,Vector2.new(4096,100)).X)
		local stacked=title~="" and width+80>w
		if stacked then lineText(title,0,ink,13,false) end
		local left=if stacked or title=="" then x else x+w-width
		local n=math.max((win.RowHeight or 34)-10,measure(text,width-15,12))
		if left>x then
			n=math.max(n,measure(title,w-width-8))
			label(p,title,x,y+h,w-width-8,n,ink,13,false,false,true)
		end
		box(p,left,y+h+(n-7)/2,7,7,tint,4).Name="StatusDot"
		label(p,text,left+15,y+h,width-15,n,ink,12,false,false,true)
		h+=n
	elseif k=="Alert" or k=="EmptyState" or k=="Spinner" then
		local offset=30
		if k=="Spinner" then spinner(win,p,x+2,y+h+3,17)
		else icon(p,o.Icon or (if k=="EmptyState" then "Layers" else typeStyle[2]),x,y+h,22,24,tint) end
		lineText(title,offset,ink,13,true)
		lineText(o.Description or o.Content,offset,dim,12,false)
		return math.max(h+7,38)
	else
		lineText(title,0,ink,13,true)
		local values=if type(c.Value)=="table" then c.Value else {}
		if #values==0 then
			lineText(o.EmptyText or "No data yet",0,dim,12,false)
		elseif k=="Sparkline" then
			local height=math.clamp(o.Height or 48,26,140)
			local graph=box(p,x+2,y+h+3,w-4,height,nil)
			graph.Name="Sparkline"
			local lo,hi=math.huge,-math.huge
			for _,v in values do
				if finiteNumber(v) then lo=math.min(lo,tonumber(v)) hi=math.max(hi,tonumber(v)) end
			end
			local points={}
			local count=math.min(48,#values)
			for i=1,count do
				local t=if count==1 then .5 else (i-1)/(count-1)
				local v=values[1+math.round((#values-1)*t)]
				local f=if not finiteNumber(v) or hi==lo then .5 else .95-.9*(tonumber(v)-lo)/(hi-lo)
				points[i]=Path2DControlPoint.new(UDim2.fromScale(t,f),px(0,0),px(0,0))
				if i==count then box(graph,(w-4)*t-2,height*f-2,5,5,tint,3) end
			end
			if count>1 then
				local plot=make("Path2D",graph,{Color3=tint,Thickness=1.75,Visible=true})
				plot:SetControlPoints(points)
			end
			h+=height+6
		elseif k=="Timeline" then
			for i,item in values do
				local e=if type(item)=="table" then item else {Title=tostring(item)}
				local start=h
				lineText(e.Title or e.Text,18,ink,13,false)
				lineText(e.Description or e.Content,18,dim,12,false)
				lineText(e.Time,18,dim,11,false)
				h=math.max(start+22,h)+6
				if i<#values then box(p,x+5,y+start+14,1,h-start-6,line) end
				box(p,x+2,y+start+8,7,7,e.Color or tint,4)
			end
		elseif k=="DataTable" then
			local cols=o.Columns or {}
			local count=math.max(1,#cols,if type(values[1])=="table" then #values[1] else 1)
			local columnWidth=math.max(85,math.floor(w/count))
			local width=columnWidth*count
			local tableView=scroll(p)
			tableView.Name="DataTable"
			tableView.ScrollingDirection=Enum.ScrollingDirection.XY
			local top=0
			local function renderRow(row,header)
				local n=29
				local cells={}
				for i=1,count do
					local spec=cols[i]
					local key=if type(spec)=="table" then spec.Key or spec.Title else spec
					local value=if header then (if type(spec)=="table" then spec.Title or key else spec)
						elseif type(row)~="table" then (if i==1 then row else nil)
						elseif row[i]~=nil then row[i] else row[key]
					cells[i]=if value==nil then "" else tostring(value)
					n=math.max(n,measure(cells[i],columnWidth-10,12)+6)
				end
				for i,text in cells do
					label(tableView,text,(i-1)*columnWidth,top,columnWidth-10,n,if header then dim else ink,12,header,false,true)
				end
				top+=n
				box(tableView,0,top-1,width,1,line).BackgroundTransparency=.35
			end
			if #cols>0 then renderRow(cols,true) end
			for _,row in values do renderRow(row,false) end
			local height=math.min(top+5,math.max(64,o.Height or 190))
			place(tableView,x,y+h,w,height)
			tableView.CanvasSize=px(width,top+5)
			h+=height
		end
	end
	lineText(o.Description,0,dim,12,false)
	return h+5
end
