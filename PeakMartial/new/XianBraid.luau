-- XianBraid (v27, Phase B2): no more fans. A chapter whose choices all lead to one place is split by the kind of choice:
-- good, neutral and dark choices each open a road of their own, two chapters long, that cross each other before they meet again.
-- Installed by XianFate.install, before the web detours.
local B = {}
local okPR, PR = pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("XianProse", 5)) end); if not okPR or type(PR) ~= "table" then PR = {} end          -- v28 part 14: novel-length telling

local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 2147483647 end; return h end
-- part 36: "Tomorrow, After: X" read badly, so the After: prefix is dropped
-- part 61: the road used to lead "to" the title of a chapter ("Gods Remember is not far now")
local NEXT = { "whatever comes next", "the next part of it", "the rest of it" }
local function fill(t, from, to) to = NEXT[hash(tostring(from) .. tostring(to)) % #NEXT + 1]; from = (tostring(from):gsub("^After:%s*", "")); do local cap = to:sub(1, 1):upper() .. to:sub(2); t = t:gsub("^{to}", cap):gsub("\n{to}", "\n" .. cap):gsub("([%.!?] ){to}", "%1" .. cap) end return (t:gsub("{from}", (from:gsub("%%", "%%%%"))):gsub("{to}", (to:gsub("%%", "%%%%")))) end

-- stage 1: what the choice leads to at once. Each scene's three choices point at the second stage of a road: g, m or d.
B.S1 = {
	g = {
		{ "Someone Remembers", "You did not think anyone was watching. Someone was: a woman with a basket of river stones, who says nothing for a long time and then, very quietly, thanks you.\n\nShe asks where you are going. When you tell her, she frowns and says there is a better way, if you don't mind wet feet.", {
			{ "Take her way", "Wet feet it is.", 3, "g" }, { "Thank her and keep your own road", "Kindly meant. You know where you're going.", 0, "m" }, { "Ask what the stones are for, and keep one", "She hesitates, then lets you.", -3, "d" } } },
		{ "A Debt in Your Favour", "News travels faster than you do. By the time you reach the next village, someone has already decided you are the sort of person who helps.\n\nAn old man is waiting at the gate with a cart that will not move and a grandson who will not stop crying.", {
			{ "Push the cart", "It moves, eventually. So does the boy.", 4, "g" }, { "Point him to the smith", "Help of a kind.", 0, "m" }, { "Name a price first", "He pays it. He does not look at you again.", -4, "d" } } },
		{ "The Lamp Left Burning", "That night you find an empty shrine with a lamp still burning, as if someone had set it out for you. A bowl of rice. A blanket folded on the step.\n\nThere is a little Qi in the air here, clean and old.", {
			{ "Leave something of your own", "A stone, a coin, a breath of Qi.", 3, "g" }, { "Rest and move on at dawn", "Good sleep. No questions.", 0, "m" }, { "Take the offering bowl too", "It is a nice bowl.", -5, "d" } } },
		{ "A Sect Disciple Takes Note", "A young disciple in grey has been walking behind you for a li. When you stop, she stops. When you turn, she bows.\n\n'My elder said to watch for people like you,' she says. 'She did not say what to do once I found one.'", {
			{ "Walk with her", "Company on the road.", 3, "g" }, { "Tell her to report back", "Let the elder come herself.", 0, "m" }, { "Lose her in the market", "Being watched is a leash.", -2, "d" } } },
		{ "Rain on Good Intentions", "The rain comes down hard, and under the bridge you find three children and a dog who were there first.\n\nThey look at you the way people look at weather.", {
			{ "Share your food", "There is not much. It goes further than you thought.", 4, "g" }, { "Wait out the rain beside them", "Nobody speaks. The dog sleeps on your foot.", 0, "m" }, { "Take the dry corner", "You were bigger. That is how it works.", -4, "d" } } },
		{ "A Healer's Question", "A travelling healer catches your sleeve. 'You've been near something,' she says, sniffing. 'Kindness leaves a smell. So does the other thing.'\n\nShe offers to read your meridians for a story instead of a coin.", {
			{ "Tell her the truth", "She listens to all of it.", 3, "g" }, { "Tell her a good story", "She knows. She laughs anyway.", 0, "m" }, { "Tell her nothing and take the reading", "She reads you, and her face goes still.", -3, "d" } } },
		{ "Gratitude Is Heavy", "The family you helped will not let you leave. Tea. Then dinner. Then a daughter is mentioned, and a dowry, and a field with good drainage.\n\nIt takes real effort to get out of a house where everyone loves you.", {
			{ "Stay one more night", "One more. It becomes three.", 3, "g" }, { "Leave gently, before breakfast", "A note on the table.", 0, "m" }, { "Leave with their silver", "They will say you were sent by heaven. They will be wrong.", -6, "d" } } },
		{ "The Little Miracle", "Where you passed, the wilted plants by the road have straightened. Nobody saw you do it. You are not sure you did.\n\nA farmer kneels in the mud and will not get up.", {
			{ "Help him up and say nothing", "Some things are not yours to explain.", 3, "g" }, { "Tell him it was the weather", "He does not believe you.", 0, "m" }, { "Let him worship. Take his rice.", "It is a lot of rice.", -4, "d" } } },
	},
	m = {
		{ "The Long Way Round", "You keep your own counsel and your own pace. The road narrows into a goat track along a cliff, and the view opens out across three valleys.\n\nFrom here you can see the smoke of two villages and the glint of something metal in the third.", {
			{ "Go down toward the smoke", "People. Food. Trouble.", 2, "g" }, { "Keep to the high track", "Wind, quiet, distance.", 0, "m" }, { "Go and see what's glinting", "It might be treasure. It might be a sword.", -2, "d" } } },
		{ "A Merchant's Ledger", "A merchant falls into step beside you, all smiles and opinions. He has a ledger of debts owed across the province and wants to know if you would like to buy one.\n\n'Cheap,' he says. 'The man is dead. His son isn't.'", {
			{ "Warn the son", "He'll want to know.", 3, "g" }, { "Decline and walk faster", "Not your business.", 0, "m" }, { "Buy it", "Somebody will.", -4, "d" } } },
		{ "Weather Turns", "The sky goes the colour of old bruises. You find shelter in a ruined watchtower with a fire already laid and nobody beside it.\n\nOn the wall, scratched in a hurry: DON'T SLEEP.", {
			{ "Keep watch all night", "Nothing comes. You are sure of it.", 1, "g" }, { "Sleep anyway", "You are very tired.", 0, "m" }, { "Wait for whoever laid the fire", "In the dark, with your hand on a stone.", -2, "d" } } },
		{ "Two Roads at a Stone", "A waystone splits the road. One arm says a town name you know; the other has been chiselled off, carefully, by someone with time.\n\nGrass grows taller on the unnamed road.", {
			{ "The known town", "Safe, dull, sensible.", 1, "g" }, { "Sit and cultivate here a while", "Roads keep.", 0, "m" }, { "The road with no name", "Someone did not want it found.", -2, "d" } } },
		{ "A Quiet Hour", "For once nothing happens. A stream. A rock warm from the sun. Dragonflies.\n\nThe Qi here moves slowly, like the water, and you could stay a long time.", {
			{ "Pray for the people you left behind", "Whoever is listening.", 2, "g" }, { "Breathe. Just breathe.", "It is the most cultivation you've done in weeks.", 0, "m" }, { "Plan what you'll take next", "Rest is for later.", -2, "d" } } },
		{ "Rumours in a Tea House", "The tea house is loud with rumour: a sect is recruiting, a lord is dying, a beast took three goats and a tax collector.\n\nNobody agrees on anything except that the tax collector had it coming.", {
			{ "Ask after the beast's victims", "Somebody lost those goats.", 2, "g" }, { "Listen and pay for your tea", "Rumours are free. Tea isn't.", 0, "m" }, { "Ask who the dying lord's heir is", "Opportunity has a name.", -3, "d" } } },
		{ "The Wrong Turn", "It becomes clear around noon that you have gone wrong. The road does not go where it went yesterday. There is a cottage where there should not be one.\n\nIts door is open. There is soup on the fire.", {
			{ "Call out, then wait", "Manners cost nothing.", 2, "g" }, { "Go back the way you came", "Not your soup.", 0, "m" }, { "Eat the soup", "It's very good soup.", -2, "d" } } },
		{ "A Stranger at the Fire", "A stranger shares your fire, and you share nothing but the fire. Near midnight he says, without looking up, 'You're the one, aren't you. From the story.'\n\nThen he goes to sleep, and in the morning he is gone.", {
			{ "Leave him half your food anyway", "In case he comes back.", 2, "g" }, { "Shrug it off", "Strangers say things.", 0, "m" }, { "Follow his tracks", "He knew something.", -2, "d" } } },
	},
	d = {
		{ "Word Gets Around", "What you did is already being told in the next town, and better than it happened. In this version you are taller. In this version you smiled.\n\nPeople cross the street when you come down it. A few of them cross toward you.", {
			{ "Find the one you hurt and make it right", "Too late is not the same as never.", 5, "g" }, { "Keep your head down", "Let it blow over.", 0, "m" }, { "Hear what the ones crossing toward you want", "They have work for someone like you.", -4, "d" } } },
		{ "Something Follows", "You are followed. Not by a person, you think: by the shape of what you did. It is at the edge of the firelight. It is in the gap between trees.\n\nOn the third night, it speaks in your own voice.", {
			{ "Answer it honestly", "It goes quiet.", 4, "g" }, { "Cultivate until dawn and ignore it", "Qi steadies the mind.", 0, "m" }, { "Tell it to come closer", "It does.", -4, "d" } } },
		{ "The Offer in the Alley", "A man in a fine coat with dirty hands catches up with you in an alley. 'I heard,' he says. 'I admire efficiency.'\n\nHe has a name he wants removed from the world. He has a great deal of silver.", {
			{ "Warn the name", "You have done enough of this.", 5, "g" }, { "Refuse and leave", "Not today.", 0, "m" }, { "Take the silver", "It's only a name.", -8, "d" } } },
		{ "Your Hands Are Steady", "You notice, washing in a stream, that your hands do not shake. They used to. You are not sure when they stopped.\n\nYour reflection looks rested. That is the worst part.", {
			{ "Sit with it until it hurts", "It hurts. Good.", 4, "g" }, { "Wash and go", "Hands are hands.", 0, "m" }, { "Smile back at it", "It smiles first.", -3, "d" } } },
		{ "A Patrol Asks Questions", "A sect patrol stops you at a bridge. Five of them, young, keen, with a drawing that looks a little like you if the artist had been angry.\n\n'Have you seen this person?' the eldest asks.", {
			{ "Tell them the truth", "And see what they do with it.", 6, "g" }, { "Say no and walk on", "Calmly. Very calmly.", 0, "m" }, { "Make sure they don't report back", "Five is not many.", -10, "d" } } },
		{ "The Ledger of Small Things", "In an inn's back room an old woman keeps a ledger of what people have done on this road. Yours is a new page. She has written it already.\n\n'It isn't judgement,' she says. 'It's just bookkeeping.'", {
			{ "Ask what it would cost to balance it", "She tells you.", 4, "g" }, { "Leave her to her books", "Everyone needs a hobby.", 0, "m" }, { "Burn the ledger", "Paper burns.", -5, "d" } } },
		{ "Crows", "The crows have started following you. Not many. Three, then seven. They wait on fences and gables, polite as clerks.\n\nA child points at them and her mother pulls her inside.", {
			{ "Feed them, and send them away", "They go, a little offended.", 3, "g" }, { "Ignore them", "They're only birds.", 0, "m" }, { "Let them stay", "Good company, crows.", -3, "d" } } },
		{ "Spoils", "What you took is heavier than it looked. Every inn wants to know where you got it, every guard wants to see it, every thief already knows.\n\nYou have not slept properly in two days.", {
			{ "Give it back, or give it away", "Lighter at once.", 6, "g" }, { "Hide it and travel light", "Under a shrine. Under a stone.", 0, "m" }, { "Spend it loudly", "Let them come.", -4, "d" } } },
	},
}

-- stage 2: how it settles. Two ways on to where the road was going, and on some roads a third way off it.
B.S2 = {
	g = {
		{ "What Kindness Bought", "It was not much, what you did. But the road is easier now, in small ways: a ferryman who waives the fee, a dog that walks with you to the boundary stone and then sits down as if it has done its job.\n\nAhead lies {to}." },
		{ "A Lighter Heart", "Your Qi moves cleaner than it did. Some cultivators would call that superstition. Your meridians do not care what they call it.\n\nThe road goes on to {to}." },
		{ "Thanks You Did Not Ask For", "A parcel catches up with you at a crossroads: dried fruit, a pair of good sandals, and a note in three different hands that says only FOR THE ROAD. You don't know any of the writing.\n\n{to} is not far now." },
		{ "Good Company", "For a stretch of road you are not alone, and it is a good stretch. When your companion turns off, they press your hand and say, 'Come back this way.'\n\nYou walk on toward {to}." },
	},
	m = {
		{ "The Road Goes On", "Nothing much changes, and that is its own kind of mercy. The world keeps its distance. You keep yours.\n\nThe road leads on to {to}." },
		{ "Middle Ground", "You did neither great good nor great harm, and the world seems to have taken note of exactly that: no more, no less. A fair wind, an average meal.\n\n{to} is ahead." },
		{ "A Day Like Others", "A day of walking, cultivating and walking. In the evening you count your breaths and get to a thousand before you lose track.\n\nTomorrow, {to}." },
		{ "Unremarkable", "No one will tell stories about this part of your life. You find you don't mind.\n\nOn to {to}." },
	},
	d = {
		{ "The Taste of It", "It sits on your tongue for days afterwards, whatever you did. Iron. Ash. And under it, worst of all, something like satisfaction.\n\nThe road runs on to {to}." },
		{ "Doors Close", "People are polite, very polite, and every door you knock on has just been locked for the night. You sleep in barns. You sleep under hedges.\n\n{to} is ahead, and they will have heard of you there too." },
		{ "Your Shadow Is Longer", "Your shadow falls a little long, even at noon. You tell yourself it's the hills.\n\nYou walk on toward {to}." },
		{ "Power, and Its Price", "Your Qi is sharper. Your sleep is worse. It's a trade every cultivator makes sooner or later, and you made it early.\n\n{to} waits." },
	},
}
B.END = {
	g = { { "Go on with a full heart", "The good road.", 2 }, { "Go on, and keep an eye out for others", "Somebody else might need a hand.", 3 } },
	m = { { "Go on", "One foot, then the other.", 0 }, { "Go on, and keep your counsel", "You have learned a little.", 0 } },
	d = { { "Go on, harder than before", "The world made you this way. Didn't it?", -2 }, { "Go on, and don't look back", "Back is where the bodies are.", -1 } },
}
B.OFF = { "Leave the road for a while", "Follow a side road instead", "Turn aside before you get there" }

local function skip(st, id)
	if type(st) ~= "table" or type(st.choices) ~= "table" or #st.choices < 2 then return true end
	if st.location == "void" or st.location == "real_world" then return true end
	if st.ending or st.badEnding or st.route or st.router or st.crossroads or st.braid or st.fate then return true end
	if id:match("_b[gmd][12]$") or id:match("^cxw_blood") then return true end          -- part 61: nobody asks you to dinner after the waystone
	if rawget(st, "deep") then return true end          -- v28 part 30: sagas are written by hand, never braided
	for _, c in ipairs(st.choices) do
		if type(c) ~= "table" or c.ret or c.reopen or c.setPath or c.npc or c.leadsTo == "__return" then return true end
	end
	return false
end

function B.install(STEPS)
	local roads = {}
	for id, st in pairs(STEPS) do if type(st) == "table" and st.side and (id:match("^sd_%a+$") or id:match("^sd_%a+_1$")) then table.insert(roads, id) end end
	table.sort(roads)
	local fans = {}
	for id, st in pairs(STEPS) do
		if not skip(st, id) then
			local d, k = {}, 0
			for _, c in ipairs(st.choices) do if c.leadsTo and not d[c.leadsTo] then d[c.leadsTo] = true; k += 1 end end
			if k == 1 then table.insert(fans, id) end
		end
	end
	table.sort(fans)
	local made = 0
	for _, id in ipairs(fans) do
		local st = STEPS[id]
		local N = st.choices[1].leadsTo
		local NS = STEPS[N]
		if NS then
			local toTitle = tostring(NS.branchName or NS.title or N)
			local fromTitle = tostring(st.title or id)
			local groups = { g = {}, m = {}, d = {} }
			for _, c in ipairs(st.choices) do
				local k = tonumber(c.karma) or 0
				table.insert(groups[k > 0 and "g" or k < 0 and "d" or "m"], c)
			end
			local n = 0; for _, t in pairs(groups) do if #t > 0 then n += 1 end end
			if n < 2 then          -- every choice the same kind: share them out in thirds
				local all = st.choices; groups = { g = {}, m = {}, d = {} }
				local order = { "g", "m", "d" }
				for i, c in ipairs(all) do table.insert(groups[order[(i - 1) % 3 + 1]], c) end
			end
			local have = {}
			for _, t in ipairs({ "g", "m", "d" }) do if #groups[t] > 0 then have[t] = true end end
			local h = hash(id)
			for _, t in ipairs({ "g", "m", "d" }) do
				if have[t] then
					local id1, id2 = id .. "_b" .. t .. "1", id .. "_b" .. t .. "2"
					local s1 = B.S1[t][(h + #t) % #B.S1[t] + 1]
					local s2 = B.S2[t][(h * 7 + #id) % #B.S2[t] + 1]
					local ch1 = {}
					for _, c in ipairs(s1[3]) do
						local to = have[c[4]] and (id .. "_b" .. c[4] .. "2") or id2
						table.insert(ch1, { title = c[1], desc = c[2], karma = c[3], leadsTo = to })
					end
					local ch2 = {}
					for _, e in ipairs(B.END[t]) do table.insert(ch2, { title = e[1], desc = e[2], karma = e[3], leadsTo = N }) end
					if #roads > 0 then
						table.insert(ch2, { title = B.OFF[h % #B.OFF + 1], desc = "A detour. Your own road can wait.", karma = 0, leadsTo = roads[(h + #t) % #roads + 1], ret = N, side = true, recap = "You left the road for a while." })
					end
					local base = { arcTitle = st.arcTitle, location = st.location, loops = {}, noLoops = true, noInstants = true, bespoke = true, detour = true, braid = true }
					local a = table.clone(base); a.id = id1; a.title = s1[1]; a.branchName = s1[1]; a.logTitle = s1[1]
					a.desc = "Where your choice at " .. fromTitle .. " led."; a.logText = fill((PR.S and PR.S[s1[1]]) or s1[2], fromTitle, toTitle); a.choices = ch1
					local b = table.clone(base); b.id = id2; b.title = s2[1]; b.branchName = s2[1]; b.logTitle = s2[1]
					b.desc = "On toward " .. toTitle .. "."; b.logText = fill((PR.S and PR.S[s2[1]]) or s2[2], fromTitle, toTitle); b.choices = ch2
					a.nextOn = id2; b.nextOn = N          -- part 61: where to go when you've read this one somewhere else
					STEPS[id1] = a; STEPS[id2] = b
					for _, c in ipairs(groups[t]) do c.leadsTo = id1 end
					made += 1
				end
			end
		end
	end
	return #fans, made
end
function B.step(G, id, STEPS)
	local st = STEPS[id]; if not (st and st.braid) then return id end
	G.flags = G.flags or {}; local seen = type(G.flags.brT) == "table" and G.flags.brT or {}; G.flags.brT = seen
	local okE, E = pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("XianExpand")) end)
	for _ = 1, 4 do
		if not (st and st.braid) then return id end
		local o = seen[st.title]
		local fits = not okE or not E.travels or (E.isOpen(st.location) and E.travels(STEPS, st))          -- part 69: nobody meets a woman by a ford in the middle of a talk indoors
		if fits and (not o or o == id) then seen[st.title] = id; return id end
		id = st.nextOn; st = STEPS[id]
	end
	return id
end
return B
