-- past lives (XianPast): dies in every kind of way, is born again, and reads what the world makes of it: lune run test/past.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. [==[
return { S = STEPS, X = X, req = function(n) return env.require(inst(n)) end } ]==]
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local W = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local S, P = W.S, W.req("XianPast")
local bad, n = 0, 0
local function no(m) bad += 1; print("FAIL " .. m) end
local BAN = { "wine", "beer", "drunk", "gambl", "wager", "execut", "hanged", "tobacco", "not just" }
local seen, words = {}, 0
local function chk(w, t)
	n += 1; words += select(2, t:gsub("%S+", ""))
	if seen[t] then no(w .. " said twice: " .. t:sub(1, 50)) end; seen[t] = true
	if t:find("[\128-\255]") then no(w .. " not ascii") end
	if select(2, t:gsub('"', "")) % 2 ~= 0 then no(w .. " odd quotes: " .. t:sub(1, 60)) end
	if t:find("%*") or t:find("  ") then no(w .. " stars or double space") end
	for _, b in BAN do if t:lower():find("%f[%a]" .. b) then no(w .. " says " .. b) end end
end
for k, t in P.MEM do chk("mem " .. k, t) end
for k, w in P.WHITE do chk(k, w[2]); for _, c in w[3] do chk(k .. " choice", c[2]) end end
for k, l in P.ROAD do for _, r in l do chk(k .. r[1], r[3]); for _, c in r[4] do chk(k .. r[1] .. " choice", c[2]) end end end
for _, t in { "FALLS", "DOORS", "YIELD", "WHY", "LINES" } do for k, x in P[t] do chk(t .. k, x) end end
for k, l in P.ON do for i, x in l do chk("on " .. k .. i, x) end end
for _, k in { "WHEEL", "WRECK", "WRECK33", "AFTER", "LIFTED" } do chk(k, P[k]) end
-- every way on goes somewhere
for id, s in S do if tostring(id):match("^rb_") or id == "a33_end_wreck" then
	if s.ending ~= nil and type(s.ending) ~= "string" then no(id .. ": an ending needs its name, or the page won't draw") end
	for _, c in s.choices or {} do if c.gate and not c.hidden and not c.gateWhy then no(id .. " shows a shut door and doesn't say why: " .. c.title) end end
	if #(s.choices or {}) == 0 and not s.route then no(id .. " has no way on") end
	for _, c in s.choices or {} do if not S[c.leadsTo] then no(id .. " leads nowhere: " .. tostring(c.leadsTo)) end end
end end
-- lives
local function life(o) return { path = o.path or "human", karma = o.karma or 0, majorRealm = 3, deeds = o.deeds or {}, reincarnations = 1, flags = o.flags or {}, storyFlow = { visited = o.v or { crossroads = true }, revealed = {}, choices = {} } } end
local function die(G, nirv, path, half)
	local keep = {}; P.close(G, keep); keep.storyStep = keep.storyStep or "enter_world"; G.flags = keep; G.storyFlow = { visited = {}, revealed = {} }; G.karma = math.floor(G.karma / 2)
	if nirv then P.burn(G); G.path = "none" end; if path then G.path = path end
	return G.flags.storyStep
end
local function read(G) local id = G.flags.storyStep; local s = S[id]; if not s then no("no chapter " .. tostring(id)) return "" end; local t = P.text(G, s, s.logText) or s.logText; if t:find("{", 1, true) then no("unfilled in " .. id) end; if t ~= (P.text(G, s, s.logText) or s.logText) then no("changes when read twice: " .. id) end return t, s end
local function expect(name, G, id, nirv, path)
	local got = die(G, nirv, path); if got ~= id then no(name .. ": began at " .. tostring(got) .. ", not " .. id) end
	local t = read(G); for _, x in { "enter_world", "op_fall" } do if P.text(G, S[x], S[x].logText) == nil then no(name .. ": " .. x .. " has forgotten") end end
	return t
end
local v33 = { crossroads = true, a33_end_tend = true, a33_exit = true, epilogue = true }
local a = expect("kind", life { karma = 120, v = v33, deeds = { mercy = 20 } }, "rb_friend1", false, "beast"); if not a:find("twigs", 1, true) or not a:find("let people off", 1, true) or not a:find("different coat", 1, true) then no("kind life is not remembered") end
local b = expect("cruel", life { karma = -200, flags = { voiceKilled = { ["the innkeeper"] = true, Shan = true } } }, "rb_hate1", false, "human"); if not b:find("Shan", 1, true) or not b:find("The same again", 1, true) then no("cruel life is not remembered") end
expect("ordinary", life {}, "rb_known1"); expect("burned kind", life { karma = 120, v = v33 }, "rb_nv_friend", true); expect("burned cruel", life { karma = -200 }, "rb_nv_hate", true); expect("burned ordinary", life {}, "rb_nv_known", true)
-- the end of the world: hard goes with you, and can be put down
local G = life { karma = -100, flags = { hard = true, pro_asked_hard = true } }
if not P.docile then no("docile") end
local mv; for _, c in S.evil_formation_power.choices do if c.leadsTo == "rb_wreck" then mv = c end end
local kn; for _, c in S.a33_decision.choices do if c.leadsTo == "a33_end_wreck" then kn = c end end
if not mv or not kn then no("the world can't be ended") else
	if not mv.gate(G) or mv.gate(life {}) or not kn.gate(G) or kn.gate(life {}) then no("the wrong people can end the world") end
	S.rb_after.route(G); S.rb_after.route(G); if P.lives(G).wrecks ~= 1 or not P.docile(G) then no("ending it did not count once") end
	if mv.gate(G) then no("it can be ended twice in a life") end
	G.storyFlow.visited.rb_wreck = true
	if S.rb_on.route(G) ~= "rb_yield_r" or G.flags.rdTo ~= "abyss_signal" then no("no offer after the end") end; if S.rb_on.route(G) ~= "abyss_signal" then no("no way back after the end") end
end
expect("wrecker", G, "rb_fear1"); if G.flags.hard ~= true or not P.offer(G) then no("hard should come with you, with a way out") end
local function open(G, id) local o = {}; for _, c in S[id].choices do if not c.gate or c.gate(G) then o[c.leadsTo] = true end end return o end
if not open(G, "rb_fear1").rb_yield_w then no("no offer in the white room") end
S.rb_lifted_w.route(G); if G.flags.hard then no("hard was not lifted") end; if open(G, "rb_fear1").rb_yield_w then no("offered twice") end
expect("burned wrecker", (function() local g = life { karma = -100, flags = { wrecked = true } } return g end)(), "rb_nv_fear", true)
local H = life { karma = -200, flags = { hard = true } }; die(H); if not H.flags.hard or P.offer(H) or open(H, "rb_hate1").rb_yield_w then no("a hated player was let off") end
local K = life { karma = 160, v = v33, flags = { hard = true } }; die(K); if not P.offer(K) then no("a kind hard life earned nothing") end
-- eight lives running: nobody says the same thing twice until they've run out
local L, said = life { karma = 0 }, {}
for i = 1, 3 do local id = die(L, false, i % 2 == 0 and "beast" or "human"); if said[id] then no("white room repeats: " .. id) end; said[id] = true; local t = read(L); for q in t:gmatch('"The same again,"') do if said.same then no("memory repeats") end; said.same = true end; L.storyFlow.visited.crossroads = true end
-- the road: walk a long way, and see that each scene comes once, spread out
-- two chapters of the main story with a real road between them, both ways
local Sc, Se = W.req("XianScene"), W.req("XianSense")
local PA, PB, pairsN = nil, nil, 0
do
	local function main(s) return s.act and s.location and s.location ~= "void" and not (s.opening or s.way or s.ending or s.arcTitle or s.crossroads or s.npc or s.life or s.skipDetour or s.arrival or s.returning or s.wound or s.gateAct or s.isVariantNode or s.badEnding or s.route) and Se.calm(s) end
	local l = {}; for id, s in S do if main(s) then table.insert(l, id) end end; table.sort(l)
	for _, x in l do for _, c in S[x].choices or {} do local y = S[c.leadsTo]; if y and main(y) and Sc.placeName(S[x].location) ~= Sc.placeName(y.location) and not Sc.nextDoor(S[x].location, y.location) then pairsN += 1; PA, PB = PA or x, PB or c.leadsTo end end end
	print("calm chapters", #l, "roads where it can happen", pairsN, PA, PB); if pairsN < 5 then no("too few places for the world to speak") end
end
for tone, o in { friend = { karma = 200, v = v33 }, hate = { karma = -200 }, known = {}, fear = { karma = -90, flags = { wrecked = true } }, nv = {} } do
	local g = life(o); die(g, tone == "nv"); g.storyFlow.visited.crossroads = true; local got, at = 0, {}
	local A, B = PA, PB
	for i = 1, 160 do g.flags.lifeN = i; local x = P.due(g, i % 2 == 0 and A or B, S, i % 2 == 0 and B or A); if x then got += 1; table.insert(at, i); if not S[x] then no("no " .. x) end; P.on(g, S[A]); if not x:match("^rb_" .. tone) then no(tone .. " met " .. x) end end end
	if got ~= #P.ROAD[tone] then no(tone .. " saw " .. got .. " scenes between " .. A .. " and " .. B) end; print(tone, got, table.concat(at, " "))
	if (P.line(g) ~= nil or P.docile(g)) ~= (tone == "fear") then no("the wrong world is afraid: " .. tone) end
end
if P.text(life {}, S.enter_world, "x") then no("a first life remembers") end
print("texts", n, "words", words, bad == 0 and "past PASS" or "past FAIL " .. bad)
