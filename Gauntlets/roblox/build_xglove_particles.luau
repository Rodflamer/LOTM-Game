-- Builds ReplicatedStorage.EmberGauntlets.VFX.{HandFlames, Wind} (run in Edit with execute_luau). 2026-11-20 quality pass.
-- Standard = the user's WIND (`wind ` part): layered emitters, each with one job; a dark-glow halo layer
-- (near-black colour + LightEmission 1 + high Brightness = soft controlled glow); LightInfluence 0 so the sunset
-- doesn't muddy it. Flames are real ANIMATED flipbooks (SyphoDev fire_loop_soft / fire_burst_soft, tinted) - not
-- one static sprite. Ids: Gauntlets/vfx_tex/ASSET_IDS.md
local VFX = game.ReplicatedStorage.EmberGauntlets.VFX
local FLAME, BURST, GUST, EMBERS = "rbxassetid://71642922117876", "rbxassetid://71848928508868", "rbxassetid://105086138037264", "rbxassetid://123655507828776"

local function NS(t) local k = {} for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1])) end return NumberSequence.new(k) end
local function CS(t) local k = {} for i = 1, #t, 2 do table.insert(k, ColorSequenceKeypoint.new(t[i], t[i + 1])) end return ColorSequence.new(k) end
local C = Color3.fromRGB
local function E(parent, name, p)
	local e = Instance.new("ParticleEmitter"); e.Name = name
	e.LightInfluence = 0; e.LightEmission = 1
	for k, v in pairs(p) do e[k] = v end
	e.Parent = parent
	return e
end
-- fire ramp: white-hot base -> gold -> orange -> deep red tips (flipbook frames are white, so Color does all the colour)
local FIRE = CS({0, C(255, 250, 235), 0.18, C(255, 214, 120), 0.45, C(255, 134, 30), 0.75, C(230, 64, 14), 1, C(140, 24, 8)})

for _, n in ipairs({"HandFlames", "Wind"}) do local o = VFX:FindFirstChild(n); if o then o:Destroy() end end

local hf = Instance.new("Attachment"); hf.Name = "HandFlames"
-- 1 Flames: the body of the fire - animated licks rising off the glove
E(hf, "Flames", { Texture = FLAME, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(24, 32), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
	Rate = 34, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(1.2, 2.4), SpreadAngle = Vector2.new(14, 14),
	Acceleration = Vector3.new(0, 7, 0), Drag = 1.5, Rotation = NumberRange.new(-8, 8), RotSpeed = NumberRange.new(-20, 20),
	Size = NS({0, 0.45, 0.25, 0.95, 0.7, 0.8, 1, 0.25}), Transparency = NS({0, 1, 0.12, 0.08, 0.6, 0.3, 1, 1}),
	Color = FIRE, Brightness = 2.2, ZOffset = 0.2, Enabled = false })
-- 2 Glow: the wind recipe's dark-glow halo, here in ember-brown - a soft warm bloom round the flame, never a hard disc
E(hf, "Glow", { Texture = FLAME, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(14, 18), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
	Rate = 9, Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(0.5, 1), Acceleration = Vector3.new(0, 4, 0), Drag = 1,
	Size = NS({0, 1.2, 0.5, 1.9, 1, 1.2}), Transparency = NS({0, 1, 0.25, 0.35, 1, 1}),
	Color = CS({0, C(40, 14, 2), 1, C(26, 6, 1)}), Brightness = 6, ZOffset = -0.3, Enabled = false })
-- 3 Core: white-hot heart sitting in the palm (locked, so it never lags behind the hand)
E(hf, "Core", { Texture = FLAME, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
	FlipbookFramerate = NumberRange.new(30, 30), FlipbookStartRandom = true, Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
	Rate = 14, Lifetime = NumberRange.new(0.2, 0.3), Speed = NumberRange.new(0, 0), LockedToPart = true,
	Size = NS({0, 0.55, 1, 0.4}), Transparency = NS({0, 0.35, 1, 1}),
	Color = CS({0, C(255, 255, 245), 1, C(255, 220, 140)}), Brightness = 2.2, ZOffset = 0.5, Enabled = false })
-- 4 Burst: one-shot flipbook eruptions for impacts and ignitions
E(hf, "Burst", { Texture = BURST, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Rate = 0, Lifetime = NumberRange.new(0.4, 0.55),
	Speed = NumberRange.new(5, 10), SpreadAngle = Vector2.new(180, 180), Drag = 4, Acceleration = Vector3.new(0, 6, 0),
	Rotation = NumberRange.new(-25, 25), Size = NS({0, 1.1, 1, 1.6}), Transparency = NS({0, 0.2, 0.7, 0.45, 1, 1}),
	Color = FIRE, Brightness = 1.5, ZOffset = 0.3 })
-- 5 Embers: drifting sparks (flipbook of rising embers), sparse
E(hf, "Embers", { Texture = EMBERS, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 5, Lifetime = NumberRange.new(0.8, 1.3),
	Speed = NumberRange.new(1.5, 3), SpreadAngle = Vector2.new(35, 35), Acceleration = Vector3.new(0, 3, 0), Drag = 1.5,
	Size = NS({0, 1.1, 1, 1.4}), Transparency = NS({0, 0.2, 1, 1}),
	Color = CS({0, C(255, 220, 140), 1, C(255, 110, 30)}), Brightness = 3, Enabled = false })
local pl = Instance.new("PointLight"); pl.Color = C(255, 150, 60); pl.Range = 7; pl.Brightness = 2; pl.Enabled = false; pl.Parent = hf
hf.Parent = VFX

-- WIND off the gauntlets - built exactly like the user's wind: flat dark-glow rings (VelocityPerpendicular) + gust curls
local w = Instance.new("Attachment"); w.Name = "Wind"
E(w, "Gust", { Texture = GUST, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Orientation = Enum.ParticleOrientation.FacingCamera, Rate = 6, Lifetime = NumberRange.new(0.45, 0.6),
	Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(30, 30), Drag = 3, Rotation = NumberRange.new(-180, 180),
	Size = NS({0, 1.4, 1, 2.6}), Transparency = NS({0, 0.25, 1, 1}),
	Color = CS({0, C(16, 16, 16), 1, C(10, 10, 10)}), Brightness = 9, Enabled = false })
E(w, "Ring", { Texture = "rbxassetid://8047533775", Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	Rate = 0, Lifetime = NumberRange.new(0.35, 0.5), Speed = NumberRange.new(0.5, 1), RotSpeed = NumberRange.new(-200, 200),
	Size = NS({0, 0.6, 1, 4.5}), Transparency = NS({0, 1, 0.35, 0.45, 1, 1}), Squash = NS({0, 0, 1, 0}),
	Color = CS({0, C(12, 12, 12), 1, C(10, 10, 10)}), Brightness = 8 })
w.Parent = VFX
return "built HandFlames (" .. #hf:GetChildren() .. ") + Wind (" .. #w:GetChildren() .. ")"
