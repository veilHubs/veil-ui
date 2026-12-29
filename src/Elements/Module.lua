-- Elements/Module.lua · Veil UI · Fase 5
-- Tarjeta de módulo con toggle y ajustes expandibles.

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)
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

local Module = {}
Module.__index = Module

function Module.new(tab, flag, config)
	config = config or {}
	local self = setmetatable({}, Module)
	local window = tab.Window

	self.Flag = flag
	self.Title = config.Title or flag or "Module"
	self.Description = config.Description or ""
	self.Icon = config.Icon
	self.Value = config.Default == true
	self.Callback = config.Callback
	self._handlers = {}
	self._expanded = false
	self._window = window
	self.Tab = tab
	self._settingsOrder = 0

	local root = Util.Create("Frame", {
		Name = "Module_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, {
		Common.Corner(8),
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	Theme:Bind(root, "BackgroundColor3", "Groupbox")
	self.Stroke = Common.Stroke(root, "Stroke")
	self.Root = root

	local header = Util.Create("TextButton", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	})

	local tile = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BorderSizePixel = 0,
		Parent = header,
	}, { Common.Corner(6) })
	self.Tile = tile
	self.TileStroke = Common.Stroke(tile, "Stroke")
	if self.Icon and Icons.Get(self.Icon) then
		local icon, colorProperty = Icons.Create(tile, self.Icon, self.Title, 16)
		self.IconObj = icon
		self.IconProp = colorProperty
	else
		local fallback = Util.Create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = string.upper(string.sub(self.Title, 1, 1)),
			FontFace = Paint.Font.Bold,
			TextSize = 14,
			Parent = tile,
		})
		Theme:Bind(fallback, "TextColor3", "Muted")
	end

	local textBlock = Util.Create("Frame", {
		Position = UDim2.fromOffset(50, 6),
		Size = UDim2.new(1, -110, 1, -12),
		BackgroundTransparency = 1,
		Parent = header,
	})
	local title = Util.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.SemiBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Title,
		Parent = textBlock,
	})
	Theme:Bind(title, "TextColor3", "Text")
	if self.Description ~= "" then
		local description = Util.Create("TextLabel", {
			Position = UDim2.fromOffset(0, 16),
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Regular,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = self.Description,
			Parent = textBlock,
		})
		Theme:Bind(description, "TextColor3", "Dim")
	end

	self.Gear = Util.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -42, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "⚙",
		FontFace = Paint.Font.Regular,
		TextSize = 14,
		Parent = header,
	})
	Theme:Bind(self.Gear, "TextColor3", "Muted")
	if not config.Settings then
		self.Gear.Visible = false
	end

	self.Track = Util.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(28, 16),
		BorderSizePixel = 0,
		Parent = header,
	}, { Common.Corner(8) })
	self.Knob = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		Parent = self.Track,
	}, { Common.Corner(6) })

	self.Body = Util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = root,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		Util.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	header.Activated:Connect(function()
		self:Set(not self.Value)
	end)
	self.Gear.Activated:Connect(function()
		self:ToggleExpand()
	end)

	self:_apply(false)
	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_apply(false)
		end
	end)

	if config.Settings then
		local function add(element)
			self._settingsOrder += 1
			element.Root.LayoutOrder = self._settingsOrder
			element.Root.Parent = self.Body
			return element
		end

		local proxy = {
			AddButton = function(_, cfg)
				return add(Button.new({ Tab = tab }, cfg))
			end,
			AddToggle = function(_, childFlag, cfg)
				return add(Toggle.new({ Tab = tab }, childFlag, cfg))
			end,
			AddSlider = function(_, childFlag, cfg)
				return add(Slider.new({ Tab = tab }, childFlag, cfg))
			end,
			AddDropdown = function(_, childFlag, cfg)
				return add(Dropdown.new({ Tab = tab }, childFlag, cfg))
			end,
			AddTextBox = function(_, childFlag, cfg)
				return add(TextBox.new({ Tab = tab }, childFlag, cfg))
			end,
			AddKeybind = function(_, childFlag, cfg)
				return add(Keybind.new({ Tab = tab }, childFlag, cfg))
			end,
			AddColorPicker = function(_, childFlag, cfg)
				return add(ColorPicker.new({ Tab = tab }, childFlag, cfg))
			end,
			AddProgress = function(_, cfg)
				return add(Progress.new({ Tab = tab }, cfg))
			end,
			AddLabel = function(_, text)
				return add(Text.Label({ Tab = tab }, text))
			end,
			AddParagraph = function(_, cfg)
				return add(Text.Paragraph({ Tab = tab }, cfg))
			end,
		}
		config.Settings(proxy)
	end

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function Module:_apply(animate)
	local on = self.Value
	local accent = Paint.C("Accent")
	Paint.Set(self.Track, {
		BackgroundColor3 = on and accent or Paint.C("Pressed"),
	}, animate)
	Paint.Set(self.Knob, {
		Position = UDim2.new(0, on and 14 or 2, 0.5, 0),
		BackgroundColor3 = on and Paint.C("AccentInk") or Paint.C("Muted"),
	}, animate)
	Paint.Set(self.Tile, {
		BackgroundColor3 = on and accent or Paint.C("Element"),
		BackgroundTransparency = on and 0.85 or 0,
	}, animate)
	Paint.Set(self.TileStroke, {
		Color = on and accent or Paint.C("Stroke"),
		Transparency = on and 0.5 or 0,
	}, animate)
	if self.IconObj then
		Paint.Set(self.IconObj, {
			[self.IconProp] = on and accent or Paint.C("Muted"),
		}, animate)
	end
	Paint.Set(self.Stroke, {
		Color = on and accent or Paint.C("Stroke"),
		Transparency = on and 0.4 or 0,
	}, animate)
end

function Module:Set(value)
	value = value == true
	if value == self.Value then return end
	self.Value = value
	self:_apply(true)

	local window = self._window
	if self.Flag then
		window.Flags = window.Flags or {}
		window.Flags[self.Flag] = value
	end
	if self.Callback then
		task.spawn(self.Callback, value)
	end
	for _, handler in ipairs(self._handlers) do
		task.spawn(handler, value)
	end
end

function Module:ToggleExpand()
	self._expanded = not self._expanded
	self.Body.Visible = self._expanded
	Util.Tween(self.Gear, {
		Rotation = self._expanded and 90 or 0,
	})
end

function Module:Get()
	return self.Value
end

function Module:OnChanged(handler)
	table.insert(self._handlers, handler)
end

function Module:SetVisible(visible)
	self.Root.Visible = visible
end

return Module
