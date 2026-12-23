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
local STEPS = {}
for _, f in require("./storyfiles")() do          -- every XianStory file, so no act can be left out
	local ok, m = pcall(load_, f)
	if ok and m.STEPS then for id, s in m.STEPS do s.id = s.id or id; STEPS[id] = s end else error("could not load " .. f .. ": " .. tostring(m)) end
end
local written = {}
for id, s in STEPS do for _, c in s.choices or {} do if c.leadsTo and c.leadsTo ~= "__return" and not STEPS[c.leadsTo] then written[id .. " > " .. c.leadsTo] = true end end end
X.install(STEPS)



local order = {}
for id, s in STEPS do if (s.act or 0) >= 19 or id:match("^pm_rest") then table.insert(order, id) end end
table.sort(order, function(a, b) local x, y = STEPS[a], STEPS[b]; if (x.act or 0) ~= (y.act or 0) then return (x.act or 0) < (y.act or 0) end; if (x.seq or 0) ~= (y.seq or 0) then return (x.seq or 0) < (y.seq or 0) end return a < b end)
local buf, cur = {}, nil
for _, id in order do
	local s = STEPS[id]
	local k = tostring(s.act or 0)
	buf[k] = buf[k] or {}
	local t = buf[k]
	table.insert(t, "## " .. id .. " | " .. tostring(s.title) .. " / " .. tostring(s.logTitle) .. " | " .. tostring(s.location) .. (s.npc and " | npc " .. tostring(s.npc) or "") .. (s.nextStep and " | next " .. tostring(s.nextStep) or ""))
	table.insert(t, tostring(s.logText))
	for _, c in s.choices or {} do table.insert(t, "  > " .. tostring(c.title) .. " {" .. tostring(c.flag) .. "} -> " .. tostring(c.leadsTo) .. (c.gate and " [gate]" or "") .. (c.power and " [p]" or "") .. " :: " .. tostring(c.desc or ""):sub(1, 140)) end
end
for k, t in buf do fs.writeFile(require("@lune/process").args[1] .. "/" .. k .. ".txt", table.concat(t, "\n")) end
