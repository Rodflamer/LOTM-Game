-- HandCannonClient: draws the twin hand cannons for EVERY character (R15) on this client.
--   holstered: each gun hangs on its hip (HolsterWeld from the server).
--   equip TwinHandCannons: both hands reach to the hips, pull the guns, spin them twice round the trigger finger,
--   then bring them up into a two-handed akimbo aim and hold it.
--   unequip: lower to the spin spot, one spin back, holster, let go.
-- How: every frame (PreSimulation, after the Animator) the gun's weld is re-pointed at the UpperTorso with the
-- gun's pose, and two-bone IK puts each hand on its gun's grip (scythe lesson: weld the weapon where the hand WILL be,
-- interpolate numbers, hold the key poses, keep every hand target within arm reach).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CS = game:GetService("CollectionService")

local TOOL = "TwinHandCannons"
local SIDES = { "Left", "Right" }

-- ===================================================================== timing (seconds)
local D_REACH, D_PULL, D_SPIN, D_PRESENT = 0.16, 0.2, 0.62, 0.2          -- draw
local H_LOWER, H_SPIN, H_STOW, H_RELEASE = 0.14, 0.34, 0.2, 0.16          -- holster
local DRAW_T = D_REACH + D_PULL + D_SPIN + D_PRESENT
local HOLS_T = H_LOWER + H_SPIN + H_STOW + H_RELEASE

-- ===================================================================== poses (UpperTorso space, for a 1.55-tall UpperTorso)
-- x right, y up, -z forward. Hands reach ~1.73 from the shoulder (0.71, 0.55, 0) on the reference avatar.
local SPIN_AT = Vector3.new(1.25, -0.4, -1.0)        -- right gun spins here (left mirrored)
local AIM_AT = Vector3.new(0.72, 0.05, -1.5)          -- right gun aimed here
local FWD, UP = Vector3.new(0, 0, -1), Vector3.new(0, 1, 0)
local function rotOf(muzzle, top)
	muzzle = muzzle.Unit; top = (top - muzzle * top:Dot(muzzle)).Unit
	return CFrame.fromMatrix(Vector3.zero, muzzle, top)
end
local SPIN_ROT = rotOf(FWD, UP)
local AIM_ROT = { Right = rotOf(Vector3.new(-0.06, 0.02, -1), Vector3.new(0.12, 1, 0)),   -- toe in slightly, cant out a touch
                  Left = rotOf(Vector3.new(0.06, 0.02, -1), Vector3.new(-0.12, 1, 0)) }

local function mirror(v, side) return side == "Left" and Vector3.new(-v.X, v.Y, v.Z) or v end
local function clamp01(a) return math.clamp(a, 0, 1) end
local function smooth(a) a = clamp01(a); return a * a * (3 - 2 * a) end
local function easeOut(a) a = clamp01(a); return 1 - (1 - a) ^ 3 end
local function easeOutQuad(a) a = clamp01(a); return 1 - (1 - a) ^ 2 end

-- ===================================================================== two-bone arm IK (from ScytheClient)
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
local POLE = { Right = Vector3.new(0.7, -1, 0.35), Left = Vector3.new(-0.7, -1, 0.35) }

-- absolute write on top of the Animator, remembering what we wrote so an un-animated joint can be given back
local function writeJoint(rec, j, target, w)
	local jr = rec.jr[j]; if not jr then jr = {}; rec.jr[j] = jr end
	local cur = j.Transform
	if jr.written and cur:FuzzyEq(jr.written, 1e-5) then cur = jr.base else jr.base = cur end
	local new = cur:Lerp(target, w)
	j.Transform = new; jr.written = new
end
local function releaseJoints(rec)
	for j, jr in pairs(rec.jr) do
		if j.Parent and jr.written and j.Transform:FuzzyEq(jr.written, 1e-5) then j.Transform = jr.base or CFrame.identity end
	end
	table.clear(rec.jr)
end
local function armIK(rec, side, targetT, w)
	if w <= 0.001 then return end
	if rec.arms[side] == nil then rec.arms[side] = buildArm(rec.char, side) or false end
	local arm = rec.arms[side]
	if not arm then return end
	local Rs, Re = ikSolve(arm, targetT, POLE[side])
	writeJoint(rec, arm.sh, Rs, w)
	writeJoint(rec, arm.el, Re, w)
	writeJoint(rec, arm.wr, CFrame.identity, w)
end

-- ===================================================================== per character
local recs = {}
local function getRec(char)
	local rec = recs[char]
	if rec then return rec end
	local ut = char:FindFirstChild("UpperTorso")
	if not ut then return nil end
	local guns = {}
	for _, side in ipairs(SIDES) do
		local g = char:FindFirstChild("HandCannon" .. side)
		local fr = g and g:FindFirstChild("Frame")
		local w = fr and fr:FindFirstChild("HolsterWeld")
		if not (w and w.Part0) then return nil end
		guns[side] = { model = g, weld = w, hip = w.Part0, holsterC0 = w.C0, grip = fr.GripPoint.Position }
	end
	rec = { char = char, ut = ut, guns = guns, arms = {}, jr = {}, mode = "holstered", t0 = 0, snap = {}, recoil = {} }
	recs[char] = rec
	char.AncestryChanged:Connect(function(_, parent) if not parent then recs[char] = nil end end)
	return rec
end

local function equipped(char)
	local t = char:FindFirstChild(TOOL)
	return t ~= nil and t:IsA("Tool")
end

-- gun CFrame (UpperTorso space) from where its grip is and how it is turned
local function gunAt(g, gripPos, rot) return CFrame.new(gripPos) * rot * CFrame.new(-g.grip) end
local function holsterInUT(rec, g)
	return rec.ut.CFrame:ToObjectSpace(g.hip.CFrame * g.holsterC0)
end
local function gripOf(g, cf) return cf * g.grip end

-- ===================================================================== shooting state (per character)
-- rec.recoil[side] = time of that gun's last shot; rec.aimAt = { pos = world target, t = time } turns the guns toward it
local RECOIL_UP, RECOIL_RISE, RECOIL_FALL = math.rad(30), 0.03, 0.2
local scheduleSounds                                       -- set in the VFX/sound section below
local function recoilOf(rec, side)
	local t0 = rec.recoil and rec.recoil[side]
	if not t0 then return 0 end
	local dt = os.clock() - t0
	if dt < 0 or dt > RECOIL_RISE + RECOIL_FALL then return 0 end
	if dt < RECOIL_RISE then return dt / RECOIL_RISE end
	return (1 - (dt - RECOIL_RISE) / RECOIL_FALL) ^ 2
end
local function aimRotFor(rec, side, gripP)
	local base = AIM_ROT[side]
	local a = rec.aimAt
	if not a then return base end
	local age = os.clock() - a.t
	local w = age < 0.7 and 1 or (1 - (age - 0.7) / 0.4)
	if w <= 0 then rec.aimAt = nil; return base end
	local dir = rec.ut.CFrame:PointToObjectSpace(a.pos) - gripP
	if dir.Magnitude < 1 then return base end
	dir = dir.Unit
	if dir.Z > -0.2 then return base end                       -- target behind: keep the normal aim
	local muzzle = base.XVector:Lerp(dir, w)
	return rotOf(muzzle, Vector3.new(side == "Right" and 0.12 or -0.12, 1, 0))
end

-- returns (gunCF in UT space or nil = holstered, hand weight)
local function poseDraw(rec, side, g, t, k)
	local spinP, aimP = mirror(SPIN_AT, side) * k, mirror(AIM_AT, side) * k
	local hol = rec.snap[side] or holsterInUT(rec, g)
	if t < D_REACH and not rec.fromHand then
		-- hand goes to the grip on the hip, gun still holstered
		return nil, smooth(t / D_REACH), gripOf(g, holsterInUT(rec, g))
	end
	t -= D_REACH
	if t < D_PULL then
		local a = easeOut(t / D_PULL)
		local spin = gunAt(g, spinP, SPIN_ROT)
		-- lift straight up out of the holster first, then swing forward
		local lifted = hol + Vector3.new(0, 0.35 * k, 0)
		local cf = a < 0.35 and hol:Lerp(lifted, a / 0.35) or lifted:Lerp(spin, (a - 0.35) / 0.65)
		return cf, 1
	end
	t -= D_PULL
	if t < D_SPIN then
		local a = t / D_SPIN
		local th = 4 * math.pi * easeOutQuad(a)                      -- two turns, muzzle down-and-back first
		local bob = Vector3.new(0, 0.06 * k * math.sin(a * math.pi), 0)
		return gunAt(g, spinP + bob, SPIN_ROT * CFrame.Angles(0, 0, th)), 1
	end
	t -= D_SPIN
	local a = smooth(t / D_PRESENT)
	local breathe = Vector3.new(0, 0.015 * k * math.sin(os.clock() * 2.2 + (side == "Left" and 1.3 or 0)), 0)
	local kick = recoilOf(rec, side)
	local gp = aimP + breathe + Vector3.new(0, 0.06 * k * kick, 0.24 * k * kick)      -- kicks back and up
	local rot = aimRotFor(rec, side, gp) * CFrame.Angles(0, 0, RECOIL_UP * kick)      -- muzzle flips up (+ about the side axis)
	local from, to = gunAt(g, spinP, SPIN_ROT), gunAt(g, gp, rot)
	return from:Lerp(to, a), 1
end

local function poseHolster(rec, side, g, t, k)
	local spinP = mirror(SPIN_AT, side) * k
	local start = rec.snap[side]
	local spin0 = gunAt(g, spinP, SPIN_ROT)
	if t < H_LOWER then
		return (start or spin0):Lerp(spin0, smooth(t / H_LOWER)), 1
	end
	t -= H_LOWER
	if t < H_SPIN then
		local th = -2 * math.pi * easeOutQuad(t / H_SPIN)             -- one turn back
		return gunAt(g, spinP, SPIN_ROT * CFrame.Angles(0, 0, th)), 1
	end
	t -= H_SPIN
	local hol = holsterInUT(rec, g)
	if t < H_STOW then
		local a = smooth(t / H_STOW)
		local above = hol + Vector3.new(0, 0.35 * k, 0)
		local cf = a < 0.65 and spin0:Lerp(above, a / 0.65) or above:Lerp(hol, (a - 0.65) / 0.35)
		return cf, 1
	end
	t -= H_STOW
	return nil, 1 - smooth(t / H_RELEASE), gripOf(g, hol)
end

local function step(rec, now)
	local eq = equipped(rec.char)
	local want = eq and "draw" or "holster"
	if (rec.mode == "holstered" and eq) or ((rec.mode == "draw" or rec.mode == "aim") and not eq) or (rec.mode == "holster" and eq) then
		-- snapshot where the guns are now so the new move starts from there
		rec.fromHand = rec.mode ~= "holstered" and rec.mode ~= "holster" or (rec.mode == "holster" and (now - rec.t0) < HOLS_T - H_RELEASE)
		for _, side in ipairs(SIDES) do
			local g = rec.guns[side]
			rec.snap[side] = (g.weld.Part0 == rec.ut) and g.weld.C0 or nil
		end
		if want == "draw" and not rec.snap.Left then rec.fromHand = false end
		rec.mode = want; rec.t0 = now
		if scheduleSounds then scheduleSounds(rec, want) end
	end
	local t = now - rec.t0
	-- dev tool: workspace attribute HandCannonDebugT freezes an equipped character on that frame of the draw
	local dbg = workspace:GetAttribute("HandCannonDebugT")
	if dbg and eq then rec.mode = "draw"; rec.fromHand = false; rec.snap = {}; t = dbg; rec.t0 = now - dbg end
	if rec.mode == "holster" and t >= HOLS_T then
		rec.mode = "holstered"
		for _, side in ipairs(SIDES) do local g = rec.guns[side]; g.weld.Part0 = g.hip; g.weld.C0 = g.holsterC0 end
		releaseJoints(rec)
	end
	if rec.mode == "holstered" then return end
	if rec.mode == "draw" and t >= DRAW_T then rec.mode = "aim" end

	local k = rec.ut.Size.Y / 1.551
	for _, side in ipairs(SIDES) do
		local g = rec.guns[side]
		local tt = rec.mode == "aim" and DRAW_T + 1 or t
		local cf, w, handAt
		if rec.mode == "holster" then cf, w, handAt = poseHolster(rec, side, g, tt, k)
		else
			if rec.fromHand then tt += D_REACH end
			cf, w, handAt = poseDraw(rec, side, g, tt, k)
		end
		if cf then
			if g.weld.Part0 ~= rec.ut then g.weld.Part0 = rec.ut end
			g.weld.C0 = cf
			armIK(rec, side, gripOf(g, cf), w)
		else
			if g.weld.Part0 ~= g.hip then g.weld.Part0 = g.hip; g.weld.C0 = g.holsterC0 end
			armIK(rec, side, handAt, w)
		end
	end
end

local function characters()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	for _, m in ipairs(CS:GetTagged("HandCannonRig")) do table.insert(list, m) end
	return list
end

RunService.PreSimulation:Connect(function()
	local now = os.clock()
	for _, char in ipairs(characters()) do
		local rec = getRec(char)
		if rec and rec.char.Parent then
			local ok, err = pcall(step, rec, now)
			if not ok then warn("HandCannonClient:", err) end
		end
	end
end)

-- ===================================================================== VFX + sound (client-only, every client draws every shot)
-- Emitter and Sound templates live in ReplicatedStorage.HandCannonVFX (Muzzle / Impact attachments, Sounds folder).
-- Each emitter has an EmitCount attribute (the place's convention); an attachment's -Z is the direction things fly.
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Store = game:GetService("ReplicatedStorage")
local VFX = Store:WaitForChild("HandCannonVFX", 30)
local PURPLE, LILAC, WHITE = Color3.fromRGB(150, 60, 255), Color3.fromRGB(215, 170, 255), Color3.new(1, 1, 1)
local BOLT_SPEED, BOLT_LEN = 520, 7
local fxFolder = workspace:FindFirstChild("HandCannonFX") or Instance.new("Folder")
fxFolder.Name = "HandCannonFX"; fxFolder.Parent = workspace
-- preload the sounds and textures so the first shot is not silent (a freshly cloned Sound is not loaded yet)
if VFX then task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(VFX:GetDescendants()) end) end) end

local function holder(cf)
	local p = Instance.new("Part")
	p.Size = Vector3.one * 0.2; p.CFrame = cf; p.Transparency = 1; p.Anchored = true
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = fxFolder
	return p
end
local function scaleNS(ns, k)
	local kp = {}
	for _, p in ipairs(ns.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k)) end
	return NumberSequence.new(kp)
end
local function burst(name, cf, k, life)
	local tpl = VFX and VFX:FindFirstChild(name)
	if not tpl then return end
	local h = holder(cf)
	local att = tpl:Clone(); att.Parent = h
	for _, e in ipairs(att:GetChildren()) do
		if e:IsA("ParticleEmitter") then
			if k ~= 1 then e.Size = scaleNS(e.Size, k) end
			e:Emit(e:GetAttribute("EmitCount") or 1)
		end
	end
	local light = Instance.new("PointLight"); light.Color = PURPLE; light.Brightness = 6; light.Range = 12 * k; light.Parent = h
	TweenService:Create(light, TweenInfo.new(0.1), { Brightness = 0 }):Play()
	Debris:AddItem(h, life or 1)
	return h
end
local function playSound(name, parent, lo, hi)
	local tpl = VFX and VFX:FindFirstChild("Sounds") and VFX.Sounds:FindFirstChild(name)
	if not (tpl and parent and parent.Parent) then return end
	local snd = tpl:Clone()
	snd.PlaybackSpeed = (lo or 1) + math.random() * ((hi or lo or 1) - (lo or 1))
	snd.Parent = parent; snd:Play()
	Debris:AddItem(snd, 5)
end

scheduleSounds = function(rec, mode)
	local t0 = rec.t0
	local function at(dt, fn) task.delay(dt, function() if rec.t0 == t0 and rec.char.Parent then pcall(fn) end end) end
	local gR, gL = rec.guns.Right.model:FindFirstChild("Frame"), rec.guns.Left.model:FindFirstChild("Frame")
	local function both(name, lo, hi) playSound(name, gR, lo, hi); playSound(name, gL, (lo or 1) * 0.96, (hi or 1) * 0.96) end
	if mode == "draw" then
		if not rec.fromHand then at(D_REACH * 0.8, function() both("Draw", 1.0, 1.08) end) end
		local s0 = (rec.fromHand and 0 or D_REACH) + D_PULL
		at(s0, function() both("SpinRatchet", 1.0, 1.1) end)
		at(s0 + 0.04, function() both("Whoosh", 1.05, 1.15) end)
		at(s0 + D_SPIN * 0.32, function() both("Whoosh", 0.95, 1.05) end)
	else
		at(H_LOWER, function() both("SpinRatchet", 0.95, 1.05); both("Whoosh", 1.0, 1.1) end)
		at(H_LOWER + H_SPIN + H_STOW * 0.6, function() both("Draw", 0.82, 0.9) end)
	end
end

local function impact(pos, normal, victim, k)
	local h = burst("Impact", CFrame.lookAt(pos, pos + normal), math.max(k, 0.85), 0.8)
	if h then
		local name = victim and "ImpactBody" or (math.random() < 0.5 and "ImpactMetal" or "ImpactHard")
		playSound(name, h, 0.95, 1.1)
	end
	if victim then
		local hl = Instance.new("Highlight")
		hl.FillColor = PURPLE; hl.OutlineColor = WHITE; hl.FillTransparency = 0.35; hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Parent = victim
		TweenService:Create(hl, TweenInfo.new(0.18), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
		Debris:AddItem(hl, 0.2)
	end
end

-- a glowing bolt (Beam between a head and a tail attachment) that flies to the target; the impact plays on arrival
local function bolt(from, to, k, onArrive)
	local L = (to - from).Magnitude
	if L < 0.5 then if onArrive then onArrive() end; return end
	local dir = (to - from) / L
	local h = holder(CFrame.new(from))
	local head, tail = Instance.new("Attachment"), Instance.new("Attachment")
	head.Parent = h; tail.Parent = h
	local core = Instance.new("Beam")
	core.Attachment0 = tail; core.Attachment1 = head; core.FaceCamera = true; core.Segments = 1
	core.LightEmission = 1; core.LightInfluence = 0; core.Brightness = 6
	core.Color = ColorSequence.new(PURPLE, WHITE)
	core.Width0 = 0.02; core.Width1 = 0.22 * k
	core.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.15), NumberSequenceKeypoint.new(1, 0) })
	core.Parent = h
	local glow = core:Clone(); glow.Width1 = 0.6 * k; glow.Width0 = 0.05; glow.Color = ColorSequence.new(PURPLE)
	glow.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.55) }); glow.Parent = h
	local t0, arrived = os.clock(), false
	local conn
	conn = RunService.Heartbeat:Connect(function()
		local d = (os.clock() - t0) * BOLT_SPEED
		local hd = math.min(d, L)
		local tl = math.clamp(d - BOLT_LEN, 0, L)
		head.WorldPosition = from + dir * hd
		tail.WorldPosition = from + dir * tl
		if not arrived and d >= L then arrived = true; if onArrive then pcall(onArrive) end end
		if tl >= L - 0.01 then conn:Disconnect(); h:Destroy() end
	end)
	Debris:AddItem(h, 2)
end

local function drawShot(rec, side, origin, hitPos, hitNormal, victim)
	local g = rec and rec.guns[side]
	local muzzle = g and g.model:FindFirstChild("Frame") and g.model.Frame:FindFirstChild("Muzzle")
	local from = muzzle and muzzle.WorldPosition or origin
	local dir = (hitPos - from)
	dir = dir.Magnitude > 0.01 and dir.Unit or Vector3.zAxis
	local k = rec and rec.ut.Size.Y / 1.551 or 1
	local h = burst("Muzzle", CFrame.lookAt(from, from + dir), k, 1)
	if h then playSound("Shot" .. math.random(1, 3), h, 0.86, 0.96) end
	bolt(from + dir * 0.3 * k, hitPos, k, function() impact(hitPos, hitNormal, victim, k) end)
end

-- small camera kick for the shooter only (position + roll, never pitch/yaw - the camera reads its own look vector)
local trauma = 0
RunService:BindToRenderStep("HandCannonShake", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if trauma <= 0 then return end
	local s2 = trauma * trauma
	local cam = workspace.CurrentCamera
	cam.CFrame = cam.CFrame * CFrame.new((math.random() - 0.5) * 0.12 * s2, (math.random() - 0.5) * 0.12 * s2, 0)
		* CFrame.Angles(0, 0, (math.random() - 0.5) * 0.02 * s2)
	trauma = math.max(0, trauma - dt * 3)
end)

-- ===================================================================== input (local player): hold M1 / touch to fire
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local RS = game:GetService("ReplicatedStorage")
local Remote = RS:WaitForChild("HandCannonRemote", 30)
local LP = Players.LocalPlayer
local FIRE_GAP, RANGE = 0.14, 350
local firing, nextShot, nextSide = false, 0, "Right"

local function mouseTarget(char)
	local test = workspace:GetAttribute("HandCannonTestTarget")       -- dev: aim here instead of the mouse
	if typeof(test) == "Vector3" then return test end
	local cam = workspace.CurrentCamera
	local pos = UIS:GetMouseLocation()
	local ray = cam:ViewportPointToRay(pos.X, pos.Y)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = { char, fxFolder }
	local res = workspace:Raycast(ray.Origin, ray.Direction * 500, p)
	return res and res.Position or (ray.Origin + ray.Direction * 500)
end

local function shoot()
	local char = LP.Character
	local rec = char and recs[char]
	if not (rec and rec.mode == "aim" and equipped(char)) then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	local side = nextSide; nextSide = side == "Right" and "Left" or "Right"
	local target = mouseTarget(char)
	-- face the target (yaw only)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp and not hum.Sit then
		local flat = Vector3.new(target.X, hrp.Position.Y, target.Z)
		if (flat - hrp.Position).Magnitude > 0.5 then hrp.CFrame = CFrame.lookAt(hrp.Position, flat) end
	end
	local now = os.clock()
	rec.recoil[side] = now; rec.aimAt = { pos = target, t = now }
	local muzzle = rec.guns[side].model.Frame.Muzzle.WorldPosition
	-- predicted local hit for the visuals; the server does its own ray for damage
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.FilterDescendantsInstances = { char, fxFolder }
	local d = target - muzzle
	local res = d.Magnitude > 0.01 and workspace:Raycast(muzzle, d.Unit * RANGE, p)
	local hitPos = res and res.Position or (muzzle + (d.Magnitude > 0.01 and d.Unit or Vector3.zAxis) * RANGE)
	local victim = res and res.Instance:FindFirstAncestorOfClass("Model")
	if victim and not victim:FindFirstChildOfClass("Humanoid") then victim = nil end
	drawShot(rec, side, muzzle, hitPos, res and res.Normal or -d.Unit, victim)
	trauma = math.min(1, trauma + 0.35)
	if Remote then Remote:FireServer("Fire", side, muzzle, target) end
end

UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then firing = true end
end)
UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then firing = false end
end)
RunService.RenderStepped:Connect(function()
	if (firing or workspace:GetAttribute("HandCannonTestFire")) and os.clock() >= nextShot then   -- dev: attribute holds the trigger
		local char = LP.Character
		local rec = char and recs[char]
		if rec and rec.mode == "aim" then nextShot = os.clock() + FIRE_GAP; shoot() end
	end
end)

-- other players' shots (our own were drawn when fired)
if Remote then
	Remote.OnClientEvent:Connect(function(kind, char, side, origin, hitPos, hitNormal, victim)
		if kind ~= "Shot" or not char or char == LP.Character then return end
		local rec = getRec(char)
		if rec then
			local now = os.clock()
			rec.recoil[side] = now; rec.aimAt = { pos = hitPos, t = now }
		end
		drawShot(rec, side, origin, hitPos, hitNormal, victim)
	end)
end
