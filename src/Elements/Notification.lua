-- Elements/Notification.lua · Veil UI · Fase 4
-- Toast inferior derecha. Tipos: info / success / warning / error
-- Timer bar que se reduce. Stack automático.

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
			Util.Tween(object, properties, TweenInfo.new(0.25))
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
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Parent = window._notifContainer,
	}, {
		Common.Corner(8),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		Util.Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	Theme:Bind(toast, "BackgroundColor3", "Groupbox")
	Common.Stroke(toast, "Stroke")

	local header = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Parent = toast,
	})

	local iconTile = Util.Create("Frame", {
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		Parent = header,
	}, { Common.Corner(4) })
	iconTile.BackgroundColor3 = accent
	local ico, colorProperty = Icons.Create(iconTile, info.icon, "!", 12)
	ico[colorProperty] = accent

	local title = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -28, 1, 0),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.SemiBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Title,
		Parent = header,
	})
	Theme:Bind(title, "TextColor3", "Text")

	if self.Content ~= "" then
		local body = Util.Create("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Regular,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = self.Content,
			Parent = toast,
		})
		Theme:Bind(body, "TextColor3", "Muted")
	end

	local barBg = Util.Create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundTransparency = 0.7,
		BorderSizePixel = 0,
		Parent = toast,
	}, { Common.Corner(1) })
	Theme:Bind(barBg, "BackgroundColor3", "Stroke")

	local bar = Util.Create("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = accent,
		BorderSizePixel = 0,
		Parent = barBg,
	}, { Common.Corner(1) })

	Util.Tween(bar, { Size = UDim2.new(0, 0, 1, 0) }, TweenInfo.new(self.Duration, Enum.EasingStyle.Linear))

	task.delay(self.Duration + 0.3, function()
		if toast.Parent then
			fadeOut(toast)
			task.wait(0.25)
			if toast.Parent then
				toast:Destroy()
			end
		end
	end)

	self.Root = toast
	return self
end

function Notification.Attach(Window)
	function Window:Notify(config)
		return Notification.new(self, config)
	end
end

return Notification
