-- art/dump_chapters.luau: headless dump of every chapter (after install + XianBeats overrides) to art/chapters.json for the art job builders. Run from PeakMartial/: lune run art/dump_chapters.luau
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
X.install(STEPS)

X._S = { STEPS = STEPS }
local PART = require("@lune/process").args[1] or "lines"
local t0 = os.clock(); print("installed")
local W = env.require(inst("XianWill"))
print("will chapters", W.count, "lines", #W.LINES)
local function sim(name, setup)
	local seenN = 0
	local none, kinds, n, errs, big, why = 0, {}, 0, 0, 0, {}
	for id, s in STEPS do
		seenN += 1
		if type(id) == "string" and #(s.choices or {}) > 0 and seenN % (tonumber(require("@lune/process").args[2]) or 1) == 0 then
			local G = { majorRealm = 0, minorRealm = 0, karma = 0, path = "human", storyFlow = { visited = {}, choices = {} }, world = { people = {}, facts = {}, seed = 7 }, flags = { storyStep = id } }
			setup(G)
			if s.arcTitle then G.flags.arcReturn = "a1_first" end
			local ok, r = pcall(W.choices, G, s)
			n += 1
			if not ok then errs += 1; if errs < 4 then print(id, r) end
			else
				local any = false; for _, c in s.choices do if c.will then any = true end end
				if #r == 0 and not any then none += 1; if #why < 60 then table.insert(why, id) end end
				for _, c in r do kinds[c.wlKind] = (kinds[c.wlKind] or 0) + 1; if c.leadsTo ~= "__return" and not STEPS[c.leadsTo] then print("BAD", id, c.leadsTo) end end
			end
		end
	end
	local o = {}; for k, v in kinds do table.insert(o, k .. "=" .. v) end
	print(name, "chapters", n, "errors", errs, "no will", none, table.concat(why, " "), "|", table.concat(o, " "))
end
if PART == "1" then sim("stage1", function(G) end) end
if PART == "4" then sim("stage4", function(G) G.flags.will = { s = 100, st = 4 } end) end
if PART == "9" then sim("stage9 dark hard", function(G) G.flags.hard = true; G.flags.mindType = "deranged"; G.flags.mindStrain = 80; G.flags.will = { s = 500, st = 9 } end) end
if PART ~= "lines" then print("sec", os.clock() - t0); return end
-- walk every storyline to its end
local bad = 0
for _, L in W.LINES do
	local G = { majorRealm = 0, karma = 0, path = "human", world = { facts = {} }, flags = { will = { s = 600, st = 10, pull = 80 } } }
	for _, o in W.LINES do if o ~= L then W.get(G).done[o.key] = true end end
	local plain; for id, s in STEPS do if not s.arcTitle and not s.npc and s.location == "refugee_road" and W.due(G, id, STEPS) then plain = id; break end end
	W.get(G).pull = 80
	local id = plain and W.due(G, plain, STEPS); local n = 0
	while id and not STEPS[id].ending and n < 12 do n += 1; if STEPS[id].route then STEPS[id].route(G) end; W.onChoice(G, STEPS[id].choices[n % 3 + 1], STEPS[id], nil); id = STEPS[id].choices[n % 3 + 1].leadsTo end
	if id then STEPS[id].route(G) end
	if n ~= 6 or not W.get(G).done[L.key] then bad += 1; print("LINE", L.key, plain, n, id) end
end
print("storylines that don't reach the Throne:", bad)
-- growth over a plain playthrough
local G = { majorRealm = 0, karma = 0, path = "human", world = { facts = {} }, flags = { mindType = "gentle" } }
for i = 1, 300 do local s = { id = "x" .. i, title = "x", choices = {} }; W.onChoice(G, i % 3 == 0 and { title = "WILL: x", will = true, wlKind = i % 2 == 0 and "skip" or "hold" } or { title = "Help them kindly", karma = 4 }, s, nil); if W.ready(G) then W.get(G).st += 1 end; if i % 50 == 0 then print(i, "strength", W.get(G).s, "stage", W.stage(G), "pull", W.get(G).pull, "grip", W.grip(G)) end end
