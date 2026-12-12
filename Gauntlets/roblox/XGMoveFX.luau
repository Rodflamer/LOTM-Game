-- ReplicatedStorage.EmberGauntlets.XGMoveFX (v7, 2026-11-23): the reworked move VFX, each move with its OWN signature
-- shape taken from Tsuna's real techniques (user: "rework all the moves as some look incredibly similar, but follow the
-- moves that tsuna would have"). Split out of XGlovesClient (Roblox's 200,000-character script limit). The client calls
-- this once with its helpers (ctx); every function here REPLACES or EXTENDS an FX.<Name> handler.
--   Sky Step        -> a golden AFTERIMAGE left where you were (Hyper Intuition)
--   X Guard         -> two crossed soft-flame arcs = an X in front of you (+ the old thin shell)
--   Sky Harmony     -> a calm expanding DOME; anything inside flashes stone-grey (Harmony petrifies)
--   X-Cannon        -> one dense fireball with two CRESCENTS orbiting it
--   Zero Point Rev. -> energy streaks pulled INTO the palms, an inverse ring
--   XX-Burner       -> a beam wrapped by a braided DOUBLE HELIX + soft-flame ELBOW thrusters (the canon balance jets)
--   Big Bang Axle   -> a SUN orb wrapped round the fist, a DOME blast with shock crescents
--   Mitten Fist     -> a GIANT spectral flaming fist forms round the hand and is driven forward
--   Sky Mantle      -> a flowing flame CAPE from the shoulders
--   Cambio Forma    -> soft-flame ELBOW thrusters for the whole overdrive
--   X-Cannon Barrage-> thin COMET bolts (no orbs), alternating hands
--   Condensed       -> a hair-thin LINE, then a delayed EXPLOSION where it lands
--   Oath Flame      -> the crown flares huge, a pillar rises, a RING of soft flames burns round you
-- Rules kept: no Trails, the user's wind only from their emitters, no smoke, never blown out to white.
return function(ctx)
	local FX, Fire3D, V = ctx.FX, ctx.Fire3D, Vector3.new
	local attachAt, animate, mesh, bloom, streak = ctx.attachAt, ctx.animate, ctx.mesh, ctx.bloom, ctx.streak
	local ringWave, impactKit, userWind, palmFrame, palmJet = ctx.ringWave, ctx.impactKit, ctx.userWind, ctx.palmFrame, ctx.palmJet
	local layeredBeam, shake, light, flameRing, streakBurst = ctx.layeredBeam, ctx.shake, ctx.light, ctx.flameRing, ctx.streakBurst
	local groundAt, feetOf, charHRP, fireBeam, TEX = ctx.groundAt, ctx.feetOf, ctx.charHRP, ctx.fireBeam, ctx.TEX
	local CORE, GOLD, ORANGE, ICE = ctx.CORE, ctx.GOLD, ctx.ORANGE, ctx.ICE
	local RunService = game:GetService("RunService")
	local old = {}
	for _, n in ipairs({ "SkyStep", "GuardOn", "GuardOff", "Pulse", "Shot", "ShotHit", "AbsorbOn", "Absorbed", "TwinBurner", "AxleDash",
		"BigBang", "NovaCharge", "NovaDash", "NovaBlast", "MantleOn", "OverdriveOn", "Bolt", "Condensed", "OathOn" }) do old[n] = FX[n] end
	local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], math.clamp(t[i + 1], 0, 1))) end return NumberSequence.new(k) end
	local FIRECOL = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 245, 210)), ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 185, 70)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 105, 30)) })
	-- a textured fire ribbon between two attachments on holder h (a Beam, never a Trail)
	local function ribbon(h, w0, w1, speed)
		local a0 = Instance.new("Attachment"); a0.Parent = h
		local a1 = Instance.new("Attachment"); a1.Parent = h
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 16
		b.Texture = TEX.fire; b.TextureMode = Enum.TextureMode.Wrap; b.TextureLength = 3; b.TextureSpeed = speed or 2
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 2.2; b.Color = FIRECOL
		if Fire3D.blue() then b.Texture = TEX.streaks; b.Color = ColorSequence.new(Color3.fromRGB(190, 228, 255), Color3.fromRGB(50, 120, 255)) end
		b.Width0, b.Width1 = w0, w1; b.Parent = h
		return { a0 = a0, a1 = a1, b = b }
	end
	local function elbowOf(char, side)
		local la = char:FindFirstChild((side == "L" and "Left" or "Right") .. "LowerArm")
		return la and (la.Position + la.CFrame.UpVector * la.Size.Y * 0.5) or nil
	end
	-- a body-shaped afterimage (Hyper Intuition / flash step)
	local function ghost(char, color, life)
		local gs = {}
		for _, p in ipairs(char:GetChildren()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 1 then
				local g = p:Clone()
				for _, c in ipairs(g:GetChildren()) do c:Destroy() end
				g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false; g.CastShadow = false
				g.Material = Enum.Material.ForceField; g.Color = color; g.Transparency = 0
				if g:IsA("MeshPart") then pcall(function() g.TextureID = "" end) end
				g.Parent = ctx.fx; table.insert(gs, g)
			end
		end
		animate(life, function(x) for _, g in ipairs(gs) do g.Transparency = x ^ 0.7 end end, function() for _, g in ipairs(gs) do g:Destroy() end end)
	end

	-- ============================================================== small touches (2026-11-23, pure VFX)
	local PURE = require(script.Parent:WaitForChild("XGPureFX"))
	local PALE2 = Color3.fromRGB(255, 240, 210)
	-- every big ground hit leaves a SCORCH: a heat glow that cools to a dark mark and fades
	for _, n in ipairs({ "MeteorHit", "Eruption", "DrillHit", "SunPillar" }) do
		local f = FX[n]
		if f then FX[n] = function(d) f(d); if d.pos then task.delay(0.05, function() PURE.scorch(d.pos, (d.r or 6) * 0.45 + 1.5) end) end end end
	end
	local fly = FX.FlyImpact
	if fly then FX.FlyImpact = function(d) fly(d); if d.ground and d.pos then PURE.scorch(d.pos, 3 + (d.k or 1) * 5) end end end
	-- a charge PRESSES the ground: small chips lift off the floor round your feet and float up while you hold it
	local lev = {}
	local cstart, mfired = FX.ChargeStart, FX.MoveFired
	FX.ChargeStart = function(d)
		cstart(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		if lev[char] then lev[char]() end
		local stop = PURE.levitate(function() return hrp.Parent and hrp.Position or nil end, d.state == "dw" and 1.3 or 1)
		lev[char] = stop
		task.delay((d.max or 2) + 0.6, function() if lev[char] == stop then stop(); lev[char] = nil end end)
	end
	FX.MoveFired = function(d)
		mfired(d)
		if d.char and lev[d.char] then lev[d.char](); lev[d.char] = nil end
	end
	-- the X-Burner's recoil: the ground under your feet takes the pressure - pale pressure rings + a scorched skid
	local beam = FX.Beam
	FX.Beam = function(d)
		beam(d)
		local hrp = charHRP(d.char); if not hrp or d.air then return end
		local nxt = 0
		animate(d.dur, function()
			if os.clock() < nxt or not hrp.Parent then return end
			nxt = os.clock() + 0.12
			local f = feetOf(d.char); if not f then return end
			PURE.scorch(f - hrp.CFrame.LookVector * 0.6, 1.4)
		end)
	end
	-- a dash skimming the floor leaves a WAKE of ground-pressure rings (like the flight downwash)
	function ctx.wakeFor(char, dur)
		local hrp = charHRP(char); if not hrp then return end
		local nxt = 0
		animate(dur, function()
			if os.clock() < nxt or not hrp.Parent then return end
			nxt = os.clock() + 0.1
			Fire3D.petals(hrp.Position - Vector3.new(0, 2.3, 0), -hrp.CFrame.LookVector, 1.1, 0.25)          -- (2026-11-24: licks off the floor, no rings)
		end)
	end

	-- ============================================================== BASE
	-- C Sky Step: the old palm puffs + wind, and a golden afterimage left where you stood
	function FX.SkyStep(d)
		if d.char then ghost(d.char, GOLD, 0.32) end
		old.SkyStep(d)
		-- the step kicks off the AIR itself: a flat pressure ring where your palms pushed
		local hrp = charHRP(d.char)
		if hrp and d.dir then flameRing(hrp.Position - d.dir * 0.8, d.dir, 0.4, 3.6, 0.26, Color3.fromRGB(255, 240, 210)) end
	end

	-- Q X Guard: two crossed soft-flame arcs (an X) held in front of the body, over the old thin shell
	local xg = {}
	function FX.GuardOn(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		if xg[char] then xg[char]() end
		local x = Fire3D.wrap(function() return hrp.Parent and hrp.Position + V(0, 0.3, 0), hrp.CFrame.LookVector end, { R = 3.7, angs = { 42, 138, 222, 318 }, n = 7, a0 = 2, a1 = 145, w = 0.5 })
		xg[char] = function() x:Stop(); xg[char] = nil end
		task.delay(3.3, function() if xg[char] then xg[char]() end end)
	end
	function FX.GuardOff(d)
		old.GuardOff(d)
		if d.char and xg[d.char] then xg[d.char]() end
	end

	-- E Sky Harmony: a calm DOME expands (soft orange shell + a lagging gold one), the old ring + the user's wind, and
	-- every body inside flashes stone-grey for a moment (the Sky Flame's Harmony petrifies)
	function FX.Pulse(d)
		old.Pulse(d)
		local hrp = charHRP(d.char); if not hrp then return end
		local c = hrp.Position
		local r = d.r or 12
		Fire3D.wrap(function() return c - V(0, 1.2, 0), Vector3.yAxis end, { R = math.clamp(r * 0.4, 3.5, 6), arms = 8, n = 3, a0 = 10, a1 = 95, w = 0.34, dur = 0.65, grow = true, spin = 0.8 })
		task.delay(0.12, function()
			for _, m in ipairs(workspace:GetChildren()) do
				local hum = m:IsA("Model") and m ~= d.char and m:FindFirstChildOfClass("Humanoid")
				local mr = hum and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
				if mr and (mr.Position - c).Magnitude <= r + 1 then
					local hl = Instance.new("Highlight"); hl.FillColor = Color3.fromRGB(170, 166, 158); hl.OutlineColor = Color3.fromRGB(235, 230, 220)
					hl.FillTransparency = 0.35; hl.DepthMode = Enum.HighlightDepthMode.Occluded; hl.Adornee = m; hl.Parent = ctx.fx
					animate(0.45, function(x) hl.FillTransparency = 0.35 + 0.65 * x; hl.OutlineTransparency = x end, function() hl:Destroy() end)
				end
			end
		end)
	end

	-- R X-Cannon: the old fireball + a muzzle ring + two gold CRESCENTS orbiting the ball all the way to the hit
	local shotDone = {}
	function FX.Shot(d)
		old.Shot(d)
		Fire3D.petals(d.from, d.dir, 1.2 * (d.size or 1), 0.3)
		local s = d.size or 1
		local t0 = os.clock()
		local function at() return d.from + d.dir * math.min(d.range, (os.clock() - t0) * d.speed) end
		local cowl = Fire3D.wrap(function() return at(), d.dir end, { R = s * 1.15, arms = 6, n = 2, a0 = 12, a1 = 115, w = 0.6, spin = 6 })
		local x = d.x and Fire3D.holdX(function() local p = at(); return CFrame.lookAt(p, p + d.dir) end, s * 2.6) or nil
		local life = d.range / d.speed + 0.05
		task.spawn(function()
			local e = os.clock() + life
			while os.clock() < e and not shotDone[d.id] do task.wait() end
			cowl:Stop(); if x then x:Stop() end
			shotDone[d.id] = nil
		end)
	end
	function FX.ShotHit(d)
		shotDone[d.id] = true
		old.ShotHit(d)
		if d.x and d.dir then Fire3D.cross(d.pos, d.dir, 4 + (d.size or 1) * 2.2, 0.45) end
	end

	-- H Zero Point Breakthrough Revised (absorb): pale streaks pulled INTO the palm + an inverse ring closing on it
	function FX.AbsorbOn(d)
		old.AbsorbOn(d)
		local char = d.char
		local p0, n0 = palmFrame(char, "R"); if not p0 then return end
		Fire3D.inflow(function() local p = palmFrame(char, "R"); return p end, 3.6, d.dur or 0.8, 10)
	end
	function FX.Absorbed(d)
		old.Absorbed(d)
		local hrp = charHRP(d.char); if not hrp then return end
		for _, side in ipairs({ "L", "R" }) do
			local p, n = palmFrame(d.char, side)
			if p then flameRing(p + n * 0.3, n, 0.2, 2.2, 0.3, GOLD) end
		end
	end

	-- ============================================================== DYING WILL
	-- Z XX-Burner: ONE main beam from between the palms, wrapped by a braided DOUBLE HELIX of fire, while both ELBOWS
	-- fire soft-flame balance jets backwards (canon: the arm thrusters balance the hard flames); the old X explosion ends it
	function FX.TwinBurner(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		local function mid()
			local a, b = palmFrame(char, "L"), palmFrame(char, "R")
			if a and b then return (a + b) / 2 + d.dir * 0.4 end
			return d.origin
		end
		local cross = d.origin + d.dir * 7
		for _, side in ipairs({ "L", "R" }) do
			layeredBeam({ from = function() return palmFrame(char, side) end, dir = function() local p = palmFrame(char, side); return p and (cross - p).Unit or d.dir end,
				L = 8, R = d.R * 0.5, dur = 0.72, exclude = { char, ctx.fx }, elec = false, muzzleRing = false, hitRing = false, hitBursts = false })
		end
		task.delay(0.06, function() layeredBeam({ from = function() return cross end, dir = function() return d.dir end, L = math.max(2, d.L - 7), R = d.R * 0.85, dur = 0.66, exclude = { char, ctx.fx } }) end)
		-- the helix: 2 strands x 10 short ribbons, spinning round the beam axis
		local h = attachAt(CFrame.new())
		local strands = {}
		for s = 1, 2 do
			strands[s] = {}
			for i = 1, 10 do strands[s][i] = Fire3D.cards.new({ w = 0.5 * d.R, h = 1, fps = 26, tex = Fire3D.tex(), bright = 1.7, far = 500 }) end          -- 2026-11-23: two strands of FLAME CARDS (the beam segments read as orange squares)
		end
		local t0 = os.clock()
		animate(0.78, function(x)
			local t = os.clock() - t0
			if t < ctx.XB_GAP then return end
			local o = cross
			local f = d.dir
			local u = f:Cross(Vector3.yAxis); u = u.Magnitude > 0.1 and u.Unit or Vector3.xAxis
			local v = f:Cross(u)
			local L = math.max(2, d.L - 7) * math.min(1, (t - ctx.XB_GAP) / 0.12)
			local rad = d.R * 0.75 * (x < 0.8 and 1 or (1 - (x - 0.8) / 0.2))
			for s = 1, 2 do
				for i = 1, 10 do
					local function pt(k)
						local dist = L * k / 10
						local a = (s == 1 and 0 or math.pi) + dist * 0.55 + t * 9
						return o + f * dist + (u * math.cos(a) + v * math.sin(a)) * rad
					end
					local seg = strands[s][i]
					local p0, p1 = pt(i - 1), pt(i)
					local along = p1 - p0
					if along.Magnitude > 0.02 then
						local out = p0 - (o + f * (p0 - o):Dot(f))
						seg:step(os.clock()); seg:place(p1, -along.Unit, (i % 2 == 0) and out or f:Cross(out), 1, along.Magnitude * 1.7)
						seg:fade(1 - math.max(0, (x - 0.75) / 0.25))
					end
				end
			end
		end, function() h:Destroy(); for s = 1, 2 do for _, c in ipairs(strands[s]) do c:destroy() end end end)
		for _, side in ipairs({ "L", "R" }) do
			local j = Fire3D.jet(function()
				local e = elbowOf(char, side); if not (e and hrp.Parent) then return nil end
				return e, (-hrp.CFrame.LookVector * 0.85 + Vector3.yAxis * -0.15 + hrp.CFrame.RightVector * (side == "L" and -0.35 or 0.35)).Unit
			end, { rate = 60, len = 2.6, width = 0.75, life = 0.3, spread = 0.4, locked = true })
			task.delay(0.8, function() j:Stop() end)
		end
		-- the old ending: the X-shaped explosion + fire + debris (from the original handler, ending only)
		task.delay(0.22, function()
			local u = d.dir:Cross(Vector3.yAxis); u = u.Magnitude > 0.1 and u.Unit or Vector3.xAxis
			local up = d.dir:Cross(u)
			local s = 6 + d.k * 8
			Fire3D.cross(d.endPos, d.dir, s, 0.5)          -- 2026-11-23: the X is FLAME (was two flat bars)
			impactKit(d.endPos, -d.dir, 2.5 + d.k * 2, ORANGE, true)
			task.delay(1 / 30, function() Fire3D.burst(d.endPos, 2 + d.k * 3, 12, 0.6) end)
			local g = groundAt(d.endPos, 20)
			if g then userWind("Gale", g, Vector3.yAxis, 0.5 + d.k * 0.4, 0.05); ctx.debris(g, 1.2 + d.k * 0.5, 8) end
			shake(d.endPos, 1.6)
		end)
		if not d.air then local f = feetOf(char); if f then userWind("Gale", f, Vector3.yAxis, 0.4, 0.15) end end
		light(d.origin, ORANGE, 30, 5, 0.6)
		task.delay(ctx.XB_GAP, function() shake(hrp.Position, 1) end)
	end

	-- X Big Bang Axle: a SUN wrapped round the fist (saturated ForceField shell + a small hot core, sized so it never
	-- blows out) on top of the Axle's ribbon; the blast is a DOME + shock crescents
	function FX.AxleDash(d)
		old.AxleDash(d)
		if d.char and ctx.wakeFor then ctx.wakeFor(d.char, d.dur or 0.4) end
		do
			local hrp0 = charHRP(d.char)
			local cw = hrp0 and Fire3D.wrap(function() return hrp0.Parent and hrp0.Position + hrp0.CFrame.LookVector * 0.6, hrp0.CFrame.LookVector end, { R = d.big and 3 or 2.4, arms = 6, n = 3, a0 = 14, a1 = 120, w = 0.4, spin = 2.5 })
			if cw then task.delay((d.dur or 0.4) + 0.15, function() cw:Stop() end) end
		end
		if not d.big then return end
		local char = d.char; local hand = char and char:FindFirstChild("RightHand"); if not hand then return end
		local w = Fire3D.wrap(function()
			if not hand.Parent then return nil end
			local hrp = charHRP(char)
			return palmFrame(char, "R") or hand.Position, hrp and hrp.CFrame.LookVector or Vector3.zAxis
		end, { R = 2.3, arms = 8, n = 3, a0 = 6, a1 = 135, w = 0.5, spin = 3 })
		task.delay(d.dur + 0.3, function() w:Stop() end)
	end
	function FX.BigBang(d)
		-- (Play check: the old big bloom + this dome washed the screen to white) - rebuilt: a SMALL flash, then fire,
		-- shock crescents and the user's wind 1-3 frames apart, and the saturated dome carries the size
		bloom(d.pos, d.r * 0.22, 0.25, ORANGE)
		task.delay(1 / 60, function() Fire3D.burst(d.pos, d.r * 0.42, 10, 0.6) end)
		task.delay(2 / 60, function() streakBurst(d.pos, 24, 1.2 + d.r * 0.05) end)
		local g = groundAt(d.pos, 12)
		if g then task.delay(3 / 60, function() userWind("Gale", g, Vector3.yAxis, 0.45, 0.1) end) end
		shake(d.pos, 1.2)
		Fire3D.wrap(function() return d.pos, d.dir or Vector3.zAxis end, { R = math.min(d.r * 0.5, 7), arms = 10, n = 3, a0 = 5, a1 = 130, w = 0.42, dur = 0.5, grow = true })
	end

	-- V Mitten Fist: a GIANT spectral flaming fist (a copy of your own Awakened glove, scaled x3.4, glowing) forms round
	-- the hand during the charge, is driven forward with the dash, and bursts on the blast
	local giants = {}
	-- (2026-11-23, no meshes) the giant fist is FIRE: a big flame mass + four knuckle flames in a row on its front face and
	-- a glow-and-ring orb behind it; it swells with the charge (o.S) and is pushed forward on the dash (o.push)
	local function makeGiant(char)
		local hand = char:FindFirstChild("RightHand"); if not hand then return nil end
		local o = { hand = hand, S = 1, push = 0, tr = 1 }
		local function frame()
			local root = char:FindFirstChild("HumanoidRootPart") or hand
			local look = root.CFrame.LookVector
			return hand.Position + look * ((o.S - 1) * 0.55 + o.push), look, root.CFrame.RightVector
		end
		o.glow = mesh("BloomOrb", Color3.fromRGB(255, 140, 45), 1)
		o.ball = Fire3D.new(hand, 1.2, function() local c, look = frame(); return c + look * 0.35 * o.S end, 2.2, function() local _, look = frame(); return (-look + Vector3.yAxis * 0.3).Unit end, true)          -- (its tips sweep back up the arm)
		o.ball:SetBrightnessK(0.62)
		o.knuckles = {}
		for i = 1, 4 do
			local k = Fire3D.new(hand, 0.5, function()
				local c, look, right = frame()
				return c + look * 0.55 * o.S + right * (i - 2.5) * 0.32 * o.S + Vector3.yAxis * 0.25 * o.S
			end, 1.4, function() local _, look = frame(); return (-look + Vector3.yAxis * 0.35).Unit end, true)
			k:SetBrightnessK(0.55)
			table.insert(o.knuckles, k)
		end
		o.conn = RunService.RenderStepped:Connect(function()
			if not hand.Parent then return end
			local c = frame()
			o.centre = c
			o.glow.Size = Vector3.one * (1.6 * o.S); o.glow.CFrame = CFrame.new(c); o.glow.Transparency = 0.35 + 0.65 * o.tr
			o.ball:SetHeight(0.45 + o.S * 0.42)
			for _, k in ipairs(o.knuckles) do k:SetHeight(0.2 + o.S * 0.16) end
		end)
		function o.destroy()
			o.conn:Disconnect(); o.glow:Destroy(); o.ball:Destroy()
			for _, k in ipairs(o.knuckles) do k:Destroy() end
		end
		return o
	end
	function FX.NovaCharge(d)
		local char = d.char; if not char then return end
		palmJet(char, "L", d.dur + 0.1, 2.4, 0.9, GOLD)
		if giants[char] then giants[char].destroy() end
		local o = makeGiant(char); if not o then return old.NovaCharge(d) end
		giants[char] = o
		animate(d.dur + 0.1, function(x) o.S = 1 + 2.4 * (1 - (1 - x) ^ 2); o.tr = 0.75 - 0.5 * x end)
		task.delay(2, function() if giants[char] == o then o.destroy(); giants[char] = nil end end)
		local hrp = charHRP(char)
		if hrp then task.delay(d.dur * 0.5, function() if hrp.Parent then shake(hrp.Position, 0.25) end end) end
	end
	function FX.NovaDash(d)
		old.NovaDash(d)
		if d.char and ctx.wakeFor then ctx.wakeFor(d.char, d.dur or 0.4) end
		local o = d.char and giants[d.char]; if not o then return end
		animate(d.dur, function(x) o.push = 1.5 * x; o.tr = 0.25 end)
		local hrp = charHRP(d.char)
		local cw = Fire3D.wrap(function() return o.centre, hrp and hrp.Parent and hrp.CFrame.LookVector end, { R = 2.6, arms = 8, n = 3, a0 = 8, a1 = 130, w = 0.46, spin = 3 })
		task.delay(d.dur + 0.1, function() cw:Stop() end)
	end
	function FX.NovaBlast(d)
		old.NovaBlast(d)
		for char, o in pairs(giants) do
			if char.Parent and (o.centre and (o.centre - d.pos).Magnitude < 14) then
				giants[char] = nil
				animate(0.22, function(x) o.S = o.S + 0.06; o.tr = 0.25 + 0.75 * x end, function() o.destroy() end)
			end
		end
	end

	for _, nm in ipairs({ "Drill", "Meteor", "Rise" }) do
		local f = FX[nm]
		FX[nm] = function(d)
			f(d)
			local hrp = charHRP(d.char); if not hrp then return end
			local last = nm == "Rise" and Vector3.yAxis or -Vector3.yAxis
			local cw = Fire3D.wrap(function()
				if not hrp.Parent then return nil end
				local v = hrp.AssemblyLinearVelocity
				if v.Magnitude > 12 then last = v.Unit end
				return hrp.Position + last * 0.8, last
			end, { R = nm == "Rise" and 2.2 or 2.8, arms = 7, n = 3, a0 = 10, a1 = 125, w = 0.42, spin = nm == "Drill" and 14 or 3 })
			task.delay(d.dur or (nm == "Rise" and 0.5 or 0.9), function() cw:Stop() end)
		end
	end
	-- FLAME-ENHANCED PUNCH (canon: "coats his arms in Sky Flames and punches")
	function FX.FPunch(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		local hl, hr = char:FindFirstChild("LeftHand"), char:FindFirstChild("RightHand")
		local a = hl and Fire3D.new(hl, 1.5, function() return hl.Position end)
		local b = hr and Fire3D.new(hr, 2.2, function() return hr.Position end)
		task.delay(0.95, function() if a then a:Destroy() end; if b then b:Destroy() end end)
		task.delay(0.33, function()
			local p, dir = require(script.Parent.XGPunch).front(char, "R", 2.6); if not p then return end
			local k = 1 + 0.6 * (d.k or 0)
			Fire3D.wrap(function() local q2, dr = require(script.Parent.XGPunch).front(char, "R", 2.2); return q2, dr end, { R = 1.5 * k, arms = 7, n = 3, a0 = 8, a1 = 135, w = 0.5, dur = 0.45 })
			local j = Fire3D.jet(function() local q2, dr = require(script.Parent.XGPunch).front(char, "R", 2.2); return q2, dr end, { len = 7 * k, width = 2 * k, life = 0.22, n = 12, rev = true })
			task.delay(0.28, function() j:Stop() end)
			require(script.Parent.XGPunch).hit({ pos = p, dir = dir, flame = true, heavy = true, awake = true, landed = true, ult = char:GetAttribute("XGUlt") == true })
			userWind("Gale", p, dir, 0.35 + 0.15 * k, 0.1)
			shake(p, 0.6 * k)
		end)
	end
	-- HYPER INTUITION: the next attacks are read - afterimages slip off the body while the crown flares
	function FX.Intuit(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		local GF = require(script.Parent.XGGloveFire)
		local tn = GF.tune(char)
		animate(d.dur, function(x) tn.surge = 0.7 * math.min(1, x / 0.1) * (x > 0.85 and (1 - x) / 0.15 or 1) end, function() tn.surge = 0 end)
		userWind("Pulse", hrp.Position, Vector3.yAxis, 0.6, 0.15)
		local n = 0
		animate(d.dur, function(x) if x * d.dur >= n and hrp.Parent then n += 0.35; ghost(char, Fire3D.tint(GOLD), 0.4) end end)
	end
	-- FLAME FLIGHT RUSH (Ultimate): engulfed, striking from every side faster than the eye, then one full blow
	function FX.Rush(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		local cw = Fire3D.wrap(function() local v = hrp.Parent and hrp.AssemblyLinearVelocity; return hrp.Parent and hrp.Position, v and v.Magnitude > 5 and v or hrp.CFrame.LookVector end, { R = 2.6, arms = 7, n = 3, a0 = 10, a1 = 130, w = 0.45, spin = 5 })
		task.delay(d.dur, function() cw:Stop() end)
		local n = 0
		animate(d.dur, function(x)
			local t = x * d.dur
			if t < n or not hrp.Parent then return end
			n += 0.11
			ghost(char, Fire3D.tint(GOLD), 0.28)
			local to = d.centre - hrp.Position
			if to.Magnitude > 0.5 then Fire3D.cards.splash(d.centre - to.Unit * 1.4, to.Unit, { n = 6, size = 2.4, spread = 0.65, life = 0.24, tex = Fire3D.tex(), bright = 1.9 }) end
		end)
		task.delay(d.dur + 0.02, function()
			Fire3D.burst(d.centre, 2.6, 12, 0.6); Fire3D.cross(d.centre, hrp.Parent and hrp.CFrame.LookVector or Vector3.zAxis, 11, 0.6)
			userWind("Gale", d.centre, hrp.CFrame.LookVector, 0.8, 0.05); shake(d.centre, 1.4)
		end)
	end

	-- Q Sky Mantle: a flowing flame CAPE - three wide fire ribbons hung from the shoulders, rippling behind you
	function FX.MantleOn(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		local ut = char:FindFirstChild("UpperTorso") or hrp
		Fire3D.cape(function()
			if not (ut.Parent and hrp.Parent) then return nil end
			return CFrame.fromMatrix((ut.CFrame * CFrame.new(0, ut.Size.Y * 0.42, ut.Size.Z * 0.55)).Position, hrp.CFrame.RightVector, hrp.CFrame.UpVector), hrp.AssemblyLinearVelocity * V(1, 0.4, 1) * -0.02
		end, d.dur)
		Fire3D.petals(ut.Position, -hrp.CFrame.LookVector, 2.2, 0.4)
	end

	-- E Cambio Forma (Gauntlet Overdrive): soft-flame ELBOW thrusters for the whole overdrive + a dial flash on both fists
	function FX.OverdriveOn(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		for _, side in ipairs({ "L", "R" }) do
			local p, n = palmFrame(char, side)
			if p then bloom(p, 1.1, 0.2, ORANGE); Fire3D.petals(p, n, 1.3, 0.35) end
			local j = Fire3D.jet(function()
				local e = elbowOf(char, side); if not (e and hrp.Parent) then return nil end
				local la = char:FindFirstChild((side == "L" and "Left" or "Right") .. "LowerArm")
				return e, ((la and la.CFrame.UpVector or -hrp.CFrame.LookVector) * 0.6 - hrp.CFrame.LookVector * 0.6).Unit
			end, { rate = 45, len = 1.8, width = 0.55, life = 0.26, spread = 0.35, locked = true })
			task.delay(6, function() j:Stop() end)
		end
		shake(hrp.Position, 0.4)
	end

	-- R X-Cannon Barrage: thin COMETS (a white-gold head line + a short fire tail), alternating hands, no orbs
	function FX.Bolt(d)
		local char = d.char; if not char then return end
		local from = palmFrame(char, d.side); if not from then return end
		local to, travel = d.to, math.max(0.05, d.travel)
		local dir = (to - from).Unit
		flameRing(from + dir * 0.4, dir, 0.2, 1.1, 0.16, GOLD)
		local bp
		local bolt = Fire3D.jet(function() return bp, -dir end, { len = 2.8, width = 0.6, life = 0.22, n = 7 })
		animate(travel, function(x) bp = from:Lerp(to, x) end, function()
			bolt:Stop()
			impactKit(to, -dir, 0.7, ORANGE)
		end)
	end

	-- H Condensed X-Burner: the flame is squeezed to a HAIR-THIN line (instant), then 0.22 s later the point it struck
	-- EXPLODES (a dome, fire, shock crescents) - the delay is the read
	function FX.Condensed(d)
		local dir = (d.to - d.from); local L = dir.Magnitude; dir = L > 0.01 and dir.Unit or Vector3.zAxis
		bloom(d.from, 0.6, 0.12, CORE)
		task.delay(ctx.XB_GAP, function()
			local cj = Fire3D.jet(function() return d.from, dir end, { len = L, width = 0.55, life = 0.14, n = 18, rev = true })
			task.delay(0.16, function() cj:Stop() end)
			shake(d.from, 0.6)
		end)
		task.delay(ctx.XB_GAP + 0.22, function()
			local k = d.k or 0.5
			impactKit(d.to, -dir, 1.8 + k, ORANGE, true)
			Fire3D.petals(d.to, -dir, 2.4 + k * 1.6, 0.45)
			task.delay(1 / 30, function() Fire3D.burst(d.to, 1.8 + k * 1.5, 10, 0.6) end)
			task.delay(1 / 20, function() streakBurst(d.to, 16, 1.1) end)
			shake(d.to, 1.2)
		end)
	end

	-- Y Oath Flame: the crown flares HUGE for a moment, a pillar of flame rises through you, and a RING of soft flames
	-- burns on the ground round you for the whole oath
	function FX.OathOn(d)
		old.OathOn(d)
		local char = d.char; local hrp = charHRP(char); if not hrp then return end
		local head = char:FindFirstChild("Head")
		if head then
			local crown = Fire3D.new(head, 2.4, function()
				return head.Position + head.CFrame.UpVector * head.Size.Y * 0.45 + head.CFrame.LookVector * head.Size.Z * 0.5
			end, 1.2, function() return head.CFrame.UpVector - head.CFrame.LookVector * 0.25 end)
			if crown.SetStyle then crown:SetStyle("crown") end
			task.delay(1.4, function() crown:Destroy() end)
		end
		local f = feetOf(char) or (hrp.Position - V(0, 3, 0))
		local pil = Fire3D.jet(function() return f, Vector3.yAxis end, { rate = 80, len = 9, width = 2.2, life = 0.45, spread = 0.12 })
		task.delay(0.7, function() pil:Stop() end)
		local ring = {}
		for i = 1, 8 do
			local a = i / 8 * math.pi * 2
			local fr = Fire3D.new(hrp, 0.8, function()
				local ff = feetOf(char); if not ff then return nil end
				return ff + V(math.cos(a + os.clock() * 0.6) * 3.4, 0.1, math.sin(a + os.clock() * 0.6) * 3.4)
			end, 0.8)
			fr:SetBrightnessK(0.42)                -- (Play check: 10 overlapping flames at 0.7 read as white puffs)
			table.insert(ring, fr)
		end
		task.delay(d.dur or 6, function() for _, fr in ipairs(ring) do fr:Destroy() end end)
	end
end
