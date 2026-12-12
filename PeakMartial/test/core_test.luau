local Core = require("../new/XianCore")
-- rates
local p, c, N = {}, {}, 200000
for _ = 1, N do local r = Core.rollRarity({}, 0) c[r] = (c[r] or 0) + 1 end
local o = {}
for _, r in Core.RARITIES do table.insert(o, string.format("%s %.3f%%", r, (c[r] or 0) / N * 100)) end
print(table.concat(o, "  "))
c = {}
for _ = 1, N do local r = Core.rollRarity(p, 0) c[r] = (c[r] or 0) + 1 end
o = {}
for _, r in Core.RARITIES do table.insert(o, string.format("%s %.2f%%", r, (c[r] or 0) / N * 100)) end
print("with pity: " .. table.concat(o, "  "))
for _, k in { -250, -200, -155, -100, -59.5, -10, -0.4, 0, 0.3, 9.9, 10, 150, 250 } do local io = Core.align(k) print(k, io.name) end
for _, n in { 0, 12, 999, 1500, 1e6, 2.5e13, 5e40, 1e60 } do print(Core.fmt(n)) end
-- progression sim: a sensible player per realm
local G = { path = "human", talent = 1500, majorRealm = 0, minorRealm = 0, qi = 0, karma = 20, spiritStones = 1e30, body = { strength = 5 }, bloodline = { rarity = "Rare" }, weapon = { rarity = "Rare", weaponType = "sword" }, insight = 25, insightMax = 50 }
for m = 0, 30, 3 do
	G.majorRealm = m
	G.meridians = math.floor(m * 1.6); G.workData = { level = math.min(100, m * 4), xp = 0, streak = 0, done = 0 }
	Core.abode(G); G.abode.level = math.min(10, 1 + m // 3); for _, f in Core.FACILITIES do G.abode.up[f.id] = math.min(G.abode.level * 2, m) end
	G.weaponData = { refine = math.min(8, m // 3), mastery = math.min(50, m * 2), xp = 0 }
	G.reincarnations = m // 4; G.nirvanas = m // 12
	local mult = Core.breakdown(G, { now = 0 })
	print(string.format("realm %d  mult %.1f (expected %.1f)  presses/stage %.0f  break %.0f%%", m, mult, Core.expectedMult(m), Core.clickTarget(m) / mult, Core.breakChance(G) * 100))
end
local u = Core.ult(G) print(u.name, u.mult)
print(Core.hybridFor({ "demon", "beast", "demon" }))
G.hybridData = nil local l = 0 for i = 1, 60 do Core.feedHybrid(G, i % 2 == 0 and "a" or "b") end print("hyb", G.hybridLevel)
print("offline", Core.offline(G, 3600, 10))
assert(Core.align(-1).rank == -1 and Core.align(-250).rank == -7)
print("ok")
