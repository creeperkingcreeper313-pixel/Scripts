--!nocheck
local URL = "https://api.groq.com/openai/v1/chat/completions"
local LEVELS = {
	{ name = "Rápida", model = "openai/gpt-oss-20b", effort = "low" },
	{ name = "Alta", model = "openai/gpt-oss-120b", effort = "medium" },
	{ name = "Máxima", model = "openai/gpt-oss-120b", effort = "high" },
}
local KEY_FILE = "he_groq_key.txt"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local env = getgenv and getgenv() or _G
if env.HEM_Cleanup then env.HEM_Cleanup() end

local function clean(s)
	s = s:gsub("<[^<>]->", ""):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("−", "-"):gsub("–", "-"):gsub("×", "*"):gsub("÷", "/")
	return (s:match("^%s*(.-)%s*$"))
end

-- Calculadora exacta para aritmética; devuelve nil si no entiende la expresión.
local function solve(expr)
	local s = expr:gsub("%s+", ""):gsub("[xX]", "*"):gsub(":", "/")
	local i = 1
	local function eat(c)
		if s:sub(i, i) == c then i += 1; return true end
		return false
	end
	local sum, product, power, atom
	function atom()
		if eat("-") then local v = power(); return v and -v end
		if eat("(") then
			local v = sum()
			return eat(")") and v or nil
		end
		local num = s:match("^%d+%.?%d*", i)
		if not num then return nil end
		i += #num
		return tonumber(num)
	end
	function power()
		local v = atom()
		if v and eat("^") then local e = power(); return e and v ^ e end
		return v
	end
	function product()
		local v = power()
		while v do
			local op = eat("*") and "*" or (eat("/") and "/")
			if not op then break end
			local r = power()
			if not r then return nil end
			v = op == "*" and v * r or v / r
		end
		return v
	end
	function sum()
		local v = product()
		while v do
			local op = eat("+") and "+" or (eat("-") and "-")
			if not op then break end
			local r = product()
			if not r then return nil end
			v = op == "+" and v + r or v - r
		end
		return v
	end
	local v = sum()
	if i <= #s then return nil end
	return v
end

local FRACTIONS = { ["½"]=1/2, ["⅓"]=1/3, ["⅔"]=2/3, ["¼"]=1/4, ["¾"]=3/4, ["⅕"]=1/5, ["⅖"]=2/5, ["⅗"]=3/5, ["⅘"]=4/5,
	["⅙"]=1/6, ["⅚"]=5/6, ["⅛"]=1/8, ["⅜"]=3/8, ["⅝"]=5/8, ["⅞"]=7/8, ["⅐"]=1/7, ["⅑"]=1/9, ["⅒"]=1/10 }

local function valueOf(text)
	if FRACTIONS[text] then return FRACTIONS[text] end
	local pct = text:match("^(%-?[%d%.]+)%s*%%$")
	if pct then return tonumber(pct) and tonumber(pct) / 100 end
	for glyph, v in FRACTIONS do
		local parts = string.format("(%d/%d)", math.floor(v * 2520 + 0.5), 2520)
		text = text:gsub("(%d)%s*" .. glyph, "%1+" .. parts):gsub(glyph, parts)
	end
	return solve(text)
end

-- Cuentas puras (incluye "20% = ???"): respuesta instantánea si exactamente una opción coincide.
local function localPick(question, options)
	-- comparaciones "a [?] b"
	local a, b = question:match("^%s*(.-)%s*%[%s*%?+%s*%]%s*(.-)%s*$")
	if a then
		local va, vb = valueOf(a), valueOf(b)
		if not va or not vb then return nil end
		local symbol = math.abs(va - vb) < 1e-9 and "=" or (va < vb and "<" or ">")
		return table.find(options, symbol)
	end
	local lhs = question:match("^%s*([^=]-)%s*=%s*%?+")
	local target = lhs and valueOf(lhs)
	if not target then return nil end
	local found
	for i, o in options do
		local v = valueOf(o)
		if v and math.abs(v - target) < 1e-6 then
			if found then return nil end
			found = i
		end
	end
	return found
end

local alive, apiKey, autoTap, showBanner, level = true, "", true, true, 2
local DELAYS = { { name = "Instantáneo", 0, 0 }, { name = "Aleatorio 1-3 s", 1, 3 }, { name = "Aleatorio 2-6 s", 2, 6 } }
local delayMode = 1
pcall(function() if isfile(KEY_FILE) then apiKey = readfile(KEY_FILE) end end)

local function askAI(context, options, cfg)
	local http = request or http_request or (syn and syn.request)
	assert(http, "tu executor no tiene request()")
	assert(apiKey ~= "", "falta la API key")
	local list = {}
	for i, o in options do list[i] = i .. ") " .. o end
	local res = http({
		Url = URL, Method = "POST",
		Headers = { ["Content-Type"] = "application/json", Authorization = "Bearer " .. apiKey },
		Body = HttpService:JSONEncode({
			model = cfg.model, temperature = 0, reasoning_effort = cfg.effort, max_completion_tokens = 4000,
			messages = {
				{ role = "system", content = "Eres experto en matemáticas. Recibes los textos leídos de la pantalla de un juego, con su posición (x,y en %). Los números sueltos suelen ser medidas de la figura dibujada; usa la pista si la hay. Razona y verifica. Responde SOLO con el número de la opción correcta." },
				{ role = "user", content = "PANTALLA:\n" .. context .. "\nOPCIONES:\n" .. table.concat(list, "\n") },
			},
		}),
	})
	assert(res.StatusCode == 200, "Groq HTTP " .. tostring(res.StatusCode))
	local text = HttpService:JSONDecode(res.Body).choices[1].message.content
	local last
	for num in tostring(text):gmatch("%d+") do last = tonumber(num) end
	assert(last and options[last], "la IA no eligió una opción válida")
	return last
end

local parent
if gethui then parent = gethui() end
parent = parent or game:GetService("CoreGui")
local screen = Instance.new("ScreenGui")
screen.Name, screen.ResetOnSpawn, screen.DisplayOrder = "HE_Math", false, 999
screen.Parent = parent
local connections = {}

local WHITE, DARK, PURPLE, BLUE = Color3.new(1, 1, 1), Color3.fromRGB(18, 18, 30), Color3.fromRGB(140, 70, 255), Color3.fromRGB(40, 140, 255)
local function make(class, props, to, radius)
	local o = Instance.new(class)
	o.BorderSizePixel, o.BackgroundColor3 = 0, WHITE
	if class:find("^Text") then
		o.TextColor3, o.Font, o.TextSize, o.TextWrapped = WHITE, Enum.Font.GothamBold, 14, true
	end
	for k, v in props do o[k] = v end
	o.Parent = to or screen
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 10)
	c.Parent = o
	return o
end
local function gradient(o, a, b)
	local g = Instance.new("UIGradient")
	g.Color, g.Rotation = ColorSequence.new(a, b), 25
	g.Parent = o
end
local function outline(o, color)
	local st = Instance.new("UIStroke")
	st.Color, st.Thickness, st.ApplyStrokeMode = color, 2, Enum.ApplyStrokeMode.Border
	st.Parent = o
end

local function draggable(handle, target)
	local start, origin, moved
	table.insert(connections, handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			start, origin, moved = i.Position, target.Position, false
		end
	end))
	table.insert(connections, UIS.InputChanged:Connect(function(i)
		if start and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - start
			if d.Magnitude > 6 then moved = true end
			target.Position = origin + UDim2.fromOffset(d.X, d.Y)
		end
	end))
	table.insert(connections, UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then start = nil end
	end))
	return function() return moved end
end

local banner = make("Frame", { Size = UDim2.fromOffset(220, 46), Position = UDim2.new(0.5, -110, 0.32, 0), Visible = false, Active = true }, nil, 14)
gradient(banner, Color3.fromRGB(0, 190, 110), Color3.fromRGB(0, 110, 190))
outline(banner, WHITE)
local bannerText = make("TextLabel", { Size = UDim2.new(1, -44, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, TextSize = 22, TextScaled = true, Text = "" }, banner)
local bannerX = make("TextButton", { Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -34, 0.5, -14), Text = "X", BackgroundColor3 = DARK }, banner, 14)
draggable(banner, banner)
draggable(bannerText, banner)

local main = make("Frame", { Size = UDim2.fromOffset(260, 366), Position = UDim2.new(0, 70, 0.08, 0), Visible = false, BackgroundColor3 = DARK, Active = true }, nil, 16)
outline(main, PURPLE)
local title = make("TextLabel", { Size = UDim2.new(1, 0, 0, 40), Text = "✦ HACKING EVERYTHING ✦", Active = true }, main, 16)
gradient(title, PURPLE, BLUE)
make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = title.Text }, title)
title.Text = ""
draggable(title, main)
local close = make("TextButton", { Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -30, 0, -8), Text = "—", BackgroundColor3 = Color3.fromRGB(230, 60, 90) }, main, 13)
local float = make("TextButton", { Size = UDim2.fromOffset(50, 50), Position = UDim2.new(0, 70, 0.18, 0), Text = "IA", TextSize = 18, Visible = false }, nil, 25)
gradient(float, PURPLE, BLUE)
make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "IA", TextSize = 18 }, float)
float.Text = ""
outline(float, WHITE)
local floatMoved = draggable(float, float)
local function item(class, y, h, text)
	return make(class, { Size = UDim2.new(1, -20, 0, h), Position = UDim2.fromOffset(10, y), Text = text, BackgroundColor3 = Color3.fromRGB(40, 40, 64) }, main)
end
local keyBox = item("TextBox", 48, 30, "")
keyBox.PlaceholderText = apiKey ~= "" and "🔑 API key guardada ✔" or "🔑 Pega tu API key de Groq"
keyBox.TextWrapped, keyBox.ClipsDescendants = false, true
local levelBtn = item("TextButton", 84, 30, "🧠 Inteligencia: Alta")
local tapBtn = item("TextButton", 120, 30, "⚡ Auto marcar: SI")
local bannerBtn = item("TextButton", 156, 30, "💬 Cartel de respuesta: SI")
local jumpBtn = item("TextButton", 192, 30, "🦘 InfiniteJump: NO")
local diagBtn = item("TextButton", 228, 30, "📋 Copiar diagnóstico")
local delayBtn = item("TextButton", 264, 30, "⏱ Tiempo: Instantáneo")
delayBtn.Activated:Connect(function()
	delayMode = delayMode % #DELAYS + 1
	delayBtn.Text = "⏱ Tiempo: " .. DELAYS[delayMode].name
end)
local status = item("TextLabel", 300, 58, "Buscando una pregunta...")
status.TextSize, status.TextColor3 = 15, Color3.fromRGB(150, 255, 190)

local infiniteJump, unlocked = false, false
jumpBtn.Activated:Connect(function()
	infiniteJump = not infiniteJump
	jumpBtn.Text = "🦘 InfiniteJump: " .. (infiniteJump and "SI" or "NO")
end)
table.insert(connections, UIS.JumpRequest:Connect(function()
	local hum = infiniteJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

local gate = make("Frame", { Size = UDim2.fromOffset(250, 130), Position = UDim2.new(0.5, -125, 0.3, 0), BackgroundColor3 = DARK }, nil, 16)
outline(gate, PURPLE)
make("TextLabel", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "✦ HACKING EVERYTHING ✦" }, gate)
local passBox = make("TextBox", { Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 42), Text = "", PlaceholderText = "Contraseña", BackgroundColor3 = Color3.fromRGB(40, 40, 64) }, gate)
local enter = make("TextButton", { Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 86), Text = "Entrar", BackgroundColor3 = PURPLE }, gate)
enter.Activated:Connect(function()
	if passBox.Text ~= "1234" then
		passBox.Text, passBox.PlaceholderText = "", "Contraseña incorrecta"
		return
	end
	unlocked, main.Visible = true, true
	gate:Destroy()
end)

local function setBanner(on)
	showBanner = on
	bannerBtn.Text = "💬 Cartel de respuesta: " .. (on and "SI" or "NO")
	if not on then banner.Visible = false end
end
bannerX.Activated:Connect(function() setBanner(false) end)
bannerBtn.Activated:Connect(function() setBanner(not showBanner) end)
close.Activated:Connect(function() float.Position = main.Position; main.Visible, float.Visible = false, true end)
float.Activated:Connect(function()
	if floatMoved() then return end
	main.Position = float.Position
	main.Visible, float.Visible = true, false
end)
keyBox.FocusLost:Connect(function()
	local k = keyBox.Text:match("^%s*(.-)%s*$")
	if k == "" then return end
	apiKey = k
	pcall(writefile, KEY_FILE, k)
	keyBox.Text, keyBox.PlaceholderText = "", "🔑 API key guardada ✔"
end)
levelBtn.Activated:Connect(function()
	level = level % #LEVELS + 1
	levelBtn.Text = "🧠 Inteligencia: " .. LEVELS[level].name
end)
tapBtn.Activated:Connect(function()
	autoTap = not autoTap
	tapBtn.Text = "⚡ Auto marcar: " .. (autoTap and "SI" or "NO")
end)

local function shown(o)
	while o and o ~= PlayerGui do
		if o:IsA("GuiObject") and not o.Visible then return false end
		if o:IsA("ScreenGui") and not o.Enabled then return false end
		o = o.Parent
	end
	return true
end

local function answerLike(t)
	if #t == 0 or #t > 24 then return false end
	if t:match("[%w]") or t == "<" or t == "=" or t == ">" or t == "≤" or t == "≥" then return true end
	for glyph in FRACTIONS do if t:find(glyph, 1, true) then return true end end
	return false
end

local function visibleTexts()
	local view = workspace.CurrentCamera.ViewportSize
	local texts = {}
	for _, o in PlayerGui:GetDescendants() do
		if (o:IsA("TextLabel") or o:IsA("TextButton")) and o:FindFirstAncestorOfClass("ScreenGui")
			and not o:FindFirstAncestorOfClass("BillboardGui") and shown(o) then
			local text = clean(o.Text)
			local x = (o.AbsolutePosition.X + o.AbsoluteSize.X / 2) / view.X
			local y = (o.AbsolutePosition.Y + o.AbsoluteSize.Y / 2) / view.Y
			if text ~= "" and x > 0 and x < 1 and y < 1 and not text:match("^%d+:%d%d$") then
				table.insert(texts, { o = o, text = text, x = x, y = y })
			end
		end
	end
	table.sort(texts, function(a, b) return a.y < b.y end)
	return texts
end

local function drawingLines()
	local view, lines = workspace.CurrentCamera.ViewportSize, {}
	for _, o in PlayerGui:GetDescendants() do
		if o:IsA("Frame") and o:FindFirstAncestorOfClass("ScreenGui") and shown(o) and o.BackgroundTransparency < 0.5 then
			local size, color = o.AbsoluteSize, o.BackgroundColor3
			local long, short = math.max(size.X, size.Y), math.min(size.X, size.Y)
			local cx, cy = o.AbsolutePosition.X + size.X / 2, o.AbsolutePosition.Y + size.Y / 2
			if short > 0 and long / short >= 4 and color.G > color.R + 0.2 and color.G > color.B + 0.1
				and cx > view.X * 0.45 and cx < view.X * 0.9 and cy < view.Y * 0.35 then
				local turn = math.rad(o.AbsoluteRotation + (size.X >= size.Y and 0 or 90))
				local dx, dy = math.cos(turn) * long / 2, math.sin(turn) * long / 2
				table.insert(lines, { { cx - dx, cy - dy }, { cx + dx, cy + dy } })
			end
		end
	end
	return lines
end

-- Ángulo en grados entre dos segmentos, medido desde sus extremos más cercanos.
local function angleBetween(a, b)
	local best, va, vb = math.huge, nil, nil
	for i = 1, 2 do
		for j = 1, 2 do
			local d = (a[i][1] - b[j][1]) ^ 2 + (a[i][2] - b[j][2]) ^ 2
			if d < best then
				best = d
				va = { a[3 - i][1] - a[i][1], a[3 - i][2] - a[i][2] }
				vb = { b[3 - j][1] - b[j][1], b[3 - j][2] - b[j][2] }
			end
		end
	end
	local dot = va[1] * vb[1] + va[2] * vb[2]
	local cross = va[1] * vb[2] - va[2] * vb[1]
	return math.deg(math.atan2(math.abs(cross), dot))
end

local ANGLE_NAMES = { acute = { "acute", "agudo" }, right = { "right", "recto", "derecha" }, obtuse = { "obtuse", "obtuso" } }
local function anglePick(degrees, options)
	local kind = math.abs(degrees - 90) <= 4 and "right" or (degrees < 90 and "acute" or "obtuse")
	for i, o in options do
		if table.find(ANGLE_NAMES[kind], string.lower(o)) then return i end
	end
	return nil
end

local function scan()
	local question, context, rows, done = {}, {}, {}, false
	local texts = visibleTexts()
	for _, t in texts do
		if t.text:find("Correcto") or t.text:find("orrecto!") then done = true end
		if t.y > 0.6 and t.x > 0.15 and t.x < 0.85 and answerLike(t.text) and not t.text:find("?", 1, true) and not t.text:find("!", 1, true) then
			local row = rows[#rows]
			if not row or t.y - row.y > 0.04 then row = { y = t.y }; table.insert(rows, row) end
			local repeated = false
			for _, other in ipairs(row) do repeated = repeated or math.abs(other.x - t.x) < 0.03 end
			if not repeated then table.insert(row, t) end
		end
	end
	local options = {}
	for _, row in rows do if #row > #options then options = row end end
	options.y = nil
	table.sort(options, function(a, b) return a.x < b.x end)
	local used = {}
	for _, o in options do used[o.o] = true end
	for _, t in texts do
		if not used[t.o] and t.x > 0.1 and t.x < 0.88 then
			if t.text:find("?", 1, true) or t.text:find("¿", 1, true) then table.insert(question, t.text) end
			if #context < 30 then table.insert(context, string.format("[%d,%d] %s", t.x * 100, t.y * 100, t.text)) end
		end
	end
	return question, options, table.concat(context, "\n"), done
end

local function buttonFor(o)
	if o:IsA("GuiButton") then return o end
	local up = o:FindFirstAncestorWhichIsA("GuiButton")
	if up then return up end
	local c = o.AbsolutePosition + o.AbsoluteSize / 2
	for _, g in PlayerGui:GetGuiObjectsAtPosition(c.X, c.Y) do
		if g:IsA("GuiButton") then return g end
	end
	return nil
end

-- Cada intento usa un método distinto; corre aparte para no trabar el bot.
local function press(label, attempt)
	task.spawn(function()
		local button = buttonFor(label)
		if attempt == 1 and button and firesignal and getconnections then
			for _, name in { "Activated", "MouseButton1Click", "MouseButton1Down", "InputBegan" } do
				if name ~= "InputBegan" and #getconnections(button[name]) > 0 then firesignal(button[name]); return end
			end
		end
		local vim = game:GetService("VirtualInputManager")
		local target = button or label
		local p = target.AbsolutePosition + target.AbsoluteSize / 2
		if attempt < 4 then p = p + GuiService:GetGuiInset() end
		if attempt == 3 then
			vim:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 1)
			task.wait(0.05)
			vim:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
		else
			vim:SendTouchEvent(90 + attempt, 0, p.X, p.Y)
			task.wait(0.05)
			vim:SendTouchEvent(90 + attempt, 2, p.X, p.Y)
		end
	end)
end

diagBtn.Activated:Connect(function()
	local lines = {}
	for _, t in visibleTexts() do
		table.insert(lines, string.format("%s %s>%s [%.2f,%.2f] %s", t.o.ClassName, t.o.Parent.Name, t.o.Name, t.x, t.y, t.text))
	end
	local view = workspace.CurrentCamera.ViewportSize
	for _, o in PlayerGui:GetDescendants() do
		if o:IsA("GuiObject") and o:FindFirstAncestorOfClass("ScreenGui") and shown(o) then
			local x, y = o.AbsolutePosition.X / view.X, o.AbsolutePosition.Y / view.Y
			if x > 0.45 and x < 0.8 and y < 0.3 then
				local extra = o:IsA("ImageLabel") and o.Image or ""
				table.insert(lines, string.format("DIBUJO %s %s [%.2f,%.2f] %dx%d rot=%d t=%.1f %s %s", o.ClassName, o.Name, x, y,
					o.AbsoluteSize.X, o.AbsoluteSize.Y, o.AbsoluteRotation, o.BackgroundTransparency, tostring(o.BackgroundColor3), extra))
			end
		end
	end
	local ok = pcall(setclipboard, table.concat(lines, "\n"))
	status.Text = ok and ("Copiado: " .. #lines .. " textos. Pégalo en el chat.") or "Tu executor no permite copiar"
end)

local mark
local function unmark()
	if mark then mark:Destroy(); mark = nil end
end

local current, seen, answer, attempts, lastTry, cache, pending, tapAt = nil, 0, nil, 0, 0, {}, {}, 0
local function reset()
	current, seen, answer, attempts, lastTry = nil, 0, nil, 0, 0
	cache, pending = {}, {}
	banner.Visible = false
	unmark()
end

local function step()
	local question, options, context, done = scan()
	if #question == 0 then
		reset()
		status.Text = "🔎 Buscando una pregunta..."
		return
	end
	if #options < 2 then
		reset()
		status.Text = "Veo la pregunta pero no las respuestas"
		return
	end
	local values = {}
	for i, o in options do values[i] = o.text end
	local asked = table.concat(question, " ") .. "|" .. table.concat(values, " ")
	local title = string.lower(table.concat(question, " "))
	local isAngle = title:find("ngulo") or title:find("angle")
	local degrees
	if isAngle then
		local lines = drawingLines()
		if #lines == 2 then
			degrees = angleBetween(lines[1], lines[2])
			asked = asked .. "|" .. math.floor(degrees + 0.5)
		end
	end
	if asked ~= current then
		reset()
		current = asked
		local range = DELAYS[delayMode]
		tapAt = os.clock() + range[1] + math.random() * (range[2] - range[1])
	end
	seen += 1
	if seen < 2 then return end
	if isAngle and answer == nil then
		answer = degrees and anglePick(degrees, values)
		if not answer then
			-- sin ver el dibujo cualquier respuesta seria al azar
			status.Text = "No puedo leer el dibujo: pulsa Copiar diagnóstico"
			return
		end
	end
	if answer == nil then
		for _, q in question do answer = answer or localPick(q, values) end
		answer = answer or cache[asked]
	end
	if answer == nil then
		if not pending[asked] then
			pending[asked] = true
			local cfg = LEVELS[level]
			local results, waiting = cache, pending
			local full = context .. "\nPREGUNTA: " .. table.concat(question, " ")
			status.Text = "🧠 Pensando... (" .. cfg.name .. ")"
			task.spawn(function()
				local ok, result = pcall(askAI, full, values, cfg)
				if not ok then ok, result = pcall(askAI, full, values, LEVELS[1]) end
				if ok then
					results[asked], waiting[asked] = result, nil
				else
					status.Text = "❌ " .. tostring(result)
					task.wait(4)
					waiting[asked] = nil
				end
			end)
		end
		return
	end
	local o = options[answer]
	if not o then return end
	local SPANISH = { Acute = "Agudo", Right = "Derecha (recto)", Obtuse = "Obtuso" }
	local shownText = SPANISH[o.text] or o.text
	bannerText.Text, banner.Visible = "Pon: " .. shownText, showBanner
	status.Text = question[1] .. "\n✅ " .. shownText
	local target = buttonFor(o.o) or o.o
	if not mark or mark.Parent ~= target then
		unmark()
		mark = Instance.new("UIStroke")
		mark.Color, mark.Thickness = Color3.fromRGB(255, 40, 40), 5
		mark.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		mark.Parent = target
	end
	if autoTap and not done and attempts < 4 and os.clock() >= tapAt and os.clock() - lastTry > 0.4 then
		attempts += 1
		lastTry = os.clock()
		press(o.o, attempts)
	end
end

env.HEM_Cleanup = function()
	alive = false
	unmark()
	for _, c in connections do c:Disconnect() end
	screen:Destroy()
	env.HEM_Cleanup = nil
end

task.spawn(function()
	while alive do
		local ok, err = true, nil
		if unlocked then ok, err = pcall(step) end
		if not ok then status.Text = "Error: " .. tostring(err) end
		task.wait(0.05)
	end
end)
