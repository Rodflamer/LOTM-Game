-- part 81: the other beasts (XianKin): who you turn out to be, how far along you are, and every chapter of theirs. lune run test/kin.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn { S = STEPS, X = X, req = function(n) return env.require(inst(n)) end }"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local W = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local S, X, Kin, Core, Will, Root = W.S, W.X, W.req("XianKin"), W.req("XianCore"), W.req("XianWill"), W.req("XianRoot")
local bad = 0; local function no(m) bad += 1; print("FAIL " .. m) end
local BAN = { "wine", "beer", "drunk", "gambl", "wager", "bets", "execut", "hanged", "tobacco", "smoking", "not just", "blood", "bleed", "gore", "corpse", "wound", "guts", "entrail", "stab", "sever", "behead", "slaughter", "stupid bitch" }
-- 1. nobody chooses: the same person is the same beast for the whole of a life, and another life can be another
local cnt, all, changed = {}, 20000, 0
for i = 1, all do
	local G = { path = "beast", flags = {}, reincarnations = 0, nirvanas = 0 }; local k = Kin.born(G, 1000 + i * 7919)
	cnt[k] = (cnt[k] or 0) + 1
	if Kin.born(G, 1000 + i * 7919) ~= k then no("not the same twice") end
	G.reincarnations = 1; local b = Kin.born(G, 1000 + i * 7919); G.nirvanas = 1; local c = Kin.born(G, 1000 + i * 7919); if b ~= k or c ~= b then changed += 1 end
end
local o = {}; for _, k in Kin.ORDER do local w = (Kin.K[k] or Kin.WOLF); local got = (cnt[k] or 0) / all * 100; table.insert(o, ("%s %s %.1f%%"):format(k, w.rarity, got)); if math.abs(got - w.weight) > w.weight * 0.15 then no(k .. " comes " .. got .. "%, not " .. w.weight) end end
print("born", table.concat(o, ", "), "another life changes it", ("%.0f%%"):format(changed / all * 100))
-- 2. the landing goes there by itself, keeps it, and never asks
local seen = {}
for i = 0, 300 do
	local G = { path = "beast", karma = 0, reincarnations = i, flags = {}, storyFlow = { visited = {} } }
	local to = S.op_land.route(G); local k = G.flags.kin
	if to ~= "op_land_" .. tostring(k) or not S[to] then no("landed on " .. tostring(to)) end
	if S.op_land.route(G) ~= to or G.flags.kin ~= k then no("changed its mind") end; seen[k] = true
	if S[to].route then local r = S[to].route(G); if r then no(to .. " sends you on to " .. tostring(r)) end end
end
for _, k in Kin.ORDER do if not seen[k] then no("nobody ever lands as " .. k) end end
for _, p in { "human", "demon", "none" } do local G = { path = p, flags = {}, storyFlow = { visited = {} } }; S.op_land.route(G); if G.flags.kin then no(p .. " is a beast") end end
do local G = { path = "beast", hybridPath = "human_beast", flags = {}, storyFlow = { visited = {} } }; S.op_land.route(G); if G.flags.kin then no("a hybrid is a beast of its own") end end
-- 3. rarer is further on, and never slower. A fight still reads the plain count
local rows = {}
for _, k in Kin.ORDER do local row = {}; for _, n in { 0, 8, 30, 60, 116, 216 } do table.insert(row, Core.grown({ path = "beast", flags = { kin = k, lifeN = n } })) end; rows[k] = row; print("realm at 0/8/30/60/116/216 chapters", k, table.concat(row, " ")) end
for i = 2, #Kin.ORDER do local a, b, more = rows[Kin.ORDER[i - 1]], rows[Kin.ORDER[i]], false; for j = 1, 6 do if b[j] < a[j] then no(Kin.ORDER[i] .. " is slower than " .. Kin.ORDER[i - 1]) end; more = more or b[j] > a[j] end; if not more then no(Kin.ORDER[i] .. " is no better than " .. Kin.ORDER[i - 1]) end end
for _, k in Kin.ORDER do for n = 0, 220, 11 do local G = { path = "beast", flags = { kin = k, lifeN = n } }; if Core.storyRealm(G) ~= Core.grown({ path = "human", flags = { lifeN = n } }) then no("the fights changed for " .. k) end end end
if Core.grown({ path = "beast", flags = { lifeN = 30 } }) ~= Core.storyRealm({ path = "beast", flags = { lifeN = 30 } }) then no("an old wolf changed") end
-- 4. the chapters
local n, words = 0, 0
-- somebody who goes on talking into the next paragraph leaves the first one open
local function oddq(t) local ps = {}; for p in (t .. "\n\n"):gmatch("(.-)\n\n") do table.insert(ps, p) end; for i, p in ps do if select(2, p:gsub('"', "")) % 2 ~= 0 and not (ps[i + 1] and ps[i + 1]:sub(1, 1) == '"') then return true end end return false end
local function chk(w, t)
	t = tostring(t or ""); words += select(2, t:gsub("%S+", ""))
	for _, b in BAN do if t:lower():find("%f[%a]" .. b) then no(w .. " says " .. b) end end
	if t:find("[\128-\255]") or t:find("  ") or t:find("%*") or oddq(t) then no(w .. " typing: " .. t:sub(1, 50)) end
end
for k, v in Kin.K do
	local from = { [k .. "_wake"] = true }; local q = { k .. "_wake" }
	while #q > 0 do local s = S[table.remove(q)]; for _, c in s.choices do if S[c.leadsTo] and Kin.id(c.leadsTo) == k and not from[c.leadsTo] then from[c.leadsTo] = true; table.insert(q, c.leadsTo) end end; local w = s.wait and s.wait.leadsTo; if w and Kin.id(w) == k and not from[w] then from[w] = true; table.insert(q, w) end end
	local ends = 0
	for _, p in v.ch do n += 1; local s = S[p[1]]; chk(p[1], s.logText)
		if not from[p[1]] then no(p[1] .. " can't be reached") end
		if #s.choices < 2 then no(p[1] .. " has " .. #s.choices .. " choices") end
		for _, c in s.choices do chk(p[1] .. " / " .. c.title, c.title .. " " .. c.recap); if not S[c.leadsTo] then no(p[1] .. " leads nowhere: " .. tostring(c.leadsTo)) end; if c.fight then no(p[1] .. " starts a fight: " .. c.title) end end
		if s.wait then chk(p[1] .. " wait", s.wait.recap); if not S[s.wait.leadsTo] then no(p[1] .. " waits for nothing") end end
	end
	for id in v.ends do ends += 1; if not from[id] then no(id .. " can't be reached") end; chk(id, S[id].logText); if #S[id].choices < 2 then no(id .. " has no ways on") end end
	-- the goal is told, and there's a weapon page and a breathing page
	local a = false; for _, i in S[k .. "_wake"].instants or {} do for _, c in S[i.leadsTo or ""] and S[i.leadsTo].choices or {} do a = a or tostring(c.title):find("do") ~= nil end end
	local goal = false; for _, x in v.ask or {} do if type(x) == "table" and tostring(x[1]):lower():find("do ?") or type(x) == "table" and tostring(x[1]):find("do") then goal = true end end; if type(v.ask) == "table" then for _, x in v.ask do if type(x) == "table" then for _, y in x do if type(y) == "table" and tostring(y[1]):find("do") then goal = true end end end end end
	if not goal then no(k .. " is never told what there is to do") end
	if not S["arm_" .. k] or not S["lrn_" .. k] then no(k .. " has no weapon or breathing page") end
	for _, will in { 0, 90 } do local G = { path = "beast", karma = 0, flags = { kin = k, lifeN = 5, will = will }, counters = {}, body = {}, storyFlow = { visited = {}, revealed = {}, choices = {} } }; pcall(Will.set, G, will)
		for _, p in v.ch do G.flags.storyStep = p[1]; local ok, L = pcall(Will.choices, G, S[p[1]]); if not ok then no("will " .. p[1] .. ": " .. tostring(L)) elseif will == 90 then for _, w in L do if w.leadsTo and w.leadsTo ~= "__return" and not S[w.leadsTo] then no("will " .. p[1] .. " leads nowhere") end end end end end
	-- what other people see
	local G = { path = "beast", flags = { kin = k }, storyFlow = { visited = {} } }; local sh = Kin.shape(G); if type(sh) ~= "table" and type(sh) ~= "string" then no(k .. " has no shape") end
	print(k, v.rarity, "chapters", #v.ch, "endings", ends)
end
-- 5. no wolf in a dragon's story: chapter words that call you one
for k, v in Kin.K do for _, p in v.ch do if S[p[1]].logText:lower():find("%f[%a]your pack%f[%A]") or S[p[1]].logText:find("Iron%-Tooth") then no(p[1] .. " thinks you're a wolf") end end end
print("chapters", n, "words", words, bad == 0 and "kin PASS" or "kin FAIL " .. bad)
if bad > 0 then require("@lune/process").exit(1) end
