-- XianOaths (v28 part 63): two more ways to train Will inside the story, both met on your own road.
--   * EASY POWER: somebody offers you a great deal for very little. Turning it down builds Will. Taking it is real power, and costs Will
--   * YOUR WORD: somebody asks you to promise them something. You may say no. If you say yes, it comes back later, when it's least convenient
-- Every scene is met once in a life. Chapters: wl_tm_<key>, wl_pr_<key> (asked), wl_pr_<key>_due (kept or broken).
-- Saved in G.flags.oaths = { at, turn, open = { key, n, where }, kept, broke, no, took }, and G.flags["oa_" .. key] once a scene has been met
local RS = game:GetService("ReplicatedStorage")
local M = {}
M.EVERY = 7            -- chapters of your own road between one of these and the next
M.DUE = 6              -- chapters before somebody's promise comes back
M.GAIN = { refuse = 5, turn = 3, take = -6, keep = 7, best = 9, broke = -6, honest = 1 }

local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
function M.get(G)
	local f = F(G); if type(f.oaths) ~= "table" then f.oaths = {} end
	local s = f.oaths
	s.at = tonumber(s.at) or -99
	for _, k in ipairs({ "turn", "kept", "broke", "no", "took" }) do s[k] = tonumber(s[k]) or 0 end
	if type(s.open) ~= "table" or not M.BY[s.open.key] then s.open = nil end
	return s
end

-- ═════════════════════════════════════ 1. easy power
-- { key, kinds of place, title, text, { refuse, what comes of it, karma }, { a third way, what comes of it, karma, fx }, { take it, what comes of it, karma, fx } }
M.TEMPT = {
{ "bottle", { "town" }, "Ten Years, Barely Used", [[The stall sells buttons. It has a tray of them, sorted by size. The woman behind it waits until the street's empty, and then she lifts the tray, and there's another tray under it.

There are little glass bottles in this one. Something gold goes slowly round and round in each.

"Ten years," she says, and puts one in your hand. It's as warm as an egg. "Of a man's cultivation. Good clean work, he got up at four. You drink it, and you've got up at four for ten years." She doesn't name a price. "First one's free. They always come back and buy the second."

"Did he sell it to you?"

"He signed," says the button-seller. She has gone back to sorting the big ones from the small ones. "He'd have signed anything, poor man, by the end."

The gold goes round. If you hold it to your ear, you can hear somebody counting breaths.]],
	{ "Give it back, and ask what his name was", "She has to look it up. It takes her a while; nobody has ever asked. You say it over to yourself all the way down the street. Behind you the tray goes back on top, and the buttons rattle.", 6 },
	{ "Buy a button", "\"A button,\" she says. \"One. That's a copper.\" It's a nice one, horn, with a chip out of it. You sew it on that night. Every time you do up your coat you'll remember what else you could've had for a copper.", 2, { insight = 2 } },
	{ "Drink it", "It tastes of early mornings. Ten years go through you in a breath, and you're stronger, and it's real, and it's not yours. You wake at four the next day. You lie there in the dark and wonder who used to.", -10, { qi = 0.9, story = 0.01 } } },
{ "pool", { "wild" }, "The Pool That Likes Voices", [[You find it by the quiet. There's a hollow with a pool in it, as round as a coin, and no bird within a hundred paces.

The Qi's so thick over the water that it has made its own weather. A very small cloud is raining on the far side. You kneel to drink, and the pool speaks, quite politely, in the voice of an old man, and then in a girl's, and then in one that's all gravel. None of them is its own.

*I'd like one,* it says. *I'll fill you to the brim for it. Just one voice. You have so many in there, and there's one that you hardly ever take out.*

You know which one it means before it has finished. She's saying your name up a flight of stairs. The food's getting cold. She isn't even cross.

*You'd still know that you had a mother,* says the pool. *You'd only not know what she sounded like.*]],
	{ "Get up, and go thirsty", "You're half a mile off before you notice that you're saying it out loud, your own name, up the stairs, the way she did. You keep it up until you find a stream. It's a perfectly ordinary stream. It only wants to go downhill.", 5 },
	{ "Sing to it instead", "You give it something you've got plenty of: a jingle for a carpet shop. The pool's delighted. It doesn't fill you to the brim. It fills your bottle. When you look back, the small cloud's humming.", 3, { insight = 2, hp = 1 } },
	{ "Let it have the voice", "It's as good as its word. You come up out of that hollow with more Qi than you've ever carried. That evening you try to remember the thing about the stairs. There's a mouth, moving. Then you walk on.", -8, { qi = 1, story = 0.01 } } },
{ "core", { "temple" }, "While the Old Man Sleeps", [[You only opened the door because you thought that it was the kitchen.

An old monk's sitting on a mat with his back against the wall, and he's asleep. Not meditating. He's snoring. In his lap his hand has come open, and there in the palm of it, plain as a plum, is his golden core.

They take them out to look at, sometimes, the very old ones. You've heard that. It's like taking off a boot. You aren't supposed to nod off in the middle.

It lights the whole room a little. You can see the darns in his robe. It's four hundred years of somebody's patience, and it's about as far from your hand as a cup of tea would be, and nobody has seen you come in.

It would go down like a grape. He'd wake up an old man, that's all. He already is one.]],
	{ "Close his fingers round it, one at a time", "His hand's as dry as paper. On the last finger he stops snoring. He doesn't open his eyes. \"The kitchen,\" says the old man, \"is the next door along,\" and you go out very quietly, and stand in the passage until your knees are right again.", 8 },
	{ "Sit down across from him, and keep watch until he wakes", "It's two hours. Three novices put their heads in, and you look at them, and they go away. He wakes, and looks at his hand, and then at you, for some time. \"Hm,\" he says. He teaches you one breath. It's a very good one.", 6, { insight = 4 } },
	{ "Take it", "You were right: like a grape. You're over the back wall before the snoring stops. It does stop. The whole of the next month you're stronger than you've ever been, and every time you nod off, your hand comes open.", -25, { qi = 1, story = 0.015 } } },
{ "ring", { "ruin" }, "A Hand in the Wall", [[Most of the wall has come down. What's left has a hand sticking out of it.

It isn't bone. It's a good hand, brown and strong, with clean nails, coming out of the stone at the wrist, as though somebody were reaching through from the next room. There's a ring on it. The hand turns over, and spreads its fingers, and waits.

There's writing cut under it. The last three people to stand here seem to have worked it out between them, in different knives. TURN THE RING ONCE, it says, AND NOBODY WILL SAY NO TO YOU AGAIN. Under that, smaller: *it works.* And under that, so faint that you have to put your cheek to the wall: *they can't. that's the trouble. they can't.*

The hand waggles its fingers a little. It's like someone at a counter, wanting to be helpful.]],
	{ "Shake it, and say no thank you", "It's a firm handshake. It seems surprised. When you let go it stays out a moment, and then gives you a small wave. You think that it might be the first no it has had in about a thousand years, and that it didn't altogether mind.", 5 },
	{ "Cut a line of your own under the others", "You think for some time about what to put. In the end you scratch: LEFT IT ALONE. FELT FINE. The hand feels along the letters with one finger, like somebody reading a menu in the dark.", 3, { insight = 3 } },
	{ "Turn the ring", "It turns as if it had been oiled. That day a merchant gives you his purse, smiling, with his eyes quite wet. You get what you like, all week. It's a Thursday when you notice that nobody has told you a joke.", -12, { stones = 14, qi = 0.4 } } },
{ "mist", { "war" }, "What Hangs Over the Field", [[The fighting finished yesterday. Today there's a mist on the field, and it's gold.

You know what it is, once you're standing in it. Every soldier had a little Qi. A spoonful, a cupful. When they've no more use for it, it goes up like breath on a cold morning, and it hangs there for a day or so until the wind comes. Nine hundred people. It's as high as your waist.

One long breath in would do it. It's nobody's any more. In a few hours it'll only be weather.

There's a boy down at the other end, with a lantern, though it's broad day. He's going from one to the next, turning them over. Where he walks, the mist leans towards him a bit. In one place, by the ditch, it leans quite a lot.

He hasn't noticed. He's looking at faces.]],
	{ "Hold your breath, and go and tell him about the ditch", "He looks at you as if you were mad. Then he looks at the mist, and puts down the lantern, and runs. You walk off the field with your lungs bursting. The wind gets up at about noon. You stop to watch it go over.", 8 },
	{ "Open your hands, and walk it all down to the river", "It comes along with you like geese. It takes the whole morning. At the river it goes out over the water by itself, and it's a long time going, and all the reeds bow. You've still got your own spoonful. You had been a bit worried about it.", 7, { insight = 3 } },
	{ "Breathe in", "There's such a lot of it. It's nine hundred breakfasts, and songs, and somebody's bad knee. You're full to the brim. Down by the ditch the boy has stopped, and is turning round and round on the spot with his lantern, as if somebody had just stopped calling him.", -20, { qi = 1, story = 0.015 } } },
{ "chair", { "throne", "town" }, "Three Names", [[The minister has soft shoes and a list. She's giving you the good tea.

"The Treasury," she says, "has pills that it doesn't know what to do with. They were made for an emperor who died before he could be fed them. They'd put a sect elder on her back for a week. I'd think that you could manage them." There are nine, in a box with a silk lining, and even with the lid on they make your teeth hum.

"And what does the Treasury want?"

"Oh," says the minister. "A signature. It's only that it has to be somebody from outside." She turns the list round for you, and holds down the corner with one clean finger. There are three names on it. There's a space next to each one that says WITNESSED BY.

"What did they do?"

"That," she says, "will be on the next page."]],
	{ "Put the brush down, and thank her for the tea", "It really was very good tea. \"You'll be the fourth to say no,\" says the minister. She doesn't sound angry. She sounds like someone who's keeping count, and hoping. You wonder whose side she's on all the way down the stairs.", 7 },
	{ "Learn the three names, and go and find them first", "A clerk, a cook, and a man who paints fans. You get to two of them by dark. The cook gets to the third. By morning there are three empty rooms, and a warm stove, and a fan on the table with a very fair likeness of you on it.", 10, { story = 0.004 } },
	{ "Sign, and take the box", "You've got a nice hand. She blots it for you. The pills are everything that she said, and for nine days you burn like a forge. You never do see the next page. You did ask for it. It's just that you only asked once.", -22, { qi = 1, stones = 6 } } },
{ "page", { "archive" }, "The Page They Cut Out", [["Everybody asks for it in the end," says the under-librarian. They've got ink on one ear. "I thought that I'd save you the time."

It's a single sheet, folded very small. There's a stub in the book on your table where it came from: somebody cut it out with a ruler.

You know the book. Everybody does. It's the slow one. It takes eleven years to get to the end of it, and it has a dull patch in the middle that people make jokes about. "That's how to go round the dull patch," says the under-librarian. "It works. I've seen it work. You'd be done by spring."

"Who cut it out?"

"She did. The author. She was the first to use it." They push their glasses up, and there's ink on that side now too. "There's a note on the back. People don't usually turn it over until after."]],
	{ "Hand it back without unfolding it", "\"Oh,\" they say. They hold it a moment. \"I never know whether to be pleased.\" They've gone a bit pink. You open the book at the dull patch. It's very dull. It's also, you notice, about forty pages in, where all the breathing is.", 5 },
	{ "Read only the back", "*It was in the dull part,* it says, in small neat writing. *Whatever it was that I'd wanted. I've been back to look, but you can only go through it the once.* You fold it up again. You read the dull part very slowly indeed.", 4, { insight = 5 } },
	{ "Learn it", "It works. It's rather brilliant. You go round the dull patch like a cart round a puddle, and come out strong on the far side. There's a sort of draught, afterwards, in about the middle of you. You turn the page over then. People do.", -8, { qi = 0.9, mastery = 40 } } },
{ "kind", { "cave" }, "Something Kind in the Dark", [[You've put your lamp out to save the oil. That's when it sits down next to you.

You can't see it. There's a weight on the rock, and a warmth. It smells like a coat that's been hung near a stove.

*You're tired,* it says.

You are.

*You've been doing all of it by yourself. I've been listening to you come down. You talk when you think that you're alone, did you know?* It isn't mocking you. It's the kindest voice that you've heard in this world. *I could do the hard parts. I'm good at them. You'd just shut your eyes when one was coming, and I'd do it, and then you'd open them. You'd be so strong. You'd never have to be there for any of it.*

It waits. It has moved up a little, so that you can lean on it if you want to.]],
	{ "Say, \"No. But you can sit here a while.\"", "*Oh,* it says. Then: *Nobody has ever said that bit.* You sit there together with your backs against the same rock. Neither of you says much. When you light the lamp there's nothing there, and the stone's still warm.", 7 },
	{ "Ask who does its hard parts", "It's quiet for such a long time that you think it has gone. *Nobody,* it says, *I suppose.* You talk until the oil would've run out anyway. It tells you which of the tunnels goes up.", 6, { insight = 4 } },
	{ "Lean on it, and shut your eyes", "You open them, and it's done, whatever it was. You're a long way from the cave. There's Qi roaring in you like a river, and somebody's blood on your sleeve, black in this light. *See?* it says kindly, from much closer than before. *You didn't have to be there.*", -18, { qi = 1, story = 0.01 } } },
{ "shoes", { "road" }, "Shoes That Know the Way", [[There's a pair of shoes in the middle of the road. They're good ones, grey felt, hardly worn. They're pointing the way that you're going.

A man's sitting on the bank with his bare feet in the grass. "Try them," he says. "Go on. I walked nine thousand miles in those. They do it for you. You put them on, and you can sleep, or read, and they walk, and it all goes in at the soles: every mile's as good as a month on a mat. I got to be stronger than anybody in my province. I never had a blister."

"Then why are you giving them away?"

He looks at his feet. He moves the toes, one after another, as if he were counting them.

"I wanted to go home," says the man. "I've wanted to for about six years. They don't go there." He looks up at you, and he's really very hopeful. "They might for you."]],
	{ "Step over them, and carry on in your own", "Yours have a hole in the left one. You feel every stone for the rest of that day, and you know just where each of them was. When you look back he's still sitting there. He's wriggling his toes.", 4 },
	{ "Help him up, and walk him a mile towards home", "He's very bad at it. He has forgotten how you do corners. By the end of the mile he's got a blister, and he shows it to you with enormous pride. The shoes stay where they are, pointing.", 8, { body = 1 } },
	{ "Put them on", "They fit. You read a whole book that afternoon. The miles come in at the soles like warm water. You get where you were going a day early, and stronger, and they let you off there. This time they do.", -5, { qi = 0.9, stones = 3 } } },
}

-- ═════════════════════════════════════ 2. your word
-- { key, kinds of place, who, what you promise, { title, text, give your word, what comes of it, say that you can't, what comes of it },
--   { title, text, { keep it, what comes of it, karma, fx }, { another way to keep it, what comes of it, karma, fx }, { break it, what comes of it, karma, fx } } }
M.WORD = {
{ "lamp", { "town" }, "Widow Pei", "Light a lamp on the longest night, wherever you are", { "A Lamp for Somebody Else's Son", [[Widow Pei does your washing, and she won't take money for it. She'll only take something else.

"It's my boy," she says, wringing out a sleeve. "He went for a soldier. He's no sense of direction; he once got lost in our own yard, there was a fog. So I ask everybody who's going anywhere. On the longest night, you light a lamp, and you put it where it can be seen from a road. That's all. If there's enough of them, he'll come to one."

"When did he go?"

She hangs up the sleeve, and pulls it straight.

"It'll be thirty-one years," says Widow Pei. "So he'll be a big lad now. Will you?"]],
	"Give your word", "\"There,\" she says, and pats your hand with her wet one. She's already looking past you, at the next person coming in at the gate with their washing.",
	"Tell her that you can't be sure you'd remember", "She thinks about it. \"Well, that's honest,\" says Widow Pei. \"The last one said yes before I'd finished.\" She does your collar twice, as if you had earned it." },
	{ "The Longest Night", [[It's sleeting. You've walked since before it was light, and you've found a dry place, the only one, and got your boots off, and you've just started to be warm.

You count on your fingers. You do it again.

It's tonight.

You've got about a thumb of oil left. It's supposed to last you the week. The road's up there, over the bank, in the wet, and there's nobody on it. There can't be. No one would be out in this. He'd be past fifty.

Your feet have just stopped hurting. The sleet comes down. She'd never know.]],
	{ "Boots on. Up the bank. Light it", "It blows out four times. You end up sitting with your coat round it, and your back to the wind. Towards midnight there's another one, a long way off across the valley, very small. And then, further on, another. You hadn't thought about there being others. You stay until the oil's gone.", 8, { insight = 3 } },
	{ "Light it, and call his name down the road as well", "You never asked what it was. So you shout, \"PEI!\" Nobody comes. A dog barks. But an hour later a carter does come over the bank, soaked through, who'd missed the turning and seen the light. He isn't fifty, and he isn't lost any more. He's got soup.", 10, { hp = 1, body = 1 } },
	{ "Stay where you are. He isn't coming", "He isn't, either. You're quite right. You lie there and listen to the sleet and you're very warm, and it takes you until morning to go to sleep.", -6, { hp = 1 } } } },
{ "letter", { "road" }, "The courier with the broken ankle", "Carry a letter to the next hand, and don't open it", { "The Next Hand", [[The courier's sitting on a milestone with their boot off. The ankle has gone the colour of a plum.

"It's just the one letter," they say. "I'm not asking you to take it all the way. Nobody takes it all the way. You carry it while you're going in the right direction, and then you give it to somebody else who is. That's how it goes. It's been doing it for years." They hold it out. It's as soft as cloth, and it has been sealed, and sealed again on top. "There are two rules. You don't open it. And you don't sell it."

"Has anybody ever?"

"I expect that they've all been asked," says the courier. They put their foot in the ditch water, and shut their eyes. "Will you?"]],
	"Give your word", "It goes inside your shirt. It weighs nothing at all. All that day you keep putting your hand up to see if it's there.",
	"Tell them that you aren't going the right way", "\"No,\" they agree, after they've looked at the sun. \"No, you aren't, are you. Thank you for not taking it.\" You cut them a stick, and it's a good one." },
	{ "What It's Worth", [[The man has bought you dinner. He has been very nice about it. He waited until the pears.

"You're carrying a letter," he says. "Old, soft, two seals. I'm not a thief. If I were, we shouldn't be having pears. I'd like to buy it."

He puts a bag on the table, and then he puts another on top of it. It's more than you've ever seen in one place.

"I don't even want to stop it," he says. "I only want to *read* it. I'd seal it up after. I've been behind that letter for nine years, and it's always just been given to somebody else." There's something wrong with his face, and then you see what it is. He's trying not to beg. "I think that it might be to me."

It's inside your shirt. It's quite warm.]],
	{ "Finish your pear. Say no", "He puts the bags away slowly. \"They all say that,\" says the man. \"All nine of you. You'd think I'd be angry.\" He pays for the pears. In the morning you meet a girl with a mule who's going the right way, and you put it in her hand, and tell her both the rules.", 6, { insight = 3 } },
	{ "Tell him that he could carry it", "He stares at you. \"I'm going the right way?\" You show him on the table, with the salt. It takes some time. He wouldn't be able to open it, of course. He'd have to promise. When you give it to him he holds it as though it were asleep. You've kept your word: it was the next hand.", 10, { story = 0.004 } },
	{ "Take the bags", "He reads it standing up. It's a list of things for somebody's spring cleaning. He turns it over, and there's nothing there. He goes on standing there. You've got a great deal of money, and there's a lot of pear left.", -12, { stones = 16 } } } },
{ "bell", { "temple" }, "Little Drum, a novice", "When you hear a strange bell, say his name out loud", { "The Boy Who Has Never Been Anywhere", [[The novice who carries your bowl is nine, and he's called Little Drum on account of his stomach.

He has been watching you eat. He's working up to something.

"I can't go out until I'm sixteen," he says at last. "It's the rule. But Brother Hua says that where your name's been, you've been. So I've thought of a thing." He takes a breath. "When you hear a bell, and it's not our bell, it's some other bell, will you say my name? Out loud. It only works out loud. Then I'll have been there."

He's kept a list. He shows you. It's got two places on it, and one of them's the henhouse.

"You'd have to really do it," says Little Drum. "Even if it was embarrassing."]],
	"Give your word", "He writes your name down very carefully, on the back of the list, with his tongue out. Under it he leaves a large space.",
	"Tell him that you'd forget, and you'd sooner say so", "His face falls. Then he thinks. \"Brother Hua said yes,\" says Little Drum, \"and he did forget.\" He gives you a second bun, for being the kind that says." },
	{ "Not Our Bell", [[It's the best sitting that you've had in a month. You got here before dawn. The Qi has come up round you like a tide, and it's just about to turn; you can feel the whole weight of it leaning on the door. Nobody's breathing within a mile. If you keep perfectly still, and perfectly silent, for as long as it takes to boil an egg, it'll come in.

And away over the hill, thin as a spoon on a cup, somebody rings a bell.

You've never heard it before. It isn't his.

It goes six times. It's a cracked, cheerful sort of bell. It'll be the breakfast one.

It only works out loud.]],
	{ "\"LITTLE DRUM!\"", "It goes off like a dropped tray. The whole tide jumps up and runs back down the beach. You sit there with your ears ringing, and you laugh until you have to hold on to the grass. You write to him. You tell him that it was a cracked one, and that there'd been a heron.", 8, { insight = 5 } },
	{ "Say it. Then go over the hill, and find out where it was", "It's a school. There are eleven children, and porridge. You tell them why you've come, and they all run out into the yard and shout it as well, all together, twice. You've never lost a better morning's work. He's going to need a bigger piece of paper.", 10, { hp = 1, story = 0.003 } },
	{ "Keep still. It's only a name", "The door opens, and it all comes in. It's a splendid morning's work. It'd have been better if you hadn't heard the bell stop.", -5, { qi = 0.5 } } } },
{ "dog", { "wild" }, "Old Ma, who hunts here", "If the dog finds you, let it stay the night", { "The Dog Will Make Up His Own Mind", [["He's not mine," says Old Ma. "I'm his."

The dog's lying across the only warm part of the hut. He's grey round the mouth, and he's got one ear, and he smells like a wet cellar.

"I'm eighty-four, and I've got a cough," she says. "He'll go looking for somebody, after. They do. He'll have a sniff at you now, and he'll remember it. I'm asking anybody he doesn't bite." The dog looks at you, and sighs. "He won't be any use. He's deaf. He'll eat half of what you've got, and he takes up the whole bed. But if he turns up, let him stop the night. Just a night. Then he'll know where he is, and he'll do as he likes."

She coughs for a bit. The dog's one ear goes round towards it.

"Well?" says Old Ma. "He hasn't bitten you."]],
	"Give your word", "You hold out your hand. He looks at it. He puts his chin in it, all the weight of his head, and shuts his eyes, and leaves it there until your arm's gone to sleep.",
	"Tell her that you can hardly feed yourself", "\"That's true, I can see your wrists,\" says Old Ma, and she fills your bowl again. The dog lets you go past. He doesn't get up, but then, he wouldn't." },
	{ "Half of What You've Got", [[You've one good thing left to eat. You've been saving it for two days. It's a pie.

You've made a fire, and put the pie by it, and you turn round to get your knife. When you turn back there's a dog.

He's grey round the mouth. He's got one ear. He must have walked for weeks; his feet are in a dreadful state. He's not looking at the pie. He's looking at you, very hard, the way you'd look at a door with a number on it, to see if it was the right one.

It comes to you why he's here, then. It comes to you what must have happened, for him to be here.

He smells worse than you remembered. It's started to rain. There's only room under that rock for one.]],
	{ "Cut the pie in half", "He eats his half in one go, and then he eats some of yours. He takes the whole of the dry place. You sleep sitting up with your feet out in the wet, and his chin on your knee. In the morning he's gone. There's a dent in the leaves. You find that you're quite sure he knows where he is.", 8, { body = 1 } },
	{ "Give him all of it, and tell him about her", "He's deaf, of course. You tell him anyway: about the hut, and the cough, and how she'd asked everybody. He watches your mouth. About halfway through he lies down across your feet with a groan, and he's heavy, and warm, and the smell's something you could get used to.", 10, { hp = 1, insight = 2 } },
	{ "Shout until he goes away", "He's deaf, so it takes a while. It's the arms he understands in the end. He goes off a little way, and looks back, in case he'd had it wrong. It's a very good pie.", -10, { hp = 1 } } } },
{ "stone", { "ruin", "temple" }, "The caretaker who isn't alive", "Plant a peach stone where there's water, and somebody to look at it", { "He Has Swept Here for Six Hundred Years", [[The caretaker's sweeping the courtyard. The leaves blow straight through him, and he sweeps them anyway.

"There was a peach tree," he says. "Just there. You'd have liked it. It wasn't special. It was only that people would stop." He leans his broom on nothing. "I saved the last stone. I've been trying to plant it for six hundred years, and I can't pick up a spade."

It's lying on the step, in a clean place that he must have been sweeping round all this time.

"Not here," he says. "There's nobody here. It wants water, and it wants somebody to look at it. You'd have to choose. You'd have to stop when you came to the right place, even if it was a nuisance." He's got hold of the broom again, quite tightly. "I don't like to ask."]],
	"Give your word", "You pick it up. It's only a peach stone. The caretaker looks at the empty place on the step for a moment, and then, for the first time in six hundred years, he sweeps that bit too.",
	"Tell him that you're no gardener", "\"No,\" he says. \"No, I wasn't either.\" He tells you about the tree instead, and it takes until dark. You find that you've stopped walking about. You're just standing there, looking at where it was." },
	{ "The Right Place", [[It has everything. There's a spring coming up out of the rock. There's a vein of Qi underneath it, that by some miracle nobody else has found; you could sit here for a month, and get up a different person. You've already put your mat down.

There's a bench, as well. It's an old one, with a dip in it. As you're unrolling your blanket, a woman comes up the path with two buckets, and she sits on it, and gets her breath back, and looks at nothing in particular. There isn't anything in particular. It's only a rock. After a bit she goes on.

You've got something hard in your pocket. You have been sitting on it.

A tree would drink that vein dry in a season. It'd have to go just there, too. Under your mat.]],
	{ "Roll up your mat, and dig", "The Qi goes down into the hole after it like water down a drain. By the time you've trodden the earth flat the place is quite ordinary. The woman has come back for more water. \"What's that going to be?\" she says. You tell her. She sits down on the bench, and looks at it, just to see.", 9, { insight = 4 } },
	{ "Plant it, and stay a week to see that it takes", "It takes. You carry the woman's buckets, since you're there. On the eighth morning there are two leaves, about as big as a mouse's ears. Somewhere a long way off somebody puts down a broom.", 10, { body = 1, hp = 1 } },
	{ "Sit your month first. It's waited this long", "You get up a different person. There isn't any vein left; you've had it all. You look for the stone, to do it now, and it isn't in that pocket. It isn't in the other one, either.", -6, { qi = 0.8 } } } },
{ "goose", { "war" }, "A soldier called Bao", "Tell somebody the story about Bao and the goose", { "It Has to Be the Goose", [["Not that I was brave," says the soldier. He's got hold of your sleeve. "They'll put that. They put that for everybody."

His name's Bao. He's propped up against a cartwheel, and somebody has put a blanket over the part that you don't want to look at. He knows. He isn't making a fuss.

"There was this goose," he says. "When I was twelve. It chased me up on to the magistrate's roof, and I was up there for two days, and the *magistrate* had to come out, in his hat..." He tells you all of it. It takes a long time, and he does the voices. Two of the stretcher-men have stopped to listen. By the end you're crying, and it's from laughing, mostly.

"That one," says Bao. "Tell somebody that one. Will you? So that it isn't just *brave*."]],
	"Give your word", "\"Do the hat,\" he says. \"It's not funny if you don't do the hat.\" You promise that as well. He makes you show him. He seems to think that it'll do.",
	"Tell him that you never could tell a joke", "\"Ah, well. No,\" says Bao kindly. \"It's a gift.\" He tells it to one of the stretcher-men instead, from the beginning, and you hold his other hand, and it's even better the second time." },
	{ "In Front of Everybody", [[There are forty people in the room, and all of them could kill you.

It's that sort of dinner. There are elders. Nobody has smiled since the soup. They've been taking it in turns, very gravely, to stand up and say something about the war, and what they've said is *valour*, and *sacrifice*, and *a debt that can't be repaid*. An old general has got something in his eye. It's all very fine.

And now they've turned to look at you.

You had something ready. It's got the word *honour* in it twice. It'd do you a great deal of good here.

You've stood up. You've opened your mouth. And you find that you're thinking about a hat.]],
	{ "\"There was this goose,\" you say", "Nobody breathes. You do the voices. You do the *hat*. There's a dreadful silence, and then the old general makes a noise like a kettle, and puts his head down on the table, and his shoulders shake. \"What was his name?\" somebody asks, when they can. You tell them. They all say it.", 10, { story = 0.004 } },
	{ "Say the fine thing. Then tell it to the kitchen, afterwards", "They nod at you, in there. In the kitchen there's a cook, and two boys, and a girl with a tray, and you get up on a stool for the roof. The girl laughs so much that she has to put the tray down. You'll never know who else they told. It was all over the district by the new year.", 7, { insight = 3 } },
	{ "Say 'valour'. Sit down", "It goes over very well. An elder presses your hand. All through the pudding you've got a goose in your head, and it won't get down off the roof.", -5, { stones = 5 } } } },
{ "book", { "archive" }, "The night librarian", "Give the book back when it's asked for, even if you haven't finished", { "On Loan", [["You can't take it out," says the night librarian. "Nobody can take it out. It's the only one."

She looks at the book, and she looks at you. You've been reading it since they lit the lamps. You're still standing up. You've got your coat half on.

"Oh, *dear*," she says. "You've got to where they open the box."

You have. You have just got to where they open the box.

She goes and looks down the corridor both ways. Then she wraps it in her own scarf. "I never did this," says the night librarian. "Now, listen. There'll be somebody come for it. I can't say when. When they ask you for it, you give it to them. There and then. Not when you've finished the chapter. Everybody *says* that, and I've got four empty places on that shelf."]],
	"Give your word", "She makes you say it with your hand on the cover. All the way out you can hear her moving the other books along, so that the gap won't show.",
	"Tell her that you know what you're like", "She laughs out loud, and claps her hand over her mouth. \"So am I,\" she whispers. \"It's how I got the job.\" She lets you stay until sunrise. You get as far as the lid." },
	{ "Two Pages From the End", [[You know who did it. You're almost certain. It's got to be the ferryman, unless it's the aunt, and there are two pages to go, and if they'd only let him *speak*...

"Excuse me," says somebody.

It's a boy with a satchel. He's covered in dust to the knees. He has got a slip of paper with a stamp on it, and he's come, he says, from the archive, and he's very sorry to disturb you, but it's about a book.

It's in your hand. You've got your thumb in it. The ferryman has just turned round, and he's opened his mouth.

"I can see that you're busy," the boy says. He's looking at your thumb. You can tell that he has done this before, and that he knows just what's coming.]],
	{ "Take out your thumb, and shut it, and give it to him", "It's one of the worst things you've ever done. The boy looks at the book, and then up at you, with real awe. \"Nobody's *ever*,\" he says. He's half a mile off when he turns round. He cups his hands. \"IT WAS THE AUNT!\" shouts the boy.", 7, { insight = 5 } },
	{ "Give it to him, and walk back with him to put it on the shelf", "It's four days. You don't ask, and he doesn't tell you, though you can see that it's killing him. She's on the desk. She unwraps the scarf, and runs a finger along to the empty place, and in it goes. \"Well!\" says the night librarian. Then she looks down the corridor both ways, and takes it out again. \"Two pages,\" she says. \"I'll hold the lamp.\"", 10, { insight = 4, story = 0.003 } },
	{ "\"I'll just finish the chapter\"", "It was the aunt. You close it with a sigh, and hold it out, and there's no boy. There's a slip of paper on the wall, with a stone on it, and a stamp. He's got four other places to be. You find that it's just as good a book the second time, and that you don't enjoy it.", -4, { insight = 2 } } } },
{ "birthday", { "throne", "town" }, "The Ninth Prince, aged seven", "Come to his birthday", { "The Ninth Prince Has a List", [[Somebody's under the table. You find out because he ties your boots together.

He's seven, and he's wearing more gold than a temple, and he's the Ninth Prince. "You're supposed to fall over," he says, crossly. "They all fall over on purpose. It isn't the same."

You talk about boots for a while. He knows a lot about knots.

"It's my birthday, when the plums are out," says the Ninth Prince, to your knee. "There's a hall. Two hundred people come, but it's to see my brother. They bring a present, and they put it in the pile." He pulls the knot tight. "You could come. You'd have to come to *me*. You'd have to really, though. People say yes to me all the time. I don't think that they know that I know."]],
	"Give your word", "He looks at you for a long while, with his head on one side. He undoes the knot. He seems to feel that it wouldn't be fair, now.",
	"Tell him no, because you don't know where you'll be", "His mouth comes open. Nobody has told the Ninth Prince no in his life. \"Is that what it's like?\" he says, very interested. He makes you say it again. He ties your boots to the table, as a mark of respect." },
	{ "When the Plums Are Out", [[You see the first one from the road: a single branch over a wall, all white.

You stand there and look at it, and count. It's tomorrow. It'd take you all night.

And tomorrow, *here*, an elder is going to open her mountain for one day. She does it every thirty years. Anybody who's at the gate by sunrise may go up and sit in the wind there, and people have come out of that wind with a whole new realm on them. You've had your place in the line since Tuesday. You're ninth.

He'll have forgotten. He's *seven*. There'll be two hundred people.

The petals are coming down on your sleeve. There's somebody behind you in the line, and they're looking at your place.]],
	{ "Give up your place, and run", "You get there at noon, grey to the eyebrows, with a burr in your hair. Two hundred people turn round. You walk straight past the brother. The Ninth Prince looks at you, and he doesn't say anything at all. He gets down off the chair, and holds on to the end of your belt, and he doesn't let go of it until bedtime.", 10, { body = 1, story = 0.003 } },
	{ "Run, and stop on the way to find a really good bit of string", "It's tarred. It's from a ship. In the pile there are nineteen gold horses. He puts the string in his sleeve, and he goes about all that afternoon with one hand on it. At dinner the whole of the high table stands up for the toast, and the whole of the high table falls over.", 9, { insight = 4 } },
	{ "Stay in the line", "It's a wonderful wind. You come down from there with the light pouring off you. In the evening you pass that wall again, and the branch is bare. There was a chair next to him, you hear later. He'd told them all that it was taken.", -8, { qi = 0.8, story = 0.004 } } } },
{ "hush", { "cave" }, "Something small, a long way down", "Tell nobody that it's there", { "Please Don't Say", [[It's about the size of a cat. It's got too many legs for one, and it's holding a mushroom in front of its face, and thinks that you can't see it.

"There's nobody here," it says.

"All right," you say.

The mushroom comes down a bit. It's got very large eyes. Behind it there's a sort of shelf, with things set out on it in a row: a thimble, a blue bead, half a comb. It's extremely neat. Something has lived here for a long time, and has dusted.

"They had a picture of me, in the village," it whispers. "With *teeth*. I haven't got teeth. They came with dogs. So I went down, and down." It's shaking so much that the mushroom has lost its spots. "You could just not say. If anybody asks. You could not say that there was anybody. Would you?"]],
	"Give your word", "It thinks for a time. It goes to the shelf, and it moves the comb a little to the left, and the bead a little to the right, and in the space it puts one of your bootlaces. You hadn't felt it go.",
	"Tell it that you're a very bad liar", "\"Oh,\" it says. \"Then you had better not have seen me.\" You turn your back, and count to a hundred, out loud. When you look round there's only a mushroom. Somebody has straightened your collar." },
	{ "A Reward", [["It isn't to *hurt* it," says the scholar.

They've got kind eyes, and a notebook. They've got a cage, too, but it's a big one, with straw in it. "There may be only the one left in the world. Think what we'd learn! It'd be warm. It'd be fed. I'd put your name in the book." They put a jade slip down on the wall between you, and it's a real one: you can feel the technique in it, humming, like a bee in a jar. "Somebody told me that you'd come up out of those caves."

It'd be warm. That's true. You think of it shaking.

"So was there anything down there?" says the scholar. They've got their pencil ready. They really do have very kind eyes. "Anything at all?"

You're a rather bad liar. You can feel your ears going red.]],
	{ "\"Mushrooms,\" you say", "They look at your ears. They look at your boot, that's done up with a bit of string. Slowly they shut the notebook. \"I see,\" says the scholar. \"I've often wondered about mushrooms.\" They leave the straw behind, by the wall, in a neat pile. In the morning it has gone, and there's a blue bead there.", 8, { insight = 4 } },
	{ "Tell them the other thing: about the picture, and the dogs", "\"In a different cave,\" you say. \"A long way off. Years ago.\" It takes them a while to answer. They take the cage to bits then, quite carefully, and put it on your fire. \"I'd have been so gentle,\" the scholar says. You tell them that you know.", 9, { story = 0.003 } },
	{ "\"About so big,\" you say", "You hear afterwards that it's warm. You hear that it's fed. You've got the technique, and it's a very fine one. There's a drawing in the book, and your name's under it. They've got the eyes right. They've put in the teeth.", -15, { mastery = 80, qi = 0.5 } } } },
}
M.BY, M.TBY = {}, {}
for _, t in ipairs(M.WORD) do M.BY[t[1]] = t end
for _, t in ipairs(M.TEMPT) do M.TBY[t[1]] = t end
function M.what(key) local t = M.BY[key]; return t and t[4], t and t[3] end

-- ═════════════════════════════════════ the chapters
local WHY = {
	refuse = "It was yours for the taking, and you left it.", turn = "You found something else to do with it.", take = "It was easy, and it went in where your Will had been.",
	keep = "You said that you would, and you did.", best = "You did what you'd said, and then some.", broke = "You'd said that you would.", honest = "You didn't promise what you couldn't do.",
}
M.WHY = WHY
local function here(STEPS, id, mark) return function(G) local f = F(G); STEPS[id].location = f.storyLocation or STEPS[id].location; if mark then mark(G) end; return nil end end
local function put(STEPS, id, title, loc, text, arc, choices, route)
	STEPS[id] = { id = id, title = title, branchName = title, logTitle = title, desc = "", location = loc, logText = text, arcTitle = arc, choices = choices, oath = true,
		novel = true, onlyWritten = true, bespoke = true, tenDone = true, noInstants = true, noLoops = true, loops = {}, gateLoops = 0, deep = true, route = route }
	M.count = (M.count or 0) + 1
end
local function pick(c, kind, key, tail)
	return { title = c[1], desc = tail, recap = c[2], rulesDesc = true, leadsTo = "__return", karma = c[3] or 0, fx = c[4], wlFree = true, oath = kind, oathKey = key, flag = "oa_" .. key .. "_" .. kind }
end
local function will(k) local n = M.GAIN[k]; return ("Will %s%d."):format(n > 0 and "+" or "", n) end
local LOC = { town = "market_town", temple = "temple", wild = "forest", ruin = "ruins", war = "war_camp", throne = "palace", archive = "archive", cave = "cave", road = "road" }
function M.install(STEPS)
	M.count = 0
	for _, t in ipairs(M.TEMPT) do
		local id = "wl_tm_" .. t[1]
		put(STEPS, id, t[3], LOC[t[2][1]], t[4], "Easy Power", { pick(t[5], "refuse", t[1], will("refuse")), pick(t[6], "turn", t[1], will("turn")), pick(t[7], "take", t[1], "Real power, at once. " .. will("take")) }, here(STEPS, id))
	end
	for _, t in ipairs(M.WORD) do
		local id, a, d = "wl_pr_" .. t[1], t[5], t[6]
		put(STEPS, id, a[1], LOC[t[2][1]], a[2], "Your Word", {
			pick({ a[3], a[4], 2 }, "give", t[1], ("You promise: %s. It'll come back to you later, and keeping it is worth Will +%d or more."):format(t[4]:sub(1, 1):lower() .. t[4]:sub(2), M.GAIN.keep)),
			pick({ a[5], a[6], 1 }, "honest", t[1], "No promise, and no harm done. " .. will("honest")) }, here(STEPS, id))
		put(STEPS, id .. "_due", d[1], LOC[t[2][1]], d[2], "Your Word", { pick(d[3], "keep", t[1], "You keep your word. " .. will("keep")), pick(d[4], "best", t[1], "You keep your word. " .. will("best")), pick(d[5], "broke", t[1], "You break your word. " .. will("broke")) }, here(STEPS, id .. "_due"))
	end
	return M.count
end

-- ═════════════════════════════════════ which one, and when
local function kindOf(loc) local ok, k = pcall(function() return require(RS.XianScene).kind(loc) end); return ok and k or nil end
local function fits(G, st)
	if type(st) ~= "table" or st.opening or st.way or st.ending or st.arcTitle or st.crossroads or st.isHub or st.npc or st.life or st.skipDetour or st.arrival or st.returning or st.wound or st.gateAct or st.isVariantNode or st.badEnding or st.wlTrain then return false end
	for _, x in ipairs({ st.location or "void", F(G).storyLocation or st.location }) do local l = tostring(x); if l == "void" or l == "real_world" or l == "within" or l == "white_room" or l:find("sealed_throne", 1, true) or l:find("memory", 1, true) or l:find("prison", 1, true) then return false end end
	return true
end
local function first(G, list, kind) for _, t in ipairs(list) do if not F(G)["oa_" .. t[1]] and table.find(t[2], kind) then return t[1] end end end
function M.due(G, id, STEPS)          -- id = the chapter you're on your way to. You meet this first, and then go on to it
	local f = F(G); local st = STEPS[id]
	if f.arcReturn or id == "pregame" or id == "gen_scene" or tostring(id):match("^hard_") or tostring(id):match("^wl_") or not fits(G, st) then return nil end
	local s, N = M.get(G), tonumber(f.lifeN) or 0
	if N < s.at then s.at = -99 end
	if N < 5 or N - s.at < (s.open and M.DUE or M.EVERY) or N - (tonumber(f.wlTrainAt) or -99) < 2 or N - (tonumber(f.rdAt) or -99) < 2 then return nil end
	if s.open then
		if N - (tonumber(s.open.n) or 0) < M.DUE then return nil end
		s.at = N; return "wl_pr_" .. s.open.key .. "_due"
	end
	local kind = kindOf(f.storyLocation or st.location); if not kind then return nil end
	local w, t = first(G, M.WORD, kind), first(G, M.TEMPT, kind)
	local key, pre = nil, nil
	if s.turn % 2 == 0 then key, pre = t or w, t and "wl_tm_" or "wl_pr_" else key, pre = w or t, w and "wl_pr_" or "wl_tm_" end
	if not key then return nil end
	s.at = N; s.turn += 1; f["oa_" .. key] = true
	return pre .. key
end

-- ═════════════════════════════════════ what you chose. True = it was one of these
function M.onChoice(G, c, step, S)
	local k = c.oath; if not k or not c.oathKey then return false end
	local s = M.get(G); local W = require(RS.XianWill)
	if k == "give" then
		s.open = { key = c.oathKey, n = tonumber(F(G).lifeN) or 0, where = tostring(F(G).storyLocation or "") }
		if S and S.addLog then pcall(S.addLog, "YOUR WORD: " .. (M.what(c.oathKey)) .. ".") end
		return true
	end
	if k == "keep" or k == "best" then s.kept += 1; s.open = nil elseif k == "broke" then s.broke += 1; s.open = nil elseif k == "refuse" or k == "turn" then s.no += 1 elseif k == "take" then s.took += 1 end
	W.grow(G, S, M.GAIN[k] or 0, WHY[k])
	local w = W.get(G); if k == "take" or k == "broke" then w.d += 1 elseif k ~= "honest" then w.b += 1 end
	return true
end
return M
