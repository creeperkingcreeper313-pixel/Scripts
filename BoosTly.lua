--==========================================================
-- BoosTly  |  PARTE 1 de 4  (base + ventana)
--==========================================================
local ScriptName = "BoosTly"
local PASSWORD = "1234"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local ACCENT = Color3.fromRGB(155, 92, 255)
local BG = Color3.fromRGB(16, 16, 22)
local PANEL = Color3.fromRGB(24, 24, 33)
local OFF = Color3.fromRGB(45, 45, 60)
local TEXT = Color3.fromRGB(235, 235, 245)
local MUTED = Color3.fromRGB(140, 140, 160)

local state = {
	infJump = false,
	aim = false,
	aimFast = false,
	fov = 220,
	esp = false,
	hitbox = 1.0,
}

local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do
		i[k] = v
	end
	i.Parent = parent
	return i
end

local function corner(i, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = i
end

local function stroke(i, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = th
	s.Transparency = tr or 0
	s.Parent = i
end

local function drag(frame, handle)
	local dragging = false
	local startPos, startFrame
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = input.Position
			startFrame = frame.Position
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - startPos
			frame.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + d.X, startFrame.Y.Scale, startFrame.Y.Offset + d.Y)
		end
	end)
end

pcall(function()
	local p = (gethui and gethui()) or game:GetService("CoreGui")
	local o = p:FindFirstChild("BoosTly")
	if o then
		o:Destroy()
	end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "BoosTly"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
local okParent = pcall(function()
	gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not okParent or not gui.Parent then
	gui.Parent = LP:WaitForChild("PlayerGui")
end

local win = new("Frame", {
	Size = UDim2.fromOffset(400, 540),
	Position = UDim2.new(0.5, -200, 0.5, -270),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
}, gui)
corner(win, 12)
stroke(win, ACCENT, 1, 0.6)

local titleBar = new("Frame", {
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = PANEL,
	BorderSizePixel = 0,
}, win)
corner(titleBar, 12)

new("TextLabel", {
	Size = UDim2.new(1, -90, 1, 0),
	Position = UDim2.fromOffset(16, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextColor3 = TEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = ScriptName,
}, titleBar)

local closeBtn = new("TextButton", {
	Size = UDim2.fromOffset(26, 26),
	Position = UDim2.new(1, -36, 0, 7),
	BackgroundColor3 = OFF,
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextColor3 = TEXT,
	Text = "X",
}, titleBar)
corner(closeBtn, 8)
drag(win, titleBar)

local floatBtn = new("TextButton", {
	Size = UDim2.fromOffset(46, 46),
	Position = UDim2.new(0, 40, 0.5, -23),
	BackgroundColor3 = ACCENT,
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 22,
	TextColor3 = Color3.new(1, 1, 1),
	Text = "≡",
	Visible = false,
	ZIndex = 50,
}, gui)
corner(floatBtn, 23)
drag(floatBtn, floatBtn)

closeBtn.MouseButton1Click:Connect(function()
	win.Visible = false
	floatBtn.Visible = true
end)
floatBtn.MouseButton1Click:Connect(function()
	win.Visible = true
	floatBtn.Visible = false
end)--==========================================================
-- BoosTly  |  PARTE 2 de 4  (contraseña + controles)
--==========================================================
local passPanel = new("Frame", {
	Size = UDim2.new(1, 0, 1, -40),
	Position = UDim2.fromOffset(0, 40),
	BackgroundTransparency = 1,
}, win)

new("TextLabel", {
	Size = UDim2.new(1, -40, 0, 24),
	Position = UDim2.new(0, 20, 0, 110),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 17,
	TextColor3 = TEXT,
	Text = "Introduce la contraseña",
}, passPanel)

local box = new("TextBox", {
	Size = UDim2.new(1, -80, 0, 38),
	Position = UDim2.new(0, 40, 0, 150),
	BackgroundColor3 = PANEL,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	TextSize = 15,
	TextColor3 = TEXT,
	PlaceholderText = "Contraseña...",
	PlaceholderColor3 = MUTED,
	ClearTextOnFocus = false,
}, passPanel)
corner(box, 8)
stroke(box, OFF, 1, 0)

local enterBtn = new("TextButton", {
	Size = UDim2.new(1, -80, 0, 34),
	Position = UDim2.new(0, 40, 0, 198),
	BackgroundColor3 = ACCENT,
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = Color3.new(1, 1, 1),
	Text = "Entrar",
}, passPanel)
corner(enterBtn, 8)

local err = new("TextLabel", {
	Size = UDim2.new(1, -80, 0, 20),
	Position = UDim2.new(0, 40, 0, 240),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(255, 90, 90),
}, passPanel)

local content = new("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -40),
	Position = UDim2.fromOffset(0, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = ACCENT,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Visible = false,
}, win)

new("UIPadding", {
	PaddingTop = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 12),
	PaddingBottom = UDim.new(0, 12),
}, content)

new("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, content)

local function section(name)
	local f = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = PANEL,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, content)
	corner(f, 8)
	new("TextLabel", {
		Size = UDim2.new(1, -24, 0, 22),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = ACCENT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.upper(name),
	}, f)
	local body = new("Frame", {
		Size = UDim2.new(1, -24, 0, 0),
		Position = UDim2.fromOffset(12, 30),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, f)
	new("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, body)
	new("UIPadding", { PaddingBottom = UDim.new(0, 10) }, body)
	return body
end

local function createToggle(parent, text, default, callback)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
	}, parent)
	new("TextLabel", {
		Size = UDim2.new(1, -64, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, row)
	local btn = new("TextButton", {
		Size = UDim2.fromOffset(46, 22),
		Position = UDim2.new(1, -46, 0.5, -11),
		BackgroundColor3 = OFF,
		BorderSizePixel = 0,
		Text = "",
	}, row)
	corner(btn, 11)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, btn)
	corner(knob, 8)

	local value = default
	local function apply()
		if value then
			btn.BackgroundColor3 = ACCENT
			knob.Position = UDim2.fromOffset(27, 3)
		else
			btn.BackgroundColor3 = OFF
			knob.Position = UDim2.fromOffset(3, 3)
		end
		callback(value)
	end

	btn.MouseButton1Click:Connect(function()
		value = not value
		apply()
	end)
	apply()
end

local function createSegment(parent, options, default, callback)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
	}, parent)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
	}, row)
	local current = default
	local buttons = {}
	local function apply()
		for name, b in pairs(buttons) do
			b.BackgroundColor3 = (name == current) and ACCENT or OFF
		end
	end
	for _, name in ipairs(options) do
		local b = new("TextButton", {
			Size = UDim2.new(0.5, -3, 1, 0),
			BackgroundColor3 = OFF,
			BorderSizePixel = 0,
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextColor3 = TEXT,
			Text = name,
		}, row)
		corner(b, 6)
		buttons[name] = b
		b.MouseButton1Click:Connect(function()
			current = name
			apply()
			callback(name)
		end)
	end
	apply()
end

local function createSlider(parent, text, min, max, default, suffix, callback)
	local holder = new("Frame", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
	}, parent)
	local label = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = MUTED,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	}, holder)
	local track = new("Frame", {
		Size = UDim2.new(1, 0, 0, 6),
		Position = UDim2.new(0, 0, 0, 28),
		BackgroundColor3 = OFF,
		BorderSizePixel = 0,
	}, holder)
	corner(track, 3)
	local fill = new("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = ACCENT,
		BorderSizePixel = 0,
	}, track)
	corner(fill, 3)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.new(0, -6, 0.5, -6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, track)
	corner(knob, 6)

	local dragging = false
	local function set(v)
		v = math.clamp(v, min, max)
		local a = (v - min) / (max - min)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, -6, 0.5, -6)
		label.Text = text .. ": " .. string.format("%.1f", v) .. (suffix or "")
		callback(v)
	end
	local function fromX(x)
		local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
		set(min + rel * (max - min))
	end
	local function bind(o)
		o.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				fromX(input.Position.X)
			end
		end)
	end
	bind(track)
	bind(knob)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromX(input.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	set(default)
	return set
end
--==========================================================
-- BoosTly  |  PARTE 3 de 4  (módulos)
--==========================================================
UIS.JumpRequest:Connect(function()
	if state.infJump then
		local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

local boxes = {}
local espConns = {}

local function removeBox(plr)
	if boxes[plr] then
		boxes[plr]:Destroy()
		boxes[plr] = nil
	end
end

local function addBox(plr)
	if not state.esp or plr == LP then
		return
	end
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	removeBox(plr)
	local b = Instance.new("BoxHandleAdornment")
	b.Name = "BoosTlyHitbox"
	b.Adornee = hrp
	b.AlwaysOnTop = true
	b.ZIndex = 5
	b.Transparency = 0.55
	b.Color3 = ACCENT
	b.Size = Vector3.new(4, 5, 4) * state.hitbox
	b.Parent = hrp
	boxes[plr] = b
end

local function refreshBoxSizes()
	for _, b in pairs(boxes) do
		if b and b.Parent then
			b.Size = Vector3.new(4, 5, 4) * state.hitbox
		end
	end
end

local function startEsp()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			addBox(plr)
			table.insert(espConns, plr.CharacterAdded:Connect(function()
				task.wait(0.6)
				addBox(plr)
			end))
		end
	end
	table.insert(espConns, Players.PlayerAdded:Connect(function(plr)
		if plr == LP then
			return
		end
		addBox(plr)
		table.insert(espConns, plr.CharacterAdded:Connect(function()
			task.wait(0.6)
			addBox(plr)
		end))
	end))
	table.insert(espConns, Players.PlayerRemoving:Connect(function(plr)
		removeBox(plr)
	end))
end

local function stopEsp()
	for _, c in ipairs(espConns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	espConns = {}
	for plr in pairs(boxes) do
		removeBox(plr)
	end
end

local targetCircle, fovCircle
if Drawing then
	pcall(function()
		targetCircle = Drawing.new("Circle")
		targetCircle.Thickness = 2
		targetCircle.Filled = false
		targetCircle.Color = ACCENT
		targetCircle.Transparency = 1
		targetCircle.Visible = false
		fovCircle = Drawing.new("Circle")
		fovCircle.Thickness = 1
		fovCircle.Filled = false
		fovCircle.Color = Color3.new(1, 1, 1)
		fovCircle.Transparency = 0.22
		fovCircle.Visible = false
	end)
end

local function getTarget(cam, center)
	local best, bestHead, bestDist
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
			if hum and head and hum.Health > 0 then
				local sp, onScreen = cam:WorldToViewportPoint(head.Position)
				if onScreen then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d <= state.fov and (not bestDist or d < bestDist) then
						best, bestHead, bestDist = plr, head, d
					end
				end
			end
		end
	end
	return best, bestHead
end

RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	if not state.aim then
		if targetCircle then
			targetCircle.Visible = false
		end
		if fovCircle then
			fovCircle.Visible = false
		end
		return
	end
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	if fovCircle then
		fovCircle.Position = center
		fovCircle.Radius = state.fov
		fovCircle.Visible = true
	end
	local plr, head = getTarget(cam, center)
	if not plr or not head then
		if targetCircle then
			targetCircle.Visible = false
		end
		return
	end
	local sp = cam:WorldToViewportPoint(head.Position)
	if targetCircle then
		local dist = (head.Position - cam.CFrame.Position).Magnitude
		targetCircle.Position = Vector2.new(sp.X, sp.Y)
		targetCircle.Radius = math.clamp(2200 / math.max(dist, 1), 14, 70)
		targetCircle.Visible = true
	end
	local goal = CFrame.lookAt(cam.CFrame.Position, head.Position)
	local base = state.aimFast and 0.30 or 0.05
	local alpha = math.clamp(base * (dt * 60), 0, 1)
	cam.CFrame = cam.CFrame:Lerp(goal, alpha)
end)
--==========================================================
-- BoosTly  |  PARTE 4 de 4  (secciones + arranque)
--==========================================================
local sJump = section("Movimiento")
createToggle(sJump, "Infinite Jump", false, function(v)
	state.infJump = v
end)

local sAim = section("Aim Assist")
createToggle(sAim, "Activar AimAssist", false, function(v)
	state.aim = v
end)
createSegment(sAim, { "Lento", "Rápido" }, "Lento", function(v)
	state.aimFast = (v == "Rápido")
end)
createSlider(sAim, "FOV", 60, 400, 220, "px", function(v)
	state.fov = v
end)

local sEsp = section("ESP")
createToggle(sEsp, "Hitbox en jugadores", false, function(v)
	state.esp = v
	if v then
		startEsp()
	else
		stopEsp()
	end
end)
local setHitbox = createSlider(sEsp, "Tamaño de hitbox", 0.5, 3.0, 1.0, "x", function(v)
	state.hitbox = v
	refreshBoxSizes()
end)
local normalBtn = new("TextButton", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundColor3 = OFF,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = TEXT,
	Text = "Tamaño normal (1.0x)",
}, sEsp)
corner(normalBtn, 6)
normalBtn.MouseButton1Click:Connect(function()
	setHitbox(1.0)
end)

new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 18),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = MUTED,
	Text = ScriptName .. "  •  v1.0",
}, content)

local function submit()
	if box.Text == PASSWORD then
		passPanel.Visible = false
		content.Visible = true
	else
		err.Text = "Contraseña incorrecta"
		box.Text = ""
	end
end

enterBtn.MouseButton1Click:Connect(submit)
box.FocusLost:Connect(function(enter)
	if enter then
		submit()
	end
end)

print("[BoosTly] cargado correctamente")