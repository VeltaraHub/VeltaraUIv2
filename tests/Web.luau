-- Luau | tests/Web.luau | Lune | Offline test of GitHub distribution
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local urls = {}
local mock = {}
local signal = {Connect=function() return {Disconnect=function() end} end}
local function instance()
    return setmetatable({
        AbsoluteSize=r.Vector2.new(1024,768),
        GetPropertyChangedSignal=function() return signal end,
        WaitForChild=function() return {} end,
    }, {__index=function() return signal end})
end
function mock:GetService()
    local service = instance()
    service.LocalPlayer = instance()
    service.LocalPlayer.DisplayName = "Guest"
    return service
end
function mock:HttpGet(url)
    local path = assert(url:match("/(dist/Veltara%w+%.lua)$"))
    table.insert(urls, url)
    return fs.readFile(path)
end
local env = {game=mock, Instance={new=instance}, task={defer=function() end}}
for _,name in {"Color3","UDim2","UDim","Enum","Vector2"} do env[name]=r[name] end
env.Enum=setmetatable({KeyCode={Unknown={Name="Unknown"},H={Name="H"},RightShift={Name="RightShift"}}},
    {__index=function(_,name) return r.Enum[name] end})
env.loadstring = function(s)
    return luau.load(s,{environment=env})
end
local function run(file)
    return env.loadstring(fs.readFile(file))()
end
local lib = run("dist/VeltaraUI.lua")
assert(type(lib.CreateWindow)=="function")
assert(lib.Layout(1366,768).Cols==2 and lib.Layout(390,780).Cols==1)
local quick = run("examples/QuickStart.lua")
assert(quick.Page.Options.Title=="Display" and quick.GemSize=="Small")
local demo = run("examples/LoadDemo.lua")
assert(demo.Page.Tab.Options.Title=="Overview" and #demo.Children==7)
assert(demo.Children[2].Tab.Options.Title=="Winter")
assert(#urls==2 and urls[1]:match("/VeltaraUI.lua$") and urls[2]:match("/VeltaraDemo.lua$"))
print("PASS: local HTTP fixture, Luau loading, library API, starter and full gallery")
