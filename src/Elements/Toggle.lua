-- Elements/Toggle.lua · Veil UI · Fase 3
-- Track 34×18, knob 12, icon tile que se tiñe al activar, tag, tooltip, hint

local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)
local Theme = require(script.Parent.Parent.Theme)
local Common = require(script.Parent.Common)

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, Toggle)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Toggle"
	self.Value = config.Default == true
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window

	local tag = config.Tag or (config.Risk and "risk") or nil
	local hasIcon = config.Icon and Icons.Get(config.Icon)
	local indent = hasIcon and 35 or 0

	local root = Util.Create("Frame", {
		Name = "Toggle",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	self.Root = root

	-- Fila clicable
	local row = Util.Create("TextButton", {
		Name = "Row",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	})
	row.Activated:Connect(function()
		self:Set(not self.Value)
	end)

	if hasIcon then
		self.Tile = Util.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BorderSizePixel = 0,
			Parent = row,
		}, { Common.Corner(6) })
		self.TileStroke = Common.Stroke(self.Tile, nil, 1)
		local ico, prop = Icons.Create(self.Tile, config.Icon, self.Text, 13)
		self.Icon = ico
		self.IconProp = prop
	end

	-- Bloque texto + tag + info
	local block = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, indent, 0.5, 0),
		Size = UDim2.new(1, -(indent + 44), 1, 0),
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local label = Util.Create("TextLabel", {
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		Text = self.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = block,
	})
	Theme:Bind(label, "TextColor3", "Text")

	if tag then
		local t = Common.Tag(tag, config.TagText)
		t.LayoutOrder = 2
		t.Parent = block
	end

	if config.Tooltip then
		local info = Common.Info(block, config.Tooltip, window.ScreenGui)
		info.LayoutOrder = 3
	end

	-- Switch
	self.Track = Util.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(34, 18),
		BorderSizePixel = 0,
		Parent = row,
	}, { Common.Corner(9) })

	self.Glow = Common.Stroke(self.Track, nil, 2)
	self.Knob = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		Parent = self.Track,
	}, { Common.Corner(6) })

	-- Hint
	if config.Hint then
		local wrap = Util.Create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Util.Create("UIPadding", {
				PaddingLeft = UDim.new(0, indent),
				PaddingRight = UDim.new(0, 44),
			}),
		})
		wrap.Parent = root
		local hint = Util.Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Regular,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = config.Hint,
			Parent = wrap,
		})
		Theme:Bind(hint, "TextColor3", "Dim")
	end

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_apply(false)
		end
	end)

	self:_apply(false)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function Toggle:_apply(animate)
	local on = self.Value
	local accent = Paint.C("Accent")

	Paint.Set(self.Track, {
		BackgroundColor3 = on and accent or Paint.C("Pressed"),
	}, animate)

	Paint.Set(self.Glow, {
		Color = accent,
		Transparency = on and 0.55 or 1,
	}, animate)

	Paint.Set(self.Knob, {
		Position = UDim2.new(0, on and 18 or 2, 0.5, 0),
		BackgroundColor3 = on and Paint.C("AccentInk") or Paint.C("Muted"),
	}, animate)

	if self.Tile then
		Paint.Set(self.Tile, {
			BackgroundColor3 = on and accent or Paint.C("Element"),
			BackgroundTransparency = on and 0.88 or 0,
		}, animate)
		Paint.Set(self.TileStroke, {
			Color = on and accent or Paint.C("Stroke"),
			Transparency = on and 0.6 or 0,
		}, animate)
		Paint.Set(self.Icon, {
			[self.IconProp] = on and accent or Paint.C("Muted"),
		}, animate)
	end
end

function Toggle:Set(v)
	v = v == true
	if v == self.Value then return end
	self.Value = v
	self:_apply(true)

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

function Toggle:Get()
	return self.Value
end

function Toggle:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function Toggle:SetVisible(v)
	self.Root.Visible = v
end

return Toggle
