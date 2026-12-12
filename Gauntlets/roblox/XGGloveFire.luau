-- ReplicatedStorage.EmberGauntlets.XGGloveFire (2026-11-23): the X-Gloves' mode fire that burns ON the armour.
-- (Split out of XGlovesClient, which hit Roblox's 200,000-character script limit.)
local Fire3D = require(script.Parent:WaitForChild("Fire3D"))
local Cards = require(script.Parent:WaitForChild("XGCards"))
local folder = workspace:FindFirstChild("XGlovesFX") or Instance.new("Folder")
folder.Name = "XGlovesFX"; folder.Parent = workspace
local function attachAt(cf)
	local p = Instance.new("Part"); p.Anchored = true; p.Transparency = 1; p.Size = Vector3.one * 0.2
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.CFrame = cf; p.Parent = folder
	return p
end
-- v7 (2026-11-23, user: "the fire on the gloves properly wraps around the gloves to look like the gloves are on fire and
-- not the fire being inside the glove"): the flames are born on the OUTER SKIN of the armour - a cylinder of flame round
-- the cuff and a shell of flame round the fist (shaped emitters on Part carriers matched to the real glove pieces every
-- frame, ShapeStyle Surface + Outward) - then lick upward. A red-orange glow card + a dim warm light sit on the metal
-- (light, never a retexture). Replaces the Fire3D that was rooted at a point INSIDE the glove.
local SHELL_GREY, SHELL_TEXG = "rbxassetid://85414853497820", "rbxassetid://136255468090954"
-- pass 2 (Play check: sparse, and the baked flipbook's late frames went dark red = read as smoke): the GREY flipbook
-- tinted bright gold -> orange, so a dying flame cools to orange, never maroon; denser and bigger
local GOLD_FIRE = { core = Color3.fromRGB(255, 215, 110), mid = Color3.fromRGB(255, 150, 45), outer = Color3.fromRGB(255, 80, 15) }
local function palSeq(p) return ColorSequence.new({ ColorSequenceKeypoint.new(0, p.core), ColorSequenceKeypoint.new(0.35, p.mid), ColorSequenceKeypoint.new(1, p.outer) }) end
-- 2026-11-23: tune(char) = how the fire on that body burns right now (cutscenes): grow 0..1 (size), surge (taller + lashes),
-- flick 0..1 (sputtering), L / R / C = the same grow for one hand / the crown only. shells[char] = the live shells.
local tunes, shells = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local PLAIN = { grow = 1, surge = 0, flick = 0, L = 1, R = 1, C = 1 }
local function tune(char)
	local t = tunes[char]
	if not t then t = table.clone(PLAIN); tunes[char] = t end
	return t
end
local function gloveShell(char, side, la, hand, temp)
	local o = { grow = 1, boost = {} }
	if not temp then shells[char] = shells[char] or {}; shells[char][side] = o end
	local q = (Fire3D.quality and Fire3D.quality()) or 1
	local function emitter(parent, shape, rate)
		local e = Instance.new("ParticleEmitter")
		e.Texture = SHELL_TEXG; e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4; e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		e.Shape = shape; e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface; e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
		e.EmissionDirection = Enum.NormalId.Top; e.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp      -- 2026-11-23 (user: "a sideways looking piece emits"): always upright, never lying along a sideways velocity
		e.LightEmission = 0.6; e.LightInfluence = 0; e.Brightness = 1.2; e.ZOffset = 0
		e.Speed = NumberRange.new(0.2, 0.6); e.Drag = 1.2; e.Acceleration = Vector3.new(0, 4, 0)
		e.Lifetime = NumberRange.new(0.45, 0.75)
		e.Rotation = NumberRange.new(-20, 20); e.RotSpeed = NumberRange.new(-30, 30)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.35, 0.42), NumberSequenceKeypoint.new(1, 0.1) })
		e.Color = palSeq(GOLD_FIRE); e.Rate = rate * q
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.2, 0.5), NumberSequenceKeypoint.new(0.7, 0.67), NumberSequenceKeypoint.new(1, 1) })
		e.Parent = parent
		return e
	end
	o.cuffP = attachAt(CFrame.new()); o.fistP = attachAt(CFrame.new())
	o.cuff = emitter(o.cuffP, Enum.ParticleEmitterShape.Cylinder, 0)
	o.fist = emitter(o.fistP, Enum.ParticleEmitterShape.Sphere, 0)
	-- 2026-11-23 (user: "encased in flames but not to the point where it is no longer visible, kinda like a flame aura"):
	-- (1) an AURA layer - soft, see-through flames on the skin of ONE box that wraps the whole glove (cuff to knuckles),
	--     rising slowly, so the whole gauntlet sits inside a flickering envelope of fire;
	o.auraP = attachAt(CFrame.new())
	o.aura = emitter(o.auraP, Enum.ParticleEmitterShape.Box, 0)
	o.aura.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.4, 0.45), NumberSequenceKeypoint.new(1, 0.1) })
	o.aura.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.55), NumberSequenceKeypoint.new(0.7, 0.75), NumberSequenceKeypoint.new(1, 1) })
	o.aura.Speed = NumberRange.new(0.3, 0.8); o.aura.Acceleration = Vector3.new(0, 4.5, 0)
	o.aura.Lifetime = NumberRange.new(0.45, 0.7); o.aura.ZOffset = 0.3
	local g = Instance.new("ParticleEmitter")
	g.Texture = "rbxassetid://118734239312179"; g.LightEmission = 1; g.LightInfluence = 0; g.Brightness = 1.1; g.ZOffset = -0.3
	g.Speed = NumberRange.new(0); g.Rate = 6; g.Lifetime = NumberRange.new(0.4, 0.6); g.LockedToPart = true
	g.Size = NumberSequence.new(1.0, 1.1)
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.78), NumberSequenceKeypoint.new(1, 1) })
	g.Color = ColorSequence.new(Color3.fromRGB(255, 95, 30)); g.Parent = o.fistP
	o.glow = g
	local L = Instance.new("PointLight"); L.Color = Color3.fromRGB(255, 120, 45); L.Range = 6; L.Brightness = 0.9; L.Shadows = false; L.Parent = o.fistP
	o.light = L
	-- 2026-11-23: the fire itself = soft-flame CARDS (world-space, not camera-facing) rooted on the armour: a collar round the
	-- wrist/cuff streaming up the forearm + a crest on the back of the fist (Tsuna: the fire sits on hand and wrist)
	o.cards = {}
	local function card(kind, i, n, w, h) table.insert(o.cards, { kind = kind, i = i, n = n, ang = i / n * math.pi * 2, c = Cards.new({ w = w, h = h, fps = 15 + (i % 3) * 2, bright = 1.5, alpha = 0.9 }) }) end
	for i = 1, 8 do card("cuff", i, 8, 0.85, (i % 2 == 0) and 1.25 or 1) end
	for i = 1, 7 do card("fist", i, 7, 0.75, (i % 2 == 0) and 1.05 or 0.85) end
	-- ULTIMATE LASHES (2026-11-23, user: "make ultimate mode fire more aggressive"): long tongues that whip out of the armour,
	-- each on its own short random cycle (a new place, length and lean every time)
	for i = 1, 7 do card("lash", i, 7, 0.6, 2.2); o.cards[#o.cards].c:show(false) end
	-- PALM reach (trial on the Test Dummy, user: "make the dummies glove fire reach closer to the palm"): the fist flames start
	-- lower and a ring of flames is rooted round the palm and fingers. Any character can get it: attribute XGPalmFire = true
	local palm = char:GetAttribute("XGPalmFire") ~= false          -- 2026-11-23 (user: "yes, both states"): on everyone now; XGPalmFire = false turns it off
	-- 2026-11-23 (user: "make the fire on the palm wrap around the palm so it looks like its on it and not floating around it"):
	-- every palm flame is glued to the real hand. SKIN = cards lying on the palm's own faces (glove space, in fractions of its
	-- half size: px, py, pz = root, nx, nz = the way that patch of skin faces); FINGER = two crossed cards run THROUGH each
	-- finger, wider than it, so the flame licks out all round the finger itself.
	if palm then
		local n = 0
		local function skin(px, py, pz, nx, nz, w, h)
			n += 1; card("skin", n, 1, w, h)
			local k = o.cards[#o.cards]; k.p, k.nrm = Vector3.new(px, py, pz), Vector3.new(nx, 0, nz).Unit
		end
		for _, s in ipairs({ -1, 1 }) do          -- palm face and back of the hand: a low row + an upper row
			local fx = (s == (side == "L" and 1 or -1)) and 1.04 or 0.86          -- the back of the hand carries the raised emblem: lie on top of it
			for _, z in ipairs({ -0.62, 0, 0.62 }) do skin(fx * s, -0.86, z, s, z * 0.35, 0.6, 0.95) end
			for _, z in ipairs({ -0.3, 0.34 }) do skin((fx - 0.02) * s, -0.3, z, s, z * 0.3, 0.5, 0.7) end
			skin(0, -0.8, 0.9 * s, 0, s, 0.6, 0.9)          -- the two edges of the hand
			for _, q in ipairs({ -1, 1 }) do skin(0.66 * q, -0.84, 0.76 * s, q, s, 0.42, 0.75) end          -- the four corners
		end
		for f = 0, 4 do for j = 0, 1 do n += 1; card("finger", n, 1, 0.78, 1); local k = o.cards[#o.cards]; k.f, k.j = f, j end end
	end
	local chains = {}          -- finger f -> { base part, last part } (4 = the thumb)
	local function chain(f, glove)
		local c = chains[f]
		if c and c[1].Parent and c[2].Parent then return c end
		local base = glove.Name .. (f == 4 and "__T" or ("__F" .. f))
		local first, last
		for s = 0, 3 do local p = char:FindFirstChild(base .. s); if p then first = first or p; last = p end end
		if not first or first == last then return nil end
		chains[f] = { first, last }
		return chains[f]
	end
	o.lean = Vector3.zero
	local function piece(kind)
		for _, pre in ipairs({ "Awk", "Base" }) do
			local p = char:FindFirstChild(pre .. kind .. "_" .. side); if p then return p end
		end
	end
	function o:step()
		if not (la.Parent and hand.Parent) then return end
		local cuff, glove = piece("Cuff"), piece("Glove")
		local elbow = la.Position + la.CFrame.UpVector * la.Size.Y * 0.5
		local wr = hand.Position + hand.CFrame.UpVector * hand.Size.Y * 0.4
		local ax = elbow - wr; if ax.Magnitude < 0.05 then return end
		local y = ax.Unit
		local x = y:Cross(Vector3.zAxis); if x.Magnitude < 0.1 then x = y:Cross(Vector3.xAxis) end
		if cuff then          -- a tube (cylinder axis = the carrier's Y = the forearm) just outside the cuff
			local s = cuff.Size
			local r = math.max(s.X, s.Y, s.Z) * 1.08
			self.cuffP.Size = Vector3.new(r, math.min(s.X, s.Y, s.Z) * 0.95, r)
			self.cuffP.CFrame = CFrame.fromMatrix(cuff.Position, x.Unit, y)
		else
			self.cuffP.Size = Vector3.new(1, ax.Magnitude * 0.6, 1)
			self.cuffP.CFrame = CFrame.fromMatrix(wr + y * ax.Magnitude * 0.3, x.Unit, y)
		end
		-- (2026-11-23, user: "i dont want the vfx to trail behind the player when flying") at speed the flames are LOCKED to
		-- the glove and hug it (slower, shorter licks) - the fist stays on fire, nothing is strewn behind you
		local fast = hand.AssemblyLinearVelocity.Magnitude > 22
		if fast ~= self.fast then
			self.fast = fast
			for _, e in ipairs({ self.cuff, self.fist, self.aura }) do
				e.LockedToPart = fast
				local au = e == self.aura          -- (the aura keeps its own slower, softer licks)
				e.Speed = fast and NumberRange.new(0.2, 0.6) or (au and NumberRange.new(0.3, 0.8) or NumberRange.new(0.2, 0.6))
				e.Acceleration = Vector3.new(0, fast and 3 or (au and 4.5 or 4), 0)
			end
		end
		if cuff and glove then          -- the aura box: from the cuff to the knuckles, a little bigger than the armour
			local a, b = cuff.Position, glove.Position + (glove.Position - cuff.Position).Unit * glove.Size.Magnitude * 0.25
			local ay = (b - a); local len = ay.Magnitude
			if len > 0.05 then
				local yy = ay.Unit
				local xx = yy:Cross(Vector3.zAxis); if xx.Magnitude < 0.1 then xx = yy:Cross(Vector3.xAxis) end
				local w = math.max(cuff.Size.X, cuff.Size.Y, cuff.Size.Z) * 1.15
				self.auraP.Size = Vector3.new(w, len + w * 0.35, w)
				self.auraP.CFrame = CFrame.fromMatrix((a + b) / 2, xx.Unit, yy)
			end
		end
		do
			local t = os.clock()
			local vel = hand.AssemblyLinearVelocity
			self.lean = self.lean:Lerp(vel.Magnitude > 3 and -vel.Unit * math.min(0.85, vel.Magnitude / 45) or Vector3.zero, 0.15)
			local z = x.Unit:Cross(y)
			local cs = cuff and cuff.Size or Vector3.new(1.1, 1.1, 1.1)
			local R = math.max(cs.X, cs.Y, cs.Z) * 0.46
			local cc = cuff and cuff.Position or (elbow + wr) / 2
			local half = math.min(cs.X, cs.Y, cs.Z) * 0.35
			local gc = glove and glove.Position or hand.Position
			local gr = glove and math.max(glove.Size.X, glove.Size.Y, glove.Size.Z) * 0.42 or 0.45
			local A = self.agg and 1 or 0
			local tn = tunes[char] or PLAIN
			local surge = tn.surge
			for _, v in pairs(self.boost) do surge += v end
			local gk = math.clamp(tn.grow * tn[side] * self.grow, 0, 1.3)
			local ak = gk < 0.04 and 0 or 1
			if tn.flick > 0 and math.noise(t * 11, side == "L" and 3.3 or 9.1) * 2 + 0.5 < tn.flick then ak *= 0.12 end
			local function put(k, root, up, across, kw, kh)
				if gk < 0.04 then return end
				k.c:place(root, up, across, kw * (0.35 + 0.65 * gk), kh * gk * (1 + 0.6 * surge))
			end
			local function fadeK(k, a) k.c:fade(a * ak) end
			self.glow.Enabled = self.vis ~= false and ak > 0; self.light.Enabled = self.vis ~= false and ak > 0
			for _, k in ipairs(self.cards) do
				if k.kind == "lash" then
					local lashOn = (A == 1 or surge > 0.5) and self.vis ~= false and ak > 0
					if k.shown ~= lashOn then k.shown = lashOn; k.c:show(lashOn) end
					if lashOn then
						if not k.t0 or t > k.t0 + k.dur then
							k.t0 = t + math.random() * 0.18; k.dur = 0.26 + math.random() * 0.26; k.ra = math.random() * 6.283; k.onFist = math.random() < 0.55
							k.c.h = 1.5 + math.random() * 1.5; k.tw = (math.random() - 0.5) * 1.1; k.c.phase = math.random() * 16
						end
						local q = math.clamp((t - k.t0) / k.dur, 0, 1)
						local rad = x.Unit * math.cos(k.ra) + z * math.sin(k.ra)
						local tan = z * math.cos(k.ra) - x.Unit * math.sin(k.ra)
						local root = (k.onFist and (gc + rad * gr * 0.9) or (cc + rad * R)) + y * 0.35 * q
						local up = y * 0.6 + rad * 0.5 + Vector3.yAxis * 0.5 + tan * k.tw * q + self.lean
						k.c:step(t); put(k, root, up.Unit, tan, 1 - 0.5 * q, 0.15 + 0.85 * (1 - (1 - math.min(1, q / 0.4)) ^ 3))
						fadeK(k, t < k.t0 and 0 or (q > 0.45 and 1 - (q - 0.45) / 0.55 or 0.95))
					end
					continue
				end
				local a = k.ang + (0.18 + 0.16 * A) * math.sin(t * (1.7 + 2.2 * A) + k.i)
				local rad = x.Unit * math.cos(a) + z * math.sin(a)
				local tan = z * math.cos(a) - x.Unit * math.sin(a)
				local sway = tan * (0.14 + 0.2 * A) * math.sin(t * (4.3 + 5 * A) + k.i * 1.9)
				local root, up
				if k.kind == "skin" or k.kind == "finger" then
					local g = glove and glove.CFrame
					local shown = g ~= nil
					local fl = (1 + (0.12 + 0.1 * A) * math.sin(t * (7.1 + 8 * A) + k.i * 2.3)) * (1 + 0.25 * A)
					if g and k.kind == "skin" then
						local hs = glove.Size / 2
						local nw = g:VectorToWorldSpace(k.nrm)
						local gy = g.UpVector:Dot(y) >= 0 and g.UpVector or -g.UpVector
						local s = g:VectorToWorldSpace(Vector3.new(-k.nrm.Z, 0, k.nrm.X))
						local pw = g * Vector3.new(k.p.X * hs.X, 0, k.p.Z * hs.Z) + gy * (k.p.Y * hs.Y) + nw * 0.03
						local u2 = gy + nw * (0.07 + 0.05 * math.sin(t * 3.1 + k.i)) + s * (0.1 + 0.1 * A) * math.sin(t * (4.3 + 5 * A) + k.i * 1.9) + self.lean * 0.4
						k.c:step(t); put(k, pw, u2.Unit, s, 1, fl)
					elseif g then
						local c = chain(k.f, glove)
						shown = c ~= nil
						if c then
							local d = c[1].Position - c[2].Position
							local dl = d.Magnitude
							if dl > 0.05 then
								local du = d / dl
								local s = du:Cross(g.LookVector); s = s.Magnitude > 0.1 and s.Unit or du:Cross(g.RightVector).Unit
								local s2 = du:Cross(s)
								local ac = k.j == 0 and (s + s2) or (s - s2)
								local u2 = du + ac.Unit * 0.08 * math.sin(t * 5.3 + k.i * 1.7) + self.lean * 0.3
								k.c:step(t); put(k, c[2].Position - du * 0.2, u2.Unit, ac, 1, (dl + 0.55) * fl)
							end
						end
					end
					fadeK(k, shown and 0.9 or 0)
					continue
				elseif palm and k.kind == "fist" then          -- the upper hand, up to the cuff: rooted on the skin too
					root = gc + (glove and glove.CFrame:VectorToWorldSpace(Vector3.new(math.cos(k.ang) * glove.Size.X * 0.42, 0, math.sin(k.ang) * glove.Size.Z * 0.42)) or rad * 0.35) + y * 0.02
					up = y + rad * 0.12 + sway * 0.6 + self.lean * 0.5
				elseif k.kind == "cuff" then
					root = cc - y * half + rad * R
					up = y * 0.75 + rad * 0.34 + Vector3.yAxis * 0.4 + sway + self.lean
				else
					root = gc + rad * gr - y * 0.12
					up = y * 0.45 + rad * 0.5 + Vector3.yAxis * 0.55 + sway + self.lean
				end
				local b = (1 + (0.1 + 0.1 * A) * math.sin(t * (7.1 + 8 * A) + k.i * 2.3)) * (1 + 0.38 * A)          -- Ultimate: ~40% taller, faster, wilder
				fadeK(k, 0.9); k.c:step(t); put(k, root, up.Unit, (k.i % 2 == 0) and tan or (tan * 0.55 + rad), 1, b)      -- petals lie on the skin, half-fins stand off it (never fully edge-on)
			end
		end
		local gp = glove and glove.Position or hand.Position
		self.fistP.Size = Vector3.one * (glove and math.max(glove.Size.X, glove.Size.Y, glove.Size.Z) * 1.2 or 1)
		self.fistP.CFrame = CFrame.new(gp)
	end
	function o:SetVisible(v)
		self.vis = v
		for _, k in ipairs(self.cards) do if k.kind == "lash" then k.shown = nil; if not v then k.c:show(false) end else k.c:show(v) end end
		self.cuff.Enabled = v; self.fist.Enabled = v; self.aura.Enabled = v; self.glow.Enabled = v; self.light.Enabled = v
	end
	function o:SetPalette(pal)
		for _, e in ipairs({ self.cuff, self.fist, self.aura }) do
			e.Color = palSeq(pal or GOLD_FIRE)
			-- gold = the Pew flame; a tinted (blue) palette = the grey eroding flame, early frames only (Pew is gold-baked, late frames are holey)
			e.Texture = pal and SHELL_GREY or SHELL_TEXG
			e.FlipbookMode = pal and Enum.ParticleFlipbookMode.Loop or Enum.ParticleFlipbookMode.OneShot
			e.FlipbookFramerate = NumberRange.new(10)
		end
		self.agg = pal ~= nil
		for _, k in ipairs(self.cards) do
			k.c:texture(pal and Cards.BLUE or Cards.GOLD)
			k.c.fps = (pal and 25 or 15) + (k.i % 3) * 2
		end
		self.light.Brightness = pal and 1.4 or 0.9
		self.glow.Color = ColorSequence.new(pal and pal.mid or Color3.fromRGB(255, 95, 30))
		self.light.Color = pal and pal.mid or Color3.fromRGB(255, 120, 45)
	end
	function o:SetBrightnessK() end
	function o:Destroy()
		if shells[char] and shells[char][side] == self then shells[char][side] = nil end
		for _, k in ipairs(self.cards) do k.c:destroy() end
		self.cuff.Enabled = false; self.fist.Enabled = false; self.aura.Enabled = false; self.glow.Enabled = false; self.light.Enabled = false
		task.delay(0.8, function() self.cuffP:Destroy(); self.fistP:Destroy(); self.auraP:Destroy() end)
	end
	return o
end
-- the forehead crown: 5 tongues fanned across the brow + 3 standing front-to-back, so it is a crown from the side as well
local function crown(char, head, getBase)
	local o = { cards = {}, k = 1 }
	shells[char] = shells[char] or {}; shells[char].crown = o
	for i, deg in ipairs({ -52, -26, 0, 26, 52 }) do table.insert(o.cards, { deg = deg, side = false, i = i, c = Cards.new({ w = 0.62, h = 1.2 - math.abs(deg) * 0.007, fps = 14 + i % 3, bright = 1.5 }) }) end
	for i, deg in ipairs({ -38, 4, 30 }) do table.insert(o.cards, { deg = deg, side = true, i = i + 5, c = Cards.new({ w = 0.55, h = 0.95 - math.abs(deg) * 0.006, fps = 13 + i, bright = 1.4 }) }) end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	o.lean = Vector3.zero
	function o:step()
		local b = getBase and getBase(); if not b then return end
		local t, cf = os.clock(), head.CFrame
		local v = hrp and hrp.AssemblyLinearVelocity or Vector3.zero
		self.lean = self.lean:Lerp(v.Magnitude > 4 and -v.Unit * math.min(0.9, v.Magnitude / 50) or Vector3.zero, 0.12)
		local tn = tunes[char] or PLAIN
		local gk = math.clamp(tn.grow * tn.C, 0, 1.3)
		local ak = gk < 0.04 and 0 or 1
		if tn.flick > 0 and math.noise(t * 12, 5.7) * 2 + 0.5 < tn.flick then ak = 0.12 end
		for _, k in ipairs(self.cards) do
			k.c:fade(ak)
			local A = self.ult and 1 or 0
			local r = math.rad(k.deg) + (0.07 + 0.07 * A) * math.sin(t * (3.7 + 4 * A) + k.i * 1.7)
			local out = k.side and cf.LookVector or cf.RightVector
			local up = cf.UpVector * math.cos(r) + out * math.sin(r) - cf.LookVector * 0.22 + self.lean
			local root = b + out * math.sin(r) * 0.16 * self.k - cf.UpVector * 0.12
			local kh = self.k * (1 + 0.14 * A) * (1 + (0.09 + 0.1 * A) * math.sin(t * (6.3 + 8 * A) + k.i * 2.1))
			k.c:step(t); if gk >= 0.04 then k.c:place(root, up.Unit, out, self.k * (0.4 + 0.6 * gk), kh * gk * (1 + 0.7 * tn.surge)) end
		end
	end
	function o:SetUlt(u) self.ult = u; self.k = u and 1.45 or 1; for _, k in ipairs(self.cards) do k.c.fps = (u and 24 or 14) + k.i % 3; k.c:texture(u and Cards.BLUE or Cards.GOLD) end end
	function o:Destroy() for _, k in ipairs(self.cards) do k.c:destroy() end end
	return o
end
-- hold(hand): the SAME fire for a hand that is doing something. A lit glove (Dying Will / Ultimate) flares up; an unlit one (base
-- state) catches fire for as long as it is held. Handle: SetHeight(h), Destroy() (stands in for a Fire3D held flame)
local function hold(hand, height, blue)
	local char = hand.Parent
	local side = hand.Name == "LeftHand" and "L" or "R"
	local la = char and char:FindFirstChild((side == "L" and "Left" or "Right") .. "LowerArm")
	local h = { h = height or 1 }
	local sh = char and shells[char] and shells[char][side]
	if sh then
		sh.boost[h] = 0.4
		function h:SetHeight(v) if sh.boost[h] then sh.boost[h] = math.clamp(v * 0.5, 0.1, 1.1) end end
		function h:Destroy() sh.boost[h] = nil end
	elseif la then
		local o = gloveShell(char, side, la, hand, true)
		o.grow = 0; o:SetPalette(blue or nil); o:SetVisible(true); o.agg = blue ~= nil
		local want, dead = math.clamp(h.h * 0.8, 0.3, 1.15), nil
		local conn
		conn = game:GetService("RunService").RenderStepped:Connect(function(dt)
			if not hand.Parent or (dead and o.grow < 0.05) then conn:Disconnect(); o:Destroy(); return end
			o.grow += ((dead and 0 or want) - o.grow) * math.min(1, dt * (dead and 14 or 10))
			o:step()
		end)
		function h:SetHeight(v) want = math.clamp(0.25 + v * 0.65, 0.2, 1.2) end
		function h:Destroy() dead = true end
	else
		function h:SetHeight() end
		function h:Destroy() end
	end
	function h:SetBrightnessK() end
	function h:SetVisible() end
	function h:SetStyle() end
	function h:SetPalette() end
	return h
end
return { shell = gloveShell, crown = crown, hold = hold, tune = tune, shells = shells }
