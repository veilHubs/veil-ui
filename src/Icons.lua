-- Icons.lua · Veil UI
-- Registro de iconos compatible con assets individuales, spritesheets y nombres Lucide.

local Icons = {
	Map = {},
	Aliases = {},
}

local assetResolver

local DEFAULT_GLYPH_ALIASES = {
	["activity"] = "↗",
	["alert-circle"] = "!",
	["alert-triangle"] = "▲",
	["apple"] = "●",
	["archive"] = "▣",
	["arrow-down"] = "↓",
	["arrow-left"] = "←",
	["arrow-right"] = "→",
	["arrow-up"] = "↑",
	["badge"] = "◆",
	["bell"] = "◦",
	["book"] = "▤",
	["box"] = "□",
	["check"] = "✓",
	["chevron-down"] = "⌄",
	["chevron-left"] = "‹",
	["chevron-right"] = "›",
	["chevron-up"] = "⌃",
	["chevrons-up"] = "⌃",
	["circle"] = "○",
	["clock"] = "◷",
	["download"] = "↓",
	["eye"] = "◉",
	["gauge"] = "◴",
	["gear"] = "⚙",
	["heart"] = "♥",
	["house"] = "⌂",
	["info"] = "i",
	["layout-dashboard"] = "▦",
	["log-out"] = "⇥",
	["map-pin"] = "●",
	["menu"] = "☰",
	["minus"] = "−",
	["music"] = "♫",
	["plus"] = "+",
	["search"] = "⌕",
	["settings"] = "⚙",
	["skull"] = "☠",
	["star"] = "★",
	["sun"] = "☼",
	["swords"] = "⚔",
	["tag"] = "◇",
	["trash"] = "⌑",
	["upload"] = "↑",
	["user"] = "○",
	["wifi"] = "≋",
	["x"] = "×",
	["zap"] = "ϟ",
}

local ALIASES = {
	["alerttriangle"] = "alert-triangle",
	["alertcircle"] = "alert-circle",
	["chevronsup"] = "chevrons-up",
	["layoutdashboard"] = "layout-dashboard",
	["mappin"] = "map-pin",
	["logout"] = "log-out",
}

local function normalize(name)
	if typeof(name) ~= "string" then return nil end
	name = string.lower(name)
	name = name:gsub("[%s_]+", "-")
	name = name:gsub("([a-z0-9])([A-Z])", "%1-%2")
	name = name:gsub("%s+", "")
	name = ALIASES[name:gsub("-", "")] or name
	return name
end

function Icons.Normalize(name)
	return normalize(name)
end

function Icons.Register(map)
	if typeof(map) == "table" then
		for name, data in pairs(map) do
			local normalized = normalize(name)
			if normalized then
				Icons.Map[normalized] = data
			end
		end
	elseif typeof(map) == "string" then
		error("Icons.Register expects a table: { [name] = asset }", 2)
	end
end

function Icons.RegisterAlias(alias, name)
	local normalizedAlias = normalize(alias)
	local normalizedName = normalize(name)
	if normalizedAlias and normalizedName then
		Icons.Aliases[normalizedAlias] = normalizedName
	end

	function Icons.SetAssetResolver(resolver)
		assert(resolver == nil or type(resolver) == "function", "Icon asset resolver must be a function or nil")
		assetResolver = resolver
	end
end

function Icons.Resolve(name)
	local normalized = normalize(name)
	if not normalized then return nil end
	normalized = Icons.Aliases[normalized] or normalized
	local data = Icons.Map[normalized]
	if data then return normalized, data end
	local glyph = DEFAULT_GLYPH_ALIASES[normalized]
	if glyph then
		return normalized, { Glyph = glyph }
	end
	return nil
end

function Icons.Get(name)
	local _, data = Icons.Resolve(name)
	return data
end

function Icons.Has(name)
	return Icons.Resolve(name) ~= nil
end

function Icons.List()
	local names = {}
	local seen = {}
	for name in pairs(Icons.Map) do
		seen[name] = true
	end
	for name in pairs(DEFAULT_GLYPH_ALIASES) do
		seen[name] = true
	end
	for name in pairs(seen) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function Icons.Create(parent, name, fallbackText, size)
	size = size or 14
	local _, data = Icons.Resolve(name)

	if typeof(data) == "table" then
		if data.Glyph then
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromScale(0.5, 0.5)
			label.Text = data.Glyph
			label.FontFace = data.Font or Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Regular
			)
			label.TextSize = data.TextSize or math.max(10, size - 1)
			label.Parent = parent
			return label, "TextColor3", "TextTransparency"
		end

		local image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.Size = UDim2.fromOffset(size, size)
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Position = UDim2.fromScale(0.5, 0.5)
		local source = data.Image or data.Url or data.Asset or ""
		if assetResolver then
			source = assetResolver(name, source, data) or source
		end
		image.Image = source
		image.ImageRectOffset = data.RectOffset or Vector2.zero
		image.ImageRectSize = data.RectSize or Vector2.zero
		image.ImageColor3 = data.Color or Color3.new(1, 1, 1)
		image.ImageTransparency = data.Transparency or 0
		image.Parent = parent
		return image, "ImageColor3", "ImageTransparency"
	elseif typeof(data) == "string" and data ~= "" then
		local image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.Size = UDim2.fromOffset(size, size)
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Position = UDim2.fromScale(0.5, 0.5)
		local source = assetResolver and (assetResolver(name, data, data) or data) or data
		image.Image = source
		image.Parent = parent
		return image, "ImageColor3", "ImageTransparency"
	end

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Text = string.upper(string.sub(fallbackText or name or "?", 1, 1))
	label.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
	label.TextSize = math.max(10, size)
	label.Parent = parent
	return label, "TextColor3", "TextTransparency"
end

function Icons.CreateLabel(parent, name, fallbackText, size)
	local icon, colorProperty, transparencyProperty = Icons.Create(parent, name, fallbackText, size)
	return {
		Instance = icon,
		ColorProperty = colorProperty,
		TransparencyProperty = transparencyProperty,
	}
end

return Icons
