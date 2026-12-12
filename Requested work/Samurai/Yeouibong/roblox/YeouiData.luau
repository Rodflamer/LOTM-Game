-- YeouiData (ReplicatedStorage.Yeouibong.Data): every number of the Yeouibong in one place. Shared by server and client.
-- Size: L = length in studs, W = thickness multiplier. Speed, reach and damage follow from them.
local D = {}

D.REST = { L = 7, W = 1 } -- the size it is drawn out at
D.LIMIT = { L = { 0.6, 2000 }, W = { 0.1, 40 } } -- no real cap: 2000 is about the largest part Roblox draws
D.RATE = { L = 6, W = 1.4 } -- change per second at the start of a hold (L in studs/s, plus GROW x the length; W multiplied by RATE^dt)
D.GROW = 1.5 -- the longer it is, the faster it grows (so 7 to 2000 studs is a few seconds, and small sizes stay precise)
D.ACCEL = 3 -- a hold speeds up: x(0.4 + ACCEL * seconds^2), up to 3 s
D.BOOST = 3 -- hold Shift for x3
D.COMBAT = 2.5 -- seconds the fighting guard is kept after a move, then back to the idle
D.R = 0.15 -- radius at W = 1
D.CAP = 0.0326 -- height of each chipped end cap (mesh)
D.BACK = 3.6 -- the end behind the hands is never longer than this (a long staff would go into the ground)

-- attack speed: short and thin = fast, long and thick = slow
function D.speedOf(L, W)
	return math.clamp((D.REST.L / L) ^ 0.5 * (1 / W) ^ 0.35, 0.12, 2)
end
-- damage grows a little with weight, so a slow staff is still worth it
function D.damageOf(base, L, W)
	return base * (0.8 + 0.2 * W) * (1 + math.max(0, L - D.REST.L) / 40)
end
-- the staff is held at the point b (0 = back end, 1 = front end); the back part is clamped to D.BACK
function D.backOf(b, L) return math.min(b * L, D.BACK) end
function D.reachOf(mv, L)
	local b, ext = 1, 0
	for _, k in mv.keys do
		if k.b then b = math.min(b, k.b) end
		ext = math.max(ext, k.ext or 0)
	end
	if mv.useBack then return D.backOf(0.5, L) + 0.8 end
	return L + ext - D.backOf(b, L)
end
function D.thick(W) return D.R * W end

--[[ MOVES (studied 2026-11-26 from a Black Myth: Wukong style stick animation and a bo staff anim set; see Obsidian)
The STAFF is animated; both hands grab it (arm IK) and the body moves under it.
dur = seconds at speed 1 (divided by speed). hit = fraction of dur when the hit is checked.
shape: "arc" (sweep in front, half = half angle deg), "all" (all round), "line" (thrust), "slam" (strip in front, width).
Keys (t = 0..1 of dur), every field optional and carried over from the key before:
  hold = {right, up, forward} studs from the HumanoidRootPart (the HRP is ~3 studs above the ground, shoulders ~0.85 above it)
  yaw / pitch = where the staff's FRONT end points (deg; yaw 0 forward, + right; pitch + up; past 90 it goes over the top)
  b = where along the staff the hold point is (0 back end .. 1 front end), ext = studs it shoots out by
  R / L = where each hand grips, studs along the staff from the hold point (+ = towards the front end); false = hand off
  W / N = waist / neck {pitch (+ forward), yaw (+ right), roll}
  crouch = studs the hips drop (knees bend), stride = degrees the left leg steps forward (right back)
  root = {spin = whole body turn deg (+ right), flip = forward flip deg, up = studs, fwd = studs}
]]
D.GUARD = { hold = { 0.15, 0.05, 1.05 }, yaw = -22, pitch = -28, b = 0.5, ext = 0, R = -0.5, L = 0.45,
	W = { 6, 12, 0 }, N = { 0, -8, 0 }, crouch = 0.12, stride = 6, root = { spin = 0, flip = 0, up = 0, fwd = 0 } }

-- idle: the staff rests across the back of the shoulders, both wrists hooked over it (elbows forward: pf = 1)
D.IDLE = { hold = { 0, 1.22, -0.72 }, yaw = 90, pitch = 0, b = 0.5, ext = 0, R = 0.85, L = -0.85, pf = 1, laW = 0,
	W = { -3, 0, 0 }, N = { 3, 0, 0 }, crouch = 0, stride = 0, root = { spin = 0, flip = 0, up = 0, fwd = 0 } }
-- running: leaning hard into the wind, the free arm thrown back, the staff trailing behind in one hand (flutters in the wind)
D.RUN = { hold = { 0.75, -0.35, -0.75 }, yaw = 180, pitch = 22, b = 0.08, R = 0, L = false, LA = { -72, 0, -14 }, laW = 1, pf = 0,
	W = { 38, 0, 0 }, N = { -30, 0, 0 }, crouch = 0.15, stride = 0 }

D.MOVES = {
	-- 1: the front end rises from low right across to high left, hips leading
	M1a = { dur = 0.42, hit = 0.42, dmg = 7, shape = "arc", half = 80, next = "M1b",
		keys = {
			{ t = 0, hold = { 0.45, -0.25, 0.85 }, yaw = 45, pitch = -38, W = { 10, 30, 0 }, crouch = 0.4, stride = 10 },
			{ t = 0.38, hold = { 0.05, 0.25, 1.35 }, yaw = -10, pitch = 12, W = { 4, -6, 0 }, crouch = 0.3, stride = 14 },
			{ t = 0.55, hold = { -0.25, 0.6, 1.2 }, yaw = -70, pitch = 46, W = { 0, -36, 0 }, crouch = 0.25 },
			{ t = 0.72, hold = { -0.25, 0.6, 1.15 }, yaw = -66, pitch = 44, W = { 0, -33, 0 } },
			{ t = 1, hold = { -0.15, 0.5, 1.1 }, yaw = -60, pitch = 40, W = { 0, -28, 0 }, crouch = 0.25 },
		} },
	-- 2: figure eight - the BACK end comes over the top and down in front
	M1b = { dur = 0.42, hit = 0.45, dmg = 7, shape = "slam", width = 2.4, useBack = true, next = "M1c",
		keys = {
			{ t = 0, hold = { -0.15, 0.55, 1.1 }, yaw = -60, pitch = 40, W = { 0, -28, 0 }, crouch = 0.25 },
			{ t = 0.25, hold = { 0, 0.95, 0.75 }, yaw = -10, pitch = 95, W = { -8, -10, 0 }, crouch = 0.2 },
			{ t = 0.45, hold = { 0.1, 0.1, 1.3 }, yaw = 0, pitch = 142, W = { 18, 12, 0 }, crouch = 0.55, stride = 18 },
			{ t = 0.62, hold = { 0.1, 0.05, 1.3 }, yaw = 4, pitch = 148, W = { 20, 14, 0 }, crouch = 0.58 },
			{ t = 1, hold = { 0.2, 0.15, 1.1 }, yaw = 10, pitch = 160, W = { 10, 10, 0 }, crouch = 0.4 },
		} },
	-- 3: a full turn low to the ground, one hand at the end of the staff, sweeping all round
	M1c = { dur = 0.62, hit = 0.5, dmg = 9, shape = "all", next = "M1d",
		keys = {
			{ t = 0, hold = { 0.2, 0.15, 1.1 }, yaw = 10, pitch = 160, b = 0.5, R = -0.5, L = 0.45, crouch = 0.4 },
			{ t = 0.15, hold = { 1.05, -0.1, 0.35 }, yaw = 95, pitch = 8, b = 0.12, R = 0, L = false, W = { 10, 20, 0 }, crouch = 0.55, root = { spin = 20 } },
			{ t = 0.5, hold = { 1.15, -0.25, 0.3 }, yaw = 100, pitch = 4, W = { 14, 30, 0 }, crouch = 0.75, root = { spin = 200 } },
			{ t = 0.82, hold = { 1.1, -0.15, 0.3 }, yaw = 100, pitch = 6, W = { 10, 24, 0 }, crouch = 0.6, root = { spin = 360 } },
			{ t = 1, hold = { 0.2, 0.0, 1.1 }, yaw = 20, pitch = -10, b = 0.5, R = -0.5, L = 0.45, W = { 6, 10, 0 }, crouch = 0.3, root = { spin = 360 } },
		} },
	-- 4: vault - plant it in front, flip over it, bring it down overhead; launches the target
	M1d = { dur = 0.95, hit = 0.68, dmg = 12, shape = "slam", width = 3, heavy = true, launch = true, rest = 0.3,
		keys = {
			{ t = 0, hold = { 0.2, 0.0, 1.1 }, yaw = 20, pitch = -10, b = 0.5, R = -0.5, L = 0.45, crouch = 0.3, root = { spin = 0 } },
			{ t = 0.14, hold = { 0, 1.1, 1.3 }, yaw = 0, pitch = -82, b = 0.72, R = -0.3, L = 0.3, W = { 10, 0, 0 }, crouch = 0.65, root = { spin = 0 } },
			{ t = 0.34, hold = { 0, 1.2, 0.9 }, yaw = 0, pitch = -60, crouch = 0, root = { up = 3.2, flip = 170, fwd = 1 } },
			{ t = 0.52, hold = { 0, 1.5, 0.2 }, yaw = 0, pitch = 120, b = 0.12, R = 0, L = 0.4, W = { -14, 0, 0 }, root = { up = 2.6, flip = 360, fwd = 1.8 } },
			{ t = 0.68, hold = { 0, 0.1, 1.45 }, yaw = 0, pitch = -14, W = { 28, 0, 0 }, N = { 10, 0, 0 }, crouch = 0.8, stride = 20, root = { up = 0, flip = 360, fwd = 1.4 } },
			{ t = 0.82, hold = { 0, 0.05, 1.45 }, yaw = 0, pitch = -16, W = { 30, 0, 0 }, crouch = 0.85, root = { up = 0, flip = 360, fwd = 1.4 } },
			{ t = 1, hold = { 0.15, 0.05, 1.05 }, yaw = -22, pitch = -28, b = 0.5, R = -0.5, L = 0.45, W = { 6, 12, 0 }, N = { 0, -8, 0 }, crouch = 0.12, stride = 6, root = { up = 0, flip = 360, fwd = 0 } },
		} },
	-- M2: the staff whirls like a wheel at your side, then a deep lunge drives it out twelve studs and back
	M2 = { dur = 1.25, hit = 0.52, dmg = 18, shape = "line", heavy = true, cd = 2.5,
		keys = {
			{ t = 0, hold = { 1.0, 0.45, 0.6 }, yaw = 0, pitch = 0, b = 0.5, R = 0, L = false, W = { 0, 15, 0 }, crouch = 0.2 },
			{ t = 0.36, hold = { 1.0, 0.45, 0.6 }, yaw = 0, pitch = -720, W = { 0, 20, 0 }, crouch = 0.3 },
			{ t = 0.44, hold = { 0.45, 0.2, 0.2 }, yaw = 0, pitch = -720, b = 0.08, R = 0, L = 0.45, W = { 0, 32, 0 }, crouch = 0.5, stride = 6 },
			{ t = 0.52, hold = { 0.1, 0.0, 1.7 }, yaw = 0, pitch = -720, ext = 12, W = { 16, -14, 0 }, crouch = 0.85, stride = 36, root = { fwd = 0.9 } },
			{ t = 0.74, hold = { 0.1, 0.0, 1.7 }, yaw = 0, pitch = -720, ext = 12, W = { 16, -14, 0 }, crouch = 0.85, stride = 36, root = { fwd = 0.9 } },
			{ t = 0.86, hold = { 0.2, 0.05, 1.3 }, yaw = 0, pitch = -722, ext = 0, crouch = 0.5, stride = 20, root = { fwd = 0.3 } },
			{ t = 1, hold = { 0.15, 0.05, 1.05 }, yaw = -22, pitch = -748, b = 0.5, R = -0.5, L = 0.45, W = { 6, 12, 0 }, crouch = 0.12, stride = 6, root = { fwd = 0 } },
		} },
}
D.FIRST = "M1a"
D.CHAIN = 0.7 -- seconds after a move to press again and keep the string going
D.BUFFER = 0.25 -- a press this close to the end of a move runs when it ends

D.KEYS = { -- hold to change the staff
	{ key = Enum.KeyCode.Z, pad = Enum.KeyCode.DPadDown, what = "L", dir = -1, name = "Shrink" },
	{ key = Enum.KeyCode.X, pad = Enum.KeyCode.DPadUp, what = "L", dir = 1, name = "Extend" },
	{ key = Enum.KeyCode.C, pad = Enum.KeyCode.DPadRight, what = "W", dir = 1, name = "Thicken" },
	{ key = Enum.KeyCode.V, pad = Enum.KeyCode.DPadLeft, what = "W", dir = -1, name = "Thin" },
	{ key = Enum.KeyCode.R, pad = Enum.KeyCode.ButtonY, what = "reset", dir = 0, name = "Reset" },
}

D.SOUNDS = {
	swing = { id = "rbxassetid://9113610389", vol = 0.7 },
	heavy = { id = "rbxassetid://128243710043038", vol = 0.8 },
	hit = { id = "rbxassetid://9118617342", vol = 0.9 },
	grind = { id = "rbxassetid://9118654761", vol = 0.45 },
}
return D
