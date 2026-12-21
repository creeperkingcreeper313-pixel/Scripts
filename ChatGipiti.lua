-- >ChatGipiti<  (menu + InfiniteJump + IA por chat)
-- Las API keys NO van en este archivo: se pegan en el menu.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")

local LP = Players.LocalPlayer

-- ===== Config =====
local PASSWORD = "1234"
local KEY_FILE = "ChatGipiti_keys.json"
local DEFAULT_RADIUS = 20      -- studs
local COOLDOWN = 7             -- segundos entre respuestas
local MAX_HISTORY = 6          -- mensajes recordados por jugador
local PREFIX = "[IA] "
local SYSTEM_PROMPT = "Eres ChatGipiti, un bot de IA que charla en un juego de Roblox. "
	.. "Responde en el idioma del jugador, con buen rollo y en menos de 150 caracteres, sin markdown. "
	.. "Puede haber menores: nada sexual, violento ni insultos. No pidas ni des datos personales, "
	.. "no compartas enlaces ni propongas hablar fuera de Roblox. Si preguntan, di que eres una IA."

local PROVIDERS = {
	{ name = "Gemini", model = "gemini-3.5-flash-lite" },
	{ name = "Groq", model = "openai/gpt-oss-20b", url = "https://api.groq.com/openai/v1/chat/completions" },
	{ name = "Cerebras", model = "gpt-oss-120b", url = "https://api.cerebras.ai/v1/chat/completions" },
}

local state = {
	provider = 1, keys = {}, radius = DEFAULT_RADIUS,
	jump = false, ai = false, busy = false, last = 0, reply = "", history = {},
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

local function row(class, order, text, parent, height)
	local obj = make(class, {
		Size = UDim2.new(1, 0, 0, height or 30), LayoutOrder = order, Text = text,
		BackgroundColor3 = BTN, TextColor3 = FG, Font = Enum.Font.Gotham,
		TextSize = 14, TextWrapped = true, BorderSizePixel = 0,
	}, parent)
	if class == "TextBox" then obj.ClearTextOnFocus = false end
	corner(obj, 6)
	return obj
end

local function draggable(handle, target, onClick)
	local dragging, start, origin, moved = false, nil, nil, 0
	handle.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			dragging, start, origin, moved = true, input.Position, target.Position, 0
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
			target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end))
end

-- ===== Ventana =====
local gui = make("ScreenGui", { Name = "ChatGipiti", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

local main = make("Frame", {
	Size = UDim2.fromOffset(300, 360), Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = BG, BorderSizePixel = 0,
}, gui)
corner(main, 10)
local camera = workspace.CurrentCamera
make("UIScale", { Scale = math.min(1, camera.ViewportSize.Y / 420) }, main)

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

local bubble = make("TextButton", {
	Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 16, 0.5, 0), Text = ">G<",
	BackgroundColor3 = BG, TextColor3 = FG, Font = Enum.Font.GothamBold, TextSize = 16,
	Visible = false, AutoButtonColor = false,
}, gui)
corner(bubble, 26)

closeBtn.Activated:Connect(function()
	main.Visible = false
	bubble.Visible = true
end)
draggable(bubble, bubble, function()
	main.Visible = true
	bubble.Visible = false
end)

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
	if passBox.Text == PASSWORD then
		login.Visible = false
		menu.Visible = true
	else
		loginMsg.Text = "Contraseña incorrecta"
	end
end)

-- ===== Menu =====
local jumpBtn = row("TextButton", 1, "InfiniteJump: OFF", menu)
local aiBtn = row("TextButton", 2, "IA en el chat: OFF", menu)
local provBtn = row("TextButton", 3, "", menu)
local modelBox = row("TextBox", 4, "", menu)
local keyBox = row("TextBox", 5, "", menu)
local radiusBox = row("TextBox", 6, tostring(DEFAULT_RADIUS), menu)
radiusBox.PlaceholderText = "Distancia en studs"
local status = row("TextLabel", 7, "Distancia (studs) arriba. Listo.", menu, 34)
status.BackgroundTransparency = 1
status.TextSize = 12
local replyLabel = row("TextLabel", 8, "", menu, 44)
replyLabel.TextSize = 12
local copyBtn = row("TextButton", 9, "Copiar ultima respuesta", menu, 26)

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
	button.BackgroundColor3 = value and ON or BTN
end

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

local function askAI(history)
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
				systemInstruction = { parts = { { text = SYSTEM_PROMPT } } },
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

	local messages = { { role = "system", content = SYSTEM_PROMPT } }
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

track(TextChatService.MessageReceived:Connect(function(msg)
	if not state.ai or state.busy or os.clock() - state.last < COOLDOWN then return end
	if msg.Status ~= Enum.TextChatMessageStatus.Success then return end

	local source, channel = msg.TextSource, msg.TextChannel
	if not source or not channel or channel.Name ~= "RBXGeneral" then return end
	if source.UserId == LP.UserId or msg.Text:sub(1, #PREFIX) == PREFIX then return end

	local player = Players:GetPlayerByUserId(source.UserId)
	if not player or distanceTo(player) > state.radius then return end

	state.busy = true
	task.spawn(function()
		local history = state.history[player.UserId] or {}
		state.history[player.UserId] = history
		table.insert(history, { role = "user", content = msg.Text })
		status.Text = "Pensando para " .. player.DisplayName .. "..."

		local success, result = pcall(askAI, history)
		if success and result ~= "" then
			local reply = clip(result, 190 - #PREFIX)
			table.insert(history, { role = "assistant", content = reply })
			state.reply = PREFIX .. reply
			replyLabel.Text = state.reply
			if state.ai then
				local sent, err = pcall(function() channel:SendAsync(state.reply) end)
				status.Text = sent and "Respuesta enviada (si nadie la ve, copiala)" or ("Chat: " .. tostring(err))
			end
		else
			table.remove(history)
			status.Text = success and "La IA devolvio vacio" or tostring(result)
		end

		-- Recorta por pares para que el historial empiece en "user"
		while #history > MAX_HISTORY do
			table.remove(history, 1)
			table.remove(history, 1)
		end
		state.last = os.clock()
		state.busy = false
	end)
end))

env.ChatGipitiCleanup = function()
	state.ai, state.jump = false, false
	for _, c in ipairs(connections) do c:Disconnect() end
	gui:Destroy()
end
