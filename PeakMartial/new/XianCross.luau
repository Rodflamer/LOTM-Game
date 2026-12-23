-- XianCross v1 (v19): CROSSROADS. Four chapters where one extreme choice bends the whole road.
-- A crossroads takes over the chapter it guards the first time you walk into it (once per life). It is played on the
-- cinema screen (XianCinema) against a countdown. Each extreme choice opens a FATE ROAD of its own: two chapters that
-- skip a large part of the main story and rejoin it much later, plus a permanent fate_ flag that later chapters echo.
-- Letting the timer run out is a choice too: you freeze, and the road goes on as written.
local Cx = {}
Cx.SECONDS = 10
local NL2 = string.char(10, 10)
local AT, LIST = {}, {}

-- ───────────────────────────── the four crossroads
-- road = the fate chapters, in order; the last one's choices lead to `rejoin`. echo = a line a later chapter remembers.
LIST = {
	{
		id = "cx_winds", title = "The Knife at the Three Winds", location = "shattered_waystone",
		at = { "crossroads_meeting", "crossroads_meeting_good", "crossroads_meeting_evil" }, from = { "crossroads", "crossroads_morning_decision" },
		text = "Night at the shattered waystone. Three strangers sit around your fire: a sect heir in good silk, a monk who has not opened his eyes since sunset, a hunter who sleeps with one hand on her bow. All four of you felt the same pull towards the Sealed Throne." .. NL2 .. "Then the waystone cracks, and for one heartbeat every one of you sees the same thing: a single figure walking through the Throne's gate. Only one."
			.. NL2 .. "Nobody speaks. The heir's hand is already on her sword. So is yours.",
		freeze = { title = "Freeze", desc = "Leave your hand where it is, and hope that they all do the same.", recap = "Nobody moves. After a while the girl picks her cup up again, and it rattles. In the morning you find that all four of you have agreed, without anyone saying a word, that it never happened." },
		choices = {
			{ key = "blood", title = "Strike first. Cut all three down before they stand.", karma = -40, tag = "ruthless", flag = "fate_winds_blood", skips = "the road to the Throne (5 chapters)",
				desc = "They live, barely. They will reach the Throne after you, and they will never stop hating you.", recap = "You were first. You'd often wondered if you would be.",
				echo = { line = "Someone here has heard of the Three Winds. They look at your hands before they look at your face.", title = "Answer for the waystone", text = "You do not apologise. You simply let them see you could do it again." },
				road = {
					{ id = "cxw_blood1", title = "Blood on the Waystone", text = "It is over in four breaths. The heir's sword lies in two pieces. The monk sits where he fell, his eyes still shut, one hand flat to his chest. The hunter is gone into the dark, dragging one leg." .. NL2 .. "You could finish it. The waystone hums, satisfied either way.",
						choices = { { title = "Take the heir's sect token and go", desc = "Proof that you won. Also proof of what you did.", karma = -5, flag = "winds_took_token" }, { title = "Bind the monk's wound before you leave", desc = "You cut him. You can at least stop him dying of it.", karma = 6 } } },
					{ id = "cxw_blood2", title = "The Road of One", location = "sealed_throne_road", text = "Word walks faster than you do. By the second village the story has grown: a demon at the Three Winds, a killer bound for the Throne. Doors shut. Children are called inside." .. NL2 .. "Nobody slows you down. Nobody helps you either. When the Throne's gate finally rises out of the mist, there is no one beside you to see it.",
						choices = { { title = "Walk through the gate", desc = "Whatever is waiting, it will meet you alone." } } },
				}, rejoin = "throne_gate" },
			{ key = "kin", title = "Cut your palm and swear them kin.", karma = 25, tag = "bond", flag = "fate_winds_kin", skips = "every argument about trust (2 chapters)",
				desc = "Blood for blood. If one of you reaches the Throne, all four do.", recap = "You take the knife out, and everybody watches it, and you cut your own hand with it and hold that out over the fire instead.",
				echo = { line = "A scar across your palm aches here. Somewhere, three others feel it too.", title = "Call on your sworn kin", text = "You press the scar. Far away, someone presses back." },
				road = {
					{ id = "cxw_kin1", title = "Four Cuts, One Blood", text = "The heir laughs first, then cuts her palm deeper than yours, to prove she can. The monk cuts his without looking. The hunter takes the longest, and when she finally gives you her hand it is shaking." .. NL2 .. "The waystone's vision does not change. One figure, one gate. But now it could be any of you, and that is a different kind of fear.",
						choices = { { title = "Share everything you know about the Throne", desc = "Kin keep no secrets.", karma = 4 }, { title = "Keep one thing back", desc = "Kin, yes. Fools, no.", karma = -2, flag = "kin_kept_secret" } } },
					{ id = "cxw_kin2", title = "Sworn Kin on the Road", location = "sealed_throne_road", text = "You travel as one body. The heir pays for the inns. The monk wakes first and keeps watch. The hunter feeds all four of you off land that would starve one." .. NL2 .. "By the time the Throne's mist rises, the four of you have stopped arguing about who will sit in it. That may be the most dangerous thing of all.",
						choices = { { title = "Go on to the Throne together", desc = "It's the girl who picks her bag up first." } } },
				}, rejoin = "throne_road_alliance" },
			{ key = "away", title = "Walk away from the Throne for ever.", karma = 0, tag = "truth", flag = "fate_winds_away", skips = "the whole Sealed Throne saga (about 15 chapters)",
				desc = "Let them fight over it. You were not born to kneel or to be knelt to.", recap = "You get up slowly, with both hands where they can see them. You say goodnight. It seems only polite. Then you walk down the other side of the hill, and nobody shoots you.",
				echo = { line = "People here talk about the Throne as if you were never part of it. In a way, you were not.", title = "Remember the year you walked away", text = "A year of quiet. It still steadies you." },
				road = {
					{ id = "cxw_away1", title = "The Road Not Taken", location = "river_village", text = "It takes a season to get to a river village that has never heard of the Throne. You mend nets. You learn the names of the ferryman's children. You cultivate at dawn, slowly, for nobody." .. NL2 .. "Seasons pass. Twice you dream of a gate in the mist and wake with your hand closed on nothing. You do not go.",
						choices = { { title = "Teach the village children to breathe", desc = "Small cultivation. Real all the same.", karma = 6 }, { title = "Keep to yourself", desc = "You came here to be nobody. Stay nobody.", karma = 0 } } },
					{ id = "cxw_away2", title = "A Letter in the Monk's Hand", location = "river_village", text = "The letter finds you a year later. The monk's handwriting is very small, as if he were ashamed of taking up the space." .. NL2 .. "They reached the Throne without you. They found a Warden, a fracture in the world, a seat that must be held. Someone sat in it for a while. It is failing now. The sky above the palace has started to bend." .. NL2 .. "At the bottom, one line: We are not asking you to have been there. We are asking you to come now.",
						choices = { { title = "Go to the palace", desc = "Arrive late, as an outsider, to a crisis everyone else saw coming." } } },
				}, rejoin = "world_crisis_1" },
		},
	},
	{
		id = "cx_throne", title = "The Empty Seat", location = "sealed_throne_interior",
		at = { "throne_deliberation" }, from = { "throne_revelation", "throne_repair_path", "throne_council_path" },
		text = "The Warden has said everything it has to say. The Throne stands empty in the middle of the hall, humming like a held breath, and the fractures in the floor are widening while you watch." .. NL2 .. "Nobody has decided anything. Then the sect heir moves. Not towards the door: towards the seat." .. NL2 .. "The Warden is too slow. Everyone is too slow, except possibly you.",
		freeze = { title = "Do nothing", desc = "Let someone else decide what happens in the next heartbeat.", recap = "You did not move. The Warden's hand closed on the heir's wrist a finger's width from the seat. 'Not like this,' it said, and the deliberation began." },
		choices = {
			{ key = "seized", title = "Seize the Throne yourself. Now.", karma = -30, tag = "dominion", flag = "fate_throne_seized", skips = "the deliberation and the year after it (about 8 chapters)",
				desc = "Beat her to it. The seat takes whoever sits first.", recap = "You threw the heir aside and sat in the Sealed Throne before anyone could stop you.",
				echo = { line = "This place still remembers the months you ruled from the Sealed Throne.", title = "Speak with the Throne's voice", text = "For a moment the old authority comes back into your words. People step aside without knowing why." },
				road = {
					{ id = "cxt_seized1", title = "The Seat Takes Your Name", text = "The Throne does not welcome you. It simply opens, the way a wound opens, and ten thousand years of weight pour into your spine." .. NL2 .. "When you can see again, the hall is on its knees. The heir, the monk, the hunter. Even the Warden has lowered its head, slowly, as if it has done this before and hoped never to again.",
						choices = { { title = "Order them to rise", desc = "You wanted the seat, not their knees.", karma = 6 }, { title = "Let them stay where they are", desc = "They should learn the shape of this.", karma = -8, flag = "throne_kept_kneeling" } } },
					{ id = "cxt_seized2", title = "A Kingdom Kneels", text = "For months the world bends round you. Sects send tribute. Rivers you have never seen change course because you frowned at a map. You hold the fractures shut by will alone." .. NL2 .. "Then, one morning, the will is not enough. A crack opens under the eastern range, and something on the other side pushes back.",
						choices = { { title = "Face the crisis from the Throne", desc = "You took the seat. Now hold it." } } },
				}, rejoin = "world_crisis_1" },
			{ key = "broken", title = "Shatter the Throne.", karma = 0, tag = "truth", flag = "fate_throne_broken", skips = "the deliberation, the paths and the crisis (about 12 chapters)",
				desc = "If nobody can be trusted with it, nobody gets it.", recap = "You struck the Sealed Throne with everything you had, and it broke.",
				echo = { line = "There is a crack here, thin as a hair, older than the town. It started the day you broke the Throne.", title = "Lay your hand on the crack", text = "It is warm. It knows you." },
				road = {
					{ id = "cxt_broken1", title = "The Sound of Ten Thousand Years Breaking", text = "It does not shatter like stone. It shatters like a promise, all at once and everywhere. The sound goes out of the hall and keeps going, across mountains, into every cultivator's dantian at the same moment." .. NL2 .. "The Warden stands in the dust and says nothing at all. Then it says: 'Well. Now we find out what it was holding down.'",
						choices = { { title = "Stay with the Warden", desc = "It has lost the one thing it guarded. Do not leave it alone with that.", karma = 6 }, { title = "Go and see what you have done", desc = "Out, into the world. Look at it.", karma = 0 } } },
					{ id = "cxt_broken2", title = "A World Without a Keystone", text = "Without the Throne, the world's threads go slack. Qi pools where it never pooled. Old seals soften. In the north, a mountain sighs and sinks a hand's width into the earth." .. NL2 .. "And from far below the palace, from the place the Throne was sitting on, someone starts to climb out.",
						choices = { { title = "Meet whoever is climbing out", desc = "You opened the door. Be standing at it." } } },
				}, rejoin = "unknown_cultivator" },
			{ key = "shield", title = "Throw yourself between her and the seat.", karma = 30, tag = "sacrifice", flag = "fate_throne_shield", skips = "the deliberation (4 chapters)",
				desc = "Take the Throne's backlash into your own body so nobody is chained to it.", recap = "You threw yourself between the heir and the seat and took the Throne's full backlash into your own body.",
				echo = { line = "Your old wound from the Throne aches here, the way it always does near people who need help.", title = "Let the old wound guide you", text = "It pulls towards whoever is suffering most. You follow it." },
				road = {
					{ id = "cxt_shield1", title = "The Wound That Holds the Seal", text = "The backlash meant for whoever sat goes into you instead. You feel it settle in your meridians like a second spine of ice." .. NL2 .. "When you wake, the Warden is kneeling beside you. 'You did not sit,' it says, 'and yet the seal is holding. Through you.' It sounds almost afraid. 'Nobody has ever done that. I do not know how long it will last.'",
						choices = { { title = "'Then it lasts as long as I do.'", desc = "Carry it.", karma = 6 }, { title = "'Find someone else. Soon.'", desc = "You bought time, not a life sentence.", karma = 0 } } },
					{ id = "cxt_shield2", title = "Half a Holder", text = "You are not on the Throne and not free of it either. You can walk ten miles from the palace before the cold in your spine starts to bite." .. NL2 .. "The others look at you differently now. The heir most of all. She has not thanked you. You suspect she never will. You suspect she will also never forget.",
						choices = { { title = "Go back out into the world", desc = "Ten miles at a time." } } },
				}, rejoin = "path_world_outside" },
		},
	},
	{
		id = "cx_formation", title = "The Ninth Hour", location = "sealed_throne_interior",
		at = { "final_karma_split" }, from = { "final_approach" },
		text = "Eight threads run through your hands, one from each cultivator in the circle. The formation only needs one more strand of will to close, and that strand is yours." .. NL2 .. "Below the palace, the Abyss pushes back so hard the floor tiles lift. Someone in the circle is bleeding from the nose. Someone else is praying." .. NL2 .. "Your thread can become anything. It has to become something now.",
		freeze = { title = "Hold your thread steady", desc = "Do not decide. Let the formation take what it needs.", recap = "You held on and did not choose. The formation chose for you, and the work went on." },
		choices = {
			{ key = "self", title = "Become the thread. Give it your whole life.", karma = 40, tag = "sacrifice", flag = "fate_formation_self", skips = "the formation's long aftermath (about 6 chapters)",
				desc = "Weave yourself into the seal. You will live, but never quite only in your body again.", recap = "You stopped holding your thread and became it. The formation closed around you like water.",
				echo = { line = "The formation's hum is louder here. Part of it is you.", title = "Listen to the weave", text = "For a heartbeat you hear the whole world breathing through you." },
				road = {
					{ id = "cxf_self1", title = "Woven In", text = "There is no pain. There is no you, either, for a while. There is the world from underneath: every river a pulse, every sect a knot, the Abyss a cold weight you are holding shut with something that used to be your heart." .. NL2 .. "Very far away, someone is calling your name. It takes you a long time to remember it is yours.",
						choices = { { title = "Follow the voice back", desc = "Come back into your body. Leave a piece of yourself in the weave.", karma = 4 } } },
					{ id = "cxf_self2", title = "The Ghost in the Weave", text = "You wake in your own body. It feels borrowed. Sometimes your shadow falls a moment after you move." .. NL2 .. "The others say the formation is the most stable thing they have ever seen. They do not say it is because you are inside it. They do not have to.",
						choices = { { title = "Go and see the world you are holding up", desc = "It is still yours to walk." } } },
				}, rejoin = "abyss_signal" },
			{ key = "open", title = "Open the seal. Let the Abyss through.", karma = -45, tag = "dominion", flag = "fate_abyss_open", skips = "the formation and everything it would have built (about 8 chapters)",
				desc = "It has been knocking for ten thousand years. Answer the door, and stand closest when it opens.", recap = "You turned your thread inside out and opened the seal. The Abyss came through, and it came through you first.",
				echo = { line = "There's a black lantern in a window here. Somebody never got round to taking it in.", title = "Call on what came through", text = "Something old answers. It is happy to help. That is the worst part." },
				road = {
					{ id = "cxf_open1", title = "Three Breaths", text = "The seal does not break. It unfolds, politely, like a door being held for a guest." .. NL2 .. "What comes through has no shape you can keep in your eyes. It passes through the eight cultivators in the circle without hurting them, which is somehow worse, and stops in front of you. It has been waiting a very long time to meet whoever would let it in.",
						choices = { { title = "Bow to it", desc = "Be its first servant, and therefore its favourite.", karma = -8 }, { title = "Make it bow to you", desc = "You opened the door. You set the terms.", karma = -4, flag = "abyss_made_bow" } } },
					{ id = "cxf_open2", title = "Black Lanterns", text = "Within a month, three sects have sworn themselves to the thing from the Abyss, and through it, to you. Cities you have never visited light black lanterns in your name." .. NL2 .. "The eight from the circle have scattered. One of them is already gathering an army. You know which one. You trained beside her.",
						choices = { { title = "Take what the open Abyss offers", desc = "There is so much of it." } } },
				}, rejoin = "evil_formation_power" },
			{ key = "stolen", title = "Rip the formation's power into yourself and run.", karma = -20, tag = "hunger", flag = "fate_formation_stolen", skips = "the formation's long aftermath (about 6 chapters)",
				desc = "Seven cultivators' strength, held in one pair of hands. Yours.", recap = "You pulled all seven threads into your own body and fled the palace with the power of the whole formation.",
				echo = { line = "You held six other people's lives once, for twenty days. Something here smells of somebody's grandmother's kitchen.", title = "Let the stolen threads burn", text = "You gave them all back. It still knows its way round you, like a dog that's been in the house once." },
				road = {
					{ id = "cxf_stolen1", title = "Six Voices, and Your Name", text = "The threads come into you like hooks. Eight lives of cultivation, eight sets of memories, eight people screaming at once from somewhere behind your eyes." .. NL2 .. "You are through the palace gate before anyone can stand. You are three valleys away before the screaming becomes words. The words are all the same word. It is your name.",
						choices = { { title = "Learn to bear it", desc = "Hold eight voices quiet by force.", karma = -4 }, { title = "Apologise to them, in your head", desc = "They cannot forgive you. Say it anyway.", karma = 4 } } },
					{ id = "cxf_stolen2", title = "The Barn", text = "The seal is half-open now, leaking, and every cultivator in the circle knows exactly who to blame. They come after you together, the way they once stood together." .. NL2 .. "You are stronger than any one of them. You are not sure you are stronger than what you did to them.",
						choices = { { title = "Find out who else wants what you stole", desc = "Power like this attracts buyers. And thieves." } } },
				}, rejoin = "evil_rival_cultivator" },
		},
	},
	{
		id = "cx_xian", title = "The Guide's Throat", location = "threshold_between",
		at = { "a30_reckoning" }, from = { "a30_hub" },
		text = "Xian stands in front of you with no guard up, for the first time since the White Room. Between you hangs the thread that summoned you into this world, thin as a hair, humming." .. NL2 .. "You understand three things at once. You could pull it and swallow everything Xian is. You could cut it and go home. Or you could hand it over and let Xian walk your road instead." .. NL2 .. "Xian sees you understand. Xian does not move.",
		freeze = { title = "Let the moment pass", desc = "You will not decide this in a heartbeat.", recap = "You let the thread go slack. Xian breathed out, very slowly, and the reckoning began the way it was always going to." },
		choices = {
			{ key = "devour", title = "Pull the thread. Devour Xian.", karma = -40, tag = "hunger", flag = "fate_xian_devoured", skips = "act 31, The Day the Quiet Works Woke (about 20 chapters)",
				desc = "Everything the guide knows, everything it hid, all of it inside you.", recap = "You pulled the summoning thread and swallowed Xian whole. The guide's voice is in your throat now.",
				echo = { line = "Xian's voice rises in your throat here, uninvited. It knew this place.", title = "Let Xian speak through you", text = "Words that are not yours come out in your voice. They are correct." },
				road = {
					{ id = "cxx_devour1", title = "Two Voices in One Throat", text = "Xian does not struggle. That is the first thing that frightens you. The guide comes into you like water into a cup, and settles, and is quiet." .. NL2 .. "Then you know everything. Why you were chosen. Who chose before. How many came before you and what happened to them. Xian kept all of it from you to keep you sane. Now there is nobody left to keep it.",
						choices = { { title = "Bear it", desc = "You wanted the truth. Carry all of it.", karma = 0 }, { title = "Seal some of it away", desc = "Even you have limits. Choose which memories to bury.", karma = 2, flag = "xian_sealed_memories" } } },
					{ id = "cxx_devour2", title = "The Guide Who Guides Nobody", text = "With Xian's knowledge you can see the works waking before they wake. You walk past the war everyone else will fight, straight towards the last door the Architects left." .. NL2 .. "Bai Feng finds you on the road. She looks at your eyes for a long time. 'Which one of you am I talking to?' she asks. You are not sure the answer is only one.",
						choices = { { title = "Go straight to the Last Reliquary", desc = "Skip the war. You already know how it ends." } } },
				}, rejoin = "a32_entry" },
			{ key = "home", title = "Cut the thread. Go home.", karma = 0, tag = "truth", flag = "fate_went_home", skips = "acts 31 and 32 (about 35 chapters)",
				desc = "Back to the world you came from: the small room, the screen, the life you had before.", recap = "You cut the summoning thread and woke up in your old room, in your old world.",
				echo = { line = "For a moment this place smells like your old room. Then it doesn't.", title = "Remember the other room", text = "You remember a window, a desk, a life with no Qi in it. It steadies you more than any sutra." },
				road = {
					{ id = "cxx_home1", title = "The Other Room", location = "real_world", text = "Your room is exactly as you left it. The screen is still on. A drink on the desk has gone warm. Your phone shows that nobody noticed you were gone for long." .. NL2 .. "You try to breathe the way you learned. There is nothing to breathe. The air here is just air." .. NL2 .. "For weeks you live an ordinary life. You are very good at it. You were good at it before.",
						choices = { { title = "Try to forget", desc = "It was a dream. Let it be one.", karma = 0 }, { title = "Write everything down", desc = "Every name. Every choice. Before it fades.", karma = 2, flag = "home_wrote_it_down" } } },
					{ id = "cxx_home2", title = "The River Is Calling", text = "It comes back on a Tuesday. A hum in your teeth, a pull behind the breastbone, exactly the shape of the thread you cut." .. NL2 .. "On the other side, Lanqiao is flooding. You can feel it. Someone there is saying your name, over and over, the way the monk once wrote it in his small careful hand." .. NL2 .. "This time there is no guide to bring you. Only you.",
						choices = { { title = "Go back on your own terms", desc = "Nobody summons you this time. You walk through." } } },
				}, rejoin = "a33_entry" },
			{ key = "freed", title = "Give Xian your road. Let the guide walk it.", karma = 35, tag = "sacrifice", flag = "fate_xian_freed", skips = "the reckoning (4 chapters)",
				desc = "Xian has watched other people live for a very long time. Let it live one life of its own.", recap = "You handed the thread to Xian and stepped back. For the first time, the guide walks the road and you watch.",
				echo = { line = "Xian walked through here in your place once. People still describe a stranger with your eyes.", title = "Ask what the guide did here", text = "They tell you. It was kinder than you would have been." },
				road = {
					{ id = "cxx_freed1", title = "The Guide Walks", text = "Xian takes the thread like someone taking a hot cup, carefully, with both hands. Then it takes a step. Then another." .. NL2 .. "'Is this what it is like?' Xian asks. 'Not knowing what comes next?' It sounds terrified. It sounds delighted." .. NL2 .. "You become the quiet voice at its shoulder. It is strange, being the one who knows and does not say.",
						choices = { { title = "Guide Xian gently", desc = "Do for it what it did for you.", karma = 5 }, { title = "Say nothing at all", desc = "Let it learn the way you had to.", karma = 0 } } },
					{ id = "cxx_freed2", title = "Two Travellers, One Road", text = "Weeks later Xian gives the thread back, with something like gratitude and something like grief. 'I understand now,' it says, 'why you were angry with me. I would have been angrier.'" .. NL2 .. "When the quiet works start waking across the south, you face them together, as equals, for the first time.",
						choices = { { title = "Face the waking works together", desc = "Guide and guided, both walking." } } },
				}, rejoin = "a31_entry" },
		},
	},
}
for _, cx in ipairs(LIST) do for _, a in ipairs(cx.at) do AT[a] = cx.id end end
Cx.LIST = LIST

-- ───────────────────────────── does a crossroads take over this chapter? (once per life)
function Cx.due(G, id)
	local cid = AT[id]; if not cid then return nil end
	if G.path == nil or G.path == "none" then return nil end
	G.flags = G.flags or {}
	if G.flags["cx_seen_" .. cid] then return nil end
	G.flags["cx_seen_" .. cid] = true
	return cid
end
function Cx.fateOf(G)          -- the fate flags this life has set, for the Chronicle and the map
	local out = {}
	for _, cx in ipairs(LIST) do for _, c in ipairs(cx.choices) do if G.flags and G.flags[c.flag] then table.insert(out, { cross = cx.title, title = c.title, recap = c.recap }) end end end
	return out
end

-- ───────────────────────────── build the steps
function Cx.install(STEPS, A)
	local n = 0
	for _, cx in ipairs(LIST) do
		local anchor = STEPS[cx.at[1]]
		local ch = {}
		for _, c in ipairs(cx.choices) do
			local first = c.road[1].id
			local rj = STEPS[c.rejoin] and (STEPS[c.rejoin].branchName or STEPS[c.rejoin].title) or c.rejoin
			table.insert(ch, { title = c.title, desc = c.desc .. "   Skips " .. c.skips .. " and rejoins at " .. rj .. ".", leadsTo = first, karma = c.karma, tag = c.tag, flag = c.flag, major = true, cross = true, told = true, recap = c.recap })
			for i, r in ipairs(c.road) do
				local nextId = c.road[i + 1] and c.road[i + 1].id or c.rejoin
				local rc = {}
				for _, o in ipairs(r.choices) do table.insert(rc, { title = o.title, desc = o.desc, leadsTo = nextId, karma = o.karma or 0, flag = o.flag, recap = o.recap or o.desc }) end
				STEPS[r.id] = { id = r.id, title = r.title, branchName = r.title, location = r.location or cx.location, act = anchor and anchor.act, fate = true, noPlace = true, ownRoads = true, tenDone = true, fateOf = cx.id, fateKey = c.key, loopCount = 3, gateLoops = 1,
					desc = r.text, logTitle = r.title, logText = r.text, choices = rc }
				n += 1
			end
			if A and A.echoes and c.echo then table.insert(A.echoes, { id = "e_" .. c.flag, flag = c.flag, places = c.key == "blood" and "town temple war" or "any", line = c.echo.line, title = c.echo.title, text = c.echo.text, fx = { insight = 4, qi = 0.1 }, tag = c.tag }) end
		end
		table.insert(ch, { title = cx.freeze.title, desc = cx.freeze.desc, leadsTo = "__return", karma = 0, cross = true, timeout = true, told = true, recap = cx.freeze.recap })
		STEPS[cx.id] = { id = cx.id, title = cx.title, branchName = cx.title, location = cx.location, act = anchor and anchor.act, crossroads = true, crossAt = cx.at[1], qte = { seconds = Cx.SECONDS },
			noLoops = true, noInstants = true, desc = cx.text, logTitle = cx.title, logText = cx.text, choices = ch }
		for _, f in ipairs(cx.from) do local s = STEPS[f]; if s then s.crossOut = s.crossOut or {}; if not table.find(s.crossOut, cx.id) then table.insert(s.crossOut, cx.id) end end end
		n += 1
	end
	Cx.count = n
	return n
end
return Cx
