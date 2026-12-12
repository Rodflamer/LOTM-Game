-- Builds ReplicatedStorage.EmberGauntlets.VFX.HandFlames, v3 (2026-11-21): the fire rework in the style the user chose
-- (Pew "Fire Moveset", notes in Obsidian VFX/Lessons/Video study). Run in Edit with execute_luau. Leaves VFX.Wind alone.
-- Bright ADDITIVE hand-drawn-looking fire: white core -> butter -> gold -> thin orange edge (colour baked in the
-- flipbooks), a less-bright orange outer layer for depth, gold crescent strokes, thin spark streaks, black smoke
-- wisps for contrast and soft fire-lit smoke after. Textures: Gauntlets/vfx_tex/pew_style (ids in ASSET_IDS.md).
-- Emitter names Flames/Glow/Core/Burst/Embers are kept (the client and server switch them by name); new ones:
-- Outer, Crescent. (2026-11-21: Wisps + Smoke REMOVED - the user found the black strands / smoke puffs ugly.) Rates here are the IDLE rates (the server enables everything except Burst on
-- awakened gloves); Smoke stays at Rate 0 and is only ever Emit()ted.
local VFX = game.ReplicatedStorage.EmberGauntlets.VFX
local T = {
	FLAME = "rbxassetid://136255468090954", BURST = "rbxassetid://120848560427846", CRES = "rbxassetid://106318558216273",
	STREAK = "rbxassetid://82895092147127", WISP = "rbxassetid://134992611199214", SMOKE = "rbxassetid://84516901295112",
	GLOW = "rbxassetid://118734239312179",
}
local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1])) end return NumberSequence.new(k) end
local function CS(t) local k = {} for i = 1, #t, 2 do table.insert(k, ColorSequenceKeypoint.new(t[i], t[i + 1])) end return ColorSequence.new(k) end
local C = Color3.fromRGB
local WHITE = ColorSequence.new(Color3.new(1, 1, 1))
local G44 = Enum.ParticleFlipbookLayout.Grid4x4
local function E(parent, name, p)
	local e = Instance.new("ParticleEmitter"); e.Name = name
	e.LightInfluence = 0; e.Enabled = false
	for k, v in pairs(p) do e[k] = v end
	e.Parent = parent
	return e
end

local old = VFX:FindFirstChild("HandFlames"); if old then old:Destroy() end
local hf = Instance.new("Attachment"); hf.Name = "HandFlames"
-- 1 Flames: the hero - bright additive fire clumps rising off the glove
E(hf, "Flames", { Texture = T.FLAME, FlipbookLayout = G44, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(24, 32), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
	Rate = 30, Lifetime = NumberRange.new(0.3, 0.5), Speed = NumberRange.new(1, 2.2), SpreadAngle = Vector2.new(14, 14),
	Acceleration = Vector3.new(0, 7, 0), Drag = 1.5, Rotation = NumberRange.new(-8, 8),
	Size = NS({0, 0.7, 0.25, 1.4, 0.7, 1.2, 1, 0.4}), Transparency = NS({0, 1, 0.1, 0, 0.7, 0.1, 1, 1}),
	Color = WHITE, LightEmission = 0.9, Brightness = 2.2, ZOffset = 0.2 })
-- 2 Outer: the same fire, less bright and orange, a bit bigger and behind - depth (the reference's outer clumps)
E(hf, "Outer", { Texture = T.FLAME, FlipbookLayout = G44, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(18, 24), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
	Rate = 10, Lifetime = NumberRange.new(0.4, 0.6), Speed = NumberRange.new(1, 2), SpreadAngle = Vector2.new(20, 20),
	Acceleration = Vector3.new(0, 6, 0), Drag = 1.5, Rotation = NumberRange.new(-12, 12),
	Size = NS({0, 0.9, 0.3, 1.75, 1, 0.65}), Transparency = NS({0, 1, 0.15, 0.25, 1, 1}),
	Color = ColorSequence.new(C(255, 165, 80)), LightEmission = 0.15, Brightness = 1.3, ZOffset = -0.1 })
-- 3 Glow: soft warm gold haze round the fire (the reference glows gold, not dark)
E(hf, "Glow", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 8,
	Lifetime = NumberRange.new(0.4, 0.6), Speed = NumberRange.new(0.3, 0.6), Acceleration = Vector3.new(0, 2, 0),
	Size = NS({0, 1.6, 1, 2.0}), Transparency = NS({0, 1, 0.3, 0.72, 1, 1}),
	Color = ColorSequence.new(C(255, 160, 50)), LightEmission = 1, Brightness = 2, ZOffset = -0.4 })
-- 4 Core: white-hot heart, locked to the palm
E(hf, "Core", { Texture = T.GLOW, Orientation = Enum.ParticleOrientation.FacingCamera, LockedToPart = true, Rate = 14,
	Lifetime = NumberRange.new(0.2, 0.3), Speed = NumberRange.new(0, 0), Size = NS({0, 0.55, 1, 0.4}),
	Transparency = NS({0, 0.2, 1, 1}), Color = ColorSequence.new(C(255, 250, 230)), LightEmission = 1, Brightness = 3, ZOffset = 0.5 })
-- 5 Burst: one-shot fire bursts (impacts, ignitions)
E(hf, "Burst", { Texture = T.BURST, FlipbookLayout = G44, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Rate = 0, Lifetime = NumberRange.new(0.4, 0.55),
	Speed = NumberRange.new(5, 10), SpreadAngle = Vector2.new(180, 180), Drag = 5, Acceleration = Vector3.new(0, 5, 0),
	Rotation = NumberRange.new(-25, 25), Size = NS({0, 1.2, 1, 1.7}), Transparency = NS({0, 0, 1, 0}),
	Color = WHITE, LightEmission = 0.6, Brightness = 1.8, ZOffset = 0.3 })
-- 6 Embers: long thin spark streaks along their path
E(hf, "Embers", { Texture = T.STREAK, Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90, 90),
	Rate = 6, Lifetime = NumberRange.new(0.3, 0.8), Speed = NumberRange.new(3, 7), SpreadAngle = Vector2.new(35, 35),
	Acceleration = Vector3.new(0, 4, 0), Drag = 2, Size = NS({0, 0.38, 0.6, 0.3, 1, 0}), Transparency = NS({0, 0, 1, 0}),
	Color = CS({0, C(255, 250, 215), 0.4, C(255, 205, 80), 1, C(255, 120, 30)}), LightEmission = 1, Brightness = 3, ZOffset = 0.4 })
-- 7 Crescent: thin gold crescent strokes whipping round the fire
E(hf, "Crescent", { Texture = T.CRES, Orientation = Enum.ParticleOrientation.FacingCamera, LockedToPart = true, Rate = 3,
	Lifetime = NumberRange.new(0.22, 0.32), Speed = NumberRange.new(0, 0), Rotation = NumberRange.new(-180, 180),
	RotSpeed = NumberRange.new(-420, 420), Size = NS({0, 0.6, 0.5, 1.0, 1, 1.15}), Transparency = NS({0, 0.2, 0.6, 0.3, 1, 1}),
	Color = ColorSequence.new(C(255, 205, 95)), LightEmission = 1, Brightness = 3, ZOffset = 0.4 })
local pl = Instance.new("PointLight"); pl.Color = C(255, 165, 70); pl.Range = 7; pl.Brightness = 2; pl.Enabled = false; pl.Parent = hf
hf.Parent = VFX
return "built HandFlames v3 (" .. #hf:GetChildren() .. ")"
