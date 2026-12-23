-- test/market.luau: the Lantern Market's rules. Run from PeakMartial/: lune run test/market.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
-- a small stand-in for Roblox's Random
local Random_ = { new = function(seed) local s = seed or 1; local R = {}; function R:NextNumber(a, b) s = (s * 1103515245 + 12345) % 2147483648; local x = (s // 8) / (2147483648 / 8); return a and a + (b - a) * x or x end; function R:NextInteger(a, b) return a + math.floor(self:NextNumber() * (b - a + 1)) end; return R end }
local K = luau.load(fs.readFile("new/XianMarketRules.luau"), { debugName = "rules" })()
local X, bad = K.X, 0
local PART = require("@lune/process").args[1]          -- nil: everything. "duel", "duel4", "rest": the same checks, split so that they can run side by side
local function ok(c, w) if not c then bad += 1; print("FAIL " .. w) end end
local function G(lv) local b = {}; for s in K.STAT do b[s] = lv or 1 end; return { body = b, majorRealm = 3, spiritStones = 1e9, flags = {}, counters = { musicPct = 40 }, hpMax = 10, hp = 1 } end

-- xiangqi: known counts from the opening position (1 ply 44, 2 plies 1920, 3 plies 79666)
local function perft(b, s, d) local ms = X.moves(b, s); if d == 1 then return #ms end; local n = 0; for _, m in ms do local t = X.play(b, m); n += perft(b, -s, d - 1); X.play(b, (m % 100) * 100 + m // 100); b[m % 100] = t end; return n end
ok(perft(X.new(), 1, 1) == 44, "perft 1"); ok(perft(X.new(), 1, 2) == 1920, "perft 2"); local p3 = perft(X.new(), 1, 3); ok(p3 == 79666, "perft 3 = " .. p3)
do local b = table.create(90, 0); b[X.at(1, 5)] = -1; b[X.at(10, 5)] = 1; ok(X.check(b, 1), "generals facing"); b[X.at(5, 5)] = 7; ok(not X.check(b, 1), "screened") end
do -- mate in one is found, and a mated side has no move
	local b = table.create(90, 0); b[X.at(1, 5)] = -1; b[X.at(10, 4)] = 1; b[X.at(2, 1)] = 5; b[X.at(3, 9)] = 5
	local m = X.think(b, 1, 2, nil); X.play(b, m); ok(#X.moves(b, -1) == 0, "mate in one")
end
-- the general against someone playing at random, and depth 2 against depth 1: games end, no illegal move, stronger side wins
local function game(dr, db, seed) local r, b = Random_.new(seed), X.new(); for ply = 1, 160 do local s = ply % 2 == 1 and 1 or -1; local ms = X.moves(b, s); if #ms == 0 then return -s, ply end; local d = s == 1 and dr or db; local m = d == 0 and ms[r:NextInteger(1, #ms)] or X.think(b, s, d, r); ok(table.find(ms, m) ~= nil, "legal move"); X.play(b, m) end; local v = X.eval(b); return v > 60 and 1 or v < -60 and -1 or 0, 160 end
local w = 0; for i = 1, 6 do if game(0, 1, i) == -1 then w += 1 end end; ok(w >= 5, "depth 1 beats random " .. w); print("depth 1 beat random " .. w .. "/6")
-- the four tables: each beats the one below it, and each pays more
local function duel(a, c, seed) local r, b = Random_.new(seed), X.new(); for ply = 1, 200 do local s = ply % 2 == 1 and 1 or -1; local m = K.think(b, s, s == 1 and a or c, r); if not m then return -s end; ok(table.find(X.moves(b, s), m) ~= nil, "table move legal"); X.play(b, m) end; local v = X.eval(b); return v > 40 and 1 or v < -40 and -1 or 0 end
for lv = 2, 4 do if PART == nil or PART == (lv == 4 and "duel4" or "duel") then local sc = 0; for i = 1, lv == 4 and 2 or 4 do sc += duel(lv, lv - 1, i) - duel(lv - 1, lv, i + 50) end; print(("table %d against %d: %+d"):format(lv, lv - 1, sc)); ok(sc > 0, "table " .. lv .. " is stronger") end end
if PART == "duel" or PART == "duel4" then print(bad == 0 and "market PASS" or ("market: " .. bad .. " failed")); if bad > 0 then require("@lune/process").exit(1) end; return end
for lv = 2, 4 do ok(K.worth(G(), "chess", 1, 1, lv) > K.worth(G(), "chess", 3, 1, lv - 1) * 0.8 and K.CHESS[lv].jade > K.CHESS[lv - 1].jade, "harder pays more") end
local t0 = os.clock(); local b = X.new(); X.play(b, X.at(8, 2) * 100 + X.at(8, 5)); local _, _, n = X.think(b, -1, 2, Random_.new(3)); print(("depth 2: %d nodes %.2fs"):format(n, os.clock() - t0))
t0 = os.clock(); _, _, n = X.think(b, -1, 3, Random_.new(3)); print(("depth 3: %d nodes %.2fs"):format(n, os.clock() - t0))

-- how to play: every game has its rules, and the numbers in them are the real ones
do local H = luau.load(fs.readFile("new/XianMarketHelp.luau"), { debugName = "help" })(); local function has(id, t) local a = ""; for _, r in H.RULES[id] do a ..= r[2] .. "\n" end; ok(a:find(t, 1, true), "help " .. id .. ": " .. t) end
	for _, g in K.GAMES do ok(H.RULES[g.id] and #H.RULES[g.id] >= 5, "help for " .. g.id) end
	for _, p in K.PATTERN do has("bones", p[1]) end; ok(K.cauldron(G()).need == 7, "seven vents"); ok(K.eggGrade(0.33) == 1 and K.eggGrade(0.66) == 2 and K.eggGrade(0.32) == 0, "egg grades"); ok(K.bowls(G(), 3, Random_.new(1)).n == 4 and K.bowls(G(), 2, Random_.new(1)).n == 3, "fourth bowl"); ok(K.FULL == 3 and K.cut(3, 3) == 3, "prizes")
	for i, p in H.PIECES do ok(p[1] == X.RED[i] and p[2] == X.BLACK[i] and p[4] == X.NAME[i], "piece " .. i) end
end

-- money: a win pays, three a day in full, a loss is never charged, the day turns, other counters are left alone
do local g = G(); local s = g.spiritStones; local got, full = K.pay(g, "bowls", 2, 1); ok(full and g.spiritStones > s and K.num(g, "mk_jade") == 2, "pay"); K.pay(g, "bowls", 1, 1); K.pay(g, "bowls", 1, 1); ok(K.left(g, "bowls") == 0, "left"); local j = K.num(g, "mk_jade"); local _, f4 = K.pay(g, "bowls", 3, 1); ok(not f4 and K.num(g, "mk_jade") == j, "4th pays no jade")
	g.counters.mk_day -= 1; ok(K.left(g, "bowls") == 3, "new day"); ok(g.counters.musicPct == 40 and K.num(g, "mk_t_bowls") == 4, "kept") end
for _, s in K.STOCK do local g = G(); g.counters.mk_jade = 1000; for _ = 1, s.day do ok(K.buy(g, s.id), "buy " .. s.id) end; ok(not K.buy(g, s.id), "sold out " .. s.id); local p = G(); p.spiritStones = 0; ok(not K.buy(p, s.id) and p.spiritStones == 0, "poor " .. s.id) end
do local g = G(); g.alchemy = { ingredients = { ["Moon Lotus"] = 1 } }; ok(K.fence(g, "Moon Lotus") > 0 and K.fence(g, "Moon Lotus") == 0, "fence")
	for _, s in K.STOCK do if s.id:match("^herb") then local h = G(); local before = h.spiritStones; K.buy(h, s.id); for k, n in h.alchemy.ingredients do for _ = 1, n do K.fence(h, k) end end; ok(h.spiritStones < before, "no money machine: " .. s.id) end end end
-- layouts: always winnable, clues always point at the right thing, and a trained body really helps
for i = 1, 3000 do
	local r, g = Random_.new(i), G(i % 2 == 0 and 40 or 1)
	local q = K.bowls(g, i % 3 + 1, r); local p = q.start; for _, s in q.swaps do ok(s[1] ~= s[2], "swap"); if p == s[1] then p = s[2] elseif p == s[2] then p = s[1] end end; ok(p == q.stop, "bowls stop")
	local k = K.rocks(g, r); local bi = 1; for j = 1, 5 do if k.twitch[j] > k.twitch[bi] then bi = j end end; ok(k.grade[bi] == 3, "rock clue")
	local cr = K.crowd(k, r); ok(k.grade[cr.young] == 0 and cr.loser >= 1 and cr.loser <= 5, "crowd")
	local re = K.relics(g, r); local n = 0; for _, x in re.list do if x.real then n += 1 end; ok(type(x.say) == "string", "say") end; ok(n == 1 and re.aura > re.false_, "relic")
	local c = K.cages(g, i % 3 + 1, r); for j = 1, 4 do ok(j == c.worst or c.lean[j] < c.lean[c.worst], "cage clue") end
end
for _, pt in K.PATTERN do local n = 0; for a = 1, 6 do for b2 = 1, 6 do for c = 1, 6 do if pt[2](a, b2, c) then n += 1 end end end end; ok(n > 0, pt[1]) end
local lo, hi, r = G(1), G(60), Random_.new(1)
ok(K.bowls(hi, 1, r).time > K.bowls(lo, 1, r).time * 1.5, "perception"); ok(K.rocks(hi, r).zone > K.rocks(lo, r).zone * 1.5, "strength"); ok(K.cauldron(hi).rise < K.cauldron(lo).rise, "spirit resistance"); ok(K.egg(hi).band > K.egg(lo).band * 1.4, "endurance"); ok(K.bones(hi, r).face > K.bones(lo, r).face * 1.5, "affinity")
print(bad == 0 and "market PASS" or ("market: " .. bad .. " failed"))
