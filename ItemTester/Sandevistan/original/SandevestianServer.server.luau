-- SandevestianServer  (unified)
-- Handles BOTH Sandevistan Input (E / "SI") and SandevestianClient (U / "SC").
-- Both can run simultaneously on different players (no mutual exclusion).
-- Non-sprinting players are slowed during ANY active sprint.

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SandevistanRemotes = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Sandevistan")
local sprintStartRE      = SandevistanRemotes:WaitForChild("SprintStart")
local sprintStopRE       = SandevistanRemotes:WaitForChild("SprintStop")
local sprintStateRE      = SandevistanRemotes:WaitForChild("SprintState")
local counterStartRE     = SandevistanRemotes:WaitForChild("CounterSprintStart")
local counterStopRE      = SandevistanRemotes:WaitForChild("CounterSprintStop")
local afterImageSpawnRE  = SandevistanRemotes:WaitForChild("AfterImageSpawn")
local speedUpdateRE      = SandevistanRemotes:WaitForChild("SpeedUpdate")

local NORMAL_SPEED = 16
local SLOW_SPEED   = 1

-- activeSprinters[player] = "SI" or "SC"
local activeSprinters  = {}
local frozenPlayers    = {}   -- [player] = { savedSpeed, savedJump }
local counterSprinters = {}

local function isAnySprinting()
    return next(activeSprinters) ~= nil
end

-- ── Freeze / unfreeze individual players ──────────────────────
local function freezePlayer(p)
    if activeSprinters[p] then return end   -- sprinters never get frozen
    if counterSprinters[p] then return end
    local char = p.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if not frozenPlayers[p] then
        -- Save actual base speed (not the current possibly-wrong speed)
        frozenPlayers[p] = { savedSpeed = NORMAL_SPEED, savedJump = hum.JumpPower }
    end
    hum.WalkSpeed = SLOW_SPEED
end

local function unfreezePlayer(p)
    local data = frozenPlayers[p]
    if not data then return end
    frozenPlayers[p] = nil
    local char = p.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Parent then
        hum.WalkSpeed = data.savedSpeed or NORMAL_SPEED
        hum.JumpPower = data.savedJump  or 50
    end
end

local function freezeNonSprinters()
    for _, p in ipairs(Players:GetPlayers()) do
        if not activeSprinters[p] and not counterSprinters[p] then
            freezePlayer(p)
        end
    end
end

-- Only unfreeze players who should no longer be frozen
-- (i.e. no active sprinters remain)
local function unfreezeAll()
    local toUnfreeze = {}
    for p in pairs(frozenPlayers) do
        table.insert(toUnfreeze, p)
    end
    for _, p in ipairs(toUnfreeze) do
        unfreezePlayer(p)
    end
    counterSprinters = {}
end

-- ── Sprint start / stop ────────────────────────────────────────
local function startSprint(player, sanType)
    if activeSprinters[player] then return end
    local char = player.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    -- Remove this player from frozen/counter tables if they were there
    frozenPlayers[player]    = nil
    counterSprinters[player] = nil
    activeSprinters[player]  = sanType or "SC"
    hum.WalkSpeed = 50  -- starting speed; client ramps it up via SpeedUpdate

    -- Freeze everyone else (not the sprinter, not other sprinters)
    freezeNonSprinters()

    -- Notify ALL other clients (not the sprinter — they handle their own FX)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            sprintStateRE:FireClient(p, player, true, sanType or "SC")
        end
    end
end

local function stopSprint(player)
    if not activeSprinters[player] then return end
    local sanType = activeSprinters[player]
    activeSprinters[player] = nil

    local char = player.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Parent then
        hum.WalkSpeed = NORMAL_SPEED
    end

    if isAnySprinting() then
        -- Other sprinters still active — sprinter who just stopped gets frozen,
        -- everyone else stays frozen. Notify others that THIS sprinter stopped.
        freezePlayer(player)
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then
                sprintStateRE:FireClient(p, player, false, sanType)
            end
        end
        -- Also tell the stopped player they're now frozen (another sprint still active)
        local otherSprinter = next(activeSprinters)
        if otherSprinter then
            sprintStateRE:FireClient(player, otherSprinter, true, activeSprinters[otherSprinter])
        end
    else
        -- No more sprinters — unfreeze everyone
        unfreezeAll()
        -- Notify everyone that this sprinter stopped
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then
                sprintStateRE:FireClient(p, player, false, sanType)
            end
        end
    end
end

sprintStartRE.OnServerEvent:Connect(function(player, sanType)
    startSprint(player, sanType)
end)
sprintStopRE.OnServerEvent:Connect(stopSprint)

-- ── Speed update from client (accelerating sprint) ────────────
speedUpdateRE.OnServerEvent:Connect(function(player, speed)
    if not activeSprinters[player] then return end
    if typeof(speed) ~= "number" then return end
    local char = player.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Parent then
        hum.WalkSpeed = math.clamp(speed, 50, 120)
    end
end)

-- ── Counter-sprint ────────────────────────────────────────────
counterStartRE.OnServerEvent:Connect(function(player)
    if not frozenPlayers[player] then return end
    counterSprinters[player] = true
    frozenPlayers[player]    = nil
    local char = player.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    hum.WalkSpeed = 50
    sprintStateRE:FireClient(player, player, "counter")
end)

counterStopRE.OnServerEvent:Connect(function(player)
    if not counterSprinters[player] then return end
    counterSprinters[player] = nil
    if isAnySprinting() then
        freezePlayer(player)
    end
end)

-- ── After-image broadcast ─────────────────────────────────────
afterImageSpawnRE.OnServerEvent:Connect(function(player, partDataList, baseHue)
    if not activeSprinters[player] then return end
    if type(partDataList) ~= "table" then return end
    if typeof(baseHue) ~= "number" then baseHue = 0 end
    -- Fire to everyone EXCEPT the sprinter (they already rendered locally)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            afterImageSpawnRE:FireClient(p, player.UserId, partDataList, baseHue)
        end
    end
end)

-- ── Cleanup on character/player remove ───────────────────────
local function watchCharacter(p)
    p.CharacterRemoving:Connect(function()
        stopSprint(p)
        frozenPlayers[p]    = nil
        counterSprinters[p] = nil
    end)
end

Players.PlayerRemoving:Connect(function(p)
    stopSprint(p)
    unfreezePlayer(p)
    frozenPlayers[p]    = nil
    counterSprinters[p] = nil
end)

Players.PlayerAdded:Connect(watchCharacter)
for _, p in ipairs(Players:GetPlayers()) do watchCharacter(p) end
