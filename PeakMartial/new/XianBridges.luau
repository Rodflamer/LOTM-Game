-- XianBridges v14: joins every chapter to the road. Four opening roads pointed at chapters that were never written, and 71 finished
-- chapters had no choice leading to them. Both are fixed here, so the story (and its map) is one connected thing.
local M = {}
local NL2 = string.char(10, 10)
local function ch(id, loc, title, desc, text, choices)
	local s = { id = id, title = title, branchName = title, desc = desc, logTitle = title, logText = text, location = loc, choices = {} }
	for _, c in ipairs(choices) do table.insert(s.choices, { title = c[1], desc = c[2], karma = c[3], leadsTo = c[4], flag = c[5], major = c[6], recap = c[7] }) end
	return s
end
M.NEW = {
	ch("beast_spring", "outskirts", "The Spring Under the Roots", "Where every beast in the valley comes to drink.", "The river grows narrower and warmer until it is a pool the size of a room, under a tree too old to have a name. Everything is here. Wolf beside deer, a tiger with its chin on its paws, and nobody hunting." .. NL2 .. "An old law holds at this water. You can feel it settle on your shoulders like a hand, checking whether you know how to behave." .. NL2 .. "Across the pool a stag with moss on its antlers raises its head and waits to see what kind of animal you are.", {
		{ "Drink, and lower your head", "You are a guest. Guests bow.", 5, "outskirts_encounter", "spring_bowed", true, "You drank at the beast spring as a guest." },
		{ "Wait until the weakest has drunk", "The rule under the rule.", 8, "outskirts_underground", "spring_waited", nil, "At the spring you let the weakest drink first." },
		{ "Sit among them until morning", "Learn what the truce feels like from the inside.", 3, "outskirts_encounter", "spring_stayed" },
		{ "Break the truce", "Everything you could ever hunt, in one place.", -14, "outskirts_hunt", "spring_broken", true, "You broke the truce at the beast spring. The valley remembers." } }),
	ch("temple_enlighten", "mountain_temple", "Sweeping the Same Step", "The temple has accepted you. It has given you a broom.", "For forty days you sweep one step. It is a good step. It is, by the twentieth day, the only step in the world." .. NL2 .. "On the forty-first an old nun sits down on it, in the leaves you have just moved, and asks what you have learned." .. NL2 .. "'That it gets dirty again,' you say." .. NL2 .. "'Hm,' says the nun, and does not get up. 'And who told you it was dirty?'", {
		{ "'Nobody. I decided.'", "She laughs until she has to hold the wall.", 8, "temple_arrive", "temple_decided", true, "You told the nun the dirt was your own decision." },
		{ "Hand her the broom", "A better answer than most.", 4, "temple_arrive", "temple_broom" },
		{ "Sweep around her", "It is still your step.", 2, "outskirts_encounter", "temple_around" },
		{ "Ask for the scriptures instead", "You came to learn, not to clean.", -2, "peak_ascetic_path", "temple_scripture" } }),
	ch("sage_encounter", "mortal_world", "The Patient Who Was Pretending", "You came to heal a village. One of the sick is not sick.", "Thirty people with river fever, and one old man with no fever at all who has been lying among them for a week, moaning on schedule." .. NL2 .. "When you reach his mat he opens one eye. 'You skipped the rich house,' he says. 'You did the tannery first.'" .. NL2 .. "'The tannery was worse.'" .. NL2 .. "'So it was.' He sits up, and the whole room's breathing eases, all at once, as if someone had lifted a stone off it. 'I had a sect once,' says the old man. 'I gave it away. Would you like to know why, or would you like to know how I did that?'", {
		{ "'How.'", "There will be other fevers.", 3, "outskirts_encounter", "sage_how", nil, "The retired sect master taught you to ease a room." },
		{ "'Why.'", "He looks, for the first time, his age.", 8, "ironveil_arrive", "sage_why", true, "You asked the old master why he gave his sect away." },
		{ "'You could have done that a week ago.'", "Say the true thing.", 6, "ironveil_arrive", "sage_rebuked", true, "You rebuked a retired sect master, and he thanked you." },
		{ "'What is it worth to you that I say nothing?'", "Everyone has a price. Even saints.", -8, "merchant_road", "sage_sold" } }),
	ch("body_reforge", "dark_ravine", "What the Ruins Take First", "Pain sharpens the will. The ruins have a whetstone.", "The stair goes down past the last torch and then past the idea of torches. At the bottom is a table with grooves in it, and beside it, patient as furniture, a thing with a great many careful hands." .. NL2 .. "It does not threaten. It lists. The bones it can replace, and with what; the nerves it would prefer to keep; the order in which you will wish to stop." .. NL2 .. "'You may keep one part,' it says kindly. 'Most people choose the wrong one.'", {
		{ "Keep your hands", "You will need to hold things.", -4, "ravine_arrive", "reforge_hands", true, "In the ruins you kept your hands, and gave the rest." },
		{ "Keep your face", "Somebody might still know it.", 2, "ravine_arrive", "reforge_face", true, "In the ruins you kept your face, and gave the rest." },
		{ "Keep nothing", "It stops, and puts down one of its knives, and asks again.", -14, "demon_market_path", "reforge_nothing", true, "You let the ruins take everything." },
		{ "Walk back up", "You can find out what you are without a table.", 6, "outskirts_encounter", "reforge_refused" } }),
}
local function rank(G, k) local R = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Transcendent = 5, Celestial = 6, Legendary = 7, Mythic = 8, Divine = 9 }; return R[G and G[k] and G[k].rarity or ""] or 0 end
-- { host chapter (or nil = whoever already leads to `before`), target, title, line, karma, flag, gate, before }
M.LINKS = {
	{ "ironveil_arrive", "merchant_road", "Leave with the merchant caravan", "The trade road teaches faster than any sect.", 2, "took_merchant_road" },
	{ "outskirts_wander", "ruins_scholar_path", "Follow the broken paving into the ruins", "Someone has been sweeping these streets.", 3, "found_ruins" },
	{ "temple_arrive", "peak_ascetic_path", "Climb past the temple to the summit", "There is a man up there. Nobody brings him food.", 4, "climbed_peak" },
	{ "ravine_arrive", "demon_market_path", "Follow the smell of burned Qi", "Below the ravine, people are selling things.", -5, "found_demon_market" },
	{ "outskirts_encounter", "cursed_village_path", "Take the road no birds sing on", "The village ahead looks perfectly normal.", 2, "took_silent_road" },
	{ "outskirts_hunter", "sect_war_path", "Walk toward the sound of fighting", "Two sects, one valley, no one winning.", -2, "entered_sect_war" },
	{ "caravan_life", "falling_city_path", "Break off toward the city in the sky", "It is lower than it was yesterday.", 5, "saw_falling_city" },
	{ nil, "clan_divine_call", "Answer what is calling your family name", "The void itself has recognised your clan.", 6, "answered_clan_call", function(G) return rank(G, "clan") >= 9 end, "council_assembly" },
	{ nil, "clan_mythic_dragon", "Lay your hands on the palace wall", "Your clan's blood remembers this stone.", 2, "touched_palace_wall", function(G) return rank(G, "clan") == 8 end, "council_assembly" },
	{ nil, "clan_legendary_sword", "Draw your clan's form, here, now", "The palace is waiting to be shown.", 2, "drew_clan_form", function(G) return rank(G, "clan") == 7 end, "council_assembly" },
	{ nil, "clan_transcendent_echo", "Listen for the ancestors", "Your bloodline is louder in here.", 4, "heard_ancestors", function(G) return rank(G, "bloodline") >= 5 or rank(G, "clan") == 5 or rank(G, "clan") == 6 end, "council_assembly" },
	{ nil, "mortal_world_ripple", "Feel outward, past the mountain", "The mortal world is noticing.", 4, "felt_the_ripple", nil, "seventh_cultivator" },
	{ nil, "realm_gate_abyss_commune", "Speak to the Abyss directly", "You are strong enough now to have its attention.", 0, "spoke_to_abyss", function(G) return require(script.Parent:WaitForChild("XianCore")).storyRealm(G) >= 6 end, "realm_gate_abyss_commune_3" },
	{ nil, "warden_last_secret", "Ask the Warden what is left", "There is one thing. There always was.", 5, "asked_last_secret", nil, "warden_last_secret_3" },
}
-- v16 (2026-12-14): point choices at the new branches in XianStory134. { host step, choice flag, new target, new desc }
M.REWIRE = {
	{ "a20_exit", "a20_withdrew", "pm_rest_a20" }, { "a25_exit", "a25_rest_before_road", "pm_rest_a25" },
	{ "a27_exit", "a27_to_ongoing", "pm_rest_a27" }, { "a28_exit", "a28_rest_first", "pm_rest_a28" },
	{ "a30_exit", "a30_exit_rest", "pm_rest_a30" }, { "a31_exit", "a31_rest_first", "pm_rest_a31" },
	{ "a32_exit", "a32_exit_rest", "pm_rest_a32" },
	{ "world_aftermath_2", "aft2_eastern_range", "pm_east_range" }, { "world_crisis_1", "crisis_talked_abyss", "pm_abyss_voice" },
	{ "council_assembly", "assembly_find_nosect", "pm_nosect_trail" }, { "seven_gaps_identified", "gap_abyss_source", "pm_gap_abyss_source" },
	{ "new_threat_emerges", "nte_visited_village", "pm_dream_village" }, { "new_threat_emerges", "nte_examined_camps", "pm_abandoned_camp" },
	{ "second_archive_begins", "south_continued", "a16_entry" },
}
local REST_DESC = "Make camp and cultivate a while, then go on to the next act."
function M.rewire(STEPS)
	local n = 0
	for _, r in ipairs(M.REWIRE) do
		local H, T = STEPS[r[1]], STEPS[r[3]]
		if H and T then
			for _, c in ipairs(H.choices or {}) do
				if c.flag == r[2] and c.leadsTo ~= r[3] then
					c.leadsTo = r[3]; n += 1
					if T.nextAct then
						c.desc = REST_DESC
						-- the rest camp's onward choices set the same flags as the act's own onward choice
						local main; for _, m in ipairs(H.choices) do if m.leadsTo == T.nextAct then main = m end end
						if main then for _, id in ipairs({ r[3], r[3] .. "_scene" }) do for _, x in ipairs((STEPS[id] or {}).choices or {}) do if x.leadsTo == T.nextAct then x.flag, x.lockFlag = main.flag, main.lockFlag end end end end
					end
				end
			end
		end
	end
	return n
end

function M.install(STEPS)
	for _, s in ipairs(M.NEW) do if not STEPS[s.id] then STEPS[s.id] = s end end
	pcall(M.rewire, STEPS)
	-- hosts are found once, in a fixed order, so every player's map is the same
	local ids = {}; for id in pairs(STEPS) do table.insert(ids, id) end; table.sort(ids)
	local used = {}
	local function host(before, target)
		local best, bn
		for _, id in ipairs(ids) do
			local s = STEPS[id]
			if id ~= target and not s.arcTitle and s.choices then
				for _, c in ipairs(s.choices) do if c.leadsTo == before then local n = #s.choices + (used[id] or 0) * 3; if not bn or n < bn then best, bn = id, n end break end end
			end
		end
		return best
	end
	local n = 0
	for _, l in ipairs(M.LINKS) do
		local h = l[1] or host(l[8], l[2])
		local H = h and STEPS[h]
		if H and STEPS[l[2]] then
			H.choices = H.choices or {}
			local has = false; for _, c in ipairs(H.choices) do if c.leadsTo == l[2] then has = true end end
			if not has then table.insert(H.choices, { title = l[3], desc = l[4], karma = l[5], leadsTo = l[2], flag = l[6], gate = l[7] }); used[h] = (used[h] or 0) + 1; n += 1 end
		end
	end
	return n
end
return M
