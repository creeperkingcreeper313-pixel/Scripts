local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local NAME = "OnValtic"
local PASSWORD = "1234"
local TOGGLE_KEY = Enum.KeyCode.RightShift
local JUMP_COOLDOWN = 0.2

local COLOR = {
	base = Color3.fromRGB(17, 20, 34),
	card = Color3.fromRGB(29, 33, 54),
	accent = Color3.fromRGB(124, 92, 255),
	accent2 = Color3.fromRGB(0, 212, 255),
	text = Color3.fromRGB(238, 240, 255),
	muted = Color3.fromRGB(145, 150, 185),
	off = Color3.fromRGB(65, 70, 100),
	danger = Color3.fromRGB(255, 80, 110),
}

local player = Players.LocalPlayer
local guiParent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

local previous = guiParent:FindFirstChild(NAME)
if previous then
	previous:Destroy()
end

local connections = {}
local function connect(signal, callback)
	table.insert(connections, signal:Connect(callback))
end

local function create(className, props, parent)
	local instance = Instance.new(className)
	for key, value in pairs(props) do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function tween(instance, duration, props, style)
	local info = TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local t = TweenService:Create(instance, info, props)
	t:Play()
	return t
end

local function corner(parent, radius)
	create("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function glowBorder(parent)
	local stroke = create("UIStroke", {
		Thickness = 2,
		Color = Color3.new(1, 1, 1),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
	local gradient = create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, COLOR.accent),
			ColorSequenceKeypoint.new(0.5, COLOR.accent2),
			ColorSequenceKeypoint.new(1, COLOR.accent),
		}),
	}, stroke)
	TweenService:Create(gradient,
		TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
		{ Rotation = 360 }):Play()
end

local function label(parent, text, size, color, position, dimensions, bold)
	return create("TextLabel", {
		BackgroundTransparency = 1,
		Text = text,
		TextSize = size,
		TextColor3 = color,
		Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = position,
		Size = dimensions,
	}, parent)
end

local function button(parent, text, position, dimensions, color)
	local b = create("TextButton", {
		Text = text,
		TextSize = 15,
		Font = Enum.Font.GothamBold,
		TextColor3 = COLOR.text,
		BackgroundColor3 = color,
		AutoButtonColor = false,
		Position = position,
		Size = dimensions,
	}, parent)
	corner(b, 10)
	connect(b.MouseEnter, function()
		tween(b, 0.15, { BackgroundTransparency = 0.25 })
	end)
	connect(b.MouseLeave, function()
		tween(b, 0.15, { BackgroundTransparency = 0 })
	end)
	return b
end

-- Returns a function that tells whether the last press turned into a drag.
local function makeDraggable(handle, target)
	local activeInput, startPointer, startPosition
	local moved = false

	connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			activeInput, startPointer, startPosition = input, input.Position, target.Position
			moved = false
		end
	end)

	connect(UserInputService.InputChanged, function(input)
		if not activeInput then
			return
		end
		local isMouse = activeInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		if not isMouse and input ~= activeInput then
			return
		end
		local delta = input.Position - startPointer
		if delta.Magnitude > 8 then
			moved = true
		end
		if moved then
			target.Position = UDim2.new(
				startPosition.X.Scale, startPosition.X.Offset + delta.X,
				startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
		end
	end)

	connect(UserInputService.InputEnded, function(input)
		if activeInput and (input == activeInput
			or (activeInput.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			activeInput = nil
		end
	end)

	return function()
		return moved
	end
end

local gui = create("ScreenGui", {
	Name = NAME,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 100,
}, guiParent)

local function panel(width, height)
	local frame = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(width, height),
		BackgroundColor3 = COLOR.base,
		Active = true,
		Visible = false,
	}, gui)
	corner(frame, 16)
	glowBorder(frame)
	local scale = create("UIScale", { Scale = 0 }, frame)
	return frame, scale
end

local popTokens = {}
local function setShown(frame, scale, shown)
	popTokens[frame] = (popTokens[frame] or 0) + 1
	local token = popTokens[frame]
	if shown then
		frame.Visible = true
		tween(scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	else
		tween(scale, 0.2, { Scale = 0 })
		task.delay(0.2, function()
			if popTokens[frame] == token then
				frame.Visible = false
			end
		end)
	end
end

-- Password screen
local lock, lockScale = panel(280, 190)
local lockTitle = label(lock, NAME, 26, COLOR.text, UDim2.fromOffset(0, 14), UDim2.new(1, 0, 0, 30), true)
lockTitle.TextXAlignment = Enum.TextXAlignment.Center
local lockHint = label(lock, "Escribe la contraseña", 13, COLOR.muted,
	UDim2.fromOffset(0, 46), UDim2.new(1, 0, 0, 18))
lockHint.TextXAlignment = Enum.TextXAlignment.Center

local passwordBox = create("TextBox", {
	Text = "",
	PlaceholderText = "Contraseña",
	PlaceholderColor3 = COLOR.muted,
	TextColor3 = COLOR.text,
	TextSize = 16,
	Font = Enum.Font.Gotham,
	BackgroundColor3 = COLOR.card,
	ClearTextOnFocus = false,
	Position = UDim2.fromOffset(20, 76),
	Size = UDim2.new(1, -40, 0, 40),
}, lock)
corner(passwordBox, 10)

local enterButton = button(lock, "Entrar", UDim2.fromOffset(20, 130), UDim2.new(1, -40, 0, 40), COLOR.accent)

-- Main menu
local menu, menuScale = panel(310, 232)
local titleBar = create("Frame", {
	BackgroundTransparency = 1,
	Active = true,
	Size = UDim2.new(1, 0, 0, 50),
}, menu)
label(titleBar, NAME, 22, COLOR.text, UDim2.fromOffset(16, 0), UDim2.new(1, -110, 1, 0), true)
local minimizeButton = button(titleBar, "–", UDim2.new(1, -80, 0, 10), UDim2.fromOffset(30, 30), COLOR.card)
local closeButton = button(titleBar, "X", UDim2.new(1, -44, 0, 10), UDim2.fromOffset(30, 30), COLOR.danger)
makeDraggable(titleBar, menu)

local function card(y, height)
	local frame = create("Frame", {
		BackgroundColor3 = COLOR.card,
		Position = UDim2.fromOffset(14, y),
		Size = UDim2.new(1, -28, 0, height),
	}, menu)
	corner(frame, 12)
	local stroke = create("UIStroke", { Color = COLOR.accent, Transparency = 0.8, Thickness = 1 }, frame)
	connect(frame.MouseEnter, function()
		tween(stroke, 0.2, { Transparency = 0.1 })
	end)
	connect(frame.MouseLeave, function()
		tween(stroke, 0.2, { Transparency = 0.8 })
	end)
	return frame
end

local jumpCard = card(58, 76)
label(jumpCard, "Infinite Jump", 17, COLOR.text, UDim2.fromOffset(14, 14), UDim2.new(1, -90, 0, 22), true)
local jumpState = label(jumpCard, "Desactivado", 13, COLOR.muted,
	UDim2.fromOffset(14, 42), UDim2.new(1, -90, 0, 18))

local switch = create("TextButton", {
	Text = "",
	AutoButtonColor = false,
	BackgroundColor3 = COLOR.off,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -14, 0.5, 0),
	Size = UDim2.fromOffset(54, 28),
}, jumpCard)
corner(switch, 14)
local knob = create("Frame", {
	BackgroundColor3 = COLOR.text,
	Position = UDim2.fromOffset(3, 3),
	Size = UDim2.fromOffset(22, 22),
}, switch)
corner(knob, 11)

local infoCard = card(144, 74)
label(infoCard, "Controles", 15, COLOR.text, UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 20), true)
label(infoCard, "RightShift: abrir o cerrar el menú", 13, COLOR.muted,
	UDim2.fromOffset(14, 32), UDim2.new(1, -28, 0, 16))
label(infoCard, "Móvil: usa – y el cuadro flotante", 13, COLOR.muted,
	UDim2.fromOffset(14, 50), UDim2.new(1, -28, 0, 16))

-- Floating button
local floating = create("TextButton", {
	Text = "OV",
	TextSize = 20,
	Font = Enum.Font.GothamBold,
	TextColor3 = COLOR.text,
	BackgroundColor3 = COLOR.base,
	AutoButtonColor = false,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0, 50, 0.4, 0),
	Size = UDim2.fromOffset(58, 58),
	Visible = false,
}, gui)
corner(floating, 16)
glowBorder(floating)
local floatingScale = create("UIScale", { Scale = 0 }, floating)
local floatingWasDragged = makeDraggable(floating, floating)

local unlocked = false
local menuOpen = false

local function setMenuOpen(open)
	menuOpen = open
	setShown(menu, menuScale, open)
	setShown(floating, floatingScale, not open)
end

local checking = false
local function tryUnlock()
	if unlocked or checking then
		return
	end
	if passwordBox.Text == PASSWORD then
		unlocked = true
		passwordBox:ReleaseFocus()
		setShown(lock, lockScale, false)
		setMenuOpen(true)
		return
	end
	checking = true
	lockHint.Text = "Contraseña incorrecta"
	lockHint.TextColor3 = COLOR.danger
	passwordBox.Text = ""
	for _, offset in ipairs({ -12, 12, -8, 8, -4, 4, 0 }) do
		tween(lock, 0.04, { Position = UDim2.new(0.5, offset, 0.5, 0) }).Completed:Wait()
	end
	checking = false
end

connect(enterButton.Activated, tryUnlock)
connect(passwordBox.FocusLost, function(enterPressed)
	if enterPressed then
		tryUnlock()
	end
end)

local jumpEnabled = false
local lastJump = 0

connect(switch.Activated, function()
	jumpEnabled = not jumpEnabled
	jumpState.Text = jumpEnabled and "Activado" or "Desactivado"
	tween(jumpState, 0.2, { TextColor3 = jumpEnabled and COLOR.accent2 or COLOR.muted })
	tween(switch, 0.2, { BackgroundColor3 = jumpEnabled and COLOR.accent or COLOR.off })
	tween(knob, 0.25, { Position = UDim2.fromOffset(jumpEnabled and 29 or 3, 3) }, Enum.EasingStyle.Back)
end)

connect(UserInputService.JumpRequest, function()
	if not jumpEnabled or os.clock() - lastJump < JUMP_COOLDOWN then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		lastJump = os.clock()
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

connect(minimizeButton.Activated, function()
	setMenuOpen(false)
end)

connect(floating.Activated, function()
	if not floatingWasDragged() then
		setMenuOpen(true)
	end
end)

connect(UserInputService.InputBegan, function(input, processed)
	if unlocked and not processed and input.KeyCode == TOGGLE_KEY then
		setMenuOpen(not menuOpen)
	end
end)

connect(closeButton.Activated, function()
	gui:Destroy()
end)

connect(gui.Destroying, function()
	jumpEnabled = false
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
end)

setShown(lock, lockScale, true)
