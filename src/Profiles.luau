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

local function savedWhen(stamp)
	if not stamp or stamp==0 then return "Earlier version" end
	local ok,text=pcall(os.date,"%d %b %H:%M:%S",stamp)
	return if ok then text else "Earlier version"
end
function Window:GetAutoSave()
	return self.Store~=nil and self.AutoSavePaused~=true
end
function Window:SetAutoSave(enabled)
	if not self.Store then return false,"Persistent storage unavailable" end
	if self.Saving or self.Restoring then return false,"Storage busy" end
	self.AutoSavePaused=not enabled
	if self.AutoSavePaused then
		self.Dirty=false
		self.AutoState="Paused"
		self:_status(self.Store.Name or "Ready")
	else
		self:_changed()
	end
	return true
end
function Window:GetConfigStatus()
	return self.ConfigStatus or "Session",self.ConfigError
end
function Window:_status(state,reason)
	self.ConfigStatus=state
	self.ConfigError=reason
	if self.StorageLabel and self.StorageLabel.Parent then
		local display=if reason then state elseif self.Saving or self.AutoState=="Saving" then "Saving…" elseif self.AutoSavePaused then "Paused" elseif self.LastSaved then "Saved · "..os.date("%H:%M:%S",self.LastSaved) else state
		self.StorageLabel.Text=display
		self.StorageLabel.TextColor3=if reason then rgb(255,130,148) else self.Accent
	end
	if reason then warn("[VeltaraUI] "..reason) end
end
-- Keep the v2.4 active snapshot at the top level. Named presets are immutable
-- snapshots and only change on explicit Save, never while dragging controls.
local function profileName(n)
	return type(n)=="string" and #n<=40 and n:match("%S") and not n:find("%c")
end
local function emptyLibrary()
	return {Profiles={},Backups={},History={},Updated={}}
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
	lib.History=lib.History or {}
	lib.Updated=lib.Updated or {}
	assert(type(lib.History)=="table" and type(lib.Updated)=="table")
	for name,stamp in lib.Updated do
		assert(lib.Profiles[name] and type(stamp)=="number" and stamp>=0)
	end
	for name,rows in lib.History do
		assert(lib.Profiles[name] and type(rows)=="table" and #rows<=5)
		for index,row in rows do
			assert(type(index)=="number" and index<=#rows and type(row)=="table")
			assert(type(row.SavedAt)=="number" and type(row.JSON)=="string" and #row.JSON<=100000)
			local data=Http:JSONDecode(row.JSON)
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
	win.ActiveProfile=lib.AutoLoad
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
	self.AutoState="Saving"
	self:_status(self.ConfigStatus or "Ready")
	self.Dirty=false
	local ok=pcall(function()
		local json=packState(self)
		if self.Store.SaveBackup and self.LastValid and json~=self.LastValid then self.Store.SaveBackup(self.StoreKey,self.LastValid) end
		assert(self.Store.Write(self.StoreKey,json)~=false)
		self.LastValid=json
	end)
	self.Saving=false
	self.AutoState=nil
	if not ok then
		self.Dirty=true
		self:_status("Save failed","Could not save preferences")
		return false
	end
	self.LastSaved=os.time()
	if self.Dirty and not self.SaveQueued then self:_changed() end
	self:_status(self.Store.Name or "Saved")
	return true
end
function Window:_changed()
	if self.AutoSavePaused or not self.Store or self.Restoring or self.Dead then return end
	self.Dirty=true
	if self.SaveQueued then return end
	self.SaveQueued=true
	self.AutoState="Saving"
	self:_status(self.ConfigStatus or "Ready")
	local waitTime=math.max(0,(self.NextSave or 0)-os.clock())
	task.delay(waitTime,function()
		self.SaveQueued=false
		self.NextSave=os.clock()+.3
		if not self.Dead and not self.AutoSavePaused then self:FlushConfig() end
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
	local nextLib={Profiles=table.clone(prev.Profiles),Backups=table.clone(prev.Backups),AutoLoad=prev.AutoLoad,
		Updated=table.clone(prev.Updated),History={}}
	for n,rows in prev.History do nextLib.History[n]=table.clone(rows) end
	local err=mutation(nextLib)
	if err then return false,err end
	-- Evict only old revisions. Named profiles and explicit backups are never evicted.
	while #Http:JSONEncode(nextLib)>400000 do
		local oldest,stamp=nil,math.huge
		for _,rows in nextLib.History do
			local tail=rows[#rows]
			if tail and tail.SavedAt<stamp then oldest,stamp=rows,tail.SavedAt end
		end
		if not oldest then break end
		table.remove(oldest)
	end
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
local function archive(lib,name)
	local old=lib.Profiles[name]
	if old then
		local list=lib.History[name] or {}
		table.insert(list,1,{SavedAt=lib.Updated[name] or 0,JSON=old})
		if #list>5 then table.remove(list) end
		lib.History[name]=list
	end
	lib.Updated[name]=os.time()
end
function Window:GetConfigInfo(name)
	local lib=library(self)
	if not lib.Profiles[name] then return nil end
	return {SavedAt=lib.Updated[name] or 0,Active=self.ActiveProfile==name,AutoLoad=lib.AutoLoad==name}
end
function Window:GetConfigHistory(name)
	local result={}
	for i,entry in library(self).History[name] or {} do
		result[i]={SavedAt=entry.SavedAt,Version=i}
	end
	return result
end
function Window:RestoreVersion(name,index,silent)
	local entry=(library(self).History[name] or {})[index]
	if not entry then return false,"Version not found" end
	local ok,msg=self:ImportConfig(entry.JSON,silent)
	if not ok then return false,msg end
	return self:SaveConfig(name)
end
function Window:CompareConfigs(first,second)
	local profiles=library(self).Profiles
	if not profiles[first] or not profiles[second] then return nil,"Select two saved profiles" end
	local function flatten(snapshot)
		local flat={}
		for key,v in Http:JSONDecode(snapshot) do
			if type(v)=="table" and key~="GemPosition" then
				for path,item in v do flat[key.."/"..tostring(path)]=item end
			elseif key~="Version" then flat[key]=v end
		end
		return flat
	end
	local a,b=flatten(profiles[first]),flatten(profiles[second])
	local keys,diff={},{}
	for k in a do keys[k]=true end
	for k in b do keys[k]=true end
	for k in keys do
		if a[k]==nil or b[k]==nil or Http:JSONEncode(a[k])~=Http:JSONEncode(b[k]) then
			table.insert(diff,{Key=k,Before=a[k],After=b[k]})
		end
	end
	table.sort(diff,function(x,y) return x.Key<y.Key end)
	return diff
end
function Window:SaveConfig(name)
	if not profileName(name) then return false,"Use 1–40 bytes for the preset name" end
	local ok,json=pcall(self.ExportConfig,self)
	if not ok or #json>100000 then return false,"Cannot encode preset or exceeds 100 KB" end
	local committed,msg=editLibrary(self,function(lib)
		if json~=lib.Profiles[name] then
			archive(lib,name)
			if lib.Profiles[name] then lib.Backups[name]=lib.Profiles[name] end
		end
		lib.Profiles[name]=json
	end)
	if committed then self.ActiveProfile=name self.LastProfile=name end
	return committed,msg
end
function Window:LoadConfig(name,silent)
	local json=library(self).Profiles[name]
	if not json then return false,"Preset not found" end
	local applied,msg=self:ImportConfig(json,silent)
	if applied then self.ActiveProfile=name self.LastProfile=name end
	return applied,msg
end
function Window:DeleteConfig(name)
	local ok,msg=editLibrary(self,function(lib)
		if not lib.Profiles[name] then return "Preset not found" end
		lib.Profiles[name],lib.Backups[name]=nil,nil
		lib.Updated[name],lib.History[name]=nil,nil
		if lib.AutoLoad==name then lib.AutoLoad=nil end
	end)
	if ok and self.ActiveProfile==name then self.ActiveProfile=nil end
	if ok and self.LastProfile==name then self.LastProfile=nil end
	return ok,msg
end
function Window:ListConfigs()
	local names={}
	for name in library(self).Profiles do table.insert(names,name) end
	table.sort(names)
	return names
end
local function transfer(win,name,target,remove)
	if not profileName(target) then return false,"Use a valid new name" end
	local ok,msg=editLibrary(win,function(lib)
		if not lib.Profiles[name] then return "Preset not found" end
		if lib.Profiles[target] then return "Name already exists" end
		lib.Profiles[target]=lib.Profiles[name]
		lib.Updated[target]=os.time()
		if remove then
			lib.Updated[name]=nil
			lib.History[target],lib.History[name]=lib.History[name],nil
			lib.Backups[target],lib.Backups[name]=lib.Backups[name],nil
			lib.Profiles[name]=nil
			if lib.AutoLoad==name then lib.AutoLoad=target end
		end
	end)
	if ok and remove and win.ActiveProfile==name then win.ActiveProfile=target end
	if ok and remove and win.LastProfile==name then win.LastProfile=target end
	return ok,msg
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
	local applied,reason=editLibrary(self,function(lib)
		archive(lib,name)
		lib.Profiles[name],lib.Backups[name]=json,lib.Profiles[name]
	end)
	if applied then self.ActiveProfile=name end
	return applied,reason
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
	self:_status(self:GetConfigStatus())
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
		local list=box(s,12,507,width,#entries*51,nil)
		list.Name="Profiles"
		for i,n in entries do
			local info=self:GetConfigInfo(n)
			local y=(i-1)*51
			local b=box(list,0,y,width,47,if n==name.Text then panel:Lerp(self.Accent,.1) else bg,7,function()
				name.Text=n
				self.LastProfile=n
				showProfiles()
			end)
			label(b,n,9,1,width-108,24,ink,13,true)
			label(b,savedWhen(info.SavedAt),9,24,width-18,19,dim,11)
			local tag=if info.Active and info.AutoLoad then "Active · Auto" elseif info.Active then "Active" elseif info.AutoLoad then "Auto" else ""
			label(b,tag,width-102,2,98,23,self.Accent,12,true,true)
		end
		s.CanvasSize=px(0,510+#entries*51)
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
	local target=inputBox(s,"Target","Target profile name",12,122,width,32)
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
	local function detail(title)
		local page,pw,ph=self:_float(nil,390,415,title)
		local list=scroll(page)
		place(list,10,40,pw-20,ph-90)
		chip(page,"Back to profiles",12,ph-43,pw-24,32,false,self.Accent,function() self:OpenConfigs() end)
		return list,pw-28
	end
	chip(s,"Compare",12,423,half,33,false,self.Accent,function()
		local diff,reason=self:CompareConfigs(name.Text,target.Text)
		if not diff then report(false,reason..". Enter the second name in Target.") return end
		if #diff==0 then report(true,"Profiles match") return end
		local list,lw=detail(name.Text.." → "..target.Text)
		local function display(v)
			if v==nil then return "—" end
			return if type(v)=="table" then Http:JSONEncode(v) else tostring(v)
		end
		for i,d in diff do
			local y=(i-1)*54
			label(list,d.Key,4,y,lw-8,24,ink,12,true)
			label(list,display(d.Before).."  →  "..display(d.After),4,y+23,lw-8,23,dim,12)
		end
		list.CanvasSize=px(0,#diff*54)
	end)
	chip(s,"History",16+width/2,423,half,33,false,self.Accent,function()
		local selected=name.Text
		local history=self:GetConfigHistory(selected)
		if #history==0 then report(false,"No earlier versions for this profile") return end
		local list,lw=detail("History · "..selected)
		local armed
		for i,entry in history do
			local y=(i-1)*44
			label(list,savedWhen(entry.SavedAt),3,y,lw-100,38,ink,12)
			local button
			button=chip(list,"Restore",lw-92,y,92,36,false,self.Accent,function()
				if armed~=button then
					if armed then armed.TextLabel.Text="Restore" end
					armed=button
					button.TextLabel.Text="Confirm"
					return
				end
				local ok,msg=self:RestoreVersion(selected,i)
				if ok then self:Notify("Restored",selected) else self:Notify("Restore failed",msg) end
			end)
		end
		list.CanvasSize=px(0,#history*44)
	end)
	local automatic
	automatic=chip(s,if self:GetAutoSave() then "Autosave on" else "Autosave off",12,464,half,33,false,self.Accent,function()
		local ok,msg=self:SetAutoSave(not self:GetAutoSave())
		if ok then automatic.TextLabel.Text=if self:GetAutoSave() then "Autosave on" else "Autosave off" end
		report(ok,msg or (if self:GetAutoSave() then "Autosave enabled" else "Paused until next session"))
	end)
	chip(s,"Undo change",16+width/2,464,half,33,false,self.Accent,function()
		local ok=self:Undo()
		report(ok,if ok then "Undone" else "No change to undo")
	end)
	showProfiles()
end
