local function findMatches(win,query)
	local matches={}
	query=string.lower(query)
	local function addResult(name,p,t,s,c)
		if name and name~="" and string.find(string.lower(name),query,1,true) then
			table.insert(matches,{Name=name,Page=p,Tab=t,Section=s,Control=c})
		end
	end
	for _,p in win.Children do
		addResult(p.Options.Title,p)
		for _,t in p.Children do
			addResult(t.Options.Title,p,t)
			for _,s in t.Children do
				addResult(s.Options.Title,p,t,s)
				for _,c in s.Children do
					if not c.Hidden then addResult(c.Options.Title,p,t,s,c) end
				end
			end
		end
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
function Window:OpenSearch()
	local pane,w,h=self:_float(nil,380,365,"Search everything")
	local input=inputBox(pane,"Query","Page, tab, section or control",12,40,w-24,34)
	local list=scroll(pane)
	place(list,4,81,w-8,h-90)
	local matches
	local function update()
		list:ClearAllChildren()
		matches=results(self,list,w-8,input.Text,h-90)
	end
	input:GetPropertyChangedSignal("Text"):Connect(update)
	input.FocusLost:Connect(function(enter)
		if enter and matches[1] then jump(self,matches[1]) end
	end)
	update()
	input:CaptureFocus()
end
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
