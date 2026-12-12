-- Builds ReplicatedStorage.FireballVFX, v2 (2026-11-21): STYLISED ANIME fire (the Pew / Twist VFX look), replacing
-- the v1 soft volumetric puff. Run in Edit with execute_luau. Textures: v2/make_toon_fire.py (cel bands, hard edges).
-- One hero read per phase; every other layer is small and supporting.
--   ORB    Head (small upright flame, for the end-on view), Tail (flame stretched along the
--          velocity: VelocityParallel + Squash, shed behind - no Trail), Embers (diamond specks, high speed + drag),
--          Glow (soft orange, behind), Light
--   IMPACT Flash + Flash2 (0.04 s white pops, one-two), Burst (HERO: spiky toon burst that cools and breaks apart),
--          Specks (VelocityParallel ring, high speed + high drag, randomised), Chunks (flame tongues flung out),
--          Smoke (dark cel smoke UNDER the fire), Ring (thin shock ring), Glow
--          + scorch decal and flung rocks, done by the demo script
-- Attributes on one-shots: EmitCount, EmitDelay (the place's convention).
local RS = game:GetService("ReplicatedStorage")
local T = {
	FLAME = "rbxassetid://106204489320819", BURST = "rbxassetid://131958228124492", SMOKE = "rbxassetid://107034876179737",
	RING = "rbxassetid://112886548269748", SPECK = "rbxassetid://70767769219559", GLOW = "rbxassetid://118734239312179",
	SCORCH = "rbxassetid://99304862271692",
}

local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1])) end return NumberSequence.new(k) end
local function CS(t) local k = {} for i = 1, #t, 2 do table.insert(k, ColorSequenceKeypoint.new(t[i], t[i + 1])) end return ColorSequence.new(k) end
local C = Color3.fromRGB
local WHITE = ColorSequence.new(Color3.new(1, 1, 1))
local function E(parent, name, p, count, delay)
	local e = Instance.new("ParticleEmitter"); e.Name = name; e.LightInfluence = 0
	for k, v in pairs(p) do e[k] = v end
	if count then e:SetAttribute("EmitCount", count) end
	if delay then e:SetAttribute("EmitDelay", delay) end
	e.Parent = parent
	return e
end
-- ease-out shrink: size holds then drops fast at the end (keypoints: time, value, envelope)
local function easeOut(a, b) return NS({0, a, 0.25, a * 0.95, 0.6, a * 0.7, 1, b}) end

local old = RS:FindFirstChild("FireballVFX"); if old then old:Destroy() end
local root = Instance.new("Folder"); root.Name = "FireballVFX"
root:SetAttribute("Version", 2)
root:SetAttribute("ScorchTexture", T.SCORCH)

-- ===== ORB (on a carrier part that faces the flight direction; Back = behind the ball)
local orb = Instance.new("Attachment"); orb.Name = "Orb"
E(orb, "Head", { Texture = T.FLAME, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(24, 30), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCamera,
	LockedToPart = true, Rate = 20, Lifetime = NumberRange.new(0.18, 0.24), Speed = NumberRange.new(0, 0),
	Rotation = NumberRange.new(-20, 20), Size = NS({0, 1.3, 1, 1.3}), Transparency = NS({0, 0, 1, 0}),
	Color = WHITE, LightEmission = 0.25, Brightness = 1.4, ZOffset = -0.3 })  -- upright tongue: reads when the comet is seen end-on
E(orb, "Tail", { Texture = T.FLAME, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(24, 30), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.VelocityParallel,
	EmissionDirection = Enum.NormalId.Back, Rate = 120, Rotation = NumberRange.new(-90, -90), Lifetime = NumberRange.new(0.14, 0.26), Speed = NumberRange.new(5, 9),
	SpreadAngle = Vector2.new(6, 6), Drag = 3, Squash = NS({0, 0.6, 1, 1.4}),
	Size = easeOut(0.95, 0), Transparency = NS({0, 0, 1, 0}), Color = WHITE, LightEmission = 0.25, Brightness = 1.4, ZOffset = 0.2 })
E(orb, "Embers", { Texture = T.SPECK, Orientation = Enum.ParticleOrientation.VelocityParallel,
	EmissionDirection = Enum.NormalId.Back, Rate = 45, Rotation = NumberRange.new(90, 90), Lifetime = NumberRange.new(0.2, 0.6), Speed = NumberRange.new(6, 18),
	SpreadAngle = Vector2.new(40, 40), Drag = 5, Acceleration = Vector3.new(0, 4, 0),
	Size = easeOut(0.4, 0), Transparency = NS({0, 0, 1, 0}),
	Color = CS({0, C(255, 250, 220), 0.4, C(255, 210, 80), 1, C(255, 110, 30)}), LightEmission = 1, Brightness = 2.5, ZOffset = 0.3 })
E(orb, "Glow", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, LockedToPart = true,
	Rate = 10, Lifetime = NumberRange.new(0.25, 0.3), Speed = NumberRange.new(0, 0),
	Size = NS({0, 3.2, 1, 3.4}), Transparency = NS({0, 1, 0.3, 0.45, 1, 1}),
	Color = ColorSequence.new(C(255, 120, 30)), LightEmission = 1, Brightness = 2, ZOffset = -1 })
local pl = Instance.new("PointLight"); pl.Name = "Light"; pl.Color = C(255, 150, 60); pl.Range = 14; pl.Brightness = 2.5; pl.Shadows = false; pl.Parent = orb
orb.Parent = root

-- ===== IMPACT (carrier faces the surface normal; Front = away from the surface)
local imp = Instance.new("Attachment"); imp.Name = "Impact"
E(imp, "Flash", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0,
	Lifetime = NumberRange.new(0.04, 0.04), Speed = NumberRange.new(0, 0), Size = NS({0, 5, 1, 6}), Transparency = NS({0, 0, 1, 0}),
	Color = ColorSequence.new(C(255, 252, 235)), LightEmission = 1, Brightness = 6, ZOffset = 3 }, 1)
E(imp, "Flash2", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0,
	Lifetime = NumberRange.new(0.04, 0.04), Speed = NumberRange.new(0, 0), Size = NS({0, 3.5, 1, 4}), Transparency = NS({0, 0.1, 1, 0.1}),
	Color = ColorSequence.new(C(255, 220, 120)), LightEmission = 1, Brightness = 5, ZOffset = 3 }, 1, 0.07)
E(imp, "Burst", { Texture = T.BURST, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0, Lifetime = NumberRange.new(0.5, 0.6), Speed = NumberRange.new(0, 0),
	Rotation = NumberRange.new(-180, 180), Size = NS({0, 4.2, 1, 4.6}), Transparency = NS({0, 0, 1, 0}),
	Color = WHITE, LightEmission = 0.2, Brightness = 1.5, ZOffset = 1 }, 1)
E(imp, "BurstSide", { Texture = T.BURST, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0, Lifetime = NumberRange.new(0.4, 0.55), Speed = NumberRange.new(4, 8),
	SpreadAngle = Vector2.new(70, 70), Drag = 8, Rotation = NumberRange.new(-180, 180), Size = NS({0, 2.2, 1, 2.6}), Transparency = NS({0, 0, 1, 0}),
	Color = WHITE, LightEmission = 0.2, Brightness = 1.5, ZOffset = 0.9 }, 3, 0.03)
E(imp, "Specks", { Texture = T.SPECK, Orientation = Enum.ParticleOrientation.VelocityParallel, Rate = 0,
	Rotation = NumberRange.new(90, 90), Lifetime = NumberRange.new(0.25, 0.65), Speed = NumberRange.new(45, 95), SpreadAngle = Vector2.new(80, 80), Drag = 9,
	Acceleration = Vector3.new(0, -6, 0), Size = easeOut(0.5, 0), Transparency = NS({0, 0, 1, 0}),
	Color = CS({0, C(255, 252, 230), 0.35, C(255, 214, 80), 1, C(255, 110, 25)}), LightEmission = 1, Brightness = 3, ZOffset = 1.5 }, 26)
E(imp, "Chunks", { Texture = T.FLAME, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(24, 30), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.VelocityParallel,
	Rate = 0, Rotation = NumberRange.new(90, 90), Lifetime = NumberRange.new(0.25, 0.45), Speed = NumberRange.new(22, 40), SpreadAngle = Vector2.new(75, 75), Drag = 7,
	Squash = NS({0, 0.4, 1, 0.8}), Size = easeOut(1.0, 0), Transparency = NS({0, 0, 1, 0}),
	Color = WHITE, LightEmission = 0.2, Brightness = 1.5, ZOffset = 1.2 }, 9)
E(imp, "Smoke", { Texture = T.SMOKE, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0, Lifetime = NumberRange.new(0.8, 1.1), Speed = NumberRange.new(3, 7),
	SpreadAngle = Vector2.new(70, 70), Drag = 4, Acceleration = Vector3.new(0, 3, 0), Rotation = NumberRange.new(-30, 30),
	Size = NS({0, 2.6, 1, 3.6}), Transparency = NS({0, 0.05, 1, 0.05}),
	Color = WHITE, LightEmission = 0, Brightness = 1, ZOffset = -1.5 }, 4, 0.06)
E(imp, "Ring", { Texture = T.RING, Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Front,
	Rate = 0, Lifetime = NumberRange.new(0.32, 0.32), Speed = NumberRange.new(0.01, 0.01),
	Size = NS({0, 2, 0.35, 9, 1, 12}), Transparency = NS({0, 0, 0.5, 0.3, 1, 1}),
	Color = ColorSequence.new(C(255, 190, 90)), LightEmission = 1, Brightness = 3, ZOffset = 0.2 }, 1, 0.02)
E(imp, "Glow", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0,
	Lifetime = NumberRange.new(0.45, 0.45), Speed = NumberRange.new(0, 0), Size = NS({0, 7, 1, 8}), Transparency = NS({0, 0.45, 1, 1}),
	Color = ColorSequence.new(C(255, 110, 25)), LightEmission = 1, Brightness = 2, ZOffset = -2 }, 1)
E(imp, "Pop", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0,
	Lifetime = NumberRange.new(0.06, 0.06), Speed = NumberRange.new(0, 0), Size = NS({0, 1.1, 1, 1.4}), Transparency = NS({0, 0.1, 1, 0.1}),
	Color = ColorSequence.new(C(255, 220, 120)), LightEmission = 1, Brightness = 5, ZOffset = 3 }, 0)  -- release pop at the hand only
imp.Parent = root

-- ===== CHARGE (cloned onto Attachments at the hand by the demo; Part-parented emitters barely spawned in testing)
--   Tongues  flame tongues born on a sphere shell, pulled INWARD (tips trail outward)
--   Ring     a converging, spinning ring (the gather "swirl")
--   Core     the forming ball: the script grows its Size over the charge
local charge = Instance.new("Folder"); charge.Name = "Charge"
E(charge, "Tongues", { Texture = T.FLAME, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(24, 30), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.VelocityParallel,
	EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(0, 0),
	Rate = 0,  -- the script emits these from random points on a sphere, aimed at the hand Rotation = NumberRange.new(90, 90), Lifetime = NumberRange.new(0.2, 0.26), Speed = NumberRange.new(9, 12),
	Squash = NS({0, 0.3, 1, 0.8}), Size = NS({0, 0.3, 0.4, 0.9, 1, 0.15}), Transparency = NS({0, 0, 1, 0}),
	Color = WHITE, LightEmission = 0.25, Brightness = 1.4, ZOffset = 0.3 })
E(charge, "Ring", { Texture = T.RING, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 6, LockedToPart = true,
	Lifetime = NumberRange.new(0.22, 0.22), Speed = NumberRange.new(0, 0), Rotation = NumberRange.new(-180, 180), RotSpeed = NumberRange.new(280, 360),
	Size = NS({0, 2.4, 1, 0.3}), Transparency = NS({0, 0.4, 0.6, 0, 1, 0.2}),
	Color = ColorSequence.new(C(255, 190, 90)), LightEmission = 1, Brightness = 2.5, ZOffset = 0.4 })
E(charge, "Core", { Texture = T.FLAME, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(24, 30), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCamera,
	LockedToPart = true, Rate = 24, Lifetime = NumberRange.new(0.12, 0.16), Speed = NumberRange.new(0, 0),
	Rotation = NumberRange.new(-20, 20), Size = NS({0, 0.2, 1, 0.2}), Transparency = NS({0, 0, 1, 0}),
	Color = WHITE, LightEmission = 0.3, Brightness = 1.6, ZOffset = 0.5 })
charge.Parent = root

root.Parent = RS
return "FireballVFX v2 built: Orb " .. #orb:GetChildren() .. " / Impact " .. #imp:GetChildren() .. " / Charge " .. #charge:GetChildren()
