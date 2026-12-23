-- first days, road stories, Will lines, feats, spots (part 61). Run from PeakMartial/: lune run test/days_test.luau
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



local Sp, D, W, Say, Sc = env.require(inst("XianSpots")), env.require(inst("XianDays")), env.require(inst("XianWill")), env.require(inst("XianWillS")), env.require(inst("XianScene"))
local bad = 0
local function fail(...) bad += 1; print("BAD", ...) end
print("day/road chapters", D.count, "feats locked", D.nFeats)
for id, s in STEPS do if type(s) == "table" and s.choices then for _, c in s.choices do if c.feat then print("  feat", id, c.title) end end end end
-- every Will line drives a real choice
local n = 0
for id, e in Say.SAY do local s = STEPS[id]; if not s then fail("no chapter", id) else local f = false; for _, c in s.choices do if tostring(c.title):gsub("^'", '"'):sub(1, #e[1]) == e[1] then f = true end end
	if not f then local t = {}; for _, c in s.choices do table.insert(t, c.title) end; fail("no choice", id, e[1], table.concat(t, " / ")) else n += 1 end end end
print("will lines matched", n)
for id in Sp.AT do if not STEPS[id] then fail("spot for no chapter", id) end end
local function newG(p, r) return { path = p, flags = {}, karma = 0, majorRealm = r or 0, minorRealm = 3, qi = 0, hpMax = 50, hp = 50, spiritStones = 100, insights = 0, will = 200, willXp = 200, personality = {}, deeds = {}, currentStep = "", history = {} } end
-- first days: wake -> days -> story
for k, f in D.FIRST do local G = newG("human"); for _, c in STEPS[k .. "_wake"].choices do
	local s, hops = STEPS[c.leadsTo], {}
	local id = c.leadsTo
	for _ = 1, 8 do s = STEPS[id]; if not s then fail(k, "broken", id); break end; if s.route then id = s.route(G); s = STEPS[id] end; table.insert(hops, id); if not tostring(id):match("^fd_") then break end; id = s.choices[1].leadsTo end
	print("  ", k, c.title:sub(1, 40), "->", table.concat(hops, " > ")) end end
-- road stories: how many of the big moves qualify, and each lead / arrival line
local journeys, ok1 = 0, 0
for id, s in STEPS do if type(s) == "table" and s.choices then for _, c in s.choices do if c.leadsTo and STEPS[c.leadsTo] then
	local G = newG("human"); G.flags.lifeN = 20; journeys += 1
	local ok, r = pcall(D.due, G, c.leadsTo, STEPS, id); if not ok then fail("due", id, r) elseif r then ok1 += 1; if ok1 % 60 == 1 then print("  road", id, ">", c.leadsTo, G.flags.rdLead, "|", D.on(G, STEPS[c.leadsTo])) end end
end end end end
print("journeys", journeys, "with a road story possible", ok1)
-- instants per chapter, sample wills
local cnt, thr = {}, 0
for _, id in { "nn_road", "hm_town", "a16_entry", "a17_entry", "crossroads", "hy_cages", "wv_loom", "dm_mercy" } do local s = STEPS[id]; if s then s.id = id; local G = newG("human", 1); G.currentStep = id; print("== " .. id)
	for _, i in X.instants(G, s) do print("   here:", i.title, i.go and "(opens)" or "") end end end
local shown = 0
for id, s in STEPS do if type(s) == "table" and s.choices and #s.choices > 0 and not tostring(id):match("^wl_") then s.id = s.id or id; shown += 1; if shown % 1500 == 0 then
	local G = newG("human", 3); G.currentStep = id; local ok, l = pcall(W.choices, G, s); if not ok then fail("will", id, l) else for _, c in l do print("  " .. id .. " [" .. tostring(c.wlKind) .. "] " .. c.title .. "\n      " .. tostring(c.recap or ""):sub(-170):gsub("\n", " ")) end end end end end
-- the arrow
local a = STEPS.wl_train_war_1 or {}; for _, id in { "wl_train_war_1", "wl_train_war_2", "wl_train_war_3" } do for _, c in (STEPS[id] or {}).choices or {} do if c.gate then print("gate", id, c.title, c.gate(newG("human", 0)), c.gateWhy(newG("human", 0)), c.gate(newG("human", 1))) end end end
print(bad == 0 and "PASS" or ("FAIL " .. bad))
