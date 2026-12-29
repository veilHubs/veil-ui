-- Elements/Stat.lua · Veil UI · Fase 5
-- Tarjeta de estadística: valor grande, label y sparkline de barras.
-- Uso: grupo:AddStat({ Label = "FPS", Value = 60, Unit = "", Icon = "gauge" })

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)
local Common = require(script.Parent.Common)

local Stat = {}
Stat.__index = Stat

function Stat.new(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Stat)

	self.Label = config.Label or "Stat"
	self.Value = config.Value or 0
	self.Unit = config.Unit or ""
	self.Icon = config.Icon
	self.History = config.History or {}

	local root = Util.Create("Frame", {
		Name = "Stat",
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
	}, { Common.Corner(8) })
	Theme:Bind(root, "BackgroundColor3", "Element")
	Common.Stroke(root, "Stroke")
	self.Root = root

	-- Icon
	if self.Icon and Icons.Get(self.Icon) then
		local holder = Util.Create("Frame", {
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Parent = root,
		})
		local ico = Icons.Create(holder, self.Icon, self.Label, 16)
		Theme:Bind(ico, "ImageColor3", "Muted")
	end

	-- Label
	local label = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(self.Icon and 30 or 10, 8),
		Size = UDim2.new(1, -40, 0, 14),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 9.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(self.Label),
		Parent = root,
	})
	Theme:Bind(label, "TextColor3", "Dim")

	-- Value
	self.ValueLabel = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(10, 24),
		Size = UDim2.new(1, -20, 0, 22),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Bold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(self.Value) .. self.Unit,
		Parent = root,
	})
	Theme:Bind(self.ValueLabel, "TextColor3", "Text")

	-- Sparkline
	self.Spark = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -6),
		Size = UDim2.new(1, -20, 0, 14),
		BackgroundTransparency = 1,
		Parent = root,
	}, {
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 2),
		}),
	})

	self:_drawSpark()

	return self
end

function Stat:_drawSpark()
	for _, c in ipairs(self.Spark:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	local hist = self.History
	if #hist == 0 then
		hist = { 0.3, 0.5, 0.4, 0.7, 0.6, 0.8, 0.5, 0.9, 0.7, 1 }
	end
	local max = 1
	for _, v in ipairs(hist) do
		if v > max then max = v end
	end
	for i, v in ipairs(hist) do
		local h = math.max(2, (v / max) * 14)
		local bar = Util.Create("Frame", {
			Size = UDim2.fromOffset(3, h),
			BackgroundColor3 = (i == #hist) and Paint.C("Accent") or Paint.C("Muted"),
			BackgroundTransparency = (i == #hist) and 0 or 0.4,
			BorderSizePixel = 0,
			Parent = self.Spark,
		}, { Common.Corner(1) })
	end
end

function Stat:Set(value, history)
	self.Value = value
	self.ValueLabel.Text = tostring(value) .. self.Unit
	if history then
		self.History = history
		self:_drawSpark()
	end
end

function Stat:Get()
	return self.Value
end

function Stat:SetVisible(v)
	self.Root.Visible = v
end

return Stat
