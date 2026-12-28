-- Luau | build-web.luau | Lune 0.11.2 | VeltaraUI distribution
require("./bundle")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local repo = (process.args[1] or "VeltaraHub/VeltaraUIv2"):gsub("^https://github.com/", ""):gsub("/$", ""):gsub("%.git$", "")
local ref = process.args[2] or "main"
assert(repo:match("^[%w%-]+/[%w_%.%-]+$") and ref:match("^[%w_%.%-]+$"), "Expected OWNER/REPO and branch or commit")
local base = "https://raw.githubusercontent.com/" .. repo .. "/" .. ref .. "/dist/"
local source = fs.readFile("VeltaraUI.luau"):gsub("\r\n", "\n")
local example = fs.readFile("Example.client.luau"):gsub("\r\n", "\n")
local body = assert(example:match("^%-%-[^\n]*\nlocal VeltaraUI = require%([^\n]+\n(.*)$"), "Example import changed")
local demo = "-- Luau | VeltaraDemo.lua | Standalone Prism Blue gallery\nlocal VeltaraUI = (function()\n"
    .. source .. "\nend)()\n" .. body .. "\nreturn window\n"
local function loader(file)
    return 'local url = "' .. base .. file .. [["
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source) == "string" and #source > 0, "Download failed: " .. url)
local chunk, message = loadstring(source, "@VeltaraUI")
assert(chunk, message)
]]
end
local quick = loader("VeltaraUI.lua") .. [[local VeltaraUI = chunk()
local window = VeltaraUI:CreateWindow({ Title = "VELTARA  02", GemSize = "Small" })
local page = window:CreatePage({ Title = "Display", Icon = "Display" })
local tab = page:CreateTab({ Title = "HUD" })
local player = tab:CreateSection({ Title = "Player", Column = 1 })
local style = tab:CreateSection({ Title = "Appearance", Column = 2 })
player:CreateToggle({ Title = "Health bar", Default = true, Callback = print })
style:CreateSlider({ Title = "Scale", Min = 70, Max = 120, Default = 100, Suffix = "%", Callback = print })
return window
]]
for _, dir in {"dist", "examples"} do
    if not fs.isDir(dir) then fs.writeDir(dir) end
end
for path, content in {
    ["dist/VeltaraUI.lua"] = source,
    ["dist/VeltaraDemo.lua"] = demo,
    ["examples/QuickStart.lua"] = quick,
    ["examples/LoadDemo.lua"] = loader("VeltaraDemo.lua") .. "return chunk()\n",
} do
    assert(luau.compile(content))
    fs.writeFile(path, content)
end
print("Built library, standalone demo and examples for " .. base)
