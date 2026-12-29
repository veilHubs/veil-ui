# Veil UI - Phase 4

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
│       ├── Common.lua
│       ├── Dropdown.lua
│       ├── Slider.lua
│       ├── TextBox.lua
│       ├── Text.lua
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
```

## Controles

- **RightShift**: mostrar / ocultar ventana
