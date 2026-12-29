-- Keybind List · optional overlay for active window bindings

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Paint = require(script.Parent.Paint)
local Icons = require(script.Parent.Icons)
local Common = require(script.Parent.Elements.Common)

local KeybindList = {}

local function keyName(keyCode)
	if not keyCode or keyCode == Enum.KeyCode.Unknown then
		return "None"
	end
	local names = {
		[Enum.KeyCode.MouseButton1] = "MB1",
		[Enum.KeyCode.MouseButton2] = "MB2",
		[Enum.KeyCode.MouseButton3] = "MB3",
		[Enum.KeyCode.LeftControl] = "LCtrl",
		[Enum.KeyCode.RightControl] = "RCtrl",
		[Enum.KeyCode.LeftShift] = "LShift",
		[Enum.KeyCode.RightShift] = "RShift",
		[Enum.KeyCode.LeftAlt] = "LAlt",
		[Enum.KeyCode.RightAlt] = "RAlt",
	}
	return names[keyCode] or keyCode.Name
end

function KeybindList.Attach(Window)
	function Window:_ensureKeybindList()
		if self._keybindList then return self._keybindList end

		local root = Util.Create("Frame", {
			Name = "KeybindList",
			Parent = self.ScreenGui,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -18, 0, 62),
			Size = UDim2.fromOffset(200, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme:Get("Window"),
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			ZIndex = 20,
		}, {
			Common.Corner(8),
			Common.Stroke(nil, "Stroke"),
			Util.Create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0),
			}),
		})
		Theme:Bind(root, "BackgroundColor3", "Window")
		self._keybindList = root
		self._keybindRows = {}
		self._keybindListThemeDisconnect = Paint.OnTheme(function()
			if root.Parent then self:_refreshKeybindList() end
		end)

		local header = Util.Create("Frame", {
			Name = "Header",
			Parent = root,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			ZIndex = 21,
		})
		local iconHolder = Util.Create("Frame", {
			Parent = header,
			Position = UDim2.fromOffset(10, 9),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			ZIndex = 22,
		})
		local icon, colorProperty = Icons.Create(iconHolder, "keyboard", "K", 14)
		Theme:Bind(icon, colorProperty, "Accent")
		local title = Util.Create("TextLabel", {
			Parent = header,
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -40, 1, 0),
			BackgroundTransparency = 1,
			FontFace = Paint.Font.SemiBold,
			Text = "Keybinds",
			TextColor3 = Theme:Get("Text"),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 22,
		})
		Theme:Bind(title, "TextColor3", "Text")
		local headerLine = Util.Create("Frame", {
			Parent = header,
			Position = UDim2.new(0, 0, 1, -1),
			Size = UDim2.new(1, 0, 0, 1),
			BorderSizePixel = 0,
			ZIndex = 22,
		})
		Theme:Bind(headerLine, "BackgroundColor3", "Stroke")

		self._keybindRowsContainer = Util.Create("Frame", {
			Name = "Rows",
			Parent = root,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 21,
		}, {
			Util.Create("UIPadding", {
				PaddingTop = UDim.new(0, 3),
				PaddingBottom = UDim.new(0, 3),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			Util.Create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0),
			}),
		})

		self:Track(Util.MakeDraggable(root, header))
		self:_refreshKeybindList()
		return root
	end

	function Window:_refreshKeybindList()
		if not self._keybindRowsContainer then return end
		local visibleOrder = 0
		for _, keybind in ipairs(self._keybinds) do
			local row = self._keybindRows[keybind]
			if not row then
				row = Util.Create("Frame", {
					Name = "KeybindRow",
					Parent = self._keybindRowsContainer,
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					ZIndex = 22,
				})
				local label = Util.Create("TextLabel", {
					Name = "Name",
					Parent = row,
					Size = UDim2.new(1, -6, 1, 0),
					BackgroundTransparency = 1,
					FontFace = Paint.Font.Regular,
					Text = keybind.Text,
					TextColor3 = Theme:Get("Dim"),
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 23,
				})
				Theme:Bind(label, "TextColor3", "Dim")
				local binding = Util.Create("TextLabel", {
					Name = "Binding",
					Parent = row,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					Size = UDim2.fromOffset(96, 26),
					BackgroundTransparency = 1,
					FontFace = Paint.Font.Mono,
					Text = "",
					TextColor3 = Theme:Get("Dim"),
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 23,
				})
				Theme:Bind(binding, "TextColor3", "Dim")
				self._keybindRows[keybind] = { Root = row, Name = label, Binding = binding }
			end
			row.Visible = keybind.Value ~= Enum.KeyCode.Unknown
			if row.Visible then
				visibleOrder += 1
				row.LayoutOrder = visibleOrder
				row.Name.Text = keybind.Text
				row.Binding.Text = string.format("[%s] %s", keyName(keybind.Value), keybind.Mode)
				row.Name.TextColor3 = Theme:Get(keybind.Active and "Text" or "Dim")
				row.Binding.TextColor3 = Theme:Get(keybind.Active and "Accent" or "Dim")
			end
		end
	end

	function Window:SetKeybindListVisible(visible)
		local root = self:_ensureKeybindList()
		root.Visible = visible == true
		self:_refreshKeybindList()
	end

	return Window
end

return KeybindList
