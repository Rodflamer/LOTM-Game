-- Shock-Ram moves: timing and poses, shared by the server (hits) and every client (animation). Data + math only.
-- Arm angles, mirrored for the left: p = raise forward, y = turn inward (world, the chest turn is taken out), t = twist
-- (90 = drum on the outside), e = elbow bend. wy / wp = chest turn (left +) and lean (forward -).
local M = {}
M.MAX = 8
M.COMBO_RESET = 0.9
local G = { Rp = 50, Ry = 14, Rt = 18, Re = 96, Lp = 50, Ly = 14, Lt = 18, Le = 96, wy = 0, wp = -3 }
local function k(t, ease, o)
	local key = { t = t, ease = ease }
	for n, v in G do
		key[n] = o and o[n] or v
	end
	return key
end
-- hit = when the fist lands, next = when the following punch may start, ram = how far the rams fire
M.STRING = {
	{ side = "L", dur = 0.36, hit = 0.10, next = 0.24, dmg = 4, ram = 0.35, push = 15, stop = 0.05, keys = {
		k(0), k(0.05, "out", { Lp = 34, Le = 116, wy = 10 }), k(0.10, "snap", { Lp = 88, Ly = 7, Lt = 84, Le = 4, Rp = 44, Re = 112, wy = -26, wp = -6 }),
		k(0.18, "hold", { Lp = 88, Ly = 7, Lt = 84, Le = 6, Rp = 44, Re = 112, wy = -25, wp = -6 }), k(0.36, "settle") } },
	{ side = "R", dur = 0.38, hit = 0.10, next = 0.26, dmg = 4, ram = 0.35, push = 15, stop = 0.05, keys = {
		k(0), k(0.05, "out", { Rp = 34, Re = 116, wy = -10 }), k(0.10, "snap", { Rp = 88, Ry = 7, Rt = 84, Re = 4, Lp = 44, Le = 112, wy = 30, wp = -8 }),
		k(0.18, "hold", { Rp = 88, Ry = 7, Rt = 84, Re = 6, Lp = 44, Le = 112, wy = 29, wp = -8 }), k(0.38, "settle") } },
	{ side = "L", dur = 0.46, hit = 0.14, next = 0.34, dmg = 5, ram = 0.45, push = 13, stop = 0.06, keys = {
		k(0), k(0.08, "out", { Lp = 62, Ly = -48, Lt = 40, Le = 74, wy = 24 }), k(0.14, "snap", { Lp = 84, Ly = 16, Lt = 70, Le = 48, Rp = 44, Re = 112, wy = -34, wp = -6 }),
		k(0.24, "hold", { Lp = 84, Ly = 22, Lt = 70, Le = 50, Rp = 44, Re = 112, wy = -36, wp = -6 }), k(0.46, "settle") } },
	{ side = "R", dur = 0.82, hit = 0.33, next = 0.8, dmg = 9, ram = 1, push = 26, stop = 0.1, heavy = true, keys = {
		k(0), k(0.15, "out", { Rp = 16, Ry = -8, Rt = 30, Re = 122, Lp = 64, Le = 70, wy = -34, wp = 4 }),
		k(0.25, "hold", { Rp = 14, Ry = -8, Rt = 30, Re = 124, Lp = 64, Le = 70, wy = -36, wp = 5 }),
		k(0.31, "snap", { Rp = 90, Ry = 4, Rt = 90, Re = 2, Lp = 30, Le = 118, wy = 36, wp = -12 }),
		k(0.54, "hold", { Rp = 90, Ry = 4, Rt = 90, Re = 4, Lp = 30, Le = 118, wy = 35, wp = -12 }), k(0.82, "settle") } },
}
local EASE = {
	out = function(x) return 1 - (1 - x) ^ 2 end,
	snap = function(x) return x ^ 0.6 end,
	hold = function(x) return x end,
	settle = function(x) return x * x * (3 - 2 * x) end,
}
function M.sample(atk, t)
	local ks = atk.keys
	if t <= 0 then return ks[1] end
	for i = 2, #ks do
		local a, b = ks[i - 1], ks[i]
		if t <= b.t then
			local x = (EASE[b.ease] or EASE.hold)((t - a.t) / (b.t - a.t))
			local o = {}
			for n in G do
				o[n] = a[n] + (b[n] - a[n]) * x
			end
			return o
		end
	end
	return ks[#ks]
end
-- how far the rams are out at time t
function M.ram(atk, t)
	local x = t - (atk.hit - 0.03)
	if x < 0 then return 0 end
	if x < 0.05 then return atk.ram * x / 0.05 end
	local keep = if atk.heavy then 0.2 else 0.05
	if x < 0.05 + keep then return atk.ram end
	return atk.ram * math.clamp(1 - (x - 0.05 - keep) / 0.14, 0, 1)
end
return M
