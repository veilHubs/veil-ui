-- Elements/Stat.lua · Veil UI
-- Tarjeta: etiqueta + ícono, valor grande, unidad y 14 barras.
-- Si Live no es false, cada segundo actualiza la gráfica y llama Sample.

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)
local Common = require(script.Parent.Common)

local Stat = {}
Stat.__index = Stat

local BARS = 14

function Stat.new(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Stat)

	self.Label = config.Label or "Stat"
	self.Value = tonumber(config.Value) or 0
	self.Unit = config.Unit or ""
	self.Sample = config.Sample
	self.Live = config.Live ~= false
	self._alive = true

	local root = Util.Create("Frame", {
		Name = "Stat",
		Size = UDim2.new(1, 0, 0, 68),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, { Common.Corner(8) })
	self.Root = root
	Theme:Bind(root, "BackgroundColor3", "Element")
	Common.Stroke(root, "Stroke")

	Util.Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(25, 26, 31), Color3.fromRGB(21, 22, 26)),
		Parent = root,
	})

	local padding = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = root,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
	})

	local labelRow = Util.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundTransparency = 1,
		Parent = padding,
	})

	local holder = Util.Create("Frame", {
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		Parent = labelRow,
	})
	local icon, iconProperty = Icons.Create(holder, config.Icon or "activity", self.Label, 11)
	Theme:Bind(icon, iconProperty, "Dim")

	local label = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -16, 1, 0),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 9.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(self.Label),
		Parent = labelRow,
	})
	Theme:Bind(label, "TextColor3", "Dim")

	local valueRow = Util.Create("Frame", {
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Parent = padding,
	})

	self.ValueLabel = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		FontFace = Paint.Font.Bold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(self.Value),
		Parent = valueRow,
	})
	Theme:Bind(self.ValueLabel, "TextColor3", "Text")

	self.UnitLabel = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(0, 6),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 12),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 10,
		Text = self.Unit,
		Parent = valueRow,
	})
	Theme:Bind(self.UnitLabel, "TextColor3", "Dim")

	self.Spark = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Parent = padding,
	}, {
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 2),
		}),
	})

	self.Samples = {}
	local history = config.History
	for i = 1, BARS do
		local value = history and tonumber(history[i]) or (self.Value * (0.55 + math.random() * 0.45))
		self.Samples[i] = value
		local bar = Util.Create("Frame", {
			Size = UDim2.fromOffset(4, 4),
			BorderSizePixel = 0,
			Parent = self.Spark,
		}, { Common.Corner(1) })
		if i == BARS then
			Theme:Bind(bar, "BackgroundColor3", "Accent")
		else
			Theme:Bind(bar, "BackgroundColor3", "Stroke2")
		end
	end

	self:_layoutValue()
	self:_paintBars()

	self.Spark:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if self._alive then
			self:_paintBars()
		end
	end)

	root.Destroying:Connect(function()
		self._alive = false
	end)

	if self.Live then
		task.spawn(function()
			while self._alive and self.Root.Parent do
				task.wait(1)
				if not self._alive or not self.Root.Parent then break end
				if self.Sample then
					local sampled = tonumber(self.Sample())
					if sampled then
						self.Value = sampled
					end
				end
				table.remove(self.Samples, 1)
				table.insert(self.Samples, self.Value)
				self:_layoutValue()
				self:_paintBars()
			end
		end)
	end

	return self
end

function Stat:_layoutValue()
	self.ValueLabel.Text = tostring(self.Value)
	self.UnitLabel.Text = self.Unit
	local width = self.ValueLabel.TextBounds.X
	if width < 1 then
		width = #tostring(self.Value) * 10
	end
	self.UnitLabel.Position = UDim2.fromOffset(width + 4, 6)
end

function Stat:_paintBars()
	local maxValue = 0
	for _, value in ipairs(self.Samples) do
		if value > maxValue then
			maxValue = value
		end
	end
	if maxValue <= 0 then
		maxValue = 1
	end

	local bars = {}
	for _, child in ipairs(self.Spark:GetChildren()) do
		if child:IsA("Frame") then
			table.insert(bars, child)
		end
	end

	local width = self.Spark.AbsoluteSize.X
	if width < 8 then
		width = 140
	end
	local gap = 2
	local barWidth = math.max(2, math.floor((width - gap * (BARS - 1)) / BARS))
	for i, bar in ipairs(bars) do
		local value = self.Samples[i] or 0
		local height = math.max(2, (value / maxValue) * 14)
		bar.Size = UDim2.fromOffset(barWidth, height)
	end
end

function Stat:Set(value, history)
	self.Value = tonumber(value) or self.Value
	if history then
		self.Samples = {}
		for i = 1, BARS do
			self.Samples[i] = tonumber(history[i]) or self.Value
		end
	else
		table.remove(self.Samples, 1)
		table.insert(self.Samples, self.Value)
	end
	self:_layoutValue()
	self:_paintBars()
end

function Stat:Get()
	return self.Value
end

function Stat:SetVisible(visible)
	self.Root.Visible = visible
end

return Stat
