local function controls(win,callback)
	for _,page in win.Children do
		for _,tab in page.Children do
			for _,section in tab.Children do
				for _,c in section.Children do callback(c,section,tab,page) end
			end
		end
	end
end
local function configEntries(win,callback)
	local counts={}
	controls(win,function(c,s,t,p)
		if (c.Value==nil and not (c.Kind=="Dropdown" and c.Options.AllowNull)) or c.Options.Save==false or (c.Kind=="Textbox" and c.Options.Save~=true) then return end
		local key=tostring(c.Options.Flag or table.concat({p.Options.Title,t.Options.Title,s.Options.Title,c.Kind,c.ConfigTitle or c.Options.Title or ""},"/"))
		counts[key]=(counts[key] or 0)+1
		callback(c,if counts[key]==1 then key else key.."#"..counts[key])
	end)
end
function Window:ExportConfig()
	local data={Version=1,SidebarGroups=self.SidebarGroups,Theme=self.Theme,Accent=self.Accent:ToHex(),Gem=self.GemSize,Motion=self.ReduceMotion,
		Blur=self.Blur,Transparency=self.Transparency,Values={},Keys={},Alpha={},Empty={},Scale=self.UIScale,
		Speed=self.AnimationSpeed,Font=self.Font,Sidebar=self.SidebarWidth or 0,
		MinimizeMode=self.MinimizeMode,SliderStyle=self.SliderStyle,Density=self.Density,CornerStyle=self.CornerStyle,
		WidgetScale=self.Options.WidgetScale,WidgetTransparency=self.Options.WidgetTransparency,WidgetAutoHide=self.Options.WidgetAutoHide,
		GemSnap=self.Options.GemSnap,Modifiers={},WindowModifiers=self.Modifiers or "",
		Shortcut=if self.Options.ToggleKey then self.Options.ToggleKey.Name else ""}
	if self.Options.RememberGemPosition~=false and self.GemFraction then
		data.GemPosition={self.GemFraction.X,self.GemFraction.Y}
	end
	configEntries(self,function(c,k)
		local v=c:Get()
		if c.Kind=="ColorPicker" then v=v:ToHex() elseif c.Kind=="Keybind" then v=v.Name end
		data.Values[k]=v
		if c.Modifiers and c.Modifiers~="" then data.Modifiers[k]=c.Modifiers end
		if v==nil then data.Empty[k]=true end
		if c.Kind=="ColorPicker" then data.Alpha[k]=c.Alpha end
		if c.Kind=="Toggle" then data.Keys[k]=if c.Key then c.Key.Name else "" end
	end)
	return Http:JSONEncode(data)
end

local function keyOf(name)
	local key=Veltara.ParseBinding(name)
	return key
end
local function validValue(c,v)
	local k=c.Kind
	if k=="Toggle" or k=="Checkbox" then return type(v)=="boolean"
	elseif k=="Textbox" then return type(v)=="string" and (not c.Options.Numeric or v=="" or finiteNumber(v))
	elseif k=="RangeSlider" then return type(v)=="table" and #v==2 and type(v[1])=="number" and type(v[2])=="number" and finiteNumber(v[1]) and finiteNumber(v[2])
	elseif k=="Slider" or k=="NumberStepper" then return type(v)=="number" and math.abs(v)<math.huge
	elseif k=="Dropdown" or k=="Segmented" or k=="RadioGroup" then return table.find(c.Options.Items,v)~=nil
	elseif k=="MultiDropdown" and type(v)=="table" then
		if c.Options.MaxSelection and #v>c.Options.MaxSelection then return false end
		local seen={}
		for i,x in v do
			if type(i)~="number" or i>#v or not table.find(c.Options.Items,x) or seen[x] then return false end
			seen[x]=true
		end
		return true
	end
	return false
end
function Window:ImportConfig(json,silent)
	local pending={}
	local ok,data=pcall(function()
		assert(type(json)=="string" and #json<=100000,"JSON too large")
		local d=Http:JSONDecode(json)
		assert(d.Version==1 and type(d.Values)=="table" and type(d.Keys)=="table" and themes[d.Theme]
			and parseHex(d.Accent) and sizes[d.Gem] and type(d.Motion)=="boolean" and type(d.Blur)=="boolean"
			and type(d.Transparency)=="number" and d.Transparency>=0 and d.Transparency<=.45,"Invalid preset")
		if d.SidebarGroups~=nil then
			assert(type(d.SidebarGroups)=="table")
			for name,state in d.SidebarGroups do
				assert(type(name)=="string" and type(state)=="boolean")
			end
		end
		if d.Font then assert(fonts[d.Font]) end
		for field,list in {Density={"Compact","Comfortable","Spacious"},CornerStyle={"Sharp","Soft","Rounded"},
			MinimizeMode={"Gem","Bar","Widget","Logo"},SliderStyle={"Classic","Fill","Center","Minimal","Ticks"}} do
			if d[field]~=nil then assert(table.find(list,d[field])) end
		end
		for _,k in {"WidgetScale","WidgetTransparency"} do if d[k]~=nil then assert(type(d[k])=="number" and finiteNumber(d[k])) end end
		for _,k in {"WidgetAutoHide","GemSnap"} do if d[k]~=nil then assert(type(d[k])=="boolean") end end
		local function validMods(v)
			if v==nil or v=="" then return "" end
			local _,mods,err=Veltara.ParseBinding("A",v)
			assert(not err and mods==v)
			return mods
		end
		d.WindowModifiers=validMods(d.WindowModifiers)
		if d.GemPosition~=nil then
			assert(type(d.GemPosition)=="table")
			for i=1,2 do
				local value=d.GemPosition[i]
				assert(type(value)=="number" and value>=0 and value<=1,"Invalid Gem position")
			end
		end
		for _,field in {"Scale","Speed","Sidebar"} do
			local v=d[field]
			assert(v==nil or (type(v)=="number" and math.abs(v)<math.huge))
		end
		if d.Shortcut~=nil and d.Shortcut~="" then assert(keyOf(d.Shortcut)) end
		configEntries(self,function(c,k)
			if d.Values[k]==nil and not (d.Empty and d.Empty[k]) then
				for _,previous in c.Options.PreviousFlags or {} do
					if d.Values[previous]~=nil or d.Empty and d.Empty[previous] then k=previous break end
				end
			end
			local value=d.Values[k]
			local mods=validMods(d.Modifiers and d.Modifiers[k])
			if value~=nil and (c.Kind=="Dropdown" or c.Kind=="Segmented" or c.Kind=="RadioGroup") and not table.find(c.Options.Items,value) then
				if self.Restoring then return end
			elseif self.Restoring and c.Kind=="MultiDropdown" and type(value)=="table" then
				local kept={}
				for _,v in value do
					if table.find(c.Options.Items,v) and #kept<(c.Options.MaxSelection or math.huge) then table.insert(kept,v) end
				end
				value=kept
			end
			local alpha=d.Alpha and d.Alpha[k]
			if alpha~=nil then assert(type(alpha)=="number" and alpha>=0 and alpha<=1) end
			if value==nil then
				if d.Empty and d.Empty[k] and c.Kind=="Dropdown" and c.Options.AllowNull then table.insert(pending,{Control=c}) end
				return
			end
			if c.Kind=="ColorPicker" then value=assert(parseHex(value),"Invalid color")
			elseif c.Kind=="Keybind" then value=assert(keyOf(value),"Invalid key")
			else assert(validValue(c,value),"Invalid value for "..k) end
			local key=nil
			if c.Kind=="Toggle" and c.Options.Keybind~=false and d.Keys[k]~=nil and d.Keys[k]~="" then
				key=assert(keyOf(d.Keys[k]),"Invalid binding")
				assert(mods~=d.WindowModifiers or key~=(if d.Shortcut~=nil then keyOf(d.Shortcut) else self.Options.ToggleKey),"Reserved key")
			end
			table.insert(pending,{Control=c,Value=value,Key=key,Alpha=alpha,Mods=mods})
		end)
		return d
	end)
	if not ok then return false,"Invalid or incompatible JSON" end
	self:_dismiss()
	self.Settings=false
	self.Applying=true
	self.ReduceMotion=data.Motion
	self.SidebarGroups=data.SidebarGroups or {}
	if self.LayoutGroups then self.LayoutGroups(true) end
	if data.Density then self:SetDensity(data.Density) end
	if data.CornerStyle then self:SetCornerStyle(data.CornerStyle) end
	if data.MinimizeMode then self.MinimizeMode=data.MinimizeMode end
	if data.SliderStyle then self.SliderStyle=data.SliderStyle end
	for _,k in {"WidgetScale","WidgetTransparency","WidgetAutoHide","GemSnap"} do if data[k]~=nil then self.Options[k]=data[k] end end
	if data.Shortcut~=nil then self.Modifiers=data.WindowModifiers end
	if data.Scale then self:SetScale(data.Scale) end
	if data.Speed then self:SetAnimationSpeed(data.Speed) end
	if data.Font then self:SetFont(data.Font) end
	if data.Sidebar then self:SetSidebarWidth(if data.Sidebar>0 then data.Sidebar else nil) end
	if data.Shortcut~=nil then self.Options.ToggleKey=keyOf(data.Shortcut) end
	self:SetBlur(data.Blur)
	self:SetTransparency(data.Transparency)
	for _,entry in pending do
		local c=entry.Control
		local rebound=c.Key~=entry.Key or c.Modifiers~=entry.Mods
		c.Modifiers=entry.Mods or ""
		c.Key=entry.Key
		c:Set(entry.Value,silent,entry.Alpha,entry.Mods)
		if rebound then c:_refresh() end
	end
	self.Applying=false
	self.Theme=data.Theme
	self.Accent=parseHex(data.Accent)
	self.GemSize=data.Gem
	if self.Options.RememberGemPosition~=false and data.GemPosition then
		self.GemFraction=Vector2.new(data.GemPosition[1],data.GemPosition[2])
	end
	self:_changed()
	self:_queue()
	return true
end
