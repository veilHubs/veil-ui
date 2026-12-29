-- Elements/TextBox.lua · Veil UI · Fase 4
-- Campo de texto con placeholder, focus stroke acento, Numeric opcional

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local TextBox = {}
TextBox.__index = TextBox

function TextBox.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, TextBox)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "TextBox"
	self.Placeholder = config.Placeholder or ""
	self.Numeric = config.Numeric == true
	self.ClearOnFocus = config.ClearOnFocus == true
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self.Value = config.Default or ""

	local root = Util.Create("Frame", {
		Name = "TextBox",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	self.Root = root

	local label = Util.Create("TextLabel", {
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		FontFace = Paint.Font.Regular,
		TextSize = 11.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Text,
		Parent = root,
	})
	Theme:Bind(label, "TextColor3", "Muted")

	self.Box = Util.Create("TextBox", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 30),
		BorderSizePixel = 0,
		ClearTextOnFocus = self.ClearOnFocus,
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		PlaceholderText = self.Placeholder,
		Text = self.Value,
		Parent = root,
	}, {
		Common.Corner(6),
		Util.Create("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
	})
	Theme:Bind(self.Box, "BackgroundColor3", "Element")
	Theme:Bind(self.Box, "TextColor3", "Text")
	Theme:Bind(self.Box, "PlaceholderColor3", "Dim")
	self.Stroke = Common.Stroke(self.Box, "Stroke")

	self.Box.Focused:Connect(function()
		self.Stroke.Color = Paint.C("Accent")
	end)

	self.Box.FocusLost:Connect(function(enter)
		self.Stroke.Color = Paint.C("Stroke")
		local val = self.Box.Text
		if self.Numeric then
			val = tonumber(val) or self.Value
			self.Box.Text = tostring(val)
		end
		self.Value = val
		self:_notify()
		if config.Finished and enter then
			-- finished callback already covered by OnChanged / Callback
		end
	end)

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self.Stroke.Color = self.Box:IsFocused() and Paint.C("Accent") or Paint.C("Stroke")
		end
	end)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function TextBox:_notify()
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

function TextBox:Set(value)
	self.Value = value
	self.Box.Text = tostring(value)
	self:_notify()
end

function TextBox:Get()
	return self.Value
end

function TextBox:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function TextBox:SetVisible(v)
	self.Root.Visible = v
end

return TextBox
