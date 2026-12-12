-- GravewroughtClient: wing (breathing, sweep and flutter with speed, a beat when you jump), the few wisps,
-- and the black aura round the blade.
-- Wing bone axes: Y along the bone, Z = the wing's normal, so X = flap out of the wing plane, Z = fold in it.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local KIT = RS:WaitForChild("Gravewrought")
local D = require(KIT:WaitForChild("GraveData"))
local player = game:GetService("Players").LocalPlayer
local FAR = 170
local summonSword, body
local SETS = {}
local rad = math.rad
local function smooth(a, b, x)
	x = math.clamp((x - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
local function bonesOf(part)
	local t = {}
	for _, b in part:GetDescendants() do
		if b:IsA("Bone") then t[b.Name] = b end
	end
	return t
end
local function setup(m)
	local char = m.Parent
	if SETS[m] or not (char and char:IsDescendantOf(workspace)) then return end
	for n in D.PIECES do
		if not m:WaitForChild(n, 5) then return end
	end
	if not m:WaitForChild("Sword", 5) then return end
	task.wait(0.05)
	local set = { char = char, at = m:GetAttribute("OnAt") or 0, v = 0, beat = 0, t = 0, joints = {}, wisps = {} }
	set.wings = { bonesOf(m.WingBones), bonesOf(m.WingSkin), bonesOf(m.WispWing) }
	for _, n in { "WispWing" } do -- every wisp is a chain of four bones; bind = its rest rotation inside the part
		local part = m[n]
		local function bind(b)
			local r = b.CFrame.Rotation
			local p = b.Parent
			while p ~= part do
				r = p.CFrame.Rotation * r
				p = p.Parent
			end
			return r
		end
		local list = {}
		for name, b in bonesOf(part) do
			local i, q = name:match("^K(%d+)_(%d)$")
			if i then
				list[i] = list[i] or { phase = tonumber(i) * 1.7, bones = {} }
				local r = bind(b)
				list[i].bones[tonumber(q)] = { b = b, inv = r:Inverse(), y = r.YVector, len = if q == "1" then 0 else b.CFrame.Position.Magnitude }
			end
		end
		table.insert(set.wisps, { part = part, list = list })
	end
	set.sword = m.Sword:FindFirstChildOfClass("SurfaceAppearance")
	set.aura = m:FindFirstChild("Aura")
	set.auraSize = set.aura and set.aura.Size
	set.length = D.swordLength(m)
	set.blade = {}
	for _, n in D.BLADE do -- SWORD: the client moves these itself while the tome summons the sword (model and grip: see GraveData)
		local p = m:FindFirstChild(n)
		local w = p and p:FindFirstChildOfClass("Weld")
		if w then
			set.blade[n] = { p = p, w = w, rel = D.bladeRel(n, m), size = p.Size, home = w.C0, hand = w.Part0 }
		end
	end
	set.core = m:FindFirstChild("AuraCore") and m.AuraCore:FindFirstChildOfClass("ParticleEmitter")
	set.light = m.Sword:FindFirstChildOfClass("PointLight")
	set.arm = { m.Upper, m.Fore, m.Hand, m.WingBones, m.WingSkin, m.WispWing }
	set.done = {}
	SETS[m] = set
end
CS:GetInstanceAddedSignal("Gravewrought"):Connect(function(m) task.spawn(setup, m) end)
CS:GetInstanceRemovedSignal("Gravewrought"):Connect(function(m) SETS[m] = nil end)
for _, m in CS:GetTagged("Gravewrought") do task.spawn(setup, m) end

local function joint(set, name)
	local j = set.joints[name]
	if j and j.obj.Parent then return j end
	local obj = set.char:FindFirstChild(name, true)
	if not (obj and (obj:IsA("Motor6D") or obj:IsA("AnimationConstraint"))) then return nil end
	local fr = if obj:IsA("Motor6D") then obj.C0.Rotation else obj.Attachment0.CFrame.Rotation
	j = { obj = obj, fr = fr, inv = fr:Inverse() }
	set.joints[name] = j
	return j
end
local function hold(set, name, rot, w) -- blends the joint towards a fixed pose, so the run swing does not throw the sword about
	local j = joint(set, name)
	if not j then return end
	local cur = j.obj.Transform
	if j.wrote and cur == j.wrote then cur = j.base end
	j.base = cur
	j.obj.Transform = cur:Lerp(j.inv * rot * j.fr, w)
	j.wrote = j.obj.Transform
end

-- ===================================================================== summoning: where the tome and the sword are at time T
local SOUND = { out = { 9113819190, 0.07, 0.9, 0.9 }, open = { 9113819689, 0.04, 1.1, 0.8 }, rise = { 87894569924328, 0, 0.5, 0.8 }, grab = { 9119074309, 0.11, 0.5, 0.8 }, swing = { 132239386768492, 0.04, 0.6, 0.75 }, hit = { 82235785832022, 0, 0.5, 0.75 } }
local CUES = { { 0.45, "out" }, { 1.1, "open" }, { 1.7, "rise" }, { 2.95, "grab" }, { 3.2, "swing" }, { 3.38, "hit" } }
local function cues(set, root, T)
	for i, c in CUES do
		if T >= c[1] and T < c[1] + 0.4 and not set.done[i] then
			set.done[i] = true
			local b = SOUND[c[2]]
			local s = Instance.new("Sound")
			s.SoundId, s.TimePosition, s.Volume, s.PlaybackSpeed, s.RollOffMaxDistance = "rbxassetid://" .. b[1], b[2], b[3], b[4], 120
			s.Parent = root
			s:Play()
			game:GetService("Debris"):AddItem(s, 3)
			if c[2] == "hit" then
				if set.core then set.core:Emit(16) end
				if set.char == player.Character then set.kick = 1 end
			end
		end
	end
end
local FRONT = CFrame.new(-0.35, -0.7, -3.3) * CFrame.Angles(rad(66), 0, 0) -- lying open in front, pages up
local function flat(root) return CFrame.new(root.Position) * CFrame.Angles(0, select(2, root.CFrame:ToOrientation()), 0) end
local function tomeFrame(char, root, torso, T)
	local hip = torso.CFrame * D.hip(torso)
	if T <= 0.45 or T >= 4 then return hip end
	local hand = char:FindFirstChild("RightHand")
	local inHand = if hand then CFrame.new((hand.CFrame * CFrame.new(0, -0.45, 0)).Position) * hip.Rotation else hip
	local f = flat(root) * FRONT * CFrame.new(0, 0, -0.07 * math.sin(T * 3.2))
	if T < 0.95 then return hip:Lerp(inHand, smooth(0.45, 0.6, T)) end
	if T < 1.5 then
		local x = smooth(0.95, 1.5, T)
		local c = inHand:Lerp(f, x)
		return CFrame.new(c.Position + Vector3.yAxis * 1.1 * math.sin(x * math.pi)) * c.Rotation * CFrame.Angles(0, 0, rad(360) * x)
	end
	if T < 3.4 then return f end
	local x = smooth(3.4, 4, T)
	local c = f:Lerp(hip, x)
	return CFrame.new(c.Position + (Vector3.yAxis * 0.8 + flat(root).RightVector * 1.6) * math.sin(x * math.pi)) * c.Rotation
end
-- =====  SWORD IN THE ANIMATION  =====  the sword rises out of the book and tips into the hand. It only uses the Sword's Grip
-- and Length, so a new model needs no change here (timings: RISE_FROM, RISE_TO, REACH_FROM, GRAB in GraveData).
summonSword = function(set, root, T)
	local hand = set.char:FindFirstChild("LeftHand")
	if not hand then return end
	local inHand = hand.CFrame * D.GRIP
	local s, grown
	if T < D.GRAB then
		grown = math.max(0.004, smooth(D.RISE_FROM, D.RISE_TO, T))
		local book = flat(root) * CFrame.new(FRONT.Position)
		local up = book.Position + Vector3.yAxis * (set.length * grown + 0.05 + 0.12 * math.sin(T * 5) * smooth(2.4, 2.6, T))
		local rise = CFrame.lookAlong(up, -Vector3.yAxis, flat(root).LookVector) * CFrame.Angles(0, 0, rad(200) * (1 - smooth(D.RISE_FROM, D.RISE_TO + 0.1, T)))
		local x = smooth(D.REACH_FROM, D.GRAB, T)
		s = rise:Lerp(inHand, x)
	else
		s, grown = inHand, 1
	end
	for _, e in set.blade do
		if e.w then
			e.p.Size = e.size * grown
			if T < D.GRAB then
				e.w.Part0 = root
				e.w.C0 = root.CFrame:Inverse() * s * (CFrame.new(e.rel.Position * grown) * e.rel.Rotation)
			elseif e.w.Part0 ~= e.hand then
				e.w.Part0, e.w.C0 = e.hand, e.home
			end
		end
	end
	set.blade.Sword.p.Transparency = if T < D.RISE_FROM then 1 else 0
	if set.light then set.light.Enabled = T > D.RISE_FROM + 0.05 end
end
-- the tome itself: hangs shut in the holster, flies out, opens, its pages turn, shuts again
local TOMES = {}
local function setupTome(m)
	local p = m:WaitForChild("Tome", 5)
	local torso = m.Parent and m.Parent:FindFirstChild("LowerTorso")
	if not (p and torso) or TOMES[m] then return end
	task.wait(0.1)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Parent = Color3.fromRGB(255, 12, 12), 12, 0, p
	local flames
	local tpl = KIT.Set.AuraCore:FindFirstChildOfClass("ParticleEmitter")
	if tpl then
		flames = tpl:Clone()
		flames.Enabled, flames.Rate, flames.Parent = false, 26, p
	end
	TOMES[m] = { p = p, torso = torso, char = m.Parent, b = bonesOf(p), w = p:FindFirstChildOfClass("Weld"), sa = p:FindFirstChildOfClass("SurfaceAppearance"), light = light, flames = flames }
end
CS:GetInstanceAddedSignal("GraveTome"):Connect(function(m) task.spawn(setupTome, m) end)
CS:GetInstanceRemovedSignal("GraveTome"):Connect(function(m) TOMES[m] = nil end)
for _, m in CS:GetTagged("GraveTome") do task.spawn(setupTome, m) end
local function tome(e, T, root)
	local open = if T then smooth(1.1, 1.5, T) * (1 - smooth(3.05, 3.35, T)) else 0
	e.b.T_CoverR.Transform = CFrame.Angles(0, 0, rad(90 * (1 - open)))
	e.b.T_CoverL.Transform = CFrame.Angles(0, 0, rad(-90 * (1 - open)))
	for i = 1, 5 do
		local a = 0
		if open > 0.01 and T then -- every leaf turns over again and again, one after another, faster as the sword comes
			local ph = (T - 1.3) * 1.35 - i * 0.17
			local turn = ph - math.floor(ph)
			a = if ph < 0 then -80 + i * 2 else -80 + 160 * smooth(0, 0.55, turn)
			if turn > 0.8 and ph >= 0 then a = 80 - 160 * smooth(0.8, 1, turn) end
		end
		for q = 1, 3 do
			local bend = (if q == 1 then 0.75 else 0.14) * a + (if q > 1 and open > 0.01 and T then 9 * math.sin(T * 11 - i - q) else 0)
			e.b["T_P" .. i .. "_" .. q].Transform = CFrame.Angles(0, 0, rad(bend * open))
		end
	end
	local glow = if T then smooth(0.8, 1.4, T) * (1 - smooth(3.3, 3.9, T)) else 0
	e.sa.EmissiveStrength = 0.5 + glow * (2.6 + 0.8 * math.sin((T or 0) * 12))
	e.light.Brightness = 4.5 * glow
	if e.flames then e.flames.Enabled = glow > 0.3 end
	if e.w then
		if T and T > 0.45 and T < 4 then
			e.w.Part0 = root
			e.w.C0 = root.CFrame:Inverse() * tomeFrame(e.char, root, e.torso, T) * D.TOME
		elseif e.w.Part0 ~= e.torso then
			e.w.Part0, e.w.C0 = e.torso, D.hip(e.torso) * D.TOME
		end
	end
end

-- ===================================================================== body: reach, throw, command, grab, wind up, swing, fighting pose
local ZERO = { Rp = 0, Ry = 0, Rt = 0, Re = 6, Lp = 4, Ly = -12, Lt = 0, Le = 6, wy = 0, wp = 0, st = 0 }
local function K(t, ease, o)
	local key = { t = t, ease = ease }
	for n, x in ZERO do key[n] = if o and o[n] then o[n] else x end
	return key
end
local KEYS = {
	K(0), K(0.42, "s", { Rp = -34, Ry = -6, Re = 52, wy = -20, wp = -4 }), K(0.6, "s", { Rp = -30, Ry = -8, Re = 58, wy = -22, wp = -4 }),
	K(0.95, "o", { Rp = 98, Ry = 4, Re = 8, wy = 18, wp = -4 }), K(1.5, "s", { Rp = 66, Ry = 10, Rt = 20, Re = 36, wy = 8, Lp = 10 }),
	K(2.45, "s", { Rp = 58, Ry = 14, Rt = 20, Re = 46, wy = 4, Lp = 46, Ly = 0, Le = 22 }), K(2.8, "s", { Lp = 94, Ly = -2, Le = 6, Rp = 12, Ry = -8, Re = 50, wy = -14 }),
	K(2.97, "h", { Lp = 94, Ly = -2, Le = 8, Rp = 12, Ry = -8, Re = 50, wy = -14 }),
	K(3.2, "o", { Lp = 146, Ly = -26, Lt = 20, Le = 66, Rp = 40, Ry = 16, Re = 74, wy = 34, wp = 10, st = 0.4 }),
	K(3.36, "n", { Lp = 26, Ly = 34, Lt = 60, Le = 2, Rp = -24, Ry = -18, Re = 30, wy = -38, wp = -24, st = 0.8 }),
	K(3.72, "h", { Lp = 22, Ly = 36, Lt = 60, Le = 4, Rp = -24, Ry = -18, Re = 32, wy = -36, wp = -22, st = 0.8 }),
	K(4.15, "s", { Lp = 40, Ly = 4, Lt = 10, Le = 40, Rp = 40, Ry = 26, Rt = 10, Re = 78, wy = 24, wp = -8, st = 1 }),
}
local EASE = { s = function(x) return x * x * (3 - 2 * x) end, o = function(x) return 1 - (1 - x) ^ 2 end, n = function(x) return x ^ 1.6 end, h = function(x) return x end }
local function sample(T)
	if T >= KEYS[#KEYS].t then return KEYS[#KEYS] end
	for i = 2, #KEYS do
		local a, b = KEYS[i - 1], KEYS[i]
		if T <= b.t then
			local x = (EASE[b.ease] or EASE.s)(math.clamp((T - a.t) / (b.t - a.t), 0, 1))
			local o = {}
			for n in ZERO do o[n] = a[n] + (b[n] - a[n]) * x end
			return o
		end
	end
	return KEYS[#KEYS]
end
local function addTo(set, name, rot, pos)
	local j = joint(set, name)
	if not j then return end
	local cur = j.obj.Transform
	if j.wrote and cur == j.wrote then cur = j.base end
	j.base = cur
	local n = (j.inv * rot * j.fr) * cur
	j.obj.Transform = if pos then CFrame.new(j.inv * pos) * n else n
	j.wrote = j.obj.Transform
end
body = function(set, root, hum, dt, T, v, breathe)
	local q = sample(T)
	local summon = T < D.SUMMON
	local moving = if summon then 0 else math.max(v, if hum.FloorMaterial == Enum.Material.Air then 0.8 else 0)
	local start = smooth(0, 0.2, T)
	local function arm(side, w)
		local s = if side == "R" then 1 else -1
		local full = if side == "R" then "Right" else "Left"
		local rot = CFrame.Angles(0, rad(q[side .. "y"] * s - q.wy * (1 - moving)), 0) * CFrame.Angles(rad(q[side .. "p"] + 1.5 * breathe), 0, 0) * CFrame.Angles(0, rad(q[side .. "t"] * s), 0)
		hold(set, full .. "Shoulder", rot, w)
		hold(set, full .. "Elbow", CFrame.Angles(rad(q[side .. "e"]), 0, 0), w)
	end
	if moving > 0.02 then -- running: the sword arm stays low and steady, the rest follows the normal animation
		local m = moving
		q = table.clone(q)
		q.Lp, q.Ly, q.Le, q.Lt = q.Lp + (2 - q.Lp) * m, q.Ly + (-10 - q.Ly) * m, q.Le + (10 - q.Le) * m, q.Lt * (1 - m)
	end
	arm("L", 0.9 * start)
	arm("R", (if summon then 1 else 0.85 * (1 - moving)) * start)
	local w = (1 - moving) * start
	if w > 0.01 then
		addTo(set, "Waist", CFrame.Angles(0, rad(q.wy * w), 0) * CFrame.Angles(rad(q.wp * w), 0, 0))
		addTo(set, "Neck", CFrame.Angles(0, rad(-q.wy * 0.75 * w), 0))
		local st = q.st * w
		if st > 0.01 then -- fighting stance: left foot forward, knees bent, hips down
			addTo(set, "LeftHip", CFrame.Angles(rad(30 * st), 0, rad(-5 * st)))
			addTo(set, "LeftKnee", CFrame.Angles(rad(-40 * st), 0, 0))
			addTo(set, "RightHip", CFrame.Angles(rad(-14 * st), 0, rad(7 * st)))
			addTo(set, "RightKnee", CFrame.Angles(rad(-26 * st), 0, 0))
			addTo(set, "Root", CFrame.identity, Vector3.new(0, -0.2 * st, 0))
		end
	end
	if set.kick and set.kick > 0 then -- one small camera kick when the swing lands
		set.kick = math.max(0, set.kick - dt * 6)
		local c = workspace.CurrentCamera
		c.CFrame *= CFrame.new(0.05 * set.kick * math.sin(T * 70), -0.09 * set.kick, 0)
	end
end

local function animate(set, root, hum, dt, on)
	local vel = root.AssemblyLinearVelocity
	set.t += dt
	set.v += (math.clamp(Vector3.new(vel.X, 0, vel.Z).Magnitude / 24, 0, 1) - set.v) * math.min(1, dt * 6)
	local air = hum.FloorMaterial == Enum.Material.Air
	if air and not set.air and vel.Y > 5 then set.beat = 1 end -- one wingbeat on the jump
	set.air = air
	set.beat = math.max(0, set.beat - dt * 2.2)
	local t, v = set.t, set.v
	local beat = math.sin((1 - set.beat) * math.pi * 2) * (if set.beat > 0 then 1 else 0)
	local fold = 1 - smooth(0.15, 1.1, on) -- unfurls on equip
	local breathe = math.sin(t * 1.4)
	for _, b in set.wings do
		b.W_Up.Transform = CFrame.Angles(rad(4 * breathe - 22 * v + 34 * beat), 0, rad(34 * fold))
		b.W_Fo.Transform = CFrame.Angles(rad(3 * math.sin(t * 1.4 - 0.6) - 8 * v + 16 * beat), 0, rad(-46 * fold))
		for k = 1, 4 do
			local close = (2.2 - k) * (26 * fold + 5 * v)
			for q = 1, 3 do
				local lag = t * (1.4 + 6 * v) - 0.6 * q - 0.35 * k
				local flut = math.sin(lag) * (2.5 + 4.5 * v) * (0.5 + 0.35 * q)
				b["W_" .. k .. "_" .. q].Transform = CFrame.Angles(rad(flut - 7 * v + 9 * beat), 0, if q == 1 then rad(close) else 0)
			end
		end
	end
	-- wisps: a wave runs up each one, the tips lash most, and the wind of moving bends them back
	for _, w in set.wisps do
		local wind = w.part.CFrame:VectorToObjectSpace(-vel) / 26
		if wind.Magnitude > 1.2 then wind = wind.Unit * 1.2 end
		for _, l in w.list do
			for q, e in l.bones do
				local a = t * (2.6 + 2.2 * v) + l.phase - q * 0.85
				local amp = rad(5 + 5 * q)
				local cf = CFrame.new(0, e.len * 0.16 * math.sin(t * 3.1 + l.phase * 1.3 - q), 0) * CFrame.Angles(math.sin(a) * amp, 0, math.cos(a * 0.8 + 1) * amp * 0.8)
				local axis = e.y:Cross(wind)
				if axis.Magnitude > 0.03 then
					cf = CFrame.fromAxisAngle(e.inv * axis.Unit, math.min(axis.Magnitude, 1) * 0.42) * cf
				end
				e.b.Transform = cf
			end
		end
	end
	if set.sword then set.sword.EmissiveStrength = D.SWORD_GLOW + D.SWORD_GLOW_PULSE * math.sin(t * 3.4) end -- the surface is tinted dark, so the glow is turned up to match
	-- black aura: the rim breathes round the blade
	local T = on + 0.7
	if set.aura then
		set.aura.Transparency = 1 - smooth(2.2, 2.7, T) * (0.82 + 0.18 * math.sin(t * 5.2))
		if T > 3.3 then set.aura.Size = set.auraSize * (1 + 0.03 * math.sin(t * 4.1)) end
	end
	if set.core then set.core.Enabled = T > 2.3 end
	-- the demon arm and the wing form while the book opens
	local form = smooth(0.75, 1.2, T)
	for _, p in set.arm do p.Transparency = 1 - form end
	for _, n in D.HIDE do
		local p = set.char:FindFirstChild(n)
		if p then p.Transparency = if form < 0.5 then 0 else 1 end
	end
	summonSword(set, root, T)
	body(set, root, hum, dt, T, v, breathe)
end
RunService.PreSimulation:Connect(function(dt)
	dt = math.min(dt, 1 / 20)
	local now, cam = workspace:GetServerTimeNow(), workspace.CurrentCamera.CFrame.Position
	for m, set in SETS do
		local root, hum = set.char:FindFirstChild("HumanoidRootPart"), set.char:FindFirstChildOfClass("Humanoid")
		if not m.Parent then
			SETS[m] = nil
		elseif root and hum and (root.Position - cam).Magnitude < FAR then
			cues(set, root, now - set.at)
			animate(set, root, hum, dt, now - set.at - 0.7)
		end
	end
	for m, e in TOMES do
		local root = e.char:FindFirstChild("HumanoidRootPart")
		if not m.Parent then
			TOMES[m] = nil
		elseif root and (root.Position - cam).Magnitude < FAR then
			local T
			for _, set in SETS do
				if set.char == e.char then T = now - set.at end
			end
			tome(e, if T and T < 4.2 then T else nil, root)
		end
	end
end)
