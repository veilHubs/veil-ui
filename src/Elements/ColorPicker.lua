-- Elements/ColorPicker.lua · Veil UI · Fase 4
-- Swatch + SV box + Hue slider + Hex. Devuelve Color3.

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local function rgbToHex(c)
	return string.format("#%02X%02X%02X",
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5))
end

local function hexToRgb(hex)
	hex = hex:gsub("#", "")
	if #hex ~= 6 then return nil end
	local r = tonumber(hex:sub(1, 2), 16)
	local g = tonumber(hex:sub(3, 4), 16)
	local b = tonumber(hex:sub(5, 6), 16)
	if not (r and g and b) then return nil end
	return Color3.fromRGB(r, g, b)
end

function ColorPicker.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, ColorPicker)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Color"
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self._open = false
	self.Value = config.Default or Color3.fromRGB(200, 242, 90)

	local root = Util.Create("Frame", {
		Name = "ColorPicker",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	self.Root = root

	local row = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Parent = root,
	})

	local label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -40, 1, 0),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Text,
		Parent = row,
	})
	Theme:Bind(label, "TextColor3", "Text")

	self.Swatch = Util.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(30, 18),
		AutoButtonColor = false,
		Text = "",
		Parent = row,
	}, { Common.Corner(4) })
	self.Swatch.BackgroundColor3 = self.Value
	Common.Stroke(self.Swatch, "Stroke")

	self.Swatch.Activated:Connect(function()
		self:SetOpen(not self._open)
	end)

	-- Picker panel
	self.Panel = Util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = root,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
		Util.Create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }),
	})

	-- SV box (simplified visual)
	self.SV = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 110),
		BorderSizePixel = 0,
		Parent = self.Panel,
	}, { Common.Corner(6) })
	Common.Stroke(self.SV, "Stroke")

	-- Hue bar
	self.Hue = Util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 10),
		BorderSizePixel = 0,
		Parent = self.Panel,
	}, { Common.Corner(5) })
	local hueGrad = Util.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
		}),
		Parent = self.Hue,
	})

	-- Hex
	self.HexBox = Util.Create("TextBox", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 26),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		FontFace = Paint.Font.Mono,
		TextSize = 11,
		Text = rgbToHex(self.Value),
		Parent = self.Panel,
	}, {
		Common.Corner(4),
		Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})
	Theme:Bind(self.HexBox, "BackgroundColor3", "Element")
	Theme:Bind(self.HexBox, "TextColor3", "Text")
	Common.Stroke(self.HexBox, "Stroke")

	self.HexBox.FocusLost:Connect(function()
		local c = hexToRgb(self.HexBox.Text)
		if c then
			self:Set(c)
		else
			self.HexBox.Text = rgbToHex(self.Value)
		end
	end)

	self:_refresh()

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_refresh()
		end
	end)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end

	return self
end

function ColorPicker:_refresh()
	self.Swatch.BackgroundColor3 = self.Value
	self.HexBox.Text = rgbToHex(self.Value)
	-- Simple SV fill approximation
	self.SV.BackgroundColor3 = self.Value
end

function ColorPicker:SetOpen(open)
	self._open = open
	self.Panel.Visible = open
end

function ColorPicker:Set(color)
	if typeof(color) ~= "Color3" then return end
	self.Value = color
	self:_refresh()
	self:_notify()
end

function ColorPicker:_notify()
	local w = self._window
	if self.Flag then
		w.Flags = w.Flags or {}
		w.Flags[self.Flag] = self.Value
	end
	if self.Callback then
		task.spawn(self.Callback, self.Value)
	end
	for _, fn in ipairs(self._handlers) do
		task.spawn(fn, self.Value)
	end
end

function ColorPicker:Get()
	return self.Value
end

function ColorPicker:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function ColorPicker:SetVisible(v)
	self.Root.Visible = v
end

return ColorPicker
