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
	make("UIGradient",card,{Color=ColorSequence.new(rgb(244,246,252),rgb(214,220,238)),Rotation=75})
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
		if c.Kind=="Badge" or c.Kind=="Segmented" or c.Kind=="Dropdown" or c.Kind=="MultiDropdown" or c.Kind=="ColorPicker" then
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
			if section.Options.FullWidth and l.Cols>1 then col=0 end
			local x=if col==0 then 1 else 1+(col-1)*(l.Column+12)
			table.insert(cards,drawSection(win,win.Scroll,section,x,if col==0 then l.Body-6 else l.Column,col))
		end
	end
	local function reflow(instant)
		local heights={base,base}
		local t=if instant then 0 else .21
		for _,card in cards do
			local col=card.Column
			if col==0 then
				local y=math.max(heights[1],heights[2])
				local bottom=y+card.Layout(y,t)+12
				heights[1],heights[2]=bottom,bottom
			else heights[col]+=card.Layout(heights[col],t)+12 end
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
		widths[i]=math.max(68,Text:GetTextSize(text,13,boldFace,Vector2.new(2000,40)).X+22)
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
