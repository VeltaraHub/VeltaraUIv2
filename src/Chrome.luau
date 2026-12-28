local function textWidth(s,size)
	return Text:GetTextSize(s,size,boldFace,Vector2.new(10000,100)).X
end

local function overlay(win,l)
	local cover=box(win.Chrome,0,0,l.W,l.H,bg,14,function() win.Modal=nil win:_queue() end)
	win.Cover=cover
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
			local n=math.max(24,measure(item.Title,w-64,15))
			icon(list,item.Icon or "Bell",2,y,21,n,item.Color or win.Accent)
			label(list,item.Title,28,y,w-62,n,item.Color or win.Accent,13,true,false,true)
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
		local sync=strip(chrome,win.Children,win.Page,4,bar+2,l.W-8,40,a)
		win.SyncSidebar=function() sync(win.Page) end
		return
	end
	local compact=side<100
	local search=not compact and h>=390
	local footer=not compact and h>=450
	local top=bar+(if search then 56 else 6)
	local view=h-top-(if footer then 62 else 7)
	place(win.Side,0,top,side,view)
	win.Side.BackgroundColor3=sidebar
	win.Side.BackgroundTransparency=win.Transparency
	win.SideTop=box(chrome,0,bar,side,top-bar,sidebar)
	win.SideTop.BackgroundTransparency=win.Transparency
	win.SideBottom=box(chrome,0,top+view,side,h-top-view,sidebar)
	win.SideBottom.BackgroundTransparency=win.Transparency
	box(chrome,side,bar,1,h-bar,line).BackgroundTransparency=.3
	local items,marker,selection,input={},nil,nil,nil
	local function paint(item,on,duration)
		local color=if on then a else dim
		if item.Title then move(win,item.Title,duration,{TextColor3=if on then ink else dim}) end
		local glyph=item.Icon
		if glyph:IsA("ImageLabel") then move(win,glyph,duration,{ImageColor3=color})
		elseif glyph:IsA("TextLabel") then move(win,glyph,duration,{TextColor3=color})
		else
			for _,path in glyph:GetChildren() do
				if path:IsA("Path2D") then move(win,path,duration,{Color3=color}) end
			end
		end
	end
	local function selectPage(scrollY,instant)
		local item=items[win.Page]
		if not item or not marker then return end
		if selection==item then return end
		if selection then paint(selection,false,.13) end
		selection=item
		paint(item,true,if instant then 0 else .13)
		marker.Visible=true
		move(win,marker,if instant then 0 else .19,{Position=px(9,item.Y),Size=px(side-18,item.Height)})
		if instant and not win.Enter then return end
		local offset=math.clamp(scrollY,math.min(item.Y,math.max(0,item.Y+item.Height-view)),item.Y)
		win.Side.CanvasPosition=Vector2.new(0,offset)
	end
	local function populate(query,old)
		win.Side:ClearAllChildren()
		items,marker,selection={},nil,nil
		if query~="" then results(win,win.Side,side,query,view) return end
		marker=box(win.Side,9,0,side-18,38,sidebar:Lerp(a,.12),7)
		marker.Name="PrismIndicator"
		marker.Visible=false
		local edge=box(marker,0,0,3,16,a,1)
		edge.Position=UDim2.new(0,0,.5,-8)
		local tip=box(edge,1,12,3,7,a,1)
		tip.Rotation=-32
		local y,last=2,nil
		for _,page in win.Children do
			local o=page.Options
			if not compact and o.Group and o.Group~=last then
				label(win.Side,string.upper(o.Group),15,y,side-24,28,dim,11,true)
				last=o.Group
				y+=28
			end
			local name=o.Title
			local ph=math.max(if Input.TouchEnabled then 42 else 37,if compact then 40 else measure(name,side-60,14)+10)
			local b=box(win.Side,10,y,side-20,ph,nil,7,function()
				win.Query=""
				page:Select()
			end)
			b.Name=o.Title
			if compact then tooltip(win,b,o.Title) end
			local glyph=icon(b,o.Icon or "Star",7,0,22,ph,dim)
			-- The selection owns icon tint. Hover only affects the button surface.
			glyph.Name="PageIcon"
			local badge=if o.Badge~=nil then tostring(o.Badge) else ""
			local bw=if badge=="" then 0 else math.min(50,textWidth(badge,11)+10)
			local title=if compact then nil else label(b,name,34,0,side-59-bw,ph,dim,13,false,false,true)
			if bw>0 then
				if compact then box(b,27,5,6,6,a,3)
				else label(b,badge,side-24-bw,0,bw,ph,a,11,true,true) end
			end
			items[page]={Y=y,Height=ph,Title=title,Icon=glyph}
			feedback(win,b)
			y+=ph+3
		end
		if y==2 then label(win.Side,"No matches",12,0,side-24,32,dim,12) end
		resizeCanvas(win.Side,side,y+4,view,old)
		selectPage(old,true)
	end
	populate(if search then win.Query else "",sideOld)
	if search then
		local field=box(chrome,12,bar+12,side-24,34,panel,8)
		icon(field,"Search",6,0,20,34,dim)
		input=make("TextBox",field,{Name="Search",Text=win.Query,PlaceholderText="Search all…",
			Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=ink,PlaceholderColor3=dim,
			BackgroundTransparency=1,ClearTextOnFocus=false,ClipsDescendants=true,TextXAlignment=Enum.TextXAlignment.Left})
		place(input,31,0,side-62,34)
		ringFor(input,field)
		input:GetPropertyChangedSignal("Text"):Connect(function()
			if not input.Parent or string.lower(input.Text)==win.Query then return end
			win.Query=string.lower(input.Text)
			populate(win.Query,0)
		end)
	end
	win.SyncSidebar=function()
		if search and input.Text~=win.Query then input.Text=win.Query end
		if not marker then populate(win.Query,0) else selectPage(win.Side.CanvasPosition.Y,false) end
	end
	if footer then
		box(chrome,14,h-60,side-28,1,line)
		label(chrome,win.Options.Footer or "Prism Blue",16,h-54,side-30,22,a,13,true)
		label(chrome,win.Options.FooterText or Players.LocalPlayer.DisplayName,16,h-32,side-30,19,dim,12)
	end
end
