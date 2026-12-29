-- Elements/Dependency.lua · Veil UI · Fase 5
-- Oculta los controles hijos hasta que su toggle padre esté activo.

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)
local Button = require(script.Parent.Button)
local Toggle = require(script.Parent.Toggle)
local Slider = require(script.Parent.Slider)
local Dropdown = require(script.Parent.Dropdown)
local TextBox = require(script.Parent.TextBox)
local Keybind = require(script.Parent.Keybind)
local ColorPicker = require(script.Parent.ColorPicker)
local Progress = require(script.Parent.Progress)
local Text = require(script.Parent.Text)

local Dependency = {}
Dependency.__index = Dependency

function Dependency.new(groupbox, parentToggle, buildFn)
	local self = setmetatable({}, Dependency)
	self.Groupbox = groupbox
	self.Parent = parentToggle
	self._children = {}

	local root = Util.Create("Frame", {
		Name = "Dependency",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
		}),
	})
	self.Root = root

	self.Notice = Util.Create("TextLabel", {
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "ACTIVA '" .. string.upper(parentToggle.Text or "TOGGLE") .. "' PARA VER OPCIONES",
		Parent = root,
	})
	Theme:Bind(self.Notice, "TextColor3", "Dim")

	self.Stroke = Common.Stroke(root, "Stroke2")
	self.Stroke.Transparency = 0.4

	local function add(element)
		local gui = element.Root
		gui.LayoutOrder = #self._children + 1
		gui.Parent = root
		table.insert(self._children, gui)
		return element
	end

	local proxy = setmetatable({
		_Add = function(_, gui)
			gui.LayoutOrder = #self._children + 1
			gui.Parent = root
			table.insert(self._children, gui)
			return gui
		end,
		AddButton = function(_, config)
			return add(Button.new(groupbox, config))
		end,
		AddToggle = function(_, flag, config)
			return add(Toggle.new(groupbox, flag, config))
		end,
		AddSlider = function(_, flag, config)
			return add(Slider.new(groupbox, flag, config))
		end,
		AddDropdown = function(_, flag, config)
			return add(Dropdown.new(groupbox, flag, config))
		end,
		AddTextBox = function(_, flag, config)
			return add(TextBox.new(groupbox, flag, config))
		end,
		AddKeybind = function(_, flag, config)
			return add(Keybind.new(groupbox, flag, config))
		end,
		AddColorPicker = function(_, flag, config)
			return add(ColorPicker.new(groupbox, flag, config))
		end,
		AddProgress = function(_, config)
			return add(Progress.new(groupbox, config))
		end,
		AddLabel = function(_, text)
			return add(Text.Label(groupbox, text))
		end,
		AddParagraph = function(_, config)
			return add(Text.Paragraph(groupbox, config))
		end,
	}, { __index = groupbox })

	if buildFn then
		buildFn(proxy)
	end

	local function setEnabled(enabled)
		self.Notice.Visible = not enabled
		for _, child in ipairs(self._children) do
			child.Visible = enabled
		end
	end

	parentToggle:OnChanged(setEnabled)
	setEnabled(parentToggle:Get() == true)

	return self
end

function Dependency:SetVisible(visible)
	self.Root.Visible = visible
end

return Dependency
