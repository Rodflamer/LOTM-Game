-- SandevestianFX
-- 1. Scales footstep sound PlaybackSpeed with the character's WalkSpeed.
-- 2. Swaps the Animate walk/run slots to a Sprint animation while Sandevistan is
--    active, and restores the default animations when it deactivates.

local RunService = game:GetService("RunService")

local character = script.Parent
local humanoid  = character:WaitForChild("Humanoid")
local rootPart  = character:WaitForChild("HumanoidRootPart")

-- ── Constants ─────────────────────────────────────────────────
local BASE_WALKSPEED   = 16
local SPRINT_ANIM_ID   = "rbxassetid://16370962091"  -- Sprint animation
local DEFAULT_WALK_ID  = "rbxassetid://913402848"    -- Roblox default walk
local DEFAULT_RUN_ID   = "rbxassetid://913376220"    -- Roblox default run

local FOOTSTEP_SOUNDS = { "Running", "Walking" }

-- ── Wait for Animate script ────────────────────────────────────
local animate  = character:WaitForChild("Animate", 10)
local walkAnim = animate and animate:WaitForChild("walk", 5)
local walkObj  = walkAnim and walkAnim:WaitForChild("WalkAnim", 5)
local runAnim  = animate and animate:WaitForChild("run", 5)
local runObj   = runAnim and runAnim:WaitForChild("RunAnim", 5)

-- ── Wait for footstep sounds ──────────────────────────────────
local footstepSounds = {}

local function refreshSounds()
    for _, name in ipairs(FOOTSTEP_SOUNDS) do
        local s = rootPart:FindFirstChild(name)
        if s and s:IsA("Sound") then
            footstepSounds[name] = s
        end
    end
end
refreshSounds()

rootPart.ChildAdded:Connect(function(child)
    if child:IsA("Sound") then
        task.defer(refreshSounds)
    end
end)

-- ── Animation swap ────────────────────────────────────────────
local sanWasActive = false

local function setSprintAnim(active)
    if active then
        if walkObj then walkObj.AnimationId = SPRINT_ANIM_ID end
        if runObj  then runObj.AnimationId  = SPRINT_ANIM_ID end
    else
        if walkObj then walkObj.AnimationId = DEFAULT_WALK_ID end
        if runObj  then runObj.AnimationId  = DEFAULT_RUN_ID  end
    end
end

-- Force the Animate script to pick up the new animation immediately
-- by briefly stopping and restarting the current walk/run track.
local function forceAnimRefresh()
    if not animate then return end
    local animateScript = animate:FindFirstChildOfClass("LocalScript") or animate
    -- Animate uses Changed listeners on the AnimationId values.
    -- Touching AnimationId triggers it automatically — no extra action needed.
    -- However, if the humanoid is mid-walk, we nudge via a no-op state change.
    pcall(function()
        humanoid:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
        task.defer(function()
            humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end)
    end)
end

-- ── Main loop ─────────────────────────────────────────────────
RunService.Heartbeat:Connect(function()
    -- ── Animation swap ────────────────────────────────────────
    local isActive = (_G.SandevistanActive ~= nil and _G.SandevistanActive ~= false)
    if isActive ~= sanWasActive then
        sanWasActive = isActive
        setSprintAnim(isActive)
        forceAnimRefresh()
    end

    -- ── Footstep sound speed ──────────────────────────────────
    local speed   = humanoid.WalkSpeed
    local clamped = math.clamp(speed / BASE_WALKSPEED, 0.5, 6)
    for _, sound in pairs(footstepSounds) do
        if sound and sound.Parent then
            sound.PlaybackSpeed = clamped
        end
    end
end)

-- ── Cleanup on death / respawn ────────────────────────────────
character.AncestryChanged:Connect(function()
    if not character.Parent then
        if walkObj and walkObj.Parent then walkObj.AnimationId = DEFAULT_WALK_ID end
        if runObj  and runObj.Parent  then runObj.AnimationId  = DEFAULT_RUN_ID  end
    end
end)
