-- XianSense (v28 part 57): nothing on the screen that doesn't belong in the scene.
--   1. HERE AND NOW: small things you can do in the kind of place you are in. Each happens once in a life, says what came of it, and never moves the story on.
--   2. the sweep: choices that were only there to fill the page ("Pray at the roadside shrine" in the middle of a trial) are taken out again.
--      A chapter keeps its written roads. Where there is only one road, you still get to choose HOW you walk it.
local RS = game:GetService("ReplicatedStorage")
local M = {}
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end
local function i(id, title, card, scene, fx, tag) return { id = "hn_" .. id, title = title, text = card, scene = scene, fx = fx, need = 0, tag = tag, here = true } end

M.HERE = {
quiet = {},          -- part 68: a place with nothing to buy and nobody to ask. It has its own written spots (XianSpots.AT), or only your thoughts
town = {
	i("t1", "Buy a bun from the first stall you see", "You can smell it from here.", "It's pork, or it was once. The woman tells you the news with it, for nothing: the price of rice, whose son has gone for a soldier, which well not to use. You leave knowing the town a little.", { hp = 1, insight = 2 }, "knowledge"),
	i("t2", "Sit where the old people sit", "Every town has a wall like this one, in the sun.", "They look you over. After a while one of them moves up. They're arguing about a flood that was before you were born, in either world, and by the end of it you've got an opinion.", { insight = 4 }, "knowledge"),
	i("t3", "Look for work for an hour", "Somebody always needs something lifted.", "You carry eleven sacks up a stair for a grain merchant who counts them twice. He counts the stones into your hand twice as well.", { stones = 3, body = 1 }, "order"),
	i("t4", "Read the notice board", "Half of it is lost cats.", "Lost cats, a wedding, a reward for a man with a scar, and a warning about the north road that has been pasted over with an advertisement for boots. You peel the boots back, and read the warning twice.", { insight = 5 }, "knowledge"),
	i("t5", "Give your seat by the fire to somebody colder", "It's a small thing. It's a cold night.", "She doesn't thank you; her teeth are chattering too hard. A bit later a bowl turns up in front of you that you didn't order.", { karma = 4, hp = 1 }, "mercy"),
	i("t6", "Haggle for a bundle of dried herbs", "He says that they are rare. They are not all rare.", "It takes half an hour, and you both enjoy it. He throws in the good one at the end, wrapped up small, as if he were hoping that you wouldn't notice.", { herbs = 2, stones = -1 }, "guile"),
	i("t7", "Sharpen your weapon at the smith's wheel", "The smith watches you do it, and winces.", "\"No,\" says the smith, and takes your hands and moves them. After that it sings. You practise until the light goes.", { mastery = 4 }, "order"),
},
temple = {
	i("p1", "Sweep the step", "The broom is just standing there.", "It takes longer than you'd think. By the time you've finished you have stopped rehearsing what you were going to say, and you can hear the bell properly.", { insight = 5 }, "control"),
	i("p2", "Light a stick of incense for somebody at home", "You don't know if it reaches that far.", "You say the name out loud. It sounds odd, here. The smoke goes straight up, as if it knew the way.", { karma = 3, insight = 2 }, "bond"),
	i("p3", "Copy one line of the wall into your sleeve", "It has been carved deeper than the rest.", "THE ONE WHO COUNTS THE STEPS HAS NOT YET BEGUN TO CLIMB. You think that it's nonsense until the middle of the night.", { insight = 6 }, "knowledge"),
	i("p4", "Breathe with the bell", "It rings for a long time after it has stopped.", "In as it's struck, out as it fades. By the ninth stroke, something under your ribs has begun to ring as well.", { qi = 0.4 }, "control"),
	i("p5", "Drink from the stone basin", "The water comes from higher up.", "It's so cold that it hurts. Whatever was wrong with your shoulder isn't, any more.", { hp = 1, qi = 0.15 }, "wild"),
	i("p6", "Hold the lowest stance you know until you shake", "The flagstones have two hollows in them, worn by feet.", "You put your feet where the others put theirs. Somebody has stood here for a hundred years, one at a time. You last a good deal longer than you did a month ago.", { body = 1, mastery = 2 }, "control"),
},
wild = {
	i("w1", "Pick what grows in the shade of the big stones", "The good ones never grow in the open.", "Three that you know, and one that you don't. You leave that one, and mark where it was.", { herbs = 3 }, "wild"),
	i("w2", "Follow a set of tracks, a little way", "Something heavy. Something in no hurry.", "They go round you in a circle, twice, and end on a rock above the place where you slept. You sit on the rock for a while. You see why it chose it.", { insight = 5 }, "wild"),
	i("w3", "Wash in the stream", "It comes straight off the snow.", "You make a noise that you would rather nobody had heard. Afterwards you're warm to the bone, and awake for what feels like the first time in days.", { hp = 1, body = 1 }, "wild"),
	i("w4", "Sit very still until the birds come back", "They stopped when you came.", "It takes most of an hour. When they start again, one after another, the Qi comes with them; it had been holding its breath too.", { qi = 0.4 }, "control"),
	i("w5", "Free the hare from the snare", "It isn't your snare. It isn't your hare.", "It kicks you, twice, for your trouble. You leave a stone on the peg for whoever set it, because they have to eat as well.", { karma = 4, stones = -1 }, "mercy"),
	i("w6", "Practise your strokes on a dead tree", "It has been struck by lightning already. It won't mind.", "A hundred on the left. A hundred on the right. On the last of them the tree comes down, slowly, and you find that you had known which way it would fall.", { mastery = 5 }, "order"),
	i("w7", "Climb up and look at where you are going", "The map is one thing.", "There's the road, and the river that the map had on the wrong side. And smoke, a long way off, where it says that nobody lives.", { insight = 4 }, "knowledge"),
},
ruin = {
	i("r1", "Dig where the floor sounds hollow", "It's under the third flagstone.", "A jar, sealed with wax. Somebody meant to come back for it. Inside are spirit stones wrapped in a child's shirt. You put the shirt back.", { stones = 5 }, "guile"),
	i("r2", "Read what is scratched low down on the wall", "Whoever wrote it was sitting on the floor.", "Forty-one marks, in fives. Then a sentence: THE WATER IS GOOD IF YOU WAIT. They must have got out, you think, if they had time to be helpful.", { insight = 5 }, "knowledge"),
	i("r3", "Prop up the last standing arch", "It has held this long by itself.", "You wedge it with a beam. It groans, and settles. A little dust comes down on your hair, like a blessing from someone who's out of practice.", { karma = 3, body = 1 }, "order"),
	i("r4", "Breathe in what is left of the old formation", "It's faint. It is still trying.", "There's one line still lit, no thicker than a thread, going round and round a room with no roof. You sit in the middle of it. It has had nobody to look after for a very long time.", { qi = 0.5 }, "knowledge"),
	i("r5", "Pick up the broken blade and learn how it broke", "Clean through, a hand above the guard.", "It met something harder, held wrong. You try the swing yourself, slowly, until you find the place where the mistake was. You won't make that one.", { mastery = 5 }, "knowledge"),
	i("r6", "Say something for whoever lived here", "There ought to be somebody to do it.", "You don't know any of the names, so you just list what they left: a comb, a pot, half a game of pebbles. It takes some time. It seems polite to do it properly.", { karma = 4, insight = 2 }, "mercy"),
},
war = {
	i("x1", "Carry water along the line", "Nobody has thought to.", "By the end of it they are all calling you by some other soldier's name. You don't correct them. He sounds as if he had been well liked.", { karma = 4, hp = 1 }, "mercy"),
	i("x2", "Go through the abandoned packs", "Their owners left in a hurry, one way or another.", "Dried meat, a flute, a letter that you don't read. And, sewn into a hem, somebody's savings. War is full of people who were going to do something afterwards.", { stones = 5, karma = -3 }, "guile"),
	i("x3", "Spar with a veteran who has nothing better to do", "She has one good arm.", "She puts you on your back four times with it. \"You look at my hand,\" she says. \"Look at my hip.\" The fifth time you look at her hip.", { mastery = 6 }, "order"),
	i("x4", "Count their fires", "Then count the ones with nobody at them.", "One in three. They want you to think that there are more of them than there are. You lie in the grass and feel rather better about the morning.", { insight = 5 }, "knowledge"),
	i("x5", "Mend your armour while there's light", "The strap has been going for a week.", "You do the strap, and then the one beside it, and then somebody hands you theirs. It's the quietest hour that you've had in a long time.", { hp = 1, body = 1 }, "order"),
},
throne = {
	i("k1", "Watch who doesn't bow", "Everyone looks at the ones who do.", "There are three of them. One is too proud, and one's too old. The third has his hand on something under his coat, and when he sees you looking he goes away.", { insight = 6 }, "knowledge"),
	i("k2", "Talk to the person who trims the lamps", "Nobody ever does.", "They've been in every room, and nobody has ever lowered their voice. It takes them some time to believe that you're really asking.", { insight = 5, karma = 2 }, "bond"),
	i("k3", "Accept the gift that they put in front of you", "Refusing would be an insult. That is why it's a gift.", "Stones, in a lacquered box, and a card with a great many titles on it and nothing that you could call a reason. You keep the card as well. One day you'll want to know what it was that you were being paid for.", { stones = 7 }, "guile"),
	i("k4", "Feel out the seal under the floor", "Places like this are always built on something.", "It's down there, as wide as the hall, and somebody has let it wear thin at one edge. You stand on the thin place for a while. It comes up through your shoes.", { qi = 0.5, insight = 2 }, "knowledge"),
	i("k5", "Stand quite still, and let them wonder", "It's the cheapest kind of power there is.", "You count your breaths. By sixty, two of them have started to explain themselves to you. You hadn't asked them anything.", { insight = 4, karma = -2 }, "dominion"),
},
archive = {
	i("a1", "Put a misplaced book back", "It has been in the wrong place for a very long time.", "It slides home with a sound like someone sighing. A lamp comes on, two shelves down, over a page that you'd have walked straight past.", { insight = 7 }, "order"),
	i("a2", "Read the margins, not the text", "Someone has been arguing with this book.", "NO, it says. NO. NO. And then, forty pages on, in the same hand but a good deal older: OH.", { insight = 6 }, "knowledge"),
	i("a3", "Learn one diagram by heart", "It's of a meridian you hadn't known that you had.", "You shut your eyes and trace it, on the inside. You get it wrong. You get it wrong again. Then something opens, about as wide as a straw, and warm.", { qi = 0.5 }, "knowledge"),
	i("a4", "Ask a small question out loud", "It is a library. It might be listening.", "Nothing answers. But when you turn round there's a stool where there wasn't one, and on the stool there is a cup of tea. It's exactly how you like it. You try not to think about that.", { hp = 1, insight = 3 }, "truth"),
	i("a5", "Copy out the fighting manual's shortest page", "It has got one line on it.", "DO NOT BE THERE. You laugh. Then you spend an hour between the shelves working out how, and it's the best hour's training you have ever had.", { mastery = 6 }, "knowledge"),
},
road = {
	i("d1", "Help to get a cart out of the mud", "It's in up to the axle, and so is the driver.", "It comes out all at once, and you sit down in the place where it was. He gives you a lift as far as his turning, and a stone that he can't really spare.", { karma = 4, stones = 1 }, "mercy"),
	i("d2", "Share a fire with whoever is already there", "It's how people do it here. You've been learning.", "You bring the wood, they bring the pot. Nobody gives a name. You get two good stories out of it, and a warning about the bridge.", { insight = 4, hp = 1 }, "bond"),
	i("d3", "Walk the next mile with your breath held low", "In for eight. Hold for eight. Let go of seven.", "You lose count, and find it again, and somewhere in there the walking and the breathing turn into one thing. You've gone three miles.", { qi = 0.4 }, "control"),
	i("d4", "Pick up the things that others have thrown away", "The road is paved with what people decided they didn't need.", "A good strap. A pan. A pouch, kicked under the hedge, that wasn't thrown away at all; you ask up and down the line until dark, and nobody claims it.", { stones = 4 }, "guile"),
	i("d5", "Ask somebody coming the other way what is ahead", "They've just been where you're going.", "\"Weather,\" they say. Then they look at you properly, and tell you the rest of it.", { insight = 5 }, "knowledge"),
	i("d6", "Carry your pack on one shoulder, then the other", "It's a long road. You might as well be stronger at the end of it.", "By noon you hate the pack. By evening you've forgotten that it's there. That was the point.", { body = 1 }, "order"),
},
cave = {
	i("c1", "Put out your light and wait", "Your eyes will find something. They always do.", "It takes a long time. Then there are veins in the rock, blue and very faint, going down. You could have walked past them with a lamp for ever.", { insight = 5, qi = 0.2 }, "control"),
	i("c2", "Chip a crystal out of the wall", "Only one. Only a small one.", "It comes away with a note like a glass being tapped. All the others answer. You stand and listen until it's over, and then you put the stone in your pocket very gently.", { stones = 5 }, "guile"),
	i("c3", "Drink from the drip", "One drop at a time, into your hand.", "It has been coming down through the mountain since before there were people, and it tastes of absolutely nothing. You have never tasted nothing before. It clears your head like a slap.", { hp = 1, insight = 3 }, "wild"),
	i("c4", "Learn the shape of the place with your hands", "One day you may need to leave it in the dark.", "Eleven paces, a step down, a low place, a draught on the left. You do it again with your eyes shut, and then you do it running.", { body = 1, mastery = 2 }, "knowledge"),
	i("c5", "Sit where the Qi pools", "It runs downhill, like water, and this is the bottom.", "It's cold, and thick, and rather old. It has been a long time since anybody took any. It climbs into your lap like a cat.", { qi = 0.6 }, "wild"),
},
between = {
	i("b1", "Remember something ordinary", "Hold on to it. This place takes the edges off things.", "The sound of the fridge at night. The third stair, the one that creaks. You go through the flat in your head, room by room, touching things, and when you come out of the front door you're quite solid again.", { insight = 5, hp = 1 }, "truth"),
	i("b2", "Let your breath go out, and see how far", "There isn't any wall here for it to stop at.", "It goes a very long way. When it comes back it has got something else in it, clean and strange. You keep it.", { qi = 0.6 }, "control"),
	i("b3", "Look at your own hands until they look like yours", "They haven't, for a while.", "There's the scar from the tin. There's the callus from the sword. One from each life. They seem to get on with each other all right.", { insight = 5 }, "truth"),
	i("b4", "Leave a mark, in case you come this way again", "There's nothing to make it on. You find a way.", "You press your thumb against nothing, and think of your name, and when you take it away there's a small warm place in the air. It's still there when you look back.", { mastery = 3, insight = 2 }, "order"),
},
}
M.PATH = {
beast = {
	i("pb1", "Mark this ground as yours", "Claw, scent and will.", "You go all the way round it. Something that had been thinking of coming closer thinks again. You sleep, that night, like a thing that owns its bed.", { qi = 0.4, hp = 1 }, "wild"),
	i("pb2", "Listen with the other ears", "You have better ones, if you let yourself use them.", "Forty heartbeats. One of them is slower than it ought to be, and it's lying. You don't know yet about what.", { insight = 5 }, "wild"),
	i("pb3", "Run, for no reason", "It has been days.", "You go until there's nothing in your head but the next stride. When you stop you're further from people than you had meant to be, and grinning.", { body = 1, qi = 0.2 }, "wild") },
demon = {
	i("pd1", "Hold the hunger down for an hour", "It's right there. So is everybody else.", "You sit on your hands, in the end, quite literally. It passes over you like weather. It'll be back. But it knows now that you can do that.", { insight = 5, karma = 4 }, "control"),
	i("pd2", "Drink the anger out of a quarrel nearby", "They'd be better off without it. So you tell yourself.", "It tastes of pepper. The two of them stop, and look at each other, and can't remember how it started. Then they shake hands. You're not sure what to do with how you feel about that.", { qi = 0.5 }, "hunger"),
	i("pd3", "Sharpen your shadow", "It has got ahead of you today.", "You make it do the forms with you, a half-beat behind, until it stops cheating. It's sulking by the end. It is also very good.", { mastery = 5 }, "pact") },
human = {
	i("ph1", "Mend something that isn't yours", "A hinge. A strap. A child's kite.", "Nobody asked you to. It takes a quarter of an hour, and you do it badly the first time. You leave it where it was, and go, before anyone can make a fuss.", { karma = 4, insight = 2 }, "mercy"),
	i("ph2", "Write the day down", "You've started to forget which world some of it was in.", "You put down three things that you learned, and one that you got wrong. It's surprising how often the one is more useful than the three.", { insight = 5 }, "knowledge"),
	i("ph3", "Do the first form again, slowly, as if you had never seen it", "The masters all say so. It's very annoying of them.", "You find a mistake in it that you've been making for a year. You find that it was the only thing holding up another mistake. It's a long evening. You move differently at the end of it.", { mastery = 5 }, "order") },
hybrid = {
	i("py1", "Let both halves of you answer at once", "Usually they take turns. Usually they interrupt.", "For one breath nothing in you argues. It's so quiet that you laugh out loud, and that sets them off again. But you both heard it.", { harmony = 1, qi = 0.3 }, "harmony"),
	i("py2", "Ask your other blood what it wants", "You've been telling it what it can't have.", "It turns out to be something small: raw meat, or a window open, or to be called by its own name once. You can manage that.", { harmony = 1, insight = 3 }, "harmony"),
	i("py3", "Show a stranger both of your faces", "You choose the stranger carefully.", "They look for a good long time. \"My cousin's like that,\" they say, and go back to their soup.", { insight = 5, karma = 2 }, "truth") },
architect = {
	i("pa1", "Move one stone by the width of a finger", "It has been bothering you since you got here.", "Everything sits a little easier. A door that's stuck for years swings open by itself, and somebody inside says a word that you hadn't heard before.", { qi = 0.4, insight = 2 }, "order"),
	i("pa2", "Find out what is holding this place up", "It's hardly ever what they think.", "It's one beam, and a habit. The beam is sound. You make a note about the habit.", { insight = 6 }, "knowledge"),
	i("pa3", "Draw a line that keeps the rain off", "Four strokes, for whoever is standing in it.", "It stops at the edge of them. People come and stand inside, one at a time, pretending that they were going that way.", { karma = 4, insight = 2 }, "mercy") },
weaver = {
	i("pw1", "Look at the threads here, and don't touch", "You promised yourself that you'd only look.", "Short, short, long. Two that ought to cross and don't. You fold your hands together, hard, and look until you understand why somebody left them like that.", { insight = 6 }, "knowledge"),
	i("pw2", "Tie two people together, by an inch", "They'd like each other. They sit back to back every day.", "One of them drops a spoon. The other one picks it up. You're out of the door by then, feeling extremely pleased with yourself.", { karma = 4, qi = 0.2 }, "bond"),
	i("pw3", "Tidy your own thread", "It has got quite a few knots in it.", "You undo the small ones. You leave the big one. You know by now what that is holding.", { qi = 0.5 }, "control") },
none = {
	i("pn1", "Be nobody, for an hour", "It's a talent. Few people have it.", "You stand in the middle of everything, and nobody sees you, and you see all of it. You've begun to think that this is what Xian gave you.", { insight = 5 }, "truth"),
	i("pn2", "Do the job in front of you", "There's always one.", "You do it, and then the one behind it. At the end somebody gives you a stone and calls you by the wrong name. It will do.", { stones = 3, body = 1 }, "order"),
	i("pn3", "Sit down and breathe, root or no root", "They all said that you couldn't.", "In for eight. It comes in thin, and it comes in from nowhere special, and it stays. You don't tell anybody. You just do it again tomorrow.", { qi = 0.4 }, "control") },
}
-- scenes in which nobody stops for a bun
local TENSE = { "chained", "in a cage", "the cage", "bound to", "blade at", "sword at your", "arrow", "ambush", "is dying", "are dying", "screams", "screaming", "you run", "is on fire", "burning", "attacks", "lunges", "charges at", "your blood", "funeral", "is dead", "are dead", "corpse", "body lies", "what do you do?", "its side is torn" }
local SEALED = { archivists_threshold = true, threshold_between = false }
function M.calm(step)
	if step._calm == nil then
		local t = (tostring(step.logText or "") .. " " .. tostring(step.desc or "")):lower(); local ok = true
		for _, w in ipairs(TENSE) do if t:find(w, 1, true) then ok = false; break end end
		if step.ending or step.crossroads or step.wound or step.npcFight then ok = false end
		step._calm = ok
	end
	return step._calm
end
-- one small thing (two in a town square or any other hub), never the same one twice in a life
function M.here(G, step, kind, place)
	G.flags = type(G.flags) == "table" and G.flags or {}
	local seen = type(G.flags.hereSeen) == "table" and G.flags.hereSeen or {}; G.flags.hereSeen = seen
	local out = {}
	local lists = { M.HERE[place] or M.HERE.wild, M.PATH[kind] or M.PATH.none }
	for _, l in ipairs(lists) do for _, x in ipairs(l) do if seen[x.id] == step.id then table.insert(out, x) end end end
	local spots = {}          -- part 61: places to walk to, people to talk to, things to think about
	do local ok, r = pcall(function() return require(RS:WaitForChild("XianSpots", 10)).here(G, step, place, M.calm(step)) end); if ok then spots = r else warn("XianSpots: " .. tostring(r)) end end
	local had = #out > 0
	for i, x in ipairs(spots) do table.insert(out, i, x) end
	if had or not M.calm(step) then return out end
	local h = hash(tostring(step.id))
	if not step.isHub and (#spots > 1 or h % 5 >= (#spots > 0 and 1 or 3)) then return out end
	local function take(l) for j = 0, #l - 1 do local x = l[(h + j) % #l + 1]; if not seen[x.id] then seen[x.id] = step.id; table.insert(out, x); return true end end end
	if step.isHub then take(lists[1]); take(lists[2]) elseif (h // 5) % 3 == 0 then if not take(lists[2]) then take(lists[1]) end else take(lists[1]) end
	return out
end
-- the small line under a "here and now" card: what it gives, in the player's words
function M.gives(x)
	if x.gives then return x.gives end
	if x.go then return nil end
	local t, fx = {}, x.fx or {}
	if (fx.stones or 0) > 0 then table.insert(t, "Spirit Stones") end; if fx.qi then table.insert(t, "Qi") end; if fx.herbs then table.insert(t, "herbs") end; if fx.insight then table.insert(t, "Insight") end
	if fx.hp then table.insert(t, "heals you") end; if fx.body then table.insert(t, "a stronger body") end; if fx.mastery then table.insert(t, "weapon mastery") end; if fx.harmony then table.insert(t, "harmony") end; if fx.rolls then table.insert(t, "a free roll") end
	return #t > 0 and table.concat(t, ", ") or nil
end

-- ═════════════════════════════════════ 2. the sweep
M.HOW = {          -- how you walk a road, when there is only the one. True in any scene.
	{ { "Go gently", "There's no hurry in the world that is worth treading on somebody.", 3 }, { "Go on, and keep your word", "You said that you would. It turns out that is most of it.", 3 }, { "Go on, and look after whoever is with you", "Even if, just now, that is only you.", 4 }, { "Go on, and hope for the best of people", "You've been wrong before. You'd rather be wrong this way.", 4 }, { "Stop, and say thank you to somebody first", "It takes a moment. It changes the next hour.", 4 }, { "Go on, and leave things better than you found them", "By an inch, if that's all there is.", 3 } },
	{ { "Take a breath, and think it through", "In for eight. Then you know what to do. You did before, as well.", 0 }, { "Go on, and keep your eyes open", "Whatever this is, you mean to see it coming.", 0 }, { "Say nothing, and go on", "You will know what you think when you've finished thinking it.", 0 }, { "Go slowly", "You have rushed at enough things in two lives.", 0 }, { "Get it over with", "It won't look any better from here tomorrow.", 0 }, { "Go on, and trust your hands", "They have learned more than you have.", 0 } },
	{ { "Go on, and trust nobody", "It's lonely. It's worked so far.", -2 }, { "Go on, and remember who owes you", "You've a good memory for that kind of thing.", -3 }, { "Go on, and let them be afraid of you", "It saves such a lot of talking.", -4 }, { "Go on, whatever it costs", "And whoever it costs. You notice that you thought that.", -4 }, { "Go on, and let nobody see what you feel", "They would only use it.", -1 }, { "Go on, thinking of yourself first", "Somebody has to. Nobody else has offered.", -3 } },
}
M.SAY = {          -- part 71: the same, when somebody is waiting for an answer
	{ { "Say that you don't know, because you don't", "It's out before you can make it sound better. Oddly enough, it helps.", 3 }, { "Let somebody else have the last word", "It doesn't cost you anything. It looks as though they needed it.", 4 }, { "Say something kind, and leave it there", "It isn't an answer. It gets a better look than an answer would have.", 4 } },
	{ { "Say nothing, and see what fills the gap", "Something always does. It's usually the true thing.", 0 }, { "Think about it for longer than is polite", "You get there in the end. The silence has a cough in it by then.", 0 }, { "Only nod", "It can mean almost anything. You leave it to do that.", 0 } },
	{ { "Say as little as you can get away with", "It comes to three words. Two of them were spare.", -1 }, { "Answer a different question", "You do it so smoothly that you nearly miss it yourself.", -2 }, { "Smile, and keep it to yourself", "It'll be worth more later. Things that you haven't said generally are.", -2 } },
}
-- part 75: a good many more of both, so that you don't meet the same one every other week
local MORE = {
	{ { "Go on, and leave it as you found it", "You put something straight on the way out. You don't know who it's for.", 3 }, { "Go first, so that nobody else has to", "It isn't bravery. You'd only have to watch, otherwise.", 4 }, { "Go on, and let somebody lean on you", "They don't say thank you. They don't let go, either.", 4 }, { "Hold the way open for whoever's behind", "It might be nobody. Your arm gets tired. You hold it a bit longer.", 3 }, { "Go on, and don't make anybody ask twice", "It's surprising how much trouble that saves people.", 3 }, { "Go on, and share what's in your pockets", "It comes to a heel of bread and some string. It goes round.", 4 }, { "Go on, and forgive somebody on the way", "You don't tell them. It's just less to carry.", 4 }, { "Go quietly, so as not to frighten anyone", "You've got big, lately. You forget.", 3 } },
	{ { "Tie your bootlace first", "It's come undone. If you're going to fall over, you'd like it to be something else's fault.", 0 }, { "Count to ten, and go", "You get to seven.", 0 }, { "Go on, and see for yourself", "You've been told a lot of things. You're keeping them all in a row until you've had a look.", 0 }, { "Eat something, and then go on", "It's never made anything worse. You've checked.", 0 }, { "Look back once, and go", "It's still there, all of it. You'd just wanted to know what it looked like from this side.", 0 }, { "Go on, one foot and then the other", "It's how you've done all of it, when you think about it.", 0 }, { "Go on, and don't expect anything", "That way it can only be interesting.", 0 }, { "Make up your mind on the way", "It's generally made up already. It only wants walking to.", 0 } },
	{ { "Go on, and keep the best bit to yourself", "Nobody asks. You'd have liked it if somebody had asked.", -2 }, { "Go on, and count the ways out", "There are two. You stand near the better one.", -1 }, { "Go on, and don't thank anybody", "It'd only give them ideas.", -2 }, { "Go on, and let somebody else take the blame", "You don't say that it was them. You only look at them.", -4 }, { "Push past", "There's a noise behind you. You don't turn round to see what you knocked over.", -3 }, { "Go on, with a lie ready", "It's a good one. You're nearly sorry when you don't need it.", -3 }, { "Go on, and be first to whatever's there", "They can have what's left. There generally isn't any.", -3 }, { "Go on, as if you owned the place", "Give it time.", -2 } },
	{ { "Tell them that they've been a help", "They'd been about to apologise. They have to think of something else to do with their face.", 4 }, { "Ask if they've eaten", "It isn't what you were talking about. It turns out to be what they were thinking about.", 4 }, { "Say sorry, whoever's fault it was", "It gets everybody out of the room with their coats on.", 3 }, { "Say that you'll do your share", "You say it before you know how much that is. You'd say it again.", 4 }, { "Thank them for telling you", "It can't have been easy. You see that it wasn't.", 3 }, { "Say it more gently than you'd meant to", "It means just the same. It goes in further.", 3 } },
	{ { "Say \"Hm\"", "It's a good word. There's a lot of room in it.", 0 }, { "Ask them to say it again, slowly", "It's the same, the second time. But you hear what they'd left out.", 0 }, { "Say it back to them, to be sure", "\"Yes,\" they say. They look as if they hadn't known that it was so short.", 0 }, { "Shrug", "You do it with one shoulder. The other one's got the bag on it.", 0 }, { "Say that you'll sleep on it", "You won't sleep. It's just what one says.", 0 }, { "Say what you see, and nothing else", "It isn't very much. Nobody can argue with it.", 0 } },
	{ { "Tell them what they'd like to hear", "It's quick. They go quite pink. You feel about as tall as a boot.", -2 }, { "Say \"If you say so\"", "It's perfectly polite. It lands like a wet cloth.", -1 }, { "Let them think that you've agreed", "You haven't said so. You'll remember that you haven't said so.", -3 }, { "Ask what's in it for you", "There's a short silence. You leave it lying there, where they can both see it.", -3 }, { "Say that it isn't your trouble", "It may be true. You notice that you've had to say it.", -3 }, { "Look bored", "It's harder work than it looks.", -1 } },
}
for i = 1, 3 do for _, e in ipairs(MORE[i]) do table.insert(M.HOW[i], e) end; for _, e in ipairs(MORE[i + 3]) do table.insert(M.SAY[i], e) end end
local TONEFX = { { insight = 1 }, { insight = 2 }, { qi = 0.05 } }
local function padded(c) return c.filler or c.added or c.mixed or c.woven end
local ALWAYS_OUT = { "gambl", "toss a spirit stone", "wager", "bet " }
-- a personality choice about "the monks" needs some monks
local function present(step, c)
	if not c.pers then return true end
	local who = tostring(c.title):match("the (%a+)") or tostring(c.title):match("your (%a+)")
	if not who then return true end
	local root = who:lower():gsub("folk$", ""):gsub("ies$", "y"):gsub("s$", "")
	return (tostring(step.logText or "") .. " " .. tostring(step.desc or "")):lower():find(root, 1, true) ~= nil
end
function M.sweep(STEPS)
	if M.swept then return M.swept end
	local out, put, chapters, gone = 0, 0, 0, 0
	for id, s in pairs(STEPS) do
		if type(s) == "table" and type(s.choices) == "table" and #s.choices > 0 and not s.crossroads and not s.isVariantNode then
			local real, roads, n = {}, {}, 0
			for _, c in ipairs(s.choices) do
				if type(c) == "table" and not padded(c) then
					if c.leadsTo then roads[c.leadsTo] = true end
					if c.leadsTo and not c.gate and not c.pers and not c.genEntry and not c.hidden and not c.realmGen and not c.realmHard and not c.web then table.insert(real, c); n += 1 end
				end
			end
			if n == 0 then          -- a small side road whose own three choices were marked as added: those are its real ones
				for _, c in ipairs(s.choices) do if type(c) == "table" and c.added and not c.filler and c.leadsTo and not c.gate and n < 3 then c.added = nil; c.sideOwn = true; roads[c.leadsTo] = true; table.insert(real, c); n += 1 end end
			end
			local keep, dropped = {}, 0
			for _, c in ipairs(s.choices) do
				local drop = false
				if type(c) == "table" then
					if padded(c) and n >= 1 then
						drop = c.leadsTo == nil or c.leadsTo == "__return" or roads[c.leadsTo] == true
						if not drop then roads[c.leadsTo] = true end          -- the only way to that place: it stays
					elseif c.pers and not present(s, c) then
						drop = true; gone += 1
					end
				end
				if drop then dropped += 1 else table.insert(keep, c) end
			end
			if n >= 1 and not s.isHub and not s.ending then          -- one road only: choose how you walk it
				local to, only = real[1].leadsTo, true
				for _, c in ipairs(real) do if c.leadsTo ~= to then only = false end end
				if only and n < 3 and (dropped > 0 or s.howOwn) then
					local h, sib = hash(tostring(id)), real[1]
					local start = n == 1 and 0 or 1
					for t = n + 1, 3 do
						local tone = ((h + t) % 3) + 1; local l = (tostring(sib.title):match("^[\"']") and M.SAY or M.HOW)[tone]; local e = s.howOwn and s.howOwn[t - n] or l[(h // 3 + t) % #l + 1]
						if s.howOwn and s.howOwn[t - n] then tone = 1; e = { e[1], e[2], e[3] or 2 } end
						table.insert(keep, { title = e[1], desc = e[2], recap = e[2], karma = e[3], fx = table.clone(TONEFX[tone]), leadsTo = to, how = true, flag = sib.flag, req = sib.req, lockFlag = sib.lockFlag, locksOut = sib.locksOut, major = sib.major, fight = sib.fight, npc = sib.npc })
						put += 1
					end
				end
			end
			if dropped > 0 or s.howOwn then s.choices = keep; out += dropped; chapters += 1 end
		end
	end
	-- a side road nobody turns off onto any more is retired (it stays, so a save standing on it can still walk off it)
	local into, retired = {}, 0
	for _, s in pairs(STEPS) do if type(s) == "table" then
		if s.nextStep then into[s.nextStep] = true end
		for _, c in ipairs(s.choices or {}) do if type(c) == "table" and c.leadsTo then into[c.leadsTo] = true end end
	end end
	for id, s in pairs(STEPS) do if type(s) == "table" and type(id) == "string" and id:match("_way$") and not into[id] then s.retired = true; retired += 1 end end
	M.swept = { out = out, put = put, chapters = chapters, gone = gone }
	return M.swept
end
return M
