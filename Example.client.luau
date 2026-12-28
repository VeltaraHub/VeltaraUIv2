-- Luau | Example.client.luau | StarterPlayerScripts | Prism Blue component gallery
local VeltaraUI = require(game:GetService("ReplicatedStorage"):WaitForChild("VeltaraUI"))
local window = VeltaraUI:CreateWindow({
	Title = "VeltaraHub",
	Subtitle = "Prism Blue  ·  v2.7",
	ConfigId = "PrismGallery",
	AutoSave = true,
	Loading = true,
	Skeleton = true,
	TooltipDelay = .45,
	Theme = "Prism",
	Transparency = .06,
	Blur = false,
	ToggleKey = Enum.KeyCode.RightShift,
	-- Logo = "rbxassetid://YOUR_UPLOADED_IMAGE_ID",
	-- Defaults: Accent = Color3.fromRGB(96,180,255), GemSize = "Small"
})
local function log(name)
	return function(value)
		print("[Veltara]",name,if type(value)=="table" then table.concat(value,", ") else value)
	end
end

local home=window:CreatePage({Title="Dashboard",Group="Home",Icon="Dashboard",
	Banner={Title="Welcome back, "..game:GetService("Players").LocalPlayer.DisplayName,
		Subtitle="Prism Blue  ·  Component gallery",Badge="VELTARA HUB",LiveStats=true,
		Changelog={"2.7  ·  Live dashboard and interactive demos","2.6  ·  Personalization and profile management","2.5  ·  Dynamic controls and dialogs"},
		Credits={"VeltaraHub  ·  Prism Blue"},
		-- DiscordInvite = "YOUR_INVITE_CODE",
	}})
local overview=home:CreateTab({Title="Overview"})
local quick=overview:CreateSection({Title="Quick settings",Icon="Controls"})
local notifications=quick:CreateToggle({Title="Notifications",Default=true,Flag="demo.notifications",
	Keybind=Enum.KeyCode.G,Tooltip="Press G to toggle demo notifications. Click the key to rebind.",Callback=log("Notifications")})
quick:CreateButton({Title="Test notification",Callback=function()
	if notifications:Get() then
		window:Notify({Title="Prism Blue",Type="Success",Icon="Check",Message="This preview closes after four seconds.",Duration=4})
	end
end})
quick:CreateButton({Title="Search all controls",Tooltip="Ctrl + K",Callback=function() window:OpenSearch() end})
quick:CreateButton({Title="Minimize to Gem",Callback=function() window:Minimize() end})
local about=overview:CreateSection({Title="Welcome",Icon="Info"})
about:CreateParagraph({Title="Open the gear for themes, transparency, blur and Gem size. Try Interface → Appearance to mix an accent or save a preset."})
about:CreateLabel({Title="Right Shift toggles the window by default. Try Interface → Playground for the new controls."})

local event=window:CreatePage({Title="Event",Group="Game",Icon="Star"})
local winter=event:CreateTab({Title="Winter"})
local rewards=event:CreateTab({Title="Rewards"})
local shop=event:CreateTab({Title="Shop"})
local forge=winter:CreateSection({Title="Forge Warmth",Icon="Flame",Column=1})
forge:CreateToggle({Title="Auto claim",Default=true,Callback=log("Auto claim")})
forge:CreateDropdown({Title="Claim interval",Items={"5 minutes","10 minutes","30 minutes"},Callback=log("Interval")})
forge:CreateToggle({Title="Notify on claim",Callback=log("Notify")})
forge:CreateLabel({Title="Collect warmth when the reward is ready."})
local armor=winter:CreateSection({Title="Armor",Icon="Shield",Column=2})
armor:CreateToggle({Title="Auto upgrade",Callback=log("Upgrade")})
armor:CreateDropdown({Title="Armor name",Items={"Select armor","Frost Guard","Snowbound"},Callback=log("Armor")})
armor:CreateToggle({Title="Keep equipped",Default=true,Callback=log("Equip")})
armor:CreateLabel({Title="Choose the armor to upgrade during the event."})
local gift=winter:CreateSection({Title="Gift Pulls",Icon="Gift"})
gift:CreateDropdown({Title="Pull amount",Items={"1 × 100 stars","5 × 100 stars"},Callback=log("Pull")})
gift:CreateDropdown({Title="Stop on reward",Items={"Any rare","Legendary","Never"},Callback=log("Stop")})
gift:CreateToggle({Title="Auto pull",Callback=log("Auto pull")})
gift:CreateSlider({Title="Save stars",Min=0,Max=100,Default=35,Suffix="%",Callback=log("Save")})
local items=winter:CreateSection({Title="Christmas Shop",Icon="Bag"})
items:CreateDropdown({Title="Shop item",Items={"Snowflake","Gift box","Winter key"},Callback=log("Item")})
items:CreateDropdown({Title="Quantity",Items={"1 item","5 items","10 items"},Callback=log("Quantity")})
items:CreateToggle({Title="Auto purchase",Callback=log("Purchase")})
items:CreateSlider({Title="Star budget",Min=0,Max=100,Default=65,Suffix="%",Callback=log("Budget")})

local wish=rewards:CreateSection({Title="Santa’s Wish"})
wish:CreateMultiDropdown({Title="Wish ore",Items={"Ancientite","Moonstone","Quartz","Eclipse crystal","Rose quartz","Star sapphire","Sunstone","Opal","Amethyst"},
	Default={"Quartz"},Tooltip="Search for quartz and select multiple ores.",Callback=log("Ores")})
wish:CreateToggle({Title="Notify when ready",Default=true,Callback=log("Wish")})
local daily=rewards:CreateSection({Title="Daily Gifts"})
daily:CreateTextbox({Title="Reminder",Placeholder="Enter message",Save=true,Tooltip="Included in exported presets.",Callback=log("Reminder")})
daily:CreateButton({Title="View shop",Callback=function() shop:Select() end})
local order=shop:CreateSection({Title="Order details"})
local amount=order:CreateSlider({Title="Quantity",Min=1,Max=20,Step=1,Default=3,Callback=log("Units")})
order:CreateButton({Title="Reset quantity",Callback=function() amount:Set(3) end})
shop:CreateSection({Title="Preview"}):CreateButton({Title="Print order",Callback=function() print("Preview only:",amount:Get()) end})

local display=window:CreatePage({Title="Display",Icon="Display"})
local hud=display:CreateTab({Title="HUD"})
local status=hud:CreateSection({Title="Player HUD"})
local health=status:CreateToggle({Title="Health bar",Default=true,Callback=log("Health")})
status:CreateToggle({Title="Stamina bar",Default=true,Callback=log("Stamina")})
status:CreateDivider()
status:CreateSlider({Title="HUD scale",Min=70,Max=120,Step=5,Default=100,Suffix="%",Callback=log("Scale")})
local preview=hud:CreateSection({Title="Image preview"})
preview:CreateImage({Image="rbxasset://textures/ui/GuiImagePlaceholder.png",Height=84})
preview:CreateLabel({Title="Replace Image with your own Roblox image ID."})
for _,name in {"Camera","Lighting","Effects"} do
	local tab=display:CreateTab({Title=name})
	tab:CreateSection({Title=name}):CreateSlider({Title="Intensity",Min=0,Max=1,Step=.05,Default=.5,Callback=log(name)})
	tab:CreateSection({Title="Preferences"}):CreateToggle({Title="Enabled",Default=true,Callback=log(name)})
end
local audio=window:CreatePage({Title="Audio",Icon="Audio"}):CreateTab({Title="Mixer"})
audio:CreateSection({Title="Volume"}):CreateSlider({Title="Master",Min=0,Max=100,Default=80,Suffix="%",Callback=log("Volume")})
audio:CreateSection({Title="Output"}):CreateToggle({Title="Mute",Callback=log("Mute")})
local controls=window:CreatePage({Title="Controls",Icon="Controls"}):CreateTab({Title="Input"})
controls:CreateSection({Title="Keyboard"}):CreateKeybind({Title="Toggle health",Default=Enum.KeyCode.H,Callback=log("Key"),
	OnPressed=function() health:Set(not health:Get()) end})
controls:CreateSection({Title="Touch"}):CreateButton({Title="Toggle health",Callback=function() health:Set(not health:Get()) end})
local modes=controls:CreateSection({Title="Shortcut modes",FullWidth=true})
for _,entry in {{"Hold",Enum.KeyCode.J},{"Toggle",Enum.KeyCode.K},{"Always",Enum.KeyCode.L}} do
	local mode=entry[1]
	local badge=modes:CreateBadge({Title=mode,Text=if mode=="Always" then "On" else "Off"})
	modes:CreateKeybind({Title=mode.." shortcut",Mode=mode,Default=entry[2],
		Callback=function(active) badge:SetText(if active then "On" else "Off") end})
end
local interface=window:CreatePage({Title="Interface",Group="System",Icon="Layers"})
local style=interface:CreateTab({Title="Appearance"})
local icons=interface:CreateTab({Title="Icons"})
local names=VeltaraUI.GetIcons()
local mid=math.ceil(#names/2)
for col=1,2 do
	local first,last=(col-1)*mid+1,math.min(col*mid,#names)
	local gallery=icons:CreateSection({Title=names[first].." – "..names[last],Icon="Layers",Column=col})
	for i=first,last do
		gallery:CreateLabel({Title=names[i],Icon=names[i]})
	end
end
local theme=style:CreateSection({Title="Theme"})
theme:CreateColorPicker({Title="Accent",Tooltip="Drag to preview a color or paste a HEX value. Press Apply to confirm.",
	Callback=function(color) window:SetAccent(color) end})
theme:CreateDropdown({Title="Gem size",Items={"Small","Medium","Large"},Callback=function(size) window:SetGemSize(size) end})
local presets=style:CreateSection({Title="Presets",Icon="Layers",Column=2})
presets:CreateParagraph({Title="Check storage in Configs. Save a profile, select it for autoload, or restore a backup."})
presets:CreateButton({Title="Manage presets",Callback=function() window:OpenConfigs() end})
local info=style:CreateSection({Title="Component API"})
local note=info:CreateParagraph({Title="Controls can be updated with Set, read with Get, or hidden with SetVisible."})
info:CreateToggle({Title="Show hint",Default=true,Callback=function(v) note:SetVisible(v) end})
local playground=interface:CreateTab({Title="Playground"})
local editor=playground:CreateSection({Title="Preview settings",Icon="Controls"})
local result=playground:CreateSection({Title="Live preview",Icon="Display"})
local meter=result:CreateProgressBar({Title="Intensity",Default=65})
local readout=result:CreateStatusBadge({Title="Selection",Text="None"})
local colorNote=result:CreateLabel({Title="Opacity  ·  80%"})
local intensity=editor:AddSlider({Name="Intensity",Range={0,100},CurrentValue=65,Increment=1,
	Suffix="%",Save=false,Tooltip="Click the number to type a value."})
intensity:OnChanged(function(value) meter:Set(value) end)
editor:AddInput({Title="Set intensity",Placeholder="0–100",Numeric=true,Finished=true,
	Callback=function(text) if tonumber(text) then intensity:SetValue(tonumber(text)) end end})
editor:CreateColorPicker({Title="Preview color",AllowAlpha=true,Alpha=.8,Save=false,
	Callback=function(color,alpha)
		meter:SetColor(window.Accent:Lerp(color,alpha))
		colorNote:SetText("Opacity  ·  "..math.round(alpha*100).."%")
	end})
local groups={Day={"Dawn","Noon","Sunset"},Night={"Moonrise","Midnight","Stars"}}
local group=editor:CreateSegmentedControl({Title="Collection",Items={"Day","Night"},Save=false})
local scene=editor:CreateDropdown({Title="Scene",Items=groups.Day,AllowNull=true,MaxVisible=2,Searchable=true,Save=false})
group:OnChanged(function(name) scene:Refresh(groups[name],true) end)
local apply=result:CreateButton({Title="Apply preview",Locked=true,LockReason="Choose a scene first.",
	Callback=function()
		local name=scene:Get()
		if not name then return end
		window:Dialog({Title="Apply "..name.."?",Description="Preview only. Your game settings will stay unchanged.",
			Buttons={"Cancel",{Title="Apply",Callback=function()
				if notifications:Get() then window:Notify({Type="Success",Title=name,Message="Preview applied."}) end
			end}}})
	end})
scene:OnChanged(function(name)
	readout:SetText(name or "None")
	apply:SetLocked(name==nil,"Choose a scene first.")
	apply:SetTitle(if name then "Apply "..name else "Apply preview")
end)
local messages=playground:CreateSection({Title="Notification styles",FullWidth=true})
local kind=messages:CreateSegmented({Title="Type",Items={"Info","Success","Warning","Error"},Save=false})
messages:CreateButton({Title="Preview toast",Callback=function()
	if notifications:Get() then
		window:Notify({Title=kind:Get(),Type=kind:Get(),Message="Example notification",Duration=3})
	else
		window:Dialog({Title="Notifications off",Description="Enable Notifications on the dashboard to preview toasts."})
	end
end})
local access=window:CreatePage({Title="Access",Icon="Check"}):CreateTab({Title="Text"})
access:CreateSection({Title="Long labels"}):CreateToggle({Title="Tampilkan pemberitahuan ketika hadiah musiman sudah tersedia",Description="Contoh teks panjang yang membungkus mengikuti lebar layar.",Callback=log("Long label")})
access:CreateSection({Title="Navigation"}):CreateButton({Title="Back to Winter",Callback=function() winter:Select() end})
home:Select()
