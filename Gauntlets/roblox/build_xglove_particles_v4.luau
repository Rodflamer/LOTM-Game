-- HandFlames v4 (2026-11-22): the move fire template moves onto the approved ERODING flame (Fireball v3 recipe).
-- Run in Edit with execute_luau. Backups: ServerStorage.XGBackups_v496.HandFlames_v3; the flight thrusters use an
-- untouched copy, ReplicatedStorage.EmberGauntlets.VFX.ThrusterFlames (user: leave the thrusters alone).
-- Flames / Outer / Burst / Crescent take the baked flipbook (OneShot, Color white); lifetimes grow so the erosion reads;
-- the Pew crescents become small eroding licks. Glow / Core / Embers / light stay.
local TEX = "rbxassetid://72139173259332"
local hf = game.ReplicatedStorage.EmberGauntlets.VFX.HandFlames
local function scaleNS(ns, k)
	local kp = {}
	for _, p in ipairs(ns.Keypoints) do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k)) end
	return NumberSequence.new(kp)
end
local function erode(e, life, sizeK, le)
	e.Texture = TEX
	e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	e.Color = ColorSequence.new(Color3.new(1, 1, 1))
	e.Lifetime = life
	e.Size = scaleNS(e.Size, sizeK)
	e.LightEmission = le
	e.LightInfluence = 0
	e.Rotation = NumberRange.new(-30, 30)
	e.RotSpeed = NumberRange.new(-50, 50)
	e.Transparency = NumberSequence.new(0)
end
erode(hf.Flames, NumberRange.new(0.5, 0.75), 1.4, 1)
erode(hf.Outer, NumberRange.new(0.6, 0.9), 1.3, 0.5)
erode(hf.Burst, NumberRange.new(0.45, 0.65), 1.2, 1)
erode(hf.Crescent, NumberRange.new(0.35, 0.5), 1.1, 1)
hf:SetAttribute("Version", 4)
return "HandFlames v4"
