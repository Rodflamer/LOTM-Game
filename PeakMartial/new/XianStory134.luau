-- XianStory134 (v16, 2026-12-14): branches and continuations.
-- 1. "Rest first" in acts 20, 25, 27, 28, 30, 31 and 32 used to drop the player into ongoing_cultivation, where the
--    expedition could not be picked up again (the saga ended early). Each now goes to a rest camp with its own scene,
--    which leads on to the next act. XianBridges.REWIRE points the old choices here and copies the act's flags.
-- 2. Long runs where every choice led to the same next chapter now split: the eastern range, the voice under the
--    seal, the no-sect trail, the outside pressure on the Abyss thread, the dreaming village, the abandoned camp.
-- Loaded by name (XianStory%d+). Choices whose leadsTo is filled in by XianBridges.install are marked "@next".
local P = "\n\n"
local S = {}
local function ch(id, loc, title, desc, text, choices)
	local s = { id = id, title = title, branchName = title, desc = desc, logTitle = title, logText = text, location = loc, choices = {} }
	for _, c in ipairs(choices) do table.insert(s.choices, { title = c[1], desc = c[2], karma = c[3], leadsTo = c[4], flag = c[5], major = c[6], recap = c[7] }) end
	S[id] = s
	return s
end

-- ───────────────────────────── rest camps between acts (each: camp -> optional scene -> next act)
local function rest(act, nextAct, loc, title, text, sceneTitle, sceneDesc, sceneText, a, b)
	local camp, scene = "pm_rest_a" .. act, "pm_rest_a" .. act .. "_scene"
	ch(camp, loc, title, "A pause between acts. Cultivate here, then go on.", text, {
		{ "Break camp and go on", "Back to the road, rested.", 0, nextAct, nil, true, "You rested, then went on." },
		{ sceneTitle, sceneDesc, 2, scene, "pm_rest" .. act .. "_scene", false, nil },
	})
	S[camp].nextAct = nextAct
	ch(scene, loc, sceneTitle, sceneDesc, sceneText, {
		{ a[1], a[2], a[3], nextAct, nil, true, a[4] },
		{ b[1], b[2], b[3], nextAct, nil, true, b[4] },
	})
	S[scene].nextAct = nextAct
end

rest(20, "a21_entry", "reliquary_terraces", "A Camp Below the Terraces",
	"You do not get far. Riv finds a hollow out of the wind a few li down the south road, where a spring runs warm and the lamps of the Terraces still show on the ridge behind you." .. P ..
	"For six days you sit with what the Archive told you. Mercy and control, woven into one cloth. Every time you close your eyes the threads of the world rearrange themselves into that pattern, and every time you open them the pattern is still there." .. P ..
	"On the seventh morning Riv saddles the horses without being asked. 'Whenever you are ready,' he says. 'The south is not going anywhere. Though I would not swear to that, with this south.'",
	"Ask Riv why he never asks questions", "He has been at your side since the north and you know almost nothing about him.",
	"Riv laughs, then stops laughing. 'Because I asked one once,' he says. 'Of a man who carried something heavier than he could tell me about. He told me anyway. It killed him, the telling. Not the thing. The telling.'" .. P ..
	"He pokes the fire. 'So I wait. If you want me to know, I will know. If you do not, I will still hold the horses.'" .. P ..
	"Above you the hymn on the Terraces changes key, very slightly, the way it has every night since you left.",
	{ "Tell him one true thing about the Archive", "Not all of it. One thing.", 6, "You told Riv one true thing, and he kept it." },
	{ "Thank him, and keep your silence", "Some things are lighter shared. This is not one.", 0, "You kept your silence, and Riv held the horses anyway." })

rest(25, "a26_entry", "sealed_throne_antechamber", "Air That Moves",
	"You sit on the top stair of the antechamber with your back against the cold stone and let ordinary air move across your face until it stops feeling like a miracle." .. P ..
	"Whatever you carried up from the Vigil does not get lighter. But you get used to its shape. By the third day you can cultivate around it; by the fifth, through it." .. P ..
	"The bearing the Third left in you still points south, patient as a compass needle. It is not urging you. It does not need to.",
	"Go back down to the Vigil, once", "There was an echo there you did not answer.",
	"The Vigil is quieter without the weight of a choice on it. The stilled light hangs where it always hung. The echo you passed is still waiting: a voice so old it has worn smooth, repeating one sentence it never finished." .. P ..
	"You listen until you are sure. It is not a warning. It is an apology, from someone who held the Throne long before Ren Shu's teacher, to whoever would come after." .. P ..
	"It never says what for.",
	{ "Finish the sentence for it", "Forgive them, whoever they were.", 10, "You finished an old apology in the Vigil, on behalf of whoever it was meant for." },
	{ "Leave it unfinished", "It is not yours to close.", 0, "You left the Vigil's oldest echo as you found it." })

rest(27, "a28_entry", "monastery_of_nine_names", "Below the Nine Words",
	"Halfway down the mountain the company stops without anyone deciding to. There is a terrace where the monks once dried tea, and you sit there in a row and look at nothing for a long time." .. P ..
	"Shuren's mirror showed each of them their own face. It showed you yours. You cultivate in the thin air and try to decide whether you can live with it, and find that the question changes each time you ask it." .. P ..
	"Dawei brings you tea he did not make and will not say where he found.",
	"Sit with Dawei", "He walks beside you by decision now. You have not said anything about it.",
	"Dawei talks about his mother's kitchen for an hour, which he has never done before, and then about nothing at all, which he has done many times." .. P ..
	"When he finally stops he says, without looking at you: 'In the mirror I was alone. Every road I could have taken. Alone on all of them.' He drinks his tea. 'Not this one, though.'",
	{ "'Not this one.'", "Say it back.", 8, "On the tea terrace you told Dawei he was not alone on this road." },
	{ "Say nothing, and stay", "Staying is the answer.", 4, "You said nothing on the tea terrace, and stayed beside Dawei until dark." })

rest(28, "a29_entry", "shifting_third_archive", "A Camp at the Edge of the Stillness",
	"You make camp just outside the Third Archive, where the stillness begins. Riv swears the tents will not be in the same place tomorrow. In the morning they are, which frightens him more." .. P ..
	"The construct does not come out to you. But at night you feel its regard resting on the camp, careful and curious, the way a deer watches a fire from the treeline." .. P ..
	"Your cultivation settles here in a way it has not since the north. Something in the Archive is holding still so that you can.",
	"Walk into the stillness alone at night", "Meet it without the company watching.",
	"Inside the stillness there are no sounds at all, not even your own steps. You sit down where the ground feels most like ground." .. P ..
	"After a long time the construct sits too: not a body, just a place where the stillness is denser, an arm's length away. It does not speak. It has spent an age running and it does not know yet what one does instead." .. P ..
	"Neither, you realise, do you.",
	{ "Teach it how to rest", "Breathe. Let it watch.", 8, "You sat with the Third Archive at night and showed it what resting looks like." },
	{ "Ask it where it was running to", "Someone should.", 2, "You asked the Third Archive where it had been running to. It is still thinking about the answer." })

rest(30, "a31_entry", "threshold_between", "The Last of the Gray",
	"You stop where the gray is thinnest, one step from the bright ordinary ground, and do not take the step yet." .. P ..
	"Here, between, the threads of everything you have become lie unknotted and visible. You can see where you were cruel and where you were kind; where you were lucky; where someone else paid. You cultivate by tying them, one at a time, into something that will hold." .. P ..
	"Whether Xian is with you or not, the work is the same.",
	"Look back once, into the gray", "Everyone says not to. Everyone always does.",
	"Behind you the gray is not empty. It is full of the roads you did not take, walking on without you: a version of you that stayed in Lanqiao, one that never left the outskirts, one that sat on the Throne and is sitting there still." .. P ..
	"None of them look back at you. They are busy. They have their own roads." .. P ..
	"It is, unexpectedly, a comfort.",
	{ "Wish them well", "Every one of them.", 6, "You looked back into the gray and wished every road you did not take well." },
	{ "Turn away first", "You chose this one.", 0, "You looked back into the gray once, then turned away first." })

rest(31, "a32_entry", "convergent_war_camp", "The Fire After the Field",
	"The camp is quieter than a war camp should be. Nobody sings. Nobody needs to. Soldiers from four kingdoms share one fire because it is the only fire, and nobody comments on it." .. P ..
	"You cultivate at the edge of the light and feel the Architects' lesser works around the world: sleeping, or held, or broken, or read. Whatever you made of them, it is done, and it was you." .. P ..
	"Kessen sits down beside you with a book he is not reading.",
	"Ask Kessen what he is not reading", "He has held that book shut for three days.",
	"'It is the last sealed word,' Kessen says. 'From the construct by the river. I copied it before it went quiet. I have not opened it since.'" .. P ..
	"He turns the book over in his hands. 'Everything the Architects made says something about the Collapse. Every single thing. I was so sure the last word would be the answer that now I am afraid it will not be.'",
	{ "Read it with him", "Whatever it says, not alone.", 6, "You read the last sealed word with Kessen by the fire. It was not the answer. It was a name." },
	{ "Tell him to keep it shut until the end", "Some answers belong at the end.", 2, "You told Kessen to keep the last sealed word shut until the end." })

rest(32, "a33_entry", "last_reliquary", "Before the Last Road",
	"The Last Reliquary settles around you like a house after a storm. The seam is quiet. The held breath of the world has gone out of it." .. P ..
	"You do not walk the last road yet. You sit in the doorway with your companions and cultivate in the new air, and for the first time on the whole expedition nobody is waiting for anything." .. P ..
	"Bai Feng counts the company twice, the way she has every night since the east, and this time gets the number she wanted.",
	"Ask the company where they will go", "After. When there is an after.",
	"Riv wants a house with a door that stays where he put it. Kessen wants a library with no sealed books in it. Wei Lan wants to see the ironwood grow back, and Dawei wants to cook his mother's recipes badly for people who will be polite about it." .. P ..
	"Bai Feng does not answer for a long time. Then: 'Wherever you go. If that is allowed.'" .. P ..
	"They all look at you.",
	{ "'It is allowed. All of it.'", "Every one of those afters.", 8, "In the doorway of the Last Reliquary you promised the company their afters." },
	{ "'Ask me again when we get there.'", "One road at a time.", 2, "In the doorway of the Last Reliquary you told the company to ask again at the end of the road." })

-- ───────────────────────────── world after the palace: the eastern range (from world_aftermath_2)
ch("pm_east_range", "eastern_territories", "The Eastern Range", "The Heaven Qi in the east is spiking. You go and see it yourself.",
	"The eastern range is louder than it should be. Not in sound: in Qi. The Heaven current that normally runs high and thin along the ridges has come down into the valleys, thick as fog, and everything living there is either fleeing it or drinking too much of it." .. P ..
	"You pass a sect patrol camped on a hillside, three of them sick with it, glowing faintly under the skin. A village below has shut its doors. Beasts you have only seen in books walk past the gates without looking at them." .. P ..
	"Somewhere upstream the pressure has a source. Somewhere downstream there are people who cannot leave.",
	{
		{ "Help the village get out first", "The source will still be there tomorrow. They might not be.", 12, "pm_east_evac", "pm_east_helped", true, "You turned back to get the eastern village out before the Heaven Qi drowned it." },
		{ "Follow the Qi to its source", "Stop it, and the village is safe anyway.", 0, "pm_east_source", "pm_east_traced", true, "You followed the eastern Heaven Qi upstream to find out what was pouring it down." },
		{ "Report what you have seen and go to the palace", "The palace is what matters.", -2, "world_crisis_1", "pm_east_reported", false, "You reported the eastern range and went straight on to the palace." },
	})
ch("pm_east_evac", "eastern_territories", "The Shut Village", "Getting people out of air that is too rich to breathe.",
	"The headman will not open the gate until you put your own hand through the gap and let him see it does not glow." .. P ..
	"It takes two days. The old go in carts; the children go on the backs of the patrol cultivators, who are well enough now to carry something lighter than their own Qi. You walk last, holding the Heaven current off the road behind you like a hand held up against rain." .. P ..
	"At the ridge a girl of about eight asks you, very seriously, whether the sky is broken. You tell her the truth: not yet.",
	{
		{ "Go on to the palace", "The sky is not broken yet. Keep it that way.", 4, "world_crisis_1", nil, true, "You got the eastern village out and went on to the palace." },
		{ "Leave a ward on the valley before you go", "It will cost you a breakthrough's worth of Qi.", 10, "world_crisis_1", "pm_east_warded", true, "You left a ward over the empty eastern village, paid for out of your own cultivation." },
	})
ch("pm_east_source", "eastern_territories", "Where the Heaven Qi Falls", "The source of the flood.",
	"The source is a crack in a cliff face no wider than your hand, high above a waterfall. Heaven Qi pours out of it like light out of a door left open." .. P ..
	"You know this shape. It is the same seam as the one under the palace, but on the other side: where the seal holds the Abyss down, something here is letting Heaven leak out to make up the weight. The world is balancing itself the only way it knows." .. P ..
	"It is not an attack. It is a symptom.",
	{
		{ "Pinch the crack shut", "Stop the flood. Deal with the cause later.", 0, "world_crisis_1", "pm_east_pinched", true, "You pinched the eastern crack shut, which stopped the flood and made the palace seal heavier." },
		{ "Leave it open and run to the palace", "If the world is balancing, the seal must be failing.", 4, "world_crisis_1", "pm_east_understood", true, "You read the eastern crack as a symptom of the failing seal and ran for the palace." },
	})

-- ───────────────────────────── the voice under the seal (from world_crisis_1, "communicate with the Abyss")
ch("pm_abyss_voice", "sealed_throne_road", "The Voice Under the Seal", "You asked the Abyss what it wants. It answers.",
	"You put your palm flat on the cold floor of the palace and push your Qi down, past the seal, into the dark below, and say: what do you want?" .. P ..
	"For a long time nothing. Then a pressure behind your eyes like the start of a headache, and under it, words that are not words, arranged in the shape of a reply." .. P ..
	"OUT, it says. Then, after a while, as if it is learning: NOT YOU. NOT HURT. OUT." .. P ..
	"The Warden is standing very still beside you. 'That,' it says, 'has never happened before.'",
	{
		{ "Ask it what 'out' means", "Keep it talking. This is the first conversation in ten thousand years.", -2, "pm_abyss_bargain", "pm_abyss_listened", true, "You kept the Abyss talking under the palace seal." },
		{ "Close the link and hold the seal", "Whatever it means, not today.", 6, "world_crisis_response", "pm_abyss_closed", true, "You heard the Abyss speak, closed the link, and held the seal." },
	})
ch("pm_abyss_bargain", "sealed_throne_road", "What Out Means", "A conversation with the thing under the seal.",
	"It takes all night to get a sentence out of it. The Abyss does not think in sentences. It thinks in pressure and release, and it has been under pressure for so long that release is the only word it has left." .. P ..
	"But it shows you something. Not the world it wants to break into. A gap in the seal, far from the palace, where it has already been leaking: a thin thread of Abyss Qi, rising out of the ground, and something walking along it toward you." .. P ..
	"A person. Young. Carrying a black staff." .. P ..
	"NOT YOU, the Abyss says again, and then the link goes quiet, and the seal is holding at sixty percent, and you know exactly where to look.",
	{
		{ "Go and meet them on the thread", "Before anyone else finds them.", 4, "unknown_cultivator", "pm_abyss_guided", true, "The Abyss itself showed you where the young cultivator with the black staff was walking." },
	})

-- ───────────────────────────── the no-sect trail (from council_assembly)
ch("pm_nosect_trail", "mortal_world", "The Cultivator Without a Sect", "Greymantle's notes name a cultivator with no allegiance. Finding them is harder.",
	"Nobody without a sect stays nobody for long. Either a sect takes them, or they die, or they learn to be invisible." .. P ..
	"This one learned. You follow the trail for nine days: a tea house where the owner remembers someone paying in old coin, a ferryman who carried 'a woman with no face worth remembering', a bandit camp where every bandit has a broken wrist and no clear idea how." .. P ..
	"On the tenth day she finds you. She sits down opposite you at a roadside stall as if she has always been there. 'You are looking for me,' she says, 'and so is someone else. Someone who came back up out of the Abyss.' She smiles. 'Do you want to meet them first? I know where they sleep.'",
	{
		{ "Recruit her and take her to the council", "One seat filled. The council comes first.", 4, "council_assembly_2", "pm_nosect_recruited", true, "You found the cultivator without a sect and brought her to the council." },
		{ "Let her lead you to the one from the Abyss", "Skip the waiting. Go to the seventh now.", 0, "seventh_cultivator", "pm_nosect_shortcut", true, "The cultivator without a sect led you straight to the one who survived the Abyss." },
	})

-- ───────────────────────────── the push from outside (from seven_gaps_identified)
ch("pm_gap_abyss_source", "sealed_throne_interior", "What Pushes on the Abyss Thread", "Something outside the formation is pulling the Abyss thread.",
	"You follow the Abyss thread out of the formation, past the palace walls, along the bottom of the world, until you find what is pulling on it." .. P ..
	"It is a second formation. Small, crude, very old: seven stones in a ring in a cave nobody has entered in centuries, each stone carved with a name. Somebody tried this before. Somebody failed. Their ring is still trying, dumbly, to finish the work, and it is dragging on yours like an anchor." .. P ..
	"The Returned looks at the names on the stones for a long time. 'I know two of these,' they say quietly.",
	{
		{ "Break the old ring", "It is pulling on the living. The dead will understand.", -4, "final_approach", "pm_gap_ring_broken", true, "You broke the old ring of seven stones, and the Abyss thread steadied at once." },
		{ "Fold the old ring into the new formation", "Let them finish their work through yours. It will take time.", 10, "seven_training_arc", "pm_gap_ring_joined", true, "You folded the failed ring of the old seven into the new formation." },
	})

-- ───────────────────────────── the east after the world changed (from new_threat_emerges)
ch("pm_dream_village", "eastern_territories", "The Village That Dreamed the Door", "Three villages dreamed of a door, on the same night.",
	"Everyone in the village dreamed it. The same door, the same crack of light, the same feeling of a hand on the other side waiting to push." .. P ..
	"Not everyone woke up the same. A potter has stopped speaking and draws the door over and over on the walls of his workshop, accurately, from different angles, as if he walked around it. A grandmother says the hand was warm. A boy says it was knocking in a rhythm, and taps it for you on the table." .. P ..
	"You know the rhythm. It is a formation count. Someone is counting down.",
	{
		{ "Follow the potter's drawings to the door", "He drew it from every side. He drew where it is.", 4, "eastern_investigation", "pm_dream_drawings", true, "You followed the silent potter's drawings to the door in the east." },
		{ "Camp near the village and wait for the next dream", "If it counts down, the next night will tell you how long is left.", 0, "eastern_night_camp", "pm_dream_waited", true, "You waited near the dreaming village for the next night's countdown." },
	})
ch("pm_abandoned_camp", "eastern_territories", "The Camp Left Mid-Meal", "Bowls still full. Nobody here.",
	"The rice in the bowls has gone dry but not mouldy. The fire went out by itself. Packs leaning against tree roots, swords still in their scabbards. Twelve cultivators stood up from dinner and walked away." .. P ..
	"Their footprints go east, in a line, evenly spaced, nobody stepping out of it. Nobody stopped to pick up a sword." .. P ..
	"Half a li on, the footprints stop at the edge of a stream. On the far bank there is only one set, larger than the rest, walking back the way they came.",
	{
		{ "Follow the line east", "Wherever they went, it is where the door is.", 0, "eastern_investigation", "pm_camp_followed", true, "You followed the line of footprints from the abandoned camp east." },
		{ "Follow the one set walking back", "Someone came back. Find out who.", 4, "eastern_valley_explore", "pm_camp_returner", true, "You followed the one set of footprints walking back from the eastern stream." },
	})

return { STEPS = S }
