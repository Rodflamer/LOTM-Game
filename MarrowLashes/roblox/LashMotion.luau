-- Marrow Lashes: sockets and poses. A pose is a list of directions along the tendril (character space, right side, the left
-- is mirrored), so a tendril never changes length. Data + math only.
local M = {}
local function v(x, fwd, up) return Vector3.new(x, up, -fwd).Unit end
M.BONES = 16
M.SOCKET = { UR = Vector3.new(0.36, 0.26, -0.06), UL = Vector3.new(-0.36, 0.26, -0.06), LR = Vector3.new(0.42, -0.36, -0.06), LL = Vector3.new(-0.42, -0.36, -0.06) }
M.ROOT = Vector3.new(0, -0.0287, 0.062) -- root mesh centre from the middle of the lower back
M.UP = 0.26 -- the lower back above the middle of the LowerTorso
M.REST = {
	U = { v(0.45, -0.85, 0.35), v(0.75, -0.35, 0.75), v(0.75, 0, 1), v(0.55, 0.80, 0.80), v(0.25, 1, -0.10), v(0.15, 0.60, -0.90) },
	L = { v(0.60, -0.80, -0.10), v(0.95, -0.35, 0.10), v(1, 0.10, -0.25), v(0.75, 0.45, -0.75), v(0.35, 0.75, -0.55), v(0, 1, 0.10) },
}
-- swept back, still fanned out so the four stay apart
M.RUN = {
	U = { v(0.45, -0.85, 0.40), v(0.50, -0.80, 0.50), v(0.38, -0.95, 0.38), v(0.26, -1, 0.22), v(0.18, -1, 0.10), v(0.14, -1, 0.05) },
	L = { v(0.60, -0.80, -0.05), v(0.60, -0.85, 0), v(0.45, -0.95, 0.04), v(0.32, -1, 0.02), v(0.24, -1, 0), v(0.20, -1, 0) },
}
function M.smooth(a, b, x)
	x = math.clamp((x - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
function M.dir(keys, s)
	local x = s * (#keys - 1)
	local i = math.min(math.floor(x), #keys - 2)
	local t = x - i
	local a, p, q, d = keys[math.max(i, 1)], keys[i + 1], keys[i + 2], keys[math.min(i + 3, #keys)]
	return (0.5 * (2 * p + (q - a) * t + (2 * a - 5 * p + 4 * q - d) * t * t + (3 * p - a - 3 * q + d) * t * t * t)).Unit
end
-- animation poses and clips. A clip key = { time, pose (nil = the normal movement), stiffness }. Play one by setting the
-- attribute Act = "Strike|<server time>" on the worn Lashes model (server or client); every client animates it.
M.POSE = {
	Coil = { U = { v(0.5, -0.85, 0.2), v(0.75, -0.55, 0.4), v(0.35, -0.45, 1), v(-0.65, -0.35, 0.85), v(-0.85, -0.4, -0.4), v(0.3, -0.75, -0.75) },
		L = { v(0.6, -0.8, -0.1), v(0.8, -0.6, -0.3), v(0.25, -0.65, -0.9), v(-0.8, -0.5, -0.3), v(-0.4, -0.7, 0.75), v(0.7, -0.5, 0.4) } },
	Strike = { U = { v(0.4, -0.85, 0.3), v(0.8, -0.1, 0.75), v(0.3, 0.75, 0.6), v(-0.12, 1, 0.02), v(-0.1, 1, -0.08), v(-0.1, 1, -0.1) },
		L = { v(0.6, -0.8, -0.1), v(1, -0.1, 0), v(0.75, 0.7, -0.1), v(0.1, 1, 0.05), v(-0.02, 1, 0), v(0, 1, 0) } },
	Guard = { U = { v(0.5, -0.8, 0.3), v(1, -0.1, 0.4), v(0.8, 0.8, 0.2), v(-0.2, 1, 0), v(-1, 0.2, -0.2), v(-0.8, -0.1, -0.6) },
		L = { v(0.6, -0.8, -0.1), v(1, -0.2, 0), v(0.8, 0.7, -0.1), v(-0.1, 1, 0.1), v(-1, 0.3, 0.2), v(-0.9, 0, 0.3) } },
	Rear = { U = { v(0.35, -0.85, 0.6), v(0.4, -0.5, 1), v(0.2, -0.2, 1), v(0, 0.1, 1), v(0, 0.3, 1), v(0, 0.5, 0.8) },
		L = { v(0.6, -0.8, 0.1), v(0.8, -0.4, 0.6), v(0.4, -0.1, 1), v(0.1, 0.2, 1), v(0, 0.4, 0.9), v(0, 0.6, 0.7) } },
	Slam = { U = { v(0.4, -0.8, 0.5), v(0.5, -0.1, 1), v(0.1, 0.8, 0.7), v(0, 1, -0.2), v(0, 0.7, -1), v(0, 0.3, -1) },
		L = { v(0.6, -0.8, 0), v(0.9, 0.1, 0.2), v(0.5, 1, 0.1), v(0.1, 1, -0.3), v(0, 0.8, -0.8), v(0, 0.5, -1) } },
}
M.CLIPS = {
	Strike = { { 0, nil, 1 }, { 0.24, "Coil", 2 }, { 0.36, "Strike", 7 }, { 0.58, "Strike", 5 }, { 1.05, nil, 1 } },
	Coil = { { 0, nil, 1 }, { 0.35, "Coil", 2 }, { 1.6, "Coil", 2 }, { 2.1, nil, 1 } },
	Guard = { { 0, nil, 1 }, { 0.18, "Guard", 5 }, { 1.4, "Guard", 4 }, { 1.85, nil, 1 } },
	Slam = { { 0, nil, 1 }, { 0.36, "Rear", 2.5 }, { 0.5, "Slam", 7 }, { 0.72, "Slam", 5 }, { 1.25, nil, 1 } },
}
-- at time t: pose A, pose B, how far from A to B, stiffness (nil once the clip is over)
function M.clip(name, t)
	local c = M.CLIPS[name]
	if not c or t < 0 or t >= c[#c][1] then return nil end
	for i = 2, #c do
		if t < c[i][1] then
			local a, b = c[i - 1], c[i]
			local x = (t - a[1]) / (b[1] - a[1])
			return a[2], b[2], x * x * (3 - 2 * x), b[3]
		end
	end
	return nil
end
return M
