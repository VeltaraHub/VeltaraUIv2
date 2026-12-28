-- Luau | VeltaraPreferences.server.luau | ServerScriptService | Optional UI preferences
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local DataStoreService=game:GetService("DataStoreService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
-- Map trusted client ConfigId values to short, stable server-side slots.
local slots={PrismGallery="gallery",VeltaraUI="default",VeltaraHub="hub"}
local store=DataStoreService:GetDataStore("VeltaraPreferences_v1")
local cache={}
local remote=Instance.new("RemoteFunction")
remote.Name="VeltaraPreferences"

local function flush(entry)
	if entry.busy or not entry.dirty then return end
	entry.busy=true
	local value=entry.value
	local ok=pcall(function()
		store:UpdateAsync(entry.key,function(previous)
			local backup=if type(previous)=="table" then previous.Active else previous
			return {Active=value,Backup=if type(backup)=="string" and #backup<=500000 then backup else nil}
		end)
	end)
	if ok and entry.value==value then entry.dirty=false end
	entry.busy=false
	if not ok then warn("Veltara preferences write failed. Will retry.") end
end
local function finish(entry)
	local deadline=os.clock()+22
	repeat
		if not entry.busy then flush(entry) end
		if not entry.dirty then return end
		task.wait(if entry.busy then .15 else 2)
	until os.clock()>=deadline
end

remote.OnServerInvoke=function(player,id,json,backup)
	local slot=slots[id]
	if not slot or player.Parent~=Players then return false end
	local key="u"..player.UserId.."_"..slot
	local entry=cache[key]
	if not entry then
		if json~=nil then return false end
		entry={key=key,player=player,loading=true}
		cache[key]=entry
		local ok,value=pcall(function() return store:GetAsync(key) end)
		entry.loading=false
		if not ok then entry.failed=true return false end
		if type(value)=="table" then
			entry.value,entry.backup=value.Active,value.Backup
		else
			entry.value=value
		end
	end
	if entry.player~=player or entry.loading or entry.failed or entry.closed then return false end
	-- Limit remote traffic, with room for a final flush when a window closes.
	local now=os.clock()
	if now>=(entry.reset or 0) then entry.reset=now+1 entry.requests=0 end
	entry.requests+=1
	if entry.requests>8 then return false end
	if json==nil then return true,if backup==true then entry.backup else entry.value end
	if type(json)~="string" or #json>500000 then return false end
	local ok,data=pcall(Http.JSONDecode,Http,json)
	if not ok or type(data)~="table" or data.Version~=1 or type(data.Values)~="table" or type(data.Keys)~="table" then return false end
	if entry.value~=json then entry.backup=entry.value end
	entry.value=json
	entry.dirty=true
	return true
end
Players.PlayerRemoving:Connect(function(player)
	for key,entry in cache do
		if entry.player==player then
			entry.closed=true
			task.spawn(function()
				finish(entry)
				if cache[key]==entry then cache[key]=nil end
			end)
		end
	end
end)
game:BindToClose(function()
	local pending=0
	for _,entry in cache do
		entry.closed=true
		pending+=1
		task.spawn(function() finish(entry) pending-=1 end)
	end
	while pending>0 do task.wait(.1) end
end)
remote.Parent=ReplicatedStorage
while task.wait(15) do
	for _,entry in cache do
		if entry.dirty and not entry.closed then task.spawn(flush,entry) end
	end
end
