-- example.lua
-- Veil UI v1.2 - Phase 1 Example
-- Pega esto en un LocalScript en Roblox Studio

local Theme = require(script.Parent.Theme)
local Window = require(script.Parent.Window)

local win = Window.new({
	Title = "Veil Hub",
	SubTitle = "Blox Fruits · Premium",
	Size = UDim2.fromOffset(760, 500),
	ToggleKey = Enum.KeyCode.RightShift,
	Theme = "Veil",
})

print("Veil UI Phase 1 loaded. Press RightShift to toggle.")
