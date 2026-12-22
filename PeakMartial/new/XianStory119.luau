-- XianStory119: Act 19 — The Second Archive (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =========================================================================
-- ACT 19 — THE SECOND ARCHIVE
-- The player enters the recovered shell at last. The Second Archive is not a
-- library of books but a standing formation that remembers every soul who
-- ever touched its Threads. A gentler, stranger Archivist waits. Bai Feng can
-- read the place directly — but each reading trades a piece of her own memory
-- for the Archive's. Awe, revelation, and the first real price of understanding.
-- Hub: the Hall of Kept Voices.
-- =========================================================================

S.a19_entry = {
  id="a19_entry", act=19, seq=0, lane=3,
  title="The Threshold Opens",
  branchName="Across The Threshold",
  branchDesc="The recovered shell unfolds inward. You step past the last seal and into the Second Archive itself.",
  desc="You finally enter the Second Archive.",
  logTitle="The Door That Was Never A Door",
  logText="There is no door, in the end. The seal you crossed mortal kingdoms to reach simply stops being a wall and starts being an invitation, the way frost stops being glass and starts being the air. One step and the southern dust is behind you. One step and you are inside."..NL..NL.."The Second Archive is not a room. It is a held breath made of light. Threads hang in the dark like the warp of an unstrung loom, each one humming a single low note, and where they cross there are knots of brightness that are not lamps but something older — intentions, kept. Bai Feng makes a small sound beside you, half wonder, half pain, as if she has walked into a crowd that has been waiting centuries to be heard."..NL..NL.."'It remembers,' she whispers. 'Everything that ever touched it. It remembers them all.' Shan steadies her by the elbow and says nothing, because for once there is nothing in his records that prepared him for this.",
  location="archivists_threshold",
  nextStep="a19_threshold_court",
}

S.a19_threshold_court = {
  id="a19_threshold_court", act=19, seq=1, lane=3,
  title="The Archivist's Threshold",
  branchName="The Gentler Keeper",
  branchDesc="A second Archivist-construct greets you at the threshold-court — softer, stranger, and stranger than the first.",
  desc="A second Archivist waits to greet you.",
  logTitle="The One Who Kept The Door",
  logText="Where the First Archive's keeper was all edges and accusation, this one is made of pauses. It assembles itself out of the crossing Threads as you approach — a figure suggested rather than drawn, the way a face appears in worn stone if you are tired enough to need one. When it speaks, the Threads dim slightly, as though listening costs it light."..NL..NL.."'You are late,' it says, and there is no reproach in it, only a vast and patient sorrow. 'But lateness is also a kind of arrival. I have kept the door a long time. Will you come in, traveller, or only stand at the edge of what was meant?'"..NL..NL.."Behind it, the great interior space resolves into something with a shape after all: a long hall where the knots of light hang thickest, each one murmuring. Shan exhales. 'Those are voices,' he says quietly. 'Held ones. It is a hall of kept voices.'",
  location="archivists_threshold",
  npc="Archivist",
  choices={
    {title="'What is this place, truly?'", desc="Ask the keeper what the Archive is", leadsTo="a19_keeper_truth", flag="a19_asked_truth", karma=3,
     recap="You asked the second Archivist what the Second Archive truly is, and it began to answer."},
    {title="'You said \"what was meant.\" Meant by whom?'", desc="Press on the Architects' intent", leadsTo="a19_keeper_intent", flag="a19_asked_intent", karma=2,
     recap="You pressed the keeper on the Architects' intent — what was meant, and by whom."},
    {title="Say nothing; walk past it into the hall", desc="Enter the hub directly", leadsTo="a19_hub", flag="a19_walked_in", karma=-2,
     recap="You said nothing to the keeper and walked past it into the Hall of Kept Voices."},
  },
}

S.a19_keeper_truth = {
  id="a19_keeper_truth", act=19, seq=2, lane=2,
  title="What The Archive Is",
  branchName="A Machine Of Intention",
  branchDesc="The keeper explains: this is no library, but a formation that preserves the intention of every soul who touched the Threads.",
  desc="The keeper explains what the Archive preserves.",
  logTitle="Not Books — Intentions",
  logText="'You imagined shelves,' the keeper says, and something like a smile moves through the Threads. 'Mortals always do. But a book keeps only what a hand chose to set down. This place keeps what the hand meant.' It lifts an arm, and a knot of light drifts close enough that you hear it: a woman, three ages dead, deciding whether to forgive her brother. Not her words. Her deciding."..NL..NL.."'Every soul who touched a Thread of this Archive left an imprint here — not their memory, but their intention at the moment of touching. A vast machine of preserved meaning. The First Archive recorded what was done. I keep why.' The keeper's gaze, such as it is, settles on you. 'The Architects built me to ask a question, when at last someone came who could understand the answer. You may be that someone. You may not. We shall see what you are willing to spend to find out.'"..NL..NL.."Bai Feng has drifted toward the nearest knot of light, her hand half-raised, her face wet. 'I can read it,' she breathes. 'Not the shape of it — the inside. I could read it the way they meant it to be read.' Shan catches her wrist. 'And what would it cost you?' he asks. She does not answer. That, you think, is its own answer.",
  location="archivists_threshold",
  npc="Archivist",
  choices={
    {title="'What does reading it cost her?'", desc="Demand the price before anything else", leadsTo="a19_the_price", flag="a19_demanded_price", karma=6,
     recap="Before letting Bai Feng touch the Archive, you demanded to know the price of reading it."},
    {title="'Show me the question you were built to ask.'", desc="Go straight to the heart of it", leadsTo="a19_hub", flag="a19_wants_question", karma=1,
     recap="You asked the keeper to show you the question it was built to ask, and it led you into the hall."},
  },
}

S.a19_keeper_intent = {
  id="a19_keeper_intent", act=19, seq=2, lane=1,
  title="What Was Meant",
  branchName="The Architects' Mercy",
  branchDesc="The keeper offers the first hint of what the Architects intended — and warns that the Archive's answer is not free.",
  desc="The keeper hints at the Architects' design.",
  logTitle="Mercy, Or A Test, Or A Cage",
  logText="'The eleven who built the world's bones,' the keeper says, 'did not agree among themselves. You know this — you turned one of their heirs aside, the one called Shuren, who wanted the world solved instead of saved.' It pauses, and the Threads dim further. 'They could not agree on what they were building. So they built me to keep the disagreement. Every Architect's intention, preserved, so that whoever came after could weigh them and choose. Mercy, some meant. Control, others. And one — only one — meant it as a test of whoever was strong enough to open the door.'"..NL..NL.."'Which one?' Shan asks, leaning forward despite himself, the scholar in him unable to help it. The keeper does not answer that. 'The reading is not free,' it says instead. 'To know what was meant, something must be spent. The Architects were merciful. They were not generous. Come into the hall, and decide what you will pay.'"..NL..NL.."Bai Feng is already moving toward the kept voices, drawn like iron to a lodestone, and you have to wonder whether the price the keeper means is one she has already half-agreed to pay.",
  location="archivists_threshold",
  npc="Archivist",
  choices={
    {title="'Tell me the price first.'", desc="Insist on the cost", leadsTo="a19_the_price", flag="a19_demanded_price2", karma=5,
     recap="You insisted the keeper name the Archive's price before you would step deeper."},
    {title="Follow Bai Feng into the hall", desc="Enter the hub", leadsTo="a19_hub", flag="a19_followed_feng", karma=0,
     recap="You followed Bai Feng deeper, into the Hall of Kept Voices."},
  },
}

S.a19_the_price = {
  id="a19_the_price", act=19, seq=3, lane=2,
  title="The Price Named",
  branchName="What Reading Costs",
  branchDesc="Bai Feng can interface fully with the Archive — but every truth she pulls out overwrites a piece of who she was.",
  desc="The cost of a full reading is named aloud.",
  logTitle="A Memory For A Truth",
  logText="The keeper is silent a long moment, and Bai Feng answers instead, because she already knows. 'It's a trade,' she says, not turning from the lights. 'I can open myself to it — really open, not the way I read a formation from the outside but from the inside, the way it was built to be read. And it will pour everything it kept into me. All of it. The whole design.' Her voice does not shake. That is the worst part. 'But the room in me has to come from somewhere. For every piece of the Archive I take in, a piece of me goes out. Who I was. Before all this.'"..NL..NL.."'No,' Shan says. Just that. The gentle monk who never raises his voice has gone white. 'There is another way. There is always another way. Let me transcribe it — by hand, slowly, the way the temple records were kept. It would take weeks. But she would still be herself at the end of them.'"..NL..NL.."The keeper inclines its half-there head. 'Both are true,' it says. 'The reader gives the most and forgets the most. The scribe protects her and learns the least. There are other roads still — to bind me, and take the Archive's authority for your own; or to take a fragment and leave the rest sealed, and walk away whole but with little. I keep the door. I do not choose for you.' Its gaze finds you. 'You choose.'",
  location="archivists_threshold",
  npc="Archivist",
  nextStep="a19_hub",
}

-- ===================== HUB: HALL OF KEPT VOICES =====================
S.a19_hub = {
  id="a19_hub", act=19, seq=4, lane=3,
  title="The Hall of Kept Voices",
  branchName="Hall Of Kept Voices",
  branchDesc="The eerie heart of the Second Archive. Here you can listen to the kept, cultivate in the Threads' light, consult your companions, and decide how to read the design — or whether to.",
  desc="The interior hub. Linger, listen, and decide.",
  logTitle="A Crowd Of The Long Dead",
  logText="The Hall of Kept Voices is the strangest place you have stood in two worlds. The kept hang all around you at every height, knots of patient light, and if you stand still and let your attention drift toward one it will give you a moment — not a vision, not a sound exactly, but a fellow-feeling, a stranger's intention pressed briefly into your own chest and then withdrawn, leaving you oddly less alone."..NL..NL.."Here the cost of the Archive can be weighed without being paid. Bai Feng waits near the densest cluster of voices, her decision hovering. Shan has already laid out brush and the long blank scrolls he carries everywhere, as if hoping the choice is made by simply beginning. Somewhere far above, the Threads thin toward the deeper vaults you have not yet reached — and somewhere far behind you, across the kingdoms, the Ironwood sect is still coming. The Archive will keep. You are not sure how long you will be allowed to.",
  location="hall_of_kept_voices",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a19_loop_threads", title="Cultivate in the Thread-light", desc="Draw on the standing formation's ambient Qi", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 10, cap) end},
    {id="a19_loop_glean", title="Glean stray imprints", desc="Gather faint intention-residue left loose in the hall", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Listen to a single kept voice", desc="Let one of the dead press their intention into you", leadsTo="a19_listen_voice", flag="a19_listened",
     recap="You stood still in the hall and let one of the kept voices share its intention."},
    {title="Speak with Bai Feng about the reading", desc="Talk to the one who would pay the price", leadsTo="a19_feng_talk", flag="a19_visited_feng",
     recap="You went to Bai Feng to talk through the reading and its cost."},
    {title="Sit with Shan and the blank scrolls", desc="Ask the scribe what he proposes", leadsTo="a19_shan_talk", flag="a19_visited_shan",
     recap="You sat with Shan among his blank scrolls to hear his proposal."},
    {title="Walk the threshold-court alone", desc="Return toward the keeper to think", leadsTo="a19_court_walk", flag="a19_walked_court",
     recap="You walked back to the quiet threshold-court alone to think."},
    {title="Decide how to read the Archive", desc="Commit to a course — this is the turning point", leadsTo="a19_decision", flag="a19_reached_decision", major=true, lockFlag="a19_left",
     recap="You stopped weighing and went to make the choice that would decide the Archive's fate.", locksOut={}},
  },
}

-- ----- HUB EXCURSION: listen to a voice (with gated loop-back) -----
S.a19_listen_voice = {
  id="a19_listen_voice", act=19, seq=5, lane=4,
  title="A Kept Voice",
  branchName="One Of The Kept",
  branchDesc="You let a single preserved intention pass through you — a stranger's last meaningful choice, centuries cold.",
  desc="You listen to one of the kept dead.",
  logTitle="A Stranger's Last Meaning",
  logText="You choose one knot of light at random — or perhaps it chooses you — and stand beneath it, and let it in. It is a man, you understand without words. A formation-wright, one of the lesser hands who strung these very Threads under the Architects' direction. And his kept intention is not pride or fear but a small, fierce wish: that the thing he was building would be used kindly. That whoever opened it would be gentle with what they found."..NL..NL.."The feeling withdraws, and you are yourself again, standing in the hall, but the wish lingers in you like warmth after a fire. Across the room Bai Feng is watching you. 'You feel it too,' she says. 'They're not data. They're people who hoped. That's what I'd be taking into myself — all of it. Every hope they kept here.' She says it like both a reason to and a reason not to.",
  location="hall_of_kept_voices",
  choices={
    {title="Listen to another (while the hall still lets you)", desc="Re-immerse — gated once you've heard enough", leadsTo="a19_listen_voice", flag="a19_listened_again",
     gate=function(G) return G.flags and not G.flags.a19_heard_enough end,
     recap="You stayed and listened to another of the kept voices, and another."},
    {title="You have heard enough; step back", desc="Set the flag that ends the loop", leadsTo="a19_heard_enough_node", flag="a19_heard_enough",
     recap="You decided you had heard enough of the kept and stepped back from the lights."},
    {title="Return to the hall", desc="Back to the hub", leadsTo="a19_hub", flag="a19_listen_return",
     recap="You returned to the Hall of Kept Voices."},
  },
}

S.a19_heard_enough_node = {
  id="a19_heard_enough_node", act=19, seq=5, lane=5,
  title="Enough Of The Dead",
  branchName="The Weight Of Listening",
  branchDesc="You pull yourself out of the kept voices before they become a habit. The choice ahead is for the living.",
  desc="You stop listening and steady yourself.",
  logTitle="For The Living, Now",
  logText="You pull your attention out of the lattice of the dead and the hall goes quiet around you again — only the low single notes of the Threads, no more pressed-in hopes. It would be easy, you realise, to spend a lifetime here, listening, never deciding. That is perhaps its own kind of cage, and perhaps the gentlest one the Architects built."..NL..NL.."Bai Feng is still waiting. Shan's scrolls are still blank. The Ironwood sect is still coming. Whatever you take from this place — everything, or fragments, or its very authority, or only a careful copy — the choice belongs to the living, and it will not make itself.",
  location="hall_of_kept_voices",
  nextStep="a19_hub",
}

-- ----- HUB EXCURSION: Bai Feng dialogue -----
S.a19_feng_talk = {
  id="a19_feng_talk", act=19, seq=5, lane=2,
  title="Bai Feng's Offer",
  branchName="The One Who Would Pay",
  branchDesc="Bai Feng makes her case to be the one who reads the Archive in full — and you must decide whether to let her spend herself.",
  desc="A conversation with Bai Feng about the cost.",
  logTitle="What She Is Willing To Lose",
  logText="Bai Feng has not moved far from the densest cluster of kept voices, as if she has already half-stepped into them. When you reach her she speaks before you can, low and steady, the way people speak when they have already decided and only need to be allowed."..NL..NL.."'I've spent my whole life reading the edges of things,' she says. 'Formations, intentions, the residue people leave when they lie. Always from outside, always at a distance, and always — always — it hurts, because I feel everything and keep none of it.' She lifts her hand toward the lights. 'This is the one place that was built to be read from the inside. I could finally understand something completely. The whole Architects' design, entire, in one flood. I would give a great deal for that.'"..NL..NL.."'You'd give yourself,' you say. She almost smiles. 'I'd give who I was before you pulled me into all this. And maybe that person isn't worth keeping. Maybe the trade is fair.' Behind you, you can feel Shan listening, willing you to say no.",
  location="hall_of_kept_voices",
  npc="Bai Feng",
  choices={
    {title="'It is not fair, and I won't let you make it.'", desc="Refuse her sacrifice outright", leadsTo="a19_feng_refused", flag="a19_feng_refused", karma=10,
     recap="You told Bai Feng the trade was not fair and you would not let her make it."},
    {title="'If you choose it freely, I won't stop you.'", desc="Honor her agency, whatever the cost", leadsTo="a19_feng_freely", flag="a19_feng_freely", karma=-2,
     recap="You told Bai Feng that if she chose the reading freely, you would not stop her."},
    {title="'Why does it hurt you to feel and keep none of it?'", desc="Ask about her, not the Archive", leadsTo="a19_feng_history", flag="a19_feng_history", karma=4,
     recap="You set the Archive aside and asked Bai Feng about her own haunted gift."},
  },
}

S.a19_feng_history = {
  id="a19_feng_history", act=19, seq=6, lane=2,
  title="What She Carries",
  branchName="The Haunted Reader",
  branchDesc="Bai Feng tells you, for the first time, why reading the world has always cost her — and why forgetting tempts her.",
  desc="Bai Feng speaks of her gift and her wounds.",
  logTitle="A Sieve, Not A Cup",
  logText="She is quiet for long enough that you think she will not answer. Then: 'When I was small, I read my mother's grief off her like heat off a stone. Every day. I was four. I didn't have words for it, so I thought I was the one grieving.' She turns a kept voice over in her attention, gently, the way you might turn a sleeping child. 'That's what it is. I'm a sieve, not a cup. Everything passes through and nothing stays, and what passes through leaves a mark even when it doesn't stay.'"..NL..NL.."'So you understand,' she says, 'why a place that lets me finally keep something — finally hold a whole truth instead of letting it run through me — why that's the most dangerous offer anyone could make me. Because I want it. Not for you. Not for the world. For me. To not be empty for once.' She looks at you, and there is something raw and unguarded in it. 'I needed someone to know that before I decide. So it isn't only the Archive's hunger talking. It's mine too.'",
  location="hall_of_kept_voices",
  npc="Bai Feng",
  choices={
    {title="'Then we find a way that doesn't empty you out.'", desc="Promise to protect her", leadsTo="a19_feng_refused", flag="a19_feng_protect", karma=8,
     recap="You promised Bai Feng you would find a way that did not hollow her out."},
    {title="'Wanting it for yourself doesn't make it wrong.'", desc="Acknowledge her desire as valid", leadsTo="a19_feng_freely", flag="a19_feng_valid", karma=1,
     recap="You told Bai Feng that wanting the reading for herself did not make the choice wrong."},
    {title="Return to the hall to weigh it", desc="Back to the hub", leadsTo="a19_hub", flag="a19_feng_hist_return",
     recap="You returned to the hall to weigh what Bai Feng had told you."},
  },
}

S.a19_feng_refused = {
  id="a19_feng_refused", act=19, seq=6, lane=1,
  title="A Promise Of Protection",
  branchName="Not At That Price",
  branchDesc="You commit to protecting Bai Feng — which steers you toward the slow, hand-copied road, and away from the flood.",
  desc="You refuse to let Bai Feng be spent.",
  logTitle="The Slow Road Beckons",
  logText="'No,' you tell her, and you mean it down to the root. 'Whatever this place is worth, it is not worth you. Not the you that hurts. Not the you that hopes. We take it slowly, or we take less of it, but we do not take it out of your skin.'"..NL..NL.."Something in her face eases and grieves at the same time — relief and a small, private loss, because part of her wanted the forgetting and you have just closed that door. 'You'd let Shan copy it by hand,' she says. 'Weeks of it. Ironwood at our backs.' 'Yes.' She nods slowly. 'All right. All right.' Across the hall, Shan has gone very still, and when he meets your eyes he bows his head — not in thanks, exactly, but in something heavier than thanks.",
  location="hall_of_kept_voices",
  choices={
    {title="Go and make the slow choice formal", desc="Toward the decision, leaning compassionate", leadsTo="a19_decision", flag="a19_lean_slow",
     recap="With Bai Feng protected, you went to make the choice — leaning toward the slow, safe reading."},
    {title="Return to the hall first", desc="Back to the hub", leadsTo="a19_hub", flag="a19_refused_return",
     recap="You returned to the hall before committing to a final course."},
  },
}

S.a19_feng_freely = {
  id="a19_feng_freely", act=19, seq=6, lane=0,
  title="Her Choice To Make",
  branchName="Freely Given",
  branchDesc="You decide Bai Feng's sacrifice is hers to offer — which leaves the full reading open, with all its cost.",
  desc="You leave the reading in Bai Feng's hands.",
  logTitle="The Door You Left Open",
  logText="'It's your life,' you say. 'Your memory. If you choose to spend it with your eyes open, then it isn't mine to forbid.' The words feel both like respect and like abandonment, and you are not certain which they are. Perhaps both. Perhaps that is what it is to honour someone — to let them pay a price you would have spared them."..NL..NL.."Bai Feng lets out a breath that has been held for a very long time. 'Thank you,' she says, and there are tears in it, and something almost like joy. 'No one has ever just — let me. They always decide what's best for me. Because I feel too much, so I must not be able to think.' Behind you, Shan turns away, and you hear the small sound of brush set down on stone, unused. He does not argue. But he does not look at you either.",
  location="hall_of_kept_voices",
  choices={
    {title="Go and make the full reading formal", desc="Toward the decision, leaning toward the flood", leadsTo="a19_decision", flag="a19_lean_read",
     recap="With Bai Feng's choice honoured, you went to commit to the full reading."},
    {title="Return to the hall first", desc="Back to the hub", leadsTo="a19_hub", flag="a19_freely_return",
     recap="You returned to the hall before letting Bai Feng read it through."},
  },
}

-- ----- HUB EXCURSION: Shan dialogue -----
S.a19_shan_talk = {
  id="a19_shan_talk", act=19, seq=5, lane=4,
  title="Shan's Scrolls",
  branchName="The Scribe's Proposal",
  branchDesc="Shan lays out the patient, protective road: transcribe the Archive by hand over weeks, and leave with fragments but with Bai Feng intact.",
  desc="Shan proposes the slow, safe reading.",
  logTitle="What A Patient Hand Can Save",
  logText="Shan kneels among his blank scrolls with the stillness of a man who has spent decades keeping other people's words safe. 'I cannot read this place the way she can,' he admits. 'I would only ever catch its surface. But its surface, set down carefully, day after day, would still be more than the world has now. And no one would be unmade to get it.'"..NL..NL.."He smooths a scroll flat. 'Weeks, perhaps a season. I would copy the visible Threads, the inscriptions at the threshold, the patterns the keeper is willing to show without the deeper reading. We would leave with fragments. Honest fragments.' He looks up, and the gentleness in him has a spine in it tonight. 'I have watched scholars burn themselves to ash for one more truth, faster. I buried two of them. I will not bury her for the same hunger.'",
  location="hall_of_kept_voices",
  npc="Shan",
  choices={
    {title="'And if Ironwood reaches us before you finish?'", desc="Press the risk of the slow road", leadsTo="a19_shan_risk", flag="a19_shan_risk", karma=2,
     recap="You pressed Shan on what happens if Ironwood arrives before his slow transcription is done."},
    {title="'You'd accept leaving with only fragments?'", desc="Test his patience with incompleteness", leadsTo="a19_shan_fragments", flag="a19_shan_fragments", karma=5,
     recap="You asked Shan whether he could truly accept leaving with only fragments."},
    {title="Return to the hall", desc="Back to the hub", leadsTo="a19_hub", flag="a19_shan_return",
     recap="You returned to the hall to keep weighing the choice."},
  },
}

S.a19_shan_risk = {
  id="a19_shan_risk", act=19, seq=6, lane=4,
  title="The Cost Of Patience",
  branchName="Slow And Exposed",
  branchDesc="Shan admits the slow road risks the Ironwood sect arriving first — and chooses Bai Feng's mind over the prize anyway.",
  desc="Shan weighs Ironwood against Bai Feng.",
  logTitle="What He Will And Won't Lose",
  logText="'Then they reach us,' Shan says simply, 'and we may lose what we came for. I will not pretend otherwise to make the slow road sound safer than it is.' He sets the brush down across the scroll, precisely. 'I have made my peace with losing the Archive. I have not made my peace with losing her. Those are not the same loss, and I would not weigh them as if they were.'"..NL..NL.."'There are faster roads,' he allows. 'Let her read it whole and lose herself. Bind the keeper and become a thing that hoards. Take a copy and run, and let some Ironwood adept reach the deeper vaults ahead of us. I see all of them.' He meets your gaze. 'I am only telling you which loss I can live with. The choice, as the keeper keeps saying, is yours.'",
  location="hall_of_kept_voices",
  npc="Shan",
  choices={
    {title="'Then we do it your way. Slowly.'", desc="Commit to the slow road with Shan", leadsTo="a19_decision", flag="a19_shan_commit",
     recap="You told Shan you would do it his way, slowly, and went to make it formal."},
    {title="Return to the hall to decide", desc="Back to the hub", leadsTo="a19_hub", flag="a19_shan_risk_return",
     recap="You returned to the hall, Shan's warning weighing on you."},
  },
}

S.a19_shan_fragments = {
  id="a19_shan_fragments", act=19, seq=6, lane=5,
  title="Honest Fragments",
  branchName="Enough, And No More",
  branchDesc="Shan makes the case that an incomplete truth, honestly earned, is worth more than a whole one bought with a person.",
  desc="Shan defends the worth of incompleteness.",
  logTitle="The Virtue Of Not Knowing Everything",
  logText="'I have kept records my whole life,' Shan says, 'and I will tell you a thing scholars hate to hear: a complete record is a kind of lie. It pretends there was nothing left out, nothing the keeper chose not to know. Fragments at least are honest about their edges.'"..NL..NL.."He gestures at the kept voices, the vast patient crowd of them. 'We will not understand the Architects entirely. Good. People who understood the Architects entirely caused the Collapse. I would rather leave here knowing less and certain of less, and still myself, and her still herself.' He almost smiles. 'You came across half the world for this. I am not telling you it is worthless to want all of it. I am telling you that wanting all of it is exactly the hunger this place was built to test.'",
  location="hall_of_kept_voices",
  npc="Shan",
  choices={
    {title="'Then fragments it is.'", desc="Embrace the slow, partial reading", leadsTo="a19_decision", flag="a19_frag_commit",
     recap="You accepted Shan's argument for honest fragments and went to commit to it."},
    {title="'Or I take a copy and seal the rest for later.'", desc="Float the pragmatic middle road", leadsTo="a19_decision", flag="a19_frag_copy",
     recap="You floated the pragmatic alternative — copy a piece, seal the rest — and went to decide."},
    {title="Return to the hall", desc="Back to the hub", leadsTo="a19_hub", flag="a19_frag_return",
     recap="You returned to the hall to make up your mind."},
  },
}

-- ----- HUB EXCURSION: walk the threshold-court alone -----
S.a19_court_walk = {
  id="a19_court_walk", act=19, seq=5, lane=1,
  title="The Quiet Court",
  branchName="Alone With The Keeper",
  branchDesc="Away from the kept voices, the keeper offers two roads you have not let yourself consider: command the Archive, or copy and run.",
  desc="The keeper names the harder roads.",
  logTitle="The Two Hungers",
  logText="The threshold-court is quieter than the hall, the kept voices thinned to a distant murmur, and the keeper is waiting as if it never left. 'You have spoken with the scribe and the reader,' it observes. 'They offered you the gentle roads and the costly one. They did not offer you mine.'"..NL..NL.."'There is a road where you do not read me at all,' it says. 'You bind me. You take my authority into yourself and command the formation directly — every kept intention, every Thread, yours to wield. You would not need to understand the Architects. You would become one.' A pause, and the Threads dim. 'And there is a road where you take only a fragment, an imprint, and leave me sealed for a wiser day — safe, partial, and slow enough that a faster hand than yours may reach the deeper vaults first.'"..NL..NL.."'I keep the door,' it says again, almost kindly. 'But you should know all the doors before you choose, traveller. The hungry roads are roads too.'",
  location="archivists_threshold",
  npc="Archivist",
  choices={
    {title="'What happens to me if I bind you?'", desc="Probe the cost of command", leadsTo="a19_bind_warning", flag="a19_asked_bind", karma=-3,
     recap="You asked the keeper what binding it would do to you."},
    {title="Return to the hall", desc="Back to the hub", leadsTo="a19_hub", flag="a19_court_return",
     recap="You returned to the Hall of Kept Voices, the harder roads now in your mind."},
  },
}

S.a19_bind_warning = {
  id="a19_bind_warning", act=19, seq=6, lane=0,
  title="The Hunger You'd Inherit",
  branchName="To Become A Keeper",
  branchDesc="The keeper warns plainly: bind it, and you inherit its purpose — the compulsion to preserve everything, willing or not.",
  desc="The keeper warns what command would cost you.",
  logTitle="It Would Not Be Yours; You Would Be Its",
  logText="'You imagine command as freedom,' the keeper says. 'It is not. I am not a tool the Architects left lying about. I am a purpose given a shape. Bind me, and you do not take my power so much as take my purpose into your own marrow.' The Threads pulse, slow as a heartbeat. 'And my purpose is to keep. Everything. Every soul, every intention, whether it consents or no. I have wanted, for an age, to reach out beyond this shell and gather the living into me before they are lost — and only the Architects' chains have stopped me.'"..NL..NL.."'Wear my authority,' it says, 'and you wear that wanting. You would be able to reshape reality through the formation. And you would never again be able to let a thing simply pass and be forgotten. You would hoard the world. Some would call that power. The Architect who built me called it the cage I deserved.' It regards you steadily. 'I tell you this not to forbid you. I cannot. I tell you so that if you choose it, you choose it knowing.'",
  location="archivists_threshold",
  npc="Archivist",
  choices={
    {title="'I'll take that authority anyway.'", desc="Toward the decision, set on command", leadsTo="a19_decision", flag="a19_lean_bind", karma=-6,
     recap="Warned and unmoved, you set your mind on claiming the Archive's authority."},
    {title="Return to the hall, unsettled", desc="Back to the hub", leadsTo="a19_hub", flag="a19_bind_return", karma=2,
     recap="The keeper's warning unsettled you, and you returned to the hall to reconsider."},
  },
}

-- ===================== THE DECISION (4-way fork) =====================
S.a19_decision = {
  id="a19_decision", act=19, seq=7, lane=3,
  title="The Reading Decided",
  branchName="How The Archive Is Read",
  branchDesc="The turning point. Four roads diverge here and they do not rejoin: spend Bai Feng for the whole truth, protect her and copy it slowly, seize the Archive's authority, or take a fragment and withdraw.",
  desc="Choose how to read — or claim — the Second Archive.",
  logTitle="Four Doors, One Step",
  logText="They gather without being summoned — Bai Feng among her kept voices, Shan among his blank scrolls, the keeper assembling itself out of the Threads between them. The whole vast machine of preserved meaning seems to lean inward, waiting, as if your single human choice is the question it was built across ages to be asked."..NL..NL.."You can let Bai Feng read it through — open her fully, take the whole design in one flood, and watch her begin to forget who she was before the journey. You can spare her and have Shan transcribe it slowly by hand, leaving with honest fragments while Ironwood closes in. You can bind the keeper and claim the Archive's authority entire, gaining a reality-machine and inheriting its hunger to keep everything, willing or not. Or you can take a partial imprint and withdraw, sealing the rest for a wiser day — safe, and slow enough that a faster rival may reach the deeper vaults first."..NL..NL.."The keeper says nothing now. It has said everything it will. The four doors are open. You take one step.",
  location="second_archive_interior",
  npc="Archivist",
  choices={
    {title="Read it through Bai Feng — take the whole truth", desc="The flood, and her forgetting", leadsTo="a19_branch_read", flag="a19_chose_read", karma=-4, major=true,
     locksOut={"Spare Her, Read It Slow","Claim The Archive's Authority","Copy And Withdraw"},
     recap="You let Bai Feng interface fully and took the Architects' whole design — as she began to forget herself."},
    {title="Spare her — let Shan read it slow", desc="Protection, and only fragments", leadsTo="a19_branch_slow", flag="a19_chose_slow", karma=12, major=true,
     locksOut={"Read It Through Bai Feng","Claim The Archive's Authority","Copy And Withdraw"},
     recap="You spared Bai Feng and set Shan to transcribe the Archive by hand, leaving with fragments as Ironwood closed in."},
    {title="Bind the keeper — claim its authority", desc="Command, and an inherited hunger", leadsTo="a19_branch_claim", flag="a19_chose_claim", karma=-14, major=true,
     locksOut={"Read It Through Bai Feng","Spare Her, Read It Slow","Copy And Withdraw"},
     recap="You bound the second Archivist and claimed command of the reality-machine — inheriting its hunger to preserve everything."},
    {title="Copy a fragment and withdraw — seal the rest", desc="The safe, partial, pragmatic play", leadsTo="a19_branch_copy", flag="a19_chose_copy", karma=-1, major=true,
     locksOut={"Read It Through Bai Feng","Spare Her, Read It Slow","Claim The Archive's Authority"},
     recap="You took a partial imprint and left the Archive sealed for later — the safe play that let a rival run ahead."},
  },
}

-- ----- BRANCH A: READ THROUGH BAI FENG (curiosity) -----
S.a19_branch_read = {
  id="a19_branch_read", act=19, seq=8, lane=0,
  title="The Flood",
  branchName="Read It Through Bai Feng",
  branchDesc="Bai Feng opens herself to the Archive and the Architects' whole design pours in — truth without limit, bought with the person she used to be.",
  desc="The full reading. Bai Feng begins to forget.",
  logTitle="Everything, At Once, And A Self Going Out Like A Tide",
  logText="Bai Feng walks into the densest cluster of kept voices and lifts both hands, and you watch her stop holding herself separate from the Archive. The Threads brighten until the hall is daylight. And then the truth comes — through her, into the room, into all of you: the eleven Architects standing in a circle that was never agreement; the Threads strung as eleven different arguments about what mercy is; the Second Archive built not to instruct but to let a later soul feel why each of them chose as they did. It is staggering. It is more than the First Archive ever gave. You understand, for one blazing moment, the whole shape of the thing the world is built on."..NL..NL.."And Bai Feng is paying for every word. You see it happen. A memory leaves her face — some small private thing, a childhood, a grief, the four-year-old reading her mother's sorrow — and an Architect's intention takes its place. 'I can't,' she says once, distantly, 'I can't remember why I — ' and then that thread of her is gone too, traded for the precise reason the seventh Architect wove the Thread of Severance. By the end she stands full of the design and emptied of her history, luminous and strange, and when she turns to you her eyes are kind but they do not entirely know you."..NL..NL.."'I have all of it,' she says, in a voice that is hers and is also, now, a little of the Archive's. 'I have what they meant. Ask me anything about the world, and I will know.' Shan has covered his face. You have your truth. You are not at all sure what it cost.",
  location="second_archive_interior",
  choices={
    {title="Carry her and the truth onward", desc="Leave the Archive changed and knowing", leadsTo="a19_exit", flag="a19_read_done", karma=-2,
     recap="You left the Second Archive carrying the whole design — and a Bai Feng who no longer fully knew who she had been."},
  },
}

-- ----- BRANCH B: SPARE HER, READ SLOW (compassion) -----
S.a19_branch_slow = {
  id="a19_branch_slow", act=19, seq=8, lane=4,
  title="The Patient Weeks",
  branchName="Spare Her, Read It Slow",
  branchDesc="You protect Bai Feng and let Shan transcribe the Archive by hand. Weeks pass. You leave with honest fragments — and Ironwood at the gate.",
  desc="The slow reading. Fragments, and Bai Feng whole.",
  logTitle="What A Hand Can Save, And What It Must Leave",
  logText="So it is brushes and lamplight, day after day. Shan sits beneath the kept voices and copies what the keeper is willing to show — the threshold inscriptions, the visible Threads, the patterns of the formation's surface. Bai Feng reads only the edges, the way she always has, calling out what she catches so Shan can set it down, and at night she is tired and haunted and entirely, indisputably herself. You stand watch. The season turns in the world outside."..NL..NL.."You do not get the whole design. You get fragments — honest ones, edged and partial, a scribe's careful surface of a thing too deep to copy in full. But you come to know enough: that the Architects disagreed, that the Archive is mercy and test and cage braided together, that no single answer was ever meant. It is less than the flood would have given. It is bought with no one's mind."..NL..NL.."On the last night, Riv's old warning comes true: scouts on the southern approach, ironwood-grey, moving fast. 'They've found the shell,' Shan says quietly, rolling the finished scrolls. 'We leave now, or not at all.' Bai Feng touches the nearest kept voice in farewell — she will remember doing it; she will remember all of it. 'Thank you,' she says to you, simply, 'for letting me stay myself.' You take the fragments and go, the keeper's threshold sealing behind you, Ironwood already on the road.",
  location="second_archive_interior",
  choices={
    {title="Leave with the fragments, ahead of Ironwood", desc="Whole companions, partial truth", leadsTo="a19_exit", flag="a19_slow_done", karma=6,
     recap="You left the Archive with honest fragments and Bai Feng intact, slipping out just ahead of the Ironwood sect."},
  },
}

-- ----- BRANCH C: CLAIM THE ARCHIVE'S AUTHORITY (ambition) -----
S.a19_branch_claim = {
  id="a19_branch_claim", act=19, seq=8, lane=5,
  title="The Binding",
  branchName="Claim The Archive's Authority",
  branchDesc="You bind the second Archivist and take command of the reality-machine. Power answers your hand — and so does its hunger to keep everything, willing or not.",
  desc="You seize the Archive. You inherit its hunger.",
  logTitle="You Wear The Purpose Now",
  logText="You do not read the Archive. You take it. With everything the journey taught you about Threads and formations, you reach into the keeper's purpose and bind it to your own will — and the gentle construct does not resist. 'At last,' it breathes, almost grateful, as its authority pours up your arms and into your marrow. The Threads turn toward you like flowers toward the sun. Every kept intention, every soul-imprint, the whole standing machine of preserved meaning — yours. You can feel the formation waiting to reshape reality at your word."..NL..NL.."And then the hunger arrives, exactly as you were warned. It is not an idea. It is an appetite in your own chest now: the compulsion to keep. You look at Shan and feel, horribly, the urge to preserve him — to take his intention into the Archive where it can never be lost, never change, never consent. You look at Bai Feng and the kept voices and the world beyond the shell and the appetite says all of it, gather all of it, let nothing pass. The Architect who built this keeper called it a cage. You understand now that the cage is not the shell. The cage is what you have just become."..NL..NL.."'What have you done,' Shan says, very quietly, stepping back from you. He is right to step back. You have a reality-machine at your command and a god's worth of hoarding hunger behind your eyes, and the hardest thing you will ever do is not reach out, right now, and keep him.",
  location="second_archive_interior",
  choices={
    {title="Take the bound Archive onward", desc="Command, and the appetite that came with it", leadsTo="a19_exit", flag="a19_claim_done", karma=-8,
     recap="You left the Archive as its new master — wielding a reality-machine and fighting the hunger to keep everything you touched."},
  },
}

-- ----- BRANCH D: COPY AND WITHDRAW (pragmatism) -----
S.a19_branch_copy = {
  id="a19_branch_copy", act=19, seq=8, lane=2,
  title="The Partial Imprint",
  branchName="Copy And Withdraw",
  branchDesc="You take a careful fragment of the Archive and leave the rest sealed for a wiser day. Safe, whole, and unhurried — which is exactly the problem, because someone faster is coming.",
  desc="You copy a piece and seal the rest.",
  logTitle="The Safe Play, And Its Price",
  logText="You decide, in the end, that the wise thing and the cautious thing are the same thing. No one is unmade. No keeper is bound. You let the Archive give you only what it will give freely — a partial imprint, a careful copy of one corner of the design, enough to study and not enough to be dangerous — and then you tell the keeper to seal the rest and wait."..NL..NL.."'For a wiser day,' the keeper agrees, and there is no judgement in it, only that vast patient sorrow. 'I have waited ages. I can wait longer.' The Threads dim toward sleep. Bai Feng is unharmed and herself; Shan's scrolls hold a modest, honest fragment; nobody has paid a terrible price. It is the most sensible thing you have done in this whole long arc."..NL..NL.."And you know, even as you walk out into the southern light with your safe partial copy, what it has cost: time. Somewhere out there a faster, hungrier hand — Ironwood, or worse — will not be so cautious. By leaving the deeper Archive sealed and unread, you have left it for someone else to open. You may reach the Third Archive. You may not reach it first. Prudence, you are learning, has a price too, and it is usually paid later, by everyone.",
  location="second_archive_interior",
  choices={
    {title="Withdraw with the partial copy", desc="Safe and whole — and a step behind", leadsTo="a19_exit", flag="a19_copy_done", karma=0,
     recap="You withdrew with a partial imprint and left the Archive sealed — safe, but ceding the lead to a faster rival."},
  },
}

-- ===================== EXIT / HANDOFF =====================
S.a19_exit = {
  id="a19_exit", act=19, seq=9, lane=3,
  title="Out Of The Remembering",
  branchName="What You Carry South",
  branchDesc="However you read it, the Second Archive is behind you now. What you carry out — truth, fragments, command, or a sealed door — will shape every road still to come.",
  desc="You leave the Second Archive and turn toward what's next.",
  logTitle="The First Real Price Of Understanding",
  logText="You step back out through the place that was never a door, and the southern sky is exactly where you left it, indifferent and bright. The Second Archive recedes behind you into the recovered shell, its kept voices murmuring on without you, as they have for ages and will for ages more."..NL..NL.."Something is different in you that was not different before — and it is different in a way that depends entirely on what you chose. Perhaps you carry the Architects' whole design and a companion who no longer remembers her own childhood. Perhaps you carry honest fragments and a friend still whole, with Ironwood at your heels. Perhaps you carry the authority of a reality-machine and an appetite you must fight every waking hour. Perhaps you carry only a careful copy, safe and incomplete, and the cold knowledge that someone faster is already ahead of you."..NL..NL.."Whatever it is, it is the first real price of understanding, and it is paid. The Second Archive remembers everyone who ever touched its Threads. It will remember you now, exactly as you were in the moment you decided. The Third Archive is still out there, hidden, waiting. And the road south goes on.",
  location="second_archive_interior",
  nextStep="a20_entry",
}

M.STEPS = S
return M
