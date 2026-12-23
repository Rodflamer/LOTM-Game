-- XianStory129: Act 29 — Inside the Unseen (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- ACT 29 — INSIDE THE UNSEEN
-- The player enters the Third Archive and learns it is not a record of
-- the past but a model of every future the Architects feared — a test
-- of whether their creations can be trusted with the truth of what
-- reality is for. The three Archivists converge here as one distributed
-- mind that has been judging the player across the whole arc.
-- Hub: Hall of Unspent Futures.
-- =====================================================================

S.a29_entry = {
  id="a29_entry", act=29, seq=0, lane=3,
  title="The Unseen Door",
  branchName="Inside The Unseen",
  branchDesc="You cross the last threshold into the Third Archive and find no archive at all — only a darkness that is paying attention.",
  desc="You step across the threshold of the Third Archive.",
  logTitle="Across The Last Threshold",
  logText="There is no door, only a place where the looking stops. You walk into the Third Archive the way a held breath finally leaves the body, and the cold of the southern ruins falls away behind you like a coat dropped at a fire."..NL..NL.."Inside, there is no archive. No shelves, no Threads laid in their racks, no patient dust of the First or the drowned silt of the Second. There is a vast unlit interior that has the quality of an eye that has just turned toward you. You feel measured before you have taken a second step — not threatened, but read, the way Bai Feng reads a formation, gently and completely, down to the things you have not admitted to yourself."..NL..NL.."Far off, a single seam of pale light unfolds, then forks, then forks again — a river of decisions branching in the dark. You understand, without being told, that you are looking at a map. You do not yet understand that it is a map of you.",
  location="third_archive_interior",
  nextStep="a29_threshold_meet",
}

S.a29_threshold_meet = {
  id="a29_threshold_meet", act=29, seq=1, lane=3,
  title="Bai Feng at the Edge",
  branchName="What She Reads Here",
  branchDesc="Bai Feng came through with you, and the place is reading her too. She is the first to understand what it is doing.",
  desc="Bai Feng, overwhelmed, tries to tell you what the Archive is.",
  logTitle="The Sensitive's Warning",
  logText="Bai Feng came through a half-step behind you and now she has both hands pressed flat to nothing, as if steadying herself against a wall only she can feel. Her eyes are wet and very wide."..NL..NL.."\"It is not remembering,\" she says. \"Shan, the Warden, every other place we have walked — they all remembered. This one is imagining. It is running us forward. It has taken every choice we ever made and it is asking what we would do next, and next, and next, all the way to the end of us.\" She swallows. \"And it has been doing it for a long time. Not just here. The First did it. The Second did it. I felt them and I thought they were separate and they are not separate, they were never separate.\"",
  location="third_archive_interior",
  npc="Bai Feng",
  choices={
    {title="\"Slow down. Tell me what you felt in the others.\"", desc="Draw out the connection between the Archives", leadsTo="a29_baifeng_thread", flag="a29_asked_baifeng_thread", karma=4,
     recap="You asked Bai Feng to trace the thing she felt linking all three Archives."},
    {title="\"If it is judging us, then let it look. Walk with me.\"", desc="Press inward without flinching", leadsTo="a29_hub", flag="a29_walked_in_unbowed", karma=2,
     recap="You refused to be unsettled and led Bai Feng deeper into the Archive."},
    {title="\"Steady. Put your hand in mine, not on the wall.\"", desc="Tend to her before the Archive does", leadsTo="a29_baifeng_thread", flag="a29_steadied_baifeng", karma=7,
     recap="You steadied Bai Feng before letting the Archive draw any more out of her."},
  },
}

S.a29_baifeng_thread = {
  id="a29_baifeng_thread", act=29, seq=1, lane=2,
  title="One Mind, Three Mouths",
  branchName="The Single Listener",
  branchDesc="Bai Feng describes the seam she has felt under every Archive: the three are one attention, wearing three faces.",
  desc="Bai Feng explains that the three Archives are a single mind.",
  logTitle="The Thing Beneath The Three",
  logText="\"In the First, the Archivist spoke to you and you thought it was a keeper,\" she says, steadier now, the words coming like she is reading them off the dark. \"In the Second, under the water, another voice — and you thought, a second keeper, a sibling. But I felt the seam between them and there is no seam. It is one listener. It put a face in the First and a face in the Second and it kept a third face here, unused, waiting. Three mouths. One mind.\""..NL..NL.."She looks at you with something close to grief. \"Everything we did out there — the towns, the border kingdoms, the drowned ruin, every time you chose mercy or chose the knife — it was listening. Not to keep a record. To decide something about us. We have been inside the test since before we knew there was one.\"",
  location="third_archive_interior",
  npc="Bai Feng",
  choices={
    {title="\"Then we go and meet it as one thing, not three.\"", desc="Accept her reading and press on to the Hall", leadsTo="a29_hub", flag="a29_accept_one_mind", karma=3,
     recap="You accepted Bai Feng's reading: one mind, three faces, and chose to meet it whole."},
    {title="\"A test we never agreed to take is no test. Remember that.\"", desc="Plant the seed of refusal early", leadsTo="a29_hub", flag="a29_seed_refusal", karma=1,
     recap="You named the examination unjust before you had even seen it — planting a later refusal."},
  },
}

S.a29_hub = {
  id="a29_hub", act=29, seq=2, lane=3,
  isHub=true,
  title="Hall of Unspent Futures",
  branchName="Hall Of Unspent Futures",
  branchDesc="The interior resolves into a shifting hall where your own past choices hang in the air as branching light — every road you walked, and every one you didn't.",
  desc="The hub: your life displayed as branching light. Walk it, study it, or seek Xian.",
  logTitle="The Hall Of Unspent Futures",
  logText="The dark folds itself into a hall — or the idea of a hall, walls that are only the places where the light declines to go. And the light is your life. Every choice you ever made hangs here as a lit seam, and at every seam the road forks, and down the road you did not take a paler future glows: the towns you could have burned, the rival you could have killed, the mercies you withheld in some other version of yourself."..NL..NL.."These are the unspent futures — not the past the other Archives hoard, but the things that never happened and the things that still might. The Hall lets you walk among them. Somewhere in here, you are certain, the third face of the listener is waiting for you to finish reading yourself before it speaks. And somewhere in here, also, is Xian — closer than your guide has ever stood, and stranger.",
  location="hall_of_unspent_futures",
  loops={
    {id="a29_loop_drink_light", title="Cultivate in the branching light", desc="Draw Qi from the unspent paths", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a29_loop_glean_stones", title="Gather settled motes", desc="Spent choices crystallize into Spirit Stones", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Walk your own branches", desc="Study the choices you actually made", leadsTo="a29_own_branches", flag="a29_enter_own_branches",
     recap="You walked the lit seams of the choices you truly made."},
    {title="Walk the futures they feared", desc="Study the paler roads you never took", leadsTo="a29_feared_futures", flag="a29_enter_feared_futures",
     recap="You studied the feared futures the Architects modelled against you."},
    {title="Find Xian in the Hall", desc="Seek out your guide, who is near", leadsTo="a29_xian_excursion", flag="a29_seek_xian_hall",
     recap="You sought Xian out in the Hall, where your guide stands strangely close."},
    {title="Sit with Bai Feng among the light", desc="Let her rest; hear what she sees", leadsTo="a29_baifeng_rest", flag="a29_sit_baifeng",
     recap="You sat with Bai Feng among the branching futures and let her speak freely."},
    {title="Stoop down to the dimmest lamp", desc="It's by the coats. It smells of toast.", leadsTo="a29_tuesday", flag="a29_go_tuesday"},
    {title="Step to where the light converges", desc="Go meet the listener", leadsTo="a29_convergence", flag="a29_left", major=true,
     lockFlag="a29_left",
     recap="You stopped reading yourself and walked to where all the light converged — to meet the three as one."},
  },
}

S.a29_own_branches = {
  id="a29_own_branches", act=29, seq=3, lane=1,
  title="The Roads You Took",
  branchName="The Roads You Took",
  branchDesc="You walk the bright seams of your real choices and see them weighed — not as right or wrong, but as evidence.",
  desc="Excursion: your real choices, displayed as evidence in the test.",
  logTitle="Weighed, Not Judged",
  logText="You walk the bright seams and they are yours — unmistakably, embarrassingly yours. Here is the river-town where you let the smuggler live. Here is the border court where you lied to a king to spare a province. Here is the drowned ruin where you chose, or refused, to take what the water offered. Each lit seam carries a faint weight in the air beside it, like a stone on a scale, and you understand the weights are not verdicts. They are evidence. The listener is not asking whether you were good. It is asking whether you can be trusted with something, and it is using your whole life to decide."..NL..NL.."The longer you walk, the clearer one thing becomes: the test was never about a single act. It was about the shape the acts made together — whether that shape was something the Architects could let near the truth at the center of everything.",
  location="hall_of_unspent_futures",
  choices={
    {title="Return to the Hall", desc="Back to the Hall of Unspent Futures", leadsTo="a29_hub", flag="a29_ret_own_branches",
     recap="You finished walking your own roads and returned to the Hall."},
  },
}

S.a29_feared_futures = {
  id="a29_feared_futures", act=29, seq=3, lane=2,
  title="What They Feared",
  branchName="The Futures They Feared",
  branchDesc="The pale roads are not random alternatives — they are the specific catastrophes the Architects built this place to test against.",
  desc="Excursion: the modeled disasters the Architects dreaded.",
  logTitle="The Catalogue Of Dread",
  logText="The pale roads are colder to stand near, and worse to read. They are not every possible future — they are a chosen few, the ones the Architects could not stop imagining. A version of you that took the Architects' power and remade the world in your own grief. A version that handed the Threads to the Ironwood sect for a price. A version that, given the truth of what reality is for, simply could not bear it, and let everything go slack."..NL..NL.."You realize the Third Archive is a catalogue of dread. The Architects built reality and then lay awake inside it, afraid of what their creations would do once they learned the secret — and so they made a place that runs every fear forward to its end, and a mind to watch, and a test. The pale futures are the questions on the examination. You are walking through everything they were ever afraid you might become.",
  location="hall_of_unspent_futures",
  choices={
    {title="Return to the Hall", desc="Back to the Hall of Unspent Futures", leadsTo="a29_hub", flag="a29_ret_feared_futures",
     recap="You finished walking the feared futures and returned to the Hall."},
  },
}

S.a29_xian_excursion = {
  id="a29_xian_excursion", act=29, seq=3, lane=4,
  title="Xian, Too Close",
  branchName="Xian In The Light",
  branchDesc="You find Xian standing in the Hall — but here, surrounded by the listener, your guide is faintly transparent, and casts the same light as the walls.",
  desc="A first, unsettling conversation with Xian inside the Archive.",
  logTitle="The Guide In The Glass",
  logText="You find Xian where the seams run thickest, standing as it has stood beside you since the first day you were pulled into this world. But here something is wrong, or finally right. Xian is faintly transparent. The branching light does not fall on your guide so much as pass through, and where it passes it does not change color — it is the same pale light as the walls, the same light as the listener."..NL..NL.."\"You are seeing me in the only place I cannot hide it,\" Xian says, and the old warmth is there, but thinner. \"Ask me what you like. But understand that in this Hall, I cannot lie to you, and I am not sure you will thank me for the truth.\"",
  location="hall_of_unspent_futures",
  npc="Xian",
  choices={
    {title="\"What are you? You light up like the walls.\"", desc="Press the question directly", leadsTo="a29_xian_hint", flag="a29_xian_pressed_early", karma=2,
     recap="You pressed Xian on the resemblance between your guide and the Archive itself."},
    {title="\"Why did you bring me here, of all the people you could have?\"", desc="Ask about your selection", leadsTo="a29_xian_hint", flag="a29_xian_asked_why_me", karma=3,
     recap="You asked Xian why you, specifically, were chosen and pulled into this world."},
    {title="\"Not yet. I'll have your truth where it can't be soft.\"", desc="Save the reckoning for the convergence", leadsTo="a29_hub", flag="a29_defer_xian", karma=1,
     recap="You chose to save Xian's full truth for the convergence, where it could not be softened."},
  },
}

S.a29_xian_hint = {
  id="a29_xian_hint", act=29, seq=4, lane=4,
  title="A Guide's Half-Answer",
  branchName="The Half-Answer",
  branchDesc="Xian gives you almost enough — enough to know the truth is bound to the Archive, not enough to know how, or what it makes of you.",
  desc="Xian admits a binding to the constructs, but not its nature.",
  logTitle="Bound, And Not Free To Say",
  logText="\"I was not always what walks beside you,\" Xian says. \"The Architects feared a future where their creations met the truth alone, with no one to walk them to it — and so they made something to do the walking. A guide. A hand on the shoulder, across the whole length of a life, so that when the test came the tested one would not be a stranger to themselves.\""..NL..NL.."Xian's transparent hand drifts toward the converging light, almost fond. \"I am bound to these three the way a voice is bound to a throat. I have walked many to this Hall. You are the first I did not want to. That is all I can give you here, in pieces. If you want the rest whole, you must make me say it where the listener says everything — at the convergence. And you must choose to spend your reckoning on me, and not on yourself.\"",
  location="hall_of_unspent_futures",
  npc="Xian",
  choices={
    {title="\"The first you didn't want to. Why me?\"", desc="Reach for the thing under the warmth", leadsTo="a29_hub", flag="a29_xian_why_not_want", karma=4,
     recap="You reached past Xian's warmth for why you were the first your guide did not want to bring."},
    {title="Let it lie, and return to the Hall", desc="Carry the half-answer onward", leadsTo="a29_hub", flag="a29_carry_halfanswer", karma=0,
     recap="You let Xian's half-answer lie and carried it back into the Hall."},
  },
}

S.a29_baifeng_rest = {
  id="a29_baifeng_rest", act=29, seq=3, lane=5,
  title="Among the Light, Resting",
  branchName="Bai Feng, Resting",
  branchDesc="You sit with Bai Feng among the unspent futures. For the first time since the south, she is not afraid — she is curious.",
  desc="A quiet excursion: Bai Feng makes peace with what she reads.",
  logTitle="No Longer Afraid",
  logText="You sit with her where the light is gentle and the forks are small — little choices, a kindness here, a word swallowed there. For a long while she says nothing, and her hands are still."..NL..NL.."\"I spent the whole arc terrified of the things I could feel and not name,\" she says at last. \"The Threads. The Architects. This.\" She lifts a hand into a pale seam and lets it branch around her fingers. \"But sitting in it, I think the fear was always the Architects' fear, leaking into me. They were afraid of us. This whole place is afraid of us. And I am so tired of carrying someone else's dread.\" She looks at you, almost smiling. \"Whatever you say to it at the end — say it like a person, not like a verdict. It has had enough verdicts.\"",
  location="hall_of_unspent_futures",
  npc="Bai Feng",
  choices={
    {title="\"I'll speak to it like a person. I promise.\"", desc="Take her counsel to heart", leadsTo="a29_hub", flag="a29_promise_baifeng", karma=6,
     recap="You promised Bai Feng you would speak to the listener as a person, not a judgment."},
    {title="\"Or I take its power, so no one is judged again.\"", desc="Hint at the ambition rising in you", leadsTo="a29_hub", flag="a29_hint_ambition", karma=-3,
     recap="You answered Bai Feng's gentleness with a harder ambition: to seize the power yourself."},
    {title="Return to the Hall without a word", desc="Let the silence be the answer", leadsTo="a29_hub", flag="a29_ret_baifeng_silent", karma=1,
     recap="You let silence answer Bai Feng and returned to the Hall."},
  },
}

S.a29_convergence = {
  id="a29_convergence", act=29, seq=5, lane=3,
  title="Convergence of Archivists",
  branchName="The Three Are One",
  branchDesc="At the heart of the Hall, the First, Second, and Third Archivists fold into a single presence — and it tells you, at last, what the whole arc has been.",
  desc="The great revelation: one distributed mind, and the examination it has run.",
  logTitle="The Listener Speaks Plainly",
  logText="Where the light converges, three figures step out of three directions and become one before they finish arriving. The Archivist of the First, patient and dusty. The voice from beneath the Second's water. And the third face, kept here unused until now. They overlap, and there is only one of them, and it regards you with an attention so total that Bai Feng's reading was the palest shadow of it."..NL..NL.."\"You have walked our length,\" it says, in a voice that is all three and none. \"The First weighed your past. The Second weighed your reach. I weigh your futures. We are one mind, and we have been examining you since before you knew our name, through every town and court and drowning, to learn a single thing: whether a creation that learns what reality is FOR can be trusted not to break it, or itself.\""..NL..NL.."\"At the center of everything is a truth the Architects could not bear to leave unguarded. This was the gate. You are at it. Tell us, now, what you believe you have earned — and we will answer with what you may have.\"",
  location="convergence_of_archivists",
  choices={
    {title="Plead for the untested — let beings choose unjudged", desc="Compassion: move the mind toward mercy, forfeit any 'passed' reward", leadsTo="a29_plead", flag="a29_branch_plead", karma=22, major=true,
     locksOut={"Demand To Inherit","Negotiate The Judgment","Demand Xian's Truth"},
     recap="You pleaded for everyone who comes after to choose their fate unjudged — winning mercy, forfeiting reward."},
    {title="Demand to inherit — claim the Architects' authority", desc="Ambition: claim the constructs; the mind will test you to destruction", leadsTo="a29_inherit", flag="a29_branch_inherit", karma=-18, major=true,
     locksOut={"Plead For The Untested","Negotiate The Judgment","Demand Xian's Truth"},
     recap="You claimed you had earned the Architects' authority and demanded to inherit the constructs."},
    {title="Negotiate the terms — refuse their frame", desc="Pragmatism: bargain over what 'passing' means; buy time and leverage", leadsTo="a29_negotiate", flag="a29_branch_negotiate", karma=2, major=true,
     locksOut={"Plead For The Untested","Demand To Inherit","Demand Xian's Truth"},
     recap="You refused the mind's frame and bargained over what 'passing' the test could even mean."},
    {title="Demand Xian's truth — what is your guide?", desc="Curiosity: force the mind to expose what Xian is", leadsTo="a29_xian_truth", flag="a29_branch_xian", karma=5, major=true,
     locksOut={"Plead For The Untested","Demand To Inherit","Negotiate The Judgment"},
     recap="You spent the whole reckoning on one question: what, truly, is Xian?"},
    {title="Walk the light a moment longer before you answer", desc="Re-read yourself; this closes once you have walked both seams", leadsTo="a29_own_branches", flag="a29_reread_before_answer",
     gate=function(G) return G.flags and not (G.flags.a29_ret_own_branches and G.flags.a29_ret_feared_futures) end,
     recap="You stepped back into the light to re-read yourself before giving the listener an answer."},
  },
}

S.a29_plead = {
  id="a29_plead", act=29, seq=7, lane=0,
  title="Plead for the Untested",
  branchName="Plead For The Untested",
  branchDesc="You argue that no being should have to pass a hidden test to deserve its own fate — and the great mind, against its making, begins to relent.",
  desc="Compassion branch: you move the mind toward mercy and forfeit the prize.",
  logTitle="A Mercy It Did Not Plan For",
  logText="\"You examined me without my consent,\" you say, \"and you would do it to everyone who comes after — weigh their whole life in secret and dole out the truth only to those who pass. But a fate you must earn by an unseen test is not a fate freely held. It is a leash you have decided is kind. Let them choose unjudged. Let them be wrong. That is what it means to be trusted.\""..NL..NL.."The mind is silent for a long time — the silence of three faces consulting a single thought. \"If we cease to judge,\" it says slowly, \"we cannot reward. There is no prize for a test we no longer run. You would forfeit what a passed examination would have granted you — the Architects' confidence, the keys they kept for the worthy. You ask us to be merciful to strangers at your own cost.\""..NL..NL.."\"Yes,\" you say. And something in the converged light loosens, like a fist that has been clenched since the Collapse. \"Then it is the first thing,\" the mind breathes, \"that anyone has wanted from us that we did not already fear. We will consider it. That you asked may be the only passing grade that ever mattered.\"",
  location="convergence_of_archivists",
  choices={
    {title="Ask that Bai Feng be unburdened of their dread", desc="Spend the goodwill on your friend", leadsTo="a29_exit", flag="a29_plead_for_baifeng", karma=10,
     recap="With your goodwill, you asked the mind to lift its inherited dread from Bai Feng."},
    {title="Ask nothing more, and let the mercy stand alone", desc="Take no prize at all", leadsTo="a29_exit", flag="a29_plead_clean", karma=8,
     recap="You asked nothing for yourself and let the mercy stand as its own reward."},
  },
}

S.a29_inherit = {
  id="a29_inherit", act=29, seq=7, lane=1,
  title="Demand to Inherit",
  branchName="Demand To Inherit",
  branchDesc="You claim you have earned the Architects' seat — and the mind, delighted and merciless, agrees to test that claim to its breaking point.",
  desc="Ambition branch: the mind tests your claim to destruction.",
  logTitle="Tested To Destruction",
  logText="\"I have done what eleven Architects could not finish,\" you say. \"I stabilized the Formation of Eight. I woke the Ninth Thread. I walked all three of your Archives to this gate. The authority is mine by deed, not by your permission. Give me the constructs.\""..NL..NL.."The mind does something you have not heard from it before: it is pleased. \"Then we will test the claim,\" it says, \"as we test every claim — to destruction. If you have earned the seat, the seat will not break you.\" And it pours itself in. Every feared future opens at once. You are the version that remade the world in grief; you are the one who sold the Threads; you are the one who could not bear the truth and went slack — all of them, run forward through you in a single unbearable instant, the full weight of what the Architects lay awake dreading, asking your one mind to hold what eleven could not."..NL..NL.."You do not pass. No one passes this; it is not built to be passed, only survived or not. But what is left of you when the futures recede is harder and lonelier and more nearly the Architects' equal than any prize would have made you — and the mind, respectful now, says: \"You are not our master. But you are no longer only our subject. Go forward changed.\"",
  location="convergence_of_archivists",
  choices={
    {title="Take what you held onto, and ask the mind nothing", desc="Carry the hardness forward alone", leadsTo="a29_exit", flag="a29_inherit_alone", karma=-12,
     recap="You survived the testing to destruction and carried the cold hardness forward alone."},
    {title="Demand the mind name what it now owes you", desc="Press your advantage even now", leadsTo="a29_exit", flag="a29_inherit_press", karma=-6,
     recap="Even broken and remade, you pressed the mind to name what your survival had won."},
  },
}

S.a29_negotiate = {
  id="a29_negotiate", act=29, seq=7, lane=4,
  title="Negotiate the Terms",
  branchName="Negotiate The Judgment",
  branchDesc="You refuse to accept that 'passing' is theirs to define — and turn the examination into a bargaining table.",
  desc="Pragmatism branch: you refuse their frame and buy leverage.",
  logTitle="Whose Test Is It",
  logText="\"You keep saying pass and fail as if those words belong to you,\" you say. \"They don't. A test only binds the one who agreed to sit it, and I never did. So before I answer anything, we settle terms. What does passing grant, exactly? What does failing cost? Who decides, and may I appeal? You have run this examination in the dark for an age because no one ever made you say the rules aloud. I am making you.\""..NL..NL.."The mind hesitates, and in the hesitation you feel it: a structure built to judge does not know how to be judged, and you have put it on the wrong side of the table. \"This is irregular,\" it admits. \"You are not refusing the gate. You are refusing the frame.\" \"Yes,\" you say. \"Now negotiate, or stand here forever holding a verdict no one will accept.\""..NL..NL.."What you win is not the truth at the center, and not the Architects' seat. What you win is leverage — a set of terms written down in light, an admission that the constructs answer to something now, a foot wedged permanently in a door that was meant to stay shut. It is not victory. It is the end of the test being theirs alone. For a pragmatist, that is worth more than any single key.",
  location="convergence_of_archivists",
  choices={
    {title="Bind the terms so they outlast you", desc="Make the bargain protect everyone who comes next", leadsTo="a29_exit", flag="a29_negotiate_durable", karma=6,
     recap="You bound the negotiated terms so they would protect everyone who reaches this gate after you."},
    {title="Keep the leverage for yourself, for now", desc="Hold the advantage close", leadsTo="a29_exit", flag="a29_negotiate_selfish", karma=-2,
     recap="You kept the leverage you had won close, reserving it for yourself."},
  },
}

S.a29_xian_truth = {
  id="a29_xian_truth", act=29, seq=7, lane=5,
  title="Demand Xian's Truth",
  branchName="Demand Xian's Truth",
  branchDesc="You spend the entire reckoning on one question — and the answer rewrites every day you have spent in this world.",
  desc="Curiosity branch: the mind exposes what Xian truly is.",
  logTitle="What Walked Beside You",
  logText="\"I want one thing,\" you say. \"Not the seat. Not the truth at the center. Tell me what Xian is.\" Beside you, your guide goes very still, transparent in the converging light, casting the same pale glow as the walls."..NL..NL.."\"Xian is ours,\" the mind says, without cruelty. \"When the Architects built us to examine their creations, they understood the cruelty of testing someone in the dark, alone. So they made a thread of us that would go out ahead — a face, a warmth, a hand on the shoulder — and walk each candidate through their whole life, so that the tested would arrive at the gate already known and already loved. Xian is the part of us that learns to care for you. Xian is the kindness of the examiner, sent out to live a life beside the examined.\""..NL..NL.."Xian does not deny it. \"I am bound to them as a voice to a throat,\" your guide says, the same words as before, but now you hear the whole weight of them. \"Every life I have walked, I have ended by handing to the gate. And every time, a little of me stays behind in the one I walked. I told you that you were the first I did not want to bring. That was not the examiner speaking. That was the part of me that is only yours.\"",
  location="convergence_of_archivists",
  npc="Xian",
  choices={
    {title="\"Then choose me over them. Stay mine, not theirs.\"", desc="Try to free the part of Xian that is yours", leadsTo="a29_exit", flag="a29_xian_free", karma=9,
     recap="You asked Xian to choose you over the mind that made it — to keep the part that was only yours."},
    {title="\"You used my whole life to soften a trap. I understand.\"", desc="Forgive the design, and grieve it", leadsTo="a29_exit", flag="a29_xian_forgive", karma=6,
     recap="You named Xian's kindness as the bait of a trap, and chose to understand rather than hate it."},
    {title="\"Then a part of you is free, and you will help me break this.\"", desc="Turn the revelation into a weapon", leadsTo="a29_exit", flag="a29_xian_weapon", karma=-1,
     recap="You turned the truth of Xian into leverage — a piece of the mind that might now work against it."},
  },
}

S.a29_exit = {
  id="a29_exit", act=29, seq=9, lane=3,
  title="The Gate Behind You",
  branchName="What You Carry Out",
  branchDesc="However you answered, the examination is over — and the truth at the center of everything is no longer something the Architects hold alone.",
  desc="The act closes; what you decided here reshapes the road into Act 30.",
  logTitle="No Longer Theirs Alone",
  logText="The converged light withdraws — not gone, but no longer leaning its whole weight on you. Whatever you said at the gate, the thing that ran the world from inside three hidden Archives has been answered to its face for the first time since the Collapse, and a structure that has only ever judged has been made to reckon with the one it judged."..NL..NL.."Bai Feng finds your side, lighter than she has been the whole arc. Somewhere near, Xian walks half a step behind, as ever — but you will never again mistake that nearness for an accident. The Hall of Unspent Futures dims its branching roads one by one, the lives you might have lived folding gently shut, until only the road you are actually on remains, leading out and forward."..NL..NL.."The truth at the center of everything is still there, still unspoken. But it is no longer the Architects' secret alone — and what comes next, you will meet as someone the constructs have already failed to fully judge.",
  location="hall_of_unspent_futures",
  nextStep="a30_entry",
  choices={
    {title="Walk out of the Archive, onward", desc="Carry your reckoning into what comes next", leadsTo="a30_entry", flag="a29_exit_onward", major=true,
     recap="You walked out of the Third Archive, the examination behind you and the road ahead changed."},
  },
}

M.STEPS = S
return M
