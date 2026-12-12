-- XianMiles v14: milestones. Most of them are the story: chapters reached, roads opened, arcs lived, deeds done, fates met.
-- Completed ones wait to be claimed. G.miles = { done = {}, claimed = {}, best = {} } and is kept for ever.
local M = { list = {}, cats = {} }
local function cat(id, name, line) table.insert(M.cats, { id = id, name = name, line = line }) end
local function add(c, id, tier, name, desc, need, cur) table.insert(M.list, { cat = c, id = id, tier = tier, name = name, desc = desc, need = need, cur = cur }) end
-- tier -> reward: element, bloodline, weapon, clan rolls, stones (x realm scale), permanent Qi, essence
M.RW = { { el = 1, st = 8 }, { el = 1, wp = 1, st = 20, qi = 0.02 }, { el = 2, bl = 1, cl = 1, st = 60, qi = 0.05, es = 10 }, { el = 3, bl = 2, wp = 2, cl = 1, st = 150, qi = 0.12, es = 30 }, { el = 5, bl = 3, wp = 3, cl = 3, st = 400, qi = 0.3, es = 100 } }
local function seen(G, id) return G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[id] and 1 or 0 end
local function flag(G, f) return G.flags and G.flags[f] and 1 or 0 end
local function size(t) local n = 0; for _ in pairs(t or {}) do n += 1 end return n end
local function count(G, k) return G.counters and G.counters[k] or 0 end
local function tiers(c, pre, names, line, needs, cur, t0) for i, n in ipairs(needs) do add(c, pre .. n, math.min(5, (t0 or 1) + i - 1), names[i], line:format(n), n, cur) end end

cat("road", "The road", "Chapters of the main story.")
cat("ways", "Ways opened", "Roads most people never find.")
cat("arcs", "Lives within the life", "Personal arcs. Who you are decides which ones find you.")
cat("deeds", "What you are known for", "The story keeps count.")
cat("fates", "Fates", "How a life can end.")
cat("walk", "The long walk", "How much of the world you have read.")
cat("realm", "Realms", "Every gate, and what it cost.")
cat("battle", "Battle", "Fights won, and how.")
cat("craft", "Hands", "Work, refining and pills.")
cat("wealth", "Wealth and house", "Stones, and the roof they bought.")
cat("fortune", "Fortune", "What you were dealt.")
cat("sect", "Sect", "Rank, and what it asks.")
cat("again", "Again", "Rebirth, Nirvana and secrets.")

for _, r in ipairs({
	{ "enter_world", 1, "The White Dissolves", "Enter the world" }, { "outskirts_encounter", 1, "Not Alone Out Here", "Meet the first stranger in the wilds" }, { "outskirts_underground", 2, "What the Blood Heard", "Find what lies under the outskirts" },
	{ "ironveil_arrive", 1, "Smoke on the Horizon", "Arrive at Ironveil" }, { "temple_arrive", 1, "Nine Hundred Steps", "Arrive at the mountain temple" }, { "ravine_arrive", 1, "The Cold Wind", "Descend into the ravine" }, { "caravan_life", 1, "Dust and Bells", "Live with the caravan" },
	{ "crossroads", 2, "Three Winds", "Stand at the Crossroads" }, { "crossroads_meeting", 2, "The Others Who Felt It", "Meet the others at the waystone" }, { "throne_road_decision", 2, "The Road to the Throne", "Decide how to go" },
	{ "throne_interior", 3, "Inside the Sealed Throne", "Enter the palace" }, { "warden_speaks", 3, "The Last Warden", "Hear the Warden speak" }, { "throne_revelation", 3, "What the Throne Truly Is", "Learn the truth of the Throne" }, { "throne_deliberation", 3, "The Deliberation", "Sit in judgement on it" },
	{ "council_assembly", 3, "A Chair Each", "Reach the council assembly" }, { "seventh_cultivator", 3, "The Seventh", "Find the seventh cultivator" }, { "council_formation", 4, "The Council of Seven", "See the council complete" }, { "abyss_signal", 4, "The Abyss Responds", "Receive the signal" },
	{ "formation_complete", 4, "The Formation of Eight", "Complete the formation" }, { "eastern_valley_explore", 4, "The Eastern Valley", "Explore the valley in the east" }, { "the_world_rebuilt", 5, "Nine Threads", "See the world rebuilt" }, { "ongoing_cultivation", 4, "And Still You Breathe", "Reach the life after" },
	{ "second_archive_preview", 4, "The Second Archive", "Learn of the Second Archive" }, { "third_archive_mystery", 5, "The Third Archive", "Learn of the Third" }, { "a16_entry", 5, "Beyond the Kingdoms", "Set out for the Archives Beyond" },
}) do add("road", "rd_" .. r[1], r[2], r[3], r[4], 1, function(G) return seen(G, r[1]) end) end
for _, r in ipairs({
	{ "beast_spring", 2, "The Old Truce", "Find the beast spring" }, { "temple_enlighten", 2, "The Same Step", "Sweep for the old nun" }, { "sage_encounter", 2, "The Pretending Patient", "Heal the man who was not sick" }, { "body_reforge", 2, "One Part to Keep", "Lie on the table in the ruins" },
	{ "merchant_road", 2, "Bao's Company", "Take the merchant road" }, { "ruins_scholar_path", 2, "Ink-Stained Hands", "Meet the scholar in the tower" }, { "peak_ascetic_path", 2, "Snow on His Shoulders", "Find the ascetic at the peak" }, { "demon_market_path", 2, "Red Fire", "Walk the demon market" },
	{ "cursed_village_path", 2, "No Birds", "Enter the silent village" }, { "falling_city_path", 3, "A Little Lower Each Day", "Reach the falling city" }, { "sect_war_path", 2, "Green and Black", "Walk into the sect war" }, { "road_day1", 3, "The Long Way", "Take the companion road" },
	{ "seven_converge", 4, "All Seven", "Wait until every one of them comes" }, { "warden_last_secret", 4, "What He Carried Alone", "Ask the Warden what is left" }, { "realm_gate_abyss_commune", 4, "Its Attention", "Speak to the Abyss" }, { "mortal_world_ripple", 3, "The World Notices", "Feel past the mountain" }, { "evil_formation_crisis", 3, "The Scar", "Face what you did to the formation" },
	{ "clan_transcendent_echo", 3, "Loud Ancestors", "Hear them in the palace" }, { "clan_legendary_sword", 4, "The Palace Was Waiting", "Draw your clan's form in the palace" }, { "clan_mythic_dragon", 5, "Stone That Remembers", "Touch the wall with dragon blood" }, { "clan_divine_call", 5, "The Void Answers", "Be called by name" },
}) do add("ways", "wy_" .. r[1], r[2], r[3], r[4], 1, function(G) return seen(G, r[1]) end) end
local DEED = { mercy = "Mercy", truth = "Truth", control = "Control", hunger = "Hunger", order = "Order", guile = "Guile", wild = "Wildness", dominion = "Dominion", ruthless = "Ruthlessness", harmony = "Harmony", sacrifice = "Sacrifice", knowledge = "Knowledge", bond = "Loyalty", pact = "Pacts" }
local dk = {}; for k in pairs(DEED) do table.insert(dk, k) end; table.sort(dk)
for _, k in ipairs(dk) do tiers("deeds", "dd_" .. k, { "A Taste for " .. DEED[k], "Known for " .. DEED[k], DEED[k] .. " Itself" }, "%d deeds of " .. DEED[k]:lower(), { 3, 10, 25 }, function(G) return G.deeds and G.deeds[k] or 0 end, 1) end
local FT = { mercy = "The Open Hand", dominion = "The Shape on the Throne", hunger = "What the Dark Was Afraid Of", control = "The Still Point", truth = "The Mirror That Walks", bond = "The Many", knowledge = "The Reader of the Last Page", guile = "The Hand Nobody Saw", sacrifice = "The One Who Stayed at the Gate", harmony = "Neither and Both", ruthless = "The Quiet After", wild = "The Unfenced" }
local fk = {}; for k in pairs(FT) do table.insert(fk, k) end; table.sort(fk)
for _, k in ipairs(fk) do add("fates", "ft_" .. k, 4, FT[k], "End a life as " .. FT[k], 1, function(G) return math.max(flag(G, "fate_" .. k), flag(G, "past_" .. k)) end) end
add("fates", "ft_3", 4, "Three Deaths Remembered", "Meet three different fates", 3, function(G) local n = 0; for _, k in ipairs(fk) do n += math.max(flag(G, "fate_" .. k), flag(G, "past_" .. k)) end return n end)
add("fates", "ft_12", 5, "Every Ending", "Meet all twelve fates", 12, function(G) local n = 0; for _, k in ipairs(fk) do n += math.max(flag(G, "fate_" .. k), flag(G, "past_" .. k)) end return n end)
tiers("walk", "wk_", { "First Pages", "A Chapter", "A Volume", "A Shelf", "A Library", "The Whole Archive" }, "Walk %d chapters in one life", { 10, 30, 75, 150, 300, 500 }, function(G) return size(G.storyFlow and G.storyFlow.visited) end, 1)
tiers("walk", "ar_", { "Interrupted", "Many Roads", "A Crowded Life", "More Than One Person" }, "Live through %d arcs in one life", { 3, 8, 15, 25 }, function(G) return size(G.arcSeen) end, 2)
tiers("walk", "ec_", { "It Came Back", "Echoes", "Everything Comes Back" }, "Hear %d echoes of what you did", { 5, 20, 50 }, function(G) return size(G.echoSeen) end, 2)
tiers("walk", "lp_", { "Patient", "Diligent", "Tireless" }, "Finish %d story goals", { 25, 150, 600 }, function(G) return count(G, "loop") end, 1)
local RN = { "Awakened Body", "Qi Condensed", "Foundation Forged", "Meridian Opened", "Qi Sea Formed", "Golden Core", "Nascent Soul", "Spirit Refining", "Void Tribulation", "Immortal Ascension", "True Immortal", "Celestial Being", "Dao Comprehension", "Heaven Defying", "Primordial Qi", "Sovereign", "Half-Step Divine", "Divine", "Transcendent", "World Devourer", "Eternal", "Boundless", "Formless", "Beyond Heaven", "Dao Origin", "Chaos Realm", "Void Emperor", "First Existence", "Before All Things", "The One Before Creation" }
for i, n in ipairs(RN) do add("realm", "rm_" .. i, math.min(5, 1 + math.floor(i / 7)), n, "Reach " .. n, i, function(G) return G.majorRealm or 0 end) end
tiers("realm", "pr_", { "First Breath", "Ten Thousand Breaths", "Breath Without End" }, "Cultivate %d times", { 100, 2500, 25000 }, function(G) return count(G, "cultivate") end, 1)
tiers("battle", "fg_", { "First Blood", "Seasoned", "Veteran", "A Hundred Faces", "War God" }, "Win %d battles", { 1, 10, 30, 100, 400 }, function(G) return count(G, "fight") end, 1)
tiers("battle", "ms_", { "Edge", "One With the Blade", "Perfect Form" }, "Weapon mastery %d", { 10, 25, 50 }, function(G) return G.weaponData and G.weaponData.mastery or 0 end, 2)
tiers("battle", "at_", { "Strong", "Monstrous", "A Natural Disaster" }, "Attack %d", { 100, 10000, 10000000 }, function(G) return G.atk or 0 end, 1)
tiers("craft", "wr_", { "Honest Work", "Foreman", "Master of Trades" }, "Finish %d jobs", { 10, 100, 1000 }, function(G) return count(G, "work") end, 1)
tiers("craft", "wl_", { "Calloused", "Expert", "Grandmaster of Labour" }, "Work mastery %d", { 10, 30, 75 }, function(G) return G.workData and G.workData.level or 0 end, 2)
tiers("craft", "rf_", { "Hammer and Heat", "Smith", "Forge Saint" }, "Refine or forge %d times", { 3, 25, 150 }, function(G) return count(G, "refine") end, 1)
tiers("craft", "pl_", { "Bitter Smoke", "Alchemist", "Pill King" }, "Craft %d pills", { 3, 25, 150 }, function(G) return G.alchemy and G.alchemy.pillsCrafted or 0 end, 1)
tiers("wealth", "st_", { "A Full Purse", "A Full Cart", "A Full Vault", "A Full Mountain" }, "Hold %d Spirit Stones", { 10000, 10000000, 10000000000, 10000000000000 }, function(G) return G.spiritStones or 0 end, 1)
tiers("wealth", "hs_", { "A Roof", "A Courtyard", "A Pavilion", "A Palace", "A World" }, "House tier %d", { 2, 3, 5, 8, 10 }, function(G) return G.abode and G.abode.level or 1 end, 1)
tiers("wealth", "mr_", { "Open Channels", "Rivers Within", "An Ocean Within" }, "Meridian tempering %d", { 10, 50, 200 }, function(G) return G.meridians or 0 end, 1)
tiers("fortune", "el_", { "Five Elements", "Twenty Elements", "All That Is" }, "Collect %d elements", { 5, 20, 50 }, function(G) local s = {}; for _, e in ipairs(G.elements or {}) do s[type(e) == "table" and e.id or e] = true end return size(s) end, 1)
local RK = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Transcendent = 5, Celestial = 6, Legendary = 7, Mythic = 8, Divine = 9 }
for _, k in ipairs({ { "bloodline", "Blood" }, { "weapon", "Steel" }, { "clan", "Name" } }) do
	for i, r in ipairs({ { 4, "Epic", "Worthy " }, { 7, "Legendary", "Storied " }, { 9, "Divine", "Divine " } }) do add("fortune", "rk_" .. k[1] .. r[1], i + 1 + (i == 3 and 1 or 0), r[3] .. k[2], "Carry a " .. r[2] .. " " .. k[1] .. " or better", r[1], function(G) return RK[G[k[1]] and G[k[1]].rarity or ""] or 0 end) end
end
tiers("sect", "sr_", { "Inner Gate", "Core Disciple", "Elder", "Grand Elder" }, "Sect rank %d", { 2, 3, 5, 6 }, function(G) return G.sect and G.sect.name ~= "None" and G.sect.rank or 0 end, 2)
tiers("sect", "ct_", { "Useful", "Indispensable" }, "Hold %d contribution", { 250, 2500 }, function(G) return G.contribution or 0 end, 2)
tiers("again", "rb_", { "Again", "And Again", "The Wheel", "The One Who Keeps Coming Back" }, "Reincarnate %d times", { 1, 3, 10, 30 }, function(G) return G.reincarnations or 0 end, 2)
tiers("again", "nv_", { "Ash", "Ash Upon Ash", "The Fire Itself" }, "Pass through Nirvana %d times", { 1, 3, 7 }, function(G) return G.nirvanas or 0 end, 4)
tiers("again", "sc_", { "A Whisper", "An Initiate", "Keeper of the Hall" }, "Understand %d secrets", { 3, 10, 25 }, function(G) return size(G.secrets) end, 2)
tiers("again", "hy_", { "Two Roads", "Balance", "One Road" }, "Hybrid harmony %d", { 3, 9, 18 }, function(G) return G.hybridLevel or 0 end, 2)

-- arcs are read from the story itself, so a new arc is a new milestone
function M.arcs(list)
	if M.arcsDone or not list then return end
	M.arcsDone = true
	local WHO = { beast = "Beast", demon = "Demon", human = "Human", architect = "Architect", weaver = "Weaver", hybrid = "Hybrid", none = "Unpathed", any = "Any path" }
	for _, a in ipairs(list) do add("arcs", "a_" .. a.id, (a.req and (a.req.nirvana and 4 or a.req.reinc and 3 or (a.req.realm or 0) >= 6 and 3)) or 2, a.title, (WHO[a.who] or "Any path") .. " arc", 1, function(G) return G.arcSeen and G.arcSeen[a.id] and 1 or 0 end) end
end
function M.data(G) G.miles = G.miles or {}; for _, k in ipairs({ "done", "claimed", "best" }) do G.miles[k] = G.miles[k] or {} end return G.miles end
function M.check(G)          -- returns the ones that have just been completed
	local d, new = M.data(G), {}
	for _, m in ipairs(M.list) do
		if not d.done[m.id] then
			local ok, v = pcall(m.cur, G); v = ok and tonumber(v) or 0
			if v > (d.best[m.id] or 0) and m.need > 1 then d.best[m.id] = math.min(v, m.need) end
			if v >= m.need then d.done[m.id] = true; d.best[m.id] = nil; table.insert(new, m) end
		end
	end
	return new
end
function M.ready(G) local d, n = M.data(G), 0; for _, m in ipairs(M.list) do if d.done[m.id] and not d.claimed[m.id] then n += 1 end end return n end
function M.rewardText(Core, G, m)
	local r, o = M.RW[m.tier], {}
	table.insert(o, Core.fmt(math.floor(r.st * 12 * 2.2 ^ math.min(G.majorRealm or 0, 20))) .. " stones")
	for _, k in ipairs({ { "el", "element" }, { "bl", "bloodline" }, { "wp", "weapon" }, { "cl", "clan" } }) do if r[k[1]] then table.insert(o, "+" .. r[k[1]] .. " " .. k[2]) end end
	if r.qi then table.insert(o, "permanent Qi") end
	if r.es then table.insert(o, r.es .. " essence") end
	return table.concat(o, "    ")
end
function M.claim(G, m)
	local d = M.data(G)
	if not d.done[m.id] or d.claimed[m.id] then return false end
	d.claimed[m.id] = true
	local r = M.RW[m.tier]
	G.spiritStones = (G.spiritStones or 0) + math.floor(r.st * 12 * 2.2 ^ math.min(G.majorRealm or 0, 20))
	for k, f in pairs({ el = "elementRerolls", bl = "bloodlineRerolls", wp = "weaponRerolls", cl = "clanRerolls" }) do if r[k] then G[f] = (G[f] or 0) + r[k] end end
	if r.qi then G.questMultBonus = (G.questMultBonus or 0) + r.qi end
	if r.es then G.essence = (G.essence or 0) + r.es end
	return true
end
function M.reset(G) local d = M.data(G); for _, m in ipairs(M.list) do if m.cat == "road" or m.cat == "ways" or m.cat == "arcs" or m.cat == "deeds" or m.cat == "walk" or m.cat == "fates" then d.done[m.id], d.claimed[m.id], d.best[m.id] = nil, nil, nil end end end
return M
