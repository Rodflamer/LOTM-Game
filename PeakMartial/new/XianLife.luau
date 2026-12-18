-- XianLife v15: rules for the things a cultivator lives with: the house and its yard, beasts and pets of the forest, constitutions,
-- and every hybrid of the five paths. No Instances here, so it is tested headless. Core calls in through L.attach(Core).
local L = {}
local Core
local clamp, floor = math.clamp, math.floor

-- ═════════════════════════════════ HOUSE: five upgrades for each house. They are bought once and stay for ever.
-- { id, name, line, stat, value, art, x, y }     x 0..100 across the yard, y 0..1 from the house wall to the front
L.UPS = {
	{ { "mat", "Meditation mat", "A cultivator sits in the yard from dawn.", "qi", 0.08, "mat", 50, 0.55 }, { "jar", "Rain jar", "Sweet water, and a frog.", "hp", 0.06, "jar", 33, 0.18 }, { "post", "Striking post", "Wrapped in rope and stubbornness.", "atk", 0.06, "post", 68, 0.32 }, { "herb1", "Herb bed", "Two herbs every five minutes.", "herbs", 2, "bed", 16, 0.7 }, { "coin", "Coin box", "Under the third floorboard.", "stones", 0.1, "chest", 60, 0.1 } },
	{ { "chime", "Wind chimes", "They ring before guests arrive.", "luck", 0.04, "chime", 40, 0.02 }, { "grove", "Bamboo grove", "It grows while you sleep.", "offline", 0.08, "bamboo", 5, 0.1 }, { "well", "Stone well", "Cold enough to wake the dead.", "hp", 0.1, "well", 80, 0.2 }, { "kettle", "Tea stove", "A cup before every attempt.", "brk", 0.01, "stove", 30, 0.45 }, { "lamps", "Yard lanterns", "Read past dark.", "qi", 0.1, "lamps", 50, 0.06 } },
	{ { "ring", "Sparring ring", "Two of you go round it all day.", "atk", 0.14, "ring", 84, 0.62 }, { "desk", "Scripture desk", "Ink, paper, patience.", "brk", 0.015, "desk", 24, 0.3 }, { "coop", "Spirit hens", "They lay stones. Small ones.", "stones", 0.2, "hens", 10, 0.42 }, { "shelf", "Pill shelf", "Pills last longer in the shade.", "pill", 0.15, "shelf", 72, 0.1 }, { "gate1", "Moon gate", "Walk under it. Breathe.", "qi", 0.14, "gate", 94, 0.02 } },
	{ { "anvil", "Yard forge", "Hot work, honest edges.", "weapon", 0.12, "forge", 90, 0.4 }, { "shrine1", "Ancestor stone", "They approve, on the whole.", "blood", 0.12, "stele", 12, 0.1 }, { "drum", "War drum", "Struck once, at sunrise.", "atk", 0.18, "drum", 76, 0.5 }, { "pool", "Lotus pool", "It remembers your face.", "hp", 0.18, "pond", 20, 0.86 }, { "guest", "Guest bench", "Elders like to be asked to sit.", "sect", 0.25, "bench", 62, 0.8 } },
	{ { "jade", "Jade pillars", "They hum when you sit.", "qi", 0.22, "pillars", 50, 0.02 }, { "garden2", "Terraced garden", "Four more herbs every five minutes.", "herbs", 4, "beds", 8, 0.62 }, { "furn", "Bronze furnace", "It never quite goes out.", "pill", 0.25, "furnace", 36, 0.72 }, { "crane1", "Crane pair", "They came by themselves.", "luck", 0.08, "cranes", 86, 0.82 }, { "vault", "Strongroom", "The door is a formation.", "stones", 0.35, "vault", 66, 0.06 } },
	{ { "bridge", "Cloud bridge", "It is only sometimes there.", "offline", 0.15, "bridge", 96, 0.5 }, { "gong", "Dawn gong", "Wakes what sleeps in the blood.", "blood", 0.2, "gong", 28, 0.06 }, { "koi", "Star koi", "Each one swallowed a wish.", "luck", 0.1, "koi", 24, 0.9 }, { "array", "Gathering array", "Lines of light under the gravel.", "qi", 0.3, "array", 50, 0.55 }, { "dummy", "Iron puppets", "They hit back.", "atk", 0.28, "puppets", 74, 0.72 } },
	{ { "spring", "Spirit spring", "It runs uphill.", "hp", 0.35, "spring", 40, 0.9 }, { "lib", "Open library", "The books choose you.", "brk", 0.025, "library", 14, 0.28 }, { "tree", "Dao pine", "A thousand rings, one question.", "qi", 0.36, "pine", 92, 0.14 }, { "beast", "Guardian lions", "Stone. Mostly.", "atk", 0.32, "lions", 50, 0.98 }, { "merch", "Merchant's landing", "They come to you now.", "stones", 0.6, "dock", 60, 0.95 } },
	{ { "stars", "Star terrace", "Chart your own sky.", "offline", 0.25, "orrery", 82, 0.3 }, { "sword", "Sword mound", "Nine hundred blades, at rest.", "weapon", 0.3, "swords", 66, 0.5 }, { "ph", "Phoenix perch", "It is thinking about it.", "blood", 0.35, "phoenix", 6, 0.02 }, { "wheel", "Prayer wheels", "Turned by whoever passes.", "luck", 0.14, "wheels", 34, 0.16 }, { "sky", "Sky garden", "Eight more herbs every five minutes.", "herbs", 8, "skybeds", 16, 0.5 } },
	{ { "thund", "Thunder altar", "Invite it, and it is kinder.", "brk", 0.035, "altar", 44, 0.3 }, { "court", "Hall of envoys", "Nine sects bow at the steps.", "sect", 0.6, "banners", 56, 0.0 }, { "sea", "Cloud sea", "The yard ends in weather.", "qi", 0.5, "mist", 50, 1.0 }, { "titan", "Titan's anvil", "Borrowed. He has not asked.", "weapon", 0.4, "anvil2", 88, 0.6 }, { "moon", "Captive moon", "It seems to like it here.", "hp", 0.5, "moon", 70, 0.0 } },
	{ { "seed", "World seed", "Plant it and stand back.", "qi", 0.9, "seed", 50, 0.3 }, { "clock", "Still clock", "The hour is whatever you need.", "offline", 0.4, "clock", 30, 0.3 }, { "gate2", "Gate of origin", "It opens inward.", "brk", 0.05, "ogate", 50, 0.0 }, { "host", "Immortal host", "They keep the yard, gladly.", "atk", 0.7, "host", 60, 0.7 }, { "river", "River of stars", "Wade in. Bring a net.", "stones", 1.2, "stars", 50, 0.85 } },
}
L.UPBY = {}
for h, list in ipairs(L.UPS) do for j, u in ipairs(list) do L.UPBY[u[1]] = { house = h, n = j, u = u } end end
L.STATN = { qi = "Qi", hp = "Vitality", atk = "Attack", stones = "Stone income", luck = "Luck", brk = "Breakthrough", weapon = "Weapon power", blood = "Bloodline", offline = "Gains while away", sect = "Sect contribution", pill = "Pill strength", herbs = "Herbs" }
function L.upText(u) if u[4] == "herbs" then return "+" .. u[5] .. " herbs" end return ("%s +%g%%"):format(L.STATN[u[4]] or u[4], floor(u[5] * 1000 + 0.5) / 10) end
function L.upCost(h, j) return floor(({ 300, 4000, 4e4, 5e5, 7e6, 9e7, 1.4e9, 3e10, 8e11, 3e13 })[h] * ({ 0.5, 0.8, 1.2, 1.8, 2.6 })[j]) end
function L.yard(G) local a = Core.abode(G); a.yard = a.yard or {}; return a.yard end
function L.canUp(G, id)
	local e = L.UPBY[id]; if not e then return false, "?" end
	if L.yard(G)[id] then return false, "Built" end
	if Core.abode(G).level < e.house then return false, "Needs " .. Core.HOUSES[e.house].name end
	local c = floor(L.upCost(e.house, e.n) * (1 - Core.treeB(G, "house")))
	if (G.spiritStones or 0) < c then return false, Core.fmt(c) .. " stones", c end
	return true, nil, c
end
function L.buyUp(G, id) local ok, why, c = L.canUp(G, id); if not ok then return false, why end; G.spiritStones -= c; L.yard(G)[id] = true; return true end
function L.houseBonus(G, stat) local t = 0; for id in pairs(L.yard(G)) do local e = L.UPBY[id]; if e and e.u[4] == stat then t += e.u[5] end end return t end
-- the old levelled facilities become stones once
function L.migrateHouse(G)
	local a = Core.abode(G); if a.yard then return 0 end
	a.yard = {}
	local base = { meditation = 400, array = 2500, spring = 600, yard = 800, scripture = 3000, vault = 1000, garden = 1200, furnace = 5000, ancestral = 2e4, shrine = 8000, guest = 6000, forge = 1.5e4, observatory = 1e4 }
	local back = 0
	for id, n in pairs(a.up or {}) do if base[id] then for i = 0, n - 1 do back += floor(base[id] * 1.9 ^ i) end end end
	a.up = {}
	G.spiritStones = (G.spiritStones or 0) + back
	return back
end

-- ═════════════════════════════════ HYBRIDS: every set of two or more of the five paths (26)
L.PATHS = { "architect", "beast", "demon", "human", "weaver" }
local PN = { architect = "Architect", beast = "Beast", demon = "Demon", human = "Human", weaver = "Weaver" }
L.PB = { beast = { hp = 0.025, atk = 0.02 }, demon = { atk = 0.03, drain = 0.004, qi = 0.01 }, human = { brk = 0.004, hp = 0.02, qi = 0.01 }, architect = { guard = 0.004, stones = 0.03, qi = 0.01 }, weaver = { luck = 0.006, qi = 0.02, crit = 0.002 } }
local HN = {
	architect_beast = { "Den Builder", "巢師", "Walls that growl.", "Living Wall", "Pack Array", "The Standing Forest" }, architect_demon = { "Hell Mason", "獄匠", "Every brick has a name.", "Bone Mortar", "Nine-Gate Prison", "City of Screams" }, architect_human = { "Formation Sage", "陣聖", "The plan is the prayer.", "True Line", "Ten Thousand Ward", "The Perfect Plan" }, architect_weaver = { "Loom Architect", "織陣", "Buildings made of what might happen.", "Thread Pillar", "House of Maybe", "The Finished Pattern" },
	beast_demon = { "Blood Demon", "血魔", "The hunger of the beast, the will of the demon.", "Blood Fang", "Crimson Domain", "Howling Abyss" }, beast_human = { "Wild Sage", "野聖", "Instinct, guided.", "Spirit Bond", "Ancient Grove", "Primal Dao" }, beast_weaver = { "Fate Hound", "命犬", "It smells tomorrow.", "Scent of Thread", "The Long Hunt", "Moon-Eater" }, demon_human = { "Shadow Scholar", "暗聖", "Knowledge without a floor.", "Void Inscription", "Soul Eater", "Dark Enlightenment" }, demon_weaver = { "Fate Thief", "盜命", "Every life has a loose end.", "Cut Thread", "Stolen Year", "The Last Debtor" }, human_weaver = { "Thread Saint", "織聖", "Mend first. Then judge.", "Quiet Stitch", "Mercy's Loom", "The Unbroken Cloth" },
	architect_beast_demon = { "Fortress Fiend", "魔壘", "A keep that feeds itself.", "Hungry Gate", "Red Rampart", "The Walking Citadel" }, architect_beast_human = { "Warden of the Valley", "谷守", "Every creature has a door here.", "Shelter", "Green Covenant", "The Kept World" }, architect_beast_weaver = { "Nest of Stars", "星巢", "It builds where the sky will be.", "Star Twig", "Sky Den", "Egg of Heaven" }, architect_demon_human = { "Iron Tyrant", "鐵君", "Order, at any price.", "Iron Law", "Court of Chains", "The Silent Empire" }, architect_demon_weaver = { "Grand Conspirator", "謀主", "The trap was the palace.", "False Door", "Web of Vows", "The Plan Behind Plans" }, architect_human_weaver = { "World Draughtsman", "繪世", "Drawn, checked, and blessed.", "First Sketch", "Measured Fate", "The Fair Copy" },
	beast_demon_human = { "Tri-Path Sovereign", "三道皇", "Three roads, one walker.", "Heaven Sovereign", "Eternal Convergence", "Beyond All Paths" }, beast_demon_weaver = { "Nightmare Shepherd", "魘牧", "It leads the bad dreams home.", "Dream Fang", "Flock of Dread", "The Shepherd's Hour" }, beast_human_weaver = { "Spirit Speaker", "靈語", "Everything alive has an opinion.", "Listening", "Council of Beasts", "The Old Tongue" }, demon_human_weaver = { "Fallen Oracle", "墮卜", "Right every time. Thanked never.", "Black Verse", "Three Regrets", "The Last Prophecy" },
	architect_beast_demon_human = { "Emperor of Four Gates", "四門帝", "Only fate does not bow. Yet.", "Four Seals", "Throne of Horns", "The Closed Circle" }, architect_beast_demon_weaver = { "Maker of Monsters", "造魔", "No hand but its own.", "Stitched Titan", "The Menagerie", "Mother of Forms" }, architect_beast_human_weaver = { "Gardener of Heaven", "天圃", "No malice in it anywhere. That is the terror.", "First Furrow", "Orchard of Worlds", "The Long Harvest" }, architect_demon_human_weaver = { "Mind Without Flesh", "無身", "It set down the animal, gently.", "Clear Glass", "Pure Design", "The Naked Law" }, beast_demon_human_weaver = { "Road With No House", "無家", "It never once looked back.", "Open Sky", "The Endless Walk", "Horizon Itself" },
	architect_beast_demon_human_weaver = { "One of All Roads", "萬道一", "Five paths. They were always one path.", "Five Breaths", "The Meeting Place", "All Roads" },
}
L.HYBRIDS = {}
for k, h in pairs(HN) do local ps = k:split("_"); L.HYBRIDS[k] = { key = k, name = h[1], icon = h[2], line = h[3], nodes = { h[4], h[5], h[6] }, paths = ps } end
function L.walked(G) local s, u = {}, {}; for _, p in ipairs(G.pathsExperienced or {}) do if PN[p] and not s[p] then s[p] = true; table.insert(u, p) end end; if PN[G.path] and not s[G.path] then table.insert(u, G.path) end; table.sort(u); return u end
-- every hybrid this soul could become: the paths of earlier lives, with the one being walked now
function L.options(G)
	local have = {}; for _, p in ipairs(L.walked(G)) do have[p] = true end
	local o = {}
	for _, h in pairs(L.HYBRIDS) do local ok = true; for _, p in ipairs(h.paths) do if not have[p] then ok = false end end; if ok then table.insert(o, h) end end
	table.sort(o, function(a, b) if #a.paths ~= #b.paths then return #a.paths > #b.paths end return a.name < b.name end)
	return o
end
function L.hyData(G)
	local h = L.HYBRIDS[G.hybridPath or ""]; if not h then return nil end
	local d = G.hybridData
	if type(d) ~= "table" or d.a ~= nil or d.b ~= nil then local a, b = d and d.a or 0, d and d.b or 0; d = {}; d[h.paths[1]] = a; d[h.paths[2]] = b; G.hybridData = d end
	for _, p in ipairs(h.paths) do d[p] = d[p] or 0 end
	return d, h
end
function L.hyNeed(l) return 1 + floor(l / 5) end
function L.feed(G, p)
	local d, h = L.hyData(G); if not d or d[p] == nil then return false, 0 end
	d[p] += 1
	local low, high = math.huge, 0
	for _, q in ipairs(h.paths) do low = math.min(low, d[q]); high = math.max(high, d[q]) end
	local x, lv = low * #h.paths + math.max(0, 2 - (high - low)), 0
	while x >= L.hyNeed(lv) and lv < 30 do x -= L.hyNeed(lv); lv += 1 end
	local up = lv > (G.hybridLevel or 0)
	G.hybridLevel = math.max(G.hybridLevel or 0, lv)
	return up, high - low
end
function L.feedLowest(G) local d, h = L.hyData(G); if not d then return end; local b; for _, q in ipairs(h.paths) do if not b or d[q] < d[b] then b = q end end; return L.feed(G, b) end
function L.hyCost(G) local d, h = L.hyData(G); if not d then return 0 end; local n = 0; for _, q in ipairs(h.paths) do n += d[q] end; return floor(2000 * 1.3 ^ (n * 2 / #h.paths)) end
function L.hyB(G, stat)
	local h = L.HYBRIDS[G.hybridPath or ""]; if not h then return 0 end
	local t = 0; for _, p in ipairs(h.paths) do t += (L.PB[p][stat] or 0) end
	return t * (G.hybridLevel or 0) * (2 / #h.paths) * (1 + 0.18 * (#h.paths - 2))
end
function L.hyQi(G)
	local h = L.HYBRIDS[G.hybridPath or ""]; if not h then return 1 end
	local hl = G.hybridLevel or 0; local nodes = (hl >= 3 and 1 or 0) + (hl >= 9 and 1 or 0) + (hl >= 18 and 1 or 0)
	return (1.3 + 0.2 * #h.paths + 0.04 * hl + L.hyB(G, "qi")) * (1 + 0.08 * nodes)
end
function L.hyText(G, h) local tot = {}; for _, p in ipairs(h.paths) do for s, v in pairs(L.PB[p]) do tot[s] = (tot[s] or 0) + v end end; local o = {}; for _, s in ipairs({ "qi", "atk", "hp", "guard", "drain", "crit", "luck", "brk", "stones" }) do if tot[s] then table.insert(o, ("%s +%g%%"):format(({ qi = "Qi", atk = "Attack", hp = "Vitality", guard = "Guard", drain = "Lifesteal", crit = "Critical", luck = "Luck", brk = "Breakthrough", stones = "Stones" })[s], floor(tot[s] * (2 / #h.paths) * (1 + 0.18 * (#h.paths - 2)) * 1000 + 0.5) / 10)) end end return table.concat(o, "   ") end
function L.pathName(p) return PN[p] or p end

-- ═════════════════════════════════ CONSTITUTIONS: what your body has become. Three can be awake at once; tempering deepens them.
local function seen(G, id) return G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[id] end
local function cnt(G, k) return G.counters and G.counters[k] or 0 end
local function tagged(G, t, n) return (G.deeds and G.deeds[t] or 0) >= n end
-- { id, name, rarity, icon, line, how, {stat=value}, test }
L.CON = {
	{ "iron_skin", "Iron Skin", "Common", "鐵", "Doors apologise to you.", "Endurance level 10", { hp = 0.12 }, function(G) return (G.body and G.body.endurance or 1) >= 10 end },
	{ "ox_frame", "Ox Frame", "Common", "牛", "You carry the cart and the ox.", "Strength level 10", { atk = 0.12 }, function(G) return (G.body and G.body.strength or 1) >= 10 end },
	{ "swift_bone", "Swift Bone", "Common", "疾", "You arrive before the sound.", "Agility level 10", { haste = 0.04 }, function(G) return (G.body and G.body.agility or 1) >= 10 end },
	{ "clear_eye", "Clear Eye", "Common", "目", "Dust has a pattern. You read it.", "Perception level 10", { crit = 0.02 }, function(G) return (G.body and G.body.perception or 1) >= 10 end },
	{ "herb_belly", "Hundred-Herb Belly", "Uncommon", "藥", "Nothing disagrees with you.", "Craft 15 pills", { hp = 0.1, brk = 0.01 }, function(G) return (G.alchemy and G.alchemy.pillsCrafted or 0) >= 15 end },
	{ "worker_bone", "Labourer's Marrow", "Uncommon", "工", "Ten thousand buckets live in it.", "Work mastery 15", { stones = 0.2 }, function(G) return (G.workData and G.workData.level or 0) >= 15 end },
	{ "scar_body", "Body of Scars", "Uncommon", "痕", "A map of everyone who tried.", "Win 25 battles", { guard = 0.04, atk = 0.08 }, function(G) return cnt(G, "fight") >= 25 end },
	{ "forest_blood", "Forest Blood", "Uncommon", "林", "Sap, a little.", "Win 20 forest hunts", { hp = 0.1, luck = 0.03 }, function(G) return cnt(G, "hunt") >= 20 end },
	{ "purified_meridians", "Purified Meridians", "Rare", "淨", "Qi flows without resistance.", "Bow at the beast spring, or temper your meridians 25 times", { qi = 0.3 }, function(G) return (G.flags and G.flags.spring_bowed) or (G.meridians or 0) >= 25 end },
	{ "pure_healing_core", "Pure Healing Core", "Rare", "癒", "A grateful sage refined it.", "Heal the man who was not sick", { hp = 0.3, qi = 0.1 }, function(G) return seen(G, "sage_encounter") end },
	{ "enlightened_mind", "Enlightened Mind", "Rare", "悟", "The step was never dirty.", "Sweep the same step at the temple", { qi = 0.2, mind = 0.15 }, function(G) return seen(G, "temple_enlighten") end },
	{ "merchant_gut", "Golden Gut", "Rare", "金", "You taste the price of things.", "Hold ten million stones", { stones = 0.5 }, function(G) return (G.spiritStones or 0) >= 1e7 end },
	{ "tide_heart", "Tidal Heart", "Rare", "潮", "It beats with the moon.", "Know 20 elements", { qi = 0.15, drain = 0.02 }, function(G) local s, n = {}, 0; for _, e in ipairs(G.elements or {}) do local k = type(e) == "table" and e.id or e; if not s[k] then s[k] = true; n += 1 end end return n >= 20 end },
	{ "reforged_physique", "Reforged Physique", "Epic", "鍛", "Broken to its essence and rebuilt.", "Lie on the table in the ruins", { qi = 0.2, atk = 0.25, hp = 0.2 }, function(G) return seen(G, "body_reforge") end },
	{ "beast_blood_awakening", "Beast Blood Awakening", "Epic", "獸", "An ancient spring runs in you.", "Find the spring under the roots", { qi = 0.35, atk = 0.1 }, function(G) return seen(G, "beast_spring") end },
	{ "thunder_marrow", "Thunder Marrow", "Epic", "雷", "The sky struck you. It left something.", "Pass ten tribulations", { atk = 0.3, crit = 0.03 }, function(G) return (G.majorRealm or 0) + (G.reincarnations or 0) * 3 >= 10 end },
	{ "saint_bone", "Saint's Bone", "Epic", "聖", "It glows when you are kind. It is inconvenient.", "25 deeds of mercy", { hp = 0.35, brk = 0.02 }, function(G) return tagged(G, "mercy", 25) end },
	{ "abyss_eye", "Eye of the Abyss", "Epic", "淵", "It looks back, politely.", "25 deeds of hunger or ruthlessness", { atk = 0.35, drain = 0.03 }, function(G) return tagged(G, "hunger", 25) or tagged(G, "ruthless", 25) end },
	{ "dark_core_infusion", "Dark Core Infusion", "Legendary", "暗", "Power at a cost.", "Keep nothing on the table in the ruins, or reach Sinister", { qi = 0.6, atk = 0.3, hp = -0.15 }, function(G) return (G.flags and G.flags.reforge_nothing) or (G.karma or 0) <= -60 end },
	{ "jade_body", "Unmarred Jade Body", "Legendary", "玉", "No blade has ever liked you.", "Golden Core realm, Saintly", { hp = 0.6, guard = 0.08 }, function(G) return (G.majorRealm or 0) >= 6 and (G.karma or 0) >= 100 end },
	{ "star_body", "Star-Map Body", "Legendary", "星", "Your pores are constellations.", "Celestial Being realm", { qi = 0.5, luck = 0.12 }, function(G) return (G.majorRealm or 0) >= 12 end },
	{ "wheel_body", "Body of the Wheel", "Legendary", "輪", "It has done this before.", "Reincarnate five times", { qi = 0.4, hp = 0.3, atk = 0.3 }, function(G) return (G.reincarnations or 0) >= 5 end },
	{ "chaos_body", "Primordial Chaos Body", "Mythic", "混", "It has not decided on a shape.", "Fuse four paths", { qi = 0.9, atk = 0.5, luck = 0.15 }, function(G) local h = L.HYBRIDS[G.hybridPath or ""]; return h and #h.paths >= 4 end },
	{ "ash_body", "Body of Ash", "Mythic", "燼", "Fire has nothing left to say to you.", "Pass through Nirvana", { qi = 0.8, hp = 0.8 }, function(G) return (G.nirvanas or 0) >= 1 end },
	{ "dao_body", "Innate Dao Body", "Divine", "道", "The Dao wears you lightly.", "Dao Comprehension realm, and 25 secrets understood", { qi = 1.5, hp = 1, atk = 1, brk = 0.05 }, function(G) local n = 0; for _ in pairs(G.secrets or {}) do n += 1 end return (G.majorRealm or 0) >= 13 and n >= 25 end },
}
L.CONBY = {}; for _, c in ipairs(L.CON) do L.CONBY[c[1]] = c end
function L.conData(G)
	G.conData = G.conData or { own = {}, on = {} }
	local d = G.conData
	for _, c in ipairs(G.constitution or {}) do if c.id and L.CONBY[c.id] and not d.own[c.id] then d.own[c.id] = 1; if #d.on < 3 then table.insert(d.on, c.id) end end end          -- the old list
	return d
end
function L.conSlots(G) local m = G.majorRealm or 0; return 1 + (m >= 3 and 1 or 0) + (m >= 8 and 1 or 0) + ((G.nirvanas or 0) >= 1 and 1 or 0) end
function L.conCheck(G)
	local d, new = L.conData(G), {}
	for _, c in ipairs(L.CON) do if not d.own[c[1]] then local ok, v = pcall(c[8], G); if ok and v then d.own[c[1]] = 1; if #d.on < L.conSlots(G) then table.insert(d.on, c[1]) end; table.insert(new, c) end end end
	return new
end
function L.conToggle(G, id)
	local d = L.conData(G); local i = table.find(d.on, id)
	if i then table.remove(d.on, i) return true end
	if not d.own[id] then return false, "Not yet yours" end
	if #d.on >= L.conSlots(G) then return false, "Every slot is in use" end
	table.insert(d.on, id) return true
end
function L.temperCost(G, id) local d = L.conData(G); local r = Core.rank(L.CONBY[id][3]); return floor(4000 * 4 ^ r * 5 ^ ((d.own[id] or 1) - 1)), 2 + (d.own[id] or 1) * 2 end
function L.temper(G, id)
	local d = L.conData(G); local lv = d.own[id]; if not lv then return false, "Not yet yours" end
	if lv >= 9 then return false, "Perfect" end
	local c, h = L.temperCost(G, id); local A = G.alchemy and G.alchemy.ingredients or {}
	if (G.spiritStones or 0) < c then return false, Core.fmt(c) .. " stones" end
	if (A["Spirit Herb"] or 0) < h then return false, h .. " Spirit Herb" end
	G.spiritStones -= c; A["Spirit Herb"] -= h; d.own[id] = lv + 1
	return true
end
-- v26: constitutions are not chosen. Every one you own works, at 60% strength now that none sleeps.
function L.conB(G, stat) local d, t = L.conData(G), 0; for id, lv in pairs(d.own) do local c = L.CONBY[id]; if c and c[7][stat] then local v = c[7][stat]; t += v < 0 and v or v * 0.6 * (1 + 0.15 * ((lv or 1) - 1)) end end return t end
function L.conText(c, lv) local o = {}; for _, s in ipairs({ "qi", "atk", "hp", "guard", "drain", "crit", "haste", "mind", "luck", "brk", "stones" }) do local v = c[7][s]; if v then v = v < 0 and v or v * (1 + 0.15 * ((lv or 1) - 1)); table.insert(o, ("%s %+g%%"):format(({ qi = "Qi", atk = "Attack", hp = "Vitality", guard = "Damage taken less", drain = "Lifesteal", crit = "Critical", haste = "Cultivate faster", mind = "Ultimate charge", luck = "Luck", brk = "Breakthrough", stones = "Stones" })[s], floor(v * 1000 + (v < 0 and -0.5 or 0.5)) / 10)) end end return table.concat(o, "   ") end

-- ═════════════════════════════════ FOREST: hunts, herbs and pets
L.HERBS = { "Spirit Herb", "Fire Root", "Ice Petal", "Void Essence", "Dragon Tear" }
-- { name, realm, line, beasts, herb weights, colour }
L.WOODS = {
	{ "Whisper Grove", 0, "The trees talk about you. Kindly.", { "grey hare", "mud boar", "lantern moth" }, { 70, 25, 5, 0, 0 }, { 70, 120, 80 } },
	{ "Redroot Wood", 2, "Something has been sharpening its tusks on the stones.", { "red-tusk boar", "ash wolf", "thorn cat" }, { 50, 35, 13, 2, 0 }, { 150, 84, 60 } },
	{ "Mistfang Valley", 4, "You can hear them. That is the polite ones.", { "mistfang wolf", "glass serpent", "bell deer" }, { 35, 30, 28, 6, 1 }, { 110, 140, 160 } },
	{ "Frostpine Ridge", 7, "The snow is older than the pines.", { "frost ape", "white tiger cub", "ice wyrm" }, { 25, 18, 42, 12, 3 }, { 150, 190, 220 } },
	{ "Thunder Canopy", 10, "It strikes the same tree every night. The tree is winning.", { "storm hawk", "thunder ape", "copper drake" }, { 18, 30, 22, 22, 8 }, { 150, 130, 220 } },
	{ "Sunken Jungle", 14, "The lake has a forest in it. The forest has a lake.", { "drowned tiger", "lotus hydra", "jade crocodile" }, { 12, 22, 24, 28, 14 }, { 60, 150, 140 } },
	{ "Starfall Wilds", 19, "Every crater has a burrow.", { "comet stag", "void panther", "star-eater toad" }, { 8, 16, 18, 36, 22 }, { 120, 90, 190 } },
	{ "Forest Before Names", 25, "Nothing in here has been called anything yet.", { "unnamed beast", "first wolf", "thing like a stag" }, { 5, 10, 15, 35, 35 }, { 210, 180, 120 } },
}
-- { id, name, rarity, traits, forest, line }
L.PETS = {
	{ "hare", "Moon Hare", "Common", "fortune", 1, "It sat down. That was the negotiation." }, { "moth", "Lantern Moth", "Common", "mind", 1, "It thinks you are the lamp." }, { "piglet", "Mud Piglet", "Common", "vigor", 1, "Loyal to the last turnip." }, { "sparrow", "Scholar Sparrow", "Uncommon", "flow", 1, "It corrects your breathing." }, { "fox1", "Ember Fox", "Uncommon", "edge", 2, "One ear is always on fire. It is fine." }, { "badger", "Iron Badger", "Uncommon", "guard", 2, "It does not move house." }, { "wolf1", "Ash Wolf Pup", "Rare", "might haste", 2, "It has chosen a pack of two." }, { "ferret", "Coin Ferret", "Uncommon", "wealth", 2, "Where does it get them?" },
	{ "deer", "Bell Deer", "Rare", "mind flow", 3, "It rings when you lie." }, { "snake", "Glass Serpent", "Rare", "drain edge", 3, "You can see what it ate. Everyone can." }, { "owl", "Mist Owl", "Rare", "fortune mind", 3, "It knew you would come." }, { "lynx", "Fog Lynx", "Epic", "might edge", 3, "You have never heard it arrive." }, { "ape", "Frost Ape", "Epic", "vigor guard", 4, "Hugs like a glacier." }, { "cub", "White Tiger Cub", "Epic", "might flow", 4, "It will be a problem later. Not yours." }, { "wyrm", "Ice Wyrmling", "Transcendent", "flow break", 4, "It melts only for you." }, { "crane", "Snow Crane", "Epic", "haste break", 4, "It stands on one leg to make a point." },
	{ "hawk", "Storm Hawk", "Transcendent", "edge haste", 5, "Lightning with opinions." }, { "drake", "Copper Drake", "Transcendent", "might wealth", 5, "It sleeps on your purse." }, { "qilinp", "Qilin Foal", "Celestial", "fortune break", 5, "It only walks on grass it has apologised to." }, { "turtle", "Island Turtle", "Transcendent", "vigor guard", 6, "There is a small shrine on it." }, { "hydra", "Lotus Hydra", "Celestial", "drain vigor", 6, "Nine heads, one favourite." }, { "carp", "Dragon-Gate Carp", "Celestial", "break flow", 6, "Any day now." }, { "panther", "Void Panther", "Legendary", "might edge drain", 7, "It is the shape of where it was." }, { "stag", "Comet Stag", "Legendary", "flow haste fortune", 7, "It leaves its own light behind." }, { "toad", "Star-Eater Toad", "Legendary", "drain wealth mind", 7, "Burps constellations." },
	{ "phx", "Phoenix Chick", "Mythic", "flow vigor drain", 8, "It has died twice already. It is very pleased." }, { "drg", "Azure Dragonet", "Mythic", "might break flow", 8, "Small. For now. For about a century." }, { "kun", "Kunpeng Fry", "Mythic", "vigor haste guard", 8, "Fish, currently." }, { "first", "The First Hound", "Divine", "might flow fortune guard", 8, "All good dogs are its memory." }, { "noname", "The Unnamed", "Divine", "flow drain mind break", 8, "You may name it. Think carefully." },
}
L.PETBY = {}; for _, p in ipairs(L.PETS) do L.PETBY[p[1]] = p end
L.ENERGY, L.REGEN = 30, 40
function L.forest(G) G.forest = G.forest or { e = L.ENERGY, at = os.time(), pets = {}, out = {} }; local f = G.forest; f.pets = f.pets or {}; f.out = f.out or {}; local now = os.time(); local n = floor((now - (f.at or now)) / L.REGEN); if n > 0 then f.e = math.min(L.ENERGY, (f.e or 0) + n); f.at = (f.at or now) + n * L.REGEN end; if f.e >= L.ENERGY then f.at = now end return f end
function L.spend(G, n) local f = L.forest(G); if f.e < n then return false end; if f.e >= L.ENERGY then f.at = os.time() end; f.e -= n; return true end
function L.herb(G, w, n, rnd)
	rnd = rnd or math.random
	local A = G.alchemy; if type(A) ~= "table" then A = { pillsCrafted = 0, ingredients = {} }; G.alchemy = A end; A.ingredients = A.ingredients or {}
	local got = {}
	for _ = 1, n do local x = rnd() * 100; for i, k in ipairs(L.WOODS[w][5]) do x -= k; if x <= 0 then local h = L.HERBS[i]; A.ingredients[h] = (A.ingredients[h] or 0) + 1; got[h] = (got[h] or 0) + 1 break end end end
	local o = {}; for _, h in ipairs(L.HERBS) do if got[h] then table.insert(o, got[h] .. " " .. h) end end
	return table.concat(o, ", ")
end
-- what you meet when you track: this wood's own, or now and then something from a nearer one
function L.track(G, w, rnd)
	rnd = rnd or math.random
	local pool, tot = {}, 0
	local luck = Core.luck(G)
	for _, p in ipairs(L.PETS) do if p[5] <= w then local r = Core.rank(p[3]); local k = 1 / (2.1 ^ r) * (p[5] == w and 2.2 or 0.72 ^ (w - p[5])) * (1 + 0.1 * luck * r); table.insert(pool, { p, k }); tot += k end end
	local x = rnd() * tot
	for _, e in ipairs(pool) do x -= e[2]; if x <= 0 then return e[1] end end
	return pool[#pool][1]
end
function L.catchChance(G, p, bait) local r = Core.rank(p[3]); return clamp(0.72 - 0.085 * r + 0.06 * bait + 0.05 * Core.luck(G), 0.04, 0.97) end
function L.catch(G, p, bait, rnd)
	if (rnd or math.random)() > L.catchChance(G, p, bait) then return false end
	local f = L.forest(G); local o = f.pets[p[1]]
	if o then o.n = (o.n or 1) + 1; L.petXp(o, 10 * Core.rank(p[3])) else f.pets[p[1]] = { lv = 1, xp = 0, n = 1 }; if #f.out < 3 then table.insert(f.out, p[1]) end end
	return true
end
function L.petNeed(lv) return floor(6 + lv * 4 + lv * lv * 0.6) end
function L.petXp(o, n) o.xp = (o.xp or 0) + n; local up = false; while o.lv < 30 and o.xp >= L.petNeed(o.lv) do o.xp -= L.petNeed(o.lv); o.lv += 1; up = true end return up end
function L.feedPet(G, id, herb) local f = L.forest(G); local o = f.pets[id]; local A = G.alchemy and G.alchemy.ingredients or {}; if not o or (A[herb] or 0) < 1 then return false end; A[herb] -= 1; return true, L.petXp(o, ({ 2, 4, 6, 12, 25 })[table.find(L.HERBS, herb)]) end
function L.petToggle(G, id) local f = L.forest(G); local i = table.find(f.out, id); if i then table.remove(f.out, i) return true end; if not f.pets[id] or #f.out >= 3 then return false end; table.insert(f.out, id) return true end
function L.petItems(G) local f, o = L.forest(G), {}; for _, id in ipairs(f.out) do local p, d = L.PETBY[id], f.pets[id]; if p and d then table.insert(o, { { id = p[1], name = p[2], rarity = p[3], traits = p[4] }, 0.7 * (1 + 0.05 * (d.lv - 1)) }) end end return o end
function L.beast(G, w, atk, hp, rnd)
	rnd = rnd or math.random
	local W = L.WOODS[w]; local k = 0.6 + rnd() * 0.35 + math.max(0, W[2] - (G.majorRealm or 0)) * 0.6
	local name = W[4][1 + floor(rnd() * #W[4])]
	return { name = name:gsub("^%l", string.upper), maxHp = floor(atk * 5 * k), currentHp = floor(atk * 5 * k), atk = math.max(1, floor(hp * 0.1 * k)), description = W[3] }, k
end
function L.attach(c) Core = c end
return L
