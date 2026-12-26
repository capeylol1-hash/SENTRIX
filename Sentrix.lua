-- Put this in StarterGui (or StarterPlayer > StarterPlayerScripts) as a LocalScript named "Sentrix"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local _lp = Players.LocalPlayer
local _pg = _lp:WaitForChild("PlayerGui")

--------------------------------------------------------------------
-- FX RECEIVER (fling / blind sent by an admin through the server)
-- Merged in here so no separate LocalScript is needed. It keeps
-- working even after "Close Menu" is pressed.
--------------------------------------------------------------------
task.spawn(function()
	local fx = ReplicatedStorage:WaitForChild("SentrixFX", 30)
	if not fx then
		return
	end

	local blindGui = nil
	local function clearBlind()
		if blindGui then
			blindGui:Destroy()
			blindGui = nil
		end
	end

	fx.OnClientEvent:Connect(function(action, arg)
		if action == "Fling" then
			local char = _lp.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			if not root then
				return
			end
			if humanoid then
				humanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
			end
			local angle = math.random() * math.pi * 2
			local push = Vector3.new(math.cos(angle) * 450, 300, math.sin(angle) * 450)
			for _ = 1, 6 do
				root.AssemblyLinearVelocity = push
				root.AssemblyAngularVelocity = Vector3.new(
					math.random(-60, 60), math.random(-60, 60), math.random(-60, 60)
				)
				RunService.Heartbeat:Wait()
			end

		elseif action == "Blind" then
			clearBlind()
			local gui = Instance.new("ScreenGui")
			gui.Name = "SentrixBlind"
			gui.IgnoreGuiInset = true
			gui.ResetOnSpawn = false
			gui.DisplayOrder = 1000
			local frame = Instance.new("Frame")
			frame.Size = UDim2.fromScale(1, 1)
			frame.BackgroundColor3 = Color3.new(0, 0, 0)
			frame.BorderSizePixel = 0
			frame.Parent = gui
			gui.Parent = _pg
			blindGui = gui

			local mine = gui
			task.delay(typeof(arg) == "number" and arg or 15, function()
				if blindGui == mine then
					clearBlind()
				end
			end)

		elseif action == "Unblind" then
			clearBlind()
		end
	end)
end)

--------------------------------------------------------------------
-- CONFIG
--------------------------------------------------------------------
-- Paste your uploaded audio id here, e.g. "rbxassetid://1234567890"
local STARTUP_SOUND_ID = ""

-- Seconds for each phase of the startup sequence.
-- 2.2 + 4 + 7.4 = 13.6s, which matches the 13.56s audio file.
local STARTUP_TIMES = { Static = 2.2, Log = 4, Skull = 7.4 }

-- Seconds of the first boot bar (before the ENCRYPT button)
-- Quick load shortens the boot bar. Set PLAY_STARTUP_SEQUENCE = false to skip the skull intro.
local QUICK_LOAD = false
local PLAY_STARTUP_SEQUENCE = true
local BOOT_TIME = QUICK_LOAD and 1.5 or 5

-- Soft click sound used by the menu (swap for your own rbxassetid://... if you like)
local UI_SOUND_ID = "rbxasset://sounds/switch.ogg"

--------------------------------------------------------------------
-- THEME + SETTINGS
--------------------------------------------------------------------
local THEME_KEYS = {
	"Bg", "BgTop", "BgBottom", "Surface", "SurfaceHover", "Inset",
	"Border", "Track", "Accent", "AccentLight", "Cyan", "Text", "SubText",
}

-- "Cyan" is just the 2nd accent color (GTA 6 = sunset orange)
local THEMES = {
	{ "GTA 6", {
		Bg = Color3.fromRGB(18, 6, 32),
		BgTop = Color3.fromRGB(58, 14, 74),
		BgBottom = Color3.fromRGB(14, 4, 26),
		Surface = Color3.fromRGB(42, 14, 64),
		SurfaceHover = Color3.fromRGB(82, 26, 104),
		Inset = Color3.fromRGB(20, 7, 36),
		Border = Color3.fromRGB(150, 44, 150),
		Track = Color3.fromRGB(66, 30, 98),
		Accent = Color3.fromRGB(255, 58, 148),
		AccentLight = Color3.fromRGB(255, 142, 200),
		Cyan = Color3.fromRGB(255, 150, 54),
		Text = Color3.fromRGB(255, 240, 248),
		SubText = Color3.fromRGB(196, 142, 196),
	} },
	{ "Ocean", {
		Bg = Color3.fromRGB(4, 9, 22),
		BgTop = Color3.fromRGB(8, 22, 52),
		BgBottom = Color3.fromRGB(3, 7, 18),
		Surface = Color3.fromRGB(10, 24, 52),
		SurfaceHover = Color3.fromRGB(16, 42, 88),
		Inset = Color3.fromRGB(4, 10, 26),
		Border = Color3.fromRGB(22, 70, 140),
		Track = Color3.fromRGB(20, 44, 88),
		Accent = Color3.fromRGB(0, 132, 255),
		AccentLight = Color3.fromRGB(90, 200, 255),
		Cyan = Color3.fromRGB(0, 229, 255),
		Text = Color3.fromRGB(225, 242, 255),
		SubText = Color3.fromRGB(110, 150, 200),
	} },
	{ "Crimson", {
		Bg = Color3.fromRGB(22, 4, 6),
		BgTop = Color3.fromRGB(52, 10, 14),
		BgBottom = Color3.fromRGB(16, 3, 5),
		Surface = Color3.fromRGB(48, 14, 18),
		SurfaceHover = Color3.fromRGB(92, 24, 30),
		Inset = Color3.fromRGB(26, 6, 9),
		Border = Color3.fromRGB(140, 34, 40),
		Track = Color3.fromRGB(80, 24, 28),
		Accent = Color3.fromRGB(255, 40, 50),
		AccentLight = Color3.fromRGB(255, 130, 120),
		Cyan = Color3.fromRGB(255, 140, 40),
		Text = Color3.fromRGB(255, 235, 232),
		SubText = Color3.fromRGB(200, 140, 140),
	} },
	{ "Toxic", {
		Bg = Color3.fromRGB(4, 16, 8),
		BgTop = Color3.fromRGB(10, 44, 22),
		BgBottom = Color3.fromRGB(3, 14, 7),
		Surface = Color3.fromRGB(10, 44, 24),
		SurfaceHover = Color3.fromRGB(18, 82, 42),
		Inset = Color3.fromRGB(4, 24, 12),
		Border = Color3.fromRGB(28, 130, 70),
		Track = Color3.fromRGB(20, 80, 44),
		Accent = Color3.fromRGB(30, 220, 90),
		AccentLight = Color3.fromRGB(150, 255, 170),
		Cyan = Color3.fromRGB(200, 255, 60),
		Text = Color3.fromRGB(232, 255, 238),
		SubText = Color3.fromRGB(120, 190, 140),
	} },
	{ "Custom", nil }, -- built from the two hue sliders
}

local function buildCustomTheme(hueA, hueB)
	local a, b = hueA / 360, hueB / 360
	return {
		Bg = Color3.fromHSV(a, 0.80, 0.09),
		BgTop = Color3.fromHSV(a, 0.78, 0.26),
		BgBottom = Color3.fromHSV(a, 0.85, 0.07),
		Surface = Color3.fromHSV(a, 0.72, 0.22),
		SurfaceHover = Color3.fromHSV(a, 0.68, 0.40),
		Inset = Color3.fromHSV(a, 0.85, 0.11),
		Border = Color3.fromHSV(a, 0.66, 0.56),
		Track = Color3.fromHSV(a, 0.58, 0.38),
		Accent = Color3.fromHSV(a, 0.82, 1),
		AccentLight = Color3.fromHSV(a, 0.42, 1),
		Cyan = Color3.fromHSV(b, 0.92, 1),
		Text = Color3.fromHSV(a, 0.06, 1),
		SubText = Color3.fromHSV(a, 0.32, 0.80),
	}
end

-- Live theme table (default = GTA 6). Everything reads from this.
local _th = {
	Danger = Color3.fromRGB(255, 70, 100),
	Good = Color3.fromRGB(60, 255, 170),
}
for _, k in ipairs(THEME_KEYS) do
	_th[k] = THEMES[1][2][k]
end

local ESP_COLORS = {
	{ "Blue", Color3.fromRGB(60, 140, 255) },
	{ "Red", Color3.fromRGB(255, 70, 70) },
	{ "Green", Color3.fromRGB(70, 255, 120) },
	{ "Yellow", Color3.fromRGB(255, 220, 70) },
	{ "White", Color3.fromRGB(255, 255, 255) },
}

-- Deadeye circle colors ("Theme" follows the UI, "Rainbow" cycles)
local CIRCLE_COLORS = {
	{ "Theme", nil, "theme" },
	{ "Blue", Color3.fromRGB(60, 140, 255) },
	{ "Red", Color3.fromRGB(255, 70, 70) },
	{ "Green", Color3.fromRGB(70, 255, 120) },
	{ "Yellow", Color3.fromRGB(255, 220, 70) },
	{ "White", Color3.fromRGB(255, 255, 255) },
	{ "Pink", Color3.fromRGB(255, 90, 190) },
	{ "Rainbow", nil, "rainbow" },
}

-- Car flight speed presets (studs per second)
local CAR_SPEEDS = {
	{ "Slow", 60 },
	{ "Normal", 130 },
	{ "Fast", 260 },
	{ "Insane", 500 },
	{ "Warp", 900 },
}

local DEADEYE_PARTS = {
	{ "Head", "Head" },
	{ "Chest", "Chest" },
	{ "Body", "Body" },
}

-- How third person Deadeye makes shots land
local DEADEYE_METHODS = {
	{ "Camera Pull", 1 },    -- camera turns so the target sits under your REAL cursor (works with any gun)
	{ "Cursor Overlay", 2 }, -- camera stays put, a drawn cursor snaps on; your gun code must read DeadeyeAimPos
}

-- Look of the virtual cursor used by third person Deadeye
local CURSOR_STYLES = {
	{ "Cross", 1 },
	{ "Ring", 2 },
	{ "Dot", 3 },
}

local DEADEYE_VIEWS = {
	{ "First Person", 1 }, -- hold the Hold Key: camera snaps to the target
	{ "Third Person", 2 }, -- hold the Hold Key: camera stays put, a cursor snaps onto the body part
}

local CAMERA_MODES = {
	{ "Default", 1 },
	{ "First Person", 2 },
	{ "Third Person", 3 },
}

-- Where tracer lines start from
local TRACER_ORIGINS = {
	{ "Bottom", 1 },
	{ "Center", 2 },
	{ "Mouse", 3 },
}

-- Color filter tints: { name, color }
local FILTER_TINTS = {
	{ "None", Color3.fromRGB(255, 255, 255) },
	{ "Warm", Color3.fromRGB(255, 214, 170) },
	{ "Cool", Color3.fromRGB(170, 205, 255) },
	{ "Toxic", Color3.fromRGB(190, 255, 190) },
	{ "Violet", Color3.fromRGB(225, 190, 255) },
}

-- Features shown in the Active Features list, tab dots, "Disable All" and loadout codes
-- { label, settings key, tab name }
local FEATURES = {
	{ "Wreath", "Enabled", "Wreath" },
	{ "Deadeye", "DeadeyeEnabled", "Deadeye" },
	{ "Nostoping", "Nostoping", "Move" },
	{ "Float", "FloatEnabled", "Move" },
	{ "Speed Hack", "SpeedHack", "Move" },
	{ "Infinite Jump", "InfiniteJump", "Move" },
	{ "Bunny Hop", "Bhop", "Move" },
	{ "Jump Hack", "JumpHack", "Move" },
	{ "Low Gravity", "LowGravity", "Move" },
	{ "Airwalk", "Airwalk", "Move" },
	{ "Fly Car", "CarFly", "Troll" },
	{ "Spin", "Spin", "Troll" },
	{ "Orbit Player", "Orbit", "Troll" },
	{ "Follow Player", "Follow", "Troll" },
	{ "Headsit", "Headsit", "Troll" },
	{ "God Mode", "GodMode", "Troll" },
	{ "Custom FOV", "CustomFOV", "View" },
	{ "Freecam", "Freecam", "View" },
	{ "Time Control", "TimeControl", "View" },
	{ "Color Filter", "ColorFilter", "View" },
	{ "Fullbright", "Fullbright", "View" },
	{ "No Fog", "NoFog", "View" },
	{ "Click Teleport", "ClickTP", "Misc" },
	{ "Waypoint Markers", "WaypointMarkers", "Misc" },
	{ "Stats HUD", "StatsHUD", "Misc" },
	{ "Crosshair", "Crosshair", "Misc" },
	{ "Anti-Void", "AntiVoid", "Misc" },
	{ "Respawn At Death", "DeathRespawn", "Misc" },
	{ "Chat Overlay", "ChatOverlay", "Chat" },
	{ "Force Chat", "ForceChat", "Chat" },
}
local switchSetters = {} -- settings key -> function(state) that updates its menu switch

-- Color used for the closest enemy's outline, box and tracer
local CLOSEST_COLOR = Color3.fromRGB(255, 225, 60)

local _cfg = {
	-- Wreath
	Enabled = false,
	WreathKey = Enum.KeyCode.Z,       -- remappable (any key or middle click)
	TeamCheck = true,
	UseTeamColors = false,
	ShowNames = true,
	ShowHealth = true,
	ShowDistance = true,
	ShowAvatar = true,
	ShowTool = true,
	ShowBoxes = true,
	ShowTracers = false,
	TracerOriginIndex = 1,
	ShowClosest = true,
	FillTransparency = 0.5,
	MaxDistance = 1000,
	AllyColorIndex = 3,
	EnemyColorIndex = 2,
	-- Deadeye
	DeadeyeEnabled = false,
	DeadeyeKey = Enum.KeyCode.X,      -- remappable (any key or middle click)
	DeadeyeHoldKey = Enum.UserInputType.MouseButton2, -- HOLD this to lock on (any key, middle or right click)
	DeadeyeMethodIndex = 1,    -- 1 = camera pull (hits with any gun), 2 = cursor overlay
	CursorStyleIndex = 1,      -- 1 = cross, 2 = ring, 3 = dot
	CursorSize = 14,
	CursorColorIndex = 5,      -- white
	DeadeyeViewIndex = 2,      -- 1 = first person, 2 = third person
	DeadeyePartIndex = 1,      -- 1 = Head, 2 = Chest
	DeadeyeStrength = 100,     -- 100 = hard lock, lower = smoother
	DeadeyeRadius = 250,       -- selection circle radius in pixels
	DeadeyePredict = 0,        -- seconds of movement lead (third person)
	DeadeyeTeamCheck = true,
	DeadeyeWallCheck = true,
	DeadeyeShowCircle = true,
	DeadeyePriority = 1,       -- 1 = closest to cursor, 2 = closest to you, 3 = lowest health
	-- Movement (Nostoping and Float are fully independent of each other)
	Nostoping = false,
	NostopingKey = Enum.KeyCode.C,    -- remappable (any key or middle click)
	FloatEnabled = false,
	FloatKey = Enum.KeyCode.V,        -- remappable (any key or middle click)
	FloatSpeed = 100,
	FloatVertical = 80,
	SpeedHack = false,
	WalkSpeed = 50,
	InfiniteJump = false,
	Bhop = false,
	JumpHack = false,
	JumpPower = 100,
	LowGravity = false,
	GravityValue = 60,
	Airwalk = false,
	-- Troll
	CarFly = false,
	CarSpeedIndex = 2,
	GodMode = false,
	Spin = false,
	SpinSpeed = 360,
	Orbit = false,
	OrbitRadius = 12,
	OrbitSpeed = 2.5,
	OrbitHeight = 3,
	Follow = false,
	Headsit = false,
	-- View
	CustomFOV = false,
	FOV = 70,
	CameraModeIndex = 1,
	Fullbright = false,
	NoFog = false,
	ZoomKey = Enum.KeyCode.B,         -- hold to zoom (remappable)
	ZoomFOV = 25,
	MaxZoom = 128,
	Freecam = false,
	FreecamKey = Enum.KeyCode.P,      -- toggles freecam (remappable)
	FreecamSpeed = 60,
	TimeControl = false,
	TimeOfDay = 14,
	ColorFilter = false,
	FilterTintIndex = 1,
	FilterBrightness = 0,
	FilterContrast = 0,
	FilterSaturation = 0,
	-- Misc
	ClickTP = false,
	WaypointMarkers = false,
	AntiAFK = true,
	AntiVoid = false,
	DeathRespawn = false,
	JoinAlerts = false,
	StatsHUD = false,
	ShowCoords = false,
	Crosshair = false,
	CrosshairSize = 8,
	CrosshairColorIndex = 5,
	-- Chat
	ChatOverlay = false,
	ForceChat = false,
	ChatPosIndex = 1,
	ChatTextSize = 13,
	ChatTransparency = 0.35,
	-- Settings tab
	Notifications = true,
	UISounds = true,
	ShowFPS = true,
	MenuScale = 1,
	MenuOpacity = 0,
	MenuKey = Enum.KeyCode.RightShift, -- show / hide the menu (remappable)
	PanicKey = Enum.KeyCode.End,      -- turns every feature off (remappable)
	ActiveList = false,
	LockPosition = false,
	ThemeIndex = 1,
	HueA = 330,
	HueB = 30,
	CircleColorIndex = 1,
}

--------------------------------------------------------------------
-- KEYBIND HELPERS
--   A bind is either an Enum.KeyCode (any keyboard key) or
--   Enum.UserInputType.MouseButton3 (middle click).
--   Enum.KeyCode.Unknown = not bound.
--   NOTE: Roblox cannot read mouse side buttons (Mouse 4 / Mouse 5).
--         Map the side button to a keyboard key in your mouse software
--         (Logitech G Hub, Razer Synapse, etc.), then bind that key here.
--------------------------------------------------------------------
local UNBOUND = Enum.KeyCode.Unknown

local function isBound(bind)
	return bind ~= nil and bind ~= UNBOUND
end

local function bindName(bind)
	if not isBound(bind) then
		return "None"
	end
	if bind == Enum.UserInputType.MouseButton3 then
		return "Middle Click"
	end
	if bind == Enum.UserInputType.MouseButton2 then
		return "Right Click"
	end
	return bind.Name
end

-- True if this input event is the given bind
local function bindMatches(input, bind)
	if not isBound(bind) then
		return false
	end
	if bind.EnumType == Enum.KeyCode then
		return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bind
	end
	return input.UserInputType == bind
end

-- True while the bind is being held down
local function bindHeld(bind)
	if not isBound(bind) or UserInputService:GetFocusedTextBox() ~= nil then
		return false
	end
	if bind.EnumType == Enum.KeyCode then
		return UserInputService:IsKeyDown(bind)
	end
	return UserInputService:IsMouseButtonPressed(bind)
end

-- Ignores movement keys while you're typing in a text box
local function keyDown(key)
	return UserInputService:GetFocusedTextBox() == nil and UserInputService:IsKeyDown(key)
end

local rebinding = false      -- true while a keybind row is waiting for a key
local hotkeyConn = nil       -- Wreath / Deadeye hotkey listener

local currentFPS = 60        -- updated by the FPS counter

--------------------------------------------------------------------
-- SHARED HELPERS
--------------------------------------------------------------------
local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function outline(parent, color, transparency, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Transparency = transparency
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function gradient(parent, c0, c1, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c0, c1)
	g.Rotation = rotation or 0
	g.Parent = parent
	return g
end

-- A white frame that gets its color from an accent -> accent2 gradient
local function accentFill(parent, rotation)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.BorderSizePixel = 0
	f.Parent = parent
	gradient(f, _th.Accent, _th.Cyan, rotation or 0)
	return f
end

local function isTeammate(other)
	return _lp.Team ~= nil and other.Team == _lp.Team
end

-- Faint tech grid made of thin lines
local function addGrid(parent, cols, rows, transparency, color)
	local holder = Instance.new("Frame")
	holder.Name = "Grid"
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Size = UDim2.fromScale(1, 1)
	holder.ClipsDescendants = true
	holder.Parent = parent

	for i = 1, cols - 1 do
		local line = Instance.new("Frame")
		line.BackgroundColor3 = color or _th.Accent
		line.BackgroundTransparency = transparency
		line.BorderSizePixel = 0
		line.Position = UDim2.new(i / cols, 0, 0, 0)
		line.Size = UDim2.new(0, 1, 1, 0)
		line.Parent = holder
	end
	for j = 1, rows - 1 do
		local line = Instance.new("Frame")
		line.BackgroundColor3 = color or _th.Accent
		line.BackgroundTransparency = transparency
		line.BorderSizePixel = 0
		line.Position = UDim2.new(0, 0, j / rows, 0)
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Parent = holder
	end
	return holder
end

-- L-shaped corner brackets (HUD look, used by the loader)
local function addBrackets(parent, len, thick, color, inset)
	for ax = 0, 1 do
		for ay = 0, 1 do
			local pos = UDim2.new(
				ax, ax == 0 and inset or -inset,
				ay, ay == 0 and inset or -inset
			)
			for k = 1, 2 do
				local bar = Instance.new("Frame")
				bar.AnchorPoint = Vector2.new(ax, ay)
				bar.Position = pos
				bar.Size = k == 1 and UDim2.fromOffset(len, thick) or UDim2.fromOffset(thick, len)
				bar.BackgroundColor3 = color
				bar.BorderSizePixel = 0
				bar.ZIndex = 5
				bar.Parent = parent
			end
		end
	end
end

-- Soft click sound for menu interactions
local function uiClick(pitch, volume)
	if not _cfg.UISounds then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = UI_SOUND_ID
	s.Volume = volume or 0.25
	s.PlaybackSpeed = pitch or 1
	s.Parent = game:GetService("SoundService")
	s:Play()
	game:GetService("Debris"):AddItem(s, 1.5)
end

--------------------------------------------------------------------
-- OVERLAY (aim circle + toast notifications + HUD + crosshair)
--------------------------------------------------------------------
local _ovl = Instance.new("ScreenGui")
_ovl.Name = "SentrixOverlay"
_ovl.ResetOnSpawn = false
_ovl.IgnoreGuiInset = true
_ovl.DisplayOrder = 10
_ovl.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
_ovl.Parent = _pg

-- Selection circle (which targets can be locked)
local circle = Instance.new("Frame")
circle.Name = "DeadeyeCircle"
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.Position = UDim2.new(0.5, 0, 0.5, 0)
circle.Size = UDim2.fromOffset(500, 500)
circle.BackgroundTransparency = 1
circle.Visible = false
circle.Parent = _ovl
corner(circle, 1000)
local circleStroke = outline(circle, _th.AccentLight, 0.45, 1.5)

local lockLabel = Instance.new("TextLabel")
lockLabel.Name = "LockLabel"
lockLabel.AnchorPoint = Vector2.new(0.5, 0)
lockLabel.Position = UDim2.new(0.5, 0, 1, 6)
lockLabel.Size = UDim2.fromOffset(240, 20)
lockLabel.BackgroundTransparency = 1
lockLabel.Font = Enum.Font.GothamBold
lockLabel.TextSize = 12
lockLabel.TextColor3 = _th.AccentLight
lockLabel.TextStrokeTransparency = 0.6
lockLabel.Text = ""
lockLabel.Parent = circle

-- Virtual cursor (third person Deadeye): a small cross / ring / dot that snaps onto the target
local vcur, applyCursorStyle
do
	vcur = Instance.new("Frame")
	vcur.Name = "DeadeyeCursor"
	vcur.AnchorPoint = Vector2.new(0.5, 0.5)
	vcur.Size = UDim2.fromOffset(0, 0)
	vcur.BackgroundTransparency = 1
	vcur.Visible = false
	vcur.ZIndex = 8
	vcur.Parent = _ovl

	local bars = {}
	for i = 1, 2 do
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.BorderSizePixel = 0
		bar.ZIndex = 8
		bar.Parent = vcur
		outline(bar, Color3.new(0, 0, 0), 0.45, 1)
		bars[i] = bar
	end

	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.BackgroundTransparency = 1
	ring.ZIndex = 8
	ring.Parent = vcur
	corner(ring, 1000)
	local ringStroke = outline(ring, Color3.new(1, 1, 1), 0, 2)

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.BorderSizePixel = 0
	dot.ZIndex = 9
	dot.Parent = vcur
	corner(dot, 4)
	outline(dot, Color3.new(0, 0, 0), 0.45, 1)

	applyCursorStyle = function()
		local style = _cfg.CursorStyleIndex
		local color = ESP_COLORS[_cfg.CursorColorIndex][2]
		local s = _cfg.CursorSize
		local t = 2

		bars[1].Visible = style == 1
		bars[2].Visible = style == 1
		bars[1].Size = UDim2.fromOffset(s, t)
		bars[2].Size = UDim2.fromOffset(t, s)
		bars[1].BackgroundColor3 = color
		bars[2].BackgroundColor3 = color

		ring.Visible = style == 2
		ring.Size = UDim2.fromOffset(s * 3, s * 3)
		ringStroke.Color = color

		dot.Visible = style ~= 1
		local d = math.max(4, math.floor(s / 3))
		dot.Size = UDim2.fromOffset(d, d)
		dot.BackgroundColor3 = color
	end
	applyCursorStyle()
end

local toastHolder = Instance.new("Frame")
toastHolder.BackgroundTransparency = 1
toastHolder.AnchorPoint = Vector2.new(0.5, 0)
toastHolder.Position = UDim2.new(0.5, 0, 0, 60)
toastHolder.Size = UDim2.fromOffset(280, 0)
toastHolder.AutomaticSize = Enum.AutomaticSize.Y
toastHolder.Parent = _ovl

do
local toastLayout = Instance.new("UIListLayout")
toastLayout.Padding = UDim.new(0, 6)
toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
toastLayout.SortOrder = Enum.SortOrder.LayoutOrder
toastLayout.Parent = toastHolder
end

-- Small pop-up message. toast("Wreath", true) -> "Wreath  on"
-- toast("Teleported", nil) -> plain message with no on/off
local function toast(text, isOn)
	if not _cfg.Notifications then
		return
	end

	-- keep at most 4 pop-ups on screen
	local existing = {}
	for _, child in ipairs(toastHolder:GetChildren()) do
		if child:IsA("CanvasGroup") then
			table.insert(existing, child)
		end
	end
	if #existing >= 4 then
		existing[1]:Destroy()
	end

	local dupe = toastHolder:FindFirstChild("T_" .. text)
	if dupe then
		dupe:Destroy()
	end

	local card = Instance.new("CanvasGroup")
	card.Name = "T_" .. text
	card.Size = UDim2.fromOffset(260, 38)
	card.BackgroundColor3 = _th.Surface
	card.GroupTransparency = 1
	card.Parent = toastHolder
	corner(card, 19)
	outline(card, isOn and _th.Accent or _th.Border, 0.2, 1)

	local pop = Instance.new("UIScale")
	pop.Scale = 0.85
	pop.Parent = card

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0, 0.5)
	dot.Position = UDim2.new(0, 17, 0.5, 0)
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BorderSizePixel = 0
	dot.Parent = card
	corner(dot, 4)
	if isOn then
		dot.BackgroundColor3 = Color3.new(1, 1, 1)
		gradient(dot, _th.Accent, _th.Cyan, 45)
	else
		dot.BackgroundColor3 = _th.SubText
	end

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.new(0, 36, 0, 0)
	label.Size = UDim2.new(1, -48, 1, -2)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextColor3 = _th.Text
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	if isOn == nil then
		label.Text = text
	else
		label.Text = text .. (isOn and "  on" or "  off")
	end
	label.Parent = card

	-- countdown line along the bottom edge
	local timer = accentFill(card, 0)
	timer.AnchorPoint = Vector2.new(0.5, 1)
	timer.Position = UDim2.new(0.5, 0, 1, 0)
	timer.Size = UDim2.new(0.7, 0, 0, 2)
	if not isOn then
		timer:FindFirstChildOfClass("UIGradient"):Destroy()
		timer.BackgroundColor3 = _th.SubText
	end

	TweenService:Create(card, TweenInfo.new(0.2), { GroupTransparency = 0 }):Play()
	TweenService:Create(pop, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(timer, TweenInfo.new(1.6, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
	task.delay(1.6, function()
		TweenService:Create(pop, TweenInfo.new(0.25), { Scale = 0.92 }):Play()
		local out = TweenService:Create(card, TweenInfo.new(0.25), { GroupTransparency = 1 })
		out:Play()
		out.Completed:Wait()
		card:Destroy()
	end)
end

-- Stats HUD (FPS / ping / players / optional coordinates), top right
local statsHud
;(function()
statsHud = Instance.new("Frame")
statsHud.Name = "StatsHUD"
statsHud.AnchorPoint = Vector2.new(1, 0)
statsHud.Position = UDim2.new(1, -16, 0, 16)
statsHud.Size = UDim2.fromOffset(0, 30)
statsHud.AutomaticSize = Enum.AutomaticSize.X
statsHud.BackgroundColor3 = _th.Surface
statsHud.BackgroundTransparency = 0.15
statsHud.BorderSizePixel = 0
statsHud.Visible = false
statsHud.Parent = _ovl
corner(statsHud, 15)
outline(statsHud, _th.Border, 0.4)

local hudPad = Instance.new("UIPadding")
hudPad.PaddingLeft = UDim.new(0, 14)
hudPad.PaddingRight = UDim.new(0, 14)
hudPad.Parent = statsHud

local statsText = Instance.new("TextLabel")
statsText.BackgroundTransparency = 1
statsText.Size = UDim2.fromOffset(0, 30)
statsText.AutomaticSize = Enum.AutomaticSize.X
statsText.Font = Enum.Font.GothamBold
statsText.TextSize = 12
statsText.TextColor3 = _th.AccentLight
statsText.Text = "-- FPS"
statsText.Parent = statsHud

-- Crosshair (center of screen)
local xhair = Instance.new("Frame")
xhair.Name = "Crosshair"
xhair.AnchorPoint = Vector2.new(0.5, 0.5)
xhair.Position = UDim2.fromScale(0.5, 0.5)
xhair.Size = UDim2.fromOffset(0, 0)
xhair.BackgroundTransparency = 1
xhair.Visible = false
xhair.Parent = _ovl

local xhairBars = {}
for i = 1, 5 do
	local bar = Instance.new("Frame")
	bar.BorderSizePixel = 0
	bar.Parent = xhair
	outline(bar, Color3.new(0, 0, 0), 0.5, 1)
	xhairBars[i] = bar
end

local function updateCrosshair()
	xhair.Visible = _cfg.Crosshair
	if not _cfg.Crosshair then
		return
	end
	local color = ESP_COLORS[_cfg.CrosshairColorIndex][2]
	local s, gap, t = _cfg.CrosshairSize, 4, 2
	local layout = {
		{ -t / 2, -(gap + s), t, s },   -- top
		{ -t / 2, gap, t, s },          -- bottom
		{ -(gap + s), -t / 2, s, t },   -- left
		{ gap, -t / 2, s, t },          -- right
		{ -1, -1, 2, 2 },               -- center dot
	}
	for i, bar in ipairs(xhairBars) do
		local l = layout[i]
		bar.Position = UDim2.fromOffset(l[1], l[2])
		bar.Size = UDim2.fromOffset(l[3], l[4])
		bar.BackgroundColor3 = color
	end
end

local hudTimer = 0
local function getPing()
	local ok, value = pcall(function()
		return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	return ok and math.floor(value) or 0
end

RunService.Heartbeat:Connect(function(dt)
	updateCrosshair()

	statsHud.Visible = _cfg.StatsHUD
	if _cfg.StatsHUD then
		hudTimer += dt
		if hudTimer >= 0.25 then
			hudTimer = 0
			local text = string.format(
				"%d FPS   |   %d ms   |   %d players",
				currentFPS, getPing(), #Players:GetPlayers()
			)
			if _cfg.ShowCoords then
				local root = _lp.Character and _lp.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local p = root.Position
					text ..= string.format(
						"   |   %d, %d, %d   |   %d studs/s",
						math.floor(p.X), math.floor(p.Y), math.floor(p.Z),
						math.floor(root.AssemblyLinearVelocity.Magnitude)
					)
				end
			end
			statsText.Text = text
		end
	end
end)

end)()

-- Active features list (top right, under the stats HUD)
local activeList
local activePills = {}
do
	activeList = Instance.new("Frame")
	activeList.Name = "ActiveList"
	activeList.AnchorPoint = Vector2.new(1, 0)
	activeList.Position = UDim2.new(1, -16, 0, 56)
	activeList.Size = UDim2.fromOffset(200, 0)
	activeList.AutomaticSize = Enum.AutomaticSize.Y
	activeList.BackgroundTransparency = 1
	activeList.Visible = false
	activeList.Parent = _ovl

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = activeList

	for i, f in ipairs(FEATURES) do
		local pill = Instance.new("Frame")
		pill.LayoutOrder = i
		pill.Size = UDim2.fromOffset(0, 24)
		pill.AutomaticSize = Enum.AutomaticSize.X
		pill.BackgroundColor3 = _th.Surface
		pill.BackgroundTransparency = 0.2
		pill.BorderSizePixel = 0
		pill.Visible = false
		pill.Parent = activeList
		corner(pill, 12)
		outline(pill, _th.Border, 0.5)

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 26)
		pad.PaddingRight = UDim.new(0, 12)
		pad.Parent = pill

		local dot = accentFill(pill, 45)
		dot.AnchorPoint = Vector2.new(0, 0.5)
		dot.Position = UDim2.new(0, -15, 0.5, 0)
		dot.Size = UDim2.fromOffset(7, 7)
		corner(dot, 4)

		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromOffset(0, 24)
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Font = Enum.Font.GothamBold
		label.TextSize = 11
		label.TextColor3 = _th.Text
		label.Text = f[1]
		label.Parent = pill

		activePills[f[2]] = pill
	end
end

--------------------------------------------------------------------
-- CHAT LOG: captures every chat message you can receive, so you can read it
-- on screen even when the game hides or locks its own chat window.
--------------------------------------------------------------------
;(function()
	local TextChatService = game:GetService("TextChatService")
	_th.ChatLog = {}
	_th.ChatListeners = {}
	local counter = 0

	local function esc(text)
		text = string.gsub(text, "&", "&amp;")
		text = string.gsub(text, "<", "&lt;")
		text = string.gsub(text, ">", "&gt;")
		return text
	end

	local function nameColor(name)
		local h = 0
		for i = 1, #name do
			h = (h * 31 + string.byte(name, i)) % 360
		end
		local c = Color3.fromHSV(h / 360, 0.5, 1)
		return string.format("#%02X%02X%02X", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
	end

	-- one line of rich text for an entry
	_th.FormatChat = function(e)
		return string.format(
			'<font color="#9a9aaa">%s</font> <font color="%s"><b>%s</b></font>: %s',
			e.Time, nameColor(e.Name), esc(e.Display), e.Text
		)
	end

	local function push(name, display, raw, preEscaped)
		counter += 1
		local entry = {
			Id = counter,
			Time = os.date("%H:%M"),
			Name = name,
			Display = display,
			Raw = raw,
			Text = preEscaped and raw or esc(raw),
		}
		table.insert(_th.ChatLog, entry)
		if #_th.ChatLog > 200 then
			table.remove(_th.ChatLog, 1)
		end
		for _, listener in ipairs(_th.ChatListeners) do
			pcall(listener, entry)
		end
	end

	local usingNewChat = false
	pcall(function()
		usingNewChat = TextChatService.ChatVersion == Enum.ChatVersion.TextChatService
	end)

	if usingNewChat then
		TextChatService.MessageReceived:Connect(function(message)
			local source = message.TextSource
			local who = source and Players:GetPlayerByUserId(source.UserId)
			push(who and who.Name or "System", who and who.DisplayName or "System", message.Text, true)
		end)
	else
		local function hook(p)
			p.Chatted:Connect(function(text)
				push(p.Name, p.DisplayName, text, false)
			end)
		end
		for _, p in ipairs(Players:GetPlayers()) do
			hook(p)
		end
		Players.PlayerAdded:Connect(hook)
	end

	-- On-screen overlay -------------------------------------------------
	local overlay = Instance.new("Frame")
	overlay.Name = "ChatLogOverlay"
	overlay.Size = UDim2.fromOffset(380, 210)
	overlay.BackgroundColor3 = _th.Inset
	overlay.BackgroundTransparency = _cfg.ChatTransparency
	overlay.BorderSizePixel = 0
	overlay.Visible = false
	overlay.Parent = _ovl
	corner(overlay, 12)
	outline(overlay, _th.Border, 0.5)
	_th.ChatOverlayFrame = overlay

	local heading = Instance.new("TextLabel")
	heading.BackgroundTransparency = 1
	heading.Position = UDim2.fromOffset(12, 6)
	heading.Size = UDim2.new(1, -24, 0, 14)
	heading.Font = Enum.Font.GothamBold
	heading.TextSize = 10
	heading.TextColor3 = _th.SubText
	heading.TextXAlignment = Enum.TextXAlignment.Left
	heading.Text = "CHAT LOG"
	heading.Parent = overlay

	local list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(8, 24)
	list.Size = UDim2.new(1, -16, 1, -32)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 3
	list.ScrollBarImageColor3 = _th.Accent
	list.Parent = overlay

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 2)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = list

	local lines = {}

	local function addLine(entry)
		if not list:IsDescendantOf(game) then
			return
		end
		local atBottom = list.CanvasPosition.Y + list.AbsoluteSize.Y >= list.AbsoluteCanvasSize.Y - 30

		local label = Instance.new("TextLabel")
		label.LayoutOrder = entry.Id
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, -6, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.RichText = true
		label.TextWrapped = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Font = Enum.Font.GothamMedium
		label.TextSize = _cfg.ChatTextSize
		label.TextColor3 = _th.Text
		label.TextStrokeTransparency = 0.7
		label.Text = _th.FormatChat(entry)
		label.Parent = list

		table.insert(lines, label)
		if #lines > 60 then
			table.remove(lines, 1):Destroy()
		end
		if atBottom then
			task.defer(function()
				list.CanvasPosition = Vector2.new(0, list.AbsoluteCanvasSize.Y)
			end)
		end
	end

	table.insert(_th.ChatListeners, addLine)

	local POSITIONS = {
		{ Vector2.new(0, 1), UDim2.new(0, 16, 1, -16) },   -- bottom left
		{ Vector2.new(1, 1), UDim2.new(1, -16, 1, -16) },  -- bottom right
		{ Vector2.new(1, 0.5), UDim2.new(1, -16, 0.5, 0) }, -- middle right
	}
	local acc, lastSize = 0, nil
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.25 then
			return
		end
		acc = 0
		overlay.Visible = _cfg.ChatOverlay
		local p = POSITIONS[_cfg.ChatPosIndex]
		overlay.AnchorPoint = p[1]
		overlay.Position = p[2]
		overlay.BackgroundTransparency = _cfg.ChatTransparency
		if lastSize ~= _cfg.ChatTextSize then
			lastSize = _cfg.ChatTextSize
			for _, label in ipairs(lines) do
				label.TextSize = lastSize
			end
		end
	end)

	-- Force the game's own chat window back on (puts it back the way it was when turned off)
	local StarterGui = game:GetService("StarterGui")
	local saved = nil
	local acc2 = 0
	RunService.Heartbeat:Connect(function(dt)
		acc2 += dt
		if acc2 < 0.5 then
			return
		end
		acc2 = 0
		local window = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
		local inputBar = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
		if _cfg.ForceChat then
			if not saved then
				saved = {}
				pcall(function()
					saved.Core = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
				end)
				pcall(function()
					saved.Window = window and window.Enabled
					saved.Input = inputBar and inputBar.Enabled
				end)
			end
			pcall(function()
				StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
			end)
			pcall(function()
				if window then
					window.Enabled = true
				end
				if inputBar then
					inputBar.Enabled = true
				end
			end)
		elseif saved then
			pcall(function()
				if saved.Core ~= nil then
					StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, saved.Core)
				end
			end)
			pcall(function()
				if window and saved.Window ~= nil then
					window.Enabled = saved.Window
				end
				if inputBar and saved.Input ~= nil then
					inputBar.Enabled = saved.Input
				end
			end)
			saved = nil
		end
	end)
end)()

--------------------------------------------------------------------
-- WREATH (see players through walls)
--------------------------------------------------------------------
local _trk = {}
local closestPlayer = nil -- nearest enemy, set every frame

local function removeESP(other)
	local data = _trk[other]
	if data then
		data.Highlight:Destroy()
		data.Tag:Destroy()
		data.Box:Destroy()
		data.Tracer:Destroy()
		_trk[other] = nil
	end
end

local function shouldShow(other)
	if other == _lp or not _cfg.Enabled then
		return false
	end

	-- Team Check on = teammates get no outline, tag, or anything
	if _cfg.TeamCheck and isTeammate(other) then
		return false
	end

	local char = other.Character
	if not char then
		return false
	end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function getColor(other)
	if _cfg.UseTeamColors and other.Team then
		return other.Team.TeamColor.Color
	end
	if isTeammate(other) then
		return ESP_COLORS[_cfg.AllyColorIndex][2]
	end
	return ESP_COLORS[_cfg.EnemyColorIndex][2]
end

local function createESP(char, player)
	local highlight = Instance.new("Highlight")
	highlight.Name = "WreathHighlight"
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.OutlineTransparency = 0
	highlight.Adornee = char
	highlight.Parent = char

	local tag = Instance.new("BillboardGui")
	tag.Name = "WreathTag"
	-- Tall enough for the avatar headshot + name + health bar + info line.
	-- VerticalAlignment Bottom keeps the name/bar/info pinned where they
	-- always were, so the extra height just grows upward (over the head).
	tag.Size = UDim2.new(0, 170, 0, 100)
	tag.StudsOffset = Vector3.new(0, 3, 0)
	tag.AlwaysOnTop = true
	tag.Adornee = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	tag.Parent = _pg

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Padding = UDim.new(0, 2)
	layout.Parent = tag

	-- Avatar headshot, shown above the name (LayoutOrder 0 = first/topmost)
	local avatarImg = Instance.new("ImageLabel")
	avatarImg.Name = "AvatarImage"
	avatarImg.LayoutOrder = 0
	avatarImg.Size = UDim2.fromOffset(40, 40)
	avatarImg.BackgroundColor3 = _th.Inset
	avatarImg.BackgroundTransparency = 0.1
	avatarImg.BorderSizePixel = 0
	if player then
		avatarImg.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", player.UserId)
	end
	avatarImg.Parent = tag
	corner(avatarImg, 20)
	local avatarStroke = outline(avatarImg, Color3.new(1, 1, 1), 0.25, 1.5)

	local nameLabel = Instance.new("TextLabel")
	nameLabel.BackgroundTransparency = 1
	nameLabel.LayoutOrder = 1
	nameLabel.Size = UDim2.new(1, 0, 0, 16)
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextSize = 14
	nameLabel.TextStrokeTransparency = 0.4
	nameLabel.Parent = tag

	local barBack = Instance.new("Frame")
	barBack.LayoutOrder = 2
	barBack.Size = UDim2.new(0, 90, 0, 6)
	barBack.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	barBack.BorderSizePixel = 0
	barBack.Parent = tag
	corner(barBack, 3)

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(1, 0, 1, 0)
	barFill.BackgroundColor3 = Color3.fromRGB(70, 255, 120)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBack
	corner(barFill, 3)

	local infoLabel = Instance.new("TextLabel")
	infoLabel.BackgroundTransparency = 1
	infoLabel.LayoutOrder = 3
	infoLabel.Size = UDim2.new(1, 0, 0, 14)
	infoLabel.Font = Enum.Font.GothamMedium
	infoLabel.TextSize = 12
	infoLabel.TextColor3 = Color3.new(1, 1, 1)
	infoLabel.TextStrokeTransparency = 0.4
	infoLabel.Parent = tag

	-- 2D box and tracer line live on the overlay and are positioned every frame
	local box = Instance.new("Frame")
	box.Name = "WreathBox"
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false
	box.Parent = _ovl
	local boxStroke = outline(box, Color3.new(1, 1, 1), 0, 1.5)

	local tracer = Instance.new("Frame")
	tracer.Name = "WreathTracer"
	tracer.AnchorPoint = Vector2.new(0.5, 0.5)
	tracer.BackgroundColor3 = Color3.new(1, 1, 1)
	tracer.BorderSizePixel = 0
	tracer.Visible = false
	tracer.Parent = _ovl

	return {
		Highlight = highlight,
		Tag = tag,
		Box = box,
		BoxStroke = boxStroke,
		Tracer = tracer,
		AvatarImage = avatarImg,
		AvatarStroke = avatarStroke,
		NameLabel = nameLabel,
		BarBack = barBack,
		BarFill = barFill,
		InfoLabel = infoLabel,
		Character = char,
	}
end

local function updateESP(other)
	if not shouldShow(other) then
		removeESP(other)
		return
	end

	local char = other.Character
	local data = _trk[other]

	if data and data.Character ~= char then
		removeESP(other)
		data = nil
	end
	if not data then
		data = createESP(char, other)
		_trk[other] = data
	end

	local humanoid = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local myChar = _lp.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

	local distance = (root and myRoot) and (root.Position - myRoot.Position).Magnitude or nil
	local inRange = distance == nil or distance <= _cfg.MaxDistance
	data.Highlight.Enabled = inRange
	data.Tag.Enabled = inRange

	local isClosest = _cfg.ShowClosest and other == closestPlayer
	local color = isClosest and CLOSEST_COLOR or getColor(other)
	data.Highlight.FillColor = color
	data.Highlight.OutlineColor = color
	data.Highlight.FillTransparency = _cfg.FillTransparency

	data.AvatarImage.Visible = _cfg.ShowAvatar
	data.AvatarStroke.Color = color

	data.NameLabel.Visible = _cfg.ShowNames
	data.NameLabel.Text = other.DisplayName
	data.NameLabel.TextColor3 = color

	local fraction = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
	data.BarBack.Visible = _cfg.ShowHealth
	data.BarFill.Size = UDim2.new(fraction, 0, 1, 0)
	data.BarFill.BackgroundColor3 = Color3.fromRGB(255, 70, 70):Lerp(Color3.fromRGB(70, 255, 120), fraction)

	local parts = {}
	if isClosest then
		table.insert(parts, "CLOSEST")
	end
	if _cfg.ShowHealth then
		table.insert(parts, string.format("HP %d", math.ceil(humanoid.Health)))
	end
	if _cfg.ShowDistance and distance then
		table.insert(parts, string.format("%d studs", math.floor(distance)))
	end
	if _cfg.ShowTool then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			table.insert(parts, tool.Name)
		end
	end
	data.InfoLabel.Visible = #parts > 0
	data.InfoLabel.Text = table.concat(parts, "  |  ")

	-- Box + tracer (screen space)
	local cam = workspace.CurrentCamera
	local boxOn, tracerOn = false, false
	if root and cam and inRange then
		local viewport = cam.ViewportSize
		local rootPos = root.Position
		local s = char:GetScale()
		local top = cam:WorldToViewportPoint(rootPos + Vector3.new(0, 2.8 * s, 0))
		local bottom = cam:WorldToViewportPoint(rootPos - Vector3.new(0, 3.1 * s, 0))

		if _cfg.ShowBoxes and top.Z > 0 and bottom.Z > 0 then
			local h = math.abs(bottom.Y - top.Y)
			data.Box.Position = UDim2.fromOffset((top.X + bottom.X) / 2, (top.Y + bottom.Y) / 2)
			data.Box.Size = UDim2.fromOffset(h * 0.55, h)
			data.BoxStroke.Color = color
			data.BoxStroke.Thickness = isClosest and 2.5 or 1.5
			boxOn = true
		end

		if _cfg.ShowTracers then
			local sp = cam:WorldToViewportPoint(rootPos)
			local point = Vector2.new(sp.X, sp.Y)
			if sp.Z < 0 then
				point = viewport - point -- target is behind you: mirror it so the line points the right way
			end

			local origin
			if _cfg.TracerOriginIndex == 2 then
				origin = viewport / 2
			elseif _cfg.TracerOriginIndex == 3 then
				origin = UserInputService:GetMouseLocation()
			else
				origin = Vector2.new(viewport.X / 2, viewport.Y)
			end

			local delta = point - origin
			local length = delta.Magnitude
			if length > 2 then
				data.Tracer.Position = UDim2.fromOffset(origin.X + delta.X / 2, origin.Y + delta.Y / 2)
				data.Tracer.Size = UDim2.fromOffset(length, isClosest and 2.5 or 1.5)
				data.Tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
				data.Tracer.BackgroundColor3 = color
				tracerOn = true
			end
		end
	end
	data.Box.Visible = boxOn
	data.Tracer.Visible = tracerOn
end

Players.PlayerRemoving:Connect(removeESP)

-- Runs after the Deadeye camera step so boxes and tracers match the final camera
RunService:BindToRenderStep("SentrixESP", Enum.RenderPriority.Camera.Value + 2, function()
	-- Find the closest enemy first
	closestPlayer = nil
	local myChar = _lp.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if _cfg.Enabled and myRoot then
		local best = math.huge
		for _, other in ipairs(Players:GetPlayers()) do
			if not isTeammate(other) and shouldShow(other) then
				local root = other.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local d = (root.Position - myRoot.Position).Magnitude
					if d <= _cfg.MaxDistance and d < best then
						best = d
						closestPlayer = other
					end
				end
			end
		end
	end

	for _, other in ipairs(Players:GetPlayers()) do
		updateESP(other)
	end
end)

--------------------------------------------------------------------
-- DEADEYE
--   Hold the Hold Key (Right Click by default, rebindable) to lock on.
--   First person: the camera rotates onto the target.
--   Third person: the camera does NOT move. A small virtual cursor
--                 snaps onto the body part and the aim point is published
--                 as the DeadeyeAimPos attribute for your weapon code.
--------------------------------------------------------------------
local lockedPlayer = nil
local smoothedRot = nil
local cursorActive = false
local reticlePos = nil
local prevMouseIcon = true
local deadeyeStatus = "OFF" -- shown in the menu header

-- Mouse buttons that started on the menu (so using the menu never triggers a lock)
local clickStartedOnGui = {
	[Enum.UserInputType.MouseButton1] = false,
	[Enum.UserInputType.MouseButton2] = false,
	[Enum.UserInputType.MouseButton3] = false,
}

-- True if the cursor is over the Sentrix menu
local function isOverMenu()
	local pos = UserInputService:GetMouseLocation()
	local inset = GuiService:GetGuiInset()
	for _, obj in ipairs(_pg:GetGuiObjectsAtPosition(pos.X - inset.X, pos.Y - inset.Y)) do
		if obj:FindFirstAncestor("Sentrix") then
			return true
		end
	end
	return false
end

-- Remember if a click started on the menu, so using the menu never triggers a lock.
UserInputService.InputBegan:Connect(function(input)
	if clickStartedOnGui[input.UserInputType] ~= nil then
		clickStartedOnGui[input.UserInputType] =
			UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter and isOverMenu()
	end
end)

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true -- ignore non-solid parts so they don't block the lock

-- The circle always sits on the mouse (screen center if the mouse is locked)
local function getAimCenter(cam)
	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		return cam.ViewportSize / 2
	end
	return UserInputService:GetMouseLocation()
end

local function resolvePart(char)
	if _cfg.DeadeyePartIndex == 1 then
		return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	end
	if _cfg.DeadeyePartIndex == 3 then
		return char:FindFirstChild("HumanoidRootPart")
	end
	return char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("HumanoidRootPart")
end

-- Returns the part to aim at (and its pixel distance from the aim center), or nil
local function validTarget(other, cam, center, ignoreRadius)
	if other == _lp then
		return nil
	end
	if _cfg.DeadeyeTeamCheck and isTeammate(other) then
		return nil
	end

	local char = other.Character
	if not char then
		return nil
	end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end
	local part = resolvePart(char)
	if not part then
		return nil
	end

	local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
	if not onScreen then
		return nil
	end
	local pixelDistance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
	if not ignoreRadius and pixelDistance > _cfg.DeadeyeRadius then
		return nil
	end

	if _cfg.DeadeyeWallCheck then
		local filter = { char }
		if _lp.Character then
			table.insert(filter, _lp.Character)
		end
		rayParams.FilterDescendantsInstances = filter
		local origin = cam.CFrame.Position
		if workspace:Raycast(origin, part.Position - origin, rayParams) then
			return nil
		end
	end

	return part, pixelDistance
end

local function pickTarget(cam, center)
	local best, bestScore = nil, math.huge
	for _, other in ipairs(Players:GetPlayers()) do
		local part, pixelDistance = validTarget(other, cam, center, false)
		if part then
			local score = pixelDistance -- closest to the cursor
			if _cfg.DeadeyePriority == 2 then
				score = (part.Position - cam.CFrame.Position).Magnitude
			elseif _cfg.DeadeyePriority == 3 then
				local humanoid = other.Character and other.Character:FindFirstChildOfClass("Humanoid")
				score = humanoid and humanoid.Health or math.huge
			end
			if score < bestScore then
				best, bestScore = other, score
			end
		end
	end
	return best
end

-- Circle color: a fixed color, the UI theme, or a rainbow that cycles
local function getCircleColor(locked)
	local entry = CIRCLE_COLORS[_cfg.CircleColorIndex]
	if entry[3] == "rainbow" then
		return Color3.fromHSV((os.clock() * 0.35) % 1, 0.85, 1)
	elseif entry[3] == "theme" then
		return locked and _th.Cyan or _th.AccentLight
	end
	return entry[2]
end

local function setLockVisual(target)
	local c = getCircleColor(target ~= nil)
	circleStroke.Color = c
	if target then
		circleStroke.Transparency = 0
		circleStroke.Thickness = 2.5
		lockLabel.TextColor3 = c
		lockLabel.Text = "LOCKED  -  " .. target.DisplayName
	else
		circleStroke.Transparency = 0.45
		circleStroke.Thickness = 1.5
		lockLabel.TextColor3 = _th.SubText
		lockLabel.Text = ""
	end
end

-- Hides the virtual cursor, brings the real one back, and clears the published aim data
local function releaseAim()
	if cursorActive then
		cursorActive = false
		vcur.Visible = false
		UserInputService.MouseIconEnabled = prevMouseIcon
		_lp:SetAttribute("DeadeyeAimPos", nil)
		_lp:SetAttribute("DeadeyeCursorPos", nil)
		_lp:SetAttribute("DeadeyeTarget", nil)
	end
	reticlePos = nil
end

local function deadeyeStep(cam, dt)
	local active = _cfg.DeadeyeEnabled
	local third = _cfg.DeadeyeViewIndex == 2
	circle.Visible = active and _cfg.DeadeyeShowCircle

	local center = getAimCenter(cam)
	if active then
		local d = _cfg.DeadeyeRadius * 2
		circle.Size = UDim2.fromOffset(d, d)
		circle.Position = UDim2.fromOffset(center.X, center.Y)
	end

	-- The Hold Key (any key, middle click or right click) works for both views
	local bind = _cfg.DeadeyeHoldKey
	local pressed = bindHeld(bind)
	local guarded = clickStartedOnGui[bind] -- only mouse buttons are tracked, keyboard keys give nil
	if not pressed and guarded ~= nil then
		clickStartedOnGui[bind] = false
	end
	local holding = pressed and not guarded

	if not active or not holding then
		lockedPlayer = nil
		smoothedRot = nil
		releaseAim()
		setLockVisual(nil)
		deadeyeStatus = active and "READY" or "OFF"
		return
	end

	-- Keep the current lock while it stays valid, otherwise pick a new one
	if lockedPlayer and not validTarget(lockedPlayer, cam, center, true) then
		lockedPlayer = nil
	end
	if not lockedPlayer then
		lockedPlayer = pickTarget(cam, center)
		smoothedRot = nil
	end

	if lockedPlayer then
		local part = validTarget(lockedPlayer, cam, center, true)
		if part then
			local strength = math.clamp(_cfg.DeadeyeStrength / 100, 0.01, 1)
			local alpha = 1 - (1 - strength) ^ (dt * 60)
			local camCF = cam.CFrame
			local camPos = camCF.Position

			if third then
				local aimWorld = part.Position
				if _cfg.DeadeyePredict > 0 then
					aimWorld += part.AssemblyLinearVelocity * _cfg.DeadeyePredict
				end

				if not cursorActive then
					cursorActive = true
					prevMouseIcon = UserInputService.MouseIconEnabled
					reticlePos = UserInputService:GetMouseLocation()
				end

				if _cfg.DeadeyeMethodIndex == 1 then
					-- CAMERA PULL: turn the camera just enough that the body part lands exactly
					-- under your REAL mouse cursor. Your gun reads the real cursor, so it hits.
					if vcur.Visible then
						vcur.Visible = false
						UserInputService.MouseIconEnabled = prevMouseIcon
					end
					local toTarget = aimWorld - camPos
					if toTarget.Magnitude > 0.1 then
						local from = cam:ViewportPointToRay(center.X, center.Y).Direction.Unit
						local to = toTarget.Unit
						local axis = from:Cross(to)
						if axis.Magnitude > 1e-4 then
							local angle = math.acos(math.clamp(from:Dot(to), -1, 1))
							cam.CFrame = CFrame.new(camPos)
								* CFrame.fromAxisAngle(axis.Unit, angle * alpha)
								* camCF.Rotation
						end
					end
				else
					-- CURSOR OVERLAY: camera stays put, a drawn cursor glides onto the body part.
					-- Only guns that read DeadeyeAimPos will hit.
					local sp = cam:WorldToViewportPoint(aimWorld)
					reticlePos = reticlePos:Lerp(Vector2.new(sp.X, sp.Y), alpha)
					applyCursorStyle()
					vcur.Position = UDim2.fromOffset(reticlePos.X, reticlePos.Y)
					vcur.Visible = true
					UserInputService.MouseIconEnabled = false
				end

				-- Published for gun code that wants the exact point
				_lp:SetAttribute("DeadeyeAimPos", aimWorld)
				_lp:SetAttribute("DeadeyeCursorPos", reticlePos)
				_lp:SetAttribute("DeadeyeTarget", lockedPlayer.UserId)
			else
				-- FIRST PERSON: rotate the camera onto the target
				releaseAim()
				local aimWorld = part.Position
				if _cfg.DeadeyePredict > 0 then
					aimWorld += part.AssemblyLinearVelocity * _cfg.DeadeyePredict
				end
				local goal = CFrame.lookAt(Vector3.zero, aimWorld - camPos)
				smoothedRot = smoothedRot or camCF.Rotation
				smoothedRot = smoothedRot:Lerp(goal, alpha)
				cam.CFrame = CFrame.new(camPos) * smoothedRot
			end
		else
			releaseAim()
		end
	else
		releaseAim()
	end

	setLockVisual(lockedPlayer)
	if lockedPlayer then
		deadeyeStatus = "LOCKED"
	else
		deadeyeStatus = "NO TARGET"
		lockLabel.Text = "NO TARGET IN CIRCLE"
	end
end

--------------------------------------------------------------------
-- VIEW (FOV + first / third person + hold-to-zoom + freecam)
--------------------------------------------------------------------
local originalFOV = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
local originalMode = _lp.CameraMode
local originalMinZoom = _lp.CameraMinZoomDistance
local originalMaxZoom = _lp.CameraMaxZoomDistance
_cfg.MaxZoom = math.clamp(originalMaxZoom, 20, 500)

local function applyCameraMode(index)
	if index == 1 then
		_lp.CameraMode = originalMode
		_lp.CameraMinZoomDistance = originalMinZoom
		_lp.CameraMaxZoomDistance = originalMaxZoom
	elseif index == 2 then
		_lp.CameraMinZoomDistance = originalMinZoom
		_lp.CameraMaxZoomDistance = originalMaxZoom
		_lp.CameraMode = Enum.CameraMode.LockFirstPerson
	else
		_lp.CameraMode = Enum.CameraMode.Classic
		_lp.CameraMaxZoomDistance = math.max(originalMaxZoom, 20)
		_lp.CameraMinZoomDistance = 12 -- keeps you out of first person
	end
end

-- FREECAM: the camera detaches and flies around while your character stands still.
-- Hold Right Click to look, W/A/S/D to move, E up, Q down, Shift = 3x speed.
local freecam = { Active = false, Yaw = 0, Pitch = 0, Pos = Vector3.zero, SavedType = nil }

local function setFreecam(on)
	local cam = workspace.CurrentCamera
	on = on and cam ~= nil
	_cfg.Freecam = on
	if on == freecam.Active then
		return
	end
	freecam.Active = on

	if on then
		releaseAim()
		freecam.SavedType = cam.CameraType
		freecam.Pos = cam.CFrame.Position
		local look = cam.CFrame.LookVector
		freecam.Yaw = math.atan2(-look.X, -look.Z)
		freecam.Pitch = math.asin(math.clamp(look.Y, -1, 1))
		cam.CameraType = Enum.CameraType.Scriptable
		-- stop WASD / Space from also walking your character
		ContextActionService:BindActionAtPriority(
			"SentrixFreecamSink",
			function()
				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.ContextActionPriority.High.Value,
			Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
			Enum.KeyCode.Space, Enum.KeyCode.Q, Enum.KeyCode.E
		)
	else
		ContextActionService:UnbindAction("SentrixFreecamSink")
		if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
		if cam then
			cam.CameraType = freecam.SavedType or Enum.CameraType.Custom
		end
	end
end

local function freecamStep(cam, dt)
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
	end

	-- hold right click to look around (ignores clicks that started on the menu)
	local rightClick = Enum.UserInputType.MouseButton2
	local pressed = UserInputService:IsMouseButtonPressed(rightClick)
	if not pressed then
		clickStartedOnGui[rightClick] = false
	end
	local looking = pressed and not clickStartedOnGui[rightClick]
	if looking then
		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCurrentPosition then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		end
		local delta = UserInputService:GetMouseDelta()
		freecam.Yaw -= delta.X * 0.0035
		freecam.Pitch = math.clamp(freecam.Pitch - delta.Y * 0.0035, -1.5, 1.5)
	elseif UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end

	local rot = CFrame.Angles(0, freecam.Yaw, 0) * CFrame.Angles(freecam.Pitch, 0, 0)
	local dir = Vector3.zero
	if keyDown(Enum.KeyCode.W) then dir += rot.LookVector end
	if keyDown(Enum.KeyCode.S) then dir -= rot.LookVector end
	if keyDown(Enum.KeyCode.D) then dir += rot.RightVector end
	if keyDown(Enum.KeyCode.A) then dir -= rot.RightVector end
	if keyDown(Enum.KeyCode.E) then dir += Vector3.yAxis end
	if keyDown(Enum.KeyCode.Q) then dir -= Vector3.yAxis end

	if dir.Magnitude > 0 then
		local boost = keyDown(Enum.KeyCode.LeftShift) and 3 or 1
		freecam.Pos += dir.Unit * _cfg.FreecamSpeed * boost * dt
	end
	cam.CFrame = CFrame.new(freecam.Pos) * rot
end

local zoomAlpha, zoomActive = 0, false

-- Runs right after the default camera script so our changes win
RunService:BindToRenderStep("SentrixCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	if _cfg.CustomFOV then
		cam.FieldOfView = _cfg.FOV
	end

	-- Hold the zoom key: FOV eases toward Zoom FOV, and back when released
	local held = bindHeld(_cfg.ZoomKey)
	zoomAlpha += ((held and 1 or 0) - zoomAlpha) * math.min(1, dt * 12)
	if zoomAlpha > 0.003 then
		zoomActive = true
		local base = _cfg.CustomFOV and _cfg.FOV or originalFOV
		cam.FieldOfView = base + (_cfg.ZoomFOV - base) * zoomAlpha
	elseif zoomActive then
		zoomActive = false
		cam.FieldOfView = _cfg.CustomFOV and _cfg.FOV or originalFOV
	end

	if freecam.Active then
		freecamStep(cam, dt)
	else
		deadeyeStep(cam, dt)
	end
end)

--------------------------------------------------------------------
-- NOSTOPING (walk through walls) and FLOAT
--   These are fully independent: Float doesn't need Nostoping on,
--   and Nostoping doesn't turn Float on. Each has its own hotkey.
--------------------------------------------------------------------
local originalCollide = setmetatable({}, { __mode = "k" })

local function restoreCollisions()
	for part, value in pairs(originalCollide) do
		if part.Parent then
			part.CanCollide = value
		end
	end
	table.clear(originalCollide)
end

RunService.Stepped:Connect(function()
	if not _cfg.Nostoping then
		return
	end
	local char = _lp.Character
	if not char then
		return
	end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if originalCollide[part] == nil then
				originalCollide[part] = part.CanCollide
			end
			part.CanCollide = false
		end
	end
end)

-- Anti-gravity: a constant upward force equal to your weight, so standing
-- still while flying means zero drift (velocity alone can't beat gravity,
-- because gravity is added again every physics step).
local antiGrav = {}

local function setAntiGravity(key, root)
	local data = antiGrav[key]
	if data and data.Root ~= root then
		data.Force:Destroy()
		data.Att:Destroy()
		antiGrav[key] = nil
		data = nil
	end
	if not root then
		return
	end
	if not data then
		local att = Instance.new("Attachment")
		att.Name = "SentrixAntiGravity"
		att.Parent = root
		local vf = Instance.new("VectorForce")
		vf.Name = "SentrixAntiGravity"
		vf.Attachment0 = att
		vf.RelativeTo = Enum.ActuatorRelativeTo.World
		vf.ApplyAtCenterOfMass = true
		vf.Force = Vector3.zero
		vf.Parent = root
		data = { Force = vf, Att = att, Root = root }
		antiGrav[key] = data
	end
	data.Force.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
end

RunService.Stepped:Connect(function()
	if not _cfg.FloatEnabled then
		setAntiGravity("float", nil)
		return
	end
	local char = _lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		setAntiGravity("float", nil)
		return
	end
	setAntiGravity("float", root)

	local vy = 0
	if keyDown(Enum.KeyCode.Space) then
		vy = _cfg.FloatVertical
	elseif keyDown(Enum.KeyCode.LeftControl) then
		vy = -_cfg.FloatVertical
	end
	local move = humanoid.MoveDirection * _cfg.FloatSpeed
	root.AssemblyLinearVelocity = Vector3.new(move.X, vy, move.Z)
end)

--------------------------------------------------------------------
-- SPEED HACK (custom WalkSpeed)
--------------------------------------------------------------------
-- Only touches WalkSpeed while Speed Hack is on, and puts back the game's own
-- speed (sprint, slows, etc.) the moment you turn it off.
local speedOriginal = setmetatable({}, { __mode = "k" }) -- Humanoid -> original WalkSpeed

local function applyWalkSpeed()
	local char = _lp.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	if _cfg.SpeedHack then
		if speedOriginal[humanoid] == nil then
			speedOriginal[humanoid] = humanoid.WalkSpeed
		end
		humanoid.WalkSpeed = _cfg.WalkSpeed
	elseif speedOriginal[humanoid] ~= nil then
		humanoid.WalkSpeed = speedOriginal[humanoid]
		speedOriginal[humanoid] = nil
	end
end

RunService.Heartbeat:Connect(applyWalkSpeed)

--------------------------------------------------------------------
-- INFINITE JUMP + BUNNY HOP
--------------------------------------------------------------------
UserInputService.JumpRequest:Connect(function()
	if not _cfg.InfiniteJump then
		return
	end
	local char = _lp.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

-- Bunny hop: hold Space and you keep jumping the moment you land
RunService.Heartbeat:Connect(function()
	if not _cfg.Bhop or not keyDown(Enum.KeyCode.Space) then
		return
	end
	local char = _lp.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 and humanoid.FloorMaterial ~= Enum.Material.Air then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

--------------------------------------------------------------------
-- SPIN (troll): spins your character in place
--------------------------------------------------------------------
RunService.Heartbeat:Connect(function(dt)
	if not _cfg.Spin then
		return
	end
	local char = _lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(_cfg.SpinSpeed) * dt, 0)
	end
end)

--------------------------------------------------------------------
-- ANTI-AFK (stops the 20 minute idle kick)
--------------------------------------------------------------------
_lp.Idled:Connect(function()
	if not _cfg.AntiAFK then
		return
	end
	pcall(function()
		local VirtualUser = game:GetService("VirtualUser")
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end)

--------------------------------------------------------------------
-- JUMP POWER + LOW GRAVITY (the game's own values come back when turned off)
--------------------------------------------------------------------
local applyMovementMods
do
	local jumpOriginal = setmetatable({}, { __mode = "k" }) -- Humanoid -> original jump values
	local originalGravity = nil

	applyMovementMods = function()
		local char = _lp.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			if _cfg.JumpHack then
				if jumpOriginal[humanoid] == nil then
					jumpOriginal[humanoid] = { Power = humanoid.JumpPower, Height = humanoid.JumpHeight }
				end
				if humanoid.UseJumpPower then
					humanoid.JumpPower = _cfg.JumpPower
				else
					humanoid.JumpHeight = (_cfg.JumpPower ^ 2) / (2 * 196.2)
				end
			elseif jumpOriginal[humanoid] ~= nil then
				humanoid.JumpPower = jumpOriginal[humanoid].Power
				humanoid.JumpHeight = jumpOriginal[humanoid].Height
				jumpOriginal[humanoid] = nil
			end
		end

		if _cfg.LowGravity then
			if originalGravity == nil then
				originalGravity = workspace.Gravity
			end
			workspace.Gravity = _cfg.GravityValue
		elseif originalGravity ~= nil then
			workspace.Gravity = originalGravity
			originalGravity = nil
		end
	end

	RunService.Heartbeat:Connect(applyMovementMods)
end

--------------------------------------------------------------------
-- ANTI-VOID + RESPAWN WHERE YOU DIED + JOIN / LEAVE ALERTS
--------------------------------------------------------------------
do
	local lastSafe = nil  -- last spot you were standing on
	local lastAlive = nil -- last position while alive (your death spot)

	RunService.Heartbeat:Connect(function()
		local char = _lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or humanoid.Health <= 0 then
			return
		end

		if humanoid.FloorMaterial ~= Enum.Material.Air then
			lastSafe = root.CFrame
		end
		lastAlive = root.CFrame

		-- falling toward the void: put you back on the last safe spot
		if _cfg.AntiVoid and lastSafe and root.Position.Y < workspace.FallenPartsDestroyHeight + 80 then
			root.CFrame = lastSafe + Vector3.new(0, 4, 0)
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end)

	_lp.CharacterAdded:Connect(function(newChar)
		local spot = lastAlive -- grab it right away, before the new character overwrites it
		if not _cfg.DeathRespawn or not spot then
			return
		end
		local root = newChar:WaitForChild("HumanoidRootPart", 5)
		if root then
			task.wait(0.15)
			root.CFrame = spot
		end
	end)

	Players.PlayerAdded:Connect(function(p)
		if _cfg.JoinAlerts then
			toast(p.DisplayName .. " joined", nil)
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		if _cfg.JoinAlerts then
			toast(p.DisplayName .. " left", nil)
		end
	end)
end

--------------------------------------------------------------------
-- CAR FLIGHT (fly any vehicle you're sitting in)
--------------------------------------------------------------------
local function getSeat()
	local char = _lp.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	return humanoid and humanoid.SeatPart or nil
end

RunService.Stepped:Connect(function()
	if not _cfg.CarFly then
		setAntiGravity("car", nil)
		return
	end
	local seat = getSeat()
	local cam = workspace.CurrentCamera
	if not seat or not cam then
		setAntiGravity("car", nil)
		return
	end

	local root = seat.AssemblyRootPart or seat
	setAntiGravity("car", root)
	local look = cam.CFrame.LookVector
	local right = cam.CFrame.RightVector

	-- W/A/S/D relative to the camera, E up, Q down
	-- (Space isn't used because it makes you jump out of the seat)
	local dir = Vector3.zero
	if keyDown(Enum.KeyCode.W) then dir += look end
	if keyDown(Enum.KeyCode.S) then dir -= look end
	if keyDown(Enum.KeyCode.D) then dir += right end
	if keyDown(Enum.KeyCode.A) then dir -= right end
	if keyDown(Enum.KeyCode.E) then dir += Vector3.yAxis end
	if keyDown(Enum.KeyCode.Q) then dir -= Vector3.yAxis end

	local speed = CAR_SPEEDS[_cfg.CarSpeedIndex][2]
	root.AssemblyLinearVelocity = dir.Magnitude > 0 and dir.Unit * speed or Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero

	-- Turn the car to face where the camera looks and keep it level
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.05 then
		local seatCF = seat.CFrame
		local target = CFrame.lookAt(seatCF.Position, seatCF.Position + flat)
		local newSeatCF = seatCF:Lerp(target, 0.2)
		root.CFrame = newSeatCF * seatCF:Inverse() * root.CFrame
	end
end)

--------------------------------------------------------------------
-- FULLBRIGHT + NO FOG
--------------------------------------------------------------------
;(function()
local FULLBRIGHT_PROPS = { "Brightness", "ClockTime", "GlobalShadows", "Ambient", "OutdoorAmbient" }
local FOG_PROPS = { "FogStart", "FogEnd" }

local savedLighting = {}
local savedAtmosphere = setmetatable({}, { __mode = "k" })
local fullbrightApplied, noFogApplied = false, false

local function saveProps(props)
	for _, prop in ipairs(props) do
		if savedLighting[prop] == nil then
			savedLighting[prop] = Lighting[prop]
		end
	end
end

local function restoreProps(props)
	for _, prop in ipairs(props) do
		if savedLighting[prop] ~= nil then
			Lighting[prop] = savedLighting[prop]
			savedLighting[prop] = nil
		end
	end
end

-- Re-applied every frame so the game can't switch it back
RunService.Heartbeat:Connect(function()
	if _cfg.Fullbright then
		if not fullbrightApplied then
			fullbrightApplied = true
			saveProps(FULLBRIGHT_PROPS)
		end
		Lighting.Brightness = 2
		if not _cfg.TimeControl then
			Lighting.ClockTime = 14
		end
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(190, 190, 190)
		Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
	elseif fullbrightApplied then
		fullbrightApplied = false
		restoreProps(FULLBRIGHT_PROPS)
	end

	if _cfg.NoFog then
		if not noFogApplied then
			noFogApplied = true
			saveProps(FOG_PROPS)
		end
		Lighting.FogStart = 0
		Lighting.FogEnd = 1e9
		for _, child in ipairs(Lighting:GetChildren()) do
			if child:IsA("Atmosphere") then
				if not savedAtmosphere[child] then
					savedAtmosphere[child] = { Density = child.Density, Haze = child.Haze }
				end
				child.Density = 0
				child.Haze = 0
			end
		end
	elseif noFogApplied then
		noFogApplied = false
		restoreProps(FOG_PROPS)
		for atmosphere, original in pairs(savedAtmosphere) do
			if atmosphere.Parent then
				atmosphere.Density = original.Density
				atmosphere.Haze = original.Haze
			end
		end
		table.clear(savedAtmosphere)
	end
end)

end)()

--------------------------------------------------------------------
-- TIME CONTROL (lock the time of day; the game's own time comes back when off)
--------------------------------------------------------------------
do
	local savedClock = nil
	RunService.Heartbeat:Connect(function()
		if _cfg.TimeControl then
			if savedClock == nil then
				savedClock = Lighting.ClockTime
			end
			Lighting.ClockTime = _cfg.TimeOfDay
		elseif savedClock ~= nil then
			Lighting.ClockTime = savedClock
			savedClock = nil
		end
	end)
end

--------------------------------------------------------------------
-- COLOR FILTER (brightness / contrast / saturation / tint)
--------------------------------------------------------------------
do
	local effect = nil
	RunService.Heartbeat:Connect(function()
		if _cfg.ColorFilter then
			if not effect then
				effect = Instance.new("ColorCorrectionEffect")
				effect.Name = "SentrixColorFilter"
				effect.Parent = Lighting
			end
			effect.Brightness = _cfg.FilterBrightness
			effect.Contrast = _cfg.FilterContrast
			effect.Saturation = _cfg.FilterSaturation
			effect.TintColor = FILTER_TINTS[_cfg.FilterTintIndex][2]
		elseif effect then
			effect:Destroy()
			effect = nil
		end
	end)
end

--------------------------------------------------------------------
-- AIRWALK (a glowing platform follows your feet; E raises it, Q lowers it)
--------------------------------------------------------------------
do
	local platform = nil
	local platformY = 0

	RunService.Heartbeat:Connect(function(dt)
		local char = _lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if not _cfg.Airwalk or not root or not humanoid then
			if platform then
				platform:Destroy()
				platform = nil
			end
			return
		end

		if not platform then
			platform = Instance.new("Part")
			platform.Name = "SentrixAirwalk"
			platform.Anchored = true
			platform.Size = Vector3.new(10, 0.5, 10)
			platform.Material = Enum.Material.Neon
			platform.Color = _th.Accent
			platform.Transparency = 0.75
			platform.CastShadow = false
			platform.CanQuery = false
			platform.Parent = workspace.CurrentCamera or workspace
			-- start right under your feet
			platformY = root.Position.Y - (humanoid.HipHeight + root.Size.Y / 2)
		end

		if keyDown(Enum.KeyCode.E) then
			platformY += 14 * dt
		elseif keyDown(Enum.KeyCode.Q) then
			platformY -= 14 * dt
		end
		platform.CFrame = CFrame.new(root.Position.X, platformY - 0.25, root.Position.Z)
	end)
end

--------------------------------------------------------------------
-- GOD MODE
--------------------------------------------------------------------
local setGodMode
do
local godChar = nil
local godConn = nil

function setGodMode(on)
	_cfg.GodMode = on
	local char = _lp.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, not on)
	end
	if not on then
		godChar = nil
		if godConn then
			godConn:Disconnect()
			godConn = nil
		end
	end
end

RunService.Heartbeat:Connect(function()
	if not _cfg.GodMode then
		return
	end
	local char = _lp.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	-- New character (respawn): set it up again
	if godChar ~= char then
		godChar = char
		if godConn then
			godConn:Disconnect()
		end
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		godConn = humanoid.HealthChanged:Connect(function()
			if _cfg.GodMode and humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth then
				humanoid.Health = humanoid.MaxHealth
			end
		end)
	end

	if humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth then
		humanoid.Health = humanoid.MaxHealth
	end
end)

end

--------------------------------------------------------------------
-- TELEPORT TO PLAYER (full or partial username / display name)
--------------------------------------------------------------------
local function findPlayer(query)
	query = string.lower(query:match("^%s*(.-)%s*$"))
	if query == "" then
		return nil
	end

	local prefixMatch = nil
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= _lp then
			local name = string.lower(other.Name)
			local display = string.lower(other.DisplayName)
			if name == query or display == query then
				return other -- exact match wins
			end
			if not prefixMatch and (name:sub(1, #query) == query or display:sub(1, #query) == query) then
				prefixMatch = other
			end
		end
	end
	return prefixMatch
end

-- Remembers where you were before a teleport, so "Return To Previous Spot" can bring you back
local lastSpot = nil

local function rememberSpot()
	local root = _lp.Character and _lp.Character:FindFirstChild("HumanoidRootPart")
	if root then
		lastSpot = root.CFrame
	end
end

-- Swaps you with your previous spot (press again to go back the other way). Returns (message, success)
local function returnToLastSpot()
	local root = _lp.Character and _lp.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return "You have no character", false
	end
	if not lastSpot then
		return "No previous spot yet", false
	end
	local here = root.CFrame
	root.CFrame = lastSpot
	root.AssemblyLinearVelocity = Vector3.zero
	lastSpot = here
	return "Returned to previous spot", true
end

-- Teleports to a specific player. Returns (message, success)
local function teleportToPlayerObject(target)
	local targetRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if not targetRoot then
		return target.DisplayName .. " has no character", false
	end

	local myChar = _lp.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then
		return "You have no character", false
	end

	rememberSpot()
	myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 2, 4)
	myRoot.AssemblyLinearVelocity = Vector3.zero
	return "Teleported to " .. target.DisplayName, true
end

-- Returns (message, success)
local function teleportToPlayer(text)
	local target = findPlayer(text)
	if not target then
		return "No player found", false
	end
	return teleportToPlayerObject(target)
end

--------------------------------------------------------------------
-- SPECTATE (client only: your camera follows another player)
--------------------------------------------------------------------
local spectating = nil

local function stopSpectate()
	spectating = nil
	local cam = workspace.CurrentCamera
	local humanoid = _lp.Character and _lp.Character:FindFirstChildOfClass("Humanoid")
	if cam and humanoid then
		cam.CameraSubject = humanoid
	end
end

-- Returns (message, success)
local function startSpectate(player)
	if player == _lp then
		stopSpectate()
		return "Back to your character", true
	end
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera
	if not humanoid or not cam then
		return player.DisplayName .. " has no character", false
	end
	spectating = player
	cam.CameraSubject = humanoid
	return "Spectating " .. player.DisplayName, true
end

-- Keeps following the player across their respawns
RunService.Heartbeat:Connect(function()
	if not spectating then
		return
	end
	if not spectating.Parent then
		stopSpectate()
		return
	end
	local cam = workspace.CurrentCamera
	local humanoid = spectating.Character and spectating.Character:FindFirstChildOfClass("Humanoid")
	if cam and humanoid and cam.CameraSubject ~= humanoid then
		cam.CameraSubject = humanoid
	end
end)

--------------------------------------------------------------------
-- PLAYER FOLLOW MODES (troll): orbit, follow, or sit on someone's head
--   Only one mode runs at a time. Started from the Player Control panel.
--------------------------------------------------------------------
local followTarget = nil
local orbitAngle = 0

local function setFollowMode(mode, target)
	if _cfg.Headsit and mode ~= "Headsit" then
		local humanoid = _lp.Character and _lp.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Sit = false
		end
	end
	_cfg.Orbit, _cfg.Follow, _cfg.Headsit = false, false, false
	followTarget = nil
	if mode and target then
		_cfg[mode] = true
		followTarget = target
	end
end

RunService.Heartbeat:Connect(function(dt)
	if not (_cfg.Orbit or _cfg.Follow or _cfg.Headsit) then
		return
	end
	local target = followTarget
	if not target or target.Parent ~= Players then
		setFollowMode(nil)
		return
	end

	local tchar = target.Character
	local troot = tchar and tchar:FindFirstChild("HumanoidRootPart")
	local char = _lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not troot or not root or not humanoid then
		return
	end

	if _cfg.Orbit then
		orbitAngle += _cfg.OrbitSpeed * dt
		local offset = Vector3.new(
			math.cos(orbitAngle) * _cfg.OrbitRadius,
			_cfg.OrbitHeight,
			math.sin(orbitAngle) * _cfg.OrbitRadius
		)
		root.CFrame = CFrame.lookAt(troot.Position + offset, troot.Position)
		root.AssemblyLinearVelocity = Vector3.zero
	elseif _cfg.Follow then
		humanoid:MoveTo(troot.Position - troot.CFrame.LookVector * 4)
	elseif _cfg.Headsit then
		local head = tchar:FindFirstChild("Head") or troot
		root.CFrame = head.CFrame * CFrame.new(0, 2.2, 0)
		root.AssemblyLinearVelocity = Vector3.zero
		humanoid.Sit = true
	end
end)

--------------------------------------------------------------------
-- CLICK TELEPORT (hold Ctrl + left click to teleport to the cursor)
--------------------------------------------------------------------
do
local clickTpParams = RaycastParams.new()
clickTpParams.FilterType = Enum.RaycastFilterType.Exclude

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not _cfg.ClickTP then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
		return
	end
	if not (keyDown(Enum.KeyCode.LeftControl) or keyDown(Enum.KeyCode.RightControl)) then
		return
	end

	local cam = workspace.CurrentCamera
	local char = _lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not cam or not root then
		return
	end

	local pos = UserInputService:GetMouseLocation()
	local ray = cam:ViewportPointToRay(pos.X, pos.Y)
	clickTpParams.FilterDescendantsInstances = { char }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 3000, clickTpParams)
	if hit then
		rememberSpot()
		root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3.5, 0)) * root.CFrame.Rotation
		root.AssemblyLinearVelocity = Vector3.zero
	end
end)
end

--------------------------------------------------------------------
-- WAYPOINTS (saved this session only) + in-world markers
--------------------------------------------------------------------
local waypoints = {}

-- Returns (message, success)
local function saveWaypoint(name)
	local root = _lp.Character and _lp.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return "You have no character", false
	end
	if #waypoints >= 25 then
		return "Waypoint limit reached", false
	end
	name = name:match("^%s*(.-)%s*$")
	if name == "" then
		name = "Waypoint " .. (#waypoints + 1)
	end
	table.insert(waypoints, { Name = name, CFrame = root.CFrame })
	return "Saved " .. name, true
end

local function gotoWaypoint(index)
	local wp = waypoints[index]
	local root = _lp.Character and _lp.Character:FindFirstChild("HumanoidRootPart")
	if wp and root then
		rememberSpot()
		root.CFrame = wp.CFrame
		root.AssemblyLinearVelocity = Vector3.zero
		return "Teleported to " .. wp.Name, true
	end
	return "Can't teleport right now", false
end

-- Floating name + distance tags over every saved waypoint
do
	local markers = {} -- waypoint table -> { Part, Distance }
	local clock = 0

	local function makeMarker(wp)
		local part = Instance.new("Part")
		part.Name = "SentrixWaypoint"
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Size = Vector3.new(1, 1, 1)
		part.CFrame = wp.CFrame
		part.Parent = workspace.CurrentCamera or workspace

		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(160, 44)
		gui.StudsOffset = Vector3.new(0, 3, 0)
		gui.AlwaysOnTop = true
		gui.Adornee = part
		gui.Parent = part

		local nameLabel = Instance.new("TextLabel")
		nameLabel.BackgroundTransparency = 1
		nameLabel.Size = UDim2.new(1, 0, 0, 22)
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.TextSize = 15
		nameLabel.TextColor3 = _th.AccentLight
		nameLabel.TextStrokeTransparency = 0.4
		nameLabel.Text = wp.Name
		nameLabel.Parent = gui

		local distLabel = Instance.new("TextLabel")
		distLabel.BackgroundTransparency = 1
		distLabel.Position = UDim2.new(0, 0, 0, 22)
		distLabel.Size = UDim2.new(1, 0, 0, 18)
		distLabel.Font = Enum.Font.GothamMedium
		distLabel.TextSize = 12
		distLabel.TextColor3 = Color3.new(1, 1, 1)
		distLabel.TextStrokeTransparency = 0.4
		distLabel.Text = ""
		distLabel.Parent = gui

		return { Part = part, Distance = distLabel }
	end

	RunService.Heartbeat:Connect(function(dt)
		if not _cfg.WaypointMarkers then
			for wp, m in pairs(markers) do
				m.Part:Destroy()
				markers[wp] = nil
			end
			return
		end

		-- drop markers for deleted waypoints, add markers for new ones
		local alive = {}
		for _, wp in ipairs(waypoints) do
			alive[wp] = true
			if not markers[wp] then
				markers[wp] = makeMarker(wp)
			end
		end
		for wp, m in pairs(markers) do
			if not alive[wp] then
				m.Part:Destroy()
				markers[wp] = nil
			end
		end

		clock += dt
		if clock < 0.2 then
			return
		end
		clock = 0
		local root = _lp.Character and _lp.Character:FindFirstChild("HumanoidRootPart")
		for wp, m in pairs(markers) do
			if root then
				m.Distance.Text = string.format("%d studs", math.floor((wp.CFrame.Position - root.Position).Magnitude))
			end
		end
	end)
end

--------------------------------------------------------------------
-- SERVER TOOLS
--------------------------------------------------------------------
local function rejoinServer()
	local ok = pcall(function()
		if game.JobId ~= "" then
			game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, _lp)
		else
			game:GetService("TeleportService"):Teleport(game.PlaceId, _lp)
		end
	end)
	return ok and "Rejoining..." or "Rejoin failed", ok
end

local function joinNewServer()
	local ok = pcall(function()
		game:GetService("TeleportService"):Teleport(game.PlaceId, _lp)
	end)
	return ok and "Joining a new server..." or "Teleport failed", ok
end

--------------------------------------------------------------------
-- LOADOUT CODES: export which features are on as a short code, import it later
--   Codes look like  SX1:Enabled,Bhop,Fullbright
--   Features that need a target or change your camera are left out.
--------------------------------------------------------------------
local LOADOUT_EXCLUDE = { Orbit = true, Follow = true, Headsit = true, Freecam = true }

local function setFeature(key, on)
	if key == "GodMode" then
		setGodMode(on)
	elseif key == "Freecam" then
		setFreecam(on)
	else
		_cfg[key] = on
		if key == "Nostoping" and not on then
			restoreCollisions()
		elseif key == "CustomFOV" and not on and workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = originalFOV
		end
	end
	local setter = switchSetters[key]
	if setter then
		setter(on)
	end
end

local function exportLoadout()
	local keys = {}
	for _, f in ipairs(FEATURES) do
		if _cfg[f[2]] == true and not LOADOUT_EXCLUDE[f[2]] then
			table.insert(keys, f[2])
		end
	end
	return "SX1:" .. table.concat(keys, ",")
end

-- Returns (message, success)
local function importLoadout(text)
	text = text:match("^%s*(.-)%s*$")
	local body = text:match("^SX1:(.*)$")
	if not body then
		return "Not a Sentrix loadout code", false
	end
	local wanted = {}
	for key in string.gmatch(body, "[^,%s]+") do
		wanted[key] = true
	end
	local count = 0
	for _, f in ipairs(FEATURES) do
		local key = f[2]
		if not LOADOUT_EXCLUDE[key] then
			local on = wanted[key] == true
			if (_cfg[key] == true) ~= on then
				setFeature(key, on)
			end
			if on then
				count += 1
			end
		end
	end
	return string.format("Loaded %d feature%s", count, count == 1 and "" or "s"), true
end

--------------------------------------------------------------------
-- UI HELPERS
--------------------------------------------------------------------
local CARD_RADIUS = 10

local function makeLabel(parent, text, size, color, font)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextSize = size
	l.TextColor3 = color
	l.Font = font or Enum.Font.GothamMedium
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Parent = parent
	return l
end

local function newOrder()
	local n = 0
	return function()
		n += 1
		return n
	end
end

-- Search registry: every control registers its title so the search box can filter them
local sectionInfo = {} -- section body frame -> { Holder, Title, Page, Expanded }
local rowText = {}     -- control frame -> lowercase title
local TIPS = {
	["Enable Wreath"] = "See players through walls with names, health and boxes",
	["Enable Deadeye"] = "Hold your Hold Key to lock onto the nearest player in the circle",
	["Nostoping"] = "Walk straight through walls and objects",
	["Float"] = "Hover and fly: Space goes up, Ctrl goes down",
	["Speed Hack"] = "Run faster than the game normally allows",
	["Infinite Jump"] = "Jump again while you are in the air",
	["Bunny Hop (hold Space)"] = "Hold Space to keep jumping the moment you land",
	["Jump Hack"] = "Jump higher with the Jump Power slider",
	["Low Gravity"] = "Float down slowly; the game's gravity comes back when off",
	["Fly Car"] = "Fly any vehicle you are sitting in",
	["Spin Character"] = "Spin your character in place",
	["God Mode"] = "Keep your health full",
	["Custom FOV"] = "Set your own field of view",
	["Freecam"] = "Detach the camera and fly around while your character stays put",
	["Time Control"] = "Lock the time of day",
	["Airwalk"] = "Walk on air: a glowing platform follows your feet (E up, Q down)",
	["Color Filter"] = "Tint and grade the whole screen with brightness, contrast and saturation",
	["Fullbright"] = "Remove darkness and shadows",
	["No Fog"] = "Remove fog and haze",
	["Ctrl + Click Teleport"] = "Hold Ctrl and left click to teleport to the cursor",
	["Waypoint Markers"] = "Show floating tags over your saved waypoints",
	["Stats HUD (FPS / ping)"] = "Small FPS, ping and player count readout",
	["Show Coordinates + Speed"] = "Adds your position and speed to the Stats HUD",
	["Crosshair"] = "Draw a crosshair in the middle of the screen",
	["Anti-Void"] = "Put you back on solid ground if you fall into the void",
	["Respawn Where You Died"] = "Respawn at the spot where you last died",
	["Anti-AFK"] = "Stops the 20 minute idle kick",
	["Player Join / Leave Alerts"] = "Pop-up when someone joins or leaves",
	["Return To Previous Spot"] = "Swap places with where you were before your last teleport",
	["Disable All Features"] = "Turn every feature off at once",
	["Chat Log Overlay"] = "Show every chat message on screen, even if the game hides its chat window",
	["Force Chat Visible"] = "Keep switching the game's own chat window back on",
	["Panic Key (disable all)"] = "Press this key to instantly turn everything off",
}

local function reg(row, text)
	rowText[row] = string.lower(text .. " " .. (TIPS[text] or ""))
	local tip = TIPS[text]
	if tip then
		row.MouseEnter:Connect(function()
			if _th.SetHint then
				_th.SetHint(tip)
			end
		end)
		row.MouseLeave:Connect(function()
			if _th.SetHint then
				_th.SetHint(nil)
			end
		end)
	end
end

-- Which settings key each toggle controls (so Disable All / hotkeys can flip the switch)
local TITLE_TO_KEY = {
	["Enable Wreath"] = "Enabled",
	["Enable Deadeye"] = "DeadeyeEnabled",
	["Nostoping"] = "Nostoping",
	["Float"] = "FloatEnabled",
	["Speed Hack"] = "SpeedHack",
	["Infinite Jump"] = "InfiniteJump",
	["Bunny Hop (hold Space)"] = "Bhop",
	["Jump Hack"] = "JumpHack",
	["Low Gravity"] = "LowGravity",
	["Anti-Void"] = "AntiVoid",
	["Respawn Where You Died"] = "DeathRespawn",
	["Fly Car"] = "CarFly",
	["Spin Character"] = "Spin",
	["God Mode"] = "GodMode",
	["Custom FOV"] = "CustomFOV",
	["Freecam"] = "Freecam",
	["Time Control"] = "TimeControl",
	["Airwalk"] = "Airwalk",
	["Color Filter"] = "ColorFilter",
	["Fullbright"] = "Fullbright",
	["No Fog"] = "NoFog",
	["Ctrl + Click Teleport"] = "ClickTP",
	["Waypoint Markers"] = "WaypointMarkers",
	["Stats HUD (FPS / ping)"] = "StatsHUD",
	["Crosshair"] = "Crosshair",
	["Chat Log Overlay"] = "ChatOverlay",
	["Force Chat Visible"] = "ForceChat",
}

-- Names shown when two actions end up on the same key
local BIND_LABELS = {
	WreathKey = "Wreath", DeadeyeKey = "Deadeye", DeadeyeHoldKey = "Deadeye hold",
	NostopingKey = "Nostoping", FloatKey = "Float", ZoomKey = "Zoom", FreecamKey = "Freecam",
	MenuKey = "Menu toggle", PanicKey = "Panic",
}

-- Card background shared by every row
local function styleCard(card, height, order)
	card.Size = UDim2.new(1, 0, 0, height)
	card.BackgroundColor3 = _th.Surface
	card.BackgroundTransparency = 0.3
	card.BorderSizePixel = 0
	card.LayoutOrder = order
	corner(card, CARD_RADIUS)

	-- very soft top-to-bottom shading gives the cards a little depth
	local shade = Instance.new("UIGradient")
	shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 215))
	shade.Rotation = 90
	shade.Parent = card

	return outline(card, _th.Border, 0.6)
end

local function createRow(parent, height, order)
	local row = Instance.new("TextButton")
	row.Text = ""
	row.AutoButtonColor = false
	row.ClipsDescendants = true
	local stroke = styleCard(row, height, order)
	row.Parent = parent

	local hovering = false
	local function paint(pressed)
		local lit = hovering or pressed
		TweenService:Create(row, TweenInfo.new(pressed and 0.06 or 0.18, Enum.EasingStyle.Quad), {
			BackgroundColor3 = lit and _th.SurfaceHover or _th.Surface,
			BackgroundTransparency = pressed and 0 or (hovering and 0.12 or 0.3),
		}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.16), {
			Transparency = lit and 0.25 or 0.6,
			Color = lit and _th.Accent or _th.Border,
		}):Play()
	end

	row.MouseEnter:Connect(function()
		hovering = true
		paint(false)
	end)
	row.MouseLeave:Connect(function()
		hovering = false
		paint(false)
	end)
	row.MouseButton1Down:Connect(function(x, y)
		paint(true)

		-- soft ripple that grows out from the click point
		local ui = math.max(_cfg.MenuScale, 0.1)
		local rel = (Vector2.new(x, y) - row.AbsolutePosition) / ui
		local size = (row.AbsoluteSize.X / ui) * 1.4
		local ripple = Instance.new("Frame")
		ripple.AnchorPoint = Vector2.new(0.5, 0.5)
		ripple.Position = UDim2.fromOffset(rel.X, rel.Y)
		ripple.Size = UDim2.fromOffset(0, 0)
		ripple.BackgroundColor3 = _th.AccentLight
		ripple.BackgroundTransparency = 0.8
		ripple.BorderSizePixel = 0
		ripple.Parent = row
		corner(ripple, 1000)
		TweenService:Create(ripple, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
		}):Play()
		game:GetService("Debris"):AddItem(ripple, 0.55)
	end)
	row.MouseButton1Up:Connect(function()
		paint(false)
	end)
	row.Activated:Connect(function()
		uiClick(1)
	end)
	return row
end

-- Collapsible section. Returns the BODY frame: put the section's rows inside it.
local function createSection(parent, text, order, startCollapsed)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Size = UDim2.new(1, 0, 0, 0)
	holder.AutomaticSize = Enum.AutomaticSize.Y
	holder.LayoutOrder = order
	holder.Parent = parent

	local holderLayout = Instance.new("UIListLayout")
	holderLayout.Padding = UDim.new(0, 6)
	holderLayout.SortOrder = Enum.SortOrder.LayoutOrder
	holderLayout.Parent = holder

	local head = Instance.new("TextButton")
	head.Text = ""
	head.AutoButtonColor = false
	head.BackgroundTransparency = 1
	head.BorderSizePixel = 0
	head.Size = UDim2.new(1, 0, 0, 30)
	head.LayoutOrder = 0
	head.Parent = holder

	local dot = accentFill(head, 45)
	dot.AnchorPoint = Vector2.new(0, 0.5)
	dot.Position = UDim2.new(0, 4, 0.5, 2)
	dot.Size = UDim2.fromOffset(6, 6)
	corner(dot, 3)

	local titleText = string.upper(text)
	local okSize, textSize = pcall(function()
		return game:GetService("TextService"):GetTextSize(titleText, 11, Enum.Font.GothamBold, Vector2.new(1000, 20))
	end)
	local labelWidth = (okSize and textSize.X or 100) + 8

	local label = makeLabel(head, titleText, 11, _th.AccentLight, Enum.Font.GothamBold)
	label.Position = UDim2.new(0, 18, 0, 4)
	label.Size = UDim2.new(0, labelWidth, 1, -4)

	-- thin fading line that runs from the title to the chevron
	local line = Instance.new("Frame")
	line.Position = UDim2.new(0, 18 + labelWidth + 6, 0.5, 2)
	line.Size = UDim2.new(1, -(18 + labelWidth + 6 + 34), 0, 1)
	line.BackgroundColor3 = _th.Accent
	line.BorderSizePixel = 0
	line.Parent = head
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new(0.45, 1)
	fade.Parent = line

	local chevron = makeLabel(head, ">", 13, _th.SubText, Enum.Font.GothamBold)
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, -8, 0.5, 2)
	chevron.Size = UDim2.fromOffset(16, 16)
	chevron.TextXAlignment = Enum.TextXAlignment.Center

	local body = Instance.new("Frame")
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.Size = UDim2.new(1, 0, 0, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.LayoutOrder = 1
	body.Parent = holder

	local bodyLayout = Instance.new("UIListLayout")
	bodyLayout.Padding = UDim.new(0, 6)
	bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bodyLayout.Parent = body

	local expanded = not startCollapsed
	body.Visible = expanded
	chevron.Rotation = expanded and 90 or 0
	sectionInfo[body] = { Holder = holder, Title = string.lower(text), Page = parent, Expanded = expanded }

	local function setExpanded(value)
		expanded = value
		sectionInfo[body].Expanded = expanded
		body.Visible = expanded
		TweenService:Create(chevron, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
			Rotation = expanded and 90 or 0,
		}):Play()
	end
	sectionInfo[body].Set = setExpanded

	head.Activated:Connect(function()
		setExpanded(not expanded)
		uiClick(expanded and 1.1 or 0.9)
	end)
	head.MouseEnter:Connect(function()
		TweenService:Create(chevron, TweenInfo.new(0.15), { TextColor3 = _th.Text }):Play()
	end)
	head.MouseLeave:Connect(function()
		TweenService:Create(chevron, TweenInfo.new(0.15), { TextColor3 = _th.SubText }):Play()
	end)

	return body
end

-- A small rounded value tag (used by sliders)
local function createChip(parent, text, color)
	local chip = Instance.new("TextLabel")
	chip.AnchorPoint = Vector2.new(1, 0)
	chip.Position = UDim2.new(1, -14, 0, 9)
	chip.Size = UDim2.fromOffset(0, 22)
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.BackgroundColor3 = _th.Inset
	chip.BackgroundTransparency = 0.1
	chip.BorderSizePixel = 0
	chip.Font = Enum.Font.GothamBold
	chip.TextSize = 11
	chip.TextColor3 = color or _th.AccentLight
	chip.Text = text
	chip.Parent = parent
	corner(chip, 11)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = chip
	return chip
end

-- Returns a setter: setSwitch(newState) updates the switch visuals only
-- (it does NOT call the callback, so hotkeys can flip it without double toggling)
local function createToggle(parent, text, default, order, callback, notify)
	local row = createRow(parent, 44, order)
	reg(row, text)

	-- side bar that lights up while the toggle is on
	local sideBar = accentFill(row, 90)
	sideBar.AnchorPoint = Vector2.new(0, 0.5)
	sideBar.Position = UDim2.new(0, 0, 0.5, 0)
	sideBar.Size = UDim2.new(0, 3, 0, 0)
	corner(sideBar, 2)

	local label = makeLabel(row, text, 13, _th.Text)
	label.Position = UDim2.new(0, 16, 0, 0)
	label.Size = UDim2.new(1, -112, 1, 0)

	local stateText = makeLabel(row, "OFF", 10, _th.SubText, Enum.Font.GothamBold)
	stateText.AnchorPoint = Vector2.new(1, 0.5)
	stateText.Position = UDim2.new(1, -68, 0.5, 0)
	stateText.Size = UDim2.fromOffset(32, 14)
	stateText.TextXAlignment = Enum.TextXAlignment.Right

	local switch = Instance.new("Frame")
	switch.AnchorPoint = Vector2.new(1, 0.5)
	switch.Position = UDim2.new(1, -14, 0.5, 0)
	switch.Size = UDim2.fromOffset(44, 24)
	switch.BackgroundColor3 = _th.Track
	switch.BorderSizePixel = 0
	switch.Parent = row
	corner(switch, 12)
	local glow = outline(switch, _th.Accent, 1, 2)

	local onFill = accentFill(switch, 0)
	onFill.Size = UDim2.fromScale(1, 1)
	onFill.BackgroundTransparency = 1
	corner(onFill, 12)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Size = UDim2.fromOffset(18, 18)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.ZIndex = 2
	knob.Parent = switch
	corner(knob, 9)

	local state = default
	local function render(animate)
		local info = TweenInfo.new(animate and 0.22 or 0, Enum.EasingStyle.Quint)
		TweenService:Create(onFill, info, { BackgroundTransparency = state and 0 or 1 }):Play()
		TweenService:Create(glow, info, { Transparency = state and 0.4 or 1 }):Play()
		TweenService:Create(sideBar, info, { Size = UDim2.new(0, 3, 0, state and 22 or 0) }):Play()
		TweenService:Create(label, info, { TextColor3 = state and _th.Text or _th.SubText }):Play()
		stateText.Text = state and "ON" or "OFF"
		TweenService:Create(stateText, info, { TextColor3 = state and _th.Good or _th.SubText }):Play()
		TweenService:Create(knob, TweenInfo.new(animate and 0.3 or 0, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(18, 18),
			Position = state and UDim2.new(0, 23, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		}):Play()
	end
	render(false)

	-- knob stretches while pressed, then springs back
	row.MouseButton1Down:Connect(function()
		TweenService:Create(knob, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
			Size = UDim2.fromOffset(24, 18),
			Position = state and UDim2.new(0, 17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		}):Play()
	end)
	row.MouseLeave:Connect(function()
		render(true)
	end)

	row.Activated:Connect(function()
		state = not state
		render(true)
		if state then
			-- little glow burst when something switches on
			glow.Thickness = 6
			TweenService:Create(glow, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Thickness = 2 }):Play()
		end
		callback(state)
		local syncKey = TITLE_TO_KEY[text]
		if syncKey and switchSetters[syncKey] then
			switchSetters[syncKey](state)
		end
		if notify then
			toast(notify, state)
		end
	end)

	local setter = function(newState)
		state = newState
		render(true)
	end
	local key = TITLE_TO_KEY[text]
	if key then
		local list = switchSetters["list:" .. key]
		if not list then
			list = {}
			switchSetters["list:" .. key] = list
			switchSetters[key] = function(v)
				for _, f in ipairs(list) do
					f(v)
				end
			end
		end
		table.insert(list, setter)
	end
	return setter
end

local function createSlider(parent, text, min, max, default, order, format, callback)
	local row = Instance.new("Frame")
	local rowStroke = styleCard(row, 62, order)
	row.Parent = parent
	reg(row, text)

	local dragging, hovering = false, false
	local function paintRow()
		local lit = dragging or hovering
		TweenService:Create(rowStroke, TweenInfo.new(0.16), {
			Transparency = lit and 0.3 or 0.6,
			Color = lit and _th.Accent or _th.Border,
		}):Play()
	end
	row.MouseEnter:Connect(function()
		hovering = true
		paintRow()
	end)
	row.MouseLeave:Connect(function()
		hovering = false
		paintRow()
	end)

	local label = makeLabel(row, text, 13, _th.Text)
	label.Position = UDim2.new(0, 16, 0, 10)
	label.Size = UDim2.new(0.55, 0, 0, 22)

	local chip = createChip(row, format(default))

	local hit = Instance.new("Frame")
	hit.BackgroundTransparency = 1
	hit.Position = UDim2.new(0, 16, 0, 38)
	hit.Size = UDim2.new(1, -32, 0, 20)
	hit.Parent = row

	local track = Instance.new("Frame")
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, 0, 0.5, 0)
	track.Size = UDim2.new(1, 0, 0, 6)
	track.BackgroundColor3 = _th.Track
	track.BorderSizePixel = 0
	track.Parent = hit
	corner(track, 3)

	local startAlpha = (default - min) / (max - min)

	local fill = accentFill(track, 0)
	fill.Size = UDim2.new(startAlpha, 0, 1, 0)
	corner(fill, 3)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(startAlpha, 0, 0.5, 0)
	knob.Size = UDim2.fromOffset(16, 16)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.ZIndex = 2
	knob.Parent = track
	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(0.5, 0)
	knobCorner.Parent = knob
	outline(knob, _th.Accent, 0, 2.5)

	local function grow(big)
		TweenService:Create(knob, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = big and UDim2.fromOffset(22, 22) or UDim2.fromOffset(16, 16),
		}):Play()
		TweenService:Create(chip, TweenInfo.new(0.16), {
			TextColor3 = big and Color3.new(1, 1, 1) or _th.AccentLight,
		}):Play()
	end

	local current = default
	local lastTick = -1

	local function applyAlpha(alpha, fromDrag)
		alpha = math.clamp(alpha, 0, 1)
		local value = min + (max - min) * alpha
		current = value
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		chip.Text = format(value)
		callback(value)
		if fromDrag then
			-- a soft tick every 10% while you drag
			local bucket = math.floor(alpha * 10)
			if bucket ~= lastTick then
				lastTick = bucket
				uiClick(1.2 + alpha * 0.6, 0.07)
			end
		end
	end

	local function setFromX(x)
		applyAlpha((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, true)
	end

	-- click the value to type an exact number
	local chipHit = Instance.new("TextButton")
	chipHit.AnchorPoint = Vector2.new(1, 0)
	chipHit.Position = UDim2.new(1, -14, 0, 9)
	chipHit.Size = UDim2.fromOffset(96, 22)
	chipHit.BackgroundTransparency = 1
	chipHit.Text = ""
	chipHit.ZIndex = 4
	chipHit.Parent = row

	local editBox = Instance.new("TextBox")
	editBox.AnchorPoint = Vector2.new(1, 0)
	editBox.Position = UDim2.new(1, -14, 0, 9)
	editBox.Size = UDim2.fromOffset(96, 22)
	editBox.BackgroundColor3 = _th.Inset
	editBox.BorderSizePixel = 0
	editBox.Font = Enum.Font.GothamBold
	editBox.TextSize = 11
	editBox.TextColor3 = Color3.new(1, 1, 1)
	editBox.ClearTextOnFocus = false
	editBox.Visible = false
	editBox.ZIndex = 5
	editBox.Parent = row
	corner(editBox, 11)
	outline(editBox, _th.Accent, 0.1, 1.5)

	chipHit.Activated:Connect(function()
		editBox.Text = string.format("%g", math.floor(current * 100 + 0.5) / 100)
		editBox.Visible = true
		editBox:CaptureFocus()
	end)
	editBox.FocusLost:Connect(function()
		editBox.Visible = false
		local num = tonumber(string.match(editBox.Text, "-?%d+%.?%d*"))
		if num then
			applyAlpha((num - min) / (max - min))
		end
	end)
	chipHit.MouseEnter:Connect(function()
		if _th.SetHint then
			_th.SetHint("Click the value to type an exact number")
		end
	end)
	chipHit.MouseLeave:Connect(function()
		if _th.SetHint then
			_th.SetHint(nil)
		end
	end)

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			grow(true)
			paintRow()
			uiClick(1.3)
			setFromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			grow(false)
			paintRow()
			uiClick(0.9)
		end
	end)
end

-- Click to cycle through ESP_COLORS; "key" is the settings field that stores the index
local function createColorCycler(parent, title, key, order)
	local row = createRow(parent, 44, order)
	reg(row, title)

	local label = makeLabel(row, title, 13, _th.Text)
	label.Position = UDim2.new(0, 16, 0, 0)
	label.Size = UDim2.new(0.5, 0, 1, 0)

	local swatch = Instance.new("Frame")
	swatch.AnchorPoint = Vector2.new(1, 0.5)
	swatch.Position = UDim2.new(1, -16, 0.5, 0)
	swatch.Size = UDim2.fromOffset(20, 20)
	swatch.BorderSizePixel = 0
	swatch.Parent = row
	corner(swatch, 10)
	outline(swatch, Color3.new(1, 1, 1), 0.65, 1.5)

	local name = makeLabel(row, "", 12, _th.SubText, Enum.Font.GothamBold)
	name.TextXAlignment = Enum.TextXAlignment.Right
	name.Position = UDim2.new(0.5, 0, 0, 0)
	name.Size = UDim2.new(0.5, -46, 1, 0)

	local function render()
		local entry = ESP_COLORS[_cfg[key]]
		swatch.BackgroundColor3 = entry[2]
		name.Text = entry[1]
	end
	render()

	row.Activated:Connect(function()
		_cfg[key] = _cfg[key] % #ESP_COLORS + 1
		render()
	end)
end

local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
	ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
	ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
	ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
})

-- Click to cycle the Deadeye circle color (includes Theme + Rainbow)
local function createCircleColorRow(parent, title, order)
	local row = createRow(parent, 44, order)
	reg(row, title)

	local label = makeLabel(row, title, 13, _th.Text)
	label.Position = UDim2.new(0, 16, 0, 0)
	label.Size = UDim2.new(0.5, 0, 1, 0)

	local swatch = Instance.new("Frame")
	swatch.AnchorPoint = Vector2.new(1, 0.5)
	swatch.Position = UDim2.new(1, -16, 0.5, 0)
	swatch.Size = UDim2.fromOffset(20, 20)
	swatch.BorderSizePixel = 0
	swatch.Parent = row
	corner(swatch, 10)
	outline(swatch, Color3.new(1, 1, 1), 0.65, 1.5)

	local rainbowGradient = Instance.new("UIGradient")
	rainbowGradient.Color = RAINBOW
	rainbowGradient.Enabled = false
	rainbowGradient.Parent = swatch

	local name = makeLabel(row, "", 12, _th.SubText, Enum.Font.GothamBold)
	name.TextXAlignment = Enum.TextXAlignment.Right
	name.Position = UDim2.new(0.5, 0, 0, 0)
	name.Size = UDim2.new(0.5, -46, 1, 0)

	local function render()
		local entry = CIRCLE_COLORS[_cfg.CircleColorIndex]
		name.Text = entry[1]
		if entry[3] == "rainbow" then
			swatch.BackgroundColor3 = Color3.new(1, 1, 1)
			rainbowGradient.Enabled = true
		else
			rainbowGradient.Enabled = false
			swatch.BackgroundColor3 = entry[3] == "theme" and _th.AccentLight or entry[2]
		end
	end
	render()

	row.Activated:Connect(function()
		_cfg.CircleColorIndex = _cfg.CircleColorIndex % #CIRCLE_COLORS + 1
		render()
	end)

	RunService.RenderStepped:Connect(function()
		if rainbowGradient.Enabled then
			rainbowGradient.Rotation = (os.clock() * 120) % 360
		end
	end)
end

-- Segmented control: one option selected at a time
-- options = { {name, value}, ... }; formatValue(option) -> text shown in the chip
-- Returns a setter: setSelected(i) changes the selection from code (no callback, no animation)
local function createSegmented(parent, title, options, defaultIndex, order, formatValue, callback)
	local row = Instance.new("Frame")
	styleCard(row, 82, order)
	row.Parent = parent
	reg(row, title)

	local label = makeLabel(row, title, 13, _th.Text)
	label.Position = UDim2.new(0, 16, 0, 10)
	label.Size = UDim2.new(0.5, 0, 0, 22)

	local chip = createChip(row, "")

	local holder = Instance.new("Frame")
	holder.Position = UDim2.new(0, 16, 0, 40)
	holder.Size = UDim2.new(1, -32, 0, 34)
	holder.BackgroundColor3 = _th.Inset
	holder.BackgroundTransparency = 0.1
	holder.BorderSizePixel = 0
	holder.Parent = row
	corner(holder, 10)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 3)
	pad.PaddingBottom = UDim.new(0, 3)
	pad.PaddingLeft = UDim.new(0, 3)
	pad.PaddingRight = UDim.new(0, 3)
	pad.Parent = holder

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0, 2)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = holder

	local n = #options
	local slots = {}
	local selected = defaultIndex

	local function render()
		for i, slot in ipairs(slots) do
			local active = i == selected
			TweenService:Create(slot.Fill, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
				BackgroundTransparency = active and 0 or 1,
			}):Play()
			TweenService:Create(slot.Button, TweenInfo.new(0.2), {
				TextColor3 = active and Color3.new(1, 1, 1) or _th.SubText,
			}):Play()
		end
		chip.Text = formatValue(options[selected])
	end

	for i, option in ipairs(options) do
		-- Each slot holds a gradient fill (behind) and a transparent text button (in front)
		local slot = Instance.new("Frame")
		slot.LayoutOrder = i
		slot.Size = UDim2.new(1 / n, -(2 * (n - 1)) / n, 1, 0)
		slot.BackgroundTransparency = 1
		slot.BorderSizePixel = 0
		slot.Parent = holder

		local fill = accentFill(slot, 0)
		fill.Size = UDim2.fromScale(1, 1)
		fill.BackgroundTransparency = 1
		fill.ZIndex = 1
		corner(fill, 8)

		local button = Instance.new("TextButton")
		button.AutoButtonColor = false
		button.Size = UDim2.fromScale(1, 1)
		button.BackgroundTransparency = 1
		button.BorderSizePixel = 0
		button.Font = Enum.Font.GothamBold
		button.TextSize = 11
		button.TextColor3 = _th.SubText
		button.Text = option[1]
		button.ZIndex = 2
		button.Parent = slot

		slots[i] = { Fill = fill, Button = button }

		button.Activated:Connect(function()
			selected = i
			callback(i)
			render()
			uiClick(1.1)
		end)
	end
	render()

	-- lets other code change the selection without animating
	return function(i)
		selected = i
		for k, slot in ipairs(slots) do
			local active = k == i
			slot.Fill.BackgroundTransparency = active and 0 or 1
			slot.Button.TextColor3 = active and Color3.new(1, 1, 1) or _th.SubText
		end
		chip.Text = formatValue(options[i])
	end
end

local function createInfo(parent, text, height, order)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, height)
	row.BackgroundColor3 = _th.Accent
	row.BackgroundTransparency = 0.9
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	corner(row, CARD_RADIUS)
	outline(row, _th.Accent, 0.7)

	local bar = accentFill(row, 90)
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.Position = UDim2.new(0, 9, 0.5, 0)
	bar.Size = UDim2.new(0, 3, 1, -22)
	corner(bar, 2)

	local label = makeLabel(row, text, 12, _th.SubText)
	label.Position = UDim2.new(0, 24, 0, 0)
	label.Size = UDim2.new(1, -38, 1, 0)
	label.TextWrapped = true
	label.TextTruncate = Enum.TextTruncate.None
	label.TextYAlignment = Enum.TextYAlignment.Center
	return label
end

-- A full-width clickable row that acts like a button
local function createButtonRow(parent, text, color, order, callback)
	local row = createRow(parent, 44, order)
	reg(row, text)
	local label = makeLabel(row, text, 13, color, Enum.Font.GothamBold)
	label.Position = UDim2.new(0, 16, 0, 0)
	label.Size = UDim2.new(1, -32, 1, 0)
	row.Activated:Connect(callback)
	return row
end

-- Remappable keybind row. Click it, then press ANY key (or middle click).
-- Esc / Backspace clears the bind. "key" is the settings field that stores the bind.
local function createKeybind(parent, title, key, order, allowRight, onChange)
	local row = createRow(parent, 44, order)
	reg(row, title)

	local label = makeLabel(row, title, 13, _th.Text)
	label.Position = UDim2.new(0, 16, 0, 0)
	label.Size = UDim2.new(0.5, 0, 1, 0)

	local chip = createChip(row, "")
	chip.Position = UDim2.new(1, -14, 0.5, -11)

	local function render()
		chip.Text = bindName(_cfg[key])
		chip.TextColor3 = isBound(_cfg[key]) and _th.AccentLight or _th.SubText
	end
	render()

	row.Activated:Connect(function()
		if rebinding then
			return
		end
		rebinding = true
		chip.Text = "press a key..."
		chip.TextColor3 = _th.Good
		local pulse = TweenService:Create(chip, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			BackgroundTransparency = 0.65,
		})
		pulse:Play()

		local conn
		conn = UserInputService.InputBegan:Connect(function(input)
			local newBind = nil
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					newBind = UNBOUND
				else
					newBind = input.KeyCode
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
				newBind = Enum.UserInputType.MouseButton3
			elseif allowRight and input.UserInputType == Enum.UserInputType.MouseButton2 then
				newBind = Enum.UserInputType.MouseButton2
			end
			if newBind == nil then
				return -- ignore left / right click and mouse movement
			end

			conn:Disconnect()
			pulse:Cancel()
			chip.BackgroundTransparency = 0.1
			_cfg[key] = newBind
			render()
			if isBound(newBind) then
				for otherKey, otherName in pairs(BIND_LABELS) do
					if otherKey ~= key and _cfg[otherKey] == newBind then
						toast("Also used by " .. otherName, nil)
						break
					end
				end
			end
			if onChange then
				onChange(newBind)
			end
			-- Clear the flag next frame so this same press can't trigger a hotkey
			task.defer(function()
				rebinding = false
			end)
		end)
	end)
end

-- Text box styled to match the cards
local function createTextBox(parent, placeholder, position, size)
	local holder = Instance.new("Frame")
	holder.Position = position
	holder.Size = size
	holder.BackgroundColor3 = _th.Inset
	holder.BackgroundTransparency = 0.1
	holder.BorderSizePixel = 0
	holder.Parent = parent
	corner(holder, 10)
	local stroke = outline(holder, _th.Border, 0.55)

	local box = Instance.new("TextBox")
	box.Position = UDim2.new(0, 12, 0, 0)
	box.Size = UDim2.new(1, -24, 1, 0)
	box.BackgroundTransparency = 1
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 13
	box.TextColor3 = _th.Text
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = _th.SubText
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.Text = ""
	box.Parent = holder

	-- accent outline while typing
	box.Focused:Connect(function()
		TweenService:Create(stroke, TweenInfo.new(0.15), { Color = _th.Accent, Transparency = 0.1 }):Play()
	end)
	box.FocusLost:Connect(function()
		TweenService:Create(stroke, TweenInfo.new(0.15), { Color = _th.Border, Transparency = 0.55 }):Play()
	end)

	return box, holder
end

-- Small gradient button
local function createGradientButton(parent, text, position, size)
	local button = Instance.new("TextButton")
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = position
	button.Size = size
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Font = Enum.Font.GothamBold
	button.TextSize = 12
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Text = text
	button.Parent = parent
	corner(button, 10)
	gradient(button, _th.Accent, _th.Cyan, 0)
	button.Activated:Connect(function()
		uiClick(1.1)
	end)
	return button
end

-- Text box + button row. onSubmit(text) must return (message, success)
local function createTextAction(parent, title, placeholder, buttonText, order, onSubmit)
	local row = Instance.new("Frame")
	styleCard(row, 82, order)
	row.Parent = parent
	reg(row, title)

	local label = makeLabel(row, title, 13, _th.Text)
	label.Position = UDim2.new(0, 16, 0, 10)
	label.Size = UDim2.new(0.5, 0, 0, 22)

	local chip = createChip(row, "")
	chip.Visible = false

	local box = createTextBox(row, placeholder, UDim2.new(0, 16, 0, 40), UDim2.new(1, -126, 0, 34))
	local button = createGradientButton(row, buttonText, UDim2.new(1, -16, 0, 40), UDim2.fromOffset(90, 34))

	local shown = 0
	local function submit()
		local message, success = onSubmit(box.Text)
		chip.Text = message
		chip.TextColor3 = success and _th.Good or _th.Danger
		chip.Visible = true
		shown += 1
		local mine = shown
		task.delay(2.5, function()
			if shown == mine then
				chip.Visible = false
			end
		end)
	end

	button.Activated:Connect(submit)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			submit()
		end
	end)
end

-- Player list with headshots + admin action buttons + live player info.
-- Needs the SentrixAdmin server script (ServerScriptService) and the
-- SentrixFX remote (ReplicatedStorage) to actually do the admin actions.
local function createPlayerPanel(parent, o)
	local selected = nil
	local rows = {}
	local banArmedUntil = 0

	-- Filter box
	local filterText = ""
	local filterCard = Instance.new("Frame")
	styleCard(filterCard, 52, o())
	filterCard.Parent = parent
	local filterBox = createTextBox(filterCard, "filter players by name",
		UDim2.fromOffset(10, 9), UDim2.new(1, -20, 0, 34))

	-- Scrolling player list
	local listCard = Instance.new("Frame")
	styleCard(listCard, 210, o())
	listCard.Parent = parent

	local list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(8, 8)
	list.Size = UDim2.new(1, -16, 1, -16)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 3
	list.ScrollBarImageColor3 = _th.Accent
	list.Parent = listCard

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 4)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = list

	local infoLabel = createInfo(parent, "No player selected", 36, o())
	local detailLabel = createInfo(parent, "Pick a player to see their account age, team, health and what they're holding.", 72, o())
	local statusLabel = createInfo(parent, "Ready", 36, o())

	local function setStatus(text, color)
		statusLabel.Text = text
		statusLabel.TextColor3 = color or _th.SubText
	end

	-- Live info about the selected player
	local function detailsText(p)
		local char = p.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local myRoot = _lp.Character and _lp.Character:FindFirstChild("HumanoidRootPart")
		local tool = char and char:FindFirstChildOfClass("Tool")

		local health = "no character"
		if humanoid then
			health = string.format("%d / %d", math.ceil(humanoid.Health), math.ceil(humanoid.MaxHealth))
		end
		local distance = "--"
		if root and myRoot then
			distance = string.format("%d studs", math.floor((root.Position - myRoot.Position).Magnitude))
		end
		local premium = p.MembershipType == Enum.MembershipType.Premium and "   |   Premium" or ""

		return string.format(
			"Account age: %.1f yrs (%d days)   |   ID %d%s\nTeam: %s   |   Health: %s   |   Distance: %s\nHolding: %s",
			p.AccountAge / 365, p.AccountAge, p.UserId, premium,
			p.Team and p.Team.Name or "none", health, distance,
			tool and tool.Name or "nothing"
		)
	end

	-- Optional reason (used for Kick / Ban)
	local reasonRow = Instance.new("Frame")
	styleCard(reasonRow, 52, o())
	reasonRow.Parent = parent

	local reasonBox = createTextBox(reasonRow, "reason (optional, for kick / ban)",
		UDim2.fromOffset(10, 9), UDim2.new(1, -20, 0, 34))

	local function selectPlayer(player)
		selected = player
		for p, r in pairs(rows) do
			local on = p == player
			r.Button.BackgroundColor3 = on and _th.SurfaceHover or _th.Surface
			r.Stroke.Color = on and _th.Cyan or _th.Border
			r.Stroke.Transparency = on and 0 or 0.6
		end
		if player then
			infoLabel.Text = "Selected: " .. player.DisplayName .. "  (@" .. player.Name .. ")"
			infoLabel.TextColor3 = _th.AccentLight
			detailLabel.Text = detailsText(player)
		else
			infoLabel.Text = "No player selected"
			infoLabel.TextColor3 = _th.SubText
			detailLabel.Text = "Pick a player to see their account age, team, health and what they're holding."
		end
	end

	local function refresh()
		if not list:IsDescendantOf(game) then
			return -- menu was closed
		end

		for _, r in pairs(rows) do
			r.Button:Destroy()
		end
		table.clear(rows)

		local everyone = Players:GetPlayers()
		table.sort(everyone, function(a, b)
			return string.lower(a.DisplayName) < string.lower(b.DisplayName)
		end)

		if filterText ~= "" then
			local kept = {}
			for _, p in ipairs(everyone) do
				if string.find(string.lower(p.DisplayName), filterText, 1, true)
					or string.find(string.lower(p.Name), filterText, 1, true) then
					table.insert(kept, p)
				end
			end
			everyone = kept
		end

		for i, p in ipairs(everyone) do
			local btn = Instance.new("TextButton")
			btn.Text = ""
			btn.AutoButtonColor = false
			btn.LayoutOrder = i
			btn.Size = UDim2.new(1, -6, 0, 48)
			btn.BackgroundColor3 = _th.Surface
			btn.BackgroundTransparency = 0.2
			btn.BorderSizePixel = 0
			btn.Parent = list
			corner(btn, 8)
			local stroke = outline(btn, _th.Border, 0.6)

			local img = Instance.new("ImageLabel")
			img.Position = UDim2.fromOffset(8, 6)
			img.Size = UDim2.fromOffset(36, 36)
			img.BackgroundColor3 = _th.Inset
			img.BorderSizePixel = 0
			img.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", p.UserId)
			img.Parent = btn
			corner(img, 18)

			local nameText = p.DisplayName .. (p == _lp and "  (you)" or "")
			local nameLabel = makeLabel(btn, nameText, 13, _th.Text, Enum.Font.GothamBold)
			nameLabel.Position = UDim2.fromOffset(54, 7)
			nameLabel.Size = UDim2.new(1, -62, 0, 18)

			local userLabel = makeLabel(btn, "@" .. p.Name, 11, _th.SubText)
			userLabel.Position = UDim2.fromOffset(54, 25)
			userLabel.Size = UDim2.new(1, -62, 0, 16)

			btn.Activated:Connect(function()
				uiClick(1.1)
				selectPlayer(p)
			end)

			rows[p] = { Button = btn, Stroke = stroke }
		end

		if selected and selected.Parent ~= Players then
			selectPlayer(nil)
		else
			selectPlayer(selected)
		end
	end

	-- Action buttons (3 x 4 grid)
	local buttonHolder = Instance.new("Frame")
	buttonHolder.BackgroundTransparency = 1
	buttonHolder.Size = UDim2.new(1, 0, 0, 154)
	buttonHolder.LayoutOrder = o()
	buttonHolder.Parent = parent

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(1 / 3, -4, 0, 34)
	grid.CellPadding = UDim2.fromOffset(6, 6)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = buttonHolder

	-- Admin actions go through the server (needs the SentrixAdmin remote)
	local function send(action, label)
		if not selected or selected.Parent ~= Players then
			setStatus("Pick a player first", _th.Danger)
			return
		end
		local remote = ReplicatedStorage:FindFirstChild("SentrixAdmin")
		if not remote then
			setStatus("Server script missing (SentrixAdmin)", _th.Danger)
			return
		end
		remote:FireServer(action, selected, reasonBox.Text)
		setStatus(label .. " sent...", _th.SubText)
	end

	-- Client-only actions (spectate / go to)
	local function local_(fn)
		if not selected or selected.Parent ~= Players then
			setStatus("Pick a player first", _th.Danger)
			return
		end
		local message, ok = fn(selected)
		setStatus(message, ok and _th.Good or _th.Danger)
	end

	-- Orbit / follow / headsit: press again to stop
	local function toggleMode(mode, label)
		if _cfg[mode] then
			setFollowMode(nil)
			setStatus("Stopped " .. string.lower(label), _th.SubText)
			return
		end
		if not selected or selected.Parent ~= Players then
			setStatus("Pick a player first", _th.Danger)
			return
		end
		if selected == _lp then
			setStatus("Pick someone else", _th.Danger)
			return
		end
		setFollowMode(mode, selected)
		setStatus(label .. ": " .. selected.DisplayName, _th.Good)
	end

	local function makeButton(text, order, color, onClick)
		local b = Instance.new("TextButton")
		b.LayoutOrder = order
		b.BackgroundColor3 = _th.Surface
		b.BackgroundTransparency = 0.25
		b.BorderSizePixel = 0
		b.AutoButtonColor = true
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.TextColor3 = color
		b.Text = text
		b.Parent = buttonHolder
		corner(b, 9)
		outline(b, color, 0.55, 1)
		b.Activated:Connect(function()
			uiClick(1)
			onClick()
		end)
		return b
	end

	makeButton("KICK", 1, _th.Danger, function() send("Kick", "Kick") end)
	makeButton("BAN", 2, _th.Danger, function()
		if os.clock() > banArmedUntil then
			banArmedUntil = os.clock() + 3
			setStatus("Press BAN again within 3s to confirm", _th.Danger)
			return
		end
		banArmedUntil = 0
		send("Ban", "Ban")
	end)
	makeButton("FLING", 3, _th.Danger, function() send("Fling", "Fling") end)
	makeButton("BLIND 15s", 4, _th.AccentLight, function() send("Blind", "Blind") end)
	makeButton("UNBLIND", 5, _th.Good, function() send("Unblind", "Unblind") end)
	makeButton("REFRESH", 6, _th.SubText, function()
		refresh()
		setStatus("List refreshed", _th.SubText)
	end)
	makeButton("SPECTATE", 7, _th.AccentLight, function() local_(startSpectate) end)
	makeButton("GO TO", 8, _th.AccentLight, function() local_(teleportToPlayerObject) end)
	makeButton("STOP SPEC", 9, _th.SubText, function()
		stopSpectate()
		setStatus("Back to your character", _th.SubText)
	end)
	local orbitButton = makeButton("ORBIT", 10, _th.Good, function() toggleMode("Orbit", "Orbiting") end)
	local followButton = makeButton("FOLLOW", 11, _th.Good, function() toggleMode("Follow", "Following") end)
	local headsitButton = makeButton("HEADSIT", 12, _th.Good, function() toggleMode("Headsit", "Headsitting") end)

	-- Replies from the server (success / failure)
	task.spawn(function()
		local remote = ReplicatedStorage:WaitForChild("SentrixAdmin", 15)
		if remote then
			remote.OnClientEvent:Connect(function(ok, message)
				setStatus(message, ok and _th.Good or _th.Danger)
			end)
		end
	end)

	-- Keeps the player info card + the troll buttons' labels fresh
	task.spawn(function()
		while list:IsDescendantOf(game) do
			if selected and selected.Parent == Players then
				detailLabel.Text = detailsText(selected)
			end
			orbitButton.Text = _cfg.Orbit and "STOP ORBIT" or "ORBIT"
			followButton.Text = _cfg.Follow and "STOP FOLLOW" or "FOLLOW"
			headsitButton.Text = _cfg.Headsit and "STOP HEADSIT" or "HEADSIT"
			task.wait(0.5)
		end
	end)

	Players.PlayerAdded:Connect(refresh)
	Players.PlayerRemoving:Connect(function()
		task.defer(refresh)
	end)
	filterBox:GetPropertyChangedSignal("Text"):Connect(function()
		filterText = string.lower(filterBox.Text)
		refresh()
	end)
	refresh()
end

-- Saved waypoints: name a spot, save it, click GO to return
local function createWaypointPanel(parent, o)
	local saveCard = Instance.new("Frame")
	styleCard(saveCard, 60, o())
	saveCard.Parent = parent

	local nameBox = createTextBox(saveCard, "waypoint name (optional)",
		UDim2.fromOffset(16, 12), UDim2.new(1, -126, 0, 36))
	local saveButton = createGradientButton(saveCard, "Save Here", UDim2.new(1, -16, 0, 12), UDim2.fromOffset(90, 36))

	local listCard = Instance.new("Frame")
	styleCard(listCard, 160, o())
	listCard.Parent = parent

	local list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(8, 8)
	list.Size = UDim2.new(1, -16, 1, -16)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 3
	list.ScrollBarImageColor3 = _th.Accent
	list.Parent = listCard

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 4)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = list

	local emptyLabel = makeLabel(listCard, "No waypoints saved yet", 12, _th.SubText)
	emptyLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	emptyLabel.Position = UDim2.fromScale(0.5, 0.5)
	emptyLabel.Size = UDim2.new(1, -20, 0, 20)
	emptyLabel.TextXAlignment = Enum.TextXAlignment.Center

	local function render()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		emptyLabel.Visible = #waypoints == 0

		for i, wp in ipairs(waypoints) do
			local item = Instance.new("Frame")
			item.LayoutOrder = i
			item.Size = UDim2.new(1, -6, 0, 40)
			item.BackgroundColor3 = _th.Surface
			item.BackgroundTransparency = 0.2
			item.BorderSizePixel = 0
			item.Parent = list
			corner(item, 8)
			outline(item, _th.Border, 0.6)

			local nameLabel = makeLabel(item, wp.Name, 13, _th.Text, Enum.Font.GothamBold)
			nameLabel.Position = UDim2.fromOffset(12, 0)
			nameLabel.Size = UDim2.new(1, -112, 1, 0)

			local go = createGradientButton(item, "GO", UDim2.new(1, -46, 0, 7), UDim2.fromOffset(48, 26))
			go.Activated:Connect(function()
				local message = gotoWaypoint(i)
				toast(message, nil)
			end)

			local remove = Instance.new("TextButton")
			remove.AnchorPoint = Vector2.new(1, 0)
			remove.Position = UDim2.new(1, -8, 0, 7)
			remove.Size = UDim2.fromOffset(30, 26)
			remove.BackgroundColor3 = _th.Surface
			remove.BackgroundTransparency = 0.2
			remove.BorderSizePixel = 0
			remove.AutoButtonColor = true
			remove.Font = Enum.Font.GothamBold
			remove.TextSize = 12
			remove.TextColor3 = _th.Danger
			remove.Text = "X"
			remove.Parent = item
			corner(remove, 8)
			outline(remove, _th.Danger, 0.55, 1)
			remove.Activated:Connect(function()
				uiClick(0.9)
				table.remove(waypoints, i)
				render()
			end)
		end
	end

	local function submit()
		local message, ok = saveWaypoint(nameBox.Text)
		toast(message, nil)
		if ok then
			nameBox.Text = ""
			render()
		end
	end
	saveButton.Activated:Connect(submit)
	nameBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			submit()
		end
	end)

	render()
end

-- Loadout code: export your active features as text, paste it back later to restore them
local function createLoadoutPanel(parent, o)
	local row = Instance.new("Frame")
	styleCard(row, 130, o())
	row.Parent = parent
	reg(row, "Loadout Code")

	local label = makeLabel(row, "Loadout Code", 13, _th.Text)
	label.Position = UDim2.new(0, 16, 0, 10)
	label.Size = UDim2.new(0.5, 0, 0, 22)

	local chip = createChip(row, "")
	chip.Visible = false

	local box = createTextBox(row, "paste a loadout code here", UDim2.new(0, 16, 0, 40), UDim2.new(1, -32, 0, 36))
	local importButton = createGradientButton(row, "Import", UDim2.new(1, -16, 0, 86), UDim2.fromOffset(104, 34))
	local exportButton = createGradientButton(row, "Export", UDim2.new(1, -128, 0, 86), UDim2.fromOffset(104, 34))

	local shown = 0
	local function say(message, ok)
		chip.Text = message
		chip.TextColor3 = ok and _th.Good or _th.Danger
		chip.Visible = true
		shown += 1
		local mine = shown
		task.delay(2.5, function()
			if shown == mine then
				chip.Visible = false
			end
		end)
	end

	exportButton.Activated:Connect(function()
		box.Text = exportLoadout()
		-- select everything so Ctrl+C copies it right away
		box:CaptureFocus()
		box.SelectionStart = 1
		box.CursorPosition = #box.Text + 1
		say("Code ready: Ctrl+C", true)
	end)

	local function doImport()
		local message, ok = importLoadout(box.Text)
		say(message, ok)
	end
	importButton.Activated:Connect(doImport)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed and box.Text ~= "" then
			doImport()
		end
	end)
end

-- Turns every feature off at once (and flips their menu switches)
local function disableAllFeatures()
	setFollowMode(nil)
	setFreecam(false)
	for _, f in ipairs(FEATURES) do
		_cfg[f[2]] = false
		local setter = switchSetters[f[2]]
		if setter then
			setter(false)
		end
	end
	restoreCollisions()
	applyWalkSpeed()
	applyMovementMods()
	setGodMode(false)
	stopSpectate()
	if workspace.CurrentCamera then
		workspace.CurrentCamera.FieldOfView = originalFOV
	end
	releaseAim()
	if _th.ExplorerCleanup then
		_th.ExplorerCleanup()
	end
end

--------------------------------------------------------------------
-- MAIN GUI
--------------------------------------------------------------------
local TABS = { "Home", "Wreath", "Deadeye", "Move", "Troll", "View", "Misc", "Explorer", "Chat", "Settings" }

local PANEL_W = 520
local HEADER_H = 56
local TABBAR_Y = HEADER_H + 6
local TABBAR_H = 42
local PAGE_Y = TABBAR_Y + TABBAR_H + 10
local FOOTER_H = 28

local gui = Instance.new("ScreenGui")
gui.Name = "Sentrix"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = _pg

local fullHeight = math.min(620, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 800) - 32)

local panel = Instance.new("CanvasGroup")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0, 0)
panel.Position = UDim2.new(0, 16, 0, 16) -- top left corner
panel.Size = UDim2.fromOffset(PANEL_W, fullHeight)
panel.BackgroundColor3 = _th.Bg
panel.BorderSizePixel = 0
panel.GroupTransparency = 1
panel.Visible = false -- hidden until the loader finishes
panel.Parent = gui
corner(panel, 16)

local panelGrad = gradient(outline(panel, Color3.new(1, 1, 1), 0.1, 1.5), _th.Cyan, _th.Border, 60)

-- One UIScale: used for the intro pop AND the Menu Scale slider
local scale = Instance.new("UIScale")
scale.Scale = 0.9
scale.Parent = panel

-- Deep background gradient (first child so it sits behind everything)
local panelBg = Instance.new("Frame")
panelBg.Name = "Background"
panelBg.Size = UDim2.fromScale(1, 1)
panelBg.BackgroundColor3 = Color3.new(1, 1, 1)
panelBg.BorderSizePixel = 0
panelBg.Parent = panel
gradient(panelBg, _th.BgTop, _th.BgBottom, 90)

-- Soft glow along the top edge
do
local glow = Instance.new("Frame")
glow.Name = "Glow"
glow.Size = UDim2.new(1, 0, 0, 180)
glow.BackgroundColor3 = _th.Accent
glow.BorderSizePixel = 0
glow.Parent = panel
do
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.74),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = glow
end
end

-- Header (drag it to move the panel)
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, HEADER_H)
header.BackgroundTransparency = 1
header.BorderSizePixel = 0
header.Parent = panel

local minimizeButton, STATUS_COLORS, lastStatus, searchBox
;(function()
local logo = accentFill(header, 45)
logo.AnchorPoint = Vector2.new(0, 0.5)
logo.Position = UDim2.new(0, 18, 0.5, 0)
logo.Size = UDim2.fromOffset(32, 32)
corner(logo, 10)
local logoGlow = outline(logo, _th.Cyan, 0.5, 1)
local logoGradient = logo:FindFirstChildOfClass("UIGradient")

local logoLetter = makeLabel(logo, "S", 17, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
logoLetter.TextXAlignment = Enum.TextXAlignment.Center
logoLetter.Size = UDim2.fromScale(1, 1)

-- Slow living gradient + breathing glow, so the badge feels alive
RunService.RenderStepped:Connect(function(dt)
	logoGradient.Rotation = (logoGradient.Rotation + dt * 18) % 360
	logoGlow.Transparency = 0.5 + math.sin(os.clock() * 2) * 0.3
end)

local title = makeLabel(header, "Sentrix", 18, _th.Text, Enum.Font.GothamBold)
title.Position = UDim2.new(0, 60, 0, 0)
title.Size = UDim2.fromOffset(66, HEADER_H)

local versionPill = Instance.new("Frame")
versionPill.AnchorPoint = Vector2.new(0, 0.5)
versionPill.Position = UDim2.new(0, 126, 0.5, 0)
versionPill.Size = UDim2.fromOffset(56, 22)
versionPill.BackgroundColor3 = Color3.new(1, 1, 1)
versionPill.BackgroundTransparency = 0
versionPill.BorderSizePixel = 0
versionPill.Parent = header
corner(versionPill, 11)
gradient(versionPill, _th.Accent, _th.Cyan, 0)

local versionLabel = makeLabel(versionPill, "BETA", 12, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
versionLabel.TextXAlignment = Enum.TextXAlignment.Center
versionLabel.Size = UDim2.fromScale(1, 1)

-- Search box: filters every setting on every tab
local searchHolder = Instance.new("Frame")
searchHolder.AnchorPoint = Vector2.new(0, 0.5)
searchHolder.Position = UDim2.new(0, 194, 0.5, 0)
searchHolder.Size = UDim2.fromOffset(132, 30)
searchHolder.BackgroundColor3 = _th.Inset
searchHolder.BackgroundTransparency = 0.15
searchHolder.BorderSizePixel = 0
searchHolder.Parent = header
corner(searchHolder, 15)
local searchStroke = outline(searchHolder, _th.Border, 0.5)

searchBox = Instance.new("TextBox")
searchBox.Position = UDim2.new(0, 14, 0, 0)
searchBox.Size = UDim2.new(1, -42, 1, 0)
searchBox.BackgroundTransparency = 1
searchBox.ClearTextOnFocus = false
searchBox.Font = Enum.Font.GothamMedium
searchBox.TextSize = 12
searchBox.TextColor3 = _th.Text
searchBox.PlaceholderText = "Search settings"
searchBox.PlaceholderColor3 = _th.SubText
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.Text = ""
searchBox.Parent = searchHolder
searchBox.Focused:Connect(function()
	TweenService:Create(searchStroke, TweenInfo.new(0.15), { Color = _th.Accent, Transparency = 0.1 }):Play()
end)
searchBox.FocusLost:Connect(function()
	TweenService:Create(searchStroke, TweenInfo.new(0.15), { Color = _th.Border, Transparency = 0.5 }):Play()
end)

-- little clear button, only visible while there is text
local clearSearch = Instance.new("TextButton")
clearSearch.AnchorPoint = Vector2.new(1, 0.5)
clearSearch.Position = UDim2.new(1, -6, 0.5, 0)
clearSearch.Size = UDim2.fromOffset(20, 20)
clearSearch.BackgroundColor3 = _th.Surface
clearSearch.BackgroundTransparency = 0.2
clearSearch.BorderSizePixel = 0
clearSearch.AutoButtonColor = true
clearSearch.Font = Enum.Font.GothamBold
clearSearch.TextSize = 11
clearSearch.TextColor3 = _th.SubText
clearSearch.Text = "x"
clearSearch.Visible = false
clearSearch.Parent = searchHolder
corner(clearSearch, 10)
clearSearch.Activated:Connect(function()
	searchBox.Text = ""
end)
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	clearSearch.Visible = searchBox.Text ~= ""
end)

minimizeButton = Instance.new("TextButton")
minimizeButton.AnchorPoint = Vector2.new(1, 0.5)
minimizeButton.Position = UDim2.new(1, -18, 0.5, 0)
minimizeButton.Size = UDim2.fromOffset(32, 32)
minimizeButton.BackgroundColor3 = _th.Surface
minimizeButton.BackgroundTransparency = 0.2
minimizeButton.BorderSizePixel = 0
minimizeButton.AutoButtonColor = false
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.TextSize = 16
minimizeButton.TextColor3 = _th.Text
minimizeButton.Text = "-"
minimizeButton.Parent = header
corner(minimizeButton, 10)
outline(minimizeButton, _th.Border, 0.5)
minimizeButton.MouseEnter:Connect(function()
	TweenService:Create(minimizeButton, TweenInfo.new(0.14), { BackgroundColor3 = _th.SurfaceHover }):Play()
end)
minimizeButton.MouseLeave:Connect(function()
	TweenService:Create(minimizeButton, TweenInfo.new(0.14), { BackgroundColor3 = _th.Surface }):Play()
end)

-- Live Deadeye status chip in the header (short text so it never crowds the search box)
local statusChip = Instance.new("Frame")
statusChip.AnchorPoint = Vector2.new(1, 0.5)
statusChip.Position = UDim2.new(1, -62, 0.5, 0)
statusChip.Size = UDim2.fromOffset(0, 26)
statusChip.AutomaticSize = Enum.AutomaticSize.X
statusChip.BackgroundColor3 = _th.Inset
statusChip.BackgroundTransparency = 0.15
statusChip.BorderSizePixel = 0
statusChip.Parent = header
corner(statusChip, 13)
local statusStroke = outline(statusChip, _th.Border, 0.5)

local statusPad = Instance.new("UIPadding")
statusPad.PaddingLeft = UDim.new(0, 26)
statusPad.PaddingRight = UDim.new(0, 12)
statusPad.Parent = statusChip

local statusDot = Instance.new("Frame")
statusDot.AnchorPoint = Vector2.new(0, 0.5)
statusDot.Position = UDim2.new(0, -15, 0.5, 0)
statusDot.Size = UDim2.fromOffset(8, 8)
statusDot.BackgroundColor3 = _th.SubText
statusDot.BorderSizePixel = 0
statusDot.Parent = statusChip
corner(statusDot, 4)

local statusText = Instance.new("TextLabel")
statusText.BackgroundTransparency = 1
statusText.Size = UDim2.fromOffset(0, 26)
statusText.AutomaticSize = Enum.AutomaticSize.X
statusText.Font = Enum.Font.GothamBold
statusText.TextSize = 10
statusText.TextColor3 = _th.SubText
statusText.Text = "AIM OFF"
statusText.Parent = statusChip

STATUS_COLORS = {
	OFF = _th.SubText,
	READY = _th.AccentLight,
	LOCKED = _th.Good,
	["NO TARGET"] = _th.Danger,
}

lastStatus = nil
RunService.Heartbeat:Connect(function()
	if deadeyeStatus == lastStatus then
		return
	end
	lastStatus = deadeyeStatus
	local color = STATUS_COLORS[deadeyeStatus] or _th.SubText
	statusText.Text = "AIM " .. deadeyeStatus
	TweenService:Create(statusText, TweenInfo.new(0.2), { TextColor3 = color }):Play()
	TweenService:Create(statusDot, TweenInfo.new(0.2), { BackgroundColor3 = color }):Play()
	TweenService:Create(statusStroke, TweenInfo.new(0.2), { Color = color }):Play()
end)

local headerLine = Instance.new("Frame")
headerLine.AnchorPoint = Vector2.new(0, 1)
headerLine.Position = UDim2.new(0, 0, 1, 0)
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.BackgroundColor3 = _th.Border
headerLine.BackgroundTransparency = 0.5
headerLine.BorderSizePixel = 0
headerLine.Parent = header

-- a soft streak of light that slowly sweeps along the header
local sweepLine = Instance.new("Frame")
sweepLine.AnchorPoint = Vector2.new(0, 1)
sweepLine.Position = UDim2.new(0, 0, 1, 0)
sweepLine.Size = UDim2.new(1, 0, 0, 2)
sweepLine.BackgroundColor3 = _th.Accent
sweepLine.BorderSizePixel = 0
sweepLine.Parent = header
local sweep = Instance.new("UIGradient")
sweep.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.5, 0.1),
	NumberSequenceKeypoint.new(1, 1),
})
sweep.Offset = Vector2.new(-1, 0)
sweep.Parent = sweepLine
TweenService:Create(sweep, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1), {
	Offset = Vector2.new(1, 0),
}):Play()
end)()

-- Pill tab bar
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Position = UDim2.new(0, 16, 0, TABBAR_Y)
tabBar.Size = UDim2.new(1, -32, 0, TABBAR_H)
tabBar.BackgroundColor3 = _th.Inset
tabBar.BackgroundTransparency = 0.2
tabBar.BorderSizePixel = 0
tabBar.Parent = panel
corner(tabBar, 14)
outline(tabBar, _th.Border, 0.55)

do
local tabPad = Instance.new("UIPadding")
tabPad.PaddingTop = UDim.new(0, 4)
tabPad.PaddingBottom = UDim.new(0, 4)
tabPad.PaddingLeft = UDim.new(0, 4)
tabPad.PaddingRight = UDim.new(0, 4)
tabPad.Parent = tabBar
end

local TAB_COUNT = #TABS

local tabHighlight = accentFill(tabBar, 0)
tabHighlight.Name = "Highlight"
tabHighlight.Size = UDim2.new(1 / TAB_COUNT, 0, 1, 0)
tabHighlight.Position = UDim2.new(0, 0, 0, 0)
tabHighlight.ZIndex = 1
corner(tabHighlight, 10)
outline(tabHighlight, _th.AccentLight, 0.6, 1)

local pages = {}
local tabDots = {}
local tabButtons = {}
local tabIndex = {}

local function selectTab(name)
	for pageName, page in pairs(pages) do
		if pageName == name then
			if not page.Visible then
				page.Visible = true
				-- slide up into place
				page.Position = UDim2.new(0, 0, 0, PAGE_Y + 12)
				TweenService:Create(page, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					Position = UDim2.new(0, 0, 0, PAGE_Y),
				}):Play()
			end
		else
			page.Visible = false
		end
	end
	for tabName, button in pairs(tabButtons) do
		TweenService:Create(button, TweenInfo.new(0.2), {
			TextColor3 = tabName == name and Color3.new(1, 1, 1) or _th.SubText,
		}):Play()
	end
	TweenService:Create(tabHighlight, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new((tabIndex[name] - 1) / TAB_COUNT, 0, 0, 0),
	}):Play()
end

local function createPage(name, index)
	tabIndex[name] = index

	local button = Instance.new("TextButton")
	button.Position = UDim2.new((index - 1) / TAB_COUNT, 0, 0, 0)
	button.Size = UDim2.new(1 / TAB_COUNT, 0, 1, 0)
	button.BackgroundTransparency = 1
	button.AutoButtonColor = false
	button.Font = Enum.Font.GothamBold
	button.TextSize = 10
	button.TextColor3 = _th.SubText
	button.Text = name
	button.ZIndex = 2
	button.Parent = tabBar

	-- small dot when something on this tab is switched on
	local activeDot = accentFill(button, 45)
	activeDot.AnchorPoint = Vector2.new(1, 0)
	activeDot.Position = UDim2.new(1, -8, 0, 6)
	activeDot.Size = UDim2.fromOffset(6, 6)
	activeDot.ZIndex = 3
	activeDot.Visible = false
	corner(activeDot, 3)
	tabDots[name] = activeDot

	local page = Instance.new("ScrollingFrame")
	page.Name = name
	page.Visible = false
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.Position = UDim2.new(0, 0, 0, PAGE_Y)
	page.Size = UDim2.new(1, 0, 1, -(PAGE_Y + FOOTER_H))
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = _th.Accent
	page.ScrollBarImageTransparency = 0.3
	page.ElasticBehavior = Enum.ElasticBehavior.Never
	page.Parent = panel

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 2)
	padding.PaddingBottom = UDim.new(0, 16)
	padding.PaddingLeft = UDim.new(0, 16)
	padding.PaddingRight = UDim.new(0, 18)
	padding.Parent = page

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	-- beta notice at the top of every page (the x hides it everywhere)
	_th.Banners = _th.Banners or {}
	local banner = Instance.new("Frame")
	banner.LayoutOrder = 0
	banner.Size = UDim2.new(1, 0, 0, 42)
	banner.BackgroundColor3 = _th.Accent
	banner.BackgroundTransparency = 0.86
	banner.BorderSizePixel = 0
	banner.Parent = page
	corner(banner, CARD_RADIUS)
	outline(banner, _th.Accent, 0.5)
	table.insert(_th.Banners, banner)

	local betaTag = accentFill(banner, 0)
	betaTag.AnchorPoint = Vector2.new(0, 0.5)
	betaTag.Position = UDim2.new(0, 10, 0.5, 0)
	betaTag.Size = UDim2.fromOffset(48, 22)
	corner(betaTag, 11)
	local betaText = makeLabel(betaTag, "BETA", 11, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
	betaText.TextXAlignment = Enum.TextXAlignment.Center
	betaText.Size = UDim2.fromScale(1, 1)

	local bannerText = makeLabel(banner, "Sentrix is in beta. Some things may change or break.", 12, _th.Text)
	bannerText.Position = UDim2.new(0, 68, 0, 0)
	bannerText.Size = UDim2.new(1, -108, 1, 0)

	local bannerClose = Instance.new("TextButton")
	bannerClose.AnchorPoint = Vector2.new(1, 0.5)
	bannerClose.Position = UDim2.new(1, -10, 0.5, 0)
	bannerClose.Size = UDim2.fromOffset(24, 24)
	bannerClose.BackgroundColor3 = _th.Surface
	bannerClose.BackgroundTransparency = 0.3
	bannerClose.BorderSizePixel = 0
	bannerClose.Font = Enum.Font.GothamBold
	bannerClose.TextSize = 11
	bannerClose.TextColor3 = _th.SubText
	bannerClose.Text = "x"
	bannerClose.Parent = banner
	corner(bannerClose, 12)
	bannerClose.Activated:Connect(function()
		uiClick(0.9)
		for _, b in ipairs(_th.Banners) do
			b.Visible = false
		end
	end)

	button.Activated:Connect(function()
		uiClick(1.15)
		selectTab(name)
	end)
	button.MouseEnter:Connect(function()
		if page.Visible then
			return
		end
		TweenService:Create(button, TweenInfo.new(0.15), { TextColor3 = _th.Text }):Play()
	end)
	button.MouseLeave:Connect(function()
		if page.Visible then
			return
		end
		TweenService:Create(button, TweenInfo.new(0.15), { TextColor3 = _th.SubText }):Play()
	end)

	pages[name] = page
	tabButtons[name] = button
	return page
end

-- Footer
local footer = Instance.new("Frame")
footer.Position = UDim2.new(0, 0, 1, -FOOTER_H)
footer.Size = UDim2.new(1, 0, 0, FOOTER_H)
footer.BackgroundColor3 = _th.Inset
footer.BackgroundTransparency = 0.3
footer.BorderSizePixel = 0
footer.ZIndex = 3
footer.Parent = panel

local footerHint = makeLabel(footer, "BETA v1  |  " .. bindName(_cfg.MenuKey) .. " to hide  |  drag the title to move", 11, _th.SubText)
footerHint.Position = UDim2.new(0, 20, 0, 0)
footerHint.Size = UDim2.new(1, -190, 1, 0)
footerHint.ZIndex = 3

do
	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.BackgroundColor3 = _th.Border
	line.BackgroundTransparency = 0.5
	line.BorderSizePixel = 0
	line.ZIndex = 3
	line.Parent = footer

	local countLabel = makeLabel(footer, "", 11, _th.Good, Enum.Font.GothamBold)
	countLabel.TextXAlignment = Enum.TextXAlignment.Right
	countLabel.Position = UDim2.new(1, -170, 0, 0)
	countLabel.Size = UDim2.fromOffset(84, FOOTER_H)
	countLabel.ZIndex = 3
	_th.SetActiveCount = function(n)
		countLabel.Text = n > 0 and (n .. " ON") or ""
	end

	_th.SetHint = function(text)
		footerHint.Text = text or ("BETA v1  |  " .. bindName(_cfg.MenuKey) .. " to hide  |  drag the title to move")
		footerHint.TextColor3 = text and _th.AccentLight or _th.SubText
	end
end

local fpsLabel = makeLabel(footer, "-- FPS", 11, _th.AccentLight, Enum.Font.GothamBold)
fpsLabel.TextXAlignment = Enum.TextXAlignment.Right
fpsLabel.Position = UDim2.new(1, -82, 0, 0)
fpsLabel.Size = UDim2.fromOffset(62, FOOTER_H)
fpsLabel.ZIndex = 3

------------------------------ HOME TAB ------------------------------
;(function()
	local home = createPage("Home", 1)
	local o = newOrder()

	local s = createSection(home, "Quick Toggles", o())
	local quick = {
		{ "Enable Wreath", "Enabled" },
		{ "Enable Deadeye", "DeadeyeEnabled" },
		{ "Float", "FloatEnabled" },
		{ "Speed Hack", "SpeedHack" },
		{ "Nostoping", "Nostoping" },
		{ "Infinite Jump", "InfiniteJump" },
		{ "God Mode", "GodMode" },
		{ "Fullbright", "Fullbright" },
		{ "Chat Log Overlay", "ChatOverlay" },
	}
	for _, q in ipairs(quick) do
		createToggle(s, q[1], _cfg[q[2]], o(), function(v)
			setFeature(q[2], v)
		end)
	end

	s = createSection(home, "What's On", o())
	local status = createInfo(s, "Nothing is switched on.", 76, o())
	status.TextTruncate = Enum.TextTruncate.AtEnd
	task.spawn(function()
		while status.Parent do
			local names = {}
			for _, f in ipairs(FEATURES) do
				if _cfg[f[2]] == true then
					table.insert(names, f[1])
				end
			end
			if #names > 0 then
				status.Text = #names .. " on: " .. table.concat(names, ", ")
			else
				status.Text = "Nothing is switched on."
			end
			task.wait(0.5)
		end
	end)

	s = createSection(home, "Quick Actions", o())
	createButtonRow(s, "Disable All Features", _th.Danger, o(), function()
		disableAllFeatures()
		toast("All features disabled", nil)
	end)
	createButtonRow(s, "Return To Previous Spot", _th.AccentLight, o(), function()
		local message = returnToLastSpot()
		toast(message, nil)
	end)
	createButtonRow(s, "Reset Character", _th.AccentLight, o(), function()
		local humanoid = _lp.Character and _lp.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		end
	end)

	s = createSection(home, "Getting Around", o())
	createInfo(s, "Use the tabs above, or search to find any setting. Hover a setting for a description in the footer. Click a slider's value to type an exact number. " .. bindName(_cfg.PanicKey) .. " turns everything off.", 86, o())
end)()

-- Back-to-top button: appears once you've scrolled down a page
do
	local topButton = Instance.new("TextButton")
	topButton.AnchorPoint = Vector2.new(1, 1)
	topButton.Position = UDim2.new(1, -24, 1, -(FOOTER_H + 12))
	topButton.Size = UDim2.fromOffset(34, 34)
	topButton.BackgroundColor3 = Color3.new(1, 1, 1)
	topButton.BorderSizePixel = 0
	topButton.Font = Enum.Font.GothamBlack
	topButton.TextSize = 14
	topButton.TextColor3 = Color3.new(1, 1, 1)
	topButton.Text = "^"
	topButton.ZIndex = 6
	topButton.Visible = false
	topButton.Parent = panel
	corner(topButton, 17)
	gradient(topButton, _th.Accent, _th.Cyan, 45)

	topButton.Activated:Connect(function()
		uiClick(1.2)
		for _, page in pairs(pages) do
			if page.Visible then
				TweenService:Create(page, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					CanvasPosition = Vector2.zero,
				}):Play()
			end
		end
	end)

	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.15 then
			return
		end
		acc = 0
		local show = false
		for _, page in pairs(pages) do
			if page.Visible and page.CanvasPosition.Y > 160 then
				show = true
			end
		end
		topButton.Visible = show
	end)
end

----------------------------- WREATH TAB -----------------------------
;(function()
	local wreath = createPage("Wreath", 2)
	local o = newOrder()
	local s = createSection(wreath, "General", o())
	createToggle(s, "Enable Wreath", _cfg.Enabled, o(), function(v) _cfg.Enabled = v end, "Wreath")
	createToggle(s, "Team Check", _cfg.TeamCheck, o(), function(v) _cfg.TeamCheck = v end)

	s = createSection(wreath, "Keybind", o(), true)
	createKeybind(s, "Wreath Key", "WreathKey", o())
	createInfo(s, "Click the row, then press any key or middle click. Esc / Backspace clears it. Roblox can't read mouse side buttons: map yours to a keyboard key in your mouse software, then bind that key here.", 70, o())

	s = createSection(wreath, "Teams", o())
	createToggle(s, "Use Team Colors", _cfg.UseTeamColors, o(), function(v) _cfg.UseTeamColors = v end)
	createColorCycler(s, "Teammate Color", "AllyColorIndex", o())
	createColorCycler(s, "Enemy Color", "EnemyColorIndex", o())

	s = createSection(wreath, "Info", o())
	createToggle(s, "Show Names", _cfg.ShowNames, o(), function(v) _cfg.ShowNames = v end)
	createToggle(s, "Show Health", _cfg.ShowHealth, o(), function(v) _cfg.ShowHealth = v end)
	createToggle(s, "Show Distance", _cfg.ShowDistance, o(), function(v) _cfg.ShowDistance = v end)
	createToggle(s, "Show Avatar", _cfg.ShowAvatar, o(), function(v) _cfg.ShowAvatar = v end)
	createToggle(s, "Show Held Item", _cfg.ShowTool, o(), function(v) _cfg.ShowTool = v end)

	s = createSection(wreath, "Boxes + Tracers", o())
	createToggle(s, "Show Boxes", _cfg.ShowBoxes, o(), function(v) _cfg.ShowBoxes = v end)
	createToggle(s, "Show Tracers", _cfg.ShowTracers, o(), function(v) _cfg.ShowTracers = v end)
	createSegmented(s, "Tracer Origin", TRACER_ORIGINS, _cfg.TracerOriginIndex, o(),
		function(option) return option[1] end,
		function(i) _cfg.TracerOriginIndex = i end)
	createToggle(s, "Highlight Closest Enemy", _cfg.ShowClosest, o(), function(v) _cfg.ShowClosest = v end)

	s = createSection(wreath, "Visuals", o())
	createSlider(s, "Fill Transparency", 0, 1, _cfg.FillTransparency, o(),
		function(v) return string.format("%.2f", v) end,
		function(v) _cfg.FillTransparency = v end)
	createSlider(s, "Max Distance", 50, 2000, _cfg.MaxDistance, o(),
		function(v) return string.format("%d studs", math.floor(v)) end,
		function(v) _cfg.MaxDistance = v end)
end)()

---------------------------- DEADEYE TAB -----------------------------
;(function()
	local deadeye = createPage("Deadeye", 3)
	local o = newOrder()
	local s = createSection(deadeye, "Lock-On", o())
	createToggle(s, "Enable Deadeye", _cfg.DeadeyeEnabled, o(), function(v)
		_cfg.DeadeyeEnabled = v
	end, "Deadeye")
	createInfo(s, "HOLD your Hold Key (Right Click by default) to lock onto the closest player inside the circle. Camera Pull turns the camera so they sit under your real cursor, so any gun hits. Cursor Overlay keeps the camera still but needs your gun code to read DeadeyeAimPos.", 96, o())

	s = createSection(deadeye, "Hold Key", o())
	createKeybind(s, "Hold To Lock Key", "DeadeyeHoldKey", o(), true)
	createInfo(s, "Click the row, then press the key you want to HOLD: Left Ctrl, Shift, Q, middle click, or right click again. Esc / Backspace clears it.", 62, o())

	s = createSection(deadeye, "Keybind", o(), true)
	createKeybind(s, "Deadeye Key", "DeadeyeKey", o())
	createInfo(s, "The key turns Deadeye on / off. Click the row, then press any key or middle click. Esc / Backspace clears it. Roblox can't read mouse side buttons: map yours to a keyboard key in your mouse software, then bind that key here.", 82, o())

	s = createSection(deadeye, "Aim", o())
	createSegmented(s, "Deadeye View", DEADEYE_VIEWS, _cfg.DeadeyeViewIndex, o(),
		function(option) return option[1] end,
		function(i) _cfg.DeadeyeViewIndex = i end)
	createSegmented(s, "Third Person Method", DEADEYE_METHODS, _cfg.DeadeyeMethodIndex, o(),
		function(option) return option[1] end,
		function(i) _cfg.DeadeyeMethodIndex = i end)
	createSegmented(s, "Target Part", DEADEYE_PARTS, _cfg.DeadeyePartIndex, o(),
		function(option) return option[1] end,
		function(i) _cfg.DeadeyePartIndex = i end)
	createSegmented(s, "Target Priority", { { "Cursor", 1 }, { "Distance", 2 }, { "Health", 3 } }, _cfg.DeadeyePriority, o(),
		function(option) return option[1] end,
		function(i) _cfg.DeadeyePriority = i end)
	createSlider(s, "Lock Strength", 5, 100, _cfg.DeadeyeStrength, o(),
		function(v) return string.format("%d%%", math.floor(v)) end,
		function(v) _cfg.DeadeyeStrength = v end)
	createSlider(s, "Circle Size", 50, 600, _cfg.DeadeyeRadius, o(),
		function(v) return string.format("%d px", math.floor(v)) end,
		function(v) _cfg.DeadeyeRadius = v end)
	createSlider(s, "Lead Moving Targets", 0, 0.3, _cfg.DeadeyePredict, o(),
		function(v) return string.format("%.2f s", v) end,
		function(v) _cfg.DeadeyePredict = v end)

	s = createSection(deadeye, "Cursor (third person)", o())
	createSegmented(s, "Cursor Style", CURSOR_STYLES, _cfg.CursorStyleIndex, o(),
		function(option) return option[1] end,
		function(i) _cfg.CursorStyleIndex = i end)
	createSlider(s, "Cursor Size", 6, 40, _cfg.CursorSize, o(),
		function(v) return string.format("%d px", math.floor(v)) end,
		function(v) _cfg.CursorSize = v end)
	createColorCycler(s, "Cursor Color", "CursorColorIndex", o())

	s = createSection(deadeye, "Circle", o())
	createToggle(s, "Show Circle", _cfg.DeadeyeShowCircle, o(), function(v)
		_cfg.DeadeyeShowCircle = v
	end)
	createCircleColorRow(s, "Circle Color", o())

	s = createSection(deadeye, "Filters", o())
	createToggle(s, "Ignore Teammates", _cfg.DeadeyeTeamCheck, o(), function(v)
		_cfg.DeadeyeTeamCheck = v
	end)
	createToggle(s, "Wall Check", _cfg.DeadeyeWallCheck, o(), function(v)
		_cfg.DeadeyeWallCheck = v
	end)
end)()

----------------------------- MOVE TAB -------------------------------
;(function()
	local movement = createPage("Move", 4)
	local o = newOrder()

	local s = createSection(movement, "Nostoping", o())
	createToggle(s, "Nostoping", _cfg.Nostoping, o(), function(v)
		_cfg.Nostoping = v
		if not v then
			restoreCollisions()
		end
	end, "Nostoping")
	createKeybind(s, "Nostoping Key", "NostopingKey", o())

	s = createSection(movement, "Float", o())
	createInfo(s, "Works entirely on its own - Nostoping doesn't need to be on. Space goes up, Ctrl goes down, movement keys fly you around.", 62, o())
	createToggle(s, "Float", _cfg.FloatEnabled, o(), function(v)
		_cfg.FloatEnabled = v
	end, "Float")
	createKeybind(s, "Float Key", "FloatKey", o())
	createSlider(s, "Float Speed", 16, 300, _cfg.FloatSpeed, o(),
		function(v) return string.format("%d", math.floor(v)) end,
		function(v) _cfg.FloatSpeed = v end)
	createSlider(s, "Vertical Speed", 16, 300, _cfg.FloatVertical, o(),
		function(v) return string.format("%d", math.floor(v)) end,
		function(v) _cfg.FloatVertical = v end)

	s = createSection(movement, "Speed", o())
	createToggle(s, "Speed Hack", _cfg.SpeedHack, o(), function(v)
		_cfg.SpeedHack = v
		applyWalkSpeed()
	end, "Speed Hack")
	createSlider(s, "Walk Speed", 16, 500, _cfg.WalkSpeed, o(),
		function(v) return string.format("%d", math.floor(v)) end,
		function(v)
			_cfg.WalkSpeed = v
			applyWalkSpeed()
		end)

	s = createSection(movement, "Jump", o())
	createToggle(s, "Infinite Jump", _cfg.InfiniteJump, o(), function(v)
		_cfg.InfiniteJump = v
	end, "Infinite Jump")
	createToggle(s, "Bunny Hop (hold Space)", _cfg.Bhop, o(), function(v)
		_cfg.Bhop = v
	end, "Bunny Hop")

	s = createSection(movement, "Airwalk", o())
	createToggle(s, "Airwalk", _cfg.Airwalk, o(), function(v)
		_cfg.Airwalk = v
	end, "Airwalk")
	createInfo(s, "A glowing platform follows your feet so you can walk on air. E raises it, Q lowers it.", 46, o())

	s = createSection(movement, "Jump Power + Gravity", o())
	createToggle(s, "Jump Hack", _cfg.JumpHack, o(), function(v)
		_cfg.JumpHack = v
		applyMovementMods()
	end, "Jump Hack")
	createSlider(s, "Jump Power", 30, 300, _cfg.JumpPower, o(),
		function(v) return string.format("%d", math.floor(v)) end,
		function(v)
			_cfg.JumpPower = v
			applyMovementMods()
		end)
	createToggle(s, "Low Gravity", _cfg.LowGravity, o(), function(v)
		_cfg.LowGravity = v
		applyMovementMods()
	end, "Low Gravity")
	createSlider(s, "Gravity", 5, 196, _cfg.GravityValue, o(),
		function(v) return string.format("%d", math.floor(v)) end,
		function(v)
			_cfg.GravityValue = v
			applyMovementMods()
		end)
end)()

----------------------------- TROLL TAB ------------------------------
local carStatus
;(function()
	local troll = createPage("Troll", 5)
	local o = newOrder()
	local s = createSection(troll, "Car Flight", o())
	createToggle(s, "Fly Car", _cfg.CarFly, o(), function(v)
		_cfg.CarFly = v
	end, "Fly Car")
	createSegmented(s, "Flight Speed", CAR_SPEEDS, _cfg.CarSpeedIndex, o(),
		function(option) return string.format("%d studs/s", option[2]) end,
		function(i) _cfg.CarSpeedIndex = i end)
	carStatus = createInfo(s, "Not in a vehicle", 42, o())
	createInfo(s, "Sit in any car, turn on Fly Car, then use W/A/S/D to fly where the camera points. E goes up, Q goes down. Don't press Space (it makes you hop out).", 86, o())

	s = createSection(troll, "Spin", o())
	createToggle(s, "Spin Character", _cfg.Spin, o(), function(v)
		_cfg.Spin = v
	end, "Spin")
	createSlider(s, "Spin Speed", 90, 1800, _cfg.SpinSpeed, o(),
		function(v) return string.format("%d deg/s", math.floor(v)) end,
		function(v) _cfg.SpinSpeed = v end)

	s = createSection(troll, "Player Modes", o())
	createInfo(s, "Pick a player in Player Control below, then press ORBIT, FOLLOW or HEADSIT. Press the same button again to stop. Only one mode runs at a time.", 62, o())
	createSlider(s, "Orbit Radius", 3, 60, _cfg.OrbitRadius, o(),
		function(v) return string.format("%d studs", math.floor(v)) end,
		function(v) _cfg.OrbitRadius = v end)
	createSlider(s, "Orbit Speed", 0.5, 12, _cfg.OrbitSpeed, o(),
		function(v) return string.format("%.1f rad/s", v) end,
		function(v) _cfg.OrbitSpeed = v end)
	createSlider(s, "Orbit Height", -5, 30, _cfg.OrbitHeight, o(),
		function(v) return string.format("%d studs", math.floor(v)) end,
		function(v) _cfg.OrbitHeight = v end)

	s = createSection(troll, "Teleport", o())
	createTextAction(s, "Teleport To Player", "username or first letters", "Teleport", o(), teleportToPlayer)

	s = createSection(troll, "Player Control", o())
	createPlayerPanel(s, o)

	s = createSection(troll, "Survival", o())
	createToggle(s, "God Mode", _cfg.GodMode, o(), function(v)
		setGodMode(v)
	end, "God Mode")
end)()

----------------------------- VIEW TAB -------------------------------
;(function()
	local view = createPage("View", 6)
	local o = newOrder()
	local s = createSection(view, "Field of View", o())
	createToggle(s, "Custom FOV", _cfg.CustomFOV, o(), function(v)
		_cfg.CustomFOV = v
		if not v and workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = originalFOV
		end
	end, "Custom FOV")
	createSlider(s, "FOV", 40, 120, _cfg.FOV, o(),
		function(v) return string.format("%d deg", math.floor(v)) end,
		function(v) _cfg.FOV = v end)

	s = createSection(view, "Freecam", o())
	createToggle(s, "Freecam", _cfg.Freecam, o(), function(v)
		setFreecam(v)
	end, "Freecam")
	createKeybind(s, "Freecam Key", "FreecamKey", o())
	createSlider(s, "Freecam Speed", 10, 300, _cfg.FreecamSpeed, o(),
		function(v) return string.format("%d studs/s", math.floor(v)) end,
		function(v) _cfg.FreecamSpeed = v end)
	createInfo(s, "Hold Right Click to look around. W A S D move, E up, Q down, Shift for 3x speed. Your character stays where it is.", 62, o())

	s = createSection(view, "Zoom", o())
	createKeybind(s, "Hold To Zoom", "ZoomKey", o())
	createSlider(s, "Zoom FOV", 8, 60, _cfg.ZoomFOV, o(),
		function(v) return string.format("%d deg", math.floor(v)) end,
		function(v) _cfg.ZoomFOV = v end)

	s = createSection(view, "Lighting", o())
	createToggle(s, "Fullbright", _cfg.Fullbright, o(), function(v)
		_cfg.Fullbright = v
	end, "Fullbright")
	createToggle(s, "No Fog", _cfg.NoFog, o(), function(v)
		_cfg.NoFog = v
	end, "No Fog")

	s = createSection(view, "Color Filter", o())
	createToggle(s, "Color Filter", _cfg.ColorFilter, o(), function(v)
		_cfg.ColorFilter = v
	end, "Color Filter")
	createSegmented(s, "Tint", FILTER_TINTS, _cfg.FilterTintIndex, o(),
		function(option) return option[1] end,
		function(i) _cfg.FilterTintIndex = i end)
	createSlider(s, "Brightness", -0.5, 0.5, _cfg.FilterBrightness, o(),
		function(v) return string.format("%+.2f", v) end,
		function(v) _cfg.FilterBrightness = v end)
	createSlider(s, "Contrast", -0.5, 1, _cfg.FilterContrast, o(),
		function(v) return string.format("%+.2f", v) end,
		function(v) _cfg.FilterContrast = v end)
	createSlider(s, "Saturation", -1, 1, _cfg.FilterSaturation, o(),
		function(v) return string.format("%+.2f", v) end,
		function(v) _cfg.FilterSaturation = v end)

	s = createSection(view, "Time Of Day", o())
	createToggle(s, "Time Control", _cfg.TimeControl, o(), function(v)
		_cfg.TimeControl = v
	end, "Time Control")
	createSlider(s, "Time", 0, 24, _cfg.TimeOfDay, o(),
		function(v) return string.format("%02d:%02d", math.floor(v) % 24, math.floor((v % 1) * 60)) end,
		function(v) _cfg.TimeOfDay = v end)

	s = createSection(view, "Camera", o())
	createSegmented(s, "Perspective", CAMERA_MODES, _cfg.CameraModeIndex, o(),
		function(option) return option[1] end,
		function(i)
			_cfg.CameraModeIndex = i
			applyCameraMode(i)
		end)
	createSlider(s, "Max Zoom Out Distance", 20, 500, _cfg.MaxZoom, o(),
		function(v) return string.format("%d studs", math.floor(v)) end,
		function(v)
			_cfg.MaxZoom = v
			originalMaxZoom = v
			if _cfg.CameraModeIndex ~= 2 then
				_lp.CameraMaxZoomDistance = v
			end
		end)
end)()

------------------------------ MISC TAB ------------------------------
;(function()
	local misc = createPage("Misc", 7)
	local o = newOrder()
	local s = createSection(misc, "Teleport Tools", o())
	createToggle(s, "Ctrl + Click Teleport", _cfg.ClickTP, o(), function(v)
		_cfg.ClickTP = v
	end, "Click Teleport")
	createInfo(s, "With this on, hold Ctrl and left click anywhere in the world to teleport to that spot.", 46, o())
	createButtonRow(s, "Return To Previous Spot", _th.AccentLight, o(), function()
		local message = returnToLastSpot()
		toast(message, nil)
	end)

	s = createSection(misc, "Waypoints", o())
	createToggle(s, "Waypoint Markers", _cfg.WaypointMarkers, o(), function(v)
		_cfg.WaypointMarkers = v
	end, "Waypoint Markers")
	createWaypointPanel(s, o)

	s = createSection(misc, "HUD", o())
	createToggle(s, "Stats HUD (FPS / ping)", _cfg.StatsHUD, o(), function(v)
		_cfg.StatsHUD = v
	end)
	createToggle(s, "Show Coordinates + Speed", _cfg.ShowCoords, o(), function(v)
		_cfg.ShowCoords = v
	end)
	createToggle(s, "Active Features List", _cfg.ActiveList, o(), function(v)
		_cfg.ActiveList = v
	end)
	createToggle(s, "Crosshair", _cfg.Crosshair, o(), function(v)
		_cfg.Crosshair = v
	end)
	createSlider(s, "Crosshair Size", 3, 24, _cfg.CrosshairSize, o(),
		function(v) return string.format("%d px", math.floor(v)) end,
		function(v) _cfg.CrosshairSize = v end)
	createColorCycler(s, "Crosshair Color", "CrosshairColorIndex", o())

	s = createSection(misc, "Loadouts", o())
	createLoadoutPanel(s, o)
	createInfo(s, "Export turns the features you have on into a short code. Copy it somewhere safe, paste it back in any time and press Import to switch the same features on again.", 62, o())

	s = createSection(misc, "Utility", o())
	createToggle(s, "Anti-AFK", _cfg.AntiAFK, o(), function(v)
		_cfg.AntiAFK = v
	end, "Anti-AFK")
	createButtonRow(s, "Reset Character", _th.AccentLight, o(), function()
		local humanoid = _lp.Character and _lp.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		end
	end)
	createButtonRow(s, "Disable All Features", _th.Danger, o(), function()
		disableAllFeatures()
		toast("All features disabled", nil)
	end)

	s = createSection(misc, "Safety + Alerts", o())
	createToggle(s, "Anti-Void", _cfg.AntiVoid, o(), function(v)
		_cfg.AntiVoid = v
	end, "Anti-Void")
	createToggle(s, "Respawn Where You Died", _cfg.DeathRespawn, o(), function(v)
		_cfg.DeathRespawn = v
	end, "Respawn At Death")
	createToggle(s, "Player Join / Leave Alerts", _cfg.JoinAlerts, o(), function(v)
		_cfg.JoinAlerts = v
	end)

	s = createSection(misc, "Server", o())
	createButtonRow(s, "Rejoin This Server", _th.AccentLight, o(), function()
		local message = rejoinServer()
		toast(message, nil)
	end)
	createButtonRow(s, "Join A New Server", _th.AccentLight, o(), function()
		local message = joinNewServer()
		toast(message, nil)
	end)
end)()

------------------------------ CHAT TAB ------------------------------
;(function()
	local chat = createPage("Chat", 9)
	local o = newOrder()

	local s = createSection(chat, "Chat Viewer", o())
	createToggle(s, "Chat Log Overlay", _cfg.ChatOverlay, o(), function(v)
		_cfg.ChatOverlay = v
	end, "Chat Overlay")
	createToggle(s, "Force Chat Visible", _cfg.ForceChat, o(), function(v)
		_cfg.ForceChat = v
	end, "Force Chat")
	createInfo(s, "The Chat Log shows every chat message you receive on screen, even if the game hides or locks its chat window. Force Chat Visible also keeps switching the game's own chat back on. Games with a fully custom chat may not be captured.", 90, o())

	s = createSection(chat, "Overlay", o())
	createSegmented(s, "Position", { { "Bottom Left", 1 }, { "Bottom Right", 2 }, { "Middle Right", 3 } }, _cfg.ChatPosIndex, o(),
		function(option) return option[1] end,
		function(i) _cfg.ChatPosIndex = i end)
	createSlider(s, "Text Size", 10, 20, _cfg.ChatTextSize, o(),
		function(v) return string.format("%d px", math.floor(v)) end,
		function(v) _cfg.ChatTextSize = math.floor(v) end)
	createSlider(s, "Background Transparency", 0, 0.9, _cfg.ChatTransparency, o(),
		function(v) return string.format("%d%%", math.floor(v * 100)) end,
		function(v) _cfg.ChatTransparency = v end)

	s = createSection(chat, "History", o())
	local filterCard = Instance.new("Frame")
	styleCard(filterCard, 52, o())
	filterCard.Parent = s
	local filterBox = createTextBox(filterCard, "filter by player or text",
		UDim2.fromOffset(10, 9), UDim2.new(1, -20, 0, 34))

	local listCard = Instance.new("Frame")
	styleCard(listCard, 280, o())
	listCard.Parent = s

	local list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(8, 8)
	list.Size = UDim2.new(1, -16, 1, -16)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 3
	list.ScrollBarImageColor3 = _th.Accent
	list.Parent = listCard

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 3)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = list

	local emptyLabel = makeLabel(listCard, "No messages yet", 12, _th.SubText)
	emptyLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	emptyLabel.Position = UDim2.fromScale(0.5, 0.5)
	emptyLabel.Size = UDim2.new(1, -20, 0, 20)
	emptyLabel.TextXAlignment = Enum.TextXAlignment.Center

	local function matches(entry)
		local q = string.lower(filterBox.Text)
		if q == "" then
			return true
		end
		return string.find(string.lower(entry.Display .. " " .. entry.Name .. " " .. entry.Raw), q, 1, true) ~= nil
	end

	local function addEntry(entry)
		if not list:IsDescendantOf(game) or not matches(entry) then
			return
		end
		emptyLabel.Visible = false
		local atBottom = list.CanvasPosition.Y + list.AbsoluteSize.Y >= list.AbsoluteCanvasSize.Y - 30

		local label = Instance.new("TextLabel")
		label.LayoutOrder = entry.Id
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, -6, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.RichText = true
		label.TextWrapped = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 12
		label.TextColor3 = _th.Text
		label.Text = _th.FormatChat(entry)
		label.Parent = list

		-- keep the list from growing forever
		local labels = {}
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("TextLabel") then
				table.insert(labels, child)
			end
		end
		if #labels > 220 then
			table.sort(labels, function(a, b)
				return a.LayoutOrder < b.LayoutOrder
			end)
			labels[1]:Destroy()
		end

		if atBottom then
			task.defer(function()
				list.CanvasPosition = Vector2.new(0, list.AbsoluteCanvasSize.Y)
			end)
		end
	end

	local function render()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("TextLabel") then
				child:Destroy()
			end
		end
		emptyLabel.Visible = true
		for _, entry in ipairs(_th.ChatLog) do
			addEntry(entry)
		end
	end

	table.insert(_th.ChatListeners, addEntry)
	filterBox:GetPropertyChangedSignal("Text"):Connect(render)
	render()

	createButtonRow(s, "Clear Chat History", _th.AccentLight, o(), function()
		table.clear(_th.ChatLog)
		render()
		toast("Chat history cleared", nil)
	end)
end)()

------------------------------ EXPLORER TAB ------------------------------
-- Browse the parts of the game your client can see: names, classes, properties,
-- attributes, scripts (metadata only) and previews of models, images and sounds.
;(function()
	local explorer = createPage("Explorer", 8)
	local o = newOrder()
	local CollectionService = game:GetService("CollectionService")

	-- ===== helpers =====
	local function esc(text)
		text = string.gsub(text, "&", "&amp;")
		text = string.gsub(text, "<", "&lt;")
		text = string.gsub(text, ">", "&gt;")
		return text
	end

	local function hex(c)
		return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end

	local function fmt(v)
		local t = typeof(v)
		if t == "number" then
			return tostring(math.floor(v * 1000 + 0.5) / 1000)
		elseif t == "string" then
			if #v > 90 then
				v = string.sub(v, 1, 90) .. "..."
			end
			return '"' .. esc(v) .. '"'
		elseif t == "boolean" then
			return v and "true" or "false"
		elseif t == "Vector3" then
			return string.format("%.2f, %.2f, %.2f", v.X, v.Y, v.Z)
		elseif t == "Vector2" then
			return string.format("%.1f, %.1f", v.X, v.Y)
		elseif t == "Color3" then
			return string.format('<font color="%s">####</font> %s', hex(v), hex(v))
		elseif t == "CFrame" then
			local p = v.Position
			return string.format("pos %.2f, %.2f, %.2f", p.X, p.Y, p.Z)
		elseif t == "EnumItem" or t == "BrickColor" then
			return v.Name
		elseif t == "Instance" then
			return esc(v:GetFullName())
		end
		return esc(tostring(v))
	end

	-- a path you can paste into your own scripts
	local function luaPath(inst)
		local parts = {}
		local cur = inst
		while cur and cur ~= game do
			local n = cur.Name
			if string.match(n, "^[%a_][%w_]*$") then
				table.insert(parts, 1, "." .. n)
			else
				table.insert(parts, 1, '["' .. n .. '"]')
			end
			cur = cur.Parent
		end
		return "game" .. table.concat(parts)
	end

	local function classColor(inst)
		if inst:IsA("LuaSourceContainer") then
			return Color3.fromRGB(90, 220, 130)
		elseif inst:IsA("BasePart") then
			return Color3.fromRGB(255, 170, 70)
		elseif inst:IsA("Model") or inst:IsA("Folder") then
			return Color3.fromRGB(110, 170, 255)
		elseif inst:IsA("Sound") then
			return Color3.fromRGB(255, 120, 190)
		elseif inst:IsA("GuiBase2d") then
			return Color3.fromRGB(190, 130, 255)
		elseif inst:IsA("ValueBase") then
			return Color3.fromRGB(255, 225, 90)
		elseif inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("BindableEvent") or inst:IsA("BindableFunction") then
			return Color3.fromRGB(255, 90, 100)
		end
		return Color3.fromRGB(150, 150, 170)
	end

	local function pivotOf(inst)
		if inst:IsA("BasePart") then
			return inst.Position
		elseif inst:IsA("Model") then
			return inst:GetPivot().Position
		elseif inst:IsA("Attachment") then
			return inst.WorldPosition
		end
		return nil
	end

	-- image-like assets that can be shown in the preview
	local IMAGE_FIELDS = {
		{ "Decal", "Texture" }, { "ImageLabel", "Image" }, { "ImageButton", "Image" },
		{ "ParticleEmitter", "Texture" }, { "Beam", "Texture" }, { "Trail", "Texture" },
		{ "SurfaceAppearance", "ColorMap" }, { "Shirt", "ShirtTemplate" }, { "Pants", "PantsTemplate" },
		{ "ShirtGraphic", "Graphic" }, { "SpecialMesh", "TextureId" }, { "Sky", "SkyboxFt" },
	}
	local function imageOf(inst)
		for _, pair in ipairs(IMAGE_FIELDS) do
			if inst:IsA(pair[1]) then
				local ok, v = pcall(function()
					return inst[pair[2]]
				end)
				if ok and type(v) == "string" and v ~= "" then
					return v
				end
			end
		end
		return nil
	end

	-- which properties to show for which kinds of objects
	local PROPS = {
		{ "Instance", { "Archivable" } },
		{ "PVInstance", {} },
		{ "BasePart", { "Position", "Orientation", "Size", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanTouch", "CanQuery", "CastShadow", "Massless", "Mass", "AssemblyLinearVelocity", "CollisionGroup" } },
		{ "Part", { "Shape" } },
		{ "MeshPart", { "MeshId", "TextureID", "DoubleSided", "RenderFidelity" } },
		{ "SpecialMesh", { "MeshId", "TextureId", "MeshType", "Scale", "Offset" } },
		{ "Model", { "PrimaryPart", "ModelStreamingMode" } },
		{ "Humanoid", { "Health", "MaxHealth", "WalkSpeed", "JumpPower", "JumpHeight", "HipHeight", "RigType", "DisplayName", "Sit", "PlatformStand" } },
		{ "Sound", { "SoundId", "Volume", "Playing", "Looped", "TimePosition", "TimeLength", "PlaybackSpeed", "RollOffMaxDistance" } },
		{ "Decal", { "Texture", "Color3", "Transparency", "Face", "ZIndex" } },
		{ "SurfaceAppearance", { "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap" } },
		{ "GuiObject", { "Visible", "AbsolutePosition", "AbsoluteSize", "BackgroundColor3", "BackgroundTransparency", "ZIndex" } },
		{ "ImageLabel", { "Image", "ImageColor3", "ImageTransparency", "ScaleType" } },
		{ "ImageButton", { "Image", "ImageColor3", "ImageTransparency", "ScaleType" } },
		{ "TextLabel", { "Text", "Font", "TextSize", "TextColor3" } },
		{ "TextButton", { "Text", "Font", "TextSize", "TextColor3" } },
		{ "TextBox", { "Text", "PlaceholderText", "Font", "TextSize" } },
		{ "ScreenGui", { "Enabled", "DisplayOrder", "ResetOnSpawn", "IgnoreGuiInset" } },
		{ "BaseScript", { "Enabled" } },
		{ "Script", { "RunContext" } },
		{ "ValueBase", { "Value" } },
		{ "Light", { "Brightness", "Color", "Enabled", "Shadows" } },
		{ "PointLight", { "Range" } },
		{ "SpotLight", { "Range", "Angle" } },
		{ "ProximityPrompt", { "ActionText", "ObjectText", "HoldDuration", "MaxActivationDistance", "KeyboardKeyCode", "Enabled" } },
		{ "ClickDetector", { "MaxActivationDistance" } },
		{ "Tool", { "ToolTip", "CanBeDropped", "RequiresHandle", "Enabled" } },
		{ "Accoutrement", { "AccessoryType" } },
		{ "Camera", { "FieldOfView", "CameraType", "CFrame" } },
		{ "Workspace", { "Gravity", "FallenPartsDestroyHeight", "StreamingEnabled", "CurrentCamera" } },
		{ "Lighting", { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogStart", "FogEnd", "FogColor", "GlobalShadows", "ExposureCompensation", "GeographicLatitude" } },
		{ "Atmosphere", { "Density", "Offset", "Color", "Decay", "Glare", "Haze" } },
		{ "Sky", { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp", "StarCount", "SunTextureId", "MoonTextureId" } },
		{ "SoundService", { "AmbientReverb", "DistanceFactor", "DopplerScale", "RolloffScale" } },
		{ "ParticleEmitter", { "Texture", "Rate", "Lifetime", "Speed", "Enabled" } },
		{ "Beam", { "Texture", "Width0", "Width1", "Enabled" } },
		{ "Animation", { "AnimationId" } },
		{ "Attachment", { "Position", "WorldPosition" } },
		{ "JointInstance", { "Part0", "Part1", "Enabled" } },
		{ "WeldConstraint", { "Part0", "Part1", "Enabled" } },
		{ "Constraint", { "Enabled", "Attachment0", "Attachment1" } },
		{ "Team", { "TeamColor", "AutoAssignable" } },
		{ "Player", { "UserId", "DisplayName", "AccountAge", "Team", "Neutral" } },
		{ "Shirt", { "ShirtTemplate" } },
		{ "Pants", { "PantsTemplate" } },
	}

	local function propertyLines(inst)
		local lines, seen = {}, {}
		for _, group in ipairs(PROPS) do
			if inst:IsA(group[1]) then
				for _, prop in ipairs(group[2]) do
					if not seen[prop] then
						seen[prop] = true
						local ok, value = pcall(function()
							return inst[prop]
						end)
						if ok and value ~= nil then
							table.insert(lines, string.format('<font color="#9a9aaa">%s</font>   %s', prop, fmt(value)))
						end
					end
				end
			end
		end
		return lines
	end

	-- ===== text cards (auto-sized, rich text) =====
	local function makeTextCard(parent, order)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 40)
		card.AutomaticSize = Enum.AutomaticSize.Y
		card.BackgroundColor3 = _th.Inset
		card.BackgroundTransparency = 0.35
		card.BorderSizePixel = 0
		card.LayoutOrder = order
		card.Parent = parent
		corner(card, CARD_RADIUS)
		outline(card, _th.Border, 0.6)

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 12)
		pad.PaddingRight = UDim.new(0, 12)
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingBottom = UDim.new(0, 10)
		pad.Parent = card

		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.RichText = true
		label.TextWrapped = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 12
		label.TextColor3 = _th.Text
		label.Text = ""
		label.Parent = card
		return label
	end

	local function smallButton(parent, text, color, onClick)
		local b = Instance.new("TextButton")
		b.BackgroundColor3 = _th.Surface
		b.BackgroundTransparency = 0.25
		b.BorderSizePixel = 0
		b.AutoButtonColor = true
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.TextColor3 = color
		b.Text = text
		b.Parent = parent
		corner(b, 9)
		outline(b, color, 0.55, 1)
		b.Activated:Connect(function()
			uiClick(1)
			onClick(b)
		end)
		return b
	end

	-- forward declarations (the UI below calls these)
	local setRoot, selectInstance, refreshTree, renderDetails, updateActions, revealInTree

	local ROOTS = {
		{ "Game", function() return game end },
		{ "Workspace", function() return workspace end },
		{ "ReplicatedStorage", function() return game:GetService("ReplicatedStorage") end },
		{ "ReplicatedFirst", function() return game:GetService("ReplicatedFirst") end },
		{ "Lighting", function() return game:GetService("Lighting") end },
		{ "SoundService", function() return game:GetService("SoundService") end },
		{ "StarterGui", function() return game:GetService("StarterGui") end },
		{ "StarterPack", function() return game:GetService("StarterPack") end },
		{ "StarterPlayer", function() return game:GetService("StarterPlayer") end },
		{ "Players", function() return game:GetService("Players") end },
		{ "Teams", function() return game:GetService("Teams") end },
		{ "PlayerGui", function() return _pg end },
		{ "My Character", function() return _lp.Character end },
	}

	-- ===== UI: browse =====
	local s = createSection(explorer, "Browse", o())

	createInfo(s, "Pick where to look, then open folders with the arrow and click any object to inspect it. This shows what your client can see; scripts show details but not their code.", 62, o())

	local rootButtons = {}
	local rows = math.ceil(#ROOTS / 3)
	local rootGrid = Instance.new("Frame")
	rootGrid.BackgroundTransparency = 1
	rootGrid.Size = UDim2.new(1, 0, 0, rows * 34 + (rows - 1) * 6)
	rootGrid.LayoutOrder = o()
	rootGrid.Parent = s
	local rootLayout = Instance.new("UIGridLayout")
	rootLayout.CellSize = UDim2.new(1 / 3, -4, 0, 34)
	rootLayout.CellPadding = UDim2.fromOffset(6, 6)
	rootLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rootLayout.Parent = rootGrid
	for i, r in ipairs(ROOTS) do
		local b = Instance.new("TextButton")
		b.LayoutOrder = i
		b.BorderSizePixel = 0
		b.AutoButtonColor = true
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.Text = r[1]
		b.Parent = rootGrid
		corner(b, 9)
		rootButtons[i] = b
		b.Activated:Connect(function()
			uiClick(1.1)
			setRoot(i)
		end)
	end

	local statusLabel = createInfo(s, "", 36, o())

	local searchCard = Instance.new("Frame")
	styleCard(searchCard, 52, o())
	searchCard.Parent = s
	local searchBox = createTextBox(searchCard, "search names or classes in this location",
		UDim2.fromOffset(10, 9), UDim2.new(1, -20, 0, 34))

	local treeCard = Instance.new("Frame")
	styleCard(treeCard, 340, o())
	treeCard.Parent = s

	local ROW_H = 26
	local scroll = Instance.new("ScrollingFrame")
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(6, 6)
	scroll.Size = UDim2.new(1, -12, 1, -12)
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = _th.Accent
	scroll.Parent = treeCard

	local emptyTree = makeLabel(treeCard, "Nothing to show here", 12, _th.SubText)
	emptyTree.AnchorPoint = Vector2.new(0.5, 0.5)
	emptyTree.Position = UDim2.fromScale(0.5, 0.5)
	emptyTree.Size = UDim2.new(1, -20, 0, 20)
	emptyTree.TextXAlignment = Enum.TextXAlignment.Center
	emptyTree.Visible = false

	-- state
	local root = workspace
	local rootIndex = 2
	local selected = nil
	local expanded = setmetatable({}, { __mode = "k" })
	local limits = setmetatable({}, { __mode = "k" })
	local flat = {}
	local searchResults = nil
	local searchId = 0
	local PAGE = 150

	-- row pool: only the rows you can see exist, so huge folders stay fast
	local pool = {}
	for i = 1, 17 do
		local row = Instance.new("TextButton")
		row.Text = ""
		row.AutoButtonColor = false
		row.BorderSizePixel = 0
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, -6, 0, ROW_H - 2)
		row.Visible = false
		row.Parent = scroll
		corner(row, 6)

		local arrow = Instance.new("TextButton")
		arrow.BackgroundTransparency = 1
		arrow.Size = UDim2.fromOffset(18, ROW_H - 8)
		arrow.Font = Enum.Font.GothamBold
		arrow.TextSize = 12
		arrow.TextColor3 = _th.SubText
		arrow.Text = ">"
		arrow.Parent = row

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(8, 8)
		dot.BorderSizePixel = 0
		dot.Parent = row
		corner(dot, 4)

		local nameLabel = makeLabel(row, "", 12, _th.Text)
		local classLabel = makeLabel(row, "", 10, _th.SubText)
		classLabel.AnchorPoint = Vector2.new(1, 0)
		classLabel.Position = UDim2.new(1, -8, 0, 0)
		classLabel.Size = UDim2.new(0, 140, 1, 0)
		classLabel.TextXAlignment = Enum.TextXAlignment.Right

		local ui = { Row = row, Arrow = arrow, Dot = dot, Name = nameLabel, Class = classLabel }
		pool[i] = ui

		row.Activated:Connect(function()
			local e = ui.Entry
			if not e then
				return
			end
			if e.More then
				limits[e.More] = (limits[e.More] or PAGE) + PAGE
				refreshTree()
			else
				selectInstance(e.Inst)
			end
		end)
		arrow.Activated:Connect(function()
			local e = ui.Entry
			if e and e.Inst and e.HasKids then
				expanded[e.Inst] = not expanded[e.Inst]
				refreshTree()
			end
		end)
	end

	local function rebuild()
		local list = {}
		if searchResults then
			for _, inst in ipairs(searchResults) do
				if inst:IsDescendantOf(game) then
					table.insert(list, { Inst = inst, Depth = 0, Search = true })
				end
			end
		elseif root then
			local function walk(inst, depth)
				local ok, children = pcall(function()
					return inst:GetChildren()
				end)
				if not ok then
					return
				end
				local limit = limits[inst] or PAGE
				for i, child in ipairs(children) do
					if #list >= 6000 then
						return
					end
					if i > limit then
						table.insert(list, { More = inst, Count = #children - limit, Depth = depth })
						break
					end
					local hasKids = child:FindFirstChildWhichIsA("Instance") ~= nil
					table.insert(list, { Inst = child, Depth = depth, HasKids = hasKids })
					if hasKids and expanded[child] then
						walk(child, depth + 1)
					end
				end
			end
			walk(root, 0)
		end
		flat = list
		scroll.CanvasSize = UDim2.new(0, 0, 0, #flat * ROW_H + 4)
		emptyTree.Visible = #flat == 0
	end

	local function updateRows()
		local first = math.floor(scroll.CanvasPosition.Y / ROW_H)
		for i, ui in ipairs(pool) do
			local idx = first + i
			local entry = flat[idx]
			ui.Entry = entry
			if not entry then
				ui.Row.Visible = false
			else
				ui.Row.Visible = true
				ui.Row.Position = UDim2.fromOffset(2, (idx - 1) * ROW_H)
				local x = 4 + entry.Depth * 14
				if entry.More then
					ui.Arrow.Visible = false
					ui.Dot.Visible = false
					ui.Name.Position = UDim2.fromOffset(x + 4, 0)
					ui.Name.Size = UDim2.new(1, -(x + 12), 1, 0)
					ui.Name.Text = "... " .. entry.Count .. " more (click to load more)"
					ui.Name.TextColor3 = _th.AccentLight
					ui.Class.Text = ""
					ui.Row.BackgroundTransparency = 1
				else
					local inst = entry.Inst
					ui.Arrow.Visible = (entry.HasKids and not entry.Search) == true
					ui.Arrow.Position = UDim2.fromOffset(x, 3)
					ui.Arrow.Text = expanded[inst] and "v" or ">"
					ui.Dot.Visible = true
					ui.Dot.Position = UDim2.fromOffset(x + 20, 9)
					ui.Dot.BackgroundColor3 = classColor(inst)
					ui.Name.Position = UDim2.fromOffset(x + 34, 0)
					ui.Name.Size = UDim2.new(1, -(x + 34 + 150), 1, 0)
					ui.Name.Text = inst.Name
					ui.Name.TextColor3 = _th.Text
					local right = inst.ClassName
					if entry.Search and inst.Parent then
						right = right .. "  |  " .. inst.Parent.Name
					end
					ui.Class.Text = right
					ui.Row.BackgroundColor3 = _th.Accent
					ui.Row.BackgroundTransparency = inst == selected and 0.7 or 1
				end
			end
		end
	end

	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(updateRows)

	local function updateStatus()
		local name = ROOTS[rootIndex][1]
		if not root then
			statusLabel.Text = name .. " is not available right now."
		elseif searchResults then
			statusLabel.Text = #searchResults .. " matches in " .. name .. (#searchResults >= 300 and " (showing the first 300)" or "")
		else
			local ok, n = pcall(function()
				return #root:GetChildren()
			end)
			statusLabel.Text = ok and (name .. "  |  " .. n .. " top-level objects") or ("Can't read " .. name .. " from here.")
		end
	end

	refreshTree = function()
		rebuild()
		updateRows()
		updateStatus()
	end

	local function paintRoots()
		for i, b in ipairs(rootButtons) do
			local on = i == rootIndex
			b.BackgroundColor3 = on and _th.Accent or _th.Surface
			b.BackgroundTransparency = on and 0.1 or 0.25
			b.TextColor3 = on and Color3.new(1, 1, 1) or _th.SubText
		end
	end

	-- toolbar
	local toolbar = Instance.new("Frame")
	toolbar.BackgroundTransparency = 1
	toolbar.Size = UDim2.new(1, 0, 0, 34)
	toolbar.LayoutOrder = o()
	toolbar.Parent = s
	local toolbarGrid = Instance.new("UIGridLayout")
	toolbarGrid.CellSize = UDim2.new(0.5, -3, 0, 34)
	toolbarGrid.CellPadding = UDim2.fromOffset(6, 6)
	toolbarGrid.SortOrder = Enum.SortOrder.LayoutOrder
	toolbarGrid.Parent = toolbar
	smallButton(toolbar, "REFRESH", _th.AccentLight, function()
		refreshTree()
	end).LayoutOrder = 1
	smallButton(toolbar, "COLLAPSE ALL", _th.SubText, function()
		table.clear(expanded)
		refreshTree()
	end).LayoutOrder = 2

	-- ===== UI: selected object =====
	s = createSection(explorer, "Selected Object", o())

	local overviewLabel = makeTextCard(s, o())

	local pathCard = Instance.new("Frame")
	styleCard(pathCard, 52, o())
	pathCard.Parent = s
	local pathBox = createTextBox(pathCard, "path of the selected object",
		UDim2.fromOffset(10, 9), UDim2.new(1, -20, 0, 34))
	pathBox.TextEditable = false

	-- preview
	local previewCard = Instance.new("Frame")
	styleCard(previewCard, 200, o())
	previewCard.Parent = s

	local viewport = Instance.new("ViewportFrame")
	viewport.Position = UDim2.fromOffset(8, 8)
	viewport.Size = UDim2.new(1, -16, 1, -16)
	viewport.BackgroundColor3 = _th.Inset
	viewport.BackgroundTransparency = 0.2
	viewport.BorderSizePixel = 0
	viewport.Ambient = Color3.fromRGB(170, 170, 170)
	viewport.LightColor = Color3.new(1, 1, 1)
	viewport.Visible = false
	viewport.Parent = previewCard
	corner(viewport, 8)

	local vpCamera = Instance.new("Camera")
	vpCamera.FieldOfView = 50
	vpCamera.Parent = viewport
	viewport.CurrentCamera = vpCamera

	local previewImage = Instance.new("ImageLabel")
	previewImage.Position = UDim2.fromOffset(8, 8)
	previewImage.Size = UDim2.new(1, -16, 1, -16)
	previewImage.BackgroundColor3 = _th.Inset
	previewImage.BackgroundTransparency = 0.2
	previewImage.BorderSizePixel = 0
	previewImage.ScaleType = Enum.ScaleType.Fit
	previewImage.Visible = false
	previewImage.Parent = previewCard
	corner(previewImage, 8)

	local previewNote = makeLabel(previewCard, "Select something to preview it", 12, _th.SubText)
	previewNote.AnchorPoint = Vector2.new(0.5, 0.5)
	previewNote.Position = UDim2.fromScale(0.5, 0.5)
	previewNote.Size = UDim2.new(1, -24, 0, 36)
	previewNote.TextXAlignment = Enum.TextXAlignment.Center
	previewNote.TextWrapped = true
	previewNote.TextTruncate = Enum.TextTruncate.None

	local previewClone = nil
	local previewCenter, previewRadius, previewDist = Vector3.zero, 5, 12
	local previewAngle = 0

	local function clearPreview()
		if previewClone then
			previewClone:Destroy()
			previewClone = nil
		end
		viewport.Visible = false
		previewImage.Visible = false
		previewNote.Visible = true
	end

	local function setPreview(inst)
		clearPreview()
		if not inst then
			previewNote.Text = "Select something to preview it"
			return
		end

		local img = imageOf(inst)
		if img then
			previewImage.Image = img
			previewImage.Visible = true
			previewNote.Visible = false
			return
		end
		if inst:IsA("Sound") then
			previewNote.Text = "Sound: use Play / Stop below"
			return
		end

		local drawable = (inst:IsA("BasePart") and not inst:IsA("Terrain")) or inst:IsA("Model") or inst:IsA("Accoutrement") or inst:IsA("Tool")
		if not drawable then
			previewNote.Text = "No visual preview for a " .. inst.ClassName
			return
		end

		local okCount, count = pcall(function()
			return #inst:GetDescendants()
		end)
		if okCount and count > 1500 then
			previewNote.Text = "Too big to preview (" .. count .. " objects)"
			return
		end

		local ok, clone = pcall(function()
			local was = inst.Archivable
			inst.Archivable = true
			local c = inst:Clone()
			inst.Archivable = was
			return c
		end)
		if not ok or not clone then
			previewNote.Text = "This object can't be copied for a preview"
			return
		end

		-- never bring scripts or sounds into the preview
		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("LuaSourceContainer") or d:IsA("Sound") then
				d:Destroy()
			end
		end

		-- bounding box of everything drawable
		local minV, maxV = nil, nil
		local function include(part)
			local sz, cf = part.Size, part.CFrame
			local ex = (math.abs(cf.RightVector.X) * sz.X + math.abs(cf.UpVector.X) * sz.Y + math.abs(cf.LookVector.X) * sz.Z) / 2
			local ey = (math.abs(cf.RightVector.Y) * sz.X + math.abs(cf.UpVector.Y) * sz.Y + math.abs(cf.LookVector.Y) * sz.Z) / 2
			local ez = (math.abs(cf.RightVector.Z) * sz.X + math.abs(cf.UpVector.Z) * sz.Y + math.abs(cf.LookVector.Z) * sz.Z) / 2
			local p = cf.Position
			local lo, hi = p - Vector3.new(ex, ey, ez), p + Vector3.new(ex, ey, ez)
			minV = minV and minV:Min(lo) or lo
			maxV = maxV and maxV:Max(hi) or hi
		end
		if clone:IsA("BasePart") then
			include(clone)
		end
		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("BasePart") then
				include(d)
			end
		end
		if not minV then
			clone:Destroy()
			previewNote.Text = "Nothing visible inside this object"
			return
		end

		clone.Parent = viewport
		previewClone = clone
		previewCenter = (minV + maxV) / 2
		previewRadius = math.max((maxV - minV).Magnitude / 2, 0.5)
		previewDist = previewRadius / math.sin(math.rad(vpCamera.FieldOfView / 2))
		viewport.Visible = true
		previewNote.Visible = false
	end

	RunService.Heartbeat:Connect(function(dt)
		if previewClone and viewport.Visible and viewport.AbsoluteSize.X > 0 then
			previewAngle += dt * 0.8
			local offset = Vector3.new(math.sin(previewAngle) * previewDist, previewRadius * 0.5, math.cos(previewAngle) * previewDist)
			vpCamera.CFrame = CFrame.lookAt(previewCenter + offset, previewCenter)
		end
	end)

	-- actions
	local actionHolder = Instance.new("Frame")
	actionHolder.BackgroundTransparency = 1
	actionHolder.Size = UDim2.new(1, 0, 0, 4 * 34 + 3 * 6)
	actionHolder.LayoutOrder = o()
	actionHolder.Parent = s
	local actionGrid = Instance.new("UIGridLayout")
	actionGrid.CellSize = UDim2.new(0.5, -3, 0, 34)
	actionGrid.CellPadding = UDim2.fromOffset(6, 6)
	actionGrid.SortOrder = Enum.SortOrder.LayoutOrder
	actionGrid.Parent = actionHolder

	local highlight = nil
	local startedSound = nil
	local moduleLines, moduleFor = nil, nil
	local armedUntil = 0

	local btnParent = smallButton(actionHolder, "SELECT PARENT", _th.AccentLight, function()
		if selected and selected.Parent then
			revealInTree(selected.Parent)
			selectInstance(selected.Parent)
		end
	end)
	btnParent.LayoutOrder = 1

	local btnShow = smallButton(actionHolder, "SHOW IN TREE", _th.AccentLight, function()
		if selected then
			revealInTree(selected)
		end
	end)
	btnShow.LayoutOrder = 2

	local btnGo = smallButton(actionHolder, "GO TO", _th.Good, function()
		if not selected then
			return
		end
		local pos = pivotOf(selected)
		local char = _lp.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if pos and hrp then
			rememberSpot()
			hrp.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0))
			hrp.AssemblyLinearVelocity = Vector3.zero
			toast("Teleported to " .. selected.Name, nil)
		end
	end)
	btnGo.LayoutOrder = 3

	local btnView = smallButton(actionHolder, "VIEW", _th.Good, function()
		if not selected then
			return
		end
		local cam = workspace.CurrentCamera
		local target = selected:IsA("BasePart") and selected or selected:FindFirstChildWhichIsA("BasePart", true)
		if cam and target then
			cam.CameraSubject = target
			toast("Viewing " .. selected.Name, nil)
		end
	end)
	btnView.LayoutOrder = 4

	local btnReset = smallButton(actionHolder, "RESET VIEW", _th.SubText, function()
		stopSpectate()
		toast("Camera back on you", nil)
	end)
	btnReset.LayoutOrder = 5

	local btnHighlight = smallButton(actionHolder, "HIGHLIGHT", _th.AccentLight, function()
		if highlight and highlight.Adornee == selected then
			highlight:Destroy()
			highlight = nil
		elseif selected and selected:IsA("PVInstance") then
			if highlight then
				highlight:Destroy()
			end
			highlight = Instance.new("Highlight")
			highlight.Name = "SentrixExplorerHighlight"
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			highlight.FillColor = _th.Accent
			highlight.OutlineColor = Color3.new(1, 1, 1)
			highlight.FillTransparency = 0.5
			highlight.Adornee = selected
			highlight.Parent = workspace.CurrentCamera or workspace
		end
		updateActions()
	end)
	btnHighlight.LayoutOrder = 6

	local btnSound = smallButton(actionHolder, "PLAY", _th.Good, function()
		if selected and selected:IsA("Sound") then
			if selected.IsPlaying then
				selected:Stop()
			else
				selected:Play()
				startedSound = selected
			end
		end
		updateActions()
	end)
	btnSound.LayoutOrder = 7

	local btnModule = smallButton(actionHolder, "INSPECT MODULE", _th.Danger, function()
		if not selected or not selected:IsA("ModuleScript") then
			return
		end
		if os.clock() > armedUntil then
			armedUntil = os.clock() + 3
			toast("Press again: this runs the module", nil)
			return
		end
		armedUntil = 0
		local target = selected
		task.spawn(function()
			local lines = {}
			local ok, err = pcall(function()
				local result = require(target)
				local t = typeof(result)
				if t == "table" then
					local keys = {}
					for k in pairs(result) do
						table.insert(keys, k)
					end
					table.sort(keys, function(a, b)
						return tostring(a) < tostring(b)
					end)
					table.insert(lines, "Returned a table with " .. #keys .. " entries:")
					for i, k in ipairs(keys) do
						if i > 40 then
							table.insert(lines, "...")
							break
						end
						local v = result[k]
						local vt = typeof(v)
						local shown = (vt == "function" or vt == "table") and vt or fmt(v)
						table.insert(lines, "  " .. esc(tostring(k)) .. '  <font color="#9a9aaa">(' .. vt .. ")</font>  " .. shown)
					end
				else
					table.insert(lines, "Returned a " .. t .. ": " .. fmt(result))
				end
			end)
			if not ok then
				lines = { '<font color="#FF4664">Could not require it:</font> ' .. esc(tostring(err)) }
			end
			if selected == target then
				moduleLines, moduleFor = lines, target
			end
		end)
	end)
	btnModule.LayoutOrder = 8

	updateActions = function()
		local has = selected ~= nil
		btnParent.Visible = has and selected.Parent ~= nil
		btnShow.Visible = has
		btnGo.Visible = has and pivotOf(selected) ~= nil
		btnView.Visible = has and (selected:IsA("BasePart") or selected:IsA("Model"))
		btnReset.Visible = true
		btnHighlight.Visible = has and selected:IsA("PVInstance")
		btnHighlight.Text = (highlight and highlight.Adornee == selected) and "REMOVE HIGHLIGHT" or "HIGHLIGHT"
		btnSound.Visible = has and selected:IsA("Sound")
		if has and selected:IsA("Sound") then
			btnSound.Text = selected.IsPlaying and "STOP" or "PLAY"
		end
		btnModule.Visible = has and selected:IsA("ModuleScript")
	end

	-- ===== UI: details =====
	s = createSection(explorer, "Details", o())
	local function titledCard(title)
		local head = makeLabel(s, title, 11, _th.AccentLight, Enum.Font.GothamBold)
		head.LayoutOrder = o()
		head.Size = UDim2.new(1, 0, 0, 16)
		return makeTextCard(s, o())
	end
	local attributesLabel = titledCard("ATTRIBUTES AND TAGS")
	local propertiesLabel = titledCard("PROPERTIES")
	local scriptLabel = titledCard("SCRIPT INFO")

	-- ===== behaviour =====
	local descendantText = ""
	local lastTexts = {}
	local function setText(key, label, text)
		if lastTexts[key] ~= text then
			lastTexts[key] = text
			label.Text = text
		end
	end

	renderDetails = function()
		if not selected then
			setText("overview", overviewLabel, "<b>Nothing selected</b>\nPick an object from the tree above to see its details.")
			setText("attributes", attributesLabel, "None")
			setText("properties", propertiesLabel, "None")
			setText("script", scriptLabel, "None")
			return
		end
		local inst = selected

		-- overview
		local lines = {}
		table.insert(lines, string.format('<b>%s</b>   <font color="#9a9aaa">%s</font>', esc(inst.Name), inst.ClassName))
		table.insert(lines, "Parent: " .. (inst.Parent and esc(inst.Parent:GetFullName()) or "nil"))
		local okKids, kids = pcall(function()
			return inst:GetChildren()
		end)
		if okKids then
			local counts, order = {}, {}
			for i, child in ipairs(kids) do
				if i > 400 then
					break
				end
				if not counts[child.ClassName] then
					counts[child.ClassName] = 0
					table.insert(order, child.ClassName)
				end
				counts[child.ClassName] += 1
			end
			table.sort(order, function(a, b)
				return counts[a] > counts[b]
			end)
			local parts = {}
			for i, className in ipairs(order) do
				if i > 6 then
					break
				end
				table.insert(parts, className .. " x" .. counts[className])
			end
			local summary = #parts > 0 and ("  (" .. table.concat(parts, ", ") .. ")") or ""
			table.insert(lines, "Children: " .. #kids .. summary)
		end
		table.insert(lines, "Descendants: " .. descendantText)
		setText("overview", overviewLabel, table.concat(lines, "\n"))

		-- attributes + tags
		local attrLines = {}
		local okAttr, attrs = pcall(function()
			return inst:GetAttributes()
		end)
		if okAttr then
			local keys = {}
			for k in pairs(attrs) do
				table.insert(keys, k)
			end
			table.sort(keys)
			for _, k in ipairs(keys) do
				local v = attrs[k]
				table.insert(attrLines, string.format('<font color="#9a9aaa">%s</font> (%s)   %s', esc(k), typeof(v), fmt(v)))
			end
		end
		local okTags, tags = pcall(function()
			return CollectionService:GetTags(inst)
		end)
		if okTags and #tags > 0 then
			table.insert(attrLines, 'Tags: <font color="#9a9aaa">' .. esc(table.concat(tags, ", ")) .. "</font>")
		end
		setText("attributes", attributesLabel, #attrLines > 0 and table.concat(attrLines, "\n") or "None")

		-- properties
		local propLines = propertyLines(inst)
		setText("properties", propertiesLabel, #propLines > 0 and table.concat(propLines, "\n") or "No common properties to show for this class.")

		-- script info
		if inst:IsA("LuaSourceContainer") then
			local sl = {}
			table.insert(sl, "Type: " .. inst.ClassName)
			local okE, enabled = pcall(function()
				return inst.Enabled
			end)
			if okE then
				table.insert(sl, "Enabled: " .. tostring(enabled))
			end
			local okR, runContext = pcall(function()
				return inst.RunContext
			end)
			if okR then
				table.insert(sl, "Runs on: " .. tostring(runContext))
			end
			table.insert(sl, "Path: " .. esc(luaPath(inst)))
			table.insert(sl, '<font color="#9a9aaa">Source code is not readable from a normal script, so only these details are shown.</font>')
			if inst:IsA("ModuleScript") then
				table.insert(sl, '<font color="#9a9aaa">INSPECT MODULE runs it and lists what it returns.</font>')
			end
			if moduleFor == inst and moduleLines then
				table.insert(sl, "")
				for _, line in ipairs(moduleLines) do
					table.insert(sl, line)
				end
			end
			setText("script", scriptLabel, table.concat(sl, "\n"))
		else
			setText("script", scriptLabel, "Not a script.")
		end
		updateActions()
	end

	selectInstance = function(inst)
		selected = inst
		moduleLines, moduleFor = nil, nil
		descendantText = "..."
		lastTexts = {}
		pathBox.Text = inst and luaPath(inst) or ""
		setPreview(inst)
		if inst then
			task.spawn(function()
				local ok, n = pcall(function()
					return #inst:GetDescendants()
				end)
				if selected == inst then
					descendantText = ok and tostring(n) or "unknown"
				end
			end)
		end
		renderDetails()
		updateRows()
	end

	revealInTree = function(inst)
		searchBox.Text = ""
		searchResults = nil
		local p = inst.Parent
		while p and p ~= root do
			expanded[p] = true
			p = p.Parent
		end
		rebuild()
		for idx, entry in ipairs(flat) do
			if entry.Inst == inst then
				scroll.CanvasPosition = Vector2.new(0, math.max(0, (idx - 3) * ROW_H))
				break
			end
		end
		updateRows()
		updateStatus()
	end

	setRoot = function(i)
		rootIndex = i
		local ok, r = pcall(ROOTS[i][2])
		root = ok and r or nil
		table.clear(expanded)
		table.clear(limits)
		searchResults = nil
		searchBox.Text = ""
		scroll.CanvasPosition = Vector2.zero
		selectInstance(nil)
		refreshTree()
		paintRoots()
	end

	-- search (runs in the background so big games don't freeze)
	local function runSearch(query)
		searchId += 1
		local mine = searchId
		query = string.lower(query)
		if query == "" then
			searchResults = nil
			refreshTree()
			return
		end
		if not root then
			return
		end
		task.spawn(function()
			local ok, list = pcall(function()
				return root:GetDescendants()
			end)
			if not ok then
				return
			end
			local results, scanned = {}, 0
			for _, inst in ipairs(list) do
				scanned += 1
				if string.find(string.lower(inst.Name), query, 1, true) or string.find(string.lower(inst.ClassName), query, 1, true) then
					table.insert(results, inst)
					if #results >= 300 then
						break
					end
				end
				if scanned % 3000 == 0 then
					task.wait()
					if mine ~= searchId then
						return
					end
				end
			end
			if mine ~= searchId then
				return
			end
			searchResults = results
			scroll.CanvasPosition = Vector2.zero
			refreshTree()
		end)
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local text = searchBox.Text
		task.delay(0.35, function()
			if searchBox.Text == text then
				runSearch(text)
			end
		end)
	end)

	-- keep everything live while the tab is open
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.5 then
			return
		end
		acc = 0
		if not explorer.Visible then
			return
		end
		if selected and selected ~= game and not selected:IsDescendantOf(game) then
			selectInstance(nil)
		end
		refreshTree()
		renderDetails()
	end)

	_th.ExplorerCleanup = function()
		if highlight then
			highlight:Destroy()
			highlight = nil
		end
		if startedSound then
			pcall(function()
				startedSound:Stop()
			end)
			startedSound = nil
		end
	end

	setRoot(2)
	renderDetails()
end)()

--------------------------------------------------------------------
-- LIVE THEME SWITCHING
-- Walks the whole menu and swaps every old theme color for the new one.
--------------------------------------------------------------------
;(function()
local function colorKey(c)
	return string.format("%d,%d,%d",
		math.floor(c.R * 10000 + 0.5),
		math.floor(c.G * 10000 + 0.5),
		math.floor(c.B * 10000 + 0.5))
end

local function recolorTree(root, map)
	local function swap(c)
		return map[colorKey(c)]
	end

	local function fix(obj)
		if obj:IsA("GuiObject") then
			local n = swap(obj.BackgroundColor3)
			if n then
				obj.BackgroundColor3 = n
			end
			if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				n = swap(obj.TextColor3)
				if n then
					obj.TextColor3 = n
				end
			end
			if obj:IsA("TextBox") then
				n = swap(obj.PlaceholderColor3)
				if n then
					obj.PlaceholderColor3 = n
				end
			end
			if obj:IsA("ScrollingFrame") then
				n = swap(obj.ScrollBarImageColor3)
				if n then
					obj.ScrollBarImageColor3 = n
				end
			end
		elseif obj:IsA("UIStroke") then
			local n = swap(obj.Color)
			if n then
				obj.Color = n
			end
		elseif obj:IsA("UIGradient") then
			local changed = false
			local keypoints = {}
			for i, kp in ipairs(obj.Color.Keypoints) do
				local n = swap(kp.Value)
				if n then
					changed = true
				end
				keypoints[i] = ColorSequenceKeypoint.new(kp.Time, n or kp.Value)
			end
			if changed then
				obj.Color = ColorSequence.new(keypoints)
			end
		end
	end

	fix(root)
	for _, d in ipairs(root:GetDescendants()) do
		fix(d)
	end
end

local function applyTheme(target)
	local map = {}
	for _, k in ipairs(THEME_KEYS) do
		local old, new = colorKey(_th[k]), colorKey(target[k])
		if old ~= new then
			map[old] = target[k]
		end
	end
	if next(map) == nil then
		return
	end
	for _, k in ipairs(THEME_KEYS) do
		_th[k] = target[k]
	end
	recolorTree(gui, map)
	recolorTree(circle, map)
	recolorTree(toastHolder, map)
	recolorTree(statsHud, map)
	recolorTree(activeList, map)
	if _th.ChatOverlayFrame then
		recolorTree(_th.ChatOverlayFrame, map)
	end
	STATUS_COLORS.OFF = _th.SubText
	STATUS_COLORS.READY = _th.AccentLight
	lastStatus = nil -- repaints the header status chip
end

-- Slider dragging fires a lot, so recolors are rate limited
local pendingTheme, lastThemeApply = nil, 0
local function requestTheme(target)
	if os.clock() - lastThemeApply > 0.05 then
		lastThemeApply = os.clock()
		pendingTheme = nil
		applyTheme(target)
	else
		pendingTheme = target
	end
end

RunService.Heartbeat:Connect(function()
	if pendingTheme and os.clock() - lastThemeApply > 0.05 then
		local t = pendingTheme
		pendingTheme = nil
		lastThemeApply = os.clock()
		applyTheme(t)
	end
end)

--------------------------- SETTINGS TAB -----------------------------
do
	local settingsPage = createPage("Settings", 10)
	local o = newOrder()

	local s = createSection(settingsPage, "Session Info", o())
	local sessionInfo = createInfo(s, "", 46, o())
	local function renderSessionInfo()
		local jobShort = string.sub(game.JobId ~= "" and game.JobId or "STUDIO", 1, 8)
		sessionInfo.Text = string.format(
			"%d player%s online  //  job %s",
			#Players:GetPlayers(),
			#Players:GetPlayers() == 1 and "" or "s",
			jobShort
		)
	end
	renderSessionInfo()
	Players.PlayerAdded:Connect(renderSessionInfo)
	Players.PlayerRemoving:Connect(function()
		task.defer(renderSessionInfo)
	end)

	s = createSection(settingsPage, "Theme", o())
	local setThemeSegment
	setThemeSegment = createSegmented(s, "UI Theme", THEMES, _cfg.ThemeIndex, o(),
		function(option) return option[1] end,
		function(i)
			_cfg.ThemeIndex = i
			pendingTheme = nil
			applyTheme(THEMES[i][2] or buildCustomTheme(_cfg.HueA, _cfg.HueB))
		end)

	local function onHueChanged()
		local wasCustom = _cfg.ThemeIndex == #THEMES
		_cfg.ThemeIndex = #THEMES
		requestTheme(buildCustomTheme(_cfg.HueA, _cfg.HueB))
		if not wasCustom then
			setThemeSegment(#THEMES)
		end
	end

	createSlider(s, "Custom Main Hue", 0, 360, _cfg.HueA, o(),
		function(v) return string.format("%d deg", math.floor(v)) end,
		function(v)
			_cfg.HueA = v
			onHueChanged()
		end)
	createSlider(s, "Custom Accent Hue", 0, 360, _cfg.HueB, o(),
		function(v) return string.format("%d deg", math.floor(v)) end,
		function(v)
			_cfg.HueB = v
			onHueChanged()
		end)
	createInfo(s, "Pick a preset, or drag the hue sliders to build your own colors. It recolors the whole menu instantly.", 46, o())

	s = createSection(settingsPage, "Interface", o())
	createSlider(s, "Menu Scale", 0.7, 1.3, _cfg.MenuScale, o(),
		function(v) return string.format("%.2fx", v) end,
		function(v)
			_cfg.MenuScale = v
			scale.Scale = v
		end)
	createSlider(s, "Menu Transparency", 0, 0.6, _cfg.MenuOpacity, o(),
		function(v) return string.format("%d%%", math.floor(v * 100)) end,
		function(v)
			_cfg.MenuOpacity = v
			panelBg.BackgroundTransparency = v
		end)
	createToggle(s, "Show FPS Counter", _cfg.ShowFPS, o(), function(v)
		_cfg.ShowFPS = v
		fpsLabel.Visible = v
	end)
	createToggle(s, "Notifications", _cfg.Notifications, o(), function(v)
		_cfg.Notifications = v
	end)
	createToggle(s, "UI Sounds", _cfg.UISounds, o(), function(v)
		_cfg.UISounds = v
	end)
	createToggle(s, "Lock Menu Position", _cfg.LockPosition, o(), function(v)
		_cfg.LockPosition = v
	end)
	createButtonRow(s, "Reset Menu Position", _th.AccentLight, o(), function()
		TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {
			Position = UDim2.new(0, 16, 0, 16),
		}):Play()
	end)

	createButtonRow(s, "Collapse All Sections", _th.AccentLight, o(), function()
		for _, sec in pairs(sectionInfo) do
			sec.Set(false)
		end
	end)
	createButtonRow(s, "Expand All Sections", _th.AccentLight, o(), function()
		for _, sec in pairs(sectionInfo) do
			sec.Set(true)
		end
	end)

	s = createSection(settingsPage, "Keybinds", o())
	createKeybind(s, "Menu Toggle Key", "MenuKey", o(), false, function()
		footerHint.Text = "BETA v1  |  " .. bindName(_cfg.MenuKey) .. " to hide  |  drag the title to move"
	end)
	createKeybind(s, "Panic Key (disable all)", "PanicKey", o())
	createInfo(s, "Panic Key instantly turns every feature off. Wreath, Deadeye, Nostoping, Float, Freecam and Zoom keys are set on their own tabs. Esc / Backspace clears a key.", 66, o())

	s = createSection(settingsPage, "Keybind Overview", o())
	local overview = createInfo(s, "", 100, o())
	task.spawn(function()
		while overview.Parent do
			overview.Text = string.format(
				"Menu: %s     Panic: %s\nWreath: %s     Deadeye: %s     Hold: %s\nNostoping: %s     Float: %s     Zoom: %s\nFreecam: %s",
				bindName(_cfg.MenuKey), bindName(_cfg.PanicKey),
				bindName(_cfg.WreathKey), bindName(_cfg.DeadeyeKey), bindName(_cfg.DeadeyeHoldKey),
				bindName(_cfg.NostopingKey), bindName(_cfg.FloatKey), bindName(_cfg.ZoomKey),
				bindName(_cfg.FreecamKey)
			)
			task.wait(0.5)
		end
	end)

	s = createSection(settingsPage, "Session", o())
	createInfo(s, "Close Menu turns every feature off and removes the interface completely.", 46, o())

	createButtonRow(s, "Disable All Features", _th.AccentLight, o(), function()
		disableAllFeatures()
		toast("All features disabled", nil)
	end)

	createButtonRow(s, "Close Menu", _th.Danger, o(), function()
		disableAllFeatures()
		_cfg.JoinAlerts = false
		_cfg.ActiveList = false
		for other in pairs(_trk) do
			removeESP(other)
		end
		if hotkeyConn then
			hotkeyConn:Disconnect()
			hotkeyConn = nil
		end
		RunService:UnbindFromRenderStep("SentrixESP")
		RunService:UnbindFromRenderStep("SentrixCamera")
		gui:Destroy()
		_ovl:Destroy()
	end)
end

end)()

-- Search: filters every control on every tab by title
do
	local emptyLabel = makeLabel(panel, "No settings match your search", 13, _th.SubText)
	emptyLabel.AnchorPoint = Vector2.new(0.5, 0)
	emptyLabel.Position = UDim2.new(0.5, 0, 0, PAGE_Y + 70)
	emptyLabel.Size = UDim2.new(1, -40, 0, 22)
	emptyLabel.TextXAlignment = Enum.TextXAlignment.Center
	emptyLabel.Visible = false

	local function applySearch(raw)
		local q = string.lower(raw):match("^%s*(.-)%s*$")

		if q == "" then
			emptyLabel.Visible = false
			for body, sec in pairs(sectionInfo) do
				sec.Holder.Visible = true
				body.Visible = sec.Expanded
				for _, child in ipairs(body:GetChildren()) do
					if child:IsA("GuiObject") then
						child.Visible = true
					end
				end
			end
			for _, button in pairs(tabButtons) do
				button.TextTransparency = 0
			end
			return
		end

		local pageHits = {}
		for body, sec in pairs(sectionInfo) do
			local titleHit = string.find(sec.Title, q, 1, true) ~= nil
			local hits = 0
			for _, child in ipairs(body:GetChildren()) do
				if child:IsA("GuiObject") then
					local t = rowText[child]
					local match = titleHit or (t ~= nil and string.find(t, q, 1, true) ~= nil)
					child.Visible = match
					if match then
						hits += 1
					end
				end
			end
			sec.Holder.Visible = hits > 0
			body.Visible = hits > 0
			if hits > 0 then
				pageHits[sec.Page.Name] = true
			end
		end

		for name, button in pairs(tabButtons) do
			button.TextTransparency = pageHits[name] and 0 or 0.65
		end

		emptyLabel.Visible = next(pageHits) == nil

		-- jump to the first tab with results if the current one has none
		local currentHasHits = false
		for name, page in pairs(pages) do
			if page.Visible and pageHits[name] then
				currentHasHits = true
			end
		end
		if not currentHasHits then
			for _, name in ipairs(TABS) do
				if pageHits[name] then
					selectTab(name)
					break
				end
			end
		end
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		applySearch(searchBox.Text)
	end)
end

-- Active features list + tab dots (refreshed a few times per second)
do
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.25 then
			return
		end
		acc = 0

		activeList.Visible = _cfg.ActiveList
		local tabActive = {}
		local onCount = 0
		for _, f in ipairs(FEATURES) do
			local on = _cfg[f[2]] == true
			local pill = activePills[f[2]]
			if pill then
				pill.Visible = on
			end
			if on then
				tabActive[f[3]] = true
				onCount += 1
			end
		end
		for name, dot in pairs(tabDots) do
			dot.Visible = tabActive[name] == true
		end
		_th.SetActiveCount(onCount)
	end)
end

-- Live status text for the car tab
RunService.Heartbeat:Connect(function()
	local seat = getSeat()
	if seat then
		local model = seat:FindFirstAncestorOfClass("Model")
		carStatus.Text = "In vehicle: " .. (model and model.Name or seat.Name)
		carStatus.TextColor3 = _th.AccentLight
	else
		carStatus.Text = "Not in a vehicle"
		carStatus.TextColor3 = _th.SubText
	end
end)

selectTab("Home")

--------------------------------------------------------------------
-- PANEL BEHAVIOR (minimize, drag, hide key, hotkeys, FPS)
--------------------------------------------------------------------
local menuReady = false -- becomes true once the loader finishes
local panelShown = false

-- Smooth show / hide (fade + tiny scale)
local function setPanelShown(show)
	panelShown = show
	if show then
		panel.Visible = true
		TweenService:Create(scale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = _cfg.MenuScale,
		}):Play()
		TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { GroupTransparency = 0 }):Play()
	else
		TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
			Scale = _cfg.MenuScale * 0.95,
		}):Play()
		local fade = TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { GroupTransparency = 1 })
		fade.Completed:Connect(function()
			if not panelShown then
				panel.Visible = false
			end
		end)
		fade:Play()
	end
end

do
local minimized = false
minimizeButton.Activated:Connect(function()
	minimized = not minimized
	minimizeButton.Text = minimized and "+" or "-"
	uiClick(minimized and 0.9 or 1.1)
	TweenService:Create(panel, TweenInfo.new(0.32, Enum.EasingStyle.Quint), {
		Size = UDim2.fromOffset(PANEL_W, minimized and HEADER_H or fullHeight),
	}):Play()
end)

local dragging = false
local dragStart, startPos
header.InputBegan:Connect(function(input)
	if _cfg.LockPosition then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = panel.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		local x = startPos.X.Offset + delta.X
		local y = startPos.Y.Offset + delta.Y

		-- keep the panel from being dragged off screen
		local cam = workspace.CurrentCamera
		if cam then
			local vp = cam.ViewportSize
			local size = panel.AbsoluteSize
			x = math.clamp(x, -(size.X - 90), vp.X - 90)
			y = math.clamp(y, 0, vp.Y - 90)
		end

		panel.Position = UDim2.new(startPos.X.Scale, x, startPos.Y.Scale, y)
	end
end)

end

-- Toggle key hides / shows the panel (only after the loader is done)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and menuReady and not rebinding and bindMatches(input, _cfg.MenuKey) then
		setPanelShown(not panelShown)
	end
end)

-- Wreath / Deadeye / Nostoping / Float / Freecam hotkeys (remappable on their tabs).
-- Works whether the menu is shown or hidden, but not while typing or rebinding.
hotkeyConn = UserInputService.InputBegan:Connect(function(input, processed)
	if processed or rebinding or not menuReady then
		return
	end

	if bindMatches(input, _cfg.PanicKey) then
		disableAllFeatures()
		toast("All features disabled", nil)
	elseif bindMatches(input, _cfg.WreathKey) then
		_cfg.Enabled = not _cfg.Enabled
		if switchSetters.Enabled then
			switchSetters.Enabled(_cfg.Enabled)
		end
		toast("Wreath", _cfg.Enabled)
	elseif bindMatches(input, _cfg.DeadeyeKey) then
		_cfg.DeadeyeEnabled = not _cfg.DeadeyeEnabled
		if switchSetters.DeadeyeEnabled then
			switchSetters.DeadeyeEnabled(_cfg.DeadeyeEnabled)
		end
		toast("Deadeye", _cfg.DeadeyeEnabled)
	elseif bindMatches(input, _cfg.NostopingKey) then
		_cfg.Nostoping = not _cfg.Nostoping
		if not _cfg.Nostoping then
			restoreCollisions()
		end
		if switchSetters.Nostoping then
			switchSetters.Nostoping(_cfg.Nostoping)
		end
		toast("Nostoping", _cfg.Nostoping)
	elseif bindMatches(input, _cfg.FloatKey) then
		_cfg.FloatEnabled = not _cfg.FloatEnabled
		if switchSetters.FloatEnabled then
			switchSetters.FloatEnabled(_cfg.FloatEnabled)
		end
		toast("Float", _cfg.FloatEnabled)
	elseif bindMatches(input, _cfg.FreecamKey) then
		setFreecam(not freecam.Active)
		if switchSetters.Freecam then
			switchSetters.Freecam(freecam.Active)
		end
		toast("Freecam", freecam.Active)
	end
end)

-- FPS counter + rotating panel border glow
do
local fpsTime, fpsFrames = 0, 0
RunService.RenderStepped:Connect(function(dt)
	panelGrad.Rotation = (panelGrad.Rotation + dt * 30) % 360
	fpsTime += dt
	fpsFrames += 1
	if fpsTime >= 0.5 then
		local fps = math.floor(fpsFrames / fpsTime + 0.5)
		currentFPS = fps
		fpsLabel.Text = string.format("%d FPS", fps)
		fpsLabel.TextColor3 = fps >= 50 and _th.Good or fps >= 30 and _th.AccentLight or _th.Danger
		fpsTime, fpsFrames = 0, 0
	end
end)
end

-- Menu intro animation: fade + pop (called when the loader finishes)
local function startIntro()
	menuReady = true
	panel.GroupTransparency = 1
	scale.Scale = 0.9
	setPanelShown(true)
	task.delay(0.9, function()
		toast("Beta build: things may break", nil)
	end)
end

--------------------------------------------------------------------
-- CYBER LOADER
--   5s boot  ->  ENCRYPT button  ->  startup sequence  ->  menu
--------------------------------------------------------------------
local function startLoader()
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")

local SEGMENTS = 40
local GLYPHS = "ABCDEF0123456789#%&@$<>/|"

local loaderAlive = true
local connections = {}

local blur = Instance.new("BlurEffect")
blur.Size = 0
blur.Parent = Lighting

local loaderGui = Instance.new("ScreenGui")
loaderGui.Name = "SentrixLoader"
loaderGui.ResetOnSpawn = false
loaderGui.IgnoreGuiInset = true
loaderGui.DisplayOrder = 50
loaderGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
loaderGui.Parent = _pg

-- Full-screen backdrop (also swallows clicks so the game ignores them)
local backdrop = Instance.new("CanvasGroup")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = _th.BgBottom
backdrop.BorderSizePixel = 0
backdrop.Active = true
backdrop.GroupTransparency = 1
backdrop.Parent = loaderGui

local backdropGlow = Instance.new("Frame")
backdropGlow.Size = UDim2.fromScale(1, 1)
backdropGlow.BackgroundColor3 = Color3.new(1, 1, 1)
backdropGlow.BorderSizePixel = 0
backdropGlow.Parent = backdrop
do
	local g = gradient(backdropGlow, _th.BgTop, _th.BgBottom, 90)
	g.Transparency = NumberSequence.new(0.2)
end

addGrid(backdrop, 32, 18, 0.93)

-- Scanline sweeping down the screen
local scan = Instance.new("Frame")
scan.AnchorPoint = Vector2.new(0, 0.5)
scan.Position = UDim2.new(0, 0, -0.05, 0)
scan.Size = UDim2.new(1, 0, 0, 3)
scan.BackgroundColor3 = _th.Cyan
scan.BackgroundTransparency = 0.75
scan.BorderSizePixel = 0
scan.Parent = backdrop
do
	local g = Instance.new("UIGradient")
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = scan
end
TweenService:Create(scan, TweenInfo.new(3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
	Position = UDim2.new(0, 0, 1.05, 0),
}):Play()

-- Main card ---------------------------------------------------------
local card = Instance.new("CanvasGroup")
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.new(0.5, 0, 0.5, 24)
card.Size = UDim2.fromOffset(520, 340)
card.BackgroundColor3 = _th.Bg
card.BackgroundTransparency = 0.05
card.BorderSizePixel = 0
card.GroupTransparency = 1
card.Parent = loaderGui
corner(card, 14)
local cardStroke = outline(card, Color3.new(1, 1, 1), 0, 1.5)
local cardStrokeGrad = gradient(cardStroke, _th.Cyan, _th.Border, 45)
addGrid(card, 14, 10, 0.95)
addBrackets(card, 14, 2, _th.Cyan, 5)

do -- scale down on small screens
	local cam = workspace.CurrentCamera
	local vx = cam and cam.ViewportSize.X or 1280
	local s = Instance.new("UIScale")
	s.Scale = math.clamp(vx / 600, 0.55, 1)
	s.Parent = card
end

-- Header strip
local led = Instance.new("Frame")
led.Position = UDim2.fromOffset(18, 12)
led.Size = UDim2.fromOffset(8, 8)
led.BackgroundColor3 = _th.Cyan
led.BorderSizePixel = 0
led.Parent = card
corner(led, 4)
TweenService:Create(led, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
	BackgroundTransparency = 0.7,
}):Play()

local headerText = makeLabel(card, "SENTRIX // SECURE LOADER", 11, _th.SubText, Enum.Font.Code)
headerText.Position = UDim2.fromOffset(34, 6)
headerText.Size = UDim2.fromOffset(260, 20)

local hexLabel = makeLabel(card, "0x000000", 11, _th.Border, Enum.Font.Code)
hexLabel.TextXAlignment = Enum.TextXAlignment.Right
hexLabel.AnchorPoint = Vector2.new(1, 0)
hexLabel.Position = UDim2.new(1, -20, 0, 6)
hexLabel.Size = UDim2.fromOffset(120, 20)

local headerLine2 = Instance.new("Frame")
headerLine2.Position = UDim2.fromOffset(0, 32)
headerLine2.Size = UDim2.new(1, 0, 0, 1)
headerLine2.BackgroundColor3 = _th.Border
headerLine2.BackgroundTransparency = 0.3
headerLine2.BorderSizePixel = 0
headerLine2.Parent = card

-- Spinning rings + logo
local ringHolder = Instance.new("Frame")
ringHolder.Position = UDim2.fromOffset(28, 52)
ringHolder.Size = UDim2.fromOffset(96, 96)
ringHolder.BackgroundTransparency = 1
ringHolder.Parent = card

local function makeRing(size, thickness, rot)
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromOffset(size, size)
	ring.BackgroundTransparency = 1
	ring.Parent = ringHolder
	corner(ring, 1000)

	outline(ring, _th.Border, 0.5, 1)

	local arc = Instance.new("Frame")
	arc.Size = UDim2.fromScale(1, 1)
	arc.BackgroundTransparency = 1
	arc.Parent = ring
	corner(arc, 1000)
	local arcStroke = outline(arc, Color3.new(1, 1, 1), 0, thickness)
	local g = gradient(arcStroke, _th.Cyan, _th.Accent, 0)
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.4, 0),
		NumberSequenceKeypoint.new(0.41, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Rotation = rot
	return g
end

local outerArc = makeRing(92, 3, 0)
local innerArc = makeRing(68, 2, 180)

local loaderLetter = makeLabel(ringHolder, "S", 30, _th.Cyan, Enum.Font.GothamBlack)
loaderLetter.TextXAlignment = Enum.TextXAlignment.Center
loaderLetter.Size = UDim2.fromScale(1, 1)

table.insert(connections, RunService.RenderStepped:Connect(function(dt)
	outerArc.Rotation = (outerArc.Rotation + dt * 220) % 360
	innerArc.Rotation = (innerArc.Rotation - dt * 140) % 360
	cardStrokeGrad.Rotation = (cardStrokeGrad.Rotation + dt * 30) % 360
end))

-- Title with glitch ghosts
local function makeTitle(color, z, x)
	local l = makeLabel(card, "SENTRIX", 40, color, Enum.Font.GothamBlack)
	l.Position = UDim2.fromOffset(x, 52)
	l.Size = UDim2.fromOffset(360, 44)
	l.TextTruncate = Enum.TextTruncate.None
	l.ZIndex = z
	return l
end
local ghostA = makeTitle(_th.Cyan, 1, 140)
local ghostB = makeTitle(_th.Accent, 1, 140)
ghostA.Visible, ghostB.Visible = false, false
local titleMain = makeTitle(_th.Text, 2, 140)
local titleLabels = { titleMain, ghostA, ghostB }

local statusLabel = makeLabel(card, "BOOTING", 13, _th.Cyan, Enum.Font.Code)
statusLabel.Position = UDim2.fromOffset(142, 102)
statusLabel.Size = UDim2.fromOffset(340, 18)

local buildLabel = makeLabel(card, "v1.0 beta  //  client runtime", 11, _th.SubText, Enum.Font.Code)
buildLabel.Position = UDim2.fromOffset(142, 122)
buildLabel.Size = UDim2.fromOffset(340, 16)

local betaTag = accentFill(card, 0)
betaTag.Position = UDim2.fromOffset(368, 66)
betaTag.Size = UDim2.fromOffset(76, 28)
corner(betaTag, 14)
local betaText = makeLabel(betaTag, "BETA", 15, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
betaText.TextXAlignment = Enum.TextXAlignment.Center
betaText.Size = UDim2.fromScale(1, 1)

local function setStatus(text, color)
	statusLabel.Text = text
	statusLabel.TextColor3 = color
	led.BackgroundColor3 = color
end

-- Boot log terminal
local logBox = Instance.new("Frame")
logBox.Position = UDim2.fromOffset(24, 160)
logBox.Size = UDim2.new(1, -48, 0, 78)
logBox.BackgroundColor3 = _th.Inset
logBox.BackgroundTransparency = 0.1
logBox.BorderSizePixel = 0
logBox.Parent = card
corner(logBox, 6)
outline(logBox, _th.Border, 0.5)

local logLabel = makeLabel(logBox, "", 11, _th.SubText, Enum.Font.Code)
logLabel.RichText = true
logLabel.TextWrapped = true
logLabel.TextTruncate = Enum.TextTruncate.None
logLabel.TextYAlignment = Enum.TextYAlignment.Top
logLabel.Position = UDim2.fromOffset(10, 8)
logLabel.Size = UDim2.new(1, -20, 1, -16)

local logLines = {}
local function pushLog(tag, color, msg)
	table.insert(logLines, string.format('<font color="#%s">%s</font>  %s', color, tag, msg))
	if #logLines > 4 then
		table.remove(logLines, 1)
	end
	logLabel.Text = table.concat(logLines, "\n")
end

-- Progress readout + segmented bar
local progLabel = makeLabel(card, "PROGRESS", 10, _th.SubText, Enum.Font.Code)
progLabel.Position = UDim2.fromOffset(24, 248)
progLabel.Size = UDim2.fromOffset(120, 16)

local percentLabel = makeLabel(card, "000%", 11, _th.Cyan, Enum.Font.Code)
percentLabel.TextXAlignment = Enum.TextXAlignment.Right
percentLabel.AnchorPoint = Vector2.new(1, 0)
percentLabel.Position = UDim2.new(1, -24, 0, 248)
percentLabel.Size = UDim2.fromOffset(80, 16)

local segHolder = Instance.new("Frame")
segHolder.Position = UDim2.fromOffset(24, 268)
segHolder.Size = UDim2.new(1, -48, 0, 10)
segHolder.BackgroundTransparency = 1
segHolder.Parent = card

local segments = {}
for i = 1, SEGMENTS do
	local seg = Instance.new("Frame")
	seg.Position = UDim2.new((i - 1) / SEGMENTS, 0, 0, 0)
	seg.Size = UDim2.new(1 / SEGMENTS, -2, 1, 0)
	seg.BackgroundColor3 = _th.Track
	seg.BackgroundTransparency = 0.35
	seg.BorderSizePixel = 0
	seg.Parent = segHolder
	segments[i] = seg
end

-- Encrypt button (hidden until the first load is done)
local encryptButton = Instance.new("TextButton")
encryptButton.AnchorPoint = Vector2.new(0.5, 0)
encryptButton.Position = UDim2.new(0.5, 0, 0, 292)
encryptButton.Size = UDim2.fromOffset(220, 34)
encryptButton.BackgroundColor3 = _th.Accent
encryptButton.BackgroundTransparency = 1
encryptButton.BorderSizePixel = 0
encryptButton.AutoButtonColor = false
encryptButton.Font = Enum.Font.GothamBold
encryptButton.TextSize = 14
encryptButton.TextColor3 = _th.Cyan
encryptButton.Text = "ENCRYPT"
encryptButton.TextTransparency = 1
encryptButton.Visible = false
encryptButton.Parent = card
corner(encryptButton, 8)
local btnStroke = outline(encryptButton, _th.Cyan, 1, 1.5)

encryptButton.MouseEnter:Connect(function()
	TweenService:Create(encryptButton, TweenInfo.new(0.12), {
		BackgroundTransparency = 0.45,
		TextColor3 = Color3.new(1, 1, 1),
	}):Play()
end)
encryptButton.MouseLeave:Connect(function()
	TweenService:Create(encryptButton, TweenInfo.new(0.12), {
		BackgroundTransparency = 0.78,
		TextColor3 = _th.Cyan,
	}):Play()
end)

-- Screen flash used on transitions
local flash = Instance.new("Frame")
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = _th.Cyan
flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0
flash.ZIndex = 20
flash.Parent = loaderGui

-- Helpers -----------------------------------------------------------
-- Text "decodes" from random characters into finalText, left to right
local function scramble(labels, finalText, duration)
	local startTime = os.clock()
	while true do
		local alpha = math.clamp((os.clock() - startTime) / duration, 0, 1)
		local resolved = math.floor(alpha * #finalText)
		local out = finalText:sub(1, resolved)
		for _ = resolved + 1, #finalText do
			local r = math.random(1, #GLYPHS)
			out ..= GLYPHS:sub(r, r)
		end
		for _, l in ipairs(labels) do
			l.Text = out
		end
		if alpha >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end
	for _, l in ipairs(labels) do
		l.Text = finalText
	end
end

-- Fills the segmented bar over `duration` seconds and fires log entries
-- entries = { {at, tag, colorHex, message}, ... } sorted by `at`
local function runBar(duration, entries)
	for _, seg in ipairs(segments) do
		seg.BackgroundColor3 = _th.Track
		seg.BackgroundTransparency = 0.35
	end
	local fired, lit, elapsed = 0, 0, 0
	while elapsed < duration do
		elapsed += RunService.RenderStepped:Wait()
		local t = math.clamp(elapsed / duration, 0, 1)
		-- slightly uneven pacing so it feels like real work
		local shown = t * 0.5 + (t * t * (3 - 2 * t)) * 0.5

		local count = math.floor(shown * SEGMENTS)
		for i = lit + 1, count do
			segments[i].BackgroundColor3 = _th.Accent:Lerp(_th.Cyan, i / SEGMENTS)
			segments[i].BackgroundTransparency = 0
		end
		lit = math.max(lit, count)

		percentLabel.Text = string.format("%03d%%", math.floor(shown * 100))
		while fired < #entries and entries[fired + 1][1] <= t do
			fired += 1
			local e = entries[fired]
			pushLog(e[2], e[3], e[4])
		end
	end
	for i = lit + 1, SEGMENTS do
		segments[i].BackgroundColor3 = _th.Cyan
		segments[i].BackgroundTransparency = 0
	end
	percentLabel.Text = "100%"
end

local STAGE1 = {
	{ 0.00, "[ .. ]", "FF9A3C", "starting runtime" },
	{ 0.18, "[ OK ]", "50EBAA", "interface.core" },
	{ 0.38, "[ OK ]", "50EBAA", "input.handlers" },
	{ 0.58, "[ OK ]", "50EBAA", "render.overlay" },
	{ 0.78, "[ OK ]", "50EBAA", "settings.store" },
	{ 0.95, "[ OK ]", "50EBAA", "all modules loaded" },
}

-- Background loops: random hex readout + title glitch
task.spawn(function()
	while loaderAlive do
		hexLabel.Text = string.format("0x%06X", math.random(0, 0xFFFFFF))
		task.wait(0.08)
	end
end)

task.spawn(function()
	while loaderAlive do
		task.wait(math.random(15, 35) / 10)
		if not loaderAlive then
			break
		end
		for _ = 1, 3 do
			ghostA.Position = UDim2.fromOffset(140 + math.random(-6, -2), 52 + math.random(-2, 2))
			ghostB.Position = UDim2.fromOffset(140 + math.random(2, 6), 52 + math.random(-2, 2))
			titleMain.Position = UDim2.fromOffset(140 + math.random(-1, 1), 52)
			ghostA.Visible, ghostB.Visible = true, true
			task.wait(0.04)
		end
		ghostA.Visible, ghostB.Visible = false, false
		titleMain.Position = UDim2.fromOffset(140, 52)
	end
end)

--------------------------------------------------------------------
-- STARTUP SEQUENCE (plays after ENCRYPT is pressed)
--   green static -> fake terminal log -> glitch skull + SENTRIX
--   The startup audio plays for the whole sequence.
--   Press SPACE to skip.
--------------------------------------------------------------------
-- Pixel skull: '#' = bone. Drawn as rows of rectangles with a grid on top.
local SKULL = {
	"............#########............",
	"..........#############..........",
	"........#################........",
	"......#####################......",
	".....#######################.....",
	"....#########################....",
	"...###########################...",
	"...###########################...",
	"..#############################..",
	"..#############################..",
	".###############################.",
	".###############################.",
	".###############################.",
	"#################################",
	"#################################",
	"#################################",
	"#################################",
	"#################################",
	"#####......###########......#####",
	"####.........#######.........####",
	"####.........#######.........####",
	"#####........#######........#####",
	"######.......#######.......######",
	"#######.....#########.....#######",
	".###############################.",
	".###############.###############.",
	".##############...##############.",
	".##############...##############.",
	"..#############################..",
	"..#############################..",
	"...###########################...",
	"...###########################...",
	"....#########################....",
	"....##.....................##....",
	".....###.###.###.###.###.###.....",
	".....###.###.###.###.###.###.....",
	".....###.###.###.###.###.###.....",
	".....###.###.###.###.###.###.....",
	".....###.###.###.###.###.###.....",
	".....###.###.###.###.###.###.....",
	"......#####################......",
	"........#################........",
}

local GLITCH_COLORS = {
	Color3.fromRGB(60, 255, 60),
	Color3.fromRGB(255, 0, 255),
	Color3.fromRGB(0, 60, 255),
	Color3.fromRGB(255, 230, 0),
	Color3.fromRGB(255, 30, 30),
	Color3.fromRGB(0, 255, 255),
}

local LOG_STATIC = {
	"systemd[1]: Found device /dev/disk/by-id/dm-name-vg-lv_swap.",
	"systemd[1]: Activated swap /dev/disk/by-id/dm-name-vg-lv_swap.",
	"systemd[1]: Found device /dev/vg/lv_swap.",
	"systemd[1]: Activated swap /dev/vg/lv_swap.",
	"systemd[1]: Activated swap /dev/dm-1.",
	"systemd[1]: Found device /dev/mapper/vg-lv_swap.",
	"systemd[1]: Reloading.",
	"systemd[1]: Started ACPI event daemon.",
	"systemd[1]: Listening on ACPID Listen Socket.",
	"systemd[1]: Mounted /.",
	"sentrix[1]: Injecting session key...",
	"sentrix[1]: Handshake accepted.",
}

local function randHex(n)
	local t = table.create(n)
	for i = 1, n do
		t[i] = string.format("%x", math.random(0, 15))
	end
	return table.concat(t)
end

local function makeLogLine()
	local r = math.random(1, 10)
	if r <= 2 then
		return string.format(
			"systemd[1]: Found device /dev/disk/by-uuid/%s-%s-%s-%s.",
			randHex(8), randHex(4), randHex(4), randHex(12)
		)
	elseif r == 3 then
		return string.format(
			"kernel: [%5d.%06d] sentrix: block %s verified",
			math.random(1, 9999), math.random(0, 999999), randHex(6)
		)
	end
	return LOG_STATIC[math.random(1, #LOG_STATIC)]
end

local skipStartup = false

local function playStartup()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	skipStartup = false

	local skipConn = UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Space then
			skipStartup = true
		end
	end)

	-- Startup audio (preloads, then plays from the start of the static phase)
	local startupSound = nil
	if STARTUP_SOUND_ID ~= "" then
		startupSound = Instance.new("Sound")
		startupSound.Name = "SentrixStartup"
		startupSound.SoundId = STARTUP_SOUND_ID
		startupSound.Volume = 1
		startupSound.Parent = SoundService
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync({ startupSound })
			end)
		end)
	else
		warn("[Sentrix] STARTUP_SOUND_ID is empty. Upload sentrix_startup_audio_full.mp3 and paste its id at the top of the script.")
	end

	local root = Instance.new("Frame")
	root.Name = "Startup"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = Color3.new(0, 0, 0)
	root.BorderSizePixel = 0
	root.ZIndex = 10
	root.Active = true
	root.ClipsDescendants = true
	root.Parent = loaderGui

	local caption = makeLabel(root, "SENTRIX // HACKING ALERT", 16, Color3.new(1, 1, 1), Enum.Font.GothamBold)
	caption.Position = UDim2.fromOffset(14, 10)
	caption.Size = UDim2.fromOffset(420, 22)
	caption.ZIndex = 30

	local skipHint = makeLabel(root, "SPACE to skip", 11, _th.SubText, Enum.Font.Code)
	skipHint.AnchorPoint = Vector2.new(1, 1)
	skipHint.TextXAlignment = Enum.TextXAlignment.Right
	skipHint.Position = UDim2.new(1, -14, 1, -10)
	skipHint.Size = UDim2.fromOffset(160, 16)
	skipHint.ZIndex = 30

	-- Start the audio with the static phase (wait up to 3s for it to load)
	if startupSound then
		local waited = os.clock()
		while not startupSound.IsLoaded and os.clock() - waited < 3 do
			task.wait()
		end
		if not skipStartup then
			startupSound:Play()
		end
	end

	----------------------------------------------------------------
	-- PHASE A: green static
	----------------------------------------------------------------
	local bars = {}
	for i = 1, 36 do
		local b = Instance.new("Frame")
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Color3.fromRGB(0, 255, 70)
		b.ZIndex = 11
		b.Parent = root
		bars[i] = b
	end

	local t0 = os.clock()
	while os.clock() - t0 < STARTUP_TIMES.Static and not skipStartup do
		for _, b in ipairs(bars) do
			local w = math.random(25, 100) / 100
			b.Position = UDim2.fromScale(math.random() * (1 - w), math.random())
			b.Size = UDim2.new(w, 0, 0, math.random(2, 26))
			b.BackgroundColor3 = Color3.fromRGB(0, math.random(70, 255), math.random(0, 60))
			b.BackgroundTransparency = math.random(30, 90) / 100
		end
		task.wait(0.05)
	end
	for _, b in ipairs(bars) do
		b:Destroy()
	end

	----------------------------------------------------------------
	-- PHASE B: scrolling terminal log
	----------------------------------------------------------------
	local maxLines = math.clamp(math.floor(vp.Y / 17), 10, 80)
	local termLabel = Instance.new("TextLabel")
	termLabel.BackgroundTransparency = 1
	termLabel.Position = UDim2.fromOffset(12, 8)
	termLabel.Size = UDim2.new(1, -24, 1, -16)
	termLabel.Font = Enum.Font.Code
	termLabel.TextSize = 14
	termLabel.TextColor3 = Color3.fromRGB(70, 235, 110)
	termLabel.TextXAlignment = Enum.TextXAlignment.Left
	termLabel.TextYAlignment = Enum.TextYAlignment.Bottom
	termLabel.TextWrapped = false
	termLabel.RichText = true
	termLabel.ZIndex = 12
	termLabel.Parent = root

	local lines = {}
	local announced = {}
	t0 = os.clock()
	while os.clock() - t0 < STARTUP_TIMES.Log and not skipStartup do
		local p = (os.clock() - t0) / STARTUP_TIMES.Log
		for _ = 1, 1 + math.floor(p * 3) do -- speeds up over time
			table.insert(lines, makeLogLine())
		end
		if p > 0.45 and not announced[1] then
			announced[1] = true
			table.insert(lines, '<font color="#FFFFFF">sentrix[1]: INJECTING PAYLOAD</font>')
		end
		if p > 0.8 and not announced[2] then
			announced[2] = true
			table.insert(lines, '<font color="#FFFFFF">sentrix[1]: SYSTEM COMPROMISED</font>')
		end
		while #lines > maxLines do
			table.remove(lines, 1)
		end
		termLabel.Text = table.concat(lines, "\n")
		task.wait(0.04)
	end
	termLabel:Destroy()

	----------------------------------------------------------------
	-- PHASE C: glitching pixel skull + SENTRIX
	----------------------------------------------------------------
	local cols, rowsN = #SKULL[1], #SKULL
	local cell = math.max(4, math.floor(vp.Y * 0.55 / rowsN))
	local sw, sh = cols * cell, rowsN * cell

	local skull = Instance.new("Frame")
	skull.AnchorPoint = Vector2.new(0.5, 0.5)
	skull.Position = UDim2.new(0.5, 0, 0.45, 0)
	skull.Size = UDim2.fromOffset(sw, sh)
	skull.BackgroundTransparency = 1
	skull.BorderSizePixel = 0
	skull.ZIndex = 13
	skull.Parent = root

	local rowHolders = {}
	for r, row in ipairs(SKULL) do
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.Position = UDim2.fromOffset(0, (r - 1) * cell)
		holder.Size = UDim2.fromOffset(sw, cell)
		holder.Parent = skull
		rowHolders[r] = holder

		local c = 1
		while c <= #row do
			if row:sub(c, c) == "#" then
				local start = c
				while c <= #row and row:sub(c, c) == "#" do
					c += 1
				end
				local run = Instance.new("Frame")
				run.BackgroundColor3 = Color3.fromRGB(236, 236, 236)
				run.BorderSizePixel = 0
				run.Position = UDim2.fromOffset((start - 1) * cell, 0)
				run.Size = UDim2.fromOffset((c - start) * cell, cell)
				run.Parent = holder
			else
				c += 1
			end
		end
	end
	addGrid(skull, cols, rowsN, 0.55, Color3.new(0, 0, 0)) -- the pixel grid look

	local glitchLayer = Instance.new("Frame")
	glitchLayer.BackgroundTransparency = 1
	glitchLayer.BorderSizePixel = 0
	glitchLayer.Size = UDim2.fromScale(1, 1)
	glitchLayer.Parent = skull

	local function makeBig(color, dx)
		local l = Instance.new("TextLabel")
		l.AnchorPoint = Vector2.new(0.5, 0)
		l.Position = UDim2.new(0.5, dx, 0.45, sh / 2 + 14)
		l.Size = UDim2.fromOffset(600, 56)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBlack
		l.TextSize = 48
		l.Text = "SENTRIX"
		l.TextColor3 = color
		l.ZIndex = 14
		l.Parent = root
		return l
	end
	local bigA = makeBig(_th.Cyan, -3)
	local bigB = makeBig(_th.Accent, 3)
	bigA.Visible, bigB.Visible = false, false
	local bigMain = makeBig(Color3.new(1, 1, 1), 0)
	bigMain.ZIndex = 15

	local sub = makeLabel(root, "SYSTEM BREACHED  //  SENTRIX ONLINE  //  BETA", 14, _th.Cyan, Enum.Font.Code)
	sub.TextXAlignment = Enum.TextXAlignment.Center
	sub.AnchorPoint = Vector2.new(0.5, 0)
	sub.Position = UDim2.new(0.5, 0, 0.45, sh / 2 + 72)
	sub.Size = UDim2.fromOffset(600, 20)
	sub.ZIndex = 15

	t0 = os.clock()
	while os.clock() - t0 < STARTUP_TIMES.Skull and not skipStartup do
		local elapsed = os.clock() - t0

		-- flickers in for the first 0.4s
		local visible = elapsed > 0.4 or math.random() > 0.5
		skull.Visible = visible
		bigMain.Visible = visible
		sub.Visible = visible

		-- random colored glitch blocks
		glitchLayer:ClearAllChildren()
		for _ = 1, math.random(4, 9) do
			local blk = Instance.new("Frame")
			blk.BackgroundColor3 = GLITCH_COLORS[math.random(1, #GLITCH_COLORS)]
			blk.BorderSizePixel = 0
			blk.Position = UDim2.fromOffset(math.random(0, cols - 1) * cell, math.random(0, rowsN - 1) * cell)
			blk.Size = UDim2.fromOffset(math.random(1, 6) * cell, math.random(1, 3) * cell)
			blk.Parent = glitchLayer
		end

		-- horizontal row tearing
		for r, holder in ipairs(rowHolders) do
			holder.Position = UDim2.fromOffset(0, (r - 1) * cell)
		end
		for _ = 1, math.random(0, 3) do
			local r = math.random(1, rowsN)
			rowHolders[r].Position = UDim2.fromOffset(math.random(-3, 3) * cell, (r - 1) * cell)
		end

		-- title ghosts + tiny shake
		local g = math.random() < 0.3
		bigA.Visible, bigB.Visible = g and visible, g and visible
		skull.Position = UDim2.new(0.5, math.random(-2, 2), 0.45, math.random(-2, 2))

		task.wait(0.06)
	end

	----------------------------------------------------------------
	-- Cleanup + flash
	----------------------------------------------------------------
	skipConn:Disconnect()
	if startupSound then
		-- fades out if you skipped; if it already finished this is harmless
		TweenService:Create(startupSound, TweenInfo.new(0.4), { Volume = 0 }):Play()
		task.delay(0.5, function()
			startupSound:Destroy()
		end)
	end
	TweenService:Create(flash, TweenInfo.new(0.1), { BackgroundTransparency = 0.5 }):Play()
	task.wait(0.1)
	root:Destroy()
	TweenService:Create(flash, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
end

--------------------------------------------------------------------
-- THE SEQUENCE
--------------------------------------------------------------------
local function runLoader()
	TweenService:Create(blur, TweenInfo.new(0.6), { Size = 20 }):Play()
	TweenService:Create(backdrop, TweenInfo.new(0.4), { GroupTransparency = 0.04 }):Play()
	TweenService:Create(card, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		GroupTransparency = 0,
		Position = UDim2.fromScale(0.5, 0.5),
	}):Play()

	-- Stage 1: boot
	setStatus("BOOTING", _th.Cyan)
	scramble(titleLabels, "SENTRIX", 0.7)
	runBar(BOOT_TIME, STAGE1)

	-- Ready: wait for the player to press Encrypt
	setStatus("AWAITING AUTHORIZATION", _th.Good)
	pushLog("[ OK ]", "50EBAA", "ready - press encrypt to continue")
	encryptButton.Visible = true
	TweenService:Create(encryptButton, TweenInfo.new(0.3), {
		BackgroundTransparency = 0.78,
		TextTransparency = 0,
	}):Play()
	TweenService:Create(btnStroke, TweenInfo.new(0.3), { Transparency = 0.2 }):Play()
	TweenService:Create(btnStroke, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, 0.3), {
		Transparency = 0.75,
	}):Play()

	encryptButton.Activated:Wait()
	encryptButton.Visible = false

	-- Encrypt pressed: short scramble, then the startup sequence
	betaTag.Visible = false
	setStatus("ENCRYPTING SESSION", _th.Cyan)
	pushLog("[ ENC ]", "FF9A3C", "launching startup sequence")
	scramble(titleLabels, "ENCRYPTING", 0.6)

	TweenService:Create(card, TweenInfo.new(0.2), { GroupTransparency = 1 }):Play()
	TweenService:Create(backdrop, TweenInfo.new(0.2), { GroupTransparency = 0 }):Play()
	TweenService:Create(blur, TweenInfo.new(0.3), { Size = 0 }):Play()
	task.wait(0.25)

	if PLAY_STARTUP_SEQUENCE then
		playStartup()
	end

	-- Open the menu
	TweenService:Create(backdrop, TweenInfo.new(0.3), { GroupTransparency = 1 }):Play()
	task.wait(0.35)

	loaderAlive = false
	for _, c in ipairs(connections) do
		c:Disconnect()
	end
	loaderGui:Destroy()
	blur:Destroy()
	startIntro()
end

-- If anything in the loader errors, still open the menu
task.spawn(function()
	local ok, err = pcall(runLoader)
	if not ok then
		warn("[Sentrix] loader error: " .. tostring(err))
		loaderAlive = false
		for _, c in ipairs(connections) do
			c:Disconnect()
		end
		pcall(function() loaderGui:Destroy() end)
		pcall(function() blur:Destroy() end)
		startIntro()
	end
end)
end

startLoader()
