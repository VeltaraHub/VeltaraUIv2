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
			local key=chip(p,if win.Binding==c then "…" elseif c.Key then c.Key.Name else "Bind",cx,cy+2,53,26,win.Binding==c,a,function()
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
	elseif k=="Slider" then
		local out=make("TextBox",p,{Name="SliderValue",Text="",ClearTextOnFocus=false,BackgroundTransparency=1,
			TextColor3=ink,Font=Enum.Font.GothamMedium,TextSize=13,ClipsDescendants=true,
			TextXAlignment=Enum.TextXAlignment.Right})
		place(out,cx,cy,cw,inputH)
		make("UICorner",out,{CornerRadius=UDim.new(0,5)})
		focusRing(win,out,out)
		local function display(v)
			if not out:IsFocused() then out.Text=string.format("%.7g",v)..(o.Suffix or "") end
		end
		out.Focused:Connect(function()
			out.TextXAlignment=Enum.TextXAlignment.Center
			out.Text=string.format("%.10g",c.Value)
			out.CursorPosition=#out.Text+1
			out.SelectionStart=1
		end)
		out.FocusLost:Connect(function()
			if not out.Parent then return end
			out.TextXAlignment=Enum.TextXAlignment.Right
			if finiteNumber(out.Text) then c:Set(tonumber(out.Text)) end
			display(c.Value)
		end)
		local hitH=if Input.TouchEnabled then 40 else 26
		local hit=box(p,x,y+hh-3,w,hitH,nil,nil,function() end)
		local rail=box(hit,7,hitH/2-2,w-14,4,line,2)
		local fill=box(rail,0,0,0,4,a,2)
		local knob=box(fill,0,0,14,14,a,10)
		knob.AnchorPoint=Vector2.new(.5,.5)
		knob.Position=UDim2.fromScale(1,.5)
		local dot=box(knob,0,0,4,4,bg,2)
		dot.AnchorPoint=Vector2.new(.5,.5)
		dot.Position=UDim2.fromScale(.5,.5)
		local over,held=false,false
		local function resize()
			local size=if held then 20 elseif over then 17 else 14
			move(win,knob,if held then .08 else .14,{Size=px(size,size)})
		end
		hit.MouseEnter:Connect(function() if Input.MouseEnabled and not held then over=true resize() end end)
		hit.MouseLeave:Connect(function() over=false resize() end)
		local first=true
		local span=o.Max-o.Min
		local animating=false
		-- Let the fill be the single clock for both the thumb and its numeric readout.
		fill:GetPropertyChangedSignal("Size"):Connect(function()
			if not animating or not out.Parent then return end
			local v=o.Min+math.round(fill.Size.X.Scale*span/o.Step)*o.Step
			display(math.clamp(v,o.Min,o.Max))
		end)
		c.Paint=function()
			local f=math.clamp((c.Value-o.Min)/span,0,1)
			animating=not (first or held or win.ReduceMotion)
			first=false
			if not animating then display(c.Value) end
			move(win,fill,if animating then .15 else 0,{Size=UDim2.new(f,0,0,4)},0,function()
				animating=false
				if out.Parent then display(c.Value) end
			end)
		end
		c.Paint()
		local function slide(pos)
			local f=math.clamp((pos.X-rail.AbsolutePosition.X)/math.max(1,rail.AbsoluteSize.X),0,1)
			c:Set(o.Min+span*f)
		end
		hit.InputBegan:Connect(function(i)
			if pointer(i) then
				held=true
				if i.UserInputType==Enum.UserInputType.Touch then over=false end
				resize()
				slide(i.Position)
				if animating then c.Paint() end
			end
		end)
		win:_drag(hit,slide,function()
			held=false
			if knob.Parent then resize() end
		end)
		total+=hitH-3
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
		chip(p,if win.Binding==c then "Press key" else c.Value.Name,cx,cy,cw,inputH,win.Binding==c,a,function()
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
				local value=if k=="MultiDropdown" then table.concat(c.Value,", ") elseif c.Value==nil then "" else tostring(c.Value)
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
