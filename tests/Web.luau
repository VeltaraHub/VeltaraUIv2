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
local serde=require("@lune/serde")
mock.GameId=723
function mock:GetService(name)
    if name=="TweenService" then return {
        Create=function(_,obj,_,goal)
            return {Completed={Once=function() end},Cancel=function() end,
                Play=function() for key,value in goal do obj[key]=value end end}
        end,
    } end
    if name=="HttpService" then return {
        JSONEncode=function(_,v) return serde.encode("json",v) end,
        JSONDecode=function(_,v) return serde.decode("json",v) end,
    } end
    local service = instance()
    service.LocalPlayer = instance()
    service.FindFirstChild=function() return nil end
    service.LocalPlayer.UserId=84
    service.LocalPlayer.DisplayName = "Guest"
    return service
end
function mock:HttpGet(url)
    local path = assert(url:match("/(dist/Veltara%w+%.lua)$"))
    table.insert(urls, url)
    return fs.readFile(path)
end
local env = {game=mock, TweenInfo={new=function() return {} end}, Instance={new=instance}, task={defer=function() end}}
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
for _,w in {quick,demo} do
    assert(w.Theme=="Obsidian" and w.Blur and w.Effect.Size==12 and w.Font=="SourceSans")
    assert(w.Density=="Comfortable" and w.CornerStyle=="Soft" and w.SliderStyle=="Ticks")
    assert(w.MinimizeMode=="Widget" and w.Options.GemSnap==false and w.AnimationSpeed==1 and not w.ReduceMotion)
end
assert(demo.Children[2].Tab.Options.Title=="Winter")
assert(#urls==2 and urls[1]:match("/VeltaraUI.lua$") and urls[2]:match("/VeltaraDemo.lua$"))
print("PASS: local HTTP fixture, Luau loading, library API, starter and full gallery")

-- Real file round trip using a unique filename, without executing the UI renderer.
env.task.delay=function() end
env.isfile,env.writefile,env.readfile=fs.isFile,fs.writeFile,fs.readFile
local id="web-test-"..tostring(math.random(1,1000000000))
local function join()
    local ui=run("dist/VeltaraUI.lua")
    local w=ui:CreateWindow({ConfigId=id})
    local s=w:CreatePage({Title="D"}):CreateTab({Title="T"}):CreateSection({Title="S"})
    local t=s:CreateToggle({Title="Test",Default=true})
    w:_startConfig()
    return w,t
end
local w,t=join()
assert(w:GetConfigStatus()=="Local file" and not fs.isFile(w.StoreKey))
t:Set(false)
assert(w:FlushConfig())
local restored,t2=join()
assert(restored.StoreKey==w.StoreKey and not t2:Get())
fs.removeFile(w.StoreKey)
print("PASS: local file restored across library reloads")
