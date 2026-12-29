-- Groupbox.lua · Veil UI
-- Shell, header, body y _Add base para todos los elementos

local TextService = game:GetService("TextService")
local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Paint = require(script.Parent.Paint)
local Icons = require(script.Parent.Icons)

local Groupbox = {}
Groupbox.__index = Groupbox

function Groupbox._shell(parent, order)
	local frame = Util.Create("Frame", {
		Name = "Groupbox",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = order,
		Parent = parent,
	}, {
		Util.Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Util.Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 214, 214)),
		}),
	})
	Theme:Bind(frame, "BackgroundColor3", "Groupbox")

	local stroke = Util.Create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = frame,
	})
	Theme:Bind(stroke, "Color", "Stroke")

	local header = Util.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Parent = frame,
	})
	local line = Util.Create("Frame", {
		Name = "Line",
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BorderSizePixel = 0,
		Parent = header,
	})
	Theme:Bind(line, "BackgroundColor3", "Stroke")
	return frame, header
end

function Groupbox._title(header, text, icon)
	local x = 11
	if icon and Icons.Get(icon) then
		local holder = Util.Create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(14, 14),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 11, 0.5, 0),
			Parent = header,
		})
		local obj, colorProp = Icons.Create(holder, icon, text, 14)
		Theme:Bind(obj, colorProp, "Muted")
		x = 32
	end
	local label = Util.Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(1, -x - 11, 1, 0),
		FontFace = Paint.Font.SemiBold,
		TextSize = 13,
		Text = text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	Theme:Bind(label, "TextColor3", "Text")
	return label
end

function Groupbox._body(parent, top)
	return Util.Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = parent,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 11),
			PaddingLeft = UDim.new(0, 11),
			PaddingRight = UDim.new(0, 11),
		}),
		Util.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
end

function Groupbox._wrap(tab, body, frame)
	return setmetatable({ Tab = tab, Body = body, Frame = frame, _order = 0 }, Groupbox)
end

function Groupbox.new(tab, column, config)
	config = config or {}
	local frame, header = Groupbox._shell(column, tab:_nextOrder())
	Groupbox._title(header, config.Name or "Groupbox", config.Icon)
	local body = Groupbox._body(frame, 34)
	local g = Groupbox._wrap(tab, body, frame)
	g.Name = config.Name
	return g
end

function Groupbox:_Add(gui, searchText, countIt)
	self._order += 1
	gui.LayoutOrder = self._order
	if searchText then
		gui:SetAttribute("VeilSearch", searchText)
	end
	gui.Parent = self.Body
	if countIt ~= false then
		self.Tab:_countElement(1)
	end
	return gui
end

function Groupbox:AddDivider(text)
	local hasText = text ~= nil and text ~= ""
	local holder = Util.Create("Frame", {
		Name = "Divider",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, hasText and 14 or 5),
	})
	local function line(anchorX, posX, size)
		local l = Util.Create("Frame", {
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(anchorX, 0.5),
			Position = UDim2.new(posX, 0, 0.5, 0),
			Size = size,
			Parent = holder,
		})
		Theme:Bind(l, "BackgroundColor3", "Stroke")
		return l
	end
	if hasText then
		local upper = string.upper(text)
		local w = TextService:GetTextSize(upper, 10, Enum.Font.RobotoMono, Vector2.new(1000, 20)).X + 4
		local lbl = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, w, 1, 0),
			FontFace = Paint.Font.Mono,
			TextSize = 10,
			Text = upper,
			Parent = holder,
		})
		Theme:Bind(lbl, "TextColor3", "Dim")
		line(0, 0, UDim2.new(0.5, -(w / 2 + 8), 0, 1))
		line(1, 1, UDim2.new(0.5, -(w / 2 + 8), 0, 1))
	else
		line(0, 0, UDim2.new(1, 0, 0, 1))
	end
	return self:_Add(holder, nil, false)
end

function Groupbox:SetVisible(visible)
	self.Frame.Visible = visible
end

return Groupbox
