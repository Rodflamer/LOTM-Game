local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local Core = require("../new/XianCore")
local Life = require("../new/XianLife") Life.attach(Core) Core.Life = Life
local mods = {}
local function node(n) return setmetatable({ __n = n }, { __index = function(_, k) if k == "WaitForChild" or k == "FindFirstChild" then return function(_, c) return node(c) end elseif k == "GetService" then return function(_, c) return node(c) end end return node(k) end }) end
local any; any = setmetatable({}, { __index = function() return any end, __call = function() return any end })
local env = { game = node("game"), Color3 = roblox.Color3, UDim2 = roblox.UDim2, Vector2 = roblox.Vector2, Vector3 = roblox.Vector3, Enum = any, Instance = any, workspace = any, task = require("@lune/task"), tick = os.clock, warn = print,
	Random = { new = function() return { NextInteger = function(_, a, b) return math.random(a, b) end, NextNumber = function(_, a, b) return (a or 0) + math.random() * ((b or 1) - (a or 0)) end } end } }
env.require = function(m) local n = m.__n; if n == "XianCore" then return Core end; if not mods[n] then mods[n] = luau.load(fs.readFile((fs.isFile("out/" .. n .. ".luau") and "out/" or fs.isFile("src/" .. n .. ".luau") and "src/" or "new/") .. n .. ".luau"), { environment = env })() end return mods[n] end
local S = luau.load(fs.readFile("out/XianSystems.luau"), { environment = env })()
local G = { path = "human", karma = 40, majorRealm = 4, minorRealm = 2, qi = 5, flags = { fate_mercy = true, x = true }, deeds = { mercy = 10 }, reincarnations = 0, nirvanas = 0, body = {}, talent = 5, sect = { id = "jade", name = "Jade" }, elements = { 1 }, hybridPath = nil, reincPoints = 0 }
for i, p in { "human", "beast", "demon", "human" } do
	G.path = p; S.applyReincarnation(G)
	assert(G.reincarnations == i and G.majorRealm == 0 and G.reincPoints == i * 2 and G.flags.storyStep == "enter_world" and G.flags.x == nil, "life " .. i)
end
assert(G.flags.past_mercy, "fate kept"); print("hybrids open", #Life.options(G))
print(S.canNirvana(G))
S.doNirvana(G)
assert(G.nirvanas == 1 and G.reincarnations == 4 and G.path == "none" and G.flags.past_mercy and G.quests.active and G.body.perception == 1 and G.insightMax == 50)
Core.abode(G); print("mult", (Core.breakdown(G)))
S.applyReincarnation(G)
print("rebirth and nirvana ok")

local XD = env.require({ __n = "XianData" })
for k, list in { el = S.ELEMENTS, dem = XD.DEMONIC_ELEMENTS, blood = S.BLOODLINES, clan = S.CLANS, weap = XD.WEAPONS } do
	local ids, c = {}, {}
	for _, x in list do assert(not ids[x.id], "duplicate id " .. k .. " " .. x.id); ids[x.id] = true; c[x.rarity] = (c[x.rarity] or 0) + 1; assert(#Core.traits(x) > 0, x.id); if Core.rank(x.rarity) >= 7 then assert(Core.sign(x)) end end
	assert(#list >= 50, k .. #list); print(k, #list)
end
local Mi = env.require({ __n = "XianMiles" })
local mid = {} for _, m in Mi.list do assert(not mid[m.id], m.id); mid[m.id] = true assert(pcall(m.cur, G), m.id) assert(Mi.RW[m.tier], m.id) end
local new = Mi.check(G); print("milestones", #Mi.list, "done at once", #new, "ready", Mi.ready(G)); for _, m in new do assert(Mi.claim(G, m)) end assert(Mi.ready(G) == 0)
print(Core.traitText(S.BLOODLINES[#S.BLOODLINES]))
