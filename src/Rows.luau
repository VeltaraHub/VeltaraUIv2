local function focusRing(win,field,surface)
	local ring=outline(surface,win.Accent)
	ring.Transparency=1
	field.Focused:Connect(function() move(win,ring,.12,{Transparency=.12}) end)
	field.FocusLost:Connect(function()
		if ring.Parent then move(win,ring,.14,{Transparency=1}) end
	end)
end

local function row(win,p,c,y,w)
	if c.Hidden then return 0 end
	local k,o=c.Kind,c.Options
	local x=12
	local title=o.Title or ""
	local a=win.Accent
	local h=math.max(if Input.TouchEnabled then 44 else 0,win.RowHeight or 34)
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
	if k=="Slider" or k=="RangeSlider" then return sliderRow(win,p,c,y,w) end
	if k=="Checkbox" or k=="RadioGroup" or k=="NumberStepper" or k=="CopyButton" or k=="Accordion" then return inputRow(win,p,c,y,w) end
	if k=="DataTable" or k=="Status" or k=="Sparkline" or k=="Alert" or k=="EmptyState" or k=="Timeline" or k=="Spinner" then return dataRow(win,p,c,y,w) end
	if k=="Divider" then box(p,x,y+6,w,1,line) return 13 end
	if k=="Image" then
		picture(p,o.Image,x,y+4,w,o.Height or 86)
		return (o.Height or 86)+8
	end
	if k=="Label" or k=="Paragraph" then
		local offset=if o.Icon then 29 else 0
		local n=math.max(32,measure(title,w-offset,13))
		if o.Icon then icon(p,o.Icon,x,y+4,20,n,dim) end
		local caption=label(p,title,x+offset,y+4,w-offset,n,o.Color or (if k=="Label" then dim else ink),13,k=="Paragraph",false,true)
		c.UpdateTitle=function(text)
			if not caption.Parent or math.max(32,measure(text,w-offset,13))~=n then return false end
			caption.Text=text
			return true
		end
		return describe(n+8,o.Content or o.Description)
	end
	if k=="Button" then
		local n=math.max(h,measure(title,w-10)+16)
		local b=box(p,x,y+4,w,n-8,panel:Lerp(line,.5),7,function() c:Fire() end)
		outline(b,line).Transparency=.55
		feedback(win,b)
		label(b,title,5,0,w-10,n-8,ink,13,true,true,true)
		return describe(n,o.Description)
	end
	local dropdown=k=="Dropdown" or k=="MultiDropdown"
	local small=k=="Toggle" or k=="ColorPicker"
	local bindable=k=="Toggle" and o.Keybind~=false and Input.KeyboardEnabled and (not Input.TouchEnabled or Input.PreferredInput~=Enum.PreferredInput.Touch)
	local cw=if bindable then 97 elseif small then 36 elseif k=="Slider" then 66 else math.min(132,math.floor(w*.53))
	local stacked=not small and k~="Slider" and (w<215 or measure(title,w-cw-10)>33)
	local tw=if stacked then w else w-cw-10
	local th=measure(title,tw)
	local hh=if stacked then th+6 else math.max(h,th+8)
	label(p,title,x,y,tw,hh,ink,13,false,false,true)
	if stacked then cw=w end
	local cx=x+w-cw
	local inputH=if Input.TouchEnabled and not small then 38 else 30
	local cy=if stacked then y+hh else y+math.floor((hh-inputH)/2)
	local total=hh+(if stacked then inputH+8 else 0)
	if k=="Toggle" then
		local offset=if bindable then 61 else 0
		if bindable then
			local key=chip(p,if win.Binding==c then "…" elseif c.Key then win:GetBindingLabel(c) else "Bind",cx,cy+2,53,26,win.Binding==c,a,function()
				win.Binding=if win.Binding==c then nil else c
				win:_queue()
			end)
			key.Name="Bind"
			if not c.Key and win.Binding~=c then
				key.BackgroundTransparency=1
				local hint=key.TextLabel
				hint.TextColor3=dim
				hint.TextTransparency=1
				local function reveal(visible)
					if hint.Parent then move(win,hint,.12,{TextTransparency=if visible then 0 else 1}) end
				end
				p.MouseEnter:Connect(function() reveal(true) end)
				p.MouseLeave:Connect(function() reveal(false) end)
				key.SelectionGained:Connect(function() reveal(true) end)
				key.SelectionLost:Connect(function() reveal(false) end)
			end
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
		local carriage=box(rail,10,10,14,14,nil)
		carriage.AnchorPoint=Vector2.new(.5,.5)
		local knob=box(carriage,7,7,14,14,ink,7)
		knob.AnchorPoint=Vector2.new(.5,.5)
		local function paint(animate)
			local t=if animate then .18 else 0
			move(win,rail,t,{BackgroundColor3=if c.Value then a else line:Lerp(dim,.25)})
			move(win,carriage,t,{Position=px(if c.Value then 26 else 10,10)})
			local tint=if c.Value then bg else ink
			if t==0 or win.ReduceMotion then
				move(win,knob,0,{Size=px(14,14),BackgroundColor3=tint})
			else
				move(win,knob,.07,{Size=px(18,14),BackgroundColor3=tint},0,function()
					if knob.Parent then move(win,knob,.11,{Size=px(14,14)}) end
				end)
			end
		end
		paint(false)
		c.Paint=function() paint(true) end
	elseif k=="Textbox" then
		local field=make("TextBox",p,{Text=c.Value,PlaceholderText=o.Placeholder or "",ClearTextOnFocus=false,
			TextSize=12,Font=Enum.Font.Gotham,TextColor3=ink,PlaceholderColor3=dim,BackgroundColor3=bg,BorderSizePixel=0,ClipsDescendants=true})
		place(field,cx,cy,cw,inputH)
		focusRing(win,field,field)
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
		chip(p,if win.Binding==c then "Press key" else win:GetBindingLabel(c),cx,cy,cw,inputH,win.Binding==c,a,function()
			win.Binding=if win.Binding==c then nil else c
			win:_queue()
		end)
	elseif dropdown or k=="ColorPicker" then
		local b
		if dropdown then
			b=box(p,cx,cy,cw,inputH,nil,6,function() win:_dropdown(c,b) end)
			b.Name="Dropdown"
			feedback(win,b)
			local text=label(b,"",4,0,cw-27,inputH,ink,13)
			text.TextXAlignment=if stacked then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
			local arrow=box(b,cw-10,inputH/2,18,18,nil)
			arrow.AnchorPoint=Vector2.new(.5,.5)
			arrow.Rotation=if win.Open==c then 180 else 0
			icon(arrow,"Down",0,0,18,18,dim)
			c.Chevron=arrow
			c.Paint=function()
				local function titleOf(v) return if o.ItemMeta[v] then o.ItemMeta[v].Title else tostring(v) end
				local value=""
				if k=="MultiDropdown" then
					local names={}
					for i,v in c.Value do names[i]=titleOf(v) end
					value=table.concat(names,", ")
				elseif c.Value~=nil then value=titleOf(c.Value) end
				text.Text=if value=="" then "Select…" else value
				text.TextColor3=if value=="" then dim else ink
			end
		else
			b=box(p,cx,cy-3,36,36,nil,6,function() win:_color(c,b) end)
			b.Name="Swatch"
			local sample=box(b,4,7,28,22,c.Value,6)
			outline(sample,line)
			c.Paint=function()
				sample.BackgroundColor3=c.Value
				if o.AllowAlpha then sample.BackgroundTransparency=1-c.Alpha end
			end
		end
		c.Paint()
		c.Anchor=b
	end
	return describe(total,o.Description)
end
