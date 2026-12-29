# Veil UI - Phase 3

Librería UI para Roblox (Luau).

## Estructura

```
veil-ui/
├── src/
│   ├── Theme.lua
│   ├── Util.lua
│   ├── Window.lua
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

1. Crea una carpeta `VeilUI` en ReplicatedStorage o en el LocalScript.
2. Dentro pon los archivos de `src/` como ModuleScripts.
3. El `example.lua` va como LocalScript y debe estar junto a `Theme`, `Window`, `WindowTabs` y `Elements`.
4. `WindowTabs`, `Groupbox`, `Paint` e `Icons` también son necesarios, pero aún no están incluidos en este repositorio.

## Controles

- **RightShift**: mostrar / ocultar ventana
