-- Tab.lua · Veil UI
-- Botón de sidebar + página de contenido (1 o 2 columnas)

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Paint = require(script.Parent.Paint)
local Icons = require(script.Parent.Icons)
local Groupbox = require(script.Parent.Groupbox)
local Tabbox = require(script.Parent.Tabbox)

local Tab = {}
Tab.__index = Tab

local function corner(r)
	return Util.Create("UICorner", { CornerRadius = UDim.new(0, r) })
end

function Tab.new(window, config)
	config = config or {}
	local self = setmetatable({}, Tab)
	self.Window = window
	self.Name = config.Name or "Tab"
	self.Description = config.Description or ""
	self.FullWidth = config.FullWidth == true
	self.Elements = 0
	self.Selected = false
	self._hover = false
	self._order = 0

	local btn = Util.Create("TextButton", {
		Name = "Tab_" .. self.Name,
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = window:_nextOrder(),
		Parent = window.TabList,
	})
	self.Button = btn

	local hoverFill = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = btn,
	}, { corner(6) })
	Theme:Bind(hoverFill, "BackgroundColor3", "Element")

	local selFill = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = btn,
	}, {
		corner(6),
		Util.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.82),
				NumberSequenceKeypoint.new(0.85, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
	Theme:Bind(selFill, "BackgroundColor3", "Accent")

	local indicator = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -8, 0.5, 0),
		Size = UDim2.fromOffset(3, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = btn,
	}, { corner(2) })
	Theme:Bind(indicator, "BackgroundColor3", "Accent")

	local tile = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.97,
		BorderSizePixel = 0,
		Parent = btn,
	}, { corner(6) })
	local tileStroke = Util.Create("UIStroke", { Thickness = 1, Parent = tile })
	Theme:Bind(tileStroke, "Color", "Stroke")
	local tileFill = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = tile,
	}, { corner(6) })
	Theme:Bind(tileFill, "BackgroundColor3", "Accent")

	local icoN, colN, trN = Icons.Create(tile, config.Icon, self.Name, 14)
	Theme:Bind(icoN, colN, "Muted")
	local icoS, colS, trS = Icons.Create(tile, config.Icon, self.Name, 14)
	Theme:Bind(icoS, colS, "AccentInk")
	icoS.ZIndex = 2

	local badgeWidth = 0
	if config.Badge then
		local badge = Util.Create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(0, 14),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Mono,
			TextSize = 9,
			Text = config.Badge,
			Parent = btn,
		}, {
			corner(3),
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }),
		})
		Theme:Bind(badge, "TextColor3", "Accent")
		local bStroke = Util.Create("UIStroke", { Thickness = 1, Transparency = 0.65, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = badge })
		Theme:Bind(bStroke, "Color", "Accent")
		badgeWidth = 40
	end

	local label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -50 - badgeWidth, 1, 0),
		FontFace = Paint.Font.Medium,
		TextSize = 13,
		Text = self.Name,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = btn,
	})

	function self:_paint(animate)
		local on = self.Selected
		local hv = self._hover and not on
		Paint.Set(hoverFill, { BackgroundTransparency = hv and 0 or 1 }, animate)
		Paint.Set(selFill, { BackgroundTransparency = on and 0 or 1 }, animate)
		Paint.Set(indicator, { BackgroundTransparency = on and 0 or 1 }, animate)
		Paint.Set(tileFill, { BackgroundTransparency = on and 0 or 1 }, animate)
		Paint.Set(icoN, { [trN] = on and 1 or 0 }, animate)
		Paint.Set(icoS, { [trS] = on and 0 or 1 }, animate)
		Paint.Set(label, { TextColor3 = (on or hv) and Paint.C("Text") or Paint.C("Muted") }, animate)
		tileStroke.Transparency = on and 1 or 0
	end
	self:_paint(false)
	Paint.OnTheme(function()
		if btn.Parent then self:_paint(false) end
	end)

	btn.MouseEnter:Connect(function()
		self._hover = true
		self:_paint(true)
	end)
	btn.MouseLeave:Connect(function()
		self._hover = false
		self:_paint(true)
	end)
	btn.Activated:Connect(function()
		window:SelectTab(self)
	end)

	self.Page = Util.Create("CanvasGroup", {
		Name = "Page_" .. self.Name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
		Parent = window.Pages,
	})
	self.Scroll = Util.Create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		Parent = self.Page,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
	})
	Theme:Bind(self.Scroll, "ScrollBarImageColor3", "Stroke2")

	local function column(name, pos, size)
		return Util.Create("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Position = pos,
			Size = size,
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = self.Scroll,
		}, {
			Util.Create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
	end

	if self.FullWidth then
		self.Left = column("Full", UDim2.new(), UDim2.new(1, 0, 0, 0))
		self.Right = self.Left
	else
		self.Left = column("Left", UDim2.new(), UDim2.new(0.5, -6, 0, 0))
		self.Right = column("Right", UDim2.new(0.5, 6, 0, 0), UDim2.new(0.5, -6, 0, 0))
	end

	return self
end

function Tab:_nextOrder()
	self._order += 1
	return self._order
end

function Tab:_column(side)
	if side == "Right" then return self.Right end
	return self.Left
end

function Tab:_countElement(n)
	self.Elements += (n or 1)
	if self.Window.ActiveTab == self then
		self.Window:UpdateCount()
	end
end

function Tab:AddGroupbox(config)
	config = config or {}
	return Groupbox.new(self, self:_column(config.Side), config)
end

function Tab:AddTabbox(config)
	config = config or {}
	return Tabbox.new(self, self:_column(config.Side), config)
end

function Tab:SetSelected(on)
	self.Selected = on
	self:_paint(true)
	if on then
		self.Page.Visible = true
		self.Page.GroupTransparency = 1
		Util.Tween(self.Page, { GroupTransparency = 0 }, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	else
		self.Page.Visible = false
		self.Page.GroupTransparency = 1
	end
end

return Tab
