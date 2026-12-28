-- Prefer precise matches before ordered subsequences (e.g. "nftn" for Notifications).
local function searchRank(text,query)
	if query=="" then return 0 end
	text=string.lower(text)
	if text==query then return 0 end
	local start=text:find(query,1,true)
	if start then return if start==1 then 1 else 2+start/1000 end
	local pos,skips=0,0
	for i=1,#query do
		local nextPos=text:find(query:sub(i,i),pos+1,true)
		if not nextPos then return nil end
		skips+=nextPos-pos-1
		pos=nextPos
	end
	return 10+skips
end
local function findMatches(win,query)
	local matches={}
	query=string.lower(query)
	local function addResult(name,p,t,s,c)
		local rank=if name and name~="" then searchRank(name,query) else nil
		if rank then
			table.insert(matches,{Rank=rank,Order=#matches+1,Name=name,Page=p,Tab=t,Section=s,Control=c})
		end
	end
	for _,p in win.Children do
		addResult(p.Options.Title,p)
		for _,t in p.Children do
			addResult(t.Options.Title,p,t)
			for _,s in t.Children do
				if s.Hidden then continue end
				addResult(s.Options.Title,p,t,s)
				for _,c in s.Children do
					if not c.Hidden and not c.Destroyed then addResult(c.Options.Title,p,t,s,c) end
				end
			end
		end
	end
	if query~="" then
		table.sort(matches,function(a,b)
			return if a.Rank==b.Rank then a.Order<b.Order else a.Rank<b.Rank
		end)
	end
	return matches
end
local function jump(win,match)
	win:_dismiss()
	if match.Section then match.Section.Collapsed=false end
	win.FocusResult=match
	if match.Tab then match.Tab:Select() else match.Page:Select() end
end
local function results(win,parent,width,query,view)
	local y=2
	local matches=findMatches(win,query)
	for _,match in matches do
		local b=box(parent,6,y,width-16,49,nil,6,function() jump(win,match) end)
		b.Name=match.Page.Options.Title
		feedback(win,b)
		label(b,match.Name,8,2,width-32,23,ink,12,true)
		local hint=match.Page.Options.Title
		if match.Tab then hint..=" / "..match.Tab.Options.Title end
		if match.Control then hint..=" / "..match.Section.Options.Title end
		label(b,hint,8,24,width-32,19,win.Accent,11)
		y+=50
	end
	if #matches==0 then label(parent,"No matches",8,4,width-20,30,dim,12) end
	resizeCanvas(parent,width,y,view,0)
	return matches
end
local function commandAction(c)
	if not c or c.Locked or c.Loading or c.Disabled then return "Open" end
	local kind=c.Kind
	if kind=="Button" then return "Run" end
	if kind=="Toggle" or kind=="Checkbox" then return if c.Value then "Turn off" else "Turn on" end
	if kind=="Dropdown" or kind=="MultiDropdown" or kind=="Segmented" or kind=="RadioGroup" then return "Choose" end
	if kind=="ColorPicker" or kind=="Slider" or kind=="RangeSlider" or kind=="NumberStepper" or kind=="Textbox" then return "Edit" end
	if kind=="Keybind" then return "Bind" end
	return "Open"
end
local function editCommand(win,c)
	if c.Kind=="ColorPicker" then win:_color(c,nil) return end
	if c.Kind=="Keybind" then win:CaptureKey(c) return end
	if commandAction(c)=="Choose" then win:_dropdown(c,nil) return end
	local pane,w=win:_float(nil,324,153,c.Options.Title)
	win.Open=c
	local range=c.Kind=="RangeSlider"
	local width=if range then (w-32)/2 else w-24
	local fields={}
	for i=1,if range then 2 else 1 do
		local field=inputBox(pane,"Value"..i,if range then (if i==1 then "From" else "To") else "Value",12+(i-1)*(width+8),41,width,36)
		field.Text=tostring(if range then c.Value[i] else c.Value)
		fields[i]=field
	end
	local hint=label(pane,if c.Options.Min then tostring(c.Options.Min).." – "..tostring(c.Options.Max) else "",12,79,w-24,22,dim,12)
	local function apply()
		if win.Open~=c or commandAction(c)~="Edit" then return end
		for _,field in fields do
			if (c.Kind~="Textbox" or c.Options.Numeric) and not finiteNumber(field.Text) then
				hint.Text="Enter a valid number"
				return
			end
		end
		local value=if range then {tonumber(fields[1].Text),tonumber(fields[2].Text)} else fields[1].Text
		win:_dismiss()
		c:Set(value)
	end
	fields[#fields].FocusLost:Connect(function(enter) if enter then apply() end end)
	chip(pane,"Apply",12,105,w-24,36,true,win.Accent,apply)
	fields[1]:CaptureFocus()
end

function Window:OpenSearch()
	local pane,w,h=self:_float(nil,438,398,"Command palette")
	local input=inputBox(pane,"Query","Find a page or run a command",12,40,w-24,36)
	self.PaletteInput=input
	self.RecentQueries=self.RecentQueries or {}
	local history=self.RecentQueries
	local list=scroll(pane)
	list.Name="Results"
	local view=h-111
	place(list,5,82,w-10,view)
	label(pane,if Input.TouchEnabled then "Tap a result to act, or › to open" else "↑ ↓   Select      Enter   Run      Esc   Close",14,h-27,w-28,22,dim,11)
	local matches,selected,rows={},1,{}
	local stride=49
	local function run(index,navigate)
		local m=matches[index]
		if not m or self.PaletteInput~=input then return end
		if m.Recent then
			input.Text=m.Recent
			input:CaptureFocus()
			input.CursorPosition=#input.Text+1
			return
		end
		local c=m.Control
		if c and (c.Destroyed or c.Hidden or c.Parent.Hidden) then return end
		local q=input.Text:match("^%s*(.-)%s*$")
		if q~="" and #q<=96 then
			local i=table.find(history,q)
			if i then table.remove(history,i) end
			table.insert(history,1,q)
			if #history>4 then table.remove(history) end
		end
		local action=commandAction(c)
		if navigate or action=="Open" then jump(self,m) return end
		self:_dismiss()
		if action=="Run" then c:Fire()
		elseif action=="Turn on" or action=="Turn off" then c:Toggle()
		else editCommand(self,c) end
	end
	local function render()
		if self.PaletteInput~=input then return end
		local first=math.max(1,math.floor(list.CanvasPosition.Y/stride))
		local last=math.min(#matches,first+math.ceil(view/stride)+2)
		for i,b in rows do
			if i<first or i>last then b:Destroy() rows[i]=nil end
		end
		for i=first,last do
			if not rows[i] then
				local m=matches[i]
				local r=box(list,3,(i-1)*stride,w-21,stride-2,panel,6)
				r.Name=if m.Recent then "Recent" else m.Page.Options.Title
				local action=if m.Recent then "Search" else commandAction(m.Control)
				local separate=not m.Recent and action~="Open"
				local width=w-21-(if separate then 42 else 0)
				local b=box(r,0,0,width,stride-2,nil,6,function() run(i,false) end)
				b.Name="Action"
				local hint="Recent search"
				if not m.Recent then
					hint=m.Page.Options.Title
					if m.Tab then hint..=" / "..m.Tab.Options.Title end
					if m.Control then hint..=" / "..m.Section.Options.Title end
				end
				label(b,m.Name,10,2,width-82,22,ink,13,true)
				label(b,hint,10,23,width-82,20,dim,11)
				label(b,action,width-71,0,70,stride-2,self.Accent,12,true,true)
				feedback(self,b)
				if separate then
					local go=box(r,width,0,42,stride-2,nil,6,function() run(i,true) end)
					go.Name="GoTo"
					icon(go,"Right",8,9,26,28,dim)
					feedback(self,go)
				end
				rows[i]=r
			end
			rows[i].BackgroundColor3=if selected==i then panel:Lerp(self.Accent,.15) else panel
		end
	end
	local function update()
		if self.PaletteInput~=input then return end
		local query=input.Text:match("^%s*(.-)%s*$")
		matches=findMatches(self,query)
		if query=="" then
			for i,q in history do table.insert(matches,i,{Recent=q,Name=q}) end
		end
		selected=1
		list:ClearAllChildren()
		rows={}
		if #matches==0 then label(list,"No matches",8,4,w-32,36,dim,13,false,true) end
		resizeCanvas(list,w-10,#matches*stride,view,0)
		render()
	end
	self.PaletteKey=function(key)
		if self.PaletteInput~=input or #matches==0 then return end
		if key==Enum.KeyCode.Return or key==Enum.KeyCode.KeypadEnter then run(selected,false) return end
		if key~=Enum.KeyCode.Up and key~=Enum.KeyCode.Down then return end
		selected=(selected-1+(if key==Enum.KeyCode.Up then -1 else 1))%#matches+1
		local target=(selected-1)*stride
		list.CanvasPosition=Vector2.new(0,math.clamp(list.CanvasPosition.Y,math.max(0,target+stride-view),target))
		render()
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(render)
	input:GetPropertyChangedSignal("Text"):Connect(update)
	input.FocusLost:Connect(function(enter)
		if enter then task.defer(function() if self.PaletteInput==input and not input:IsFocused() then run(selected,false) end end) end
	end)
	update()
	input:CaptureFocus()
end
Window.OpenPalette=Window.OpenSearch
local function focusMatch(win,match)
	local obj=if match.Control then match.Control.Slot elseif match.Section then match.Section.Card else nil
	if not obj or not obj.Parent then return end
	local offset=match.Section.Card.Position.Y.Offset
	if match.Control then offset+=obj.Position.Y.Offset end
	win.Scroll.CanvasPosition=Vector2.new(0,math.clamp(offset-10,0,math.max(0,win.Scroll.CanvasSize.Y.Offset-win.Scroll.Size.Y.Offset)))
	local glow=box(obj,1,0,3,obj.Size.Y.Offset,win.Accent,2)
	glow.ZIndex=4
	task.delay(1.4,function()
		if glow.Parent then move(win,glow,.25,{BackgroundTransparency=1},0,function() glow:Destroy() end) end
	end)
end
