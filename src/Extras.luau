-- Luau | Extras.luau | Roblox client | Status and selection controls
local function extraRow(win,p,c,y,w)
	local o=c.Options
	local title=o.Title or ""
	local accent=if c.Locked then dim else o.Color or win.Accent
	local x,height=12,0
	local function heading()
		if title=="" then return 6 end
		local h=measure(title,w)+8
		label(p,title,x,y,w,h,ink,13,false,false,true)
		return h
	end
	if c.Kind=="Badge" then
		local text=tostring(c.Value or "")
		if text=="" then text=title title="" end
		local width=math.min(w,32+Text:GetTextSize(text,12,boldFace,Vector2.new(4096,100)).X)
		local h=math.max(24,measure(text,width-27,12)+5)
		local stacked=title~="" and (w-width<80 or measure(title,w-width-10)>34)
		local left=if title=="" or stacked then x else x+w-width
		local top
		if stacked then
			top=heading()
			height=top+h+8
		else
			height=math.max(39,h+12)
			top=(height-h)/2
			if title~="" then label(p,title,x,y,w-width-10,height,ink,13,false,false,true) end
		end
		local pill=box(p,left,y+top,width,h,nil)
		pill.Name="StatusBadge"
		box(pill,9,(h-6)/2,6,6,accent,3)
		label(pill,text,20,0,width-20,h,ink,12,false,false,true)
	elseif c.Kind=="Progress" then
		local width=math.min(86,math.floor(w*.43))
		local h=math.max(33,measure(title,w-width-8)+9)
		label(p,title,x,y,w-width-8,h,ink,13,false,false,true)
		local out=label(p,"",x+w-width,y,width,h,ink,12,false)
		out.TextXAlignment=Enum.TextXAlignment.Right
		local track=box(p,x,y+h,w,6,line,3)
		local fill=box(track,0,0,0,6,accent,3)
		fill.Name="ProgressFill"
		local function paint(duration)
			local ratio=math.clamp((c.Value-o.Min)/(o.Max-o.Min),0,1)
			out.Text=if o.Suffix then string.format("%.5g",c.Value)..o.Suffix else math.round(ratio*100).."%"
			move(win,fill,duration,{Size=px(math.round(w*ratio),6)})
		end
		paint(0)
		c.Paint=function() paint(.2) end
		height=h+17
	else
		height=heading()
		local count=#o.Items
		if count==0 then
			label(p,"No options",x,y+height,w,28,dim,12)
			height+=33
		else
			-- Balance rows so wrapping never leaves a single narrow trailing option.
			local capacity=math.max(1,math.floor((w-2)/67))
			local rows=math.ceil(count/capacity)
			local cols=math.ceil(count/rows)
			local cell=math.max(1,math.floor((w-2)/cols)-4)
			local h=if Input.TouchEnabled then 40 else 31
			for _,item in o.Items do h=math.max(h,measure(tostring(item),cell-12,12)+10) end
			local options={}
			local tray=box(p,x,y+height,w,rows*(h+4)+2,bg,9)
			tray.Name="Segmented"
			for i,item in o.Items do
				local r=math.floor((i-1)/cols)
				local n=math.min(cols,count-r*cols)
				local step=(w-2)/n
				local width=math.floor(step)-4
				local b=box(tray,3+((i-1)%cols)*step,3+r*(h+4),width,h,nil,6,function()
					if not c.Locked then c:Set(item) end
				end)
				b.Name=tostring(item)
				local mark=box(b,0,0,width,h,panel:Lerp(line,.3),6)
				local text=label(b,tostring(item),5,0,width-10,h,dim,12,false,true,true)
				options[i]={Mark=mark,Text=text,Value=item}
				if not c.Locked then feedback(win,b,accent) end
			end
			local function paint(duration)
				for _,choice in options do
					local selected=c.Value==choice.Value
					move(win,choice.Mark,duration,{BackgroundTransparency=if selected then 0 else 1})
					move(win,choice.Text,duration,{TextColor3=if selected then ink else dim})
				end
			end
			paint(0)
			c.Paint=function() paint(.14) end
			height+=rows*(h+4)+10
		end
	end
	local description=if c.Locked then o.LockReason or "Locked" else o.Description
	if description and description~="" then
		local n=measure(description,w,12)
		label(p,description,x,y+height,w,n,dim,12,false,false,true)
		height+=n+6
	end
	return height
end
