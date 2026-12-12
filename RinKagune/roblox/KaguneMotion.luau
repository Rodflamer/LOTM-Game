-- Rin Kagune: sockets, poses, clips and body poses. Data + math only.
-- A tendril pose is either a list of DIRECTIONS (v) or a list of POINTS (P). Points are turned into directions by arc length;
-- if the path is longer than the tendril, the tendril stretches to fit. Right side authored, left mirrored, unless a pose names
-- UR / UL / LR / LL itself. Character space: x = right, fwd, up, measured from the lower back.
local M = {}
-- one row per stage (the key = the tool's name). Later stages: add a row and a template next to Stage1.
M.STAGES = {
	RinKagune1 = { template = "Stage1", walk = 11, speed = 44, blockSpeed = 9 },
}
-- the start of a run: gather, push (s), then a dash that eases into the run speed
M.DASH = { push = 0.16, speed = 88, time = 0.4 }
-- the tendrils' steps. Walking: the lower pair. Running: all four, like a spider: the diagonal pairs (upper left + lower right, upper right + lower left) take turns and carry the body. ahead / behind = where a tip lands and leaves (studs), wide = to the side, lift = height of the swing, duty = share of the cycle on the ground
M.STEP = { walk = { ahead = 1.9, behind = 2, wide = 2.5, lift = 1.1, duty = 0.6 }, run = { ahead = 0.6, behind = 7.4, wide = 3.1, lift = 2.1, duty = 0.54 }, runUpper = { ahead = 6.6, behind = 1.4, wide = 3.4, lift = 2.6, duty = 0.54 } }
M.BLOCK = { take = 0, front = -0.15, push = 12 } -- take: share of blocked damage that still hurts; front: how far round the shield covers (dot product)
-- the equip cutscene. CUTSCENE = "always", "first" (first equip of each life) or "never". The owner is rooted until INTRO.
M.CUTSCENE = "first"
M.INTRO = 15
M.T = { knees = 1.95, red = 4.65, stir = { 4.85, 5.3, 5.75 }, rip = 6.2, rise = 7.3, clear = 8.5, up = 9.4, pocket = 10, out = 10.35, wear = 11.75, let = 12.2, crack = { 13.25, 13.95 } }
-- the mask: its size on a 1.2 head, its place on the head
M.MASK = { size = Vector3.new(1.3196, 1.13, 1.3981), at = Vector3.new(0, -0.08, -0.023) }
function M.maskOn(head)
	local s = head.Size / 1.2
	return M.MASK.size * s, CFrame.new(M.MASK.at * s) * CFrame.Angles(0, math.pi, 0)
end
-- what the strikes do: t = when they land (s), box = size, at = centre ahead of you (and height)
M.HITS = {
	A1 = { t = 0.27, dmg = 7, box = Vector3.new(4, 5, 10), at = Vector3.new(0, 0.5, -6) },
	A2 = { t = 0.28, dmg = 7, box = Vector3.new(13, 5, 9), at = Vector3.new(0, 0, -4) },
	A3 = { t = 0.32, dmg = 9, box = Vector3.new(12, 6, 9), at = Vector3.new(0, 0.5, -4.5) },
	A4 = { t = 0.6, dmg = 15, box = Vector3.new(9, 8, 8), at = Vector3.new(0, 0, -6), heavy = true },
	AirSlam = { t = 0.38, dmg = 13, box = Vector3.new(10, 12, 10), at = Vector3.new(0, -2, -5), heavy = true },
}
M.ACTS = { A1 = true, A2 = true, A3 = true, A4 = true, AirSlam = true }

local function v(x, fwd, up) return Vector3.new(x, up, -fwd).Unit end
local function p(x, fwd, up) return Vector3.new(x, up, -fwd) end
local function P(t) t.points = true return t end
-- the shield's spiral: from angle th (degrees, seen by the wearer) inwards, 250 degrees round
local function disc(t, th)
	for k = 0, 10 do
		local f = k / 10
		local r, a = 2 - 1.75 * f ^ 0.9, math.rad(th + 250 * f)
		table.insert(t, p(r * math.cos(a), 1.95 + 0.75 * f, 0.7 + r * math.sin(a)))
	end
	return P(t)
end
M.BONES = 16
M.SOCKET = { UR = Vector3.new(0.36, 0.26, -0.02), UL = Vector3.new(-0.36, 0.26, -0.02), LR = Vector3.new(0.42, -0.36, -0.02), LL = Vector3.new(-0.42, -0.36, -0.02) }
M.ROOT = Vector3.new(0.0009, -0.0403, 0.1) -- root mesh centre from the middle of the lower back
M.UP = 0.26 -- the lower back above the middle of the LowerTorso
function M.smooth(a, b, x)
	x = math.clamp((x - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
local function spline(k, i, t)
	local a, b, c, d = k[math.max(i - 1, 1)], k[i], k[i + 1], k[math.min(i + 2, #k)]
	return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t)
end
-- directions per bone + stretch for one arm ("UR", ...) of length len
function M.resolve(pose, arm, len)
	local keys = pose[arm]
	local mirror = 1
	if not keys then
		keys = pose[arm:sub(1, 1)]
		if not keys then return nil end
		mirror = if arm:sub(2, 2) == "R" then 1 else -1
	end
	local out, stretch = {}, 1
	if keys.points then
		local s0 = M.SOCKET[arm]
		local poly = { Vector3.new(s0.X * mirror, s0.Y, s0.Z) }
		for _, q in keys do if typeof(q) == "Vector3" then table.insert(poly, q) end end
		local pts, acc = {}, { 0 }
		local n = 96
		for k = 0, n do
			local x = k / n * (#poly - 1)
			local i = math.min(math.floor(x), #poly - 2)
			pts[k + 1] = spline(poly, i + 1, x - i)
			if k > 0 then acc[k + 1] = acc[k] + (pts[k + 1] - pts[k]).Magnitude end
		end
		local total = acc[n + 1]
		local function at(l)
			for k = 1, n do
				if acc[k + 1] >= l then return pts[k]:Lerp(pts[k + 1], (l - acc[k]) / math.max(acc[k + 1] - acc[k], 1e-5)) end
			end
			return pts[n + 1]
		end
		for i = 1, M.BONES do
			out[i] = (at(total * i / M.BONES) - at(total * (i - 1) / M.BONES)).Unit
		end
		stretch = math.clamp(total / len, 0.8, 2.3)
	else
		for i = 1, M.BONES do
			local x = (i - 0.5) / M.BONES * (#keys - 1)
			local k = math.min(math.floor(x), #keys - 2)
			out[i] = spline(keys, k + 1, x - k).Unit
		end
	end
	for i = 1, M.BONES do out[i] = Vector3.new(out[i].X * mirror, out[i].Y, out[i].Z) end
	return out, stretch
end

M.POSE = {
	Rest = { U = { v(0.45, -0.85, 0.35), v(0.75, -0.35, 0.75), v(0.75, 0, 1), v(0.55, 0.80, 0.80), v(0.25, 1, -0.10), v(0.15, 0.60, -0.90) },
		L = { v(0.60, -0.80, -0.10), v(0.95, -0.35, 0.10), v(1, 0.10, -0.25), v(0.75, 0.45, -0.75), v(0.35, 0.75, -0.55), v(0, 1, 0.10) } },
	-- swept back, still fanned out so the four stay apart
	Run = { U = { v(0.45, -0.85, 0.40), v(0.50, -0.80, 0.50), v(0.38, -0.95, 0.38), v(0.26, -1, 0.22), v(0.18, -1, 0.10), v(0.14, -1, 0.05) },
		L = { v(0.60, -0.80, -0.05), v(0.60, -0.85, 0), v(0.45, -0.95, 0.04), v(0.32, -1, 0.02), v(0.24, -1, 0), v(0.20, -1, 0) } },
	Coil = { U = { v(0.5, -0.85, 0.2), v(0.75, -0.55, 0.4), v(0.35, -0.45, 1), v(-0.65, -0.35, 0.85), v(-0.85, -0.4, -0.4), v(0.3, -0.75, -0.75) },
		L = { v(0.6, -0.8, -0.1), v(0.8, -0.6, -0.3), v(0.25, -0.65, -0.9), v(-0.8, -0.5, -0.3), v(-0.4, -0.7, 0.75), v(0.7, -0.5, 0.4) } },
	Rear = { U = { v(0.35, -0.85, 0.6), v(0.4, -0.5, 1), v(0.2, -0.2, 1), v(0, 0.1, 1), v(0, 0.3, 1), v(0, 0.5, 0.8) },
		L = { v(0.6, -0.8, 0.1), v(0.8, -0.4, 0.6), v(0.4, -0.1, 1), v(0.1, 0.2, 1), v(0, 0.4, 0.9), v(0, 0.6, 0.7) } },
	Slam = { U = { v(0.4, -0.8, 0.5), v(0.5, -0.1, 1), v(0.1, 0.8, 0.7), v(0, 1, -0.2), v(0, 0.7, -1), v(0, 0.3, -1) },
		L = { v(0.6, -0.8, 0), v(0.9, 0.1, 0.2), v(0.5, 1, 0.1), v(0.1, 1, -0.3), v(0, 0.8, -0.8), v(0, 0.5, -1) } },
	-- bursting out: four straight spokes
	Burst = { U = { v(0.6, -1, 0.5), v(0.75, -0.9, 0.9), v(0.8, -0.7, 1), v(0.8, -0.5, 1), v(0.8, -0.2, 0.9) },
		L = { v(0.7, -1, -0.2), v(1, -0.7, -0.1), v(1, -0.5, 0.1), v(1, -0.2, 0.25), v(1, 0.1, 0.3) } },
	-- looming: reared high, tips hanging over the target
	Arch = { U = P { p(0.8, -0.9, 0.9), p(1.6, -1.6, 2), p(2, -1.4, 3.4), p(1.7, -0.3, 4.4), p(1.2, 0.9, 4.3) },
		L = P { p(1, -0.7, -0.1), p(2.1, -1, 0.5), p(3, -0.6, 1.4), p(3.2, 0.4, 1.9), p(2.8, 1.3, 1.7) } },
	-- lower pair planted behind, taking the weight
	Plant = { L = P { p(1, -0.6, -0.2), p(2, -0.9, 0.3), p(3, -1.2, -0.6), p(3.5, -1.5, -1.9) } },
	Thrust = { U = P { p(0.8, -0.6, 0.9), p(1.3, 0.2, 1.6), p(1.1, 2, 1.5), p(0.7, 4, 1.2), p(0.4, 6.2, 1), p(0.2, 8.4, 0.9) },
		L = P { p(1, -0.4, -0.3), p(1.6, 0.6, 0), p(1.2, 2.4, 0.4), p(0.8, 4.4, 0.7), p(0.4, 6.6, 0.9) } },
	-- a wide cut across the front: cocked out to the side and back, through the middle, past the far side
	Sweep0 = { U = P { p(1, -0.6, 0.6), p(2.2, -0.8, 1.1), p(4, -1.2, 1.4), p(6, -1.8, 1.2) }, L = P { p(1, -0.6, -0.2), p(2, -0.8, 0), p(3.4, -1.3, 0.2), p(4.8, -1.8, 0.2) } },
	Sweep1 = { U = P { p(1.3, 0, 1), p(1.9, 1.6, 1.1), p(1.4, 4, 0.9), p(0.2, 6.6, 0.7) }, L = P { p(1.5, 0, -0.2), p(1.9, 1.5, 0), p(1.3, 3.4, 0.1), p(0.2, 5.2, 0.2) } },
	Sweep2 = { U = P { p(1.3, 0.1, 1), p(1.5, 1.7, 1), p(-0.2, 3.3, 0.7), p(-2.8, 4.1, 0.5), p(-5, 3.6, 0.4) }, L = P { p(1.6, 0.1, -0.2), p(1.7, 1.6, 0), p(0, 2.8, 0), p(-2.2, 3.2, 0.1), p(-4, 2.6, 0.1) } },
	-- F: the shield. Each tendril comes round its own side and spirals in from the rim; the four interlock into one domed disc
	Shield = {
		UR = disc({ p(1.2, -0.5, 0.9), p(2, 0.2, 1.3), p(2.15, 1.2, 1.3) }, 30),
		LR = disc({ p(1.2, -0.5, -0.6), p(1.7, 0.2, -1.2), p(1.5, 1.3, -1.45) }, -60),
		UL = disc({ p(-1, -0.6, 1.2), p(-1.3, 0, 2.2), p(-1, 1.15, 2.6) }, 120),
		LL = disc({ p(-1.2, -0.5, -0.1), p(-2.05, 0.2, 0.1), p(-2.2, 1.2, 0) }, 210),
	},
	-- a tight coil behind the shoulder, the straight spear it unrolls into, and the hook it ends in
	Cock = { U = P { p(0.7, -0.7, 0.9), p(1.2, -1.5, 1.6), p(1.6, -1.2, 2.6), p(1.4, 0, 2.8), p(1, 0.7, 2.3), p(0.8, 0.3, 1.8) }, L = P { p(1, -0.6, -0.2), p(1.9, -0.9, 0.1), p(2.2, -0.3, 0.7), p(1.7, 0.4, 0.7), p(1.4, 0.1, 0.2) } },
	Lance = { U = P { p(0.8, -0.4, 1.3), p(1, 1, 1.6), p(0.7, 3.5, 1.2), p(0.4, 6, 0.9), p(0.15, 9, 0.8) } },
	Hook = { U = P { p(0.8, -0.4, 1.3), p(1.1, 1, 1.7), p(0.8, 3.2, 1.8), p(0.4, 5.4, 1.4), p(0.1, 6.6, 0.2), p(0, 6, -1) } },
	-- low cut at the shins
	Low0 = { L = P { p(1, -0.6, -0.4), p(2, -0.8, -0.6), p(3.6, -1.4, -0.8), p(5, -2, -0.8) } },
	Low1 = { L = P { p(1.6, 0, -0.6), p(2, 1.6, -0.9), p(1.4, 3.8, -1.1), p(0, 5.8, -1.1) } },
	Low2 = { L = P { p(1.6, 0.1, -0.6), p(1.6, 1.7, -0.9), p(-0.4, 3.2, -1.1), p(-2.8, 3.6, -1.1), p(-4.8, 2.6, -1) } },
	-- the lower pair as stilts, the upper pair stabbing down from above
	Stilts = { L = P { p(1.2, -0.5, -0.3), p(2, -0.2, -0.9), p(2.3, 0.1, -2), p(2.2, 0.4, -3.4) } },
	Stab = { U = P { p(0.7, -0.6, 1.4), p(1.2, 0, 2.8), p(1.1, 2, 3.5), p(0.7, 4.2, 2.5), p(0.5, 5.6, 0), p(0.4, 6.3, -2.6) } },
	-- the rise: the uppers sag open and curl up again, rearing in an S, then a hooked crown that loosens; the lowers feel for the floor, plant and push
	Droop = { U = { v(0.55, -0.9, 0.45), v(0.95, -0.55, 0.2), v(1, -0.1, -0.35), v(0.85, 0.35, -0.7), v(0.35, 0.8, -0.45), v(-0.2, 0.75, 0.3) } },
	Reach = { L = { v(0.75, -0.7, 0.15), v(1, -0.2, 0.45), v(0.95, 0.35, -0.1), v(0.5, 0.55, -0.8), v(0.1, 0.2, -1), v(-0.35, -0.2, -0.8) } },
	Swell = { U = P { p(0.9, -0.9, 0.6), p(1.9, -1.6, 1.1), p(2.8, -1, 2.2), p(2.3, 0.1, 3.2), p(1.3, 0.2, 3.9), p(0.9, -0.5, 4.4) } },
	Crown = { U = P { p(0.8, -1, 0.9), p(1.5, -1.9, 2), p(2.4, -1.7, 3.4), p(2.2, -0.5, 4.6), p(1.4, 0.6, 4.8), p(0.9, 0.9, 4), p(1.2, 0.5, 3.4) } },
	Crown2 = { U = P { p(0.8, -0.9, 0.8), p(1.8, -1.6, 1.5), p(2.9, -1.1, 2.6), p(2.8, 0.1, 3.4), p(1.9, 0.9, 3.1), p(1.3, 0.8, 2.3) } },
	Push = { L = P { p(1.15, -0.5, -0.2), p(2.2, -0.5, -0.7), p(2.5, 0.1, -2), p(2, 0.6, -3.9) } },
	Ease = { L = P { p(1, -0.7, -0.2), p(2.2, -0.9, 0.2), p(3.1, -0.3, 0.5), p(3.3, 0.6, 0.1), p(2.8, 1.2, -0.5) } },
	-- the start of a run: all four brace behind, then shove the body forward at full length
	Brace = { U = P { p(1, -0.9, 1), p(2, -2, 1.6), p(2.5, -2.9, 0), p(2, -2.8, -2.2) }, L = P { p(1.2, -0.6, -0.2), p(2.2, -1.2, 0.5), p(2.6, -1.9, -0.7), p(2.4, -2, -2.2) } },
	Shove = { U = P { p(0.9, -1, 0.5), p(1.4, -3, 0), p(1.5, -5.6, -0.9), p(1.4, -8.4, -1.8) }, L = P { p(1.1, -1, -0.4), p(1.6, -2.6, -1), p(1.7, -4.6, -1.5), p(1.6, -7, -1.9) } },
	-- pushing off the ground
	Kick = { U = { v(0.4, -0.9, 0.4), v(0.4, -1, 0.2), v(0.3, -1, 0.1), v(0.2, -1, 0.1), v(0.2, -1, 0) }, L = P { p(1, -0.6, -0.6), p(1.6, -1.4, -1.5), p(1.8, -2.6, -2.2), p(1.7, -4.4, -2.3) } },
	-- forcing its way out
	Emerge = { U = { v(0.35, -1, 0.5), v(0.5, -0.9, 0.8), v(0.3, -0.8, 1), v(0.1, -0.6, 1), v(0.5, -0.3, 1) }, L = { v(0.5, -1, -0.1), v(0.8, -0.8, 0), v(1, -0.5, 0.3), v(0.8, -0.2, 0.6), v(0.4, -0.3, 0.8) } },
	-- letting go: thrown open to the sides
	Open = { U = P { p(1, -0.5, 0.8), p(2, 0.2, 1.4), p(3.6, 1.2, 1.6), p(5.2, 1.4, 1.2), p(6.4, 0.6, 0.8) }, L = P { p(1.1, -0.4, -0.3), p(2, 0.4, -0.2), p(3.4, 1, 0.1), p(4.6, 0.6, 0.2) } },
	-- landing and jumping: the lowers hit the ground, the uppers fly up
	Land = { U = { v(0.5, -0.8, 0.6), v(0.7, -0.4, 1), v(0.6, 0, 1.2), v(0.5, 0.2, 1), v(0.5, 0.5, 0.4) }, L = P { p(1.2, -0.5, -0.7), p(2.4, -0.2, -1.2), p(3.4, 0.6, -1.9), p(4.2, 1.2, -2.2) } },
	Leap = { U = { v(0.5, -0.8, 0.1), v(0.5, -0.8, -0.4), v(0.4, -0.5, -1), v(0.3, -0.3, -1), v(0.3, -0.4, -1) }, L = { v(0.6, -0.8, -0.4), v(0.6, -0.5, -0.8), v(0.4, -0.2, -1), v(0.3, -0.1, -1), v(0.3, 0, -1) } },
}
-- clip keys: { time, pose, stiffness, ease }. pose = name, nil (the normal movement) or { UR = name, ... } (arms left out = normal).
-- lag: the tip plays this many seconds after the base (the bend runs out along the tendril). hold: stay on the last key until told otherwise.
-- ease "w" = the strike unrolls: a bend runs from base to tip, what it has passed is straight and stiff, what is ahead still hangs back.
-- delay: seconds an arm starts late. late = { at, lag, per arm }: from that time on the clip gets this lag and these delays (eased in).
M.CLIPS = {
	Release = { lag = 0.06, { 0, nil, 1 }, { 0.16, "Burst", 2 }, { 0.34, "Burst", 6, "o" }, { 0.62, "Arch", 2.5 }, { 1.25, nil, 1 } },
	A1 = { lag = 0.02, { 0, nil, 1 }, { 0.12, { UR = "Cock", UL = "Arch" }, 4, "o" }, { 0.28, { UR = "Lance", UL = "Arch" }, 9, "w" }, { 0.4, { UR = "Lance", UL = "Arch" }, 8 }, { 0.6, { UR = "Hook" }, 3 }, { 0.95, nil, 1.1 } },
	A2 = { lag = 0.08, delay = { UL = 0.1 }, { 0, nil, 1 }, { 0.13, { LL = "Low0", UL = "Sweep0", UR = "Arch" }, 4, "o" }, { 0.24, { LL = "Low1", UL = "Sweep1", UR = "Arch" }, 9, "n" }, { 0.33, { LL = "Low2", UL = "Sweep2", UR = "Arch" }, 8, "l" }, { 0.48, { LL = "Low2", UL = "Sweep2" }, 2.5 }, { 0.95, nil, 1.1 } },
	A3 = { lag = 0.08, delay = { UL = 0.03 }, { 0, nil, 1 }, { 0.16, { U = "Sweep0", L = "Plant" }, 4, "o" }, { 0.27, { U = "Sweep1", L = "Plant" }, 9, "n" }, { 0.36, { U = "Sweep2", L = "Plant" }, 8, "l" }, { 0.52, { U = "Sweep2", L = "Plant" }, 2.5 }, { 1, nil, 1.1 } },
	A4 = { lag = 0.03, delay = { UL = 0.07 }, { 0, nil, 1 }, { 0.2, { U = "Arch", L = "Stilts" }, 6, "o" }, { 0.42, { U = "Arch", L = "Stilts" }, 5 }, { 0.6, { U = "Stab", L = "Stilts" }, 10, "w" }, { 0.86, { U = "Stab", L = "Stilts" }, 8 }, { 1.35, nil, 1.1 } },
	AirSlam = { lag = 0.08, { 0, nil, 1 }, { 0.24, "Rear", 3, "o" }, { 0.36, "Slam", 8, "n" }, { 0.6, "Slam", 5 }, { 1.05, nil, 1.2 } },
	-- the block: they lash once across the front (knocking the attack aside), then lock together, and only slowly come to rest
	Shield = { lag = 0.05, hold = true, delay = { UL = 0.02, LR = 0.03, LL = 0.05 }, { 0, nil, 1 }, { 0.05, "Open", 6, "o" }, { 0.13, { U = "Sweep1", L = "Sweep1" }, 10, "n" }, { 0.26, "Shield", 10, "o" }, { 0.5, "Shield", 6 }, { 1.5, "Shield", 3.5 } },
	Unfold = { lag = 0.1, { 0, "Shield", 4 }, { 0.16, { U = "Sweep2", L = "Open" }, 5, "o" }, { 0.34, "Open", 3 }, { 1.2, nil, 1 } },
	Fidget = { lag = 0.1, { 0, nil, 1 }, { 0.6, { UR = "Coil", LL = "Coil" }, 1.6 }, { 1.2, { UR = "Coil", LL = "Coil" }, 1.6 }, { 2, nil, 1 } },
	Fidget2 = { lag = 0.1, { 0, nil, 1 }, { 0.5, { U = "Coil", L = "Coil" }, 2 }, { 1.7, { U = "Coil", L = "Coil" }, 2 }, { 1.84, { U = "Open" }, 6, "o" }, { 2.6, nil, 1 } },
	Leap = { lag = 0.05, { 0, "Leap", 5 }, { 0.1, "Leap", 5 }, { 0.5, nil, 1 } },
	Push = { lag = 0.03, { 0, nil, 1 }, { 0.07, "Kick", 7, "o" }, { 0.2, "Kick", 6 }, { 0.5, nil, 1 } },
	Launch = { lag = 0.015, { 0, nil, 1 }, { 0.1, "Brace", 8, "o" }, { 0.16, "Brace", 10 }, { 0.24, "Shove", 13, "o" }, { 0.31, "Shove", 6 }, { 0.56, nil, 1.6 } },
	Land = { lag = 0.03, { 0, "Land", 6 }, { 0.2, "Land", 5 }, { 0.7, nil, 1.2 } },
	Intro = { lag = 0, late = { at = 6.7, lag = 0.42, UR = 0, UL = 0.16, LR = 0.02, LL = 0.14 }, { 0, "Emerge", 2.5 }, { 6.2, "Emerge", 2.5 }, { 6.36, "Burst", 8, "w" }, { 6.7, "Burst", 2 }, { 7.35, { U = "Droop", L = "Reach" }, 0.9 }, { 7.8, { U = "Swell", L = "Stilts" }, 1.5 }, { 8.4, { U = "Crown", L = "Push" }, 1.6 }, { 9, { U = "Crown2", L = "Ease" }, 1.1 }, { 9.8, nil, 0.9 }, { 15, nil, 1 } },
}
M.PLANTED = { Brace = true, Stilts = true, Push = true, Plant = true, Kick = true } -- poses whose tips stand on the ground: they bow in the middle instead of waving
M.EASE = { s = function(x) return x * x * (3 - 2 * x) end, o = function(x) return 1 - (1 - x) ^ 2.2 end, n = function(x) return x ^ 1.7 end, l = function(x) return x end }
local ALIAS = { UR = "U", UL = "U", LR = "L", LL = "L" }
local function which(pose, arm)
	if type(pose) ~= "table" then return pose end
	return pose[arm] or pose[ALIAS[arm]]
end
-- at time t for one arm: pose A, pose B, how far from A to B, stiffness (nil once the clip is over)
function M.clip(name, t, arm, s)
	local c = M.CLIPS[name]
	if not c then return nil end
	local l = c.late
	if l and t > l.at then t -= M.smooth(l.at, l.at + 0.7, t) * (l.lag * s + l[arm]) end
	t = math.max(t - (c.lag or 0) * s - (c.delay and c.delay[arm] or 0), 0)
	local n = #c
	if t >= c[n][1] then
		if c.hold then return which(c[n][2], arm), which(c[n][2], arm), 1, c[n][3] end
		return nil
	end
	for i = 2, n do
		if t < c[i][1] then
			local a, b = c[i - 1], c[i]
			local x, st = (t - a[1]) / (b[1] - a[1]), b[3]
			if b[4] == "w" then
				local front = x * x * (3 - 2 * x) * 1.4 -- bell-shaped speed
				st *= 0.55 + 1.2 * math.exp(-((front - 0.15 - s) / 0.2) ^ 2) -- the stiffening runs just ahead of the bend
				x = M.smooth(0, 1, (front - s) / 0.4)
			else
				x = M.EASE[b[4] or "s"](x)
			end
			return which(a[2], arm), which(b[2], arm), x, st
		end
	end
	return nil
end

-- the body. Degrees. w = waist (p pitch, y yaw, r roll), n = neck, R / L = arms (p forward, y inward, r outward, t twist, e elbow), st = knees bent
-- cr = how much of the crouch stays during the clip (knees and hunch)
local Z = { cr = 1, k = 0, up = 0, hang = 0, wp = 0, wy = 0, wr = 0, np = 0, ny = 0, nr = 0, st = 0, full = 0, dip = 0, Rp = 4, Ry = 0, Rr = 4, Rt = 0, Re = 10, Lp = 4, Ly = 0, Lr = 4, Lt = 0, Le = 10 }
local function K(t, ease, o)
	local k = table.clone(Z)
	for a, b in o or {} do k[a] = b end
	k.t, k.ease = t, ease
	return k
end
-- idle: a crouch. Hunched over bent knees, looking up from under the brow with the head on one side, arms hanging dead in front
M.IDLE = K(0, "s", { wp = -36, wy = 5, wr = -3, np = 38, nr = 18, ny = -6, Rp = 52, Rr = 10, Re = 12, Lp = 30, Ly = 10, Lr = 8, Le = 46 })
-- run: carried by the four tendrils, the body level and quiet, arms and legs trailing
M.RUNARMS = K(0, "s", { wp = -30, np = 54, Rp = -22, Rr = 12, Re = 14, Lp = -28, Lr = 14, Le = 10 })
-- walk: slow and quiet, shoulders slumped, head low and on one side with the eyes up, the arms only hang
M.WALK = K(0, "s", { wp = -15, wy = 2, np = 6, nr = 13, ny = -4, Rp = 14, Rr = 4, Re = 8, Lp = 12, Lr = 3, Le = 14 })
-- the crouch and the run (shares of the leg's length). drop = hips down, cycle = studs per two steps, duty = share of it a foot is on the ground
M.LOW = { drop = 0.37, runDrop = 0.2, walkDrop = 0.1, runUp = 0.5, runLegs = { hip = -16, knee = -62, ankle = -34 }, pelvis = -14, runPelvis = -38, walkPelvis = -5, feet = { Left = 0.30, Right = -0.22 }, wide = 0.28, kneesOut = 18, cycle = { 6.4, 15 }, duty = { 0.6, 0.36 }, reach = 0.85, lift = { 0.14, 0.62 }, limp = 0.82, bounce = 0.09 }
-- the twitching (amount standing, walking or running, and during clips)
M.TWITCH = { idle = 1, run = 0.18, clip = 0.35 }
M.BODY = {
	Release = { K(0), K(0.14, "o", { wp = -34, np = -22, Rp = 34, Ry = 26, Re = 96, Lp = 34, Ly = 26, Le = 96, st = 0.8 }), K(0.3, "n", { wp = 14, np = 20, Rp = -26, Rr = 46, Re = 26, Lp = -26, Lr = 46, Le = 26, st = 0.35 }), K(0.6, "s", { wp = 9, np = 14, Rp = -18, Rr = 34, Re = 26, Lp = -18, Lr = 34, Le = 26, st = 0.25 }), K(1.25, "s", { wp = -4, np = -7 }) },
	-- the strikes: the body hardly joins in. A tilt of the head, a look over the shoulder, a hand that opens
	A1 = { K(0, "s", { np = -9 }), K(0.12, "o", { wy = -9, wp = -2, ny = 8, np = -8, nr = 9, Rp = 2, Re = 16, Lp = 2, Le = 8, st = 0.15 }), K(0.28, "n", { wy = 11, wp = -6, ny = -9, np = -3, nr = 2, Rp = 30, Rr = 6, Re = 26, Lp = -6, Lr = 6, Le = 10, st = 0.3 }), K(0.5, "s", { wy = 9, wp = -5, ny = -8, np = -4, nr = 3, Rp = 24, Rr = 5, Re = 22, Lp = -4, Lr = 5, Le = 10, st = 0.25 }), K(0.95, "s", { np = -9, nr = 4 }) },
	A2 = { K(0, "s", { np = -9 }), K(0.13, "o", { wy = 16, ny = -12, np = -8, Lp = -8, Lr = 14, Le = 12, st = 0.2 }), K(0.33, "n", { wy = -34, wp = 3, wr = 4, ny = 40, np = -6, nr = -6, Rp = -8, Rr = 12, Re = 10, Lp = 14, Ly = 14, Le = 14, st = 0.3 }), K(0.55, "s", { wy = -32, wp = 3, wr = 4, ny = 40, np = -5, nr = -7, Rp = -6, Rr = 10, Re = 10, Lp = 10, Ly = 12, Le = 14, st = 0.28 }), K(0.95, "s", { np = -9, nr = 4 }) },
	A3 = { K(0, "s", { np = -9 }), K(0.16, "o", { wp = 4, np = -16, Rp = -10, Rr = 30, Re = 12, Lp = -10, Lr = 30, Le = 12, st = 0.2 }), K(0.36, "n", { wp = -10, np = 4, Rp = 22, Ry = 24, Re = 30, Lp = 22, Ly = 24, Le = 30, st = 0.4 }), K(0.55, "s", { wp = -8, np = 2, Rp = 18, Ry = 20, Re = 28, Lp = 18, Ly = 20, Le = 28, st = 0.36 }), K(1, "s", { np = -9, nr = 4 }) },
	-- lifted off the ground on the lower pair, limp, looking down at what is about to be hit
	A4 = { K(0, "s", { np = -9 }), K(0.22, "o", { up = 1.7, hang = 1, wp = 4, np = -20, nr = 10, Rp = -8, Rr = 16, Re = 14, Lp = -8, Lr = 16, Le = 14 }), K(0.44, "s", { up = 1.9, hang = 1, wp = 6, np = -24, nr = 12, Rp = -10, Rr = 20, Re = 16, Lp = -10, Lr = 20, Le = 16 }), K(0.6, "n", { up = 1.4, hang = 1, wp = -22, np = 2, Rp = -24, Rr = 24, Re = 8, Lp = -24, Lr = 24, Le = 8 }), K(0.9, "s", { up = 1.3, hang = 0.9, wp = -18, np = 0, Rp = -18, Rr = 20, Re = 8, Lp = -18, Lr = 20, Le = 8 }), K(1.15, "s", { np = -6, st = 0.5 }), K(1.35, "s", { np = -9, nr = 4 }) },
	AirSlam = { K(0), K(0.24, "o", { wp = 12, np = -8, hang = 0.8, Rp = 20, Rr = 40, Re = 20, Lp = 20, Lr = 40, Le = 20 }), K(0.36, "n", { wp = -26, np = 10, hang = 0.4, Rp = -20, Rr = 26, Re = 8, Lp = -20, Lr = 26, Le = 8 }), K(0.6, "s", { wp = -22, np = 8, Rp = -14, Rr = 22, Re = 10, Lp = -14, Lr = 22, Le = 10 }), K(1.05, "s") },
	-- behind the shield: the arms are not even raised
	Shield = { hold = true, K(0, "s", { np = -9 }), K(0.16, "o", { wy = 6, np = -16, ny = -5, nr = 6, Rp = -2, Rr = 4, Re = 14, Lp = 6, Lr = 3, Le = 10, st = 0.22 }), K(0.6, "s", { wy = 4, np = -14, ny = -4, nr = 5, Rp = -2, Rr = 3, Re = 12, Lp = 4, Lr = 3, Le = 8, st = 0.16 }) },
	Unfold = { K(0, "s", { wy = 4, np = -14, ny = -4, nr = 5, Rp = -2, Rr = 3, Re = 12, Lp = 4, Lr = 3, Le = 8, st = 0.16 }), K(0.18, "o", { wp = 3, np = -4, Rp = -8, Rr = 14, Re = 14, Lp = -8, Lr = 14, Le = 14, st = 0.1 }), K(1.2, "s", { np = -9, nr = 4 }) },
	-- fits. Fidget: a hand claws over the face. Fidget2: both hands to the head, then it snaps up
	Fidget = { K(0, "s", M.IDLE), K(0.4, "s", { wp = -44, np = 10, nr = 24, ny = 8, Rp = 100, Ry = 24, Re = 120, Lp = 34, Ly = 14, Le = 44 }), K(1.0, "s", { wp = -46, np = 6, nr = 20, ny = -4, Rp = 104, Ry = 22, Re = 126, Lp = 34, Ly = 14, Le = 44 }), K(1.25, "n", { wp = -38, np = 24, nr = -14, ny = -10, Rp = 84, Ry = 26, Re = 108, Lp = 36, Ly = 14, Le = 40 }), K(2, "s", M.IDLE) },
	Fidget2 = { K(0, "s", M.IDLE), K(0.45, "s", { wp = -50, np = -8, nr = -8, Rp = 116, Ry = 12, Re = 130, Lp = 116, Ly = 12, Le = 130 }), K(1.7, "s", { wp = -54, np = -16, nr = 8, Rp = 118, Ry = 10, Re = 132, Lp = 118, Ly = 10, Le = 132 }), K(1.84, "n", { wp = -24, np = 40, nr = 18, ny = 8, Rp = 24, Rr = 26, Re = 40, Lp = 24, Lr = 26, Le = 40 }), K(2.6, "s", M.IDLE) },
	-- gather low with the fingers near the ground, then thrown forward flat
	Launch = { K(0, "s", M.IDLE), K(0.13, "o", { full = 1, dip = 0.28, wp = -58, np = 62, Rp = 34, Rr = 10, Re = 14, Lp = -30, Lr = 22, Le = 20 }), K(0.17, "s", { full = 1, dip = 0.32, wp = -60, np = 64, Rp = 34, Rr = 10, Re = 14, Lp = -32, Lr = 22, Le = 20 }), K(0.25, "o", { full = 1, wp = -66, np = 70, Rp = -66, Rr = 18, Re = 6, Lp = -70, Lr = 20, Le = 6 }), K(0.5, "s", { full = 1, wp = -58, np = 64, Rp = -52, Rr = 20, Re = 10, Lp = -58, Lr = 22, Le = 8 }), K(0.75, "s", M.RUNARMS) },
	Land = { K(0, "s", { wp = -24, np = 12, Rp = 10, Rr = 30, Re = 20, Lp = 40, Lr = 10, Le = 20, st = 1.5 }), K(0.14, "o", { wp = -30, np = 16, Rp = 6, Rr = 34, Re = 20, Lp = 44, Lr = 10, Le = 20, st = 1.8 }), K(0.6, "s") },
	-- the cutscene: a twitch, the hand to the face, both hands to the head, the knees, the rocking, the rip, the rise
	Intro = { K(0), K(0.5, "s", { np = -8 }), K(0.58, "o", { np = -14, nr = 22, ny = 14 }), K(0.72, "s", { np = -6, nr = 2 }), K(0.98, "o", { np = -16, nr = -18, ny = -10, wp = -6 }),
		K(1.25, "s", { wp = -14, np = -20, nr = -8, Rp = 96, Ry = 26, Re = 122, Lp = 10, Le = 20, st = 0.2 }), K(1.6, "s", { wp = -26, np = -24, Rp = 112, Ry = 10, Re = 128, Lp = 112, Ly = 10, Le = 128, st = 0.7 }),
		K(1.95, "n", { k = 1, wp = -24, np = -22, Rp = 112, Ry = 10, Re = 128, Lp = 112, Ly = 10, Le = 128 }), K(2.15, "o", { k = 1, wp = -38, np = -30, Rp = 116, Ry = 10, Re = 130, Lp = 116, Ly = 10, Le = 130 }), K(3.4, "s", { k = 1, wp = -30, np = -26, Rp = 114, Ry = 8, Re = 130, Lp = 114, Ly = 8, Le = 130 }),
		K(4.55, "s", { k = 1, wp = -46, np = -34, Rp = 118, Ry = 12, Re = 134, Lp = 118, Ly = 12, Le = 134 }), K(6.05, "s", { k = 1, wp = -54, np = -30, Rp = 112, Ry = 12, Re = 130, Lp = 112, Ly = 12, Le = 130 }),
		K(6.24, "n", { k = 1, wp = 24, np = 34, Rp = -34, Rr = 52, Re = 24, Lp = -34, Lr = 52, Le = 24 }), K(6.9, "s", { k = 1, wp = 18, np = 30, Rp = -26, Rr = 42, Re = 22, Lp = -26, Lr = 42, Le = 22 }),
		K(7.35, "s", { k = 1, wp = -20, wr = -5, np = -30, nr = -8, Rp = 10, Rr = 8, Re = 14, Lp = 2, Lr = 10, Le = 16 }), K(7.7, "s", { k = 0.92, up = 0.05, hang = 0.15, wp = -22, wr = 5, wy = -4, np = -34, nr = 8, Rp = 14, Rr = 6, Re = 18, Lp = 12, Lr = 6, Le = 14 }),
		K(8.15, "s", { k = 0.3, up = 0.8, hang = 0.75, wp = -6, wr = 6, wy = 4, np = -38, nr = 10, Rp = -12, Rr = 12, Re = 10, Lp = -8, Lr = 14, Le = 12 }), K(8.5, "s", { k = 0, up = 1.25, hang = 1, wp = -12, wr = -5, wy = 2, np = -36, nr = -6, Rp = 6, Rr = 10, Re = 14, Lp = 2, Lr = 8, Le = 12 }),
		K(8.95, "s", { up = 0.35, hang = 0.5, st = 0.2, wp = -14, wr = 2, np = -32, nr = 4, Rp = 4, Rr = 6, Re = 14, Lp = 8, Lr = 5, Le = 12 }), K(9.15, "s", { st = 0.75, wp = -18, np = -30, nr = 6, Rp = 12, Rr = 5, Re = 18, Lp = 14, Lr = 4, Le = 18 }), K(9.5, "s", { st = 0.15, wp = -4, np = -4, nr = 8, Rp = 2, Lp = 2 }), K(9.65, "s", { wp = -3, np = -8, nr = 8 }),
		-- the right hand goes into the pocket, draws the mask out, holds it up; both hands press it on; the left pulls the strap; the fingers crack
		K(10, "s", { wp = -5, wy = -8, np = -20, ny = -14, nr = -4, Rp = -30, Rr = 4, Rt = 24, Re = 44, Lp = 2, Le = 10 }), K(10.35, "s", { wp = -5, wy = -8, np = -22, ny = -16, nr = -4, Rp = -26, Rr = 2, Rt = 24, Re = 52, Lp = 2, Le = 10 }),
		K(10.8, "s", { wp = -3, wy = -2, np = -20, ny = -6, nr = 6, Rp = 42, Ry = 20, Re = 100, Lp = 8, Le = 18 }), K(11.2, "s", { wp = -3, wy = -2, np = -22, ny = -6, nr = 9, Rp = 44, Ry = 22, Re = 104, Lp = 34, Ly = 22, Le = 92 }),
		K(11.75, "o", { wp = -8, np = -10, Rp = 92, Ry = 24, Re = 124, Lp = 92, Ly = 24, Le = 124 }), K(12, "s", { wp = -8, np = -8, Rp = 94, Ry = 22, Re = 126, Lp = 100, Ly = 10, Lr = 6, Le = 132 }),
		K(12.2, "s", { wp = -5, np = 2, nr = -10, Rp = 88, Ry = 18, Re = 120, Lp = 124, Lr = 24, Le = 138 }), K(12.65, "s", { wp = -2, np = -6, nr = -2, Rp = 10, Rr = 4, Re = 16, Lp = 10, Lr = 4, Le = 16 }),
		K(13.1, "s", { wp = -4, np = -10, nr = 6, Rp = 30, Ry = 46, Re = 80, Lp = 30, Ly = 46, Le = 80 }), K(13.2, "s", { wp = -4, np = -10, nr = 7, Rp = 32, Ry = 47, Re = 82, Lp = 32, Ly = 47, Le = 82 }), K(13.27, "n", { wp = -5, np = -12, nr = 14, wr = -2, Rp = 40, Ry = 48, Re = 70, Rt = -24, Lp = 26, Ly = 48, Le = 86 }), K(13.6, "s", { wp = -4, np = -10, nr = 12, Rp = 38, Ry = 48, Re = 72, Rt = -20, Lp = 26, Ly = 48, Le = 86 }),
		K(13.9, "s", { wp = -4, np = -10, nr = -4, Rp = 30, Ry = 47, Re = 82, Lp = 34, Ly = 47, Le = 78 }), K(13.97, "n", { wp = -5, np = -12, nr = -16, wr = 2, Rp = 26, Ry = 48, Re = 86, Lp = 40, Ly = 48, Le = 70, Lt = -24 }), K(14.3, "s", { wp = -4, np = -10, nr = -13, Rp = 26, Ry = 48, Re = 84, Lp = 38, Ly = 48, Le = 72, Lt = -18 }),
		K(14.65, "s", { cr = 0.6, wp = -10, np = -12, nr = -4, Rp = 14, Re = 16, Lp = 14, Le = 18 }), K(15, "s", M.IDLE) },
}
for _, k in M.BODY.Intro do
	if k.t < 14.4 then k.cr = 0 elseif k.t > 14.9 then k.full = 1 end
end
for _, k in M.BODY.Release do if k.t < 0.5 then k.cr = 0 elseif k.t < 1 then k.cr = 0.5 end end
for _, k in M.BODY.Launch do k.full = 1 end
for _, n in { "Fidget", "Fidget2" } do for _, k in M.BODY[n] do k.full = 1 end end -- already authored in the crouch: no hunch added
function M.body(name, t)
	local c = M.BODY[name]
	if not c then return nil end
	if t >= c[#c].t then return if c.hold then c[#c] else nil end
	for i = 2, #c do
		local a, b = c[i - 1], c[i]
		if t < b.t then return M.mix(a, b, M.EASE[b.ease or "s"](math.clamp((t - a.t) / (b.t - a.t), 0, 1))) end
	end
	return nil
end
function M.mix(a, b, x)
	local o = {}
	for n in Z do o[n] = a[n] + (b[n] - a[n]) * x end
	return o
end
return M
