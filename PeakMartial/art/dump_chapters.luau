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
for _, f in require("../test/storyfiles")() do          -- every XianStory file, so no act can be left out
	local ok, m = pcall(load_, f)
	if ok and m.STEPS then for id, s in m.STEPS do s.id = s.id or id; STEPS[id] = s end else error("could not load " .. f .. ": " .. tostring(m)) end
end
X.install(STEPS)
local total, arcsN = 0, #X.arcs.list
-- v28 part 31: XianFate is installed inside X.install (before XianDeep); installing it again here overwrote the rewired trial and cameo steps
local serde = require("@lune/serde")

local fsx=require("@lune/fs")
for i=1,14 do local p="new/XianBeats"..i..".luau" if fsx.isFile(p) then local B=luau.load(fsx.readFile(p))() for id,t in B do if STEPS[id] then STEPS[id].logText=t STEPS[id].novel=true end end end end
local cnt,short,pre={},0,{}
local fsx = require("@lune/fs")
local i = 1
while fsx.isFile("new/XianBeats" .. i .. ".luau") do local B = luau.load(fsx.readFile("new/XianBeats" .. i .. ".luau"))(); for id, t in B do if STEPS[id] then STEPS[id].logText = t end end; i += 1 end
local out, n = {}, 0
for id, s in STEPS do
	if type(id) == "string" then
		local txt = type(s.logText) == "string" and s.logText or (type(s.desc) == "string" and s.desc or "")
		out[id] = { t = s.logTitle or s.title, loc = s.location, txt = txt, arc = s.arcTitle, hard = (id:match("^hard_") or s.hard or (s.arcTitle and tostring(s.arcTitle):match("^HARD"))) and true or nil, to = (function() local l = {}; for _, c in (type(s.choices) == "table" and s.choices or {}) do if type(c) == "table" and type(c.leadsTo) == "string" then table.insert(l, c.leadsTo) end end; return l end)() }
		n += 1
	end
end
for _, a in X.arcs.list do
	for _, st in (a.steps or {}) do if type(st) == "table" and st.id and not out[st.id] then out[st.id] = { t = st.title, loc = st.location, txt = st.text or st.desc or "", arc = a.title, hard = a.hard and true or nil }; n += 1 end end
end
fsx.writeFile("art/chapters.json", serde.encode("json", out))
-- the story map (v28 part 28): every chapter with its choices, arc, origin and cast thread
local map = {}
for id, s in STEPS do
	if type(id) == "string" and type(s) == "table" then
		local cs = {}
		for _, c in (type(s.choices) == "table" and s.choices or {}) do
			if type(c) == "table" and type(c.leadsTo) == "string" then
				table.insert(cs, { t = tostring(c.title or ""), to = c.leadsTo, f = c.fight and 1 or nil, w = c.web and 1 or nil, g = (c.req or c.gate) and 1 or nil })
			end
		end
		local hard = (id:match("^hard_") or s.hard or (s.arcTitle and tostring(s.arcTitle):match("^HARD"))) and 1 or nil
		map[id] = { t = tostring(s.logTitle or s.title or id), l = s.location, a = s.arcTitle, o = s.origin or s.saga, k = s.cast, c = cs, h = hard, e = s.ending and 1 or nil }
	end
end
do local al = {}; for _, a in X.arcs.list do table.insert(al, { id = a.id, start = a.start, title = a.title, who = a.who, loc = STEPS[a.start or ""] and STEPS[a.start].location }) end; fsx.writeFile("art/arcs.json", serde.encode("json", al)) end
fsx.writeFile("art/storymap.json", serde.encode("json", map))
print("chapters", n)
