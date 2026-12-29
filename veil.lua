-- Veil UI standalone library. Generated from src/*.lua; no Roblox ModuleScripts required.
local __modules = {
	['Elements.Attach'] = function(__require)
-- Elements/Attach.lua · Veil UI · Fase 3
-- Extiende Groupbox con AddButton, AddToggle, AddSlider, AddLabel, AddParagraph
-- Requerir UNA sola vez desde example.lua

local Groupbox = __require('Groupbox')
local Button = __require('Elements.Button')
local Toggle = __require('Elements.Toggle')
local Slider = __require('Elements.Slider')
local Text = __require('Elements.Text')
local Dropdown = __require('Elements.Dropdown')
local TextBox = __require('Elements.TextBox')
local Keybind = __require('Elements.Keybind')
local ColorPicker = __require('Elements.ColorPicker')
local Progress = __require('Elements.Progress')
local Dependency = __require('Elements.Dependency')
local Stat = __require('Elements.Stat')
local Image = __require('Elements.Image')
local Viewport = __require('Elements.Viewport')

function Groupbox:AddButton(config)
	local b = Button.new(self, config)
	self:_Add(b.Root, b.Text)
	return b
end

function Groupbox:AddToggle(flag, config)
	local t = Toggle.new(self, flag, config)
	self:_Add(t.Root, t.Text)
	return t
end

function Groupbox:AddSlider(flag, config)
	local s = Slider.new(self, flag, config)
	self:_Add(s.Root, s.Text)
	return s
end

function Groupbox:AddLabel(text)
	local l = Text.Label(self, text)
	self:_Add(l.Root, text)
	return l
end

function Groupbox:AddParagraph(config)
	config = config or {}
	local p = Text.Paragraph(self, config)
	self:_Add(p.Root, config.Title)
	return p
end

function Groupbox:AddDropdown(flag, config)
	local d = Dropdown.new(self, flag, config)
	self:_Add(d.Root, d.Text)
	return d
end

function Groupbox:AddTextBox(flag, config)
	local t = TextBox.new(self, flag, config)
	self:_Add(t.Root, t.Text)
	return t
end

function Groupbox:AddKeybind(flag, config)
	local keybind = Keybind.new(self, flag, config)
	self:_Add(keybind.Root, keybind.Text)
	return keybind
end

function Groupbox:AddColorPicker(flag, config)
	local colorPicker = ColorPicker.new(self, flag, config)
	self:_Add(colorPicker.Root, colorPicker.Text)
	return colorPicker
end

function Groupbox:AddProgress(config)
	local progress = Progress.new(self, config)
	self:_Add(progress.Root, progress.Text)
	return progress
end

function Groupbox:AddDependency(parentToggle, buildFn)
	local dependency = Dependency.new(self, parentToggle, buildFn)
	self:_Add(dependency.Root, nil, false)
	return dependency
end

function Groupbox:AddStat(config)
	local stat = Stat.new(self, config)
	self:_Add(stat.Root, stat.Label)
	return stat
end

function Groupbox:AddImage(config)
	local image = Image.new(self, config)
	self:_Add(image.Root, config and config.Title)
	return image
end

function Groupbox:AddBanner(config)
	local banner = Image.Banner(self, config)
	self:_Add(banner.Root, config and config.Title)
	return banner
end

function Groupbox:AddViewport(config)
	local viewport = Viewport.new(self, config)
	self:_Add(viewport.Root, "Viewport")
	return viewport
end

return Groupbox

	end,
	['Elements.Button'] = function(__require)
-- Elements/Button.lua · Veil UI · Fase 3
-- Normal / Primary / Danger + Confirm (2.5s)

local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Common = __require('Elements.Common')

local Button = {}
Button.__index = Button

local DANGER_TEXT = Color3.fromRGB(255, 142, 145)
local CONFIRM_TEXT = "¿Confirmar? Click otra vez"
local CONFIRM_TIME = 2.5

function Button.new(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Button)

	self.Text = config.Text or "Button"
	self.Variant = string.lower(config.Variant or "normal")
	self.Confirm = config.Confirm == true
	self.Callback = config.Callback
	self._state = "normal"
	self._hover = false
	self._armed = false
	self._token = nil
	self._textKey = (self.Variant == "primary" and "AccentInk") or (self.Variant == "danger" and "Error") or "Text"

	local btn = Util.Create("TextButton", {
		Name = "Button_" .. self.Text,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		ClipsDescendants = true,
		Text = "",
	}, { Common.Corner(6) })

	self.Root = btn
	self.Stroke = Common.Stroke(btn, nil, 1)

	if self.Variant == "primary" then
		self.Grad = Util.Create("UIGradient", { Rotation = 90, Parent = btn })
	end

	self.Label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		FontFace = Paint.Font.Medium,
		TextSize = 12.5,
		Text = self.Text,
		ZIndex = 2,
		Parent = btn,
	})

	if config.Icon and Icons.Get(config.Icon) then
		local tw = Common.TextWidth(self.Text, 12.5)
		local ico, prop = Icons.Create(btn, config.Icon, self.Text, 14)
		ico.ZIndex = 2
		ico.Position = UDim2.new(0.5, -(tw / 2 + 10), 0.5, 0)
		self.Icon = ico
		self.IconProp = prop
	end

	-- States
	btn.MouseEnter:Connect(function()
		self._hover = true
		if self._state == "normal" then
			self._state = "hover"
			self:_apply(true)
		end
	end)

	btn.MouseLeave:Connect(function()
		self._hover = false
		if self._state == "hover" then
			self._state = "normal"
			self:_apply(true)
		end
	end)

	btn.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
		if self._state ~= "armed" then
			self._state = "press"
			self:_apply(true)
		end
		local rel = input.Position - btn.AbsolutePosition
		Common.Ripple(btn, rel.X, rel.Y, self._textKey)
	end)

	btn.InputEnded:Connect(function(input)
		local t = input.UserInputType
		if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
		if self._state == "press" then
			self._state = self._hover and "hover" or "normal"
			self:_apply(true)
		end
	end)

	btn.Activated:Connect(function()
		self:_activate()
	end)

	self:_apply(false)
	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_apply(false)
		end
	end)

	return self
end

function Button:_apply(animate)
	local v, st = self.Variant, self._state
	local accent = Paint.C("Accent")
	local bg, bgT, strokeC, strokeT, textC, iconC

	if v == "primary" then
		local base = accent
		if st == "press" then
			base = accent:Lerp(Color3.new(0, 0, 0), 0.14)
		elseif st == "hover" then
			base = accent:Lerp(Color3.new(1, 1, 1), 0.1)
		end
		if self.Grad then
			self.Grad.Color = ColorSequence.new(base:Lerp(Color3.new(1, 1, 1), 0.18), base)
		end
		bg, bgT = Color3.new(1, 1, 1), 0
		strokeC, strokeT = base:Lerp(Color3.new(0, 0, 0), 0.2), 0
		textC = Paint.C("AccentInk")
		iconC = textC
	elseif v == "danger" then
		local err = Paint.C("Error")
		if st == "armed" then
			bg, bgT, strokeC, strokeT = err, 0, err, 0
			textC = Color3.fromRGB(26, 5, 6)
		else
			bg = err
			bgT = (st == "hover") and 0.88 or 0.94
			strokeC, strokeT = err, 0.7
			textC = DANGER_TEXT
		end
		iconC = textC
	else
		if st == "press" then
			bg, strokeC = Paint.C("Pressed"), accent
		elseif st == "hover" then
			bg, strokeC = Paint.C("Hover"), Paint.C("Stroke2")
		else
			bg, strokeC = Paint.C("Element"), Paint.C("Stroke")
		end
		bgT, strokeT = 0, 0
		textC = Paint.C("Text")
		iconC = (st == "press") and accent or Paint.C("Muted")
	end

	Paint.Set(self.Root, { BackgroundColor3 = bg, BackgroundTransparency = bgT }, animate)
	Paint.Set(self.Stroke, { Color = strokeC, Transparency = strokeT }, animate)
	Paint.Set(self.Label, { TextColor3 = textC }, animate)
	if self.Icon then
		Paint.Set(self.Icon, { [self.IconProp] = iconC }, animate)
	end
end

function Button:_activate()
	if self.Confirm and not self._armed then
		self._armed = true
		self._state = "armed"
		local token = {}
		self._token = token
		self.Label.Text = CONFIRM_TEXT
		if self.Icon then self.Icon.Visible = false end
		self:_apply(true)
		task.delay(CONFIRM_TIME, function()
			if self._token == token and self._armed then
				self:_disarm()
			end
		end)
		return
	end
	if self.Confirm then
		self:_disarm()
	end
	if self.Callback then
		task.spawn(self.Callback)
	end
end

function Button:_disarm()
	self._armed = false
	self._token = nil
	self._state = self._hover and "hover" or "normal"
	self.Label.Text = self.Text
	if self.Icon then self.Icon.Visible = true end
	self:_apply(true)
end

function Button:Fire()
	self:_activate()
end

function Button:SetText(text)
	self.Text = text
	if not self._armed then
		self.Label.Text = text
	end
end

function Button:SetVisible(v)
	self.Root.Visible = v
end

return Button

	end,
	['Elements.ColorPicker'] = function(__require)
-- Elements/ColorPicker.lua · Veil UI · Fase 4
-- Swatch + SV box + Hue slider + Hex. Devuelve Color3.

local UserInputService = game:GetService("UserInputService")
local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local function rgbToHex(c)
	return string.format("#%02X%02X%02X",
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5))
end

local function hexToRgb(hex)
	hex = hex:gsub("#", "")
	if #hex ~= 6 then return nil end
	local r = tonumber(hex:sub(1, 2), 16)
	local g = tonumber(hex:sub(3, 4), 16)
	local b = tonumber(hex:sub(5, 6), 16)
	if not (r and g and b) then return nil end
	return Color3.fromRGB(r, g, b)
end

function ColorPicker.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, ColorPicker)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Color"
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self._open = false
	self.Value = config.Default or Color3.fromRGB(200, 242, 90)
	if typeof(self.Value) ~= "Color3" then
		self.Value = Color3.fromRGB(200, 242, 90)
	end
	self._hue, self._saturation, self._value = self.Value:ToHSV()
	self._dragKind = nil
	self._dragInput = nil
	self._moveConnection = nil
	self._endConnection = nil

	local root = Util.Create("Frame", {
		Name = "ColorPicker",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	self.Root = root

	local row = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Parent = root,
	})

	local label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -40, 1, 0),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Text,
		Parent = row,
	})
	Theme:Bind(label, "TextColor3", "Text")

	self.Swatch = Util.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(30, 18),
		AutoButtonColor = false,
		Text = "",
		Parent = row,
	}, { Common.Corner(4) })
	self.Swatch.BackgroundColor3 = self.Value
	Common.Stroke(self.Swatch, "Stroke")

	self.Swatch.Activated:Connect(function()
		self:SetOpen(not self._open)
	end)

	-- Picker panel
	self.Panel = Util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = root,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
		Util.Create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }),
	})

	-- Saturation/value field
	self.SV = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 110),
		BackgroundTransparency = 1,
		Active = true,
		ClipsDescendants = true,
		Parent = self.Panel,
	}, { Common.Corner(6) })
	Common.Stroke(self.SV, "Stroke")
	self.SVHue = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = self.SV,
	})
	self.SVSaturation = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = self.SV,
	}, {
		Util.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
	self.SVValue = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = self.SV,
	}, {
		Util.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}),
	})
	self.SVMarker = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = self.SV,
	}, { Common.Corner(6), Common.Stroke(nil, "Accent", 1) })

	-- Hue bar
	self.Hue = Util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 10),
		BorderSizePixel = 0,
		Active = true,
		ClipsDescendants = true,
		Parent = self.Panel,
	}, { Common.Corner(5) })
	Util.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
		}),
		Parent = self.Hue,
	})
	self.HueMarker = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(4, 14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = self.Hue,
	}, { Common.Corner(2), Common.Stroke(nil, "AccentInk", 1) })

	-- Hex
	self.HexBox = Util.Create("TextBox", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 26),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		FontFace = Paint.Font.Mono,
		TextSize = 11,
		Text = rgbToHex(self.Value),
		Parent = self.Panel,
	}, {
		Common.Corner(4),
		Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})
	Theme:Bind(self.HexBox, "BackgroundColor3", "Element")
	Theme:Bind(self.HexBox, "TextColor3", "Text")
	Common.Stroke(self.HexBox, "Stroke")

	self.HexBox.FocusLost:Connect(function()
		local c = hexToRgb(self.HexBox.Text)
		if c then
			self:Set(c)
		else
			self.HexBox.Text = rgbToHex(self.Value)
		end
	end)

	local function setFromInput(kind, input)
		local target = kind == "sv" and self.SV or self.Hue
		local position = target.AbsolutePosition
		local size = target.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then return end
		local x = math.clamp((input.Position.X - position.X) / size.X, 0, 1)
		if kind == "sv" then
			local y = math.clamp((input.Position.Y - position.Y) / size.Y, 0, 1)
			self:_setHSV(self._hue, x, 1 - y)
		else
			self:_setHSV(x, self._saturation, self._value)
		end
	end

	local function stopDragging()
		self._dragKind = nil
		self._dragInput = nil
		if self._moveConnection then
			self._moveConnection:Disconnect()
			self._moveConnection = nil
		end
		if self._endConnection then
			self._endConnection:Disconnect()
			self._endConnection = nil
		end
	end

	local function beginDragging(kind, input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		stopDragging()
		self._dragKind = kind
		self._dragInput = input.UserInputType == Enum.UserInputType.Touch and input or nil
		setFromInput(kind, input)
		self._moveConnection = UserInputService.InputChanged:Connect(function(changedInput)
			if changedInput.UserInputType == Enum.UserInputType.MouseMovement
				or changedInput == self._dragInput then
				setFromInput(kind, changedInput)
			end
		end)
		self._endConnection = UserInputService.InputEnded:Connect(function(endedInput)
			if endedInput.UserInputType == Enum.UserInputType.MouseButton1
				or endedInput == self._dragInput then
				stopDragging()
			end
		end)
	end

	self.SV.InputBegan:Connect(function(input)
		beginDragging("sv", input)
	end)
	self.Hue.InputBegan:Connect(function(input)
		beginDragging("hue", input)
	end)
	self._stopDragging = stopDragging

	self:_refresh()

	self.Root.Destroying:Connect(function()
		stopDragging()
	end)

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_refresh()
		end
	end)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function ColorPicker:_refresh()
	self.Swatch.BackgroundColor3 = self.Value
	self.HexBox.Text = rgbToHex(self.Value)
	self.SVHue.BackgroundColor3 = Color3.fromHSV(self._hue, 1, 1)
	self.SVMarker.Position = UDim2.new(self._saturation, 0, 1 - self._value, 0)
	self.HueMarker.Position = UDim2.new(self._hue, 0, 0.5, 0)
end

function ColorPicker:_setHSV(hue, saturation, value)
	self._hue = math.clamp(hue, 0, 1)
	self._saturation = math.clamp(saturation, 0, 1)
	self._value = math.clamp(value, 0, 1)
	self.Value = Color3.fromHSV(self._hue, self._saturation, self._value)
	self:_refresh()
	self:_notify()
end

function ColorPicker:SetOpen(open)
	open = open == true
	self._open = open
	self.Panel.Visible = open
	if not open and self._stopDragging then
		self._stopDragging()
	end
end

function ColorPicker:Set(color)
	if typeof(color) ~= "Color3" then return end
	self.Value = color
	self._hue, self._saturation, self._value = color:ToHSV()
	self:_refresh()
	self:_notify()
end

function ColorPicker:_notify()
	local w = self._window
	if self.Flag then
		w.Flags = w.Flags or {}
		w.Flags[self.Flag] = self.Value
	end
	if self.Callback then
		task.spawn(self.Callback, self.Value)
	end
	for _, fn in ipairs(self._handlers) do
		task.spawn(fn, self.Value)
	end
end

function ColorPicker:Get()
	return self.Value
end

function ColorPicker:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function ColorPicker:SetVisible(v)
	self.Root.Visible = v
	if not v then self:SetOpen(false) end
end

return ColorPicker

	end,
	['Elements.Common'] = function(__require)
-- Elements/Common.lua · Veil UI · Fase 3
-- Utilidades compartidas: ripple (color del texto), tooltip, tags, stroke, corner

local TextService = game:GetService("TextService")
local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')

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

	end,
	['Elements.Dependency'] = function(__require)
-- Elements/Dependency.lua · Veil UI · Fase 5
-- Oculta los controles hijos hasta que su toggle padre esté activo.

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')
local Button = __require('Elements.Button')
local Toggle = __require('Elements.Toggle')
local Slider = __require('Elements.Slider')
local Dropdown = __require('Elements.Dropdown')
local TextBox = __require('Elements.TextBox')
local Keybind = __require('Elements.Keybind')
local ColorPicker = __require('Elements.ColorPicker')
local Progress = __require('Elements.Progress')
local Text = __require('Elements.Text')

local Dependency = {}
Dependency.__index = Dependency

function Dependency.new(groupbox, parentToggle, buildFn)
	local self = setmetatable({}, Dependency)
	self.Groupbox = groupbox
	self.Parent = parentToggle
	self._children = {}

	local root = Util.Create("Frame", {
		Name = "Dependency",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
		}),
	})
	self.Root = root

	self.Notice = Util.Create("TextLabel", {
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "ACTIVA '" .. string.upper(parentToggle.Text or "TOGGLE") .. "' PARA VER OPCIONES",
		Parent = root,
	})
	Theme:Bind(self.Notice, "TextColor3", "Dim")

	self.Stroke = Common.Stroke(root, "Stroke2")
	self.Stroke.Transparency = 0.4

	local function add(element)
		local gui = element.Root
		gui.LayoutOrder = #self._children + 1
		gui.Parent = root
		table.insert(self._children, gui)
		return element
	end

	local proxy = setmetatable({
		_Add = function(_, gui)
			gui.LayoutOrder = #self._children + 1
			gui.Parent = root
			table.insert(self._children, gui)
			return gui
		end,
		AddButton = function(_, config)
			return add(Button.new(groupbox, config))
		end,
		AddToggle = function(_, flag, config)
			return add(Toggle.new(groupbox, flag, config))
		end,
		AddSlider = function(_, flag, config)
			return add(Slider.new(groupbox, flag, config))
		end,
		AddDropdown = function(_, flag, config)
			return add(Dropdown.new(groupbox, flag, config))
		end,
		AddTextBox = function(_, flag, config)
			return add(TextBox.new(groupbox, flag, config))
		end,
		AddKeybind = function(_, flag, config)
			return add(Keybind.new(groupbox, flag, config))
		end,
		AddColorPicker = function(_, flag, config)
			return add(ColorPicker.new(groupbox, flag, config))
		end,
		AddProgress = function(_, config)
			return add(Progress.new(groupbox, config))
		end,
		AddLabel = function(_, text)
			return add(Text.Label(groupbox, text))
		end,
		AddParagraph = function(_, config)
			return add(Text.Paragraph(groupbox, config))
		end,
	}, { __index = groupbox })

	if buildFn then
		buildFn(proxy)
	end

	local function setEnabled(enabled)
		self.Notice.Visible = not enabled
		for _, child in ipairs(self._children) do
			child.Visible = enabled
		end
	end

	parentToggle:OnChanged(setEnabled)
	setEnabled(parentToggle:Get() == true)

	return self
end

function Dependency:SetVisible(visible)
	self.Root.Visible = visible
end

return Dependency

	end,
	['Elements.Dropdown'] = function(__require)
-- Elements/Dropdown.lua · Veil UI · Fase 4
-- Single / Multi. Buscador automático si hay >5 opciones.

local UserInputService = game:GetService("UserInputService")
local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Common = __require('Elements.Common')

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, Dropdown)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Dropdown"
	self.Multi = config.Multi == true
	self.Values = config.Values or config.Options or {}
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self._open = false
	self._search = ""
	self._positionConnections = {}
	self._outsideConnection = nil
	self._visibilityConnections = {}

	-- Default value
	if self.Multi then
		self.Value = config.Default or {}
		if typeof(self.Value) ~= "table" then self.Value = {} end
	else
		self.Value = config.Default or (self.Values[1] and (typeof(self.Values[1]) == "table" and self.Values[1].v or self.Values[1])) or ""
	end

	local root = Util.Create("Frame", {
		Name = "Dropdown",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	self.Root = root

	-- Label
	local label = Util.Create("TextLabel", {
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		FontFace = Paint.Font.Regular,
		TextSize = 11.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Text,
		Parent = root,
	})
	Theme:Bind(label, "TextColor3", "Muted")

	-- Field (closed)
	self.Field = Util.Create("TextButton", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	}, { Common.Corner(6) })
	Theme:Bind(self.Field, "BackgroundColor3", "Element")
	self.FieldStroke = Common.Stroke(self.Field, "Stroke")

	self.ValueLabel = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -36, 1, 0),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
		Parent = self.Field,
	})
	Theme:Bind(self.ValueLabel, "TextColor3", "Text")

	local chevron = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Bold,
		TextSize = 12,
		Text = "▼",
		Parent = self.Field,
	})
	Theme:Bind(chevron, "TextColor3", "Muted")
	self.Chevron = chevron

	-- Floating list, parented to the window so the page scroll does not clip it.
	self.List = Util.Create("ScrollingFrame", {
		Name = "DropdownPopup",
		Parent = window.Main,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(160, 0),
		BackgroundColor3 = Theme:Get("Element"),
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Theme:Get("Stroke2"),
		Active = true,
		ZIndex = 50,
	}, {
		Common.Corner(6),
		Common.Stroke(nil, "Stroke"),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 5),
			PaddingBottom = UDim.new(0, 5),
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
		}),
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
	})
	Theme:Bind(self.List, "BackgroundColor3", "Element")
	Theme:Bind(self.List, "ScrollBarImageColor3", "Stroke2")

	-- Search (only if many options)
	self.SearchBox = nil
	if #self.Values > 5 then
		self.SearchBox = Util.Create("TextBox", {
			LayoutOrder = 1,
			Size = UDim2.new(1, -4, 0, 26),
			BackgroundTransparency = 0,
			ClearTextOnFocus = false,
			FontFace = Paint.Font.Regular,
			TextSize = 11,
			PlaceholderText = "Buscar...",
			Text = "",
			ZIndex = 51,
			Parent = self.List,
		}, {
			Common.Corner(4),
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
		})
		Theme:Bind(self.SearchBox, "BackgroundColor3", "Window")
		Theme:Bind(self.SearchBox, "TextColor3", "Text")
		self.SearchBox.FocusLost:Connect(function()
			self._search = string.lower(self.SearchBox.Text)
			self:_rebuildList()
		end)
		self.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			self._search = string.lower(self.SearchBox.Text)
			self:_rebuildList()
		end)
	end

	self:_rebuildList()
	self:_refreshValue()

	self.Field.Activated:Connect(function()
		self:ToggleOpen()
	end)

	local function closeWhenHidden(gui)
		table.insert(self._visibilityConnections, gui:GetPropertyChangedSignal("Visible"):Connect(function()
			if not gui.Visible then self:SetOpen(false) end
		end))
	end
	closeWhenHidden(window.Main)
	closeWhenHidden(window.Content)
	if groupbox.Tab.Page then
		closeWhenHidden(groupbox.Tab.Page)
	end

	self.Root.Destroying:Connect(function()
		self:SetOpen(false)
		for _, connection in ipairs(self._visibilityConnections) do
			if connection.Connected then connection:Disconnect() end
		end
		table.clear(self._visibilityConnections)
	end)

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_refreshValue()
		end
	end)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function Dropdown:_isSelected(val)
	if self.Multi then
		for _, v in ipairs(self.Value) do
			if v == val then return true end
		end
		return false
	end
	return self.Value == val
end

function Dropdown:_rebuildList()
	-- Clear old options (keep search if present)
	for _, child in ipairs(self.List:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local order = self.SearchBox and 2 or 1
	local optionCount = 0
	for i, raw in ipairs(self.Values) do
		local val = typeof(raw) == "table" and raw.v or raw
		local meta = typeof(raw) == "table" and raw.meta or nil
		local iconName = typeof(raw) == "table" and (raw.icon or raw.Icon) or nil
		local display = tostring(val)

		if self._search ~= "" and not string.find(string.lower(display), self._search, 1, true) then
			continue
		end

		local btn = Util.Create("TextButton", {
			LayoutOrder = order,
			Size = UDim2.new(1, -4, 0, 26),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 51,
			Parent = self.List,
		})
		order += 1
		optionCount += 1

		local textOffset = 10
		if iconName and Icons.Get(iconName) then
			local iconHolder = Util.Create("Frame", {
				Position = UDim2.fromOffset(8, 6),
				Size = UDim2.fromOffset(14, 14),
				BackgroundTransparency = 1,
				ZIndex = 52,
				Parent = btn,
			})
			local icon, colorProperty = Icons.Create(iconHolder, iconName, display, 13)
			icon.ZIndex = 53
			Theme:Bind(icon, colorProperty, "Muted")
			textOffset = 28
		end

		local lbl = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(textOffset, 0),
			Size = UDim2.new(1, -textOffset - 30, 1, 0),
			FontFace = Paint.Font.Regular,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = display,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 52,
			Parent = btn,
		})
		Theme:Bind(lbl, "TextColor3", "Text")

		if meta then
			local m = Util.Create("TextLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -28, 0.5, 0),
				Size = UDim2.fromOffset(60, 14),
				BackgroundTransparency = 1,
				FontFace = Paint.Font.Mono,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
				Text = meta,
				ZIndex = 52,
				Parent = btn,
			})
			Theme:Bind(m, "TextColor3", "Dim")
		end

		local check = Util.Create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Bold,
			TextSize = 12,
			Text = self:_isSelected(val) and "✓" or "",
			ZIndex = 52,
			Parent = btn,
		})
		Theme:Bind(check, "TextColor3", "Accent")

		btn.MouseEnter:Connect(function()
			btn.BackgroundTransparency = 0
			btn.BackgroundColor3 = Paint.C("Hover")
		end)
		btn.MouseLeave:Connect(function()
			btn.BackgroundTransparency = 1
		end)

		btn.Activated:Connect(function()
			self:_select(val)
		end)
	end

	if optionCount == 0 then
		Util.Create("TextLabel", {
			LayoutOrder = order,
			Size = UDim2.new(1, -4, 0, 26),
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Regular,
			Text = self._search ~= "" and "Sin resultados" or "Sin opciones",
			TextColor3 = Theme:Get("Dim"),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 51,
			Parent = self.List,
		})
	end

	local searchHeight = self.SearchBox and 28 or 0
	local visibleRows = math.max(optionCount, 1)
	self._popupHeight = math.clamp(searchHeight + visibleRows * 28 + 12, 42, 156)
	if self._open then
		self:_positionList()
	end
end

function Dropdown:_select(val)
	if self.Multi then
		local found = false
		local new = {}
		for _, v in ipairs(self.Value) do
			if v == val then
				found = true
			else
				table.insert(new, v)
			end
		end
		if not found then
			table.insert(new, val)
		end
		self.Value = new
	else
		self.Value = val
		self:SetOpen(false)
	end
	self:_refreshValue()
	self:_rebuildList()
	self:_notify()
end

function Dropdown:_refreshValue()
	if self.Multi then
		if #self.Value == 0 then
			self.ValueLabel.Text = "Ninguno"
		elseif #self.Value <= 2 then
			self.ValueLabel.Text = table.concat(self.Value, ", ")
		else
			self.ValueLabel.Text = #self.Value .. " seleccionados"
		end
	else
		self.ValueLabel.Text = tostring(self.Value)
	end
end

function Dropdown:_notify()
	local w = self._window
	if self.Flag then
		w.Flags = w.Flags or {}
		w.Flags[self.Flag] = self.Value
	end
	if self.Callback then
		task.spawn(self.Callback, self.Value)
	end
	for _, fn in ipairs(self._handlers) do
		task.spawn(fn, self.Value)
	end
end

function Dropdown:SetOpen(open)
	open = open == true
	if self._open == open then
		if open then self:_positionList() end
		return
	end

	self._open = open
	if open then
		local window = self._window
		if window._openDropdown and window._openDropdown ~= self then
			window._openDropdown:SetOpen(false)
		end
		window._openDropdown = self
		self.List.Visible = true
		self.List.CanvasPosition = Vector2.zero
		self:_positionList()
		self:_watchPosition()
		self._outsideConnection = UserInputService.InputBegan:Connect(function(input)
			if not self._open then return end
			local inputType = input.UserInputType
			if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then return end
			if not self:_containsPoint(self.Field, input.Position)
				and not self:_containsPoint(self.List, input.Position) then
				self:SetOpen(false)
			end
		end)
	else
		self.List.Visible = false
		self:_clearPositionWatch()
		if self._outsideConnection then
			self._outsideConnection:Disconnect()
			self._outsideConnection = nil
		end
		if self._window._openDropdown == self then
			self._window._openDropdown = nil
		end
	end
	self.FieldStroke.Color = open and Paint.C("Accent") or Paint.C("Stroke")
	Util.Tween(self.Chevron, { Rotation = open and 180 or 0 })
end

function Dropdown:_containsPoint(gui, point)
	local position = gui.AbsolutePosition
	local size = gui.AbsoluteSize
	return point.X >= position.X and point.X <= position.X + size.X
		and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

function Dropdown:_positionList()
	local window = self._window
	local main = window.Main
	local scale = window.Scale and window.Scale.Scale or 1
	local mainPosition = main.AbsolutePosition
	local mainSize = main.AbsoluteSize
	local fieldPosition = self.Field.AbsolutePosition
	local fieldSize = self.Field.AbsoluteSize
	local width = math.min(fieldSize.X / scale, mainSize.X / scale - 8)
	local popupHeight = self._popupHeight or 42
	local x = math.clamp((fieldPosition.X - mainPosition.X) / scale, 4, mainSize.X / scale - width - 4)
	local y = (fieldPosition.Y + fieldSize.Y - mainPosition.Y) / scale + 2
	local usableBottom = mainSize.Y / scale - 26
	if y + popupHeight > usableBottom then
		y = math.max(4, (fieldPosition.Y - mainPosition.Y) / scale - popupHeight - 2)
	end
	self.List.Position = UDim2.fromOffset(x, y)
	self.List.Size = UDim2.fromOffset(width, popupHeight)
end

function Dropdown:_watchPosition()
	self:_clearPositionWatch()
	local function update()
		if self._open then self:_positionList() end
	end
	local window = self._window
	local signals = {
		self.Field:GetPropertyChangedSignal("AbsolutePosition"),
		self.Field:GetPropertyChangedSignal("AbsoluteSize"),
		window.Main:GetPropertyChangedSignal("AbsolutePosition"),
		window.Main:GetPropertyChangedSignal("AbsoluteSize"),
		window.Scale:GetPropertyChangedSignal("Scale"),
	}
	for _, signal in ipairs(signals) do
		table.insert(self._positionConnections, signal:Connect(update))
	end
end

function Dropdown:_clearPositionWatch()
	for _, connection in ipairs(self._positionConnections) do
		if connection.Connected then connection:Disconnect() end
	end
	table.clear(self._positionConnections)
end

function Dropdown:ToggleOpen()
	self:SetOpen(not self._open)
end

function Dropdown:Set(value)
	self.Value = value
	self:_refreshValue()
	self:_rebuildList()
	self:_notify()
end

function Dropdown:Get()
	return self.Value
end

function Dropdown:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function Dropdown:SetVisible(v)
	self.Root.Visible = v
	if not v then self:SetOpen(false) end
end

return Dropdown

	end,
	['Elements.Image'] = function(__require)
-- Elements/Image.lua · Veil UI
-- Cuadro de imagen (84px, Crop) y banner de inicio (128px).

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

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

	end,
	['Elements.Keybind'] = function(__require)
-- Elements/Keybind.lua · Veil UI · Fase 4
-- Chip de tecla. Modos: Toggle / Hold / Always. Listening con "..."

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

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

	end,
	['Elements.Loader'] = function(__require)
-- Elements/Loader.lua · Veil UI · Fase 5
-- Pantalla de carga con logo, barra y pasos.

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

local Loader = {}

function Loader.Show(window, config)
	config = config or {}
	local steps = config.Steps or { "Executor", "Juego", "Config", "UI" }
	local duration = math.max(config.Duration or 2.4, 0)
	local onFinish = config.OnFinish

	local overlay = Util.Create("Frame", {
		Name = "Loader",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 100,
		Parent = window.ScreenGui,
	})

	local card = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(280, 160),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ZIndex = 101,
		Parent = overlay,
	}, { Common.Corner(12) })
	Theme:Bind(card, "BackgroundColor3", "Window")
	Common.Stroke(card, "Stroke")

	local logo = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 18),
		Size = UDim2.fromOffset(42, 42),
		BackgroundColor3 = Paint.C("Accent"),
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = card,
	}, { Common.Corner(10) })
	Util.Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "V",
		TextColor3 = Paint.C("AccentInk"),
		FontFace = Paint.Font.Bold,
		TextSize = 20,
		ZIndex = 103,
		Parent = logo,
	})

	Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 68),
		Size = UDim2.fromOffset(200, 18),
		BackgroundTransparency = 1,
		Text = window.Title or "Veil Hub",
		FontFace = Paint.Font.SemiBold,
		TextSize = 15,
		TextColor3 = Paint.C("Text"),
		ZIndex = 102,
		Parent = card,
	})

	local barBg = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 98),
		Size = UDim2.fromOffset(200, 4),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 102,
		Parent = card,
	}, { Common.Corner(2) })
	Theme:Bind(barBg, "BackgroundColor3", "Stroke")

	local bar = Util.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Paint.C("Accent"),
		BorderSizePixel = 0,
		ZIndex = 103,
		Parent = barBg,
	}, { Common.Corner(2) })

	local stepsFrame = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 114),
		Size = UDim2.fromOffset(200, 20),
		BackgroundTransparency = 1,
		ZIndex = 102,
		Parent = card,
	}, {
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 12),
		}),
	})

	local stepLabels = {}
	for i, name in ipairs(steps) do
		local label = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 16),
			FontFace = Paint.Font.Mono,
			TextSize = 9.5,
			Text = name,
			TextColor3 = Paint.C("Dim"),
			ZIndex = 103,
			Parent = stepsFrame,
		})
		stepLabels[i] = label
	end

	task.spawn(function()
		local stepCount = #steps
		if stepCount > 0 then
			local stepTime = duration / stepCount
			for i = 1, stepCount do
				local target = i / stepCount
				Util.Tween(bar, {
					Size = UDim2.new(target, 0, 1, 0),
				}, TweenInfo.new(stepTime * 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
				stepLabels[i].TextColor3 = Paint.C("Accent")
				task.wait(stepTime)
			end
		else
			task.wait(duration)
		end

		task.wait(0.2)
		Util.Tween(overlay, { BackgroundTransparency = 1 }, TweenInfo.new(0.4))
		Util.Tween(card, { BackgroundTransparency = 1 }, TweenInfo.new(0.4))
		task.wait(0.45)
		overlay:Destroy()

		if onFinish then
			task.spawn(onFinish)
		end
	end)

	return overlay
end

function Loader.Attach(Window)
	function Window:ShowLoader(config)
		return Loader.Show(self, config)
	end
end

return Loader

	end,
	['Elements.Module'] = function(__require)
-- Elements/Module.lua · Veil UI · Fase 5
-- Tarjeta de módulo con toggle y ajustes expandibles.

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Common = __require('Elements.Common')
local Button = __require('Elements.Button')
local Toggle = __require('Elements.Toggle')
local Slider = __require('Elements.Slider')
local Dropdown = __require('Elements.Dropdown')
local TextBox = __require('Elements.TextBox')
local Keybind = __require('Elements.Keybind')
local ColorPicker = __require('Elements.ColorPicker')
local Progress = __require('Elements.Progress')
local Text = __require('Elements.Text')

local Module = {}
Module.__index = Module

function Module.new(tab, flag, config)
	config = config or {}
	local self = setmetatable({}, Module)
	local window = tab.Window

	self.Flag = flag
	self.Title = config.Title or flag or "Module"
	self.Description = config.Description or ""
	self.Icon = config.Icon
	self.Value = config.Default == true
	self.Callback = config.Callback
	self._handlers = {}
	self._expanded = false
	self._window = window
	self.Tab = tab
	self._settingsOrder = 0

	local root = Util.Create("Frame", {
		Name = "Module_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, {
		Common.Corner(8),
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	Theme:Bind(root, "BackgroundColor3", "Groupbox")
	self.Stroke = Common.Stroke(root, "Stroke")
	self.Root = root

	local header = Util.Create("TextButton", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	})

	local tile = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BorderSizePixel = 0,
		Parent = header,
	}, { Common.Corner(6) })
	self.Tile = tile
	self.TileStroke = Common.Stroke(tile, "Stroke")
	if self.Icon and Icons.Get(self.Icon) then
		local icon, colorProperty = Icons.Create(tile, self.Icon, self.Title, 16)
		self.IconObj = icon
		self.IconProp = colorProperty
	else
		local fallback = Util.Create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = string.upper(string.sub(self.Title, 1, 1)),
			FontFace = Paint.Font.Bold,
			TextSize = 14,
			Parent = tile,
		})
		Theme:Bind(fallback, "TextColor3", "Muted")
	end

	local textBlock = Util.Create("Frame", {
		Position = UDim2.fromOffset(50, 6),
		Size = UDim2.new(1, -110, 1, -12),
		BackgroundTransparency = 1,
		Parent = header,
	})
	local title = Util.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.SemiBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Title,
		Parent = textBlock,
	})
	Theme:Bind(title, "TextColor3", "Text")
	if self.Description ~= "" then
		local description = Util.Create("TextLabel", {
			Position = UDim2.fromOffset(0, 16),
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Regular,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = self.Description,
			Parent = textBlock,
		})
		Theme:Bind(description, "TextColor3", "Dim")
	end

	self.Gear = Util.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -42, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "⚙",
		FontFace = Paint.Font.Regular,
		TextSize = 14,
		Parent = header,
	})
	Theme:Bind(self.Gear, "TextColor3", "Muted")
	if not config.Settings then
		self.Gear.Visible = false
	end

	self.Track = Util.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(28, 16),
		BorderSizePixel = 0,
		Parent = header,
	}, { Common.Corner(8) })
	self.Knob = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		Parent = self.Track,
	}, { Common.Corner(6) })

	self.Body = Util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		Parent = root,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		Util.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	header.Activated:Connect(function()
		self:Set(not self.Value)
	end)
	self.Gear.Activated:Connect(function()
		self:ToggleExpand()
	end)

	self:_apply(false)
	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_apply(false)
		end
	end)

	if config.Settings then
		local function add(element)
			self._settingsOrder += 1
			element.Root.LayoutOrder = self._settingsOrder
			element.Root.Parent = self.Body
			return element
		end

		local proxy = {
			AddButton = function(_, cfg)
				return add(Button.new({ Tab = tab }, cfg))
			end,
			AddToggle = function(_, childFlag, cfg)
				return add(Toggle.new({ Tab = tab }, childFlag, cfg))
			end,
			AddSlider = function(_, childFlag, cfg)
				return add(Slider.new({ Tab = tab }, childFlag, cfg))
			end,
			AddDropdown = function(_, childFlag, cfg)
				return add(Dropdown.new({ Tab = tab }, childFlag, cfg))
			end,
			AddTextBox = function(_, childFlag, cfg)
				return add(TextBox.new({ Tab = tab }, childFlag, cfg))
			end,
			AddKeybind = function(_, childFlag, cfg)
				return add(Keybind.new({ Tab = tab }, childFlag, cfg))
			end,
			AddColorPicker = function(_, childFlag, cfg)
				return add(ColorPicker.new({ Tab = tab }, childFlag, cfg))
			end,
			AddProgress = function(_, cfg)
				return add(Progress.new({ Tab = tab }, cfg))
			end,
			AddLabel = function(_, text)
				return add(Text.Label({ Tab = tab }, text))
			end,
			AddParagraph = function(_, cfg)
				return add(Text.Paragraph({ Tab = tab }, cfg))
			end,
		}
		config.Settings(proxy)
	end

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function Module:_apply(animate)
	local on = self.Value
	local accent = Paint.C("Accent")
	Paint.Set(self.Track, {
		BackgroundColor3 = on and accent or Paint.C("Pressed"),
	}, animate)
	Paint.Set(self.Knob, {
		Position = UDim2.new(0, on and 14 or 2, 0.5, 0),
		BackgroundColor3 = on and Paint.C("AccentInk") or Paint.C("Muted"),
	}, animate)
	Paint.Set(self.Tile, {
		BackgroundColor3 = on and accent or Paint.C("Element"),
		BackgroundTransparency = on and 0.85 or 0,
	}, animate)
	Paint.Set(self.TileStroke, {
		Color = on and accent or Paint.C("Stroke"),
		Transparency = on and 0.5 or 0,
	}, animate)
	if self.IconObj then
		Paint.Set(self.IconObj, {
			[self.IconProp] = on and accent or Paint.C("Muted"),
		}, animate)
	end
	Paint.Set(self.Stroke, {
		Color = on and accent or Paint.C("Stroke"),
		Transparency = on and 0.4 or 0,
	}, animate)
end

function Module:Set(value)
	value = value == true
	if value == self.Value then return end
	self.Value = value
	self:_apply(true)

	local window = self._window
	if self.Flag then
		window.Flags = window.Flags or {}
		window.Flags[self.Flag] = value
	end
	if self.Callback then
		task.spawn(self.Callback, value)
	end
	for _, handler in ipairs(self._handlers) do
		task.spawn(handler, value)
	end
end

function Module:ToggleExpand()
	self._expanded = not self._expanded
	self.Body.Visible = self._expanded
	Util.Tween(self.Gear, {
		Rotation = self._expanded and 90 or 0,
	})
end

function Module:Get()
	return self.Value
end

function Module:OnChanged(handler)
	table.insert(self._handlers, handler)
end

function Module:SetVisible(visible)
	self.Root.Visible = visible
end

return Module

	end,
	['Elements.Notification'] = function(__require)
-- Elements/Notification.lua · Veil UI
-- Toast 300px. Ícono de tipo, título, texto, hasta 2 botones y barra de tiempo.

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Common = __require('Elements.Common')

local Notification = {}
Notification.__index = Notification

local TYPES = {
	info = { color = "Info", icon = "info" },
	success = { color = "Success", icon = "check" },
	warning = { color = "Warning", icon = "alert-triangle" },
	error = { color = "Error", icon = "alert-circle" },
}

local function fadeOut(root)
	local function fade(object)
		local properties = {}
		if object:IsA("GuiObject") then
			properties.BackgroundTransparency = 1
			if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
				properties.TextTransparency = 1
			elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
				properties.ImageTransparency = 1
			end
		elseif object:IsA("UIStroke") then
			properties.Transparency = 1
		end
		if next(properties) then
			Util.Tween(object, properties, TweenInfo.new(0.22))
		end
	end

	fade(root)
	for _, descendant in ipairs(root:GetDescendants()) do
		fade(descendant)
	end
end

function Notification.new(window, config)
	config = config or {}
	local self = setmetatable({}, Notification)

	self.Title = config.Title or "Notificación"
	self.Content = config.Content or ""
	self.Type = string.lower(config.Type or "info")
	self.Duration = config.Duration or 4
	self.Window = window
	self._closed = false
	self._token = {}
	window._notifications = window._notifications or {}
	window._notificationOrder = (window._notificationOrder or 0) + 1

	local info = TYPES[self.Type] or TYPES.info
	local accent = Paint.C(info.color)

	if not window._notifContainer then
		window._notifContainer = Util.Create("Frame", {
			Name = "Notifications",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -18, 1, -18),
			Size = UDim2.fromOffset(300, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Parent = window.ScreenGui,
		}, {
			Util.Create("UIListLayout", {
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
			}),
		})
	end

	local toast = Util.Create("Frame", {
		Name = "Toast",
		LayoutOrder = window._notificationOrder,
		Size = UDim2.fromOffset(300, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = window._notifContainer,
	}, {
		Common.Corner(10),
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0) }),
	})
	Theme:Bind(toast, "BackgroundColor3", "Window")
	Common.Stroke(toast, "Stroke")
	self.Root = toast
	table.insert(window._notifications, self)
	while #window._notifications > 5 do
		window._notifications[1]:Close()
	end

	local body = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = toast,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		Util.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local row = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = body,
	})

	local iconTile = Util.Create("Frame", {
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		Parent = row,
	}, { Common.Corner(7) })
	iconTile.BackgroundColor3 = accent
	local icon, colorProperty = Icons.Create(iconTile, info.icon, "!", 16)
	icon[colorProperty] = accent

	local textColumn = Util.Create("Frame", {
		Position = UDim2.fromOffset(41, 0),
		Size = UDim2.new(1, -64, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		Util.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local title = Util.Create("TextLabel", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.SemiBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = self.Title,
		Parent = textColumn,
	})
	Theme:Bind(title, "TextColor3", "Text")

	if self.Content ~= "" then
		local copy = Util.Create("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Regular,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = self.Content,
			Parent = textColumn,
		})
		Theme:Bind(copy, "TextColor3", "Muted")
	end

	local close = Util.Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "×",
		FontFace = Paint.Font.Regular,
		TextSize = 16,
		Parent = row,
	})
	Theme:Bind(close, "TextColor3", "Dim")
	close.Activated:Connect(function()
		self:Close()
	end)

	local actions = config.Actions
	if type(actions) == "table" and #actions > 0 then
		local actionRow = Util.Create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundTransparency = 1,
			Parent = body,
		}, {
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 41) }),
			Util.Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		for i = 1, math.min(2, #actions) do
			local action = actions[i]
			local variant = string.lower(action.Variant or action[2] or "normal")
			local label = action.Text or action[1] or "Ok"
			local callback = action.Callback or action[3]
			local button = Util.Create("TextButton", {
				LayoutOrder = i,
				Size = UDim2.fromOffset(0, 24),
				AutomaticSize = Enum.AutomaticSize.X,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Text = label,
				FontFace = Paint.Font.Medium,
				TextSize = 11,
				Parent = actionRow,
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
				if callback then
					task.spawn(callback)
				end
				self:Close()
			end)
		end
	end

	local barBackground = Util.Create("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0,
		Parent = toast,
	})
	Theme:Bind(barBackground, "BackgroundColor3", "Pressed")

	local bar = Util.Create("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = accent,
		BorderSizePixel = 0,
		Parent = barBackground,
	})
	self._bar = bar

	if self.Duration > 0 then
		Util.Tween(bar, { Size = UDim2.new(0, 0, 1, 0) }, TweenInfo.new(self.Duration, Enum.EasingStyle.Linear))
		local token = self._token
		task.delay(self.Duration, function()
			if self._token == token then
				self:Close()
			end
		end)
	end

	return self
end

function Notification:Close()
	if self._closed then return end
	self._closed = true
	self._token = nil
	local notifications = self.Window and self.Window._notifications
	if notifications then
		for index, notification in ipairs(notifications) do
			if notification == self then
				table.remove(notifications, index)
				break
			end
		end
	end
	local toast = self.Root
	if not toast or not toast.Parent then return end
	fadeOut(toast)
	task.delay(0.24, function()
		if toast.Parent then
			toast:Destroy()
		end
	end)
end

function Notification.Attach(Window)
	function Window:Notify(config)
		return Notification.new(self, config)
	end
end

return Notification

	end,
	['Elements.Progress'] = function(__require)
-- Elements/Progress.lua · Veil UI · Fase 4
-- Barra de progreso con label y valor %. Tween 0.3s Linear.

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

local Progress = {}
Progress.__index = Progress

function Progress.new(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Progress)

	self.Text = config.Text or "Progreso"
	self.Value = math.clamp(config.Value or 0, 0, 100)
	self.Live = config.Live == true

	local root = Util.Create("Frame", {
		Name = "Progress",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	self.Root = root

	local header = Util.Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Parent = root,
	})

	local label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -40, 1, 0),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Text,
		Parent = header,
	})
	Theme:Bind(label, "TextColor3", "Text")

	self.Percent = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(36, 16),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = math.floor(self.Value) .. "%",
		Parent = header,
	})
	Theme:Bind(self.Percent, "TextColor3", "Muted")

	local track = Util.Create("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 6),
		BorderSizePixel = 0,
		Parent = root,
	}, { Common.Corner(3) })
	Theme:Bind(track, "BackgroundColor3", "Pressed")

	self.Fill = Util.Create("Frame", {
		Size = UDim2.new(self.Value / 100, 0, 1, 0),
		BorderSizePixel = 0,
		Parent = track,
	}, { Common.Corner(3) })
	Theme:Bind(self.Fill, "BackgroundColor3", "Accent")

	return self
end

function Progress:Set(value)
	value = math.clamp(value or 0, 0, 100)
	self.Value = value
	self.Percent.Text = math.floor(value) .. "%"
	Util.Tween(self.Fill, { Size = UDim2.new(value / 100, 0, 1, 0) }, TweenInfo.new(0.3, Enum.EasingStyle.Linear))
end

function Progress:Get()
	return self.Value
end

function Progress:SetVisible(v)
	self.Root.Visible = v
end

return Progress

	end,
	['Elements.Search'] = function(__require)
-- Elements/Search.lua · Veil UI · Fase 5
-- Barra de búsqueda por texto para los elementos del tab activo.

local UserInputService = game:GetService("UserInputService")
local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Common = __require('Elements.Common')

local Search = {}
Search.__index = Search

function Search.new(window, config)
	config = config or {}
	local self = setmetatable({}, Search)
	self.Window = window
	self.Query = ""

	local parent = window.TopBar or window.ContentHeader
	if not parent then return self end

	local bar = Util.Create("Frame", {
		Name = "SearchBar",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -78, 0.5, 0),
		Size = UDim2.fromOffset(190, 28),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = parent,
	}, { Common.Corner(6) })
	Theme:Bind(bar, "BackgroundColor3", "Element")
	self.Stroke = Common.Stroke(bar, "Stroke")
	self.Root = bar

	local iconHolder = Util.Create("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromOffset(8, 7),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = bar,
	})
	local icon, iconColorProperty = Icons.Create(iconHolder, "search", "?", 14)
	icon.ZIndex = 5
	Theme:Bind(icon, iconColorProperty, "Dim")

	self.Input = Util.Create("TextBox", {
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -62, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = Paint.Font.Regular,
		TextSize = 12,
		PlaceholderText = config.Placeholder or "Buscar...",
		Text = "",
		ZIndex = 4,
		Parent = bar,
	})
	Theme:Bind(self.Input, "TextColor3", "Text")
	Theme:Bind(self.Input, "PlaceholderColor3", "Dim")

	local shortcut = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(28, 16),
		BackgroundTransparency = 0.7,
		FontFace = Paint.Font.Mono,
		TextSize = 9,
		Text = "Ctrl K",
		ZIndex = 4,
		Parent = bar,
	}, { Common.Corner(3) })
	Theme:Bind(shortcut, "TextColor3", "Dim")
	Theme:Bind(shortcut, "BackgroundColor3", "Stroke")

	self.Input:GetPropertyChangedSignal("Text"):Connect(function()
		self.Query = string.lower(self.Input.Text)
		self:_filter()
	end)

	self.Input.Focused:Connect(function()
		self.Stroke.Color = Paint.C("Accent")
	end)
	self.Input.FocusLost:Connect(function()
		self.Stroke.Color = Paint.C("Stroke")
	end)

	if config.Shortcut ~= false then
		window:Track(UserInputService.InputBegan:Connect(function(input, processed)
			if processed or input.KeyCode ~= Enum.KeyCode.K then return end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
				self.Input:CaptureFocus()
			end
		end))
	end

	window:Track(Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self.Stroke.Color = self.Input:IsFocused() and Paint.C("Accent") or Paint.C("Stroke")
		end
	end))

	return self
end

function Search:_filter()
	local tab = self.Window.ActiveTab
	if not tab or not tab.Scroll then return end

	local query = self.Query
	local function check(gui)
		if not gui:IsA("GuiObject") then return end
		local attribute = gui:GetAttribute("VeilSearch")
		if attribute then
			gui.Visible = query == "" or string.find(string.lower(attribute), query, 1, true) ~= nil
		end
		for _, child in ipairs(gui:GetChildren()) do
			check(child)
		end
	end

	for _, column in ipairs({ tab.Left, tab.Right }) do
		if column then
			for _, child in ipairs(column:GetChildren()) do
				check(child)
			end
		end
	end
end

function Search:Set(text)
	self.Input.Text = text or ""
end

function Search:Clear()
	self:Set("")
end

function Search.Attach(Window)
	function Window:AddSearch(config)
		local search = Search.new(self, config)
		self._searches = self._searches or {}
		table.insert(self._searches, search)

		if not self._searchSelectHooked then
			self._searchSelectHooked = true
			local selectTab = self.SelectTab
			self.SelectTab = function(window, ...)
				selectTab(window, ...)
				for _, existing in ipairs(window._searches) do
					existing:_filter()
				end
			end
		end

		return search
	end
end

return Search

	end,
	['Elements.Slider'] = function(__require)
-- Elements/Slider.lua · Veil UI · Fase 3
-- Track 4px, thumb 12 con halo, burbuja al drag/hover, caja de valor editable

local UserInputService = game:GetService("UserInputService")
local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

local Slider = {}
Slider.__index = Slider

local function round(v, decimals)
	local m = 10 ^ decimals
	return math.floor(v * m + 0.5) / m
end

function Slider.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, Slider)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Slider"
	self.Min = config.Min or 0
	self.Max = config.Max or 100
	if self.Max <= self.Min then self.Max = self.Min + 1 end
	self.Suffix = config.Suffix or ""
	self.Decimals = config.Rounding or 0
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self._drag = false
	self._hover = false
	self._editing = false

	local root = Util.Create("Frame", {
		Name = "Slider",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
	})
	self.Root = root

	local label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -60, 0, 20),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = self.Text,
		Parent = root,
	})
	Theme:Bind(label, "TextColor3", "Text")

	-- Caja de valor
	self.Box = Util.Create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(46, 18),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		FontFace = Paint.Font.Mono,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "",
		Parent = root,
	}, {
		Common.Corner(4),
		Util.Create("UIPadding", {
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
		}),
	})
	Theme:Bind(self.Box, "BackgroundColor3", "Element")
	Theme:Bind(self.Box, "TextColor3", "Text")
	self.BoxStroke = Common.Stroke(self.Box, "Stroke")

	self.Box.Focused:Connect(function()
		self._editing = true
		self.BoxStroke.Color = Paint.C("Accent")
		self.Box.Text = tostring(self.Value)
	end)

	self.Box.FocusLost:Connect(function()
		self._editing = false
		self.BoxStroke.Color = Paint.C("Stroke")
		self:Set(tonumber(string.match(self.Box.Text, "[-%d%.]+")) or self.Value)
	end)

	-- Hit area + track
	self.Hit = Util.Create("TextButton", {
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	})

	self.Track = Util.Create("Frame", {
		Position = UDim2.fromOffset(0, 25),
		Size = UDim2.new(1, 0, 0, 4),
		BorderSizePixel = 0,
		Parent = root,
	}, { Common.Corner(2) })
	Theme:Bind(self.Track, "BackgroundColor3", "Pressed")

	self.Grad = Util.Create("UIGradient", { Rotation = 0 })
	self.Fill = Util.Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		Parent = self.Track,
	}, { Common.Corner(2), self.Grad })

	-- Tick marks
	for _, p in ipairs({ 0, 0.25, 0.5, 0.75, 1 }) do
		local tk = Util.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(p, 0, 0, 33),
			Size = UDim2.fromOffset(1, 4),
			BorderSizePixel = 0,
			Parent = root,
		})
		Theme:Bind(tk, "BackgroundColor3", "Stroke2")
	end

	-- Thumb
	self.Thumb = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0, 27),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = root,
	}, { Common.Corner(6) })
	Common.Stroke(self.Thumb, "Groupbox", 2)

	-- Bubble
	self.Bubble = Util.Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0, 0, 0, 18),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		FontFace = Paint.Font.Mono,
		TextSize = 10.5,
		Visible = false,
		ZIndex = 5,
		Parent = root,
	}, {
		Common.Corner(4),
		Util.Create("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		}),
	})
	Theme:Bind(self.Bubble, "TextColor3", "AccentInk")

	-- Input
	local function setFromX(x)
		local rel = math.clamp((x - root.AbsolutePosition.X) / root.AbsoluteSize.X, 0, 1)
		self:Set(self.Min + rel * (self.Max - self.Min))
	end

	self.Hit.MouseEnter:Connect(function()
		self._hover = true
		self.Bubble.Visible = true
	end)

	self.Hit.MouseLeave:Connect(function()
		self._hover = false
		if not self._drag then
			self.Bubble.Visible = false
		end
	end)

	self.Hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self._drag = true
			self.Bubble.Visible = true
			setFromX(input.Position.X)
		end
	end)

	local moveConn = UserInputService.InputChanged:Connect(function(input)
		if self._drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)

	local endConn = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self._drag = false
			self.Bubble.Visible = self._hover
		end
	end)

	root.Destroying:Connect(function()
		moveConn:Disconnect()
		endConn:Disconnect()
	end)

	self.Value = config.Default or config.Value or self.Min
	self:_paint()
	self:Set(self.Value)

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_paint()
		end
	end)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function Slider:_paint()
	local accent = Paint.C("Accent")
	self.Grad.Color = ColorSequence.new(accent:Lerp(Color3.new(0, 0, 0), 0.25), accent)
	self.Bubble.BackgroundColor3 = accent
end

function Slider:_refresh()
	local p = (self.Value - self.Min) / (self.Max - self.Min)
	self.Fill.Size = UDim2.new(p, 0, 1, 0)
	self.Thumb.Position = UDim2.new(p, 0, 0, 27)
	self.Bubble.Position = UDim2.new(p, 0, 0, 18)
	local txt = string.format("%." .. tostring(self.Decimals) .. "f", self.Value) .. self.Suffix
	self.Bubble.Text = " " .. txt .. " "
	if not self._editing then
		self.Box.Text = txt
	end
end

function Slider:Set(v)
	v = tonumber(v) or self.Min
	v = math.clamp(round(v, self.Decimals), self.Min, self.Max)
	local changed = v ~= self.Value
	self.Value = v
	self:_refresh()
	if changed then
		local w = self._window
		if self.Flag then
			w.Flags = w.Flags or {}
			w.Flags[self.Flag] = v
		end
		if self.Callback then
			task.spawn(self.Callback, v)
		end
		for _, fn in ipairs(self._handlers) do
			task.spawn(fn, v)
		end
	end
end

function Slider:Get()
	return self.Value
end

function Slider:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function Slider:SetVisible(v)
	self.Root.Visible = v
end

return Slider

	end,
	['Elements.Stat'] = function(__require)
-- Elements/Stat.lua · Veil UI
-- Tarjeta: etiqueta + ícono, valor grande, unidad y 14 barras.
-- Si Live no es false, cada segundo actualiza la gráfica y llama Sample.

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Common = __require('Elements.Common')

local Stat = {}
Stat.__index = Stat

local BARS = 14

function Stat.new(groupbox, config)
	config = config or {}
	local self = setmetatable({}, Stat)

	self.Label = config.Label or "Stat"
	self.Value = tonumber(config.Value) or 0
	self.Unit = config.Unit or ""
	self.Sample = config.Sample
	self.Live = config.Live ~= false
	self._alive = true

	local root = Util.Create("Frame", {
		Name = "Stat",
		Size = UDim2.new(1, 0, 0, 68),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, { Common.Corner(8) })
	self.Root = root
	Theme:Bind(root, "BackgroundColor3", "Element")
	Common.Stroke(root, "Stroke")

	Util.Create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(25, 26, 31), Color3.fromRGB(21, 22, 26)),
		Parent = root,
	})

	local padding = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = root,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
	})

	local labelRow = Util.Create("Frame", {
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundTransparency = 1,
		Parent = padding,
	})

	local holder = Util.Create("Frame", {
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		Parent = labelRow,
	})
	local icon, iconProperty = Icons.Create(holder, config.Icon or "activity", self.Label, 11)
	Theme:Bind(icon, iconProperty, "Dim")

	local label = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -16, 1, 0),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 9.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(self.Label),
		Parent = labelRow,
	})
	Theme:Bind(label, "TextColor3", "Dim")

	local valueRow = Util.Create("Frame", {
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Parent = padding,
	})

	self.ValueLabel = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		FontFace = Paint.Font.Bold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(self.Value),
		Parent = valueRow,
	})
	Theme:Bind(self.ValueLabel, "TextColor3", "Text")

	self.UnitLabel = Util.Create("TextLabel", {
		Position = UDim2.fromOffset(0, 6),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 12),
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Mono,
		TextSize = 10,
		Text = self.Unit,
		Parent = valueRow,
	})
	Theme:Bind(self.UnitLabel, "TextColor3", "Dim")

	self.Spark = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Parent = padding,
	}, {
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 2),
		}),
	})

	self.Samples = {}
	local history = config.History
	for i = 1, BARS do
		local value = history and tonumber(history[i]) or (self.Value * (0.55 + math.random() * 0.45))
		self.Samples[i] = value
		local bar = Util.Create("Frame", {
			Size = UDim2.fromOffset(4, 4),
			BorderSizePixel = 0,
			Parent = self.Spark,
		}, { Common.Corner(1) })
		if i == BARS then
			Theme:Bind(bar, "BackgroundColor3", "Accent")
		else
			Theme:Bind(bar, "BackgroundColor3", "Stroke2")
		end
	end

	self:_layoutValue()
	self:_paintBars()

	self.Spark:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if self._alive then
			self:_paintBars()
		end
	end)

	root.Destroying:Connect(function()
		self._alive = false
	end)

	if self.Live then
		task.spawn(function()
			while self._alive and self.Root.Parent do
				task.wait(1)
				if not self._alive or not self.Root.Parent then break end
				if self.Sample then
					local sampled = tonumber(self.Sample())
					if sampled then
						self.Value = sampled
					end
				end
				table.remove(self.Samples, 1)
				table.insert(self.Samples, self.Value)
				self:_layoutValue()
				self:_paintBars()
			end
		end)
	end

	return self
end

function Stat:_layoutValue()
	self.ValueLabel.Text = tostring(self.Value)
	self.UnitLabel.Text = self.Unit
	local width = self.ValueLabel.TextBounds.X
	if width < 1 then
		width = #tostring(self.Value) * 10
	end
	self.UnitLabel.Position = UDim2.fromOffset(width + 4, 6)
end

function Stat:_paintBars()
	local maxValue = 0
	for _, value in ipairs(self.Samples) do
		if value > maxValue then
			maxValue = value
		end
	end
	if maxValue <= 0 then
		maxValue = 1
	end

	local bars = {}
	for _, child in ipairs(self.Spark:GetChildren()) do
		if child:IsA("Frame") then
			table.insert(bars, child)
		end
	end

	local width = self.Spark.AbsoluteSize.X
	if width < 8 then
		width = 140
	end
	local gap = 2
	local barWidth = math.max(2, math.floor((width - gap * (BARS - 1)) / BARS))
	for i, bar in ipairs(bars) do
		local value = self.Samples[i] or 0
		local height = math.max(2, (value / maxValue) * 14)
		bar.Size = UDim2.fromOffset(barWidth, height)
	end
end

function Stat:Set(value, history)
	self.Value = tonumber(value) or self.Value
	if history then
		self.Samples = {}
		for i = 1, BARS do
			self.Samples[i] = tonumber(history[i]) or self.Value
		end
	else
		table.remove(self.Samples, 1)
		table.insert(self.Samples, self.Value)
	end
	self:_layoutValue()
	self:_paintBars()
end

function Stat:Get()
	return self.Value
end

function Stat:SetVisible(visible)
	self.Root.Visible = visible
end

return Stat

	end,
	['Elements.Text'] = function(__require)
-- Elements/Text.lua · Veil UI · Fase 3
-- Label y Paragraph

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

local Text = {}

-- Label
local Label = {}
Label.__index = Label

function Text.Label(groupbox, text)
	local lbl = Util.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = text or "",
	})
	Theme:Bind(lbl, "TextColor3", "Muted")
	return setmetatable({ Root = lbl, Text = text or "" }, Label)
end

function Label:Set(text)
	self.Text = text
	self.Root.Text = text
end

function Label:SetVisible(v)
	self.Root.Visible = v
end

-- Paragraph
local Paragraph = {}
Paragraph.__index = Paragraph

function Text.Paragraph(groupbox, config)
	config = config or {}
	local root = Util.Create("Frame", {
		Name = "Paragraph",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
	}, {
		Common.Corner(6),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 9),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
		Util.Create("UIListLayout", {
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	Theme:Bind(root, "BackgroundColor3", "Element")
	Common.Stroke(root, "Stroke")

	local title = Util.Create("TextLabel", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = Paint.Font.SemiBold,
		TextSize = 12.5,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = config.Title or "",
		Parent = root,
	})
	Theme:Bind(title, "TextColor3", "Text")

	local body = Util.Create("TextLabel", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = Paint.Font.Regular,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = config.Content or "",
		Parent = root,
	})
	Theme:Bind(body, "TextColor3", "Muted")

	return setmetatable({ Root = root, Title = title, Body = body }, Paragraph)
end

function Paragraph:Set(content)
	self.Body.Text = content
end

function Paragraph:SetTitle(title)
	self.Title.Text = title
end

function Paragraph:SetVisible(v)
	self.Root.Visible = v
end

return Text

	end,
	['Elements.TextBox'] = function(__require)
-- Elements/TextBox.lua · Veil UI · Fase 4
-- Campo de texto con placeholder, focus stroke acento, Numeric opcional

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

local TextBox = {}
TextBox.__index = TextBox

function TextBox.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, TextBox)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "TextBox"
	self.Placeholder = config.Placeholder or ""
	self.Numeric = config.Numeric == true
	self.ClearOnFocus = config.ClearOnFocus == true
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window
	self.Value = config.Default or ""

	local root = Util.Create("Frame", {
		Name = "TextBox",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
	})
	self.Root = root

	local label = Util.Create("TextLabel", {
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		FontFace = Paint.Font.Regular,
		TextSize = 11.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = self.Text,
		Parent = root,
	})
	Theme:Bind(label, "TextColor3", "Muted")

	self.Box = Util.Create("TextBox", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 30),
		BorderSizePixel = 0,
		ClearTextOnFocus = self.ClearOnFocus,
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		PlaceholderText = self.Placeholder,
		Text = self.Value,
		Parent = root,
	}, {
		Common.Corner(6),
		Util.Create("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
	})
	Theme:Bind(self.Box, "BackgroundColor3", "Element")
	Theme:Bind(self.Box, "TextColor3", "Text")
	Theme:Bind(self.Box, "PlaceholderColor3", "Dim")
	self.Stroke = Common.Stroke(self.Box, "Stroke")

	self.Box.Focused:Connect(function()
		self.Stroke.Color = Paint.C("Accent")
	end)

	self.Box.FocusLost:Connect(function(enter)
		self.Stroke.Color = Paint.C("Stroke")
		local val = self.Box.Text
		if self.Numeric then
			val = tonumber(val) or self.Value
			self.Box.Text = tostring(val)
		end
		self.Value = val
		self:_notify()
		if config.Finished and enter then
			-- finished callback already covered by OnChanged / Callback
		end
	end)

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self.Stroke.Color = self.Box:IsFocused() and Paint.C("Accent") or Paint.C("Stroke")
		end
	end)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function TextBox:_notify()
	local w = self._window
	if self.Flag then
		w.Flags = w.Flags or {}
		w.Flags[self.Flag] = self.Value
	end
	if self.Callback then
		task.spawn(self.Callback, self.Value)
	end
	for _, fn in ipairs(self._handlers) do
		task.spawn(fn, self.Value)
	end
end

function TextBox:Set(value)
	self.Value = value
	self.Box.Text = tostring(value)
	self:_notify()
end

function TextBox:Get()
	return self.Value
end

function TextBox:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function TextBox:SetVisible(v)
	self.Root.Visible = v
end

return TextBox

	end,
	['Elements.Toggle'] = function(__require)
-- Elements/Toggle.lua · Veil UI · Fase 3
-- Track 34×18, knob 12, icon tile que se tiñe al activar, tag, tooltip, hint

local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Theme = __require('Theme')
local Common = __require('Elements.Common')

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(groupbox, flag, config)
	config = config or {}
	local self = setmetatable({}, Toggle)
	local window = groupbox.Tab.Window

	self.Flag = flag
	self.Text = config.Text or flag or "Toggle"
	self.Value = config.Default == true
	self.Callback = config.Callback
	self._handlers = {}
	self._window = window

	local tag = config.Tag or (config.Risk and "risk") or nil
	local hasIcon = config.Icon and Icons.Get(config.Icon)
	local indent = hasIcon and 35 or 0

	local root = Util.Create("Frame", {
		Name = "Toggle",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Util.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	self.Root = root

	-- Fila clicable
	local row = Util.Create("TextButton", {
		Name = "Row",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	})
	row.Activated:Connect(function()
		self:Set(not self.Value)
	end)

	if hasIcon then
		self.Tile = Util.Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BorderSizePixel = 0,
			Parent = row,
		}, { Common.Corner(6) })
		self.TileStroke = Common.Stroke(self.Tile, nil, 1)
		local ico, prop = Icons.Create(self.Tile, config.Icon, self.Text, 13)
		self.Icon = ico
		self.IconProp = prop
	end

	-- Bloque texto + tag + info
	local block = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, indent, 0.5, 0),
		Size = UDim2.new(1, -(indent + 44), 1, 0),
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local label = Util.Create("TextLabel", {
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		FontFace = Paint.Font.Regular,
		TextSize = 12.5,
		Text = self.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = block,
	})
	Theme:Bind(label, "TextColor3", "Text")

	if tag then
		local t = Common.Tag(tag, config.TagText)
		t.LayoutOrder = 2
		t.Parent = block
	end

	if config.Tooltip then
		local info = Common.Info(block, config.Tooltip, window.ScreenGui)
		info.LayoutOrder = 3
	end

	-- Switch
	self.Track = Util.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(34, 18),
		BorderSizePixel = 0,
		Parent = row,
	}, { Common.Corner(9) })

	self.Glow = Common.Stroke(self.Track, nil, 2)
	self.Knob = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		Parent = self.Track,
	}, { Common.Corner(6) })

	-- Hint
	if config.Hint then
		local wrap = Util.Create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Util.Create("UIPadding", {
				PaddingLeft = UDim.new(0, indent),
				PaddingRight = UDim.new(0, 44),
			}),
		})
		wrap.Parent = root
		local hint = Util.Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Regular,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = config.Hint,
			Parent = wrap,
		})
		Theme:Bind(hint, "TextColor3", "Dim")
	end

	Paint.OnTheme(function()
		if self.Root and self.Root.Parent then
			self:_apply(false)
		end
	end)

	self:_apply(false)

	if flag then
		window.Flags = window.Flags or {}
		window.Flags[flag] = self.Value
	end
	window:RegisterControl(self)

	return self
end

function Toggle:_apply(animate)
	local on = self.Value
	local accent = Paint.C("Accent")

	Paint.Set(self.Track, {
		BackgroundColor3 = on and accent or Paint.C("Pressed"),
	}, animate)

	Paint.Set(self.Glow, {
		Color = accent,
		Transparency = on and 0.55 or 1,
	}, animate)

	Paint.Set(self.Knob, {
		Position = UDim2.new(0, on and 18 or 2, 0.5, 0),
		BackgroundColor3 = on and Paint.C("AccentInk") or Paint.C("Muted"),
	}, animate)

	if self.Tile then
		Paint.Set(self.Tile, {
			BackgroundColor3 = on and accent or Paint.C("Element"),
			BackgroundTransparency = on and 0.88 or 0,
		}, animate)
		Paint.Set(self.TileStroke, {
			Color = on and accent or Paint.C("Stroke"),
			Transparency = on and 0.6 or 0,
		}, animate)
		Paint.Set(self.Icon, {
			[self.IconProp] = on and accent or Paint.C("Muted"),
		}, animate)
	end
end

function Toggle:Set(v)
	v = v == true
	if v == self.Value then return end
	self.Value = v
	self:_apply(true)

	local w = self._window
	if self.Flag then
		w.Flags = w.Flags or {}
		w.Flags[self.Flag] = v
	end
	if self.Callback then
		task.spawn(self.Callback, v)
	end
	for _, fn in ipairs(self._handlers) do
		task.spawn(fn, v)
	end
end

function Toggle:Get()
	return self.Value
end

function Toggle:OnChanged(fn)
	table.insert(self._handlers, fn)
end

function Toggle:SetVisible(v)
	self.Root.Visible = v
end

return Toggle

	end,
	['Elements.Viewport'] = function(__require)
-- Elements/Viewport.lua · Veil UI
-- ViewportFrame de 150px. Arrastrar rota; sin modelo usa un dummy.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Util = __require('Util')
local Paint = __require('Paint')
local Common = __require('Elements.Common')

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

	end,
	['Groupbox'] = function(__require)
-- Groupbox.lua · Veil UI
-- Shell, header, body y _Add base para todos los elementos

local TextService = game:GetService("TextService")
local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')

local Groupbox = {}
Groupbox.__index = Groupbox

function Groupbox._shell(parent, order)
	local frame = Util.Create("Frame", {
		Name = "Groupbox",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = order,
		Parent = parent,
	}, {
		Util.Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Util.Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 214, 214)),
		}),
	})
	Theme:Bind(frame, "BackgroundColor3", "Groupbox")

	local stroke = Util.Create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = frame,
	})
	Theme:Bind(stroke, "Color", "Stroke")

	local header = Util.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Parent = frame,
	})
	local line = Util.Create("Frame", {
		Name = "Line",
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BorderSizePixel = 0,
		Parent = header,
	})
	Theme:Bind(line, "BackgroundColor3", "Stroke")
	return frame, header
end

function Groupbox._title(header, text, icon)
	local x = 11
	if icon and Icons.Get(icon) then
		local holder = Util.Create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(14, 14),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 11, 0.5, 0),
			Parent = header,
		})
		local obj, colorProp = Icons.Create(holder, icon, text, 14)
		Theme:Bind(obj, colorProp, "Muted")
		x = 32
	end
	local label = Util.Create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(1, -x - 11, 1, 0),
		FontFace = Paint.Font.SemiBold,
		TextSize = 13,
		Text = text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	Theme:Bind(label, "TextColor3", "Text")
	return label
end

function Groupbox._body(parent, top)
	return Util.Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = parent,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 11),
			PaddingLeft = UDim.new(0, 11),
			PaddingRight = UDim.new(0, 11),
		}),
		Util.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
end

function Groupbox._wrap(tab, body, frame)
	return setmetatable({ Tab = tab, Body = body, Frame = frame, _order = 0 }, Groupbox)
end

function Groupbox.new(tab, column, config)
	config = config or {}
	local frame, header = Groupbox._shell(column, tab:_nextOrder())
	Groupbox._title(header, config.Name or "Groupbox", config.Icon)
	local body = Groupbox._body(frame, 34)
	local g = Groupbox._wrap(tab, body, frame)
	g.Name = config.Name
	return g
end

function Groupbox:_Add(gui, searchText, countIt)
	self._order += 1
	gui.LayoutOrder = self._order
	if searchText then
		gui:SetAttribute("VeilSearch", searchText)
	end
	gui.Parent = self.Body
	if countIt ~= false then
		self.Tab:_countElement(1)
	end
	return gui
end

function Groupbox:AddDivider(text)
	local hasText = text ~= nil and text ~= ""
	local holder = Util.Create("Frame", {
		Name = "Divider",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, hasText and 14 or 5),
	})
	local function line(anchorX, posX, size)
		local l = Util.Create("Frame", {
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(anchorX, 0.5),
			Position = UDim2.new(posX, 0, 0.5, 0),
			Size = size,
			Parent = holder,
		})
		Theme:Bind(l, "BackgroundColor3", "Stroke")
		return l
	end
	if hasText then
		local upper = string.upper(text)
		local w = TextService:GetTextSize(upper, 10, Enum.Font.RobotoMono, Vector2.new(1000, 20)).X + 4
		local lbl = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, w, 1, 0),
			FontFace = Paint.Font.Mono,
			TextSize = 10,
			Text = upper,
			Parent = holder,
		})
		Theme:Bind(lbl, "TextColor3", "Dim")
		line(0, 0, UDim2.new(0.5, -(w / 2 + 8), 0, 1))
		line(1, 1, UDim2.new(0.5, -(w / 2 + 8), 0, 1))
	else
		line(0, 0, UDim2.new(1, 0, 0, 1))
	end
	return self:_Add(holder, nil, false)
end

function Groupbox:SetVisible(visible)
	self.Frame.Visible = visible
end

return Groupbox

	end,
	['Icons'] = function(__require)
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

	end,
	['KeybindList'] = function(__require)
-- Keybind List · optional overlay for active window bindings

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Common = __require('Elements.Common')

local KeybindList = {}

local function keyName(keyCode)
	if not keyCode or keyCode == Enum.KeyCode.Unknown then
		return "None"
	end
	local names = {
		[Enum.KeyCode.MouseButton1] = "MB1",
		[Enum.KeyCode.MouseButton2] = "MB2",
		[Enum.KeyCode.MouseButton3] = "MB3",
		[Enum.KeyCode.LeftControl] = "LCtrl",
		[Enum.KeyCode.RightControl] = "RCtrl",
		[Enum.KeyCode.LeftShift] = "LShift",
		[Enum.KeyCode.RightShift] = "RShift",
		[Enum.KeyCode.LeftAlt] = "LAlt",
		[Enum.KeyCode.RightAlt] = "RAlt",
	}
	return names[keyCode] or keyCode.Name
end

function KeybindList.Attach(Window)
	function Window:_ensureKeybindList()
		if self._keybindList then return self._keybindList end

		local root = Util.Create("Frame", {
			Name = "KeybindList",
			Parent = self.ScreenGui,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -18, 0, 62),
			Size = UDim2.fromOffset(200, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme:Get("Window"),
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			ZIndex = 20,
		}, {
			Common.Corner(8),
			Common.Stroke(nil, "Stroke"),
			Util.Create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0),
			}),
		})
		Theme:Bind(root, "BackgroundColor3", "Window")
		self._keybindList = root
		self._keybindRows = {}
		self._keybindListThemeDisconnect = Paint.OnTheme(function()
			if root.Parent then self:_refreshKeybindList() end
		end)

		local header = Util.Create("Frame", {
			Name = "Header",
			Parent = root,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			ZIndex = 21,
		})
		local iconHolder = Util.Create("Frame", {
			Parent = header,
			Position = UDim2.fromOffset(10, 9),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			ZIndex = 22,
		})
		local icon, colorProperty = Icons.Create(iconHolder, "keyboard", "K", 14)
		Theme:Bind(icon, colorProperty, "Accent")
		local title = Util.Create("TextLabel", {
			Parent = header,
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -40, 1, 0),
			BackgroundTransparency = 1,
			FontFace = Paint.Font.SemiBold,
			Text = "Keybinds",
			TextColor3 = Theme:Get("Text"),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 22,
		})
		Theme:Bind(title, "TextColor3", "Text")
		local headerLine = Util.Create("Frame", {
			Parent = header,
			Position = UDim2.new(0, 0, 1, -1),
			Size = UDim2.new(1, 0, 0, 1),
			BorderSizePixel = 0,
			ZIndex = 22,
		})
		Theme:Bind(headerLine, "BackgroundColor3", "Stroke")

		self._keybindRowsContainer = Util.Create("Frame", {
			Name = "Rows",
			Parent = root,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 21,
		}, {
			Util.Create("UIPadding", {
				PaddingTop = UDim.new(0, 3),
				PaddingBottom = UDim.new(0, 3),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			Util.Create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0),
			}),
		})

		self:Track(Util.MakeDraggable(root, header))
		self:_refreshKeybindList()
		return root
	end

	function Window:_refreshKeybindList()
		if not self._keybindRowsContainer then return end
		local visibleOrder = 0
		for _, keybind in ipairs(self._keybinds) do
			local row = self._keybindRows[keybind]
			if not row then
				row = Util.Create("Frame", {
					Name = "KeybindRow",
					Parent = self._keybindRowsContainer,
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					ZIndex = 22,
				})
				local label = Util.Create("TextLabel", {
					Name = "Name",
					Parent = row,
					Size = UDim2.new(1, -6, 1, 0),
					BackgroundTransparency = 1,
					FontFace = Paint.Font.Regular,
					Text = keybind.Text,
					TextColor3 = Theme:Get("Dim"),
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 23,
				})
				Theme:Bind(label, "TextColor3", "Dim")
				local binding = Util.Create("TextLabel", {
					Name = "Binding",
					Parent = row,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					Size = UDim2.fromOffset(96, 26),
					BackgroundTransparency = 1,
					FontFace = Paint.Font.Mono,
					Text = "",
					TextColor3 = Theme:Get("Dim"),
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 23,
				})
				Theme:Bind(binding, "TextColor3", "Dim")
				self._keybindRows[keybind] = { Root = row, Name = label, Binding = binding }
			end
			row.Visible = keybind.Value ~= Enum.KeyCode.Unknown
			if row.Visible then
				visibleOrder += 1
				row.LayoutOrder = visibleOrder
				row.Name.Text = keybind.Text
				row.Binding.Text = string.format("[%s] %s", keyName(keybind.Value), keybind.Mode)
				row.Name.TextColor3 = Theme:Get(keybind.Active and "Text" or "Dim")
				row.Binding.TextColor3 = Theme:Get(keybind.Active and "Accent" or "Dim")
			end
		end
	end

	function Window:SetKeybindListVisible(visible)
		local root = self:_ensureKeybindList()
		root.Visible = visible == true
		self:_refreshKeybindList()
	end

	return Window
end

return KeybindList

	end,
	['Paint'] = function(__require)
-- Paint.lua · Veil UI
-- Maneja colores dependientes de estado y re-pinta al cambiar de tema

local Theme = __require('Theme')
local Util = __require('Util')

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

	end,
	['Tab'] = function(__require)
-- Tab.lua · Veil UI
-- Botón de sidebar + página de contenido (1 o 2 columnas)

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Icons = __require('Icons')
local Groupbox = __require('Groupbox')
local Tabbox = __require('Tabbox')

local Tab = {}
Tab.__index = Tab

local function corner(r)
	return Util.Create("UICorner", { CornerRadius = UDim.new(0, r) })
end

function Tab.new(window, config)
	config = config or {}
	local self = setmetatable({}, Tab)
	self.Window = window
	self.Name = config.Name or "Tab"
	self.Description = config.Description or ""
	self.FullWidth = config.FullWidth == true
	self.Elements = 0
	self.Selected = false
	self._hover = false
	self._order = 0

	local btn = Util.Create("TextButton", {
		Name = "Tab_" .. self.Name,
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = window:_nextOrder(),
		Parent = window.TabList,
	})
	self.Button = btn

	local hoverFill = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = btn,
	}, { corner(6) })
	Theme:Bind(hoverFill, "BackgroundColor3", "Element")

	local selFill = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = btn,
	}, {
		corner(6),
		Util.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.82),
				NumberSequenceKeypoint.new(0.85, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
	Theme:Bind(selFill, "BackgroundColor3", "Accent")

	local indicator = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -8, 0.5, 0),
		Size = UDim2.fromOffset(3, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = btn,
	}, { corner(2) })
	Theme:Bind(indicator, "BackgroundColor3", "Accent")

	local tile = Util.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.97,
		BorderSizePixel = 0,
		Parent = btn,
	}, { corner(6) })
	local tileStroke = Util.Create("UIStroke", { Thickness = 1, Parent = tile })
	Theme:Bind(tileStroke, "Color", "Stroke")
	local tileFill = Util.Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = tile,
	}, { corner(6) })
	Theme:Bind(tileFill, "BackgroundColor3", "Accent")

	local icoN, colN, trN = Icons.Create(tile, config.Icon, self.Name, 14)
	Theme:Bind(icoN, colN, "Muted")
	local icoS, colS, trS = Icons.Create(tile, config.Icon, self.Name, 14)
	Theme:Bind(icoS, colS, "AccentInk")
	icoS.ZIndex = 2

	local badgeWidth = 0
	if config.Badge then
		local badge = Util.Create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(0, 14),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Paint.Font.Mono,
			TextSize = 9,
			Text = config.Badge,
			Parent = btn,
		}, {
			corner(3),
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }),
		})
		Theme:Bind(badge, "TextColor3", "Accent")
		local bStroke = Util.Create("UIStroke", { Thickness = 1, Transparency = 0.65, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = badge })
		Theme:Bind(bStroke, "Color", "Accent")
		badgeWidth = 40
	end

	local label = Util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -50 - badgeWidth, 1, 0),
		FontFace = Paint.Font.Medium,
		TextSize = 13,
		Text = self.Name,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = btn,
	})

	function self:_paint(animate)
		local on = self.Selected
		local hv = self._hover and not on
		Paint.Set(hoverFill, { BackgroundTransparency = hv and 0 or 1 }, animate)
		Paint.Set(selFill, { BackgroundTransparency = on and 0 or 1 }, animate)
		Paint.Set(indicator, { BackgroundTransparency = on and 0 or 1 }, animate)
		Paint.Set(tileFill, { BackgroundTransparency = on and 0 or 1 }, animate)
		Paint.Set(icoN, { [trN] = on and 1 or 0 }, animate)
		Paint.Set(icoS, { [trS] = on and 0 or 1 }, animate)
		Paint.Set(label, { TextColor3 = (on or hv) and Paint.C("Text") or Paint.C("Muted") }, animate)
		tileStroke.Transparency = on and 1 or 0
	end
	self:_paint(false)
	Paint.OnTheme(function()
		if btn.Parent then self:_paint(false) end
	end)

	btn.MouseEnter:Connect(function()
		self._hover = true
		self:_paint(true)
	end)
	btn.MouseLeave:Connect(function()
		self._hover = false
		self:_paint(true)
	end)
	btn.Activated:Connect(function()
		window:SelectTab(self)
	end)

	self.Page = Util.Create("CanvasGroup", {
		Name = "Page_" .. self.Name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
		Parent = window.Pages,
	})
	self.Scroll = Util.Create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		Parent = self.Page,
	}, {
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
	})
	Theme:Bind(self.Scroll, "ScrollBarImageColor3", "Stroke2")

	local function column(name, pos, size)
		return Util.Create("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Position = pos,
			Size = size,
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = self.Scroll,
		}, {
			Util.Create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
	end

	if self.FullWidth then
		self.Left = column("Full", UDim2.new(), UDim2.new(1, 0, 0, 0))
		self.Right = self.Left
	else
		self.Left = column("Left", UDim2.new(), UDim2.new(0.5, -6, 0, 0))
		self.Right = column("Right", UDim2.new(0.5, 6, 0, 0), UDim2.new(0.5, -6, 0, 0))
	end

	return self
end

function Tab:_nextOrder()
	self._order += 1
	return self._order
end

function Tab:_column(side)
	if side == "Right" then return self.Right end
	return self.Left
end

function Tab:_countElement(n)
	self.Elements += (n or 1)
	if self.Window.ActiveTab == self then
		self.Window:UpdateCount()
	end
end

function Tab:AddGroupbox(config)
	config = config or {}
	return Groupbox.new(self, self:_column(config.Side), config)
end

function Tab:AddTabbox(config)
	config = config or {}
	return Tabbox.new(self, self:_column(config.Side), config)
end

function Tab:SetSelected(on)
	self.Selected = on
	self:_paint(true)
	if on then
		self.Page.Visible = true
		self.Page.GroupTransparency = 1
		Util.Tween(self.Page, { GroupTransparency = 0 }, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	else
		self.Page.Visible = false
		self.Page.GroupTransparency = 1
	end
end

return Tab

	end,
	['Tabbox'] = function(__require)
-- Tabbox.lua · Veil UI
-- Groupbox con sub-tabs segmentados en el header

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Groupbox = __require('Groupbox')

local Tabbox = {}
Tabbox.__index = Tabbox

function Tabbox.new(tab, column, config)
	config = config or {}
	local self = setmetatable({ Tab = tab, Tabs = {}, Active = nil }, Tabbox)
	local frame, header = Groupbox._shell(column, tab:_nextOrder())
	self.Frame = frame
	local title = Groupbox._title(header, config.Name or "Tabbox", config.Icon)
	title.Size = UDim2.new(0.45, 0, 1, 0)

	self.Seg = Util.Create("Frame", {
		Name = "Segmented",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		Parent = header,
	}, {
		Util.Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
		Util.Create("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
		}),
		Util.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 2),
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	Theme:Bind(self.Seg, "BackgroundColor3", "Window")
	local stroke = Util.Create("UIStroke", { Thickness = 1, Parent = self.Seg })
	Theme:Bind(stroke, "Color", "Stroke")

	Paint.OnTheme(function()
		if not self.Frame.Parent then return end
		for _, e in ipairs(self.Tabs) do
			self:_paint(e, e.Name == self.Active, false, false)
		end
	end)
	return self
end

function Tabbox:_paint(e, on, hover, animate)
	Paint.Set(e.Button, {
		BackgroundTransparency = on and 0 or 1,
		TextColor3 = (on or hover) and Paint.C("Text") or Paint.C("Dim"),
	}, animate)
end

function Tabbox:AddTab(name)
	local btn = Util.Create("TextButton", {
		Name = name,
		AutoButtonColor = false,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 18),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Paint.Font.Medium,
		TextSize = 11,
		Text = name,
		LayoutOrder = #self.Tabs + 1,
		Parent = self.Seg,
	}, {
		Util.Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})
	Theme:Bind(btn, "BackgroundColor3", "Hover")

	local body = Groupbox._body(self.Frame, 34)
	body.Visible = false
	local g = Groupbox._wrap(self.Tab, body, self.Frame)
	g.Name = name

	local entry = { Name = name, Button = btn, Body = body, Groupbox = g }
	table.insert(self.Tabs, entry)

	btn.Activated:Connect(function() self:Select(name) end)
	btn.MouseEnter:Connect(function() self:_paint(entry, self.Active == name, true, true) end)
	btn.MouseLeave:Connect(function() self:_paint(entry, self.Active == name, false, true) end)

	if not self.Active then
		self:Select(name)
	else
		self:_paint(entry, false, false, false)
	end
	return g
end

function Tabbox:Select(name)
	self.Active = name
	for _, e in ipairs(self.Tabs) do
		local on = e.Name == name
		e.Body.Visible = on
		self:_paint(e, on, false, true)
	end
end

return Tabbox

	end,
	['Theme'] = function(__require)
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

	end,
	['Util'] = function(__require)
-- Util.lua
-- Veil UI v1.2 - Utility functions

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Util = {}

local StandardTween = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

function Util.Create(class, props, children)
	local instance = Instance.new(class)
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then
				instance[k] = v
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = instance
		end
	end
	if props and props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

function Util.Tween(object, props, info)
	info = info or StandardTween
	local tween = TweenService:Create(object, info, props)
	tween:Play()
	return tween
end

function Util.Ripple(parent, position)
	local ripple = Util.Create("Frame", {
		Parent = parent,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.78,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(position.X, position.Y),
		Size = UDim2.fromOffset(0, 0),
		ZIndex = parent.ZIndex + 1,
	})
	Util.Create("UICorner", { Parent = ripple, CornerRadius = UDim.new(1, 0) })

	local size = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2.2
	Util.Tween(ripple, {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	}, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))

	task.delay(0.55, function()
		ripple:Destroy()
	end)
end

function Util.MakeDraggable(frame, dragHandle)
	dragHandle = dragHandle or frame
	local dragging, dragStart, startPos
	local connections = {}

	table.insert(connections, dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	return function()
		for _, connection in ipairs(connections) do
			if connection.Connected then
				connection:Disconnect()
			end
		end
		table.clear(connections)
	end
end

return Util

	end,
	['Window'] = function(__require)
-- Veil UI v1.2 - Main window and lifecycle

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local HttpService = game:GetService("HttpService")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Window = {}
Window.__index = Window

local function corner(radius)
	return Util.Create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function textLabel(parent, config)
	config.Parent = parent
	config.BackgroundTransparency = 1
	config.BorderSizePixel = 0
	return Util.Create("TextLabel", config)
end

local function makeParent(config)
	if config.Parent then return config.Parent end
	if type(gethui) == "function" then return gethui() end
	if syn and syn.protect_gui then return game:GetService("CoreGui") end
	local player = Players.LocalPlayer
	assert(player, "Veil UI must be created from a LocalScript")
	return player:WaitForChild("PlayerGui")
end

local function configPath(name)
	assert(type(name) == "string" and name:match("^[%w_-]+$"), "Config name may contain only letters, numbers, _ and -")
	return "VeilUI/configs/" .. name .. ".json"
end

local function ensureConfigFolders()
	assert(type(isfolder) == "function" and type(makefolder) == "function",
		"Config files require executor isfolder and makefolder functions")
	if not isfolder("VeilUI") then makefolder("VeilUI") end
	if not isfolder("VeilUI/configs") then makefolder("VeilUI/configs") end
end

local function encodeConfigValue(value)
	local valueType = typeof(value)
	if valueType == "Color3" then
		return { __veilType = "Color3", r = value.R, g = value.G, b = value.B }
	elseif valueType == "EnumItem" then
		return { __veilType = "EnumItem", enum = value.EnumType.Name, name = value.Name }
	elseif valueType == "table" then
		local result = {}
		for key, item in pairs(value) do
			assert(type(key) == "string" or type(key) == "number", "Config table keys must be strings or numbers")
			result[key] = encodeConfigValue(item)
		end
		return result
	end
	assert(valueType == "string" or valueType == "number" or valueType == "boolean",
		"Unsupported config value type: " .. valueType)
	return value
end

local function decodeConfigValue(value)
	if type(value) ~= "table" then return value end
	if value.__veilType == "Color3" then
		return Color3.new(value.r, value.g, value.b)
	elseif value.__veilType == "EnumItem" then
		local enumType = Enum[value.enum]
		assert(enumType, "Unknown enum in config: " .. tostring(value.enum))
		local enumItem = enumType[value.name]
		assert(enumItem, "Unknown enum item in config: " .. tostring(value.name))
		return enumItem
	end
	for key, item in pairs(value) do
		value[key] = decodeConfigValue(item)
	end
	return value
end

function Window.new(config)
	config = config or {}
	local self = setmetatable({}, Window)

	self.Title = config.Title or "Veil Hub"
	self.SubTitle = config.SubTitle or "Roblox UI Library"
	self.Version = config.Version or "v1.2"
	self.Size = config.Size or UDim2.fromOffset(760, 500)
	self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
	self.ThemeName = config.Theme or "Veil"
	self.Visible = true
	self.Minimized = false
	self.Flags = {}
	self._controls = {}
	self._pendingConfig = {}
	self._keybinds = {}
	self._connections = {}
	self._destroyed = false
	self._statusConfig = { FPS = true, Ping = true, Players = true, Clock = true }

	Theme:SetTheme(self.ThemeName)

	self.ScreenGui = Util.Create("ScreenGui", {
		Name = "VeilUI",
		Parent = makeParent(config),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = config.DisplayOrder or 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	self.Main = Util.Create("Frame", {
		Name = "MainWindow",
		Parent = self.ScreenGui,
		Size = self.Size,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme:Get("Window"),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})
	Theme:Bind(self.Main, "BackgroundColor3", "Window")
	Util.Create("UICorner", { Parent = self.Main, CornerRadius = UDim.new(0, 10) })
	local windowStroke = Util.Create("UIStroke", {
		Parent = self.Main,
		Thickness = 1,
		Transparency = 0.12,
	})
	Theme:Bind(windowStroke, "Color", "Stroke")

	self.Scale = Util.Create("UIScale", { Parent = self.Main, Scale = 1 })

	self.TopBar = Util.Create("Frame", {
		Name = "TopBar",
		Parent = self.Main,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Theme:Get("TopBar"),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Theme:Bind(self.TopBar, "BackgroundColor3", "TopBar")
	Util.Create("UICorner", { Parent = self.TopBar, CornerRadius = UDim.new(0, 10) })

	local logo = Util.Create("Frame", {
		Name = "Logo",
		Parent = self.TopBar,
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Theme:Get("Accent"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, { corner(6) })
	Theme:Bind(logo, "BackgroundColor3", "Accent")
	local logoGradient = Util.Create("UIGradient", {
		Rotation = 145,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.new(0.78, 0.78, 0.78)),
		}),
		Parent = logo,
	})
	logoGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 0),
	})
	local logoLetter = textLabel(logo, {
		Name = "Letter",
		Size = UDim2.fromScale(1, 1),
		FontFace = Paint.Font.Bold,
		Text = "V",
		TextSize = 14,
		TextColor3 = Theme:Get("AccentInk"),
		ZIndex = 4,
	})
	Theme:Bind(logoLetter, "TextColor3", "AccentInk")

	local title = textLabel(self.TopBar, {
		Name = "Title",
		Position = UDim2.fromOffset(44, 5),
		Size = UDim2.new(0, 128, 0, 18),
		FontFace = Paint.Font.SemiBold,
		Text = self.Title,
		TextColor3 = Theme:Get("Text"),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})
	Theme:Bind(title, "TextColor3", "Text")

	local versionChip = Util.Create("Frame", {
		Name = "VersionChip",
		Parent = self.TopBar,
		Position = UDim2.fromOffset(176, 8),
		Size = UDim2.fromOffset(36, 14),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, { corner(4) })
	local versionStroke = Util.Create("UIStroke", {
		Parent = versionChip,
		Thickness = 1,
		Transparency = 0.65,
	})
	Theme:Bind(versionStroke, "Color", "Accent")
	local version = textLabel(versionChip, {
		Size = UDim2.fromScale(1, 1),
		FontFace = Paint.Font.Mono,
		Text = self.Version,
		TextColor3 = Theme:Get("Accent"),
		TextSize = 9,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	})
	Theme:Bind(version, "TextColor3", "Accent")

	local subtitle = textLabel(self.TopBar, {
		Name = "Subtitle",
		Position = UDim2.fromOffset(44, 23),
		Size = UDim2.new(0, 250, 0, 14),
		FontFace = Paint.Font.Regular,
		Text = self.SubTitle,
		TextColor3 = Theme:Get("Muted"),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})
	Theme:Bind(subtitle, "TextColor3", "Muted")

	local accentLine = Util.Create("Frame", {
		Name = "AccentLine",
		Parent = self.TopBar,
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Theme:Get("Accent"),
		ZIndex = 4,
	})
	Theme:Bind(accentLine, "BackgroundColor3", "Accent")
	Util.Create("UIGradient", {
		Parent = accentLine,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.28, 0.25),
			NumberSequenceKeypoint.new(0.68, 0.65),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})

	local function windowButton(name, text, rightOffset)
		local button = Util.Create("TextButton", {
			Name = name,
			Parent = self.TopBar,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -rightOffset, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Theme:Get("Element"),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = text,
			TextColor3 = Theme:Get("Muted"),
			TextSize = name == "CloseButton" and 19 or 16,
			FontFace = Paint.Font.Regular,
			ZIndex = 5,
		}, { corner(5) })
		Theme:Bind(button, "TextColor3", "Muted")
		button.MouseEnter:Connect(function()
			button.BackgroundTransparency = 0
			button.BackgroundColor3 = name == "CloseButton" and Theme:Get("Error") or Theme:Get("Hover")
			button.TextColor3 = name == "CloseButton" and Theme:Get("Text") or Theme:Get("Text")
		end)
		button.MouseLeave:Connect(function()
			button.BackgroundTransparency = 1
			button.TextColor3 = Theme:Get("Muted")
		end)
		return button
	end

	local minimizeButton = windowButton("MinimizeButton", "−", 40)
	local closeButton = windowButton("CloseButton", "×", 10)
	minimizeButton.Activated:Connect(function()
		self:SetMinimized(not self.Minimized)
	end)
	closeButton.Activated:Connect(function()
		self:SetVisible(false)
	end)

	self.Sidebar = Util.Create("Frame", {
		Name = "Sidebar",
		Parent = self.Main,
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(0, 188, 1, -70),
		BackgroundColor3 = Theme:Get("Sidebar"),
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
	})
	Theme:Bind(self.Sidebar, "BackgroundColor3", "Sidebar")

	local sidebarDivider = Util.Create("Frame", {
		Name = "SidebarDivider",
		Parent = self.Sidebar,
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
	})
	Theme:Bind(sidebarDivider, "BackgroundColor3", "Stroke")

	local userCard = Util.Create("Frame", {
		Name = "UserCard",
		Parent = self.Sidebar,
		Position = UDim2.new(0, 8, 1, -56),
		Size = UDim2.new(1, -16, 0, 48),
		BackgroundColor3 = Theme:Get("Element"),
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
	}, { corner(8) })
	Theme:Bind(userCard, "BackgroundColor3", "Element")
	local avatar = Util.Create("Frame", {
		Name = "Avatar",
		Parent = userCard,
		Position = UDim2.fromOffset(9, 10),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Theme:Get("Accent"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, { corner(7) })
	Theme:Bind(avatar, "BackgroundColor3", "Accent")
	local player = Players.LocalPlayer
	local playerName = config.UserName or (player and player.DisplayName) or "Veil User"
	local userImage = config.UserImage
	if not userImage and player then
		userImage = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48", player.UserId)
	end
	if userImage then
		Util.Create("ImageLabel", {
			Name = "AvatarImage",
			Parent = avatar,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = userImage,
			ScaleType = Enum.ScaleType.Crop,
		}, { corner(7) })
	else
		local initial = textLabel(avatar, {
			Size = UDim2.fromScale(1, 1),
			FontFace = Paint.Font.SemiBold,
			Text = string.sub(playerName, 1, 1):upper(),
			TextColor3 = Theme:Get("AccentInk"),
			TextSize = 12,
		})
		Theme:Bind(initial, "TextColor3", "AccentInk")
	end
	local userNameLabel = textLabel(userCard, {
		Position = UDim2.fromOffset(45, 8),
		Size = UDim2.new(1, -52, 0, 16),
		FontFace = Paint.Font.SemiBold,
		Text = playerName,
		TextColor3 = Theme:Get("Text"),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Theme:Bind(userNameLabel, "TextColor3", "Text")
	local userSubtitle = textLabel(userCard, {
		Position = UDim2.fromOffset(45, 24),
		Size = UDim2.new(1, -52, 0, 14),
		FontFace = Paint.Font.Regular,
		Text = config.UserSubtitle or "Veil UI · conectado",
		TextColor3 = Theme:Get("Muted"),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Theme:Bind(userSubtitle, "TextColor3", "Muted")

	self.Content = Util.Create("Frame", {
		Name = "ContentArea",
		Parent = self.Main,
		Position = UDim2.fromOffset(188, 44),
		Size = UDim2.new(1, -188, 1, -70),
		BackgroundTransparency = 1,
	})
	self.ContentHeader = Util.Create("Frame", {
		Name = "ContentHeader",
		Parent = self.Content,
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundTransparency = 1,
	})
	local defaultHeader = textLabel(self.ContentHeader, {
		Name = "DefaultHeader",
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 0, 20),
		FontFace = Paint.Font.SemiBold,
		Text = "",
		TextColor3 = Theme:Get("Text"),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	Theme:Bind(defaultHeader, "TextColor3", "Text")
	local defaultCount = textLabel(self.ContentHeader, {
		Name = "DefaultCount",
		Position = UDim2.fromOffset(14, 30),
		Size = UDim2.new(1, -28, 0, 14),
		FontFace = Paint.Font.Mono,
		Text = "",
		TextColor3 = Theme:Get("Dim"),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	Theme:Bind(defaultCount, "TextColor3", "Dim")

	self.StatusBar = Util.Create("Frame", {
		Name = "StatusBar",
		Parent = self.Main,
		Position = UDim2.new(0, 0, 1, -26),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = Theme:Get("StatusBar"),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
	})
	Theme:Bind(self.StatusBar, "BackgroundColor3", "StatusBar")
	local statusDivider = Util.Create("Frame", {
		Name = "TopBorder",
		Parent = self.StatusBar,
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
	})
	Theme:Bind(statusDivider, "BackgroundColor3", "Stroke")

	local onlineDot = Util.Create("Frame", {
		Name = "OnlineDot",
		Parent = self.StatusBar,
		Position = UDim2.fromOffset(13, 10),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme:Get("Success"),
		BorderSizePixel = 0,
	}, { corner(3) })
	Theme:Bind(onlineDot, "BackgroundColor3", "Success")
	self.StatusLabel = textLabel(self.StatusBar, {
		Name = "ConnectionStatus",
		Position = UDim2.fromOffset(25, 0),
		Size = UDim2.fromOffset(82, 26),
		FontFace = Paint.Font.Mono,
		Text = "Conectado",
		TextColor3 = Theme:Get("Muted"),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	Theme:Bind(self.StatusLabel, "TextColor3", "Muted")

	local function statusMetric(name, x, width, initialText)
		local metric = textLabel(self.StatusBar, {
			Name = name,
			Position = UDim2.fromOffset(x, 0),
			Size = UDim2.fromOffset(width, 26),
			FontFace = Paint.Font.Mono,
			Text = initialText,
			TextColor3 = Theme:Get("Dim"),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		Theme:Bind(metric, "TextColor3", "Dim")
		return metric
	end
	self.StatusFPS = statusMetric("FPS", 110, 76, "FPS --")
	self.StatusPing = statusMetric("Ping", 184, 88, "PING --")
	self.StatusPlayers = statusMetric("Players", 272, 105, "PLAYERS --")
	self.StatusClock = textLabel(self.StatusBar, {
		Name = "Clock",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.fromOffset(56, 26),
		FontFace = Paint.Font.Mono,
		Text = "",
		TextColor3 = Theme:Get("Muted"),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	Theme:Bind(self.StatusClock, "TextColor3", "Muted")

	self:Track(Util.MakeDraggable(self.Main, self.TopBar))
	self:Track(UserInputService.InputBegan:Connect(function(input, processed)
		if self._destroyed then return end
		if self._capturingKeybind then
			self:_handleKeyInput(input, true)
			return
		end
		if processed or self:_handleKeyInput(input, true) then return end
		if input.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end))
	self:Track(UserInputService.InputEnded:Connect(function(input)
		if not self._destroyed then
			self:_handleKeyInput(input, false)
		end
	end))

	local frameCount = 0
	local lastUpdate = os.clock()
	self:Track(RunService.RenderStepped:Connect(function()
		if self._destroyed then return end
		frameCount += 1
		local now = os.clock()
		if now - lastUpdate < 1 then return end

		local fps = math.floor(frameCount / (now - lastUpdate) + 0.5)
		frameCount = 0
		lastUpdate = now
		self.StatusFPS.Text = self._statusConfig.FPS and string.format("FPS %d", fps) or ""
		self.StatusPlayers.Text = self._statusConfig.Players and string.format("PLAYERS %d", #Players:GetPlayers()) or ""
		self.StatusClock.Text = self._statusConfig.Clock and os.date("%H:%M") or ""

		if self._statusConfig.Ping then
			local ping = "--"
			pcall(function()
				ping = tostring(math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5))
			end)
			self.StatusPing.Text = "PING " .. ping .. (ping == "--" and "" or "ms")
		else
			self.StatusPing.Text = ""
		end
	end))

	local function updateScale()
		local camera = Workspace.CurrentCamera
		if not camera then return end
		local viewport = camera.ViewportSize
		local width = math.max(1, self.Size.X.Scale * viewport.X + self.Size.X.Offset)
		local height = math.max(1, self.Size.Y.Scale * viewport.Y + self.Size.Y.Offset)
		self.Scale.Scale = math.min(1, math.max(0.25, math.min((viewport.X - 24) / width, (viewport.Y - 24) / height)))
	end
	local cameraConnection
	local function bindCamera()
		if cameraConnection then cameraConnection:Disconnect() end
		local camera = Workspace.CurrentCamera
		if camera then
			cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
			self:Track(cameraConnection)
			updateScale()
		end
	end
	self:Track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
	bindCamera()

	self._themeDisconnect = Theme:OnChanged(function()
		if self._destroyed then return end
		if minimizeButton.Parent then
			minimizeButton.BackgroundColor3 = Theme:Get("Element")
		end
		if closeButton.Parent then
			closeButton.BackgroundColor3 = Theme:Get("Element")
		end
	end)

	return self
end

function Window:Track(connection)
	if connection then
		table.insert(self._connections, connection)
	end
	return connection
end

function Window:RegisterKeybind(keybind)
	table.insert(self._keybinds, keybind)
	if keybind.Mode == "Always" then
		keybind:_setActive(true)
	end

	function Window:RegisterControl(control)
		if not control.Flag then return control end
		self._controls[control.Flag] = control
		local pending = self._pendingConfig[control.Flag]
		if pending ~= nil and type(control.Set) == "function" then
			control:Set(pending)
			self._pendingConfig[control.Flag] = nil
		end
		return control
	end
	if self._refreshKeybindList then
		self:_refreshKeybindList()
	end
end

function Window:BeginKeybindCapture(keybind)
	if self._capturingKeybind and self._capturingKeybind ~= keybind then
		self._capturingKeybind:_stopListening()
	end
	self._capturingKeybind = keybind
end

function Window:_handleKeyInput(input, began)
	local keyCode = input.KeyCode
	local keyboard = input.UserInputType == Enum.UserInputType.Keyboard
	local mouseButton = input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.MouseButton2
		or input.UserInputType == Enum.UserInputType.MouseButton3

	if self._capturingKeybind then
		if not began or (not keyboard and not mouseButton) then return true end
		local keybind = self._capturingKeybind
		self._capturingKeybind = nil
		keybind:Set(keyboard and keyCode == Enum.KeyCode.Escape and Enum.KeyCode.Unknown or keyCode)
		keybind:_stopListening()
		return true
	end

	if keyCode == Enum.KeyCode.Unknown then return false end
	local matched = false
	for _, keybind in ipairs(self._keybinds) do
		if keybind.Value == keyCode and keybind.Mode ~= "Always" then
			matched = true
			if began then
				keybind:_keyPressed()
			else
				keybind:_keyReleased()
			end
			if self._refreshKeybindList then
				self:_refreshKeybindList()
			end
		end
	end
	return matched
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

function Window:SetVisible(visible)
	if self._destroyed then return end
	self.Visible = visible == true
	self.Main.Visible = self.Visible
end

function Window:SetTheme(name)
	if not Theme.Themes[name] then
		return false
	end
	Theme:SetTheme(name)
	self.ThemeName = name
	return true
end

function Window:SetMinimized(minimized)
	if self._destroyed then return end
	self.Minimized = minimized == true
	self.Sidebar.Visible = not self.Minimized
	self.Content.Visible = not self.Minimized
	self.StatusBar.Visible = not self.Minimized
	self.Main.Size = self.Minimized
		and UDim2.new(self.Size.X.Scale, self.Size.X.Offset, 0, 44)
		or self.Size
end

function Window:SetStatusBar(config)
	for key, enabled in pairs(config or {}) do
		if self._statusConfig[key] ~= nil then
			self._statusConfig[key] = enabled == true
		end

		function Window:SaveConfig(name)
			assert(type(writefile) == "function", "Config files require executor writefile")
			ensureConfigFolders()
			local config = {}
			for flag, value in pairs(self.Flags) do
				config[flag] = encodeConfigValue(value)
			end
			writefile(configPath(name), HttpService:JSONEncode(config))
			return true
		end

		function Window:LoadConfig(name)
			assert(type(readfile) == "function" and type(isfile) == "function",
				"Loading configs requires executor readfile and isfile functions")
			local path = configPath(name)
			assert(isfile(path), "Config does not exist: " .. path)
			local config = HttpService:JSONDecode(readfile(path))
			assert(type(config) == "table", "Config file must contain a JSON object")
			for flag, encodedValue in pairs(config) do
				assert(type(flag) == "string", "Config flags must be strings")
				local value = decodeConfigValue(encodedValue)
				self.Flags[flag] = value
				local control = self._controls[flag]
				if control and type(control.Set) == "function" then
					control:Set(value)
					self._pendingConfig[flag] = nil
				else
					self._pendingConfig[flag] = value
				end
			end
			return true
		end
	end
end

function Window:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	if self._themeDisconnect then
		self._themeDisconnect()
		self._themeDisconnect = nil
	end
	if self._keybindListThemeDisconnect then
		self._keybindListThemeDisconnect()
		self._keybindListThemeDisconnect = nil
	end
	for _, connection in ipairs(self._connections) do
		if type(connection) == "function" then
			connection()
		elseif connection.Connected then
			connection:Disconnect()
		end
	end
	table.clear(self._connections)
	if self.ScreenGui then
		self.ScreenGui:Destroy()
	end
end

return Window

	end,
	['WindowTabs'] = function(__require)
-- WindowTabs.lua · Veil UI
-- Extiende Window con AddSection, AddTab, SelectTab, UpdateCount
-- Initializes the tab API on a Window class.

local Theme = __require('Theme')
local Util = __require('Util')
local Paint = __require('Paint')
local Tab = __require('Tab')

return function(Window)
	function Window:_initTabs()
		if self._tabsReady then return end
		self._tabsReady = true
		self.Tabs = {}
		self._layoutOrder = 0

		self.TabList = Util.Create("ScrollingFrame", {
			Name = "TabList",
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(1, 0, 1, -80),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Parent = self.Sidebar,
		}, {
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
			Util.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
		})

		for _, child in ipairs(self.ContentHeader:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		self.HeaderTitle = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(14, 10),
			Size = UDim2.new(1, -140, 0, 18),
			FontFace = Paint.Font.SemiBold,
			TextSize = 15,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = self.ContentHeader,
		})
		Theme:Bind(self.HeaderTitle, "TextColor3", "Text")

		self.HeaderDesc = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(14, 30),
			Size = UDim2.new(1, -140, 0, 14),
			FontFace = Paint.Font.Regular,
			TextSize = 11,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = self.ContentHeader,
		})
		Theme:Bind(self.HeaderDesc, "TextColor3", "Dim")

		self.HeaderCount = Util.Create("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(110, 14),
			FontFace = Paint.Font.Mono,
			TextSize = 11,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = self.ContentHeader,
		})
		Theme:Bind(self.HeaderCount, "TextColor3", "Dim")

		local line = Util.Create("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, -1),
			BorderSizePixel = 0,
			Parent = self.ContentHeader,
		})
		Theme:Bind(line, "BackgroundColor3", "Stroke")

		self.Pages = Util.Create("Frame", {
			Name = "Pages",
			Position = UDim2.fromOffset(0, 54),
			Size = UDim2.new(1, 0, 1, -54),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = self.Content,
		})
	end

	function Window:_nextOrder()
		self._layoutOrder += 1
		return self._layoutOrder
	end

	function Window:AddSection(name)
		self:_initTabs()
		local lbl = Util.Create("TextLabel", {
			Name = "Section_" .. name,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 28),
			FontFace = Paint.Font.Mono,
			TextSize = 10,
			Text = string.upper(name),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			LayoutOrder = self:_nextOrder(),
			Parent = self.TabList,
		}, {
			Util.Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingBottom = UDim.new(0, 6) }),
		})
		Theme:Bind(lbl, "TextColor3", "Dim")
		return lbl
	end

	function Window:AddTab(config)
		self:_initTabs()
		local tab = Tab.new(self, config)
		table.insert(self.Tabs, tab)
		if not self.ActiveTab then
			self:SelectTab(tab)
		end
		return tab
	end

	function Window:SelectTab(target)
		if typeof(target) == "string" then
			for _, t in ipairs(self.Tabs) do
				if t.Name == target then
					target = t
					break
				end
			end
		end
		if type(target) ~= "table" or self.ActiveTab == target then return end
		self.ActiveTab = target
		for _, t in ipairs(self.Tabs) do
			t:SetSelected(t == target)
		end
		self.HeaderTitle.Text = target.Name
		self.HeaderDesc.Text = target.Description
		self:UpdateCount()
	end

	function Window:UpdateCount()
		local tab = self.ActiveTab
		if tab and self.HeaderCount then
			self.HeaderCount.Text = tab.Elements .. (tab.Elements == 1 and " elemento" or " elementos")
		end
	end

	return Window
end

	end,
}

local __cache = {}
local function __require(name)
	if __cache[name] ~= nil then return __cache[name] end
	local factory = __modules[name]
	assert(factory, "Veil module not found: " .. tostring(name))
	local value = factory(__require)
	__cache[name] = value
	return value
end

local Window = __require("Window")
__require("WindowTabs")(Window)
__require("Elements.Attach")
__require("Elements.Notification").Attach(Window)
__require("Elements.Search").Attach(Window)
__require("Elements.Loader").Attach(Window)
local KeybindList = __require("KeybindList")
KeybindList.Attach(Window)
local Theme = __require("Theme")
local Icons = __require("Icons")
local Module = __require("Elements.Module")

local function ensureIconFolder()
	assert(type(isfolder) == "function" and type(makefolder) == "function", "Icon caching requires executor isfolder and makefolder functions")
	if not isfolder("VeilUI") then makefolder("VeilUI") end
	if not isfolder("VeilUI/icons") then makefolder("VeilUI/icons") end
end

Icons.SetAssetResolver(function(name, source)
	if type(source) ~= "string" or not source:match("^https?://") then return source end
	assert(type(game.HttpGet) == "function" and type(writefile) == "function" and type(isfile) == "function" and type(getcustomasset) == "function", "Remote icon caching requires HttpGet, writefile, isfile and getcustomasset")
	ensureIconFolder()
	local filename = tostring(name):lower():gsub("[^%w_-]", "-") .. ".png"
	local path = "VeilUI/icons/" .. filename
	if not isfile(path) then writefile(path, game:HttpGet(source)) end
	return getcustomasset(path)
end)

local Veil = {
	Version = "1.0.0",
	Window = Window,
	Theme = Theme,
	Icons = Icons,
	Module = Module,
	KeybindList = KeybindList,
}

function Veil.CreateWindow(first, second)
	local config = first == Veil and second or first
	return Window.new(config)
end

function Veil:SetTheme(name)
	return Theme:SetTheme(name)
end

return Veil
