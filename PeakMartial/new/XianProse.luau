-- XianProse (v28 part 14): the story read like a novel.
-- 1. Novel-length rewrites of the shared scenes that carry most chapters: the braided roads (XianBraid S1/S2), the detours and
--    the "After" chapters (XianExpand). Same events and the same choices; only the telling is longer. {from}/{to} are filled in as before.
-- 2. P.wrap: for short story beats, a lead-in, the body you are wearing, what goes on in your head (your personality) and how your
--    karma colours it. Picked by chapter id, so a chapter reads the same each time you open it, and kept apart from recent chapters.
local P = {}
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 2147483647 end; return h end
local function pick(t, seed, salt) return t[(hash(seed .. salt) % #t) + 1] end

-- ════════════════════════════════════════════════════ the braided roads, stage 1 (by scene title)
P.S = {}
P.S["Someone Remembers"] = [[You did not think anyone was watching. People rarely are, in your experience; they are busy with their own lives, which is as it should be. But someone was.

She is sitting on the low wall by the ford with a basket of river stones in her lap, smooth grey ones, the kind a river spends a hundred years on. Her hands are red from the cold water. She watches you for a long time without saying anything, long enough that you begin to wonder whether you have done something wrong, and then she says, very quietly, "Thank you."

That is all. She does not explain what she saw or why it mattered to her. Perhaps it was someone she knew. Perhaps it was just that it happened at all.

She asks where you are going. When you tell her, she frowns at the road as if it has personally disappointed her. "There's a better way," she says, "along the riverbed, if you don't mind wet feet. Shorter. Nobody watches it." She weighs a stone in her palm while she waits for your answer.]]
P.S["A Debt in Your Favour"] = [[News travels faster than you do. You have noticed this before, and you notice it again now: by the time you reach the next village, word has walked in ahead of you, shaken out its coat and sat down at every table, and someone has already decided you are the sort of person who helps.

It is not entirely comfortable, being decided about. You feel the looks on you as you come up the lane: hopeful, measuring, a little embarrassed, the way people look at a stranger they are about to ask for something.

An old man is waiting at the gate. His cart is sunk to the axle in a rut that has been a rut since before he was born, and the ox has given up on the whole affair and is eating the hedge. Beside the cart a boy of about six is crying with the steady, professional dedication of a child who has been crying for some time and sees no reason to stop. The old man does not ask. He just looks at you, and at the cart, and back at you.]]
P.S["The Lamp Left Burning"] = [[Night comes down early in this country, all at once, like a lid. You are still looking for somewhere to sleep when the last of the light goes, and for a while you walk by feel, by the sound of your own feet on the road.

Then you see it: a small shrine set back among the trees, no bigger than a cupboard, and inside it a lamp still burning. Not guttering, not nearly out. Burning steadily, as if someone trimmed the wick an hour ago and expects you.

There is a bowl of rice on the step, still faintly warm. A blanket, folded with care. No footprints that you can find, no sound of anyone in the trees, only an old wooden god with its face worn smooth, watching nothing in particular.

There is a little Qi in the air here. Clean and old, like water at the bottom of a well. You stand at the edge of the lamplight and feel it settle on your skin, and you are suddenly aware of how tired you are.]]
P.S["A Sect Disciple Takes Note"] = [[For the last li, someone has been walking behind you. You noticed her a while back: a young disciple in plain grey, a sword at her hip that is clearly older than she is, keeping exactly the same distance no matter how you change your pace.

When you stop, she stops. When you turn round, she bows, deeply and correctly, the bow of someone who has practised it in front of a mirror.

She cannot be more than sixteen. Her robe has been mended at the elbow with thread that does not quite match. She straightens, takes a breath, and says the thing she has clearly been rehearsing for the last li.

"My elder said to watch for people like you." A pause, as she realises the rest of the speech has gone. "She did not say what to do once I found one." She looks at you with enormous seriousness, waiting, as if you might know.]]
P.S["Rain on Good Intentions"] = [[The rain comes on without warning and without mercy, the kind that does not fall so much as arrive, sideways and cold, filling your collar and your boots in the time it takes to swear about it. You run for the only shelter in sight: the dark arch under an old stone bridge.

You are not the first. Three children are already there, pressed together against the dry back wall, and a yellow dog with one ear up and one ear down. The eldest child is perhaps nine. She has her arm round the other two, and the look on her face is the look of someone who has decided to be responsible for everything.

Nobody says anything. The rain roars on the river. The dog considers you, then lies down again, which you choose to take as approval.

The children look at you the way people look at weather: something that has happened to them, that they did not choose, that might be good or might be very bad, and that they will simply have to wait out.]]
P.S["A Healer's Question"] = [[A travelling healer catches your sleeve as you pass her stall. Her stall is a blanket on the ground, three jars and a sign with a painted hand on it; she is old in the way of people who have walked a great many roads and will walk a few more.

"You've been near something," she says, and sniffs, close to your collar, like a woman choosing melons. "Yes. Kindness leaves a smell. Most people can't tell. So does the other thing." She lets go of your sleeve. "Hard to say which this is. Bit of both, maybe. That's the commonest."

Her eyes are pale and very sharp. She does not seem afraid of you, which you notice, because these days most people are a little afraid of you.

She offers to read your meridians: the full reading, she says, palm and pulse and the back of the neck, the one she does for sect elders. "Not for a coin," she adds. "For a story. A true one, if you have it. I collect them."]]
P.S["Gratitude Is Heavy"] = [[The family you helped will not let you leave. You try, politely, at the door, and find a cup of tea in your hands. You try again after the tea and are sat down to dinner, a real dinner, the kind a household cooks when it wants a guest to understand exactly how grateful it is: four dishes, rice from the good jar, a chicken that was alive this morning and had plans.

After dinner, a daughter is mentioned. Not directly. She is described, as one might describe a field: hard-working, sound teeth, good with accounts. Then a dowry is mentioned, and then an actual field, with good drainage, which the grandfather walks you out to see by lamplight.

Everyone is smiling. Nobody means any harm. The daughter, for her part, rolls her eyes at you across the yard with an expression of such complete apology that you almost laugh.

It takes real effort to get out of a house where everyone loves you. It may take more effort than you have.]]
P.S["The Little Miracle"] = [[You walked this road at dawn, lost in your own breathing, Qi turning slowly through you the way it does on good days. You did not think about the fields on either side. You did not think about anything.

Coming back at noon, you see what you did. Along the verge where you passed, the plants have straightened. The beans that were yellow and hanging this morning stand green and upright. The barley has lifted its heads. There is a line through the dry field exactly as wide as a person, running exactly where you walked.

Nobody saw you do it. You are not certain you did. Qi does strange things when it is left to itself, and yours has been growing in ways you do not always follow.

The farmer saw the result, though. He is kneeling in the mud at the edge of his field, a man of fifty with a face burnt brown by forty summers, and he has his forehead pressed to the ground, and he will not get up.]]
P.S["The Long Way Round"] = [[You keep your own counsel and your own pace. It is a good day for it: high cloud, a cool wind, nobody on the road who wants anything from you. The road climbs and narrows and becomes, somewhere around midday, a goat track along the edge of a cliff, with a long drop on one side and gorse on the other.

Then the land falls away and the view opens out all at once, the way views do in this country, as if someone has pulled back a curtain. Three valleys lie below you in the haze, one after another, each a little bluer than the last.

From up here you can see the smoke of two villages, thin and straight in the still air of the valleys. People. Cooking fires. Everything that goes with people.

And in the third valley, the far one, something catches the sun. Metal. A flash, then nothing, then a flash again, as if whatever it is moves. You stand at the cliff's edge with the wind pulling at your sleeves and consider which way to go down.]]
P.S["A Merchant's Ledger"] = [[A merchant falls into step beside you without asking, which merchants do. He is round and pleasant and wears three rings on each hand, and he has opinions about everything you pass: the price of salt in this province, the state of the road, the shocking manners of the young.

You let him talk. It is easier than not. After a while the talk curves, the way a merchant's talk always curves, towards business.

He has a ledger. He shows it to you: a fat book bound in oiled cloth, full of names and sums in a small neat hand. Debts, owed across the whole province. He buys them cheap from people who have given up collecting, he explains, and sells them on to people who haven't. "A service," he says. "Debts are like fruit. They go bad if nobody picks them."

He taps a page. "This one, now. Cheap. Very cheap." He smiles. "The man is dead, you see. His son isn't."]]
P.S["Weather Turns"] = [[By afternoon the sky has gone the colour of old bruises, yellow at the edges and purple in the middle, and the birds have stopped singing. You know what that means. Everybody who grows up anywhere knows what that means.

You find shelter just before it breaks: a ruined watchtower on a rise, three walls and half a roof, the kind of place soldiers built once to watch for something that never came. Inside, out of the wind, there is a fire already laid. Dry kindling, split logs, a flint beside it. Nobody there.

You wait. Nobody comes. The storm arrives with a sound like the sky tearing, and the rain comes in through the broken roof in sheets, and you light the fire because you would be a fool not to.

It is only when the flames catch and the room fills with orange light that you see the words on the wall above the hearth. Scratched into the plaster with something sharp, in a hurry, the strokes uneven: DON'T SLEEP.]]
P.S["Two Roads at a Stone"] = [[The road forks at a waystone: a squat grey pillar, older than any of the villages it points to, with two carved arms. Travellers have been touching it for luck for so long that the top has worn smooth and dark as a river stone.

One arm bears the name of a town you know, a market town, honest and dull, half a day away.

The other arm has been chiselled off. Not broken: chiselled, carefully, stroke by stroke, by someone who had a great deal of time and wanted to be thorough. The marks are old. Moss has grown into them.

You look down both roads. The known one is rutted and well walked. On the other, the one with no name, the grass grows taller, almost to the knee, and the trees lean in close over it, and it is very, very quiet.]]
P.S["A Quiet Hour"] = [[For once, nothing happens.

You almost do not recognise it. You come over a rise and there is a stream, clear and shallow and talking to itself over the stones, and beside it a flat rock that has been in the sun all morning. Nobody is chasing you. Nobody needs anything from you. Nobody is lying in wait, or hungry, or about to make you an offer.

You sit down on the warm rock. Dragonflies, blue ones, stitch the air above the water. Somewhere a long way off a cuckoo is calling, and a long way off from that, another answers.

The Qi here moves slowly, like the water: unhurried, unbothered, going where it goes. You feel it move through you and find, to your surprise, that you are not in a hurry either. You could stay here a long time. Perhaps you should.]]
P.S["Rumours in a Tea House"] = [[The tea house is a low room full of smoke and noise and men who should be working. The tea is bad. The rumours are worse, which is to say they are excellent, and you take a bench in the corner and let them wash over you like weather.

A sect is recruiting in the next province: anyone with a spark of Qi, no questions asked, which means a great many questions will be asked later. A lord in the east is dying, slowly and with a great deal of paperwork. And a beast has come down from the hills and taken three goats and a tax collector.

Every table has a different version. The beast is a tiger, a bear, a demon, a very large dog. The lord is poisoned, cursed, simply old. The sect is a front for something, everybody agrees, though nobody agrees on what.

Nobody agrees on anything, in fact, except that the tax collector had it coming. On that, the whole room is united, and someone at the back proposes a toast.]]
P.S["The Wrong Turn"] = [[It becomes clear around noon that you have gone wrong.

You walked this road yesterday; you are almost sure of it. You remember the split pine, the stream, the cairn with the red rag tied to it. But the road does not go where it went yesterday. The pine is on the wrong side. The stream runs the wrong way. And where yesterday there was nothing but hillside, there is a cottage.

It is a perfectly ordinary cottage. Whitewashed walls, a thatched roof, a vegetable patch with the beans staked out neatly. Smoke rises from the chimney.

The door is open. Inside, you can see a table set for one, a clean bowl and a spoon, and on the fire a pot of soup is simmering. It smells wonderful. It smells exactly like soup your mother used to make, which is strange, because you are quite sure you never told anyone about that soup.]]
P.S["A Stranger at the Fire"] = [[You have made camp in a hollow out of the wind, and the fire is going well, when a stranger comes out of the dark and sits down across it from you without a word. You let him. It is that kind of road.

He is thin and grey and wrapped in a cloak that has been rained on for a long time. He does not offer his name and you do not offer yours. He does not eat. He just holds his hands out to the flames and stares into them, and you share nothing but the fire, which is sometimes the most honest thing two travellers can share.

Near midnight, without looking up, he says: "You're the one, aren't you. From the story."

You wait for more. There is no more. He lies down, pulls the cloak over his head and goes to sleep, or pretends to.

In the morning he is gone. There are tracks leading away from the fire, clear in the frost. They go a little way towards the hills, and then they stop.]]
P.S["Word Gets Around"] = [[What you did has got here before you. It is already being told in the next town, at the well, in the market, over the counter of the tea shop, and it is being told better than it happened.

In this version you are taller. In this version there was more blood, and you did not hesitate, and at the end of it, you smiled. You hear it from a boy selling chestnuts who has no idea who you are, and the way he tells it, with relish, makes something turn over in your stomach.

You walk down the main street and the street changes around you. Conversations stop. A woman pulls her washing in off the line as if you might want it. People cross to the other side, not hurrying, not quite looking, the way you would cross away from a dog you were not sure of.

A few of them cross towards you. That is worse, in its way. They have the look of people who have heard what you can do and have a use in mind for it.]]
P.S["Something Follows"] = [[You are being followed. You have known it for two days now, the way you know there is someone behind you in an empty room.

Not by a person, you think. You have looked. There are no tracks, no broken twigs, nobody on the road behind when you turn. It is something else: the shape of what you did, given a little weight and a little darkness and sent after you. It is at the edge of the firelight when you camp. It is in the gap between two trees when you walk. It is in the corner of your eye, always, and never when you look.

You stop sleeping well. Your Qi runs rough, snagging like thread on a nail. You catch yourself listening to silence.

On the third night, as you sit with your back to a rock and the fire burning low, it speaks. It speaks from just beyond the light, softly, reasonably. It speaks in your own voice.]]
P.S["The Offer in the Alley"] = [[He catches up with you in an alley between two warehouses, where nobody would see: a man in a fine silk coat, beautifully cut, with dirty hands. You notice the hands. You are meant to notice the coat.

"I heard," he says, falling into step with you, perfectly friendly. "About what happened. Don't worry, I'm not here to judge. Quite the opposite." He smiles. His teeth are very good. "I admire efficiency. You don't find much of it these days. Everyone wants to talk."

He has a name he would like removed from the world. He tells you the name. It means nothing to you, which he seems to think is a point in its favour. Someone inconvenient, he says; someone who knows things they should not.

He has a great deal of silver. He lets you see the weight of it in the purse at his belt, the way a man shows a dog a bone.]]
P.S["Your Hands Are Steady"] = [[You stop at a stream to wash. The water is cold enough to ache, and you cup it and drink and splash your face, and it is only when you are drying your hands on your sleeve that you notice.

They do not shake.

They used to. After the first time, and the second, they shook for days. You would hold a cup and watch the tea shiver. You used to think that was the body's way of keeping score. You are not sure when it stopped. You try to remember, and you cannot find the day.

You look down into the stream. The water has gone still in the pool by the bank, and your reflection looks up at you: clear-eyed, a little thinner than you remember, calm.

It looks rested. That is the worst part. It looks like someone who sleeps very well.]]
P.S["A Patrol Asks Questions"] = [[A sect patrol is holding the bridge: five of them, in the blue of one of the middling sects, young and keen and very pleased to have a bridge to hold. They stop everyone. They stop you.

The eldest, who cannot be more than twenty, has a sheet of paper. On it is a drawing of a face, done in brush and ink, quite skilfully, by someone who was clearly very angry with the subject at the time.

It looks a little like you. Not much. About as much as a portrait painted from a description shouted by a frightened witness ever looks like anyone. The nose is wrong. The eyes are almost right.

"Have you seen this person?" the eldest asks, holding it up beside your face without, apparently, noticing anything at all. Behind him the other four shift their feet and look bored and young and very, very easy to kill.]]
P.S["The Ledger of Small Things"] = [[The inn is unremarkable. The back room is not. You go through looking for the privy and find instead a small warm room lined with shelves, and on the shelves, ledgers: hundreds of them, bound in every kind of cloth, the oldest so old the spines have gone to dust.

An old woman sits at a desk under a lamp, writing. She does not look up. "Sit down," she says. "It's yours I'm on."

She keeps a ledger, she explains, of what people do on this road. Not the great deeds; the great deeds get songs. The small ones. Who shared bread. Who lied. Who looked away. She turns the book so you can see your own page. It is new. The ink is still drying. She has already written it, all of it, things you have told no one, in her small patient hand.

"It isn't judgement," she says, mildly, as you stare at it. "Judgement is somebody else's department. This is just bookkeeping. Somebody has to."]]
P.S["Crows"] = [[The crows have started following you. You do not notice at first. Then you do.

Three, at the start. Then five. Now seven, most days. They do not caw or squabble. They simply arrive, wherever you are going, a little before you: on the fence posts, on the gables of the houses, on the branches of dead trees, sitting in a polite row with their heads cocked, like clerks waiting to take notes.

When you stop, they wait. When you eat, they watch. When you sleep, you sometimes wake and see them against the stars, perfectly still.

In the last village a little girl pointed at them and said something you did not catch, and her mother looked at the crows, and then at you, and pulled her inside and shut the door. You heard the bar go across.]]
P.S["Spoils"] = [[What you took is heavier than it looked. Not in the hand: in the world.

Every inn you stop at wants to know where you got it. They do not ask outright; they ask round the side, the way innkeepers do, with a careful kindness that is not kind at all. Every guard at every gate wants to see it, and holds it a little too long, and gives it back a little too slowly. And every thief on this road, you are fairly sure, already knows exactly what you are carrying and has made plans.

You sleep with it under your head. Then you stop sleeping, mostly, and lie awake listening to the floorboards.

It has been two days now since you slept properly. Your eyes are full of sand. Your Qi is ragged at the edges. The thing you took sits in your pack like a stone in a shoe, and you are beginning to wonder who exactly has taken what from whom.]]

-- ════════════════════════════════════════════════════ the braided roads, stage 2 (they end at {to})
P.S["What Kindness Bought"] = [[It was not much, what you did. You have half forgotten it already. But the road has not.

The road is easier now, in small ways you only notice afterwards. A ferryman waves you aboard and will not take the fee, and will not say why. A farmer's wife gives you directions and a hot bun wrapped in cloth. A yellow dog falls in beside you at the edge of one village and walks with you all the way to the boundary stone, and there it sits down, very upright, as if it has done its job and knows it, and watches you go.

None of it is magic. All of it is a little bit like magic. Kindness goes out from you like a ripple and comes back from strange directions, a long time later, when you have stopped expecting it.

Ahead, over the next hill, lies {to}.]]
P.S["A Lighter Heart"] = [[You notice it the next morning, sitting cross-legged with the sun on your face: your Qi moves cleaner than it did. It runs through your meridians like water through a cleared ditch, without catching, without the little drag and stutter you had stopped noticing because it was always there.

Some cultivators would call that superstition. Karma is a tale for village grandmothers, they would say; Qi is Qi, and it cares nothing for what you did yesterday.

Your meridians do not care what they call it. Your meridians know what they feel. You breathe, and the breath goes all the way down, and something in your chest that has been clenched for a long time lets go.

The road goes on to {to}. You walk it lighter than you have walked anything in a while.]]
P.S["Thanks You Did Not Ask For"] = [[A parcel catches up with you at a crossroads. A boy brings it, running, red in the face, having clearly been told not to come back until he found you. He thrusts it into your hands and runs off before you can give him anything.

Inside, wrapped in a clean cloth: dried fruit, apricots and dates, more than you could buy with a week's coin. A pair of good sandals, new, exactly your size, which means someone looked at your feet when you were not paying attention. And a note.

The note says only FOR THE ROAD. It says it three times, in three different hands: one careful and grown-up, one large and wobbly, one hardly more than a child's drawing of the characters. You don't know any of them. You go back over the last month, village by village, and still can't think what it was that you did.

You stand at the crossroads for a while holding it. Then you put on the sandals. {to} is not far now.]]
P.S["Good Company"] = [[For a stretch of road you are not alone, and it is a good stretch.

You fall in with someone going the same way, a traveller with a pack and a walking stick and a habit of humming, and for a day and a half you walk together. You talk about nothing much. Roads, weather, the price of rice, a song you both half know. You share a fire and a pot and a silence that is not uncomfortable. It has been a long time since you had a silence that was not uncomfortable.

At the fork they turn off, towards their own business. They stop and press your hand in both of theirs, warmly, and look at you as if they mean to remember your face. "Come back this way," they say. "Will you? Come back this way."

You say you will. You find you mean it. You walk on toward {to}.]]
P.S["The Road Goes On"] = [[Nothing much changes, and that is its own kind of mercy.

The road goes on, up and down, through country that does not ask anything of you: fields, a wood, a river crossed on stepping stones, a village where nobody looks twice. The world keeps its distance, politely. You keep yours. You eat when you are hungry and sleep when it gets dark and cultivate in the grey hour before dawn, and the days go by like beads on a string, each one much like the last.

There is a kind of cultivator who cannot bear this, who must always be fighting something, chasing something, proving something to someone. You have met them. They do not tend to live long.

You walk. You breathe. The road leads on to {to}.]]
P.S["Middle Ground"] = [[You did neither great good nor great harm back there. You made the choice a reasonable person makes, the one that costs a little and saves a little, and you walked on.

The world seems to have taken note of exactly that: no more and no less. The wind is fair but not kind. The meal at the next inn is average, the bed is average, the innkeeper is average and charges you an average price. A farmer nods to you on the road, not warmly, not coldly. It is as if the sky has weighed you on a pair of scales and found that they balance, and has decided, accordingly, to leave you alone.

There are worse things to be than balanced. You turn that over as you walk, and cannot quite decide whether you believe it.

{to} is ahead.]]
P.S["A Day Like Others"] = [[A day of walking. A rest at noon in the shade of a wall. More walking. In the evening, a hollow out of the wind, a small fire, a little rice.

You sit with your back to a tree as the dark comes up and do the oldest exercise there is: you count your breaths. In, and that is one. Out. In, and that is two. Your Qi follows the count like a dog following its master, round and round the small circuit and back.

You get to a thousand before you lose track. That is better than last time. You notice it without pride, the way you would notice that the river has risen.

The stars come out. An owl starts up somewhere. Tomorrow, {to}.]]
P.S["Unremarkable"] = [[No one will tell stories about this part of your life.

Nothing in it would make a song. You walk; you eat; you sleep in a barn and help the farmer mend a gate in the morning in exchange for breakfast. You cultivate a little. You think a little. You watch a heron fish in a ditch for most of an hour, for no reason except that it is a good heron and does it well.

When you were younger you would have hated this. You wanted every day to matter. Now you find you don't mind. Most of a life happens in days like this, and the great days only mean anything because of all the ordinary ones packed in around them, like straw around a precious thing in a crate.

On to {to}.]]
P.S["The Taste of It"] = [[It sits on your tongue for days afterwards, whatever you did. You eat, and it is there under the food. You drink, and the water tastes of it.

Iron, first. Like a split lip. Then ash, the grey taste of a fire that has gone out. You rinse your mouth in every stream you pass and it does not go.

And under the iron and the ash, worst of all, something else. Something warm. You do not want to name it and you name it anyway, alone on the road with nobody to hear: satisfaction. Some part of you liked it. Some part of you would like it again.

You walk faster, as if you could leave that part behind. The road runs on to {to}, and it comes with you.]]
P.S["Doors Close"] = [[People are polite. That is the thing you will remember. Nobody shouts, nobody spits, nobody calls you anything to your face. They are very, very polite.

And every door you knock on has just been locked for the night. Every inn is full, so sorry, a wedding party. Every farmer would love to help, truly, but his wife is ill and it would not be right. A shopkeeper serves you with a fixed smile and counts your coins twice and does not touch your hand. Children are called inside as you come up the lane, quite casually, as if it were nearly dinnertime anyway.

You sleep in barns, when the barns are unlocked. You sleep under hedges, when they are not. The nights are getting colder.

{to} is ahead, and they will have heard of you there too.]]
P.S["Your Shadow Is Longer"] = [[Your shadow falls a little long. You notice it first at noon, when shadows should be small, pooled close around a person's feet. Yours stretches out a hand's width further than it should.

You tell yourself it is the hills. The angle of the land. The light in this country, which is thin and strange.

By evening it is longer still. When you sit by the fire, it does not quite move when you move. It is a breath late, like an echo. Once, as you reach for the kettle, you could swear it reaches first.

You do not mention it to anyone. There is no one to mention it to. You sleep with your back to the fire, so that you will not have to look at it, and in the morning you walk on toward {to} with the sun behind you and your shadow going on ahead, as if it knows the way.]]
P.S["Power, and Its Price"] = [[Your Qi is sharper now. There is no denying it. It moves through you fast and bright and hungry, like a blade that has been honed on something it should not have been, and when you reach for it, it is there before you have finished reaching.

Your sleep is worse. You lie awake and the Qi turns and turns in you and will not settle. When you do sleep, you dream of the moment again, and in the dream you do it slower, and you watch.

It is a trade every cultivator makes, sooner or later. The old masters write about it, in the careful roundabout way of old masters: the price of the swift road, the tax the Heavens take from those who hurry. You read those passages once and thought they were about someone else.

You made the trade early. {to} waits.]]

-- ════════════════════════════════════════════════════ detours (by title; the "road you left leads on to ..." line is added after)
P.DETOUR = {}
P.DETOUR["The Long Way Round"] = [[The direct road is wrong. You could not say exactly how: it is watched, or flooded, or there is something about it you can feel in your teeth, the way you can feel a storm a day off. You have learned to listen to that feeling. You take the long way.

It winds through country nobody bothers to name: a valley of terraced fields gone back to grass, a wood of white birches, a village with one well and a great many opinions about it. The road loops and doubles and argues with itself. Every turn of it seems to put a small decision in front of you, as if the long way round has its own little story to tell and means to tell all of it.]]
P.DETOUR["A Stranger at the Fire"] = [[Someone has made camp where you meant to rest: the one good hollow for a li in either direction, out of the wind, with water close by. Their fire is already going, and you can smell beans cooking.

They are travel-worn and armed, a long knife at the belt and a short spear laid within easy reach, and they are pretending very hard not to be watching you. You can see them working it out: your clothes, your walk, the way you carry your Qi. Whether you are trouble. Whether they could take you, if you were.

There is room at the fire for two. They shift over half a pace, without a word, which is either an invitation or a test.]]
P.DETOUR["Rumours in a Tea House"] = [[The tea house sits where three roads meet, and so it hears everything. The tea is bad. The gossip is worse, which is to say it is excellent, and you take a seat by the window and let it come to you.

Everyone here knows something about where you are going. A carter knows that the roads are watched. A widow knows that a sect has been asking questions. A boy who brings the hot water knows, with total confidence, that the place is haunted, and has known it since he was six.

Most of it is wrong, of course. Rumour always is, the way a reflection in a pond is always wrong: the right shape, the wrong colours, the whole thing upside down. But not all of it. Somewhere in the noise there is a true thing, and you have only to find it.]]
P.DETOUR["The Shortcut Nobody Takes"] = [[There is a path through the hills that cuts the journey in half. You can see where it goes, a thin pale line climbing between the rocks and dropping out of sight beyond the ridge. Half a day, it would save you. Perhaps more.

Nobody takes it. When you ask about it in the last village, the locals go quiet and one of them makes a small sign with two fingers against bad luck, and another changes the subject to the weather, loudly. A grandmother tells you that her cousin took that path, once, forty years ago. You wait for the rest. There is no rest.

That is either superstition or advice. In your experience it is usually both.]]
P.DETOUR["Someone Is Following"] = [[Three turns back you noticed the same straw hat. Two turns back, the same limp, left leg, favouring the knee. At the last bend you stopped to fix a sandal strap that did not need fixing, and the hat stopped too, and became very interested in a hedge.

Whoever it is, they are not good at this. They walk too close. They stop when you stop. They have the slightly frantic air of someone doing a job they were not trained for and badly need to keep.

That makes them one of two things: harmless, or bait. A fool sent ahead, or a fool sent ahead so that you will look at the fool and not at whoever is behind them. You keep walking, and listen to the limp, and think.]]
P.DETOUR["A Price Asked at the Bridge"] = [[The bridge is the only crossing for a day's walk in either direction: an old stone span over a river running high and brown with snowmelt. A family is waiting at the near end with a handcart: mother, father, three children, a grandmother in the cart wrapped in blankets.

The bridge is held. Four men, with clubs and one rusty sword between them, have built a little barricade of carts across the far end and decided that the bridge is theirs. Nobody gave it to them. They are not a sect, or a lord's men, or anything at all except four men who noticed that a bridge is a fine thing to stand on if you want people to pay you.

They want something. They always want something. The family has already paid once, you gather, and been told it was not enough.]]
P.DETOUR["An Old Debt Called In"] = [[You know the face before you know the name. It is waiting for you where the road narrows between two rocks, where you would have to pass: someone from earlier in your road, older now, thinner, sitting on a stone as if they have been sitting there for some time.

They helped you once. Or you helped them. Memory blurs it, the way it blurs most things on a long road; there was a winter, a debt, a favour, a promise made in the kind of trouble where people make promises easily.

They have not forgotten. You can see it on their face as they stand up: they think something is owed. And by the look of it, they need it badly, and they have come a long way to ask.]]
P.DETOUR["A Quiet Hour"] = [[No one needs anything from you. Nothing is chasing you. Nobody is waiting round the next bend with a request, a threat, a sword or a sad story.

It is so unusual that you almost do not recognise it. You stop in the road and stand there, listening, waiting for the catch.

There is no catch. There is a stream, and a flat stone beside it, warm from the sun. There are reeds, and a frog somewhere, and the far sound of a village going about its day. There is an hour, an ordinary hour, with nothing in it but itself, and it is yours if you want it.]]
P.DETOUR["The Abandoned Shrine"] = [[Moss on the steps. Ivy over the roof. A cracked bowl on the altar, and behind it a god whose face has worn off the stone, whose name has worn off the plaque, whose story has worn out of the world entirely, until there is nothing left but the shape of something people once loved enough to carve.

It should be dead, this place. It feels dead, mostly: cold and green and very still.

But someone still leaves incense here. There is a stub of it in the sand tray before the altar, burned almost to the end, and when you put your hand over the ash it is still faintly warm. Fresh. Today. Whoever it was is gone, and did not leave footprints, and you cannot think what they were praying for, here, to a god with no face.]]
P.DETOUR["Weather Turns"] = [[The sky goes the colour of a bruise, purple and yellow at the edges, and the wind drops to nothing, and every bird for a li stops singing at once. Then the rain comes: sideways, in sheets, so hard it hurts.

Nobody travels in this. Nobody sane. You will have to, unless you want to wait it out with whoever else is sheltering under the same eaves: a long low overhang at the edge of a village, where a dozen people are already pressed against the wall, wet and miserable and eyeing each other. A pedlar. A monk. A grandmother with a bundle twice her size. Two hard-looking young men who are not talking to anyone.

The rain hammers on the roof. Water runs off the eaves in a solid curtain. Nobody is going anywhere for a while.]]
P.DETOUR["A Merchant's Offer"] = [[A merchant falls into step beside you: too many rings, too few guards, a cart full of something heavy under oiled cloth. He talks pleasantly about the weather and the roads and the price of silk, and you can feel him weighing you the whole time, the way merchants weigh everything.

He has a proposition. Honest work, he says, for someone of your obvious quality: walk with the cart as far as the next town. Keep the road clear. Good silver for it.

It is the kind of proposition that has a second one folded inside it, like a letter inside a letter. You can hear it in the pauses. Something about what is under the cloth, and who might come looking, and what he would pay extra for you not to mention.]]
P.DETOUR["The Wrong Turn"] = [[You were sure of the road. You remember thinking how sure you were. The road, it turns out, was sure of something else entirely.

Somewhere in the last hour, without your noticing, it has carried you somewhere you did not mean to go: a valley you do not recognise, a stream running the wrong way, a hamlet of six houses that is not on any map you have ever seen, with smoke going up straight from every chimney.

In your experience this is where the interesting things happen. Not at the end of the road you planned, but at the end of the road you didn't. You stand at the edge of the hamlet and a door opens, and someone looks out at you with an expression you cannot read.]]

-- ════════════════════════════════════════════════════ "After" chapters (one per arc; XianExpand adds the closing line)
P.FALL = {
[[It is over, or over enough. You stand where it ended and wait for something more to happen, and nothing does. The wind comes back. A bird starts up somewhere, as if it had been holding its breath.

The road is where you left it, patient as roads are. You go and stand at the edge of it for a while and let what just happened settle into whatever part of you keeps such things. It is a crowded part, these days. It makes room.]],
[[Afterwards there is always the same quiet. You have come to know it: the quiet of a room after an argument, of a field after a battle, of your own head after a choice that cannot be unmade.

Your hands are steady. You look at them for a while. You are not sure they should be. Somewhere behind you, the thing you chose goes on happening without you: people living with it, or dying of it, or just getting on with their day, while you walk away from it as if walking could make it smaller.]],
[[Nobody will write this down. No clerk was there, no poet, no elder with a brush. The sects will not hear of it, or if they do, they will hear it wrong.

That is almost the worst part, and almost the best. You are the only record now. Everything that happened lives in you and nowhere else, and when you are gone it will be gone too, unless you decide otherwise. You walk on, carrying it, and you have not yet decided what kind of record you want to be.]],
[[You find you are hungry. It feels like an insult: after all that, after everything, your stomach growls like a dog at a door, wanting its dinner.

You eat anyway. Cold rice from your pack, a strip of dried meat, water from a ditch. You eat all of it, slowly, sitting on a stone, and you feel your body thank you, ungraciously and without the slightest interest in what you have done. The old masters say that cultivators who forget to eat after the hard choices do not stay cultivators for long. You are beginning to understand what they meant.]],
[[The Qi in you has shifted. You feel it when you sit down to breathe that night: the same water, running through the same channels, but the banks are new. It goes round a corner it never went round before. It pools where it used to rush.

It is the way a river shifts after a flood. Nobody can say exactly when it happened. Nobody can put it back. You sit in the dark with your eyes closed, feeling out the new shape of yourself, and you know you will be learning it for a long time.]],
[[Xian does not speak. Xian rarely speaks, these days, out here in the world. But for a moment, as you walk away, at the very edge of hearing, you think you feel it notice.

Not approve. Not judge. Notice, the way the sky notices a bird: completely, and without comment. Then it is gone again, and there is just you on the road, and the long light of the afternoon, and the thing you did walking beside you like a companion who has not yet decided whether to stay.]],
[[Your legs give out a li down the road. Not from any wound: from the end of something. You sit down hard on the verge and stay there, breathing, while a beetle walks over your boot and on about its business.

It is strange how the body keeps its own accounts. Your mind had moved on already, filed it all away, made its plans. Your body had not. Your body was still back there, in the middle of it, and only now has it caught up with you and sat down beside you and said, quietly, enough.]],
[[That night you dream about it, which you expected, and in the dream it goes differently, which you did not. In the dream you choose the other way. In the dream everyone is alive, or everyone is dead, or nothing ever happened at all, and you wake with the dream's version of the world still warm in your hands.

Then it goes cold, and the real version comes back, and you lie under the stars and wait for morning and think about the difference between them, which is you.]],
}

for _, t in ipairs({
[[You go on walking for some time before it occurs to you that you've left your hat. It was a good hat. You stand in the road and think about going back for it.

You find that you can't. It isn't far. It's only that if you went back you'd have to see how ordinary it looks by now: somebody sweeping, somebody's washing out. You go on, bareheaded, and the sun's quite warm.]],
[[A woman gives you a lift on her cart. She doesn't ask. She's got eleven cabbages, and a dog who sits between you like a chaperone.

After about a mile she says, "Was it bad?" and you say that you don't know yet. She nods, as if that was an answer that she'd had before. At the fork she gives you a cabbage.]],
[[You wash your hands in a stream. They weren't dirty. You wash them again, a bit further on.

There's a boy fishing there, who watches you do it. "It doesn't come off if you scrub," he tells you. He means fish. He shows you how to do it with sand.]],
[[You try telling it to yourself in order. First this happened, and so then that did. By the third time through you've got it so smooth that you hardly recognise it. There's a you in it who always knew what to do.

You unpick it again. You put back the part where you stood there with your mouth open. It isn't as good a story, but you'd know it anywhere.]],
[[You sleep for fourteen hours, in a barn, in your boots. When you wake up there's a blanket on you that you don't own, and an egg beside your head, still warm.

Nobody comes to be thanked. You leave a coin in the nest. The hen looks at it, and then at you.]],
[[It rains, and you don't notice until you're wet through. When you do, you laugh, and it comes out wrong, and you have to sit down on a wall until it has finished.

Then you get up and wring out your sleeves. That was that, then. You'd been wondering when it would arrive.]],
}) do table.insert(P.FALL, t) end
P.FALLEND = { "It stays with you. What you do with it is the last thing it asks of you.", "So there it is. You can put it down, or you can put it to use. It'll be there either way.", "You think that you had better decide what it was, before it decides for you.", "It hasn't finished with you. There's one small thing left to do about it.", "You could leave it at that. People do.", "It wants to be put somewhere. You look about for a place." }
-- part 61: no two endings feel the same from the inside: each one takes an afterwards that you haven't had yet
function P.fall(G, st)
	G.flags.fallN = type(G.flags.fallN) == "table" and G.flags.fallN or {}
	local f = G.flags.fallN; local mine, used, n = f[st.id], {}, 0
	if not mine then
		for _, v in pairs(f) do used[v] = true; n += 1 end
		for i = 0, #P.FALL - 1 do local x = (st.fall + i) % #P.FALL + 1; if not used[x] then mine = x; break end end
		mine = mine or st.fall % #P.FALL + 1; f[st.id] = mine
	end
	return P.FALL[mine] .. (P.FALLEND[mine] and ("\n\n" .. P.FALLEND[mine]) or "")
end

-- ════════════════════════════════════════════════════ P.wrap: the novel layer for short story beats
local LEAD = {
	first = {
		"You come to it the way you come to most things on this road: not meaning to, a little tired, with dust on your boots and your mind on something else.",
		"Later you will think of this as the moment it began. At the time it is just another place, another afternoon, the light going long across the ground.",
		"The road brings you here and then seems to step back, the way a servant steps back from a door, to see what you will do.",
		"There is a particular feeling, just before a story starts. A tightness in the air. You have learned to notice it, and you notice it now.",
		"You smell it before you see it: smoke and wet earth, and under them something else, something that does not belong.",
		"Nobody warns you. Nobody ever does. One step you are only travelling, and the next you are part of something.",
		"It begins small, the way the big ones always do: a look, a word, a door left open that should have been shut.",
		"You pause at the edge of it, one foot still on the road. You could turn back. You know already that you will not.",
		"The place has the feel of somewhere that has been waiting a long time for someone, and has given up hoping it would be you.",
		"Your Qi stirs before you do, a small cold ripple under the breastbone. It has learned to recognise the start of things.",
		"The light here is wrong in some way you cannot name, too gold or too thin, the light of a painting rather than a day.",
		"You have the odd feeling of having been expected. Nobody says so. Everybody's eyes say so.",
	},
	mid = {
		"You have been at this longer than you thought. Your body knows. It is tired in the way of long things.",
		"You stop for a moment and take stock: your breath, your Qi, the weight of your feet on the ground. All of it is still yours. Good.",
		"It is the middle of things now, and the middle is always the hardest part to hold. The beginning carries you. The end pulls you. The middle you have to walk.",
		"You go over it once more in your head, from the start. It comes out the same.",
		"Somewhere in the back of your mind, a small cold voice is keeping count of what this is costing. You let it count.",
		"The light has changed since you came. Shadows have moved. You have moved too, in ways you will only notice later.",
		"You drink some water. It helps more than it should, and you feel a little foolish, and a little better.",
		"Your breath is loud in your own ears. You slow it, the old way, four counts in and six out, until the world stops ringing.",
		"Every choice so far has narrowed the road a little. You can feel the walls of it now, close on either side.",
		"For a moment nobody moves. It is the kind of moment you will remember long after you have forgotten what came before it.",
		"You catch sight of your own hands, and they seem to belong to someone more certain than you feel.",
		"You could still walk away. You think about it honestly, for about as long as it takes to breathe out.",
	},
	last = {
		"And then it is here: the end of it, or the thing that will become the end once you have chosen. You can feel the weight of it settle on your shoulders.",
		"Everything has been leading to this. You know it, and the world seems to know it too; it has gone very quiet, the way a room goes quiet before someone speaks.",
		"There is no more road ahead in this story, only this moment, and what you make of it.",
		"You have been here before, in a way: every story you have walked has had a moment like this one. It does not make this one any easier.",
		"Whatever you do now, you will carry it. You know that the way you know your own name.",
		"The air is very still. Even the insects have stopped. The world is holding its breath, and so, you realise, are you.",
		"You think of the road that brought you here, all of it, every turn, and how none of it could have ended anywhere else.",
		"It comes down, as it always does, to one person and one choice. This time the person is you.",
		"You feel the threads of it in your hands, all of them at once, pulling in different directions.",
	},
}
local BODY = {          -- by major realm band: how your body feels and looks
	mortal = { "Your body is still a mortal body: it aches, it tires, it wants its dinner. Cultivation has only begun to change it, a thread of Qi through a coarse cloth.",
	  "Your hands are rough from the road. Your sleeves are frayed. Nobody would look at you twice, and some days that is the best protection you have." },
	{ "Your body has only just woken up. It still aches and wants its dinner, but it hears things now, and heals in a night what used to take a week.",
	  "You catch yourself tasting the air before you walk into a room. You never used to do that. You are not sure when you started." },
	{ "Your Qi sits low in your belly like a small warm coal. You breathe and feel it stir. A year ago you would not have believed in it; now you could not imagine its absence.",
	  "You have grown leaner since you began cultivating, and quieter on your feet. People notice you now, sometimes, without knowing why." },
	{ "Your meridians hum faintly under your skin, like wires in a wind. You can hear a heartbeat across a room if you listen, and you have learned, mostly, not to listen.",
	  "Your eyes have changed. You see it in other people's faces when they meet your gaze: a flinch, quickly hidden. Something looks out of you now that was not there before." },
	{ "Your body is less flesh than it was and more intention. Cold does not touch you. Hunger asks politely. You could walk for a week, and some weeks you do.",
	  "Your robes hang on you differently now; the air around you moves when you move, as if it knows you. Mortals step aside before they know they are stepping." },
	{ "You no longer quite feel your body as a body. It is a house you live in and keep in good repair, and through its windows you watch the world go small.",
	  "When you breathe, the Qi of the land breathes with you, a little, for a li around. Birds go quiet. Old trees lean. You try not to notice how much it pleases you." },
	{ "You left mortality behind so long ago that you have to remember to blink. You do it for other people's sake.",
	  "You keep your weight off the floorboards out of courtesy. If you forgot, for a moment, there would be no floor." },
	{ "There is weather inside you, and it is kinder than the weather outside. You still wear a body. It is a good coat, and you are fond of it.",
	  "Somewhere in you a small sun is going down over a small sea. You feel the evening come on, and speak a little more softly." },
	-- on some roads a body is another thing altogether
	beast = { "Your ears turn before your head does. Something under your skin is always half awake, and it is a better judge of people than you are.",
	  "You smell the rain an hour before it comes, and the lie a moment before it is told. The beast in you takes no pride in it. That is just what noses are for." },
	demon = { "The hunger is quiet today. It sits behind your ribs with its hands folded, like a guest who knows that dinner is coming.",
	  "Your shadow is a little late in following you. You have stopped looking back to check." },
}
local MIND = {          -- by personality: what goes on in your head
	stoic = { "You let it come. That is the trick, if there is one: let the world move, and stay where you are.", "Inside you, nothing much stirs. You have trained it not to. You watch your own calm the way you would watch a still pond, and wonder, briefly, what lives at the bottom." },
	zealot = { "You know what is right. You have always known. The hard part is not the knowing; it is the world, which keeps refusing to be told.", "Your belief burns steady in your chest like a lamp in a temple. Doubt circles it, a moth. You do not let it near." },
	schemer = { "You are already three moves ahead, turning the pieces over: who wants what, who is lying, who can be used. It is a game. Everything is a game.", "You smile. Smiling costs nothing and buys a great deal. Behind the smile you are counting." },
	deranged = { "Somewhere a part of you is laughing, and you are not sure at what. The rules everyone else is following look so thin from here. You could put your finger through them.", "The world tilts, a little, the way it does. Colours are too bright. Somebody's voice has a crack in it you could climb into. You grin and do not explain." },
	gentle = { "You notice who is frightened before you notice who is strong. You always have. It slows you down, and you have stopped apologising for it.", "Something in you aches for everyone here, even the ones who do not deserve it. Especially them, perhaps." },
	coward = { "Your heart is going like a rabbit's. Every part of you wants to be somewhere else, and you are honest enough to admit it, which is more than most people manage.", "You measure the distance to the nearest way out without meaning to. Old habit. It has kept you alive." },
	glutton = { "There is more here. More power, more Qi, more of whatever this is. You can feel it like warmth from an oven, and you want it, simply and completely.", "Enough is a word for other people. You look at what is in front of you and think only: what can I take from this?" },
	hound = { "You think of your people, the ones you have chosen, and whether this helps them or hurts them. Everything else is weather.", "Loyalty sits in you like a stone in a river, steady, unmoving. You would walk into fire for the right person. You hope this is not that." },
	wanderer = { "Part of you is already looking past this, to the next road, the next horizon. It always is. You make yourself stay, for now.", "You feel the old restlessness in your feet. Every place is a place to leave, eventually. But not yet." },
	vengeful = { "You remember. That is what you are, at bottom: someone who remembers. Every wrong, every face. You add this to the ledger and turn the page.", "Somewhere behind your calm, a slow fire burns. It has burned for a long time. It will burn as long as it has to." },
	joker = { "It is ridiculous, all of it, and you would laugh if laughing would not get you killed. Possibly it will anyway. You bite your cheek and keep a straight face.", "Your mouth wants to make a joke. Your mouth always wants to make a joke. You let it, quietly, inside your head, and feel better." },
	martyr = { "If someone has to bleed for this, you would rather it were you. You do not think that is brave. It just seems tidier.", "You look for the cost, and who will pay it, and you step a little forward so that it will be you." },
	miser = { "You are already working out what this costs. Not just the stones: the time, the risk, the favours. Everything has a price. Most people simply forget to ask.", "You keep your hand near your purse, out of habit, and your thoughts nearer still." },
	romantic = { "You will remember this. You can feel the memory forming even as it happens: the light, the faces, the smell of the air. Whatever else it is, it is beautiful.", "Your heart goes out to it, all of it, the way it always does, foolishly, completely." },
	scholar = { "You find yourself wondering how it works: the Qi, the people, the shape of the whole thing. Understanding is a kind of safety. Not much of one, but a kind.", "Part of your mind is taking notes. It always is. You catch yourself memorising the way the light falls, in case it turns out to matter." },
	paranoid = { "You read every face for the knife behind it. Here, as everywhere, you find a few. You are often right. That is the trouble with being right.", "Something is wrong. Something is always wrong. You keep your back to the wall and your Qi close." },
	proud = { "You will not bow to this. Not to the place, not to the people, not to whatever is pulling the strings. Your back stays straight.", "There is a voice in you that says you are better than this, and the terrible thing is that it is usually right." },
	hollow = { "You feel very little. You notice that you feel very little, which is something. You do what needs doing and watch yourself do it, from a long way off.", "There is a quiet place inside you where things used to be. You go there sometimes. It is restful, the way a tomb is restful." },
	feral = { "Your body knows before your mind does: where to stand, when to move, who is dangerous. You let it lead. Thinking is slow.", "Hunger. Fear. Fury. You know them all, like old dogs. Right now they are sitting very still, watching, waiting for your word." },
	saint = { "There is a right way through this. There always is, even when it is narrow and steep and nobody else can see it. You look for it.", "You try to see them all as the Heavens would: not good, not bad, just people, doing what people do. It is harder than it sounds." },
}
local ALIGN = {          -- by karma: how the world sits on you
	dark = { "The darkness in you is comfortable now. That frightens you, on the rare occasions you let it.", "People feel it on you, the weight of what you have done. They do not say so. They do not need to." },
	wayward = { "You have done things you would rather not look at. They sit at the edge of your thoughts like crows on a fence.", "You are not a bad person. You tell yourself that, sometimes, the way you would tell a child a story." },
	neutral = { "You have taken no side yet, not really. The world is waiting to see which way you lean, and so, if you are honest, are you." },
	good = { "Your conscience is clear, or clear enough. It makes the Qi run sweeter. It makes you, some days, a little too sure of yourself.", "People trust you on sight now. You have earned it, and you try very hard not to spend it." },
	bright = { "There is a light in you that others can see. Children follow you. Old women bless you as you pass. It is a heavy thing to carry, being someone's hope." },
}
-- part 54: what the story says about your body has to be true of you: mortal only while you are one, and after that by realm and by path
local function band(G, h)
	local r = require(script.Parent:WaitForChild("XianCore")).storyRealm(G)
	if r > 0 and BODY[G.path] and (h or 0) % 8 == 0 then return G.path end
	return r <= 0 and "mortal" or r <= 1 and 1 or r <= 3 and 2 or r <= 5 and 3 or r <= 8 and 4 or r <= 12 and 5 or r <= 19 and 6 or 7
end
-- sentences written for a nobody, for the day you aren't one: { from realm, what it says, what it says to you }
local TRUTH = {
	{ 3, "Then, one by one, they decide you are nobody.", "Then, one by one, they decide you are not here for them." },
	{ 7, "Then, one by one, they decide you are not here for them.", "They don't start again until you are a long way off." },
	{ 1, "Your body is still a mortal body", "Your body has not been a mortal body for some time now" },
	{ 4, "Nobody would look at you twice", "People look at you twice now, and then at the ground" },
}
-- the late acts were written with "the arc" and "the saga" in them. Nobody living a life calls it that
local PLAIN = { { "final philosophical reckoning of the arc", "last reckoning" }, { "simply end with the arc", "simply end with the journey" }, { "final act of the arc", "last stretch of the journey" }, { "whole long arc", "whole long journey" }, { "long arc come", "long journey come" }, { "whole arc", "whole journey" }, { "the arc's", "the journey's" }, { "of the arc", "of the journey" }, { "the arc come", "the journey come" }, { "the arc finished", "the journey finished" }, { "this saga", "this story" }, { "the saga", "the story" }, { "The saga", "The story" }, { "entire saga", "entire story" } }
function P.plain(STEPS)
	local function fix(o, k) local t = o[k]; if type(t) ~= "string" or not (t:find("arc", 1, true) or t:find("saga", 1, true)) then return end; for _, x in ipairs(PLAIN) do t = t:gsub(x[1], x[2]) end; if t ~= o[k] then o[k] = t end end
	for _, s in pairs(STEPS) do if s.act then
		fix(s, "logText"); fix(s, "desc"); fix(s, "branchDesc")
		for _, c in ipairs(s.choices or {}) do fix(c, "title"); fix(c, "desc"); fix(c, "recap") end
	end end
end
function P.truth(G, t)
	if type(t) ~= "string" then return t end
	t = t:gsub("%*(%a[^%*\n]-)%*", "%1")          -- part 55: *stress* was shown with its stars
	-- the story screen takes "Words:" at the start of a paragraph for somebody speaking. Unless what follows is speech, a hard space after the colon tells it otherwise
	t = ("\n" .. t):gsub("(\n%u[%w' %-]-:)%s+([^%s'\"\226])", "%1\u{A0}%2"):sub(2)
	local r = require(script.Parent:WaitForChild("XianCore")).storyRealm(G)
	for _, x in ipairs(TRUTH) do
		if r >= x[1] then local i, j = t:find(x[2], 1, true); if i then t = t:sub(1, i - 1) .. x[3] .. t:sub(j + 1) end end
	end
	return t
end
local function alignKey(G)
	local k = G.karma or 0
	return k <= -30 and "dark" or k < 0 and "wayward" or k == 0 and "neutral" or k < 60 and "good" or "bright"
end
local function role(id)
	local tail = id:match("_([%a%d]+)$") or ""
	if tail == "open" or tail == "fork" or tail == "1" or tail == "wake" or tail == "rise" or tail == "start" or tail == "a" and not id:find("_end") then return "first" end
	if tail:match("^end") or tail == "reckon" or tail == "resolution" or tail == "still" or tail == "both" or tail == "uni" or tail == "pow" then return "last" end
	return "mid"
end
local function recent(G, line)          -- no line repeats inside the last 8 chapters you read
	G.flags = G.flags or {}
	local r = G.flags.proseRecent; if type(r) ~= "string" then r = "" end
	local key = tostring(hash(line) % 99991)
	if r:find("|" .. key .. "|", 1, true) then return true end
	local parts = {}; for k in r:gmatch("[^|]+") do table.insert(parts, k) end
	table.insert(parts, key); while #parts > 110 do table.remove(parts, 1) end          -- part 51: 8 came round far too soon; when a set runs out the chapter simply goes without
	G.flags.proseRecent = "|" .. table.concat(parts, "|") .. "|"
	return false
end
local function paws(id, l) return (id:find("^bt_") or id:find("^og_bt_")) and (l:find("[Hh]ands?%f[%W]") or l:find("[Ss]leeve") or l:find("[Rr]obe") or l:find("[Ff]inger") or l:find("[Ss]tones")) end          -- part 52: a wolf has none of these
local function take(G, t, seed, salt)
	for i = 0, #t - 1 do
		local l = t[(hash(seed .. salt) + i) % #t + 1]
		if not recent(G, l) and not paws(seed, l) then return l end
	end
	return nil
end
local memo = {}          -- the same chapter reads the same every time it is drawn this session
function P.wrap(G, step, body)
	if type(body) ~= "string" or #body >= 650 or not step or not step.arcTitle or step.people or step.braid or step.detour or step.badEnding or step.novel then return body end
	local id = tostring(step.id or "")
	if type(G.flags) == "table" and type(G.flags.proseRecent) ~= "string" then memo = {} end          -- part 66: a new life starts with nothing already said
	local mk = id .. "|" .. #body .. "|" .. tostring(require(script.Parent:WaitForChild("XianCore")).storyRealm(G)) .. tostring(G.path)          -- part 54: a new realm, a new line
	if memo[mk] then return memo[mk] end
	local h = hash(id)
	local before, after = {}, {}
	local lead = take(G, LEAD[role(id)], id, "lead"); if lead then table.insert(before, lead) end
	if h % 4 == 0 then local b = take(G, BODY[band(G, h)], id, "body"); if b then before[#before] = (before[#before] and (before[#before] .. " ") or "") .. b end end
	local okM, M = pcall(function() return require(game:GetService("ReplicatedStorage"):WaitForChild("XianMind")) end)
	local ty = okM and M and M.type and M.type(G)
	if ty and MIND[ty] and h % 3 ~= 1 then local m = take(G, MIND[ty], id, "mind"); if m then table.insert(after, m) end end
	if h % 3 == 0 then local a = take(G, ALIGN[alignKey(G)], id, "align"); if a then after[#after] = (after[#after] and (after[#after] .. " ") or "") .. a end end
	local out = {}
	for _, x in ipairs(before) do table.insert(out, x) end
	table.insert(out, body)
	for _, x in ipairs(after) do table.insert(out, x) end
	memo[mk] = table.concat(out, "\n\n")
	return memo[mk]
end
P.LEAD, P.BODY, P.MIND, P.ALIGN = LEAD, BODY, MIND, ALIGN
return P
