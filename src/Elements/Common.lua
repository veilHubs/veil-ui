-- Elements/Common.lua · Veil UI · Fase 3
-- Utilidades compartidas: ripple (color del texto), tooltip, tags, stroke, corner

local TextService = game:GetService("TextService")
local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)

local Common = {}

function Common.Corner(r)
	return Util.Create("UICorner", { CornerRadius = UDim.new(0, r or 6) })
end

function Common.Stroke(parent, themeKey, thickness)
	local s = Util.Create("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Transparency = 0,
	})
	if parent then s.Parent = parent end
	if themeKey then
		Theme:Bind(s, "Color", themeKey)
	end
	return s
end

function Common.TextWidth(text, size)
	return TextService:GetTextSize(text, size or 12.5, Enum.Font.BuilderSans, Vector2.new(1000, 100)).X
end

-- Ripple: color del texto del botón (no blanco fijo)
function Common.Ripple(parent, x, y, colorKey)
	local size = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y)
	local color = Paint.C(colorKey or "Text")
	local dot = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = (parent.ZIndex or 1) + 1,
		Parent = parent,
	}, { Common.Corner(999) })

	Util.Tween(dot, {
		Size = UDim2.fromOffset(size * 4, size * 4),
		BackgroundTransparency = 1,
	}, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))

	task.delay(0.58, function()
		if dot and dot.Parent then
			dot:Destroy()
		end
	end)
end

-- Tooltip flotante (se parenta al ScreenGui para no ser recortado por scroll)
function Common.Tooltip(target, text, screen)
	if not screen or not text or text == "" then return end

	local label = Util.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Regular,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = text,
		ZIndex = 501,
	})
	Theme:Bind(label, "TextColor3", "Text")

	local tip = Util.Create("Frame", {
		Name = "VeilTooltip",
		Size = UDim2.fromOffset(180, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(36, 38, 45),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 500,
	}, {
		Common.Corner(6),
		Common.Stroke(nil, "Stroke2"),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 7),
			PaddingBottom = UDim.new(0, 7),
			PaddingLeft = UDim.new(0, 9),
			PaddingRight = UDim.new(0, 9),
		}),
		label,
	})

	local showConn, hideConn

	showConn = target.MouseEnter:Connect(function()
		tip.Parent = screen
		task.defer(function()
			if not tip.Parent then return end
			local abs = target.AbsolutePosition
			local size = target.AbsoluteSize
			local tw, th = tip.AbsoluteSize.X, tip.AbsoluteSize.Y
			local x = math.clamp(abs.X + size.X * 0.5 - tw * 0.5, 8, screen.AbsoluteSize.X - tw - 8)
			local y = abs.Y - th - 8
			if y < 6 then
				y = abs.Y + size.Y + 8
			end
			tip.Position = UDim2.fromOffset(x, y)
			tip.Visible = true
		end)
	end)

	hideConn = target.MouseLeave:Connect(function()
		tip.Visible = false
		tip.Parent = nil
	end)

	target.Destroying:Connect(function()
		if showConn then showConn:Disconnect() end
		if hideConn then hideConn:Disconnect() end
		if tip then tip:Destroy() end
	end)
end

-- Icono info con tooltip
function Common.Info(parent, tipText, screen)
	local btn = Util.Create("TextButton", {
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	})
	local ico, prop = Icons.Create(btn, "info", "i", 12)
	Theme:Bind(ico, prop, "Dim")
	if tipText and tipText ~= "" then
		Common.Tooltip(btn, tipText, screen)
	end
	return btn
end

-- Tags: risk / new / pro
local TAGS = {
	risk = { "Riesgo", "Warning" },
	new  = { "Nuevo",  "Accent" },
	pro  = { "Pro",    "Info" },
}

function Common.Tag(kind, customText)
	local info = TAGS[kind] or TAGS.new
	local lbl = Util.Create("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 15),
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		FontFace = Paint.Font.Mono,
		TextSize = 9,
		Text = string.upper(customText or info[1]),
	}, {
		Common.Corner(3),
		Util.Create("UIPadding", {
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
		}),
	})
	Theme:Bind(lbl, "TextColor3", info[2])
	Theme:Bind(lbl, "BackgroundColor3", info[2])
	return lbl
end

return Common
