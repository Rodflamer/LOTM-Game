-- KairosClient: everything you see of the Kairos Spine (server: KairosServer, numbers: ReplicatedStorage.Kairos.Data).
-- For every player: the implant's light, its segments pulling together in a burst, overheating, the after-images, the
-- installation cutscene poses. For you: E, the HUD, the stopped world (teal, colour fringes, muffled sound, heartbeat),
-- strain (tremors, heat), the blackout, and the cutscene camera and sounds.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = require(game:GetService("ReplicatedStorage"):WaitForChild("MobileKeys")).UIS
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local K = RS:WaitForChild("Kairos")
local D = require(K:WaitForChild("Data"))
local REMOTE = K:WaitForChild("Remote")
local me = Players.LocalPlayer
local rad = math.rad
local function ss(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function now() return workspace:GetServerTimeNow() end

local function sfx(id, vol, pitch, looped, parent)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed, s.Looped = "rbxassetid://" .. id, vol, pitch or 1, looped or false
	s.Parent = parent or SoundService
	s:Play()
	if not looped then s.Ended:Once(function() s:Destroy() end) Debris:AddItem(s, 10) end
	return s
end

-- ===================================================================== joints (added on top of the Animator)
local function joint(set, name)
	local j = set.joints[name]
	if j and j.obj.Parent then return j end
	local obj = set.char:FindFirstChild(name, true)
	if not (obj and (obj:IsA("Motor6D") or obj:IsA("AnimationConstraint"))) then return nil end
	local c0 = if obj:IsA("Motor6D") then obj.C0 else obj.Attachment0.CFrame
	j = { obj = obj, fr = c0.Rotation, inv = c0.Rotation:Inverse() }
	set.joints[name] = j
	return j
end
local function baseOf(j)
	local cur = j.obj.Transform
	if j.wrote and cur == j.wrote then cur = j.base end
	j.base = cur
	return cur
end
local function rotate(set, name, p, y, r, outright)
	local j = joint(set, name)
	if not j then return end
	local rot = j.inv * CFrame.Angles(rad(p), rad(-y), rad(r)) * j.fr
	j.obj.Transform = if outright then rot else rot * baseOf(j)
	j.wrote = j.obj.Transform
end

-- ===================================================================== after-images (pooled, every client draws its own)
local G = D.GHOST
local ghostRoot = Instance.new("Folder")
ghostRoot.Name = "KairosGhosts"
ghostRoot.Parent = workspace
local function makeTrail(char)
	local src, tmpl = {}, Instance.new("Model")
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 0.9 and not p:IsDescendantOf(char:FindFirstChild("KairosImplant") or ghostRoot)
			and not p:FindFirstChildOfClass("WrapLayer") then -- layered clothing only fits the body live: copied, it is a raw block
			local ok, g = pcall(function() return p:Clone() end)
			if ok and g then
				-- keep the mesh that gives an accessory its shape (a SpecialMesh: without it a hat or hair is a plain block), drop the rest
				for _, c in g:GetChildren() do
					if c:IsA("DataModelMesh") then pcall(function() c.TextureId = "" c.VertexColor = Vector3.one end) else c:Destroy() end
				end
				g.Anchored, g.CanCollide, g.CanTouch, g.CanQuery, g.CastShadow, g.Massless = true, false, false, false, false, true
				g.Material = Enum.Material.Neon
				pcall(function() g.TextureID = "" end)
				g.Transparency = 1
				g.Parent = tmpl
				table.insert(src, p)
			end
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = char.Name
	local pool = {}
	for i = 1, G.pool do
		local m = tmpl:Clone()
		pool[i] = { parts = m:GetChildren() }
		m.Parent = folder
	end
	tmpl:Destroy()
	folder.Parent = ghostRoot
	return { char = char, src = src, pool = pool, nextI = 1, n = 0, live = {}, folder = folder }
end
local function spawnGhost(tr)
	local g = tr.pool[tr.nextI]
	tr.nextI = tr.nextI % #tr.pool + 1
	tr.n += 1
	local col = if tr.char:GetAttribute("KairosPsycho") then Color3.fromRGB(255, math.random(10, 50), math.random(30, 60)) else Color3.fromHSV(D.ghostHue(tr.n), 0.85, 0.9)
	local cfs = table.create(#tr.src)
	for i, p in tr.src do cfs[i] = p.CFrame end
	workspace:BulkMoveTo(g.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	for _, gp in g.parts do gp.Color = col gp.Transparency = G.alpha end
	local root = tr.char:FindFirstChild("HumanoidRootPart")
	g.born, g.seq, g.at = os.clock(), tr.n, root and root.Position
	tr.live[g] = true
end

-- cyberpsychosis glitch (2026-11-26, from David's last fight): a red and a cyan copy of the body split off it for a frame
-- or two, like a broken signal. They skip the "hide on the body" rule: sitting just off the body is the point.
local function spawnGlitch(tr, offset, col, life)
	local g = tr.pool[tr.nextI]
	tr.nextI = tr.nextI % #tr.pool + 1
	tr.live[g] = nil
	local cfs = table.create(#tr.src)
	for i, p in tr.src do cfs[i] = p.CFrame + offset end
	workspace:BulkMoveTo(g.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	for _, gp in g.parts do gp.Color = col gp.Transparency = 0.45 end
	g.glitch, g.dieAt = true, os.clock() + life
	tr.live[g] = true
end

-- ===================================================================== every player with the implant
local SETS = {}
local mine
local function setup(char, implant)
	if SETS[char] then return end
	local set = { char = char, implant = implant, joints = {}, segs = {}, glows = {}, beams = {}, trail = nil, blink = 0 }
	for _, seg in implant:GetChildren() do
		if seg:IsA("Model") and seg.Name == "BackPlate" then -- the metal back: its seams light with the spine, but it never moves
			for _, p in seg:GetChildren() do if p.Name == "Glow" then table.insert(set.glows, p) end end
		elseif seg:IsA("Model") then
			for _, p in seg:GetChildren() do
				local w = p:FindFirstChild("Mount")
				if w then table.insert(set.segs, { part = p, weld = w, c0 = w.C0, seg = seg, i = tonumber(seg.Name:match("%d+")) or 0, module = seg.Name:find("Module") ~= nil }) end
				if p.Name == "Glow" then table.insert(set.glows, p) end
				for _, b in p:GetChildren() do if b:IsA("Beam") and b.Name == "Conduit" then table.insert(set.beams, b) end end
			end
		end
	end
	-- clothing accessories that cover the torso would hide the implant: they go see-through while it is out
	set.covers = {}
	local COVER = { [Enum.AccessoryType.Front] = true, [Enum.AccessoryType.Back] = true, [Enum.AccessoryType.Waist] = true,
		[Enum.AccessoryType.Jacket] = true, [Enum.AccessoryType.Sweater] = true, [Enum.AccessoryType.Shirt] = true, [Enum.AccessoryType.TShirt] = true }
	for _, a in char:GetChildren() do
		if a:IsA("Accessory") and COVER[a.AccessoryType] then
			for _, p in a:GetDescendants() do if p:IsA("BasePart") then table.insert(set.covers, p) end end
		end
	end
	SETS[char] = set
	if Players:GetPlayerFromCharacter(char) == me then
		mine = set
		set.flash = true -- equipping: a quick X-ray flash of the body
	end
end
local function teardown(char)
	local set = SETS[char]
	if not set then return end
	SETS[char] = nil
	if set.trail then set.trail.dead = true end
	for _, j in set.joints do if j.obj.Parent and j.wrote and j.obj.Transform == j.wrote then j.obj.Transform = j.base end end
	for _, p in char:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end end
	if set.cracks then for _, c in set.cracks do c.beam:Destroy() c.a0:Destroy() c.a1:Destroy() end set.cracks = nil end
	if set.eyes then for _, e in set.eyes do e:Destroy() end set.eyes = nil end
	set.covers = {}
	if set == mine then mine = nil end
end
local function watch(char)
	local function check()
		local imp = char:FindFirstChild("KairosImplant")
		if imp then task.defer(setup, char, imp) else teardown(char) end
	end
	char.ChildAdded:Connect(function(c) if c.Name == "KairosImplant" then task.wait() check() end end)
	char.ChildRemoved:Connect(function(c) if c.Name == "KairosImplant" then check() end end)
	char.AncestryChanged:Connect(function() if not char.Parent then teardown(char) end end)
	check()
end
local function onPlayer(p)
	p.CharacterAdded:Connect(watch)
	if p.Character then watch(p.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do onPlayer(p) end

-- ===================================================================== the cutscene poses (everyone sees them)
-- 0 kneel (0.45 s) | segments push out of the skin, neck to lower back | 2.1 the body arches back | 2.7 time stops | 3.9 stands
local INTRO_KNEEL, ASSEMBLE0, ARCH, STOP, RISE = 0.45, 0.5, 2.1, 2.7, 3.9
local function introPose(set, t)
	local kneel = ss(t / INTRO_KNEEL) * (1 - ss((t - RISE) / 0.7))
	local arch = ss((t - ARCH) / 0.18) * (1 - ss((t - STOP) / 0.6))
	local rj = joint(set, "Root")
	if rj then rj.obj.Transform = CFrame.new(0, -0.95 * kneel, 0) rj.wrote = rj.obj.Transform end
	for side, s in { Left = 1, Right = -1 } do
		rotate(set, side .. "Hip", 8 * kneel, 0, -3 * s)
		rotate(set, side .. "Knee", -88 * kneel, 0, 0)
		rotate(set, side .. "Ankle", 30 * kneel, 0, 0)
	end
	local jolt = 0
	local seg = (t - ASSEMBLE0) / 0.14
	if seg > 0 and seg < D.COUNT then jolt = (1 - (seg % 1)) ^ 3 * 6 end -- each segment going in jolts the body
	rotate(set, "Waist", -(22 * kneel - 48 * arch + jolt), 0, 0)
	rotate(set, "Neck", -(28 * kneel - 55 * arch), 0, 0)
	for side, s in { Left = -1, Right = 1 } do
		rotate(set, side .. "Shoulder", 30 * kneel - 20 * arch, 0, s * 35 * arch)
		rotate(set, side .. "Elbow", 50 * kneel * (1 - arch), 0, 0)
	end
end

-- ===================================================================== the implant's look, every frame
local function stateOf(set)
	local c = set.char
	return c:GetAttribute("KairosOn"), c:GetAttribute("KairosIntro"), c:GetAttribute("KairosStrain") or 0, c:GetAttribute("KairosBlackout")
end
-- ===================================================================== strain on the body (everyone sees it)
-- SPINAL BURN: red electric cracks flicker over the skin. Cyberpsychosis: they never stop, and the eyes burn red.
local CRACK_PARTS = { "UpperTorso", "LowerTorso", "Head", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg" }
local function makeCracks(char)
	local list = {}
	for _, n in CRACK_PARTS do
		local p = char:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			for _ = 1, (if n == "UpperTorso" or n == "Head" then 3 else 1) do
				local h = p.Size / 2
				local f = if n == "Head" then -1 elseif math.random() < 0.5 then 1 else -1 -- the face is the head's front (-Z)
				local p0 = Vector3.new((math.random() * 2 - 1) * h.X, (math.random() * 2 - 1) * h.Y, f * h.Z * 1.02)
				local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
				a0.Name, a1.Name = "KairosCrack", "KairosCrack"
				a0.Position, a1.Position = p0, Vector3.new(-p0.X * 0.6, -p0.Y, p0.Z)
				a0.Parent, a1.Parent = p, p
				local b = Instance.new("Beam")
				b.Name, b.Attachment0, b.Attachment1 = "KairosCrack", a0, a1
				b.Color = ColorSequence.new(Color3.fromRGB(255, 60, 40), Color3.fromRGB(255, 20, 60))
				b.LightEmission, b.LightInfluence, b.FaceCamera, b.Segments = 1, 0, true, 8
				b.Width0, b.Width1, b.Enabled = 0.05, 0.03, false
				b.Parent = p
				-- cyberpsychosis: a black vein along the same line (David's face cracks), under the red lightning
				local dk = Instance.new("Beam")
				dk.Name, dk.Attachment0, dk.Attachment1 = "KairosVein", a0, a1
				dk.Color = ColorSequence.new(Color3.fromRGB(8, 4, 6))
				dk.LightEmission, dk.LightInfluence, dk.FaceCamera, dk.Segments, dk.ZOffset = 0, 0, true, 6, -0.01
				dk.Width0, dk.Width1, dk.Enabled = 0.07, 0.035, false
				dk.Transparency = NumberSequence.new(0.1)
				dk.Parent = p
				table.insert(list, { beam = b, dark = dk, a0 = a0, a1 = a1 })
			end
		end
	end
	return list
end
local function strainBody(set, heat, psy)
	if heat > 0 and not set.cracks then set.cracks = makeCracks(set.char) end
	if set.cracks then
		for _, c in set.cracks do
			local on = heat > 0 and math.random() < 0.25 + 0.55 * heat
			c.beam.Enabled = on
			if on then
				c.beam.CurveSize0, c.beam.CurveSize1 = (math.random() - 0.5) * 0.9, (math.random() - 0.5) * 0.9
				c.beam.Transparency = NumberSequence.new(0.55 - 0.45 * heat)
			end
			-- the black veins stay while the spine has taken over, creeping a little
			c.dark.Enabled = psy ~= nil and psy ~= false and math.random() < 0.93
			if psy then c.dark.CurveSize0, c.dark.CurveSize1 = math.sin(os.clock() * 3 + c.a0.Position.X * 9) * 0.25, math.cos(os.clock() * 2.6 + c.a0.Position.Y * 7) * 0.25 end
		end
	end
	-- the glitch: every so often the body snaps into a broken pose for a frame or two and splits into red / cyan copies
	if psy and set.trail and os.clock() > (set.glitchUntil or 0) + 0.05 and math.random() < 0.07 then
		local life = 0.05 + math.random() * 0.08
		set.glitchUntil = os.clock() + life
		local hrp = set.char:FindFirstChild("HumanoidRootPart")
		local side = if hrp then hrp.CFrame.RightVector else Vector3.xAxis
		local k = 0.18 + math.random() * 0.25
		spawnGlitch(set.trail, side * k + Vector3.new(0, (math.random() - 0.5) * 0.15, 0), Color3.fromRGB(255, 30, 50), life)
		spawnGlitch(set.trail, -side * k, Color3.fromRGB(40, 230, 255), life)
		local names = { "Neck", "Waist", "LeftShoulder", "RightShoulder", "LeftElbow", "RightElbow", "LeftHip", "RightHip" }
		set.glitchJ = {}
		for _ = 1, 3 do
			table.insert(set.glitchJ, { names[math.random(#names)], CFrame.Angles(math.rad(math.random(-22, 22)), math.rad(math.random(-22, 22)), math.rad(math.random(-14, 14))) })
		end
	end
	if psy and not set.eyes then
		local head = set.char:FindFirstChild("Head")
		if head then
			set.eyes = {}
			for s = -1, 1, 2 do
				local e = Instance.new("Part")
				e.Name, e.Shape, e.Material, e.Color = "KairosEye", Enum.PartType.Ball, Enum.Material.Neon, Color3.fromRGB(255, 25, 35)
				e.Size, e.CanCollide, e.CanQuery, e.CanTouch, e.Massless, e.CastShadow = Vector3.new(0.14, 0.14, 0.14), false, false, false, true, false
				local w = Instance.new("Weld")
				w.Part0, w.Part1, w.C0 = head, e, CFrame.new(s * 0.17 * head.Size.X / 1.2, 0.12 * head.Size.Y / 1.2, -head.Size.Z / 2)
				w.Parent = e
				e.Parent = head
				table.insert(set.eyes, e)
			end
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness = Color3.fromRGB(255, 30, 40), 6, 3
			l.Parent = set.eyes[1]
		end
	elseif not psy and set.eyes then
		for _, e in set.eyes do e:Destroy() end
		set.eyes = nil
	end
	if set.eyes then for _, e in set.eyes do e.Transparency = if math.random() < 0.15 then 0.6 else 0 end end
end
local function implantLook(set, dt)
	local on, intro, strain, black = stateOf(set)
	if not set.hidden then for _, p in set.covers do p.LocalTransparencyModifier = 1 end end
	local t = os.clock()
	set.burst = (set.burst or 0) + ((if on then 1 else 0) - (set.burst or 0)) * (1 - math.exp(-10 * dt))
	local heat = math.clamp((strain - D.STRAIN_WARN) / (D.BLACKOUT - D.STRAIN_WARN), 0, 1)
	local psy = set.char:GetAttribute("KairosPsycho")
	if psy then heat = 1 end
	strainBody(set, heat, psy)
	local col = D.COLORS.idle:Lerp(D.COLORS.burst, set.burst)
	if heat > 0 then col = col:Lerp(D.COLORS.hot, heat):Lerp(D.COLORS.burn, heat * heat * (0.5 + 0.5 * math.sin(t * 22))) end
	local flick = if black then 0.85 else 0
	local it = intro and (now() - intro) or nil
	local at = set.actT and (t - set.actT)
	for _, g in set.glows do
		g.Color = col
		g.Transparency = flick + (if set.burst > 0.5 then 0 else 0.25) * (1 - set.burst)
		if at and at < 0.8 then
			local i = tonumber(g.Parent and g.Parent.Name:match("Seg(%d+)") or "") or D.COUNT
			if at < (i - 1) * D.ACT_FACE / D.COUNT then g.Transparency = 0.92 else g.Color = Color3.fromRGB(220, 255, 235) g.Transparency = 0 end
		end
	end
	for _, b in set.beams do
		b.Color = ColorSequence.new(col)
		b.Transparency = NumberSequence.new(flick + 0.35 - 0.3 * set.burst)
		b.Width0, b.Width1 = (0.035 + 0.025 * set.burst) * D.SCALE, (0.035 + 0.025 * set.burst) * D.SCALE
	end
	-- segments: in a burst they pull together and shiver; heat makes them tremble; in the cutscene they push out of the skin
	local tremble = heat * 0.012
	for _, s in set.segs do
		local c0 = s.c0
		if not s.module then
			local mid = (D.COUNT + 1) / 2
			local pull = (mid - s.i) * 0.012 * D.SCALE * set.burst
			local shiver = 0.006 * set.burst * math.sin(t * 61 + s.i * 1.9) + tremble * math.sin(t * 47 + s.i * 3.1)
			c0 = c0 * CFrame.new(0, -pull, shiver)
		end
		if it then -- emerging: sunk into the body, then out (top first)
			local k = if s.module then ss((it - ASSEMBLE0 - 0.7) / 0.3) else ss((it - ASSEMBLE0 - (s.i - 1) * 0.14) / 0.12)
			c0 = c0 * CFrame.new(0, 0, 0.32 * D.SCALE * (1 - k))
			s.part.LocalTransparencyModifier = if k <= 0.01 then 1 else 0
		elseif s.part.LocalTransparencyModifier ~= 0 and not set.hidden then
			s.part.LocalTransparencyModifier = 0
		end
		s.weld.C0 = c0
	end
	if it then
		for _, b in set.beams do
			local seg = b.Parent and b.Parent.Parent
			local i = seg and tonumber(seg.Name:match("%d+")) or 0
			b.Enabled = it > ASSEMBLE0 + i * 0.14 + 0.1
		end
	elseif set.beams[1] and not set.beams[1].Enabled then
		for _, b in set.beams do b.Enabled = true end
	end
end

-- the burst run (everyone sees it), rebuilt 2026-11-26 from the animation deep dive (Obsidian Study/Roblox animation deep dive):
-- cadence capped at 4-4.5 steps/s (speed goes into lean, stride and flight, not faster legs), each leg driven by a key-pose
-- table (contact, down, toe-off, heel kick, knee drive, reach) through Catmull-Rom, a flight phase, a pelvis dip each step,
-- hips and chest counter-twisting, a spring lean, banking into turns and a stabilised head. Replaces the walk on these joints.
local RUNJ = { "Root", "Waist", "Neck", "LeftShoulder", "RightShoulder", "LeftElbow", "RightElbow", "LeftHip", "RightHip", "LeftKnee", "RightKnee", "LeftAnkle", "RightAnkle" }
local function lerp(a, b, t) return a + (b - a) * t end
local function wrap(x) return x - math.floor(x) end
-- keys: { {p, v}, ... } sorted by p in [0,1), looping; Catmull-Rom through them
local function curve(keys, p)
	local n = #keys
	local i = n
	for k = 1, n do if keys[k][1] > p then i = k - 1 break end end
	if i == 0 then i = n end
	local function at(k) return keys[(k - 1) % n + 1] end
	local k0, k1, k2, k3 = at(i - 1), at(i), at(i + 1), at(i + 2)
	local span = wrap(k2[1] - k1[1]) if span <= 0 then span = 1 end
	local u = wrap(p - k1[1]) / span
	local a, b, c, d = k0[2], k1[2], k2[2], k3[2]
	return 0.5 * ((2 * b) + (-a + c) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (-a + 3 * b - 3 * c + d) * u * u * u)
end
local function spring(set, key, target, hz, dt)
	local x, v = set[key] or target, set[key .. "V"] or 0
	local w = 2 * math.pi * hz
	local f = 1 + 2 * dt * w
	local a = dt * w * w
	local det = f + dt * a
	v = (v + a * (target - x)) / det
	x = x + dt * v
	set[key], set[key .. "V"] = x, v
	return x
end
local function legKeys(d, t)
	return { -- p: 0 = this foot touches down. hip + = thigh forward, knee + = bent, ankle + = toe down
		hip = { { 0, 28 }, { 0.35 * d, 14 }, { d, -32 }, { d + 0.17, -12 }, { 0.5, 55 }, { 0.66, lerp(72, 85, t) }, { 0.86, 40 } },
		knee = { { 0, 8 }, { 0.35 * d, 40 }, { d, 15 }, { d + 0.17, 120 }, { 0.5, 58 }, { 0.66, 75 }, { 0.86, 22 } },
		ankle = { { 0, 5 }, { 0.35 * d, -15 }, { d, 30 }, { d + 0.17, 22 }, { 0.5, 10 }, { 0.66, 0 }, { 0.86, -10 } },
	}
end
local ARM = { { 0.12, -65 }, { 0.40, -20 }, { 0.62, 55 }, { 0.85, 20 } } -- over the OPPOSITE leg's phase: fast forward, slow back
local ELBOW = { { 0.12, 100 }, { 0.40, 85 }, { 0.62, 70 }, { 0.85, 80 } }
local BOB = { { 0, -0.5 }, { 0.12, -1 }, { 0.35, 0.2 }, { 0.65, 1 } } -- per step: sharp dip at Down, round flight peak
local function runPose(set, dt)
	local c = set.char
	local hrp, hum = c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
	local vel = if hrp then hrp.AssemblyLinearVelocity * Vector3.new(1, 0, 1) else Vector3.zero
	local v = vel.Magnitude
	local want = if c:GetAttribute("KairosOn") and v > 6 and hum and hum.FloorMaterial ~= Enum.Material.Air then 1 else 0
	set.run = (set.run or 0) + (want - (set.run or 0)) * (1 - math.exp(-14 * dt)) -- ~0.15 s in and out
	if set.run < 0.01 then
		if set.ran then
			set.ran = false
			for _, n in RUNJ do
				local j = set.joints[n]
				if j and j.obj.Parent and j.wrote and j.obj.Transform == j.wrote then j.obj.Transform = j.base end
			end
		end
		set.lastVel = nil
		return
	end
	set.ran = true
	if not set.twin then local r = Random.new(c:GetAttribute("KairosSeed") or #c.Name * 7) set.twin = { r:NextNumber(0.93, 1.07), r:NextNumber(0.93, 1.07) } end
	set.spd = spring(set, "spdS", v, 6, dt)
	local t = math.clamp((set.spd - D.SPEED[1]) / (D.SPEED[2] - D.SPEED[1]), 0, 1)
	local f = if set.spd < D.SPEED[1] then lerp(1.5, 2.0, math.clamp(set.spd / D.SPEED[1], 0, 1)) else lerp(2.0, 2.25, t)
	set.phase = wrap((set.phase or 0) + f * dt)
	local d = lerp(0.20, 0.15, t)
	local keys = legKeys(d, t)
	local pL, pR = set.phase, wrap(set.phase + 0.5)
	local q = wrap(set.phase * 2) -- step phase
	local w = set.run
	-- lean: base + acceleration, on a spring; bank into turns
	local acc = if set.lastVel then (v - set.lastVel.Magnitude) / math.max(dt, 1e-3) else 0
	local yawRate = 0
	if set.lastVel and set.lastVel.Magnitude > 1 and v > 1 then
		local a1, a2 = math.atan2(set.lastVel.X, set.lastVel.Z), math.atan2(vel.X, vel.Z)
		yawRate = ((a2 - a1 + math.pi) % (2 * math.pi) - math.pi) / math.max(dt, 1e-3)
	end
	set.lastVel = vel
	local lean = spring(set, "leanS", math.min(lerp(18, 26, t) + math.clamp(acc * 0.15, 0, 20), 45), 8, dt)
	local bank = spring(set, "bankS", math.clamp(0.012 * v * yawRate * 57.3 / 10, -30, 30), 4, dt)
	local comp = 4 * math.max(0, 1 - math.abs(q - 0.12) / 0.23) -- compression at Down
	local bobA = lerp(0.10, 0.08, t) * ((hum and hum.HipHeight or 2) / 2) * 1.6
	local bob = curve(BOB, q) * bobA
	local twist = math.sin((set.phase + 0.0) * math.pi * 2) -- + = left leg forward
	local twistC = math.sin((set.phase - 0.05) * math.pi * 2)
	local function put(name, p, y, r, up)
		local j = joint(set, name)
		if not j then return end
		local pose = j.inv * CFrame.new(0, up or 0, 0) * CFrame.Angles(rad(p), rad(-y), rad(r)) * j.fr
		j.obj.Transform = baseOf(j):Lerp(pose, w)
		j.wrote = j.obj.Transform
	end
	local rootLean, waistLean = 0.45 * lean, 0.55 * lean + comp
	put("Root", -rootLean, -7 * twist, bank + 3 * math.cos(q * math.pi * 2), bob)
	put("Waist", -waistLean, 11 * twistC, -0.4 * bank)
	put("Neck", 0.7 * (rootLean + waistLean) + 2 * math.sin((q - 0.1) * math.pi * 2), -4 * twistC, -0.3 * bank)
	for side, pp in { Left = pL, Right = pR } do
		local k = set.twin[side == "Left" and 1 or 2]
		local hip = curve(keys.hip, pp) * k + rootLean * 0.6 -- the legs stay under the body when the root tips
		local knee = math.max(5, curve(keys.knee, pp) * k)
		local ankle = curve(keys.ankle, pp)
		put(side .. "Hip", hip, 0, 0)
		put(side .. "Knee", -knee, 0, 0)
		put(side .. "Ankle", -ankle, 0, 0)
		local opp = wrap((if side == "Left" then pR else pL) - 0.04)
		local sh = curve(ARM, opp) * k
		local el = curve(ELBOW, wrap(opp - 0.05))
		local out = if side == "Left" then -6 else 6
		put(side .. "Shoulder", sh, 0, out + (if sh > 20 then -out * 0.9 else 0))
		put(side .. "Elbow", el, 0, 0)
	end
end

RunService.PreSimulation:Connect(function(dt)
	for _, set in SETS do
		local _, intro = stateOf(set)
		if intro then introPose(set, now() - intro) set.posed = true
		elseif set.posed then
			set.posed = false
			for _, j in set.joints do if j.obj.Parent and j.wrote and j.obj.Transform == j.wrote then j.obj.Transform = j.base end end
		end
		if not intro then runPose(set, dt) end
		if set.glitchJ and os.clock() < (set.glitchUntil or 0) then -- the cyberpsychosis snap, on top of whatever the body is doing
			for _, g in set.glitchJ do
				local j = joint(set, g[1])
				if j then j.obj.Transform = j.obj.Transform * (j.inv * g[2] * j.fr) j.wrote = j.obj.Transform end
			end
		end
	end
end)

-- ===================================================================== screen (mine)
local cc = Instance.new("ColorCorrectionEffect")
cc.Name, cc.Enabled, cc.Parent = "KairosCC", false, Lighting
local blur = Instance.new("BlurEffect")
blur.Name, blur.Size, blur.Parent = "KairosBlur", 0, Lighting
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "KairosScreen", false, true, 20
gui.Parent = me:WaitForChild("PlayerGui")
local function edge(name, color, rot, z)
	local f = Instance.new("Frame")
	f.Name, f.Size, f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel, f.ZIndex = name, UDim2.fromScale(1, 1), color, 1, 0, z or 1
	local g = Instance.new("UIGradient")
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.22, 1), NumberSequenceKeypoint.new(1, 1) })
	g.Rotation = rot
	g.Parent = f
	f.Parent = gui
	return f
end
local fringeR = edge("FringeRed", Color3.fromRGB(255, 40, 90), 0)
local fringeC = edge("FringeCyan", Color3.fromRGB(40, 255, 230), 180)
local heatL = edge("HeatL", Color3.fromRGB(255, 90, 20), 0)
local heatR = edge("HeatR", Color3.fromRGB(255, 90, 20), 180)
local black = Instance.new("Frame")
black.Size, black.BackgroundColor3, black.BackgroundTransparency, black.BorderSizePixel, black.ZIndex = UDim2.fromScale(1, 1), Color3.new(), 1, 0, 50
black.Parent = gui
local function split() -- an RGB split flash
	for i, c in { Color3.fromRGB(255, 0, 60), Color3.fromRGB(0, 255, 140), Color3.fromRGB(40, 90, 255) } do
		local f = Instance.new("Frame")
		f.Size, f.Position, f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel, f.ZIndex = UDim2.fromScale(1, 1), UDim2.fromOffset((i - 2) * 6, 0), c, 0.86, 0, 30
		f.Parent = gui
		TweenService:Create(f, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		Debris:AddItem(f, 0.3)
	end
end

-- muffled sound: an equaliser on every world sound while the world is stopped (our own sounds live in SoundService)
local muffled, muffleConn = false, nil
local function muffle(on)
	if on == muffled then return end
	muffled = on
	local function add(s)
		if s:IsA("Sound") and not s:FindFirstChild("KairosMuffle") then
			local e = Instance.new("EqualizerSoundEffect")
			e.Name, e.LowGain, e.MidGain, e.HighGain = "KairosMuffle", 2, -12, -32
			e.Parent = s
		end
	end
	if on then
		for _, s in workspace:GetDescendants() do add(s) end
		muffleConn = workspace.DescendantAdded:Connect(add)
	else
		if muffleConn then muffleConn:Disconnect() muffleConn = nil end
		for _, e in workspace:GetDescendants() do if e.Name == "KairosMuffle" and e:IsA("EqualizerSoundEffect") then e:Destroy() end end
	end
end

-- ===================================================================== HUD (mine): a cyberdeck readout, bottom right
local YEL, CYA, RED, INK, DIM = Color3.fromRGB(252, 238, 10), Color3.fromRGB(0, 240, 255), Color3.fromRGB(255, 42, 77), Color3.fromRGB(8, 10, 12), Color3.fromRGB(40, 52, 58)
local MINT = D.COLORS.burst
local HFONT, MONO = Font.fromName("Michroma"), Font.fromEnum(Enum.Font.RobotoMono)
local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local HUDPOS = UDim2.new(1, -22, 1, -24)
local hud = mk("Frame", { Name = "KairosHud", AnchorPoint = Vector2.new(1, 1), Position = HUDPOS, Size = UDim2.fromOffset(318, 104), BackgroundTransparency = 1, Visible = false }, gui)
local plate = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.2, BorderSizePixel = 0, ClipsDescendants = true }, hud)
mk("UIStroke", { Color = CYA, Thickness = 1, Transparency = 0.55 }, plate)
mk("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = YEL, BorderSizePixel = 0 }, plate) -- the yellow spine of the panel
for i = 0, 25 do mk("Frame", { Position = UDim2.fromOffset(0, i * 4), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = CYA, BackgroundTransparency = 0.94, BorderSizePixel = 0 }, plate) end -- scanlines
for _, c in { { 0, 0, 1, 1 }, { 1, 0, -1, 1 }, { 0, 1, 1, -1 }, { 1, 1, -1, -1 } } do -- corner brackets
	local x, y, sx, sy = c[1], c[2], c[3], c[4]
	mk("Frame", { AnchorPoint = Vector2.new(x, y), Position = UDim2.new(x, sx * -4, y, sy * -4), Size = UDim2.fromOffset(12, 2), BackgroundColor3 = YEL, BorderSizePixel = 0 }, hud)
	mk("Frame", { AnchorPoint = Vector2.new(x, y), Position = UDim2.new(x, sx * -4, y, sy * -4), Size = UDim2.fromOffset(2, 12), BackgroundColor3 = YEL, BorderSizePixel = 0 }, hud)
end
mk("TextLabel", { Position = UDim2.fromOffset(0, -22), Size = UDim2.fromOffset(168, 18), BackgroundColor3 = YEL, BorderSizePixel = 0, FontFace = HFONT, TextSize = 11, TextColor3 = INK, Text = "KAIROS // SPN-09" }, hud)
local overloadTag = mk("TextLabel", { Position = UDim2.fromOffset(172, -22), Size = UDim2.fromOffset(146, 18), BackgroundColor3 = RED, BorderSizePixel = 0, FontFace = HFONT, TextSize = 10, TextColor3 = Color3.new(1, 1, 1), Text = "", Visible = false }, hud)
local status = mk("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7), Size = UDim2.fromOffset(190, 16), BackgroundTransparency = 1, FontFace = HFONT, TextSize = 11, TextColor3 = CYA, TextXAlignment = Enum.TextXAlignment.Right, Text = "STANDBY", ZIndex = 3 }, plate)
local statusGhost = mk("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7), Size = UDim2.fromOffset(190, 16), BackgroundTransparency = 1, FontFace = HFONT, TextSize = 11, TextColor3 = RED, TextXAlignment = Enum.TextXAlignment.Right, Text = "", Visible = false, ZIndex = 2 }, plate)
mk("TextLabel", { Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(110, 14), BackgroundTransparency = 1, FontFace = MONO, TextSize = 11, TextColor3 = YEL, TextXAlignment = Enum.TextXAlignment.Left, Text = "[E] BURST" }, plate)
local function row(y, label)
	mk("TextLabel", { Position = UDim2.fromOffset(12, y - 1), Size = UDim2.fromOffset(52, 12), BackgroundTransparency = 1, FontFace = HFONT, TextSize = 9, TextColor3 = YEL, TextXAlignment = Enum.TextXAlignment.Left, Text = label }, plate)
	local blocks = {}
	for i = 1, 24 do blocks[i] = mk("Frame", { Position = UDim2.fromOffset(66 + (i - 1) * 8, y), Size = UDim2.fromOffset(6, 10), BackgroundColor3 = DIM, BorderSizePixel = 0 }, plate) end
	local num = mk("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, y - 2), Size = UDim2.fromOffset(44, 14), BackgroundTransparency = 1, FontFace = MONO, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Right, Text = "100%" }, plate)
	return blocks, num
end
local syncBlocks, syncNum = row(34, "SYNC")
local strainBlocks, strainNum = row(54, "STRAIN")
mk("TextLabel", { Position = UDim2.fromOffset(12, 76), Size = UDim2.fromOffset(52, 12), BackgroundTransparency = 1, FontFace = HFONT, TextSize = 9, TextColor3 = YEL, TextXAlignment = Enum.TextXAlignment.Left, Text = "SPINE" }, plate)
local verts = {}
for i = 1, D.COUNT do verts[i] = mk("Frame", { Position = UDim2.fromOffset(66 + (i - 1) * 21, 78), Size = UDim2.fromOffset(16, 6), BackgroundColor3 = DIM, BorderSizePixel = 0 }, plate) end
local hudState
local function glitchHud()
	task.spawn(function()
		for _ = 1, 5 do
			hud.Position = HUDPOS + UDim2.fromOffset(math.random(-5, 5), math.random(-2, 2))
			statusGhost.Visible, statusGhost.Text = true, status.Text
			statusGhost.Position = UDim2.new(1, -10 + math.random(-4, 4), 0, 7)
			task.wait(0.03)
		end
		hud.Position, statusGhost.Visible = HUDPOS, false
	end)
end
local function corrupt(s)
	local g, o = "#%&@$!?/<>", {}
	for i = 1, #s do
		local c = s:sub(i, i)
		if c ~= " " and math.random() < 0.35 then
			local k = math.random(1, #g)
			c = g:sub(k, k)
		end
		o[i] = c
	end
	return table.concat(o)
end
local function updateHud(sync, strain, on, black, burns, psy)
	local t = os.clock()
	local ns, nt = math.floor(sync / 100 * 24 + 0.5), math.floor(math.clamp(strain / 100, 0, 1) * 24 + 0.5)
	for i, b in syncBlocks do
		b.BackgroundColor3 = if i <= ns then (if on then MINT else CYA) else DIM
		b.BackgroundTransparency = if i <= ns then 0 else 0.4
	end
	local hotBlink = strain >= D.STRAIN_WARN and (t * 6) % 1 < 0.5
	for i, b in strainBlocks do
		b.BackgroundColor3 = if i <= nt then YEL:Lerp(RED, math.clamp(((i - 1) / 23 - 0.5) / 0.35, 0, 1)) else DIM
		b.BackgroundTransparency = if i <= nt then (if hotBlink then 0.35 else 0) else 0.4
	end
	syncNum.Text = string.format("%03d%%", math.floor(sync + 0.5))
	strainNum.Text = string.format("%03d%%", math.floor(strain + 0.5))
	strainNum.TextColor3 = if strain >= D.STRAIN_WARN then RED else Color3.new(1, 1, 1)
	local st, col = "STANDBY", CYA
	if psy then st, col = "CYBERPSYCHOSIS", RED
	elseif black then st, col = "FLATLINE", RED
	elseif strain >= D.STRAIN_WARN then st, col = "SPINAL BURN", RED
	elseif on then st, col = "TIME DILATION", MINT
	elseif sync < D.MIN_SYNC then st, col = "RESYNC", YEL end
	if st ~= hudState then hudState = st glitchHud() end
	status.Text, status.TextColor3 = st, col
	if psy and math.random() < 0.3 then status.Text = corrupt(st) end
	-- the overload count: three trips into SPINAL BURN without cooling down and the spine takes over
	overloadTag.Visible = (burns or 0) > 0 or psy
	overloadTag.Text = if psy then "!! SPINE OVERRIDE !!" else string.format("OVERLOAD %d/%d", burns or 0, D.PSYCHO_BURNS)
	overloadTag.BackgroundTransparency = if (psy or (burns or 0) >= D.PSYCHO_BURNS - 1) and (t * 4) % 1 < 0.4 then 0.6 else 0
	status.TextTransparency = if (on or black) and (t * 4) % 1 < 0.12 then 0.7 else 0
	for i, v in verts do
		if black then v.BackgroundColor3, v.BackgroundTransparency = RED, if (t * 3) % 1 < 0.5 then 0.2 else 0.8
		elseif on then v.BackgroundColor3, v.BackgroundTransparency = MINT, 0.5 - 0.5 * math.sin(t * 14 - i * 0.8)
		else v.BackgroundColor3, v.BackgroundTransparency = (if strain >= D.STRAIN_WARN then RED else CYA), 0.55 end
	end
end

UIS.InputBegan:Connect(function(io, gp)
	if gp or not mine then return end
	if io.KeyCode == D.KEY or io.KeyCode == D.PAD then REMOTE:FireServer("Burst") end
end)

-- ===================================================================== the X-ray shot (every burst)
-- For a moment the camera cuts to an X-ray of a blocky Roblox skeleton seen from behind (the player's own body type, nothing
-- borrowed): the implant on the spine lights up segment by segment, the bones shudder, then back to the run.
local cam = workspace.CurrentCamera
local XRAY_TIME = 0.95
local XO = Vector3.new(0, 9600, 0)
local BONE, SHELL = Color3.fromRGB(200, 225, 240), Color3.fromRGB(40, 110, 130)
local MUSCLE, FIBRE = Color3.fromRGB(120, 14, 32), Color3.fromRGB(255, 95, 125) -- dark muscle, bright fibres
local CYAN, GREEN, HOLE = Color3.fromRGB(0, 235, 255), Color3.fromRGB(80, 255, 140), Color3.fromRGB(6, 6, 8)
local xr, xrayOn = nil, false
local function buildXray()
	if xr then return xr end
	local m = Instance.new("Model")
	m.Name = "KairosXray"
	local x = { model = m, segs = {}, bones = {}, shell = {}, muscle = {}, fibre = {}, holes = {}, backs = {} }
	local function part(list, size, cf, color, tr)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size, p.CFrame, p.Color, p.Transparency, p.Material = size, CFrame.new(XO) * cf, color or BONE, tr or 0.35, Enum.Material.Neon
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = m
		if list then table.insert(list, p) end
		return p
	end
	local B = x.bones
	local function bar(a, b, w) local d = b - a return part(B, Vector3.new(w, w, d.Magnitude), CFrame.lookAt((a + b) / 2, b)) end
	-- the body's blocks: a faint shell round the bones (the back is +Z, the face -Z)
	for _, s in { { Vector3.new(2, 1.6, 1), Vector3.new(0, 3.2, 0) }, { Vector3.new(2, 0.4, 1), Vector3.new(0, 2.2, 0) }, { Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 4.6, 0) },
		{ Vector3.new(1, 2, 1), Vector3.new(1.5, 3.0, 0) }, { Vector3.new(1, 2, 1), Vector3.new(-1.5, 3.0, 0) }, { Vector3.new(1, 2, 1), Vector3.new(0.5, 1.0, 0) }, { Vector3.new(1, 2, 1), Vector3.new(-0.5, 1.0, 0) } } do
		part(x.shell, s[1], CFrame.new(s[2]), SHELL, 0.82)
	end
	-- a blocky skull: cranium, brow, eye sockets, nose, cheekbones, upper jaw, teeth, jaw
	part(B, Vector3.new(0.9, 0.62, 0.92), CFrame.new(0, 4.9, 0.02))
	part(B, Vector3.new(0.84, 0.12, 0.2), CFrame.new(0, 4.62, -0.38))
	part(B, Vector3.new(0.8, 0.24, 0.7), CFrame.new(0, 4.48, 0.05))
	for s = -1, 1, 2 do
		part(x.holes, Vector3.new(0.26, 0.2, 0.1), CFrame.new(s * 0.2, 4.48, -0.32), HOLE, 0)
		part(B, Vector3.new(0.16, 0.12, 0.42), CFrame.new(s * 0.36, 4.36, -0.16))
	end
	part(x.holes, Vector3.new(0.1, 0.14, 0.08), CFrame.new(0, 4.33, -0.32), HOLE, 0)
	part(B, Vector3.new(0.6, 0.1, 0.36), CFrame.new(0, 4.24, -0.18))
	for i = -3, 3 do part(B, Vector3.new(0.06, 0.08, 0.05), CFrame.new(i * 0.075, 4.16, -0.36)) end
	part(B, Vector3.new(0.62, 0.12, 0.46), CFrame.new(0, 4.04, -0.12))
	-- spine, ribs, sternum, collarbones, shoulder blades, pelvis, arms, legs
	for i = 0, 13 do part(B, Vector3.new(0.22, 0.1, 0.2), CFrame.new(0, 4.05 - i * 0.15, 0.18)) end
	for i = 0, 5 do
		local y, w = 3.62 - i * 0.17, 0.8 - math.abs(i - 2) * 0.06
		for s = -1, 1, 2 do
			local a, b, c, d = Vector3.new(s * 0.12, y, 0.2), Vector3.new(s * w, y - 0.08, 0.05), Vector3.new(s * (w - 0.1), y - 0.18, -0.35), Vector3.new(s * 0.1, y - 0.25, -0.45)
			bar(a, b, 0.06) bar(b, c, 0.06) bar(c, d, 0.05)
		end
	end
	part(B, Vector3.new(0.14, 0.95, 0.08), CFrame.new(0, 3.25, -0.47))
	for s = -1, 1, 2 do
		bar(Vector3.new(s * 0.12, 3.92, -0.3), Vector3.new(s * 0.95, 3.95, 0), 0.07)
		part(B, Vector3.new(0.45, 0.6, 0.05), CFrame.new(s * 0.55, 3.45, 0.42) * CFrame.Angles(0, 0, math.rad(s * 12)))
		part(B, Vector3.new(0.6, 0.45, 0.12), CFrame.new(s * 0.4, 2.15, 0.05) * CFrame.Angles(0, 0, math.rad(s * -25)))
		bar(Vector3.new(s * 1.5, 3.85, 0), Vector3.new(s * 1.5, 2.95, 0), 0.13)
		bar(Vector3.new(s * 1.44, 2.9, 0), Vector3.new(s * 1.44, 2.15, 0), 0.08)
		bar(Vector3.new(s * 1.58, 2.9, 0), Vector3.new(s * 1.58, 2.15, 0), 0.07)
		part(B, Vector3.new(0.35, 0.3, 0.2), CFrame.new(s * 1.5, 2.0, 0))
		bar(Vector3.new(s * 0.45, 1.95, 0), Vector3.new(s * 0.5, 1.05, 0), 0.15)
		bar(Vector3.new(s * 0.45, 1.0, 0), Vector3.new(s * 0.45, 0.15, 0), 0.1)
		bar(Vector3.new(s * 0.58, 1.0, 0), Vector3.new(s * 0.58, 0.15, 0), 0.07)
		part(B, Vector3.new(0.35, 0.12, 0.5), CFrame.new(s * 0.5, 0.06, -0.12))
	end
	part(B, Vector3.new(0.3, 0.4, 0.15), CFrame.new(0, 2.1, 0.2))
	-- the muscle layer the activation opens on: traps, lats, the long muscles beside the spine, shoulders, arms, glutes, fibres
	part(x.muscle, Vector3.new(1.6, 0.55, 0.12), CFrame.new(0, 3.78, 0.44), MUSCLE, 0.3)
	for s = -1, 1, 2 do
		part(x.muscle, Vector3.new(0.62, 1.05, 0.12), CFrame.new(s * 0.56, 3.0, 0.44) * CFrame.Angles(0, 0, math.rad(s * -10)), MUSCLE, 0.3)
		part(x.muscle, Vector3.new(0.18, 1.6, 0.14), CFrame.new(s * 0.17, 2.95, 0.46), MUSCLE, 0.2)
		part(x.muscle, Vector3.new(0.7, 0.62, 0.7), CFrame.new(s * 1.45, 3.62, 0.02), MUSCLE, 0.35)
		part(x.muscle, Vector3.new(0.5, 1.3, 0.5), CFrame.new(s * 1.5, 2.85, 0.02), MUSCLE, 0.45)
		part(x.muscle, Vector3.new(0.8, 0.5, 0.16), CFrame.new(s * 0.45, 2.05, 0.44), MUSCLE, 0.3)
		for k = 0, 6 do part(x.fibre, Vector3.new(0.55, 0.025, 0.02), CFrame.new(s * 0.52, 3.45 - k * 0.14, 0.51) * CFrame.Angles(0, 0, math.rad(s * (28 - k * 7))), FIBRE, 0.2) end
		for k = 0, 2 do part(x.fibre, Vector3.new(0.02, 1.4, 0.02), CFrame.new(s * (0.11 + k * 0.05), 2.95, 0.54), FIBRE, 0.3) end
	end
	-- the implant on the spine, in front of the muscle
	for _, sd in D.SEGMENTS do table.insert(x.segs, part(nil, Vector3.new(0.75 * sd.s, 0.13, 0.16), CFrame.new(0, sd.y + 3.2, 0.58), D.COLORS.burst, 1)) end
	for _, z in { -24, 24 } do table.insert(x.backs, part(nil, Vector3.new(90, 90, 1), CFrame.new(0, 3, z), Color3.fromRGB(2, 9, 11), 0)) end
	m.WorldPivot = CFrame.new(XO)
	xr = x
	return xr
end
local function look(list, color, tr)
	for _, p in list do
		if color then p.Color = color end
		p.Transparency = tr
	end
end

-- equipping: the X-ray flash (bones only)
local function playXray()
	local x = buildXray()
	look(x.muscle, nil, 1) look(x.fibre, nil, 1) look(x.bones, BONE, 0.45) look(x.shell, SHELL, 0.82)
	look(x.holes, HOLE, 0) look(x.backs, Color3.fromRGB(2, 9, 11), 0)
	x.model.Parent = workspace
	xrayOn = true
	local ccWas = cc.Enabled
	cc.Enabled = false -- the X-ray keeps its own colours
	local t0 = os.clock()
	split()
	sfx(D.SOUNDS.spark, 0.45, 1.7)
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		local k = ss(t / XRAY_TIME)
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = 50
		cam.CFrame = CFrame.lookAt(XO + Vector3.new(1.4 - 0.8 * k, 3.3, 8.6 - 1.6 * k), XO + Vector3.new(0, 2.75, 0))
		x.model:PivotTo(CFrame.new(XO + Vector3.new(math.noise(t * 28, 3) * 0.03, math.noise(t * 28, 7) * 0.02, 0)))
		for i, p in x.segs do
			local on = ss((t - 0.1 - (i - 1) * 0.055) / 0.07)
			p.Transparency = 1 - on
			p.Color = D.COLORS.idle:Lerp(Color3.fromRGB(210, 255, 225), on * (0.5 + 0.5 * math.sin(t * 34 + i)))
		end
		if t >= XRAY_TIME then
			conn:Disconnect()
			x.model.Parent = nil
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = 80
			xrayOn = false
			cc.Enabled = ccWas
			split()
		end
	end)
end

-- ===================================================================== the activation (every burst), shown the way David's was, on a Roblox body:
-- close behind the back, a red X-ray of the muscle; the spine lights cyan neck to tail; the skeleton lights through it;
-- a white flash; the whole skeleton and skull in green from the front; black; then the world stops. Overloaded (strain
-- over STRAIN_WARN), the muscle burns orange. The player is rooted the whole time (server).
local actFlash = Instance.new("Frame")
actFlash.Size, actFlash.BackgroundColor3, actFlash.BackgroundTransparency, actFlash.BorderSizePixel, actFlash.ZIndex = UDim2.fromScale(1, 1), Color3.new(1, 1, 1), 1, 0, 45
actFlash.Parent = gui
local function playActivation(set)
	if xrayOn then return end
	local x = buildXray()
	local A = D.ACT
	local burn = (set.char:GetAttribute("KairosStrain") or 0) >= D.STRAIN_WARN
	look(x.muscle, if burn then Color3.fromRGB(255, 90, 20) else MUSCLE, 0.45)
	look(x.fibre, if burn then Color3.fromRGB(255, 200, 60) else FIBRE, 0.05)
	look(x.bones, CYAN, 1) look(x.shell, SHELL, 1) look(x.holes, HOLE, 1)
	look(x.backs, Color3.fromRGB(16, 2, 6), 0)
	for _, p in x.segs do p.Transparency = 1 end
	x.model.Parent = workspace
	xrayOn = true
	cc.Enabled = false
	local t0 = os.clock()
	local lit, stage = 0, 0
	split()
	sfx(D.SOUNDS.servo, 0.22, 2.2)
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		cam.CameraType = Enum.CameraType.Scriptable
		x.model:PivotTo(CFrame.new(XO + Vector3.new(math.noise(t * 30, 3) * 0.025, math.noise(t * 30, 7) * 0.02, 0)))
		if t < A.GREEN then -- behind the back, closing in
			local k = ss(t / A.GREEN)
			cam.FieldOfView = 44
			cam.CFrame = CFrame.lookAt(XO + Vector3.new(0.3 - 0.2 * k, 3.5 - 0.3 * k, 4.0 - 0.8 * k), XO + Vector3.new(0, 3.25 - 0.3 * k, 0))
			if burn then
				local f = 0.5 + 0.5 * math.sin(t * 45)
				for _, p in x.muscle do p.Color = Color3.fromRGB(255, 70 + 60 * f, 20) end
			end
			local n = math.clamp(math.floor((t - A.MUSCLE) / (A.SPINE - A.MUSCLE) * D.COUNT) + 1, 0, D.COUNT)
			while lit < n do
				lit += 1
				x.segs[lit].Transparency = 0
				sfx(D.SOUNDS.clank, 0.16, 1.5 + lit * 0.06)
			end
			for i = 1, lit do x.segs[i].Color = CYAN:Lerp(Color3.new(1, 1, 1), 0.4 + 0.4 * math.sin(t * 30 + i)) end
			local b = ss((t - A.SPINE) / (A.BONES - A.SPINE))
			if b > 0 then
				if stage < 1 then
					stage = 1
					sfx(D.SOUNDS.glitch, 0.35, 1.4)
				end
				look(x.bones, nil, 1 - 0.75 * b)
				look(x.muscle, nil, 0.45 + 0.35 * b)
				look(x.fibre, nil, 0.2 + 0.5 * b)
			end
		elseif t < A.BLACK then -- the flash, then the whole body in green from the front
			if stage < 2 then
				stage = 2
				actFlash.BackgroundColor3, actFlash.BackgroundTransparency = Color3.new(1, 1, 1), 0
				TweenService:Create(actFlash, TweenInfo.new(0.09), { BackgroundTransparency = 1 }):Play()
				sfx(D.SOUNDS.spark, 0.4, 1.6)
				look(x.muscle, nil, 1) look(x.fibre, nil, 1)
				look(x.bones, GREEN, 0.15) look(x.shell, Color3.fromRGB(30, 140, 70), 0.78)
				look(x.holes, if burn then Color3.fromRGB(255, 40, 30) else HOLE, 0)
				look(x.backs, Color3.fromRGB(1, 12, 5), 0)
				for _, p in x.segs do p.Color = Color3.fromRGB(220, 255, 230) end
			end
			local k = ss((t - A.GREEN) / (A.BLACK - A.GREEN))
			cam.FieldOfView = 40
			cam.CFrame = CFrame.lookAt(XO + Vector3.new(-1.9 + 0.5 * k, 3.7 - 0.2 * k, -7.2 + 1.2 * k), XO + Vector3.new(0, 3.0, 0))
		elseif t < A.WORLD then -- black
			if stage < 3 then
				stage = 3
				actFlash.BackgroundColor3, actFlash.BackgroundTransparency = Color3.new(), 0
			end
		else
			conn:Disconnect()
			x.model.Parent = nil
			actFlash.BackgroundTransparency = 1
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = 100
			TweenService:Create(cam, TweenInfo.new(0.35, Enum.EasingStyle.Quint), { FieldOfView = 80 }):Play()
			task.delay(0.36, function() xrayOn = false end)
		end
	end)
end

-- ===================================================================== strain and cyberpsychosis on my screen
-- SPINAL BURN: an alarm that quickens with heat, crackles, a ringing in the ears once it is bad, red cracks at the
-- screen edges and a warning tag. Cyberpsychosis: red vision, glitches, a scream, your own after-images around you.
local function tag(y, size, text)
	local l = Instance.new("TextLabel")
	l.AnchorPoint, l.Position, l.AutomaticSize = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, y), Enum.AutomaticSize.X
	l.Size = UDim2.fromOffset(0, size + 10)
	l.BackgroundColor3, l.BorderSizePixel, l.TextColor3 = Color3.fromRGB(255, 42, 77), 0, Color3.new(1, 1, 1)
	l.FontFace, l.TextSize, l.Text, l.Visible, l.ZIndex = Font.fromName("Michroma"), size, text, false, 35
	local p = Instance.new("UIPadding") p.PaddingLeft, p.PaddingRight = UDim.new(0, 12), UDim.new(0, 12) p.Parent = l
	l.Parent = gui
	return l
end
local warnTag = tag(92, 18, "!! SPINAL BURN !!")
local bigPsy = tag(0, 40, "CYBERPSYCHOSIS")
bigPsy.AnchorPoint, bigPsy.Position, bigPsy.BackgroundTransparency, bigPsy.TextColor3 = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.42), 1, Color3.fromRGB(255, 42, 77)
local alarmT, ringS, psyWas = 0, nil, false
local function crackLine(psy)
	local f = Instance.new("Frame")
	local left = math.random() < 0.5
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.new(if left then math.random() * 0.18 else 1 - math.random() * 0.18, 0, math.random(), 0)
	f.Size = UDim2.fromOffset(math.random(80, 240), if psy then 3 else 2)
	f.Rotation = math.random(-70, 70)
	f.BackgroundColor3 = if math.random() < 0.7 then Color3.fromRGB(255, 40, 50) else Color3.fromRGB(255, 160, 60)
	f.BackgroundTransparency, f.BorderSizePixel, f.ZIndex = 0.25, 0, 26
	f.Parent = gui
	Debris:AddItem(f, 0.06 + math.random() * 0.1)
end
local WARN_LINES = { "NEURAL LINK UNSTABLE", "SPINE OVERRIDE ACTIVE", "CORTEX DESYNC", "INHIBITOR FAILURE", "IDENTITY ERR 0x%X",
	"MOTOR CONTROL LOST", "BIOMONITOR OFFLINE", "SYNC %d%% > LIMIT" }
local function warnWindow() -- David's HUD going red: WARNING windows stacking up
	local w = Instance.new("Frame")
	w.AnchorPoint = Vector2.new(0.5, 0.5)
	w.Position = UDim2.fromScale(0.12 + math.random() * 0.76, 0.15 + math.random() * 0.65)
	w.Size = UDim2.fromOffset(math.random(150, 230), math.random(56, 80))
	w.BackgroundColor3, w.BackgroundTransparency, w.BorderSizePixel, w.ZIndex = Color3.fromRGB(30, 2, 8), 0.25, 0, 30
	local st = Instance.new("UIStroke") st.Color, st.Thickness = Color3.fromRGB(255, 42, 77), 1.5 st.Parent = w
	local head = Instance.new("TextLabel")
	head.Size, head.BackgroundColor3, head.BorderSizePixel, head.ZIndex = UDim2.new(1, 0, 0, 16), Color3.fromRGB(255, 42, 77), 0, 31
	head.FontFace, head.TextSize, head.TextColor3, head.Text = Font.fromName("Michroma"), 11, Color3.fromRGB(30, 2, 8), "  WARNING"
	head.TextXAlignment = Enum.TextXAlignment.Left
	head.Parent = w
	local body = Instance.new("TextLabel")
	body.Position, body.Size, body.BackgroundTransparency, body.ZIndex = UDim2.fromOffset(6, 18), UDim2.new(1, -12, 1, -20), 1, 31
	body.FontFace, body.TextSize, body.TextColor3 = Font.fromName("Michroma"), 10, Color3.fromRGB(255, 90, 110)
	body.TextXAlignment, body.TextYAlignment, body.TextWrapped = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, true
	body.Text = string.format(WARN_LINES[math.random(#WARN_LINES)], math.random(100, 999), math.random(100, 999))
	body.Parent = w
	w.Parent = gui
	Debris:AddItem(w, 0.35 + math.random() * 0.9)
end
local function tearSlice() -- a torn horizontal slice of the picture
	local f = Instance.new("Frame")
	f.Position = UDim2.new(-0.02 + (math.random() - 0.5) * 0.06, 0, math.random(), 0)
	f.Size = UDim2.new(1.04, 0, 0, math.random(3, 26))
	f.BackgroundColor3 = if math.random() < 0.6 then Color3.fromRGB(255, 30, 60) else Color3.fromRGB(40, 220, 255)
	f.BackgroundTransparency, f.BorderSizePixel, f.ZIndex = 0.55 + math.random() * 0.3, 0, 29
	f.Parent = gui
	Debris:AddItem(f, 0.03 + math.random() * 0.07)
end
local function hallucinate(set)
	local tr = set.trail
	local hrp = set.char:FindFirstChild("HumanoidRootPart")
	if not (tr and hrp) then return end
	local g = tr.pool[tr.nextI]
	spawnGhost(tr)
	local a, d = math.random() * math.pi * 2, 6 + math.random() * 8
	local off = CFrame.new(math.cos(a) * d, 0, math.sin(a) * d)
	local cfs = {}
	for i, gp in g.parts do cfs[i] = off * gp.CFrame end
	workspace:BulkMoveTo(g.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	for _, gp in g.parts do gp.Color = Color3.fromRGB(200, 10, 30) end
	if g.at then g.at += off.Position end
end
local function strainScreen(heat, psy, set, blackT)
	local t = os.clock()
	local hot = heat > 0 and not blackT
	if hot or psy then
		if t >= alarmT then
			sfx(D.SOUNDS.alarm, 0.28 + 0.2 * heat, 1 + 0.3 * heat)
			alarmT = t + (if psy then 0.25 else 0.9 - 0.6 * heat)
		end
		if math.random() < 0.02 + 0.05 * heat then sfx(D.SOUNDS.crackle, 0.25, 0.8 + math.random() * 0.5) end
		if math.random() < (if psy then 0.5 else 0.04 + 0.2 * heat) then crackLine(psy) end
	end
	local ringV = if psy then 0.5 elseif heat > 0.5 and not blackT then (heat - 0.5) * 0.6 else 0
	if ringV > 0 and not ringS then ringS = sfx(D.SOUNDS.ring, 0, 1, true) end
	if ringS then
		ringS.Volume += (ringV - ringS.Volume) * 0.1
		if ringV == 0 and ringS.Volume < 0.01 then ringS:Destroy() ringS = nil end
	end
	warnTag.Visible = (hot or psy ~= nil) and (t * 3) % 1 < 0.6
	warnTag.Text = if psy then "!! CYBERPSYCHOSIS !!" else "!! SPINAL BURN !!"
	if psy and not psyWas then
		sfx(D.SOUNDS.scream, 0.4, 0.55)
		sfx(D.SOUNDS.glitch, 0.6, 0.8)
		split()
		task.delay(0.1, split)
		bigPsy.Visible = true
		task.delay(1.6, function() bigPsy.Visible = false end)
	end
	if psy then
		cc.Enabled = true
		cc.TintColor = Color3.fromRGB(255, 120, 120):Lerp(Color3.fromRGB(255, 60, 90), 0.5 + 0.5 * math.sin(t * 9))
		cc.Saturation, cc.Contrast, cc.Brightness = -0.35, 0.4, -0.05
		if math.random() < 0.06 then split() end
		if math.random() < 0.04 then sfx(D.SOUNDS.glitch, 0.3, 0.7 + math.random()) end
		if bigPsy.Visible then
			bigPsy.Text = if math.random() < 0.4 then corrupt("CYBERPSYCHOSIS") else "CYBERPSYCHOSIS"
			bigPsy.Position = UDim2.new(0.5, math.random(-8, 8), 0.42, math.random(-4, 4))
		end
		if set and math.random() < 0.05 then hallucinate(set) end
		if math.random() < 0.025 then warnWindow() end
		if math.random() < 0.25 then for _ = 1, math.random(1, 3) do tearSlice() end end
	end
	psyWas = psy ~= nil
end

-- ===================================================================== my screen, every frame
local was = { on = false, black = false, intro = false }
local heartbeat = nil
local camSaved = nil
local cam = workspace.CurrentCamera
local function endIntroCamera()
	if camSaved then
		cam.CameraType = Enum.CameraType.Custom
		cam.FieldOfView = 70
		camSaved = nil
	end
end
RunService.PreRender:Connect(function(dt)
	for char, set in SETS do
		implantLook(set, dt)
		-- after-images: one every G.step studs moved while bursting; they hang in the air until the burst is over
		local on = char:GetAttribute("KairosOn")
		if on and not set.wasOn then set.actT = os.clock() end -- the spine lights up, neck first, as a burst starts
		set.wasOn = on ~= nil
		if on and not set.trail then set.trail = makeTrail(char) end
		local tr = set.trail
		if tr then
			tr.ownerOn = on ~= nil
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if on and hrp then
				local p, tnow = hrp.Position, os.clock()
				if not tr.lastPos then
					tr.lastPos, tr.lastT = p, tnow
				elseif ((p - tr.lastPos) * Vector3.new(1, 0.7, 1)).Magnitude >= G.step and tnow - tr.lastT >= G.minGap then
					spawnGhost(tr)
					tr.lastPos, tr.lastT = p, tnow
				end
			else
				tr.lastPos = nil
			end
		end
		-- seen from outside (and you are not bursting yourself): they are hardly there, flickering in between the after-images
		local hideIt = on and set ~= mine and not (mine and mine.char:GetAttribute("KairosOn"))
		if hideIt or set.hidden then
			set.hidden = hideIt
			local show = (os.clock() % 0.32) < 0.05
			for _, p in char:GetDescendants() do
				if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.LocalTransparencyModifier = if hideIt and not show then 0.92 else 0 end
			end
		end
	end
	-- (the after-images fade in the Heartbeat below, where finished trails are cleaned up too)
end)

local TRAILS = setmetatable({}, { __mode = "k" })
local oldMake = makeTrail
makeTrail = function(char) local tr = oldMake(char) TRAILS[tr] = true return tr end
RunService.Heartbeat:Connect(function()
	local t = os.clock()
	local camPos = cam.CFrame.Position
	local myOn = mine ~= nil and mine.char:GetAttribute("KairosOn") ~= nil
	for tr in pairs(TRAILS) do
		-- held while their owner is bursting, or while I am (time is stopped for me too); after that they go, oldest first
		local held = (tr.ownerOn and not tr.dead) or myOn
		if held then
			tr.releaseT = nil
		elseif not tr.releaseT then
			tr.releaseT = t
			tr.relFirst = math.huge
			for g in pairs(tr.live) do tr.relFirst = math.min(tr.relFirst, g.seq) end
		end
		local ownerRoot = tr.char:FindFirstChild("HumanoidRootPart")
		for g in pairs(tr.live) do
			if g.glitch then
				if t > g.dieAt then
					tr.live[g] = nil
					g.glitch = nil
					for _, gp in g.parts do gp.Transparency = 1 end
				end
				continue
			end
			local a = G.alpha + (G.alphaOld - G.alpha) * math.clamp((tr.n - g.seq) / G.taper, 0, 1)
			if tr.releaseT then
				local k = (t - tr.releaseT - (g.seq - tr.relFirst) * G.stagger) / G.fade
				if k >= 1 then
					tr.live[g] = nil
					a = 1
				elseif k > 0 then
					a = a + (1 - a) * k * k
				end
			end
			if g.at and a < 1 then
				local d = (g.at - camPos).Magnitude
				-- the ones near the camera (in third person they pile up right behind you) fade out of the way
				if d < 20 then a = a + (1 - a) * math.clamp(1 - (d - 5) / 15, 0, 0.97) end
				-- one still on top of its owner's body would tint it: it stays invisible until the body has moved off it
				local o = ownerRoot and (g.at - ownerRoot.Position).Magnitude or 99
				if o < 3.5 then a = 1 elseif o < 5.5 then a = a + (1 - a) * (1 - (o - 3.5) / 2) end
			end
			for _, gp in g.parts do gp.Transparency = a end
		end
		if tr.dead and next(tr.live) == nil then tr.folder:Destroy() TRAILS[tr] = nil end
	end

	-- my screen
	local set = mine
	hud.Visible = set ~= nil and not xrayOn
	if not set then
		if was.on or was.black then cc.Enabled, blur.Size = false, 0 muffle(false) end
		was.on, was.black = false, false
		if heartbeat then heartbeat:Destroy() heartbeat = nil end
		endIntroCamera()
		strainScreen(0, nil, nil, nil)
		return
	end
	local char = set.char
	if set.flash and not xrayOn then
		set.flash = false
		task.defer(playXray)
	end
	local on, intro, strain, blackT = stateOf(set)
	local sync = char:GetAttribute("KairosSync") or 100
	updateHud(sync, strain, on ~= nil, blackT ~= nil, char:GetAttribute("KairosBurns") or 0, char:GetAttribute("KairosPsycho") ~= nil)
	local heat = math.clamp((strain - D.STRAIN_WARN) / (D.BLACKOUT - D.STRAIN_WARN), 0, 1)

	-- burst on / off
	if on and not was.on then
		local function stopWorld()
			if not char:GetAttribute("KairosOn") then return end
			sfx(D.SOUNDS.on, 0.6)
			split()
			if heartbeat then heartbeat:Destroy() end
			heartbeat = sfx(D.SOUNDS.heartbeat, 0.6, 1, true)
			cc.Enabled = true
			cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = -0.45, 0.3, -0.9, Color3.new(1, 1, 1)
			TweenService:Create(cc, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { Brightness = -0.06, Contrast = 0.18, Saturation = -0.62, TintColor = Color3.fromRGB(150, 255, 220) }):Play()
			blur.Size = 6
			TweenService:Create(blur, TweenInfo.new(0.4), { Size = 1.5 }):Play()
			muffle(true)
		end
		if intro or char:GetAttribute("KairosPsycho") then
			stopWorld()
		else
			task.defer(playActivation, set)
			task.delay(D.ACT_WORLD, stopWorld)
		end
	elseif not on and was.on then
		sfx(D.SOUNDS.off, 0.6)
		if heartbeat and not blackT then heartbeat:Destroy() heartbeat = nil end
		TweenService:Create(cc, TweenInfo.new(0.4), { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }):Play()
		TweenService:Create(blur, TweenInfo.new(0.3), { Size = 0 }):Play()
		task.delay(0.42, function() if not char:GetAttribute("KairosOn") then cc.Enabled = false end end)
		muffle(false)
	end
	was.on = on ~= nil
	-- while on: the lens breathes, colour fringes shiver at the edges
	local tt = os.clock()
	if on and not intro then
		if not xrayOn then cam.FieldOfView = 80 + 1.6 * math.sin(tt * 2.2) end
		fringeR.BackgroundTransparency, fringeC.BackgroundTransparency = 0.82, 0.84
		fringeR.Position = UDim2.fromOffset(math.sin(tt * 37) * 3, 0)
		fringeC.Position = UDim2.fromOffset(-math.sin(tt * 41) * 3, 0)
	elseif not intro then
		if fringeR.BackgroundTransparency < 1 then cam.FieldOfView = 70 end
		fringeR.BackgroundTransparency, fringeC.BackgroundTransparency = 1, 1
	end
	-- strain: heat at the edges, tremors
	local hv = if heat > 0 then 0.72 + 0.2 * (1 - heat) + 0.06 * math.sin(tt * 9) else 1
	heatL.BackgroundTransparency, heatR.BackgroundTransparency = hv, hv
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.CameraOffset = if heat > 0 and not blackT then Vector3.new(math.noise(tt * 13, 1) * 0.12 * heat, math.noise(tt * 13, 2) * 0.12 * heat, 0) else Vector3.zero
	end
	local psy = char:GetAttribute("KairosPsycho")
	strainScreen(heat, psy, set, blackT)
	if psy and heartbeat then heartbeat.PlaybackSpeed = 1.7 end

	-- the blackout
	if blackT and not was.black then
		TweenService:Create(black, TweenInfo.new(0.25), { BackgroundTransparency = 0 }):Play()
		muffle(true)
		if heartbeat then heartbeat.PlaybackSpeed = 0.7 heartbeat.Volume = 0.9 end
		sfx(D.SOUNDS.thud, 0.7, 0.8)
	elseif not blackT and was.black then
		TweenService:Create(black, TweenInfo.new(0.9), { BackgroundTransparency = 1 }):Play()
		muffle(false)
		if heartbeat then heartbeat:Destroy() heartbeat = nil end
		sfx(D.SOUNDS.gasp, 0.6, 1)
	end
	was.black = blackT ~= nil

	-- the installation cutscene: camera and sound
	if intro then
		local it = now() - intro
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not was.intro then
			was.intro = true
			set.introHrp = hrp and hrp.CFrame
			set.cues = {}
			camSaved = true
			cam.CameraType = Enum.CameraType.Scriptable
			set.servo = sfx(D.SOUNDS.servo, 0.32, 1.2, true)
		end
		local base = set.introHrp
		if base then
			local function cue(name, at, fn) if it >= at and not set.cues[name] then set.cues[name] = true fn() end end
			for i = 1, D.COUNT do
				cue("seg" .. i, ASSEMBLE0 + (i - 1) * 0.14, function()
					sfx(D.SOUNDS.clank, 0.55, 0.9 + math.random() * 0.3)
					if i % 3 == 1 then sfx(D.SOUNDS.spark, 0.35, 1.3) end
				end)
			end
			cue("arch", ARCH, function()
				if set.servo then set.servo:Destroy() set.servo = nil end
				sfx(D.SOUNDS.gasp, 0.8, 0.85)
				split()
				task.delay(0.12, split)
				heartbeat = heartbeat or sfx(D.SOUNDS.heartbeat, 0.8, 1.6, true)
			end)
			cue("stop", STOP, function()
				sfx(D.SOUNDS.on, 0.7, 0.85)
				muffle(true)
				cc.Enabled = true
				cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = -0.5, 0.3, -1, Color3.new(1, 1, 1)
				TweenService:Create(cc, TweenInfo.new(0.6), { Brightness = -0.08, Contrast = 0.2, Saturation = -0.7, TintColor = Color3.fromRGB(150, 255, 220) }):Play()
				if heartbeat then heartbeat.PlaybackSpeed = 1 end
			end)
			-- camera: low behind the back following the segments down, close in for the arch, around to the front while time
			-- stops, then back behind the shoulder
			local cf
			if it < ARCH then
				local k = ss((it - ASSEMBLE0) / (ARCH - ASSEMBLE0))
				cf = CFrame.lookAt((base * CFrame.new(0.8, 1.1 - 1.4 * k, 3.2)).Position, (base * CFrame.new(0, 0.6 - 1.5 * k, 0.4)).Position)
			elseif it < STOP then
				local shake = Vector3.new(math.noise(it * 30, 1), math.noise(it * 30, 2), 0) * 0.15
				cf = CFrame.lookAt((base * CFrame.new(1.4, 0.9, 4.2)).Position + shake, (base * CFrame.new(0, 0.1, 0)).Position)
			elseif it < RISE then
				local k = ss((it - STOP) / (RISE - STOP))
				local a = rad(10 + 160 * k)
				cf = CFrame.lookAt((base * CFrame.new(math.sin(a) * 5.2, 0.4 + 0.6 * k, math.cos(a) * 5.2)).Position, (base * CFrame.new(0, 0.5, 0)).Position)
			else
				local k = ss((it - RISE) / (D.INTRO - RISE))
				local a = rad(170 + 190 * k)
				cf = CFrame.lookAt((base * CFrame.new(math.sin(a) * (5.2 + 4 * k), 1 + 1.6 * k, math.cos(a) * (5.2 + 4 * k))).Position, (base * CFrame.new(0, 0.8, 0)).Position)
			end
			cam.CFrame = cf
			cam.FieldOfView = 62
		end
	elseif was.intro then
		was.intro = false
		if set.servo then set.servo:Destroy() set.servo = nil end
		endIntroCamera()
	end
end)

-- ===================================================================== seen from outside (no burst of your own)
-- Someone else is bursting: your screen only gets a highlight at the edges and glitches (they move too fast to follow),
-- a crack of air when one goes past, and your own body all but stops.
local obsEdges = { edge("ObsL", D.COLORS.burst, 0), edge("ObsR", D.COLORS.burst, 180), edge("ObsT", Color3.fromRGB(0, 240, 255), 90), edge("ObsB", Color3.fromRGB(0, 240, 255), 270) }
local obsTag = Instance.new("TextLabel")
obsTag.AnchorPoint, obsTag.Position, obsTag.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 58), UDim2.fromOffset(330, 22)
obsTag.BackgroundColor3, obsTag.BackgroundTransparency, obsTag.BorderSizePixel = Color3.fromRGB(252, 238, 10), 1, 0
obsTag.FontFace, obsTag.TextSize, obsTag.TextColor3, obsTag.TextTransparency = Font.fromName("Michroma"), 12, Color3.fromRGB(8, 10, 12), 1
obsTag.Text = "// MOTION UNTRACKABLE //"
obsTag.Parent = gui
local obsA, passed, frozenTracks = 0, {}, setmetatable({}, { __mode = "k" })
local function glitchBar()
	local f = Instance.new("Frame")
	f.Position = UDim2.new(math.random() * 0.4, 0, math.random(), 0)
	f.Size = UDim2.new(0.25 + math.random() * 0.6, 0, 0, math.random(2, 9))
	f.BackgroundColor3 = if math.random() < 0.5 then Color3.fromRGB(0, 240, 255) else Color3.fromRGB(255, 42, 120)
	f.BackgroundTransparency, f.BorderSizePixel, f.ZIndex = 0.55, 0, 25
	f.Parent = gui
	Debris:AddItem(f, 0.05 + math.random() * 0.06)
end
RunService.RenderStepped:Connect(function(dt)
	local myOn = mine ~= nil and mine.char:GetAttribute("KairosOn") ~= nil
	local other, near, psyOther = false, math.huge, false
	local myHrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	for char, set in SETS do
		if set ~= mine and char:GetAttribute("KairosOn") then
			other = true
			if char:GetAttribute("KairosPsycho") then psyOther = true end
			local h = char:FindFirstChild("HumanoidRootPart")
			if h and myHrp then
				local d = (h.Position - myHrp.Position).Magnitude
				near = math.min(near, d)
				if d < 14 and not passed[char] and not myOn then
					passed[char] = true
					split()
					sfx(D.SOUNDS.off, 0.45, 1.7)
				elseif d > 22 then
					passed[char] = nil
				end
			end
		end
	end
	local want = if other and not myOn then 1 else 0
	obsA += (want - obsA) * (1 - math.exp(-6 * dt))
	local tt = os.clock()
	for i, f in obsEdges do f.BackgroundTransparency = 1 - obsA * (0.42 + 0.12 * math.sin(tt * 5 + i)) end
	obsTag.Text = if psyOther then "!! CYBERPSYCHO !!" else "// MOTION UNTRACKABLE //"
	obsTag.BackgroundColor3 = if psyOther then Color3.fromRGB(255, 42, 77) else Color3.fromRGB(252, 238, 10)
	obsTag.BackgroundTransparency = if obsA > 0.5 and (tt * 3) % 1 < 0.7 then 0 else 1
	obsTag.TextTransparency = obsTag.BackgroundTransparency
	if obsA > 0.5 and math.random() < dt * (1.5 + 14 * math.clamp(1 - near / 50, 0, 1)) then glitchBar() end
	-- your own body all but stops while someone else bursts
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	local an = hum and hum:FindFirstChildOfClass("Animator")
	if an then
		local frozen = other and not myOn
		for _, tk in an:GetPlayingAnimationTracks() do
			if frozen and not frozenTracks[tk] then
				frozenTracks[tk] = true
				tk:AdjustSpeed(0.06)
			elseif not frozen and frozenTracks[tk] then
				frozenTracks[tk] = nil
				tk:AdjustSpeed(1)
			end
		end
	end
end)
