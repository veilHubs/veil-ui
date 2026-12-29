-- Elements/Dropdown.lua · Veil UI · Fase 4
-- Single / Multi. Buscador automático si hay >5 opciones.

local UserInputService = game:GetService("UserInputService")
local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)
local Common = require(script.Parent.Common)

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, Dropdown)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Dropdown"
	self.Multi = config.Multi == true
	self.Values = config.Values or config.Options or {}
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self._open = false
	self._search = ""

	-- Default value
	if self.Multi then
		self.Value = config.Default or {}
		if typeof(self.Value) ~= "table" then self.Value = {} end
	else
		self.Value = config.Default or (self.Values[1] and (typeof(self.Values[1]) == "table" and self.Values[1].v or self.Values[1])) or ""
	end

	local root = Util.Create("Frame", {
		Name = "Dropdown",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	self.Root = root

	-- Label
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

	-- Field (closed)
	self.Field = Util.Create("TextButton", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	}, { Common.Corner(6) })
	Theme:Bind(self.Field, "BackgroundColor3", "Element")
	self.FieldStroke = Common.Stroke(self.Field, "Stroke")

	self.ValueLabel = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -36, 1, 0),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
		Parent = self.Field,
	})
	Theme:Bind(self.ValueLabel, "TextColor3", "Text")

	local chevron = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Bold,
		TextSize = 12,
		Text = "▼",
		Parent = self.Field,
	})
	Theme:Bind(chevron, "TextColor3", "Muted")
	self.Chevron = chevron

	-- List container (hidden by default)
	self.List = Util.Create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = root,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
	})

	-- Search (only if many options)
	self.SearchBox = nil
	if #self.Values > 5 then
		self.SearchBox = Util.Create("TextBox", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 0,
			ClearTextOnFocus = false,
			FontFace = Paint.Font.Regular,
			TextSize = 11,
			PlaceholderText = "Buscar...",
			Text = "",
			Parent = self.List,
		}, {
			Common.Corner(4),
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
		})
		Theme:Bind(self.SearchBox, "BackgroundColor3", "Window")
		Theme:Bind(self.SearchBox, "TextColor3", "Text")
		self.SearchBox.FocusLost:Connect(function()
			self._search = string.lower(self.SearchBox.Text)
			self:_rebuildList()
		end)
		self.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			self._search = string.lower(self.SearchBox.Text)
			self:_rebuildList()
		end)
	end

	self:_rebuildList()
	self:_refreshValue()

	self.Field.Activated:Connect(function()
		self:ToggleOpen()
	end)

	-- Close on click outside (simple)
	UserInputService.InputBegan:Connect(function(input)
		if not self._open then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local abs = self.Root.AbsolutePosition
			local size = self.Root.AbsoluteSize
			local pos = input.Position
			if pos.X < abs.X or pos.X > abs.X + size.X or pos.Y < abs.Y or pos.Y > abs.Y + size.Y then
				self:SetOpen(false)
			end
		end
	end)

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_refreshValue()
		end
	end)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end

	return self
end

function Dropdown:_isSelected(val)
	if self.Multi then
		for _, v in ipairs(self.Value) do
			if v == val then return true end
		end
		return false
	end
	return self.Value == val
end

function Dropdown:_rebuildList()
	-- Clear old options (keep search if present)
	for _, child in ipairs(self.List:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local order = self.SearchBox and 2 or 1
	for i, raw in ipairs(self.Values) do
		local val = typeof(raw) == "table" and raw.v or raw
		local meta = typeof(raw) == "table" and raw.meta or nil
		local display = tostring(val)

		if self._search ~= "" and not string.find(string.lower(display), self._search, 1, true) then
			continue
		end

		local btn = Util.Create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			Parent = self.List,
		})
		order += 1

		local lbl = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -30, 1, 0),
			FontFace = Paint.Font.Regular,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = display,
			Parent = btn,
		})
		Theme:Bind(lbl, "TextColor3", "Text")

		if meta then
			local m = Util.Create("TextLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -28, 0.5, 0),
				Size = UDim2.fromOffset(60, 14),
				BackgroundTransparency = 1,
				FontFace = Paint.Font.Mono,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
				Text = meta,
				Parent = btn,
			})
			Theme:Bind(m, "TextColor3", "Dim")
		end

		local check = Util.Create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Bold,
			TextSize = 12,
			Text = self:_isSelected(val) and "✓" or "",
			Parent = btn,
		})
		Theme:Bind(check, "TextColor3", "Accent")

		btn.MouseEnter:Connect(function()
			btn.BackgroundTransparency = 0
			btn.BackgroundColor3 = Paint.C("Hover")
		end)
		btn.MouseLeave:Connect(function()
			btn.BackgroundTransparency = 1
		end)

		btn.Activated:Connect(function()
			self:_select(val)
		end)
	end
end

function Dropdown:_select(val)
	if self.Multi then
		local found = false
		local new = {}
		for _, v in ipairs(self.Value) do
			if v == val then
				found = true
			else
				table.insert(new, v)
			end
		end
		if not found then
			table.insert(new, val)
		end
		self.Value = new
	else
		self.Value = val
		self:SetOpen(false)
	end
	self:_refreshValue()
	self:_rebuildList()
	self:_notify()
end

function Dropdown:_refreshValue()
	if self.Multi then
		if #self.Value == 0 then
			self.ValueLabel.Text = "Ninguno"
		elseif #self.Value <= 2 then
			self.ValueLabel.Text = table.concat(self.Value, ", ")
		else
			self.ValueLabel.Text = #self.Value .. " seleccionados"
		end
	else
		self.ValueLabel.Text = tostring(self.Value)
	end
end

function Dropdown:_notify()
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

function Dropdown:SetOpen(open)
	self._open = open
	self.List.Visible = open
	self.FieldStroke.Color = open and Paint.C("Accent") or Paint.C("Stroke")
	self.Chevron.Rotation = open and 180 or 0
end

function Dropdown:ToggleOpen()
	self:SetOpen(not self._open)
end

function Dropdown:Set(value)
	self.Value = value
	self:_refreshValue()
	self:_rebuildList()
	self:_notify()
end

function Dropdown:Get()
	return self.Value
end

function Dropdown:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function Dropdown:SetVisible(v)
	self.Root.Visible = v
end

return Dropdown
