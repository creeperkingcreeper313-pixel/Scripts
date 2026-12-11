local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local NAME = "OnValticIA"
local API_URL = "https://api.groq.com/openai/v1/chat/completions"
local CONFIG_FILE = "OnValticIA.json"

local config = {
	key = "",
	model = "openai/gpt-oss-20b",
	personality = "Eres un jugador amable y divertido. Respondes en español.",
	triggers = "hola,ola,holi,buenas,hey,hello,hi",
	distance = "20",
	cooldown = "6",
	replyAll = false,
}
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

local player = Players.LocalPlayer
local guiParent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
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
	if instance:IsA("GuiObject") then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = instance
	end
	instance.Parent = parent
	return instance
end

local BASE, CARD = Color3.fromRGB(17, 20, 34), Color3.fromRGB(29, 33, 54)
local ACCENT, TEXT = Color3.fromRGB(124, 92, 255), Color3.fromRGB(238, 240, 255)

local gui = create("ScreenGui", { Name = NAME, ResetOnSpawn = false, DisplayOrder = 101 }, guiParent)

local function textObject(className, text, position, size, color, parent)
	return create(className, {
		Text = text,
		Position = position,
		Size = size,
		BackgroundColor3 = color,
		TextColor3 = TEXT,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextWrapped = true,
	}, parent)
end

local menu = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(310, 320),
	BackgroundColor3 = BASE,
	Active = true,
}, gui)
local title = textObject("TextLabel", "OnValtic IA", UDim2.fromOffset(10, 8), UDim2.new(1, -100, 0, 30), BASE, menu)
title.Active = true
local minimize = textObject("TextButton", "–", UDim2.new(1, -80, 0, 8), UDim2.fromOffset(30, 30), CARD, menu)
local close = textObject("TextButton", "X", UDim2.new(1, -42, 0, 8), UDim2.fromOffset(30, 30), Color3.fromRGB(200, 60, 90), menu)
local list = create("ScrollingFrame", {
	Position = UDim2.fromOffset(10, 46),
	Size = UDim2.new(1, -20, 1, -54),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 4,
}, menu)
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local order = 0
local function row(className, text, height, color)
	order += 1
	local object = textObject(className, text, UDim2.new(), UDim2.new(1, -8, 0, height), color, list)
	object.LayoutOrder = order
	return object
end

local enabled = false
local toggle = row("TextButton", "IA: APAGADA (tocar)", 36, CARD)
local status = row("TextLabel", httpRequest and "Pon tu API key y toca Probar IA" or "Tu executor no permite HTTP", 44, BASE)
local test = row("TextButton", "Probar IA", 30, ACCENT)
local mode = row("TextButton", "", 30, CARD)

local function field(caption, key, height)
	row("TextLabel", caption, 18, BASE)
	local box = row("TextBox", config[key], height or 30, CARD)
	box.ClearTextOnFocus = false
	box.ClipsDescendants = true
	box.Font = Enum.Font.Gotham
	connect(box.FocusLost, function()
		config[key] = box.Text
		saveConfig()
	end)
end
field("API key de Groq (no la compartas)", "key")
field("Personalidad", "personality", 60)
field("Palabras que activan (separa con comas)", "triggers", 44)
field("Distancia en studs", "distance")
field("Segundos entre respuestas", "cooldown")
field("Modelo", "model")

local function showMode()
	mode.Text = config.replyAll and "Responde: todo lo cercano" or "Responde: saludos y su charla"
end
showMode()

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
	return pcall(function()
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			TextChatService.TextChannels.RBXGeneral:SendAsync(text)
		else
			ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(text, "All")
		end
	end)
end

local function isNear(sender)
	local mine = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local theirs = sender.Character and sender.Character:FindFirstChild("HumanoidRootPart")
	local limit = tonumber(config.distance) or 20
	return mine ~= nil and theirs ~= nil and (mine.Position - theirs.Position).Magnitude <= limit
end

local busy, lastReply = false, 0
local talks = {} -- [UserId] = { history, last }

local function onMessage(sender, text)
	if not enabled or busy or not sender or sender == player or not isNear(sender) then
		return
	end
	local now = os.clock()
	if now - lastReply < math.max(tonumber(config.cooldown) or 6, 3) or not isSafe(text) then
		return
	end
	local talk = talks[sender.UserId]
	local talking = talk and now - talk.last < 40
	if not (config.replyAll or talking or hasTrigger(text, config.triggers)) then
		return
	end
	talk = talking and talk or { history = {}, last = now }
	talks[sender.UserId] = talk
	busy = true
	status.Text = "Pensando..."
	table.insert(talk.history, { role = "user", content = text:sub(1, 200) })
	local reply, problem = ask(table.clone(talk.history))
	if not gui.Parent or not enabled then
		busy = false
		return
	end
	if not reply then
		status.Text = problem
	elseif not isSafe(reply) then
		status.Text = "Respuesta bloqueada por el filtro"
	else
		task.wait(1 + math.random())
		if enabled and gui.Parent and isNear(sender) then
			local sent = say(reply)
			status.Text = sent and ("Enviado: " .. reply) or "No pude escribir en el chat"
			table.insert(talk.history, { role = "assistant", content = reply })
			talk.last = os.clock()
		end
	end
	while #talk.history > 6 do
		table.remove(talk.history, 1)
	end
	lastReply = os.clock()
	busy = false
end

if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
	connect(TextChatService.MessageReceived, function(message)
		local source = message.TextSource
		if source then
			onMessage(Players:GetPlayerByUserId(source.UserId), message.Text)
		end
	end)
else
	local function watch(other)
		connect(other.Chatted, function(text)
			onMessage(other, text)
		end)
	end
	for _, other in ipairs(Players:GetPlayers()) do
		watch(other)
	end
	connect(Players.PlayerAdded, watch)
end

connect(toggle.Activated, function()
	enabled = not enabled
	toggle.Text = enabled and "IA: ENCENDIDA" or "IA: APAGADA (tocar)"
	toggle.BackgroundColor3 = enabled and ACCENT or CARD
end)
connect(mode.Activated, function()
	config.replyAll = not config.replyAll
	showMode()
	saveConfig()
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

local floating = textObject("TextButton", "IA", UDim2.new(0, 14, 0.6, 0), UDim2.fromOffset(56, 56), ACCENT, gui)
floating.Visible = false

local function draggable(handle, target)
	local active, start, origin
	local moved = false
	connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			active, start, origin, moved = input, input.Position, target.Position, false
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if active and (input == active or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - start
			moved = moved or delta.Magnitude > 8
			if moved then
				target.Position = origin + UDim2.fromOffset(delta.X, delta.Y)
			end
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if input == active or input.UserInputType == Enum.UserInputType.MouseButton1 then
			active = nil
		end
	end)
	return function()
		return moved
	end
end
draggable(title, menu)
local wasDragged = draggable(floating, floating)

connect(minimize.Activated, function()
	menu.Visible, floating.Visible = false, true
end)
connect(floating.Activated, function()
	if not wasDragged() then
		menu.Visible, floating.Visible = true, false
	end
end)
connect(close.Activated, function()
	gui:Destroy()
end)
connect(gui.Destroying, function()
	enabled = false
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
end)
