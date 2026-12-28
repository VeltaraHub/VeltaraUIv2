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
	local data={Version=1,Theme=self.Theme,Accent=self.Accent:ToHex(),Gem=self.GemSize,Motion=self.ReduceMotion,
		Blur=self.Blur,Transparency=self.Transparency,Values={},Keys={},Alpha={},Empty={},Scale=self.UIScale,
		Speed=self.AnimationSpeed,Font=self.Font,Sidebar=self.SidebarWidth or 0,
		Shortcut=if self.Options.ToggleKey then self.Options.ToggleKey.Name else ""}
	if self.Options.RememberGemPosition~=false and self.GemFraction then
		data.GemPosition={self.GemFraction.X,self.GemFraction.Y}
	end
	configEntries(self,function(c,k)
		local v=c:Get()
		if c.Kind=="ColorPicker" then v=v:ToHex() elseif c.Kind=="Keybind" then v=v.Name end
		data.Values[k]=v
		if v==nil then data.Empty[k]=true end
		if c.Kind=="ColorPicker" then data.Alpha[k]=c.Alpha end
		if c.Kind=="Toggle" then data.Keys[k]=if c.Key then c.Key.Name else "" end
	end)
	return Http:JSONEncode(data)
end

local function keyOf(name)
	if type(name)~="string" then return nil end
	local ok,key=pcall(function() return Enum.KeyCode[name] end)
	return if ok and typeof(key)=="EnumItem" then key else nil
end
local function validValue(c,v)
	local k=c.Kind
	if k=="Toggle" then return type(v)=="boolean"
	elseif k=="Textbox" then return type(v)=="string" and (not c.Options.Numeric or v=="" or finiteNumber(v))
	elseif k=="Slider" then return type(v)=="number" and math.abs(v)<math.huge
	elseif k=="Dropdown" or k=="Segmented" then return table.find(c.Options.Items,v)~=nil
	elseif k=="MultiDropdown" and type(v)=="table" then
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
		if d.Font then assert(fonts[d.Font]) end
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
			local value=d.Values[k]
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
				assert(key~=(if d.Shortcut~=nil then keyOf(d.Shortcut) else self.Options.ToggleKey),"Reserved key")
			end
			table.insert(pending,{Control=c,Value=value,Key=key,Alpha=alpha})
		end)
		return d
	end)
	if not ok then return false,"Invalid or incompatible JSON" end
	self:_dismiss()
	self.Settings=false
	self.ReduceMotion=data.Motion
	if data.Scale then self:SetScale(data.Scale) end
	if data.Speed then self:SetAnimationSpeed(data.Speed) end
	if data.Font then self:SetFont(data.Font) end
	if data.Sidebar then self:SetSidebarWidth(if data.Sidebar>0 then data.Sidebar else nil) end
	if data.Shortcut~=nil then self.Options.ToggleKey=keyOf(data.Shortcut) end
	self:SetBlur(data.Blur)
	self:SetTransparency(data.Transparency)
	for _,entry in pending do
		local c=entry.Control
		local rebound=c.Key~=entry.Key
		c.Key=entry.Key
		c:Set(entry.Value,silent,entry.Alpha)
		if rebound then c:_refresh() end
	end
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
