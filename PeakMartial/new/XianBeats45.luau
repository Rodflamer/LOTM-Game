-- XianBeats45 (part 73): the mixed-blood roads, three of three, and the choices that every one of the roads has.
local B = { _came = {} }
local function add(id, w, t) B._came[id] = B._came[id] or {}; table.insert(B._came[id], { w, t }) end
local function R(k, rule, pull, face, hold, hungry)
	k = "hz_" .. k
	add(k .. "_rise", "Let it rule", rule); add(k .. "_rise", "Pull back and hold them all", pull)
	add(k .. "_both", "Face what is coming", face)
	add(k .. "_still", "Get up and hold every blood", hold); add(k .. "_still", "Get up hungry", hungry)
end

B.hz_beast_demon_human_weaver_still = [[You stop.

You wouldn't think that it was much. You put one foot down, and you don't pick up the other.

It's like shutting a dog in. They go mad, all four of them. There's a wood over there! There's a city, with a gate, and they've left it open! There's a house, says one of you, it's only a little further, there's a lamp. And one's got hold of so many ends that it's just making a noise like a kettle. Your legs shake. You've got to hold on to your own knees.

You go on standing there. The dust comes down. There's a beetle crossing, and he's been trying to get past your foot; he goes round it. Some pilgrims come by with a donkey. "Are you lost?" they say. You tell them that you don't think so.

You can see your footprints, coming along behind you. You'd never looked. One of them's got a puddle in it, and a bird's having a bath.

Sister Dust has gone on a hundred yards before she knows. She comes back. She walks right round you.

"I've been going for fifty-one years," says Sister Dust. "I eat as I go. I was married on this road, and we did it at a trot." She's still got her feet moving, up and down, on the spot. "I didn't know that you could do that. Does it hurt?"

"It's awful," you say.

She looks at your feet. She looks at hers. She gets the left one to be still, and she's got her tongue between her teeth. She keeps it there while you could count five.

"There's a view!" says Sister Dust.]]

B.hz_beast_demon_human_weaver_rise = [[One of you says "that way". The rest of you are too tired to say anything.

The road goes thin. It'd been a good wide road, with turnings, and people sitting about on walls. Now it's got just the width of you. It's running straight out in front, and you're going along it so fast that there's a wind.

You've never been so sure. There's somebody there, and you're past them. There was a bridge. There's a cart with its wheel off, down in the ditch, and a man who's got his shoulder under it; he shouts something, and by the time that it's got to you you're two fields away, and you couldn't say what it was. It might have been "Hi".

It's a while before you notice that there's only one lot of footsteps.

You look round. That's not a thing you do. She's a long way back, Sister Dust, and she isn't hurrying. She's got down in the ditch. She has got her back under that cart.

You could wait. You'd just have to let your heels come down. You're up on your toes, though, you're leaning, and it's all there in front of you, it's so nearly there.

She's got it up. She's wiping off her hands. She puts one of them over her eyes, to see where you are, and she doesn't wave; she only looks, like somebody on a beach, watching for how far out it's gone.]]

B.hz_beast_demon_human_weaver_both = [["Side by side," says Sister Dust. "You keep going along in a string, like ducks."

So you try it. You let them all up level. There's one with its nose in the air: it'll rain at about four. There's one that's watching the hedge. There's one of you that says good morning to everybody, and it wants to know how their mother is. And the last one's walking backwards. It's looking at where all of them are off to, and going "oh!" now and then, and "mind out".

It's good company. You'd never thought of it like that. You had always been in such a hurry to get away from each other.

There's a village, and there's a cart in it with one wheel off, and a woman standing there with her hands on her hips. You don't stop; you just go round by the cart. You've got your back under it, and the one who watches hedges has got the pin. The one who talks has found out that she's called Bei. The one who's going backwards ties something on to something. You've gone on again. It can't have been a minute.

It's a mile before you look over your shoulder. That's Sister Dust's doing, she had got you by the ear. You can still see it. They've all come out to look at the wheel. There's somebody carrying a table. It looks as if it might be going to be a party, and they don't know why either.

"That's you," says Sister Dust. "That's what's behind you. It's been like that for miles, you never see it." She lets go of your ear. "Open Sky, my mother called that. She said there were some people who left a door open wherever they'd been." She walks on a bit. "I'd like to know what mine looks like," she says. "I daren't, though."

It rains at four. And round about five, the road does something that you've never known it do. It gets to a gate.]]
R("beast_demon_human_weaver",
	"You turn round again. It's only a little further. It's always only that.",
	"You put your heels down. It nearly has you over. You go all the way back, all four of you, and it's uphill; and she says, \"There's another one at the bottom of the lane.\"",
	"It's a wooden gate, and it's got a town in it. They've all come out. Somebody's been keeping a dinner warm.",
	"\"Everybody seen it?\" you say. You wait until they've all had a look. Then you pick up your foot, and it's the four of you that put it down.",
	"The lamp's gone on, in that house. Or it's the gate, or it's the wood. One of you has started without the rest.")

B.hz_beast_demon_weaver_still = [[You sit down in the grey grass, and you put the crook across your knees.

There's a good deal to be done. There are three hundred of them loose. You can hear it from here, it's a long way off, down under the hill; it's like hearing a school when all of the windows are open. One of you would like to go straight there. It knows how each one smells. One's thinking of what you could do with three hundred of them, if you'd got somebody in mind. The third doesn't take its eyes off the grass. There's a thread that comes out of every sheep here, and goes off to a pillow somewhere, and it's afraid of treading on one.

They crop round you. They make a sound like a person tearing up a letter. After a time one of them leans on your back. It's got nine legs, and it's shaking.

You let it. You don't look round. You've an idea that it's not used to people not looking round.

"I've had them go haring off," says Mother Sleep, on the fence. "First night, with a lantern, shouting. I've had them go home." She blinks, one eye and then the other. "The last one was very good. He was forty years at it. Then he'd a bad one of his own, one night, and there was nobody to come and fetch it."

The one that's behind you has stopped shaking. You can feel it breathe.

"What's this one?" you say.

"That?" says Mother Sleep. "Oh, that's an old one. That's the stairs with one more than there ought to be." She pulls her shawl up. "I don't think that anyone's ever sat with it before," she says.]]

B.hz_beast_demon_weaver_rise = [[You let one of them take the crook.

All of their heads come up. There must be four hundred pairs of eyes, yellow, and red, and that green; and they've all swung round to you, together, like lamps on a boat. You can feel the weight of it. They'd been a flock. You don't know what they are now. It's got a front.

You take a step, and it takes one. You find that you're smiling.

You could go anywhere with this. There isn't a door that'd keep it out. There's nobody so grand that they don't lie down at night, and shut their eyes, and lie there as soft as an egg. You think of one or two people. You hadn't known that you'd kept their names.

There's a little one that hasn't come. It's over by the fence with its face in Mother Sleep's skirts. It's the size of a cat. It's the dream that somebody has about having forgotten to feed something.

"She's frightened," says Mother Sleep.

"Of what? She's a nightmare."

"Well, yes, dear," says Mother Sleep. She's got her hand spread out over the back of its neck. She has moved round, so that there's the fence between you, and she's old, and it took her two goes to get her leg over. "She goes and frightens them, and she comes home, and there's somebody at the gate with a light, who says, that's enough now." Her big round eyes don't blink at all. "Who'd you suppose is going to say it to you?"]]

B.hz_beast_demon_weaver_both = [[It's hardly as big as a lamb. It's grey, and it's got a child's face on it, and it won't stop crying.

"That one's always got out," says Mother Sleep. "I can't do a thing with him."

You sit down on the ground. There's one of you that knows about lambs; it doesn't say hush, it makes a sort of a rumble, low down, and lets him feel it through your ribs. There's one that's got a good firm hold on his back legs. It's not hurting him. He's got to be held by somebody or he'll go off again. And the third has found his thread, and it runs it through its fingers, and says, well, no wonder.

You put him inside your coat. You go down the hill, and over a bridge, and along by a wall. It's the ninth window. He's five. He's sitting straight up in bed with the blanket in his teeth, and there isn't a light; and there's a noise in the cupboard, and it's you.

"Sorry," you say. "This is yours. He doesn't know how to do it. He thinks that he's got to stay."

You put him on the end of the bed. They look at each other. They've got the same nose.

"What you do," you tell him, "is you come in, and you go boo. And then you go home."

He thinks about it. "Boo," he says. He looks round at you. He gets down off the bed, a leg at a time, and trots away over the windowsill; and the boy says "Bye," with his mouth full of blanket. He's asleep before you've got the cupboard shut.

"Hoo," says Mother Sleep, when you've told her. She does it twice. "My gran used to talk of that. The Dream Fang, she called it. She said that the trick was to teach it to let go." She's got the small one on her knee. He's practising. Boo, he says.

Then she lifts her head. So does he. All the flock's looking the one way. There's glass breaking, down there, and there's more, it's in all the streets at once.]]
R("beast_demon_weaver",
	"\"Nobody,\" you say. It's a relief, really. You whistle, and it comes.",
	"You give her the crook over the fence. You sit down on the wet grass, and you don't get up till there are three of you again. The little one comes and smells your hand. \"That's enough now,\" you tell yourself.",
	"\"That's bottles,\" says Mother Sleep. You've got your coat on. You take the big lantern and the little one.",
	"You get up very slowly, on account of the one behind you. \"Come on,\" you say. \"You can count the steps for us.\"",
	"You can still hear them, down under the hill. One of you has got up, and it hasn't brought the lantern.")

B.hz_beast_human_still = [[You stay where you are. There's a fawn on you.

There are two of you, and you'd both like to be let alone. The one would stay here till it had grown moss. It knows where everybody is, it can hear a mole. And the other's got its head up, for the wind's gone round, and it's coming from over the hill. There's bread in it. There's a dog, there's soap. There's a woman who's calling somebody in, and she's using all of his names.

You lie there and you smell bread and you listen to a mole.

The fawn wakes up. It looks at you, nose to nose, and you can see it notice that you've got hands. It thinks about that. It goes off to find its mother, not in any hurry, and it's left a warm patch.

Granny Moss hasn't moved. You'd thought that she was a bank, at one time, and you'd put your cup on her.

"You'll have seen a fence," says Granny Moss, when the sun's gone. She starts a sentence a good while before you get it. "They've always gone and stood on one side. Or it's on the other. There was a girl who went to the village, and she was very happy, and she had shoes. There was a boy, and he's a deer." She shuts her eyes. You think that she's dropped off. "Nobody ever had a good look at the fence," says Granny Moss.

"What's it like?"

"I don't know, dear," she says. "I'm asking you."

There's an axe being sharpened somewhere. It comes over on the wind with the bread.]]

B.hz_beast_human_rise = [[You let one of you go. It slips off between the trees, and it doesn't look back.

You feel so much better. There's no more of that "on the other hand". You know which side you're on, and it's this one, and you can feel right along the edge of it like running your tongue along your teeth.

There's a child on the path.

You smell her before you see her. She's got a basket. She's come for mushrooms, she's perhaps seven, and she's come a bit further than she was told to; and there's a deer, too, just across from her, up to its knees in the fern, with its ears out. They're looking at each other. Neither of them's breathing.

It ought to be rather nice. You're trying to work out why it isn't. There's one of those two that oughtn't to be here. You take a step out, and it's just to say so.

They both look round. They've got the very same look on their faces. The basket goes one way, and the deer goes the other, and it's all crashing and then it's quiet. There are mushrooms all over the path.

"Which of them did you want to go?" says Granny Moss.

She has taken a step back. It's been going on for some time. She's got her head in as far as the eyes.

You open your mouth to tell her. You look at the fern, and at the path. It's a silly thing, but you find that you can't remember which it was that ran which way.]]

B.hz_beast_human_both = [[There's a mist on, and there are two things lost in it.

"I could go," says Granny Moss. "I'd be there on Thursday."

You go in. You can't see your own hand. There's one of you that doesn't want to see; it's got its nose down, and it's saying, here, and here, she's gone round and round, she's got a stone in her foot. You come on the deer standing up against a tree with her eyes all white. You don't say a word. You stand there too. You let her get tired of being frightened.

The other one's crying. You can hear that with anybody's ears. He's a big boy, he'd be eight, he's a woodcutter's; he has lost his dad, and his hat, and he says that he isn't crying. "No," you say. "It's the mist. It gets in your eyes. I'm the same." He holds on to your coat.

So that's the two of them. You could take her home, and then you could take him home.

You don't, though. You bring them round, very slowly, one from each side, and you're in the middle; you've got a hand on her neck, and he's got hold of your other hand. You put his where yours is.

He stops not crying. She blows down her nose. He says, "She's all hot!" She puts her foot up, just as if somebody had asked her, and he's got little fingers, and he gets the stone out.

They go in front, after that. He's got his arm over her back. You're only there for the ditches.

"Spirit Bond," says Granny Moss, when you come out into the sun. "I saw that done when I was the size of a saucer." There's a tear going down through her moss. It has some way to go. "I'd been thinking it was the fence that was in the way," she says. "It was only that there was nobody standing on it."

He has run off to find his dad. You can hear him telling it. You can hear his dad not saying anything. There's a man there with him who's got a paper with a red seal.]]
R("beast_human",
	"\"Both,\" you say. It's nearly true. You pick up the basket, and you hang it on a tree, where they'll see it.",
	"You get down on the path and you pick up the mushrooms, every one. You leave half of them in the fern and you leave half on her doorstep. That's you, and that's you.",
	"It isn't axes, in the end. It's just before it gets light, and there's a crackling, all along the edge.",
	"You get up, the two of you. You go and find it. It's some old posts, and a bit of wire, and a gap; and you sit down in the gap.",
	"One of you's been thinking about bread, or it's been thinking about moss. It gets up and goes to see.")

B.hz_beast_human_weaver_still = [[You sit down on the edge of the well and you put your hands over your ears. It doesn't do any good. You take them off again.

The hens say it's a scandal. It's the price of corn. The plum tree's telling the bucket that she's no better than she should be, the baker's wife, and the bucket says, "Which one?" Under that, there's the river. It's slower. It's only saying one thing, over and over, and you can't quite get it for the hens.

One of you is having a lovely time with the cat. One of you thinks that somebody really ought to have a word with the baker. The other's just getting tangled. It had thought it was a lot of different quarrels, it says, but look, it's all the one. Pull that, and the hens go up. There's something at the bottom of it, and it's fish.

You don't pull it. You sit there. You let everybody have their say; it's all you're good for. By about four o'clock they've run down a bit. They've started on the things that they don't generally tell people. That dog's afraid of the dark.

"You've not told a single one of them to shut up," says Old Gong. He's got a sparrow on him, and she's reading him the news. He's grinning so hard that he hasn't got any eyes. "I had wax in my ears, by dinner time, the first day. I'd shouted at a goose. And there was the one before you, and he gave them all advice!" He has to wipe his face. "They ran him out of town. It was the vegetables that started it."

You're listening to something. You put up a finger.

"What does the river want?" you say.

Old Gong stops laughing. The sparrow's stopped too.

"It's never said a thing to us," says Old Gong.]]

B.hz_beast_human_weaver_rise = [[You let go of one end, and most of the noise stops. Oh, that's nice.

There's just the one sort left. You understand it perfectly. You can hear everything that they mean and quite a lot that they don't, and you lean back against the well, and you start putting them right. You'd no idea that you were so good at it. You haven't had to stop and listen once.

You've been going for some time when somebody pulls your sleeve.

There's a dog. It's got its mouth open. It's opening it and shutting it. There's a woman, and she's doing it as well, she's got hold of a bit of rope, with nothing on the end; and there's the plum tree, and it's waving all of its arms. They're none of them making any sound that you can hear. They all of them seem to think that they are.

It's quite funny. You'd thought there was something that you ought to be doing about it.

"You've gone deaf on that side," says Old Gong. You get about half of it, you've got to look at his mouth. The sparrow's gone up off his shoulder. She's going round and round over his hat. He's backed off as far as the kites, and he isn't laughing. He's got a face like an empty plate, without it. "She says there's a kid gone in the river. She says, by the steps. She's been telling you since the clock struck."

You did hear it strike. You'd been in the middle of a sentence.

Someone's got him out. He's sitting there on the steps, with a duck. But they'd all been shouting, you can see that from their faces; and they're all looking at you, the way you'd look at a bell that somebody had taken the tongue out of.]]

B.hz_beast_human_weaver_both = [["It's the cat and the dog, to start with," says Old Gong. "If you can do those two you could do emperors."

She's up on the roof, and he's in the road. They've been at it for eleven years. You sit down on a crate in between.

You don't say anything. It's the first bit, and it's a good deal harder than it sounds. She's got a list. It's in order. She goes right through it, and you nod, and the one of you that's got a tail can feel just where it hurts. Then it's his turn. He's not got a list. He's only got the one thing, and he keeps on coming back to it, he says "And then she looked at me." You find him the word for that. He's so struck with it that he has to sit down.

And the one that's got hold of the ends has been following them back. It's gone round by the baker's, and in under a cart, and there's a Tuesday. There's a fish. It was on that wall. They'd each come round the corner, and it was gone, and there was the other one.

"Neither of you had it," you say. "It was a heron."

Nobody says anything for a bit. A hen says "Well!"

She comes down off the roof. She does it as though she'd been meaning to come down in any case. She walks past him, quite close, and stops, and looks at the wall. He's got his tail going so hard that it's knocking over the brooms.

Old Gong laughs till somebody has to hit him on the back. "It's called Listening," he says. "That's all that they ever called it! They'd come from nine provinces to learn it off my teacher, and he'd tell them, it's Listening, and they'd say, yes, but what's the secret?" He mops his eyes. "And he'd say, there, you see?"

It's quiet, all down the street, they're thinking of who they might not have asked. So you can hear it now, under the bridge. It's been very patient. It's got a good deal louder since the snow began to melt.]]
R("beast_human_weaver",
	"You go on with what you were saying. It's a good point. They'll be glad of it one day.",
	"You sit down on the wet steps next to him, with your hands in your lap. \"I'm sorry,\" you say, three ways. \"Tell me again.\" The duck goes first.",
	"You go down and put your feet in it. \"All right,\" you say. \"What is it?\" It says that this used to be its meadow.",
	"You get up off the well, all three of you, and you go and find the baker, the cat, and a fish.",
	"There's one of you that has been biting its tongue since breakfast. It's thought of a very good answer to the hens.")

B.hz_beast_weaver_still = [[You lie in the straw. You put your nose down on your paws, and you put one paw on top of your nose.

It gets in anyhow. It's tomorrow. It's all over the place, it's like when there's a stew on. A man's going to take a purse. He hasn't thought of it yet. He's asleep. That bay mare's going to come down on the hill, on the wet bit, and there's a child who'll go in off the ford in April with a boat made out of a shoe.

Your legs are running. You're lying down, and they're running. That's the one of you. It just wants to be let off, it'll fetch it, it'll fetch the lot! And there's the other, and it's got its ears back. Every one of those smells has a bit of a fork in it, it says. Look, here. It goes off that way as well. It's ever so faint. You'd miss it if you ran.

So you make your legs lie down. It takes both of you.

There's a boot, and it's Huo with your supper. He's put an egg on it. He squats down by the gate, and you hear his knee go, and he puts his hand in and finds the place behind your ear.

"They break their teeth on that gate, the first day," says Huo. "I sit up with them. There's not a thing you can do, they can smell it, and nobody's going." He's got a scar that goes right across his face; it pulls his smile over to one side. "You had it by noon, didn't you? You sat up. I saw you. And you lay down again." He's not scratching any more, he's only got his hand there. "What did you do that for, girl? Boy? What've you got?"

You can't tell him. You haven't the mouth for it. You look at him, and you look at the mare.

He's a good long time working it out. Then he gets up, with his knee cracking, and he goes to see about her shoe.]]

B.hz_beast_weaver_rise = [[You let one of you off the lead.

The gate's not even shut. You go through that town like a stone through a window. Here! It's so strong, it's laid down in the road like a stripe; you don't see any people, they're only places that the smell goes round. It's up the steps, it's through a door, it's behind the flour. You've got it! You've got it by the sleeve, and you hold on, and you're so happy that your whole back end's going.

They come up with lanterns. Everybody's shouting.

He's about sixteen. He's flat against the wall. He's got his hands up, to show you, and there isn't anything in them.

"He hasn't done anything," says a woman. She's got flour in her hair. "What's he done? He was in his bed!"

It's tomorrow that he does it. It's as plain as plain. You look round for Huo, to see him be proud. He's there. He's got the lead in his hand, and he isn't coming any closer, and he's gone a bad colour.

"Leave it," says Huo.

You don't understand. You've got it! It's here.

"Leave it," he says. "He's only thinking about it. I've thought about it." He has gone down on one knee, a good way off, and he's holding out his hand flat, the way you'd do for one that you didn't know. "There were two of you that I used to feed," says Huo. "There was one who'd look at a thing first."]]

B.hz_beast_weaver_both = [[Huo takes you out on the market road, on the long lead. It's a fine morning. There's a stall with sausages.

You get it by the milestone. It's tomorrow, about ten. There's the mare, there's that wet bit. There's a cart, and it goes over; and there's something small under the wheel that's got a red hat.

You're off. You've got the driver, he's by the pump, he's only having his breakfast. You could have him down before he'd finished his mouthful. It's what you're for.

The lead goes tight. It isn't Huo. It's you. Hang on, says the other one. It'll only be some other cart. Go back and smell it again. And you do; it's horrible, but you go back, the both of you, with your noses side by side, and you go over it an inch at a time. And there's the place. It's about as big as a doormat.

You go and lie down on it.

"Come on, you daft thing," says Huo. He gives a pull. You've gone as heavy as a sofa.

You're there all day. You're there all night. It rains. He's put his coat over you. In the morning there's the mare, and there's the cart, and there's the driver, saying what he thinks of dogs; and he's got to go round by the mill. It's nearly ten. A red hat comes along the road and steps over you. She gives you a bit of her bun.

And that's all. That's the whole of it. Nothing happens.

Huo's looking at the wet patch in the road, and at the hill, and he looks after the hat. You can see him do the sum. He sits down next to you in the mud.

"My old dad had a name for it," he says at last. "Scent of Thread. He'd had one dog in his life that could do it. He said you'd never know, you'd only notice after a bit that you hadn't been sad." He's got his arm round your neck. "They'll never give you a medal," says Huo. "There's nothing to put on it."

There's somebody standing at the end of the road, by the court. He's in black. He's been watching the two of you, and he's got a paper in his hand.]]
R("beast_weaver",
	"You don't let go. You've got it. Somebody's going to say \"good dog\" in a minute.",
	"You open your mouth. It's the hardest thing that you've ever done with it. You go and put your head under Huo's hand, both of you, and he's shaking.",
	"It's the Magistrate. He bends down, and he holds the paper under your nose. It smells of smoke, and flags; and it smells of eggs.",
	"You get up, and you both shake. Then you eat the egg. You leave him the yolk, because he likes it.",
	"You've tried. It's all still there, it's so strong. Your legs have started without you.")

B.hz_demon_human_still = [[You sit on the floor between two shelves, with your back to one and your feet up against the other. You've got your hands in your sleeves.

You're starving. It's in the same place as when you want your dinner. It'd be so easy; there's a red one, by your ear, it's got a chain on that a child could undo, and it knows how the sun was lit. One of you can read its spine from here. There's a price there. A FRIEND, it says. And that one says, whose? And it's not a joke, it's only asking if it's got to be one of yours.

The other one of you has got its eyes shut. It's saying over some people's names. It hasn't got very many, it's only been here for two days.

The lamp goes down. It gets so dark that you can hear them. They rustle, it's like a wood.

"I had to take the last one's shoes off him," says Librarian Yan, "to see who he was." She's brought a fresh lamp. She feels for the floor with her foot, and she sits down over against you, and the light goes up on the bandage. "He'd only been in for the one night. He'd read eleven. He was so happy! He told me what the moon's for. He asked if I knew whose boots those were."

She puts her head on one side. She's listening to your hands.

"They're in your sleeves," says Yan. "Now, that I've never heard. What are you doing with them?"

"I'm counting who I'd miss," you say.

It's quiet for quite a time. Then she puts out her own hand, and pats about, and finds the end of your sleeve.

"You might put me down," says Librarian Yan. "If there's room."]]

B.hz_demon_human_rise = [[You let one of them off, and it's quiet in your head. It's as quiet as a house when the visitors have gone.

You're standing in front of a shelf with a book in your hand. You're not worried any more. You're not going to have to ask anybody anything. You know what ought to be done about this place, right down to the last page.

You've got the lamp in the other hand. You're not sure when you picked that up.

"Who's there?" says somebody.

It's a boy, he's one of the scholars from upstairs. He's come down in his socks. He's got a bit of bread and a pencil, and he shouldn't be here, and he's pleased to have found anyone at all. "Is it all right if I look at just the one?" he says. "It's for my sister. She's got a cough."

You look at him. It's a very simple sum. You've only to work out which column he goes in.

You don't say anything, and you see him begin to go backwards. He does it a step at a time. He's left his bread on the shelf.

"I can hear you doing it," says Librarian Yan. She's come up at the far end, with one hand on the wood. She doesn't need the lamp, and she's stopped just where the light does. "It's got a sound. It's like a pen, when someone's going down a list." Her fingers have found the bread. They stay there. "There were two people down here breathing. I'd got used to it. One of them always used to say good evening to the books."]]

B.hz_demon_human_both = [["That one," says Librarian Yan. "It's a small one. It won't have your arm off."

It's about as big as a matchbox. It's got a chain that's as thin as a bracelet. You turn it over, and there on the back, in brown ink: ONE MEMORY.

Go on, says one of you. It's practically undone the clasp. It'd give it anything. It's got hold of the whole bunch, it's holding out that summer, and the dog, and what your mum's kitchen smelled like.

Not that one, says the other. Give it here.

You sit down on the ladder, the two of you, and you go through them. It takes most of the night. There are some that you'd forgotten you'd got. There's one right at the back, and it's got its face to the wall. You're nine. You're in a corridor, on a chair, and your feet don't touch. Somebody's going to come out and tell you something, and they don't, and they don't.

You've carried that about for years. You don't know that it ever did you any good.

Would that do? you ask. You both hold it out. The book sniffs it.

It opens. It's got four lines in it, and you read them. They're about what the dark's made of; and you laugh out loud, for it's so simple, and it's rather kind. When you look up there's something you'd been going to be sad about. You feel for it, like feeling for a step. There's only floor.

"What did you give it?" says Yan.

"I don't know," you say. "It can't have been much good."

She smiles, under the bandage. You can tell, the edges go up. "It's called a Void Inscription," she says. "They teach it upstairs, as a theory. They've always wanted to know whose memories you'd use." She puts the little book back, and does up its chain. "I gave my eyes," says Librarian Yan. "It was for a recipe."

She's got her head up. You can hear it as well. It's a long, long way below you, and it's like a big bird getting up. It's pages.]]
R("demon_human",
	"You've got his column. You put him down in it. It's a relief when the breathing stops being two.",
	"You put down the lamp, and you put down the book. \"Good evening,\" you say to the shelf. It comes out like a rusty hinge. You go after the boy with his bread.",
	"The bell goes, upstairs, and stops halfway, as if whoever was ringing it had forgotten what it was.",
	"You take your hands out of your sleeves. \"I've got nine,\" you say, \"with you.\" You get up, the pair of you, and you ask which is the smallest book she's got.",
	"She takes the old lamp away. It's pitch dark. One of you has got hold of a chain, and it only wants to know if it's loose.")

B.hz_demon_human_weaver_still = [[You sit on the floor, and you keep your mouth shut.

They come anyway. You're only not saying them. There's a flood; it's a small one. There's a wedding, and it'll be a mistake. There's a man in the next valley who's just now putting a ladder up against a tree. You put both your hands over your mouth.

One of you's in a rage. A hundred times, it says! A hundred times, and every one of them right, and have they so much as sent a card? One of you would just like somebody to come in and sit down. And the third has got the ladder by the foot. It can see exactly where it'll slip. It's looking round, to see if there's anybody that it could tell.

There's Pei. They're doing under the altar. They've got a way of going round you with a broom as though you were a pillar, and they've done it four times.

"The old oracle used to go down to the market," says Pei, when it's nearly dark. They sit down on the step. "Every day, on a box. They'd throw things. He went on telling them till his voice went, and then he did it with his arms." They're picking at the broom. "You're not even trying."

"They won't believe me," you say. It's the first thing you've said all day.

"I know that," says Pei. "I just thought that you might want to say it to somebody." They look at your bowl. "Are you going to eat that?"

You push it over. You wait until they've got their mouth full.

"There's a man with a ladder," you say.

Pei looks at you. They chew. They get up, and they put the bowl down very carefully on the step, and they go off down that hill like a hare.]]

B.hz_demon_human_weaver_rise = [[You let one of you do the talking.

It comes out so loud! It goes round the whole valley, you can hear it hit the far side. There's a cow lying down that gets up. And you don't stop there: you go down the steps, with your sleeves flying, and out into the road, and there are people coming out of their houses. They're looking at you. They're all looking at you. They've got their mouths open.

It's wonderful. You've wanted this for so long that you hadn't known it was there; it was only what you were shaped like.

You're not sure what you're telling them. It doesn't matter. It's good, it's got thunder in it. You've got your hand up. You think, I'd only have to say a thing hard enough. I'd only have to say it, and then it had better be true.

"There isn't a fire at the mill," says somebody. "You said that there's a fire at the mill."

It's Pei. They've got in front of you. They've got the broom held across them, in both hands, and they're ten years old, and there's ink on their nose.

"I went and looked," says Pei. "I ran. There isn't one. You're always right." Their chin's going, but they've not moved out of the road. "You look like you were waiting for there to be."

You look down at the mill. It's just sitting there, by its pond. It's full of dry flour, there's a lamp in the window. It wouldn't take much.

They're all of them watching to see what you'll say.]]

B.hz_demon_human_weaver_both = [["Say it slower," says Pei. "And do it to me, not over the top of my head."

You sit down on the step, so that you're level. You've got one, it's been banging on your teeth since breakfast.

"The well's going to go dry," you say. "It's in three days."

You feel the one of you who shouts take in a breath. You put a hand on its arm. You feel the one that wants to be liked start to say "if that's all right". You shake your head at it.

"Why?" says Pei.

Nobody has ever asked you that. You don't know. You turn round, inside, to the one that doesn't say very much; and it's been sitting there the whole time with its lap full. Here, it says. Look. It holds up the end, and you take it, and you give it to Pei.

"There's a stream under the hill," you say. "It's what the well drinks from. And there's a badger, and he's been digging. It's gone round the other way. It'd come up by the split willow now, if you were to try."

Pei's got their eyes screwed up. You can see it go in.

"Well, that's just sense," says Pei. They get up. They tell the miller's wife, over the wall, and they do it in about nine words, with the badger. She tells her sister. By the evening there are six men down by the split willow with their shirts off, and somebody shouts, and there's a cheer.

They go home past the shrine. They're all muddy, and they're all talking. There's not one of them who looks up.

"Black Verse," says Pei. "That's what's on the wall, behind the mop. It's what they called it when it got through." They've come back with two bowls. They've put the big one down by you. "Doesn't it make you mad? They think it was the badger."

You think about it. You've got your mouth full. It's still hot.

You were going to say no. But there's one come up behind your eyes, and it's red; it goes from one side to the other, and it hasn't got an edge. You put the bowl down.]]
R("demon_human_weaver",
	"\"There will be,\" you say. You say it as hard as you can.",
	"You shut your mouth. It's like shutting a door on a wind. You sit down in the road, all three of you, till you're lower than Pei. \"There isn't a fire,\" you say. It's the first thing that they've ever believed.",
	"\"What?\" says Pei. \"What is it? Say it slow.\" You can't find a small enough piece to begin with.",
	"They're back in an hour. \"He'd only got to the third rung,\" says Pei. You get up, all three of you, and you ask if there's any more rice.",
	"Nobody else comes. It gets quite dark. One of you's still got its mouth full of it, and it's had enough of the taste.")

B.hz_human_weaver_still = [[You put your hands in your lap, and you sit on them a bit.

There are thirty coats on that wall. They've all got something to tell you. There's one of you that would like to have them all down off their pegs and put its arms round them. There's the other one, that's looking at that grey one's cuff. If you took out three stitches there, he'd never have met her. You could do it with your teeth.

The bell doesn't ring. He's still outside. He goes up and down, and up and down, and he gets as far as putting his hand on the door. He's got a parcel. You see him look at the sign, and you see him read it again, in case it might say something else.

You don't call him in. You don't know what you'd do with him.

Auntie Lo does a sleeve. She does another. She bites off her thread, and puts her spectacles up on her head, where she'll never find them.

"There's a girl used to work for me," she says, "she'd got a needle in her hand before her hat was off. Such quick little fingers! She did eleven people before supper. They were all as good as new." She's hunting about for her glasses. "They'd come in, and stand there, and they'd say, did I leave something here? I never knew what to tell them. She'd mended it so there wasn't a mark."

You take them down off her head and you put them in her hand.

She looks at you through them for quite a time.

"It itches, doesn't it?" says Auntie Lo. "It's here, in the thumbs."

"It's dreadful," you say.

"Good," says Auntie Lo. She gets up and puts a chair for him by the stove, so that he'll see it through the glass.]]

B.hz_human_weaver_rise = [[You let one of them have your hands.

It's a treat to watch. You've got the grey one down, and it's done, and you've got the next. You're not even looking. They're all so badly made, people, they're all pulled about; and it's nothing, it's a tuck here, it's a bit let out there. You can't think why she takes such a time over it.

You've done nine. They're hanging in a row, and they look lovely.

The bell rings, and it's a man come for his. He's stout, and he's got a watch chain. He puts it on, and he does up the buttons. He says that it's a very nice fit. He gets as far as the door.

"I came out for something," he says. He's looking at the street. "There was somebody I was going to go and see. I go every Sunday. I bring her," and he looks at his hand; and he's got some flowers in it. He turns them round. They're only small. You can see him wonder who they belong to.

He puts them down on your table. He thanks you again. He's whistling when he goes out.

"That was a black one," says Auntie Lo. "It had a tear right down it. He'd ask me just to look at the lining." She's on the far side of the table, and she has the big scissors, and she's holding them by the blades, against her front, as if you were somebody's toddler. "I never charged him for it. He only wanted it kept from getting worse."

You look at the flowers. You did that very neatly. You can't see where the join was.]]

B.hz_human_weaver_both = [[It's a little jacket. It's blue. She'd made it herself, the mother says, and she's got no idea how he's done it; and it's all gone at the shoulder.

You put your thumb there. It's a playground. There are four of them, and there's a song they've got, and it's got his name in it. He's six. He'd thought that it was a nice song, to begin with.

You have to stop for a minute. Auntie Lo gives you a cup of something, and doesn't ask.

"Now, there's a thing you'll want to do," she says.

You do want to. You could take those four apart like a bit of knitting. And you could take out the whole afternoon, he'd never know. You've got the needle in your hand, and there's the one of you who's crying, and there's the other one, that's gone very quiet, and it's looking at the edge of the cloth. There's an end there. It isn't tied to anything. It goes off over the wall, to a boy with big ears, who's watching. He'd got as far as opening his mouth.

You don't take anything out. You draw it together, and you do it soft, so that there's some give. It'll show. He'll feel it with his finger when he puts it on, and it'll be a bit sore, and then it'll only be a bit thick. And when you come to the last stitch, the both of you do that one. You catch in the end.

It's a week before she comes back. She's got a pie. She says that she doesn't know what it is you did, but there's a child called Bo at her house, and he won't go home. He's got the biggest ears. They're building something.

"Quiet Stitch," says Auntie Lo, when she's gone. She cuts the pie. "I was forty before I did one. My hand shook so much that I sewed it to my own skirt." She gives you the bit with the leaf on. "You can't ever tell them," she says. "It'd come undone."

She looks up. There's a shape on the glass. He's been out there since six. He's got the parcel under his arm, and he's put his hand on the door; and this time the bell rings.]]
R("human_weaver",
	"\"He isn't sad, is he?\" you say. You reach down the next. There are twenty-one.",
	"You put down the needle. You run after him, the two of you, with the flowers. You unpick it there in the street, all of it, every stitch, and he sits down on the kerb. \"It's Sunday,\" he says. \"She'll wonder where I am.\"",
	"\"You'd better sit down,\" you say to him. He sits. He holds it out to you, and he's looking at the stove.",
	"You take your hands out from under you. You go and open the door, the both of you. \"You can come in,\" you say. \"I'm not going to do anything to you yet.\"",
	"Your thumbs have got hold of something. It's a cuff. You only meant to see how it was put on.")
add("hz_demon_weaver_rise", "Let it rule", "\"No,\" you say. \"I don't suppose you would.\" She's got such a lot of it, up that sleeve.")
add("hz_demon_weaver_rise", "Pull back and hold them all", "You put your hands under your arms and you hold on to yourself, both of you, hard. Then you go out and look for a girl with a broken jug. It takes you till dark to get all four of them back on straight.")
add("hz_demon_weaver_both", "Face what is coming", "\"Leave it blank,\" you say. She hangs it on the wall behind the till. It hisses at the customers for a month; and one evening it goes quiet, and gets behind the clock.")
add("hz_demon_weaver_still", "Get up and hold every blood", "You write WHOSE? on it. Then you get your coat, all of you, and you go out to look for a man with his hat on the wrong way round.")
add("hz_demon_weaver_still", "Get up hungry", "It's so warm, in your pocket. There's one of you wondering what two of them would feel like.")

-- the choices that all twenty-six have
local PN = {
	architect = "You ask the one that measures things. It's been waiting to be asked. It's got a list.",
	beast = "You shut your eyes and you follow your nose. It's surprising how much of the day it's already found out.",
	demon = "You turn round to the one that wants things. It gets up, and stretches, and says that it'd thought you'd never ask.",
	human = "You go with the one who remembers the flat, and the chair. It isn't sure of anything. It'd like to know what everybody's called.",
	weaver = "You let the quiet one go in front. It's got hold of the end of something, and it gives it a small, thoughtful pull.",
}
for _, k in ipairs({ "architect_beast", "architect_beast_demon", "architect_beast_demon_human", "architect_beast_demon_human_weaver", "architect_beast_demon_weaver", "architect_beast_human", "architect_beast_human_weaver", "architect_beast_weaver", "architect_demon", "architect_demon_human", "architect_demon_human_weaver", "architect_demon_weaver", "architect_human", "architect_human_weaver", "architect_weaver", "beast_demon", "beast_demon_human", "beast_demon_human_weaver", "beast_demon_weaver", "beast_human", "beast_human_weaver", "beast_weaver", "demon_human", "demon_human_weaver", "demon_weaver", "human_weaver" }) do
	local w = "hz_" .. k .. "_"
	for p, t in pairs(PN) do if ("_" .. k .. "_"):find("_" .. p .. "_", 1, true) then add(w .. "wake", "Follow the " .. p:sub(1, 1):upper() .. p:sub(2) .. " in you", t) end end
	add(w .. "wake", "Hold every blood at once", "\"All of you,\" you say. There's a good deal of shuffling. Somebody treads on somebody. But when you put out your hand it's got everybody in it.")
	add(w .. "wake", "Lie still and let the bloods argue", "You shut your eyes again. If they want something, they can come to some arrangement about it.")
	local first, last = k:match("^%a+"), k:match("%a+$")
	for _, x in ipairs({ first, last }) do local d = ({
		architect = { "Climb to the old mountain temple", "There's one of you that has heard about some steps. There are nine hundred, it says, and there's not a mason living who could tell you how they're held up. You say you're only going to look." },
		beast = { "Follow your nose to a spirit spring", "There's water somewhere. It's a long way up, and it's so clean that it's got hardly any smell at all; it's more like a place where there isn't one. You've gone before anybody can ask you to stay." },
		demon = { "Follow the smell of blood-money", "You'd know that smell anywhere, though you've never smelled it. It's coins that somebody didn't want to be seen with. It goes off downhill, after dark, and so do you." },
		human = { "Walk to a human town", "There's smoke, beyond the hill, the sort that comes out of a chimney. Somebody down there's burning the toast. You hadn't known that you could miss that." },
		weaver = { "Follow a loose thread to a healer", "It's caught on your sleeve. You'd thought that it was yours. You give it a pull, and somewhere a good way off somebody coughs, and you go along it, winding it up on your fingers." },
	})[x]; if d and (x == first or first ~= last) then add(w .. "wake", d[1], d[2]) end end
	add(w .. "still", "Walk away to the Three Winds", "You get up quietly, so as not to have to explain. They're still arguing when you're a mile down the road, but they've started to look at the view.")
	add(w .. "still", "Keep lying still", "You stay where you are. It's what you're good at. It goes on for some days, and what gets you up in the end isn't any of you.")
	add(w .. "rise", "Take this power to the Sealed Throne", "You don't say goodbye. There's a white gate, on a plain, they say, that nobody's ever got open. You'd like to see it try.")
	add(w .. "rise", "Ride the feeling", "You don't steer. It's like running down a hill. You'll find out what's at the bottom when you get there.")
	add(w .. "both", "Find the others like you", "There's a hall, somebody's told you, where they keep people who are more than one thing. They keep them in cages. You find that you've put your boots on.")
	add(w .. "both", "Take your harmony to the Three Winds", "You go down the road in step, for once, the whole lot of you. Somebody inside is humming.")
	add(w .. "both", "Wait, and grow", "You don't hurry it. You do the small things over again, every day, until you can do them with your mind on something else.")
end
return B
