-- Builds ReplicatedStorage.FireballVFX, v3 (2026-11-22): the Y fireball on the APPROVED eroding fire (Fireball v3
-- recipe: a flame x moving Voronoi cells ^ power over life, baked into a 4x4 OneShot flipbook; refs: Gabriel Aguiar
-- stylized fire, Unity + UE5). Same structure / names as v2, so StarterPlayerScripts.FireballDemo is unchanged.
--   ORB    Flames: eroding flames born at the ball and LEFT IN THE WORLD, so the flight leaves a trail of fire breaking
--          up into cells behind it (no Trail instance); Core: locked to the ball, dense + hot (the head, reads end-on);
--          Embers; Light
--   IMPACT Flash + Flash2 (one-two), Burst (HERO: eroding flames thrown out with high speed + high drag, then rising
--          and eating away), BurstCore, Tongues (eroding flames flung flat along the surface, tips out), Specks (spark
--          ring), Smoke (the SAME flipbook in black, small, behind - as both references do), Ring, Glow, Pop
--   CHARGE Tongues (eroding flames pulled inward from a sphere; v2's Rotation/Lifetime/Speed had been swallowed by a
--          comment), Ring, Core (eroding flames locked to the forming ball, grown by the script)
-- Attributes on one-shots: EmitCount, EmitDelay.
local RS = game:GetService("ReplicatedStorage")
local T = {
	FIRE = "rbxassetid://72139173259332",            -- erosion_flame_4x4 (colours baked in)
	RING = "rbxassetid://112886548269748", SPECK = "rbxassetid://70767769219559", GLOW = "rbxassetid://118734239312179",
	EMBER = "rbxasset://textures/particles/sparkles_main.dds", SCORCH = "rbxassetid://99304862271692",
}
local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1])) end return NumberSequence.new(k) end
local function CS(t) local k = {} for i = 1, #t, 2 do table.insert(k, ColorSequenceKeypoint.new(t[i], t[i + 1])) end return ColorSequence.new(k) end
local C = Color3.fromRGB
local WHITE = ColorSequence.new(Color3.new(1, 1, 1))
local FB = { FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot }
local function E(parent, name, p, count, delay)
	local e = Instance.new("ParticleEmitter"); e.Name = name; e.LightInfluence = 0
	for k, v in pairs(p) do e[k] = v end
	if count then e:SetAttribute("EmitCount", count) end
	if delay then e:SetAttribute("EmitDelay", delay) end
	e.Parent = parent
	return e
end
local function fire(parent, name, p, count, delay)          -- an eroding-flame emitter
	p.Texture = T.FIRE; p.FlipbookLayout = FB.FlipbookLayout; p.FlipbookMode = FB.FlipbookMode
	p.Color = p.Color or WHITE; p.LightEmission = p.LightEmission or 1; p.Brightness = p.Brightness or 2.2
	return E(parent, name, p, count, delay)
end

local old = RS:FindFirstChild("FireballVFX")
if old then
	local bk = game.ServerStorage:FindFirstChild("XGBackups_v496") or Instance.new("Folder"); bk.Name = "XGBackups_v496"; bk.Parent = game.ServerStorage
	if not bk:FindFirstChild("FireballVFX_v2") then old.Name = "FireballVFX_v2"; old.Parent = bk else old:Destroy() end
end
local root = Instance.new("Folder"); root.Name = "FireballVFX"
root:SetAttribute("Version", 3)
root:SetAttribute("ScorchTexture", T.SCORCH)

-- ===== ORB (carrier faces the flight direction)
local orb = Instance.new("Attachment"); orb.Name = "Orb"
-- (the demo script emits these along the path; random backward speed + high drag spreads them over the gap between frames)
fire(orb, "Flames", { Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 170, Lifetime = NumberRange.new(0.45, 0.7),
	EmissionDirection = Enum.NormalId.Back, Speed = NumberRange.new(0, 34), SpreadAngle = Vector2.new(18, 18), Drag = 7, Acceleration = Vector3.new(0, 4, 0),
	Rotation = NumberRange.new(-28, 28), RotSpeed = NumberRange.new(-45, 45), Size = NS({ 0, 1.7, 0.25, 2.1, 1, 1.1 }), ZOffset = 0.1 })
fire(orb, "Core", { Orientation = Enum.ParticleOrientation.FacingCamera, LockedToPart = true, Rate = 40, Lifetime = NumberRange.new(0.25, 0.35),
	Speed = NumberRange.new(0, 0.5), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(-25, 25), RotSpeed = NumberRange.new(-40, 40),
	Size = NS({ 0, 1.15, 0.3, 1.35, 1, 1.0 }), Brightness = 2.6, ZOffset = 0.4 })
E(orb, "Embers", { Texture = T.EMBER, Orientation = Enum.ParticleOrientation.FacingCamera, EmissionDirection = Enum.NormalId.Back,
	Rate = 26, Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(3, 9), SpreadAngle = Vector2.new(50, 50), Drag = 2,
	Acceleration = Vector3.new(0, 3, 0), Size = NS({ 0, 0, 0.2, 0.2, 1, 0 }), RotSpeed = NumberRange.new(-200, 200),
	Color = CS({ 0, C(255, 230, 150), 1, C(255, 95, 25) }), LightEmission = 1, Brightness = 3, ZOffset = 0.3 })
local pl = Instance.new("PointLight"); pl.Name = "Light"; pl.Color = C(255, 150, 60); pl.Range = 14; pl.Brightness = 2.5; pl.Shadows = false; pl.Parent = orb
orb.Parent = root

-- ===== IMPACT (carrier faces the surface normal; Front = away from the surface)
local imp = Instance.new("Attachment"); imp.Name = "Impact"
E(imp, "Flash", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0,
	Lifetime = NumberRange.new(0.04, 0.04), Speed = NumberRange.new(0, 0), Size = NS({ 0, 4, 1, 4.6 }), Transparency = NS({ 0, 0.1, 1, 0.1 }),
	Color = ColorSequence.new(C(255, 240, 200)), LightEmission = 1, Brightness = 4, ZOffset = 3 }, 1)
E(imp, "Flash2", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0,
	Lifetime = NumberRange.new(0.05, 0.05), Speed = NumberRange.new(0, 0), Size = NS({ 0, 3.5, 1, 4 }), Transparency = NS({ 0, 0.1, 1, 0.1 }),
	Color = ColorSequence.new(C(255, 200, 100)), LightEmission = 1, Brightness = 5, ZOffset = 3 }, 1, 0.07)
fire(imp, "Burst", { Orientation = Enum.ParticleOrientation.FacingCamera, EmissionDirection = Enum.NormalId.Front, Rate = 0,
	Lifetime = NumberRange.new(0.55, 0.85), Speed = NumberRange.new(10, 24), SpreadAngle = Vector2.new(80, 80), Drag = 7,
	Acceleration = Vector3.new(0, 6, 0), Rotation = NumberRange.new(-35, 35), RotSpeed = NumberRange.new(-50, 50),
	Size = NS({ 0, 2.4, 0.3, 3.0, 1, 1.6 }), Brightness = 1.9, LightEmission = 0.6, ZOffset = 1 }, 14)   -- LightEmission 0.6: 14 stacked flames blew out to flat white
fire(imp, "BurstCore", { Orientation = Enum.ParticleOrientation.FacingCamera, EmissionDirection = Enum.NormalId.Front, Rate = 0,
	Lifetime = NumberRange.new(0.35, 0.5), Speed = NumberRange.new(2, 5), SpreadAngle = Vector2.new(60, 60), Drag = 5,
	Acceleration = Vector3.new(0, 4, 0), Rotation = NumberRange.new(-25, 25), Size = NS({ 0, 2.2, 0.3, 2.6, 1, 1.6 }), Brightness = 1.9, LightEmission = 0.6, ZOffset = 1.3 }, 3)
fire(imp, "Tongues", { Orientation = Enum.ParticleOrientation.VelocityParallel, EmissionDirection = Enum.NormalId.Front, Rate = 0,
	Rotation = NumberRange.new(-90, -90), Lifetime = NumberRange.new(0.35, 0.55), Speed = NumberRange.new(26, 42), SpreadAngle = Vector2.new(85, 85), Drag = 8,
	Size = NS({ 0, 1.0, 0.3, 1.4, 1, 0.7 }), ZOffset = 1.2 }, 9)
E(imp, "Specks", { Texture = T.SPECK, Orientation = Enum.ParticleOrientation.VelocityParallel, Rate = 0,
	Rotation = NumberRange.new(90, 90), Lifetime = NumberRange.new(0.25, 0.65), Speed = NumberRange.new(45, 95), SpreadAngle = Vector2.new(80, 80), Drag = 9,
	Acceleration = Vector3.new(0, -6, 0), Size = NS({ 0, 0.5, 0.6, 0.35, 1, 0 }),
	Color = CS({ 0, C(255, 252, 230), 0.35, C(255, 214, 80), 1, C(255, 110, 25) }), LightEmission = 1, Brightness = 3, ZOffset = 1.5 }, 22)
fire(imp, "Smoke", { Orientation = Enum.ParticleOrientation.FacingCamera, EmissionDirection = Enum.NormalId.Front, Rate = 0,
	Lifetime = NumberRange.new(1.0, 1.4), Speed = NumberRange.new(4, 7), SpreadAngle = Vector2.new(55, 55), Drag = 3,
	Acceleration = Vector3.new(0, 4, 0), Rotation = NumberRange.new(-30, 30), RotSpeed = NumberRange.new(-30, 30),
	Size = NS({ 0, 0, 0.2, 2.6, 1, 3.4 }), Transparency = NS({ 0, 0.25, 1, 0.5 }),
	Color = ColorSequence.new(C(12, 8, 8)), LightEmission = 0, Brightness = 1, ZOffset = -1.5 }, 4, 0.08)
E(imp, "Ring", { Texture = T.RING, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Front,
	Rate = 0, Lifetime = NumberRange.new(0.32, 0.32), Speed = NumberRange.new(0.01, 0.01),
	Size = NS({ 0, 2, 0.35, 9, 1, 12 }), Transparency = NS({ 0, 0, 0.5, 0.3, 1, 1 }),
	Color = ColorSequence.new(C(255, 190, 90)), LightEmission = 1, Brightness = 3, ZOffset = 0.2 }, 1, 0.02)
E(imp, "Glow", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0,
	Lifetime = NumberRange.new(0.45, 0.45), Speed = NumberRange.new(0, 0), Size = NS({ 0, 7, 1, 8 }), Transparency = NS({ 0, 0.55, 1, 1 }),
	Color = ColorSequence.new(C(255, 110, 25)), LightEmission = 1, Brightness = 2, ZOffset = -2 }, 1)
E(imp, "Pop", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0,
	Lifetime = NumberRange.new(0.06, 0.06), Speed = NumberRange.new(0, 0), Size = NS({ 0, 1.1, 1, 1.4 }), Transparency = NS({ 0, 0.1, 1, 0.1 }),
	Color = ColorSequence.new(C(255, 220, 120)), LightEmission = 1, Brightness = 5, ZOffset = 3 }, 0)  -- release pop at the hand only
imp.Parent = root

-- ===== CHARGE (cloned onto Attachments at the hand by the demo)
local charge = Instance.new("Folder"); charge.Name = "Charge"
fire(charge, "Tongues", { Orientation = Enum.ParticleOrientation.VelocityParallel, EmissionDirection = Enum.NormalId.Front,
	SpreadAngle = Vector2.new(0, 0), Rate = 0, Rotation = NumberRange.new(-90, -90), Lifetime = NumberRange.new(0.2, 0.26),
	Speed = NumberRange.new(9, 12), Size = NS({ 0, 0.5, 0.4, 0.9, 1, 0.3 }), ZOffset = 0.3 })
E(charge, "Ring", { Texture = T.RING, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 6, LockedToPart = true,
	Lifetime = NumberRange.new(0.22, 0.22), Speed = NumberRange.new(0, 0), Rotation = NumberRange.new(-180, 180), RotSpeed = NumberRange.new(280, 360),
	Size = NS({ 0, 2.4, 1, 0.3 }), Transparency = NS({ 0, 0.4, 0.6, 0, 1, 0.2 }),
	Color = ColorSequence.new(C(255, 190, 90)), LightEmission = 1, Brightness = 2.5, ZOffset = 0.4 })
fire(charge, "Core", { Orientation = Enum.ParticleOrientation.FacingCamera, LockedToPart = true, Rate = 34, Lifetime = NumberRange.new(0.25, 0.35),
	Speed = NumberRange.new(0, 0.3), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(-25, 25), RotSpeed = NumberRange.new(-40, 40),
	Size = NS({ 0, 0.2, 1, 0.2 }), Brightness = 2.6, ZOffset = 0.5 })
charge.Parent = root

root.Parent = RS
return "FireballVFX v3 built: Orb " .. #orb:GetChildren() .. " / Impact " .. #imp:GetChildren() .. " / Charge " .. #charge:GetChildren()
