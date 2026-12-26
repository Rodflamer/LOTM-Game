-- XianScene v28 part 26: the story between the story.
--   1. Instant actions continue the scene they happen in: each one plays out in THIS place with THESE people, gives you a thought
--      (a plan), and the plan opens a follow-up action here. What you take away is carried into the next chapters.
--   2. Leaving a chapter with things undone has consequences: sometimes the thing you walked past catches up with you (a detour).
--   3. Every journey is explained: when the story moves you somewhere new, a short passage says why you left, how you got there,
--      and what you are carrying with you (scene and sequel: what happened, how you feel about it, what you decide to do next).
local M = {}
local NL2 = "\n\n"

local function hash(s) local h = 5381; s = tostring(s); for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end
local function pick(list, h) return list[(h % #list) + 1] end

-- ───────────────────────────── places
local NAMES = {
	abandoned_village = "the abandoned village", abandoned_village_hall = "the hall of the abandoned village", abyss_mouth_cave = "the mouth of the Abyss",
	all_roads_crossroads_town = "the Crossroads of All Roads", ancient_ruins = "the ancient ruins", ashfall_village = "Ashfall Village", azure_bell_temple = "the Azure Bell Temple",
	bell_town = "Bell Town", blood_pit_arena_war = "the Blood Pit", bone_prison_shaft = "the Bone Prison", border_fort_outpost = "the border fort", caravan_road = "the caravan road",
	cold_peak = "the Cold Peak", crossroads = "the crossroads", cursed_village = "the cursed village", dark_ravine = "the Dark Ravine", deep_wild_forest = "the deep wild forest",
	demon_market = "the Demon Market", door_valley = "the Valley of Doors", dream_pasture_valley = "the Dream Pasture", eastern_road = "the eastern road", eastern_road_deep = "the far eastern road",
	eastern_territories = "the Eastern Territories", eastern_valley = "the eastern valley", elder_grove_forest = "the Elder Grove", endless_pilgrim_road = "the Endless Pilgrim Road",
	endless_road = "the Endless Road", falling_city = "the Falling City", fate_loom_temple = "the Temple of the Fate Loom", first_archive = "the First Archive",
	formation_perimeter = "the edge of the great formation", four_gate_throne_city = "the City of Four Gates", gambling_den_town = "Sixfold's pawnshop", glass_tower_archive = "the Glass Tower",
	grey_moon_forest = "the Grey Moon Forest", dry_river_village = "Nine Wells", mud_palace_cave = "the Mud Palace", cloud_office_peak = "the Rain Office", kiln_hill_town = "Kiln Hill", cold_lamp_peak = "Cold Lamp Mountain", feather_house_town = "the House of the Last Things", tiger_gate_peak = "Tiger Gate", gate_camp_war = "the camp below the Gate", salt_valley = "the salt country", lost_wish_shrine = "the fox shrine", paper_bridge_town = "Paper Bridge", guild_workshop_town = "the guild workshops", halfblood_war = "the halfblood war", halfblood_wild_valley = "the halfblood valley",
	heaven_garden_peak = "the Heaven Garden", hungry_keep_war = "the Hungry Keep", iron_foundry_city = "the Iron Foundry City", ironveil_shaft = "the Ironveil mine shaft",
	ironveil_town = "Ironveil", kennel_outpost = "the kennel outpost", lantern_catacomb_cave = "the lantern catacombs", lantern_hall_shrine = "the Hall of Lanterns",
	lantern_steps_ravine = "the Lantern Steps", lantern_temple = "the Lantern Temple", loom_archive = "the Loom Archive", lowfield_village = "Lowfield", lowland_town = "the lowland town",
	map_hall_archive = "the Hall of Maps", maybe_house_city = "the House of Maybe", mending_shop_town = "the mending shop", moon_hill_wild = "Moon Hill", mortal_world = "the mortal lands",
	mountain_temple = "the mountain temple", mudwater_village = "Mudwater", nine_stair_city = "the City of Nine Stairs", ninefold_ferry_docks = "the Ninefold Ferry",
	ninth_stair_peak = "the Ninth Stair", northern_cave_entrance = "the mouth of the northern caves", northern_cave_l1 = "the northern caves", northern_cave_l2 = "the deeper northern caves",
	northern_cave_l3 = "the deepest northern caves", northern_road = "the northern road", old_pilgrim_road = "the old pilgrim road", oracle_shrine_peak = "the Oracle's Shrine",
	outskirts = "the outskirts", real_world = "home", red_banner_war = "the Red Banner war", red_court_throne = "the Red Court", red_dynasty_city = "the Red Dynasty's capital",
	refugee_road = "the refugee road", river_bridge_town = "the river bridge town", river_village = "the river village", riverbend_town = "Riverbend", road = "the road", ruin = "the ruins",
	ruined_stair_ruin = "the ruined stair", sealed_throne_gate = "the gate of the Sealed Throne", sealed_throne_interior = "the Sealed Throne", sealed_throne_road = "the road to the Sealed Throne",
	sect_warzone = "the sect war", shadow_library_archive = "the Shadow Library", shattered_waystone = "the Shattered Waystone", silverpine_valley = "Silverpine Valley", silverpine_war = "the Silverpine war",
	spirit_market_town = "the spirit market", star_nest_peak = "the Star Nest", stitched_workshop_cave = "the stitched workshop", stonegate_inn = "the Stonegate inn", stonegate_library = "the Stonegate library",
	stonegate_market = "the Stonegate market", stonegate_outpost = "the Stonegate outpost", stonegate_supply_shop = "the Stonegate supply shop", stonegate_town = "Stonegate", tavern = "the crossroads tea house",
	temple = "the temple", temple_peak = "the temple on the peak", threshold_between = "the Threshold", town = "the town", town_market = "the market", trade_road = "the trade road",
	trap_palace_throne = "the Trap Palace", unwritten_road = "the Unwritten Road", valley = "the valley", village = "the village", void = "the White Room", warren_cave = "the warrens",
	archive_outer_seals = "the outer seals of the Archive", archivists_threshold = "the Archivist's Threshold", bell_terraces = "the Bell Terraces", black_water_basin = "the Black Water Basin", coldhearth_waystation = "Coldhearth Waystation",
	contested_border_marches = "the border marches", convergence_of_archivists = "the Convergence of Archivists", convergent_war_camp = "the Convergent Camp", court_of_brass_meridians = "the Court of Brass Meridians", desert_observatory = "the desert observatory",
	echo_sanctum = "the Echo Sanctum", forbidden_sutra_vault = "the forbidden sutra vault", hall_of_kept_voices = "the Hall of Kept Voices", hall_of_unspent_futures = "the Hall of Unspent Futures", heshan_gate_city = "Heshan Gate",
	horizon_of_further_archives = "the horizon of further archives", hybrid_relic_shrine = "the hybrid relic shrine", ironwood_siege_lines = "the Ironwood siege lines", lanqiao_rebuilt_threshold = "the Rebuilt Threshold at Lanqiao", lanqiao_river_town = "Lanqiao",
	last_reliquary = "the Last Reliquary", memorial_cairns = "the memorial cairns", memory_of_the_summoning = "the memory of the summoning", monastery_of_nine_names = "the Monastery of Nine Names", mortal_war_camp = "the mortal war camp",
	pilgrim_encampment = "the pilgrim camp", reliquary_terraces = "the Reliquary Terraces", sandbound_relic_vault = "the sandbound relic vault", seam_of_reality = "the seam of reality", sealed_throne_antechamber = "the antechamber of the Sealed Throne",
	second_archive_interior = "the Second Archive", shifting_dune_sea = "the shifting dunes", shifting_third_archive = "the edge of the Third Archive", shurens_waystone = "Shuren's Waystone", stilt_salvage_camp = "Mire's Rest", sunken_architect_city = "the sunken city",
	third_archive_interior = "the Third Archive", throne_of_the_architects = "the Throne of the Architects", unfixed_expedition_camp = "the moving camp", veil_of_unseeing = "the Veil of Unseeing", vigil_of_stilled_hours = "the Vigil of Stilled Hours",
	wardens_memory_deeps = "the deeps of the Warden's memory", wayhouse_splintered_paths = "the Wayhouse of Splintered Paths", world_spanning_constructs = "the waking world",
	waystation_inn = "the waystation inn", white_room = "the White Room", wild_forest = "the wild forest", within = "somewhere inside yourself",
}
function M.placeName(loc) loc = tostring(loc or ""); return NAMES[loc] or ("the " .. loc:gsub("_", " ")) end
local KINDW = { town = "town inn market shop outpost village city docks ferry den", temple = "temple peak shrine", wild = "outskirts valley wild forest grove pasture hill", ruin = "ruin abandoned cursed formation waystone prison",
	war = "war arena keep", throne = "throne court palace", archive = "archive library tower", road = "road caravan pilgrim crossroads", cave = "cave shaft ravine abyss warren catacomb" }
-- part 65: always read in this order, so a place is the same kind of place every time ("abandoned_village" is a ruin, not a town on some days)
local KINDO = { "archive", "ruin", "cave", "war", "temple", "road", "throne", "town", "wild" }
local KINDAT = { reliquary_terraces = "temple", court_of_brass_meridians = "throne", desert_observatory = "archive", sandbound_relic_vault = "archive", coldhearth_waystation = "road", wayhouse_splintered_paths = "road", shifting_dune_sea = "road", vigil_of_stilled_hours = "archive", monastery_of_nine_names = "temple", bell_terraces = "temple", forbidden_sutra_vault = "temple", echo_sanctum = "temple", hall_of_kept_voices = "temple", unfixed_expedition_camp = "road", veil_of_unseeing = "road", hall_of_unspent_futures = "archive", threshold_between = "archive", memory_of_the_summoning = "archive", convergent_war_camp = "war", world_spanning_constructs = "archive", last_reliquary = "archive", seam_of_reality = "archive", lanqiao_rebuilt_threshold = "town", horizon_of_further_archives = "archive",
	shattered_waystone = "road", blood_pit_arena_war = "town", black_water_basin = "water", stilt_salvage_camp = "water", sunken_architect_city = "under", mortal_world = "town", wardens_memory_deeps = "archive", four_gate_throne_city = "town", all_roads_crossroads_town = "town", river_bridge_town = "town" }
function M.kind(loc)
	loc = tostring(loc or ""):lower()
	if KINDAT[loc] then return KINDAT[loc] end
	for _, k in ipairs(KINDO) do for w in KINDW[k]:gmatch("%S+") do if loc:find(w, 1, true) then return k end end end
	return "wild"
end

-- ───────────────────────────── who is here
local ROLES = {
	{ "worshipper", "the faithful", "one of the faithful" }, { "faithful", "the faithful", "one of the faithful" }, { "acolyte", "the acolytes", "one of the acolytes" }, { "cultist", "the cultists", "one of the cultists" },
	{ "disciple", "the disciples", "one of the disciples" }, { "villager", "the villagers", "one of the villagers" }, { "merchant", "the traders", "one of the traders" }, { "trader", "the traders", "one of the traders" },
	{ "stallholder", "the traders", "one of the traders" }, { "guard", "the guards", "one of the guards" }, { "bandit", "the bandits", "one of the bandits" }, { "refugee", "the refugees", "one of the refugees" },
	{ "monk", "the monks", "one of the monks" }, { "nun", "the sisters", "one of the sisters" }, { "soldier", "the soldiers", "one of the soldiers" }, { "pilgrim", "the pilgrims", "one of the pilgrims" },
	{ "hunter", "the hunters", "one of the hunters" }, { "scholar", "the scholars", "one of the scholars" }, { "archivist", "the archivists", "one of the archivists" }, { "prisoner", "the prisoners", "one of the prisoners" },
	{ "miner", "the miners", "one of the miners" }, { "gambler", "the gamblers", "one of the gamblers" }, { "elder", "the elders", "one of the elders" }, { "beast", "the beasts", "one of the beasts" },
}
local KINDWHO = { town = { "the townsfolk", "one of the townsfolk" }, temple = { "the monks", "one of the monks" }, wild = { "the hunters who work these parts", "one of the hunters" },
	ruin = { "the scavengers", "one of the scavengers" }, war = { "the soldiers", "one of the soldiers" }, throne = { "the courtiers", "one of the courtiers" },
	archive = { "the keepers", "one of the keepers" }, road = { "the travellers", "one of the travellers" }, cave = { "the people who live down here", "one of the people who live down here" } }
local LOCWHO = { { "reliquary_terraces", "the pilgrims", "one of the pilgrims" }, { "unfixed", "the map-makers", "one of the map-makers" }, { "convergent", "the people in the camp", "somebody from the camp" }, { "lanqiao_rebuilt", "the new arrivals", "one of the new arrivals" }, { "wayhouse", "the other guests", "one of the other guests" }, { "brass_meridians", "the clerks", "one of the clerks" }, { "last_reliquary", "your own people", "one of your own people" },
	{ "lantern", "your worshippers", "one of your worshippers" }, { "demon_market", "the traders", "one of the traders" }, { "stonegate_market", "the traders", "one of the traders" },
	{ "ironveil", "the miners", "one of the miners" }, { "sect", "the disciples", "one of the disciples" }, { "refugee", "the refugees", "one of the refugees" }, { "archive", "the keepers", "one of the keepers" },
	{ "library", "the keepers", "one of the keepers" }, { "temple", "the monks", "one of the monks" }, { "war", "the soldiers", "one of the soldiers" }, { "throne", "the courtiers", "one of the courtiers" } }
function M.who(step)
	local loc = tostring(step.location or "")
	for _, r in ipairs(LOCWHO) do if loc:find(r[1], 1, true) then return r[2], r[3] end end
	local t = (((type(step.logText) == "string" and step.logText) or "") .. " " .. ((type(step.desc) == "string" and step.desc) or "")):lower()
	local best, bn = nil, 0
	for _, r in ipairs(ROLES) do
		local n = 0; for _ in t:gmatch("%f[%a]" .. r[1] .. "s?%f[%A]") do n += 1 end
		if n > bn then best, bn = r, n end
	end
	if best then return best[2], best[3] end
	local k = KINDWHO[M.kind(step.location)] or KINDWHO.wild
	return k[1], k[2]
end
local function fill(s, step)
	local who, one = M.who(step)
	return (s:gsub("{who}", who):gsub("{one}", one):gsub("{place}", M.placeName(step.location)))
end
local function cap(s) return (s:gsub("^%l", string.upper)) end

-- ───────────────────────────── 1. instant actions continue the scene
-- per tag: what happens here, the thought it leaves you with, the follow-up it opens, and what you carry away
local TAG = {
	knowledge = { after = { "What you learn is small, but it shows you the shape of everything you don't know.", "It answers one question and opens three." },
		plan = "In a world like this, knowing is living. You start working out which of {who} would tell you more, if asked the right way.",
		fu = { "Question {one} in private", "You pick the one who has been watching you hardest and ask, quietly, away from the others. The answers come slowly, then all at once. Some of it is lies. Even the lies tell you what they are afraid of.", { insight = 6 } },
		carry = "What {one} told you in {place} sits at the back of your mind, and you keep testing it against everything you see." },
	guile = { after = { "It buys you a little. Not enough. It is enough to show you how much you don't know, and that in this world, not knowing is how people die.", "It works. It works so easily that you wonder what else would." },
		plan = "You begin planning to get the rest from {one}: the one who already looks at you as if you might be useful.",
		fu = { "Win over {one}", "A favour here, a kind word there, a promise you might even keep. By evening you have someone who tells you things, and who thinks it was their own idea.", { insight = 5 } },
		carry = "You left someone in {place} who tells you things now, and you mean to keep using them." },
	mercy = { after = { "It doesn't change much. It changes one thing for one person, and they will remember it.", "Nobody thanks you out loud. Someone looks at you differently, which is better." },
		plan = "You catch yourself looking for the next person who needs help here, and wondering how long you can afford to stay.",
		fu = { "Stay and help a while longer", "The work is slow and unglamorous. Nobody sings songs about mended walls. But by evening {who} are calling you by name, and someone has put food aside for you without being asked.", { karma = 3, insight = 2 } },
		carry = "{who} in {place} know your name now, and they say it kindly." },
	hunger = { after = { "It fills you, for a while. Hunger always comes back bigger.", "You feel stronger, and the place feels smaller, and both of those things are true." },
		plan = "Already you are measuring {who} the way a cook measures a pantry.",
		fu = { "Feed on {one} before you leave", "They see it in your eyes a heartbeat too late.", { qi = 0.3, karma = -6 }, fight = true },
		carry = "{place} is a little emptier since you passed through, and a lot quieter." },
	ruthless = { after = { "Nobody stops you. Everybody saw.", "It is faster than asking. It always is." },
		plan = "You notice how {who} step aside for you now, and you start to think about what else they would hand over if pushed.",
		fu = { "Squeeze {who} for everything else", "It goes faster the second time. Fear is efficient. By the time you leave, there is nothing left here worth taking, and nobody left who will meet your eyes.", { stones = 3, karma = -5 } },
		carry = "{who} in {place} still flinch when someone says your name." },
	bond = { after = { "It isn't trust yet. It is the place trust could grow.", "Something settles between you that wasn't there before." },
		plan = "You start thinking about who here you could count on, if it came to it, and what it would take to keep them.",
		fu = { "Share a meal with {who}", "It is badly cooked and fairly shared. Somebody tells a story that everyone else has heard before, and they laugh anyway, and so do you.", { hp = 1, insight = 2, karma = 2 } },
		carry = "You left friends of a sort in {place}." },
	order = { after = { "They accept it. Accepting is not the same as agreeing.", "It holds, for now. You wonder how long it will hold without you." },
		plan = "You realise {who} will bring you the next quarrel too, and the one after. You start thinking about a rule that would hold without you.",
		fu = { "Set down a rule that outlasts you", "You say it plainly enough that a child could repeat it, and strictly enough that nobody can twist it. Someone carves it on a post by the well before you leave.", { karma = 3, insight = 3 } },
		carry = "The rule you left in {place} is still argued over, and still kept." },
	control = { after = { "Holding back costs more than any fight. You feel the cost settle in you like a stone.", "The urge passes. It leaves a bruise where it was." },
		plan = "You wonder how long you can keep doing this, and what you will do on the day you can't.",
		fu = { "Sit until the urge is gone", "You find a quiet corner and breathe until your hands stop shaking. It takes longer than you would like. When you stand up, you feel lighter than you have in days.", { insight = 4, karma = 2 } },
		carry = "The calm you found in {place} is still holding. For now." },
	pact = { after = { "The promise settles on you like a cold hand on the back of your neck.", "Somewhere, something writes your name down." },
		plan = "You start thinking about what you will owe, and when it will be collected.",
		fu = { "Read the terms again, carefully", "The words have shifted since you agreed to them. Not much. Just enough to remind you who wrote them.", { insight = 3, qi = 0.1 } },
		carry = "The seal you left in {place} is still waiting for you to come back." },
	wild = { after = { "The ground feels different under your feet now. Yours.", "Everything that hunts here knows your scent now." },
		plan = "You start learning the shape of this territory: its water, its hiding places, and whatever else hunts here.",
		fu = { "Walk the edges of your new ground", "You walk until you know where it ends. Twice, something bigger watches you from the dark and decides not to.", { qi = 0.2, insight = 2 } },
		carry = "The scent you left in {place} still warns things off." },
	harmony = { after = { "For one breath the two halves of you agree. It is the quietest you have ever been.", "Both bloods go still at once, like two dogs hearing the same sound." },
		plan = "You wonder whether you could find that quiet again on purpose.",
		fu = { "Sit with both halves a while longer", "You don't force it. You let them both talk until neither has anything left to say.", { qi = 0.2, insight = 3 } },
		carry = "The quiet you found in {place} stays with you for a while." },
	truth = { after = { "Some of {who} kneel. Some run. You remember which.", "Nobody can unsee it now. Neither can you." },
		plan = "You start sorting them in your head: who might follow you, and who might sell you.",
		fu = { "Speak to the ones who knelt", "They don't want orders. They want to know what you are. You tell them some of it. It is enough.", { karma = 2, insight = 3 } },
		carry = "The ones who knelt to you in {place} have not forgotten." },
	dominion = { after = { "The place answers to you now. It is a strange, heavy feeling.", "Everyone here has stopped pretending they have a choice." },
		plan = "You begin to think about how to hold what you have taken once you leave.",
		fu = { "Name someone to hold it for you", "You choose the one who is most afraid of you and least afraid of everyone else. It is the right choice. It usually is.", { stones = 2, karma = -2 } },
		carry = "Someone in {place} holds it in your name." },
	sacrifice = { after = { "It costs you. It is supposed to.", "You feel lighter and poorer, and you can't tell which matters more." },
		plan = "You wonder who would do the same for you, and decide not to count on it.",
		fu = { "Make sure it reached the right people", "You check. It did. Mostly. One of {who} pressed the gift into someone else's hands, which is more than you hoped for.", { karma = 3, insight = 2 } },
		carry = "What you gave up in {place} is still doing good there." },
}
-- the passage shown when you do an instant action here
function M.after(G, step, i)
	local t = TAG[i.tag or ""]; if not t or i.fu or i.echo then return nil end
	local h = hash(tostring(step.id) .. tostring(i.id or i.title))
	return fill(pick(t.after, h) .. " " .. t.plan, step)
end
-- follow-ups: a done instant opens the next thing you would do here
function M.followups(G, step, done)
	if step.noInstants or step.location == "void" or step.location == "real_world" then return {} end
	local out = {}
	for key, ok in pairs(done or {}) do
		if ok and type(key) == "string" and key:sub(1, 3) ~= "fu_" then
			local tag = G.flags and G.flags.sceneTag and G.flags.sceneTag[step.id .. "|" .. key]
			local t = tag and TAG[tag]
			if t and t.fu and not done["fu_" .. key] then
				local fu = t.fu
				table.insert(out, { id = "fu_" .. key, title = fill(fu[1], step), text = fill(fu[2], step), fx = fu[3], tag = tag, need = 0, fu = true, fight = fu.fight and { realm = -1 } or nil, carryTag = tag })
			end
		end
	end
	table.sort(out, function(a, b) return a.id < b.id end)
	return out
end
-- remember which tag an instant had (follow-ups and detours need it), and what you take away
function M.done(G, step, i)
	G.flags = G.flags or {}
	G.flags.sceneTag = G.flags.sceneTag or {}
	if i.tag and not i.fu then G.flags.sceneTag[step.id .. "|" .. tostring(i.id or i.title)] = i.tag end
	local n = 0; for _ in pairs(G.flags.sceneTag) do n += 1 end
	if n > 120 then G.flags.sceneTag = {} end          -- old chapters' notes are not needed any more
	if i.fu and i.carryTag and TAG[i.carryTag] then G.flags.sceneCarry = { text = cap(fill(TAG[i.carryTag].carry, step)), from = step.id } end
end

-- ───────────────────────────── 2. what you walk past catches up with you
local DETOUR_OF = { mercy = "need", bond = "need", sacrifice = "need", knowledge = "known", truth = "known", control = "known", harmony = "known",
	guile = "rival", dominion = "rival", order = "rival", hunger = "hunt", ruthless = "hunt", wild = "hunt", pact = "hunt" }
-- called when you choose a road; returns a detour chapter id if something you skipped follows you
-- v28 part 29: a skipped moment that matters to another storyline leads into it (first one not yet met), else the old detour
local SKIPTO = { need = { "cs_sparrow", "sp_wc", "cs_gu" }, known = { "cs_wen", "sp_om", "sp_sc" }, rival = { "cs_huo", "cs_lian", "cs_mo" }, hunt = { "cs_kang", "sp_se", "cs_qing" } }
local SKIPLEAD = {
	need = "You didn't stop to {what} back in {place}. Somebody else did, and what they told you about it is how you ended up here, in somebody else's story.",
	known = "You walked past the chance to {what} in {place}. The question stayed with you, and followed you down a road you didn't plan to take.",
	rival = "You let someone else {what} in {place}. They took the chance you didn't, and the people it brought them to are the people you meet now.",
	hunt = "You left it unfinished in {place}: you never chose to {what}. Unfinished things leave trails, and something has been following yours.",
}
function M.skipDetour(G, step, skipped, to)
	if not to or to == "__return" or step.arcTitle or step.crossroads or step.isHub or step.ending or step.location == "void" or step.location == "real_world" then return nil end
	if G.flags.arcReturn then return nil end
	local h = hash(tostring(step.id) .. tostring((G.world and G.world.seed) or 7))
	if h % 4 ~= 0 then return nil end          -- some of the time, not every time
	G.flags.skDone = G.flags.skDone or {}
	for k = 0, #skipped - 1 do
		local i = skipped[(h + k) % #skipped + 1]
		local d = DETOUR_OF[i.tag or ""]
		if d and not G.flags.skDone[d] then
			G.flags.skDone[d] = true
			local who = M.who(step)
			G.flags.skip = { place = M.placeName(step.location), who = who, what = i.title, from = step.id }
			G.flags.arcReturn = to
			-- v28 part 29: what you walked past grows into someone else's story when it matters to one
			local X_ = M._STEPS
			for _, sid in ipairs(SKIPTO[d] or {}) do
				local key = sid:match("^%a+_(%a+)")
				if X_ and X_[sid] and not G.flags["met_" .. sid] and not G.flags["cs_dead_" .. key] and not G.flags[sid .. "_done"] then
					G.flags["met_" .. sid] = true
					G.flags.skipLead = ((SKIPLEAD[d] or ""):gsub("{what}", ((i.title or "it"):lower():gsub("%%", "%%%%"))):gsub("{place}", ((G.flags.skip.place or "that place"):gsub("%%", "%%%%"))))
					return sid
				end
			end
			return "sk_" .. d .. "_1"
		end
	end
	return nil
end
-- {place}/{who}/{what} in a detour chapter are filled from what you walked past
function M.skipText(G, t)
	local s = G.flags and type(G.flags.skip) == "table" and G.flags.skip or {}          -- part 36: never show a raw {place}
	if type(t) ~= "string" or not t:find("{", 1, true) then return t end
	return (t:gsub("{place}", s.place or "that place"):gsub("{Who}", cap(s.who or "the people there")):gsub("{who}", s.who or "the people there"):gsub("{what}", (s.what or "it"):lower()))
end
local function c(title, desc, karma, leadsTo, extra) local x = { title = title, desc = desc, karma = karma, leadsTo = leadsTo }; for k, v in pairs(extra or {}) do x[k] = v end; return x end
local DET = {
	{ "sk_need_1", "The One You Walked Past", "You are half a day down the road from {place} when you hear running feet behind you. It is a boy from {place}, out of breath, and he does not waste any of it on greetings.\n\n'You were there,' he says. 'You could have helped.' He looks at your hands, then at your face. 'It got worse after you left.'\n\nHe tells you the rest as you walk. When you did not stop, someone else had to, and they were not strong enough. Now {who} are worse off than before, and some of them have started saying your name the way people say the name of a storm that passed close and did not stop.",
		{ c("Go back and set it right", "Two days lost. You go anyway.", 5, "sk_need_2"), c("Give him what you can spare and walk on", "Stones in a small hand. It is something. It is not enough, and you both know it.", 1, "__return"),
			c("Tell him it is not your problem", "He stops following you. He does not stop looking.", -4, "__return", { flag = "sk_need_refused" }) } },
	{ "sk_need_2", "Late Help", "Going back costs you two days, and {place} does not thank you for coming. Nobody says it, but you can hear them thinking it: now? Now you come?\n\nYou work anyway. You work until your hands are raw and the thing you walked past is mended, or buried, or both. When you leave for the second time, nobody walks you out. But nobody spits, either, and the boy runs beside you all the way to the edge of town, as if he has decided you belong to him.",
		{ c("Take the long road back to where you were going", "Two days late. Lighter, somehow.", 3, "__return"), c("Let the boy walk with you as far as the next town", "He talks the whole way. You find you don't mind.", 2, "__return", { flag = "sk_need_companion" }) } },
	{ "sk_known_1", "Someone Else Asked", "There was something to learn in {place}, and you walked past it. Somebody else didn't.\n\nYou meet them at a waystation two days later: a thin cultivator in a borrowed coat, who knows things about {place} that you should have known, and who has worked out exactly who you are. 'You were there before me,' they say, pleased with themselves. 'You missed the best part.'\n\nThey offer to sell you what they learned. The price is not money. They want to know where you are going.",
		{ c("Trade: tell them where you're going", "Knowledge for knowledge. Fair, if they are.", 0, "sk_known_2", { flag = "sk_known_traded" }), c("Take it from them by force", "They are thinner than you. Probably weaker. Probably.", -4, "sk_known_2", { fight = { name = "The cultivator in the borrowed coat", realm = 0 } }),
			c("Walk away", "Some prices you can see. This one you can't.", 1, "__return") } },
	{ "sk_known_2", "What They Knew", "What they tell you is worth having. It fills a hole in your understanding of {place} that you didn't know was there, and it explains a few things you saw there and didn't understand at the time.\n\nIt also means there is someone on the road who knows more about you than you would like. You catch yourself checking behind you, now and then, for a borrowed coat.",
		{ c("Go on, wiser and warier", "Back to the road you meant to take.", 0, "__return") }, { insight = 6 } },
	{ "sk_rival_1", "The Advantage You Left", "The thing you could have taken in {place}, someone else took.\n\nYou hear about it before you see them: a rival with good boots and a better smile, spending it loudly in the next town and telling anyone who will listen how easy it was. Worse, they are heading the same way you are, and they have the head start you gave them.",
		{ c("Race them there", "Push hard. Sleep less. Arrive first.", 0, "__return", { fx = { qi = 0.1 } }), c("Offer to travel together", "Keep your rivals where you can see them.", 2, "sk_rival_2", { flag = "sk_rival_partner" }),
			c("Settle it now", "One of you is not going to arrive.", -5, "sk_rival_2", { fight = { name = "The rival with good boots", realm = 0 } }) } },
	{ "sk_rival_2", "A Shared Road", "Whatever happened between you and the rival, the road is quieter afterwards. You learn a few things about how they work: how they talk to {who} in a new place, how they get people to hand things over, and how quickly they smile.\n\nYou also learn that you did not like watching someone else take what was yours. That is worth knowing about yourself.",
		{ c("Go on", "Back to your own road, and your own business.", 0, "__return") } },
	{ "sk_hunt_1", "What You Didn't Finish", "You left something alive in {place} that you should have finished. It has followed you.\n\nOn the second night it comes out of the dark at the edge of your fire, and it has clearly been eating well since you left. It does not hurry. It sits down where you can see it, the way a creditor sits down, and waits for you to decide how this ends.",
		{ c("Fight it", "Finish what you started.", 0, "sk_hunt_2", { fight = { name = "The thing that followed you", realm = 1 } }), c("Run, and keep running", "It lets you go. That is somehow worse.", -1, "__return", { flag = "sk_hunt_fled" }),
			c("Offer it what it wants", "You both know what that is.", -4, "__return", { flag = "sk_hunt_fed" }) } },
	{ "sk_hunt_2", "Finished", "It dies harder than it should have, and it takes a piece of you with it. When it is over you sit by the embers for a long time, breathing, and thinking about every other thing you have left unfinished behind you.\n\nIn the morning you go on, a little stronger, a little more careful about what you leave alive.",
		{ c("Go on", "Back to the road you meant to take.", 0, "__return") }, { qi = 0.3 } },
}
function M.install(STEPS)
	M._STEPS = STEPS
	for _, d in ipairs(DET) do
		STEPS[d[1]] = { id = d[1], title = d[2], branchName = d[2], logTitle = d[2], logText = d[3], desc = "", location = "road", choices = d[4], fx = d[5], noInstants = true, noLoops = true, skipDetour = true }
	end
end

-- ───────────────────────────── 3. every journey is explained
local TRAVEL = {
	apart = { "There is no road to {to}. You stop walking, at some point, and you are there.", "You do not travel to {to} so much as run out of other places.", "The distance folds, politely, and {to} is in front of you.", "One step is on the ground. The next one isn't, quite. This is {to}." },
	town = { "First a dog, then a wall, then a gate with a bored man leaning on it. Then {to}.", "People start to walk beside you, then in front of you, then into you. This is {to}.", "The road turns to paving under you, and the paving turns into {to}.",
		"The road fills up as you go: carts, then houses, then noise, until {to} closes around you.", "You smell {to} before you see it: smoke, cooking and too many people.",
		"There's a milestone, and then a man asleep against a milestone, and then {to}.", "You hear hammering, and a bell, and somebody shouting about fish. It's {to}, and it's been up for hours.", "The fields get smaller and the walls get closer together, and by the time that you notice, you're in {to}.", "A goose sees you the last half mile into {to}. It doesn't like your boots.",
		"You come into {to} behind a hay cart, at the speed of the hay.", "Somebody's put a bench at the top of the last hill, for people who want to look at {to} before they go into it. You sit on it for a bit.", "There are lamps in {to}, a good way off, and you walk at them until they turn into windows.", "A small girl on a gate tells you that this is {to}, and that you've got to say please.",
		"The ditch turns into a gutter, and the gutter's got a street next to it. That's {to}.", "You ask how far it is to {to}, and the man looks at you, and then he looks at the wall that you're leaning on.", "You wash your face in a trough on the way into {to}. The horse moves over.", "You get to {to} in the rain, with everybody else who hadn't thought about the rain." },
	temple = { "The last part of the way is steps, cut into the mountain by people who wanted the climb to hurt.", "Bells reach you long before {to} does.", "There's a queue at the bottom of the hill, and you join it, and by the top you know everybody's knees.", "Somebody has swept the whole road up to {to}. You find yourself walking on the edge of it.", "You pass eleven small shrines on the way up. The first has fruit in front of it, and the last has only got a view.", "You hear {to} counting its breaths before you see the roof.", "The pines get older as you climb, and so does the paving." },
	wild = { "Nobody has mended this path in years. After the second river there is nothing left of it to mend.", "The last house has a light in it. After that there are no more lights.", "You follow a stream uphill until it is only wet stones, and then you follow the stones.",
		"The trees close behind you like a door somebody is being quiet about.", "It takes three days, and on two of them you see nobody at all.", "The birds stop talking when you come, and start again when you have passed.",
		"The road gives up somewhere along the way, and after that it is just you and the trees.", "You leave the paths behind. Out here the only signs are tracks." },
	ruin = { "Nobody else is going where you are going. The road shows it: grass through the stones, then no road at all.", "The closer you get to {to}, the quieter the birds become.", "The last shepherd won't take his sheep past a certain wall. He can't tell you why. You see why.", "There's a road under the grass, a good one. You find it with your feet.", "You ask for {to}, and people point, and then they put their hand away in their sleeve.", "A signpost, with the name taken off it. Someone went to some trouble with a chisel. That's how you know that you're close." },
	war = { "You smell {to} before you hear it, and you hear it long before you want to.", "Burned fields, then empty villages, then soldiers who look at you too long.", "Everyone on the road is going the other way, with their beds on their backs. They don't try to stop you. They just move over.", "You sleep in a house with a table laid for five. In the morning you wash up the bowls, and go on.", "The crows are fat here, and in no hurry." },
	throne = { "Every gate on the way is taller than the last, and there's nobody on any of them.", "The roads here are paved and empty. Nobody walks to {to} unless they have to.", "You notice that you've begun to walk more quietly. Nothing has asked you to.", "There's no wind for the last mile. Your clothes hang straight down, as if they were listening.", "The way to {to} has got shorter. It isn't you. It's stopped pretending to be far.", "Four days, and the note gets no louder, only nearer, until you can't tell it from your own teeth.", "You know this road by now: which stone tips, and where the wind stops, and the place where you always look back." },
	archive = { "The way to {to} is not marked. You have to ask, and the people who know do not like being asked.", "Paper smell, dust and silence, long before you see the doors.", "The last person you ask for the way writes it down for you, and then asks for the paper back.", "You find {to} on the third try. The first two times you'd walked past it, and it had let you.", "The nearer you get to {to}, the lower people talk.", "You've begun to know the way to {to} by the smell of glue.", "There is a lamp in one window of {to}. There always is. You've never seen who lights it.", "You go up to {to} with your hands clean. You'd washed them at the last stream, without thinking about it." },
	water = { "You can smell the water a long time before there is any. It's old iron, and tea.", "The ground gets softer, and then it gets wet, and then it's planks.", "There's a line of posts, with a lamp on every third one, and you follow them out.", "A man in a flat boat takes you the last mile. He doesn't look over the side, and you see why.", "You take your boots off for the last bit. Everybody does. There's a row of them.", "The reeds stop, and there's the black water, and nothing at all on the other side of it." },
	under = { "You take a breath, and you go down the steps, and the steps go on.", "Somebody ties a rope round you, and pulls it twice, and that means goodbye.", "It's green, and then it's dark green, and then there's a street.", "You go down past the weathercock, and then past the bell, and then past the clock.", "The water closes over your hat. It's quite warm. After a while there are front doors." },
	road = { "You sleep under a cart one night and in a temple porch the next.", "The milestones count down to somewhere you aren't going.", "Two days of dust, one of rain, and then a morning so clear it feels like an apology.",
		"You walk. Days go by the way they do on a road: weather, blisters and other people's stories.", "The road does what roads do. It takes you on." },
	cave = { "You go in while it is still day. It stops being day almost at once.", "The way in is narrow, and it was not made for anyone your size.", "Behind you the mouth of it shrinks to a coin, then a star, then nothing.",
		"The light goes first, then the sounds of the surface, then your sense of how long you have been walking.", "Down. Then further down. The air gets colder and older." },
}
-- part 52: the lines between places are not heard again until the others have had their turn
local BACK = { "With that behind you, you turn back to the road you had meant to take.", "You pick up your own road where you left it.", "The detour is over. Your own road is still where you left it, looking a little put out.", "Then back, the long way, to the thing you were doing before all this.", "Nobody sees you off. You go back to your own business.",
	"Where were you? Ah. Yes. There.", "You had somewhere to be, before this. You still do.", "It takes you a morning to find your own road again, and an hour to remember why you were on it.", "And that is that. The road you left has waited for you.", "You find your own footprints where you'd turned off, with rain in them, and go on from there.", "It's a long way back to where you were. You spend it telling the story to yourself, and getting it slightly wrong.", "You had left something half done. You can't say that it has missed you.", "For a day or so you go on looking over your shoulder. Then you start looking ahead again.", "Back, then. It feels odd, for the first mile, like a coat that you've been lent and have to return.", "You take up your own business again. It's been sitting there with its arms folded.", "Your own troubles are where you put them down. You pick them up." }
local CHOSE = { "You leave {from} with what you decided there still going round in your head.", "You look back at {from} once. Then you stop looking back.", "By the time anybody in {from} has an opinion about it, you are gone.", "It is done, and {from} has no more to say to you.",
	"There is no undoing it, so you go, and leave {from} to get used to it.", "What happened in {from} goes with you, a few steps behind.", "You leave {from} the way you leave most places now: quickly, and by the back.", "You are a good way out of {from} before you think of what you should have said.", "Somebody in {from} will tell it differently. You let them have it.", "You go before {from} can thank you, or the other thing.", "You close the door of {from} behind you. It takes two tries.",
	"You had thought that you would feel it more, leaving {from}. That comes later, about the third milestone.", "You take one thing away from {from}, and it isn't the sort that goes in a bag.", "Behind you, {from} gets small, and then it's a smudge, and then it's a story.", "You don't say goodbye to {from}. You both know." }
local NOTHING = { "There is nothing left for you in {from}, so you go.", "You have seen what {from} had to show you.", "Nothing keeps you in {from}, and nothing tries to.", "You leave {from} on a day like any other.", "You fold your blanket, and that is the end of {from}.", "You leave {from} early, while the dogs are still asleep.", "It's time to be out of {from}. Your feet knew it yesterday." }
local AFTERIT = { "After that, there is no reason to stay in {from}.", "After that, {from} feels smaller, and you leave it.", "After that, you do not stay in {from} for long.", "After that, {from} has nothing to say to you, nor you to it.", "You stay one more night in {from}. It's one too many.", "Then it's done, and there's the road out of {from}, just where it was.", "It's a while before you can walk out of {from} at an ordinary speed.", "You leave {from} by the way that you came in. It looks different from this side." }
local TAKEN = { "You never reach where you were going. On the way, the world has other plans, and they find you first.", "You set out for one place and arrive in the middle of something else.", "You had a plan for today. The road had another.", "Half a day out, something else finds you.", "You mean to go straight there. You don't.", "It should have been a quiet walk.", "The road forks where there was no fork yesterday, and your feet choose before you do." }
local function turn(G, list, h, from)
	local f = G and G.flags; if type(f) ~= "table" then return (pick(list, h):gsub("{from}", function() return from or "" end)) end
	f.bridgeSeen = type(f.bridgeSeen) == "table" and f.bridgeSeen or {}
	local best, bestAt
	for i = 0, #list - 1 do
		local l = list[(h + i) % #list + 1]; local at = table.find(f.bridgeSeen, hash(l)) or 0
		if not best or at < bestAt then best, bestAt = l, at end
		if at == 0 then break end
	end
	if bestAt > 0 then table.remove(f.bridgeSeen, bestAt) end
	table.insert(f.bridgeSeen, hash(best)); while #f.bridgeSeen > 160 do table.remove(f.bridgeSeen, 1) end
	return (best:gsub("{from}", function() return from or "" end))
end
-- a chapter that already tells you how you got there does not need us to tell it again
local ARRIVE = { "you run", "you walk", "you arrive", "you reach", "you climb", "you follow", "you ride", "you leave", "you go ", "you come ", "by dawn", "by nightfall", "days later", "a day later", "the road", "journey", "you travel", "you make it", "you find yourself", "you are carried", "they carry", "you wake" }
local function explained(st)
	local t = (((type(st.logText) == "string" and st.logText) or "") .. ""):sub(1, 260):lower()
	for _, w in ipairs(ARRIVE) do if t:find(w, 1, true) then return true end end
	return false
end
local function area(loc) return tostring(loc or ""):match("^([^_]+)") end
-- part 65: on a road, at a gate, in a town
local function prep(t, n)
	local w = (n:find("^the road") or n:find("[Rr]oad$")) and "on" or (n:find("^the edge") or n:find("^the mouth") or n:find("^the gate") or n:find("^the crossroads") or n:find("[Ww]aystone$")) and "at"
	if not w then return t end
	local out, i = {}, 1
	while true do
		local a, b = t:find(" in " .. n, i, true); if not a then break end
		table.insert(out, t:sub(i, a) .. w .. " " .. n); i = b + 1
	end
	return table.concat(out) .. t:sub(i)
end
-- called from go(): fromStep is where you were, st is where the story takes you; detour/returning explain themselves
-- part 54: a new act opens by saying, in two or three lines, how you got here: your own main choices since the last one
-- part 65: by the places you came through, in the order you came through them. It used to read your old choices back to you word for word.
local OPENED = { "It has been a long road to this place. {P}: you could draw it with your eyes shut.", "You go over it in your head, the way you'd pat your pockets. {P}. It's all there.", "A man at the roadside asks you where you've come from, and you have to count it off on your fingers. {P}. He'd only been making conversation.",
	"Your boots have got some of everywhere on them by now. {P}. You bang them on a gatepost, and most of it stays on.", "You used to be able to say where you'd been in one breath. You try it. {P}. You have to stop in the middle.", "At night you've taken to saying the names over, so that you won't lose any. {P}.",
	"You turn round once, to look back. You can't see any of it from here. {P}. It's all behind that one hill.", "If you ever tell this to anybody, you'll have to start by drawing a map. {P}. You'd need a bigger table." }
function M.recap(G, st, STEPS, fromId)
	if not st.act or st.arcTitle or G.flags.actAt == st.act then return nil end
	local first = G.flags.actAt == nil
	G.flags.actAt = st.act
	if first or type(G.flags.lastIds) ~= "string" then return nil end
	local here, from = M.placeName(st.location), STEPS[fromId] and M.placeName(STEPS[fromId].location)
	local got, seen = {}, { [here] = true, [from or ""] = true }
	local l = string.split(G.flags.lastIds, "|")
	for i = #l, 1, -1 do
		local loc = STEPS[l[i]] and STEPS[l[i]].location
		if loc and NAMES[loc] and #got < 3 and loc ~= "void" and loc ~= "within" and loc ~= "white_room" and loc ~= "real_world" then local n = M.placeName(loc); if not seen[n] then seen[n] = true; table.insert(got, 1, n) end end
	end
	if #got < 2 then return nil end
	local p = #got == 2 and got[1] .. ", and then " .. got[2] or got[1] .. ", " .. got[2] .. ", " .. got[3]
	p = p:sub(1, 1):upper() .. p:sub(2)
	return (turn(G, OPENED, hash(tostring(st.id))):gsub("{P}", function() return p end))
end
-- part 67: places you can walk between before your tea goes cold. Going from one to the other is not a journey, and nobody tells you about the road
local GROUND = {}
for i, l in ipairs({ "eastern_valley first_archive", "black_water_basin stilt_salvage_camp sunken_architect_city", "sunken_architect_city archivists_threshold", "lanqiao_river_town ninefold_ferry_docks", "heshan_gate_city contested_border_marches mortal_war_camp", "reliquary_terraces archive_outer_seals second_archive_interior archivists_threshold ironwood_siege_lines pilgrim_encampment", "monastery_of_nine_names forbidden_sutra_vault bell_terraces echo_sanctum hall_of_kept_voices shurens_waystone", "coldhearth_waystation high_pass_road memorial_cairns", "court_of_brass_meridians desert_observatory sandbound_relic_vault", "wayhouse_splintered_paths shifting_dune_sea hybrid_relic_shrine", "vigil_of_stilled_hours sealed_throne_antechamber wardens_memory_deeps", "unfixed_expedition_camp veil_of_unseeing shifting_third_archive", "hall_of_unspent_futures third_archive_interior convergence_of_archivists", "threshold_between memory_of_the_summoning", "last_reliquary seam_of_reality throne_of_the_architects", "lanqiao_rebuilt_threshold ninefold_ferry_docks horizon_of_further_archives" }) do
	for w in l:gmatch("%S+") do GROUND[w] = GROUND[w] or {}; GROUND[w][i] = true end
end
function M.nextDoor(a, b) for i in pairs(GROUND[a] or {}) do if GROUND[b] and GROUND[b][i] then return true end end return false end
function M.bridge(G, fromStep, st, how, near)
	if type(st) ~= "table" or type(fromStep) ~= "table" then return nil end
	if tostring(fromStep.id):match("^rd_") and fromStep.road and not st.road and not st.way then return require(game:GetService("ReplicatedStorage").XianDays).on(G, st) end          -- part 61: a story on the road puts you back on your own way
	if fromStep.root and not st.way then return require(game:GetService("ReplicatedStorage").XianRoot).on(G, fromStep, st) end          -- part 77
	if fromStep.past and not st.way then return require(game:GetService("ReplicatedStorage").XianPast).on(G, st) end          -- part 76
	if fromStep.night and not st.way then return require(game:GetService("ReplicatedStorage").XianThreads).on(G, st) end          -- part 75
	if fromStep.lastChapter and how ~= "return" then return nil end          -- part 70: a last chapter's own words carry you to the next one
	if st.opening or fromStep.opening or st.way or fromStep.way or (tostring(fromStep.id):match("^dm_hw%d") and tostring(st.id):match("^dm_[hw]")) then return nil end          -- part 57: the fall, the landing and the travel chapters tell the way themselves
	local a, b = fromStep.location, st.location
	if not a or not b or a == b or b == "void" or a == "void" or a == "real_world" or b == "real_world" or b == "within" or st.skipDetour then return nil end
	if M.placeName(a) == M.placeName(b) or area(a) == area(b) then return nil end          -- the same place, or another corner of it
	if not how and M.nextDoor(a, b) then near = true end
	local told = near or explained(st)
	local h = hash(tostring(fromStep.id) .. ">" .. tostring(st.id))
	local from, to = M.placeName(a), M.placeName(b)
	local parts = {}
	local ch = G.storyFlow and G.storyFlow.choices and G.storyFlow.choices[fromStep.id]
	if near or how ~= "return" and how ~= "taken" and (a == "road" or from == "the road") then          -- two rooms of the same place: no travelling. And you can't walk out of a road by the road
	elseif how == "return" then
		table.insert(parts, turn(G, BACK, h // 3))          -- part 51: not the same sentence every time
	elseif how == "taken" and st.arrival then          -- part 72: you've got where you were going. You're only standing in the door of it
		return nil
	elseif how == "taken" then
		table.insert(parts, turn(G, TAKEN, h // 3))
	elseif ch and type(ch.recap) == "string" and ch.recap:find("^You ") and #ch.recap < 220 then
		table.insert(parts, turn(G, AFTERIT, h // 3, from))          -- part 49: what you did is already told above this line
	elseif ch then
		table.insert(parts, turn(G, CHOSE, h // 3, from))
	elseif not told then
		table.insert(parts, turn(G, NOTHING, h // 3, from))
	end
	local named = false
	if not told then local far = false; pcall(function() far = M.kind(b) == "wild" and require(game:GetService("ReplicatedStorage").XianStoryX).APART[b] == true end); local tl = turn(G, far and TRAVEL.apart or b ~= "mortal_world" and TRAVEL[M.kind(b)] or TRAVEL.road, h); named = tl:find("{to}", 1, true) ~= nil; table.insert(parts, (tl:gsub("{to}", function() return to end))) end
	local carry = G.flags and G.flags.sceneCarry
	if carry and carry.from == fromStep.id and type(carry.text) == "string" then table.insert(parts, carry.text) end
	if #parts == 0 then return nil end
	if not told and not named then table.insert(parts, "Then you are in " .. to .. ".") end
	return prep(prep(table.concat(parts, " "), from), to)
end

return M
