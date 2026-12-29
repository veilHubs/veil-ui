-- Util.lua
-- Veil UI v1.2 - Utility functions

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Util = {}

local StandardTween = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

function Util.Create(class, props, children)
	local instance = Instance.new(class)
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then
				instance[k] = v
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = instance
		end
	end
	if props and props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

function Util.Tween(object, props, info)
	info = info or StandardTween
	local tween = TweenService:Create(object, info, props)
	tween:Play()
	return tween
end

function Util.Ripple(parent, position)
	local ripple = Util.Create("Frame", {
		Parent = parent,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.78,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(position.X, position.Y),
		Size = UDim2.fromOffset(0, 0),
		ZIndex = parent.ZIndex + 1,
	})
	Util.Create("UICorner", { Parent = ripple, CornerRadius = UDim.new(1, 0) })

	local size = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2.2
	Util.Tween(ripple, {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	}, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))

	task.delay(0.55, function()
		ripple:Destroy()
	end)
end

function Util.MakeDraggable(frame, dragHandle)
	dragHandle = dragHandle or frame
	local dragging, dragStart, startPos
	local connections = {}

	table.insert(connections, dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	return function()
		for _, connection in ipairs(connections) do
			if connection.Connected then
				connection:Disconnect()
			end
		end
		table.clear(connections)
	end
end

return Util
