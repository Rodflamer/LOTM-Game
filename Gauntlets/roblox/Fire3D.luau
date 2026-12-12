-- Fire3D v2 (ModuleScript, ReplicatedStorage.EmberGauntlets.Fire3D), 2026-11-22: ERODING STYLISED FIRE.
-- The user approved Fireball v3 ("the fire looks nice") and asked for it on ALL the moves. Same API as v1 (the Blender
-- flame meshes), so every move switches over at once; the look is now the Gabriel Aguiar erosion recipe:
--   a flame silhouette x moving Voronoi cells ^ a power animated over each particle's life, BAKED into a 4x4 OneShot
--   flipbook (VFX/Fireball/v3/make_erosion_flame.py): a little eroded at birth, whole at ~10 %, then eaten away into
--   cells that cool gold -> orange -> red. Additive (LightEmission 1) so overlaps blow to white-gold. Embers rise off it.
-- Palettes (Ultimate blue etc.) use the GREY copy of the flipbook tinted by Color (core -> mid -> outer over life).
-- API (unchanged):
--   local f = Fire3D.new(attachmentOrPart, height, getBase?, widthK?, getDir?)  -- a standing fire
--   f:SetVisible(bool); f:SetHeight(h); f:SetPalette(pal|nil); f:Destroy(); f.lightK (light strength, set before SetHeight)
--   Fire3D.burst(pos, size, n?, upBias?)       -- fire erupting out of a point (impacts, launches)
--   Fire3D.jet(getFrame, opts) -> j            -- a stream along a direction; getFrame() -> pos, dir | nil
--       opts = { rate, len, width, life, spread }; j:Set(len, width, rate); j:Stop()
-- No meshes, no Trails, no smoke (user rules). Particles live in world space (streams stay where they were thrown).
local RunService = game:GetService("RunService")
local M = {}
local TEX = "rbxassetid://72139173259332"        -- erosion_flame_4x4 (fire colours baked in)
local TEXG = "rbxassetid://85414853497820"              -- erosion_flame_grey_4x4 (tinted by Color)
local EMBER = "rbxasset://textures/particles/sparkles_main.dds"
local C = { outer = Color3.fromRGB(255, 110, 24), mid = Color3.fromRGB(255, 196, 70), core = Color3.fromRGB(255, 248, 225) }
M.C = C
-- 2026-11-22 Tsuna study (Obsidian "VFX/Lessons/Tsuna fire study"): the Hyper Dying Will forehead flame is a CROWN -
-- 3-5 tongues fanned out sideways from a narrow base at the hairline, widest near the top, a white / butter-yellow body
-- with gold edges, an ORANGE tongue inside at the root, a soft yellow bloom round it and a few white sparkles.
local CROWN_BODY = { core = Color3.fromRGB(255, 248, 200), mid = Color3.fromRGB(255, 222, 110), outer = Color3.fromRGB(255, 182, 60) }   -- the pale-yellow rim
local CROWN_CORE = { core = Color3.fromRGB(255, 165, 40), mid = Color3.fromRGB(255, 118, 22), outer = Color3.fromRGB(215, 68, 12) }     -- the solid orange heart
local HALO = "rbxassetid://118734239312179"        -- soft round glow (the place's floor-glow card)
-- 2026-11-22 deep dive (Roblox particle docs): one emitter makes at most 400 particles/s (100/s on mobile), and big
-- additive particles are the overdraw cost. Every fire scales its rates and burst counts by the player's graphics
-- quality (Automatic = full; level 1 = ~40%; touch-only devices at most 60%). Re-read every few seconds.
local QK = 1
local function readQK()
	local ok, lvl = pcall(function() return UserSettings().GameSettings.SavedQualityLevel.Value end)
	local k = (ok and lvl and lvl > 0) and math.clamp(0.35 + lvl * 0.065, 0.4, 1) or 1
	local UIS = game:GetService("UserInputService")
	if UIS.TouchEnabled and not UIS.KeyboardEnabled then k = math.min(k, 0.6) end
	QK = k
end
pcall(readQK)
task.spawn(function() while true do task.wait(4); pcall(readQK) end end)
M.quality = function() return QK end
local folder = workspace:FindFirstChild("Fire3DFX") or Instance.new("Folder")
folder.Name = "Fire3DFX"; folder.Parent = workspace

local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], math.max(0, t[i + 1]))) end return NumberSequence.new(k) end
local WHITE = ColorSequence.new(Color3.new(1, 1, 1))
local function palSeq(pal)
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, pal.core), ColorSequenceKeypoint.new(0.3, pal.mid), ColorSequenceKeypoint.new(1, pal.outer) })
end
local function rnd(a, b) return a + math.random() * (b - a) end
local function carrier(cf)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Transparency = 1; p.Size = Vector3.one * 0.1; p.CFrame = cf or CFrame.new(); p.Parent = folder
	local a = Instance.new("Attachment"); a.Parent = p
	return p, a
end
local function frameAlong(pos, dir)                -- +Y = dir
	local right = dir:Cross(Vector3.yAxis); if right.Magnitude < 0.1 then right = Vector3.xAxis end
	return CFrame.fromMatrix(pos, right.Unit, dir)
end
-- one eroding-flame emitter
local function flame(parent, o)
	local e = Instance.new("ParticleEmitter")
	e.Texture = o.pal and TEXG or TEX
	e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4; e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = o.br or 2.2
	e.Color = o.pal and palSeq(o.pal) or WHITE
	e.Rotation = o.rot or NumberRange.new(-28, 28); e.RotSpeed = o.spin or NumberRange.new(-45, 45)
	e.Orientation = o.orient or Enum.ParticleOrientation.FacingCamera
	e.EmissionDirection = Enum.NormalId.Top; e.SpreadAngle = o.spread or Vector2.new(30, 30)
	e.Rate = o.rate or 0; e.Lifetime = o.life; e.Speed = o.speed or NumberRange.new(1, 2); e.Drag = o.drag or 0
	e.Acceleration = o.acc or Vector3.zero; e.ZOffset = o.z or 0
	if o.size then e.Size = o.size end                -- (standing fires set their size later, in SetHeight)
	e.LockedToPart = false; e.Name = o.name or "Flame"
	e.Parent = parent
	return e
end
local function embers(parent, o)
	local e = Instance.new("ParticleEmitter")
	e.Texture = EMBER; e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 3
	e.Color = o.pal and ColorSequence.new(o.pal.core, o.pal.outer) or ColorSequence.new(Color3.fromRGB(255, 220, 130), Color3.fromRGB(255, 95, 25))
	e.EmissionDirection = Enum.NormalId.Top; e.SpreadAngle = o.spread or Vector2.new(35, 35)
	e.Rate = o.rate or 0; e.Lifetime = o.life or NumberRange.new(0.8, 1.6); e.Speed = o.speed; e.Drag = o.drag or 0.8
	e.Acceleration = o.acc or Vector3.new(0, 1.5, 0); e.Size = o.size; e.RotSpeed = NumberRange.new(-200, 200); e.Rotation = NumberRange.new(0, 360)
	e.LockedToPart = false; e.Name = "Embers"
	e.Parent = parent
	return e
end

-- ===================================================================== a standing fire (fists, the palm ball, ...)
local fires = {}
function M.new(adornee, height, getBase, widthK, getDir)
	local f = { a = adornee, getBase = getBase, getDir = getDir, wk = widthK or 1, h = height or 1.2, visible = true, C = C }
	local p, at = carrier()
	f.carrier, f.at = p, at
	f.flames = flame(at, { name = "Flames", life = NumberRange.new(0.55, 0.85), drag = 1.6, z = 0.1 })
	f.core = flame(at, { name = "Core", life = NumberRange.new(0.4, 0.6), drag = 2.5, br = 2.6, z = 0.4, spread = Vector2.new(60, 60) })
	f.sparks = embers(at, { size = NS({ 0, 0, 0.2, 0.1, 1, 0 }), speed = NumberRange.new(2, 5) })
	f.light = Instance.new("PointLight"); f.light.Color = Color3.fromRGB(255, 150, 60); f.light.Shadows = false; f.light.Parent = at

	function f:SetHeight(h)
		self.h = h
		local w = h * self.wk
		if self.style == "crown" then
			-- the CROWN: flames fanned out sideways (wide spread across the face plane, narrow front-to-back), drawn ALONG
			-- their velocity (VelocityParallel) so each tongue leans out like the points of a crown, short-lived (the crown is
			-- ~half a head tall, not a candle column) and growing as they rise (widest near the top)
			self.flames.Orientation = Enum.ParticleOrientation.VelocityParallel
			self.flames.SpreadAngle = Vector2.new(52, 8); self.core.SpreadAngle = Vector2.new(16, 6)
			self.flames.Size = NS({ 0, 0.3 * w, 0.45, 0.5 * w, 1, 0.34 * w })
			self.flames.Speed = NumberRange.new(h * 1.2, h * 1.7)
			self.flames.Lifetime = NumberRange.new(0.3, 0.42)
			self.flames.Rate = 5          -- 2026-11-23: the flame CARDS carry the shape now (XGGloveFire.crown); these only add flicker
			self.flames.ZOffset = 0; self.core.ZOffset = 0.6
			self.flames.Rotation = NumberRange.new(-6, 6); self.flames.RotSpeed = NumberRange.new(-8, 8)
			self.core.Orientation = Enum.ParticleOrientation.VelocityParallel
			self.core.Size = NS({ 0, 0.26 * w, 0.4, 0.36 * w, 1, 0.12 * w })    -- the orange heart sits INSIDE the yellow crown
			self.core.Speed = NumberRange.new(h * 0.45, h * 0.75)
			self.core.Lifetime = NumberRange.new(0.26, 0.36)
			self.core.Rate = 4
			self.core.ZOffset = 0.9
			if self.halo then self.halo.Size = NS({ 0, 1.1 * w, 1, 1.25 * w }); self.halo.Transparency = NS({ 0, 1, 0.3, 0.84, 1, 1 }) end
		elseif self.style == "tongue" then
			-- ONE compact tongue (the forehead flame in the stickman reference): a narrow column of flames rising from a
			-- small base, widest low, tapering as they rise and erode; the core sits in the root of the column
			self.flames.SpreadAngle = Vector2.new(9, 9); self.core.SpreadAngle = Vector2.new(14, 14)
			self.flames.Size = NS({ 0, 0.42 * w, 0.25, 0.48 * w, 1, 0.22 * w })
			self.flames.Speed = NumberRange.new(h * 0.5, h * 0.9)
			self.flames.Lifetime = NumberRange.new(0.45, 0.65)
			self.flames.Rate = 34
			self.flames.Rotation = NumberRange.new(-10, 10); self.flames.RotSpeed = NumberRange.new(-20, 20)
			self.core.Size = NS({ 0, 0.34 * w, 0.4, 0.38 * w, 1, 0.18 * w })
			self.core.Speed = NumberRange.new(h * 0.2, h * 0.45)
			self.core.Rate = 22
		else
			self.flames.SpreadAngle = Vector2.new(30, 30); self.core.SpreadAngle = Vector2.new(60, 60)
			self.flames.Size = NS({ 0, 0.5 * w, 0.25, 0.66 * w, 1, 0.4 * w })
			self.flames.Speed = NumberRange.new(h * 0.6, h * 1.3)
			self.flames.Lifetime = NumberRange.new(0.55, 0.85)
			self.flames.Rate = 22 + 10 * math.min(2, self.wk)
			self.flames.Rotation = NumberRange.new(-28, 28); self.flames.RotSpeed = NumberRange.new(-45, 45)
			self.core.Size = NS({ 0, 0.36 * w, 0.3, 0.45 * w, 1, 0.28 * w })
			self.core.Speed = NumberRange.new(h * 0.15, h * 0.5)
			self.core.Rate = 16
		end
		self.sparks.Size = NS({ 0, 0, 0.2, 0.07 * h, 1, 0 })
		self.sparks.Speed = NumberRange.new(h * 1.2, h * 2.6)
		self.sparks.Rate = 5 + 2 * h
		if self.style == "crown" then                     -- white sparkles twinkling round the crown (slow, few)
			self.sparks.Size = NS({ 0, 0, 0.5, 0.1 * h, 1, 0 })
			self.sparks.Speed = NumberRange.new(h * 0.4, h * 1.1); self.sparks.SpreadAngle = Vector2.new(70, 40)
			self.sparks.Lifetime = NumberRange.new(0.5, 0.9); self.sparks.Rate = 7
		end
		self.flames.Rate *= QK; self.core.Rate *= QK; self.sparks.Rate *= QK        -- graphics-quality scaler
		self.light.Range = h * 5; self.light.Brightness = 1.6 * (self.lightK or 1)   -- lightK < 1: a fire on a body (does not blow it out)
		self.accDir = nil                                -- recompute the rise with the new height
	end
	-- style: nil = a standing fire (fists, the palm ball); "tongue" = one compact rising tongue (the forehead flame)
	function f:SetStyle(style)
		self.style = style
		if style == "crown" and not self.halo then
			local e = Instance.new("ParticleEmitter")                 -- the soft yellow bloom round the crown
			e.Texture = HALO; e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 1.2; e.ZOffset = -0.6
			e.Speed = NumberRange.new(0); e.Rate = 8; e.Lifetime = NumberRange.new(0.35, 0.5); e.LockedToPart = true
			e.Transparency = NS({ 0, 1, 0.3, 0.72, 1, 1 }); e.Rotation = NumberRange.new(0, 360)
			e.Color = ColorSequence.new(Color3.fromRGB(255, 205, 100)); e.Name = "Halo"; e.Parent = self.at
			self.halo = e
		end
		self:SetPalette(self.pal)
		self:SetHeight(self.h)
	end
	-- palette = { outer, mid, core } Color3s (nil = the baked gold fire)
	-- brightness: brK scales it (a fire on a body runs dimmer so it never blows out to white); a tinted palette fire runs
	-- a little brighter (1.15x; 1.7x blew Ultimate out to white), because the grey flipbook x a deep colour goes dim on its thin parts (Ultimate blue looked ghostly)
	function f:ApplyBrightness()
		local k = (self.brK or 1) * (self.C ~= C and 1.15 or 1) * (self.style == "crown" and 0.6 or 1)
		self.flames.Brightness = 2.2 * k; self.core.Brightness = 2.6 * k
	end
	function f:SetBrightnessK(k) self.brK = k; self:ApplyBrightness() end
	function f:SetPalette(pal)
		self.C = pal or C
		self.pal = pal
		for _, e in ipairs({ self.flames, self.core }) do
			e.Texture = pal and TEXG or TEX
			e.Color = pal and palSeq(pal) or WHITE
		end
		if self.style == "crown" then
			-- the crown's own colours: a white-yellow body + an orange inner tongue drawn LESS additive (LightEmission
			-- 0.35) so the orange survives on top of the bright body; Ultimate (a palette) keeps its blue on both
			self.flames.Texture = TEXG; self.core.Texture = TEXG
			self.flames.Color = palSeq(pal or CROWN_BODY)
			self.core.Color = palSeq(pal or CROWN_CORE)
			self.core.LightEmission = pal and 1 or 0         -- SOLID orange (alpha-blended) so the second tone survives on top
			self.flames.LightEmission = pal and 1 or 0.55    -- less additive stacking: the yellow survives, no white puff
			if self.halo then self.halo.Color = ColorSequence.new(pal and pal.mid or Color3.fromRGB(255, 205, 100)) end
		end
		self:ApplyBrightness()
		self.sparks.Color = pal and ColorSequence.new(pal.core, pal.outer) or ColorSequence.new(Color3.fromRGB(255, 220, 130), Color3.fromRGB(255, 95, 25))
		if self.style == "crown" and not pal then self.sparks.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 235, 170)) end
		self.light.Color = (pal or C).mid
	end
	function f:SetVisible(v)
		if self.visible == v then return end
		self.visible = v
		self.flames.Enabled = v; self.core.Enabled = v; self.sparks.Enabled = v; self.light.Enabled = v
		if self.halo then self.halo.Enabled = v end
	end
	function f:Destroy()
		fires[self] = nil
		for _, e in ipairs({ self.flames, self.core, self.sparks, self.halo }) do e.Enabled = false end
		self.light.Enabled = false
		task.delay(1.2, function() self.carrier:Destroy() end)   -- let the last flames erode away
	end
	f:SetHeight(f.h)
	fires[f] = true
	return f
end

RunService.RenderStepped:Connect(function(dt)
	for f in pairs(fires) do
		local a = f.a
		if not (a and a.Parent) then f:Destroy() continue end
		local gp = f.getBase and f.getBase()
		local pos = gp or (a:IsA("Attachment") and a.WorldPosition or a.Position)
		local dir = Vector3.yAxis
		if f.getDir then local d = f.getDir(); if d and d.Magnitude > 0.01 then dir = d.Unit end end
		f.carrier.CFrame = frameAlong(pos, dir)
		-- the flames rise along dir (fire burns UP unless told otherwise)
		if not f.accDir or (f.accDir - dir).Magnitude > 0.08 then   -- (a head's dir moves a little every frame)
			f.accDir = dir
			local ak = f.style == "crown" and 0.45 or 1      -- the crown curls up gently; a column rises hard
			f.flames.Acceleration = dir * f.h * 4 * ak
			f.core.Acceleration = dir * f.h * 2.5 * ak
		end
		-- a base moving fast (flight, dashes) carries its flames along, so the fire stays ON the body
		local delta = f.lastP and (pos - f.lastP) or Vector3.zero
		f.lastP = pos
		local fast = dt > 0 and delta.Magnitude / dt > 25
		if f.fast ~= fast then
			f.fast = fast
			f.flames.LockedToPart = fast; f.core.LockedToPart = fast; f.sparks.LockedToPart = fast
		end
	end
end)

-- ===================================================================== one-shot burst (impacts, launches, eruptions)
-- Impact rule (video study 3): high speed + high drag, so the flames shoot out and hang, then erode where they stopped.
function M.burst(pos, size, n, upBias, pal)
	n = n or 7
	local up = upBias or 0.4
	local p, at = carrier(CFrame.new(pos))
	local fl = flame(at, { pal = pal, name = "BurstFlames", life = NumberRange.new(0.45, 0.7), drag = 6, spread = Vector2.new(180, 180),
		speed = NumberRange.new(size * 5, size * 10), acc = Vector3.new(0, size * 9 * up, 0),
		size = NS({ 0, 0.9 * size, 0.3, 1.15 * size, 1, 0.6 * size }), rot = NumberRange.new(-35, 35) })
	local co = flame(at, { pal = pal, name = "BurstCore", life = NumberRange.new(0.3, 0.45), drag = 5, spread = Vector2.new(180, 180), br = 2.8, z = 0.4,
		speed = NumberRange.new(size * 1, size * 3), acc = Vector3.new(0, size * 5 * up, 0),
		size = NS({ 0, 0.8 * size, 0.3, 1.0 * size, 1, 0.5 * size }) })
	local em = embers(at, { pal = pal, spread = Vector2.new(180, 180), speed = NumberRange.new(size * 6, size * 12), drag = 3,
		life = NumberRange.new(0.5, 1.1), acc = Vector3.new(0, size * 3, 0), size = NS({ 0, 0, 0.15, 0.09 * size + 0.05, 1, 0 }) })
	fl:Emit(math.max(2, math.floor(n * 2.2 * QK + 0.5))); co:Emit(math.max(2, math.floor(n * 0.8 * QK))); em:Emit(math.floor(n * 1.6 * QK + 0.5))
	local l = Instance.new("PointLight"); l.Color = (pal or C).mid; l.Range = size * 8; l.Brightness = 4; l.Shadows = false; l.Parent = at
	local t0 = os.clock()
	local con
	con = RunService.RenderStepped:Connect(function()
		local x = (os.clock() - t0) / 0.45
		if x >= 1 then l.Brightness = 0; con:Disconnect() else l.Brightness = 4 * (1 - x) ^ 2 end
	end)
	task.delay(1.4, function() p:Destroy() end)
end

-- ===================================================================== a stream (flamethrowers, palm jets)
local jets = {}
function M.jet(getFrame, opts)
	opts = opts or {}
	local j = { get = getFrame, rate = opts.rate or 40, len = opts.len or 4, width = opts.width or 1, life = opts.life or 0.28, spread = opts.spread or 0.75, pal = opts.pal }
	local p, at = carrier()
	j.p = p
	-- flame tongues travel the length at a steady speed (linear = a continuous stream), growing as they go;
	-- VelocityParallel + Rotation -90 lays the upright flame along the stream, tip forward
	j.fl = flame(at, { pal = j.pal, name = "JetFlames", life = NumberRange.new(j.life * 0.8, j.life * 1.2), spread = Vector2.new(5, 5),
		orient = Enum.ParticleOrientation.VelocityParallel, rot = NumberRange.new(-90), spin = NumberRange.new(0), size = NS({ 0, 1, 1, 1 }) })
	j.co = flame(at, { pal = j.pal, name = "JetCore", life = NumberRange.new(j.life * 0.6, j.life * 0.9), spread = Vector2.new(3, 3), br = 2.8, z = 0.3,
		orient = Enum.ParticleOrientation.VelocityParallel, rot = NumberRange.new(-90), spin = NumberRange.new(0), size = NS({ 0, 1, 1, 1 }) })
	-- opts.locked: the flames ride WITH their source (a dash carries its flame ribbon along; left in the world, a body
	-- moving 60+ studs/s outran its own flames and left them behind as separate blobs)
	if opts.locked then j.fl.LockedToPart = true; j.co.LockedToPart = true end
	function j:Set(len, width, rate)
		self.len = len or self.len; self.width = width or self.width; self.rate = rate or self.rate
		local v = self.len / self.life
		local W = self.width
		self.fl.Speed = NumberRange.new(v * self.spread, v * 1.05); self.fl.Rate = math.min(100, self.rate) * QK   -- (mobile cap 100/s)
		self.fl.Size = NS({ 0, 0.8 * W, 0.35, 1.25 * W, 1, 1.5 * W })
		self.co.Speed = NumberRange.new(v * self.spread * 0.8, v * 0.9); self.co.Rate = math.min(100, self.rate) * 0.5 * QK
		self.co.Size = NS({ 0, 0.5 * W, 0.4, 0.7 * W, 1, 0.6 * W })
	end
	function j:Stop()
		jets[self] = nil
		self.fl.Enabled = false; self.co.Enabled = false
		task.delay(self.life * 1.3 + 0.2, function() self.p:Destroy() end)
	end
	j:Set()
	jets[j] = true
	return j
end

RunService.RenderStepped:Connect(function()
	for j in pairs(jets) do
		local ok, pos, dir = pcall(j.get)
		if not ok then j:Stop()
		elseif not pos or not dir or dir.Magnitude < 0.01 then
			j.fl.Enabled = false; j.co.Enabled = false
		else
			j.fl.Enabled = true; j.co.Enabled = true
			j.p.CFrame = frameAlong(pos, dir.Unit)
		end
	end
end)

return M
