-- XianStory135 (v28 part 68): twelve small visits in Acts 20 to 33, each opened from its act's hub and leading back to it.
-- The full texts and the lines for each choice are in XianBeats32. The hub choices are in XianStory120, 121, 123, 125, 126, 128, 129, 131, 132 and 133.
-- Loaded by name (XianStory%d+). Source of truth: LOTM-Game repo, PeakMartial/new/XianStory135.luau
local S = {}
local function visit(id, act, loc, title, desc, choices)
	local s = { id = id, act = act, seq = 9, lane = 5, title = title, branchName = title, branchDesc = desc, desc = desc, logTitle = title, logText = desc, location = loc, choices = {},
		onlyWritten = true, bespoke = true, tenDone = true, noInstants = true, noLoops = true, loops = {} }          -- a short scene with somebody: no shops, no passers-by
	for _, c in ipairs(choices) do table.insert(s.choices, { title = c[1], desc = c[2], karma = c[3], flag = c[4], leadsTo = "a" .. act .. "_hub", recap = c[2] }) end
	S[id] = s
end

visit("a20_nin", 20, "reliquary_terraces", "Lamp-oil", "Nin has been sent for the oil, and you may carry the can.", {
	{ "\"I think you could tell your mum.\"", "She'd want to know.", 6, "a20_nin_mum" },
	{ "\"What was the boat?\"", "The one that she went out to see.", 2, "a20_nin_boat" },
	{ "Carry the can, and don't say anything", "She hasn't asked you to.", 3, "a20_nin_quiet" },
})
visit("a21_kettle", 21, "archive_outer_seals", "A Man With a Kettle", "There's somebody at the stream, on the other side.", {
	{ "Go first", "Somebody has got to turn their back.", 4, "a21_kettle_first" },
	{ "Throw him a bun", "You've got one in your pocket.", 6, "a21_kettle_bun" },
	{ "\"Do you want to be here?\"", "He might say.", 1, "a21_kettle_ask" },
})
visit("a23_flame", 23, "court_of_brass_meridians", "One Lamp", "The man with his palms up would like you to ask him something.", {
	{ "Ask him to light it", "It's what he wants.", 3, "a23_flame_ask" },
	{ "\"Would you like to?\"", "He can only say yes. Ask it anyway.", 6, "a23_flame_like" },
	{ "Light it for him yourself", "You won't give him an order, even a kind one.", 4, "a23_flame_self" },
})
visit("a25_cup", 25, "vigil_of_stilled_hours", "The Cup", "It's been about to land for four hundred years.", {
	{ "Put your folded coat underneath", "It'll have something to land on.", 5, "a25_cup_coat" },
	{ "Turn her round, very gently, to face him", "He's over by the third pillar.", 6, "a25_cup_her" },
	{ "Leave it as it is", "It isn't your cup.", 0, "a25_cup_leave" },
})
visit("a26_chair", 26, "monastery_of_nine_names", "Grandmother's Chair", "Suli's in the kitchen with a saw.", {
	{ "Mend it, so that it tips the way it used to", "Somebody took a lot of trouble over that.", 5, "a26_chair_wedge" },
	{ "\"And what can you hear?\"", "She's gone rather quiet.", 2, "a26_chair_heard" },
	{ "Find her a chair of her own", "She might like to sit up straight.", 4, "a26_chair_new" },
})
visit("a28_hobb", 28, "unfixed_expedition_camp", "Washing Up", "There are ninety bowls, and a spare cloth.", {
	{ "Put the last bowl down behind you", "You don't say who it's for.", 5, "a28_hobb_bowl" },
	{ "Ask him to draw you something that stays put", "You've got a pencil.", 3, "a28_hobb_draw" },
	{ "Sing something", "It likes a noise.", 4, "a28_hobb_sing" },
})
visit("a29_tuesday", 29, "hall_of_unspent_futures", "An Ordinary Tuesday", "It's the dimmest lamp in the whole place, and it's yours.", {
	{ "Water the plant", "It could do with some.", 4, "a29_tuesday_plant" },
	{ "Look at the back of the card", "It might say who.", 0, "a29_tuesday_card" },
	{ "Pull the door to, and leave them in peace", "They've got a cold.", 5, "a29_tuesday_door" },
})
visit("a31_corrin", 31, "convergent_war_camp", "A Cut Branch", "Corrin Ash has walked into your camp by himself.", {
	{ "Take him over to Dawei", "They used to sit up all night, the three of them.", 8, "a31_corrin_dawei" },
	{ "\"Can your people dig a drain?\"", "He asked for something to do.", 3, "a31_corrin_dig" },
	{ "Ask the boy with the rake what he thinks", "It was his mum's kitchen.", 6, "a31_corrin_boy" },
})
visit("a31_sable", 31, "convergent_war_camp", "The Hat-box", "Queen Sable can't sleep, and she's doing a sum.", {
	{ "\"I don't. I just look as though I do.\"", "It's the truth.", 4, "a31_sable_dont" },
	{ "\"Put Perrin down. Write his name.\"", "It might be a better sum.", 6, "a31_sable_perrin" },
	{ "Ask her what happened to the goat", "The one with the leg.", 4, "a31_sable_goat" },
})
visit("a32_eleven", 32, "last_reliquary", "Eleven Cups", "The keeper is drying them again. There's another cloth.", {
	{ "Learn all eleven", "Somebody ought to have them.", 6, "a32_eleven_say" },
	{ "Dry the brown one", "It's holding it out to you.", 4, "a32_eleven_brown" },
	{ "Call Shan over, with his book", "He'll know where to put them.", 5, "a32_eleven_shan" },
})
visit("a33_nin", 33, "lanqiao_rebuilt_threshold", "The Green Stone", "You were only minding it.", {
	{ "Give her back the stone", "It was never a present.", 5, "a33_nin_stone" },
	{ "\"You could stop here for a bit.\"", "She's looking at Shan's handwriting.", 4, "a33_nin_stay" },
	{ "Go down to the pier with her, and wave", "In case.", 6, "a33_nin_wave" },
})
visit("a33_table", 33, "lanqiao_rebuilt_threshold", "Supper", "Riv has found a door, and they've made a table of it.", {
	{ "\"I am,\" you say, and take the last dumpling", "Nobody else was going to be honest about it.", 1, "a33_table_last" },
	{ "Say nothing, and look at them all", "You'd like to have it by heart.", 5, "a33_table_look" },
	{ "Get up and do the washing-up", "It'll stay done until breakfast.", 6, "a33_table_wash" },
})

return { STEPS = S }
