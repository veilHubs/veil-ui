-- Elements/Text.lua · Veil UI · Fase 3
-- Label y Paragraph

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local Text = {}

-- Label
local Label = {}
Label.__index = Label

function Text.Label(groupbox, text)
	local lbl = Util.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = text or "",
	})
	Theme:Bind(lbl, "TextColor3", "Muted")
	return setmetatable({ Root = lbl, Text = text or "" }, Label)
end

function Label:Set(text)
	self.Text = text
	self.Root.Text = text
end

function Label:SetVisible(v)
	self.Root.Visible = v
end

-- Paragraph
local Paragraph = {}
Paragraph.__index = Paragraph

function Text.Paragraph(groupbox, config)
	config = config or {}
	local root = Util.Create("Frame", {
		Name = "Paragraph",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
	}, {
		Common.Corner(6),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 9),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
		Util.Create("UIListLayout", {
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	Theme:Bind(root, "BackgroundColor3", "Element")
	Common.Stroke(root, "Stroke")

	local title = Util.Create("TextLabel", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = Paint.Font.SemiBold,
		TextSize = 12.5,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = config.Title or "",
		Parent = root,
	})
	Theme:Bind(title, "TextColor3", "Text")

	local body = Util.Create("TextLabel", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Regular,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = config.Content or "",
		Parent = root,
	})
	Theme:Bind(body, "TextColor3", "Muted")

	return setmetatable({ Root = root, Title = title, Body = body }, Paragraph)
end

function Paragraph:Set(content)
	self.Body.Text = content
end

function Paragraph:SetTitle(title)
	self.Title.Text = title
end

function Paragraph:SetVisible(v)
	self.Root.Visible = v
end

return Text
