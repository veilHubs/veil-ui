-- Window.lua
-- Veil UI v1.2 - Main Window (Phase 1)

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Window = {}
Window.__index = Window

function Window.new(config)
	config = config or {}
	local self = setmetatable({}, Window)

	self.Title = config.Title or "Veil Hub"
	self.SubTitle = config.SubTitle or "Blox Fruits · Premium"
	self.Size = config.Size or UDim2.fromOffset(760, 500)
	self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
	self.ThemeName = config.Theme or "Veil"
	self.Visible = true

	Theme:SetTheme(self.ThemeName)

	-- ScreenGui with fallbacks
	local parent
	if gethui then
		parent = gethui()
	elseif syn and syn.protect_gui then
		parent = game:GetService("CoreGui")
	else
		parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	end

	self.ScreenGui = Util.Create("ScreenGui", {
		Name = "VeilUI",
		Parent = parent,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	-- Main Window
	self.Main = Util.Create("Frame", {
		Name = "MainWindow",
		Parent = self.ScreenGui,
		Size = self.Size,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme:Get("Window"),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
	})
	Theme:Bind(self.Main, "BackgroundColor3", "Window")

	Util.Create("UICorner", { Parent = self.Main, CornerRadius = UDim.new(0, 10) })
	Util.Create("UIStroke", {
		Parent = self.Main,
		Color = Theme:Get("Stroke"),
		Thickness = 1,
		Transparency = 0.2,
	})

	-- TopBar
	self.TopBar = Util.Create("Frame", {
		Name = "TopBar",
		Parent = self.Main,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Theme:Get("TopBar"),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
	})
	Theme:Bind(self.TopBar, "BackgroundColor3", "TopBar")

	Util.Create("UICorner", { Parent = self.TopBar, CornerRadius = UDim.new(0, 10) })

	-- Logo
	local logo = Util.Create("Frame", {
		Parent = self.TopBar,
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.fromOffset(12, 10),
		BackgroundColor3 = Theme:Get("Accent"),
	})
	Theme:Bind(logo, "BackgroundColor3", "Accent")
	Util.Create("UICorner", { Parent = logo, CornerRadius = UDim.new(0, 6) })

	Util.Create("TextLabel", {
		Parent = logo,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "V",
		TextColor3 = Theme:Get("AccentInk"),
		Font = Enum.Font.BuilderSans,
		TextSize = 14,
		FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
	})

	-- Title
	Util.Create("TextLabel", {
		Parent = self.TopBar,
		Position = UDim2.fromOffset(44, 6),
		Size = UDim2.new(0, 200, 0, 18),
		BackgroundTransparency = 1,
		Text = self.Title,
		TextColor3 = Theme:Get("Text"),
		Font = Enum.Font.BuilderSans,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold),
	})

	-- Version chip
	local chip = Util.Create("Frame", {
		Parent = self.TopBar,
		Position = UDim2.fromOffset(140, 8),
		Size = UDim2.fromOffset(36, 14),
		BackgroundTransparency = 1,
	})
	Util.Create("UIStroke", {
		Parent = chip,
		Color = Theme:Get("Accent"),
		Transparency = 0.7,
		Thickness = 1,
	})
	Util.Create("UICorner", { Parent = chip, CornerRadius = UDim.new(0, 4) })
	Util.Create("TextLabel", {
		Parent = chip,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "v1.2",
		TextColor3 = Theme:Get("Accent"),
		Font = Enum.Font.RobotoMono,
		TextSize = 9.5,
	})

	-- Subtitle
	Util.Create("TextLabel", {
		Parent = self.TopBar,
		Position = UDim2.fromOffset(44, 24),
		Size = UDim2.new(0, 200, 0, 14),
		BackgroundTransparency = 1,
		Text = self.SubTitle,
		TextColor3 = Theme:Get("Muted"),
		Font = Enum.Font.BuilderSans,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	-- Minimize / Close placeholders
	local closeBtn = Util.Create("TextButton", {
		Parent = self.TopBar,
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, -36, 0, 8),
		BackgroundTransparency = 1,
		Text = "×",
		TextColor3 = Theme:Get("Muted"),
		TextSize = 18,
		Font = Enum.Font.BuilderSans,
	})
	closeBtn.MouseButton1Click:Connect(function()
		self:Toggle()
	end)

	-- Sidebar
	self.Sidebar = Util.Create("Frame", {
		Name = "Sidebar",
		Parent = self.Main,
		Size = UDim2.new(0, 188, 1, -70),
		Position = UDim2.fromOffset(0, 44),
		BackgroundColor3 = Theme:Get("Sidebar"),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
	})
	Theme:Bind(self.Sidebar, "BackgroundColor3", "Sidebar")

	-- User card placeholder
	local userCard = Util.Create("Frame", {
		Parent = self.Sidebar,
		Size = UDim2.new(1, -16, 0, 48),
		Position = UDim2.new(0, 8, 1, -56),
		BackgroundColor3 = Theme:Get("Element"),
		BackgroundTransparency = 0.3,
	})
	Util.Create("UICorner", { Parent = userCard, CornerRadius = UDim.new(0, 8) })

	Util.Create("TextLabel", {
		Parent = userCard,
		Position = UDim2.fromOffset(44, 8),
		Size = UDim2.new(1, -50, 0, 16),
		BackgroundTransparency = 1,
		Text = "Usuario",
		TextColor3 = Theme:Get("Text"),
		Font = Enum.Font.BuilderSans,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold),
	})

	Util.Create("TextLabel", {
		Parent = userCard,
		Position = UDim2.fromOffset(44, 24),
		Size = UDim2.new(1, -50, 0, 14),
		BackgroundTransparency = 1,
		Text = "👑 Premium",
		TextColor3 = Theme:Get("Accent"),
		Font = Enum.Font.BuilderSans,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	-- Content Area
	self.Content = Util.Create("Frame", {
		Name = "ContentArea",
		Parent = self.Main,
		Size = UDim2.new(1, -188, 1, -70),
		Position = UDim2.fromOffset(188, 44),
		BackgroundTransparency = 1,
	})

	self.ContentHeader = Util.Create("Frame", {
		Parent = self.Content,
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundTransparency = 1,
	})

	Util.Create("TextLabel", {
		Parent = self.ContentHeader,
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -32, 0, 20),
		BackgroundTransparency = 1,
		Text = "Main",
		TextColor3 = Theme:Get("Text"),
		Font = Enum.Font.BuilderSans,
		TextSize = 14.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold),
	})

	Util.Create("TextLabel", {
		Parent = self.ContentHeader,
		Position = UDim2.fromOffset(16, 30),
		Size = UDim2.new(1, -32, 0, 14),
		BackgroundTransparency = 1,
		Text = "0 elementos",
		TextColor3 = Theme:Get("Dim"),
		Font = Enum.Font.RobotoMono,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	-- Status Bar
	self.StatusBar = Util.Create("Frame", {
		Name = "StatusBar",
		Parent = self.Main,
		Size = UDim2.new(1, 0, 0, 26),
		Position = UDim2.new(0, 0, 1, -26),
		BackgroundColor3 = Theme:Get("StatusBar"),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
	})
	Theme:Bind(self.StatusBar, "BackgroundColor3", "StatusBar")

	self.StatusLabel = Util.Create("TextLabel", {
		Parent = self.StatusBar,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = "● Conectado  FPS --  PING --",
		TextColor3 = Theme:Get("Dim"),
		Font = Enum.Font.RobotoMono,
		TextSize = 10.5,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	-- FPS / Ping update
	local lastTick = tick()
	local frames = 0
	RunService.RenderStepped:Connect(function()
		frames += 1
		local now = tick()
		if now - lastTick >= 1 then
			local fps = frames
			frames = 0
			lastTick = now
			local ping = 0
			pcall(function()
				ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
			end)
			self.StatusLabel.Text = string.format("● Conectado  FPS %d  PING %dms", fps, ping)
		end
	end)

	-- Drag
	Util.MakeDraggable(self.Main, self.TopBar)

	-- Toggle Key
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end)

	return self
end

function Window:Toggle()
	self.Visible = not self.Visible
	self.Main.Visible = self.Visible
end

return Window
