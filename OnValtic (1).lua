local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local NAME = "OnValtic"
local PASSWORD = "1234"
local TOGGLE_KEY = Enum.KeyCode.RightShift
local JUMP_COOLDOWN = 0.2
local MAX_FALL_SPEED = 40 -- studs/s
local HITBOX_SIZE = Vector3.new(10, 10, 10)
local REFRESH_INTERVAL = 0.2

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
local menu, menuScale = panel(310, 266)
local titleBar = create("Frame", {
	BackgroundTransparency = 1,
	Active = true,
	Size = UDim2.new(1, 0, 0, 50),
}, menu)
label(titleBar, NAME, 22, COLOR.text, UDim2.fromOffset(16, 0), UDim2.new(1, -110, 1, 0), true)
local minimizeButton = button(titleBar, "–", UDim2.new(1, -80, 0, 10), UDim2.fromOffset(30, 30), COLOR.card)
local closeButton = button(titleBar, "X", UDim2.new(1, -44, 0, 10), UDim2.fromOffset(30, 30), COLOR.danger)
makeDraggable(titleBar, menu)

local jumpEnabled, espEnabled, hitboxEnabled = false, false, false

local function toggleCard(y, title, description, onChange)
	local frame = create("Frame", {
		BackgroundColor3 = COLOR.card,
		Position = UDim2.fromOffset(14, y),
		Size = UDim2.new(1, -28, 0, 56),
	}, menu)
	corner(frame, 12)
	local stroke = create("UIStroke", { Color = COLOR.accent, Transparency = 0.8, Thickness = 1 }, frame)
	connect(frame.MouseEnter, function()
		tween(stroke, 0.2, { Transparency = 0.1 })
	end)
	connect(frame.MouseLeave, function()
		tween(stroke, 0.2, { Transparency = 0.8 })
	end)
	label(frame, title, 16, COLOR.text, UDim2.fromOffset(14, 8), UDim2.new(1, -90, 0, 22), true)
	label(frame, description, 12, COLOR.muted, UDim2.fromOffset(14, 32), UDim2.new(1, -90, 0, 16))

	local switch = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = COLOR.off,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(54, 28),
	}, frame)
	corner(switch, 14)
	local knob = create("Frame", {
		BackgroundColor3 = COLOR.text,
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(22, 22),
	}, switch)
	corner(knob, 11)

	local enabled = false
	connect(switch.Activated, function()
		enabled = not enabled
		tween(switch, 0.2, { BackgroundColor3 = enabled and COLOR.accent or COLOR.off })
		tween(knob, 0.25, { Position = UDim2.fromOffset(enabled and 29 or 3, 3) }, Enum.EasingStyle.Back)
		onChange(enabled)
	end)
end

local espObjects = {} -- [player] = { highlight, tag, text, character }
local originalRoots = {} -- [HumanoidRootPart] = properties before the hitbox change

local function removeEsp(target)
	local esp = espObjects[target]
	if esp then
		esp.highlight:Destroy()
		esp.tag:Destroy()
		espObjects[target] = nil
	end
end

local function restoreHitbox(root)
	local original = originalRoots[root]
	if original then
		for property, value in pairs(original) do
			root[property] = value
		end
		originalRoots[root] = nil
	end
end

local function clearEsp()
	for target in pairs(espObjects) do
		removeEsp(target)
	end
end

local function clearHitboxes()
	for root in pairs(originalRoots) do
		restoreHitbox(root)
	end
end

local function updateEsp(target, character, humanoid, root)
	local head = character:FindFirstChild("Head") or root
	local esp = espObjects[target]
	if esp and (esp.character ~= character or not esp.highlight.Parent or not esp.tag.Parent) then
		removeEsp(target)
		esp = nil
	end
	if not esp then
		local highlight = create("Highlight", {
			Name = "OnValticESP",
			Adornee = character,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			FillColor = COLOR.danger,
			FillTransparency = 0.6,
			OutlineColor = COLOR.text,
		}, character)
		local tag = create("BillboardGui", {
			Name = "OnValticTag",
			Adornee = head,
			AlwaysOnTop = true,
			Size = UDim2.fromOffset(200, 32),
			StudsOffset = Vector3.new(0, 2.5, 0),
		}, head)
		local text = label(tag, "", 13, COLOR.text, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), true)
		text.TextXAlignment = Enum.TextXAlignment.Center
		text.TextStrokeTransparency = 0.3
		esp = { highlight = highlight, tag = tag, text = text, character = character }
		espObjects[target] = esp
	end
	local ownCharacter = player.Character
	local ownRoot = ownCharacter and ownCharacter:FindFirstChild("HumanoidRootPart")
	local distance = ownRoot and string.format("%d m", (ownRoot.Position - root.Position).Magnitude) or "?"
	esp.text.Text = string.format("%s\n%d HP | %s", target.DisplayName, humanoid.Health, distance)
end

local function applyHitbox(root)
	if not originalRoots[root] then
		originalRoots[root] = {
			Size = root.Size,
			Transparency = root.Transparency,
			CanCollide = root.CanCollide,
			Massless = root.Massless,
		}
	end
	root.Size = HITBOX_SIZE
	root.Transparency = 0.7
	root.CanCollide = false
	root.Massless = true
end

local function refreshPlayers()
	for _, target in ipairs(Players:GetPlayers()) do
		if target ~= player then
			local character = target.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local alive = humanoid and root and humanoid.Health > 0
			if alive and espEnabled then
				updateEsp(target, character, humanoid, root)
			else
				removeEsp(target)
			end
			if root then
				if alive and hitboxEnabled then
					applyHitbox(root)
				else
					restoreHitbox(root)
				end
			end
		end
	end
	for root in pairs(originalRoots) do
		if not root.Parent then
			originalRoots[root] = nil
		end
	end
end

toggleCard(54, "Infinite Jump", "Con caída frenada", function(on)
	jumpEnabled = on
end)
toggleCard(116, "ESP", "Jugadores a través de paredes", function(on)
	espEnabled = on
	refreshPlayers()
end)
toggleCard(178, "Hitbox", "Agranda la caja de los jugadores", function(on)
	hitboxEnabled = on
	refreshPlayers()
end)

local hint = label(menu, "RightShift o –: ocultar el menú", 12, COLOR.muted,
	UDim2.fromOffset(0, 240), UDim2.new(1, 0, 0, 18))
hint.TextXAlignment = Enum.TextXAlignment.Center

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

local lastJump = 0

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

local sinceRefresh = 0
connect(RunService.Heartbeat, function(deltaTime)
	if jumpEnabled then
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			local velocity = root.AssemblyLinearVelocity
			if velocity.Y < -MAX_FALL_SPEED then
				root.AssemblyLinearVelocity = Vector3.new(velocity.X, -MAX_FALL_SPEED, velocity.Z)
			end
		end
	end
	sinceRefresh += deltaTime
	if sinceRefresh >= REFRESH_INTERVAL then
		sinceRefresh = 0
		refreshPlayers()
	end
end)

connect(Players.PlayerRemoving, removeEsp)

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
	jumpEnabled, espEnabled, hitboxEnabled = false, false, false
	clearEsp()
	clearHitboxes()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
end)

setShown(lock, lockScale, true)
