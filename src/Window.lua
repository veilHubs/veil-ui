-- Veil UI v1.2 - Main window and lifecycle

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Paint = require(script.Parent.Paint)
local HttpService = game:GetService("HttpService")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Window = {}
Window.__index = Window

local function corner(radius)
	return Util.Create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function textLabel(parent, config)
	config.Parent = parent
	config.BackgroundTransparency = 1
	config.BorderSizePixel = 0
	return Util.Create("TextLabel", config)
end

local function makeParent(config)
	if config.Parent then return config.Parent end
	if type(gethui) == "function" then return gethui() end
	if syn and syn.protect_gui then return game:GetService("CoreGui") end
	local player = Players.LocalPlayer
	assert(player, "Veil UI must be created from a LocalScript")
	return player:WaitForChild("PlayerGui")
end

local function configPath(name)
	assert(type(name) == "string" and name:match("^[%w_-]+$"), "Config name may contain only letters, numbers, _ and -")
	return "VeilUI/configs/" .. name .. ".json"
end

local function ensureConfigFolders()
	assert(type(isfolder) == "function" and type(makefolder) == "function",
		"Config files require executor isfolder and makefolder functions")
	if not isfolder("VeilUI") then makefolder("VeilUI") end
	if not isfolder("VeilUI/configs") then makefolder("VeilUI/configs") end
end

local function encodeConfigValue(value)
	local valueType = typeof(value)
	if valueType == "Color3" then
		return { __veilType = "Color3", r = value.R, g = value.G, b = value.B }
	elseif valueType == "EnumItem" then
		return { __veilType = "EnumItem", enum = value.EnumType.Name, name = value.Name }
	elseif valueType == "table" then
		local result = {}
		for key, item in pairs(value) do
			assert(type(key) == "string" or type(key) == "number", "Config table keys must be strings or numbers")
			result[key] = encodeConfigValue(item)
		end
		return result
	end
	assert(valueType == "string" or valueType == "number" or valueType == "boolean",
		"Unsupported config value type: " .. valueType)
	return value
end

local function decodeConfigValue(value)
	if type(value) ~= "table" then return value end
	if value.__veilType == "Color3" then
		return Color3.new(value.r, value.g, value.b)
	elseif value.__veilType == "EnumItem" then
		local enumType = Enum[value.enum]
		assert(enumType, "Unknown enum in config: " .. tostring(value.enum))
		local enumItem = enumType[value.name]
		assert(enumItem, "Unknown enum item in config: " .. tostring(value.name))
		return enumItem
	end
	for key, item in pairs(value) do
		value[key] = decodeConfigValue(item)
	end
	return value
end

function Window.new(config)
	config = config or {}
	local self = setmetatable({}, Window)

	self.Title = config.Title or "Veil Hub"
	self.SubTitle = config.SubTitle or "Roblox UI Library"
	self.Version = config.Version or "v1.2"
	self.Size = config.Size or UDim2.fromOffset(760, 500)
	self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
	self.ThemeName = config.Theme or "Veil"
	self.Visible = true
	self.Minimized = false
	self.Flags = {}
	self._controls = {}
	self._pendingConfig = {}
	self._keybinds = {}
	self._connections = {}
	self._destroyed = false
	self._statusConfig = { FPS = true, Ping = true, Players = true, Clock = true }

	Theme:SetTheme(self.ThemeName)

	self.ScreenGui = Util.Create("ScreenGui", {
		Name = "VeilUI",
		Parent = makeParent(config),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = config.DisplayOrder or 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	self.Main = Util.Create("Frame", {
		Name = "MainWindow",
		Parent = self.ScreenGui,
		Size = self.Size,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme:Get("Window"),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})
	Theme:Bind(self.Main, "BackgroundColor3", "Window")
	Util.Create("UICorner", { Parent = self.Main, CornerRadius = UDim.new(0, 10) })
	local windowStroke = Util.Create("UIStroke", {
		Parent = self.Main,
		Thickness = 1,
		Transparency = 0.12,
	})
	Theme:Bind(windowStroke, "Color", "Stroke")

	self.Scale = Util.Create("UIScale", { Parent = self.Main, Scale = 1 })

	self.TopBar = Util.Create("Frame", {
		Name = "TopBar",
		Parent = self.Main,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Theme:Get("TopBar"),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Theme:Bind(self.TopBar, "BackgroundColor3", "TopBar")
	Util.Create("UICorner", { Parent = self.TopBar, CornerRadius = UDim.new(0, 10) })

	local logo = Util.Create("Frame", {
		Name = "Logo",
		Parent = self.TopBar,
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Theme:Get("Accent"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, { corner(6) })
	Theme:Bind(logo, "BackgroundColor3", "Accent")
	local logoGradient = Util.Create("UIGradient", {
		Rotation = 145,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.new(0.78, 0.78, 0.78)),
		}),
		Parent = logo,
	})
	logoGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 0),
	})
	local logoLetter = textLabel(logo, {
		Name = "Letter",
		Size = UDim2.fromScale(1, 1),
		FontFace = Paint.Font.Bold,
		Text = "V",
		TextSize = 14,
		TextColor3 = Theme:Get("AccentInk"),
		ZIndex = 4,
	})
	Theme:Bind(logoLetter, "TextColor3", "AccentInk")

	local title = textLabel(self.TopBar, {
		Name = "Title",
		Position = UDim2.fromOffset(44, 5),
		Size = UDim2.new(0, 128, 0, 18),
		FontFace = Paint.Font.SemiBold,
		Text = self.Title,
		TextColor3 = Theme:Get("Text"),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})
	Theme:Bind(title, "TextColor3", "Text")

	local versionChip = Util.Create("Frame", {
		Name = "VersionChip",
		Parent = self.TopBar,
		Position = UDim2.fromOffset(176, 8),
		Size = UDim2.fromOffset(36, 14),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, { corner(4) })
	local versionStroke = Util.Create("UIStroke", {
		Parent = versionChip,
		Thickness = 1,
		Transparency = 0.65,
	})
	Theme:Bind(versionStroke, "Color", "Accent")
	local version = textLabel(versionChip, {
		Size = UDim2.fromScale(1, 1),
		FontFace = Paint.Font.Mono,
		Text = self.Version,
		TextColor3 = Theme:Get("Accent"),
		TextSize = 9,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	})
	Theme:Bind(version, "TextColor3", "Accent")

	local subtitle = textLabel(self.TopBar, {
		Name = "Subtitle",
		Position = UDim2.fromOffset(44, 23),
		Size = UDim2.new(0, 250, 0, 14),
		FontFace = Paint.Font.Regular,
		Text = self.SubTitle,
		TextColor3 = Theme:Get("Muted"),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})
	Theme:Bind(subtitle, "TextColor3", "Muted")

	local accentLine = Util.Create("Frame", {
		Name = "AccentLine",
		Parent = self.TopBar,
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Theme:Get("Accent"),
		ZIndex = 4,
	})
	Theme:Bind(accentLine, "BackgroundColor3", "Accent")
	Util.Create("UIGradient", {
		Parent = accentLine,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.28, 0.25),
			NumberSequenceKeypoint.new(0.68, 0.65),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})

	local function windowButton(name, text, rightOffset)
		local button = Util.Create("TextButton", {
			Name = name,
			Parent = self.TopBar,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -rightOffset, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Theme:Get("Element"),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = text,
			TextColor3 = Theme:Get("Muted"),
			TextSize = name == "CloseButton" and 19 or 16,
			FontFace = Paint.Font.Regular,
			ZIndex = 5,
		}, { corner(5) })
		Theme:Bind(button, "TextColor3", "Muted")
		button.MouseEnter:Connect(function()
			button.BackgroundTransparency = 0
			button.BackgroundColor3 = name == "CloseButton" and Theme:Get("Error") or Theme:Get("Hover")
			button.TextColor3 = name == "CloseButton" and Theme:Get("Text") or Theme:Get("Text")
		end)
		button.MouseLeave:Connect(function()
			button.BackgroundTransparency = 1
			button.TextColor3 = Theme:Get("Muted")
		end)
		return button
	end

	local minimizeButton = windowButton("MinimizeButton", "−", 40)
	local closeButton = windowButton("CloseButton", "×", 10)
	minimizeButton.Activated:Connect(function()
		self:SetMinimized(not self.Minimized)
	end)
	closeButton.Activated:Connect(function()
		self:SetVisible(false)
	end)

	self.Sidebar = Util.Create("Frame", {
		Name = "Sidebar",
		Parent = self.Main,
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(0, 188, 1, -70),
		BackgroundColor3 = Theme:Get("Sidebar"),
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
	})
	Theme:Bind(self.Sidebar, "BackgroundColor3", "Sidebar")

	local sidebarDivider = Util.Create("Frame", {
		Name = "SidebarDivider",
		Parent = self.Sidebar,
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
	})
	Theme:Bind(sidebarDivider, "BackgroundColor3", "Stroke")

	local userCard = Util.Create("Frame", {
		Name = "UserCard",
		Parent = self.Sidebar,
		Position = UDim2.new(0, 8, 1, -56),
		Size = UDim2.new(1, -16, 0, 48),
		BackgroundColor3 = Theme:Get("Element"),
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
	}, { corner(8) })
	Theme:Bind(userCard, "BackgroundColor3", "Element")
	local avatar = Util.Create("Frame", {
		Name = "Avatar",
		Parent = userCard,
		Position = UDim2.fromOffset(9, 10),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme:Get("Accent"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, { corner(7) })
	Theme:Bind(avatar, "BackgroundColor3", "Accent")
	local player = Players.LocalPlayer
	local playerName = config.UserName or (player and player.DisplayName) or "Veil User"
	local userImage = config.UserImage
	if not userImage and player then
		userImage = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48", player.UserId)
	end
	if userImage then
		Util.Create("ImageLabel", {
			Name = "AvatarImage",
			Parent = avatar,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = userImage,
			ScaleType = Enum.ScaleType.Crop,
		}, { corner(7) })
	else
		local initial = textLabel(avatar, {
			Size = UDim2.fromScale(1, 1),
			FontFace = Paint.Font.SemiBold,
			Text = string.sub(playerName, 1, 1):upper(),
			TextColor3 = Theme:Get("AccentInk"),
			TextSize = 12,
		})
		Theme:Bind(initial, "TextColor3", "AccentInk")
	end
	local userNameLabel = textLabel(userCard, {
		Position = UDim2.fromOffset(45, 8),
		Size = UDim2.new(1, -52, 0, 16),
		FontFace = Paint.Font.SemiBold,
		Text = playerName,
		TextColor3 = Theme:Get("Text"),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Theme:Bind(userNameLabel, "TextColor3", "Text")
	local userSubtitle = textLabel(userCard, {
		Position = UDim2.fromOffset(45, 24),
		Size = UDim2.new(1, -52, 0, 14),
		FontFace = Paint.Font.Regular,
		Text = config.UserSubtitle or "Veil UI · conectado",
		TextColor3 = Theme:Get("Muted"),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Theme:Bind(userSubtitle, "TextColor3", "Muted")

	self.Content = Util.Create("Frame", {
		Name = "ContentArea",
		Parent = self.Main,
		Position = UDim2.fromOffset(188, 44),
		Size = UDim2.new(1, -188, 1, -70),
		BackgroundTransparency = 1,
	})
	self.ContentHeader = Util.Create("Frame", {
		Name = "ContentHeader",
		Parent = self.Content,
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundTransparency = 1,
	})
	local defaultHeader = textLabel(self.ContentHeader, {
		Name = "DefaultHeader",
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 0, 20),
		FontFace = Paint.Font.SemiBold,
		Text = "",
		TextColor3 = Theme:Get("Text"),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	Theme:Bind(defaultHeader, "TextColor3", "Text")
	local defaultCount = textLabel(self.ContentHeader, {
		Name = "DefaultCount",
		Position = UDim2.fromOffset(14, 30),
		Size = UDim2.new(1, -28, 0, 14),
		FontFace = Paint.Font.Mono,
		Text = "",
		TextColor3 = Theme:Get("Dim"),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	Theme:Bind(defaultCount, "TextColor3", "Dim")

	self.StatusBar = Util.Create("Frame", {
		Name = "StatusBar",
		Parent = self.Main,
		Position = UDim2.new(0, 0, 1, -26),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = Theme:Get("StatusBar"),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
	})
	Theme:Bind(self.StatusBar, "BackgroundColor3", "StatusBar")
	local statusDivider = Util.Create("Frame", {
		Name = "TopBorder",
		Parent = self.StatusBar,
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
	})
	Theme:Bind(statusDivider, "BackgroundColor3", "Stroke")

	local onlineDot = Util.Create("Frame", {
		Name = "OnlineDot",
		Parent = self.StatusBar,
		Position = UDim2.fromOffset(13, 10),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme:Get("Success"),
		BorderSizePixel = 0,
	}, { corner(3) })
	Theme:Bind(onlineDot, "BackgroundColor3", "Success")
	self.StatusLabel = textLabel(self.StatusBar, {
		Name = "ConnectionStatus",
		Position = UDim2.fromOffset(25, 0),
		Size = UDim2.fromOffset(82, 26),
		FontFace = Paint.Font.Mono,
		Text = "Conectado",
		TextColor3 = Theme:Get("Muted"),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	Theme:Bind(self.StatusLabel, "TextColor3", "Muted")

	local function statusMetric(name, x, width, initialText)
		local metric = textLabel(self.StatusBar, {
			Name = name,
			Position = UDim2.fromOffset(x, 0),
			Size = UDim2.fromOffset(width, 26),
			FontFace = Paint.Font.Mono,
			Text = initialText,
			TextColor3 = Theme:Get("Dim"),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		Theme:Bind(metric, "TextColor3", "Dim")
		return metric
	end
	self.StatusFPS = statusMetric("FPS", 110, 76, "FPS --")
	self.StatusPing = statusMetric("Ping", 184, 88, "PING --")
	self.StatusPlayers = statusMetric("Players", 272, 105, "PLAYERS --")
	self.StatusClock = textLabel(self.StatusBar, {
		Name = "Clock",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.fromOffset(56, 26),
		FontFace = Paint.Font.Mono,
		Text = "",
		TextColor3 = Theme:Get("Muted"),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	Theme:Bind(self.StatusClock, "TextColor3", "Muted")

	self:Track(Util.MakeDraggable(self.Main, self.TopBar))
	self:Track(UserInputService.InputBegan:Connect(function(input, processed)
		if self._destroyed then return end
		if self._capturingKeybind then
			self:_handleKeyInput(input, true)
			return
		end
		if processed or self:_handleKeyInput(input, true) then return end
		if input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end))
	self:Track(UserInputService.InputEnded:Connect(function(input)
		if not self._destroyed then
			self:_handleKeyInput(input, false)
		end
	end))

	local frameCount = 0
	local lastUpdate = os.clock()
	self:Track(RunService.RenderStepped:Connect(function()
		if self._destroyed then return end
		frameCount += 1
		local now = os.clock()
		if now - lastUpdate < 1 then return end

		local fps = math.floor(frameCount / (now - lastUpdate) + 0.5)
		frameCount = 0
		lastUpdate = now
		self.StatusFPS.Text = self._statusConfig.FPS and string.format("FPS %d", fps) or ""
		self.StatusPlayers.Text = self._statusConfig.Players and string.format("PLAYERS %d", #Players:GetPlayers()) or ""
		self.StatusClock.Text = self._statusConfig.Clock and os.date("%H:%M") or ""

		if self._statusConfig.Ping then
			local ping = "--"
			pcall(function()
				ping = tostring(math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5))
			end)
			self.StatusPing.Text = "PING " .. ping .. (ping == "--" and "" or "ms")
		else
			self.StatusPing.Text = ""
		end
	end))

	local function updateScale()
		local camera = Workspace.CurrentCamera
		if not camera then return end
		local viewport = camera.ViewportSize
		local width = math.max(1, self.Size.X.Scale * viewport.X + self.Size.X.Offset)
		local height = math.max(1, self.Size.Y.Scale * viewport.Y + self.Size.Y.Offset)
		self.Scale.Scale = math.min(1, math.max(0.25, math.min((viewport.X - 24) / width, (viewport.Y - 24) / height)))
	end
	local cameraConnection
	local function bindCamera()
		if cameraConnection then cameraConnection:Disconnect() end
		local camera = Workspace.CurrentCamera
		if camera then
			cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
			self:Track(cameraConnection)
			updateScale()
		end
	end
	self:Track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
	bindCamera()

	self._themeDisconnect = Theme:OnChanged(function()
		if self._destroyed then return end
		if minimizeButton.Parent then
			minimizeButton.BackgroundColor3 = Theme:Get("Element")
		end
		if closeButton.Parent then
			closeButton.BackgroundColor3 = Theme:Get("Element")
		end
	end)

	return self
end

function Window:Track(connection)
	if connection then
		table.insert(self._connections, connection)
	end
	return connection
end

function Window:RegisterKeybind(keybind)
	table.insert(self._keybinds, keybind)
	if keybind.Mode == "Always" then
		keybind:_setActive(true)
	end

	function Window:RegisterControl(control)
		if not control.Flag then return control end
		self._controls[control.Flag] = control
		local pending = self._pendingConfig[control.Flag]
		if pending ~= nil and type(control.Set) == "function" then
			control:Set(pending)
			self._pendingConfig[control.Flag] = nil
		end
		return control
	end
	if self._refreshKeybindList then
		self:_refreshKeybindList()
	end
end

function Window:BeginKeybindCapture(keybind)
	if self._capturingKeybind and self._capturingKeybind ~= keybind then
		self._capturingKeybind:_stopListening()
	end
	self._capturingKeybind = keybind
end

function Window:_handleKeyInput(input, began)
	local keyCode = input.KeyCode
	local keyboard = input.UserInputType == Enum.UserInputType.Keyboard
	local mouseButton = input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.MouseButton2
		or input.UserInputType == Enum.UserInputType.MouseButton3

	if self._capturingKeybind then
		if not began or (not keyboard and not mouseButton) then return true end
		local keybind = self._capturingKeybind
		self._capturingKeybind = nil
		keybind:Set(keyboard and keyCode == Enum.KeyCode.Escape and Enum.KeyCode.Unknown or keyCode)
		keybind:_stopListening()
		return true
	end

	if keyCode == Enum.KeyCode.Unknown then return false end
	local matched = false
	for _, keybind in ipairs(self._keybinds) do
		if keybind.Value == keyCode and keybind.Mode ~= "Always" then
			matched = true
			if began then
				keybind:_keyPressed()
			else
				keybind:_keyReleased()
			end
			if self._refreshKeybindList then
				self:_refreshKeybindList()
			end
		end
	end
	return matched
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:SetVisible(visible)
	if self._destroyed then return end
	self.Visible = visible == true
	self.Main.Visible = self.Visible
end

function Window:SetTheme(name)
	if not Theme.Themes[name] then
		return false
	end
	Theme:SetTheme(name)
	self.ThemeName = name
	return true
end

function Window:SetMinimized(minimized)
	if self._destroyed then return end
	self.Minimized = minimized == true
	self.Sidebar.Visible = not self.Minimized
	self.Content.Visible = not self.Minimized
	self.StatusBar.Visible = not self.Minimized
	self.Main.Size = self.Minimized
		and UDim2.new(self.Size.X.Scale, self.Size.X.Offset, 0, 44)
		or self.Size
end

function Window:SetStatusBar(config)
	for key, enabled in pairs(config or {}) do
		if self._statusConfig[key] ~= nil then
			self._statusConfig[key] = enabled == true
		end

		function Window:SaveConfig(name)
			assert(type(writefile) == "function", "Config files require executor writefile")
			ensureConfigFolders()
			local config = {}
			for flag, value in pairs(self.Flags) do
				config[flag] = encodeConfigValue(value)
			end
			writefile(configPath(name), HttpService:JSONEncode(config))
			return true
		end

		function Window:LoadConfig(name)
			assert(type(readfile) == "function" and type(isfile) == "function",
				"Loading configs requires executor readfile and isfile functions")
			local path = configPath(name)
			assert(isfile(path), "Config does not exist: " .. path)
			local config = HttpService:JSONDecode(readfile(path))
			assert(type(config) == "table", "Config file must contain a JSON object")
			for flag, encodedValue in pairs(config) do
				assert(type(flag) == "string", "Config flags must be strings")
				local value = decodeConfigValue(encodedValue)
				self.Flags[flag] = value
				local control = self._controls[flag]
				if control and type(control.Set) == "function" then
					control:Set(value)
					self._pendingConfig[flag] = nil
				else
					self._pendingConfig[flag] = value
				end
			end
			return true
		end
	end
end

function Window:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	if self._themeDisconnect then
		self._themeDisconnect()
		self._themeDisconnect = nil
	end
	if self._keybindListThemeDisconnect then
		self._keybindListThemeDisconnect()
		self._keybindListThemeDisconnect = nil
	end
	for _, connection in ipairs(self._connections) do
		if type(connection) == "function" then
			connection()
		elseif connection.Connected then
			connection:Disconnect()
		end
	end
	table.clear(self._connections)
	if self.ScreenGui then
		self.ScreenGui:Destroy()
	end
end

return Window
