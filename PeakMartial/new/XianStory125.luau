-- XianStory125: Act 25 — The Warden's Long Memory (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- SPINE START
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a25_entry = {
  id="a25_entry", act=25, seq=0, lane=3,
  title="The Trail Loops Home",
  branchName="Back To The Throne",
  branchDesc="The bearing of the Third Archive points not south, but home — to the Sealed Throne you once stabilized, and the Warden who has never left it.",
  desc="The southern trail folds back to the Sealed Throne.",
  logTitle="The Road That Returns",
  logText="You had crossed three kingdoms chasing the Third Archive — drowned ruins, a desert court, a monastery that taught silence as a weapon — and every fragment, every cracked map and half-burned ledger, kept bending the same way. Northward. Homeward. To the one place you had sworn you understood."..NL..NL.."The Sealed Throne stands where you left it, where you stabilized the Formation of Eight and woke the Ninth Thread. But the antechamber is colder now, the air thick as standing water, and the great doors that once answered to you do not open at your touch. They open instead at a sound — a slow, vast exhalation from the dark beyond, like a mountain remembering how to breathe."..NL..NL.."\"You return,\" the Warden says, and its voice arrives the way weather arrives. \"They always return, when the trail of the hidden thing runs out of elsewhere. Come in, then. But know the floor of this place is not stone. It is years.\"",
  location="sealed_throne_antechamber",
  nextStep="a25_descent_warning",
}

S.a25_descent_warning = {
  id="a25_descent_warning", act=25, seq=1, lane=3,
  title="The Warden's Warning",
  branchName="The Vault Kept From Themselves",
  branchDesc="The Warden reveals the truth: the Third Archive was hidden by the Architects FROM EACH OTHER — a vault meant never to be found, its bearing buried only in the Warden's memory.",
  desc="The Warden explains why the Third Archive cannot be found by any map.",
  logTitle="A Thing Built To Be Lost",
  logText="\"You have searched for a map,\" the Warden says, \"and there is none, because the Architects were not fools and they were afraid. The Second Archive they built to be found — a mercy, a teaching, a warning left where seekers might trip over it. The Third they built to be lost. Not hidden from the world. Hidden from each other.\""..NL..NL.."The vast presence shifts, and you feel rather than see the shape of it: something seated, something that has not risen in an age. \"Eleven of them, and by the end not one trusted the other ten. The Third Archive holds what each feared the rest would do with it. They scattered its bearing into a memory they could trust to keep a secret — mine — and then they made certain I could never speak it freely. I can only be made to remember. And remembering, for me, is not a small thing.\""..NL..NL.."\"My memory is a deep,\" it says. \"Visitors have gone down into it for the bearing. Some did not come back up. The grief in there is real, traveler. It is mine, and it is patient, and it has had a long time to learn how to keep company. Rest first, in the Vigil. Then choose how you will descend.\"",
  location="sealed_throne_antechamber",
  nextStep="a25_hub",
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- HUB — Vigil of Stilled Hours
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a25_hub = {
  id="a25_hub", act=25, seq=2, lane=3,
  title="Vigil of Stilled Hours",
  branchName="The Vigil Of Stilled Hours",
  branchDesc="The antechamber to the Warden's memory, where time pools and the Warden's prior failed seekers wait as echoes that never aged out. A place to rest, gather, and speak before the descent.",
  desc="Hub: rest among the memory-echoes, speak with Shan, Dawei, or the Warden, then descend.",
  logTitle="Where The Hours Stand Still",
  logText="The Vigil of Stilled Hours is a colonnade with no far wall, lit by a light that does not come from anywhere. Here time does not move so much as hesitate. Dust hangs. A dropped cup waits, unfallen. And the echoes are everywhere — the Warden's failed seekers, men and women in the armor and silks of a dozen dead centuries, each frozen partway through a gesture, a step, a word they began and never finished. They went down into the memory and the grief kept the rest of them; only this much came back up, and stood, and waited."..NL..NL.."Shan has set his lamp and his blank scrolls against a pillar, already watching the echoes the way he watches everything — patiently, as a thing to be understood and not feared. Dawei keeps to the edge, restless, one hand never far from where a sword would be if he still carried Shuren's cause. The descent waits below. There is no hurry here. There is, in fact, no hurry anywhere in this room, which is the danger of it.",
  location="vigil_of_stilled_hours",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a25_loop_cultivate", title="Cultivate in stilled time", desc="The hesitating hours let a breath of Qi stretch long.", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a25_loop_gather", title="Gather sorrow-residue", desc="Grief crystallizes here into faint, cold stones.", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Speak with Shan among the echoes", desc="The scholar has thoughts on the memory-deeps.", leadsTo="a25_shan_talk", flag="a25_visited_shan",
     recap="You sought Shan's counsel in the Vigil before descending."},
    {title="Speak with Dawei at the edge", desc="Shuren's former companion is uneasy here.", leadsTo="a25_dawei_talk", flag="a25_visited_dawei",
     recap="You spoke with Dawei, who carries Shuren's shadow into the Vigil."},
    {title="Walk among the stilled seekers", desc="Look closely at those the memory kept.", leadsTo="a25_echoes_walk", flag="a25_walked_echoes",
     recap="You walked among the frozen seekers and read their unfinished ends."},
    {title="Ask the Warden how one may descend", desc="Learn the four ways down before choosing.", leadsTo="a25_warden_terms", flag="a25_asked_terms",
     recap="You asked the Warden to lay out the ways into its memory."},
    {title="Go and look at the cup", desc="It's a hand's breadth off the floor. It has been for some time.", leadsTo="a25_cup", flag="a25_go_cup"},
    {title="Descend into the Warden's memory", desc="Leave the Vigil. There is no quick way back up.", leadsTo="a25_descend", flag="a25_began_descent", major=true, lockFlag="a25_left",
     recap="You left the Vigil of Stilled Hours and went down into the deeps."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- HUB EXCURSION: Shan dialogue
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a25_shan_talk = {
  id="a25_shan_talk", act=25, seq=3, lane=1,
  title="Shan in the Vigil",
  branchName="The Scholar's Offer",
  branchDesc="Shan, keeper of temple records, sees the Vigil not as a tomb but as the largest archive he has ever stood in — and quietly offers to read it himself.",
  desc="Shan offers a scholar's reading of the echoes — and a scholar's risk.",
  logTitle="A Library Of People",
  logText="\"Look at them,\" Shan says softly, not turning. \"Not as the dead. As entries. Each of these seekers carried a piece of where they were going when the grief took them — a bearing half-spoken, a star half-named. The Warden's memory scattered the Third Archive's location, yes, but it could not help leaving fingerprints on everyone who reached for it.\""..NL..NL.."He sets a hand against a pillar, beside an echo of a woman frozen in the act of pointing at something only she could see. \"I could read them. Slowly. Fragment against fragment, the way you triangulate a lost grave from three rumors. I would not have to wound the Warden, or pay with your spirit. I would only have to stay among them long enough.\" A pause. \"And that, I think, is the price they would ask of me.\"",
  location="vigil_of_stilled_hours",
  npc="Shan",
  choices={
    {title="\"How long is long enough, Shan?\"", desc="Press him on the real cost.", leadsTo="a25_shan_cost", flag="a25_shan_pressed",
     recap="You asked Shan plainly what the echoes would take from him."},
    {title="\"Keep that thought. I may need it.\"", desc="Hold the transcription option in reserve.", leadsTo="a25_hub", flag="a25_shan_reserved",
     recap="You told Shan to hold his offer in reserve, and returned to the Vigil."},
    {title="\"I won't trade you for a bearing.\"", desc="Refuse his offer outright, gently.", leadsTo="a25_hub", flag="a25_shan_refused_offer", karma=6,
     recap="You refused Shan's offer to be the one who pays, and returned to the Vigil."},
  },
}

S.a25_shan_cost = {
  id="a25_shan_cost", act=25, seq=3, lane=0,
  title="The Scholar's Price",
  branchName="What Reading Costs",
  branchDesc="Shan is honest about the danger of transcribing the echoes: the deeper he reads, the more the Vigil will want him to stay and become an entry himself.",
  desc="Shan names the danger of his own method.",
  logTitle="To Read Is To Be Read",
  logText="\"You have seen the echoes,\" Shan says. \"None of them came here meaning to stay. They came to read the memory, and the memory read them back, and at some point the reading became the staying. That is the trap. Not a monster. An invitation that never seems to end.\""..NL..NL.."He almost smiles. \"I have spent my life among records of the dead and I have never once been tempted to join them. But I have never stood in a record this large, or this lonely. If I do this, you must watch me. When I have the bearing, you must be willing to take it and pull me out by the collar even if I am not finished — even if I beg for one more fragment. Especially then.\" He looks at you steadily. \"Can you promise to interrupt a man at his life's work?\"",
  location="vigil_of_stilled_hours",
  npc="Shan",
  choices={
    {title="\"I promise. I'll pull you out.\"", desc="Accept the duty to interrupt him.", leadsTo="a25_hub", flag="a25_promised_pull", karma=4,
     recap="You promised Shan you would drag him out of the echoes whether he was done or not."},
    {title="\"Then we find another way down.\"", desc="Decide his method is too dangerous to risk.", leadsTo="a25_hub", flag="a25_shan_too_risky", karma=3,
     recap="You decided Shan's method was too dangerous and resolved to descend another way."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- HUB EXCURSION: Dawei dialogue
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a25_dawei_talk = {
  id="a25_dawei_talk", act=25, seq=3, lane=4,
  title="Dawei at the Edge",
  branchName="Shuren's Shadow",
  branchDesc="Dawei, Shuren's former companion, recognizes this place — and warns that grief is exactly the door Shuren would have walked through, and exactly the one that would have killed him.",
  desc="Dawei warns against the compassionate descent he once watched destroy a man.",
  logTitle="The One Who Stayed Behind",
  logText="Dawei does not look at the echoes. He looks at the floor, as if the years underfoot might rise. \"Shuren stood where you're standing,\" he says. \"Before all of it. Before the Ninth Thread. He came to the Warden for the same thing you want, and the Warden offered him the same first door — carry the grief, take a share of it, and the bearing is given freely.\""..NL..NL.."\"He almost took it.\" Dawei's jaw works. \"He had so much sorrow already that a little more felt like nothing. That's the lie of it. The grief in there isn't yours to carry lightly because it's small. It's the Warden's, and it's an age deep, and a man who thinks he can hold a thimble of an ocean drowns the same as anyone.\" He finally meets your eyes. \"Whatever you do down there — don't do it because you think you're strong enough to feel everything. That's the kind of strong that gets people kept.\"",
  location="vigil_of_stilled_hours",
  npc="Dawei",
  choices={
    {title="\"Is that why you left?\"", desc="Ask about his break with Shuren.", leadsTo="a25_dawei_left", flag="a25_dawei_history",
     recap="You asked Dawei why he finally left Shuren's side."},
    {title="\"What would you do, in my place?\"", desc="Ask the pragmatist for a recommendation.", leadsTo="a25_dawei_advice", flag="a25_dawei_asked_advice",
     recap="You asked Dawei which descent he would choose."},
    {title="\"I'll be careful. Thank you.\"", desc="Take the warning and return.", leadsTo="a25_hub", flag="a25_dawei_thanked", karma=2,
     recap="You thanked Dawei for the warning and returned to the Vigil."},
  },
}

S.a25_dawei_left = {
  id="a25_dawei_left", act=25, seq=4, lane=5,
  title="Why They Left",
  branchName="The Cost Of A Cause",
  branchDesc="Dawei admits he left Shuren not over the great question of the Threads, but over the small cruelty of watching his friend decide other people's grief was an acceptable price.",
  desc="Dawei explains the small reason a great parting happened.",
  logTitle="Not The Big Thing",
  logText="\"Everyone thinks I left over the threads. The grand disagreement. Whether the world should have been rebuilt your way or his.\" Dawei shakes his head. \"I didn't understand the threads. I followed Shuren because I believed he was kind, underneath. And then I watched him do the arithmetic — this many suffer now so that many don't suffer later — and I watched him get good at it. Fast at it. Until the suffering of a stranger was just a number he could move around.\""..NL..NL.."\"That's what this place does, if you let it,\" he says, gesturing at last to the echoes without looking. \"It teaches you that grief is currency. That you can spend it, or make someone else spend it, to buy what you need. The Warden offers you four doors and at least two of them are that lesson wearing a different face. I left Shuren the day I realized I'd started doing the arithmetic in my own head. I'd rather walk away from a bearing than learn to be fast at it.\"",
  location="vigil_of_stilled_hours",
  npc="Dawei",
  choices={
    {title="\"Then help me find the door that isn't that lesson.\"", desc="Ask him to stand with the harder kindness.", leadsTo="a25_hub", flag="a25_dawei_allied", karma=5,
     recap="You asked Dawei to help you find a descent that wasn't grief-as-arithmetic; he agreed."},
    {title="\"Sometimes the arithmetic is the only honest answer.\"", desc="Defend pragmatism to his face.", leadsTo="a25_hub", flag="a25_defended_pragmatism", karma=-4,
     recap="You defended cold arithmetic to Dawei, who went quiet and turned away."},
  },
}

S.a25_dawei_advice = {
  id="a25_dawei_advice", act=25, seq=4, lane=5,
  title="Dawei's Counsel",
  branchName="A Trade, Cleanly Done",
  branchDesc="Pressed for a recommendation, Dawei the pragmatist says what he believes: don't carry the grief and don't rip it out — bargain. Give the Warden something real, and owe a debt you can see.",
  desc="Dawei counsels the clean transaction over the costly extremes.",
  logTitle="The Honest Door",
  logText="\"You want my honest answer? Don't be a hero and don't be a thief.\" Dawei keeps his voice low. \"Carrying its grief — that's the noble door, and noble gets you kept down there beside the rest of them. Wrenching the memory open — that's the strong door, and strong wakes up whatever the grief is sitting on top of. Both of those cost you something you can't see the size of until it's too late.\""..NL..NL.."\"But the Warden is old, and old things want things. It has wanted something for an age — I'd bet my hands on it. Find out what. Offer it a fair trade, eyes open, and walk out owing a debt you understand instead of a wound you don't.\" He almost smiles. \"A debt you can see is the safest thing in the world compared to a grief you can't. That's not cowardice. That's just having watched the alternative.\"",
  location="vigil_of_stilled_hours",
  npc="Dawei",
  choices={
    {title="\"A debt you can see. I'll remember that.\"", desc="Take the pragmatist's framing.", leadsTo="a25_hub", flag="a25_took_trade_advice",
     recap="You took Dawei's counsel to seek a clean trade, and returned to the Vigil."},
    {title="\"Some debts cost more than wounds.\"", desc="Doubt the safety of a bargain.", leadsTo="a25_hub", flag="a25_doubted_trade",
     recap="You warned Dawei that a promise can cost more than a wound, and returned."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- HUB EXCURSION: Walk the echoes (with gated loop-back)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a25_echoes_walk = {
  id="a25_echoes_walk", act=25, seq=3, lane=5,
  title="The Stilled Seekers",
  branchName="Those The Memory Kept",
  branchDesc="The frozen seekers each died mid-bearing. Read closely, they are not warnings but witnesses — and one of them, you slowly realize, is still very faintly trying to finish her sentence.",
  desc="Read the unfinished ends of those who descended before you.",
  logTitle="Half A Word, Forever",
  logText="You walk the colonnade slowly. A swordsman frozen with his blade half-drawn, his face not afraid but rapt, as if the grief had shown him something beautiful at the worst possible moment. A child — no, a small woman in a child's borrowed armor — caught reaching for a hand that is not there. A scholar very like Shan, mouth open on a syllable, scrolls scattered and unfallen around his feet."..NL..NL.."And at the colonnade's hesitating heart, a woman in faded southern silk, one arm raised, pointing. Her lips are parted. You lean close, and in the stilled air you can almost hear it — the ghost of a single sustained sound, the front of a word she has been failing to finish for four hundred years. \"...south of the drowned...\" and then nothing, the rest of it swallowed, her eyes fixed on a horizon that the grief took before she could name it. They came for the bearing. The bearing is still in them. It simply has no end.",
  location="vigil_of_stilled_hours",
  choices={
    {title="Listen longer to the pointing woman", desc="Strain to catch more of her sentence.", leadsTo="a25_echoes_walk", flag="a25_listened_again",
     gate=function(G) return G.flags and not G.flags.a25_heard_enough end,
     recap="You lingered with the pointing seeker, straining after the end of her four-century sentence."},
    {title="Mark what you heard and step back", desc="\"South of the drowned.\" Enough for now.", leadsTo="a25_hub", flag="a25_heard_enough",
     recap="You fixed the fragment 'south of the drowned' in mind and stepped back from the echoes."},
    {title="Leave them to their unfinished words", desc="Return to the Vigil without lingering.", leadsTo="a25_hub", flag="a25_left_echoes",
     recap="You left the stilled seekers to their endless half-sentences and returned to the Vigil."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- HUB EXCURSION: Warden dialogue — the four ways (with gated loop-back)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a25_warden_terms = {
  id="a25_warden_terms", act=25, seq=4, lane=2,
  title="The Four Ways Down",
  branchName="How One Descends",
  branchDesc="The Warden, who remembers the Architects personally, lays out the four ways a seeker may take the bearing from its memory — and admits, almost gently, that it would prefer the first.",
  desc="The Warden names the four descents and reveals it was their friend.",
  logTitle="What An Old Thing Wants",
  logText="\"There are four ways down, and I will not pretend they are equal,\" the Warden says. \"You may CARRY my grief — take a true share of it onto your own spirit, and lighten me, and I will give you the bearing freely and gladly. It will cost you. Sorrow is not metaphor here; what you take, you keep. But you would be the first in an age to leave me lighter than you found me.\""..NL..NL.."\"You may WREST the memory open — by strength, by force, tear the bearing out of me quickly. It is the fastest road. It would wound me, and it would stir what the grief has been sitting upon, quietly, all this time. I would not forgive it soon. You may let your SCHOLAR read the echoes, and triangulate the vault from a hundred broken sentences — slow, and gentle to me, and very dangerous to him. Or you may BARGAIN. Offer me a thing I have wanted, and trade for the bearing cleanly.\""..NL..NL.."The presence is quiet a moment. \"I knew them, you understand. The eleven. I was not always a guardian. I was their friend, before I was their lock. I have grieved each of them for longer than your kingdoms have had names. When you ask why I built a trap of sorrow — I did not build it. I simply could not stop grieving, and the grief learned the shape of this room.\"",
  location="sealed_throne_antechamber",
  npc="Warden",
  choices={
    {title="\"What is it you've wanted, all this time?\"", desc="Ask what the Warden would trade for.", leadsTo="a25_warden_want", flag="a25_asked_want",
     recap="You asked the Warden what it has longed for across the ages."},
    {title="\"Tell me again of the four ways.\"", desc="Re-hear the descents before deciding.", leadsTo="a25_warden_terms", flag="a25_reasked_ways",
     gate=function(G) return G.flags and not G.flags.a25_understood_ways end,
     recap="You had the Warden repeat the four ways down before committing."},
    {title="\"I understand. Let me prepare.\"", desc="Return to the Vigil to decide.", leadsTo="a25_hub", flag="a25_understood_ways",
     recap="You told the Warden you understood the four ways, and returned to prepare."},
  },
}

S.a25_warden_want = {
  id="a25_warden_want", act=25, seq=4, lane=2,
  title="The Warden's Longing",
  branchName="One Name, Remembered",
  branchDesc="What the immortal Warden has wanted for an age is almost unbearably small: for someone to know the Architects as people — to carry one of their names, truly, out of this room and into a living world that remembers them only as monsters.",
  desc="The Warden reveals the price it would accept for a bargain.",
  logTitle="To Be Remembered Kindly",
  logText="The Warden is silent so long you think it will not answer. Then: \"The world remembers the Architects as the eleven who broke it. The Collapse. The catastrophe. Children are frightened with their names, where their names survive at all. And they were that. They were also a woman who could not sleep unless she heard running water, and a man who wept at his own formations because he found them beautiful, and a quarrelsome pair who built nothing alone and everything together and died on the same hour without speaking.\""..NL..NL.."\"I have carried them as people for an age, alone, because no one living knew them and no one living wished to. That is the trap, traveler — not the grief itself, but that it is SOLITARY. If you would trade with me, this is my price: take one of their names, the true name and the true person behind it, out of this room. Speak of them, somewhere, to someone, as a person and not a monster. Let one of the eleven be remembered kindly by a single living soul who is not me.\" A pause like a held breath. \"It is a small thing. It is the only thing I have wanted in four thousand years.\"",
  location="sealed_throne_antechamber",
  npc="Warden",
  choices={
    {title="\"I would be honored to carry a name.\"", desc="Accept the Warden's price in your heart.", leadsTo="a25_hub", flag="a25_accepted_name_price", karma=6,
     recap="You told the Warden you would carry one Architect's name kindly into the living world."},
    {title="\"A promise like that outlives a person.\"", desc="Acknowledge the weight before agreeing to nothing.", leadsTo="a25_hub", flag="a25_weighed_name_price",
     recap="You weighed the lifelong weight of the Warden's price and returned to the Vigil to think."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- DESCENT — the divergence point (four branches, mutually locking)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a25_descend = {
  id="a25_descend", act=25, seq=5, lane=3,
  title="Into the Deeps",
  branchName="The Memory Deeps",
  branchDesc="Below the Vigil the memory opens — not a place but a duration, an age of the Warden's sorrow given the shape of a vault. Here, finally, you must choose how to take the bearing of the Third Archive.",
  desc="The descent into the Warden's memory. Choose how to take the bearing.",
  logTitle="The Floor That Is Years",
  logText="You go down, and the stairs are years. Each step is a season the Warden lived through alone; you feel them pass like cold water rising to the knee, the waist, the chest. The Vigil's stilled light fails behind you. Ahead, the memory opens into something that is not a room — a vastness with the texture of held breath, in which eleven absences are arranged like furniture, eleven places where someone beloved used to be."..NL..NL.."And the grief comes to meet you. Not as an attack. As company. It settles around you with terrible gentleness, recognizing you, the way the echoes above were recognized and kept. Somewhere in this — woven through one of the eleven absences — is the bearing of the Third Archive. You can feel it, a single true direction buried in an age of loss. Now you must decide how to reach it, knowing the manner of the reaching is the whole of it.",
  location="wardens_memory_deeps",
  choices={
    {title="Take a share of the grief onto yourself", desc="Compassion: lighten the Warden, and keep the sorrow you take.", leadsTo="a25_carry_grief", flag="a25_chose_carry", major=true,
     karma=14, locksOut={"Wrest The Memory Open","Let Shan Transcribe The Vigil","Bargain A Fair Trade"}, lockFlag="a25_path_chosen",
     recap="You chose to carry a true share of the Warden's grief, and keep it, to win the bearing freely."},
    {title="Tear the bearing out by force", desc="Ambition: fastest road; wounds the Warden and stirs what it guards.", leadsTo="a25_wrest_memory", flag="a25_chose_wrest", major=true,
     karma=-18, locksOut={"Carry The Warden's Grief","Let Shan Transcribe The Vigil","Bargain A Fair Trade"}, lockFlag="a25_path_chosen",
     recap="You chose to wrench the bearing from the Warden by strength, wounding an ancient ally."},
    {title="Call Shan down to read the echoes", desc="Curiosity: the slow scholarly route; the echoes may claim him.", leadsTo="a25_shan_transcribe", flag="a25_chose_transcribe", major=true,
     karma=4, locksOut={"Carry The Warden's Grief","Wrest The Memory Open","Bargain A Fair Trade"}, lockFlag="a25_path_chosen",
     gate=function(G) return G.flags and not G.flags.a25_shan_refused_offer end,
     recap="You chose to bring Shan down to transcribe the echoes and triangulate the vault."},
    {title="Offer the Warden a fair trade", desc="Pragmatism: a clean transaction, and a promise you may regret.", leadsTo="a25_fair_trade", flag="a25_chose_trade", major=true,
     karma=2, locksOut={"Carry The Warden's Grief","Wrest The Memory Open","Let Shan Transcribe The Vigil"}, lockFlag="a25_path_chosen",
     recap="You chose to bargain with the Warden, trading a kept name for the bearing."},
  },
}

-- BRANCH 1 — Compassion: Carry the Grief
S.a25_carry_grief = {
  id="a25_carry_grief", act=25, seq=6, lane=0,
  title="Carry the Warden's Grief",
  branchName="Carry The Warden's Grief",
  branchDesc="You open your own spirit and take a true share of an age of sorrow. The Warden is lightened for the first time in four thousand years. The bearing is given freely — and the weight you accepted does not lift when you leave.",
  desc="Compassion: you lighten the Warden and carry the cost yourself, forever.",
  logTitle="Lighter By One Friend's Worth",
  logText="You do not brace against the grief. You open to it. You let a share of four thousand years pour into the cup of your own spirit, and it is exactly as terrible as the Warden promised — not a feeling but a furniture, eleven absences taking up permanent residence in you, a weight you will carry into every bright morning for the rest of your life. You feel something in your cultivation dim and deepen at once, the way a bell rings lower after it is cracked."..NL..NL.."And the Warden — the Warden makes a sound you have no word for. Relief, maybe. The first exhale of a held breath an age long. \"It is lighter,\" it says, wondering. \"You have made it lighter. No one ever offered. They all came to take.\" The bearing of the Third Archive rises in you unbidden, given freely, a clear cold direction you will never now forget: far south of the drowned ruins, beneath a court that does not know it sits upon a vault. \"Go,\" the Warden says, gentle. \"And be careful with what you now carry. It is real. But you are not alone in it anymore, and neither, for the first time, am I.\"",
  location="wardens_memory_deeps",
  nextStep="a25_exit",
}

-- BRANCH 2 — Ambition: Wrest the Memory
S.a25_wrest_memory = {
  id="a25_wrest_memory", act=25, seq=6, lane=5,
  title="Wrest the Memory Open",
  branchName="Wrest The Memory Open",
  branchDesc="You force the Warden's recollection by strength, ripping the bearing out fast. It comes — but you wound an ancient ally that called you friend, and the grief was sitting on top of something that now stirs awake beneath the south.",
  desc="Ambition: you take the bearing fast, wound the Warden, and rouse what it guarded.",
  logTitle="Taken, Not Given",
  logText="You gather your Qi and you reach into the grief not as a guest but as a thief, and you pull. The Warden cries out — a sound like a continent splitting — and for one instant you feel every one of its four thousand years of loss at once, not shared but stolen, scraped raw and dragged into the light. The bearing tears loose with it: far south of the drowned ruins, beneath an unknowing court. You have it. It took moments."..NL..NL.."But the grief was a lid. Beneath it, where the Warden's sorrow had lain like a sealing stone across something for an age, you feel a slow vast stirring — the thing the loss was keeping quiet, waking now to the noise you made. And the Warden, when it speaks, is no longer gentle. \"I called you friend,\" it says, and the words are cold enough to frost the dark. \"I will remember that I was wrong. Go to your archive. You have woken more than a direction, and I will not be the one who closes your eyes when it comes for you.\" The doors above grind open. You are not asked to stay. You are told to leave.",
  location="wardens_memory_deeps",
  nextStep="a25_exit",
}

-- BRANCH 3 — Curiosity: Shan Transcribes (then a sub-branch on his fate)
S.a25_shan_transcribe = {
  id="a25_shan_transcribe", act=25, seq=6, lane=1,
  title="Let Shan Transcribe the Vigil",
  branchName="Let Shan Transcribe The Vigil",
  branchDesc="Shan descends with his lamp and blank scrolls and begins to read the echoes against one another, triangulating the vault from a hundred broken sentences. It works. The danger is that it works so well he stops wanting to stop.",
  desc="Curiosity: Shan reads the echoes for the bearing — and the reading begins to keep him.",
  logTitle="Fragment Against Fragment",
  logText="Shan comes down without hesitation, sets his lamp on the floor of years, and begins to work. \"South of the drowned,\" he murmurs, the pointing woman's fragment, and lays it beside another echo's half-named star, and another's broken count of days' travel. His brush moves. The deeps, which met you with grief, meet Shan with something worse for a scholar: with answers, each one opening onto three more questions, a thread that never frays to its end."..NL..NL.."Hours, or what pass for hours here. The bearing assembles itself on his scroll, true and complete — far south of the drowned ruins, beneath an unknowing court. He has it. But he does not stop. \"There is so much more here,\" he says, and his voice has gone distant, fond, the voice of a man settling in. \"Every one of them knew something. I could finish their sentences. All of them. I could give them their endings.\" Around you, very faintly, the echoes have begun to turn their frozen faces toward him, as toward one of their own. The bearing is won. Shan is leaning into the colonnade, and the colonnade is leaning back.",
  location="wardens_memory_deeps",
  nextStep="a25_shan_fate",
}

S.a25_shan_fate = {
  id="a25_shan_fate", act=25, seq=7, lane=1,
  title="One More Fragment",
  branchName="To Interrupt A Life's Work",
  branchDesc="Shan has the bearing and will not leave the echoes. Now the promise comes due — or doesn't. You must choose whether to pull him out against his will, leave him to the endless reading, or step in to read the last fragments yourself.",
  desc="The transcription is done; Shan won't stop. Decide his fate.",
  logTitle="The Collar, Or The Colonnade",
  logText="\"One more,\" Shan says, not to you. \"Just the one more.\" His brush has not stopped. The echoes lean. You can see it happening — the slow conversion of a man into an entry, the reading becoming the staying, exactly as he warned you it would, exactly as he asked you to prevent. The bearing is already his, already yours; everything he gathers now is for the dead, and for the deep, and not for the living world above."..NL..NL.."You have what you came for. What you do not yet have is Shan. And the Vigil is patient, and fond, and has all the time that has stopped here to spend on convincing one gentle scholar that he has finally come home.",
  location="wardens_memory_deeps",
  choices={
    {title="Pull him out by the collar, as promised", desc="Drag him from the echoes against his will.", leadsTo="a25_exit", flag="a25_pulled_shan", karma=10,
     gate=function(G) return G.flags and G.flags.a25_promised_pull end,
     recap="You kept your promise and dragged Shan out of the echoes mid-sentence, against his pleading."},
    {title="Wrench him loose — promise or none", desc="You made no vow, but you will not lose him.", leadsTo="a25_exit", flag="a25_saved_shan_anyway", karma=8,
     gate=function(G) return G.flags and not G.flags.a25_promised_pull end,
     recap="With no promise to bind you, you still tore Shan free of the echoes before they claimed him."},
    {title="Read the last fragments in his place", desc="Take the danger onto yourself so he can stop.", leadsTo="a25_exit", flag="a25_read_for_shan", karma=12,
     recap="You took up Shan's brush and the echoes' pull onto yourself so that he could come back."},
    {title="Let him finish — he chose this", desc="Honor his will, and leave him to the colonnade.", leadsTo="a25_exit", flag="a25_left_shan", karma=-12, major=true,
     locksOut={"To Interrupt A Life's Work"},
     recap="You honored Shan's wish and left him among the echoes, finishing the dead's sentences forever."},
  },
}

-- BRANCH 4 — Pragmatism: Fair Trade
S.a25_fair_trade = {
  id="a25_fair_trade", act=25, seq=6, lane=4,
  title="Bargain a Fair Trade",
  branchName="Bargain A Fair Trade",
  branchDesc="You strike a clean bargain: the bearing, in exchange for carrying one Architect's true name and person out of this room and remembering them kindly to the living world. A debt you can see — and one that will follow you out, unfinished, for a long time.",
  desc="Pragmatism: a clean trade for the bearing, binding you to a lifelong promise.",
  logTitle="A Name For A Direction",
  logText="\"You named a price,\" you tell the Warden, down in the deeps where the eleven absences wait. \"One of their names, carried out and spoken kindly. I'll take that debt. Give me the bearing, and tell me who I am to remember.\""..NL..NL.."The grief does not lift — that was never the trade — but it draws back from you, courteous, a guest stepping aside for an honest guest. \"Her name was Liang Mei,\" the Warden says, and the saying of it costs the immortal something visible, like setting down a thing held so long the hands have forgotten how to open. \"She could not sleep without the sound of running water. She built the Second Archive to be found, against the others' wishes, because she could not bear the thought of a seeker dying ignorant at a locked door. She wept at her own formations. She was kind, and she was frightened, and she helped break the world, and both of those are true.\" The bearing rises in you, clean and given: far south of the drowned ruins, beneath an unknowing court. \"Carry her,\" the Warden says. \"That is the whole of the price. It is not small. You will find it is not small at all.\"",
  location="wardens_memory_deeps",
  nextStep="a25_exit",
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- SPINE EXIT
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a25_exit = {
  id="a25_exit", act=25, seq=8, lane=3,
  title="The Bearing of the Third",
  branchName="South, Beneath A Court",
  branchDesc="You climb out of the deeps carrying the bearing of the Third Archive — and whatever else you took or left behind down there. The trail that looped home now points the party south again, toward a court that does not know what it is sitting on.",
  desc="You leave the Throne with the bearing — and the manner of its winning. Onward to the Third Archive.",
  logTitle="What You Carry Up",
  logText="You climb the stairs of years and the present rises to meet you — the Vigil first, with its stilled light and its waiting echoes, and then the cold antechamber, and then, impossibly, ordinary air that moves. You had forgotten that air moves. Whatever you did below, you carry it up with you: a weight, or a wound, or a name, or a friend you nearly lost. None of it leaves at the door. That is the nature of the deeps; nothing that happens there stays there."..NL..NL.."But you have the bearing, true and cold and certain. Far south of the drowned ruins, beneath a court that rules in ignorance over a vault the Architects built to be lost forever. The Third Archive — the one they hid from each other, the one that holds what eleven frightened gods would not trust one another to keep. Behind you the Sealed Throne settles back into its long quiet. Ahead, the south again, and the last and most secret of the Architects' works. \"Then it is decided,\" the Warden says, as the doors begin to close. \"Go and find the thing we feared. And — traveler. Thank you for coming back this way.\"",
  location="sealed_throne_antechamber",
  nextStep="a26_entry",
  choices={
    {title="Turn south for the Third Archive", desc="Carry the bearing onward to the hidden vault.", leadsTo="a26_entry", flag="a25_to_third_archive", major=true,
     recap="You set out south with the bearing of the Third Archive, toward the vault the Architects built to be lost."},
    {title="Rest a while before the road", desc="Steady yourself and cultivate before the journey south.", leadsTo="ongoing_cultivation", flag="a25_rest_before_road",
     gate=function(G) return G.flags and not G.flags.a25_to_third_archive end,
     recap="Before turning south, you paused to rest and cultivate, carrying the deeps with you a while."},
  },
}

M.STEPS = S
return M
