-- Elements/Notification.lua · Veil UI
-- Toast 300px. Ícono de tipo, título, texto, hasta 2 botones y barra de tiempo.

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)
local Common = require(script.Parent.Common)

local Notification = {}
Notification.__index = Notification

local TYPES = {
	info = { color = "Info", icon = "info" },
	success = { color = "Success", icon = "check" },
	warning = { color = "Warning", icon = "alert-triangle" },
	error = { color = "Error", icon = "alert-circle" },
}

local function fadeOut(root)
	local function fade(object)
		local properties = {}
		if object:IsA("GuiObject") then
			properties.BackgroundTransparency = 1
			if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
				properties.TextTransparency = 1
			elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
				properties.ImageTransparency = 1
			end
		elseif object:IsA("UIStroke") then
			properties.Transparency = 1
		end
		if next(properties) then
			Util.Tween(object, properties, TweenInfo.new(0.22))
		end
	end

	fade(root)
	for _, descendant in ipairs(root:GetDescendants()) do
		fade(descendant)
	end
end

function Notification.new(window, config)
	config = config or {}
	local self = setmetatable({}, Notification)

	self.Title = config.Title or "Notificación"
	self.Content = config.Content or ""
	self.Type = string.lower(config.Type or "info")
	self.Duration = config.Duration or 4
	self.Window = window
	self._closed = false
	self._token = {}
	window._notifications = window._notifications or {}
	window._notificationOrder = (window._notificationOrder or 0) + 1

	local info = TYPES[self.Type] or TYPES.info
	local accent = Paint.C(info.color)

	if not window._notifContainer then
		window._notifContainer = Util.Create("Frame", {
			Name = "Notifications",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -18, 1, -18),
			Size = UDim2.fromOffset(300, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Parent = window.ScreenGui,
		}, {
			Util.Create("UIListLayout", {
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
			}),
		})
	end

	local toast = Util.Create("Frame", {
		Name = "Toast",
		LayoutOrder = window._notificationOrder,
		Size = UDim2.fromOffset(300, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = window._notifContainer,
	}, {
		Common.Corner(10),
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0) }),
	})
	Theme:Bind(toast, "BackgroundColor3", "Window")
	Common.Stroke(toast, "Stroke")
	self.Root = toast
	table.insert(window._notifications, self)
	while #window._notifications > 5 do
		window._notifications[1]:Close()
	end

	local body = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = toast,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		Util.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local row = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = body,
	})

	local iconTile = Util.Create("Frame", {
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		Parent = row,
	}, { Common.Corner(7) })
	iconTile.BackgroundColor3 = accent
	local icon, colorProperty = Icons.Create(iconTile, info.icon, "!", 16)
	icon[colorProperty] = accent

	local textColumn = Util.Create("Frame", {
		Position = UDim2.fromOffset(41, 0),
		Size = UDim2.new(1, -64, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		Util.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local title = Util.Create("TextLabel", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.SemiBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = self.Title,
		Parent = textColumn,
	})
	Theme:Bind(title, "TextColor3", "Text")

	if self.Content ~= "" then
		local copy = Util.Create("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Regular,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = self.Content,
			Parent = textColumn,
		})
		Theme:Bind(copy, "TextColor3", "Muted")
	end

	local close = Util.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "×",
		FontFace = Paint.Font.Regular,
		TextSize = 16,
		Parent = row,
	})
	Theme:Bind(close, "TextColor3", "Dim")
	close.Activated:Connect(function()
		self:Close()
	end)

	local actions = config.Actions
	if type(actions) == "table" and #actions > 0 then
		local actionRow = Util.Create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
			Parent = body,
		}, {
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 41) }),
			Util.Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		for i = 1, math.min(2, #actions) do
			local action = actions[i]
			local variant = string.lower(action.Variant or action[2] or "normal")
			local label = action.Text or action[1] or "Ok"
			local callback = action.Callback or action[3]
			local button = Util.Create("TextButton", {
				LayoutOrder = i,
				Size = UDim2.fromOffset(0, 24),
				AutomaticSize = Enum.AutomaticSize.X,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Text = label,
				FontFace = Paint.Font.Medium,
				TextSize = 11,
				Parent = actionRow,
			}, {
				Common.Corner(5),
				Util.Create("UIPadding", {
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
				}),
			})

			if variant == "primary" then
				Theme:Bind(button, "BackgroundColor3", "Accent")
				Theme:Bind(button, "TextColor3", "AccentInk")
			else
				Theme:Bind(button, "BackgroundColor3", "Element")
				Theme:Bind(button, "TextColor3", "Text")
				Common.Stroke(button, "Stroke")
			end

			button.Activated:Connect(function()
				if callback then
					task.spawn(callback)
				end
				self:Close()
			end)
		end
	end

	local barBackground = Util.Create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0,
		Parent = toast,
	})
	Theme:Bind(barBackground, "BackgroundColor3", "Pressed")

	local bar = Util.Create("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = accent,
		BorderSizePixel = 0,
		Parent = barBackground,
	})
	self._bar = bar

	if self.Duration > 0 then
		Util.Tween(bar, { Size = UDim2.new(0, 0, 1, 0) }, TweenInfo.new(self.Duration, Enum.EasingStyle.Linear))
		local token = self._token
		task.delay(self.Duration, function()
			if self._token == token then
				self:Close()
			end
		end)
	end

	return self
end

function Notification:Close()
	if self._closed then return end
	self._closed = true
	self._token = nil
	local notifications = self.Window and self.Window._notifications
	if notifications then
		for index, notification in ipairs(notifications) do
			if notification == self then
				table.remove(notifications, index)
				break
			end
		end
	end
	local toast = self.Root
	if not toast or not toast.Parent then return end
	fadeOut(toast)
	task.delay(0.24, function()
		if toast.Parent then
			toast:Destroy()
		end
	end)
end

function Notification.Attach(Window)
	function Window:Notify(config)
		return Notification.new(self, config)
	end
end

return Notification
