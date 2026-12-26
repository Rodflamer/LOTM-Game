-- keepsakes, nights on the road and daily life (XianThreads): lune run test/threads.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. [==[
mods.XianData = load_("src/XianData.luau")
return { S = STEPS, X = X, req = function(n) return env.require(inst(n)) end } ]==]
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local W = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local S, T, X = W.S, W.req("XianThreads"), W.X
local bad, n = 0, 0
local function no(m) bad += 1; print("FAIL " .. m) end
local BAN = { "wine", "beer", "drunk", "gambl", "wager", "execut", "hanged", "tobacco", "not just" }
local seen = {}
local function chk(w, t)
	n += 1
	if seen[t] then no(w .. " said twice: " .. t:sub(1, 50)) end; seen[t] = true
	if t:find("[\128-\255]") then no(w .. " not ascii") end
	if select(2, t:gsub('"', "")) % 2 ~= 0 then no(w .. " odd quotes: " .. t:sub(1, 60)) end
	if t:find("%*") or t:find("  ") then no(w .. " stars or double space") end
	for _, b in BAN do if t:lower():find("%f[%a]" .. b) then no(w .. " says " .. b) end end
end
for _, x in T.THINGS do for i, l in x[3] do chk(x[1] .. i, l) end; chk(x[1] .. " last", x[4])
	local id, part = x[2]:match("^[vc]:([^|]+)|?(.*)$")
	if id then if not S[id] then no("no chapter " .. id) elseif part ~= "" then local ok; for _, c in S[id].choices do if tostring(c.title):find(part, 1, true) then ok = true end end; if not ok then no(x[1] .. ": no choice '" .. part .. "' in " .. id) end end end end
for _, k in T.NIGHTS do chk(k[1], k[4]); for _, m in k[5] do chk(k[1] .. " m", m[2])
		local id, part = tostring(m[1]):match("^[vc]:([^|]+)|?(.*)$")
		if id then if not S[id] then no("no chapter " .. id) elseif part ~= "" then local ok; for _, c in S[id].choices do if tostring(c.title):find(part, 1, true) then ok = true end end; if not ok then no(k[1] .. ": no choice '" .. part .. "' in " .. id) end end end end
	for _, c in k[6] do chk(k[1] .. " c", c[2]) end
	local s = S["nt_" .. k[1]]; if not s or #s.choices < 3 or #s.choices > 5 then no("night " .. k[1] .. " has " .. (s and #s.choices or 0)) end
	for _, c in s.choices do if c.how or c.filler or c.leadsTo ~= "rd_go" then no("padded: " .. c.title) end end end
for k, l in T.LIFE do for w, t in l do for i, s in t do chk(k .. w .. i, s) end end end
for id in T.PUT do if not S[id].logText:find(T.PUT[id], 1, true) then no("nowhere to put it in " .. id) end end
-- walk the long road in order, act by act, with side stories between
local order = {}
for id, s in S do local a = tonumber(tostring(id):match("^a(%d+)_")) or s.act; if a and not s.arcTitle and s.location and not tostring(id):match("_way") then table.insert(order, { a, id }) end end
table.sort(order, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end; return a[2] < b[2] end)
local nights, lines, said, kinds = {}, 0, {}, {}
local G = { path = "human", karma = 5, majorRealm = 1, flags = { lifeN = 10 }, storyFlow = { visited = { road_day1 = true, stonegate_dao_merchant = true, cxw_kin2 = true }, choices = { village_hall = { title = "Take the last book, to give back to them" } } }, abode = { level = 1 }, weapon = { name = "Old Spear" }, forest = { pets = {} } }
for i = 2, #order do
	local from, to = order[i - 1][2], order[i][2]
	G.flags.lifeN += 1; G.storyFlow.visited[to] = true
	if i % 30 == 0 then G.majorRealm += 1 elseif i % 30 == 10 then G.abode.level = math.min(10, G.abode.level + 1) elseif i % 47 == 20 then G.weapon = { name = "Sword " .. i } elseif i % 97 == 5 then G.forest.pets.hare = {} end
	local d = T.due(G, to, S, from, i % 3 == 0)
	if d then table.insert(nights, order[i][1] .. ":" .. d); G.flags[d .. "_" .. (i % 3 + 1)] = true; G.flags.rdTo = nil end
	local ok, l = pcall(T.step, G, from, to, S)
	if not ok then no("step " .. to .. ": " .. tostring(l)) elseif l then lines += 1; if said[l] then no("again: " .. l) end; said[l] = true; if l:find("{") then no("hole: " .. l) end end
	for _, st in { S[to] } do local okk, r = pcall(X.text, G, st); if not okk then no("text " .. to .. ": " .. tostring(r)) elseif l and not r:find(l, 1, true) then no("line not shown at " .. to) end end
end
print(#order, "chapters", #nights, "nights", lines, "lines"); print(table.concat(nights, "  "))
-- the seams: each one is a real step in the story, gets its own night, and the last is the last
do
	local g = { path = "human", karma = 5, flags = { lifeN = 1 }, storyFlow = { visited = { road_day1 = true }, choices = {} } }
	local got = {}
	for _, p in { { "stonegate_departure_baifeng", "eastern_road_day1" }, { "eastern_road_village", "eastern_road_day2" }, { "a16_exit", "a17_entry" }, { "a21_exit", "a22_entry" }, { "a22_exit", "a23_entry" }, { "a23_exit", "a24_entry" }, { "pm_rest_a31_scene", "a32_entry" } } do
		local real; for _, c in S[p[1]].choices do if c.leadsTo == p[2] then real = true end end; if not real then no("no such step " .. p[1] .. " > " .. p[2]) end
		g.flags.lifeN += 4; local d = T.due(g, p[2], S, p[1], false); table.insert(got, tostring(d)); if not d then no("no night at " .. p[2]) end
		if p[2] == "a24_entry" and not (d == "nt_birthday" or d == "nt_map" or d == "nt_list") then no("trees on the glass: " .. tostring(d)) end
		if p[2] == "a32_entry" and d ~= "nt_last" then no("not the last night") end
	end
	print("seams", table.concat(got, " "))
	if T.due({ flags = { lifeN = 50 }, storyFlow = { visited = { road_day1 = true } } }, "stonegate_departure", S, "stonegate_hub", false) then no("a camp inside Stonegate") end
end
-- the rest come when a side story hands you back to an act's own resting place
for a = 18, 32 do local id = "a" .. a .. "_hub"; if S[id] then G.flags.lifeN += 8; local d = T.due(G, id, S, "gen_scene", true)
	if d then table.insert(nights, a .. ":" .. d); G.flags[d .. "_1"] = true; local ok = d == "nt_birthday" or d == "nt_map" or d == "nt_list"; if (a == 18 or a == 23 or a == 24 or a == 28 or a == 32) and not ok then no("trees in act " .. a) end end end end
if T.due({ path = "human", flags = { lifeN = 99 }, storyFlow = { visited = { road_day1 = true } } }, "a24_relic_shrine", S, "hv_note", true) then no("a camp in the middle of a scene") end
print(#nights, table.concat(nights, "  "))
if #nights < 6 then no("too few nights") end
local b, best = T.bond(G); print("bond", b.riv, b.shan, b.feng, best); print(T.last(G))
local t = X.text(G, S.a33_exit); if not t:find(T.last(G), 1, true) then no("the last chapter forgot") end
print(X.text(G, S.nt_last):sub(-420))
-- a life with nothing in it stays quiet
local E = { path = "beast", karma = 0, flags = {}, storyFlow = { visited = {}, choices = {} } }
if T.last(E) or T.due(E, "a17_entry", S, "bt_wake", true) and false or T.step(E, "bt_rank", "crossroads", S) then no("empty life spoke") end
-- a dead friend doesn't sit by the fire
local D = { path = "human", flags = { lifeN = 99, voiceKilled = { Vesh = true } }, storyFlow = { visited = { road_day1 = true } } }
local EARLY = { nt_bags = true, nt_watch = true, nt_boots = true, nt_aunt = true }
for i = 2, #order do local d = T.due(D, order[i][2], S, order[i - 1][2], true); if EARLY[d or ""] then no("the dead came to supper") break end end
for _, k in T.NIGHTS do if k[2] >= 16 then local t = k[4]; for _, m in k[5] do t ..= m[2] end; for _, c in k[6] do t ..= c[1] .. c[2]; if c[5] then no(k[1] .. " still counts friends") end end          -- part 79
	for _, w in { "Halden", "Vesh", "Yezi", "Shan", "Riv", "Bai Feng" } do if t:find("%f[%w]" .. w .. "%f[%W]") then no("night " .. k[1] .. " names " .. w) end end end end
do local g = { path = "human", flags = { lifeN = 9, voiceKilled = { Teng = true } }, storyFlow = { visited = {} } }; if T.due(g, "a32_entry", S, "a31_exit", false) then no("Teng is dead") end end
for _, a in { "a17_entry", "a22_entry", "a32_entry", "eastern_road_day2" } do for i = 1, 6 do local l = T.on({ flags = { ntN = i, ntSeam = i % 2 == 0 or nil } }, S[a]); if l:find("{") or l:find("  ") then no("on: " .. l) end; if i < 3 then print(a, l) end end end
print(n, "pieces of text", bad == 0 and "PASS" or bad .. " FAIL")
if bad > 0 then require("@lune/process").exit(1) end
