-- test/gate_check.luau: realm gates of XianGates: who is stopped, who is not, and that nobody can be shut in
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
env.task = { delay = function() end, defer = function() end, spawn = function() end, wait = function() end }; env.Color3 = env.Color3 or { fromRGB = function() end }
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

local Ga = env.require(inst("XianGates"))
local function life(realm, path, v, f) return { path = path or "human", majorRealm = realm, minorRealm = 3, karma = 0, flags = f or {}, storyFlow = { visited = v or { crossroads = true }, choices = {} } } end
X.STEPS = STEPS; mods.XianStoryX = X
local last = 0
for a = 16, 32, 2 do
	local id, st = "a" .. a .. "_entry", STEPS["gate_" .. a]; assert(st and STEPS[id], id)
	assert(Ga.NEED[a] > last); last = Ga.NEED[a]
	local g = life(last - 1, nil, nil, { gateR = last - 1 }); assert(Ga.due(g, id, STEPS) == "gate_" .. a, "should stop " .. id)
	local c = st.choices[1]; assert(c.leadsTo == id and not c.gate(g)); assert(c.gateWhy(g):find("^Reach "), c.gateWhy(g)); assert(X.fallback(g, st) == nil, "the locked way must not fall open")
	local open = 0; for _, o in st.choices do if not o.gate or o.gate(g) then open += 1 end end; assert(open >= 2)
	g.flags.gateDry = true; assert(X.fallback(g, st) == nil, "still shut with nobody left to help")
	g.majorRealm = last; assert(c.gate(g) and Ga.due(g, id, STEPS) == nil and g.flags.gateR == last and not g.flags.gateDry)
	assert(Ga.due(life(0, "none"), id, STEPS) == nil, "a life with no path cannot break through"); assert(Ga.due(life(0, nil, { [id] = true }), id, STEPS) == nil, "been there")
	local h = life(last, nil, nil, { hard = true, gateR = last - 1 }); assert(Ga.due(h, id, STEPS), "hard asks one more")
	print(id, c.gateWhy(life(0, nil, nil, { gateR = last - 1 })), #st.logText)
end
local old = life(0); assert(Ga.due(old, "a32_entry", STEPS) and Ga.need(old, 32) == 2, "an old save is asked for one step at a time")
assert(Ga.due(life(0), "a17_entry", STEPS) == nil and Ga.due(life(0), "pm_after", STEPS) == nil)
do local g = life(0); g.flags.storyStep = "gate_16"; local id = STEPS.gate_saga.route(g); assert(STEPS[id] and id ~= "gate_16" and g.flags.arcReturn == "gate_16", tostring(id)); print("saga while waiting:", id)
	local n = 1; for i = 1, 400 do g.flags.storyStep = "gate_16"; if STEPS.gate_saga.route(g) == "gate_16" then break end; n += 1 end; assert(g.flags.gateDry); print("sagas until dry:", n) end
for id, s in STEPS do if type(s) == "table" and tostring(id):match("^gate_%d+$") then assert(#s.choices == 4 and s.life and s.logText:find("%S"), id) end end
print("PASS")
do local g = { path = "human", majorRealm = 0, minorRealm = 0, karma = 0, flags = {}, storyFlow = { visited = { crossroads = true }, choices = {} } }
	assert(Ga.due(g, "a16_entry", STEPS) == "gate_16" and g.flags.gateAt == 16); g.flags.storyStep = "cs_huo"; assert(STEPS.gate_sit.route(g) == "gate_16", "out of a side story you come back to the gate")
	g.arcClock = 99; assert(X.nextArc(g, "gate_sit") == nil and X.nextArc(g, "gate_saga") == nil, "no saga on the way to sitting down")
	g.storyFlow.visited.a15_x = true; g.storyFlow.visited.a14_hub = true; assert(Ga.due(g, "ongoing_cultivation", STEPS) == "gate_16", "a day of nothing"); assert(Ga.due(g, "crossroads", STEPS) == nil)
	do local h = { path = "human", majorRealm = 3, flags = { gateAt = 26, gateR = 6 }, storyFlow = { visited = { a16_entry = true, a19_hub = true }, choices = {} } }; assert(Ga.due(h, "a16_entry", STEPS) == "gate_26" and Ga.due(h, "a19_hub", STEPS) == "gate_26"); h.storyFlow.visited.a26_entry = true; assert(Ga.due(h, "a16_entry", STEPS) == nil and h.flags.gateAt == nil) end
	assert(not Ga.notice(g)); g.majorRealm = 2; assert(Ga.notice(g)); assert(Ga.due(g, "a16_entry", STEPS) == nil and g.flags.gateAt == nil); print("PASS 2") end
