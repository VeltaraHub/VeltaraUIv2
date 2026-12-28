local function row(win,p,c,y,w)
	if c.Hidden then return 0 end
	local k,o=c.Kind,c.Options
	local x=12
	local title=o.Title or ""
	local a=win.Accent
	local h=if Input.TouchEnabled then 44 else 39
	if k=="Badge" or k=="Progress" or k=="Segmented" then return extraRow(win,p,c,y,w) end
	local function describe(height,text)
		if not text or text=="" then return height end
		local n=measure(text,w,12)
		label(p,text,x,y+height,w,n,dim,12,false,false,true)
		return height+n+6
	end
	if c.Locked then
		local n=math.max(h,measure(title,w-85)+10)
		icon(p,"Shield",x,y,21,n,dim)
		label(p,title,x+27,y,w-85,n,dim,13,false,false,true)
		label(p,"Locked",x+w-54,y,54,n,dim,12,true,true)
		return describe(n,o.LockReason or o.Description)
	end
	if k=="Divider" then box(p,x,y+6,w,1,line) return 13 end
	if k=="Image" then
		picture(p,o.Image,x,y+4,w,o.Height or 86)
		return (o.Height or 86)+8
	end
	if k=="Label" or k=="Paragraph" then
		local offset=if o.Icon then 29 else 0
		local n=math.max(32,measure(title,w-offset,13))
		if o.Icon then icon(p,o.Icon,x,y+4,20,n,a) end
		label(p,title,x+offset,y+4,w-offset,n,o.Color or (if k=="Label" then dim else ink),13,k=="Paragraph",false,true)
		return describe(n+8,o.Content or o.Description)
	end
	if k=="Button" then
		local n=math.max(h,measure(title,w-10)+16)
		local b=box(p,x,y+4,w,n-8,panel:Lerp(a,.13),7,function() c:Fire() end)
		outline(b,panel:Lerp(a,.32))
		feedback(win,b)
		label(b,title,5,0,w-10,n-8,ink,13,true,true,true)
		return describe(n,o.Description)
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
		local b=box(p,x+offset,y,w-offset,hh,nil,nil,function() c:Toggle() end)
		if bindable then
			b.Position=px(x,y)
			b.Size=px(tw,hh)
			local target=box(p,x+w-43,y,43,hh,nil,nil,function() c:Toggle() end)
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
		local out=make("TextBox",pill,{Name="SliderValue",Text="",ClearTextOnFocus=false,BackgroundTransparency=1,
			TextColor3=a,Font=Enum.Font.GothamBold,TextSize=12,ClipsDescendants=true})
		place(out,0,-3,cw,29)
		local function display()
			if not out:IsFocused() then out.Text=string.format("%.7g",c.Value)..(o.Suffix or "") end
		end
		out.Focused:Connect(function()
			out.Text=string.format("%.10g",c.Value)
			out.CursorPosition=#out.Text+1
			out.SelectionStart=1
		end)
		out.FocusLost:Connect(function()
			if not out.Parent then return end
			if finiteNumber(out.Text) then c:Set(tonumber(out.Text)) end
			display()
		end)
		local hit=box(p,x,y+hh-7,w,26,nil,nil,function() end)
		local rail=box(hit,0,10,w,5,line,3)
		local fill=box(rail,0,0,1,5,a,3)
		local knob=box(hit,0,6,13,13,a,7)
		box(knob,4,4,5,5,ink,3)
		local first=true
		c.Paint=function()
			local f=math.clamp((c.Value-o.Min)/(o.Max-o.Min),0,1)
			display()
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
		c.Paint=function() if field.Text~=c.Value then field.Text=c.Value end end
		local previous=c.Value
		field:GetPropertyChangedSignal("Text"):Connect(function()
			if field.Text==c.Value then previous=field.Text return end
			if o.Numeric and not field.Text:match("^[%+%-]?%d*%.?%d*$") then
				field.Text=previous
				return
			end
			previous=field.Text
			if o.Finished==false then c:Set(field.Text) end
		end)
		field.FocusLost:Connect(function()
			if not field.Parent then return end
			c:Set(field.Text)
			field.Text=c.Value
		end)
	elseif k=="Keybind" then
		chip(p,if win.Binding==c then "Press key" else c.Value.Name,cx,cy,cw,30,win.Binding==c,a,function()
			win.Binding=if win.Binding==c then nil else c
			win:_queue()
		end)
	elseif dropdown or k=="ColorPicker" then
		local b
		if dropdown then
			local value=if k=="MultiDropdown" then table.concat(c.Value,", ") else tostring(c.Value or "")
			b=box(p,cx,cy,cw,30,panel:Lerp(line,.44),7,function() win:_dropdown(c,b) end)
			b.Name="Dropdown"
			feedback(win,b)
			outline(b)
			label(b,if value=="" then "Select…" else value,8,0,cw-28,30,ink,12)
			icon(b,"Down",cw-21,0,18,30,a)
		else
			b=box(p,cx+4,cy+3,32,24,c.Value,7,function() win:_color(c,b) end)
			b.Name="Swatch"
			if o.AllowAlpha then b.BackgroundTransparency=1-c.Alpha end
			outline(b)
		end
		c.Anchor=b
	end
	return describe(total,o.Description)
end
