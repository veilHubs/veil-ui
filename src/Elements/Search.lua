-- Elements/Search.lua · Veil UI · Fase 5
-- Barra de búsqueda por texto para los elementos del tab activo.

local UserInputService = game:GetService("UserInputService")
local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)
local Common = require(script.Parent.Common)

local Search = {}
Search.__index = Search

function Search.new(window, config)
	config = config or {}
	local self = setmetatable({}, Search)
	self.Window = window
	self.Query = ""

	local parent = window.TopBar or window.ContentHeader
	if not parent then return self end

	local bar = Util.Create("Frame", {
		Name = "SearchBar",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -78, 0.5, 0),
		Size = UDim2.fromOffset(190, 28),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = parent,
	}, { Common.Corner(6) })
	Theme:Bind(bar, "BackgroundColor3", "Element")
	self.Stroke = Common.Stroke(bar, "Stroke")
	self.Root = bar

	local iconHolder = Util.Create("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromOffset(8, 7),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = bar,
	})
	local icon, iconColorProperty = Icons.Create(iconHolder, "search", "?", 14)
	icon.ZIndex = 5
	Theme:Bind(icon, iconColorProperty, "Dim")

	self.Input = Util.Create("TextBox", {
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -62, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = Paint.Font.Regular,
		TextSize = 12,
		PlaceholderText = config.Placeholder or "Buscar...",
		Text = "",
		ZIndex = 4,
		Parent = bar,
	})
	Theme:Bind(self.Input, "TextColor3", "Text")
	Theme:Bind(self.Input, "PlaceholderColor3", "Dim")

	local shortcut = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(28, 16),
		BackgroundTransparency = 0.7,
		FontFace = Paint.Font.Mono,
		TextSize = 9,
		Text = "Ctrl K",
		ZIndex = 4,
		Parent = bar,
	}, { Common.Corner(3) })
	Theme:Bind(shortcut, "TextColor3", "Dim")
	Theme:Bind(shortcut, "BackgroundColor3", "Stroke")

	self.Input:GetPropertyChangedSignal("Text"):Connect(function()
		self.Query = string.lower(self.Input.Text)
		self:_filter()
	end)

	self.Input.Focused:Connect(function()
		self.Stroke.Color = Paint.C("Accent")
	end)
	self.Input.FocusLost:Connect(function()
		self.Stroke.Color = Paint.C("Stroke")
	end)

	if config.Shortcut ~= false then
		window:Track(UserInputService.InputBegan:Connect(function(input, processed)
			if processed or input.KeyCode ~= Enum.KeyCode.K then return end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
				self.Input:CaptureFocus()
			end
		end))
	end

	window:Track(Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self.Stroke.Color = self.Input:IsFocused() and Paint.C("Accent") or Paint.C("Stroke")
		end
	end))

	return self
end

function Search:_filter()
	local tab = self.Window.ActiveTab
	if not tab or not tab.Scroll then return end

	local query = self.Query
	local function check(gui)
		if not gui:IsA("GuiObject") then return end
		local attribute = gui:GetAttribute("VeilSearch")
		if attribute then
			gui.Visible = query == "" or string.find(string.lower(attribute), query, 1, true) ~= nil
		end
		for _, child in ipairs(gui:GetChildren()) do
			check(child)
		end
	end

	for _, column in ipairs({ tab.Left, tab.Right }) do
		if column then
			for _, child in ipairs(column:GetChildren()) do
				check(child)
			end
		end
	end
end

function Search:Set(text)
	self.Input.Text = text or ""
end

function Search:Clear()
	self:Set("")
end

function Search.Attach(Window)
	function Window:AddSearch(config)
		local search = Search.new(self, config)
		self._searches = self._searches or {}
		table.insert(self._searches, search)

		if not self._searchSelectHooked then
			self._searchSelectHooked = true
			local selectTab = self.SelectTab
			self.SelectTab = function(window, ...)
				selectTab(window, ...)
				for _, existing in ipairs(window._searches) do
					existing:_filter()
				end
			end
		end

		return search
	end
end

return Search
