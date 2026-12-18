-- XianBeats4 (v28 part 15): story beats rewritten at novel length. Chapter id -> text.
local B = {}
local VOW = [[You stand there a long while with the thing in front of you, and in the end you do nothing. You let the road end here, without an ending.

There was a vow, once, made on a better day than this one: that you would see it through, whatever it was, whatever it cost. You have carried that vow so long you stopped noticing its weight, the way you stop noticing a pack after the first week on the road.

You put it down. Right there, on the ground, where anyone could pick it up. It is lighter than you remember. And you are not sure, walking away, which of you that is true of: the vow, or you.]]
local function named(t, n) return (t:gsub("{n}", n)) end
local REST = [[Your story with {n} is told. The great turns of it are behind you both now, the danger and the choosing, and what is left is only two people who have been through something together.

You visit anyway. You find {n} where you would expect to, doing what {n} does, and there is no ceremony about it: a nod, a look, a place made for you at the fire as if you had only stepped out for an hour.

Some people stay part of your road after their chapter ends. Not as quests, or debts, or lessons. Just as people you are glad are still in the world.]]
local WAIT = [[{n} is living their own life, and some things cannot be hurried. You can feel it when you arrive: the next part of your story together is not ready yet. It is still somewhere further up the road, waiting for the person you have not quite become.

That is not a door closed. It is a door that will open when you are stronger, and not before.

In the meantime, {n} is here, and so are you, and there is no law that says two people must have a story going on in order to sit together for an afternoon.]]

-- The Door Marked 'Servants': the reckoning
B.rl_crownless_open = [[The letter is pushed under the door of your room in the ravine, early one morning, folded very small. Cheap paper. The handwriting is a child's, large and careful, every stroke gone over twice in pencil.

"Please come," it says. "My village is at the end of the salt road. Something comes at night and takes the goats and now it has taken Mei's grandfather. I do not have anything. My brother says you do not come for nothing. Please come anyway."

There is no name. Just a drawing at the bottom, of a house with a goat beside it.

You read it four times, sitting on the edge of the bed.]]
B.rl_crownless_enda = [[You go. You walk the salt road for three days and find the village and the thing in the hills, and you deal with it, which does not take long, and afterwards you stand in the square while the whole village stares at you in silence.

Then a small girl with a missing front tooth comes out from behind her mother's skirts, walks up to you, and says, very clearly, "Thank you."

That is all. She goes back behind the skirts.

You have no idea what to do with a thank-you. Nobody has ever given you one before; they give you silver, or blood, or fear. You carry it about with you for days afterwards, on the road, turning it over, looking for somewhere to put it down.]]
B.rl_crownless_endb = [[You go, and deal with the thing in the hills, and then you go to the house with the goat and knock, and tell the child that you do not work for nothing, and that there is a price.

Her face falls. Her brother glares at you from the corner.

"A story," you say.

She thinks about it for a long time, sitting on the step with her chin in her hands. Then she tells you one. It has a monster in it, a very big one, with teeth, who lives in a ravine. The monster is kind. It is a very bad story, and a very good one.

You decide it is worth more than you charged. You pay the difference out of your own pocket, into the brother's hand, when she is not looking.]]
B.rl_crownless_endc = VOW

-- The Thread Nearly Finished: the reckoning
B.rl_ending_open = [[It is your own teacher's thread. You did not see it at first, because he hid it from you. For years, you realise now: a sleight of hand, a habit of standing behind you, a way of turning so the thread fell in his shadow.

But today he is sitting by the waystone in the sun, and he has forgotten to hide it, or decided not to. It trails from him across the grass. It is a finger long. Fraying at the end.

He sees you see it. He sighs.

"Don't make a fuss," he says. He would like you not to make a fuss. He has never liked fuss. He picks up his tea.]]
B.rl_ending_enda = [[You tie it off. Properly, the way you have learned over all those years, at all those bedsides. It takes a while. He watches you do it, sitting very still, with his old hands in his lap.

When it is done he holds it up and inspects the knot, critically, turning it in the light. A whole life, finished neatly.

"Left-handed," he says, with satisfaction.

It is the first compliment he ever paid you. In thirty years. You sit with him until the end, and neither of you says anything else, and it is enough.]]
B.rl_ending_endb = [[You splice it. You do not ask him; you know what he would say. You take your own thread and his and join them by the waystone, while he swears at you, and it takes a good long length off yours.

He lives four more years. He is furious for all of them. He tells you so every morning.

And in those four years he teaches you the thing he had been saving: the last technique, the one he never showed anyone, that he meant to take with him. He teaches it grudgingly, and perfectly.

Neither of you mentions your hair, which has gone white.]]
B.rl_ending_endc = VOW

-- The First Name: the reckoning
B.rl_firstname_open = [[The summons comes down from the capital by horse, and then on foot, from village to village, up into the hills.

Every one of your first kind is called up. Every man and woman of the old blood, the hill clans, the people of your first name. To fight in the Emperor's war on the northern border, against an enemy they have never met, for a quarrel that is not theirs.

They are going. You see them on the road, in long lines, with spears and old swords and bundles of food. Thousands of them.

They are singing. The old songs, the nine songs, the ones that were never written down. Walking north to die, singing.]]
B.rl_firstname_enda = [[You sing with them. You fall in at the front of the column, and you sing the old songs, all nine, in the old way, and they follow your voice.

And you lead them. Up the wrong valley. Over the wrong pass. Round a mountain that is on no general's map. You lose your way so thoroughly, so patiently, with such complete and singing confidence, that it takes the column four months to reach the border.

The war is over before you arrive. A treaty was signed while you were lost in the hills. Nobody has ever been so well lost.]]
B.rl_firstname_endb = [[You sing your verse. The one you changed, years ago, that the elders hated: the one that says no sky chose anyone, and no outsider is an enemy, and every war is somebody's grandfather.

You sing it at the front of the column, and it spreads down the line behind you. One voice, then ten. Then a hundred. One by one ten thousand voices discover that they know it, that they have always known it, hummed it at funerals.

They reach the border singing it. The enemy, across the river, listens.

The war has a great many flags that day, and nobody under them.]]
B.rl_firstname_endc = VOW

-- Live in the Flaw: the reckoning
B.rl_flaw_open = [[You feel it first as a draught. In the gap on the hillside, where nothing ever moved, the air has begun to move, very slightly, toward one side.

Somebody is closing the flaw. Far away, further than you can see, a great mind is bent over the drawing, and has noticed the gap at last, and is drawing the last line to close it. Slowly. Carefully. Perfectly.

When it closes, everything inside it will never have been. The bunks. The hunted ones sleeping in them. The cat. You. Not dead: never.

The line comes closer every day. You can see it now, like frost creeping across a window.]]
B.rl_flaw_enda = [[You hold it open with your body. You stand in the narrowing gap with your arms spread and your back against one edge of the drawing and your hands against the other, and you do not move.

You are the doorpost for three years. The line presses on you day and night. You do not sleep. You barely breathe.

And they go out past you, one by one, all the hunted, all the ones who had nowhere else: back into the world, which has had time to forget them. Each one touches your shoulder as they pass. Some of them say thank you. Most of them cannot.

The cat goes last. It stops at your feet and looks up at you for a long moment, and then it goes too.]]
B.rl_flaw_endb = [[You do not fight the mind. You go to it, along the lines, and you sit down across from it, and show it a drawing.

Your own drawing. The same world, but with the flaw in it on purpose: a gap, a place for things that do not fit. Not a mistake. The point. Every drawing needs somewhere to breathe.

It is silent for a month. You sit there, waiting.

Then it takes up its brush and signs the corner of your drawing, in a hand older than mountains. And asks, shyly, whether there is room inside the flaw. For one more.]]
B.rl_flaw_endc = VOW

-- The Drawing of a House: the reckoning
B.rl_lamp_open = [[You see it from the ridge as you come home in the evening, or rather you do not see it. The lamp is out.

For the first time in all the years since you came back, the window of the house is dark.

You run down the lane. The door is open. A thing has come up the valley, following your light, the way such things always do follow lights in the end. It is very large. It has found the house.

It is sitting in your kitchen. At the table. And she is standing by the stove with the poker in her hand, very pale, very angry.]]
B.rl_lamp_enda = [[You offer it a chair. A proper one, the good one, by the stove, with a cushion. You pull it out and stand beside it and wait.

It looks at the chair. It looks at you. It has never been offered a chair before. In all its long life of following lights, nobody has ever done that.

It does not know how to leave, after that. There is no way to leave a house where you have been offered a chair without being rude, and it finds, to its own astonishment, that it does not want to be rude.

It stays. It is a very large guest. It dries the dishes.]]
B.rl_lamp_endb = [[You kill it on the doorstep. It takes one blow.

You practised that blow in eleven wars. In every one of them, at night, in the camps, you practised it over and over, without knowing why, and now you know why. It was for this door.

She comes out with a lamp, relit, and holds it up and looks at you standing there in the dark with the thing at your feet and its blood on your boots.

"You're tracking blood in," she says.

That is your medal. You will never get a better one.]]
B.rl_lamp_endc = VOW

-- The Door That Breathes: the reckoning
B.rl_maw_open = [[You have eaten so much of the world's dread that it has started to forget how to run.

You see it everywhere now. Villages with no walls. Children who play by the river at night. Merchants who travel without guards. A whole province that has forgotten what fear is for.

And something is coming. You can feel it, far off, in the east, coming over the mountains: something enormous and old and hungry, the kind of thing that fear was invented to run from.

Nobody is running. Nobody knows how any more. They are going about their business in the sunshine, and you are the only one in the world who is afraid.]]
B.rl_maw_enda = [[You give it back. All of it. Every fear you ever ate, every terror, every dread, out of you and back into the world in one great breath.

A continent wakes screaming. All at once, in the middle of the night, every person in it sits bolt upright in bed, remembering. They bar their doors. They light fires. They grab their children and run for the hills.

And they live. When the thing comes over the mountains, there is no one in its path.

You are hungrier than you have ever been. Empty to the bone. You are also, you find, sitting alone in the ravine afterwards, not frightened of it.]]
B.rl_maw_endb = [[You eat the thing that is coming. Why not? You have eaten everything else.

You go out to meet it on the eastern mountains, alone, and you open your mouth. It takes nine days. Nine days and nights of the worst thing you have ever done, the largest thing you have ever swallowed, while the sky turns colours over the peaks.

When it is over, the thing that everyone was going to be afraid of is gone.

And the thing that everyone is now afraid of is you. You can feel it, as you walk back down into the world: the fear coming back, all of it, aimed at you. And they are right. And they are alive to be.]]
B.rl_maw_endc = VOW

-- Mend the Drawing: the reckoning
B.rl_mend_open = [[All the mended lines meet in one house. You did not see it coming, but there it is: every well you moved, every hinge, every river, every small correction, all the lines of your work over all the years, running together and crossing at one point.

It is a small house in a back lane in a market town, with a green door. The keystone of the whole drawing.

An old man lives there. He has lived there seventy years. He must move, or the drawing fails: a hand's width to the left, the whole house, and everything you have mended will hold. If he stays, it all comes undone.

He will not move. He told you so on the doorstep, and shut the door.]]
B.rl_mend_enda = [[You redraw everything round him. Every line. Every well, every river, every hinge, the whole drawing, changed so that it bends to meet one small house with a green door, exactly where it stands.

It takes nine years. Nine years of work, all over the province, night and day. He complains about the noise.

When it is done his armchair is the still point of the world. The exact centre. Everything turns around it, wars and harvests and the flight of geese, and holds.

He has never once been told. He sits in his armchair by the window with his pipe, grumbling about the price of tobacco.]]
B.rl_mend_endb = [[You move him. You do it kindly, with money, with a better house, with a whole year of patient persuasion, and in the end without his agreement.

He dies of it. Not of anything you did; of being moved, the way old trees die when you dig them up, however carefully. In a much better house, with a garden, two streets over.

The drawing is perfect. Every line meets. The whole province runs as it should, smooth as silk.

You cannot look at it for long.]]
B.rl_mend_endc = VOW

-- The Space Marked OTHER: the reckoning
B.rl_other_open = [[Heaven is counting souls. The great census, once every thousand years, and an angel comes down to the crossroads with a golden abacus to count the four hundred souls registered as OTHER.

It comes to you first.

You come out as one. Then two. Then none. The angel counts again, very carefully, beads clicking. One, and two, and none. It tries a different method. It tries the abacus upside down.

The angel has started to cry. It is very young, and very conscientious, and it has never in all its life failed to make a sum come out.]]
B.rl_other_enda = [[You sit down beside the angel on the crossroads milestone, and the others come and sit too, all four hundred of you, and you count together.

The sum is different every time. Every single time. And every time, by some arithmetic nobody can explain, it is correct.

The angel takes it back up to Heaven. Heaven looks at the sum for a long time.

And Heaven, rather than admit that it does not understand, adds a new column to its ledger. It is called OTHER. Within a century, it is the longest.]]
B.rl_other_endb = [[You show the angel the gap. You take it by the hand and lead it into the blank space on the census page, the place where you stand, and let it see what you see from there: both lives, all lives, the whole valley from the middle of the bridge.

It looks for a hundred years. It sits in the gap without moving while the seasons go past.

When it stands up, it has folded its wings the other way.

It thanks you, very politely. Then it goes back up to Heaven, and resigns.]]
B.rl_other_endc = VOW

-- Your Own Thread: the reckoning
B.rl_own_open = [[You are brought to it by everything at once. Every road, every choice, every thread you ever tied or spliced or cut, all of them pulling in the same direction at last, until you find yourself walking along a towpath in a city you visited once, long ago, to a stone bench by a canal.

The bench.

There is somebody on it already. Very old, white-haired, wrapped in a blanket, feeding the ducks. They have your hands. Exactly your hands, with the scar across the left knuckle, only older.

They do not look round. They shift along the bench a little, to make room.]]
B.rl_own_enda = [[You sit beside them. You do not speak. Nor do they.

The afternoon goes by. The ducks come and go. A barge goes past, low in the water, loaded with cabbages. Children run along the towpath. The willow moves. You sit there, the two of you, side by side, and it is the most peaceful afternoon you have ever spent.

At sunset they get up, slowly, folding the blanket. They do not say goodbye.

They leave you the cushion.]]
B.rl_own_endb = [[You ask them how it ends. Your thread. Your life. All of it.

They laugh. It is your laugh, but older, cracked and warm. "Loose," they say.

And they open their hand and show you: a handful of cut threads, dozens of them, every colour, every length. The ends of things. And every one of them, lying there in that old palm, is still moving. Twitching. Reaching. Going on somewhere, without anyone tying them off.]]
B.rl_own_endc = VOW

-- The Valley Trail: the reckoning
B.rl_pack_open = [[It does not rain that spring. Or that summer. The streams go to stones, and the stones go white, and the valley goes the colour of straw.

The water is gone, all but one pool, a deep one in the shade of the cliff, and there are two packs at it. Yours, and another, from over the hill.

They stand on either side of the pool in the heat, hackles up, and nobody drinks.

The other pack has cubs. You can see them, thin and panting, behind their mothers. So does yours.]]
B.rl_pack_enda = [[You share the pool. You walk down to it first, alone, slowly, and drink, and then you lie down on the bank and let both packs come.

It is a long hot summer. The pool goes down day by day. By midsummer it is mud, and everyone is drinking mud, and everyone is thin.

And all of them are still alive. Both packs. Every cub.

When the rain finally comes, at the end of the summer, two packs lie in it side by side, too tired to be enemies. In the years that follow they never quite remember how to be.]]
B.rl_pack_endb = [[You take the pool. It is not a long fight. You are stronger and you have more to lose.

Yours drink. Your cubs drink. They grow fat, almost, in the drought, while the valley burns.

At night, lying by the pool with your pack around you, you can hear the other side of the hill. Calls, at first. Whimpering. The cubs.

Every night it is getting quieter.]]
B.rl_pack_endc = VOW

-- The High Trail: the reckoning
B.rl_peak_open = [[Someone else's tracks, in the snow on your peak. Small ones. You have not seen tracks up here in years.

You find her in the lee of a rock: a child of about ten, blue-lipped, frost on her eyelashes, curled up in a coat far too thin. She is dying of the cold. She is also delighted.

"I found you!" she says, through chattering teeth. The village voted, she explains, to send someone up the mountain to find the thing that roars, and ask it to come down, because the wolves are bad this winter.

She volunteered. She is very proud of that.]]
B.rl_peak_enda = [[You carry her down. You tuck her inside your coat against your chest and walk down off the peak, through the snow, all day, all night.

The silence breaks as you come down. Every voice in the valley hits you like hail: dogs, children, cart wheels, a market, a quarrel, a bell. After years of nothing, it is almost too much to bear.

You set her down in the village square, alive and pink and talking. People come running.

And somebody's grandmother, without even looking up from her stall, hands you a bowl.

You had forgotten soup.]]
B.rl_peak_endb = [[You teach her to roar. She stays the winter in your cave, and you teach her, the way the mountain taught you: every night, on the highest rock, until her throat is raw.

She goes home in spring with ice in her hair and a new way of standing.

That winter, and every winter after, two voices go down the valley at night from the high peak: one high, one low, answering each other across the snow.

No wolf comes within ten miles of the village again.]]
B.rl_peak_endc = VOW

-- Find the Pen: the reckoning
B.rl_pen_open = [[You go back to the room with the wooden floor, years later. The child is still there. She is still drawing.

But she looks up, this time.

She is older than everything. You can see it in her eyes, now that she is looking at you: older than the mountains, older than Xian, older than the first name. She is still five, and she is older than everything.

She has run out of paper. The great sheet in front of her is full, every corner, every edge. She has put down her brush.

She is looking at the sky, through the window, with an expression you know well from children: what now?]]
B.rl_pen_enda = [[You give her your life's work. Everything you ever drew, mended, wrote: all of it, your whole life, folded up and handed to her like a sheet of paper.

She turns it over, critically. She feels the edge between her fingers. She approves of the paper.

And she starts a new world on the other side of yours. On the back. You can feel it, from then on, at night, lying in bed: something happening on the other side of the page. A faint scratching. A sense of someone moving about upstairs, building something.]]
B.rl_pen_endb = [[You ask to take the pen. She looks at you for a long moment. Then she lets you.

It is much heavier than it looks. A child's brush, small, chewed at the end, and it weighs more than a mountain. Your arm shakes holding it.

"It's your turn, then," she says, and lies down on the floor, and closes her eyes, the way children do when they are suddenly very tired.

You turn to a fresh sheet. You lift the brush. And the first thing you draw, because your hand is shaking, is a flaw.]]
B.rl_pen_endc = VOW

-- The Sealed Letter: the reckoning
B.rl_seal_open = [[The decree comes by imperial courier, at a gallop, in a lacquered tube, and you break the seal at your desk with the short-legged chair.

The throne orders your district emptied. Every village, every farm, every soul. Eleven thousand people, to be moved four hundred miles south. The land is to become a hunting park for a prince who likes deer.

It is perfectly legal. You read it three times, looking for a flaw, and there is none. Every form has been followed.

The ink is still wet.]]
B.rl_seal_enda = [[You enforce it. The law is the law. But you go with them.

You walk at the front of the column, with a stove on your back and your seal of office in your sleeve. Eleven thousand people. Four hundred miles. Old women in carts and babies in baskets and every pig and chicken in the district.

It takes a season. People are born on the road. People die. You are there for all of it, at the front, and at night you go up and down the column with your stove, boiling water.

Where you stop, at last, in an empty valley in the south, there is a district. And a chair, with one short leg.]]
B.rl_seal_endb = [[You lose the decree. You put it in the back room, with the nine hundred years of unanswered complaints, at the bottom of a box.

It is lost for thirty years.

Inspectors come from the capital, from time to time, to ask about it. They see the state of the back room. They see the boxes. They see the short-legged chair, and your face, and they understand.

The hunting park is presumed to exist. It appears on maps. The deer in it are very well spoken of at court.]]
B.rl_seal_endc = VOW

-- The Second Name: the reckoning
B.rl_secondname_open = [[They are burning the ones like you. The half-bloods, the mixed, the ones from the hills who came down and learned to bow. A new decree: purity. There are fires in the squares.

And they ask you to hold the list. You, of all people. The magistrate brings it to your door himself, a long scroll of names, and asks you to keep it, and read it out, and see the work done properly.

After all, you pass. Your bows are perfect. Your spoon is correct. No one has ever guessed.

He holds out the list, and the brush to add any he has missed.]]
B.rl_secondname_enda = [[You hold the list. You are the most careful clerk they have ever had. Every name checked, every entry verified, every day.

The fires burn. The work is done properly. The magistrate is very pleased with you.

It takes eleven years for anyone to notice that the list has only ever contained people who were already dead. Every name on it. Every one, checked and verified and read out in the square, and burned in effigy, was already in the ground.

By then the decree has been repealed, and the magistrate has retired, and you have a great many friends in the hills.]]
B.rl_secondname_endb = [[You take the brush, and you write your own name first, at the top of the list, in your best hand. The first name, not the second.

The magistrate reads it out in the square before he can stop himself. Your name. The crowd goes silent. Then nobody can think what to do. Nobody moves. The man with the torch looks at the magistrate. The magistrate looks at you.

And then, at the back of the crowd, somebody else says: "And mine."

Then another voice. And another.]]
B.rl_secondname_endc = VOW

-- The Trail to the Smoke: the reckoning
B.rl_smoke_open = [[They are building a fence. The length of the province, from the mountains to the sea, to keep the wild things out and the people in, or the other way round, depending on who you ask.

Men on one side with hammers and posts and wire. Beasts on the other side with teeth and claws, tearing it down as fast as it goes up. It has been going on all summer, and the dead are piling up on both sides.

Both of them have sent for you. The men because you once bound a hunter's leg. The beasts because you once freed one of theirs from a trap.

They want you to say where it should go.]]
B.rl_smoke_enda = [[You tear it down. Every post, every rail, every coil of wire, as fast as they build it.

You tear it down for a year. They build it for a year. Both sides think you are mad. Both sides curse you. The men set dogs on you; the beasts set beasts.

Somewhere in the second winter, coming back to your camp at dusk with your hands torn and bleeding, you notice that someone has left food by your fire. A loaf of bread, on one side. A hare, on the other.

Both sides have started leaving you food.]]
B.rl_smoke_endb = [[You build the gate. Just one. In the middle of the fence, at the place where the hunter's trail meets the beast's, you build a gate. And you stand in it.

Things go through, in both directions. Men with packs. Beasts with cubs. Muttering, all of them, distrustful, going round you as wide as the gate allows.

After ten years, someone hangs a bell on it.

After twenty, nobody remembers the fence. It has fallen down in places, and grown over in others, and the children of both sides use the posts to scratch their backs.]]
B.rl_smoke_endc = VOW

-- Someone Else's Life
B.rx_echo_ferry = [[The ferry at the Ninefold docks is a flat old boat with a patched sail, and the ferryman is a flat old man with a patched face, and when you step aboard he looks at you for a long moment and then laughs.

"You were taller," he says.

He reaches under the bench and brings out a bundle, and unfolds it on his knee. A cloak. Grey, travel-worn, with a rent in the back that has been carefully mended. Your old cloak. The one you died in, a whole life ago.

He has been keeping it for the next one of you, he says. Folded under the bench, through every crossing. At no charge. Since before this river had a name.]]
B.rx_echo_cloak = [[You put it on. It still smells faintly of smoke and old rain.

And for a moment you have two childhoods. Two mothers. Two first words, two villages, two first deaths of someone you loved. They are both there, overlaid, like two paintings on one silk, and you stand on the ferry with your hand on the rail and cannot tell which is which.

Then they settle, like silt in a jar of river water. The other one sinks down underneath, out of sight.

And you are only a little older than you were. A little heavier. A little more sure, without knowing why, of where you are going.]]
B.rx_echo_ended = [[You ask him how it ended. Your other life. The one that wore the cloak.

He tells you. It takes the whole crossing; the river is wide and he poles slowly and he does not leave anything out.

It ended badly, and for nothing. You were trying to save a person. You fought your way through a burning city to reach them, and you did not make it, and you died in the street within sight of their door.

And the person had already forgiven you. For failing. They had forgiven you before you set out. They were waiting at the window, not to be saved, but to tell you so.]]
B.rx_echo_gave = [[You do not put it on. There is a boy on the dock as you step off, a ragged boy of about eight, barefoot, shivering in the river wind, selling nothing.

You give it to him. Your old cloak. You just drape it over his shoulders, and walk on.

It is far too big for him. It trails on the ground behind him like a bride's train. He wears it the rest of his life anyway. He grows into it.

You will meet him again, in the next life, or the one after. A stranger, grown, in a grey cloak with a mended rent. And you will not know why you trust him.]]

-- Ash-Mother
B.sd_ash_s1 = [[The ruins are an old sect's hall, burned a generation ago, all black beams and fallen tiles and weeds growing through the floor of the great hall. You are picking through them for anything worth having when you hear footsteps behind you, soft, unhurried.

A woman in robes the colour of cold ash walks the ruins as if she owns them. Behind her walk three children, in a line, silent, perfectly clean, perfectly still in the face. They do not look at you. They do not look at anything.

"I collect the ones nobody wants," says Ash-Mother. She has a pleasant voice, low and reasonable. "I feed them. I teach them. And in return they give me a little of their Qi. Only a little. A fair trade, wouldn't you say?"

She looks at you, head on one side, the way a buyer looks at a horse.

"You have the look of someone nobody wanted, once."]]
B.sd_ash_s1k = [[You kill her where she stands. It is easier than you expected. Much easier. She hardly lifts a hand. She looks at you, at the end, with something almost like relief, as if she had been waiting for someone to do it for a long time.

She goes down among the ashes of the old hall, and lies there, and is still.

The children scatter. All three, at once, like birds, without a sound. They run into the ruins, into the black beams and the fallen walls, and are gone.

You call after them. You call for a long time, walking through the ruins until dark. They do not come back.]]
B.sd_ash_s2 = [[Ash-Mother takes you into her hall, the one corner of the ruins with a roof, swept clean, warm with braziers. Children sit along the walls in silence, dozens of them.

In the middle of the hall there is a cage. In the cage there is a man: a righteous cultivator, in the white robes of a famous sect, bruised and filthy and glaring. He killed four of her children, she tells you, last winter, when he came to "cleanse" the ruins. Four children. The youngest was five.

"I have a test for you," she says. She hands you the key. "Do as you like with him." She sits down on a stool beside the cage, folds her hands, and looks at you with great interest.

"I want to see what you are."]]
B.sd_ash_s3 = [[Ash-Mother is dying. Slowly, over the course of a season, of the Qi she took. All those years of little sips from the children: it has built up in her like silt in a pond, and the pond is choking.

She lies in her hall on a pallet by the brazier, grey as her robes, and the children sit round her in a ring, silent.

"Someone has to feed them," she says. Her voice is very weak. She means the children. She means, you understand, a great deal more than the children: the hall, the work, the hunger, the whole terrible bargain.

She looks at you. "It could be you."]]
B.sd_ash_rest = named(REST, "Ash-Mother")
B.sd_ash_wait = named(WAIT, "Ash-Mother")

-- The Ghost Bride
B.sd_ghost_1 = [[A red wedding chair is coming down the road toward you in the dusk. Lacquered, carved, hung with red silk tassels, a bridal sedan of the old style. It floats a hand's width above the road. It has no bearers.

It stops in front of you. The silk curtain lifts by itself.

Inside sits a bride, in red, with a red veil, perfectly still. Behind the veil, her face is white as paper. She died the night before her wedding, three hundred years ago, of a fever, and has been looking for a husband ever since.

"They never let me marry," she says. Her voice is very faint, like a voice through a wall. She looks you up and down through the veil, and seems to come to a decision.

"You'll do."]]
B.sd_ghost_2 = [[You marry her. There is no ceremony; she simply takes your hand, with fingers like cold silk, and it is done.

Your wife is cold, polite, and very good at chess. She cannot leave the red chair by day; at dawn she fades back into it, and the curtain falls, and you carry the chair yourself on your back, on the road.

But by night she comes out, and sits with you by the fire, and you play chess, and she wins. And she tells you how the world was three hundred years ago: the sects that have vanished, the techniques nobody remembers, the names of mountains before they were renamed. Where things were buried.

It is more useful than any library. It is also, to your surprise, rather pleasant.]]
B.sd_ghost_3 = [[You find the groom's grave in the end. It took a month of asking. It is in a field now used for cabbages, at the edge of a village that did not exist three hundred years ago: a little stone, sunk almost to the ground, with the characters worn away.

His ghost is there. Sitting on the stone, among the cabbages. He is very old, as ghosts go, and very tired, thin as smoke.

He has been waiting just as long. Three hundred years, in a cabbage field, for a bride who never came. He looks up at you, and at the red chair on your back, and something comes into his face that you have no words for.]]
B.sd_ghost_4 = [[In the morning the red chair is gone. Whatever you chose, whatever came of it, it is over: the road is empty, the dew is on the grass, and there is no trace of it at all.

Except one. A single red thread, silk, very fine, is tied round your left wrist in a tight neat knot.

You did not tie it. You try to untie it, and it will not untie. You try to cut it, and the knife slides off. It is the red thread of the old stories, the one that ties those who are meant to meet.

It will not come off. Not that day, and not for a long time after.]]

-- Forty-Nine Days Underground
B.sd_grave_1 = [[The manual is very clear on this point: you must dig the hole yourself. With your own hands, with an ordinary spade. It is important, the manual says, without explaining why.

So you dig it. Seven feet deep, in a fallow field at the edge of a valley, in the soft dark earth. It takes all day. You cut a reed, a long hollow one, for breathing. You fill a jar with water.

Then you climb down into the hole and lie on your back at the bottom and look up at the square of sky.

Someone has to fill it in. That is the only problem. The only person here is a farmer, leaning on his hoe at the edge of the field, who has been watching you all day, and who clearly thinks you are mad.]]
B.sd_grave_2 = [[Somewhere around day twenty, in the dark, with the earth pressing on your chest and the reed whistling faintly as you breathe, you stop being afraid.

It does not happen all at once. You just notice, one day or night, that the fear has gone, and what is left is the earth.

Around day thirty the worms start talking. Or you start understanding them. You are not sure which. They talk about the weather, mostly, as it comes down through the soil: rain three feet up, frost two feet up, sun.

Around day forty the earth's own slow Qi begins to move through you. Not like a breath. Like a river through a cave: cold and dark and immensely patient, wearing you smooth.]]
B.sd_grave_3 = [[You dig out into a spring morning. It takes a long time; the earth has settled and grown roots, and when your hand finally breaks the surface it comes up through a mat of new grass and wild violets.

You climb out and stand in the field, blinking, filthy, in the green light.

The farmer's cottage is still there at the edge of the field. Someone else lives in it now: a young woman, hanging washing, who stares at you. The farmer, she tells you, carefully, from a distance, died of old age. Some years ago. Which means you were down there much, much longer than you counted.

Your skin smells of soil. And when you walk across the field, the grass leans toward you.]]

-- Old Huo
B.sd_huo_s1 = [[You smell it before you see it: smoke from a small fire in the forest, ash and something sweeter underneath, like burned honey and pine.

In a clearing, an old man squats over a fire that is far too small for the furnace sitting on it. A little bronze furnace, black with age, ticking in the heat. His right hand is scarred shiny all the way to the wrist, the skin tight and pink, and he turns the furnace with his left, carefully, a quarter turn at a time.

He does not look up when you step into the clearing.

"Sit, if you're sitting," says Old Huo. "If you're robbing me, do it quickly. The pill's nearly done and I don't want to start again."]]
B.sd_huo_s1l = [[You sit and watch him work. He does not say anything for a long time; he is counting under his breath, and adding things to the furnace from little paper twists, and listening to it.

"Every pill," he says at last, "is a small argument with heaven." He turns the furnace with his good hand. "You put three things in that hate each other. Fire herb, water herb, something dead. And you make them agree." He snorts. "Most of the time they don't. That's how I got this."

He waves the scarred hand at you. Then, unexpectedly, he shows you something: a combination of three herbs you would never in your life have thought to put together. He explains why it works. It is so simple you could kick yourself.]]
B.sd_huo_s1k = [[It is quick. He is old, and he does not fight back; he only looks at you, as you come at him, with an expression of great weariness.

The manual is in his pack. It is heavier than it looks, a thick bundle of stitched pages, and mostly smudged: forty years of ash and sweat and spilled tinctures, notes in the margins, notes on the notes. You sit by the fire and try to read it.

Behind you, on the little fire, the pill in the furnace cracks. You smell it go: sweet, then sour, then burned. It goes black.

Nobody will ever finish it now. Whatever it was going to be.]]
B.sd_huo_s2 = [[You find Old Huo again in the forest, at the same clearing. He is thinner. Much thinner. His skin has a faint green shine to it, like old bronze, the shine of a man who has tested too many of his own pills on himself.

He is sitting by the furnace without lighting it.

"Forty years of arguing with heaven," he says. He coughs, a long wet cough. "I think heaven's winning."

He is not asking for help. You can see that. He is far too proud to ask. But you can see too, in the way he looks at you and then away, that he would accept it.]]
B.sd_huo_s2_robbed = [[Old Huo is camped in the same clearing where you robbed him, sitting by the same little fire, as if he had been waiting for you all this time. Perhaps he has.

He looks up as you come in. He does not reach for a weapon.

"Took my herbs," he says. "Left the furnace." He snorts. "Amateur."

He does not seem angry. That is the strange part. He seems, if anything, curious. He leans forward and looks at you with sharp old eyes, and you can see the question in them before he asks it: what did you do with them? What did you make? Did it work?]]
B.sd_huo_s2c = [[You brew him a cure together. It takes all night, and most of your Qi.

He tells you what to do and you do it, with your good hands while his shake: this herb, that root, the fire higher, lower, a drop of your own blood, now. He shouts at you when you get it wrong. You get it wrong a great deal. The furnace rings and smokes and spits.

Near dawn, the pill comes out, black and bitter, and he swallows it, and lies back on the ground.

And the green leaves his skin, slowly, like a tide going out. He sits up, and swears at you, long and inventively, which is how you know it worked.

"Now I owe you," he says, appalled.]]
B.sd_huo_s3 = [[Old Huo has built one last furnace. You find it in the clearing, and you stare.

It is taller than he is. He has made it out of a temple bell, an old bronze one from a ruined shrine, turned upside down on a base of stones, with a firebox under it and a lid he has hammered out himself. It must have taken him all year.

"One pill," he says. He is standing beside it with his hands on his hips, very pleased with himself. "The one I've argued about my whole life. The one heaven never let me finish."

He looks at you. "I need a second pair of hands," he says. "And a fool brave enough to take it."]]
B.sd_huo_s3p = [[Nine nights, at the bell furnace, without sleeping. You feed the fire; he feeds the furnace; you both argue with heaven, out loud, in turn.

On the ninth night the furnace rings. Like the bell it used to be: one long, pure, deep note that goes out through the forest and up into the sky, and every bird for a li goes up with it. And something inside it settles.

Old Huo laughs until he coughs. He laughs lying on the ground with tears running into his ears.

"Agreed," he says, to the sky. "Finally."

He sits up and presses the recipe into your hands, the whole thing, forty years of it on one page. "Don't burn yours," he says.]]
B.sd_huo_rest = named(REST, "Old Huo")
B.sd_huo_wait = named(WAIT, "Old Huo")
return B
