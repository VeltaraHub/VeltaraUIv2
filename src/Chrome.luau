local function textWidth(s,size)
	return Text:GetTextSize(s,size,boldFace,Vector2.new(10000,100)).X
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
