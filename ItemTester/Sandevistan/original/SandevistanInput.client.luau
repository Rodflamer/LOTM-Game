-- Sandevistan Input  (SI)  —  Key: E  (toggle)
-- E and U sandevistans can run simultaneously on different players.
-- Speed accelerates from SPRINT_SPEED_MIN → SPRINT_SPEED_MAX over the bar duration.
-- After-images fire to server so ALL clients (including Player B) see them.

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local CAS          = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local Lighting     = game:GetService("Lighting")
local Debris       = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player    = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid  = Character:WaitForChild("Humanoid")
local rootPart  = Character:WaitForChild("HumanoidRootPart")
local Camera    = workspace.CurrentCamera

local SandevistanRemotes = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Sandevistan")
local sprintStartRE      = SandevistanRemotes:WaitForChild("SprintStart")
local sprintStopRE       = SandevistanRemotes:WaitForChild("SprintStop")
local sprintStateRE      = SandevistanRemotes:WaitForChild("SprintState")
local afterImageSpawnRE  = SandevistanRemotes:WaitForChild("AfterImageSpawn")
local speedUpdateRE      = SandevistanRemotes:WaitForChild("SpeedUpdate")

local SIRemote = script["Sandevistan Time Slow"]

-- ── Globals ───────────────────────────────────────────────────
if _G.SandevistanActive == nil then _G.SandevistanActive = false end
if _G.SprintFrozen      == nil then _G.SprintFrozen      = false end
if _G.SlowRatio         == nil then _G.SlowRatio         = 1     end

-- ── Shared Lighting FX (singleton shared with SC) ─────────────
if not _G.SanCC then
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Enabled = false
    cc.Parent  = Lighting
    _G.SanCC   = cc
end
if not _G.SanBlur then
    local bl = Instance.new("BlurEffect")
    bl.Size   = 0
    bl.Parent = Lighting
    _G.SanBlur = bl
end
local colorCorrect = _G.SanCC
local motionBlur   = _G.SanBlur

-- Shared table tracking which sources are actively using the CC
if _G.SanCCUsers == nil then _G.SanCCUsers = {} end
local SanCCUsers = _G.SanCCUsers

local function setCC(key, props)
    SanCCUsers[key] = props
    if props then
        for k, v in pairs(props) do
            colorCorrect[k] = v
        end
        colorCorrect.Enabled = true
    else
        if next(SanCCUsers) == nil then
            TweenService:Create(colorCorrect, TweenInfo.new(0.4),
                { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1,1,1) }):Play()
            task.delay(0.45, function()
                if next(SanCCUsers) == nil then colorCorrect.Enabled = false end
            end)
        end
    end
end

-- ── Settings ──────────────────────────────────────────────────
local KEY            = Enum.KeyCode.E
local ACTION_NAME    = "SandevistanToggle_SI"

local FOV_DEFAULT   = 70
local FOV_ACTIVE    = 95
local FOV_FREEZE    = 60
local FOV_IN        = TweenInfo.new(0.12, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local FOV_OUT       = TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local SPRINT_SPEED_MIN = 50
local SPRINT_SPEED_MAX = 120
local BASE_SPEED       = 16
local SLOW_SPEED       = 1
local SLOW_RATIO       = SLOW_SPEED / BASE_SPEED
local MAX_DURATION     = 20
local COOLDOWN         = 5
local AFTERIMAGE_RATE  = 0.07

local GHOST_COLORS = {
    Color3.fromRGB(0, 255, 80),
    Color3.fromRGB(255, 30, 60),
    Color3.fromRGB(40, 80, 255),
    Color3.fromRGB(255, 200, 0),
    Color3.fromRGB(180, 0, 255),
}
local ghostColorIdx = 0

-- ── State ─────────────────────────────────────────────────────
local toggleEnabled    = false
local debounce         = false
local afterConn        = nil
local hlColorConn      = nil
local barConn          = nil
local timeRemaining    = MAX_DURATION
local sprintElapsed    = 0
local speedUpdateTimer = 0
local savedWalkSpeed   = BASE_SPEED

-- ── Highlight ─────────────────────────────────────────────────
local Highlight = Instance.new("Highlight")
Highlight.Enabled             = false
Highlight.OutlineTransparency = 0.6
Highlight.FillTransparency    = 0.75
Highlight.DepthMode           = Enum.HighlightDepthMode.Occluded

-- ── GUI ───────────────────────────────────────────────────────
local PlayerGui = Player:WaitForChild("PlayerGui")

local sanGui = Instance.new("ScreenGui")
sanGui.Name           = "SandevistanEGui"
sanGui.ResetOnSpawn   = false
sanGui.IgnoreGuiInset = true
sanGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sanGui.Parent         = PlayerGui

local vignetteFrame = Instance.new("Frame")
vignetteFrame.Size                   = UDim2.new(1, 0, 1, 0)
vignetteFrame.BackgroundTransparency = 1
vignetteFrame.BorderSizePixel        = 0
vignetteFrame.ZIndex                 = 8
vignetteFrame.Parent                 = sanGui
do
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,    Color3.fromRGB(0, 18, 5)),
        ColorSequenceKeypoint.new(0.38, Color3.fromRGB(0, 0, 0)),
        ColorSequenceKeypoint.new(0.62, Color3.fromRGB(0, 0, 0)),
        ColorSequenceKeypoint.new(1,    Color3.fromRGB(0, 18, 5)),
    })
    g.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,   0.25),
        NumberSequenceKeypoint.new(0.3, 1),
        NumberSequenceKeypoint.new(0.7, 1),
        NumberSequenceKeypoint.new(1,   0.25),
    })
    g.Rotation = 90
    g.Parent   = vignetteFrame
end

local freezeOverlay = Instance.new("Frame")
freezeOverlay.Size                   = UDim2.new(1, 0, 1, 0)
freezeOverlay.BackgroundColor3       = Color3.fromRGB(0, 180, 60)
freezeOverlay.BackgroundTransparency = 1
freezeOverlay.BorderSizePixel        = 0
freezeOverlay.ZIndex                 = 10
freezeOverlay.Parent                 = sanGui
do
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(0, 50, 15)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 200, 70)),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(0, 50, 15)),
    })
    g.Rotation = 45
    g.Parent   = freezeOverlay
end

-- ── SI Energy Bar ─────────────────────────────────────────────
local barContainer = Instance.new("Frame")
barContainer.Name                   = "SI_BarContainer"
barContainer.Size                   = UDim2.new(0, 260, 0, 22)
barContainer.Position               = UDim2.new(0.5, -130, 0, 14)
barContainer.BackgroundColor3       = Color3.fromRGB(10, 10, 10)
barContainer.BackgroundTransparency = 0.35
barContainer.BorderSizePixel        = 0
barContainer.ZIndex                 = 12
barContainer.Visible                = false   -- hidden until SI is selected
barContainer.Parent                 = sanGui
do Instance.new("UICorner", barContainer).CornerRadius = UDim.new(0, 6) end

local barBG = Instance.new("Frame")
barBG.Name                   = "SI_BarBG"
barBG.Size                   = UDim2.new(1, -6, 1, -6)
barBG.Position               = UDim2.new(0, 3, 0, 3)
barBG.BackgroundColor3       = Color3.fromRGB(20, 60, 20)
barBG.BackgroundTransparency = 0.4
barBG.BorderSizePixel        = 0
barBG.ZIndex                 = 13
barBG.Parent                 = barContainer
do Instance.new("UICorner", barBG).CornerRadius = UDim.new(0, 4) end

local barFill = Instance.new("Frame")
barFill.Name                   = "SI_BarFill"
barFill.Size                   = UDim2.new(1, 0, 1, 0)
barFill.Position               = UDim2.new(0, 0, 0, 0)
barFill.BackgroundColor3       = Color3.fromRGB(0, 220, 70)
barFill.BackgroundTransparency = 0
barFill.BorderSizePixel        = 0
barFill.ZIndex                 = 14
barFill.Parent                 = barBG
do Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 4) end

local barLabel = Instance.new("TextLabel")
barLabel.Name                   = "SI_Label"
barLabel.Size                   = UDim2.new(1, 0, 1, 0)
barLabel.Position               = UDim2.new(0, 0, 0, 0)
barLabel.BackgroundTransparency = 1
barLabel.Text                   = "E  SANDEVISTAN"
barLabel.TextColor3             = Color3.fromRGB(200, 255, 200)
barLabel.TextSize               = 11
barLabel.Font                   = Enum.Font.GothamBold
barLabel.TextXAlignment         = Enum.TextXAlignment.Center
barLabel.ZIndex                 = 15
barLabel.Parent                 = barContainer

local function updateBar()
    local frac = math.clamp(timeRemaining / MAX_DURATION, 0, 1)
    barFill.Size = UDim2.new(frac, 0, 1, 0)
    local r  = math.floor(255 * (1 - frac))
    local g2 = math.floor(220 * frac)
    barFill.BackgroundColor3 = Color3.fromRGB(r, g2, 40)
end
updateBar()

-- ── Bar visibility: only show when SI is selected ─────────────
RunService.Heartbeat:Connect(function()
    barContainer.Visible = (_G.SelectedItem == "SI")
    -- Force-stop if SI is active but player switched away from it
    if toggleEnabled and _G.SelectedItem ~= "SI" then
        disableSandevistan()
    end
end)

-- ── Accelerating speed ────────────────────────────────────────
local function getCurrentSprintSpeed()
    local t = math.clamp(sprintElapsed / MAX_DURATION, 0, 1)
    return SPRINT_SPEED_MIN + (SPRINT_SPEED_MAX - SPRINT_SPEED_MIN) * t
end

-- ── Chromatic flash ───────────────────────────────────────────
local function flashChromatic()
    local colors  = { Color3.fromRGB(255,0,0), Color3.fromRGB(0,255,80), Color3.fromRGB(0,80,255) }
    local offsets = { UDim2.new(0,-4,0,0), UDim2.new(0,0,0,0), UDim2.new(0,4,0,0) }
    for i = 1, 3 do
        local f = Instance.new("Frame")
        f.Size                   = UDim2.new(1,0,1,0)
        f.Position               = offsets[i]
        f.BackgroundColor3       = colors[i]
        f.BackgroundTransparency = 0.88
        f.BorderSizePixel        = 0
        f.ZIndex                 = 20
        f.Parent                 = sanGui
        TweenService:Create(f, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { BackgroundTransparency = 1 }):Play()
        Debris:AddItem(f, 0.3)
    end
end

-- ── After-image — fires to server so ALL players see it ───────
local function createAfterImage()
    if not Character or not Character.Parent then return end
    local vel = rootPart.AssemblyLinearVelocity
    if Vector3.new(vel.X, 0, vel.Z).Magnitude < 0.5 then return end

    ghostColorIdx = (ghostColorIdx + 1) % #GHOST_COLORS
    local col     = GHOST_COLORS[ghostColorIdx + 1]
    local baseHue = ghostColorIdx / #GHOST_COLORS

    local sendData = {}

    Character.Archivable = true
    local clone = Character:Clone()
    Character.Archivable = false

    for _, desc in ipairs(clone:GetDescendants()) do
        if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("ModuleScript")
            or desc:IsA("Humanoid") or desc:IsA("Animator") or desc:IsA("AnimationController")
            or desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") or desc:IsA("ScreenGui") then
            desc:Destroy()
        elseif desc:IsA("BasePart") then
            desc.Anchored     = true
            desc.CanCollide   = false
            desc.CanTouch     = false
            desc.CastShadow   = false
            desc.Material     = Enum.Material.Neon
            desc.Color        = (desc.Name == "HumanoidRootPart") and desc.Color or col
            desc.Transparency = (desc.Name == "HumanoidRootPart") and 1 or 0.35
        end
    end
    clone:PivotTo(Character:GetPivot())
    clone.Parent = workspace
    game:GetService("Debris"):AddItem(clone, 0.7)

    -- Build sendData for server replication (so Player B sees these ghosts)
    for _, srcPart in ipairs(Character:GetDescendants()) do
        if not srcPart:IsA("BasePart") then continue end
        if srcPart.Name == "HumanoidRootPart" then continue end
        if srcPart.Transparency >= 0.9 then continue end
        table.insert(sendData, { srcPart.CFrame, srcPart.Size })
    end
    if #sendData > 0 then
        afterImageSpawnRE:FireServer(sendData, baseHue)
    end

    local lifetime = 0.55
    local elapsed  = 0
    local conn
    conn = RunService.Heartbeat:Connect(function(dt)
        elapsed = elapsed + dt
        local t = math.clamp(elapsed / lifetime, 0, 1)
        for _, part in ipairs(clone:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                part.Transparency = 0.35 + t * 0.65
            end
        end
        if elapsed >= lifetime then
            conn:Disconnect()
            if clone and clone.Parent then clone:Destroy() end
        end
    end)
end

-- ── Enable ────────────────────────────────────────────────────
local function enableSandevistan()
    SIRemote:FireServer("Sandevistan", "on")
    sprintStartRE:FireServer("SI")
    _G.SandevistanActive = "SI"
    _G.SprintFrozen      = false
    _G.SlowRatio         = SLOW_RATIO

    sprintElapsed    = 0
    speedUpdateTimer = 0
    savedWalkSpeed   = Humanoid.WalkSpeed
    Humanoid.WalkSpeed = SPRINT_SPEED_MIN

    flashChromatic()
    TweenService:Create(Camera, FOV_IN, { FieldOfView = FOV_ACTIVE }):Play()
    setCC("SI_sprint", {
        Brightness = -0.55,
        Contrast   =  0.15,
        Saturation = -0.3,
        TintColor  = Color3.fromRGB(255, 255, 255),
    })
    task.delay(0.15, function()
        if not toggleEnabled then return end
        TweenService:Create(colorCorrect, TweenInfo.new(0.3),
            { TintColor = Color3.fromRGB(140, 255, 160), Brightness = -0.2, Saturation = -0.15 }):Play()
    end)
    TweenService:Create(motionBlur, TweenInfo.new(0.1), { Size = 4 }):Play()
    TweenService:Create(vignetteFrame, TweenInfo.new(0.12), { BackgroundTransparency = 0.55 }):Play()
    Highlight.FillColor  = Color3.fromRGB(17, 255, 80)
    Highlight.Enabled    = true
    Highlight.Parent     = Character
    local hlRunning = true
    local hlColors  = { Color3.fromRGB(17, 255, 80), Color3.fromRGB(255, 40, 60), Color3.fromRGB(50, 80, 255) }
    hlColorConn = { stop = function() hlRunning = false end }
    task.spawn(function()
        while hlRunning do
            TweenService:Create(Highlight, TweenInfo.new(0.7),
                { FillColor = hlColors[math.random(1, #hlColors)] }):Play()
            task.wait(0.8)
        end
    end)

    -- After-image loop
    local running = true
    afterConn = { stop = function() running = false end }
    task.spawn(function()
        while running do
            task.wait(AFTERIMAGE_RATE)
            if not running then break end
            createAfterImage()
        end
    end)

    -- Bar drain + accelerating speed
    local draining = true
    barConn = { stop = function() draining = false end }
    task.spawn(function()
        while draining and timeRemaining > 0 do
            task.wait(0.05)
            timeRemaining = math.max(0, timeRemaining - 0.05)
            sprintElapsed = sprintElapsed + 0.05
            local newSpeed = getCurrentSprintSpeed()
            Humanoid.WalkSpeed = newSpeed
            speedUpdateTimer = speedUpdateTimer + 0.05
            if speedUpdateTimer >= 0.1 then
                speedUpdateTimer = 0
                speedUpdateRE:FireServer(newSpeed)
            end
            updateBar()
        end
        if draining and timeRemaining <= 0 then
            disableSandevistan()
        end
    end)
end

-- ── Disable ───────────────────────────────────────────────────
function disableSandevistan()
    if not toggleEnabled then return end
    toggleEnabled = false

    -- Capture SC state BEFORE clearing _G.SandevistanActive
    local scWasActive = (_G.SandevistanActive == "SC")
    _G.SandevistanActive = false
    if not scWasActive then _G.SlowRatio = 1 end

    SIRemote:FireServer("Sandevistan", "off")
    sprintStopRE:FireServer()

    if afterConn   then afterConn.stop();   afterConn   = nil end
    if hlColorConn then hlColorConn.stop(); hlColorConn = nil end
    if barConn     then barConn.stop();     barConn     = nil end

    Humanoid.WalkSpeed = savedWalkSpeed

    TweenService:Create(Camera, FOV_OUT, { FieldOfView = FOV_DEFAULT }):Play()
    -- Release SI's sprint CC source; setCC will fade out if nothing else is using it
    setCC("SI_sprint", nil)
    TweenService:Create(motionBlur, TweenInfo.new(0.3), { Size = 0 }):Play()
    TweenService:Create(vignetteFrame, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
    Highlight.Enabled    = false
    Character.Archivable = false

    debounce = true
    task.delay(COOLDOWN, function()
        debounce = false
        task.spawn(function()
            while timeRemaining < MAX_DURATION and not toggleEnabled do
                task.wait(0.05)
                timeRemaining = math.min(MAX_DURATION, timeRemaining + 0.05)
                updateBar()
            end
        end)
    end)
end

-- ── Server state receiver ─────────────────────────────────────
sprintStateRE.OnClientEvent:Connect(function(sprinter, state, sanType)
    if sprinter == Player and state == "counter" then
        return  -- counter handled by SC
    end

    if state == true then
        if not toggleEnabled then
            _G.SprintFrozen    = true
            _G.SlowRatio       = SLOW_RATIO
            Humanoid.WalkSpeed = SLOW_SPEED
            setCC("SI_frozen", {
                Brightness = 0.05,
                Contrast   = 0.10,
                Saturation = 0.30,
                TintColor  = Color3.fromRGB(160, 255, 180),
            })
            TweenService:Create(freezeOverlay, TweenInfo.new(0.15), { BackgroundTransparency = 0.72 }):Play()
            TweenService:Create(Camera, TweenInfo.new(0.2), { FieldOfView = FOV_FREEZE }):Play()
            Highlight.FillColor = Color3.fromRGB(0, 200, 80)
            Highlight.Enabled   = true
            Highlight.Parent    = Character
        end
    elseif state == false then
        if _G.SprintFrozen then
            _G.SprintFrozen    = false
            if not toggleEnabled and _G.SandevistanActive ~= "SC" then
                _G.SlowRatio = 1
            end
            Humanoid.WalkSpeed = BASE_SPEED
            TweenService:Create(freezeOverlay, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(Camera, FOV_OUT, { FieldOfView = FOV_DEFAULT }):Play()
            Highlight.Enabled = false
            -- Release SI's frozen CC source
            setCC("SI_frozen", nil)
        end
    end
end)

-- ── Observer after-image renderer ─────────────────────────────
afterImageSpawnRE.OnClientEvent:Connect(function(casterUserId, partDataList, baseHue)
    if casterUserId == Player.UserId then return end
    if type(partDataList) ~= "table" then return end

    local observerAlsoSprinting = (_G.SandevistanActive ~= false)
    local lifetime = observerAlsoSprinting and 0.40 or 1.80

    local neonColor = Color3.fromHSV((baseHue or 0) % 1, 0.90, 1)
    local elapsed   = 0
    local parts     = {}

    for _, data in ipairs(partDataList) do
        if type(data) ~= "table" then continue end
        local cf   = data[1]
        local size = data[2]
        if typeof(cf) ~= "CFrame" or typeof(size) ~= "Vector3" then continue end
        local ghost = Instance.new("Part")
        ghost.CFrame       = cf
        ghost.Size         = size
        ghost.Anchored     = true
        ghost.CanCollide   = false
        ghost.CanTouch     = false
        ghost.CastShadow   = false
        ghost.Material     = Enum.Material.Neon
        ghost.Color        = neonColor
        ghost.Transparency = 0.35
        ghost.Parent       = workspace
        Debris:AddItem(ghost, lifetime + 0.15)
        table.insert(parts, ghost)
    end

    local conn
    conn = RunService.Heartbeat:Connect(function(dt)
        elapsed = elapsed + dt
        local t = math.clamp(elapsed / lifetime, 0, 1)
        for _, g in ipairs(parts) do
            if g and g.Parent then g.Transparency = 0.35 + t * 0.65 end
        end
        if elapsed >= lifetime then
            conn:Disconnect()
            for _, g in ipairs(parts) do if g and g.Parent then g:Destroy() end end
        end
    end)
end)

-- ── Toggle ────────────────────────────────────────────────────
local function onToggle(_, inputState, _)
    if inputState ~= Enum.UserInputState.Begin then return end
    if _G.SelectedItem ~= "SI" then return end  -- item selection gate

    if toggleEnabled then
        disableSandevistan()
        return
    end

    if debounce then return end
    if timeRemaining <= 0 then return end

    toggleEnabled = true
    enableSandevistan()
end

-- ── Death cleanup ─────────────────────────────────────────────
Humanoid.Died:Connect(function()
    if toggleEnabled then disableSandevistan() end
    Highlight:Destroy()
    -- Clear SI's CC sources
    setCC("SI_sprint", nil)
    setCC("SI_frozen", nil)
    motionBlur.Size      = 0
    Camera.FieldOfView   = FOV_DEFAULT
    debounce = false
end)

CAS:BindAction(ACTION_NAME, onToggle, false, KEY)
