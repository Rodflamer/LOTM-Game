-- Fire3D (ModuleScript, ReplicatedStorage.EmberGauntlets.Fire3D), 2026-11-21: REAL 3D fire from Blender meshes
-- (VFX/Fire3D/make_fire3d.py), animated on the client like the ice stomp formation. Reference: the user's stylised
-- fire (white-hot core, orange rim, curled flame bits breaking away, sparks) + a toon fire blob (glowing core, drops).
--   body   3 nested Neon flame meshes (orange shell / gold / white-hot core), each turning and breathing at its own rate
--   licks  thin tongues that rise out of the body, stretch, cool white -> gold -> orange and die
--   curls  curled flame petals that break off the top and tumble up, shrinking
--   drops  small teardrops that detach upward
--   sparks particle specks rising off it; a warm PointLight
-- API: local f = Fire3D.new(attachmentOrPart, height, getBase?); f:SetVisible(bool); f:SetHeight(h); f:Destroy()
--   widthK (optional) widens the body (hand fires wrap a glove wider than a flame)
--   getBase (optional) returns the world position of the flame's base each frame (e.g. just off the palm)
-- (see the bottom for M.burst / M.jet: one-shot and streaming 3D fire for the moves)
-- Fire always burns world-UP from the attachment (it does not tip over with the hand).
local RunService = game:GetService("RunService")
local M = {}
local MESH = script:WaitForChild("FireMeshes")
local C = {
	outer = Color3.fromRGB(255, 110, 24), mid = Color3.fromRGB(255, 196, 70), core = Color3.fromRGB(255, 248, 225),
}
local folder = workspace:FindFirstChild("Fire3DFX") or Instance.new("Folder")
folder.Name = "Fire3DFX"; folder.Parent = workspace

local BASE = {}            -- mesh name -> base size (studs) as imported
for _, p in ipairs(MESH:GetChildren()) do if p:IsA("BasePart") then BASE[p.Name] = p.Size end end

local function part(name, color, transp)
	local p = MESH[name]:Clone()
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Material = Enum.Material.Neon; p.Color = color; p.Transparency = transp
	p.Parent = folder
	return p
end
local function lerpC(a, b, t) return a:Lerp(b, math.clamp(t, 0, 1)) end
-- place a mesh whose BASE sits at `base` (meshes are centred on their bounds, so lift by half the height)
local function placeAtBase(p, baseCF, size)
	p.Size = size
	p.CFrame = baseCF * CFrame.new(0, size.Y / 2, 0)
end

local fires = {}

function M.new(adornee, height, getBase, widthK)
	local f = { a = adornee, getBase = getBase, wk = widthK or 1, h = height or 1.2, visible = true, t0 = os.clock(), shells = {}, bits = {}, acc = { lick = 0, curl = 0, drop = 0 } }
	f.C = C
	local spec = {
		{ "FireBodyA", "outer", 0.5, 1.0, 0.9, 0 },          -- see-through shells so the white-hot core glows through
		{ "FireBodyB", "mid", 0.28, 0.74, -1.3, 1.7 },
		{ "FireBodyA", "core", 0.0, 0.46, 2.1, 3.1 },
	}
	for i, s in ipairs(spec) do
		local p = part(s[1], C[s[2]], s[3])
		table.insert(f.shells, { p = p, name = s[1], k = s[4], spin = s[5], yaw0 = s[6], base = s[3], i = i, ck = s[2] })
	end
	-- sparks + light on a small carrier part
	local carrier = Instance.new("Part"); carrier.Anchored = true; carrier.CanCollide = false; carrier.CanQuery = false; carrier.CanTouch = false
	carrier.Transparency = 1; carrier.Size = Vector3.one * 0.1; carrier.Parent = folder
	local at = Instance.new("Attachment"); at.Parent = carrier
	local sp = Instance.new("ParticleEmitter")
	sp.Texture = "rbxassetid://118734239312179"; sp.LightEmission = 1; sp.LightInfluence = 0; sp.Brightness = 3
	sp.Rate = 10; sp.Lifetime = NumberRange.new(0.5, 0.9); sp.SpreadAngle = Vector2.new(30, 30)
	sp.Acceleration = Vector3.new(0, 2, 0); sp.Drag = 1
	sp.Color = ColorSequence.new(Color3.fromRGB(255, 200, 90), Color3.fromRGB(255, 90, 20))
	sp.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 1) })
	sp.Parent = at
	local light = Instance.new("PointLight"); light.Color = Color3.fromRGB(255, 150, 60); light.Shadows = false; light.Parent = at
	f.carrier, f.sparks, f.light = carrier, sp, light

	function f:SetHeight(h)
		self.h = h
		self.sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.07 * h), NumberSequenceKeypoint.new(1, 0) })
		self.sparks.Speed = NumberRange.new(h * 0.8, h * 1.8)
		self.light.Range = h * 5; self.light.Brightness = 1.6
	end
	-- palette = { outer, mid, core } Color3s (nil = the default gold fire). Ultimate Dying Will burns deeper + purer.
	function f:SetPalette(pal)
		self.C = pal or C
		for _, s in ipairs(self.shells) do s.p.Color = self.C[s.ck] end
		self.sparks.Color = ColorSequence.new(self.C.mid, self.C.outer)
		self.light.Color = self.C.mid
	end
	function f:SetVisible(v)
		if self.visible == v then return end
		self.visible = v
		for _, s in ipairs(self.shells) do s.p.Transparency = v and s.base or 1 end
		self.sparks.Enabled = v; self.light.Enabled = v
	end
	function f:Destroy()
		fires[self] = nil
		for _, s in ipairs(self.shells) do s.p:Destroy() end
		for _, b in ipairs(self.bits) do b.p:Destroy() end
		self.carrier:Destroy()
	end
	f:SetHeight(f.h)
	fires[f] = true
	return f
end

local function baseCFrame(a)
	local pos = a:IsA("Attachment") and a.WorldPosition or a.Position
	return CFrame.new(pos)
end

local function spawnBit(f, kind, baseCF)
	local C = f.C or C
	local h = f.h
	local b = { kind = kind, t = 0 }
	if kind == "lick" then
		b.p = part("FireLick", C.core, 0)
		b.life = 0.32 + math.random() * 0.18
		local r, a = math.random() * h * 0.22 * f.wk, math.random() * math.pi * 2
		b.off = Vector3.new(math.cos(a) * r, h * 0.12, math.sin(a) * r)
		b.rot = CFrame.Angles(0, math.random() * 6.28, 0) * CFrame.Angles((math.random() - 0.5) * 0.5, 0, (math.random() - 0.5) * 0.5)
		b.H = h * (0.6 + math.random() * 0.45)
	elseif kind == "curl" then
		b.p = part("FireCurl", C.outer, 0.05)
		b.life = 0.45 + math.random() * 0.25
		local a = math.random() * math.pi * 2
		b.pos = baseCF.Position + Vector3.new(math.cos(a) * h * 0.15, h * (0.65 + math.random() * 0.3), math.sin(a) * h * 0.15)
		b.vel = Vector3.new(math.cos(a) * h * 0.6, h * (1.4 + math.random()), math.sin(a) * h * 0.6)
		b.rot = CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		b.spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 9
		b.S = h * (0.22 + math.random() * 0.12)
	else -- drop
		b.p = part("FireDrop", C.mid, 0)
		b.life = 0.35 + math.random() * 0.2
		local a = math.random() * math.pi * 2
		b.pos = baseCF.Position + Vector3.new(math.cos(a) * h * 0.1, h * (0.8 + math.random() * 0.25), math.sin(a) * h * 0.1)
		b.vel = Vector3.new(math.cos(a) * h * 0.25, h * (1.6 + math.random() * 0.8), math.sin(a) * h * 0.25)
		b.S = h * (0.09 + math.random() * 0.06)
	end
	table.insert(f.bits, b)
end

RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	for f in pairs(fires) do
		local a = f.a
		if not (a and a.Parent) then f:Destroy() continue end
		local C = f.C or C
		local gp = f.getBase and f.getBase()
		local baseCF = gp and CFrame.new(gp) or baseCFrame(a)
		local h, t = f.h, now - f.t0
		f.carrier.CFrame = baseCF * CFrame.new(0, h * 0.4, 0)
		if f.visible then
			-- body: nested shells, each turning + breathing (height and width out of phase = a living flicker)
			for _, s in ipairs(f.shells) do
				local bs = BASE[s.name]
				local k = s.k * h / bs.Y
				local sy = 1 + 0.12 * math.sin(t * 8.3 + s.i * 1.7) + 0.06 * math.sin(t * 17 + s.i)
				local sx = 1 + 0.08 * math.sin(t * 6.1 + s.i * 2.3)
				local yaw = s.yaw0 + t * s.spin
				local lean = CFrame.Angles(0.06 * math.sin(t * 3.1 + s.i), 0, 0.06 * math.cos(t * 2.7 + s.i))
				placeAtBase(s.p, baseCF * lean * CFrame.Angles(0, yaw, 0), Vector3.new(bs.X * k * sx * f.wk, bs.Y * k * sy, bs.Z * k * sx * f.wk))
			end
			-- spawn bits
			f.acc.lick += dt * 11; f.acc.curl += dt * 4.5; f.acc.drop += dt * 3
			while f.acc.lick >= 1 do f.acc.lick -= 1; spawnBit(f, "lick", baseCF) end
			while f.acc.curl >= 1 do f.acc.curl -= 1; spawnBit(f, "curl", baseCF) end
			while f.acc.drop >= 1 do f.acc.drop -= 1; spawnBit(f, "drop", baseCF) end
		end
		-- update bits
		for i = #f.bits, 1, -1 do
			local b = f.bits[i]
			b.t += dt
			local x = b.t / b.life
			if x >= 1 then b.p:Destroy(); table.remove(f.bits, i)
			else
				local p = b.p
				if b.kind == "lick" then
					local bs = BASE.FireLick
					local grow = math.min(1, x * 3)
					local Hn = b.H * (0.4 + 0.6 * grow) * (1 + 0.3 * x)
					local w = (1 - x ^ 1.5)
					local k = Hn / bs.Y
					placeAtBase(p, baseCF * CFrame.new(b.off + Vector3.new(0, h * 0.25 * x, 0)) * b.rot,
						Vector3.new(bs.X * k * w * 1.4, bs.Y * k, bs.Z * k * w * 1.4))
					p.Color = x < 0.35 and lerpC(C.core, C.mid, x / 0.35) or lerpC(C.mid, C.outer, (x - 0.35) / 0.65)
					p.Transparency = math.max(0, (x - 0.65) / 0.35) * 0.9
				elseif b.kind == "curl" then
					b.vel *= (1 - math.min(1, dt * 2.5))
					b.pos += b.vel * dt
					b.rot = b.rot * CFrame.Angles(b.spin.X * dt, b.spin.Y * dt, b.spin.Z * dt)
					local s = b.S * (1 - x ^ 1.3)
					local bs = BASE.FireCurl
					local k = s / bs.Y
					p.Size = bs * k
					p.CFrame = CFrame.new(b.pos) * b.rot
					p.Color = lerpC(C.mid, C.outer, x * 1.5)
					p.Transparency = math.max(0, (x - 0.7) / 0.3)
				else
					b.vel *= (1 - math.min(1, dt * 2))
					b.pos += b.vel * dt
					local s = b.S * (1 - x)
					local bs = BASE.FireDrop
					p.Size = bs * (s / bs.Y)
					p.CFrame = CFrame.new(b.pos)
					p.Color = lerpC(C.core, C.mid, x)
				end
			end
		end
	end
end)

-- ===================================================================== one-shot + streaming 3D fire (moves)
-- M.burst(pos, size, n?)         flame bodies ERUPT outward from pos (each a translucent shell round a white core),
--                                grow fast, cool white -> gold -> orange and burn out; curled petals + drops flung out
-- M.jet(getFrame, opts) -> j     a stream of 3D flames leaving a point along a direction every frame;
--                                getFrame() returns pos, dir (unit) or nil; opts = { rate, len, width, life, spread (min travel fraction: low = fills the whole length) }
--                                j:Set(len, width, rate) ; j:Stop()
local pieces, jets = {}, {}
local function addPiece(p, life, fn) table.insert(pieces, { p = p, t = 0, life = life, fn = fn }) end
local function frameAlong(pos, dir, yaw)
	local right = dir:Cross(Vector3.yAxis); if right.Magnitude < 0.1 then right = Vector3.xAxis end
	return CFrame.fromMatrix(pos, right.Unit, dir) * CFrame.Angles(0, yaw or 0, 0)        -- +Y = dir (flame points along it)
end
-- one flame piece: mesh `name`, base at cf0 (+Y = its direction), travels `travel` studs, height H, width scale w
local function flamePiece(name, c0, c1, tr0, cf0, dir, travel, H, w, life, grow, linear)
	local p = part(name, c0, tr0)
	local bs = BASE[name]
	addPiece(p, life, function(pp, x)
		local g = 1 - (1 - math.min(1, x / (grow or 0.35))) ^ 3
		local h = H * (0.25 + 0.75 * g) * (1 + 0.25 * x)
		local ww = w * (1 - x ^ 2.2)
		local k = h / bs.Y
		placeAtBase(pp, cf0 + dir * travel * (linear and x or (1 - (1 - x) ^ 2)), Vector3.new(bs.X * k * ww, bs.Y * k, bs.Z * k * ww))
		pp.Color = lerpC(c0, c1, x * 1.4)
		pp.Transparency = tr0 + (1 - tr0) * math.max(0, (x - 0.55) / 0.45)
	end)
end
local function flungBit(name, color, pos, vel, S, life, spin)
	local p = part(name, color, 0)
	local bs = BASE[name]
	local rot = CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
	local v = vel
	addPiece(p, life, function(pp, x, dt)
		v *= (1 - math.min(1, dt * 3))
		pos += v * dt
		rot = rot * CFrame.Angles(spin.X * dt, spin.Y * dt, spin.Z * dt)
		local s = S * (1 - x ^ 1.3)
		pp.Size = bs * (math.max(0.01, s) / bs.Y)
		pp.CFrame = CFrame.new(pos) * rot
		pp.Color = lerpC(C.mid, C.outer, x * 1.5)
	end)
end
local function rnd(a, b) return a + math.random() * (b - a) end
local function rdir(upBias)
	local d = Vector3.new(rnd(-1, 1), rnd(-1, 1) * 0.6 + (upBias or 0.4), rnd(-1, 1))
	return d.Magnitude > 0.01 and d.Unit or Vector3.yAxis
end

function M.burst(pos, size, n, upBias)
	n = n or 7
	for i = 1, n do
		local dir = rdir(upBias)
		local name = (i % 2 == 0) and "FireBodyA" or "FireBodyB"
		local life = rnd(0.35, 0.55)
		local H = size * rnd(0.7, 1.25)
		local cf0 = frameAlong(pos + dir * size * 0.1, dir, rnd(0, 6.28))
		local travel = size * rnd(0.5, 1.1)
		flamePiece(name, C.mid, C.outer, 0.45, cf0, dir, travel, H, 1.25, life)          -- shell
		flamePiece(name, C.core, C.mid, 0, cf0, dir, travel, H * 0.6, 0.75, life * 0.85)  -- white-hot heart
	end
	for i = 1, math.floor(n * 0.9) do
		local d = rdir(upBias)
		flungBit("FireCurl", C.outer, pos + d * size * 0.3, d * size * rnd(3, 6), size * rnd(0.22, 0.38), rnd(0.4, 0.7), Vector3.new(rnd(-9, 9), rnd(-9, 9), rnd(-9, 9)))
	end
	for i = 1, math.floor(n * 0.6) do
		local d = rdir(0.8)
		flungBit("FireDrop", C.mid, pos + d * size * 0.3, d * size * rnd(4, 7), size * rnd(0.1, 0.16), rnd(0.3, 0.5), Vector3.zero)
	end
	local lp = Instance.new("Part"); lp.Anchored = true; lp.CanCollide = false; lp.CanQuery = false; lp.CanTouch = false
	lp.Transparency = 1; lp.Size = Vector3.one * 0.1; lp.Position = pos; lp.Parent = folder
	local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(255, 160, 70); l.Range = size * 8; l.Brightness = 4; l.Shadows = false; l.Parent = lp
	addPiece(lp, 0.45, function(_, x) l.Brightness = 4 * (1 - x) ^ 2 end)
end

function M.jet(getFrame, opts)
	opts = opts or {}
	local j = { get = getFrame, rate = opts.rate or 40, len = opts.len or 4, width = opts.width or 1, life = opts.life or 0.28, spread = opts.spread or 0.75, acc = 0, n = 0 }
	function j:Set(len, width, rate) self.len = len or self.len; self.width = width or self.width; self.rate = rate or self.rate end
	function j:Stop() jets[self] = nil end
	jets[j] = true
	return j
end

RunService.RenderStepped:Connect(function(dt)
	for j in pairs(jets) do
		local ok, pos, dir = pcall(j.get)
		if not ok or not pos then
			if not ok then jets[j] = nil end
		else
			j.acc += dt * j.rate
			while j.acc >= 1 do
				j.acc -= 1; j.n += 1
				local d = (dir + Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)) * 0.08).Unit
				local life = j.life * rnd(0.8, 1.2)
				local W = j.width
				local name = (j.n % 3 ~= 0) and "FireLick" or ((j.n % 2 == 0) and "FireBodyA" or "FireBodyB")      -- mostly tongues: they read as streaming flame
				local cf0 = frameAlong(pos, d, rnd(0, 6.28))
				local H = W * (name == "FireLick" and 2.2 or 1.1) * rnd(0.8, 1.2)
				local trav = j.len * rnd(j.spread, 1.05)
				local w = name == "FireLick" and 1.8 or 0.7
				flamePiece(name, C.mid, C.outer, 0.45, cf0, d, trav, H, w * 1.15, life, 0.3, true)    -- see-through gold/orange shell (steady speed = continuous stream)
				flamePiece(name, C.core, C.mid, 0, cf0, d, trav, H * 0.62, w * 0.6, life * 0.85, 0.3, true)  -- white-hot heart
			end
		end
	end
	for i = #pieces, 1, -1 do
		local pc = pieces[i]
		pc.t += dt
		local x = pc.t / pc.life
		if x >= 1 or not pc.p.Parent then pc.p:Destroy(); table.remove(pieces, i)
		else pcall(pc.fn, pc.p, x, dt) end
	end
end)

return M
