-- Luau | Inputs.luau | Roblox client | Compact selection and editing controls
local function inputRow(win,p,c,y,w)
	local k,o=c.Kind,c.Options
	local title=o.Title or ""
	local h=math.max(win.RowHeight or 34,if Input.TouchEnabled then 44 else 34)
	local a=win.Accent
	local n=0
	local function enabled()
		return not (c.Disabled or c.Loading or c.Locked or c.Destroyed or win.Dead)
	end
	local function lineOf(text,color,size,bold,indent)
		if text==nil or text=="" then return end
		indent=indent or 0
		local t=tostring(text)
		local height=measure(t,w-indent,size)
		label(p,t,12+indent,y+n,w-indent,height,color,size,bold,false,true)
		n+=height
	end
	if k=="NumberStepper" then
		local button=if Input.TouchEnabled then 40 else 30
		local width=math.min(w,button*2+84)
		if w-width<80 or measure(title,w-width-8)>h then
			lineOf(title,ink,13)
			width=w
		else
			label(p,title,12,y,w-width-8,h,ink,13,false,false,true)
		end
		local x=12+w-width
		local top=y+n+3
		local function adjust(step)
			if enabled() then c:Set(c.Value+step*o.Step) end
		end
		local minus=chip(p,"−",x,top,button,h-6,false,a,function() adjust(-1) end)
		local plus=chip(p,"+",x+width-button,top,button,h-6,false,a,function() adjust(1) end)
		minus.Name="Decrement"
		plus.Name="Increment"
		local field=inputBox(p,"StepValue","",x+button+3,top,width-2*button-6,h-6)
		field.BackgroundTransparency=.6
		local function paint()
			local value=string.format("%.10g",c.Value)
			if not field:IsFocused() then field.Text=value..(o.Suffix or "") end
			minus.Interactable=enabled() and c.Value>o.Min
			plus.Interactable=enabled() and c.Value<o.Max
			minus.TextLabel.TextTransparency=if minus.Interactable then 0 else .6
			plus.TextLabel.TextTransparency=if plus.Interactable then 0 else .6
		end
		field.Focused:Connect(function()
			field.Text=string.format("%.10g",c.Value)
			field.CursorPosition=#field.Text+1
			field.SelectionStart=1
		end)
		field.FocusLost:Connect(function()
			if not field.Parent then return end
			if enabled() and finiteNumber(field.Text) then c:Set(tonumber(field.Text)) end
			paint()
		end)
		c.Paint=paint
		paint()
		n+=h
	elseif k=="Checkbox" then
		n=math.max(h,measure(title,w-32)+8)
		local b=box(p,12,y,w,n,nil,6,function() if enabled() then c:Toggle() end end)
		b.Name="Checkbox"
		local mark=box(b,2,(n-18)/2,18,18,bg,4)
		local border=outline(mark,dim)
		local check=box(mark,5,8,4,2,bg,1)
		local tail=box(mark,7,7,8,2,bg,1)
		check.Rotation=45
		tail.Rotation=-45
		label(b,title,30,0,w-30,n,ink,13,false,false,true)
		local function paint(t)
			move(win,mark,t,{BackgroundColor3=if c.Value then a else bg})
			move(win,border,t,{Color=if c.Value then a else dim})
			check.Visible=c.Value==true
			tail.Visible=check.Visible
		end
		paint(0)
		c.Paint=function() paint(.12) end
		feedback(win,b)
	elseif k=="RadioGroup" then
		local items=o.Items
		lineOf(title,ink,13,true)
		local radios={}
		for _,v in items do
			local meta=o.ItemMeta[v] or {}
			local text=tostring(meta.Title or v)
			local sub=meta.Description
			local th=measure(text,w-32)
			local dh=if sub and sub~="" then measure(sub,w-32,12) else 0
			local height=math.max(h,th+dh+6)
			local b=box(p,12,y+n,w,height,nil,6,function()
				if enabled() and not meta.Disabled then c:Set(v) end
			end)
			b.Name=tostring(v)
			b.Interactable=not meta.Disabled
			local outer=box(b,2,(height-16)/2,16,16,bg,8)
			local ring=outline(outer,dim)
			local dot=box(outer,4,4,8,8,a,4)
			local top=(height-th-dh)/2
			label(b,text,30,top,w-32,th,if meta.Disabled then dim else ink,13,false,false,true)
			if dh>0 then label(b,sub,30,top+th,w-32,dh,dim,12,false,false,true) end
			if not meta.Disabled then feedback(win,b) end
			table.insert(radios,{Value=v,Dot=dot,Ring=ring})
			n+=height
		end
		local function paint(t)
			if o.Items~=items then c:_refresh() return end
			for _,r in radios do
				local on=c.Value==r.Value
				move(win,r.Dot,t,{BackgroundTransparency=if on then 0 else 1})
				move(win,r.Ring,t,{Color=if on then a else dim})
			end
		end
		paint(0)
		c.Paint=function() paint(.12) end
	elseif k=="CopyButton" then
		local function copy()
			if not enabled() then return end
			local text=tostring(c.Value or o.Text or o.Value or "")
			local copied=false
			if type(setclipboard)=="function" then
				local ok,result=pcall(setclipboard,text)
				copied=ok and result~=false
			end
			if copied then
				win:Notify({Title="Copied",Message=title,Duration=1.5,Type="Success"})
			else
				local pane,width=win:_float(nil,320,132,"Copy text")
				local field=inputBox(pane,"CopyText","",12,42,width-24,36)
				field.Text=text
				label(pane,"Copy the selected text, then close.",12,82,width-24,40,dim,12,false,false,true)
				field:CaptureFocus()
				field.CursorPosition=#text+1
				field.SelectionStart=1
			end
			if o.Callback then task.spawn(safeCall,o.Callback,text,copied) end
		end
		n=math.max(h,measure(title,w-78)+8)
		label(p,title,12,y,w-78,n,ink,13,false,false,true)
		chip(p,"Copy",12+w-68,y+(n-h)/2+3,68,h-6,false,a,copy).Name="Copy"
	elseif k=="Accordion" then
		n=math.max(h,measure(title,w-28)+8)
		local b=box(p,12,y,w,n,nil,6,function() if enabled() then c:Set(not c.Value) end end)
		b.Name="Accordion"
		label(b,title,0,0,w-28,n,ink,13,true,false,true)
		icon(b,if c.Value then "Down" else "Right",w-22,0,20,n,dim)
		feedback(win,b)
		if c.Value then
			local content=o.Content or o.Items or o.Text or ""
			for _,entry in (if type(content)=="table" then content else {content}) do
				if type(entry)=="table" then
					lineOf(entry.Title,ink,13,true,8)
					lineOf(entry.Content or entry.Description,dim,12,false,8)
				else lineOf(entry,dim,13,false,8) end
			end
			n+=5
		end
	end
	if o.Description and o.Description~="" then
		lineOf(o.Description,dim,12,false,if k=="Checkbox" then 30 else 0)
		n+=5
	end
	return n
end
