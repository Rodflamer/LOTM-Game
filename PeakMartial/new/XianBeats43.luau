-- XianBeats43 (part 73): the mixed-blood roads, one of three. The night you lie still, the hour that one blood has its way, and the first thing you do with all of them: each road has its own.
local B = { _came = {} }
-- what you chose, in this road's own words: let it rule, pull back, face it, get up with all of them, get up hungry
local function R(k, rule, pull, face, hold, hungry)
	k = "hz_" .. k
	B._came[k .. "_rise"] = { { "Let it rule", rule }, { "Pull back and hold them all", pull } }
	B._came[k .. "_both"] = { { "Face what is coming", face } }
	B._came[k .. "_still"] = { { "Get up and hold every blood", hold }, { "Get up hungry", hungry } }
end

B.hz_architect_beast_still = [[You don't get up. It's warm, and nobody's told you to.

There are two of you in here, and they've both got plans. One would like to go down another sixty feet and pull the hole in after it. The other has found a beam in the next gallery that's a thumb out of true, and it can't leave it alone; it keeps on going back, like a tongue to a tooth. You lie in between them like a child in the back of a cart.

Tick, tick, goes somebody's pick, a long way up.

Something small comes in, and turns round twice, and goes to sleep on your foot. It's a fox kit. It has got the wrong burrow. After a while there are four of them.

"They don't do that," says Old Bristle. She's filling up the whole of the doorway, and she may have been there for some time. "I've had builders. They'd have been up by now, and moved my larder. I've had diggers, and we never saw them again, only the heap." She looks at the kits. She looks at your foot. It went dead an hour ago, and you haven't moved it. "So what are you?"

You say that you don't know. You say it quietly.

"Hm," says Old Bristle. She lies down across the door, to keep the draught off.

Tick, goes the pick. It's nearer.]]

B.hz_architect_beast_rise = [[You let go of one of them. It's a relief, like taking off a boot.

There's nobody arguing. There's only the one of you, and it knows just what the hill's for. You're up, and you're along the gallery, and your hands are going before you've finished thinking. You've had an idea about the roof. You've had an idea about the way in. It goes so fast, with nobody saying "but".

You've done forty feet when you run into something soft. You put it to one side. You do another ten.

"That was the moles' front room," says Old Bristle.

You look round. There's a family of moles on the heap behind you, in the order that you'd put them down in, holding a lamp.

"I'm not saying that it isn't good work," says Old Bristle. She's keeping her voice level. She's got herself between you and the nursery, and she's done it as though she just happened to be going that way. "It's quick. I've never seen quicker. Yesterday you'd have knocked."

It's true. You would have. You try to think what for.]]

B.hz_architect_beast_both = [["Shut your eyes," says Old Bristle, "and put your hands on it, and don't be clever."

It's the lowest tunnel. It's only earth, with a root through it. You put your claws in, and there's the one of you that can feel which way it wants to come down. And there's the other, and it's got its mouth open to say something about angles.

"Both," says Old Bristle. "At once. You wouldn't chew first and then swallow for the rest of the day."

It takes until you're too tired to be careful. Then your hands go in, and the arch is there. You hadn't dug it and then shored it up. It came out like that. You go on, and it goes up behind you as fast as you can crawl, dry and round and sweet, and it smells right.

You've done a whole gallery by the morning. The young ones have come to look. One puts his ear to it, and jumps.

"It's breathing," he says.

It is, a bit. It leans over to him. It has had a sniff, and it's found out that he lives here.

"The old ones used to call that a Living Wall," says Old Bristle. She's scratching her back on it, up and down, with her eyes shut. "A wall that growls. I'd thought they'd made it up." She stops. You can both hear it, overhead: it isn't picks any more. "That's just as well," she says.]]
R("architect_beast",
	"You don't knock on anything else. By the time that the drill comes through there's only the one of you at home.",
	"You go back, and you put the moles' room to rights, and hang their lamp up. It takes twice as long. You let it.",
	"You send the kits down to the bottom, and you go up to the top, and put your hand on the last bit of hill there is.",
	"You move your foot at last. Four kits fall off it. \"Right,\" you say, to both of you, \"we're all getting up.\"",
	"One of you's been waiting for the other to drop off. It gets you up without waking anybody.")

B.hz_architect_beast_demon_still = [[You stay on the floor. The floor goes up and down.

There are three of you, and you'd have thought that one at least would have some sense. There's one that wants its dinner. There's one who's looking at the walls the way you'd look at a big stupid horse, and wondering where you'd put the bridle. The third would like to know where a building keeps its stomach. It isn't being rude. It's very interested.

It gets dark. All the way round you the stones are doing what you're doing. They're lying quite still, and listening, and hoping that somebody's about to say.

There's a slurp, down by the gate.

"That's rats," says Castellan Grim. "I give it the rats. It lets me think that it doesn't know." He has slid down the pillar until he's sitting. His armour's got soup on it. He's looked after eleven lords here, he tells you, and each one was shouting for something before he'd got his boots on, and it was generally meat.

"I had a speech for you," he says. "It's about restraint. You've gone and lain there restraining yourself for nine hours, and I don't know where to put it."

Something rubs against the sole of your foot. It's a flagstone. It's like when a dog that you don't know leans on you, and you can't tell if it likes you or if it's only seeing how heavy you are.]]

B.hz_architect_beast_demon_rise = [[You let one of them have it. The other two sit down.

Oh, it's simple. You don't know what you were making such a fuss about. You get up off the floor, and the whole of the keep gets up along with you. All of the doors come open, in a row, as you walk down to them. You haven't touched one. You wanted the kitchen, and here's the kitchen.

There's a boy in it. He does the pots. He's perhaps eleven, and he's got his back to you, and he's singing.

You're only looking at him. You notice that the door has shut behind you. You notice that the floor has tipped a little, just there, so that he has had to put out his hand and hold on to the sink.

You hadn't told it to do that. It had only felt you look.

"Tam," says Castellan Grim, from the scullery, extremely gently. "Come over here to me, there's a good lad. Leave the pot." He holds out his hand until the boy's got hold of it. He never once takes his eyes off you.

"It does what its lord wants," he says. "I ought to have said so. It isn't what you say that it goes by."]]

B.hz_architect_beast_demon_both = [["Under the gatehouse," says Grim. "I've never been in. I've only heard it."

It's as big as a church, and it's wet, and it's empty. It's got ribs. There's a sound that goes round and round in there like the sound in a jug, and it takes you some time to see that it's coming from you as well.

You sit down in the middle of it, all three of you.

One of you knows what it's like to be as hungry as that. It puts its hand on the wall and says so. One has got the thing by the scruff, and it won't let go, and it isn't being unkind; somebody's got to. And the one who's been so interested has got its sleeves rolled up. Look, it says. It doesn't have to be people. Nobody has ever tried it on anything else.

You start it on the old portcullis. It chews that for an hour. It has the rain off the roof. There's a whole hill underneath that's been quietly rotting for a thousand years, and you show it where to put its roots.

It gives a great shudder, right up to the flags. And it stops. You hadn't known how loud it was.

You come up on to the battlements, and there's Grim with his helmet off. He's got his head on one side.

"I can hear an owl," he says. "I've been here for thirty-four years. I didn't know we had an owl." He laughs, and it cracks in the middle. "The old castellans had a word for that. The Hungry Gate. They'd only written down that it was possible. They never put down how."

Then he puts the helmet back on, for he can see further than you, and there's a good deal of dust on the road.]]
R("architect_beast_demon",
	"You stop asking the other two. The kitchen door shuts, and this time you'd meant it to.",
	"You go down on your knees on the kitchen floor, and you hold the lot of them, hard. The floor goes flat. Tam picks up his pot.",
	"\"That's three lots of flags,\" says Grim. You tell the gate to sit. It sits.",
	"\"All right, that'll do,\" you say, and it's to the floor as well. You get up, all three of you, and you ask Grim if there's any soup.",
	"The one that wants its dinner has got up. You find that you've come along.")

B.hz_architect_beast_demon_human_still = [[You sit on it. It's all you do. It's a very hard throne.

It's like being the table at somebody else's quarrel. One wants to be out in the forest with its shoes off. One's looking at the red gate, and it's got a sort of a smile. One hopes that everybody will like you. The fourth has seen how they've hung the ceiling, and it thinks somebody ought to go to prison.

Down in the hall there are envoys at each of the gates. They've brought you things. There's a man with a bear. They're all watching your hands, to see which key you'll pick up first.

You put your hands under your legs.

It goes on until the candles are down to the last inch. The bear's asleep. At last there's nobody there but Chancellor Mei; and she comes up with a tray, and stops, and does a thing that you're nearly sure isn't allowed. She sits down on the step.

"There's always one gate that they look at," she says. "They don't know they've done it. I've seen a war start from it. It was a glance." She pours. She has brought four cups, and she looks at them, and you can see that she hadn't meant to. "I've been watching your eyes since noon, Majesty. You looked at the bear."

"He looked tired," you say.

"He belongs to the envoy of the south," says Chancellor Mei. "He was a present." She writes that down.]]

B.hz_architect_beast_demon_human_rise = [[You let one of them have the chair. The rest get down off it.

There's a noise like a cart going over a bridge. Three of the gates have swung to, all by themselves; and there's one of them wide open, with the sun coming in, and they're cheering.

They're your people. It's so clear. You can see right along the road to the first of their villages, and there's a girl on a wall there, waving a cloth. They like you! They had thought that you'd be somebody else's. You're on your feet. You've waved back.

It's only that there's a sort of a tapping.

It's coming from the other three. It's quite faint, it's a very good thickness of door. It isn't angry. It might be somebody who's been shut out by mistake and thinks that you can't have noticed.

"That was four hundred years' work," says Chancellor Mei. She's standing by your elbow, and she's looking at the gates, and for once she hasn't bowed at all. "It took less than a breath, I counted. I expect they'll send the children home first." She squares up the papers in her arms, though they were square already.

"Will Your Majesty want the other keys?" she says. "Or shall I have them put away?"]]

B.hz_architect_beast_demon_human_both = [["Now turn them," says Chancellor Mei.

"Which?"

"I've written eleven books about that," she says. "They're all of them wrong. Just turn them, dear."

You've got the four in your two hands, and they won't go. It's bone against bronze, and it's iron against stone. They've each got their own way to turn, and they hate each other. You try it nicely. You try it fast. You take your crown off, for it's been slipping, and you put it on the floor.

And it's the one that hopes everybody will like you who thinks of asking the others. What does it feel like, your end? So they tell you. It's the first time that they've done it one after another, and nobody's interrupted. You hadn't known that the red one was frightened of being laughed at.

You turn your hands over. They go round like butter.

All four of the gates come open. They've each got an envoy in them, with a sulk on; and they look up the hall, and you can see each one of them see it. It's an emperor. It's one of theirs. They're so pleased that they've started to kneel before they notice who's kneeling next to them.

There's a pause. Somebody says "After you," in Beast.

"Four Seals," says Chancellor Mei, under her breath. "It's in the oldest of the songs. I had put it down as a thing about stationery." She picks up your crown, and dusts it, and doesn't give it back to you just yet. She's looking at the wall, between the north gate and the east. "Has that crack always been there?" she says.]]
R("architect_beast_demon_human",
	"\"Put them away,\" you say. The tapping goes on for a bit longer, and then they go home.",
	"You go down the hall by yourself, in your socks, and you put your shoulder to the first of them. It's very heavy. Somebody on the other side begins to pull.",
	"It isn't a crack by the morning. It has got a doorstep.",
	"\"Four cups,\" you say. \"That's about right.\" You drink the lot of them, one each, and you stand up.",
	"One of you has seen a gate that it likes. You've looked at it. It's too late, you've looked.")

B.hz_architect_beast_demon_human_weaver_still = [[You sit on the edge of the fountain. You've got five opinions, and they're all of them shouting.

It's like a coach party. They've every one of them seen a road. That one goes to the woods! That one goes to a city, and it hasn't got much of a wall. There's one with a nice inn. There's one with a really dreadful bridge on it, that you could fix. And there's the last one of you, that says it's all the same road, if you'd only hold still a minute and look at the back of it; and nobody can hear it for the rest.

A woman goes by with a goose. She gives you quite a wide berth.

Xian has finished its peach. It gets up on the edge next to you, and it swings its feet.

"I had a bet with myself," it says, "about which you'd take." It holds up the stone. "I've had one or two who came near to being you. There was a very nice boy. They'd each gone off up some road before I'd wiped my hands. They were so sure! You could see the backs of their heads getting smaller." It turns the stone round. It doesn't seem to know what it's supposed to do with it, and it's looking about for somewhere to put it. "I've never got as far as the evening with anybody. I haven't anything planned."

The lamps are being lit. You sit there, and the five of you go on, and after a time you and Xian share a bun.]]

B.hz_architect_beast_demon_human_weaver_rise = [[You pick one. You had to, they were giving you a headache.

The rest stop. It's so sudden that your ears ring.

And the lamps go out up one of the roads. They don't go out all at once. They go one after another, from the far end, coming in towards you, as if there were somebody walking along with a snuffer. Then there's the next road. There was a man on that one, with a barrow; you'd been watching him come. You keep on looking at the place.

There's the one road left. It's a beauty. It's as wide as a river, and it's lit all the way. You can feel in the soles of your feet just how good it'd be.

"Oh," says Xian.

It has got down off the fountain. It's standing a little way away with its hands held in front of it, and there's juice on them. You've seen it be a good many things: clever, mostly. You've never seen it look as if it'd like someone to hold its coat.

"No, it's quite all right," it says. "It's allowed. They all did it. I'd only thought." It looks up the dark one, where the man had been. "He was bringing you some melons," it says.]]

B.hz_architect_beast_demon_human_weaver_both = [["It hasn't got a name," says Xian. "Nobody's ever done it. I suppose that I'd call it Five Breaths." It thinks. "I'm sorry. I was better at names when I was younger."

You're sitting on the edge of the fountain with your shoes off. You breathe in, and it's the one with the nose. There's rain coming, and somebody's frying onions. You breathe in, and it's the one who wants things. You breathe in: that's you. That's just you, in your sweatpants. There's the one who's looking at how they've done the paving; and there's the last of them, that hardly breathes at all, and it's got hold of the end of everything.

"Now all at once," says Xian.

You can't. It's like trying to say five words. It goes on for the whole day. There's a small boy who's come to watch, and he's bringing his friends.

It's the friends who do it. One of them falls in the fountain. And you laugh, and you've got to breathe in to do it; and everybody's there.

It goes quiet, right round the square. All the roads have lit up. They're gold, they're lit all the way to the end, each one, as far as you can see and round the corner. There's an old woman a mile away who's looking at her own feet.

The boy in the fountain claps.

Xian isn't saying anything. It has got its back to you. "I've something in my eye," it says. "I believe it's peach." After a while it says, not very loudly, "I did hope, you know. I'd got to where I didn't like to look."

It wipes its face on its sleeve. It's still got the stone in its hand. "There's a thing that I'll have to ask you," says Xian. "I've been putting it off."]]
R("architect_beast_demon_human_weaver",
	"\"I don't like melon,\" you say. You start up the bright one. Xian doesn't come.",
	"You go and stand at the end of the dark one, and you call. It takes a good bit of calling. Then there's a squeak, a long way off, and it's a barrow.",
	"\"Go on, then,\" you say. It takes hold of its own thumb. You've never known it to need so long to begin a sentence.",
	"\"All of you, or nobody,\" you say, out loud. A man selling hats says that he's sorry, he'll come back.",
	"The one that shouts the loudest has got you by the hand. You leave the end of your bun.")

B.hz_architect_beast_demon_weaver_still = [[You drink your tea. That's all you do. There's a leaf in it.

They're looking at you. There's the lion, there's the bird, and there are eleven of something with wheels. They've all got their faces turned up to you, those who have faces. You made them. They think that you must be about to say why.

You've four people in your head who'd be glad to. They ought to have more teeth, says one. There ought to be more of them, says another, in lines. One would like to have the lion's back off again, just for a moment, it knows what that rattle is. The last has got a reel of something so fine that you can't see it, and it's only waiting for you to say the word, and then nobody in this room would ever be able to leave you.

You don't say it. The tea goes cold. The lion turns round three times and lies down with a clank.

Patch gets up on to the bench by you. It takes some time, for it has got a short leg. You remember now that you'd run out of blue.

"You always did it for something," says Patch. "You'd say, I want one that can guard a door. You'd say, I want one that can carry." It's looking at its own paws. "I never liked to ask what I was for. I thought perhaps you'd forgotten."

You think about it. You go right back.

"I think that I just wanted somebody to have tea with," you say.

Patch doesn't answer. Its button's gone all shiny. After a bit it puts its head down on your arm. It weighs about as much as a hat.]]

B.hz_architect_beast_demon_weaver_rise = [[You let one of them do it. You've been so tired, and it has such steady hands.

They all stand up. It's the lion, and the bird, and all of the small ones. They've done it together, on the same beat. You hadn't said a word. You lift your hand, to push your hair back; and there are sixty paws go up.

It's wonderful. You'd never thought of it as noisy in here, but it was, it was all ticks and snuffles. Now there's just the one sound. You could take them anywhere. You could have them take each other to bits, and they'd hand you the screws.

There's one who's half a beat behind. It's got a short leg.

"I'm sorry," says Patch. "I'm trying. It doesn't bend." It's got both of its paws up in the air, and they're shaking. It has walked backwards until it's come up against the bench. "I don't mind doing it. I'd do it if you asked. Only you never used to do it to us from the inside."

You could fix that leg. You're looking at it. It'd be the work of a minute, and then there wouldn't be anybody out of step.

There was something that you used to say about that leg. You can't get hold of it.]]

B.hz_architect_beast_demon_weaver_both = [[It's a hare. It's about as big as your hand, it's all clockwork, and it has cracked its leg. Patch has brought it to you in a saucepan.

"It was trying to get up the coal chute," says Patch. "It does that."

You put it down on the bench under the lamp. You've got the little pliers, and you've got everybody round the table with you, for once, and it's rather nice. You all lean in. Pass me that, says the one of you who does gears. It wants to be springier than that, says the one who's run. You can feel the hungry one breathing on it, to get it warm; it's blowing on it the way that you'd blow on a spark. And it kicks.

Then there's only the thread to do. The last of you has got it ready. It has the end between finger and thumb, and it looks at the hare, and at the coal chute.

It puts the reel back in the drawer.

The hare sits up. It cleans one ear. It goes along the bench, off the end, across the lion, and up that chute like a cork; and you can hear it go tick, tick, tick, out on the hill, under the moon, and then you can't.

"You didn't keep it," says Patch.

"It wasn't stopping," you say.

Patch goes on looking at the chute. "I heard a word for that once," it says. "Stitched Titan. I'd thought that it would be bigger. I thought that it was a thing you made." It's working something out, you can see the stitches move. "I think that it's just when you're all here at the same time."

It goes to put the kettle on. It has got as far as the door when it stops. "There's singing," says Patch, "in the tunnel."]]
R("architect_beast_demon_weaver",
	"You fix the leg. It's the work of a minute.",
	"It was: \"It's how I'll always know it's you, on the stairs.\" You say it. Sixty paws come down, at sixty different times.",
	"\"Get behind me,\" you say. They don't. They've all got hold of the back of your coat.",
	"You wash up the two cups, and you roll up your sleeves, all four pairs of them. \"Now then,\" you say. \"Who's got a rattle?\"",
	"You give Patch its cup back. There's one of you that has been looking at the lion's teeth.")

B.hz_architect_beast_human_still = [[You lie in the long grass with the keys on your chest. They go up and down.

It's a nice evening. All the doors are shutting. There's a tiny click, and there's another, all the way down the valley. There's one with a bell. There's a hedgehog who can't get his to stay to, and you hear him try it four times, and then you hear him sit down against it.

There are three of you listening to that. One would like it never to be any different. One's got up on its elbow, for there's another sound, it's up at the pass, and it is somebody's baby. The last isn't listening at all; it's counting stones. It has got as far as nine hundred, and it hasn't said if it's a wall.

"You'll get damp," says Gatekeeper Ama.

She sits down with her legs folded under her. She's quiet, and her ears go round.

"The last warden went straight up and barred the pass," she says. "It was the first thing he did, and he was very good to us. There was one before him who'd let in anybody, and we lost all the voles." She turns the ring of keys over on your chest till she's found one that's hardly worn. "He made me promise I'd tell the next one which of them was right. I said I would. He'd only got a minute."

"Which was?" you say.

"I've had nineteen years to think about it," says Ama. She's listening to the baby. She's trying to look as though she weren't.]]

B.hz_architect_beast_human_rise = [[You give in to one of them. The keys stop jingling.

You know the whole valley now. It's all there in your head, like your own pockets. You only have to think about a door.

So you think about them. And every last one in the valley moves, all together, with one bang: it's like a slap. There are birds up all over the place. There's somebody squealing.

It's done, though. It's done properly, no one's going to be left wondering. You feel splendid. You put out your hand to help Ama up, and she's up already, she's a good ten feet off, she's got there without your seeing it, the way that deer do.

"There's a hedgehog," she says, "down by the stream. He was in the doorway."

You go down. He's all right. He's lost a few prickles. He's standing with his back against the bank and he's looking at his door, and he's looking at you; and it's not the sort of a look that you can give somebody a key for.

"You didn't check," says Ama. "You always ask who's in it, before you do a door. I hadn't told you to. I thought, oh, thank goodness." Her ears are down flat. "It was the first thing that you did here."]]

B.hz_architect_beast_human_both = [[It's the hive. It has a door that's about the size of your thumbnail, with a brass hinge, and there's a jam. They're all trying to get in with their shopping.

"You could make it bigger," says Ama. "They'd have wasps, though."

You put one finger on it. It hums. There's one of you who knows how it is to be small, with a wasp about. There's one that has had to stand in a queue, on a hot day, with bags. And the third's down on its stomach in the clover, with one eye shut. Suppose it's wider here, it says, and then it goes round a corner. A wasp wouldn't care for a corner.

It takes you till dinner. You do it with a hairpin. They come out and walk all over your hand, they look it up and down, and not one of them stings you.

You get rather carried away after that. There's a fox who has three legs, so you do him a ramp. You do a tall thin one, for the heron. And then you find that you've done one more. You've put it in the bank, up by the road. It's plain, and it's about as high as you are, and you'd be hard put to say who it's for.

Ama walks round it. She opens it, and she shuts it. It doesn't squeak.

"There's a word," she says. "The old wardens carved it over the gatehouse, and it's half gone. I'd always read it as Shut." She rubs at the lintel with her thumb. "Shelter. It's got more letters than I thought."

She leaves it on the latch. There's a wind from the pass, and it smells of smoke, and a lot of people's feet.]]
R("architect_beast_human",
	"You don't ask who's in it. It's much quicker. You've got a very big gate to see to.",
	"You sit in the wet with a hedgehog and a screwdriver till you've got his door to stay shut. He tries it four times. He nods.",
	"You go up on the ridge with Ama, to see how many. You stop counting at the first bend.",
	"You get up. You're soaked through. \"I'm going to want some hinges,\" you say, \"in a good many sizes.\"",
	"The ring's gone very quiet on your chest. One of you has picked out a key.")

B.hz_architect_beast_human_weaver_still = [[You sit in the flower bed with the shears on your knees. The earth's warm. You don't cut anything.

You've four gardeners in you, and they couldn't do a window box between them. There's one that's itching to get at the edges. There's one who'd like to lie down in it and roll. There's one of you that's got its nose right up to that weed, and it's saying, that's a hat. That is, it's a man in a hat. And there's the last one, who has got hold of the root, and is following it along with a fingertip, under the path, under the roses, and it's gone a bit pale.

The sun goes round. A bee gets into a kingdom, and comes out again covered with something.

Gardener Tao does the watering. It does each bed for exactly as long as the last. When it's done the whole garden it comes and sits down by you, and it's smiling; you're starting to think that it's only how its face goes.

"Everybody cuts something," it says. "It's the first day. They'd like to feel they've been of use. There was one who did a whole dynasty, and it wasn't even on the list." It looks at your shears. There's a ladybird on them. "What have you been doing?"

"Looking," you say.

"At what?"

You point. Tao bends down, politely, and looks. It looks for as long as it takes to water a bed.

"Yes, I see," says Gardener Tao. "It's green." It gets up, and dusts its knees. But it goes back by the other path, the long way round, so as not to tread there.]]

B.hz_architect_beast_human_weaver_rise = [[You let one of them do the garden.

You can see just what's the matter with it. How could you have sat there! You go down the row on your knees, and your hands are flying. This wants to come out. That wants to go over there. It doesn't hurt anybody, it's only stalks. You've never enjoyed yourself so much, and you do the whole of the south border before you look up.

It's lovely. It's just as you would like it.

There's a smell, that's all. It's quite nice, it's like cut grass. It's coming up through the clouds. You look over the side to see what it is, and there's a good deal going on down there. It's too far off to hear. They're all of them running the one way, and then they're all running the other.

"That's very vigorous," says Gardener Tao. It's behind you, with the can. It hasn't got any nearer than the sundial. It's still smiling, but it's as if somebody had asked it to hold that for a moment and then not come back. "I generally do one. I do it, and I have a cup of something, and I see how it takes."

You've got earth up to your elbows. You wipe your face. There was somebody that you were going to look out for. They'd had a hat on.

"Which bed are you thinking of doing next?" says Tao.]]

B.hz_architect_beast_human_weaver_both = [[There's a bed out in the west that nobody looks at. It's farms. It's gone a bit yellow down one side.

You kneel down to it, and you put the shears behind you, where you can't reach. You wait until you're all there.

They want water, says the one who smells things. They had some, says another, there's where it went, there used to be a stream. The one in the middle's got its ear down flat to the leaves. They're saying that it'll be next year, it tells you. They said so last year. And the fourth has found the end of it; somebody in the next bed built a mill, and he's a decent man, and he hasn't any idea.

You don't cut a thing. You take your finger, and you draw it through the earth. It's one line. It goes round the back of the mill, so that he can keep his wheel, and it's crooked, and it's about as long as your hand.

You get the can, and you tip in a drop.

It's a long way down. You all lie on your stomachs at the edge, and look. There's a glint. It's coming along by a wall; and there's a dot by the wall, and it's sat down. It has put its hands in it. It's put them on its face.

"What did you take out?" says Gardener Tao.

"Nothing."

It looks up and down the bed. It's trying to find the gap. "The head gardener that was here before the last had a word for that," it says, by and by. "It's in the shed, on the back of the door. First Furrow. I took it for a brand of string." It smiles, and there's something the matter with the smile, it's gone up more on one side. "I've been doing this for eleven thousand years," says Tao. "I don't think I ever put anything in."

It picks up the shears for you. It's got its other hand on your arm. It would like you to come and have a look at the east.]]
R("architect_beast_human_weaver",
	"\"All of them,\" you say. You hold out your hand for the can.",
	"You put the shears in the water butt. You go back along the border on your knees, and you put in what you can. It doesn't all take. You sit up with it.",
	"You go round the sundial, and along by the rice. It's got bigger. It has got a flag.",
	"You move the ladybird, and you get up. There are four of you, and there's the one trowel. You'll take it in turns.",
	"You had only meant to do the edge. Your hand's shut, and there's a snip.")

B.hz_architect_beast_weaver_still = [[You lie on your back in the nest. It's down, and starlight, and one old sock, that somebody must have thought was nice.

You don't do anything about it. One of you would like to have the whole nest out and start again with a decent base. One's gone to stand on the edge with its toes over. The third isn't in the nest at all; it's up there. It's going from star to star, testing how each one's hung, and every so often you hear it suck its teeth.

They wheel. It takes all night, and it's like being on the inside of a clock.

There's an eye on you. It's round, and it's bright, and it's about the size of a plate. It doesn't shut.

"I went off the side," says Elder Crane, when there's some grey in the east. "The first night I had wings. My mother said to wait. I went down like a brick, and I came up again on the other side of the mountain, shouting." She puts out her beak, and gets a bit of fluff off your ear. "They all do. You couldn't hold them with a rope. You're the first that I ever saw look up before you looked down."

"There's one that's loose," you say. "That blue one. It's by the handle."

Elder Crane doesn't turn her head. She has gone quite still.

"I'd hoped it was my eyes," she says.]]

B.hz_architect_beast_weaver_rise = [[One of you has got you up on the edge of the nest, and the others have stopped arguing. It's a good clear night. Everything's so near.

You put out your hand, and you've got one.

It's cold, and it buzzes. It fits right in your palm. You only wanted to have a look; and there's the next, it's hardly any further. They come off quite easily if you give a bit of a twist. You've got five of them down your shirt. They're yours. You could do this so much better than the way it's been done.

You turn round to show her.

Elder Crane has backed up to the far side. It isn't a big nest, and there's not much behind her. She's got her wings half out, and she's making herself large, as they do when there's a snake. You wonder where it is.

"There's a boat out," she says. "There, do you see the lamp? He'd been steering by that one. The one that you've got in your hand." She's trying to say it as though you were very young. "He's stopped rowing. I expect that he thinks it's a cloud."

You look. There's a small yellow light, on all that black. It has begun to go round in a circle.

It's so pretty, though. It's buzzing. It's making all your fingers blue.]]

B.hz_architect_beast_weaver_both = [["It isn't where it is that you want," says Elder Crane. "It's where it'll be. Take a twig."

You take a silver one. You stand on the edge, all three of you, and she gives you a push. You hadn't been going to ask for that.

It's a while before you've got anything to spare for the stars. Then the one of you that flies has found out how, and it's got its mouth open. And the one that sees threads says, left. Left, and up a bit. It'll be coming through here at about nine tomorrow. There's nothing there. It's just some dark, and it's got a draught in it. But the third takes hold of the twig, and feels about for a moment, as if it were hanging a picture by touch. It sets it down on nothing, and lets go.

It stays there. You fly round it twice. You'd feel such an idiot if it fell.

The next night, you're both sitting up with a blanket. Here comes the sky, creaking a little. There's the blue one, by the handle, with its bad hook, and it's slipping, and it's going to go. And it comes down gently on to your twig. It fluffs itself up. It shuffles along a bit and gets comfortable.

Elder Crane makes a noise like somebody blowing across a bottle. She's laughing. She can't stop.

"My grandmother used to call it a Star Twig," she says. "She'd do forty in a night. Forty! And I'd be under her wing, holding the bundle." She puts the wing round you. It's bald in places. "I haven't been able to get up there since before you were born. I've been lying here watching the hooks go."

She stops laughing. There's a long thin silver scratch, down in the south, going all the way to the clouds. You both watch it till it's gone out.

"That was Little Ladle," says Elder Crane.]]
R("architect_beast_weaver",
	"You reach up for the next. You've got a very big shirt.",
	"You go up with all five of them down your front, and you hang them back. You do that one first. The lamp stops going round. It goes home.",
	"\"How many hooks are bad?\" you say. She tells you. You look at how many twigs you've got.",
	"You get up, all three of you. You've found the sock, and you put it on. \"Show me the handle,\" you say.",
	"There's one of you that has been on the edge the whole night, with its toes over. You let it lean.")

B.hz_architect_demon_still = [[You stand there with your back against the wall. It's as good as a crowd.

Help, it says, just by your ear. Help, says the one next to that, a bit lower down.

There's one of you that's longing to know how they've done the vaulting. There's the other, and that one's got its arms folded, and it's thinking that you'd never have to raise your voice in here. They can both hear it perfectly well. They're each hoping the other will bring it up.

You don't stop your ears. You don't say anything to it either. What could you say? You put your hand up behind you, flat, on whoever it is.

They change the watch. There are boots, and keys, and somebody has a cough. The lamps go by. You've been there so long that you have got the cold of the wall all the way through you, and you've started to be able to tell them apart. There's a man who stammers. There's one who says "help", and then he says "sorry".

"You'll want some wool," says Warden Gaol. He's holding a bit out to you. It's clean. "It goes in your ears. I give it to all the new masons, on their first night. Those that haven't asked for it by midnight, I find them in the morning going round and round." He looks at your hand. He looks at the brick that it's on. "It's Pell, that one. He sold bad flour."

"He's stopped," you say.

Warden Gaol bends down. He listens for quite some time. The keys don't make a sound.

"So he has," he says. He puts the wool away, very slowly, in his top pocket.]]

B.hz_architect_demon_rise = [[It's a lot of work, listening to people. You let one of you stop.

There. Now it's a wall.

It's a fine one, too. You walk along it, with your hands behind you, and you see where it's weak and you see where it could go up another ninety feet. There'd be room for thousands. There's some sort of a noise in the mortar, it's like flies; and you say "Quiet," not even loudly, and it's quiet.

It's so quiet that a door opens, down at the end, and someone puts his head out to find out what has happened.

"I couldn't have done that," says Warden Gaol. "I've been here for sixty years. I've asked them nicely." He's got all of his keys held tight in his fist, against his chest, so they can't ring. He's a very polite man. It has gone right down into his bones, and it's what he's holding on to. "Might I ask you what that one's called? The one by your sleeve."

You look at it. It's a brick. It's got some marks on.

"You told me an hour ago," says Warden Gaol. "I hadn't known it myself. You'd said, that's Pell, and he's got a little girl."]]

B.hz_architect_demon_both = [["I shouldn't think it'll come out," says Warden Gaol. "They don't. It's what they're for."

You're in the lowest block, with a lamp. You've picked one that's near the floor. You put both your hands on it, and you put your forehead on it as well, for it doesn't seem right to do it standing up.

One of you listens to how it's holding. It has the whole weight of the stair on it, it's been holding that up for two hundred years, and there isn't anybody who has noticed. The other one goes in further. There's a name in there. There's what he did, and it's bad, and it had taken him about as long as it takes to shut a door. And he's hungry still. And underneath, there's something that's no bigger than a seed. It's a boy who was good at whistling.

"I'll want a stone," you say. "It can be any stone. It only has to be the same size."

You slide the one out and you slide the other in, both together, like changing a cloth without upsetting the cups. Nothing falls down. A bit of dust comes off the stair.

You've got him in your two hands. You say his name. It's the only thing you do.

He goes up like smoke. He goes up past the blocks, one after another, and through the grating at the top; and somewhere up there in the open air, somebody whistles. It's about four notes.

There isn't a sound out of the whole of Nine-Gate. They're all listening to where he went.

"My first warden told me of that," says Gaol. He's taken his cap off. "Bone Mortar. I thought it was a recipe." He turns the cap round by its brim. "They'll all have heard, you know. I'd better see to the locks." He doesn't go. "I'd better not, had I?" says Warden Gaol.]]
R("architect_demon",
	"\"It's a brick,\" you say. You've a good deal of building to do.",
	"\"Pell,\" you say. You put your hand back. It takes him an hour to believe it's you.",
	"It goes dark, the moon's gone. All along the bottom block, one after another, they've begun to knock.",
	"\"Come on,\" you say to the two of you. \"We've got a man here who sold bad flour, and I think he'd like to talk about it.\"",
	"You've been cold for such a long time. One of you knows how to stop it. It's only a matter of not minding.")

return B
