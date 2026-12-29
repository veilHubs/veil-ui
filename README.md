# Veil UI - Phase 3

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
│       ├── Slider.lua
│       ├── Text.lua
│       └── Toggle.lua
└── example.lua
```

## Cómo probar en Studio

1. Crea una carpeta `src` en ReplicatedStorage y copia dentro los módulos de `src/`, incluyendo la subcarpeta `Elements/`.
2. Pon `example.lua` como LocalScript junto a la carpeta `src`.
3. El ejemplo carga `src/Theme`, `src/Window`, `src/WindowTabs` y `src/Elements/Attach`; `Attach` extiende `Groupbox` con los controles.

## Controles

- **RightShift**: mostrar / ocultar ventana
