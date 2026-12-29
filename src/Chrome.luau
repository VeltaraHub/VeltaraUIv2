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
	local items,selection,input={},nil,nil
	local blocks={}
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
		if not item then return end
		if selection==item then return end
		if selection then
			paint(selection,false,.13)
			if selection.Marker~=item.Marker then selection.Marker.Visible=false end
		end
		selection=item
		paint(item,true,if instant then 0 else .13)
		local highlight=item.Marker
		local animate=not instant and highlight.Visible
		highlight.Visible=true
		move(win,highlight,if animate then .19 else 0,{Position=px(item.Left,item.Offset),Size=px(side-2*item.Left,item.Height)})
		if instant and not win.Enter then return end
		local y=item.Block.Y+item.Offset
		if item.Block.Name and win:IsGroupCollapsed(item.Block.Name) then y-=item.Offset+item.Block.HeaderHeight end
		local offset=math.clamp(scrollY,math.min(y,math.max(0,y+item.Height-view)),y)
		win.Side.CanvasPosition=Vector2.new(0,offset)
	end
	local function layoutGroups(instant)
		local duration=if instant then 0 else .2
		local y=2
		for _,block in blocks do
			local closed=block.Name and win:IsGroupCollapsed(block.Name)
			if block.Header then
				move(win,block.Header,duration,{Position=px(0,y)})
				move(win,block.Arrow,duration,{Rotation=if closed then -90 else 0})
				y+=block.HeaderHeight
			end
			block.Y=y
			local height=if closed then 0 else block.Height
			block.Body.Visible=true
			block.Body.Interactable=not closed
			move(win,block.Body,duration,{Position=px(0,y),Size=px(side,height)},nil,function()
				if block.Body.Parent then block.Body.Visible=not closed end
			end)
			y+=height
		end
		move(win,win.Side,duration,{CanvasSize=px(0,y+4)})
	end
	local function populate(query,old)
		win.LayoutGroups=nil
		blocks={}
		move(win,win.Side,0,{CanvasSize=win.Side.CanvasSize})
		win.Side:ClearAllChildren()
		items,selection={},nil
		if query~="" then results(win,win.Side,side,query,view) return end
		local block
		for _,page in win.Children do
			local o=page.Options
			local group=if not compact and type(o.Group)=="string" and o.Group~="" then o.Group else nil
			if not block or block.Name~=group then
				block={Name=group,Height=0,Y=0}
				table.insert(blocks,block)
				if group then
					local hh=if Input.TouchEnabled then 42 else 34
					block.HeaderHeight=hh+4
					local header=box(win.Side,0,0,side,hh)
					header.Name="Group_"..group
					block.Header=header
					local button=box(header,9,0,side-18,hh,panel,8,function()
						win:SetGroupCollapsed(group,not win:IsGroupCollapsed(group))
					end)
					feedback(win,button)
					icon(button,o.GroupIcon or "Layers",6,0,21,hh,a)
					label(button,group,32,0,side-78,hh,ink,14,true)
					local arrow=box(button,side-34,hh/2,18,18)
					arrow.Name="Chevron"
					arrow.AnchorPoint=Vector2.new(.5,.5)
					icon(arrow,"Down",0,0,18,18,dim)
					block.Arrow=arrow
				end
				local body=box(win.Side,0,0,side,0)
				body.Name=if group then "Pages_"..group else "Ungrouped"
				body.ClipsDescendants=true
				block.Body=body
				local highlight=box(body,0,0,1,1,sidebar:Lerp(a,.12),7)
				highlight.Name="PrismIndicator"
				highlight.Visible=false
				block.Marker=highlight
			end
			local y=block.Height
			local left=if group then 16 else 9
			local name=o.Title
			local ph=math.max(if Input.TouchEnabled then 42 else 37,if compact then 40 else measure(name,side-41-2*left,14)+10)
			local b=box(block.Body,left+1,y,side-2*left-2,ph,nil,7,function()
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
			local title=if compact then nil else label(b,name,34,0,side-41-2*left-bw,ph,dim,13,false,false,true)
			if bw>0 then
				if compact then box(b,27,5,6,6,a,3)
				else label(b,badge,side-6-2*left-bw,0,bw,ph,a,11,true,true) end
			end
			items[page]={Block=block,Offset=y,Left=left,Marker=block.Marker,Height=ph,Title=title,Icon=glyph}
			feedback(win,b)
			block.Height+=ph+3
		end
		win.LayoutGroups=layoutGroups
		layoutGroups(true)
		if #blocks==0 then label(win.Side,"No matches",12,0,side-24,32,dim,12) end
		resizeCanvas(win.Side,side,win.Side.CanvasSize.Y.Offset,view,old)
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
		if not win.LayoutGroups then populate(win.Query,0) else selectPage(win.Side.CanvasPosition.Y,false) end
	end
	if footer then
		box(chrome,14,h-60,side-28,1,line)
		label(chrome,win.Options.Footer or "VeltaraUI",16,h-54,side-30,22,a,13,true)
		label(chrome,win.Options.FooterText or Players.LocalPlayer.DisplayName,16,h-32,side-30,19,dim,12)
	end
end
