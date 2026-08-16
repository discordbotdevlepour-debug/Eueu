--[[
    ================================================================
    PRANK / TROLL "PvP Exploit Panel" — 100% VISUAL, NON-FUNCTIONAL
    ================================================================
    This script is a JOKE PROP for content creation only.

    EVERY toggle, slider, stat, log line, ESP box, FOV circle, and
    "target lock" indicator in this panel is FAKE UI DECORATION.

    - It does NOT read other players' positions for cheating.
    - It does NOT modify your character, camera, health, or movement.
    - It does NOT fire, hook, or interfere with any RemoteEvent/RemoteFunction.
    - It does NOT alter hitboxes, damage, or any gameplay mechanic.
    - It does NOT interact with any executor, exploit API, or bypass
      any anti-cheat/security system.
    - "ESP boxes" are just static/randomly-animated Frames drawn on
      the screen — they are not attached to real players.
    - "Aimbot/Triggerbot/Silent Aim/No Recoil/Auto Shoot" etc. only
      flip a boolean used to update label text and colors.

    Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
    Type the code 9807 on the lock screen to reveal the fake panel.
    ================================================================
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-------------------------------------------------
-- ROOT GUI
-------------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PrankPvPPanel"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Emergency error display: if anything below fails, this shows the
-- real error ON SCREEN (useful when testing a live game with no
-- access to Studio's Output window).
local function showFatalError(msg)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(0.9, 0, 0, 160)
	box.Position = UDim2.fromScale(0.05, 0.05)
	box.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
	box.ZIndex = 1000
	box.Parent = screenGui

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -20, 1, -20)
	lbl.Position = UDim2.fromOffset(10, 10)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.fromRGB(255, 120, 120)
	lbl.TextWrapped = true
	lbl.TextScaled = false
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextYAlignment = Enum.TextYAlignment.Top
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 16
	lbl.Text = "PANEL SCRIPT ERROR:\n" .. tostring(msg)
	lbl.ZIndex = 1001
	lbl.Parent = box
end

-------------------------------------------------
-- UTILITY
-------------------------------------------------
local function tween(obj, props, time, style, dir)
	local info = TweenInfo.new(time or 0.25, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = parent
	return c
end

local function stroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(0, 255, 200)
	s.Thickness = thickness or 1
	s.Transparency = 0.3
	s.Parent = parent
	return s
end

local function gradient(parent, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

local buildOk, buildErr = pcall(function()

-------------------------------------------------
-- BACKGROUND BLUR-ISH DIM (fake, just a transparent frame)
-------------------------------------------------
local dim = Instance.new("Frame")
dim.Name = "Dim"
dim.Size = UDim2.fromScale(1, 1)
dim.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
dim.BackgroundTransparency = 1
dim.ZIndex = 1
dim.Parent = screenGui

-------------------------------------------------
-- LOCK SCREEN
-------------------------------------------------
local lockScreen = Instance.new("Frame")
lockScreen.Name = "LockScreen"
lockScreen.AnchorPoint = Vector2.new(0.5, 0.5)
lockScreen.Position = UDim2.fromScale(0.5, 0.5)
lockScreen.Size = UDim2.fromOffset(340, 210)
lockScreen.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
lockScreen.ZIndex = 5
lockScreen.Parent = screenGui
corner(lockScreen, 12)
stroke(lockScreen, Color3.fromRGB(0, 255, 200), 1.5)

local lockGrad = gradient(lockScreen, Color3.fromRGB(15, 18, 24), Color3.fromRGB(5, 6, 9), 60)

local lockTitle = Instance.new("TextLabel")
lockTitle.BackgroundTransparency = 1
lockTitle.Size = UDim2.new(1, 0, 0, 40)
lockTitle.Position = UDim2.fromOffset(0, 14)
lockTitle.Font = Enum.Font.GothamBold
lockTitle.TextSize = 20
lockTitle.TextColor3 = Color3.fromRGB(0, 255, 200)
lockTitle.Text = "RESTRICTED ACCESS"
lockTitle.ZIndex = 6
lockTitle.Parent = lockScreen

local lockSub = Instance.new("TextLabel")
lockSub.BackgroundTransparency = 1
lockSub.Size = UDim2.new(1, 0, 0, 20)
lockSub.Position = UDim2.fromOffset(0, 48)
lockSub.Font = Enum.Font.Gotham
lockSub.TextSize = 13
lockSub.TextColor3 = Color3.fromRGB(150, 160, 170)
lockSub.Text = "Enter authorization code to continue"
lockSub.ZIndex = 6
lockSub.Parent = lockScreen

local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.fromOffset(220, 40)
codeBox.Position = UDim2.fromOffset(60, 90)
codeBox.BackgroundColor3 = Color3.fromRGB(20, 23, 28)
codeBox.TextColor3 = Color3.fromRGB(255, 255, 255)
codeBox.PlaceholderText = "••••"
codeBox.PlaceholderColor3 = Color3.fromRGB(90, 95, 100)
codeBox.Font = Enum.Font.Code
codeBox.TextSize = 22
codeBox.ClearTextOnFocus = false
codeBox.Text = ""
codeBox.ZIndex = 6
codeBox.Parent = lockScreen
corner(codeBox, 8)
local codeStroke = stroke(codeBox, Color3.fromRGB(0, 255, 200), 1)

local unlockBtn = Instance.new("TextButton")
unlockBtn.Size = UDim2.fromOffset(220, 36)
unlockBtn.Position = UDim2.fromOffset(60, 142)
unlockBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
unlockBtn.Text = "UNLOCK"
unlockBtn.Font = Enum.Font.GothamBold
unlockBtn.TextSize = 15
unlockBtn.TextColor3 = Color3.fromRGB(5, 6, 9)
unlockBtn.ZIndex = 6
unlockBtn.Parent = lockScreen
corner(unlockBtn, 8)

local errorLabel = Instance.new("TextLabel")
errorLabel.BackgroundTransparency = 1
errorLabel.Size = UDim2.new(1, 0, 0, 16)
errorLabel.Position = UDim2.fromOffset(0, 184)
errorLabel.Font = Enum.Font.Gotham
errorLabel.TextSize = 12
errorLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
errorLabel.Text = ""
errorLabel.ZIndex = 6
errorLabel.Parent = lockScreen

local SECRET_CODE = "9807"

-------------------------------------------------
-- MAIN PANEL (hidden until unlocked)
-------------------------------------------------
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(560, 380)
panel.BackgroundColor3 = Color3.fromRGB(8, 9, 12)
panel.Visible = false
panel.ZIndex = 2
panel.Parent = screenGui
corner(panel, 14)
stroke(panel, Color3.fromRGB(255, 0, 80), 1.5)
gradient(panel, Color3.fromRGB(14, 16, 20), Color3.fromRGB(4, 5, 7), 60)

-- Title bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 46)
titleBar.BackgroundTransparency = 1
titleBar.ZIndex = 3
titleBar.Parent = panel

local titleText = Instance.new("TextLabel")
titleText.BackgroundTransparency = 1
titleText.Size = UDim2.new(1, -20, 1, 0)
titleText.Position = UDim2.fromOffset(16, 0)
titleText.Font = Enum.Font.GothamBlack
titleText.TextSize = 20
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.TextColor3 = Color3.fromRGB(255, 0, 80)
titleText.Text = "⚡ NEXUS PvP EXPLOIT PANEL v3.7"
titleText.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(28, 28)
closeBtn.Position = UDim2.new(1, -38, 0, 9)
closeBtn.BackgroundColor3 = Color3.fromRGB(30, 32, 36)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.Parent = titleBar
corner(closeBtn, 6)

-- Status strip (fake "connected" indicator)
local statusStrip = Instance.new("Frame")
statusStrip.Size = UDim2.new(1, -32, 0, 22)
statusStrip.Position = UDim2.fromOffset(16, 44)
statusStrip.BackgroundTransparency = 1
statusStrip.ZIndex = 3
statusStrip.Parent = panel

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(8, 8)
dot.Position = UDim2.fromOffset(0, 7)
dot.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
dot.Parent = statusStrip
corner(dot, 4)

local statusText = Instance.new("TextLabel")
statusText.BackgroundTransparency = 1
statusText.Size = UDim2.fromOffset(400, 20)
statusText.Position = UDim2.fromOffset(14, 0)
statusText.Font = Enum.Font.Code
statusText.TextSize = 12
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextColor3 = Color3.fromRGB(0, 255, 100)
statusText.Text = "INJECTED • UNDETECTED • PING 12ms"
statusText.Parent = statusStrip

-------------------------------------------------
-- TOGGLE LIST (left side)
-------------------------------------------------
local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.fromOffset(300, 280)
listFrame.Position = UDim2.fromOffset(16, 76)
listFrame.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 4
listFrame.CanvasSize = UDim2.fromOffset(0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.ZIndex = 3
listFrame.Parent = panel
corner(listFrame, 10)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.Parent = listFrame

local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 8)
listPad.PaddingLeft = UDim.new(0, 8)
listPad.PaddingRight = UDim.new(0, 8)
listPad.Parent = listFrame

-------------------------------------------------
-- RIGHT SIDE: fake stats + fake log console
-------------------------------------------------
local rightFrame = Instance.new("Frame")
rightFrame.Size = UDim2.fromOffset(220, 280)
rightFrame.Position = UDim2.fromOffset(324, 76)
rightFrame.BackgroundTransparency = 1
rightFrame.ZIndex = 3
rightFrame.Parent = panel

-- Fake FOV circle preview box
local fovBox = Instance.new("Frame")
fovBox.Size = UDim2.fromOffset(220, 120)
fovBox.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
fovBox.Parent = rightFrame
corner(fovBox, 10)

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(70, 70)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = fovBox
corner(fovCircle, 999)
stroke(fovCircle, Color3.fromRGB(255, 0, 80), 2).Transparency = 0

local fovLabel = Instance.new("TextLabel")
fovLabel.BackgroundTransparency = 1
fovLabel.Size = UDim2.new(1, 0, 0, 16)
fovLabel.Position = UDim2.fromOffset(0, 4)
fovLabel.Font = Enum.Font.Code
fovLabel.TextSize = 11
fovLabel.TextColor3 = Color3.fromRGB(150, 160, 170)
fovLabel.Text = "FOV PREVIEW (cosmetic only)"
fovLabel.Parent = fovBox

-- Fake stats
local statsBox = Instance.new("Frame")
statsBox.Size = UDim2.fromOffset(220, 60)
statsBox.Position = UDim2.fromOffset(0, 128)
statsBox.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
statsBox.Parent = rightFrame
corner(statsBox, 10)

local targetsLabel = Instance.new("TextLabel")
targetsLabel.BackgroundTransparency = 1
targetsLabel.Size = UDim2.new(1, -16, 0, 20)
targetsLabel.Position = UDim2.fromOffset(8, 6)
targetsLabel.Font = Enum.Font.Code
targetsLabel.TextSize = 13
targetsLabel.TextXAlignment = Enum.TextXAlignment.Left
targetsLabel.TextColor3 = Color3.fromRGB(255, 0, 80)
targetsLabel.Text = "Targets Locked: 0"
targetsLabel.Parent = statsBox

local accLabel = Instance.new("TextLabel")
accLabel.BackgroundTransparency = 1
accLabel.Size = UDim2.new(1, -16, 0, 20)
accLabel.Position = UDim2.fromOffset(8, 28)
accLabel.Font = Enum.Font.Code
accLabel.TextSize = 13
accLabel.TextXAlignment = Enum.TextXAlignment.Left
accLabel.TextColor3 = Color3.fromRGB(0, 255, 200)
accLabel.Text = "Fake Accuracy: 0%"
accLabel.Parent = statsBox

-- Fake log console
local logBox = Instance.new("ScrollingFrame")
logBox.Size = UDim2.fromOffset(220, 90)
logBox.Position = UDim2.fromOffset(0, 194)
logBox.BackgroundColor3 = Color3.fromRGB(6, 7, 9)
logBox.BorderSizePixel = 0
logBox.ScrollBarThickness = 3
logBox.CanvasSize = UDim2.fromOffset(0, 0)
logBox.AutomaticCanvasSize = Enum.AutomaticSize.Y
logBox.Parent = rightFrame
corner(logBox, 8)

local logLayout = Instance.new("UIListLayout")
logLayout.Parent = logBox

local logPad = Instance.new("UIPadding")
logPad.PaddingTop = UDim.new(0, 4)
logPad.PaddingLeft = UDim.new(0, 6)
logPad.Parent = logBox

local function pushLog(text, color)
	local line = Instance.new("TextLabel")
	line.BackgroundTransparency = 1
	line.Size = UDim2.new(1, -10, 0, 14)
	line.Font = Enum.Font.Code
	line.TextSize = 11
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.TextColor3 = color or Color3.fromRGB(0, 255, 100)
	line.Text = "> " .. text
	line.Parent = logBox

	-- keep log short
	local children = logBox:GetChildren()
	local count = 0
	for _, c in ipairs(children) do
		if c:IsA("TextLabel") then
			count += 1
		end
	end
	if count > 40 then
		for _, c in ipairs(children) do
			if c:IsA("TextLabel") then
				c:Destroy()
				break
			end
		end
	end

	task.spawn(function()
		task.wait(0.05)
		logBox.CanvasPosition = Vector2.new(0, math.huge)
	end)
end

-------------------------------------------------
-- FAKE ESP BOX LAYER (purely decorative frames, not tied to real players)
-------------------------------------------------
local espLayer = Instance.new("Folder")
espLayer.Name = "FakeESPLayer"
espLayer.Parent = screenGui

local espBoxes = {}
local function makeFakeEspBox(i)
	local box = Instance.new("Frame")
	box.Name = "FakeESP_" .. i
	box.Size = UDim2.fromOffset(60, 90)
	box.Position = UDim2.fromOffset(math.random(150, 900), math.random(150, 600))
	box.BackgroundTransparency = 1
	box.Visible = false
	box.ZIndex = 3
	box.Parent = screenGui

	stroke(box, Color3.fromRGB(255, 0, 80), 2).Transparency = 0

	local nameTag = Instance.new("TextLabel")
	nameTag.BackgroundTransparency = 1
	nameTag.Size = UDim2.new(1, 0, 0, 14)
	nameTag.Position = UDim2.fromOffset(0, -16)
	nameTag.Font = Enum.Font.Code
	nameTag.TextSize = 11
	nameTag.TextColor3 = Color3.fromRGB(255, 0, 80)
	nameTag.Text = "FAKE_TARGET_" .. i .. " [100%]"
	nameTag.ZIndex = 3
	nameTag.Parent = box

	table.insert(espBoxes, box)
	return box
end

for i = 1, 4 do
	makeFakeEspBox(i)
end

-------------------------------------------------
-- FEATURE DEFINITIONS (ALL FAKE / VISUAL ONLY)
-------------------------------------------------
local features = {
	{ name = "Aimbot", desc = "Locks fake reticle to nearest prop" },
	{ name = "ESP", desc = "Draws fake boxes on screen" },
	{ name = "Silent Aim", desc = "Fake instant-lock indicator" },
	{ name = "Hitbox Expander", desc = "Fake hitbox size readout" },
	{ name = "Triggerbot", desc = "Fake auto-fire flash" },
	{ name = "FOV Circle", desc = "Shows cosmetic FOV ring" },
	{ name = "Speed Hack", desc = "Fake speed multiplier readout" },
	{ name = "Fly", desc = "Fake altitude readout" },
	{ name = "God Mode", desc = "Fake invincibility banner" },
	{ name = "Rage Mode", desc = "Fake aggressive stat spike" },
	{ name = "Player Scanner", desc = "Fake scanning animation" },
	{ name = "Auto Shoot", desc = "Fake fire-rate counter" },
	{ name = "No Recoil", desc = "Fake recoil-flatline graph" },
	{ name = "Infinite Ammo", desc = "Fake ammo counter locked at ∞" },
}

local state = {}
local scanConnection = nil
local lockedTargets = 0

local function setStat()
	targetsLabel.Text = "Targets Locked: " .. lockedTargets
	accLabel.Text = "Fake Accuracy: " .. (lockedTargets > 0 and math.min(99, 60 + lockedTargets * 8) or 0) .. "%"
end

local function toggleEspVisual(on)
	for _, box in ipairs(espBoxes) do
		box.Visible = on
	end
end

local function startScanAnimation()
	if scanConnection then return end
	pushLog("Player Scanner engaged (visual only)", Color3.fromRGB(0, 255, 200))
	scanConnection = RunService.RenderStepped:Connect(function()
		for _, box in ipairs(espBoxes) do
			if box.Visible then
				box.Position = box.Position -- static; could add subtle jitter
			end
		end
	end)
end

local function stopScanAnimation()
	if scanConnection then
		scanConnection:Disconnect()
		scanConnection = nil
	end
end

-------------------------------------------------
-- BUILD TOGGLE ROWS
-------------------------------------------------
local function createToggle(feature, index)
	state[feature.name] = false

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -16, 0, 46)
	row.LayoutOrder = index
	row.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
	row.Parent = listFrame
	corner(row, 8)

	local nameLbl = Instance.new("TextLabel")
	nameLbl.BackgroundTransparency = 1
	nameLbl.Size = UDim2.new(1, -80, 0, 18)
	nameLbl.Position = UDim2.fromOffset(10, 5)
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.TextSize = 13
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLbl.Text = feature.name
	nameLbl.Parent = row

	local descLbl = Instance.new("TextLabel")
	descLbl.BackgroundTransparency = 1
	descLbl.Size = UDim2.new(1, -80, 0, 14)
	descLbl.Position = UDim2.fromOffset(10, 23)
	descLbl.Font = Enum.Font.Gotham
	descLbl.TextSize = 10
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextColor3 = Color3.fromRGB(120, 128, 136)
	descLbl.Text = "OFF"
	descLbl.Parent = row

	local switchBg = Instance.new("Frame")
	switchBg.Size = UDim2.fromOffset(46, 24)
	switchBg.Position = UDim2.new(1, -58, 0.5, -12)
	switchBg.BackgroundColor3 = Color3.fromRGB(40, 42, 48)
	switchBg.Parent = row
	corner(switchBg, 12)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.Position = UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
	knob.Parent = switchBg
	corner(knob, 9)

	local clickBtn = Instance.new("TextButton")
	clickBtn.Size = UDim2.fromScale(1, 1)
	clickBtn.BackgroundTransparency = 1
	clickBtn.Text = ""
	clickBtn.Parent = row

	clickBtn.MouseButton1Click:Connect(function()
		local on = not state[feature.name]
		state[feature.name] = on

		if on then
			tween(switchBg, { BackgroundColor3 = Color3.fromRGB(0, 255, 150) }, 0.15)
			tween(knob, { Position = UDim2.fromOffset(25, 3) }, 0.15)
			descLbl.Text = "ACTIVE"
			tween(descLbl, { TextColor3 = Color3.fromRGB(0, 255, 150) }, 0.15)
			row.BackgroundColor3 = Color3.fromRGB(22, 26, 24)
			pushLog(feature.name .. " enabled (" .. feature.desc .. ")", Color3.fromRGB(0, 255, 150))

			if feature.name == "ESP" then
				toggleEspVisual(true)
			elseif feature.name == "Aimbot" or feature.name == "Silent Aim" or feature.name == "Triggerbot" then
				lockedTargets = math.min(4, lockedTargets + 1)
				setStat()
			elseif feature.name == "Player Scanner" then
				startScanAnimation()
			end
		else
			tween(switchBg, { BackgroundColor3 = Color3.fromRGB(40, 42, 48) }, 0.15)
			tween(knob, { Position = UDim2.fromOffset(3, 3) }, 0.15)
			descLbl.Text = "OFF"
			tween(descLbl, { TextColor3 = Color3.fromRGB(120, 128, 136) }, 0.15)
			row.BackgroundColor3 = Color3.fromRGB(18, 20, 25)
			pushLog(feature.name .. " disabled", Color3.fromRGB(255, 80, 80))

			if feature.name == "ESP" then
				toggleEspVisual(false)
			elseif feature.name == "Aimbot" or feature.name == "Silent Aim" or feature.name == "Triggerbot" then
				lockedTargets = math.max(0, lockedTargets - 1)
				setStat()
			elseif feature.name == "Player Scanner" then
				stopScanAnimation()
			end
		end
	end)
end

for i, f in ipairs(features) do
	createToggle(f, i)
end

-------------------------------------------------
-- LOCK / UNLOCK LOGIC
-------------------------------------------------
local function shakeWrong()
	local originalPos = lockScreen.Position
	tween(lockScreen, { Position = originalPos + UDim2.fromOffset(10, 0) }, 0.05)
	task.wait(0.05)
	tween(lockScreen, { Position = originalPos - UDim2.fromOffset(10, 0) }, 0.05)
	task.wait(0.05)
	tween(lockScreen, { Position = originalPos }, 0.05)
end

local function attemptUnlock()
	if codeBox.Text == SECRET_CODE then
		errorLabel.Text = ""
		tween(lockScreen, { BackgroundTransparency = 1 }, 0.3)
		for _, d in ipairs(lockScreen:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				tween(d, { TextTransparency = 1 }, 0.3)
			end
		end
		task.wait(0.3)
		lockScreen.Visible = false

		panel.Visible = true
		panel.Size = UDim2.fromOffset(0, 0)
		panel.BackgroundTransparency = 1
		tween(panel, { Size = UDim2.fromOffset(560, 380), BackgroundTransparency = 0 }, 0.3, Enum.EasingStyle.Quad)

		pushLog("Panel unlocked. Welcome.", Color3.fromRGB(0, 255, 200))
		pushLog("All modules loaded (cosmetic build)", Color3.fromRGB(150, 160, 170))
		setStat()
	else
		errorLabel.Text = "ACCESS DENIED — invalid code"
		task.spawn(shakeWrong)
	end
end

unlockBtn.MouseButton1Click:Connect(attemptUnlock)
codeBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		attemptUnlock()
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	tween(panel, { Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1 }, 0.25)
	task.wait(0.25)
	panel.Visible = false
	toggleEspVisual(false)
	stopScanAnimation()
end)

-- keep panel hidden at start
panel.Visible = false
lockScreen.Visible = true

end) -- end of pcall build wrapper

if not buildOk then
	showFatalError(buildErr)
end
