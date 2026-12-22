local Core = require("../new/XianCore")
local function fresh() return { path = "human", talent = 300, majorRealm = 0, minorRealm = 0, qi = 0, karma = 20, spiritStones = 0, body = { strength = 5 }, bloodline = { rarity = "Rare" }, weapon = { rarity = "Rare", name = "x" }, insight = 25, insightMax = 50, flags = {} } end
local tot = 0
for m = 0, 29 do
	local G = fresh(); G.majorRealm = m
	G.talent = 300 + m * 60; G.meridians = math.floor(m * 1.6); G.workData = { level = math.min(100, m * 4), xp = 0, streak = 0, done = 0 }
	Core.abode(G); G.abode.level = math.min(10, 1 + m // 3)
	G.weaponData = { refine = math.min(8, m // 3), mastery = math.min(50, m * 2), xp = 0 }; G.storyQi = math.min(3, m * 0.05)
	local mult = Core.breakdown(G, { now = 0 })
	local agi = 1 + m * 0.7
	local cd = (Core.pressTime and Core.pressTime(agi, 0, 0) or math.max(0.2, 0.9 - (agi - 1) * 0.06)) + 0.05
	local t = 0
	for s = 0, 9 do G.minorRealm = s; local need = Core.qiNeed(m, s); local g = math.max(1, math.floor(Core.gain(G, mult))); t += math.ceil(need / g) * cd end
	tot += t
	if m < 8 or m % 4 == 1 then print(("realm %2d mult %8.1f press %.2fs presses/stage %6.0f minutes/realm %6.1f total h %.1f"):format(m, mult, cd, Core.clickTarget(m) / mult, t / 60, tot / 3600)) end
end
