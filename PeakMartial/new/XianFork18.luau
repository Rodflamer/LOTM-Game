-- XianFork18 (v28 part 105): words for XianMains. The four endings of the enquiry at Stonegate (XianFork17), the days after them, the way in from the road, and what you did in the town coming back.
local M = {}
M.arc = {}
M.apart = "mf_"
M.ch = {}

M.ends = {
mf_ib_end = { name = "Visiting Hours", loc = "sealed_throne_interior", text = [[There's a bell. It's a goat's. You ring it, and you wipe your feet, and you say how long you can stop.

It's gone on for twenty-two years. There's a rail all the way up, and there's a hut at the white stone, where they do a bun. There's always forty in, at the least. They bring their knitting. They bring people that they've quarrelled with. You wouldn't know, to look at them, that they were holding anything; it's only that they've each got a shoulder to the wall, and if one gets up then somebody shuffles along.

It's a weight that they'd told stories about for ten thousand years. It turns out to be about as much as a door on a windy day, if there's enough of you.

{m}

The Warden's never got used to it. It does the round, every evening, with a tray. It knows all their names, and it's got them written on its arm. And it still says the same thing to every one of them, on the way out, down on the step with the lamp. Have you got everything? it says; and it waits until they've really looked.

{a}

It's a Thursday, tonight. You've come in with the bread.

It's in the hall, and it's got its back to you. It's got a hat on. There's a kite under its arm, there's a bag; and it's in the front doorway, with its toes right up to the edge of the top step.

"I said that I would go," says the Warden. "To see her. She has a baby. She has asked me six times." It's holding on to the frame. "It is only three days. There are forty in. I have counted." You can see its hand. "I have never been the one that went," it says.]],
	m = { { "mf_i_tray", "Jian does the cups. He's got a room for it. They're hung all along the one wall, by size, over the thirty-seven pegs; and there are two scarves, on the end one, and you can't tell any more which was the red." },
		{ "mf_i_spoons", "It's got its spoons back. It won't have them used. They come out at New Year, on a cloth, and it goes along with them, and lets everybody hold one." },
		{ "mf_i_blankets", "They did make a fort. It's still up. It's where the Warden sleeps. Nobody had known that it did, and nor had it." },
		{ "mf_i_chairs", "Nobody's ever moved that first chair. It's in the very middle, an inch to the left. You can sit in it if you ask. They mostly just like to know that it's there." },
		{ "mf_i_song", "They do Ten Fat Geese at closing time. It's learnt the end part. They've had to put in another verse, though, where the geese come home." },
		{ "mf_i_fever", "Edda's mother has the Tuesdays. She'd sat on the top step, the first time, with her arms folded, for an entire day. \"You kept her dry,\" she'd told it, at last. \"I ought to have said.\"" },
		{ "mf_i_receipt", "Mr Lidgate came up the once, with all of it on a barrow. He'd got his receipts. He gave the Warden the comb, and the boot; and it knew whose they were, every one. They'd sat there until it was dark, the pair of them, putting them on the right pegs." },
		{ "mf_i_twelve", "It's painted up over the hut, in letters as high as a man. TELL EVERYBODY THAT IT NEEDS THEM. Mr Lidgate did it. He was seventy-four, and he'd done the whole of it off a ladder." } },
	max = 3,
	x = { "Go down with it as far as the bottom step", "You take the bag. It puts one foot over. It stops there; and there's forty people in that hall, not looking, as hard as they can. And it's down. It stands on the road. It looks at its feet, and then at the road, and it gives a small jump. \"It goes on,\" says the Warden. \"Yes,\" you say. It's got as far as the bend, when it turns round, and it comes all the way back. You think that it's given up. \"Have you got everything?\" it says to you." },
	y = { "Take its place by the door", "\"I'll be here,\" you say. You lean on it. It's quite warm. It looks at you, there, with your shoulder to its wall. It's never seen what that looks like. \"You stand very well,\" the Warden tells you. And off it goes. You can see the hat for a long time. It gets to the stone; and there's all the people coming up, with their buns, and you see every one of them stop, and get off the path, and wave." },
	go = { "mf_days", "mf_days" } },

mf_ic_end = { name = "Closed, With Reasons", loc = "stonegate_town", text = [[You've had the seat of that stool done twice.

It's thirty years. There's a sign now, and it's a good big one. It doesn't say keep out. It says who it is that's up there, and what it's asked for; and at the bottom it says, You can be cross. There's soup.

There've been eleven hundred, about. You've told each one. You've never found that it got to be any shorter. And there've been nine who went round by the back, in the night, and you'd let them go by you. You'd heard them. You'd thought that somebody who'd do all that, in those brambles, had most likely got their reasons. And they'd come down again in a week, every one; and they'd been turned round, they said, ever so nicely.

{m}

They've moved the windows. You couldn't say when. It was one house, and then it was next door. They've put big ones in on the east. You'll see them lit up, of a night, all along; and nobody's looking out, they're only having their tea. It's just so that it could see in.

{a}

It's autumn. Dao's lad is back with the mule. There's no silver. There hasn't been for forty-five years. There's a leaf, the same as always; and there's a small, neat hand.

I have had a very good rest, it says. I have read them all twice. I did not know that I had been so tired, until I was not.

I have been thinking that I might like one. I do not mean a great many. One person, on a Thursday, for an hour. If it is not a trouble. I would quite understand.

You read it, sitting there. You read it with your umbrella up, though it's stopped. You find that you've got to your feet, and that you're standing in the way of your own gate.]],
	m = { { "mf_i_soup", "The one who'd come four hundred miles never went home. She does the soup. She says that she's still got a good mind to give you a piece of it." },
		{ "mf_i_notes", "There are forty-one lamps, in the outpost, on a shelf. There's a ticket on every one of them. For if it ever changes its mind. Tobin's kept them filled." },
		{ "mf_i_letters", "It's had nine thousand letters. It's sent back four hundred, it's a slow writer. There's a woman in the west who's got one in a frame. It says, I have looked, and I think that you were right about the curtains." },
		{ "mf_i_wrote", "\"Did anybody ever write back?\" you'd said, in that grain store. They've got it carved over the door of the post office. They tell you that it's quite the busiest in the country, for a town of that size." },
		{ "mf_i_jian", "Jian had his one framed. He'd hung it over the stove. I should not like him to get hurt. They'd still nudged each other, when they came in. \"That's him,\" they'd say. \"That's the one that it was worried about.\"" },
		{ "mf_i_aloud", "You'd read all of them out, that night, to the spoons. There are people here who've got it by heart. The children do it at New Year. The smallest one always gets to be Snow." },
		{ "mf_i_page", "They'd asked for blankets, those three with the boots on. There's been a bale gone up on the mule every winter since. It's never said anything about them. It did once send one back, to be darned." } },
	max = 3,
	x = { "Go and find Edda", "She's thirty-eight. She's got flour on her. You don't say a word, you only give it to her; and she reads it, and she goes and gets a chair, and stands on it, and she's feeling about on the top of the dresser. It's lost its tail. \"What's today?\" says Edda. You tell her. She's got her coat on over her apron. She stops in the gate, by your stool, and she kisses you. \"I said Thursday,\" she says." },
	y = { "Put up the umbrella, and go yourself", "You've never been. Do you know, nobody had thought of it? You'd sat there for thirty years, with your back to that road, telling people about it. Wendle holds the gate for you. You've got nothing ready. You go by the white stone, and you feel it bend down, and it has a look; and it stops. \"Oh,\" it says, inside your head, very quiet. \"It is you. I had been hoping that it would be the one from the gate.\"" },
	go = { "mf_days", "mf_days" } },

mf_id_end = { name = "Until When", loc = "stonegate_outpost", text = [[They've had to build on.

It goes all up the hill now. There's a floor for Bridges. There's one for What Father Said. There's a whole wing that's just for smells that somebody remembers and can't place. They've got nine hundred clerks, and every one of them's been told the same thing, on the first morning, by an old party with ink up to the elbows. You're not to say, I shouldn't worry about that.

It isn't the richest country that there is. They get dreadfully little done. But you'll go into any house, and you say, "Why's that there?" and nobody looks at your feet. They pull out a chair.

{m}

And it rings up on a Thursday. It's got its own table. The Warden's evidence is in its fourth cupboard; it's never told the same bit twice. There's always someone who sits up with it. They've got a list. They take it a cup of tea, and drink it for it, and tell it what it's like.

You never did find what the answer was, about the mountain. You've still got the notice. It's gone so brown that you've to know what it says. There's an inch and a half at the bottom, and there's your two words.

{a}

You've been going round to put out the lamps. It's late. You go in at the old room, the first one, with the stove; and there's a light on, and there are six of them in there. They're new. They'll be about nineteen.

They've put the chair out. It's by itself, in the middle of the floor.

"We were looking through the witnesses," says one of them. She's gone very pink. "There's four hundred thousand. It's everybody. It's got Wendle's mum. And we couldn't find you." She's got a clean page. "It isn't that you're in any trouble," she says.

You look at the chair. You've never seen it from this side.]],
	m = { { "mf_i_socks", "They've kept those five socks. They're in a case, by the stairs. It says, What had been stopping us from hearing it." },
		{ "mf_i_board", "It's on all of the paper, at the top, where there'd generally be a lion. WHAT'S UP THERE, AND WHO KNEW. It's still got Tobin's border." },
		{ "mf_i_takeall", "You'd said that you'd get to everybody. You're up to the ninth year. There's a man who's waited so long that he's forgotten what it was, and that's been put down as well, and it's being looked into." },
		{ "mf_i_wendle", "Wendle's got the top floor. He's fifty. He's got a report on his desk, in a frame, and it's upside down. It's so that he'll remember, he says. He's never told the clerks what." },
		{ "mf_i_inorder", "There's a wheelbarrow in the front hall. There are two old men who come in on Sundays, on the one mule, to see that it's being looked after." },
		{ "mf_i_wants", "It had wanted somebody else to look at the wall. There's a rota. It's three days up, and three back, and you just sit there and look at it. They've had to turn people away." },
		{ "mf_i_adjourned", "You'd stopped the whole thing once, for a little girl who'd said that she'd go back. It's the law now. If you've told somebody Thursday, then everything shuts." },
		{ "mf_i_sworn", "The Examiner was the first of them that you took on. She'd asked for the questions desk. She was ninety-one, and she'd died in the middle of one; it was a very good one, and they've put it on the wall for people to go on with." } },
	max = 3,
	x = { "Sit down in it, and tell them the one underneath", "It's hard, that chair. You'd never known. They've all bent down over their pages, so as not to look. \"I'd always said that I was sent,\" you say. You stop. You can hear the stove. You get hold of the edge of it, and lift. It takes the whole of the night. There's a hum, about four, on the table by the ink; and you know that there's somebody else who's listening, with all their ears, a long way off, in the dark." },
	y = { "\"Put me down for Thursday\"", "They do. They write it in the book. She does it very carefully, with her tongue out. \"We've had you put that before,\" she says. She's gone back a page. She's gone back a good many. Thursday, it says. It's in your writing. It goes right back to the first year. She doesn't say anything else. She only leaves the chair where it is, when they all go up to bed; and she's put a cushion on it." },
	go = { "mf_days", "mf_days" } },

mf_ie_end = { name = "The Correct Height for a Collar", loc = "stonegate_outpost", text = [[You're really very well thought of.

It's your picture on the stairs. There's the beard, and there's the coat; and there's a pair of eyes, that the painter had a good deal of trouble with. They've got you down as Outer Elder, the forty-third. You've looked into nine hundred and twelve things. They're all in the book. There's a ribbon at the place.

You've never been cold. You've never once been shouted at. It goes by, under the carpet, late on, that slow pull to the east. You've had them put down another carpet.

{m}

There was a crack in the sky last winter. It was only a small one. They'd asked you if there ought to be a notice.

{a}

There's somebody to see you. The clerk doesn't know how she got by him. She's got no appointment; she's about forty, and she's in her outdoor boots. She's holding something down at her side, all sticks and paper. She looks at the beard. She looks for quite some time, round the edges, until she's found where it hooks on.

"I was eight," she says. "You gave me a box to stand on."

You don't say anything. You've got a cup, and it's rattling.

"I only wanted to know what you'd put." She isn't cross. You wish that she would be. "I go up to that gate every Thursday. They've got your notice there. It's the new one, it's on ever such good paper; it's behind the duck." She puts it on the desk. She's had to tear it off a pin. "It says it's closed until it's been looked into," says Edda. "It says, ask the Outer Elder."

There's an inch and a half, at the bottom. You'd left it the same as they'd always had it.

"So I've come to ask," she says.]],
	m = { { "mf_i_sat", "You've got the chair still. You've never needed another. You'd wondered whose hands those were, in the arms; and they've gone a bit deeper, and they're yours." },
		{ "mf_i_slip", "The page never did come up. You've got the slip. It's at the very bottom of the spike, with nine hundred more on top of it. You can see it, if you hold it up to the window, and look along." },
		{ "mf_i_shoe", "You've had that note in your shoe for thirty years. It's worn right through. You've got it on your heel, the last part of it, back to front, like a brand on a sheep. Spoons." },
		{ "mf_i_signed", "There've been no more boxes. It's got nothing left to unscrew. You'd told them, when they asked, that it was a saving." },
		{ "mf_i_sentback", "It came again, that knocker. It came the next year, and the next. It's been polished a bit more, each time. It must think that it wasn't clean." },
		{ "mf_i_knocker", "It's on your door yet, on the inside. The clerks think that it's a joke of yours. They've told each other so for years, and there's not one that's ever been able to say what's funny." },
		{ "mf_i_aunt", "You'd put a cushion behind her, once, the Examiner, for a hip that there was nothing wrong with. You heard that she'd died in Stonegate. She was somebody's aunt, it said. It said it twice." },
		{ "mf_i_twelve", "You'd turned the book round for an old man once, and given him the pen. You've often thought about it. It was the only thing that you ever put your name to that you'd have liked to see again." } },
	max = 3,
	x = { "Take off the beard, and write down the other one", "It leaves a mark, behind each ear. You turn the notice round to you. You haven't held a pen for anything but your name in years, and it won't go where you want it. It needs them, you put. Tell everybody. It takes up all of the inch and a half; it goes over the edge, and on to the blotter. You look at it. Mr Lidgate was right, you can't do both. \"Is it too late?\" you say. She's looking out of the window, at the light. \"It's Wednesday,\" says Edda." },
	y = { "\"It's being looked into\"", "You hear yourself. It's a very kind voice. It's got a carpet on it. She nods. She picks up her kite; and she leaves the notice where it is. She stops at the door. She puts her hand up against it, flat, for a moment, as you would with a horse. \"You said that it wasn't in any trouble,\" says Edda. She shuts the door after her so quietly that you've to look up to see that she's gone." },
	go = { "mf_days", "mf_days" } },
}

-- the days afterwards are the same house as the other forks' (M.after in XianFork2): these are the days for these four
M.first = {
	mf_ib_end = { [[You've got the day to yourself. You went and leaned on the wall, after breakfast. You'd been there for ten minutes when it came to you that it was only a wall.

It did feel better for it, you thought.]],
		[[There's a parcel come. It's a bun. It's from the hut at the white stone; and it's got a bite out of it, and a note.

*I was told that one has to try them,* it says. *I have been out three times now. There is a very large pond.*]],
		[[You've got back from the pump, and there's a bell on your gate. It's a goat's.

"One rings it," says Xian. It's standing outside. It's got its hat in its hand. "And then one says how long one can stop." You tell it that it lives here. "Yes," it says. "But I have never been a visitor." So you go in, and you shut the door; and it rings. You open it. "Good afternoon," says Xian. "I can stop for an hour." It wipes its feet. It sits right on the edge of its own chair, and it admires the curtains.]] },
	mf_ic_end = { [[You sat on your front step till noon. Nobody wanted to come in. You'd got it all ready.

There was a man went by with a ladder. You told him the reasons for one or two things. He was very nice about it.]],
		[[There's a letter. It's a small, neat hand.

*It was a very good hour,* it says. *I had forgotten that they are over so soon. I have looked at the place where they sat. I think that I shall try for two.*]],
		[[There's a sign on Xian's door. It's a good big one. CLOSED, it says; and there's a lot of small writing.

You read it. *I have asked not to have callers. It is not that I do not like them. I wished to see if anybody would stop and read down to the end.* You're on your knees on the landing by that time, with a candle. *If you have, there is soup.* The door's open. It's been standing just behind it. "It has taken you until four o'clock," says Xian. It's got two spoons.]] },
	mf_id_end = { [[You looked into the back of the cupboard. You've been meaning to for years.

There's another cupboard. You've shut it. It's nice to have something for tomorrow.]],
		[[There's a clerk been. She'd walked it, eleven miles. It was only to ask you if you'd ever found out about the boy with the box.

You told her about the other box. She got her pencil out. It was dark before either of you thought about tea.]],
		[[There's a chair in the middle of your kitchen, by itself. It's got Xian in it.

"I should like to be asked," it says. It's sitting up very straight. You've got the washing up to do, and you say so. "I can wait," says Xian. It does. It waits till you've hung the cloth up. So you pull out the other chair, and you ask it: what was it, that first day, that it had been going to say, and then hadn't? It's quiet for so long that the kettle's gone cold. "You have got it very nearly right," says Xian. "It was not the first day. It was the one before."]] },
	mf_ie_end = { [[You've a mark behind each ear. It doesn't come off.

There was a boy in the lane who'd got a stone in his shoe. He told you about it. You'd got as far as saying that it would be looked into; and you got down, and you had his shoe off.]],
		[[You had an egg. You'd got the spoon in your hand. You had to go and stand outside.

You ate it with a fork.]],
		[[There's a brown bit of paper up on the wall. It's behind a picture of a duck. You don't know how long it's been there.

"Sixty-one days," says Xian. "I was waiting for you to ask." You take off the duck. *There is something that I ought to have told you,* it says. *See me about it.* You look round. It's gone and stood right in the corner, with its face to the wall. "I had hoped, rather, that you would not see it," it says. "And I put it where you would. I do not know how people manage." You take hold of its sleeve. "Both, then," you say. "You can tell me both."]] },
}

M.add = {
	{ "stonegate_departure", { "Stop in the road, and look back at the town", "You've stopped. You hadn't meant to. It's only that there's something about it, all of a sudden, the four of you, and the four bags; and how very cheerful you'd all been, at breakfast.", "mn_sg_1", 0, { insight = 2 } }, false },
	{ "mn_sg_1", { "\"It's closed until it's been looked into. So let's look into it\"", "\"What?\" says Vesh. \"That's what the notice says,\" you tell her. \"It's on the wall in that outpost. It's been closed for sixty-one years, till somebody's looked into it; and nobody has. They've only gone and climbed it.\" There's a bit of a wait. Halden's begun to smile, very slowly, like a man who's been told that there's a second helping. And Yezi has picked up her bag. She walks straight by all of you, going the wrong way.", "mf_ia_1", 4, { insight = 6, flag = "mf_i_back" } }, "stone_left" },
}

M.late = {
	{ "mn_sg_1", "slm_noted_missing", "\"They all went up.\"", "You'd opened that umbrella, in the library. There'd been two names on the handle, and a heart burnt round them with a wire. You'd put it back where they'd find it." },
	{ "mf_ia_1", "so_trained", "\"We've come about the notice,\"", "They look as if they'd like to be knocked down again. They've both been practising. It isn't Thursday, though." },
	{ "mf_ia_1", "son_took_copy", "You have to move the duck.", "You've got your copy, that you'd made leaning on the back of his report. You could have done it off that. But you find that you'd like to see it taken down." },
	{ "mf_ia_2", "sslr_warden_wanted_help", "Halden's pen has stopped.", "\"The Warden sent him back to tell people,\" you'd said to him in the shop. \"That means it wanted help.\" He's looking at you now. He'd been the only other person who ever thought so, and he'd been twelve." },
	{ "mf_ia_3", "sik_thanked_staying", "And the next one's eight.", "\"The record you kept here matters,\" you'd told him. He'd said that it was only soup. You see him look at Halden's pages, each time that he goes by with the pot; and he looks away again." },
	{ "mf_ia_4", "slm_noted_expedition", "You none of you touch it.", "*And who took the page?* You'd written it on your cuff, down on that library floor. It's still there. It's been through the wash, and it's gone blue. You put your other hand over it." },
	{ "mf_ia_4", "rd_asked_bai", "\"I should say that there's a second thing,\"", "\"It's old,\" Yezi had told you, on the very first day, when you'd asked about her sect, \"and it's cold, and there's a waiting list.\" She'd never said that there was somebody in it who had taught her to read." },
	{ "mf_ia_5", "sdg_accepted_guide", "It's so quiet that you can hear the mouse.", "You'd shaken hands with her on it, down in the market. She'd have taken you there, for about the price of two buckets. She'd have stood you right next to it, and she'd have told you that there was never anything there." },
	{ "mf_ia_6", "rc_told_truth", "No. You can't, on an inch and a half.", "You'd told the three of them, once, over a fire, about a voice in a white room that had wanted you to go, and had been so sorry when you did. You see Vesh look across at you. She's remembered it as well." },
	{ "mf_ia_6", "sijr_called", "They've all stopped eating.", "\"I was called,\" you'd told Jian, \"and I'm not sure what that means yet.\" You're sure now. You only wish that it hadn't called so politely." },
	{ "mf_ib_1", "sir_not_ready", "And there's Jian.", "\"She meant that you weren't ready,\" you'd told somebody, over a scarf. \"Not that you'd failed.\" He'd tried it out, as you'd try a step that you thought was broken." },
	{ "mf_ib_2", "sir_not_unhappy", "And you can feel what it's holding.", "\"She was not unhappy,\" you'd said to Jian, about the one who'd come back. You can see it from here. It's the scarf. You don't wash a thing as often as that unless you'd been fond of who was in it." },
	{ "mf_id_1", "sijr_understand", "You look at Halden.", "\"I want to know what the world actually is,\" you'd told Jian, when he'd asked you for the one underneath. \"Not the version that we're shown.\" Well, here it is. It's got its hat in its hands, and it goes back as far as the gate." },
	{ "mf_ie_1", "sijr_necessary", "You look out of the window.", "\"Someone needs to, and I've got the ability,\" you'd said to Jian. \"It feels like reason enough.\" He'd smiled at you. It's just what this one has said, almost to the word; and he's smiling, too." },
	{ "mn_tq_1", "sgq_nothing", "The Monk opens his mouth.", "\"Has nobody ever tried anything else?\" you'd said, back on the road out of Stonegate; and then you'd said nothing, come on. It's been with you ever since. It's been three steps behind." },
	{ "mn_tq_1", "sgq_waved", "The Monk opens his mouth.", "There'd been a man in a gateway with his arm up. You'd very nearly asked it then, on the road out of Stonegate. You'd waved instead. You can't think what's kept it warm all this time." },
}

M.join = {}
M.turn = {}
return M
