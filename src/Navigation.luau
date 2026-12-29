local function scroll(p)
	return make("ScrollingFrame",p,{Name="Viewport",BackgroundTransparency=1,BorderSizePixel=0,
		ScrollBarThickness=3,ScrollBarImageColor3=rgb(109,117,141),ScrollingDirection=Enum.ScrollingDirection.Y,
		CanvasSize=px(0,0),ClipsDescendants=true,ElasticBehavior=Enum.ElasticBehavior.Never})
end
local function resizeCanvas(o,w,h,viewH,old)
	o.CanvasSize=px(0,h)
	o.CanvasPosition=Vector2.new(0,math.clamp(old,0,math.max(0,h-viewH)))
end

-- Pure geometry also runs in the offline test harness.
function Veltara.Layout(width,height,custom,collapsed,sidebarWidth,columns)
	local w=math.max(1,math.min(if custom then custom.X else 860,math.floor(width)-16))
	local h=math.max(1,math.min(if custom then custom.Y else 620,math.floor(height)-16))
	local narrow=w<600
	local side=if narrow then 0 elseif collapsed then 56 else math.min(w-360,sidebarWidth or math.clamp(math.floor(w*.2375),128,204))
	local pad=if narrow then 10 else 16
	local body=w-side-2*pad
	local cols=if columns~=1 and body>=452 then 2 else 1
	local header=if h<390 then 44 else 54
	local top=header+(if narrow then 44 else 0)+(if h<390 then 46 else 54)
	return {W=w,H=h,Side=side,Pad=pad,Body=body,Cols=cols,Header=header,Top=top,
		View=math.max(1,h-top-8),Column=math.floor((body-6-12*(cols-1))/cols)}
end
local function named(o)
	if type(o)=="string" then return {Title=o} end
	o=table.clone(o or {})
	o.Title=o.Title or o.Name or ""
	return o
end
local function add(owner,list,proto,opt)
	local t=setmetatable({Options=opt,Window=owner.Window,Children={},Parent=owner},proto)
	table.insert(list,t)
	owner.Window.Revision=(owner.Window.Revision or 0)+1
	owner.Window:_queue()
	return t
end
function Window:IsGroupCollapsed(name)
	return self.SidebarGroups[name]==true
end
function Window:SetGroupCollapsed(name,collapsed)
	assert(type(name)=="string" and type(collapsed)=="boolean","Expected group name and collapsed state")
	if self:IsGroupCollapsed(name)==collapsed then return end
	self.SidebarGroups[name]=collapsed or nil
	if self.LayoutGroups then self.LayoutGroups(false) end
	self:_changed()
end
function Window:CreatePage(o)
	local t=add(self,self.Children,Page,named(o))
	self.Page=self.Page or t
	return t
end
function Page:CreateTab(o)
	local t=add(self,self.Children,Tab,named(o))
	self.Tab=self.Tab or t
	return t
end
function Page:Select()
	local group=self.Options.Group
	if group and self.Window.Page~=self and self.Window:IsGroupCollapsed(group) then
		self.Window:SetGroupCollapsed(group,false)
	end
	self.Window.Page=self
	self.Window:_navigate()
end
function Tab:Select()
	self.Parent.Tab=self
	self.Parent:Select()
end
function Tab:CreateSection(o)
	local section=add(self,self.Children,Section,named(o))
	section.Collapsed=section.Options.Collapsed==true
	section.Hidden=section.Options.Visible==false
	return section
end
function Section:SetCollapsed(v)
	self.Collapsed=v
	if self.Window.Reflow and self.Parent==self.Window.Displayed then
		self.Window.Reflow()
	else
		self.Window:_queue()
	end
end
