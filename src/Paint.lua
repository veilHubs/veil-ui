-- Paint.lua · Veil UI
-- Maneja colores dependientes de estado y re-pinta al cambiar de tema

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local Paint = {}

function Paint.C(key)
	return Theme:Get(key)
end

function Paint.OnTheme(fn)
	return Theme:OnChanged(fn)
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
