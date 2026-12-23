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




local src = {}
for n = 1, 40 do local ok, t = pcall(fs.readFile, "new/XianBeats" .. n .. ".luau"); if ok then for id in t:gmatch("B%.([%w_]+)%s*=") do src[id] = n end for id in t:gmatch('B%["([%w_]+)"%]%s*=') do src[id] = n end end end
local PAT = { "^third_archive", "^eastern_", "^bai_feng", "^warden_", "^ninth_thread", "^archivist_", "^archive_", "^stonegate", "^mortal_world", "^council_", "^abyss_commune", "^eighth_found", "^clan_", "^neutral_", "^good_", "^evil_" }
local order = {}
for id, s in STEPS do local hit = false; for _, p in PAT do if id:match(p) then hit = true end end; if hit and (src[id] or 0) < 14 then table.insert(order, id) end end
table.sort(order)
local into = {}
for id, s in STEPS do for _, c in s.choices or {} do if c.leadsTo then into[c.leadsTo] = into[c.leadsTo] or {}; into[c.leadsTo][id] = true end end end
local t, tot = {}, 0
for _, id in order do local s = STEPS[id]
	local f = {}; for k in into[id] or {} do table.insert(f, k) end; table.sort(f)
	tot += #tostring(s.logText)
	table.insert(t, "\n## " .. id .. " | act " .. tostring(s.act) .. " | " .. tostring(s.title) .. " | " .. tostring(s.location) .. " | src " .. tostring(src[id]) .. " | from " .. table.concat(f, ",", 1, math.min(#f, 4)))
	table.insert(t, tostring(s.logText))
	for _, c in s.choices or {} do if not c.filler and not c.genEntry and not c.pers and not c.realmGen and not c.will then table.insert(t, "  > " .. tostring(c.title) .. " {" .. tostring(c.flag) .. "} -> " .. tostring(c.leadsTo) .. (c.added and " [a]" or "") .. (c.gate and " [g]" or "") .. " :: " .. tostring(c.desc or ""):sub(1, 110)) end end
end
fs.writeFile(require("@lune/process").args[1], table.concat(t, "\n"))
print(#order, tot)
for _, id in order do print(id, src[id], #tostring(STEPS[id].logText), STEPS[id].act) end
