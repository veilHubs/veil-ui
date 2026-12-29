-- Paint.lua · Veil UI
-- Maneja colores dependientes de estado y re-pinta al cambiar de tema

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local Paint = {}

Theme.__veilListeners = Theme.__veilListeners or {}
if not Theme.__veilHooked then
	Theme.__veilHooked = true
	local original = Theme.SetTheme
	Theme.SetTheme = function(self, name, ...)
		local result = original(self, name, ...)
		for _, fn in ipairs(Theme.__veilListeners) do
			task.spawn(fn)
		end
		return result
	end
end

function Paint.C(key)
	return Theme:Get(key)
end

function Paint.OnTheme(fn)
	table.insert(Theme.__veilListeners, fn)
end

function Paint.Set(object, props, animate)
	if animate then
		return Util.Tween(object, props)
	end
	for k, v in pairs(props) do
		object[k] = v
	end
end

Paint.Font = {
	Regular = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular),
	Medium = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
	SemiBold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold),
	Bold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
	Mono = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Regular),
}

return Paint
