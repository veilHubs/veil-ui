-- Elements/Loader.lua · Veil UI · Fase 5
-- Pantalla de carga con logo, barra y pasos.

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local Loader = {}

function Loader.Show(window, config)
	config = config or {}
	local steps = config.Steps or { "Executor", "Juego", "Config", "UI" }
	local duration = math.max(config.Duration or 2.4, 0)
	local onFinish = config.OnFinish

	local overlay = Util.Create("Frame", {
		Name = "Loader",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})

	local card = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(280, 160),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ZIndex = 101,
		Parent = overlay,
	}, { Common.Corner(12) })
	Theme:Bind(card, "BackgroundColor3", "Window")
	Common.Stroke(card, "Stroke")

	local logo = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 18),
		Size = UDim2.fromOffset(42, 42),
		BackgroundColor3 = Paint.C("Accent"),
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = card,
	}, { Common.Corner(10) })
	Util.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "V",
		TextColor3 = Paint.C("AccentInk"),
		FontFace = Paint.Font.Bold,
		TextSize = 20,
		ZIndex = 103,
		Parent = logo,
	})

	Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 68),
		Size = UDim2.fromOffset(200, 18),
		BackgroundTransparency = 1,
		Text = window.Title or "Veil Hub",
		FontFace = Paint.Font.SemiBold,
		TextSize = 15,
		TextColor3 = Paint.C("Text"),
		ZIndex = 102,
		Parent = card,
	})

	local barBg = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 98),
		Size = UDim2.fromOffset(200, 4),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = card,
	}, { Common.Corner(2) })
	Theme:Bind(barBg, "BackgroundColor3", "Stroke")

	local bar = Util.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Paint.C("Accent"),
		BorderSizePixel = 0,
		ZIndex = 103,
		Parent = barBg,
	}, { Common.Corner(2) })

	local stepsFrame = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 114),
		Size = UDim2.fromOffset(200, 20),
		BackgroundTransparency = 1,
		ZIndex = 102,
		Parent = card,
	}, {
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 12),
		}),
	})

	local stepLabels = {}
	for i, name in ipairs(steps) do
		local label = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 16),
			FontFace = Paint.Font.Mono,
			TextSize = 9.5,
			Text = name,
			TextColor3 = Paint.C("Dim"),
			ZIndex = 103,
			Parent = stepsFrame,
		})
		stepLabels[i] = label
	end

	task.spawn(function()
		local stepCount = #steps
		if stepCount > 0 then
			local stepTime = duration / stepCount
			for i = 1, stepCount do
				local target = i / stepCount
				Util.Tween(bar, {
					Size = UDim2.new(target, 0, 1, 0),
				}, TweenInfo.new(stepTime * 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
				stepLabels[i].TextColor3 = Paint.C("Accent")
				task.wait(stepTime)
			end
		else
			task.wait(duration)
		end

		task.wait(0.2)
		Util.Tween(overlay, { BackgroundTransparency = 1 }, TweenInfo.new(0.4))
		Util.Tween(card, { BackgroundTransparency = 1 }, TweenInfo.new(0.4))
		task.wait(0.45)
		overlay:Destroy()

		if onFinish then
			task.spawn(onFinish)
		end
	end)

	return overlay
end

function Loader.Attach(Window)
	function Window:ShowLoader(config)
		return Loader.Show(self, config)
	end
end

return Loader
