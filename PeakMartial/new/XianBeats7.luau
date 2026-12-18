-- XianBeats7 (v28 part 16): the hybrid sagas, each chapter written for its own hybrid. Chapter id -> text.
local B = {}

-- Den Builder (architect + beast)
B.hz_architect_beast_wake = [[You wake curled in a burrow that is too well made to be a burrow. The ceiling is arched. The floor slopes a finger's width toward a drain. Somewhere a draught moves through vents you did not see anyone dig, and the air smells of earth and fur and sleeping animals.

Your hands have claws. Your head has a set-square in it: you look at the arch over you and know, without wanting to, its load, its weak course, and the stone you would replace first.

Old Bristle, a badger the size of a cart, taps the ceiling with one enormous claw and listens to the echo, approving.

"Hunters are digging down from the hill," she says. "We hear them at night. The young ones say we should run." She looks at your hands, then at your eyes. "You look like someone who builds walls instead."]]
B.hz_architect_beast_still = [[You lie still in the great warren and do nothing at all. The bloods in you argue without you. The beast wants to dig deeper and hide; the builder wants to measure every tunnel, shore every weak beam, draw the whole hill on the inside of your skull.

Hours pass. Above you, very faintly, you hear the hunters' picks.

Then Old Bristle finds you. She lowers her great striped head to look at you, the way she might look at a strange new tool somebody left in the tunnel.

"Most of your kind pick a side the first night," she says. "Dig or build. You didn't." She sniffs you, thoroughly. "Interesting. Dangerous, but interesting."]]
B.hz_architect_beast_rise = [[You stop trying to hold everything at once. One blood surges up, and the others go quiet, like a crowd when a king walks in.

The world turns simple. If it is the beast, the warren becomes smell and warmth and the sound of enemies above, and your claws ache to dig. If it is the builder, the warren becomes numbers: loads, angles, a thousand tiny faults you could correct, and the animals in it become weights on a floor.

Old Bristle watches you change and takes one careful step back. Her bristles rise along her spine.

"Walls that growl," she says. "That's what your kind is meant to be." She does not come closer. "Except now you are only half of that. Are you sure?"]]
B.hz_architect_beast_both = [[Living Wall: that is what the old badgers call it, the first harmony of the Den Builder. Not dig or build. Both, in the same breath.

Old Bristle teaches you in the deepest tunnel. You put your claws to raw earth and feel where it wants to fall; then the builder in you answers, and you dig the arch already shaped, packed and true. The tunnel goes up behind you as fast as you can crawl, and it is perfect, and it smells right.

By dawn you have dug a gallery the young ones come to stare at. A wall that breathes. A wall that knows who is on which side of it.

"Walls that growl," Old Bristle says, very pleased. "That is what you are. Now we find out what it is for."]]
B.hz_architect_beast_reckon = [[The hunters bring miners. Then they bring something worse: a drilling formation, a spinning cone of runes that eats through stone like hot iron through snow. You can hear it from the bottom of the warren, a whine in your back teeth.

There are three hundred animals in the hill. Badgers, foxes, a family of moles, a bear who sleeps through everything, kits too young to run.

You put your hand flat on the wall and listen. Your walls will slow the drill. For one night.

Old Bristle sits beside you in the dark, and does not tell you what to do. Above you, the drill begins.]]
B.hz_architect_beast_end_uni = [[You do not fight the drill. You build around it.

All night you and the animals dig, and the builder in you plans, and the beast in you knows which way the earth wants to fall. By dawn the warren is not a warren any more. It is the hill itself: galleries inside galleries, a fortress with no gate a human can use and no wall a drill can find the end of.

The hunters dig for a month and find only more hill. Then they give up.

In time their grandchildren come back, with goods instead of picks, and trade through a single round window set in the hillside. The hill takes honey and salt and gives back herbs and furs. Nobody in the valley remembers that the hill used to be quiet. Old Bristle dies very old, in the warmest gallery, with three generations of kits asleep against her.]]
B.hz_architect_beast_end_pow = [[You make every wall a jaw.

The drill comes through at midnight into a gallery that closes behind it. The miners follow it in, and the gallery closes behind them too, softly, like a mouth. They never come out.

After that, the hill grows. Every year it reaches a little further across the valley, tunnel by tunnel, a fortress that hunts. Farms are swallowed. A village is swallowed. The animals inside go deeper and deeper and forget what open sky looks like.

They are very, very safe. Old Bristle stops speaking to you in the second year. In the tenth, you realise you cannot remember the colour of the sun.]]

-- Fortress Fiend (architect + beast + demon)
B.hz_architect_beast_demon_wake = [[You wake inside a fortress that is breathing.

You feel it before you see it: the floor under your back rising and falling, slow as a sleeping animal. The walls flex. Somewhere below, a great iron gate opens and shuts, opens and shuts, with a wet sound like chewing. The air is warm and smells of rust and meat.

A man stands over you. Old, grey, in armour so worn the crest has rubbed off. Castellan Grim, the last human left inside the Hungry Keep. He holds out a ring of keys. They are warm, like something alive.

"The keep chose you," he says. "It ate the last lord." He looks at the walls, and they seem to look back. "Try to be someone it likes."]]
B.hz_architect_beast_demon_still = [[You lie still on the warm stone floor and do nothing at all. The bloods argue without you. The beast wants to eat. The demon wants to own. The builder wants to understand how a building learned to be hungry, and which wall holds the stomach.

Around you, the keep breathes. It is waiting too.

Then Castellan Grim finds you, sitting with his back against a pillar, and watches you for a long time, the way he must have watched a hundred lords.

"Most of your kind pick a side the first night," he says. "Usually the hungry one. You didn't." He rubs his eyes. "Interesting. Dangerous, but interesting. The keep doesn't know what to make of you either."]]
B.hz_architect_beast_demon_rise = [[You stop trying to hold everything at once. One blood surges up, and the others go quiet, like a crowd when a king walks in.

The keep feels it at once. Every wall leans toward you. If it is the beast, you smell every living thing within the walls and your mouth waters. If it is the demon, the keep becomes yours, a weapon the size of a hill. If it is the builder, you see where to lay new stone so that it can never stop growing.

Castellan Grim watches you change and takes one careful step back, his hand on a sword he knows is useless.

"A keep that feeds itself," he says. "Except now you are only part of that, and the keep is the rest." He swallows. "Are you sure?"]]
B.hz_architect_beast_demon_both = [[Hungry Gate: that is what the old castellans called it, the first harmony of the Fortress Fiend. You learn it on the battlements, with your palms flat on the stone.

The beast in you feels the keep's hunger. The demon in you holds it by the collar. The builder in you finds the place in the walls where the hunger lives, a great vaulted chamber under the gatehouse, and shows you how to feed it something other than people: old iron, rain, the slow rot of the hill.

The keep shudders. Then, for the first time in a hundred years, it is quiet.

Grim stands on the battlement and listens to the silence and laughs, a short cracked sound. "A keep that feeds itself," he says. "Now we find out what it is for."]]
B.hz_architect_beast_demon_reckon = [[Three armies come in the spring. Three banners on three hills: a duke's, a sect's, a demon warlord's. For once they have agreed on something. The Hungry Keep has eaten too many of their sons, and it is going to burn.

They light the fires at dusk. The smoke rolls up the walls.

The keep is hungry. Three armies is a great deal of food. You can feel it in every stone, the hunger rising like a tide.

Castellan Grim is on his knees in the courtyard, begging you not to let it eat. And the keep is begging you too, in the creak of every gate and the heat of every wall, to let it.]]
B.hz_architect_beast_demon_end_uni = [[You do not let it eat. You teach it, instead, fast, under siege: stone and rain and old swords, rust and ash and the fires the armies light against it. The keep eats the siege engines. It eats the arrows. It eats the fire.

Then you open the gates.

The three armies' wounded are lying in the mud below the walls. You carry them in. Grim carries them in. Soon the soldiers of three banners are lying side by side in the warm halls of the keep that was meant to eat them, and the keep holds them gently, like a dog holding an egg.

It becomes a hospital. The finest in the province. It bites only the people who come to hurt it. Castellan Grim grows old in it, grumbling about the noise.]]
B.hz_architect_beast_demon_end_pow = [[You let the keep eat.

It takes the three armies in one night. The fires go out. The banners go down. In the morning there is only mud and silence on three hills, and the keep is very warm.

Then it stands up.

You feel it from the throne room: the foundations pulling free of the hill, the great slow lurch, the courtyard tilting. The Walking Citadel takes its first step, and the ground shakes for twenty miles.

Some years later it crosses the border. The border is never seen again. Castellan Grim walked out of the gate the night it first stood, and nobody knows where he went.]]

-- Emperor of Four Gates (architect + beast + demon + human)
B.hz_architect_beast_demon_human_wake = [[You wake in a city with four gates and a throne in the middle, and you are sitting on the throne, holding four keys.

The keys are different. One is bone, one is red iron, one is plain bronze, one is carved from a single stone. Through the great windows of the throne hall you can see the four gates, north, south, east, west, and through each a different kingdom: forests of beasts, red cities of demons, the rice fields of men, the grey peaks where the stone-folk build.

Chancellor Mei bows. Exactly as low as the keys require: not a hair less.

"Every kingdom bows to the keys," she says. "Only fate does not bow." She straightens. "Yet. Shall we begin, Majesty?"]]
B.hz_architect_beast_demon_human_still = [[You sit very still on the great throne and do nothing at all. The four bloods in you argue without you, a council of four with no chair. The beast wants the forests. The demon wants the red cities. The man wants to be liked. The builder wants to tear the throne hall down and build it properly.

The four gates stand open. Envoys gather at each, waiting.

Then Chancellor Mei comes in, with tea, and sits on the step below the throne, and studies you.

"Most emperors pick a gate the first night," she says. "They favour one kingdom, and the other three begin to sharpen knives. You didn't." She sips her tea. "Interesting. Dangerous, but interesting."]]
B.hz_architect_beast_demon_human_rise = [[You stop trying to hold everything at once. One blood surges up and the others go quiet, like three councillors when the fourth draws a sword.

And one of the four gates swings wide on its hinges, all by itself, and the other three groan shut.

Through the open gate you see your kingdom now: only one. Only beasts, or only demons, or only men, or only stone. It is simple and bright. The other three kingdoms press against their closed gates, and you hear them, faintly, beating on the wood.

Chancellor Mei watches you change and takes one careful step back from the throne.

"Only fate does not bow," she says. "Except now you are only part of what bows to you. Are you sure?"]]
B.hz_architect_beast_demon_human_both = [[Four Seals: the old emperors called it that, the first harmony of the Emperor of Four Gates.

Chancellor Mei teaches you with the keys. You hold all four at once, in both hands, and turn them together, and the four bloods in you turn with them. The beast and the demon and the man and the builder, all speaking in one voice for the first time.

All four gates open at once. Through each, the envoys see the same thing: an emperor who is one of them. They kneel together, four kingdoms on one floor.

"Every kingdom bows," Mei says quietly, and she is not bowing now, she is watching you with something like hope. "Only fate does not, yet. Now we find out what you are for."]]
B.hz_architect_beast_demon_human_reckon = [[A fifth gate appears in the city wall overnight.

Nobody built it. It is just there in the morning, between the north and east gates, a tall door of no material anyone can name. None of your four keys fit it. Behind it, something is knocking. Slow, patient knocks, one every hour, and each one shakes the whole city.

The four kingdoms are terrified. Their envoys crowd your throne hall, each demanding you do something, each sure the other three are to blame.

Chancellor Mei stands at the fifth gate with her hand on it, listening.

"It is fate," she says, "come to collect." She looks back at you. "I always said it did not bow."]]
B.hz_architect_beast_demon_human_end_uni = [[You do not lock the fifth gate. You open the other four.

All four, wide, and you go down from the throne into the square and stand there, and you call the four kingdoms in. Beasts and demons and men and stone-folk, crowding the square shoulder to shoulder, more than the city has ever held, terrified and curious and close.

When the fifth gate opens, fate comes through, and finds no emperor on the throne to bow. Only a crowd. Ten thousand faces of four kinds, all looking at it.

It stands there a long moment. Then it leaves.

The city is never an empire again. It becomes a crossroads, where four peoples trade and quarrel and marry. Mei becomes its first mayor, and complains about it for forty years.]]
B.hz_architect_beast_demon_human_end_pow = [[You meet fate at the fifth gate, alone, with all four keys in your fist.

It is a long night. In the morning, fate bows.

The fifth key forms in your hand from the dust of the gate. The circle closes: five gates, one throne. Nothing in the world comes in or out of the city without your key. Nothing in the four kingdoms happens without your seal.

Chancellor Mei serves you for the rest of her life, perfectly. She never again calls you anything but Majesty. On the day she dies, she asks you one question, which is whether you remember what it felt like when something did not bow. You do not.]]

-- One of All Roads (all five)
B.hz_architect_beast_demon_human_weaver_wake = [[You wake in the middle of a town where every road in the world meets.

You are sitting on the edge of a stone fountain. Roads run out from the square in every direction, more roads than there should be room for: a mountain path, a city street, a forest trail, a river towpath, a red road into a demon country, a thread of light that runs straight up.

Xian is sitting beside you on the fountain's edge. No disguise. No White Room. Just Xian, in the sun, eating a peach, juice running down its wrist.

"Five paths," Xian says. "They were always one path. You are the first one ever to walk all of them." It looks at the peach, not at you. "I'm a little nervous, honestly."]]
B.hz_architect_beast_demon_human_weaver_still = [[You sit very still on the edge of the fountain and do nothing at all. The five bloods in you argue without you. It is very loud. The beast, the demon, the man, the builder, the weaver: five voices, five hungers, five roads, all pulling.

Travellers pass through the square. Some of them look at you strangely, as if they can hear it.

Xian finishes its peach and sits with you, swinging its feet.

"Most of your kind would have picked a road by now," Xian says. "There have only been a few, but they all did. The first night. You didn't." It turns the peach stone over in its fingers. "Interesting. Dangerous. I made you, and I'm still not sure what you are."]]
B.hz_architect_beast_demon_human_weaver_rise = [[You stop trying to hold everything at once. One blood surges up, and the other four go quiet.

And all the roads but one go dark.

The square is still there. The fountain is still there. But four roads out of five have simply faded, the way a path fades in fog, and only one leads out of town now: yours. Bright, simple, certain.

Xian stands up from the fountain and takes one careful step back. It looks, for the first time since you have known it, afraid.

"Five paths," it says. "They were always one path." It looks at the fading roads. "Except now you are only part of that. Are you sure?"]]
B.hz_architect_beast_demon_human_weaver_both = [[Five Breaths: Xian calls it that, though it admits it just made the name up.

It teaches you by the fountain. Breathe in, and feel the beast. Breathe in, the demon. The man. The builder. The weaver. Five breaths, one after another, and then the hard part: all five at once.

It takes all day. At sunset you do it. For one moment every blood in you breathes together, and every road out of the square lights up at once, gold, as far as you can see.

Travellers stop and stare. A child claps.

Xian is very quiet. "That is what you are," it says at last, softly. "That is what I hoped for." It wipes its eyes with a sticky hand. "Now we find out what it is for."]]
B.hz_architect_beast_demon_human_weaver_reckon = [[Xian asks you one question.

It has asked you many questions, in the White Room and on the roads since. Hard ones, strange ones, unfair ones. But this one is different. You can see it in the way it holds itself, very still, the peach stone clenched in its fist.

It is the only question Xian has ever been afraid of.

"Now that you have walked every road," it says, "will you leave any for anyone else?"

Behind it, every road in the world runs out of the square. You can feel them, all of them, the whole world's paths, every one leading to and from this fountain. They are yours, if you want them.

Every road in the world waits for your answer.]]
B.hz_architect_beast_demon_human_weaver_end_uni = [[You give the roads back.

Every one. To whoever needs it: the farmer, the runaway, the pilgrim, the child who has not yet chosen. You open your hands and let them go, and they go out from the square like water from a broken dam, into the world, to everyone.

Xian finishes its peach. It looks at the stone for a while, and then it holds it out to you.

You plant it in the fountain.

The Meeting Place becomes a town where every traveller in the world stops, once in their life. They drink at the fountain, under a peach tree that never stops fruiting, and they are changed a little, and they go on, down whichever road is theirs.]]
B.hz_architect_beast_demon_human_weaver_end_pow = [[You keep them. All five roads, and every road that branches from them, everywhere. One walker.

Xian does not argue. It looks at you for a long moment, the peach stone in its hand, and then it nods, once, and drops the stone in the fountain, and walks away down a road that fades behind it as it goes.

The world goes on. People still walk. They still choose, or think they do, at every crossroads and every fork.

But every path in the world now leads, sooner or later, to you. And at night, in the square, you sometimes hear a sound like someone weeping, very far off, down a road you closed.]]

-- Maker of Monsters (architect + beast + demon + weaver)
B.hz_architect_beast_demon_weaver_wake = [[You wake in a workshop under a mountain. Lamps on chains. Benches heaped with gears and bones and coloured thread. And all around you, things you have made and do not remember making.

A lion with brass gears for a mane, purring like a clock. A bird made of knives, folded carefully on a perch so it cannot cut anything. And a small sad creature stitched together from patchwork, one button eye and one glass one, who comes shuffling over with a cup of tea held very carefully in both paws.

"You're awake," says Patch. "Good." It hands you the tea. "The sect's hunters found the door last night. They say we're abominations." Its button eye looks at you. "Are we?"]]
B.hz_architect_beast_demon_weaver_still = [[You sit with the tea going cold in your hands and do nothing at all. The bloods in you argue without you. The beast wants to make teeth. The demon wants to make an army. The builder wants to make them better, stronger, finer. The weaver wants to tie every creature here to you with threads that never break.

Your creations sit around you in the lamplight and wait.

Patch climbs onto the bench beside you, very carefully, and looks at you the way you might look at a strange new tool.

"When you made the others, you always knew what you wanted them for," it says. "You don't, tonight." It tilts its head. "That's interesting. And dangerous. And a bit nice."]]
B.hz_architect_beast_demon_weaver_rise = [[You stop trying to hold everything at once. One blood surges up and the others go quiet, like a workshop when the master walks in.

And every creature in the room changes with you. The lion's gears grind faster. The knife-bird unfolds. If it is the beast in you, they bare teeth. If it is the demon, they line up like soldiers. If it is the builder, you see how to take them apart and rebuild them stronger. If it is the weaver, they all turn their heads to you at once, on their threads, like puppets.

Patch watches you change and takes one careful step back. Its stitches pull tight.

"No hand but its own," it says. "That's what you told me, when you made me." It holds its paws together. "Except now you are only part of that. Are you sure?"]]
B.hz_architect_beast_demon_weaver_both = [[Stitched Titan: the old makers called it that, the first harmony of the Maker of Monsters. Patch calls it "when you're all here at once".

You learn it at the bench, with a broken thing Patch brings you: a little clockwork hare with a cracked leg. The builder in you mends the gear. The beast in you knows how a hare should run. The demon in you gives it the will to. And the weaver ties nothing at all; you leave the thread loose, so it can run where it likes.

The hare runs. Out of the workshop, up the tunnel, into the night.

Patch watches it go. "You didn't keep it," it says, wondering. "No hand but its own." It turns its button eye on you. "That's what you are. Now we find out what it is for."]]
B.hz_architect_beast_demon_weaver_reckon = [[The hunters break in at midnight. Fire and blessed nets, and a dozen disciples in white with prayers written on their blades. They come down the tunnel singing.

Your creations look to you. All of them: the lion, the knife-bird, the patchwork things, the clockwork hares. They would fight to the last stitch for you. You can see it. They would lose.

And you could make them stronger. Tonight. Right now. The builder in you sees exactly how: more teeth, more knives, less tea. You could make them win.

By making them worse.

Patch stands in front of you with a kitchen knife in both paws, shaking.]]
B.hz_architect_beast_demon_weaver_end_uni = [[You cut every leash.

Every thread that ties every creature to you, all at once, with one snip. And you open the back tunnel, the one the hunters do not know, and you tell them: go. Be whatever you like.

They scatter into the world. The lion, the bird, the hares, the patchwork things. Each one free and strange, choosing its own shape, its own road.

The hunters find an empty workshop and a maker with nothing to command.

Centuries later, beast-tamers in a dozen provinces argue about where the gentle patchwork beasts came from, the ones that bring you tea if you are kind to them. Patch stayed, of course. It was always going to stay.]]
B.hz_architect_beast_demon_weaver_end_pow = [[You remake them that night. All teeth and no tea.

The builder works fast and the demon works cruel and the beast knows exactly where to put the claws. By the time the hunters reach the bottom of the tunnel, your creations are not gentle any more. They are not anything any more, except hungry, and yours.

The hunters never leave the mountain.

Neither does anything else, after that, until you open the door. Patch is still there. You remade it too. It does not bring tea now. It stands by your bench and waits for orders, and sometimes, when you are not looking, it touches the place where its button eye used to be.]]

-- Warden of the Valley (architect + beast + human)
B.hz_architect_beast_human_wake = [[You wake in a valley where every creature has a door.

A rabbit burrow with a carved lintel. A beehive with a tiny brass hinge. A fox den with a little bell hung on a string. Even the anthills have porches. You are lying in long grass at the bottom of the valley, and the whole place hums with small lives, coming and going through their doors.

A woman with a deer's ears kneels beside you. Gatekeeper Ama. She holds out a great ring of keys: hundreds of them, tiny and huge.

"The warden died," she says. "The valley chose you." She looks up toward the pass at the head of the valley. "There are refugees at the pass tonight. Human ones." Her ears flatten. "The valley isn't sure it has a door for them."]]
B.hz_architect_beast_human_still = [[You lie still in the long grass and do nothing at all. The bloods in you argue without you. The beast in you wants the valley kept for its creatures, as it always was. The man in you can hear the refugees at the pass, children crying. The builder in you is already counting stones for walls, or doors.

Evening comes. The valley's doors close one by one, a tiny chorus of latches.

Then Gatekeeper Ama finds you, and sits in the grass, and looks at you the way you might look at a key that fits no lock you know.

"Most wardens pick a side the first night," she says. "Creatures or people. You didn't." She twitches an ear. "Interesting. Dangerous, but interesting."]]
B.hz_architect_beast_human_rise = [[You stop trying to hold everything at once. One blood surges up and the others go quiet, like a meadow when a hawk's shadow passes.

And the valley's doors answer you. If it is the beast, every door in the valley swings shut and locks, and the creatures behind them press close, safe, together. If it is the man, the doors fly open, all of them, and the burrows and hives and dens stand bare to the wind. If it is the builder, you see the valley as a fortress, every door a gate.

Gatekeeper Ama watches you change and takes one careful step back. Her ears are flat against her head.

"Every creature has a door here," she says. "Except now you are only part of that. Are you sure?"]]
B.hz_architect_beast_human_both = [[Shelter: that is what the old wardens called it, the first harmony of the Warden of the Valley.

Ama teaches you at the hive with the brass hinge. You put your hand on the little door and feel the bees behind it: the beast in you knows their fear, the man in you knows their need, and the builder in you sees how the door could be wider without being weaker.

You make it wider. The bees come out. They do not sting you.

By the end of the day you have built three new doors in the valley: one for a lame fox, one for a heron, one for nobody yet. Ama looks at the third one for a long time.

"Every creature has a door here," she says. "That's what you are. Now we find out what it is for."]]
B.hz_architect_beast_human_reckon = [[Two thousand people are fleeing a war, and the only road out runs through the valley.

You can see them from the ridge: a long grey line of carts and walking people coming down from the pass. Old men. Mothers. Children carrying children. They have been walking for a month.

The creatures are afraid. Humans have never been kind here; the valley remembers every trap and every fire. Every door in the valley is shut tight, and behind them the animals are shaking.

And behind the refugees, on the far side of the pass, there is smoke. An army is coming.

Ama stands beside you with the ring of keys. She holds it out to you.]]
B.hz_architect_beast_human_end_uni = [[You build two thousand doors in a week.

You do not sleep. Ama does not sleep. The beavers help, and the moles, and the refugees themselves once they understand: doors in the hillsides, doors in the trees, doors in the riverbank. A door for every family.

The valley takes them in. And when the army comes over the pass, it finds a valley where every stone, every hive and every burrow is shut against it. Two thousand human doors, and ten thousand creature doors, all locked at once, and not one opens.

The army leaves.

When the war is over, the humans stay. They learn to knock. Their children grow up with deer's-eared neighbours and bees that do not sting, and Ama teaches the first of them how to carry the keys.]]
B.hz_architect_beast_human_end_pow = [[You lock every door.

Every burrow, every hive, every den, and the great gate at the pass, the one that has not been shut in a hundred years. You turn the key yourself.

The refugees reach the gate at dawn. They knock. They knock all day. Behind them, the smoke grows.

Some of them die at the pass. The rest turn back into the war.

The valley stays as it was for ever: beautiful, untouched, full of small creatures going in and out of their little doors. No human ever finds the way in again. Ama gives you back the keys the next morning, every one, and walks out over the pass alone.]]
return B
