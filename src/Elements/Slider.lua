-- Elements/Slider.lua · Veil UI · Fase 3
-- Track 4px, thumb 12 con halo, burbuja al drag/hover, caja de valor editable

local UserInputService = game:GetService("UserInputService")
local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local Slider = {}
Slider.__index = Slider

local function round(v, decimals)
	local m = 10 ^ decimals
	return math.floor(v * m + 0.5) / m
end

function Slider.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, Slider)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Slider"
	self.Min = config.Min or 0
	self.Max = config.Max or 100
	if self.Max <= self.Min then self.Max = self.Min + 1 end
	self.Suffix = config.Suffix or ""
	self.Decimals = config.Rounding or 0
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self._drag = false
	self._hover = false
	self._editing = false

	local root = Util.Create("Frame", {
		Name = "Slider",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
	})
	self.Root = root

	local label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -60, 0, 20),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = self.Text,
		Parent = root,
	})
	Theme:Bind(label, "TextColor3", "Text")

	-- Caja de valor
	self.Box = Util.Create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(46, 18),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		FontFace = Paint.Font.Mono,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "",
		Parent = root,
	}, {
		Common.Corner(4),
		Util.Create("UIPadding", {
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
		}),
	})
	Theme:Bind(self.Box, "BackgroundColor3", "Element")
	Theme:Bind(self.Box, "TextColor3", "Text")
	self.BoxStroke = Common.Stroke(self.Box, "Stroke")

	self.Box.Focused:Connect(function()
		self._editing = true
		self.BoxStroke.Color = Paint.C("Accent")
		self.Box.Text = tostring(self.Value)
	end)

	self.Box.FocusLost:Connect(function()
		self._editing = false
		self.BoxStroke.Color = Paint.C("Stroke")
		self:Set(tonumber(string.match(self.Box.Text, "[-%d%.]+")) or self.Value)
	end)

	-- Hit area + track
	self.Hit = Util.Create("TextButton", {
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	})

	self.Track = Util.Create("Frame", {
		Position = UDim2.fromOffset(0, 25),
		Size = UDim2.new(1, 0, 0, 4),
		BorderSizePixel = 0,
		Parent = root,
	}, { Common.Corner(2) })
	Theme:Bind(self.Track, "BackgroundColor3", "Pressed")

	self.Grad = Util.Create("UIGradient", { Rotation = 0 })
	self.Fill = Util.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		Parent = self.Track,
	}, { Common.Corner(2), self.Grad })

	-- Tick marks
	for _, p in ipairs({ 0, 0.25, 0.5, 0.75, 1 }) do
		local tk = Util.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(p, 0, 0, 33),
			Size = UDim2.fromOffset(1, 4),
			BorderSizePixel = 0,
			Parent = root,
		})
		Theme:Bind(tk, "BackgroundColor3", "Stroke2")
	end

	-- Thumb
	self.Thumb = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0, 27),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = root,
	}, { Common.Corner(6) })
	Common.Stroke(self.Thumb, "Groupbox", 2)

	-- Bubble
	self.Bubble = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0, 0, 0, 18),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		FontFace = Paint.Font.Mono,
		TextSize = 10.5,
		Visible = false,
		ZIndex = 5,
		Parent = root,
	}, {
		Common.Corner(4),
		Util.Create("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		}),
	})
	Theme:Bind(self.Bubble, "TextColor3", "AccentInk")

	-- Input
	local function setFromX(x)
		local rel = math.clamp((x - root.AbsolutePosition.X) / root.AbsoluteSize.X, 0, 1)
		self:Set(self.Min + rel * (self.Max - self.Min))
	end

	self.Hit.MouseEnter:Connect(function()
		self._hover = true
		self.Bubble.Visible = true
	end)

	self.Hit.MouseLeave:Connect(function()
		self._hover = false
		if not self._drag then
			self.Bubble.Visible = false
		end
	end)

	self.Hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self._drag = true
			self.Bubble.Visible = true
			setFromX(input.Position.X)
		end
	end)

	local moveConn = UserInputService.InputChanged:Connect(function(input)
		if self._drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)

	local endConn = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self._drag = false
			self.Bubble.Visible = self._hover
		end
	end)

	root.Destroying:Connect(function()
		moveConn:Disconnect()
		endConn:Disconnect()
	end)

	self.Value = config.Default or config.Value or self.Min
	self:_paint()
	self:Set(self.Value)

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_paint()
		end
	end)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function Slider:_paint()
	local accent = Paint.C("Accent")
	self.Grad.Color = ColorSequence.new(accent:Lerp(Color3.new(0, 0, 0), 0.25), accent)
	self.Bubble.BackgroundColor3 = accent
end

function Slider:_refresh()
	local p = (self.Value - self.Min) / (self.Max - self.Min)
	self.Fill.Size = UDim2.new(p, 0, 1, 0)
	self.Thumb.Position = UDim2.new(p, 0, 0, 27)
	self.Bubble.Position = UDim2.new(p, 0, 0, 18)
	local txt = string.format("%." .. tostring(self.Decimals) .. "f", self.Value) .. self.Suffix
	self.Bubble.Text = " " .. txt .. " "
	if not self._editing then
		self.Box.Text = txt
	end
end

function Slider:Set(v)
	v = tonumber(v) or self.Min
	v = math.clamp(round(v, self.Decimals), self.Min, self.Max)
	local changed = v ~= self.Value
	self.Value = v
	self:_refresh()
	if changed then
		local w = self._window
		if self.Flag then
			w.Flags = w.Flags or {}
			w.Flags[self.Flag] = v
		end
		if self.Callback then
			task.spawn(self.Callback, v)
		end
		for _, fn in ipairs(self._handlers) do
			task.spawn(fn, v)
		end
	end
end

function Slider:Get()
	return self.Value
end

function Slider:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function Slider:SetVisible(v)
	self.Root.Visible = v
end

return Slider
