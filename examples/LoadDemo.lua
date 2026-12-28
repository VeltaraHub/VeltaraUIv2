local url = "https://raw.githubusercontent.com/VeltaraHub/VeltaraUIv2/main/dist/VeltaraDemo.lua"
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source) == "string" and #source > 0, "Download failed: " .. url)
local chunk, message = loadstring(source, "@VeltaraUI")
assert(chunk, message)
return chunk()
