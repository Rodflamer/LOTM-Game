-- Builds ReplicatedStorage.FireballVFX (run in Edit with execute_luau). 2026-11-20, the first fire VFX after the reset.
-- Layers, each with ONE job (the user's wind standard: few layers, each doing one thing well, dark-glow halo):
--   ORB (in flight, LockedToPart where it must stay on the ball):
--     Body   - Blender-rendered volumetric fire (fireorb_4x4, looping, random start frame): the fireball itself
--     Halo   - the same fire in near-black ember with LightEmission 1 + high Brightness = soft heat glow (wind recipe)
--     Licks  - flame-lick flipbook shed BEHIND the ball (not locked, VelocityParallel): the tail, no Trail
--     Embers - a few sparks drifting off
--     Light  - warm PointLight
--   IMPACT (one-shot):
--     Flash  - 2-frame white-hot pop (colour goes through white at contact)
--     Burst  - Blender-rendered fire burst (fireburst_4x4): grows, peaks, erodes - no smoke cloud
--     Embers - a spray of sparks with drag
--     Light  - a pulse handled by the script
local RS = game:GetService("ReplicatedStorage")
local ORB_TEX, BURST_TEX = "rbxassetid://91272064202308", "rbxassetid://138373118259119"
local LICK_TEX, EMBER_TEX = "rbxassetid://71642922117876", "rbxassetid://123655507828776"

local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1])) end return NumberSequence.new(k) end
local function CS(t) local k = {} for i = 1, #t, 2 do table.insert(k, ColorSequenceKeypoint.new(t[i], t[i + 1])) end return ColorSequence.new(k) end
local C = Color3.fromRGB
local function E(parent, name, p)
	local e = Instance.new("ParticleEmitter"); e.Name = name; e.LightInfluence = 0
	for k, v in pairs(p) do e[k] = v end
	e.Parent = parent
	return e
end
local FIRE = CS({0, C(255, 246, 220), 0.2, C(255, 200, 100), 0.5, C(255, 120, 30), 0.8, C(210, 50, 14), 1, C(120, 22, 8)})

local old = RS:FindFirstChild("FireballVFX"); if old then old:Destroy() end
local root = Instance.new("Folder"); root.Name = "FireballVFX"

-- ===== ORB
local orb = Instance.new("Attachment"); orb.Name = "Orb"
E(orb, "Body", { Texture = ORB_TEX, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(20, 26), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCamera,
	LockedToPart = true, Rate = 32, Lifetime = NumberRange.new(0.3, 0.45), Speed = NumberRange.new(0, 0),
	Rotation = NumberRange.new(-180, 180), RotSpeed = NumberRange.new(-70, 70),
	Size = NS({0, 1.35, 1, 1.5}), Transparency = NS({0, 1, 0.15, 0.05, 0.75, 0.15, 1, 1}),
	Color = ColorSequence.new(Color3.new(1, 1, 1)), LightEmission = 0.3, Brightness = 1.6, ZOffset = 0.6 })
E(orb, "Halo", { Texture = ORB_TEX, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(12, 16), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCamera,
	LockedToPart = true, Rate = 8, Lifetime = NumberRange.new(0.5, 0.7), Speed = NumberRange.new(0, 0),
	Rotation = NumberRange.new(-180, 180), Size = NS({0, 2.6, 1, 3.1}), Transparency = NS({0, 1, 0.3, 0.35, 1, 1}),
	Color = ColorSequence.new(C(46, 16, 4)), LightEmission = 1, Brightness = 8, ZOffset = -0.4 })
-- Tail: the same volumetric fire shed behind the ball, shrinking and cooling (a flat flame-lick card read as a pale quad)
E(orb, "Licks", { Texture = ORB_TEX, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(20, 26), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCamera,
	EmissionDirection = Enum.NormalId.Back, Rate = 40, Lifetime = NumberRange.new(0.25, 0.4), Speed = NumberRange.new(1, 2.5),
	SpreadAngle = Vector2.new(12, 12), Drag = 2, Rotation = NumberRange.new(-180, 180), RotSpeed = NumberRange.new(-90, 90),
	Size = NS({0, 0.75, 1, 0.1}), Transparency = NS({0, 0.4, 0.5, 0.55, 1, 1}),
	Color = CS({0, C(255, 220, 170), 0.5, C(255, 140, 60), 1, C(200, 60, 20)}), LightEmission = 0.4, Brightness = 1.5, ZOffset = 0.1 })
E(orb, "Embers", { Texture = EMBER_TEX, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	EmissionDirection = Enum.NormalId.Back, Rate = 7, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(2, 5),
	SpreadAngle = Vector2.new(50, 50), Drag = 2, Acceleration = Vector3.new(0, 3, 0), Size = NS({0, 1.0, 1, 1.2}),
	Transparency = NS({0, 0.2, 1, 1}), Color = CS({0, C(255, 220, 140), 1, C(255, 110, 30)}), LightEmission = 1, Brightness = 3 })
local pl = Instance.new("PointLight"); pl.Name = "Light"; pl.Color = C(255, 140, 50); pl.Range = 14; pl.Brightness = 2.2; pl.Shadows = false; pl.Parent = orb
orb.Parent = root

-- ===== IMPACT
local imp = Instance.new("Attachment"); imp.Name = "Impact"
E(imp, "Flash", { Texture = ORB_TEX, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Random,
	Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0, Lifetime = NumberRange.new(0.07, 0.08), Speed = NumberRange.new(0, 0),
	Size = NS({0, 2.6, 1, 4.2}), Transparency = NS({0, 0, 1, 0.6}), Color = ColorSequence.new(C(255, 250, 235)),
	LightEmission = 1, Brightness = 3, ZOffset = 1 }):SetAttribute("EmitCount", 1)
E(imp, "Burst", { Texture = BURST_TEX, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 0, Lifetime = NumberRange.new(0.6, 0.75), Speed = NumberRange.new(0.5, 2.5),
	SpreadAngle = Vector2.new(180, 180), Drag = 4, Acceleration = Vector3.new(0, 2, 0), Rotation = NumberRange.new(-180, 180),
	Size = NS({0, 3.6, 1, 4.4}), Transparency = NS({0, 0, 0.85, 0.1, 1, 1}), Color = ColorSequence.new(Color3.new(1, 1, 1)),
	LightEmission = 0.3, Brightness = 1.6, ZOffset = 0.5 }):SetAttribute("EmitCount", 3)
E(imp, "Embers", { Texture = EMBER_TEX, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Rate = 0, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(16, 30), SpreadAngle = Vector2.new(180, 180), Drag = 3,
	Acceleration = Vector3.new(0, -8, 0), Size = NS({0, 1.2, 1, 1.4}), Transparency = NS({0, 0.1, 1, 1}),
	Color = CS({0, C(255, 230, 160), 1, C(255, 100, 25)}), LightEmission = 1, Brightness = 3 }):SetAttribute("EmitCount", 18)
imp.Parent = root

root.Parent = RS
return "FireballVFX built: Orb " .. #orb:GetChildren() .. " / Impact " .. #imp:GetChildren()
