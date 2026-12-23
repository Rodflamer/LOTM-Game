-- easy power, promises, weights and the patience game (part 63). Run from PeakMartial/: lune run test/oath_check.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local mods, children = {}, {}
local function inst(n) return { Name = n, IsA = function(_, c) return c == "ModuleScript" end } end
for _, n in { "XianCore", "XianArcs", "XianArcs2", "XianArcs3", "XianArcs7", "XianArcs8", "XianArcs9" } do table.insert(children, inst(n)) end
local RS = { GetChildren = function() return children end, WaitForChild = function(_, n) return inst(n) end }
RS.XianPanels = inst("XianPanels")
setmetatable(RS, { __index = function(_, k) if type(k) == "string" and k:match("^Xian") then return inst(k) end; if type(k) == "string" and k:match("^Input") then return { Connect = function() end } end end })
local game_ = { GetService = function() return RS end, ReplicatedStorage = RS }
local env
local function load_(p) return luau.load(fs.readFile(p), { environment = env, debugName = p })() end
env = setmetatable({ script = { Parent = RS }, game = game_, require = function(i) if i.Name == "XianPanels" then return { count = function() end } end; if not mods[i.Name] then mods[i.Name] = load_("new/" .. i.Name .. ".luau") end return mods[i.Name] end, Color3 = { fromRGB = function() return {} end, new = function() return {} end }, Enum = setmetatable({}, { __index = function() return setmetatable({}, { __index = function() return {} end }) end }), Instance = {}, UDim = {new=function() return {} end}, UDim2 = {new=function() return {} end, fromScale=function() return {} end, fromOffset=function() return {} end}, Vector2 = {new=function() return {} end, zero={}}, Vector3 = {new=function() return {} end}, CFrame = {new=function() return {} end}, TweenInfo = {new=function() return {} end}, Random = {new=function() return {} end}, warn = warn, typeof = typeof }, { __index = getfenv and _G or nil })
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do env[k] = ({ math = math, string = string, table = table, pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, pcall = pcall, select = select, print = print, assert = assert, error = error, setmetatable = setmetatable, bit32 = bit32, os = os, utf8 = utf8 })[k] end
local X = load_("new/XianStoryX.luau")
local Core = env.require(inst("XianCore"))
local STEPS = {}
for _, f in require("./storyfiles")() do          -- every XianStory file, so no act can be left out
	local ok, m = pcall(load_, f)
	if ok and m.STEPS then for id, s in m.STEPS do s.id = s.id or id; STEPS[id] = s end else error("could not load " .. f .. ": " .. tostring(m)) end
end
local written = {}
for id, s in STEPS do for _, c in s.choices or {} do if c.leadsTo and c.leadsTo ~= "__return" and not STEPS[c.leadsTo] then written[id .. " > " .. c.leadsTo] = true end end end
X.install(STEPS)

local Random_ = { new = function(seed) local s = seed or 1; local R = {}; function R:NextNumber(a, b) s = (s * 1103515245 + 12345) % 2147483648; local x = (s // 8) / (2147483648 / 8); return a and a + (b - a) * x or x end; function R:NextInteger(a, b) return a + math.floor(self:NextNumber() * (b - a + 1)) end; return R end }
local bad = 0
local function ok(c, w) if not c then bad += 1; print("FAIL " .. w) end end
local O, W, L = env.require(inst("XianOaths")), env.require(inst("XianWill")), env.require(inst("XianLoad"))
local function newG(e) return { path = "human", flags = { lifeN = 5 }, karma = 0, majorRealm = 1, minorRealm = 3, qi = 0, hpMax = 50, hp = 50, spiritStones = 100, deeds = {}, body = { endurance = e or 1 }, storyFlow = { visited = {}, choices = {} }, world = {} } end
-- chapters: all there, all lead back, no text used twice
local seen, n = {}, 0
for id, s in STEPS do if type(s) == "table" and s.oath then n += 1; ok(#s.logText > 400 and #s.choices >= 2, "text " .. id); ok(not seen[s.logText], "twice " .. id); seen[s.logText] = true
	for _, c in s.choices do ok(c.leadsTo == "__return" and O.GAIN[c.oath == "give" and "keep" or c.oath] ~= nil, "choice " .. id); ok(not seen[c.recap] and #c.recap > 60, "recap " .. id); seen[c.recap] = true; ok(c.oath == "give" or not seen[c.title], "title twice " .. c.title); seen[c.title] = true end end end
ok(n == #O.TEMPT + 2 * #O.WORD and n == O.count, "count " .. n)
-- a long life: what comes, how often, and whether each promise comes back
local roads = {}; for id, s in STEPS do if type(s) == "table" and s.logText and s.location and not s.arcTitle and not tostring(id):match("^wl_") then table.insert(roads, id) end end; table.sort(roads)
for _, how in { "good", "bad" } do
	local G, met, last, open = newG(), 0, -9, 0; local w0 = W.get(G).s; local r = 7
	for i = 1, 1200 do r = (r * 1103515245 + 12345) % 2147483648; G.flags.lifeN += 1; G.flags.arcReturn = nil; local at = roads[r % #roads + 1]; G.flags.storyLocation = STEPS[at].location
		local id = O.due(G, at, STEPS)
		if id then ok(STEPS[id] ~= nil, "no chapter " .. tostring(id)); ok(G.flags.lifeN - last >= 6, "too soon"); last = G.flags.lifeN; met += 1; STEPS[id].route(G); ok(STEPS[id].location == STEPS[at].location, "place")
			ok(#W.choices(G, STEPS[id]) == 0, "no Will choice in " .. id)
			local c = STEPS[id].choices[how == "good" and 1 or id:match("_%l+$") and #STEPS[id].choices]; if how == "bad" and id:match("^wl_pr_%l+$") then c = STEPS[id].choices[1] end
			ok(X.allowed(G, c, STEPS[id]) == true, "allowed " .. id); local b = W.get(G).s; W.onChoice(G, c, STEPS[id], { addLog = function() end }); local d = W.get(G).s - b
			ok(c.oath == "give" and d == 0 or c.oath ~= "give" and (d == O.GAIN[c.oath] or W.get(G).s == 0), ("will %s %d"):format(id, d)) end end
	local s = O.get(G); print(how, "scenes met", met, "kept", s.kept, "broken", s.broke, "refused", s.no, "taken", s.took, "Will", W.get(G).s - w0)
	ok(met == n, how .. ": met " .. met .. " of " .. n); ok(s.open == nil and s.kept + s.broke == #O.WORD, "promises")
end
do local G = newG(); G.flags.oaths = { open = { key = "gone" } }; ok(O.get(G).open == nil, "a promise that no longer exists") end
-- weights: slower Qi, Will by the press, a cap for the day, and only for those who can carry them
do local G = newG(1); ok(not L.wear(G, "star") and L.wear(G, "sand"), "can"); local a = 0; for _ = 1, 500 do a += L.press(G) end; ok(a == L.BY.sand.cap, "cap " .. a); G.body.endurance = 30; L.wear(G, "star"); local b = 0; for _ = 1, 900 do b += L.press(G) end; ok(a + b == L.BY.star.cap, "one day " .. a + b)
	G.flags.load.day -= 1; ok(L.get(G).got == 0, "new day"); L.wear(G, nil); ok(L.press(G) == 0 and L.mult(G) == 1, "off")
	for _, x in L.LIST do local g = newG(40); g.body.qiAffinity, g.body.spiritRes, g.meridians = 60, 60, 20; local m0 = Core.breakdown(g, {}); local s0 = Core.speed(g, m0); L.wear(g, x.id); local m1 = Core.breakdown(g, {}); local s1 = Core.speed(g, m1); print(x.name, ("Qi speed x%.2f"):format(s1 / s0)); ok(math.abs(s1 / s0 - x.qi) < 0.03, "speed " .. x.id) end end
-- the pond: somebody watching the shine with a human delay catches them, somebody impatient doesn't
do local K = env.require(inst("XianMarketRules")); for _, e in { 1, 30 } do for _, who in { { "slow, 0.7 s", 0.7 }, { "very slow, 1.1 s", 1.1 } } do local w = 0; for i = 1, 600 do local r = Random_.new(i); for k = 1, 3 do local q = K.pond(newG(e), k, r); if who[2] + r:NextNumber(-0.2, 0.2) < q.rest then w += 1 end; ok(#q.turns >= k, "turns") end end; print(("pond, endurance %d, %s: %.1f of 3"):format(e, who[1], w / 600)); if who[2] == 0.7 then ok(w / 600 > 2.7, "pond fair") end end end
	ok(K.pondWill(3, true) == 3 and K.pondWill(3, false) == 0, "pond will") end
-- hard mode, both ways in
do local G = newG(); for _, w in { "pm_pro_white", "pm_pro_white_door", "pm_pro_white_tub" } do local c; for _, x in STEPS[w].choices do if x.leadsTo == "pm_pro_ask_hard" then c = x end end; ok(c, "ask for it in " .. w) end; local a = STEPS.pm_pro_ask_hard; ok(a.logText:find("Qi x0.6", 1, true), "told first"); X.apply(G, a.choices[1].fx); ok(G.flags.hard == true, "hard on"); ok(a.choices[2].fx == nil and STEPS[a.choices[2].leadsTo], "way back")
	local G2 = newG(); G2.flags.ridMax = 7; local id, k = "pm_pro_refund", 0; while id ~= "pm_pro_rid_angry" and k < 20 do k += 1; id = STEPS[id].choices[1].leadsTo; local r = STEPS[id].route; id = r and r(G2) or id end; print("rude tries before hard mode", k); ok(id == "pm_pro_rid_angry", "rude road") end
print(bad == 0 and "oath_check PASS" or ("oath_check: " .. bad .. " failed")); if bad > 0 then require("@lune/process").exit(1) end
