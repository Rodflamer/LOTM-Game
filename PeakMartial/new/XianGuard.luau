-- XianGuard (story-only build, 2026-12-25): who the admins are, what a save may hold, and how often something may be asked.
-- Lives in ServerScriptService: no client can read it. The rules that judged realms and Spirit Stones went with them.
local M = {}
M.OWNER = 101860718          -- tyrengramm, by UserId: names can change
M.admins = { [M.OWNER] = true }          -- shared with XianServer2
-- numbers nobody can have, put back inside what the story allows
local RANGE = { karma = { -250, 250 }, reincarnations = { 0, 1e5 }, nirvanas = { 0, 1e4 } }
function M.clean(g)
	for k, r in pairs(RANGE) do local v = g[k]; if v ~= nil then g[k] = type(v) == "number" and v == v and math.clamp(v, r[1], r[2]) or nil end end
	return g
end
-- how often one player may ask for one thing: n times every `per` seconds
local asked = {}
function M.may(p, what, n, per)
	local a = asked[p]; if not a then a = {}; asked[p] = a end
	local b = a[what]; local now = os.clock(); if not b or now - b.t >= per then b = { t = now, n = 0 }; a[what] = b end
	b.n += 1; return b.n <= n
end
function M.forget(p) asked[p] = nil end
return M
