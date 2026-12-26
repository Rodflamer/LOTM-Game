-- XianRoot (v28 part 77): finding your feet in a new world. Three things you do not have when you land, and get from the story:
--   1. a weapon   (arm_*): fists, staff, sword or twin daggers. Saved in G.flags.weapon (XianFight's own ids); XianDuel fights with it.
--   2. breathing  (lrn_*): how to cultivate, from a sect, a teacher, a book or nobody. G.flags.cult says how; Breath & Vow opens with it (XianNav).
--   3. an element (elm_*): one for each person, for good. G.flags.element is filled in when you find out. It does nothing in a fight yet.
-- Better weapons (smith, merchant) are not here yet.
local RS = game:GetService("ReplicatedStorage")
local R = {}
R.WEAPONS = { staff = "staff", fists = "bare hands", jian = "sword", daggers = "twin daggers" }
R.ELEMENTS = { "fire", "water", "wood", "metal", "earth", "wind", "lightning" }
local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
-- the same person always has the same one: another life, or a story begun again, doesn't roll it anew
function R.roll(id) id = math.abs(math.floor(tonumber(id) or 0)); local h = 7; for ch in (tostring(id) .. "xian"):gmatch(".") do h = (h * 131 + ch:byte()) % 1000003 end; return R.ELEMENTS[h % #R.ELEMENTS + 1] end
function R.element(G) local f = F(G); if table.find(R.ELEMENTS, f.element) then return f.element end; local lp = game:GetService("Players").LocalPlayer; return R.roll(lp and lp.UserId or 0) end
function R.known(G) return F(G).elementKnown == true end
function R.learned(G) local f = F(G); return f.cult ~= nil or (f.armAt == nil and (tonumber(f.lifeN) or 0) >= 12) end          -- a life from before part 77 has been breathing for a long time

-- 1. the weapon. { title, place, text, staff, fists, sword, daggers } : each pick is { what the card says, what comes of it }
R.ARM = require(RS:WaitForChild("XianRootArm"))
R.PICK = { { "Take the staff", "staff" }, { "Use your bare hands", "fists" }, { "Take the sword", "jian" }, { "Take the twin daggers", "daggers" } }

-- 2. learning to breathe. { title, place, text, choices { title, card, what comes of it, to, op } }
-- op: how = you can cultivate now, and from whom; sect = you belong somewhere; show = your element is found (crowd / alone); later = not today
local STONE = "elm_go"
R.LEARN = require(RS:WaitForChild("XianRootLearn"))

-- 3. what you are. Each element, with people watching and by yourself
R.SHOW = {
fire = { "Fire",
	{ [[Nothing happens. Somebody coughs.

Then you notice that you're warm. You've been cold since you landed, so it takes you a moment to know what it is. It comes up your arm and out between your fingers, orange, no bigger than a crocus, and it stands there on your palm and looks about.

It goes very quiet. Somebody small, at the back, says, "It's pretty," and is shushed.

"Fire," somebody says. They've all taken half a step away, and they're all still leaning in. You'll see people do that for the rest of your life. You think of your mother, who never let you have matches.

It isn't hot, not to you. It wavers when you breathe out. You think it might be nervous.]], [[It's like finding a pilot light.

It's been on the whole time. It's tiny, and it's blue, and it's right down at the bottom of you where you'd never have thought to look. All that you do is turn it up. There's a soft sort of whump, and you've lost some eyebrow.

Then it's sitting in your hand. It's the size of an egg, and the colour of the inside of a peach. It lights up a circle about as wide as a room. You've been carrying a lamp through the dark in this country ever since you came, and nobody'd told you that you could take the lid off.

Fire, then. You'd have guessed something quieter. You sit and look at it. It looks as though it had been wondering about you, too.]] },
	{ { "Shut your hand on it, gently", "It goes in, like a cat through a flap. You can feel it turning round to get comfortable." }, { "Feed it a leaf", "It takes it politely. Then it's as tall as you are. You learn two things about fire at once, and one of them's about sleeves." }, { "Tell it that you'll be careful", "You feel a fool. But it steadies, and it burns straight up, without a flicker, as if that was all it had wanted to hear." } } },
water = { "Water",
	{ [[You wait for a flash. Everybody does.

What you get is a drip. It falls off the end of your finger. It doesn't land. It hangs there in the air, about an inch down, perfectly round, with the whole lot of them upside down in it, looking surprised. There's another one. Soon there are dozens, all round you, hanging as still as beads.

Somebody puts out a hand to touch one, and it moves out of the way.

"Water," they say. There's a sort of sigh. You can't tell if they're disappointed. "It's a slow one," says an old voice, kindly. "It gets there, though. You look at any valley."

Every drop is leaning toward you, ever so slightly. You hadn't known that there was so much of it about.]], [[You're expecting to have to look for it. You don't. It's been following you.

It's in the ground, and it's in the air, and there's a good deal of it in you. You breathe in, and all of it, everywhere, leans over a little, as people do when somebody at the end of the table's about to speak. You breathe out, and there's a ripple. There isn't any pond.

It comes up through the ground, round your knees, quite clear, and makes itself into a sort of bowl. There's a light in the bottom of it.

Water. You've drowned twice since you got here, or as good as. It doesn't seem to have meant anything by it. It was only trying to say hello.]] },
	{ { "Let it run through your fingers", "It goes round each finger, and it comes back. It does it for as long as you like. It's in no hurry at all." }, { "Have a drink of it", "It's the best water you've ever had. It's a bit like drinking a compliment." }, { "Ask it to stay", "It sinks down into the ground, every drop. When you walk away your boots are dry, and there's something keeping step with you underneath." } } },
wood = { "Wood",
	{ [[For a while it looks as if there's nothing in you at all. People have begun to be kind about it.

Then somebody says, "Your sleeve."

There's a leaf coming out of it. It's very small and very green, and it uncurls while you're all looking at it, and there's another one behind. There's a bit of old board by your foot, and it's got its bark back. Out of a knot-hole that's been dead for a hundred years there's a twig, sticking straight up, with a bud on the end of it like a held breath.

It opens. It's a plum flower. It's not even the right month.

"Wood," says somebody. No one can stop smiling. It's nobody's idea of a weapon. An old man takes off his hat to it.]], [[You think that you've gone to sleep, because of the smell. It's the park at the end of your road, just after they'd cut the grass.

You look down. There are daisies. There weren't any daisies. They've come up all round you in the shape of somebody sitting down, and there's a bramble with its arm across your knee as if you'd known each other for years. You can feel the roots. You can feel them going down, a long way, taking their time, and shaking hands with one another in the dark.

Wood, then. It's not a loud thing to be. But you once saw what a dandelion did to your landlord's drive, and nobody's ever called that weak.]] },
	{ { "Pick the first leaf, and keep it", "It doesn't wither. You look at it a week later, in your pocket, and it's grown a friend." }, { "Ask it to grow", "There's a creak. It's an awfully big creak. You ask it, rather quickly, if it'd mind waiting until you're out of doors." }, { "Leave the flower where it is", "You go back by there, once, a good while afterwards. Somebody's put a little fence round it." } } },
metal = { "Metal",
	{ [[There's a noise like a wet finger on the rim of a glass.

It's coming from you. It's one note, very clean, and it goes on. All round you, things begin to answer it: a hinge somewhere, and a pot, and the buckle on somebody's belt. A spoon gets up out of somebody's bag and turns in the air until it's pointing at your heart.

You look at your hand. It's gone grey, and bright, and you can see everybody in it, very small. When you tap your knuckles together they ring.

"Metal," somebody says. They say it carefully. Everyone's thinking of what they've got in their pockets. "That's a straight one. It'll cut, or it'll hold. It doesn't do much in between."

You breathe out. The spoon falls down. Nobody goes to pick it up.]], [[It's the needle that tells you. There's one stuck in your collar; you'd mended something, and forgotten. It turns round. You can feel it do it. It turns until it's pointing straight at you.

Then you can hear the rest of them. There's iron in the hill, a long way down, lying in the dark in a great red sheet. There are nails in a barn, a mile off. There's a lost coin, somewhere to your left, that's been hoping for years. They've all got one thing to say, and it's the same thing, and it's hardly more than a hum.

You put out your hand, and it's as bright as a knife. You can see your own face in the palm. You don't look away first.

It's metal. It suits you. You've been told, before now, that you don't bend.]] },
	{ { "Pick up the needle", "It's warm. It lies along your finger like something asleep. You sew on a button with it, in the end; it seems a pity to waste it." }, { "Tap your knuckles together again", "You try to get a tune out of them. It turns out that your left hand's flat." }, { "Tell it to be quiet, now", "It stops at once. Everything stops. You hadn't known that you'd be obeyed, and you decide to be careful about how you put things." } } },
earth = { "Earth",
	{ [[Nothing. You breathe, and wait, and it's nothing. You start to say that you're sorry.

You can't move your feet.

They haven't sunk in. It's just that the ground's got hold of them, as you'd take hold of somebody's hand to cross a road. There's a grumble. It's so low that it's less a noise than a feeling in your back teeth. Somebody's cup goes for a walk by itself. And then, all round you, in a ring, the pebbles get up off the ground, and hang there, and turn over, showing you their undersides.

"Oh, earth," says somebody. You hear people let their breath go. A man at the front has sat down flat, and is patting the ground, like you'd pat a horse.

"You'll be here when the rest of us have blown away," says an old voice. It seems to be a compliment.]], [[You've been leaning on it all along, so it takes you some time to notice that it's leaning back.

It's big. That's the first thing. It goes down, and down, and you go with it: past the worms, past the wet clay, past somebody's pot, past a layer of shells from when all of this was sea. It's not asleep. It's only thinking, and it's been on the one thought for a very long time, and it breaks off to have a look at you.

Then the pebbles by your knee get up, and arrange themselves in a row, from the biggest to the smallest.

So it's earth. You laugh out loud. You'd fallen out of the sky, and there it was the whole time, coming up to meet you as fast as it could.]] },
	{ { "Pat the ground", "It gives a sort of shrug. A long way off, a dog barks, and an entire village picks its washing up again." }, { "Take one of the pebbles with you", "It's the smallest. It's warm on the one side. You'd know it now from any other pebble in the world." }, { "Stand very still, and listen", "It's got a heartbeat, and it's about one a day. You wait for it. It's well worth waiting for." } } },
wind = { "Wind",
	{ [[Everything that can bang, bangs.

It was quite still, a moment ago. There's a rush, and somebody's hat goes by, and every leaf and feather and bit of paper in the place gets up at once and flies round you like pigeons. You try to put your hands down, and find that they've been lifted. So have you. It's only an inch. There's light under your boots.

"Wind!" somebody's shouting, holding on to somebody else. "It's wind! Catch the... never mind!"

You're laughing. You can't help it. It's in your hair and up your sleeves, it's been absolutely everywhere, and it wants to tell you about it. It sets you down again as though you were made of eggs.

The hat comes back last. It's somebody else's.]], [[It's been trying to get your attention for days. You'd thought it was only weather.

It plucks at your collar. It goes round you, once, and lifts your hair, and stops; and it's then that you see that it's waiting. So you breathe in. And it comes, all of it, with a noise like a long scarf being pulled out of a sleeve, and you're standing on nothing, an inch up, with your arms out, on tiptoe on a heap of air.

It smells of places. There's salt in it, and smoke, and somebody's bread, and snow. You've been so homesick for so long, and here's something that's never been home in its life, and it's having a lovely time.

It's wind. You might have known. Nobody's ever been able to keep you in a chair.]] },
	{ { "Ask it where it's been", "You get all of it at once. It's mostly washing. But there's a bit in the middle about a city made of bells, and you mean to look into that." }, { "Jump", "You come down about four yards from where you'd thought. You do it again. It's getting on for an hour before you remember that you're a serious person." }, { "Tell it that you'll be going now", "It comes with you. It runs ahead, and it runs back, like a dog on a walk, and pushes open every gate." } } },
lightning = { "Lightning",
	{ [[Every hair on your arms stands up. Then everybody else's does.

"Oh," says somebody. "Oh, get back."

There's a smell like a struck match and a cold morning. There's a small, hard, blue-white light between your finger and your thumb, and it's ticking. It jumps across to your other hand. It jumps back. It wants to be everywhere, and it keeps on arriving. And then there's a bang like a dropped tray, and everything goes white, and then it goes black, and in the black the only thing that anyone can see is you, drawn very thinly, in blue.

Nobody speaks. A baby laughs.

"Lightning," says a voice, at last, not quite steadily. "We had one of those in my grandfather's time. He's still got the tree."]], [[It can't be the weather. There isn't any. So you've got some time to wonder what it is that's making your teeth itch.

Then you see that you're lit up.

It's running about under the skin of your hands, thin and blue-white and never the same way twice, like cracks in a plate that keep on changing their minds. You lift one finger. There's a tick. Something as thin as a hair leaps from it to the nearest stone, and there's a small black star on the stone, smoking.

Your heart's going like a drum. You've been tired for about eleven years. You can't remember, just at the moment, what that was like.

It's lightning. Of all the things to find at the bottom of you. You'd have said that there wasn't a spark.]] },
	{ { "Clap your hands", "They hear it in the next valley. It takes a good while for your ears to come back, and when they do there's a great deal of barking." }, { "Breathe slowly, until it settles", "It takes the best part of an hour. It goes down by one flicker at a time, like somebody who's been told a joke in a library." }, { "Point at the sky", "You just want to see. It's gone before you've finished pointing. Then, very far up, and rather pleased, something answers." } } },
}
-- the same, for somebody who still goes on four legs
R.WOLF = {
	fire = [[The pool's as black as a pupil. Then there's an orange speck at the bottom of it, and you think it's a star, and it's getting bigger.

It's coming up at the same speed as something in your chest. You sneeze. There's a ring of bare wet ground all round you where the snow was, and there's steam coming off your back, and every hair along your spine's got a small, bright, orange tip.

"Fire," says somebody, a long way off. It's a word that wolves don't say much. In the water there's a cub made out of embers, with its head on one side, wondering if you'd like to play.]],
	water = [[You put your nose to the water, and it puts its nose to yours.

It's come up to meet you. There's a wolf made of it, standing on its hind legs in the pool, clear all the way through, with a slow fish going across its ribs. It licks your face. It's the coldest thing that's ever happened to you, and after it you aren't cold any more.

So it's water. You'd have liked teeth, maybe. But you've crossed enough rivers to know which of the two of you generally wins.]],
	wood = [[There's nothing in the pool but trees. You look, and you look, and you're about to be disappointed.

Then you see that the trees are upside down, and you're the ground. They're growing out of your back. When you turn your head there's a green shoot coming up between your own two paws, through the snow, in the middle of winter, and it leans on your leg.

It's wood. All round the pool the pines have started to creak, one after another, though there isn't any wind. They sound like a lot of old wolves getting up to say hello.]],
	metal = [[The wolf in the water's made of moonlight, you think. Then it moves, and it rings.

It's metal. It's as bright as a blade from its nose to its tail. When you put your paw down on the ice, it goes in like a nail; when you shut your teeth there's one clear note, and it runs out across the snow, and somewhere in the valley a trap that some hunter's forgotten springs shut on nothing at all.

You look at the wolf, and it looks at you. Neither of you blinks. You both seem to have been hoping for something like this.]],
	earth = [[You look in, and there isn't a wolf there. There's a hill.

It's got your ears. It's lying with its chin on its paws under a great deal of snow, and it's been there for ten thousand years, and it opens one eye. Your feet have gone heavy. They've gone all the way down. You can feel every burrow in the wood, and who's asleep in it, and which way they're facing.

It's earth. You sit down, and the whole bank sits down with you, quite gently. You don't think that anybody's ever going to move you again unless you'd like to go.]],
	wind = [[You can't see anything in the pool. It won't keep still.

It's going round and round, and your fur's going with it. There's a smell of salt. You've never smelled salt. There's a smell of roads, and rain that hasn't got here yet, and of somebody's supper, four valleys off. Your paws have come up off the snow. You run, out of surprise, and there's nothing under you to run on, and it works perfectly well.

It's wind. You get three times round the pool before you come down. You've left no tracks. You look at the place where they aren't, for a long time, very pleased with yourself.]],
	lightning = [[You lean over the water, and your nose goes tick.

You jump. All of your fur's standing straight out, and you look twice the size. There's a crack of thin blue light running over the pool from one side to the other, and back, and in it there's a wolf that's never in the same place twice. You turn round to look for it, and you're already there. You've gone from one bank to the other. There are four small smoking marks where you were.

Lightning. Nobody's going to catch you again, not ever. You try it once more, to see. You're going to have to work on the stopping.]],
}
R.WOLFDO = { { "Howl", "It isn't a very big howl, but there's something in it that wasn't there before. Right across the forest, one after another, they stop what they're doing and answer." }, { "Lie down next to it", "You put your chin on your paws. So does whatever's in the water. You stay like that until it's light, and neither of you has to say anything." }, { "Go and wake up the others to show them", "It takes three tries, and you nearly lose an ear. Then they're all wide awake, and it goes on till breakfast." } }
-- you can breathe, but you don't know what you are: sooner or later something tells you. { title, place, text, choices } ; the last one doesn't ask
R.FIND = {
{ "storm", "Five People Under One Tree", "roadside_camp", [[You know that you oughtn't to be under a tree. All five of you know. But it's that or the rain.

There's a pedlar, and two nuns, and a boy with a duck. The storm comes right over and sits down. And you find that you can feel it. You can feel all of it, like a big animal walking about on the roof: the wet, and the wind, and the ground holding on, and the tree holding on to the ground, and up at the top something with its teeth bared. It's all going past you. It's as if somebody were reading out a list, and you were waiting for your name.

"You're humming," says one of the nuns.

You are. You hadn't noticed. She's looking at your chest, and there's a light in it.

"It'll be asking for you," she says. "It does that. You don't have to answer, dear. Only it's a shame, I always think, when they've come all this way."]], {
	{ "Walk out into it, and answer", "You're wet already.", "\"Oh, good,\" says the nun. You can hear the boy asking if you're allowed. Then you're out from under the leaves, and it's stopped being a list. It's just the one word.", STONE, { show = "crowd" } },
	{ "Stay under the tree. Hold the duck", "Somebody's got to.", "It goes over. It goes slowly, and it looks back. The humming stops a bit after that. The boy says that you've got a good way with ducks.", "__return", { later = true } } } },
{ "well", "A Pain in the Usual Place", "town_healer_market", [[You've had it for a week. It's just under the ribs, and it's worse when you breathe in.

"Does it hurt when I do this?" says the healer. She's got a stall between a cobbler and a man who sells eels. It doesn't. "Does it hurt when you do this?" she says, and breathes in, and keeps a bit. You do as she does, and you nearly go through the awning.

"That's not an illness," says the healer. She's put her glasses on. "It's a lodger. You've been taking it in and never once asked it its name, and now it's knocking on the ceiling." She feels your wrist. She feels the other one, and then she laughs. "It's as plain as anything. I could tell you now, for two coppers. Or you can go and sit behind the eels, where it's quiet, and ask it yourself. That's free. Or I've got a powder that'll shut it up till spring."]], {
	{ "Two coppers. \"Go on, tell me.\"", "The cobbler's stopped cobbling. So has the man with the eels.", "She puts the coppers in her shoe. She takes hold of both your hands. \"It's no good my just saying it,\" says the healer. \"Breathe in. All the way. Mind the eels.\"", STONE, { show = "crowd" } },
	{ "Go and sit behind the eels", "It seems only polite to ask it yourself.", "It's dark back there and it smells of river. You sit on a bucket. You put your hand on the place. \"Hello,\" you say. \"I'm sorry. I ought to have done this before.\"", STONE, { show = "alone" } },
	{ "Take the powder", "You've got a long way to walk, and you've got to breathe while you do it.", "It tastes of chalk and it works at once. \"It's only asleep,\" the healer calls after you. \"They wake up cross!\"", "__return", { later = true } } } },
{ "cup", "The Cup", "waystation_inn", [[It's only a cup. You're reaching for it, and you're thinking about something else.

You're thinking about the flat. You're thinking that you'd left the window open, and that it must've rained in by now, a great many times, and that the cactus would have liked it. You're so homesick, all at once, that you can't see the cup, or the table, or the wall. You breathe in, to stop yourself from making a noise.

And it isn't in the cup any more, your tea. The cup's not there either. There's a ring on the table where it was, and people are getting up from the benches, one after another, not taking their eyes off you.

"It's all right," says the innkeeper. He's got both his hands out in front of him, as you would for a horse. He isn't angry. He's seen this before, you think. "It's all right. It's only you. You've been sitting on it, that's all. Let it come."]], {
	{ "Let it come", "You couldn't stop it now if you tried.", "\"That's the way,\" says the innkeeper. He's getting the good plates down, quite quickly, from the shelf behind him. You let out your breath.", STONE, { show = "crowd" } },
	{ "Run outside first", "You like this inn.", "You get as far as the yard. There's a trough, and a moon, and a horse, who takes one look and goes round to the other side of the stable. There. It can't hurt anyone here. You let go.", STONE, { show = "alone" } } } },
}
R.ON = { "You get up while it's still grey, and go on to {b}.", "It's a day's walk after that, and you do it with your head full. Then you're in {b}.", "You're on your way again by noon. By the next night you've got to {b}.", "The road's the same road. You go along it to {b}, and you keep looking at your hands." }

-- install
local function page(STEPS, id, title, loc, text, ch, more)
	local s = { id = id, title = title, branchName = title, logTitle = title, location = loc, desc = "", logText = text, choices = ch, root = true, bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, noPlace = true, ownRoads = true, way = true, road = true, novel = true }
	for k, v in pairs(more or {}) do s[k] = v end; STEPS[id] = s
	return s
end
local function pick(title, card, told, to, op) return { title = title, desc = card, recap = told, rulesDesc = true, told = true, leadsTo = to, karma = 0, root = op } end
local function kin() return require(RS:WaitForChild("XianKin", 10)) end
function R.install(STEPS)
	for k, v in pairs(kin().K) do R.ARM[k] = { v.arm[1], v.arm[2], v.arm[3], v.arm[4], v.arm[5], v.arm[6], v.arm[7] }; local l = v.learn; for _, c in ipairs(l[4]) do if c[4] == "GO" then c[4] = STONE end end; R.LEARN[k] = l end          -- part 81
	local n = 0
	for k, a in pairs(R.ARM) do
		local ch = {}; for i, w in ipairs(R.PICK) do ch[i] = pick(w[1], a[3 + i][1], a[3 + i][2], "__return", { arm = w[2] }) end
		page(STEPS, "arm_" .. k, a[1], a[2], a[3], ch, { mustChoose = true }); n += 1
	end
	for k, l in pairs(R.LEARN) do
		local ch = {}; for i, c in ipairs(l[4]) do ch[i] = pick(c[1], c[2], c[3], c[4], c[5]) end
		page(STEPS, "lrn_" .. k, l[1], l[2], l[3], ch); n += 1
	end
	for i, x in ipairs(R.FIND) do
		local ch = {}; for j, c in ipairs(x[5]) do ch[j] = pick(c[1], c[2], c[3], c[4], c[5]) end
		page(STEPS, "elm_" .. x[1], x[2], x[3], x[4], ch); n += 1
	end
	for e, s in pairs(R.SHOW) do for i, who in ipairs({ "crowd", "alone" }) do
		local ch = {}; for j, c in ipairs(s[3]) do ch[j] = pick(c[1], "", c[2], "__return") end
		page(STEPS, "elm_" .. e .. "_" .. who, s[1], who == "crowd" and "waystation_inn" or "roadside_camp", s[2][i], ch); n += 1
	end end
	for e, t in pairs(R.WOLF) do local ch = {}; for j, c in ipairs(R.WOLFDO) do ch[j] = pick(c[1], "", c[2], "__return") end; page(STEPS, "elm_" .. e .. "_wolf", R.SHOW[e][1], "grey_moon_forest", t, ch); n += 1 end
	for e, t in pairs(kin().ELM) do local ch = {}; for j, c in ipairs(kin().DO) do ch[j] = pick(c[1], "", c[2], "__return") end; page(STEPS, "elm_" .. e .. "_kin", R.SHOW[e][1], "dry_river_village", t, ch); n += 1 end          -- part 81
	page(STEPS, STONE, "What You Are", "roadside_camp", "", {}, { route = function(G)
		local f = F(G); local wolf = G.path == "beast" and not f.btShape
		local id = "elm_" .. R.element(G) .. "_" .. (wolf and (kin().of(G) and "kin" or "wolf") or f.elementBy == "alone" and "alone" or "crowd")
		local at = STEPS[f.storyStep or ""]; if at and at.root and STEPS[id] then STEPS[id].location = at.location end          -- it happens where you are
		return id
	end })
	-- the road-side sutra is one way to learn it: nobody sent you here knowing how
	local w = STEPS.nn_wake; for _, c in ipairs(w and w.choices or {}) do if c.leadsTo == "nn_ditch" then c.title, c.desc, c.recap = "Sit down in the ditch, and try to breathe as the cultivators do", "You've seen one do it, on a rock, back up the road. He looked comfortable.", "You don't know how it's done. You only know that they sit, and breathe in, and are in no hurry about breathing out. You've got a ditch, and you've got all day." end end
	return n
end

-- when
local OFF = { void = true, real_world = true, within = true }
local function chosen(G) return G.path ~= nil and G.path ~= "none" or F(G).noPath == true end
local function has(l, w) return tostring(l or ""):find(w, 1, true) ~= nil end
local WAIT = { dm_flight = true, wv_ming = true }          -- running for your life, or for somebody else's
local function armKind(G, id, a, b)
	local f, from, l = F(G), tostring(a.id), a.location
	if from:match("^hz_") or from:match("^fd_hz") then return "hz" end
	if WAIT[id] then return nil end
	if kin().of(G) and kin().id(id) then return kin().root(G, a, b) end          -- part 81: each of them has a page of its own, at home
	if has(l, "border_fort") then return (from == "hy_break" or not has(b.location, "border_fort")) and "hy" or nil end          -- there's nothing to choose from in a cage
	if G.path == "beast" and has(l, "grey_moon") then return not tostring(id):match("^fd_") and "bt" or nil end          -- learn to walk first
	if (tonumber(f.lifeN) or 0) >= 12 then return "late" end
	if has(l, "azure_bell") then return "hm" elseif has(l, "lantern") and G.path == "demon" then return "dm" elseif has(l, "refugee_road") then return "nn"
	elseif has(l, "nine_stair") or has(l, "ninth_stair") then return "ar" elseif has(l, "fate_loom") then return "wv" end
	return f.hard and "hard" or "road"
end
local SLOT = { hm_justice = "hm", hm_rise = "hm", hm_succession = "hm", dm_rite = "dm", dm_ascend = "dm", bt_nets = "bt", bt_alpha = "bt", bt_rank = "bt", bt_council = "bt", ar_tower = "ar", ar_drain = "ar", ar_redesign = "ar", wv_unravel = "wv", wv_knot = "wv" }
local HOME = { hm = "azure_bell", dm = "lantern", bt = "grey_moon", ar = "stair", wv = "" }
local function quiet(s) return not (s.opening or s.ending or s.crossroads or s.isVariantNode or s.root or s.badEnding or s.wound or s.lastChapter or s.night or s.past) and s.location and not OFF[s.location] end
-- the chapter that has to come before the one you're going to, or nothing
function R.due(G, asked, id, STEPS, fromId)
	local f, a, b = F(G), STEPS[fromId or ""], STEPS[id]
	if not a or not b or a == b or not chosen(G) or not quiet(a) or not quiet(b) then return nil end
	f.armN = (tonumber(f.armN) or 0) + 1
	if id == "nn_ditch" and not f.cult then f.cult, f.cultAt = "ditch", f.armN end
	if not f.weapon then local k = armKind(G, id, a, b); return k and "arm_" .. k or nil end
	local back = asked == "__return"
	if f.arcReturn and not back then return nil end          -- in the middle of somebody else's story
	local war = has(b.location, "war") or has(a.location, "war") or has(b.location, "throne") or has(a.location, "sealed")
	local moving = a.location ~= b.location
	local open = b.way or back or tostring(fromId):match("_exit$") ~= nil          -- before you set out, or on the way back
	if a.way and tostring(fromId):match("^way_") then open = false end
	local since = function(k) return f.armN - (tonumber(f[k]) or tonumber(f.armAt) or 0) end
	if not f.cult then
		local s = SLOT[id]
		if s and not f["lrn_" .. s] and since("armAt") >= 1 and (s == "wv" or has(a.location, HOME[s]) or has(a.location, "guild")) and (s ~= "bt" or G.path == "beast") then return "lrn_" .. s end
		local kn = kin().root(G, a, b); if kn and not f["lrn_" .. kn] and since("armAt") >= 1 then return "lrn_" .. kn end          -- part 81
		if war or G.path == "beast" and not f.btShape then return nil end          -- nobody serves a wolf noodles
		if not (open and since("askAt") >= (f.askAt and 4 or 3) or moving and not a.way and since("askAt") >= 9) then return nil end
		if f.hard and not f.lrn_hard then return "lrn_hard" end
		return not f.lrn_road and "lrn_road" or not f.lrn_late and "lrn_late" or "lrn_last"
	end
	if not f.elementKnown and not war and not (G.path == "beast" and not f.btShape) then
		if not (open and since("cultAt") >= 6 or moving and not a.way and since("cultAt") >= 13) then return nil end
		for _, x in ipairs(R.FIND) do if not f["elm_" .. x[1]] then return "elm_" .. x[1] end end
	end
	return nil
end
function R.enter(G, id) local f = F(G); f[id] = true; f.rootAt = id end          -- each of them once in a life
-- what a choice here gives you
function R.take(G, op)
	local f = F(G); f.armN = tonumber(f.armN) or 0
	if op.arm then f.weapon = op.arm; f.armAt = f.armN; if (tonumber(f.lifeN) or 0) >= 12 and not f.cult then f.cult, f.cultAt = "before", f.armN end end
	if op.how then f.cult, f.cultAt = op.how, f.armN end
	if op.sect then f.sect = op.sect end
	if op.show then f.elementBy = op.show; f.element = R.element(G); f.elementKnown = true end
	if op.later then if f.cult then f.cultAt = f.armN else f.askAt = f.armN end end
end
-- the way on afterwards. Inside the same place there is none
local AWAY = { arm_road = true, arm_late = true, arm_hard = true, lrn_road = true, lrn_late = true, lrn_last = true, lrn_hard = true, elm_storm = true, elm_well = true, elm_cup = true }
function R.on(G, fromStep, st)
	if st.way or st.opening or not st.location or st.location == fromStep.location then return nil end
	if not AWAY[tostring(F(G).rootAt)] then return nil end          -- it happened just where you were
	local f = F(G); f.rootOn = (tonumber(f.rootOn) or 0) + 1
	return (R.ON[f.rootOn % #R.ON + 1]:gsub("{b}", function() return require(RS.XianScene).placeName(st.location) end))
end
return R
