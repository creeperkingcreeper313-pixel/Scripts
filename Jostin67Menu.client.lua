-- Jostin67Menu (LocalScript)
-- Location: StarterPlayer > StarterPlayerScripts
-- Silent mode needs J67Server.server.lua in ServerScriptService.
-- Aim assist and ESP only target NPCs (models with a Humanoid that are not players).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TITLE = ">Jostin 67<"
local PASSWORD = "1234" -- client-side only, not real security
local AIM_SPEED_MIN, AIM_SPEED_MAX = 1, 30
local FOV_MIN, FOV_MAX = 40, 400
local NPC_SCAN_SECONDS = 1

local player = Players.LocalPlayer

local state = {
	jump = false,
	aim = false,
	silent = false,
	esp = false,
	circle = true,
	speed = 8,
	fov = 120,
}

local function new(className, props, parent)
	local obj = Instance.new(className)
	for key, value in pairs(props) do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local function round(obj, radius)
	new("UICorner", { CornerRadius = radius or UDim.new(0, 8) }, obj)
end

local gui = new("ScreenGui", {
	Name = "Jostin67Menu",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 100,
}, player:WaitForChild("PlayerGui"))

local function label(parent, text, size, position)
	return new("TextLabel", {
		Text = text,
		Size = size,
		Position = position or UDim2.new(),
		BackgroundTransparency = 1,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 16,
	}, parent)
end

local function button(parent, text, size, position)
	local b = new("TextButton", {
		Text = text,
		Size = size,
		Position = position or UDim2.new(),
		BackgroundColor3 = Color3.fromRGB(45, 45, 55),
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
	}, parent)
	round(b)
	return b
end

local function panel(size)
	local f = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = size,
		BackgroundColor3 = Color3.fromRGB(22, 22, 28),
		Visible = false,
		Active = true,
	}, gui)
	round(f, UDim.new(0, 12))
	return f
end

-- Password screen
local login = panel(UDim2.fromOffset(260, 160))
login.Visible = true
label(login, TITLE, UDim2.new(1, 0, 0, 40))
local input = new("TextBox", {
	Size = UDim2.new(1, -40, 0, 36),
	Position = UDim2.fromOffset(20, 50),
	PlaceholderText = "Contraseña",
	Text = "",
	ClearTextOnFocus = false,
	BackgroundColor3 = Color3.fromRGB(45, 45, 55),
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.Gotham,
	TextSize = 16,
}, login)
round(input)
local enter = button(login, "Entrar", UDim2.new(1, -40, 0, 36), UDim2.fromOffset(20, 102))

-- Main menu
local menu = panel(UDim2.fromOffset(260, 300))
label(menu, TITLE, UDim2.new(1, -44, 0, 40))
local close = button(menu, "X", UDim2.fromOffset(30, 30), UDim2.new(1, -36, 0, 5))

local list = new("ScrollingFrame", {
	Position = UDim2.fromOffset(10, 45),
	Size = UDim2.new(1, -20, 1, -55),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, menu)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

local order = 0
local function nextOrder()
	order = order + 1
	return order
end

local function toggle(name, key, onChange)
	local b = button(list, "", UDim2.new(1, -6, 0, 34))
	b.LayoutOrder = nextOrder()
	local function refresh()
		b.Text = name .. ": " .. (state[key] and "ON" or "OFF")
		b.BackgroundColor3 = state[key] and Color3.fromRGB(40, 130, 80) or Color3.fromRGB(45, 45, 55)
	end
	b.Activated:Connect(function()
		state[key] = not state[key]
		refresh()
		if onChange then
			onChange(state[key])
		end
	end)
	refresh()
end

local function stepper(name, key, step, minValue, maxValue)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 34),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, list)
	local text = label(row, "", UDim2.new(1, -80, 1, 0), UDim2.fromOffset(40, 0))
	local minus = button(row, "-", UDim2.fromOffset(36, 34))
	local plus = button(row, "+", UDim2.fromOffset(36, 34), UDim2.new(1, -36, 0, 0))
	local function change(delta)
		state[key] = math.clamp(state[key] + delta, minValue, maxValue)
		text.Text = name .. ": " .. state[key]
	end
	minus.Activated:Connect(function()
		change(-step)
	end)
	plus.Activated:Connect(function()
		change(step)
	end)
	change(0)
end

-- NPC tracking and ESP
local npcs = {}
local marks = {}

local function clearMark(model)
	local mark = marks[model]
	if mark then
		mark.highlight:Destroy()
		mark.box:Destroy()
		marks[model] = nil
	end
end

local function addMark(model, root)
	local highlight = new("Highlight", {
		Adornee = model,
		FillColor = Color3.fromRGB(255, 60, 60),
		FillTransparency = 0.6,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
	}, gui)
	local box = new("BoxHandleAdornment", {
		Adornee = root,
		Size = root.Size,
		Color3 = Color3.fromRGB(0, 255, 255),
		Transparency = 0.7,
		AlwaysOnTop = true,
		ZIndex = 1,
	}, gui)
	marks[model] = { highlight = highlight, box = box }
end

local function scan()
	local found = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Humanoid") and obj.Health > 0 then
			local model = obj.Parent
			if model and model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
				local head = model:FindFirstChild("Head")
				local root = model:FindFirstChild("HumanoidRootPart")
				if head and root then
					found[model] = { humanoid = obj, head = head, root = root }
				end
			end
		end
	end
	npcs = found

	for model in pairs(marks) do
		if not state.esp or not found[model] then
			clearMark(model)
		end
	end
	if state.esp then
		for model, data in pairs(found) do
			if not marks[model] then
				addMark(model, data.root)
			end
		end
	end
end

toggle("InfiniteJump", "jump")
toggle("AimBot (bots)", "aim")
toggle("Silent", "silent")
stepper("Velocidad", "speed", 1, AIM_SPEED_MIN, AIM_SPEED_MAX)
toggle("Círculo FOV", "circle")
stepper("Radio", "fov", 20, FOV_MIN, FOV_MAX)
toggle("ESP + Hitbox (bots)", "esp", scan)

-- Status line and fire button for silent mode
local status = label(gui, "", UDim2.fromOffset(260, 24), UDim2.new(0.5, -130, 0, 8))
status.TextStrokeTransparency = 0.3
status.Visible = false

local fire = button(gui, "FIRE", UDim2.fromOffset(70, 70), UDim2.new(1, -90, 0.45, 0))
round(fire, UDim.new(1, 0))
fire.Visible = false

-- FOV circle, centered and never larger than the screen
local circle = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1,
	Visible = false,
}, gui)
round(circle, UDim.new(1, 0))
new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }, circle)

-- Floating button, draggable and clamped to the screen
local float = button(gui, "J67", UDim2.fromOffset(52, 52), UDim2.fromOffset(20, 100))
float.Visible = false
float.ZIndex = 10

local dragInput, dragStart, startPos
local dragged = false

local function clampFloat(x, y)
	local screen = gui.AbsoluteSize
	local size = float.AbsoluteSize
	float.Position = UDim2.fromOffset(
		math.clamp(x, 0, math.max(0, screen.X - size.X)),
		math.clamp(y, 0, math.max(0, screen.Y - size.Y))
	)
end

float.InputBegan:Connect(function(io)
	if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
		dragInput = io
		dragStart = io.Position
		startPos = float.Position
		dragged = false
	end
end)

UserInputService.InputChanged:Connect(function(io)
	if not dragInput then
		return
	end
	local isTouch = io == dragInput
	local isMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
		and io.UserInputType == Enum.UserInputType.MouseMovement
	if isTouch or isMouse then
		local delta = io.Position - dragStart
		if delta.Magnitude > 8 then
			dragged = true
		end
		clampFloat(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
	end
end)

UserInputService.InputEnded:Connect(function(io)
	if dragInput and io.UserInputType == dragInput.UserInputType then
		dragInput = nil
	end
end)

gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	clampFloat(float.Position.X.Offset, float.Position.Y.Offset)
end)

float.Activated:Connect(function()
	if not dragged then
		menu.Visible = not menu.Visible
	end
end)

close.Activated:Connect(function()
	menu.Visible = false
end)

enter.Activated:Connect(function()
	if input.Text == PASSWORD then
		login:Destroy()
		menu.Visible = true
		float.Visible = true
	else
		input.Text = ""
		input.PlaceholderText = "Contraseña incorrecta"
	end
end)

UserInputService.JumpRequest:Connect(function()
	if not state.jump then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

local function isVisible(camera, model, part)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character }
	local origin = camera.CFrame.Position
	local hit = workspace:Raycast(origin, part.Position - origin, params)
	return not hit or hit.Instance:IsDescendantOf(model)
end

local function findTarget(camera, radius)
	local center = camera.ViewportSize / 2
	local best, bestHumanoid, bestDistance = nil, nil, radius
	for model, data in pairs(npcs) do
		if data.head.Parent and data.humanoid.Health > 0 then
			local point, onScreen = camera:WorldToViewportPoint(data.head.Position)
			local distance = (Vector2.new(point.X, point.Y) - center).Magnitude
			if onScreen and distance <= bestDistance and isVisible(camera, model, data.head) then
				best, bestHumanoid, bestDistance = data.head, data.humanoid, distance
			end
		end
	end
	return best, bestHumanoid
end

-- Silent: hits the target inside the circle without moving the camera
fire.Activated:Connect(function()
	local camera = workspace.CurrentCamera
	local remote = ReplicatedStorage:FindFirstChild("J67Shoot")
	if not camera or not remote then
		return
	end
	local screen = camera.ViewportSize
	local radius = math.min(state.fov, screen.X / 2, screen.Y / 2)
	local _, humanoid = findTarget(camera, radius)
	if humanoid then
		remote:FireServer(humanoid)
	end
end)

RunService:BindToRenderStep("Jostin67Aim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local screen = camera.ViewportSize
	local radius = math.min(state.fov, screen.X / 2, screen.Y / 2)
	circle.Size = UDim2.fromOffset(radius * 2, radius * 2)
	circle.Visible = state.circle and float.Visible

	status.Visible = float.Visible and state.aim
	status.Text = (state.silent and "Silent" or "Normal") .. " | Velocidad: " .. state.speed
	fire.Visible = float.Visible and state.aim and state.silent

	if state.aim and not state.silent then
		local target = findTarget(camera, radius)
		if target then
			local goal = CFrame.lookAt(camera.CFrame.Position, target.Position)
			camera.CFrame = camera.CFrame:Lerp(goal, 1 - math.exp(-state.speed * dt))
		end
	end
end)

task.spawn(function()
	while gui.Parent do
		scan()
		task.wait(NPC_SCAN_SECONDS)
	end
end)
