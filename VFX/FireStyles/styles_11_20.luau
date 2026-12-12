
-- ================================================================== STYLES 11-20 (2026-11-21): ten completely different looks
local FIRE_MESHES = RS.EmberGauntlets.Fire3D:WaitForChild("FireMeshes")
local function neon(shape, color, size, parent)
	local p = Instance.new("Part"); p.Shape = shape or Enum.PartType.Block; p.Material = Enum.Material.Neon; p.Color = color; p.Size = size
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = parent or fx
	return p
end
local function beamBetween(parent, a0, a1, w, color, bright, tex)
	local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 1
	b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = bright or 3; b.Color = CS(color); b.Width0 = w; b.Width1 = w
	if tex then b.Texture = tex; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 1; b.TextureSpeed = 2 end
	b.Parent = parent
	return b
end
local function forearm(S, side)              -- elbow + wrist points of a posed dummy arm
	local la = S.arm[side]
	return la.Position + la.CFrame.UpVector * la.Size.Y * 0.5, la.Position - la.CFrame.UpVector * la.Size.Y * 0.5
end

-- 11 FIRE WISPS: little fire spirits looping round each fist, each shedding a short flame tail (particles, no Trail)
STYLES[11] = {
	start = function(S)
		local made, wisps = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			for k = 1, 4 do
				local c = carrier(CFrame.new(S.fist(side)))
				local a = attach(c)
				emitter(a, { Texture = T.glow, Rate = 20, Lifetime = NumberRange.new(0.12), LockedToPart = true, Brightness = 4,
					Color = CS(Color3.fromRGB(255, 245, 220)), Size = NS({ 0, 0.55, 1, 0.45 }), Transparency = NS({ 0, 0.1, 1, 1 }) })
				emitter(a, { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
					FlipbookFramerate = NumberRange.new(24), FlipbookStartRandom = true, Rate = 45, Lifetime = NumberRange.new(0.25, 0.35), Speed = NumberRange.new(0),
					LightEmission = 0.9, Brightness = 2, Size = NS({ 0, 0.45, 1, 0.05 }), Transparency = NS({ 0, 0.1, 1, 1 }) })
				table.insert(made, c); table.insert(wisps, { c = c, side = side, k = k, ph = math.random() * 6 })
			end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, w in ipairs(wisps) do
				local a = t * (1.6 + w.k * 0.25) + w.ph
				local r = 0.9 + 0.35 * math.sin(t * 1.7 + w.k)
				local off = V(math.cos(a) * r, 0.6 * math.sin(a * 2 + w.k) + 0.4, math.sin(a) * r)
				w.c.CFrame = CFrame.new(S.fist(w.side) + off)
			end
		end)
		S.wisps = wisps
		return function() conn:Disconnect(); S.wisps = nil; for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local tgt = S.fist("R") + S.look * 6 + V(0, 0.5, 0)
		for k = 1, 4 do
			task.delay(k * 0.06, function()
				local from = S.fist("R")
				local h = carrier(CFrame.new(from))
				emitter(attach(h), { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
					Rate = 80, Lifetime = NumberRange.new(0.2), LightEmission = 0.9, Brightness = 2, Size = NS({ 0, 0.5, 1, 0.05 }) })
				local side = S.right * ((k % 2 == 0) and 1 or -1) * 1.5
				animate(0.3, function(x)
					local p = from:Lerp(tgt, x) + side * math.sin(x * math.pi) + V(0, math.sin(x * math.pi) * 0.8, 0)
					h.CFrame = CFrame.new(p)
				end, function() glowFlash(tgt, 2.4, CORE, 0.12); task.delay(0.3, function() h:Destroy() end) end)
			end)
		end
	end,
}

-- 12 PHOENIX FEATHERS: long flame feathers fan back off each forearm like a wing and beat slowly
STYLES[12] = {
	start = function(S)
		local made, feathers = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); table.insert(made, h)
			for k = 1, 5 do
				local a0, a1 = attach(h), attach(h)
				local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 12
				b.Texture = T.firestrip; b.TextureMode = Enum.TextureMode.Stretch; b.TextureSpeed = 1.5
				b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2.4
				b.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 220)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 190, 80)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 30)) })
				b.Transparency = NS({ 0, 0.2, 0.7, 0.15, 1, 1 })
				b.Width0 = 0.18; b.Width1 = 0.55; b.Parent = h
				table.insert(feathers, { a0 = a0, a1 = a1, b = b, side = side, k = k })
			end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, f in ipairs(feathers) do
				local elbow, wrist = forearm(S, f.side)
				local base = wrist:Lerp(elbow, (f.k - 1) / 5)
				local out = (f.side == "R" and S.right or -S.right)
				local beat = 0.25 * math.sin(t * 2.4)
				local ang = (f.k - 3) * 0.32
				local dir = (out * (0.7 + beat) + V(0, 0.55 + ang, 0) - S.look * 0.6).Unit
				local L = 2.2 - math.abs(f.k - 3) * 0.3 + (S.flare or 0)
				f.a0.WorldCFrame = CFrame.lookAt(base, base + V(0, 1, 0)); f.a1.WorldCFrame = CFrame.lookAt(base + dir * L, base + dir * L + V(0, 1, 0))
				f.b.CurveSize0 = L * 0.25; f.b.CurveSize1 = -L * 0.15
				f.b.Width1 = 0.55 + (S.flare or 0) * 0.3
			end
		end)
		return function() conn:Disconnect(); for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		animate(0.6, function(x) S.flare = 1.4 * math.sin(x * math.pi) end, function() S.flare = 0 end)
		local p = S.fist("R")
		local h = carrier(CFrame.new(p))
		local e = emitter(attach(h), { Texture = T.crescent, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(-90),
			Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(10, 18), Drag = 3, SpreadAngle = Vector2.new(70, 70), Acceleration = V(0, 4, 0),
			EmissionDirection = Enum.NormalId.Top, Color = CS(Color3.fromRGB(255, 210, 110), ORANGE), Brightness = 3, Size = NS({ 0, 0.8, 1, 0.4 }),
			Transparency = NS({ 0, 0, 0.7, 0.3, 1, 1 }) })
		e:Emit(10)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 13 PLASMA ARC: fire-lightning crackling between the knuckles and the forearm (re-shaped every few frames)
local function arcPoints(a, b, n, jitter)
	local pts = { a }
	local d = b - a
	local u = d:Cross(Vector3.yAxis); if u.Magnitude < 0.05 then u = d:Cross(Vector3.xAxis) end; u = u.Unit
	local v = d:Cross(u).Unit
	for i = 1, n - 1 do
		local t = i / n
		table.insert(pts, a + d * t + (u * (math.random() - 0.5) + v * (math.random() - 0.5)) * jitter * math.sin(t * math.pi) * 2)
	end
	table.insert(pts, b)
	return pts
end
STYLES[13] = {
	start = function(S)
		local made, arcs = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); table.insert(made, h)
			emitter(attach(h), { Texture = T.glow, Rate = 10, Lifetime = NumberRange.new(0.1, 0.16), Brightness = 4, LockedToPart = true,
				Color = CS(Color3.fromRGB(255, 200, 230)), Size = NS({ 0, 1.2, 1, 1.5 }), Transparency = NS({ 0, 0.3, 1, 1 }) })
			light(h, Color3.fromRGB(255, 140, 170), 8, 1.5)
			for k = 1, 3 do
				local atts = {}
				for i = 1, 6 do atts[i] = attach(h) end
				local bs = {}
				for i = 1, 5 do
					table.insert(bs, beamBetween(h, atts[i], atts[i + 1], 0.07, Color3.fromRGB(255, 245, 250), 4))
					local g = beamBetween(h, atts[i], atts[i + 1], 0.32, Color3.fromRGB(255, 110, 120), 2); g.ZOffset = -0.2
					g.Transparency = NumberSequence.new(0.35)
					table.insert(bs, g)
				end
				table.insert(arcs, { atts = atts, bs = bs, side = side, k = k, next = 0 })
			end
		end
		local conn = RunService.RenderStepped:Connect(function()
			local now = os.clock()
			for _, a in ipairs(arcs) do
				if now > a.next then
					a.next = now + 0.05 + math.random() * 0.06
					local elbow, wrist = forearm(S, a.side)
					local from = S.fist(a.side) + V((math.random() - 0.5) * 0.6, (math.random() - 0.3) * 0.5, (math.random() - 0.5) * 0.6)
					local to = wrist:Lerp(elbow, 0.3 + math.random() * 0.8) + V((math.random() - 0.5) * 0.8, 0, (math.random() - 0.5) * 0.8)
					local pts = arcPoints(from, to, 5, 0.35)
					for i, att in ipairs(a.atts) do att.WorldPosition = pts[i] end
					local on = math.random() < 0.8
					for _, b in ipairs(a.bs) do b.Enabled = on end
				end
			end
		end)
		return function() conn:Disconnect(); for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local from = S.fist("R"); local to = from + S.look * 7
		local h = carrier(CFrame.new(from))
		local atts = {}
		for i = 1, 9 do atts[i] = attach(h) end
		local bs = {}
		for i = 1, 8 do
			table.insert(bs, beamBetween(h, atts[i], atts[i + 1], 0.14, Color3.fromRGB(255, 245, 250), 4))
			local g = beamBetween(h, atts[i], atts[i + 1], 0.6, Color3.fromRGB(255, 110, 120), 2); g.ZOffset = -0.2; table.insert(bs, g)
		end
		local nextT = 0
		animate(0.35, function(x)
			if os.clock() > nextT then
				nextT = os.clock() + 0.04
				local pts = arcPoints(from, to, 8, 0.7)
				for i, a in ipairs(atts) do a.WorldPosition = pts[i] end
			end
			for _, b in ipairs(bs) do b.Transparency = NumberSequence.new(x) end
		end, function() h:Destroy() end)
		glowFlash(to, 3, Color3.fromRGB(255, 220, 235), 0.12)
	end,
}

-- 14 SOLAR CORONA: a small sun held in each fist, with prominence loops arcing off its surface
STYLES[14] = {
	start = function(S)
		local made, loops, suns = {}, {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local c = S.fist(side) + S.look * 0.6
			local core = neon(Enum.PartType.Ball, Color3.fromRGB(255, 250, 225), Vector3.one * 0.75)
			local shell = neon(Enum.PartType.Ball, Color3.fromRGB(255, 150, 30), Vector3.one * 1.15); shell.Material = Enum.Material.ForceField
			core.CFrame = CFrame.new(c); shell.CFrame = CFrame.new(c)
			local h = carrier(CFrame.new(c))
			emitter(attach(h), { Texture = T.glow, Rate = 8, Lifetime = NumberRange.new(0.4, 0.5), Brightness = 2.5, LockedToPart = true,
				Color = CS(Color3.fromRGB(255, 190, 80)), Size = NS({ 0, 2.6, 1, 3 }), Transparency = NS({ 0, 0.55, 1, 1 }) })
			light(h, Color3.fromRGB(255, 170, 70), 10, 1.4)
			table.insert(made, core); table.insert(made, shell); table.insert(made, h)
			table.insert(suns, { core = core, shell = shell, c = c })
			for k = 1, 4 do
				local a0, a1 = attach(h), attach(h)
				local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 14
				b.Texture = T.firestrip; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 0.8; b.TextureSpeed = 1.6
				b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2.6; b.Color = CS(Color3.fromRGB(255, 220, 140), Color3.fromRGB(255, 140, 40))
				b.Width0 = 0.14; b.Width1 = 0.14; b.Parent = h
				table.insert(loops, { a0 = a0, a1 = a1, b = b, c = c, k = k, ph = math.random() * 6 })
			end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, s in ipairs(suns) do
				local p = 1 + 0.05 * math.sin(t * 9)
				s.core.Size = Vector3.one * 0.75 * p; s.shell.Size = Vector3.one * 1.15 * (2 - p)
			end
			for _, l in ipairs(loops) do
				local a = l.ph + t * 0.6 + l.k * 1.6
				local n = V(math.cos(a), math.sin(a * 1.3) * 0.8, math.sin(a)).Unit
				local side = n:Cross(Vector3.yAxis); if side.Magnitude < 0.1 then side = Vector3.xAxis end; side = side.Unit
				local p0 = l.c + (n + side * 0.45).Unit * 0.5; local p1 = l.c + (n - side * 0.45).Unit * 0.5
				local rise = 1.1 + 0.4 * math.sin(t * 2 + l.k)
				local function cf(p) local z = n:Cross(side); return CFrame.fromMatrix(p, n, side, z) end
				l.a0.WorldCFrame = cf(p0); l.a1.WorldCFrame = cf(p1)
				l.b.CurveSize0 = rise; l.b.CurveSize1 = -rise
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S)
		local c = S.fist("R") + S.look * 0.6
		ringFlash(c, S.look, 5, Color3.fromRGB(255, 190, 80), 0.4)
		glowFlash(c, 4.5, Color3.fromRGB(255, 250, 230), 0.15)
		local h = carrier(CFrame.new(c))
		local e = emitter(attach(h), { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90),
			Lifetime = NumberRange.new(0.3, 0.5), Speed = NumberRange.new(14, 22), Drag = 4, SpreadAngle = Vector2.new(180, 180), Brightness = 3,
			Color = CS(GOLD, ORANGE), Size = NS({ 0, 0.35, 1, 0 }) })
		e:Emit(24)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 15 FIRE LOTUS: flame-tongue petals (Fire3D's FireLick mesh) open round each fist like a flower, two rings, turning slowly
STYLES[15] = {
	start = function(S)
		local made, petals = {}, {}
		local lick = FIRE_MESHES:FindFirstChild("FireLick")
		for _, side in ipairs({ "L", "R" }) do
			for ring = 1, 2 do
				for k = 1, 7 do
					local p = lick:Clone(); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
					p.Material = Enum.Material.Neon
					p.Color = ring == 1 and Color3.fromRGB(255, 150, 40) or Color3.fromRGB(255, 240, 200)
					p.Transparency = ring == 1 and 0.35 or 0.1
					p.Parent = fx
					table.insert(made, p)
					table.insert(petals, { p = p, side = side, ring = ring, k = k, base = lick.Size })
				end
			end
			local h = carrier(CFrame.new(S.fist(side))); light(h, Color3.fromRGB(255, 160, 60), 8, 1.2); table.insert(made, h)
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, q in ipairs(petals) do
				local c = S.fist(q.side) + V(0, -0.1, 0)
				local az = q.k / 7 * math.pi * 2 + t * (q.ring == 1 and 0.5 or -0.7) + (q.ring - 1) * 0.45
				local open = (q.ring == 1 and 58 or 32) + 8 * math.sin(t * 2.2 + q.k) + (S.bloom or 0) * 40
				local H = (q.ring == 1 and 1.5 or 1.0) * (1 + (S.bloom or 0) * 0.5)
				local k = H / q.base.Y
				q.p.Size = q.base * k
				q.p.CFrame = CFrame.new(c) * CFrame.Angles(0, az, 0) * CFrame.Angles(math.rad(open), 0, 0) * CFrame.new(0, q.p.Size.Y / 2, 0)
				q.p.Transparency = (q.ring == 1 and 0.35 or 0.1) + (S.bloom or 0) * 0.5
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S)
		animate(0.6, function(x) S.bloom = math.sin(x * math.pi) end, function() S.bloom = 0 end)
		glowFlash(S.fist("R"), 3.5, CORE, 0.14)
	end,
}

-- 16 BLACK FLAME: dark (non-additive) flames with a crimson burning edge
STYLES[16] = {
	start = function(S)
		local made = {}
		for _, side in ipairs({ "L", "R" }) do
			local c = carrier(CFrame.new(S.fist(side))); local a = attach(c)
			local common = { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				FlipbookFramerate = NumberRange.new(20), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Rate = 26, Lifetime = NumberRange.new(0.45, 0.65), Speed = NumberRange.new(1.5, 2.8), EmissionDirection = Enum.NormalId.Top,
				SpreadAngle = Vector2.new(10, 10), Rotation = NumberRange.new(-8, 8) }
			local rim = table.clone(common)
			rim.LightEmission = 1; rim.Brightness = 3; rim.Color = CS(Color3.fromRGB(255, 50, 30), Color3.fromRGB(160, 10, 20)); rim.ZOffset = -0.3
			rim.Size = NS({ 0, 0.9, 0.3, 1.75, 1, 0.6 }); rim.Transparency = NS({ 0, 1, 0.1, 0.1, 0.8, 0.3, 1, 1 })
			emitter(a, rim)
			local body = table.clone(common)
			body.LightEmission = 0; body.Brightness = 1; body.Color = CS(Color3.fromRGB(14, 8, 12)); body.ZOffset = 0.2
			body.Size = NS({ 0, 0.75, 0.3, 1.5, 1, 0.5 }); body.Transparency = NS({ 0, 1, 0.1, 0.05, 0.8, 0.2, 1, 1 })
			emitter(a, body)
			emitter(a, { Texture = T.streak, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90), Rate = 5,
				Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(35, 35), EmissionDirection = Enum.NormalId.Top,
				Brightness = 3, Color = CS(Color3.fromRGB(255, 60, 40)), Size = NS({ 0, 0.18, 1, 0 }) })
			light(c, Color3.fromRGB(200, 30, 30), 8, 1)
			table.insert(made, c)
		end
		return function() for _, c in ipairs(made) do c:Destroy() end end
	end,
	demo = function(S)
		local p = S.fist("R") + S.look * 1.5
		local h = carrier(CFrame.new(p)); local a = attach(h)
		local rim = emitter(a, { Texture = T.pewburst, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.45, 0.55), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(180, 180), Drag = 5, Brightness = 3, ZOffset = -0.3,
			Color = CS(Color3.fromRGB(255, 50, 30)), Size = NS({ 0, 1.6, 1, 2.2 }) })
		local body = emitter(a, { Texture = T.pewburst, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			Lifetime = NumberRange.new(0.45, 0.55), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(180, 180), Drag = 5, LightEmission = 0, Brightness = 1,
			Color = CS(Color3.fromRGB(14, 8, 12)), Size = NS({ 0, 1.35, 1, 1.9 }) })
		rim:Emit(5); body:Emit(5)
		ringFlash(p, S.look, 3.5, Color3.fromRGB(255, 40, 30), 0.3)
		task.delay(1, function() h:Destroy() end)
	end,
}

-- 17 VOXEL FIRE: retro fire built from glowing cubes that rise, spin, shrink and cool white -> gold -> orange -> red
local VOX = { Color3.fromRGB(255, 250, 225), Color3.fromRGB(255, 220, 100), Color3.fromRGB(255, 150, 40), Color3.fromRGB(230, 60, 20) }
local function voxCol(x)
	local f = math.clamp(x, 0, 0.999) * 3
	local i = math.floor(f) + 1
	return VOX[i]:Lerp(VOX[i + 1], f - (i - 1))
end
STYLES[17] = {
	start = function(S)
		local alive, made = true, {}
		local cubes = {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); light(h, Color3.fromRGB(255, 160, 60), 8, 1.2); table.insert(made, h)
			task.spawn(function()
				while alive do
					local p = neon(Enum.PartType.Block, VOX[1], Vector3.one * (0.22 + math.random() * 0.16))
					table.insert(cubes, { p = p, t = 0, life = 0.55 + math.random() * 0.3, pos = S.fist(side) + V((math.random() - 0.5) * 0.7, -0.2, (math.random() - 0.5) * 0.7),
						vel = V((math.random() - 0.5) * 0.8, 2.6 + math.random() * 1.6, (math.random() - 0.5) * 0.8), s0 = p.Size.X, spin = V(math.random(), math.random(), math.random()) * 4 })
					task.wait(0.035)
				end
			end)
		end
		local conn = RunService.RenderStepped:Connect(function(dt)
			for i = #cubes, 1, -1 do
				local c = cubes[i]
				c.t += dt
				local x = c.t / c.life
				if x >= 1 then c.p:Destroy(); table.remove(cubes, i)
				else
					c.pos += c.vel * dt
					local s = c.s0 * (1 - x * 0.85)
					c.p.Size = Vector3.one * s
					c.p.CFrame = CFrame.new(c.pos) * CFrame.Angles(c.spin.X * c.t, c.spin.Y * c.t, c.spin.Z * c.t)
					c.p.Color = voxCol(x)
				end
			end
		end)
		S.voxBurst = function(p, n)
			for k = 1, n do
				local q = neon(Enum.PartType.Block, VOX[1], Vector3.one * (0.3 + math.random() * 0.25))
				local d = (S.look * 1.2 + V(math.random() - 0.5, math.random() - 0.2, math.random() - 0.5) * 2).Unit
				table.insert(cubes, { p = q, t = 0, life = 0.5 + math.random() * 0.3, pos = p, vel = d * (8 + math.random() * 8), s0 = q.Size.X, spin = V(math.random(), math.random(), math.random()) * 8 })
			end
		end
		return function() alive = false; conn:Disconnect(); S.voxBurst = nil; for _, c in ipairs(cubes) do c.p:Destroy() end; for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S) if S.voxBurst then S.voxBurst(S.fist("R") + S.look * 0.8, 36); glowFlash(S.fist("R") + S.look, 2.5, CORE, 0.1) end end,
}

-- 18 FLAME VORTEX: a mini fire tornado standing on each fist (three helix strands widening upward + rising flames)
STYLES[18] = {
	start = function(S)
		local made, strands = {}, {}
		local SEG = 10
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); table.insert(made, h)
			for k = 1, 3 do
				local atts = {}
				for i = 0, SEG do atts[i] = attach(h) end
				local bs = {}
				for i = 0, SEG - 1 do
					local b = beamBetween(h, atts[i], atts[i + 1], 0.2, Color3.fromRGB(255, 200, 90), 2.5, T.firestrip)
					b.Segments = 2; b.Color = CS(Color3.fromRGB(255, 235, 170):Lerp(Color3.fromRGB(255, 110, 30), i / SEG))
					b.Width0 = 0.12 + 0.2 * i / SEG; b.Width1 = 0.12 + 0.2 * (i + 1) / SEG
					b.Transparency = NumberSequence.new(i / SEG * 0.7)
					table.insert(bs, b)
				end
				table.insert(strands, { atts = atts, side = side, k = k })
			end
			local box = carrier(CFrame.new(S.fist(side) + V(0, 1.1, 0)), V(0.7, 2, 0.7))
			emitter(box, { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				FlipbookStartRandom = true, Shape = Enum.ParticleEmitterShape.Box, Rate = 18, Lifetime = NumberRange.new(0.3, 0.45), Speed = NumberRange.new(2, 3.5),
				EmissionDirection = Enum.NormalId.Top, LightEmission = 0.9, Brightness = 2, Size = NS({ 0, 0.4, 0.4, 0.7, 1, 0.2 }), Transparency = NS({ 0, 0.3, 1, 1 }) })
			table.insert(made, box)
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			local grow = 1 + (S.surge or 0)
			for _, s in ipairs(strands) do
				local c = S.fist(s.side)
				for i = 0, SEG do
					local f = i / SEG
					local a = t * 7 + s.k * 2.094 + f * 7
					local r = (0.25 + 1.0 * f) * grow
					s.atts[i].WorldPosition = c + V(math.cos(a) * r, f * 3 * grow, math.sin(a) * r)
				end
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S) animate(0.8, function(x) S.surge = math.sin(x * math.pi) * 1.0 end, function() S.surge = 0 end) end,
}

-- 19 FIREFLY SWARM: no flames at all - a swarm of glowing embers circling and blinking round each glove
STYLES[19] = {
	start = function(S)
		local made, flies = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); light(h, Color3.fromRGB(255, 170, 60), 7, 0.8); table.insert(made, h)
			emitter(attach(h), { Texture = T.glow, Rate = 5, Lifetime = NumberRange.new(0.6, 0.8), Brightness = 1.5, LockedToPart = true,
				Color = CS(Color3.fromRGB(255, 180, 80)), Size = NS({ 0, 2.4, 1, 2.6 }), Transparency = NS({ 0, 0.8, 1, 1 }) })
			for k = 1, 22 do
				local p = neon(Enum.PartType.Ball, Color3.fromRGB(255, 200, 90), Vector3.one * (0.07 + math.random() * 0.06))
				table.insert(made, p)
				table.insert(flies, { p = p, side = side, r = 0.7 + math.random() * 1.1, sp = (0.8 + math.random() * 1.6) * (math.random() < 0.5 and -1 or 1),
					tilt = math.random() * math.pi, ph = math.random() * 6, blink = 3 + math.random() * 6, h = (math.random() - 0.3) * 1.4 })
			end
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			for _, f in ipairs(flies) do
				local a = f.ph + t * f.sp
				local r = f.r * (1 + 0.15 * math.sin(t * 1.3 + f.ph))
				local off = CFrame.Angles(f.tilt, 0, 0):VectorToWorldSpace(V(math.cos(a) * r, 0, math.sin(a) * r)) + V(0, f.h + 0.2 * math.sin(t * 2 + f.ph), 0)
				local pos = S.fist(f.side) + off + S.look * ((S.dart or 0) * 5 * (0.6 + 0.4 * math.sin(f.ph)))
				f.p.CFrame = CFrame.new(pos)
				f.p.Transparency = 0.15 + 0.7 * (0.5 + 0.5 * math.sin(t * f.blink + f.ph)) ^ 4
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S) animate(0.9, function(x) S.dart = math.sin(x * math.pi) end, function() S.dart = 0 end) end,
}

-- 20 RUNE CIRCLE: a spinning fire magic circle (two rings + a hexagram of fire lines) under each fist, flames rising off its rim
STYLES[20] = {
	start = function(S)
		local made, circles = {}, {}
		for _, side in ipairs({ "L", "R" }) do
			local h = carrier(CFrame.new(S.fist(side))); table.insert(made, h)
			local outer, ob = ringBeams(h); local inner, ib = ringBeams(h)
			for _, b in ipairs(ob) do b.Width0 = 0.1; b.Width1 = 0.1 end
			for _, b in ipairs(ib) do b.Width0 = 0.07; b.Width1 = 0.07 end
			local tri = {}
			for i = 1, 6 do tri[i] = attach(h) end
			local lines = {}
			for i = 1, 6 do
				local b = beamBetween(h, tri[i], tri[(i + 1) % 6 + 1], 0.06, Color3.fromRGB(255, 210, 120), 3)     -- i -> i+2: a hexagram
				table.insert(lines, b)
			end
			local rim = carrier(CFrame.new(S.fist(side) - V(0, 0.75, 0)), V(2.4, 0.1, 2.4))
			emitter(rim, { Texture = T.pewflame, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				FlipbookStartRandom = true, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				Rate = 14, Lifetime = NumberRange.new(0.3, 0.45), Speed = NumberRange.new(1, 2), EmissionDirection = Enum.NormalId.Top,
				LightEmission = 0.9, Brightness = 2, Size = NS({ 0, 0.25, 0.4, 0.45, 1, 0.1 }) })
			light(h, Color3.fromRGB(255, 160, 60), 8, 1.2)
			table.insert(made, rim)
			table.insert(circles, { outer = outer, inner = inner, tri = tri, side = side })
		end
		local t0 = os.clock()
		local conn = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			local s = 1 + (S.flash or 0) * 2
			for _, c in ipairs(circles) do
				local cen = S.fist(c.side) - V(0, 0.75, 0)
				local R = CFrame.Angles(0, t * 0.8, 0)
				c.outer(cen, R.RightVector, R.LookVector, 1.2 * s)
				local R2 = CFrame.Angles(0, -t * 1.3, 0)
				c.inner(cen, R2.RightVector, R2.LookVector, 0.85 * s)
				for i = 1, 6 do
					local a = t * 0.8 + i / 6 * math.pi * 2
					c.tri[i].WorldPosition = cen + V(math.cos(a), 0, math.sin(a)) * 0.85 * s
				end
			end
		end)
		return function() conn:Disconnect(); for _, m in ipairs(made) do m:Destroy() end end
	end,
	demo = function(S)
		animate(0.7, function(x) S.flash = math.sin(x * math.pi) end, function() S.flash = 0 end)
		glowFlash(S.fist("R") - V(0, 0.75, 0), 3, CORE, 0.12)
	end,
}

