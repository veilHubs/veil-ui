-- Icons.lua · Veil UI
-- Registro de iconos Lucide. Si no hay asset, muestra la inicial.

local Icons = { Map = {} }

function Icons.Register(map)
	for name, data in pairs(map) do
		Icons.Map[name] = data
	end
end

function Icons.Get(name)
	if not name then return nil end
	return Icons.Map[name]
end

function Icons.Create(parent, name, fallbackText, size)
	size = size or 14
	local data = Icons.Get(name)
	if data then
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.Size = UDim2.fromOffset(size, size)
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.fromScale(0.5, 0.5)
		if typeof(data) == "table" then
			img.Image = data.Image
			img.ImageRectOffset = data.RectOffset or Vector2.zero
			img.ImageRectSize = data.RectSize or Vector2.zero
		else
			img.Image = data
		end
		img.Parent = parent
		return img, "ImageColor3", "ImageTransparency"
	end
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Text = string.upper(string.sub(fallbackText or name or "?", 1, 1))
	lbl.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
	lbl.TextSize = 12
	lbl.Parent = parent
	return lbl, "TextColor3", "TextTransparency"
end

return Icons
