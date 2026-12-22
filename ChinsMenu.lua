--[[
	=====================================================================
	  CHIN'S MENU  v8.0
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
	  X ................. dash
	  Hold Z ............ zoom in
	  End ............... PANIC (turns every feature off)
	  Hold Shift ........ sprint (when Sprint is on)
	  V ................. blink forward
	  F6 ................ hide everything (for screenshots)
	  B ................. swarm the selected player (pick them in the Players tab)
	  Hold G ............ grapple hook (when Grapple Hook is on)
	  ; ................. command bar (type "fly", "tp bob", "fling all"...)
	  H ................. ground pound, in the air (when Ground Pound is on)
	  Hold R ............ rewind time (when Rewind is on)
	  Alt + Click ....... walk to that spot (when Alt + Click To Walk is on)
	  Middle Click ...... select the player you click on
	  [  and  ] ......... previous / next player
	  Hold J ............ charge jump (when Charge Jump is on)
	  T / Shift + T ..... backflip / front flip (when Flips is on)
	  C ................. power slide (when Power Slide is on)

	The Animations tab has emotes made by the menu itself, so they work in any game.

	Every feature switch can get its own key: Settings > Mod Keybinds.
	Click a key box and press a key to bind it, or press the X to unbind it.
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
local VERSION = "8.0"
local RANK_NAME = "ADMIN"

local KEYBINDS = {
	TogglePanel = Enum.KeyCode.RightShift,
	Fly = Enum.KeyCode.F,
	Noclip = Enum.KeyCode.N,
	Freecam = Enum.KeyCode.P,
	Dash = Enum.KeyCode.X,
	Zoom = Enum.KeyCode.Z,
	Panic = Enum.KeyCode.End,
	Sprint = Enum.KeyCode.LeftShift,
	Blink = Enum.KeyCode.V,
	HideAll = Enum.KeyCode.F6,
	Swarm = Enum.KeyCode.B,
	Grapple = Enum.KeyCode.G,
	CommandBar = Enum.KeyCode.Semicolon,
	GroundPound = Enum.KeyCode.H,
	Rewind = Enum.KeyCode.R,
	ChargeJump = Enum.KeyCode.J,
	Flip = Enum.KeyCode.T,
	Slide = Enum.KeyCode.C,
	NextTarget = Enum.KeyCode.RightBracket,
	PrevTarget = Enum.KeyCode.LeftBracket,
}
local DEFAULT_KEYBINDS = table.clone(KEYBINDS)

local PANEL_W, PANEL_H = 700, 500

---------------------------------------------------------------------------
-- THEME  (every color in the menu comes from Accent + Background)
---------------------------------------------------------------------------
local DEFAULT_ACCENT, DEFAULT_BG, Theme, T, bind, onTheme, applyTheme, themeDirty, requestTheme
do
DEFAULT_ACCENT = Color3.fromRGB(255, 36, 60)
DEFAULT_BG = Color3.fromRGB(10, 10, 12)

Theme = { Accent = DEFAULT_ACCENT, Background = DEFAULT_BG }
T = {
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

function bind(obj, prop, key)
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

function onTheme(fn)
	table.insert(themeHooks, fn)
end

function applyTheme()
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

themeDirty = false
function requestTheme()
	themeDirty = true
end
end

---------------------------------------------------------------------------
-- STATE
---------------------------------------------------------------------------
local DEFAULT_WALKSPEED = StarterPlayer.CharacterWalkSpeed
local DEFAULT_JUMPHEIGHT = StarterPlayer.CharacterJumpHeight
local DEFAULT_GRAVITY = workspace.Gravity
local DEFAULT_FOV = camera.FieldOfView

local State = {
	HopBoost = 0,
	ChargeJump = false,
	ChargeJumpPower = 150,
	Flips = false,
	PowerSlide = false,
	WallRun = false,
	AutoJump = false,
	Moonwalk = false,
	LandingShake = false,
	CameraBob = false,
	SpeedFOV = false,
	AimTrainer = false,
	AimTargets = 3,
	AimTargetSize = 1.8,
	NearbyList = false,
	DamageDirection = false,
	BigHeads = false,
	BigHeadSize = 2.5,
	SpeedLines = false,
	Afterimages = false,
	AfterimageRainbow = false,
	Paintball = false,
	PaintColor = "Rainbow",
	Bubbles = false,
	LaserEyes = false,
	GlowSword = false,
	RainbowRoad = false,
	SwarmBee = true,
	MiddleClickSelect = true,
	CopyMoves = false,
	MirrorWalk = false,
	MirrorStyle = "Same Way",
	FreezeTime = false,
	Inspector = false,
	Measure = false,
	Coordinates = false,
	EmoteSpeed = 1,
	EmoteStopOnMove = true,
	WalkStyle = "Normal",
	Costume = "None",
	WingSpeed = 1,
	PartyEmote = "Random",
	DanceParty = false,
	LongJump = false,
	LongJumpPower = 60,
	GroundPound = false,
	IceSkates = false,
	Hoverboard = false,
	HoverHeight = 3,
	WaterWalk = false,
	Rewind = false,
	RewindSeconds = 6,
	ClickWalk = false,
	KillCounter = false,
	KillEffect = "None",
	KillEffectEveryone = false,
	HitMarkers = false,
	HitSound = true,
	DangerSense = false,
	DangerRange = 80,
	LowHealthWarning = false,
	AutoEquip = false,
	Vignette = false,
	VignetteStrength = 45,
	Shoulder = false,
	ShoulderSide = 1.8,
	PlayerTrails = false,
	ToolESP = false,
	Footprints = false,
	AvatarParticles = false,
	AvatarStyle = "Pop Up",
	AvatarWhich = "Both",
	AvatarCount = 8,
	AvatarSize = 2.5,
	AvatarSpeed = 1,
	AvatarQuality = "Low",
	Balloon = false,
	Mood = "None",
	CustomTitle = "",
	MusicVolume = 50,
	MusicLoop = true,
	OrbitCam = false,
	OrbitCamSpeed = 1,
	OrbitCamDistance = 18,
	SwarmPattern = "Circle",
	TargetLine = false,
	LookAtTarget = false,
	PathTracker = false,
	HideTarget = false,
	BuildMode = false,
	BuildSize = 4,
	BuildColor = Color3.fromRGB(220, 40, 50),
	BuildMaterial = "Plastic",
	TrampolinePower = 140,
	WindStrength = 0,
	WindDirection = 0,
	CloudCover = 0.6,
	CloudDensity = 0.5,
	CloudColor = Color3.fromRGB(255, 255, 255),
	WaterColor = nil,
	Swarm = false,
	SwarmRadius = 8,
	SwarmSpeed = 3,
	SwarmHeight = 3,
	FlingSkipFriends = false,
	GrappleHook = false,
	GrappleSpeed = 120,
	DamageNumbers = false,
	KillFeed = false,
	Bubble = false,
	Bouncy = false,
	Bounciness = 0.9,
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
	BunnyHop = false,
	AirWalk = false,
	AntiVoid = false,
	DashPower = 150,
	Sprint = false,
	SprintMultiplier = 1.8,
	Glide = false,
	GlideFall = 8,
	WallClimb = false,
	ClimbSpeed = 30,
	LowGravity = false,
	MyGravity = 40,
	AntiFling = false,
	Freeze = false,
	RespawnHere = false,
	ExtraJumps = false,
	ExtraJumpCount = 2,
	Jetpack = false,
	JetpackPower = 60,
	BlinkDistance = 40,
	AutoRun = false,
	CtrlClickTP = false,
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
	AimPriority = "Closest To Mouse",
	AimPrediction = 0,
	AimMaxDistance = 1000,
	StickyAim = true,
	FOVFilled = false,
	TargetInfo = true,
	Triggerbot = false,
	TriggerDelay = 100,
	IgnoreFriends = false,
	AutoFire = false,
	AutoFireRate = 10,
	Hitbox = false,
	HitboxSize = 8,
	HitboxVisible = true,
	MeleeAura = false,
	AuraRange = 12,
	AuraFace = true,
	TargetHUD = true,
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
	ESPBoxes = false,
	ESPMaxDistance = 2000,
	ESPFill = 0.65,
	XRay = false,
	XRayAmount = 0.6,
	ThirdPerson = false,
	MaxZoom = 120,
	ZoomFOV = 20,
	Skeleton = false,
	Arrows = false,
	ESPTools = false,
	Radar = false,
	RadarRange = 250,
	WeatherAmount = 100,
	TimeSpeed = 0,
	RainbowESP = false,
	LookLines = false,
	NPCESP = false,
	HideOthers = false,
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
	Trail = false,
	Flop = false,
	Disco = false,
	Earthquake = false,
	QuakeIntensity = 4,
	Deleter = false,
	AnimSpeed = 1,
	RainbowBody = false,
	BodyMaterial = "Normal",
	Drunk = false,
	UpsideDown = false,
	Aura = false,
	Meteors = false,
	-- players
	Spectate = false,
	Orbit = false,
	Follow = false,
	OrbitRadius = 8,
	OrbitSpeed = 3,
	HeadSit = false,
	HighlightTarget = false,
	CamLock = false,
	JoinAlerts = false,
	-- settings
	MouseUnlock = false,
}

local Settings = {
	BorderGlow = false,
	WatermarkText = "",
	Speedometer = false,
	KeysOverlay = false,
	CrosshairStyle = "Cross",
	CrosshairSize = 1,
	SwitchStyle = "Toggle",
	DragButton = false,
	Rainbow = false,
	Notifications = true,
	MenuScale = 1,
	AccentChoice = DEFAULT_ACCENT,
	BgEffect = "Snow",
	BgAmount = 45,
	BgSpeed = 1,
	Watermark = true,
	ActiveList = true,
	MenuBlur = true,
	UISounds = false,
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
local gui, fxFolder, tracerLayer, aimLayer, notify
do
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("ChinsMenu")
if oldGui then
	oldGui:Destroy()
end

gui = create("ScreenGui", {
	Name = "ChinsMenu",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 50,
	Parent = playerGui,
})

-- 3D effects (teleport gun laser, etc). Made by this script, so only you see them.
fxFolder = workspace:FindFirstChild("ChinsMenuFX") or create("Folder", { Name = "ChinsMenuFX", Parent = workspace })

tracerLayer = create("Frame", {
	Name = "Tracers",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 0,
	Parent = gui,
})
aimLayer = create("Frame", {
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
function notify(title, text, duration, force)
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
local setNoclip
do
local noclipConn
local changedParts = {}

function setNoclip(on)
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
local fxOffset, fxRotation, rand
do
fxOffset = Vector3.zero
fxRotation = CFrame.identity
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

function rand(a, b)
	return rng:NextNumber(a, b)
end

local tweakWasOn = false
RunService.Stepped:Connect(function()
	local char, root = player.Character, getRoot()
	if not char or not root then
		fxOffset, fxRotation = Vector3.zero, CFrame.identity
		return
	end
	if not State.Tweak and tweakWasOn then
		tweakWasOn = false
		for _, motor in ipairs(getMotors(char)) do
			if motor.Parent then
				motor.Transform = CFrame.identity
			end
		end
	end
	if not State.Tweak and not State.Jackhammer and fxOffset == Vector3.zero and fxRotation == CFrame.identity then
		return
	end
	tweakWasOn = State.Tweak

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
end

---------------------------------------------------------------------------
-- VEHICLE FLY
---------------------------------------------------------------------------
local setVehicleFly
do
local vfly = {}
local vflyConn

local function vflyCleanup()
	if vfly.velocity then vfly.velocity:Destroy() end
	if vfly.align then vfly.align:Destroy() end
	if vfly.attachment then vfly.attachment:Destroy() end
	vfly = {}
end

function setVehicleFly(on)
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
local setMouseUnlock
do
local mouseUnlockBound = false

function setMouseUnlock(on)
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
end

---------------------------------------------------------------------------
-- TELEPORT GUN  (a gun in your hand that only you can see)
---------------------------------------------------------------------------
local tpParams, fxPart, setTeleportGun, flashAt, teleportGunFire
do
tpParams = RaycastParams.new()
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

-- a part made by this script: only you can see it, it never collides
function fxPart(props)
	props.Anchored = true
	props.CanCollide = false
	props.CanQuery = false
	props.CanTouch = false
	props.CastShadow = false
	props.Material = props.Material or Enum.Material.Neon
	props.Parent = fxFolder
	return create("Part", props)
end

local GRIP_OFFSET = CFrame.new(0, -0.45, 0.45)
local MUZZLE_OFFSET = CFrame.new(0, 0.1, -1.62)
local tpGun = {}

local function buildGun()
	local parts = {}
	local dark, metal = Color3.fromRGB(20, 20, 24), Color3.fromRGB(58, 58, 66)
	local cylinder, ball = Enum.PartType.Cylinder, Enum.PartType.Ball
	local metalMat, neon = Enum.Material.Metal, Enum.Material.Neon
	local turn = CFrame.Angles(0, math.rad(90), 0) -- points cylinders down the barrel

	local function add(size, offset, color, material, shape)
		local props = { Size = size, Material = material }
		if shape then
			props.Shape = shape
		end
		if typeof(color) == "string" then
			props.Theme = { Color = color }
		else
			props.Color = color
		end
		table.insert(parts, { part = fxPart(props), offset = offset })
	end

	add(Vector3.new(0.32, 0.42, 1.5), CFrame.new(0, 0, 0), dark, metalMat) -- body
	add(Vector3.new(0.28, 0.14, 1.3), CFrame.new(0, 0.27, -0.05), metal, metalMat) -- top slide
	add(Vector3.new(0.8, 0.17, 0.17), CFrame.new(0, 0.1, -1.1) * turn, metal, metalMat, cylinder) -- barrel
	add(Vector3.new(0.14, 0.26, 0.26), CFrame.new(0, 0.1, -1.48) * turn, "Accent", neon, cylinder) -- muzzle ring
	add(Vector3.new(0.08, 0.22, 0.22), CFrame.new(0, 0.1, -0.95) * turn, "Accent", neon, cylinder) -- barrel ring
	add(Vector3.new(0.24, 0.65, 0.34), CFrame.new(0, -0.45, 0.45) * CFrame.Angles(math.rad(-15), 0, 0), dark, metalMat) -- grip
	add(Vector3.new(0.06, 0.22, 0.3), CFrame.new(0, -0.3, 0.1), metal, metalMat) -- trigger guard
	add(Vector3.new(0.2, 0.35, 0.26), CFrame.new(0, -0.35, -0.3), metal, metalMat) -- magazine
	add(Vector3.new(0.03, 0.07, 1.15), CFrame.new(-0.17, 0.04, -0.1), "Accent", neon) -- left glow strip
	add(Vector3.new(0.03, 0.07, 1.15), CFrame.new(0.17, 0.04, -0.1), "Accent", neon) -- right glow strip
	add(Vector3.new(0.24, 0.24, 0.24), CFrame.new(0, 0.3, 0.55), "AccentGlow", neon, ball) -- energy core
	add(Vector3.new(0.6, 0.15, 0.15), CFrame.new(0, 0.42, 0.05) * turn, dark, metalMat, cylinder) -- scope
	add(Vector3.new(0.04, 0.13, 0.13), CFrame.new(0, 0.42, -0.26) * turn, "AccentGlow", neon, cylinder) -- scope lens
	return parts
end

local function setGunVisible(visible)
	if tpGun.visible == visible then
		return
	end
	tpGun.visible = visible
	for _, gp in ipairs(tpGun.parts) do
		gp.part.Transparency = visible and 0 or 1
	end
	tpGun.beam.Transparency = visible and 0.25 or 1
	tpGun.dot.Transparency = visible and 0 or 1
	if not visible then
		tpGun.ring.Transparency = 1
	end
end

local function gunCFrame(hand, aimPoint, firstPerson)
	local recoil = tpGun.recoil or 0
	local kick = CFrame.new(0, 0, recoil * 0.35) * CFrame.Angles(recoil * 0.3, 0, 0)
	local holdPos
	if firstPerson then
		holdPos = (camera.CFrame * CFrame.new(0.95, -0.8, -2)).Position
	else
		holdPos = hand.Position
	end
	if (aimPoint - holdPos).Magnitude < 0.2 then
		aimPoint = holdPos + camera.CFrame.LookVector
	end
	local cf = CFrame.lookAt(holdPos, aimPoint)
	if not firstPerson then
		cf = cf * GRIP_OFFSET:Inverse()
	end
	return cf * kick
end

function setTeleportGun(on)
	if tpGun.conn then
		tpGun.conn:Disconnect()
	end
	for _, key in ipairs({ "beam", "dot", "ring" }) do
		if tpGun[key] then
			tpGun[key]:Destroy()
		end
	end
	for _, gp in ipairs(tpGun.parts or {}) do
		gp.part:Destroy()
	end
	tpGun = {}
	if not on then
		return
	end

	tpGun.parts = buildGun()
	tpGun.recoil = 0
	tpGun.beam = fxPart({ Name = "Beam", Size = Vector3.new(0.08, 0.08, 1), Transparency = 0.25, Theme = { Color = "Accent" } })
	tpGun.dot = fxPart({ Name = "Dot", Shape = Enum.PartType.Ball, Size = Vector3.one, Theme = { Color = "AccentGlow" } })
	tpGun.ring = fxPart({
		Name = "Ring",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.05, 3.5, 3.5),
		Transparency = 0.5,
		Theme = { Color = "Accent" },
	})

	tpGun.conn = RunService.RenderStepped:Connect(function(dt)
		tpGun.recoil *= math.max(1 - dt * 12, 0)
		local char, root, hum = player.Character, getRoot(), getHumanoid()
		local visible = char ~= nil and root ~= nil and hum ~= nil and hum.Health > 0 and not State.Freecam
		setGunVisible(visible)
		if not visible then
			return
		end

		local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root
		local head = char:FindFirstChild("Head")
		local firstPerson = head ~= nil and (camera.CFrame.Position - head.Position).Magnitude < 1.6
		local hit, normal = tpRaycast(UserInputService:GetMouseLocation())

		local gunCF = gunCFrame(hand, hit, firstPerson)
		for _, gp in ipairs(tpGun.parts) do
			gp.part.CFrame = gunCF * gp.offset
		end

		local origin = (gunCF * MUZZLE_OFFSET).Position
		tpGun.muzzle = origin
		local dist = (hit - origin).Magnitude
		if dist > 0.05 then
			local width = 0.06 + math.sin(os.clock() * 10) * 0.02
			tpGun.beam.Size = Vector3.new(width, width, dist)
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

function flashAt(position, color, size, time)
	local flash = fxPart({
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * 0.3,
		CFrame = CFrame.new(position),
		Transparency = 0.1,
		Color = color,
	})
	tween(flash, time or 0.4, { Size = Vector3.one * size, Transparency = 1 }).Completed:Connect(function()
		flash:Destroy()
	end)
end

function teleportGunFire(point)
	local char, root = player.Character, getRoot()
	if not char or not root then
		return
	end
	local hit, normal = tpRaycast(point)
	if tpGun.muzzle then
		flashAt(tpGun.muzzle, T.AccentGlow, 1.6, 0.15)
	end
	tpGun.recoil = 1
	local destination = hit + (normal or Vector3.yAxis) * 0.5 + Vector3.new(0, 3, 0)
	char:PivotTo(CFrame.new(destination) * root.CFrame.Rotation)
	flashAt(hit, T.AccentGlow, 9, 0.45)
end
end

---------------------------------------------------------------------------
-- PART MAGNET
---------------------------------------------------------------------------
local MAGNET_SHAPES, Magnet, magnetReleaseAll, isCharacterPart
do
MAGNET_SHAPES = {
	"Ring Around You",
	"Straight To You",
	"Above You (Halo)",
	"Below You (Floor)",
	"Tornado",
	"Orbit Sphere",
	"Wall In Front",
}

Magnet = { parts = {}, count = 0, scanTimer = 0 }

local function magnetRelease(part)
	local m = Magnet.parts[part]
	if m then
		m.attachment:Destroy()
		m.align:Destroy()
		Magnet.parts[part] = nil
		Magnet.count -= 1
	end
end

function magnetReleaseAll()
	for part in pairs(Magnet.parts) do
		magnetRelease(part)
	end
	Magnet.count = 0
end

function isCharacterPart(part)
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
end

---------------------------------------------------------------------------
-- FLING
---------------------------------------------------------------------------
local flingPlayer, flinging
do
flinging = false

function flingPlayer(target, quiet)
	if flinging then
		return
	end
	local char, root, hum = player.Character, getRoot(), getHumanoid()
	local theirRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if not (char and root and hum and theirRoot) then
		if not quiet then
			notify("Fling", "Can't reach that player right now.")
		end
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
	if not quiet then
		notify("Fling", flung and ("Sent " .. target.DisplayName .. " flying!") or "Done. If they didn't fly, try again.")
	end
	return flung
end
end

---------------------------------------------------------------------------
-- FULLBRIGHT
---------------------------------------------------------------------------
local setFullbright
do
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

function setFullbright(on)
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
end

---------------------------------------------------------------------------
-- ESP
---------------------------------------------------------------------------
local ESP, espOn, removeESP, buildESP, refreshESP, recolorESP
do
ESP = {}

function espOn()
	return State.ESP or State.ESPNames or State.Tracers or State.ESPBoxes
end

local function espColor(plr)
	if State.TeamColors and plr.Team then
		return plr.TeamColor.Color
	end
	return State.ESPColor
end

function removeESP(plr)
	local e = ESP[plr]
	if not e then
		return
	end
	for _, key in ipairs({ "Highlight", "Tag", "Tracer", "Box" }) do
		if e[key] then
			e[key]:Destroy()
		end
	end
	ESP[plr] = nil
end

function buildESP(plr)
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
			FillTransparency = State.ESPFill,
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

	if State.ESPBoxes then
		e.Box = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = tracerLayer,
		}, { stroke(T.Black, 3, 0.5) })
		e.BoxStroke = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = e.Box,
		}, { stroke(color, 1.5, 0) })
	end
	ESP[plr] = e
end

function refreshESP()
	for _, plr in ipairs(Players:GetPlayers()) do
		if espOn() then
			buildESP(plr)
		else
			removeESP(plr)
		end
	end
end

function recolorESP()
	for plr, e in pairs(ESP) do
		local color = espColor(plr)
		if e.Highlight then
			e.Highlight.FillColor = color
			e.Highlight.FillTransparency = State.ESPFill
		end
		if e.Info then
			e.Info.TextColor3 = color
		end
		if e.Tracer then
			e.Tracer.BackgroundColor3 = color
		end
		if e.BoxStroke then
			e.BoxStroke:FindFirstChildOfClass("UIStroke").Color = color
		end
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
			local dist = myRoot and (myRoot.Position - root.Position).Magnitude or 0
			local inRange = dist <= State.ESPMaxDistance
			if e.Highlight then
				e.Highlight.Enabled = inRange
			end
			if e.Tag then
				e.Tag.Enabled = inRange
			end

			if updateText and e.Info then
				local godly = hum.MaxHealth == math.huge or hum.Health == math.huge
				local hp = godly and "GOD" or (math.floor(hum.Health) .. " HP")
				local info = math.floor(dist) .. "m  •  " .. hp
				if State.ESPTools then
					local tool = char:FindFirstChildOfClass("Tool")
					if tool then
						info ..= "  •  " .. tool.Name
					end
				end
				e.Info.Text = info
				local pct = godly and 1 or math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				e.HP.Size = UDim2.fromScale(pct, 1)
				e.HP.BackgroundColor3 = Color3.fromRGB(255, 50, 60):Lerp(Color3.fromRGB(80, 255, 120), pct)
			end

			local pos, onScreen = camera:WorldToViewportPoint(root.Position)
			if e.Tracer then
				if onScreen and inRange then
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
			if e.Box then
				local head = char:FindFirstChild("Head") or root
				local top = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1, 0))
				local bottom = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
				if onScreen and inRange and top.Z > 0 then
					local h = math.abs(bottom.Y - top.Y)
					e.Box.Visible = true
					e.Box.Position = UDim2.fromOffset((top.X + bottom.X) / 2, (top.Y + bottom.Y) / 2)
					e.Box.Size = UDim2.fromOffset(h * 0.6, h)
				else
					e.Box.Visible = false
				end
			end
		else
			if e.Tracer then
				e.Tracer.Visible = false
			end
			if e.Box then
				e.Box.Visible = false
			end
		end
	end
end)
end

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
local setCrosshairStyle
do
	local arms = {}
	for i, arm in ipairs({
		{ UDim2.new(0.5, 0, 0, 0), UDim2.fromOffset(2, 9), Vector2.new(0.5, 0) },
		{ UDim2.new(0.5, 0, 1, 0), UDim2.fromOffset(2, 9), Vector2.new(0.5, 1) },
		{ UDim2.new(0, 0, 0.5, 0), UDim2.fromOffset(9, 2), Vector2.new(0, 0.5) },
		{ UDim2.new(1, 0, 0.5, 0), UDim2.fromOffset(9, 2), Vector2.new(1, 0.5) },
	}) do
		arms[i] = create("Frame", {
			Position = arm[1],
			Size = arm[2],
			AnchorPoint = arm[3],
			BorderSizePixel = 0,
			Theme = { BackgroundColor3 = "Accent" },
			Parent = crosshair,
		}, { stroke(T.Black, 1, 0.5) })
	end
	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(4, 4),
		BorderSizePixel = 0,
		Theme = { BackgroundColor3 = "AccentGlow" },
		Parent = crosshair,
	}, { round() })
	local ring = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = crosshair,
	}, { round() })
	create("UIStroke", { Thickness = 2, Theme = { Color = "Accent" }, Parent = ring })
	local crosshairScale = create("UIScale", { Parent = crosshair })

	-- styles: Cross, Dot, Circle, Cross + Circle, T-Shape
	function setCrosshairStyle(style, size)
		local showArms = style == "Cross" or style == "Cross + Circle" or style == "T-Shape"
		for i, arm in ipairs(arms) do
			arm.Visible = showArms and not (style == "T-Shape" and i == 1)
		end
		ring.Visible = style == "Circle" or style == "Cross + Circle"
		dot.Size = style == "Dot" and UDim2.fromOffset(7, 7) or UDim2.fromOffset(4, 4)
		if size then
			crosshairScale.Scale = size
		end
	end
end

---------------------------------------------------------------------------
-- AIMBOT + TRIGGERBOT
---------------------------------------------------------------------------
local npcCache, npcTimer, Holder
do
local fovCircle = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Visible = false,
	Theme = { BackgroundColor3 = "Accent" },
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
local targetInfo = label({
	Text = "",
	Font = T.FontMed,
	TextSize = 11,
	TextColor3 = T.White,
	RichText = true,
	TextStrokeTransparency = 0.4,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Top,
	AnchorPoint = Vector2.new(0.5, 0),
	Size = UDim2.fromOffset(260, 30),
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
npcCache, npcTimer = {}, 10
local aimParams = RaycastParams.new()
aimParams.FilterType = Enum.RaycastFilterType.Exclude

-- (declared above) Holder -- the menu window (made further down)

local function hideTargetVisuals()
	reticle.Visible = false
	targetInfo.Visible = false
	aimLine.Visible = false
	aimHighlight.Enabled = false
end

local function aimPartOf(model)
	if State.AimPart == "Closest Part" then
		local mouse = UserInputService:GetMouseLocation()
		local best, bestDist = nil, math.huge
		for _, part in ipairs(model:GetChildren()) do
			if part:IsA("BasePart") then
				local sp, onScreen = camera:WorldToViewportPoint(part.Position)
				if onScreen then
					local d = (Vector2.new(sp.X, sp.Y) - mouse).Magnitude
					if d < bestDist then
						best, bestDist = part, d
					end
				end
			end
		end
		if best then
			return best
		end
	end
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

local friendCache = setmetatable({}, { __mode = "k" })
local function isFriend(plr)
	local known = friendCache[plr]
	if known == nil then
		friendCache[plr] = false
		task.spawn(function()
			local ok, result = pcall(player.IsFriendsWithAsync, player, plr.UserId)
			friendCache[plr] = ok and result == true
		end)
		return false
	end
	return known
end

local function isValidModel(model)
	local plr = Players:GetPlayerFromCharacter(model)
	if plr then
		if plr == player then
			return false
		end
		if State.IgnoreFriends and isFriend(plr) then
			return false
		end
		local sameTeam = plr.Team ~= nil and plr.Team == player.Team
		return not (State.AimTeamCheck and sameTeam)
	end
	return State.AimNPCs
end

local function aimCandidates()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and isValidModel(plr.Character) then
			table.insert(list, plr.Character)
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
	local myRoot = getRoot()
	if myRoot and (part.Position - myRoot.Position).Magnitude > State.AimMaxDistance then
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
	local best, bestScore = nil, math.huge
	local myRoot = getRoot()
	for _, model in ipairs(aimCandidates()) do
		local part = aimPartOf(model)
		if part then
			local screen = targetScreenPos(part, center, State.AimFOV)
			if screen then
				local score
				if State.AimPriority == "Closest Distance" then
					score = myRoot and (part.Position - myRoot.Position).Magnitude or 0
				elseif State.AimPriority == "Lowest Health" then
					score = model:FindFirstChildOfClass("Humanoid").Health
				else
					score = (screen - center).Magnitude
				end
				if score < bestScore then
					best, bestScore = part, score
				end
			end
		end
	end
	return best
end

-- aim a little ahead of moving targets
local function predictedPosition(part)
	local lead = State.AimPrediction / 100 * 0.25
	return part.Position + part.AssemblyLinearVelocity * lead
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

-- triggerbot: uses the tool you're holding when your crosshair is on a target
local lastTrigger = 0
local function triggerbotStep(center)
	if not State.Triggerbot or pointInMenu(center) then
		return
	end
	local char = player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then
		return
	end
	local ray = camera:ViewportPointToRay(center.X, center.Y)
	aimParams.FilterDescendantsInstances = { char, fxFolder }
	local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, aimParams)
	local model = result and result.Instance:FindFirstAncestorOfClass("Model")
	local hum = model and model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or not isValidModel(model) then
		return
	end
	local now = os.clock()
	if now - lastTrigger >= math.max(State.TriggerDelay / 1000, 0.05) then
		lastTrigger = now
		tool:Activate()
	end
end

-- auto fire: keeps using your tool while you hold left click
local lastAutoFire = 0
local function autoFireStep(center)
	if not State.AutoFire or pointInMenu(center) or State.TeleportGun or State.Deleter then
		return
	end
	if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
		return
	end
	local char = player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then
		return
	end
	local now = os.clock()
	if now - lastAutoFire >= 1 / State.AutoFireRate then
		lastAutoFire = now
		tool:Activate()
	end
end

-- melee aura: swings your tool when someone gets close
local lastAura = 0
local function meleeAuraStep()
	if not State.MeleeAura or os.clock() - lastAura < 0.12 then
		return
	end
	local char, myRoot = player.Character, getRoot()
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool or not myRoot then
		return
	end
	for _, model in ipairs(aimCandidates()) do
		local root = model:FindFirstChild("HumanoidRootPart")
		local hum = model:FindFirstChildOfClass("Humanoid")
		if root and hum and hum.Health > 0 and (root.Position - myRoot.Position).Magnitude <= State.AuraRange then
			lastAura = os.clock()
			if State.AuraFace then
				myRoot.CFrame = CFrame.lookAt(myRoot.Position, Vector3.new(root.Position.X, myRoot.Position.Y, root.Position.Z))
			end
			tool:Activate()
			return
		end
	end
end

-- target HUD: a card at the top of the screen for whoever the aimbot is on
local thumbCache = {}
local targetCard = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 64),
	Size = UDim2.fromOffset(260, 62),
	Visible = false,
	Theme = { BackgroundColor3 = "Bg" },
	Parent = aimLayer,
}, { corner(10), stroke("Accent", 1.5, 0.2) })
local cardPic = create("ImageLabel", {
	Position = UDim2.fromOffset(8, 8),
	Size = UDim2.fromOffset(46, 46),
	Image = "",
	Theme = { BackgroundColor3 = "Row" },
	Parent = targetCard,
}, { corner(8) })
local cardName = label({
	Text = "",
	TextSize = 14,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Position = UDim2.fromOffset(64, 8),
	Size = UDim2.new(1, -72, 0, 18),
	Parent = targetCard,
})
local cardInfo = label({
	Text = "",
	Font = T.FontMed,
	TextSize = 11,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Position = UDim2.fromOffset(64, 27),
	Size = UDim2.new(1, -72, 0, 14),
	Theme = { TextColor3 = "SubText" },
	Parent = targetCard,
})
local cardBarBack = create("Frame", {
	Position = UDim2.fromOffset(64, 46),
	Size = UDim2.new(1, -74, 0, 6),
	BorderSizePixel = 0,
	Theme = { BackgroundColor3 = "Off" },
	Parent = targetCard,
}, { round() })
local cardBar = create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BorderSizePixel = 0,
	BackgroundColor3 = Color3.fromRGB(80, 255, 120),
	Parent = cardBarBack,
}, { round() })

RunService.RenderStepped:Connect(function()
	local model = State.Aimbot and State.TargetHUD and aimTarget and aimTarget.Parent
	local hum = model and model:FindFirstChildOfClass("Humanoid")
	if not hum then
		targetCard.Visible = false
		return
	end
	targetCard.Visible = true
	local plr = Players:GetPlayerFromCharacter(model)
	local myRoot = getRoot()
	local dist = myRoot and math.floor((aimTarget.Position - myRoot.Position).Magnitude) or 0
	local godly = hum.Health == math.huge or hum.MaxHealth == math.huge
	cardName.Text = plr and plr.DisplayName or model.Name
	cardInfo.Text = (plr and ("@" .. plr.Name) or "NPC") .. "  •  "
		.. (godly and "GOD" or tostring(math.floor(hum.Health))) .. " HP  •  " .. dist .. "m"
	local pct = godly and 1 or math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
	cardBar.Size = UDim2.fromScale(pct, 1)
	cardBar.BackgroundColor3 = Color3.fromRGB(255, 50, 60):Lerp(Color3.fromRGB(80, 255, 120), pct)
	if plr then
		local image = thumbCache[plr.UserId]
		if image == nil then
			thumbCache[plr.UserId] = false
			task.spawn(function()
				local ok, url = pcall(function()
					return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				thumbCache[plr.UserId] = ok and url or false
			end)
		end
		cardPic.Image = image or ""
	else
		cardPic.Image = ""
	end
end)

RunService:BindToRenderStep("ChinsAimbot", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if State.Freecam then
		aimTarget = nil
		fovCircle.Visible = false
		hideTargetVisuals()
		return
	end

	if State.AimNPCs and (State.Aimbot or State.Triggerbot or State.MeleeAura) then
		npcTimer += dt
		if npcTimer >= 2 then
			npcTimer = 0
			npcCache = {}
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
					local model = obj.Parent
					if model ~= player.Character and not Players:GetPlayerFromCharacter(model) and not model:IsDescendantOf(fxFolder) then
						table.insert(npcCache, model)
					end
				end
			end
		end
	end

	local center = UserInputService:GetMouseLocation()
	triggerbotStep(center)
	autoFireStep(center)
	meleeAuraStep()

	if not State.Aimbot then
		aimTarget = nil
		fovCircle.Visible = false
		hideTargetVisuals()
		return
	end

	fovCircle.Visible = State.ShowFOV
	fovCircle.BackgroundTransparency = State.FOVFilled and 0.9 or 1
	fovCircle.Position = UDim2.fromOffset(center.X, center.Y)
	fovCircle.Size = UDim2.fromOffset(State.AimFOV * 2, State.AimFOV * 2)

	local held = aimKeyHeld() and not pointInMenu(center)

	-- stick to the same target while aiming, otherwise pick the best one
	local keep = held
		and State.StickyAim
		and aimTarget
		and aimTarget.Parent
		and targetScreenPos(aimTarget, center, State.AimFOV * 1.5)
	if not keep then
		aimTarget = findAimTarget(center)
	end

	if not aimTarget then
		hideTargetVisuals()
		return
	end

	local sp = camera:WorldToViewportPoint(aimTarget.Position)
	local screen = Vector2.new(sp.X, sp.Y)
	local show = State.ShowTarget
	reticle.Visible = show
	reticle.Position = UDim2.fromOffset(screen.X, screen.Y)
	reticle.Rotation = (os.clock() * 120) % 360
	reticleStroke.Thickness = held and 3 or 2
	aimHighlight.Enabled = show
	aimHighlight.Adornee = aimTarget.Parent

	local model = aimTarget.Parent
	local hum = model:FindFirstChildOfClass("Humanoid")
	local plr = Players:GetPlayerFromCharacter(model)
	local myRoot = getRoot()
	local lines = {}
	if held then
		table.insert(lines, "<font color=\"" .. hex(T.AccentGlow) .. "\"><b>LOCKED</b></font>")
	end
	if State.TargetInfo and hum then
		local dist = myRoot and math.floor((aimTarget.Position - myRoot.Position).Magnitude) or 0
		local hp = hum.Health == math.huge and "GOD" or tostring(math.floor(hum.Health))
		table.insert(lines, (plr and plr.DisplayName or model.Name) .. "  •  " .. hp .. " HP  •  " .. dist .. "m")
	end
	targetInfo.Visible = show and #lines > 0
	targetInfo.Text = table.concat(lines, "\n")
	targetInfo.Position = UDim2.fromOffset(screen.X, screen.Y + 18)

	local delta = screen - center
	aimLine.Visible = show and delta.Magnitude > 4
	aimLine.Position = UDim2.fromOffset((screen.X + center.X) / 2, (screen.Y + center.Y) / 2)
	aimLine.Size = UDim2.fromOffset(delta.Magnitude, 1)
	aimLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))

	if held then
		local goal = CFrame.lookAt(camera.CFrame.Position, predictedPosition(aimTarget))
		local smooth = State.AimSmooth / 100
		local alpha = 1 - smooth ^ (dt * 60)
		camera.CFrame = camera.CFrame:Lerp(goal, math.clamp(alpha, 0, 1))
	end
end)
end

---------------------------------------------------------------------------
-- EXTRA MOVEMENT: air walk, bunny hop, anti-void, dash
---------------------------------------------------------------------------
local setAirWalk, lastSafeSpot, dash
do
local airWalk = {}

function setAirWalk(on)
	if airWalk.conn then airWalk.conn:Disconnect() end
	if airWalk.part then airWalk.part:Destroy() end
	airWalk = {}
	if not on then
		return
	end
	airWalk.part = fxPart({
		Name = "AirWalk",
		Size = Vector3.new(6, 0.4, 6),
		Transparency = 0.75,
		Theme = { Color = "Accent" },
	})
	airWalk.part.CanCollide = true
	airWalk.part.CanQuery = true -- so your character knows it's standing on it
	airWalk.conn = RunService.Heartbeat:Connect(function(dt)
		local root, hum = getRoot(), getHumanoid()
		if not root or not hum then
			return
		end
		local feet = root.Position.Y - root.Size.Y / 2 - hum.HipHeight
		if not airWalk.y then
			airWalk.y = feet - 0.2
		end
		local typing = UserInputService:GetFocusedTextBox() ~= nil
		if not typing and (keyDown(Enum.KeyCode.LeftControl) or keyDown(Enum.KeyCode.Q)) then
			airWalk.y -= 25 * dt
		elseif root.AssemblyLinearVelocity.Y <= 0.5 and feet - 0.2 > airWalk.y then
			airWalk.y = feet - 0.2
		end
		airWalk.part.CFrame = CFrame.new(root.Position.X, airWalk.y, root.Position.Z)
	end)
end

-- (declared above) lastSafeSpot
RunService.Heartbeat:Connect(function()
	local root, hum = getRoot(), getHumanoid()
	if not root or not hum or hum.Health <= 0 then
		return
	end
	-- (Bunny Hop lives in the v8 section now: setting Humanoid.Jump here got undone by the game's controls)
	if State.AntiVoid then
		if hum.FloorMaterial ~= Enum.Material.Air then
			lastSafeSpot = root.CFrame
		end
		if lastSafeSpot and root.Position.Y < workspace.FallenPartsDestroyHeight + 50 then
			root.AssemblyLinearVelocity = Vector3.zero
			player.Character:PivotTo(lastSafeSpot + Vector3.new(0, 4, 0))
			notify("Anti-Void", "Caught you! You're back on solid ground.")
		end
	end
end)

local lastDash = 0
function dash()
	local root, hum = getRoot(), getHumanoid()
	if not root or not hum or os.clock() - lastDash < 0.4 then
		return
	end
	local dir = hum.MoveDirection
	if dir.Magnitude < 0.1 then
		local look = camera.CFrame.LookVector
		dir = Vector3.new(look.X, 0, look.Z)
	end
	if dir.Magnitude < 0.01 then
		return
	end
	lastDash = os.clock()
	root.AssemblyLinearVelocity = dir.Unit * State.DashPower + Vector3.new(0, 8, 0)
	local base = camera.FieldOfView
	tween(camera, 0.08, { FieldOfView = base + 12 }).Completed:Connect(function()
		tween(camera, 0.35, { FieldOfView = base })
	end)
end
end

---------------------------------------------------------------------------
-- EXTRA VISUALS: x-ray, third person, zoom
---------------------------------------------------------------------------
local xrayParts, setXRay, setThirdPerson, setZoom
do
xrayParts = {}

function setXRay(on)
	for part in pairs(xrayParts) do
		if part.Parent then
			part.LocalTransparencyModifier = 0
		end
	end
	table.clear(xrayParts)
	if not on then
		return
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj ~= workspace.Terrain and not obj:IsDescendantOf(fxFolder) and not isCharacterPart(obj) then
			obj.LocalTransparencyModifier = State.XRayAmount
			xrayParts[obj] = true
		end
	end
end

local thirdPerson = {}
function setThirdPerson(on)
	if on then
		thirdPerson = {
			mode = player.CameraMode,
			max = player.CameraMaxZoomDistance,
			min = player.CameraMinZoomDistance,
		}
		task.spawn(function()
			while State.ThirdPerson do
				player.CameraMode = Enum.CameraMode.Classic
				player.CameraMaxZoomDistance = State.MaxZoom
				player.CameraMinZoomDistance = 0.5
				task.wait(0.5)
			end
		end)
	elseif thirdPerson.mode then
		player.CameraMode = thirdPerson.mode
		player.CameraMaxZoomDistance = thirdPerson.max
		player.CameraMinZoomDistance = thirdPerson.min
		thirdPerson = {}
	end
end

local zooming, zoomRestore = false, nil
function setZoom(on)
	if on == zooming then
		return
	end
	zooming = on
	if on then
		zoomRestore = camera.FieldOfView
		tween(camera, 0.2, { FieldOfView = State.ZoomFOV })
	else
		tween(camera, 0.2, { FieldOfView = zoomRestore or DEFAULT_FOV })
	end
end
end

---------------------------------------------------------------------------
-- EXTRA FUN: trail, disco, earthquake, flop, fireworks, part deleter, orbit
---------------------------------------------------------------------------
local stopTrail, startTrail, setDisco, setFlop, rocketLaunch, fireworksShow, deletePart, undoDelete, restoreAllDeleted
do
local trail = {}

function stopTrail()
	for _, key in ipairs({ "trail", "a0", "a1" }) do
		if trail[key] then
			trail[key]:Destroy()
		end
	end
	trail = {}
end

function startTrail()
	stopTrail()
	local root = getRoot()
	if not root then
		return
	end
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
	end
	trail.a0 = create("Attachment", { Name = "ChinsTrail0", Position = Vector3.new(0, 0.9, 0), Parent = root })
	trail.a1 = create("Attachment", { Name = "ChinsTrail1", Position = Vector3.new(0, -0.9, 0), Parent = root })
	trail.trail = create("Trail", {
		Attachment0 = trail.a0,
		Attachment1 = trail.a1,
		Color = ColorSequence.new(keys),
		Lifetime = 0.7,
		LightEmission = 1,
		FaceCamera = true,
		Transparency = NumberSequence.new(0.15, 1),
		Parent = root,
	})
end

local disco = {}
function setDisco(on)
	if disco.effect then
		disco.effect:Destroy()
	end
	disco = {}
	if not on then
		return
	end
	local effect = create("ColorCorrectionEffect", {
		Name = "ChinsDisco",
		Saturation = 0.5,
		Contrast = 0.15,
		Parent = Lighting,
	})
	disco.effect = effect
	task.spawn(function()
		while State.Disco and effect.Parent do
			tween(effect, 0.25, { TintColor = Color3.fromHSV(rng:NextNumber(), 0.55, 1) })
			task.wait(0.3)
		end
	end)
end

RunService:BindToRenderStep("ChinsEarthquake", Enum.RenderPriority.Camera.Value + 3, function()
	if State.Earthquake and not State.Freecam then
		local shake = Vector3.new(rand(-1, 1), rand(-1, 1), rand(-1, 1))
		camera.CFrame += shake * State.QuakeIntensity * 0.06
	end
end)

function setFlop(on)
	local hum, root = getHumanoid(), getRoot()
	if not hum then
		return
	end
	if on then
		hum.PlatformStand = true
		if root then
			root.AssemblyAngularVelocity = Vector3.new(rand(-6, 6), 0, rand(-6, 6))
		end
	elseif not State.Fly then
		hum.PlatformStand = false
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end

function rocketLaunch()
	local root = getRoot()
	if root then
		root.AssemblyLinearVelocity = Vector3.new(0, 250, 0)
		flashAt(root.Position - Vector3.new(0, 3, 0), T.AccentGlow, 8, 0.4)
	end
end

local function firework(origin)
	local hue = rng:NextNumber()
	local rocket = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.6, CFrame = CFrame.new(origin), Color = Color3.fromHSV(hue, 0.8, 1) })
	local peak = origin + Vector3.new(rand(-8, 8), rand(28, 40), rand(-8, 8))
	tween(rocket, 0.8, { Position = peak }, Enum.EasingStyle.Quad).Completed:Wait()
	rocket:Destroy()
	flashAt(peak, Color3.fromHSV(hue, 0.4, 1), 6, 0.3)
	for _ = 1, 30 do
		local dir = Vector3.new(rand(-1, 1), rand(-1, 1), rand(-1, 1))
		if dir.Magnitude < 0.05 then
			dir = Vector3.yAxis
		end
		local spark = fxPart({
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * 0.45,
			CFrame = CFrame.new(peak),
			Color = Color3.fromHSV((hue + rand(-0.08, 0.08)) % 1, 0.8, 1),
		})
		local goal = peak + dir.Unit * rand(8, 15) - Vector3.new(0, 4, 0)
		tween(spark, 1.4, { Position = goal, Transparency = 1, Size = Vector3.one * 0.1 }, Enum.EasingStyle.Quad).Completed:Connect(function()
			spark:Destroy()
		end)
	end
end

function fireworksShow()
	local root = getRoot()
	if not root then
		return
	end
	for _ = 1, 6 do
		task.spawn(firework, root.Position)
		task.wait(0.3)
	end
end

-- part deleter: hides parts on YOUR screen only
local deleter = { hidden = {}, order = {} }
local deleterBox = create("SelectionBox", {
	Name = "ChinsDeleterBox",
	LineThickness = 0.04,
	SurfaceTransparency = 0.85,
	Theme = { Color3 = "Accent", SurfaceColor3 = "Accent" },
	Parent = fxFolder,
})

local function deleterTarget()
	local loc = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(loc.X, loc.Y)
	tpParams.FilterDescendantsInstances = { player.Character, fxFolder }
	local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, tpParams)
	local part = result and result.Instance
	if part and part:IsA("BasePart") and part ~= workspace.Terrain and not isCharacterPart(part) then
		return part
	end
	return nil
end

RunService.RenderStepped:Connect(function()
	if State.Deleter and not State.Freecam then
		deleterBox.Adornee = deleterTarget()
	elseif deleterBox.Adornee then
		deleterBox.Adornee = nil
	end
end)

function deletePart()
	local part = deleterTarget()
	if not part or deleter.hidden[part] then
		return
	end
	deleter.hidden[part] = { part.Transparency, part.CanCollide, part.CanQuery }
	table.insert(deleter.order, part)
	flashAt(part.Position, T.AccentGlow, math.clamp(part.Size.Magnitude, 2, 12), 0.3)
	part.Transparency = 1
	part.CanCollide = false
	part.CanQuery = false
end

local function restorePart(part)
	local saved = deleter.hidden[part]
	if saved and part.Parent then
		part.Transparency, part.CanCollide, part.CanQuery = saved[1], saved[2], saved[3]
	end
	deleter.hidden[part] = nil
end

function undoDelete()
	local part = table.remove(deleter.order)
	if part then
		restorePart(part)
	end
end

function restoreAllDeleted()
	for part in pairs(deleter.hidden) do
		restorePart(part)
	end
	table.clear(deleter.order)
end

-- orbit / follow the player picked in the Players tab
local orbitAngle = 0
RunService.Heartbeat:Connect(function(dt)
	if not (State.Orbit or State.Follow) then
		return
	end
	local target = selectedTarget
	local theirRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	local char, root, hum = player.Character, getRoot(), getHumanoid()
	if not theirRoot or not root or not hum or target == player then
		return
	end
	if State.Orbit then
		orbitAngle += dt * State.OrbitSpeed
		local offset = Vector3.new(math.cos(orbitAngle), 0, math.sin(orbitAngle)) * State.OrbitRadius
		local pos = theirRoot.Position + offset
		char:PivotTo(CFrame.lookAt(pos, theirRoot.Position))
		root.AssemblyLinearVelocity = Vector3.zero
	elseif (theirRoot.Position - root.Position).Magnitude > 7 then
		hum:MoveTo(theirRoot.Position)
	end
end)
end

---------------------------------------------------------------------------
-- HUD: watermark + list of active features (top right of the screen)
---------------------------------------------------------------------------
local watermark, watermarkText, hudToggles, refreshActiveList, panic
do
local hudLayer = create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -14, 0, 10),
	Size = UDim2.fromOffset(300, 600),
	BackgroundTransparency = 1,
	ZIndex = 30,
	Parent = gui,
}, {
	create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

watermark = create("Frame", {
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 26),
	LayoutOrder = 0,
	Visible = false,
	Theme = { BackgroundColor3 = "Bg" },
	Parent = hudLayer,
}, {
	corner(6),
	stroke("Stroke", 1, 0),
	create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
})
create("Frame", {
	Position = UDim2.new(0, -10, 0, 0),
	Size = UDim2.new(1, 20, 0, 2),
	BackgroundColor3 = T.White,
	BorderSizePixel = 0,
	Parent = watermark,
}, { accentGradient(0) })
watermarkText = label({
	Text = "",
	TextSize = 12,
	RichText = true,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromScale(0, 1),
	Parent = watermark,
})

local activeList = create("Frame", {
	AutomaticSize = Enum.AutomaticSize.Y,
	Size = UDim2.new(1, 0, 0, 0),
	BackgroundTransparency = 1,
	LayoutOrder = 1,
	Parent = hudLayer,
}, {
	create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

hudToggles = {} -- { name, api } for every feature switch

function refreshActiveList()
	for _, child in ipairs(activeList:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	if not Settings.ActiveList then
		return
	end
	local names = {}
	for _, h in ipairs(hudToggles) do
		if h.api.Get() then
			table.insert(names, h.name)
		end
	end
	table.sort(names, function(a, b)
		return #a > #b
	end)
	for i, name in ipairs(names) do
		local item = create("Frame", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			BackgroundTransparency = 0.15,
			LayoutOrder = i,
			Theme = { BackgroundColor3 = "Bg" },
			Parent = activeList,
		}, {
			create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }),
		})
		create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 10, 0, 0),
			Size = UDim2.new(0, 2, 1, 0),
			BorderSizePixel = 0,
			Theme = { BackgroundColor3 = "Accent" },
			Parent = item,
		})
		label({
			Text = name,
			TextSize = 12,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			Parent = item,
		})
	end
end

function panic()
	for _, h in ipairs(hudToggles) do
		h.api.Set(false)
	end
	notify("Panic", "Every feature is turned off.", nil, true)
end
end

---------------------------------------------------------------------------
-- MORE FEATURES (v4)
---------------------------------------------------------------------------
local Extra = {}

do -- MOVEMENT: sprint, glide, wall climb, low gravity (just you), anti-fling, freeze, respawn here
	local climbParams = RaycastParams.new()
	climbParams.FilterType = Enum.RaycastFilterType.Exclude
	local sprintBase, sprintHum = nil, nil
	local gravity = nil

	local function clearGravity()
		if gravity then
			gravity.force:Destroy()
			gravity.att:Destroy()
			gravity = nil
		end
	end

	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		if not root or not hum or hum.Health <= 0 then
			sprintBase, sprintHum = nil, nil
			clearGravity()
			return
		end
		local typing = UserInputService:GetFocusedTextBox() ~= nil

		-- sprint (hold the sprint key)
		if sprintHum ~= hum then
			sprintBase, sprintHum = nil, hum
		end
		local wantSprint = State.Sprint and not typing and KEYBINDS.Sprint ~= nil and keyDown(KEYBINDS.Sprint)
		if wantSprint then
			if not sprintBase then
				sprintBase = hum.WalkSpeed
			end
			hum.WalkSpeed = sprintBase * State.SprintMultiplier
		elseif sprintBase then
			hum.WalkSpeed = walkTouched and State.WalkSpeed or sprintBase
			sprintBase = nil
		end

		-- glide (hold Space while falling)
		local vel = root.AssemblyLinearVelocity
		if State.Glide and not typing and hum.FloorMaterial == Enum.Material.Air
			and keyDown(Enum.KeyCode.Space) and vel.Y < -State.GlideFall then
			vel = Vector3.new(vel.X, -State.GlideFall, vel.Z)
			root.AssemblyLinearVelocity = vel
		end

		-- wall climb (walk into a wall)
		if State.WallClimb and not State.Fly and hum.MoveDirection.Magnitude > 0.1 then
			climbParams.FilterDescendantsInstances = { player.Character, fxFolder }
			local hit = workspace:Raycast(root.Position, hum.MoveDirection.Unit * 2.6, climbParams)
			if hit and math.abs(hit.Normal.Y) < 0.5 then
				root.AssemblyLinearVelocity = Vector3.new(vel.X, State.ClimbSpeed, vel.Z)
			end
		end

		-- low gravity just for you (pushes you up a bit every frame)
		if State.LowGravity and State.MyGravity < 100 then
			if not gravity or gravity.root ~= root then
				clearGravity()
				local att = create("Attachment", { Name = "ChinsGravity", Parent = root })
				local force = create("VectorForce", {
					Name = "ChinsGravity",
					Attachment0 = att,
					RelativeTo = Enum.ActuatorRelativeTo.World,
					ApplyAtCenterOfMass = true,
					Force = Vector3.zero,
					Parent = root,
				})
				gravity = { root = root, att = att, force = force }
			end
			gravity.force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * (1 - State.MyGravity / 100), 0)
		elseif gravity then
			clearGravity()
		end

		-- anti-fling: stop crazy spinning that isn't yours
		if State.AntiFling and not State.Spin and not State.Flop and not flinging then
			if root.AssemblyAngularVelocity.Magnitude > 40 then
				root.AssemblyAngularVelocity = Vector3.zero
			end
		end
	end)

	-- anti-fling: other players' bodies can't push you around
	RunService.Stepped:Connect(function()
		if not State.AntiFling or flinging then
			return
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				for _, part in ipairs(plr.Character:GetDescendants()) do
					if part:IsA("BasePart") and part.CanCollide then
						part.CanCollide = false
					end
				end
			end
		end
	end)

	function Extra.setFreeze(on)
		local root = getRoot()
		if root then
			root.Anchored = on
		end
	end

	local deathSpot
	local function hookCharacter(char)
		local hum = char:WaitForChild("Humanoid", 10)
		local root = char:WaitForChild("HumanoidRootPart", 10)
		if not hum or not root then
			return
		end
		if State.RespawnHere and deathSpot then
			task.wait(0.25)
			char:PivotTo(deathSpot)
			notify("Respawn Here", "Back where you died.")
		end
		if State.Freeze then
			root.Anchored = true
		end
		hum.Died:Connect(function()
			deathSpot = root.CFrame
		end)
	end
	player.CharacterAdded:Connect(hookCharacter)
	if player.Character then
		task.spawn(hookCharacter, player.Character)
	end

	function Extra.resetCharacter()
		local hum = getHumanoid()
		if hum then
			hum.Health = 0
		end
	end

	function Extra.teleportUp()
		local char, root = player.Character, getRoot()
		if char and root then
			char:PivotTo(root.CFrame + Vector3.new(0, 100, 0))
		end
	end

	function Extra.toSpawn()
		local best
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("SpawnLocation") and obj.Enabled then
				local mine = obj.Neutral or (player.Team ~= nil and obj.TeamColor == player.TeamColor)
				if mine or not best then
					best = obj
					if mine then
						break
					end
				end
			end
		end
		local char = player.Character
		if best and char then
			char:PivotTo(best.CFrame + Vector3.new(0, best.Size.Y / 2 + 3, 0))
		else
			notify("Spawn", "Couldn't find a spawn point in this game.")
		end
	end
end

do -- COMBAT: hitbox expander
	local saved = {}

	local function restore(part)
		local s = saved[part]
		if s and part.Parent then
			part.Size, part.Transparency, part.CanCollide, part.Material, part.Color = s[1], s[2], s[3], s[4], s[5]
		end
		saved[part] = nil
	end

	task.spawn(function()
		while true do
			if State.Hitbox then
				for part in pairs(saved) do
					if not part.Parent then
						saved[part] = nil
					end
				end
				for _, plr in ipairs(Players:GetPlayers()) do
					local char = plr.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					if plr ~= player and root then
						local sameTeam = State.AimTeamCheck and plr.Team ~= nil and plr.Team == player.Team
						if sameTeam then
							restore(root)
						else
							if not saved[root] then
								saved[root] = { root.Size, root.Transparency, root.CanCollide, root.Material, root.Color }
							end
							root.Size = Vector3.one * State.HitboxSize
							root.Transparency = State.HitboxVisible and 0.7 or 1
							root.Material = Enum.Material.ForceField
							root.Color = T.Accent
							root.CanCollide = false
						end
					end
				end
			elseif next(saved) then
				for part in pairs(saved) do
					restore(part)
				end
			end
			task.wait(0.25)
		end
	end)
end

do -- VISUALS: skeletons, off-screen arrows, radar, cinematic bars
	local R15_BONES = {
		{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
		{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
		{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
		{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
	}
	local R6_BONES = {
		{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
	}
	local RADAR_SIZE = 170

	local skeletons, arrows, radarDots = {}, {}, {}

	local function colorOf(plr)
		if State.TeamColors and plr.Team then
			return plr.TeamColor.Color
		end
		return State.ESPColor
	end

	local function newLine()
		return create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Visible = false,
			Parent = tracerLayer,
		})
	end

	local function drawLine(f, a, b, color)
		local d = b - a
		f.Visible = true
		f.BackgroundColor3 = color
		f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
		f.Size = UDim2.fromOffset(d.Magnitude, 2)
		f.Rotation = math.deg(math.atan2(d.Y, d.X))
	end

	local function clearPlayer(plr)
		for _, f in ipairs(skeletons[plr] or {}) do
			f:Destroy()
		end
		skeletons[plr] = nil
		if arrows[plr] then
			arrows[plr]:Destroy()
			arrows[plr] = nil
		end
		if radarDots[plr] then
			radarDots[plr]:Destroy()
			radarDots[plr] = nil
		end
	end
	Players.PlayerRemoving:Connect(clearPlayer)

	-- radar (bottom left)
	local radar = create("Frame", {
		Name = "Radar",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, -14),
		Size = UDim2.fromOffset(RADAR_SIZE, RADAR_SIZE),
		BackgroundTransparency = 0.12,
		Visible = false,
		ZIndex = 3,
		Theme = { BackgroundColor3 = "Bg" },
		Parent = gui,
	}, { round(), stroke("Accent", 1.5, 0.15) })
	for _, s in ipairs({ 0.33, 0.66 }) do
		create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(s, s),
			BackgroundTransparency = 1,
			Parent = radar,
		}, { round(), stroke("Stroke", 1, 0.2) })
	end
	for _, size in ipairs({ UDim2.new(1, -12, 0, 1), UDim2.new(0, 1, 1, -12) }) do
		create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = size,
			BorderSizePixel = 0,
			BackgroundTransparency = 0.4,
			Theme = { BackgroundColor3 = "Stroke" },
			Parent = radar,
		})
	end
	label({
		Text = "▲",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		ZIndex = 3,
		Theme = { TextColor3 = "AccentGlow" },
		Parent = radar,
	})
	local radarRange = label({
		Text = "",
		Font = T.FontMed,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(80, 12),
		Theme = { TextColor3 = "SubText" },
		Parent = radar,
	})

	-- cinematic bars
	local bars = {}
	for i, anchor in ipairs({ Vector2.new(0, 0), Vector2.new(0, 1) }) do
		bars[i] = create("Frame", {
			AnchorPoint = anchor,
			Position = UDim2.fromScale(0, anchor.Y),
			Size = UDim2.fromScale(1, 0),
			BackgroundColor3 = T.Black,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = gui,
		})
	end
	function Extra.setCinematic(on)
		for _, bar in ipairs(bars) do
			tween(bar, 0.6, { Size = UDim2.fromScale(1, on and 0.11 or 0) })
		end
	end

	RunService.RenderStepped:Connect(function()
		local viewport = camera.ViewportSize
		local myRoot = getRoot()
		local camCF = camera.CFrame
		local look = camCF.LookVector
		local flat = CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
		radar.Visible = State.Radar
		if State.Radar then
			radarRange.Text = State.RadarRange .. " STUDS"
		end

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				local char = plr.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local alive = root ~= nil and hum ~= nil and hum.Health > 0
				local color = colorOf(plr)
				local dist = (alive and myRoot) and (root.Position - myRoot.Position).Magnitude or 0
				local inRange = dist <= State.ESPMaxDistance

				-- skeleton
				local lines = skeletons[plr]
				if State.Skeleton and alive and inRange then
					local bones = char:FindFirstChild("UpperTorso") and R15_BONES or R6_BONES
					if not lines or #lines ~= #bones then
						for _, f in ipairs(lines or {}) do
							f:Destroy()
						end
						lines = {}
						for i = 1, #bones do
							lines[i] = newLine()
						end
						skeletons[plr] = lines
					end
					for i, bone in ipairs(bones) do
						local a, b = char:FindFirstChild(bone[1]), char:FindFirstChild(bone[2])
						local f = lines[i]
						if a and b then
							local pa, onA = camera:WorldToViewportPoint(a.Position)
							local pb, onB = camera:WorldToViewportPoint(b.Position)
							if onA and onB then
								drawLine(f, Vector2.new(pa.X, pa.Y), Vector2.new(pb.X, pb.Y), color)
							else
								f.Visible = false
							end
						else
							f.Visible = false
						end
					end
				elseif lines then
					for _, f in ipairs(lines) do
						f.Visible = false
					end
				end

				-- arrows at the edge of the screen for players you can't see
				local arrow = arrows[plr]
				local showArrow = false
				if State.Arrows and alive and inRange then
					local _, onScreen = camera:WorldToViewportPoint(root.Position)
					if not onScreen then
						showArrow = true
						if not arrow then
							arrow = label({
								Text = "▲",
								TextSize = 24,
								TextColor3 = color,
								TextStrokeTransparency = 0.3,
								TextXAlignment = Enum.TextXAlignment.Center,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Size = UDim2.fromOffset(28, 28),
								Parent = aimLayer,
							})
							arrows[plr] = arrow
						end
						local rel = camCF:PointToObjectSpace(root.Position)
						local dir = Vector2.new(rel.X, -rel.Y)
						if dir.Magnitude < 0.01 then
							dir = Vector2.new(0, 1)
						end
						dir = dir.Unit
						local radius = math.min(viewport.X, viewport.Y) / 2 - 60
						local center = viewport / 2
						arrow.TextColor3 = color
						arrow.TextTransparency = math.clamp(dist / State.ESPMaxDistance, 0, 0.6)
						arrow.Position = UDim2.fromOffset(center.X + dir.X * radius, center.Y + dir.Y * radius)
						arrow.Rotation = math.deg(math.atan2(dir.Y, dir.X)) + 90
					end
				end
				if arrow then
					arrow.Visible = showArrow
				end

				-- radar dot
				local dot = radarDots[plr]
				if State.Radar and alive and myRoot then
					if not dot then
						dot = create("Frame", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Size = UDim2.fromOffset(8, 8),
							BorderSizePixel = 0,
							ZIndex = 4,
							Parent = radar,
						}, { round(), stroke(T.Black, 1, 0.3) })
						radarDots[plr] = dot
					end
					local offset = flat:VectorToObjectSpace(root.Position - myRoot.Position)
					local v = Vector2.new(offset.X, offset.Z) / State.RadarRange
					if v.Magnitude > 1 then
						v = v.Unit
					end
					local r = RADAR_SIZE / 2 - 8
					dot.Visible = true
					dot.BackgroundColor3 = color
					dot.Position = UDim2.new(0.5, v.X * r, 0.5, v.Y * r)
				elseif dot then
					dot.Visible = false
				end
			end
		end
	end)
end

do -- FUN: emotes, animation speed, rainbow body, body material, nuke, yeet
	local emoteTrack

	function Extra.stopEmote()
		if emoteTrack then
			emoteTrack:Stop(0.25)
			emoteTrack = nil
		end
	end

	function Extra.playEmote(name)
		local char, hum = player.Character, getHumanoid()
		local animate = char and char:FindFirstChild("Animate")
		local holder = animate and animate:FindFirstChild(name)
		local anims = {}
		for _, a in ipairs(holder and holder:GetChildren() or {}) do
			if a:IsA("Animation") then
				table.insert(anims, a)
			end
		end
		if not hum or #anims == 0 then
			notify("Emotes", "Your character doesn't have that emote in this game.")
			return
		end
		Extra.stopEmote()
		local animator = hum:FindFirstChildOfClass("Animator") or hum
		local ok, track = pcall(function()
			return animator:LoadAnimation(anims[rng:NextInteger(1, #anims)])
		end)
		if not ok or not track then
			notify("Emotes", "Couldn't play that emote.")
			return
		end
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = string.find(name, "dance") ~= nil
		track:Play(0.2)
		emoteTrack = track
	end

	function Extra.resetAnimSpeed()
		local hum = getHumanoid()
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
				t:AdjustSpeed(1)
			end
		end
	end

	-- rainbow body / body material (only you see it)
	local bodySaved = {}
	function Extra.restoreBody()
		for part, s in pairs(bodySaved) do
			if part.Parent then
				part.Color, part.Material = s[1], s[2]
			end
		end
		table.clear(bodySaved)
	end

	local bodyTimer = 0
	RunService.Heartbeat:Connect(function(dt)
		local hum = getHumanoid()
		if emoteTrack and hum and hum.MoveDirection.Magnitude > 0.1 then
			Extra.stopEmote()
		end
		if hum and State.AnimSpeed ~= 1 then
			local animator = hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
					t:AdjustSpeed(State.AnimSpeed)
				end
			end
		end

		if not State.RainbowBody and State.BodyMaterial == "Normal" then
			return
		end
		bodyTimer += dt
		if bodyTimer < 0.05 then
			return
		end
		bodyTimer = 0
		local char = player.Character
		if not char then
			return
		end
		local hue = (os.clock() * 0.3) % 1
		local i = 0
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				i += 1
				if not bodySaved[part] then
					bodySaved[part] = { part.Color, part.Material }
				end
				if State.RainbowBody then
					part.Color = Color3.fromHSV((hue + i * 0.04) % 1, 0.9, 1)
				end
				if State.BodyMaterial ~= "Normal" then
					part.Material = Enum.Material[State.BodyMaterial]
				end
			end
		end
	end)

	function Extra.sit()
		local hum = getHumanoid()
		if hum then
			hum.Sit = true
		end
	end

	function Extra.yeet()
		local root = getRoot()
		if not root then
			return
		end
		local dir = Vector3.new(rand(-1, 1), 0.8, rand(-1, 1)).Unit
		root.AssemblyLinearVelocity = dir * 260
		root.AssemblyAngularVelocity = Vector3.new(rand(-30, 30), rand(-30, 30), rand(-30, 30))
	end

	local function shakeCamera(duration, strength)
		local stopAt = os.clock() + duration
		pcall(function()
			RunService:UnbindFromRenderStep("ChinsNukeShake")
		end)
		RunService:BindToRenderStep("ChinsNukeShake", Enum.RenderPriority.Camera.Value + 4, function()
			local left = stopAt - os.clock()
			if left <= 0 then
				RunService:UnbindFromRenderStep("ChinsNukeShake")
				return
			end
			camera.CFrame += Vector3.new(rand(-1, 1), rand(-1, 1), rand(-1, 1)) * (left / duration) * strength
		end)
	end

	-- a nuke where you're aiming (just a show: it only exists on your screen)
	function Extra.nuke()
		local root = getRoot()
		if not root then
			return
		end
		local loc = UserInputService:GetMouseLocation()
		local ray = camera:ViewportPointToRay(loc.X, loc.Y)
		tpParams.FilterDescendantsInstances = { player.Character, fxFolder }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 1500, tpParams)
		local pos = hit and hit.Position or (root.Position + camera.CFrame.LookVector * 80)
		notify("Nuke", "Incoming!", 2)

		local start = pos + Vector3.new(70, 320, 50)
		local missile = fxPart({
			Size = Vector3.new(1.4, 1.4, 6),
			CFrame = CFrame.lookAt(start, pos),
			Color = Color3.fromRGB(70, 70, 76),
			Material = Enum.Material.Metal,
		})
		local flame = fxPart({
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * 2,
			CFrame = missile.CFrame * CFrame.new(0, 0, 3.5),
			Color = Color3.fromRGB(255, 150, 40),
		})
		local flight = 1.3
		tween(flame, flight, { CFrame = CFrame.lookAt(pos, pos + (start - pos).Unit) * CFrame.new(0, 0, -3.5) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(missile, flight, { CFrame = CFrame.lookAt(pos, pos + (pos - start).Unit) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
		missile:Destroy()
		flame:Destroy()

		flashAt(pos, Color3.new(1, 1, 1), 50, 0.5)
		flashAt(pos, Color3.fromRGB(255, 170, 60), 90, 1.8)
		shakeCamera(1.8, 1.4)

		local ring = fxPart({
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.6, 6, 6),
			CFrame = CFrame.new(pos + Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(255, 210, 150),
			Transparency = 0.2,
		})
		tween(ring, 1.6, { Size = Vector3.new(0.6, 300, 300), Transparency = 1 }).Completed:Connect(function()
			ring:Destroy()
		end)

		-- mushroom cloud
		local smoke = Color3.fromRGB(85, 80, 78)
		for i = 1, 18 do
			local top = i > 9
			local puff = fxPart({
				Shape = Enum.PartType.Ball,
				Size = Vector3.one * 8,
				CFrame = CFrame.new(pos + Vector3.new(rand(-6, 6), 3, rand(-6, 6))),
				Color = Color3.fromRGB(255, 140, 40):Lerp(smoke, i / 30),
				Material = i % 3 == 0 and Enum.Material.Neon or Enum.Material.SmoothPlastic,
			})
			local goal = top and pos + Vector3.new(rand(-22, 22), rand(62, 78), rand(-22, 22))
				or pos + Vector3.new(rand(-4, 4), i * 6.5, rand(-4, 4))
			local size = top and rand(26, 40) or rand(10, 15)
			tween(puff, 2.8, { Position = goal, Size = Vector3.one * size }, Enum.EasingStyle.Quart).Completed:Connect(function()
				tween(puff, 3.5, { Transparency = 1, Color = smoke }, Enum.EasingStyle.Sine).Completed:Connect(function()
					puff:Destroy()
				end)
			end)
		end
	end
end

do -- WORLD: weather, pretty graphics, night vision, FPS boost, time speed
	local WEATHER = {
		Rain = { count = 300, size = Vector3.new(0.08, 2.6, 0.08), color = Color3.fromRGB(175, 205, 255), transparency = 0.35, material = Enum.Material.Glass, fall = 100, drift = 0 },
		Snow = { count = 280, size = Vector3.one * 0.35, ball = true, color = Color3.new(1, 1, 1), transparency = 0.05, fall = 7, drift = 1.6 },
		Ash = { count = 220, size = Vector3.one * 0.22, color = Color3.fromRGB(85, 85, 88), transparency = 0.15, fall = 4, drift = 2 },
		Sakura = { count = 170, size = Vector3.new(0.45, 0.05, 0.35), color = Color3.fromRGB(255, 175, 205), transparency = 0, fall = 5, drift = 2.6, spin = true },
		Embers = { count = 160, size = Vector3.one * 0.25, color = Color3.fromRGB(255, 120, 40), transparency = 0, material = Enum.Material.Neon, fall = -6, drift = 1.5 },
	}
	Extra.WEATHER_TYPES = { "Clear", "Rain", "Snow", "Ash", "Sakura", "Embers" }
	local AREA, TOP, BOTTOM = 70, 45, -25
	local mode = "Clear"
	local drops, parts, cframes = {}, {}, {}
	local rainTint

	local function respawn(d, cfg, camPos, scatter)
		local y
		if scatter then
			y = rand(BOTTOM, TOP)
		elseif cfg.fall > 0 then
			y = rand(TOP * 0.5, TOP)
		else
			y = rand(BOTTOM, BOTTOM * 0.5)
		end
		d.pos = camPos + Vector3.new(rand(-AREA, AREA), y, rand(-AREA, AREA))
	end

	function Extra.setWeather(newMode)
		for _, p in ipairs(parts) do
			p:Destroy()
		end
		table.clear(drops)
		table.clear(parts)
		table.clear(cframes)
		if rainTint then
			rainTint:Destroy()
			rainTint = nil
		end
		mode = newMode
		local cfg = WEATHER[mode]
		if not cfg then
			return
		end
		if mode == "Rain" then
			rainTint = create("ColorCorrectionEffect", { Name = "ChinsRain", Brightness = -0.04, Saturation = -0.25, Parent = Lighting })
		end
		local camPos = camera.CFrame.Position
		local count = math.floor(cfg.count * State.WeatherAmount / 100)
		for i = 1, count do
			local d = { phase = rand(0, math.pi * 2) }
			respawn(d, cfg, camPos, true)
			drops[i] = d
			parts[i] = fxPart({
				Name = "Weather",
				Size = cfg.size,
				Shape = cfg.ball and Enum.PartType.Ball or Enum.PartType.Block,
				Color = cfg.color,
				Transparency = cfg.transparency,
				Material = cfg.material or Enum.Material.SmoothPlastic,
				CFrame = CFrame.new(d.pos),
			})
			cframes[i] = CFrame.new(d.pos)
		end
	end

	RunService.RenderStepped:Connect(function(dt)
		local cfg = WEATHER[mode]
		if not cfg or #parts == 0 then
			return
		end
		local camPos = camera.CFrame.Position
		local t = os.clock()
		for i, d in ipairs(drops) do
			local p = d.pos - Vector3.new(0, cfg.fall * dt, 0)
			if cfg.drift > 0 then
				p += Vector3.new(math.sin(t + d.phase), 0, math.cos(t * 0.8 + d.phase)) * cfg.drift * dt
			end
			local rel = p - camPos
			if rel.Y < BOTTOM or rel.Y > TOP or math.abs(rel.X) > AREA or math.abs(rel.Z) > AREA then
				respawn(d, cfg, camPos, false)
				p = d.pos
			end
			d.pos = p
			if cfg.spin then
				cframes[i] = CFrame.new(p) * CFrame.Angles(t * 2 + d.phase, t * 1.5 + d.phase, 0)
			else
				cframes[i] = CFrame.new(p)
			end
		end
		workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)

	function Extra.refreshWeather()
		Extra.setWeather(mode)
	end

	local pretty = {}
	function Extra.setPretty(on)
		for _, e in ipairs(pretty) do
			e:Destroy()
		end
		table.clear(pretty)
		if not on then
			return
		end
		table.insert(pretty, create("BloomEffect", { Name = "ChinsBloom", Intensity = 0.8, Size = 28, Threshold = 0.9, Parent = Lighting }))
		table.insert(pretty, create("SunRaysEffect", { Name = "ChinsSunRays", Intensity = 0.1, Spread = 0.7, Parent = Lighting }))
		table.insert(pretty, create("ColorCorrectionEffect", { Name = "ChinsColor", Saturation = 0.2, Contrast = 0.12, Brightness = 0.02, Parent = Lighting }))
		table.insert(pretty, create("DepthOfFieldEffect", {
			Name = "ChinsDOF",
			FarIntensity = 0.2,
			FocusDistance = 40,
			InFocusRadius = 60,
			NearIntensity = 0,
			Parent = Lighting,
		}))
	end

	local nightVision, savedExposure
	function Extra.setNightVision(on)
		if nightVision then
			nightVision:Destroy()
			nightVision = nil
			Lighting.ExposureCompensation = savedExposure or 0
		end
		if on then
			savedExposure = Lighting.ExposureCompensation
			Lighting.ExposureCompensation = savedExposure + 1.3
			nightVision = create("ColorCorrectionEffect", {
				Name = "ChinsNightVision",
				TintColor = Color3.fromRGB(110, 255, 120),
				Brightness = 0.15,
				Contrast = 0.25,
				Saturation = -0.7,
				Parent = Lighting,
			})
		end
	end

	local boosted, boostShadows = {}, nil
	local EFFECT_CLASSES = { "ParticleEmitter", "Trail", "Smoke", "Fire", "Sparkles", "Beam" }
	local function isEffect(obj)
		for _, class in ipairs(EFFECT_CLASSES) do
			if obj:IsA(class) then
				return true
			end
		end
		return false
	end
	local function inCharacter(obj)
		local model = obj:FindFirstAncestorOfClass("Model")
		return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
	end

	function Extra.setFpsBoost(on)
		if on then
			boostShadows = Lighting.GlobalShadows
			Lighting.GlobalShadows = false
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsDescendantOf(fxFolder) or inCharacter(obj) then
					continue
				end
				if obj:IsA("BasePart") then
					boosted[obj] = { obj.Material, obj.Reflectance, obj.CastShadow }
					obj.Material = Enum.Material.SmoothPlastic
					obj.Reflectance = 0
					obj.CastShadow = false
				elseif obj:IsA("Decal") or obj:IsA("Texture") then
					boosted[obj] = { obj.Transparency }
					obj.Transparency = 1
				elseif isEffect(obj) then
					boosted[obj] = { obj.Enabled }
					obj.Enabled = false
				end
			end
			notify("FPS Boost", "Turned off fancy materials, textures and effects.")
		else
			for obj, s in pairs(boosted) do
				if obj.Parent then
					if obj:IsA("BasePart") then
						obj.Material, obj.Reflectance, obj.CastShadow = s[1], s[2], s[3]
					elseif obj:IsA("Decal") or obj:IsA("Texture") then
						obj.Transparency = s[1]
					else
						obj.Enabled = s[1]
					end
				end
			end
			table.clear(boosted)
			if boostShadows ~= nil then
				Lighting.GlobalShadows = boostShadows
				boostShadows = nil
			end
		end
	end

	RunService.Heartbeat:Connect(function(dt)
		if State.TimeSpeed > 0 then
			Lighting.ClockTime = (Lighting.ClockTime + dt * State.TimeSpeed / 60) % 24
		end
	end)
end

do -- PLAYERS: sit on head, highlight target
	local targetHighlight = create("Highlight", {
		Name = "ChinsTargetHighlight",
		FillTransparency = 0.65,
		OutlineTransparency = 0,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		Enabled = false,
		Theme = { FillColor = "Accent", OutlineColor = "AccentGlow" },
		Parent = fxFolder,
	})

	RunService.Heartbeat:Connect(function()
		local target = selectedTarget
		local theirChar = target and target.Parent == Players and target.Character or nil
		targetHighlight.Adornee = theirChar
		targetHighlight.Enabled = State.HighlightTarget and theirChar ~= nil

		if State.HeadSit and theirChar then
			local head = theirChar:FindFirstChild("Head")
			local char, hum, root = player.Character, getHumanoid(), getRoot()
			if head and char and hum and root then
				local _, yaw = head.CFrame:ToEulerAnglesYXZ()
				hum.Sit = true
				char:PivotTo(CFrame.new(head.Position + Vector3.new(0, 2, 0)) * CFrame.Angles(0, yaw, 0))
				root.AssemblyLinearVelocity = Vector3.zero
			end
		end
	end)

	function Extra.stopHeadSit()
		local hum = getHumanoid()
		if hum then
			hum.Sit = false
			hum.Jump = true
		end
	end
end

do -- SETTINGS: menu fonts
	local FONTS = {
		["Gotham"] = { Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham },
		["Arcade"] = { Enum.Font.Arcade, Enum.Font.Arcade, Enum.Font.Arcade },
		["Code"] = { Enum.Font.Code, Enum.Font.Code, Enum.Font.Code },
		["Sci-Fi"] = { Enum.Font.SciFi, Enum.Font.SciFi, Enum.Font.SciFi },
		["Fantasy"] = { Enum.Font.Fantasy, Enum.Font.Fantasy, Enum.Font.Fantasy },
		["Cartoon"] = { Enum.Font.FredokaOne, Enum.Font.FredokaOne, Enum.Font.FredokaOne },
		["Ubuntu"] = { Enum.Font.Ubuntu, Enum.Font.Ubuntu, Enum.Font.Ubuntu },
		["Oswald"] = { Enum.Font.Oswald, Enum.Font.Oswald, Enum.Font.Oswald },
		["Bangers"] = { Enum.Font.Bangers, Enum.Font.Bangers, Enum.Font.Bangers },
		["Marker"] = { Enum.Font.PermanentMarker, Enum.Font.PermanentMarker, Enum.Font.PermanentMarker },
		["Roboto Mono"] = { Enum.Font.RobotoMono, Enum.Font.RobotoMono, Enum.Font.RobotoMono },
	}
	Extra.FONT_NAMES = { "Gotham", "Arcade", "Code", "Sci-Fi", "Fantasy", "Cartoon", "Ubuntu", "Oswald", "Bangers", "Marker", "Roboto Mono" }

	-- remember whether each text was bold, medium or regular, so fonts can be swapped back and forth
	local weights = setmetatable({}, { __mode = "k" })
	local function isText(obj)
		return obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")
	end
	local function tag(obj)
		if weights[obj] or not isText(obj) then
			return
		end
		if obj.Font == T.Font then
			weights[obj] = 1
		elseif obj.Font == T.FontMed then
			weights[obj] = 2
		elseif obj.Font == T.FontReg then
			weights[obj] = 3
		end
	end
	function Extra.tagFonts()
		for _, obj in ipairs(gui:GetDescendants()) do
			tag(obj)
		end
		gui.DescendantAdded:Connect(function(obj)
			task.defer(tag, obj) -- wait until its font is set
		end)
	end

	function Extra.setFont(name)
		local set = FONTS[name]
		if not set then
			return
		end
		T.Font, T.FontMed, T.FontReg = set[1], set[2], set[3]
		for _, obj in ipairs(gui:GetDescendants()) do
			local w = weights[obj]
			if w then
				obj.Font = set[w]
			end
		end
	end
end

---------------------------------------------------------------------------
-- EVEN MORE FEATURES (v5)
---------------------------------------------------------------------------
local function mouseHit(range)
	local loc = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(loc.X, loc.Y)
	tpParams.FilterDescendantsInstances = { player.Character, fxFolder }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * (range or 1500), tpParams)
	return hit and hit.Position or (ray.Origin + ray.Direction * 120)
end

local function shake(duration, strength)
	local stopAt = os.clock() + duration
	local name = "ChinsShake" .. tostring(math.floor(os.clock() * 1000))
	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 4, function()
		local left = stopAt - os.clock()
		if left <= 0 then
			RunService:UnbindFromRenderStep(name)
			return
		end
		camera.CFrame += Vector3.new(rand(-1, 1), rand(-1, 1), rand(-1, 1)) * (left / duration) * strength
	end)
end

do -- MOVEMENT: extra jumps, jetpack, blink, auto run, teleport history
	local jumpsUsed, lastJump, airSince = 0, 0, 0
	RunService.Heartbeat:Connect(function()
		local hum = getHumanoid()
		if hum and hum.FloorMaterial ~= Enum.Material.Air then
			jumpsUsed = 0
			airSince = os.clock()
		end
	end)
	UserInputService.JumpRequest:Connect(function()
		if not State.ExtraJumps or State.InfJump or State.Fly or State.Jetpack then
			return
		end
		local hum, root = getHumanoid(), getRoot()
		if not hum or not root or hum.FloorMaterial ~= Enum.Material.Air then
			return
		end
		local now = os.clock()
		if now - airSince < 0.15 or now - lastJump < 0.25 or jumpsUsed >= State.ExtraJumpCount then
			return
		end
		lastJump = now
		jumpsUsed += 1
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		flashAt(root.Position - Vector3.new(0, 2.5, 0), T.AccentGlow, 4, 0.3)
	end)

	-- jetpack: two tanks on your back, flames while you hold Space
	local pack = nil
	local function removePack()
		if pack then
			for _, p in ipairs(pack) do
				p:Destroy()
			end
			pack = nil
		end
	end
	local function buildPack()
		pack = {}
		for i = 1, 2 do
			pack[i] = fxPart({
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(1.5, 0.55, 0.55),
				Color = Color3.fromRGB(45, 45, 52),
				Material = Enum.Material.Metal,
			})
		end
		for i = 3, 4 do
			pack[i] = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.6, Color = Color3.fromRGB(255, 150, 40), Transparency = 1 })
		end
	end

	RunService.Heartbeat:Connect(function(dt)
		local char, root, hum = player.Character, getRoot(), getHumanoid()
		if not State.Jetpack or not char or not root or not hum or hum.Health <= 0 then
			removePack()
			return
		end
		if not pack then
			buildPack()
		end
		local typing = UserInputService:GetFocusedTextBox() ~= nil
		local thrusting = not State.Fly and not typing and keyDown(Enum.KeyCode.Space)
		if thrusting then
			local vel = root.AssemblyLinearVelocity
			if vel.Y < State.JetpackPower then
				local newY = math.min(vel.Y + (workspace.Gravity + 150) * dt, State.JetpackPower)
				root.AssemblyLinearVelocity = Vector3.new(vel.X, newY, vel.Z)
			end
		end
		local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or root
		for i, side in ipairs({ -1, 1 }) do
			local base = torso.CFrame * CFrame.new(side * 0.4, 0, 0.85)
			pack[i].CFrame = base * CFrame.Angles(0, 0, math.rad(90))
			local flame = pack[i + 2]
			flame.Transparency = thrusting and 0.1 or 1
			flame.Size = Vector3.one * (thrusting and rand(0.45, 0.95) or 0.5)
			flame.CFrame = base * CFrame.new(0, -1.05, 0)
		end
	end)

	function Extra.blink()
		local char, root = player.Character, getRoot()
		if not char or not root then
			return
		end
		local look = camera.CFrame.LookVector
		local origin = root.Position
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char, fxFolder }
		local hit = workspace:Raycast(origin, look * State.BlinkDistance, params)
		local dest = hit and (hit.Position - look * 2.5) or (origin + look * State.BlinkDistance)
		local dist = (dest - origin).Magnitude
		if dist < 1 then
			return
		end
		local streak = fxPart({
			Size = Vector3.new(0.3, 0.3, dist),
			CFrame = CFrame.lookAt(origin, dest) * CFrame.new(0, 0, -dist / 2),
			Color = T.AccentGlow,
			Transparency = 0.3,
		})
		tween(streak, 0.35, { Size = Vector3.new(0, 0, dist), Transparency = 1 }).Completed:Connect(function()
			streak:Destroy()
		end)
		flashAt(origin, T.AccentGlow, 6, 0.35)
		char:PivotTo(CFrame.new(dest) * root.CFrame.Rotation)
		flashAt(dest, T.AccentGlow, 6, 0.35)
	end

	RunService:BindToRenderStep("ChinsAutoRun", Enum.RenderPriority.Character.Value + 1, function()
		if not State.AutoRun or State.Freecam then
			return
		end
		local hum = getHumanoid()
		if not hum or getMoveVector().Magnitude > 0.1 then
			return
		end
		local look = camera.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude > 0.01 then
			hum:Move(flatLook.Unit, false)
		end
	end)

	-- remembers where you were before every teleport, so you can go back
	local history = {}
	local lastPos, lastRoot = nil, nil
	local ignoreNext = false
	RunService.Heartbeat:Connect(function()
		local root = getRoot()
		if not root then
			lastPos, lastRoot = nil, nil
			return
		end
		if root ~= lastRoot then
			lastRoot, lastPos = root, root.Position
			return
		end
		local pos = root.Position
		if lastPos and (pos - lastPos).Magnitude > 40 and not ignoreNext and not flinging then
			table.insert(history, CFrame.new(lastPos) * root.CFrame.Rotation)
			if #history > 15 then
				table.remove(history, 1)
			end
		end
		ignoreNext = false
		lastPos = pos
	end)

	function Extra.undoTeleport()
		local cf = table.remove(history)
		local char = player.Character
		if not cf or not char then
			notify("Undo Teleport", "No teleports to undo.")
			return
		end
		ignoreNext = true
		char:PivotTo(cf)
		notify("Undo Teleport", "Back where you were. " .. #history .. " more to undo.")
	end
end

do -- VISUALS: rainbow ESP, look direction lines, NPC ESP, hide others, object finder
	local savedESPColor
	function Extra.setRainbowESP(on)
		if on then
			savedESPColor = State.ESPColor
		elseif savedESPColor then
			State.ESPColor = savedESPColor
			savedESPColor = nil
			recolorESP()
		end
	end
	local rainbowTimer = 0
	RunService.Heartbeat:Connect(function(dt)
		if not State.RainbowESP then
			return
		end
		rainbowTimer += dt
		if rainbowTimer >= 0.08 then
			rainbowTimer = 0
			State.ESPColor = Color3.fromHSV((os.clock() * 0.2) % 1, 0.9, 1)
			recolorESP()
		end
	end)

	-- look direction lines
	local lookLines = {}
	Players.PlayerRemoving:Connect(function(plr)
		if lookLines[plr] then
			lookLines[plr]:Destroy()
			lookLines[plr] = nil
		end
	end)
	RunService.RenderStepped:Connect(function()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				local f = lookLines[plr]
				local char = plr.Character
				local head = char and char:FindFirstChild("Head")
				local show = false
				if State.LookLines and head then
					local a, onA = camera:WorldToViewportPoint(head.Position)
					local b, onB = camera:WorldToViewportPoint(head.Position + head.CFrame.LookVector * 10)
					if onA and onB then
						show = true
						if not f then
							f = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Parent = tracerLayer })
							lookLines[plr] = f
						end
						local d = Vector2.new(b.X - a.X, b.Y - a.Y)
						f.BackgroundColor3 = (State.TeamColors and plr.Team) and plr.TeamColor.Color or State.ESPColor
						f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
						f.Size = UDim2.fromOffset(d.Magnitude, 2)
						f.Rotation = math.deg(math.atan2(d.Y, d.X))
					end
				end
				if f then
					f.Visible = show
				end
			end
		end
	end)

	-- NPC ESP
	local npcMarks = {}
	local function unmark(model)
		local m = npcMarks[model]
		if m then
			for _, obj in ipairs(m) do
				obj:Destroy()
			end
			npcMarks[model] = nil
		end
	end
	task.spawn(function()
		while true do
			if State.NPCESP then
				local seen = {}
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("Humanoid") then
						local model = obj.Parent
						if model and model:IsA("Model") and model ~= player.Character and not Players:GetPlayerFromCharacter(model)
							and not model:IsDescendantOf(fxFolder) then
							seen[model] = true
							if not npcMarks[model] then
								local marks = {}
								table.insert(marks, create("Highlight", {
									Name = "ChinsNPC",
									Adornee = model,
									FillColor = Color3.fromRGB(255, 200, 60),
									FillTransparency = 0.7,
									OutlineColor = Color3.fromRGB(255, 235, 160),
									OutlineTransparency = 0.1,
									DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
									Parent = fxFolder,
								}))
								local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
								if head then
									local tag = create("BillboardGui", {
										Adornee = head,
										AlwaysOnTop = true,
										Size = UDim2.fromOffset(180, 18),
										StudsOffset = Vector3.new(0, 2.6, 0),
										LightInfluence = 0,
										Parent = fxFolder,
									})
									label({
										Text = "NPC  •  " .. model.Name,
										TextSize = 12,
										TextColor3 = Color3.fromRGB(255, 220, 120),
										TextStrokeTransparency = 0.4,
										TextXAlignment = Enum.TextXAlignment.Center,
										Size = UDim2.fromScale(1, 1),
										Parent = tag,
									})
									table.insert(marks, tag)
								end
								npcMarks[model] = marks
							end
						end
					end
				end
				for model in pairs(npcMarks) do
					if not seen[model] then
						unmark(model)
					end
				end
			elseif next(npcMarks) then
				for model in pairs(npcMarks) do
					unmark(model)
				end
			end
			task.wait(2)
		end
	end)

	-- hide other players (only on your screen)
	local hiddenParts = {}
	task.spawn(function()
		while true do
			if State.HideOthers then
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= player and plr.Character then
						for _, obj in ipairs(plr.Character:GetDescendants()) do
							if (obj:IsA("BasePart") or obj:IsA("Decal")) and obj.LocalTransparencyModifier ~= 1 then
								obj.LocalTransparencyModifier = 1
								hiddenParts[obj] = true
							end
						end
					end
				end
			elseif next(hiddenParts) then
				for obj in pairs(hiddenParts) do
					if obj.Parent then
						obj.LocalTransparencyModifier = 0
					end
				end
				table.clear(hiddenParts)
			end
			task.wait(0.3)
		end
	end)

	-- object finder
	local finderMarks, finderResults = {}, {}
	function Extra.clearFinder()
		for _, obj in ipairs(finderMarks) do
			obj:Destroy()
		end
		table.clear(finderMarks)
		table.clear(finderResults)
	end

	local function positionOf(obj)
		if obj:IsA("BasePart") then
			return obj.Position
		end
		return obj:GetPivot().Position
	end

	function Extra.findObjects(query)
		Extra.clearFinder()
		query = string.lower(query):gsub("^%s+", ""):gsub("%s+$", "")
		if query == "" then
			notify("Object Finder", "Type a name to search for first.")
			return
		end
		local matched = {}
		for _, obj in ipairs(workspace:GetDescendants()) do
			if (obj:IsA("BasePart") or obj:IsA("Model")) and not obj:IsDescendantOf(fxFolder)
				and string.find(string.lower(obj.Name), query, 1, true) then
				local parentModel = obj:FindFirstAncestorWhichIsA("Model")
				if not (parentModel and matched[parentModel]) then
					matched[obj] = true
					table.insert(finderResults, obj)
					if #finderResults >= 200 then
						break
					end
				end
			end
		end
		for i, obj in ipairs(finderResults) do
			table.insert(finderMarks, create("SelectionBox", {
				Adornee = obj,
				LineThickness = 0.06,
				SurfaceTransparency = 0.85,
				Theme = { Color3 = "AccentGlow", SurfaceColor3 = "Accent" },
				Parent = fxFolder,
			}))
			local anchor = obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
			if i <= 40 and anchor then
				local tag = create("BillboardGui", {
					Adornee = anchor,
					AlwaysOnTop = true,
					Size = UDim2.fromOffset(160, 16),
					StudsOffset = Vector3.new(0, 2, 0),
					LightInfluence = 0,
					Parent = fxFolder,
				})
				label({
					Text = obj.Name,
					TextSize = 11,
					TextColor3 = T.White,
					TextStrokeTransparency = 0.3,
					TextXAlignment = Enum.TextXAlignment.Center,
					Size = UDim2.fromScale(1, 1),
					Parent = tag,
				})
				table.insert(finderMarks, tag)
			end
		end
		if #finderResults == 0 then
			notify("Object Finder", "Nothing called \"" .. query .. "\" was found.")
		else
			notify("Object Finder", "Found " .. #finderResults .. (#finderResults >= 200 and "+" or "") .. " objects.")
		end
	end

	function Extra.goToFound()
		local char, root = player.Character, getRoot()
		if not char or not root then
			return
		end
		local best, bestDist = nil, math.huge
		for _, obj in ipairs(finderResults) do
			if obj.Parent then
				local d = (positionOf(obj) - root.Position).Magnitude
				if d < bestDist then
					best, bestDist = obj, d
				end
			end
		end
		if best then
			char:PivotTo(CFrame.new(positionOf(best) + Vector3.new(0, 5, 0)) * root.CFrame.Rotation)
		else
			notify("Object Finder", "Search for something first.")
		end
	end
end

do -- FUN: camera fun, pet buddy, cosmetics, aura, meteor shower, lightning, confetti
	local drunkBlur
	function Extra.setDrunk(on)
		if drunkBlur then
			drunkBlur:Destroy()
			drunkBlur = nil
		end
		if on then
			drunkBlur = create("BlurEffect", { Name = "ChinsDrunk", Size = 6, Parent = Lighting })
		end
	end
	RunService:BindToRenderStep("ChinsCameraFun", Enum.RenderPriority.Camera.Value + 5, function()
		if State.Freecam then
			return
		end
		local t = os.clock()
		if State.Drunk then
			local sway = Vector3.new(math.sin(t * 0.9) * 0.6, math.sin(t * 1.7) * 0.3, 0)
			camera.CFrame = camera.CFrame * CFrame.new(sway) * CFrame.Angles(0, 0, math.sin(t * 0.7) * 0.18)
		end
		if State.UpsideDown then
			camera.CFrame *= CFrame.Angles(0, 0, math.pi)
		end
	end)

	-- pet buddy (only you see it)
	local pet = nil
	function Extra.setPet(kind)
		if pet then
			for _, entry in ipairs(pet.parts) do
				entry.part:Destroy()
			end
			if pet.tag then
				pet.tag:Destroy()
			end
			pet = nil
		end
		if kind == "Off" then
			return
		end
		local parts = {}
		local function add(props, offset)
			local p = fxPart(props)
			table.insert(parts, { part = p, offset = offset })
			return p
		end
		local body
		if kind == "Cube" then
			body = add({ Size = Vector3.one * 1.3, Material = Enum.Material.SmoothPlastic, Theme = { Color = "Accent" } }, CFrame.identity)
		elseif kind == "Ghost" then
			body = add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 1.5, Color = Color3.new(1, 1, 1), Transparency = 0.25, Material = Enum.Material.SmoothPlastic }, CFrame.identity)
			for i, x in ipairs({ -0.45, 0, 0.45 }) do
				add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.55, Color = Color3.new(1, 1, 1), Transparency = 0.25, Material = Enum.Material.SmoothPlastic },
					CFrame.new(x, -0.7 - (i == 2 and 0.15 or 0), 0.1))
			end
		else
			body = add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 1.5, Material = Enum.Material.SmoothPlastic, Theme = { Color = "Accent" } }, CFrame.identity)
			add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.5, Theme = { Color = "AccentGlow" } }, CFrame.new(0, 1.05, 0))
		end
		for _, x in ipairs({ -0.3, 0.3 }) do
			add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.42, Color = Color3.new(1, 1, 1), Material = Enum.Material.SmoothPlastic }, CFrame.new(x, 0.15, -0.58))
			add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.22, Color = Color3.new(0, 0, 0), Material = Enum.Material.SmoothPlastic }, CFrame.new(x, 0.15, -0.76))
		end
		local tag = create("BillboardGui", {
			Adornee = body,
			AlwaysOnTop = false,
			Size = UDim2.fromOffset(120, 16),
			StudsOffset = Vector3.new(0, 1.6, 0),
			LightInfluence = 0,
			Parent = fxFolder,
		})
		label({
			Text = "Chin Jr.",
			TextSize = 12,
			TextStrokeTransparency = 0.4,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			Theme = { TextColor3 = "AccentGlow" },
			Parent = tag,
		})
		pet = { parts = parts, tag = tag, cf = nil }
	end

	-- cosmetics (only you see them)
	local cosmetic = nil
	function Extra.setCosmetic(kind)
		if cosmetic then
			for _, entry in ipairs(cosmetic) do
				entry.part:Destroy()
			end
			cosmetic = nil
		end
		if kind == "None" then
			return
		end
		cosmetic = {}
		local function add(props, offset, anchor, extra)
			local entry = { part = fxPart(props), offset = offset, anchor = anchor }
			if extra then
				for k, v in pairs(extra) do
					entry[k] = v
				end
			end
			table.insert(cosmetic, entry)
		end
		local gold = Color3.fromRGB(255, 200, 60)
		if kind == "Halo" then
			for i = 1, 18 do
				local a = i / 18 * math.pi * 2
				add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.26, Color = Color3.fromRGB(255, 240, 160) },
					CFrame.new(math.cos(a) * 0.9, 1.45, math.sin(a) * 0.9), "Head", { spin = true })
			end
		elseif kind == "Crown" then
			add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.35, 1.45, 1.45), Color = gold, Material = Enum.Material.Foil },
				CFrame.new(0, 0.85, 0) * CFrame.Angles(0, 0, math.rad(90)), "Head")
			for i = 1, 6 do
				local a = i / 6 * math.pi * 2
				add({ Size = Vector3.one * 0.3, Color = gold, Material = Enum.Material.Foil },
					CFrame.new(math.cos(a) * 0.62, 1.15, math.sin(a) * 0.62) * CFrame.Angles(0, -a, math.rad(45)), "Head")
			end
			add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.26, Color = Color3.fromRGB(255, 40, 60) }, CFrame.new(0, 0.85, -0.72), "Head")
		elseif kind == "Horns" then
			for _, side in ipairs({ -1, 1 }) do
				add({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.9, 0.24, 0.24), Color = Color3.fromRGB(150, 10, 20), Material = Enum.Material.SmoothPlastic },
					CFrame.new(side * 0.45, 0.85, -0.1) * CFrame.Angles(0, 0, math.rad(side > 0 and 60 or 120)), "Head")
				add({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.2, Color = Color3.fromRGB(255, 60, 60) },
					CFrame.new(side * 0.68, 1.24, -0.1), "Head")
			end
		elseif kind == "Wings" then
			for _, side in ipairs({ -1, 1 }) do
				add({ Size = Vector3.new(2.3, 1.5, 0.08), Transparency = 0.3, Theme = { Color = "Accent" } }, CFrame.identity, "Torso", { wing = side })
				add({ Size = Vector3.new(1.6, 0.7, 0.1), Transparency = 0.15, Theme = { Color = "AccentGlow" } }, CFrame.new(0, -0.7, 0), "Torso", { wing = side })
			end
		end
	end

	RunService.RenderStepped:Connect(function(dt)
		local char, root = player.Character, getRoot()
		local t = os.clock()
		if pet then
			if root then
				local goal = root.CFrame * CFrame.new(2.6, 1.8 + math.sin(t * 2.2) * 0.35, 1.5)
				pet.cf = pet.cf and pet.cf:Lerp(goal, math.min(dt * 6, 1)) or goal
				local base = CFrame.new(pet.cf.Position) * root.CFrame.Rotation * CFrame.Angles(0, math.sin(t * 1.3) * 0.4, 0)
				for _, entry in ipairs(pet.parts) do
					entry.part.CFrame = base * entry.offset
				end
			end
		end
		if cosmetic and char then
			local head = char:FindFirstChild("Head")
			local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
			local firstPerson = head and head.LocalTransparencyModifier > 0.5
			for _, entry in ipairs(cosmetic) do
				local anchor = entry.anchor == "Head" and head or torso
				if anchor then
					entry.part.Transparency = firstPerson and 1 or (entry.wing and 0.3 or 0)
					local cf = anchor.CFrame
					if entry.spin then
						cf = CFrame.new(anchor.Position) * CFrame.Angles(0, t * 0.8, 0) * entry.offset
					elseif entry.wing then
						local flap = math.sin(t * 6) * 0.35
						cf = cf * CFrame.new(entry.wing * 0.3, 0.35, 0.6)
							* CFrame.Angles(0, entry.wing * (0.5 + flap), 0)
							* CFrame.new(entry.wing * 1.15, 0, 0) * entry.offset
					else
						cf = cf * entry.offset
					end
					entry.part.CFrame = cf
				end
			end
		end
	end)

	-- sparkly aura (only you see it)
	local aura
	function Extra.setAura(on)
		if aura then
			aura:Destroy()
			aura = nil
		end
		local root = getRoot()
		if not on or not root then
			return
		end
		aura = create("ParticleEmitter", {
			Name = "ChinsAura",
			Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(T.Accent, T.AccentGlow),
			LightEmission = 1,
			Rate = 40,
			Lifetime = NumberRange.new(0.8, 1.4),
			Speed = NumberRange.new(1, 3),
			SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) }),
			Transparency = NumberSequence.new(0.1, 1),
			Parent = root,
		})
	end
	player.CharacterAdded:Connect(function(char)
		char:WaitForChild("HumanoidRootPart", 10)
		if State.Aura then
			Extra.setAura(true)
		end
	end)

	-- meteor shower
	local meteorParams = RaycastParams.new()
	meteorParams.FilterType = Enum.RaycastFilterType.Exclude
	local function meteor(around)
		meteorParams.FilterDescendantsInstances = { player.Character, fxFolder }
		local hit = workspace:Raycast(around + Vector3.new(0, 200, 0), Vector3.new(0, -600, 0), meteorParams)
		local ground = hit and hit.Position or around
		local start = ground + Vector3.new(rand(-70, 70), 230, rand(-70, 70))
		local dir = (ground - start).Unit
		local size = rand(2, 4.5)
		local rock = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = CFrame.new(start), Color = Color3.fromRGB(255, 110, 30) })
		local tail = fxPart({
			Size = Vector3.new(size * 0.6, size * 0.6, 16),
			CFrame = CFrame.lookAt(start, start + dir) * CFrame.new(0, 0, 8),
			Color = Color3.fromRGB(255, 180, 70),
			Transparency = 0.4,
		})
		local time = 1.1
		tween(rock, time, { CFrame = CFrame.new(ground) }, Enum.EasingStyle.Linear)
		tween(tail, time, { CFrame = CFrame.lookAt(ground, ground + dir) * CFrame.new(0, 0, 8) }, Enum.EasingStyle.Linear).Completed:Wait()
		rock:Destroy()
		tail:Destroy()
		flashAt(ground, Color3.fromRGB(255, 150, 50), size * 5, 0.6)
		local ring = fxPart({
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.4, 2, 2),
			CFrame = CFrame.new(ground + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(255, 200, 120),
			Transparency = 0.2,
		})
		tween(ring, 0.8, { Size = Vector3.new(0.4, size * 12, size * 12), Transparency = 1 }).Completed:Connect(function()
			ring:Destroy()
		end)
		local root = getRoot()
		if root and (root.Position - ground).Magnitude < 70 then
			shake(0.4, 0.5)
		end
	end
	task.spawn(function()
		while true do
			local root = getRoot()
			if State.Meteors and root then
				task.spawn(meteor, root.Position + Vector3.new(rand(-90, 90), 0, rand(-90, 90)))
				task.wait(rand(0.25, 0.8))
			else
				task.wait(0.5)
			end
		end
	end)

	function Extra.lightning()
		local pos = mouseHit()
		local top = pos + Vector3.new(rand(-15, 15), 170, rand(-15, 15))
		local points = { top }
		for i = 1, 9 do
			local a = i / 10
			table.insert(points, top:Lerp(pos, a) + Vector3.new(rand(-7, 7), 0, rand(-7, 7)) * (1 - a * 0.6))
		end
		table.insert(points, pos)
		local segments = {}
		for i = 1, #points - 1 do
			local a, b = points[i], points[i + 1]
			local d = (b - a).Magnitude
			table.insert(segments, fxPart({
				Size = Vector3.new(0.6, 0.6, d),
				CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -d / 2),
				Color = Color3.fromRGB(200, 220, 255),
			}))
		end
		flashAt(pos, Color3.fromRGB(210, 225, 255), 20, 0.5)
		shake(0.3, 0.6)
		task.spawn(function()
			for flicker = 1, 4 do
				task.wait(0.05)
				for _, s in ipairs(segments) do
					s.Transparency = flicker % 2 == 1 and 0.8 or 0
				end
			end
			for _, s in ipairs(segments) do
				tween(s, 0.3, { Transparency = 1 })
			end
			task.wait(0.35)
			for _, s in ipairs(segments) do
				s:Destroy()
			end
		end)
	end

	function Extra.confetti()
		local root = getRoot()
		if not root then
			return
		end
		local origin = root.Position + Vector3.new(0, 4, 0)
		for _ = 1, 80 do
			local piece = fxPart({
				Size = Vector3.new(0.35, 0.05, 0.25),
				Color = Color3.fromHSV(rng:NextNumber(), 0.8, 1),
				Material = Enum.Material.SmoothPlastic,
				CFrame = CFrame.new(origin),
			})
			local apex = origin + Vector3.new(rand(-1, 1), rand(0.6, 1.4), rand(-1, 1)) * rand(6, 14)
			local landing = apex + Vector3.new(rand(-3, 3), -rand(10, 16), rand(-3, 3))
			tween(piece, 0.5, { CFrame = CFrame.new(apex) * CFrame.Angles(rand(0, 6), rand(0, 6), rand(0, 6)) }, Enum.EasingStyle.Quad).Completed:Connect(function()
				tween(piece, 2.2, {
					CFrame = CFrame.new(landing) * CFrame.Angles(rand(0, 12), rand(0, 12), rand(0, 12)),
					Transparency = 1,
				}, Enum.EasingStyle.Sine, Enum.EasingDirection.In).Completed:Connect(function()
					piece:Destroy()
				end)
			end)
		end
	end
end

do -- PLAYERS: walk to (pathfinding), camera lock, join / leave alerts
	local PathfindingService = game:GetService("PathfindingService")
	local walkToken = 0

	function Extra.walkTo(target)
		walkToken += 1
		local mine = walkToken
		local hum, root = getHumanoid(), getRoot()
		local theirRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if not hum or not root or not theirRoot then
			notify("Walk To", target.DisplayName .. " doesn't have a character right now.")
			return
		end
		local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
		local ok = pcall(function()
			path:ComputeAsync(root.Position, theirRoot.Position)
		end)
		if not ok or path.Status ~= Enum.PathStatus.Success then
			notify("Walk To", "Couldn't find a path, walking straight there.")
			hum:MoveTo(theirRoot.Position)
			return
		end
		notify("Walk To", "Walking to " .. target.DisplayName .. "...")
		for _, waypoint in ipairs(path:GetWaypoints()) do
			if mine ~= walkToken then
				return
			end
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				hum.Jump = true
			end
			hum:MoveTo(waypoint.Position)
			local reached = false
			local conn = hum.MoveToFinished:Connect(function()
				reached = true
			end)
			local started = os.clock()
			while not reached and mine == walkToken and os.clock() - started < 2 do
				task.wait()
			end
			conn:Disconnect()
		end
	end

	function Extra.stopWalk()
		walkToken += 1
		local hum, root = getHumanoid(), getRoot()
		if hum and root then
			hum:MoveTo(root.Position)
		end
	end

	RunService:BindToRenderStep("ChinsCamLock", Enum.RenderPriority.Camera.Value + 2, function()
		if not State.CamLock or State.Freecam then
			return
		end
		local target = selectedTarget
		local head = target and target.Character and target.Character:FindFirstChild("Head")
		if head then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, head.Position)
		end
	end)

	Players.PlayerAdded:Connect(function(plr)
		if State.JoinAlerts then
			notify("Player Joined", plr.DisplayName .. " (@" .. plr.Name .. ") joined the game.")
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		if State.JoinAlerts then
			notify("Player Left", plr.DisplayName .. " (@" .. plr.Name .. ") left the game.")
		end
	end)
end

do -- WORLD: world themes
	local THEMES = {
		["Blood Moon"] = {
			lighting = { ClockTime = 0, Brightness = 1, Ambient = Color3.fromRGB(90, 15, 15), OutdoorAmbient = Color3.fromRGB(140, 25, 25) },
			atmo = { Color = Color3.fromRGB(200, 40, 40), Decay = Color3.fromRGB(120, 20, 20), Density = 0.4, Haze = 2, Glare = 0.5 },
			tint = Color3.fromRGB(255, 150, 150), contrast = 0.15,
		},
		["Alien"] = {
			lighting = { ClockTime = 20, Ambient = Color3.fromRGB(30, 110, 60), OutdoorAmbient = Color3.fromRGB(50, 170, 90) },
			atmo = { Color = Color3.fromRGB(90, 255, 140), Decay = Color3.fromRGB(30, 120, 70), Density = 0.4, Haze = 2.5, Glare = 0 },
			tint = Color3.fromRGB(170, 255, 190), saturation = 0.2,
		},
		["Golden Hour"] = {
			lighting = { ClockTime = 17.7, Ambient = Color3.fromRGB(120, 90, 60), OutdoorAmbient = Color3.fromRGB(200, 150, 100) },
			atmo = { Color = Color3.fromRGB(255, 190, 120), Decay = Color3.fromRGB(255, 120, 60), Density = 0.3, Haze = 1.5, Glare = 1 },
			tint = Color3.fromRGB(255, 230, 200), saturation = 0.15,
		},
		["Foggy"] = {
			lighting = { FogStart = 0, FogEnd = 140, FogColor = Color3.fromRGB(190, 190, 195) },
			atmo = { Color = Color3.fromRGB(200, 200, 205), Decay = Color3.fromRGB(150, 150, 155), Density = 0.6, Haze = 3, Glare = 0 },
		},
		["Arctic"] = {
			lighting = { ClockTime = 11, Brightness = 3, Ambient = Color3.fromRGB(170, 190, 220), OutdoorAmbient = Color3.fromRGB(200, 220, 255) },
			atmo = { Color = Color3.fromRGB(220, 235, 255), Decay = Color3.fromRGB(180, 210, 255), Density = 0.35, Haze = 1.5, Glare = 0.3 },
			tint = Color3.fromRGB(215, 235, 255), saturation = -0.2,
		},
		["Dark Night"] = {
			lighting = { ClockTime = 0, Brightness = 0, Ambient = Color3.fromRGB(10, 10, 20), OutdoorAmbient = Color3.fromRGB(20, 20, 40) },
			tint = Color3.fromRGB(180, 190, 255), saturation = -0.3,
		},
	}
	Extra.WORLD_THEMES = { "Default", "Blood Moon", "Alien", "Golden Hour", "Foggy", "Arctic", "Dark Night" }

	local saved, effect, atmo, madeAtmo = nil, nil, nil, false
	function Extra.setWorldTheme(name)
		if saved then
			for k, v in pairs(saved.lighting) do
				Lighting[k] = v
			end
			if saved.atmo and atmo and atmo.Parent then
				for k, v in pairs(saved.atmo) do
					atmo[k] = v
				end
			end
			saved = nil
		end
		if effect then
			effect:Destroy()
			effect = nil
		end
		if madeAtmo and atmo then
			atmo:Destroy()
		end
		atmo, madeAtmo = nil, false

		local theme = THEMES[name]
		if not theme then
			return
		end
		saved = { lighting = {} }
		for k, v in pairs(theme.lighting) do
			saved.lighting[k] = Lighting[k]
			Lighting[k] = v
		end
		if theme.atmo then
			atmo = Lighting:FindFirstChildOfClass("Atmosphere")
			if atmo then
				saved.atmo = {}
				for k in pairs(theme.atmo) do
					saved.atmo[k] = atmo[k]
				end
			else
				atmo = create("Atmosphere", { Name = "ChinsAtmosphere", Parent = Lighting })
				madeAtmo = true
			end
			for k, v in pairs(theme.atmo) do
				atmo[k] = v
			end
		end
		if theme.tint then
			effect = create("ColorCorrectionEffect", {
				Name = "ChinsWorldTheme",
				TintColor = theme.tint,
				Saturation = theme.saturation or 0,
				Contrast = theme.contrast or 0,
				Parent = Lighting,
			})
		end
	end
end

do -- SETTINGS: blur behind menu, UI sounds, config codes
	local HttpService = game:GetService("HttpService")
	local SoundService = game:GetService("SoundService")

	local menuBlur = create("BlurEffect", { Name = "ChinsMenuBlur", Size = 0, Parent = Lighting })
	local blurShown = false
	RunService.Heartbeat:Connect(function()
		local want = Settings.MenuBlur and panelOpen
		if want ~= blurShown then
			blurShown = want
			tween(menuBlur, 0.3, { Size = want and 14 or 0 })
		end
	end)

	local clickOn = create("Sound", { Name = "ClickOn", SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.25, PlaybackSpeed = 1.4, Parent = gui })
	local clickOff = create("Sound", { Name = "ClickOff", SoundId = "rbxasset://sounds/clickfast.wav", Volume = 0.35, Parent = gui })
	Extra.soundsReady = false
	function Extra.uiClick(on)
		if not Settings.UISounds or not Extra.soundsReady then
			return
		end
		pcall(function()
			SoundService:PlayLocalSound(on and clickOn or clickOff)
		end)
	end

	-- every toggle / slider / dropdown / color picker is saved in config codes
	local configControls, order = {}, {}
	Extra.keyToggles = {}
	Extra.knownKeys = {}
	for name in pairs(KEYBINDS) do
		Extra.knownKeys[name] = true
	end

	Extra.controlDefaults = {}
	function Extra.registerControl(opts, api, kind)
		if opts.Name and Extra.registerAnyControl then
			Extra.registerAnyControl(opts.Name, api)
		end
		local default
		if kind == "toggle" then
			default = opts.Default == true
		elseif kind == "slider" then
			default = opts.Default or opts.Min
		elseif kind == "dropdown" then
			default = opts.Default or (opts.Options and opts.Options[1])
		else
			default = opts.Default
		end
		if default ~= nil then
			table.insert(Extra.controlDefaults, { api = api, default = default })
		end
		if opts.NoConfig or not opts.Name then
			return
		end
		local key, n = opts.Name, 2
		while configControls[key] do
			key = opts.Name .. " " .. n
			n += 1
		end
		configControls[key] = { api = api, kind = kind }
		table.insert(order, key)
	end

	function Extra.exportConfig()
		local data = { v = 1, c = {}, k = {} }
		for _, key in ipairs(order) do
			local c = configControls[key]
			local value = c.api.Get()
			if c.kind == "color" then
				value = value:ToHex()
			end
			data.c[key] = value
		end
		for name in pairs(Extra.knownKeys) do
			local code = KEYBINDS[name]
			data.k[name] = code and code.Name or "None"
		end
		return HttpService:JSONEncode(data)
	end

	function Extra.importConfig(text)
		local ok, data = pcall(function()
			return HttpService:JSONDecode(text)
		end)
		if not ok or type(data) ~= "table" or type(data.c) ~= "table" then
			return false
		end
		for _, key in ipairs(order) do
			local value, c = data.c[key], configControls[key]
			if c.kind == "color" and type(value) == "string" then
				local okColor, color = pcall(Color3.fromHex, value)
				if okColor then
					c.api.Set(color)
				end
			elseif (c.kind == "toggle" and type(value) == "boolean")
				or (c.kind == "slider" and type(value) == "number")
				or (c.kind == "dropdown" and type(value) == "string") then
				c.api.Set(value)
			end
		end
		if type(data.k) == "table" then
			for name, codeName in pairs(data.k) do
				if type(name) == "string" and type(codeName) == "string" then
					if codeName == "None" then
						if name ~= "TogglePanel" then
							KEYBINDS[name] = nil
						end
					else
						local okKey, code = pcall(function()
							return Enum.KeyCode[codeName]
						end)
						if okKey and code then
							KEYBINDS[name] = code
						end
					end
				end
			end
		end
		return true
	end
end

---------------------------------------------------------------------------
-- v6: SWARM, FLING ALL, GRAPPLE, COMBAT FEEDBACK, HUD, COMMAND BAR
---------------------------------------------------------------------------
do -- SWARM: float in a circle around the selected player, even while they move
	local angle = 0
	local wasSwarming = false
	local swarmParts = {}

	RunService.Stepped:Connect(function()
		if not State.Swarm then
			return
		end
		local char = player.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					swarmParts[part] = true
					part.CanCollide = false
				end
			end
		end
	end)

	RunService.Heartbeat:Connect(function(dt)
		local char, root, hum = player.Character, getRoot(), getHumanoid()
		if not State.Swarm then
			if wasSwarming then
				wasSwarming = false
				if not State.Noclip then
					for part in pairs(swarmParts) do
						if part.Parent then
							part.CanCollide = true
						end
					end
				end
				table.clear(swarmParts)
				if hum and not State.Fly then
					hum.PlatformStand = false
					hum:ChangeState(Enum.HumanoidStateType.Freefall)
				end
			end
			return
		end
		if flinging then
			return
		end
		local target = selectedTarget
		if not target or target.Parent ~= Players then
			if Extra.swarmToggle then
				Extra.swarmToggle.Set(false)
			end
			notify("Swarm", "Your target left, so Swarm turned off.")
			return
		end
		local theirRoot = target and target.Parent == Players and target.Character
			and target.Character:FindFirstChild("HumanoidRootPart")
		if not char or not root or not hum or hum.Health <= 0 or not theirRoot then
			return
		end
		wasSwarming = true
		hum.PlatformStand = true
		angle += dt * State.SwarmSpeed
		local t = os.clock()
		local center = theirRoot.Position
		local pos = center + Extra.swarmOffset(angle, t)
		if State.SwarmBee then
			-- bee mode: face the way you're flying, with a little buzzy wobble
			local ahead = center + Extra.swarmOffset(angle + 0.12, t + 0.03)
			local dir = ahead - pos
			if dir.Magnitude < 0.01 then
				dir = center - pos
			end
			pos += Vector3.new(math.sin(t * 37) * 0.15, math.sin(t * 43) * 0.2, math.cos(t * 31) * 0.15)
			char:PivotTo(CFrame.lookAt(pos, pos + dir))
		else
			char:PivotTo(CFrame.lookAt(pos, center + Vector3.new(0, State.SwarmHeight * 0.4, 0)))
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
end

do -- FLING ALL
	local running = false
	local friendCache = {}

	local function isFriend(plr)
		if friendCache[plr.UserId] == nil then
			local ok, result = pcall(player.IsFriendsWithAsync, player, plr.UserId)
			friendCache[plr.UserId] = ok and result == true
		end
		return friendCache[plr.UserId]
	end

	function Extra.flingAll()
		if running then
			notify("Fling All", "Already flinging everyone!")
			return
		end
		running = true
		local list = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and not (State.FlingSkipFriends and isFriend(plr)) then
				table.insert(list, plr)
			end
		end
		if #list == 0 then
			running = false
			notify("Fling All", "There's nobody to fling.")
			return
		end
		notify("Fling All", "Flinging " .. #list .. " players. Hit Stop to cancel.")
		local done, flungCount = 0, 0
		for _, plr in ipairs(list) do
			if not running then
				break
			end
			local theirRoot = plr.Parent == Players and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			local theirHum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if theirRoot and theirHum and theirHum.Health > 0 and getRoot() then
				if flingPlayer(plr, true) then
					flungCount += 1
				end
				done += 1
				task.wait(0.25)
			end
		end
		local stopped = not running
		running = false
		notify("Fling All", (stopped and "Stopped. " or "Done! ") .. "Went after " .. done .. " players, "
			.. flungCount .. " went flying.")
	end

	function Extra.stopFlingAll()
		if running then
			running = false
			notify("Fling All", "Stopping after this player...")
		end
	end
end

do -- GRAPPLE HOOK (hold the grapple key)
	local grapple = nil

	function Extra.startGrapple()
		local root = getRoot()
		if not root or grapple then
			return
		end
		local loc = UserInputService:GetMouseLocation()
		local ray = camera:ViewportPointToRay(loc.X, loc.Y)
		tpParams.FilterDescendantsInstances = { player.Character, fxFolder }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, tpParams)
		if not hit then
			notify("Grapple", "Nothing to grab there (max 400 studs).", 2)
			return
		end
		local part = hit.Instance
		grapple = {
			part = part,
			offset = part.CFrame:PointToObjectSpace(hit.Position),
			rope = fxPart({ Size = Vector3.new(0.15, 0.15, 1), Theme = { Color = "AccentGlow" } }),
			hook = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.7, Theme = { Color = "Accent" } }),
		}
		flashAt(hit.Position, T.AccentGlow, 3, 0.25)
	end

	function Extra.stopGrapple()
		if grapple then
			grapple.rope:Destroy()
			grapple.hook:Destroy()
			grapple = nil
		end
	end

	RunService.Heartbeat:Connect(function(dt)
		if not grapple then
			return
		end
		local char, root, hum = player.Character, getRoot(), getHumanoid()
		if not char or not root or not hum or hum.Health <= 0 or not grapple.part.Parent then
			Extra.stopGrapple()
			return
		end
		local point = grapple.part.CFrame:PointToWorldSpace(grapple.offset)
		local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root
		local from = hand.Position
		local dist = (point - from).Magnitude
		if dist > 0.1 then
			grapple.rope.Size = Vector3.new(0.15, 0.15, dist)
			grapple.rope.CFrame = CFrame.lookAt(from, point) * CFrame.new(0, 0, -dist / 2)
		end
		grapple.hook.CFrame = CFrame.new(point)
		local toPoint = point - root.Position
		if toPoint.Magnitude < 4 then
			root.AssemblyLinearVelocity *= 0.5
			Extra.stopGrapple()
			return
		end
		if hum.FloorMaterial ~= Enum.Material.Air then
			hum:ChangeState(Enum.HumanoidStateType.Freefall)
		end
		local goal = toPoint.Unit * State.GrappleSpeed
		root.AssemblyLinearVelocity = root.AssemblyLinearVelocity:Lerp(goal, math.min(dt * 6, 1))
	end)
end

do -- DAMAGE NUMBERS + KILL FEED
	local function popNumber(char, delta)
		local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if not head then
			return
		end
		local damage = delta < 0
		local tag = create("BillboardGui", {
			Adornee = head,
			AlwaysOnTop = true,
			Size = UDim2.fromOffset(90, 30),
			StudsOffset = Vector3.new(rand(-1.5, 1.5), 2.2, 0),
			LightInfluence = 0,
			Parent = fxFolder,
		})
		local text = label({
			Text = (damage and "-" or "+") .. tostring(math.floor(math.abs(delta) + 0.5)),
			TextSize = damage and 22 or 18,
			TextColor3 = damage and Color3.fromRGB(255, 70, 80) or Color3.fromRGB(90, 255, 130),
			TextStrokeTransparency = 0.2,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			Parent = tag,
		})
		local scale = create("UIScale", { Scale = 0.4, Parent = text })
		tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(tag, 1, { StudsOffset = tag.StudsOffset + Vector3.new(0, 2.5, 0) }, Enum.EasingStyle.Quad)
		task.delay(0.45, function()
			tween(text, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 }).Completed:Connect(function()
				tag:Destroy()
			end)
		end)
	end

	local function killerOf(hum)
		local tag = hum:FindFirstChild("creator")
		local value = tag and tag:IsA("ObjectValue") and tag.Value
		if value and value:IsA("Player") then
			return value
		end
		return nil
	end

	local function watch(plr, char)
		local hum = char:WaitForChild("Humanoid", 10)
		if not hum or not hum:IsA("Humanoid") then
			return
		end
		local last = hum.Health
		hum.HealthChanged:Connect(function(health)
			local delta = health - last
			last = health
			if State.DamageNumbers and plr ~= player and math.abs(delta) >= 1 and math.abs(delta) < 1e6 then
				popNumber(char, delta)
			end
		end)
		hum.Died:Connect(function()
			if not State.KillFeed then
				return
			end
			local killer = killerOf(hum)
			local text
			if killer and killer ~= plr then
				text = killer.DisplayName .. " took out " .. plr.DisplayName
			else
				text = plr.DisplayName .. " died"
			end
			notify("Kill Feed", text, 3, true)
		end)
	end

	local function hook(plr)
		plr.CharacterAdded:Connect(function(char)
			watch(plr, char)
		end)
		if plr.Character then
			task.spawn(watch, plr, plr.Character)
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		hook(plr)
	end
	Players.PlayerAdded:Connect(hook)
end

do -- HUD extras: speedometer + position, keybinds overlay
	local speedo = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -110),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.15,
		Visible = false,
		Theme = { BackgroundColor3 = "Bg" },
		Parent = gui,
	}, {
		corner(6),
		stroke("Stroke", 1, 0),
		create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
	})
	local speedoText = label({
		Text = "",
		TextSize = 12,
		RichText = true,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		Parent = speedo,
	})

	local keysPanel = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.6, 0),
		Size = UDim2.fromOffset(190, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.12,
		Visible = false,
		Theme = { BackgroundColor3 = "Bg" },
		Parent = gui,
	}, {
		corner(8),
		stroke("Stroke", 1, 0),
		create("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
	})
	local keysText = label({
		Text = "",
		TextSize = 11,
		RichText = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		Parent = keysPanel,
	})

	local ACTION_KEYS = {
		{ "TogglePanel", "Menu" }, { "Dash", "Dash" }, { "Blink", "Blink" }, { "Zoom", "Zoom" },
		{ "Sprint", "Sprint" }, { "Grapple", "Grapple" }, { "Fireball", "Fireball" },
		{ "CommandBar", "Commands" }, { "GroundPound", "Ground Pound" }, { "Rewind", "Rewind" },
		{ "ChargeJump", "Charge Jump" }, { "Flip", "Flip" }, { "Slide", "Slide" },
		{ "NextTarget", "Next Player" }, { "PrevTarget", "Prev Player" },
		{ "EmoteToggle", "Emote" }, { "EmoteRandom", "Random Emote" },
		{ "HideAll", "Hide All" }, { "Panic", "Panic" },
	}

	local timer = 0
	RunService.RenderStepped:Connect(function(dt)
		timer += dt
		if timer < 0.1 then
			return
		end
		timer = 0
		speedo.Visible = Settings.Speedometer
		if Settings.Speedometer then
			local root = getRoot()
			if root then
				local v = root.AssemblyLinearVelocity
				local p = root.Position
				speedoText.Text = string.format(
					'<font color="%s">SPEED</font> %.1f  <font color="%s">|</font>  <font color="%s">XYZ</font> %d, %d, %d',
					hex(T.Accent), Vector3.new(v.X, 0, v.Z).Magnitude, hex(T.Dim), hex(T.Accent),
					math.floor(p.X + 0.5), math.floor(p.Y + 0.5), math.floor(p.Z + 0.5)
				)
			end
		end
		keysPanel.Visible = Settings.KeysOverlay
		if Settings.KeysOverlay then
			local lines = { '<font color="' .. hex(T.Accent) .. '"><b>KEYBINDS</b></font>' }
			local function add(keyName, title, on)
				local key = KEYBINDS[keyName]
				if key then
					local color = on and hex(T.AccentGlow) or hex(T.SubText)
					table.insert(lines, string.format('<font color="%s">[%s]</font>  <font color="%s">%s</font>', hex(T.Accent), key.Name, color, title))
				end
			end
			for _, entry in ipairs(ACTION_KEYS) do
				add(entry[1], entry[2], false)
			end
			for _, h in ipairs(hudToggles) do
				if h.keyName then
					add(h.keyName, h.name, h.api.Get())
				end
			end
			keysText.Text = table.concat(lines, "\n")
		end
	end)
end

do -- FUN: fireball, statues, bubble shield, bouncy
	function Extra.fireball(useMouse)
		local char, root = player.Character, getRoot()
		if not char or not root then
			return
		end
		local origin = root.Position + Vector3.new(0, 1.5, 0) + camera.CFrame.LookVector * 3
		local goal
		if useMouse then
			goal = mouseHit(600)
		else
			goal = origin + camera.CFrame.LookVector * 300
		end
		local dir = (goal - origin).Unit
		local ball = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * 2.2, CFrame = CFrame.new(origin), Color = Color3.fromRGB(255, 120, 30) })
		local attachment = create("Attachment", { Parent = ball })
		create("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/fire_main.dds",
			Color = ColorSequence.new(Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 60, 20)),
			LightEmission = 1,
			Rate = 60,
			Lifetime = NumberRange.new(0.3, 0.6),
			Speed = NumberRange.new(2, 4),
			SpreadAngle = Vector2.new(30, 30),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0) }),
			Parent = attachment,
		})
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char, fxFolder }
		local pos, travelled = origin, 0
		local conn
		conn = RunService.Heartbeat:Connect(function(dt)
			local step = dir * 160 * dt
			local hit = workspace:Raycast(pos, step, params)
			if hit or travelled > 600 then
				conn:Disconnect()
				local boom = hit and hit.Position or pos
				ball:Destroy()
				flashAt(boom, Color3.fromRGB(255, 160, 50), 16, 0.5)
				flashAt(boom, Color3.fromRGB(255, 230, 150), 7, 0.25)
				local myRoot = getRoot()
				if myRoot and (myRoot.Position - boom).Magnitude < 50 then
					shake(0.35, 0.5)
				end
				return
			end
			pos += step
			travelled += step.Magnitude
			ball.CFrame = CFrame.new(pos)
		end)
	end

	local statues = {}
	function Extra.spawnStatue(gold, cf, quiet)
		local char = player.Character
		if not char then
			return
		end
		local wasArchivable = char.Archivable
		char.Archivable = true
		local ok, clone = pcall(function()
			return char:Clone()
		end)
		char.Archivable = wasArchivable
		if not ok or not clone then
			notify("Statue", "Couldn't copy your character in this game.")
			return
		end
		for _, obj in ipairs(clone:GetDescendants()) do
			if obj:IsA("BaseScript") or obj:IsA("ForceField") then
				obj:Destroy()
			elseif obj:IsA("BasePart") then
				obj.Anchored = true
				obj.CanCollide = false
				obj.CanQuery = false
				obj.CanTouch = false
				if gold then
					obj.Color = Color3.fromRGB(255, 200, 60)
					obj.Material = Enum.Material.Foil
				end
			elseif gold and (obj:IsA("Decal") or obj:IsA("Clothing")) then
				obj:Destroy()
			end
		end
		local hum = clone:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		clone.Name = "ChinsStatue"
		if cf then
			clone:PivotTo(cf)
		end
		clone.Parent = fxFolder
		table.insert(statues, clone)
		if not quiet then
			notify("Statue", (gold and "Gold statue" or "Clone") .. " placed. Only you can see it.")
		end
	end

	function Extra.clearStatues()
		for _, s in ipairs(statues) do
			s:Destroy()
		end
		table.clear(statues)
	end

	local bubble
	RunService.RenderStepped:Connect(function()
		local root = getRoot()
		if State.Bubble and root then
			if not bubble then
				bubble = fxPart({
					Shape = Enum.PartType.Ball,
					Size = Vector3.one * 9,
					Material = Enum.Material.ForceField,
					Transparency = 0.2,
					Theme = { Color = "Accent" },
				})
			end
			local pulse = 9 + math.sin(os.clock() * 3) * 0.4
			bubble.Size = Vector3.one * pulse
			bubble.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, os.clock() * 0.6, 0)
		elseif bubble then
			bubble:Destroy()
			bubble = nil
		end
	end)

	local lastY, wasAir = 0, false
	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		if not State.Bouncy or not root or not hum or State.Fly then
			wasAir = false
			return
		end
		local inAir = hum.FloorMaterial == Enum.Material.Air
		if wasAir and not inAir and lastY < -25 then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			local v = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(v.X, math.min(-lastY * State.Bounciness, 250), v.Z)
		end
		wasAir = inAir
		if inAir then
			lastY = root.AssemblyLinearVelocity.Y
		end
	end)
end

do -- COMMAND BAR (press ; then type a command, like "fly" or "tp bob")
	local controlByName = {}
	function Extra.registerAnyControl(name, api)
		if name and not controlByName[name] then
			controlByName[name] = api
		end
	end
	local function control(name)
		return controlByName[name]
	end
	Extra.getControl = control
	local function setControl(name, value)
		local c = control(name)
		if c then
			c.Set(value)
			return true
		end
		return false
	end

	-- "me", "all", "others", "random", or the start of a name / display name
	local function findPlayers(text)
		text = string.lower(text or "")
		local all = Players:GetPlayers()
		if text == "" then
			return {}
		elseif text == "me" then
			return { player }
		elseif text == "all" then
			return all
		elseif text == "others" then
			local list = {}
			for _, p in ipairs(all) do
				if p ~= player then
					table.insert(list, p)
				end
			end
			return list
		elseif text == "random" then
			local list = {}
			for _, p in ipairs(all) do
				if p ~= player then
					table.insert(list, p)
				end
			end
			return #list > 0 and { list[rng:NextInteger(1, #list)] } or {}
		end
		for _, p in ipairs(all) do
			if string.sub(string.lower(p.Name), 1, #text) == text or string.sub(string.lower(p.DisplayName), 1, #text) == text then
				return { p }
			end
		end
		return {}
	end

	local function onePlayer(text)
		local list = findPlayers(text)
		local target = list[1]
		if not target then
			notify("Command", "Couldn't find a player called \"" .. tostring(text) .. "\".")
			return nil
		end
		return target
	end

	local function withTarget(text, controlName)
		local target = onePlayer(text)
		if target and target ~= player then
			if Extra.setTarget then
				Extra.setTarget(target)
			end
			setControl(controlName, true)
		elseif target then
			notify("Command", "Pick someone other than yourself.")
		end
	end

	local COMMANDS = {
		{ "fly", "fly", "Turn fly on", function() setControl("Fly", true) end },
		{ "unfly", "unfly", "Turn fly off", function() setControl("Fly", false) end },
		{ "noclip", "noclip", "Walk through walls", function() setControl("Noclip", true) end },
		{ "clip", "clip", "Turn noclip off", function() setControl("Noclip", false) end },
		{ "speed", "speed <number>", "Set your walk speed", function(a) setControl("Walk Speed", tonumber(a[1]) or DEFAULT_WALKSPEED) end },
		{ "jump", "jump <number>", "Set your jump height", function(a) setControl("Jump Height", tonumber(a[1]) or DEFAULT_JUMPHEIGHT) end },
		{ "flyspeed", "flyspeed <number>", "Set your fly speed", function(a) setControl("Fly Speed", tonumber(a[1]) or 80) end },
		{ "gravity", "gravity <number>", "Set the gravity", function(a) setControl("Gravity", tonumber(a[1]) or DEFAULT_GRAVITY) end },
		{ "fov", "fov <number>", "Set your field of view", function(a) setControl("Field of View", tonumber(a[1]) or DEFAULT_FOV) end },
		{ "time", "time <0-24>", "Set the time of day", function(a) setControl("Time of Day", tonumber(a[1]) or 14) end },
		{ "tp", "tp <player>", "Teleport to a player", function(a)
			local target = onePlayer(a[1])
			local theirRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
			if theirRoot and player.Character then
				player.Character:PivotTo(theirRoot.CFrame * CFrame.new(0, 0, 4))
			end
		end },
		{ "fling", "fling <player / all>", "Fling a player, or everyone", function(a)
			if string.lower(a[1] or "") == "all" or string.lower(a[1] or "") == "others" then
				task.spawn(Extra.flingAll)
			else
				local target = onePlayer(a[1])
				if target then
					task.spawn(flingPlayer, target)
				end
			end
		end },
		{ "swarm", "swarm <player>", "Float in circles around a player", function(a) withTarget(a[1], "Swarm") end },
		{ "unswarm", "unswarm", "Stop swarming", function() setControl("Swarm", false) end },
		{ "orbit", "orbit <player>", "Circle around a player", function(a) withTarget(a[1], "Orbit Player") end },
		{ "unorbit", "unorbit", "Stop orbiting", function() setControl("Orbit Player", false) end },
		{ "view", "view <player>", "Spectate a player", function(a) withTarget(a[1], "Spectate") end },
		{ "unview", "unview", "Stop spectating", function() setControl("Spectate", false) end },
		{ "esp", "esp", "Turn on highlights + name tags", function()
			setControl("Player Highlights", true)
			setControl("Name & Health Tags", true)
		end },
		{ "unesp", "unesp", "Turn ESP off", function()
			setControl("Player Highlights", false)
			setControl("Name & Health Tags", false)
		end },
		{ "aimbot", "aimbot", "Turn the aimbot on", function() setControl("Aimbot", true) end },
		{ "unaimbot", "unaimbot", "Turn the aimbot off", function() setControl("Aimbot", false) end },
		{ "freecam", "freecam", "Toggle freecam", function()
			local c = control("Freecam")
			if c then
				c.Set(not c.Get())
			end
		end },
		{ "reset", "reset", "Reset your character", function() Extra.resetCharacter() end },
		{ "undo", "undo", "Undo your last teleport", function() Extra.undoTeleport() end },
		{ "nuke", "nuke", "Nuke where your mouse points", function() task.spawn(Extra.nuke) end },
		{ "fireball", "fireball", "Throw a fireball", function() Extra.fireball(true) end },
		{ "confetti", "confetti", "Confetti!", function() Extra.confetti() end },
		{ "lightning", "lightning", "Lightning where your mouse points", function() Extra.lightning() end },
		{ "weather", "weather <type>", "Clear, rain, snow, ash, sakura, embers", function(a)
			local want = string.lower(a[1] or "clear")
			for _, w in ipairs(Extra.WEATHER_TYPES) do
				if string.lower(w) == want then
					setControl("Weather", w)
					return
				end
			end
			notify("Command", "Weather can be: clear, rain, snow, ash, sakura, embers.")
		end },
		{ "avatars", "avatars", "Toggle your avatar particles", function()
			local c = control("Avatar Particles")
			if c then
				c.Set(not c.Get())
			end
		end },
		{ "burst", "burst", "Avatar burst!", function() Extra.avatarBurst() end },
		{ "random", "random", "Teleport to a random player", function() Extra.teleportRandom() end },
		{ "friends", "friends", "Which of your friends are here", function() task.spawn(Extra.findFriends) end },
		{ "trampoline", "trampoline", "Spawn a trampoline in front of you", function() Extra.spawnTrampoline() end },
		{ "dancefloor", "dancefloor", "Spawn a dance floor", function() Extra.danceFloor() end },
		{ "clones", "clones", "Spawn a clone army", function() Extra.cloneArmy() end },
		{ "title", "title <text>", "Put a title over your head", function(a) State.CustomTitle = string.sub(table.concat(a, " "), 1, 40) end },
		{ "music", "music <id>", "Play a sound ID", function(a) Extra.playMusic(a[1]) end },
		{ "stopmusic", "stopmusic", "Stop the music", function() Extra.stopMusic() end },
		{ "filter", "filter <name>", "noir, sepia, vibrant, cold, warm...", function(a)
			local want = string.lower(table.concat(a, " "))
			for _, name in ipairs(Extra.FILTER_NAMES) do
				if string.lower(name) == want then
					setControl("Screen Filter", name)
					return
				end
			end
			notify("Command", "Filters: " .. table.concat(Extra.FILTER_NAMES, ", "))
		end },
		{ "emote", "emote <name>", "Do an emote: floss, robot, worm...", function(a)
			local want = string.lower(table.concat(a, " "))
			for _, name in ipairs(Extra.SHOWN_EMOTES) do
				if string.lower(name) == want or string.gsub(string.lower(name), "[%s%-]", "") == string.gsub(want, "[%s%-]", "") then
					Extra.playEmote(name)
					return
				end
			end
			notify("Command", "Emotes: " .. table.concat(Extra.SHOWN_EMOTES, ", "), 8)
		end },
		{ "stopemote", "stopemote", "Stop your emote", function() Extra.stopEmote() end },
		{ "randomemote", "randomemote", "Do a random emote", function() Extra.randomEmote() end },
		{ "costume", "costume <name>", "bee, butterfly, dragon, fairy, bat, none", function(a)
			local want = string.lower(a[1] or "")
			for _, name in ipairs(Extra.COSTUME_NAMES) do
				if string.lower(name) == want then
					setControl("Costume", name)
					return
				end
			end
			notify("Command", "Costumes: " .. table.concat(Extra.COSTUME_NAMES, ", "))
		end },
		{ "dance", "dance", "Everyone dances (only you see it)", function() Extra.everyoneEmote("Random") end },
		{ "stopdance", "stopdance", "Everyone stops dancing", function() Extra.stopEveryoneEmote() end },
		{ "nearest", "nearest", "Select the closest player", function() Extra.selectNearest() end },
		{ "next", "next", "Select the next player", function() Extra.cycleTarget(1) end },
		{ "prev", "prev", "Select the previous player", function() Extra.cycleTarget(-1) end },
		{ "fireworks", "fireworks", "Fireworks show!", function() Extra.fireworks(12) end },
		{ "confetti", "confetti", "Confetti!", function() Extra.confetti() end },
		{ "balls", "balls", "Spawn bouncy balls", function() Extra.spawnBalls(5) end },
		{ "freeze", "freeze", "Freeze your target (for you)", function() Extra.freezeTarget() end },
		{ "panic", "panic", "Turn every feature off", function() panic() end },
		{ "rejoin", "rejoin", "Rejoin this server", function()
			pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			end)
		end },
	}
	Extra.COMMANDS = COMMANDS

	local bar = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -150),
		Size = UDim2.fromOffset(460, 40),
		Visible = false,
		ZIndex = 40,
		Theme = { BackgroundColor3 = "Bg" },
		Parent = gui,
	}, { corner(10), stroke("Accent", 1.5, 0) })
	label({
		Text = ";",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(0, 34, 1, 0),
		ZIndex = 40,
		Theme = { TextColor3 = "Accent" },
		Parent = bar,
	})
	local box = create("TextBox", {
		Text = "",
		PlaceholderText = "type a command... (try \"fly\" or \"tp\")",
		Font = T.FontMed,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -44, 1, 0),
		ZIndex = 40,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "Dim" },
		Parent = bar,
	})
	local suggestions = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 0, -6),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.05,
		ZIndex = 40,
		Theme = { BackgroundColor3 = "Bg" },
		Parent = bar,
	}, {
		corner(8),
		stroke("Stroke", 1, 0),
		create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
	})
	local suggestText = label({
		Text = "",
		Font = T.FontMed,
		TextSize = 12,
		RichText = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		ZIndex = 40,
		Parent = suggestions,
	})

	local function updateSuggestions()
		local word = string.lower(string.match(box.Text, "^%s*;?%s*(%S*)") or "")
		local lines = {}
		for _, cmd in ipairs(COMMANDS) do
			if word == "" or string.sub(cmd[1], 1, #word) == word then
				table.insert(lines, string.format('<font color="%s">%s</font>  <font color="%s">%s</font>', hex(T.Accent), cmd[2], hex(T.SubText), cmd[3]))
				if #lines >= 8 then
					break
				end
			end
		end
		suggestions.Visible = #lines > 0
		suggestText.Text = table.concat(lines, "\n")
	end
	box:GetPropertyChangedSignal("Text"):Connect(updateSuggestions)

	function Extra.runCommand(text)
		local words = {}
		for word in string.gmatch((string.gsub(text, "^%s*;", "")), "%S+") do
			table.insert(words, word)
		end
		local name = string.lower(table.remove(words, 1) or "")
		if name == "" then
			return
		end
		for _, cmd in ipairs(COMMANDS) do
			if cmd[1] == name then
				local ok, err = pcall(cmd[4], words)
				if not ok then
					notify("Command", "That didn't work: " .. tostring(err))
				end
				return
			end
		end
		notify("Command", "Unknown command \"" .. name .. "\". Press ; and look at the list.")
	end

	box.FocusLost:Connect(function(enterPressed)
		local text = box.Text
		bar.Visible = false
		box.Text = ""
		if enterPressed then
			Extra.runCommand(text)
		end
	end)

	function Extra.openCommandBar()
		if bar.Visible then
			return
		end
		bar.Visible = true
		updateSuggestions()
		task.wait() -- so the ; you pressed doesn't get typed into the box
		box:CaptureFocus()
		task.defer(function()
			box.Text = ""
		end)
	end
end

---------------------------------------------------------------------------
-- v7: PIXEL ART DATA
---------------------------------------------------------------------------
function Extra.richSafe(text)
	return (string.gsub(string.gsub(string.gsub(text, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"))
end
-- pixel art baked from your two pictures (made by chinscratch's request)
Extra.PIXEL_ART = {
	Cat = {
		palette = { "989998", "99847e", "ab9994", "92726a", "7b6059", "f2e9e9", "e1d6d3", "bbadaa", "fefcfb", "ccc0bc", "b6967d", "5d5a5a", "d1b7a5", "804942", "6a2f2a", "78797a", "5c4c43", "343436", "454a4e", "530a05", "2f1d1d", "5a1612", "c5a895", "e2969e", "696b6e", "151414", "868889", "1b1f22", "9aa9ab", "fee8d1", "eecdb1", "010202", "4b606d", "203142", "7a9d9d", "a4c1c1", "1e456c", "275785", "639b98" },
		full = { w = 57, h = 58, data = "RABBASACBBUABBAwADBBQBBBARBBBBSBBCCTBBBDUBBBEVBBBDWBBBCjBBBFkBBBGuBBBBvBBBEwBBDDxBCBCzBBCBQCBBBRCBBDTCBBBUCCBEWCBCDXCBBBYCBBCZCBBAcCBBHdCBBGeCHBIlCBBFmCBBGnCBBJoCBBHpCBDCqCCBHsCBBCtCBBDuCCCExCBBByCBBCQDCBDSDBBBTDCBDVDBBEXDCBBZDBBKaDBBHbDBBGcDBBFdDGBIjDCBFlDDBGoDBBJqDBCBrDBBCsDBBDtDBBLxDCBBzDBBDPEBBHQEFBDVEBBBWEDBCZEBBMaEDBGdEBBFeEDBIhECBFjECBGlEBBJmEBBHnEBBAoEBBBrEFBEwEEBDNFBBBOFBBNPFBBOQFBDERFDBDUFBBBVFDBCYFBBMZFBBJaFBBCbFCBPdFBCCeFBBFfFBBIgFCBFiFBDGjFDCJmFBCAnFBBQoFBBRpFBBSqFBBPrFBBBsFFBExFDBDMGBBENGDBTRGCBDTGBBBUGDBCXGBBMYGBBGZGBBAaGBBLbGCCReGBBGfGCBIhGBCFnGBBEoGBBUpGCCRrGBBAsGBBCtGBBLuGBBQvGEBEzGBED0GBBCLHBBBMHBBVNHBBTOHCBVRHBBDSHBBBTHCBCVHBBBWHBBHXHBBFYHBBIZHBBGaHBBAdHBBFeHDBIjHEBJnHBBHoHBBPrHCBJtHBBBuHCBQwHDBELIBBNMIBETNIBCVOIBCTPIBCVQIBBDRIBBBSICBCUIBBBVIBBCWIBBGXIJBIgIBBJhICBWjICBClIDCJoIFBGtIBBJuIBBBvICBQxICBEKJBBHLJBCOQJBCNRJDBBUJBBCVJBBGWJJBIfJBBGgJBBChJBBDiJCBXkJBBCoJGBGuJBCJvJBBBwJDBQNKCCVPKBETRKBBBSKBBDTKBBBUKBBGVKBBIWKBBFXKEBGbKDBFeKBBGfKBBJgKBBHhKBCBiKBBEjKBCBkKBBHlKGBJrKBBHsKBBJtKBBHvKBBHwKBBPxKCBQzKBDE0KBBCLLBBNQLBGORLBBDSLBBETLBBCULCBGWLBBJXLEBHbLCBJdLDBHgLBBCiLBBYkLBBClLFBHqLCBCsLEBHwLBBCxLBBEyLBCQLMBBBMMBBVNMBCTOMBCVRMCCETMBBHUMBBJVMDBHYMBBCZMCBBbMBBYcMBBCdMBBYeMCBBgMBBYhMEBBlMBBYmMCBBoMBBYpMBBBqMBBYrMBBBsMFBHxMBBBMNBBETNBDCUNFBHZNBBCaNGBBgNFBClNFBBqNBBCrNGBHxNBBCyNCBEMOBBHNOBBOOOCCTROBBLSOBCEUOTBHnOCBCpOJBHyOBBDzOBDYNPBBDRPBDQUPeBHyPBBBNQBBHOQBBOPQBCTSQBBDTQfDHyQBBDORBBDQRBBVSRBBByRBBBzRBBPPSBBNQSBBTRSBBNSSBCCySBBCPTBBCQTBBVRTBBOTTgBHQUBBNRUBBTSUBBETUfBHQVBBCRVCBVTVBBBUVcCHwVBBJxVBCHRWBBESWBBTTWBBOwWBBCRXBBHSXBBOTXBCTUXBBEVXaBHvXBBBwXBBVxXBBBSYBBDUYBBVVYBBDWYYBHuYBBCvYBBOwYBBTxYBBESZBBJTZBBNUZBBTVZBBVWZBBDXZWBHtZBBCuZBBOvZCBTxZBBOyZBBHTaBBBUaBBVVaBBQWaBBSXaBBYYaUBHsaBBBtaBBRuaBBZvaBBVwaBBTxaBBVyaBBBTbBBAUbBBEVbBBSWbBBRXbBBZYbBBRZbBBaabQBHqbBBCrbBBLsbBBbtbDBZwbCBTybBDDTcBBPUcBBLVcBBbWcEBZacBBQbcBBCccEBHgcBBJhcCBHjcBBJkcBBHlcBBJmcDBHpcBBaqcBBRrcGBZxcBBTSdBBGTdBBMUdBBKVdBBEWdBBQXdEBZbdBBbcdBBSddCBLfdBBQgdBBahdBBcidBBPjdBBYkdBBPldCBYndBBaodBBRpdIBZxdBBOReBBGSeBBdTeBBeUeBBMVeBBWWeBBKXeBBDYeBBQZeDBZceBBbdeBBZeeDBfheBBgieBBSjeCBhleBBZmeBBbneBBgoeHBZveBBRweBBDxeBBKyeBBWQfBBGRfBBdSfBBeTfBBMUfFBKZfBBEafBBZbfDBbefBBZffDBfifBBhjfBBSkfBBRlfBBbmfBBZnfBCSofBEbpfEBZtfBBUufBBEvfEBKzfBBMPgBBGQgBBdRgBBeSgBBMTgBBWUgGBKagBBRbgEBbfgEBfjgBBZkgBBhlgCBbpgDBZsgBBQtgHBK0gBBMPhBBdQhBBeRhBBMShBBWThGBKZhBBDahBFUbhBBbchBBRdhBBbehBBgfhBBSghEBfkhBBblhBBYmhCBSphBCZqhBCUrhBBDshJBK1hBBMOiBBdPiBBeQiBBMRiBBWSiHBKZiBBObiBCZciBCSdiBBgeiBBYfiBBggiBBRhiBBSiiCBfkiBBZliBBSmiCBgriLBK2iBBMNjBBGOjBBePjBBMQjBBWRjHBKYjBBDZjBBVdjBBPejBBifjBBYgjBCLhjBBYijBBbjjBBfkjCBSmjBBYnjBBgojCDbqjBBZrjBBOsjLBK3jBBHMkBBGNkBBeOkCBWQkIBKYkBBVZkBBTbkBCbckBBhdkBBiekBBYfkBBRhkBBiikBBYjkBBRkkBBSlkBBjmkBBcnkBChqkBBUrkBBTskBBNtkLBK4kBBHMlBBJNlBCMOlJBKXlBCNYlBCTZlBCVclCBhelCBfglBBbhlBBPilBBijlBBgklBBPllBBcmlBBYqlBBZrlCBTtlBBEulKBK4lBBMHmBBYImBBLJmBBPOmIBKWmBBWamCBbcmBBhdmFBfimBBZjmBBRkmCBPmmBBgnmEBbrmBBVsmBBTtmBBVumBBDvmJBK4mBBHBnCBLDnDBPGnBBLHnCBRJnBBLNnBBJOnBBWPnGBKVnBBWWnBBJXnBBCYnBBOZnBBTanBBUbnCBbdnDBZgnBBhhnCBkjnBBhknBBblnBBRmnBBhnnCBbpnBBZqnBBbrnBBLsnBBVtnBBTunBBOvnIBK3nBBHAoBCYBoBBRCoEBSGoBBRHoBCSIoBBPJoBBaKoCBcOoBBJPoBBHQoEBKUoBBWVoBBJYoBBCZoBBEaoBBRboBBZcoCBbeoBBZfoBBbgoEBlkoBBhloCCZnoBCbooBBZpoBBbqoBBSroBBPsoBBOtoCBTvoBBNwoFBK1oBBW2oBBMBpGBRIpCBaKpGBAQpDBHTpBBMUpBBJZpBBHapBBAbpBBRcpDBZfpBChgpECkkpBCbopBBRppBBLqpBBPrpBBEspCBVupBBTvpBBVwpBBBxpBBMypCBW0pBBH1pBBJBqBBPCqBBYDqCBSFqCBRHqBCLIqDBPLqDBaOqBBAPqBBaQqBBARqBBcZqCBAbqBBPcqBBLdqBBReqBBZlqBBZmqBBSnqBBLoqBBYpqCBPrqBCQsqCBTuqBBOvqBBDyqBBJFrBBSGrBCRIrBCPJrBBaKrEBPOrDBaRrCBAZrBCAarBCabrDBPerBBLfrBBSgrEBhkrBBRlrBBLmrFBPsrBBVtrBBEFsBBYHsBBSJsBBcKsFBaPsBBPQsCBabsFBPgsBBLhsCBRjsBBLksIBPssBBBGtBBLHtBBYOtCBAZtBBcatBBAbtHBPitCBAktGBaqtCBAZuBCHauBBcbuCBAduEBahuBBAiuBCHjuJBAavICAjvIBArvBCcYwBBjZwBBciwCBckwGBAqwBCiXxBCGYxBBJZxBBiaxBBmbxCBidxDBAgxCBiixBBcjxBBikxGBmrxBBHYyBEeZyBBWayBBAbyBBicyBBmdyDBigyBBmhyBBAiyBCMjyBBWkyBBClyEBApyBBCqyBBWryBEMZzJBWjzIDWZ0ICWh0CBMh1CBJY2BBJZ2BBMa2GBWg2BBJj2BCJk2GBWq2BBMr2BBJZ3BBJa3FBWf3CBJk3BBMl3FBWq3BBJa4BBJb4EBMf4BBJk4CBJm4DBMp4BBJb5DBJm5DBJ" },
		small = { w = 28, h = 29, data = "IABBAJABCBKABCEXABCEYACBBIBBBDLBBBDMBBBBNBCBHPBDBISBBBFTBBBGUBBBCVBBBHWBBBDYBBBDZBBBBHCBBOICCBDKCBBBLCBBCMCBBMNCBBGOCBBPPCBCIQCBCFRCBBGSCBBJTCBBAUCBBRVCBBBWCCBEYCCBDGDCETIDBBEJDBBBKDCBCMDBBGNDCBRRDCBJTDBBEUDCBRWDBBLXDBBQYDCBEFEBCOIECBBKEBBCLEFBIQEBBDREBBXSEBBCTEBBJUEDBGXEBBBYEBBQZEBBDIFBDOJFBDEKFBBGLFDBHOFBBFPFBBHQFCBBSFDBHVFBBCWFCBHYFCBQKGCBHMGBBCNGDBBQGBBCRGEBBVGBBYWGDBHZGBBEGHBBOHHBCTKHPBHZHBCYIIBBQJIQBHHJBBNIJBCTJJBBCKJPCHZJBBCJKBBVILBBEJLBCTKLOBHYLBBVKMBCVLMMBHXMBBOYMBCTJNBBBLNBBZMNKBHWNCBZZNBCDJOBBPKOBBbLODBZOOCBHQOBBaROCBYTOBBHUOFBZIPBBGJPBBeKPCBKMPCBZOPBBbPPCBfRPBBhSPGBZYPCBKHQBBGIQBBeJQBBWKQDBKNQCBbPQDBfSQBBbTQBBSUQCBZWQEBKaQBBMHRBBeIRBBWJRDBKMRBBVNRBBZORBBSPRBBYQRBBRRRBBfSRBCSTRBBgURBCbVRBBZWRGBKGSBCMHSFBKMSBCTNSBCbOSBBhPSBBfQSBBbRSBBRTSBBhVSCBTXSFCKBTBBLCTBBPDTBBRETBBLHTEBKLTBBNOTDBfRTBBZSTBBPTTDBbWTBBTAUEBREUBBaFUDBAIUCBKKUBBJMUBBENUBBROUCBZQUCBkSUDBZVUBBPWUBBVXUBBTYUDBKBVCBSDVBCREVDBPHVBBaIVBBAMVBCANVCBPPVBBZQVCBhSVBBZTVCBPVVBBQWVBBTXVBBOEWBBPFWCBaHWBBAIWBBaNWEBPRWBBASWEBPMXBBHNXCBAPXBBaQXGBAMYBBiNYDBAQYBBiRYBBcSYDBmVYBBiMZDBWPZBBiQZDBWTZBBAUZCBWMaKBWMbBBJNbDBWQbCBJSbDBWVbBBJNcBBJOcCBMScBBJTcBBMUcBBJ" },
	},
	CoolGuy = {
		palette = { "f1e7ae", "d5c571", "c6b160", "ac8e3e", "bda546", "99752b", "865a1f", "7b4b18", "4d3127", "62437b", "745186", "474656", "57433a", "231754", "3b2974", "4d2814", "090c27", "8a664d", "1c1b24", "111116", "b59885", "07070a", "a88a6f", "c9ac97", "8e7364", "bea28d", "70584f", "34323c", "787582", "12254e", "948582", "32231f", "193163", "1c3f7d", "606475", "46547e", "214f98", "2b5ea9", "848a9c" },
		full = { w = 33, h = 60, data = "PABBASABBBTABBCNBBBCOBDBBRBBBCSBCBDVBBBEWBBBFLCBBCMCBBENCBBDOCBBFPCBBGQCBBERCBBFSCBCGTCCBEVCCBGKDCBEMDBBDNDBBGODCBHQDBBFRDBCHTDCBFVDBBDKECBDMEBBGNECBHPECBGSEBBFTEBBHUEBBFVECBEKFBCDLFBBFMFBBHNFBBGOFDCHRFDBGUFCBFWFBCGXFBBFLGBCHMGCBGRGEBGVGBBHXGBBDKHBCFMHDBGPHCBDRHBBFSHCBGUHBBHVHCBGXHBBFJIBDDLIBBIMIBBJNIBBKOIBBJPIBBLQIBBFRIBBLSIBBJTIBBKUIBBJVIBBMWIBBHXIBDGKJBCHLJBBNMJDBOPJBBNQJBBHRJBBNSJDBOVJBBNWJBCPLKFBQQKBBRRKBBSSKEBQJLCBDLLBBTMLDBQPLBBIQLBBURLBBMSLBBVTLCBQVLBBVWLBBRXLBCFKMBBCLMBBRMMCBMOMBBRPMDBUSMBBRTMCBMVMBBRWMBCWKNBBULNBBXMNCBUONFBYTNDBUKOCCZMOCBWOOBBRPOEBaTOEBWMPLBWLQBBZMQBBUNQIBWVQCBULRBBYMRBBWNRIBUVRBBWWRBBYBSGBbJSBBSKSBBbLSBBaMSCBbOSBBcPSBBXQSBCZRSBBXSSBBUTSDBbWSBBaXSBBbYSBBSbSEBbfSBBSBTGBTHTBBSITBBTJTBBVKTBBSLTBBMMTBCSNTBFVOTBBdPTBBeRTBBUSTBBLTTCBVVTBEfWTBBMXTBDTYTBBVZTCBSbTFBTBUBBTCUIBVKUBDTLUBEIOUBDgPUBBhQUBBiRUBBjSUBBhTUBGQUUBGVWUBDIYUICVBVJBVMVBDfPVEBkBWBBTCWIBVPWBCkQWCBlSWBBhXWJFVBXKDVOXBBdQXBBhRXCBgVXCBILYCBINYCBVPYCBQRYBBVSYBBgVYBGIWYBDfLZBDfMZBGINZEBVRZBBQSZBBdBaBBTCaJBVNaBCTOaDBVRaCCQTaBDVUaBCTgaBBTBbKBVObCBQQbBBTWbBBSXbBBTYbJBVBcBBaCcCBMEcBBbFcCBfHcBBSIcBBTJcBBVKcCBTNcBBSOcDBdRcBBgScBBQUcBCfWcEBTacBBSbcCBfdcCBbfcCBMAdCBXCdEBZGdCBUIdBBYJdDDTNdBCfOdBFgPdCBkRdBBhSdBCdTdBBQWdBETXdBFVYdBEMZdDBUcdDBZfdBBXgdBBZAeCEZCeGFUIeBGWPeDFkTeBCTUeCBIZeBGZaeFFUfeBFZgeBFUMfBCfNfBCISfBEhUfBCIVfBBfJgCBTLgBBVTgBCSVgBBSJhBBTKhCBVMhBBTNhBBPUhBBPVhCBTYhBBbAiBBUBiBBZJiBBSKiDBTNiBBfOiBBbTiCBfViDBTYiBBMAjIBUJjEBSNjBBTOjBEgPjDBlSjBBkTjBBSUjBBTVjDBSYjBBbajHBUAkCBXCkFBZHkBBXIkBBUJkBCVKkDCTNkBCVPkDBkSkBDhTkBDTUkBDVVkCBTXkBBVYkBCfZkBCXakFBZfkBBXgkBBZAlGBZGlCBUIlBBWPlBBkQlBBlRlBBkVlDBTalBBZblEBUflBBZglBBUAmIBUJmBBTKmBBSLmDBTPmDBkVmEBTZmCBZbmGBUJnBCLKnBCiLnDBSOnBBbPnBBLQnBBTRnBBbSnBBLTnFBSYnBBTIoBCVLoBDTMoEBSQoCBTSoEBSWoDBTJpBBmKpBBLMpDCSPpBETRpICTIqBBTJqCBbIrBBLJrBCiKrBDTLrECSSrIDTIsBBbHtBBVItBCLJtBDbLtDBSOtCBTHuBBTKuDBVNuCBTSuBBVTuCBTVuFBVHvBCSIvBBcKvCBSMvBBTNvCBVSvDBVVvBBTWvEBSIwBBbJwBBVKwBBTLwDBSOwBBTSwBBTTwEBSXwBBTYwCBVHxBBbIxBBLJxGCVTxIFVGyBDVHyBBLIyBCbHzBBiJzFCVH0CBTG1IBVG2DBTJ2FBVT2GBVZ2CBTL3BBSM3BBVU3BBVV3BBSM4BBSU4BBS" },
		small = { w = 16, h = 30, data = "HABBBIABBCJABBDFBBBEGBBBDHBBBHIBBBFJBCBGFCBBDGCDBHJCBCGKCBBFLCBDGFDBBHGDBBGHDCBHKDBBHEEBCDFEBBNGEBBOHECBNJEBBOKEBBNFFBBTGFCBQIFBBSJFCBQLFBBPFGBBRGGBBMHGCBYJGBBMKGBBULGBBWFHBBZGHCBWIHBBaJHDBWFIBBYGIFBWLIBBYAJEBTEJBBVFJBBSGJBBbHJBBdIJBBZJJBBVKJBBbLJBCTMJBBSNJDBTAKFCVFKBBTGKBCVHKBBgIKBBkJKBDQKKBBVMKEBVFLBBIHLBBkILBBlKLGCVAMJBVANGBVGNBBTHNBBVINBBQJNBBVKNBBTLNFBVAOBBXBOBBMCOBBZDOBBUEOCCTGOBBIHOCBdJOBBQKOBBfLOCBTNOBBUOOBBZPOBBbAPBCZBPDCUGPBBfHPBCgIPBFkJPBBTKPBBILPBCVMPBBMNPDDUEQBBTFQBBVGQBBTJQBCSKQBBTMQBCZAREBUERBBSFRCBTHRBBbKRCBTASDBZDSBBUESBBVFSBBTGSBBVHSBBgJSBCTKSBBVLSBBTMSBBfNSBBZOSBBUPSBBZATEBUETBBTFTBBSGTBBTHTBBbKTBBSLTCBTNTDBUEUBBVFUBBTGUCBSIUFBTEVCBTGVBCSHVBCTJVECTEWBCbFWBBTDXBBTFXDBVJXECVDYBBSEYEBVDZECVJZFCVDbBBTEbDBVKbDBV" },
	},
}

---------------------------------------------------------------------------
-- v7: YOUR AVATARS (pixel art baked into the script)
---------------------------------------------------------------------------
do
	local B64 = {}
	local ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, #ALPHA do
		B64[string.byte(ALPHA, i)] = i - 1
	end
	local templates = {}
	Extra.AVATARS = { "Cat", "CoolGuy" }
	Extra.AVATAR_TITLES = { Cat = "Cat", CoolGuy = "Cool Guy" }

	local function image(name, quality)
		local art = Extra.PIXEL_ART[name]
		return art, art[quality] or art.full
	end

	function Extra.pixelAspect(name, quality)
		local _, img = image(name, quality)
		return img.w / img.h
	end

	-- a Frame that draws one of your avatars and fills whatever size it is given
	function Extra.pixelArt(name, quality, transparency)
		transparency = transparency or 0
		local key = name .. "|" .. quality .. "|" .. transparency
		local template = templates[key]
		if not template then
			local art, img = image(name, quality)
			local colors = {}
			for i, hexValue in ipairs(art.palette) do
				colors[i - 1] = Color3.fromHex(hexValue)
			end
			-- solid pictures overlap each pixel by 1 so no seams show
			local overlap = transparency == 0 and 1 or 0
			template = create("Frame", {
				Name = "PixelArt_" .. name,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
			}, {
				create("UIAspectRatioConstraint", { AspectRatio = img.w / img.h }),
			})
			local data = img.data
			for i = 1, #data, 5 do
				local x = B64[string.byte(data, i)]
				local y = B64[string.byte(data, i + 1)]
				local w = B64[string.byte(data, i + 2)]
				local h = B64[string.byte(data, i + 3)]
				local c = B64[string.byte(data, i + 4)]
				create("Frame", {
					BorderSizePixel = 0,
					BackgroundColor3 = colors[c],
					BackgroundTransparency = transparency,
					Position = UDim2.fromScale(x / img.w, y / img.h),
					Size = UDim2.new(w / img.w, overlap, h / img.h, overlap),
					Parent = template,
				})
			end
			templates[key] = template
		end
		return template:Clone()
	end
end

do -- AVATAR PARTICLES: your pictures pop up around a character (yours, or other menu users')
	local emitters = {} -- [owner] = { live = {}, key = "" }
	local bursts = {}

	local function easeOutBack(x)
		local c = x - 1
		return 1 + 2.70158 * c * c * c + 1.70158 * c * c
	end

	local function popScale(t, life)
		if t < 0.25 then
			return easeOutBack(math.clamp(t / 0.25, 0, 1))
		elseif t > life - 0.35 then
			return math.clamp((life - t) / 0.35, 0, 1)
		end
		return 1
	end

	local function avatarFor(cfg, i)
		if cfg.which == "Cat" then
			return "Cat"
		elseif cfg.which == "Cool Guy" then
			return "CoolGuy"
		end
		return i % 2 == 1 and "Cat" or "CoolGuy"
	end

	local function makeOne(name, quality, height)
		local aspect = Extra.pixelAspect(name, quality)
		local part = fxPart({ Name = "ChinsAvatar", Size = Vector3.one * 0.2, Transparency = 1 })
		local board = create("BillboardGui", {
			Size = UDim2.fromScale(height * aspect, height), -- billboard scale = studs
			LightInfluence = 0,
			MaxDistance = 500,
			Parent = part,
		})
		local art = Extra.pixelArt(name, quality)
		local scale = create("UIScale", { Scale = 0, Parent = art })
		art.Parent = board
		return { part = part, scale = scale, t = 0, life = 1 }
	end

	local function clear(em)
		for _, p in ipairs(em.live) do
			p.part:Destroy()
		end
		table.clear(em.live)
		em.key = ""
	end

	local function spawnPop(p, base)
		local a = rand(0, math.pi * 2)
		local r = rand(2.5, 6)
		p.origin = base + Vector3.new(math.cos(a) * r, rand(-2.5, 1.5), math.sin(a) * r)
		p.t = 0
		p.life = rand(1.4, 2.4)
	end

	local function spawnFountain(p, base)
		local a = rand(0, math.pi * 2)
		local out = rand(3, 8)
		p.pos = base + Vector3.new(0, 2, 0)
		p.vel = Vector3.new(math.cos(a) * out, rand(16, 25), math.sin(a) * out)
	end

	local function spawnRain(p, base, scatter)
		p.pos = base + Vector3.new(rand(-14, 14), scatter and rand(-2, 18) or rand(12, 20), rand(-14, 14))
		p.fall = rand(7, 13)
	end

	local function build(em, cfg, base)
		local quality = cfg.quality == "High" and "full" or "small"
		local count = cfg.count
		if cfg.style == "Buddy" then
			count = cfg.which == "Both" and 2 or 1
		elseif quality == "full" then
			count = math.min(count, 8) -- high detail pictures are heavy
		end
		local height = cfg.size
		if cfg.style == "Halo" then
			height *= 0.45
		elseif cfg.style == "Buddy" then
			height *= 1.4
		end
		for i = 1, count do
			local p = makeOne(avatarFor(cfg, i), quality, height)
			p.index = i
			if cfg.style == "Pop Up" then
				spawnPop(p, base)
				p.t = p.life * (i - 1) / count -- spread them out so they don't all pop at once
			elseif cfg.style == "Fountain" then
				spawnFountain(p, base)
				p.delay = (i - 1) * 0.12
			elseif cfg.style == "Rain" then
				spawnRain(p, base, true)
			else
				p.pos = base
			end
			table.insert(em.live, p)
		end
	end

	local function update(p, cfg, dt, clock, base, root, n)
		local style = cfg.style
		local speed = cfg.speed
		local target = 1
		local pos
		if style == "Pop Up" then
			p.t += dt * speed
			if p.t >= p.life then
				spawnPop(p, base)
			end
			pos = p.origin + Vector3.new(0, p.t * 1.6, 0)
			p.scale.Scale = popScale(p.t, p.life)
		elseif style == "Orbit" or style == "Halo" then
			local halo = style == "Halo"
			local a = clock * speed * (halo and 1.6 or 1.1) + p.index * math.pi * 2 / n
			local r = halo and 1.7 or 5
			local y = halo and 3.4 or (0.5 + math.sin(clock * 2 + p.index) * 0.7)
			pos = base + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
		elseif style == "Fountain" then
			if p.delay and p.delay > 0 then
				p.delay -= dt
				target = 0
				pos = base
			else
				p.vel += Vector3.new(0, -35 * dt * speed, 0)
				p.pos += p.vel * dt * speed
				if p.pos.Y < base.Y - 3 then
					spawnFountain(p, base)
				end
				pos = p.pos
			end
		elseif style == "Rain" then
			p.pos += Vector3.new(0, -p.fall * dt * speed, 0)
			if p.pos.Y < base.Y - 3 or (Vector3.new(p.pos.X, 0, p.pos.Z) - Vector3.new(base.X, 0, base.Z)).Magnitude > 22 then
				spawnRain(p, base, false)
			end
			pos = p.pos
		else -- Buddy
			local side = (p.index == 1) and 1 or -1
			local goal = (root.CFrame * CFrame.new(side * 3.2, 1.6 + math.sin(clock * 2.2 + p.index) * 0.4, 0.8)).Position
			p.pos = p.pos:Lerp(goal, math.min(dt * 6, 1))
			pos = p.pos
		end
		if style ~= "Pop Up" then
			p.scale.Scale += (target - p.scale.Scale) * math.min(dt * 8, 1)
		end
		p.part.CFrame = CFrame.new(pos)
	end

	-- settings for one emitter: style, which, count, quality, size, speed
	function Extra.myAvatarCfg()
		if not State.AvatarParticles then
			return nil
		end
		return {
			style = State.AvatarStyle, which = State.AvatarWhich, count = State.AvatarCount,
			quality = State.AvatarQuality, size = State.AvatarSize, speed = State.AvatarSpeed,
		}
	end

	function Extra.rebuildAvatars()
		for _, em in pairs(emitters) do
			clear(em)
		end
	end

	Extra.remoteAvatars = {} -- stays empty (no menu sync)

	function Extra.avatarBurst()
		local root = getRoot()
		if not root then
			return
		end
		for i = 1, 14 do
			local name = (State.AvatarWhich == "Cat" and "Cat") or (State.AvatarWhich == "Cool Guy" and "CoolGuy") or (i % 2 == 1 and "Cat" or "CoolGuy")
			local p = makeOne(name, "small", State.AvatarSize)
			local dir = Vector3.new(rand(-1, 1), rand(0.2, 1.2), rand(-1, 1))
			if dir.Magnitude < 0.05 then
				dir = Vector3.yAxis
			end
			p.pos = root.Position
			p.vel = dir.Unit * rand(14, 26)
			p.life = rand(1.1, 1.6)
			table.insert(bursts, p)
		end
		flashAt(root.Position, T.AccentGlow, 6, 0.3)
	end

	local function runEmitter(owner, cfg, root, dt, clock)
		local em = emitters[owner]
		if not em then
			em = { live = {}, key = "" }
			emitters[owner] = em
		end
		local key = table.concat({ cfg.style, cfg.which, cfg.count, cfg.quality, cfg.size }, "|")
		if key ~= em.key then
			clear(em)
			build(em, cfg, root.Position)
			em.key = key
		end
		local n = #em.live
		for _, p in ipairs(em.live) do
			update(p, cfg, dt, clock, root.Position, root, n)
		end
	end

	RunService.RenderStepped:Connect(function(dt)
		local clock = os.clock()
		local seen = {}
		local myCfg, myRoot = Extra.myAvatarCfg(), getRoot()
		if myCfg and myRoot then
			runEmitter(player, myCfg, myRoot, dt, clock)
			seen[player] = true
		end
		for plr, cfg in pairs(Extra.remoteAvatars) do
			local char = plr.Parent == Players and plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				runEmitter(plr, cfg, root, dt, clock)
				seen[plr] = true
			end
		end
		for owner, em in pairs(emitters) do
			if not seen[owner] then
				clear(em)
				emitters[owner] = nil
			end
		end

		for i = #bursts, 1, -1 do
			local p = bursts[i]
			p.t += dt
			p.vel *= (1 - math.min(dt * 1.5, 0.5))
			p.pos += p.vel * dt
			p.part.CFrame = CFrame.new(p.pos)
			p.scale.Scale = popScale(p.t, p.life)
			if p.t >= p.life then
				p.part:Destroy()
				table.remove(bursts, i)
			end
		end
	end)
end

---------------------------------------------------------------------------
-- v7: SHARED HELPERS
---------------------------------------------------------------------------
do
	-- runs fn(plr, char, hum) for every character, now and later
	local charHooks = {}
	function Extra.onAnyCharacter(fn)
		table.insert(charHooks, fn)
		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				task.spawn(fn, plr, char, hum)
			end
		end
	end
	local function hook(plr)
		plr.CharacterAdded:Connect(function(char)
			local hum = char:WaitForChild("Humanoid", 10)
			if hum and hum:IsA("Humanoid") then
				for _, fn in ipairs(charHooks) do
					task.spawn(fn, plr, char, hum)
				end
			end
		end)
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		hook(plr)
	end
	Players.PlayerAdded:Connect(hook)

	function Extra.creatorOf(hum)
		local tag = hum:FindFirstChild("creator")
		local value = tag and tag:IsA("ObjectValue") and tag.Value
		if value and value:IsA("Player") then
			return value
		end
		return nil
	end

	-- screen edge glow, used by Vignette, Danger Sense and Low Health Warning
	local edges = {}
	local EDGE_LAYOUT = {
		{ UDim2.fromScale(0, 0), UDim2.new(1, 0, 0.22, 0), 90 },
		{ UDim2.fromScale(0, 0.78), UDim2.new(1, 0, 0.22, 0), -90 },
		{ UDim2.fromScale(0, 0), UDim2.new(0.16, 0, 1, 0), 0 },
		{ UDim2.fromScale(0.84, 0), UDim2.new(0.16, 0, 1, 0), 180 },
	}
	local edgeHolder = create("Frame", {
		Name = "ScreenEdges",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 0,
		Parent = gui,
	})
	for i, e in ipairs(EDGE_LAYOUT) do
		local f = create("Frame", {
			Position = e[1],
			Size = e[2],
			BorderSizePixel = 0,
			BackgroundColor3 = T.Black,
			BackgroundTransparency = 1,
			ZIndex = 0,
			Parent = edgeHolder,
		})
		create("UIGradient", {
			Rotation = e[3],
			Transparency = NumberSequence.new(0, 1),
			Parent = f,
		})
		edges[i] = f
	end
	local edgeWants = {}
	-- name: who is asking; color; strength 0..1 (0 = off)
	function Extra.setEdge(name, color, strength)
		if strength and strength > 0 then
			edgeWants[name] = { color = color, strength = strength }
		else
			edgeWants[name] = nil
		end
	end
	RunService.RenderStepped:Connect(function()
		local best
		for _, want in pairs(edgeWants) do
			if not best or want.strength > best.strength then
				best = want
			end
		end
		for _, f in ipairs(edges) do
			if best then
				f.BackgroundColor3 = best.color
				f.BackgroundTransparency = 1 - math.clamp(best.strength, 0, 1)
			else
				f.BackgroundTransparency = 1
			end
		end
	end)

	-- a little world-space text tag
	function Extra.worldTag(adornee, text, color, offsetY)
		local board = create("BillboardGui", {
			Adornee = adornee,
			AlwaysOnTop = true,
			Size = UDim2.fromOffset(200, 30),
			StudsOffset = Vector3.new(0, offsetY or 3, 0),
			LightInfluence = 0,
			MaxDistance = 1000,
			Parent = fxFolder,
		})
		local text_ = label({
			Text = text,
			TextSize = 14,
			TextColor3 = color or T.White,
			TextStrokeTransparency = 0.3,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			Parent = board,
		})
		return board, text_
	end
end

---------------------------------------------------------------------------
-- v7: MOVEMENT BATCH
---------------------------------------------------------------------------
do
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	local function groundBelow(root, distance)
		params.FilterDescendantsInstances = { player.Character, fxFolder }
		return workspace:Raycast(root.Position, Vector3.new(0, -distance, 0), params)
	end

	local function feetOffset(root, hum)
		if hum.RigType == Enum.HumanoidRigType.R6 then
			return 3
		end
		return root.Size.Y / 2 + hum.HipHeight
	end

	-- LONG JUMP ----------------------------------------------------------
	local wasJumping = false
	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		if not root or not hum then
			return
		end
		local jumping = hum:GetState() == Enum.HumanoidStateType.Jumping
		if jumping and not wasJumping and State.LongJump and not State.Fly then
			local move = hum.MoveDirection
			if move.Magnitude > 0.1 then
				root.AssemblyLinearVelocity += Vector3.new(move.X, 0.15, move.Z).Unit * State.LongJumpPower
			end
		end
		wasJumping = jumping
	end)

	-- GROUND POUND -------------------------------------------------------
	local pounding = false
	local function shockwave(pos)
		local ring = fxPart({
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.4, 2, 2),
			CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2),
			Transparency = 0.2,
			Theme = { Color = "AccentGlow" },
		})
		tween(ring, 0.5, { Size = Vector3.new(0.2, 34, 34), Transparency = 1 }, Enum.EasingStyle.Quad)
		task.delay(0.55, function()
			ring:Destroy()
		end)
		flashAt(pos, T.AccentGlow, 8, 0.3)
		shake(0.3, 0.6)
	end
	function Extra.groundPound()
		local root, hum = getRoot(), getHumanoid()
		if not root or not hum or pounding or State.Fly then
			return
		end
		if hum.FloorMaterial ~= Enum.Material.Air then
			notify("Ground Pound", "Jump first, then press it in the air!", 2)
			return
		end
		pounding = true
		local startedAt = os.clock()
		local conn
		conn = RunService.Heartbeat:Connect(function()
			local r, h = getRoot(), getHumanoid()
			if not r or not h or os.clock() - startedAt > 4 then
				pounding = false
				conn:Disconnect()
				return
			end
			if h.FloorMaterial ~= Enum.Material.Air and os.clock() - startedAt > 0.05 then
				pounding = false
				conn:Disconnect()
				shockwave(r.Position - Vector3.new(0, feetOffset(r, h) - 0.2, 0))
				return
			end
			local v = r.AssemblyLinearVelocity
			r.AssemblyLinearVelocity = Vector3.new(v.X * 0.5, -170, v.Z * 0.5)
		end)
	end

	-- ICE SKATES ---------------------------------------------------------
	local skateVel = Vector3.zero
	RunService.Heartbeat:Connect(function(dt)
		local root, hum = getRoot(), getHumanoid()
		if not State.IceSkates or not root or not hum or State.Fly or hum.FloorMaterial == Enum.Material.Air then
			if root then
				local v = root.AssemblyLinearVelocity
				skateVel = Vector3.new(v.X, 0, v.Z)
			end
			return
		end
		local want = hum.MoveDirection * hum.WalkSpeed * 1.2
		skateVel = skateVel:Lerp(want, math.min(dt * 1.4, 1))
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(skateVel.X, v.Y, skateVel.Z)
	end)

	-- HOVERBOARD ---------------------------------------------------------
	local board
	RunService.Heartbeat:Connect(function(dt)
		local root, hum = getRoot(), getHumanoid()
		if not State.Hoverboard or not root or not hum or hum.Health <= 0 or State.Fly then
			if board then
				board:Destroy()
				board = nil
			end
			return
		end
		local feet = feetOffset(root, hum)
		if not board then
			board = fxPart({ Name = "ChinsHoverboard", Size = Vector3.new(2.6, 0.25, 5), Theme = { Color = "Accent" } })
		end
		local hit = groundBelow(root, feet + State.HoverHeight + 6)
		if hit then
			local targetY = hit.Position.Y + feet + State.HoverHeight
			local v = root.AssemblyLinearVelocity
			local up = math.clamp((targetY - root.Position.Y) * 10, -40, 40)
			root.AssemblyLinearVelocity = Vector3.new(v.X, up, v.Z)
		end
		local move = hum.MoveDirection
		local tilt = CFrame.Angles(math.rad(-move:Dot(root.CFrame.LookVector) * 8), 0, math.rad(move:Dot(root.CFrame.RightVector) * 10))
		local flat = CFrame.lookAt(Vector3.zero, Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z))
		board.CFrame = CFrame.new(root.Position - Vector3.new(0, feet - 0.1, 0)) * flat.Rotation * tilt
		board.Transparency = 0.1 + math.sin(os.clock() * 6) * 0.08
	end)

	-- WALK ON WATER ------------------------------------------------------
	local waterParams = RaycastParams.new()
	waterParams.FilterType = Enum.RaycastFilterType.Include
	waterParams.IgnoreWater = false
	local waterPad = create("Part", {
		Name = "ChinsWaterPad",
		Anchored = true,
		CanCollide = true,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(14, 1, 14),
	})
	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		if not State.WaterWalk or not root or not hum then
			waterPad.Parent = nil
			return
		end
		waterParams.FilterDescendantsInstances = { workspace.Terrain }
		local hit = workspace:Raycast(root.Position + Vector3.new(0, 2, 0), Vector3.new(0, -12, 0), waterParams)
		if hit and hit.Material == Enum.Material.Water then
			waterPad.CFrame = CFrame.new(root.Position.X, hit.Position.Y - 0.5, root.Position.Z)
			waterPad.Parent = fxFolder
		else
			waterPad.Parent = nil
		end
	end)

	-- REWIND (hold the key) -----------------------------------------------
	local history = {}
	local rewinding = false
	local recordTimer = 0
	local rewindTint
	RunService.Heartbeat:Connect(function(dt)
		local root, hum = getRoot(), getHumanoid()
		if not State.Rewind or not root or not hum or hum.Health <= 0 then
			if not State.Rewind then
				table.clear(history)
			end
			rewinding = false
			return
		end
		if rewinding then
			for _ = 1, 2 do
				local cf = table.remove(history)
				if not cf then
					break
				end
				player.Character:PivotTo(cf)
			end
			root.AssemblyLinearVelocity = Vector3.zero
			if #history == 0 then
				Extra.stopRewind()
			end
			return
		end
		recordTimer += dt
		if recordTimer >= 0.05 then
			recordTimer = 0
			table.insert(history, root.CFrame)
			local max = math.floor(State.RewindSeconds / 0.05)
			while #history > max do
				table.remove(history, 1)
			end
		end
	end)
	function Extra.startRewind()
		if not State.Rewind or rewinding then
			return
		end
		if #history < 2 then
			notify("Rewind", "Nothing to rewind yet. Move around first!", 2)
			return
		end
		rewinding = true
		if not rewindTint then
			rewindTint = create("ColorCorrectionEffect", {
				Name = "ChinsRewind",
				TintColor = Color3.fromRGB(190, 215, 255),
				Saturation = -0.5,
				Parent = Lighting,
			})
		end
	end
	function Extra.stopRewind()
		rewinding = false
		if rewindTint then
			rewindTint:Destroy()
			rewindTint = nil
		end
	end

	-- CLICK TO WALK (Alt + Click) -----------------------------------------
	function Extra.clickWalk()
		local hum = getHumanoid()
		if not hum then
			return
		end
		local spot = mouseHit(1000)
		hum:MoveTo(spot)
		flashAt(spot, T.Accent, 2.5, 0.35)
	end
end

---------------------------------------------------------------------------
-- v7: COMBAT BATCH
---------------------------------------------------------------------------
do
	Extra.kills, Extra.streak, Extra.deaths = 0, 0, 0
	local SOUND_HIT = "rbxasset://sounds/electronicpingshort.wav"

	-- kill counter HUD
	local killHud = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.15,
		Visible = false,
		Theme = { BackgroundColor3 = "Bg" },
		Parent = gui,
	}, {
		corner(8),
		stroke("Accent", 1, 0.3),
		create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
	})
	local killText = label({
		Text = "",
		TextSize = 13,
		RichText = true,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		Parent = killHud,
	})
	local function renderKills()
		killHud.Visible = State.KillCounter
		killText.Text = string.format(
			'<font color="%s">KILLS</font> %d   <font color="%s">STREAK</font> %d   <font color="%s">DEATHS</font> %d',
			hex(T.Accent), Extra.kills, hex(T.Accent), Extra.streak, hex(T.Accent), Extra.deaths
		)
	end
	Extra.renderKills = renderKills
	onTheme(renderKills)

	-- kill effects
	local function lightningAt(pos)
		local top = pos + Vector3.new(rand(-4, 4), 60, rand(-4, 4))
		local last = top
		for i = 1, 8 do
			local nextPoint = top:Lerp(pos, i / 8) + (i < 8 and Vector3.new(rand(-3, 3), 0, rand(-3, 3)) or Vector3.zero)
			local len = (nextPoint - last).Magnitude
			local seg = fxPart({
				Size = Vector3.new(0.4, 0.4, len),
				CFrame = CFrame.lookAt(last, nextPoint) * CFrame.new(0, 0, -len / 2),
				Color = Color3.fromRGB(200, 220, 255),
			})
			tween(seg, 0.5, { Transparency = 1 })
			task.delay(0.55, function()
				seg:Destroy()
			end)
			last = nextPoint
		end
		flashAt(pos, Color3.fromRGB(200, 220, 255), 9, 0.35)
	end
	local function confettiAt(pos)
		for _ = 1, 30 do
			local bit = fxPart({
				Size = Vector3.new(0.35, 0.05, 0.35),
				CFrame = CFrame.new(pos),
				Color = Color3.fromHSV(rng:NextNumber(), 0.85, 1),
				Material = Enum.Material.SmoothPlastic,
			})
			local goal = pos + Vector3.new(rand(-7, 7), rand(2, 9), rand(-7, 7))
			tween(bit, 0.6, { CFrame = CFrame.new(goal) * CFrame.Angles(rand(0, 6), rand(0, 6), rand(0, 6)) }, Enum.EasingStyle.Quad)
			task.delay(0.6, function()
				tween(bit, 1.2, { CFrame = CFrame.new(goal - Vector3.new(0, 8, 0)), Transparency = 1 }, Enum.EasingStyle.Linear)
				task.delay(1.25, function()
					bit:Destroy()
				end)
			end)
		end
	end
	local function ghostAt(pos)
		local ghost = fxPart({
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * 2.2,
			CFrame = CFrame.new(pos),
			Color = T.White,
			Transparency = 0.35,
			Material = Enum.Material.ForceField,
		})
		local board = create("BillboardGui", {
			Size = UDim2.fromOffset(120, 30),
			StudsOffset = Vector3.new(0, 2, 0),
			AlwaysOnTop = true,
			LightInfluence = 0,
			Parent = ghost,
		})
		local text = label({
			Text = "R.I.P.",
			TextSize = 18,
			TextColor3 = T.White,
			TextStrokeTransparency = 0.3,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			Parent = board,
		})
		tween(ghost, 2.5, { CFrame = CFrame.new(pos + Vector3.new(0, 12, 0)), Transparency = 1 }, Enum.EasingStyle.Sine)
		tween(text, 2.5, { TextTransparency = 1, TextStrokeTransparency = 1 }, Enum.EasingStyle.Sine)
		task.delay(2.6, function()
			ghost:Destroy()
		end)
	end
	local function explosionAt(pos)
		create("Explosion", {
			Position = pos,
			BlastPressure = 0,
			BlastRadius = 6,
			DestroyJointRadiusPercent = 0,
			ExplosionType = Enum.ExplosionType.NoCraters,
			Parent = fxFolder,
		})
	end
	local EFFECTS = { Lightning = lightningAt, Confetti = confettiAt, Ghost = ghostAt, Explosion = explosionAt }
	Extra.KILL_EFFECTS = { "None", "Lightning", "Confetti", "Ghost", "Explosion" }
	function Extra.previewKillEffect()
		local root = getRoot()
		local fn = EFFECTS[State.KillEffect]
		if root and fn then
			fn(root.Position + root.CFrame.LookVector * 10)
		elseif not fn then
			notify("Kill Effect", "Pick an effect first.", 2)
		end
	end

	-- hit markers
	local marker = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 30,
		Parent = gui,
	})
	local markerScale = create("UIScale", { Parent = marker })
	for _, rot in ipairs({ 45, -45 }) do
		for _, side in ipairs({ -1, 1 }) do
			local arm = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(9, 2),
				Rotation = rot,
				BorderSizePixel = 0,
				BackgroundColor3 = T.White,
				ZIndex = 30,
				Parent = marker,
			})
			local r = math.rad(rot)
			arm.Position = UDim2.new(0.5, math.cos(r) * 8 * side, 0.5, math.sin(r) * 8 * side)
		end
	end
	local hitSound = create("Sound", { Name = "ChinsHit", SoundId = SOUND_HIT, Volume = 0.5, PlaybackSpeed = 1.8, Parent = gui })
	local markerToken = 0
	local function showHitMarker(killed)
		local loc = UserInputService:GetMouseLocation()
		marker.Position = UDim2.fromOffset(loc.X, loc.Y)
		for _, arm in ipairs(marker:GetChildren()) do
			if arm:IsA("Frame") then
				arm.BackgroundColor3 = killed and T.Accent or T.White
			end
		end
		marker.Visible = true
		markerScale.Scale = 1.5
		tween(markerScale, 0.15, { Scale = 1 })
		if State.HitSound then
			hitSound.PlaybackSpeed = killed and 1.2 or 1.8
			hitSound:Play()
		end
		markerToken += 1
		local token = markerToken
		task.delay(0.35, function()
			if markerToken == token then
				marker.Visible = false
			end
		end)
	end

	local function nearCrosshair(char)
		local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if not head then
			return false
		end
		local pos, onScreen = camera:WorldToViewportPoint(head.Position)
		if not onScreen then
			return false
		end
		local mouse = UserInputService:GetMouseLocation()
		return (Vector2.new(pos.X, pos.Y) - mouse).Magnitude < 160
	end

	local function myTool()
		local char = player.Character
		return char and char:FindFirstChildOfClass("Tool")
	end

	Extra.onAnyCharacter(function(plr, char, hum)
		if plr == player then
			hum.Died:Connect(function()
				Extra.deaths += 1
				Extra.streak = 0
				renderKills()
			end)
			return
		end
		local last = hum.Health
		hum.HealthChanged:Connect(function(health)
			local delta = health - last
			last = health
			if delta < -0.5 and State.HitMarkers and myTool() and nearCrosshair(char) then
				showHitMarker(health <= 0)
			end
		end)
		hum.Died:Connect(function()
			local killer = Extra.creatorOf(hum)
			local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
			if killer == player then
				Extra.kills += 1
				Extra.streak += 1
				renderKills()
				if Extra.streak == 3 or Extra.streak == 5 or Extra.streak == 10 then
					notify("Streak", Extra.streak .. " kills in a row!", 3, true)
				end
			end
			local fn = EFFECTS[State.KillEffect]
			if fn and root and (killer == player or State.KillEffectEveryone) then
				fn(root.Position)
			end
		end)
	end)

	-- danger sense + low health warning
	local dangerTimer = 0
	local lowWarned = false
	local dangerLabel = label({
		Text = "",
		TextSize = 14,
		RichText = true,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 52),
		Size = UDim2.fromOffset(420, 22),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.4,
		Theme = { TextColor3 = "AccentGlow" },
		Visible = false,
		Parent = gui,
	})
	RunService.Heartbeat:Connect(function(dt)
		local root, hum = getRoot(), getHumanoid()
		local clock = os.clock()

		-- low health
		if State.LowHealthWarning and hum and hum.MaxHealth > 0 and hum.Health > 0 and hum.Health / hum.MaxHealth < 0.3 then
			Extra.setEdge("LowHealth", Color3.fromRGB(255, 20, 30), 0.35 + math.sin(clock * 7) * 0.2)
			if not lowWarned then
				lowWarned = true
				notify("Low Health", "You're low on health. Get out of there!", 3, true)
			end
		else
			Extra.setEdge("LowHealth", nil, 0)
			if hum and hum.MaxHealth > 0 and hum.Health / hum.MaxHealth > 0.5 then
				lowWarned = false
			end
		end

		-- danger sense
		dangerTimer += dt
		if dangerTimer < 0.2 then
			return
		end
		dangerTimer = 0
		if not State.DangerSense or not root then
			dangerLabel.Visible = false
			Extra.setEdge("Danger", nil, 0)
			return
		end
		local closestName, closestDist
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and not (player.Team ~= nil and plr.Team == player.Team) then
				local char = plr.Character
				local head = char and char:FindFirstChild("Head")
				local theirHum = char and char:FindFirstChildOfClass("Humanoid")
				if head and theirHum and theirHum.Health > 0 then
					local toMe = root.Position - head.Position
					local dist = toMe.Magnitude
					if dist < State.DangerRange and dist > 0.1 and head.CFrame.LookVector:Dot(toMe.Unit) > 0.95 then
						if not closestDist or dist < closestDist then
							closestName, closestDist = plr.DisplayName, dist
						end
					end
				end
			end
		end
		if closestName then
			dangerLabel.Text = string.format("⚠  <b>%s</b> is facing you  (%d studs)", closestName, math.floor(closestDist))
			dangerLabel.Visible = true
			Extra.setEdge("Danger", T.Accent, 0.3)
		else
			dangerLabel.Visible = false
			Extra.setEdge("Danger", nil, 0)
		end
	end)

	-- auto equip last tool after you respawn
	local lastTool
	local function watchMe(char)
		char.ChildAdded:Connect(function(obj)
			if obj:IsA("Tool") then
				lastTool = obj.Name
			end
		end)
		if State.AutoEquip and lastTool then
			task.delay(1, function()
				local hum = char:FindFirstChildOfClass("Humanoid")
				local backpack = player:FindFirstChildOfClass("Backpack")
				local tool = backpack and backpack:FindFirstChild(lastTool)
				if hum and tool and tool:IsA("Tool") and char.Parent then
					hum:EquipTool(tool)
				end
			end)
		end
	end
	player.CharacterAdded:Connect(watchMe)
	if player.Character then
		watchMe(player.Character)
	end
end

---------------------------------------------------------------------------
-- v7: VISUALS BATCH
---------------------------------------------------------------------------
do
	-- screen filters
	local FILTERS = {
		["None"] = nil,
		["Black & White"] = { Saturation = -1, Contrast = 0.1 },
		["Noir"] = { Saturation = -1, Contrast = 0.4, Brightness = -0.05 },
		["Sepia"] = { Saturation = -0.6, TintColor = Color3.fromRGB(255, 228, 190) },
		["Vibrant"] = { Saturation = 0.6, Contrast = 0.15 },
		["Cold"] = { TintColor = Color3.fromRGB(200, 225, 255), Saturation = -0.1 },
		["Warm"] = { TintColor = Color3.fromRGB(255, 222, 190), Saturation = 0.1 },
		["Dreamy"] = { Brightness = 0.05, Contrast = -0.1, Saturation = 0.25, TintColor = Color3.fromRGB(255, 235, 250) },
		["Toxic"] = { TintColor = Color3.fromRGB(190, 255, 170), Saturation = 0.3, Contrast = 0.1 },
		["Blood"] = { TintColor = Color3.fromRGB(255, 170, 170), Saturation = -0.2, Contrast = 0.2 },
	}
	Extra.FILTER_NAMES = { "None", "Black & White", "Noir", "Sepia", "Vibrant", "Cold", "Warm", "Dreamy", "Toxic", "Blood" }
	local filter
	function Extra.setFilter(name)
		if filter then
			filter:Destroy()
			filter = nil
		end
		local props = FILTERS[name]
		if props then
			filter = create("ColorCorrectionEffect", { Name = "ChinsFilter", Parent = Lighting })
			for k, v in pairs(props) do
				filter[k] = v
			end
		end
	end

	-- over the shoulder camera
	RunService.RenderStepped:Connect(function()
		local hum = getHumanoid()
		if hum then
			if State.Shoulder then
				hum.CameraOffset = Vector3.new(State.ShoulderSide, 0.6, 0)
				Extra.shoulderWasOn = true
			elseif Extra.shoulderWasOn then
				Extra.shoulderWasOn = false
				hum.CameraOffset = Vector3.zero
			end
		end
	end)

	-- vignette
	RunService.RenderStepped:Connect(function()
		Extra.setEdge("Vignette", T.Black, State.Vignette and State.VignetteStrength / 100 or 0)
	end)

	-- trails on other players
	local trails = {}
	local function addTrail(plr, char)
		if trails[plr] then
			trails[plr]:Destroy()
			trails[plr] = nil
		end
		local root = char:WaitForChild("HumanoidRootPart", 5)
		if not root or not State.PlayerTrails or plr.Parent ~= Players then
			return
		end
		local folder = create("Folder", { Name = "ChinsTrail", Parent = root })
		local a0 = create("Attachment", { Position = Vector3.new(0, 0.9, 0), Parent = folder })
		local a1 = create("Attachment", { Position = Vector3.new(0, -0.9, 0), Parent = folder })
		local color = (plr.Team and plr.TeamColor.Color) or T.Accent
		create("Trail", {
			Attachment0 = a0,
			Attachment1 = a1,
			Lifetime = 0.6,
			LightEmission = 0.6,
			Color = ColorSequence.new(color),
			Transparency = NumberSequence.new(0.3, 1),
			Parent = folder,
		})
		trails[plr] = folder
	end
	function Extra.setPlayerTrails(on)
		for plr, folder in pairs(trails) do
			folder:Destroy()
			trails[plr] = nil
		end
		if on then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= player and plr.Character then
					task.spawn(addTrail, plr, plr.Character)
				end
			end
		end
	end
	Extra.onAnyCharacter(function(plr, char)
		if plr ~= player and State.PlayerTrails then
			addTrail(plr, char)
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		if trails[plr] then
			trails[plr]:Destroy()
			trails[plr] = nil
		end
	end)

	-- footprints
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local lastStep, stepSide = nil, 1
	local prints = {}
	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		if not State.Footprints or not root or not hum or hum.FloorMaterial == Enum.Material.Air then
			return
		end
		if lastStep and (root.Position - lastStep).Magnitude < 2.4 then
			return
		end
		lastStep = root.Position
		params.FilterDescendantsInstances = { player.Character, fxFolder }
		local side = root.CFrame.RightVector * 0.5 * stepSide
		stepSide = -stepSide
		local hit = workspace:Raycast(root.Position + side, Vector3.new(0, -8, 0), params)
		if not hit then
			return
		end
		local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		if look.Magnitude < 0.01 then
			return
		end
		local foot = fxPart({
			Size = Vector3.new(0.7, 0.05, 1.2),
			CFrame = CFrame.lookAt(hit.Position + Vector3.new(0, 0.03, 0), hit.Position + Vector3.new(0, 0.03, 0) + look),
			Material = Enum.Material.SmoothPlastic,
			Transparency = 0.35,
			Theme = { Color = "AccentDark" },
		})
		table.insert(prints, foot)
		if #prints > 70 then
			table.remove(prints, 1):Destroy()
		end
		task.delay(3, function()
			if foot.Parent then
				tween(foot, 2, { Transparency = 1 }, Enum.EasingStyle.Linear)
			end
		end)
		task.delay(5.1, function()
			local i = table.find(prints, foot)
			if i then
				table.remove(prints, i)
			end
			foot:Destroy()
		end)
	end)

	-- tool ESP (tools lying on the ground)
	local toolMarks = {}
	local function isLoose(tool)
		local parent = tool.Parent
		return parent ~= nil and tool:IsDescendantOf(workspace) and not (parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid"))
	end
	local function markTool(tool)
		if toolMarks[tool] or not isLoose(tool) then
			return
		end
		local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
		if not handle then
			return
		end
		local count = 0
		for _ in pairs(toolMarks) do
			count += 1
		end
		if count >= 80 then
			return
		end
		local box = create("SelectionBox", {
			Adornee = handle,
			LineThickness = 0.06,
			SurfaceTransparency = 0.8,
			Theme = { Color3 = "Accent", SurfaceColor3 = "Accent" },
			Parent = fxFolder,
		})
		local tag = Extra.worldTag(handle, "🔧 " .. tool.Name, T.White, 2)
		toolMarks[tool] = { box, tag }
	end
	local function unmarkTool(tool)
		local m = toolMarks[tool]
		if m then
			m[1]:Destroy()
			m[2]:Destroy()
			toolMarks[tool] = nil
		end
	end
	local scanTimer = 0
	RunService.Heartbeat:Connect(function(dt)
		scanTimer += dt
		if scanTimer < 1.5 then
			return
		end
		scanTimer = 0
		if not State.ToolESP then
			for tool in pairs(toolMarks) do
				unmarkTool(tool)
			end
			return
		end
		for tool in pairs(toolMarks) do
			if not isLoose(tool) then
				unmarkTool(tool)
			end
		end
		for _, obj in ipairs(workspace:GetChildren()) do
			if obj:IsA("Tool") then
				markTool(obj)
			elseif obj:IsA("Folder") or (obj:IsA("Model") and not obj:FindFirstChildOfClass("Humanoid")) then
				for _, inner in ipairs(obj:GetChildren()) do
					if inner:IsA("Tool") then
						markTool(inner)
					end
				end
			end
		end
	end)
end

---------------------------------------------------------------------------
-- v7: FUN BATCH
---------------------------------------------------------------------------
do
	-- BALLOON: hold a balloon and float down slowly
	local balloon
	RunService.Heartbeat:Connect(function()
		local char, root = player.Character, getRoot()
		local hand = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
		if not State.Balloon or not root or not hand then
			if balloon then
				flashAt(balloon.ball.Position, T.AccentGlow, 4, 0.2)
				balloon.ball:Destroy()
				balloon.rope:Destroy()
				balloon.force:Destroy()
				balloon.attach:Destroy()
				balloon = nil
			end
			return
		end
		if not balloon or balloon.root ~= root then
			if balloon then
				balloon.ball:Destroy()
				balloon.rope:Destroy()
				balloon.force:Destroy()
				balloon.attach:Destroy()
			end
			local attach = create("Attachment", { Name = "ChinsBalloon", Parent = root })
			balloon = {
				root = root,
				attach = attach,
				force = create("VectorForce", {
					Attachment0 = attach,
					RelativeTo = Enum.ActuatorRelativeTo.World,
					ApplyAtCenterOfMass = true,
					Force = Vector3.zero,
					Parent = root,
				}),
				ball = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.new(2.6, 2.6, 2.6), Material = Enum.Material.SmoothPlastic, Theme = { Color = "Accent" } }),
				rope = fxPart({ Size = Vector3.new(0.05, 0.05, 1), Color = T.White, Material = Enum.Material.SmoothPlastic }),
			}
		end
		local mass = root.AssemblyMass
		local v = root.AssemblyLinearVelocity
		-- lift 80% of your weight, and a bit more when you're falling fast
		local lift = mass * workspace.Gravity * 0.8 + (v.Y < -12 and mass * -v.Y * 4 or 0)
		balloon.force.Force = Vector3.new(0, lift, 0)
		local clock = os.clock()
		local top = hand.Position + Vector3.new(math.sin(clock * 1.3) * 0.5, 6, math.cos(clock * 1.1) * 0.5)
		balloon.ball.CFrame = CFrame.new(top)
		local from = hand.Position
		local len = (top - from).Magnitude
		balloon.rope.Size = Vector3.new(0.05, 0.05, len)
		balloon.rope.CFrame = CFrame.lookAt(from, top) * CFrame.new(0, 0, -len / 2)
	end)

	-- DANCE FLOOR: flashing tiles under you (only you see it)
	local floorTiles = {}
	function Extra.danceFloor()
		Extra.clearDanceFloor()
		local root, hum = getRoot(), getHumanoid()
		if not root or not hum then
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { player.Character, fxFolder }
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), params)
		if not hit then
			notify("Dance Floor", "Stand on the ground first!", 2)
			return
		end
		local y = hit.Position.Y + 0.06
		local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		local base = CFrame.lookAt(Vector3.new(root.Position.X, y, root.Position.Z), Vector3.new(root.Position.X, y, root.Position.Z) + (look.Magnitude > 0.01 and look or Vector3.zAxis))
		for x = -4, 3 do
			for z = -4, 3 do
				local tile = fxPart({
					Name = "ChinsDanceTile",
					Size = Vector3.new(3.9, 0.1, 3.9),
					CFrame = base * CFrame.new(x * 4 + 2, 0, z * 4 + 2),
					Transparency = 0.15,
				})
				table.insert(floorTiles, { part = tile, phase = rng:NextNumber() })
			end
		end
		notify("Dance Floor", "Party time! Try an emote from the Emotes section.", 3)
	end
	function Extra.clearDanceFloor()
		for _, t in ipairs(floorTiles) do
			t.part:Destroy()
		end
		table.clear(floorTiles)
	end
	local tileTimer = 0
	RunService.Heartbeat:Connect(function(dt)
		if #floorTiles == 0 then
			return
		end
		tileTimer += dt
		if tileTimer < 0.25 then
			return
		end
		tileTimer = 0
		for _, t in ipairs(floorTiles) do
			t.part.Color = Color3.fromHSV((t.phase + os.clock() * 0.3 + rng:NextNumber() * 0.25) % 1, 0.9, 1)
		end
	end)

	-- CLONE ARMY
	function Extra.cloneArmy()
		local root = getRoot()
		if not root then
			return
		end
		for i = 1, 6 do
			local a = i / 6 * math.pi * 2
			local spot = root.Position + Vector3.new(math.cos(a) * 7, 0, math.sin(a) * 7)
			Extra.spawnStatue(false, CFrame.lookAt(spot, Vector3.new(root.Position.X, spot.Y, root.Position.Z)), true)
		end
		notify("Clone Army", "Six of you! Hit Clear to remove them.", 3)
	end

	-- MOOD EMOJI + CUSTOM TITLE over your head (only you see it)
	Extra.MOODS = { "None", "😎", "🔥", "💀", "❤️", "😂", "👑", "⭐", "🤡", "👻", "😈", "🐱" }
	local titleBoard, titleText
	RunService.RenderStepped:Connect(function()
		local char = player.Character
		local head = char and char:FindFirstChild("Head")
		local mood = State.Mood ~= "None" and State.Mood or ""
		local title = State.CustomTitle
		local wanted = head and (mood ~= "" or title ~= "")
		if not wanted then
			if titleBoard then
				titleBoard:Destroy()
				titleBoard = nil
			end
			return
		end
		if not titleBoard or titleBoard.Adornee ~= head then
			if titleBoard then
				titleBoard:Destroy()
			end
			titleBoard, titleText = Extra.worldTag(head, "", T.Accent, 2.6)
			titleBoard.Size = UDim2.fromOffset(300, 40)
			titleText.TextSize = 22
			titleText.RichText = true
		end
		local text = mood
		if title ~= "" then
			local safe = string.gsub(string.gsub(string.gsub(title, "&", "&amp;"), "<", "&lt;"), ">", "&gt;")
			text = (mood ~= "" and (mood .. "  ") or "") .. '<font color="' .. hex(T.Accent) .. '">' .. safe .. "</font>"
		end
		titleText.Text = text
	end)

	-- MUSIC PLAYER (any Roblox sound ID that your game is allowed to play)
	local music = create("Sound", { Name = "ChinsMusic", Volume = 0.5, Looped = true, Parent = gui })
	function Extra.playMusic(text)
		local id = string.match(tostring(text or ""), "%d+")
		if not id then
			notify("Music", "Paste a sound ID (the number from the sound's page).", 3)
			return
		end
		music:Stop()
		music.SoundId = "rbxassetid://" .. id
		music.Volume = State.MusicVolume / 100
		music.Looped = State.MusicLoop
		music:Play()
		notify("Music", "Playing sound " .. id .. ". If it's silent, that sound isn't allowed in this game.", 4)
	end
	function Extra.stopMusic()
		music:Stop()
	end
	function Extra.setMusicVolume(v)
		music.Volume = v / 100
	end
	function Extra.setMusicLoop(on)
		music.Looped = on
	end
	function Extra.setMusicSpeed(v)
		music.PlaybackSpeed = v
	end

	-- ORBIT CAMERA (slow cinematic spin around you)
	local orbitAngle = 0
	RunService:BindToRenderStep("ChinsOrbitCam", Enum.RenderPriority.Camera.Value + 3, function(dt)
		local root = getRoot()
		if not State.OrbitCam or not root or State.Freecam or State.Spectate then
			return
		end
		orbitAngle += dt * State.OrbitCamSpeed * 0.3
		local d = State.OrbitCamDistance
		local pos = root.Position + Vector3.new(math.cos(orbitAngle) * d, d * 0.35, math.sin(orbitAngle) * d)
		camera.CFrame = CFrame.lookAt(pos, root.Position + Vector3.new(0, 1.5, 0))
	end)
end

---------------------------------------------------------------------------
-- v7: PLAYERS BATCH
---------------------------------------------------------------------------
do
	Extra.SWARM_PATTERNS = { "Circle", "Figure 8", "Spiral", "Tornado", "Zigzag", "Wobble" }
	function Extra.swarmOffset(angle, t)
		local r, h = State.SwarmRadius, State.SwarmHeight
		local bob = math.sin(t * 2.5) * 1.2
		local pattern = State.SwarmPattern
		if pattern == "Figure 8" then
			return Vector3.new(math.sin(angle) * r, h + bob, math.sin(angle * 2) * r / 2)
		elseif pattern == "Spiral" then
			local rr = r * (0.35 + 0.65 * (math.sin(t * 0.8) + 1) / 2)
			return Vector3.new(math.cos(angle) * rr, h + math.sin(t * 0.8) * 3, math.sin(angle) * rr)
		elseif pattern == "Tornado" then
			local up = (t * 2) % 12
			local rr = r * (0.3 + up / 14)
			return Vector3.new(math.cos(angle * 1.5) * rr, h - 2 + up, math.sin(angle * 1.5) * rr)
		elseif pattern == "Zigzag" then
			local tri = math.abs((angle / math.pi) % 2 - 1) * 6 - 3
			return Vector3.new(math.cos(angle) * r, h + tri, math.sin(angle) * r)
		elseif pattern == "Wobble" then
			local rr = r + math.sin(angle * 5) * r * 0.25
			return Vector3.new(math.cos(angle) * rr, h + math.sin(angle * 3) * 2, math.sin(angle) * rr)
		end
		return Vector3.new(math.cos(angle) * r, h + bob, math.sin(angle) * r)
	end

	local function targetRoot()
		local target = selectedTarget
		local char = target and target.Parent == Players and target.Character
		return char and char:FindFirstChild("HumanoidRootPart"), target
	end

	function Extra.teleportRandom()
		local list = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			local r = plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if r then
				table.insert(list, { plr, r })
			end
		end
		if #list == 0 or not player.Character then
			notify("Teleport", "There's nobody to teleport to.", 2)
			return
		end
		local pick = list[rng:NextInteger(1, #list)]
		player.Character:PivotTo(pick[2].CFrame * CFrame.new(0, 0, 4))
		notify("Teleport", "Teleported to " .. pick[1].DisplayName .. "!", 2)
	end

	-- line to target
	local line, lineTag, lineText
	RunService.RenderStepped:Connect(function()
		local root = getRoot()
		local theirRoot = targetRoot()
		if not State.TargetLine or not root or not theirRoot then
			if line then
				line:Destroy()
				lineTag:Destroy()
				line = nil
			end
			return
		end
		if not line then
			line = fxPart({ Name = "ChinsTargetLine", Size = Vector3.new(0.12, 0.12, 1), Transparency = 0.25, Theme = { Color = "AccentGlow" } })
			lineTag, lineText = Extra.worldTag(line, "", T.White, 0)
		end
		local a, b = root.Position, theirRoot.Position
		local len = (b - a).Magnitude
		if len > 0.1 then
			line.Size = Vector3.new(0.12, 0.12, len)
			line.CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2)
		end
		lineText.Text = math.floor(len) .. " studs"
	end)

	-- look at target
	local wasLooking = false
	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		local theirRoot = targetRoot()
		if State.LookAtTarget and root and hum and theirRoot and not State.Swarm then
			wasLooking = true
			hum.AutoRotate = false
			local flat = Vector3.new(theirRoot.Position.X, root.Position.Y, theirRoot.Position.Z)
			if (flat - root.Position).Magnitude > 0.5 then
				root.CFrame = CFrame.lookAt(root.Position, flat)
			end
		elseif wasLooking then
			wasLooking = false
			if hum then
				hum.AutoRotate = true
			end
		end
	end)

	-- path tracker: dots where your target has been
	local dots = {}
	local trackFor
	local trackTimer = 0
	local function clearDots()
		for _, d in ipairs(dots) do
			d:Destroy()
		end
		table.clear(dots)
	end
	RunService.Heartbeat:Connect(function(dt)
		local theirRoot, target = targetRoot()
		if not State.PathTracker or not theirRoot then
			if #dots > 0 and (not State.PathTracker or target ~= trackFor) then
				clearDots()
			end
			return
		end
		if target ~= trackFor then
			clearDots()
			trackFor = target
		end
		trackTimer += dt
		if trackTimer < 0.3 then
			return
		end
		trackTimer = 0
		local last = dots[#dots]
		if last and (last.Position - theirRoot.Position).Magnitude < 1.5 then
			return
		end
		table.insert(dots, fxPart({
			Shape = Enum.PartType.Ball,
			Size = Vector3.one * 0.6,
			CFrame = CFrame.new(theirRoot.Position - Vector3.new(0, 2, 0)),
			Transparency = 0.2,
			Theme = { Color = "Accent" },
		}))
		while #dots > 60 do
			table.remove(dots, 1):Destroy()
		end
		for i, d in ipairs(dots) do
			d.Transparency = 0.2 + 0.7 * (1 - i / #dots)
		end
	end)

	-- hide just your target (only for you)
	local hiddenChar
	local function setCharHidden(char, hidden)
		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("BasePart") or obj:IsA("Decal") then
				obj.LocalTransparencyModifier = hidden and 1 or 0
			end
		end
	end
	RunService.RenderStepped:Connect(function()
		local target = selectedTarget
		local char = State.HideTarget and target and target.Parent == Players and target.Character or nil
		if hiddenChar and hiddenChar ~= char then
			if hiddenChar.Parent then
				setCharHidden(hiddenChar, false)
			end
			hiddenChar = nil
		end
		if char then
			hiddenChar = char
			setCharHidden(char, true)
		end
	end)

	-- friends in this server
	function Extra.findFriends()
		local names = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				local ok, isFriend = pcall(player.IsFriendsWithAsync, player, plr.UserId)
				if ok and isFriend then
					table.insert(names, plr.DisplayName)
				end
			end
		end
		if #names == 0 then
			notify("Friends", "None of your friends are in this server.", 3)
		else
			notify("Friends", #names .. " here: " .. table.concat(names, ", "), 6)
		end
	end

	-- big avatar picture card
	local card
	function Extra.showAvatarCard(target)
		if card then
			card:Destroy()
			card = nil
		end
		if not target then
			return
		end
		card = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(300, 360),
			ZIndex = 45,
			Theme = { BackgroundColor3 = "Bg" },
			Parent = gui,
		}, { corner(12), stroke("Accent", 1.5, 0) })
		create("ImageLabel", {
			Position = UDim2.fromOffset(20, 20),
			Size = UDim2.fromOffset(260, 260),
			BackgroundTransparency = 1,
			Image = "rbxthumb://type=Avatar&id=" .. target.UserId .. "&w=420&h=420",
			ZIndex = 46,
			Parent = card,
		})
		label({
			Text = target.DisplayName,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(0, 284),
			Size = UDim2.new(1, 0, 0, 24),
			ZIndex = 46,
			Parent = card,
		})
		label({
			Text = "@" .. target.Name,
			Font = T.FontMed,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Center,
			Theme = { TextColor3 = "SubText" },
			Position = UDim2.fromOffset(0, 306),
			Size = UDim2.new(1, 0, 0, 18),
			ZIndex = 46,
			Parent = card,
		})
		local close = Extra.makeButton(card, "Close", function()
			if card then
				card:Destroy()
				card = nil
			end
		end, "ghost", UDim2.fromOffset(120, 26))
		close.Button.AnchorPoint = Vector2.new(0.5, 1)
		close.Button.Position = UDim2.new(0.5, 0, 1, -8)
		close.Button.ZIndex = 46
	end
end

---------------------------------------------------------------------------
-- v7: WORLD BATCH
---------------------------------------------------------------------------
do
	local builds = create("Folder", { Name = "ChinsBuilds", Parent = workspace })
	local blocks = {}
	local trampolines = {}
	local padSize = setmetatable({}, { __mode = "k" })
	Extra.BUILD_MATERIALS = { "Plastic", "Neon", "Wood", "Brick", "Glass", "Ice", "Marble", "Metal", "DiamondPlate", "ForceField", "Grass", "Sand" }

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	function Extra.buildAt()
		local loc = UserInputService:GetMouseLocation()
		local ray = camera:ViewportPointToRay(loc.X, loc.Y)
		params.FilterDescendantsInstances = { player.Character, fxFolder }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 600, params)
		if not hit then
			return
		end
		if #blocks >= 500 then
			notify("Build", "That's 500 blocks! Clear some first.", 2)
			return
		end
		local size = State.BuildSize
		local spot = hit.Position + hit.Normal * (size / 2)
		local function snap(v)
			return math.floor(v / size + 0.5) * size
		end
		spot = Vector3.new(snap(spot.X), snap(spot.Y - size / 2) + size / 2, snap(spot.Z))
		local block = create("Part", {
			Name = "ChinsBlock",
			Anchored = true,
			Size = Vector3.one * size,
			CFrame = CFrame.new(spot),
			Color = State.BuildColor,
			Material = Enum.Material[State.BuildMaterial] or Enum.Material.Plastic,
			TopSurface = Enum.SurfaceType.Smooth,
			BottomSurface = Enum.SurfaceType.Smooth,
			Parent = builds,
		})
		table.insert(blocks, block)
		flashAt(spot, State.BuildColor, size * 1.2, 0.15)
	end
	function Extra.undoBlock()
		local b = table.remove(blocks)
		if b then
			b:Destroy()
		end
	end
	function Extra.clearBuilds()
		for _, b in ipairs(blocks) do
			b:Destroy()
		end
		table.clear(blocks)
		for _, t in ipairs(trampolines) do
			t:Destroy()
		end
		table.clear(trampolines)
	end

	function Extra.spawnTrampoline()
		local root = getRoot()
		if not root then
			return
		end
		params.FilterDescendantsInstances = { player.Character, fxFolder }
		local front = root.Position + Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit * 7
		local hit = workspace:Raycast(front + Vector3.new(0, 4, 0), Vector3.new(0, -20, 0), params)
		local y = hit and hit.Position.Y or (root.Position.Y - 3)
		if #trampolines >= 8 then
			table.remove(trampolines, 1):Destroy()
		end
		local pad = create("Part", {
			Name = "ChinsTrampoline",
			Anchored = true,
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.6, 7, 7),
			CFrame = CFrame.new(front.X, y + 0.3, front.Z) * CFrame.Angles(0, 0, math.pi / 2),
			Material = Enum.Material.Neon,
			Theme = { Color = "Accent" },
			Parent = builds,
		})
		table.insert(trampolines, pad)
		padSize[pad] = pad.Size
		notify("Trampoline", "Jump on it! (only you see it)", 2)
	end
	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		if #trampolines == 0 or not root or not hum then
			return
		end
		for _, pad in ipairs(trampolines) do
			local offset = root.Position - pad.Position
			local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
			if flat < 3.5 and offset.Y > 0 and offset.Y < 4.5 and root.AssemblyLinearVelocity.Y <= 1 then
				local v = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(v.X, State.TrampolinePower, v.Z)
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
				local s = padSize[pad] or pad.Size
				pad.Size = Vector3.new(s.X, s.Y * 1.1, s.Z * 1.1)
				tween(pad, 0.3, { Size = s }, Enum.EasingStyle.Back)
			end
		end
	end)

	-- wind
	local originalWind = workspace.GlobalWind
	function Extra.applyWind()
		if State.WindStrength <= 0 then
			workspace.GlobalWind = originalWind
			return
		end
		local a = math.rad(State.WindDirection)
		workspace.GlobalWind = Vector3.new(math.cos(a), 0, math.sin(a)) * State.WindStrength
	end

	-- clouds
	local cloudsObj, madeClouds, originalClouds
	function Extra.applyClouds()
		if cloudsObj then
			cloudsObj.Cover = State.CloudCover
			cloudsObj.Density = State.CloudDensity
			cloudsObj.Color = State.CloudColor
		end
	end
	function Extra.setClouds(on)
		local terrain = workspace.Terrain
		if on then
			cloudsObj = terrain:FindFirstChildOfClass("Clouds")
			if cloudsObj then
				originalClouds = { cloudsObj.Cover, cloudsObj.Density, cloudsObj.Color, cloudsObj.Enabled }
				cloudsObj.Enabled = true
				madeClouds = false
			else
				cloudsObj = create("Clouds", { Name = "ChinsClouds", Parent = terrain })
				madeClouds = true
			end
			Extra.applyClouds()
		elseif cloudsObj then
			if madeClouds then
				cloudsObj:Destroy()
			elseif originalClouds and cloudsObj.Parent then
				cloudsObj.Cover, cloudsObj.Density, cloudsObj.Color, cloudsObj.Enabled = table.unpack(originalClouds)
			end
			cloudsObj, originalClouds = nil, nil
		end
	end

	-- water
	local terrain = workspace.Terrain
	local originalWater = {
		color = terrain.WaterColor,
		transparency = terrain.WaterTransparency,
		waves = terrain.WaterWaveSize,
		reflect = terrain.WaterReflectance,
	}
	Extra.originalWaterColor = originalWater.color
	function Extra.applyWater()
		terrain.WaterColor = State.WaterColor or originalWater.color
		terrain.WaterTransparency = State.WaterTransparency
		terrain.WaterWaveSize = State.WaterWaves
	end
	function Extra.resetWater()
		terrain.WaterColor = originalWater.color
		terrain.WaterTransparency = originalWater.transparency
		terrain.WaterWaveSize = originalWater.waves
		terrain.WaterReflectance = originalWater.reflect
	end
	Extra.originalWater = originalWater
end

---------------------------------------------------------------------------
-- v7: SETTINGS BATCH
---------------------------------------------------------------------------
do
	-- corner roundness
	local originalCorners = setmetatable({}, { __mode = "k" })
	function Extra.setRoundness(factor)
		for _, obj in ipairs(Holder:GetDescendants()) do
			if obj:IsA("UICorner") then
				local orig = originalCorners[obj]
				if not orig then
					orig = obj.CornerRadius
					originalCorners[obj] = orig
				end
				if orig.Scale == 0 then
					obj.CornerRadius = UDim.new(0, math.floor(orig.Offset * factor + 0.5))
				end
			end
		end
	end

	-- pulsing glow around the menu
	local glowStroke, glowOriginal
	RunService.RenderStepped:Connect(function()
		if not glowStroke then
			glowStroke = Extra.Main and Extra.Main:FindFirstChildOfClass("UIStroke")
			if not glowStroke then
				return
			end
			glowOriginal = { glowStroke.Thickness, glowStroke.Transparency }
		end
		if Settings.BorderGlow then
			local s = (math.sin(os.clock() * 3) + 1) / 2
			glowStroke.Thickness = 1.5 + s * 2
			glowStroke.Transparency = 0.5 * (1 - s)
			Extra.glowWasOn = true
		elseif Extra.glowWasOn then
			Extra.glowWasOn = false
			glowStroke.Thickness, glowStroke.Transparency = glowOriginal[1], glowOriginal[2]
		end
	end)

	-- session stats
	local joinedAt = os.clock()
	local distance, jumps = 0, 0
	local lastPos
	local wasJump = false
	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		if not root or not hum then
			lastPos = nil
			return
		end
		if lastPos then
			local step = (root.Position - lastPos).Magnitude
			if step < 30 then -- ignore teleports
				distance += step
			end
		end
		lastPos = root.Position
		local jumping = hum:GetState() == Enum.HumanoidStateType.Jumping
		if jumping and not wasJump then
			jumps += 1
		end
		wasJump = jumping
	end)
	function Extra.sessionText()
		local secs = math.floor(os.clock() - joinedAt)
		local a = hex(T.Accent)
		return string.format(
			'<font color="%s">TIME</font> %d:%02d:%02d   <font color="%s">WALKED</font> %s studs   <font color="%s">JUMPS</font> %d   <font color="%s">KILLS</font> %d   <font color="%s">DEATHS</font> %d',
			a, secs // 3600, (secs // 60) % 60, secs % 60, a, tostring(math.floor(distance)), a, jumps, a, Extra.kills or 0, a, Extra.deaths or 0
		)
	end

	-- reset every switch and slider to how it started
	function Extra.resetAllControls()
		for _, c in ipairs(Extra.controlDefaults) do
			pcall(c.api.Set, c.default)
		end
	end
end

---------------------------------------------------------------------------
-- v8: CUSTOM EMOTES (made from code, so they work in any game)
---------------------------------------------------------------------------
do
	local A, rad, sin, abs = CFrame.Angles, math.rad, math.sin, math.abs
	local function P(x, y, z)
		return CFrame.new(x, y, z)
	end
	local function wave(t, speed, phase)
		return sin(t * speed + (phase or 0))
	end
	local function pulse(t, speed, phase) -- 0..1
		return (sin(t * speed + (phase or 0)) + 1) / 2
	end
	local function ease(x) -- smooth 0..1
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end

	-- Every pose is written in the parent part's space:
	--   arms/legs hang down; A(+a,0,0) swings them forward, A(0,0,+a) swings the right arm out to the right
	--   A(-a,0,0) on the neck or waist leans forward, A(0,a,0) turns
	-- ctx.t = time, ctx.h = how high your hips are off the ground, ctx.r6 = old 6-part body
	local EMOTES = {
		-- GOOFY -------------------------------------------------------------
		{ "T-Pose", "Goofy", function(c)
			return { rShoulder = A(0, 0, rad(90)), lShoulder = A(0, 0, rad(-90)), neck = A(0, 0, rad(4) * wave(c.t, 2)) }
		end },
		{ "Helicopter", "Goofy", function(c)
			return {
				root = P(0, 0.6 + wave(c.t, 3) * 0.3, 0) * A(0, c.t * 14, 0),
				rShoulder = A(0, 0, rad(90)), lShoulder = A(0, 0, rad(-90)),
				neck = A(rad(10), 0, 0),
			}
		end },
		{ "Spaghetti Arms", "Goofy", function(c)
			local t = c.t
			return {
				rShoulder = A(wave(t, 6) * 0.9, 0, 0.7 + wave(t, 5) * 0.7), rElbow = A(wave(t, 7, 1) * 1.2, 0, wave(t, 6, 2) * 0.6),
				lShoulder = A(wave(t, 6, 2) * 0.9, 0, -0.7 - wave(t, 5, 1) * 0.7), lElbow = A(wave(t, 7, 3) * 1.2, 0, wave(t, 6) * 0.6),
				waist = A(0, wave(t, 3) * 0.3, wave(t, 4) * 0.15), neck = A(0, 0, wave(t, 5, 1) * 0.3),
			}
		end },
		{ "Rage Quit", "Goofy", function(c)
			local t = c.t
			return {
				rShoulder = A(wave(t, 21) * 1.4, 0, 1.2 + wave(t, 17) * 0.8), rElbow = A(1 + wave(t, 19) * 0.8, 0, 0),
				lShoulder = A(wave(t, 23, 1) * 1.4, 0, -1.2 - wave(t, 18) * 0.8), lElbow = A(1 + wave(t, 20) * 0.8, 0, 0),
				neck = A(rad(15), wave(t, 25) * 0.5, 0),
				root = P(wave(t, 31) * 0.08, abs(wave(t, 13)) * 0.25, 0),
				rHip = A(wave(t, 14) * 0.4, 0, 0), lHip = A(-wave(t, 14) * 0.4, 0, 0),
			}
		end },
		{ "Jellyfish", "Goofy", function(c)
			local t = c.t
			local p = pulse(t, 2.5)
			return {
				root = P(0, 0.6 + p * 0.8, 0),
				rShoulder = A(0, 0, rad(40) + p * rad(80)), lShoulder = A(0, 0, -rad(40) - p * rad(80)),
				rElbow = A(0, 0, -p * rad(50)), lElbow = A(0, 0, p * rad(50)),
				rHip = A(wave(t, 5) * 0.3, 0, rad(15) * p), lHip = A(wave(t, 5, 2) * 0.3, 0, -rad(15) * p),
				rKnee = A(-p * 0.8, 0, 0), lKnee = A(-p * 0.8, 0, 0),
			}
		end },
		{ "Shocked", "Goofy", function(c)
			local j = wave(c.t, 40) * 0.04
			return {
				rShoulder = A(rad(150) + j, 0, rad(30)), lShoulder = A(rad(150) - j, 0, rad(-30)),
				rElbow = A(rad(70), 0, 0), lElbow = A(rad(70), 0, 0),
				neck = A(rad(12), j * 3, 0), waist = A(rad(8), 0, 0),
			}
		end },
		{ "Facepalm", "Goofy", function(c)
			return {
				rShoulder = A(rad(115), 0, rad(-25)), rElbow = A(rad(120), 0, 0),
				neck = A(rad(-28), wave(c.t, 3) * 0.25, 0), waist = A(rad(-8), 0, 0),
			}
		end },
		{ "Zombie", "Goofy", function(c)
			local t = c.t
			return {
				rShoulder = A(rad(90) + wave(t, 3) * 0.1, 0, rad(-5)), lShoulder = A(rad(90) + wave(t, 3, 1) * 0.1, 0, rad(5)),
				neck = A(rad(-10), 0, rad(20) * wave(t, 1.2)), waist = A(rad(-10), 0, rad(6) * wave(t, 2)),
			}
		end },
		{ "Penguin", "Goofy", function(c)
			local t = c.t
			return {
				rShoulder = A(rad(-10), 0, rad(22) + wave(t, 12) * rad(8)), lShoulder = A(rad(-10), 0, rad(-22) - wave(t, 12) * rad(8)),
				root = A(0, 0, rad(10) * wave(t, 6)), neck = A(rad(12), 0, 0),
				rHip = A(0, 0, rad(4)), lHip = A(0, 0, rad(-4)),
			}
		end },
		{ "Chicken Dance", "Goofy", function(c)
			local t = c.t
			local f = pulse(t, 10)
			return {
				rShoulder = A(rad(-15), 0, rad(15) + f * rad(55)), lShoulder = A(rad(-15), 0, rad(-15) - f * rad(55)),
				rElbow = A(rad(110), 0, 0), lElbow = A(rad(110), 0, 0),
				neck = A(rad(-20) * pulse(t, 10, 1), 0, 0),
				rKnee = A(-pulse(t, 5) * 0.5, 0, 0), lKnee = A(-pulse(t, 5, math.pi) * 0.5, 0, 0),
				root = P(0, -pulse(t, 10) * 0.15, 0),
			}
		end },
		{ "Worm", "Goofy", function(c)
			local t = c.t * 6
			return {
				root = P(0, -(c.h - 0.6) + abs(sin(t)) * 0.5, 0) * A(rad(-90) + sin(t) * 0.25, 0, 0),
				waist = A(sin(t + 1) * 0.5, 0, 0), neck = A(sin(t + 2) * 0.5, 0, 0),
				rHip = A(sin(t + 3) * 0.6, 0, 0), lHip = A(sin(t + 3) * 0.6, 0, 0),
				rShoulder = A(rad(-15), 0, rad(10)), lShoulder = A(rad(-15), 0, rad(-10)),
			}
		end },
		{ "Headspin", "Goofy", function(c)
			return {
				root = P(0, c.h * 0.4, 0) * A(0, c.t * 12, 0) * A(math.pi, 0, 0),
				rShoulder = A(0, 0, rad(70)), lShoulder = A(0, 0, rad(-70)),
				rHip = A(0, 0, rad(35)), lHip = A(0, 0, rad(-35)),
			}
		end },
		{ "Tornado", "Goofy", function(c)
			return {
				root = P(0, 0.4, 0) * A(0, c.t * 26, 0),
				rShoulder = A(0, 0, rad(100)), lShoulder = A(0, 0, rad(-100)),
				neck = A(rad(15), 0, 0),
			}
		end },
		{ "Bee Buzz", "Goofy", function(c)
			local t = c.t
			local j = wave(t, 60) * 0.03
			return {
				root = P(0, wave(t, 4) * 0.2, 0) * A(rad(-25) + j, 0, j),
				rShoulder = A(rad(50), 0, rad(10)), lShoulder = A(rad(50), 0, rad(-10)),
				rElbow = A(rad(100) + wave(t, 30) * 0.2, 0, 0), lElbow = A(rad(100) + wave(t, 30, 1) * 0.2, 0, 0),
				rHip = A(rad(55), 0, rad(8)), lHip = A(rad(55), 0, rad(-8)),
				rKnee = A(rad(-80) + wave(t, 25) * 0.15, 0, 0), lKnee = A(rad(-80) + wave(t, 25, 1) * 0.15, 0, 0),
				neck = A(rad(20), 0, 0),
			}
		end },

		-- DANCES ------------------------------------------------------------
		{ "Floss", "Dances", function(c)
			local s = wave(c.t, 7)
			return {
				rShoulder = A(rad(28) * s, 0, rad(32) * s), lShoulder = A(-rad(28) * s, 0, rad(32) * s),
				waist = A(0, 0, -rad(10) * s), root = P(-0.3 * s, 0, 0),
			}
		end },
		{ "Robot", "Dances", function(c)
			local KEYS = {
				{ 90, 0, 0, 90, 0 }, { 90, 90, 30, 0, 25 }, { 0, 90, 0, 90, -25 }, { 45, 45, -30, 30, 0 },
			}
			local k = KEYS[math.floor(c.t * 2.5) % #KEYS + 1]
			return {
				rShoulder = A(rad(k[1]), 0, rad(10)), rElbow = A(rad(k[2]), 0, 0),
				lShoulder = A(rad(k[4]), 0, rad(-10)), lElbow = A(rad(90 - k[2]), 0, 0),
				neck = A(0, rad(k[5]), 0), waist = A(0, rad(k[3]), 0),
			}
		end },
		{ "Disco Point", "Dances", function(c)
			local s = wave(c.t, 4)
			return {
				rShoulder = A(rad(20) + rad(40) * s, 0, rad(95) + rad(55) * s), rElbow = A(rad(10), 0, 0),
				lShoulder = A(0, 0, rad(-15)), lElbow = A(rad(60), 0, 0),
				waist = A(0, 0, rad(-8) * s), neck = A(rad(10) * s, 0, rad(-10) * s),
				root = P(0.2 * s, 0, 0),
			}
		end },
		{ "Hype", "Dances", function(c)
			local t = c.t
			return {
				rShoulder = A(rad(160), 0, rad(20) + rad(15) * wave(t, 8)), lShoulder = A(rad(160), 0, rad(-20) - rad(15) * wave(t, 8, 1)),
				rElbow = A(rad(15) * pulse(t, 8), 0, 0), lElbow = A(rad(15) * pulse(t, 8, 1), 0, 0),
				root = P(0, abs(wave(t, 6)) * 0.6, 0), neck = A(rad(15), 0, 0),
			}
		end },
		{ "Jumping Jacks", "Dances", function(c)
			local p = pulse(c.t, 7)
			return {
				rShoulder = A(0, 0, rad(170) * p), lShoulder = A(0, 0, rad(-170) * p),
				rHip = A(0, 0, rad(25) * p), lHip = A(0, 0, rad(-25) * p),
				root = P(0, 0.5 * p, 0),
			}
		end },
		{ "Air Guitar", "Dances", function(c)
			local t = c.t
			return {
				lShoulder = A(rad(60), 0, rad(-35)), lElbow = A(rad(20), 0, 0),
				rShoulder = A(rad(35), 0, rad(-10)), rElbow = A(rad(70) + rad(35) * wave(t, 16), 0, 0),
				neck = A(rad(-15) * pulse(t, 8), 0, 0), waist = A(rad(-10), 0, rad(6) * wave(t, 4)),
				rKnee = A(-0.3 * pulse(t, 4), 0, 0), lKnee = A(-0.3 * pulse(t, 4), 0, 0),
			}
		end },
		{ "Pony Ride", "Dances", function(c)
			local t = c.t
			local b = abs(wave(t, 9))
			return {
				root = P(0, -0.4 + b * 0.5, 0),
				rShoulder = A(rad(50), 0, rad(-10)), lShoulder = A(rad(50), 0, rad(10)),
				rElbow = A(rad(60) + b * 0.3, 0, 0), lElbow = A(rad(60) + b * 0.3, 0, 0),
				rHip = A(rad(25) * wave(t, 4.5), 0, rad(10)), lHip = A(-rad(25) * wave(t, 4.5), 0, rad(-10)),
				rKnee = A(-rad(40), 0, 0), lKnee = A(-rad(40), 0, 0),
			}
		end },
		{ "Cossack Kicks", "Dances", function(c)
			local t = c.t
			local side = wave(t, 6) > 0
			local k = abs(wave(t, 6))
			return {
				root = P(0, -1.1, 0),
				rHip = A(side and rad(85) * k or rad(70), 0, 0), rKnee = A(side and 0 or rad(-120), 0, 0),
				lHip = A(side and rad(70) or rad(85) * k, 0, 0), lKnee = A(side and rad(-120) or 0, 0, 0),
				rShoulder = A(rad(85), 0, rad(-30)), lShoulder = A(rad(85), 0, rad(30)),
				rElbow = A(rad(70), 0, 0), lElbow = A(rad(70), 0, 0),
			}
		end },
		{ "Ballerina", "Dances", function(c)
			return {
				root = P(0, 0.3, 0) * A(0, c.t * 7, 0),
				rShoulder = A(0, 0, rad(165)), rElbow = A(0, 0, rad(-25)),
				lShoulder = A(rad(20), 0, rad(-60)), lElbow = A(rad(40), 0, 0),
				lHip = A(rad(30), 0, rad(-20)), lKnee = A(rad(-90), 0, 0),
				neck = A(rad(10), 0, 0),
			}
		end },
		{ "Head Bang", "Dances", function(c)
			local t = c.t
			return {
				neck = A(-rad(40) * pulse(t, 12), 0, 0), waist = A(-rad(15) * pulse(t, 12, -0.5), 0, 0),
				rShoulder = A(rad(170), 0, rad(10)), rElbow = A(rad(10), 0, 0),
				lShoulder = A(rad(40), 0, rad(-20)), lElbow = A(rad(80), 0, 0),
				rKnee = A(-0.25 * pulse(t, 12), 0, 0), lKnee = A(-0.25 * pulse(t, 12), 0, 0),
			}
		end },

		-- POSES -------------------------------------------------------------
		{ "Dab", "Poses", function(c)
			local p = ease(c.t * 4)
			return {
				rShoulder = A(rad(30) * p, 0, rad(125) * p), lShoulder = A(rad(95) * p, 0, rad(-45) * p),
				lElbow = A(rad(110) * p, 0, 0), neck = A(rad(-30) * p, 0, rad(25) * p),
				waist = A(0, rad(-10) * p, 0),
			}
		end },
		{ "Superhero", "Poses", function(c)
			return {
				rShoulder = A(rad(170), 0, rad(-8)), lShoulder = A(0, 0, rad(-35)), lElbow = A(rad(100), 0, rad(30)),
				waist = A(rad(8), 0, 0), neck = A(rad(12), rad(-15), 0),
				rHip = A(0, 0, rad(10)), lHip = A(0, 0, rad(-10)),
				root = P(0, wave(c.t, 2) * 0.05, 0),
			}
		end },
		{ "Superhero Fly", "Poses", function(c)
			return {
				root = P(0, 0.8 + wave(c.t, 2) * 0.25, 0) * A(rad(-80), 0, 0),
				rShoulder = A(rad(175), 0, 0), lShoulder = A(rad(-10), 0, rad(-10)),
				neck = A(rad(55), 0, 0), rKnee = A(rad(-15), 0, 0),
			}
		end },
		{ "Salute", "Poses", function(c)
			local p = ease(c.t * 3)
			return {
				rShoulder = A(rad(75) * p, 0, rad(65) * p), rElbow = A(rad(125) * p, 0, 0),
				neck = A(rad(5) * p, 0, 0),
			}
		end },
		{ "Shrug", "Poses", function(c)
			local p = pulse(c.t, 3)
			return {
				rShoulder = A(rad(10), 0, rad(15) + rad(15) * p), rElbow = A(rad(85), 0, 0),
				lShoulder = A(rad(10), 0, rad(-15) - rad(15) * p), lElbow = A(rad(85), 0, 0),
				neck = A(0, 0, rad(18) * p), root = P(0, 0.12 * p, 0),
			}
		end },
		{ "Bow", "Poses", function(c)
			local p = ease(c.t * 1.5)
			return {
				waist = A(rad(-65) * p, 0, 0), neck = A(rad(-20) * p, 0, 0),
				rShoulder = A(rad(40) * p, 0, rad(-25) * p), rElbow = A(rad(80) * p, 0, 0),
				lShoulder = A(rad(-20) * p, 0, 0),
			}
		end },
		{ "Meditate", "Poses", function(c)
			local t = c.t
			return {
				root = P(0, 0.4 + wave(t, 1.5) * 0.25, 0),
				rHip = A(rad(85), 0, rad(35)), rKnee = A(rad(-130), 0, 0),
				lHip = A(rad(85), 0, rad(-35)), lKnee = A(rad(-130), 0, 0),
				rShoulder = A(rad(25), 0, rad(18)), rElbow = A(rad(55), 0, 0),
				lShoulder = A(rad(25), 0, rad(-18)), lElbow = A(rad(55), 0, 0),
				neck = A(rad(-5), 0, 0),
			}
		end },
		{ "Sleep", "Poses", function(c)
			local b = wave(c.t, 1.6)
			return {
				root = P(0, -(c.h - 0.6), 0) * A(rad(90), 0, 0),
				waist = A(b * 0.04, 0, 0), neck = A(rad(10), rad(30), 0),
				rShoulder = A(rad(-10), 0, rad(15)), lShoulder = A(rad(160), 0, rad(-20)), lElbow = A(rad(40), 0, 0),
				rKnee = A(rad(-20), 0, 0),
			}
		end },
		{ "Thinking", "Poses", function(c)
			return {
				rShoulder = A(rad(80), 0, rad(-15)), rElbow = A(rad(140), 0, 0),
				lShoulder = A(rad(40), 0, rad(15)), lElbow = A(rad(95), 0, 0),
				neck = A(rad(12), 0, rad(12) + rad(4) * wave(c.t, 1.5)),
			}
		end },

		-- MOVES -------------------------------------------------------------
		{ "Ninja Run", "Moves", function()
			return {
				rShoulder = A(rad(-75), 0, rad(12)), lShoulder = A(rad(-75), 0, rad(-12)),
				waist = A(rad(-28), 0, 0), neck = A(rad(22), 0, 0),
			}
		end, true },
		{ "Boxing", "Moves", function(c)
			local t = c.t
			local r = math.max(0, wave(t, 9))
			local l = math.max(0, wave(t, 9, math.pi))
			return {
				rShoulder = A(rad(55) + rad(40) * r, 0, rad(-10)), rElbow = A(rad(110) * (1 - r), 0, 0),
				lShoulder = A(rad(55) + rad(40) * l, 0, rad(10)), lElbow = A(rad(110) * (1 - l), 0, 0),
				waist = A(0, rad(20) * (l - r), 0), root = P(0, -0.2 + abs(wave(t, 4.5)) * 0.15, 0),
				rKnee = A(rad(-20), 0, 0), lKnee = A(rad(-20), 0, 0), rHip = A(rad(10), 0, 0),
			}
		end },
		{ "Wave Big", "Moves", function(c)
			return {
				rShoulder = A(0, 0, rad(150)), rElbow = A(0, 0, rad(35) * wave(c.t, 8)),
				neck = A(0, 0, rad(8) * wave(c.t, 4)),
			}
		end },
		{ "Clap", "Moves", function(c)
			local s = pulse(c.t, 10)
			return {
				rShoulder = A(rad(70), 0, rad(-12) + rad(28) * s), lShoulder = A(rad(70), 0, rad(12) - rad(28) * s),
				rElbow = A(rad(30), 0, 0), lElbow = A(rad(30), 0, 0),
			}
		end, true },
		{ "Muscle Flex", "Moves", function(c)
			local p = pulse(c.t, 4)
			return {
				rShoulder = A(0, 0, rad(90)), rElbow = A(0, 0, rad(70) + rad(30) * p),
				lShoulder = A(0, 0, rad(-90)), lElbow = A(0, 0, rad(-70) - rad(30) * p),
				waist = A(rad(5), 0, 0), neck = A(rad(10), rad(20) * wave(c.t, 2), 0),
			}
		end },
		{ "Backflip", "Moves", function(c)
			local p = ease(c.t / 0.7)
			local tuck = sin(p * math.pi)
			return {
				root = P(0, tuck * 1.5, 0) * A(p * math.pi * 2, 0, 0),
				rHip = A(rad(80) * tuck, 0, 0), lHip = A(rad(80) * tuck, 0, 0),
				rKnee = A(-rad(100) * tuck, 0, 0), lKnee = A(-rad(100) * tuck, 0, 0),
				rShoulder = A(rad(60) * tuck, 0, rad(20)), lShoulder = A(rad(60) * tuck, 0, rad(-20)),
			}
		end, false, 0.7 },
		{ "Front Flip", "Moves", function(c)
			local p = ease(c.t / 0.7)
			local tuck = sin(p * math.pi)
			return {
				root = P(0, tuck * 1.5, 0) * A(-p * math.pi * 2, 0, 0),
				rHip = A(rad(80) * tuck, 0, 0), lHip = A(rad(80) * tuck, 0, 0),
				rKnee = A(-rad(100) * tuck, 0, 0), lKnee = A(-rad(100) * tuck, 0, 0),
				rShoulder = A(rad(60) * tuck, 0, rad(20)), lShoulder = A(rad(60) * tuck, 0, rad(-20)),
			}
		end, false, 0.7 },
		{ "Cartwheel", "Moves", function(c)
			local p = ease(c.t / 0.9)
			return {
				root = P(0, sin(p * math.pi) * 1.2, 0) * A(0, 0, p * math.pi * 2),
				rShoulder = A(0, 0, rad(160)), lShoulder = A(0, 0, rad(-160)),
				rHip = A(0, 0, rad(35)), lHip = A(0, 0, rad(-35)),
			}
		end, false, 0.9 },
		{ "Spin Kick", "Moves", function(c)
			local p = ease(c.t / 0.6)
			return {
				root = P(0, sin(p * math.pi) * 0.8, 0) * A(0, p * math.pi * 2, 0),
				rHip = A(0, 0, rad(80) * sin(p * math.pi)), rShoulder = A(0, 0, rad(60)), lShoulder = A(0, 0, rad(-60)),
			}
		end, false, 0.6 },

		-- HIDDEN: used by the menu's tricks (not shown as buttons) --------------------
		{ "Crouch", "Hidden", function()
			return {
				root = P(0, -0.9, 0), rHip = A(rad(70), 0, 0), lHip = A(rad(70), 0, 0),
				rKnee = A(rad(-110), 0, 0), lKnee = A(rad(-110), 0, 0),
				waist = A(rad(-25), 0, 0), rShoulder = A(rad(-30), 0, rad(10)), lShoulder = A(rad(-30), 0, rad(-10)),
			}
		end },
		{ "Slide", "Hidden", function()
			return {
				root = P(0, -1.4, 0) * A(rad(35), 0, 0),
				rHip = A(rad(60), 0, 0), rKnee = A(rad(-5), 0, 0),
				lHip = A(rad(10), 0, 0), lKnee = A(rad(-80), 0, 0),
				rShoulder = A(rad(-20), 0, rad(35)), lShoulder = A(rad(-20), 0, rad(-35)), neck = A(rad(-15), 0, 0),
			}
		end, false, 0.75 },
		{ "Sword Swing", "Hidden", function(c)
			local p = ease(c.t / 0.35)
			return {
				rShoulder = A(rad(150) - rad(110) * p, 0, rad(30) - rad(55) * p),
				rElbow = A(rad(30) * (1 - p), 0, 0),
				waist = A(0, rad(25) - rad(50) * p, 0),
			}
		end, true, 0.4 },

		-- WALK STYLES: arms and body only, your legs keep walking ---------------------
		{ "Walk: Zombie", "Walk", function(c)
			return {
				rShoulder = A(rad(90) + wave(c.t, 3) * 0.08, 0, 0), lShoulder = A(rad(90) + wave(c.t, 3, 1) * 0.08, 0, 0),
				neck = A(rad(-12), 0, rad(15) * wave(c.t, 1.5)),
			}
		end, true },
		{ "Walk: Ninja", "Walk", function()
			return {
				rShoulder = A(rad(-75), 0, rad(12)), lShoulder = A(rad(-75), 0, rad(-12)),
				waist = A(rad(-28), 0, 0), neck = A(rad(22), 0, 0),
			}
		end, true },
		{ "Walk: Proud", "Walk", function(c)
			local s = wave(c.t, 7)
			return {
				rShoulder = A(rad(45) * s, 0, rad(18)), lShoulder = A(-rad(45) * s, 0, rad(-18)),
				waist = A(rad(10), rad(8) * s, 0), neck = A(rad(14), 0, 0),
			}
		end, true },
		{ "Walk: Sneaky", "Walk", function(c)
			return {
				root = P(0, -0.5, 0),
				rShoulder = A(rad(70), 0, rad(-10)), rElbow = A(rad(80), 0, 0),
				lShoulder = A(rad(70), 0, rad(10)), lElbow = A(rad(80), 0, 0),
				waist = A(rad(-20), 0, 0), neck = A(rad(15), rad(25) * wave(c.t, 1.3), 0),
			}
		end, true },
		{ "Walk: Robot", "Walk", function(c)
			local s = (wave(c.t, 6) > 0) and 1 or -1
			return {
				rShoulder = A(rad(35) * s, 0, 0), rElbow = A(rad(90), 0, 0),
				lShoulder = A(-rad(35) * s, 0, 0), lElbow = A(rad(90), 0, 0),
				neck = A(0, rad(10) * s, 0),
			}
		end, true },
		{ "Walk: T-Pose", "Walk", function()
			return { rShoulder = A(0, 0, rad(90)), lShoulder = A(0, 0, rad(-90)) }
		end, true },
		{ "Walk: Hands Up", "Walk", function(c)
			return {
				rShoulder = A(rad(170), 0, rad(15) + rad(10) * wave(c.t, 8)), lShoulder = A(rad(170), 0, rad(-15) - rad(10) * wave(c.t, 8, 1)),
			}
		end, true },
		{ "Walk: Airplane", "Walk", function(c)
			return {
				rShoulder = A(0, 0, rad(90)), lShoulder = A(0, 0, rad(-90)),
				waist = A(rad(-15), 0, rad(18) * wave(c.t, 1.5)), root = A(0, 0, rad(8) * wave(c.t, 1.5)),
			}
		end, true },
		{ "Walk: Penguin", "Walk", function(c)
			return {
				rShoulder = A(rad(-10), 0, rad(22) + wave(c.t, 12) * rad(8)), lShoulder = A(rad(-10), 0, rad(-22) - wave(c.t, 12) * rad(8)),
				root = A(0, 0, rad(10) * wave(c.t, 6)),
			}
		end, true },
	}

	Extra.EMOTES, Extra.EMOTE_BY_NAME, Extra.EMOTE_CATEGORIES = {}, {}, {}
	for _, e in ipairs(EMOTES) do
		local emote = { name = e[1], category = e[2], pose = e[3], partial = e[4] == true, duration = e[5] }
		table.insert(Extra.EMOTES, emote)
		Extra.EMOTE_BY_NAME[emote.name] = emote
		local list = Extra.EMOTE_CATEGORIES[emote.category]
		if not list then
			list = {}
			Extra.EMOTE_CATEGORIES[emote.category] = list
		end
		table.insert(list, emote.name)
	end

	-- joints for both body types
	local R15 = {
		root = "Root", waist = "Waist", neck = "Neck",
		rShoulder = "RightShoulder", lShoulder = "LeftShoulder", rElbow = "RightElbow", lElbow = "LeftElbow",
		rHip = "RightHip", lHip = "LeftHip", rKnee = "RightKnee", lKnee = "LeftKnee",
	}
	local R6 = {
		root = "RootJoint", neck = "Neck",
		rShoulder = "Right Shoulder", lShoulder = "Left Shoulder", rHip = "Right Hip", lHip = "Left Hip",
	}
	local rigCache = setmetatable({}, { __mode = "k" })
	local function rigOf(char)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return nil
		end
		local rig = rigCache[char]
		if rig and rig.ok then
			for _, m in pairs(rig.motors) do
				if not m.Parent then
					rig = nil
					break
				end
			end
		end
		if not rig or not rig.ok then
			local r6 = hum.RigType == Enum.HumanoidRigType.R6
			local names = r6 and R6 or R15
			local byName = {}
			for _, obj in ipairs(char:GetDescendants()) do
				if obj:IsA("Motor6D") then
					byName[obj.Name] = obj
				end
			end
			local motors = {}
			for key, motorName in pairs(names) do
				motors[key] = byName[motorName]
			end
			rig = { motors = motors, r6 = r6, ok = motors.root ~= nil }
			rigCache[char] = rig
		end
		rig.hum = hum
		return rig
	end
	Extra.rigOf = rigOf

	local function hipHeight(char, rig)
		local root = char:FindFirstChild("HumanoidRootPart")
		if rig.r6 or not root then
			return 3
		end
		return root.Size.Y / 2 + rig.hum.HipHeight
	end

	-- playing[char] = { emote, t, weight, stopping, touched }
	local playing = {}
	Extra.emotePlaying = playing

	function Extra.playEmoteOn(char, name, speed)
		local emote = Extra.EMOTE_BY_NAME[name]
		if not char or not emote then
			return
		end
		local cur = playing[char]
		if cur and cur.emote == emote and not cur.stopping then
			cur.speed = speed or cur.speed
			return
		end
		playing[char] = { emote = emote, t = 0, weight = cur and cur.weight * 0.5 or 0, speed = speed or 1, touched = cur and cur.touched or {} }
	end
	function Extra.stopEmoteOn(char)
		local cur = char and playing[char]
		if cur then
			cur.stopping = true
		end
	end
	function Extra.emoteOn(char)
		local cur = char and playing[char]
		return cur and not cur.stopping and cur.emote.name or nil
	end

	RunService.Stepped:Connect(function(_, dt)
		for char, cur in pairs(playing) do
			local rig = char.Parent and rigOf(char)
			if not rig or not rig.ok then
				playing[char] = nil
			else
				cur.t += dt * cur.speed
				if cur.emote.duration and cur.t >= cur.emote.duration then
					cur.stopping = true
				end
				if cur.stopping then
					cur.weight -= dt * 5
				else
					cur.weight = math.min(1, cur.weight + dt * 5)
				end
				if cur.weight <= 0 then
					-- hand the joints back to the normal animations
					for motor in pairs(cur.touched) do
						if motor.Parent then
							motor.Transform = CFrame.identity
						end
					end
					playing[char] = nil
				else
					local ok, pose = pcall(cur.emote.pose, { t = cur.t, h = hipHeight(char, rig), r6 = rig.r6 })
					if ok and type(pose) == "table" then
						for joint, target in pairs(pose) do
							local motor = rig.motors[joint]
							if motor and motor.Parent then
								local rot = motor.C0.Rotation
								local want = rot:Inverse() * target * rot
								motor.Transform = cur.weight >= 1 and want or motor.Transform:Lerp(want, cur.weight)
								cur.touched[motor] = true
							end
						end
					end
				end
			end
		end
	end)

	-- YOUR emotes
	Extra.lastEmote = nil
	function Extra.playEmote(name)
		local char = player.Character
		if not char then
			return
		end
		if not rigOf(char) or not rigOf(char).ok then
			notify("Emotes", "Your character doesn't have the joints for emotes.", 3)
			return
		end
		Extra.lastEmote = name
		Extra.playEmoteOn(char, name, State.EmoteSpeed)
		if Extra.refreshEmoteLabel then
			Extra.refreshEmoteLabel()
		end
	end
	function Extra.stopEmote()
		Extra.stopEmoteOn(player.Character)
		if Extra.refreshEmoteLabel then
			task.defer(Extra.refreshEmoteLabel)
		end
	end
	function Extra.toggleEmote()
		if Extra.emoteOn(player.Character) then
			Extra.stopEmote()
		else
			Extra.playEmote(Extra.lastEmote or "Floss")
		end
	end
	Extra.EMOTE_TABS = { "Goofy", "Dances", "Poses", "Moves" }
	Extra.SHOWN_EMOTES = {}
	for _, cat in ipairs(Extra.EMOTE_TABS) do
		for _, name in ipairs(Extra.EMOTE_CATEGORIES[cat] or {}) do
			table.insert(Extra.SHOWN_EMOTES, name)
		end
	end
	Extra.PARTY_EMOTES = {
		"Random", "Floss", "Robot", "Disco Point", "Hype", "Jumping Jacks", "Air Guitar", "Pony Ride",
		"Head Bang", "Chicken Dance", "Helicopter", "Zombie", "T-Pose", "Worm", "Headspin", "Penguin",
	}
	Extra.WALK_STYLES = { "Normal" }
	for _, name in ipairs(Extra.EMOTE_CATEGORIES.Walk or {}) do
		table.insert(Extra.WALK_STYLES, (string.gsub(name, "^Walk: ", "")))
	end

	function Extra.randomEmote()
		local list = Extra.SHOWN_EMOTES
		local pick = Extra.EMOTE_BY_NAME[list[rng:NextInteger(1, #list)]]
		Extra.playEmote(pick.name)
		notify("Emotes", pick.name .. "!", 1.5)
	end

	-- walk styles: a pose for your arms while you walk
	RunService.Heartbeat:Connect(function()
		local char, hum = player.Character, getHumanoid()
		if not char or not hum then
			return
		end
		local want = State.WalkStyle ~= "Normal" and ("Walk: " .. State.WalkStyle) or nil
		local now = Extra.emoteOn(char)
		local nowWalk = now and string.sub(now, 1, 6) == "Walk: "
		local moving = hum.MoveDirection.Magnitude > 0.1 and not State.Swarm
		if want and moving and (not now or (nowWalk and now ~= want)) then
			Extra.playEmoteOn(char, want, 1)
		elseif nowWalk and (not want or not moving) then
			Extra.stopEmoteOn(char)
		end
	end)

	-- stop full-body emotes when you start walking (if that setting is on)
	RunService.Heartbeat:Connect(function()
		local char, hum = player.Character, getHumanoid()
		local cur = char and playing[char]
		local menuPose = cur and (cur.emote.category == "Hidden" or cur.emote.category == "Walk" or cur.emote.name == "Bee Buzz")
		if cur and not cur.stopping and State.EmoteStopOnMove and not cur.emote.partial and not cur.emote.duration
			and hum and hum.MoveDirection.Magnitude > 0.1 and not menuPose then
			Extra.stopEmote()
		end
		if cur and not menuPose and cur.speed ~= State.EmoteSpeed then
			cur.speed = State.EmoteSpeed
		end
	end)
end

---------------------------------------------------------------------------
-- v8: COSTUMES (wings that really flap)
---------------------------------------------------------------------------
do
	local YELLOW, BLACK = Color3.fromRGB(255, 205, 40), Color3.fromRGB(25, 25, 25)
	local WING = Color3.fromRGB(210, 240, 255)

	-- pieces: { bodyPart (R15, R6), size, offset, color, shape, extra }
	--   shape: "Block", "Ball", "Oval" (stretched ball), "Cyl"
	--   extra.wing = side (1 right, -1 left): the piece flaps around its inner edge
	local COSTUMES = {
		Bee = {
			flapSpeed = 55, flapAmount = 35,
			{ { "UpperTorso", "Torso" }, Vector3.new(2.15, 1.75, 1.15), CFrame.new(0, 0, 0), YELLOW, "Block", { trans = 0.05 } },
			{ { "UpperTorso", "Torso" }, Vector3.new(2.2, 0.32, 1.2), CFrame.new(0, 0.25, 0), BLACK, "Block" },
			{ { "UpperTorso", "Torso" }, Vector3.new(2.2, 0.32, 1.2), CFrame.new(0, -0.45, 0), BLACK, "Block" },
			{ { "LowerTorso", "Torso" }, Vector3.new(1.3, 1.3, 1.6), CFrame.new(0, -0.4, 0.75), YELLOW, "Oval" },
			{ { "LowerTorso", "Torso" }, Vector3.new(1.36, 0.25, 1.66), CFrame.new(0, -0.4, 0.75), BLACK, "Oval" },
			{ { "LowerTorso", "Torso" }, Vector3.new(0.25, 0.25, 0.7), CFrame.new(0, -0.45, 1.65), BLACK, "Oval" },
			{ { "Head", "Head" }, Vector3.new(0.08, 0.9, 0.08), CFrame.new(0.3, 0.9, -0.2) * CFrame.Angles(math.rad(-20), 0, math.rad(-20)), BLACK, "Block" },
			{ { "Head", "Head" }, Vector3.new(0.08, 0.9, 0.08), CFrame.new(-0.3, 0.9, -0.2) * CFrame.Angles(math.rad(-20), 0, math.rad(20)), BLACK, "Block" },
			{ { "Head", "Head" }, Vector3.new(0.25, 0.25, 0.25), CFrame.new(0.45, 1.3, -0.35), BLACK, "Ball" },
			{ { "Head", "Head" }, Vector3.new(0.25, 0.25, 0.25), CFrame.new(-0.45, 1.3, -0.35), BLACK, "Ball" },
			{ { "UpperTorso", "Torso" }, Vector3.new(2.4, 1.5, 0.05), CFrame.new(0.25, 0.45, 0.65), WING, "Oval", { wing = 1, trans = 0.35, mat = "Glass" } },
			{ { "UpperTorso", "Torso" }, Vector3.new(2.4, 1.5, 0.05), CFrame.new(-0.25, 0.45, 0.65), WING, "Oval", { wing = -1, trans = 0.35, mat = "Glass" } },
			{ { "UpperTorso", "Torso" }, Vector3.new(1.6, 1, 0.05), CFrame.new(0.25, -0.2, 0.65), WING, "Oval", { wing = 1, trans = 0.45, mat = "Glass", lag = 0.6 } },
			{ { "UpperTorso", "Torso" }, Vector3.new(1.6, 1, 0.05), CFrame.new(-0.25, -0.2, 0.65), WING, "Oval", { wing = -1, trans = 0.45, mat = "Glass", lag = 0.6 } },
		},
		Butterfly = {
			flapSpeed = 7, flapAmount = 55,
			{ { "UpperTorso", "Torso" }, Vector3.new(3.4, 2.6, 0.05), CFrame.new(0.2, 0.5, 0.65), Color3.fromRGB(255, 140, 40), "Oval", { wing = 1, trans = 0.1, neon = true } },
			{ { "UpperTorso", "Torso" }, Vector3.new(3.4, 2.6, 0.05), CFrame.new(-0.2, 0.5, 0.65), Color3.fromRGB(255, 140, 40), "Oval", { wing = -1, trans = 0.1, neon = true } },
			{ { "UpperTorso", "Torso" }, Vector3.new(2.2, 1.8, 0.05), CFrame.new(0.2, -0.6, 0.66), Color3.fromRGB(120, 60, 255), "Oval", { wing = 1, trans = 0.1, neon = true, lag = 0.3 } },
			{ { "UpperTorso", "Torso" }, Vector3.new(2.2, 1.8, 0.05), CFrame.new(-0.2, -0.6, 0.66), Color3.fromRGB(120, 60, 255), "Oval", { wing = -1, trans = 0.1, neon = true, lag = 0.3 } },
			{ { "Head", "Head" }, Vector3.new(0.06, 1, 0.06), CFrame.new(0.25, 0.95, -0.1) * CFrame.Angles(0, 0, math.rad(-25)), BLACK, "Block" },
			{ { "Head", "Head" }, Vector3.new(0.06, 1, 0.06), CFrame.new(-0.25, 0.95, -0.1) * CFrame.Angles(0, 0, math.rad(25)), BLACK, "Block" },
		},
		Dragon = {
			flapSpeed = 4, flapAmount = 40,
			{ { "UpperTorso", "Torso" }, Vector3.new(5, 3, 0.08), CFrame.new(0.3, 0.6, 0.65), Color3.fromRGB(90, 10, 15), "Oval", { wing = 1, trans = 0.05 } },
			{ { "UpperTorso", "Torso" }, Vector3.new(5, 3, 0.08), CFrame.new(-0.3, 0.6, 0.65), Color3.fromRGB(90, 10, 15), "Oval", { wing = -1, trans = 0.05 } },
			{ { "Head", "Head" }, Vector3.new(0.3, 0.8, 0.3), CFrame.new(0.4, 0.7, 0.1) * CFrame.Angles(math.rad(25), 0, math.rad(-25)), Color3.fromRGB(40, 40, 40), "Block" },
			{ { "Head", "Head" }, Vector3.new(0.3, 0.8, 0.3), CFrame.new(-0.4, 0.7, 0.1) * CFrame.Angles(math.rad(25), 0, math.rad(25)), Color3.fromRGB(40, 40, 40), "Block" },
			{ { "LowerTorso", "Torso" }, Vector3.new(0.5, 0.5, 4), CFrame.new(0, -0.5, 2.3) * CFrame.Angles(math.rad(20), 0, 0), Color3.fromRGB(90, 10, 15), "Oval" },
		},
		Fairy = {
			flapSpeed = 18, flapAmount = 30, sparkle = Color3.fromRGB(255, 170, 240),
			{ { "UpperTorso", "Torso" }, Vector3.new(2.2, 2.6, 0.05), CFrame.new(0.2, 0.6, 0.65) * CFrame.Angles(0, 0, math.rad(-20)), Color3.fromRGB(255, 190, 245), "Oval", { wing = 1, trans = 0.4, neon = true } },
			{ { "UpperTorso", "Torso" }, Vector3.new(2.2, 2.6, 0.05), CFrame.new(-0.2, 0.6, 0.65) * CFrame.Angles(0, 0, math.rad(20)), Color3.fromRGB(255, 190, 245), "Oval", { wing = -1, trans = 0.4, neon = true } },
			{ { "Head", "Head" }, Vector3.new(1.2, 0.12, 1.2), CFrame.new(0, 1.05, 0), Color3.fromRGB(255, 240, 150), "Cyl", { trans = 0.2, neon = true } },
		},
		Bat = {
			flapSpeed = 14, flapAmount = 45,
			{ { "UpperTorso", "Torso" }, Vector3.new(3.2, 1.8, 0.06), CFrame.new(0.25, 0.4, 0.65), Color3.fromRGB(30, 25, 35), "Oval", { wing = 1 } },
			{ { "UpperTorso", "Torso" }, Vector3.new(3.2, 1.8, 0.06), CFrame.new(-0.25, 0.4, 0.65), Color3.fromRGB(30, 25, 35), "Oval", { wing = -1 } },
			{ { "Head", "Head" }, Vector3.new(0.35, 0.6, 0.15), CFrame.new(0.35, 0.75, 0) * CFrame.Angles(0, 0, math.rad(-15)), Color3.fromRGB(30, 25, 35), "Block" },
			{ { "Head", "Head" }, Vector3.new(0.35, 0.6, 0.15), CFrame.new(-0.35, 0.75, 0) * CFrame.Angles(0, 0, math.rad(15)), Color3.fromRGB(30, 25, 35), "Block" },
		},
	}
	Extra.COSTUME_NAMES = { "None", "Bee", "Butterfly", "Dragon", "Fairy", "Bat" }
	Extra.COSTUMES = COSTUMES

	-- worn[char] = { name, pieces = { {part, weld, base, wing, lag} } }
	local worn = {}

	local function takeOff(char)
		local w = worn[char]
		if w then
			for _, piece in ipairs(w.pieces) do
				piece.part:Destroy()
			end
			worn[char] = nil
		end
	end

	local function putOn(char, name)
		takeOff(char)
		local costume = COSTUMES[name]
		if not costume then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local r6 = hum and hum.RigType == Enum.HumanoidRigType.R6
		local entry = { name = name, pieces = {} }
		for _, def in ipairs(costume) do
			local body = char:FindFirstChild(r6 and def[1][2] or def[1][1]) or char:FindFirstChild(def[1][2])
			if body and body:IsA("BasePart") then
				local extra = def[6] or {}
				local shape = def[5]
				local part = create("Part", {
					Name = "ChinsCostume",
					Size = def[2],
					Color = def[4],
					Material = extra.neon and Enum.Material.Neon or (extra.mat == "Glass" and Enum.Material.Glass or Enum.Material.SmoothPlastic),
					Transparency = extra.trans or 0,
					Shape = shape == "Ball" and Enum.PartType.Ball or (shape == "Cyl" and Enum.PartType.Cylinder or Enum.PartType.Block),
					Massless = true,
					Anchored = false,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
					CastShadow = false,
					Parent = fxFolder,
				})
				if shape == "Oval" then
					create("SpecialMesh", { MeshType = Enum.MeshType.Sphere, Parent = part })
				elseif shape == "Cyl" then
					-- cylinders lie along X, stand it up as a flat ring shape
					part.Size = Vector3.new(def[2].Y, def[2].X, def[2].Z)
				end
				local base = def[3]
				if shape == "Cyl" then
					base = base * CFrame.Angles(0, 0, math.pi / 2)
				end
				local weld = create("Weld", { Part0 = body, Part1 = part, C0 = base, Parent = part })
				if extra.wing then
					-- hinge on the inner edge so the wing swings out from your back
					weld.C1 = CFrame.new(-extra.wing * def[2].X / 2, 0, 0)
				end
				table.insert(entry.pieces, { part = part, weld = weld, base = base, wing = extra.wing, lag = extra.lag or 0 })
			end
		end
		if costume.sparkle then
			local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
			if torso then
				local holder = create("Part", {
					Name = "ChinsCostume", Size = Vector3.one * 0.2, Transparency = 1, Massless = true,
					CanCollide = false, CanQuery = false, CanTouch = false, Parent = fxFolder,
				})
				create("Weld", { Part0 = torso, Part1 = holder, C0 = CFrame.new(0, 0, 0.8), Parent = holder })
				create("ParticleEmitter", {
					Texture = "rbxasset://textures/particles/sparkles_main.dds",
					Color = ColorSequence.new(costume.sparkle),
					LightEmission = 1,
					Rate = 18,
					Lifetime = NumberRange.new(0.6, 1.2),
					Speed = NumberRange.new(0.5, 2),
					SpreadAngle = Vector2.new(180, 180),
					Size = NumberSequence.new(0.3, 0),
					Parent = holder,
				})
				table.insert(entry.pieces, { part = holder, weld = nil, base = nil, lag = 0 })
			end
		end
		worn[char] = entry
	end

	function Extra.wearCostume(char, name)
		if not char then
			return
		end
		local cur = worn[char]
		if name == nil or name == "None" or name == "" then
			takeOff(char)
		elseif not cur or cur.name ~= name then
			putOn(char, name)
		end
	end
	function Extra.costumeOn(char)
		return worn[char] and worn[char].name or nil
	end

	-- flap the wings
	RunService.Heartbeat:Connect(function()
		local clock = os.clock()
		local rebuild = {}
		for char, w in pairs(worn) do
			if not char.Parent then
				rebuild[char] = false
			elseif w.pieces[1] and not w.pieces[1].part.Parent then
				rebuild[char] = w.name -- something deleted it: put it back on
			else
				local costume = COSTUMES[w.name]
				local speed = costume.flapSpeed * State.WingSpeed
				-- bees buzz faster while they swarm
				if char == player.Character and State.Swarm then
					speed *= 1.2
				end
				for _, piece in ipairs(w.pieces) do
					if piece.wing and piece.weld then
						local flap = math.sin(clock * speed - piece.lag) * math.rad(costume.flapAmount)
						-- negative yaw on the right wing (positive on the left) sweeps it toward your back
						piece.weld.C0 = piece.base * CFrame.Angles(0, -piece.wing * (math.rad(25) + flap), 0)
					end
				end
			end
		end
		for char, name in pairs(rebuild) do
			takeOff(char)
			if name then
				putOn(char, name)
			end
		end
	end)

	-- what YOU wear: the costume you picked, or the bee while you swarm
	RunService.Heartbeat:Connect(function()
		local char = player.Character
		if not char or not char:FindFirstChild("HumanoidRootPart") then
			return
		end
		local want = State.Costume
		local beeTime = State.Swarm and State.SwarmBee
		if beeTime then
			want = "Bee"
		end
		if (want == "None" and Extra.costumeOn(char)) or (want ~= "None" and Extra.costumeOn(char) ~= want) then
			Extra.wearCostume(char, want)
		end
		-- the buzzing pose while you swarm
		local playingName = Extra.emoteOn(char)
		if beeTime and playingName ~= "Bee Buzz" then
			Extra.playEmoteOn(char, "Bee Buzz", 1)
			Extra.beeEmote = true
		elseif not beeTime and Extra.beeEmote then
			Extra.beeEmote = false
			if playingName == "Bee Buzz" then
				Extra.stopEmoteOn(char)
			end
		end
	end)
end

---------------------------------------------------------------------------
-- v8: SHARED BITS
---------------------------------------------------------------------------
do
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	-- a raycast that skips you and the menu's own effects (but can hit other players)
	function Extra.castFromMouse(range)
		local loc = UserInputService:GetMouseLocation()
		local ray = camera:ViewportPointToRay(loc.X, loc.Y)
		params.FilterDescendantsInstances = { player.Character, fxFolder }
		return workspace:Raycast(ray.Origin, ray.Direction * (range or 1000), params), ray
	end
	function Extra.cast(origin, direction, ignore)
		local list = { player.Character, fxFolder }
		if ignore then
			table.insert(list, ignore)
		end
		params.FilterDescendantsInstances = list
		return workspace:Raycast(origin, direction, params)
	end

	function Extra.grounded(hum)
		local st = hum:GetState()
		return hum.FloorMaterial ~= Enum.Material.Air
			and (st == Enum.HumanoidStateType.Running or st == Enum.HumanoidStateType.RunningNoPhysics
				or st == Enum.HumanoidStateType.Landed)
	end

	function Extra.hudBox(name, position, size, anchor)
		return create("Frame", {
			Name = name,
			AnchorPoint = anchor or Vector2.zero,
			Position = position,
			Size = size,
			BackgroundTransparency = 0.15,
			Visible = false,
			Theme = { BackgroundColor3 = "Bg" },
			Parent = gui,
		}, { corner(8), stroke("Accent", 1, 0.45) })
	end

	-- simple flying bits for fireworks, confetti and paint drops
	local bits = {}
	function Extra.burstBits(pos, opts)
		for _ = 1, opts.count or 20 do
			local dir = Vector3.new(rand(-1, 1), rand(opts.up or -1, 1), rand(-1, 1))
			if dir.Magnitude < 0.05 then
				dir = Vector3.yAxis
			end
			local size = rand(opts.sizeMin or 0.2, opts.sizeMax or 0.5)
			local colors = opts.colors
			local part = fxPart({
				Size = opts.flat and Vector3.new(size, 0.05, size * 0.6) or Vector3.one * size,
				Shape = opts.flat and Enum.PartType.Block or Enum.PartType.Ball,
				Color = colors and colors[rng:NextInteger(1, #colors)] or Color3.fromHSV(rng:NextNumber(), 0.8, 1),
				Material = opts.material or Enum.Material.Neon,
				CFrame = CFrame.new(pos),
			})
			table.insert(bits, {
				part = part,
				vel = dir.Unit * rand(opts.speedMin or 10, opts.speedMax or 30),
				spin = Vector3.new(rand(-8, 8), rand(-8, 8), rand(-8, 8)),
				gravity = opts.gravity or 40,
				drag = opts.drag or 1.2,
				life = rand(opts.lifeMin or 0.8, opts.lifeMax or 1.6),
				t = 0,
			})
		end
		if #bits > 600 then
			for _ = 1, #bits - 600 do
				table.remove(bits, 1).part:Destroy()
			end
		end
	end
	RunService.Heartbeat:Connect(function(dt)
		for i = #bits, 1, -1 do
			local b = bits[i]
			b.t += dt
			b.vel = b.vel * (1 - math.min(dt * b.drag, 0.5)) - Vector3.new(0, b.gravity * dt, 0)
			local cf = b.part.CFrame
			b.part.CFrame = (cf + b.vel * dt) * CFrame.Angles(b.spin.X * dt, b.spin.Y * dt, b.spin.Z * dt)
			local left = b.life - b.t
			if left < 0.4 then
				b.part.Transparency = 1 - left / 0.4
			end
			if b.t >= b.life then
				b.part:Destroy()
				table.remove(bits, i)
			end
		end
	end)

	-- other players, nearest first
	function Extra.othersByDistance(maxDistance)
		local root = getRoot()
		local list = {}
		if not root then
			return list
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			local theirRoot = plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if theirRoot then
				local d = (theirRoot.Position - root.Position).Magnitude
				if not maxDistance or d <= maxDistance then
					table.insert(list, { plr = plr, dist = d, root = theirRoot })
				end
			end
		end
		table.sort(list, function(a, b)
			return a.dist < b.dist
		end)
		return list
	end

	-- weld a see-only-you part onto a body part
	function Extra.attachPart(body, props, offset)
		props.Massless = true
		props.Anchored = false
		props.CanCollide = false
		props.CanQuery = false
		props.CanTouch = false
		props.CastShadow = false
		props.Parent = fxFolder
		local part = create("Part", props)
		create("Weld", { Part0 = body, Part1 = part, C0 = offset, Parent = part })
		return part
	end
end

---------------------------------------------------------------------------
-- v8: MOVEMENT TRICKS
---------------------------------------------------------------------------
do -- BUNNY HOP (fixed): the moment you land you jump again, and you keep (and build) your speed
	local lastHop, hopSpeed, lastLand = 0, 0, 0
	RunService.Heartbeat:Connect(function()
		if not State.BunnyHop or State.Fly or State.Swarm then
			hopSpeed = 0
			return
		end
		local hum, root = getHumanoid(), getRoot()
		if not hum or not root or hum.Health <= 0 or hum.Sit then
			return
		end
		local moving = hum.MoveDirection.Magnitude > 0.1
		if not moving then
			hopSpeed = 0
			return
		end
		local now = os.clock()
		local dir = hum.MoveDirection.Unit
		if Extra.grounded(hum) then
			if now - lastLand > 0.6 then
				hopSpeed = 0 -- you stopped hopping for a bit: start over
			end
			lastLand = now
			if now - lastHop > 0.12 then
				lastHop = now
				-- the game's controls reset Humanoid.Jump every frame, so ask for the jump directly
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
				if State.HopBoost > 0 then
					hopSpeed = math.min(math.max(hopSpeed, hum.WalkSpeed) + State.HopBoost, hum.WalkSpeed + State.HopBoost * 6)
				end
			end
		elseif hopSpeed > 0 then
			-- in the air: keep your speed going where you steer
			local v = root.AssemblyLinearVelocity
			local flat = Vector3.new(v.X, 0, v.Z)
			if flat.Magnitude < hopSpeed then
				root.AssemblyLinearVelocity = dir * hopSpeed + Vector3.new(0, v.Y, 0)
			end
		end
	end)
end

do -- CHARGE JUMP: hold the key on the ground, let go to launch
	local charging, startedAt = false, 0
	local bar = Extra.hudBox("ChinsCharge", UDim2.new(0.5, 0, 1, -150), UDim2.fromOffset(220, 14), Vector2.new(0.5, 0))
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = bar,
	}, { corner(8) })

	local function amount()
		return math.clamp((os.clock() - startedAt) / 1.2, 0.15, 1)
	end
	function Extra.startCharge()
		local hum = getHumanoid()
		if not State.ChargeJump or charging or not hum or not Extra.grounded(hum) then
			return
		end
		charging, startedAt = true, os.clock()
		bar.Visible = true
		Extra.playEmoteOn(player.Character, "Crouch", 1)
	end
	function Extra.releaseCharge()
		if not charging then
			return
		end
		charging = false
		bar.Visible = false
		local char, root = player.Character, getRoot()
		if char and Extra.emoteOn(char) == "Crouch" then
			Extra.stopEmoteOn(char)
		end
		local hum = getHumanoid()
		if not root or not hum then
			return
		end
		local power = State.ChargeJumpPower * amount()
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, power, v.Z) + hum.MoveDirection * power * 0.25
		local feet = root.Position - Vector3.new(0, 3, 0)
		flashAt(feet, T.AccentGlow, 8 * amount() + 3, 0.35)
		Extra.burstBits(feet, { count = 14, up = 0, speedMin = 8, speedMax = 18, gravity = 30, colors = { Color3.fromRGB(200, 190, 170) }, material = Enum.Material.SmoothPlastic })
		if amount() > 0.8 then
			shake(0.25, 0.4)
		end
	end
	RunService.RenderStepped:Connect(function()
		if charging then
			fill.Size = UDim2.fromScale(amount(), 1)
			local root = getRoot()
			if root and rng:NextNumber() < 0.3 then
				flashAt(root.Position - Vector3.new(rand(-1, 1), 2.8, rand(-1, 1)), T.Accent, 1.2, 0.3)
			end
			if not State.ChargeJump then
				Extra.releaseCharge()
			end
		end
	end)
end

do -- FLIPS: a backflip (or a front flip with Shift)
	local lastFlip = 0
	function Extra.doFlip(front)
		local hum, root, char = getHumanoid(), getRoot(), player.Character
		if not State.Flips or not hum or not root or os.clock() - lastFlip < 0.75 or hum.Health <= 0 then
			return
		end
		lastFlip = os.clock()
		if Extra.grounded(hum) then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
		local v = root.AssemblyLinearVelocity
		local look = root.CFrame.LookVector
		root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 0) + 42, v.Z) + (front and look * 12 or -look * 10)
		Extra.playEmoteOn(char, front and "Front Flip" or "Backflip", 1)
	end
end

do -- POWER SLIDE: slide along the ground
	local slideUntil, slideDir, slideSpeed = 0, Vector3.zero, 0
	function Extra.powerSlide()
		local hum, root, char = getHumanoid(), getRoot(), player.Character
		if not State.PowerSlide or not hum or not root or os.clock() < slideUntil + 0.25 then
			return
		end
		if not Extra.grounded(hum) then
			return
		end
		local dir = hum.MoveDirection.Magnitude > 0.1 and hum.MoveDirection.Unit or root.CFrame.LookVector * Vector3.new(1, 0, 1)
		if dir.Magnitude < 0.1 then
			return
		end
		slideDir = dir.Unit
		slideSpeed = math.max(hum.WalkSpeed * 2.4, 40)
		slideUntil = os.clock() + 0.75
		Extra.playEmoteOn(char, "Slide", 1)
	end
	RunService.Heartbeat:Connect(function(dt)
		local left = slideUntil - os.clock()
		if left <= 0 then
			return
		end
		local root = getRoot()
		if not root then
			return
		end
		local speed = slideSpeed * (0.45 + 0.55 * left / 0.75)
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = slideDir * speed + Vector3.new(0, math.min(v.Y, 0), 0)
		if rng:NextNumber() < dt * 30 then
			Extra.burstBits(root.Position - Vector3.new(0, 2.8, 0) - slideDir, {
				count = 2, up = 0.2, speedMin = 3, speedMax = 8, gravity = 20, lifeMin = 0.3, lifeMax = 0.6,
				colors = { Color3.fromRGB(190, 180, 165), Color3.fromRGB(150, 140, 130) }, material = Enum.Material.SmoothPlastic,
			})
		end
	end)
end

do -- WALL RUN: run sideways along walls while you're in the air
	local running, side, normal, startedAt = false, 0, Vector3.zero, 0
	local cooldownUntil = 0
	RunService.Heartbeat:Connect(function()
		local hum, root = getHumanoid(), getRoot()
		if not State.WallRun or not hum or not root or State.Fly or State.Swarm then
			running = false
			return
		end
		local airborne = hum.FloorMaterial == Enum.Material.Air
		if not airborne or hum.MoveDirection.Magnitude < 0.1 then
			if running then
				running = false
			end
			if not airborne then
				cooldownUntil = 0
			end
			return
		end
		local right = root.CFrame.RightVector
		local hit, hitSide
		for _, s in ipairs({ 1, -1 }) do
			local h = Extra.cast(root.Position, right * s * 2.6)
			if h and math.abs(h.Normal.Y) < 0.35 then
				hit, hitSide = h, s
				break
			end
		end
		if not hit or os.clock() < cooldownUntil then
			running = false
			return
		end
		if not running then
			running, side, startedAt = true, hitSide, os.clock()
		end
		normal = hit.Normal
		local along = normal:Cross(Vector3.yAxis)
		if along:Dot(hum.MoveDirection) < 0 then
			along = -along
		end
		local runTime = os.clock() - startedAt
		if runTime > 1.8 then
			running = false
			cooldownUntil = os.clock() + 99 -- wait until you touch the ground again
			return
		end
		local speed = math.max(hum.WalkSpeed * 1.4, 26)
		root.AssemblyLinearVelocity = along * speed + Vector3.new(0, 4 - runTime * 6, 0) - normal * 2
	end)
	UserInputService.JumpRequest:Connect(function()
		if running then
			local root, hum = getRoot(), getHumanoid()
			if root and hum then
				running = false
				cooldownUntil = os.clock() + 0.35
				root.AssemblyLinearVelocity = normal * 38 + Vector3.new(0, 48, 0) + hum.MoveDirection * 10
				flashAt(root.Position - normal * 1.2, T.AccentGlow, 3, 0.3)
			end
		end
	end)
	Extra.isWallRunning = function()
		return running, side
	end
end

do -- AUTO JUMP OBSTACLES: hop over small things in front of you
	local last = 0
	RunService.Heartbeat:Connect(function()
		if not State.AutoJump or State.Fly or State.Swarm then
			return
		end
		local hum, root = getHumanoid(), getRoot()
		if not hum or not root or hum.MoveDirection.Magnitude < 0.1 or not Extra.grounded(hum) or os.clock() - last < 0.45 then
			return
		end
		local dir = hum.MoveDirection.Unit * 3
		local feetY = root.Position.Y - root.Size.Y / 2 - hum.HipHeight
		if hum.RigType == Enum.HumanoidRigType.R6 then
			feetY = root.Position.Y - 3
		end
		local low = Extra.cast(Vector3.new(root.Position.X, feetY + 0.7, root.Position.Z), dir)
		if low and math.abs(low.Normal.Y) < 0.6 then
			local high = Extra.cast(Vector3.new(root.Position.X, feetY + 6, root.Position.Z), dir)
			if not high then
				last = os.clock()
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end)
end

do -- MOONWALK: walk forward while facing backward
	local active = false
	RunService.Heartbeat:Connect(function()
		local hum, root = getHumanoid(), getRoot()
		local want = State.Moonwalk and hum and root and not State.Fly and not State.Swarm and hum.MoveDirection.Magnitude > 0.1
		if want then
			active = true
			hum.AutoRotate = false
			local dir = hum.MoveDirection * Vector3.new(1, 0, 1)
			if dir.Magnitude > 0.05 then
				root.CFrame = CFrame.lookAt(root.Position, root.Position - dir)
			end
		elseif active then
			active = false
			if hum and not State.Spin then
				hum.AutoRotate = true
			end
		end
	end)
end

do -- LANDING SHAKE + CAMERA BOB + SPEED FOV
	local wasAir, lastVy = false, 0
	RunService.Heartbeat:Connect(function()
		local hum, root = getHumanoid(), getRoot()
		if not hum or not root then
			return
		end
		local air = hum.FloorMaterial == Enum.Material.Air
		if State.LandingShake and wasAir and not air and lastVy < -45 and not State.Fly then
			local power = math.clamp(-lastVy / 160, 0.15, 0.8)
			shake(0.3, power)
			flashAt(root.Position - Vector3.new(0, 2.8, 0), Color3.fromRGB(220, 220, 220), 6 * power + 3, 0.35)
		end
		wasAir = air
		lastVy = root.AssemblyLinearVelocity.Y
	end)

	local fovAdded, bobT = 0, 0
	RunService:BindToRenderStep("ChinsCameraFeel", Enum.RenderPriority.Camera.Value + 3, function(dt)
		local hum, root = getHumanoid(), getRoot()
		-- speed FOV: widen the view the faster you go (added on top of your normal FOV)
		local want = 0
		if State.SpeedFOV and root and not State.Freecam then
			local speed = root.AssemblyLinearVelocity.Magnitude
			want = math.clamp((speed - 20) * 0.35, 0, 30)
		end
		local nextAdd = fovAdded + (want - fovAdded) * math.min(dt * 6, 1)
		camera.FieldOfView = math.clamp(camera.FieldOfView - fovAdded + nextAdd, 1, 120)
		fovAdded = nextAdd

		if State.CameraBob and hum and root and not State.Freecam and Extra.grounded(hum) and hum.MoveDirection.Magnitude > 0.1 then
			bobT += dt * (hum.WalkSpeed / 16) * 9
			camera.CFrame = camera.CFrame * CFrame.new(math.cos(bobT / 2) * 0.05, math.abs(math.sin(bobT)) * 0.09, 0)
				* CFrame.Angles(0, 0, math.sin(bobT / 2) * 0.006)
		end
	end)
end

---------------------------------------------------------------------------
-- v8: COMBAT PRACTICE
---------------------------------------------------------------------------
do -- AIM TRAINER: click the targets that pop up around you
	local targets = {}
	local hud = Extra.hudBox("ChinsAimTrainer", UDim2.new(0.5, 0, 0, 70), UDim2.fromOffset(330, 54), Vector2.new(0.5, 0))
	local text = label({
		RichText = true,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = hud,
	})
	local stats = { hits = 0, misses = 0, shots = 0, reaction = 0 }
	function Extra.resetAimTrainer()
		stats.hits, stats.misses, stats.shots, stats.reaction = 0, 0, 0, 0
	end
	local function render()
		local acc = stats.shots > 0 and math.floor(stats.hits / stats.shots * 100 + 0.5) or 0
		local avg = stats.hits > 0 and math.floor(stats.reaction / stats.hits * 1000) or 0
		text.Text = string.format(
			'<font color="%s">AIM TRAINER</font>   HITS <b>%d</b>   MISSED <b>%d</b>\nACCURACY <b>%d%%</b>   AVG <b>%d ms</b>',
			hex(T.Accent), stats.hits, stats.misses, acc, avg)
	end
	local function spawnTarget()
		local root = getRoot()
		if not root then
			return
		end
		local look = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
		if look.Magnitude < 0.1 then
			look = Vector3.new(0, 0, -1)
		end
		local yaw = rand(-55, 55)
		local dir = (CFrame.Angles(0, math.rad(yaw), 0) * look.Unit)
		local pos = root.Position + dir * rand(14, 34) + Vector3.new(0, rand(-1, 9), 0)
		local size = State.AimTargetSize
		local ball = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * size, Color = T.Accent, CFrame = CFrame.new(pos), Transparency = 0.05 })
		local ring = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * size * 0.55, Color = Color3.new(1, 1, 1), CFrame = CFrame.new(pos) })
		ball.Size = Vector3.one * 0.2
		tween(ball, 0.15, { Size = Vector3.one * size })
		table.insert(targets, { ball = ball, ring = ring, pos = pos, born = os.clock(), life = 3, size = size })
	end
	local function removeTarget(i)
		local tg = table.remove(targets, i)
		tg.ball:Destroy()
		tg.ring:Destroy()
	end
	function Extra.clearAimTrainer()
		for i = #targets, 1, -1 do
			removeTarget(i)
		end
	end
	function Extra.aimTrainerClick()
		if not State.AimTrainer then
			return false
		end
		local loc = UserInputService:GetMouseLocation()
		local ray = camera:ViewportPointToRay(loc.X, loc.Y)
		stats.shots += 1
		for i, tg in ipairs(targets) do
			local radius = tg.ball.Size.X / 2
			local toCenter = tg.pos - ray.Origin
			local along = toCenter:Dot(ray.Direction)
			if along > 0 and (toCenter - ray.Direction * along).Magnitude <= radius * 1.1 then
				stats.hits += 1
				stats.reaction += os.clock() - tg.born
				flashAt(tg.pos, Color3.new(1, 1, 1), tg.size * 2.2, 0.25)
				Extra.burstBits(tg.pos, { count = 10, speedMin = 10, speedMax = 22, gravity = 25, colors = { T.Accent, T.AccentGlow } })
				removeTarget(i)
				spawnTarget()
				render()
				return true
			end
		end
		render()
		return true
	end
	RunService.Heartbeat:Connect(function()
		hud.Visible = State.AimTrainer
		if not State.AimTrainer then
			if #targets > 0 then
				Extra.clearAimTrainer()
			end
			return
		end
		while #targets < State.AimTargets do
			spawnTarget()
		end
		local now = os.clock()
		for i = #targets, 1, -1 do
			local tg = targets[i]
			local left = 1 - (now - tg.born) / tg.life
			if left <= 0 then
				stats.misses += 1
				flashAt(tg.pos, Color3.fromRGB(80, 80, 80), tg.size, 0.2)
				removeTarget(i)
				render()
			else
				tg.ring.Size = Vector3.one * tg.size * 0.55 * left
			end
		end
	end)
	render()
end

do -- NEARBY PLAYERS: a list of who's closest to you
	local box = Extra.hudBox("ChinsNearby", UDim2.new(0, 12, 0.5, -70), UDim2.fromOffset(210, 150))
	local text = label({
		RichText = true,
		TextSize = 13,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.new(1, -20, 1, -16),
		Parent = box,
	})
	local timer = 0
	RunService.Heartbeat:Connect(function(dt)
		box.Visible = State.NearbyList
		if not State.NearbyList then
			return
		end
		timer += dt
		if timer < 0.25 then
			return
		end
		timer = 0
		local lines = { '<font color="' .. hex(T.Accent) .. '"><b>NEARBY</b></font>' }
		local list = Extra.othersByDistance()
		for i = 1, math.min(#list, 7) do
			local e = list[i]
			local hum = e.plr.Character and e.plr.Character:FindFirstChildOfClass("Humanoid")
			local hp = hum and math.floor(hum.Health + 0.5) or 0
			local frac = hum and hum.MaxHealth > 0 and hum.Health / hum.MaxHealth or 0
			local color = frac > 0.6 and "#6CFF8A" or (frac > 0.3 and "#FFD84A" or "#FF5A5A")
			local name = Extra.richSafe(e.plr.DisplayName)
			if #name > 14 then
				name = string.sub(name, 1, 13) .. "."
			end
			local mark = e.plr == selectedTarget and ('<font color="' .. hex(T.Accent) .. '">> </font>') or ""
			table.insert(lines, string.format('%s%s  <font color="%s">%dm</font>  <font color="%s">%d hp</font>',
				mark, name, hex(T.SubText), math.floor(e.dist), color, hp))
		end
		if #list == 0 then
			table.insert(lines, '<font color="' .. hex(T.Dim) .. '">nobody else here</font>')
		end
		text.Text = table.concat(lines, "\n")
		box.Size = UDim2.fromOffset(220, 22 + #lines * 17)
	end)
end

do -- DAMAGE DIRECTION: when you get hurt, a red mark points at the closest player
	local lastHealth
	local function showMark(worldPos)
		local root = getRoot()
		if not root then
			return
		end
		local camCF = camera.CFrame
		local rel = camCF:PointToObjectSpace(worldPos)
		local angle = math.atan2(rel.X, -rel.Z) -- 0 = in front of you
		local holder = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(260, 260),
			BackgroundTransparency = 1,
			Rotation = math.deg(angle),
			Parent = gui,
		})
		local bar = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(70, 7),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromRGB(255, 40, 40),
			Parent = holder,
		}, { corner(4) })
		tween(bar, 1.3, { BackgroundTransparency = 1 })
		task.delay(1.35, function()
			holder:Destroy()
		end)
	end
	RunService.Heartbeat:Connect(function()
		local hum = getHumanoid()
		if not hum then
			lastHealth = nil
			return
		end
		local h = hum.Health
		if State.DamageDirection and lastHealth and h < lastHealth - 0.5 and h > 0 then
			local nearest = Extra.othersByDistance(120)[1]
			if nearest then
				showMark(nearest.root.Position)
			end
		end
		lastHealth = h
	end)
end

---------------------------------------------------------------------------
-- v8: VISUALS
---------------------------------------------------------------------------
do -- BIG HEADS: other players get giant heads (only you see it)
	local changed = {} -- [head] = { size, collide }
	local function restore(head)
		local orig = changed[head]
		if orig and head.Parent then
			head.Size = orig.size
			head.CanCollide = orig.collide
		end
		changed[head] = nil
	end
	function Extra.restoreHeads()
		for head in pairs(changed) do
			restore(head)
		end
	end
	local timer = 0
	RunService.Heartbeat:Connect(function(dt)
		timer += dt
		if timer < 0.3 then
			return
		end
		timer = 0
		for head in pairs(changed) do
			if not head.Parent then
				changed[head] = nil
			end
		end
		if not State.BigHeads then
			if next(changed) then
				Extra.restoreHeads()
			end
			return
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			local head = plr ~= player and plr.Character and plr.Character:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				if not changed[head] then
					changed[head] = { size = head.Size, collide = head.CanCollide }
				end
				local want = changed[head].size * State.BigHeadSize
				if (head.Size - want).Magnitude > 0.01 then
					head.Size = want
					head.CanCollide = false
				end
			end
		end
	end)
end

do -- SPEED LINES: streaks on the edge of your screen when you go fast
	local holder = create("Frame", { Name = "ChinsSpeedLines", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui })
	local acc = 0
	RunService.RenderStepped:Connect(function(dt)
		local root = getRoot()
		if not State.SpeedLines or not root then
			return
		end
		local speed = root.AssemblyLinearVelocity.Magnitude
		if speed < 38 then
			return
		end
		acc += dt * math.clamp((speed - 38) * 1.2, 0, 70)
		while acc >= 1 do
			acc -= 1
			local angle = rand(0, math.pi * 2)
			local r0 = rand(0.32, 0.42)
			local line = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5 + math.cos(angle) * r0, 0.5 + math.sin(angle) * r0 * 1.4),
				Size = UDim2.fromOffset(math.floor(rand(60, 140)), 2),
				Rotation = math.deg(angle),
				BorderSizePixel = 0,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = rand(0.35, 0.6),
				Parent = holder,
			})
			local r1 = r0 + 0.25
			tween(line, 0.3, {
				Position = UDim2.fromScale(0.5 + math.cos(angle) * r1, 0.5 + math.sin(angle) * r1 * 1.4),
				BackgroundTransparency = 1,
			}).Completed:Connect(function()
				line:Destroy()
			end)
		end
	end)
end

do -- AFTERIMAGES: see-through copies of you trail behind
	local timer = 0
	RunService.Heartbeat:Connect(function(dt)
		local char, root = player.Character, getRoot()
		if not State.Afterimages or not char or not root then
			return
		end
		timer += dt
		if timer < 0.07 or root.AssemblyLinearVelocity.Magnitude < 8 then
			return
		end
		timer = 0
		local color = State.AfterimageRainbow and Color3.fromHSV(os.clock() * 0.4 % 1, 0.8, 1) or T.Accent
		for _, part in ipairs(char:GetChildren()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
				local ghost
				if part:IsA("MeshPart") then
					local ok, copy = pcall(function()
						local was = part.Archivable
						part.Archivable = true
						local c = part:Clone()
						part.Archivable = was
						return c
					end)
					if ok and copy then
						copy:ClearAllChildren()
						ghost = copy
					end
				end
				if not ghost then
					ghost = Instance.new("Part")
					ghost.Size = part.Size
				end
				ghost.Anchored = true
				ghost.CanCollide = false
				ghost.CanQuery = false
				ghost.CanTouch = false
				ghost.CastShadow = false
				ghost.Massless = true
				ghost.Material = Enum.Material.Neon
				ghost.Color = color
				ghost.Transparency = 0.55
				ghost.CFrame = part.CFrame
				ghost.Name = "ChinsAfterimage"
				if ghost:IsA("MeshPart") then
					pcall(function()
						ghost.TextureID = ""
					end)
				end
				ghost.Parent = fxFolder
				tween(ghost, 0.45, { Transparency = 1 }).Completed:Connect(function()
					ghost:Destroy()
				end)
			end
		end
	end)
end

---------------------------------------------------------------------------
-- v8: TOYS (all only you see)
---------------------------------------------------------------------------
do -- PAINTBALL GUN
	local splats = {}
	local shots = {}
	local PAINT = {
		Red = Color3.fromRGB(235, 40, 50), Blue = Color3.fromRGB(40, 120, 255), Green = Color3.fromRGB(60, 220, 90),
		Yellow = Color3.fromRGB(255, 220, 40), Pink = Color3.fromRGB(255, 100, 200), Purple = Color3.fromRGB(150, 70, 255),
		Orange = Color3.fromRGB(255, 140, 30),
	}
	Extra.PAINT_COLORS = { "Rainbow", "Menu Color", "Red", "Blue", "Green", "Yellow", "Pink", "Purple", "Orange" }
	local function paintColor()
		local c = State.PaintColor
		if c == "Rainbow" then
			return Color3.fromHSV(rng:NextNumber(), 0.85, 1)
		elseif c == "Menu Color" then
			return T.Accent
		end
		return PAINT[c] or T.Accent
	end
	local function addSplat(pos, normal, color, size)
		local perp = normal:Cross(Vector3.yAxis)
		if perp.Magnitude < 0.1 then
			perp = normal:Cross(Vector3.xAxis)
		end
		local cf = CFrame.fromMatrix(pos + normal * 0.03, normal, perp.Unit) * CFrame.Angles(rand(0, math.pi * 2), 0, 0)
		local splat = fxPart({
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.05, size, size),
			CFrame = cf,
			Color = color,
			Material = Enum.Material.SmoothPlastic,
		})
		table.insert(splats, splat)
		if #splats > 250 then
			table.remove(splats, 1):Destroy()
		end
	end
	function Extra.clearPaint()
		for _, s in ipairs(splats) do
			s:Destroy()
		end
		table.clear(splats)
	end
	function Extra.shootPaint()
		local head = player.Character and player.Character:FindFirstChild("Head")
		if not head then
			return
		end
		local target = mouseHit(600)
		local from = head.Position
		local dir = (target - from)
		if dir.Magnitude < 0.1 then
			return
		end
		local color = paintColor()
		local ball = fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.6, Color = color, CFrame = CFrame.new(from) })
		table.insert(shots, { part = ball, pos = from, vel = dir.Unit * 170, color = color, t = 0 })
	end
	RunService.Heartbeat:Connect(function(dt)
		for i = #shots, 1, -1 do
			local s = shots[i]
			s.t += dt
			s.vel -= Vector3.new(0, 30 * dt, 0)
			local step = s.vel * dt
			local hit = Extra.cast(s.pos, step)
			if hit then
				s.part:Destroy()
				table.remove(shots, i)
				local size = rand(1.6, 3.2)
				addSplat(hit.Position, hit.Normal, s.color, size)
				for _ = 1, 4 do
					local off = Vector3.new(rand(-1, 1), rand(-1, 1), rand(-1, 1)) * size * 0.9
					off -= hit.Normal * off:Dot(hit.Normal)
					addSplat(hit.Position + off, hit.Normal, s.color, rand(0.3, 0.8))
				end
				Extra.burstBits(hit.Position + hit.Normal * 0.2, { count = 6, speedMin = 6, speedMax = 14, gravity = 50, colors = { s.color }, sizeMin = 0.15, sizeMax = 0.3 })
			elseif s.t > 3 then
				s.part:Destroy()
				table.remove(shots, i)
			else
				s.pos += step
				s.part.CFrame = CFrame.new(s.pos)
			end
		end
	end)
end

do -- BUBBLE BLOWER: hold click to blow bubbles
	local bubbles = {}
	local timer = 0
	RunService.Heartbeat:Connect(function(dt)
		if State.Bubbles and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
			and not UserInputService:GetFocusedTextBox() and not Extra.mouseOverMenu() then
			timer += dt
			local head = player.Character and player.Character:FindFirstChild("Head")
			if head and timer > 0.07 then
				timer = 0
				local size = rand(0.6, 1.8)
				local look = camera.CFrame.LookVector
				local b = fxPart({
					Shape = Enum.PartType.Ball,
					Size = Vector3.one * size,
					Material = Enum.Material.ForceField,
					Color = Color3.fromHSV(rng:NextNumber(), 0.35, 1),
					Transparency = 0.1,
					CFrame = CFrame.new(head.Position + look * 1.5),
				})
				table.insert(bubbles, {
					part = b, pos = head.Position + look * 1.5, t = 0, life = rand(2.5, 5),
					vel = look * rand(6, 14) + Vector3.new(rand(-2, 2), rand(1, 4), rand(-2, 2)), seed = rand(0, 10),
				})
				if #bubbles > 120 then
					table.remove(bubbles, 1).part:Destroy()
				end
			end
		end
		for i = #bubbles, 1, -1 do
			local b = bubbles[i]
			b.t += dt
			b.vel = b.vel * (1 - math.min(dt * 1.3, 0.5)) + Vector3.new(0, 1.2 * dt, 0)
			b.pos += b.vel * dt + Vector3.new(math.sin(b.t * 3 + b.seed) * 0.02, 0, math.cos(b.t * 2.5 + b.seed) * 0.02)
			b.part.CFrame = CFrame.new(b.pos)
			if b.t >= b.life then
				flashAt(b.pos, Color3.new(1, 1, 1), b.part.Size.X * 1.6, 0.15)
				b.part:Destroy()
				table.remove(bubbles, i)
			end
		end
	end)
end

do -- LASER EYES: hold click
	local beams = {}
	local scorch = {}
	local sparkTimer, scorchTimer = 0, 0
	local function beam(i)
		if not beams[i] or not beams[i].Parent then
			beams[i] = fxPart({ Size = Vector3.new(0.18, 0.18, 1), Color = T.Accent })
			create("PointLight", { Range = 6, Brightness = 3, Color = T.Accent, Parent = beams[i] })
		end
		return beams[i]
	end
	local function hide()
		for _, b in ipairs(beams) do
			b:Destroy()
		end
		table.clear(beams)
	end
	RunService.RenderStepped:Connect(function(dt)
		local head = player.Character and player.Character:FindFirstChild("Head")
		local firing = State.LaserEyes and head and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
			and not UserInputService:GetFocusedTextBox() and not Extra.mouseOverMenu()
		if not firing then
			if #beams > 0 then
				hide()
			end
			return
		end
		local hit = Extra.castFromMouse(500)
		local target = hit and hit.Position or mouseHit(500)
		local pulse = 0.14 + math.sin(os.clock() * 40) * 0.04
		for i, side in ipairs({ -0.22, 0.22 }) do
			local eye = (head.CFrame * CFrame.new(side, 0.15, -0.55)).Position
			local len = (target - eye).Magnitude
			local b = beam(i)
			b.Color = T.Accent
			b.Size = Vector3.new(pulse, pulse, len)
			b.CFrame = CFrame.lookAt(eye, target) * CFrame.new(0, 0, -len / 2)
		end
		sparkTimer += dt
		if sparkTimer > 0.04 then
			sparkTimer = 0
			flashAt(target, T.AccentGlow, rand(1.5, 3), 0.15)
			Extra.burstBits(target, { count = 2, speedMin = 8, speedMax = 20, gravity = 60, lifeMin = 0.2, lifeMax = 0.5, colors = { T.AccentGlow, Color3.fromRGB(255, 220, 120) }, sizeMin = 0.1, sizeMax = 0.2 })
		end
		scorchTimer += dt
		if hit and scorchTimer > 0.06 then
			scorchTimer = 0
			local n = hit.Normal
			local perp = n:Cross(Vector3.yAxis)
			if perp.Magnitude < 0.1 then
				perp = n:Cross(Vector3.xAxis)
			end
			local mark = fxPart({
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.04, 0.9, 0.9),
				CFrame = CFrame.fromMatrix(hit.Position + n * 0.02, n, perp.Unit),
				Color = Color3.fromRGB(25, 20, 20),
				Material = Enum.Material.SmoothPlastic,
				Transparency = 0.2,
			})
			table.insert(scorch, mark)
			tween(mark, 6, { Transparency = 1 }).Completed:Connect(function()
				mark:Destroy()
				local idx = table.find(scorch, mark)
				if idx then
					table.remove(scorch, idx)
				end
			end)
		end
	end)
end

do -- FIREWORKS + CONFETTI
	function Extra.fireworks(count)
		local root = getRoot()
		if not root then
			return
		end
		local base = root.Position
		for i = 1, count or 10 do
			task.delay((i - 1) * rand(0.15, 0.35), function()
				local start = base + Vector3.new(rand(-18, 18), -2, rand(-18, 18))
				local apex = start + Vector3.new(rand(-4, 4), rand(35, 60), rand(-4, 4))
				local color = Color3.fromHSV(rng:NextNumber(), 0.75, 1)
				local rocket = fxPart({ Size = Vector3.new(0.4, 1.2, 0.4), Color = color, CFrame = CFrame.new(start) })
				local a0 = create("Attachment", { Position = Vector3.new(0, -0.5, 0), Parent = rocket })
				local a1 = create("Attachment", { Position = Vector3.new(0, 0.5, 0), Parent = rocket })
				create("Trail", {
					Attachment0 = a0, Attachment1 = a1, Lifetime = 0.5, LightEmission = 1,
					Color = ColorSequence.new(color), Transparency = NumberSequence.new(0, 1), Parent = rocket,
				})
				local fly = rand(0.9, 1.3)
				tween(rocket, fly, { CFrame = CFrame.new(apex) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out).Completed:Connect(function()
					rocket:Destroy()
					flashAt(apex, color, 14, 0.5)
					local colors = { color, Color3.new(1, 1, 1), Color3.fromHSV(rng:NextNumber(), 0.7, 1) }
					Extra.burstBits(apex, { count = 36, speedMin = 22, speedMax = 34, gravity = 12, drag = 1.6, lifeMin = 1.2, lifeMax = 2, colors = colors, sizeMin = 0.3, sizeMax = 0.55 })
				end)
			end)
		end
	end
	function Extra.confetti()
		local root = getRoot()
		if not root then
			return
		end
		Extra.burstBits(root.Position + Vector3.new(0, 2, 0), {
			count = 90, up = 0.4, speedMin = 18, speedMax = 40, gravity = 18, drag = 2.2, lifeMin = 2, lifeMax = 3.5,
			flat = true, material = Enum.Material.SmoothPlastic, sizeMin = 0.35, sizeMax = 0.6,
		})
		flashAt(root.Position, T.AccentGlow, 7, 0.3)
	end
end

do -- RAINBOW ROAD: colored tiles under your feet
	local lastPos
	local hue = 0
	RunService.Heartbeat:Connect(function()
		local hum, root = getHumanoid(), getRoot()
		if not State.RainbowRoad or not hum or not root then
			lastPos = nil
			return
		end
		local feet = root.Position - Vector3.new(0, (hum.RigType == Enum.HumanoidRigType.R6 and 3 or (root.Size.Y / 2 + hum.HipHeight)) + 0.05, 0)
		if not lastPos then
			lastPos = feet
			return
		end
		local d = feet - lastPos
		if d.Magnitude < 1.6 then
			return
		end
		local flat = d * Vector3.new(1, 0, 1)
		if flat.Magnitude < 0.1 then
			lastPos = feet
			return
		end
		hue = (hue + 0.035) % 1
		local tile = fxPart({
			Size = Vector3.new(3.4, 0.15, math.max(d.Magnitude, 1.7)),
			CFrame = CFrame.lookAt(lastPos:Lerp(feet, 0.5), lastPos:Lerp(feet, 0.5) + flat),
			Color = Color3.fromHSV(hue, 0.8, 1),
			Transparency = 0.15,
		})
		lastPos = feet
		task.delay(3, function()
			tween(tile, 1.2, { Transparency = 1 }).Completed:Connect(function()
				tile:Destroy()
			end)
		end)
	end)
end

do -- GLOW SWORD: a glowing blade in your hand, click to swing
	local parts = {}
	local onChar
	local function remove()
		for _, p in ipairs(parts) do
			p:Destroy()
		end
		table.clear(parts)
		onChar = nil
	end
	function Extra.swingSword()
		if State.GlowSword and player.Character then
			Extra.playEmoteOn(player.Character, "Sword Swing", 1)
		end
	end
	RunService.Heartbeat:Connect(function()
		local char = player.Character
		if not State.GlowSword or not char then
			if #parts > 0 then
				remove()
			end
			return
		end
		if onChar == char and parts[1] and parts[1].Parent then
			parts[1].Color = T.Accent
			return
		end
		remove()
		local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
		if not hand then
			return
		end
		local r6 = hand.Name == "Right Arm"
		local grip = r6 and CFrame.new(0, -1, -0.1) or CFrame.new(0, -0.15, -0.1)
		local blade = Extra.attachPart(hand, { Name = "ChinsSword", Size = Vector3.new(0.22, 0.22, 4.2), Color = T.Accent, Material = Enum.Material.Neon }, grip * CFrame.new(0, 0, -2.5))
		local hilt = Extra.attachPart(hand, { Name = "ChinsSword", Size = Vector3.new(0.3, 0.3, 0.9), Color = Color3.fromRGB(35, 35, 40), Material = Enum.Material.Metal }, grip * CFrame.new(0, 0, -0.1))
		local guard = Extra.attachPart(hand, { Name = "ChinsSword", Size = Vector3.new(1, 0.2, 0.2), Color = Color3.fromRGB(70, 70, 80), Material = Enum.Material.Metal }, grip * CFrame.new(0, 0, -0.5))
		create("PointLight", { Range = 8, Brightness = 2, Color = T.Accent, Parent = blade })
		local a0 = create("Attachment", { Position = Vector3.new(0, 0, 1.9), Parent = blade })
		local a1 = create("Attachment", { Position = Vector3.new(0, 0, -2.1), Parent = blade })
		create("Trail", {
			Attachment0 = a0, Attachment1 = a1, Lifetime = 0.18, LightEmission = 1, FaceCamera = true,
			Color = ColorSequence.new(T.AccentGlow), Transparency = NumberSequence.new(0.3, 1), Parent = blade,
		})
		parts = { blade, hilt, guard }
		onChar = char
	end)
end

do -- BOUNCY BALLS: real (but only-you) balls you can kick around
	local balls = {}
	function Extra.spawnBalls(n)
		local root = getRoot()
		if not root then
			return
		end
		for _ = 1, n or 5 do
			local size = rand(1.8, 3.2)
			local ball = create("Part", {
				Name = "ChinsBall",
				Shape = Enum.PartType.Ball,
				Size = Vector3.one * size,
				Color = Color3.fromHSV(rng:NextNumber(), 0.75, 1),
				Material = Enum.Material.SmoothPlastic,
				CustomPhysicalProperties = PhysicalProperties.new(0.25, 0.3, 0.9, 1, 100),
				CFrame = root.CFrame * CFrame.new(rand(-6, 6), rand(3, 7), rand(-12, -5)),
				CanQuery = false,
				Parent = fxFolder,
			})
			table.insert(balls, ball)
		end
		while #balls > 25 do
			table.remove(balls, 1):Destroy()
		end
	end
	function Extra.clearBalls()
		for _, b in ipairs(balls) do
			b:Destroy()
		end
		table.clear(balls)
	end
	RunService.Heartbeat:Connect(function()
		local root, hum = getRoot(), getHumanoid()
		for i = #balls, 1, -1 do
			local b = balls[i]
			if not b.Parent then
				table.remove(balls, i)
			elseif root and hum then
				local offset = b.Position - root.Position
				local reach = b.Size.X / 2 + 2.2
				if offset.Magnitude < reach and hum.MoveDirection.Magnitude > 0.1 then
					local kick = (offset * Vector3.new(1, 0, 1))
					if kick.Magnitude > 0.1 then
						b.AssemblyLinearVelocity = kick.Unit * (hum.WalkSpeed * 2.5 + 20) + Vector3.new(0, 22, 0)
					end
				end
			end
		end
	end)
end

---------------------------------------------------------------------------
-- v8: PICKING PLAYERS + PLAYER FUN
---------------------------------------------------------------------------
do
	local function pick(plr)
		if not plr then
			return
		end
		if Extra.setTarget then
			Extra.setTarget(plr)
		end
		local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if root then
			flashAt(root.Position, T.AccentGlow, 7, 0.35)
		end
		notify("Target", "Selected " .. plr.DisplayName .. " (@" .. plr.Name .. ")", 2)
	end
	Extra.pickTarget = pick

	-- middle click a player (or near them on your screen) to select them
	function Extra.pickUnderMouse()
		local hit = Extra.castFromMouse(1500)
		if hit then
			local model = hit.Instance:FindFirstAncestorOfClass("Model")
			while model do
				local plr = Players:GetPlayerFromCharacter(model)
				if plr and plr ~= player then
					pick(plr)
					return true
				end
				model = model:FindFirstAncestorOfClass("Model")
			end
		end
		local loc = UserInputService:GetMouseLocation()
		local best, bestDist = nil, 90
		for _, plr in ipairs(Players:GetPlayers()) do
			local root = plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local screen, onScreen = camera:WorldToViewportPoint(root.Position)
				if onScreen then
					local d = (Vector2.new(screen.X, screen.Y) - loc).Magnitude
					if d < bestDist then
						best, bestDist = plr, d
					end
				end
			end
		end
		if best then
			pick(best)
			return true
		end
		return false
	end

	function Extra.selectNearest()
		local nearest = Extra.othersByDistance()[1]
		if nearest then
			pick(nearest.plr)
		else
			notify("Target", "Nobody else is here.", 2)
		end
	end

	function Extra.cycleTarget(step)
		local list = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				table.insert(list, plr)
			end
		end
		if #list == 0 then
			notify("Target", "Nobody else is here.", 2)
			return
		end
		table.sort(list, function(a, b)
			return string.lower(a.DisplayName) < string.lower(b.DisplayName)
		end)
		local i = selectedTarget and table.find(list, selectedTarget) or 0
		i = ((i - 1 + step) % #list) + 1
		pick(list[i])
	end

	function Extra.flingNearest()
		local nearest = Extra.othersByDistance(150)[1]
		if not nearest then
			notify("Fling", "Nobody within 150 studs.", 2)
			return
		end
		task.spawn(flingPlayer, nearest.plr)
	end
end

do -- COPY THEIR MOVES: play the same animations your target is playing
	local copied = {} -- [animationId] = track
	local timer = 0
	local function stopAll()
		for id, track in pairs(copied) do
			pcall(track.Stop, track, 0.2)
			copied[id] = nil
		end
	end
	Extra.stopCopyMoves = stopAll
	RunService.Heartbeat:Connect(function(dt)
		if not State.CopyMoves then
			if next(copied) then
				stopAll()
			end
			return
		end
		timer += dt
		if timer < 0.2 then
			return
		end
		timer = 0
		local target = selectedTarget
		local theirHum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
		local theirAnimator = theirHum and theirHum:FindFirstChildOfClass("Animator")
		local myHum = getHumanoid()
		local myAnimator = myHum and myHum:FindFirstChildOfClass("Animator")
		if not theirAnimator or not myAnimator then
			stopAll()
			return
		end
		local seen = {}
		for _, theirs in ipairs(theirAnimator:GetPlayingAnimationTracks()) do
			local anim = theirs.Animation
			local id = anim and anim.AnimationId
			if id and id ~= "" then
				seen[id] = true
				local mine = copied[id]
				if mine and mine.Animation == nil then
					copied[id] = nil
					mine = nil
				end
				if not mine then
					local ok, track = pcall(function()
						local a = Instance.new("Animation")
						a.AnimationId = id
						return myAnimator:LoadAnimation(a)
					end)
					if ok and track then
						track.Priority = Enum.AnimationPriority.Action
						track.Looped = theirs.Looped
						pcall(track.Play, track, 0.15, math.max(theirs.WeightTarget, 0.01), theirs.Speed)
						copied[id] = track
						mine = track
					end
				end
				if mine then
					if not mine.IsPlaying then
						pcall(mine.Play, mine, 0.15, math.max(theirs.WeightTarget, 0.01), theirs.Speed)
					end
					if math.abs(mine.Speed - theirs.Speed) > 0.05 then
						mine:AdjustSpeed(theirs.Speed)
					end
					if theirs.Length > 0 and math.abs(mine.TimePosition - theirs.TimePosition) > 0.35 then
						pcall(function()
							mine.TimePosition = theirs.TimePosition
						end)
					end
				end
			end
		end
		for id, track in pairs(copied) do
			if not seen[id] then
				pcall(track.Stop, track, 0.2)
				copied[id] = nil
			end
		end
	end)
end

do -- MIRROR WALK: walk the way your target walks (or the opposite way)
	local lastJump = 0
	RunService.Stepped:Connect(function()
		if not State.MirrorWalk then
			return
		end
		local target = selectedTarget
		local theirRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		local hum = getHumanoid()
		if not theirRoot or not hum then
			return
		end
		local v = theirRoot.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		if flat.Magnitude > 2 then
			local dir = flat.Unit
			if State.MirrorStyle == "Opposite Way" then
				dir = -dir
			end
			hum:Move(dir, false)
		end
		if v.Y > 12 and Extra.grounded(hum) and os.clock() - lastJump > 0.4 then
			lastJump = os.clock()
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end)
end

do -- EMOTES + COSTUMES ON OTHER PLAYERS (only you see them)
	Extra.targetCostumes = {}
	local party = {} -- [char] = true
	local function pickFor(plr, choice)
		if choice == "Random" then
			local list = Extra.SHOWN_EMOTES
			return list[(plr.UserId % #list) + 1]
		end
		return choice
	end
	function Extra.emoteTarget(choice)
		local target = selectedTarget
		local char = target and target.Character
		if not char then
			notify("Emotes", "Pick a player first (Players tab, or middle click them).", 3)
			return
		end
		local name = pickFor(target, choice)
		if choice == "Random" then
			name = Extra.SHOWN_EMOTES[rng:NextInteger(1, #Extra.SHOWN_EMOTES)]
		end
		Extra.playEmoteOn(char, name, State.EmoteSpeed)
		notify("Emotes", target.DisplayName .. " is doing " .. name .. " (only you see it)", 2.5)
	end
	function Extra.stopTargetEmote()
		local char = selectedTarget and selectedTarget.Character
		if char then
			Extra.stopEmoteOn(char)
		end
	end
	function Extra.everyoneEmote(choice)
		local n = 0
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				Extra.playEmoteOn(plr.Character, pickFor(plr, choice), State.EmoteSpeed)
				n += 1
			end
		end
		notify("Emotes", n .. " players are dancing (only you see it)", 2.5)
	end
	function Extra.stopEveryoneEmote()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				Extra.stopEmoteOn(plr.Character)
			end
		end
		table.clear(party)
	end
	function Extra.dressTarget(name)
		local target = selectedTarget
		if not target then
			if name ~= "None" then
				notify("Costumes", "Pick a player first.", 2)
			end
			return
		end
		if name == "None" then
			Extra.targetCostumes[target] = nil
			if target.Character then
				Extra.wearCostume(target.Character, "None")
			end
		else
			Extra.targetCostumes[target] = name
			notify("Costumes", target.DisplayName .. " is now a " .. name .. " (only you see it)", 2.5)
		end
	end
	local timer = 0
	RunService.Heartbeat:Connect(function(dt)
		timer += dt
		if timer < 0.4 then
			return
		end
		timer = 0
		for plr, name in pairs(Extra.targetCostumes) do
			if plr.Parent ~= Players then
				Extra.targetCostumes[plr] = nil
			elseif plr.Character then
				Extra.wearCostume(plr.Character, name)
			end
		end
		if State.DanceParty then
			for _, plr in ipairs(Players:GetPlayers()) do
				local char = plr ~= player and plr.Character
				if char and not Extra.emoteOn(char) then
					Extra.playEmoteOn(char, pickFor(plr, State.PartyEmote), State.EmoteSpeed)
					party[char] = true
				end
			end
		elseif next(party) then
			for char in pairs(party) do
				if char.Parent then
					Extra.stopEmoteOn(char)
				end
			end
			table.clear(party)
		end
	end)
end

do -- FREEZE (for you): stop a player, or everyone, in place on your screen
	local frozen = {} -- [plr] = { clone, char }
	local function hideReal(char, hidden)
		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("BasePart") or obj:IsA("Decal") then
				obj.LocalTransparencyModifier = hidden and 1 or 0
			end
		end
	end
	local function freeze(plr)
		local char = plr.Character
		if not char or frozen[plr] then
			return
		end
		local ok, clone = pcall(function()
			local was = char.Archivable
			char.Archivable = true
			local c = char:Clone()
			char.Archivable = was
			return c
		end)
		if not ok or not clone then
			return
		end
		for _, obj in ipairs(clone:GetDescendants()) do
			if obj:IsA("BaseScript") or obj:IsA("Sound") or obj:IsA("ForceField") then
				obj:Destroy()
			elseif obj:IsA("BasePart") then
				obj.Anchored = true
				obj.CanCollide = false
				obj.CanQuery = false
				obj.CanTouch = false
			elseif obj:IsA("Humanoid") then
				obj.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
		clone.Name = "ChinsFrozen"
		clone.Parent = fxFolder
		frozen[plr] = { clone = clone, char = char }
	end
	local function unfreeze(plr)
		local f = frozen[plr]
		if f then
			f.clone:Destroy()
			if f.char.Parent then
				hideReal(f.char, false)
			end
			frozen[plr] = nil
		end
	end
	function Extra.freezeTarget()
		local target = selectedTarget
		if not target then
			notify("Freeze", "Pick a player first.", 2)
			return
		end
		if frozen[target] then
			unfreeze(target)
			notify("Freeze", target.DisplayName .. " is moving again.", 2)
		else
			freeze(target)
			notify("Freeze", target.DisplayName .. " is frozen (only for you). Press again to unfreeze.", 3)
		end
	end
	function Extra.unfreezeAll()
		for plr in pairs(frozen) do
			unfreeze(plr)
		end
	end
	local tint
	RunService.RenderStepped:Connect(function()
		if State.FreezeTime then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= player and not frozen[plr] then
					freeze(plr)
				end
			end
			if not tint then
				tint = create("ColorCorrectionEffect", { Name = "ChinsTimeStop", Saturation = -0.75, Contrast = 0.15, TintColor = Color3.fromRGB(210, 225, 255), Parent = game:GetService("Lighting") })
			end
		elseif tint then
			tint:Destroy()
			tint = nil
			Extra.unfreezeAll()
		end
		for plr, f in pairs(frozen) do
			if plr.Parent ~= Players or plr.Character ~= f.char then
				unfreeze(plr) -- they left or respawned
			else
				hideReal(f.char, true)
			end
		end
	end)
end

---------------------------------------------------------------------------
-- v8: BUILDER TOOLS (handy when you're making your game)
---------------------------------------------------------------------------
do -- PART INSPECTOR: point at a part to see what it is
	local box = Extra.hudBox("ChinsInspector", UDim2.fromOffset(0, 0), UDim2.fromOffset(300, 130))
	local text = label({
		RichText = true,
		TextSize = 12,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.new(1, -20, 1, -16),
		Parent = box,
	})
	local outline = create("SelectionBox", { LineThickness = 0.05, SurfaceTransparency = 1, Parent = fxFolder })
	local function round1(n)
		return math.floor(n * 10 + 0.5) / 10
	end
	local function v3(v)
		return round1(v.X) .. ", " .. round1(v.Y) .. ", " .. round1(v.Z)
	end
	local timer = 0
	RunService.RenderStepped:Connect(function(dt)
		if not State.Inspector then
			box.Visible = false
			outline.Adornee = nil
			return
		end
		local loc = UserInputService:GetMouseLocation()
		box.Position = UDim2.fromOffset(loc.X + 18, loc.Y + 10)
		timer += dt
		if timer < 0.08 then
			return
		end
		timer = 0
		local hit = Extra.castFromMouse(2000)
		local part = hit and hit.Instance
		if not part then
			box.Visible = false
			outline.Adornee = nil
			return
		end
		outline.Adornee = part
		outline.Color3 = T.Accent
		local dim = hex(T.SubText)
		local path = part:GetFullName()
		if #path > 70 then
			path = "..." .. string.sub(path, -67)
		end
		local lines = {
			'<font color="' .. hex(T.Accent) .. '"><b>' .. Extra.richSafe(part.Name) .. "</b></font>  <font color=\"" .. dim .. "\">" .. part.ClassName .. "</font>",
			'<font color="' .. dim .. '">' .. Extra.richSafe(path) .. "</font>",
		}
		if part:IsA("BasePart") then
			table.insert(lines, "Size  " .. v3(part.Size) .. "    Pos  " .. v3(part.Position))
			table.insert(lines, "Material  " .. part.Material.Name .. "    Color  " .. hex(part.Color))
			table.insert(lines, "Anchored " .. tostring(part.Anchored) .. "   Collide " .. tostring(part.CanCollide)
				.. "   See-through " .. round1(part.Transparency))
		end
		table.insert(lines, '<font color="' .. dim .. '">Distance  ' .. math.floor((hit.Position - camera.CFrame.Position).Magnitude) .. " studs</font>")
		text.Text = table.concat(lines, "\n")
		box.Visible = true
	end)
end

do -- MEASURE TOOL: click two spots to see how far apart they are
	local points = {}
	local line, tagAnchor
	local dots = {}
	function Extra.clearMeasure()
		table.clear(points)
		for _, d in ipairs(dots) do
			d:Destroy()
		end
		table.clear(dots)
		if line then
			line:Destroy()
			line = nil
		end
		if tagAnchor then
			tagAnchor.board:Destroy()
			tagAnchor.part:Destroy()
			tagAnchor = nil
		end
	end
	function Extra.measureClick()
		if not State.Measure then
			return false
		end
		local hit = Extra.castFromMouse(3000)
		if not hit then
			return true
		end
		if #points >= 2 then
			Extra.clearMeasure()
		end
		table.insert(points, hit.Position)
		table.insert(dots, fxPart({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.6, Color = T.Accent, CFrame = CFrame.new(hit.Position) }))
		if #points == 2 then
			local a, b = points[1], points[2]
			local len = (b - a).Magnitude
			line = fxPart({ Size = Vector3.new(0.12, 0.12, len), Color = T.Accent, CFrame = CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2) })
			local anchor = fxPart({ Size = Vector3.one * 0.1, Transparency = 1, CFrame = CFrame.new(a:Lerp(b, 0.5)) })
			local tagBoard, tagText = Extra.worldTag(anchor, "", T.White, 1.5)
			tagAnchor = { board = tagBoard, part = anchor }
			tagBoard.Size = UDim2.fromOffset(220, 46)
			tagText.RichText = true
			local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z).Magnitude
			tagText.Text = string.format("<b>%.1f studs</b>\n<font size=\"12\">flat %.1f  •  up/down %.1f</font>", len, flat, b.Y - a.Y)
			notify("Measure", string.format("%.1f studs apart", len), 3)
		end
		return true
	end
	RunService.Heartbeat:Connect(function()
		if not State.Measure and #points > 0 then
			Extra.clearMeasure()
		end
	end)
end

do -- COORDINATES: your position on screen
	local box = Extra.hudBox("ChinsCoords", UDim2.new(0, 12, 1, -86), UDim2.fromOffset(250, 40))
	local text = label({
		RichText = true,
		TextSize = 13,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Parent = box,
	})
	local DIRS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
	RunService.RenderStepped:Connect(function()
		local root = getRoot()
		box.Visible = State.Coordinates and root ~= nil
		if not box.Visible then
			return
		end
		local p = root.Position
		local look = root.CFrame.LookVector
		local heading = (math.deg(math.atan2(look.X, -look.Z)) + 360) % 360
		local dir = DIRS[math.floor((heading + 22.5) / 45) % 8 + 1]
		text.Text = string.format('<font color="%s">XYZ</font>  %.1f, %.1f, %.1f   <font color="%s">%s</font>',
			hex(T.Accent), p.X, p.Y, p.Z, hex(T.SubText), dir)
	end)
end

---------------------------------------------------------------------------
-- v8: INPUT FOR THE NEW TOOLS
---------------------------------------------------------------------------
do
	-- is the mouse over the open menu? (so clicking a button doesn't also fire a toy)
	function Extra.mouseOverMenu()
		local main = Extra.Main
		if not main or not gui.Enabled then
			return false
		end
		local obj = main
		while obj and obj ~= gui do
			if obj:IsA("GuiObject") and not obj.Visible then
				return false
			end
			obj = obj.Parent
		end
		local loc = UserInputService:GetMouseLocation()
		local p, size = main.AbsolutePosition, main.AbsoluteSize
		return loc.X >= p.X and loc.Y >= p.Y and loc.X <= p.X + size.X and loc.Y <= p.Y + size.Y
	end

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or UserInputService:GetFocusedTextBox() then
			return
		end
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton3 then
			if State.MiddleClickSelect then
				Extra.pickUnderMouse()
			end
		elseif kind == Enum.UserInputType.MouseButton1 and not State.Freecam then
			if Extra.aimTrainerClick() then
				return
			end
			if Extra.measureClick() then
				return
			end
			if State.Paintball then
				Extra.shootPaint()
			end
			if State.GlowSword then
				Extra.swingSword()
			end
		elseif kind == Enum.UserInputType.Keyboard then
			local key = input.KeyCode
			if KEYBINDS.ChargeJump and key == KEYBINDS.ChargeJump then
				Extra.startCharge()
			elseif KEYBINDS.Flip and key == KEYBINDS.Flip then
				Extra.doFlip(keyDown(Enum.KeyCode.LeftShift) or keyDown(Enum.KeyCode.RightShift))
			elseif KEYBINDS.Slide and key == KEYBINDS.Slide then
				Extra.powerSlide()
			elseif KEYBINDS.NextTarget and key == KEYBINDS.NextTarget then
				Extra.cycleTarget(1)
			elseif KEYBINDS.PrevTarget and key == KEYBINDS.PrevTarget then
				Extra.cycleTarget(-1)
			elseif KEYBINDS.EmoteToggle and key == KEYBINDS.EmoteToggle then
				Extra.toggleEmote()
			elseif KEYBINDS.EmoteRandom and key == KEYBINDS.EmoteRandom then
				Extra.randomEmote()
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if KEYBINDS.ChargeJump and input.KeyCode == KEYBINDS.ChargeJump then
			Extra.releaseCharge()
		end
	end)
end

do -- panic also stops emotes, frozen players and costumes on other people
	local oldPanic = panic
	panic = function()
		oldPanic()
		Extra.stopEmote()
		Extra.stopEveryoneEmote()
		Extra.unfreezeAll()
		for plr in pairs(Extra.targetCostumes) do
			Extra.targetCostumes[plr] = nil
			if plr.Character then
				Extra.wearCostume(plr.Character, "None")
			end
		end
	end
end

---------------------------------------------------------------------------
-- MAIN WINDOW
---------------------------------------------------------------------------
local windowScale, modalButton, Main, strokeGradient
do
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
windowScale = create("UIScale", { Parent = Holder })

-- frees the mouse while the menu is open (great for first-person games)
modalButton = create("TextButton", {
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

Main = create("Frame", {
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
strokeGradient = create("UIGradient", {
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
end

---------------------------------------------------------------------------
-- MENU BACKGROUND EFFECTS (snow, binary rain, embers...)
---------------------------------------------------------------------------
local BG_EFFECTS, rebuildBgFx, updateBgFx, logoStroke, closeButton, minimizeButton, tabList, footerKeyLabel, statsLabel, Content
do
BG_EFFECTS = { "None", "Snow", "Binary Rain", "Embers", "Stars", "Bubbles", "Hearts", "Your Avatars" }

local bgFx = create("Frame", {
	Name = "BackgroundFX",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 0,
	Parent = Main,
})

local particles = {}
local RISING = { Embers = true, Bubbles = true, Hearts = true, ["Your Avatars"] = true }

local function resetParticle(p, scatter)
	local mode = p.mode
	p.x = rand(0, 1)
	if mode == "Snow" then
		p.y = scatter and rand(0, 1) or rand(-0.15, -0.02)
		p.vy = rand(0.06, 0.14) * p.size / 4
	elseif mode == "Binary Rain" then
		p.y = scatter and rand(0, 1.4) or rand(-0.1, 0)
		p.vy = rand(0.12, 0.3)
	elseif mode == "Stars" then
		p.y = rand(0, 1)
		p.vy = 0
	else
		p.y = scatter and rand(0, 1) or rand(1.02, 1.15)
		p.vy = -rand(0.05, 0.13)
	end
end

local function newParticle(mode)
	local p = { mode = mode, phase = rand(0, math.pi * 2), size = rand(2, 6) }
	if mode == "Snow" then
		local s = math.floor(p.size)
		p.obj = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(s, s),
			BackgroundColor3 = T.White,
			BackgroundTransparency = rand(0.15, 0.55),
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = bgFx,
		}, { round() })
	elseif mode == "Binary Rain" then
		local count = rng:NextInteger(6, 16)
		p.digits = {}
		for i = 1, count do
			p.digits[i] = rng:NextInteger(0, 1)
		end
		p.flip = 0
		p.obj = create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.Code,
			TextSize = 13,
			LineHeight = 1,
			Text = table.concat(p.digits, "\n"),
			TextColor3 = T.Accent,
			TextTransparency = rand(0.15, 0.55),
			Size = UDim2.fromOffset(14, count * 13),
			ZIndex = 0,
			Parent = bgFx,
		}, { create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	elseif mode == "Embers" then
		local s = math.floor(rand(2, 5))
		p.obj = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(s, s),
			BackgroundColor3 = T.Accent,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = bgFx,
		})
	elseif mode == "Stars" then
		local s = math.floor(rand(1, 3.5))
		p.obj = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(s, s),
			BackgroundColor3 = T.White,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = bgFx,
		}, { round() })
	elseif mode == "Bubbles" then
		local s = math.floor(rand(6, 18))
		p.obj = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(s, s),
			BackgroundTransparency = 1,
			ZIndex = 0,
			Parent = bgFx,
		}, { round() })
		p.stroke = create("UIStroke", { Thickness = 1, Transparency = 0.4, Color = T.Accent, Parent = p.obj })
	elseif mode == "Your Avatars" then
		local name = rng:NextNumber() < 0.5 and "Cat" or "CoolGuy"
		local h = math.floor(rand(28, 48))
		p.obj = Extra.pixelArt(name, "small", 0.5)
		p.obj.AnchorPoint = Vector2.new(0.5, 0.5)
		p.obj.Size = UDim2.fromOffset(math.floor(h * Extra.pixelAspect(name, "small")), h)
		p.obj.ZIndex = 0
		p.obj.Parent = bgFx
	elseif mode == "Hearts" then
		p.obj = create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Font = T.Font,
			Text = "♥",
			TextSize = math.floor(rand(10, 22)),
			TextColor3 = T.Accent,
			Size = UDim2.fromOffset(24, 24),
			ZIndex = 0,
			Parent = bgFx,
		})
	end
	resetParticle(p, true)
	table.insert(particles, p)
end

function rebuildBgFx()
	for _, p in ipairs(particles) do
		p.obj:Destroy()
	end
	table.clear(particles)
	local mode = Settings.BgEffect
	if mode == "None" then
		return
	end
	-- pictures are heavier than dots, so there are fewer of them
	local amount = mode == "Your Avatars" and math.min(Settings.BgAmount, 14) or Settings.BgAmount
	for _ = 1, amount do
		newParticle(mode)
	end
end

function updateBgFx(dt, clock)
	local speed = Settings.BgSpeed
	for _, p in ipairs(particles) do
		local mode = p.mode
		p.y += p.vy * dt * speed
		local x = p.x
		if mode == "Snow" or RISING[mode] then
			x += math.sin(clock * 1.5 + p.phase) * 0.015
		end
		p.obj.Position = UDim2.fromScale(x, p.y)

		if mode == "Snow" then
			if p.y > 1.05 then
				resetParticle(p, false)
			end
		elseif mode == "Binary Rain" then
			p.flip += dt
			if p.flip > 0.12 then
				p.flip = 0
				local i = rng:NextInteger(1, #p.digits)
				p.digits[i] = 1 - p.digits[i]
				p.obj.Text = table.concat(p.digits, "\n")
			end
			p.obj.TextColor3 = T.Accent
			if p.y > 1.5 then
				resetParticle(p, false)
			end
		elseif mode == "Stars" then
			p.obj.BackgroundTransparency = 0.15 + 0.75 * (math.sin(clock * 2 * speed + p.phase) + 1) / 2
		else
			local fade = math.clamp(1 - p.y, 0, 1) -- fade out near the top
			if mode == "Embers" then
				p.obj.BackgroundColor3 = T.Accent:Lerp(T.AccentGlow, (math.sin(clock * 6 + p.phase) + 1) / 2)
				p.obj.BackgroundTransparency = 0.1 + fade * 0.8
				p.obj.Rotation += dt * 120
			elseif mode == "Bubbles" then
				p.stroke.Color = T.AccentGlow
				p.stroke.Transparency = 0.3 + fade * 0.6
			elseif mode == "Hearts" then
				p.obj.TextColor3 = T.Accent
				p.obj.TextTransparency = 0.2 + fade * 0.7
				p.obj.Rotation = math.sin(clock * 2 + p.phase) * 15
			end
			if p.y < -0.05 then
				resetParticle(p, false)
			end
		end
	end
end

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
logoStroke = stroke("AccentGlow", 2, 0.5)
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
closeButton = topButton("×", -14)
minimizeButton = topButton("–", -52)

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
tabList = create("ScrollingFrame", {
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
footerKeyLabel = label({
	Text = "",
	TextSize = 10,
	Theme = { TextColor3 = "Dim" },
	Position = UDim2.new(0, 18, 1, -46),
	Size = UDim2.new(1, -28, 0, 14),
	Parent = Sidebar,
})
statsLabel = label({
	Text = "FPS --  •  PING --",
	Font = T.FontMed,
	TextSize = 10,
	Theme = { TextColor3 = "SubText" },
	Position = UDim2.new(0, 18, 1, -28),
	Size = UDim2.new(1, -28, 0, 14),
	Parent = Sidebar,
})

Content = create("Frame", {
	Position = UDim2.fromOffset(161, 57),
	Size = UDim2.new(1, -161, 1, -57),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Parent = Main,
})
end

---------------------------------------------------------------------------
-- TABS / PAGES
---------------------------------------------------------------------------
local selectTab, addTab, registerSearch, runSearch
do
local tabs = {}
Extra.tabs = tabs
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

function selectTab(name)
	currentTab = name
	for tabName, tab in pairs(tabs) do
		tab.Page.Frame.Visible = tabName == name
	end
	renderTabs(false)
	local frame = tabs[name].Page.Frame
	frame.Position = UDim2.fromOffset(18, 0)
	tween(frame, 0.35, { Position = UDim2.fromOffset(0, 0) })
end

function addTab(name, index)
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
	tabs[name] = { Page = page, Button = button, Bar = bar, Num = num, Label = text, Index = index }
	return page
end

-- FEATURE SEARCH: type in the box at the top to find any option in any tab
local searchIndex = setmetatable({}, { __mode = "k" })
local searchSnapshot = nil

function registerSearch(row, text)
	searchIndex[row] = string.lower(text)
end

function runSearch(query)
	query = string.lower(query):gsub("^%s+", ""):gsub("%s+$", "")
	if query == "" then
		if searchSnapshot then
			for obj, visible in pairs(searchSnapshot) do
				if obj.Parent then
					obj.Visible = visible
				end
			end
			searchSnapshot = nil
		end
		for _, tab in pairs(tabs) do
			tab.Num.Text = string.format("%02d", tab.Index)
			tab.Label.TextTransparency = 0
			tab.Num.TextTransparency = 0
		end
		return
	end

	if not searchSnapshot then
		searchSnapshot = {}
		for _, tab in pairs(tabs) do
			for _, child in ipairs(tab.Page.Frame:GetChildren()) do
				if child:IsA("GuiObject") then
					searchSnapshot[child] = child.Visible
				end
			end
		end
	end

	local best, bestIndex = nil, math.huge
	local currentHasMatch = false
	for name, tab in pairs(tabs) do
		local count = 0
		for _, child in ipairs(tab.Page.Frame:GetChildren()) do
			if child:IsA("GuiObject") then
				local entry = searchIndex[child]
				local match = entry ~= nil and string.find(entry, query, 1, true) ~= nil
				child.Visible = match and searchSnapshot[child] ~= false
				if match then
					count += 1
				end
			end
		end
		tab.Num.Text = count > 0 and tostring(count) or "–"
		tab.Label.TextTransparency = count > 0 and 0 or 0.65
		tab.Num.TextTransparency = count > 0 and 0 or 0.65
		if count > 0 then
			if name == currentTab then
				currentHasMatch = true
			end
			if tab.Index < bestIndex then
				best, bestIndex = name, tab.Index
			end
		end
	end
	if best and not currentHasMatch then
		selectTab(best)
	end
end

local searchBox = create("TextBox", {
	Name = "Search",
	Text = "",
	PlaceholderText = "Search features...",
	Font = T.FontMed,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ClearTextOnFocus = false,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -92, 0, 13),
	Size = UDim2.fromOffset(190, 30),
	ZIndex = 3,
	Theme = { BackgroundColor3 = "Row", TextColor3 = "Text", PlaceholderColor3 = "Dim" },
	Parent = Main,
}, {
	corner(8),
	create("UIPadding", { PaddingLeft = UDim.new(0, 30), PaddingRight = UDim.new(0, 10) }),
})
local searchStroke = stroke("Stroke", 1, 0)
searchStroke.Parent = searchBox
label({
	Text = "🔍",
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Center,
	Position = UDim2.fromOffset(-24, 0),
	Size = UDim2.new(0, 18, 1, 0),
	ZIndex = 3,
	Theme = { TextColor3 = "Accent" },
	Parent = searchBox,
})
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	runSearch(searchBox.Text)
end)
searchBox.Focused:Connect(function()
	tween(searchStroke, 0.2, { Color = T.Accent })
end)
searchBox.FocusLost:Connect(function()
	tween(searchStroke, 0.2, { Color = T.Stroke })
end)
end

---------------------------------------------------------------------------
-- COMPONENTS
---------------------------------------------------------------------------
local Section, Row, allToggles, hudRegister, Toggle, Slider, Dropdown, ColorPicker, makeButton, ButtonRow, TextInput, InfoRow, listeningKey, refreshAllKeys, KeybindRow
do
function Section(page, text)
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

function Row(page, height, clickable)
	local row = create(clickable and "TextButton" or "Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BorderSizePixel = 0,
		LayoutOrder = page:Next(),
		BackgroundTransparency = 0.08, -- lets the background effect peek through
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
allToggles = {}
hudRegister = true -- feature toggles show up in the HUD list (settings don't)

function Toggle(page, opts)
	if not opts.KeyName and hudRegister and not opts.NoHud and opts.Name then
		local keyName, n = "Mod: " .. opts.Name, 2
		while Extra.knownKeys[keyName] do
			keyName = "Mod: " .. opts.Name .. " " .. n
			n += 1
		end
		opts.KeyName = keyName
	end
	local height = opts.Desc and 52 or 40
	local row, rowStroke = Row(page, height, true)
	registerSearch(row, opts.Name .. " " .. (opts.Desc or ""))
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
		refreshActiveList()
		if not silent then
			Extra.uiClick(state)
		end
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
	Extra.registerControl(opts, api, "toggle")
	if hudRegister and not opts.NoHud then
		table.insert(hudToggles, { name = opts.Name, api = api, keyName = opts.KeyName })
	end
	if opts.KeyName then
		Extra.knownKeys[opts.KeyName] = true
		table.insert(Extra.keyToggles, { keyName = opts.KeyName, name = opts.Name, api = api, page = page })
	end
	api.ApplyStyle()
	api.RefreshKey()
	render(true)
	if opts.Default then
		api.Set(true)
	end
	return api
end

-- SLIDER:  { Name, Min, Max, Default, Step, Suffix, Callback }
function Slider(page, opts)
	local row = Row(page, 62, false)
	registerSearch(row, opts.Name)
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
	Extra.registerControl(opts, api, "slider")
	return api
end

-- DROPDOWN:  { Name, Options, Default, Callback }
function Dropdown(page, opts)
	local count = #opts.Options
	local closedH, openH = 40, 44 + count * 30 + 6
	local row, rowStroke = Row(page, closedH, false)
	registerSearch(row, opts.Name)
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
	Extra.registerControl(opts, api, "dropdown")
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

function ColorPicker(page, opts)
	local closedH, openH = 40, 40 + 172
	local row, rowStroke = Row(page, closedH, false)
	registerSearch(row, opts.Name)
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

	function api.Get()
		return Color3.fromHSV(h, s, v)
	end
	api.Set(opts.Default or T.Accent, true)
	Extra.registerControl(opts, api, "color")
	return api
end

-- BUTTON styles: "primary" (accent), "danger" (outlined), "ghost" (dark)
function makeButton(parent, text, callback, style, size, order)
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
		Extra.uiClick(false)
		if callback then
			task.spawn(callback, api)
		end
	end)
	return api
end

-- several buttons side by side:  { {text, callback, style}, ... }
function ButtonRow(page, list)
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

function TextInput(page, placeholder)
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

function InfoRow(page, text)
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
listeningKey = nil
local keyRefreshers = {}

function refreshAllKeys()
	for _, toggle in ipairs(allToggles) do
		toggle.RefreshKey()
	end
	for _, fn in ipairs(keyRefreshers) do
		fn()
	end
end

Extra.keyTitles = {
	TogglePanel = "Open / Close Menu",
}
local RESERVED_KEYS = {
	[Enum.KeyCode.W] = "walking",
	[Enum.KeyCode.A] = "walking",
	[Enum.KeyCode.S] = "walking",
	[Enum.KeyCode.D] = "walking",
	[Enum.KeyCode.Space] = "jumping",
	[Enum.KeyCode.Slash] = "chat",
	[Enum.KeyCode.Tab] = "the player list",
}

function Extra.keyTitle(keyName)
	return Extra.keyTitles[keyName] or (string.gsub(keyName, "^Mod: ", ""))
end

-- binds a key and takes it away from anything else that was using it
function Extra.assignKey(keyName, keyCode)
	if RESERVED_KEYS[keyCode] then
		notify("Keybinds", keyCode.Name .. " is used for " .. RESERVED_KEYS[keyCode] .. ". Pick another key.", 3)
		return false
	end
	for other, code in pairs(KEYBINDS) do
		if other ~= keyName and code == keyCode then
			if other == "TogglePanel" then
				notify("Keybinds", keyCode.Name .. " already opens the menu. Pick another key.", 3)
				return false
			end
			KEYBINDS[other] = nil
			notify("Keybinds", keyCode.Name .. " moved here from " .. Extra.keyTitle(other) .. ".", 3)
		end
	end
	KEYBINDS[keyName] = keyCode
	return true
end

function Extra.resetKeybinds()
	for name in pairs(Extra.knownKeys) do
		KEYBINDS[name] = DEFAULT_KEYBINDS[name]
	end
	refreshAllKeys()
end

function Extra.unbindModKeys()
	local count = 0
	for _, entry in ipairs(Extra.keyToggles) do
		if KEYBINDS[entry.keyName] then
			KEYBINDS[entry.keyName] = nil
			count += 1
		end
	end
	refreshAllKeys()
	return count
end

function KeybindRow(page, keyName, title)
	local row, rowStroke = Row(page, 40, true)
	registerSearch(row, title .. " key keybind")
	label({
		Text = title,
		TextSize = 14,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -170, 1, 0),
		Parent = row,
	})
	Extra.keyTitles[keyName] = title
	Extra.knownKeys[keyName] = true
	local clearBtn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		Text = "X",
		Font = T.Font,
		TextSize = 12,
		AutoButtonColor = false,
		Visible = keyName ~= "TogglePanel",
		Theme = { BackgroundColor3 = "Bg", TextColor3 = "SubText" },
		Parent = row,
	}, { corner(6), stroke("Stroke", 1, 0) })
	clearBtn.MouseEnter:Connect(function()
		tween(clearBtn, 0.15, { TextColor3 = T.Accent })
	end)
	clearBtn.MouseLeave:Connect(function()
		tween(clearBtn, 0.15, { TextColor3 = T.SubText })
	end)
	clearBtn.Activated:Connect(function()
		if listeningKey then
			return
		end
		Extra.uiClick()
		if KEYBINDS[keyName] then
			KEYBINDS[keyName] = nil
			refreshAllKeys()
			notify("Keybinds", title .. " is now unbound.", 2)
		end
	end)
	local keyChip = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, keyName == "TogglePanel" and -12 or -44, 0.5, 0),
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
			elseif keyCode ~= Enum.KeyCode.Escape and keyCode ~= Enum.KeyCode.Backspace and keyCode.Value ~= 0 then
				Extra.assignKey(keyName, keyCode)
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
end

---------------------------------------------------------------------------
-- PAGE 1: MOVEMENT
---------------------------------------------------------------------------
do
Extra.Main = Main
Extra.makeButton = makeButton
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
	Desc = "A gun only you can see. Aim the laser, click to teleport.",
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

Section(pMove, "Extra Movement")
local bhopToggle = Toggle(pMove, {
	Name = "Bunny Hop",
	Desc = "Automatically jump while you move",
	Callback = function(on)
		State.BunnyHop = on
	end,
})
Slider(pMove, {
	Name = "Bunny Hop Boost",
	Min = 0,
	Max = 30,
	Default = State.HopBoost,
	Callback = function(v)
		State.HopBoost = v
	end,
})
InfoRow(pMove, "Boost above 0 makes you a bit faster with every hop in a row.")

local airWalkToggle = Toggle(pMove, {
	Name = "Air Walk",
	Desc = "Walk on thin air. Jump to climb, Ctrl / Q to go down.",
	Callback = function(on)
		State.AirWalk = on
		setAirWalk(on)
	end,
})
local antiVoidToggle = Toggle(pMove, {
	Name = "Anti-Void",
	Desc = "Catches you if you fall off the map",
	Callback = function(on)
		State.AntiVoid = on
	end,
})
Slider(pMove, {
	Name = "Dash Power",
	Min = 50,
	Max = 400,
	Default = State.DashPower,
	Callback = function(v)
		State.DashPower = v
	end,
})
InfoRow(pMove, "Press the Dash key (X by default, change it in Settings) to dash.")

Section(pMove, "Even More Movement")
Toggle(pMove, {
	Name = "Sprint",
	Desc = "Hold Shift to run faster (change the key in Settings)",
	Callback = function(on)
		State.Sprint = on
	end,
})
Slider(pMove, {
	Name = "Sprint Speed",
	Min = 1.2,
	Max = 4,
	Step = 0.1,
	Default = State.SprintMultiplier,
	Suffix = "x",
	Callback = function(v)
		State.SprintMultiplier = v
	end,
})
Toggle(pMove, {
	Name = "Glide",
	Desc = "Hold Space while falling to float down slowly",
	Callback = function(on)
		State.Glide = on
	end,
})
Slider(pMove, {
	Name = "Glide Fall Speed",
	Min = 2,
	Max = 40,
	Default = State.GlideFall,
	Callback = function(v)
		State.GlideFall = v
	end,
})
Toggle(pMove, {
	Name = "Wall Climb",
	Desc = "Walk into any wall to climb straight up it",
	Callback = function(on)
		State.WallClimb = on
	end,
})
Slider(pMove, {
	Name = "Climb Speed",
	Min = 10,
	Max = 80,
	Default = State.ClimbSpeed,
	Callback = function(v)
		State.ClimbSpeed = v
	end,
})
Toggle(pMove, {
	Name = "Low Gravity (Just You)",
	Desc = "Floaty moon jumps for you, the world stays normal",
	Callback = function(on)
		State.LowGravity = on
	end,
})
Slider(pMove, {
	Name = "Your Gravity",
	Min = 0,
	Max = 99,
	Default = State.MyGravity,
	Suffix = "%",
	Callback = function(v)
		State.MyGravity = v
	end,
})
Toggle(pMove, {
	Name = "Anti-Fling",
	Desc = "Other players can't push or fling you",
	Callback = function(on)
		State.AntiFling = on
	end,
})
Toggle(pMove, {
	Name = "Freeze Yourself",
	Desc = "Lock yourself in place, even in mid-air",
	Callback = function(on)
		State.Freeze = on
		Extra.setFreeze(on)
	end,
})
Toggle(pMove, {
	Name = "Respawn Where You Died",
	Desc = "After you die you come right back to the same spot",
	Callback = function(on)
		State.RespawnHere = on
	end,
})
ButtonRow(pMove, {
	{ "Reset Character", Extra.resetCharacter, "danger" },
	{ "Teleport Up", Extra.teleportUp, "ghost" },
	{ "Go To Spawn", Extra.toSpawn, "ghost" },
})


Section(pMove, "Movement Tricks")
Toggle(pMove, {
	Name = "Extra Jumps",
	Desc = "Jump again in mid-air (double jump, triple jump...)",
	Callback = function(on)
		State.ExtraJumps = on
	end,
})
Slider(pMove, {
	Name = "Extra Jump Count",
	Min = 1,
	Max = 10,
	Default = State.ExtraJumpCount,
	Callback = function(v)
		State.ExtraJumpCount = v
	end,
})
Toggle(pMove, {
	Name = "Jetpack",
	Desc = "Hold Space to blast off. Comes with a jetpack on your back.",
	Callback = function(on)
		State.Jetpack = on
	end,
})
Slider(pMove, {
	Name = "Jetpack Power",
	Min = 20,
	Max = 150,
	Default = State.JetpackPower,
	Callback = function(v)
		State.JetpackPower = v
	end,
})
Slider(pMove, {
	Name = "Blink Distance",
	Min = 10,
	Max = 120,
	Default = State.BlinkDistance,
	Callback = function(v)
		State.BlinkDistance = v
	end,
})
InfoRow(pMove, "Press V to blink where you're looking (change the key in Settings).")
Toggle(pMove, {
	Name = "Auto Run",
	Desc = "Keep running the way your camera faces, hands-free",
	Callback = function(on)
		State.AutoRun = on
	end,
})
Toggle(pMove, {
	Name = "Ctrl + Click Teleport",
	Desc = "Hold Ctrl and click anywhere to teleport there",
	Callback = function(on)
		State.CtrlClickTP = on
	end,
})
ButtonRow(pMove, {
	{ "Undo Last Teleport", Extra.undoTeleport, "ghost" },
})


Section(pMove, "Waypoints")
local waypointName = TextInput(pMove, "Name this spot (optional)")
local waypoints = {}
local waypointList
local function renderWaypoints()
	for _, child in ipairs(waypointList:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for i, wp in ipairs(waypoints) do
		local row = create("Frame", {
			Size = UDim2.new(1, 0, 0, 40),
			LayoutOrder = i,
			Theme = { BackgroundColor3 = "Row" },
			Parent = waypointList,
		}, { corner(8), stroke("Stroke", 1, 0) })
		label({
			Text = wp.name,
			TextSize = 13,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(14, 0),
			Size = UDim2.new(1, -190, 1, 0),
			Parent = row,
		})
		local go = makeButton(row, "Go", function()
			local char = player.Character
			if char then
				char:PivotTo(wp.cf)
			end
		end, "primary", UDim2.fromOffset(70, 28))
		go.Button.AnchorPoint = Vector2.new(1, 0.5)
		go.Button.Position = UDim2.new(1, -90, 0.5, 0)
		local del = makeButton(row, "Delete", function()
			local index = table.find(waypoints, wp)
			if index then
				table.remove(waypoints, index)
			end
			renderWaypoints()
		end, "danger", UDim2.fromOffset(70, 28))
		del.Button.AnchorPoint = Vector2.new(1, 0.5)
		del.Button.Position = UDim2.new(1, -12, 0.5, 0)
	end
end
ButtonRow(pMove, {
	{
		"Save Spot Here",
		function()
			local root = getRoot()
			if not root then
				return
			end
			local name = waypointName.Text:gsub("^%s+", ""):gsub("%s+$", "")
			if name == "" then
				name = "Spot " .. (#waypoints + 1)
			end
			table.insert(waypoints, { name = name, cf = root.CFrame })
			waypointName.Text = ""
			renderWaypoints()
			notify("Waypoints", "Saved \"" .. name .. "\".")
		end,
	},
})
waypointList = create("Frame", {
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	LayoutOrder = pMove:Next(),
	Parent = pMove.Frame,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})


Section(pMove, "Grapple Hook")
Toggle(pMove, {
	Name = "Grapple Hook",
	Desc = "Hold G and aim with your mouse to swing towards anything",
	Callback = function(on)
		State.GrappleHook = on
		if not on then
			Extra.stopGrapple()
		end
	end,
})
Slider(pMove, {
	Name = "Grapple Pull Speed",
	Min = 40,
	Max = 300,
	Default = State.GrappleSpeed,
	Callback = function(v)
		State.GrappleSpeed = v
	end,
})

Section(pMove, "Jumps & Slams")
Toggle(pMove, {
	Name = "Long Jump",
	Desc = "Jumping while you run launches you forward",
	Callback = function(on)
		State.LongJump = on
	end,
})
Slider(pMove, {
	Name = "Long Jump Power",
	Min = 10,
	Max = 150,
	Default = State.LongJumpPower,
	Callback = function(v)
		State.LongJumpPower = v
	end,
})
Toggle(pMove, {
	Name = "Ground Pound",
	Desc = "Press H in the air to slam down with a shockwave",
	Callback = function(on)
		State.GroundPound = on
	end,
})

Section(pMove, "Slide & Hover")
Toggle(pMove, {
	Name = "Ice Skates",
	Desc = "Slippery! You keep sliding after you let go",
	Callback = function(on)
		State.IceSkates = on
	end,
})
Toggle(pMove, {
	Name = "Hoverboard",
	Desc = "Ride a glowing board that floats over the ground",
	Callback = function(on)
		State.Hoverboard = on
	end,
})
Slider(pMove, {
	Name = "Hover Height",
	Min = 1,
	Max = 15,
	Step = 0.5,
	Default = State.HoverHeight,
	Suffix = " studs",
	Callback = function(v)
		State.HoverHeight = v
	end,
})
Toggle(pMove, {
	Name = "Walk On Water",
	Desc = "Stand and run on top of water like it's ground",
	Callback = function(on)
		State.WaterWalk = on
	end,
})

Section(pMove, "Time Tricks")
Toggle(pMove, {
	Name = "Rewind",
	Desc = "Hold R to rewind where you've been, like a time machine",
	Callback = function(on)
		State.Rewind = on
		if not on then
			Extra.stopRewind()
		end
	end,
})
Slider(pMove, {
	Name = "Rewind Seconds",
	Min = 2,
	Max = 20,
	Default = State.RewindSeconds,
	Suffix = "s",
	Callback = function(v)
		State.RewindSeconds = v
	end,
})
Toggle(pMove, {
	Name = "Alt + Click To Walk",
	Desc = "Hold Alt and click somewhere to walk there by yourself",
	Callback = function(on)
		State.ClickWalk = on
	end,
})
Dropdown(pMove, {
	Name = "Speed Preset",
	NoConfig = true,
	Options = { "Pick one...", "Normal (16)", "Fast (32)", "Super (60)", "Sonic (120)", "Light Speed (250)" },
	Default = "Pick one...",
	Callback = function(v)
		local speed = tonumber(string.match(v, "%((%d+)%)"))
		local walk = Extra.getControl and Extra.getControl("Walk Speed")
		if speed and walk then
			walk.Set(speed)
			notify("Speed", "Walk speed set to " .. speed .. ".", 2)
		end
	end,
})

Section(pMove, "Tricks")
Toggle(pMove, {
	Name = "Charge Jump",
	Desc = "Hold J on the ground, let go to launch. Hold longer = higher",
	Callback = function(on)
		State.ChargeJump = on
	end,
})
Slider(pMove, {
	Name = "Charge Jump Power",
	Min = 50,
	Max = 300,
	Default = State.ChargeJumpPower,
	Callback = function(v)
		State.ChargeJumpPower = v
	end,
})
Toggle(pMove, {
	Name = "Flips",
	Desc = "T for a backflip, Shift + T for a front flip (works in the air too)",
	Callback = function(on)
		State.Flips = on
	end,
})
Toggle(pMove, {
	Name = "Power Slide",
	Desc = "Press C while you run to slide along the ground",
	Callback = function(on)
		State.PowerSlide = on
	end,
})
Toggle(pMove, {
	Name = "Wall Run",
	Desc = "Jump next to a wall to run along it. Jump again to kick off",
	Callback = function(on)
		State.WallRun = on
	end,
})
Toggle(pMove, {
	Name = "Auto Jump Obstacles",
	Desc = "Hop over small things in front of you by yourself",
	Callback = function(on)
		State.AutoJump = on
	end,
})
Toggle(pMove, {
	Name = "Moonwalk",
	Desc = "Walk forward while facing backward, smooth",
	Callback = function(on)
		State.Moonwalk = on
	end,
})
InfoRow(pMove, "Change the J, T and C keys in Settings > Keybinds.")

Section(pMove, "Camera Feel")
Toggle(pMove, {
	Name = "Landing Shake",
	Desc = "The camera shakes when you land from high up",
	Callback = function(on)
		State.LandingShake = on
	end,
})
Toggle(pMove, {
	Name = "Camera Bob",
	Desc = "The camera bobs a little while you walk",
	Callback = function(on)
		State.CameraBob = on
	end,
})
Toggle(pMove, {
	Name = "Speed FOV",
	Desc = "Your view widens the faster you go",
	Callback = function(on)
		State.SpeedFOV = on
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
			bhopToggle.Set(false)
			airWalkToggle.Set(false)
			antiVoidToggle.Set(false)
			flySpeedSlider.Set(80)
			walkSlider.Set(DEFAULT_WALKSPEED)
			jumpSlider.Set(DEFAULT_JUMPHEIGHT)
			gravitySlider.Set(DEFAULT_GRAVITY)
			notify("Movement", "Everything is back to normal.")
		end,
		"ghost",
	},
})
end

---------------------------------------------------------------------------
-- PAGE 2: COMBAT
---------------------------------------------------------------------------
do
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
	Options = { "Head", "Torso", "Closest Part" },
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
Dropdown(pCombat, {
	Name = "Target Priority",
	Options = { "Closest To Mouse", "Closest Distance", "Lowest Health" },
	Default = State.AimPriority,
	Callback = function(v)
		State.AimPriority = v
	end,
})
Slider(pCombat, {
	Name = "Prediction",
	Min = 0,
	Max = 100,
	Default = State.AimPrediction,
	Suffix = "%",
	Callback = function(v)
		State.AimPrediction = v
	end,
})
Slider(pCombat, {
	Name = "Max Distance",
	Min = 50,
	Max = 3000,
	Default = State.AimMaxDistance,
	Callback = function(v)
		State.AimMaxDistance = v
	end,
})
Toggle(pCombat, {
	Name = "Sticky Aim",
	NoHud = true,
	Desc = "Stay locked on the same target while aiming",
	Default = true,
	Callback = function(on)
		State.StickyAim = on
	end,
})
Toggle(pCombat, {
	Name = "Show FOV Circle",
	NoHud = true,
	Default = true,
	Callback = function(on)
		State.ShowFOV = on
	end,
})
Toggle(pCombat, {
	Name = "Show Target",
	NoHud = true,
	Desc = "Marks who the aimbot is locking onto",
	Default = true,
	Callback = function(on)
		State.ShowTarget = on
	end,
})
Toggle(pCombat, {
	Name = "Team Check",
	NoHud = true,
	Desc = "Don't aim at your own team",
	Callback = function(on)
		State.AimTeamCheck = on
	end,
})
Toggle(pCombat, {
	Name = "Wall Check",
	NoHud = true,
	Desc = "Only aim at targets you can actually see",
	Callback = function(on)
		State.AimWallCheck = on
	end,
})
Toggle(pCombat, {
	Name = "Target NPCs",
	NoHud = true,
	Desc = "Also aim at dummies / NPCs (handy for testing)",
	Callback = function(on)
		State.AimNPCs = on
		npcTimer = 10
	end,
})

Toggle(pCombat, {
	Name = "Filled FOV Circle",
	NoHud = true,
	Callback = function(on)
		State.FOVFilled = on
	end,
})
Toggle(pCombat, {
	Name = "Target Info",
	NoHud = true,
	Desc = "Shows the target's name, health and distance",
	Default = true,
	Callback = function(on)
		State.TargetInfo = on
	end,
})

Section(pCombat, "Triggerbot")
Toggle(pCombat, {
	Name = "Triggerbot",
	Desc = "Uses the tool you're holding when you aim at someone",
	Callback = function(on)
		State.Triggerbot = on
	end,
})
Slider(pCombat, {
	Name = "Trigger Delay",
	Min = 0,
	Max = 500,
	Default = State.TriggerDelay,
	Suffix = " ms",
	Callback = function(v)
		State.TriggerDelay = v
	end,
})
InfoRow(pCombat, "Triggerbot also follows Team Check and Target NPCs.")

Toggle(pCombat, {
	Name = "Ignore Friends",
	NoHud = true,
	Desc = "Aimbot, Triggerbot and Auto Fire skip your Roblox friends",
	Callback = function(on)
		State.IgnoreFriends = on
	end,
})

Section(pCombat, "Auto Fire")
Toggle(pCombat, {
	Name = "Auto Fire",
	Desc = "Hold left click to keep using your tool really fast",
	Callback = function(on)
		State.AutoFire = on
	end,
})
Slider(pCombat, {
	Name = "Fire Rate",
	Min = 2,
	Max = 30,
	Default = State.AutoFireRate,
	Suffix = " /sec",
	Callback = function(v)
		State.AutoFireRate = v
	end,
})

Section(pCombat, "Hitbox Expander")
Toggle(pCombat, {
	Name = "Hitbox Expander",
	Desc = "Makes everyone's hitbox way bigger (on your screen)",
	Callback = function(on)
		State.Hitbox = on
	end,
})
Slider(pCombat, {
	Name = "Hitbox Size",
	Min = 2,
	Max = 25,
	Default = State.HitboxSize,
	Callback = function(v)
		State.HitboxSize = v
	end,
})
Toggle(pCombat, {
	Name = "Show Hitboxes",
	NoHud = true,
	Default = true,
	Callback = function(on)
		State.HitboxVisible = on
	end,
})
InfoRow(pCombat, "Hitboxes follow Team Check. Best with tools that check hits on your side.")

Section(pCombat, "Melee Aura")
Toggle(pCombat, {
	Name = "Melee Aura",
	Desc = "Swings your tool by itself when someone gets close",
	Callback = function(on)
		State.MeleeAura = on
	end,
})
Slider(pCombat, {
	Name = "Aura Range",
	Min = 4,
	Max = 30,
	Default = State.AuraRange,
	Callback = function(v)
		State.AuraRange = v
	end,
})
Toggle(pCombat, {
	Name = "Face Target",
	NoHud = true,
	Desc = "Turn toward whoever the aura is hitting",
	Default = true,
	Callback = function(on)
		State.AuraFace = on
	end,
})

Section(pCombat, "Target HUD")
Toggle(pCombat, {
	Name = "Target HUD",
	NoHud = true,
	Desc = "A card at the top of your screen with the aimbot target's picture and health",
	Default = true,
	Callback = function(on)
		State.TargetHUD = on
	end,
})

Section(pCombat, "Kills & Hits")
Toggle(pCombat, {
	Name = "Kill Counter",
	Desc = "Kills, streak and deaths at the top of your screen",
	Callback = function(on)
		State.KillCounter = on
		Extra.renderKills()
	end,
})
Dropdown(pCombat, {
	Name = "Kill Effect",
	Options = Extra.KILL_EFFECTS,
	Default = State.KillEffect,
	Callback = function(v)
		State.KillEffect = v
	end,
})
Toggle(pCombat, {
	Name = "Kill Effect For Everyone",
	Desc = "Play the kill effect on every death, not just your kills",
	NoHud = true,
	Callback = function(on)
		State.KillEffectEveryone = on
	end,
})
ButtonRow(pCombat, {
	{
		"Preview Kill Effect",
		function()
			Extra.previewKillEffect()
		end,
		"ghost",
	},
})
Toggle(pCombat, {
	Name = "Hit Markers",
	Desc = "An X on your crosshair when you hit someone with a tool",
	Callback = function(on)
		State.HitMarkers = on
	end,
})
Toggle(pCombat, {
	Name = "Hit Sound",
	Desc = "A ping sound with every hit marker",
	NoHud = true,
	Default = true,
	Callback = function(on)
		State.HitSound = on
	end,
})
InfoRow(pCombat, "Kills, streaks and kill effects work in games that tag who did the damage (most weapon kits do).")

Section(pCombat, "Awareness")
Toggle(pCombat, {
	Name = "Danger Sense",
	Desc = "Warns you when an enemy close by is facing you",
	Callback = function(on)
		State.DangerSense = on
	end,
})
Slider(pCombat, {
	Name = "Danger Range",
	Min = 20,
	Max = 300,
	Default = State.DangerRange,
	Suffix = " studs",
	Callback = function(v)
		State.DangerRange = v
	end,
})
Toggle(pCombat, {
	Name = "Low Health Warning",
	Desc = "Red glowing screen edges when your health is low",
	Callback = function(on)
		State.LowHealthWarning = on
	end,
})
Toggle(pCombat, {
	Name = "Auto Equip Last Tool",
	Desc = "Pulls out the tool you were holding after you respawn",
	Callback = function(on)
		State.AutoEquip = on
	end,
})


Section(pCombat, "Practice")
Toggle(pCombat, {
	Name = "Aim Trainer",
	NoConfig = true,
	Desc = "Targets pop up around you. Click them before they shrink away",
	Callback = function(on)
		State.AimTrainer = on
		if on then
			Extra.resetAimTrainer()
		end
	end,
})
Slider(pCombat, {
	Name = "Targets At Once",
	Min = 1,
	Max = 8,
	Default = State.AimTargets,
	Callback = function(v)
		State.AimTargets = v
	end,
})
Slider(pCombat, {
	Name = "Target Size",
	Min = 0.6,
	Max = 4,
	Step = 0.1,
	Default = State.AimTargetSize,
	Suffix = " studs",
	Callback = function(v)
		State.AimTargetSize = v
	end,
})
ButtonRow(pCombat, {
	{
		"Reset Score",
		function()
			Extra.resetAimTrainer()
			notify("Aim Trainer", "Score reset.", 2)
		end,
		"secondary",
	},
})

Section(pCombat, "Info")
Toggle(pCombat, {
	Name = "Nearby Players List",
	Desc = "A list of the closest players with distance and health",
	Callback = function(on)
		State.NearbyList = on
	end,
})
Toggle(pCombat, {
	Name = "Damage Direction",
	Desc = "When you get hurt, a red mark points at the closest player",
	Callback = function(on)
		State.DamageDirection = on
	end,
})

end


---------------------------------------------------------------------------
-- PAGE 3: VISUALS
---------------------------------------------------------------------------
do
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
	NoHud = true,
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

Toggle(pVis, {
	Name = "Boxes",
	Desc = "A box around every player",
	Callback = function(on)
		State.ESPBoxes = on
		refreshESP()
	end,
})
Slider(pVis, {
	Name = "ESP Max Distance",
	Min = 50,
	Max = 5000,
	Default = State.ESPMaxDistance,
	Callback = function(v)
		State.ESPMaxDistance = v
	end,
})
Slider(pVis, {
	Name = "Highlight Strength",
	Min = 0,
	Max = 100,
	Default = math.floor((1 - State.ESPFill) * 100 + 0.5),
	Suffix = "%",
	Callback = function(v)
		State.ESPFill = 1 - v / 100
		recolorESP()
	end,
})

Toggle(pVis, {
	Name = "Skeletons",
	Desc = "Draws every player's bones",
	Callback = function(on)
		State.Skeleton = on
	end,
})
Toggle(pVis, {
	Name = "Off-Screen Arrows",
	Desc = "Arrows at the edge of your screen point to players you can't see",
	Callback = function(on)
		State.Arrows = on
	end,
})
Toggle(pVis, {
	Name = "Show Held Tool",
	NoHud = true,
	Desc = "Name tags also show what each player is holding",
	Callback = function(on)
		State.ESPTools = on
	end,
})
Toggle(pVis, {
	Name = "Radar",
	Desc = "A mini radar in the bottom left corner",
	Callback = function(on)
		State.Radar = on
	end,
})
Slider(pVis, {
	Name = "Radar Range",
	Min = 50,
	Max = 1000,
	Default = State.RadarRange,
	Callback = function(v)
		State.RadarRange = v
	end,
})


Toggle(pVis, {
	Name = "Rainbow ESP",
	Desc = "All the ESP colors cycle through the rainbow",
	Callback = function(on)
		State.RainbowESP = on
		Extra.setRainbowESP(on)
	end,
})
Toggle(pVis, {
	Name = "Look Direction",
	Desc = "A line shows where every player is facing",
	Callback = function(on)
		State.LookLines = on
	end,
})
Toggle(pVis, {
	Name = "NPC ESP",
	Desc = "Highlights every NPC with a name tag",
	Callback = function(on)
		State.NPCESP = on
	end,
})
Toggle(pVis, {
	Name = "Hide Other Players",
	Desc = "Makes everyone else invisible on your screen",
	Callback = function(on)
		State.HideOthers = on
	end,
})

Section(pVis, "Object Finder")
local finderBox = TextInput(pVis, "Name of a part or model, like \"Door\" or \"Coin\"")
ButtonRow(pVis, {
	{
		"Find",
		function()
			Extra.findObjects(finderBox.Text)
		end,
	},
	{ "Go To Nearest", Extra.goToFound, "ghost" },
	{ "Clear", Extra.clearFinder, "ghost" },
})


Section(pVis, "Camera")
freecamToggle = Toggle(pVis, {
	Name = "Freecam",
	NoConfig = true,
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

Toggle(pVis, {
	Name = "Force Third Person",
	Desc = "Lets you zoom out, even in first-person games",
	Callback = function(on)
		State.ThirdPerson = on
		setThirdPerson(on)
	end,
})
Slider(pVis, {
	Name = "Max Zoom Distance",
	Min = 5,
	Max = 400,
	Default = State.MaxZoom,
	Callback = function(v)
		State.MaxZoom = v
	end,
})
Slider(pVis, {
	Name = "Zoom Key FOV",
	Min = 5,
	Max = 60,
	Default = State.ZoomFOV,
	Callback = function(v)
		State.ZoomFOV = v
	end,
})

Toggle(pVis, {
	Name = "Cinematic Bars",
	Desc = "Black movie bars, perfect for recording",
	Callback = function(on)
		Extra.setCinematic(on)
	end,
})


Section(pVis, "Crosshair & Hit Feedback")
Dropdown(pVis, {
	Name = "Crosshair Style",
	Options = { "Cross", "Dot", "Circle", "Cross + Circle", "T-Shape" },
	Default = Settings.CrosshairStyle,
	Callback = function(v)
		Settings.CrosshairStyle = v
		setCrosshairStyle(v, Settings.CrosshairSize)
	end,
})
Slider(pVis, {
	Name = "Crosshair Size",
	Min = 0.5,
	Max = 3,
	Step = 0.1,
	Default = Settings.CrosshairSize,
	Suffix = "x",
	Callback = function(v)
		Settings.CrosshairSize = v
		setCrosshairStyle(Settings.CrosshairStyle, v)
	end,
})
Toggle(pVis, {
	Name = "Damage Numbers",
	Desc = "Pop-up numbers when players take damage or heal",
	Callback = function(on)
		State.DamageNumbers = on
	end,
})
Toggle(pVis, {
	Name = "Kill Feed",
	Desc = "Tells you when someone dies, and who got them",
	Callback = function(on)
		State.KillFeed = on
	end,
})

Section(pVis, "Screen")
Dropdown(pVis, {
	Name = "Screen Filter",
	Options = Extra.FILTER_NAMES,
	Default = "None",
	Callback = function(v)
		Extra.setFilter(v)
	end,
})
Toggle(pVis, {
	Name = "Vignette",
	Desc = "Darker screen edges, like a movie",
	Callback = function(on)
		State.Vignette = on
	end,
})
Slider(pVis, {
	Name = "Vignette Strength",
	Min = 10,
	Max = 90,
	Default = State.VignetteStrength,
	Suffix = "%",
	Callback = function(v)
		State.VignetteStrength = v
	end,
})
Toggle(pVis, {
	Name = "Over The Shoulder",
	Desc = "Moves the camera beside your character, like a shooter game",
	Callback = function(on)
		State.Shoulder = on
	end,
})
Slider(pVis, {
	Name = "Shoulder Side",
	Min = -3,
	Max = 3,
	Step = 0.1,
	Default = State.ShoulderSide,
	Callback = function(v)
		State.ShoulderSide = v
	end,
})

Section(pVis, "Extra ESP")
Toggle(pVis, {
	Name = "Player Trails",
	Desc = "Everyone else leaves a glowing trail behind them",
	Callback = function(on)
		State.PlayerTrails = on
		Extra.setPlayerTrails(on)
	end,
})
Toggle(pVis, {
	Name = "Tool ESP",
	Desc = "Shows tools and weapons lying around the map",
	Callback = function(on)
		State.ToolESP = on
	end,
})
Toggle(pVis, {
	Name = "Footprints",
	Desc = "You leave glowing footprints that fade away",
	Callback = function(on)
		State.Footprints = on
	end,
})

Section(pVis, "Fun Visuals")
Toggle(pVis, {
	Name = "Big Heads",
	Desc = "Everyone else gets a giant head (only you see it)",
	Callback = function(on)
		State.BigHeads = on
	end,
})
Slider(pVis, {
	Name = "Big Head Size",
	Min = 1.5,
	Max = 5,
	Step = 0.1,
	Default = State.BigHeadSize,
	Suffix = "x",
	Callback = function(v)
		State.BigHeadSize = v
	end,
})
Toggle(pVis, {
	Name = "Speed Lines",
	Desc = "Anime streaks on your screen when you go really fast",
	Callback = function(on)
		State.SpeedLines = on
	end,
})
Toggle(pVis, {
	Name = "Afterimages",
	Desc = "Glowing copies of you trail behind when you move",
	Callback = function(on)
		State.Afterimages = on
	end,
})
Toggle(pVis, {
	Name = "Rainbow Afterimages",
	Desc = "Make the afterimages cycle through colors",
	NoHud = true,
	Callback = function(on)
		State.AfterimageRainbow = on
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

Toggle(pVis, {
	Name = "X-Ray",
	Desc = "See through walls and buildings",
	Callback = function(on)
		State.XRay = on
		setXRay(on)
	end,
})
Slider(pVis, {
	Name = "X-Ray Strength",
	Min = 10,
	Max = 95,
	Default = math.floor(State.XRayAmount * 100 + 0.5),
	Suffix = "%",
	Callback = function(v)
		State.XRayAmount = v / 100
		for part in pairs(xrayParts) do
			part.LocalTransparencyModifier = State.XRayAmount
		end
	end,
})
end


---------------------------------------------------------------------------
-- PAGE 4: FUN
---------------------------------------------------------------------------
do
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

Toggle(pFun, {
	Name = "Rainbow Trail",
	Desc = "A glowing rainbow trail follows you",
	Callback = function(on)
		State.Trail = on
		if on then
			startTrail()
		else
			stopTrail()
		end
	end,
})
Toggle(pFun, {
	Name = "Flop",
	Desc = "Fall over like a ragdoll",
	Callback = function(on)
		State.Flop = on
		setFlop(on)
	end,
})

Section(pFun, "World Fun")
Toggle(pFun, {
	Name = "Disco Mode",
	Desc = "Flashing party colors (only on your screen)",
	Callback = function(on)
		State.Disco = on
		setDisco(on)
	end,
})
Toggle(pFun, {
	Name = "Earthquake",
	Desc = "Shake your camera like crazy",
	Callback = function(on)
		State.Earthquake = on
	end,
})
Slider(pFun, {
	Name = "Earthquake Strength",
	Min = 1,
	Max = 10,
	Default = State.QuakeIntensity,
	Callback = function(v)
		State.QuakeIntensity = v
	end,
})
ButtonRow(pFun, {
	{ "Rocket Launch", rocketLaunch },
	{ "Fireworks Show", fireworksShow },
})

Section(pFun, "Part Deleter")
Toggle(pFun, {
	Name = "Part Deleter",
	Desc = "Click a part to make it disappear (only for you)",
	Callback = function(on)
		State.Deleter = on
	end,
})
ButtonRow(pFun, {
	{ "Undo", undoDelete, "ghost" },
	{
		"Bring Everything Back",
		function()
			restoreAllDeleted()
			notify("Part Deleter", "Everything is back.")
		end,
		"ghost",
	},
})


Section(pFun, "Emotes")
ButtonRow(pFun, {
	{ "Wave", function() Extra.playEmote("wave") end, "ghost" },
	{ "Point", function() Extra.playEmote("point") end, "ghost" },
	{ "Cheer", function() Extra.playEmote("cheer") end, "ghost" },
	{ "Laugh", function() Extra.playEmote("laugh") end, "ghost" },
})
ButtonRow(pFun, {
	{ "Dance 1", function() Extra.playEmote("dance") end },
	{ "Dance 2", function() Extra.playEmote("dance2") end },
	{ "Dance 3", function() Extra.playEmote("dance3") end },
	{ "Stop", Extra.stopEmote, "danger" },
})
Slider(pFun, {
	Name = "Animation Speed",
	Min = 0,
	Max = 5,
	Step = 0.1,
	Default = 1,
	Suffix = "x",
	Callback = function(v)
		State.AnimSpeed = v
		if v == 1 then
			Extra.resetAnimSpeed()
		end
	end,
})
InfoRow(pFun, "Everyone can see your emotes. Walking stops them.")

Section(pFun, "Your Look (only you see it)")
Toggle(pFun, {
	Name = "Rainbow Body",
	Desc = "Your whole character cycles through the rainbow",
	Callback = function(on)
		State.RainbowBody = on
		Extra.restoreBody()
	end,
})
Dropdown(pFun, {
	Name = "Body Material",
	Options = { "Normal", "Neon", "ForceField", "Glass", "Foil", "Ice", "DiamondPlate" },
	Default = "Normal",
	Callback = function(v)
		State.BodyMaterial = v
		Extra.restoreBody()
	end,
})

Section(pFun, "Chaos")
ButtonRow(pFun, {
	{ "Sit", Extra.sit, "ghost" },
	{ "Yeet Yourself", Extra.yeet, "ghost" },
	{ "NUKE", Extra.nuke, "danger" },
})
InfoRow(pFun, "The nuke lands where your mouse points. It's only on your screen.")


Section(pFun, "Camera Fun")
Toggle(pFun, {
	Name = "Drunk Mode",
	Desc = "Wobbly, blurry, swaying camera",
	Callback = function(on)
		State.Drunk = on
		Extra.setDrunk(on)
	end,
})
Toggle(pFun, {
	Name = "Upside Down",
	Desc = "Flip your whole camera upside down",
	Callback = function(on)
		State.UpsideDown = on
	end,
})

Section(pFun, "Pets & Bling (only you see these)")
Dropdown(pFun, {
	Name = "Pet Buddy",
	Options = { "Off", "Orb", "Cube", "Ghost" },
	Default = "Off",
	Callback = function(v)
		Extra.setPet(v)
	end,
})
Dropdown(pFun, {
	Name = "Cosmetic",
	Options = { "None", "Halo", "Crown", "Horns", "Wings" },
	Default = "None",
	Callback = function(v)
		Extra.setCosmetic(v)
	end,
})
Toggle(pFun, {
	Name = "Sparkle Aura",
	Desc = "Glowing sparkles all around you",
	Callback = function(on)
		State.Aura = on
		Extra.setAura(on)
	end,
})

Section(pFun, "Sky Show (only you see these)")
Toggle(pFun, {
	Name = "Meteor Shower",
	Desc = "Flaming meteors crash down all around you",
	Callback = function(on)
		State.Meteors = on
	end,
})
ButtonRow(pFun, {
	{ "Lightning Strike", Extra.lightning },
	{ "Confetti", Extra.confetti },
})
InfoRow(pFun, "Lightning strikes wherever your mouse is pointing.")


Section(pFun, "Powers (only you see these)")
ButtonRow(pFun, {
	{
		"Throw Fireball",
		function()
			Extra.fireball(false)
		end,
	},
	{
		"Gold Statue",
		function()
			Extra.spawnStatue(true)
		end,
	},
	{
		"Clone Me",
		function()
			Extra.spawnStatue(false)
		end,
	},
	{
		"Clear",
		function()
			Extra.clearStatues()
		end,
		"ghost",
	},
})
Toggle(pFun, {
	Name = "Bubble Shield",
	Desc = "A glowing force-field bubble around you",
	Callback = function(on)
		State.Bubble = on
	end,
})
Toggle(pFun, {
	Name = "Bouncy",
	Desc = "Bounce back up when you land from a big fall",
	Callback = function(on)
		State.Bouncy = on
	end,
})
Slider(pFun, {
	Name = "Bounciness",
	Min = 0.3,
	Max = 1.5,
	Step = 0.05,
	Default = State.Bounciness,
	Callback = function(v)
		State.Bounciness = v
	end,
})

-- a showcase row with both of your avatars (used here and in Credits)
function Extra.avatarShowcase(page)
	local row = Row(page, 170, false)
	local pics = {}
	for i, name in ipairs(Extra.AVATARS) do
		local holder = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(i == 1 and 0.3 or 0.7, 0.45),
			Size = UDim2.fromOffset(math.floor(120 * Extra.pixelAspect(name, "full")), 120),
			BackgroundTransparency = 1,
			Parent = row,
		})
		Extra.pixelArt(name, "full").Parent = holder
		label({
			Text = string.upper(Extra.AVATAR_TITLES[name]),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Center,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(i == 1 and 0.3 or 0.7, 0, 1, -6),
			Size = UDim2.fromOffset(140, 16),
			Theme = { TextColor3 = "Accent" },
			Parent = row,
		})
		pics[i] = holder
	end
	RunService.RenderStepped:Connect(function()
		if not row.Parent or not panelOpen then
			return
		end
		local t = os.clock()
		for i, holder in ipairs(pics) do
			holder.Position = UDim2.new(i == 1 and 0.3 or 0.7, 0, 0.45, math.sin(t * 2 + i * 1.7) * 4)
			holder.Rotation = math.sin(t * 1.3 + i) * 3
		end
	end)
	return row
end

Section(pFun, "Your Avatars (only you see these)")
Extra.avatarShowcase(pFun)
Toggle(pFun, {
	Name = "Avatar Particles",
	Desc = "Your two avatars pop up all around your character",
	Callback = function(on)
		State.AvatarParticles = on
	end,
})
Dropdown(pFun, {
	Name = "Avatar Style",
	Options = { "Pop Up", "Orbit", "Halo", "Fountain", "Rain", "Buddy" },
	Default = State.AvatarStyle,
	Callback = function(v)
		State.AvatarStyle = v
	end,
})
Dropdown(pFun, {
	Name = "Which Avatar",
	Options = { "Both", "Cat", "Cool Guy" },
	Default = State.AvatarWhich,
	Callback = function(v)
		State.AvatarWhich = v
	end,
})
Slider(pFun, {
	Name = "How Many Avatars",
	Min = 1,
	Max = 20,
	Default = State.AvatarCount,
	Callback = function(v)
		State.AvatarCount = v
	end,
})
Slider(pFun, {
	Name = "Avatar Size",
	Min = 1,
	Max = 8,
	Step = 0.5,
	Default = State.AvatarSize,
	Suffix = " studs",
	Callback = function(v)
		State.AvatarSize = v
	end,
})
Slider(pFun, {
	Name = "Avatar Speed",
	Min = 0.2,
	Max = 4,
	Step = 0.1,
	Default = State.AvatarSpeed,
	Suffix = "x",
	Callback = function(v)
		State.AvatarSpeed = v
	end,
})
Dropdown(pFun, {
	Name = "Avatar Detail",
	Options = { "Low", "High" },
	Default = State.AvatarQuality,
	Callback = function(v)
		State.AvatarQuality = v
	end,
})
ButtonRow(pFun, {
	{
		"Avatar Burst!",
		function()
			Extra.avatarBurst()
		end,
	},
})
InfoRow(pFun, "High detail looks sharper but is heavier, so it shows 8 at most.")

Section(pFun, "Party")
Toggle(pFun, {
	Name = "Balloon",
	Desc = "Hold a balloon: big jumps and slow, floaty falls",
	Callback = function(on)
		State.Balloon = on
	end,
})
ButtonRow(pFun, {
	{
		"Dance Floor",
		function()
			Extra.danceFloor()
		end,
	},
	{
		"Remove Floor",
		function()
			Extra.clearDanceFloor()
		end,
		"ghost",
	},
})
ButtonRow(pFun, {
	{
		"Clone Army",
		function()
			Extra.cloneArmy()
		end,
	},
	{
		"Clear Clones",
		function()
			Extra.clearStatues()
		end,
		"ghost",
	},
})

Section(pFun, "Over Your Head (only you see it)")
Dropdown(pFun, {
	Name = "Mood Emoji",
	Options = Extra.MOODS,
	Default = "None",
	Callback = function(v)
		State.Mood = v
	end,
})
local titleBox = TextInput(pFun, "Type a title for over your head...")
ButtonRow(pFun, {
	{
		"Set Title",
		function()
			State.CustomTitle = string.sub(titleBox.Text, 1, 40)
		end,
	},
	{
		"Clear Title",
		function()
			State.CustomTitle = ""
			titleBox.Text = ""
		end,
		"ghost",
	},
})

Section(pFun, "Music Player")
local musicBox = TextInput(pFun, "Paste a sound ID, like 1837849285")
ButtonRow(pFun, {
	{
		"Play",
		function()
			Extra.playMusic(musicBox.Text)
		end,
	},
	{
		"Stop",
		function()
			Extra.stopMusic()
		end,
		"ghost",
	},
})
Slider(pFun, {
	Name = "Music Volume",
	Min = 0,
	Max = 100,
	Default = State.MusicVolume,
	Suffix = "%",
	Callback = function(v)
		State.MusicVolume = v
		Extra.setMusicVolume(v)
	end,
})
Slider(pFun, {
	Name = "Music Speed",
	Min = 0.5,
	Max = 2,
	Step = 0.05,
	Default = 1,
	Suffix = "x",
	Callback = function(v)
		Extra.setMusicSpeed(v)
	end,
})
Toggle(pFun, {
	Name = "Loop Music",
	NoHud = true,
	Default = true,
	Callback = function(on)
		State.MusicLoop = on
		Extra.setMusicLoop(on)
	end,
})
InfoRow(pFun, "Only you hear it. Roblox only plays sounds this game is allowed to use.")

Section(pFun, "Cinematic Camera")
Toggle(pFun, {
	Name = "Orbit Camera",
	Desc = "The camera slowly spins around you. Great for videos",
	Callback = function(on)
		State.OrbitCam = on
	end,
})
Slider(pFun, {
	Name = "Orbit Camera Speed",
	Min = 0.2,
	Max = 5,
	Step = 0.1,
	Default = State.OrbitCamSpeed,
	Suffix = "x",
	Callback = function(v)
		State.OrbitCamSpeed = v
	end,
})
Slider(pFun, {
	Name = "Orbit Camera Distance",
	Min = 6,
	Max = 60,
	Default = State.OrbitCamDistance,
	Suffix = " studs",
	Callback = function(v)
		State.OrbitCamDistance = v
	end,
})

Section(pFun, "Toys (only you see these)")
local toyToggles = {}
local function exclusiveToy(name)
	-- only one click toy at a time, so one click doesn't fire three things
	for other, api in pairs(toyToggles) do
		if other ~= name and api.Get() then
			api.Set(false)
		end
	end
end
toyToggles.Paintball = Toggle(pFun, {
	Name = "Paintball Gun",
	Desc = "Click to splat paint on anything",
	Callback = function(on)
		State.Paintball = on
		if on then
			exclusiveToy("Paintball")
		end
	end,
})
Dropdown(pFun, {
	Name = "Paint Color",
	Options = Extra.PAINT_COLORS,
	Default = State.PaintColor,
	Callback = function(v)
		State.PaintColor = v
	end,
})
toyToggles.Bubbles = Toggle(pFun, {
	Name = "Bubble Blower",
	Desc = "Hold click to blow floaty bubbles",
	Callback = function(on)
		State.Bubbles = on
		if on then
			exclusiveToy("Bubbles")
		end
	end,
})
toyToggles.Laser = Toggle(pFun, {
	Name = "Laser Eyes",
	Desc = "Hold click to shoot lasers out of your eyes",
	Callback = function(on)
		State.LaserEyes = on
		if on then
			exclusiveToy("Laser")
		end
	end,
})
toyToggles.Sword = Toggle(pFun, {
	Name = "Glow Sword",
	Desc = "A glowing sword in your hand. Click to swing it",
	Callback = function(on)
		State.GlowSword = on
		if on then
			exclusiveToy("Sword")
		end
	end,
})
Toggle(pFun, {
	Name = "Rainbow Road",
	Desc = "Leave a trail of rainbow tiles where you walk",
	Callback = function(on)
		State.RainbowRoad = on
	end,
})
ButtonRow(pFun, {
	{
		"Fireworks!",
		function()
			Extra.fireworks(12)
		end,
	},
	{
		"Confetti",
		function()
			Extra.confetti()
		end,
	},
})
ButtonRow(pFun, {
	{
		"Spawn Bouncy Balls",
		function()
			Extra.spawnBalls(5)
		end,
		"secondary",
	},
	{
		"Clear Balls",
		function()
			Extra.clearBalls()
		end,
		"secondary",
	},
	{
		"Clear Paint",
		function()
			Extra.clearPaint()
		end,
		"secondary",
	},
})
InfoRow(pFun, "Walk into the bouncy balls to kick them around.")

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
end

---------------------------------------------------------------------------
-- PAGE 5: ANIMATIONS
---------------------------------------------------------------------------
do
local pAnim = addTab("Animations", 5)

Section(pAnim, "Now Playing")
local nowLabel = InfoRow(pAnim, "")
function Extra.refreshEmoteLabel()
	local name = player.Character and Extra.emoteOn(player.Character)
	if name and (string.sub(name, 1, 6) == "Walk: " or Extra.EMOTE_BY_NAME[name].category == "Hidden") then
		name = nil
	end
	nowLabel.Text = "NOW PLAYING:  " .. (name and ('<font color="' .. hex(T.Text) .. '">' .. name .. "</font>")
		or ('<font color="' .. hex(T.Dim) .. '">nothing</font>'))
end
Extra.refreshEmoteLabel()
do
	local timer = 0
	RunService.Heartbeat:Connect(function(dt)
		timer += dt
		if timer > 0.3 then
			timer = 0
			Extra.refreshEmoteLabel()
		end
	end)
end
ButtonRow(pAnim, {
	{
		"Stop",
		function()
			Extra.stopEmote()
		end,
		"danger",
	},
	{
		"Random!",
		function()
			Extra.randomEmote()
		end,
	},
	{
		"Play Last Again",
		function()
			Extra.playEmote(Extra.lastEmote or "Floss")
		end,
		"secondary",
	},
})
Slider(pAnim, {
	Name = "Emote Speed",
	Min = 0.25,
	Max = 3,
	Step = 0.05,
	Default = State.EmoteSpeed,
	Suffix = "x",
	Callback = function(v)
		State.EmoteSpeed = v
	end,
})
Toggle(pAnim, {
	Name = "Stop Emote When You Walk",
	Desc = "Walking stops a full-body emote (arm-only ones keep going)",
	Default = true,
	NoHud = true,
	Callback = function(on)
		State.EmoteStopOnMove = on
	end,
})
InfoRow(pAnim, "These are made by the menu, so they work in any game, even without owning emotes.")

local TAB_TITLES = { Goofy = "Goofy", Dances = "Dances", Poses = "Poses", Moves = "Moves & Tricks" }
for _, cat in ipairs(Extra.EMOTE_TABS) do
	Section(pAnim, TAB_TITLES[cat] or cat)
	local names = Extra.EMOTE_CATEGORIES[cat] or {}
	for i = 1, #names, 3 do
		local row = {}
		for j = i, math.min(i + 2, #names) do
			local name = names[j]
			table.insert(row, {
				name,
				function()
					Extra.playEmote(name)
				end,
				"secondary",
			})
		end
		ButtonRow(pAnim, row)
	end
end

Section(pAnim, "Walk Style")
Dropdown(pAnim, {
	Name = "Walk Style",
	Options = Extra.WALK_STYLES,
	Default = State.WalkStyle,
	Callback = function(v)
		State.WalkStyle = v
	end,
})
InfoRow(pAnim, "Changes how your arms and body move while you walk. Your legs keep walking.")

Section(pAnim, "Costumes")
Dropdown(pAnim, {
	Name = "Costume",
	Options = Extra.COSTUME_NAMES,
	Default = State.Costume,
	Callback = function(v)
		State.Costume = v
	end,
})
Slider(pAnim, {
	Name = "Wing Speed",
	Min = 0.25,
	Max = 2,
	Step = 0.05,
	Default = State.WingSpeed,
	Suffix = "x",
	Callback = function(v)
		State.WingSpeed = v
	end,
})
InfoRow(pAnim, "The wings really flap. Swarm turns you into a bee by itself (Players tab).")

Section(pAnim, "Make Others Do It (only you see)")
Dropdown(pAnim, {
	Name = "Emote For Others",
	Options = Extra.PARTY_EMOTES,
	Default = State.PartyEmote,
	Callback = function(v)
		State.PartyEmote = v
	end,
})
ButtonRow(pAnim, {
	{
		"Target Does It",
		function()
			Extra.emoteTarget(State.PartyEmote)
		end,
	},
	{
		"Everyone Does It",
		function()
			Extra.everyoneEmote(State.PartyEmote)
		end,
	},
	{
		"Stop Them",
		function()
			Extra.stopTargetEmote()
			Extra.stopEveryoneEmote()
		end,
		"danger",
	},
})
Toggle(pAnim, {
	Name = "Dance Party",
	NoConfig = true,
	Desc = "Everyone keeps dancing, even after they respawn (only you see it)",
	Callback = function(on)
		State.DanceParty = on
	end,
})
InfoRow(pAnim, "DRESS YOUR TARGET AS:")
do
	local names = {}
	for _, name in ipairs(Extra.COSTUME_NAMES) do
		if name ~= "None" then
			table.insert(names, name)
		end
	end
	table.insert(names, "None")
	for i = 1, #names, 3 do
		local row = {}
		for j = i, math.min(i + 2, #names) do
			local name = names[j]
			table.insert(row, {
				name == "None" and "Take It Off" or name,
				function()
					Extra.dressTarget(name)
				end,
				name == "None" and "danger" or "secondary",
			})
		end
		ButtonRow(pAnim, row)
	end
end
InfoRow(pAnim, "Pick the target in the Players tab, or middle click them.")

Section(pAnim, "Who Sees This?")
InfoRow(pAnim, "Emotes, costumes and avatar pictures only show on your screen. Other players see your "
	.. "normal character, so nobody else can see you doing them.")
end

---------------------------------------------------------------------------
-- PAGE 6: PLAYERS
---------------------------------------------------------------------------
local updatePlayerCount, renderTargetLabel, addEntry, removeEntry
do
local pPlayers = addTab("Players", 6)

local playerCount = InfoRow(pPlayers, "")
function updatePlayerCount()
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

function renderTargetLabel()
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
Extra.setTarget = setTarget

local function matchesSearch(plr)
	local q = searchBox.Text:lower()
	return q == "" or plr.Name:lower():find(q, 1, true) ~= nil or plr.DisplayName:lower():find(q, 1, true) ~= nil
end

function addEntry(plr)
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

function removeEntry(plr)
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
ButtonRow(pPlayers, {
	{
		"Fling All",
		function()
			task.spawn(Extra.flingAll)
		end,
		"danger",
	},
	{
		"Stop Fling All",
		function()
			Extra.stopFlingAll()
		end,
		"ghost",
	},
})
Toggle(pPlayers, {
	Name = "Fling All Skips Friends",
	Desc = "Fling All leaves your Roblox friends alone",
	NoHud = true,
	Callback = function(on)
		State.FlingSkipFriends = on
	end,
})

Section(pPlayers, "Swarm")
local swarmToggle
swarmToggle = Toggle(pPlayers, {
	Name = "Swarm",
	KeyName = "Swarm",
	NoConfig = true,
	Desc = "Float around the selected player in a circle, even while they move",
	Callback = function(on)
		if on and not needTarget() then
			task.defer(function()
				swarmToggle.Set(false, true)
			end)
			State.Swarm = false
			return
		end
		if on then
			-- these all move you too, so they'd fight with Swarm
			for _, name in ipairs({ "Orbit Player", "Follow Player", "Sit On Head" }) do
				for _, entry in ipairs(Extra.keyToggles) do
					if entry.name == name and entry.api.Get() then
						entry.api.Set(false)
					end
				end
			end
			notify("Swarm", "Swarming " .. selectedTarget.DisplayName .. "! Press " .. (KEYBINDS.Swarm and KEYBINDS.Swarm.Name or "the switch") .. " again to stop.", 3)
		end
		State.Swarm = on
	end,
})
Extra.swarmToggle = swarmToggle
Slider(pPlayers, {
	Name = "Swarm Distance",
	Min = 3,
	Max = 40,
	Default = State.SwarmRadius,
	Suffix = " studs",
	Callback = function(v)
		State.SwarmRadius = v
	end,
})
Slider(pPlayers, {
	Name = "Swarm Speed",
	Min = 1,
	Max = 15,
	Default = State.SwarmSpeed,
	Callback = function(v)
		State.SwarmSpeed = v
	end,
})
Slider(pPlayers, {
	Name = "Swarm Height",
	Min = -5,
	Max = 20,
	Default = State.SwarmHeight,
	Suffix = " studs",
	Callback = function(v)
		State.SwarmHeight = v
	end,
})

Dropdown(pPlayers, {
	Name = "Swarm Pattern",
	Options = Extra.SWARM_PATTERNS,
	Default = State.SwarmPattern,
	Callback = function(v)
		State.SwarmPattern = v
	end,
})
Toggle(pPlayers, {
	Name = "Bee Mode While Swarming",
	Desc = "Turn into a buzzing bee with flapping wings while you swarm",
	Default = true,
	NoHud = true,
	Callback = function(on)
		State.SwarmBee = on
	end,
})


Section(pPlayers, "Target Tools")
ButtonRow(pPlayers, {
	{
		"Teleport To Random",
		function()
			Extra.teleportRandom()
		end,
	},
	{
		"Avatar Picture",
		function()
			local target = needTarget()
			if target then
				Extra.showAvatarCard(target)
			end
		end,
		"ghost",
	},
	{
		"Who's My Friend?",
		function()
			task.spawn(Extra.findFriends)
		end,
		"ghost",
	},
})
Toggle(pPlayers, {
	Name = "Line To Target",
	Desc = "A glowing line from you to your target, with the distance",
	Callback = function(on)
		State.TargetLine = on
	end,
})
Toggle(pPlayers, {
	Name = "Look At Target",
	Desc = "Your character always turns to face your target",
	Callback = function(on)
		State.LookAtTarget = on
	end,
})
Toggle(pPlayers, {
	Name = "Path Tracker",
	Desc = "Leaves dots everywhere your target walks",
	Callback = function(on)
		State.PathTracker = on
	end,
})
Toggle(pPlayers, {
	Name = "Hide Target (for you)",
	Desc = "Makes just your target invisible on your screen",
	Callback = function(on)
		State.HideTarget = on
	end,
})

Section(pPlayers, "Watch")

spectateToggle = Toggle(pPlayers, {
	Name = "Spectate",
	NoConfig = true,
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

Section(pPlayers, "Follow")
local orbitToggle, followToggle
orbitToggle = Toggle(pPlayers, {
	Name = "Orbit Player",
	NoConfig = true,
	Desc = "Circle around the selected player",
	Callback = function(on)
		if on and not needTarget() then
			task.defer(function()
				orbitToggle.Set(false, true)
			end)
			State.Orbit = false
			return
		end
		State.Orbit = on
		if not on then
			local hum = getHumanoid()
			if hum then
				hum:ChangeState(Enum.HumanoidStateType.Freefall)
			end
		end
	end,
})
Slider(pPlayers, {
	Name = "Orbit Distance",
	Min = 3,
	Max = 40,
	Default = State.OrbitRadius,
	Callback = function(v)
		State.OrbitRadius = v
	end,
})
Slider(pPlayers, {
	Name = "Orbit Speed",
	Min = 0.5,
	Max = 15,
	Step = 0.1,
	Default = State.OrbitSpeed,
	Callback = function(v)
		State.OrbitSpeed = v
	end,
})
followToggle = Toggle(pPlayers, {
	Name = "Follow Player",
	NoConfig = true,
	Desc = "Walk after the selected player wherever they go",
	Callback = function(on)
		if on and not needTarget() then
			task.defer(function()
				followToggle.Set(false, true)
			end)
			State.Follow = false
			return
		end
		State.Follow = on
	end,
})

Section(pPlayers, "More")
local infoLabel = InfoRow(pPlayers, "")
task.spawn(function()
	while infoLabel.Parent do
		local t = selectedTarget
		if t and t.Parent == Players then
			local myRoot = getRoot()
			local theirRoot = t.Character and t.Character:FindFirstChild("HumanoidRootPart")
			local where = "no character"
			if myRoot and theirRoot then
				where = math.floor((myRoot.Position - theirRoot.Position).Magnitude) .. "m away"
			end
			infoLabel.Text = string.format(
				'<font color="%s">INFO</font>  ID %d  •  account %d days old  •  %s  •  %s',
				hex(T.Accent), t.UserId, t.AccountAge, t.Team and t.Team.Name or "no team", where
			)
		else
			infoLabel.Text = "Pick a player to see their info."
		end
		task.wait(0.5)
	end
end)
Toggle(pPlayers, {
	Name = "Highlight Target",
	Desc = "Outlines the selected player so you never lose them",
	Callback = function(on)
		State.HighlightTarget = on
	end,
})
local headSitToggle
headSitToggle = Toggle(pPlayers, {
	Name = "Sit On Head",
	NoConfig = true,
	Desc = "Ride around on top of the selected player's head",
	Callback = function(on)
		if on and not needTarget() then
			task.defer(function()
				headSitToggle.Set(false, true)
			end)
			State.HeadSit = false
			return
		end
		State.HeadSit = on
		if not on then
			Extra.stopHeadSit()
		end
	end,
})
ButtonRow(pPlayers, {
	{
		"Walk To",
		function()
			local target = needTarget()
			if target then
				Extra.walkTo(target)
			end
		end,
	},
	{ "Stop Walking", Extra.stopWalk, "ghost" },
})
local camLockToggle
camLockToggle = Toggle(pPlayers, {
	Name = "Lock Camera On Player",
	NoConfig = true,
	Desc = "Your camera stays pointed at the selected player",
	Callback = function(on)
		if on and not needTarget() then
			task.defer(function()
				camLockToggle.Set(false, true)
			end)
			State.CamLock = false
			return
		end
		State.CamLock = on
	end,
})
Toggle(pPlayers, {
	Name = "Join / Leave Alerts",
	NoHud = true,
	Desc = "Get a notification when someone joins or leaves",
	Callback = function(on)
		State.JoinAlerts = on
	end,
})


Section(pPlayers, "Picking Players")
Toggle(pPlayers, {
	Name = "Middle Click To Select",
	Desc = "Middle click a player (or near them) to make them your target",
	Default = true,
	NoHud = true,
	Callback = function(on)
		State.MiddleClickSelect = on
	end,
})
ButtonRow(pPlayers, {
	{
		"Nearest",
		function()
			Extra.selectNearest()
		end,
	},
	{
		"< Previous",
		function()
			Extra.cycleTarget(-1)
		end,
		"secondary",
	},
	{
		"Next >",
		function()
			Extra.cycleTarget(1)
		end,
		"secondary",
	},
})
InfoRow(pPlayers, "Keys: [ for the previous player and ] for the next one.")

Section(pPlayers, "Player Fun")
Toggle(pPlayers, {
	Name = "Copy Their Moves",
	NoConfig = true,
	Desc = "Play the same animations and emotes your target is doing",
	Callback = function(on)
		State.CopyMoves = on
		if on and not selectedTarget then
			notify("Copy Moves", "Pick a player first, then you'll copy them.", 3)
		end
	end,
})
Toggle(pPlayers, {
	Name = "Mirror Walk",
	NoConfig = true,
	Desc = "Walk wherever your target walks, and jump when they jump",
	Callback = function(on)
		State.MirrorWalk = on
		if on and not selectedTarget then
			notify("Mirror Walk", "Pick a player first, then you'll mirror them.", 3)
		end
	end,
})
Dropdown(pPlayers, {
	Name = "Mirror Style",
	Options = { "Same Way", "Opposite Way" },
	Default = State.MirrorStyle,
	Callback = function(v)
		State.MirrorStyle = v
	end,
})
ButtonRow(pPlayers, {
	{
		"Freeze Them (for you)",
		function()
			Extra.freezeTarget()
		end,
		"secondary",
	},
	{
		"Fling Nearest",
		function()
			Extra.flingNearest()
		end,
		"danger",
	},
})
InfoRow(pPlayers, "Make them dance or wear a costume in the Animations tab.")

end

---------------------------------------------------------------------------
-- PAGE 7: WORLD
---------------------------------------------------------------------------
do
local pWorld = addTab("World", 7)

Section(pWorld, "Weather")
Dropdown(pWorld, {
	Name = "Weather",
	Options = Extra.WEATHER_TYPES,
	Default = "Clear",
	Callback = function(v)
		Extra.setWeather(v)
	end,
})
local weatherToken = 0
Slider(pWorld, {
	Name = "Weather Amount",
	Min = 20,
	Max = 200,
	Default = State.WeatherAmount,
	Suffix = "%",
	Callback = function(v)
		State.WeatherAmount = v
		weatherToken += 1
		local mine = weatherToken
		task.delay(0.3, function()
			if mine == weatherToken then
				Extra.refreshWeather()
			end
		end)
	end,
})
InfoRow(pWorld, "Weather only shows on your screen.")

Section(pWorld, "Graphics")
Toggle(pWorld, {
	Name = "Pretty Graphics",
	Desc = "Bloom, sun rays, richer colors and depth of field",
	Callback = function(on)
		Extra.setPretty(on)
	end,
})
Toggle(pWorld, {
	Name = "Night Vision",
	Desc = "See in the dark, army style",
	Callback = function(on)
		Extra.setNightVision(on)
	end,
})
Toggle(pWorld, {
	Name = "FPS Boost",
	Desc = "Plain materials, no textures or effects = more FPS",
	Callback = function(on)
		Extra.setFpsBoost(on)
	end,
})
Slider(pWorld, {
	Name = "Time Speed",
	Min = 0,
	Max = 60,
	Default = 0,
	Suffix = " h/min",
	Callback = function(v)
		State.TimeSpeed = v
	end,
})

Section(pWorld, "World Theme")
Dropdown(pWorld, {
	Name = "World Theme",
	Options = Extra.WORLD_THEMES,
	Default = "Default",
	Callback = function(v)
		Extra.setWorldTheme(v)
	end,
})
InfoRow(pWorld, "World themes only change how things look for you.")


Section(pWorld, "Build Mode (only you see it)")
Toggle(pWorld, {
	Name = "Build Mode",
	Desc = "Click to place blocks. You can stand on them!",
	Callback = function(on)
		State.BuildMode = on
	end,
})
Slider(pWorld, {
	Name = "Block Size",
	Min = 1,
	Max = 12,
	Default = State.BuildSize,
	Suffix = " studs",
	Callback = function(v)
		State.BuildSize = v
	end,
})
ColorPicker(pWorld, {
	Name = "Block Color",
	Default = State.BuildColor,
	Callback = function(c)
		State.BuildColor = c
	end,
})
Dropdown(pWorld, {
	Name = "Block Material",
	Options = Extra.BUILD_MATERIALS,
	Default = State.BuildMaterial,
	Callback = function(v)
		State.BuildMaterial = v
	end,
})
ButtonRow(pWorld, {
	{
		"Undo Block",
		function()
			Extra.undoBlock()
		end,
		"ghost",
	},
	{
		"Trampoline",
		function()
			Extra.spawnTrampoline()
		end,
	},
	{
		"Clear All",
		function()
			Extra.clearBuilds()
		end,
		"danger",
	},
})
Slider(pWorld, {
	Name = "Trampoline Power",
	Min = 40,
	Max = 300,
	Default = State.TrampolinePower,
	Callback = function(v)
		State.TrampolinePower = v
	end,
})

Section(pWorld, "Sky & Wind")
Dropdown(pWorld, {
	Name = "Gravity Preset",
	NoConfig = true,
	Options = { "Pick one...", "Earth (196.2)", "Moon (32.4)", "Mars (74.3)", "Floaty (50)", "Space (8)", "Super Heavy (400)" },
	Default = "Pick one...",
	Callback = function(v)
		local g = tonumber(string.match(v, "%(([%d%.]+)%)"))
		local gravity = Extra.getControl and Extra.getControl("Gravity")
		if g and gravity then
			gravity.Set(g)
			notify("Gravity", "Gravity set to " .. g .. ".", 2)
		end
	end,
})
Slider(pWorld, {
	Name = "Wind Strength",
	Min = 0,
	Max = 100,
	Default = 0,
	Callback = function(v)
		State.WindStrength = v
		Extra.applyWind()
	end,
})
Slider(pWorld, {
	Name = "Wind Direction",
	Min = 0,
	Max = 360,
	Default = 0,
	Suffix = "°",
	Callback = function(v)
		State.WindDirection = v
		Extra.applyWind()
	end,
})
Toggle(pWorld, {
	Name = "Custom Clouds",
	Desc = "Real 3D clouds you can change",
	Callback = function(on)
		Extra.setClouds(on)
	end,
})
Slider(pWorld, {
	Name = "Cloud Cover",
	Min = 0,
	Max = 1,
	Step = 0.05,
	Default = State.CloudCover,
	Callback = function(v)
		State.CloudCover = v
		Extra.applyClouds()
	end,
})
Slider(pWorld, {
	Name = "Cloud Density",
	Min = 0,
	Max = 1,
	Step = 0.05,
	Default = State.CloudDensity,
	Callback = function(v)
		State.CloudDensity = v
		Extra.applyClouds()
	end,
})
ColorPicker(pWorld, {
	Name = "Cloud Color",
	Default = State.CloudColor,
	Callback = function(c)
		State.CloudColor = c
		Extra.applyClouds()
	end,
})

Section(pWorld, "Water")
State.WaterTransparency = Extra.originalWater.transparency
State.WaterWaves = Extra.originalWater.waves
local waterColor = ColorPicker(pWorld, {
	Name = "Water Color",
	NoConfig = true,
	Default = Extra.originalWater.color,
	Callback = function(c)
		State.WaterColor = c
		Extra.applyWater()
	end,
})
local waterClear = Slider(pWorld, {
	Name = "Water Transparency",
	NoConfig = true,
	Min = 0,
	Max = 1,
	Step = 0.05,
	Default = Extra.originalWater.transparency,
	Callback = function(v)
		State.WaterTransparency = v
		Extra.applyWater()
	end,
})
local waterWaves = Slider(pWorld, {
	Name = "Water Waves",
	NoConfig = true,
	Min = 0,
	Max = 1,
	Step = 0.05,
	Default = Extra.originalWater.waves,
	Callback = function(v)
		State.WaterWaves = v
		Extra.applyWater()
	end,
})
ButtonRow(pWorld, {
	{
		"Reset Water",
		function()
			Extra.resetWater()
			State.WaterColor = nil
			State.WaterTransparency = Extra.originalWater.transparency
			State.WaterWaves = Extra.originalWater.waves
			waterColor.Set(Extra.originalWater.color)
			waterClear.Set(Extra.originalWater.transparency, true)
			waterWaves.Set(Extra.originalWater.waves, true)
			Extra.resetWater()
		end,
		"ghost",
	},
})

Section(pWorld, "Time")
Toggle(pWorld, {
	Name = "Freeze Time",
	NoConfig = true,
	Desc = "Everyone else stops in place and the world goes gray (only for you)",
	Callback = function(on)
		State.FreezeTime = on
	end,
})

Section(pWorld, "Builder Tools")
Toggle(pWorld, {
	Name = "Part Inspector",
	Desc = "Point at any part to see its name, path, size and more",
	Callback = function(on)
		State.Inspector = on
	end,
})
Toggle(pWorld, {
	Name = "Measure Tool",
	Desc = "Click two spots to see how far apart they are",
	Callback = function(on)
		State.Measure = on
	end,
})
Toggle(pWorld, {
	Name = "Show Coordinates",
	Desc = "Your exact position and which way you face",
	Callback = function(on)
		State.Coordinates = on
	end,
})

Section(pWorld, "Server")
local serverLabel = InfoRow(pWorld, "")
local uptimeLabel = InfoRow(pWorld, "")
task.spawn(function()
	while serverLabel.Parent do
		serverLabel.Text = string.format(
			'<font color="%s">SERVER</font>  %d / %d players  •  place %d',
			hex(T.Accent), #Players:GetPlayers(), Players.MaxPlayers, game.PlaceId
		)
		local up = math.floor(workspace.DistributedGameTime)
		local id = string.sub(game.JobId, 1, 8)
		uptimeLabel.Text = string.format(
			'<font color="%s">UPTIME</font>  %02d:%02d:%02d  •  server %s',
			hex(T.Accent), up // 3600, (up % 3600) // 60, up % 60, id ~= "" and id or "Studio"
		)
		task.wait(1)
	end
end)
ButtonRow(pWorld, {
	{
		"Rejoin",
		function()
			notify("Rejoin", "Rejoining this server...")
			local ok = pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			end)
			if not ok then
				notify("Rejoin", "Teleporting doesn't work here (it doesn't work in Studio).")
			end
		end,
		"ghost",
	},
	{
		"Join Another Server",
		function()
			notify("Server", "Finding another server...")
			local ok = pcall(function()
				TeleportService:Teleport(game.PlaceId, player)
			end)
			if not ok then
				notify("Server", "Teleporting doesn't work here (it doesn't work in Studio).")
			end
		end,
		"ghost",
	},
})
end



---------------------------------------------------------------------------
-- PAGE 8: SETTINGS
---------------------------------------------------------------------------
local computeScale, fab, FAB_DEFAULT_POS
do
local pSettings = addTab("Settings", 8)
hudRegister = false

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

local THEME_PRESETS = {
	{ "Blood Red", Color3.fromRGB(255, 36, 60), Color3.fromRGB(10, 10, 12) },
	{ "Ocean", Color3.fromRGB(0, 170, 255), Color3.fromRGB(6, 12, 22) },
	{ "Toxic", Color3.fromRGB(60, 255, 90), Color3.fromRGB(8, 14, 10) },
	{ "Purple Haze", Color3.fromRGB(170, 80, 255), Color3.fromRGB(12, 8, 20) },
	{ "Gold", Color3.fromRGB(255, 190, 40), Color3.fromRGB(16, 12, 6) },
	{ "Ice", Color3.fromRGB(140, 230, 255), Color3.fromRGB(14, 20, 28) },
	{ "Bubblegum", Color3.fromRGB(255, 105, 200), Color3.fromRGB(20, 10, 18) },
	{ "Sunset", Color3.fromRGB(255, 120, 40), Color3.fromRGB(20, 10, 12) },
	{ "Midnight", Color3.fromRGB(90, 110, 255), Color3.fromRGB(4, 4, 10) },
	{ "Light Mode", Color3.fromRGB(255, 36, 60), Color3.fromRGB(240, 240, 245) },
}
local presetNames = { "Custom" }
for _, preset in ipairs(THEME_PRESETS) do
	table.insert(presetNames, preset[1])
end
Dropdown(pSettings, {
	Name = "Theme Preset",
	NoConfig = true,
	Options = presetNames,
	Default = "Custom",
	Callback = function(v)
		for _, preset in ipairs(THEME_PRESETS) do
			if preset[1] == v then
				rainbowToggle.Set(false)
				accentPicker.Set(preset[2])
				bgPicker.Set(preset[3])
			end
		end
	end,
})


Section(pSettings, "Look")
Dropdown(pSettings, {
	Name = "Menu Font",
	Options = Extra.FONT_NAMES,
	Default = "Gotham",
	Callback = function(v)
		Extra.setFont(v)
	end,
})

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

-- (declared above) computeScale -- defined further down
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

Slider(pSettings, {
	Name = "Menu Transparency",
	Min = 0,
	Max = 60,
	Default = 0,
	Suffix = "%",
	Callback = function(v)
		Main.BackgroundTransparency = v / 100
	end,
})

Section(pSettings, "Background Effects")
Dropdown(pSettings, {
	Name = "Background Effect",
	Options = BG_EFFECTS,
	Default = Settings.BgEffect,
	Callback = function(v)
		Settings.BgEffect = v
		rebuildBgFx()
	end,
})
Slider(pSettings, {
	Name = "Effect Amount",
	Min = 10,
	Max = 120,
	Default = Settings.BgAmount,
	Callback = function(v)
		Settings.BgAmount = v
		rebuildBgFx()
	end,
})
Slider(pSettings, {
	Name = "Effect Speed",
	Min = 0.2,
	Max = 3,
	Step = 0.1,
	Default = Settings.BgSpeed,
	Suffix = "x",
	Callback = function(v)
		Settings.BgSpeed = v
	end,
})

Section(pSettings, "HUD")
Toggle(pSettings, {
	Name = "Watermark",
	Desc = "Menu name, FPS, ping and time in the top right",
	Default = true,
	Callback = function(on)
		Settings.Watermark = on
		watermark.Visible = on
	end,
})
Toggle(pSettings, {
	Name = "Active Features List",
	Desc = "Lists every feature you have turned on, in the top right",
	Default = true,
	Callback = function(on)
		Settings.ActiveList = on
		refreshActiveList()
	end,
})

Toggle(pSettings, {
	Name = "Speedometer",
	Desc = "Your speed and position at the bottom of the screen",
	Callback = function(on)
		Settings.Speedometer = on
	end,
})
Toggle(pSettings, {
	Name = "Keybinds Overlay",
	Desc = "Shows your keys on the right side, lit up when they're on",
	Callback = function(on)
		Settings.KeysOverlay = on
	end,
})


-- (declared above) fab -- the floating C button (made further down)
FAB_DEFAULT_POS = UDim2.new(0, 14, 0.5, 0)
Toggle(pSettings, {
	Name = "Blur Behind Menu",
	Desc = "Blurs the game while the menu is open",
	Default = true,
	Callback = function(on)
		Settings.MenuBlur = on
	end,
})
Toggle(pSettings, {
	Name = "UI Sounds",
	Desc = "Little click sounds when you flip switches",
	Callback = function(on)
		Settings.UISounds = on
	end,
})

ButtonRow(pSettings, {
	{
		"Center Menu",
		function()
			tween(Holder, 0.35, { Position = UDim2.fromScale(0.5, 0.5) })
		end,
		"ghost",
	},
})


Section(pSettings, "Menu Extras")
Slider(pSettings, {
	Name = "Corner Roundness",
	Min = 0,
	Max = 2,
	Step = 0.1,
	Default = 1,
	Suffix = "x",
	Callback = function(v)
		Extra.setRoundness(v)
	end,
})
Toggle(pSettings, {
	Name = "Menu Border Glow",
	Desc = "The menu's outline slowly pulses",
	Callback = function(on)
		Settings.BorderGlow = on
	end,
})
local watermarkBox = TextInput(pSettings, "Custom watermark text (leave empty for CHIN'S MENU)")
ButtonRow(pSettings, {
	{
		"Set Watermark",
		function()
			Settings.WatermarkText = string.sub(watermarkBox.Text, 1, 30)
		end,
	},
	{
		"Reset Watermark",
		function()
			Settings.WatermarkText = ""
			watermarkBox.Text = ""
		end,
		"ghost",
	},
})

Section(pSettings, "Session Stats")
local statsInfo = InfoRow(pSettings, "")
task.spawn(function()
	while statsInfo.Parent do
		if panelOpen then
			statsInfo.Text = Extra.sessionText()
		end
		task.wait(1)
	end
end)

Section(pSettings, "Quick Fixes")
local resetArmed = 0
ButtonRow(pSettings, {
	{
		"Low Performance Mode",
		function()
			for name, value in pairs({
				["Background Effect"] = "None",
				["Blur Behind Menu"] = false,
				["Rainbow Mode"] = false,
				["Pretty Graphics"] = false,
				["Weather"] = "Clear",
				["Avatar Particles"] = false,
				["Footprints"] = false,
				["Player Trails"] = false,
			}) do
				local c = Extra.getControl and Extra.getControl(name)
				if c then
					c.Set(value)
				end
			end
			notify("Performance", "Turned off the heavy effects. The game should run smoother now.", 3)
		end,
		"ghost",
	},
	{
		"Reset Everything",
		function()
			if os.clock() - resetArmed > 3 then
				resetArmed = os.clock()
				notify("Reset Everything", "Press it again within 3 seconds to reset every setting.", 3)
				return
			end
			resetArmed = 0
			Extra.resetAllControls()
			notify("Reset Everything", "Every switch and slider is back to how it started.", 3)
		end,
		"danger",
	},
})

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
KeybindRow(pSettings, "Dash", "Dash")
KeybindRow(pSettings, "Zoom", "Zoom (hold)")
KeybindRow(pSettings, "Panic", "Panic (turns everything off)")
KeybindRow(pSettings, "Sprint", "Sprint (hold)")
KeybindRow(pSettings, "Blink", "Blink")
KeybindRow(pSettings, "HideAll", "Hide Everything (screenshots)")
KeybindRow(pSettings, "Swarm", "Swarm (selected player)")
KeybindRow(pSettings, "Grapple", "Grapple Hook (hold)")
KeybindRow(pSettings, "Fireball", "Throw Fireball")
KeybindRow(pSettings, "CommandBar", "Command Bar")
KeybindRow(pSettings, "GroundPound", "Ground Pound")
KeybindRow(pSettings, "Rewind", "Rewind (hold)")
KeybindRow(pSettings, "ChargeJump", "Charge Jump (hold)")
KeybindRow(pSettings, "Flip", "Flip (Shift = front flip)")
KeybindRow(pSettings, "Slide", "Power Slide")
KeybindRow(pSettings, "NextTarget", "Next Player")
KeybindRow(pSettings, "PrevTarget", "Previous Player")
KeybindRow(pSettings, "EmoteToggle", "Play / Stop Last Emote")
KeybindRow(pSettings, "EmoteRandom", "Random Emote")


InfoRow(pSettings, "Click a key box, then press the new key. Press <b>X</b> or Backspace to unbind it. Esc cancels.")

Section(pSettings, "Mod Keybinds")
InfoRow(pSettings, "Give any feature its own key. Pressing it flips that switch on or off, just like Fly.")
ButtonRow(pSettings, {
	{
		"Unbind All Mod Keys",
		function()
			local count = Extra.unbindModKeys()
			notify("Keybinds", "Unbound " .. count .. " keys.", 3)
		end,
		"danger",
	},
	{
		"Reset All Keys",
		function()
			Extra.resetKeybinds()
			notify("Keybinds", "Every key is back to default.", 3)
		end,
		"ghost",
	},
})
do
	local TAB_ORDER = { "Movement", "Combat", "Visuals", "Fun", "Players", "World" }
	local shown = { Fly = true, Noclip = true, Freecam = true, Swarm = true }
	for _, tabName in ipairs(TAB_ORDER) do
		local tab = Extra.tabs[tabName]
		local first = true
		for _, entry in ipairs(Extra.keyToggles) do
			if tab and entry.page == tab.Page and not shown[entry.keyName] then
				if first then
					first = false
					Section(pSettings, tabName .. " Keys")
				end
				shown[entry.keyName] = true
				KeybindRow(pSettings, entry.keyName, entry.name)
			end
		end
	end
	-- anything that didn't land in a tab above
	local first = true
	for _, entry in ipairs(Extra.keyToggles) do
		if not shown[entry.keyName] then
			if first then
				first = false
				Section(pSettings, "Other Keys")
			end
			shown[entry.keyName] = true
			KeybindRow(pSettings, entry.keyName, entry.name)
		end
	end
end

InfoRow(pSettings, "Click a key box, then press a key.  Backspace = no key,  Esc = cancel.")

Section(pSettings, "Config")
local configBox = TextInput(pSettings, "Your config code shows up here. Paste one in to load it.")
ButtonRow(pSettings, {
	{
		"Save Config",
		function()
			configBox.Text = Extra.exportConfig()
			notify("Config", "Click the box, press Ctrl+A then Ctrl+C to copy your code.", 6)
		end,
	},
	{
		"Load Config",
		function()
			if Extra.importConfig(configBox.Text) then
				refreshAllKeys()
				notify("Config", "Config loaded!")
			else
				notify("Config", "That doesn't look like a CHIN'S MENU config code.")
			end
		end,
		"ghost",
	},
})
InfoRow(pSettings, "Settings reset when you rejoin. Keep your code somewhere and paste it back in.")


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
end

---------------------------------------------------------------------------
-- PAGE 9: CREDITS
---------------------------------------------------------------------------
local card
do
local pCredits = addTab("Credits", 9)

card = create("Frame", {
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
Section(pCredits, "Chin's Avatars")
Extra.avatarShowcase(pCredits)

end

---------------------------------------------------------------------------
-- FLOATING "C" BUTTON
---------------------------------------------------------------------------
local fabGradient, fabStroke
do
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
fabGradient = accentGradient(45)
fabGradient.Parent = fab
fabStroke = stroke("AccentGlow", 2, 0.4)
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
end

---------------------------------------------------------------------------
-- OPEN / CLOSE / MINIMIZE
---------------------------------------------------------------------------
local setOpen
do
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

function setOpen(open)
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
end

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
		local key = input.KeyCode
		-- every feature switch with a key (Fly, Noclip, Freecam, Swarm and anything you bound)
		for _, entry in ipairs(Extra.keyToggles) do
			if KEYBINDS[entry.keyName] == key then
				entry.api.Set(not entry.api.Get())
			end
		end
		if KEYBINDS.Grapple and key == KEYBINDS.Grapple then
			if State.GrappleHook then
				Extra.startGrapple()
			end
		elseif KEYBINDS.Fireball and key == KEYBINDS.Fireball then
			Extra.fireball(true)
		elseif KEYBINDS.CommandBar and key == KEYBINDS.CommandBar then
			task.spawn(Extra.openCommandBar)
		elseif KEYBINDS.GroundPound and key == KEYBINDS.GroundPound then
			if State.GroundPound then
				Extra.groundPound()
			end
		elseif KEYBINDS.Rewind and key == KEYBINDS.Rewind then
			Extra.startRewind()
		elseif KEYBINDS.Dash and input.KeyCode == KEYBINDS.Dash then
			dash()
		elseif KEYBINDS.Zoom and input.KeyCode == KEYBINDS.Zoom then
			setZoom(true)
		elseif KEYBINDS.Panic and input.KeyCode == KEYBINDS.Panic then
			panic()
		elseif KEYBINDS.Blink and input.KeyCode == KEYBINDS.Blink then
			Extra.blink()
		elseif KEYBINDS.HideAll and input.KeyCode == KEYBINDS.HideAll then
			gui.Enabled = not gui.Enabled
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not State.Freecam then
		local ctrl = keyDown(Enum.KeyCode.LeftControl) or keyDown(Enum.KeyCode.RightControl)
		local alt = keyDown(Enum.KeyCode.LeftAlt) or keyDown(Enum.KeyCode.RightAlt)
		if State.CtrlClickTP and ctrl then
			teleportGunFire(UserInputService:GetMouseLocation())
		elseif State.ClickWalk and alt then
			Extra.clickWalk()
		elseif State.BuildMode then
			Extra.buildAt()
		elseif State.Deleter then
			deletePart()
		elseif State.TeleportGun then
			teleportGunFire(UserInputService:GetMouseLocation())
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if KEYBINDS.Zoom and input.KeyCode == KEYBINDS.Zoom then
		setZoom(false)
	end
	if KEYBINDS.Grapple and input.KeyCode == KEYBINDS.Grapple then
		Extra.stopGrapple()
	end
	if KEYBINDS.Rewind and input.KeyCode == KEYBINDS.Rewind then
		Extra.stopRewind()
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
do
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
	if State.Trail then
		startTrail()
	end
	if State.AirWalk then
		setAirWalk(true)
	end
	if State.Flop then
		setFlop(true)
	end
	lastSafeSpot = nil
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
end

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
		updateBgFx(dt, clock)
	end
	if statTimer >= 0.5 then
		local fps = math.floor(frames / statTimer + 0.5)
		local ping = math.floor(player:GetNetworkPing() * 1000 + 0.5)
		statsLabel.Text = "FPS " .. fps .. "  •  PING " .. ping .. "ms"
		if Settings.Watermark then
			watermarkText.Text = string.format(
				'<font color="%s">%s</font> %s  <font color="%s">|</font>  %d FPS  <font color="%s">|</font>  %dms  <font color="%s">|</font>  %s',
				hex(T.Accent),
				Settings.WatermarkText ~= "" and Extra.richSafe(Settings.WatermarkText) or MENU_NAME_1,
				Settings.WatermarkText ~= "" and "" or MENU_NAME_2,
				hex(T.Dim), fps, hex(T.Dim), ping, hex(T.Dim), os.date("%H:%M")
			)
		end
		frames, statTimer = 0, 0
	end
end)

---------------------------------------------------------------------------
-- START
---------------------------------------------------------------------------
refreshAllKeys()
setCrosshairStyle(Settings.CrosshairStyle, Settings.CrosshairSize)
Extra.tagFonts()
rebuildBgFx()
refreshActiveList()
renderTargetLabel()
updatePlayerCount()
selectTab("Movement")
setOpen(true)
Extra.soundsReady = true
notify(MENU_NAME_1 .. " " .. MENU_NAME_2, "Loaded! Made by " .. CREATOR .. ".", 5)
