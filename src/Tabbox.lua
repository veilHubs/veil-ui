-- Tabbox.lua · Veil UI
-- Groupbox con sub-tabs segmentados en el header

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Paint = require(script.Parent.Paint)
local Groupbox = require(script.Parent.Groupbox)

local Tabbox = {}
Tabbox.__index = Tabbox

function Tabbox.new(tab, column, config)
	config = config or {}
	local self = setmetatable({ Tab = tab, Tabs = {}, Active = nil }, Tabbox)
	local frame, header = Groupbox._shell(column, tab:_nextOrder())
	self.Frame = frame
	local title = Groupbox._title(header, config.Name or "Tabbox", config.Icon)
	title.Size = UDim2.new(0.45, 0, 1, 0)

	self.Seg = Util.Create("Frame", {
		Name = "Segmented",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		Parent = header,
	}, {
		Util.Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
		}),
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 2),
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	Theme:Bind(self.Seg, "BackgroundColor3", "Window")
	local stroke = Util.Create("UIStroke", { Thickness = 1, Parent = self.Seg })
	Theme:Bind(stroke, "Color", "Stroke")

	Paint.OnTheme(function()
		if not self.Frame.Parent then return end
		for _, e in ipairs(self.Tabs) do
			self:_paint(e, e.Name == self.Active, false, false)
		end
	end)
	return self
end

function Tabbox:_paint(e, on, hover, animate)
	Paint.Set(e.Button, {
		BackgroundTransparency = on and 0 or 1,
		TextColor3 = (on or hover) and Paint.C("Text") or Paint.C("Dim"),
	}, animate)
end

function Tabbox:AddTab(name)
	local btn = Util.Create("TextButton", {
		Name = name,
		AutoButtonColor = false,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 18),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Paint.Font.Medium,
		TextSize = 11,
		Text = name,
		LayoutOrder = #self.Tabs + 1,
		Parent = self.Seg,
	}, {
		Util.Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})
	Theme:Bind(btn, "BackgroundColor3", "Hover")

	local body = Groupbox._body(self.Frame, 34)
	body.Visible = false
	local g = Groupbox._wrap(self.Tab, body, self.Frame)
	g.Name = name

	local entry = { Name = name, Button = btn, Body = body, Groupbox = g }
	table.insert(self.Tabs, entry)

	btn.Activated:Connect(function() self:Select(name) end)
	btn.MouseEnter:Connect(function() self:_paint(entry, self.Active == name, true, true) end)
	btn.MouseLeave:Connect(function() self:_paint(entry, self.Active == name, false, true) end)

	if not self.Active then
		self:Select(name)
	else
		self:_paint(entry, false, false, false)
	end
	return g
end

function Tabbox:Select(name)
	self.Active = name
	for _, e in ipairs(self.Tabs) do
		local on = e.Name == name
		e.Body.Visible = on
		self:_paint(e, on, false, true)
	end
end

return Tabbox
