-- ReplicatedStorage.EmberGauntlets.XGPureFX (2026-11-23): the X-Gloves VFX with NO Blender meshes.
-- User: "remove all blender meshes from the vfx and replace it with purely vfx with what you have learned".
-- mesh(name, ...) used to clone a Blender mesh (BloomOrb shells, ArcSwoosh crescents, ShockCone, IceCluster crystals);
-- it now returns a PROXY with the same fields (Size, CFrame, Transparency, Color, Destroy) that draws the shape with
-- pure VFX instead, so every caller keeps working unchanged:
--   orb / dome / sun  -> a camera-facing glow card + a ring rim (the anime "shock sphere" read: a ring that always faces
--                        you reads as a sphere from every angle), on a BillboardGui sized in studs every frame
--   crescent          -> two tapered curved Beams meeting at the bulge (a hand-drawn crescent stroke)
--   ice crystal       -> three crossed shard sprites (white + ice copies, the user's white-copy/coloured-copy rule) +
--                        a frost sparkle burst when it appears
-- debris(pos, r, n)   -> rock CHIPS as lit particles (floor-tinted, gravity, spin), no Blender rocks
-- New small touches: scorch(pos, r) (a heat glow that cools into a dark scorch mark), levitate(pos) (pebbles lifted off
-- the ground by the pressure of a charge), all in the same rules: no Trails, no smoke, never blown out to white.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local M = {}
local folder = workspace:FindFirstChild("XGlovesFX") or Instance.new("Folder")
folder.Name = "XGlovesFX"; folder.Parent = workspace
local RING = "rbxassetid://112886548269748"
local GLOW = "rbxassetid://118734239312179"
local SHARD = "rbxassetid://7994629137"
local CHIPS = "rbxassetid://425665059"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local WHITE = Color3.new(1, 1, 1)
local function carrier(cf)
	local p = Instance.new("Part"); p.Anchored = true; p.Transparency = 1; p.Size = Vector3.one * 0.2
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.CFrame = cf or CFrame.new(); p.Parent = folder
	return p
end
local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], math.clamp(t[i + 1], 0, 1))) end return NumberSequence.new(k) end
local function NSV(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], math.max(0, t[i + 1]))) end return NumberSequence.new(k) end   -- sizes (no 0..1 clamp)
local function floorUnder(pos)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { folder }
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then rp:AddToFilter(pl.Character) end end
	return workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -10, 0), rp)
end

-- ------------------------------------------------------------------ the shape renderers
local function image(parent, tex, z)
	local i = Instance.new("ImageLabel"); i.BackgroundTransparency = 1; i.Image = tex; i.Size = UDim2.fromScale(1, 1)
	i.AnchorPoint = Vector2.new(0.5, 0.5); i.Position = UDim2.fromScale(0.5, 0.5); i.ZIndex = z or 1; i.Parent = parent
	return i
end
local function billboard(p, bright)
	local bb = Instance.new("BillboardGui"); bb.Adornee = p; bb.AlwaysOnTop = false; bb.LightInfluence = 0; bb.Brightness = bright or 2
	bb.ResetOnSpawn = false; bb.Size = UDim2.fromScale(1, 1); bb.Parent = p
	return bb
end
local makers = {}
-- ORB / DOME / SUN: soft glow fill + a ring rim, always facing the camera
function makers.orb(st)
	local p = carrier()
	local bb = billboard(p, 2.2)
	local glow = image(bb, GLOW, 1)
	local rim = image(bb, RING, 2)
	return function()
		local d = math.max(st.Size.X, st.Size.Y, st.Size.Z)
		p.CFrame = CFrame.new(st.CFrame.Position)
		bb.Size = UDim2.new(d * 1.12, 0, d * 1.12, 0)
		local a = 1 - math.clamp(st.Transparency, 0, 1)
		glow.ImageColor3 = st.Color; rim.ImageColor3 = st.Color:Lerp(WHITE, 0.25)
		glow.ImageTransparency = 1 - a * 0.5; rim.ImageTransparency = 1 - a * 0.95
		glow.Size = UDim2.fromScale(1.25, 1.25)
	end, p
end
-- CRESCENT (the ArcSwoosh: width along local X, bulging toward local +Z): two tapered curved beams
function makers.crescent(st)
	local p = carrier()
	local A, Mi, B = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Attachment")
	local Mi2 = Instance.new("Attachment")
	for _, a in ipairs({ A, Mi, Mi2, B }) do a.Parent = p end
	local function beam(a0, a1)
		local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.FaceCamera = true; b.Segments = 12
		b.LightEmission = 1; b.LightInfluence = 0; b.Brightness = 3; b.Parent = p
		return b
	end
	local b1, b2 = beam(A, Mi), beam(Mi2, B)
	return function()
		local cf, s = st.CFrame, st.Size
		local hw, h = s.X / 2, s.Y * 0.55
		local pa, pm, pb = cf * Vector3.new(-hw, 0, 0), cf * Vector3.new(0, 0, h), cf * Vector3.new(hw, 0, 0)
		local x, z = cf.RightVector, cf.LookVector * -1          -- local +X, local +Z (LookVector is -Z)
		local ta = ((pm - pa).Unit + z * 0.9).Unit
		local tb = ((pb - pm).Unit - z * 0.9).Unit
		local c = (pm - pa).Magnitude * 0.35
		A.WorldCFrame = CFrame.fromMatrix(pa, ta, cf.UpVector); Mi.WorldCFrame = CFrame.fromMatrix(pm, x, cf.UpVector)
		Mi2.WorldCFrame = Mi.WorldCFrame; B.WorldCFrame = CFrame.fromMatrix(pb, tb, cf.UpVector)
		b1.CurveSize0, b1.CurveSize1, b2.CurveSize0, b2.CurveSize1 = c, c, c, c
		local w = math.max(s.Z * 1.6, s.Y * 0.2)
		b1.Width0, b1.Width1, b2.Width0, b2.Width1 = 0, w, w, 0
		local col = ColorSequence.new(st.Color, st.Color:Lerp(WHITE, 0.5))
		b1.Color = col; b2.Color = ColorSequence.new(st.Color:Lerp(WHITE, 0.5), st.Color)
		local tr = NumberSequence.new(math.clamp(st.Transparency, 0, 1))
		b1.Transparency = tr; b2.Transparency = tr
	end, p
end
-- ICE CRYSTAL: three crossed shard sprites (ice + a white copy), taller than wide like the old crystal cluster
function makers.ice(st)
	local p = carrier()
	local bb = billboard(p, 1.6)
	bb.StudsOffset = Vector3.new(0, 0, 1.6)             -- (Play check: half hidden inside the frozen body) drawn just in front of it
	local glow = image(bb, GLOW, 1)
	local shards = {}
	for i, rot in ipairs({ -48, -26, -9, 9, 26, 48 }) do      -- (Play check: 3 thin shards read as a small star) a full fan
		local s = image(bb, SHARD, 2 + i); s.Rotation = rot; table.insert(shards, s)
	end
	local core = image(bb, SHARD, 6); core.Rotation = 0
	local burst = false
	return function()
		local w, h = math.max(st.Size.X, st.Size.Z), st.Size.Y
		p.CFrame = CFrame.new(st.CFrame.Position)
		bb.Size = UDim2.new(w * 1.3, 0, h * 1.2, 0)
		local a = 1 - math.clamp(st.Transparency, 0, 1)
		glow.ImageColor3 = Color3.fromRGB(110, 185, 255); glow.ImageTransparency = 1 - a * 0.45; glow.Size = UDim2.fromScale(1.5, 1.2)
		for i, s in ipairs(shards) do
			s.ImageColor3 = st.Color; s.ImageTransparency = 1 - a * 0.9
			local mid = 1 - math.abs(i - 3.5) / 3.5               -- the middle shards tallest, like a crystal cluster
			s.Size = UDim2.fromScale(0.45 + 0.3 * mid, 0.6 + 0.4 * mid)
		end
		core.ImageColor3 = WHITE; core.ImageTransparency = 1 - a * 0.6; core.Size = UDim2.fromScale(0.3, 0.75)
		if not burst and h > 0.4 then                    -- frost sparkles the moment the crystal appears
			burst = true
			local e = Instance.new("ParticleEmitter")
			e.Texture = SPARK; e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 3; e.Rate = 0
			e.Color = ColorSequence.new(WHITE, st.Color); e.SpreadAngle = Vector2.new(180, 180)
			e.Speed = NumberRange.new(2, 7); e.Drag = 3; e.Lifetime = NumberRange.new(0.4, 0.8)
			e.Size = NSV({ 0, 0, 0.3, 0.22, 1, 0 }); e.RotSpeed = NumberRange.new(-200, 200); e.Parent = p
			e:Emit(10)
		end
	end, p
end
local KIND = { BloomOrb = "orb", ShockCone = "orb", ArcSwoosh = "crescent", IceCluster = "ice" }

-- the proxy: same fields as the old mesh Part, drawn by the renderer
function M.mesh(name, color, transp, _material)
	local st = { Name = name, Size = Vector3.one, CFrame = CFrame.new(), Transparency = transp or 0, Color = color or WHITE }
	local render, root = (makers[KIND[name] or "orb"])(st)
	local proxy = {}
	function proxy:Destroy() root:Destroy() end
	setmetatable(proxy, {
		__index = function(_, k) return st[k] end,
		__newindex = function(_, k, v)
			st[k] = v
			if k == "Size" or k == "CFrame" or k == "Transparency" or k == "Color" then render() end
		end,
	})
	render()
	return proxy
end

-- ------------------------------------------------------------------ DEBRIS: rock chips, lit and floor-tinted
function M.debris(pos, r, n)
	local hit = floorUnder(pos)
	local col = Color3.fromRGB(92, 86, 80)
	if hit and hit.Instance:IsA("BasePart") and hit.Instance.Material ~= Enum.Material.Neon and hit.Instance.Material ~= Enum.Material.ForceField then
		col = hit.Instance.Color
	end
	local p = carrier(CFrame.new((hit and hit.Position or pos) + Vector3.new(0, 0.3, 0)))
	local e = Instance.new("ParticleEmitter")
	e.Texture = CHIPS; e.LightEmission = 0; e.LightInfluence = 1; e.Rate = 0
	col = col:Lerp(Color3.fromRGB(150, 140, 130), 0.45)          -- (Play check: dark chips vanished on a dark floor) lifted toward stone grey
	e.Color = ColorSequence.new(col, col:Lerp(Color3.new(0, 0, 0), 0.25))
	e.EmissionDirection = Enum.NormalId.Top; e.SpreadAngle = Vector2.new(55, 55)
	e.Speed = NumberRange.new(14 * math.sqrt(r), 26 * math.sqrt(r)); e.Drag = 0.6; e.Acceleration = Vector3.new(0, -75, 0)
	e.Lifetime = NumberRange.new(0.75, 1.05); e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-320, 320)
	e.Size = NSV({ 0, 0.6 * r, 0.85, 0.52 * r, 1, 0 }); e.Transparency = NS({ 0, 0, 0.85, 0, 1, 1 })
	e.Parent = p
	e:Emit(math.max(3, n * 2))
	task.delay(1.4, function() p:Destroy() end)
end

-- ------------------------------------------------------------------ small touches
-- SCORCH: a heat glow on the floor that cools (orange -> dark) into a scorch mark, then fades
function M.scorch(pos, r)
	local hit = floorUnder(pos); if not hit then return end
	local p = carrier(CFrame.fromMatrix(hit.Position + Vector3.new(0, 0.08, 0), Vector3.xAxis, Vector3.yAxis))
	local function card(le, color, life, tr, z)
		local e = Instance.new("ParticleEmitter")
		e.Texture = GLOW; e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; e.EmissionDirection = Enum.NormalId.Top
		e.Speed = NumberRange.new(0.01); e.Rate = 0; e.LightEmission = le; e.LightInfluence = le > 0 and 0 or 1; e.ZOffset = z
		e.Lifetime = NumberRange.new(life); e.Rotation = NumberRange.new(0, 360)
		e.Size = NumberSequence.new(r * 0.9, r); e.Transparency = tr; e.Color = color; e.Parent = p
		e:Emit(1)
	end
	local tint = require(script.Parent.XGFlameFX).tint          -- (blue in Ultimate)
	card(1, ColorSequence.new(tint(Color3.fromRGB(255, 150, 50)), tint(Color3.fromRGB(200, 60, 15))), 0.9, NS({ 0, 0.2, 1, 1 }), -0.4)   -- heat
	-- (check: a LIT dark card vanished on a dark lit floor) the scorch ignores the scene light (LightInfluence 0) and is
	-- near-black, so it is always darker than the floor round it; dying embers glow on it for a moment
	local sc = Instance.new("ParticleEmitter")
	sc.Texture = GLOW; sc.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; sc.EmissionDirection = Enum.NormalId.Top
	sc.Speed = NumberRange.new(0.01); sc.Rate = 0; sc.LightEmission = 0; sc.LightInfluence = 0; sc.ZOffset = -0.5
	sc.Lifetime = NumberRange.new(3.4); sc.Rotation = NumberRange.new(0, 360)
	sc.Size = NumberSequence.new(r * 0.85, r * 0.95); sc.Transparency = NS({ 0, 1, 0.12, 0.2, 0.7, 0.3, 1, 1 })
	sc.Color = ColorSequence.new(Color3.fromRGB(10, 7, 5)); sc.Parent = p
	sc:Emit(1)
	local em = Instance.new("ParticleEmitter")
	em.Texture = SPARK; em.LightEmission = 1; em.LightInfluence = 0; em.Brightness = 2.5; em.Rate = 0
	em.Shape = Enum.ParticleEmitterShape.Box; p.Size = Vector3.new(r * 1.1, 0.1, r * 1.1)
	em.Speed = NumberRange.new(0.2, 0.8); em.Acceleration = Vector3.new(0, 1.5, 0); em.Lifetime = NumberRange.new(0.8, 1.6)
	em.Size = NSV({ 0, 0, 0.2, 0.14, 1, 0 }); em.Color = ColorSequence.new(tint(Color3.fromRGB(255, 190, 90)), tint(Color3.fromRGB(255, 90, 20)))
	em.Parent = p
	task.delay(0.25, function() if em.Parent then em:Emit(math.floor(6 + r * 2)) end end)
	task.delay(3.6, function() p:Destroy() end)
end
-- LEVITATE: small chips lifted off the ground by the pressure of a charge (slow, floating up, spinning); returns stop()
function M.levitate(getPos, r)
	local p = carrier()
	p.Size = Vector3.new(4 * r, 0.2, 4 * r)
	local e = Instance.new("ParticleEmitter")
	e.Texture = CHIPS; e.LightEmission = 0; e.LightInfluence = 1; e.Shape = Enum.ParticleEmitterShape.Box
	e.EmissionDirection = Enum.NormalId.Top; e.Speed = NumberRange.new(0.6, 1.6); e.Acceleration = Vector3.new(0, 1.2, 0); e.Drag = 0.4
	e.Lifetime = NumberRange.new(1, 1.6); e.Rotation = NumberRange.new(0, 360); e.RotSpeed = NumberRange.new(-90, 90)
	e.Size = NSV({ 0, 0, 0.2, 0.26 * r, 0.8, 0.22 * r, 1, 0 }); e.Rate = 14; e.Parent = p
	local conn = RunService.RenderStepped:Connect(function()
		local pos = getPos(); if not pos then return end
		local hit = floorUnder(pos)
		if hit then
			p.CFrame = CFrame.new(hit.Position + Vector3.new(0, 0.15, 0))
			if hit.Instance:IsA("BasePart") then e.Color = ColorSequence.new(hit.Instance.Color:Lerp(Color3.fromRGB(150, 140, 130), 0.45)) end
			e.Enabled = true
		else e.Enabled = false end
	end)
	return function() conn:Disconnect(); e.Enabled = false; task.delay(1.8, function() p:Destroy() end) end
end
-- WAKE: the ground pressure under a fast low body (a dash skimming the floor) - a flat ring on the floor per call
function M.wake(pos, r, color)
	local hit = floorUnder(pos); if not hit or (pos - hit.Position).Magnitude > 7 then return end
	local p = carrier(CFrame.fromMatrix(hit.Position + Vector3.new(0, 0.1, 0), Vector3.xAxis, Vector3.yAxis))
	local e = Instance.new("ParticleEmitter")
	e.Texture = RING; e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; e.EmissionDirection = Enum.NormalId.Top
	e.Speed = NumberRange.new(0.01); e.Rate = 0; e.LightEmission = 1; e.LightInfluence = 0; e.Brightness = 2
	e.Lifetime = NumberRange.new(0.32)
	e.Size = NSV({ 0, r * 0.3, 0.4, r * 0.85, 1, r })
	e.Transparency = NS({ 0, 0.35, 0.5, 0.6, 1, 1 }); e.Color = ColorSequence.new(color or WHITE); e.Parent = p
	e:Emit(1)
	task.delay(0.5, function() p:Destroy() end)
end
return M
