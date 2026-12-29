# VeltaraUI 3.0

A client-side Luau library for building settings panels in Roblox. Organize controls into sidebar pages, centered tabs, and collapsible sections. Two columns stack into one when the screen gets narrow. Minimize the panel to a draggable widget showing **Veltara** and live FPS.

[Try the Studio demo](dist/VeltaraDemo.rbxl) · [Download the module](dist/VeltaraUI.rbxm) · [Browse the full example](Example.client.luau) · [API reference](#control-reference)

## Getting started

**Explore the gallery.** Download [VeltaraDemo.rbxl](dist/VeltaraDemo.rbxl), open it in Roblox Studio, and press **Play**. Try **Display → Sliders** to compare the slider styles. Open **Interface → Library** for examples of tables, charts, and status indicators.

**Build in your own place.**

1. Download [VeltaraUI.rbxm](dist/VeltaraUI.rbxm). In Explorer, right-click **ReplicatedStorage** and choose **Insert from File**. The imported ModuleScript should be named `VeltaraUI`.
2. Create a **LocalScript** in **StarterPlayer → StarterPlayerScripts**.
3. Paste the example below and press **Play**. To run the full gallery instead, insert [VeltaraDemo.rbxm](dist/VeltaraDemo.rbxm) in StarterPlayerScripts and disable the example LocalScript.

### Build a display panel

The example starts with two sections. Turn off **Show HUD** to hide the scale slider. Switch to **Camera**, then return to **HUD** and use **Reset scale**. The Output window shows the values your game would receive.

```lua
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VeltaraUI"))

local window = UI:CreateWindow({
    Title = "Game settings",
    ConfigId = "VeltaraUI",
    AutoSave = false,
    ToggleKey = Enum.KeyCode.RightShift,
})

local display = window:CreatePage({Title = "Display", Icon = "Display"})
local hud = display:CreateTab({Title = "HUD"})
local camera = display:CreateTab({Title = "Camera"})

local layout = hud:CreateSection({Title = "Layout", Column = 1})
local preview = hud:CreateSection({Title = "Preview", Column = 2})

local visible = layout:CreateToggle({
    Title = "Show HUD",
    Flag = "hud.visible",
    Default = true,
    Callback = function(enabled)
        print("HUD visible", enabled)
    end,
})

local scale = layout:CreateSlider({
    Title = "HUD scale",
    Flag = "hud.scale",
    Min = 70, Max = 120, Step = 5,
    Default = 100, Suffix = "%",
    Callback = function(value)
        print("HUD scale", value)
    end,
})
scale:VisibleWhen(visible, true)

preview:CreateButton({
    Title = "Reset scale",
    Callback = function()
        scale:Reset()
        window:Notify({Title = "Scale reset", Message = "HUD scale is 100%.", Duration = 3})
    end,
})

camera:CreateSection({Title = "View"}):CreateDropdown({
    Title = "Camera mode",
    Items = {"Follow", "Fixed", "Orbit"},
    Default = "Follow",
    Flag = "camera.mode",
    Callback = function(mode)
        print("Camera mode", mode)
    end,
})
```

To connect the panel to your game, replace the print calls with your UI update functions. Use `visible:Get()` and `scale:Get()` to apply the initial values. The example runs without storage so each Play session starts with the same values.

### Load from GitHub

These snippets require a client runtime that provides both `game:HttpGet` and `loadstring`. In a Studio LocalScript, use the ModuleScript installation above. For a reproducible build, replace `main` in the URL with a reviewed commit SHA.

**Run the complete gallery** in one call.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/VeltaraHub/VeltaraUIv2/main/dist/VeltaraDemo.lua"))()
```

**Build your own panel** by replacing only the first line of the display example with this loader.

```lua
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/VeltaraHub/VeltaraUIv2/main/dist/VeltaraUI.lua"))()
```

## Layout and navigation

| Object | Purpose | Common operations |
| --- | --- | --- |
| Window | Owns the panel, settings, and profiles | `window:Minimize()`, `window:Restore()`, `window:Destroy()` |
| Page | Adds a sidebar destination | `display:Select()`, `display:SetBadge("New")` |
| Tab | Adds a centered tab within a page | `camera:Select()` |
| Section | Groups related controls | `layout:SetCollapsed(true)`, `layout:SetVisible(false)` |
| Control | Reads input or displays information | `scale:Get()`, `scale:Set(90)`, `scale:Reset()` |

- To add a second sidebar item, call `window:CreatePage({Title = "Audio", Group = "Settings"})` and create a tab on that page. Pages with the same `Group` should be created together.
- Set `Column = 1` or `Column = 2` to choose a side. Omit `Column` for automatic placement. Use `FullWidth = true` for a wide chart or table.
- Press **Ctrl + K** or open **Gear → General → Command palette** to find a control. Right-click a supported control or press and hold on touch to open its context menu.
- Drag the minimized widget to reposition it. Click or tap it to restore the panel. **Right Shift** is assigned by the example through `ToggleKey`.

### Collapsible sidebar groups

Give consecutive pages the same `Group` name to place them under one header. Set `GroupIcon` on the first page to choose the header icon. The default icon is `Layers`. A page without `Group` stays independent.

Add this example after the display panel in the same LocalScript.

```lua
local farm = window:CreatePage({
    Title = "Farm",
    Icon = "Star",
    Group = "The Forge",
    GroupIcon = "Layers",
})
farm:CreateTab("Mining"):CreateSection("Resources"):CreateToggle({
    Title = "Show resource markers",
    Flag = "forge.markers",
})

local inventory = window:CreatePage({Title = "Items", Group = "The Forge", Icon = "Bag"})
inventory:CreateTab("Overview"):CreateSection("Inventory"):CreateLabel({
    Title = "No items selected",
})
```

Click or tap **The Forge** to fold its pages. The chevron rotates to the right when closed and points down when open. Closing the group keeps the current page on screen. The **Instant** motion preset skips the animation.

| Action | Luau |
| --- | --- |
| Collapse the group | `window:SetGroupCollapsed("The Forge", true)` |
| Expand the group | `window:SetGroupCollapsed("The Forge", false)` |
| Read the current state | `window:IsGroupCollapsed("The Forge")` |

Groups start expanded. Search includes hidden pages, and navigating to a different page inside a closed group reveals it. The icon-only sidebar and narrow horizontal navigation keep all pages accessible.

**Remember groups across sessions.** Enable [saving preferences](#saving-preferences) and use a stable `ConfigId`. Group names identify the saved state, so keep them consistent. Named profiles and JSON exports include this state. The display tutorial uses `AutoSave = false` for a repeatable first run.

## Appearance and defaults

These settings apply to a fresh window. Pass options to `CreateWindow` to customize it. If automatic loading is enabled, saved preferences for the same `ConfigId` take precedence when they load.

| Setting | Default | Luau option |
| --- | --- | --- |
| Motion | Smooth | `AnimationPreset = "Smooth"` |
| Color scheme | Obsidian | `Theme = "Obsidian"` |
| Background blur | On | `Blur = true` |
| Density | Comfortable | `Density = "Comfortable"` |
| Slider style | Ticks | `SliderStyle = "Ticks"` |
| Corners | Soft | `CornerStyle = "Soft"` |
| Font | Source Sans | `Font = "SourceSans"` |
| When minimized | Widget | `MinimizeMode = "Widget"` |
| Snap to edge | Off | `GemSnap = false` |

Open the gear menu to adjust the current window. For a programmatic change, append these calls to the display example.

```lua
window:SetTheme("Prism")
window:SetDensity("Compact")
window:SetAnimationPreset("Snappy")
window:SetMinimizeMode("Gem")
window:SetGemSize("Small")
```

Motion presets are `Instant`, `Snappy`, `Smooth`, and `Relaxed`. Minimize modes are `Widget`, `Gem`, `Bar`, and `Logo`. The `GemSnap` option controls edge snapping for the minimized window, including the widget.

## Control reference

Call the following methods on a section. The [gallery source](Example.client.luau) includes complete options and callbacks.

| Use case | Methods |
| --- | --- |
| Actions and switches | `CreateButton`, `CreateToggle`, `CreateCheckbox`, `CreateCopyButton` |
| Numeric input | `CreateSlider`, `CreateRangeSlider`, `CreateNumberStepper` |
| Choices | `CreateDropdown`, `CreateMultiDropdown`, `CreateRadioGroup`, `CreateSegmented` |
| Text, shortcuts, and color | `CreateTextbox`, `CreateKeybind`, `CreateColorPicker` |
| Content | `CreateLabel`, `CreateParagraph`, `CreateDivider`, `CreateImage`, `CreateAccordion` |
| Feedback | `CreateBadge`, `CreateProgress`, `CreateStatus`, `CreateSpinner`, `CreateAlert`, `CreateEmptyState` |
| Data | `CreateDataTable`, `CreateTimeline`, `CreateSparkline` |

### Choose a slider

Use **Ticks** for discrete steps, **Fill** for levels, **Center** for signed adjustments, **Classic** for a visible handle, and **Minimal** for a thin track. A slider with its own `Style` keeps that style when the window preference changes.

Append this example to the display panel. The range callback receives a two-element table with the lower and upper bounds.

```lua
layout:CreateSlider({
    Title = "Exposure", Style = "Center",
    Min = -5, Max = 5, Step = 0.5, Default = 0,
    Flag = "display.exposure",
})

layout:CreateRangeSlider({
    Title = "Fade duration", Suffix = " s",
    Min = 0, Max = 2, Step = 0.05, Default = {0.35, 1.5},
    Flag = "display.fade",
    Callback = function(bounds)
        print(bounds[1], bounds[2])
    end,
})
```

### Add a searchable selector

```lua
preview:CreateMultiDropdown({
    Title = "Visible layers",
    Flag = "hud.layers",
    Items = {"Compass", "Map", "Health", "Objectives"},
    Default = {"Map", "Health"},
    Searchable = true,
    SelectedFirst = true,
    MaxSelection = 3,
    Callback = function(items)
        print(table.concat(items, ", "))
    end,
})
```

### Read and update controls

Give each saved control a unique, stable `Flag`. A flag lets you rename the visible title without changing how your code finds the value. Pass `true` as the second argument to `Set` or `SetValues` to skip callbacks.

```lua
local control = window:GetControl("hud.scale")
print(control:Get())
control:Set(95)
window:SetValues({["hud.visible"] = true, ["hud.scale"] = 100}, true)
```

Use `control:SetDisabled(true)` to prevent edits while retaining a visible value. Use `control:Destroy()` to remove it. Call `window:Destroy()` when your panel is no longer needed.

## Saving preferences

1. Set `AutoSave = true` in the display example. Keep `ConfigId = "VeltaraUI"` stable across sessions.
2. For your Roblox experience, insert [VeltaraPreferences.rbxm](dist/VeltaraPreferences.rbxm) into **ServerScriptService** once. The [server script](VeltaraPreferences.server.luau) accepts `VeltaraUI`, `VeltaraHub`, and `PrismGallery`. Add a unique entry to its `slots` table for each custom ID.
3. Register pages and controls before yielding. Open **Gear → General → Configs** to check storage status. Change a setting, leave, then rejoin to verify that it loads.

The library checks a supplied `ConfigStorage` adapter first, then the server integration, then local file support where available. Without persistent storage, preferences last for the session. Use `Save = false` for temporary controls. Textboxes require `Save = true` to persist.

### Named profiles

Autosave tracks the current state. A named profile is a snapshot. Save it again to update that snapshot. Run profile operations after storage initialization, for example from a button callback.

```lua
preview:CreateButton({
    Title = "Save as Everyday",
    Callback = function()
        local ok, reason = window:SaveConfig("Everyday")
        if not ok then
            warn(reason)
            return
        end
        window:Notify({Title = "Profile saved", Message = "Everyday", Duration = 3})
    end,
})
```

| Task | Call |
| --- | --- |
| List profiles | `window:ListConfigs()` |
| Apply a snapshot | `window:LoadConfig("Everyday")` |
| Start each session with a snapshot | `window:SetAutoLoad("Everyday")` |
| Resume the last active state | `window:SetAutoLoad(nil)` |
| Inspect saved versions | `window:GetConfigHistory("Everyday")` |
| Export or import JSON | `window:ExportConfig()`, `window:ImportConfig(json)` |

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| The window never opens | Run a LocalScript in Play mode and check that ReplicatedStorage contains a ModuleScript named exactly `VeltaraUI`. |
| The theme or widget differs from the defaults | Inspect the active profile and explicit window options. To preview fresh defaults without overwriting a profile, launch a separate test window with `AutoSave = false`. |
| A slider ignores the global style | Remove the per-control `Style` option so it inherits the window setting. |
| Preferences disappear after rejoining | Check `window:GetConfigStatus()` after initialization, the configured storage backend, and the server's allowed IDs. |
| Two panels appear | Run either the demo LocalScript or your own starter script. Check for duplicate copies in StarterPlayerScripts. |

## Project files

Edit the modules in [src](src) and the gallery in [Example.client.luau](Example.client.luau). The build scripts generate the bundled module, Studio models, and distribution files. Run these commands from the repository root with Lune installed.

```sh
lune run build
lune run build-web
lune run tests/Web
```

For Rojo, run `rojo serve default.project.json` after building. The [project mapping](default.project.json) includes the module and demo. Install the optional preferences server separately. The [Studio tests](tests) exercise layout, controls, motion, and persistence.
