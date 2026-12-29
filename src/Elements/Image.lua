-- Elements/Image.lua · Veil UI
-- Cuadro de imagen (84px, Crop) y banner de inicio (128px).

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local Image = {}
Image.__index = Image

local function stripes(parent)
	for i = -2, 8 do
		Util.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, i * 22, 0.5, 0),
			Size = UDim2.new(0, 10, 2, 0),
			Rotation = 45,
			BorderSizePixel = 0,
			BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(25, 27, 32) or Color3.fromRGB(22, 23, 28),
			ZIndex = 1,
			Parent = parent,
		})
	end
end

function Image.new(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Image)
	local height = config.Height or 84

	local root = Util.Create("Frame", {
		Name = "Image",
		Size = UDim2.new(1, 0, 0, height),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		BackgroundColor3 = Color3.fromRGB(22, 23, 28),
	}, { Common.Corner(6) })
	self.Root = root
	Common.Stroke(root, "Stroke")
	stripes(root)

	if config.Image and config.Image ~= "" then
		self.Picture = Util.Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = config.Image,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 2,
			Parent = root,
		})
	end

	local tag = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -9),
		Size = UDim2.new(1, -20, 0, 28),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = root,
	})

	local logo = Util.Create("Frame", {
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.fromOffset(0, 3),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = tag,
	}, { Common.Corner(5) })
	Theme:Bind(logo, "BackgroundColor3", "Accent")
	local logoText = Util.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "V",
		FontFace = Paint.Font.Bold,
		TextSize = 12,
		ZIndex = 4,
		Parent = logo,
	})
	Theme:Bind(logoText, "TextColor3", "AccentInk")

	self.Title = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -30, 0, 15),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.SemiBold,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = config.Title or "Veil Hub",
		ZIndex = 3,
		Parent = tag,
	})
	Theme:Bind(self.Title, "TextColor3", "Text")

	self.Hint = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(30, 14),
		Size = UDim2.new(1, -30, 0, 13),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Regular,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = config.Hint or "ImageLabel · ScaleType.Crop",
		ZIndex = 3,
		Parent = tag,
	})
	Theme:Bind(self.Hint, "TextColor3", "Dim")

	return self
end

function Image:SetImage(image)
	if not self.Picture then
		self.Picture = Util.Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 2,
			Parent = self.Root,
		})
	end
	self.Picture.Image = image or ""
end

function Image:SetVisible(visible)
	self.Root.Visible = visible
end

local function cube(parent, size, cf, color)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.SmoothPlastic
	part.Size = size
	part.Color = color
	part.CFrame = cf
	part.Parent = parent
	return part
end

function Image.Banner(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Image)
	local height = config.Height or 128

	local root = Util.Create("Frame", {
		Name = "Banner",
		Size = UDim2.new(1, 0, 0, height),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		BackgroundColor3 = Color3.fromRGB(18, 19, 23),
	}, { Common.Corner(8) })
	self.Root = root
	Common.Stroke(root, "Stroke")

	Util.Create("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new(Color3.fromRGB(26, 28, 33), Color3.fromRGB(18, 19, 23)),
		Parent = root,
	})

	local glow = Util.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 20, 0, -30),
		Size = UDim2.fromOffset(180, 120),
		BackgroundColor3 = Paint.C("Accent"),
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		Parent = root,
	}, { Common.Corner(80) })
	Theme:Bind(glow, "BackgroundColor3", "Accent")

	local view = Util.Create("ViewportFrame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 8, 1, 16),
		Size = UDim2.fromOffset(210, 130),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(180, 180, 180),
		LightColor = Color3.fromRGB(255, 255, 255),
		Parent = root,
	})
	local world = Instance.new("WorldModel")
	world.Parent = view
	local accent = Paint.C("Accent")
	local gray = Color3.fromRGB(48, 51, 60)
	local dark = Color3.fromRGB(37, 40, 47)
	local soft = Color3.fromRGB(58, 61, 70)
	cube(world, Vector3.new(1.6, 1.6, 1.6), CFrame.new(0, 1.5, 0), soft)
	cube(world, Vector3.new(1.6, 1.6, 1.6), CFrame.new(1.7, 0.6, 0.4), gray)
	cube(world, Vector3.new(1.6, 1.6, 1.6), CFrame.new(-1.7, 0.6, 0.2), gray)
	cube(world, Vector3.new(1.6, 1.6, 1.6), CFrame.new(0, -0.3, 0.8), dark)
	cube(world, Vector3.new(1.1, 1.1, 1.1), CFrame.new(0.2, 2.7, -0.2), accent)
	cube(world, Vector3.new(0.8, 0.8, 0.8), CFrame.new(1.8, 1.9, 0.2), accent)
	local camera = Instance.new("Camera")
	camera.CFrame = CFrame.new(Vector3.new(4.2, 3.4, 5.2), Vector3.new(0, 0.8, 0))
	camera.Parent = view
	view.CurrentCamera = camera

	local text = Util.Create("Frame", {
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.new(1, -150, 0, 62),
		BackgroundTransparency = 1,
		Parent = root,
	})

	local kicker = Util.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(config.Kicker or "BLOX FRUITS · SEA 3"),
		Parent = text,
	})
	Theme:Bind(kicker, "TextColor3", "Accent")

	local title = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Bold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = config.Title or "Bienvenido de vuelta",
		Parent = text,
	})
	Theme:Bind(title, "TextColor3", "Text")

	local subtitle = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Regular,
		TextSize = 11.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = config.Subtitle or "",
		Parent = text,
	})
	Theme:Bind(subtitle, "TextColor3", "Muted")

	local actions = config.Actions
	if type(actions) == "table" and #actions > 0 then
		local row = Util.Create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 14, 1, -12),
			Size = UDim2.new(1, -28, 0, 24),
			BackgroundTransparency = 1,
			Parent = root,
		}, {
			Util.Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 6),
			}),
		})

		for i, action in ipairs(actions) do
			if i > 2 then break end
			local variant = string.lower(action.Variant or "normal")
			local button = Util.Create("TextButton", {
				Size = UDim2.fromOffset(0, 24),
				AutomaticSize = Enum.AutomaticSize.X,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Text = action.Text or "Acción",
				FontFace = Paint.Font.Medium,
				TextSize = 11,
				Parent = row,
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
				if action.Callback then
					task.spawn(action.Callback)
				end
			end)
		end
	end

	function self:SetTitle(titleText, subtitleText)
		title.Text = titleText or title.Text
		if subtitleText ~= nil then
			subtitle.Text = subtitleText
		end
	end

	return self
end

function Image:SetVisible(visible)
	self.Root.Visible = visible
end

return Image
