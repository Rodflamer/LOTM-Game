-- XianBeats5 (v28 part 15): story beats rewritten at novel length. Chapter id -> text.
local B = {}
local function named(t, n) return (t:gsub("{n}", n)) end
local REST = [[Your story with {n} is told. The great turns of it are behind you both now, the danger and the choosing, and what is left is only two people who have been through something together.

You visit anyway. You find {n} where you would expect to, doing what {n} does, and there is no ceremony about it: a nod, a look, a place made for you at the fire as if you had only stepped out for an hour.

Some people stay part of your road after their chapter ends. Not as quests, or debts, or lessons. Just as people you are glad are still in the world.]]
local WAIT = [[{n} is living their own life, and some things cannot be hurried. You can feel it when you arrive: the next part of your story together is not ready yet. It is still somewhere further up the road, waiting for the person you have not quite become.

That is not a door closed. It is a door that will open when you are stronger, and not before.

In the meantime, {n} is here, and so are you, and there is no law that says two people must have a story going on in order to sit together for an afternoon.]]

-- Lan Qiu
B.sd_lan_s1 = [[There is a woman lying in the ditch beside the road, half hidden in the long grass, with her sword still drawn and blood on the blade. Her robe is a sect's robe, good grey silk, torn and muddy, and on her left shoulder there is a ragged hole where the sect's badge has been ripped away.

She has been watching you come for some time. Her eyes are very steady for someone lying in a ditch.

"If you're one of them," says Lan Qiu, "make it quick. I'm tired." She shifts her grip on the sword. "If you're not, you'll want to be somewhere else in about a minute."

And then you hear it, behind you, down the road: hoofbeats. A lot of them. Riders, coming fast.]]
B.sd_lan_s1h = [[You push her down into the long grass and stand in the road and wait, and when the riders come round the bend you are just a traveller, footsore, mildly curious.

They ask. Six of them, sect disciples in grey, with their leader's horse blowing in your face. A woman, wounded, a murderer, have you seen her? You lie well. You point them east, toward the river, and they thank you and go, in a cloud of dust.

When the hoofbeats are gone she climbs out of the ditch and stands in the road and looks at you for a long time, without thanking you.

"They said I murdered my master," she says at last. Her voice is quite flat. "I didn't." She wipes her sword on the grass. "I found out who did."]]
B.sd_lan_s1f = [[You draw and step down into the ditch beside her as the riders come round the bend. Six of them. They see you both, and pull up, and for a moment nobody moves.

Then everybody does.

It is ugly and short. Horses screaming, mud, steel. You lose track of her in it, and then she is at your back, and you are at hers, and the riders are going down one after another into the ditch. When it is over the road is quiet and there are riderless horses grazing on the verge.

She is laughing. You are both bleeding. She holds out a hand to you, filthy and bloody, and grins.

"Lan Qiu," she says. "Remember it. I'm going to be famous or dead."]]
B.sd_lan_s1k = [[You hand her over. She does not fight you; she looks at you with contempt, and then with nothing at all, and lets the riders tie her hands and throw her over a saddle.

Her sect pays the bounty without asking any questions. A heavy purse, in an inn yard, from a smiling elder who does not want to know your name. That should bother you. It does not, much, at the time.

Later it will. Much later, in another town, you will hear the true story over a cup of tea: the poisoned master, the elder who did it, the disciple who found out and was hunted for it. You will put down the cup, and not pick it up again.]]
B.sd_lan_s2 = [[Lan Qiu has her proof. She lays it on the table between you at the inn, flattened under her palm: a letter, the paper yellow, the ink brown, in a hand that shakes a little. Her dead master's hand. Written the night he died.

It names the elder who poisoned him. By name, and by the poison, and by the reason.

That elder now leads her old sect. He took the seat the week after the funeral, in a beautiful ceremony, with tears.

She folds the letter and puts it inside her robe, against her heart.

"I'm going up the mountain," she says. She is not asking you. She is telling you. "Tomorrow. Alone, if I have to."]]
B.sd_lan_s2m = [[You go up the mountain with her. Three hundred steps, cut into the rock, with the sect's gate at the top, and you climb them side by side in the dawn.

Sixty disciples are waiting at the top. They have heard she is coming. And behind them, in the doorway of the great hall, one old man in the leader's robes, who has known for years that this day would come.

It is a long morning. When it is done, the hall is a ruin and the steps are slippery, and the old man is on his knees.

Lan Qiu takes out the letter and reads it aloud in the great hall, to everyone left standing, in a clear steady voice. And her master's name is cleaned of her blood.]]
B.sd_lan_s2_betrayed = [[Lan Qiu is free. You hear it on the road, from a carter, with a laugh: the woman you sold to her sect broke out of their prison. With nothing, they say. A spoon and spite. She dug for a year.

And the first face she came looking for was yours.

She finds you at dusk, at a crossroads, as you knew she would. Thinner. Harder. A scar down one cheek that was not there before. She does not have a sword. She does not seem to need one.

She stands in the middle of the road and looks at you, and waits for you to speak first.]]
B.sd_lan_s3 = [[Years and blood later, Lan Qiu finds you on a quiet road. Just the two of you, and a stream, and an old stone bridge, and the evening coming on.

She walks beside you for a while without speaking. She has grown into herself, over the years: the sword at her hip is famous now, and so is she, and she carries it lightly.

She has a question for you. You can tell; she keeps opening her mouth and closing it again. She has rehearsed it, you suspect, many times, on many roads, and every time she reaches you she forgets it.

She stops on the bridge, and looks at the water, and tries again.]]
B.sd_lan_rest = named(REST, "Lan Qiu")
B.sd_lan_wait = named(WAIT, "Lan Qiu")

-- The Red Ledger
B.sd_ledger_1 = [[It works. That is the worst of it.

You did it the way the old forbidden book said, in the ruins, at midnight: one life, taken, and its Qi drawn into you before it could scatter. You did not let yourself think about it while you did it. You are not letting yourself think about it now.

The Qi is clean and bright and very young, and it fills you like a held breath. You have never felt anything like it. Your meridians sing. A wall you have been pushing against for a year simply dissolves.

In the morning, a red book is lying on the ground beside you. It was not there before. Leather the colour of a fresh wound. Its first page has one name on it, written in a neat small hand that is not yours.]]
B.sd_ledger_2 = [[The ledger wants more names. Not now. It is patient. It sits in your pack and does not speak.

But every time you sit down to cultivate, you feel it: how much faster it would be. How easy. One name, and a month's work done in a night. You put the thought away, and it comes back, and you put it away.

In the ruins, when you return, someone is waiting for you. A woman in robes the colour of cold ash, with three silent children behind her in a line.

"I heard," says Ash-Mother. She smiles at you, quite warmly, the way one professional smiles at another. "Welcome."]]
B.sd_ledger_3 = [[Your name is spoken in the righteous sects now. Carefully, at council tables, in lowered voices: the way people speak of storms, or plagues, or the bad year everyone remembers.

You are very strong. Stronger than you ever dreamed of being, at the start. Your Qi is a river in flood.

You are hunted. Every sect in three provinces has your face drawn on a board in its hall. You sleep in the day and travel at night and never in the same place twice.

And the ledger is getting heavy. Not the book; the book weighs what a book weighs. Something else. You feel it on your shoulders when you wake, every morning, a little more.]]
B.sd_ledger_4 = [[You carry the first name in the ledger everywhere now. You copied it onto a strip of cloth, in your own hand, and you wear it bound round your wrist under your sleeve, where you can feel it.

You do good things now, sometimes. You did not plan to; it just started happening. A bridge mended. A sick child carried to a healer. A bandit camp broken up. A sack of rice left at a widow's door.

They do not balance anything. You know that. There is no scale on which a bridge weighs the same as a name. You are not stupid.

You do them anyway.]]

-- Brother Nothing
B.sd_monk_s1 = [[A monk with bound eyes sits by the temple gate on a flat stone, in the shade of an old cedar, with a begging bowl in his lap that nobody ever seems to put anything in. A strip of grey cloth is wound twice round his head, over his eyes.

He calls himself Brother Nothing. He asks every traveller who passes through the gate the same thing.

"Describe the sky to me."

Most of them say blue. Or cloudy, or grey, or that it looks like rain. He thanks every one of them, very politely, with a little bow, and says nothing else, and waits for the next.

He turns his face toward you as you come up the path. He seems to know you are there before you are near.]]
B.sd_monk_s1k = [[He does not resist. You can see that he could; there is something under the stillness, something enormous, and it does not move.

As he falls, the grey cloth slips from his eyes.

Behind it, there are no eyes. There are two old seals, burned into the skin where eyes should be, ancient and intricate. As you watch, both of them crack. All the way through, with a sound like ice breaking on a pond.

Something leaves him. It is not his soul; you have seen souls go, and they are quiet. This is not quiet. It goes up out of him like smoke from a chimney, and turns, and goes north. Laughing.]]
B.sd_monk_s1u = [[You reach out and unbind his eyes before he can stop you. You want to see.

Behind the cloth there are no eyes. Only two old seals, burned into the skin, intricate as embroidery, very old. And both of them, now that the light is on them, are cracked. A fine line across each, like a crack in a cup.

He sits very still.

"Ah," says Brother Nothing, very quietly. "You shouldn't have done that." He holds out the cloth to you, and his hand is shaking. "Help me put it back."]]
B.sd_monk_s2 = [[Brother Nothing pours tea, in his small bare cell behind the temple, and tells you, as you might mention a former job.

"I was a demon lord," he says. "Nine hundred years of it. Cities, wars. The usual." He sips his tea. "Then one day I met a child, on a road, a little girl. She asked me to describe the sky to her. She was blind, you see."

He sets down the cup.

"And I couldn't. Nine hundred years under it, and I had never once looked up." He touches the cloth over his eyes. "So I sealed myself, and became a monk, and now I ask everyone. I am trying to learn." He pauses. "The seals are weakening."]]
B.sd_monk_s3 = [[The last seal goes at midnight. You are in the courtyard with him when it happens: a crack like a bell breaking, and a wind from nowhere that blows out every lamp in the temple.

Brother Nothing stands in the middle of the courtyard. He is nine feet tall. He is wearing his old shape like an ill-fitting robe: horns, and a mouth too wide, and a darkness around him that drinks the starlight. The grey cloth lies on the flagstones at his feet.

He looks at you with his old eyes, which are terrible.

"Quickly," he says. His voice cracks the stones under your feet. "Before I remember how much I liked it."]]
B.sd_monk_rest = named(REST, "Brother Nothing")
B.sd_monk_wait = named(WAIT, "Brother Nothing")

-- A Dead Man's Name
B.sd_name_1 = [[The dead man was a recluse. Rich, old, strange, with no living family; he lived alone in a great house on the hill for thirty years and nobody in the town ever saw his face.

Now his lawyer is reading the will. You can hear it through the open window of the house as you pass: a dry voice, reading to an empty room. No heirs have come. Nobody has come at all. The lawyer reads on regardless, page after page, to rows of empty chairs.

It would be so easy. You could walk in through that door right now, and stand at the back, and say, in a voice choked with grief, that you are his long-lost son.

Nobody would know. Nobody ever knew his face.]]
B.sd_name_2 = [[You have his house. His money. His fine silk robes, which almost fit. And his enemies, who are numerous, and patient, and begin to send you letters with no signature.

You also find his diary. It is in a locked drawer in the study, behind a false panel, and it takes you a week to find the key.

He was a cultivator once. You read it all night, by candlelight, at his desk. Forty years ago he was one of the great young talents of a great sect. Then something happened, something the diary circles round and will not say, and he ran, and hid, and built this house, and never cultivated again.

The technique is all there. Every page.]]
B.sd_name_3 = [[You tell them you are the dead man himself. Risen from the coffin.

The town believes you. Too well. That is the problem.

Within a week, people are coming up the hill to the great house every morning. Bringing you their sick to touch, in carts and on stretchers. Bringing you their dead to bless. Because anyone who came back from a coffin, they reason, must be holy, must have seen the other side, must have power over it.

They kneel in the courtyard. They leave offerings on the step. An old woman kisses the hem of your robe, and will not let go.]]
B.sd_name_4 = [[The dead man's enemies come at last. Not with letters this time.

A sect he betrayed, forty years ago, in the thing the diary would not say. Twelve of them, in black, standing in the courtyard of the great house in the rain, very patient. Their leader is an old woman with one arm.

You try to explain. You are not him. You never met him. You just took his name.

They do not care. You can see it in their faces. Forty years they have waited for this. You have his name. You will do.]]

-- The Mountain God's Offering
B.sd_offering_1 = [[The shrine at the top of the peak is tiny, a stone box no higher than your waist, with a carved face on the front so worn that it is just a suggestion of a face. In front of it, on a stone dish, there is an offering: a peach, a bowl of rice, a cup of tea.

The offering has not rotted in a hundred years. The peach is perfect, golden and blushing, still with the bloom on its skin. That tells you everything you need to know.

You eat the peach anyway. You are hungry, and it is very beautiful.

It tastes like a summer you never had. Long evenings, warm grass, someone calling your name from a house.

Then the mountain clears its throat.]]
B.sd_offering_2 = [[The mountain god is not angry, exactly. You expected anger. It is something else, coming up through the rock under your feet like warmth from a hearth.

It is lonely. Nobody has visited in a century. Nobody has prayed. Nobody has climbed the peak except goats and the occasional lost hunter. The peach was the last offering anyone ever left.

It wants you to carry a message, it says, in a voice like stones settling. Down to the river god on the plain. Its old friend. They used to talk all the time, it says, the mountain and the river, every spring, when the snow melted.

The river stopped writing, a hundred years ago. The mountain would like to know why.]]
B.sd_offering_3 = [[You ate a god's meal. You understand that now, too late. A god's meal gives you a god's hunger.

Ordinary food is ash in your mouth. Bread, rice, meat: you chew and swallow and it is like eating dust. You grow thin. Only Qi will do now, raw Qi, drawn from the world, and you need a great deal of it.

And the mountain is watching. You can feel it, wherever you go, from the plain: a great patient attention, like a parent watching a child with a knife. Waiting to see where you will take it from.]]
B.sd_offering_4 = [[The mountain remembers you now. You can feel it when you pass within sight of the peak, a slow turning of attention like a head turning on a pillow.

So does the river, probably. And the river's friends, and their friends. Word gets round among gods, slowly, over decades, in the creak of ice and the flood of spring.

Gods have long memories. They also have short tempers, and very old grudges, and nothing much to do. And you are in both, now, the memory and the temper. You will be in them, you suspect, for a thousand years after you are dead.]]

-- Pebble
B.sd_pebble_s1 = [[A child is sitting where the gate's shadow is coldest: the spot right under the arch where the wind comes through, where even the beggars will not sit. Thin wrists. Bare feet, black with dirt. A stone held in one fist, held the way you would hold a knife.

They call themselves Pebble, you learn later, because nobody ever gave them anything else.

They are not watching your face. Nobody watches faces, in their world; faces lie. They are watching your hands. Carefully, steadily, as you come through the gate. To see whether those hands are going to give, or take.]]
B.sd_pebble_s1t = [[You crouch down and teach them one breathing form. The simplest. In for four, hold for four, out for six, and feel for the warmth below the navel.

They get it wrong four times. They scowl. They are clearly sure you are mocking them somehow.

On the fifth time, their eyes go very wide.

"It's warm," Pebble says. They put both hands flat on their belly, astonished. "Is it meant to be warm?"

Somewhere very far off, too far for either of you to feel, the heavens notice one more cultivator, and make a small note.]]
B.sd_pebble_s1w = [[You take them in. Pebble walks two steps behind you on the road with a pack nearly their own size on their back, and refuses every offer of help with it, and never lets you out of their sight.

They do not talk. They eat everything you give them, fast, with their arm round the bowl.

That night, by the fire, they ask, very carefully, not looking at you, whether you are going to sell them.

They ask it the way you would ask about the weather. As if it is a reasonable question. As if they want to be ready. And you realise, looking at their face in the firelight, that someone already tried.]]
B.sd_pebble_s1s = [[The sect recruiter is a fat man with a scale. He weighs the child. He looks in their mouth, like a horse. He counts out spirit stones into your hand, two handfuls.

He counts the stones twice. He counts the child once.

Pebble does not cry. They stand beside the recruiter's cart while he writes in his book, quite still, and they look at you. The way they looked at your hands at the gate, that first day. Carefully. Steadily.

And you understand that they were right to.]]
B.sd_pebble_s2 = [[Pebble is taller now. Much taller, and much harder to surprise. They come to find you at an inn one evening and you do not recognise them until they sit down across from you, in a borrowed sect robe a little too big in the shoulders, with a sword on their back.

They have a question. They have been saving it for years; you can tell from the way they put both hands flat on the table before they ask it.

Will you take them as your disciple? Properly. The old way. Or should they go and find a master who will?

They look at your face this time. Not your hands.]]
B.sd_pebble_s2d = [[Pebble kneels the old way. Right there in the inn yard, in the dust, forehead to the dirt, three times, the full disciple's bow that nobody bothers with any more.

You do not stop them. You could. You do not.

When they stand up they are your student, and you are their teacher, for the rest of your lives. Whatever else you are, whatever else you have done or will do, you are now somebody's teacher.

It weighs exactly as much as you feared.]]
B.sd_pebble_s2t = [[You test them in a real fight first. Not a bout: a real fight, on the hillside behind the inn, with real swords.

They lose. They get up.

They lose again, differently. They have learned from the first time; you can see it. They get up again, slower, with blood on their lip.

The third time, they nearly do not. They lie on the grass for a long moment, staring at the sky. And then, with a sound halfway between a groan and a laugh, they get up.]]
B.sd_pebble_s2u = [[You fight them. Properly. They fight like someone who learned by being hit: no style, no forms, all elbows and teeth and the next thing that comes to hand. It is ugly and it is very effective.

You win. Barely. Much more barely than you would like.

They lie in the dust at the end of it, flat on their back, bleeding from the nose, and laugh up at the sky.

"Next time," they say.

There will be a next time. You both know it.]]
B.sd_pebble_s2k = [[It is quick. They do not understand it. They are looking at your face, the way they learned to, and they do not see it coming in your hands.

You will remember both of those things for longer than you want. The quickness, and the not understanding.

Whatever Pebble would have become, the sect they might have founded, the students they might have taught, the stone over a door, the twelve bows, all of it, is now a road that nobody will ever walk. You stand at the start of it, for a moment, looking down it, and then you turn away.]]
B.sd_pebble_s2_sold = [[A disciple of the Iron Gate sect blocks your road. Taller than you, now. Colder. In the black and iron grey of a sect you know by reputation. A small stone hangs from a cord around their neck.

You know them by the stone before you know the face.

"You sold me for two handfuls," Pebble says. Very calm. "I counted." They look at you for a long time. "I practised what I'd say to you. Every night, for years. I had it all ready." They touch the stone on its cord. "I've decided not to say it."]]
B.sd_pebble_s3 = [[Pebble has founded a sect. Not a large one. Twelve orphans, in a rebuilt mill on a stream in the hills, with a flat grey stone set over the door where a signboard should be. The Gate Stone Sect.

Pebble shows you round. The bunks, built by the children. The practice yard, swept every morning. A wall of names. A kitchen with a big pot. A small library: four books, very carefully kept.

It is the most important thing Pebble has ever made. You can see it in the way they touch the doorframe as they go in.

And you could end it in an afternoon. You both know that too. Pebble watches you, as you look round, the old careful way.]]
B.sd_pebble_s3b = [[The mill burns well. It was old wood, dry, with years of flour dust in the beams. It goes up like a torch in the night, and the stone over the door cracks in the heat and falls.

Pebble's students scatter into the hills. All twelve. They do not come back.

But they carry the story of you with them, all twelve of them, into twelve different valleys. They tell it for the rest of their lives, to their own students, and their students tell it to theirs. In every version you are the villain.

Which is fair.]]
B.sd_pebble_s3e = [[You stay. You do not take it; you simply stay, and help, and on the first morning of spring Pebble lines the twelve children up in the yard and they turn to you, and bow.

Twelve bows. Clumsy, crooked, earnest. One of them falls over.

In ten years there will be forty. In a hundred, the Gate Stone Sect will be spoken of in the same breath as the great old sects of the mountains, and its founders' names will be carved over its gate.

And it all came from this: you, stopping at a cold gate once, and looking down at a child with a stone in their fist.]]
B.sd_pebble_s3t = [[You tell Pebble you are taking the sect. You expect a fight. You came ready for one.

Pebble looks at you for a long moment. Then they reach into their robe and take out the key to the mill, an old iron key on a string, and hold it out to you.

They hand you the key without a fight.

That is the worst part. They do not argue. They do not plead. They just give it to you, the way they gave you everything else, once, when they were small, and walk out of the gate, and do not look back.]]
B.sd_pebble_rest = named(REST, "Pebble")
B.sd_pebble_wait = named(WAIT, "Pebble")

-- The Pig That Would Be a Dragon
B.sd_pig_1 = [[It is a pig. You want to be clear about that. It is an ordinary farmyard pig: spotted black and pink, round as a barrel, standing in the mud of its pen behind the farmhouse.

It watches you eat your lunch on the fence with naked envy. Not the way pigs usually look at food. The way a person looks at something they want.

The farmer will sell it for a handful of coins. He seems keen to be rid of it.

"Don't feed it pills," he says, as you count out the coins. He says it very seriously. "Whatever you do. Last fellow fed it pills."]]
B.sd_pig_2 = [[You feed it pills. Of course you do.

The pig grows. That is the first thing. Then it grows Qi: you can feel it, a warm buzz in the air around it, like a hive. Then it grows opinions. It has strong views about the quality of its food, the comfort of its bedding, and the route you take each day.

By the third month it has a spiritual root, a sense of destiny, and a single golden scale on its snout, shining in the sun.

It looks at you, now, the way a general looks at a junior officer.]]
B.sd_pig_3 = [[There is a waterfall in the hills called the Dragon Gate. A great white cataract, a hundred feet high, roaring down a cliff into a green pool. Carp leap it, the old stories say, every spring. And those that make it to the top become dragons.

Your pig stands at the edge of the pool for a long time, in the spray, staring up at it. Its golden scale gleams wet. It does not move.

Then it turns round, slowly, and looks at you.]]

-- The Shadow Peddler
B.sd_shadow_1 = [[The peddler's cart is parked in the corner of the market where the awnings make it darkest. It is full of shadows. Folded like laundry, in neat piles, each one tied with string and labelled in small neat handwriting: Magistrate, middling. Dancer, very fine. Soldier, slightly worn.

The peddler is a thin smiling man with no shadow of his own. He looks you up and down. Then he looks at the ground at your feet, and holds up a measuring tape to your shadow, quite professionally.

"Yours is a good one," he says. "Dark. Well shaped. Hardly used." He makes a note. "I'll give you a hundred years of luck for it."]]
B.sd_shadow_2 = [[Without a shadow, the world treats you differently, in small ways first.

Dogs bark at you. Mirrors take a moment to decide what to show. Children notice, and stare, and point, and are hushed. Ghosts, on the roads at night, nod at you as one of their own, politely, and you find yourself nodding back.

And your luck is impossible. Coins land your way up every time. Arrows miss. A roof tile that should have split your skull lands a hand's width to the left. You find coins in the street. Doors you need are unlocked.

You have never been so lucky, or so lonely.]]
B.sd_shadow_3 = [[You buy someone else's shadow instead. The peddler offers you a choice, and you pick one labelled General Wu, very good condition, one careful owner.

It fits badly. It is a size too big and it has habits.

It stands at attention when you slouch. It salutes officers. When you are nervous, it draws its sword, a shadow sword, on the ground beside you, and people step back. When you sleep, it keeps watch.

And in fights, it fights. Properly, on its own, a step ahead of you, a dark shape going in under the enemy's guard. It is very brave. Much braver than you.]]
B.sd_shadow_4 = [[On a night with no moon, the peddler comes back. You hear his cart first, the creak of wheels in an empty street, and then he is there, at the foot of your bed, smiling.

"Interest is due," he says.

Behind him, in the street outside your window, his cart is stacked high with shadows. And as you sit up, every one of them, all the folded piles, all the magistrates and dancers and soldiers, turns to look at you.]]

-- Zhou the Third
B.sd_zhou_s1 = [[Zhou the Third is the youngest son of a merchant house, and dressed like it: silk on silk, rings, a fan he does not know how to use. He finds you at a teahouse and buys you a meal before he says a word.

He is, it turns out, the only one in his family who reads the ledgers.

"My brothers want to sell salt," he says, leaning in. "Salt! Like our grandfather. Like everybody." He taps the table. "I want to sell spirit stones to people who don't know they need them yet. Farmers. Fishermen. Midwives." His eyes are shining. "But I need a cultivator. Someone who can carry one without it eating their arm off."

He sits back. "Interested?"]]
B.sd_zhou_s1k = [[The purse is fat. Very fat. More money than you have held in your life, taken off a young man in an alley who did not see it coming.

You count it in an inn room that night, twice.

The merchant house of Zhou has a long memory and a longer reach. You learn that over the following year. From now on, on every road you walk, in every inn and every market, there is someone being paid to watch for your face. A pedlar who looks a little too long. A stable boy who runs off to tell someone. You never see the same one twice.]]
B.sd_zhou_s2 = [[Zhou's elder brothers have decided he is a threat. They have decided it with fire.

Ledgers are burning. Warehouses are burning. The house of Zhou's own wharf has gone up in the night, and their own servants are fighting in the street with clubs.

You find Zhou the Third hiding in a teahouse, in the back room, in his plain clothes, with a soot-black face and a lacquered box held tight against his chest. The deeds. All of them: every property, every ship, every debt the house is owed.

"I need one more favour," he says, when he sees you. He tries to smile. "A large one."]]
B.sd_zhou_s3 = [[Zhou the Third heads the house now. What is left of it. He sits at the head of the long table in the family hall, in his father's chair, which is too big for him, with burned ledgers stacked around him.

He looks older. Much older. He has not slept, you suspect, in a month.

He offers you a seat at the table, on his right hand. A tenth of everything, forever. And a question, which he asks you very seriously, looking straight at you.

"Do you want to be rich," he says, "or do you want to be free? Because I've thought about it a great deal, and I can only make you one."]]
B.sd_zhou_rest = named(REST, "Zhou the Third")
B.sd_zhou_wait = named(WAIT, "Zhou the Third")

-- The Ledger's Children
B.sq_butcher_a = [[Small fingers tied the knots. You remember the cellar, and the ledger with the sect's seal, and what you did about it.

You left nobody. You were sure of that. You checked.

You were wrong. She is standing in the road in front of you, years later, in the market at Stonegate: a girl of about nine, the size of a broom, in clothes too big for her. She has a net. It is very well made. The knots are tiny and perfect, tied by small fingers.

She has clearly been practising for a very long time. She holds it ready, the way her mother taught her.]]
B.sq_butcher_o1 = [[You walk into the net. You just step forward into it, and let it fall over you, and stand there.

She does not know what to do with you. She has planned for fighting, and running, and dying. Not this.

In the end she ties you to a post in the market square with the net, very securely, and sits down on an upturned basket in front of you, and reads you every name. Her family. Her neighbours. Everyone in the street. Everyone you left nobody of.

It takes two days. People stop to listen. She has a lovely voice.]]
B.sq_butcher_o2 = [[You cut the net. One stroke, and it falls apart in pieces on the road, and she is left holding the cord with nothing on the end of it, staring at you.

She runs.

She comes back the next year, with a better net. You cut that one too. And the next. Every year, the same day, the same road, a better net: finer knots, cleverer weights, traps within traps.

The eleventh nearly works. It nearly works very well indeed. You stand in the road afterwards, picking pieces of it out of your hair, breathing hard. You are strangely proud.]]
B.sq_butcher_o3 = [[You finish the page. The page in the ledger, the one with the sect's seal, that had one family's name left on it.

It is quick, and quiet, there in the market road, and nobody sees.

The page is full now. Every line. Every name crossed out, the whole household, the knot-tying children and all, in your own hand.

Nobody will ever read it.]]

-- The Village That Stopped Praying
B.sq_fed_a = [[You felt it go out like a tooth. One morning there was a warmth missing, a little sour taste at the back of your Qi that you had grown used to, gone. One of your villages has stopped praying.

You go and look. The shrine is still there, your clay face in it, badly done. But the lamp is out, and the rice dish is empty, and the villagers have put up a notice on a board, nailed to the front.

It says: CLOSED. UNDER NEW MANAGEMENT.

The new management is a donkey. It is standing in the shrine, in front of your clay face, chewing, with a garland of marigolds round its neck. A woman is lighting a lamp for it.]]
B.sq_fed_o1 = [[You bow to the donkey. A proper bow, from the waist, one god to another.

The donkey considers you, chewing. Then it accepts.

Nothing else happens. The villagers go about their business. The donkey eats the offerings and stands in the shrine and occasionally brays. It grants no wishes, demands no worship, smites no one, and tastes of nothing at all.

It is the most restful god they have ever had.]]
B.sq_fed_o2 = [[You remind them. You do not threaten; you just walk through the village, slowly, in the evening, letting them see you, letting them remember what you are and what you can do.

They pray again. The next morning the lamp is lit in front of your clay face, and the rice is there, and the donkey has been led away.

The prayer comes to you at dusk, warm and dutiful.

It tastes of notices.]]
B.sq_fed_o3 = [[You apply for the position. Not as their god. As the donkey's groom.

They give it to you, a little puzzled. You feed the donkey and brush it and lead it out to graze. You muck out the shrine. You polish its marigolds. You are a good groom; you take it seriously.

After a year, one evening, somebody lights a lamp for you. In the shrine, next to the donkey's lamp. A little lower.]]

-- The Doorway Is a Town
B.sq_gate_a = [[They built it round you. The doorway where you stood, nine days, between two armies, so long ago: it is a town now.

Houses grew up on both sides of it. Then a market. Then an inn, right in the middle, on the spot where you stood, called the Nine Days. Both old armies drink there, the grandsons and granddaughters, and argue about history, and sometimes fight, and mostly just drink.

Tonight, when you come in out of the rain, somebody has drawn a line down the middle of the room. In chalk, carefully, all the way along. One army's people on one side, the other's on the other.

The room has gone quiet. Everyone is looking at the line, and then at you.]]
B.sq_gate_o1 = [[You sit on the line. You take a stool and put it right on the chalk, in the middle of the room, and order soup.

Nobody says anything. Nobody moves.

You do it again the next evening. And the next. Every evening, for a month, the same stool, the same soup, right on the line.

Until it is simply where you sit. Nobody remembers what the line was for. People say, meet me by the stranger. People say, the seat on the line.]]
B.sq_gate_o2 = [[You rub it out. You lick your thumb and lean over and rub out a length of the chalk, a hand's width, and sit down in the gap.

Someone draws it again, the next night. Someone else, from the other side, rubs it out. Someone draws it. Someone rubs it out.

By the end of the week it is a game. There are rules. There is scoring: points for a clean line, points for a clean rub. By the end of the month there is a league, and a trophy, and the two old armies are playing each other on Tuesdays.]]
B.sq_gate_o3 = [[You draw a second line. You take the chalk and draw another one, across the first, from the door to the fireplace.

Now there are four sides. The room is cut into quarters.

Nobody can remember which side they were on. People stand up and sit down and look at the lines and argue about which quarter is whose. Friends find they are in different quarters. Old enemies find themselves sharing one.

They buy each other drinks out of sheer confusion. By midnight the whole inn is singing.]]

-- The Girl with the Lamp
B.sq_girl_a = [[She is grown. You almost do not know her: the girl who relit the lamp at the last shrine, who told you it was not for you, it was so they could see.

She has nine hundred lamps now. Along the whole pilgrim road and up into the hills, every one tended. She walks the road with a staff and a basket of wicks and oil, and there is a waiting list of villages that want one.

She sits down on a milestone beside you, and sighs, and pushes her hair out of her eyes. There is oil on her hands.

"It got out of hand," she says. "It was only so we could see."]]
B.sq_girl_o1 = [[You help her count them. It takes a week, walking the whole road with her, from lamp to lamp, making marks on a stick.

Nine hundred and four.

The last one is in an empty house, at the end of a lane, high up in the hills. A farmhouse, deserted, the door open, the roof half fallen in. And in the window, burning, a lamp.

Neither of you says whose house it is. You stand in the lane together and look at it for a long time.]]
B.sq_girl_o2 = [[You lean over and blow one out. The nearest one.

She flinches. Her hand goes out to it, the old reflex, twenty years of keeping them lit.

Then she laughs. She laughs and laughs, sitting on the milestone. Then she gets up and blows out eight more, one after another, down the road, running between them, laughing.

Then she goes home, and sleeps for two days.]]
B.sq_girl_o3 = [[You ask her what they can see, by all these lamps. What the light is for.

She considers. Then she picks up the nearest lamp and turns it round to face you, so that the light falls on your face.

"You," she says. She tilts her head, studying you in its glow. "Going the wrong way, mostly."]]

-- Two Hundred and Six
B.sq_grain_a = [[You meet one of them. One of the two hundred and six, from the valley under the dam.

Except he is not. He was in the hills that day, fetching a goat. He should have been two hundred and seven. His whole family was in the valley.

He is a man of forty now, thin, careful, in an accountant's grey coat with ink on his cuffs. He found you through the census records. He learned accounting, he tells you, sitting down across from you at the inn, specifically so as to be able to ask you, properly, about the sum.

He takes out an abacus and lays it on the table.]]
B.sq_grain_o1 = [[You go through it with him. Line by line, the whole calculation, the grain against the people, as you did it that day in the rain. He moves the beads. You speak the numbers.

It takes all night.

There is an error on the fourth line. A small one. A miscount of the carts, at the granary door, that day. It is very small.

It is about the size of a boat. One more boat. Enough for, perhaps, a family.

He looks at it for a long time. Then he puts the abacus away.]]
B.sq_grain_o2 = [[You give him the grain. Not that grain; that grain was eaten, long ago, by a province that did not starve. But grain. All you can buy. Cartloads of it, delivered to the valley.

He does not want it. He tells you so, coldly. He takes it anyway.

The next year you pass that way and there is a building on the high side of the valley, above where the dam was, where the flood could not reach. A school. Children in the yard. A sign over the door with two hundred and six names carved on it, small, all the way round.]]
B.sq_grain_o3 = [[You tell him it was correct. The sum. It was correct then and it is correct now.

He is silent for a long time. He looks at his abacus.

"Yes," he says at last. He nods. He has checked it, of course, a thousand times. "I know." He puts the abacus away, very carefully, in its cloth.

"I only wanted to hear how you say it."]]
return B
