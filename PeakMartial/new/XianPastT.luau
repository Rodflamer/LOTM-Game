-- XianPastT (part 76): what Xian says when you come back. Read by XianPast
local M = {}
M.MEM = {
	mf_rb_end = "\"It was the weather that I minded, after you,\" says Xian. \"I would find that I had said good morning to it.\" There's a bit of wind in that white place, where there's never been any. It's got its hat in its hand. \"You were very large,\" it says. \"I have made this one with a door that you can shut.\"",
	mf_rc_end = "There's a sign up. It's been painted on the white, and it's run out of room. NOBODY HERE KNOWS HOW, it says. \"I thought that you would like it,\" says Xian. It's got a pan on. \"I tell them all that, now, when they come in. It has been a great relief. I had always been afraid that they would find out.\"",
	mf_rd_end = "\"I have brought you a handkerchief,\" says Xian. It holds it out. \"Last time I gave you a great deal, and you put it all down by a wall, and went up in your socks. I have been thinking what one gives to a person like that.\" It's a good big one. It's got a plum on the corner. \"You need not take the rest,\" it says.",
	mf_re_end = "Xian's got a lunch there, in a cloth, for two. \"You said that you would be a minute,\" it says. It isn't cross. It's looking at you as if it wanted to be sure that you were really stood there. \"I do not know if you are ready. I have decided not to ask.\" It's cut the crusts off yours. \"Would you like to go now?\" says Xian.",
	mn_wt_strong = "\"I dropped you, the time before,\" says Xian, \"and you went about for the rest of that life getting underneath people.\" It's looking at the floor. It's laid something on it. It's a mattress. \"I have been told that it helps,\" says Xian, \"to have a face to look at. I shall be at the edge. I shall wave.\"",
	mn_wt_home = "\"You had a hall,\" says Xian. \"There was a lampshade.\" It's put up a hook, in all that white. There's a coat on it. \"I did not see it, the first time. I took you out from under it, and I never looked.\" It holds out the sleeve for you. \"I have left the light on,\" it says, \"at the other end.\"",
	mn_wt_why = "\"There is another column,\" says Xian. It shows you. It's got the page with it. Would you like to? it says, at the top, in your writing, very small. \"I am obliged to ask, now. It is quite right.\" It clears its throat. It's got its pen ready, and its hand's not steady. \"You can say no,\" it says. \"It is a long way down.\"",
	mn_wt_count = "\"One,\" says Xian. It's got a finger out, and it's pointing at you. It points at itself. \"Two.\" It looks round at the white. It does it all over again, from the beginning, to be sure. \"All there,\" says Xian. \"I did not count, the first time. You were by yourself in the whole of that sky. I have thought about it since.\"",
	mn_wt_none = "\"What do you want?\" says Xian. \"I have to ask. It is the first question.\" And then it puts its pen down. \"You never told me, last time,\" it says. \"I had the box all ready. We went the whole way round the world, and I never filled it in.\" It's drawn a road in it. It goes round behind a hill. \"I do hope that you still do not know,\" says Xian.",
	mf_yb_end = "\"You told her, last time,\" says Xian. \"It was nine words.\" It's laying a table, on the white, and there are a great many places. \"I had always thought that it was kinder not to say.\" It stops, with a fork. \"I have some things that I must tell you, presently,\" it says. \"I am only getting up to it.\"",
	mf_yc_end = "\"You had something behind your teeth, last time,\" says Xian, \"for nineteen years. And so had she.\" It looks at you. It looks away. \"I expect that you have noticed that I have, too,\" says Xian. \"I do not mind if you know. I should only like us both to go on having ham.\"",
	mf_yd_end = "\"You waited on a step, last time,\" says Xian, \"for an afternoon.\" It's got chalk on its sleeves. There's a face, on the white, and it's yours; and there's another, and another, going off as far as you can see. \"I was afraid that I should lose it,\" it says. \"The first ones are very like.\"",
	mf_ye_end = "\"I had a letter from you, last time,\" says Xian. \"I had several. You were very well. You had a goose.\" It has got them there, in a ribbon. It turns one over. \"I did write on the backs,\" it says. \"I do not think that you can have got to them.\"",
	mf_ib_end = "\"You wrote four letters, last time,\" says Xian, \"and there was a queue up a mountain.\" It has got a goat's bell. It rings it. \"I am told that I should ask how long you can stop,\" it says. It looks at the white, all the way along. \"I have put out some chairs. I did not know how many.\"",
	mf_ic_end = "\"You sat in a gate, last time,\" says Xian, \"for thirty years, and you told everybody why.\" It thinks about that. \"I have often been asked for the reason. I had not known that one could simply give it to them.\" It clears its throat. \"There is soup,\" it says.",
	mf_id_end = "\"It is still going on,\" says Xian. \"Your enquiry. They have got to the letter G.\" It has got a sheet of paper, and it's holding it so that you can't see. \"They wrote to ask if I would come and be a witness,\" it says. \"I have put Thursday.\"",
	mf_ie_end = "\"You had a beard, last time,\" says Xian. \"It hooked on.\" It isn't smiling. It's got a spoon, only the one, and it's been rubbing it on its sleeve. \"It did ask you to go on not saying,\" it says. \"I do not think that it can have meant for so long.\"",
	mf_nb_end = "\"You went home, last time,\" says Xian, \"and then you went back.\" It's got a scrubbing brush. \"She has asked me to say that the corners are holding up.\" It looks at the white all round it, where there aren't any corners. \"I have done these,\" says Xian. \"I had to guess.\"",
	mf_nc_end = "\"You had a table, last time,\" says Xian. \"It went round a bend.\" There's a place laid, on the white, with nothing under it. There's a spoon. \"I did not like to sit down until you came,\" it says. \"It is only that I do not know what I would lean on.\"",
	mf_nd_end = "\"You signed for it,\" says Xian, \"and it was all made straight. And then there was a cellar.\" It opens its hand, and there's a marble. It puts it down on the white; and you both of you watch. It goes a very little to the left. \"There,\" Xian whispers. \"I have never told them.\"",
	mf_ne_end = "\"You ran for three years,\" says Xian, \"with the whole world behind you, and it only wanted to give you your clock.\" It's got the clock. It's got a dent. \"It is still following you,\" says Xian. \"I have told it that it may. It is sitting on my foot.\"",
	mf_kb_end = "\"You used to go down and sit with it, last time,\" says Xian, \"on a Tuesday.\" It's got a cushion under its arm. \"It still has you. You are next to the dog.\" It thinks. \"You were telling it about a drain,\" says Xian. \"It was a very good drain.\"",
	mf_kc_end = "\"There is a cupboard,\" says Xian. It's pointing. There's nothing there but white. \"I kept my bit. From last time. I have never told anybody that I was allowed one.\" It opens something, and it's dark in there, and there's a mop. \"Shove up,\" says somebody.",
	mf_kd_end = "\"You said a minute, last time,\" says Xian, \"and it was eleven years.\" It's holding a small clock with a hen on it. \"You did go back. I have told it that you would, this time, too.\" It winds the hen. \"I did not say when,\" it says. \"I have learnt that.\"",
	mf_ke_end = "\"There was a postcard,\" says Xian. It's black, and there's no picture. It holds it up to your ear. There's a great deal of wind; and there's somebody a long way off, laughing, and a bucket goes clank. \"It says that they have got the hang of it,\" says Xian.",
	mf_eb_end = "\"You told them that there was somebody in,\" says Xian, \"last time, and there was nobody. And then you let them see, and after that there was.\" It's holding a can of oil. It's got it by the wrong end. \"I had a Tuesday,\" says Xian. \"I trimmed it on the slant.\"",
	mf_ec_end = "\"You had a coat, last time,\" says Xian, \"and it was worn so long that it had learnt the way.\" It does up your top button, and it stops, and it undoes it again. \"I shall call you by your name,\" it says. \"I will do it quite often. You must not mind.\"",
	mf_ed_end = "\"There was an office,\" says Xian. It's got a leaflet. It's folded it into a boat. \"You used to go in and ask a coat what it thought. I was under the chair. I did say. I said, what do you think.\" It sighs. \"You were very cross with me.\"",
	mf_ee_end = "\"You said that they had gone out,\" says Xian, \"and that they might be anybody.\" It gets up, and it gives you its chair. \"I do not suppose for one moment that it is you,\" it says. It's looking at you sideways. \"Might be,\" says Xian.",
	mf_tc_end = "\"You gave it to somebody good,\" says Xian, \"last time. She caught everything.\" It's got a plate. It holds it out, at arm's length, and it looks at you, and it lets go. You both listen to it. \"There,\" says Xian. \"I have been wanting to do that.\"",
	mf_ts_end = "\"There was a chair,\" says Xian, \"and you cut it up so small that everybody had some. I had some.\" It feels in its hatband. \"I expect that it is still there. I find that I lean, about dinner-time. I do not know what against.\"",
	mf_tl_end = "\"You burnt it,\" says Xian, \"and nothing held the world up, and it stayed.\" It's looking at the floor as if it had been introduced to it. \"I had always told people that it would not. I have had to write some letters.\"",
	mf_tr_end = "\"You went round,\" says Xian. \"A hundred and twelve doors, forty-one times. You used to say, how has it been.\" It sits down across from you. It doesn't say anything else. It looks at the shelf; and it gives you time.",
	mf_sw_end = "\"You put to sea in a bath,\" says Xian, \"last time, with two thousand people, and a cow.\" It's standing with its feet rather far apart. \"I was only ill for the first eleven years. I should like you to know that I would do it again. I would bring a bucket.\"",
	mf_sh_end = "\"You lit a candle,\" says Xian, \"every night, for thirty-eight years, and you did not know if there was anybody. I was four miles off. I had one too. I could not say so. It was against the rules.\" It looks at its hands. \"There was,\" it says.",
	mf_st_end = "\"You had a town, last time,\" says Xian, \"and it walked. You were in front, as you were the slowest. I have been trying to explain it to people.\" It does one step, and has a rest. \"They ask me where it was,\" says Xian.",
	mf_sl_end = "\"You were first,\" says Xian, \"last time.\" It's got a boot under its arm. You don't know whose it is. \"I am not cross. I have only come to walk next to you, before you get going. I find that it is easier from the start.\"",
	mf_lj_end = "\"You knitted it into jumpers,\" says Xian. \"Everybody who ever was. And then you gave yours to a girl who had only come to ask the way.\" It's got one sock on. It doesn't seem to have noticed. \"I kept mine,\" it says. \"I hope that was allowed.\"",
	mf_lo_end = "\"You were very kind,\" says Xian, \"last time. It is on a plate.\" It's looking at your hands. \"You had a pair of scissors. I should like it if, this time, you were a little less careful with things.\"",
	mf_ll_end = "\"You had a man to stay,\" says Xian. \"He mended your chair. I have looked at a great many wars, and I had not known that they could be stopped with stuffing.\" It thinks. \"I should like a hook,\" says Xian. \"When we get to where there are hooks.\"",
	mf_ls_end = "\"You rang a bell,\" says Xian, \"and they put you on an island, and you did it with a spoon.\" It puts out one finger, and it taps on whatever's nearest, six times. It's not very even. \"I have been practising,\" it says.",
	mf_ws_end = "\"You held a wall, last time,\" says Xian. \"It was mostly bath. You held it for forty-four years against people who had brought you a cake. I was a baker. I have never been so happy, and I should be obliged if you did not tell anyone.\"",
	mf_wl_end = "\"You took nine thousand left boots,\" says Xian, \"and then you gave them back. One at a time. I sat on the barrow. I have thought about it since, and I believe that anybody can do the first part.\"",
	mf_wn_end = "\"You said that it was only the one town,\" says Xian. It's got its sleeve pulled down, over something that's written there. \"I am not going to say how many. I should just like you to notice, this time, when somebody asks you to come.\"",
	mf_wi_end = "\"You sat behind a door,\" says Xian, \"for seventy-two years, and I told you what day it was. I got quite good at hair.\" It looks at yours. \"It is Monday,\" it says. \"In case you had been wondering.\"",
	mf_gh_end = "\"You wore a grey coat, last time,\" says Xian, \"and you sat in a chair, and felt every stubbed toe in the world. I was in there with you. I still have a bruise that belongs to a man in the salt towns.\"",
	mf_gr_end = "\"You had a desk,\" says Xian. It's not looking at you. \"It got the sun. There was a book, with a column for how hard. I should like you to know that I have hidden all the pins.\"",
	mf_ga_end = "\"You carried him out,\" says Xian. \"All that way, in the dark, with nine hundred people asking you nicely to stop. I never told you what I thought of it. I thought a good deal of it.\"",
	mf_gs_end = "\"You sat down in a road,\" says Xian. \"It was raining. Nine thousand people sat down after you. I have seen empires end, and that is the only one that I ever saw do it so as to have a rest.\"",
	a33_end_tend = "\"You kept the door,\" says Xian. \"I went by it, some evenings, after you had stopped being the one inside. Somebody has kept it since. They still put twigs in the jug.\"",
	a33_end_ascend = "\"You went up,\" says Xian. \"It was very well done. There was a lamp in that window every night, until there was nobody left who knew what it was for.\"",
	a33_end_layd = "\"You put it all down, and you let me go,\" says Xian. \"I had a shadow. I had knees. I had eleven years of plums. I came back to this because somebody ought to be here when you came in.\"",
	a33_end_seek = "\"I never did hear where you got to,\" says Xian. \"I had one postcard. It was of a staircase.\"",
	wreck = "\"You ended it,\" says Xian. It says it as you'd mention the weather. \"I was there for that. I do not think that we will talk about it before you have sat down.\"",
	pow = "\"You had everything,\" says Xian. \"It bowed when you went by. I used to wonder if you had noticed that nobody ever came round.\"",
	uni = "\"You had more than one blood in you, and you got them to eat at the same table,\" says Xian. \"I have told people about that. I told a rock about it.\"",
	wl = "\"You wanted something so hard that the world moved over,\" says Xian. \"There is still a dent.\"",
	dm = "\"There were red lanterns,\" says Xian. \"I have gone off red lanterns.\"",
	dr = "\"It rained in here, the whole of the time that you were a dragon,\" says Xian. \"I did not mention it. I bought a bucket.\"",
	ph = "\"I have had to repaint,\" says Xian. \"You were on fire for quite a lot of it, last time. It was cheerful. I am not complaining.\"",
	tg = "\"You asked everyone for something true,\" says Xian, \"and I sat here and worked out what I would have said. I had it all ready. You never came by.\"",
	fo = "\"I am fairly sure that it is you,\" says Xian. It looks at you from one side, and then from the other. \"Last time, I was fairly sure on eleven occasions, and I was right about two.\"",
	bt = "\"You had a very good nose, last time,\" says Xian. \"I hope that you will not miss it.\"",
	hm = "\"I could hear your bell from here,\" says Xian. \"I used to set my day by it, and I do not have days.\"",
	ar = "\"I went to look at your stairs,\" says Xian. \"I went up all of them. I did not need to. It seemed polite.\"",
	wv = "\"You left a piece of thread behind,\" says Xian. \"I have been keeping it in a cup.\"",
	hy = "\"There were two of you in there, last time,\" says Xian. \"I never knew which one to look at.\"",
	nn = "\"You had no path at all, and you went further than most of the people who had one,\" says Xian. \"It has annoyed me ever since.\"",
	far1 = "\"You did not get very far,\" says Xian. \"I do not say it to be unkind. You had hardly found out which end of the road was which.\"",
	far2 = "\"You stopped in the middle,\" says Xian. \"I had got quite interested.\"",
	far3 = "\"You got as far as the Throne, and past it,\" says Xian. \"And then you went off and left it. I have had to imagine the rest. I am not good at it.\"",
	dead1 = "It looks at its hands. \"I have to say this,\" it says. \"{D} did not get another evening after they met you. It has come round again, so {d} is down there now, having breakfast. I thought that you ought to know that I know.\"",
	dead2 = "\"There were some people who met you,\" it says, \"and then there were not. {D}, and {n} more. They are all down there again. I should be careful what you do with that.\"",
	mercy = "\"And you let people off,\" it says. \"You were always doing it. I kept count, for a while, and then I ran out of things to count on.\"",
	path = "It has a look at what you've picked. \"That is a different coat from the last one,\" it says. \"You will reach for things that you have not got. It wears off.\"",
	same = "It has a look at what you've picked. \"The same again,\" it says. \"I had wondered. People do go back to a road, if there was a bend in it that they did not like.\"",
	hard = "\"It still does not like you, I am afraid,\" it says, and nods at the floor. \"I did ask. It has a very long memory, for something with no head.\"",
}
-- { title, text, choices = { title, what comes of it, karma } }. {m} is what Xian remembers. The first of a kind also lets you ask how it works
M.WHITE = {
friend1 = { "Somebody Has Ironed It", [[It's white. You know where you are before you've got your eyes open; there's no smell to it.

"Oh, good," says Xian. "It is you."

It's got up. It had been sitting down, so it must have been here for a time. It's holding something over one arm, and it holds that out. It's your grey hoodie, and it has been ironed. There's a crease all down both sleeves.

"I did not know if one did," it says. "I had nobody to ask."

{m}

You put it on. It's still warm. It comes to you that you've got the hands that you came with, thirty-five years old, with the scar from the tin; and that someone's been standing about in an empty room for you, for however long it takes for a whole world to go round.

"They will be glad of you, down there," says Xian. "They will not know why."]], {
	{ "\"Did you miss me?\"", "\"I noticed that you were not here,\" says Xian. \"I noticed it a good deal.\"", 1 }, { "Tell it that it's done the creases beautifully", "It goes slightly pink. You didn't know that white could.", 2 } } },
friend2 = { "A Second Chair", [[There's a chair.

There's never been a chair. There's never been anything, it's the whole point of the place. It's a kitchen one, and a bit low, and Xian's standing next to it with one hand on the back, like somebody in an old photograph.

"I had it from a woman in Riverbend," it says. "She was throwing it out. I said that I was expecting somebody."

{m}

So you sit down. One of the legs is short. You rock on it, to and fro, and it knocks, and it's the only noise there is.

"It is all going round again," says Xian. "I looked. There is a dog on the Stonegate road that has been sitting at the milestone since Tuesday. Nobody can get it to come in. It is a very stupid sort of dog. I should think that it is early."]], {
	{ "Fold up a bit of paper and put it under the leg", "It stops knocking. Xian gets down on the floor to see how you did it.", 2 }, { "\"What's the dog called?\"", "\"I do not know,\" says Xian. \"I believe that it is waiting for you to say.\"", 1 } } },
friend3 = { "The Usual", [["The usual?" says Xian.

It has been practising that. You can tell. It's got a cloth over its shoulder, and it's leaning on nothing, at about the height of a counter; and when you laugh it stands up very straight, and looks as pleased as anything.

{m}

There isn't a usual, of course. There's nothing in the cupboard. There's no cupboard. But you stop and talk for a bit, all the same, the way that you do in a shop where they know you. You ask if it's been busy. It says that there was somebody in on the Thursday, who had cried, and somebody who'd wanted to know where the manager was.

"I told them about you," says Xian. "I said that it can be done several times. They did not find it as comforting as I had hoped."]], {
	{ "Leave it a tip", "You've got a button. It puts it in a pocket that wasn't there before, and pats it.", 2 }, { "\"Tell them that it's worth it.\"", "\"Is it?\" says Xian. You think about it properly. You say that it is, mostly, in the mornings.", 1 } } },
known1 = { "You Came Back", [["You came back," says Xian. "They do not always."

It's the white again. You've got your own hands on, and your own knees, and the grey hoodie, which has been folded up and put beside you by somebody who isn't used to folding. You feel like a person who's got off the train, and it's the same station.

"How long was I gone?" you say.

"You were not gone. You were there, and then you were not there, and it is now." Xian thinks it over. "I may have hung about," it says.

{m}

"It has gone round," it says. "All of it. That is what it does. So it will be the same hill down there, and very nearly the same people, and there will be a good many of them who look at you a second time, and then go on with what they were doing."]], {
	{ "\"Is it always the same?\"", "\"It is always the same road,\" says Xian. \"I have not yet seen anybody walk down it twice.\"", 0 }, { "Check that you've got both your feet", "Two. You give them a wiggle. You'd never thought that you would be so glad to see them.", 1 } } },
known2 = { "In the Middle of a Sentence", [["...and I said that it could not possibly be a goose," says Xian; and then it sees that it's you. "Oh. You were not here for the first part."

There's nobody else. You look. It seems that it had been telling it to the place where you generally are.

{m}

"I do talk to it, a little," Xian says. "Between times. It does not matter to it that you are down there. One gets into the way of leaving gaps." It leaves one. "You have generally said something by now," it says.

You ask what it was, then, if it wasn't a goose.

"It was the goose's wife," says Xian. "I am told that this is different."]], {
	{ "Ask to have it from the beginning", "It takes an hour, and there's a voice for each of the geese.", 2 }, { "\"I'd better be getting on.\"", "\"Yes,\" says Xian. \"I have the rest of it for next time, then.\" It looks quite pleased to have something to keep.", 0 } } },
known3 = { "Mind the Step", [["Mind the step," says Xian.

You've fallen over it already. There wasn't one before. You sit up, and there it is, all by itself, white, on the white; it doesn't go up to anything.

"I thought that it would help," says Xian. "People seem to like to know that they have come in."

{m}

You sit on it, the both of you. It's a good height for that. It's what steps are really for, you've always thought. You look out at all the nothing there is, and it's rather like the sea.

"I had thought of a mat, next," says Xian.]], {
	{ "\"Put WELCOME on it.\"", "\"Welcome to what?\" says Xian. You say that nobody ever asks. It's going to think about that.", 1 }, { "Sit there for as long as you can", "It's a fair while. When you get up you've got a white behind.", 0 } } },
hate1 = { "It Does Not Get Up", [[Xian doesn't get up.

It's sitting a long way off, with its back to you, and its arms round its knees. Your hoodie's on the floor. Nobody has folded that.

"I know who it is," it says. "I would have known the feet."

{m}

You start to say something. You had it all worked out, on the way here; it was quite good.

"No," says Xian. "I am not cross. I have looked for it, and I do not think that I know how. I opened a door for you, that is all, and I stood here, and I heard what came of it. I could hear all of it. I had not thought about that, when I took the job."

It does turn round, then. It would've been easier if it hadn't.

"They have come round again," it says. "They will not know you. There was a woman this morning who got up, and went and put a second bolt on her door, and stood there with the hammer. She could not think why. I could have told her."]], {
	{ "\"I'm sorry.\"", "\"It is not me that you want,\" says Xian. \"It is a woman with a hammer.\"", 4 }, { "\"They'd have done the same to me.\"", "\"Some of them,\" says Xian. \"I made a list. It is shorter than you would think.\"", -3 }, { "Don't say anything. Pick up the hoodie", "It's cold. You put it on by yourself, and get an arm stuck, and nobody helps.", 0 } } },
hate2 = { "A Line on the Floor", [[There's a line on the floor. It's been done with chalk. You're on one side of that, and Xian's on the other.

"Would you mind?" it says. "I thought it best."

You say what is it for.

"I do not know if it does anything. I saw a man do it, in a village. He had heard that you were coming. He went all the way round the house." It looks down at the chalk. "He got as far as the pigs," it says.

{m}

It's a thin little line. You could rub it out with one shoe. You both know that; you can see Xian knowing it, and standing there with a bit of chalk in its hand regardless, about as frightening as a teaspoon.

"The door is on your side," it says. "I did make sure of that."]], {
	{ "Stay behind the line", "You go all the way round to the door with your heels against the edge of nothing. Xian watches your shoes. It breathes out.", 4 }, { "Step over it", "Nothing happens. It's only chalk. Xian moves back, one pace, and says, \"Yes. That is what he said that you would do.\"", -4 } } },
hate3 = { "Next, Please", [["Next, please," says Xian, without looking up.

There isn't any queue. It's got a desk, and it's writing. It finishes the line, and it blots it, and only then does it see that nobody else has come in.

"Name?" it says.

"You know my name."

"Yes," says Xian. "I have it written down here a number of times. I thought that this time we might do it as if I did not. I thought that it might be restful."

{m}

It gives you a form. There's a box on it for what you'd like to be, and a box for what you've been; and that one goes over on to the back, and then there's another sheet pinned to it.]], {
	{ "Fill it in truthfully", "It takes both sheets, and you have to ask for more. Xian sharpens your pencil for you, about halfway. It doesn't say anything.", 5 }, { "Write \"not applicable\"", "Xian reads that. It gets out a stamp, and it looks at the stamp for a while, and puts it away again.", -3 } } },
fear1 = { "Very Quiet Indeed", [[It's white, and it goes on being white, a good deal harder than it needs to. It's like a room where they've all stopped talking.

Xian's there. It's standing up. It's got its hands where you can see them.

"Hello," it says. "Did you have a good... was it all right?"

{m}

You ask what the matter is. You can hear something. It's very low, it's under the floor, and it's going on and on, like a fridge.

"That is the world," Xian says. "It heard you come in. I believe that it is trying to hold still." It's whispering, you notice. "It has put everything back. It did it all by itself. There was a hill that you did not like, and it has moved it. I told it that you would not mind about the hill."

The noise stops, for a second, to hear what you'll say.

"You will not have any trouble," says Xian. "I do not think that there is anyone down there who would dare."]], {
	{ "\"I don't mind about the hill.\"", "It lets its breath go. It goes on for about a minute. Somewhere a long way below, very quietly, a hill gets put back.", 4 }, { "\"Good.\"", "It's only one word. You feel the whole floor nod.", -5 }, { "Sit down, slowly, so as not to startle it", "You get right down, with your legs crossed. You put your hand flat on the white. It's shaking. You leave it there until it isn't.", 5 } } },
fear2 = { "It Has Tidied", [["It has tidied," says Xian. "I should say something nice about that, if I were you."

You look down. You can see through the floor, a bit, this time. It's all there, a long way under your feet: the river, and the stairs, and the forest. It's extremely neat. Somebody's combed the forest. All of the roads have been turned round so that they go wherever you'd be going.

{m}

"There were some wolves," Xian says. "It has spoken to the wolves."

There's a gust of wind going along down there with its head lowered, close in to the wall, like a boy who's late for school. It gets to about underneath you, and it stops, and it goes round the other way.]], {
	{ "\"It's lovely. Tell it that it's lovely.\"", "The sun comes out, down there. It comes out all at once, on everything, like somebody dropping a tray.", 4 }, { "\"Put the wolves back how they were.\"", "\"It would like to know if this is a trick,\" says Xian. You say that it isn't. After a time you hear one, trying it out, not very loud.", 5 }, { "Say nothing, and see what it does", "It does the forest again, with a parting on the other side.", -4 } } },
fear3 = { "Nobody Else Would Come In", [[Xian's by itself. It's holding a very small bunch of flowers, and it's holding it as if it might be asked to explain it.

"These are from the world," it says. "It did not like to come in."

They're daisies, chiefly. They've been picked in a hurry, and there's a beetle.

{m}

"I have said to it that you are only a person," says Xian. "I have said that you were in a bad temper, and that you had been up for a long time. It listened. It is a very good listener now. But it says to me, yes, and which day will it be again?" It looks at the daisies. "I did not have an answer to that. I thought I would ask you."]], {
	{ "\"It won't be any day.\"", "\"I will tell it so,\" says Xian. \"It will not believe me, you know. It will have to watch you not doing it, for about a thousand years.\"", 6 }, { "\"I haven't decided.\"", "Xian nods. It doesn't pass that on. It says that it has got something in its eye.", -6 }, { "Put the beetle somewhere safe", "There isn't anywhere. In the end it goes in your pocket. A long way down, something sees you do that.", 5 } } },
-- after Nirvana. The world has nothing to remember you by: only Xian does
nv_friend = { "It Has Made You Another", [[There isn't any white. It's only dark, and then there's a bit of a smell of burning, and the bit of a smell is you.

"Hold still," says somebody. "I am nearly at the elbow."

It's Xian, and it's got a dustpan. It's going round and round, with a small brush, and it's been doing it for years. There's an arm. There's most of a face. When it's got the last of you it sits back, and has a look, and leans over, and moves your nose.

{m}

"I had to do the clothes from memory," it says. It's a grey hoodie. One sleeve's longer than the other, and it's got two hoods. "It all burned. Everything did. You were on the wheel, you see, like everybody, and it would have brought you round again, and they would have half known you. The fire took you off that. There was a place where you went, and the world has closed up over it, as water does."

It looks at you, rather anxiously.

"They were so fond of you," it says. "They have not the least idea who you are."]], {
	{ "\"You know who I am.\"", "\"Yes,\" says Xian. \"There is only me now. I shall have to be careful with it.\"", 3 }, { "Put up both of the hoods", "You look a complete fool. Xian says that it was going for that.", 2 } } },
nv_known = { "Hardly Any of You", [["There is hardly any of you," says Xian. "I had expected more. I brought a bucket."

You try to sit up, and you go everywhere. It's got to start again. It's very patient about it. You're ash, and you're being put into a heap, and after a time the heap has got opinions.

{m}

"Now that is a thing that I remember," Xian says, "and there is nobody else who does. You ought to understand that before you go down. When people die here, they go round, and come up again somewhere, and there is a sort of a hollow in the bed where they were. Dogs know it. Roads know it. You have not got one. You did it all, you were there, and it has been ironed flat." It dusts its hands. "It must be very light," it says.

You think about it. It is, rather. It's like putting your hand in your pocket for your keys, and there's no pocket.]], {
	{ "\"So I can be anybody.\"", "\"You can be anybody,\" says Xian. \"They do say it as though it were good news.\"", 1 }, { "Ask it to say your name", "It says it. It's the only place that it's kept, now. You get it to say it once more, so that you'll have it to go on with.", 2 } } },
nv_hate = { "Clean", [["I did wonder whether to sweep you up," says Xian.

It's got the brush. You're lying on the dark, all over the place; and it's standing there, with its head bent, and it hasn't started.

"It would not have been anything I did," it says. "I would only have been slow. There is a draught."

{m}

And it does start. It does the edges first. It's as careful with you as with anybody, and it goes back for a bit that had got away, and you can't say anything, as it hasn't done the mouth.

"There is nobody who remembers," it says. "I would like you to know that. They have not got a bolt on the door. They have not got a bad feeling. You burned it all, and that was the only copy; it is as if you had never laid a hand on one of them. I am the only one who has got it." It does the mouth. "I am not going to tell them," it says. "I just think that it ought to be somewhere."]], {
	{ "\"Keep it, then. Keep all of it.\"", "\"I was going to,\" says Xian. But it's looking at you in a different sort of way, as if you'd turned out to have a back.", 5 }, { "\"So I got away with it.\"", "\"Yes,\" says Xian. \"That is what it is called.\" It puts the brush down. It takes it some time to find where the brush goes.", -5 } } },
nv_fear = { "It Cannot Think What It Is Frightened Of", [[You come together all at once, like a crowd round an accident.

"Oh," says Xian. "I had not begun."

It's got a brush, and a pan, and it's a good way off from you. There's nothing else at all. There's only that hum, very low, a long way down.

{m}

"It does not know you," says Xian. "I want to say that first. You went into the fire, and you came out of everybody's head. It could not tell you what you did. It has got a hole there with the edges all burned, and it goes round it, and round it, like someone with a tooth." It listens. "It cannot think what it is frightened of. It has got up in the night to check on the seas. It keeps counting the people. It gets to the end, and they are all there, and then it starts again."

It isn't going to do you any harm. It'll be as good as gold. You'll never even hear it say what it's sorry for.]], {
	{ "Hum back", "It takes you a while to find the note. The two of you hold it. Then, down there, somebody turns over, and goes off to sleep.", 5 }, { "\"Let it wonder.\"", "Xian doesn't answer that. It counts something on its fingers. You think that it's caught the habit.", -5 } } },
nv_more1 = { "It Knows How You Go", [[It has got quicker at it. You've hardly had the time to be sorry for yourself, and there's an ear on.

"I know how you go, now," says Xian. "Last time I had the knees on back to front, and I did not like to say."

{m}

It hums while it works. You lie there, being put together, and you try to think of a thing that you're quite certain of. There was a door, and some soup. There was somebody laughing in another room.

"Whose was that?" you say.

"I have got it written down," says Xian. "I could tell you. But I have noticed that you do better when you go and find somebody new to be laughing." It gives your head a quarter turn. "There. That is on."]], {
	{ "\"Don't tell me.\"", "It turns that page over, and puts a stone on it.", 2 }, { "\"Tell me one.\"", "It tells you one. It's about a hat. You laugh until some of you comes off, and it has to get the brush.", 2 } } },
nv_more2 = { "The Same Spark", [["There is always the one bit," says Xian. "I had thought that you would like to see it."

You haven't got eyes yet. It holds it up to where they'd be. It's about as big as a lentil, and it's orange, and it's not doing anything very much. It's just alight.

"Everything else is different, every time," it says. "It is new ash. I do not know where it comes from. But I go through it, with my fingers, and there is that, and it is always hot. I burned myself on it the first time. I have not looked for it in anybody else. I do not like to, in case they have not got one."

{m}

It puts it back in, more or less where your chest is going to go. It pats you down on top of it, like somebody planting a bean.]], {
	{ "\"Everybody's got one.\"", "\"Do you think so?\" says Xian. It looks down, at where its own would be. It doesn't say anything else for quite some time.", 4 }, { "Feel about for it", "It's there. It's just to the left. You'd always thought that that was indigestion.", 1 } } },
}
M.WHEEL = [["It goes round," says Xian. "I am sorry. I ought to have a drawing."

It gets down and does you one with its finger. It's a circle, on the white, in white. You both look at that for a time.

"Here is where you came in. Here is where you stopped. And the world went on without you, as they do, and it got old, and it lay down, and here it is getting up." The finger's come back to where it started. "So it is the same mountains. It is mostly the same people. They have the same knees. They do not remember; it would be too much for them, they have only got small heads. But it leaves a sort of mark. If somebody was good to them they will save that person a seat, and be cross if you ask them why. And if somebody was not, they will get up in the night and see to the lock."

"And you?" you say.

"I do not go round. I am the bit that it goes round on." It thinks about how that sounds. "It is not as grand as you would think," it says. "It is chiefly standing still."]]
M.DOORS = {
	reborn = [["You know all this," says Xian. "I will say it again, in case.

"Ask where you are. Ask what is down a road before you go along it. You may have been down it before, but they have moved things. And do not go up to people and tell them that you knew them. I have seen it done. There was a man who told a baker what her last words had been."

It looks you over. It does up your zip.

"They were the same questions as before, I know," it says. "I have only got the one lot. I do listen, though. I have been hoping that somebody would give me different answers.

"And it is the same door," it says. "I did have a man look at it."

"What did he say?"

You both look down.

"He said that it was never a very good door," says Xian.

The floor opens.]],
	nirvana = [["I am supposed to tell you about the people," says Xian. "You had better hear it as if it was the first time. It is, for them."

"They will understand you, when you speak. You will look at somebody whom you sat up with for a year, and they will ask if you are lost. So you are to say yes. Do you see? You are to say yes, and ask them the way. It is much the best way to begin. It is how you began the last time."

It's holding on to your sleeve, the long one. It seems to have forgotten about that.

"That is all of my questions, and then there is the door," it says. "It has not burned. I had rather hoped that it might, and then we could have got a new one."

You look down.

"No," says Xian. "It was never a very good door."

The floor opens.]],
}
-- the fall, as the world sees you coming
M.FALLS = {
	friend = [[You'd forgotten how cold it is. You'd remembered the sock.

And then the clouds come open; and you'd been ready to scream, you'd got the breath for it, and you find that you're just looking. There's the river. There's the white slab in the north, on its plateau, holding its one note. There are the stairs, and the smoke, and the red crack in the land, and that forest with the moon on it. You know what's round the back of that hill. There's a wall there that's out of the wind.

It has seen you.

You feel it take hold, behind the breastbone. It was a hook, the first time. It's more like a hand now. It's got you by the front of your hoodie, and it's pulling as you'd pull somebody in at a door, out of the rain; and there's a bit of warm air that's come up a very long way to get under you, and it smells of bread.

There are dots, on the roads. One of them has stopped. It's got its hand up to its eyes.]],
	known = [[It's an enormous sky, and you're in the middle of it again, with no socks on.

You scream for a while. You'd thought that you might not. It seems it's got nothing to do with whether you've been here before.

Then the clouds tear. It's all there. The mountains go off, blue, and then grey; there's a river as wide as a city, and one white slab standing on its end up in the north, with the same low note coming off it. They've got a new road. There's a wood that was a field, or it's the other way about. It's like going by your old school on a bus.

And it looks up. You can feel it do that. It gets hold of you, there, just behind the breastbone, and it stops; and it gives you a bit of a shake, as you'd rattle a box, to see if it's what you think it is.

Then it pulls.]],
	hate = [[The clouds don't open. You go through them. They're full of ice, and it isn't falling, it's been thrown.

You come out underneath with your eyes streaming, and there it is. There's the slab in the north. There's the river. And as you look, there's a light goes out, in a town by a mountain. Then the one next to that does. It goes right along the valley, window by window, ahead of you, like somebody drawing a curtain. There's a forest that turns over all its leaves, so that you've only got the backs.

It remembers. They don't, all those dots on the roads, running for the hedges with their aprons over their heads; they'll tell each other tonight that it was the weather. But there's something under them that's got every one of their names, and it knows yours.

It takes hold of you behind the breastbone. It would really rather not. It pulls you in the way that you'd pull out a splinter.]],
	fear = [[There isn't any wind.

You're falling, there's no doubt about that, your hair's all on end. But it's stopped roaring. It's drawn off to both sides, to let you by, and it's gone quiet; and the clouds roll back before you've got to them, a long way back, further than they need to.

And there's the world, with its face up.

It's very clean. It's all so still. There's a river as wide as a city, and it's slowed down. There's a flock of birds that's sat on the air, not flapping, waiting for you to go past. That one low note that comes from the north has always been there, you'd have said that nothing could stop it, and it's holding its breath.

It doesn't get hold of you, this time. It puts something under you. It's like a hand held out flat, for a wasp to walk on to; and it's doing it so slowly, and so very carefully, and it's shaking.]],
	nirvana = [[It's an enormous sky, and there's not one thing in it that knows you.

You hadn't expected to mind. You're going past a cloud, and you nearly say hello. You had a whole summer, once, with that river there, the wide one. There's a town with smoke coming off it, and you could draw it, with every chimney; you'd be shot at, for a spy.

You scream a bit, and it sounds odd. It hasn't got an echo.

All of it goes by you. It's the dots, chiefly, that you look at. There's one on a road, with a cart, and it's looking straight up, and you see it look; and it wipes its eye, and it goes on. It thought that you were a smut.

There ought to be a hook. You wait for that. There was always something that took hold of you, behind the breastbone, and pulled. You've dropped nearly the whole way when there's a kind of a tap, there, as if somebody had walked into you in the dark.

"Sorry," it seems to say. "Who's this?"]],
}

-- ═════════════════════════════════════ the end of the world, and the morning after
M.WRECK = [[You move your thumb.

It's very quiet. You'd thought that there would be a noise.

It goes from the bottom. The thing that was leaning on the other thing isn't, any more. You feel the underside of the sea go by you, the whole of it, going the wrong way; and it's cold, and there are some fish. The palace has got a crack in it, and there's a light coming in through that, and it isn't daylight. Then there's no palace.

You'd like to have seen their faces. That's what you'd always thought. But they've only got the time to turn round. The Warden's got a cup in its hand. It looks at you, and it doesn't seem to be angry. It looks like someone who's sat up very late for a person, and there's the key in the lock at last, and it's a stranger.

And you're as strong as anything. It's true. You find that out. You go up, and there isn't a ceiling. You put your hand out as far as it'll go, on both sides, and there's nothing that you couldn't lift; and there's nothing.

There was a woman in a village with a kettle on. You don't know why you should think of her. You never met her. It'd just begun to sing.

You wait to hear it boil.

You wait for a good long time.]]
M.WRECK33 = [[You go down. You don't go down to the hall, you go by the back stairs, to the water.

There are nine ropes. They come up out of the river, and they go off over the hill, and everything there is hangs on them, like washing. They'd let you tie the last one yourself. They'd all clapped.

It's not a hard knot. You've got it half undone before you've really thought about it. There's singing from the kitchen. They've started on the soup.

You've been up every mountain. You've been told, by everybody you ever asked, that you'd have to say what it was all for. Well, you've had a look. It's an awful lot of people being frightened in the dark, and going on doing it. It could just stop. Nobody'd have to mind the door, if there wasn't one.

You pull the end.

The lamps go out first. It's one, and then it's all of them, right up the hill. The singing stops in the middle of a word. The hill goes, and there's the back of the hill, and that's gone. A bowl's come rolling down the steps, all by itself, round and round on its rim. You put out your foot, and stop it, so it shouldn't break.

It's got a bit of soup in it still. It's hot.

You stand there, holding it. You've got nobody to ask if it's theirs.]]
M.AFTER = [[After a time there's somebody standing next to you.

"I had just got the kettle on," says Xian.

It isn't black, or white. It isn't anything. There's you, and there's Xian, and there's your breath going in and out, and it sounds terribly loud. You say that you'd thought you would feel different.

"Yes," says Xian. "They tell me that. There has generally been one." It gets something out of its sleeve. It's a crumb. It's about that size, and it's got a tiny edge of blue on it. "It was under the table," it says. "I always look under the table. It is only yesterday. It is a bit of about four in the afternoon. But one can grow it from that, if one is let."

It doesn't put it down. It's holding it in both its hands, and it's holding it away from you.

"It will all come back," Xian says. "It will be just as it was, with the soup, and the same people at it. They will not know. They will only think that they dropped off for a second. But the world will know. It has been to the bottom of you, and seen what there is." It looks up. "It will never say no to you again. I do not think that you will like it as much as you would suppose."

The crumb's shaking. Or it might be Xian.]]
M.YIELD = {
	white = [[It comes to you in the white, where it's never been. It's got no business here. It hasn't got a shape for it.

It's a sort of a warm patch, on the floor, about as big as a rug, and it smells of rain. It's stopped just out of reach. Xian has gone and stood in front of it, and then thought better of that, and moved.

"It wants to say something about the rudeness," Xian says. "The hating you. The innkeepers, and the rain, and the prices. It has been doing that for a long time, and it has been very thorough. It would like you to know that it can stop."

"Why now?" you say.

{why}

There's your name, on the back of your hand. You'd nearly forgotten that it was there. It's the world's own writing. And the rug has put out a corner, very slowly, with a wet bit of moss on the end of it, like someone who's got a cloth, and has spat on it, and would like to get the ink off, if you'll only hold still.]],
	road = [[It's the rain, of all things. It's been raining on you, and nobody else, ever since you got here; you've stopped seeing it. And it's just left off.

You look up. There's a cloud there, by itself, about as big as a cart. It's got hold of its own edges. It comes down until it's nearly on the grass, and it stops in front of you, and drips.

It would like to say something. It's not good at it. There's a bit of thunder, and it swallows that. But you get the sense of it: it's about the innkeepers. It's about the prices, and the stones in your boots, every stone, it had chosen them all itself. It could stop doing it. It would only take a word.

{why}

There's your name, on the back of your hand, in the world's own writing. You've had it there since the beginning. A corner of the cloud comes out, very slowly, and it's wet, and it waits there, about an inch away from the ink.]],
}
M.WHY = { fear = "You don't have to ask it why. It can't look at you.", friend = "It isn't frightened. You'd know, by now, what that looks like. It's more that it's been thinking about what you did for it, on nights when it had meant to be thinking about what you'd said; and it's a bit ashamed.",
	wfear = "Xian lowers its voice. \"It is terrified,\" it says.", wfriend = "\"It says that you were kind to it,\" says Xian. \"It says that it went on being horrible to you the whole time, and you were kind to it, and it has felt sick about that ever since.\"" }
M.LIFTED = [[It's cold, and it tickles. It goes over the back of your hand twice, and it does in between the fingers. It's very careful about the edges.

And that's all. There's just your hand.

You hadn't known how loud it was. It's like when they've been drilling in the road, for years, and it stops. You hear a bird, and it isn't saying anything about you. Somewhere there's an innkeeper who has put down his cloth, and gone along to the end of the passage, and turned a mattress over, and stood there wondering what it was that he'd got against that room.

It'll be only the ordinary amount of trouble, from now on. You'll have to find out what that's like.]]
M.LINES = {
	"A cart goes by with its wheel on the verge, so as to leave you the good side. The horse has got its eyes shut.",
	"There's a shower coming over. It sees you, and it goes round.",
	"Somebody's thorn hedge has drawn in its thorns. You can see the little holes.",
	"An echo comes back to you off the rocks, and it's added \"please\".",
	"The nettles lean away from the path, on both sides, as you go down it.",
}

return M
