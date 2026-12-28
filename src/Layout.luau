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
	local style=o.Style or win.Options.SectionStyle or "Default"
	local flat=style=="Flat"
	local card=box(parent,x,0,w,1,if flat then nil elseif style=="Subtle" then bg:Lerp(panel,.55) else panel,10)
	card.Name=o.Title
	section.Card=card
	card.Visible=not section.Hidden
	card.ClipsDescendants=true
	if style=="Default" then outline(card,line).Transparency=.28 end
	local h=math.max(44,measure(o.Title,w-65,15)+14)
	local head=box(card,0,0,w,h,nil,8,function() section:SetCollapsed(not section.Collapsed) end)
	feedback(win,head)
	icon(head,o.Icon or "Star",10,(h-22)/2,22,22,dim)
	label(head,o.Title,39,0,w-66,h,ink,14,true,false,true)
	if not flat then box(card,12,h-1,w-24,1,line).BackgroundTransparency=.32 end
	local arrow=box(head,w-21,h/2,18,18,nil)
	arrow.AnchorPoint=Vector2.new(.5,.5)
	icon(arrow,"Down",0,0,18,18,dim)
	local rows={}
	for _,c in section.Children do
		local slot=box(card,0,h,w,0,nil)
		slot.ClipsDescendants=true
		c.Slot=slot
		attachContext(win,slot,c)
		if c.Options.Tooltip then tooltip(win,slot,c.Options.Tooltip) end
		local item={Slot=slot}
		local function render()
			c.UpdateTitle=nil c.Paint=nil
			c.Anchor=nil
			c.Chevron=nil
			slot:ClearAllChildren()
			slot.Visible=not c.Hidden
			local pad=if win.Density=="Spacious" then 18 elseif win.Density=="Comfortable" then 14 else 12
			local content=slot
			if pad~=12 then content=box(slot,pad-12,0,w-2*(pad-12),0,nil) end
			item.Height=row(win,content,c,0,w-2*pad)
			if content~=slot then content.Size=px(w-2*(pad-12),item.Height) end
			if not c.Hidden then
				local frozen=c.Disabled or c.Loading
				slot.Interactable=not frozen
				if frozen then
					local mask=box(slot,0,0,w,item.Height,panel,6)
					mask.BackgroundTransparency=.42
					mask.ZIndex=4
					if c.Loading then spinner(win,mask,w/2-9,math.max(0,(item.Height-18)/2),18) end
				end
				if c.Error and c.Error~="" then
					local msg=tostring(c.Error)
					local eh=measure(msg,w-24,12)
					label(slot,msg,12,item.Height,w-24,eh,if bg.R>.5 then rgb(157,26,52) else rgb(255,142,156),12,false,false,true)
					item.Height+=eh+4
				end
			end
			if not c.Paint then c.Paint=c.RefreshRow end
		end
		c.RefreshRow=function()
			if not slot.Parent then return end
			render()
			if win.Reflow then win.Reflow() end
		end
		render()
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
	return {Layout=layout,Column=col,Section=section}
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
		local gap=if win.Density=="Spacious" then 16 elseif win.Density=="Comfortable" then 12 else 8
		local t=if instant then 0 else .21
		for _,card in cards do
			if card.Section.Hidden then continue end
			local col=card.Column
			if col==0 then
				local y=math.max(heights[1],heights[2])
				local bottom=y+card.Layout(y,t)+gap
				heights[1],heights[2]=bottom,bottom
			else heights[col]+=card.Layout(heights[col],t)+gap end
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
		widths[i]=math.max(64,Text:GetTextSize(t.Options.Title,13,boldFace,Vector2.new(2000,40)).X+22)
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
	local offset=4
	local marker=box(s,offset,h-6,1,2,accent,1)
	marker.Name="Indicator"
	local entries={}
	for i,t in items do
		local button=box(s,offset,1,widths[i],h-6,nil,6,function() t:Select() end)
		local caption=label(button,t.Options.Title,2,0,widths[i]-4,h-6,dim,13,true,true)
		entries[t]={Caption=caption,Offset=offset,Width=widths[i]}
		if win then feedback(win,button) end
		offset+=widths[i]+4
	end
	local prior
	local function sync(nextTab)
		local info=entries[nextTab]
		if not info or prior==info then return end
		if prior then move(win,prior.Caption,.12,{TextColor3=dim}) end
		local duration=if prior then .19 else 0
		move(win,info.Caption,duration,{TextColor3=accent})
		move(win,marker,duration,{Position=px(info.Offset+10,h-6),Size=px(info.Width-20,2)})
		move(win,s,duration,{CanvasPosition=Vector2.new(math.clamp(info.Offset-(actual-info.Width)/2,0,math.max(0,total+4-actual)),0)})
		prior=info
	end
	sync(current)
	return sync
end
