local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("new/XianFlow.luau")
local a, b = src:find("local DX, DY", 1, true), src:find("-- ───────────────────────────── screen", 1, true)
local F = luau.load("local F = {} local PAL = table.create(14, 1)\n" .. src:sub(a, b - 1) .. "\nreturn F")()
local function mod(p) return luau.load(fs.readFile(p), { environment = { game = {}, require = function() return {} end } })() end
local STEPS, arcs = {}, {}
for _, f in { "src/XianStory", "src/XianStory2", "src/XianStory3", "src/XianStory110", "new/XianArcs", "new/XianArcs2", "new/XianArcs3" } do local ok, m = pcall(mod, f .. ".luau") if ok then for id, s in m.STEPS do STEPS[id] = s end for _, x in m.list or {} do table.insert(arcs, x) end end end
pcall(function() mod("new/XianBridges.luau").install(STEPS) end)
local VAR = { none = { { nextStep = "outskirts_wander" }, { nextStep = "ironveil_arrive" }, { nextStep = "temple_arrive" }, { nextStep = "ravine_arrive" }, { nextStep = "caravan_life" } }, beast = { { nextStep = "outskirts_hunt" }, { nextStep = "beast_spring" } }, human = { { nextStep = "temple_enlighten" }, { nextStep = "sage_encounter" } }, demon = { { nextStep = "body_reforge" } } }
local t = os.clock() local m = F.layout(STEPS, VAR, arcs)
local n, at = 0, 0 for _ in STEPS do n += 1 end for _ in m.at do at += 1 end
local bk = 0 for _, x in m.merges do if x.back then bk += 1 end end
print(("steps %d, placed %d, nodes %d, merges %d (%d returns), size %d x %d, %.3fs"):format(n, at, #m.nodes, #m.merges, bk, m.w, m.h, os.clock() - t))
assert(n == at, "some chapters are not on the map")
local J = { w = m.w, h = m.h, n = {}, m = {} }
for i, x in m.nodes do x.i = i end
for i, x in m.nodes do J.n[i] = { x.x, x.y, x.parent and x.parent.i or 0, x.hue, #x.chain, x.arc and x.arc.title or "", #x.outs } end
for _, x in m.merges do table.insert(J.m, { x.a.i, x.b.i, x.back and 1 or 0 }) end
fs.writeFile("test/flow.json", require("@lune/serde").encode("json", J))

local vis = {} for _, id in { "pregame", "enter_world", "outskirts_wander", "outskirts_encounter" } do vis[id] = true end
for _, md in { "road", "all" } do
	local S, A = F.view(STEPS, VAR, arcs, { mode = md, seen = vis, here = "outskirts_encounter", kind = "beast", reinc = 0, nirvana = 0 })
	local m2 = F.layout(S, VAR, A) local n2, a2 = 0, 0 for _ in S do n2 += 1 end for _ in m2.at do a2 += 1 end
	print(md, "steps", n2, "placed", a2, "nodes", #m2.nodes, "joins", #m2.merges, m2.w .. "x" .. m2.h) assert(n2 == a2)
end
