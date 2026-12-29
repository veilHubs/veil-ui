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
	local k = Keybind.new(self, flag, config)
	self:_Add(k.Root, k.Text)
	return k
end

function Groupbox:AddColorPicker(flag, config)
	local c = ColorPicker.new(self, flag, config)
	self:_Add(c.Root, c.Text)
	return c
end

function Groupbox:AddProgress(config)
	local p = Progress.new(self, config)
	self:_Add(p.Root, p.Text)
	return p
end

function Groupbox:AddDependency(parentToggle, buildFn)
	local d = Dependency.new(self, parentToggle, buildFn)
	self:_Add(d.Root, nil, false)
	return d
end

function Groupbox:AddStat(config)
	local s = Stat.new(self, config)
	self:_Add(s.Root, s.Label)
	return s
end

return Groupbox
