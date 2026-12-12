-- ReplicatedStorage.EmberGauntlets.XGPunch (2026-11-23): the punch / M1 impact.
-- User: "the punches create a line before the exploding fire looking vfx: remove the line and rework the vfx on the punch
-- to not be solely 2d, but do not specialize in the ugly 3d vfx meshes from blender".
-- FLASH (one frame) -> a SPLASH of flame cards bursting off the knuckles in 3D -> a shock RING lying across the punch
-- (VelocityPerpendicular: it has a real plane) -> SHARDS thrown forward along their own flight (VelocityParallel).
local Cards = require(script.Parent:WaitForChild("XGCards"))
local folder = workspace:FindFirstChild("XGlovesFX") or workspace
local M = {}
local function carrier(pos, dir)
	local p = Instance.new("Part"); p.Anchored = true; p.Transparency = 1; p.Size = Vector3.one * 0.2
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.CFrame = CFrame.lookAt(pos, pos + dir, math.abs(dir.Y) > 0.95 and Vector3.xAxis or Vector3.yAxis); p.Parent = folder
	return p
end
local function NS(...) local k = {} local t = { ... } for i = 1, #t, 2 do k[#k + 1] = NumberSequenceKeypoint.new(t[i], t[i + 1]) end return NumberSequence.new(k) end
local function emit(p, n, set)
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.LightEmission = 1; e.LightInfluence = 0; e.EmissionDirection = Enum.NormalId.Front
	for k, v in pairs(set) do e[k] = v end
	e.Parent = p; e:Emit(n)
end
-- 2026-11-23 (user: "sometimes the vfx will display behind the player's body: only play where the fists are directed"): the
-- server's point is already old when it arrives, so the spot comes from the REAL fist on this screen, pushed out to at least
-- `reach` studs in FRONT of the body along the way it faces now.
function M.front(char, side, reach)
	local hrp = char and char:FindFirstChild("HumanoidRootPart"); if not hrp then return nil end
	local dir = hrp.CFrame.LookVector
	local hand = char:FindFirstChild((side == "L" and "Left" or "Right") .. "Hand")
	local o = hand and hrp.CFrame:PointToObjectSpace(hand.Position) or Vector3.new(0, 0.4, -2)
	return hrp.CFrame:PointToWorldSpace(Vector3.new(math.clamp(o.X, -0.9, 0.9), math.clamp(o.Y, -1.2, 1.8), math.min(o.Z - 0.5, -(reach or 2.4)))), dir
end
-- d = { pos, dir, fin, flame, heavy, awake, ult, landed }
function M.hit(d)
	local pos, dir = d.pos, d.dir.Unit
	local k = (d.flame and 1.7) or (d.fin and 1.35) or (d.heavy and 1.15) or 0.85
	if d.awake then k *= 1.2 end
	if not d.landed then k *= 0.7 end
	local c1 = d.ult and Color3.fromRGB(120, 200, 255) or Color3.fromRGB(255, 190, 80)
	local c2 = d.ult and Color3.fromRGB(40, 110, 255) or Color3.fromRGB(255, 105, 30)
	local pale = d.ult and Color3.fromRGB(225, 244, 255) or Color3.fromRGB(255, 240, 200)
	local p = carrier(pos, dir)
	emit(p, 1, { Texture = "rbxassetid://118734239312179", Lifetime = NumberRange.new(0.09), Speed = NumberRange.new(0), Size = NS(0, 0.9 * k, 1, 0.3 * k),
		Transparency = NS(0, 0.25, 1, 1), Color = ColorSequence.new(pale, c1), Brightness = 2 })
	Cards.splash(pos, dir, { n = (d.flame and 9) or (d.fin and 7) or 5, size = 1.9 * k, spread = d.flame and 0.5 or 0.62, life = (d.fin or d.flame) and 0.26 or 0.18, tex = d.ult and Cards.BLUE or Cards.GOLD })
	-- (2026-11-24: no rings) the flames bend back over the knuckles instead
	if d.fin or d.flame or d.heavy then require(script.Parent.XGFlameFX).petals(pos, dir, 1.2 * k, 0.28, d.ult or nil) end
	emit(p, (d.flame and 16) or (d.fin and 11) or 6, { Texture = "rbxassetid://82895092147127", Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(90), SpreadAngle = Vector2.new(34, 34),
		Speed = NumberRange.new(14 * k, 30 * k), Drag = 7, Lifetime = NumberRange.new(0.16, 0.32), Acceleration = Vector3.new(0, -14, 0), Size = NS(0, 0.34 * k, 1, 0), Squash = NS(0, 0.8, 1, 0),
		Color = ColorSequence.new(pale, c2), Brightness = 2.2 })
	task.delay(0.6, p.Destroy, p)
end
return M
