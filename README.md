# Veil UI

Veil UI is a Roblox Luau interface library distributed as one standalone file. The repository keeps its source modules under `src/`; the generated `veil.lua` contains the complete library and does not use Roblox `ModuleScript` instances or `script.Parent` imports.

## Quick start

```lua
local Veil = loadstring(game:HttpGet("https://raw.githubusercontent.com/veilHubs/veil-ui/main/veil.lua"))()
local win = Veil:CreateWindow({ Title = "Veil Hub" })

local tab = win:AddTab({ Name = "Main", Icon = "house" })
local group = tab:AddGroupbox({ Name = "Settings", Side = "Left" })

group:AddToggle("Enabled", { Text = "Enabled", Default = false })
group:AddSlider("Distance", { Text = "Distance", Min = 5, Max = 50, Default = 18 })
group:AddDropdown("Method", {
    Text = "Method",
    Values = { "Above", "Behind", "Below" },
    Default = "Above",
})
group:AddKeybind("Fly", { Text = "Fly", Default = Enum.KeyCode.G, Mode = "Toggle" })
group:AddColorPicker("ESPColor", {
    Text = "ESP color",
    Default = Color3.fromRGB(200, 242, 90),
})

win:Notify({ Title = "Veil UI", Content = "Loaded", Type = "success" })
```

Run the loadstring from a client environment that supports `loadstring` and `game:HttpGet`. In Roblox Studio, use the source modules or place `veil.lua` in a ModuleScript and require it; Roblox Studio does not provide executor filesystem APIs.

## API

`Veil:CreateWindow(config)` returns a window supporting `AddSection`, `AddTab`, `AddSearch`, `Notify`, `ShowLoader`, `SetTheme`, `SetVisible`, `SetMinimized`, `SetKeybindListVisible`, `SaveConfig`, `LoadConfig`, and `Destroy`.

Tabs support `AddGroupbox` and `AddTabbox`. Groupboxes support `AddButton`, `AddToggle`, `AddSlider`, `AddLabel`, `AddParagraph`, `AddDropdown`, `AddTextBox`, `AddKeybind`, `AddColorPicker`, `AddProgress`, `AddDependency`, `AddStat`, `AddImage`, `AddBanner`, and `AddViewport`. Controls expose their existing `Get`, `Set`, and `OnChanged` methods where applicable.

The optional keybind list can be enabled with `win:SetKeybindListVisible(true)`. Keybind modes are `Toggle`, `Hold`, and `Always`; callbacks receive a boolean active state. The search bar filters elements in the active tab. Themes included are `Veil`, `Ember`, `Ocean`, and `Sakura`.

## Config persistence

Config persistence is optional and uses executor filesystem functions. It saves only control values as JSON in `VeilUI/configs/<name>.json`; config names may contain letters, numbers, underscores, and hyphens.

```lua
win:SaveConfig("default")
win:LoadConfig("default")
```

Load a config after constructing the UI or before it: values for controls created later are applied when those controls register. Colors and enum keybinds are encoded and restored as their original Roblox types.

## Icon assets

Built-in glyph icons need no files. To use a downloaded PNG, register a URL explicitly; the library downloads it once to `VeilUI/icons/` and loads it through `getcustomasset`.

```lua
Veil.Icons.Register({
    custom = { Image = "https://example.com/icon.png" },
})
```

Icon caching requires the executor's `writefile`, `isfile`, `isfolder`, `makefolder`, `getcustomasset`, and HTTP functions. No library Lua code is written to the executor filesystem.

## Updating the bundle

`veil.lua` is the distributable. When source files in `src/` change, regenerate the bundled file before publishing so the raw GitHub loadstring stays current.
