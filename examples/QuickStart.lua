local url = "https://raw.githubusercontent.com/VeltaraHub/VeltaraUIv2/main/dist/VeltaraUI.lua"
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source) == "string" and #source > 0, "Download failed: " .. url)
local chunk, message = loadstring(source, "@VeltaraUI")
assert(chunk, message)
local VeltaraUI = chunk()
local window = VeltaraUI:CreateWindow({ Title = "VELTARA  02", GemSize = "Small" })
local page = window:CreatePage({ Title = "Display", Icon = "Display" })
local tab = page:CreateTab({ Title = "HUD" })
local player = tab:CreateSection({ Title = "Player", Column = 1 })
local style = tab:CreateSection({ Title = "Appearance", Column = 2 })
player:CreateToggle({ Title = "Health bar", Default = true, Callback = print })
style:CreateSlider({ Title = "Scale", Min = 70, Max = 120, Default = 100, Suffix = "%", Callback = print })
return window
