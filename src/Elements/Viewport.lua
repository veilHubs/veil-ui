-- Elements/Viewport.lua · Veil UI
-- ViewportFrame de 150px. Arrastrar rota; sin modelo usa un dummy.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local Viewport = {}
Viewport.__index = Viewport

local function part(parent, size, cframe, color)
	local newPart = Instance.new("Part")
	newPart.Anchored = true
	newPart.CanCollide = false
	newPart.CastShadow = false
	newPart.Material = Enum.Material.SmoothPlastic
	newPart.Size = size
	newPart.Color = color
	newPart.CFrame = cframe
	newPart.Parent = parent
	return newPart
end

local function dummy(world)
	local model = Instance.new("Model")
	model.Name = "Dummy"
	local accent = Paint.C("Accent")
	local yellow = Color3.fromRGB(245, 205, 48)
	local gray = Color3.fromRGB(58, 61, 70)
	part(model, Vector3.new(1.1, 1.1, 1.1), CFrame.new(0, 2.55, 0), yellow)
	part(model, Vector3.new(2, 1.5, 1), CFrame.new(0, 1.35, 0), accent)
	part(model, Vector3.new(0.7, 1.5, 0.7), CFrame.new(-1.35, 1.35, 0), yellow)
	part(model, Vector3.new(0.7, 1.5, 0.7), CFrame.new(1.35, 1.35, 0), yellow)
	part(model, Vector3.new(0.75, 1.5, 0.75), CFrame.new(-0.45, -0.15, 0), gray)
	part(model, Vector3.new(0.75, 1.5, 0.75), CFrame.new(0.45, -0.15, 0), gray)
	model.Parent = world
	model:PivotTo(CFrame.new(0, 0, 0))
	return model
end

local function cloneSubject(source)
	local ok, clone = pcall(function()
		return source:Clone()
	end)
	if not ok or not clone then
		return nil
	end
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("Script") or descendant:IsA("LocalScript") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
		end
	end
	return clone
end

function Viewport.new(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Viewport)
	self.Yaw = config.Yaw or -25
	self._drag = false
	self._alive = true

	local root = Util.Create("Frame", {
		Name = "Viewport",
		Size = UDim2.new(1, 0, 0, config.Height or 150),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		BackgroundColor3 = Color3.fromRGB(18, 19, 23),
	}, { Common.Corner(6) })
	self.Root = root
	Common.Stroke(root, "Stroke")

	local view = Util.Create("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(18, 19, 23),
		BorderSizePixel = 0,
		Ambient = Color3.fromRGB(170, 170, 175),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -1, -0.5),
		Parent = root,
	})
	self.View = view

	local world = Instance.new("WorldModel")
	world.Parent = view

	local subject
	if typeof(config.Model) == "Instance" then
		subject = cloneSubject(config.Model)
	elseif config.Character then
		local player = Players.LocalPlayer
		local character = player and player.Character
		if character then
			subject = cloneSubject(character)
		end
	end

	if not subject then
		subject = dummy(world)
	else
		subject.Parent = world
	end
	self.Subject = subject

	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.Parent = view
	view.CurrentCamera = camera
	self.Camera = camera

	local hint = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -6),
		Size = UDim2.new(1, -16, 0, 12),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = config.Hint or "ViewportFrame · arrastra para rotar",
		ZIndex = 2,
		Parent = root,
	})
	Theme:Bind(hint, "TextColor3", "Dim")

	local function apply()
		if not subject.Parent then return end
		subject:PivotTo(CFrame.Angles(0, math.rad(self.Yaw), 0))
		local cframe, size = subject:GetBoundingBox()
		local distance = math.max(size.Magnitude * 0.95, 6)
		local look = cframe.Position
		camera.CFrame = CFrame.new(look + Vector3.new(0, size.Y * 0.15, distance), look)
	end
	self._apply = apply
	apply()

	view.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self._drag = true
			self._lastX = input.Position.X
		end
	end)

	local moveConnection = UserInputService.InputChanged:Connect(function(input)
		if not self._drag then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local deltaX = input.Position.X - (self._lastX or input.Position.X)
		self._lastX = input.Position.X
		self.Yaw += deltaX * 0.45
		apply()
	end)

	local finishConnection = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self._drag = false
		end
	end)

	local spinConnection = RunService.RenderStepped:Connect(function(deltaTime)
		if self._drag or not self._alive or config.Spin == false then return end
		self.Yaw += 18 * deltaTime
		apply()
	end)

	root.Destroying:Connect(function()
		self._alive = false
		moveConnection:Disconnect()
		finishConnection:Disconnect()
		spinConnection:Disconnect()
	end)

	return self
end

function Viewport:SetYaw(yaw)
	self.Yaw = yaw
	if self._apply then
		self._apply()
	end
end

function Viewport:SetVisible(visible)
	self.Root.Visible = visible
end

return Viewport
