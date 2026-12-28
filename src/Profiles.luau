local function storage(win)
	local opt=win.Options
	local id=tostring(opt.ConfigId or opt.Title or "VeltaraUI")
	if opt.ConfigStorage then return opt.ConfigStorage,id end
	local remote=game:GetService("ReplicatedStorage"):FindFirstChild("VeltaraPreferences")
	if remote and remote:IsA("RemoteFunction") then
		return {
			Name="DataStore",
			ReadBackup=function(key)
				local ok,value=remote:InvokeServer(key,nil,true)
				assert(ok)
				return value
			end,
			Read=function(key)
				local ok,value=remote:InvokeServer(key)
				assert(ok,value or "Load failed")
				return value
			end,
			Write=function(key,json)
				local ok,msg=remote:InvokeServer(key,json)
				assert(ok,msg or "Save failed")
			end,
		},id
	end
	if type(isfile)=="function" and type(readfile)=="function" and type(writefile)=="function" then
		local slug=id:gsub("[^%w%-]",function(c) return string.format("_%02X",string.byte(c)) end)
		local universe=if game.GameId~=0 then game.GameId else game.PlaceId
		local path="Veltara_"..universe.."_"..Players.LocalPlayer.UserId.."_"..slug..".json"
		return {
			Name="Local file",
			ReadBackup=function(key) if isfile(key..".bak") then return readfile(key..".bak") end end,
			SaveBackup=function(key,json)
				writefile(key..".bak",json)
				assert(readfile(key..".bak")==json,"Backup verification failed")
			end,
			Read=function(key) if isfile(key) then return readfile(key) end end,
			Write=function(key,json)
				writefile(key,json)
				assert(readfile(key)==json,"File verification failed")
			end,
		},path
	end
end

function Window:GetConfigStatus()
	return self.ConfigStatus or "Session",self.ConfigError
end
function Window:_status(state,reason)
	self.ConfigStatus=state
	self.ConfigError=reason
	if self.StorageLabel and self.StorageLabel.Parent then self.StorageLabel.Text=state end
	if reason then warn("[VeltaraUI] "..reason) end
end
-- Keep the v2.4 active snapshot at the top level. Named presets are immutable
-- snapshots and only change on explicit Save, never while dragging controls.
local function profileName(n)
	return type(n)=="string" and #n<=40 and n:match("%S") and not n:find("%c")
end
local function emptyLibrary()
	return {Profiles={},Backups={}}
end
local function checkLibrary(lib)
	for _,set in {lib.Profiles,lib.Backups} do
		assert(type(set)=="table")
		local count=0
		for name,snapshot in set do
			count+=1
			assert(count<=20 and profileName(name) and type(snapshot)=="string" and #snapshot<=100000)
			local data=Http:JSONDecode(snapshot)
			assert(data.Version==1 and type(data.Values)=="table" and type(data.Keys)=="table")
		end
	end
	assert(lib.AutoLoad==nil or lib.Profiles[lib.AutoLoad])
	assert(#Http:JSONEncode(lib)<=400000)
	return lib
end
local function sessionFile(win)
	local parent=win.Gui.Parent
	local folder=parent:FindFirstChild("VeltaraProfiles") or make("Folder",parent,{Name="VeltaraProfiles"})
	local id=tostring(win.Options.ConfigId or win.Options.Title or "VeltaraUI")
	local key=id..".profiles"
	local file=folder:FindFirstChild(key)
	if not file then
		file=make("StringValue",folder,{Name=key})
		local legacy=folder:FindFirstChild(id)
		if legacy and legacy:IsA("Folder") then
			local lib=emptyLibrary()
			for _,item in legacy:GetChildren() do
				if item:IsA("StringValue") then lib.Profiles[item.Name]=item.Value end
			end
			if pcall(checkLibrary,lib) then file.Value=Http:JSONEncode(lib) end
		end
	end
	return file
end
local function library(win)
	if not win.Library then
		win.Library=emptyLibrary()
		if not win.Store then
			local raw=sessionFile(win).Value
			if raw~="" then
				local ok,data=pcall(function() return checkLibrary(Http:JSONDecode(raw)) end)
				if ok then win.Library=data end
			end
		end
	end
	return win.Library
end
local function unpackState(win,json,silent)
	assert(type(json)=="string" and #json<=500000)
	local data=Http:JSONDecode(json)
	local lib=if data.Library~=nil then checkLibrary(data.Library) else emptyLibrary()
	data.Library=nil
	local current=Http:JSONEncode(data)
	assert(win:ImportConfig(lib.Profiles[lib.AutoLoad] or current,silent))
	win.Library=lib
	win.LastProfile=lib.AutoLoad
end
local function packState(win)
	local current=win:ExportConfig()
	assert(#current<=100000)
	if not win.Library then return current end
	local data=Http:JSONDecode(current)
	data.Library=win.Library
	local json=Http:JSONEncode(data)
	assert(#json<=500000)
	return json
end

function Window:FlushConfig()
	if not self.Store or self.Restoring or self.Saving then return false end
	if not self.Dirty then return true end
	self.Saving=true
	self.Dirty=false
	local ok=pcall(function()
		local json=packState(self)
		if self.Store.SaveBackup and self.LastValid and json~=self.LastValid then self.Store.SaveBackup(self.StoreKey,self.LastValid) end
		assert(self.Store.Write(self.StoreKey,json)~=false)
		self.LastValid=json
	end)
	self.Saving=false
	if not ok then
		self.Dirty=true
		self:_status("Save failed","Could not save preferences")
		return false
	end
	if self.Dirty and not self.SaveQueued then self:_changed() end
	self:_status(self.Store.Name or "Saved")
	return true
end
function Window:_changed()
	if not self.Store or self.Restoring or self.Dead then return end
	self.Dirty=true
	if self.SaveQueued then return end
	self.SaveQueued=true
	local waitTime=math.max(0,(self.NextSave or 0)-os.clock())
	task.delay(waitTime,function()
		self.SaveQueued=false
		self.NextSave=os.clock()+.3
		if not self.Dead then self:FlushConfig() end
	end)
end
function Window:_startConfig()
	if self.Options.AutoSave==false then self:_status("Off") return end
	local store,key=storage(self)
	if not store then return end
	self.Restoring=true
	self.StoreKey=key
	task.delay(10,function()
		if self.Restoring and not self.Dead then
			self.Restoring=false
			self:_status("Load timeout","Preferences unavailable. Autosave paused.")
			self:_queue()
		end
	end)
	local ok,json=pcall(store.Read,key)
	if self.Dead or not self.Restoring then return end
	if ok and json~=nil then
		ok=pcall(unpackState,self,json,self.Options.SilentLoad==true)
		if ok then self.LastValid=json end
	end
	self.Restoring=false
	self:_queue()
	if not ok then
		self.FailedStore=store
		self:_status("Load failed","Preferences unreadable. Autosave paused to protect the saved copy.")
		return
	end
	self.Store,self.StoreKey=store,key
	self:_status(store.Name or "Ready")
end

local function editLibrary(win,mutation)
	if win.Restoring or win.Saving or win.EditingProfiles then return false,"Storage busy. Retry shortly." end
	if win.FailedStore then return false,"Recover the saved copy first" end
	local prev=library(win)
	local nextLib={Profiles=table.clone(prev.Profiles),Backups=table.clone(prev.Backups),AutoLoad=prev.AutoLoad}
	local err=mutation(nextLib)
	if err then return false,err end
	if not pcall(checkLibrary,nextLib) then return false,"Limit: 20 presets, 400 KB combined" end
	win.EditingProfiles=true
	win.Library=nextLib
	local ok
	if win.Store then
		win.Dirty=true
		ok=win:FlushConfig()
	else
		ok=pcall(function() sessionFile(win).Value=Http:JSONEncode(nextLib) end)
	end
	win.EditingProfiles=false
	if not ok then win.Library=prev return false,"Storage write failed" end
	return true
end
function Window:SaveConfig(name)
	if not profileName(name) then return false,"Use 1–40 bytes for the preset name" end
	local ok,json=pcall(self.ExportConfig,self)
	if not ok or #json>100000 then return false,"Cannot encode preset or exceeds 100 KB" end
	return editLibrary(self,function(lib)
		if lib.Profiles[name] and json~=lib.Profiles[name] then lib.Backups[name]=lib.Profiles[name] end
		lib.Profiles[name]=json
	end)
end
function Window:LoadConfig(name,silent)
	local json=library(self).Profiles[name]
	if not json then return false,"Preset not found" end
	return self:ImportConfig(json,silent)
end
function Window:DeleteConfig(name)
	return editLibrary(self,function(lib)
		if not lib.Profiles[name] then return "Preset not found" end
		lib.Profiles[name],lib.Backups[name]=nil,nil
		if lib.AutoLoad==name then lib.AutoLoad=nil end
	end)
end
function Window:ListConfigs()
	local names={}
	for name in library(self).Profiles do table.insert(names,name) end
	table.sort(names)
	return names
end
local function transfer(win,name,target,remove)
	if not profileName(target) then return false,"Use a valid new name" end
	return editLibrary(win,function(lib)
		if not lib.Profiles[name] then return "Preset not found" end
		if lib.Profiles[target] then return "Name already exists" end
		lib.Profiles[target]=lib.Profiles[name]
		if remove then
			lib.Backups[target],lib.Backups[name]=lib.Backups[name],nil
			lib.Profiles[name]=nil
			if lib.AutoLoad==name then lib.AutoLoad=target end
		end
	end)
end
function Window:RenameConfig(name,target) return transfer(self,name,target,true) end
function Window:DuplicateConfig(name,target) return transfer(self,name,target,false) end
function Window:SetAutoLoad(name)
	return editLibrary(self,function(lib)
		if name~=nil and not lib.Profiles[name] then return "Preset not found" end
		lib.AutoLoad=name
	end)
end
function Window:GetAutoLoad() return library(self).AutoLoad end
function Window:BackupConfig(name)
	return editLibrary(self,function(lib)
		if not lib.Profiles[name] then return "Preset not found" end
		lib.Backups[name]=lib.Profiles[name]
	end)
end
function Window:RestoreBackup(name,silent)
	local json=library(self).Backups[name]
	if not json then return false,"No backup for this preset" end
	local ok,msg=self:ImportConfig(json,silent)
	if not ok then return false,msg end
	return editLibrary(self,function(lib)
		lib.Profiles[name],lib.Backups[name]=json,lib.Profiles[name]
	end)
end
function Window:RecoverConfig(silent)
	local store,key=self.FailedStore or self.Store,self.StoreKey
	if not store or not store.ReadBackup or self.Restoring or self.Saving then return false,"No backup available" end
	self.Restoring=true
	local ok,json=pcall(store.ReadBackup,key)
	if ok and json then ok=pcall(unpackState,self,json,silent) else ok=false end
	self.Restoring=false
	self:_queue()
	if not ok then return false,"No readable backup" end
	self.Store,self.FailedStore=store,nil
	self.LastValid=nil
	self.Dirty=true
	return self:FlushConfig()
end
function Window:OpenConfigs()
	local pane,w,h=self:_float(nil,366,480,"Configs")
	self.StorageLabel=label(pane,self:GetConfigStatus(),w-168,1,122,37,self.Accent,12,true,true)
	local s=scroll(pane)
	place(s,0,40,w,h-46)
	local width=w-28
	local name=inputBox(s,"Name","Preset name",12,3,width,32)
	name.Text=self.LastProfile or "Default"
	local status=label(s,if self.Store then "Autoload: "..(self:GetAutoLoad() or "Last state") else "Session only",12,41,width,34,dim,12,false,false,true)
	local json=inputBox(s,"JSON","Paste JSON here",12,329,width,44)
	local function report(ok,msg)
		status.TextColor3=if ok then self.Accent else rgb(255,130,148)
		status.Text=msg
	end
	local function showProfiles()
		local old=s:FindFirstChild("Profiles")
		if old then old:Destroy() end
		local entries=self:ListConfigs()
		local list=box(s,12,426,width,#entries*35,nil)
		list.Name="Profiles"
		for i,n in entries do
			chip(list,if self:GetAutoLoad()==n then "★  "..n else n,0,(i-1)*35,width,31,n==name.Text,self.Accent,function()
				name.Text=n
				self.LastProfile=n
				showProfiles()
			end)
		end
		s.CanvasSize=px(0,428+#entries*35)
	end
	local function loaded(ok,msg)
		if ok then self:Notify("Preferences applied","Preset loaded.") else report(false,msg) end
	end
	local confirm
	local size=math.floor((width-12)/3)
	chip(s,"Save",12,81,size,34,true,self.Accent,function()
		local ok,msg=self:SaveConfig(name.Text)
		if ok then self.LastProfile=name.Text showProfiles() end
		report(ok,msg or (if self.Store then "Saved" else "Saved in this session"))
	end)
	chip(s,"Load",18+size,81,size,34,false,self.Accent,function() loaded(self:LoadConfig(name.Text)) end)
	chip(s,"Delete",24+2*size,81,size,34,false,self.Accent,function()
		if confirm~=name.Text then confirm=name.Text report(false,"Press Delete again to confirm") return end
		local ok,msg=self:DeleteConfig(name.Text)
		confirm=nil
		showProfiles()
		report(ok,msg or "Deleted")
	end)
	local target=inputBox(s,"Target","New name for rename or duplicate",12,122,width,32)
	local function transferTo(copy)
		local ok,msg=transfer(self,name.Text,target.Text,not copy)
		if ok then
			name.Text=target.Text
			self.LastProfile=name.Text
			target.Text=""
			showProfiles()
		end
		report(ok,msg or (if copy then "Duplicated" else "Renamed"))
	end
	local half=width/2-4
	chip(s,"Rename",12,162,half,33,false,self.Accent,function() transferTo(false) end)
	chip(s,"Duplicate",16+width/2,162,half,33,false,self.Accent,function() transferTo(true) end)
	local function auto(n)
		local ok,msg=self:SetAutoLoad(n)
		if ok then showProfiles() end
		report(ok,msg or ("Autoload: "..(n or "Last state")))
	end
	chip(s,"Set autoload",12,202,half,33,false,self.Accent,function() auto(name.Text) end)
	chip(s,"Use last state",16+width/2,202,half,33,false,self.Accent,function() auto(nil) end)
	chip(s,"Backup",12,242,half,33,false,self.Accent,function()
		local ok,msg=self:BackupConfig(name.Text)
		report(ok,msg or "Backup created")
	end)
	chip(s,"Restore backup",16+width/2,242,half,33,false,self.Accent,function()
		loaded(self:RestoreBackup(name.Text))
	end)
	if (self.FailedStore or self.Store) and (self.FailedStore or self.Store).ReadBackup then
		chip(s,"Recover previous autosave",12,282,width,33,false,self.Accent,function()
			if confirm~=false then confirm=false report(false,"Press Recover again to confirm") return end
			loaded(self:RecoverConfig())
		end)
	end
	chip(s,"Export JSON",12,382,width/2-4,34,false,self.Accent,function()
		json.Text=self:ExportConfig()
		json:CaptureFocus()
		json.CursorPosition=#json.Text+1
		json.SelectionStart=1
		report(true,"Copy the selected JSON")
	end)
	chip(s,"Import JSON",16+width/2,382,width/2-4,34,false,self.Accent,function() loaded(self:ImportConfig(json.Text)) end)
	showProfiles()
end
