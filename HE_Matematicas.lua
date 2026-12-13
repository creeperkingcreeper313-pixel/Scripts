--!nocheck
local URL = "https://api.groq.com/openai/v1/chat/completions"
local MODEL = "openai/gpt-oss-20b"
local KEY_FILE = "he_groq_key.txt"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local env = getgenv and getgenv() or _G
if env.HEM_Cleanup then env.HEM_Cleanup() end

local function clean(s)
	s = s:gsub("<[^>]->", ""):gsub("−", "-"):gsub("–", "-"):gsub("×", "*"):gsub("÷", "/")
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

local function format(n)
	if n == math.floor(n) then return string.format("%d", n) end
	return (string.format("%.4f", n):gsub("0+$", ""))
end

local alive, apiKey, autoTap, useAI = true, "", false, true
pcall(function() if isfile(KEY_FILE) then apiKey = readfile(KEY_FILE) end end)

local function askAI(question, options)
	local http = request or http_request or (syn and syn.request)
	assert(http, "tu executor no tiene request()")
	assert(apiKey ~= "", "falta la API key")
	local res = http({
		Url = URL, Method = "POST",
		Headers = { ["Content-Type"] = "application/json", Authorization = "Bearer " .. apiKey },
		Body = HttpService:JSONEncode({
			model = MODEL, temperature = 0, reasoning_effort = "low", max_completion_tokens = 500,
			messages = {
				{ role = "system", content = "Resuelve el problema. Responde SOLO con el número final." },
				{ role = "user", content = question .. "\nOpciones: " .. table.concat(options, ", ") },
			},
		}),
	})
	assert(res.StatusCode == 200, "Groq HTTP " .. tostring(res.StatusCode))
	local text = HttpService:JSONDecode(res.Body).choices[1].message.content
	local last
	for num in clean(text):gmatch("%-?%d+%.?%d*") do last = tonumber(num) end
	return assert(last, "la IA no devolvió un número")
end

local parent
if gethui then parent = gethui() end
parent = parent or game:GetService("CoreGui")
local screen = Instance.new("ScreenGui")
screen.Name, screen.ResetOnSpawn, screen.DisplayOrder = "HE_Math", false, 999
screen.Parent = parent

local function make(class, props, to)
	local o = Instance.new(class)
	o.BorderSizePixel = 0
	o.BackgroundColor3 = Color3.fromRGB(60, 120, 255)
	if class:find("^Text") then
		o.TextColor3, o.Font, o.TextSize, o.TextWrapped = Color3.new(1, 1, 1), Enum.Font.GothamBold, 14, true
	end
	for k, v in props do o[k] = v end
	o.Parent = to or screen
	local c = Instance.new("UICorner")
	c.Parent = o
	return o
end

local banner = make("TextLabel", { Size = UDim2.fromOffset(240, 36), Position = UDim2.new(0.5, -120, 0.3, 0), BackgroundColor3 = Color3.fromRGB(20, 140, 60), TextSize = 22, Visible = false })
local main = make("Frame", { Size = UDim2.fromOffset(240, 210), Position = UDim2.new(0, 70, 0.3, 0), BackgroundColor3 = Color3.fromRGB(24, 26, 34), Active = true, Draggable = true })
make("TextLabel", { Size = UDim2.new(1, -36, 0, 30), BackgroundTransparency = 1, Text = "Hacking Everything IA" }, main)
local close = make("TextButton", { Size = UDim2.fromOffset(28, 24), Position = UDim2.new(1, -32, 0, 3), Text = "X", BackgroundColor3 = Color3.fromRGB(220, 60, 70) }, main)
local float = make("TextButton", { Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 70, 0.3, 0), Text = "IA", Visible = false, Active = true, Draggable = true })
local function item(class, y, text)
	return make(class, { Size = UDim2.new(1, -16, 0, 32), Position = UDim2.fromOffset(8, y), Text = text }, main)
end
local keyBox = item("TextBox", 34, "")
keyBox.PlaceholderText = apiKey ~= "" and "API key guardada ✔" or "Pega tu API key de Groq"
keyBox.BackgroundColor3, keyBox.TextWrapped, keyBox.ClipsDescendants = Color3.fromRGB(50, 52, 66), false, true
local modeBtn = item("TextButton", 70, "Modo: IA (Groq)")
local tapBtn = item("TextButton", 106, "Auto marcar: NO")
local status = item("TextLabel", 142, "Esperando una ecuación...")
status.Size, status.BackgroundTransparency = UDim2.new(1, -16, 0, 60), 1

close.Activated:Connect(function() main.Visible, float.Visible = false, true end)
float.Activated:Connect(function() main.Visible, float.Visible = true, false end)
keyBox.FocusLost:Connect(function()
	local k = keyBox.Text:match("^%s*(.-)%s*$")
	if k == "" then return end
	apiKey = k
	pcall(writefile, KEY_FILE, k)
	keyBox.Text, keyBox.PlaceholderText = "", "API key guardada ✔"
end)
modeBtn.Activated:Connect(function()
	useAI = not useAI
	modeBtn.Text = "Modo: " .. (useAI and "IA (Groq)" or "calculadora (instantáneo)")
end)
tapBtn.Activated:Connect(function()
	autoTap = not autoTap
	tapBtn.Text = "Auto marcar: " .. (autoTap and "SI" or "NO")
end)

local function shown(o)
	while o and o ~= PlayerGui do
		if o:IsA("GuiObject") and not o.Visible then return false end
		if o:IsA("ScreenGui") and not o.Enabled then return false end
		o = o.Parent
	end
	return true
end

-- Lee la pregunta "... = ???" y los botones numéricos de la mitad inferior.
local function scan()
	local question, options = nil, {}
	local height = workspace.CurrentCamera.ViewportSize.Y
	for _, o in PlayerGui:GetDescendants() do
		if (o:IsA("TextLabel") or o:IsA("TextButton")) and o:FindFirstAncestorOfClass("ScreenGui")
			and not o:FindFirstAncestorOfClass("BillboardGui") and shown(o) then
			local text = clean(o.Text)
			if text:find("=%s*%?") then
				question = text
			elseif text:match("^%-?%d+%.?%d*$") and o.AbsolutePosition.Y > height * 0.55 then
				local button = o:IsA("GuiButton") and o or o:FindFirstAncestorWhichIsA("GuiButton") or o
				table.insert(options, { value = tonumber(text), text = text, button = button })
			end
		end
	end
	return question, options
end

local function press(button)
	if not button:IsA("GuiButton") then return false end
	if firesignal and getconnections then
		for _, name in { "Activated", "MouseButton1Click", "MouseButton1Down" } do
			if #getconnections(button[name]) > 0 then firesignal(button[name]); return true end
		end
	end
	local vim = game:GetService("VirtualInputManager")
	local p = button.AbsolutePosition + button.AbsoluteSize / 2 + GuiService:GetGuiInset()
	vim:SendTouchEvent(91, 0, p.X, p.Y)
	task.wait(0.05)
	vim:SendTouchEvent(91, 2, p.X, p.Y)
	return true
end

local mark
local function unmark()
	if mark then mark:Destroy(); mark = nil end
end

local current, answer, pressed, busy = nil, nil, false, false
local function step()
	local question, options = scan()
	if not question then
		current, answer, pressed = nil, nil, false
		banner.Visible = false
		unmark()
		return
	end
	if #options < 2 then return end
	local values = {}
	for _, o in options do table.insert(values, o.text) end
	local key = question .. "|" .. table.concat(values, ",")
	if key ~= current then
		current, answer, pressed = key, nil, false
		banner.Visible = false
		unmark()
	end
	if answer == nil and not busy then
		busy = true
		local asked = key
		task.spawn(function()
			local lhs = question:match("^(.-)=")
			local exact = lhs and solve(lhs)
			local result, note = exact, "Calculadora"
			if useAI then
				local ok, ai = pcall(askAI, question, values)
				if ok then
					result, note = ai, "IA"
					-- la IA puede fallar en cuentas: la calculadora exacta manda si difiere
					if exact and math.abs(exact - ai) > 1e-6 then result, note = exact, "IA falló, corregido" end
				else
					note = "Sin IA: " .. tostring(ai)
				end
			end
			busy = false
			if alive and current == asked then
				answer = result
				status.Text = question .. "\n" .. note
			end
		end)
	end
	if answer == nil then return end
	for _, o in options do
		if math.abs(o.value - answer) < 1e-6 then
			banner.Text, banner.Visible = "Pon: " .. o.text, true
			if not mark or mark.Parent ~= o.button then
				unmark()
				mark = Instance.new("UIStroke")
				mark.Color, mark.Thickness = Color3.fromRGB(255, 40, 40), 5
				mark.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				mark.Parent = o.button
			end
			if autoTap and not pressed then
				pressed = true
				local ok, done = pcall(press, o.button)
				if not (ok and done) then status.Text = "No pude marcar solo, toca " .. o.text end
			end
			return
		end
	end
	banner.Text, banner.Visible = "Respuesta: " .. format(answer), true
end

env.HEM_Cleanup = function()
	alive = false
	unmark()
	screen:Destroy()
	env.HEM_Cleanup = nil
end

task.spawn(function()
	while alive do
		local ok, err = pcall(step)
		if not ok then status.Text = "Error: " .. tostring(err) end
		task.wait(0.2)
	end
end)
