-- Theme.lua
-- Veil UI v1.2 - Theme system

local Theme = {}

Theme.Themes = {
	Veil = {
		Accent = Color3.fromRGB(200, 242, 90),
		AccentInk = Color3.fromRGB(17, 20, 10),
	},
	Ember = {
		Accent = Color3.fromRGB(255, 122, 69),
		AccentInk = Color3.fromRGB(26, 10, 3),
	},
	Ocean = {
		Accent = Color3.fromRGB(91, 157, 255),
		AccentInk = Color3.fromRGB(4, 11, 28),
	},
	Sakura = {
		Accent = Color3.fromRGB(255, 122, 182),
		AccentInk = Color3.fromRGB(28, 6, 18),
	},
}

Theme.Base = {
	Window = Color3.fromRGB(15, 16, 20),
	Sidebar = Color3.fromRGB(10, 11, 14),
	TopBar = Color3.fromRGB(10, 11, 14),
	StatusBar = Color3.fromRGB(10, 11, 14),
	Groupbox = Color3.fromRGB(26, 28, 33),
	Element = Color3.fromRGB(29, 31, 37),
	Hover = Color3.fromRGB(37, 39, 47),
	Pressed = Color3.fromRGB(45, 48, 57),
	Stroke = Color3.fromRGB(39, 42, 49),
	Stroke2 = Color3.fromRGB(51, 54, 63),
	Text = Color3.fromRGB(236, 237, 239),
	Muted = Color3.fromRGB(141, 145, 155),
	Dim = Color3.fromRGB(93, 97, 107),
	Success = Color3.fromRGB(52, 211, 153),
	Warning = Color3.fromRGB(245, 165, 36),
	Error = Color3.fromRGB(242, 85, 90),
	Info = Color3.fromRGB(110, 168, 254),
}

Theme.Current = "Veil"
Theme.Registry = setmetatable({}, { __mode = "k" })
Theme.Listeners = {}

function Theme:Get(key)
	if Theme.Themes[Theme.Current] and Theme.Themes[Theme.Current][key] then
		return Theme.Themes[Theme.Current][key]
	end
	return Theme.Base[key]
end

function Theme:Bind(object, property, key)
	if not Theme.Registry[object] then
		Theme.Registry[object] = {}
	end
	table.insert(Theme.Registry[object], { property = property, key = key })
	object[property] = Theme:Get(key)
end

function Theme:SetTheme(name)
	if not Theme.Themes[name] then return end
	if Theme.Current == name then return end
	Theme.Current = name
	for object, binds in pairs(Theme.Registry) do
		if object and object.Parent then
			for _, bind in ipairs(binds) do
				object[bind.property] = Theme:Get(bind.key)
			end
		end
	end
	for _, listener in ipairs(Theme.Listeners) do
		listener(name)
	end
end

function Theme:OnChanged(callback)
	assert(type(callback) == "function", "Theme:OnChanged expects a function")
	table.insert(Theme.Listeners, callback)
	local connected = true
	return function()
		if not connected then return end
		connected = false
		for index, listener in ipairs(Theme.Listeners) do
			if listener == callback then
				table.remove(Theme.Listeners, index)
				break
			end
		end
	end
end

return Theme
