-- Crimson Reaper Scythe: client controller (StarterPlayerScripts.ScytheClient). Runs on every client for EVERY
-- player holding the scythe, so everyone sees the same thing smoothly. The server only stamps times:
--   character attribute ScytheSummon   (tool drawn)      -> summon from the air
--   character attribute ScytheDesummon (tool put away)   -> de-summon back into the air
-- While held:
--   idle: the scythe rests on top of the LEFT shoulder, held in the left hand, and its shaft CROSSES the back
--         diagonally (crossing the spine on the upper back) toward the right side; the blade's point sits exactly on the floor behind
--         (re-fitted every frame to whatever floor is under it)
--   run : trails behind on the left, the point skimming the floor; sparks fly from it while running
--   hands: two-bone IK keeps the right hand (and both hands during attacks) on the shaft every frame
--   M2 needs shift-lock (StarterPlayer.EnableMouseLockOption is on)
--   attacks (choreography in ReplicatedStorage.ScytheMotion, shared with the server):
--         M1 (left mouse) 5-hit string: Reap, Return, Rising Crescent, Reaper's Wheel, Execution
--         M2 (right mouse, shift-lock) 3-hit string: Grim Sweep, Hook Pull, Reaper's Spin
--         M1+M2 together: Ascension (launcher) -> air M1 slashes keep the target floating, air M2 = Downfall (slam + stun)
--         Body-centred swings, full-body twist, lunge, follow-through,
--         wind-style slash crescents fitted to the blade's real path, ground impact on the slam, camera shake on heavy hits; every target hit gets the
--         red/white burst from the "help for vfx" slash rig (tag ScytheHit)
--   run : low forward lean, both arms swept back, the scythe trailing behind with the blade down (the dash in the
--         "Scythe test combo" clip); the server raises WalkSpeed so moving with the scythe is always a run
-- How: arm joints are posed absolutely on joint.Transform after the Animator (AnimationConstraint or Motor6D);
-- the scythe itself is placed in UpperTorso space by rewriting the RightGrip weld's C1 each frame, so it can be
-- anywhere (in the air, flying to the hand, resting on the shoulder) while still being the real tool.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local rad = math.rad
local Motion = require(RS:WaitForChild("ScytheMotion"))
local Remote = RS:WaitForChild("ScytheRemote")
local LOCAL = Players.LocalPlayer

local TOOL = "CrimsonReaperScythe"
local attackEvents   -- defined with the hit effects below
local fly = { riseUntil = 0, riseVel = Vector3.zero }   -- the wielder's own flight (launcher rise / Downfall drop)
local RIFT = Vector3.new(6.2, 2.8, -1.0)        -- where the scythe is summoned from / returns to (UpperTorso space):
                                                -- in the air OFF TO THE RIGHT SIDE (2026-11-20; was 7.5 studs overhead)
local RIFT_TURN = CFrame.Angles(0, 0, math.rad(90))   -- the rift disc stands up like a portal facing the wielder
local S = { raise = 0.22, glint = 0.2, burst = 0.32, arrive = 0.62, settle = 1.05, fade = {0.30, 0.46}, rift = {0.0, 0.38}, smear = {0.28, 0.72} }
local D = { raise = 0.25, fly = {0.25, 0.56}, fade = {0.40, 0.58}, burst = 0.57, rest = 0.95, rift = {0.30, 0.62} }
local RUN_SPEED_FOR_FULL = 10                   -- horizontal studs/s at which the run pose is fully blended in

local TEX = {
	wisp = "rbxassetid://7216847656", shard = "rbxassetid://7994629137", star = "rbxassetid://7216848699",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
}

-- ===================================================================== small helpers
local function smooth(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local function seg(e, a, b) return smooth((e - a) / (b - a)) end
local function NS(...) local a = {...}; local k = {}
	for i = 1, #a, 2 do table.insert(k, NumberSequenceKeypoint.new(a[i], a[i + 1])) end
	return NumberSequence.new(k) end
local function CS(c) return ColorSequence.new(c) end
local function emitter(parent, p)
	local e = Instance.new("ParticleEmitter"); e.Rate = 0
	for k, v in pairs(p) do e[k] = v end
	e.Parent = parent; return e
end
local function ghostPart(parent, size, shape)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
	p.Transparency = 1; p.Size = size; p.Shape = shape or Enum.PartType.Block; p.Parent = parent; return p
end

-- orientation of the scythe Handle: local +Y = along the shaft toward the head, local -X = the way the blade points
local function orient(shaftUp, bladeDir)
	local y = shaftUp.Unit
	local b = (bladeDir - y * bladeDir:Dot(y)).Unit
	local x = -b
	return CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y))
end
-- idle: the shaft rests on the top/back of the LEFT shoulder (SHOULDER_TOP) and crosses diagonally behind the back to
-- the right; the hand holds it IDLE_HAND_BACK studs before the shoulder. Solved against the R15 body boxes: the shaft
-- clears the neck and runs ~0.5 stud off the back; the blade's POINT is its lowest spot (snapTip puts it on the floor)
local SHOULDER_TOP = Vector3.new(-0.95, 0.8, 0.2)                                -- LEFT shoulder, toward the back
local IDLE_DIR = Vector3.new(1.05, -0.2, 0.75).Unit                              -- across the back: back and to the right (snapTip tilts it)
local IDLE_BLADE = Vector3.new(-1, 0, 1)                                         -- the point curls back down to the floor behind
local IDLE_HAND_BACK = 1.3
local BLADE_TIP = Vector3.new(-3.39, -2.03, 0)                                   -- the blade's point (the far end of the crescent), Blade space
local P_IDLE = SHOULDER_TOP - IDLE_DIR * IDLE_HAND_BACK
local R_IDLE = orient(IDLE_DIR, IDLE_BLADE)
local P_RUN = Vector3.new(-1.05, -0.95, 0.55)                                    -- left hand low behind the left hip while running
local R_RAISED = orient(Vector3.new(0, 1, 0), Vector3.new(0, 0, -1))            -- held straight up, blade forward
local R_RUN = orient(Vector3.new(0, -0.35, 1), Vector3.new(-1, 0, -1))   -- shaft trailing behind, blade point dragging on the ground (sparks)
local READY = orient(Vector3.new(1, 0, 0), Vector3.new(0, 1, 0))                -- shaft level across the chest, blade up
local R_AIR = orient(Vector3.new(0, 0, 1), Vector3.new(0, -1, 0))                -- lying flat in the rift (spun about Y)

-- ===================================================================== poses (degrees, parent-part space)
-- arms are ABSOLUTE (replace the tool-hold animation), torso/neck are ADDED on top of the animation
local REST = {}
local IDLE = { RightShoulder = {pitch = 4, roll = 6}, RightElbow = {pitch = 8} }        -- right arm relaxed; the LEFT hand holds the scythe (IK)
local RAISED = { RightShoulder = {pitch = 35, roll = 82}, RightElbow = {pitch = 12}, LeftShoulder = {pitch = 10, roll = -20} }   -- arm out to the side rift
local RUN = { RightShoulder = {pitch = -50, roll = 18}, RightElbow = {pitch = 20}, LeftShoulder = {pitch = -45, roll = -15},
	LeftElbow = {pitch = 25}, Waist = {pitch = -22}, Neck = {pitch = 14} }
local NAMES, ABS, poseRot, lerpPose = Motion.NAMES, Motion.ABS, Motion.poseRot, Motion.lerpPose

local function parentFrame(j)
	if j:IsA("Motor6D") then return j.C0.Rotation end
	if j:IsA("AnimationConstraint") and j.Attachment0 then return j.Attachment0.CFrame.Rotation end
end
local function findJoints(char)
	local out = {}
	for _, n in ipairs(NAMES) do
		local j = char:FindFirstChild(n, true)
		local f = j and parentFrame(j)
		if f then out[n] = { joint = j, frame = f, frameInv = f:Inverse() } end
	end
	return out
end
local function applyPose(rec, pose, armWeight)
	for n, j in pairs(rec.joints) do
		if j.joint.Parent then
			local base = j.joint.Transform
			if j.written and base == j.written then base = j.base end
			local p = pose[n]
			local new = base
			if ABS[n] then
				local target = p and (j.frameInv * poseRot(p) * j.frame) or CFrame.identity
				new = base:Lerp(target, armWeight)
			elseif p then
				local q = { pitch = (p.pitch or 0) * armWeight, roll = (p.roll or 0) * armWeight, yaw = (p.yaw or 0) * armWeight,
					down = (p.down or 0) * armWeight, fwd = (p.fwd or 0) * armWeight }
				new = (j.frameInv * poseRot(q) * j.frame) * base
			end
			j.joint.Transform = new; j.base, j.written = base, new
		end
	end
end

-- ===================================================================== two-bone arm IK
local function jointFrames(j)
	if j:IsA("Motor6D") then return j.C0, j.C1 end
	if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then return j.Attachment0.CFrame, j.Attachment1.CFrame end
end
local function buildArm(char, side)
	local sh, el, wr = char:FindFirstChild(side .. "Shoulder", true), char:FindFirstChild(side .. "Elbow", true), char:FindFirstChild(side .. "Wrist", true)
	local hand = char:FindFirstChild(side .. "Hand")
	local ga = hand and hand:FindFirstChild(side .. "GripAttachment")
	if not (sh and el and wr and ga) then return nil end
	local S0, S1 = jointFrames(sh); local E0, E1 = jointFrames(el); local W0, W1 = jointFrames(wr)
	if not (S0 and E0 and W0) then return nil end
	return { sh = sh, el = el, wr = wr, S0 = S0, Erel = S1:Inverse() * E0, Gel = E1:Inverse() * W0 * W1:Inverse() * ga.CFrame,
		EW = E1:Inverse() * W0, W1i = W1:Inverse(), hand = hand,
		axis = E0.Rotation:VectorToObjectSpace(Vector3.xAxis) }
end
local function ikSolve(arm, targetT, poleT)
	local tA = arm.S0:PointToObjectSpace(targetT)
	local Dt = tA.Magnitude
	local function reach(th) return (arm.Erel * (CFrame.fromAxisAngle(arm.axis, th) * arm.Gel)).Position end
	local MAXB = 2.6
	local th
	if Dt >= reach(0).Magnitude then th = 0
	elseif Dt <= reach(MAXB).Magnitude then th = MAXB
	else
		local lo, hi = 0, MAXB
		for _ = 1, 16 do local mid = (lo + hi) / 2; if reach(mid).Magnitude > Dt then lo = mid else hi = mid end end
		th = (lo + hi) / 2
	end
	local Re = CFrame.fromAxisAngle(arm.axis, th)
	local vu, tu = reach(th).Unit, tA.Unit
	local ax = vu:Cross(tu)
	local Ralign = ax.Magnitude > 1e-5 and CFrame.fromAxisAngle(ax.Unit, math.acos(math.clamp(vu:Dot(tu), -1, 1))) or CFrame.identity
	local e1 = Ralign * arm.Erel.Position
	local poleA = arm.S0:VectorToObjectSpace(poleT)
	local pe, pp = e1 - tu * e1:Dot(tu), poleA - tu * poleA:Dot(tu)
	local Rs = Ralign
	if pe.Magnitude > 1e-4 and pp.Magnitude > 1e-4 then
		pe, pp = pe.Unit, pp.Unit
		Rs = CFrame.fromAxisAngle(tu, math.atan2(tu:Dot(pe:Cross(pp)), pe:Dot(pp))) * Ralign
	end
	return Rs, Re
end
local POLE = { Right = Vector3.new(0.5, -1, 0.4), Left = Vector3.new(-0.5, -1, 0.4) }
local function applyIK(rec, side, targetT, w)
	if w <= 0.001 then return end
	rec.arms = rec.arms or {}
	if rec.arms[side] == nil then rec.arms[side] = buildArm(rec.char, side) or false end
	local arm = rec.arms[side]
	if not arm then return end
	local Rs, Re = ikSolve(arm, targetT, POLE[side])
	for _, pr in ipairs({ { side .. "Shoulder", Rs }, { side .. "Elbow", Re } }) do
		local j = rec.joints[pr[1]]
		if j and j.joint.Parent then
			local base = j.base or j.joint.Transform
			local new = base:Lerp(pr[2], w)
			j.joint.Transform = new; j.written = new
		end
	end
	if arm.wr.Parent then arm.wr.Transform = arm.wr.Transform:Lerp(CFrame.identity, w) end
end

-- where the right hand WILL be this frame (UpperTorso space), from the joint transforms just written - so the scythe
-- is welded relative to the hand's final pose, not last frame's (which dragged the scythe off its spot on fast moves)
local function handRelFK(rec)
	rec.arms = rec.arms or {}
	if rec.arms.Right == nil then rec.arms.Right = buildArm(rec.char, "Right") or false end
	local a = rec.arms.Right
	if not a or not (a.sh.Parent and a.el.Parent and a.wr.Parent) then return nil end
	return a.S0 * a.sh.Transform * a.Erel * a.el.Transform * a.EW * a.wr.Transform * a.W1i
end

-- ===================================================================== ground-scrape sparks
local function makeSparks(parent)
	local part = ghostPart(parent, Vector3.new(0.2, 0.2, 0.2))
	local e = emitter(part, { Texture = "rbxasset://textures/particles/sparkles_main.dds", LightEmission = 1, LightInfluence = 0, Brightness = 6,
		Color = ColorSequence.new(Color3.fromRGB(255, 230, 170), Color3.fromRGB(255, 60, 40)), Size = NS(0, 0.22, 1, 0),
		Lifetime = NumberRange.new(0.2, 0.45), Speed = NumberRange.new(5, 12), SpreadAngle = Vector2.new(55, 55),
		EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -40, 0), Drag = 2,
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NS(0, -1.5, 1, -1.5) })
	return part, e
end

-- ===================================================================== rift effects (in the air)
local function makeRift(parent)
	local r = {}
	r.vortexPart = ghostPart(parent, Vector3.new(7, 0.6, 7))
	r.vortex = emitter(r.vortexPart, { Texture = TEX.wisp, Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		Color = CS(Color3.fromRGB(14, 14, 16)), LightEmission = 1, Brightness = 8, LightInfluence = 0,
		Size = NS(0, 1.4, 0.6, 2.4, 1, 0), Transparency = NS(0, 1, 0.25, 0.2, 1, 1),
		Lifetime = NumberRange.new(0.28, 0.4), Speed = NumberRange.new(9, 13), Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-260, 260), Squash = NS(0, 0.6, 1, 0.6) })
	r.core = emitter(r.vortexPart, { Texture = TEX.smoke, Shape = Enum.ParticleEmitterShape.Sphere,
		Color = CS(Color3.new(0, 0, 0)), LightInfluence = 0, Size = NS(0, 1.5, 1, 3.5), Transparency = NS(0, 0.2, 1, 1),
		Lifetime = NumberRange.new(0.3, 0.45), Speed = NumberRange.new(0.5, 1.5), Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-90, 90) })
	r.glint = emitter(r.vortexPart, { Texture = TEX.star, Color = CS(Color3.fromRGB(255, 25, 45)), LightEmission = 1,
		Brightness = 6, LightInfluence = 0, Size = NS(0, 0, 0.3, 3, 1, 0), Lifetime = NumberRange.new(0.3),
		Speed = NumberRange.new(0), Rotation = NumberRange.new(0, 45), ZOffset = 2 })
	r.light = Instance.new("PointLight"); r.light.Color = Color3.fromRGB(255, 30, 50); r.light.Range = 10
	r.light.Brightness = 0; r.light.Parent = r.vortexPart
	r.burstPart = ghostPart(parent, Vector3.new(2, 1.2, 2), Enum.PartType.Ball)
	r.shards = emitter(r.burstPart, { Texture = TEX.shard, Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Color = CS(Color3.fromRGB(46, 46, 52)), LightInfluence = 0,
		Size = NS(0, 1.2, 1, 0.3), Transparency = NS(0, 0, 0.8, 0.1, 1, 1), Lifetime = NumberRange.new(0.4, 0.7),
		Speed = NumberRange.new(24, 38), Drag = 7, Acceleration = Vector3.new(0, -14, 0),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-400, 400) })
	r.puff = emitter(r.burstPart, { Texture = TEX.smoke, Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Color = CS(Color3.new(0, 0, 0)), LightInfluence = 0,
		Size = NS(0, 2.5, 1, 6), Transparency = NS(0, 0.2, 1, 1), Lifetime = NumberRange.new(0.45, 0.75),
		Speed = NumberRange.new(9, 15), Drag = 5, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-80, 80) })
	local tmpl = RS:FindFirstChild("WindChargeVFX") and RS.WindChargeVFX:FindFirstChild("Gale") and RS.WindChargeVFX.Gale:FindFirstChild("GaleRing")
	if tmpl then r.ring = tmpl:Clone(); r.ring.Enabled = false; r.ring.Parent = r.burstPart end
	function r.place(cf) r.vortexPart.CFrame = cf; r.burstPart.CFrame = cf end
	function r.burst()
		r.shards:Emit(26); r.puff:Emit(12)
		if r.ring then r.ring:Emit(r.ring:GetAttribute("EmitCount") or 2) end
	end
	return r
end

-- ===================================================================== per character state
local recs = {}

local function gripWeld(char)
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	return hand and hand:FindFirstChild("RightGrip"), hand
end

local function newRec(char)
	local rec = { char = char, joints = findJoints(char), state = "none", armW = 0 }
	rec.torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	rec.addedCon = char.ChildAdded:Connect(function(ch)
		if ch.Name == TOOL and rec.state ~= "hold" and rec.state ~= "summon" then
			rec.waitSince = workspace:GetServerTimeNow()
			for _, p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end
		end
	end)
	recs[char] = rec
	return rec
end

local function toolParts(tool)
	local t = {}
	for _, p in ipairs(tool:GetDescendants()) do if p:IsA("BasePart") then table.insert(t, p) end end
	return t
end

local function cacheGhost(rec, tool)
	-- a local copy of the scythe for the de-summon (the real tool leaves the character the moment it is put away,
	-- and other players' backpacks are not visible to this client)
	if rec.ghostTemplate then rec.ghostTemplate:Destroy() end
	local m = Instance.new("Model"); m.Name = "ScytheGhost"
	for _, p in ipairs(toolParts(tool)) do
		local c = p:Clone()
		for _, d in ipairs(c:GetChildren()) do if not d:IsA("SurfaceAppearance") then d:Destroy() end end
		c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.Parent = m
	end
	m.PrimaryPart = m:FindFirstChild("Handle")
	rec.ghostTemplate = m
	rec.gl = tool:GetAttribute("GripLocal") or Vector3.zero
	rec.glLow = tool:GetAttribute("GripLow") or rec.gl
	-- the mesh's shaft is not exactly the Handle's +Y: rotate every placement about the grip so the TRUE shaft axis
	-- (tool attribute ShaftAxis, Handle space) lies along the intended direction
	rec.tipH = tool:GetAttribute("BladeTip")
	local ax = tool:GetAttribute("ShaftAxis")
	-- the right hand's fixed point on the shaft in attacks (the left hand never leaves GripLocal)
	rec.grR = rec.gl + (ax and ax.Unit or Vector3.yAxis) * (Motion.RIGHT_GRIP_ALONG or 1.6)
	rec.grMid = rec.gl + (ax and ax.Unit or Vector3.yAxis) * 0.8      -- the swing point: a one-handed twirl spins round it
	rec.axisFix = ax and (CFrame.new(rec.gl) * CFrame.fromRotationBetweenVectors(Vector3.yAxis, ax.Unit):Inverse() * CFrame.new(-rec.gl)) or CFrame.identity
end

local function startSummon(rec, t0, tool)
	if rec.fx then rec.fx:Destroy() end
	rec.fx = Instance.new("Folder"); rec.fx.Name = "ScytheFX"; rec.fx.Parent = workspace
	rec.rift = makeRift(rec.fx)
	rec.state, rec.t0, rec.fired = "summon", t0, {}
	rec.tool = tool; rec.parts = toolParts(tool)
	rec.smears = {}
	for _, n in ipairs({"Blade", "Handle"}) do
		local part = tool:FindFirstChild(n)
		if part then table.insert(rec.smears, emitter(part, { Texture = TEX.wisp, Shape = Enum.ParticleEmitterShape.Box,
			ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Color = CS(Color3.fromRGB(10, 10, 12)), LightEmission = 1,
			Brightness = 7, LightInfluence = 0, Size = NS(0, 1.4, 1, 0), Transparency = NS(0, 0.1, 1, 1),
			Lifetime = NumberRange.new(0.25, 0.4), Speed = NumberRange.new(0.5, 2), Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-200, 200) })) end
	end
	cacheGhost(rec, tool)
	-- (the slashes are drawn as wind-style crescents fitted to the blade's path - see slashTrack - not as trails)
end

local function startDesummon(rec, t0)
	if not rec.ghostTemplate then return end
	for _, s in ipairs(rec.smears or {}) do s:Destroy() end
	rec.smears = nil
	if rec.fx then rec.fx:Destroy() end
	rec.fx = Instance.new("Folder"); rec.fx.Name = "ScytheFX"; rec.fx.Parent = workspace
	rec.rift = makeRift(rec.fx)
	rec.ghost = rec.ghostTemplate:Clone(); rec.ghost.Parent = rec.fx
	rec.ghostParts = toolParts(rec.ghost)
	local smear = emitter(rec.ghost.PrimaryPart, { Texture = TEX.wisp, Shape = Enum.ParticleEmitterShape.Box,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface, Color = CS(Color3.fromRGB(10, 10, 12)), LightEmission = 1,
		Brightness = 7, LightInfluence = 0, Size = NS(0, 1.6, 1, 0), Transparency = NS(0, 0.1, 1, 1),
		Lifetime = NumberRange.new(0.25, 0.4), Speed = NumberRange.new(0.5, 2), Rotation = NumberRange.new(0, 360) })
	rec.ghostSmear = smear
	rec.fromHt = rec.lastHt or (CFrame.new(0, 0, -1) * R_IDLE)
	rec.fromPose = rec.lastPose or IDLE
	rec.state, rec.t0, rec.fired = "desummon", t0, {}
	rec.tool, rec.parts = nil, nil
end

-- torso-space handle frame from a grip point and an orientation
local function handleAt(rec, P, R) return CFrame.new(P) * R * CFrame.new(-rec.gl) end

local function gripPointT(rec, weld, hand)
	local rel = rec.torso.CFrame:ToObjectSpace(hand.CFrame)
	return (rel * weld.C0).Position, rel
end

-- ---- placement guard: the scythe may never sink into the ground or pass through the wielder's body.
-- Sample points on the Handle and Blade (raycast scan of each part, once per tool) are checked every frame; any that
-- end up under the floor or inside the head/torso/legs make the scythe rotate about the HAND's grip point (so the hand
-- stays on the shaft) just far enough to clear.
-- body part -> safety margin (studs). Torso and head get more: the body is read from the previous frame, and during
-- fast spins it moves ~0.3 studs a frame
-- body part -> { margin always, extra margin during attacks } (studs). The body is read from the previous frame and
-- during fast swings/spins it moves ~0.3 studs a frame, so attacks keep a wider berth; at rest the shaft may lie ON
-- the shoulder (a tiny margin only)
local guardParams = RaycastParams.new(); guardParams.FilterType = Enum.RaycastFilterType.Exclude
local GUARD_BODY = { Head = {0.03, 0.1}, UpperTorso = {0.0, 0.15}, LowerTorso = {0.03, 0.1}, Torso = {0.0, 0.15},
	-- (no upper arms: they HOLD the scythe and are placed by IK, so the shaft lying along them is expected)
	RightUpperLeg = {0.05, 0.1}, LeftUpperLeg = {0.05, 0.1}, RightLowerLeg = {0.05, 0.1}, LeftLowerLeg = {0.05, 0.1},
	["Right Leg"] = {0.05, 0.1}, ["Left Leg"] = {0.05, 0.1} }
local function scanPart(part, step)
	local m = part:Clone()
	for _, ch in ipairs(m:GetChildren()) do ch:Destroy() end
	m.Anchored = true; m.CanQuery = true; m.CanCollide = false; m.Transparency = 1
	m.CFrame = CFrame.new(0, 5000, 0); m.Parent = workspace
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Include; p.FilterDescendantsInstances = { m }
	local out = {}
	local sx, sy = part.Size.X / 2, part.Size.Y / 2
	for x = -sx, sx, step do for y = -sy, sy, step do
		local r = workspace:Raycast(m.CFrame * Vector3.new(x, y, 3), m.CFrame:VectorToWorldSpace(Vector3.new(0, 0, -6)), p)
		if r then table.insert(out, m.CFrame:PointToObjectSpace(r.Position) * Vector3.new(1, 1, 0)) end
	end end
	m:Destroy()
	return out
end
local function guardSamples(rec, tool)
	if rec.guardTool == tool then return rec.guardPts end
	rec.guardTool, rec.guardPts = tool, nil
	local h, b = tool:FindFirstChild("Handle"), tool:FindFirstChild("Blade")
	if not (h and b) then return nil end
	local pts = {}
	for _, q in ipairs(scanPart(h, 0.35)) do table.insert(pts, q) end
	local bOff = h.CFrame:ToObjectSpace(b.CFrame)
	for _, q in ipairs(scanPart(b, 0.3)) do table.insert(pts, bOff * q) end      -- everything in Handle space
	local tipA = tool:GetAttribute("BladeTip")
	if tipA then table.insert(pts, tipA) end
	rec.guardPts = pts
	return pts
end
local GUARD_AXES = {}
for _, v in ipairs({ Vector3.xAxis, Vector3.yAxis, Vector3.zAxis, Vector3.new(1, 1, 0), Vector3.new(1, -1, 0), Vector3.new(1, 0, 1),
	Vector3.new(1, 0, -1), Vector3.new(0, 1, 1), Vector3.new(0, 1, -1) }) do
	table.insert(GUARD_AXES, v.Unit); table.insert(GUARD_AXES, -v.Unit)
end
local GUARD_ANGLES = { 0.12, 0.25, 0.4, 0.6, 0.85, 1.2 }

-- total overlap of the scythe (world frame W) with the floor and the body; also the worst single offender
local function violation(rec, W, pts, stride, floorY, clear, attackW, parts, offenders)
	local total, worst, wPt, wDir = 0, 0, nil, nil
	for idx = 1, #pts, stride do
		local w = W * pts[idx]
		local before = total
		if floorY then
			local d = floorY + clear - w.Y
			if d > 0 then total += d; if d > worst then worst, wPt, wDir = d, w, Vector3.yAxis end end
		end
		for _, pp in ipairs(parts) do
			local l = pp.cf:PointToObjectSpace(w)
			local hs = pp.hs
			local dx, dy, dz = hs.X - math.abs(l.X), hs.Y - math.abs(l.Y), hs.Z - math.abs(l.Z)
			if dx > 0 and dy > 0 and dz > 0 then
				local d, nrm = dx, Vector3.new(math.sign(l.X), 0, 0)
				if dy < d then d, nrm = dy, Vector3.new(0, math.sign(l.Y), 0) end
				if dz < d then d, nrm = dz, Vector3.new(0, 0, math.sign(l.Z)) end
				total += d
				if d > worst then worst, wPt, wDir = d, w, pp.cf:VectorToWorldSpace(nrm) end
			end
		end
		if offenders and total > before then table.insert(offenders, pts[idx]) end
	end
	return total, worst, wPt, wDir
end

local function guard(rec, Ht, pivotLocal, clear, attackW)
	local pts = rec.guardPts
	if not pts or not rec.torso then return CFrame.identity end
	local char = rec.char
	local T = rec.torso.CFrame
	local W0 = T * Ht
	local pivotW = W0 * pivotLocal
	-- the floor the wielder stands on (walls / props beside them never count as floor)
	guardParams.FilterDescendantsInstances = { char, rec.sparkPart }
	local hrp, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
	local floorY
	if hrp and hum then
		local footY = hrp.Position.Y - hrp.Size.Y / 2 - hum.HipHeight
		local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -(hrp.Size.Y / 2 + hum.HipHeight + 3), 0), guardParams)
		if hit and hit.Position.Y <= footY + 1.5 then floorY = hit.Position.Y end
	end
	local parts = {}
	for n, pads in pairs(GUARD_BODY) do
		local part = char:FindFirstChild(n)
		if part and part:IsA("BasePart") then
			local pad = pads[1] + (pads[2] - pads[1]) * (attackW or 0)
			table.insert(parts, { cf = part.CFrame, hs = part.Size / 2 + Vector3.new(pad, pad, pad) })
		end
	end
	local function rotAbout(axis, ang) return CFrame.new(pivotW) * CFrame.fromAxisAngle(axis, ang) * CFrame.new(-pivotW) end
	local offenders = {}
	local total, worst, wPt, wDir = violation(rec, W0, pts, 1, floorY, clear, attackW, parts, offenders)
	if worst <= 0.02 then return CFrame.identity end
	-- the search scores a third of the points plus EVERY point that is offending now (a plain subsample can miss the
	-- few points at the very end of the shaft that are actually in the floor)
	local spts = {}
	for idx = 1, #pts, 3 do table.insert(spts, pts[idx]) end
	for _, q in ipairs(offenders) do table.insert(spts, q) end
	-- fast path: nudge the worst offender out by turning about the hand
	local Rw = CFrame.identity
	for _ = 1, 4 do
		if worst <= 0.02 or not wPt then break end
		local r = wPt - pivotW
		if r.Magnitude < 0.3 then break end
		local k = r:Cross(wDir)
		if k.Magnitude < 0.25 * r.Magnitude then break end
		Rw = rotAbout(k.Unit, math.min(worst / k.Magnitude, 0.35)) * Rw
		total, worst, wPt, wDir = violation(rec, Rw * W0, pts, 1, floorY, clear, attackW, parts)
	end
	if worst <= 0.02 then return T:Inverse() * Rw * T end
	-- conflicting constraints (out of the floor = into the body, or the other way): search turns about the hand and keep
	-- the smallest one with the least overlap
	local TURN_COST = 0.6                            -- studs of overlap a radian of turn is worth: prefer small corrections
	local function score(R)
		local tot, wst = violation(rec, R * W0, spts, 1, floorY, clear, attackW, parts)
		local _, ang = R:ToAxisAngle()
		return wst + tot * 0.002 + math.abs(ang) * TURN_COST, wst
	end
	local best, bestScore = CFrame.identity, score(CFrame.identity)
	local sRw = score(Rw)
	if sRw < bestScore then best, bestScore = Rw, sRw end
	for _, ax in ipairs(GUARD_AXES) do
		local axW = T:VectorToWorldSpace(ax)
		for _, ang in ipairs(GUARD_ANGLES) do
			local R = rotAbout(axW, ang)
			local v, wst = score(R)
			if v < bestScore then best, bestScore = R, v end
			if wst <= 0.02 then break end               -- clear at this angle: larger turns on this axis only cost more
		end
	end
	return T:Inverse() * best * T          -- the correction, in UpperTorso space (applied on the left of Ht)
end

-- tilt the scythe about a point (UpperTorso space, e.g. where the shaft rests on the shoulder) so the blade's POINT
-- sits exactly `gap` above the floor directly under it; weight blends the correction in
local function snapTip(rec, Ht, pivotT, gap, weight)
	local tipH = rec.tipH
	if not (tipH and rec.torso) or weight <= 0.001 then return Ht end
	local char = rec.char
	local hrp, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
	if not (hrp and hum) then return Ht end
	local footY = hrp.Position.Y - hrp.Size.Y / 2 - hum.HipHeight
	guardParams.FilterDescendantsInstances = { char, rec.sparkPart }
	local T = rec.torso.CFrame
	local pivotW = T * pivotT
	local fix = rec.axisFix or CFrame.identity
	for _ = 1, 3 do
		local tipW = (T * Ht * fix) * tipH
		local top = math.max(pivotW.Y, tipW.Y) + 2
		local hit = workspace:Raycast(Vector3.new(tipW.X, top, tipW.Z), Vector3.new(0, tipW.Y - top - 6, 0), guardParams)
		if not hit or hit.Position.Y > footY + 1.5 then return Ht end
		local delta = tipW.Y - (hit.Position.Y + gap)
		if math.abs(delta) < 0.005 then break end
		local r = tipW - pivotW
		local k = r:Cross(Vector3.yAxis)
		if k.Magnitude < 0.3 then break end
		local ang = math.clamp(-delta / k.Magnitude, -0.3, 0.3) * weight
		local Rw = CFrame.new(pivotW) * CFrame.fromAxisAngle(k.Unit, ang) * CFrame.new(-pivotW)
		Ht = (T:Inverse() * Rw * T) * Ht
	end
	return Ht
end

local function setScythe(rec, weld, rel, Ht, pivotLocal, clear, attackW)
	-- place the real tool so its Handle sits at Ht (UpperTorso space): C1 = (rel^-1 * Ht)^-1 * C0
	Ht = Ht * (rec.axisFix or CFrame.identity)
	local D = CFrame.identity
	if pivotLocal then
		D = guard(rec, Ht, pivotLocal, clear or 0, attackW)
		if rec.prevD then D = rec.prevD:Lerp(D, 0.55) end      -- smoothed frame to frame: corrections never jump
		rec.prevD = D
		Ht = D * Ht
	end
	weld.C1 = (rel:Inverse() * Ht):Inverse() * weld.C0      -- provisional; re-done after the arm is posed (finishWeld)
	rec.lastHt = Ht
	rec.pendingWeld = weld
	return D
end

-- ===================================================================== hits, impacts, shake, input
local CollectionService = game:GetService("CollectionService")
local VFX = RS:WaitForChild("ScytheVFX")
local function burstAt(template, cf, life)
	local p = ghostPart(workspace, Vector3.new(1, 1, 1)); p.CFrame = cf
	local att = template:Clone(); att.Parent = p
	for _, e in ipairs(att:GetDescendants()) do
		if e:IsA("ParticleEmitter") then e:Emit(e:GetAttribute("EmitCount") or 10) end
	end
	task.delay(life or 2.2, function() p:Destroy() end)
end
-- ---- wind-style slashes. While a strike is live the blade's POINT is sampled every frame; each ~150 degrees of sweep
-- (or the end of the strike) the circle through those samples is fitted and the WindSlash crescents are emitted lying
-- in that plane, centred on the swing, sized to its radius, bright head at the end of the swing. Same recipe as the
-- wind: near-black + LightEmission 1 + high Brightness, flat VelocityPerpendicular sprites, layered jobs.
local SLASH_EVERY = math.rad(150)
local function emitSlash(pts, frame, gripL)      -- pts in the wielder's root space (the lunge would smear world samples)
	local n = #pts
	if n < 2 then return end
	-- the middle point is taken halfway along the PATH (not halfway in time - the blade often hangs at the end)
	local total, acc = 0, {}
	for i = 2, n do total += (pts[i] - pts[i - 1]).Magnitude; acc[i] = total end
	local mid = 2
	for i = 2, n do if acc[i] >= total / 2 then mid = i; break end end
	local A, B, C = pts[1], pts[mid], pts[n]
	local ab, ac = B - A, C - A
	local nrm = ab:Cross(ac)
	local center, r, w
	if nrm.Magnitude > 1e-3 then
		center = A + (nrm:Cross(ab) * ac:Dot(ac) + ac:Cross(nrm) * ab:Dot(ab)) / (2 * nrm:Dot(nrm))
		r = (A - center).Magnitude
		w = (B - A):Cross(C - B).Unit
	end
	if not center or r < 2 or r > 30 then
		-- a short or uneven arc (a chop, a hook) won't fit a circle: centre the crescent on the hands instead, so
		-- EVERY swing still gets its slash
		if not gripL then return end
		center = gripL
		local n2 = (A - center):Cross(C - center)
		w = n2.Magnitude > 1e-3 and n2.Unit or Vector3.yAxis
		r = math.clamp((C - center).Magnitude, 3, 12)
	end
	-- part frame: up = -(sweep axis) so the crescent's own clockwise sweep matches the blade; -Z = the swing's end
	local Y = -w
	local Z = -(C - center).Unit
	local X = Y:Cross(Z)
	local p = ghostPart(workspace, Vector3.new(0.2, 0.2, 0.2))
	p.CFrame = frame * CFrame.fromMatrix(center, X, Y)
	local att = VFX.WindSlash:Clone(); att.Parent = p
	for _, e in ipairs(att:GetChildren()) do
		if e:IsA("ParticleEmitter") then
			local k = {}
			for _, kp in ipairs(e.Size.Keypoints) do table.insert(k, NumberSequenceKeypoint.new(kp.Time, kp.Value * r)) end
			e.Size = NumberSequence.new(k)
			e:Emit(e:GetAttribute("EmitCount") or 1)
		end
	end
	task.delay(0.9, function() p:Destroy() end)
end
local function slashTrack(rec, atk, atAt, ae, tipW, gripW)
	if rec.slAt ~= atAt then rec.slAt, rec.slPts, rec.slAng, rec.slPrev, rec.slDone = atAt, {}, 0, nil, false end
	local root = rec.char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local frame = root.CFrame
	local tip, grip = frame:PointToObjectSpace(tipW), frame:PointToObjectSpace(gripW)
	local win = atk.trail
	if ae >= win[1] and ae <= win[2] then
		local v = tip - grip
		if rec.slPrev and v.Magnitude > 0.5 and rec.slPrev.Magnitude > 0.5 then
			rec.slAng += math.acos(math.clamp(v.Unit:Dot(rec.slPrev.Unit), -1, 1))
		end
		rec.slPrev = v
		local last = rec.slPts[#rec.slPts]
		if not last or (tip - last).Magnitude > 0.25 then table.insert(rec.slPts, tip) end   -- only where the blade moved
		if rec.slAng >= SLASH_EVERY then
			emitSlash(rec.slPts, frame, grip)
			rec.slPts, rec.slAng, rec.slDone = { tip }, 0, true
		end
	elseif ae > win[2] and rec.slPts and #rec.slPts >= 2 then
		-- the rest of the strike: a full crescent if nothing was drawn yet, otherwise only a sizeable leftover arc
		if rec.slAng >= (rec.slDone and math.rad(90) or math.rad(8)) then emitSlash(rec.slPts, frame, grip) end
		rec.slDone = false
		rec.slPts, rec.slAng = {}, 0
	end
end

-- ---- getting hit. The server stamps the victim (ScytheHitAt/Dir/Power/Up/Heavy) and tags it ScytheHit; every client
-- then plays, for that victim:
--   * the impact: wind-style dark shock ring facing the attacker, a dark swirl, a crimson/white flash, crimson cut
--     streaks, and dark shards + sparks thrown the way the blow goes (ReplicatedStorage.ScytheVFX.ImpactHit)
--   * the "collision": the torso and head snap back away from the blow and recover (additive joint Transforms, R15 or
--     R6), and the body flashes crimson (a Highlight)
--   * the victim's OWN client pushes its character (the server can't push a player-owned body) and shakes its camera
local trauma = 0          -- camera shake amount for the local player (decays in ScytheShake below)
local reactions = {}
local function impactAt(model, dir, heavy)
	local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if not torso then return end
	local pos = torso.Position - dir * (torso.Size.Z * 0.5 + 0.15) + Vector3.new(0, 0.2, 0)
	local up = -dir
	local right = Vector3.yAxis:Cross(up)
	right = right.Magnitude > 0.1 and right.Unit or Vector3.xAxis
	local p = ghostPart(workspace, Vector3.new(0.2, 0.2, 0.2))
	p.CFrame = CFrame.fromMatrix(pos, right, up)
	local att = VFX.ImpactHit:Clone(); att.Parent = p
	for _, e in ipairs(att:GetChildren()) do
		if e:IsA("ParticleEmitter") then e:Emit((heavy and e:GetAttribute("EmitHeavy")) or e:GetAttribute("EmitCount") or 4) end
	end
	task.delay(1.2, function() p:Destroy() end)
end
local function flashBody(model, heavy)
	local hl = Instance.new("Highlight")
	hl.Adornee = model; hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.FillColor = Color3.fromRGB(200, 10, 35); hl.OutlineColor = Color3.fromRGB(255, 235, 240)
	hl.FillTransparency = 0.25; hl.OutlineTransparency = 0.1
	hl.Parent = workspace
	local t0, life = os.clock(), heavy and 0.3 or 0.2
	local con
	con = RunService.RenderStepped:Connect(function()
		local k = math.clamp((os.clock() - t0) / life, 0, 1)
		hl.FillTransparency = 0.25 + 0.75 * k; hl.OutlineTransparency = 0.1 + 0.9 * k
		if k >= 1 then con:Disconnect(); hl:Destroy() end
	end)
end
local function reactJoint(model, names)
	for _, n in ipairs(names) do
		local j = model:FindFirstChild(n, true)
		if j and j:IsA("Motor6D") then return { joint = j, frame = j.C0.Rotation, frameInv = j.C0.Rotation:Inverse() } end
		if j and j:IsA("AnimationConstraint") and j.Attachment0 then
			local f = j.Attachment0.CFrame.Rotation
			return { joint = j, frame = f, frameInv = f:Inverse() }
		end
	end
end
-- moving the local victim the way the server says (push, pull, launch, float, slam): a short forced velocity, then
-- optionally hanging in the air (move.hold) for the air combo. (A Humanoid on the ground brakes a plain impulse.)
local function applyMove(root, move)
	-- a new move replaces the previous one (a float still holding the body would fight a slam)
	for _, old in ipairs(root:GetChildren()) do if old.Name == "ScytheMove" then old:Destroy() end end
	local att = Instance.new("Attachment"); att.Name = "ScytheMove"; att.Parent = root
	local lv = Instance.new("LinearVelocity"); lv.Attachment0 = att; lv.MaxForce = 1e6
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VectorVelocity = move.vel
	lv.Parent = root
	task.delay(move.dur, function()
		if move.hold and move.hold > 0 and lv.Parent then
			lv.VectorVelocity = (typeof(move.holdVel) == "Vector3") and move.holdVel or Vector3.zero
			task.delay(move.hold, function() lv:Destroy(); att:Destroy() end)
		else
			lv:Destroy(); att:Destroy()
		end
	end)
end
-- stunned: a dark wind ring (with a crimson edge) spinning over the head for the stun's length
local function stunMark(model, secs)
	local head = model:FindFirstChild("Head")
	if not head then return end
	local att = Instance.new("Attachment"); att.Position = Vector3.new(0, head.Size.Y * 0.5 + 0.9, 0); att.Parent = head
	local e = emitter(att, { Texture = "rbxassetid://7216847514", Color = CS(Color3.fromRGB(14, 14, 14)), LightEmission = 1, Brightness = 10,
		LightInfluence = 0, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01), Size = NS(0, 1.6, 1, 2.2), Transparency = NS(0, 1, 0.3, 0.45, 1, 1),
		Lifetime = NumberRange.new(0.5, 0.6), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(500, 600) })
	local e2 = emitter(att, { Texture = "rbxassetid://8047533775", Color = CS(Color3.fromRGB(90, 4, 18)), LightEmission = 1, Brightness = 4,
		LightInfluence = 0, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01), Size = NS(0, 1.3, 1, 1.5), Transparency = NS(0, 1, 0.3, 0.4, 1, 1),
		Lifetime = NumberRange.new(0.4), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-500, -400) })
	e.Rate, e2.Rate = 7, 5
	task.delay(secs, function() e.Rate, e2.Rate = 0, 0; task.delay(0.7, function() att:Destroy() end) end)
end
-- every hit arrives as its own ScytheRemote "Hit" event (a tag removed and re-added in one frame never replicated,
-- so only the first hit on a player used to show)
local function onHit(model, dir, heavy, move)
	if not (model and model.Parent) or typeof(dir) ~= "Vector3" or dir.Magnitude < 0.1 then return end
	dir = dir.Unit
	heavy = heavy == true
	impactAt(model, dir, heavy)
	flashBody(model, heavy)
	local r = reactions[model] or {}
	r.t0, r.dir, r.heavy, r.twist = os.clock(), dir, heavy, (math.random() < 0.5) and -1 or 1
	r.torso = r.torso or reactJoint(model, { "Waist", "RootJoint" })
	r.neck = r.neck or reactJoint(model, { "Neck" })
	reactions[model] = r
	if type(move) == "table" and move.stun then stunMark(model, move.stun) end
	if model == LOCAL.Character then
		local root = model:FindFirstChild("HumanoidRootPart")
		if root and type(move) == "table" and typeof(move.vel) == "Vector3" then applyMove(root, move) end
		trauma = math.min(1, trauma + (heavy and 0.55 or 0.35))
	end
end
Remote.OnClientEvent:Connect(function(what, ...)
	if what == "Hit" then onHit(...) end
end)

-- the flinch: snap away from the blow in ~0.05 s, then settle back over ~0.4 s (a little overshoot), head whips after
local function flinchCurve(e)
	if e < 0.05 then return smooth(e / 0.05) end
	local k = (e - 0.05) / 0.4
	if k >= 1 then return 0 end
	return (1 - smooth(k)) * (1 + 0.15 * math.sin(k * math.pi))
end
local function writeAdd(jr, rotP, w)
	local j = jr.joint
	if not j.Parent then return end
	local base = j.Transform
	if jr.written and base:FuzzyEq(jr.written, 1e-4) then base = jr.base end
	local new = (jr.frameInv * CFrame.identity:Lerp(rotP, w) * jr.frame) * base
	j.Transform = new; jr.base, jr.written = base, new
end
RunService.PreSimulation:Connect(function()
	for model, r in pairs(reactions) do
		local e = os.clock() - r.t0
		if not model.Parent or e > 0.6 then
			for _, jr in ipairs({ r.torso, r.neck }) do
				if jr and jr.written and jr.joint.Parent and jr.joint.Transform:FuzzyEq(jr.written, 1e-4) then jr.joint.Transform = jr.base end
				if jr then jr.written = nil end
			end
			reactions[model] = nil
		else
			for _, pr in ipairs({ { r.torso, 1, 0 }, { r.neck, 0.7, 0.03 } }) do
				local jr = pr[1]
				if jr and jr.joint.Part0 then
					local parentCF = jr.joint.Part0.CFrame
					local d = parentCF:VectorToObjectSpace(r.dir)
					local axis = Vector3.yAxis:Cross(Vector3.new(d.X, 0, d.Z))
					if axis.Magnitude > 1e-3 then
						local amp = math.rad((r.heavy and 30 or 18) * pr[2])
						local c = flinchCurve(math.max(0, e - pr[3]))
						local rot = CFrame.fromAxisAngle(axis.Unit, amp) * CFrame.Angles(0, math.rad(8 * r.twist * pr[2]), 0)
						writeAdd(jr, rot, c)
					end
				end
			end
		end
	end
end)

-- camera shake for the local wielder (roll + position only, after the camera; trauma decays)
RunService:BindToRenderStep("ScytheShake", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if trauma <= 0 then return end
	trauma = math.max(0, trauma - dt * 2.5)
	local k = trauma * trauma; local t = os.clock() * 40
	local cam = workspace.CurrentCamera
	cam.CFrame = cam.CFrame * CFrame.new(math.noise(t, 1) * 0.35 * k, math.noise(t, 2) * 0.35 * k, 0) * CFrame.Angles(0, 0, math.noise(t, 3) * 0.05 * k)
end)

attackEvents = function(rec, char, atk, atAt, ae)
	if rec.atAt ~= atAt then rec.atAt = atAt; rec.atFired = {} end
	local f = rec.atFired
	-- lunge (only the wielder's own client moves its character)
	if atk.lunge and ae >= atk.lunge.t and not f.lunge and Players:GetPlayerFromCharacter(char) == LOCAL then
		f.lunge = true
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then
			local att = Instance.new("Attachment"); att.Parent = root
			local lv = Instance.new("LinearVelocity"); lv.Attachment0 = att; lv.MaxForce = 1e6
			lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
			lv.PrimaryTangentAxis = Vector3.new(1, 0, 0); lv.SecondaryTangentAxis = Vector3.new(0, 0, 1)
			local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
			lv.PlaneVelocity = Vector2.new(look.Unit.X, look.Unit.Z) * atk.lunge.speed
			lv.RelativeTo = Enum.ActuatorRelativeTo.World; lv.Parent = root
			task.delay(atk.lunge.dur, function() lv:Destroy(); att:Destroy() end)
		end
	end
	-- the wielder's own client flies: rise with the launcher, drop with Downfall (hovering through the air combo is
	-- driven by ScytheAirUntil - see "flight" below)
	if Players:GetPlayerFromCharacter(char) == LOCAL and atk.rise and ae >= atk.rise.t and not f.rise then
		f.rise = true
		fly.riseUntil = os.clock() + atk.rise.dur
		fly.riseVel = Vector3.new(0, atk.rise.speed, 0)
	end
	for i, h in ipairs(atk.hits or {}) do
		if ae >= h.t and not f["hit" .. i] then
			f["hit" .. i] = true
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				if h.impact then      -- the slam: ground burst where the blade lands
					local hit = workspace:Raycast((root.CFrame * CFrame.new(1, 2, -6.5)).Position, Vector3.new(0, -12, 0))
					local pos = hit and hit.Position or (root.CFrame * CFrame.new(1, -3, -6.5)).Position
					burstAt(VFX.Impact, CFrame.new(pos))
				elseif h.sphere then  -- the spin: a dark shockwind ring at the feet each hit
					burstAt(VFX.SpinRing, root.CFrame * CFrame.new(0, -2.8, 0))
				end
			end
			if atk.shake and Players:GetPlayerFromCharacter(char) == LOCAL then trauma = math.min(1, trauma + atk.shake) end
		end
	end
end

local function watchStops(char)
	char:GetAttributeChangedSignal("ScytheStopAt"):Connect(function()
		trauma = math.min(1, trauma + ((char:GetAttribute("ScytheStopDur") or 0) > 0.08 and 0.3 or 0.18))
	end)
end
if LOCAL.Character then watchStops(LOCAL.Character) end
LOCAL.CharacterAdded:Connect(watchStops)

-- ---- input: M1, M2, or BOTH at once. A press waits COMBO_WINDOW for the other button; both = "LAUNCH" (Ascension on
-- the ground, Downfall in the air). Anything using M2 needs shift-lock. (The tool's own Activated is switched off -
-- ManualActivationOnly - so every attack comes through here.)
local lastHint = 0
local COMBO_WINDOW = 0.09
local pending
local function send(what)
	if (what == "M2" or what == "LAUNCH") and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
		if os.clock() - lastHint > 3 then
			lastHint = os.clock()
			pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Crimson Reaper", Text = "Turn on Shift Lock (press Shift) to use M2 and M1+M2.", Duration = 2.5 }) end)
		end
		return
	end
	local char = LOCAL.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	Remote:FireServer(what, hum ~= nil and hum.FloorMaterial == Enum.Material.Air)
end
UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	local kind = (input.UserInputType == Enum.UserInputType.MouseButton1 and "M1") or (input.UserInputType == Enum.UserInputType.MouseButton2 and "M2")
	if not kind then return end
	local char = LOCAL.Character
	if not (char and char:FindFirstChild(TOOL)) then return end
	if pending and pending.kind ~= kind and os.clock() - pending.t <= COMBO_WINDOW then
		pending.done = true
		pending = nil
		send("LAUNCH")
		return
	end
	local p = { kind = kind, t = os.clock() }
	pending = p
	task.delay(COMBO_WINDOW, function()
		if p.done then return end
		p.done = true
		if pending == p then pending = nil end
		send(p.kind)
	end)
end)

-- ===================================================================== flight + being juggled (local character only)
-- One controller for the wielder's own body: rise / drop (fly.rise*), else hover while the server's air window is open
-- (ScytheAirUntil - the whole air combo, not just one swing). And if THIS player is being juggled
-- (ScytheJuggleBy / ScytheJuggleUntil), it is carried in a spot just in front of the attacker until the combo ends.
local JUGGLE_OFFSET = CFrame.new(0, 0.6, -4.2)
local function ensure(root, name, make)
	local o = root:FindFirstChild(name)
	if not o then o = make(); o.Name = name; o.Parent = root end
	return o
end
local function drop(root, names) for _, n in ipairs(names) do local o = root:FindFirstChild(n); if o then o:Destroy() end end end
RunService.PreSimulation:Connect(function()
	local char = LOCAL.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local now = workspace:GetServerTimeNow()
	local juggledBy = char:GetAttribute("ScytheJuggleBy")
	local juggling = juggledBy and (char:GetAttribute("ScytheJuggleUntil") or 0) > now
	local aroot = juggling and workspace:FindFirstChild(juggledBy) and workspace[juggledBy]:FindFirstChild("HumanoidRootPart")
	if aroot then
		drop(root, { "ScytheFly", "ScytheFlyAtt" })
		local att = ensure(root, "ScytheJuggleAtt", function() return Instance.new("Attachment") end)
		local ap = ensure(root, "ScytheJuggle", function()
			local a = Instance.new("AlignPosition"); a.Mode = Enum.PositionAlignmentMode.OneAttachment
			a.Attachment0 = att; a.MaxForce = 1e6; a.Responsiveness = 45; return a
		end)
		ap.Position = (aroot.CFrame * JUGGLE_OFFSET).Position
		return
	end
	drop(root, { "ScytheJuggle", "ScytheJuggleAtt" })
	local vel
	if os.clock() < fly.riseUntil then vel = fly.riseVel
	elseif (char:GetAttribute("ScytheAirUntil") or 0) > now then vel = Vector3.zero end
	if vel then
		local att = ensure(root, "ScytheFlyAtt", function() return Instance.new("Attachment") end)
		local lv = ensure(root, "ScytheFly", function()
			local l = Instance.new("LinearVelocity"); l.Attachment0 = att; l.MaxForce = 1e6
			l.RelativeTo = Enum.ActuatorRelativeTo.World; return l
		end)
		lv.VectorVelocity = vel
	else
		drop(root, { "ScytheFly", "ScytheFlyAtt" })
	end
end)

-- ===================================================================== main loop
RunService.PreSimulation:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			local rec = recs[char] or newRec(char)
			local tool = char:FindFirstChild(TOOL)
			local sAt, dAt = char:GetAttribute("ScytheSummon"), char:GetAttribute("ScytheDesummon")

			-- events
			if tool and sAt and sAt ~= rec.seenS then
				rec.seenS = sAt
				if now - sAt < 1.0 then startSummon(rec, sAt, tool)
				else rec.state, rec.tool, rec.parts = "hold", tool, toolParts(tool); cacheGhost(rec, tool) end
			end
			if dAt and dAt ~= rec.seenD then
				rec.seenD = dAt
				-- an old de-summon (older than the latest summon) must not cancel the hold
				if dAt >= (sAt or 0) then
					if now - dAt < 0.8 and (rec.state == "hold" or rec.state == "summon") then startDesummon(rec, dAt) else rec.state = "none" end
				end
			end
			if rec.state == "hold" and not tool then rec.state = "none" end
			-- equipped but the summon hasn't started yet (its attribute is a frame or two behind the tool): Roblox shows
			-- the scythe in its default grip, hanging through the floor - keep it hidden until the summon takes over
			if tool and rec.state == "none" then
				rec.waitSince = rec.waitSince or now
				if now - rec.waitSince < 1 then
					for _, p in ipairs(tool:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end
				end
			else
				rec.waitSince = nil
			end

			local weld, hand = gripWeld(char)
			local pose, armW = REST, 0
			local e = now - (rec.t0 or now)

			if rec.state == "summon" and tool and not weld then
				for _, p in ipairs(rec.parts or {}) do p.LocalTransparencyModifier = 1 end   -- grip weld not made yet
			end
			if rec.state == "summon" and tool and weld and hand and rec.torso then
				local P, rel = gripPointT(rec, weld, hand)
				local riftCF = CFrame.new(RIFT)
				-- arm: reach up to the rift, catch the scythe, bring it down to the idle rest
				if e < S.arrive then pose = lerpPose(rec.lastPose or REST, RAISED, seg(e, 0, S.raise))
				else pose = lerpPose(RAISED, IDLE, seg(e, S.arrive, S.settle)) end
				armW = math.min(1, rec.armW + dt * 6)
				-- scythe: spins out of the rift and flies into the raised hand, then settles on the shoulder
				local Ht
				if e < S.arrive then
					local s = seg(e, S.burst, S.arrive)
					local spin = CFrame.Angles(0, rad(720 * (1 - s)), 0)
					local air = handleAt(rec, RIFT, spin * R_AIR)
					Ht = air:Lerp(handleAt(rec, P, R_RAISED), s)
				else
					local k = seg(e, S.arrive, S.settle)
					Ht = handleAt(rec, P:Lerp(P_IDLE, k), R_RAISED:Lerp(R_IDLE, k))
				end
				if e >= S.arrive then
					guardSamples(rec, tool)
					local k = seg(e, S.arrive, S.settle)
					Ht = snapTip(rec, Ht, SHOULDER_TOP, 0, k)
					local D = setScythe(rec, weld, rel, Ht, rec.gl, -0.03)
					-- caught in the right hand, handed over to the left as it settles on the left shoulder
					local g = (D * Ht * CFrame.new(rec.gl)).Position
					rec.ikR, rec.ikRw, rec.ikL, rec.ikLw = g, 1 - k, g, k
				else
					guardSamples(rec, tool)
					setScythe(rec, weld, rel, Ht, rec.gl, 0.3)       -- flying in: keep it out of the floor and the body too
					rec.ikR, rec.ikRw, rec.ikL, rec.ikLw = nil, 0, nil, 0
				end
				local vis = seg(e, S.fade[1], S.fade[2])
				for _, p in ipairs(rec.parts) do p.LocalTransparencyModifier = 1 - vis end
				local smearOn = e >= S.smear[1] and e < S.smear[2]
				for _, sm in ipairs(rec.smears or {}) do sm.Rate = smearOn and (sm.Parent.Name == "Blade" and 260 or 160) or 0 end
				-- rift
				rec.rift.place(rec.torso.CFrame * riftCF * RIFT_TURN)
				local riftOn = e >= S.rift[1] and e < S.rift[2]
				rec.rift.vortex.Rate = riftOn and 150 or 0; rec.rift.core.Rate = riftOn and 60 or 0
				rec.rift.light.Brightness = (e > S.glint - 0.05 and e < S.glint + 0.3) and 7 or 0
				if e >= S.glint and not rec.fired.glint then rec.fired.glint = true; rec.rift.glint:Emit(2) end
				if e >= S.burst and not rec.fired.burst then rec.fired.burst = true; rec.rift.burst() end
				if e >= S.settle then
					rec.state = "hold"
					for _, sm in ipairs(rec.smears or {}) do sm.Rate = 0 end
					local fx = rec.fx; task.delay(1.2, function() if fx then fx:Destroy() end end); rec.fx = nil
				end

			elseif rec.state == "hold" and tool and weld and hand and rec.torso then
				local P, rel = gripPointT(rec, weld, hand)
				local v = char.PrimaryPart and char.PrimaryPart.AssemblyLinearVelocity or Vector3.zero
				local target = math.clamp(Vector3.new(v.X, 0, v.Z).Magnitude / RUN_SPEED_FOR_FULL, 0, 1)
				rec.run = (rec.run or 0) + (target - (rec.run or 0)) * math.min(1, dt * 8)
				local m = smooth(rec.run)
				armW = math.min(1, rec.armW + dt * 6)
				local holdPose = lerpPose(IDLE, RUN, m)
				local holdHt = handleAt(rec, P_IDLE:Lerp(P_RUN, m), R_IDLE:Lerp(R_RUN, m))
				holdHt = snapTip(rec, holdHt, SHOULDER_TOP, 0, 1 - m)   -- standing: the point rests exactly on the floor
				local holdGrip = (holdHt * CFrame.new(rec.gl)).Position
				rec.ikR, rec.ikRw, rec.ikL, rec.ikLw = nil, 0, holdGrip, 1
				guardSamples(rec, tool)
				local holdClear = -0.03 + (0.18 + 0.03) * m     -- standing: the point rests on the floor; running: it skims the floor at the bottom of each stride and lifts clear in between (a lower margin sinks: the run bob outpaces the one-frame-late guard)
				-- an attack in progress?
				local atAt, atIdx = char:GetAttribute("ScytheAttackAt"), char:GetAttribute("ScytheAttackIdx")
				-- dev: freeze the local wielder on attack ScytheDebugIdx at time ScytheDebugT (workspace attributes) for pose shots
				local dbgIdx = workspace:GetAttribute("ScytheDebugIdx")
				if dbgIdx and char == LOCAL.Character then atIdx, atAt = dbgIdx, now - (workspace:GetAttribute("ScytheDebugT") or 0) end
				local atk = atIdx and Motion.ATTACKS[atIdx]
				local ae = atAt and (now - atAt) or math.huge
				-- hitstop: the swing freezes for a few frames on contact (server stamps ScytheStopAt/Dur/Bank)
				local stAt, stDur = char:GetAttribute("ScytheStopAt"), char:GetAttribute("ScytheStopDur")
				if atAt and stAt and stDur and stAt >= atAt then
					ae -= (char:GetAttribute("ScytheStopBank") or 0) + math.clamp(now - stAt, 0, stDur)
				end
				if atk and ae >= 0 and ae < atk.dur then
					local apose, aHt, w = Motion.evaluate(atk, ae, rec.gl)
					pose = lerpPose(holdPose, apose, w)
					-- blend about the GRIP (not the Handle origin) so the gripping point moves straight between two places the
					-- hand can reach; the hand slides from the upper grip down to the low grip as the attack takes over
					local gB = rec.gl            -- ONE grip throughout: the shaft never slides through the hands (no telescoping)
					-- carry <-> attack goes through a READY stance: the shaft level across the chest with the blade pointing UP,
					-- halfway between the two grips and a little raised. Nothing hangs below the hands there, so the blade never
					-- swings through the floor, the shaft clears the head, and every point of the path is within arm's reach
					-- (a detour through an upright pose put the grip 3 studs over the shoulders; a straight turn dragged the
					-- hanging blade 2 studs into the floor).
					local Gh, Ga = holdHt * CFrame.new(rec.gl), aHt * CFrame.new(rec.gl)
					local Gr = CFrame.new((Gh.Position + Ga.Position) / 2 + Vector3.new(0, 0.6, -0.3)) * READY
					local Gb
					if w < 0.5 then
						local s1 = smooth(w * 2)
						-- lift the grip as the shaft comes off (or goes back onto) the shoulder, so the shaft rises OVER the head
						-- instead of sweeping through the back of it
						Gb = CFrame.new(Gh.Position:Lerp(Gr.Position, s1) + Vector3.new(0, 0.7 * math.sin(math.pi * s1), 0))
							* Gh.Rotation:Lerp(Gr.Rotation, math.min(1, s1 * 1.3))
					else
						local s2 = smooth(w * 2 - 1)
						Gb = CFrame.new(Gr.Position:Lerp(Ga.Position, s2)) * Gr.Rotation:Lerp(Ga.Rotation, s2)
					end
					local Hb = Gb * CFrame.new(-gB)
					local D = setScythe(rec, weld, rel, Hb, gB, holdClear + (0.35 - holdClear) * w, w)
					-- hands are solved onto the scythe's CURRENT (guarded) frame, so they stay on the shaft through the blends too
					-- the right hand comes in to the low grip; the left hand slides from its rest grip up to the upper attack grip
					if atk.oneHand then
						-- a one-handed twirl: the right hand holds the swing point the scythe spins round; the left lets go
						rec.ikR, rec.ikRw = (D * Hb * CFrame.new(rec.grMid)).Position, math.min(1, w * 2)
						rec.ikL, rec.ikLw = (D * Hb * CFrame.new(rec.gl)).Position, 1 - smooth(math.min(1, w * 1.5))
					else
						rec.ikR, rec.ikRw = (D * Hb * CFrame.new(rec.grR)).Position, math.min(1, w * 2)
						rec.ikL, rec.ikLw = (D * Hb * CFrame.new(rec.gl)).Position, 1
					end
					if rec.tipH and rec.lastHt then
						local Wf = rec.torso.CFrame * rec.lastHt
						slashTrack(rec, atk, atAt, ae, Wf * rec.tipH, Wf * gB)
					end
					attackEvents(rec, char, atk, atAt, ae)
				else
					pose = holdPose
					local Dh = setScythe(rec, weld, rel, holdHt, rec.gl, holdClear)
					rec.ikL = (Dh * holdHt * CFrame.new(rec.gl)).Position
				end
				for _, p in ipairs(rec.parts or {}) do p.LocalTransparencyModifier = 0 end
				local blade = tool:FindFirstChild("Blade")
				if blade then
					if not rec.sparks then rec.sparkPart, rec.sparks = makeSparks(workspace) end
					-- this frame's placement (the Blade part itself still shows last frame's)
					local low = (rec.lastHt and rec.tipH) and (rec.torso.CFrame * rec.lastHt * rec.tipH) or blade.CFrame * BLADE_TIP
					local params = RaycastParams.new(); params.FilterDescendantsInstances = { char }; params.FilterType = Enum.RaycastFilterType.Exclude
					local hit = workspace:Raycast(low + Vector3.new(0, 1, 0), Vector3.new(0, -2.5, 0), params)
					-- sparks only at the CONTACT phase: the point at the bottom of its bounce (within 0.12 of its skimming height)
					-- AND the wielder on the ground - the running bob lifts the point clear between strides, a jump lifts body
					-- and scythe off the floor, and neither should spark
					local onGround = hum.FloorMaterial ~= Enum.Material.Air
					local scraping = onGround and hit and (low.Y - hit.Position.Y) < holdClear + 0.12
					rec.scrapeGap = hit and (low.Y - hit.Position.Y) or nil
					if scraping then rec.sparkPart.CFrame = CFrame.new(hit.Position + Vector3.new(0, 0.1, 0)) end
					-- sparks only while running (the tip drags behind); none while standing in the idle
					local moving = Vector3.new(v.X, 0, v.Z).Magnitude > 2 and rec.run > 0.5
					scraping = scraping and moving
					rec.sparks.Rate = scraping and 80 or 0
					if scraping and math.random() < dt * 3 then rec.sparks:Emit(10) end
				end

			elseif rec.state == "desummon" and rec.torso then
				local hand2 = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
				local Pt = rec.fromHt
				if hand2 then
					local rel = rec.torso.CFrame:ToObjectSpace(hand2.CFrame)
					Pt = rel * CFrame.new(0, -0.25, 0)   -- roughly the grip point once the tool weld is gone
				end
				-- arm: lift the scythe overhead, throw it up into the rift, then fall back to rest
				if e < D.fly[2] then pose = lerpPose(rec.fromPose, RAISED, seg(e, 0, D.raise))
				else pose = lerpPose(RAISED, REST, seg(e, D.fly[2], D.rest)) end
				armW = (e < D.fly[2]) and 1 or (1 - seg(e, D.fly[2], D.rest))
				local Ht
				local inHand = handleAt(rec, Pt.Position, R_RAISED)
				if e < D.raise then Ht = rec.fromHt:Lerp(inHand, seg(e, 0, D.raise))
				else
					local s = seg(e, D.fly[1], D.fly[2])
					local spin = CFrame.Angles(0, rad(-720 * s), 0)
					Ht = inHand:Lerp(handleAt(rec, RIFT, spin * R_AIR), s)
				end
				if rec.ghost and rec.ghost.PrimaryPart then rec.ghost:PivotTo(rec.torso.CFrame * Ht) end
				local vis = 1 - seg(e, D.fade[1], D.fade[2])
				for _, p in ipairs(rec.ghostParts or {}) do p.LocalTransparencyModifier = 1 - vis end
				if rec.ghostSmear then rec.ghostSmear.Rate = (e > D.fly[1] and e < D.fade[2]) and 260 or 0 end
				rec.rift.place(rec.torso.CFrame * CFrame.new(RIFT) * RIFT_TURN)
				local riftOn = e >= D.rift[1] and e < D.rift[2]
				rec.rift.vortex.Rate = riftOn and 150 or 0; rec.rift.core.Rate = riftOn and 60 or 0
				rec.rift.light.Brightness = (e > D.burst - 0.1 and e < D.burst + 0.2) and 7 or 0
				if e >= D.burst and not rec.fired.burst then
					rec.fired.burst = true; rec.rift.burst(); rec.rift.glint:Emit(2)
					if rec.ghost then rec.ghost:Destroy(); rec.ghost = nil end
				end
				if e >= D.rest then
					rec.state = "none"
					local fx = rec.fx; task.delay(1.2, function() if fx then fx:Destroy() end end); rec.fx = nil
				end
			else
				armW = math.max(0, rec.armW - dt * 6)
				pose = rec.lastPose or REST
			end

			rec.armW = armW
			if rec.state ~= "none" then rec.lastPose = pose end
			if armW > 0.001 or rec.state ~= "none" then applyPose(rec, pose, armW)
			elseif rec.lastPose then rec.lastPose = nil end
			if rec.state == "hold" or rec.state == "summon" then
				if rec.ikR then applyIK(rec, "Right", rec.ikR, armW * (rec.ikRw or 1)) end
				if rec.ikL then applyIK(rec, "Left", rec.ikL, armW * (rec.ikLw or 1)) end
			end
			-- finishWeld: now that the arm's pose for this frame is final, weld the scythe to where the hand will really be
			local pw = rec.pendingWeld
			if pw and pw.Parent and rec.lastHt then
				local relF = handRelFK(rec)
				if relF then pw.C1 = (relF:Inverse() * rec.lastHt):Inverse() * pw.C0 end
			end
			rec.pendingWeld = nil
			if rec.state ~= "hold" and rec.state ~= "summon" then
				rec.ikR = nil
				rec.ikL = nil
				if rec.sparks then rec.sparks.Rate = 0 end
			end
		end
	end
	for char, rec in pairs(recs) do
		if not char.Parent then
			if rec.fx then rec.fx:Destroy() end
			if rec.ghostTemplate then rec.ghostTemplate:Destroy() end
			if rec.sparkPart then rec.sparkPart:Destroy() end
			if rec.addedCon then rec.addedCon:Disconnect() end
			recs[char] = nil
		end
	end
end)
