-- Elements/Keybind.lua · Veil UI · Fase 4
-- Chip de tecla. Modos: Toggle / Hold / Always. Listening con "..."

local Theme = require(script.Parent.Parent.Theme)
local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Common = require(script.Parent.Common)

local Keybind = {}
Keybind.__index = Keybind

local SPECIAL = {
	[Enum.KeyCode.RightShift] = "RShift",
	[Enum.KeyCode.LeftShift] = "LShift",
	[Enum.KeyCode.RightControl] = "RCtrl",
	[Enum.KeyCode.LeftControl] = "LCtrl",
	[Enum.KeyCode.RightAlt] = "RAlt",
	[Enum.KeyCode.LeftAlt] = "LAlt",
	[Enum.KeyCode.Space] = "Space",
	[Enum.KeyCode.Escape] = "Esc",
	[Enum.KeyCode.Tab] = "Tab",
	[Enum.KeyCode.CapsLock] = "Caps",
	[Enum.KeyCode.Backspace] = "Back",
	[Enum.KeyCode.Return] = "Enter",
	[Enum.KeyCode.Delete] = "Del",
	[Enum.KeyCode.Insert] = "Ins",
	[Enum.KeyCode.Home] = "Home",
	[Enum.KeyCode.End] = "End",
	[Enum.KeyCode.PageUp] = "PgUp",
	[Enum.KeyCode.PageDown] = "PgDn",
	[Enum.KeyCode.MouseButton1] = "MB1",
	[Enum.KeyCode.MouseButton2] = "MB2",
	[Enum.KeyCode.MouseButton3] = "MB3",
}

local function keyName(kc)
	if not kc or kc == Enum.KeyCode.Unknown then return "None" end
	return SPECIAL[kc] or kc.Name
end

function Keybind.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, Keybind)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Keybind"
	self.Mode = config.Mode or "Toggle"
	if self.Mode ~= "Toggle" and self.Mode ~= "Hold" and self.Mode ~= "Always" then
		error("Keybind Mode must be Toggle, Hold, or Always")
	end
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self._listening = false
	self.Active = false
	self.Value = config.Default or Enum.KeyCode.Unknown

	local root = Util.Create("Frame", {
		Name = "Keybind",
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
	})
	self.Root = root

	local label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -60, 1, 0),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Text,
		Parent = root,
	})
	Theme:Bind(label, "TextColor3", "Text")

	-- Chip
	self.Chip = Util.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(44, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	}, {
		Common.Corner(4),
		Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})
	Theme:Bind(self.Chip, "BackgroundColor3", "Element")
	self.ChipStroke = Common.Stroke(self.Chip, "Stroke")

	self.ChipLabel = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		FontFace = Paint.Font.Mono,
		TextSize = 11,
		Text = keyName(self.Value),
		Parent = self.Chip,
	})
	Theme:Bind(self.ChipLabel, "TextColor3", "Text")

	self.Chip.Activated:Connect(function()
		self:_startListening()
	end)

	window:Track(Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_refreshChip()
		end
	end))

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)
	window:RegisterKeybind(self)

	return self
end

function Keybind:_startListening()
	self._listening = true
	self.ChipLabel.Text = "..."
	self.ChipStroke.Color = Paint.C("Accent")
	self._window:BeginKeybindCapture(self)
end

function Keybind:_stopListening()
	self._listening = false
	if self._window._capturingKeybind == self then
		self._window._capturingKeybind = nil
	end
	self:_refreshChip()
end

function Keybind:_refreshChip()
	self.ChipLabel.Text = keyName(self.Value)
	self.ChipStroke.Color = self._listening and Paint.C("Accent") or Paint.C("Stroke")
end

function Keybind:Set(kc)
	kc = kc or Enum.KeyCode.Unknown
	if kc == self.Value then return end
	if self.Mode == "Hold" then
		self:_setActive(false)
	end
	self.Value = kc
	self:_refreshChip()
	self:_notify()
end

function Keybind:_notify()
	local w = self._window
	if self.Flag then
		w.Flags = w.Flags or {}
		w.Flags[self.Flag] = self.Value
	end
	for _, fn in ipairs(self._handlers) do
		task.spawn(fn, self.Value)
	end
	if w._refreshKeybindList then
		w:_refreshKeybindList()
	end
end

function Keybind:_setActive(active)
	active = active == true
	if active == self.Active then return end
	self.Active = active
	if self.Callback then
		task.spawn(self.Callback, active)
	end
	if self._window._refreshKeybindList then
		self._window:_refreshKeybindList()
	end
end

function Keybind:_keyPressed()
	if self.Mode == "Toggle" then
		self:_setActive(not self.Active)
	elseif self.Mode == "Hold" then
		self:_setActive(true)
	end
end

function Keybind:_keyReleased()
	if self.Mode == "Hold" then
		self:_setActive(false)
	end
end

function Keybind:Get()
	return self.Value
end

function Keybind:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function Keybind:SetVisible(v)
	self.Root.Visible = v
end

return Keybind
