--!nocheck
local TITLE, PASSWORD = "Hacking Everything", "1234"
local SMILEY_B64 = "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"

--#CORE
local function b64decode(s)
	local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local out, acc, bits = {}, 0, 0
	for ch in s:gmatch("[%w%+/]") do
		acc = acc * 64 + abc:find(ch, 1, true) - 1
		bits += 6
		if bits >= 8 then
			bits -= 8
			out[#out + 1] = string.char(acc // 2 ^ bits)
			acc %= 2 ^ bits
		end
	end
	return table.concat(out)
end

local LBASE = {3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}
local LEXT = {0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}
local DBASE = {1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}
local DEXT = {0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}
local CLORDER = {16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}

local function inflate(data, pos, limit)
	local buf, cnt, out, n = 0, 0, {}, 0
	local function bits(need)
		while cnt < need do
			local b = data:byte(pos)
			assert(b, "PNG truncado")
			pos += 1
			buf += b * 2 ^ cnt
			cnt += 8
		end
		local v = buf % 2 ^ need
		buf //= 2 ^ need
		cnt -= need
		return v
	end
	local function build(lengths, num)
		local count, symbol, offs = {}, {}, {}
		for l = 0, 15 do count[l] = 0 end
		for s = 0, num - 1 do count[lengths[s] or 0] += 1 end
		offs[1] = 0
		for l = 1, 14 do offs[l + 1] = offs[l] + count[l] end
		for s = 0, num - 1 do
			local l = lengths[s] or 0
			if l > 0 then symbol[offs[l]] = s; offs[l] += 1 end
		end
		return { count = count, symbol = symbol }
	end
	local function decode(h)
		local code, first, index = 0, 0, 0
		for l = 1, 15 do
			code += bits(1)
			local c = h.count[l]
			if code - first < c then return h.symbol[index + code - first] end
			index += c
			first = (first + c) * 2
			code *= 2
		end
		error("codigo Huffman invalido")
	end
	local function put(b)
		n += 1
		assert(n <= limit, "PNG demasiado grande")
		out[n] = b
	end
	repeat
		local final, kind = bits(1), bits(2)
		if kind == 0 then
			buf, cnt = 0, 0
			local a, b = data:byte(pos, pos + 1)
			pos += 4
			for _ = 1, a + b * 256 do put(data:byte(pos)); pos += 1 end
		else
			assert(kind < 3, "bloque deflate invalido")
			local lit, dist
			if kind == 1 then
				local l, d = {}, {}
				for s = 0, 287 do l[s] = s < 144 and 8 or s < 256 and 9 or s < 280 and 7 or 8 end
				for s = 0, 29 do d[s] = 5 end
				lit, dist = build(l, 288), build(d, 30)
			else
				local hl, hd, hc = bits(5) + 257, bits(5) + 1, bits(4) + 4
				local cl = {}
				for i = 1, hc do cl[CLORDER[i]] = bits(3) end
				local ch = build(cl, 19)
				local all, i = {}, 0
				while i < hl + hd do
					local s = decode(ch)
					if s < 16 then
						all[i] = s; i += 1
					else
						local v, rep = 0, 0
						if s == 16 then v, rep = all[i - 1], 3 + bits(2)
						elseif s == 17 then rep = 3 + bits(3)
						else rep = 11 + bits(7) end
						for _ = 1, rep do all[i] = v; i += 1 end
					end
				end
				local l, d = {}, {}
				for k = 0, hl - 1 do l[k] = all[k] end
				for k = 0, hd - 1 do d[k] = all[hl + k] end
				lit, dist = build(l, hl), build(d, hd)
			end
			while true do
				local s = decode(lit)
				if s == 256 then break end
				if s < 256 then
					put(s)
				else
					local len = LBASE[s - 256] + bits(LEXT[s - 256])
					local ds = decode(dist) + 1
					local from = n - (DBASE[ds] + bits(DEXT[ds]))
					assert(from >= 0, "distancia invalida")
					for k = 1, len do put(out[from + k]) end
				end
			end
		end
	until final == 1
	return out
end

-- Devuelve {w, h, px = {{r,g,b}, ...}} con la transparencia mezclada sobre blanco.
local function decodePNG(s)
	assert(s:sub(1, 8) == "\137PNG\r\n\26\n", "la respuesta no es un PNG")
	local function u32(p)
		local a, b, c, d = s:byte(p, p + 3)
		return a * 16777216 + b * 65536 + c * 256 + d
	end
	local p, w, h, depth, ctype, plte, trns, idat = 9, 0, 0, 8, 0, "", "", {}
	while p + 8 <= #s do
		local len, tag = u32(p), s:sub(p + 4, p + 7)
		local body = s:sub(p + 8, p + 7 + len)
		if tag == "IHDR" then
			w, h, depth, ctype = u32(p + 8), u32(p + 12), s:byte(p + 16), s:byte(p + 17)
			assert(s:byte(p + 20) == 0, "PNG entrelazado no soportado")
		elseif tag == "PLTE" then plte = body
		elseif tag == "tRNS" then trns = body
		elseif tag == "IDAT" then idat[#idat + 1] = body
		elseif tag == "IEND" then break end
		p += 12 + len
	end
	assert(w >= 1 and h >= 1 and w <= 256 and h <= 256, "tamano de PNG fuera de rango")
	local ch = ({ [0] = 1, [2] = 3, [3] = 1, [4] = 2, [6] = 4 })[ctype]
	assert(ch, "tipo de color no soportado")
	local stride = (w * ch * depth + 7) // 8
	local bpp = math.max(1, ch * depth // 8)
	local raw = inflate(table.concat(idat), 3, (stride + 1) * h)
	assert(#raw == (stride + 1) * h, "datos PNG incompletos")
	local prev, px, i = {}, {}, 1
	for y = 1, h do
		local f, row = raw[i], {}
		i += 1
		for x = 1, stride do
			local a, b, c = row[x - bpp] or 0, prev[x] or 0, prev[x - bpp] or 0
			local add = 0
			if f == 1 then add = a
			elseif f == 2 then add = b
			elseif f == 3 then add = (a + b) // 2
			elseif f == 4 then
				local q = a + b - c
				local pa, pb, pc = math.abs(q - a), math.abs(q - b), math.abs(q - c)
				add = (pa <= pb and pa <= pc) and a or (pb <= pc and b or c)
			end
			row[x] = (raw[i] + add) % 256
			i += 1
		end
		prev = row
		local function sample(k)
			if depth == 8 then return row[k + 1] end
			if depth == 16 then return row[k * 2 + 1] end
			local bit = k * depth
			return row[bit // 8 + 1] // 2 ^ (8 - depth - bit % 8) % 2 ^ depth
		end
		for x = 0, w - 1 do
			local r, g, b, a = 0, 0, 0, 255
			if ctype == 3 then
				local k = sample(x)
				r, g, b = plte:byte(k * 3 + 1, k * 3 + 3)
				a = trns:byte(k + 1) or 255
			else
				local v = {}
				for c = 1, ch do
					v[c] = sample(x * ch + c - 1)
					if depth < 8 then v[c] = v[c] * 255 // (2 ^ depth - 1) end
				end
				if ch >= 3 then r, g, b, a = v[1], v[2], v[3], v[4] or 255
				else r, g, b, a = v[1], v[1], v[1], v[2] or 255 end
			end
			local t = a / 255
			px[#px + 1] = { r * t + 255 * (1 - t), g * t + 255 * (1 - t), b * t + 255 * (1 - t) }
		end
	end
	return { w = w, h = h, px = px }
end

local function resample(img, N)
	local out = {}
	for y = 0, N - 1 do
		local y0 = y * img.h // N
		local y1 = math.max(y0, (y + 1) * img.h // N - 1)
		for x = 0, N - 1 do
			local x0 = x * img.w // N
			local x1 = math.max(x0, (x + 1) * img.w // N - 1)
			local r, g, b, c = 0, 0, 0, 0
			for sy = y0, y1 do
				for sx = x0, x1 do
					local q = img.px[sy * img.w + sx + 1]
					r += q[1]; g += q[2]; b += q[3]; c += 1
				end
			end
			out[#out + 1] = { r / c, g / c, b / c }
		end
	end
	return out
end

local function medianCut(px, maxColors)
	local function measure(box)
		local best, axis = -1, 1
		for c = 1, 3 do
			local lo, hi = 255, 0
			for _, i in box do lo = math.min(lo, px[i][c]); hi = math.max(hi, px[i][c]) end
			if hi - lo > best then best, axis = hi - lo, c end
		end
		return best, axis
	end
	local all = {}
	for i = 1, #px do all[i] = i end
	local boxes = { all }
	while #boxes < maxColors do
		local pick, score, axis = nil, 0, 1
		for k, box in boxes do
			local range, ax = measure(box)
			local sc = range * math.sqrt(#box)
			if range > 12 and sc > score then pick, score, axis = k, sc, ax end
		end
		if not pick then break end
		local box = boxes[pick]
		table.sort(box, function(a, b) return px[a][axis] < px[b][axis] end)
		-- cortar por el mayor salto conserva los detalles pequenos (ojos, contornos)
		local cut, gap = #box // 2, -1
		for k = 1, #box - 1 do
			local d = px[box[k + 1]][axis] - px[box[k]][axis]
			if d > gap then cut, gap = k, d end
		end
		if gap < 24 then cut = #box // 2 end
		local a, b = {}, {}
		for k, i in box do
			if k <= cut then a[#a + 1] = i else b[#b + 1] = i end
		end
		boxes[pick] = a
		boxes[#boxes + 1] = b
	end
	local result = {}
	for _, box in boxes do
		local r, g, b = 0, 0, 0
		for _, i in box do r += px[i][1]; g += px[i][2]; b += px[i][3] end
		result[#result + 1] = { rgb = { r / #box, g / #box, b / #box }, idx = box }
	end
	table.sort(result, function(a, b) return #a.idx > #b.idx end)
	return result
end

local function dist(a, b)
	local dr, dg, db = a[1] - b[1], a[2] - b[2], a[3] - b[3]
	return 2 * dr * dr + 4 * dg * dg + 3 * db * db
end

-- Devuelve trazos {x0, x1, y, color}. El blanco del lienzo no se pinta.
local function makePlan(px, N, palette, byColor)
	local cell, count = {}, {}
	for i, q in px do
		local best, d = 0, dist(q, { 255, 255, 255 })
		for k, c in palette do
			local e = dist(q, c)
			if e < d then best, d = k, e end
		end
		cell[i] = best
		if best > 0 then count[best] = (count[best] or 0) + 1 end
	end
	local used = {}
	for k in count do used[#used + 1] = k end
	table.sort(used, function(a, b) return count[a] > count[b] end)
	local rank = {}
	for i, k in used do rank[k] = i end
	local plan = {}
	local function row(y, k)
		local x = 0
		while x < N do
			if cell[y * N + x + 1] == k then
				local last, e = x, x + 1
				while e < N do
					local c = cell[y * N + e + 1]
					if c == k then last = e
					elseif not (byColor and c > 0 and rank[c] > rank[k]) then break end
					e += 1
				end
				plan[#plan + 1] = { x, last, y, k }
				x = last + 1
			else
				x += 1
			end
		end
	end
	if byColor then
		for _, k in used do
			for y = 0, N - 1 do row(y, k) end
		end
	else
		for y = 0, N - 1 do
			for _, k in used do row(y, k) end
		end
		table.sort(plan, function(a, b)
			if a[3] ~= b[3] then return a[3] < b[3] end
			return a[1] < b[1]
		end)
	end
	return plan
end
--#ENDCORE

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local env = getgenv and getgenv() or _G
if env.HE_Cleanup then env.HE_Cleanup() end

local connections, alive = {}, true
local function connect(signal, fn)
	local c = signal:Connect(fn)
	connections[#connections + 1] = c
	return c
end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end

local guiParent
if gethui then guiParent = gethui() end
if not guiParent then
	local ok, core = pcall(game.GetService, game, "CoreGui")
	local probe = ok and pcall(function() new("Folder", {}, core):Destroy() end)
	guiParent = probe and core or LocalPlayer:WaitForChild("PlayerGui")
end
local screen = new("ScreenGui", { Name = "HE_Menu", ResetOnSpawn = false, DisplayOrder = 999 }, guiParent)

local dark, accent, white = Color3.fromRGB(24, 26, 34), Color3.fromRGB(60, 120, 255), Color3.new(1, 1, 1)
local function styled(class, props, parent)
	local base = { BackgroundColor3 = accent, BorderSizePixel = 0 }
	if class:find("^Text") then base.TextColor3, base.Font, base.TextSize = white, Enum.Font.GothamBold, 14 end
	for k, v in props do base[k] = v end
	local o = new(class, base, parent)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, o)
	return o
end

local function draggable(handle, target)
	local start, origin, moved
	connect(handle.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			start, origin, moved = i.Position, target.Position, false
			local c
			c = i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then start = nil; c:Disconnect() end
			end)
		end
	end)
	connect(UIS.InputChanged, function(i)
		if start and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - start
			if d.Magnitude > 6 then moved = true end
			target.Position = origin + UDim2.fromOffset(d.X, d.Y)
		end
	end)
	return function() return moved end
end

local main = styled("Frame", { Size = UDim2.fromOffset(300, 300), Position = UDim2.new(0.5, -150, 0.5, -150), BackgroundColor3 = dark, Visible = false }, screen)
local bar = styled("TextLabel", { Size = UDim2.new(1, -40, 0, 36), BackgroundTransparency = 1, Text = TITLE, TextSize = 17, Active = true }, main)
local closeBtn = styled("TextButton", { Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -36, 0, 4), Text = "X", BackgroundColor3 = Color3.fromRGB(220, 60, 70) }, main)
draggable(bar, main)
local float = styled("TextButton", { Size = UDim2.fromOffset(56, 56), Position = UDim2.new(0, 10, 0.25, 0), Text = "HE", TextSize = 18, Visible = false }, screen)
local floatMoved = draggable(float, float)

local list = new("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -44), Position = UDim2.fromOffset(8, 40), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, main)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
local rowIndex = 0
local function row(class, text, height, onClick)
	rowIndex += 1
	local o = styled(class, { Size = UDim2.new(1, -8, 0, height or 32), Text = text, LayoutOrder = rowIndex, TextWrapped = true }, list)
	if onClick then connect(o.Activated, function() onClick(o) end) end
	return o
end

local gate = styled("Frame", { Size = UDim2.fromOffset(260, 130), Position = UDim2.new(0.5, -130, 0.4, -65), BackgroundColor3 = dark }, screen)
styled("TextLabel", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = TITLE }, gate)
local passBox = styled("TextBox", { Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 42), PlaceholderText = "Contraseña", Text = "", BackgroundColor3 = Color3.fromRGB(50, 52, 66), ClearTextOnFocus = false }, gate)
local enter = styled("TextButton", { Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 84), Text = "Entrar" }, gate)
connect(enter.Activated, function()
	if passBox.Text == PASSWORD then
		gate:Destroy()
		main.Visible = true
	else
		passBox.Text, passBox.PlaceholderText = "", "Contraseña incorrecta"
	end
end)

local infiniteJump = false
row("TextButton", "InfiniteJump: NO", nil, function(b)
	infiniteJump = not infiniteJump
	b.Text = "InfiniteJump: " .. (infiniteJump and "SI" or "NO")
end)
connect(UIS.JumpRequest, function()
	local hum = infiniteJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

local urlBox = row("TextBox", "", 34)
urlBox.PlaceholderText, urlBox.ClearTextOnFocus = "Pega la URL de la imagen (https://...)", false
urlBox.BackgroundColor3, urlBox.TextWrapped, urlBox.ClipsDescendants = Color3.fromRGB(50, 52, 66), false, true

local status
local function say(text) status.Text = text end

local source
local settings = { res = 64, delay = 1, mode = "auto", colors = 24, byColor = true }
local autoColors = {}
local palette = {} -- { rgb = {r,g,b}, pos = Vector2 }
local preview, plan

local function colorsInUse()
	if settings.mode == "negro" then return { { 0, 0, 0 } } end
	if settings.mode == "auto" then return autoColors end
	local out = {}
	for k, p in palette do out[k] = p.rgb end
	return out
end

local function rebuild()
	if not source then return end
	preview:ClearAllChildren()
	plan = nil
	local N = settings.res
	local pixels = resample(source, N)
	autoColors = {}
	for _, g in medianCut(pixels, settings.colors) do autoColors[#autoColors + 1] = g.rgb end
	local colors = colorsInUse()
	if #colors == 0 then return say("Imagen cargada. Ahora pulsa 'Elegir colores'.") end
	plan = makePlan(pixels, N, colors, settings.byColor)
	local s = 128 / N
	for _, r in plan do
		local c = colors[r[4]]
		new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(c[1], c[2], c[3]),
			Position = UDim2.fromOffset(r[1] * s, r[3] * s), Size = UDim2.fromOffset((r[2] - r[1] + 1) * s, math.ceil(s)) }, preview)
	end
	say(("v3 · %d trazos, %d colores"):format(#plan, #colors))
end

local busy = false
local function guarded(fn)
	if busy then return say("Espera: hay una tarea en curso") end
	busy = true
	task.spawn(function()
		local ok, err = pcall(fn)
		busy = false
		if not ok and alive then say("Error: " .. tostring(err)) end
	end)
end

row("TextButton", "Cargar imagen desde URL", nil, function()
	guarded(function()
		local url = urlBox.Text:match("^%s*(.-)%s*$")
		assert(url:match("^https?://"), "usa 'Copiar dirección de la imagen' (debe empezar por http)")
		say("Descargando...")
		local api = "https://wsrv.nl/?url=" .. HttpService:UrlEncode(url) .. "&w=96&h=96&fit=contain&cbg=white&bg=white&output=png"
		source = decodePNG(game:HttpGet(api))
		rebuild()
	end)
end)
row("TextButton", "Usar mi imagen (carita)", nil, function()
	guarded(function() source = decodePNG(b64decode(SMILEY_B64)); rebuild() end)
end)

rowIndex += 1
local holder = new("Frame", { Size = UDim2.new(1, -8, 0, 132), BackgroundTransparency = 1, LayoutOrder = rowIndex }, list)
preview = new("Frame", { Size = UDim2.fromOffset(128, 128), Position = UDim2.new(0.5, -64, 0, 2), BackgroundColor3 = white, ClipsDescendants = true }, holder)
status = row("TextLabel", "v3 · Carga una imagen", 44)
status.BackgroundColor3 = Color3.fromRGB(40, 42, 54)

local function cycle(button, label, key, values)
	local i = table.find(values, settings[key])
	settings[key] = values[i % #values + 1]
	button.Text = label .. ": " .. tostring(settings[key])
	if not busy then rebuild() end
end
row("TextButton", "Resolución: 64", nil, function(b) cycle(b, "Resolución", "res", { 48, 64, 96 }) end)
row("TextButton", "Frames por evento: 1", nil, function(b) cycle(b, "Frames por evento", "delay", { 1, 2, 3, 5 }) end)
row("TextButton", "Orden: por color (rápido)", nil, function(b)
	settings.byColor = not settings.byColor
	b.Text = "Orden: " .. (settings.byColor and "por color (rápido)" or "fila por fila")
	if not busy then rebuild() end
end)
row("TextButton", "Cantidad de colores: 24", nil, function(b) cycle(b, "Cantidad de colores", "colors", { 16, 24, 32 }) end)
local modeNames = { auto = "AUTOMÁTICOS (pestaña Rueda)", mano = "los que yo toque", negro = "solo negro" }
row("TextButton", "Colores: " .. modeNames.auto, nil, function(b)
	settings.mode = ({ auto = "mano", mano = "negro", negro = "auto" })[settings.mode]
	b.Text = "Colores: " .. modeNames[settings.mode]
	if not busy then rebuild() end
end)

-- Inyección de input (VirtualInputManager, depende del executor)
local vim
pcall(function() vim = game:GetService("VirtualInputManager") end)
local method, map, held, cancel = nil, nil, nil, false
local touchId = 0

local function send(kind, phase, x, y)
	x, y = math.round(x), math.round(y)
	if kind == "touch" then
		if phase == 0 then touchId += 1 end
		vim:SendTouchEvent(touchId, phase, x, y) -- 0 inicio, 1 mover, 2 fin
	elseif phase == 1 then
		vim:SendMouseMoveEvent(x, y, game)
	else
		if phase == 0 then vim:SendMouseMoveEvent(x, y, game) end
		vim:SendMouseButtonEvent(x, y, 0, phase == 0, game, 1)
	end
end

local function wait(frames)
	for _ = 1, frames do RunService.RenderStepped:Wait() end
end

local function release()
	if held then pcall(send, method, 2, held.x, held.y); held = nil end
end

local function overlay(text)
	local g = new("ScreenGui", { IgnoreGuiInset = true, DisplayOrder = 1000, ResetOnSpawn = false }, guiParent)
	local o = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.85, BackgroundColor3 = dark, Text = "", AutoButtonColor = false }, g)
	new("TextLabel", { Size = UDim2.new(1, 0, 0, 40), Position = UDim2.new(0, 0, 1, -44), BackgroundColor3 = dark, TextColor3 = white, TextSize = 18, Font = Enum.Font.GothamBold, Text = text }, o)
	return g, o
end

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end

-- Averigua qué método funciona y cómo convertir coordenadas leídas en coordenadas a enviar.
local function probe()
	assert(vim, "tu executor no da acceso a VirtualInputManager")
	local g, o = overlay("Probando input, no toques la pantalla...")
	local got
	local ended
	local c = o.InputBegan:Connect(function(i) if isPress(i) then got = Vector2.new(i.Position.X, i.Position.Y) end end)
	local c2 = o.InputEnded:Connect(function(i) if isPress(i) then ended = true end end)
	wait(10)
	local vp = workspace.CurrentCamera.ViewportSize
	for _, kind in { "touch", "mouse" } do
		local sent = { Vector2.new(vp.X * 0.2, vp.Y * 0.4), Vector2.new(vp.X * 0.36, vp.Y * 0.56) }
		local read = {}
		for k, p in sent do
			got, ended = nil, false
			if pcall(send, kind, 0, p.X, p.Y) then
				wait(4); pcall(send, kind, 2, p.X, p.Y); wait(10)
			end
			read[k] = ended and got or nil
		end
		if read[1] and read[2] then
			local rx = (read[2].X - read[1].X) / (sent[2].X - sent[1].X)
			local ry = (read[2].Y - read[1].Y) / (sent[2].Y - sent[1].Y)
			if rx > 0.3 and rx < 3 and ry > 0.3 and ry < 3 then
				method = kind
				map = function(p)
					return Vector2.new(sent[1].X + (p.X - read[1].X) / rx, sent[1].Y + (p.Y - read[1].Y) / ry)
				end
				break
			end
		end
	end
	c:Disconnect(); c2:Disconnect(); g:Destroy()
	assert(method, "el juego no recibe input simulado en este executor")
end

local function capture(text)
	local g, o = overlay(text)
	local pos, done
	o.InputBegan:Connect(function(i)
		if isPress(i) and not pos then pos = Vector2.new(i.Position.X, i.Position.Y) end
	end)
	o.InputEnded:Connect(function(i) if isPress(i) and pos then done = true end end)
	while not done and alive do RunService.RenderStepped:Wait() end
	g:Destroy()
	assert(alive, "cancelado")
	wait(8)
	return map(pos)
end

local calib
row("TextButton", "Calibrar (marcar lienzo y rueda)", nil, function()
	guarded(function()
		main.Visible = false
		local ok, err = pcall(function()
			method, calib = nil, nil
			probe()
			local tl = capture("LIENZO blanco: toca su esquina de ARRIBA a la IZQUIERDA")
			local br = capture("LIENZO blanco: toca su esquina de ABAJO a la DERECHA")
			assert(br.X - tl.X > 50 and br.Y - tl.Y > 50, "lienzo mal marcado")
			local c = { tl = tl, br = br }
			if settings.mode == "auto" then
				c.wheel = capture("RUEDA: toca el CENTRO del círculo de colores")
				c.red = capture("RUEDA: toca el ROJO de la parte de arriba del aro")
				c.sqTL = capture("CUADRADO dentro del aro: esquina ARRIBA IZQUIERDA")
				c.sqBR = capture("CUADRADO dentro del aro: esquina ABAJO DERECHA")
				assert((c.red - c.wheel).Magnitude > 20, "aro mal marcado")
				assert(c.sqBR.X > c.sqTL.X and c.sqBR.Y > c.sqTL.Y, "cuadrado mal marcado")
			end
			calib = c
		end)
		main.Visible = true
		assert(ok, err)
		say("Calibrado (" .. method .. "). Prueba el trazo.")
	end)
end)

-- Lee el color real del botón de la paleta que está bajo el dedo.
local function colorAt(p)
	for _, o in LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(p.X, p.Y) do
		if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.Image ~= "" and o.BackgroundTransparency >= 0.5 and o.ImageTransparency < 0.5 then
			return o.ImageColor3
		elseif o.BackgroundTransparency < 0.5 then
			return o.BackgroundColor3
		end
	end
	return nil
end

row("TextButton", "Elegir colores", nil, function()
	guarded(function()
		assert(map, "pulsa Calibrar primero")
		main.Visible = false
		local g, o = overlay("Toca cada color de la paleta. Al terminar: LISTO")
		local label = o:FindFirstChildOfClass("TextLabel")
		local done = false
		local ready = new("TextButton", { Size = UDim2.fromOffset(90, 40), Position = UDim2.new(1, -96, 1, -90), Text = "LISTO", TextSize = 18,
			Font = Enum.Font.GothamBold, BackgroundColor3 = accent, TextColor3 = white }, o)
		ready.Activated:Connect(function() done = true end)
		local picked = {}
		o.InputBegan:Connect(function(i)
			if not isPress(i) or i.Position.Y >= ready.AbsolutePosition.Y then return end
			local p = Vector2.new(i.Position.X, i.Position.Y)
			local c = colorAt(p)
			if not c then label.Text = "Ahí no pude leer un color"; return end
			picked[#picked + 1] = { rgb = { c.R * 255, c.G * 255, c.B * 255 }, pos = map(p) }
			label.BackgroundColor3 = c
			label.TextStrokeTransparency = 0
			label.Text = "Color " .. #picked .. " leído (debe verse igual). Sigue o LISTO"
		end)
		while not done and alive do RunService.RenderStepped:Wait() end
		g:Destroy()
		main.Visible = true
		if #picked > 0 then palette = picked end
		rebuild()
	end)
end)

local function down(p) send(method, 0, p.X, p.Y); held = { x = p.X, y = p.Y } end
local function move(p) send(method, 1, p.X, p.Y); held = { x = p.X, y = p.Y } end

local function tap(p)
	down(p); wait(3); release(); wait(6)
end

local function stroke(a, b)
	if (b - a).Magnitude < 1 then b = a + Vector2.new(1, 0) end
	down(a); wait(settings.delay)
	local steps = math.max(1, math.ceil((b - a).Magnitude / 60))
	for i = 1, steps do move(a:Lerp(b, i / steps)); wait(settings.delay) end
	release(); wait(settings.delay)
end

local function pickColor(rgb)
	local h, s, v = Color3.fromRGB(rgb[1], rgb[2], rgb[3]):ToHSV()
	if s > 0.03 and v > 0.03 then
		local radius, angle = (calib.red - calib.wheel).Magnitude, h * 2 * math.pi
		tap(calib.wheel + Vector2.new(math.sin(angle), -math.cos(angle)) * radius)
	end
	local size = calib.sqBR - calib.sqTL
	local fx, fy = math.clamp(1 - s, 0.01, 0.99), math.clamp(1 - v, 0.01, 0.99)
	tap(calib.sqTL + Vector2.new(size.X * fx, size.Y * fy))
	wait(6)
end

local function selectColor(k)
	if settings.mode == "auto" then
		assert(calib.wheel, "vuelve a Calibrar con la pestaña Rueda abierta")
		pickColor(autoColors[k])
	elseif settings.mode == "mano" then
		tap(palette[k].pos)
	end
end

local function canvasPoint(x, y)
	local size = calib.br - calib.tl
	return calib.tl + Vector2.new(size.X * (x + 0.5) / settings.res, size.Y * (y + 0.5) / settings.res)
end

local function session(fn)
	assert(calib, "calibra primero")
	cancel = false
	main.Visible, float.Visible, float.Text = false, true, "STOP"
	local ok, err = pcall(function() wait(15); fn() end)
	release()
	float.Text = "HE"
	main.Visible, float.Visible = true, false
	assert(ok, err)
end

row("TextButton", "Probar (3 líneas)", nil, function()
	guarded(function()
		session(function()
			local mid = settings.res // 2
			local tests = settings.mode == "auto" and { { 255, 0, 0 }, { 0, 255, 0 }, { 0, 0, 255 } } or { false, false, false }
			for k, rgb in tests do
				if rgb then pickColor(rgb) end
				stroke(canvasPoint(2, mid + k - 1), canvasPoint(settings.res - 3, mid + k - 1))
			end
		end)
		say("Deben verse 3 líneas juntas (en automático: roja, verde, azul). Deshaz.")
	end)
end)

row("TextButton", "DIBUJAR", 40, function()
	guarded(function()
		assert(plan, "faltan la imagen o los colores")
		local drawn, current = 0, nil
		session(function()
			for _, r in plan do
				if cancel then break end
				if r[4] ~= current then
					current = r[4]
					selectColor(current)
				end
				stroke(canvasPoint(r[1], r[3]), canvasPoint(r[2], r[3]))
				drawn += 1
			end
		end)
		say((cancel and "Detenido: %d/%d trazos" or "Enviado: %d/%d trazos"):format(drawn, #plan))
	end)
end)

connect(closeBtn.Activated, function() main.Visible, float.Visible = false, true end)
connect(float.Activated, function()
	if floatMoved() then return end
	if float.Text == "STOP" then cancel = true
	else main.Visible, float.Visible = true, false end
end)
connect(UIS.WindowFocusReleased, function() cancel = true end)

env.HE_Cleanup = function()
	alive, cancel = false, true
	release()
	for _, c in connections do c:Disconnect() end
	screen:Destroy()
	env.HE_Cleanup = nil
end
