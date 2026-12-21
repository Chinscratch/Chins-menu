--[[
	=====================================================================
	  CHIN'S MENU
	=====================================================================
	One LocalScript. It builds the whole menu by itself.

	CONTROLS:
	  RightShift ......... show / hide the panel (or tap the red "C" button)
	  F .................. fly on / off
	  N .................. noclip on / off
	  While flying ....... WASD to move, Space / E up, Ctrl / Q down
	  Ctrl + Click ....... teleport (when Click Teleport is on)
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local StarterPlayer = game:GetService("StarterPlayer")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

---------------------------------------------------------------------------
-- SETTINGS  (change these if you want)
---------------------------------------------------------------------------
local RANK_NAME = "ADMIN" -- the little red tag next to the title

local KEYBINDS = {
	TogglePanel = Enum.KeyCode.RightShift,
	Fly = Enum.KeyCode.F, -- set to nil to turn off the hotkey
	Noclip = Enum.KeyCode.N, -- set to nil to turn off the hotkey
}

local PANEL_W, PANEL_H = 660, 450

local T = {
	Bg = Color3.fromRGB(10, 10, 12),
	BgTint = Color3.fromRGB(26, 6, 10),
	Row = Color3.fromRGB(20, 20, 24),
	RowHover = Color3.fromRGB(30, 22, 26),
	Stroke = Color3.fromRGB(42, 28, 32),
	Red = Color3.fromRGB(255, 36, 60),
	RedGlow = Color3.fromRGB(255, 90, 105),
	RedDark = Color3.fromRGB(120, 0, 18),
	Off = Color3.fromRGB(42, 42, 50),
	Text = Color3.fromRGB(238, 238, 242),
	SubText = Color3.fromRGB(150, 140, 146),
	Dim = Color3.fromRGB(85, 75, 80),
	White = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold,
	FontMed = Enum.Font.GothamMedium,
	FontReg = Enum.Font.Gotham,
}

---------------------------------------------------------------------------
-- STATE
---------------------------------------------------------------------------
local DEFAULT_WALKSPEED = StarterPlayer.CharacterWalkSpeed
local DEFAULT_JUMPHEIGHT = StarterPlayer.CharacterJumpHeight
local DEFAULT_GRAVITY = workspace.Gravity
local DEFAULT_FOV = camera.FieldOfView

local State = {
	Fly = false,
	FlySpeed = 80,
	Noclip = false,
	InfJump = false,
	ClickTP = false,
	WalkSpeed = DEFAULT_WALKSPEED,
	JumpHeight = DEFAULT_JUMPHEIGHT,
	ESP = false,
	ESPNames = false,
	Tracers = false,
	TeamColors = false,
	Fullbright = false,
	Spectate = false,
}
local walkTouched, jumpTouched = false, false
local selectedTarget = nil

-- toggles we need to flip from other places (filled in later)
local flyToggle, noclipToggle, spectateToggle

---------------------------------------------------------------------------
-- UI HELPERS
---------------------------------------------------------------------------
local function create(className, props, children)
	local obj = Instance.new(className)
	local parent
	if props then
		for k, v in pairs(props) do
			if k == "Parent" then
				parent = v
			else
				obj[k] = v
			end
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

local function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function round()
	return create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function stroke(color, thickness, transparency)
	return create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function redGradient(rotation)
	return create("UIGradient", {
		Rotation = rotation or 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, T.Red),
			ColorSequenceKeypoint.new(1, T.RedDark),
		}),
	})
end

local function label(props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or T.Font
	props.TextColor3 = props.TextColor3 or T.Text
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return create("TextLabel", props)
end

local function isClick(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

---------------------------------------------------------------------------
-- SCREEN GUI + NOTIFICATIONS
---------------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "ChinsMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 50
gui.Parent = player:WaitForChild("PlayerGui")

local tracerLayer = create("Frame", {
	Name = "Tracers",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 0,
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
local function notify(title, text, duration)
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
	}, { corner(10), stroke(T.RedDark, 1, 0) })
	create("Frame", {
		Position = UDim2.fromOffset(9, 10),
		Size = UDim2.new(0, 4, 1, -20),
		BackgroundColor3 = T.White,
		BorderSizePixel = 0,
		Parent = card,
	}, { corner(2), redGradient(90) })
	label({
		Text = string.upper(tostring(title)),
		TextSize = 13,
		TextColor3 = T.Red,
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
		BackgroundColor3 = T.Red,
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

---------------------------------------------------------------------------
-- FLY
---------------------------------------------------------------------------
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

local function getMoveVector()
	if controls then
		local ok, vec = pcall(function()
			return controls:GetMoveVector()
		end)
		if ok and vec then
			return vec
		end
	end
	-- backup: read the keyboard ourselves
	local v = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then v += Vector3.new(0, 0, -1) end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then v += Vector3.new(0, 0, 1) end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then v += Vector3.new(-1, 0, 0) end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then v += Vector3.new(1, 0, 0) end
	return v
end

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

	local attachment = create("Attachment", { Name = "CMP_Fly", Parent = root })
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
		local move = getMoveVector()

		local up = 0
		if not UserInputService:GetFocusedTextBox() then
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
				up += 1
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
				up -= 1
			end
		end
		if hum.Jump then -- mobile jump button
			up = 1
		end

		local dir = cf.RightVector * move.X + cf.LookVector * -move.Z + Vector3.yAxis * up
		if dir.Magnitude > 1 then
			dir = dir.Unit
		end
		current = current:Lerp(dir * State.FlySpeed, math.clamp(dt * 8, 0, 1))
		velocity.VectorVelocity = current

		-- face where the camera looks, and lean forward while moving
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
local changedParts = setmetatable({}, { __mode = "k" })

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
local ESP = {} -- [Player] = { Highlight, Tag, Info, HP, Tracer }

local function espOn()
	return State.ESP or State.ESPNames or State.Tracers
end

local function espColor(plr)
	if State.TeamColors and plr.Team then
		return plr.TeamColor.Color
	end
	return T.Red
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
			Name = "CMP_ESP",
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
				Name = "CMP_Tag",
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
				e.HP.BackgroundColor3 = T.Red:Lerp(Color3.fromRGB(80, 255, 120), pct)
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
-- SPECTATE
---------------------------------------------------------------------------
local function updateSpectate()
	local subject
	if State.Spectate and selectedTarget and selectedTarget.Character then
		subject = selectedTarget.Character:FindFirstChildOfClass("Humanoid")
	end
	camera.CameraSubject = subject or getHumanoid()
end

---------------------------------------------------------------------------
-- MAIN WINDOW
---------------------------------------------------------------------------
local Holder = create("Frame", {
	Name = "Holder",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(PANEL_W, PANEL_H),
	BackgroundTransparency = 1,
	ZIndex = 10,
	Parent = gui,
})
local windowScale = create("UIScale", { Parent = Holder })

-- soft red glow behind the window
for i, cfg in ipairs({ { 4, 0.82 }, { 12, 0.9 }, { 24, 0.95 } }) do
	create("Frame", {
		Name = "Glow" .. i,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, cfg[1] * 2, 1, cfg[1] * 2),
		BackgroundColor3 = T.Red,
		BackgroundTransparency = cfg[2],
		BorderSizePixel = 0,
		ZIndex = 0,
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
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, T.Bg),
			ColorSequenceKeypoint.new(0.6, T.Bg),
			ColorSequenceKeypoint.new(1, T.BgTint),
		}),
	}),
})

local mainStroke = create("UIStroke", {
	Thickness = 2,
	Color = T.White,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Parent = Main,
})
local strokeGradient = create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, T.RedDark),
		ColorSequenceKeypoint.new(0.5, T.RedGlow),
		ColorSequenceKeypoint.new(1, T.RedDark),
	}),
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
}, { corner(8), redGradient(45) })
local logoStroke = stroke(T.RedGlow, 2, 0.5)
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
	Size = UDim2.fromOffset(320, 20),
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
	Text = "CHIN'S",
	TextSize = 19,
	TextColor3 = T.White,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 20),
	LayoutOrder = 1,
	Parent = titleRow,
})
create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, T.RedGlow),
		ColorSequenceKeypoint.new(1, T.Red),
	}),
	Parent = titleText,
})
label({
	Text = "MENU",
	TextSize = 19,
	TextColor3 = T.Text,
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
	redGradient(0),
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
	TextColor3 = T.SubText,
	Position = UDim2.fromOffset(60, 32),
	Size = UDim2.fromOffset(320, 14),
	Parent = Topbar,
})

local function topButton(text, xOffset)
	local b = create("TextButton", {
		Text = text,
		Font = T.Font,
		TextSize = 16,
		TextColor3 = T.SubText,
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, xOffset, 0, 13),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = T.Row,
		Parent = Topbar,
	}, { corner(8) })
	local s = stroke(T.Stroke, 1, 0)
	s.Parent = b
	b.MouseEnter:Connect(function()
		tween(b, 0.2, { BackgroundColor3 = T.RedDark, TextColor3 = T.White })
		tween(s, 0.2, { Color = T.Red })
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.2, { BackgroundColor3 = T.Row, TextColor3 = T.SubText })
		tween(s, 0.2, { Color = T.Stroke })
	end)
	return b
end
local closeButton = topButton("×", -14)
local minimizeButton = topButton("–", -52)

-- red line under the top bar that fades at both ends
create("Frame", {
	Position = UDim2.fromOffset(0, 56),
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = T.Red,
	BorderSizePixel = 0,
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

-- drag the window by the top bar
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
	BackgroundColor3 = T.Stroke,
	BorderSizePixel = 0,
	Parent = Sidebar,
})
local tabList = create("Frame", {
	Position = UDim2.fromOffset(10, 12),
	Size = UDim2.new(1, -20, 1, -70),
	BackgroundTransparency = 1,
	Parent = Sidebar,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
})
label({
	Text = KEYBINDS.TogglePanel.Name:upper() .. "  •  TOGGLE",
	TextSize = 10,
	TextColor3 = T.Dim,
	Position = UDim2.new(0, 18, 1, -46),
	Size = UDim2.new(1, -28, 0, 14),
	Parent = Sidebar,
})
local statsLabel = label({
	Text = "FPS --  •  PING --",
	Font = T.FontMed,
	TextSize = 10,
	TextColor3 = T.SubText,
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
		ScrollBarImageColor3 = T.Red,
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

local function selectTab(name)
	currentTab = name
	for tabName, tab in pairs(tabs) do
		local selected = tabName == name
		tab.Page.Frame.Visible = selected
		tween(tab.Button, 0.25, { BackgroundTransparency = selected and 0.8 or 1 })
		tween(tab.Label, 0.25, { TextColor3 = selected and T.White or T.SubText })
		tween(tab.Num, 0.25, { TextColor3 = selected and T.Red or T.Dim })
		tween(tab.Bar, 0.35, { Size = UDim2.new(0, 3, 0, selected and 20 or 0) }, Enum.EasingStyle.Back)
	end
	local frame = tabs[name].Page.Frame
	frame.Position = UDim2.fromOffset(18, 0)
	tween(frame, 0.35, { Position = UDim2.fromOffset(0, 0) })
end

local function addTab(name, index)
	local page = newPage()
	local button = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = T.Red,
		BackgroundTransparency = 1,
		LayoutOrder = index,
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
		BackgroundColor3 = T.Red,
		BorderSizePixel = 0,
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
		TextColor3 = T.Red,
		Position = UDim2.fromOffset(2, 4),
		Size = UDim2.new(1, 0, 0, 14),
		Parent = frame,
	})
	create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 2, 1, 0),
		Size = UDim2.new(1, -2, 0, 1),
		BackgroundColor3 = T.Red,
		BorderSizePixel = 0,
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
		BackgroundColor3 = T.Row,
		BorderSizePixel = 0,
		LayoutOrder = page:Next(),
		Parent = page.Frame,
	}, { corner(8) })
	if clickable then
		row.Text = ""
		row.AutoButtonColor = false
	end
	local s = stroke(T.Stroke, 1, 0)
	s.Parent = row
	row.MouseEnter:Connect(function()
		tween(row, 0.2, { BackgroundColor3 = T.RowHover })
	end)
	row.MouseLeave:Connect(function()
		tween(row, 0.2, { BackgroundColor3 = T.Row })
	end)
	return row, s
end

-- TOGGLE: { Name, Desc, Key, Default, Callback }
local function Toggle(page, opts)
	local height = opts.Desc and 52 or 40
	local row, rowStroke = Row(page, height, true)
	local state = false

	local accent = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, 3, 0, 0),
		BackgroundColor3 = T.Red,
		BorderSizePixel = 0,
		Parent = row,
	}, { corner(2) })

	local title = label({
		Text = opts.Name,
		TextSize = 14,
		Position = UDim2.fromOffset(14, opts.Desc and 9 or 0),
		Size = UDim2.new(1, -110, 0, opts.Desc and 18 or height),
		Parent = row,
	})
	if opts.Desc then
		label({
			Text = opts.Desc,
			Font = T.FontMed,
			TextSize = 11,
			TextColor3 = T.SubText,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(14, 28),
			Size = UDim2.new(1, -110, 0, 14),
			Parent = row,
		})
	end
	if opts.Key then
		create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -66, 0.5, 0),
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = T.Bg,
			Parent = row,
		}, {
			corner(5),
			stroke(T.Stroke, 1, 0),
			create("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }),
			label({
				Text = opts.Key.Name:upper(),
				TextSize = 10,
				TextColor3 = T.SubText,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromScale(0, 1),
			}),
		})
	end

	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(44, 22),
		BackgroundColor3 = T.Off,
		Parent = row,
	}, { round() })
	local fill = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.White,
		BackgroundTransparency = 1,
		Parent = track,
	}, { round(), redGradient(0) })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.fromRGB(190, 190, 196),
		ZIndex = 2,
		Parent = track,
	}, { round() })
	local knobGlow = create("UIStroke", { Color = T.RedGlow, Thickness = 3, Transparency = 1, Parent = knob })

	local api = {}
	local function render()
		local t = 0.28
		tween(fill, t, { BackgroundTransparency = state and 0 or 1 })
		tween(knob, t, {
			Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = state and T.White or Color3.fromRGB(190, 190, 196),
		}, Enum.EasingStyle.Back)
		tween(knobGlow, t, { Transparency = state and 0.55 or 1 })
		tween(accent, t, { Size = UDim2.new(0, 3, state and 0.6 or 0, 0) }, Enum.EasingStyle.Back)
		tween(rowStroke, t, { Color = state and T.RedDark or T.Stroke })
		tween(title, t, { TextColor3 = state and T.White or T.Text })
	end

	function api.Set(value, silent)
		value = value == true
		if value == state then
			return
		end
		state = value
		render()
		if not silent and opts.Callback then
			task.spawn(opts.Callback, state)
		end
	end
	function api.Get()
		return state
	end

	row.Activated:Connect(function()
		api.Set(not state)
	end)
	if opts.Default then
		api.Set(true)
	end
	return api
end

-- SLIDER: { Name, Min, Max, Default, Step, Suffix, Callback }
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
		BackgroundColor3 = T.Bg,
		Text = "",
		Font = T.Font,
		TextSize = 12,
		TextColor3 = T.Red,
		ClearTextOnFocus = false,
		Parent = row,
	}, { corner(6) })
	local boxStroke = stroke(T.Stroke, 1, 0)
	boxStroke.Parent = valueBox

	local track = create("Frame", {
		Position = UDim2.new(0, 14, 0, 42),
		Size = UDim2.new(1, -28, 0, 6),
		BackgroundColor3 = T.Off,
		Parent = row,
	}, { round() })
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = T.White,
		Parent = track,
	}, { round(), redGradient(0) })
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = T.White,
		ZIndex = 3,
		Parent = track,
	}, { round() })
	local knobStroke = create("UIStroke", { Color = T.Red, Thickness = 2, Parent = knob })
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
			slideTo(input.Position.X)
			tween(knob, 0.15, { Size = UDim2.fromOffset(20, 20) }, Enum.EasingStyle.Back)
			tween(knobStroke, 0.15, { Thickness = 4, Color = T.RedGlow })
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and isMove(input) then
			slideTo(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if sliding and isClick(input) then
			sliding = false
			tween(knob, 0.2, { Size = UDim2.fromOffset(14, 14) })
			tween(knobStroke, 0.2, { Thickness = 2, Color = T.Red })
		end
	end)

	valueBox.Focused:Connect(function()
		tween(boxStroke, 0.2, { Color = T.Red })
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

-- BUTTON styles: "primary" (red), "danger" (outlined red), "ghost" (dark)
local function makeButton(parent, text, callback, style, size, order)
	style = style or "primary"
	local primary = style == "primary"
	local danger = style == "danger"

	local btn = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = size or UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = primary and Color3.fromRGB(215, 215, 215) or T.Row,
		ClipsDescendants = true,
		LayoutOrder = order or 0,
		Parent = parent,
	}, { corner(8) })
	if primary then
		redGradient(0).Parent = btn
	end
	local s = stroke(danger and T.Red or (primary and T.RedGlow or T.Stroke), 1, primary and 1 or (danger and 0.4 or 0))
	s.Parent = btn
	local btnScale = create("UIScale", { Parent = btn })
	local txt = label({
		Text = text,
		TextSize = 13,
		TextColor3 = danger and T.Red or T.White,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
		Parent = btn,
	})

	btn.MouseEnter:Connect(function()
		if primary then
			tween(btn, 0.2, { BackgroundColor3 = T.White })
			tween(s, 0.2, { Transparency = 0.2 })
		elseif danger then
			tween(btn, 0.2, { BackgroundColor3 = T.RedDark })
			tween(txt, 0.2, { TextColor3 = T.White })
			tween(s, 0.2, { Transparency = 0 })
		else
			tween(s, 0.2, { Color = T.Red })
		end
	end)
	btn.MouseLeave:Connect(function()
		tween(btnScale, 0.15, { Scale = 1 })
		if primary then
			tween(btn, 0.2, { BackgroundColor3 = Color3.fromRGB(215, 215, 215) })
			tween(s, 0.2, { Transparency = 1 })
		elseif danger then
			tween(btn, 0.2, { BackgroundColor3 = T.Row })
			tween(txt, 0.2, { TextColor3 = T.Red })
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

-- several buttons side by side: { {text, callback, style}, ... }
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
		PlaceholderColor3 = T.Dim,
		Font = T.FontMed,
		TextSize = 13,
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Parent = row,
	})
	box.Focused:Connect(function()
		tween(rowStroke, 0.2, { Color = T.Red })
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
		TextColor3 = T.SubText,
		RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Parent = row,
	})
end

---------------------------------------------------------------------------
-- PAGE 1: MOVEMENT
---------------------------------------------------------------------------
local pMove = addTab("Movement", 1)

Section(pMove, "Flight")
flyToggle = Toggle(pMove, {
	Name = "Fly",
	Desc = "WASD to move  •  Space / E up  •  Ctrl / Q down",
	Key = KEYBINDS.Fly,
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
	Key = KEYBINDS.Noclip,
	Callback = function(on)
		State.Noclip = on
		setNoclip(on)
	end,
})
local infJumpToggle = Toggle(pMove, {
	Name = "Infinite Jump",
	Desc = "Jump again while in the air",
	Callback = function(on)
		State.InfJump = on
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
local clickTpToggle = Toggle(pMove, {
	Name = "Click Teleport",
	Desc = "Hold Ctrl and click anywhere to teleport there",
	Callback = function(on)
		State.ClickTP = on
	end,
})
ButtonRow(pMove, {
	{
		"Reset All Movement",
		function()
			flyToggle.Set(false)
			noclipToggle.Set(false)
			infJumpToggle.Set(false)
			clickTpToggle.Set(false)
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
-- PAGE 2: VISUALS
---------------------------------------------------------------------------
local pVis = addTab("Visuals", 2)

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
	Desc = "Color ESP by team instead of red",
	Callback = function(on)
		State.TeamColors = on
		refreshESP()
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
	Name = "Field of View",
	Min = 30,
	Max = 120,
	Default = DEFAULT_FOV,
	Callback = function(v)
		camera.FieldOfView = v
	end,
})

---------------------------------------------------------------------------
-- PAGE 3: WORLD
---------------------------------------------------------------------------
local pWorld = addTab("World", 3)

Section(pWorld, "Lighting")
Slider(pWorld, {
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

Section(pWorld, "Game")
ButtonRow(pWorld, {
	{
		"Rejoin",
		function()
			notify("Rejoin", "Rejoining the game...")
			local ok = pcall(function()
				TeleportService:Teleport(game.PlaceId, player)
			end)
			if not ok then
				notify("Rejoin", "Rejoin doesn't work in Studio. Try it in the real game.")
			end
		end,
		"ghost",
	},
})

---------------------------------------------------------------------------
-- PAGE 4: PLAYERS
---------------------------------------------------------------------------
local pPlayers = addTab("Players", 4)
local playerCount = InfoRow(pPlayers, "")
local function updateServerInfo()
	playerCount.Text = "PLAYERS:  <font color=\"#ffffff\">" .. #Players:GetPlayers() .. " / " .. Players.MaxPlayers .. "</font>"
end


Section(pPlayers, "Pick a player")
local searchBox = TextInput(pPlayers, "Search players...")
local targetLabel = InfoRow(pPlayers, "TARGET:  <font color=\"#ff243c\">nobody selected</font>")

local listRow = Row(pPlayers, 176, false)
local playerList = create("ScrollingFrame", {
	Position = UDim2.fromOffset(6, 6),
	Size = UDim2.new(1, -12, 1, -12),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = T.Red,
	Parent = listRow,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.Name }),
	create("UIPadding", { PaddingRight = UDim.new(0, 6) }),
})

local entries = {} -- [Player] = { Button, Stroke }

local function setTarget(plr)
	selectedTarget = plr
	for p, entry in pairs(entries) do
		local selected = p == plr
		tween(entry.Stroke, 0.2, { Color = selected and T.Red or T.Stroke })
		tween(entry.Button, 0.2, { BackgroundColor3 = selected and Color3.fromRGB(45, 10, 18) or T.Bg })
	end
	if plr then
		targetLabel.Text = "TARGET:  <font color=\"#ffffff\">" .. plr.DisplayName .. "</font>  <font color=\"#55494e\">@" .. plr.Name .. "</font>"
	else
		targetLabel.Text = "TARGET:  <font color=\"#ff243c\">nobody selected</font>"
	end
	if State.Spectate then
		updateSpectate()
	end
end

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
	local s = stroke(T.Stroke, 1, 0)
	s.Parent = button
	local avatar = create("ImageLabel", {
		Position = UDim2.fromOffset(6, 5),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = T.Row,
		Image = "",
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
		TextColor3 = T.SubText,
		Position = UDim2.fromOffset(42, 20),
		Size = UDim2.new(1, -50, 0, 14),
		Parent = button,
	})
	button.MouseEnter:Connect(function()
		if selectedTarget ~= plr then
			tween(s, 0.15, { Color = T.RedDark })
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
		"Teleport To Player",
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
-- FLOATING "C" BUTTON (great for phones)
---------------------------------------------------------------------------
local fab = create("TextButton", {
	Text = "",
	AutoButtonColor = false,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 14, 0.5, 0),
	Size = UDim2.fromOffset(46, 46),
	BackgroundColor3 = T.White,
	ZIndex = 40,
	Parent = gui,
}, { round() })
local fabGradient = redGradient(45)
fabGradient.Parent = fab
local fabStroke = stroke(T.RedGlow, 2, 0.4)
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
local panelOpen = false
local minimized = false
local baseScale = 1

local function computeScale()
	local vp = camera.ViewportSize
	baseScale = math.clamp(math.min((vp.X - 24) / PANEL_W, (vp.Y - 24) / PANEL_H), 0.45, 1)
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
	notify("Menu hidden", "Press " .. KEYBINDS.TogglePanel.Name .. " or tap the C button to open it again.")
end)
minimizeButton.Activated:Connect(function()
	setMinimized(not minimized)
end)
fab.Activated:Connect(function()
	setOpen(not panelOpen)
end)

local viewportConn
local function watchCamera()
	if viewportConn then
		viewportConn:Disconnect()
	end
	viewportConn = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		computeScale()
		if panelOpen then
			windowScale.Scale = baseScale
		end
	end)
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
	if UserInputService:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == KEYBINDS.TogglePanel then
		setOpen(not panelOpen)
		return
	end
	if gameProcessed then
		return
	end

	if KEYBINDS.Fly and input.KeyCode == KEYBINDS.Fly then
		flyToggle.Set(not flyToggle.Get())
	elseif KEYBINDS.Noclip and input.KeyCode == KEYBINDS.Noclip then
		noclipToggle.Set(not noclipToggle.Get())
	elseif
		State.ClickTP
		and input.UserInputType == Enum.UserInputType.MouseButton1
		and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl))
	then
		local root = getRoot()
		if root and player.Character then
			local pos = mouse.Hit.Position + Vector3.new(0, 3, 0)
			player.Character:PivotTo(CFrame.new(pos) * root.CFrame.Rotation)
		end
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
	task.wait(0.1)
	applyMovement()
	if State.Fly then
		startFly()
	end
	if State.Spectate then
		task.wait(0.2)
		updateSpectate()
	end
	hum.Died:Connect(function()
		stopFly()
	end)
end
player.CharacterAdded:Connect(onMyCharacter)
if player.Character then
	task.spawn(onMyCharacter, player.Character)
end

local function hookPlayer(plr)
	addEntry(plr)
	updateServerInfo()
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
	task.defer(updateServerInfo)
end)

---------------------------------------------------------------------------
-- ANIMATIONS (spinning border, pulsing glow, FPS counter)
---------------------------------------------------------------------------
local clock, frames, statTimer = 0, 0, 0
RunService.RenderStepped:Connect(function(dt)
	clock += dt
	frames += 1
	statTimer += dt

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
selectTab("Movement")
setOpen(true)
notify("Chin's Menu", "Loaded! Press " .. KEYBINDS.TogglePanel.Name .. " to show/hide.", 5)
