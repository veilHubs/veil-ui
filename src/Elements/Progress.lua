-- Elements/Progress.lua · Veil UI · Fase 4
-- Barra de progreso con label y valor %. Tween 0.3s Linear.

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local Progress = {}
Progress.__index = Progress

function Progress.new(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Progress)

	self.Text = config.Text or "Progreso"
	self.Value = math.clamp(config.Value or 0, 0, 100)
	self.Live = config.Live == true

	local root = Util.Create("Frame", {
		Name = "Progress",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	self.Root = root

	local header = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 16),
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
		Parent = header,
	})
	Theme:Bind(label, "TextColor3", "Text")

	self.Percent = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(36, 16),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = math.floor(self.Value) .. "%",
		Parent = header,
	})
	Theme:Bind(self.Percent, "TextColor3", "Muted")

	local track = Util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 6),
		BorderSizePixel = 0,
		Parent = root,
	}, { Common.Corner(3) })
	Theme:Bind(track, "BackgroundColor3", "Pressed")

	self.Fill = Util.Create("Frame", {
		Size = UDim2.new(self.Value / 100, 0, 1, 0),
		BorderSizePixel = 0,
		Parent = track,
	}, { Common.Corner(3) })
	Theme:Bind(self.Fill, "BackgroundColor3", "Accent")

	return self
end

function Progress:Set(value)
	value = math.clamp(value or 0, 0, 100)
	self.Value = value
	self.Percent.Text = math.floor(value) .. "%"
	Util.Tween(self.Fill, { Size = UDim2.new(value / 100, 0, 1, 0) }, TweenInfo.new(0.3, Enum.EasingStyle.Linear))
end

function Progress:Get()
	return self.Value
end

function Progress:SetVisible(v)
	self.Root.Visible = v
end

return Progress
