-- headless: 600 lives walk the real story engine over the real steps + arcs. Reports dead ends, arc variety, fates, unread flags.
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
local total, arcsN = 0, #X.arcs.list
for _ in STEPS do total += 1 end
local flagsSet, flagsRead = {}, {}
local function fx(t) if t and t.flag then flagsSet[t.flag] = true end end
for _, s in X.arcs.STEPS do fx(s.fx); for _, c in s.choices do fx(c.fx); if c.flag then flagsSet[c.flag] = true end; if c.req and c.req.flag then flagsRead[c.req.flag] = true end end for _, i in s.instants or {} do fx(i.fx) end end
for _, a in X.arcs.list do if a.req and a.req.flag then flagsRead[a.req.flag] = true end end
for _, e in X.arcs.echoes do flagsRead[e.flag] = true end
local missing, unread = {}, 0
for f in flagsRead do if not flagsSet[f] then table.insert(missing, f) end end
for f in flagsSet do if not flagsRead[f] then unread += 1 end end
local bad, inc = {}, {}
for id, s in X.arcs.STEPS do for _, c in s.choices do if c.leadsTo ~= "__return" then if not STEPS[c.leadsTo] then table.insert(bad, id .. ">" .. c.leadsTo) end inc[c.leadsTo] = true end end if #s.choices == 0 then table.insert(bad, "dead " .. id) end end
local st = {} for _, a in X.arcs.list do st[a.start] = true end
for id in X.arcs.STEPS do if not inc[id] and not st[id] then table.insert(bad, "orphan " .. id) end end
print(("steps %d, arcs %d, arc chapters %d, echoes %d; flags set %d, read but never set: %s; set but unread %d; bad: %s"):format(total, arcsN, (function() local n = 0 for _ in X.arcs.STEPS do n += 1 end return n end)(), #X.arcs.echoes, (function() local n = 0 for _ in flagsSet do n += 1 end return n end)(), table.concat(missing, ","), unread, table.concat(bad, " ")))
local paths = { "beast", "demon", "human", "architect", "weaver", "none", "hybrid" }
local seen, stuck, stuckAt, fates, lens, echoN, sigs, per = {}, 0, {}, {}, 0, 0, {}, {}
local args = require("@lune/process").args; local N = tonumber(args[1]) or 700; math.randomseed(tonumber(args[2]) or os.time())          -- lune run test/bot.luau <lives> <seed>
for n = 1, N do
	local p = paths[(n - 1) % #paths + 1]
	local G = { path = p == "hybrid" and "beast" or p, hybridPath = p == "hybrid" and "beast_human" or nil, hybridLevel = 5, flags = {}, karma = 0, majorRealm = 0, minorRealm = 0, qi = 0, hpMax = 50, spiritStones = 1e6, insightMax = 50, reincarnations = n % 9, nirvanas = n % 5, pathsExperienced = {}, weapon = { rarity = "Epic", weaponType = "sword" }, bloodline = { rarity = "Rare", name = "x" }, talent = 500, body = {} }
	Core.abode(G).level = 5; Core.work(G).level = 10; Core.weaponData(G).mastery = 12
	local lean = math.random() * 2 - 1            -- this player's nature
	local id, turns, sig = "enter_world", 0, {}
	for t = 1, 220 do
		turns = t
		G.majorRealm = math.min(20, math.floor(t / 9))
		local s = STEPS[id]; if not s then break end
		s.id = s.id or id
		local pr = X.prog(G, s.id)
		for _, lp in X.loops(G, s) do pr.loops[lp.key] = lp.goal end
		echoN += #X.echoesOf(G, s)
		for _, i in X.instants(G, s) do
			if not pr.inst[i.id or i.title] and math.random() < 0.5 and X.check(G, { loops = i.need, align = i.align }, s) then
				local k = (i.fx and i.fx.karma or 0) * lean
				if k >= 0 or math.random() < 0.3 then pr.inst[i.id or i.title] = true; for c in X.closing(s, i) do pr.closed[c] = i.title end; X.deed(G, i.tag); X.apply(G, i.fx or {}) end
			end
		end
		local open = {}
		for _, c in s.choices or {} do
			local g = not c.gate or select(2, pcall(c.gate, G)) == true
			if g and not pr.closed[c.title] and X.allowed(G, c, s) then table.insert(open, c) end
		end
		local to
		if #open > 0 and (not s.nextStep or math.random() < 0.6) then
			local key = {} for _, c in open do key[c] = (c.karma or 0) * lean + math.random() * 4 end
			table.sort(open, function(a, b) return key[a] > key[b] end)
			local c = open[math.random() < 0.7 and 1 or math.random(1, #open)]
			if c.flag then G.flags[c.flag] = true end
			X.deed(G, c.tag or ((c.karma or 0) >= 5 and "mercy") or ((c.karma or 0) <= -5 and "ruthless") or nil)
			G.karma = math.clamp(G.karma + (c.karma or 0), -250, 250); if c.fx then X.apply(G, c.fx) end
			to = c.leadsTo
			if to and to ~= "__return" and not s.arcTitle then to = X.nextArc(G, to) or to end
			table.insert(sig, id .. c.title)
		elseif s.isVariantNode then to = "crossroads"
		elseif s.nextStep and STEPS[s.nextStep] then to = (#(s.choices or {}) == 0 and X.nextArc(G, s.nextStep)) or s.nextStep
		else local f = X.fallback(G, s); if f then to = f.leadsTo else stuck += 1; stuckAt[id] = (stuckAt[id] or 0) + 1 end end
		if to == "__return" then to = G.flags.arcReturn; G.flags.arcReturn = nil end
		if not to or to == id then to = "ongoing_cultivation"; to = X.nextArc(G, to) or to end
		id = to
		local ns = STEPS[id]; if ns and ns.fx then X.apply(G, ns.fx) end
	end
	local c = 0 for a in G.arcSeen or {} do seen[a] = (seen[a] or 0) + 1; c += 1 end
	per[p] = per[p] or { 0, 0 }; per[p][1] += c; per[p][2] += 1
	for f in G.flags do if f:match("^fate_") then fates[f] = (fates[f] or 0) + 1 end end
	sigs[table.concat(sig, "|")] = true
end
local uniq = 0 for _ in sigs do uniq += 1 end
local never = {} for _, a in X.arcs.list do if not seen[a.id] then table.insert(never, a.id) end end
local pl = {} for k, v in per do table.insert(pl, ("%s %.1f"):format(k, v[1] / v[2])) end
local fl = {} for k, v in fates do table.insert(fl, k .. "=" .. v) end
local sl = {} for k, v in stuckAt do table.insert(sl, k .. "=" .. v) end
print(("lives %d, unique decision histories %d, echoes per life %.1f, arcs per life: %s"):format(N, uniq, echoN / N, table.concat(pl, ", ")))
print("fates", table.concat(fl, " ")) print("never reached:", table.concat(never, " ")) print("stuck", stuck, table.concat(sl, " "))
