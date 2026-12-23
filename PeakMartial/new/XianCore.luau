-- XianCore v11: every RULE of the game in one pure module (no Instances), so it can be tested headless.
-- Multipliers, Qi curve, breakthroughs, rarity rolls + pity, alignment ranks, rank perks, work, offline gains.
local Core = {}

-- ───────────────────────────── numbers
local SUF = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "UDc", "DDc", "TDc" }
function Core.fmt(n)
	n = tonumber(n) or 0
	if n ~= n then return "0" end
	local neg = n < 0; n = math.abs(n)
	local s
	if n < 1000 then s = (n % 1 == 0 or n >= 100) and tostring(math.floor(n)) or string.format("%.1f", n)
	else
		local e = math.min(math.floor(math.log10(n) / 3 + 1e-9), #SUF - 1)
		local v = n / 10 ^ (e * 3)
		s = v >= 1000 and string.format("%.2e", n) or string.format(v >= 100 and "%.0f%s" or v >= 10 and "%.1f%s" or "%.2f%s", v, SUF[e + 1])
	end
	return neg and "-" .. s or s
end
function Core.time(s)
	s = math.max(0, math.floor(s))
	if s >= 86400 then return string.format("%dd %dh", s // 86400, s % 86400 // 3600) end
	if s >= 3600 then return string.format("%dh %dm", s // 3600, s % 3600 // 60) end
	if s >= 60 then return string.format("%dm %ds", s // 60, s % 60) end
	return s .. "s"
end
local clamp = math.clamp

-- ───────────────────────────── rarity
Core.RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Transcendent", "Celestial", "Legendary", "Mythic", "Divine" }
local RANK = {}
for i, r in ipairs(Core.RARITIES) do RANK[r] = i end
function Core.rank(r) return RANK[r or ""] or 0 end
-- base chances (percent). They are now EXACT: a rarity is rolled first, then one item of that rarity (the old code put
-- max(1, floor(weight)) copies of every item in a bag, so a 0.01% Divine came out at roughly 1%).
Core.WEIGHTS = { Common = 42, Uncommon = 28, Rare = 16, Epic = 8, Transcendent = 3.4, Celestial = 1.6, Legendary = 0.72, Mythic = 0.23, Divine = 0.05 }
Core.PITY = { soft = 20, epic = 25, legend = 100, mythic = 300, divine = 1200 }        -- rolls without that tier before it is guaranteed
-- luck -1..+3: shifts weight from Common/Uncommon into the rest (never more than doubles the top tiers per point)
function Core.weights(luck, have)
	local w, total = {}, 0
	for i, r in ipairs(Core.RARITIES) do
		if not have or have[r] then
			local v = Core.WEIGHTS[r] * (i <= 2 and (1 - 0.12 * clamp(luck, -1, 3)) or (1 + 0.28 * clamp(luck, -1, 3) * math.min(1, (i - 2) / 3)))
			w[r] = math.max(v, 0.0005); total += w[r]
		end
	end
	return w, total
end
-- pity = { n = rolls, epic = since, legend = since, mythic = since } (mutated)
function Core.rollRarity(pity, luck, have, rnd)
	rnd = rnd or math.random
	pity.n = (pity.n or 0) + 1
	for _, k in ipairs({ "epic", "legend", "mythic", "divine" }) do pity[k] = (pity[k] or 0) + (pity.twice and 2 or 1) end
	local floor = Core.forceFloor or 1
	Core.forceFloor = nil
	if floor > 1 then elseif pity.divine >= Core.PITY.divine then floor = 9 elseif pity.mythic >= Core.PITY.mythic then floor = 8 elseif pity.legend >= Core.PITY.legend then floor = 7 elseif pity.epic >= Core.PITY.epic then floor = 4 end
	local soft = math.max(0, pity.epic - Core.PITY.soft) * 0.35
	local w, total = Core.weights(luck + soft, have)
	local best
	local function pick(min)
		local t = 0
		for i, r in ipairs(Core.RARITIES) do if i >= min and w[r] then t += w[r] end end
		if t <= 0 then return nil end
		local x = rnd() * t
		for i, r in ipairs(Core.RARITIES) do
			if i >= min and w[r] then x -= w[r]; best = r; if x <= 0 then return r end end
		end
		return best
	end
	local r = pick(floor) or pick(1)
	local k = RANK[r]
	if k >= 4 then pity.epic = 0 end
	if k >= 7 then pity.legend = 0 end
	if k >= 8 then pity.mythic = 0 end
	if k >= 9 then pity.divine = 0 end
	return r
end
function Core.rollFrom(list, pity, luck, rnd)
	rnd = rnd or math.random
	local by = {}
	for _, it in ipairs(list) do local r = it.rarity or "Common"; by[r] = by[r] or {}; table.insert(by[r], it) end
	local r = Core.rollRarity(pity, luck, by, rnd)
	local pool = by[r]
	return pool[math.max(1, math.ceil(rnd() * #pool))], r
end
function Core.artB(G, stat) local n = 0; for _, it in pairs(G.artEq or {}) do if type(it) == "table" and type(it.v) == "table" then n += tonumber(it.v[stat]) or 0 end end return n end          -- v26: worn artifacts count everywhere
function Core.luck(G)
	local l = clamp((G.karma or 0) / 250, -1, 1) * 0.6
	l += Core.abodeBonus(G, "luck") + Core.techBonus(G, "fortune") + Core.treeB(G, "luck") + Core.traitB(G, "luck") + Core.hyB(G, "luck") + Core.conB(G, "luck") + Core.artB(G, "luck")
	if G.gamepasses and G.gamepasses.luckyStar then l += 0.5 end
	return l
end

-- ───────────────────────────── alignment
Core.ALIGN = {
	{ rank = -7, min = -250, max = -200, id = "hde", name = "Heaven Defying Evil", col = { 140, 0, 60 } },
	{ rank = -6, min = -199, max = -150, id = "calamitous", name = "Calamitous", col = { 160, 20, 80 } },
	{ rank = -5, min = -149, max = -100, id = "demonic", name = "Demonic", col = { 180, 40, 100 } },
	{ rank = -4, min = -99, max = -60, id = "sinister", name = "Sinister", col = { 200, 60, 60 } },
	{ rank = -3, min = -59, max = -30, id = "malicious", name = "Malicious", col = { 220, 80, 80 } },
	{ rank = -2, min = -29, max = -10, id = "wicked", name = "Wicked", col = { 220, 120, 120 } },
	{ rank = -1, min = -9, max = -5, id = "wayward", name = "Wayward", col = { 220, 160, 160 } },
	{ rank = 0, min = -4, max = 4, id = "neutral", name = "Neutral", col = { 170, 170, 175 } },
	{ rank = 1, min = 5, max = 9, id = "lawful", name = "Lawful", col = { 180, 220, 255 } },
	{ rank = 2, min = 10, max = 29, id = "orthodox", name = "Orthodox", col = { 140, 200, 255 } },
	{ rank = 3, min = 30, max = 59, id = "righteous", name = "Righteous", col = { 100, 180, 255 } },
	{ rank = 4, min = 60, max = 99, id = "benevolent", name = "Benevolent", col = { 80, 210, 180 } },
	{ rank = 5, min = 100, max = 149, id = "saintly", name = "Saintly", col = { 120, 240, 160 } },
	{ rank = 6, min = 150, max = 199, id = "virtue", name = "Divine Virtue", col = { 200, 255, 160 } },
	{ rank = 7, min = 200, max = 250, id = "dao", name = "Heavenly Dao", col = { 255, 255, 180 } },
}
function Core.align(k)
	k = k or 0
	local f = k > 0 and math.max(1, math.floor(k)) or k < 0 and math.min(-1, math.ceil(k)) or 0
	f = clamp(f, -250, 250)
	for _, a in ipairs(Core.ALIGN) do if f >= a.min and f <= a.max then return a end end
	return Core.ALIGN[8]
end
function Core.alignName(rank) for _, a in ipairs(Core.ALIGN) do if a.rank == rank then return a.name end end return "Neutral" end

-- ───────────────────────────── Qi curve
-- Qi numbers stay huge (x20 per realm) for spectacle. What you FEEL is the click target: presses per stage at x1.
-- Expected multiplier at realm m is about 1.5 * 1.3^m, so a player who keeps up spends ~35 presses on a stage everywhere;
-- falling behind on stones / work / house / weapon makes it slower, getting ahead makes it faster.
Core.BASE, Core.REALM, Core.STAGE = 5000, 20, 1.12          -- part 54: was 50. Bigger numbers, so that one press can be a small part of a stage
Core.STAGES = 10          -- v15: ten minor stages in every realm
-- a realm is a leap (vitality x2.4, attack x3); a stage inside it is a step (x1.04, x1.06)
function Core.hpBase(maj, min) return 50 * 2.4 ^ (maj or 0) * 1.04 ^ (min or 0) end
function Core.atkBase(maj, min) return 5 * 3 ^ (maj or 0) * 1.06 ^ (min or 0) end
function Core.qiNeed(maj, min) return math.max(1, math.floor(Core.BASE * Core.REALM ^ maj * Core.STAGE ^ min)) end
-- part 54: cultivation is slow enough for the story to happen in. A player who keeps up spends about 15 minutes on the mortal realm,
-- 25 to 60 on each of the next six, and hours at the top (test/speed.luau prints the table; tune it here and nowhere else).
Core.PACE = { 2.8, 1.2, 1.225 }          -- at the start, what is added by realm 6, growth per realm
function Core.clickTarget(maj) maj = maj or 0; return (80 + 130 * math.min(1, maj / 3)) * Core.PACE[3] ^ maj * (Core.PACE[1] + Core.PACE[2] * math.min(1, maj / 6)) end
-- seconds between two presses: agility and haste help, but nobody presses faster than the breath allows
function Core.pressTime(agi, cut, haste) return math.max(0.55, (0.9 - math.min(0.2, ((agi or 1) - 1) * 0.005) - math.min(0.25, (cut or 0) * 0.5)) * (1 - math.min(0.35, haste or 0))) end
function Core.expectedMult(maj) return 1.5 * 1.3 ^ (maj or 0) end

-- ───────────────────────────── what the ranks DO
-- bloodline / element / weapon rank 1 (Common) .. 9 (Divine)
Core.BLOOD = {
	qi = { 1, 1.08, 1.2, 1.38, 1.6, 1.9, 2.4, 3.3, 5 }, hp = { 1, 1.1, 1.25, 1.5, 1.8, 2.2, 2.9, 4, 6.5 },
	brk = { 0, 0.01, 0.02, 0.035, 0.05, 0.065, 0.08, 0.1, 0.13 },
	text = { "Steady pulse: no bonus.", "+1% major breakthrough.", "+2% breakthrough.", "AWAKENING: burn your blood for x1.5 Qi (60 s).", "Awakening x1.75, +5% breakthrough.", "Awakening x2, heals 2% per round in combat.",
		"REVIVE once per battle at 30% HP.", "Awakening x3, lifesteal 10%.", "Awakening x4. The first failed tribulation each realm costs nothing." },
	awaken = { 0, 0, 0, 1.5, 1.75, 2, 2.4, 3, 4 },
}
Core.ELEM = {
	each = { 0.02, 0.04, 0.08, 0.15, 0.24, 0.38, 0.65, 1.1, 2 }, proc = { 0.01, 0.015, 0.02, 0.03, 0.04, 0.05, 0.065, 0.08, 0.1 }, atk = { 0.02, 0.04, 0.07, 0.11, 0.16, 0.22, 0.3, 0.4, 0.55 },
	text = { "Resonance 1%: a press gives x3.", "Resonance 1.5%.", "Resonance 2%, status in battle.", "Resonance 3%.", "Resonance 4%.", "Resonance 5%, status lasts longer.", "Resonance 6.5%.", "Resonance 8%.", "Resonance 10%, statuses always land." },
}
for i = 1, 9 do Core.ELEM.text[i] = ("Resonance %.1f%% (a press gives x3), battle ATK +%d%%, Qi +%d%%"):format(Core.ELEM.proc[i] * 100, Core.ELEM.atk[i] * 100, Core.ELEM.each[i] * 100) end
Core.WEAP = {
	qi = { 1.02, 1.05, 1.1, 1.18, 1.28, 1.42, 1.65, 2, 2.8 }, atk = { 0.1, 0.16, 0.25, 0.38, 0.55, 0.8, 1.2, 1.8, 3 }, crit = { 0.03, 0.04, 0.05, 0.07, 0.09, 0.11, 0.14, 0.18, 0.24 },
	ult = { 1, 1.08, 1.18, 1.3, 1.45, 1.65, 1.9, 2.25, 2.8 }, cap = { 5, 6, 8, 10, 12, 14, 16, 18, 20 },
}
-- ───────────────────────────── traits: what makes one Rare different from another, and a Divine worth the wait
Core.TRAITS = {
	flow = { "Flow", "qi", "Qi +%g%%", { 0.02, 0.035, 0.05, 0.08, 0.12, 0.17, 0.25, 0.38, 0.6 } }, might = { "Might", "atk", "Attack +%g%%", { 0.03, 0.05, 0.08, 0.12, 0.17, 0.24, 0.35, 0.5, 0.8 } },
	vigor = { "Vigor", "hp", "Vitality +%g%%", { 0.03, 0.05, 0.08, 0.12, 0.17, 0.24, 0.35, 0.5, 0.8 } }, fortune = { "Fortune", "luck", "Luck +%g%%", { 0.01, 0.02, 0.03, 0.05, 0.07, 0.1, 0.14, 0.2, 0.3 } },
	["break"] = { "Breakthrough", "brk", "Realm breakthrough +%g%%", { 0.002, 0.003, 0.005, 0.008, 0.011, 0.015, 0.02, 0.027, 0.04 } }, wealth = { "Wealth", "stones", "Stone income +%g%%", { 0.04, 0.06, 0.1, 0.15, 0.21, 0.3, 0.42, 0.6, 1 } },
	edge = { "Edge", "crit", "Critical chance +%g%%", { 0.005, 0.008, 0.012, 0.017, 0.022, 0.03, 0.038, 0.05, 0.07 } }, guard = { "Guard", "guard", "Battle damage taken -%g%%", { 0.01, 0.015, 0.02, 0.03, 0.04, 0.05, 0.065, 0.08, 0.11 } },
	drain = { "Drain", "drain", "Lifesteal +%g%%", { 0.004, 0.006, 0.01, 0.014, 0.018, 0.024, 0.032, 0.042, 0.06 } }, haste = { "Haste", "haste", "Cultivate %g%% faster", { 0.005, 0.01, 0.015, 0.02, 0.03, 0.04, 0.05, 0.065, 0.09 } },
	mind = { "Mind", "mind", "Ultimate charges %g%% faster", { 0.02, 0.03, 0.05, 0.08, 0.11, 0.15, 0.2, 0.27, 0.4 } },
}
local TORDER = { "flow", "might", "vigor", "fortune", "break", "wealth", "edge", "guard", "drain", "haste", "mind" }
local TCOUNT = { 1, 1, 2, 2, 2, 2, 3, 3, 4 }
Core.SIGNS = {
	{ "tide", "Rising Tide", "start every battle with 3 more Focus" }, { "iron", "Iron Hour", "the first blow in a battle does nothing to you" }, { "reap", "Reaper", "battles leave one more thing behind" }, { "fate", "Fate's Ear", "every roll counts twice toward a guarantee" },
	{ "dawn", "Long Dawn", "what you gain while away is doubled" }, { "twin", "Twin Breath", "8% of presses count double" }, { "master", "Old Hands", "weapon mastery grows half again as fast" },
}
local function thash(s) local h = 7; for i = 1, #s do h = (h * 31 + s:byte(i)) % 1000003 end return h end
function Core.traits(x)
	local r = x and RANK[x.rarity or ""] or 0
	if r == 0 then return {} end
	local ids, out = {}, {}
	if type(x.traits) == "string" then for w in x.traits:gmatch("%a+") do table.insert(ids, w) end
	else local h = thash(tostring(x.id or x.name)); for i = 1, TCOUNT[r] do local t = TORDER[(h + i * 4) % #TORDER + 1]; if not table.find(ids, t) then table.insert(ids, t) end end end
	for _, t in ipairs(ids) do local T = Core.TRAITS[t]; if T then table.insert(out, { id = t, name = T[1], stat = T[2], v = T[4][r], text = T[3]:format(math.floor(T[4][r] * 1000 + 0.5) / 10) }) end end
	return out
end
function Core.sign(x) if not x or (RANK[x.rarity or ""] or 0) < 7 then return nil end return Core.SIGNS[thash(tostring(x.id or x.name)) % #Core.SIGNS + 1] end
function Core.loadout(G)
	local L = {}
	for _, k in ipairs({ "bloodline", "weapon", "clan" }) do if type(G[k]) == "table" then table.insert(L, { G[k], 1 }) end end
	for _, p in ipairs(Core.Life and G.forest and Core.Life.petItems(G) or {}) do table.insert(L, p) end
	local seen, els = {}, {}
	for _, e in ipairs(Core.elemSource and Core.elemSource(G) or {}) do if not seen[e.id] then seen[e.id] = true; table.insert(els, e) end end
	table.sort(els, function(a, b) local x, y = RANK[a.rarity or ""] or 0, RANK[b.rarity or ""] or 0; if x ~= y then return x > y end return tostring(a.id) < tostring(b.id) end)
	for i = 1, math.min(5, #els) do table.insert(L, { els[i], 0.5 }) end          -- your five best elements, at half strength
	return L
end
local tcache = { t = -1 }
local function tsum(G)
	if tcache.G == G and os.clock() - tcache.t < 0.5 then return tcache end
	tcache = { G = G, t = os.clock(), s = {}, sg = {} }
	for _, p in ipairs(Core.loadout(G)) do
		for _, t in ipairs(Core.traits(p[1])) do tcache.s[t.stat] = (tcache.s[t.stat] or 0) + t.v * p[2] end
		local g = Core.sign(p[1]); if g then tcache.sg[g[1]] = true end
	end
	return tcache
end
function Core.traitB(G, stat) return tsum(G).s[stat] or 0 end
function Core.hasSign(G, id) return tsum(G).sg[id] == true end
function Core.traitText(x)
	local o = {}
	for _, t in ipairs(Core.traits(x)) do table.insert(o, t.text) end
	local g = Core.sign(x)
	return table.concat(o, "     "), g and (g[2] .. ": " .. g[3]) or nil
end
-- essence: what a discarded roll leaves behind, and what it buys
Core.ESSENCE = { 1, 2, 5, 12, 25, 45, 90, 200, 500 }
Core.ESSROLL = { { "Epic or better", 250, 4 }, { "Legendary or better", 1200, 7 }, { "Mythic or better", 4000, 8 } }          -- v2 (2026-12-15): every roll now gives essence, so these cost about four times more
function Core.giveEssence(G, x, k) local n = math.floor((Core.ESSENCE[math.max(1, RANK[x and x.rarity or ""] or 1)]) * (k or 1)); G.essence = (G.essence or 0) + n; return n end
function Core.bloodRank(G) return Core.rank(G.bloodline and G.bloodline.rarity) end
function Core.weaponRank(G) return Core.rank(G.weapon and G.weapon.rarity) end

-- ───────────────────────────── the house
Core.HOUSES = {
	{ name = "Thatched Hut", cost = 0, realm = 0, qi = 0, desc = "A roof, a mat, and a draught under the door." },
	{ name = "Bamboo Cottage", cost = 2500, realm = 0, qi = 0.08, desc = "Split bamboo walls. The wind outside sounds like breathing." },
	{ name = "Timber Courtyard", cost = 2e4, realm = 1, qi = 0.18, desc = "A walled yard with a well, and room to train." },
	{ name = "Stone Manor", cost = 2.5e5, realm = 3, qi = 0.32, desc = "Quarried stone that holds the day's Qi through the night." },
	{ name = "Jade Pavilion", cost = 4e6, realm = 5, qi = 0.5, desc = "Jade pillars hum when you meditate." },
	{ name = "Cloud Terrace", cost = 6e7, realm = 8, qi = 0.75, desc = "Built above the mist line. Cranes nest in the eaves." },
	{ name = "Spirit Mountain Estate", cost = 1e9, realm = 11, qi = 1.1, desc = "A whole peak, veined with spirit stone." },
	{ name = "Floating Palace", cost = 2.5e10, realm = 15, qi = 1.6, desc = "It left the ground the day the last array was lit." },
	{ name = "Heavenly Citadel", cost = 8e11, realm = 19, qi = 2.3, desc = "Nine gates. Even the tribulation clouds go round." },
	{ name = "Origin Realm", cost = 3e13, realm = 24, qi = 3.4, desc = "Not a house any more. A small world with your name on it." },
}
-- facility levels are capped at houseTier * 2 (20 at the Origin Realm)
function Core.abode(G)
	local a = G.abode
	if type(a) ~= "table" then a = {}; G.abode = a end
	a.level = clamp(a.level or 1, 1, #Core.HOUSES); a.up = a.up or {}; a.rooms = a.rooms or { "Main Chamber" }
	return a
end
function Core.abodeBonus(G, stat) return Core.Life and Core.Life.houseBonus(G, stat) or 0 end
function Core.canUpgradeHouse(G)
	local a = Core.abode(G); local n = Core.HOUSES[a.level + 1]
	if not n then return false, "MAX" end
	if (G.majorRealm or 0) < n.realm then return false, "Needs realm " .. (n.realm + 1) end
	if (G.spiritStones or 0) < n.cost then return false, "Need " .. Core.fmt(n.cost) end
	return true
end
function Core.upgradeHouse(G)
	local ok, why = Core.canUpgradeHouse(G); if not ok then return false, why end
	local a = Core.abode(G); local n = Core.HOUSES[a.level + 1]
	G.spiritStones -= n.cost; a.level += 1
	return true, n
end

-- ───────────────────────────── stones: meridian investment (endless, so stones always matter)
function Core.meridianCost(n) return math.floor(600 * 1.55 ^ n) end
function Core.meridianMult(n) return 1 + 0.05 * n + 0.0015 * n * n end
function Core.incomeMult(G)
	local m = 1 + Core.hyB(G, "stones") + Core.conB(G, "stones") + Core.artB(G, "stones") + Core.traitB(G, "stones") + Core.treeB(G, "purse") + Core.techBonus(G, "purse") + ((G.sectData and G.sectData.ssGainMult or 1) - 1) + Core.abodeBonus(G, "stones") + (G.workData and G.workData.level or 0) * 0.03
	for id, v in pairs(G.incomeUpgrades or {}) do if v and tostring(id):find("inc") then m += 0.5 end end
	if G.gamepasses then if G.gamepasses.supremeTalent then m *= 2 elseif G.gamepasses.chosenTalent then m *= 1.5 end end
	return m
end

-- ───────────────────────────── techniques (stones, 20 levels each)
Core.TECHS = {
	{ id = "breath", name = "Deep Breathing", per = 0.08, base = 800, desc = "Qi" }, { id = "marrow", name = "Marrow Washing", per = 0.05, base = 700, desc = "Vitality" }, { id = "bone", name = "Bone Forging", per = 0.05, base = 1200, realm = 1, desc = "Attack" },
	{ id = "purse", name = "Merchant's Eye", per = 0.06, base = 1000, desc = "Stone income" }, { id = "calm", name = "Calm Mind", per = 0.005, base = 4000, realm = 2, desc = "Realm breakthrough" }, { id = "flow", name = "Flowing Hands", per = 0.015, base = 3000, realm = 1, desc = "Faster cultivation button" },
	{ id = "fortune", name = "Reading Omens", per = 0.015, base = 9000, realm = 3, desc = "Roll luck" }, { id = "edge", name = "Keen Edge", per = 0.04, base = 8000, realm = 3, desc = "Ultimate damage" },
}
function Core.tech(G, id) return (G.techs and G.techs[id]) or 0 end
function Core.techBonus(G, id) for _, t in ipairs(Core.TECHS) do if t.id == id then return Core.tech(G, id) * t.per end end return 0 end
function Core.canTech(G, t)
	local l = Core.tech(G, t.id); if l >= 20 then return false, "MAX" end
	if (G.majorRealm or 0) < (t.realm or 0) then return false, "Realm " .. t.realm + 1 end
	local c = math.floor(t.base * 2.1 ^ l); if (G.spiritStones or 0) < c then return false, Core.fmt(c), c end
	return true, nil, c
end
function Core.buyTech(G, t) local ok, _, c = Core.canTech(G, t); if not ok then return false end; G.spiritStones -= c; G.techs = G.techs or {}; G.techs[t.id] = Core.tech(G, t.id) + 1; return true end
-- what a sect REALLY does (the old cards promised effects that nothing ever applied)
function Core.sectFacts(s)
	local good, bad = {}, {}
	local q = (s.qiMult or 1) - 1
	if q > 0 then table.insert(good, ("Qi +%.0f%%"):format(q * 40)) end
	local g = (s.ssGainMult or 1) - 1; if g ~= 0 then table.insert(g > 0 and good or bad, ("Stones %+.0f%%"):format(g * 100)) end
	local h = (s.hpMult or 1) - 1; if h ~= 0 then table.insert(h > 0 and good or bad, ("Vitality %+.0f%%"):format(h * 100)) end
	if (s.hpRegen or 0) > 0 then table.insert(good, "Heals as you cultivate") end
	if (s.karmaGain or 0) > 0 then table.insert(good, ("Karma +%.2f a press"):format(s.karmaGain * 0.03)) end
	if (s.karmaDrain or 0) > 0 then table.insert(bad, ("Karma -%.2f a press"):format(s.karmaDrain * 0.03)) end
	if (s.talentFlat or 0) > 0 then table.insert(good, "Talent +" .. s.talentFlat .. " at rebirth") end
	if (s.insightMult or 1) > 1 then table.insert(good, "Insight comes easier") end
	return good, bad
end
function Core.sectPress(G) local s = G.sectData; if not s then return end; local k = ((s.karmaGain or 0) - (s.karmaDrain or 0)) * 0.03; if k ~= 0 then G.karma = math.clamp((G.karma or 0) + k, -250, 250) end; if (s.hpRegen or 0) > 0 then G.hp = math.min(G.hpMax or 50, (G.hp or 0) + (G.hpMax or 50) * 0.01) end; if (s.insightMult or 1) > 1 then G.insight = math.min(G.insightMax or 50, (G.insight or 0) + 0.02) end end
function Core.sectMult(G, s)
	if not s then return 1 end
	local m = (1 + ((s.qiMult or 1) - 1) * 0.4) * (G.sect and G.sect.rankMultiplier or 1)
	if s.path and G.path and s.path ~= G.path and G.path ~= "none" then m = 1 + (m - 1) * 0.6 end          -- a guest of another path gains less
	if G.sect and G.sect.pactBonusActive then m += G.sect.pactQiBonus or 0 end
	return math.max(0.5, m)
end

-- ───────────────────────────── path tree (2 points per rebirth; every node is read somewhere in this file)
Core.TREE = {
	{ id = "qi", name = "Old Breath", tier = 1, per = 0.06, desc = "Qi" }, { id = "hp", name = "Remembered Body", tier = 1, per = 0.05, desc = "Vitality" }, { id = "atk", name = "Hands That Know", tier = 1, per = 0.05, desc = "Attack" }, { id = "purse", name = "Buried Coins", tier = 1, per = 0.06, desc = "Stone income" },
	{ id = "bone", name = "Ancestral Bone", tier = 2, per = 150, flat = true, desc = "Lowest talent you can be born with" }, { id = "luck", name = "Second Guess", tier = 2, per = 0.02, desc = "Roll luck" }, { id = "brk", name = "Seen This Storm", tier = 2, per = 0.008, desc = "Realm breakthrough" }, { id = "mind", name = "Long Memory", tier = 2, per = 4, flat = true, desc = "Insight capacity" },
	{ id = "deeds", name = "Unforgotten", tier = 3, per = 0.05, desc = "More of your deeds kept at rebirth" }, { id = "story", name = "Scar Tissue", tier = 3, per = 0.025, desc = "More story Qi kept at rebirth" }, { id = "work", name = "Old Trades", tier = 3, per = 0.1, desc = "Work experience" }, { id = "mast", name = "The Grip Remembers", tier = 3, per = 0.1, desc = "Weapon mastery gained" },
	{ id = "off", name = "Dreaming Vessel", tier = 4, per = 0.04, desc = "Offline cultivation" }, { id = "house", name = "House of Ages", tier = 4, per = 0.03, desc = "Cheaper facilities" }, { id = "nir", name = "Ember Heart", tier = 4, per = 0.1, desc = "Nirvana's fire" }, { id = "all", name = "The One Who Returns", tier = 4, per = 0.05, desc = "Qi" },
}
Core.TREE_MAX, Core.TREE_GATE = 10, 5          -- 5 levels in a tier open the next
function Core.treeB(G, id) local l = G.tree and G.tree[id] or 0; if l == 0 then return 0 end; for _, t in ipairs(Core.TREE) do if t.id == id then return l * t.per end end return 0 end
function Core.treeTier(G, tier) local n = 0; for _, t in ipairs(Core.TREE) do if t.tier == tier then n += G.tree and G.tree[t.id] or 0 end end return n end
function Core.canTree(G, t)
	if (G.tree and G.tree[t.id] or 0) >= Core.TREE_MAX then return false, "Complete" end
	if t.tier > 1 and Core.treeTier(G, t.tier - 1) < Core.TREE_GATE then return false, Core.TREE_GATE - Core.treeTier(G, t.tier - 1) .. " more in tier " .. t.tier - 1 end
	if (G.reincPoints or 0) < t.tier then return false, t.tier .. " point" .. (t.tier > 1 and "s" or "") end
	return true
end
-- old trees are refunded once: two points for every life already lived
function Core.migrateTree(G) if not G.tree then G.tree = {}; G.reincTreeLevels, G.reincTreeNodes = {}, {}; G.reincPoints = (G.reincarnations or 0) * 2 end end

-- ───────────────────────────── work mastery
function Core.work(G) G.workData = G.workData or { level = 0, xp = 0, streak = 0, done = 0 }; return G.workData end
function Core.workNeed(l) return math.floor(8 + l * 4 + l ^ 1.6) end
function Core.addWork(G, xp)
	local w = Core.work(G); w.xp += xp * (1 + Core.treeB(G, "work")); w.done += 1
	local up = 0
	while w.xp >= Core.workNeed(w.level) and w.level < 100 do w.xp -= Core.workNeed(w.level); w.level += 1; up += 1 end
	return up
end
function Core.workMult(G) local l = G.workData and G.workData.level or 0; return 1 + 0.015 * l + (l // 10) * 0.05 end

-- ───────────────────────────── weapon
function Core.weaponData(G) G.weaponData = G.weaponData or { refine = 0, mastery = 0, xp = 0 }; return G.weaponData end
function Core.masteryNeed(l) return math.floor(20 * 1.22 ^ l) end
function Core.addMastery(G, n)
	if Core.hasSign(G, "master") then n = n * 1.5 end
	
	if not G.weapon then return 0 end
	local w, up = Core.weaponData(G), 0
	w.xp += n * (1 + Core.treeB(G, "mast"))
	while w.xp >= Core.masteryNeed(w.mastery) and w.mastery < 50 do w.xp -= Core.masteryNeed(w.mastery); w.mastery += 1; up += 1 end
	return up
end
function Core.weaponStats(G)
	local r = Core.weaponRank(G)
	if r == 0 then return { qi = 1, atk = 0, crit = 0.02, ult = 1, cap = 0, rank = 0 } end
	local d, f = Core.weaponData(G), 1 + Core.abodeBonus(G, "weapon")
	local k = (1 + 0.08 * d.refine + 0.015 * d.mastery) * f
	return { qi = 1 + (Core.WEAP.qi[r] - 1) * k, atk = Core.WEAP.atk[r] * k, crit = Core.WEAP.crit[r] + 0.002 * d.mastery + Core.traitB(G, "crit") + Core.hyB(G, "crit") + Core.conB(G, "crit"), ult = Core.WEAP.ult[r] * (1 + 0.02 * d.mastery), cap = Core.WEAP.cap[r], rank = r }
end
function Core.refineCost(G) local d = Core.weaponData(G); return math.floor(500 * 1.8 ^ d.refine * (1 + Core.weaponRank(G) * 0.5)) end
function Core.refineChance(G) local d = Core.weaponData(G); return clamp(1 - 0.05 * math.max(0, d.refine - 2) + Core.abodeBonus(G, "weapon") * 0.5 + (d.fail or 0) * 0.06, 0.25, 1) end
function Core.refine(G, rnd)
	local s, d = Core.weaponStats(G), Core.weaponData(G)
	if s.rank == 0 then return false, "No weapon soul" end
	if d.refine >= s.cap then return false, "This weapon's rank caps refinement at +" .. s.cap end
	local c = Core.refineCost(G)
	if (G.spiritStones or 0) < c then return false, "Need " .. Core.fmt(c) .. " stones" end
	G.spiritStones -= c
	if (rnd or math.random)() <= Core.refineChance(G) then d.refine += 1; d.fail = 0; return true end
	d.fail = (d.fail or 0) + 1
	return false, "The refinement cracked. The next try is +6% likelier.", true
end
-- ultimates: one family per weapon type, three forms unlocked by mastery 0 / 10 / 25
Core.ULTS = {
	sword = { "Moonlit Severance", "Thousand Falling Blades", "One Sword Divides Heaven" }, spear = { "Dragon Pierces Cloud", "Storm of Spears", "World-Nailing Lance" },
	fist = { "Mountain Collapse", "Hundred Thunder Palms", "Fist of the First Dawn" }, bow = { "Crescent Volley", "Star Hunting Arrow", "Arrow That Already Landed" },
	staff = { "Sea-Turning Sweep", "Pillar of Four Winds", "Heaven-Bearing Column" }, sabre = { "Crimson Tide", "Wolf Moon Cleave", "Horizon Ends Here" },
	whip = { "Serpent Coil", "Nine-Tailed Lash", "Binding of Fate" }, hidden = { "Rain of Needles", "Shadow Bloom", "Death Forgets Your Name" },
	dual = { "Twin Swallow Dance", "Yin-Yang Storm", "Mirror of Two Suns" }, body = { "Iron Body Rush", "Titan's Descent", "Undying Vessel" },
	dagger = { "Ghost Step Cut", "Heartseeker", "The Unseen Ninth Wound" }, blunt = { "Earth Drum", "Meteor Hammer", "Gong of Judgement" },
}
Core.ULT_FORMS = { { mastery = 0, mult = 4, charge = 100 }, { mastery = 10, mult = 7.5, charge = 130 }, { mastery = 25, mult = 14, charge = 170 } }
function Core.ult(G)
	if not G.weapon then return nil end
	local t, d = G.weapon.weaponType or "sword", Core.weaponData(G)
	if t == "saber" then t = "sabre" end
	local f = 1
	for i, x in ipairs(Core.ULT_FORMS) do if d.mastery >= x.mastery then f = i end end
	local form = Core.ULT_FORMS[f]
	return { name = (Core.ULTS[t] or Core.ULTS.sword)[f], form = f, mult = form.mult * Core.weaponStats(G).ult * (1 + Core.techBonus(G, "edge")), charge = form.charge, next = Core.ULT_FORMS[f + 1] }
end

-- ───────────────────────────── multiplier (every source, in order; the Stats tab prints this list)
Core.SOFTEN = 0.7          -- part 54: was 0.85. v26 balance: each Qi factor above x1 is raised to this power
local direct          -- part 57: bonuses that are not squeezed (see Core.speed)
function Core.breakdown(G, extra)
	extra = extra or {}
	local L = {}
	local function add(name, v, tip) table.insert(L, { name = name, mult = v, tip = tip }) end
	local t = math.max(1, G.talent or 1)
	local gp = (G.gamepasses and (G.gamepasses.supremeTalent and 4 or G.gamepasses.chosenTalent and 2)) or 1
	add("Talent", 1 + ((t / 100) ^ 0.7) * 0.6 * gp, "Innate. Rolled each life; helps every realm but no longer decides the game alone.")
	add("Path", (G.path == "demon" and 1.35) or (G.path == "beast" and 1.22) or (G.path == "human" and 1.15) or (G.path == "architect" and 1.28) or (G.path == "weaver" and 1.25) or 1, "Architect 1.28, Weaver 1.25, Demon 1.35, Beast 1.22, Human 1.15 (humans fail breakthroughs less).")
	if G.hybridPath and Core.Life then add("Hybrid lineage", Core.Life.hyQi(G), "Raise harmony in the Hybrid tab.") end
	local br = Core.bloodRank(G)
	if br > 0 then add("Bloodline (" .. G.bloodline.rarity .. ")", 1 + (Core.BLOOD.qi[br] - 1) * (1 + Core.abodeBonus(G, "blood")) + math.max(0, (extra.bloodQi or 1) - 1) * 0.25) end
	if extra.clan and extra.clan > 1 then add("Clan", 1 + (extra.clan - 1) * 0.5) end
	local seen, es, best = {}, 0, 0
	for _, e in ipairs(extra.elements or {}) do
		local r = Core.rank(e.rarity); if r > 0 then es += Core.ELEM.each[r] * (seen[e.id] and 0.25 or 1); seen[e.id] = true; best = math.max(best, r) end
	end
	if es > 0 then add("Elements", 1 + es, "Duplicates count for a quarter.") end
	if G.elementAffinity then add("Affinity", 1 + (G.elementAffinity.multBonus or 0) * 0.5) end
	local ws = Core.weaponStats(G)
	if ws.rank > 0 then add("Weapon soul", ws.qi, "Refine and master it in the Weapon tab.") end
	local tb = Core.traitB(G, "qi"); if tb > 0 then add("Traits", 1 + tb, "From your bloodline, weapon, clan and five best elements.") end
	local inc = 0; local tq = 1 + Core.tech(G, "breath") * 0.08; if tq > 1 then add("Techniques", tq) end
	for _, u in ipairs(extra.incomeUpgrades or {}) do if G.incomeUpgrades and G.incomeUpgrades[u.id] and u.effect == "qiMultFlat" then inc += u.value or 0 end end
	local old = 0; for id, v in pairs(G.incomeUpgrades or {}) do if v and tostring(id):find("_qi") then old += 1 end end; if old > 0 then add("Old stone breathing", 1 + old * 0.06) end
	local tr = (1 + Core.treeB(G, "qi")) * (1 + Core.treeB(G, "all")); if tr > 1 then add("Path tree", tr) end
	local sc = 0; for _ in pairs(G.secrets or {}) do sc += 1 end; if sc > 0 then add("Secrets understood", 1 + sc * 0.02) end
	if (G.meridians or 0) > 0 then add("Meridian tempering", Core.meridianMult(G.meridians), "Bought with Spirit Stones, no limit.") end
	if (G.workData and G.workData.level or 0) > 0 then add("Work mastery", Core.workMult(G), "Every job done hardens the body and mind.") end
	local a = Core.abode(G)
	local hq = Core.HOUSES[a.level].qi + Core.abodeBonus(G, "qi")
	if hq > 0 then add("Abode", 1 + hq, "The house, and everything built in its yard.") end
	local b = G.body or {}
	add("Body", 1 + ((b.spiritRes or 1) - 1) * 0.01 + ((b.qiAffinity or 1) - 1) * 0.012)
	local con = Core.conB(G, "qi"); if con ~= 0 then add("Constitution", math.max(0.4, 1 + con), "Every constitution your story gave you.") end
	if (G.questMultBonus or 0) > 0 then add("Quests", 1 + (G.questMultBonus) ^ 0.75 * 0.2) end
	if extra.sect and extra.sect ~= 1 then add("Sect", extra.sect) end
	if (G.storyQi or 0) ~= 0 then add("Story deeds", math.max(0.5, 1 + G.storyQi)) end
	if (G.reincarnations or 0) > 0 then add("Reincarnation", (extra.reinc or 1) * (1 + 0.12 * G.reincarnations) + math.min(5, (G.reincMultBonus or 0)) * 0.1) end
	if (G.nirvanas or 0) > 0 then add("Nirvana", 1 + 1.5 * G.nirvanas ^ 0.85 * (1 + Core.treeB(G, "nir"))) end
	local al = Core.align(G.karma)
	if al.rank ~= 0 then add("Alignment: " .. al.name, 1 + math.abs(al.rank) * 0.02, "Walking far in either direction has power.") end
	if (G.taintBreakthroughs or 0) > 0 then add("Demonic taint", G.taintDebuffMult or 0.8) end
	if G.flags and G.flags.hard then add("The world's grudge (HARD)", 0.6, G.flags.pro_asked_hard and "You asked the world not to go easy on you. It listened." or "You were rude to the world that called you. It noticed.") end          -- v27
	do local x = G.flags and type(G.flags.load) == "table" and require(game:GetService("ReplicatedStorage").XianLoad).worn(G); if x then add("Training weights", x.qi, x.name .. ". They train your Will instead. Take them off under Breath & Vow.") end end          -- part 63
	local boost = 1
	for _, x in ipairs(G.activeBoosts or {}) do if (x.endsAt or 0) > (extra.now or 0) then boost += x.qiMultBonus or 0 end end
	if boost > 1 then add("Pills and boosts", boost) end
	if extra.awaken and extra.awaken > 1 then add("Blood awakening", extra.awaken) end
	if extra.surge then add("Qi Surge", 5) end
	local total, d = 1, 1
	for _, x in ipairs(L) do if x.mult > 1 then x.mult = x.mult ^ Core.SOFTEN end; total *= x.mult; if x.name == "Pills and boosts" or x.name == "Blood awakening" or x.name == "Qi Surge" or x.name == "The world's grudge (HARD)" or x.name == "Training weights" or x.name == "Demonic taint" then d *= x.mult end end
	if gp > 1 then d *= ((1 + ((t / 100) ^ 0.7) * 0.6 * gp) / (1 + ((t / 100) ^ 0.7) * 0.6)) ^ Core.SOFTEN end
	direct[G] = d          -- v26: every bonus is softened, so big stacks stay sane
	return math.max(1, total), L, best
end
function Core.atk(maj, min, talent, str) return math.floor(Core.atkBase(maj, min) * (1 + (talent or 1) / 20000) * (1 + ((str or 1) - 1) * 0.02)) end
-- part 57: what an ordinary cultivator of a realm has gathered in bonuses (measured by test/speed.luau)
local ORD = { { 0, 3.2 }, { 1, 3.8 }, { 3, 5.8 }, { 6, 10.2 }, { 10, 20 }, { 15, 45 }, { 20, 86 }, { 25, 187 }, { 29, 290 } }
function Core.ordinary(maj)
	maj = math.max(0, maj or 0)
	for i = 2, #ORD do local a, b = ORD[i - 1], ORD[i]; if maj <= b[1] or i == #ORD then local k = (maj - a[1]) / (b[1] - a[1]); return a[2] * (b[2] / a[2]) ^ k end end
end
-- How much of your multiplier the body can use. Against an ordinary cultivator: twice the bonuses = a third faster, ten times = 2.6 times as fast, a hundred times = 7 times.
-- Pills, surges, awakenings, paid talent and the HARD grudge are not squeezed: they do exactly what they say.
Core.USE = 0.42
direct = setmetatable({}, { __mode = "k" })
function Core.speed(G, mult) local E, d = Core.ordinary(G.majorRealm or 0), direct[G] or 1; return (math.max(0.01, mult / d) / E) ^ Core.USE * d end          -- 1 = as fast as an ordinary cultivator of your realm
function Core.presses(G, mult) return Core.clickTarget(G.majorRealm or 0) / (Core.ordinary(G.majorRealm or 0) * Core.speed(G, mult)) end
function Core.gain(G, mult) return math.max(1, Core.qiNeed(G.majorRealm or 0, G.minorRealm or 0) / Core.clickTarget(G.majorRealm or 0) * Core.ordinary(G.majorRealm or 0) * Core.speed(G, mult) * (1 + math.min(0.5, ((G.body and G.body.strength or 1) - 1) * 0.005))) end

-- ───────────────────────────── breakthrough: stages are steady, a new REALM is a tribulation
function Core.breakChance(G)
	local c = 0.72 - 0.014 * (G.majorRealm or 0)
	c += (G.path == "human") and 0.06 or 0
	c += math.min(0.12, (G.insight or 0) / math.max(1, G.insightMax or 50) * 0.12)
	c += Core.BLOOD.brk[math.max(1, Core.bloodRank(G))] + Core.abodeBonus(G, "brk") + Core.techBonus(G, "calm") + Core.treeB(G, "brk") + Core.traitB(G, "brk")
	c += (G.breakPity or 0) * 0.08 + (G.breakPill or 0)
	c += Core.hyB(G, "brk") + Core.conB(G, "brk") + Core.artB(G, "brk")
	if G.flags and G.flags.hard then c -= 0.12 end          -- part 57
	return clamp(c, 0.15, 0.99)
end
function Core.tryRealm(G, rnd)
	local c = Core.breakChance(G)
	G.breakPill = 0
	if (rnd or math.random)() <= c then G.breakPity = 0; G.trialUsed = nil; return true, c end
	G.breakPity = (G.breakPity or 0) + 1
	local free = Core.bloodRank(G) >= 9 and not G.trialUsed
	if free then G.trialUsed = true else G.qi = math.floor((G.qi or 0) * ((G.flags and G.flags.hard) and 0.5 or 0.75)); G.hp = math.max(1, math.floor((G.hp or 1) * 0.6)) end
	return false, c, free
end

-- ───────────────────────────── offline cultivation (capped, so it helps without replacing play)
function Core.offline(G, secs, mult)
	if secs < 120 or G.path == "none" then return 0, 0 end
	local cap = 8 * 3600
	local eff = 0.12 + Core.treeB(G, "off") + Core.abodeBonus(G, "offline")
	local presses = math.min(secs, cap) / 1.5 * eff
	local q = math.min(Core.gain(G, mult) * presses, Core.qiNeed(G.majorRealm or 0, G.minorRealm or 0) - (G.qi or 0))
	local stones = math.floor(math.min(secs, cap) / 60 * 4 * 2.2 ^ math.min(G.majorRealm or 0, 12) * Core.incomeMult(G) * (0.5 + eff))
	if Core.hasSign(G, "dawn") then q, stones = q * 2, stones * 2 end
	return math.max(0, q), stones
end

-- ───────────────────────────── hybrids, constitutions and pets live in XianLife; these are the sums everything else reads
function Core.hyB(G, s) return Core.Life and Core.Life.hyB(G, s) or 0 end
function Core.conB(G, s) return Core.Life and Core.Life.conB(G, s) or 0 end
Core.HYBRIDS = setmetatable({}, { __index = function(_, k) return Core.Life and Core.Life.HYBRIDS[k] end })
return Core
