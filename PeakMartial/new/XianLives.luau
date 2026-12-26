-- XianLives (story-only build, 2026-12-25): the five paths, the roads that are made of more than one, and beginning another life.
-- Took over the story half of XianData (PATHS), XianLife (HYBRIDS) and XianSystems (newLife). Nothing here gives power.
local RS = game:GetService("ReplicatedStorage")
local L = {}
L.PATHS = {
	{ id = "beast", name = "BEAST PATH", icon = "虎", color = Color3.fromRGB(220, 120, 40), shortDesc = "The way of tooth and claw." },
	{ id = "demon", name = "DEMON PATH", icon = "魔", color = Color3.fromRGB(180, 40, 60), shortDesc = "The way of hunger, and of taking." },
	{ id = "human", name = "HUMAN PATH", icon = "道", color = Color3.fromRGB(100, 160, 220), shortDesc = "The way of understanding." },
	{ id = "architect", name = "ARCHITECT PATH", icon = "術", color = Color3.fromRGB(60, 200, 180), shortDesc = "The way of walls, wards and plans." },
	{ id = "weaver", name = "WEAVER PATH", icon = "縷", color = Color3.fromRGB(200, 100, 240), shortDesc = "The way of threads, souls and fate." },
}
L.PATHBY = {}; for _, p in ipairs(L.PATHS) do L.PATHBY[p.id] = p end
-- ═════════════════════════════════ HYBRIDS: every set of two or more of the five paths (26)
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
-- the paths this soul has walked, this life's included
function L.walked(G) local s, u = {}, {}; for _, p in ipairs(G.pathsExperienced or {}) do if L.PATHBY[p] and not s[p] then s[p] = true; table.insert(u, p) end end; if L.PATHBY[G.path] and not s[G.path] then table.insert(u, G.path) end; table.sort(u); return u end
-- every road of several paths that this soul could walk next
function L.options(G)
	local have = {}; for _, p in ipairs(L.walked(G)) do have[p] = true end
	local o = {}
	for _, h in pairs(L.HYBRIDS) do local ok = true; for _, p in ipairs(h.paths) do if not have[p] then ok = false end end; if ok then table.insert(o, h) end end
	table.sort(o, function(a, b) if #a.paths ~= #b.paths then return #a.paths > #b.paths end return a.name < b.name end)
	return o
end
function L.name(G)
	if G.hybridPath and L.HYBRIDS[G.hybridPath] then return L.HYBRIDS[G.hybridPath].name end
	local p = L.PATHBY[G.path or ""]; return p and (p.id:gsub("^%l", string.upper) .. " path") or "No path"
end
-- which road this life walks
function L.choose(G, path, hybrid)
	G.flags = type(G.flags) == "table" and G.flags or {}
	local h = hybrid and L.HYBRIDS[hybrid]
	if h then G.hybridPath = hybrid; G.path = table.find(h.paths, G._prevPath) and G._prevPath or h.paths[1] else G.hybridPath = nil; G.path = L.PATHBY[path or ""] and path or "none" end
	G.flags.noPath = G.path == "none" or nil
end
-- another life: the chapters start over, the world remembers a little, half of your karma follows you
function L.begin(G, path, hybrid)
	local old, keep = type(G.flags) == "table" and G.flags or {}, {}
	for f, v in pairs(old) do
		if f == "tutorialDone" or f == "tutorial11" or f == "quiet" or f == "cineMode" or f == "neutralIntroShown" or tostring(f):match("^past_") then keep[f] = v end
		local fate = tostring(f):match("^fate_(%a+)$"); if fate then keep["past_" .. fate] = true end
	end
	keep.storyStep = "enter_world"
	do local ok, e = pcall(function() require(RS.XianPast).close(G, keep) end); if not ok then warn("XianPast.close: " .. tostring(e)) end end          -- how this life will be remembered
	G.pathsExperienced = type(G.pathsExperienced) == "table" and G.pathsExperienced or {}
	if L.PATHBY[G.path or ""] then table.insert(G.pathsExperienced, G.path) end
	G._prevPath = G.path
	G.flags = keep
	G.storyProg, G.arcSeen, G.echoSeen, G.arcClock = {}, {}, {}, 0
	for t, n in pairs(type(G.deeds) == "table" and G.deeds or {}) do G.deeds[t] = math.floor((tonumber(n) or 0) * 0.5) end
	G.storyFlow = { visited = {}, revealed = {} }
	G.karma = math.floor((tonumber(G.karma) or 0) * 0.5)
	G.reincarnations = (tonumber(G.reincarnations) or 0) + 1
	G.hybridPath, G.hybridPathData = nil, nil
	L.choose(G, path, hybrid)
end
return L
