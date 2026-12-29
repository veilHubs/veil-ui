-- example.lua · Veil UI · Fase 5
-- Pega esto como LocalScript junto a la carpeta src/.

local src = script.Parent:WaitForChild("src")
local Theme = require(src:WaitForChild("Theme"))
local Window = require(src:WaitForChild("Window"))
require(src:WaitForChild("WindowTabs"))(Window)
require(src:WaitForChild("Elements"):WaitForChild("Attach"))
local Notification = require(src:WaitForChild("Elements"):WaitForChild("Notification"))
Notification.Attach(Window)
local Search = require(src:WaitForChild("Elements"):WaitForChild("Search"))
Search.Attach(Window)
local Loader = require(src:WaitForChild("Elements"):WaitForChild("Loader"))
Loader.Attach(Window)
local Module = require(src:WaitForChild("Elements"):WaitForChild("Module"))

local win = Window.new({
	Title = "Veil Hub",
	SubTitle = "Blox Fruits · Premium",
	Size = UDim2.fromOffset(760, 500),
	ToggleKey = Enum.KeyCode.RightShift,
	Theme = "Veil",
})

win:AddSection("General")
win:AddTab({ Name = "Inicio", Icon = "layout-dashboard", Description = "Resumen de tu sesión", FullWidth = true })
local main = win:AddTab({ Name = "Main", Icon = "house", Description = "Farm automático y jugador" })
win:AddTab({ Name = "Combat", Icon = "swords", Description = "Módulos de combate", FullWidth = true })
win:AddTab({ Name = "Visuals", Icon = "eye", Badge = "NEW", Description = "ESP y mundo" })
win:AddTab({ Name = "Player", Icon = "user", Description = "Movimiento y servidor" })
win:AddSection("Sistema")
win:AddTab({ Name = "Settings", Icon = "settings", Description = "Interfaz y configs" })
win:AddSearch({ Placeholder = "Buscar en este tab..." })

-- Columna izquierda
local farm = main:AddTabbox({ Name = "Farm", Icon = "swords", Side = "Left" })
local nivel = farm:AddTab("Nivel")
local autoFarm = nivel:AddToggle("AutoFarm", {
	Text = "Auto Farm",
	Icon = "swords",
	Default = false,
	Tooltip = "Ataca a los NPCs de tu nivel.",
	Callback = function(on) print("AutoFarm", on) end,
})
nivel:AddDependency(autoFarm, function(dep)
	dep:AddSlider("FarmDistance", { Text = "Distancia", Min = 5, Max = 50, Default = 18, Suffix = " studs" })
	dep:AddDropdown("FarmMethod", { Text = "Método", Values = { "Arriba", "Detrás" }, Default = "Arriba" })
end)
nivel:AddDivider("Extras")
nivel:AddButton({ Text = "Teleport a la isla", Icon = "map-pin", Variant = "Primary", Callback = function() print("teleport") end })

local bosses = farm:AddTab("Bosses")
bosses:AddToggle("AutoBoss", { Text = "Auto Boss", Icon = "skull", Tag = "risk", Hint = "Pelea al boss cuando aparece." })

local frutas = farm:AddTab("Frutas")
frutas:AddToggle("Fruits", { Text = "Recolectar frutas", Icon = "apple", Default = true })
frutas:AddDivider("Frutas")

local killAura = Module.new(main, "KillAura", {
	Title = "Kill Aura",
	Description = "Golpea a todo enemigo en tu rango.",
	Icon = "zap",
	Default = false,
	Settings = function(moduleSettings)
		moduleSettings:AddSlider("Range", { Text = "Rango", Min = 5, Max = 40, Default = 15 })
		moduleSettings:AddToggle("Players", { Text = "Incluir jugadores" })
	end,
	Callback = function(on) print("KillAura", on) end,
})
killAura.Root.LayoutOrder = main:_nextOrder()
killAura.Root.Parent = main.Left

-- Columna derecha
local jugador = main:AddGroupbox({ Name = "Jugador", Icon = "user", Side = "Right" })
jugador:AddSlider("WalkSpeed", { Text = "WalkSpeed", Min = 16, Max = 200, Default = 16 })
jugador:AddToggle("InfJump", {
	Text = "Infinite Jump",
	Icon = "chevrons-up",
	Tag = "risk",
	Tooltip = "Salta sin límite de altura.",
	Callback = function(on) print("InfJump", on) end,
})

local estado = main:AddGroupbox({ Name = "Estado", Icon = "activity", Side = "Right" })
estado:AddLabel("Sesión: 00:42:18 · Beli ganados: 2.4M")
estado:AddParagraph({ Title = "Tip", Content = "Activa Auto Farm para desbloquear sus opciones dependientes." })
estado:AddDropdown("Metodo", {
	Text = "Método",
	Values = { "Arriba", "Detrás", "Abajo" },
	Default = "Arriba",
})
estado:AddTextBox("ConfigName", {
	Text = "Nombre de config",
	Placeholder = "farm-nocturno",
})
estado:AddKeybind("Fly", {
	Text = "Fly",
	Default = Enum.KeyCode.G,
	Mode = "Toggle",
})
estado:AddColorPicker("ESPColor", {
	Text = "Color ESP",
	Default = Color3.fromRGB(200, 242, 90),
})
estado:AddProgress({ Text = "Nivel 1240 → 1241", Value = 64 })
estado:AddStat({
	Label = "FPS",
	Value = 60,
	Unit = "",
	Icon = "gauge",
	History = { 40, 55, 48, 62, 58, 70, 65, 72 },
	Live = true,
	Sample = function()
		return math.floor(1 / game:GetService("RunService").RenderStepped:Wait())
	end,
})
estado:AddStat({
	Label = "Ping",
	Value = 48,
	Unit = "ms",
	Icon = "wifi",
	Live = false,
})
estado:AddImage({
	Title = "Veil Hub",
	Image = "rbxassetid://0",
})
estado:AddBanner({
	Kicker = "BLOX FRUITS · SEA 3",
	Title = "Bienvenido de vuelta",
	Subtitle = "Servidor 12/16",
	Actions = {
		{ Text = "Jugar", Variant = "Primary", Callback = function() end },
	},
})
estado:AddViewport({ Character = true })
estado:AddButton({
	Text = "Descargar UI",
	Icon = "log-out",
	Variant = "Danger",
	Confirm = true,
	Callback = function() print("unload") end,
})

win:SelectTab("Main")
win:Notify({
	Title = "Script falló",
	Content = "No se encontró la isla.",
	Type = "error",
	Duration = 6,
	Actions = {
		{ Text = "Reintentar", Variant = "Primary", Callback = function() end },
		{ Text = "Cerrar" },
	},
})
win:ShowLoader({
	Steps = { "Executor", "Juego", "Config", "UI" },
	Duration = 2.4,
	OnFinish = function()
		print("Loader terminado")
	end,
})

-- Cambio de tema de prueba
task.spawn(function()
	for _, name in ipairs({ "Ember", "Ocean", "Sakura", "Veil" }) do
		task.wait(3)
		Theme:SetTheme(name)
	end
end)
