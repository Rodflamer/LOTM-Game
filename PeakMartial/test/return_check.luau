-- shares its set-up with story_check.luau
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
mods.XianStoryX = X
-- test/return_check.luau: a side trip inside a side story still finds its way back out (part 52). Run from PeakMartial/: lune run test/return_check.luau
local G = { flags = {}, storyFlow = { visited = {}, choices = {} } }
local arc, main = { id = "x", arcTitle = "A" }, STEPS.world_crisis_1
G.flags.arcReturn = "M"; X.setRet(G, arc, "A1"); X.setRet(G, arc, "A2")
assert(X.popRet(G) == "A2" and X.popRet(G) == "A1" and X.popRet(G) == "M" and X.popRet(G) == nil and G.flags.retStack == nil, "nesting")
G.flags.arcReturn = "old"; X.setRet(G, main, "N"); assert(X.popRet(G) == "N" and X.popRet(G) == nil, "stale return kept on the main road")
G.flags.mainAt = "world_crisis_1"; G.storyFlow.visited.world_crisis_1 = true; assert(X.mainNext(G, STEPS) == "world_crisis_response", tostring(X.mainNext(G, STEPS)))
assert(STEPS.og_after.route(G) == nil and STEPS.ongoing_cultivation.route(G) == "og_after"); G.storyFlow.visited.crossroads = true
assert(STEPS.og_after.route(G) == "world_crisis_response" and STEPS.ongoing_cultivation.route(G) == nil); G.storyFlow.visited.epilogue = true; assert(STEPS.og_after.route(G) == "ongoing_world")
local dead, n = {}, 0
for id, s in STEPS do if type(s) == "table" and not s.arcTitle and not s.detour and not s.arrival and #(s.choices or {}) > 0 and id ~= "gen_scene" then
	n += 1; local g = { flags = { mainAt = id }, storyFlow = { visited = { [id] = true }, choices = {} } }; if not X.mainNext(g, STEPS) then table.insert(dead, id) end end end
print("main chapters", n, "with no way on of their own:", #dead, table.concat(dead, " "):sub(1, 900)); print("PASS")
-- part 53: detours are not the main road; a chapter seen again is short
local d for id, s in STEPS do if type(s) == "table" and s.detour and not s.arcTitle and not s.braid then d = s break end end
local g = { flags = { arcReturn = "seventh_cultivator", mainAt = "council_assembly_2" }, storyFlow = { visited = {}, choices = {} } }; X.setRet(g, d, "x"); assert(X.popRet(g) == "x" and X.popRet(g) == "seventh_cultivator", "detour lost the main road"); assert(X.mainNext(g, STEPS) == "seventh_cultivator")
local hub = STEPS.a17_hub.logText; local sh = X.short(hub, "a17_hub", 3); assert(#sh < #hub and #sh > 60, sh); print("SHORT HUB", sh); print("PASS 2")
for _, id in { "a16_baifeng_water", "ongoing_cultivation", "bt_war", "a33_hub", "crossroads" } do local t = STEPS[id].logText or STEPS[id].desc; local s = X.short(t, id, 1); assert(#s < 760 and #s > 20, id .. " " .. #s); print(id, #t, #s, (s:gsub("\n+", " / "):sub(1, 330))) end
do local longest, at = 0, nil; for id, s in STEPS do if type(s) == "table" and type(s.logText or s.desc) == "string" then local ok, r = pcall(X.short, s.logText or s.desc, id, 2); assert(ok, tostring(id) .. " " .. tostring(r)); if #r > longest then longest, at = #r, id end end end; print("PASS 3 longest", longest, at) end
do local g = { karma = 0, flags = {}, storyFlow = { visited = { a33_end_seek = true, a33_exit = true }, choices = {} } }
	assert(STEPS.ongoing_cultivation.route(g) == "pm_after", "after the last act"); assert(STEPS.pm_after.logText:find("another door", 1, true)); STEPS.pm_after.route(g); assert(STEPS.pm_after.logText:find("^It rains")); assert(STEPS.og_after.route(g) == "pm_after")
	assert(STEPS.ongoing_cultivation.route({ flags = {}, storyFlow = { visited = { crossroads = true } } }) == nil); for _, c in STEPS.pm_after.choices do print("  after:", c.title, c.leadsTo) end; print("PASS 4") end
