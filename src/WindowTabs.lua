-- WindowTabs.lua · Veil UI
-- Extiende Window con AddSection, AddTab, SelectTab, UpdateCount
-- Uso: require(script.Parent.WindowTabs)(Window)  antes de Window.new

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Paint = require(script.Parent.Paint)
local Tab = require(script.Parent.Tab)

return function(Window)
	function Window:_initTabs()
		if self._tabsReady then return end
		self._tabsReady = true
		self.Tabs = {}
		self._layoutOrder = 0

		self.TabList = Util.Create("ScrollingFrame", {
			Name = "TabList",
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(1, 0, 1, -80),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Parent = self.Sidebar,
		}, {
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
			Util.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
		})

		for _, child in ipairs(self.ContentHeader:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		self.HeaderTitle = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(14, 10),
			Size = UDim2.new(1, -140, 0, 18),
			FontFace = Paint.Font.SemiBold,
			TextSize = 15,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = self.ContentHeader,
		})
		Theme:Bind(self.HeaderTitle, "TextColor3", "Text")

		self.HeaderDesc = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(14, 30),
			Size = UDim2.new(1, -140, 0, 14),
			FontFace = Paint.Font.Regular,
			TextSize = 11,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = self.ContentHeader,
		})
		Theme:Bind(self.HeaderDesc, "TextColor3", "Dim")

		self.HeaderCount = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(110, 14),
			FontFace = Paint.Font.Mono,
			TextSize = 11,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = self.ContentHeader,
		})
		Theme:Bind(self.HeaderCount, "TextColor3", "Dim")

		local line = Util.Create("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, -1),
			BorderSizePixel = 0,
			Parent = self.ContentHeader,
		})
		Theme:Bind(line, "BackgroundColor3", "Stroke")

		self.Pages = Util.Create("Frame", {
			Name = "Pages",
			Position = UDim2.fromOffset(0, 54),
			Size = UDim2.new(1, 0, 1, -54),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = self.Content,
		})
	end

	function Window:_nextOrder()
		self._layoutOrder += 1
		return self._layoutOrder
	end

	function Window:AddSection(name)
		self:_initTabs()
		local lbl = Util.Create("TextLabel", {
			Name = "Section_" .. name,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 28),
			FontFace = Paint.Font.Mono,
			TextSize = 10,
			Text = string.upper(name),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			LayoutOrder = self:_nextOrder(),
			Parent = self.TabList,
		}, {
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingBottom = UDim.new(0, 6) }),
		})
		Theme:Bind(lbl, "TextColor3", "Dim")
		return lbl
	end

	function Window:AddTab(config)
		self:_initTabs()
		local tab = Tab.new(self, config)
		table.insert(self.Tabs, tab)
		if not self.ActiveTab then
			self:SelectTab(tab)
		end
		return tab
	end

	function Window:SelectTab(target)
		if typeof(target) == "string" then
			for _, t in ipairs(self.Tabs) do
				if t.Name == target then
					target = t
					break
				end
			end
		end
		if type(target) ~= "table" or self.ActiveTab == target then return end
		self.ActiveTab = target
		for _, t in ipairs(self.Tabs) do
			t:SetSelected(t == target)
		end
		self.HeaderTitle.Text = target.Name
		self.HeaderDesc.Text = target.Description
		self:UpdateCount()
	end

	function Window:UpdateCount()
		local tab = self.ActiveTab
		if tab and self.HeaderCount then
			self.HeaderCount.Text = tab.Elements .. (tab.Elements == 1 and " elemento" or " elementos")
		end
	end

	return Window
end
