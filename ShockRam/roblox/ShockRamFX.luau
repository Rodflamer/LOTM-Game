-- Shock-Ram effects and sounds (client). Short violet arcs made of thin world-space pieces, a few sparks, a brief light.
local Debris, TS = game:GetService("Debris"), game:GetService("TweenService")
local M = {}
local VOLT = Color3.fromRGB(140, 78, 255)
local rng = Random.new()
-- role -> { id, start, volume, pitch spread } (measured clips from XGSound, levelled by their peak)
local BANK = {
	swing = { { 9120715547, 0.42 }, { 9114374973, 0.34 }, vol = 0.45, pitch = 1.1 },
	heavySwing = { { 132239386768492, 0.04 }, vol = 0.35, pitch = 0.85 },
	hit = { { 132504023010884, 0 }, { 79476956608476, 0 }, vol = 0.5, pitch = 0.95 },
	heavy = { { 82235785832022, 0 }, vol = 0.45, pitch = 0.9 },
	zap = { { 9119467870, 0.26 }, vol = 0.8, pitch = 1.25 },
	clunk = { { 9119074309, 0.11 }, vol = 0.3, pitch = 0.75 },
	coil = { { 9114369623, 0.17 }, vol = 0.5, pitch = 1 },
}
function M.sound(role, where, pitch)
	local b = BANK[role]
	local c = b[rng:NextInteger(1, #b)]
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.TimePosition = "rbxassetid://" .. c[1], b.vol, c[2]
	s.PlaybackSpeed = (pitch or b.pitch) * rng:NextNumber(0.95, 1.05)
	s.RollOffMaxDistance, s.RollOffMinDistance = 120, 8
	s.Parent = where
	s:Play()
	Debris:AddItem(s, 2)
end
local pool = {}
local function piece()
	local p = table.remove(pool)
	if not p then
		p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "SRArc", true, false, false, false, false
		p.Material, p.Color = Enum.Material.Neon, VOLT
	end
	p.Parent = workspace.Terrain
	return p
end
local function lay(p, a, b, w)
	p.Size = Vector3.new(w, w, math.max((b - a).Magnitude, 0.05))
	p.CFrame = CFrame.lookAt((a + b) / 2, b)
end
-- one jagged arc from a to b; a / b can be functions, so it stays on moving ram heads
function M.arc(a, b, o)
	o = o or {}
	local n, w, life, jag = o.n or 4, o.w or 0.07, o.life or 0.16, o.jag or 0.22
	local parts = {}
	for i = 1, n do
		parts[i] = piece()
	end
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < life do
			local p, q = if typeof(a) == "function" then a() else a, if typeof(b) == "function" then b() else b
			if not (p and q) then break end
			local prev, x = p, (os.clock() - t0) / life
			for i = 1, n do
				local nxt = if i == n then q else p:Lerp(q, i / n) + rng:NextUnitVector() * jag
				lay(parts[i], prev, nxt, w * (1 - 0.6 * x))
				parts[i].Transparency = 0.1 + 0.6 * x
				prev = nxt
			end
			task.wait(0.035)
		end
		for _, p in parts do
			p.Parent = nil
			table.insert(pool, p)
		end
	end)
end
local sparkHost
local function sparks(pos, dir, count)
	if not sparkHost then
		sparkHost = Instance.new("Part")
		sparkHost.Name, sparkHost.Anchored, sparkHost.CanCollide, sparkHost.CanQuery, sparkHost.CanTouch = "SRSparks", true, false, false, false
		sparkHost.Transparency, sparkHost.Size = 1, Vector3.new(0.4, 0.4, 0.1)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Orientation = "rbxassetid://8152038913", Enum.ParticleOrientation.VelocityParallel
		e.Color, e.LightEmission, e.Brightness = ColorSequence.new(Color3.fromRGB(190, 150, 255), VOLT), 0.8, 1.6
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.32), NumberSequenceKeypoint.new(1, 0.02) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
		e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(0.14, 0.26), NumberRange.new(14, 26), Vector2.new(48, 48)
		e.EmissionDirection, e.Acceleration, e.Drag = Enum.NormalId.Front, Vector3.new(0, -50, 0), 3
		e.Enabled, e.Rate = false, 0
		e.Parent = sparkHost
		sparkHost.Parent = workspace.Terrain
	end
	sparkHost.CFrame = CFrame.lookAt(pos, pos + dir)
	sparkHost.ParticleEmitter:Emit(count)
end
-- a punch landing: dir = the way the fist travels; power 0-1
function M.impact(pos, dir, heavy, coils)
	local at = Instance.new("Attachment")
	at.WorldPosition = pos
	at.Parent = workspace.Terrain
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = VOLT, heavy and 12 or 8, heavy and 2.2 or 1.2
	l.Parent = at
	TS:Create(l, TweenInfo.new(heavy and 0.22 or 0.12), { Brightness = 0 }):Play()
	M.sound(heavy and "heavy" or "hit", at)
	M.sound("zap", at, heavy and 0.95 or 1.3)
	Debris:AddItem(at, 2.2)
	sparks(pos, dir, heavy and 14 or 5)
	local right = dir:Cross(Vector3.yAxis)
	right = if right.Magnitude > 0.1 then right.Unit else Vector3.xAxis
	for i = 1, (heavy and 4 or 2) + (coils >= 4 and 1 or 0) do
		local a = rng:NextNumber(0, math.pi * 2)
		local side = right * math.cos(a) + Vector3.yAxis * math.sin(a)
		local len = heavy and rng:NextNumber(1.6, 2.6) or rng:NextNumber(0.9, 1.4)
		M.arc(pos, pos + side * len + dir * len * 0.5, { n = 4, w = heavy and 0.1 or 0.065, life = heavy and 0.24 or 0.14, jag = len * 0.16 })
	end
end
return M
