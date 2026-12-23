-- test/ends_test.luau (part 70): every ending in XianEnds exists, remembers choices that can really be made, leaves nothing unfilled, and has its own two ways on. Run from PeakMartial/: lune run test/ends_test.luau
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



local Ends = env.require(inst("XianEnds"))
local flags, bad, n = {}, {}, 0
for _, s in STEPS do for _, c in s.choices or {} do if c.flag then flags[c.flag] = true end; for k in c.flags or {} do flags[k] = true end end end
local raw = {}; for _, f in fs.readDir("new") do if f:match("%.luau$") and not f:match("^XianEnds") then table.insert(raw, fs.readFile("new/" .. f)) end end
raw = table.concat(raw, "\n")
local function known(c) c = c:gsub("^!", ""); if c:sub(1, 2) == "v:" then return STEPS[c:sub(3)] ~= nil end; if c:sub(1, 2) == "r:" or c == "good" or c == "bad" then return true end; return flags[c] or raw:find('"' .. c .. '"', 1, true) ~= nil end
local titles = {}
for id, e in Ends.END do
	n += 1
	local s = STEPS[id]
	if not s then table.insert(bad, id .. ": no such chapter") continue end
	if not s.ending then table.insert(bad, id .. ": not an ending") end
	local G = { flags = {}, storyFlow = { visited = {} }, world = {}, deeds = {}, karma = 0, majorRealm = 3 }
	for _, l in { e.m or {}, e.alt or {} } do for _, x in l do
		if not known(x[1]) then table.insert(bad, id .. ": nothing sets " .. x[1]) end
		if x[1]:sub(1, 1) ~= "!" then if x[1]:sub(1, 2) == "v:" then G.storyFlow.visited[x[1]:sub(3)] = true else G.flags[x[1]] = true end end
	end end
	for _, x in e.alt or {} do if not e.text:find(x[2], 1, true) then table.insert(bad, id .. ": alt text not found") end end
	for _, g in { G, { flags = {}, storyFlow = { visited = {} }, world = {}, deeds = {}, karma = 0, majorRealm = 3 } } do
		local ok, err = pcall(s.regen, g); if not ok then table.insert(bad, id .. ": " .. tostring(err)) continue end
		local t = s.logText
		if t:find("[{}]") or t:find("\n\n\n") or t:find("%*") then table.insert(bad, id .. ": something left in the text") end
		if #t < 900 then table.insert(bad, id .. ": short, " .. #t) end
		if #t > 4200 then table.insert(bad, id .. ": long, " .. #t) end
	end
	if #(e.m or {}) > 0 then s.regen(G); if not s.logText:find(e.m[1][2], 1, true) then table.insert(bad, id .. ": does not remember " .. e.m[1][1]) end end
	if not e.keep then
		for i, k in { e.x or false, e.y or false } do
			local c = s.choices[i]
			if not k or not c then table.insert(bad, id .. ": exit " .. i .. " missing") continue end
			if c.title:gsub("['\"]", "") ~= k[1]:gsub("['\"]", "") then table.insert(bad, id .. ": exit " .. i .. " is " .. c.title) end
			if titles[c.title] then table.insert(bad, id .. ": exit used twice, " .. c.title) end; titles[c.title] = true
			if not c.leadsTo then table.insert(bad, id .. ": exit " .. i .. " goes nowhere") end
		end
	end
end
local left = {}; for id, s in STEPS do if s.ending and not Ends.END[id] then table.insert(left, id) end end; table.sort(left)
for _, b in bad do print("BAD " .. b) end
print(n .. " last chapters, " .. #bad .. " bad; endings without one: " .. #left)
if require("@lune/process").args[1] then print(table.concat(left, " ")) end
if #bad > 0 then require("@lune/process").exit(1) end
