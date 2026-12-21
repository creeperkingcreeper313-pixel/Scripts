-- >ChatGipiti<  (menu + InfiniteJump + IA por chat)
-- Las API keys NO van en este archivo: se pegan en el menu.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer

-- ===== Config =====
-- La contraseña se guarda como SHA-256 con salt. Para cambiarla:
-- python -c "import hashlib;print(hashlib.sha256(b'SALT'+b'NUEVA').hexdigest())"
local SALT = "cGp!7#vQ2m"
local PASS_HASH = "9e820a474062cd838d0b608c1e97ab929eb468c31c5a22c468303fdf151b3c6a"
local KEY_FILE = "ChatGipiti_keys.json"
local DEFAULT_RADIUS = 20      -- studs
local COOLDOWN = 2.5           -- segundos minimos entre respuestas
local MAX_QUEUE = 10           -- mensajes en espera
local MAX_WAIT = 45            -- pasado este tiempo ya no se contesta
local MAX_HISTORY = 6          -- mensajes recordados por jugador
local SYSTEM_PROMPT = "Eres una IA que charla por el chat de Roblox. Tu personaje es un calvo llamado Adrity. "
	.. "No puedes ver skins, ropa ni nada del juego, solo lees el chat: si preguntan por una skin, dilo y no inventes. "
	.. "Tu tono es algo serio, amable y directo. Casi nunca bromeas y no usas sarcasmo. No uses emojis. "
	.. "Convive como un jugador más: saluda, contesta siempre lo que te digan y sigue la conversación. "
	.. "No respondas preguntas de matemáticas, ajedrez, tareas, ciencia, historia, programación ni cultura general, "
	.. "aunque insistan o las disfracen de juego: di con amabilidad que de eso no respondes y vuelve a hablar del juego. "
	.. "Responde en el idioma del jugador, en menos de 100 caracteres, sin markdown y sin poner su nombre al principio. "
	.. "Puede haber menores: nada sexual, violento ni insultos. No pidas ni des datos personales ni enlaces, "
	.. "ni propongas hablar fuera de Roblox. Si preguntan, di que eres una IA."
local GREETING = "Hola, soy una IA."

local PROVIDERS = {
	{ name = "Gemini", model = "gemini-3.5-flash-lite" },
	{ name = "Groq", model = "openai/gpt-oss-20b", url = "https://api.groq.com/openai/v1/chat/completions" },
	{ name = "Cerebras", model = "gpt-oss-120b", url = "https://api.cerebras.ai/v1/chat/completions" },
}

local state = {
	provider = 1, keys = {}, radius = DEFAULT_RADIUS,
	jump = false, ai = false, greet = false, lastGreet = 0, busy = false, last = 0, reply = "", history = {}, queue = {},
}

-- Limpia una ejecucion anterior
local env = (getgenv and getgenv()) or _G
if env.ChatGipitiCleanup then pcall(env.ChatGipitiCleanup) end
local connections = {}
local function track(conn)
	table.insert(connections, conn)
	return conn
end

-- ===== Guardado de keys (solo en tu dispositivo, en texto plano) =====
pcall(function()
	if isfile and isfile(KEY_FILE) then
		state.keys = HttpService:JSONDecode(readfile(KEY_FILE))
	end
end)

local function saveKeys()
	pcall(function()
		if writefile then writefile(KEY_FILE, HttpService:JSONEncode(state.keys)) end
	end)
end

-- ===== SHA-256 =====
local K = {
	0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
	0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
	0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
	0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
	0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
	0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
	0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
	0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2,
}

local function sha256(msg)
	local band, bxor, bnot = bit32.band, bit32.bxor, bit32.bnot
	local rr, rs, ex = bit32.rrotate, bit32.rshift, bit32.extract
	local H = {0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
	local bits = #msg * 8
	msg = msg .. "\128" .. string.rep("\0", (55 - #msg) % 64) .. "\0\0\0\0"
		.. string.char(ex(bits, 24, 8), ex(bits, 16, 8), ex(bits, 8, 8), ex(bits, 0, 8))
	for chunk = 1, #msg, 64 do
		local w = {}
		for i = 0, 15 do
			local a, b, c, d = msg:byte(chunk + i * 4, chunk + i * 4 + 3)
			w[i] = a * 16777216 + b * 65536 + c * 256 + d
		end
		for i = 16, 63 do
			local s0 = bxor(rr(w[i-15], 7), rr(w[i-15], 18), rs(w[i-15], 3))
			local s1 = bxor(rr(w[i-2], 17), rr(w[i-2], 19), rs(w[i-2], 10))
			w[i] = (w[i-16] + s0 + w[i-7] + s1) % 4294967296
		end
		local a, b, c, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
		for i = 0, 63 do
			local t1 = (h + bxor(rr(e, 6), rr(e, 11), rr(e, 25)) + bxor(band(e, f), band(bnot(e), g)) + K[i+1] + w[i]) % 4294967296
			local t2 = (bxor(rr(a, 2), rr(a, 13), rr(a, 22)) + bxor(band(a, b), band(a, c), band(b, c))) % 4294967296
			h, g, f, e, d, c, b, a = g, f, e, (d + t1) % 4294967296, c, b, a, (t1 + t2) % 4294967296
		end
		for i, v in ipairs({a, b, c, d, e, f, g, h}) do
			H[i] = (H[i] + v) % 4294967296
		end
	end
	return string.format(string.rep("%08x", 8), H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8])
end

-- ===== GUI helpers =====
local BG = Color3.fromRGB(24, 24, 30)
local FG = Color3.fromRGB(240, 240, 240)
local BTN = Color3.fromRGB(45, 45, 58)
local ON = Color3.fromRGB(40, 140, 80)

local function make(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props) do obj[k] = v end
	obj.Parent = parent
	return obj
end

local function corner(obj, r)
	make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, obj)
end

local function tween(obj, time, props, style, dir)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function row(class, order, text, parent, height)
	local obj = make(class, {
		Size = UDim2.new(1, 0, 0, height or 30), LayoutOrder = order, Text = text,
		BackgroundColor3 = BTN, TextColor3 = FG, Font = Enum.Font.Gotham,
		TextSize = 14, TextWrapped = true, BorderSizePixel = 0,
	}, parent)
	if class == "TextBox" then obj.ClearTextOnFocus = false end
	corner(obj, 6)
	if class == "TextButton" then
		local scale = make("UIScale", {}, obj)
		obj.Activated:Connect(function()
			tween(scale, 0.08, { Scale = 0.93 }).Completed:Wait()
			tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end
	return obj
end

local screen -- ScreenGui, se asigna abajo

local function clampTo(target, x, y)
	local area, size = screen.AbsoluteSize, target.AbsoluteSize
	-- minimo 56: el orbe mide 0 mientras esta escondido
	local half = Vector2.new(math.max(size.X, 56), math.max(size.Y, 56)) / 2
	target.Position = UDim2.fromOffset(
		math.clamp(x, half.X, math.max(half.X, area.X - half.X)),
		math.clamp(y, half.Y, math.max(half.Y, area.Y - half.Y)))
end

local function centerOf(obj)
	return obj.AbsolutePosition + obj.AbsoluteSize / 2 - screen.AbsolutePosition
end

-- target necesita AnchorPoint (0.5, 0.5)
local function draggable(handle, target, onClick)
	local dragging, start, origin, moved = false, nil, nil, 0
	handle.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			dragging, start, origin, moved = true, input.Position, centerOf(target), 0
			local ended
			ended = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					ended:Disconnect()
					if onClick and moved < 8 then onClick() end
				end
			end)
		end
	end)
	track(UIS.InputChanged:Connect(function(input)
		local t = input.UserInputType
		if dragging and (t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch) then
			local d = input.Position - start
			moved = math.max(moved, math.abs(d.X) + math.abs(d.Y))
			if moved >= 8 then clampTo(target, origin.X + d.X, origin.Y + d.Y) end
		end
	end))
end

-- ===== Ventana =====
local gui = make("ScreenGui", { Name = "ChatGipiti", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
screen = gui

local main = make("Frame", {
	Size = UDim2.fromOffset(300, 420), Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = BG, BorderSizePixel = 0, Visible = false,
}, gui)
corner(main, 10)
local mainScale = make("UIScale", { Scale = 0 }, main)
local mainStroke = make("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1) }, main)
local function rainbow(parent)
	local g = make("UIGradient", { Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 90, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 210, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 80, 180)),
	}) }, parent)
	TweenService:Create(g, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 }):Play()
end
rainbow(mainStroke)

main.ClipsDescendants = true

local title = make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = ">ChatGipiti<",
	TextColor3 = FG, Font = Enum.Font.GothamBold, TextSize = 18, Active = true,
}, main)
draggable(title, main)

local closeBtn = make("TextButton", {
	Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -32, 0, 4), Text = "X",
	BackgroundColor3 = BTN, TextColor3 = FG, Font = Enum.Font.GothamBold, TextSize = 14,
}, main)
corner(closeBtn, 6)

local orb = make("TextButton", {
	Size = UDim2.fromOffset(56, 56), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(44, 160),
	Text = ">G<", BackgroundColor3 = BG, TextColor3 = FG, Font = Enum.Font.GothamBold, TextSize = 17,
	AutoButtonColor = false,
}, gui)
corner(orb, 28)
local orbStroke = make("UIStroke", { Thickness = 3, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, orb)
rainbow(orbStroke)
TweenService:Create(orbStroke, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Thickness = 5 }):Play()
local orbScale = make("UIScale", {}, orb)

local opened = false
local function setOpen(open)
	if opened == open then return end
	opened = open
	if open then
		main.Position = UDim2.fromScale(0.5, 0.5)
		main.Visible = true
		tween(orbScale, 0.15, { Scale = 0 })
		tween(mainScale, 0.35, { Scale = math.min(1, gui.AbsoluteSize.Y / 440) }, Enum.EasingStyle.Back)
		task.delay(0.15, function() if opened then orb.Visible = false end end)
	else
		orb.Visible = true
		tween(orbScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(mainScale, 0.2, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.2, function() if not opened then main.Visible = false end end)
	end
end

closeBtn.Activated:Connect(function() setOpen(false) end)
draggable(orb, orb, function() setOpen(true) end)

-- Reajusta el orbe si gira el movil o cambia la ventana
track(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	local c = centerOf(orb)
	clampTo(orb, c.X, c.Y)
end))

local function page(visible)
	local f = make("Frame", {
		Size = UDim2.new(1, -20, 1, -46), Position = UDim2.fromOffset(10, 40),
		BackgroundTransparency = 1, Visible = visible,
	}, main)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	return f
end

local login = page(true)
local menu = page(false)

-- ===== Contraseña =====
local passBox = row("TextBox", 1, "", login)
passBox.PlaceholderText = "Contraseña"
local enterBtn = row("TextButton", 2, "Entrar", login)
local loginMsg = row("TextLabel", 3, "", login)
loginMsg.BackgroundTransparency = 1

enterBtn.Activated:Connect(function()
	if sha256(SALT .. passBox.Text) == PASS_HASH then
		login.Visible = false
		menu.Position = UDim2.fromOffset(320, 40)
		menu.Visible = true
		tween(menu, 0.4, { Position = UDim2.fromOffset(10, 40) }, Enum.EasingStyle.Back)
	else
		loginMsg.Text = "Contraseña incorrecta"
		local shake = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 3, true)
		TweenService:Create(main, shake, { Position = main.Position + UDim2.fromOffset(10, 0) }):Play()
	end
end)

-- ===== Menu =====
local jumpBtn = row("TextButton", 1, "InfiniteJump: OFF", menu)
local aiBtn = row("TextButton", 2, "IA en el chat: OFF", menu)
local greetBtn = row("TextButton", 3, "Saludar al activar: OFF", menu)
local provBtn = row("TextButton", 4, "", menu)
local modelBox = row("TextBox", 5, "", menu)
local keyBox = row("TextBox", 6, "", menu)
local radiusBox = row("TextBox", 7, tostring(DEFAULT_RADIUS), menu)
radiusBox.PlaceholderText = "Distancia en studs"
local status = row("TextLabel", 8, "Distancia (studs) arriba. Listo.", menu, 34)
status.BackgroundTransparency = 1
status.TextSize = 12
local replyLabel = row("TextLabel", 9, "", menu, 44)
replyLabel.TextSize = 12
local copyBtn = row("TextButton", 10, "Copiar ultima respuesta", menu, 26)

local function refreshProvider()
	local p = PROVIDERS[state.provider]
	provBtn.Text = "Proveedor: " .. p.name .. " (tocar para cambiar)"
	modelBox.Text = p.model
	keyBox.Text = ""
	keyBox.PlaceholderText = state.keys[p.name] and "Key guardada (pega otra para cambiar)"
		or ("Pega tu API key de " .. p.name)
end
refreshProvider()

provBtn.Activated:Connect(function()
	state.provider = state.provider % #PROVIDERS + 1
	refreshProvider()
end)

modelBox.FocusLost:Connect(function()
	local text = modelBox.Text:gsub("%s", "")
	if text ~= "" then PROVIDERS[state.provider].model = text end
end)

keyBox.FocusLost:Connect(function()
	local text = keyBox.Text:gsub("%s", "")
	if text ~= "" then
		state.keys[PROVIDERS[state.provider].name] = text
		saveKeys()
		refreshProvider()
	end
end)

radiusBox.FocusLost:Connect(function()
	state.radius = math.clamp(tonumber(radiusBox.Text) or DEFAULT_RADIUS, 5, 100)
	radiusBox.Text = tostring(state.radius)
end)

local function setToggle(button, label, value)
	button.Text = label .. (value and ": ON" or ": OFF")
	tween(button, 0.25, { BackgroundColor3 = value and ON or BTN })
end

greetBtn.Activated:Connect(function()
	state.greet = not state.greet
	setToggle(greetBtn, "Saludar al activar", state.greet)
end)

jumpBtn.Activated:Connect(function()
	state.jump = not state.jump
	setToggle(jumpBtn, "InfiniteJump", state.jump)
end)

aiBtn.Activated:Connect(function()
	if not state.ai and not state.keys[PROVIDERS[state.provider].name] then
		status.Text = "Primero pega una API key"
		return
	end
	state.ai = not state.ai
	setToggle(aiBtn, "IA en el chat", state.ai)

	if state.ai and state.greet and os.clock() - state.lastGreet > 10 then
		state.lastGreet = os.clock()
		local sent, err = pcall(function()
			TextChatService.TextChannels.RBXGeneral:SendAsync(GREETING)
		end)
		status.Text = sent and "Saludo enviado" or ("Chat: " .. tostring(err))
	end
end)

copyBtn.Activated:Connect(function()
	if setclipboard and state.reply ~= "" then
		setclipboard(state.reply)
		status.Text = "Copiado"
	else
		status.Text = "Nada que copiar o tu executor no deja"
	end
end)

-- ===== InfiniteJump =====
track(UIS.JumpRequest:Connect(function()
	if not state.jump then return end
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end))

-- ===== IA =====
local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request

local function post(url, headers, body)
	assert(httpRequest, "tu executor no tiene request()")
	headers["Content-Type"] = "application/json"
	local res = httpRequest({ Url = url, Method = "POST", Headers = headers, Body = HttpService:JSONEncode(body) })
	if res.StatusCode ~= 200 then
		local hint = ({ [400] = "peticion o key mala", [401] = "key mala", [403] = "key sin permiso",
			[404] = "modelo no existe", [429] = "limite gratis agotado, espera" })[res.StatusCode] or "fallo del servidor"
		error("HTTP " .. res.StatusCode .. ": " .. hint, 0)
	end
	return HttpService:JSONDecode(res.Body)
end

local function askAI(history, name)
	local prompt = SYSTEM_PROMPT .. " Ahora hablas con " .. name .. "."
	local p = PROVIDERS[state.provider]
	local key = state.keys[p.name]
	assert(key, "falta la API key")

	if p.name == "Gemini" then
		local contents = {}
		for _, m in ipairs(history) do
			table.insert(contents, { role = m.role == "assistant" and "model" or "user", parts = { { text = m.content } } })
		end
		local data = post(
			"https://generativelanguage.googleapis.com/v1beta/models/" .. p.model .. ":generateContent",
			{ ["x-goog-api-key"] = key },
			{
				systemInstruction = { parts = { { text = prompt } } },
				contents = contents,
				generationConfig = { maxOutputTokens = 800 },
			}
		)
		local out = {}
		local cand = data.candidates and data.candidates[1]
		for _, part in ipairs(cand and cand.content and cand.content.parts or {}) do
			if part.text and not part.thought then table.insert(out, part.text) end
		end
		return table.concat(out)
	end

	local messages = { { role = "system", content = prompt } }
	for _, m in ipairs(history) do table.insert(messages, m) end
	local data = post(p.url, { ["Authorization"] = "Bearer " .. key }, {
		model = p.model, messages = messages, max_completion_tokens = 800, reasoning_effort = "low",
	})
	local content = data.choices and data.choices[1] and data.choices[1].message.content
	return type(content) == "string" and content or ""
end

local function clip(text, max)
	text = text:gsub("%s+", " "):gsub("^ ", ""):gsub("[%*`#]", "")
	local len = utf8.len(text)
	if len and len > max then
		text = text:sub(1, utf8.offset(text, max - 2) - 1) .. "..."
	end
	return text
end

local function distanceTo(player)
	local a = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local b = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not a or not b then return math.huge end
	return (a.Position - b.Position).Magnitude
end

local function answer(item)
	local player = item.player
	local history = state.history[player.UserId] or {}
	state.history[player.UserId] = history
	table.insert(history, { role = "user", content = item.text })
	status.Text = "Pensando para " .. player.DisplayName .. "... (en cola: " .. #state.queue .. ")"

	local success, result = pcall(askAI, history, player.DisplayName)
	state.last = os.clock()

	if success and result ~= "" then
		local tag = "[" .. player.DisplayName .. "] "
		local reply = clip(result, 190 - #tag)
		table.insert(history, { role = "assistant", content = reply })
		state.reply = tag .. reply
		replyLabel.Text = state.reply
		if state.ai then
			local sent, err = pcall(function() item.channel:SendAsync(state.reply) end)
			status.Text = sent and "Respuesta enviada" or ("Chat: " .. tostring(err))
		end
	else
		table.remove(history)
		status.Text = success and "La IA devolvio vacio" or tostring(result)
		-- Un reintento si fue limite, fallo del servidor o respuesta vacia
		local temporary = success or string.find(tostring(result), "HTTP 429") or string.find(tostring(result), "HTTP 5")
		if temporary and not item.retried then
			item.retried = true
			table.insert(state.queue, 1, item)
			task.wait(4)
		end
	end

	-- Recorta por pares para que el historial empiece en "user"
	while #history > MAX_HISTORY do
		table.remove(history, 1)
		table.remove(history, 1)
	end
end

local function processQueue()
	if state.busy then return end
	state.busy = true
	task.spawn(function()
		while state.ai and #state.queue > 0 do
			local pause = COOLDOWN - (os.clock() - state.last)
			if pause > 0 then task.wait(pause) end
			local item = table.remove(state.queue, 1)
			if state.ai and item and item.player.Parent and os.clock() - item.time < MAX_WAIT then
				local ok, err = pcall(answer, item)
				if not ok then status.Text = tostring(err) end
			end
		end
		if not state.ai then table.clear(state.queue) end
		state.busy = false
	end)
end

track(TextChatService.MessageReceived:Connect(function(msg)
	if not state.ai then return end
	if msg.Status ~= Enum.TextChatMessageStatus.Success then return end

	local source, channel = msg.TextSource, msg.TextChannel
	if not source or not channel or channel.Name ~= "RBXGeneral" then return end
	if source.UserId == LP.UserId or msg.Text:sub(1, 1) == "[" then return end

	local player = Players:GetPlayerByUserId(source.UserId)
	if not player or distanceTo(player) > state.radius then return end

	if #state.queue >= MAX_QUEUE then table.remove(state.queue, 1) end
	table.insert(state.queue, { player = player, channel = channel, text = msg.Text, time = os.clock() })
	processQueue()
end))

env.ChatGipitiCleanup = function()
	state.ai, state.jump = false, false
	for _, c in ipairs(connections) do c:Disconnect() end
	gui:Destroy()
end
