-- UnarmedRunClient (StarterPlayerScripts): a custom run for every character that has NO weapon (tool) equipped.
-- The cycle is baked in ReplicatedStorage.UnarmedRun (AnimLab, solved so the stance foot moves at 16 studs/s,
-- no floor clipping, knee fold 140°). Nothing is uploaded: each client writes the joint Transforms itself, for
-- every player, after the Animator (PreSimulation), blending over the default walk/run by speed.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local DATA = require(game:GetService("ReplicatedStorage"):WaitForChild("UnarmedRun"))

local N, FPS, SPEED = DATA.frames, DATA.fps, DATA.speed
local CYCLE = N / FPS
local RUN_FROM, RUN_FULL = 9, 14 -- studs/s: below RUN_FROM the default walk plays, above RUN_FULL this run fully
local BLEND_IN, BLEND_OUT = 8, 14 -- weight change per second (out is faster, so jumps and stops are clean)
local rad = math.rad

local rigs = {} -- character -> state

local function jointsOf(char)
	local map = {}
	for _, j in char:GetDescendants() do
		local part
		if j:IsA("Motor6D") then
			part = j.Part1
		elseif j:IsA("AnimationConstraint") then
			part = j.Attachment1 and j.Attachment1.Parent
		end
		if part and DATA.parts[part.Name] then map[part.Name] = j end
	end
	return map
end

local function stateFor(char)
	local s = rigs[char]
	if s then return s end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not (hum and root) or hum.RigType ~= Enum.HumanoidRigType.R15 then return nil end
	s = { hum = hum, root = root, joints = jointsOf(char), w = 0, phase = 0 }
	rigs[char] = s
	char.AncestryChanged:Connect(function(_, parent) if not parent then rigs[char] = nil end end)
	return s
end

local GROUND = {
	[Enum.HumanoidStateType.Running] = true,
	[Enum.HumanoidStateType.RunningNoPhysics] = true,
}

local function poseAt(name, phase)
	local fr = DATA.parts[name]
	local x = phase * N
	local i0 = math.floor(x) % N
	local i1 = (i0 + 1) % N
	local a = x - math.floor(x)
	local p, q = fr[i0 + 1], fr[i1 + 1]
	local function l(k) return p[k] + (q[k] - p[k]) * a end
	return CFrame.new(l(4), l(5), l(6)) * CFrame.Angles(rad(l(1)), rad(l(2)), rad(l(3)))
end

RunService.PreSimulation:Connect(function(dt)
	for _, plr in Players:GetPlayers() do
		local char = plr.Character
		local s = char and stateFor(char)
		if s and s.hum.Health > 0 then
			local v = s.root.AssemblyLinearVelocity
			local speed = Vector3.new(v.X, 0, v.Z).Magnitude
			local armed = char:FindFirstChildOfClass("Tool") ~= nil
			local target = 0
			-- (MoveDirection is only known for your own character, so other players are judged by speed alone)
			local moving = plr ~= Players.LocalPlayer or s.hum.MoveDirection.Magnitude > 0.1
			if not armed and moving and GROUND[s.hum:GetState()] then
				target = math.clamp((speed - RUN_FROM) / (RUN_FULL - RUN_FROM), 0, 1)
			end
			local rate = if target > s.w then BLEND_IN else BLEND_OUT
			s.w = s.w + math.clamp(target - s.w, -rate * dt, rate * dt)
			-- the cycle advances with the real speed, so the stance foot stays planted at any WalkSpeed
			s.phase = (s.phase + dt * math.max(speed, 4) / SPEED / CYCLE) % 1
			if s.w > 0.001 then
				for name, j in s.joints do
					if j.Parent then
						local w = s.w * s.w * (3 - 2 * s.w)
						j.Transform = j.Transform:Lerp(poseAt(name, s.phase), w)
					end
				end
			end
		end
	end
end)
