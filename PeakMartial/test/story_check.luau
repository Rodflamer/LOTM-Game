-- test/story_check.luau: every chapter after install: dead ends, broken links, unlocked shortcuts at big decisions, raw writer notes. Run from PeakMartial/: lune run test/story_check.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local mods, children = {}, {}
local function inst(n) return { Name = n, IsA = function(_, c) return c == "ModuleScript" end } end
for _, n in { "XianCore", "XianArcs", "XianArcs2", "XianArcs3", "XianArcs7", "XianArcs8", "XianArcs9" } do table.insert(children, inst(n)) end
for _, f in fs.readDir("new") do local n = f:match("^(XianBeats%d+)%.luau$"); if n then table.insert(children, inst(n)) end end          -- part 61: the rewritten texts are checked as well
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

local acts, total, faults = {}, 0, {}
local function bad(kind, what) faults[kind] = faults[kind] or {}; table.insert(faults[kind], what) end
local P = env.require(inst("XianPower"))
local into = { a16_entry = true }          -- XianGame adds the road into Act 16 when the game starts
for id, s in STEPS do
	if type(id) == "string" and type(s) == "table" then
		total += 1
		local act = id:match("^a(%d+)_"); if act then acts[tonumber(act)] = (acts[tonumber(act)] or 0) + 1 end
		if s.nextStep then into[s.nextStep] = true; if not STEPS[s.nextStep] then bad("next step missing", id .. " > " .. s.nextStep) end end
		local road, n = {}, 0
		for _, c in s.choices or {} do
			if c.leadsTo then into[c.leadsTo] = true; if c.leadsTo ~= "__return" and not STEPS[c.leadsTo] then bad("choice leads nowhere", id .. " > " .. c.leadsTo) end end
			if c.major and c.lockFlag and c.leadsTo then road[c.leadsTo] = true; n += 1 end
			if type(c.title) ~= "string" or c.title == "" then bad("choice without a title", id) end
		end
		if #(s.choices or {}) == 0 and not s.nextStep and not s.route and not s.ending and not s.badEnding and not s.isVariantNode then bad("no way on", id) end
		if n >= 1 then
			for _, c in s.choices do if c.leadsTo and road[c.leadsTo] and not c.lockFlag then bad("shortcut past a locked road", id .. ": " .. c.title) end end
			for _, c in P.extra({ majorRealm = 99, flags = {}, karma = 0 }, s) do if road[c.leadsTo] then bad("shortcut past a locked road", id .. ": " .. c.title) end end
		end
		local t = type(s.logText) == "string" and s.logText or type(s.desc) == "string" and s.desc or ""
		if t == "" and id ~= "xian_path_reveal" and not s.route and not s.text then bad("no story text", id) end
		for _, p in { "Hub:", "Leads on:", "Dialogue:", "Excursion:", "TODO" } do if t:find(p, 1, true) then bad("writer's note in the story", id .. ": " .. t:sub(1, 80)) end end
		if s.act then for _, c in s.choices or {} do for _, k in { "title", "desc", "recap" } do local x = type(c[k]) == "string" and c[k]:lower() or ""; if x:find("the hub", 1, true) or x:find("excursion", 1, true) or x:find("the player", 1, true) then bad("writer's note in a choice", id .. ": " .. c[k]:sub(1, 80)) end end end end
		if t:find("This is a hub", 1, true) then bad("writer's note in the story", id .. ": " .. t:sub(1, 80)) end
	end
end
for id in STEPS do local a = type(id) == "string" and tonumber(id:match("^a(%d+)_") or ""); if a and a >= 16 and a <= 33 and not into[id] and not STEPS[id].retired then bad("late chapter nothing leads to", id) end end
local al = {}; for a = 16, 33 do if acts[a] then table.insert(al, a .. "=" .. acts[a]) else bad("act missing", tostring(a)) end end
print("chapters", total, "| by act", table.concat(al, " "))
local any = false
for k, l in faults do any = true; table.sort(l); print(k .. ": " .. #l); for i = 1, math.min(#l, 25) do print("   " .. l[i]) end end
print(any and "FAULTS" or "PASS")
-- part 66: a place with its own words for coming back uses them, in turn, and never says the chapter over again
do local n = 0; for id, s in STEPS do if type(s) == "table" and s.again then n += 1; local seen = {}; assert(s.id == id, id); for _, l in s.again do assert(type(l) == "string" and #l > 30 and not seen[l] and not (s.logText or ""):find(l, 1, true), id); seen[l] = true end end end; assert(n >= 13, "again " .. n); print("PASS 4 places with their own return", n) end
do local G = { flags = { againN = 3 } }; X.STEPS = STEPS; local st = STEPS.a17_hub; local seen = {}          -- the lines come in turn, then a plain welcome, and a place without its own words is cut short as before
	for i = 1, #st.again do X.cameBack(G, "a17_hub"); local t = X.backText(G, st, st.logText); assert(t == st.again[i], "turn " .. i); seen[t] = true end
	X.cameBack(G, "a17_hub"); local t = X.backText(G, st, st.logText); assert(#t > 5 and not seen[t] and #t < 200, t)
	local h = STEPS.a22_hub; local bare = { id = "bare_test", location = h.location, logText = h.logText }; STEPS.bare_test = bare; X.cameBack(G, "bare_test"); assert(#X.backText(G, bare, bare.logText) < #bare.logText); STEPS.bare_test = nil; print("PASS 5 coming back") end
do local Sc = env.require(inst("XianScene")); local G = { flags = {}, storyFlow = { choices = {} } }          -- part 67: next door is not a journey, and the drowned city isn't reached by road
	assert(Sc.nextDoor("stilt_salvage_camp", "black_water_basin") and Sc.nextDoor("black_water_basin", "sunken_architect_city") and not Sc.nextDoor("stilt_salvage_camp", "lanqiao_river_town"))
	assert(Sc.bridge(G, STEPS.a18_hub, STEPS.a18_bai_reading) == nil, "next door"); assert(Sc.bridge(G, STEPS.a17_exit, STEPS.a18_hub) ~= nil, "far")
	local t = Sc.bridge(G, STEPS.a17_hub, STEPS.a18_exit, "return"); assert(Sc.kind("sunken_architect_city") == "under" and type(t) == "string" and not t:find("stream uphill"), tostring(t)); print("PASS 6 next door") end
