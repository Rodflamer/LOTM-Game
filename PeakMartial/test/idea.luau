-- test/idea.luau (how much the choices really diverge: lune run test/idea.luau). Loader as in peek.luau; was: every chapter after install: dead ends, broken links, unlocked shortcuts at big decisions, raw writer notes. Run from PeakMartial/: lune run test/story_check.luau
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



local function goes(s) local o, n = {}, 0; for _, c in s.choices or {} do local t = c.leadsTo; if not c.will and type(t) == "string" and STEPS[t] and not o[t] then o[t] = true; n += 1 end end return o, n end
local function reach(a, d) local seen, q = { [a] = 0 }, { a }; local i = 1; while q[i] do local at = seen[q[i]]; if at < d and STEPS[q[i]] then for t in goes(STEPS[q[i]]) do if seen[t] == nil then seen[t] = at + 1; q[#q + 1] = t end end end; i += 1 end return seen end
local T = {}
local ch, ends = 0, 0
for id, s in STEPS do ch += 1; if s.ending then ends += 1 end
	local real = 0; for _, c in s.choices or {} do if not c.will then real += 1 end end
	if real >= 2 then
		local k = id:match("^mf_") and "forks" or s.act and ("act " .. ("%02d"):format(tonumber(tostring(s.act):match("%d+")) or 0)) or "side"
		local r = T[k] or { n = 0, split = 0, j2 = 0, j5 = 0, long = 0 }; T[k] = r; r.n += 1
		local o, n = goes(s)
		if n >= 2 then r.split += 1; local best = 99; local L = {}; for t in o do L[#L + 1] = reach(t, 8) end
			for i = 1, #L do for j = i + 1, #L do for x, a in L[i] do local b = L[j][x]; if b then best = math.min(best, math.max(a, b)) end end end end
			if best <= 2 then r.j2 += 1 elseif best <= 5 then r.j5 += 1 else r.long += 1 end end
	end end
print("chapters", ch, "endings", ends)
local K = {}; for k in T do K[#K + 1] = k end; table.sort(K); for _, k in K do local r = T[k]; print(("%-7s choice points %4d | go different ways %4d | rejoin within 2: %4d, within 5: %3d, longer or never: %3d"):format(k, r.n, r.split, r.j2, r.j5, r.long)) end
-- choices the story looks back at
local set, all = {}, {}; for _, s in STEPS do for _, c in s.choices or {} do local f = type(c.flag) == "string" and c.flag; if f then set[f] = true end end end
local src = {}; for _, d in { "new", "src" } do for _, f in fs.readDir(d) do if f:match("%.luau$") then src[#src + 1] = fs.readFile(d .. "/" .. f) end end end
local cnt = {}; for w in table.concat(src, "\n"):gmatch("[%a_][%w_]+") do if set[w] then cnt[w] = (cnt[w] or 0) + 1 end end
local a, b = 0, 0; for f in set do a += 1; if (cnt[f] or 0) > 1 then b += 1 end end; print("choices that leave a mark", a, "| looked at again later", b)
