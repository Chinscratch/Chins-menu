--[[
	=====================================================================
	  CHIN'S MENU  v2.0
	  Made by chinscratch
	=====================================================================
	One LocalScript. Put it in StarterPlayer > StarterPlayerScripts.
	It builds the whole menu by itself.

	DEFAULT CONTROLS  (you can change the keys in the Settings tab)
	  RightShift ........ show / hide the menu (or tap the "C" button)
	  F ................. fly
	  N ................. noclip
	  P ................. freecam
	  Hold Right Click .. aimbot (when it's turned on)
	  Click ............. teleport (when the Teleport Gun is on)
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local StarterPlayer = game:GetService("StarterPlayer")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local rng = Random.new()

---------------------------------------------------------------------------
-- SETTINGS YOU MIGHT WANT TO CHANGE
---------------------------------------------------------------------------
local MENU_NAME_1, MENU_NAME_2 = "CHIN'S", "MENU"
local CREATOR = "chinscratch"
local VERSION = "2.0"
local RANK_NAME = "ADMIN"

local KEYBINDS = {
	TogglePanel = Enum.KeyCode.RightShift,
	Fly = Enum.KeyCode.F,
	Noclip = Enum.KeyCode.N,
	Freecam = Enum.KeyCode.P,
}

local PANEL_W, PANEL_H = 700, 500

---------------------------------------------------------------------------
-- THEME  (every color in the menu comes from Accent + Background)
---------------------------------------------------------------------------
local DEFAULT_ACCENT = Color3.fromRGB(255, 36, 60)
local DEFAULT_BG = Color3.fromRGB(10, 10, 12)

local Theme = { Accent = DEFAULT_ACCENT, Background = DEFAULT_BG }
local T = {
	White = Color3.new(1, 1, 1),
	Black = Color3.new(0, 0, 0),
	Font = Enum.Font.GothamBold,
	FontMed = Enum.Font.GothamMedium,
	FontReg = Enum.Font.Gotham,
}

local function rebuildPalette()
	local a, bg = Theme.Accent, Theme.Background
	local white, black = T.White, T.Black
	T.Accent = a
	T.AccentGlow = a:Lerp(white, 0.3)
	T.AccentDark = a:Lerp(black, 0.55)
	T.Bg = bg
	T.BgTint = bg:Lerp(a, 0.12)
	T.Selected = bg:Lerp(a, 0.22)

	local brightness = bg.R * 0.299 + bg.G * 0.587 + bg.B * 0.114
	if brightness > 0.55 then
		-- light background: use dark text
		T.Text = Color3.fromRGB(22, 22, 28)
		T.SubText = Color3.fromRGB(85, 80, 88)
		T.Dim = Color3.fromRGB(130, 125, 132)
		T.Row = bg:Lerp(black, 0.06)
		T.RowHover = bg:Lerp(black, 0.1):Lerp(a, 0.06)
		T.Stroke = bg:Lerp(black, 0.15):Lerp(a, 0.15)
		T.Off = bg:Lerp(black, 0.22)
	else
		T.Text = Color3.fromRGB(238, 238, 242)
		T.SubText = Color3.fromRGB(150, 140, 146)
		T.Dim = Color3.fromRGB(95, 85, 90)
		T.Row = bg:Lerp(white, 0.045)
		T.RowHover = bg:Lerp(white, 0.07):Lerp(a, 0.06)
		T.Stroke = bg:Lerp(white, 0.09):Lerp(a, 0.12)
		T.Off = bg:Lerp(white, 0.17)
	end
end
rebuildPalette()

-- objects remember which theme color they use, so the whole menu can be recolored live
local bindings = {}
local themeHooks = {}

local function bind(obj, prop, key)
	local entry = bindings[obj]
	if not entry then
		entry = {}
		bindings[obj] = entry
		obj.Destroying:Connect(function()
			bindings[obj] = nil
		end)
	end
	entry[prop] = key
	obj[prop] = type(key) == "function" and key() or T[key]
end

local function onTheme(fn)
	table.insert(themeHooks, fn)
end

local function applyTheme()
	rebuildPalette()
	for obj, entry in pairs(bindings) do
		for prop, key in pairs(entry) do
			obj[prop] = type(key) == "function" and key() or T[key]
		end
	end
	for _, fn in ipairs(themeHooks) do
		fn()
	end
end

local themeDirty = false
local function requestTheme()
	themeDirty = true
end

---------------------------------------------------------------------------
-- STATE
---------------------------------------------------------------------------
local DEFAULT_WALKSPEED = StarterPlayer.CharacterWalkSpeed
local DEFAULT_JUMPHEIGHT = StarterPlayer.CharacterJumpHeight
local DEFAULT_GRAVITY = workspace.Gravity
local DEFAULT_FOV = camera.FieldOfView

local State = {
	-- movement
	Fly = false,
	FlySpeed = 80,
	Noclip = false,
	InfJump = false,
	WalkSpeed = DEFAULT_WALKSPEED,
	JumpHeight = DEFAULT_JUMPHEIGHT,
	VehicleFly = false,
	VehicleSpeed = 120,
	TeleportGun = false,
	-- combat
	Aimbot = false,
	AimKey = "Hold Right Click",
	AimPart = "Head",
	AimFOV = 150,
	AimSmooth = 40,
	ShowFOV = true,
	ShowTarget = true,
	AimTeamCheck = false,
	AimWallCheck = false,
	AimNPCs = false,
	-- visuals
	ESP = false,
	ESPNames = false,
	Tracers = false,
	TeamColors = false,
	ESPColor = DEFAULT_ACCENT,
	Crosshair = false,
	Freecam = false,
	FreecamSpeed = 50,
	Fullbright = false,
	-- fun
	Tweak = false,
	TweakIntensity = 4,
	Jackhammer = false,
	JackSpeed = 15,
	JackHeight = 1.2,
	Spin = false,
	SpinSpeed = 20,
	Magnet = false,
	MagnetMode = "Ring Around You",
	MagnetRadius = 12,
	MagnetHeight = 0,
	MagnetSpin = 1,
	MagnetStrength = 60,
	MagnetMax = 100,
	-- players
	Spectate = false,
	-- settings
	MouseUnlock = false,
}

local Settings = {
	SwitchStyle = "Toggle",
	DragButton = false,
	Rainbow = false,
	Notifications = true,
	MenuScale = 1,
	AccentChoice = DEFAULT_ACCENT,
}

local walkTouched, jumpTouched = false, false
local selectedTarget = nil
local panelOpen = false

-- toggles that other code needs to flip (filled in when the pages are built)
local flyToggle, noclipToggle, spectateToggle, freecamToggle

---------------------------------------------------------------------------
-- UI HELPERS
---------------------------------------------------------------------------
local function create(className, props, children)
	local obj = Instance.new(className)
	local parent, theme
	if props then
		for k, v in pairs(props) do
			if k == "Parent" then
				parent = v
			elseif k == "Theme" then
				theme = v
			else
				obj[k] = v
			end
		end
	end
	if theme then
		for prop, key in pairs(theme) do
			bind(obj, prop, key)
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = obj
		end
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

local function tween(obj, time, goal, style, direction)
	local tw = TweenService:Create(
		obj,
		TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out),
		goal
	)
	tw:Play()
	return tw
end

local function animate(obj, time, goal, instant, style, direction)
	if instant then
		for k, v in pairs(goal) do
			obj[k] = v
		end
		return nil
	end
	return tween(obj, time, goal, style, direction)
end

local function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function round()
	return create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function stroke(color, thickness, transparency)
	local props = {
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}
	if typeof(color) == "Color3" then
		props.Color = color
	else
		props.Theme = { Color = color }
	end
	return create("UIStroke", props)
end

local function accentGradient(rotation)
	return create("UIGradient", {
		Rotation = rotation or 0,
		Theme = {
			Color = function()
				return ColorSequence.new(T.Accent, T.AccentDark)
			end,
		},
	})
end

local function label(props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or T.Font
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	if props.TextColor3 == nil then
		props.Theme = props.Theme or {}
		if props.Theme.TextColor3 == nil then
			props.Theme.TextColor3 = "Text"
		end
	end
	return create("TextLabel", props)
end

local function hex(color)
	return "#" .. color:ToHex():upper()
end

local function isClick(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- where an input is on the screen, in the same coordinates the menu uses
local function screenPos(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		local inset = GuiService:GetGuiInset()
		return Vector2.new(input.Position.X, input.Position.Y) + inset
	end
	return UserInputService:GetMouseLocation()
end

---------------------------------------------------------------------------
-- SCREEN GUI, LAYERS, NOTIFICATIONS
---------------------------------------------------------------------------
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("ChinsMenu")
if oldGui then
	oldGui:Destroy()
end

local gui = create("ScreenGui", {
	Name = "ChinsMenu",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 50,
	Parent = playerGui,
})

-- 3D effects (teleport gun laser, etc). Made by this script, so only you see them.
local fxFolder = workspace:FindFirstChild("ChinsMenuFX") or create("Folder", { Name = "ChinsMenuFX", Parent = workspace })

local tracerLayer = create("Frame", {
	Name = "Tracers",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 0,
	Parent = gui,
})
local aimLayer = create("Frame", {
	Name = "Aim",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 1,
	Parent = gui,
})
local toastHolder = create("Frame", {
	Name = "Toasts",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -16),
	Size = UDim2.fromOffset(290, 500),
	BackgroundTransparency = 1,
	ZIndex = 50,
	Parent = gui,
}, {
	create("UIListLayout", {
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

local toastCount = 0
local function notify(title, text, duration, force)
	if not Settings.Notifications and not force then
		return
	end
	duration = duration or 3.5
	toastCount += 1
	local slot = create("Frame", {
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		LayoutOrder = toastCount,
		Parent = toastHolder,
	})
	local card = create("Frame", {
		Position = UDim2.new(1, 40, 0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		Parent = slot,
	}, { corner(10), stroke(T.AccentDark, 1, 0) })
	create("Frame", {
		Position = UDim2.fromOffset(9, 10),
		Size = UDim2.new(0, 4, 1, -20),
		BackgroundColor3 = T.Accent,
		BorderSizePixel = 0,
		Parent = card,
	}, { corner(2) })
	label({
		Text = string.upper(tostring(title)),
		TextSize = 13,
		TextColor3 = T.Accent,
		Position = UDim2.fromOffset(24, 9),
		Size = UDim2.new(1, -34, 0, 16),
		Parent = card,
	})
	label({
		Text = tostring(text),
		Font = T.FontMed,
		TextSize = 12,
		TextColor3 = T.SubText,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(24, 27),
		Size = UDim2.new(1, -34, 0, 30),
		Parent = card,
	})
	local progress = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -1),
		Size = UDim2.new(1, -20, 0, 2),
		BackgroundColor3 = T.Accent,
		BorderSizePixel = 0,
		Parent = card,
	})
	tween(card, 0.45, { Position = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Back)
	tween(progress, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
	task.delay(duration, function()
		tween(card, 0.3, { Position = UDim2.new(1, 40, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In).Completed:Wait()
		tween(slot, 0.2, { Size = UDim2.new(1, 0, 0, 0) }).Completed:Wait()
		slot:Destroy()
	end)
end

---------------------------------------------------------------------------
-- CHARACTER HELPERS
---------------------------------------------------------------------------
local function getHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function applyMovement()
	local hum = getHumanoid()
	if not hum then
		return
	end
	if walkTouched then
		hum.WalkSpeed = State.WalkSpeed
	end
	if jumpTouched then
		hum.UseJumpPower = false
		hum.JumpHeight = State.JumpHeight
	end
end

local controls
task.spawn(function()
	local ok, module = pcall(function()
		local scripts = player:WaitForChild("PlayerScripts", 10)
		local playerModule = scripts and scripts:WaitForChild("PlayerModule", 10)
		return playerModule and require(playerModule)
	end)
	if ok and module then
		controls = module:GetControls()
	end
end)

local function keyDown(key)
	return UserInputService:IsKeyDown(key)
end

-- WASD as a vector: X = right, Z = back (so -Z is forward)
local function keyboardMove()
	if UserInputService:GetFocusedTextBox() then
		return Vector3.zero
	end
	local v = Vector3.zero
	if keyDown(Enum.KeyCode.W) or keyDown(Enum.KeyCode.Up) then v += Vector3.new(0, 0, -1) end
	if keyDown(Enum.KeyCode.S) or keyDown(Enum.KeyCode.Down) then v += Vector3.new(0, 0, 1) end
	if keyDown(Enum.KeyCode.A) or keyDown(Enum.KeyCode.Left) then v += Vector3.new(-1, 0, 0) end
	if keyDown(Enum.KeyCode.D) or keyDown(Enum.KeyCode.Right) then v += Vector3.new(1, 0, 0) end
	return v
end

local function getMoveVector()
	local v = keyboardMove()
	if v.Magnitude > 0 then
		return v
	end
	if controls then
		local ok, vec = pcall(controls.GetMoveVector, controls)
		if ok and typeof(vec) == "Vector3" then
			return vec
		end
	end
	return Vector3.zero
end

local function verticalInput(allowSpace)
	if UserInputService:GetFocusedTextBox() then
		return 0
	end
	local up = 0
	if keyDown(Enum.KeyCode.E) or (allowSpace and keyDown(Enum.KeyCode.Space)) then
		up += 1
	end
	if keyDown(Enum.KeyCode.Q) or keyDown(Enum.KeyCode.LeftControl) then
		up -= 1
	end
	return up
end

---------------------------------------------------------------------------
-- FLY
---------------------------------------------------------------------------
local fly = {}

local function stopFly()
	if fly.conn then fly.conn:Disconnect() end
	if fly.velocity then fly.velocity:Destroy() end
	if fly.align then fly.align:Destroy() end
	if fly.attachment then fly.attachment:Destroy() end
	fly = {}
	local hum = getHumanoid()
	if hum then
		hum.PlatformStand = false
		hum:ChangeState(Enum.HumanoidStateType.Freefall)
	end
end

local function startFly()
	stopFly()
	local root, hum = getRoot(), getHumanoid()
	if not root or not hum or hum.Health <= 0 then
		return
	end
	local attachment = create("Attachment", { Name = "ChinsFly", Parent = root })
	local velocity = create("LinearVelocity", {
		Attachment0 = attachment,
		RelativeTo = Enum.ActuatorRelativeTo.World,
		VelocityConstraintMode = Enum.VelocityConstraintMode.Vector,
		MaxForce = math.huge,
		VectorVelocity = Vector3.zero,
		Parent = root,
	})
	local align = create("AlignOrientation", {
		Attachment0 = attachment,
		Mode = Enum.OrientationAlignmentMode.OneAttachment,
		RigidityEnabled = true,
		CFrame = root.CFrame.Rotation,
		Parent = root,
	})
	hum.PlatformStand = true

	local current = Vector3.zero
	fly = { attachment = attachment, velocity = velocity, align = align }
	fly.conn = RunService.RenderStepped:Connect(function(dt)
		if not root.Parent then
			return
		end
		local cf = camera.CFrame
		local move, up = Vector3.zero, 0
		if not State.Freecam then
			move = getMoveVector()
			up = verticalInput(true)
			if hum.Jump then -- mobile jump button
				up = 1
			end
		end
		local dir = cf.RightVector * move.X + cf.LookVector * -move.Z + Vector3.yAxis * up
		if dir.Magnitude > 1 then
			dir = dir.Unit
		end
		current = current:Lerp(dir * State.FlySpeed, math.clamp(dt * 8, 0, 1))
		velocity.VectorVelocity = current

		local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		if look.Magnitude > 0.01 then
			local lean = math.clamp(-move.Z, -1, 1) * 25
			align.CFrame = CFrame.lookAt(Vector3.zero, look) * CFrame.Angles(math.rad(-lean), 0, 0)
		end
	end)
end

---------------------------------------------------------------------------
-- NOCLIP
---------------------------------------------------------------------------
local noclipConn
local changedParts = {}

local function setNoclip(on)
	if noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
	if on then
		noclipConn = RunService.Stepped:Connect(function()
			local char = player.Character
			if not char then
				return
			end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					changedParts[part] = true
					part.CanCollide = false
				end
			end
		end)
	else
		for part in pairs(changedParts) do
			if part.Parent then
				part.CanCollide = true
			end
		end
		table.clear(changedParts)
	end
end

---------------------------------------------------------------------------
-- SPIN
---------------------------------------------------------------------------
local spin = {}

local function stopSpin()
	if spin.velocity then spin.velocity:Destroy() end
	if spin.attachment then spin.attachment:Destroy() end
	spin = {}
	local hum = getHumanoid()
	if hum then
		hum.AutoRotate = true
	end
end

local function startSpin()
	stopSpin()
	local root, hum = getRoot(), getHumanoid()
	if not root or not hum then
		return
	end
	spin.attachment = create("Attachment", { Name = "ChinsSpin", Parent = root })
	spin.velocity = create("AngularVelocity", {
		Attachment0 = spin.attachment,
		MaxTorque = math.huge,
		AngularVelocity = Vector3.new(0, State.SpinSpeed, 0),
		RelativeTo = Enum.ActuatorRelativeTo.World,
		Parent = root,
	})
	hum.AutoRotate = false
end

---------------------------------------------------------------------------
-- TWEAK OUT + JACKHAMMER (shake the character every frame)
---------------------------------------------------------------------------
local fxOffset = Vector3.zero
local fxRotation = CFrame.identity
local motorCache = { char = nil, motors = {} }

local function getMotors(char)
	if motorCache.char ~= char then
		motorCache.char = char
		motorCache.motors = {}
		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("Motor6D") and obj.Name ~= "Root" and obj.Name ~= "RootJoint" then
				table.insert(motorCache.motors, obj)
			end
		end
	end
	return motorCache.motors
end

local function rand(a, b)
	return rng:NextNumber(a, b)
end

RunService.Stepped:Connect(function()
	local char, root = player.Character, getRoot()
	if not char or not root then
		fxOffset, fxRotation = Vector3.zero, CFrame.identity
		return
	end
	if not State.Tweak and not State.Jackhammer and fxOffset == Vector3.zero and fxRotation == CFrame.identity then
		return
	end

	local newOffset, newRotation = Vector3.zero, CFrame.identity
	if State.Tweak then
		local a = State.TweakIntensity
		newOffset += Vector3.new(rand(-0.12, 0.12) * a, rand(-0.25, 0.25) * a, rand(-0.12, 0.12) * a)
		newRotation = CFrame.Angles(rand(-0.08, 0.08) * a, rand(-0.25, 0.25) * a, rand(-0.08, 0.08) * a)
		for _, motor in ipairs(getMotors(char)) do
			if motor.Parent then
				motor.Transform = CFrame.Angles(rand(-0.3, 0.3) * a, rand(-0.3, 0.3) * a, rand(-0.3, 0.3) * a)
			end
		end
	end
	if State.Jackhammer then
		local wave = math.sin(os.clock() * State.JackSpeed * math.pi * 2)
		newOffset += Vector3.new(0, wave * State.JackHeight, 0)
	end

	-- undo last frame's shake, then add this frame's
	local base = (root.CFrame - fxOffset) * fxRotation:Inverse()
	root.CFrame = (base * newRotation) + newOffset
	fxOffset, fxRotation = newOffset, newRotation
end)

---------------------------------------------------------------------------
-- VEHICLE FLY
---------------------------------------------------------------------------
local vfly = {}
local vflyConn

local function vflyCleanup()
	if vfly.velocity then vfly.velocity:Destroy() end
	if vfly.align then vfly.align:Destroy() end
	if vfly.attachment then vfly.attachment:Destroy() end
	vfly = {}
end

local function setVehicleFly(on)
	if vflyConn then
		vflyConn:Disconnect()
		vflyConn = nil
	end
	vflyCleanup()
	if not on then
		return
	end
	local warned = false
	vflyConn = RunService.RenderStepped:Connect(function(dt)
		local hum = getHumanoid()
		local seat = hum and hum.SeatPart
		if not seat then
			if vfly.root then
				vflyCleanup()
			end
			if not warned then
				warned = true
				notify("Vehicle Fly", "Sit in a vehicle and it will start flying.")
			end
			return
		end
		warned = false

		local root = seat.AssemblyRootPart or seat
		if vfly.root ~= root then
			vflyCleanup()
			vfly.root = root
			vfly.current = Vector3.zero
			-- line the attachment up with the seat so the car faces the way you look
			vfly.attachment = create("Attachment", {
				Name = "ChinsVehicleFly",
				CFrame = root.CFrame:ToObjectSpace(seat.CFrame).Rotation,
				Parent = root,
			})
			vfly.velocity = create("LinearVelocity", {
				Attachment0 = vfly.attachment,
				RelativeTo = Enum.ActuatorRelativeTo.World,
				VelocityConstraintMode = Enum.VelocityConstraintMode.Vector,
				MaxForce = math.huge,
				VectorVelocity = Vector3.zero,
				Parent = root,
			})
			vfly.align = create("AlignOrientation", {
				Attachment0 = vfly.attachment,
				Mode = Enum.OrientationAlignmentMode.OneAttachment,
				MaxTorque = math.huge,
				Responsiveness = 30,
				CFrame = seat.CFrame.Rotation,
				Parent = root,
			})
		end

		local cf = camera.CFrame
		local move = State.Freecam and Vector3.zero or getMoveVector()
		local up = State.Freecam and 0 or verticalInput(false)
		local dir = cf.LookVector * -move.Z + cf.RightVector * move.X + Vector3.yAxis * up
		if dir.Magnitude > 1 then
			dir = dir.Unit
		end
		vfly.current = vfly.current:Lerp(dir * State.VehicleSpeed, math.clamp(dt * 4, 0, 1))
		vfly.velocity.VectorVelocity = vfly.current
		vfly.align.CFrame = CFrame.lookAt(Vector3.zero, cf.LookVector)
	end)
end

---------------------------------------------------------------------------
-- SPECTATE
---------------------------------------------------------------------------
local function updateSpectate()
	if State.Freecam then
		return
	end
	local subject
	if State.Spectate and selectedTarget and selectedTarget.Character then
		subject = selectedTarget.Character:FindFirstChildOfClass("Humanoid")
	end
	camera.CameraSubject = subject or getHumanoid()
end

---------------------------------------------------------------------------
-- FREECAM
---------------------------------------------------------------------------
local freecam = {}

local function stopFreecam()
	if not freecam.active then
		return
	end
	RunService:UnbindFromRenderStep("ChinsFreecam")
	camera.CameraType = Enum.CameraType.Custom
	if controls then
		pcall(controls.Enable, controls)
	end
	if freecam.anchoredRoot and freecam.anchoredRoot.Parent then
		freecam.anchoredRoot.Anchored = false
	end
	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	freecam = {}
	updateSpectate()
end

local function startFreecam()
	stopFreecam()
	local cf = camera.CFrame
	local pitch, yaw = cf:ToEulerAnglesYXZ()
	freecam = { active = true, pos = cf.Position, pitch = pitch, yaw = yaw }

	camera.CameraType = Enum.CameraType.Scriptable
	if controls then
		pcall(controls.Disable, controls)
	end
	local root = getRoot()
	if root and not root.Anchored then
		root.Anchored = true
		freecam.anchoredRoot = root
	end

	RunService:BindToRenderStep("ChinsFreecam", Enum.RenderPriority.Camera.Value + 2, function(dt)
		local rightHeld = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		local lockedByGame = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
		if rightHeld then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		elseif UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
		if rightHeld or lockedByGame then
			local delta = UserInputService:GetMouseDelta()
			freecam.yaw -= delta.X * 0.004
			freecam.pitch = math.clamp(freecam.pitch - delta.Y * 0.004, -1.5, 1.5)
		end

		local move = keyboardMove() + Vector3.new(0, verticalInput(true), 0)
		local speed = State.FreecamSpeed * (keyDown(Enum.KeyCode.LeftShift) and 3 or 1)
		local rotation = CFrame.fromEulerAnglesYXZ(freecam.pitch, freecam.yaw, 0)
		if move.Magnitude > 0 then
			freecam.pos += rotation:VectorToWorldSpace(move.Unit) * speed * dt
		end
		camera.CFrame = CFrame.new(freecam.pos) * rotation
	end)
end

---------------------------------------------------------------------------
-- MOUSE UNLOCKER
---------------------------------------------------------------------------
local mouseUnlockBound = false

local function setMouseUnlock(on)
	if mouseUnlockBound then
		RunService:UnbindFromRenderStep("ChinsMouseUnlock")
		mouseUnlockBound = false
	end
	if on then
		mouseUnlockBound = true
		RunService:BindToRenderStep("ChinsMouseUnlock", Enum.RenderPriority.Last.Value, function()
			if freecam.active and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
				return
			end
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = true
		end)
	end
end

---------------------------------------------------------------------------
-- TELEPORT GUN
---------------------------------------------------------------------------
local tpGun = {}
local tpParams = RaycastParams.new()
tpParams.FilterType = Enum.RaycastFilterType.Exclude

local function tpRaycast(point)
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	tpParams.FilterDescendantsInstances = { player.Character, fxFolder }
	local result = workspace:Raycast(ray.Origin, ray.Direction * 2000, tpParams)
	if result then
		return result.Position, result.Normal
	end
	return ray.Origin + ray.Direction * 300, nil
end

local function fxPart(props)
	props.Anchored = true
	props.CanCollide = false
	props.CanQuery = false
	props.CanTouch = false
	props.CastShadow = false
	props.Material = Enum.Material.Neon
	props.Parent = fxFolder
	return create("Part", props)
end

local function setTeleportGun(on)
	if tpGun.conn then tpGun.conn:Disconnect() end
	for _, key in ipairs({ "beam", "dot", "ring" }) do
		if tpGun[key] then
			tpGun[key]:Destroy()
		end
	end
	tpGun = {}
	if not on then
		return
	end

	tpGun.beam = fxPart({ Name = "Beam", Size = Vector3.new(0.12, 0.12, 1), Transparency = 0.25, Theme = { Color = "Accent" } })
	tpGun.dot = fxPart({ Name = "Dot", Shape = Enum.PartType.Ball, Size = Vector3.one, Theme = { Color = "AccentGlow" } })
	tpGun.ring = fxPart({
		Name = "Ring",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.05, 3.5, 3.5),
		Transparency = 0.5,
		Theme = { Color = "Accent" },
	})

	tpGun.conn = RunService.RenderStepped:Connect(function()
		local char, root = player.Character, getRoot()
		local visible = char ~= nil and root ~= nil and not State.Freecam
		tpGun.beam.Transparency = visible and 0.25 or 1
		tpGun.dot.Transparency = visible and 0 or 1
		if not visible then
			tpGun.ring.Transparency = 1
			return
		end

		local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root
		local origin = hand.Position
		local hit, normal = tpRaycast(UserInputService:GetMouseLocation())
		local dist = (hit - origin).Magnitude
		if dist > 0.05 then
			tpGun.beam.Size = Vector3.new(0.12, 0.12, dist)
			tpGun.beam.CFrame = CFrame.lookAt(origin, hit) * CFrame.new(0, 0, -dist / 2)
		end
		local pulse = 0.8 + math.sin(os.clock() * 8) * 0.15
		tpGun.dot.Size = Vector3.one * pulse
		tpGun.dot.CFrame = CFrame.new(hit)
		if normal then
			tpGun.ring.Transparency = 0.5
			tpGun.ring.CFrame = CFrame.lookAt(hit, hit + normal)
				* CFrame.Angles(0, math.rad(90), 0)
				* CFrame.Angles(os.clock() * 2, 0, 0)
		else
			tpGun.ring.Transparency = 1
		end
	end)
end

local function teleportGunFire(point)
	local char, root = player.Character, getRoot()
	if not char or not root then
		return
	end
	local hit, normal = tpRaycast(point)
	local destination = hit + (normal or Vector3.yAxis) * 0.5 + Vector3.new(0, 3, 0)
	char:PivotTo(CFrame.new(destination) * root.CFrame.Rotation)

	local flash = fxPart({
		Shape = Enum.PartType.Ball,
		Size = Vector3.one,
		CFrame = CFrame.new(hit),
		Transparency = 0.2,
		Color = T.AccentGlow,
	})
	tween(flash, 0.45, { Size = Vector3.one * 9, Transparency = 1 }).Completed:Connect(function()
		flash:Destroy()
	end)
end

---------------------------------------------------------------------------
-- PART MAGNET
---------------------------------------------------------------------------
local MAGNET_SHAPES = {
	"Ring Around You",
	"Straight To You",
	"Above You (Halo)",
	"Below You (Floor)",
	"Tornado",
	"Orbit Sphere",
	"Wall In Front",
}

local Magnet = { parts = {}, count = 0, scanTimer = 0 }

local function magnetRelease(part)
	local m = Magnet.parts[part]
	if m then
		m.attachment:Destroy()
		m.align:Destroy()
		Magnet.parts[part] = nil
		Magnet.count -= 1
	end
end

local function magnetReleaseAll()
	for part in pairs(Magnet.parts) do
		magnetRelease(part)
	end
	Magnet.count = 0
end

local function isCharacterPart(part)
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") then
			return true
		end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return false
end

local function magnetScan()
	for part in pairs(Magnet.parts) do
		if not part.Parent or part.Anchored or part.AssemblyRootPart ~= part then
			magnetRelease(part)
		end
	end
	while Magnet.count > State.MagnetMax do
		local part = next(Magnet.parts)
		magnetRelease(part)
	end

	local myRoot = getRoot()
	local myAssembly = myRoot and myRoot.AssemblyRootPart
	for _, obj in ipairs(workspace:GetDescendants()) do
		if Magnet.count >= State.MagnetMax then
			break
		end
		if
			obj:IsA("BasePart")
			and not obj.Anchored
			and not Magnet.parts[obj]
			and obj.AssemblyRootPart == obj
			and obj ~= myAssembly
			and not obj:IsDescendantOf(fxFolder)
			and not isCharacterPart(obj)
		then
			local attachment = create("Attachment", { Name = "ChinsMagnet", Parent = obj })
			local align = create("AlignPosition", {
				Mode = Enum.PositionAlignmentMode.OneAttachment,
				Attachment0 = attachment,
				MaxForce = math.huge,
				MaxVelocity = 250,
				Responsiveness = State.MagnetStrength,
				Position = obj.Position,
				Parent = obj,
			})
			Magnet.parts[obj] = { attachment = attachment, align = align, index = 0 }
			Magnet.count += 1
		end
	end

	local i = 0
	for _, m in pairs(Magnet.parts) do
		i += 1
		m.index = i
	end
end

local function magnetTarget(i, n, t, rootCF)
	local pos = rootCF.Position
	local R, H = State.MagnetRadius, State.MagnetHeight
	local frac = (i - 1) / math.max(n, 1)
	local angle = frac * math.pi * 2 + t
	local mode = State.MagnetMode

	if mode == "Straight To You" then
		return pos + Vector3.new(0, H, 0)
	elseif mode == "Above You (Halo)" then
		local r = R * 0.6
		return pos + Vector3.new(math.cos(angle) * r, 8 + H, math.sin(angle) * r)
	elseif mode == "Below You (Floor)" then
		local side = math.ceil(math.sqrt(n))
		local gx, gz = (i - 1) % side, math.floor((i - 1) / side)
		local spacing = math.max(R / side * 2, 2)
		return pos + Vector3.new((gx - side / 2) * spacing, -5 + H, (gz - side / 2) * spacing)
	elseif mode == "Tornado" then
		local r = 2 + frac * R
		local a = t * 3 + frac * 14
		return pos + Vector3.new(math.cos(a) * r, frac * R * 2 - 3 + H, math.sin(a) * r)
	elseif mode == "Orbit Sphere" then
		local y = 1 - 2 * frac
		local r = math.sqrt(math.max(1 - y * y, 0))
		local theta = i * 2.39996 + t
		return pos + Vector3.new(math.cos(theta) * r, y, math.sin(theta) * r) * R + Vector3.new(0, H, 0)
	elseif mode == "Wall In Front" then
		local side = math.ceil(math.sqrt(n))
		local gx, gy = (i - 1) % side, math.floor((i - 1) / side)
		return (rootCF * CFrame.new((gx - side / 2) * 3, gy * 3 - 2 + H, -R)).Position
	end
	-- Ring Around You
	return pos + Vector3.new(math.cos(angle) * R, H, math.sin(angle) * R)
end

RunService.Heartbeat:Connect(function(dt)
	if not State.Magnet then
		return
	end
	Magnet.scanTimer += dt
	if Magnet.scanTimer >= 1.5 then
		Magnet.scanTimer = 0
		magnetScan()
	end
	local root = getRoot()
	if not root then
		return
	end
	local flatCF = CFrame.new(root.Position) * CFrame.fromEulerAnglesYXZ(0, select(2, root.CFrame:ToEulerAnglesYXZ()), 0)
	local t = os.clock() * State.MagnetSpin
	local n = Magnet.count
	for _, m in pairs(Magnet.parts) do
		m.align.Position = magnetTarget(m.index, n, t, flatCF)
		m.align.Responsiveness = State.MagnetStrength
	end
end)

---------------------------------------------------------------------------
-- FLING
---------------------------------------------------------------------------
local flinging = false

local function flingPlayer(target)
	if flinging then
		return
	end
	local char, root, hum = player.Character, getRoot(), getHumanoid()
	local theirRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if not (char and root and hum and theirRoot) then
		notify("Fling", "Can't reach that player right now.")
		return
	end
	if target == player then
		notify("Fling", "You can't fling yourself!")
		return
	end

	flinging = true
	local startCF = root.CFrame
	local hadFly, hadNoclip = State.Fly, State.Noclip
	if hadFly then stopFly() end
	if hadNoclip then setNoclip(false) end

	-- make ourselves super heavy so we hit harder
	local oldProps = {}
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			oldProps[part] = part.CustomPhysicalProperties or false
			part.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
		end
	end

	local attachment = create("Attachment", { Name = "ChinsFling", Parent = root })
	local spinner = create("AngularVelocity", {
		Attachment0 = attachment,
		MaxTorque = math.huge,
		AngularVelocity = Vector3.new(0, 20000, 0),
		RelativeTo = Enum.ActuatorRelativeTo.World,
		Parent = root,
	})
	hum.PlatformStand = true

	local endTime = os.clock() + 2.5
	local flung = false
	while os.clock() < endTime and theirRoot.Parent and root.Parent do
		local predicted = theirRoot.Position + theirRoot.AssemblyLinearVelocity * 0.1
		root.CFrame = CFrame.new(predicted) * root.CFrame.Rotation
		root.AssemblyLinearVelocity = Vector3.zero
		if theirRoot.AssemblyLinearVelocity.Magnitude > 250 then
			flung = true
			break
		end
		RunService.Heartbeat:Wait()
	end

	spinner:Destroy()
	attachment:Destroy()
	for part, props in pairs(oldProps) do
		if part.Parent then
			part.CustomPhysicalProperties = props or nil
		end
	end
	for _ = 1, 6 do
		if not root.Parent then
			break
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = startCF
		RunService.Heartbeat:Wait()
	end
	hum.PlatformStand = false
	hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	if hadNoclip then setNoclip(true) end
	if hadFly then startFly() end
	flinging = false
	notify("Fling", flung and ("Sent " .. target.DisplayName .. " flying!") or "Done. If they didn't fly, try again.")
end

---------------------------------------------------------------------------
-- FULLBRIGHT
---------------------------------------------------------------------------
local savedLighting

local function applyFullbright()
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(180, 180, 180)
	Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 1e6
	for _, obj in ipairs(Lighting:GetChildren()) do
		if obj:IsA("Atmosphere") then
			obj.Density = 0
			obj.Haze = 0
		end
	end
end

local function setFullbright(on)
	if on then
		if not savedLighting then
			savedLighting = {
				Brightness = Lighting.Brightness,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient,
				GlobalShadows = Lighting.GlobalShadows,
				FogEnd = Lighting.FogEnd,
				Atmospheres = {},
			}
			for _, obj in ipairs(Lighting:GetChildren()) do
				if obj:IsA("Atmosphere") then
					savedLighting.Atmospheres[obj] = { obj.Density, obj.Haze }
				end
			end
		end
		task.spawn(function()
			while State.Fullbright do
				applyFullbright()
				task.wait(0.5)
			end
		end)
	elseif savedLighting then
		for key, value in pairs(savedLighting) do
			if key ~= "Atmospheres" then
				Lighting[key] = value
			end
		end
		for atmo, values in pairs(savedLighting.Atmospheres) do
			if atmo.Parent then
				atmo.Density, atmo.Haze = values[1], values[2]
			end
		end
		savedLighting = nil
	end
end

---------------------------------------------------------------------------
-- ESP
---------------------------------------------------------------------------
local ESP = {}

local function espOn()
	return State.ESP or State.ESPNames or State.Tracers
end

local function espColor(plr)
	if State.TeamColors and plr.Team then
		return plr.TeamColor.Color
	end
	return State.ESPColor
end

local function removeESP(plr)
	local e = ESP[plr]
	if not e then
		return
	end
	for _, key in ipairs({ "Highlight", "Tag", "Tracer" }) do
		if e[key] then
			e[key]:Destroy()
		end
	end
	ESP[plr] = nil
end

local function buildESP(plr)
	removeESP(plr)
	if plr == player or not espOn() then
		return
	end
	local char = plr.Character
	if not char then
		return
	end
	local color = espColor(plr)
	local e = {}

	if State.ESP then
		e.Highlight = create("Highlight", {
			Name = "ChinsESP",
			Adornee = char,
			FillColor = color,
			FillTransparency = 0.65,
			OutlineColor = T.White,
			OutlineTransparency = 0.1,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			Parent = char,
		})
	end

	if State.ESPNames then
		local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if head then
			e.Tag = create("BillboardGui", {
				Name = "ChinsTag",
				Adornee = head,
				AlwaysOnTop = true,
				Size = UDim2.fromOffset(200, 46),
				StudsOffset = Vector3.new(0, 2.8, 0),
				LightInfluence = 0,
				Parent = head,
			})
			label({
				Text = plr.DisplayName,
				TextSize = 14,
				TextColor3 = T.White,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextStrokeTransparency = 0.4,
				Size = UDim2.new(1, 0, 0, 16),
				Parent = e.Tag,
			})
			e.Info = label({
				Text = "",
				Font = T.FontMed,
				TextSize = 11,
				TextColor3 = color,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextStrokeTransparency = 0.5,
				Position = UDim2.fromOffset(0, 17),
				Size = UDim2.new(1, 0, 0, 14),
				Parent = e.Tag,
			})
			local bar = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 35),
				Size = UDim2.fromOffset(70, 4),
				BackgroundColor3 = Color3.fromRGB(20, 20, 20),
				BorderSizePixel = 0,
				Parent = e.Tag,
			}, { round() })
			e.HP = create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(80, 255, 120),
				BorderSizePixel = 0,
				Parent = bar,
			}, { round() })
		end
	end

	if State.Tracers then
		e.Tracer = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Visible = false,
			Parent = tracerLayer,
		})
	end
	ESP[plr] = e
end

local function refreshESP()
	for _, plr in ipairs(Players:GetPlayers()) do
		if espOn() then
			buildESP(plr)
		else
			removeESP(plr)
		end
	end
end

local function recolorESP()
	for plr, e in pairs(ESP) do
		local color = espColor(plr)
		if e.Highlight then e.Highlight.FillColor = color end
		if e.Info then e.Info.TextColor3 = color end
		if e.Tracer then e.Tracer.BackgroundColor3 = color end
	end
end

local espTimer = 0
RunService.RenderStepped:Connect(function(dt)
	if not espOn() then
		return
	end
	espTimer += dt
	local updateText = espTimer >= 0.15
	if updateText then
		espTimer = 0
	end
	local myRoot = getRoot()
	local viewport = camera.ViewportSize

	for plr, e in pairs(ESP) do
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if root and hum then
			if updateText and e.Info then
				local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
				local godly = hum.MaxHealth == math.huge or hum.Health == math.huge
				local hp = godly and "GOD" or (math.floor(hum.Health) .. " HP")
				e.Info.Text = dist .. "m  •  " .. hp
				local pct = godly and 1 or math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				e.HP.Size = UDim2.fromScale(pct, 1)
				e.HP.BackgroundColor3 = Color3.fromRGB(255, 50, 60):Lerp(Color3.fromRGB(80, 255, 120), pct)
			end
			if e.Tracer then
				local pos, onScreen = camera:WorldToViewportPoint(root.Position)
				if onScreen then
					local from = Vector2.new(viewport.X / 2, viewport.Y - 8)
					local to = Vector2.new(pos.X, pos.Y)
					local delta = to - from
					e.Tracer.Visible = true
					e.Tracer.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
					e.Tracer.Size = UDim2.fromOffset(delta.Magnitude, 2)
					e.Tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
				else
					e.Tracer.Visible = false
				end
			end
		elseif e.Tracer then
			e.Tracer.Visible = false
		end
	end
end)

---------------------------------------------------------------------------
-- CROSSHAIR
---------------------------------------------------------------------------
local crosshair = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(30, 30),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = aimLayer,
})
for _, arm in ipairs({
	{ UDim2.new(0.5, 0, 0, 0), UDim2.fromOffset(2, 9), Vector2.new(0.5, 0) },
	{ UDim2.new(0.5, 0, 1, 0), UDim2.fromOffset(2, 9), Vector2.new(0.5, 1) },
	{ UDim2.new(0, 0, 0.5, 0), UDim2.fromOffset(9, 2), Vector2.new(0, 0.5) },
	{ UDim2.new(1, 0, 0.5, 0), UDim2.fromOffset(9, 2), Vector2.new(1, 0.5) },
}) do
	create("Frame", {
		Position = arm[1],
		Size = arm[2],
		AnchorPoint = arm[3],
		BorderSizePixel = 0,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = crosshair,
	}, { stroke(T.Black, 1, 0.5) })
end
create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(4, 4),
	BorderSizePixel = 0,
	Theme = { BackgroundColor3 = "AccentGlow" },
	Parent = crosshair,
}, { round() })

---------------------------------------------------------------------------
-- AIMBOT
---------------------------------------------------------------------------
local fovCircle = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = aimLayer,
}, { round() })
create("UIStroke", { Thickness = 1.5, Transparency = 0.3, Theme = { Color = "Accent" }, Parent = fovCircle })

local reticle = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(26, 26),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = aimLayer,
}, { corner(6) })
local reticleStroke = create("UIStroke", { Thickness = 2, Theme = { Color = "Accent" }, Parent = reticle })
create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(6, 6),
	BorderSizePixel = 0,
	Theme = { BackgroundColor3 = "AccentGlow" },
	Parent = reticle,
}, { round() })
local lockLabel = label({
	Text = "LOCKED",
	TextSize = 10,
	Theme = { TextColor3 = "AccentGlow" },
	TextStrokeTransparency = 0.4,
	TextXAlignment = Enum.TextXAlignment.Center,
	AnchorPoint = Vector2.new(0.5, 0),
	Size = UDim2.fromOffset(80, 12),
	Visible = false,
	Parent = aimLayer,
})
local aimLine = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	BorderSizePixel = 0,
	BackgroundTransparency = 0.4,
	Theme = { BackgroundColor3 = "Accent" },
	Visible = false,
	Parent = aimLayer,
})
local aimHighlight = create("Highlight", {
	Name = "ChinsAimTarget",
	FillTransparency = 1,
	OutlineTransparency = 0,
	DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
	Enabled = false,
	Theme = { OutlineColor = "AccentGlow" },
	Parent = fxFolder,
})

local aimTarget = nil
local npcCache, npcTimer = {}, 10
local aimParams = RaycastParams.new()
aimParams.FilterType = Enum.RaycastFilterType.Exclude

local Holder -- the menu window (made further down)

local function hideAimVisuals()
	fovCircle.Visible = false
	reticle.Visible = false
	lockLabel.Visible = false
	aimLine.Visible = false
	aimHighlight.Enabled = false
end

local function aimPartOf(model)
	if State.AimPart == "Torso" then
		return model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model:FindFirstChild("HumanoidRootPart")
	end
	return model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
end

local function canSee(part, model)
	if not State.AimWallCheck then
		return true
	end
	local origin = camera.CFrame.Position
	aimParams.FilterDescendantsInstances = { player.Character, model, fxFolder }
	return workspace:Raycast(origin, part.Position - origin, aimParams) == nil
end

local function aimCandidates()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local sameTeam = plr.Team ~= nil and plr.Team == player.Team
			if not (State.AimTeamCheck and sameTeam) then
				table.insert(list, plr.Character)
			end
		end
	end
	if State.AimNPCs then
		for _, model in ipairs(npcCache) do
			if model.Parent then
				table.insert(list, model)
			end
		end
	end
	return list
end

-- returns the screen position if this part is a good target, otherwise nil
local function targetScreenPos(part, center, radius)
	local model = part.Parent
	local hum = model and model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return nil
	end
	local sp, onScreen = camera:WorldToViewportPoint(part.Position)
	if not onScreen or sp.Z <= 0 then
		return nil
	end
	local screen = Vector2.new(sp.X, sp.Y)
	if (screen - center).Magnitude > radius or not canSee(part, model) then
		return nil
	end
	return screen
end

local function findAimTarget(center)
	local best, bestDist = nil, State.AimFOV
	for _, model in ipairs(aimCandidates()) do
		local part = aimPartOf(model)
		if part then
			local screen = targetScreenPos(part, center, State.AimFOV)
			if screen then
				local d = (screen - center).Magnitude
				if d < bestDist then
					best, bestDist = part, d
				end
			end
		end
	end
	return best
end

local function aimKeyHeld()
	if State.AimKey == "Always On" then
		return true
	elseif State.AimKey == "Hold Left Click" then
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	end
	return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
end

local function pointInMenu(point)
	if not panelOpen or not Holder then
		return false
	end
	local p, s = Holder.AbsolutePosition, Holder.AbsoluteSize
	return point.X >= p.X and point.X <= p.X + s.X and point.Y >= p.Y and point.Y <= p.Y + s.Y
end

RunService:BindToRenderStep("ChinsAimbot", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not State.Aimbot or State.Freecam then
		aimTarget = nil
		hideAimVisuals()
		return
	end

	if State.AimNPCs then
		npcTimer += dt
		if npcTimer >= 2 then
			npcTimer = 0
			npcCache = {}
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
					local model = obj.Parent
					if model ~= player.Character and not Players:GetPlayerFromCharacter(model) then
						table.insert(npcCache, model)
					end
				end
			end
		end
	end

	local center = UserInputService:GetMouseLocation()
	fovCircle.Visible = State.ShowFOV
	fovCircle.Position = UDim2.fromOffset(center.X, center.Y)
	fovCircle.Size = UDim2.fromOffset(State.AimFOV * 2, State.AimFOV * 2)

	local held = aimKeyHeld() and not pointInMenu(center)

	-- stick to the same target while aiming, otherwise pick the closest one
	if not (held and aimTarget and aimTarget.Parent and targetScreenPos(aimTarget, center, State.AimFOV * 1.5)) then
		aimTarget = findAimTarget(center)
	end

	if not aimTarget then
		reticle.Visible = false
		lockLabel.Visible = false
		aimLine.Visible = false
		aimHighlight.Enabled = false
		return
	end

	local sp = camera:WorldToViewportPoint(aimTarget.Position)
	local screen = Vector2.new(sp.X, sp.Y)
	local show = State.ShowTarget
	reticle.Visible = show
	reticle.Position = UDim2.fromOffset(screen.X, screen.Y)
	reticle.Rotation = (os.clock() * 120) % 360
	reticleStroke.Thickness = held and 3 or 2
	lockLabel.Visible = show and held
	lockLabel.Position = UDim2.fromOffset(screen.X, screen.Y + 18)
	aimHighlight.Enabled = show
	aimHighlight.Adornee = aimTarget.Parent

	local delta = screen - center
	aimLine.Visible = show and delta.Magnitude > 4
	aimLine.Position = UDim2.fromOffset((screen.X + center.X) / 2, (screen.Y + center.Y) / 2)
	aimLine.Size = UDim2.fromOffset(delta.Magnitude, 1)
	aimLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))

	if held then
		local goal = CFrame.lookAt(camera.CFrame.Position, aimTarget.Position)
		local smooth = State.AimSmooth / 100
		local alpha = 1 - smooth ^ (dt * 60)
		camera.CFrame = camera.CFrame:Lerp(goal, math.clamp(alpha, 0, 1))
	end
end)

---------------------------------------------------------------------------
-- MAIN WINDOW
---------------------------------------------------------------------------
Holder = create("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(PANEL_W, PANEL_H),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 10,
	Parent = gui,
})
local windowScale = create("UIScale", { Parent = Holder })

-- frees the mouse while the menu is open (great for first-person games)
local modalButton = create("TextButton", {
	Text = "",
	BackgroundTransparency = 1,
	Size = UDim2.fromOffset(0, 0),
	Modal = true,
	Parent = Holder,
})

for i, cfg in ipairs({ { 4, 0.82 }, { 12, 0.9 }, { 24, 0.95 } }) do
	create("Frame", {
		Name = "Glow" .. i,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, cfg[1] * 2, 1, cfg[1] * 2),
		BackgroundTransparency = cfg[2],
		BorderSizePixel = 0,
		ZIndex = 0,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = Holder,
	}, { corner(14 + cfg[1]) })
end

local Main = create("Frame", {
	Name = "Main",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = T.White,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 1,
	Parent = Holder,
}, {
	corner(14),
	create("UIGradient", {
		Rotation = 35,
		Theme = {
			Color = function()
				return ColorSequence.new({
					ColorSequenceKeypoint.new(0, T.Bg),
					ColorSequenceKeypoint.new(0.6, T.Bg),
					ColorSequenceKeypoint.new(1, T.BgTint),
				})
			end,
		},
	}),
})

local mainStroke = create("UIStroke", {
	Thickness = 2,
	Color = T.White,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Parent = Main,
})
local strokeGradient = create("UIGradient", {
	Theme = {
		Color = function()
			return ColorSequence.new({
				ColorSequenceKeypoint.new(0, T.AccentDark),
				ColorSequenceKeypoint.new(0.5, T.AccentGlow),
				ColorSequenceKeypoint.new(1, T.AccentDark),
			})
		end,
	},
	Parent = mainStroke,
})

-- TOP BAR ---------------------------------------------------------------
local Topbar = create("Frame", {
	Name = "Topbar",
	Size = UDim2.new(1, 0, 0, 56),
	BackgroundTransparency = 1,
	Parent = Main,
})

local logo = create("Frame", {
	Position = UDim2.fromOffset(16, 12),
	Size = UDim2.fromOffset(32, 32),
	BackgroundColor3 = T.White,
	Parent = Topbar,
}, { corner(8), accentGradient(45) })
local logoStroke = stroke("AccentGlow", 2, 0.5)
logoStroke.Parent = logo
label({
	Text = "C",
	TextSize = 20,
	TextColor3 = T.White,
	TextXAlignment = Enum.TextXAlignment.Center,
	Size = UDim2.fromScale(1, 1),
	Parent = logo,
})

local titleRow = create("Frame", {
	Position = UDim2.fromOffset(60, 11),
	Size = UDim2.fromOffset(340, 20),
	BackgroundTransparency = 1,
	Parent = Topbar,
}, {
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})
local titleText = label({
	Text = MENU_NAME_1,
	TextSize = 19,
	TextColor3 = T.White,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 20),
	LayoutOrder = 1,
	Parent = titleRow,
})
create("UIGradient", {
	Theme = {
		Color = function()
			return ColorSequence.new(T.AccentGlow, T.Accent)
		end,
	},
	Parent = titleText,
})
label({
	Text = MENU_NAME_2,
	TextSize = 19,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 20),
	LayoutOrder = 2,
	Parent = titleRow,
})
local chip = create("Frame", {
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 16),
	BackgroundColor3 = T.White,
	LayoutOrder = 3,
	Parent = titleRow,
}, {
	corner(4),
	accentGradient(0),
	create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
})
label({
	Text = RANK_NAME,
	TextSize = 10,
	TextColor3 = T.White,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromScale(0, 1),
	Parent = chip,
})
label({
	Text = "Welcome back, " .. player.DisplayName,
	Font = T.FontMed,
	TextSize = 12,
	Theme = { TextColor3 = "SubText" },
	Position = UDim2.fromOffset(60, 32),
	Size = UDim2.fromOffset(340, 14),
	Parent = Topbar,
})

local function topButton(text, xOffset)
	local b = create("TextButton", {
		Text = text,
		Font = T.Font,
		TextSize = 16,
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, xOffset, 0, 13),
		Size = UDim2.fromOffset(30, 30),
		Theme = { BackgroundColor3 = "Row", TextColor3 = "SubText" },
		Parent = Topbar,
	}, { corner(8) })
	local s = stroke("Stroke", 1, 0)
	s.Parent = b
	b.MouseEnter:Connect(function()
		tween(b, 0.2, { BackgroundColor3 = T.AccentDark, TextColor3 = T.White })
		tween(s, 0.2, { Color = T.Accent })
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.2, { BackgroundColor3 = T.Row, TextColor3 = T.SubText })
		tween(s, 0.2, { Color = T.Stroke })
	end)
	return b
end
local closeButton = topButton("×", -14)
local minimizeButton = topButton("–", -52)

create("Frame", {
	Position = UDim2.fromOffset(0, 56),
	Size = UDim2.new(1, 0, 0, 1),
	BorderSizePixel = 0,
	Theme = { BackgroundColor3 = "Accent" },
	Parent = Main,
}, {
	create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}),
})

-- drag the window by its top bar
local dragArea = create("Frame", {
	Size = UDim2.new(1, -100, 1, 0),
	BackgroundTransparency = 1,
	ZIndex = 5,
	Parent = Topbar,
})
local dragging, dragStart, startPos = false, nil, nil
dragArea.InputBegan:Connect(function(input)
	if isClick(input) then
		dragging, dragStart, startPos = true, input.Position, Holder.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and isMove(input) then
		local d = input.Position - dragStart
		Holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if isClick(input) then
		dragging = false
	end
end)

-- SIDEBAR -----------------------------------------------------------------
local Sidebar = create("Frame", {
	Position = UDim2.fromOffset(0, 57),
	Size = UDim2.new(0, 160, 1, -57),
	BackgroundTransparency = 1,
	Parent = Main,
})
create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 12),
	Size = UDim2.new(0, 1, 1, -24),
	BorderSizePixel = 0,
	Theme = { BackgroundColor3 = "Stroke" },
	Parent = Sidebar,
})
local tabList = create("ScrollingFrame", {
	Position = UDim2.fromOffset(10, 12),
	Size = UDim2.new(1, -20, 1, -70),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 0,
	Parent = Sidebar,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
})
local footerKeyLabel = label({
	Text = "",
	TextSize = 10,
	Theme = { TextColor3 = "Dim" },
	Position = UDim2.new(0, 18, 1, -46),
	Size = UDim2.new(1, -28, 0, 14),
	Parent = Sidebar,
})
local statsLabel = label({
	Text = "FPS --  •  PING --",
	Font = T.FontMed,
	TextSize = 10,
	Theme = { TextColor3 = "SubText" },
	Position = UDim2.new(0, 18, 1, -28),
	Size = UDim2.new(1, -28, 0, 14),
	Parent = Sidebar,
})

local Content = create("Frame", {
	Position = UDim2.fromOffset(161, 57),
	Size = UDim2.new(1, -161, 1, -57),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Parent = Main,
})

---------------------------------------------------------------------------
-- TABS / PAGES
---------------------------------------------------------------------------
local tabs = {}
local currentTab

local function newPage()
	local frame = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		Theme = { ScrollBarImageColor3 = "Accent" },
		Visible = false,
		Parent = Content,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", {
			PaddingTop = UDim.new(0, 14),
			PaddingBottom = UDim.new(0, 14),
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 16),
		}),
	})
	local page = { Frame = frame, Order = 0 }
	function page:Next()
		self.Order += 1
		return self.Order
	end
	return page
end

local function renderTabs(instant)
	for tabName, tab in pairs(tabs) do
		local selected = tabName == currentTab
		animate(tab.Button, 0.25, { BackgroundTransparency = selected and 0.8 or 1 }, instant)
		animate(tab.Label, 0.25, { TextColor3 = selected and T.Text or T.SubText }, instant)
		animate(tab.Num, 0.25, { TextColor3 = selected and T.Accent or T.Dim }, instant)
		animate(tab.Bar, 0.35, { Size = UDim2.new(0, 3, 0, selected and 18 or 0) }, instant, Enum.EasingStyle.Back)
	end
end
onTheme(function()
	renderTabs(true)
end)

local function selectTab(name)
	currentTab = name
	for tabName, tab in pairs(tabs) do
		tab.Page.Frame.Visible = tabName == name
	end
	renderTabs(false)
	local frame = tabs[name].Page.Frame
	frame.Position = UDim2.fromOffset(18, 0)
	tween(frame, 0.35, { Position = UDim2.fromOffset(0, 0) })
end

local function addTab(name, index)
	local page = newPage()
	local button = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		LayoutOrder = index,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = tabList,
	}, {
		corner(8),
		create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 0.9),
			}),
		}),
	})
	local bar = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, 3, 0, 0),
		BorderSizePixel = 0,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = button,
	}, { corner(2) })
	local num = label({
		Text = string.format("%02d", index),
		TextSize = 11,
		TextColor3 = T.Dim,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(0, 20, 1, 0),
		Parent = button,
	})
	local text = label({
		Text = string.upper(name),
		TextSize = 13,
		TextColor3 = T.SubText,
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Parent = button,
	})
	button.MouseEnter:Connect(function()
		if currentTab ~= name then
			tween(text, 0.2, { TextColor3 = T.Text })
		end
	end)
	button.MouseLeave:Connect(function()
		if currentTab ~= name then
			tween(text, 0.2, { TextColor3 = T.SubText })
		end
	end)
	button.Activated:Connect(function()
		selectTab(name)
	end)
	tabs[name] = { Page = page, Button = button, Bar = bar, Num = num, Label = text }
	return page
end

---------------------------------------------------------------------------
-- COMPONENTS
---------------------------------------------------------------------------
local function Section(page, text)
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		LayoutOrder = page:Next(),
		Parent = page.Frame,
	})
	label({
		Text = string.upper(text),
		TextSize = 11,
		Theme = { TextColor3 = "Accent" },
		Position = UDim2.fromOffset(2, 4),
		Size = UDim2.new(1, 0, 0, 14),
		Parent = frame,
	})
	create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 2, 1, 0),
		Size = UDim2.new(1, -2, 0, 1),
		BorderSizePixel = 0,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = frame,
	}, {
		create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
end

local function Row(page, height, clickable)
	local row = create(clickable and "TextButton" or "Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BorderSizePixel = 0,
		LayoutOrder = page:Next(),
		Theme = { BackgroundColor3 = "Row" },
		Parent = page.Frame,
	}, { corner(8) })
	if clickable then
		row.Text = ""
		row.AutoButtonColor = false
	end
	local s = stroke("Stroke", 1, 0)
	s.Parent = row
	row.MouseEnter:Connect(function()
		tween(row, 0.2, { BackgroundColor3 = T.RowHover })
	end)
	row.MouseLeave:Connect(function()
		tween(row, 0.2, { BackgroundColor3 = T.Row })
	end)
	return row, s
end

-- TOGGLE / CHECKBOX:  { Name, Desc, KeyName, Default, Callback }
local allToggles = {}

local function Toggle(page, opts)
	local height = opts.Desc and 52 or 40
	local row, rowStroke = Row(page, height, true)
	local state = false

	local accentBar = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, 3, 0, 0),
		BorderSizePixel = 0,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = row,
	}, { corner(2) })

	label({
		Text = opts.Name,
		TextSize = 14,
		Position = UDim2.fromOffset(14, opts.Desc and 9 or 0),
		Size = UDim2.new(1, -120, 0, opts.Desc and 18 or height),
		Parent = row,
	})
	if opts.Desc then
		label({
			Text = opts.Desc,
			Font = T.FontMed,
			TextSize = 11,
			Theme = { TextColor3 = "SubText" },
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(14, 28),
			Size = UDim2.new(1, -120, 0, 14),
			Parent = row,
		})
	end

	local keyChip, keyText
	if opts.KeyName then
		keyChip = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -68, 0.5, 0),
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			Theme = { BackgroundColor3 = "Bg" },
			Parent = row,
		}, {
			corner(5),
			stroke("Stroke", 1, 0),
			create("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }),
		})
		keyText = label({
			Text = "",
			TextSize = 10,
			Theme = { TextColor3 = "SubText" },
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			Parent = keyChip,
		})
	end

	-- switch style
	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(44, 22),
		Parent = row,
	}, { round() })
	local fill = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.White,
		BackgroundTransparency = 1,
		Parent = track,
	}, { round(), accentGradient(0) })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		ZIndex = 2,
		Parent = track,
	}, { round() })
	local knobGlow = create("UIStroke", { Thickness = 3, Transparency = 1, Theme = { Color = "AccentGlow" }, Parent = knob })

	-- checkbox style
	local box = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		Parent = row,
	}, { corner(6) })
	local boxStroke = create("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = box })
	local boxFill = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.White,
		BackgroundTransparency = 1,
		Parent = box,
	}, { corner(6), accentGradient(45) })
	local check = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3, Parent = box })
	local checkScale = create("UIScale", { Scale = 0, Parent = check })
	create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(7, 12),
		Size = UDim2.fromOffset(6, 3),
		Rotation = 45,
		BackgroundColor3 = T.White,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = check,
	}, { corner(1) })
	create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(13, 10),
		Size = UDim2.fromOffset(11, 3),
		Rotation = -45,
		BackgroundColor3 = T.White,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = check,
	}, { corner(1) })

	local function render(instant)
		local t = 0.28
		local back = Enum.EasingStyle.Back
		animate(track, t, { BackgroundColor3 = T.Off }, instant)
		animate(fill, t, { BackgroundTransparency = state and 0 or 1 }, instant)
		animate(knob, t, {
			Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = state and T.White or T.Off:Lerp(T.White, 0.6),
		}, instant, back)
		animate(knobGlow, t, { Transparency = state and 0.55 or 1 }, instant)
		animate(box, t, { BackgroundColor3 = T.Bg }, instant)
		animate(boxStroke, t, { Color = state and T.Accent or T.Off }, instant)
		animate(boxFill, t, { BackgroundTransparency = state and 0 or 1 }, instant)
		animate(checkScale, t, { Scale = state and 1 or 0 }, instant, back)
		animate(accentBar, t, { Size = UDim2.new(0, 3, state and 0.6 or 0, 0) }, instant, back)
		animate(rowStroke, t, { Color = state and T.AccentDark or T.Stroke }, instant)
	end

	local api = {}
	function api.Set(value, silent)
		value = value == true
		if value == state then
			return
		end
		state = value
		render(false)
		if not silent and opts.Callback then
			task.spawn(opts.Callback, state)
		end
	end
	function api.Get()
		return state
	end
	function api.ApplyStyle()
		local isSwitch = Settings.SwitchStyle == "Toggle"
		track.Visible = isSwitch
		box.Visible = not isSwitch
	end
	function api.RefreshKey()
		if keyChip then
			local key = KEYBINDS[opts.KeyName]
			keyChip.Visible = key ~= nil
			keyText.Text = key and key.Name:upper() or ""
		end
	end

	row.Activated:Connect(function()
		api.Set(not state)
	end)
	onTheme(function()
		render(true)
	end)
	table.insert(allToggles, api)
	api.ApplyStyle()
	api.RefreshKey()
	render(true)
	if opts.Default then
		api.Set(true)
	end
	return api
end

-- SLIDER:  { Name, Min, Max, Default, Step, Suffix, Callback }
local function Slider(page, opts)
	local row = Row(page, 62, false)
	local min, max, step = opts.Min, opts.Max, opts.Step or 1
	local value

	label({
		Text = opts.Name,
		TextSize = 14,
		Position = UDim2.fromOffset(14, 9),
		Size = UDim2.new(1, -110, 0, 18),
		Parent = row,
	})
	local valueBox = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 8),
		Size = UDim2.fromOffset(66, 22),
		Text = "",
		Font = T.Font,
		TextSize = 12,
		ClearTextOnFocus = false,
		Theme = { BackgroundColor3 = "Bg", TextColor3 = "Accent" },
		Parent = row,
	}, { corner(6) })
	local boxStroke = stroke("Stroke", 1, 0)
	boxStroke.Parent = valueBox

	local track = create("Frame", {
		Position = UDim2.new(0, 14, 0, 42),
		Size = UDim2.new(1, -28, 0, 6),
		Theme = { BackgroundColor3 = "Off" },
		Parent = row,
	}, { round() })
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = T.White,
		Parent = track,
	}, { round(), accentGradient(0) })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = T.White,
		ZIndex = 3,
		Parent = track,
	}, { round() })
	local knobStroke = create("UIStroke", { Thickness = 2, Theme = { Color = "Accent" }, Parent = knob })
	local hitbox = create("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 16, 0, 28),
		ZIndex = 4,
		Parent = track,
	})

	local function format(v)
		local text = step < 1 and string.format("%.1f", v) or tostring(math.floor(v + 0.5))
		return text .. (opts.Suffix or "")
	end

	local api = {}
	function api.Set(v, silent)
		v = math.clamp(tonumber(v) or min, min, max)
		v = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
		valueBox.Text = format(v)
		if v == value then
			return
		end
		value = v
		local alpha = (v - min) / (max - min)
		tween(fill, 0.12, { Size = UDim2.fromScale(alpha, 1) })
		tween(knob, 0.12, { Position = UDim2.fromScale(alpha, 0.5) })
		if not silent and opts.Callback then
			opts.Callback(v)
		end
	end
	function api.Get()
		return value
	end

	local sliding = false
	local function slideTo(x)
		local alpha = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		api.Set(min + alpha * (max - min))
	end
	hitbox.InputBegan:Connect(function(input)
		if isClick(input) then
			sliding = true
			slideTo(screenPos(input).X)
			tween(knob, 0.15, { Size = UDim2.fromOffset(20, 20) }, Enum.EasingStyle.Back)
			tween(knobStroke, 0.15, { Thickness = 4, Color = T.AccentGlow })
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and isMove(input) then
			slideTo(screenPos(input).X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if sliding and isClick(input) then
			sliding = false
			tween(knob, 0.2, { Size = UDim2.fromOffset(14, 14) })
			tween(knobStroke, 0.2, { Thickness = 2, Color = T.Accent })
		end
	end)

	valueBox.Focused:Connect(function()
		tween(boxStroke, 0.2, { Color = T.Accent })
	end)
	valueBox.FocusLost:Connect(function()
		tween(boxStroke, 0.2, { Color = T.Stroke })
		local typed = tonumber(valueBox.Text:match("%-?[%d%.]+") or "")
		if typed then
			api.Set(typed)
		else
			valueBox.Text = format(value)
		end
	end)

	api.Set(opts.Default or min, true)
	return api
end

-- DROPDOWN:  { Name, Options, Default, Callback }
local function Dropdown(page, opts)
	local count = #opts.Options
	local closedH, openH = 40, 44 + count * 30 + 6
	local row, rowStroke = Row(page, closedH, false)
	row.ClipsDescendants = true
	local value
	local open = false

	label({
		Text = opts.Name,
		TextSize = 14,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -200, 0, closedH),
		Parent = row,
	})
	local button = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 7),
		Size = UDim2.fromOffset(176, 26),
		Theme = { BackgroundColor3 = "Bg" },
		Parent = row,
	}, { corner(6) })
	local buttonStroke = stroke("Stroke", 1, 0)
	buttonStroke.Parent = button
	local valueText = label({
		Text = "",
		TextSize = 12,
		Theme = { TextColor3 = "Accent" },
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -32, 1, 0),
		Parent = button,
	})
	local arrow = label({
		Text = "▼",
		TextSize = 10,
		Theme = { TextColor3 = "SubText" },
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		Parent = button,
	})

	local list = create("Frame", {
		Position = UDim2.fromOffset(12, 44),
		Size = UDim2.new(1, -24, 0, count * 30),
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local api = {}
	local optionButtons = {}

	local function renderOptions(instant)
		for name, ob in pairs(optionButtons) do
			local selected = name == value
			animate(ob.Button, 0.2, { BackgroundColor3 = selected and T.Selected or T.Bg }, instant)
			animate(ob.Text, 0.2, { TextColor3 = selected and T.Accent or T.Text }, instant)
		end
	end

	local function setOpen(o)
		open = o
		tween(row, 0.3, { Size = UDim2.new(1, 0, 0, o and openH or closedH) })
		tween(arrow, 0.3, { Rotation = o and 180 or 0 })
		tween(buttonStroke, 0.2, { Color = o and T.Accent or T.Stroke })
		tween(rowStroke, 0.2, { Color = o and T.AccentDark or T.Stroke })
	end

	for i, name in ipairs(opts.Options) do
		local ob = create("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = T.Bg,
			LayoutOrder = i,
			Parent = list,
		}, { corner(6) })
		local text = label({
			Text = name,
			TextSize = 12,
			TextColor3 = T.Text,
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Parent = ob,
		})
		ob.MouseEnter:Connect(function()
			if name ~= value then
				tween(ob, 0.15, { BackgroundColor3 = T.RowHover })
			end
		end)
		ob.MouseLeave:Connect(function()
			renderOptions(false)
		end)
		ob.Activated:Connect(function()
			api.Set(name)
			setOpen(false)
		end)
		optionButtons[name] = { Button = ob, Text = text }
	end

	button.Activated:Connect(function()
		setOpen(not open)
	end)

	function api.Set(v, silent)
		if v == value then
			return
		end
		value = v
		valueText.Text = v
		renderOptions(false)
		if not silent and opts.Callback then
			task.spawn(opts.Callback, v)
		end
	end
	function api.Get()
		return value
	end

	onTheme(function()
		renderOptions(true)
	end)
	api.Set(opts.Default or opts.Options[1], true)
	renderOptions(true)
	return api
end

-- COLOR PICKER:  { Name, Default, Callback }
local PRESET_COLORS = {
	Color3.fromRGB(255, 36, 60),
	Color3.fromRGB(255, 120, 30),
	Color3.fromRGB(255, 210, 40),
	Color3.fromRGB(60, 230, 110),
	Color3.fromRGB(40, 220, 220),
	Color3.fromRGB(50, 130, 255),
	Color3.fromRGB(150, 80, 255),
	Color3.fromRGB(255, 80, 200),
	Color3.fromRGB(240, 240, 245),
	Color3.fromRGB(12, 12, 14),
}

local function ColorPicker(page, opts)
	local closedH, openH = 40, 40 + 172
	local row, rowStroke = Row(page, closedH, false)
	row.ClipsDescendants = true
	local open = false
	local h, s, v = 0, 1, 1

	local header = create("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, closedH),
		Parent = row,
	})
	label({
		Text = opts.Name,
		TextSize = 14,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -200, 0, closedH),
		Parent = row,
	})
	local swatch = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0, 20),
		Size = UDim2.fromOffset(32, 22),
		Parent = row,
	}, { corner(6), stroke("Stroke", 1, 0) })
	local hexBox = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -54, 0, 20),
		Size = UDim2.fromOffset(84, 22),
		Text = "",
		Font = T.Font,
		TextSize = 12,
		ClearTextOnFocus = false,
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Bg", TextColor3 = "Accent" },
		Parent = row,
	}, { corner(6), stroke("Stroke", 1, 0) })

	local body = create("Frame", {
		Position = UDim2.fromOffset(14, 46),
		Size = UDim2.new(1, -28, 0, 158),
		BackgroundTransparency = 1,
		Parent = row,
	})
	local svBox = create("Frame", {
		Size = UDim2.new(1, 0, 0, 100),
		BorderSizePixel = 0,
		Parent = body,
	}, { corner(6) })
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.White,
		BorderSizePixel = 0,
		Parent = svBox,
	}, { corner(6), create("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.Black,
		BorderSizePixel = 0,
		Parent = svBox,
	}, { corner(6), create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	local svCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = svBox,
	}, { round(), stroke(T.White, 2, 0) })

	local rainbow = {}
	for i = 0, 6 do
		table.insert(rainbow, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
	end
	local hueBar = create("Frame", {
		Position = UDim2.fromOffset(0, 110),
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundColor3 = T.White,
		Parent = body,
	}, { round(), create("UIGradient", { Color = ColorSequence.new(rainbow) }) })
	local hueCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(6, 18),
		BackgroundColor3 = T.White,
		ZIndex = 3,
		Parent = hueBar,
	}, { round(), stroke(T.Black, 1, 0.4) })

	local presetRow = create("Frame", {
		Position = UDim2.fromOffset(0, 134),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Parent = body,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local api = {}
	local function render()
		local color = Color3.fromHSV(h, s, v)
		svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.fromScale(h, 0.5)
		swatch.BackgroundColor3 = color
		if not hexBox:IsFocused() then
			hexBox.Text = hex(color)
		end
		return color
	end
	local function changed()
		local color = render()
		if opts.Callback then
			opts.Callback(color)
		end
	end
	function api.Set(color, silent)
		h, s, v = color:ToHSV()
		local c = render()
		if not silent and opts.Callback then
			opts.Callback(c)
		end
	end

	for i, color in ipairs(PRESET_COLORS) do
		local b = create("TextButton", {
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = color,
			LayoutOrder = i,
			Parent = presetRow,
		}, { corner(6), stroke("Stroke", 1, 0) })
		local bScale = create("UIScale", { Parent = b })
		b.MouseEnter:Connect(function()
			tween(bScale, 0.15, { Scale = 1.15 }, Enum.EasingStyle.Back)
		end)
		b.MouseLeave:Connect(function()
			tween(bScale, 0.15, { Scale = 1 })
		end)
		b.Activated:Connect(function()
			api.Set(color)
		end)
	end

	local dragSV, dragHue = false, false
	local function updateSV(p)
		s = math.clamp((p.X - svBox.AbsolutePosition.X) / svBox.AbsoluteSize.X, 0, 1)
		v = 1 - math.clamp((p.Y - svBox.AbsolutePosition.Y) / svBox.AbsoluteSize.Y, 0, 1)
		changed()
	end
	local function updateHue(p)
		h = math.clamp((p.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
		changed()
	end
	svBox.InputBegan:Connect(function(input)
		if isClick(input) then
			dragSV = true
			updateSV(screenPos(input))
		end
	end)
	hueBar.InputBegan:Connect(function(input)
		if isClick(input) then
			dragHue = true
			updateHue(screenPos(input))
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if isMove(input) then
			if dragSV then
				updateSV(screenPos(input))
			elseif dragHue then
				updateHue(screenPos(input))
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if isClick(input) then
			dragSV, dragHue = false, false
		end
	end)

	hexBox.FocusLost:Connect(function()
		local text = hexBox.Text:gsub("[^%x]", "")
		local ok, color = pcall(Color3.fromHex, text)
		if ok and #text == 6 then
			api.Set(color)
		else
			render()
		end
	end)

	header.Activated:Connect(function()
		open = not open
		tween(row, 0.3, { Size = UDim2.new(1, 0, 0, open and openH or closedH) })
		tween(rowStroke, 0.2, { Color = open and T.AccentDark or T.Stroke })
	end)

	api.Set(opts.Default or T.Accent, true)
	return api
end

-- BUTTON styles: "primary" (accent), "danger" (outlined), "ghost" (dark)
local function makeButton(parent, text, callback, style, size, order)
	style = style or "primary"
	local primary = style == "primary"
	local danger = style == "danger"
	local baseGray = Color3.fromRGB(215, 215, 215)

	local btn = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = size or UDim2.new(1, 0, 0, 36),
		ClipsDescendants = true,
		LayoutOrder = order or 0,
		Parent = parent,
	}, { corner(8) })
	if primary then
		btn.BackgroundColor3 = baseGray
		accentGradient(0).Parent = btn
	else
		bind(btn, "BackgroundColor3", "Row")
	end
	local s = stroke(danger and "Accent" or (primary and "AccentGlow" or "Stroke"), 1, primary and 1 or (danger and 0.4 or 0))
	s.Parent = btn
	local btnScale = create("UIScale", { Parent = btn })
	local txt = label({
		Text = text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
		Parent = btn,
	})
	if primary then
		txt.TextColor3 = T.White
	else
		bind(txt, "TextColor3", danger and "Accent" or "Text")
	end

	btn.MouseEnter:Connect(function()
		if primary then
			tween(btn, 0.2, { BackgroundColor3 = T.White })
			tween(s, 0.2, { Transparency = 0.2 })
		elseif danger then
			tween(btn, 0.2, { BackgroundColor3 = T.AccentDark })
			tween(txt, 0.2, { TextColor3 = T.White })
			tween(s, 0.2, { Transparency = 0 })
		else
			tween(s, 0.2, { Color = T.Accent })
		end
	end)
	btn.MouseLeave:Connect(function()
		tween(btnScale, 0.15, { Scale = 1 })
		if primary then
			tween(btn, 0.2, { BackgroundColor3 = baseGray })
			tween(s, 0.2, { Transparency = 1 })
		elseif danger then
			tween(btn, 0.2, { BackgroundColor3 = T.Row })
			tween(txt, 0.2, { TextColor3 = T.Accent })
			tween(s, 0.2, { Transparency = 0.4 })
		else
			tween(s, 0.2, { Color = T.Stroke })
		end
	end)
	btn.MouseButton1Down:Connect(function()
		tween(btnScale, 0.08, { Scale = 0.95 })
	end)
	btn.MouseButton1Up:Connect(function()
		tween(btnScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	end)

	local api = { Button = btn }
	function api.SetText(newText)
		txt.Text = newText
	end

	btn.Activated:Connect(function()
		local ripple = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0, 0),
			BackgroundColor3 = T.White,
			BackgroundTransparency = 0.7,
			ZIndex = 2,
			Parent = btn,
		}, {
			round(),
			create("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Width }),
		})
		tween(ripple, 0.55, { Size = UDim2.fromScale(1.3, 1.3), BackgroundTransparency = 1 }).Completed:Connect(function()
			ripple:Destroy()
		end)
		if callback then
			task.spawn(callback, api)
		end
	end)
	return api
end

-- several buttons side by side:  { {text, callback, style}, ... }
local function ButtonRow(page, list)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		LayoutOrder = page:Next(),
		Parent = page.Frame,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local n = #list
	local gap = math.ceil(8 * (n - 1) / n)
	local apis = {}
	for i, b in ipairs(list) do
		apis[i] = makeButton(row, b[1], b[2], b[3], UDim2.new(1 / n, -gap, 1, 0), i)
	end
	return apis
end

local function TextInput(page, placeholder)
	local row, rowStroke = Row(page, 40, false)
	local box = create("TextBox", {
		Text = "",
		PlaceholderText = placeholder,
		Font = T.FontMed,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "Dim" },
		Parent = row,
	})
	box.Focused:Connect(function()
		tween(rowStroke, 0.2, { Color = T.Accent })
	end)
	box.FocusLost:Connect(function()
		tween(rowStroke, 0.2, { Color = T.Stroke })
	end)
	return box
end

local function InfoRow(page, text)
	local row = Row(page, 34, false)
	return label({
		Text = text,
		Font = T.FontMed,
		TextSize = 12,
		Theme = { TextColor3 = "SubText" },
		RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Parent = row,
	})
end

-- KEYBIND row: click it, then press a key. Backspace clears it, Escape cancels.
local listeningKey = nil
local keyRefreshers = {}

local function refreshAllKeys()
	for _, toggle in ipairs(allToggles) do
		toggle.RefreshKey()
	end
	for _, fn in ipairs(keyRefreshers) do
		fn()
	end
end

local function KeybindRow(page, keyName, title)
	local row, rowStroke = Row(page, 40, true)
	label({
		Text = title,
		TextSize = 14,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -170, 1, 0),
		Parent = row,
	})
	local keyChip = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		Theme = { BackgroundColor3 = "Bg" },
		Parent = row,
	}, {
		corner(6),
		create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
	})
	local chipStroke = stroke("Stroke", 1, 0)
	chipStroke.Parent = keyChip
	local chipText = label({
		Text = "",
		TextSize = 11,
		Theme = { TextColor3 = "Accent" },
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		Parent = keyChip,
	})
	local function refresh()
		local key = KEYBINDS[keyName]
		chipText.Text = key and key.Name:upper() or "NONE"
	end
	table.insert(keyRefreshers, refresh)
	refresh()

	row.Activated:Connect(function()
		if listeningKey then
			return
		end
		chipText.Text = "PRESS A KEY..."
		tween(chipStroke, 0.2, { Color = T.Accent })
		tween(rowStroke, 0.2, { Color = T.AccentDark })
		listeningKey = function(keyCode)
			listeningKey = nil
			if keyCode == Enum.KeyCode.Backspace and keyName ~= "TogglePanel" then
				KEYBINDS[keyName] = nil
			elseif keyCode ~= Enum.KeyCode.Escape and keyCode ~= Enum.KeyCode.Backspace and keyCode ~= Enum.KeyCode.Unknown then
				KEYBINDS[keyName] = keyCode
			end
			tween(chipStroke, 0.2, { Color = T.Stroke })
			tween(rowStroke, 0.2, { Color = T.Stroke })
			refreshAllKeys()
		end
	end)
end

table.insert(keyRefreshers, function()
	local key = KEYBINDS.TogglePanel
	footerKeyLabel.Text = (key and key.Name:upper() or "C BUTTON") .. "  •  TOGGLE"
end)

---------------------------------------------------------------------------
-- PAGE 1: MOVEMENT
---------------------------------------------------------------------------
local pMove = addTab("Movement", 1)

Section(pMove, "Flight")
flyToggle = Toggle(pMove, {
	Name = "Fly",
	Desc = "WASD to move  •  Space / E up  •  Ctrl / Q down",
	KeyName = "Fly",
	Callback = function(on)
		State.Fly = on
		if on then
			startFly()
		else
			stopFly()
		end
	end,
})
local flySpeedSlider = Slider(pMove, {
	Name = "Fly Speed",
	Min = 10,
	Max = 500,
	Default = State.FlySpeed,
	Callback = function(v)
		State.FlySpeed = v
	end,
})

Section(pMove, "Character")
local walkSlider = Slider(pMove, {
	Name = "Walk Speed",
	Min = 0,
	Max = 300,
	Default = DEFAULT_WALKSPEED,
	Callback = function(v)
		State.WalkSpeed = v
		walkTouched = true
		applyMovement()
	end,
})
local jumpSlider = Slider(pMove, {
	Name = "Jump Height",
	Min = 0,
	Max = 200,
	Step = 0.1,
	Default = DEFAULT_JUMPHEIGHT,
	Callback = function(v)
		State.JumpHeight = v
		jumpTouched = true
		applyMovement()
	end,
})
noclipToggle = Toggle(pMove, {
	Name = "Noclip",
	Desc = "Walk straight through walls",
	KeyName = "Noclip",
	Callback = function(on)
		State.Noclip = on
		setNoclip(on)
	end,
})
local infJumpToggle = Toggle(pMove, {
	Name = "Infinite Jump",
	Desc = "Jump again while you're in the air",
	Callback = function(on)
		State.InfJump = on
	end,
})

Section(pMove, "Teleport")
local tpGunToggle = Toggle(pMove, {
	Name = "Teleport Gun",
	Desc = "A laser shows where you'll land. Click to teleport there.",
	Callback = function(on)
		State.TeleportGun = on
		setTeleportGun(on)
	end,
})

Section(pMove, "Vehicle")
local vehicleToggle = Toggle(pMove, {
	Name = "Vehicle Fly",
	Desc = "Sit in a car. WASD + look up/down to fly it. E / Q = up / down.",
	Callback = function(on)
		State.VehicleFly = on
		setVehicleFly(on)
	end,
})
Slider(pMove, {
	Name = "Vehicle Speed",
	Min = 20,
	Max = 600,
	Default = State.VehicleSpeed,
	Callback = function(v)
		State.VehicleSpeed = v
	end,
})

Section(pMove, "Physics")
local gravitySlider = Slider(pMove, {
	Name = "Gravity",
	Min = 0,
	Max = 400,
	Step = 0.1,
	Default = DEFAULT_GRAVITY,
	Callback = function(v)
		workspace.Gravity = v
	end,
})
ButtonRow(pMove, {
	{
		"Reset All Movement",
		function()
			flyToggle.Set(false)
			noclipToggle.Set(false)
			infJumpToggle.Set(false)
			tpGunToggle.Set(false)
			vehicleToggle.Set(false)
			flySpeedSlider.Set(80)
			walkSlider.Set(DEFAULT_WALKSPEED)
			jumpSlider.Set(DEFAULT_JUMPHEIGHT)
			gravitySlider.Set(DEFAULT_GRAVITY)
			notify("Movement", "Everything is back to normal.")
		end,
		"ghost",
	},
})

---------------------------------------------------------------------------
-- PAGE 2: COMBAT
---------------------------------------------------------------------------
local pCombat = addTab("Combat", 2)

Section(pCombat, "Aimbot")
Toggle(pCombat, {
	Name = "Aimbot",
	Desc = "Locks your camera onto the closest target in the circle",
	Callback = function(on)
		State.Aimbot = on
	end,
})
Dropdown(pCombat, {
	Name = "Aim Key",
	Options = { "Hold Right Click", "Hold Left Click", "Always On" },
	Default = State.AimKey,
	Callback = function(v)
		State.AimKey = v
	end,
})
Dropdown(pCombat, {
	Name = "Aim At",
	Options = { "Head", "Torso" },
	Default = State.AimPart,
	Callback = function(v)
		State.AimPart = v
	end,
})
Slider(pCombat, {
	Name = "FOV Circle Size",
	Min = 20,
	Max = 600,
	Default = State.AimFOV,
	Callback = function(v)
		State.AimFOV = v
	end,
})
Slider(pCombat, {
	Name = "Smoothness",
	Min = 0,
	Max = 95,
	Default = State.AimSmooth,
	Suffix = "%",
	Callback = function(v)
		State.AimSmooth = v
	end,
})
Toggle(pCombat, {
	Name = "Show FOV Circle",
	Default = true,
	Callback = function(on)
		State.ShowFOV = on
	end,
})
Toggle(pCombat, {
	Name = "Show Target",
	Desc = "Marks who the aimbot is locking onto",
	Default = true,
	Callback = function(on)
		State.ShowTarget = on
	end,
})
Toggle(pCombat, {
	Name = "Team Check",
	Desc = "Don't aim at your own team",
	Callback = function(on)
		State.AimTeamCheck = on
	end,
})
Toggle(pCombat, {
	Name = "Wall Check",
	Desc = "Only aim at targets you can actually see",
	Callback = function(on)
		State.AimWallCheck = on
	end,
})
Toggle(pCombat, {
	Name = "Target NPCs",
	Desc = "Also aim at dummies / NPCs (handy for testing)",
	Callback = function(on)
		State.AimNPCs = on
		npcTimer = 10
	end,
})

---------------------------------------------------------------------------
-- PAGE 3: VISUALS
---------------------------------------------------------------------------
local pVis = addTab("Visuals", 3)

Section(pVis, "ESP")
Toggle(pVis, {
	Name = "Player Highlights",
	Desc = "See every player glowing through walls",
	Callback = function(on)
		State.ESP = on
		refreshESP()
	end,
})
Toggle(pVis, {
	Name = "Name & Health Tags",
	Desc = "Name, distance and health above heads",
	Callback = function(on)
		State.ESPNames = on
		refreshESP()
	end,
})
Toggle(pVis, {
	Name = "Tracers",
	Desc = "Lines from the bottom of your screen to every player",
	Callback = function(on)
		State.Tracers = on
		refreshESP()
	end,
})
Toggle(pVis, {
	Name = "Team Colors",
	Desc = "Color the ESP by team instead",
	Callback = function(on)
		State.TeamColors = on
		recolorESP()
	end,
})
ColorPicker(pVis, {
	Name = "ESP Color",
	Default = State.ESPColor,
	Callback = function(color)
		State.ESPColor = color
		recolorESP()
	end,
})

Section(pVis, "Camera")
freecamToggle = Toggle(pVis, {
	Name = "Freecam",
	Desc = "WASD + E/Q to move, hold right click to look, Shift = fast",
	KeyName = "Freecam",
	Callback = function(on)
		State.Freecam = on
		if on then
			startFreecam()
		else
			stopFreecam()
		end
	end,
})
Slider(pVis, {
	Name = "Freecam Speed",
	Min = 5,
	Max = 300,
	Default = State.FreecamSpeed,
	Callback = function(v)
		State.FreecamSpeed = v
	end,
})
Slider(pVis, {
	Name = "Field of View",
	Min = 30,
	Max = 120,
	Default = DEFAULT_FOV,
	Callback = function(v)
		camera.FieldOfView = v
	end,
})
Toggle(pVis, {
	Name = "Custom Crosshair",
	Desc = "A crosshair in the middle of your screen",
	Callback = function(on)
		crosshair.Visible = on
	end,
})

Section(pVis, "World")
Toggle(pVis, {
	Name = "Fullbright",
	Desc = "Light up dark maps, remove fog and shadows",
	Callback = function(on)
		State.Fullbright = on
		setFullbright(on)
	end,
})
Slider(pVis, {
	Name = "Time of Day",
	Min = 0,
	Max = 24,
	Step = 0.1,
	Default = Lighting.ClockTime,
	Suffix = "h",
	Callback = function(v)
		Lighting.ClockTime = v
	end,
})

---------------------------------------------------------------------------
-- PAGE 4: FUN
---------------------------------------------------------------------------
local pFun = addTab("Fun", 4)

Section(pFun, "Character")
Toggle(pFun, {
	Name = "Tweak Out",
	Desc = "Your character twitches and jitters like crazy",
	Callback = function(on)
		State.Tweak = on
	end,
})
Slider(pFun, {
	Name = "Tweak Intensity",
	Min = 1,
	Max = 10,
	Default = State.TweakIntensity,
	Callback = function(v)
		State.TweakIntensity = v
	end,
})
Toggle(pFun, {
	Name = "Jackhammer",
	Desc = "Bounce up and down super fast",
	Callback = function(on)
		State.Jackhammer = on
	end,
})
Slider(pFun, {
	Name = "Jackhammer Speed",
	Min = 2,
	Max = 30,
	Default = State.JackSpeed,
	Suffix = " Hz",
	Callback = function(v)
		State.JackSpeed = v
	end,
})
Slider(pFun, {
	Name = "Jackhammer Height",
	Min = 0.2,
	Max = 5,
	Step = 0.1,
	Default = State.JackHeight,
	Callback = function(v)
		State.JackHeight = v
	end,
})
Toggle(pFun, {
	Name = "Spin",
	Desc = "Spin like a beyblade (crank it up to fling people you touch)",
	Callback = function(on)
		State.Spin = on
		if on then
			startSpin()
		else
			stopSpin()
		end
	end,
})
Slider(pFun, {
	Name = "Spin Speed",
	Min = 1,
	Max = 200,
	Default = State.SpinSpeed,
	Callback = function(v)
		State.SpinSpeed = v
		if spin.velocity then
			spin.velocity.AngularVelocity = Vector3.new(0, v, 0)
		end
	end,
})

Section(pFun, "Part Magnet")
Toggle(pFun, {
	Name = "Part Magnet",
	Desc = "Pulls loose (unanchored) parts toward you",
	Callback = function(on)
		State.Magnet = on
		if on then
			Magnet.scanTimer = 99
		else
			magnetReleaseAll()
		end
	end,
})
Dropdown(pFun, {
	Name = "Magnet Shape",
	Options = MAGNET_SHAPES,
	Default = State.MagnetMode,
	Callback = function(v)
		State.MagnetMode = v
	end,
})
Slider(pFun, {
	Name = "Radius / Distance",
	Min = 2,
	Max = 60,
	Default = State.MagnetRadius,
	Callback = function(v)
		State.MagnetRadius = v
	end,
})
Slider(pFun, {
	Name = "Height Offset",
	Min = -20,
	Max = 40,
	Default = State.MagnetHeight,
	Callback = function(v)
		State.MagnetHeight = v
	end,
})
Slider(pFun, {
	Name = "Spin Speed",
	Min = 0,
	Max = 10,
	Step = 0.1,
	Default = State.MagnetSpin,
	Callback = function(v)
		State.MagnetSpin = v
	end,
})
Slider(pFun, {
	Name = "Pull Strength",
	Min = 5,
	Max = 200,
	Default = State.MagnetStrength,
	Callback = function(v)
		State.MagnetStrength = v
	end,
})
Slider(pFun, {
	Name = "Max Parts",
	Min = 5,
	Max = 500,
	Default = State.MagnetMax,
	Callback = function(v)
		State.MagnetMax = v
		Magnet.scanTimer = 99
	end,
})
InfoRow(pFun, "Only moves parts Roblox lets your computer control (usually ones close to you).")

---------------------------------------------------------------------------
-- PAGE 5: PLAYERS
---------------------------------------------------------------------------
local pPlayers = addTab("Players", 5)

local playerCount = InfoRow(pPlayers, "")
local function updatePlayerCount()
	playerCount.Text = "PLAYERS:  <font color=\"" .. hex(T.Text) .. "\">" .. #Players:GetPlayers() .. " / " .. Players.MaxPlayers .. "</font>"
end

Section(pPlayers, "Pick a player")
local searchBox = TextInput(pPlayers, "Search players...")
local targetLabel = InfoRow(pPlayers, "")

local listRow = Row(pPlayers, 176, false)
local playerList = create("ScrollingFrame", {
	Position = UDim2.fromOffset(6, 6),
	Size = UDim2.new(1, -12, 1, -12),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 3,
	Theme = { ScrollBarImageColor3 = "Accent" },
	Parent = listRow,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.Name }),
	create("UIPadding", { PaddingRight = UDim.new(0, 6) }),
})

local entries = {}

local function renderTargetLabel()
	if selectedTarget then
		targetLabel.Text = "TARGET:  <font color=\"" .. hex(T.Text) .. "\">" .. selectedTarget.DisplayName
			.. "</font>  <font color=\"" .. hex(T.Dim) .. "\">@" .. selectedTarget.Name .. "</font>"
	else
		targetLabel.Text = "TARGET:  <font color=\"" .. hex(T.Accent) .. "\">nobody selected</font>"
	end
end

local function setTarget(plr)
	selectedTarget = plr
	for p, entry in pairs(entries) do
		local selected = p == plr
		tween(entry.Stroke, 0.2, { Color = selected and T.Accent or T.Stroke })
		tween(entry.Button, 0.2, { BackgroundColor3 = selected and T.Selected or T.Bg })
	end
	renderTargetLabel()
	if State.Spectate then
		updateSpectate()
	end
end
onTheme(function()
	setTarget(selectedTarget)
	updatePlayerCount()
end)

local function matchesSearch(plr)
	local q = searchBox.Text:lower()
	return q == "" or plr.Name:lower():find(q, 1, true) ~= nil or plr.DisplayName:lower():find(q, 1, true) ~= nil
end

local function addEntry(plr)
	if entries[plr] then
		return
	end
	local button = create("TextButton", {
		Name = plr.Name:lower(),
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = T.Bg,
		Visible = matchesSearch(plr),
		Parent = playerList,
	}, { corner(6) })
	local s = create("UIStroke", { Color = T.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button })
	local avatar = create("ImageLabel", {
		Position = UDim2.fromOffset(6, 5),
		Size = UDim2.fromOffset(28, 28),
		Image = "",
		Theme = { BackgroundColor3 = "Row" },
		Parent = button,
	}, { round() })
	label({
		Text = plr.DisplayName .. (plr == player and "  (you)" or ""),
		TextSize = 13,
		Position = UDim2.fromOffset(42, 4),
		Size = UDim2.new(1, -50, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = button,
	})
	label({
		Text = "@" .. plr.Name,
		Font = T.FontMed,
		TextSize = 11,
		Theme = { TextColor3 = "SubText" },
		Position = UDim2.fromOffset(42, 20),
		Size = UDim2.new(1, -50, 0, 14),
		Parent = button,
	})
	button.MouseEnter:Connect(function()
		if selectedTarget ~= plr then
			tween(s, 0.15, { Color = T.AccentDark })
		end
	end)
	button.MouseLeave:Connect(function()
		if selectedTarget ~= plr then
			tween(s, 0.15, { Color = T.Stroke })
		end
	end)
	button.Activated:Connect(function()
		setTarget(plr)
	end)
	entries[plr] = { Button = button, Stroke = s }

	task.spawn(function()
		local ok, image = pcall(function()
			return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and avatar.Parent then
			avatar.Image = image
		end
	end)
end

local function removeEntry(plr)
	local entry = entries[plr]
	if entry then
		entry.Button:Destroy()
		entries[plr] = nil
	end
	if selectedTarget == plr then
		setTarget(nil)
		if spectateToggle then
			spectateToggle.Set(false)
		end
	end
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	for plr, entry in pairs(entries) do
		entry.Button.Visible = matchesSearch(plr)
	end
end)

local function needTarget()
	if not selectedTarget or selectedTarget.Parent ~= Players then
		notify("No target", "Pick a player from the list first.")
		return nil
	end
	return selectedTarget
end

Section(pPlayers, "Actions")
ButtonRow(pPlayers, {
	{
		"Teleport To",
		function()
			local target = needTarget()
			local theirRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
			if theirRoot and player.Character then
				player.Character:PivotTo(theirRoot.CFrame * CFrame.new(0, 0, 4))
			elseif target then
				notify("Teleport", target.DisplayName .. " doesn't have a character right now.")
			end
		end,
	},
	{
		"Fling",
		function()
			local target = needTarget()
			if target then
				flingPlayer(target)
			end
		end,
		"danger",
	},
})
spectateToggle = Toggle(pPlayers, {
	Name = "Spectate",
	Desc = "Watch through the selected player's camera",
	Callback = function(on)
		if on and not needTarget() then
			task.defer(function()
				spectateToggle.Set(false, true)
			end)
			State.Spectate = false
			return
		end
		State.Spectate = on
		updateSpectate()
	end,
})

---------------------------------------------------------------------------
-- PAGE 6: SETTINGS
---------------------------------------------------------------------------
local pSettings = addTab("Settings", 6)

Section(pSettings, "Colors")
local accentPicker = ColorPicker(pSettings, {
	Name = "Menu Color",
	Default = Theme.Accent,
	Callback = function(color)
		Settings.AccentChoice = color
		if not Settings.Rainbow then
			Theme.Accent = color
			requestTheme()
		end
	end,
})
local bgPicker = ColorPicker(pSettings, {
	Name = "Background Color",
	Default = Theme.Background,
	Callback = function(color)
		Theme.Background = color
		requestTheme()
	end,
})
local rainbowToggle = Toggle(pSettings, {
	Name = "Rainbow Mode",
	Desc = "The menu color slowly cycles through the rainbow",
	Callback = function(on)
		Settings.Rainbow = on
		if not on then
			Theme.Accent = Settings.AccentChoice
			requestTheme()
		end
	end,
})
ButtonRow(pSettings, {
	{
		"Reset Colors",
		function()
			rainbowToggle.Set(false)
			accentPicker.Set(DEFAULT_ACCENT)
			bgPicker.Set(DEFAULT_BG)
		end,
		"ghost",
	},
})

Section(pSettings, "Look")
Dropdown(pSettings, {
	Name = "Switch Style",
	Options = { "Toggle", "Checkbox" },
	Default = Settings.SwitchStyle,
	Callback = function(v)
		Settings.SwitchStyle = v
		for _, toggle in ipairs(allToggles) do
			toggle.ApplyStyle()
		end
	end,
})

local computeScale -- defined further down
Slider(pSettings, {
	Name = "Menu Size",
	Min = 60,
	Max = 130,
	Default = 100,
	Suffix = "%",
	Callback = function(v)
		Settings.MenuScale = v / 100
		if computeScale then
			computeScale()
		end
	end,
})

local fab -- the floating C button (made further down)
local FAB_DEFAULT_POS = UDim2.new(0, 14, 0.5, 0)
Section(pSettings, "C Button")
Toggle(pSettings, {
	Name = "Show C Button",
	Default = true,
	Callback = function(on)
		if fab then
			fab.Visible = on
		end
	end,
})
Toggle(pSettings, {
	Name = "Drag C Button",
	Desc = "Click and drag the C button anywhere on your screen",
	Callback = function(on)
		Settings.DragButton = on
	end,
})
ButtonRow(pSettings, {
	{
		"Reset C Button Position",
		function()
			if fab then
				tween(fab, 0.4, { Position = FAB_DEFAULT_POS }, Enum.EasingStyle.Back)
			end
		end,
		"ghost",
	},
})

Section(pSettings, "Mouse")
Toggle(pSettings, {
	Name = "Free Mouse In Menu",
	Desc = "Unlocks your mouse while the menu is open",
	Default = true,
	Callback = function(on)
		modalButton.Modal = on
	end,
})
Toggle(pSettings, {
	Name = "Mouse Unlocker",
	Desc = "Always keep your mouse free, even in first person",
	Callback = function(on)
		State.MouseUnlock = on
		setMouseUnlock(on)
	end,
})

Section(pSettings, "Keybinds")
KeybindRow(pSettings, "TogglePanel", "Open / Close Menu")
KeybindRow(pSettings, "Fly", "Fly")
KeybindRow(pSettings, "Noclip", "Noclip")
KeybindRow(pSettings, "Freecam", "Freecam")
InfoRow(pSettings, "Click a key box, then press a key.  Backspace = no key,  Esc = cancel.")

Section(pSettings, "Other")
Toggle(pSettings, {
	Name = "Notifications",
	Desc = "The little pop-ups in the bottom right",
	Default = true,
	Callback = function(on)
		Settings.Notifications = on
	end,
})
ButtonRow(pSettings, {
	{
		"Rejoin Game",
		function()
			notify("Rejoin", "Rejoining the game...", nil, true)
			local ok = pcall(function()
				TeleportService:Teleport(game.PlaceId, player)
			end)
			if not ok then
				notify("Rejoin", "Rejoin doesn't work in Studio. Try it in the real game.", nil, true)
			end
		end,
		"ghost",
	},
})

---------------------------------------------------------------------------
-- PAGE 7: CREDITS
---------------------------------------------------------------------------
local pCredits = addTab("Credits", 7)

local card = create("Frame", {
	Size = UDim2.new(1, 0, 0, 150),
	BackgroundColor3 = T.White,
	LayoutOrder = pCredits:Next(),
	Parent = pCredits.Frame,
}, {
	corner(12),
	stroke("Accent", 1.5, 0.3),
	create("UIGradient", {
		Rotation = 25,
		Theme = {
			Color = function()
				return ColorSequence.new({
					ColorSequenceKeypoint.new(0, T.AccentDark),
					ColorSequenceKeypoint.new(1, T.Bg),
				})
			end,
		},
	}),
})
local cardLogo = create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 22, 0.5, 0),
	Size = UDim2.fromOffset(70, 70),
	BackgroundColor3 = T.White,
	Parent = card,
}, { corner(16), accentGradient(45), stroke("AccentGlow", 2, 0.3) })
label({
	Text = "C",
	TextSize = 44,
	TextColor3 = T.White,
	TextXAlignment = Enum.TextXAlignment.Center,
	Size = UDim2.fromScale(1, 1),
	Parent = cardLogo,
})
label({
	Text = "MADE BY",
	TextSize = 11,
	TextColor3 = T.White,
	TextTransparency = 0.35,
	Position = UDim2.fromOffset(110, 38),
	Size = UDim2.new(1, -120, 0, 14),
	Parent = card,
})
label({
	Text = CREATOR,
	TextSize = 30,
	TextColor3 = T.White,
	Position = UDim2.fromOffset(110, 54),
	Size = UDim2.new(1, -120, 0, 34),
	Parent = card,
})
label({
	Text = MENU_NAME_1 .. " " .. MENU_NAME_2 .. "  •  v" .. VERSION,
	TextSize = 13,
	Theme = { TextColor3 = "AccentGlow" },
	Position = UDim2.fromOffset(110, 92),
	Size = UDim2.new(1, -120, 0, 16),
	Parent = card,
})

Section(pCredits, "Credits")
InfoRow(pCredits, "Creator:  <font color=\"#ffffff\">" .. CREATOR .. "</font>")
InfoRow(pCredits, "Version:  <font color=\"#ffffff\">" .. VERSION .. "</font>")
InfoRow(pCredits, "Thanks for using " .. MENU_NAME_1 .. " " .. MENU_NAME_2 .. "!")

---------------------------------------------------------------------------
-- FLOATING "C" BUTTON
---------------------------------------------------------------------------
fab = create("TextButton", {
	Text = "",
	AutoButtonColor = false,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = FAB_DEFAULT_POS,
	Size = UDim2.fromOffset(46, 46),
	BackgroundColor3 = T.White,
	ZIndex = 40,
	Parent = gui,
}, { round() })
local fabGradient = accentGradient(45)
fabGradient.Parent = fab
local fabStroke = stroke("AccentGlow", 2, 0.4)
fabStroke.Parent = fab
local fabScale = create("UIScale", { Parent = fab })
label({
	Text = "C",
	TextSize = 22,
	TextColor3 = T.White,
	TextXAlignment = Enum.TextXAlignment.Center,
	Size = UDim2.fromScale(1, 1),
	ZIndex = 41,
	Parent = fab,
})
fab.MouseEnter:Connect(function()
	tween(fabScale, 0.2, { Scale = 1.1 }, Enum.EasingStyle.Back)
end)
fab.MouseLeave:Connect(function()
	tween(fabScale, 0.2, { Scale = 1 })
end)

---------------------------------------------------------------------------
-- OPEN / CLOSE / MINIMIZE
---------------------------------------------------------------------------
local minimized = false
local baseScale = 1

computeScale = function()
	local vp = camera.ViewportSize
	local fit = math.min((vp.X - 24) / PANEL_W, (vp.Y - 24) / PANEL_H)
	baseScale = math.clamp(math.min(fit, 1) * Settings.MenuScale, 0.4, 1.4)
	if panelOpen then
		windowScale.Scale = baseScale
	end
end

local function setOpen(open)
	panelOpen = open
	if open then
		Holder.Visible = true
		windowScale.Scale = baseScale * 0.8
		tween(windowScale, 0.4, { Scale = baseScale }, Enum.EasingStyle.Back)
	else
		tween(windowScale, 0.2, { Scale = baseScale * 0.8 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In).Completed:Once(function()
			if not panelOpen then
				Holder.Visible = false
			end
		end)
	end
end

local function setMinimized(min)
	minimized = min
	tween(Holder, 0.35, { Size = UDim2.fromOffset(PANEL_W, min and 57 or PANEL_H) })
	minimizeButton.Text = min and "+" or "–"
end

closeButton.Activated:Connect(function()
	setOpen(false)
	local key = KEYBINDS.TogglePanel
	notify("Menu hidden", (key and ("Press " .. key.Name .. " or tap") or "Tap") .. " the C button to open it again.")
end)
minimizeButton.Activated:Connect(function()
	setMinimized(not minimized)
end)

-- C button: click to open/close, drag to move (when Drag C Button is on)
local fabDown, fabStart, fabStartPos, fabMoved = false, nil, nil, false
fab.InputBegan:Connect(function(input)
	if isClick(input) then
		fabDown, fabStart, fabStartPos, fabMoved = true, input.Position, fab.Position, false
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if fabDown and Settings.DragButton and isMove(input) then
		local d = input.Position - fabStart
		if d.Magnitude > 6 then
			fabMoved = true
		end
		if fabMoved then
			fab.Position = UDim2.new(fabStartPos.X.Scale, fabStartPos.X.Offset + d.X, fabStartPos.Y.Scale, fabStartPos.Y.Offset + d.Y)
		end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if fabDown and isClick(input) then
		fabDown = false
		if not fabMoved then
			setOpen(not panelOpen)
		end
	end
end)

local viewportConn
local function watchCamera()
	if viewportConn then
		viewportConn:Disconnect()
	end
	viewportConn = camera:GetPropertyChangedSignal("ViewportSize"):Connect(computeScale)
	computeScale()
end
watchCamera()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if workspace.CurrentCamera then
		camera = workspace.CurrentCamera
		watchCamera()
	end
end)

---------------------------------------------------------------------------
-- INPUT
---------------------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if listeningKey and input.UserInputType == Enum.UserInputType.Keyboard then
		listeningKey(input.KeyCode)
		return
	end
	if UserInputService:GetFocusedTextBox() then
		return
	end
	if KEYBINDS.TogglePanel and input.KeyCode == KEYBINDS.TogglePanel then
		setOpen(not panelOpen)
		return
	end
	if gameProcessed then
		return
	end

	if input.UserInputType == Enum.UserInputType.Keyboard then
		if KEYBINDS.Fly and input.KeyCode == KEYBINDS.Fly then
			flyToggle.Set(not flyToggle.Get())
		elseif KEYBINDS.Noclip and input.KeyCode == KEYBINDS.Noclip then
			noclipToggle.Set(not noclipToggle.Get())
		elseif KEYBINDS.Freecam and input.KeyCode == KEYBINDS.Freecam then
			freecamToggle.Set(not freecamToggle.Get())
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and State.TeleportGun and not State.Freecam then
		teleportGunFire(UserInputService:GetMouseLocation())
	end
end)

UserInputService.JumpRequest:Connect(function()
	if State.InfJump and not State.Fly then
		local hum = getHumanoid()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

---------------------------------------------------------------------------
-- CHARACTERS & PLAYERS
---------------------------------------------------------------------------
local function onMyCharacter(char)
	local hum = char:WaitForChild("Humanoid", 10)
	char:WaitForChild("HumanoidRootPart", 10)
	if not hum then
		return
	end
	fxOffset, fxRotation = Vector3.zero, CFrame.identity
	if State.Freecam then
		freecamToggle.Set(false)
	end
	task.wait(0.1)
	applyMovement()
	if State.Fly then
		startFly()
	end
	if State.Spin then
		startSpin()
	end
	if State.Spectate then
		task.wait(0.2)
		updateSpectate()
	end
	hum.Died:Connect(function()
		stopFly()
		stopSpin()
	end)
end
player.CharacterAdded:Connect(onMyCharacter)
if player.Character then
	task.spawn(onMyCharacter, player.Character)
end

local function hookPlayer(plr)
	addEntry(plr)
	updatePlayerCount()
	plr.CharacterAdded:Connect(function(char)
		char:WaitForChild("HumanoidRootPart", 10)
		char:WaitForChild("Head", 3)
		if espOn() then
			buildESP(plr)
		end
		if State.Spectate and selectedTarget == plr then
			updateSpectate()
		end
	end)
	if espOn() and plr.Character then
		buildESP(plr)
	end
end

for _, plr in ipairs(Players:GetPlayers()) do
	hookPlayer(plr)
end
Players.PlayerAdded:Connect(hookPlayer)
Players.PlayerRemoving:Connect(function(plr)
	removeESP(plr)
	removeEntry(plr)
	task.defer(updatePlayerCount)
end)

---------------------------------------------------------------------------
-- ANIMATIONS, RAINBOW MODE, FPS COUNTER
---------------------------------------------------------------------------
local clock, frames, statTimer, themeTimer = 0, 0, 0, 0
RunService.RenderStepped:Connect(function(dt)
	clock += dt
	frames += 1
	statTimer += dt
	themeTimer += dt

	if Settings.Rainbow and themeTimer >= 0.1 then
		Theme.Accent = Color3.fromHSV((clock * 0.08) % 1, 0.85, 1)
		themeDirty = true
	end
	if themeDirty and themeTimer >= 0.06 then
		themeDirty = false
		themeTimer = 0
		applyTheme()
	end

	local pulse = (math.sin(clock * 3) + 1) / 2
	fabStroke.Transparency = 0.2 + pulse * 0.6
	fabGradient.Rotation = (clock * 60) % 360

	if Holder.Visible then
		strokeGradient.Rotation = (clock * 90) % 360
		logoStroke.Transparency = 0.2 + pulse * 0.6
		if statTimer >= 0.5 then
			local fps = math.floor(frames / statTimer + 0.5)
			local ping = math.floor(player:GetNetworkPing() * 1000 + 0.5)
			statsLabel.Text = "FPS " .. fps .. "  •  PING " .. ping .. "ms"
		end
	end
	if statTimer >= 0.5 then
		frames, statTimer = 0, 0
	end
end)

---------------------------------------------------------------------------
-- START
---------------------------------------------------------------------------
refreshAllKeys()
renderTargetLabel()
updatePlayerCount()
selectTab("Movement")
setOpen(true)
notify(MENU_NAME_1 .. " " .. MENU_NAME_2, "Loaded! Made by " .. CREATOR .. ".", 5)
