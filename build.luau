-- Luau | build.luau | Lune 0.11.2 | Local Studio packages
local r=require("@lune/roblox")
require("./bundle")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local game=r.Instance.new("DataModel")
local function scriptObject(class,name,file,parent)
	local src=fs.readFile(file)
	assert(luau.compile(src))
	local o=r.Instance.new(class)
	o.Name=name
	o.Source=src
	o.Parent=parent
	return o
end
local module=scriptObject("ModuleScript","VeltaraUI","VeltaraUI.luau",game:GetService("ReplicatedStorage"))
local starter=r.Instance.new("StarterPlayerScripts")
starter.Parent=game:GetService("StarterPlayer")
local demo=scriptObject("LocalScript","VeltaraDemo","Example.client.luau",starter)
local spawn=r.Instance.new("SpawnLocation")
spawn.Anchored=true
spawn.Size=r.Vector3.new(80,1,80)
spawn.Parent=game:GetService("Workspace")
if not fs.isDir("dist") then fs.writeDir("dist") end
-- Optional backend stays separate so opening the demo never writes to live data.
local backend=scriptObject("Script","VeltaraPreferences","VeltaraPreferences.server.luau",nil)
for name,item in {VeltaraUI=module,VeltaraDemo=demo,VeltaraPreferences=backend} do
	local bytes=r.serializeModel({item})
	assert(r.deserializeModel(bytes)[1].Source==item.Source)
	fs.writeFile("dist/"..name..".rbxm",bytes)
end
local place=r.serializePlace(game)
local check=r.deserializePlace(place)
assert(check.ReplicatedStorage.VeltaraUI.Source==module.Source)
assert(check.StarterPlayer.StarterPlayerScripts.VeltaraDemo.Source==demo.Source)
fs.writeFile("dist/VeltaraDemo.rbxl",place)
print("Built and verified both models and demo place.")
