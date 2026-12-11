local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local NAME = "OnValtic"
local PASSWORD = "1234"
local TOGGLE_KEY = Enum.KeyCode.RightShift
local JUMP_COOLDOWN = 0.2
local MAX_FALL_SPEED = 40 -- studs/s
local HITBOX_MIN, HITBOX_MAX = 2, 30 -- HITBOX_MIN means normal
local OWNER_NAME = "MrPotatos_2002"
local ESP_COLORS = {
	Color3.fromRGB(255, 60, 80), Color3.fromRGB(60, 230, 110), Color3.fromRGB(60, 150, 255),
	Color3.fromRGB(255, 220, 60), Color3.fromRGB(200, 90, 255), Color3.fromRGB(255, 255, 255),
}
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
local menu, menuScale = panel(310, 320)
local titleBar = create("Frame", {
	BackgroundTransparency = 1,
	Active = true,
	Size = UDim2.new(1, 0, 0, 50),
}, menu)
label(titleBar, NAME, 22, COLOR.text, UDim2.fromOffset(16, 0), UDim2.new(1, -110, 1, 0), true)
local minimizeButton = button(titleBar, "–", UDim2.new(1, -80, 0, 10), UDim2.fromOffset(30, 30), COLOR.card)
local closeButton = button(titleBar, "X", UDim2.new(1, -44, 0, 10), UDim2.fromOffset(30, 30), COLOR.danger)
makeDraggable(titleBar, menu)

local jumpEnabled, espEnabled, hitboxEnabled, fakeLagEnabled = false, false, false, false
local espColor, hitboxSize = ESP_COLORS[1], 10
local espOnlyChosen, chosen = false, {} -- chosen[UserId] = true

local body = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Position = UDim2.fromOffset(0, 54),
	Size = UDim2.new(1, 0, 1, -80),
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 3,
}, menu)
create("UIListLayout", {
	Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, body)
create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }, body)

-- optionsHeight > 0 makes the card expandable; returns the options container.
local function toggleCard(order, title, description, onChange, optionsHeight, onExpand)
	local frame = create("Frame", {
		BackgroundColor3 = COLOR.card,
		Size = UDim2.new(1, -28, 0, 56),
		LayoutOrder = order,
		ClipsDescendants = true,
	}, body)
	corner(frame, 12)
	create("UIStroke", { Color = COLOR.accent, Transparency = 0.6, Thickness = 1 }, frame)
	label(frame, title, 16, COLOR.text, UDim2.fromOffset(14, 8), UDim2.new(1, -90, 0, 22), true)
	label(frame, description, 12, COLOR.muted, UDim2.fromOffset(14, 32), UDim2.new(1, -90, 0, 16))

	local switch = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = COLOR.off,
		Position = UDim2.new(1, -68, 0, 14),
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

	if not optionsHeight then
		return nil
	end
	local header = create("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -80, 0, 56),
		ZIndex = 2,
	}, frame)
	local options = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 56),
		Size = UDim2.new(1, -24, 0, optionsHeight),
		Visible = false,
	}, frame)
	local open = false
	connect(header.Activated, function()
		open = not open
		if open then
			options.Visible = true
			if onExpand then
				onExpand()
			end
		end
		tween(frame, 0.25, { Size = UDim2.new(1, -28, 0, open and 64 + optionsHeight or 56) })
	end)
	return options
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
			FillColor = espColor,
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
	esp.highlight.FillColor = espColor
	esp.text.TextColor3 = espColor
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
	root.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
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
			if alive and espEnabled and (not espOnlyChosen or chosen[target.UserId]) then
				updateEsp(target, character, humanoid, root)
			else
				removeEsp(target)
			end
			if root then
				if alive and hitboxEnabled and hitboxSize > HITBOX_MIN then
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

toggleCard(1, "Infinite Jump", "Con caída frenada", function(on)
	jumpEnabled = on
end)

local rebuildPlayerList
local espOptions = toggleCard(2, "ESP", "Toca aquí para opciones", function(on)
	espEnabled = on
	refreshPlayers()
end, 176, function()
	rebuildPlayerList()
end)

for index, color in ipairs(ESP_COLORS) do
	local swatch = button(espOptions, "", UDim2.fromOffset((index - 1) * 42, 0), UDim2.fromOffset(30, 26), color)
	connect(swatch.Activated, function()
		espColor = color
		refreshPlayers()
	end)
end
local modeButton = button(espOptions, "Mostrar: todos", UDim2.fromOffset(0, 34), UDim2.new(1, 0, 0, 30), COLOR.off)
local playerList = create("ScrollingFrame", {
	BackgroundColor3 = COLOR.base,
	BorderSizePixel = 0,
	Position = UDim2.fromOffset(0, 70),
	Size = UDim2.new(1, 0, 0, 106),
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 4,
}, espOptions)
create("UIListLayout", { Padding = UDim.new(0, 2) }, playerList)

local function updateModeButton()
	local count = 0
	for _ in pairs(chosen) do
		count += 1
	end
	modeButton.Text = espOnlyChosen and ("Mostrar: elegidos (" .. count .. ")") or "Mostrar: todos"
end

local rows = {}
function rebuildPlayerList(leaving)
	for _, row in ipairs(rows) do
		row:Destroy()
	end
	table.clear(rows)
	for _, target in ipairs(Players:GetPlayers()) do
		if target ~= player and target ~= leaving then
			-- plain connection: rows are rebuilt often and Destroy releases it
			local row = create("TextButton", {
				BackgroundColor3 = chosen[target.UserId] and COLOR.accent or COLOR.card,
				TextColor3 = COLOR.text,
				TextSize = 13,
				Font = Enum.Font.Gotham,
				Text = target.DisplayName .. " (@" .. target.Name .. ")",
				Size = UDim2.new(1, -6, 0, 26),
			}, playerList)
			row.Activated:Connect(function()
				chosen[target.UserId] = (not chosen[target.UserId]) or nil
				espOnlyChosen = true
				row.BackgroundColor3 = chosen[target.UserId] and COLOR.accent or COLOR.card
				updateModeButton()
				refreshPlayers()
			end)
			table.insert(rows, row)
		end
	end
end
connect(modeButton.Activated, function()
	espOnlyChosen = not espOnlyChosen
	updateModeButton()
	refreshPlayers()
end)
connect(Players.PlayerAdded, function()
	rebuildPlayerList()
end)
connect(Players.PlayerRemoving, function(target)
	chosen[target.UserId] = nil
	updateModeButton()
	rebuildPlayerList(target)
end)

local hitboxOptions = toggleCard(3, "Hitbox", "Toca aquí para el tamaño", function(on)
	hitboxEnabled = on
	refreshPlayers()
end, 100)
local sizeLabel = label(hitboxOptions, "", 13, COLOR.text, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 18))
local track = create("TextButton", {
	Text = "",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 22),
	Size = UDim2.new(1, -20, 0, 32),
}, hitboxOptions)
local rail = create("Frame", {
	BackgroundColor3 = COLOR.off,
	Position = UDim2.new(0, 0, 0.5, -3),
	Size = UDim2.new(1, 0, 0, 6),
}, track)
corner(rail, 3)
local handle = create("Frame", {
	BackgroundColor3 = COLOR.accent2,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(22, 22),
}, track)
corner(handle, 11)

local function setHitboxSize(value)
	hitboxSize = math.clamp(math.floor(value + 0.5), HITBOX_MIN, HITBOX_MAX)
	handle.Position = UDim2.fromScale((hitboxSize - HITBOX_MIN) / (HITBOX_MAX - HITBOX_MIN), 0.5)
	sizeLabel.Text = hitboxSize == HITBOX_MIN and "Tamaño: normal" or ("Tamaño: " .. hitboxSize)
	refreshPlayers()
end
setHitboxSize(hitboxSize)

local sliding
local function slideTo(input)
	local ratio = (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
	setHitboxSize(HITBOX_MIN + math.clamp(ratio, 0, 1) * (HITBOX_MAX - HITBOX_MIN))
end
connect(track.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		sliding = input
		body.ScrollingEnabled = false
		slideTo(input)
	end
end)
connect(UserInputService.InputChanged, function(input)
	if sliding and (input == sliding or (sliding.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement)) then
		slideTo(input)
	end
end)
connect(UserInputService.InputEnded, function(input)
	if sliding and (input == sliding or input.UserInputType == Enum.UserInputType.MouseButton1) then
		sliding = nil
		body.ScrollingEnabled = true
	end
end)
local normalButton = button(hitboxOptions, "Volver a normal", UDim2.fromOffset(0, 66), UDim2.new(1, 0, 0, 30), COLOR.off)
connect(normalButton.Activated, function()
	setHitboxSize(HITBOX_MIN)
end)

-- Fake lag: freeze briefly, then jump back to where we were a moment ago.
local history, frozenRoot, frozenVelocity, freezeUntil, nextLag = {}, nil, nil, 0, 0

local function releaseLag()
	if frozenRoot then
		frozenRoot.Anchored = false
		frozenRoot = nil
	end
	table.clear(history)
end

local function stepFakeLag()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid and humanoid.Health > 0) then
		releaseLag()
		return
	end
	local now = os.clock()
	if frozenRoot then
		if frozenRoot ~= root then
			releaseLag()
		elseif now >= freezeUntil then
			frozenRoot = nil
			root.Anchored = false
			if history[1] and history[1].root == root then
				root.CFrame = history[1].cframe
			end
			root.AssemblyLinearVelocity = frozenVelocity
			table.clear(history)
			nextLag = now + 0.35 + math.random() * 0.55
		end
		return
	end
	table.insert(history, { time = now, cframe = root.CFrame, root = root })
	while history[1] and now - history[1].time > 0.4 do
		table.remove(history, 1)
	end
	if now >= nextLag and not root.Anchored then
		frozenRoot, frozenVelocity = root, root.AssemblyLinearVelocity
		freezeUntil = now + 0.12 + math.random() * 0.2
		root.Anchored = true
	end
end

toggleCard(4, "Fake Lag", "Te ves lagueado y con saltos", function(on)
	fakeLagEnabled = on
	if not on then
		releaseLag()
	end
end)

-- AI chat
do
local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local API_URL = "https://api.groq.com/openai/v1/chat/completions"
local CONFIG_FILE = "OnValticIA.json"
local TALK_TIMEOUT = 30
local config = { key = "", model = "openai/gpt-oss-20b",
	personality = "Eres un jugador amable y divertido. Respondes en español.",
	distance = "30", cooldown = "4", everything = true }
local httpRequest = request or http_request or (syn and syn.request) or (http and http.request)
if readfile and isfile and isfile(CONFIG_FILE) then
	local ok, saved = pcall(function()
		return HttpService:JSONDecode(readfile(CONFIG_FILE))
	end)
	if ok and type(saved) == "table" then
		for key, value in pairs(saved) do
			if type(value) == type(config[key]) then
				config[key] = value
			end
		end
	end
end
local function saveConfig()
	if writefile then
		pcall(writefile, CONFIG_FILE, HttpService:JSONEncode(config))
	end
end
local RULES = " Responde con una sola frase de menos de 120 caracteres, sin emojis."
	.. " Apto para niños. Nunca insultes, no hables de sexo, drogas, violencia ni política,"
	.. " no coquetees, no pidas ni des datos personales, no menciones otras apps, enlaces ni regalos."
	.. " Si te preguntan en serio si eres un bot, di que sí."

-- filter-begin
local BLOCKED = {
	"puta", "puto", "mierda", "pendejo", "pendeja", "cabron", "verga", "pene", "vagina", "sexo", "porno",
	"idiota", "estupido", "imbecil", "marica", "nazi", "droga", "matate", "suicidate", "novia", "novio",
	"fuck", "shit", "bitch", "sex", "kys", "nigga", "nigger", "discord", "whatsapp", "tiktok", "instagram",
	"snapchat", "telegram", "youtube", "facebook", "robux", "contraseña", "password", "direccion", "telefono",
}
local ACCENTS = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u",
	["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["¡"] = " ", ["¿"] = " " }

local function normalize(text)
	for accented, plain in pairs(ACCENTS) do
		text = text:gsub(accented, plain)
	end
	return " " .. text:lower():gsub("[%p%s]+", " ") .. " "
end

local function isSafe(text)
	local lower = text:lower()
	if lower:find("://") or lower:find("www%.") or lower:find("%.com") or lower:find("%.gg")
		or lower:find("@") or lower:find("%d[%d%s%-]%d") then
		return false
	end
	local clean = normalize(text)
	for _, word in ipairs(BLOCKED) do
		if clean:find(" " .. word .. " ", 1, true) or clean:find(" " .. word .. "s ", 1, true) then
			return false
		end
	end
	return true
end

local function hasTrigger(text, triggers)
	local clean = normalize(text)
	for word in triggers:gmatch("[^,]+") do
		if clean:find(normalize(word), 1, true) then
			return true
		end
	end
	return false
end
-- filter-end

local function ask(messages)
	if not httpRequest then
		return nil, "Tu executor no permite HTTP"
	end
	local key = config.key:gsub("%s", "")
	if key == "" then
		return nil, "Falta la API key"
	end
	table.insert(messages, 1, { role = "system", content = config.personality .. RULES })
	local body = {
		model = config.model,
		messages = messages,
		max_completion_tokens = 400,
		temperature = 0.7,
	}
	if config.model:find("gpt-oss", 1, true) then
		body.reasoning_effort = "low"
		body.include_reasoning = false
	end
	local ok, response = pcall(httpRequest, {
		Url = API_URL,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json", ["Authorization"] = "Bearer " .. key },
		Body = HttpService:JSONEncode(body),
	})
	if not ok or not response then
		return nil, "Falló la conexión"
	end
	local decoded, data = pcall(HttpService.JSONDecode, HttpService, response.Body)
	if response.StatusCode ~= 200 then
		local detail = decoded and data.error and data.error.message or ""
		return nil, "Error " .. tostring(response.StatusCode) .. ": " .. tostring(detail):sub(1, 90)
	end
	local content = decoded and data.choices and data.choices[1] and data.choices[1].message.content
	if type(content) ~= "string" or content == "" then
		return nil, "La IA respondió vacío"
	end
	content = content:gsub("%s+", " ")
	local cut = utf8.offset(content, 151)
	return cut and content:sub(1, cut - 1) or content
end


local function say(text)
	local ok, result = pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local channel = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			assert(channel, "no existe RBXGeneral")
			return channel:SendAsync(text)
		end
		ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(text, "All")
		return nil
	end)
	if not ok then
		return false, tostring(result)
	end
	local state = result and result.Status
	if state and state ~= Enum.TextChatMessageStatus.Success and state ~= Enum.TextChatMessageStatus.Sending then
		return false, state.Name
	end
	return true
end

local function distanceTo(other)
	local mine = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local theirs = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
	return mine and theirs and (mine.Position - theirs.Position).Magnitude or math.huge
end

local function isNear(other)
	return distanceTo(other) <= (tonumber(config.distance) or 30)
end

local enabled, busy, lastReply = false, false, 0
local partner, partnerLast, history, pending = nil, 0, {}, nil
local status

local function endTalk()
	partner, pending = nil, nil
	table.clear(history)
end

local function active()
	return enabled and gui.Parent ~= nil
end

local function answerPending()
	busy = true
	while pending and active() do
		task.wait(math.max(0, lastReply + math.max(tonumber(config.cooldown) or 4, 3) - os.clock()))
		local message = pending
		pending = nil
		if not message or not active() or message.sender ~= partner then
			break
		end
		status.Text = "Pensando..."
		table.insert(history, { role = "user", content = message.text:sub(1, 200) })
		while #history > 8 do
			table.remove(history, 1)
		end
		local reply, problem = ask(table.clone(history))
		if not active() or message.sender ~= partner then
			break
		end
		if not reply then
			status.Text = problem
		elseif not isSafe(reply) then
			status.Text = "Respuesta bloqueada por el filtro"
		elseif isNear(message.sender) then
			local sent, reason = say(reply)
			status.Text = sent and ("Enviado: " .. reply) or ("El chat no lo envió: " .. reason)
			table.insert(history, { role = "assistant", content = reply })
			partnerLast = os.clock()
		else
			status.Text = "Se alejó antes de responder"
		end
		lastReply = os.clock()
	end
	busy = false
end

local seen = {} -- [UserId] = { text, time }, both chat sources may report one message
local function onMessage(sender, text)
	if not active() or not sender or sender == player then
		return
	end
	local now = os.clock()
	local last = seen[sender.UserId]
	if last and last.text == text and now - last.time < 2 then
		return
	end
	seen[sender.UserId] = { text = text, time = now }
	if not isNear(sender) then
		local d = distanceTo(sender)
		status.Text = sender.DisplayName .. " está lejos" .. (d < math.huge and string.format(" (%d studs)", d) or "")
		return
	end
	if partner and partner ~= sender and (busy or now - partnerLast < TALK_TIMEOUT) and partner.Parent and isNear(partner) then
		status.Text = "Ignoro a " .. sender.DisplayName .. ": hablo con " .. partner.DisplayName
		return
	end
	if not isSafe(text) then
		status.Text = "Mensaje ignorado por el filtro"
		return
	end
	if not config.everything and partner ~= sender and not hasTrigger(text, "hola,ola,holi,buenas,hey,hello,hi") then
		status.Text = "Esperando un saludo"
		return
	end
	if partner ~= sender then
		endTalk()
		partner = sender
	end
	partnerLast = now
	pending = { sender = sender, text = text }
	if not busy then
		answerPending()
	end
end

local options = toggleCard(5, "IA de chat", "Toca aquí para configurarla", function(on)
	enabled = on
	endTalk()
	status.Text = on and "Escuchando el chat cercano" or "IA apagada"
end, 258)

status = label(options, httpRequest and "IA apagada" or "Tu executor no permite HTTP", 12, COLOR.accent2,
	UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 36))
status.TextWrapped = true
local test = button(options, "Probar IA", UDim2.fromOffset(0, 40), UDim2.new(0.5, -3, 0, 30), COLOR.accent)
local mode = button(options, "", UDim2.new(0.5, 3, 0, 40), UDim2.new(0.5, -3, 0, 30), COLOR.off)
local stop = button(options, "Terminar conversación", UDim2.fromOffset(0, 76), UDim2.new(1, 0, 0, 30), COLOR.off)

local function showMode()
	mode.Text = config.everything and "Todo" or "Solo saludos"
end
showMode()

local function field(caption, key, position, size, captionPosition)
	label(options, caption, 12, COLOR.muted, captionPosition, UDim2.new(0.6, 0, 0, 16))
	local box = create("TextBox", {
		Text = config[key],
		TextColor3 = COLOR.text,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		BackgroundColor3 = COLOR.base,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		TextWrapped = key == "personality",
		Position = position,
		Size = size,
	}, options)
	corner(box, 8)
	connect(box.FocusLost, function()
		config[key] = box.Text
		saveConfig()
	end)
end
field("API key de Groq", "key", UDim2.fromOffset(0, 128), UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 110))
field("Personalidad", "personality", UDim2.fromOffset(0, 180), UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 162))
field("Distancia (studs)", "distance", UDim2.new(0.65, 0, 0, 228), UDim2.new(0.35, 0, 0, 28), UDim2.fromOffset(0, 234))

connect(mode.Activated, function()
	config.everything = not config.everything
	showMode()
	saveConfig()
end)
connect(stop.Activated, function()
	endTalk()
	status.Text = "Conversación terminada"
end)
local testing = false
connect(test.Activated, function()
	if testing then
		return
	end
	testing = true
	status.Text = "Probando..."
	local reply, problem = ask({ { role = "user", content = "hola" } })
	status.Text = reply and ("Funciona: " .. reply) or problem
	testing = false
end)

local function watch(other)
	connect(other.Chatted, function(text)
		onMessage(other, text)
	end)
end
for _, other in ipairs(Players:GetPlayers()) do
	watch(other)
end
connect(Players.PlayerAdded, watch)
connect(TextChatService.MessageReceived, function(message)
	local source = message.TextSource
	if source then
		onMessage(Players:GetPlayerByUserId(source.UserId), message.Text)
	end
end)
end

local ownerTags = {} -- [player] = { tag, humanoid, displayType }

local function removeOwnerTag(target)
	local entry = ownerTags[target]
	if entry then
		entry.tag:Destroy()
		entry.humanoid.DisplayDistanceType = entry.displayType
		ownerTags[target] = nil
	end
end

local function updateOwnerTag()
	local target = Players:FindFirstChild(OWNER_NAME)
	local character = target and target.Character
	local head = character and character:FindFirstChild("Head")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (head and humanoid) then
		return
	end
	local entry = ownerTags[target]
	if entry and entry.humanoid == humanoid and entry.tag.Parent == head then
		return
	end
	removeOwnerTag(target)
	local tag = create("BillboardGui", {
		Name = "OnValticOwner",
		Adornee = head,
		AlwaysOnTop = true,
		Size = UDim2.fromOffset(260, 24),
		StudsOffset = Vector3.new(0, 4, 0),
	}, head)
	local text = label(tag, "", 17, COLOR.text, UDim2.new(), UDim2.fromScale(1, 1), true)
	text.RichText = true
	text.TextXAlignment = Enum.TextXAlignment.Center
	text.TextStrokeTransparency = 0.2
	text.Text = '<font color="#FF3B3B">' .. target.DisplayName .. '</font> <font color="#FFC83D">Owner</font>'
	ownerTags[target] = { tag = tag, humanoid = humanoid, displayType = humanoid.DisplayDistanceType }
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
end

local hint = label(menu, "RightShift o –: ocultar el menú", 12, COLOR.muted,
	UDim2.new(0, 0, 1, -22), UDim2.new(1, 0, 0, 18))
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

local loading, loadingScale = panel(280, 160)
local loadingText = label(loading, "Cargando", 22, COLOR.text, UDim2.fromOffset(0, 28), UDim2.new(1, 0, 0, 28), true)
loadingText.TextXAlignment = Enum.TextXAlignment.Center
local barBack = create("Frame", {
	BackgroundColor3 = COLOR.card,
	Position = UDim2.fromOffset(28, 76),
	Size = UDim2.new(1, -56, 0, 10),
}, loading)
corner(barBack, 5)
local barFill = create("Frame", { BackgroundColor3 = COLOR.accent2, Size = UDim2.fromScale(0, 1) }, barBack)
corner(barFill, 5)
local author = label(loading, "by NottW", 18, COLOR.text, UDim2.fromOffset(0, 130), UDim2.new(1, 0, 0, 24), true)
author.TextXAlignment = Enum.TextXAlignment.Center
author.TextTransparency = 1
local shine = create("UIGradient", {
	Color = ColorSequence.new(COLOR.accent2, Color3.fromRGB(255, 200, 61)),
	Offset = Vector2.new(-0.5, 0),
}, author)

local function runLoading()
	setShown(loading, loadingScale, true)
	tween(barFill, 2.4, { Size = UDim2.fromScale(1, 1) })
	tween(author, 0.9, { TextTransparency = 0, Position = UDim2.fromOffset(0, 108) })
	tween(shine, 2.4, { Offset = Vector2.new(0.5, 0) })
	for step = 1, 8 do
		loadingText.Text = "Cargando" .. string.rep(".", step % 4)
		task.wait(0.3)
	end
	setShown(loading, loadingScale, false)
	task.wait(0.25)
end

local checking = false
local function tryUnlock()
	if unlocked or checking then
		return
	end
	if passwordBox.Text == PASSWORD then
		checking = true
		passwordBox:ReleaseFocus()
		setShown(lock, lockScale, false)
		runLoading()
		if gui.Parent then
			unlocked = true
			setMenuOpen(true)
		end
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
	if fakeLagEnabled then
		stepFakeLag()
	end
	sinceRefresh += deltaTime
	if sinceRefresh >= REFRESH_INTERVAL then
		sinceRefresh = 0
		refreshPlayers()
		if unlocked then
			updateOwnerTag()
		end
	end
end)

connect(Players.PlayerRemoving, function(target)
	removeEsp(target)
	removeOwnerTag(target)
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
	jumpEnabled, espEnabled, hitboxEnabled = false, false, false
	fakeLagEnabled = false
	releaseLag()
	for target in pairs(ownerTags) do
		removeOwnerTag(target)
	end
	clearEsp()
	clearHitboxes()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
end)

setShown(lock, lockScale, true)
