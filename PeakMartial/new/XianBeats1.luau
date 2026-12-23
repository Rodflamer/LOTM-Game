-- XianBeats1 (v28 part 15): story beats rewritten at novel length. Chapter id -> text. Applied by XianStoryX.install.
local B = {}
local function named(t, n) return (t:gsub("{n}", n)) end
local YES = [[The brush moves, though no hand holds it. You feel it more than see it: a pressure at the back of the skull, as if someone very old has leaned close to read over your shoulder, and then the faint dry scratch of ink on something that is not paper.

"{n}." The word settles on you like a cloak settles on shoulders it was cut for. Nothing in the hall changes. The light is the same light. But somewhere, in a ledger that has no covers and no end, your line now has a title beside it, and it will not wash out.

It is written where such things are written. In another life, someone will flinch or smile at it and not know why.]]
local NO = [[You shake your head. It is a small movement to make in a place this large, and for a moment you are not sure it has been seen.

Then the pressure behind your eyes eases. The brush lifts away, unwet, and goes back to wherever such brushes wait. There is no anger in it, no disappointment that you can feel; only patience, of the kind mountains have.

The brush waits. It has waited before. You walk out the way you came, carrying no name but your own, and the hall lets you go as if it already knows you will be back.]]

-- Something in the House
B.ax_house_noise = [[The first night, you tell yourself it is the house settling. Old stone does that: it gives the day's heat back in small complaints, a tick in the beams, a sigh in the chimney. By the third night you have stopped believing it.

The stairs creak in order, one step after another, slow and heavy and careful, as if someone were climbing them with a tray. They creak while you lie in bed. They creak while you stand at the bottom of them with a lamp, watching nothing climb.

Your manor is old stone, and the stone had a family before you bought it. Once you start looking you find them everywhere: a child's height notched in the kitchen doorframe, a name scratched under the window seat, a worn hollow in the hearthstone where someone knelt every morning to light the fire. They are not angry. Nothing in the house feels angry. It feels like a household waiting politely for the new owner to sit down, so that someone can ask the obvious question.

In the hall, the tall clock has stopped at a quarter past three. They would simply like to know who is going to wind it.]]
B.ax_house_clock = [[You wind the clock. The key is stiff and the spring groans, and then the pendulum catches and the whole house seems to let out a breath it has been holding for years.

After that, the house keeps you. Doors open a moment before your hand reaches them. Tea is warm when you come down in the morning, though you never hear the kettle. Your boots are by the fire, dry, when you come in from rain. When you sit down to cultivate in the meditation chamber and your breath falters and the count slips away from you, the count is kept for you, softly, by something patient on the stairs: one, and two, and three, in a voice like an old floorboard.

The clock keeps very good time. You find yourself setting your days by it. You find yourself, sometimes, saying goodnight to the landing.]]
B.ax_house_guard = [[You ask them, a little awkwardly, standing in the empty hall, to look after the place while you are out. The house says nothing. That night every door in it closes at once, softly, like a household going to bed.

The first thief comes a month later. You only know because you find him in the morning, sitting on the front step in the grey light, white to the lips, holding his own crowbar in his lap like something that has bitten him. He will not say what he saw. He leaves the province that week.

Nobody robs you twice. Nobody visits twice either. A friend who stayed one night leaves before breakfast and does not write. The grocer's boy leaves the rice at the gate now. The house is very safe, and very quiet, and on the stairs the slow careful footsteps go round and round all night, checking the locks.]]
B.ax_house_clean = [[The exorcist is cheap, efficient and bored, which you have since learned is how the good ones are. He walks the house with a bell and a bowl of ash, says the words, seals the doors with yellow paper, and leaves before the tea is cold.

The stairs stop creaking that night. The clock in the hall stays stopped at a quarter past three. The notch in the kitchen doorframe is still there, but it is only a mark in wood now, and you find you can no longer remember what you thought it meant.

It is easier to sleep. You sleep deeply, dreamlessly, the way stones sleep. It is, you find, not easier to wake. Some mornings you lie in the grey light for a long time, listening to a house with nobody in it, and wondering why that should feel so much like having done something wrong.]]

-- The Old Alpha
B.bx_alpha_scent = [[Something walked this valley before you were born and never learned to fear.

You find its mark on a standing stone at the valley's throat: four long scores at shoulder height, deep in the granite, the edges still bright. Recent. Patient. Below them, the grass is flattened in a wide ring where something heavy lies down to watch the herd come to water. The smell of it hangs in the cold air: old fur, old blood, and under them something like iron, the smell of a creature that has fed on Qi for a very long time.

The herd you have been running with will not cross the line of that stone. They stop at it, every one, and mill and snort and turn back, no matter how you drive them. You laugh at them the first time.

Then you go to step over it yourself, and your body will not. Your hackles are up. Your teeth are bared. Neither, you notice, will you.]]
B.bx_alpha_fight = [[It comes down from the ridge at dusk, without hurry, the way a landlord comes to collect rent.

It is grey at the muzzle and missing an eye, and the empty socket has healed over in a pucker of old white scar. It is smaller than you expected. It is also the most dangerous thing you have ever fought. It does not waste a single movement. It does not roar. Twice it gets under your guard, and twice you feel its teeth close on the place where your life is, and twice, for reasons you do not understand, it lets go.

The third time you have its throat. Its pulse is under your jaws, slow and steady, and you could end it with one breath.

It stops. It looks at you with its one good eye, quite calm, and waits. It has done this before, you realise. Long ago, on some other ridge, it lay exactly like this with something else's teeth at its neck. From the other side.]]
B.bx_alpha_talk = [[You do not fight it. You lie down across the ford from it, the way it lies down across from you, and you wait.

Three nights it lies there, watching. It does not sleep, or if it does, it sleeps with its eye open. On the fourth night it gets up, stiff in the hind legs, crosses the water and lies down beside you, close enough that you can feel the heat of it and smell the cold earth in its coat.

It has no words. It has something better: a map. Through the long night it gives it to you the only way it can, in smells, in sounds, in the slow turning of its head toward one horizon and then another. Here is the water that does not freeze. Here is where winter comes in first. Here is where the men with nets come in spring. Here is the cave, high up and dry, where the young are safe.

It gives you all of it. By dawn you understand that it was not giving it to you. It was handing it on.]]
B.bx_alpha_starve = [[You do not fight it. You simply take everything else.

You drive the herd off its water and onto yours. You hunt its ground at night while it sleeps. You are younger and hungrier and you do not need to be fair, and so the herd breaks, and comes to you, and the old one does not chase.

It stands at its stone and watches you feed. Every evening you look up, and it is there. Its ribs move in and out, a little more visible each week. It does not come down. It does not beg. By the second week it is simply a shape on the ridge that the crows know, and the crows are patient.

The valley is yours. Every pool, every path, every hollow where the deer lie down. Nothing in it will meet your eye. You tell yourself that is what winning looks like.]]
B.bx_alpha_throne = [[The stone is warm when you climb up onto it. Warm from the sun, you tell yourself, though the sun has been down for an hour.

From up here you can see the whole valley at once: the water, the paths, the herd settling in the long grass like smoke. It is yours. Everything you can smell is yours. You lie down where the old one used to lie, in the hollow its body wore into the rock over a hundred years, and it fits you almost exactly.

You sleep, and dream of being very large, so large the valley is a bowl in your paws.

Far down the slope, in the dark, something small lifts its nose into the wind. It is young, and thin, and it has never been afraid of anything. It begins, very carefully, to learn your scent, and what it would take.]]
B.bx_alpha_pack = [[They come down in ones and twos, over the following weeks, out of the woods and the high rocks: yearlings with no mothers, a lame sow, a fox with a torn ear, a crane that has decided, for reasons known only to itself, that it is a wolf.

None of them kneel. That is not how it works with beasts, and you are glad of it. They simply arrive, and stay. They eat when you eat. They drink after you drink. When you lie down at night they lie down around you, a heap of fur and feather and breath, and when you wake the crane is standing on one leg at the edge of the heap, keeping watch over nothing in particular, very seriously.

When you breathe in at night, forty ribs move. You have never been responsible for anything this large, or this alive. It frightens you. It is the best thing that has ever happened to you.]]

-- The Moon That Hunts
B.bx_moon_rise = [[It has been closer every night. Not the moon. The thing that wears it.

You noticed it first as a fullness in your chest when the moon rose, a pulling, like the tug of a current against your legs. Now it is stronger. When the moon is up your blood leans toward it like water toward a drain, and your teeth ache, and your skin feels too small, and the dark under the trees smells of a hundred things you never used to be able to smell.

Each dawn you wake further from where you lay down. A li. Then three. This morning you woke in a stranger's barley with mud to the knee and something dark dried under your nails, and no memory at all of the night.

Tonight the moon will be full. You can feel it already, waiting just under the horizon, patient as a hand held out.]]
B.bx_moon_tide = [[You come back to yourself at dawn, slowly, piece by piece, the way the tide comes back to a beach.

First the cold. Then the smell, which is blood, though not yours. Then the sight of where you are: a farmyard you do not know, very quiet. Feathers everywhere, white and brown, stuck to the mud and the fence and you. A door that used to be a door, now hanging off one hinge in splinters. And in the middle of the yard a child's red shoe, small, lying on its side, with no child in it.

You stand there for a long time looking at the shoe. Your hands are shaking.

And then, thank every god that has ever ignored you, a sound from above. A child, up the old pear tree, about seven years old, with one bare foot, bark in her hair and her arms locked round the trunk. Not hurt. Very angry. She glares down at you as if you are a dog that has been in the chickens, which, you suppose, you are.]]
B.bx_moon_chain = [[You buy the chain from a smith who does not ask what it is for, and you sink the iron stake in the rock yourself, and on the first full moon you lock the collar round your own ankle and throw the key into the pool.

On the first night you scream. You do not remember much of it, only the screaming, and the stake singing as something with your strength and not your mind throws itself against it until morning.

On the fortieth night you count. You lie on the rock with the moon on you like a weight and you count your breaths, all night, out loud, and the count is the only thing that is still yours.

On the ninetieth night, near dawn, you look down and see that the collar has been loose for a month. The pin has worked out. You could have slipped it any time. You realise, slowly, that you have been holding the chain in your own hand.]]
B.bx_moon_hunt = [[You go looking for it, on the night the moon is fullest, up past the last farm and into the high pasture where the air is thin and silver.

It is waiting for you in the middle of the field. It has no body. That is the first thing you understand, and the worst. There is no beast here to fight, no fur, no teeth. There is only a longing, enormous and patient and very old, hanging in the moonlight like heat over a road. And the longing has a shape, and the shape, you realise, as you stand there with your blood pulling toward it, is you. You as you would be if no one owned you. You, unowned.

You can kill it. You can feel how: there is a knot at the centre of it, a place where it holds itself together, and your Qi knows exactly where. But the knot is tied to you. If you cut it, you would not be the only one to die.]]
B.bx_moon_home = [[You walk back into the village in daylight, with your hands open and your head bare, and stand in the square until they come out to look at you.

They let you speak. You tell them everything. The barley, the chickens, the door, the child in the pear tree. Nobody interrupts. When you have finished, the headwoman thanks you for your honesty, very formally, and says that you may not come inside the boundary stones again. Not ever. She says it gently.

They do not let you in. But every full moon after, when you come down out of the hills with the pull in your blood, you find meat on the boundary stone, good meat, still warm. And a bell rings in the square, twice, clear across the fields: we are inside; you are safe from us; we are safe from you.

You sit by the stone and eat and listen to the bell. It is the closest thing to a home you have had in years.]]

-- Men with Nets
B.bx_net_cage = [[The market smells of fear and lamp oil. You smell it before you see it, from three streets away, a sharp animal reek under the cooking smoke, and every hair on your neck goes up.

They are selling spirit beasts by weight. Forty cages, stacked three high under awnings: foxes with two tails, a heron that sheds light from its feathers, a tortoise with characters on its shell that nobody here can read. Merchants haggle over them with their hands in their sleeves. A boy throws water over the cages to keep the dust down. A scale stands at the end of the row, and a man in a leather apron is weighing a young deer with silver antlers, which has stopped struggling.

One of the cages holds something that was, until recently, almost a person. It has a person's eyes. It sees what you are, at once, the way you see it. It does not call out. It only moves its hand, once, low against the bars where the sellers cannot see: go.]]
B.bx_net_bought = [[You pay. The seller counts the silver twice and grins and tells you she is a bargain, a rare breed, very obedient once you break her. You do not answer.

She does not thank you. She walks beside you out of the market without a word, barefoot, with the marks of the cage still on her wrists, and at the edge of the trees she stops and changes. She does it badly, painfully, in stages, as if she has learned it from a description rather than from her own body, and when it is done she looks back at you from the shadow of the pines with one brown eye and one gold.

"There is a place," she says. Her voice is hoarse from not being used. "For our kind. Those of us who are two things. Up past the snow line." She hesitates. "You will not like the price."]]
B.bx_net_refuge = [[The refuge is a valley inside a mountain, reached by a path that is not there unless someone who belongs takes you. Mist on the water. Long houses with moss on the roofs. Children who are sometimes foxes, chasing each other through the reeds, and old people who are sometimes cranes, standing in the shallows, watching you come.

The keeper of the gate is a woman of great age with antlers that have grown through her hair. She does not ask your story. She knows it.

"Give up one shape," she says. "That is all it costs. Everyone here has paid it." She lets you look round, at the peace of the place, at the children. "Walk in as a person, and never again be mistaken for an animal. Or walk in as an animal, and never again be asked to explain." She folds her hands. "You cannot be both here. Being both is what brings the nets."]]
B.bx_net_den = [[You follow the seller home through the back lanes, far behind, by smell. She goes in at a low door under a cloth-dyer's shop. You wait an hour and go in after her.

A cellar, warm and close, lit by one lamp. A family: the seller, her husband, a grandmother, four children. The children are sitting in a ring on the floor with great heaps of cord between them, tying knots. Their fingers fly. That is why the children tie the knots, you understand: because their fingers are small, and a net tied by small fingers is fine enough to hold a spirit beast's Qi. They look up at you with no fear at all. They have no idea what you are.

On a shelf above the stove is a ledger. You take it down. Every page has a seal at the bottom, stamped in red: the seal of a sect you know, a respectable one, with a hall in every city. Every cage in that market was ordered.]]
B.bx_net_riot = [[There is no plan in it. There is never time for a plan. There is only the first lock giving under your hand with a sound like a knuckle cracking, and then the second, and then the cages are opening all down the row faster than you can open them, because the things inside have understood.

Then there is a great deal of noise. Screaming, mostly from the merchants. A stall goes over. A fire starts somewhere and nobody puts it out. And then there is sky, suddenly, and wings, dozens of them, a heron trailing light like a comet, foxes pouring over the rooftops in a flood of fur. A man with a net discovers, at length and in front of everyone, what nets are for and who they are for.

From the hill above the town, the garrison bell begins to ring, slow and heavy. Soldiers will be here in the time it takes to boil rice.]]
B.bx_net_last = [[You hold the gate. It is a narrow gate in a high wall, and behind it the last of them are running for the trees, and in front of it are spears, a great many spears, and you are the only thing in between.

You hold it until your arms do not. You hold it after that, with your shoulders and your teeth and your Qi, which you burn the way a poor family burns its furniture in winter. When the spears finally reach you there is nobody left behind you to protect. You check, over your shoulder. The meadow is empty. The trees have closed.

You find that you are laughing. It hurts a great deal to laugh, and you cannot stop.

They write it down afterwards as a beast attack, in the garrison records: one wild spirit beast, killed after a struggle. The beasts, high in the mountains, write it down as something else. They do not use writing, but they do not forget.]]

-- Cameos
B.cameo_ash_1 = [[A harvest fair in a market town: paper lanterns strung between the eaves, a puppet show, a man selling roast chestnuts out of an oil drum, and noise everywhere, wonderful noise, the noise of people who have brought the harvest in and mean to enjoy it. At the edge of all of it, a woman in grey sits on the tail of a cart while a crowd of children she does not seem to be watching very carefully runs wild among the stalls.

You know her before she turns her head. Ash-Mother.

She isn't hiding them any more. She runs an orphanage two valleys over now, openly, with a painted sign on the gate and a vegetable patch and a goat. The children are clean and loud and well fed. The demonic cultivation is still there in her eyes, banked low, like a fire somebody decided to cook on instead of burning a house down with.

"Don't look so surprised," she says, and almost smiles. "People change." She looks you up and down. "You did."]]
B.cameo_huo_1 = [[A night market, all paper lanterns and frying oil and people shouting prices, and in the middle of it a stall that smells of burned sugar and something stronger, something with Qi in it that makes your meridians sit up like dogs hearing their names.

The old man behind it has a scarred hand and a furnace no bigger than a teapot, and he is pulling sugar into threads as fine as hair, laughing at something a child has said.

Old Huo. He doesn't make pills for cultivators any more. He makes sweets for children, with a pinch of Qi in each: enough to warm a cold belly, mend a scraped knee, make a sad child laugh. A queue of them stretches halfway down the street. He is happier than you have ever seen him.

"You again," he says, as if it has been a week and not years. He pushes a stick of amber sugar across the counter. "Sit. Try this. Tell me it's not the best thing you've ever eaten."]]
B.cameo_lan_1 = [[A ferry crossing in the rain, the river wide and brown and dimpled all over, the ferryman singing under his breath as he poles. In the stern a woman sits in a borrowed coat with a long bundle across her knees and her hood pulled low, and she has not looked up once since you came aboard, which is exactly how you know she has been watching you.

Lan Qiu. She is not on the road you would have walked with her. She cleared her own name, in the end, alone, the hard way, and the bundle across her knees is the sword they gave back to her afterwards, with an apology nobody meant. She is travelling now on a secret errand for a sect that once wanted her dead, which she seems to find funny.

"Small world," she says, and shifts along the bench to make room. Rain drips off her hood. "Sit. Nobody looks twice at two people out of the rain."]]
B.cameo_monk_1 = [[A village well at dusk, the sky going violet over the rooftops and the swallows screaming round the eaves. A monk with bound eyes is drawing water for an old woman who can no longer lift the bucket. He does it carefully, by feel, counting the turns of the windlass under his breath, and does not spill a drop.

Brother Nothing. He has left his temple. Whatever he was keeping sealed under it all those years, he gave to someone else to keep; you can see the difference in him, a lightness in the shoulders, as if he has put down a weight he carried so long he forgot it was there. Now he walks from village to village, fixing roofs and mending fences and asking children to describe the sky to him.

"Ah," he says, without turning round. He sets the bucket down. "You. I'd know that step anywhere." He tilts his face up toward the dusk. "Tell me what colour it is tonight."]]
B.cameo_pebble_1 = [[A tea house at a crossroads, too loud and too warm, smelling of wet wool and fried onions. You have just sat down when someone sets a small grey stone on your table, smooth as an egg, and sits down opposite you without asking.

Pebble. Older now, and harder around the eyes, in a courier's plain brown coat with a sect seal sewn inside the collar where only the right people would think to look. They have the stillness of someone who has learned to sit with their back to a wall.

"Don't say my name," they say quietly, and smile at you as if you are an old friend they have just run into, which you are. "I'm carrying something to someone. Three people in this room want it. Don't look."

You don't look. They don't need a master any more; that much is obvious. They might, it turns out, need a friend.]]
B.cameo_zhou_1 = [[A teahouse with silk on the walls and singing birds in lacquered cages and tea that costs more than a farmhand earns in a month. At the best table, a man in deliberately plain clothes is pretending to read a ledger while watching the door. He is doing it badly. Nobody who has ever been poor holds a teacup like that.

Zhou the Third. He runs his family's house now; you heard. His brothers did not take it well. He is here in disguise on some errand they must never hear about, and the plain clothes are new, and still have the tailor's chalk marks on the hem.

He sees you. His face does something complicated: alarm, then relief, then a kind of calculation, then, unexpectedly, real pleasure. He kicks out the chair opposite.

"Sit," he says, low and fast. "If anyone asks, you're my cousin from the country. You raise pigs. You're very proud of the pigs."]]

-- A Crown Nobody Wears
B.dx_crown_court = [[The hall is under the ravine, carved out of black rock, lit by fires that burn without smoke. A long table runs down the middle of it, set for a feast: bronze dishes, bone cups, a roast of something you decide not to look at too closely.

Seven demons sit at the table. You know some of them by reputation and one by the scar it left on a city. They are dressed for dinner. They are very still.

At the head of the table there is an empty chair, larger than the others, carved with a crown that nobody has ever worn. You have been invited, the steward explains with a bow, to be king of something. The demons of this province have been at war with each other for three hundred years, and they are tired, and they have decided that what they need is someone worse than all of them.

Everyone at the table smiles at you. Each of them, you can tell, has already decided how to survive you.]]
B.dx_crown_war = [[You do not sit. You put your hand on the table and say that you will take the crown the old way.

For a long breath nobody moves. Then all seven come at once, and the hall fills with fire and shadow and the sound of stone breaking.

It is not close, at first. You are faster than they thought and they are slower than they remember being, softened by three hundred years of politics. And then it is close, very close, and you are on one knee with your blood on the floor and something with too many teeth at your back.

At the end two of them are left. They are kneeling among the broken dishes, heads down, waiting. Not for mercy; demons do not wait for mercy. They are waiting to see what you are.]]
B.dx_crown_king = [[You rule by being worse. It is the only thing they understand, and it works.

You learn it quickly: the cruelty that must be public and the mercy that must be secret, the punishment that comes a week late so that everyone has time to be afraid of it. The province goes quiet. The wars stop. Villages that were burned every winter for three hundred years are not burned. Somewhere, people you will never meet are growing old who would otherwise have died, because you sit in a black chair and frighten things.

It works so well that a year goes by. Then another. One night you sit at the long table alone and try to remember the last thing anyone said to you that was true, and you cannot. Your courtiers smile. Your servants bow. Your enemies flatter. And you realise you have no idea any more what your own voice sounds like when it is not giving an order.]]
B.dx_crown_servant = [[You do not sit in the chair. You take off your coat, pick up the bronze serving dish, and begin to serve the dinner.

They do not know what to do with that. Nobody has served them in three hundred years without poison in it. They watch you go round the table, ladling soup, pouring tea, and nobody speaks, and nobody eats.

Then one of them does. By the second course they are talking to each other, stiffly, about the weather and the price of souls. By the third, one of them is weeping, great ugly sobs, over something that happened in a city that is now a lake. Another puts an awkward clawed hand on its shoulder. A table of monsters discovers, over roast duck, that it was lonely.

Afterwards you do the washing-up. It is the strangest victory you have ever won.]]

-- The Ledger of Teeth
B.dx_debt_call = [[A clerk finds you at supper, in a roadside inn, and sits down across from you with a little bow. He is a neat man in a neat grey robe, with an abacus at his belt and ink on his cuffs, and he has too many fingers. Seven on each hand. They fold and unfold on the table while he talks, like spiders deciding.

He is very polite. He represents, he explains, the Market Under the Market, and he apologises for disturbing your meal. A person you have never met has used your name to secure a loan. A large loan. The terms were very clear. The collateral is now due.

He slides a contract across the table. Your name is at the bottom, in a hand you have never seen.

"The collateral," he says gently, tapping it with one of his many fingers, "is you."]]
B.dx_debt_paid = [[It takes almost everything you have. Spirit stones, a sword, a jade you were keeping for an emergency, and then some things that are harder to name: a year of your life, a memory of your mother's face that the clerk weighs carefully on a little silver scale. You pay it all.

The clerk closes the book with real regret. "Nobody pays," he says, a little sadly, as if you have spoiled something. "It confuses the interest."

He makes you a receipt. Then, after some thought, he takes from his sleeve a thin white card of carved bone and writes your name on it with great care, spelled correctly, which nobody in the Market has ever done.

"In certain rooms," he says, "this opens certain doors." He bows and leaves. The card is cold in your hand, and it does not warm up.]]
B.dx_debt_signer = [[It takes you a month to find the signer. When you do, it is a farmhouse at the edge of a village you know, under a sky you know, and the woman who opens the door is your own old neighbour, from the village that did not survive the week you became what you are.

She thought you were dead. Everyone did. That was the point: she used your name because nobody was using it. She tells you this in the doorway with her chin up, the way she used to argue about the boundary hedge.

Behind her, round the table, her children are eating. They are fed, properly fed, with meat in the bowls. There are four of them. They look up at you with mild interest.

They have your ears. You notice it all at once, and then you cannot stop noticing it, and your neighbour sees you notice, and goes very still.]]
B.dx_debt_heir = [[You take the eldest as your apprentice, as payment and as something else you do not have a name for. He is twelve, and quiet, and he has your ears.

He learns too fast. That is the first thing. You show him a breathing form and he has it by evening; you show him a strike and by the next morning he has found a better angle than yours. He is gentle with the younger children and polite to his mother. He smiles at the right things.

The second thing takes longer to notice. It is the way he watches you when you are angry: carefully, with great interest, the way you once watched your own master.

One night, at the fire, he asks what you were afraid of at his age. You open your mouth to tell him, and find that you have to lie.]]
B.dx_debt_eaten = [[The clerk tastes of ink and old paper and, at the very end, of nothing at all. It is over quickly. You sit back at the inn table with your heart going and wait for the Market to come for you.

It does not come. That is the worst part. Nobody comes. Nothing happens. The other guests go on eating. The innkeeper brings more rice.

That night you dream of a ledger, a vast one, open on a desk the size of a field, and a neat new clerk with too many fingers moving your name with a brush from one column to another. The new column is very long. Everyone in it is very still. And beside each name, in small neat figures, the interest goes on, quietly, compounding.

You wake with ink on your fingers. You walk on, heavier, and do not look at your hands.]]
B.dx_debt_free = [[There is an old way to cancel a debt with the Market, and it is very simple. You give up the name the debt is written in.

You do it on a hilltop at midnight, the way the books say: you write your name on a slip of paper, every stroke of it, and you burn it, and you breathe the smoke, and you let go. It is harder than you expected. A name is not a coat. It is more like a bone.

Without it the hunger has nothing to call you by. For nine days you are nobody at all. People look through you in the street. Dogs do not bark. The Market's clerks pass you on the road with their ledgers under their arms and do not even turn their heads. They are the quietest nine days of your life.

Then you choose a new one. You choose it carefully, the way you would choose a sword. You do not tell it to anyone.]]

-- The Saint at the Well
B.dx_saint_well = [[The village has a curse on it and one old woman in it, and the old woman is drawing water at the well as if neither of those things were anybody's business.

She sees you coming down the empty street. She can see exactly what you are; you watch her see it, the hunger in you, the thing you carry under your skin. Her hand does not tremble on the rope. She draws up the bucket, fills a cup, and holds it out to you. The first cup. Courtesy to a guest.

"I used to kill your kind for a living," she says, conversationally, while you stand there not taking it. "Forty years. I was very good at it." She shrugs. "I retired."

She nods at the stone bench beside the well, worn smooth by a hundred years of sitting. "Sit," she says. "You look like you have not sat down in years."]]
B.dx_saint_sit = [[You stay. You do not quite decide to; you simply do not leave, one morning, and then another.

It is a season of small things. Mend the roof, where the winter has got in under the tiles. Split the wood and stack it on the south side. Carry the water. Weed the beans. In the evening, sit with her on the bench by the well and the hunger, the old hunger, the thing that has driven you across half the world, and describe it to her as if it were weather. Bad today. Quieter this morning. A storm coming, maybe, by the full moon.

She listens the way she draws water: patiently, without spilling any.

The hunger does not shrink. You keep waiting for it to, and it never does. But week by week you notice that you are getting larger around it, the way a tree grows round a nail.]]
B.dx_saint_blade = [[You ask her one evening how she did it, all those years. She looks at you for a long while. Then she gets up, fetches the ladder, and takes a long bundle down from the rafters, wrapped in oiled silk and grey with dust.

It is a sword. Plain, straight, the hilt bound in leather that has gone black with handling. When she draws it a hand's width the air in the room goes cold and every hair on your body stands up. It is named Apology. It has ended forty-one demons. She can tell you every one of their names.

"It is the saddest object in the province," she says, and slides it home. "I would like you to have it." She holds it out across the table, hilt first. "Because you are the first one who ever asked."]]
B.dx_saint_dies = [[She goes in her sleep, in the end, in the hard heart of winter, badly, over eleven days.

You sit with her for all of them. You keep the fire up and the water warm and you do the things she taught you to do for others, years ago, in other villages. She grows small in the bed. Her breath rattles. She talks, sometimes, to people who are not in the room.

On the last night she wakes and knows you, and she is frightened. You did not expect that, of a saint. She grips the blanket and looks at the dark corners of the room, and her mouth trembles, and she asks you, in a thin voice like a child's, to hold her hand.

Nobody expects that of a demon either. You take her hand. It is very light, and very cold, and the hunger in you lifts its head at the nearness of a passing life, and you hold on anyway.]]
B.dx_saint_drank = [[You drink. The well first, and then her.

It is the best thing you have ever tasted. Forty years of discipline, of mercy, of getting up every morning and choosing again: it goes down like sunlight, like honey, like the first breath after drowning. For one moment you understand everything she ever was.

It is gone in a moment. You are standing alone by a dry well in a silent village, and the cup she offered you is lying in the dust where it fell.

For years afterwards everything else you eat is only a description of food. You know what it should taste like, and it does not. You go on eating, because the hunger does not stop. But some part of you is always standing by that well, licking its lips, looking for another.]]

-- Someone You Forgot to Kill
B.ex_knock_knock = [[A knock, very polite, at your door one evening, just as the tea is ready. You open it in your house slippers.

She is nineteen. You can see it in her face: the roundness not quite gone from the cheeks. She has a sword at her hip that she clearly knows how to use, and the stance of someone who has been taught by someone good. She has trained for eleven years. She has rehearsed what to say, every night, for eleven years: the speech, the name of her village, the names of her family, your crimes, one by one.

And now you have opened the door in your house slippers with a teacup in your hand, and she cannot remember any of it.

She stands there with her mouth working. Behind you the kettle ticks as it cools.

"You will not know which village," she says at last, hoarsely. She is right. You search your memory and there are too many.]]
B.ex_knock_strike = [[You stand still and open your arms. She does not hesitate; eleven years of training do not let her.

It goes in under the ribs, on the left, at exactly the angle it should. She did it perfectly. You tell her so, because it is true and because somebody should tell her. She is crying too hard to hear. She lets go of the hilt and steps back and stares at her own hands.

You live. You are very hard to kill, and she did not know that, and you suspect that if she had, she would have kept it in her pocket as an excuse. You sit down heavily on the doorstep.

She stays to see to the wound, in the end, because somebody should, and there is no one else. She does it badly, with shaking hands and torn strips of your own bedsheet. Neither of you says anything. It is the longest night of both your lives.]]
B.ex_knock_teach = [["Your guard drops on the third step," you tell her. "Your weight is on your heels. You telegraph with your shoulder." You set down your tea. "Come in. It's cold."

She comes in, because she does not know what else to do.

She learns because she intends to use it. She tells you so, in the first week, quite plainly, and you nod and correct her grip. You teach because you intend to see her try. You tell her that too.

The months go by. She gets better. Much better. You fight in the yard every morning in the frost, and she comes closer every time, and every evening you eat together in silence and she watches you across the table with eyes like a hawk's. It is the most honest relationship either of you has ever had.]]
B.ex_knock_village = [["Which village?" you ask. She tells you. You go back there with her.

There is nothing there. You knew there would not be; you did not know how little nothing could be. Forty-one roofs once, she says. Now there is grass, and a stream, and the line of a wall under the turf, and a crow on a burnt post that does not even bother to fly off.

You do not say anything. There is nothing worth saying. Instead you take off your coat and start cutting timber, and you build one house, badly, with your own hands, over a summer. The roof leaks. The door sticks. She lives in it, and watches you build, and does not help, and does not leave.

In the spring there are two. By the next spring, people have started to come down the valley road to ask whether it is true.]]
B.ex_knock_finish = [[It is quick. It was always going to be quick; eleven years is not long enough, and she was alone.

You close the door. You go back in and sit down, and your tea is still warm.

You drink it slowly, looking at the wall. You notice, with no particular feeling, that your hands have not shaken at all. They know the way by themselves now. Somewhere along the road, without your noticing, they stopped asking you.

Outside, the evening goes on. A dog barks in the next street. Somebody is practising the flute, badly. You finish your tea and wash the cup and put it on the shelf.]]

-- The Hall of What You Took
B.ex_mirrorhall_hall = [[Somebody has kept it all.

The hall goes back further than the light reaches, shelf after shelf after shelf, floor to ceiling, dust-free and very orderly. On the shelves, everything you have ever taken. Every ring. Every tooth. A child's comb. A sword hilt. A pair of good boots you took off a dead man in the rain. Locks of hair, tied with thread. And words, somehow, last words, folded small and kept in little lacquered boxes, each one labelled in a neat, small, patient hand with a name, a date and a place.

A keeper sits at a desk by the door, writing. He does not look up. He seems to have been expecting you for some time.

At the far end of the hall there is an empty shelf. On it, a card with your name, and no date.]]
B.ex_mirrorhall_burn = [[You burn it. You do it thoroughly, with oil from the keeper's own lamps, shelf by shelf, until the whole hall is roaring and the boxes of last words pop and crackle like chestnuts in the heat.

The keeper watches with you, from his desk. He has not moved. He is not angry; you look for anger in his face and find only a mild, professional interest, the face of a man watching a demonstration.

When the roof begins to come down he blots his page, closes his book, tucks it under his arm and stands.

"I have a copy," he says.]]
B.ex_mirrorhall_comb = [[You take one thing off the shelves. Just one. The child's comb: tortoiseshell, with three teeth missing. The label says a name, and a village, and a year two hundred years ago.

It is a very long walk. The village is a town now, and then a city, and the family is hard to find. But you find them. The daughter is old, very old, propped up in bed in a house full of grandchildren who look at you without understanding.

She takes the comb in both hands. She does not cry. She looks at you for as long as she likes, which is a long time, and you stand there and let her.

Then she says, "Was she afraid?"

And you tell her the truth, which is yes. It is the first thing you have given anyone in two hundred years.]]
B.ex_mirrorhall_shelf = [[You climb onto the shelf. It seems the only honest thing to do.

It fits. Of course it fits. You lie there in the dark with your hands folded on your chest, among the rings and teeth and boxes of last words, and the keeper writes the date on your card in his small, patient hand. It is very peaceful. You think you could stay here forever.

After a while you sit up. You are not sure all of you does. Something stays lying on the shelf, something heavy, and what gets up and climbs down is lighter, and faster, and does not seem to have any second thoughts at all.

The keeper does not look up as you walk past him to the door.]]

-- Hunted
B.fate_hunt_1 = [[Three figures on the road ahead, standing in a line across it, in robes you used to wear. You know the colour before you can see the faces: the deep blue of the inner hall, the colour you wore for years, the colour they took from you.

They don't hurry. They don't need to. They watch you come closer with their hands folded in their sleeves, and the dust settles round their feet, and the eldest, a woman with grey in her hair whom you once called Senior Sister, gives you the small nod of someone confirming an address.

"You know why we're here," she says. Her voice is quite kind. That is the worst of it. "The sect does not forget the ones who shamed it. It was decided at the Spring Council." She lets that sit. "You can come quietly, and kneel at the gate for a hundred days, and perhaps they will write your name again. Or you can not."]]
B.fate_hunt_ran = [[You run. You run until your lungs are on fire and your Qi is ragged and the road is a long way behind you, and then you run some more, up through the terraces and the bamboo and over the shoulder of a hill into country you do not know.

You lose them in the hills. For a while. You lie in a dry streambed under a bank of ferns until night comes down, listening, and hear nothing but frogs.

But you know how the sect works. They do not get tired. They do not get bored. They hand the task from one disciple to the next like a cup passed round a table. Somewhere behind you, they are still walking. They will be walking when you are old.]]
B.fate_hunt_won = [[It is over sooner than you thought it would be, and it is not over at all.

The elders lie in the road where they fell, their blue robes grey with dust. The eldest is still breathing. She looks up at you from the ground with no hatred in her face, only a great tiredness, and says nothing. You leave her there. Someone will come for her.

The sect will hear of it. You can see how it will go: the Spring Council, the long faces, the arithmetic. How many elders you cost. How many more you would cost. Somewhere in that hall, someone will decide that you are not worth any more elders. For now.

You walk on, down the road they were blocking, and it is very quiet.]]

-- Fate (the names the world gives you)
local FATES = {
	bond = { "The Many", [[You are asked your name, in the hall at the end of things, by a voice that seems to come from the floor and the walls and the dark above the rafters all at once.

You open your mouth to answer, and forty voices answer with you. Everyone you ever walked beside. Everyone you carried, or who carried you, or who sat with you at a fire and shared the last of the rice. They are not here. They are in you, the way water is in a river.

The brush hangs in the air before you, wet with ink, waiting. It would write you as one of many. Not a hero. Not a master. A knot in a net that holds a great many people up.]] },
	control = { "The Still Point", [[Storms go round you now. You noticed it years ago and stopped mentioning it, because it sounded like boasting. Rain parts above your hat. Wind drops when you stand in it. Wars, too, it turns out: armies that should have met in the valley where you were sitting found reasons to meet somewhere else.

You have become the place the world turns around. A bird has built a nest in your sleeve, here in this hall, and you have not had the heart to disturb it.

The brush hangs in the air, waiting to write it down: the still point, the one who does not move so that everything else can.]] },
	dominion = { "The Shape on the Throne", [[At the end of the hall there is a throne. It is cut from a single stone the colour of old bone, and it is very simple, and very large, and nobody has sat in it for ten thousand years.

It is exactly your size. You notice that before you notice anything else. The hollow in the seat, the height of the arms, the angle of the back: someone carved it for you, ten thousand years before you were born, and it has been waiting so politely.

The brush hangs beside it, wet, patient. One word, and the world will know whose chair this is.]] },
	guile = { "The Hand Nobody Saw", [[Half of history is your doing. That is not a boast; you have the receipts. The war that ended early. The marriage that should never have happened, and the dynasty that came from it. The letter that went missing. The sect that fell, and the one that rose. Every one of them has your fingerprints on it, if you know where to look, and nobody ever has.

You have never told anyone. That was always the point.

Now, in this hall, something wants to write it down. The brush hangs in the air, waiting, and you feel, for the first time in your life, the strange discomfort of being seen.]] },
	harmony = { "Neither and Both", [[You have two shadows. You have had them for years: one cast by the light, one cast by the dark, lying on the ground on either side of you like two dogs that have agreed, after long negotiation, to share a master.

They do not quarrel any more. Neither do you. The good in you and the other thing have come to terms, and the terms are peace. In the villages, children draw you with four arms, two open and two closed, and you find you cannot say they are wrong.

The brush hangs before you in the hall, waiting to write what you are: not one thing or the other, but the place where both can stand.]] },
	hunger = { "What the Dark Was Afraid Of", [[The old things beneath the world have moved over to make room.

You felt them do it, as you came down the long stair into this hall: things older than mountains, older than the sects, older than the gods the sects pray to, shifting in the deep places the way people shift on a bench when someone large sits down. They are trying not to look at you. You can feel them not looking. It is like a pressure on the skin.

You did not set out to frighten the dark. You set out to be strong. Somewhere along the way the two became the same road. The brush waits in the air, wet and black, to write down what you have become.]] },
	knowledge = { "The Reader of the Last Page", [[You have read it. The last page: the one at the end of every book, the end of every road, the thing waiting at the bottom of the world. You found it in a library that should not exist, and you read it standing up, by the light of a candle that went out as you finished.

You have never told anyone what it said. You never will.

But you have started being very kind to everybody. Strangers, enemies, the man who cheats you at the market. You find you cannot help it. The brush hangs in the hall before you, waiting, and you suspect it has read the page too.]] },
	mercy = { "The Open Hand", [[They have stopped telling stories about your battles. You noticed it a few years ago, in a tea house, listening to a storyteller who did not know you were there. He did not tell the one about the siege. He did not tell the one about the dragon.

He told the one about the soup. The winter you spent ladling soup in a starving city with a cauldron and a borrowed spoon. The whole room went quiet for it. An old man at the back wiped his eyes.

Here in the hall at the end of things, the brush hangs waiting, and you understand that this is what it wants to write.]] },
	ruthless = { "The Quiet After", [[Where you have been, nothing argues.

You see it on the long walk here: the valleys that do not rebel any more, the sects that do not feud, the roads where no bandit waits. Order, perfect and silent. People bow when they hear your name, and then they lower their voices, and then they say nothing at all.

You made that silence. You made it out of every enemy who ever stood against you, and you did not leave any of them standing. The brush hangs before you in the great dark hall, very still, waiting to write it down.]] },
	sacrifice = { "The One Who Stayed at the Gate", [[There is very little left of you. You gave it away, piece by piece, at every gate where someone had to stay behind so that others could run: a hand's worth of Qi here, a year of life there, the use of an eye, the colour of your hair, the memory of your own birthday.

You walked into this hall on what remained, and what remained is not much.

But all of it is standing up. The brush hangs before you, waiting, and it seems to you that it is waiting the way people wait at a gate for someone they did not expect to see come through it.]] },
	truth = { "The Mirror That Walks", [[Kings send for you when they want to know. Generals, abbots, a grieving mother once, a murderer twice. You stand before them, and you tell them what is so, and you do not soften it, because you have found that you cannot.

They send for you only once. Nobody wants a second visit. You have grown used to that, the way some people grow used to the cold.

Here in the hall, for the first time in years, someone is looking at you the way you look at others. The brush hangs in the air, waiting to write what you are.]] },
	wild = { "The Unfenced", [[They took your name off the map. You heard about it with great satisfaction: the imperial surveyors gave up, in the end, because every time they wrote it down, it was somewhere else. You were never where the map said. You were always over the next hill.

No sect holds you. No lord. No vow, no road, no wall. You have slept in more places than most people have heard of.

And now, at the end of everything, in this vast still hall, something wants to fence you in a single word. The brush hangs in the air, waiting, and you feel your feet already itching for the door.]] },
}
local NOS = { NO, [["No," you say. "Thank you."

The brush stays exactly where it is. You get the feeling that it's checking whether it heard you. It must have come a long way, and got the ink ready.

You find that you're explaining. You tell it that it's a good word, and that you can see why it thought of you. It's only that you'd have to go on being it, afterwards, at breakfast. The brush seems to take this quite well. It turns over once in the air, like something getting comfortable. It'll be here.]],
	[[It's very nearly yes. Your mouth has already got into the shape for it.

And then you think of someone calling you by it, somebody who knew you before, trying it out and getting it wrong and being sorry. You take a step back. The brush comes forward, the same distance. You take another.

You'd remember it as a sort of dance, if you ever told anyone. At the door you look round. It's gone back to the middle of the hall. It has put a small neat dot on the page, so as not to lose the place.]] }
local YESS = { YES, [[It's a very small sound. You'd expected thunder, or a gong. It's one hair on one brush, going down and across, and then lifting off.

"{n}."

Nobody has said it. It has just started being the case. You try it, under your breath, and it fits like a shoe that somebody else has already walked in. All at once you're quite sure that you left a lamp burning somewhere, years ago, and that it's all right, somebody has been in and seen to it.]],
	[[You nod. That turns out to be enough.

The ink goes on, and it's cold, and it isn't on the page at all, it's somewhere just behind your breastbone. "{n}." You can feel the wet of it, and then you can feel it dry.

Outside, a long way off, a dog that has been barking all evening leaves off. When you come to walk back down the hall your footsteps have changed. They're not louder. They've only got somebody in them.]] }
local fk = {}; for key in pairs(FATES) do table.insert(fk, key) end; table.sort(fk)
for key, f in pairs(FATES) do
	B["ft_" .. key .. "_a"] = f[2]
	B["ft_" .. key .. "_yes"] = named(YESS[table.find(fk, key) % 3 + 1], f[1])          -- part 61: three ways to be named, and three to be let go
	B["ft_" .. key .. "_no"] = NOS[table.find(fk, key) % 3 + 1]
end
return B
