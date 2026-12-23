-- XianGuard (v28 part 64): the server's own idea of what is possible. The client owns its game and sends its save, so this never believes a save
-- until it has checked it against the last one it did believe. Lives in ServerScriptService: no client can read it.
-- A save that can't be true is refused whole, and the last good one stays. Somebody honest who trips it is let through a little later, because the
-- allowance keeps growing with time; somebody forging trips it again and again, and is sent home with the last good save.
local M = {}
M.OWNER = 101860718          -- tyrengramm, by UserId: names can change
M.admins = { [M.OWNER] = true }          -- shared with XianServer2. Admins test with jumps, so their saves aren't judged
M.owned = {}          -- [player] = the passes Roblox says they own (XianPassServer fills it in)
-- stages: one breakthrough takes over a second (the press, and the light), so one a second is more than anybody can do
M.RATE, M.CAP, M.START = 1, 120, 20
M.DEEP, M.DEEPRATE, M.DEEPCAP = 80, 0.25, 30          -- past the 8th realm in a first life a stage takes minutes. 4 s each is still 50 times faster than that
M.STONES, M.STONEMIN = 1e6, 10          -- Spirit Stones a minute at the first realm (x2.2 for each realm, as the story pays), and minutes saved up at the start
M.STRIKES, M.LONG = 4, 60          -- refused saves before you're sent home, and over how many seconds at least
M.GRACE = 45          -- an admin's gift: this long, whatever it makes of your save is believed

local function num(v) return type(v) == "number" and v == v and math.abs(v) < math.huge and v or 0 end
local function stage(g) return math.floor(num(g.majorRealm)) * 10 + math.min(9, math.floor(num(g.minorRealm))) end
M.stage = stage
function M.stoneRate(g, income) return M.STONES * 2.2 ^ math.min(20, num(g.majorRealm)) * math.clamp(num(income), 1, 1e4) end
function M.open(data, now, income)          -- data: what the data store gave us when you joined (nil = a new player)
	local g = type(data) == "table" and data or {}
	local idx = stage(g)
	return { idx = idx, top = idx, reinc = num(g.reincarnations), nirv = num(g.nirvanas), stones = num(g.spiritStones), t = now, tok = M.START, mins = M.STONEMIN, off = 480, strikes = 0 }
end
local function adopt(s, g)
	local idx = stage(g); if num(g.reincarnations) ~= s.reinc or num(g.nirvanas) ~= s.nirv then s.top = idx end
	s.idx, s.top, s.reinc, s.nirv, s.stones = idx, math.max(s.top, idx), num(g.reincarnations), num(g.nirvanas), num(g.spiritStones)
end
-- rules = { reinc = function(lives) -> major, minor needed to be reborn; nirvana = function(done) -> lives needed }
function M.judge(s, g, now, income, rules)
	local dt = math.max(0, now - s.t); s.t = now
	local deep = s.reinc == 0 and s.nirv == 0 and s.idx >= M.DEEP
	s.tok = math.min(math.max(deep and M.DEEPCAP or M.CAP, 0), s.tok + dt * (deep and M.DEEPRATE or M.RATE)); s.mins = math.min(60, s.mins + dt / 60)
	if s.free and now < s.free then adopt(s, g); s.strikes = 0; return true end
	local why
	local idx, reinc, nirv, stones = stage(g), num(g.reincarnations), num(g.nirvanas), num(g.spiritStones)
	local cost = math.max(0, idx - s.idx)
	if type(g.majorRealm) ~= "number" or type(g.minorRealm) ~= "number" then why = "no realm in the save"
	elseif nirv > s.nirv then
		if nirv > s.nirv + 1 then why = "several nirvanas at once" elseif s.top < 250 or s.reinc < rules.nirvana(s.nirv) - 1 then why = "a nirvana without the lives for it" end; cost = idx
	elseif reinc > s.reinc then
		local a, b = rules.reinc(s.reinc); if reinc > s.reinc + 1 then why = "several rebirths at once" elseif s.top < num(a) * 10 + num(b) - 10 then why = "a rebirth without the realm for it" end; cost = idx
	end
	if not why and cost > s.tok then why = ("%d stages at once"):format(cost) end
	local rate = M.stoneRate(g, income); local got = stones - s.stones; local need = got / rate          -- in minutes of the most anybody could earn
	if not why and got > 0 and need > s.mins + s.off then why = ("%.3g Spirit Stones at once"):format(got) end
	if why then
		s.strikes += 1; s.first = s.first or now; s.why = why
		return false, why, s.strikes >= M.STRIKES and now - s.first >= M.LONG
	end
	s.tok -= cost; if got > 0 then local a = math.min(s.mins, need); s.mins -= a; s.off = math.max(0, s.off - (need - a)) end
	s.strikes = math.max(0, s.strikes - 1); if s.strikes == 0 then s.first = nil end
	adopt(s, g); return true
end
-- numbers nobody can have, put back inside what the game allows
local RANGE = { talent = { 0, 10000 }, karma = { -250, 250 }, majorRealm = { 0, 30 }, minorRealm = { 0, 14 }, bestRealm = { 0, 30 }, spiritStones = { 0, 1e30 }, reincarnations = { 0, 1e5 }, nirvanas = { 0, 1e4 }, hybridLevel = { 0, 30 }, meridians = { 0, 1000 }, lastSeen = { 0, 4e9 } }
local INNER = { { "weaponData", "mastery", 0, 50 }, { "weaponData", "refine", 0, 20 }, { "workData", "level", 0, 100 }, { "abode", "level", 1, 10 } }
function M.clean(g)
	for k, r in pairs(RANGE) do local v = g[k]; if v ~= nil then g[k] = type(v) == "number" and v == v and math.clamp(v, r[1], r[2]) or nil end end
	for _, x in ipairs(INNER) do local t = g[x[1]]; if type(t) == "table" and t[x[2]] ~= nil then local v = t[x[2]]; t[x[2]] = type(v) == "number" and v == v and math.clamp(v, x[3], x[4]) or x[3] end end
	if type(g.body) == "table" then for k, v in pairs(g.body) do if type(v) == "number" then g.body[k] = v == v and math.clamp(v, 0, 1e5) or 1 end end end
	return g
end
-- the passes in the save are the ones Roblox says you own. Until Roblox has answered, the last save's stand
function M.passes(p, save, before)
	local o = M.owned[p]; local out = {}
	if o then for k, v in pairs(o) do if v then out[k] = true end end elseif type(before) == "table" and type(before.gamepasses) == "table" then out = before.gamepasses end
	save.gamepasses = out
end
-- how often one player may ask for one thing: n times every `per` seconds
local asked = {}
function M.may(p, what, n, per)
	local a = asked[p]; if not a then a = {}; asked[p] = a end
	local b = a[what]; local now = os.clock(); if not b or now - b.t >= per then b = { t = now, n = 0 }; a[what] = b end
	b.n += 1; return b.n <= n
end
M.state = {}
function M.gift(p) local s = M.state[p]; if s then s.free = os.clock() + M.GRACE end end
function M.forget(p) asked[p], M.state[p], M.owned[p] = nil, nil, nil end
return M
