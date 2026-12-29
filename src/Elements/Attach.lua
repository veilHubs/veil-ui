-- Elements/Attach.lua · Veil UI · Fase 3
-- Extiende Groupbox con AddButton, AddToggle, AddSlider, AddLabel, AddParagraph
-- Requerir UNA sola vez desde example.lua

local Groupbox = require(script.Parent.Parent.Groupbox)
local Button = require(script.Parent.Button)
local Toggle = require(script.Parent.Toggle)
local Slider = require(script.Parent.Slider)
local Text = require(script.Parent.Text)
local Dropdown = require(script.Parent.Dropdown)
local TextBox = require(script.Parent.TextBox)
local Keybind = require(script.Parent.Keybind)
local ColorPicker = require(script.Parent.ColorPicker)
local Progress = require(script.Parent.Progress)
local Dependency = require(script.Parent.Dependency)
local Stat = require(script.Parent.Stat)
local Image = require(script.Parent.Image)
local Viewport = require(script.Parent.Viewport)

function Groupbox:AddButton(config)
	local b = Button.new(self, config)
	self:_Add(b.Root, b.Text)
	return b
end

function Groupbox:AddToggle(flag, config)
	local t = Toggle.new(self, flag, config)
	self:_Add(t.Root, t.Text)
	return t
end

function Groupbox:AddSlider(flag, config)
	local s = Slider.new(self, flag, config)
	self:_Add(s.Root, s.Text)
	return s
end

function Groupbox:AddLabel(text)
	local l = Text.Label(self, text)
	self:_Add(l.Root, text)
	return l
end

function Groupbox:AddParagraph(config)
	config = config or {}
	local p = Text.Paragraph(self, config)
	self:_Add(p.Root, config.Title)
	return p
end

function Groupbox:AddDropdown(flag, config)
	local d = Dropdown.new(self, flag, config)
	self:_Add(d.Root, d.Text)
	return d
end

function Groupbox:AddTextBox(flag, config)
	local t = TextBox.new(self, flag, config)
	self:_Add(t.Root, t.Text)
	return t
end

function Groupbox:AddKeybind(flag, config)
	local keybind = Keybind.new(self, flag, config)
	self:_Add(keybind.Root, keybind.Text)
	return keybind
end

function Groupbox:AddColorPicker(flag, config)
	local colorPicker = ColorPicker.new(self, flag, config)
	self:_Add(colorPicker.Root, colorPicker.Text)
	return colorPicker
end

function Groupbox:AddProgress(config)
	local progress = Progress.new(self, config)
	self:_Add(progress.Root, progress.Text)
	return progress
end

function Groupbox:AddDependency(parentToggle, buildFn)
	local dependency = Dependency.new(self, parentToggle, buildFn)
	self:_Add(dependency.Root, nil, false)
	return dependency
end

function Groupbox:AddStat(config)
	local stat = Stat.new(self, config)
	self:_Add(stat.Root, stat.Label)
	return stat
end

function Groupbox:AddImage(config)
	local image = Image.new(self, config)
	self:_Add(image.Root, config and config.Title)
	return image
end

function Groupbox:AddBanner(config)
	local banner = Image.Banner(self, config)
	self:_Add(banner.Root, config and config.Title)
	return banner
end

function Groupbox:AddViewport(config)
	local viewport = Viewport.new(self, config)
	self:_Add(viewport.Root, "Viewport")
	return viewport
end

return Groupbox
