-- XianRed (v28 part 57): the Red Lantern, told so that nothing is left out.
--   * every "here and now" action belongs to the room you are in, happens once, and gives you what it says it gives
--   * the truth is for sale: a lamp-boy will answer three questions. Ask the wrong kind, and the cult notices what you don't know
--   * the rite says what is done, what it does to the boy, and what becomes of him afterwards
--   * the Red Banner War is a war: the hard answers are fights (and in HARD, three battles; lose one and this life is over)
local M = {}
local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
local function i(id, title, card, scene, fx, more)
	local t = { id = id, title = title, text = card, scene = scene, fx = fx or {}, need = 0 }
	for k, v in pairs(more or {}) do t[k] = v end
	return t
end
local function c(title, desc, to, karma, flag, more)
	local t = { title = title, desc = desc, leadsTo = to, karma = karma or 0, flag = flag }
	for k, v in pairs(more or {}) do t[k] = v end
	return t
end

-- ═════════════════════════════════════ the lamp-boy
local function asked(G) local n = 0; for k in pairs(F(G)) do if type(k) == "string" and k:match("^lb_q") then n += 1 end end return n end
local function q(k, title, scene, fx) fx = fx or { insight = 3 }; fx.flag = "lb_q" .. k
	return i("lb_" .. k, title, "He will answer three questions before the bell.", scene, fx, { gate = function(G) return asked(G) < 3 end, gives = fx.insight and "you learn something true" or nil }) end
M.BOY = i("lb_buy", "Buy the truth from the lamp-boy", "A boy of fourteen or so goes round with the oil. Nobody looks at him. He looks at everything.",
	"The hall empties while the lamps are filled. The boy with the oil can is called Moth. He is the lowest person in the cult who is still paid, and you put a string of stones down beside his can as if you had forgotten it there.\n\nMoth looks at it. He looks at you.\n\n\"The Vessel knows everything,\" he says carefully. \"So if the Vessel was to ask me things, it'd be to see whether I know them.\"\n\n\"That's right,\" you say.\n\n\"I've got until the bell,\" says Moth, and the stones are gone. \"Three, maybe.\" He's quick. You will have to be careful too: a god can ask a boy what he has been taught. A god can't ask what breathing is.",
	{ flag = "lb_met" }, { cost = 1, gives = "three questions about this world", gate = function(G) return not F(G).lb_met end, opens = {
	q("where", "\"Tell me where we are, boy. In your own words.\"", "\"The Catacomb of Lanterns, Vessel. Under the Dark Ravine. Up the steps is the ledge, and over the hill's Ashfall Village, where the servants come from.\" He goes a bit red. \"Where they get took from. Past that there's a mining town, Ironveil, and a temple up a mountain, and a broken stone at the crossroads that people say is lucky and people say is not.\"", { insight = 4 }),
	q("strong", "\"How many steps has the Hierophant climbed? Say them.\"", "He counts on his fingers. \"Mortal Shell, that's me. Awakened Body, that's the door guards. Qi Condensed. Foundation Forged, that's her, the Hierophant, and there's ten stages in every one. Then Meridian Opened, and there's some more, and then you're a god.\" He looks at you, and at your hands. You can see him not asking. \"You sit and breathe the Qi in and keep it. She says you'll climb the lot in a year. If you're fed.\"", { insight = 4 }),
	q("enemy", "\"Who are our enemies? Let me hear how you were taught it.\"", "\"The righteous sects. The Azure Bell, mostly. They wear white, and they ring a bell at you.\" He warms to it. \"They say that taking Qi from people is a sin and that taking it from mountains isn't. And the kings, the mortal ones, they've got soldiers and no Qi, and they pay the sects to look after them. If either of them found this place they'd burn it.\" He thinks. \"With us in it.\"", { insight = 4 }),
	q("throne", "\"What sleeps under the Sealed Throne?\"", "He makes a sign with two fingers. \"The Sovereign. The biggest hunger there ever was. It lost a war, and they shut it in. It's been singing since spring. She says the seal's going, and that you were called so there'd be somebody standing at the door.\" Then, lower: \"There was a Vessel before you. Before I came. Nobody says what happened. They just say it wasn't fed right.\"", { insight = 6 }),
	q("qi", "\"What is Qi?\"", "It's out of your mouth before you can stop it.\n\nMoth stands very still with the oil can. It is as though a fish had asked him about water.\n\n\"It's what's in everything,\" he says at last. \"You breathe it in and you don't give it all back, and you get strong. Little kids know that.\" He picks the can up. He isn't frightened of you any more, and that's far worse. \"I've got to do the lamps, Vessel.\"\n\nHe won't mean to tell anybody. He is fourteen. He'll have told someone by supper.", { insight = 3 }),
	q("country", "\"What country is this? What year is it?\"", "Moth opens his mouth, and shuts it.\n\n\"It's the ninth year of the Calling,\" he says. \"It's... here. It's the South.\" He has stopped looking at the floor. He's looking at your face, at the bits the robe doesn't cover. \"Where did you come from?\" he says, not to the Vessel, just to you.\n\nYou let the lantern-light sit in your eyes until he looks away. But you saw him see it.", { insight = 3 }),
	} })
-- the two careless questions mark you
for _, o in ipairs(M.BOY.opens) do if o.id == "lb_qi" or o.id == "lb_country" then o.on = function(G) F(G).o_dm_slipped = true; F(G).slip_from = F(G).storyStep end; o.text = "It is a very strange thing for a god to ask."; o.gives = "true, but the cult may hear of it" end end
local SLIP = "Mo Rui is as gentle as ever. \"I hear that the Vessel has been examining the lamp-boy,\" she says. \"On what breathing is.\" She smiles. \"How thorough.\" She has moved two of the door guards to where they can see your hands."

-- ═════════════════════════════════════ what you can do in each room
M.HERE = {
dm_wake = { i("dw_gifts", "Take what the faithful press into your hands", "They have been saving up for nine years.",
	"They come up to the altar on their knees, one after another, and it doesn't occur to any of them that you might say no.\n\nStrings of spirit stones, each one somebody's year. Jars of dried root. A jade comb. A small carved box that is warm to the touch, \"for the blood, Vessel, to wake it.\" An old woman gives you a pair of socks. You had one sock once. You take her hand in both of yours before you've thought about it, and she cries all the way back to her place.\n\nWhen it's over there is a pile beside you as high as your knee. You don't know what most of it's for. You know what money looks like in any world.",
	{ stones = 18, herbs = 5, rolls = { "bloodlineRerolls", "elementRerolls" } }, { gives = "a great many Spirit Stones, herbs, two rolls" }), "BOY" },
dm_doctrine = { "BOY", i("dd_wall", "Copy the breathing form off the wall", "It has been painted over twice. Somebody didn't want it read.",
	"Under the mouth, under the teeth, there is an older painting: a figure sitting cross-legged, with a line drawn from the nose to the belly and back. In for eight. Hold for eight. Let go of seven.\n\nIt's not a prayer to anything. It's just how you cultivate, drawn by somebody practical, before there was a cult here at all. You try it, standing there, while the Hierophant is talking about hunger. Something warm turns over under your ribs, for the first time.", { qi = 0.5, insight = 4 }, { gives = "Qi, and how to breathe it" }),
	i("dd_bread", "Leave bread where the chained girl can reach it", "Nobody is watching her. That's what makes it possible.",
	"You drop it as you pass, and don't look down. When you come back along the steps it's gone, and so are the crumbs. The girl is sweeping. She doesn't look up. But the place where you'll have to stand next has been swept twice.", { karma = 4 }, { tag = "mercy" }) },
dm_vessel = { "BOY", i("dv_tithe", "Look inside the tithe box they carry behind you", "It is, after all, addressed to you.",
	"It takes two acolytes to lift it. It's full of stones, small ones, none of them worth much, thousands. There are names on slips of paper. PLEASE MAKE MY SON WELL. PLEASE LET IT RAIN. PLEASE DON'T TAKE THE LITTLE ONE.\n\nYou're told that it is usual for the Vessel to keep a third. You're told that it's usual for the Hierophant to burn the slips.\n\nYou keep the third. You keep the slips as well. That isn't usual, and somebody writes it down.", { stones = 14, insight = 3 }, { gives = "a third of the tithe in Spirit Stones" }),
	i("dv_name", "Ask one of the bearers their name", "There are twelve of them, and they've been told that they are furniture.",
	"The one at the front left nearly drops the pole. \"Hob,\" says the bearer. \"Vessel.\" Then nothing for forty steps. Then: \"I was a cooper.\"\n\nBy the end of the passage you know all twelve. Mo Rui has been listening. She looks, for a moment, like a woman who has found a door open that she remembers locking.", { karma = 4, insight = 2 }, { tag = "bond" }) },
dm_flight = { i("df_robe", "Go through the red robe you ran off in", "It isn't yours. It has deep pockets.",
	"A fistful of offerings that you had forgotten to put down. A stub of candle. Half a map, drawn by someone who was mostly worried about where the guards would be; it shows the ledge you're standing on, a ridge with ruins on it, a path down into the ravine, and an arrow labelled MARKET, with DON'T beside it.\n\nIt's the first time since you fell that you have known where you are.", { stones = 8, insight = 4 }, { gives = "Spirit Stones, and half a map" }),
	i("df_breathe", "Sit with your back to the rock until your hands stop shaking", "You have a few minutes. You think.",
	"In for eight. You don't know who told you that. Hold for eight. The sun comes up on a country you have never seen, with nobody in it that knows your name except the ones that want to eat with it. Let go of seven.\n\nYour hands stop. You look at them for a while. They will do.", { hp = 1, qi = 0.3 }) },
dm_heretic = { i("dh_water", "Pass half of your water through the bars to Lian", "It's one cup a day.",
	"She looks at it for a while, to see what the trick is. Then she drinks exactly half of the half, and passes it back. After that you do it every day. On the third day she tells you which bar of your cage is rusted, as though she had only just noticed.", { karma = 5, insight = 2 }, { tag = "mercy" }),
	i("dh_bar", "Work at the rusted bar, a little every night", "Quietly. The well carries sound.",
	"You wrap your hands in the hem of the robe and turn it, and turn it, a hair at a time. It takes the skin off. By the third night you can feel your grip closing on the iron as if there were more of you than there used to be. There is. That's what Qi is for.", { body = 2, qi = 0.2 }, { gives = "a stronger body" }) },
dm_rite = { i("dr_after", "Ask Mo Rui what happens to him afterwards", "Ask it as if you already knew.",
	"\"To the boy?\" She's surprised. Nobody has asked before. \"He sleeps, Vessel. He wakes in the morning. We are not butchers.\"\n\n\"And then?\"\n\n\"Everyone is born with a spark of Qi. It's what they grow round. You'll draw his out, through the palm. It doesn't hurt.\" She thinks about it honestly; that is the worst of her. \"He won't ever cultivate. He will feel the cold a good deal. There are things he won't remember, and he'll be quiet. We keep them on, in the kitchens. They're very little trouble.\"\n\nSomebody goes past at the back of the hall with a tray. You've seen them all week, the quiet ones. You had thought that they were shy.", { insight = 6 }, { gives = "you learn exactly what the rite does" }),
	i("dr_word", "Say something to the boy that only he can hear", "Bend down. They'll think that it's part of it.",
	"\"What's your name?\" you say, with your lips hardly moving.\n\nFor a moment he can't find it. \"Pim,\" he says. And then, very fast, \"My mum says you're not real.\"\n\n\"She's nearly right,\" you say. You straighten up. Whatever you're about to do, you'll be doing it to Pim.", { karma = 2, insight = 2, flag = "o_dm_pim" }) },
dm_coup = { i("dc_vault", "Open the Hierophant's strongroom", "She won't be needing the key.",
	"It's behind the altar. It is not what you expected: a narrow bed, a shelf, a comb, a row of nine small lamps, one for each year. And under the bed the savings of three hundred people who never asked where it went.\n\nThere's enough to buy a town. You think about the bed for longer than you think about the money.", { stones = 30, rolls = { "weaponRerolls" } }, { gives = "the cult's savings, and a weapon roll" }),
	i("dc_lamp", "Pick up the lantern-heart", "It has gone out. It is still warm.",
	"She made it herself; you can see where the wire is mended. It never held a god. It held a little oil and a very great deal of Qi, given to her nightly by people who loved her, and she burned it so as to look like someone who couldn't die. When you hold it up to the light, you can see how it's done.", { insight = 7 }) },
dm_mercy = { i("dm_door", "Mend Lian's grandmother's door", "It has been kicked in before. You can see where.",
	"She watches you do it, with the cleaver. When you've hung it she opens it and shuts it several times. \"It sticks,\" she says. It doesn't. She puts the cleaver away in a drawer, though not a drawer that's far off.", { karma = 4 }, { tag = "mercy" }),
	i("dm_give", "Give the village what the cult pressed on you", "It was theirs to begin with. Most of it.",
	"You tip it out on the well-cover: the stones, the comb, somebody's ring. People come out of their houses one by one and don't touch it. Then a man picks up the ring, looks inside it, and has to sit down.\n\nNobody thanks you. In the morning there's a pie on the step.", { stones = -6, karma = 8, insight = 3 }, { tag = "sacrifice" }) },
dm_siege = { i("ds_cellar", "Carry the last of the little ones down to the cellar", "There are three, and one of them bites.",
	"\"Are you the monster?\" says the one who doesn't bite.\n\n\"I was going to be,\" you say. This is accepted. You're asked to check behind the barrels, and you do it properly, with a lamp, and there's nothing there. You shut the door on them. Then you go up and stand in front of it.", { karma = 4, hp = 1 }, { tag = "mercy" }),
	i("ds_ash", "Rub Lian's herb-ash into your own hands", "It's meant to keep out things like you.",
	"It burns. It goes on burning. She watches you, and then she takes hold of your wrists and does the backs as well, where you had missed. \"Now it will hurt them,\" she says. \"When you hit them.\" \"It hurts me.\" \"Yes,\" says Lian. \"I thought you'd want to know that you were on this side of the door.\"", { mastery = 4, insight = 3 }) },
dm_mouth = { i("dp_sit", "Sit on the edge, and only listen", "It has not had company for a long time.",
	"It doesn't notice for a while that you haven't asked for anything. Then the breathing changes. It tells you about the war, or about a war, in pictures: a great many small lights putting out one large one. It doesn't seem to be angry. It wants to know what you would've done.\n\nYou think about it for so long that your lantern burns down. It's the first honest conversation that you've had since you fell.", { insight = 8, qi = 0.4 }) },
dm_lord = { i("dl_count", "Have the treasury counted in front of you", "Out loud. By three people who dislike each other.",
	"It takes until midnight. It's a great deal, and it comes out different from what the ledger says, by the exact price of a house in the next valley. The oldest of the three has gone grey. You let the silence go on for a bit, and then you ask him whether it's a nice house.\n\nAfter that the ledgers are very good indeed.", { stones = 24 }, { gives = "the cult's treasury" }),
	i("dl_letters", "Read the letters that the investigators were carrying", "You sent back their lanterns. You kept the post.",
	"They're not what you had thought. They are frightened. One is from an elder of the Azure Bell to his daughter, about her exams, and about the noise from the north, and how the sects can't agree on anything any more. At the bottom it says: THEY TELL ME THE RED GOD IS ABOUT YOUR AGE.", { insight = 6 }) },
dm_war = { i("dx_walk", "Walk along your own lines before the dawn", "They'll want to have seen you. You ought to have seen them.",
	"They are farmers. You had known that, and you hadn't seen it. Somebody has written your name on the inside of a shield, spelled wrong. A drummer who can't be more than sixteen asks whether it's true that you fell out of the sky. \"Yes,\" you say. \"Did it hurt?\" \"Yes.\" It seems to be a comfort.", { karma = 3, insight = 3, mastery = 3 }),
	i("dx_wagon", "Take your share of what has been seized so far", "Eleven cities open their gates, and every one of them sends a present.",
	"Four wagons, under canvas. Coin, spirit stones, medicines, a temple's worth of silk, a bell. On the last there's a child's rocking-horse; nobody can tell you how it got there. You keep the stones. You have the horse sent back, and for a week afterward your generals look at each other when they think that you can't see.", { stones = 40, herbs = 4, rolls = { "weaponRerolls" } }, { gives = "plunder: Spirit Stones, herbs, a weapon roll" }) },
}

-- ═════════════════════════════════════ the rite, in full
M.RITE = [[Under the full moon the cult brings you a boy from Ashfall Village.

He is ten, perhaps. There's a red cord round his wrists, tied in a bow, as if he were a present. They kneel him on the altar steps in front of you, in the lantern-light, and three hundred of the faithful begin to chant.

Mo Rui explains the rite in her soft, patient voice, so that everyone can hear. Every living thing is born with a spark of Qi, and the whole of a life is grown around it. You are to put your hand over the boy's hand and draw his spark out and into you. It will open the Ninefold Hunger. After that you'll be able to take Qi from anyone, for ever, as easily as breathing in. You will be what they called down.

The boy will not die. She says that kindly, as one mentions a discount.

Then she gives you a small black iron knife, handle first. It's for the cord. You cut it when it's done.

The boy isn't crying. He's staring at you very steadily, the way a child stares at the thing his mother told him wasn't there.]]
M.RITED = [[You put your palm against his. It's small, and rather sticky.

It's not like drinking. It's like the moment when you lift something that you'd thought would be heavy. There's a light in him, about as big as a grain of rice, and it comes. It comes up his arm and into yours, warm, and it has things in it: a yellow dog, a song about a ferry, the smell of someone's apron. You hadn't known that it would have things in it.

The boy yawns. He leans against your knee, as if you were anybody, and he's asleep before you have cut the cord.

He wakes in the morning. You make them bring him to you, because you want to see. He's quite well. He is polite. He's cold, and somebody gives him a blanket, and he says thank you, and when you ask him what his dog is called he thinks for a long time and says that he doesn't think he had a dog. They find him a place in the kitchens. You'll see him most days, with a tray. He will never cultivate, and he'll never sing, and he will never be afraid of you again, and it was you that did it.

And in you, where the spark went, something has opened that isn't going to close. The Ninefold Hunger: a second stomach, somewhere behind the first. You are never empty again, and never full.]]
M.LIANED = [[You tell her that you're sorry. Lian says, "I know." She holds her hand out through the bars, because it is that or have it taken.

It's quick. The spark that was hers comes up your arm with a hillside in it, and the names of eleven kinds of herb, and a grandmother. Then you've got it, and it has opened something in you that will not close, and the iron bars come apart in your fingers like wet bread.

She doesn't die. She sits down in the corner of the cage and pulls her sleeves over her hands. She looks at you without any anger, and also without anything else. When you say her name, she turns her head politely toward the sound. By the time the guards come you have carried her out and wrapped her in your robe, and you know that it doesn't make any difference, and you did it anyway.

"Now," says the Hierophant from the stairs, softly, delighted. "Now you've been fed." You are never empty again, and never full.]]
M.GARLAND = [[You reach out both of your hands, one to each of them, and three hundred people let go of their breath.

It doesn't look like anything. That's what you'll remember. Two sparks, no bigger than grains of rice, come up your arms, his with a kite in it, hers with a hillside. The boy with the flowers on his head lies down and goes to sleep. Lian doesn't. She sits looking at her palm, as if she had been holding something.

They both live. In the morning he can't say what the flowers were for. She sweeps the steps, without a chain; nobody thinks that she needs one now. You did that, by deciding at last to do something.

And in you something has opened that isn't going to close. The Ninefold Hunger, they call it: a second stomach, somewhere behind the first. You are never empty again, and never full.]]
M.ASCEND = [[The cult raises you to its inner circle. There is a robe for it, and a great deal of singing.

Then Hierophant Mo Rui takes you down to the lowest catacomb, where no lantern burns, and shows you what it was for. There's a crack in the floor of the world. It runs down into blackness, all the way to the Sealed Throne, or so they say. Up it, very faintly, comes a sound like breathing.

"The Sovereign sleeps under the seal," she whispers, and kneels down at the edge. Her face is wet. "It's the oldest hunger there is, and the seal is failing. When it breaks, whoever stands nearest to the mouth will become its voice. But it can only speak through someone who's hungry in the same way."

She looks up at you.

"That's what the boy was for," she says. "It's what all of it was for. We didn't call down a god. We called down a throat."]]
M.SILENCE = [[You say nothing.

For three days you say nothing at all. You had good reasons: you don't know where you are, and everything you might say would show it. You sit on the black altar among the red lanterns, and the cult argues in whispers about what it means. Is the god angry? Is it sleeping? Is it testing us?

Hierophant Mo Rui decides it. A silent god, she announces, is a hungry one.

On the third night they bring you the chained girl who sweeps the steps, Lian, the herb-picker from Ashfall Village, and with her a village boy of eight with a garland of white flowers on his head. They sit them down on the altar steps side by side. It is explained to you, with great respect, that a Vessel feeds on the spark of Qi that people are born with; that it goes in through the palm; that it doesn't kill them; and that they aren't quite anybody, afterwards.

Three hundred people in red hold their breath, waiting for you to put out your hand.]]

-- ═════════════════════════════════════ the war
M.WAR = [[You said that you would take every throne but one, and you meant it, and this is what it looks like.

Your armies march under a red lantern on a black field. It isn't a quarrel, and nobody pretends it is. The mortal kingdoms have grain, iron, roads and eleven million people, each with a spark in them. The Hunger wants the lot. Where a city opens its gates it is taxed. Where it doesn't, there isn't a city.

At Five Rivers Pass the righteous sects finally stop arguing with each other and stand together against you: every sect in the south, ten thousand swords on a narrow mountain road, white robes in the dawn. If they break, there's nothing behind them but farms.

Your generals want a massacre. They have the high ground, and they're very sure.

Your spies, who came back at midnight, say something else. The alliance is frightened. It would accept terms.]]
M.WAR1 = [[The first of them is called Heshan Gate, and it doesn't open.

It is a small kingdom, as kingdoms go: one river, one wall, one stubborn old queen. You have sent her the usual letter. She has sent it back with the spelling corrected.

So this is where it stops being a map. There are ladders. There is oil. There are four thousand people on the wall, and most of them were bakers on Monday, and above the gate, in armour that belonged to somebody bigger, stands the queen's champion, who has asked for you by name.

Behind that wall is the grain for your whole winter. If you can't take it, then your army starves here, and you'll be found by the people whose brothers you brought. Nobody has explained to you what happens to a god who loses. You find that you know.]]
M.WAR2 = [[After the wall comes the harvest.

Your army moves through the river kingdoms like weather. Granaries, foundries, horse-fairs: the quartermasters go in front with lists. Whatever is on the list is taken, and what's left is burned, so that nobody can come back to it. You signed the lists. You had to have some of the words explained.

On the ninth day the last three kings put everything they have left into one valley. It isn't an army. It's two armies and a great many people with nowhere to go, and they have found a cultivator to lead them, somebody who walked down off a mountain when the smoke got high enough to see.

They've dug in round the last full granary in the south. Your generals are looking at you.]]
function M.warriors(name, what) return { fatal = true, name = name, realm = 0, what = what } end

function M.install(STEPS)
	local function set(id, t) local s = STEPS[id]; if s then s.logText = t; s.desc = "" end end
	set("dm_rite", M.RITE); set("dm_p_silence", M.SILENCE); set("dm_war", M.WAR)
	for id, list in pairs(M.HERE) do
		local s = STEPS[id]
		if s then s.instants = {}; for _, x in ipairs(list) do table.insert(s.instants, x == "BOY" and M.BOY or x) end end
	end
	local function each(id, fn) for _, x in ipairs(STEPS[id] and STEPS[id].choices or {}) do fn(x) end end
	each("dm_wake", function(x)
		if x.flag == "o_dm_vessel" then x.desc = "Give them a command, any command. \"Stand up,\" you say, because it's the only one that you can think of. Three hundred people stand up."
		elseif x.flag == "o_dm_listen" then x.title, x.desc = "\"Tell me what you believe the Hunger is.\"", "You make it sound like a test. The Hierophant bows her head, pleased, and begins at the beginning."
		elseif x.flag == "o_dm_fled" then x.title, x.desc = "Knock down the nearest acolyte and run", "Whatever this is, you want no part of it. There's a stair. It goes up. That's all you need to know about it."
		elseif x.flag == "o_dm_silent" then x.desc = "You don't know enough to lie. So you look at them, one after another, until they look down. They take it for a sermon." end end)
	local as = STEPS.dm_ascend
	if as then as.logText = M.ASCEND; as.desc = ""
		as.before = function(G) local f = F(G); return (f.o_dm_ate_lian and M.LIANED) or (f.dm_garland and M.GARLAND) or M.RITED end end
	each("dm_rite", function(x)
		if x.flag == "o_dm_rite" then x.title, x.desc = "Perform the rite: draw out the boy's spark", "You hold out your hand."
		elseif x.flag == "o_dm_faked" then x.desc = "You close your hand over his, and shout, and kick over a lamp. In the smoke you cut the cord and push him at the servants' stair. Nobody checks a god's work. Lian, sweeping there, takes his hand without a word, and then she looks back at you, and jerks her head: come on."
			local g = x.gate; x.gate = function(G) return not F(G).o_dm_slipped and (not g or g(G)) end; x.hidden = true
		elseif x.flag == "o_dm_coup" then x.desc = "You cut the cord first. Then you turn round, with the knife still in your hand. This cult has one god too many, and she is the only one of you who chose it." end end)
	if STEPS.dm_rite then table.insert(STEPS.dm_rite.choices, c("Fake it, and let the boy slip away", "You close your hand over his, and shout, and kick over a lamp. In the smoke you cut the cord, and the boy runs. It would have worked. But she has been watching your hands ever since you asked a lamp-boy what breathing was. \"Oh, my dear,\" says Mo Rui, quite sadly, and somebody takes hold of your arms. The boy, at least, gets away. They have only got the one cage free.", "dm_heretic", 8, "o_dm_faked_caught",
		{ gate = function(G) return F(G).o_dm_slipped == true end, hidden = true })) end
	each("dm_heretic", function(x)
		if x.flag == "o_dm_lian" then x.desc = "The rusted bar goes. You go out along the chain, hand over hand, above the well, and you come back for her."
		elseif x.flag == "o_dm_submit" then x.desc = "You say the words. You mean to live. Lian turns her face away, and the Hierophant herself unlocks the door, and straightens your collar."
		elseif x.flag == "o_dm_ate_lian" then x.title, x.desc = "Take Lian's spark to break the cage", "With what is in her you'd be strong enough. She said it herself. She was meant for you." end end)
	each("dm_p_silence", function(x)
		if x.leadsTo == "dm_ascend" then x.title, x.desc, x.flag = "Hold out your hand, and take what they're offering", "It's the first thing you have done in three days. They sob with relief.", "dm_garland" end end)
	for _, id in ipairs({ "dm_doctrine", "dm_vessel", "dm_rite" }) do local s = STEPS[id]; if s then s.memory = function(G) local f = F(G); if not f.o_dm_slipped or f.slip_from == id then return nil end; f.slip_at = f.slip_at or id; return f.slip_at == id and SLIP or nil end end end
	-- the war: everything hard is a fight, for everyone. HARD adds two battles on the way, and a lost battle ends the life
	local function hard(G) return F(G).hard == true end
	each("dm_war", function(x)
		if x.flag == "o_dm_massacre" then x.desc = "No terms. You take the pass, and the road, and everything that was behind it. It's a total victory. You walk back over it afterwards, because somebody should."; x.fight = M.warriors("The Sword-Marshal of the Alliance", "the pass")
		elseif x.flag == "o_dm_duel" then x.desc = "You go down the hill by yourself, with a lantern, in the hour before dawn. They have a champion. They hadn't expected to need him so soon. The winner takes the war."; x.fight = M.warriors("The Champion of Ten Thousand Swords", "the duel")
		elseif x.realmGen or tostring(x.title):find("^Settle it with") then x.fight = M.warriors("The Champion of Ten Thousand Swords", "the pass")
		elseif x.flag == "o_dm_terms" then x.desc = "They'll kneel, and keep their swords, and the farms behind them will pay their tax in grain and not in people. Your generals don't speak to you for a week. It turns out that you can live with that."
			end end)
	if STEPS.dm_war and STEPS.dm_lord then
		local function battle(id, title, loc, text, to, ch)
			STEPS[id] = { id = id, title = title, branchName = title, logTitle = title, location = loc, desc = "", logText = text, origin = "demon", saga = "The Red Lantern", choices = ch, bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, noPlace = true, ownRoads = true, hard = true }
		end
		battle("dm_hw1", "The Wall at Heshan Gate", "heshan_gate_war", M.WAR1, "dm_hw2", {
			c("Take the wall by storm", "You go up the first ladder yourself. After that they have to follow you.", "dm_hw2", -12, "o_hw_storm", { fight = M.warriors("The Queen's Champion", "the wall"), fx = { stones = 14 } }),
			c("Answer the champion, alone, in front of both armies", "If the champion falls then the gate opens. She gives her word, and you find that you believe her.", "dm_hw2", -4, "o_hw_answer", { fight = M.warriors("The Queen's Champion", "the wall"), fx = { stones = 8, insight = 4 } }),
			c("Poison the river above the city", "It is quick, and it's quiet, and there's one old guard at the weir who sees what you are carrying.", "dm_hw2", -25, "o_hw_river", { fight = M.warriors("The Warden of the Weir", "the river"), fx = { stones = 18 } }),
			c("Starve for a month, and let them talk to you", "It costs you a third of the army's food, and all of its patience. In the end the queen comes out in person, with a list of conditions. They are quite reasonable.", "dm_hw2", 4, "o_hw_wait", { fx = { stones = -10, insight = 5 } }) })
		battle("dm_hw2", "The Last Full Granary", "river_kingdoms_war", M.WAR2, "dm_war", {
			c("Wipe them out, and take the granary", "It was always going to be this. You had just thought that it'd be further away from you when it happened.", "dm_war", -20, "o_hw_wipe", { fight = M.warriors("The Hermit Who Came Down", "the granary"), fx = { stones = 26, herbs = 3 } }),
			c("Break the cultivator, and leave the rest", "Without somebody to stand behind, they'll run. You leave the road open behind them, so that they can.", "dm_war", -8, "o_hw_break", { fight = M.warriors("The Hermit Who Came Down", "the granary"), fx = { stones = 16 } }),
			c("Drink the valley dry from where you stand", "You open the Hunger as wide as it will go. Ten thousand sparks. One of them stands up, and starts to walk toward you against the pull.", "dm_war", -35, "o_hw_drink", { fight = M.warriors("The Hermit Who Came Down", "the granary"), fx = { qi = 0.9, story = 0.02 } }),
			c("Take half of the grain, and go round", "\"Half?\" say your generals. \"They'll need something to eat while they're hating us,\" you say.", "dm_war", 5, "o_hw_half", { fx = { stones = 8, karma = 2 } }) })
		each("dm_lord", function(x) if x.flag == "o_dm_conquest" then
			x.desc = "Every throne but one. You put your finger on the map, on the mortal kingdoms, and tell them that you want all of it: the grain, the iron, the roads, the people. Nobody asks you why."
			x.leadsTo = "dm_march" end end)
		STEPS.dm_march = { id = "dm_march", title = "The Red Banner Goes Up", branchName = "The Red Banner Goes Up", location = "red_banner_war", desc = "", logText = "The drums begin.", choices = {}, bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, origin = "demon", saga = "The Red Lantern",
			route = function(G) return hard(G) and "dm_hw1" or "dm_war" end }
	end
	return true
end
return M
