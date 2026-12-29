# Veil UI - Phase 5

Librería UI para Roblox (Luau).

## Estructura

```
veil-ui/
├── src/
│   ├── Groupbox.lua
│   ├── Icons.lua
│   ├── Paint.lua
│   ├── Tab.lua
│   ├── Tabbox.lua
│   ├── Theme.lua
│   ├── Util.lua
│   ├── Window.lua
│   ├── WindowTabs.lua
│   └── Elements/
│       ├── Attach.lua
│       ├── Button.lua
│       ├── ColorPicker.lua
│       ├── Common.lua
│       ├── Dependency.lua
│       ├── Dropdown.lua
│       ├── Keybind.lua
│       ├── Loader.lua
│       ├── Module.lua
│       ├── Notification.lua
│       ├── Progress.lua
│       ├── Search.lua
│       ├── Slider.lua
│       ├── Stat.lua
│       ├── Text.lua
│       ├── TextBox.lua
│       └── Toggle.lua
└── example.lua
```

## Cómo probar en Studio

1. Crea una carpeta `src` en ReplicatedStorage y copia dentro los módulos de `src/`, incluyendo la subcarpeta `Elements/`.
2. Pon `example.lua` como LocalScript junto a la carpeta `src`.
3. El ejemplo carga `src/Theme`, `src/Window`, `src/WindowTabs` y `src/Elements/Attach`; `Attach` extiende `Groupbox` con los controles.

## Dropdown y TextBox

```lua
grupo:AddDropdown("Metodo", {
    Text = "Método",
    Values = {"Arriba", "Detrás", "Abajo"},
    Default = "Arriba",
})

grupo:AddTextBox("ConfigName", {
    Text = "Nombre de config",
    Placeholder = "farm-nocturno",
})

grupo:AddKeybind("Fly", {
    Text = "Fly",
    Default = Enum.KeyCode.G,
    Mode = "Toggle",
})

grupo:AddColorPicker("ESPColor", {
    Text = "Color ESP",
    Default = Color3.fromRGB(200, 242, 90),
})
```

Keybind lets users assign a keyboard or mouse button; Escape clears the binding. Its `Mode` option is not wired to an activation callback yet. ColorPicker includes a swatch, hue bar and editable hex value; its saturation/value area is currently visual only.

## Búsqueda, dependencias, progreso, estadísticas, notificaciones y loader

```lua
local Search = require(src.Elements.Search)
Search.Attach(Window)
win:AddSearch({ Placeholder = "Buscar en este tab..." })

local farmToggle = grupo:AddToggle("AutoFarm", { Text = "Auto Farm", Default = false })
grupo:AddDependency(farmToggle, function(dep)
    dep:AddSlider("Distancia", { Text = "Distancia", Min = 5, Max = 50, Default = 18, Suffix = " studs" })
    dep:AddDropdown("Metodo", { Text = "Método", Values = {"Arriba", "Detrás"}, Default = "Arriba" })
end)

grupo:AddProgress({ Text = "Nivel 1240 → 1241", Value = 64 })

local fps = grupo:AddStat({
    Label = "FPS",
    Value = 60,
    Unit = "",
    Icon = "gauge",
    History = { 40, 55, 48, 62, 58, 70, 65, 72 },
})
grupo:AddStat({ Label = "Ping", Value = 48, Unit = "ms", Icon = "wifi" })
fps:Set(72, { 45, 52, 60, 68, 72 })

local Notification = require(src.Elements.Notification)
Notification.Attach(Window)
win:Notify({ Title = "Actualización", Content = "Nuevo tab: Visuals", Type = "info", Duration = 4 })

local Loader = require(src.Elements.Loader)
Loader.Attach(Window)
win:ShowLoader({
    Steps = { "Executor", "Juego", "Config", "UI" },
    Duration = 2.4,
    OnFinish = function()
        print("Loader terminado")
    end,
})

local Module = require(src.Elements.Module)
local killAura = Module.new(mainTab, "KillAura", {
    Title = "Kill Aura",
    Description = "Golpea a todo enemigo en tu rango.",
    Icon = "zap",
    Default = false,
    Settings = function(m)
        m:AddSlider("Range", { Text = "Rango", Min = 5, Max = 40, Default = 15 })
        m:AddToggle("Players", { Text = "Incluir jugadores" })
    end,
    Callback = function(on) print("KillAura", on) end,
})
killAura.Root.Parent = mainTab.Left
```

## Controles

- **RightShift**: mostrar / ocultar ventana
