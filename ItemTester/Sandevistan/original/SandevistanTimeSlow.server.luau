-- Sandevistan Sound/Anim Server  (child of "Sandevistan Time Slow" RemoteEvent)
-- Only handles SFX and sprint animation for SI (E key).
-- Freeze/unfreeze is now handled entirely by SandevestianServer via SprintStart/Stop.

local Players = game:GetService("Players")
local Debris  = game:GetService("Debris")

local Remote = script.Parent  -- the RemoteEvent
local Sounds = workspace:FindFirstChild("Sounds")

-- Per-player animator tracks (loaded fresh each activation)
local animTracks = {}

Remote.OnServerEvent:Connect(function(player, Skill, state)
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local rp = char:FindFirstChild("HumanoidRootPart")

    if Skill ~= "Sandevistan" then return end

    if state == "on" then
        -- Play activation sound
        if Sounds then
            local soundTemplate = Sounds:FindFirstChild("SandevistanActivation")
            if soundTemplate and rp then
                local s = soundTemplate:Clone()
                s.Parent = rp
                s:Play()
                Debris:AddItem(s, 3.12)
            end
        end
        -- Play sprint animation
        local sprint = script:FindFirstChildOfClass("Animation")
        if sprint then
            local animator = hum:FindFirstChildOfClass("Animator")
            if animator then
                local track = animator:LoadAnimation(sprint)
                animTracks[player] = track
                track:Play()
            end
        end

    elseif state == "off" then
        local track = animTracks[player]
        if track then
            track:Stop()
            animTracks[player] = nil
        end
    end
end)

-- Cleanup
Players.PlayerRemoving:Connect(function(p)
    animTracks[p] = nil
end)
Players.PlayerAdded:Connect(function(p)
    p.CharacterRemoving:Connect(function()
        local track = animTracks[p]
        if track then track:Stop(); animTracks[p] = nil end
    end)
end)
