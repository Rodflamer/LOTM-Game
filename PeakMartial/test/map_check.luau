-- test/map_check.luau: the Story map. No scene hangs from the trunk by itself, no branch stops dead, and what you lived is all there
-- test/peek.luau (print chapters: lune run test/peek.luau id id ...); was: every chapter after install: dead ends, broken links, unlocked shortcuts at big decisions, raw writer notes. Run from PeakMartial/: lune run test/story_check.luau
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
local STEPS, VAR = {}, {}
for _, f in require("./storyfiles")() do          -- every XianStory file, so no act can be left out
	local ok, m = pcall(load_, f)
	if ok and m.VARIANTS then for k,v in m.VARIANTS do VAR[k]=v end end if ok and m.STEPS then for id, s in m.STEPS do s.id = s.id or id; STEPS[id] = s end else error("could not load " .. f .. ": " .. tostring(m)) end
end
local written = {}
for id, s in STEPS do for _, c in s.choices or {} do if c.leadsTo and c.leadsTo ~= "__return" and not STEPS[c.leadsTo] then written[id .. " > " .. c.leadsTo] = true end end end
X.install(STEPS)
X.VARIANTS=VAR pcall(function() env.require(inst("XianOrigins")).apply(VAR) end)



local src=fs.readFile("new/XianFlow.luau") local a_,b_=src:find("local DX, DY",1,true),src:find("-- ───────────────────────────── screen",1,true)
local e2=src:find("function F.brief",1,true)
local F=luau.load("local RS=game.ReplicatedStorage local F={} local PAL=table.create(14,1)\n"..src:sub(a_,e2-1).."\nreturn F",{environment=env})()
print("variants", X.VARIANTS ~= nil, "arcs", X.arcs and #(X.arcs.list or {}))

local function load_check(m, S, name)
	local bad = {}
	for _, k in m.at.enter_world.kids do if #k.kids == 0 and #k.outs == 0 and #k.backs == 0 and #k.chain == 0 and k.tail == 0 then table.insert(bad, k.id) end end
	for _, k in m.nodes do if not k.parent and k ~= m.at.pregame then table.insert(bad, "loose:" .. k.id) end end
	local n, p = 0, 0 for _ in S do n += 1 end for _ in m.at do p += 1 end
	assert(n == p, name .. ": some chapters are not on the map")
	assert(#m.at.enter_world.kids <= 80, name .. ": " .. #m.at.enter_world.kids .. " roads leave the start")
	assert(#bad == 0, name .. ": " .. table.concat(bad, " "))
end
for _, kind in { "human", "beast", "none", "demon", "architect", "weaver" } do for _, all in { false, true } do
	local S, A = F.view(STEPS, VAR, F.arcs(X), { mode = "all", all = all, seen = {}, here = "enter_world", kind = kind })
	load_check(F.layout(S, VAR, A), S, kind)
end end
-- a played life
math.randomseed(7)
local seen, jumps, cur, route = {}, {}, "enter_world", {}
for id in { pregame = 1, op_fall = 1 } do seen[id] = true end
local path = { "enter_world", "op_fall", "op_land_nn", "nn_wake", "fd_nn_1" }
for i, id in path do seen[id] = true if i > 1 then table.insert(jumps, { path[i-1], id }) end end
cur = "outskirts_wander" if STEPS[cur] then table.insert(jumps, { "fd_nn_1", cur }) end
local wan = { "arm_road", "lrn_road", "elm_storm", "nt_salt", "nt_map", "rd_toll_1", "rd_salt_1", "arr_waystone", "ret_need", "rb_nv_slip" }
for i = 1, 90 do seen[cur] = true
	local o = {} for _, e in F.edges(STEPS, VAR, cur) do if not seen[e.to] and not STEPS[e.to].arcTitle and not STEPS[e.to].route and not STEPS[e.to].ending and not STEPS[e.to].badEnding and not e.to:match("_end") then table.insert(o, e.to) end end
	if #o == 0 then local c = {} for id in seen do for _, e in F.edges(STEPS, VAR, id) do local t = STEPS[e.to] if not seen[e.to] and not t.arcTitle and not t.route and not t.ending and not t.badEnding and not e.to:match("_end") then table.insert(c, e.to) end end end if #c == 0 then break end table.sort(c) local nx = c[math.random(#c)] table.insert(jumps, { cur, nx }) cur = nx continue end
	local nx = o[math.random(#o)]
	if i % 8 == 0 and #wan > 0 then local w = table.remove(wan, 1) if STEPS[w] then seen[w] = true table.insert(jumps, { cur, w }) table.insert(jumps, { w, nx }) end end
	cur = nx end
local exits = {} for _, j in jumps do if not (STEPS[j[2]].road or STEPS[j[2]].root or STEPS[j[2]].arrival) then table.insert(exits, j) end end local ns = 0 for _ in seen do ns += 1 end print("lived", ns, "at", cur)

for _, md in { "road", "all" } do
	local S, A = F.view(STEPS, VAR, F.arcs(X), { mode = md, seen = seen, here = cur, kind = "none" }); local m = F.layout(S, VAR, A, jumps)
	for id in seen do assert(m.at[id], "a chapter you lived is not on the map: " .. id) end
	for i = 1, #jumps do local j = jumps[i]; if (STEPS[j[2]].road or STEPS[j[2]].root) and STEPS[j[2]] then local ok = false; for _, e in m.out[j[1]] do if e.to == j[2] then ok = true end end; assert(ok, j[2] .. " is not hung where it happened") end end
end
-- a real life of 289 chapters, played in the game on 2026-12-27
local L = require("@lune/serde").decode("json", require("@lune/fs").readFile("test/map_life.json"))
local was = {} for _, id in L.log do was[id] = true end
for _, md in { "road", "all" } do
	local S, A = F.view(STEPS, VAR, F.arcs(X), { mode = md, seen = was, here = "a25_hub", kind = "human", jumps = L.jumps }); local m = F.layout(S, VAR, A, L.jumps)
	for id in was do assert(m.at[id] or not STEPS[id], "a chapter you lived is not on the map: " .. id) end
	assert(#m.at.enter_world.kids <= 12, "after a long life " .. #m.at.enter_world.kids .. " roads leave the start (" .. md .. ")")
end
print("OK the map: every branch goes somewhere")
