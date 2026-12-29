-- Luau | Example.client.luau | StarterPlayerScripts | VeltaraUI component gallery
local VeltaraUI = require(game:GetService("ReplicatedStorage"):WaitForChild("VeltaraUI"))
local window = VeltaraUI:CreateWindow({
	Title = "VeltaraHub",
	Subtitle = "VeltaraUI  ·  v3.0",
	RememberGemPosition = true,
	ConfigId = "PrismGallery",
	AutoSave = true,
	Loading = true,
	Skeleton = true,
	TooltipDelay = .45,
	Transparency = .06,
	ToggleKey = Enum.KeyCode.RightShift,
	-- Logo = "rbxassetid://YOUR_UPLOADED_IMAGE_ID",
	-- Optional: Theme = "Prism", MinimizeMode = "Gem", GemSize = "Small"
})
local function log(name)
	return function(value)
		print("[Veltara]",name,if type(value)=="table" then table.concat(value,", ") else value)
	end
end

local sliders,rangeSlider
local function showWidget()
	window:SetMinimizeMode("Widget")
	window:Minimize()
end
local home=window:CreatePage({Title="Dashboard",Group="Home",GroupIcon="Dashboard",Icon="Dashboard",
	Banner={Title="Welcome back, "..game:GetService("Players").LocalPlayer.DisplayName,
		Subtitle="Component gallery",LiveStats=true,
		Changelog={"3.0  ·  Slider gallery, command palette and FPS widget","2.8  ·  Magnetic Gem and section styles"},
		Credits={"VeltaraHub  ·  VeltaraUI"},
		-- DiscordInvite = "YOUR_INVITE_CODE",
	}})
local overview=home:CreateTab({Title="Overview"})
local quick=overview:CreateSection({Title="Quick settings",Icon="Controls"})
local notifications=quick:CreateToggle({Title="Notifications",Default=true,Flag="demo.notifications",
	Keybind=Enum.KeyCode.G,Tooltip="Press G to toggle demo notifications. Click the key to rebind.",Callback=log("Notifications")})
quick:CreateButton({Title="Test notification",Callback=function()
	if notifications:Get() then
		window:Notify({Title="Notifications enabled",Type="Success",Icon="Check",Message="Swipe to dismiss on mobile.",Duration=4})
	end
end})
quick:CreateButton({Title="Open command palette",Tooltip="Ctrl + K",Callback=function() window:OpenPalette() end})
quick:CreateButton({Title="Explore sliders",Callback=function() sliders:Select() end})
quick:CreateButton({Title="Show FPS widget",Callback=showWidget})
quick:CreateButton({Title="Minimize to Gem",Callback=function() window:SetMinimizeMode("Gem") window:Minimize() end})
local about=overview:CreateSection({Title="Try the widget",Icon="Info",Style="Flat"})
about:CreateParagraph({Title="Minimize, then drag the FPS widget to reposition it."})
about:CreateLabel({Title="Tap the Gem or FPS widget to return. Right Shift also reopens the window."})

local event=window:CreatePage({Title="Event",Group="Game",GroupIcon="Star",Icon="Star"})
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
local gift=winter:CreateSection({Title="Gift Pulls",Icon="Gift",Style="Subtle"})
gift:CreateDropdown({Title="Pull amount",Items={"1 × 100 stars","5 × 100 stars"},Callback=log("Pull")})
gift:CreateDropdown({Title="Stop on reward",Items={"Any rare","Legendary","Never"},Callback=log("Stop")})
gift:CreateToggle({Title="Auto pull",Callback=log("Auto pull")})
gift:CreateSlider({Title="Save stars",Min=0,Max=100,Default=35,Suffix="%",Callback=log("Save")})
local items=winter:CreateSection({Title="Christmas Shop",Icon="Bag",Style="Subtle"})
items:CreateDropdown({Title="Shop item",Items={"Snowflake","Gift box","Winter key"},Callback=log("Item")})
items:CreateDropdown({Title="Quantity",Items={"1 item","5 items","10 items"},Callback=log("Quantity")})
items:CreateToggle({Title="Auto purchase",Callback=log("Purchase")})
items:CreateSlider({Title="Star budget",Min=0,Max=100,Default=65,Suffix="%",Callback=log("Budget")})

local wish=rewards:CreateSection({Title="Santa’s Wish"})
wish:CreateMultiDropdown({Title="Wish ore",SelectedFirst=true,Items={
	{Title="Ancientite",Group="Relics",Icon="Shield",Description="Recovered from old ruins"},
	{Title="Moonstone",Group="Celestial",Icon="Star"},
	{Title="Quartz",Group="Crystal",Description="Clear crystal"},
	{Title="Eclipse crystal",Group="Celestial"},
	{Title="Rose quartz",Group="Crystal"},
	{Title="Star sapphire",Group="Celestial",Icon="Star"},
	{Title="Sunstone",Group="Celestial"},
	{Title="Opal",Group="Crystal"},
	{Title="Amethyst",Group="Crystal"}},
	Default={"Quartz"},Tooltip="Search by ore, group or description.",Callback=log("Ores")})
wish:CreateToggle({Title="Notify when ready",Default=true,Callback=log("Wish")})
local daily=rewards:CreateSection({Title="Daily Gifts"})
daily:CreateTextbox({Title="Reminder",Placeholder="Enter message",Save=true,Tooltip="Included in exported presets.",Callback=log("Reminder")})
daily:CreateButton({Title="View shop",Callback=function() shop:Select() end})
local order=shop:CreateSection({Title="Order details"})
local amount=order:CreateSlider({Title="Quantity",Min=1,Max=20,Step=1,Default=3,Callback=log("Units")})
order:CreateButton({Title="Reset quantity",Callback=function() amount:Set(3) end})
shop:CreateSection({Title="Preview"}):CreateButton({Title="Print order",Callback=function() print("Preview only:",amount:Get()) end})

local display=window:CreatePage({Title="Display",Group="Game",Icon="Display"})
local hud=display:CreateTab({Title="HUD"})
local status=hud:CreateSection({Title="Player HUD"})
local health=status:CreateToggle({Title="Health bar",Default=true,Callback=log("Health")})
status:CreateToggle({Title="Stamina bar",Default=true,Callback=log("Stamina")})
status:CreateDivider()
status:CreateSlider({Title="HUD scale",Min=70,Max=120,Step=5,Default=100,Suffix="%",Callback=log("Scale")})
status:CreateButton({Title="Show FPS widget",Callback=showWidget})
status:CreateButton({Title="Compare slider styles",Callback=function() sliders:Select() end})
local preview=hud:CreateSection({Title="Image preview"})
preview:CreateImage({Image="rbxasset://textures/ui/GuiImagePlaceholder.png",Height=84})
preview:CreateLabel({Title="Replace Image with your own Roblox image ID."})
sliders=display:CreateTab({Title="Sliders"})
local levels=sliders:CreateSection({Title="Levels",Icon="Controls",Column=1})
local timing=sliders:CreateSection({Title="Timing",Icon="Display",Column=2})
levels:CreateSlider({Title="Classic",Style="Classic",Min=0,Max=100,Default=64,Suffix="%",Flag="levels.classic"})
levels:CreateSlider({Title="Fill",Style="Fill",Min=0,Max=100,Default=78,Suffix="%",Flag="levels.fill"})
levels:CreateSlider({Title="Center",Style="Center",Min=-12,Max=12,Default=-4,Suffix=" dB",Flag="levels.center"})
timing:CreateSlider({Title="Ticks",Style="Ticks",Min=0,Max=10,Default=4,Flag="timing.steps"})
timing:CreateSlider({Title="Minimal",Style="Minimal",Min=0,Max=1,Step=.05,Default=.65,Suffix=" s",Flag="timing.delay"})
rangeSlider=timing:CreateRangeSlider({Title="Range",Min=0,Max=2,Step=.05,Default={.35,1.5},Suffix=" s",
	Flag="timing.range",Tooltip="Drag either handle or type a start and end time."})
local samples=sliders:CreateSection({Title="Try a preset",FullWidth=true,Style="Flat"})
samples:CreateButton({Title="Soft transition",Callback=function()
	window:SetValues({["levels.classic"]=47,["levels.fill"]=55,["levels.center"]=3,["timing.steps"]=7,
		["timing.delay"]=.4,["timing.range"]={.2,1.8}})
end})
samples:CreateButton({Title="Reset sliders",Callback=function() sliders:Reset() end})
for _,name in {"Camera","Lighting","Effects"} do
	local tab=display:CreateTab({Title=name})
	tab:CreateSection({Title=name}):CreateSlider({Title="Intensity",Min=0,Max=1,Step=.05,Default=.5,Callback=log(name)})
	tab:CreateSection({Title="Preferences"}):CreateToggle({Title="Enabled",Default=true,Callback=log(name)})
end
local audio=window:CreatePage({Title="Audio",Group="Game",Icon="Audio"}):CreateTab({Title="Mixer"})
audio:CreateSection({Title="Volume"}):CreateSlider({Title="Master",Min=0,Max=100,Default=80,Suffix="%",Callback=log("Volume")})
audio:CreateSection({Title="Output"}):CreateToggle({Title="Mute",Callback=log("Mute")})
local controls=window:CreatePage({Title="Controls",Group="Game",Icon="Controls"}):CreateTab({Title="Input"})
controls:CreateSection({Title="Keyboard"}):CreateKeybind({Title="Toggle health",Default=Enum.KeyCode.H,Callback=log("Key"),
	OnPressed=function() health:Set(not health:Get()) end})
controls:CreateSection({Title="Touch"}):CreateButton({Title="Toggle health",Callback=function() health:Set(not health:Get()) end})
local shortcuts=controls:CreateSection({Title="Manage shortcuts",FullWidth=true,Style="Flat"})
shortcuts:CreateButton({Title="Keybind manager",Callback=function() window:OpenKeybinds() end})
shortcuts:CreateAccordion({Title="Keyboard and touch",Content={
	"Use Ctrl + K to find an action, then press Enter to run it.",
	"Right-click or hold a control to see its available actions."}})
local modes=controls:CreateSection({Title="Shortcut modes",FullWidth=true})
for _,entry in {{"Hold",Enum.KeyCode.J},{"Toggle",Enum.KeyCode.K},{"Always",Enum.KeyCode.L}} do
	local mode=entry[1]
	local badge=modes:CreateBadge({Title=mode,Text=if mode=="Always" then "On" else "Off"})
	modes:CreateKeybind({Title=mode.." shortcut",Mode=mode,Default=entry[2],
		Callback=function(active) badge:SetText(if active then "On" else "Off") end})
end
local interface=window:CreatePage({Title="Interface",Group="System",GroupIcon="Layers",Icon="Layers"})
local style=interface:CreateTab({Title="Appearance"})
local icons=interface:CreateTab({Title="Icons"})
local names=VeltaraUI.GetIcons()
local mid=math.ceil(#names/2)
for col=1,2 do
	local first,last=(col-1)*mid+1,math.min(col*mid,#names)
	local gallery=icons:CreateSection({Title=names[first].." – "..names[last],Icon="Layers",Column=col,Style="Flat"})
	for i=first,last do
		gallery:CreateLabel({Title=names[i],Icon=names[i]})
	end
end
local theme=style:CreateSection({Title="Theme"})
theme:CreateColorPicker({Title="Accent",Default=window.Accent,Tooltip="Drag to preview a color or paste a HEX value. Press Apply to confirm.",
	Callback=function(color) window:SetAccent(color) end})
theme:CreateDropdown({Title="Gem size",Items={"Small","Medium","Large"},Callback=function(size) window:SetGemSize(size) end})
theme:CreateButton({Title="Show FPS widget",Callback=showWidget})
local presets=style:CreateSection({Title="Presets",Icon="Layers",Column=2,Style="Subtle"})
presets:CreateParagraph({Title="Choose a startup profile or restore a backup."})
presets:CreateButton({Title="Manage presets",Callback=function() window:OpenConfigs() end})
local info=style:CreateSection({Title="Component API"})
local note=info:CreateParagraph({Title="Controls can be updated with Set, read with Get, or hidden with SetVisible."})
info:CreateToggle({Title="Show hint",Default=true,Callback=function(v) note:SetVisible(v) end})
local playground=interface:CreateTab({Title="Playground"})
local editor=playground:CreateSection({Title="Preview settings",Icon="Controls"})
local result=playground:CreateSection({Title="Live preview",Icon="Display",Style="Subtle"})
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
local messages=playground:CreateSection({Title="Notification styles",FullWidth=true,Style="Flat"})
local kind=messages:CreateSegmented({Title="Type",Items={"Info","Success","Warning","Error"},Save=false})
messages:CreateButton({Title="Preview toast",Callback=function()
	if notifications:Get() then
		window:Notify({Title=kind:Get(),Type=kind:Get(),Message="Example notification",Duration=3})
	else
		window:Dialog({Title="Notifications off",Description="Enable Notifications on the dashboard to preview toasts."})
	end
end})
local library=interface:CreateTab({Title="Library"})
local choices=library:CreateSection({Title="Capture settings",Icon="Display",Column=1})
local advanced=choices:CreateCheckbox({Title="Custom frame limit",Default=true,Flag="capture.custom"})
local limit=choices:CreateNumberStepper({Title="Frame limit",Min=20,Max=120,Step=5,Default=60,Suffix=" FPS",Flag="capture.limit"})
limit:VisibleWhen(advanced,true)
choices:CreateRadioGroup({Title="Resolution",Items={"720p","1080p","1440p"},Default="1080p",Flag="capture.resolution"})
local layers=choices:CreateMultiDropdown({Title="Layers",MaxSelection=2,SelectedFirst=true,Default={"World"},Flag="capture.layers",Items={
	{Title="World",Group="Scene",Icon="Layers"},{Title="Lighting",Group="Scene",Icon="Star"},
	{Title="HUD",Group="Overlay",Icon="Display"},{Title="Chat",Group="Overlay",Disabled=true,Description="Disabled in preview"}}})
local output=library:CreateSection({Title="Preview",Icon="Controls",Column=2,Style="Subtle"})
local ready=output:CreateStatus({Title="State",Text="Ready",Type="Success"})
output:CreateSparkline({Title="Sample frame rate",Values={46,51,56,48,58,61,61,49,50,58,60,59,62,60}})
local loading=output:CreateSpinner({Title="Preparing preview",Visible=false})
local run
run=output:CreateButton({Title="Run preview",Callback=function()
	if #layers:Get()==0 then layers:SetError("Select a layer to preview.") return end
	run:SetDisabled(true)
	ready:Set("Preparing")
	loading:SetVisible(true)
	task.delay(1.2,function()
		if window.Dead or run.Destroyed then return end
		loading:SetVisible(false)
		ready:Set("Complete")
		run:SetDisabled(false)
	end)
end})
layers:OnChanged(function() layers:SetError(nil) end)
output:CreateInlineAlert({Title="Demo only",Type="Info",Description="No video is recorded."})
local records=library:CreateSection({Title="Sample sessions",FullWidth=true,Icon="Layers"})
records:CreateDataTable({Columns={"Scene","Length","FPS"},Rows={{"Dawn","00:18",58},{"Noon","00:42",60},{"Sunset","01:05",54}}})
local history=library:CreateSection({Title="Activity",Style="Flat",Column=1})
history:CreateTimeline({Items={{Title="Preset loaded",Time="09:40"},{Title="Preview ready",Time="09:41"}}})
local exports=library:CreateSection({Title="Exports",Style="Flat",Column=2})
exports:CreateEmptyState({Title="No files yet",Description="Previews stay in this window."})
exports:CreateCopyButton({Title="Copy gallery ID",Text="PrismGallery"})
local access=window:CreatePage({Title="Access",Group="System",Icon="Check"}):CreateTab({Title="Text"})
access:CreateSection({Title="Long labels"}):CreateToggle({Title="Tampilkan pemberitahuan ketika hadiah musiman sudah tersedia",Description="Contoh teks panjang yang membungkus mengikuti lebar layar.",Callback=log("Long label")})
access:CreateSection({Title="Navigation"}):CreateButton({Title="Back to Winter",Callback=function() winter:Select() end})
home:Select()
