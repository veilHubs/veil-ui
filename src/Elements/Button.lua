-- Elements/Button.lua · Veil UI · Fase 3
-- Normal / Primary / Danger + Confirm (2.5s)

local Util = require(script.Parent.Parent.Util)
local Paint = require(script.Parent.Parent.Paint)
local Icons = require(script.Parent.Parent.Icons)
local Common = require(script.Parent.Common)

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
