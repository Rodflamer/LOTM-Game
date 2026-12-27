-- XianWillB (v28 part 46): Will storylines 11 to 20, and the scenes where your Will grows a stage or takes the world. Data only.
-- Same shape as XianWillA.
local B = {}
B.LINES = {
{ "choir", "The Choir Inside", "The Choir at the Top of the World", { "lantern_catacomb_cave", "cursed_village", "sealed_throne_interior" }, {
	{ "They Agree With You", [[You've had one voice that wasn't yours before. Now there's a room full. They aren't shouting. That's what is new. When you want a thing, they want it as well, all together, like a crowd at a boat race, and the thing happens.

"Heave," they say, delighted, and a locked gate falls off its hinges.

"Who are you?" you ask.

There's some whispering. "We're the ones who said no," they tell you. "And nobody listened."]],
		"Ask them one at a time", "The first is a cook who was drowned as a witch. She'd like you to know that she never was one. She has been waiting ninety years to say so.",
		"\"Heave,\" you say", "\"HEAVE,\" they roar. There isn't a gate left standing in the whole street.",
		"Tell them there will be rules", "Silence. Then a very old voice says, \"Finally,\" and you hear chairs being pulled up." },
	{ "A Seat for Everyone", [[It gets crowded. The cook hums. There's a general who wakes you at four to go over an old battle. There is a child who only ever says "cold".

A physician tells you that you are ill. He's kind, and he is probably right. He's got a tincture that'll make it quiet in there by morning. He puts it on the table, in a little blue bottle.

Nobody in your head says a word. They are all looking at the bottle. You hadn't known they could be frightened.]],
		"Put the bottle away, and find the child a blanket", "You think of a blanket, as hard as you can. There is a long pause. \"Warm,\" says the child.",
		"Smash it, and laugh", "They all laugh with you. The physician backs out of the door. You can hear yourselves laughing all the way down his street.",
		"Keep the bottle, and tell them why", "\"It's so that you know I choose this,\" you say. \"Every day.\" The general clears his throat. He stops waking you at four." },
	{ "The One Who Isn't Like the Others", [[He's been at the back. He's got a pleasant voice, and he never gives a name.

"They only want to be heard," he says. "It's sweet. You and I could do a great deal more than that." He shows you: a road with everyone who has ever hurt you walking along it, towards you, on their knees.

The cook has stopped humming. "He wasn't let in," she whispers. "He was here when we came. He's not one of the ones who said no. He's what we said it to."]],
		"Tell the others to stand behind you", "They shuffle up close. You can feel them there, four hundred deep, all of them shaking, none of them leaving.",
		"Ask him to go on", "He's very good company. By the end of the week you have stopped hearing the cook.",
		"Say it yourself. No", "They say it with you. It's the loudest thing that has ever happened inside a head. When it stops, there's an empty chair at the back." },
	{ "The Village That Sings", [[You hear them before you see them. It's a whole village, and every person in it is humming the tune the cook hums.

They had a madwoman here once, they tell you. She said there were people in her head, and that they were sad. They put her down the well. And ever since, the whole village has heard them.

They aren't frightening. They've got very gentle eyes. "You've got them too," says a girl. "Have you got my gran?"]],
		"Ask inside if anyone knows her", "\"Is that little Ping?\" says somebody, very faintly, near the back. You pass on every word, until it's dark.",
		"Take their voices as well", "They come to you like birds to a thrown handful of corn. The village goes quiet. The girl looks up at you, and then down the well.",
		"Go down the well", "There is a skeleton at the bottom with her fingers in her ears. You sit next to her, and all of you, inside and out, sing until she takes them out." },
	{ "What the Throne Is Made Of", [[The Warden will not let you pass. It's never done that before.

"I hear them," it says. "I know some of those voices." The great head comes down, level with yours. "I'll tell you a thing I've never told. The Throne isn't stone. It took ten thousand people to seal the world. They did not all say yes."

Inside you, one by one, they are standing up.

"That's us," says the cook. "That's where the rest of us are."]],
		"Ask the Warden to open the door", "It doesn't move for a long time. Then it steps aside, and as you go by you hear it say, to all of you: \"I am sorry.\"",
		"Go through the Warden", "Four hundred voices heave. It takes the Warden a hundred years to grow that arm back.",
		"Call to the ones in the stone", "You put your mouth against the wall and say: we're here. And the mountain, all of it, draws in its breath." },
	{ "The Loudest Room in the World", [[Your hand is on the seat. Ten thousand of them are in there, packed like seeds, and every one is still saying the same small word that nobody listened to.

Yours are pressing up against the inside of your skin. They want to go home. They want to stay with you. They want, some of them, to break it, and let the world find out what it's been standing on.

They have gone quiet, though. They're all waiting for you to say. It's odd. You had thought you were the mad one.]],
		"Ask every one of them", "It takes eleven days. You don't sleep. You write down each answer. Not one of them, when it comes to it, wants the world to end.",
		"Break it", "Stone goes. They come out like bees. For one night the whole world hears what you hear, and in the morning nobody will ever call you mad again.",
		"Sit down among them", "You don't sit on the Throne. You sit in it, as you would in a crowd, and shift up, and make room." } },
	{ "The Choir at the Top of the World", [[It sings now, instead of humming. You can hear it from the road.

They go in and out as they like. Some have gone on, through a door that the Warden holds open for them. The cook's stayed. So has the general, who has finally won his battle, with a great deal of help. There's a rota for who keeps hold of the world, and it's always full, because this time they were asked.

The physician came up to see. He listened for a while. Then he took the little blue bottle out of your hand, and put wild flowers in it.]],
		"You still aren't quite well. You know the shape of it now, and it knows yours. On the bad nights four hundred people sit up with you, and somebody small says, \"Warm?\"",
		"There is an empty chair at the back that no one will sit in. Some nights, when the rest are singing, you'd swear you can hear someone there, tapping his foot in time." } },

{ "wounds", "The Road Back Through", "Through, Not Over", { "refugee_road", "ashfall_village", "sealed_throne_interior" }, {
	{ "The Same Bend in the Road", [[You know this bend. There's a split pine, and a white stone. You passed it an hour ago, and the hour before that.

The third time, you stop. The air on the far side of the pine is a different colour. It's the colour of the worst day of your life. You can smell it.

You've walked away from that day for years. You were getting quite good at it. It looks as if your Will has got tired of helping you walk, and has turned the road round.]],
		"Sit down by the stone until your hands are steady", "It takes until evening. When you stand up, the pine's a little nearer.",
		"Walk the other way", "The other way there's a split pine, and a white stone.",
		"Go through", "You don't decide to be brave. You only decide to stop deciding. The light changes." },
	{ "Yourself, Then", [[There's somebody standing in the middle of it, just where you stood. They're smaller than you remember. You'd always thought of them as having been old enough to know better.

They look round. They can see you.

"Are you here to do something?" they say. And you understand that this is what they were thinking, the whole time, that day. You'd forgotten. You had been looking up the road for somebody to come.]],
		"Kneel down so that you're the same height", "\"I'm late,\" you tell them. \"I know I am.\" They lean on you. They weigh almost nothing.",
		"Ask them why they didn't fight", "They look at the ground. You have asked them that every night for years. They've never had an answer.",
		"Stand between them and it", "It goes through you as it went through them. But this time it goes through you first." },
	{ "The One Who Did It", [[You had thought you'd remember the face. It's an ordinary face.

You can do anything you want here. This is your day, and your Will is ten times what it was. You could put out the sun. The one who did it is standing there with their hands hanging down, and they don't even look cruel. They look like someone in the middle of a bad morning.

Behind you, the smaller one is watching, to see what people do.]],
		"Tell them what it cost", "You say all of it, out loud, down to the smallest thing. You don't need them to understand. You needed to hear how long the list was.",
		"Do to them what they did", "You do it, thoroughly. When you look round the smaller one has covered their eyes.",
		"Make them go away", "You don't break them. You only will them small, and then smaller, until they are just something that happened." },
	{ "What You Built on Top", [[There's a house here that wasn't here before. You built it. You know every board.

It's got no windows on the side that faces that day. There is a lock on it, and a second lock, and a joke that you tell so that people don't ask about the locks. There's a sword by the door. It's a good, strong house. It has kept you alive.

You have been very cold in it for a long time.]],
		"Put in a window", "Only a small one. The light that comes in is that colour, at first. Then it's just morning.",
		"Burn it down", "It goes up like paper. You stand there with nothing round you in the wind, and you think: too soon. That was too soon.",
		"Thank it", "You put your palm on the wall, and mean it. The locks open by themselves. It turns out they had only been waiting to be told it was over." },
	{ "The Throne Has a Crack", [[The road comes out, of all places, in the hall under the mountain.

"There," says the Warden, and shows you. It's right down the back of the seat where nobody would see it, a crack as long as your arm. "It's from the first day. We never spoke about it. We said that it was perfect. Every time the world has shaken, it's been there."

It lays a finger as thick as a gatepost along the crack, very lightly.

"It hurts, I think," it says. "I didn't know that I was allowed to ask."]],
		"Ask it", "You ask the oldest thing in the world where it hurts. And it tells you, in a low hum, for a very long time.",
		"Tell the Warden to leave it hidden", "The Warden takes its finger away. \"Yes,\" it says. \"I expect that you'd know best.\"",
		"Put your hand in the crack", "It fits. You feel your own wound and the world's, edge to edge, and neither one closes. But they hold each other's sides." },
	{ "Taking Them Home", [[The smaller one has walked with you all the way. They're worn out. They've been standing in that road for so long.

"Is this where we live?" they ask, looking up at the hall.

You'd thought that this would be the part where you said goodbye to them. You had a speech. You look at them, with their bad haircut, and their fists still closed, and you see that you've got it the wrong way round.]],
		"Pick them up", "\"It is now,\" you say. They're asleep before you have got them on your shoulder. They're warm. You had thought they'd be cold.",
		"Tell them that they have to go", "They nod. They always knew that you would say it. You hear their feet for a long time on the stair.",
		"Give them your hand, and your Will with it", "Every bit of it, everything you've bent the world with. It was theirs. It was always theirs: it began on that day, with somebody small, saying no." } },
	{ "Through, Not Over", [[You sit on the Throne for one night, to hold it while it's mended. It isn't mended to look new. The Warden does it in gold, badly, with its tongue between its teeth, and you can see every inch of where it broke.

It doesn't hum any louder. But it's steadier now when the world shakes. It's got nothing to hide.

You still know the way to that bend in the road. You go by it sometimes. There's a split pine, and a white stone, and grass has grown there. It's not a bad place to stop for lunch.]],
		"There's a second pair of feet beside yours, some days, going two steps to your one. You slow down.",
		"You sleep well now. Only, now and then, on a stair, you hear small feet behind you. They always stop when you do." } },

{ "price", "Everything Has a Price", "Paid in Full", { "stonegate_town", "eastern_road_village", "sealed_throne_interior" }, {
	{ "The Woman With the Receipts", [[She's got a large bag, and sensible shoes. She sits down opposite you without asking.

"You wanted a boat, on the ninth," she says, and puts a slip of paper on the table. "And there was a boat. It was Old Pei's. He'd have gone out in it." Another slip. "You wanted the rain to stop. You wanted that door to open. You wanted your friend to get well."

There are a great many slips. "It all comes from somewhere," she says. "I just do the books."]],
		"Read them all", "It takes three days. She orders noodles for you both. She's kind enough not to watch your face.",
		"Ask who is going to make you pay", "\"Nobody,\" she says, surprised. \"It's been paid. Didn't I say? Just not by you.\"",
		"Ask where Old Pei lives", "She smiles, for the first time, and looks it up." },
	{ "Old Pei", [[He's got a very small house, and a clean one. He is mending a net that he's got no use for.

"It was a good boat," he says. "My father built her. I came down, and she'd gone from her mooring, and I thought, well. Somebody must have needed her." He offers you his chair. It's the only one. "Did you get where you were going?"

You had been going to a party.]],
		"Tell him it was a party", "He looks at you for a while, and then he laughs so hard that he has to hold on to the table. \"Was it a good one?\" he says.",
		"Tell him that you were saving lives", "\"There, then,\" he says, and pats your arm. \"She'd have liked that.\" You walk home very fast.",
		"Will him a new boat, and pay for it yourself", "It comes up out of the river, dripping. You feel exactly what it costs. It's the use of your left hand. You find you don't grudge it." },
	{ "Your Friend Got Well", [[This is the slip you'd put at the bottom of the pile.

You asked for your friend's life, and got it, and never asked who paid. It was a boy called An, in a village on the eastern road. He was nine. He had a fever that he should have shaken off, and didn't.

His mother opens the door. She sees you, a stranger, standing there with your mouth open. "Are you lost?" she says. "You look as if you haven't eaten."]],
		"Tell her", "You tell her on the step. She doesn't scream. She goes in, and brings out a small shirt, and gives it to you to hold. You hold it all night.",
		"Eat the soup, and say nothing", "It's his bowl. There's a fish on it. She's glad to see somebody use it.",
		"Tell your friend instead, and let them choose", "Your friend goes white, and sits down. The next day they've gone to the eastern road, to chop that woman's wood. They're there still." },
	{ "Cheap at the Price", [[A man comes to see you in a very good coat. He's heard about the slips. He thinks that it's a marvellous arrangement.

"There are people nobody would miss," he says. "Forgive me, but there are. If it's got to come from somewhere, it might as well be them. I've drawn up a list." He's got lovely handwriting. "You could cure every sickness in the capital. And it'd cost you one bad village."

The woman with the bag is looking out of the window.]],
		"Ask him to add his own name", "He laughs. You don't. He stops, after a bit. He leaves his list behind, and his hat.",
		"Read the list", "You only mean to look. The capital's cured by the end of the month. They've put up a fountain.",
		"Make him able to feel it", "One name, just one, for the length of one breath. He goes down on the floor. When he can stand up he burns the list himself, and burns his hand doing it, and doesn't notice." },
	{ "Who Pays for the World", [[The woman's led you to the top of the last stair. She's out of breath. She puts her bag down on the arm of the Sealed Throne as though she's done it a thousand times.

"This is head office," she says.

She opens the big ledger. On one side is everything that has ever been: every sunrise, every plum. On the other is the bill. It's in one handwriting, the whole way down, and it's not hers. It's somebody who's put, against every single thing, for ten thousand years: *mine*.

The Warden is studying the floor.]],
		"Sit with the Warden", "\"It was only that nobody else was asked,\" it mutters. You put your good hand on its foot. It's worn as thin as a shell.",
		"Ask how much it's got left", "\"One hundred and twelve years,\" says the woman. \"I've been hoping that somebody would ask before then. I didn't think it'd be you.\"",
		"Write your own name, on the next line", "It burns going on. A tenth of the weight comes off the Warden and on to you, and you drop to your knees, and it, for the first time in ten thousand years, stands up straight." },
	{ "The Bill for You", [[There's one slip left at the bottom of the bag. She's not wanted to give it to you.

It's got your own name at the top. It's everything it cost for you to be here: who went without, and who got up in the night, and who looked away from something they wanted, and never told you. The first line is your mother's.

"Most people never see theirs," she says. "They think that they did it all by themselves. I always think it's a pity."]],
		"Read it, and go and thank the ones who are left", "It takes the whole winter. Old Pei gives you the chair again. He says that he can't think what for.",
		"Fold it up, and don't read it", "You keep it in your coat. It's never got any lighter.",
		"Pay it forward, the whole sum, at once", "You open your Will like a purse, and turn it upside down over the world. Nobody'll ever know where it came from. That's rather the point." } },
	{ "Paid in Full", [[There's a queue at the Throne on the first of the month. It goes right down the mountain. People bring what they've got: an hour, a day, a bad knee for a week. They write their names in the big book. It costs hardly anything, when it's split so many ways.

The Warden has taken up painting. It's not very good.

You haven't used your Will for anything in a long time without seeing, quite clearly, a small boat. You do still use it. You just always go and ask first who's going to be needing the boat.]],
		"An's mother comes up every year, with your friend to carry the basket. She writes his name, not hers. The woman with the bag always lets it stand.",
		"There's one village that doesn't send anybody. There isn't anyone there to send. You pay for that one yourself, and you pay it every month, and it's always on time." } },

{ "mountain", "The Mountain That Walked", "The Mountain's Friend", { "cold_peak", "mountain_temple", "sealed_throne_interior" }, {
	{ "It Got Up", [[You were in a hurry, and there was a mountain in the way. You did not say anything. You only glared at it.

The ground shakes. A line of pines tips over sideways. And the mountain, with a noise like all the doors in the world, gets up.

It's got a great many legs. It has a temple on its back. It turns round, very slowly, knocking over a hill, and it looks down at you with two dark lakes. It looks extremely pleased to have been asked.]],
		"Say good morning", "The lakes blink. A long, deep, careful rumble comes out of it, and every window in the province breaks. It's trying to be quiet.",
		"Tell it to move", "It moves. It moves with great enthusiasm. There were two villages behind it.",
		"Tell it to sit", "It sits. You feel it all the way up through your boots. Eighty li away somebody's soup jumps out of the bowl." },
	{ "It Follows You", [[You've tried walking at night. You've tried asking. You'd be surprised by how hard it is to creep away from something that thinks you are hiding for fun.

The monks on its back have got used to it. They let down a basket for you at mealtimes. The abbot leans over the edge. "It has been asleep for sixty thousand years," he shouts down. "Nobody's ever spoken to it before. It wants to know if it's being good."

Behind you, trodden flat, is a road a mile wide.]],
		"Teach it to walk in the riverbeds", "It's so careful. It lifts each foot up, and looks underneath. Once, it waits an hour for a tortoise.",
		"Point it at somebody's castle", "\"Fetch,\" you say. You're only joking. It brings the castle back in its mouth, with people at the windows.",
		"Share your eyes with it", "For one moment it sees what you see: how small everything is, and how it's got faces. It stands stock still. It doesn't move again for three days, in case." },
	{ "They Have Come to Kill It", [[It was bound to frighten somebody. Nine sects have come, with chains, and a drill as long as a street. There's a very brave young captain standing in front of its foot. She's about as tall as one of its toenails.

It thinks that they've come to play. It puts its head down, so that they can reach.

"Is it yours?" the captain shouts at you. Her voice goes up at the end. "Then you've got to... it stepped on my town!"]],
		"Tell her its name, and ask her the name of her town", "You make up its name on the spot. She tells you hers. The mountain listens to them both. Water starts to run down out of the lakes.",
		"Let it defend itself", "It doesn't understand what the drill's for until it's in. Then it does. You'll never forget that sound, or the quiet.",
		"Stand in front of the drill", "You put out your hand, and it stops against your palm, screaming. You are both rather small. You're both not moving." },
	{ "It Is Getting Smaller", [[You'd thought it was only that you had got used to it. But the abbot's measured. It's lost a third of its height since spring.

"It's not meant to be awake," he says. "It's meant to be a mountain. It's spending itself to walk about." He hesitates. "It knows. It told us not to say anything. It said that you looked as if you liked the company."

It's trying to catch a cloud. It's got no hands. It doesn't mind.]],
		"Spend the whole day with it", "You show it the sea. It wades in up to its knees and stands there with its mouth open. It says it had heard about this from rivers.",
		"Tell it to go back to sleep, now, for its own good", "It goes. It keeps looking back. You're right, and you would give a great deal not to be.",
		"Feed it your own strength", "You pour Will into the rock until your legs give out. It gets one inch taller. Then it picks you up, very crossly, and puts you to bed in the temple." },
	{ "The One That Was Here First", [[It wants to show you something. It takes you home to the hall of the Throne, and it has to lie down flat to see in.

It rumbles. The Warden, astonished, rumbles back. They talk for an hour and you feel it in your teeth.

"It says that there used to be a great many of them," the Warden tells you. "They walked everywhere. Then somebody sat on this seat for the first time and thought that the world ought to keep still." It pauses. "It says that it isn't cross. It only wondered if it could say hello to the others."]],
		"Ask the Throne to let them wake, one at a time, for an hour", "It's a small thing, and nobody had ever asked. That evening, in the north, a hill rolls over in its sleep, and sighs.",
		"Wake them all", "All of them. Everywhere. It's the most beautiful thing that has ever happened. It isn't survived by many people.",
		"Give the first command back", "You find it, down in the old stone: *keep still*. You put your Will against it, and don't break it. You turn it into: *if you like*." },
	{ "Bedtime", [[It's about the size of a house now. It could get right into the hall if it wanted to. It's chosen a place, a good one, in a long line of blue hills with a gap in it like a missing tooth.

It turns round three times. It lies down. The monks have packed, and are standing about, blowing their noses.

It's looking at you. It would like to know, says the abbot, if it was good.]],
		"Tell it", "You tell it everything it did, from the first morning. By the time that you get to the sea its eyes are shut.",
		"Tell it that you'll wake it up again", "You mean it kindly. It'll lie there listening, now, for sixty thousand years.",
		"Will it a dream", "The best you've got. All of the walking, and none of the drill. You feel it go down, and down, and begin to smile, with the whole of its valley." } },
	{ "The Mountain's Friend", [[There is a mountain in the blue hills that's got no snow on it, ever. People say it's warm to sit on. There's a temple there, with new foundations, and a very old abbot who will tell you that it snores.

They asked you to take the Throne, that year. Everyone thought you would. You'd got a mountain. You said that you were needed somewhere else, and you went and had your lunch on its shoulder, and told it the news.

Once in a while, an hour before dawn, the hills change places. You've seen them. They're ever so careful.]],
		"The captain built her town again, there, on the warm side. The children slide down its nose. She says it isn't a nose. She doesn't say it very loudly.",
		"The maps have all had to be redrawn. Where the nine sects were, there's a very large, very round lake. It hasn't got any fish." } },

{ "river", "The River That Ran Backwards", "The Other Way Round", { "lanqiao_river_town", "eastern_valley", "sealed_throne_interior" }, {
	{ "Upstream", [[You said something that you should not have said. It's done; they've gone; the door is still swinging. You stand by the river and you want it back so badly that your teeth hurt.

A leaf goes by, upstream.

You watch it. The whole river's going the wrong way. A heron takes a fish out of its beak, and puts it into the water, and it swims off. Behind you, the door swings open, and they come in backwards, with the tears running up their face.]],
		"Say the thing that you should have said", "They stop. They look puzzled, as if they had braced for something. \"Oh,\" they say. \"All right. Yes. I'm sorry, too.\"",
		"Win the argument this time", "You know everything they're going to say. It's no trouble at all.",
		"Hold it just there, and look", "You see your own face, a minute ago. It isn't angry. It's frightened. You hadn't known that." },
	{ "Again", [[It's very easy, once you know how. You drop a cup, and it leaps up into your hand. You take a wrong road, and then you didn't.

You've had this Thursday six times. You've got it nearly right. You know when the dog's going to bark. The girl at the noodle stall says the same joke, with the same little breath before it, and you laugh at the right place.

You see her look at you. "Have you heard it before?" she says. She hasn't said that on any of the others.]],
		"Tell her yes, and that it's still good", "She goes pink. The next one is new. She's made it up on the spot, and it's awful.",
		"Make it Thursday again", "The dog barks. She takes the little breath.",
		"Let the cup break", "You stand over the pieces, with your Will pulling like a dog on a lead, and leave them where they are. You cut your finger. It's Friday." },
	{ "The Drowned Come Up", [[The river's been running backwards for a month now, whether you want it to or not, and it's begun to give things up. Hats. A bridge. This morning a young man walked up out of it, wringing out his sleeves.

He drowned forty years ago. He goes to his house. There's an old lady in the garden, and she looks up, and the watering can slides out of her hand.

"You're late," she says. She's laughing, and crying. "You're so late. Look at me."]],
		"Leave them alone", "You shut the gate, very quietly. You can hear them until you've got round the corner. He's asking if she ever learned to swim.",
		"Wonder who else you could bring", "You make a list. You're still adding to it at midnight.",
		"Give her the forty years back as well", "You reach, and pull. She's twenty. She looks down at her hands, and then at the house, and says: \"Where are my children?\"" },
	{ "Everyone Is Younger", [[There are fewer people about. It took you a while to work out why.

The old are middle-aged, and the grown are small. In the school there's a row of empty desks, and then, on Monday, there are two rows. Nobody cries for them. Nobody can. They haven't been born yet.

Your friend's forgotten how the two of you met. It hasn't happened. They're very polite. There's a scar on your own arm that you've had for years, and you look down one day, and the skin's smooth.]],
		"Write everything down", "You fill nine books. Every morning a page at the end has gone blank. You write faster.",
		"Tell yourself that they'll all get another go", "They will. They'll do it better, this time. You'll be there to see that they do.",
		"Dig your heels in", "You drive your Will down like a post, and hang on to it with both arms. It slows. It doesn't stop. The river's got ten thousand years behind it, and it's going home." },
	{ "The Morning That the Throne Was Built", [[It has brought you all the way. The hall has no roof on it yet. There's a smell of cut stone, and there are people in it with dust in their hair, arguing about lunch.

There's a Warden. It's quite new. It keeps looking at its hands.

"Hullo," one of the masons says to you. "You've come a long way, by the look of you. You'll know, then. Does it work?" They've all stopped to listen. "Is it worth it?"]],
		"Tell them the truth, all of it, good and bad", "It takes until sunset. They look at each other, and then they pick up their tools. They cut the seat a little wider.",
		"Tell them that it fails", "They believe you. One by one they put down their hammers. Behind you, ten thousand years go out like a candle.",
		"Ask them why they're building it", "The mason scratches her nose. \"So that there'll be a tomorrow,\" she says. \"Have you never wanted a thing so much?\"" },
	{ "Let Go of the Leaf", [[There's a spring behind the hall, not much bigger than a bowl. This is where it starts. A single leaf's going round and round on it, and can't decide.

If you hold on, then there'll be no before. You'll be able to choose everything, always. You'll never say the wrong thing again. There won't be anybody to say it to.

You think about a door that's still swinging.]],
		"Blow on it, gently", "It turns. It slides over the lip of the stone, and away down the hill, and you run after it, laughing, all the way to now.",
		"Hold on for one more day", "Just one. You go and find them, on the best day you ever had. They don't know why you're holding their hand so tight.",
		"Push it, with everything you've ever taken back", "All of it goes in, every cup, and every Thursday. The spring roars. It'll be the strongest river in the world, and it will never turn round for anybody again." } },
	{ "The Other Way Round", [[It's a Friday. You've got a cut on your finger, and a scar on your arm.

You did say it. They did go. You went after them, down the road, in the rain, and it took a long while to put right, and it isn't altogether right now. There's a place that's still sore. You're both careful of it. You've come to think it's the best part.

In the hall under the mountain, there's a Throne with a seat a hand's width wider than it needs to be. The Warden says that it's always been like that. It says it doesn't know why. It's room for two.]],
		"The girl at the noodle stall has got a new joke. You've not heard it before. You haven't got the faintest idea what's coming.",
		"There's one more day in the bottom of your pocket, folded very small. You take it out and look at it. You haven't used it yet." } },

{ "pupil", "The Boy Who Copied You", "The Teacher's Chair", { "mountain_temple", "abandoned_village", "sealed_throne_interior" }, {
	{ "He Saw You Do It", [[You thought there was nobody about. You looked at a stuck cart, and wanted it to be out of the mud, and it was.

There's a boy sitting on the wall. He's about eight, and he's got a slate, and no shoes. He looks at the cart. Then he looks at a hen. He screws up his whole face.

The hen rises slowly into the air. It seems resigned.

"Like that?" says the boy.]],
		"Tell him to put the hen down gently", "\"Oh,\" he says. He hadn't thought about the hen. He puts it down, and says sorry to it. You think: all right, then.",
		"Ask what else he can lift", "He looks around. He looks at the wall you're both sitting on, and then, thoughtfully, at the temple.",
		"Tell him that he mustn't ever do that again", "He looks at you with huge scorn. \"You did,\" he says." },
	{ "Lesson One", [[His name is Wick. He hasn't got anybody. He follows you up to the temple, asking questions.

"Why don't you make everyone be nice?" "Why don't you make it always be summer?" "Could you make a person?" "Why's that man sad?" "Could you make him not be?" "Why haven't you?"

You've bent the world for a long time, and nobody's ever asked you why, or at any rate not nineteen times before breakfast. You find that you've not got nineteen answers.]],
		"Say that you don't know, when you don't", "He writes it down on his slate, every time. By the end of the week it's got seven I DON'T KNOWs on it, and he's drawn a box round them.",
		"Say, because I can", "He nods, slowly. He writes that down, too. He underlines it.",
		"Show him what it costs", "You let him hold the other end of it, only for a second. His nose bleeds. He's quiet all afternoon. Then he gives you half of his apple." },
	{ "He's Better Than You", [[It takes you an hour to calm a storm. Wick does it with his mouth full.

He's not trying to show off. That's what's worrying. He doesn't strain at all. He just sort of leans on things, and they go. You've had to fight for every inch of it. You had thought that the fighting was what it was made of.

"You do it all scrunched up," he tells you. "Like you think it's going to say no."]],
		"Ask him to teach you", "He's a dreadful teacher. He says, \"No, just DO it,\" a lot. On the fourth day, for one breath, you unscrunch.",
		"Give him harder things to do, until he fails", "It takes you two weeks to find something. He looks up at you, with his lip shaking, and you feel a great deal better, and then a great deal worse.",
		"Match him", "You go up, step by step, he and you, till the whole sky's ringing. You see it dawn on him that somebody is keeping up. He's never looked so happy." },
	{ "The Empty Village", [[You were only gone for two days. You get to the village where you left him, and there's nobody in it. There are kettles boiling. There is a chair, still rocking.

Wick's in the square, sitting very straight, with his hands between his knees.

"They were shouting at a lady," he says. "They were throwing things at her. And I wanted them to stop." He looks up at you. "I don't know where they went. I did look. You said that it was all right if you said sorry. I've said it lots."]],
		"Hold him, and then help him look", "You look for eleven days. You find them, every one, in a place like the inside of a held breath. He says sorry to all of them by name.",
		"Tell him they deserved it", "He goes very still. You can see him putting it away, carefully, for later.",
		"Reach further than you have ever reached", "You can't find them. You reach until you can't see, and then you find that he's got hold of your hand, and is leaning. Together, you pull a village back out of nowhere." },
	{ "He Wants to Sit in It", [[You'd never have brought him here. He's just come. He wanted to see where you went.

He's standing in front of the Sealed Throne, with his slate under his arm. It's humming, soft and coaxing, like a cat at a door. It has never in its life had anybody who could do this and wasn't tired.

"It says that I could fix everything," says Wick. "It says I wouldn't even need to scrunch."

The Warden has its hand out. It isn't sure whether to snatch him back, or not to frighten him.]],
		"Sit down on the floor, and ask him what he'd fix first", "He thinks. He starts to tell you. It's a long list, and you ask about each one. After an hour he's yawning, with his back against your arm.",
		"Order him away from it", "He looks at you. The Throne hums. You see him realise, for the first time, that he doesn't have to do what you say.",
		"Tell the Throne that he's eight", "You say it to the stone with everything you've got. The humming stops. If a chair could look ashamed of itself, it would." },
	{ "What He Wrote Down", [[He's left his slate on the step. You're not meant to look. You look.

He has rubbed it out and written on it so often that it's gone grey. It's rules, in terrible handwriting. PUT THE HEN DOWN GENTLY. ASK WHY IS HE SAD. IF YOU DON'T KNOW SAY. And there are other ones as well that you wish weren't there. BECAUSE I CAN. It's all there. It's everything that you ever said, and quite a lot that you only did.

There's a bit of space at the bottom.]],
		"Write: go and play", "He finds it. He reads it twice. He goes tearing off down the mountain, yelling, and doesn't move a single thing with his mind until dinner.",
		"Rub out the ones you don't like", "He notices. He doesn't say anything. In the morning they're back, in ink.",
		"Give him the chalk", "\"You do the last one,\" you say. He sticks his tongue out of the side of his mouth, and thinks, and writes: ASK FIRST." } },
	{ "The Teacher's Chair", [[There's a school under the mountain. There are eleven of them, now. It's very noisy. Two can lift hens.

The Throne makes quite a good desk. There's jam on it. The Warden does sums on Tuesdays, and is strict about showing your working.

They ask you nineteen questions before breakfast, and you've got a big grey slate up on the wall with all of the ones that no one's worked out yet. It's the first thing that you show to anybody new. It's called WHAT WE DON'T KNOW, and it's got a box drawn round it.]],
		"Wick is taller than you. He still says that you do it all scrunched up. He runs the place, when you nod off, which you do, in the sun, with a hen on your knee.",
		"Wick is taller than you. He's very good at it, and he never asks you questions now. Sometimes he stops on the stair, and looks at you as though you were something stuck in the mud." } },

{ "rival", "Two Wills", "The Long Game", { "stonegate_inn", "star_nest_peak", "sealed_throne_interior" }, {
	{ "The Dice Land on Their Edge", [[It's a friendly game, for nothing. You'd like a six. You're not going to cheat. You'd just like one.

The die spins, and slows, and stops, on its corner. It stands there. Everyone at the table leans in.

Across from you is a woman of about sixty in a travelling cloak, with a pipe. She would have liked a two. She takes the pipe out of her mouth, and looks at the die, and then she looks at you, and a big slow grin goes all the way across her face.

"Oh, thank goodness," she says.]],
		"Laugh, and buy her a drink", "The die falls over. Neither of you looks to see what it says. You're both talking too fast.",
		"Push", "So does she. The die goes to powder. So does the table.",
		"Will it to be a seven", "There's a small pop. Everyone counts the spots. She laughs so much that she has to put her pipe down." },
	{ "Wen Tao", [[Her name's Wen Tao, and she's been at it for forty years. She stopped a plague. She lost a brother. She's never once met anyone who could tell her no.

"You get lonely," she says. "And then you get strange. You start to think that everybody else is weather." She taps out her pipe. "I burnt down a palace once, because I'd had a headache. Nobody told me off. I'd have given anything to be told off."

She looks at you, hopefully.]],
		"Tell her off", "You do it properly. It takes about ten minutes. She sits there with tears running down her face. \"Go on,\" she says. \"What else?\"",
		"Ask how she burnt it", "She shows you. It's extremely interesting. The two of you do a barn.",
		"Promise that you'll always say no to her when it matters, if she will to you", "You shake on it. All the glasses in the inn ring, and go on ringing for an hour." },
	{ "You Want Different Things", [[It was a small town, on a flood plain. You wanted to save the town. Wen Tao wanted to save the river: dam it here, she said, and eight hundred li of rice will die.

You're both right. You're both extremely sure.

So the water's standing up on end. It has been for a day and a half. It's a hundred feet high and there are fish in it, looking out, and on one side there's you, and on the other side's her, and under it is a man on a roof, holding a goat.]],
		"Shout to her that you'll move the town if she holds the water", "\"Why didn't you SAY so?\" she shouts back. It takes all night. You carry the goat yourself.",
		"Win", "You do win. Her side of it goes. She doesn't speak to you for a year, and there's no rice.",
		"Want the same thing, both of you, for the length of one breath", "It's like two hands on one rope. The river gets up, and steps over the town, like a lady over a puddle, and lies down again on the other side." },
	{ "Her Bad Year", [[Nobody's seen her for months. You follow the damage. It's in patches. Here's a wood where all of the trees lean away from something. There's a street where everyone's got the same face.

She's at the top of a peak, wrapped in her cloak. She's got very thin. "I can hear my brother," she says. "He's just behind that. If I push a little bit harder." The stars above her have started to go out of line.

"You promised," she says. She's quite calm. "I wondered if you'd remember."]],
		"Sit down next to her and say no", "You say it all night. She calls you every name there is. By dawn she's holding on to your sleeve.",
		"Help her push", "You've got people behind there, too. You push together. For one moment there's a hand, and you'll never know if it was his.",
		"Take the weight of it off her", "You get in under her grief, and lift. It's enormous. She breathes in, as though it's the first time for years. \"Oh,\" she says. \"That's what it weighs.\"" },
	{ "One Chair", [[The Throne has been calling to both of you. You meet on the stair. You both pretend that you were just passing.

"One of us could hold it," Wen Tao says. "Hold it properly. No floods. No fevers. Nobody's brother." She sucks on her pipe. It's gone out. "I don't trust you with it. No offence."

"I don't trust you with it either."

"No," she says. "Well. That's all right, then." And neither of you moves off the stair.]],
		"Say that you'd rather have the argument", "\"Than the chair?\" She thinks about it. \"So would I,\" she says. She sounds surprised. \"So would I, by a long way.\"",
		"Run for it", "You both run. It's undignified. She trips you. You're both past sixty, somewhere inside, and both about nine.",
		"Say no to her, and make her say no to you", "\"No.\" \"No.\" You feel it lock, like the two halves of an arch. The Throne could pull for a thousand years. It wouldn't shift either of you now." },
	{ "The Last Throw", [[Wen Tao's dying. It isn't a tragedy. She's old, and she's had a wonderful time. She's in a bed at the inn, and there is a board across her knees.

"No cheating," she says.

She'd like a six. You can feel her wanting it, as strong as ever it was, like leaning on a gale. You could hold it. You've always been able to hold it. You see her see you think it.

"Don't you dare," she says.]],
		"Play her fair, and push as hard as you can", "It stands up on its corner. It spins there for an hour, humming, like a top. She falls asleep watching it, with that grin on.",
		"Let her have it", "It's a six. She looks at it. She looks at you. \"Oh, you rotter,\" she says sadly. \"You let me.\"",
		"Tell her no", "\"You're not allowed to go,\" you say. She pats your hand. \"No,\" she says, very kindly, right back. It's the last one, and it holds." } },
	{ "The Long Game", [[The Throne's empty, and there's nobody on the stair but you. You could walk in. There's no one left in the world who could stop you.

You've got a die in your pocket. It's got a seven on it.

You sit down on the third step, where she used to sit, and you get out the board. You play your own side. Then you go round, and sit on the other, and think, hard, about what she'd say. She'd say no. She always does. It's extraordinary how often she still wins.]],
		"There's a girl at the inn, these days, who's never lost at dice, and looks as if she's going to cry about it. You pull up a chair. \"Oh, thank goodness,\" you say.",
		"You win every game now. You've started to think of other people as weather. You had a headache, this morning, and you looked for a long time at a palace." } },

{ "famine", "The Empty Harvest", "The Full Bowl", { "abandoned_village", "eastern_valley", "sealed_throne_interior" }, {
	{ "Something to Eat", [[You were hungry. You'd walked all day. You thought about food with your whole heart, and then there was a table in the road, with a white cloth on it, and forty dishes, all of them hot.

You've eaten eleven of them before you hear somebody crying.

There's a farmhouse behind the hedge. A family's sitting round a table. They've got their spoons in their hands, and they're looking at their plates, and there isn't anything on them. There's still steam coming up.]],
		"Carry the table to them", "It takes all of you to lift it. The smallest one asks if you're a cook. You eat what's left with them, elbow to elbow.",
		"Finish it. It would only get cold", "The crying stops, after a while. It's very good duck.",
		"Be hungry, on purpose", "You put the food back where it came from, down to the last bean, and then you sit there and let your stomach hurt. It's yours." },
	{ "It Isn't Only Food", [[You're not hungry any more. You're not anything any more. You've noticed that your sword's got sharper, without your sharpening it, and that the smith you walked past can't remember how to hold a hammer.

You slept wonderfully last night. The whole street's yawning.

You didn't mean to. You never even reached for it. It's only that you're a very big thing now, and you want, and it runs downhill to you, the way that water does.]],
		"Go and live where there's no one", "You last nine days. You get to know a beetle. On the tenth day the beetle can't remember how to walk.",
		"Walk down the richest street in the city", "You come out of the other end of it speaking six languages, and playing the flute.",
		"Find the slope, and tilt it the other way", "You strain, and it goes up, by a hair. The smith picks up his hammer and blinks at it. You've never been so tired. It feels almost nice." },
	{ "The Ones Who've Been Emptied", [[They're in a village that you came through in the spring. You remember it. It was a cheerful place, there was a band.

They're all still there. They're in their chairs. They aren't ill, says the one old lady who can still talk. She was away that day, at her sister's. "They just don't want anything," she says. She's spooning gruel into her husband. "He used to want such stupid things. He wanted to keep a goose."

The band's things are still out in the square, getting wet.]],
		"Give him back the goose", "It's in there somewhere, in among everything you have ever wanted, small and white and cross. You find it. He opens his mouth. \"Goose,\" he says.",
		"Tell her it wasn't you", "\"No,\" she says. She doesn't look up. \"It never is, is it?\"",
		"Give it all back at once", "It all goes out of you with a roar. They leap to their feet, wanting things, all of them, all at the same time. The band's dreadful. You're lying on your back in the square, and you can't remember what you like." },
	{ "Fat as a King, and Starving", [[You've stopped eating. It makes no difference. There's a hole in you, and it's not in your stomach.

A hermit finds you. She's as thin as a rake and as cheerful as a cricket. She has got one bowl, and one plum. "I had what you've got," she says. "It's not hunger, you know. It feels just the same." She cuts the plum. "It's that you've never once been given anything. You always got there first."

She holds out half. "Go on," she says. "Don't take it. Wait."]],
		"Wait", "It's awful. It's about a minute. Then she puts it into your hand. It's only half a plum. You've got to sit down.",
		"Take the bowl", "It's in your hand before you've thought about it. She looks at her empty fingers. She doesn't seem angry. She seems sorry.",
		"Will yourself not to want it", "\"No, no,\" she says, and raps you on the forehead with a spoon. \"That's just grabbing the other end of it.\" You start to laugh. You had been so sure that that was the answer." },
	{ "The Biggest Plate in the World", [[It's laid out for you. It couldn't have been made plainer. Here's the Sealed Throne, and running into it from every side, like gravy, there's the whole world. All that qi. All of those wants.

"It was hungry too," the Warden says, behind you. "The first one who sat there. They ate eleven years of summer." It sounds as if it's talking about someone it was fond of. "They were always so sorry about it, afterwards."

You're standing downhill. It's already begun to run towards you.]],
		"Ask the Warden to hold on to you", "It puts one great hand round you, like a cup round an egg. You stand there, the two of you, for three days, until it's gone by.",
		"Take one bite", "One. Somewhere, it's not spring any more. It's the best thing that you've ever tasted, and by the time you've swallowed, you can't remember it.",
		"Stand uphill", "You can't move the world. So you move yourself, by Will, an inch, and another inch, until you've got above it, and it all runs the other way. It goes out over the edge of you, down into the fields." },
	{ "Setting the Table", [[You ask everyone to come. You do it by letter, so that they can say no.

It's a very long table. It goes right down the hall and out of the door, and you've not willed any of it. You've been up since three. Your hands are burnt. There are lumps in the sauce.

They're all standing about. They know who you are. Nobody wants to be the first to sit down with you, and nobody can think how to say so. The old lady's husband has brought his goose.]],
		"Serve them, and eat last", "By the time you sit down it's cold, and there's only the end of the bread. The hermit passes you the salt. You think it's the best thing that you have ever eaten, and this time you'll remember.",
		"Sit at the head", "They sit. They eat. They watch what you do with your fork.",
		"Give the goose a chair", "There's a silence. Then somebody snorts. Then it's just a dinner." } },
	{ "The Full Bowl", [[There's a bowl on the seat of the Sealed Throne. It's plain, and a bit chipped, it's the hermit's. Anyone who's got too much puts something into it, and anybody who hasn't got enough can take it out. It's never been empty. It's never been full, either. The Warden says that that's how you can tell it's working.

You're still hungry. You always will be. You've got very good at it, the way some people get good at rain. You can sit beside a plum for an hour.

And somebody, generally, says: here. Have half.]],
		"There's a band on Saturdays. You're learning the drum. You're really very bad, and nobody has given you any of it, and you're getting better by yourself.",
		"There are eleven summers missing from the calendar, if you know where to look, and one of them is yours. You always say, when it comes up, how sorry you are." } },

{ "mortal", "With Empty Hands", "The Mortal Who Sat Down", { "eastern_road_village", "cold_peak", "sealed_throne_interior" }, {
	{ "It All Goes Out", [[You reach for your qi, one morning, as you'd reach for your shoes, and it isn't there.

It's not blocked, or poisoned, or stolen. You've pushed the world with your Will so often that your body has decided it isn't needed. Your meridians have gone quiet. You've got a stitch. You're cold. You had forgotten about cold.

And inside, right in the middle, where it always was, there's the wanting. That hasn't gone at all. If anything it's got louder, now it's got the place to itself.]],
		"Get up anyway", "You put your shoes on. It takes both hands. The world looks bigger, from here, and a good deal closer.",
		"Lie there, and rage", "It's a fine rage. A picture falls off the wall. Nobody comes.",
		"Will your heart to go on beating", "It's going to go on anyway. But you listen, and lean on it a bit, and it gives one great thump, like somebody knocking back." },
	{ "Carrying Water", [[You're staying with a woman called Aunt Gui, who doesn't care who you used to be. There are two buckets, and there's a hill.

On the first day you spill the lot. On the fourth, your hands bleed. On the twentieth, you get to the top, and look down into the bucket, and there's the whole sky in it, not even shaking.

"That'll do," says Aunt Gui. She's eighty. She's done it every day since she was six. She's never been able to fly, or split a rock. You wonder why nobody has ever told you about her.]],
		"Ask her how she does it when she's tired", "\"You do it tired,\" she says. She seems to think that it's an odd question.",
		"Tell her what you used to be able to do", "She listens. \"And did that get the water up?\" she says.",
		"Do it again before she's awake", "You do it in the dark, for no one. There's no power in it at all. It's the first thing you've ever done that was only Will, all of the way through." },
	{ "Your Enemies Hear", [[Naturally they've heard. There are four of them, and any one could have killed you last year, on a good day. This year it would only take a sneeze.

You're holding a bucket. You haven't got anywhere to put it down.

"Run," says the big one, grinning. "Go on. We'll count."

Aunt Gui's come out on to the step. The rest of the village has, too. They've got rakes. They're none of them any use, and they're all of them walking towards you.]],
		"Stand in front of them", "You're only a person with a bucket. But you don't move. You go on not moving. It's the big one who looks away first, and he couldn't tell you why.",
		"Beg", "It works, more or less. They laugh for quite a long time. The villagers don't say anything about it. They're very nice.",
		"Look at him, and mean it", "You've got no qi. It's only a look. \"No,\" it says, all the way down. He takes a step back, and he's got a foot on the path, and it's a steep path." },
	{ "The Mountain, On Foot", [[You used to cross this mountain in an afternoon. You've been on it now for sixteen days.

You've lost two toes. You've been talking, for a while, to somebody who's not there. You've got a coat of Aunt Gui's, and a turnip.

There's a shrine up here, with a cultivator in it, a shining one, sitting on the air. "Turn back," he tells you, not unkindly. "Past this, there's nothing that a mortal can survive." He looks at your feet. "What did you suppose was going to carry you?"]],
		"Offer him half of the turnip", "He's not eaten for two hundred years. He takes it, to be polite. You leave him sitting on the ground, chewing, with a very strange look on his face.",
		"Hate him all the way up", "It's as good as a fire. It gets you nearly to the top. Then it goes out, and you've got nothing on.",
		"Take one step", "That's what's going to carry you. You show him. Then you show him again. He watches, till you're over the ridge. In the morning, he gets down, and follows, on foot." },
	{ "The Door Is Too Heavy", [[It takes six immortals to open the door of the Sealed Throne. It's sixty feet of black iron. You've got a stick.

You put your shoulder against it, and push.

Nothing happens, of course. You push. It gets dark. Someone's come up behind you; it's him, from the shrine, with blisters. He looks at you. He puts his shoulder to it as well. He doesn't use anything. He just pushes. And down the road, with a lantern, there's Aunt Gui, with all of the rest of them, and they've brought the buckets.]],
		"Say thank you, and push", "At about the fourth bell something in the hinge says *tick*.",
		"Shout at it", "It's a great help, in fact. Everybody joins in. They've got some very good words, in the villages.",
		"Stop pushing, and knock", "There's a long pause. You'd not have thought it of a door sixty feet high. It opens, inwards. The Warden looks out. \"Nobody has ever knocked,\" it says." },
	{ "It Would Kill You", [[The Warden's very gentle about it.

"It burnt Meridian Kings," it says. "It burnt a god. You've got a cough." It crouches down, with a noise like a landslide. "It isn't a test of strength. I wish that it was. It pours the world in through the top of your head, and it asks if you can hold it. What have you got to hold it with?"

You look at your hands. They're cracked, and there are calluses right across them, just at the place where a bucket handle goes.]],
		"Ask if you can put it down now and then", "The Warden opens its mouth. It shuts it. \"I don't know,\" it says. \"They all tried to hold it for ever.\"",
		"Tell it that you deserve this", "\"I expect so,\" says the Warden. \"So did they.\"",
		"Say, \"The same as yesterday\"", "And you go up the steps, with a hand on your bad knee, at just the speed you'd go up a hill." } },
	{ "The Mortal Who Sat Down", [[The world comes in at the top of your head. All of it, the rivers, and the wars, and every sparrow. It's far too much. You'd never have managed it when you were strong. You'd have tried to grip.

You just carry it. It's heavy, and it slops about a bit, and you do it tired. At the top you look down into it, and there's the whole sky, not even shaking.

At sunset you get up, and put it down, and Aunt Gui takes a turn. It's fine. It's been fine every night since. There's a rota on the door.]],
		"You never got your qi back. Somebody asked if you missed the flying. You thought about it. You said that you'd got a very good pair of shoes.",
		"You never got your qi back. You've got a list of four names, though, and the whole world on your shoulders on alternate Tuesdays. You're trying hard not to think about it on a Tuesday." } },

{ "author", "The Hand That Writes", "In Your Own Hand", { "loom_archive", "first_archive", "sealed_throne_interior" }, {
	{ "You Were About to Turn Left", [[There's a fork in the road. You're going to go left. You've got no reason for it. You're simply about to, the way you're about to breathe.

And you stop, with one foot in the air. Because you felt it. It was very light, and quite sure of itself, like a hand in the small of your back.

You stay there, on one leg. It's a windy day. You think about every other time that you just happened to turn left. And you hear, a long way off, and very faintly, something scratching, like a pen. It stops when you do.]],
		"Say hello to it", "There's no answer. But a sparrow lands on the signpost, for no reason, and seems a bit embarrassed.",
		"Go right, and break something", "You kick over the signpost for good measure. The scratching starts up again at once, fast. You think that it might be laughing.",
		"Stand still until it gives up", "It's three hours. It rains. In the end, there's a sort of sigh, and you go neither left nor right. You go straight on, through the hedge." },
	{ "All of Your Best Lines", [[It's no fun, once you've noticed. You say something clever, and wonder who thought of it. You're brave, and it feels as though you had been handed it.

There was an evening, when you were young. You've always been proud of what you did, that evening. You take it out, and turn it over, and look at the back, to see if there's a mark.

A friend asks what's wrong. You nearly tell them. But then you look at them. They're so exactly the friend you needed. They've turned up at such a good time.]],
		"Ask them something that no one would ever write", "\"What do you think about gravel?\" you say. They've got a great deal to say about gravel. It's so dull that you could weep. You hug them.",
		"Decide that none of them are real", "It makes everything very simple. You walk out on them in the middle of a sentence. It wasn't your sentence.",
		"Do the brave thing again, for no reason, with no one looking", "It's harder. It's much smaller. But it's got your fingermarks all over it." },
	{ "The Book With You In It", [[It's in the archive, just where you'd expect. It's a thick book, and a well-thumbed one. It's got all of it in there: the day that you came, and every door, and this one. *You take the book down from the shelf*, it says.

You turn to the end. There are forty or fifty pages still to go, and they aren't blank. They're only faint, like something seen through steam. When you change your mind, they change. When you don't, they get darker.

There are other people's hands, too, in the margins. There've been a lot of you.]],
		"Read what the others put in the margins", "*Don't trust the third door. The cook's all right. I was so frightened here.* And on this page, in a tiny, neat hand: *You're doing fine.*",
		"Tear out the last page", "It comes out easily. It's in your hand. It's not a page now, it's only paper, and there's a cold wind coming from where it was.",
		"Shut it, and write on the outside", "You put one word on the cover, with your thumbnail. It's your name. The whole book jumps in your hands, like a fish." },
	{ "What the Writer Is Like", [[You get there by not doing what comes next, over and over, till there is nothing holding up the scenery.

It's a small room with a lamp. There's nobody in it. There's a chair, still warm, and a pen, still wet, and a cup of cold tea. There's a great heap of crumpled paper, and you smooth one out. It's you, dying, in a ditch. It's been scribbled over. *No*, it says. *Not like that. Try again.*

You smooth out another one. There are hundreds. They've all got *no* on them.]],
		"Make a fresh cup of tea, and leave it", "You find the kettle. You don't write anything. When you look back from the door there's steam coming off it, and the lamp has gone a bit brighter.",
		"Sit down in the chair", "It fits. You pick up the pen. It's only when you've written three lines that you notice that somebody, down there, has stopped in the road, with one foot in the air.",
		"Put your own 'no' on the pile", "You take the ending that you like least, and scrawl it across the middle, hard enough to go through the paper. In the morning, two hands have done it. Yours, and another one, right beside it." },
	{ "Why There's Always a Throne", [[You ask the Warden, because it's been in more of these than anyone.

"It's where they always end," it says. "Have you not noticed? Every road. They come up that stair, and say something fine, and I've got to look surprised." It lowers itself on to the step. "I do try to mean it."

It looks at the Throne for a bit.

"I've often thought," it says, "that I'd like to see the sea."]],
		"Take the Warden to see the sea", "It's nine days, there and back. There's no point to it at all. It stands in the surf with its mouth open. You've never been in a better chapter.",
		"Say your line", "It's a very good one. The Warden looks surprised. Something, somewhere, underlines it.",
		"Push over the Throne, so that it can't end here", "It goes over with a noise like the end of the world. It isn't. You both wait. There's just the hall, and a very big chair, on its side, and nothing at all that has to happen next." },
	{ "The Last Page Is Blank", [[It's not even faint. You've come right out at the edge of it, further than any of the ones who wrote in the margin.

The scratching's stopped. You feel it there, though, over your shoulder. It's holding its breath. You think it honestly doesn't know. You think that it may have been hoping for this for a very long time, the way you'd hope for a child to let go of your finger.

The pen's on the page. It's pointing towards you.]],
		"Write it together", "You put your hand on the pen, and there is one there already, and it moves over. It isn't a very tidy page. Every word of it's an argument.",
		"Write: and then I won", "It's true as soon as you've put the full stop. It's a bit quiet, afterwards.",
		"Put down the pen, and walk off the edge", "There's no ground there. You put your foot out anyway, and it's a road. It's a road because you're on it." } },
	{ "In Your Own Hand", [[You came to a fork, this morning. You stood there for some time, and listened. There was just some wind, and a sparrow, who was there for reasons of its own.

You've no idea how this goes. It's horrible. You've bought a hat. You were rude to somebody yesterday, and it didn't lead to anything, and you had to go back and say sorry.

The Throne's still on its side. People have picnics on it. When they ask how it ended, the Warden says that it couldn't tell them, it was at the seaside at the time.]],
		"There's a book on your shelf. Someone's put a clean one next to it. On the first page there's a very small, neat hand: *I can't wait to see what you do.*",
		"You won. It says so. You look at it sometimes, in the evenings. You keep picking up the pen, and nobody else is ever holding it." } },
}

-- the scenes where your Will grows a stage: { title, text, for them, what came of it, for yourself, what came of it }
B.EVOLVE = {
	[2] = { "The Wish Hardens", [[Everyone wishes. You've wished things all your life, and let them go again, like breath on a window.

Tonight you hold on to one. You don't push it at anything. You only refuse to put it down. It's small, and it burns a little, and by the time that it gets light you understand that it has stopped being something you have. It's something that you do.]],
		"Hold it for someone", "You think of one face, and don't let it go.", "Hold it for yourself", "You think of everything that nobody gave you. It'll do." },
	[3] = { "An Oath With No Witness", [[There's nobody here. There's no altar, or incense, or any god that you'd trust with it. You say it out loud anyway.

It's odd to make a promise with nobody there to hold you to it. The words go out over the water, and don't come back. But something in your chest turns over, and locks, and you know that you couldn't break it now if you wanted to. You've tried the handle.]],
		"Swear to keep somebody safe", "The night doesn't answer. It does seem to be standing up a bit straighter.", "Swear that you'll never kneel again", "Your knees, you notice, have stopped hurting." },
	[4] = { "Iron", [[It goes into the fire again. You had thought it was done.

It's everything that you've failed at. It comes one piece at a time, and wants you to look at it. You do. You don't make excuses, and you don't look away. Something that was in you, soft, and grey, and always ready with a reason, begins to run out of you like slag.

What's left isn't pretty. It rings when you hit it.]],
		"Forgive what melted", "It was only ever trying to keep you safe. You thank it.", "Leave it on the floor", "You step over it. You don't look down." },
	[5] = { "What Will Not Bend", [[A mountain leans on you. It isn't a dream, or it's not only a dream. You feel the snow on it.

*Move*, says the mountain.

You think about it. You've moved for a great many things. You've moved for kings, and for bullies, and for bad weather, and you've got very good at saying that you had been going that way in any case. You look up at a mountain.

"After you," you say.]],
		"Hold it up, so that nobody else has to", "It's heavy. It's just a mountain, though.", "Make it go round", "It goes round. It'll tell the others." },
	[6] = { "Other People Can Feel It", [[You come into a room, and the talk dips. Candles lean. A dog that was going to bark has thought better of it.

You aren't doing anything. It's only that there's more of you than there's room for, and it's started to stick out past your skin. A man brushes against your sleeve, and turns round with a white face, and says that he's sorry. He says it twice.

You'll have to learn to carry it, like a ladder in a crowd.]],
		"Learn to fold it small", "It takes months. In the end, a cat will sit on you.", "Let them feel it", "It's quicker, getting served." },
	[7] = { "The World Is Listening", [[You say it under your breath, and forget about it. *I wish that it would stop.* The wind stops.

It isn't obeying you, not quite. It's more that you've got its attention. You feel it all round you, enormous, with its head on one side: hills, and tides, and roots. Nobody's ever spoken to it in a voice that it could hear.

It's waiting to find out what sort of person you are.]],
		"Ask it what it wants", "It's a long time before you've got an answer. It's: *rain, please, in the west.*", "Tell it what you want", "It gets on with it. It doesn't ask you why." },
	[8] = { "A Second Sky", [[You close your eyes, and there's a sky in there. It's got its own weather. There's a moon that you don't remember making.

You've carried a small, stubborn thing for all this time, and it's grown so big that you could live in it. You could put things there. You could put a world there, if you came across one, with nowhere to go.

You think about what the masters say, that only a great realm can hold a world. They never asked what it was holding on with.]],
		"Leave a door in it", "Someone might need to come in out of the rain.", "Put a wall round it", "It's yours. You've never had anywhere that was." },
	[9] = { "The Law Moves Over", [[There's a rule, and it's older than the stones: that what's done is done, and what is, is, and that the world decides.

You've been leaning on that rule for a long time. Tonight you feel it give. It doesn't break. It only shifts along, a little grudgingly, like an old man on a bench, and leaves a space beside it. It's about your size.

You sit down. It's a lovely view.]],
		"Tell the old law that you won't be long", "\"They all say that,\" says the law. But it seems to like the company.", "Put your feet up", "The old law sniffs. It's going to have to get used to it." },
	[10] = { "The Throne Inside", [[You don't need to go up any stair for this one.

It's been in there since the start. It's quite small. It's made from the first thing that you ever refused, and it's got all the rest piled up on it: everything you held, and everything that wouldn't bend. You brush it off.

The other Throne, the one under the mountain, stops humming for a moment. You hear it listen. Then it starts up again, in your key.]],
		"Get down on the floor, and lean your back on it", "It's more comfortable, like that. There's room for someone else.", "Sit down", "Everything goes very quiet, and very clear." },
}

-- taking the power of the world by Will alone: three chapters, and the merge
B.WORLD = {
	{ "The Heart of It", [[You aren't strong enough. Every book says so. It'd take a soul that's stood outside its own body for a hundred years to so much as look at it, and you've got a cough, and mud on your boots.

You look at it anyway.

Down under the rock and the roots, under all the old dead cities, something's beating. It's the power of the world. It's slow, and golden, and there's no end to it, and curled up asleep in the middle of it there's a girl.]] },
	{ "It Says No", [[It isn't cruel about it. It pushes you back as the sea does. *You're too small*, says the world. *It would come in, and there'd be nowhere for you to be.* Your skin's started to split. There's light coming out.

It's right, too. You've got no realm for this. You've got no right to it, and no root, and no name in any book of heaven.

You've got one thing. You've had it since you were a child. You get hold of the edge of the world, with both of your hands, and you say: *No.*]] },
	{ "It Says Yes", [[There's a moment when neither of you is winning.

Then the girl opens her eyes. She looks at you, all split, and shining, and hanging on by your fingernails. She looks at the place inside you where there's a sky.

"Oh," she says. "You made room."

And the whole power of the world, that no one's ever held, picks itself up, and comes in, as if it had only been waiting for somebody rude enough to ask.]] },
}
return B
