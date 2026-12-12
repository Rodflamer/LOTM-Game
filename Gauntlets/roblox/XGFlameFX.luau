-- ReplicatedStorage.EmberGauntlets.XGFlameFX (2026-11-23): every MOVE effect in the same fire as the gloves.
-- User: "the fire on the awakened / ultimate state is absolutely perfect: rework move vfx / cutscene vfx to fit this style".
-- So bursts, jets, held fires, blooms, pillars and rings are all built from the flame CARDS (XGCards: world-space, not
-- camera-facing), gold in base / Dying Will and blue in Ultimate. Same call shapes as Fire3D (it stands in for it).
local RunService = game:GetService("RunService")
local Cards = require(script.Parent:WaitForChild("XGCards"))
local Base = require(script.Parent:WaitForChild("Fire3D"))
local M = setmetatable({ base = Base, cards = Cards }, { __index = Base })
local folder = workspace:FindFirstChild("XGlovesFX") or Instance.new("Folder")
folder.Name = "XGlovesFX"; folder.Parent = workspace
local Y = Vector3.yAxis
local GLOW, RING = "rbxassetid://118734239312179", "rbxassetid://112886548269748"
local function rnd(a, b) return a + math.random() * (b - a) end
local function q() return (Base.quality and Base.quality()) or 1 end
local function basis(dir)
	local u = dir:Cross(math.abs(dir.Y) > 0.9 and Vector3.xAxis or Y).Unit
	return u, dir:Cross(u)
end
local function carrier(cf)
	local p = Instance.new("Part"); p.Anchored = true; p.Transparency = 1; p.Size = Vector3.one * 0.2
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.CFrame = cf or CFrame.new(); p.Parent = folder
	return p
end
local function NS(...) local k, t = {}, { ... } for i = 1, #t, 2 do k[#k + 1] = NumberSequenceKeypoint.new(t[i], t[i + 1]) end return NumberSequence.new(k) end

-- ------------------------------------------------------------------ whose fire is it? (the client sets M.cur before every handler)
M.cur = nil
function M.blue() local c = M.cur; return c ~= nil and c.Parent ~= nil and c:GetAttribute("XGUlt") == true end
function M.tex() return M.blue() and Cards.BLUE or Cards.GOLD end
-- a warm colour becomes the Ultimate's blue of the same strength (ice and white are left alone)
function M.tint(c)
	if not c or not M.blue() or c.B >= c.R - 0.02 then return c end
	if c.B > 0.7 then return Color3.fromRGB(225, 242, 255) end
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(math.clamp(0.57 + (0.12 - h) * 0.45, 0.55, 0.63), s * 0.82, v)
end

-- ------------------------------------------------------------------ which way fire points (2026-11-23, user: "the tip of the
-- fire facing the top of the player's arm, following the same rules as the fire on the arms"): a flame held in / thrown from a
-- hand is rooted at the knuckles (or out in the stream) and its TIP points back along the forearm to the shoulder
function M.armDir(hand)
	local la = hand.Parent and hand.Parent:FindFirstChild((hand.Name == "LeftHand" and "Left" or "Right") .. "LowerArm")
	if not la then return Y end
	local y = (la.Position + la.CFrame.UpVector * la.Size.Y * 0.5) - (hand.Position - hand.CFrame.UpVector * hand.Size.Y * 0.5)
	if y.Magnitude < 0.05 then return Y end
	return (y.Unit * 0.82 + Y * 0.24).Unit
end
function M.fistBase(hand) return hand.Parent and hand.Position - hand.CFrame.UpVector * 0.55 or nil end

-- ------------------------------------------------------------------ one loop drives everything
local live = {}
RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	for o in pairs(live) do
		local ok, keep = pcall(o.step, o, t, dt)
		if not ok or not keep then live[o] = nil; pcall(o.kill, o) end
	end
end)
local function run(o)
	o.t0 = os.clock()
	o.kill = o.kill or function(s) for _, k in ipairs(s.cards) do k.c:destroy() end end
	live[o] = true
	return o
end
local function out3(x) return 1 - (1 - math.clamp(x, 0, 1)) ^ 3 end

-- ------------------------------------------------------------------ ERUPTION (impacts, launches)
local recent = {}
local function nearRecent(pos, r)
	local now = os.clock()
	for i = #recent, 1, -1 do
		if now - recent[i].t > 0.18 then table.remove(recent, i)
		elseif (recent[i].p - pos).Magnitude < r then return true end
	end
	return false
end
function M.burst(pos, size, n, upBias, pal)
	size = math.min(size, 7)
	local up = math.clamp(upBias or 0.4, 0, 2)
	local count = math.max(3, math.floor(math.clamp((n or 7) * 0.6, 3, 8) * q() + 0.5))
	local tex = pal and Cards.BLUE or M.tex()
	table.insert(recent, { p = pos, t = os.clock() })
	local o = { cards = {} }
	local roll = math.random() * 6.28
	for i = 1, count do
		local y = 1 - 2 * (i - 0.5) / count
		local a, r = roll + i * 2.4, math.sqrt(1 - y * y)
		local d = (Vector3.new(math.cos(a) * r, y * 0.8, math.sin(a) * r) + Y * up * 0.8)
		d = d.Magnitude > 0.05 and d.Unit or Y
		local k = rnd(0.8, 1.2)
		local u, v = basis(d)
		o.cards[i] = { d = d, ac = (i % 2 == 0) and u or v, life = rnd(0.34, 0.52), c = Cards.new({ w = size * 0.85 * k, h = size * 1.55 * k, fps = 26, tex = tex, bright = 1.7, far = 500 }) }
	end
	local lp = carrier(CFrame.new(pos))
	local L = Instance.new("PointLight"); L.Color = pal and pal.mid or M.tint(Color3.fromRGB(255, 190, 90)); L.Range = size * 7; L.Brightness = 2.2; L.Shadows = false; L.Parent = lp
	function o:step(t)
		local any = false
		for _, k in ipairs(self.cards) do
			local x = (t - self.t0) / k.life
			if x < 1 then
				any = true
				local g = out3(x / 0.3)
				local dir = (k.d + Y * 0.8 * x).Unit          -- flames thrown out, then curling up as they rise
				k.c:step(t); k.c:place(pos + k.d * size * 0.75 * g + Y * size * 0.5 * x, dir, k.ac, (0.45 + 0.55 * g) * (1 - 0.5 * x), (0.4 + 0.6 * g) * (1 - 0.25 * x))
				k.c:fade(x < 0.5 and 1 or 1 - (x - 0.5) / 0.5)
			elseif not k.off then k.off = true; k.c:show(false) end
		end
		L.Brightness = 2.2 * math.max(0, 1 - (t - self.t0) / 0.4) ^ 2
		return any
	end
	function o:kill() for _, k in ipairs(self.cards) do k.c:destroy() end; lp:Destroy() end
	run(o)
end

-- ------------------------------------------------------------------ STREAM (palm jets, the blast). get() -> pos, dir
function M.jet(get, opts)
	opts = opts or {}
	local j = { cards = {}, len = opts.len or 4, width = opts.width or 1, life = opts.life or 0.28, rate = opts.rate or 40, on = true }
	local n = math.clamp(math.floor((6 + (opts.len or 4) * 0.35 + j.rate / 22) * q() + 0.5), 5, opts.n or 14)
	if opts.n then n = math.max(6, math.floor(opts.n * q())) end
	local tex = opts.pal and Cards.BLUE or M.tex()
	for i = 1, n do j.cards[i] = { ph = i / n, a = i * 2.4, k = rnd(0.85, 1.15), c = Cards.new({ w = 1, h = 1, fps = 26, tex = tex, bright = 1.7, far = 500 }) } end
	function j:Set(len, width, rate) self.len = len or self.len; self.width = width or self.width; self.rate = rate or self.rate end
	function j:step(t)
		if not self.on and t > self.off then return false end
		local pos, dir = get()
		if not pos or not dir or dir.Magnitude < 0.01 then for _, k in ipairs(self.cards) do k.c:fade(0) end return true end
		dir = dir.Unit
		local u, v = basis(dir)
		local fadeK = self.on and math.min(1, (t - self.t0) / 0.08) or math.max(0, (self.off - t) / 0.18)
		local L, W = math.max(0.1, self.len), math.max(0.15, self.width)
		local ch = math.max(W * 1.7, math.min(L * 0.42, W * 4.5))          -- each lick covers ~40% of the stream, so they overlap into one tongue
		for _, k in ipairs(self.cards) do
			local s = ((t - self.t0) / (self.life * 1.5) + k.ph) % 1
			local rad = u * math.cos(k.a + t * 2) + v * math.sin(k.a + t * 2)
			local h = ch * k.k * (0.55 + 0.55 * s)
			local w = W * (0.8 + 1.0 * s) * k.k * (1 - 0.25 * s * s)
			local at = pos + dir * (math.max(L * 0.6, L - ch * 0.95) * s)
			k.c:step(t)
			if opts.rev then k.c:place(at + dir * h * 0.96 + rad * W * 0.3 * (0.3 + s), (-dir - rad * 0.1).Unit, rad:Cross(dir), w, h)          -- rooted out in the stream, tip back at the hand
			else k.c:place(at + rad * W * 0.16 * s, (dir + rad * 0.14).Unit, rad:Cross(dir), w, h) end
			k.c:fade(fadeK * math.min(1, s / 0.1) * (s > 0.6 and 1 - (s - 0.6) / 0.4 or 1))
		end
		return true
	end
	function j:Stop() if self.on then self.on = false; self.off = os.clock() + 0.18 end end
	run(j)
	return j
end
function M.palmJet(get, dur, len, width, dirFn)
	local t0 = os.clock()
	local j
	j = M.jet(function()
		local x = (os.clock() - t0) / dur
		if x >= 1 then j:Stop() end
		local pos, n = get(); if not pos then return nil end
		local grow = math.min(1, x * 7) * (1 - math.clamp((x - 0.8) / 0.2, 0, 1) * 0.8)
		j:Set(len * math.max(0.05, grow))
		return pos, dirFn and dirFn() or n
	end, { len = len, width = width * 0.75, life = 0.2, rate = 40, rev = true })
end

-- ------------------------------------------------------------------ HELD FIRE (a fist, a ball in the palm). Same handle as Fire3D.new
function M.new(adornee, height, getBase, widthK, getDir, free)
	-- 2026-11-23: fire ON a hand is the gloves' own fire (XGGloveFire.hold), not a separate flame beside it
	if not free and getBase and adornee and (adornee.Name == "RightHand" or adornee.Name == "LeftHand") then return require(script.Parent.XGGloveFire).hold(adornee, height, M.blue() and { mid = Color3.fromRGB(60, 150, 255), outer = Color3.fromRGB(25, 80, 235), core = Color3.fromRGB(130, 205, 255) } or nil) end
	local f = { cards = {}, h = height or 1.2, wk = widthK or 1, alpha = 1, visible = true, on = true }
	local ball = getBase == nil
	local onHand = not ball and adornee and (adornee.Name == "RightHand" or adornee.Name == "LeftHand")
	if not getDir and adornee and (adornee.Name == "RightHand" or adornee.Name == "LeftHand") then getDir = function() return M.armDir(adornee) end end
	local n = ball and 8 or 6
	local tex = M.tex()
	for i = 1, n do f.cards[i] = { i = i, a = i / n * 6.283, y = 1 - 2 * (i - 0.5) / n, c = Cards.new({ w = 1, h = 1, fps = 18 + i % 4 * 2, tex = tex, bright = 1.6, alpha = 0.95, far = 400 }) } end
	function f:step(t)
		if not self.on and t > self.off then return false end
		local k0 = math.min(1, (t - self.t0) / 0.15) * (self.on and 1 or math.max(0, (self.off - t) / 0.2))
		local b
		if getBase then b = getBase() elseif adornee and adornee.Parent then b = adornee.Position end
		if not b then for _, k in ipairs(self.cards) do k.c:fade(0) end return self.on == false or (adornee and adornee.Parent ~= nil) end
		local dir = getDir and getDir() or Y
		dir = dir.Magnitude > 0.01 and dir.Unit or Y
		local u, v = basis(dir)
		local H, W = self.h * k0, self.h * self.wk * 0.5 * k0
		local ring = W * 0.42
		if onHand then b += dir * 0.22; ring = math.max(ring, 0.42 * k0 + 0.16 * W); H *= 1.35 end          -- wrapped round the OUTSIDE of the hand and cuff, sweeping up the arm (inside them it was hidden)
		for _, k in ipairs(self.cards) do
			local a = ball and k.i * 2.4 + t * 1.6 or k.a + 0.2 * math.sin(t * 2.1 + k.i)
			local rad = u * math.cos(a) + v * math.sin(a)
			local tan = v * math.cos(a) - u * math.sin(a)
			local fl = 1 + 0.14 * math.sin(t * 9 + k.i * 2.1)
			local up, root
			if ball then          -- licks standing out of a ball, all bent upward
				local r = math.sqrt(1 - k.y * k.y)
				local d = rad * r + dir * k.y * 0.8
				up = (d + dir * 0.75); root = b + d * H * 0.22 - dir * H * 0.12
			else
				up = dir + rad * (onHand and 0.2 or 0.28) + tan * 0.12 * math.sin(t * 5 + k.i * 1.7); root = b + rad * ring
			end
			up = up.Magnitude > 0.05 and up.Unit or dir
			k.c:step(t); k.c:place(root, up, (k.i % 2 == 0) and tan or (tan * 0.5 + rad), math.max(0.05, W * 1.15), math.max(0.05, H * fl * (ball and 0.75 or 1)))
			k.c:fade(self.visible and self.alpha or 0)
		end
		return true
	end
	function f:SetHeight(h) self.h = h end
	function f:SetBrightnessK(k) self.alpha = math.clamp(0.45 + k * 0.6, 0, 1) end
	function f:SetVisible(v) self.visible = v end
	function f:SetPalette(pal) for _, k in ipairs(self.cards) do k.c:texture(pal and Cards.BLUE or Cards.GOLD) end end
	function f:Destroy() if self.on then self.on = false; self.off = os.clock() + 0.2 end end
	run(f)
	return f
end

-- ------------------------------------------------------------------ the flash of a hit: a soft glow + a small flower of flame
function M.bloom(pos, r, dur, tint)
	local warm = not tint or tint.R >= tint.B
	local c = M.tint(tint or Color3.fromRGB(255, 170, 60))
	local p = carrier(CFrame.new(pos))
	local function g(size, life, tr, col)
		local e = Instance.new("ParticleEmitter"); e.Texture = GLOW; e.Rate = 0; e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 1.6
		e.Speed = NumberRange.new(0); e.Lifetime = NumberRange.new(life); e.Size = NS(0, size, 1, size * 1.15); e.Transparency = NS(0, tr, 1, 1); e.Color = ColorSequence.new(col); e.Parent = p; e:Emit(1)
	end
	r = math.min(r, 6)
	g(r * 0.5, 0.07, 0.15, c:Lerp(Color3.new(1, 1, 1), 0.6))
	g(r * 1.5, dur, 0.55, c)
	task.delay(dur + 0.2, p.Destroy, p)
	if warm and r >= 0.9 then task.delay(0.06, function() if not nearRecent(pos, r * 1.5 + 2) then M.burst(pos, r * 0.6, 6, 0.35) end end) end
end

-- ------------------------------------------------------------------ crossed ribbons of fire (two real planes + a thin hot line), not a camera-facing strip
function M.fireBeam(TEX)
	local h = carrier()
	local function mk(roll, face, z, bright)
		local a0 = Instance.new("Attachment"); a0.Parent = h
		local a1 = Instance.new("Attachment"); a1.Parent = h
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = face; b.Segments = 8; b.LightEmission = 1; b.LightInfluence = 0; b.ZOffset = z
		b.TextureMode = Enum.TextureMode.Wrap; b.TextureSpeed = 2.4; b.Brightness = bright; b.Parent = h
		return { b = b, a0 = a0, a1 = a1, roll = roll }
	end
	local A, B, C = mk(0, false, 0, 1.5), mk(math.pi / 2, false, 0, 1.5), mk(0, true, 0.3, 1.6)
	local blue = M.blue()
	for _, x in ipairs({ A, B }) do x.b.Texture = blue and TEX.streaks or TEX.fire; x.b.Color = ColorSequence.new(blue and Color3.fromRGB(150, 210, 255) or Color3.new(1, 1, 1), blue and Color3.fromRGB(50, 120, 255) or Color3.new(1, 1, 1)) end
	C.b.Color = ColorSequence.new(blue and Color3.fromRGB(225, 242, 255) or Color3.fromRGB(255, 240, 200))
	C.b.Enabled = false          -- (no hot line down the middle: it read as a thin white stick)
	local o = { h = h, halo = A.b, body = B.b, core = C.b }
	function o.set(pos, dir, L, W, fade)
		fade = fade or 0
		local u = basis(dir)
		local f0 = CFrame.fromMatrix(pos, dir, u)
		for _, x in ipairs({ A, B, C }) do
			local cf = f0 * CFrame.Angles(x.roll, 0, 0)
			x.a0.WorldCFrame = cf; x.a1.WorldCFrame = cf + dir * L
		end
		for _, x in ipairs({ A, B }) do
			x.b.Width0, x.b.Width1 = W * 0.6, W * 1.6; x.b.TextureLength = W * 3
			x.b.Transparency = NS(0, 0.35 + 0.65 * fade, 0.15, 0.1 + 0.9 * fade, 0.7, 0.35 + 0.65 * fade, 1, 1)
		end
		C.b.Width0, C.b.Width1 = W * 0.16, W * 0.1
		C.b.Transparency = NS(0, 0.2 + 0.8 * fade, 0.6, 0.45 + 0.55 * fade, 1, 1)
	end
	function o.destroy() h:Destroy() end
	return o
end

-- ------------------------------------------------------------------ set pieces (cutscenes, slams)
-- PILLAR: a column of tall flames round the body; get() = its foot. blue = force the palette (the Ultimate turns blue AT the blast)
function M.pillar(get, H, W, life, blue)
	local tex = (blue == nil and M.tex()) or (blue and Cards.BLUE or Cards.GOLD)
	local o = { cards = {} }
	local function add(n, r, h, w, lean, ph) for i = 1, n do table.insert(o.cards, { a = i / n * 6.283 + ph, r = r, h = h * rnd(0.85, 1.15), w = w, lean = lean, i = #o.cards, c = Cards.new({ w = 1, h = 1, fps = 24, tex = tex, bright = 1.7, far = 600 }) }) end end
	add(5, W * 0.16, H, W * 0.75, 0.02, 0); add(7, W * 0.42, H * 0.62, W * 0.62, 0.14, 0.4); add(8, W * 0.66, H * 0.34, W * 0.5, 0.42, 0.9)
	local last
	function o:step(t)
		local x = (t - self.t0) / life
		if x >= 1 then return false end
		local b = get() or last; last = b
		if not b then return false end
		local g = out3((t - self.t0) / 0.24)
		local f = x > 0.5 and (x - 0.5) / 0.5 or 0
		for _, k in ipairs(self.cards) do
			local a = k.a + t * 1.1 * (k.i % 2 == 0 and 1 or 0.6)
			local rad = Vector3.new(math.cos(a), 0, math.sin(a))
			local fl = 1 + 0.12 * math.sin(t * 11 + k.i * 1.9)
			k.c:step(t); k.c:place(b + rad * k.r * (0.5 + 0.5 * g) * (1 + 0.5 * f), (Y + rad * k.lean).Unit, Vector3.new(-rad.Z, 0, rad.X), k.w * (1 - 0.55 * f), k.h * g * fl * (1 - 0.35 * f))
			k.c:fade(1 - f * f)
		end
		return true
	end
	run(o)
end
-- RING: flames standing on a surface, rolling outward from r0 to r1
function M.ring(pos, normal, r0, r1, life, o2)
	o2 = o2 or {}
	local n0 = normal.Unit
	local u, v = basis(n0)
	local tex = (o2.blue == nil and M.tex()) or (o2.blue and Cards.BLUE or Cards.GOLD)
	local n = math.clamp(math.floor((8 + r1 * 0.6) * q()), 8, 22)
	local h = o2.h or (0.9 + r1 * 0.16)
	local o = { cards = {} }
	for i = 1, n do o.cards[i] = { i = i, a = i / n * 6.283 + rnd(-0.1, 0.1), k = rnd(0.75, 1.2), c = Cards.new({ w = 1, h = 1, fps = 24, tex = tex, bright = 1.7, far = 600 }) } end
	function o:step(t)
		local x = (t - self.t0) / life
		if x >= 1 then return false end
		local r = r0 + (r1 - r0) * out3(x)
		local f = x > 0.45 and (x - 0.45) / 0.55 or 0
		for _, k in ipairs(self.cards) do
			local rad = u * math.cos(k.a) + v * math.sin(k.a)
			local tan = v * math.cos(k.a) - u * math.sin(k.a)
			k.c:step(t); k.c:place(pos + rad * r * (0.94 + 0.12 * (k.k - 0.75)), (n0 * 0.85 + rad * 0.5 + tan * 0.1 * math.sin(t * 8 + k.i)).Unit, tan, math.max(0.4, math.min(r * 6.283 / n * 1.35, h * 1.1)), h * k.k * math.min(1, x / 0.12) * (1 - 0.6 * f))
			k.c:fade(1 - f)
		end
		return true
	end
	run(o)
end
-- X: four long flames thrown out along the diagonals of the plane across dir (the X-Burner's explosion)
function M.cross(pos, dir, s, life, blue)
	local f = dir.Unit
	local u, v = basis(f)
	local tex = (blue == nil and M.tex()) or (blue and Cards.BLUE or Cards.GOLD)
	local o = { cards = {} }
	for i = 0, 3 do
		local a = math.rad(45 + 90 * i)
		local up = u * math.cos(a) + v * math.sin(a)
		local tan = f:Cross(up)
		for j = 0, 4 do          -- (check: three read as separate pieces) five overlapping licks per arm
			table.insert(o.cards, { up = up, ac = (j % 2 == 1) and f or tan, r = j * 0.15, c = Cards.new({ w = s * (0.42 - 0.055 * j), h = s * 0.62, fps = 26, tex = tex, bright = 1.8, far = 600 }) })
		end
	end
	function o:step(t)
		local x = (t - self.t0) / life
		if x >= 1 then return false end
		local g = out3(x / 0.25)
		for _, k in ipairs(self.cards) do
			k.c:step(t); k.c:place(pos + k.up * s * k.r * g, k.up, k.ac, (0.5 + 0.5 * g) * (1 - 0.6 * x), 0.3 + 0.7 * g)
			k.c:fade(x < 0.5 and 1 or 1 - (x - 0.5) / 0.5)
		end
		return true
	end
	run(o)
end
-- a HELD X of flame standing in a plane (X Guard). get() -> cf (its plane = the cf's XY)
function M.holdX(get, s, blue)
	local o = { cards = {}, on = true }
	local tex = blue and Cards.BLUE or M.tex()
	for i = 0, 3 do for j = 0, 2 do table.insert(o.cards, { a = math.rad(45 + 90 * i), j = j, c = Cards.new({ w = s * 0.34, h = s * 0.6, fps = 22, tex = tex, bright = 1.6, far = 400 }) }) end end
	function o:step(t)
		local f = self.on and math.min(1, (t - self.t0) / 0.12) or math.max(0, 1 - (t - self.off) / 0.16)
		if not self.on and f <= 0 then return false end
		local cf = get(); if not cf then return false end
		for _, k in ipairs(self.cards) do
			local a = k.a + 0.05 * math.sin(t * 5 + k.j * 2 + k.a)
			local up = cf:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0))
			local tan = cf:VectorToWorldSpace(Vector3.new(-math.sin(a), math.cos(a), 0))
			k.c:step(t); k.c:place(cf.Position + up * s * 0.22 * k.j, up, k.j == 1 and cf.LookVector or tan, 1 - 0.2 * k.j, f * (1 + 0.1 * math.sin(t * 9 + k.a + k.j)))
			k.c:fade(f)
		end
		return true
	end
	function o:Stop() if self.on then self.on = false; self.off = os.clock() end end
	run(o)
	return o
end
-- flames drawn INTO a point from all round (tips trailing outward)
function M.inflow(get, r, dur, n)
	local o = { cards = {} }
	for i = 1, n or 9 do
		local y = 1 - 2 * (i - 0.5) / (n or 9)
		local q2 = math.sqrt(1 - y * y)
		o.cards[i] = { d = Vector3.new(math.cos(i * 2.4) * q2, y, math.sin(i * 2.4) * q2), ph = i / (n or 9), c = Cards.new({ w = 0.6, h = 1.5, fps = 26, tex = M.tex(), bright = 1.6, far = 300 }) }
	end
	function o:step(t)
		local e = t - self.t0
		if e >= dur then return false end
		local p = get(); if not p then return false end
		for _, k in ipairs(self.cards) do
			local s = (e / 0.4 + k.ph) % 1
			local u = basis(k.d)
			k.c:step(t); k.c:place(p + k.d * r * (1 - s) ^ 1.4, k.d, u, 0.5 + 0.5 * (1 - s), 1)
			k.c:fade(math.min(1, s / 0.25) * math.min(1, (dur - e) / 0.15) * (s > 0.85 and (1 - s) / 0.15 or 1))
		end
		return true
	end
	run(o)
end
-- a CAPE of flame hung from the shoulders, tips trailing down and back. get() -> the shoulder line's cf, drag (world vector)
function M.cape(get, dur)
	local o = { cards = {} }
	local tex = M.tex()
	local cloth = {}
	for row = 0, 2 do for i = 1, 5 do
		local p = Instance.new("Part"); p.Name = "Mantello"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Color = Color3.fromRGB(14, 13, 16); p.Material = Enum.Material.Fabric; p.Size = Vector3.new(0.62 + 0.12 * row, 1.32, 0.07); p.Parent = folder
		table.insert(cloth, p)
		table.insert(o.cards, { i = i, row = row, cloth = p, c = Cards.new({ w = 1.05, h = 2.3, fps = 18, tex = tex, bright = 1.5, alpha = 0.95, far = 400 }) }) end end
	function o:step(t)
		local e = t - self.t0
		if e >= dur then return false end
		local cf, drag = get(); if not cf then return false end
		local g = out3(e / 0.35)
		local f = e > dur - 0.4 and (dur - e) / 0.4 or 1
		for _, k in ipairs(self.cards) do
			local x = (k.i - 3) * 0.48 * (1 + 0.22 * k.row)
			local wave = math.sin(t * 4.5 + k.i * 1.3 - k.row * 0.9)
			local root = cf:PointToWorldSpace(Vector3.new(x, -0.1 - 1.15 * k.row * g, 0.1 + (0.28 + 0.12 * wave) * k.row))
			local up = -Y * 0.95 - cf.LookVector * (0.22 + 0.16 * wave) + cf.RightVector * (k.i - 3) * 0.07 + (drag or Vector3.zero)
			k.c:step(t); k.c:place(root, up.Unit, cf.RightVector + cf.LookVector * 0.25 * ((k.i + k.row) % 2 == 0 and 1 or -1), 1, math.max(0.05, g) * (1 + 0.08 * wave))
			local up2 = up.Unit
			local x2 = (cf.RightVector - up2 * cf.RightVector:Dot(up2)).Unit
			k.cloth.CFrame = CFrame.fromMatrix(root + up2 * 0.62 * g, x2, up2); k.cloth.Transparency = 1 - math.min(1, g) * f
			k.c:fade((k.row == 2 and 0.95 or ((k.i == 1 or k.i == 5) and 0.8 or 0)) * f)          -- fire along the hem and the two edges
		end
		return true
	end
	function o:kill() for _, k in ipairs(self.cards) do k.c:destroy() end; for _, p in ipairs(cloth) do p:Destroy() end end
	run(o)
end
-- flames standing along a line on the ground (cracks), lit one after another
function M.line(p0, p1, h, life, delay)
	local o = { cards = {} }
	local along = p1 - p0
	local n = math.clamp(math.ceil(along.Magnitude / 1.1), 1, 4)
	local tex = M.tex()
	for i = 1, n do o.cards[i] = { p = p0 + along * ((i - 0.5) / n), t = (delay or 0) + i * 0.03, k = rnd(0.7, 1.2), c = Cards.new({ w = 1.1, h = h, fps = 22, tex = tex, bright = 1.7, far = 400 }) } end
	local dir = along.Magnitude > 0.01 and along.Unit or Vector3.xAxis
	function o:step(t)
		local e = t - self.t0
		if e > life + (delay or 0) + 0.2 then return false end
		for _, k in ipairs(self.cards) do
			local x = (e - k.t) / life
			if x < 0 or x >= 1 then k.c:fade(0) else
				k.c:step(t); k.c:place(k.p, (Y + dir * 0.12 * math.sin(t * 7 + k.k * 9)).Unit, dir, 1 - 0.4 * x, k.k * math.min(1, x / 0.12) * (1 - 0.6 * x)); k.c:fade(x > 0.5 and 1 - (x - 0.5) / 0.5 or 1)
			end
		end
		return true
	end
	run(o)
end
-- WRAP (2026-11-24, user on X Guard: "keep the x fire but curve it to the back of the player and make it bigger"): arms of flame that
-- start in FRONT and curve back round the thing, tips trailing behind it. get() -> pos, forward.
-- o = { R, arms = n | angs = {deg}, n cards per arm, a0, a1 (degrees round, 0 = dead ahead), w, dur (nil = held until Stop), grow, blue }
function M.wrap(get, o)
	local h = { cards = {}, on = true }
	local angs = o.angs or {}
	if not o.angs then for i = 1, o.arms or 6 do angs[i] = (i - 1) / (o.arms or 6) * 360 + (o.roll or 0) end end
	local n, a0, a1 = o.n or 4, math.rad(o.a0 or 10), math.rad(o.a1 or 110)
	local tex = (o.blue == nil and M.tex()) or (o.blue and Cards.BLUE or Cards.GOLD)
	local R0 = o.R or 2
	local seg = (a1 - a0) / n
	for _, d in ipairs(angs) do for j = 1, n do
		table.insert(h.cards, { a = math.rad(d), j = j, c = Cards.new({ w = R0 * (o.w or 0.5) * 1.15 * (1 - 0.45 * (j - 1) / n), h = R0 * seg * 2.7, fps = 22 + j, tex = tex, bright = 1.65, far = 500 }) })
	end end
	function h:step(t)
		local e = t - self.t0
		local f = self.on and math.min(1, e / 0.12) or math.max(0, 1 - (t - self.off) / 0.18)
		if o.dur and self.on and e >= o.dur then return false end
		if not self.on and f <= 0 then return false end
		local x = o.dur and e / o.dur or 0
		local alpha = f * (o.dur and x > 0.55 and 1 - (x - 0.55) / 0.45 or 1)
		local pos, fwd = get()
		if not pos or not fwd or fwd.Magnitude < 0.01 then for _, k in ipairs(self.cards) do k.c:fade(0) end return true end
		fwd = fwd.Unit
		local u, v = basis(fwd)
		local g = out3(e / 0.2)
		local R = R0 * (o.grow and (0.45 + 0.55 * out3(math.min(1, x * 2))) or 1) * (self.k or 1)
		for _, k in ipairs(self.cards) do
			local a = k.a + (o.spin or 0) * e + 0.05 * math.sin(t * 4.3 + k.j + k.a * 2)
			local dg = u * math.cos(a) + v * math.sin(a)
			local th = a0 + seg * (k.j - 1) * g
			local d = fwd * math.cos(th) + dg * math.sin(th)
			local tg = dg * math.cos(th) - fwd * math.sin(th)
			local up = (tg + d * (0.1 + 0.07 * math.sin(t * 8 + k.j * 1.7 + k.a * 3))).Unit
			k.c:step(t); k.c:place(pos + d * R, up, (k.j % 2 == 0) and d or d:Cross(tg), (self.k or 1) * (1 - 0.35 * x), g * (self.k or 1) * (1 + 0.1 * math.sin(t * 11 + k.j * 2 + k.a)))
			k.c:fade(alpha)
		end
		return true
	end
	function h:Stop() if self.on then self.on = false; self.off = os.clock() end end
	run(h)
	return h
end
-- a quick flower of flame off a palm / fist, petals bending BACK over it (replaces the rings)
function M.petals(pos, dir, r, life, blue)
	if r < 0.35 then return end
	M.wrap(function() return pos, dir end, { R = math.min(r, 4), arms = r > 1.6 and 7 or 5, n = 2, a0 = 18, a1 = 95, w = 0.7, dur = math.max(0.22, life or 0.3), grow = true, roll = math.random() * 60, blue = blue })
end
-- X-STREAM: flames that lag behind a body circling its target, from the bottom to the top, until it is covered. who() -> position
function M.spiral(centre, who, H, dur, n)
	local o = { cards = {} }
	n = n or 30
	local tex = M.tex()
	for i = 1, n do o.cards[i] = { t = i / n * dur * 0.9, c = Cards.new({ w = 2.6, h = 4.6, fps = 22 + i % 4, tex = tex, bright = 1.65, far = 500 }) }; o.cards[i].c:fade(0) end
	function o:step(t)
		local e = t - self.t0
		if e > dur + 0.45 then return false end
		local f = e > dur and 1 - (e - dur) / 0.45 or 1
		for _, k in ipairs(self.cards) do
			if e >= k.t then
				if not k.p then
					local p = who() or centre
					local rel = (p - centre) * Vector3.new(1, 0, 1)
					k.rad = rel.Magnitude > 0.5 and rel.Unit or Vector3.xAxis
					k.r = math.max(rel.Magnitude, 2)
					k.p = centre + k.rad * k.r + Y * (H * k.t / dur - 2.2)
				end
				local tan = Vector3.new(-k.rad.Z, 0, k.rad.X)
				local g = out3((e - k.t) / 0.2)
				local close = e > dur and 1 - 0.35 * (1 - f) or 1
				local p = centre + (k.p - centre) * Vector3.new(close, 1, close)
				k.c:step(t); k.c:place(p, (-tan * 0.85 + Y * 0.55 - k.rad * 0.12).Unit, (math.floor(k.t * 40) % 2 == 0) and tan:Cross(k.rad) or k.rad, 0.6 + 0.4 * g, g * (1 + 0.12 * math.sin(t * 9 + k.t * 30)))
				k.c:fade(f)
			end
		end
		return true
	end
	run(o)
end
-- ULTIMATE: the whole body engulfed (canon). Returns a handle with Stop()
function M.engulf(char)
	local o = { cards = {}, on = true }
	local function add(name, x, y, z, w, hh) local p = char:FindFirstChild(name); if p then table.insert(o.cards, { p = p, o = Vector3.new(x, y, z), c = Cards.new({ w = w, h = hh, fps = 20 + #o.cards % 5, tex = Cards.BLUE, bright = 1.4, alpha = 0.8, far = 250 }) }) end end
	for _, s in ipairs({ -0.42, 0.42 }) do add("UpperTorso", s, 0.15, 0.62, 1, 1.9); add("UpperTorso", s * 1.25, -0.45, 0.1, 0.8, 1.5) end
	add("UpperTorso", 0, -0.35, 0.66, 1.1, 2.1); add("LowerTorso", 0, -0.2, 0.62, 1.0, 1.5)
	for _, s in ipairs({ "Left", "Right" }) do
		local q2 = s == "Left" and -1 or 1
		add(s .. "UpperLeg", 0.5 * q2, -0.35, 0.2, 0.7, 1.4); add(s .. "LowerLeg", 0.4 * q2, -0.4, 0.45, 0.6, 1.2)
		add(s .. "UpperArm", 0.45 * q2, 0.1, 0.35, 0.6, 1.2); add(s .. "LowerLeg", -0.2 * q2, -0.5, -0.4, 0.5, 0.9)
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local lean = Vector3.zero
	function o:step(t)
		local f = self.on and math.min(1, (t - self.t0) / 0.4) or math.max(0, 1 - (t - self.off) / 0.3)
		if (not self.on and f <= 0) or not (hrp and hrp.Parent) then return false end
		local v = hrp.AssemblyLinearVelocity
		lean = lean:Lerp(v.Magnitude > 4 and -v.Unit * math.min(1.1, v.Magnitude / 60) or Vector3.zero, 0.12)
		local hush = char:GetAttribute("XGFireHush") and 0 or 1
		for i, k in ipairs(self.cards) do
			if k.p.Parent then
				local s = k.p.Size
				local root = k.p.CFrame * Vector3.new(k.o.X * s.X, k.o.Y * s.Y, k.o.Z * s.Z)
				local back = k.p.CFrame.LookVector * -0.22 * (k.o.Z >= 0 and 1 or -1)
				k.c:step(t); k.c:place(root, (Y * 0.95 + back + lean + hrp.CFrame.RightVector * 0.12 * math.sin(t * 5 + i * 1.9)).Unit, (i % 2 == 0) and hrp.CFrame.RightVector or hrp.CFrame.RightVector + hrp.CFrame.LookVector, 1, 1 + 0.2 * math.sin(t * 9 + i * 2.3))
				k.c:fade(0.8 * f * hush * (k.p.LocalTransparencyModifier > 0.9 and 0 or 1))
			end
		end
		return true
	end
	function o:Stop() if self.on then self.on = false; self.off = os.clock() end end
	run(o)
	return o
end
-- SWIRL: flames circling a body, closing in and speeding up (the breath before an explosion)
function M.swirl(get, r0, r1, dur, o2)
	o2 = o2 or {}
	local tex = (o2.blue == nil and M.tex()) or (o2.blue and Cards.BLUE or Cards.GOLD)
	local o = { cards = {} }
	local n = o2.n or 9
	for i = 1, n do o.cards[i] = { i = i, a = i / n * 6.283, y = (i % 3) * 0.75, c = Cards.new({ w = 1, h = 1, fps = 20, tex = tex, bright = 1.5, far = 400 }) } end
	function o:step(t)
		local e = t - self.t0
		local x = e / dur
		if x >= 1 then return false end
		local b = get(); if not b then return false end
		local r = r0 + (r1 - r0) * x * x
		for _, k in ipairs(self.cards) do
			local a = k.a + e * 2.2 + e * e * 2.6
			local rad = Vector3.new(math.cos(a), 0, math.sin(a))
			local tan = Vector3.new(-rad.Z, 0, rad.X)
			-- each flame leans BACK along its orbit, like a flame carried round
			k.c:step(t); k.c:place(b + rad * r + Y * (k.y * (0.4 + x) + 0.1), (Y * 0.65 - tan * 0.9 - rad * 0.1).Unit, rad, 0.75, 0.9 + 0.8 * x)
			k.c:fade(math.min(1, x / 0.25) * 0.95 * (x > 0.9 and (1 - x) / 0.1 or 1))
		end
		return true
	end
	run(o)
end
return M
