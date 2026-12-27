-- test/road.luau (the main road through some acts, in order: lune run test/road.luau 4 10)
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



local a, b = tonumber(require("@lune/process").args[1]) or 1, tonumber(require("@lune/process").args[2]) or 10
local by = {}
for id, s in STEPS do local n = s.act and tonumber(tostring(s.act):match("%d+")); if n and n >= a and n <= b then by[n] = by[n] or {}; table.insert(by[n], id) end end
for n = a, b do if by[n] then
	local inA, into = {}, {}; for _, id in by[n] do inA[id] = true end
	for _, id in by[n] do for _, c in STEPS[id].choices or {} do if c.leadsTo and inA[c.leadsTo] and c.leadsTo ~= id then into[c.leadsTo] = true end end end
	local seen, q = {}, {}; for _, id in by[n] do if not into[id] then q[#q + 1] = id; seen[id] = true end end; table.sort(q)
	local i = 1; print("== ACT " .. n .. " (" .. #by[n] .. " chapters)")
	while q[i] do local s = STEPS[q[i]]; local o, k = {}, {}
		for _, c in s.choices or {} do local t = c.leadsTo or "?"; if not k[t] then k[t] = true; o[#o + 1] = t end; if inA[t] and not seen[t] then seen[t] = true; q[#q + 1] = t end end
		print("  " .. q[i] .. " | " .. tostring(s.title):sub(1, 40) .. " -> " .. table.concat(o, ", "):sub(1, 190)); i += 1 end
end end
