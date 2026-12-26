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


-- part 61: kill each story person in turn; no chapter may lock every way on, name them in its text, or come out empty
local X = env.require(inst("XianStoryX")); local M = env.require(inst("XianMind"))
X._S = X._S or {}; X._S.STEPS = STEPS; X.STEPS = X.STEPS or STEPS
local bad = 0
for _, who in ipairs({ "Vesh", "Halden", "Yezi", "Ivo", "Harrow", "Ninglu", "Oswin", "Tansy", "Minru", "Bao", "Lin Yao", "Dao Wei" }) do
	local G = { flags = { voiceKilled = { [who] = true } }, karma = 0, majorRealm = 30, minorRealm = 0, world = {}, storyFlow = { visited = {}, choices = {}, revealed = {} } }
	local cut, ends = 0, 0
	for id, s in pairs(STEPS) do if type(s) == "table" then
		local t = s.logText or s.desc or ""
		if M.deadIn(G, t) then
			local ok, r = pcall(M.without, G, s, t); cut += 1
			if not ok or type(r) ~= "string" or #r < 40 or M.deadIn({ flags = { voiceKilled = { [who] = true } } }, (r:gsub("[^\n]*" .. who .. "[^\n]*", "", 1))) then bad += 1; if bad < 9 then print("BAD text", who, id, tostring(r):sub(1, 120)) end end
		end
		if X.deadEnd(G, s) then ends += 1
			for _, c in ipairs(s.choices) do local ok, a, why = pcall(X.allowed, G, c, s); if ok and not a and tostring(why):find("is dead") then bad += 1; print("BAD locked", who, id) break end end
		end
	end end
	print(who, "retold", cut, "roads kept open", ends)
end
print(bad == 0 and "PASS" or "BAD " .. bad)
