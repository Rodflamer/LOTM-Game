-- X-Gloves client (StarterPlayerScripts, 2026-11-20 rev 3). For EVERY character wearing the gloves it draws:
--   * the move choreography from ReplicatedStorage.EmberGauntlets.XGlovesMotion: arm IK + whole-body joint offsets
--     (Root/Waist/Neck/hips/knees) + WRIST AIM so each palm faces where the move says (fire leaves the palm)
--   * the finger rig (Weld.C0 of each finger segment) - fists for punches, open palms for blasts/flight
--   * the VFX, revamped after the reference short: white-hot bloom cores, golden crescent swooshes, palm-fed fire
--     (Blender meshes: BloomOrb, ArcSwoosh, FlameSpiral, FlamePlume, FlameRing, ShockCone, XBeam... + particles)
-- and for the local player: input (M1 string, M2 Flame Punch, B awaken, Z/X/V/F awakened), dashes, flight.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CAS = game:GetService("ContextActionService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local ROOT = RS:WaitForChild("EmberGauntlets")
local MESHES = ROOT:WaitForChild("Meshes")
local VFX = ROOT:WaitForChild("VFX")
local Fire3D = require(ROOT:WaitForChild("Fire3D"))      -- 2026-11-21: real 3D fire (Blender flame meshes)
local Motion = require(ROOT:WaitForChild("XGlovesMotion"))
local A = Motion.ATTACKS
local remote = RS:WaitForChild("EmberGauntletsRemote")
local TOOL_NAME = "X-Gloves"

local fx = workspace:FindFirstChild("XGlovesFX") or Instance.new("Folder")
fx.Name = "XGlovesFX"; fx.Parent = workspace

-- fire palette (2026-11-21 rework, the user's chosen Pew style): white core -> butter -> gold -> thin orange edge, no red
local CORE, GOLD, ORANGE, EMBER = Color3.fromRGB(255, 250, 230), Color3.fromRGB(255, 200, 85), Color3.fromRGB(255, 145, 35), Color3.fromRGB(230, 95, 20)
local ICE, PALE = Color3.fromRGB(170, 220, 255), Color3.fromRGB(255, 240, 210)
local V = Vector3.new
-- 2026-11-20 quality pass (user: every VFX at least as good as the WIND; flames must look like flames; wind off the gauntlets)
-- textured beams (SyphoDev pack, ids in Gauntlets/vfx_tex/ASSET_IDS.md). Never Trails.
local TEX = {
	fire = "rbxassetid://76765326997479",      -- 2026-11-22: ERODING fire strip (Fireball v3 recipe) for streams / ribbons (was the Pew firestrip 100316640081425)
	streaks = "rbxassetid://93771141522849",   -- speed_streaks_glow: wind cuts
	sine = "rbxassetid://134019943583054",     -- sine_glow: wind bands spiralling round the forearms
}
local WIND_C = Color3.fromRGB(18, 18, 18)       -- the user's wind recipe: near-black + LightEmission 1 + high Brightness
local WINDFX = RS:WaitForChild("WindChargeVFX", 5)      -- the user's own wind emitters (Wind Charge ability)

-- ===================================================================== joints (scythe-style: IK for arms, additive body)
local function jointFrames(j)
	if j:IsA("Motor6D") then return j.C0, j.C1 end
	if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then return j.Attachment0.CFrame, j.Attachment1.CFrame end
end
local function buildArm(char, side)
	local sh, el, wr = char:FindFirstChild(side .. "Shoulder", true), char:FindFirstChild(side .. "Elbow", true), char:FindFirstChild(side .. "Wrist", true)
	local hand = char:FindFirstChild(side .. "Hand")
	local la = char:FindFirstChild(side .. "LowerArm")
	local ga = hand and hand:FindFirstChild(side .. "GripAttachment")
	if not (sh and el and wr and ga and la) then return nil end
	local S0, S1 = jointFrames(sh); local E0, E1 = jointFrames(el); local W0, W1 = jointFrames(wr)
	if not (S0 and E0 and W0) then return nil end
	return { sh = sh, el = el, wr = wr, la = la, W0 = W0, W1 = W1, S0 = S0, Erel = S1:Inverse() * E0,
		Gel = E1:Inverse() * W0 * W1:Inverse() * ga.CFrame, axis = E0.Rotation:VectorToObjectSpace(Vector3.xAxis),
		palmN = side == "Left" and Vector3.xAxis or -Vector3.xAxis }     -- palm normal in hand space (glove palm side)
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
local POLE = { Right = V(0.7, -1, 0.35), Left = V(-0.7, -1, 0.35) }
local function writeJoint(rec, j, target, w)
	local jr = rec.jr[j]; if not jr then jr = {}; rec.jr[j] = jr end
	local cur = j.Transform
	if jr.written and cur:FuzzyEq(jr.written, 1e-5) then cur = jr.base else jr.base = cur end
	local new = cur:Lerp(target, w)
	j.Transform = new; jr.written = new
end
local function writeAdd(rec, j, frame, p, w)              -- additive offset in the parent's frame (body joints)
	local jr = rec.jr[j]; if not jr then jr = {}; rec.jr[j] = jr end
	local cur = j.Transform
	if jr.written and cur:FuzzyEq(jr.written, 1e-5) then cur = jr.base else jr.base = cur end
	local rot = CFrame.new(0, -(p.down or 0) * w, -(p.fwd or 0) * w) * CFrame.Angles(0, math.rad((p.yaw or 0) * w), 0)
		* CFrame.Angles(math.rad((p.pitch or 0) * w), 0, math.rad((p.roll or 0) * w))
	local new = (frame:Inverse() * rot * frame) * cur
	j.Transform = new; jr.written = new
end
local function releaseJoints(rec)
	for j, jr in pairs(rec.jr) do
		if j.Parent and jr.written and j.Transform:FuzzyEq(jr.written, 1e-5) then j.Transform = jr.base or CFrame.identity end
	end
	table.clear(rec.jr)
end
-- arm to a target; optionally turn the wrist so the PALM faces palmWorld (uses last frame's forearm, converges)
local function armIK(rec, side, targetT, w, palmWorld)
	if w <= 0.001 then return end
	if rec.arms[side] == nil then rec.arms[side] = buildArm(rec.char, side) or false end
	local arm = rec.arms[side]
	if not arm then return end
	local Rs, Re = ikSolve(arm, targetT, POLE[side])
	writeJoint(rec, arm.sh, Rs, w); writeJoint(rec, arm.el, Re, w)
	local Rw = CFrame.identity
	if palmWorld and palmWorld.Magnitude > 0.01 then
		local F = (arm.la.CFrame * arm.W0).Rotation
		local n1 = arm.W1.Rotation:VectorToObjectSpace(arm.palmN)
		local dJ = F:VectorToObjectSpace(palmWorld.Unit)
		local ax = n1:Cross(dJ)
		local ang = math.acos(math.clamp(n1:Dot(dJ), -1, 1))
		if ax.Magnitude > 1e-4 then Rw = CFrame.fromAxisAngle(ax.Unit, math.min(ang, math.rad(115))) end
	end
	writeJoint(rec, arm.wr, Rw, w)
end

-- ===================================================================== per character
local recs = {}
local function getRec(char)
	local rec = recs[char]
	if rec then return rec end
	local ut = char:FindFirstChild("UpperTorso")
	if not ut then return nil end
	rec = { char = char, ut = ut, arms = {}, jr = {}, ang = {}, body = {}, w = 0 }
	for _, n in ipairs(Motion.NAMES) do
		local j = char:FindFirstChild(n, true)
		if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then
			local f = j:IsA("Motor6D") and j.C0.Rotation or (j.Attachment0 and j.Attachment0.CFrame.Rotation)
			if f then rec.body[n] = { joint = j, frame = f } end
		end
	end
	recs[char] = rec
	char.AncestryChanged:Connect(function(_, p) if not p then recs[char] = nil end end)
	return rec
end

local HAND = {
	Relax = { F = {6, 10, 6}, T = {0, 0} },
	Fist = { F = {80, 98, 68}, T = {40, 50} },
	Open = { F = {-12, -18, -10}, T = {-20, -10} },
}
local function fingerTarget(rec, side, segName)
	local key = (side == "L" and rec.fl or rec.fr) or "Relax"
	local H = HAND[key] or HAND.Relax
	if segName:sub(1, 1) == "F" then return H.F[tonumber(segName:sub(3, 3)) + 1] else return H.T[tonumber(segName:sub(2, 2))] end
end
local function rigStep(rec, dt)
	for _, palm in ipairs(rec.char:GetChildren()) do
		local rig = palm:IsA("BasePart") and palm:FindFirstChild("XGRig")
		if rig then
			local side = palm:GetAttribute("XGSide") or "L"
			local Tm = {}
			local function T(name)
				if name == "Palm" or not name then return CFrame.identity end
				if Tm[name] then return Tm[name] end
				local ov = rig:FindFirstChild(name); local p = ov and ov.Value
				if not p then Tm[name] = CFrame.identity; return CFrame.identity end
				local target = fingerTarget(rec, side, name)
				local cur = rec.ang[p] or 0
				cur = cur + (target - cur) * math.min(1, dt * 20)
				rec.ang[p] = cur
				local pv, ax = p:GetAttribute("Pivot"), p:GetAttribute("Axis")
				local m = T(p:GetAttribute("SegParent")) * CFrame.new(pv) * CFrame.fromAxisAngle(ax, math.rad(cur)) * CFrame.new(-pv)
				Tm[name] = m
				return m
			end
			for _, ov in ipairs(rig:GetChildren()) do
				local p = ov.Value
				local wld = p and p:FindFirstChild("XGWeld")
				if wld then wld.C0 = T(ov.Name) * p:GetAttribute("RestC0") end
			end
		end
	end
end

-- flight poses (held while XGFlying): arms swept back along the body, palms aimed down the jet; hover = palms down
local FLY_R, FLY_L, HOV_R, HOV_L = V(0.55, -1.3, 0.75), V(-0.55, -1.3, 0.75), V(1.0, -0.95, -0.15), V(-1.0, -0.95, -0.15)

local function poseStep(rec, dt)
	local char = rec.char
	local k = rec.ut.Size.Y / 1.551
	local utCF = rec.ut.CFrame
	local hrp = char:FindFirstChild("HumanoidRootPart")
	rec.fr, rec.fl = nil, nil
	if char:GetAttribute("XGFlying") and hrp then
		local v = hrp.AssemblyLinearVelocity
		local alpha = math.clamp((v.Magnitude - 10) / 50, 0, 1)
		local jetDir = (v.Magnitude > 5 and (-v.Unit):Lerp(V(0, -1, 0), 1 - alpha) or V(0, -1, 0)).Unit
		rec.w = rec.w + (1 - rec.w) * math.min(1, dt * 10)
		-- BALANCE: like riding two flamethrowers, the hands keep correcting all the time - layered sway (never in sync
		-- between the arms), a counter-reach into every bank (the roll of the body), and the jets steer with the hands
		local t = os.clock() + (rec.phase or 0)
		rec.phase = rec.phase or math.random() * 10
		local roll = hrp.CFrame.RightVector.Y                  -- + = right side up (banking left)
		rec.roll = (rec.roll or 0) + (roll - (rec.roll or 0)) * math.min(1, dt * 6)
		local amp = 1 - 0.45 * alpha                             -- bigger corrections in a hover, tighter at speed
		local function sway(ph, s)
			return V(math.sin(t * 2.1 + ph) * 0.22 + math.sin(t * 5.3 + ph * 2) * 0.07,
				math.sin(t * 2.9 + ph * 1.7) * 0.16 + math.sin(t * 7.1 + ph) * 0.04 + s * rec.roll * 0.55,
				math.sin(t * 1.6 + ph * 0.6) * 0.18) * amp
		end
		local sR, sL = sway(0, 1), sway(2.4, -1)
		-- hovering: arms held further out to the sides, like balancing on a beam
		local outR, outL = V(0.25 + 0.3 * math.max(0, -rec.roll), 0, 0) * (1 - alpha), V(-0.25 - 0.3 * math.max(0, rec.roll), 0, 0) * (1 - alpha)
		local function steer(d, ph)
			local w = V(math.sin(t * 3.3 + ph) * 0.16, 0, math.sin(t * 2.6 + ph) * 0.16)
			return (d + w).Unit
		end
		local jR, jL = steer(jetDir, 0), steer(jetDir, 2.4)
		armIK(rec, "Right", (HOV_R:Lerp(FLY_R, alpha) + sR + outR) * k, rec.w, jR)
		armIK(rec, "Left", (HOV_L:Lerp(FLY_L, alpha) + sL + outL) * k, rec.w, jL)
		-- fingers flex with the effort (open <-> half-open)
		local f = math.sin(t * 4.2)
		rec.fr = f > 0.55 and "Relax" or "Open"
		rec.fl = math.sin(t * 4.2 + 2) > 0.55 and "Relax" or "Open"
		rec.jetDir = jetDir
		-- 2026-11-21 (user): WHOLE-BODY flight pose, read from the body's own velocity (so every client sees it):
		-- superman at speed (legs trailing, head up), dangling legs in a hover, legs forward flying backwards, legs
		-- swinging out of a strafe
		local lvel = hrp.CFrame:VectorToObjectSpace(v)
		local fwdV = -lvel.Z * (1 - alpha) + lvel.Y * alpha
		local back = math.clamp(-fwdV / 22, 0, 1) * (1 - alpha)
		local sideK = math.clamp(lvel.X / 22, -1, 1) * (1 - alpha)
		local sw = math.sin(t * 2.3)
		local pose = {
			Waist = { pitch = 6 * alpha + 8 * back, roll = -8 * sideK },
			Neck = { pitch = 26 * alpha - 6 * back },
			RightHip = { pitch = (-6 + 4 * sw) * alpha + (10 + 6 * sw) * (1 - alpha) + 18 * back, roll = 5 * alpha - 14 * sideK },
			LeftHip = { pitch = (-10 - 4 * sw) * alpha + (4 - 6 * sw) * (1 - alpha) + 18 * back, roll = -5 * alpha - 14 * sideK },
			RightKnee = { pitch = -(12 * alpha + 28 * (1 - alpha) + 10 * back) },
			LeftKnee = { pitch = -(18 * alpha + 18 * (1 - alpha) + 10 * back) },
		}
		for jn, b in pairs(rec.body) do
			local pp = pose[jn]
			if pp and b.joint.Parent then writeAdd(rec, b.joint, b.frame, pp, rec.w) end
		end
		return
	end
	local name = char:GetAttribute("XGAnim") or ""
	local animN = char:GetAttribute("XGAnimN")
	-- v4 Phase 1 PREDICTION: your own M1 / M2 / air / launcher starts on the click (rec.pred, set by predict()). When
	-- the server's matching animation arrives it is absorbed (no restart); if the server plays a DIFFERENT move, it wins.
	local pr = rec.pred
	if pr then
		local sT = char:GetAttribute("XGAnimT") or 0
		if name == pr.name and sT >= pr.srvT0 then pr.matchN = animN
		elseif name ~= "" and A[name] and sT >= pr.srvT0 and animN ~= pr.matchN then rec.pred = nil; pr = nil end
	end
	if pr and rec.stopUntil and os.clock() < rec.stopUntil then pr.stopAcc = pr.stopAcc + dt end
	if pr and os.clock() - pr.t0 - pr.stopAcc > A[pr.name].dur then rec.skipN = pr.matchN; rec.pred = nil; pr = nil end
	local atk, t, ident
	if pr then
		atk, t, ident = A[pr.name], os.clock() - pr.t0 - pr.stopAcc, pr
	else
		atk = A[name]
		if atk and animN == rec.skipN then atk = nil end              -- already played through the prediction
		if atk then
			-- HITSTOP (game-feel pass, 2026-11-20 - Sakurai's hitstop): when a hit lands the move's clock pauses for a few
			-- frames, so the fist holds on contact - longer for heavier hits. rec.stopUntil is set by FX.Hit.
			if rec.animN ~= animN then rec.animN = animN; rec.stopAcc = 0 end
			if rec.stopUntil and os.clock() < rec.stopUntil then rec.stopAcc = (rec.stopAcc or 0) + dt end
			t = workspace:GetServerTimeNow() - (char:GetAttribute("XGAnimT") or 0) - (rec.stopAcc or 0)
			ident = animN
		end
	end
	if not atk then
		if next(rec.jr) then releaseJoints(rec) end
		rec.anim = nil; rec.cur = nil; rec.ident = nil
		if char:GetAttribute("XGAwake") then rec.fr, rec.fl = "Relax", "Relax" end
		return
	end
	if t > atk.dur then if next(rec.jr) then releaseJoints(rec) end; rec.cur = nil; rec.ident = nil; return end
	local r, l, rp, lp, body, fr, fl, shake, w = Motion.sample(atk, t)
	-- v4 Phase 1 CROSSFADE: a move that starts while another is still on screen (a buffered or hit-confirmed chain)
	-- blends from the last drawn pose over 0.09 s, instead of popping back through the idle pose
	if rec.ident ~= ident then
		rec.ident = ident
		rec.xf = rec.cur and { r = rec.cur.r, l = rec.cur.l, body = rec.cur.body, w = rec.cur.w, t0 = os.clock() } or nil
	end
	if rec.xf then
		local age = os.clock() - rec.xf.t0
		if age >= 0.09 then rec.xf = nil
		else
			local k = age / 0.09; k = k * k * (3 - 2 * k)
			r, l = rec.xf.r:Lerp(r, k), rec.xf.l:Lerp(l, k)
			local nb = {}
			for _, jn in ipairs(Motion.NAMES) do
				local pa, pb = rec.xf.body[jn], body[jn]
				if pa or pb then
					pa, pb = pa or {}, pb or {}
					local o = {}
					for _, f in ipairs({ "pitch", "roll", "yaw", "down", "fwd" }) do o[f] = (pa[f] or 0) * (1 - k) + (pb[f] or 0) * k end
					nb[jn] = o
				end
			end
			body = nb
			w = rec.xf.w * (1 - k) + w * k
		end
	end
	rec.cur = { r = r, l = l, body = body, w = w }
	rec.fr, rec.fl = fr, fl
	if shake then
		local n = os.clock() * 55
		local j = V(math.sin(n) * 0.03, math.sin(n * 1.3) * 0.03, 0)
		r, l = r + j, l - j
	end
	-- body first (additive over the running animation), then arms (absolute, IK)
	for jn, b in pairs(rec.body) do
		local p = body[jn]
		if p and b.joint.Parent then writeAdd(rec, b.joint, b.frame, p, w) end
	end
	armIK(rec, "Right", r * k, w, rp and utCF:VectorToWorldSpace(rp))
	armIK(rec, "Left", l * k, w, lp and utCF:VectorToWorldSpace(lp))
end

RunService.PreSimulation:Connect(function(dt)
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char and char.Parent then
			local rec = getRec(char)
			if rec then
				local ok, err = pcall(function() poseStep(rec, dt); rigStep(rec, dt) end)
				if not ok then warn("XGlovesClient:", err) end
			end
		end
	end
end)

-- the palm of a glove: centre point on the palm side + its outward normal (follows the rig: wrist, IK, fingers)
local function palmFrame(char, side)
	local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
	if not hand then return nil end
	local n = hand.CFrame:VectorToWorldSpace(side == "L" and Vector3.xAxis or -Vector3.xAxis)
	local palm
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("BasePart") and c:GetAttribute("XGSide") == side and c:FindFirstChild("XGRig") then palm = c; break end
	end
	local centre = palm and palm.Position or hand.Position
	local thick = palm and palm.Size.X or 0.4
	return centre + n * thick * 0.45, n, hand
end

-- ===================================================================== VFX helpers
-- 2026-11-20 (user): "remove the ugly blender fire models for now" - these meshes return an UNPARENTED part, so every
-- caller keeps working but nothing is drawn. Fire = flipbook particles + textured beams until we learn fire VFX.
local FIRE_MESH = { FlamePlume = true, FlameSpiral = true, FlameWing = true, FlameRing = true, XBeam = true, FlameJet = true }
local function mesh(name, color, transp, material)
	if FIRE_MESH[name] then local d = Instance.new("Part"); d.Anchored = true; d.CanCollide = false; return d end
	local m = MESHES[name]:Clone()
	m.Anchored = true; m.CanCollide = false; m.CanQuery = false; m.CanTouch = false; m.CastShadow = false
	-- quality pass: coloured shells render as ForceField (soft glowing energy edges, like the wind's rings) - solid Neon
	-- blobs read cheap. Only the white-hot CORE meshes stay Neon.
	m.Material = material or (color == CORE and Enum.Material.Neon or Enum.Material.ForceField); m.Color = color; m.Transparency = transp or 0
	m.Parent = fx
	return m
end
local function animate(dur, fn, done)
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local a = (os.clock() - t0) / dur
		if a >= 1 then conn:Disconnect(); pcall(fn, 1); if done then done() end; return end
		local ok = pcall(fn, a)
		if not ok then conn:Disconnect(); if done then done() end end
	end)
end
local function attachAt(cf)
	local p = Instance.new("Part"); p.Anchored = true; p.Transparency = 1; p.Size = Vector3.one * 0.2
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CFrame = cf; p.Parent = fx
	return p
end
local function scaleNS(ns, k)
	local kp = {}
	for _, p in ipairs(ns.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k)) end
	return NumberSequence.new(kp)
end
-- embers + flame puffs (particles, from the HandFlames template)
-- 2026-11-21 Pew-style: a few bright fire bursts (not a heap), fast high-drag spark streaks, black wisps, then smoke
local function burst(cf, scale, count, life, embersOnly)
	local h = attachAt(cf)
	local a = VFX.HandFlames:Clone(); a.Parent = h
	count = count or 30
	if not embersOnly then Fire3D.burst(cf.Position, 1.1 * scale, math.clamp(math.floor(count / 4), 4, 12)) end   -- 3D fire erupts
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") then
			e.Size = scaleNS(e.Size, scale)
			if e.Name == "Burst" then -- (the flipbook burst is replaced by the 3D eruption)
			elseif e.Name == "Embers" then
				e.Speed = NumberRange.new(18 * scale, 42 * scale); e.Drag = 6; e.SpreadAngle = Vector2.new(180, 180); e.Acceleration = Vector3.new(0, -4, 0)
				e:Emit(math.floor(count * 0.7))
			elseif e.Name == "Wisps" and not embersOnly then e.Speed = NumberRange.new(2, 5); e.SpreadAngle = Vector2.new(60, 60); e:Emit(math.max(1, math.floor(count / 10)))
			elseif e.Name == "Smoke" and not embersOnly then task.delay(0.12, function() if e.Parent then e:Emit(math.max(1, math.floor(count / 10))) end end) end
		end
	end
	task.delay(math.max(life or 1.5, 1.6), function() h:Destroy() end)
end
-- v4 Phase 3: every light is now mostly FAKE LIGHT (video study 3, rule 6) - a soft glow card lying on the floor under
-- it (if there is floor within 10 studs), plus a much dimmer PointLight. PointLights alone painted bands on the map.
local LIGHT_GLOW = "rbxassetid://118734239312179"
local function light(pos, color, range, bright, dur)
	local h = attachAt(CFrame.new(pos))
	local l = Instance.new("PointLight"); l.Color = color; l.Range = range * 0.7; l.Brightness = bright * 0.45; l.Parent = h
	local b0 = l.Brightness
	animate(dur, function(a) l.Brightness = b0 * (1 - a) end, function() h:Destroy() end)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { fx }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then rp:AddToFilter(p.Character) end end
	local hit = workspace:Raycast(pos + Vector3.new(0, 1, 0), Vector3.new(0, -11, 0), rp)
	if hit then
		local near = 1 - math.clamp((pos.Y - hit.Position.Y) / 10, 0, 0.8)
		local g = attachAt(CFrame.fromMatrix(hit.Position + Vector3.new(0, 0.12, 0), Vector3.xAxis, Vector3.yAxis))
		local e = Instance.new("ParticleEmitter")
		e.Texture = LIGHT_GLOW; e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; e.EmissionDirection = Enum.NormalId.Top
		e.Speed = NumberRange.new(0.01); e.Rate = 0; e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 1.6 * near; e.ZOffset = -0.5
		local life = math.max(0.3, dur)
		e.Lifetime = NumberRange.new(life)
		local r = math.min(range * 0.45, 14)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, r * 0.8), NumberSequenceKeypoint.new(0.15, r), NumberSequenceKeypoint.new(1, r * 1.05) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.4, 0.5), NumberSequenceKeypoint.new(1, 1) })
		e.Color = ColorSequence.new(color); e.Parent = g
		e:Emit(1)
		task.delay(life + 0.2, function() g:Destroy() end)
	end
end
local function shake(pos, amount)
	local cam = workspace.CurrentCamera
	local d = (cam.CFrame.Position - pos).Magnitude
	local k = amount * math.clamp(1 - (d - 20) / 60, 0, 1)
	if k <= 0 then return end
	local t0 = os.clock()
	local name = "XGShake" .. tostring(t0) .. math.random()
	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function()
		local e = os.clock() - t0
		if e > 0.4 then RunService:UnbindFromRenderStep(name); return end
		local f = k * (1 - e / 0.4) ^ 2
		cam.CFrame = cam.CFrame * CFrame.new((math.random() - 0.5) * f, (math.random() - 0.5) * f, 0) * CFrame.Angles(0, 0, (math.random() - 0.5) * f * 0.05)
	end)
end
local function ringCF(pos, dir)
	local up = math.abs(dir.Y) > 0.95 and Vector3.xAxis or Vector3.yAxis
	return CFrame.lookAt(pos, pos + dir, up) * CFrame.Angles(math.rad(90), 0, 0)
end
local function axisCF(pos, dir)                         -- mesh +Z along dir (jets, beams, cones)
	local up = math.abs(dir.Unit.Y) > 0.95 and Vector3.xAxis or Vector3.yAxis
	return CFrame.lookAt(pos, pos - dir, up)
end
-- FlameSpiral and ArcSwoosh were built along Blender Z, which imports as +Y: turn +Y onto the axisCF's +Z
local UPZ = CFrame.Angles(math.rad(90), 0, 0)

-- white-hot bloom: a core orb inside an orange shell, snaps open then fades (the short's impact flashes)
-- 2026-11-21 Pew-style release: a white pop (~0.06 s), a gold glow, and a RING OF CRESCENT STROKES radiating out
-- (no mesh orbs). shellColor tints the glow + crescents (ICE for Zero Point).
local function bloom(pos, r, dur, shellColor)
	local tint = shellColor or ORANGE
	local h = attachAt(CFrame.new(pos))
	local a = VFX.HandFlames:Clone(); a.Parent = h
	local k = r / 2
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") then
			if e.Name == "Core" then
				e.LockedToPart = false; e.Size = NumberSequence.new(r * 0.7, r * 0.85); e.Lifetime = NumberRange.new(0.05, 0.07)
				e.Transparency = NumberSequence.new(0, 0.3); e:Emit(1)
			elseif e.Name == "Glow" then
				e.Color = ColorSequence.new(tint); e.Size = NumberSequence.new(r * 2.2, r * 2.6); e.Lifetime = NumberRange.new(dur * 0.8, dur)
				e.Speed = NumberRange.new(0, 0); e.Acceleration = Vector3.zero; e.Transparency = NumberSequence.new(0.45, 1); e:Emit(1)
			elseif e.Name == "Crescent" then
				e.LockedToPart = false; e.Orientation = Enum.ParticleOrientation.VelocityParallel
				e.Rotation = NumberRange.new(-90, -90); e.RotSpeed = NumberRange.new(0, 0)
				e.Color = ColorSequence.new(tint:Lerp(Color3.new(1, 1, 1), 0.35)); e.SpreadAngle = Vector2.new(180, 180)
				e.Speed = NumberRange.new(14 * k, 26 * k); e.Drag = 9; e.Lifetime = NumberRange.new(0.16, 0.26)
				e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5 * r), NumberSequenceKeypoint.new(0.4, 0.75 * r), NumberSequenceKeypoint.new(1, 0.8 * r) })
				e:Emit(math.clamp(math.floor(5 + r * 2), 6, 14))
			end
		end
	end
	task.delay(math.max(dur, 0.6), function() h:Destroy() end)
	light(pos, GOLD, r * 6, 4, dur)
end
-- golden crescent swoosh across the punch (ArcSwoosh bulges toward its local +Z)
local function arc(pos, dir, radius, roll, dur, color)
	local m = mesh("ArcSwoosh", color or GOLD, 0.05)
	local base = axisCF(pos - dir * radius * 0.3, dir) * CFrame.Angles(0, 0, math.rad(roll)) * UPZ
	animate(dur, function(a)
		local e = 1 - (1 - a) ^ 3
		local rr = radius * (0.7 + 0.5 * e)
		m.Size = V(rr * 2.1, rr * 1.15, rr * 0.25)
		m.CFrame = base * CFrame.Angles(0, 0, math.rad(-35 + 70 * e)) * CFrame.new(0, rr * 0.15, 0)
		m.Transparency = 0.05 + 0.95 * a ^ 1.6
	end, function() m:Destroy() end)
end
-- v4 Phase 3: the FlameRing mesh is switched off (FIRE_MESH), so this used to draw NOTHING. Now a flat ring particle
-- lying across dir (VelocityPerpendicular), growing r0 -> r1 with an ease-out, fading as it goes.
local function flameRing(pos, dir, r0, r1, dur, color)
	local up = dir.Magnitude > 0.01 and dir.Unit or Vector3.yAxis
	local rt = up:Cross(math.abs(up.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis).Unit
	local h = attachAt(CFrame.fromMatrix(pos, rt, up))
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxassetid://112886548269748"; e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	e.EmissionDirection = Enum.NormalId.Top; e.Speed = NumberRange.new(0.01); e.Rate = 0
	e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 3; e.Lifetime = NumberRange.new(dur)
	e.Rotation = NumberRange.new(0, 360)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, r0), NumberSequenceKeypoint.new(0.3, r0 + (r1 - r0) * 0.75), NumberSequenceKeypoint.new(1, r1) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(color or ORANGE); e.Parent = h
	e:Emit(1)
	task.delay(dur + 0.2, function() h:Destroy() end)
end
local function shockCone(pos, dir, len0, len1, width, dur, color)
	local m = mesh("ShockCone", color or ORANGE, 0.2)
	local cf = axisCF(pos, dir)
	animate(dur, function(a)
		local e = 1 - (1 - a) ^ 3
		local L = len0 + (len1 - len0) * e
		m.Size = V(width * (0.4 + 0.6 * e), width * (0.4 + 0.6 * e), L)
		m.CFrame = cf * CFrame.new(0, 0, L / 2) * CFrame.Angles(0, 0, a * 3)
		m.Transparency = 0.2 + 0.8 * a ^ 1.3
	end, function() m:Destroy() end)
end
-- glowing BEAM streak (untextured, fades along its length - never a Trail): grows from a to b, then thins and fades
local function streak(a, b, w0, w1, c0, c1, life, grow, curve)
	local h = attachAt(CFrame.new(a))
	local A0 = Instance.new("Attachment"); A0.Parent = h
	local A1 = Instance.new("Attachment"); A1.Parent = h
	local bm = Instance.new("Beam")
	bm.Attachment0 = A0; bm.Attachment1 = A1; bm.FaceCamera = true; bm.LightEmission = 1; bm.LightInfluence = 0; bm.Brightness = 4
	bm.Width0 = w0; bm.Width1 = w1; bm.Color = ColorSequence.new(c0, c1)
	if curve then bm.Segments = 16; bm.CurveSize0 = curve; bm.CurveSize1 = -curve * 0.4 end
	bm.Parent = h
	local roll = math.random() * math.pi * 2
	grow = grow or 0.05
	local total = grow + life
	animate(total, function(x)
		local t = x * total
		local g = 1 - (1 - math.min(1, t / grow)) ^ 3
		local e = a:Lerp(b, g)
		local look = (e - a).Magnitude > 0.01 and CFrame.lookAt(a, e) or CFrame.new(a)
		A0.WorldCFrame = look * CFrame.Angles(0, 0, roll); A1.WorldCFrame = CFrame.new(e) * look.Rotation * CFrame.Angles(0, 0, roll)
		local f = math.clamp((t - grow) / life, 0, 1)
		bm.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05 + 0.95 * f), NumberSequenceKeypoint.new(0.55, 0.2 + 0.8 * f), NumberSequenceKeypoint.new(1, 1) })
		bm.Width0 = w0 * (1 - 0.7 * f); bm.Width1 = w1 * (1 - 0.7 * f)
	end, function() h:Destroy() end)
end
-- impact star: beams spraying out of the hit point in a forward cone (sharp, fast, clean)
local function impactStar(pos, dir, n, r, life, c0, c1, width, spread)
	local f = dir.Unit
	local u = f:Cross(math.abs(f.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis).Unit
	local v = f:Cross(u)
	for i = 1, n do
		local a = (i / n) * math.pi * 2 + math.random() * 0.5
		local out = (u * math.cos(a) + v * math.sin(a) + f * (spread or 0.6) * (0.5 + math.random())).Unit
		local L = r * (0.55 + math.random() * 0.7)
		streak(pos + out * 0.4, pos + out * L, (width or 0.5) * 0.3 * (0.7 + math.random() * 0.6), 0, c0, c1, life, 0.05)   -- thin gold lines (Pew), not wedges
	end
end
-- the punch's air-cut: a lance of light along the fist's path plus two thin speed lines beside it
local function punchLance(pos, dir, len, width, c0, c1, life)
	local f = dir.Unit
	local side = f:Cross(Vector3.yAxis); side = side.Magnitude > 0.1 and side.Unit or Vector3.xAxis
	streak(pos - f * len, pos + f * 0.6, 0, width * 0.4, c0, c1, life, 0.05)
	for _, s in ipairs({ -1, 1 }) do
		local o = side * s * width * 0.75 + Vector3.yAxis * (math.random() - 0.5) * width * 0.6
		streak(pos - f * len * 0.8 + o, pos - f * len * 0.1 + o, 0, width * 0.14, c0, c1, life * 0.8, 0.04)
	end
end

-- ===================================================================== textured beam layers (quality pass)
local function NSq(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], math.clamp(t[i + 1], 0, 1))) end return NumberSequence.new(k) end
-- FLAMETHROWER beam: 3 textured layers between two attachments, scrolling away from the palm -
--   halo (wind-style dark glow, wide) / body (pre-coloured fire, scrolling) / white-hot core (thin, faster)
local function fireBeam()
	local h = attachAt(CFrame.new())
	local a0 = Instance.new("Attachment"); a0.Parent = h
	local a1 = Instance.new("Attachment"); a1.Parent = h
	local function mk(color, bright, speed, z)
		local b = Instance.new("Beam")
		b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.LightEmission = 1; b.LightInfluence = 0
		b.Texture = TEX.fire; b.TextureMode = Enum.TextureMode.Wrap; b.TextureSpeed = speed
		b.Brightness = bright; b.Color = ColorSequence.new(color); b.ZOffset = z; b.Segments = 10
		b.Parent = h
		return b
	end
	local o = {
		h = h, a0 = a0, a1 = a1,
		halo = mk(Color3.fromRGB(255, 140, 35), 0.9, 1.2, -0.5),     -- gold heat haze (Pew style), not dark
		body = mk(Color3.new(1, 1, 1), 1.6, 2.4, 0),
		core = mk(CORE, 2, 4, 0.4),
	}
	function o.set(pos, dir, L, W, fade)
		fade = fade or 0
		a0.WorldPosition = pos; a1.WorldPosition = pos + dir * L
		o.halo.Width0, o.halo.Width1 = W * 0.9, W * 1.8
		o.body.Width0, o.body.Width1 = W * 0.55, W * 1.7
		o.core.Width0, o.core.Width1 = W * 0.28, W * 0.5
		o.halo.TextureLength, o.body.TextureLength, o.core.TextureLength = W * 4, W * 3, W * 2.2
		o.halo.Transparency = NSq({0, 0.55 + 0.45 * fade, 0.3, 0.45 + 0.55 * fade, 1, 1})
		o.body.Transparency = NSq({0, 0.25 + 0.75 * fade, 0.12, 0.02 + 0.98 * fade, 0.65, 0.3 + 0.7 * fade, 1, 1})
		o.core.Transparency = NSq({0, 0.1 + 0.9 * fade, 0.45, 0.3 + 0.7 * fade, 0.8, 1, 1, 1})
	end
	function o.destroy() h:Destroy() end
	return o
end
-- WIND off the gauntlets: the USER'S OWN wind (WindChargeVFX.FeetWind: shockwind / outerwind / inner wind) on each
-- forearm, aimed along the arm so their flat rings wrap round it. Small, faint while awakened, stronger in flight.
-- (2026-11-20: replaced my own sine/streak beam bands - wind is always the user's emitters.)  intensity 0..1
-- 2026-11-21 (user): the flight flame is a HIGH-PRESSURE TORCH that tapers to a point and vanishes there - no trail.
-- Three soft cones locked to the palm (the glow texture stretched along a beam, wide at the nozzle -> a point):
-- white-hot core, gold body, orange sheath. Re-placed from the palm every frame, so nothing is left behind.
local GLOW_TEX = "rbxassetid://118734239312179"
local function torch()
	local h = attachAt(CFrame.new())
	local a0 = Instance.new("Attachment"); a0.Parent = h
	local cones = {}
	local function cone(color, bright, wk, lk, tr, z)
		local a1 = Instance.new("Attachment"); a1.Parent = h
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 6
		b.Texture = GLOW_TEX; b.TextureMode = Enum.TextureMode.Stretch; b.TextureLength = 1
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = bright; b.Color = ColorSequence.new(color); b.ZOffset = z
		b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, tr), NumberSequenceKeypoint.new(0.6, tr + 0.1), NumberSequenceKeypoint.new(1, 1) })
		b.Parent = h
		table.insert(cones, { b = b, a1 = a1, wk = wk, lk = lk, ph = math.random() * 6 })
	end
	cone(Color3.fromRGB(255, 120, 35), 2, 1.0, 1.0, 0.35, -0.2)      -- sheath
	cone(Color3.fromRGB(255, 200, 90), 2.5, 0.72, 0.72, 0.15, 0)     -- body
	cone(Color3.fromRGB(255, 250, 235), 3, 0.42, 0.42, 0, 0.2)       -- white-hot core
	local o = { h = h }
	-- 2026-11-22: Ultimate burns BLUE (incredibly hot): white-hot core, pale-blue body, deep-blue sheath
	local GOLDC = { Color3.fromRGB(255, 120, 35), Color3.fromRGB(255, 200, 90), Color3.fromRGB(255, 250, 235) }
	local BLUEC = { Color3.fromRGB(40, 110, 255), Color3.fromRGB(120, 195, 255), Color3.fromRGB(235, 248, 255) }
	function o.palette(blue)
		if o.blue == blue then return end
		o.blue = blue
		for i, c in ipairs(cones) do c.b.Color = ColorSequence.new((blue and BLUEC or GOLDC)[i]) end
	end
	function o.set(pos, dir, L, W)
		local t = os.clock()
		a0.WorldPosition = pos - dir * 0.15
		for _, c in ipairs(cones) do
			local flick = 1 + 0.1 * math.sin(t * 43 + c.ph) + 0.05 * math.sin(t * 71 + c.ph * 2)
			c.a1.WorldPosition = pos + dir * L * c.lk * flick
			c.b.Width0 = W * c.wk; c.b.Width1 = W * c.wk * 0.12
		end
	end
	function o.destroy() h:Destroy() end
	return o
end

local function windWrap(char, side)
	local la = char:FindFirstChild((side == "L" and "Left" or "Right") .. "LowerArm")
	local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
	if not (la and hand and WINDFX and WINDFX:FindFirstChild("FeetWind")) then return nil end
	local h = attachAt(CFrame.new())
	local fw = WINDFX.FeetWind:Clone(); fw.Parent = h
	local ems = {}
	local k = la.Size.X * 0.17
	for _, e in ipairs(fw:GetDescendants()) do
		if e:IsA("ParticleEmitter") then
			if e.Name == "RiseRings" then e:Destroy()
			else
				e.Size = scaleNS(e.Size, k); e.Rate = 0
				local kp = {}
				for _, p in ipairs(e.Transparency.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value + (1 - p.Value) * 0.2)) end
				e.Transparency = NumberSequence.new(kp)
				table.insert(ems, { e = e, rate = e:GetAttribute("TargetRate") or 4 })
			end
		end
	end
	local o = { h = h, la = la, hand = hand }
	function o.set(intensity)
		if not (la.Parent and hand.Parent) then return end
		local top = la.Position + la.CFrame.UpVector * la.Size.Y * 0.35
		local tip = hand.Position - hand.CFrame.UpVector * hand.Size.Y * 0.6
		local axis = (tip - top); if axis.Magnitude < 0.01 then return end
		axis = axis.Unit
		local rt = axis:Cross(Vector3.yAxis); rt = rt.Magnitude > 0.1 and rt.Unit or Vector3.xAxis
		h.CFrame = CFrame.fromMatrix((top + tip) / 2, rt, axis)        -- emitters fire along +Y = down the forearm
		for _, x in ipairs(ems) do x.e.Rate = x.rate * (0.4 + 1.2 * intensity) end
	end
	function o.destroy() h:Destroy() end
	return o
end
-- THE USER'S WIND, cloned (2026-11-20 rule: any wind = their own emitters; only size / transparency change).
--   kind = "Gale" (shock + ring + rise: big pressure) or "Pulse" (one ring: small pressure)
--   dir  = which way the pressure pushes (the emitters fire along it); scale = size; fade = extra see-through 0..1
local function userWind(kind, pos, dir, scale, fade)
	if not WINDFX then return end
	local src = WINDFX:FindFirstChild(kind); if not src then return end
	local f = dir.Magnitude > 0.01 and dir.Unit or Vector3.yAxis
	local right = f:Cross(Vector3.yAxis); right = right.Magnitude > 0.1 and right.Unit or Vector3.xAxis
	local holder = attachAt(CFrame.fromMatrix(pos, right, f))
	local w = src:Clone(); w.Parent = holder
	for _, e in ipairs(w:GetDescendants()) do
		if e:IsA("ParticleEmitter") then
			e.Size = scaleNS(e.Size, scale)
			if fade and fade > 0 then
				local kp = {}
				for _, p in ipairs(e.Transparency.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value + (1 - p.Value) * fade)) end
				e.Transparency = NumberSequence.new(kp)
			end
			e:Emit(e:GetAttribute("EmitCount") or 2)
		end
	end
	task.delay(1.2, function() holder:Destroy() end)
end
-- a gust leaving a punch / blast: big ones get the user's Gale, small ones their Pulse, sized to the hit
local function windGust(pos, dir, scale)
	scale = scale or 1
	if scale >= 1.2 then userWind("Gale", pos, dir, 0.2 * scale, 0.15)
	else userWind("Pulse", pos, dir, 0.3 * scale, 0.25) end
end
-- the user's FeetWind running round a point while something charges / spins; returns stop()
local function windLoop(pos, scale, rateK)
	if not (WINDFX and WINDFX:FindFirstChild("FeetWind")) then return function() end end
	local h = attachAt(CFrame.new(pos))
	local fw = WINDFX.FeetWind:Clone(); fw.Parent = h
	for _, e in ipairs(fw:GetDescendants()) do
		if e:IsA("ParticleEmitter") then
			if e.Name == "RiseRings" then e:Destroy()
			else e.Size = scaleNS(e.Size, scale); e.Rate = (e:GetAttribute("TargetRate") or 4) * (rateK or 1) end
		end
	end
	return function(newPos)
		if newPos then h.CFrame = CFrame.new(newPos); return end
		for _, e in ipairs(fw:GetDescendants()) do if e:IsA("ParticleEmitter") then e.Rate = 0 end end
		task.delay(1.5, function() h:Destroy() end)
	end
end

-- fire that LEAVES THE PALM: follows the palm's point and normal every frame (wrist / IK / fingers all move it)
local function jetFlames(a, rate, speed, life)
	-- flipbook flames streamed down the jet: oriented along their velocity so the licks stream away from the palm
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") and (e.Name == "Flames" or e.Name == "Outer") then e.Enabled = false; continue end   -- 3D jet instead
		if e:IsA("ParticleEmitter") and (e.Name == "Flames" or e.Name == "Outer" or e.Name == "Glow") then
			e.Enabled = true; e.Orientation = Enum.ParticleOrientation.VelocityParallel
			e.Size = scaleNS(e.Size, 0.6); if e.Name == "Flames" then e.LightEmission = 0.6 end   -- streamed clumps stack: smaller + less additive
			e.LockedToPart = true          -- the stream stays attached to the moving palm (no picket line of flames left behind)
			e.Rate = e.Name == "Flames" and rate or rate * 0.3
			e.Speed = speed; e.Acceleration = Vector3.zero; e.Drag = 2
			e.Lifetime = life; e.SpreadAngle = Vector2.new(9, 9)
		elseif e:IsA("ParticleEmitter") and e.Name == "Core" then e.Enabled = true
		elseif e:IsA("ParticleEmitter") and e.Name == "Embers" then e.Enabled = true; e.Rate = 10; e.Speed = NumberRange.new(6, 12)
		elseif e:IsA("PointLight") then e.Enabled = true; e.Range = 10 end
	end
end
local function palmJet(char, side, dur, len, width, color, dirOverride)
	local outer = mesh("FlamePlume", color or ORANGE, 0.62)       -- the Blender plume stays as the jet's soft volume
	local inner = mesh("FlamePlume", CORE, 0.45)
	local beam = fireBeam()
	local holder = attachAt(CFrame.new())
	local a = VFX.HandFlames:Clone(); a.Parent = holder
	jetFlames(a, 55, NumberRange.new(14, 24), NumberRange.new(0.18, 0.32))
	local j3 = Fire3D.jet(function()
		local pos, n = palmFrame(char, side); if not pos then return nil end
		return pos, (dirOverride and dirOverride() or n)
	end, { rate = 25, len = len * 0.8, width = width * 0.55, life = 0.22 })
	local t0 = os.clock()
	animate(dur, function(x)
		local pos, n = palmFrame(char, side)
		if not pos then return end
		local dir = dirOverride and dirOverride() or n
		local grow = math.min(1, x * 7) * (1 - math.max(0, (x - 0.82) / 0.18))
		local flick = 1 + 0.13 * math.sin((os.clock() - t0) * 41) + 0.06 * math.sin((os.clock() - t0) * 77)
		local L = len * grow * flick
		local cf = axisCF(pos, dir)
		outer.Size = V(width, width, math.max(0.05, L)); outer.CFrame = cf * CFrame.new(0, 0, L / 2) * CFrame.Angles(0, 0, x * 20)
		inner.Size = V(width * 0.45, width * 0.45, math.max(0.05, L * 0.7)); inner.CFrame = cf * CFrame.new(0, 0, L * 0.35) * CFrame.Angles(0, 0, -x * 30)
		beam.set(pos, dir, math.max(0.05, L * 1.15), width, 1 - grow)
		local right = dir:Cross(Vector3.yAxis); if right.Magnitude < 0.1 then right = Vector3.xAxis end
		holder.CFrame = CFrame.fromMatrix(pos, right.Unit, dir.Unit)
	end, function() j3:Stop(); outer:Destroy(); inner:Destroy(); beam.destroy(); holder:Destroy() end)
end
-- a flame spiral wrapped round a fist / forearm while it ignites
local function fistFire(char, side, dur)
	local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
	local la = char:FindFirstChild((side == "L" and "Left" or "Right") .. "LowerArm")
	if not (hand and la) then return end
	local sp = mesh("FlameSpiral", ORANGE, 0.35)
	local sp2 = mesh("FlameSpiral", GOLD, 0.5)
	local holder = attachAt(hand.CFrame)
	local a = VFX.HandFlames:Clone(); a.Parent = holder
	for _, e in ipairs(a:GetChildren()) do
		-- charging fist (Pew): fire clump + gold crescents orbiting + black wisps rising
		if e:IsA("ParticleEmitter") and e.Name ~= "Burst" and e.Name ~= "Smoke" and e.Name ~= "Flames" and e.Name ~= "Outer" then e.Enabled = true; e.Rate = e.Rate * (e.Name == "Crescent" and 5 or (e.Name == "Wisps" and 2.5 or 2)) end
	end
	local f3 = Fire3D.new(hand, 1.6, function() return hand.Position - Vector3.new(0, 0.55, 0) end, 1.7)   -- 3D fire round the fist
	local t0 = os.clock()
	animate(dur, function(x)
		local from, to = la.Position, hand.Position - hand.CFrame.UpVector * hand.Size.Y * 0.6
		local d = to - from
		local L = d.Magnitude * 1.35
		local w = la.Size.X * (1.5 + 0.2 * math.sin((os.clock() - t0) * 30)) * math.min(1, x * 6) * (1 - math.max(0, (x - 0.8) / 0.2))
		local cf = axisCF(from, d) * UPZ * CFrame.Angles(0, (os.clock() - t0) * 14, 0)
		sp.Size = V(w, L, w); sp.CFrame = cf * CFrame.new(0, L / 2, 0)
		sp2.Size = V(w * 1.25, L * 0.9, w * 1.25); sp2.CFrame = axisCF(from, d) * UPZ * CFrame.Angles(0, -(os.clock() - t0) * 9, 0) * CFrame.new(0, L * 0.45, 0)
		holder.CFrame = hand.CFrame
	end, function() f3:Destroy(); sp:Destroy(); sp2:Destroy(); holder:Destroy() end)
end

-- floating damage numbers (white = punch, orange = fire, blue = ice) like the reference's test dummy
local function dmgNumber(part, amount, kind)
	if not (part and part.Parent) then return end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(110, 44); bb.AlwaysOnTop = true; bb.LightInfluence = 0
	bb.StudsOffsetWorldSpace = V((math.random() - 0.5) * 2.5, 2.2 + math.random() * 0.6, 0)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack; t.TextScaled = true
	t.Text = "-" .. tostring(math.floor(amount + 0.5))
	t.TextColor3 = (kind == "flame" and Color3.fromRGB(255, 150, 50)) or (kind == "ice" and ICE) or (kind == "heavy" and Color3.fromRGB(255, 80, 70)) or Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.2; t.TextStrokeColor3 = Color3.fromRGB(40, 10, 5)
	t.Parent = bb
	bb.Adornee = part; bb.Parent = fx
	local o = bb.StudsOffsetWorldSpace
	animate(0.85, function(a)
		bb.StudsOffsetWorldSpace = o + V(0, a * 1.6, 0)
		local pop = a < 0.12 and (0.6 + a / 0.12 * 0.6) or (1.2 - math.min(0.2, (a - 0.12)))
		bb.Size = UDim2.fromOffset(110 * pop, 44 * pop)
		t.TextTransparency = math.max(0, (a - 0.55) / 0.45); t.TextStrokeTransparency = 0.2 + 0.8 * math.max(0, (a - 0.55) / 0.45)
	end, function() bb:Destroy() end)
end

-- the awakener's own screen: cut to black, then a white-hot flash (the reference's awakening)
local function screenCut()
	local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.DisplayOrder = 50; gui.Name = "XGAwakenCut"
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = Color3.new(0, 0, 0); f.BackgroundTransparency = 1; f.BorderSizePixel = 0; f.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
	local cc = Instance.new("ColorCorrectionEffect"); cc.Parent = Lighting
	local cam = workspace.CurrentCamera
	local fov0 = cam.FieldOfView
	animate(2.0, function(t)
		local s = t * 2.0
		if s < 0.5 then f.BackgroundTransparency = 1 - 0.6 * (s / 0.5); cc.Saturation = -0.6 * (s / 0.5); cam.FieldOfView = fov0 - 8 * (s / 0.5)
		elseif s < 0.76 then f.BackgroundTransparency = 0.4 - 0.4 * math.min(1, (s - 0.5) / 0.1); cc.Saturation = -0.8
		elseif s < 1.0 then
			local e = (s - 0.76) / 0.24
			f.BackgroundColor3 = Color3.fromRGB(255, 240, 210); f.BackgroundTransparency = 0.45 + 0.55 * e
			cc.Brightness = 0.15 * (1 - e); cc.Saturation = 0.15 * (1 - e); cc.TintColor = Color3.fromRGB(255, 220, 180)
			cam.FieldOfView = fov0 + 6 * (1 - e)
		else f.BackgroundTransparency = 1; cc.Brightness = 0; cc.Saturation = 0; cc.TintColor = Color3.new(1, 1, 1); cam.FieldOfView = fov0 end
	end, function() gui:Destroy(); cc:Destroy(); cam.FieldOfView = fov0 end)
end

-- ===================================================================== FX handlers
local FX = {}
local flinch, fovPunch          -- Phase 4 polish (defined below FX.Hit)
local impactKit, counterText, debris   -- 2026-11-21 round 4/6 (video study 3 lessons; defined after ringWave)
-- v4 Phase 1: the client's mirror of the server's string state, for prediction (see predict())
local PRED = { m1N = 0, m1At = -1e9, airN = 0, airAt = -1e9, m2N = 0, m2At = -1e9, m2EndAt = -1e9, slamAt = -1e9, launchAt = -1e9,
	busyUntil = 0, strikeAt = -1e9, buffered = false, juggleUntil = 0 }

local STRING = { Jab = true, Cross = true, Hook = true, Uppercut = true, Straight = true, FlamePunch = true,
	RisingFist = true, Breaker = true, PalmStrike = true, TwinPalm = true, Ascend = true,
	AirJab = true, AirCross = true, AirHook = true, AirAxe = true, AirSlam = true }
local UPWARD = { Uppercut = true, RisingFist = true, Ascend = true }
-- SMEARS (Skullgirls GDC talk + video study 3, 2026-11-21 round 5): on the frames where a fist moves FAST, one
-- frame-long ghost of the fist's path is drawn between where it was last frame and where it is now - a tapered pale
-- beam (wide at the fist, nothing at the tail), gone in ~0.05 s. Only the fastest frames qualify (fist speed relative
-- to the body over SMEAR_MIN studs/s), so slow wind-ups and recoveries never smear. Beams only, never Trails.
local SMEAR_MIN = 20
local function smearBeam(a, b, w, c)
	local h = attachAt(CFrame.new(a))
	local A0 = Instance.new("Attachment"); A0.Parent = h
	local A1 = Instance.new("Attachment"); A1.Parent = h
	A0.WorldPosition = a; A1.WorldPosition = b
	local bm = Instance.new("Beam")
	bm.Attachment0 = A0; bm.Attachment1 = A1; bm.FaceCamera = true; bm.Segments = 1
	bm.LightEmission = 0.35; bm.LightInfluence = 0.4; bm.Brightness = 1.5; bm.Color = ColorSequence.new(c)
	bm.Width0 = 0; bm.Width1 = w
	bm.Parent = h
	animate(0.055, function(x)
		bm.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.6, 0.45 + 0.55 * x), NumberSequenceKeypoint.new(1, 0.25 + 0.75 * x) })
	end, function() h:Destroy() end)
end
-- watch one fist from just before its strike frame to just after; smear every frame it moves fast enough
local function smearWatch(char, side, t0, t1, color)
	local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not (hand and hrp) then return end
	local w = math.max(hand.Size.X, hand.Size.Z) * 1.25
	task.delay(math.max(0, t0), function()
		local last, lastT
		local stopAt = os.clock() + (t1 - t0)
		local conn
		conn = RunService.RenderStepped:Connect(function()
			if os.clock() > stopAt or not hand.Parent then conn:Disconnect(); return end
			local p = hrp.CFrame:PointToObjectSpace(hand.Position)               -- relative to the body (lunges don't smear)
			local now = os.clock()
			if last and now > lastT then
				local v = (p - last).Magnitude / (now - lastT)
				if v > SMEAR_MIN then
					local a, b = hrp.CFrame:PointToWorldSpace(last), hand.Position
					smearBeam(a - (b - a) * 0.25, b, w, color)                  -- reaches a little behind last frame's spot
				end
			end
			last, lastT = p, now
		end)
	end)
end
function FX.Move(d)
	local char = d.char; if not char then return end
	local atk = A[d.name]; if not atk then return end
	-- v4 Phase 1: your own predicted move is already this far in - shift every timed effect by that much
	local lead = 0
	local prr = recs[char] and recs[char].pred
	if char == player.Character and prr and prr.name == d.name then lead = os.clock() - prr.t0 - prr.stopAcc end
	if STRING[d.name] then
		for _, hit in ipairs(atk.hits or {}) do
			if hit.side then smearWatch(char, hit.side, hit.t - 0.12 - lead, hit.t + 0.03 - lead, d.awake and Color3.fromRGB(255, 225, 190) or PALE) end
		end
	end
	-- every punch pushes air: a gust leaves the fist at the strike frame, landed or not
	-- Phase 4 (item 17): light punches push no gust any more; only finishers do
	if STRING[d.name] and atk.hits and atk.hits[1] and atk.hits[1].fin and d.name ~= "AirSlam" then
		local hit = atk.hits[1]
		task.delay(math.max(0, hit.t - lead), function()
			local hand = char:FindFirstChild((hit.side == "L" and "Left" or "Right") .. "Hand")
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not (hand and hrp) then return end
			local dir = hrp.CFrame.LookVector
			if UPWARD[d.name] then dir = (dir + Vector3.yAxis * 1.2).Unit end
			windGust(hand.Position + dir * 0.6, dir, (d.name == "FlamePunch" or d.name == "Breaker") and 1.3 or 1.0)
		end)
	end
	if d.name == "FlamePunch" then
		local th, ff = atk.fx.thruster, atk.fx.fistFire
		task.delay(math.max(0, ff[1] - lead), function() if char.Parent then fistFire(char, ff[3], ff[2] - ff[1]) end end)
		-- charge: flame lines rush INTO the fist while it's cocked back
		for i = 0, 2 do
			task.delay(math.max(0, ff[1] + 0.02 + i * 0.05 - lead), function()
				local hand = char:FindFirstChild("RightHand"); if not hand then return end
				for _ = 1, 3 do
					local o = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5).Unit * (3 + math.random() * 1.5)
					streak(hand.Position + o, hand.Position, 0.5, 0.05, GOLD, CORE, 0.06, 0.1)
				end
			end)
		end
		task.delay(math.max(0, th[1] - lead), function()
			if not char.Parent then return end
			palmJet(char, th[3], th[2] - th[1], d.awake and 6 or 4.5, d.awake and 1.6 or 1.2, d.awake and ORANGE or GOLD)
			local pos = palmFrame(char, th[3])
			if pos then userWind("Pulse", pos, -char.HumanoidRootPart.CFrame.LookVector, d.awake and 0.4 or 0.3, 0.2) end
		end)
	end
end

function FX.Hit(d)
	local pos, dir = d.pos, d.dir
	local heavy, fin = d.heavy, d.fin
	if d.landed and d.char and recs[d.char] then
		recs[d.char].stopUntil = os.clock() + (((d.flame or d.counter) and 0.13) or ((heavy or fin) and 0.1) or 0.065)
	end
	-- Phase 4 (2026-11-21, item 17): combat strings stay LIGHT - a small fist flash + one fire streak per punch,
	-- and one fire burst on finishers only. No rings, stars or stacks.
	local hitDir = UPWARD[d.name] and (dir + Vector3.yAxis * 1.2).Unit or (d.name == "AirSlam" and (dir - Vector3.yAxis * 1.5).Unit) or dir
	local k = d.awake and 1.2 or 1
	local c1 = d.awake and ORANGE or GOLD
	local len = (d.flame and 5) or (fin and 4) or 2.6
	streak(pos - hitDir * len * k, pos + hitDir * 0.5, 0, ((d.flame and 0.8) or (fin and 0.5) or 0.3) * k, CORE, c1, fin and 0.14 or 0.1, 0.04)
	bloom(pos, ((d.flame and 1.8) or (fin and 1.1) or 0.55) * k, fin and 0.24 or 0.14, d.flame and ORANGE or PALE)
	if fin and d.landed then burst(CFrame.lookAt(pos, pos + hitDir), d.flame and 1.1 or 0.75, d.flame and 18 or 10, 1.1) end
	if d.landed then shake(pos, (d.flame and 0.8) or (fin and 0.5) or 0.15) end
	-- 2026-11-21 polish (reference study): impact = FLASH -> SHAPE -> LINGER. Finishers get the "shape" beat: one thin
	-- air ring round the punch line (0.22 s). The defender FOLDS away from the hit (Tekken), and the attacker's own
	-- camera gets a small FOV punch on a landed finisher.
	if fin and d.landed then flameRing(pos, hitDir, 0.5 * k, 2.4 * k, 0.22, PALE) end
	if d.targets then
		local tw = (d.name == "Hook" or d.name == "AirHook") and 22 or ((d.name == "Jab" or d.name == "Cross" or d.name == "AirJab" or d.name == "AirCross") and 7 or 0)
		for _, m in ipairs(d.targets) do flinch(m, hitDir, (d.flame and 30) or (fin and 24) or 12, tw) end
	end
	if fin and d.landed and d.char == player.Character then fovPunch(4) end
	-- round 4: the Flame Punch is a BIG hit -> the full impact kit (fire bits flung in a ring + a floor glow card);
	-- a COUNTER hit (you hit them during their startup) gets a gold "COUNTER" pop and the long hitstop
	if d.flame and d.landed then impactKit(pos, -hitDir, 1.3 * k, d.awake and ORANGE or GOLD) end
	if d.counter and d.landed then counterText(pos) end
	if d.char == player.Character and d.landed and not (heavy or fin) then PRED.busyUntil = math.min(PRED.busyUntil, os.clock() + 0.07) end
end

-- hit flinch: fold the defender's upper body away from the hit for ~0.25 s (layered on its root joint after the Animator)
local flinching = {}
local function flinchJoint(j, axis, deg, twist, delay)
	local rec = flinching[j] or { applied = CFrame.identity }
	flinching[j] = rec; rec.t0 = os.clock() + (delay or 0); rec.deg = deg; rec.axis = axis; rec.twist = twist or 0
	if rec.conn then return end
	rec.conn = RunService.PreSimulation:Connect(function()
		local e = math.max(0, os.clock() - rec.t0)
		local amt = e < 0.05 and (e / 0.05) or math.max(0, 1 - (e - 0.05) / 0.22) ^ 2
		local want = CFrame.fromAxisAngle(rec.axis, math.rad(rec.deg) * amt) * CFrame.Angles(0, math.rad(rec.twist) * amt, 0)
		if not j.Parent then rec.conn:Disconnect(); flinching[j] = nil; return end
		-- the Animator may have rewritten Transform this frame; only undo our last offset if it's still there
		local cur = j.Transform
		local base = (rec.last and cur == rec.last) and cur * rec.applied:Inverse() or cur
		if e > 0.3 then j.Transform = base; rec.conn:Disconnect(); flinching[j] = nil; return end
		j.Transform = base * want
		rec.applied, rec.last = want, j.Transform
	end)
end
flinch = function(model, dir, deg, twist)
	if not (model and model.Parent) then return end
	local hrp = model:FindFirstChild("HumanoidRootPart")
	local j = (hrp and hrp:FindFirstChild("RootJoint")) or (model:FindFirstChild("LowerTorso") and model.LowerTorso:FindFirstChild("Root"))
	if not (hrp and j and j:IsA("Motor6D")) then return end
	local local_ = hrp.CFrame:VectorToObjectSpace(dir * Vector3.new(1, 0, 1))
	if local_.Magnitude < 0.01 then return end
	local_ = local_.Unit
	local axis = Vector3.new(-local_.Z, 0, local_.X)                 -- tip about the horizontal axis across the hit
	local tw = (twist or 0) * (local_.X >= 0 and -1 or 1)            -- a hook from the right turns them to their left
	flinchJoint(j, axis, deg, tw, 0)
	local head = model:FindFirstChild("Head")
	local nj = (head and head:FindFirstChild("Neck")) or (model:FindFirstChild("Torso") and model.Torso:FindFirstChild("Neck"))
	if nj and nj:IsA("Motor6D") then flinchJoint(nj, axis, deg * 0.6, tw * 0.8, 0.035) end   -- v6: the head whips a beat late
end
-- small FOV punch for the attacker on a landed finisher (skipped while flying: flight drives the FOV itself)
fovPunch = function(by)
	local char = player.Character
	if char and char:GetAttribute("XGFlying") then return end
	local cam = workspace.CurrentCamera
	local base = cam.FieldOfView
	animate(0.2, function(a) cam.FieldOfView = base + by * math.sin(math.pi * math.min(1, a * 1.4)) * (1 - a) end, function() cam.FieldOfView = base end)
end

-- wall splat: the target slams flat against the wall (a hard flash + short lines off the wall)
function FX.WallSplat(d)
	local n = d.normal or Vector3.zAxis
	impactKit(d.pos + n * 0.1, n, 1.2, PALE)
	impactStar(d.pos + n * 0.3, n, 6, 3, 0.14, CORE, PALE, 0.4, 0.15)
	shake(d.pos, 0.55)
	-- round 4 (Tekken wall-break beat, kept small): the attacker's camera punches IN on the splat
	if d.by and d.by == player.Character then fovPunch(-7) end
end
-- floor bounce after a Meteor Slam: a flash on the floor and a few lines kicked up (the first bounce only gets fire)
function FX.Bounce(d)
	if d.first then impactKit(d.pos, Vector3.yAxis, 1.5, ORANGE, true); debris(d.pos, 1, 5)
	else bloom(d.pos + Vector3.yAxis * 0.3, 1, 0.2, PALE) end
	impactStar(d.pos + Vector3.yAxis * 0.3, Vector3.yAxis, 7, 3.5, 0.16, CORE, d.first and GOLD or PALE, 0.45, 0.25)
	if d.first then burst(CFrame.lookAt(d.pos, d.pos + Vector3.yAxis), 0.8, 10, 1.0, true) end
	shake(d.pos, 0.7)
end

function FX.Dmg(d) dmgNumber(d.part, d.amount, d.kind) end

-- equip: the gloves are SUMMONED - palms up, fire rises from them, the gloves form out of the flame, fists clench
-- and bump together (choreography: XGlovesMotion "Summon")
function FX.SummonGloves(d)
	local char = d.char; if not char then return end
	local parts = {}
	for _, p in ipairs(char:GetChildren()) do
		if p:IsA("BasePart") and p:FindFirstChild("XGWeld") then table.insert(parts, p); p.LocalTransparencyModifier = 1 end
	end
	animate(1.0, function(x)
		local t = x * 1.0
		local vis = math.clamp((t - 0.38) / 0.3, 0, 1)
		for _, p in ipairs(parts) do if p.Parent then p.LocalTransparencyModifier = 1 - vis end end
	end, function() for _, p in ipairs(parts) do if p.Parent then p.LocalTransparencyModifier = 0 end end end)
	task.delay(0.3, function()
		if not char.Parent then return end
		for _, side in ipairs({ "L", "R" }) do
			palmJet(char, side, 0.45, 2.6, 1.1, GOLD)
			local pos = palmFrame(char, side)
			if pos then
				flameRing(pos, Vector3.yAxis, 1.6, 0.3, 0.3, GOLD)
				for _ = 1, 4 do
					local o = Vector3.new(math.random() - 0.5, math.random() * 0.3, math.random() - 0.5).Unit * 2.4
					streak(pos + o, pos, 0.35, 0.05, GOLD, CORE, 0.06, 0.12)
				end
			end
		end
	end)
	task.delay(0.78, function()
		local l, r = palmFrame(char, "L"), palmFrame(char, "R")
		if not (l and r) then return end
		local mid = (l + r) / 2
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local fwd = hrp and hrp.CFrame.LookVector or Vector3.zAxis
		bloom(mid, 1.1, 0.25, GOLD)
		impactStar(mid, Vector3.yAxis, 8, 2.6, 0.14, CORE, GOLD, 0.35, 0.2)
		flameRing(mid, fwd, 0.3, 2.2, 0.25, PALE)
		burst(CFrame.new(mid), 0.5, 8, 0.8, true)
	end)
end

function FX.AwakenSeq(d)
	local char = d.char; if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	if char == player.Character then screenCut() end
	-- 0-0.7: embers spiral in, gloves smoulder, ground ring tightens
	local ground = hrp.Position - V(0, 2.8, 0)
	local swirl = mesh("FlameSpiral", EMBER, 0.5)
	animate(0.74, function(a)
		local s = 6 - 4 * a
		swirl.Size = V(s, 4 + 2 * a, s); swirl.CFrame = CFrame.new(ground) * CFrame.Angles(0, a * 10, 0) * CFrame.new(0, 2 + a, 0)
		swirl.Transparency = 0.6 - 0.3 * a
	end, function() swirl:Destroy() end)
	for i = 0, 2 do task.delay(i * 0.2, function() if char.Parent then flameRing(ground, Vector3.yAxis, 5 - i, 1.2, 0.4, EMBER) end end) end
	task.delay(0.3, function() if char.Parent then burst(hrp.CFrame, 0.7, 10, 1, true) end end)
	-- 0.76: EXPLODE - pillar of fire, double shockwave, white bloom, cone, embers, big shake
	task.delay(0.76, function()
		if not char.Parent then return end
		local p = hrp.Position
		bloom(p, 2.6, 0.45, ORANGE)                -- calmer awakening (2026-11-21): everything about half the old size
		if WINDFX and WINDFX:FindFirstChild("Gale") then
			local g = attachAt(CFrame.new(ground)); local gl = WINDFX.Gale:Clone(); gl.Parent = g
			for _, e in ipairs(gl:GetDescendants()) do if e:IsA("ParticleEmitter") then e:Emit(e:GetAttribute("EmitCount") or 2) end end
			task.delay(1.5, function() g:Destroy() end)
		end
		local pillar = mesh("FlamePlume", ORANGE, 0.2)
		local core = mesh("FlamePlume", CORE, 0.1)
		local spiral = mesh("FlameSpiral", GOLD, 0.2)
		animate(1.1, function(a)
			local up = 1 - (1 - math.min(1, a / 0.25)) ^ 3
			local fade = math.max(0, (a - 0.45) / 0.55)
			local H = 11 * up
			pillar.Size = V(4.5 * (1 - 0.5 * fade), 4.5 * (1 - 0.5 * fade), math.max(0.1, H)); pillar.CFrame = axisCF(ground, Vector3.yAxis) * CFrame.Angles(0, 0, a * 6) * CFrame.new(0, 0, H / 2)
			core.Size = V(2, 2, math.max(0.1, H * 0.8)); core.CFrame = axisCF(ground, Vector3.yAxis) * CFrame.new(0, 0, H * 0.4)
			spiral.Size = V(5.5, math.max(0.1, H * 0.9), 5.5); spiral.CFrame = CFrame.new(ground) * CFrame.Angles(0, -a * 12, 0) * CFrame.new(0, H * 0.45, 0)
			pillar.Transparency = 0.2 + 0.8 * fade; core.Transparency = 0.1 + 0.9 * fade; spiral.Transparency = 0.2 + 0.8 * fade
		end, function() pillar:Destroy(); core:Destroy(); spiral:Destroy() end)
		burst(hrp.CFrame, 1.1, 14, 1.1)
		light(p, ORANGE, 22, 3, 0.9)
		shake(p, 0.7)
	end)
end

function FX.CalmSeq(d)
	local char = d.char; if not char then return end
	for _, side in ipairs({"L", "R"}) do
		local pos = palmFrame(char, side)
		if pos then burst(CFrame.new(pos), 0.6, 10, 1, true) end
	end
end

-- HOLD Z: the user's own WIND (WindChargeVFX.FeetWind = their `wind ` emitters) builds round the feet the longer Z is held,
-- a pulse ring every beat, and a small white-hot core grows in the front palm. Ends when XFire arrives (or max).
local charging = {}
function FX.XCharge(d)
	local char = d.char; if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	if charging[char] then charging[char]() end
	local feet = attachAt(CFrame.new(hrp.Position - V(0, 2.9, 0)))
	local emitters = {}
	if WINDFX and WINDFX:FindFirstChild("FeetWind") then
		local fw = WINDFX.FeetWind:Clone(); fw.Parent = feet
		for _, e in ipairs(fw:GetDescendants()) do
			if e:IsA("ParticleEmitter") then table.insert(emitters, { e = e, rate = e:GetAttribute("TargetRate") or 4 }) end
		end
	end
	local pulseT = WINDFX and WINDFX:FindFirstChild("Pulse")
	local core = mesh("BloomOrb", CORE, 0.2)
	-- 2026-11-21 Pew-style: a ball of fire held in the palm, gold crescents orbiting it, black wisps rising (grows with charge)
	local ball = attachAt(CFrame.new())
	local bf = VFX.HandFlames:Clone(); bf.Parent = ball
	local ballE = {}
	for _, e in ipairs(bf:GetChildren()) do
		if e:IsA("ParticleEmitter") and e.Name ~= "Burst" and e.Name ~= "Smoke" and e.Name ~= "Flames" and e.Name ~= "Outer" then
			e.Enabled = true; e.Size = scaleNS(e.Size, 1.3)
			table.insert(ballE, { e = e, rate = e.Rate * (e.Name == "Crescent" and 6 or (e.Name == "Wisps" and 3 or 2)) })
		elseif e:IsA("PointLight") then e.Enabled = true; e.Range = 12 end
	end
	local ball3d = Fire3D.new(ball, 0.7, nil, 1.3)                  -- the 3D fireball held in the palm (grows with the charge)
	local t0, alive, nextPulse = os.clock(), true, 0
	local conn
	local function stop()
		if not alive then return end
		alive = false; charging[char] = nil
		if conn then conn:Disconnect() end
		core:Destroy()
		for _, x in ipairs(ballE) do x.e.Rate = 0 end
		ball3d:Destroy()
		task.delay(0.8, function() ball:Destroy() end)
		for _, x in ipairs(emitters) do x.e.Rate = 0 end
		task.delay(1.6, function() feet:Destroy() end)
	end
	charging[char] = stop
	conn = RunService.RenderStepped:Connect(function()
		if not (char.Parent and hrp.Parent) then stop(); return end
		local t = os.clock() - t0
		if t > (d.max or 2.2) + 0.3 then stop(); return end
		local a = math.min(1, t / (d.max or 2.2))
		feet.CFrame = CFrame.new(hrp.Position - V(0, 2.9, 0))
		for _, x in ipairs(emitters) do x.e.Rate = x.rate * (0.35 + 0.65 * a) end
		if pulseT and t >= nextPulse then
			nextPulse = t + 0.55 - 0.25 * a
			local p = pulseT:Clone(); p.Parent = feet
			for _, e in ipairs(p:GetDescendants()) do if e:IsA("ParticleEmitter") then e:Emit(e:GetAttribute("EmitCount") or 1) end end
			task.delay(1, function() p:Destroy() end)
		end
		local pos, n = palmFrame(char, "R")
		if pos then
			local r = 0.25 + 0.75 * a
			core.Size = Vector3.one * r; core.CFrame = CFrame.new(pos + n * (0.2 + r * 0.3))
			core.Transparency = 1          -- the fire ball replaces the white orb
			ball.CFrame = CFrame.new(pos + n * (0.3 + r * 0.4))
			for _, x in ipairs(ballE) do x.e.Rate = x.rate * (0.3 + 0.9 * a) end
			ball3d:SetHeight(0.7 + 1.3 * a)
		end
	end)
end

function FX.XFire(d)
	local char = d.char
	local origin, dir, L, R = d.origin, d.dir, d.length, d.radius
	local pos, n = char and palmFrame(char, "R")
	if pos then origin = pos + dir * 0.5 end            -- the blast leaves the front palm
	if charging[char] then charging[char]() end
	-- 2026-11-21 Pew-style: the blast is a STREAM of big tumbling fire clumps + spark streaks (organic silhouette);
	-- the textured beam is only a thin white-hot core line down the middle (a wide beam read as a flat panel)
	local beam = fireBeam()
	beam.halo.Texture = ""; beam.body.Texture = ""; beam.core.Texture = ""      -- a clean hot line (the strip banded when thin)
	animate(d.dur, function(a)
		local grow = 1 - (1 - math.min(1, a * 5)) ^ 3
		local fade = math.max(0, (a - 0.72) / 0.28)
		beam.set(origin, dir, math.max(0.1, L * grow), 0.35 * (1 + 0.04 * math.sin(os.clock() * 50)), fade)
	end, function() beam.destroy() end)
	do   -- the blast: a STREAM of 3D flames (Blender meshes) roaring out along the beam
		local j3 = Fire3D.jet(function() return origin, dir end, { rate = 110, len = L, width = R * 0.45, life = 0.45, spread = 0.9 })
		task.delay(d.dur * 0.75, function() j3:Stop() end)
	end
	bloom(origin + dir * 1.5, 2.4 + (d.power or 0.5), 0.4, ORANGE)
	burst(CFrame.lookAt(origin + dir * L * 0.6, origin + dir * L), 2.2, 26, 1.2)
	windGust(origin, dir, 1.6 + (d.power or 0.5))
	local hrpX = char and char:FindFirstChild("HumanoidRootPart")
	if hrpX then userWind("Gale", hrpX.Position - V(0, 2.9, 0), Vector3.yAxis, 0.35 + 0.3 * (d.power or 0.5), 0.2) end
	shake(origin, 0.9 + 0.6 * (d.power or 0.5))
	light(origin + dir * 6, ORANGE, 34, 5, d.dur)
end

-- 2026-11-22 Burning / Big Bang Axle rework (stickman reference, 3:44-3:58): the fist ENGULFED in a ball of fire, and a
-- long RIBBON of flame streaming back from the fist past the body while it flies (the eroding fire strip as a beam +
-- eroding flame tongues thrown back, left in the world so the dash pulls the ribbon out behind it). Big Bang = 1.45x.
-- The left-palm thruster still drives the dash.
function FX.AxleDash(d)
	local char = d.char; if not char then return end
	palmJet(char, "L", d.dur + 0.35, 6, 1.6, ORANGE)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp then userWind("Gale", hrp.Position - hrp.CFrame.LookVector, -hrp.CFrame.LookVector, 0.3, 0.2) end
	task.delay(0.05, function() if char.Parent then fistFire(char, "R", d.dur + 0.1) end end)
	local hand = char:FindFirstChild("RightHand")
	if not (hand and hrp) then return end
	local k = d.big and 1.45 or 1
	local function fistPos()
		local p, n = palmFrame(char, "R")
		return p and (p + n * 0.3) or hand.Position
	end
	local ball = Fire3D.new(hand, 1.15 * k, fistPos, 1.7)
	ball:SetBrightnessK(0.85)
	local rib = fireBeam()
	local jet = Fire3D.jet(function()
		if not hand.Parent then return nil end
		return fistPos(), (-hrp.CFrame.LookVector + Vector3.new(0, 0.05, 0)).Unit
	end, { rate = 90, len = 6 * k, width = 1.0 * k, life = 0.26, spread = 0.35, locked = true })
	animate(d.dur + 0.35, function(x)
		if not (hand.Parent and hrp.Parent) then return end
		local back = (-hrp.CFrame.LookVector + Vector3.new(0, 0.05, 0)).Unit
		local L = (4 + 6 * math.min(1, x * 3)) * k                       -- the ribbon pulls out as the dash speeds up
		rib.set(fistPos(), back, L, 0.85 * k, math.max(0, (x - 0.72) / 0.28))
	end, function() rib.destroy(); jet:Stop(); ball:Destroy() end)
end
-- the impact's anime STREAK LINES (stickman reference: white lines bursting out of the explosion): thin white-gold
-- sparks thrown out in every direction, high speed + high drag, gone in a quarter of a second
local function streakBurst(pos, n, r)
	local h = attachAt(CFrame.new(pos))
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxassetid://82895092147127"; e.Orientation = Enum.ParticleOrientation.VelocityParallel; e.Rotation = NumberRange.new(90)
	e.EmissionDirection = Enum.NormalId.Top; e.SpreadAngle = Vector2.new(180, 180)
	e.Speed = NumberRange.new(r * 22, r * 40); e.Drag = 7; e.Lifetime = NumberRange.new(0.18, 0.28); e.Rate = 0
	e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 3; e.ZOffset = 2
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55 * r), NumberSequenceKeypoint.new(1, 0) })
	e.Color = ColorSequence.new(Color3.fromRGB(255, 250, 235), Color3.fromRGB(255, 190, 80))
	e.Parent = h
	e:Emit(n)
	task.delay(0.6, function() h:Destroy() end)
end

function FX.AxleBlast(d)
	local char = d.char
	local pos, dir = d.pos, d.dir
	local ppos = char and palmFrame(char, "R")
	if ppos then pos = ppos + dir * 0.5 end
	-- v4 Phase 3: one read - the impact kit (empty frame, one-two flash, fire bits, floor glow) + a 3D flame burst + gust
	impactKit(pos + dir * 2, -dir, 2.2, ORANGE, true)
	Fire3D.burst(pos + dir * 2, 1.6, 6, 0.6)
	streakBurst(pos + dir * 2, 16, 1.1)
	windGust(pos, dir, 2)
	shake(pos, d.hit and 1.1 or 0.6)
end

function FX.ZeroWindup(d)
	local char = d.char; if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	local glow = mesh("FlameRing", ICE, 0.3)                           -- (off: draws nothing)
	local orb = mesh("BloomOrb", ICE, 0.5, Enum.Material.ForceField)  -- v4 Phase 3: a glowing ice shell, not a solid Neon blob
	do  -- v6: the inverse shockwave - a flat ice ring closing in on the hands, twice through the wind-up
		local pl, pr = palmFrame(char, "L"), palmFrame(char, "R")
		if pl and pr then
			local mid = (pl + pr) / 2 + hrp.CFrame.LookVector * 0.6
			flameRing(mid, hrp.CFrame.LookVector, 3.2, 0.3, math.max(0.2, d.dur * 0.55), ICE)
			task.delay(d.dur * 0.45, function() if hrp.Parent then flameRing(mid, hrp.CFrame.LookVector, 2.4, 0.3, math.max(0.18, d.dur * 0.5), Color3.fromRGB(230, 245, 255)) end end)
		end
	end
	animate(d.dur + 0.4, function(a)
		local pl, nl = palmFrame(char, "L"); local pr = palmFrame(char, "R")
		if not (pl and pr) then return end
		local mid = (pl + pr) / 2 + hrp.CFrame.LookVector * 0.6
		local r = 1.8 - 1.2 * math.min(1, a * 1.5)
		glow.Size = V(r * 2, 0.15, r * 2); glow.CFrame = ringCF(mid, hrp.CFrame.LookVector) * CFrame.Angles(0, -a * 8, 0)
		orb.Size = Vector3.one * (0.3 + 0.9 * a); orb.CFrame = CFrame.new(mid)
		glow.Transparency = 0.3 + 0.7 * math.max(0, a - 0.7) / 0.3; orb.Transparency = 0.5 + 0.5 * math.max(0, a - 0.75) / 0.25
	end, function() glow:Destroy(); orb:Destroy() end)
end

function FX.ZeroFire(d)
	local target = d.target
	local char = d.char
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then flameRing(hrp.Position + d.dir * 2, d.dir, 0.5, 4, 0.35, ICE); bloom(hrp.Position + d.dir * 2, 1.4, 0.25, ICE) end
	if not target then return end
	local troot = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
	if not troot then return end
	local _, size = target:GetBoundingBox()
	local h = math.max(size.Y, 4)
	local ice = mesh("IceCluster", ICE, 0.25, Enum.Material.Ice)
	local ice2 = mesh("IceCluster", Color3.fromRGB(220, 240, 255), 0.45, Enum.Material.Glass)
	local base = troot.Position - V(0, h * 0.5, 0)
	local full = V(math.max(size.X, size.Z) * 1.4, h * 1.15, math.max(size.X, size.Z) * 1.4)
	animate(0.18, function(a)
		ice.Size = full * (0.2 + 0.8 * a); ice2.Size = full * 0.85 * (0.2 + 0.8 * a)
		ice.CFrame = CFrame.new(base + V(0, ice.Size.Y / 2, 0)); ice2.CFrame = CFrame.new(base + V(0, ice2.Size.Y / 2, 0)) * CFrame.Angles(0, math.rad(40), 0)
	end)
	shake(troot.Position, 0.4)
	light(base + V(0, 0.5, 0), ICE, full.X * 3, 2, d.dur + 0.3)   -- v6: the frozen floor (fake-light floor card; floorGlow is defined later)
	task.delay(d.dur, function()
		animate(0.3, function(a) ice.Transparency = 0.25 + 0.75 * a; ice2.Transparency = 0.45 + 0.55 * a end, function() ice:Destroy(); ice2:Destroy() end)
	end)
end

function FX.FlightStart(d)
	local char = d.char; if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	bloom(hrp.Position - V(0, 2, 0), 1.8, 0.3, ORANGE)
	windGust(hrp.Position - V(0, 2.6, 0), Vector3.yAxis, 1.6)
end

-- 2026-11-21 (user): pressing a move while airborne (jumping, not flying) HOLDS you in the air for the move - no falling
-- animation - so the air variants are easy to use. A move that drives you (Dash: slams, dives) releases the hold.
local airAtt, airUntil = nil, 0
local function airRelease()
	if not airAtt then return end
	airAtt:Destroy(); airAtt = nil
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true); hum:ChangeState(Enum.HumanoidStateType.Freefall) end
end
local function airHold(dur)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and hrp) or char:GetAttribute("XGFlying") or char:FindFirstChild(TOOL_NAME) == nil then return end
	if not airAtt and hum.FloorMaterial ~= Enum.Material.Air then return end
	airUntil = math.max(airUntil, os.clock() + dur)
	if airAtt then return end
	local att = Instance.new("Attachment"); att.Name = "XGAirHold"; att.Parent = hrp
	local lv = Instance.new("LinearVelocity"); lv.Attachment0 = att; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
	lv.LineDirection = Vector3.yAxis; lv.LineVelocity = 0; lv.MaxForce = 1e6; lv.RelativeTo = Enum.ActuatorRelativeTo.World; lv.Parent = att
	airAtt = att
	hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
	hum:ChangeState(Enum.HumanoidStateType.Running)
	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
			local n = (tr.Name .. (tr.Animation and tr.Animation.Name or "")):lower()
			if n:find("fall") or n:find("jump") then tr:Stop(0.1) end
		end
	end
end
RunService.Heartbeat:Connect(function()
	if airAtt and (os.clock() > airUntil or not airAtt.Parent) then airRelease() end
end)

-- Phase 4 juggle (target side): another X-Gloves user launched YOU - your client carries you 4.2 in front / 0.6 up of
-- them until XGJuggleUntil (the server sets XGJuggleBy / XGJuggleUntil on your character)
local jug
RunService.Heartbeat:Connect(function()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local by, untilT = char and char:GetAttribute("XGJuggleBy"), char and char:GetAttribute("XGJuggleUntil")
	local other = by and Players:FindFirstChild(by)
	local ohrp = other and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
	if hrp and ohrp and untilT and workspace:GetServerTimeNow() < untilT then
		if not jug or jug.att.Parent ~= hrp then
			if jug then jug.att:Destroy() end
			local att = Instance.new("Attachment"); att.Name = "XGJuggled"; att.Parent = hrp
			local ap = Instance.new("AlignPosition"); ap.Mode = Enum.PositionAlignmentMode.OneAttachment; ap.Attachment0 = att
			ap.MaxForce = 1e6; ap.Responsiveness = 60; ap.MaxVelocity = 160; ap.Position = hrp.Position; ap.Parent = att
			local ao = Instance.new("AlignOrientation"); ao.Mode = Enum.OrientationAlignmentMode.OneAttachment; ao.Attachment0 = att
			ao.MaxTorque = 1e6; ao.Responsiveness = 40; ao.CFrame = hrp.CFrame.Rotation; ao.Parent = att
			jug = { att = att, ap = ap, ao = ao }
		end
		local f = ohrp.CFrame.LookVector * Vector3.new(1, 0, 1)
		f = f.Magnitude > 0.1 and f.Unit or Vector3.new(0, 0, -1)
		jug.ap.Position = ohrp.Position + f * 4.2 + Vector3.new(0, 0.6, 0)
		jug.ao.CFrame = CFrame.lookAt(Vector3.zero, -f)
	elseif jug then jug.att:Destroy(); jug = nil end
end)

local dashAtt
remote.OnClientEvent:Connect(function(kind, a, b, c, d)
	if kind == "FX" then
		local f = FX[a]
		if f then
			local ok, err = pcall(f, b)
			if not ok then warn("XGlovesClient FX", a, err) end
		end
	elseif kind == "FlyPush" then           -- v4: a move shoves you while flying (velocity a for b seconds)
		if fl then fl.vel = a; fl.pushUntil = os.clock() + (b or 0.2) end
	elseif kind == "Rise" then             -- Phase 4 launcher: rise with the launched target, then hang for the juggle
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		airRelease()
		local att = Instance.new("Attachment"); att.Name = "XGRise"; att.Parent = hrp
		local lv = Instance.new("LinearVelocity"); lv.Attachment0 = att; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		lv.MaxForce = 1e6; lv.VectorVelocity = a; lv.RelativeTo = Enum.ActuatorRelativeTo.World; lv.Parent = att
		PRED.juggleUntil = os.clock() + (b or 0.2) + (c or 1.5)
		task.delay(b or 0.2, function()
			att:Destroy()
			if hrp.Parent then hrp.AssemblyLinearVelocity = Vector3.zero; airHold(c or 1.5) end
		end)
	elseif kind == "AirHang" then          -- Phase 4: each air hit sets how long you keep hanging
		if airAtt then airUntil = os.clock() + a else airHold(a) end
		PRED.juggleUntil = math.max(PRED.juggleUntil, os.clock() + a)
	elseif kind == "Knock" then
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.AssemblyLinearVelocity = a end
	elseif kind == "Dash" then
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		if math.abs(a.Y) > 5 then airRelease() end            -- a slam / dive / launch ends the air hold
		-- 2026-11-21 (user): combat-string lunges only move you if you HOLD movement toward where you punch
		if d == "string" then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local md = hum and hum.MoveDirection or Vector3.zero
			if md.Magnitude < 0.1 or a.Magnitude < 0.01 or md.Unit:Dot(a.Unit) < 0.3 then return end
		end
		if dashAtt then dashAtt:Destroy() end
		local att = Instance.new("Attachment"); att.Name = "XGDash"; att.Parent = hrp
		local lv = Instance.new("LinearVelocity")
		lv.Attachment0 = att; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		lv.MaxForce = 1e6; lv.VectorVelocity = a; lv.RelativeTo = Enum.ActuatorRelativeTo.World; lv.Parent = att
		dashAtt = att
		-- no tripping while a move drives you (a slam into the floor knocked the player flat, 2026-11-21)
		local dhum = char:FindFirstChildOfClass("Humanoid")
		if dhum then dhum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false); dhum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false) end
		task.delay(b + 0.4, function()
			if dhum and dashAtt == nil then dhum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true); dhum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true) end
		end)
		task.delay(b, function() if dashAtt == att then dashAtt = nil end; att:Destroy() end)
		if a.Y < -20 then      -- a downward slam ends the moment the floor is in reach
			local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { char, fx }
			local gconn
			gconn = RunService.Heartbeat:Connect(function()
				if dashAtt ~= att then gconn:Disconnect(); return end
				if workspace:Raycast(hrp.Position, V(0, -4.2, 0), rp) then
					gconn:Disconnect(); dashAtt = nil; att:Destroy()
					hrp.AssemblyLinearVelocity = V(0, -10, 0)
				end
			end)
		end
		if c then      -- stop on contact: anyone with a Humanoid just ahead ends the dash (no shoving them along)
			local params = OverlapParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = {char}
			local dir = a.Unit
			local conn
			conn = RunService.Heartbeat:Connect(function()
				if dashAtt ~= att then conn:Disconnect(); return end
				for _, p in ipairs(workspace:GetPartBoundsInRadius(hrp.Position + dir * 2.2, 2.2, params)) do
					local m = p:FindFirstAncestorOfClass("Model")
					while m and not m:FindFirstChildOfClass("Humanoid") and m.Parent ~= workspace do m = m:FindFirstAncestorOfClass("Model") end
					if m and m:FindFirstChildOfClass("Humanoid") then
						conn:Disconnect(); dashAtt = nil; att:Destroy()
						hrp.AssemblyLinearVelocity = V(0, hrp.AssemblyLinearVelocity.Y, 0)
						return
					end
				end
			end)
		end
	elseif kind == "Face" then             -- HYPER lock-on: turn to the target
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if hrp and typeof(a) == "Vector3" then
			local p = hrp.Position
			local to = V(a.X, p.Y, a.Z)
			if (to - p).Magnitude > 0.3 then hrp.CFrame = CFrame.lookAt(p, to) end
		end
	elseif kind == "Orbit" then            -- Cyclone Drive: a tight jet orbit round the centre for c seconds
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (hrp and hum) then return end
		local centre, radius, dur = a, b, c
		local att = Instance.new("Attachment"); att.Name = "XGOrbit"; att.Parent = hrp
		local lv = Instance.new("LinearVelocity")
		lv.Attachment0 = att; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		lv.MaxForce = 1e6; lv.RelativeTo = Enum.ActuatorRelativeTo.World; lv.Parent = att
		local rel = (hrp.Position - centre) * V(1, 0, 1)
		local ang0 = rel.Magnitude > 0.5 and math.atan2(rel.Z, rel.X) or 0
		local spin = math.pi * 2 * 1.25 / dur
		hum.AutoRotate = false
		local t0 = os.clock()
		local conn
		conn = RunService.Heartbeat:Connect(function()
			local t = os.clock() - t0
			if t >= dur or not hrp.Parent then
				conn:Disconnect(); att:Destroy(); hum.AutoRotate = true
				if hrp.Parent then hrp.AssemblyLinearVelocity = V(0, hrp.AssemblyLinearVelocity.Y * 0.3, 0) end
				return
			end
			local r = radius * (0.6 + 0.4 * math.min(1, t / 0.2))
			local ang = ang0 + spin * t
			local want = centre + V(math.cos(ang), 0, math.sin(ang)) * r
			local tang = V(-math.sin(ang), 0, math.cos(ang))
			local p = hrp.Position
			local corr = (want - p) * V(1, 0, 1) * 9
			lv.VectorVelocity = tang * spin * r + corr + V(0, (centre.Y + 0.5 - p.Y) * 5, 0)
			hrp.CFrame = CFrame.lookAt(p, p + tang)
		end)
	elseif kind == "StopDash" then
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if dashAtt then dashAtt:Destroy(); dashAtt = nil end
		if hrp then hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity * 0.15 end
	end
end)

-- ===================================================================== HYPER moves (awakened) - VFX to the quality bar
-- Cyclone Drive: the flier's jets leave a rising flame vortex: flipbook flame wall on a spinning ring, ForceField
-- spirals, wind bands curling round it, then it erupts upward
function FX.CycloneStart(d)
	local char, centre, R, dur = d.char, d.centre, d.radius, d.dur
	if not char then return end
	local life = dur + 0.4
	local spA, spB = mesh("FlameSpiral", ORANGE, 0.35), mesh("FlameSpiral", GOLD, 0.5)   -- (off: draw nothing)
	local ground = mesh("FlameRing", ORANGE, 0.2)
	local rh = attachAt(CFrame.new(centre))
	local ribbons = {}
	for k = 1, 6 do
		local a0 = Instance.new("Attachment"); a0.Parent = rh
		local a1 = Instance.new("Attachment"); a1.Parent = rh
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 24
		b.Texture = TEX.fire; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 4; b.TextureSpeed = 1.8 + k * 0.2
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 3
		b.Color = ColorSequence.new(Color3.fromRGB(255, 115, 30), Color3.fromRGB(255, 215, 130))
		b.Width0, b.Width1 = 2.2, 0.6; b.Parent = rh
		table.insert(ribbons, { a0 = a0, a1 = a1, b = b, ph = k * math.pi / 3, rk = (k % 2 == 0) and 1 or 0.72 })
	end
	local wallH = attachAt(CFrame.new(centre))
	local walls = {}
	for i = 1, 6 do      -- v6: 6 walls (was 8), smaller + sparser + less additive - they stacked into a white wall
		local h = attachAt(CFrame.new(centre))
		local a = VFX.HandFlames:Clone(); a.Parent = h
		for _, e in ipairs(a:GetChildren()) do
			if e:IsA("ParticleEmitter") and (e.Name == "Flames" or e.Name == "Outer" or e.Name == "Glow" or e.Name == "Embers") then
				e.Enabled = true; e.Size = scaleNS(e.Size, 1.5)
				if e.Name ~= "Embers" then e.LightEmission = 0.75 end
				e.Rate = e.Name == "Flames" and 11 or (e.Name == "Glow" and 3 or 4)
				e.Speed = NumberRange.new(4, 7); e.Acceleration = V(0, 12, 0)
			end
		end
		table.insert(walls, { h = h, ph = i * math.pi / 3 })
	end
	-- the whirlwind is the USER'S wind (FeetWind) spinning on the vortex, sized to its radius
	local stopWind = windLoop(centre - V(0, 2.6, 0), R / 4, 2)
	task.delay(life - 0.15, stopWind)
	local t0 = os.clock()
	animate(life, function(x)
		local t = os.clock() - t0
		local grow = math.min(1, x / 0.25)
		local fade = math.max(0, (x - 0.8) / 0.2)
		local H = 9 * grow
		spA.Size = V(R * 2.1, math.max(0.1, H), R * 2.1); spA.CFrame = CFrame.new(centre) * CFrame.Angles(0, t * 9, 0) * CFrame.new(0, H / 2 - 2.6, 0)
		spB.Size = V(R * 1.5, math.max(0.1, H * 1.1), R * 1.5); spB.CFrame = CFrame.new(centre) * CFrame.Angles(0, -t * 6, 0) * CFrame.new(0, H * 0.55 - 2.6, 0)
		spA.Transparency = 0.35 + 0.65 * fade; spB.Transparency = 0.5 + 0.5 * fade
		ground.Size = V(R * 2.2, 0.35, R * 2.2); ground.CFrame = CFrame.new(centre - V(0, 2.7, 0)) * CFrame.Angles(0, t * 4, 0)
		ground.Transparency = 0.2 + 0.8 * fade
		for _, r in ipairs(ribbons) do
			local a = t * 6 + r.ph
			local a2 = a + 2.4
			local rr = R * r.rk
			local p0 = centre + V(math.cos(a) * rr, -2.6, math.sin(a) * rr)
			local p1 = centre + V(math.cos(a2) * rr * 1.25, -2.6 + math.max(0.2, H), math.sin(a2) * rr * 1.25)
			r.a0.WorldCFrame = CFrame.fromMatrix(p0, V(-math.sin(a), 0, math.cos(a)), Vector3.yAxis)
			r.a1.WorldCFrame = CFrame.fromMatrix(p1, V(-math.sin(a2), 0, math.cos(a2)), Vector3.yAxis)
			r.b.CurveSize0 = rr * 1.3; r.b.CurveSize1 = rr * 1.3
			local tv = 0.02 + 0.98 * fade
			r.b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, tv), NumberSequenceKeypoint.new(0.75, tv), NumberSequenceKeypoint.new(1, 1) })
		end
		for _, wl in ipairs(walls) do
			local ang = wl.ph + t * 7
			wl.h.CFrame = CFrame.new(centre + V(math.cos(ang) * R, -2.4, math.sin(ang) * R))
		end
	end, function()
		spA:Destroy(); spB:Destroy(); ground:Destroy(); wallH:Destroy(); rh:Destroy()
		for _, wl in ipairs(walls) do wl.h:Destroy() end
	end)
	light(centre, ORANGE, R * 4, 3, life)
end
function FX.CycloneEnd(d)
	local c, R = d.centre, d.radius
	impactKit(c - V(0, 2.4, 0), Vector3.yAxis, 2.4, ORANGE, true)    -- v4 Phase 3: one read (was 2 rings + cone + star + burst)
	task.delay(1 / 30, function() Fire3D.burst(c, 2, 10, 0.9) end)   -- v6: the extra flame ring is dropped, fire staggered
	windGust(c, Vector3.yAxis, 2.4)
	shake(c, 0.8)
end

-- Nova Fist: the fist swells into a sun (ForceField shell + white-hot core) while lines of fire are drawn into it
function FX.NovaCharge(d)
	local char = d.char; if not char then return end
	local dur = d.dur
	fistFire(char, "R", dur + 0.7)
	palmJet(char, "L", dur + 0.1, 2.4, 0.9, GOLD)
	local shell, core = mesh("BloomOrb", ORANGE, 0.3), mesh("BloomOrb", CORE, 0.1)
	local holder = attachAt(CFrame.new())
	local a = VFX.HandFlames:Clone(); a.Parent = holder
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") and (e.Name == "Flames" or e.Name == "Outer" or e.Name == "Glow" or e.Name == "Core") then e.Enabled = true; e.Size = scaleNS(e.Size, 1.6) end
	end
	local t0 = os.clock()
	local nextLine = 0
	animate(dur + 0.55, function(x)
		local t = os.clock() - t0
		local hand = char:FindFirstChild("RightHand"); if not hand then return end
		local p = hand.Position
		local g = math.min(1, t / dur)
		local post = math.max(0, (t - dur) / 0.55)
		local r = (0.35 + 1.25 * g ^ 1.5) * (1 + 0.06 * math.sin(t * 40))
		shell.Size = Vector3.one * r * 2; core.Size = Vector3.one * r * 1.1
		shell.CFrame = CFrame.new(p) * CFrame.Angles(t * 3, t * 5, 0); core.CFrame = CFrame.new(p)
		shell.Transparency = 0.3 + 0.7 * post; core.Transparency = 0.1 + 0.9 * post
		holder.CFrame = CFrame.new(p)
		if t < dur and t >= nextLine then
			nextLine = t + 0.07
			local o = V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5).Unit * (3.5 + math.random() * 2)
			streak(p + o, p, 0.45, 0.04, GOLD, CORE, 0.07, 0.1)
		end
	end, function() shell:Destroy(); core:Destroy(); holder:Destroy() end)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp then
		local stopWind = windLoop(hrp.Position - V(0, 2.9, 0), 0.9, 1)
		task.delay(dur + 0.1, stopWind)
		task.delay(dur * 0.5, function() if hrp.Parent then shake(hrp.Position, 0.25) end end)
	end
end
function FX.NovaDash(d)
	local char = d.char; if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	userWind("Gale", hrp.Position - hrp.CFrame.LookVector, -hrp.CFrame.LookVector, 0.38, 0.15)
	palmJet(char, "L", d.dur + 0.15, 6, 1.5, ORANGE)
end
function FX.NovaBlast(d)
	local pos, dir, R = d.pos, d.dir, d.radius or 9
	impactKit(pos, -dir, 2.8, ORANGE, true)                       -- v4 Phase 3: one read, not flash + star + burst stacked
	Fire3D.burst(pos, 2.2, 8, 0.7)
	windGust(pos, dir, 2.6)
	shake(pos, d.hit and 1.3 or 0.8)
end

-- Sky Volley: a palm shot - flipbook fireball head with a textured fire-beam tail (a Beam, never a Trail)
function FX.Bolt(d)
	local char = d.char; if not char then return end
	local from = palmFrame(char, d.side); if not from then return end
	local to, travel = d.to, math.max(0.05, d.travel)
	local dir = (to - from).Unit
	bloom(from, 0.6, 0.15, GOLD)
	userWind("Pulse", from, dir, 0.18, 0.3)
	local head = attachAt(CFrame.new(from))
	local a = VFX.HandFlames:Clone(); a.Parent = head
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") and (e.Name == "Flames" or e.Name == "Outer" or e.Name == "Glow" or e.Name == "Core") then
			e.Enabled = true; e.Size = scaleNS(e.Size, 1.3); e.Speed = NumberRange.new(0, 1); e.Acceleration = Vector3.zero
			if e.Name == "Flames" then e.Rate = 70 end
		elseif e:IsA("PointLight") then e.Enabled = true end
	end
	local orb = mesh("BloomOrb", CORE, 0.05)
	local tail = fireBeam()
	animate(travel, function(x)
		local p = from:Lerp(to, x)
		head.CFrame = CFrame.lookAt(p, p + dir)
		orb.Size = Vector3.one * 0.7; orb.CFrame = CFrame.new(p)
		tail.set(p, -dir, math.min(4.5, (p - from).Magnitude + 0.1), 0.85, 0)
	end, function()
		orb:Destroy(); tail.destroy()
		for _, e in ipairs(a:GetChildren()) do if e:IsA("ParticleEmitter") then e.Enabled = false end end
		task.delay(0.6, function() head:Destroy() end)
		impactKit(to, -dir, 0.8, ORANGE)                            -- v4 Phase 3: one small read per bolt
	end)
end

-- Hyper Intuition: the hit is read and slipped - an orange afterimage holds where the body was, air shears sideways
function FX.Intuition(d)
	local char = d.char; if not char then return end
	local ghosts = {}
	for _, p in ipairs(char:GetChildren()) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 1 then
			local g = p:Clone()
			for _, c in ipairs(g:GetChildren()) do c:Destroy() end
			g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false; g.CastShadow = false
			g.Material = Enum.Material.ForceField; g.Color = GOLD; g.Transparency = 0
			if g:IsA("MeshPart") then pcall(function() g.TextureID = "" end) end
			g.Parent = fx
			table.insert(ghosts, g)
		end
	end
	animate(0.5, function(x)
		for _, g in ipairs(ghosts) do g.Transparency = x ^ 0.8 end
	end, function() for _, g in ipairs(ghosts) do g:Destroy() end end)
	windGust(d.from, d.dir, 1.2)
	for i = 1, 3 do
		local o = V(0, -1 + i * 0.8, 0)
		streak(d.from + o, d.from + o + d.dir * 6, 0.3, 0, CORE, GOLD, 0.18, 0.06)
	end
end

-- ===================================================================== flight VFX (every flying character): fire from the PALMS
local flyFx = {}            -- (no Trails anywhere - the user's rule, 2026-11-20)
-- ===================================================================== v4 moveset VFX (2026-11-21)
-- One clear read per move (the user's quality-not-quantity rule): 3D Fire3D flames + the user's own wind for pressure +
-- flat ground rings (not everything camera-facing). Calm BASE moves = gold, wind and light; DYING WILL = big fire.
local XG_RING_TEX = "rbxassetid://112886548269748"
local function groundAt(pos, depth)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { fx }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then rp:AddToFilter(p.Character) end end
	local h = workspace:Raycast(pos + V(0, 2, 0), V(0, -(depth or 30), 0), rp)
	return h and h.Position or nil, h and h.Normal or Vector3.yAxis
end
-- a flat ring that expands along the surface (VelocityPerpendicular particle lying in the plane)
local function ringWave(pos, normal, r, color, life, thick)
	local up = normal or Vector3.yAxis
	local rt = up:Cross(Vector3.zAxis); if rt.Magnitude < 0.1 then rt = up:Cross(Vector3.xAxis) end
	local h = attachAt(CFrame.fromMatrix(pos + up * 0.15, rt.Unit, up))
	local e = Instance.new("ParticleEmitter")
	e.Texture = XG_RING_TEX; e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; e.EmissionDirection = Enum.NormalId.Top
	e.Speed = NumberRange.new(0.01); e.Rate = 0; e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 3
	e.Lifetime = NumberRange.new(life or 0.4)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, r * 0.15), NumberSequenceKeypoint.new(0.35, r * 0.8), NumberSequenceKeypoint.new(1, r) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, thick and 0 or 0.15), NumberSequenceKeypoint.new(0.6, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(color or GOLD); e.Parent = h
	e:Emit(1)
	task.delay((life or 0.4) + 0.2, function() h:Destroy() end)
end
-- FAKE LIGHT (video study 3, rule 6): a soft glow card lying on the floor under a hit, instead of a PointLight
local function floorGlow(pos, r, color, life)
	local h = attachAt(CFrame.fromMatrix(pos + V(0, 0.12, 0), Vector3.xAxis, Vector3.yAxis))
	local e = Instance.new("ParticleEmitter")
	e.Texture = GLOW_TEX; e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; e.EmissionDirection = Enum.NormalId.Top
	e.Speed = NumberRange.new(0.01); e.Rate = 0; e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 2; e.ZOffset = -0.5
	e.Lifetime = NumberRange.new(life)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, r * 0.7), NumberSequenceKeypoint.new(0.2, r), NumberSequenceKeypoint.new(1, r * 1.1) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.3, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(color); e.Parent = h
	e:Emit(1)
	task.delay(life + 0.2, function() h:Destroy() end)
end
-- THE IMPACT KIT (video study 3, rules 1-3, 6, 9, 13), for the BIG hits only (Flame Punch, slam, bounce, wall splat):
--   [empty frame] -> FLASH (bloom: white pop over a longer gold glow = the one-two) -> SHAPE (12-16 fire bits flung out
--   in a ring across the surface: high speed + high drag, random speed, VelocityParallel) -> LINGER (floor glow card).
impactKit = function(pos, normal, r, tint, empty)
	local n = (normal and normal.Magnitude > 0.01) and normal.Unit or Vector3.yAxis
	local function go()
		bloom(pos + n * 0.2, r, 0.24, tint)
		local rt = n:Cross(math.abs(n.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis).Unit
		local up = n:Cross(rt)
		local h = attachAt(CFrame.new(pos + n * 0.25))
		local src = VFX.HandFlames:FindFirstChild("Embers")
		if src then
			local e = src:Clone(); e.Enabled = false; e.Rate = 0; e.LockedToPart = false
			e.EmissionDirection = Enum.NormalId.Front; e.SpreadAngle = Vector2.new(7, 7); e.Drag = 10; e.Acceleration = Vector3.zero
			e.Speed = NumberRange.new(24 * r, 46 * r); e.Lifetime = NumberRange.new(0.22, 0.45)
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.22 * r), NumberSequenceKeypoint.new(0.35, 0.3 * r), NumberSequenceKeypoint.new(1, 0) })
			e.Color = ColorSequence.new(CORE, tint); e.LightEmission = 1; e.Parent = h
			local count = math.random(12, 16)
			for i = 1, count do
				local a = (i / count) * math.pi * 2 + math.random() * 0.35
				local out = (rt * math.cos(a) + up * math.sin(a) + n * (0.15 + math.random() * 0.25)).Unit
				h.CFrame = CFrame.lookAt(h.Position, h.Position + out)
				e:Emit(1)
			end
		end
		task.delay(0.9, function() h:Destroy() end)
		local g = groundAt(pos, 7)
		if g then floorGlow(g, r * 2.8, tint, 0.75) end
	end
	if empty then task.delay(1 / 30, go) else go() end      -- anticipation by absence: one empty frame first
end
-- DEBRIS (round 6, video study 3: "debris chunks on the slam"): the user's own Blender rocks (PowerChargeVFX.Rocks)
-- kicked out of the floor on a computed arc (smooth, client-side, no physics), tinted like the floor they came from,
-- spinning; they land, rest, then sink and fade. Slams only - never on light hits.
local ROCKS = RS:FindFirstChild("PowerChargeVFX") and RS.PowerChargeVFX:FindFirstChild("Rocks")
debris = function(pos, r, n)
	if not ROCKS then return end
	local list = ROCKS:GetChildren(); if #list == 0 then return end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { fx }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then rp:AddToFilter(p.Character) end end
	local hit = workspace:Raycast(pos + V(0, 2, 0), V(0, -6, 0), rp)
	local floorY = hit and hit.Position.Y or pos.Y
	local col, mat = Color3.fromRGB(92, 86, 80), Enum.Material.Slate
	if hit and hit.Instance:IsA("BasePart") and hit.Instance.Material ~= Enum.Material.Neon and hit.Instance.Material ~= Enum.Material.ForceField then
		col, mat = hit.Instance.Color, hit.Instance.Material
	end
	local G = 70
	for i = 1, n do
		local src = list[math.random(#list)]
		local m = src:Clone()
		for _, c in ipairs(m:GetChildren()) do if not c:IsA("SurfaceAppearance") then c:Destroy() end end
		m.Anchored = true; m.CanCollide = false; m.CanQuery = false; m.CanTouch = false; m.CastShadow = true
		m.Color = col:Lerp(Color3.new(0, 0, 0), 0.15 * math.random()); m.Material = mat
		m.Size = src.Size * (0.18 + math.random() * 0.22) * r
		local a = (i / n) * math.pi * 2 + math.random() * 0.6
		local out = V(math.cos(a), 0, math.sin(a))
		local p0 = V(pos.X, floorY + m.Size.Y * 0.3, pos.Z) + out * (0.6 + math.random() * 0.8) * r
		local hs = (7 + math.random() * 9) * math.sqrt(r)
		local vy = 16 + math.random() * 12
		local tLand = 2 * vy / G
		local axis = V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
		axis = axis.Magnitude > 0.01 and axis.Unit or Vector3.xAxis
		local spin = (6 + math.random() * 8) * (math.random() < 0.5 and -1 or 1)
		local rot0 = CFrame.Angles(math.random() * 6.3, math.random() * 6.3, math.random() * 6.3)
		m.Parent = fx
		local total = tLand + 1.1
		animate(total, function(x)
			local t = x * total
			if t < tLand then
				m.CFrame = CFrame.new(p0 + out * hs * t + V(0, vy * t - 0.5 * G * t * t, 0)) * CFrame.fromAxisAngle(axis, spin * t) * rot0
			else
				local rest = CFrame.new(p0 + out * hs * tLand + V(0, -m.Size.Y * 0.15, 0)) * CFrame.fromAxisAngle(axis, spin * tLand) * rot0
				local s = math.clamp((t - tLand - 0.6) / 0.5, 0, 1)
				m.CFrame = rest * CFrame.new(0, -m.Size.Y * 0.6 * s, 0)
				m.Transparency = s
			end
		end, function() m:Destroy() end)
	end
end
-- "COUNTER" pop at the hit (gold, quick overshoot, gone in 0.6 s)
counterText = function(pos)
	local h = attachAt(CFrame.new(pos + V(0, 1.6, 0)))
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromOffset(150, 40); bb.AlwaysOnTop = true; bb.LightInfluence = 0
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack
	t.TextScaled = true; t.Text = "COUNTER"; t.TextColor3 = GOLD; t.TextStrokeTransparency = 0.1; t.TextStrokeColor3 = Color3.fromRGB(60, 25, 5)
	t.Parent = bb; bb.Adornee = h; bb.Parent = h
	animate(0.6, function(a)
		local pop = a < 0.1 and (0.5 + a / 0.1 * 0.8) or (1.3 - math.min(0.3, (a - 0.1) * 3))
		bb.Size = UDim2.fromOffset(150 * pop, 40 * pop)
		bb.StudsOffsetWorldSpace = V(0, a * 0.8, 0)
		t.TextTransparency = math.max(0, (a - 0.6) / 0.4); t.TextStrokeTransparency = 0.1 + 0.9 * math.max(0, (a - 0.6) / 0.4)
	end, function() h:Destroy() end)
end
local function charHRP(char) return char and char:FindFirstChild("HumanoidRootPart") end
local function feetOf(char)
	local hrp = charHRP(char); if not hrp then return nil end
	return groundAt(hrp.Position, 8) or (hrp.Position - V(0, 3, 0))
end
local XGPANEL                           -- set by the move panel (charge bar)
local charges, guards = {}, {}

-- ---------------------------------------------------------------- charging (every chargeable move)
function FX.ChargeStart(d)
	local char = d.char; if not char then return end
	if charges[char] then charges[char].stop() end
	local dw = d.state ~= "base"
	local hand = char:FindFirstChild("RightHand")
	local c = { t0 = os.clock() }
	local axle = d.id == "Axle" or d.id == "BigBang"          -- 2026-11-22: the Axles charge a fist ENGULFED in fire (stickman ref)
	c.axle = axle
	c.fire = Fire3D.new(hand, 0.5, function()
		local pos, n = palmFrame(char, "R")
		return pos and (pos + n * 0.35) or nil
	end, axle and 1.8 or 1.2)
	local lhand = char:FindFirstChild("LeftHand")
	c.fire2 = lhand and Fire3D.new(lhand, 0.4, function()
		local pos, n = palmFrame(char, "L")
		return pos and (pos + n * 0.3) or nil
	end, 1.1)
	c.wind = windLoop(feetOf(char) or charHRP(char).Position, dw and 0.7 or 0.45, dw and 1.2 or 0.7)
	-- round 4 (video study 3: "inward-flowing particles while charging"): streaks drawn in from a sphere round the palm
	c.inflow = attachAt(CFrame.new()); c.inflow.Size = Vector3.one * 5
	local src = VFX.HandFlames:FindFirstChild("Embers")
	if src then
		local e = src:Clone(); e.Enabled = true; e.Rate = 0; e.LockedToPart = true
		e.Shape = Enum.ParticleEmitterShape.Sphere; e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward; e.SpreadAngle = Vector2.zero; e.Drag = 0; e.Acceleration = Vector3.zero
		e.Speed = NumberRange.new(11, 13); e.Lifetime = NumberRange.new(0.18, 0.22)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.04), NumberSequenceKeypoint.new(0.5, 0.12), NumberSequenceKeypoint.new(1, 0.02) })
		e.Color = ColorSequence.new(dw and ORANGE or GOLD, CORE); e.LightEmission = 1; e.Parent = c.inflow
		c.inflowE = e
	end
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local a = math.clamp((os.clock() - c.t0) / math.max(0.1, d.max or 1), 0, 1)
		c.fire:SetHeight((dw and 0.7 or 0.5) + a * (dw and 1.4 or 0.8) * (c.axle and 1.5 or 1))
		if c.fire2 then c.fire2:SetHeight(0.4 + a * 0.6) end
		local f = feetOf(char); if f then c.wind(f) end
		local pp = palmFrame(char, "R")
		if pp then c.inflow.CFrame = CFrame.new(pp) end
		if c.inflowE then c.inflowE.Rate = 18 + 70 * a end
		if a >= 1 and not c.ready then
			c.ready = true
			if pp then bloom(pp, 0.7, 0.16, dw and ORANGE or GOLD) end
		end
	end)
	function c.stop() conn:Disconnect(); c.fire:Destroy(); if c.fire2 then c.fire2:Destroy() end; c.wind(); c.inflow:Destroy(); charges[char] = nil end
	charges[char] = c
	task.delay((d.max or 2) + 0.6, function() if charges[char] == c then c.stop() end end)
	if char == player.Character and XGPANEL then XGPANEL.charge(d.id, d.max) end
end
function FX.MoveFired(d)
	if d.char and charges[d.char] then charges[d.char].stop() end
	if d.char == player.Character and XGPANEL then XGPANEL.charge(nil) end
end

-- ---------------------------------------------------------------- BASE
-- Z X-Burner: a beam that follows the mouse (aim streamed to the server; XGAimDir comes back as an attribute)
-- 2026-11-21 v2 (user: "rebuild X-Burner" with the vertical-beam lesson, Gabriel Aguiar eYzihHPtGJE):
--   beats  = ONE EMPTY FRAME (anticipation by absence) -> white palm flash + burst ring -> the beam punches out WIDE
--            -> settles into a wobbling column -> collapses to nothing.
--   layers = nested, each a little wider, ALL scaled by ONE shared wobble curve (the motion is the effect):
--            white-hot Neon core / saturated orange ForceField shell (fresnel rim) / scrolling gold streaks round the
--            surface (the voronoi spikes) / two thin pale-blue streaks (the complementary "electric" touch).
--   one read: no fireBall at the palm, no extra rings on the column; the hit point gets one spreading ring + bursts.
local XB_GAP, XB_OPEN = 0.05, 0.09
local function xbCurve(t, dur)                 -- the shared width curve: 0 -> 1.4 punch -> wobble (speeding up) -> 0
	if t < XB_GAP then return 0 end
	local u = t - XB_GAP
	local s
	if u < XB_OPEN then
		local q = u / XB_OPEN
		s = 1.4 * (1 - (1 - q) ^ 3)
	else
		local w = u - XB_OPEN
		local settle = 1 + 0.4 * math.exp(-w * 14)                      -- the wide burst narrows into the column
		local ph = w * 15 + w * w * 9                                    -- wobble frequency rises towards the end
		s = settle + 0.09 * math.sin(ph) + 0.04 * math.sin(ph * 2.3 + 1)
	end
	local close = math.clamp((dur - t) / 0.16, 0, 1)                    -- collapse to 0 over the last 0.16 s
	return s * (1 - (1 - close) ^ 2)
end
-- v4 Phase 3: the X-Burner's layered beam as a reusable renderer. o = { from = fn() -> pos, dir = fn() -> unit dir, L, R, dur,
--   exclude = {..}, rim, streak, elec (bool), gap (empty frame, default XB_GAP), hitRing (bool), hitBursts (bool), muzzleRing (bool),
--   onFrame = fn(pos, dir, t) }. Layers: Neon core / ForceField rim / scrolling streaks round the surface / a touch of blue,
--   ALL scaled by xbCurve (punch out wide -> wobble faster and faster -> collapse).
local function layeredBeam(o)
	local function cyl(color, mat, tr)
		local p = Instance.new("Part"); p.Shape = Enum.PartType.Cylinder; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
		p.CanTouch = false; p.CastShadow = false; p.Material = mat; p.Color = color; p.Transparency = tr; p.Size = Vector3.one * 0.1; p.Parent = fx
		return p
	end
	local function ball(color, mat, tr) local p = cyl(color, mat, tr); p.Shape = Enum.PartType.Ball; return p end
	local rimC = o.rim or Color3.fromRGB(255, 120, 20)
	local core = cyl(Color3.fromRGB(255, 250, 232), Enum.Material.Neon, 0.05)
	local shell = cyl(rimC, Enum.Material.ForceField, 0)
	local tipB = ball(Color3.fromRGB(255, 245, 220), Enum.Material.Neon, 0.1)
	local tipS = ball(rimC, Enum.Material.ForceField, 0)
	local parts = { core, shell, tipB, tipS }
	for _, p in ipairs(parts) do p.LocalTransparencyModifier = 1 end
	local sh = attachAt(CFrame.new())
	local streaks = {}
	local function strk(color, bright, rk, wk, speed, ang, spin, tr)
		local a0 = Instance.new("Attachment"); a0.Parent = sh
		local a1 = Instance.new("Attachment"); a1.Parent = sh
		local bm = Instance.new("Beam"); bm.Attachment0 = a0; bm.Attachment1 = a1; bm.FaceCamera = true; bm.Segments = 10
		bm.Texture = TEX.streaks; bm.TextureMode = Enum.TextureMode.Wrap; bm.TextureSpeed = speed
		bm.LightEmission = 1; bm.LightInfluence = 0; bm.Brightness = bright; bm.Color = ColorSequence.new(color); bm.ZOffset = 0.3
		bm.Enabled = false; bm.Parent = sh
		table.insert(streaks, { b = bm, a0 = a0, a1 = a1, rk = rk, wk = wk, ang = ang, spin = spin, tr = tr })
	end
	local nS = o.R < 1.2 and 2 or 4
	for i = 1, nS do strk(o.streak or Color3.fromRGB(255, 190, 80), 2.2, 0.42, 0.34, 3.2 + i * 0.3, i * math.pi * 2 / nS + math.random() * 0.4, 2.2, 0.15) end
	if o.elec ~= false then for i = 1, 2 do strk(ICE, 3, 0.5, 0.16, 4.5, i * math.pi + 0.8, -3.1, 0.2) end end
	local gap = o.gap or XB_GAP
	-- 2026-11-22 (fire rework, stickman reference: a solid orange mass with fire on it): eroding flame tongues stream
	-- along the outside of every WARM beam, sized by the same width curve; ice beams stay clean plasma
	local jetPos, jetDir
	local warm = rimC.R > rimC.B + 0.15
	local fjet = warm and Fire3D.jet(function() return jetPos, jetDir end, { rate = 70, len = 4, width = 1, life = 0.38, spread = 0.35 }) or nil
	local endFx, opened, ringed = 0, false, false
	local t0 = os.clock()
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = o.exclude or { fx }
	animate(o.dur, function()
		local pos = o.from(); if not pos then return end
		local dir = o.dir()
		local t = os.clock() - t0
		local S = xbCurve(t, o.dur)
		if t < gap then return end                                         -- the empty frame
		if not opened then
			opened = true
			for _, p in ipairs(parts) do p.LocalTransparencyModifier = 0 end
			for _, st in ipairs(streaks) do st.b.Enabled = true end
			bloom(pos, o.R * 0.55, 0.16, GOLD)
			if o.muzzleRing ~= false then ringWave(pos, dir, o.R * 2.4, CORE, 0.28, true) end
		end
		local hit = workspace:Raycast(pos, dir * o.L, rp)
		local L = hit and (hit.Position - pos).Magnitude or o.L
		local grow = 1 - (1 - math.clamp((t - gap) / 0.14, 0, 1)) ^ 3
		local Lg = math.max(0.1, L * grow)
		local W = o.R * S
		local cf = CFrame.lookAt(pos + dir * Lg / 2, pos + dir * Lg) * CFrame.Angles(0, math.pi / 2, 0)
		-- white-hot parts are CAPPED so a wide beam stays coloured (an uncapped 9-stud Neon tip blew out to a white blob)
		local cw = math.min(W * 0.26, 1.3)
		core.Size = V(Lg, cw, cw); core.CFrame = cf
		shell.Size = V(Lg, W * 0.95, W * 0.95); shell.CFrame = cf
		local tp = pos + dir * Lg
		tipB.Size = Vector3.one * math.min(W * 0.6, 2.2) * grow; tipB.CFrame = CFrame.new(tp)
		tipS.Size = Vector3.one * math.min(W * 1.5, 7) * grow; tipS.CFrame = tipB.CFrame
		local u = dir:Cross(math.abs(dir.Y) > 0.95 and Vector3.xAxis or Vector3.yAxis).Unit
		local v = dir:Cross(u)
		local fade = 1 - math.clamp((o.dur - t) / 0.16, 0, 1)
		for _, st in ipairs(streaks) do
			local ang = st.ang + t * st.spin
			local off = (u * math.cos(ang) + v * math.sin(ang)) * W * st.rk
			st.a0.WorldPosition = pos + dir * 0.3 + off * 0.7
			st.a1.WorldPosition = tp + off
			st.b.Width0 = W * st.wk * 0.6; st.b.Width1 = W * st.wk
			st.b.TextureLength = math.max(1, W * 3)
			st.b.Transparency = NSq({ 0, 1, 0.08, st.tr + (1 - st.tr) * fade, 0.85, st.tr + 0.2 + (0.8 - st.tr) * fade, 1, 1 })
		end
		if hit and o.hitRing ~= false and not ringed then ringed = true; ringWave(hit.Position, hit.Normal, o.R * 3.2, GOLD, 0.5, true) end
		if hit and o.hitBursts ~= false and os.clock() > endFx then endFx = os.clock() + 0.12; Fire3D.burst(hit.Position, 0.7 + o.R * 0.15, 3, 0.8) end
		if fjet then
			jetPos, jetDir = (fade < 0.9) and pos + dir * 0.2 or nil, dir
			fjet:Set(math.max(1, Lg * 0.85), math.max(0.5, W * 0.62), 50 + math.min(70, Lg * 2.5))
		end
		if o.onFrame then o.onFrame(pos, dir, t) end
	end, function() if fjet then fjet:Stop() end; sh:Destroy(); for _, p in ipairs(parts) do p:Destroy() end end)
end
function FX.Beam(d)
	local char = d.char; local hrp = charHRP(char); if not hrp then return end
	-- 2026-11-21 (user): a LASER / kamehameha, and both hands at work: the rear palm fires a bracing flame jet
	palmJet(char, "L", d.dur, 2.4 + d.R * 0.3, 0.8 + d.R * 0.12, ORANGE)
	local windT = 0
	layeredBeam({
		from = function() return palmFrame(char, "R") end,
		dir = function() return char:GetAttribute("XGAimDir") or hrp.CFrame.LookVector end,
		L = d.L, R = d.R, dur = d.dur, exclude = { char, fx },
		onFrame = function(pos)
			if not d.air and os.clock() > windT then windT = os.clock() + 0.6; userWind("Pulse", (feetOf(char) or pos), Vector3.yAxis, 0.35, 0.3) end
		end,
	})
	light(hrp.Position, GOLD, 18, 3, d.dur)
	task.delay(XB_GAP, function() shake(hrp.Position, 0.5) end)
end
-- X Axle Dive / Big Bang Axle: the blast (AxleBlast already exists for the plain Axle)
function FX.BigBang(d)
	-- v6 (2026-11-22 cleanup, frag-launcher rule: layers 1-3 frames apart, not all at once): flash -> fire -> streaks -> wind
	bloom(d.pos, d.r * 0.45, 0.45, ORANGE)
	task.delay(1 / 60, function() Fire3D.burst(d.pos, d.r * 0.5, 12, 0.6) end)
	task.delay(2 / 60, function() streakBurst(d.pos, 26, 1.3 + d.r * 0.06) end)
	local g = groundAt(d.pos, 12)
	if g then task.delay(3 / 60, function() userWind("Gale", g, Vector3.yAxis, 0.45, 0.1) end) end
	shake(d.pos, 1.2)
end
-- C Sky Step: both palms fire a short thruster burst opposite the step, a pressure puff where you left
function FX.SkyStep(d)
	local char = d.char; local hrp = charHRP(char); if not hrp then return end
	for _, side in ipairs({ "L", "R" }) do palmJet(char, side, 0.2, 2.4, 0.8, GOLD, function() return -d.dir end) end
	userWind("Pulse", hrp.Position, -d.dir, 0.35, 0.25)
end
-- V Frost Drop (air): a ring of frost on the ground below
function FX.FrostDrop(d)
	-- v6: one ring, then the hero = ice crystals bursting up in a ring (start small, grow fast, bigger further out), and
	-- a frozen floor that lingers to show the area froze (Ice Stomp feedback)
	ringWave(d.pos, Vector3.yAxis, d.r * 1.3, ICE, 0.45, true)
	floorGlow(d.pos, d.r * 1.2, ICE, 1.6)
	for i = 1, 7 do
		local ang = i / 7 * math.pi * 2 + math.random() * 0.3
		local rr = d.r * (0.35 + 0.3 * (i % 2))
		local p = d.pos + V(math.cos(ang) * rr, 0, math.sin(ang) * rr)
		local s = (1 + rr / d.r * 1.6) * (0.85 + math.random() * 0.3)
		task.delay(0.02 * i, function()
			local c = mesh("IceCluster", ICE, 0.2, Enum.Material.Ice)
			local tilt = CFrame.Angles(math.rad(math.random(-14, 14)), ang, math.rad(math.random(10, 24)))
			animate(1.2, function(x)
				local g = x < 0.08 and (1 - (1 - x / 0.08) ^ 3) or 1
				c.Size = V(1.1, 2.2, 1.1) * s * math.max(0.05, g)
				c.CFrame = CFrame.new(p) * tilt * CFrame.new(0, c.Size.Y * 0.35, 0)
				c.Transparency = 0.2 + 0.8 * math.max(0, (x - 0.72) / 0.28)
			end, function() c:Destroy() end)
		end)
	end
	local h = attachAt(CFrame.new(d.pos))
	local a = VFX.HandFlames:Clone(); a.Parent = h
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") and e.Name == "Embers" then
			e.Color = ColorSequence.new(Color3.fromRGB(235, 248, 255), ICE); e.Speed = NumberRange.new(10, 30); e.SpreadAngle = Vector2.new(70, 70)
			e.Acceleration = V(0, -10, 0); e:Emit(18)
		end
	end
	task.delay(1.5, function() h:Destroy() end)
end
-- Q Sky Guard: a calm gold shell (ForceField) round you while held
function FX.GuardOn(d)
	local char = d.char; local hrp = charHRP(char); if not hrp then return end
	if guards[char] then guards[char]() end
	local shell = mesh("BloomOrb", GOLD, 0.55, Enum.Material.ForceField)
	local t0 = os.clock()
	local conn = RunService.RenderStepped:Connect(function()
		if not hrp.Parent then return end
		local s = 6.5 + 0.2 * math.sin((os.clock() - t0) * 9)
		shell.Size = Vector3.one * s; shell.CFrame = hrp.CFrame * CFrame.Angles(0, (os.clock() - t0) * 0.8, 0)
	end)
	guards[char] = function() conn:Disconnect(); shell:Destroy(); guards[char] = nil end
	task.delay(3.3, function() if guards[char] then guards[char]() end end)
end
function FX.GuardOff(d) if d.char and guards[d.char] then guards[d.char]() end end
function FX.Blocked(d)
	local hrp = charHRP(d.char); if not hrp then return end
	local n = hrp.CFrame.LookVector
	if d.from then local v = d.from - hrp.Position; v = V(v.X, 0, v.Z); if v.Magnitude > 0.1 then n = v.Unit end end
	local p = hrp.Position + n * 3.1
	ringWave(p, n, 2.6, GOLD, 0.3)                 -- v6: the ripple on the shell, facing the attacker
	bloom(p, 0.7, 0.12, GOLD)
	shake(p, 0.3)
end
function FX.Parry(d)
	local hrp = charHRP(d.char); if not hrp then return end
	local p = hrp.Position + hrp.CFrame.LookVector * 1.8
	bloom(p, 2.2, 0.3, CORE)
	impactStar(p, hrp.CFrame.LookVector, 10, 5, 0.2, CORE, GOLD, 0.5, 1.2)
	shake(p, 0.8)
end
-- E Harmony Pulse: calm gold rings across the ground + the user's wind pushing out
function FX.Pulse(d)
	local hrp = charHRP(d.char); if not hrp then return end
	if d.air then
		ringWave(hrp.Position - V(0, 1, 0), Vector3.yAxis, d.r, GOLD, 0.45, true)
		userWind("Gale", hrp.Position, -Vector3.yAxis, d.r / 45, 0.15)
		local g = groundAt(hrp.Position, 60); if g then task.delay(0.25, function() ringWave(g, Vector3.yAxis, d.r * 0.8, GOLD, 0.5) end) end
	else
		local g = feetOf(d.char) or d.pos
		ringWave(g, Vector3.yAxis, d.r, GOLD, 0.45, true)
		task.delay(1 / 30, function() userWind("Gale", g, Vector3.yAxis, d.r / 45, 0.15) end)   -- v6: wind 2 frames after the ring
	end
	bloom(hrp.Position + hrp.CFrame.LookVector * 1.5, 0.9, 0.16, GOLD)
	shake(hrp.Position, 0.5)
end
-- R Cross Cannon: a compressed fireball (3D flame + white core + a short pointed tail locked to it)
local shots = {}
function FX.Shot(d)
	local carrier = attachAt(CFrame.new(d.from))
	local a = VFX.HandFlames:Clone(); a.Parent = carrier
	for _, e in ipairs(a:GetChildren()) do
		if e:IsA("ParticleEmitter") and e.Name == "Core" then e.Enabled = true; e.Size = scaleNS(e.Size, d.size * 1.4) end
	end
	local ball = Fire3D.new(carrier, d.size * 1.1, nil, 1.3)
	local tail = torch()
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local s = math.min(d.range, (os.clock() - t0) * d.speed)
		local p = d.from + d.dir * s
		carrier.CFrame = CFrame.new(p)
		tail.set(p, -d.dir, d.size * 3.2, d.size * 1.6)
		if s >= d.range then conn:Disconnect() end
	end)
	local function stop() if conn.Connected then conn:Disconnect() end; ball:Destroy(); tail.destroy(); carrier:Destroy(); shots[d.id] = nil end
	shots[d.id] = stop
	task.delay(d.range / d.speed + 0.3, function() if shots[d.id] then stop() end end)
	bloom(d.from, d.size * 0.9, 0.15, GOLD)
end
function FX.ShotHit(d)
	if shots[d.id] then shots[d.id]() end
	impactKit(d.pos, Vector3.yAxis, d.size * 1.1, ORANGE)          -- v4 Phase 3
	task.delay(1 / 60, function() Fire3D.burst(d.pos, d.size * 0.8, 4, 0.6) end)
	shake(d.pos, 0.5)
end
-- T Thruster Rise: the palm-jets fire DOWN (you ride them up), a pressure puff on the ground
function FX.Rise(d)
	local char = d.char; local hrp = charHRP(char); if not hrp then return end
	palmJet(char, "L", 0.35, 3, 1, GOLD, function() return -Vector3.yAxis end)
	task.delay(0.12, function()
		if not hrp.Parent then return end
		local p = palmFrame(char, "R")
		if p then streak(p - V(0, 1, 0), p + V(0, 6, 0), 0.5, 0, CORE, GOLD, 0.22, 0.05) end
		local g = feetOf(char); if g then userWind("Pulse", g, Vector3.yAxis, 0.5, 0.15) end
	end)
end
function FX.Drill(d)
	local char = d.char
	for _, side in ipairs({ "L", "R" }) do palmJet(char, side, d.dur, 3.2, 0.9, GOLD, function() return Vector3.yAxis end) end
end
function FX.DrillHit(d)
	Fire3D.burst(d.pos, 1.4, 6, 0.5)
	impactKit(d.pos, Vector3.yAxis, 1.3, GOLD, true)                -- v4 Phase 3
	local g = groundAt(d.pos, 6); if g then userWind("Pulse", g, Vector3.yAxis, 0.6, 0.1); debris(g, 0.8, 4) end   -- v6: the wind is the ring
	shake(d.pos, 0.8)
end
-- G Pressure Stomp: both palms jet into the ground - a pressure ring of the user's wind (calm: no fire blast)
function FX.Stomp(d)
	local char = d.char
	for _, side in ipairs({ "L", "R" }) do palmJet(char, side, 0.25, 2.2, 1, GOLD, function() return -Vector3.yAxis end) end
	-- v6: flash -> blink shockwave -> rocks -> the user's wind -> a floor glow left behind (no fire bits: calm move)
	bloom(d.pos + V(0, 0.4, 0), 1.1, 0.18, GOLD)
	ringWave(d.pos, Vector3.yAxis, d.r * 1.2, GOLD, 0.28, true)
	task.delay(1 / 60, function() debris(d.pos, 0.9, 5) end)
	task.delay(2 / 60, function() userWind("Gale", d.pos, Vector3.yAxis, d.r / 30, 0.05) end)
	floorGlow(d.pos, d.r * 0.9, GOLD, 0.9)
	shake(d.pos, 0.9)
end
-- G air Meteor Fall / Eruption Dive: both palms thrust UP all the way down
function FX.Meteor(d)
	local char = d.char
	for _, side in ipairs({ "L", "R" }) do palmJet(char, side, 1.0, d.big and 4 or 3, d.big and 1.4 or 1, d.big and ORANGE or GOLD, function() return Vector3.yAxis end) end
end
function FX.MeteorHit(d)
	impactKit(d.pos, Vector3.yAxis, d.r * 0.25, ORANGE, true)          -- round 4: empty frame -> flash -> fire-bit ring -> floor glow
	debris(d.pos, math.clamp(d.r / 8, 0.8, 1.8), 9)                    -- round 6: rocks kicked out of the floor
	task.delay(1 / 30, function() Fire3D.burst(d.pos, d.r * 0.22, 8, 1.2) end)     -- v6: fire 2 frames after the flash
	task.delay(1 / 20, function() userWind("Gale", d.pos, Vector3.yAxis, d.r / 28, 0.05) end)   -- v6: the wind is the ring
	shake(d.pos, 1.2)
end
-- H Breakthrough Absorb
function FX.AbsorbOn(d)
	local p = palmFrame(d.char, "R"); if not p then return end
	bloom(p, 0.9, d.dur or 0.8, ICE)
end
function FX.Absorbed(d)
	local hrp = charHRP(d.char); if not hrp then return end
	bloom(hrp.Position, 2.6, 0.35, CORE)
	ringWave(hrp.Position, hrp.CFrame.LookVector, 6, GOLD, 0.3)
	shake(hrp.Position, 0.6)
end
function FX.StoredRelease(d)
	for _, side in ipairs({ "L", "R" }) do local p = palmFrame(d.char, side); if p then bloom(p, 1, 0.2, GOLD) end end
end

-- ---------------------------------------------------------------- DYING WILL
-- Z Twin Burner: both palms fire, the beams meet in front and run on to a giant X-shaped explosion
function FX.TwinBurner(d)
	local char = d.char; local hrp = charHRP(char); if not hrp then return end
	-- v4 Phase 3: both palms fire LAYERED beams that converge on the cross point, then one big layered beam runs on to the
	-- X explosion (empty frame -> flash -> X + fire bits -> floor glow + debris). The old flat streaks are gone.
	local cross = d.origin + d.dir * 8
	for _, side in ipairs({ "L", "R" }) do
		layeredBeam({
			from = function() return palmFrame(char, side) end,
			dir = function() local p = palmFrame(char, side); return p and (cross - p).Unit or d.dir end,
			L = 9, R = d.R * 0.45, dur = 0.6, exclude = { char, fx }, elec = false, muzzleRing = false, hitRing = false, hitBursts = false,
		})
	end
	task.delay(0.08, function()
		layeredBeam({ from = function() return cross end, dir = function() return d.dir end,
			L = math.max(2, d.L - 8), R = d.R * 0.8, dur = 0.62, exclude = { char, fx }, muzzleRing = true })
	end)
	task.delay(0.22, function()
		local u = d.dir:Cross(Vector3.yAxis); u = u.Magnitude > 0.1 and u.Unit or Vector3.xAxis
		local up = d.dir:Cross(u)
		local s = 6 + d.k * 8
		streak(d.endPos - (u + up) * s, d.endPos + (u + up) * s, 1.4, 1.4, CORE, ORANGE, 0.4, 0.05)    -- the X
		streak(d.endPos - (u - up) * s, d.endPos + (u - up) * s, 1.4, 1.4, CORE, ORANGE, 0.4, 0.05)
		impactKit(d.endPos, -d.dir, 2.5 + d.k * 2, ORANGE, true)
		Fire3D.burst(d.endPos, 2 + d.k * 3, 12, 0.6)
		local g = groundAt(d.endPos, 20)
		if g then userWind("Gale", g, Vector3.yAxis, 0.5 + d.k * 0.4, 0.05); debris(g, 1.2 + d.k * 0.5, 8) end   -- v6: no extra ring
		shake(d.endPos, 1.6)
	end)
	if not d.air then local f = feetOf(char); if f then userWind("Gale", f, Vector3.yAxis, 0.4, 0.15) end end
	light(d.origin, ORANGE, 30, 5, 0.6)
	task.delay(XB_GAP, function() shake(hrp.Position, 1) end)
end
-- Q Flame Mantle: fire ribbons wrap the whole body for the duration
function FX.MantleOn(d)
	local char = d.char; local hrp = charHRP(char); if not hrp then return end
	local h = attachAt(CFrame.new())
	local ribbons = {}
	for k = 1, 4 do
		local a0 = Instance.new("Attachment"); a0.Parent = h
		local a1 = Instance.new("Attachment"); a1.Parent = h
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 20
		b.Texture = TEX.fire; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 2.5; b.TextureSpeed = 2 + k * 0.3
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2
		b.Color = ColorSequence.new(Color3.fromRGB(255, 110, 30), Color3.fromRGB(255, 220, 140))
		b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.2), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 1) })
		b.Width0, b.Width1 = 0.6, 0.35; b.Parent = h
		table.insert(ribbons, { a0 = a0, a1 = a1, b = b, ph = k * math.pi / 2 })
	end
	local t0 = os.clock()
	animate(d.dur, function(x)
		if not hrp.Parent then return end
		local t = os.clock() - t0
		local R = 2.1
		for _, r in ipairs(ribbons) do
			local a = t * 3 + r.ph
			local a2 = a + 2.2
			local p0 = hrp.Position + V(math.cos(a) * R, -2.6, math.sin(a) * R)
			local p1 = hrp.Position + V(math.cos(a2) * R, 2.4, math.sin(a2) * R)
			r.a0.WorldCFrame = CFrame.fromMatrix(p0, V(-math.sin(a), 0, math.cos(a)), Vector3.yAxis)
			r.a1.WorldCFrame = CFrame.fromMatrix(p1, V(-math.sin(a2), 0, math.cos(a2)), Vector3.yAxis)
			r.b.CurveSize0 = R * 1.4; r.b.CurveSize1 = R * 1.4
			if x > 0.85 then r.b.Transparency = NumberSequence.new(0.2 + (x - 0.85) / 0.15 * 0.8) end
		end
	end, function() h:Destroy() end)
	bloom(hrp.Position, 3, 0.3, ORANGE)
end
-- E Gauntlet Overdrive: the fists overheat (3D fire on both) for a few seconds
function FX.OverdriveOn(d)
	local char = d.char
	for _, side in ipairs({ "L", "R" }) do
		local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
		if hand then
			local f = Fire3D.new(hand, 1.3, function() return hand.Position - V(0, 0.5, 0) end, 1.6)
			task.delay(6, function() f:Destroy() end)
			bloom(hand.Position, 1.2, 0.25, ORANGE)
		end
	end
end
function FX.OverdriveBoom(d)
	Fire3D.burst(d.pos, 1.1, 5, 0.6)
	bloom(d.pos, 1.4, 0.2, ORANGE)
	shake(d.pos, 0.5)
end
-- T Rising Sun / Sunfall: a PILLAR of flame with two rings round it (gold + red, like the user's sheet)
function FX.SunPillar(d)
	local dir = d.down and -Vector3.yAxis or Vector3.yAxis
	local base = d.down and (d.pos + V(0, d.h, 0)) or d.pos
	local j = Fire3D.jet(function() return base, dir end, { rate = 80, len = d.h, width = d.r * 0.9, life = 0.45, spread = 0.05 })
	task.delay(0.6, function() j:Stop() end)
	impactKit(d.pos, Vector3.yAxis, d.r * 0.7, ORANGE, true)          -- v4 Phase 3: the pillar's foot hits the ground (v6: no wide ring)
	local mid = d.pos + V(0, d.h * 0.35, 0)
	local top = d.pos + V(0, d.h * 0.7, 0)
	task.delay(0.1, function() ringWave(mid, Vector3.yAxis, d.r * 1.8, Color3.fromRGB(255, 70, 40), 0.5) end)
	task.delay(0.2, function() ringWave(top, Vector3.yAxis, d.r * 1.4, GOLD, 0.5) end)
	userWind("Gale", d.pos, Vector3.yAxis, d.r / 10, 0.05)
	shake(d.pos, 1.3)
end
-- G Eruption: lava cracks across the ground + a ring of flame spikes + a central blast
function FX.Eruption(d)
	local h = attachAt(CFrame.new(d.pos))
	local cracks = {}
	for i = 1, 10 do
		local ang = i / 10 * math.pi * 2 + math.random() * 0.4
		local prev = d.pos
		for s = 1, 3 do
			local len = d.r * (0.14 + math.random() * 0.1)
			local a2 = ang + (math.random() - 0.5) * 0.6
			local nxt = prev + V(math.cos(a2) * len, 0, math.sin(a2) * len)
			local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
			p.Material = Enum.Material.Neon; p.Color = Color3.fromRGB(255, 120, 30)
			p.Size = V(0.26 - s * 0.06, 0.06, (nxt - prev).Magnitude)
			p.CFrame = CFrame.lookAt((prev + nxt) / 2 + V(0, 0.05, 0), nxt + V(0, 0.05, 0))
			p.Parent = h; table.insert(cracks, p)
			prev = nxt
		end
	end
	animate(2.2, function(x)
		for _, p in ipairs(cracks) do
			p.Transparency = math.max(0, (x - 0.2) / 0.8)
			p.Color = Color3.fromRGB(255, 120, 30):Lerp(Color3.fromRGB(120, 25, 5), x)
		end
	end, function() h:Destroy() end)
	for i = 1, 8 do
		local ang = i / 8 * math.pi * 2
		local p = d.pos + V(math.cos(ang) * d.r * 0.6, 0, math.sin(ang) * d.r * 0.6)
		task.delay(0.05 + 0.03 * i, function() Fire3D.burst(p, 1.3 + d.k, 3, 3) end)   -- spikes: flames thrown straight up (v6: after the flash)
	end
	impactKit(d.pos, Vector3.yAxis, 2.6 + d.k * 1.5, ORANGE, true)   -- v4 Phase 3 (was a plain bloom)
	task.delay(1 / 30, function() Fire3D.burst(d.pos, 2.4 + d.k * 2, 12, 1.2) end)   -- v6: staggered 1-3 frames
	task.delay(1 / 20, function() debris(d.pos, 1.3 + d.k * 0.4, 10) end)
	task.delay(1 / 15, function() userWind("Gale", d.pos, Vector3.yAxis, d.r / 22, 0.05) end)
	shake(d.pos, 1.8)
end
-- H Condensed Burner: one thin hyper-compressed white-gold line
function FX.Condensed(d)
	-- v4 Phase 3: ONE thin hyper-compressed layered beam (white core, gold rim, two gold streaks, no blue), short and sharp
	local dir = (d.to - d.from); local L = dir.Magnitude; dir = L > 0.01 and dir.Unit or Vector3.zAxis
	layeredBeam({ from = function() return d.from end, dir = function() return dir end, L = L + 0.5, R = 0.9, dur = 0.38,
		rim = GOLD, elec = false, hitBursts = false, muzzleRing = true })
	task.delay(XB_GAP + 0.06, function() impactKit(d.to, -dir, 1.3, GOLD) end)
	task.delay(XB_GAP, function() shake(d.from, 0.7) end)
end
-- Y Oath Flame: a burst of light and a rising ring
function FX.OathOn(d)
	local hrp = charHRP(d.char); if not hrp then return end
	bloom(hrp.Position, 4, 0.5, GOLD)
	local g = feetOf(d.char)
	if g then ringWave(g, Vector3.yAxis, 14, GOLD, 0.6, true); task.delay(1 / 30, function() userWind("Gale", g, Vector3.yAxis, 0.5, 0.1) end) end
	shake(hrp.Position, 0.8)
end

-- ---------------------------------------------------------------- the move panel (right side) + the charge bar
do
	local DEFS = require(ROOT:WaitForChild("XGMoves"))
	local THEME = { base = Color3.fromRGB(255, 200, 85), dw = Color3.fromRGB(255, 110, 40), udw = Color3.fromRGB(220, 200, 255) }
	local g = Instance.new("ScreenGui"); g.Name = "XGMovePanel"; g.ResetOnSpawn = false; g.IgnoreGuiInset = true; g.DisplayOrder = 6
	g.Parent = player:WaitForChild("PlayerGui")
	local list = Instance.new("Frame"); list.AnchorPoint = Vector2.new(1, 0.5); list.Position = UDim2.new(1, -14, 0.5, 0)
	list.Size = UDim2.fromOffset(236, 0); list.AutomaticSize = Enum.AutomaticSize.Y; list.BackgroundTransparency = 1; list.Parent = g
	local lay = Instance.new("UIListLayout"); lay.Padding = UDim.new(0, 4); lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Parent = list
	local title = Instance.new("TextLabel"); title.Size = UDim2.fromOffset(236, 22); title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBlack
	title.TextSize = 15; title.TextXAlignment = Enum.TextXAlignment.Right; title.TextStrokeTransparency = 0.5; title.LayoutOrder = 0; title.Parent = list
	local rows, curMode = {}, nil
	local function build(mode)
		for _, r in pairs(rows) do r.f:Destroy() end
		rows = {}
		curMode = mode
		local col = THEME[mode] or THEME.base
		title.Text = mode == "base" and "BASE STATE" or (mode == "dw" and "DYING WILL MODE" or "ULTIMATE DYING WILL MODE")
		title.TextColor3 = col
		local defs = DEFS.LIST[mode] or {}
		if #defs == 0 then
			local f = Instance.new("TextLabel"); f.Size = UDim2.fromOffset(236, 24); f.BackgroundTransparency = 0.4; f.BackgroundColor3 = Color3.fromRGB(12, 10, 14)
			f.Text = "no moves yet"; f.Font = Enum.Font.GothamBold; f.TextSize = 13; f.TextColor3 = Color3.fromRGB(220, 220, 230); f.LayoutOrder = 1; f.Parent = list
			rows.none = { f = f }
		end
		for i, dd in ipairs(defs) do
			local f = Instance.new("Frame"); f.Size = UDim2.fromOffset(236, 26); f.BackgroundColor3 = Color3.fromRGB(12, 10, 14); f.BackgroundTransparency = 0.35
			f.BorderSizePixel = 0; f.LayoutOrder = i; f.Parent = list
			Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)
			local key = Instance.new("TextLabel"); key.Size = UDim2.fromOffset(26, 26); key.BackgroundColor3 = col; key.BackgroundTransparency = 0.15
			key.Text = dd.key; key.Font = Enum.Font.GothamBlack; key.TextSize = 14; key.TextColor3 = Color3.fromRGB(20, 14, 10); key.Parent = f
			Instance.new("UICorner", key).CornerRadius = UDim.new(0, 4)
			local name = Instance.new("TextLabel"); name.Position = UDim2.fromOffset(32, 0); name.Size = UDim2.new(1, -72, 1, -4); name.BackgroundTransparency = 1
			name.Font = Enum.Font.GothamBold; name.TextSize = 13; name.TextXAlignment = Enum.TextXAlignment.Left; name.TextColor3 = Color3.fromRGB(240, 236, 230)
			name.Text = dd.name .. (dd.charge and "  •" or ""); name.Parent = f
			local cdT = Instance.new("TextLabel"); cdT.AnchorPoint = Vector2.new(1, 0); cdT.Position = UDim2.new(1, -6, 0, 0); cdT.Size = UDim2.new(0, 38, 1, -4)
			cdT.BackgroundTransparency = 1; cdT.Font = Enum.Font.GothamBold; cdT.TextSize = 12; cdT.TextXAlignment = Enum.TextXAlignment.Right
			cdT.TextColor3 = Color3.fromRGB(255, 255, 255); cdT.Text = ""; cdT.Parent = f
			local barBg = Instance.new("Frame"); barBg.Position = UDim2.new(0, 32, 1, -4); barBg.Size = UDim2.new(1, -38, 0, 3); barBg.BackgroundColor3 = Color3.fromRGB(50, 44, 40)
			barBg.BorderSizePixel = 0; barBg.Parent = f
			local bar = Instance.new("Frame"); bar.Size = UDim2.fromScale(1, 1); bar.BackgroundColor3 = col; bar.BorderSizePixel = 0; bar.Parent = barBg
			rows[dd.id] = { f = f, name = name, cdT = cdT, bar = bar, key = key, d = dd }
		end
	end
	-- charge bar (bottom centre)
	local cb = Instance.new("Frame"); cb.AnchorPoint = Vector2.new(0.5, 1); cb.Position = UDim2.new(0.5, 0, 1, -170); cb.Size = UDim2.fromOffset(280, 10)
	cb.BackgroundColor3 = Color3.fromRGB(20, 16, 14); cb.BackgroundTransparency = 0.2; cb.BorderSizePixel = 0; cb.Visible = false; cb.Parent = g
	Instance.new("UICorner", cb).CornerRadius = UDim.new(0, 5)
	local cfill = Instance.new("Frame"); cfill.Size = UDim2.fromScale(0, 1); cfill.BorderSizePixel = 0; cfill.BackgroundColor3 = THEME.base; cfill.Parent = cb
	Instance.new("UICorner", cfill).CornerRadius = UDim.new(0, 5)
	local clab = Instance.new("TextLabel"); clab.AnchorPoint = Vector2.new(0.5, 1); clab.Position = UDim2.new(0.5, 0, 0, -4); clab.Size = UDim2.fromOffset(280, 16)
	clab.BackgroundTransparency = 1; clab.Font = Enum.Font.GothamBlack; clab.TextSize = 13; clab.TextColor3 = Color3.fromRGB(255, 240, 220); clab.TextStrokeTransparency = 0.4; clab.Parent = cb
	local ch = nil
	XGPANEL = {}
	function XGPANEL.charge(id, max)
		if not id then ch = nil; cb.Visible = false; return end
		local dd = DEFS.BY_ID[id]
		ch = { t0 = os.clock(), max = max or 1, name = dd and dd.name or id }
		cfill.BackgroundColor3 = THEME[dd and dd.state or "base"] or THEME.base
		cb.Visible = true
	end
	RunService.RenderStepped:Connect(function()
		local char = player.Character
		local eq = char and char:FindFirstChild(TOOL_NAME) ~= nil
		g.Enabled = eq and true or false
		if not eq then return end
		local mode = char:GetAttribute("XGUlt") and "udw" or (char:GetAttribute("XGAwake") and "dw" or "base")
		if mode ~= curMode then build(mode) end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local air = char:GetAttribute("XGFlying") or (hum and hum.FloorMaterial == Enum.Material.Air)
		local now = workspace:GetServerTimeNow()
		for id, r in pairs(rows) do
			if r.d then
				r.name.Text = (air and r.d.air or r.d.name) .. (r.d.charge and "  •" or "")
				local readyAt = char:GetAttribute("XGMV_" .. id) or 0
				local left = readyAt - now
				local frac = left > 0 and (1 - left / r.d.cd) or 1
				r.bar.Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1)
				r.cdT.Text = left > 0 and string.format("%.1f", left) or ""
				r.f.BackgroundTransparency = left > 0 and 0.55 or 0.35
				r.key.BackgroundTransparency = left > 0 and 0.6 or 0.15
			end
		end
		if ch then
			local a = math.clamp((os.clock() - ch.t0) / ch.max, 0, 1)
			cfill.Size = UDim2.fromScale(a, 1)
			clab.Text = (a >= 1 and "FULL  " or "CHARGING  ") .. string.upper(ch.name)
			if a >= 1 then cfill.BackgroundTransparency = (math.sin(os.clock() * 25) > 0) and 0 or 0.4 end
		else cfill.BackgroundTransparency = 0 end
	end)
end

-- ===================================================================== state cutscenes + Ultimate Dying Will (2026-11-21)
-- Only the player transforming gets the camera shots / screen grade; everyone sees the effects.
ULT_FIRE = { outer = Color3.fromRGB(25, 80, 235), mid = Color3.fromRGB(60, 150, 255), core = Color3.fromRGB(130, 205, 255) }   -- 2026-11-22: saturated blue + cyan core (near-white read ghostly; too bright blew to white)   -- Ultimate = SKY FLAME (user pick, 2026-11-21)
-- a scripted camera shot: shotFn(t) -> CFrame for t in 0..dur, then the normal camera comes back
local camBusy = false
local function camShot(dur, shotFn)
	local cam = workspace.CurrentCamera
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if camBusy or not hum then return end
	camBusy = true
	cam.CameraType = Enum.CameraType.Scriptable
	local t0 = os.clock()
	local conn
	local function restore()
		if conn then conn:Disconnect() end
		cam.CameraType = Enum.CameraType.Custom
		if hum.Parent then cam.CameraSubject = hum end
		camBusy = false
	end
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t >= dur or not (char.Parent and hum.Health > 0) then restore(); return end
		local ok, cf = pcall(shotFn, t)
		if ok and cf then cam.CFrame = cf end
	end)
end
local function headOf(char) return char:FindFirstChild("Head") end

-- BASE -> DYING WILL: the camera cuts in on the forehead as it ignites, then cuts wide for the explosion
local _awakenFx = FX.AwakenSeq
function FX.AwakenSeq(d)
	_awakenFx(d)
	local char = d.char
	if char ~= player.Character then return end
	local hrp, head = charHRP(char), headOf(char)
	if not (hrp and head) then return end
	local look = hrp.CFrame.LookVector
	local right = hrp.CFrame.RightVector
	camShot(1.45, function(t)
		local hp = head.Position
		if t < 0.74 then                                    -- close on the forehead, pushing in
			local k = t / 0.74
			local dist = 4.4 - 1.0 * k                      -- low, looking UP under the hair at the forehead
			return CFrame.lookAt(hp + look * dist + right * 0.7 + V(0, -0.55, 0), hp + V(0, 0.3, 0))
		end
		local k = (t - 0.74) / 0.71                         -- CUT wide: the pillar of fire, pulling back
		local p = hrp.Position
		return CFrame.lookAt(p + look * (13 + 5 * k) + right * 4 + V(0, 3 + 2 * k, 0), p + V(0, 5, 0))
	end)
end

-- DYING WILL -> BASE: a short exhale - the head flame goes first, then the gloves, a breath of wind at the feet
local _calmFx = FX.CalmSeq
function FX.CalmSeq(d)
	local char = d.char; if not char then return end
	local head = headOf(char)
	if head then bloom(head.Position + V(0, 0.8, 0), 1.2, 0.25, GOLD) end
	task.delay(0.14, function() pcall(_calmFx, d) end)
	local f = feetOf(char); if f then userWind("Pulse", f, Vector3.yAxis, 0.4, 0.25) end
	if char == player.Character then
		local cam = workspace.CurrentCamera
		local fov0 = cam.FieldOfView
		animate(0.8, function(x) cam.FieldOfView = fov0 - 6 * math.sin(x * math.pi) end, function() cam.FieldOfView = fov0 end)
	end
end

-- DYING WILL -> ULTIMATE (2.3 s): the world goes dark, the camera orbits the head while the sky ring glows,
-- then at 1.5 s the flame turns pure and a pressure wave flattens the ground (white flash, wide low shot)
function FX.UltSeq(d)
	local char = d.char; if not char then return end
	local hrp = charHRP(char); if not hrp then return end
	local feet = feetOf(char) or (hrp.Position - V(0, 3, 0))
	-- everyone: the calm before it - the user's wind gathering at the feet, two heartbeat rings, the ring glows
	local wl = windLoop(feet, 0.5, 0.8)
	task.delay(1.5, function() wl() end)
	for _, t in ipairs({ 0.55, 1.05 }) do
		task.delay(t, function() if char.Parent then ringWave(feetOf(char) or feet, Vector3.yAxis, 7, GOLD, 0.45) end end)
	end
	task.delay(0.9, function()
		local hand = char:FindFirstChild("RightHand")
		if hand then bloom(hand.Position, 0.7, 0.55, CORE) end                -- the sky ring lights up
	end)
	task.delay(1.5, function()
		if not char.Parent then return end
		local p = hrp.Position
		local g = feetOf(char) or feet
		bloom(p + V(0, 1, 0), 5, 0.6, GOLD)
		ringWave(g, Vector3.yAxis, 32, CORE, 0.7, true)
		task.delay(0.08, function() ringWave(g, Vector3.yAxis, 20, ORANGE, 0.6) end)
		userWind("Gale", g, Vector3.yAxis, 1.0, 0.05)
		light(p, GOLD, 50, 6, 1.2)
		shake(p, 2)
	end)
	if char ~= player.Character then return end
	-- the transforming player: grade + camera
	local cc = Instance.new("ColorCorrectionEffect"); cc.Parent = Lighting
	local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.DisplayOrder = 50; gui.Name = "XGUltCut"
	local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BorderSizePixel = 0
	flash.BackgroundColor3 = Color3.fromRGB(255, 246, 225); flash.BackgroundTransparency = 1; flash.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
	local cam = workspace.CurrentCamera
	local fov0 = cam.FieldOfView
	animate(2.3, function(x)
		local t = x * 2.3
		if t < 1.5 then
			local k = math.min(1, t / 0.9)
			cc.Brightness = -0.28 * k; cc.Saturation = -0.8 * k; cc.Contrast = 0.25 * k
			cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 225, 190), k)
		else
			local e = math.min(1, (t - 1.5) / 0.45)
			flash.BackgroundTransparency = 0.1 + 0.9 * e
			cc.Brightness = 0.3 * (1 - e); cc.Saturation = 0.3 * (1 - e); cc.Contrast = 0.1 * (1 - e)
			cc.TintColor = Color3.fromRGB(255, 235, 205):Lerp(Color3.new(1, 1, 1), e)
			cam.FieldOfView = fov0 + 12 * (1 - e)
		end
	end, function() cc:Destroy(); gui:Destroy(); cam.FieldOfView = fov0 end)
	local head = headOf(char)
	local look0 = hrp.CFrame.LookVector
	local yaw0 = math.atan2(look0.X, look0.Z)
	camShot(2.3, function(t)
		local hp = head and head.Position or hrp.Position + V(0, 1.5, 0)
		if t < 1.45 then                                    -- slow orbit round the head (200 degrees), drifting out
			local k = t / 1.45
			local a = yaw0 + math.rad(-100 + 200 * k)
			local r = 4.6 + 2 * k
			return CFrame.lookAt(hp + V(math.sin(a) * r, 0.2 + 0.6 * k, math.cos(a) * r), hp + V(0, 0.2, 0))
		end
		local k = (t - 1.45) / 0.85                         -- CUT: wide, low, the wave rolling out
		local p = hrp.Position
		local rt = hrp.CFrame.RightVector
		return CFrame.lookAt(p + look0 * (15 + 5 * k) + rt * 5 + V(0, 1.2 + 1.5 * k, 0), p + V(0, 2.5, 0))
	end)
end

-- ULTIMATE -> DYING WILL (B): the pure flame settles back
function FX.UltCalm(d)
	local char = d.char; if not char then return end
	local head = headOf(char)
	if head then bloom(head.Position + V(0, 1, 0), 1.6, 0.3, CORE) end
	local f = feetOf(char)
	if f then ringWave(f, Vector3.yAxis, 10, GOLD, 0.5); userWind("Pulse", f, Vector3.yAxis, 0.5, 0.2) end
	if char == player.Character then
		local cam = workspace.CurrentCamera
		local fov0 = cam.FieldOfView
		animate(0.6, function(x) cam.FieldOfView = fov0 - 6 * math.sin(x * math.pi) end, function() cam.FieldOfView = fov0 end)
	end
end

-- KNOCKOUT CAM (round 6, video study 3 "finisher knockout cam"), the KILLER's screen only, when an X-Gloves hit
-- KOs someone: the attacker freezes longer (a slow-mo feel), a 2-frame black-and-white IMPACT FRAME with the target lit
-- as a white silhouette, one white frame, then a 0.6 s close-up that drifts round the target while colour comes back.
-- (Impact frames are kept for big moments only - the skill's measured rule: ultimates and KOs, never ordinary hits.)
local koLast = 0
function FX.KO(d)
	local tgt = d.target
	local root = tgt and (tgt:FindFirstChild("HumanoidRootPart") or tgt:FindFirstChild("Torso"))
	local me = player.Character
	local myRoot = me and me:FindFirstChild("HumanoidRootPart")
	if not (root and myRoot) or os.clock() - koLast < 2 then return end
	koLast = os.clock()
	if recs[me] then recs[me].stopUntil = os.clock() + 0.28 end
	local cc = Instance.new("ColorCorrectionEffect"); cc.Saturation = -1; cc.Contrast = 0.9; cc.Brightness = -0.08; cc.Parent = Lighting
	local hl = Instance.new("Highlight"); hl.Adornee = tgt; hl.FillColor = Color3.new(1, 1, 1); hl.FillTransparency = 0
	hl.OutlineTransparency = 1; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = fx
	local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.DisplayOrder = 40; gui.Name = "XGKOFrame"
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BorderSizePixel = 0; f.BackgroundColor3 = Color3.fromRGB(255, 248, 235)
	f.BackgroundTransparency = 1; f.Parent = gui; gui.Parent = player:WaitForChild("PlayerGui")
	local cam = workspace.CurrentCamera
	local fov0 = cam.FieldOfView
	animate(0.7, function(x)
		local t = x * 0.7
		if t < 0.066 then                                                -- impact frame: black/white, target a white shape
			f.BackgroundTransparency = 1
		elseif t < 0.1 then                                              -- one white frame
			hl.Enabled = false; f.BackgroundTransparency = 0.15
		else                                                             -- colour returns through the close-up
			hl.Enabled = false
			local e = math.clamp((t - 0.1) / 0.5, 0, 1)
			f.BackgroundTransparency = 0.15 + 0.85 * math.min(1, e * 4)
			cc.Saturation = -1 + e; cc.Contrast = 0.9 * (1 - e); cc.Brightness = -0.08 * (1 - e)
			cam.FieldOfView = fov0 - 18 * math.sin(math.min(1, e) * math.pi)
		end
	end, function() cc:Destroy(); hl:Destroy(); gui:Destroy(); cam.FieldOfView = fov0 end)
	local p0 = root.Position
	local toT = (p0 - myRoot.Position) * Vector3.new(1, 0, 1)
	toT = toT.Magnitude > 0.1 and toT.Unit or myRoot.CFrame.LookVector
	local side = toT:Cross(Vector3.yAxis)
	task.delay(0.1, function()
		camShot(0.6, function(t)
			local a = math.rad(-20 + 40 * (t / 0.6))
			local look = root.Parent and root.Position or p0
			local off = (side * math.cos(a) - toT * math.sin(a)) * 7 + Vector3.new(0, 1.6, 0)
			return CFrame.lookAt(look + off, look)
		end)
	end)
end

-- while in Ultimate: a constant low pressure of the user's own wind at the feet (one quiet layer, nothing else)
do
	local ultWind = {}
	RunService.Heartbeat:Connect(function()
		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			local on = char and char.Parent and char:GetAttribute("XGUlt") == true and not char:GetAttribute("XGFlying")
			if on and not ultWind[char] then ultWind[char] = windLoop(feetOf(char) or charHRP(char).Position, 0.38, 0.45)
			elseif not on and char and ultWind[char] then ultWind[char](); ultWind[char] = nil end
			if on and ultWind[char] then local f = feetOf(char); if f then ultWind[char](f) end end
		end
		for c, w in pairs(ultWind) do if not c.Parent then w(); ultWind[c] = nil end end
	end)
end

-- 2026-11-22 (user): hitting ANYTHING while flying fast = an impact + an impact frame. Everyone sees the impact (flash,
-- spark ring, the user's Gale, rocks off the floor, shake); the flier (and a player who got hit) also get the frame.
local function flyImpactFrame(target)
	local me = player.Character; if not me then return end
	local cc = Instance.new("ColorCorrectionEffect"); cc.Saturation = -1; cc.Contrast = 1; cc.Brightness = -0.1; cc.Parent = Lighting
	local hls = {}
	for _, m in ipairs({ me, target }) do
		if m then
			local hl = Instance.new("Highlight"); hl.Adornee = m; hl.FillColor = Color3.new(1, 1, 1); hl.FillTransparency = 0
			hl.OutlineTransparency = 1; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = fx
			table.insert(hls, hl)
		end
	end
	local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.DisplayOrder = 40; gui.Name = "XGFlyImpactFrame"
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BorderSizePixel = 0; fr.BackgroundColor3 = Color3.fromRGB(255, 250, 240)
	fr.BackgroundTransparency = 1; fr.Parent = gui; gui.Parent = player:WaitForChild("PlayerGui")
	local cam = workspace.CurrentCamera
	local fov0 = cam.FieldOfView
	animate(0.38, function(x)
		local t = x * 0.38
		if t < 0.066 then                                   -- 2 frames: black and white, the bodies white shapes
			fr.BackgroundTransparency = 1
		elseif t < 0.1 then                                 -- 1 white frame
			for _, h in ipairs(hls) do h.Enabled = false end
			fr.BackgroundTransparency = 0.2
		else                                                -- colour back, FOV punch out
			for _, h in ipairs(hls) do h.Enabled = false end
			local e = math.clamp((t - 0.1) / 0.28, 0, 1)
			fr.BackgroundTransparency = 0.2 + 0.8 * math.min(1, e * 3)
			cc.Saturation = -1 + e; cc.Contrast = 1 - e; cc.Brightness = -0.1 * (1 - e)
			cam.FieldOfView = fov0 + 10 * math.sin(e * math.pi)
		end
	end, function() cc:Destroy(); for _, h in ipairs(hls) do h:Destroy() end; gui:Destroy(); cam.FieldOfView = fov0 end)
end
function FX.FlyImpact(d)
	local pos, n, k = d.pos, (d.normal or Vector3.yAxis), d.k or 1
	impactKit(pos, n, 1.6 + 1.4 * k, PALE, true)
	userWind("Gale", pos + n * 0.5, n, 0.35 + 0.3 * k, 0.1)
	if d.ground or n.Y > 0.55 then debris(pos, 1 + k, math.floor(5 + 4 * k)) end
	shake(pos, 0.8 + 0.9 * k)
	if d.char == player.Character or (d.target and d.target == player.Character) then flyImpactFrame(d.target ~= player.Character and d.target or d.char) end
end

-- 2026-11-22 METEOR ENTRY (Ultimate, near top speed): like a meteor hitting the atmosphere - a flattened blue-white shock
-- front ahead of the body, a plasma sheath of streak beams flaring back round it, sparks ablating off behind, and shock
-- rings breaking away. All scale with speed (more again on boost). Beams + particles only, never Trails.
local BOOST = { held = false }
local METEOR_FROM, METEOR_FULL = 230, 300          -- studs/s: starts near the Ultimate top speed (300), full at it
-- 2026-11-22 (user): "remove the mesh vfx from the ultimate flight and just have the wind pressure". No shells, sheath,
-- sparks or rings any more: at top Ultimate speed the user's OWN wind (Pulse, Gale on boost; colours untouched) breaks
-- off the front of the body along the flight path, so the air itself shows the pressure.
local function meteorStep(f, char, hrp, speed, ult, t)
	local m = ult and math.clamp((speed - METEOR_FROM) / (METEOR_FULL - METEOR_FROM), 0, 1) or 0
	if m <= 0.05 then return end
	local over = math.clamp((speed - METEOR_FULL) / METEOR_FULL, 0, 1)        -- boost (up to 600 studs/s)
	if os.clock() < (f.nextPress or 0) then return end
	f.nextPress = os.clock() + (0.2 - 0.08 * over)
	local vel = hrp.AssemblyLinearVelocity
	local vd = vel.Magnitude > 1 and vel.Unit or hrp.CFrame.LookVector
	userWind(over > 0.3 and "Gale" or "Pulse", hrp.Position + vd * 3 * f.k, -vd, (0.35 + 0.25 * m + 0.35 * over) * f.k, 0.2 * (1 - m))
end
local function startFlyFx(char)
	local k = (char:FindFirstChild("UpperTorso") and char.UpperTorso.Size.Y / 1.551) or 1
	local f = { char = char, k = k, items = {}, jets = {}, wings = {} }
	for _, side in ipairs({ "L", "R" }) do
		local h = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
		if h then
			local outer = mesh("FlamePlume", ORANGE, 0.6)
			local inner = mesh("FlamePlume", CORE, 0.45)
			local holder = attachAt(h.CFrame)
			local a = (VFX:FindFirstChild("ThrusterFlames") or VFX.HandFlames):Clone(); a.Parent = holder   -- the flight thrusters keep their own (old) flames
			jetFlames(a, 70, NumberRange.new(10, 18), NumberRange.new(0.12, 0.22))     -- 2026-11-21: short, so the stream never reaches the chase camera
			for _, e in ipairs(a:GetChildren()) do if e:IsA("ParticleEmitter") and e.Name == "Embers" then e.Enabled = false end end   -- no trail
			local beam = torch()
			local wind = windWrap(char, side)
			local sideC = side
			local j3 = nil      -- (no world-space flames in flight: they trailed behind - the torch is locked to the palm)
			local ems = {}
			for _, e in ipairs(a:GetChildren()) do if e:IsA("ParticleEmitter") and e.Enabled then table.insert(ems, { e = e, size = e.Size, color = e.Color }) end end
			table.insert(f.jets, { side = side, outer = outer, inner = inner, holder = holder, beam = beam, wind = wind, j3 = j3, ems = ems })
			table.insert(f.items, outer); table.insert(f.items, inner); table.insert(f.items, holder); table.insert(f.items, beam.h)
			if wind then table.insert(f.items, wind.h) end
		end
		-- (2026-11-22 user: all mode fire scrapped until a proper fire VFX - the FlameWing meshes are gone; thrusters stay)
	end
	-- the always-on awakened hand flames would shed a picket line of flames at flight speed: the jets replace them
	f.paused = {}
	for _, e in ipairs(char:GetDescendants()) do
		if e:IsA("ParticleEmitter") and e.Parent and e.Parent.Name == "XGFlames" and e.Enabled then e.Enabled = false; table.insert(f.paused, e) end
	end
	-- the air tearing past the body: textured streak beams around the flier, along the flight path
	f.air = {}
	local airH = attachAt(CFrame.new()); table.insert(f.items, airH)
	-- GROUND DOWNWASH (user, 2026-11-20: helicopter-strong - "the fire pressure is strong enough to lift a human").
	-- Built ONLY from the user's own wind (ReplicatedStorage.WindChargeVFX): FeetWind (shockwind / inner wind /
	-- outerwind / RiseRings) runs continuously and Gale (shock + ring + rise) beats out across the ground. Their
	-- textures, near-black colours and brightness are untouched; only size and rate scale with how low you fly.
	local gp = attachAt(CFrame.new()); table.insert(f.items, gp)
	local DW = { feet = {}, gale = nil, nextGale = 0 }
	local function scaleSize(e, k)
		local kp = {}
		for _, p in ipairs(e.Size.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k)) end
		e.Size = NumberSequence.new(kp)
	end
	if WINDFX then
		local feet = WINDFX:FindFirstChild("FeetWind")
		if feet then
			local fw = feet:Clone(); fw.Parent = gp
			for _, e in ipairs(fw:GetDescendants()) do
				-- ONLY the user's own wind (shockwind / outerwind / inner wind) - wide and a bit more see-through; no extras
				if e:IsA("ParticleEmitter") and e.Name ~= "RiseRings" then
					scaleSize(e, 3.4); e.Rate = 0
					local kp = {}
					for _, p in ipairs(e.Transparency.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value + (1 - p.Value) * 0.35)) end
					e.Transparency = NumberSequence.new(kp)
					table.insert(DW.feet, { e = e, rate = e:GetAttribute("TargetRate") or 4, baseT = e.Transparency })
				elseif e:IsA("ParticleEmitter") then e:Destroy() end
			end
		end
	end
	DW.scale = scaleSize
	f.ground = { h = gp, dw = DW }
	for i = 1, 3 do
		local a0 = Instance.new("Attachment"); a0.Parent = airH
		local a1 = Instance.new("Attachment"); a1.Parent = airH
		local b = Instance.new("Beam")
		b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.LightEmission = 1; b.LightInfluence = 0
		b.Texture = TEX.streaks; b.TextureMode = Enum.TextureMode.Wrap; b.TextureSpeed = -(2 + i * 0.4); b.Segments = 8
		b.Brightness = 6; b.Color = ColorSequence.new(WIND_C); b.Parent = airH
		table.insert(f.air, { a0 = a0, a1 = a1, b = b, ang = i * math.pi * 2 / 3 + math.random() * 0.4, r = 1.4 + math.random() * 0.9 })
	end
	flyFx[char] = f
end
local function stopFlyFx(char)
	local f = flyFx[char]; if not f then return end
	flyFx[char] = nil
	for _, e in ipairs(f.paused or {}) do if e.Parent then e.Enabled = true end end
	for _, j in ipairs(f.jets) do if j.j3 then j.j3:Stop() end end
	for _, x in ipairs(f.items) do
		x:Destroy()
	end
end
RunService.RenderStepped:Connect(function()
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		local flying = char and char.Parent and char:GetAttribute("XGFlying")
		if flying and not flyFx[char] then pcall(startFlyFx, char) elseif not flying and char and flyFx[char] then stopFlyFx(char) end
	end
	local t = os.clock()
	for char, f in pairs(flyFx) do
		if not char.Parent then stopFlyFx(char) else
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local ut = char:FindFirstChild("UpperTorso")
			if hrp and ut then
				local speed = hrp.AssemblyLinearVelocity.Magnitude
				local alpha = math.clamp((speed - 10) / 70, 0, 1)
				-- 2026-11-22 ULTIMATE: blue palm fire 2.5x bigger; BOOST stretches it again (length x1.6, width x1.15)
				local ult = char:GetAttribute("XGUlt") == true
				local boost = ult and (char:GetAttribute("XGBoost") == true or (char == player.Character and BOOST.held))
				local wantL = ult and (boost and 4.0 or 2.5) or 1
				local wantW = ult and (boost and 2.9 or 2.5) or 1
				local dtk = math.min(1, (os.clock() - (f.lastT or os.clock())) * 4); f.lastT = os.clock()
				f.sizeL = (f.sizeL or 1) + (wantL - (f.sizeL or 1)) * dtk
				f.sizeW = (f.sizeW or 1) + (wantW - (f.sizeW or 1)) * dtk
				if f.ultOn ~= ult then
					f.ultOn = ult
					for _, j in ipairs(f.jets) do
						j.beam.palette(ult)
						for _, x in ipairs(j.ems) do
							x.e.Color = ult and ColorSequence.new(Color3.fromRGB(235, 248, 255), Color3.fromRGB(60, 130, 255)) or x.color
						end
					end
				end
				if math.abs((f.emK or 1) - f.sizeW) > 0.05 then
					f.emK = f.sizeW
					for _, j in ipairs(f.jets) do for _, x in ipairs(j.ems) do x.e.Size = scaleNS(x.size, f.emK) end end
				end
				meteorStep(f, char, hrp, speed, ult, t)
				local press = 0                                          -- how much the jets point DOWN at the ground (0..1)
				for _, j in ipairs(f.jets) do
					local pos, n = palmFrame(char, j.side)              -- the jet leaves the palm, along the palm's normal
					if pos then
						press = math.max(press, -n.Y)
						local flick = 1 + 0.12 * math.sin(t * 37 + pos.X) + 0.06 * math.sin(t * 71)
						local L = (3.5 + 10 * alpha) * f.k * flick * f.sizeL
						local W = (1.1 + 0.7 * alpha) * f.k * f.sizeW
						local cf = axisCF(pos, n)
						j.outer.Size = V(W, W, L); j.outer.CFrame = cf * CFrame.new(0, 0, L / 2) * CFrame.Angles(0, 0, t * 6)
						j.inner.Size = V(W * 0.45, W * 0.45, L * 0.7); j.inner.CFrame = cf * CFrame.new(0, 0, L * 0.35) * CFrame.Angles(0, 0, -t * 9)
						j.beam.set(pos, n, (2.9 + 3.4 * alpha) * f.k * flick * f.sizeL, W * 0.85)  -- the high-pressure torch (Ultimate: blue, 2.5x; boost: longer)
						if j.j3 then j.j3:Set(math.min(L * 0.6, 6.5 * f.k), W * 0.75) end
						local right = n:Cross(Vector3.yAxis); if right.Magnitude < 0.1 then right = Vector3.xAxis end
						j.holder.CFrame = CFrame.fromMatrix(pos, right.Unit, n)
					end
					if j.wind then j.wind.set(0.55 + 0.45 * alpha) end
				end
				local vel = hrp.AssemblyLinearVelocity
				-- ground DOWNWASH: within 30 studs the jets hammer the air flat across the ground (the user's wind, scaled)
				local gpar = RaycastParams.new(); gpar.FilterType = Enum.RaycastFilterType.Exclude; gpar.FilterDescendantsInstances = { char, fx }
				-- 2026-11-22 (user): the ground pressure matches Ultimate: bigger, stronger and reaching higher (more again on boost)
				local G = f.ground
				local gk = ult and (boost and 2.2 or 1.8) or 1
				if G.dw.k ~= gk then
					local r = gk / (G.dw.k or 1); G.dw.k = gk
					for _, x in ipairs(G.dw.feet) do G.dw.scale(x.e, r) end
				end
				local hitG = workspace:Raycast(hrp.Position, V(0, -30 * gk, 0), gpar)
				if hitG then
					local close = math.clamp(1 - (hrp.Position.Y - hitG.Position.Y - 2) / (28 * gk), 0, 1)
					local nrm = hitG.Normal
					local rt = nrm:Cross(Vector3.zAxis); rt = rt.Magnitude > 0.1 and rt.Unit or Vector3.xAxis
					G.h.CFrame = CFrame.fromMatrix(hitG.Position + nrm * 0.2, rt, nrm)
					-- only when the jets push DOWN on the ground (hover / rise / slow): flying level, they point behind you
					local down = math.clamp((press - 0.35) / 0.5, 0, 1)
					if ult then down = math.max(down, math.clamp((speed - 120) / 150, 0, 0.8)) end   -- Ultimate skimming low flattens the ground too
					-- weaker the higher you are: full on the ground, nothing at 30 studs (fewer rings AND more see-through)
					local strength = close ^ 1.4
					local fadeT = (1 - strength) * 0.6
					for _, x in ipairs(G.dw.feet) do
						x.e.Rate = x.rate * (0.1 + 1.4 * strength) * down * (close > 0.02 and 1 or 0) * math.sqrt(gk)
						if not x.lastFade or math.abs(x.lastFade - fadeT) > 0.03 then
							x.lastFade = fadeT
							local kp = {}
							for _, p in ipairs(x.baseT.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value + (1 - p.Value) * fadeT)) end
							x.e.Transparency = NumberSequence.new(kp)
						end
					end
				else
					for _, x in ipairs(G.dw.feet) do x.e.Rate = 0 end
				end
				for _, s in ipairs(f.air) do
					if speed > 14 then
						local fwd = vel.Unit
						local u = fwd:Cross(math.abs(fwd.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis).Unit
						local v = fwd:Cross(u)
						local ang = s.ang + t * 1.3
						local o = (u * math.cos(ang) + v * math.sin(ang)) * s.r * f.k
						local L = (4 + 9 * alpha) * f.k
						s.a0.WorldPosition = hrp.Position + o + fwd * 2 * f.k
						s.a1.WorldPosition = hrp.Position + o - fwd * L
						s.b.Width0, s.b.Width1 = 0.22 * f.k, 0.06 * f.k
						s.b.TextureLength = L * 0.8
						s.b.Transparency = NSq({0, 1, 0.2, 0.35 + 0.6 * (1 - alpha), 1, 1})
					else
						s.b.Transparency = NumberSequence.new(1)
					end
				end
				for _, wg in ipairs(f.wings) do
					local s = 0.4 + 0.6 * alpha
					wg.w.Size = V(1.4, 0.18, 2.2) * f.k * s * (1 + 0.08 * math.sin(t * 23))
					wg.w.CFrame = ut.CFrame * CFrame.new(wg.s * 0.6 * f.k, 0.45 * f.k, 0.45 * f.k) * CFrame.Angles(math.rad(25), math.rad(-28 * wg.s), 0)
						* CFrame.new(0, 0, wg.w.Size.Z / 2)
					wg.w.Transparency = 0.25 + 0.6 * (1 - alpha)
				end
			end
		end
	end
end)

-- awakened gloves breathe a gentle wind round both forearms (flight turns it right up) - user, 2026-11-20
local idleWind = {}
local function dropIdle(char) for _, x in ipairs(idleWind[char] or {}) do x.destroy() end; idleWind[char] = nil end
RunService.RenderStepped:Connect(function()
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		local on = char and char.Parent and char:GetAttribute("XGAwake") and not char:GetAttribute("XGFlying")
		if on and not idleWind[char] then
			local w = {}
			for _, side in ipairs({ "L", "R" }) do local x = windWrap(char, side); if x then table.insert(w, x) end end
			idleWind[char] = w
		elseif not on and char and idleWind[char] then dropIdle(char) end
	end
	for char, w in pairs(idleWind) do
		if not char.Parent then dropIdle(char) else for _, x in ipairs(w) do pcall(x.set, 0.3) end end
	end
end)

-- ===================================================================== flight controller (the local player only)
-- Like the reference video: fly where the camera looks (W/A/S/D or thumbstick, Space up, Ctrl down), speed builds
-- smoothly, the body lies flat along the flight path and banks into turns, chase camera widens with speed.
local controls
task.spawn(function()
	pcall(function() controls = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end)
end)
local fl
local FLY_FAST = 90                       -- studs/s: faster than this, hitting anything is an impact
local function flyStart()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hrp and hum) then return end
	hum.PlatformStand = true
	local att = Instance.new("Attachment"); att.Name = "XGFly"; att.Parent = hrp
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector; lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = 4e6; lv.VectorVelocity = V(0, 12, 0); lv.Parent = att
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment; ao.Attachment0 = att
	ao.Responsiveness = 22; ao.MaxTorque = 1e8; ao.CFrame = hrp.CFrame; ao.Parent = att
	local cam = workspace.CurrentCamera
	fl = { char = char, hrp = hrp, hum = hum, att = att, lv = lv, ao = ao, vel = V(0, 18, 0), boost = 0, bank = 0, t0 = os.clock(),
		look = hrp.CFrame.LookVector, fov = cam.FieldOfView, minZoom = player.CameraMinZoomDistance }
	player.CameraMinZoomDistance = math.max(player.CameraMinZoomDistance, 14)
	RunService:BindToRenderStep("XGFlyCam", Enum.RenderPriority.Camera.Value + 2, function()
		local f = fl; if not f then return end
		local c = workspace.CurrentCamera
		local tr = f.tremor or 0
		c.CFrame = c.CFrame * CFrame.new((math.random() - 0.5) * tr, (math.random() - 0.5) * tr, 0) * CFrame.Angles(0, 0, f.camRoll or 0)
	end)
end
local function flyStop()
	if not fl then return end
	local f = fl; fl = nil
	pcall(function() RunService:UnbindFromRenderStep("XGFlyCam") end)
	f.att:Destroy()
	if f.hum.Parent then f.hum.PlatformStand = false; f.hum:ChangeState(Enum.HumanoidStateType.Freefall) end
	workspace.CurrentCamera.FieldOfView = f.fov
	player.CameraMinZoomDistance = f.minZoom
end
local function flyStep(dt)
	local f = fl
	if not f.hrp.Parent then fl = nil; return end
	local cam = workspace.CurrentCamera
	-- 2026-11-21 (user): KEY-DIRECTIONAL flight. W = fast flight along the camera (speed builds); S = fly BACKWARDS
	-- slowly without turning round; A / D = slow strafe that way; Space / LeftCtrl = up / down. The body keeps facing
	-- where the camera looks unless W is held (then it lies along the flight path). Ctrl down onto the ground lands.
	local mv = workspace:GetAttribute("XGTestFly") or (controls and controls:GetMoveVector()) or Vector3.zero
	local fwdIn, sideIn = -mv.Z, mv.X
	local look = cam.CFrame.LookVector
	local flat = look * V(1, 0, 1)
	if flat.Magnitude < 0.1 then flat = f.hrp.CFrame.LookVector * V(1, 0, 1) end
	if flat.Magnitude < 0.1 then flat = V(0, 0, -1) end
	flat = flat.Unit
	local right = flat:Cross(Vector3.yAxis).Unit
	local upIn = (UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0)
	-- 2026-11-22: Ultimate flies 2.5x faster; holding BOOST (Left Shift / the touch button) doubles it to 5x
	local isUlt = f.char:GetAttribute("XGUlt") == true
	f.boostK = (f.boostK or 1) + (((isUlt and BOOST.held) and 2 or 1) - (f.boostK or 1)) * math.min(1, dt * 3)
	local awakeK = isUlt and 2.5 or (f.char:GetAttribute("XGAwake") and 1.35 or 1)
	local fast = fwdIn > 0.2
	local wasBoost = f.boost
	if fast then f.boost = math.min(1, f.boost + dt * 0.7) else f.boost = math.max(0, f.boost - dt * 1.8) end
	if fast and wasBoost < 0.02 then f.punch = 1 end                      -- FOV punch as the jets open up
	local SLOW = 22 * awakeK
	local target
	if fast then
		target = look * (50 + 70 * f.boost) * awakeK * f.boostK * fwdIn + right * sideIn * SLOW * 0.7 + Vector3.yAxis * upIn * 20
	else
		target = flat * fwdIn * SLOW * 0.9 + right * sideIn * SLOW + Vector3.yAxis * upIn * 24
		if target.Magnitude < 0.5 then target = V(0, math.sin(os.clock() * 2.2) * 1.2, 0) end
	end
	if os.clock() > (f.pushUntil or 0) then f.vel = f.vel:Lerp(target, 1 - math.exp(-dt * (fast and 2.6 or 4))) end
	f.lv.VectorVelocity = f.vel
	-- 2026-11-22 (user): TOUCHING THE GROUND ends the flight (back to normal movement). Flying FAST into anything (ground,
	-- wall, a body) = an impact + impact frame: the ground ends the flight, a wall / body bounces you off it.
	if not f.landReq and os.clock() - (f.t0 or 0) > 0.6 then
		local rpc = RaycastParams.new(); rpc.FilterType = Enum.RaycastFilterType.Exclude; rpc.FilterDescendantsInstances = { f.char, fx }
		rpc.RespectCanCollide = true
		local v = f.hrp.AssemblyLinearVelocity
		local sm = math.max(v.Magnitude, f.vel.Magnitude)
		local dir = (v.Magnitude > 1 and v or f.vel)
		local hit = (sm > FLY_FAST and dir.Magnitude > 1 and os.clock() >= (f.nextImpact or 0)) and workspace:Raycast(f.hrp.Position, dir.Unit * (sm * dt * 1.6 + 3.2), rpc) or nil
		if hit then
			f.nextImpact = os.clock() + 0.6                                    -- ramming a wall: one impact per 0.6 s
			local model = hit.Instance:FindFirstAncestorOfClass("Model")
			local hum = model and model:FindFirstChildOfClass("Humanoid")
			local isGround = (not hum) and hit.Normal.Y > 0.55
			remote:FireServer("FlyImpact", { pos = hit.Position, normal = hit.Normal, speed = sm, target = hum and model or nil, ground = isGround })
			pcall(FX.FlyImpact, { char = f.char, pos = hit.Position, normal = hit.Normal, k = math.clamp(sm / 300, 0.3, 2), ground = isGround, target = hum and model or nil })
			if isGround then
				f.landReq = true
				task.delay(1, function() if fl == f and f.char:GetAttribute("XGFlying") then remote:FireServer("Flight") end end)   -- safety: never stay stuck flying
				f.vel = Vector3.zero; f.lv.VectorVelocity = Vector3.zero
				f.hrp.CFrame = CFrame.lookAt(hit.Position + V(0, 3, 0), hit.Position + V(0, 3, 0) + (dir * V(1, 0, 1) + V(0.001, 0, 0)).Unit)
			else
				f.vel = hit.Normal * 28 + V(0, 12, 0); f.pushUntil = os.clock() + 0.3; f.boost = 0
				f.lv.VectorVelocity = f.vel
			end
		elseif workspace:Raycast(f.hrp.Position, V(0, -3.3, 0), rpc) and f.vel.Y <= 2 then
			f.landReq = true; remote:FireServer("Flight")                     -- a soft touch: just land
		end
	end
	-- LAND: holding Ctrl down onto the ground ends the flight (no need to press F)
	if upIn < 0 and not f.landReq then
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { f.char, fx }
		if workspace:Raycast(f.hrp.Position, V(0, -3.6, 0), rp) then f.landReq = true; remote:FireServer("Flight") end
	end
	local sp = f.vel.Magnitude
	local alphaT = fast and math.clamp((sp - 12) / 45, 0, 1) or 0
	f.alpha = (f.alpha or 0) + (alphaT - (f.alpha or 0)) * math.min(1, dt * 5)
	-- upright: face the camera; lean back flying backwards, roll into a strafe
	f.lean = (f.lean or 0) + ((-f.vel:Dot(flat) / SLOW) * 0.35 * (1 - f.alpha) - (f.lean or 0)) * math.min(1, dt * 5)
	f.roll = (f.roll or 0) + ((-f.vel:Dot(right) / SLOW) * 0.38 * (1 - f.alpha) - (f.roll or 0)) * math.min(1, dt * 5)
	local upright = CFrame.lookAt(Vector3.zero, flat) * CFrame.Angles(math.clamp(f.lean, -0.4, 0.4), 0, math.clamp(f.roll, -0.45, 0.45))
	local cf = upright
	if f.alpha > 0.01 and sp > 3 then
		local lk = f.vel.Unit
		local turn = f.look:Cross(lk).Y / math.max(dt, 1e-3)
		f.look = lk
		f.bank = f.bank + (math.clamp(-turn * 0.45, -1.1, 1.1) - f.bank) * math.min(1, dt * 4)
		local down = V(0, -1, 0)
		local front = down - lk * down:Dot(lk)
		if front.Magnitude < 0.05 then local cu = -cam.CFrame.UpVector; front = cu - lk * cu:Dot(lk) end
		front = front.Unit
		local back = -front
		local rgt = lk:Cross(back)
		local prone = CFrame.fromMatrix(Vector3.zero, rgt, lk, back) * CFrame.fromAxisAngle(Vector3.yAxis, f.bank)
		cf = upright:Lerp(prone, f.alpha)
	else
		f.bank = f.bank * (1 - math.min(1, dt * 4))
		if sp > 0.5 then f.look = f.vel.Unit end
	end
	f.ao.CFrame = cf
	-- CAMERA plays a part: FOV widens with speed + punches as the jets open; it rolls a little with the bank / strafe
	-- and trembles at top speed (applied after the camera in XGFlyCam)
	f.punch = math.max(0, (f.punch or 0) - dt * 3)
	cam.FieldOfView = math.min(110, f.fov + 20 * math.clamp((sp - 20) / 100, 0, 1) + 10 * math.clamp((sp - 150) / 450, 0, 1) + 8 * f.punch ^ 2)
	f.camRoll = f.bank * 0.1 * f.alpha + f.roll * 0.12
	f.tremor = math.clamp((sp - 70) / 60, 0, 1) * 0.06 + math.clamp((sp - 230) / 370, 0, 1) * 0.07     -- meteor entry shakes harder
end

-- ===================================================================== input
local function fire(action, arg) remote:FireServer(action, arg) end
-- Phase 4: what the punch keys are combined with (hit-4 branches, air string)
local lastPress = { M1 = -1e9, M2 = -1e9 }
local function comboInput()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return { space = UIS:IsKeyDown(Enum.KeyCode.Space), back = UIS:IsKeyDown(Enum.KeyCode.S),
		air = airAtt ~= nil or (hum ~= nil and hum.FloorMaterial == Enum.Material.Air) }
end
-- v4 Phase 1 PREDICTION: pick the move the server is about to pick (same rules as ABIL.M1 / M2 / Launch and its input
-- buffer) and start its animation NOW on this client. The server still decides hits; a wrong guess is replaced.
local function predStart(name)
	local char = player.Character
	local rec = char and getRec(char)
	if not (rec and A[name]) then return end
	rec.pred = { name = name, t0 = os.clock(), srvT0 = workspace:GetServerTimeNow() - 0.01, stopAcc = 0 }
end
local predict
predict = function(action, a)
	local char = player.Character
	if not char or char:GetAttribute("XGFlying") or char:FindFirstChild(TOOL_NAME) == nil or char:GetAttribute("XGFrozen") then return end
	local P, now = PRED, os.clock()
	if action == "Launch" and now - P.strikeAt < 0.2 then P.busyUntil = 0 end
	if now < P.busyUntil then
		local left = P.busyUntil - now
		if left <= 0.25 and not P.buffered then
			P.buffered = true
			task.delay(left + 0.01, function() P.buffered = false; if os.clock() >= P.busyUntil then predict(action, a) end end)
		end
		return
	end
	local juggling = P.juggleUntil > now
	local air = juggling or a.air
	local name
	if action == "Launch" then
		if air then action = "M2"
		else
			if now - P.launchAt < 2 then return end
			P.launchAt = now; P.m1N, P.m2N = 0, 0; name = "Ascend"
		end
	end
	if action == "M1" then
		local n = (now - P.m1At < Motion.COMBO_RESET) and P.m1N % #Motion.M1_STRING + 1 or 1
		if n == 4 and not juggling and (a.space or a.back) then
			name = a.space and "RisingFist" or "Breaker"; P.m1N, P.m1At = 0, now
		elseif air then
			P.airN = (now - P.airAt < 1.0) and P.airN % #Motion.AIR_STRING + 1 or 1
			P.airAt = now; name = Motion.AIR_STRING[P.airN]
			if P.airN == #Motion.AIR_STRING then P.airN = 0 end
		else
			name = Motion.M1_STRING[n]; P.m1N, P.m1At = n, now
		end
	elseif action == "M2" then
		if air then
			if now - P.slamAt < 1.2 then return end
			P.slamAt = now; P.airN = 0; name = "AirSlam"
		else
			local fp = A.FlamePunch
			local n = (now - P.m2At < Motion.COMBO_RESET) and P.m2N % #Motion.M2_STRING + 1 or 1
			if n == 1 and now - P.m2EndAt < (char:GetAttribute("XGAwake") and fp.cd or fp.cdBase) then return end
			name = Motion.M2_STRING[n]; P.m2N, P.m2At = n, now; P.m1N = 0
			if name == "FlamePunch" then
				P.m2N, P.m2EndAt = 0, now; P.busyUntil = now + 0.6; P.strikeAt = now
				predStart(name); return
			end
		end
	end
	if not name then return end
	P.busyUntil = now + A[name].cd; P.strikeAt = now
	predStart(name)
end
-- base form: only the punches (M1 string + M2 Flame Punch) and B. Awakened adds Z / X / V / F.
local SLOTS = {
	{ "XG_M1", { Enum.UserInputType.MouseButton1 }, { "M1", "Punch" }, { "M1", "Punch" }, pass = true },
	{ "XG_M2", { Enum.UserInputType.MouseButton2 }, { "M2", "Flame" }, { "M2", "Flame" }, pass = true },
	{ "XG_Toggle", { Enum.KeyCode.B }, { "Toggle", "Awaken" }, { "Toggle", "Calm" } },
	{ "XG_Ult", { Enum.KeyCode.N }, nil, { "Ultimate", "Ultimate" } },      -- Dying Will only: Ultimate Dying Will Mode
	-- 2026-11-21 v4: the move keys (Z X C V Q E R T G H Y) come from XGMoves, bound per state below
	{ "XG_F", { Enum.KeyCode.F }, { "Flight", "Fly" }, { "Flight", "Fly" } },
}
local boundAwake = nil
local function unbindAll() for _, b in ipairs(SLOTS) do CAS:UnbindAction(b[1]) end end
local function bindAll(awake)
	unbindAll()
	for i, b in ipairs(SLOTS) do
		local entry = awake and b[4] or b[3]
		if entry then
			local action = entry[1]
			CAS:BindActionAtPriority(b[1], function(_, st)
				if st == Enum.UserInputState.Begin then
					if action == "M1" or action == "M2" then
						-- Phase 4: M1 + M2 within 0.09 s of each other = the Ascension launcher
						local now, other = os.clock(), action == "M1" and "M2" or "M1"
						if now - lastPress[other] <= 0.09 then
							lastPress[other] = -1e9
							airHold(0.7); local ci = comboInput(); predict("Launch", ci); fire("Launch", ci)
							return Enum.ContextActionResult.Pass
						end
						lastPress[action] = now
						-- 2026-11-21 (user): M2 only in SHIFT-LOCK, so holding right-click to turn the camera never punches
						if action == "M2" and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then return Enum.ContextActionResult.Pass end
						airHold(0.7); local ci = comboInput(); predict(action, ci); fire(action, ci)
						return Enum.ContextActionResult.Pass
					end
					fire(action)
				elseif st == Enum.UserInputState.End and entry.release then fire(entry.release) end
				return b.pass and Enum.ContextActionResult.Pass or Enum.ContextActionResult.Sink
			end, action ~= "M1", Enum.ContextActionPriority.High.Value, table.unpack(b[2]))
			if action ~= "M1" then
				CAS:SetTitle(b[1], entry[2])
				CAS:SetPosition(b[1], UDim2.new(1, -95 - ((i - 2) % 3) * 70, 1, -230 - math.floor((i - 2) / 3) * 70))
			end
		end
	end
	boundAwake = awake
end

-- 2026-11-22 BOOST (Ultimate flight only): hold Left Shift (or the touch button). Sinks the key only while it applies,
-- so Shift keeps its normal job (shift-lock) everywhere else.
CAS:BindActionAtPriority("XG_Boost", function(_, st)
	local char = player.Character
	local active = fl ~= nil and char and char:GetAttribute("XGUlt") == true
	if st == Enum.UserInputState.Begin then
		if not active then return Enum.ContextActionResult.Pass end
		BOOST.held = true; fire("Boost", true)
		return Enum.ContextActionResult.Sink
	elseif st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then
		if BOOST.held then BOOST.held = false; fire("Boost", false); return Enum.ContextActionResult.Sink end
	end
	return Enum.ContextActionResult.Pass
end, true, Enum.ContextActionPriority.High.Value + 1, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
CAS:SetTitle("XG_Boost", "Boost")
CAS:SetPosition("XG_Boost", UDim2.new(1, -165, 1, -300))
RunService.Heartbeat:Connect(function()             -- drop the boost when flight or Ultimate ends
	if BOOST.held then
		local char = player.Character
		if not (fl and char and char:GetAttribute("XGUlt") == true) then BOOST.held = false; fire("Boost", false) end
	end
end)
-- v4 moves (2026-11-21): every key of the current state, HOLD to charge / release to fire ("MB:id" / "MR:id")
local MOVEDEFS = require(ROOT:WaitForChild("XGMoves"))
local boundMoves, boundMode = {}, nil
local function unbindMoves() for _, n in ipairs(boundMoves) do CAS:UnbindAction(n) end; boundMoves = {}; boundMode = nil end
local function sendAim()
	local ta = workspace:GetAttribute("XGTestAim")            -- dev hook: fixed aim point for tests
	if typeof(ta) == "Vector3" then remote:FireServer("AIM", ta); return end
	local mouse = player:GetMouse()
	if mouse and mouse.Hit then remote:FireServer("AIM", mouse.Hit.Position) end
end
local function bindMoves(mode)
	unbindMoves()
	for _, d in ipairs(MOVEDEFS.LIST[mode] or {}) do
		local n = "XGMV_" .. d.id
		CAS:BindActionAtPriority(n, function(_, st)
			if st == Enum.UserInputState.Begin then
				sendAim()
				airHold(d.charge and (d.charge[2] + 0.6) or 1.1)
				local arg
				if d.id == "SkyStep" then
					local char = player.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
					local md = hum and hum.MoveDirection or Vector3.zero
					if char and char:GetAttribute("XGFlying") then
						local cam = workspace.CurrentCamera
						local k = (UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0)
						md = md + V(0, k, 0)
						if md.Magnitude < 0.1 then md = cam.CFrame.LookVector end
					end
					arg = md.Magnitude > 0.1 and md.Unit or nil
				end
				remote:FireServer("MB:" .. d.id, arg)
			elseif st == Enum.UserInputState.End then
				sendAim()
				airHold(0.9)
				remote:FireServer("MR:" .. d.id)
			end
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode[d.key])
		table.insert(boundMoves, n)
	end
	boundMode = mode
end
local aimT = 0
RunService.Heartbeat:Connect(function(dt)
	local char = player.Character
	local eq = char and char:FindFirstChild(TOOL_NAME) ~= nil
	local awake = eq and char:GetAttribute("XGAwake") == true
	if eq and boundAwake ~= awake then bindAll(awake)
	elseif not eq and boundAwake ~= nil then unbindAll(); boundAwake = nil end
	local mode = eq and (char:GetAttribute("XGUlt") and "udw" or (awake and "dw" or "base")) or nil
	if mode ~= boundMode then if mode then bindMoves(mode) else unbindMoves() end end
	if eq and char:GetAttribute("XGBeam") and os.clock() > aimT then aimT = os.clock() + 0.08; sendAim() end
	-- the body turns to face the aim while a beam is up (on foot; flight has its own facing)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local ad = char and char:GetAttribute("XGAimDir")
	if eq and hum and hrp and char:GetAttribute("XGBeam") and typeof(ad) == "Vector3" and not char:GetAttribute("XGFlying") then
		local flat = ad * V(1, 0, 1)
		if flat.Magnitude > 0.1 then
			if hum.AutoRotate then hum.AutoRotate = false; char:SetAttribute("XGBeamRot", true) end
			local want = CFrame.lookAt(hrp.Position, hrp.Position + flat)
			hrp.CFrame = hrp.CFrame:Lerp(want, 1 - math.exp(-dt * 14))
		end
	elseif hum and char:GetAttribute("XGBeamRot") then hum.AutoRotate = true; char:SetAttribute("XGBeamRot", nil) end
	local flying = eq and char:GetAttribute("XGFlying") == true
	if flying and not fl then flyStart() elseif not flying and fl then flyStop() end
	if fl then flyStep(dt) end
end)

-- 2026-11-21 (user): the gloves' fire is REAL 3D (ReplicatedStorage.EmberGauntlets.Fire3D, Blender flame meshes):
-- small on the hands, big on the head. The server's XGFlames attachments say where; their flat flipbook layers are
-- switched off here (sparks/embers kept). Hidden while flying (the jets take over).
local fire3d = {}
-- 2026-11-21 (user): the 3D fire did not fit the gloves -> each hand gets FIRE BEAMS WRAPPED round it: three spiral
-- ribbons of fire (textured beams, curved round the glove) turning from the forearm to the knuckles.
local function wrapFire(char, side)
	local la = char:FindFirstChild((side == "L" and "Left" or "Right") .. "LowerArm")
	local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
	if not (la and hand) then return nil end
	local h = attachAt(CFrame.new())
	local o = { h = h, ribbons = {}, t0 = os.clock() + math.random() * 3, vis = true }
	-- 2026-11-21 (user): the ribbon beams are replaced by PHOENIX FEATHERS (fire style #12): six tapered flame feathers
	-- rooted round the glove, sweeping UP THE ARM and curling round it, slowly turning and beating, flame flowing upward.
	for k = 1, 4 do      -- v6 Tsuna: 4 wrap-flames round the back of the hand + wrist (were 6 feathers up the whole forearm)
		local a0 = Instance.new("Attachment"); a0.Parent = h
		local a1 = Instance.new("Attachment"); a1.Parent = h
		local b = Instance.new("Beam")
		b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 14
		b.Texture = TEX.fire; b.TextureMode = Enum.TextureMode.Stretch; b.TextureSpeed = 1.4
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2.4; b.ZOffset = 0.3
		b.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 220)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 190, 80)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 30)) })
		b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.75, 0.12), NumberSequenceKeypoint.new(1, 1) })
		b.Width0, b.Width1 = 0.12, 0.5                        -- narrow quill at the glove, broad vane toward the tip
		b.Parent = h
		table.insert(o.ribbons, { b = b, a0 = a0, a1 = a1, ph = k * math.pi / 2 })
	end
	-- 2026-11-21 (user): the 3D Shell fire (Dying Will) / Sky Flame (Ultimate) burns UP THE ARM from the knuckles toward the
	-- elbow, so the glove itself looks on fire (VFX only - the model is untouched), plus sparks flying off the glove.
	local function armDir()
		local elbow = la.Position + la.CFrame.UpVector * la.Size.Y * 0.5
		local tip = hand.Position - hand.CFrame.UpVector * hand.Size.Y * 0.6
		local d = elbow - tip
		if d.Magnitude < 0.05 then return Vector3.yAxis end
		return (d.Unit + Vector3.new(0, 0.35, 0)).Unit                       -- a little world-up lean: fire rises
	end
	o.armDir = armDir
	-- wide enough to WRAP the Awakened cuff (1.3 studs; a narrower flame hides inside it) and long enough to pass the cuff
	-- 2026-11-22 rework: sized for the ERODING fire (the old 2.5-stud x 2.0-wide mesh-fire size made white-hot blobs that
	-- swallowed the forearm): a fist-and-cuff fire, and a lower brightness so the overlaps stay orange-gold, never white
	o.fire = Fire3D.new(hand, 1.1, function()
		-- v6 Tsuna: rooted on the BACK of the hand (opposite the palm), toward the wrist - the flame wraps hand + wrist
		local _, n = palmFrame(char, side)
		local back = n and -n * 0.28 or Vector3.zero
		return hand.Position + back + hand.CFrame.UpVector * hand.Size.Y * 0.15
	end, 1.3, armDir)
	o.fire.lightK = 0.25; o.fire:SetHeight(o.fire.h)                   -- its light must not blow the body out to white
	o.fire:SetBrightnessK(0.62)
	o.sparkPart = attachAt(CFrame.new())
	local sa = Instance.new("Attachment"); sa.Parent = o.sparkPart
	local sp = Instance.new("ParticleEmitter")
	sp.Texture = "rbxassetid://82895092147127"; sp.Orientation = Enum.ParticleOrientation.VelocityParallel; sp.Rotation = NumberRange.new(90)
	sp.EmissionDirection = Enum.NormalId.Top; sp.SpreadAngle = Vector2.new(55, 55); sp.Speed = NumberRange.new(4, 10); sp.Drag = 2.5
	sp.Acceleration = Vector3.new(0, 5, 0); sp.Lifetime = NumberRange.new(0.25, 0.6); sp.LightEmission = 1; sp.LightInfluence = 0; sp.Brightness = 3
	sp.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0) })
	sp.Color = ColorSequence.new(Color3.fromRGB(255, 230, 140), Color3.fromRGB(255, 130, 35)); sp.Rate = 18; sp.Parent = sa
	o.sparks = sp
	-- v6 Tsuna (user image 2: "long flame wisps stream along the arm and trail off behind"): thin eroding flame wisps
	-- born in a box along the forearm (a Part carrier, so the Box shape works), drawn along their velocity and squashed
	-- thin, NOT locked: when the arm moves they are left behind and stream off it. Never a Trail.
	local wp = attachAt(CFrame.new()); wp.Size = Vector3.new(0.45, 1, 0.45)
	local wi = Instance.new("ParticleEmitter")
	wi.Texture = "rbxassetid://72139173259332"; wi.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4; wi.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	wi.Orientation = Enum.ParticleOrientation.VelocityParallel; wi.Squash = NumberSequence.new(1.4)
	wi.Shape = Enum.ParticleEmitterShape.Box; wi.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	wi.EmissionDirection = Enum.NormalId.Top; wi.SpreadAngle = Vector2.new(12, 12); wi.Speed = NumberRange.new(1.5, 3.5); wi.Drag = 1.5
	wi.Acceleration = Vector3.new(0, 3, 0); wi.Lifetime = NumberRange.new(0.35, 0.6); wi.LightEmission = 1; wi.LightInfluence = 0; wi.Brightness = 1.5
	wi.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(0.3, 0.32), NumberSequenceKeypoint.new(1, 0.12) })
	wi.Rotation = NumberRange.new(-8, 8); wi.Rate = 24; wi.Color = ColorSequence.new(Color3.new(1, 1, 1)); wi.Parent = wp
	o.wispPart, o.wisps = wp, wi
	function o:step()
		if not (la.Parent and hand.Parent) then return end
		local d = armDir()
		local r = d:Cross(Vector3.zAxis); if r.Magnitude < 0.1 then r = d:Cross(Vector3.xAxis) end
		self.sparkPart.CFrame = CFrame.fromMatrix(hand.Position, r.Unit, d)
		do  -- the wisp box lies along the forearm (+Y toward the elbow), so wisps are born up the arm and flow off it
			local elbow = la.Position + la.CFrame.UpVector * la.Size.Y * 0.5
			local wr = hand.Position + hand.CFrame.UpVector * hand.Size.Y * 0.4
			local ax2 = elbow - wr
			if ax2.Magnitude > 0.05 then
				local y = ax2.Unit
				local x = y:Cross(Vector3.zAxis); if x.Magnitude < 0.1 then x = y:Cross(Vector3.xAxis) end
				self.wispPart.Size = Vector3.new(1.35, ax2.Magnitude, 1.35)       -- outside the Awakened cuff
				self.wispPart.CFrame = CFrame.fromMatrix((elbow + wr) / 2, x.Unit, y)
			end
		end
		local top = la.Position - la.CFrame.UpVector * la.Size.Y * 0.1
		local tip = hand.Position - hand.CFrame.UpVector * hand.Size.Y * 0.75
		local ax = tip - top; if ax.Magnitude < 0.05 then return end
		ax = ax.Unit
		local u = ax:Cross(Vector3.yAxis); if u.Magnitude < 0.1 then u = ax:Cross(Vector3.xAxis) end; u = u.Unit
		local v = ax:Cross(u)
		local t = os.clock() - self.t0
		local armL = la.Size.Y * 1.15
		for _, r in ipairs(self.ribbons) do                       -- phoenix feathers flowing up the arm
			local a = r.ph + t * 0.7                                -- the fan slowly turns round the arm
			local rad = u * math.cos(a) + v * math.sin(a)
			local tan = v * math.cos(a) - u * math.sin(a)
			local beat = math.sin(t * 3.2 + r.ph * 1.7)
			local base = hand.Position + rad * 0.5                  -- v6 Tsuna: rooted round the BACK of the hand / wrist
			local L = armL * (0.6 + 0.08 * beat)                    -- wraps the wrist, not the whole forearm
			local p1 = base - ax * L + rad * (0.16 + 0.08 * beat) + tan * 0.5    -- up the arm, hugging it, wrapping round it
			r.a0.WorldCFrame = CFrame.fromMatrix(base, tan, -ax)
			r.a1.WorldCFrame = CFrame.fromMatrix(p1, tan, -ax)
			r.b.CurveSize0 = 0.45; r.b.CurveSize1 = -0.25
		end
	end
	function o:SetVisible(v2)
		if self.vis == v2 then return end
		self.vis = v2
		for _, r in ipairs(self.ribbons) do r.b.Enabled = v2 end
		self.fire:SetVisible(v2); self.sparks.Enabled = v2; self.wisps.Enabled = v2
	end
	-- Ultimate = Sky Flame: blue-white fire, blue ribbons, twice the sparks
	function o:SetPalette(pal)
		self.fire:SetPalette(pal)
		local col = pal and ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(240, 250, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 200, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 120, 255)) })
			or ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 220)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 190, 80)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 30)) })
		for _, r in ipairs(self.ribbons) do r.b.Color = col; r.b.Texture = pal and TEX.streaks or TEX.fire end   -- the fire strip has gold baked in: white streak texture (feather barbs) tints blue in Ultimate
		self.sparks.Rate = pal and 40 or 18
		self.wisps.Texture = pal and "rbxassetid://85414853497820" or "rbxassetid://72139173259332"     -- grey flipbook tinted blue in Ultimate
		self.wisps.Color = pal and ColorSequence.new(pal.core, pal.outer) or ColorSequence.new(Color3.new(1, 1, 1))
		self.sparks.Color = pal and ColorSequence.new(Color3.fromRGB(235, 248, 255), Color3.fromRGB(90, 170, 255)) or ColorSequence.new(Color3.fromRGB(255, 230, 140), Color3.fromRGB(255, 130, 35))
	end
	function o:Destroy() self.fire:Destroy(); self.sparkPart:Destroy(); self.h:Destroy(); self.wisps.Enabled = false; task.delay(0.8, function() self.wispPart:Destroy() end) end
	return o
end
local FLAT = { Flames = true, Outer = true, Glow = true, Core = true, Crescent = true, Wisps = true }
local HAND_H, HEAD_H = 1.5, 1.05         -- head fire halved 2026-11-21 (user: "way too disproportionate"); crown ~half a head tall (Tsuna study)
local nextScan = 0
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now >= nextScan then
		nextScan = now + 0.25
		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			if char then
				for _, a in ipairs(char:GetDescendants()) do
					if a.Name == "XGFlames" and a:IsA("Attachment") and not fire3d[a] then
						local head = a.Parent and a.Parent.Name == "Head"
						local sideW = a.Parent and a.Parent:GetAttribute("XGSide")
						if not head and sideW then
							local w = wrapFire(char, sideW)
							if w then fire3d[a] = w end
							for _, e in ipairs(a:GetChildren()) do if e:IsA("ParticleEmitter") and FLAT[e.Name] then e.Enabled = false end end
							continue
						end
						local side = a.Parent and a.Parent:GetAttribute("XGSide")
						local getBase = (not head and side) and function()
							-- the flame wraps the FIST: centred on the hand, nudged away from the body (palm normals point into the hips)
							-- (the awakened glove is wider than a flame, so the hand fire is wide and starts under the FIST)
							local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
							if not hand then return nil end
							return hand.Position - Vector3.new(0, 0.55, 0)
						end or nil
						local getDir = nil
						if head then
							local hp = a.Parent
							local hairUp, nextHair = 0, 0
							getBase = function()
								if not a.Parent then return nil end
								if os.clock() > nextHair then
									nextHair = os.clock() + 2
									local top
									for _, acc in ipairs(char:GetChildren()) do
										if acc:IsA("Accessory") and (acc.AccessoryType == Enum.AccessoryType.Hair or acc.AccessoryType == Enum.AccessoryType.Hat) then
											local hd = acc:FindFirstChild("Handle")
											if hd and (hd.Position - hp.Position).Magnitude < 3 then
												local t = hd.Position.Y + hd.Size.Y * 0.5
												if not top or t > top then top = t end
											end
										end
									end
									hairUp = top and math.clamp((top - (hp.Position.Y + hp.Size.Y * 0.5)) * 0.6, 0, 1.2) or 0
								end
								return a.WorldPosition + hp.CFrame.UpVector * hairUp + hp.CFrame.LookVector * (0.1 + hairUp * 0.25)
							end
							local hrp0 = char:FindFirstChild("HumanoidRootPart")
							getDir = function()
								-- 2026-11-22 Tsuna study: the crown leans back with the hair, and sweeps back against the motion
								local d = hp.CFrame.UpVector - hp.CFrame.LookVector * 0.28
								if hrp0 then
									local v = hrp0.AssemblyLinearVelocity
									local s = v.Magnitude
									if s > 4 then d = d - v.Unit * math.min(1.6, s / 40) end
								end
								return d
							end
						end
						fire3d[a] = Fire3D.new(a, head and HEAD_H or HAND_H, getBase, head and 1.15 or 1.9, getDir)
						fire3d[a].lightK = 0.4; fire3d[a]:SetHeight(fire3d[a].h)
						if head and fire3d[a].SetStyle then fire3d[a]:SetStyle("crown") end   -- 2026-11-22 Tsuna study: the CROWN (was one tongue)
						for _, e in ipairs(a:GetChildren()) do if e:IsA("ParticleEmitter") and FLAT[e.Name] then e.Enabled = false end end
					end
				end
			end
		end
	end
	for a, f in pairs(fire3d) do
		if not a.Parent then f:Destroy(); fire3d[a] = nil
		else
			local char = a:FindFirstAncestorOfClass("Model")
			f:SetVisible(true)          -- 2026-11-22 (user): the awakened / Ultimate fire stays ON while flying
			-- Ultimate Dying Will: the head flame burns deeper, purer and bigger
			local ult = char and char:GetAttribute("XGUlt") == true or false
			if f.SetPalette and f.ultOn ~= ult then
				f.ultOn = ult
				f:SetPalette(ult and ULT_FIRE or nil)
				if a.Parent and a.Parent.Name == "Head" then f:SetHeight(ult and HEAD_H * 1.45 or HEAD_H) end
			end
		end
	end
end)
RunService.RenderStepped:Connect(function() for _, f in pairs(fire3d) do if f.step then f:step() end end end)

-- dev hooks (Play only): workspace attribute XGTest = "<Action>|<anything unique>" fires that action once;
-- XGTestFly = Vector3 move vector (camera space, (0,0,-1) = forward) overrides the flight input
workspace:GetAttributeChangedSignal("XGTest"):Connect(function()
	local v = workspace:GetAttribute("XGTest")
	if typeof(v) == "string" then fire((v:split("|"))[1]) end
end)
