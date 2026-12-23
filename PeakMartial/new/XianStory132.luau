-- XianStory132: Act 32 — The Architects' Confession (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- ACT 32 — THE ARCHITECTS' CONFESSION
-- The three Archives and the Sealed Throne have converged at last in the
-- Last Reliquary, a still chamber at the seam of reality. The unified
-- Archive-mind delivers the Architects' true intent — and it is
-- genuinely ambiguous: the Collapse was mercy that failed, OR control
-- that succeeded, OR a test the Architects did not survive. The
-- constructs were left so their inheritors could decide which it
-- retroactively becomes. The player is handed the authorship of meaning.
-- Every companion's through-line resolves into counsel; the player
-- gathers the means to choose.
-- Hub: Last Reliquary. Penultimate, contemplative beat.
-- Branches: Name It Mercy (compassion) | Name Yourself Architect
-- (ambition) | Refuse the Authorship (pragmatism) | Withhold Judgment,
-- Keep Searching (curiosity).
-- =====================================================================

S.a32_entry = {
  id="a32_entry", act=32, seq=0, lane=3,
  title="The Last Reliquary",
  branchName="The Last Reliquary",
  branchDesc="You step into the still chamber at the seam of reality, where all three Archives and the Sealed Throne have finally come to rest in one place.",
  desc="You enter the Last Reliquary, where everything you have chased has converged.",
  logTitle="Where Everything Comes To Rest",
  logText="There is no more south to cross, no more door that hides another door. The road that began in the First Archive and ran through drowned ruins and desert courts and the model of every feared future ends here, in a chamber so still that your own pulse sounds like an intrusion."..NL..NL.."They call it the Last Reliquary, though no one living named it — the word simply arrives in you, the way the Archives' words always have. It is a small room and an infinite one at once. Along its three unequal walls stand the Archives you walked: the dusty patience of the First, the silt-dark weight of the Second, the attentive dark of the Third, no longer hidden, no longer separate. And where a fourth wall should be there is no wall at all, only the seam of reality itself — a vertical line of unbearable clarity, like the place where two pages of the world were stitched, and beyond it, half-seen, the Sealed Throne that the Warden has guarded since before the Collapse."..NL..NL.."The whole world is holding its breath. You can feel it through the soles of your feet. Whatever is decided in this room will be decided for all of it.",
  location="last_reliquary",
  nextStep="a32_warden",
}

S.a32_warden = {
  id="a32_warden", act=32, seq=1, lane=2,
  title="The Warden at the Seam",
  branchName="The Warden's Long Memory",
  branchDesc="The Warden waits where the throne meets the seam — no longer guarding a door, but standing witness to its opening.",
  desc="The Warden meets you at the seam and speaks of what it has kept.",
  logTitle="What The Guardian Remembers",
  logText="The Warden stands where the Sealed Throne presses against the seam, vast and unhurried, its face the worn calm of something that has outlived the meaning of years. It does not bar your way. For the first time since you met it, the immense patience in it is not refusal but readiness."..NL..NL.."\"I have guarded this seat across an age,\" it says, and its voice is the slow grind of geology learning to speak. \"Not the throne. The question on it. The Architects sat here, eleven of them, and they did a thing to the world, and then they left — and they left me to keep the seat warm against the day someone came who could be told why. I have rehearsed the telling so long I have forgotten which parts I believe.\""..NL..NL.."It turns its great head toward the converged Archives. \"They are ready to confess. I have held the door of it shut with my own memory so that no small soul would stumble into the answer unprepared and be unmade by it. You are not small anymore. Ask me what you need to ask, and then I will let them speak.\"",
  location="seam_of_reality",
  npc="Warden",
  choices={
    {title="\"Why did the Architects need a guardian for a question?\"", desc="Ask what the Warden was truly protecting", leadsTo="a32_warden_deep", flag="a32_asked_warden_why", karma=3,
     recap="You asked the Warden why a mere question required an age of guarding."},
    {title="\"You said the answer could unmake a soul. Will it unmake me?\"", desc="Ask after the cost of hearing", leadsTo="a32_warden_deep", flag="a32_asked_warden_cost", karma=2,
     recap="You asked the Warden whether the Architects' confession would unmake the one who heard it."},
    {title="\"I am ready. Let them speak — I won't make you rehearse again.\"", desc="Spare the Warden the telling; go straight to the confession", leadsTo="a32_confession", flag="a32_spared_warden", karma=5,
     recap="You spared the Warden its long-rehearsed preamble and went straight to the confession."},
  },
}

S.a32_warden_deep = {
  id="a32_warden_deep", act=32, seq=2, lane=2,
  title="The Weight of the Seat",
  branchName="The Weight Of The Seat",
  branchDesc="The Warden tells you the one thing it has never told anyone: that it does not know the answer either, and never has.",
  desc="The Warden admits it has guarded an answer it was never given.",
  logTitle="A Guardian Without The Secret",
  logText="The Warden is quiet for so long that you think you have asked the wrong thing. Then it makes a sound that, in something so old, might be a laugh or a tremor."..NL..NL.."\"Here is what I have never said,\" it tells you. \"In all the age I have guarded this seat, I have not known what is on it. The Architects did not trust their guardian with the answer. They trusted me only to keep the question unspoiled until the right reader came — so that the answer would be heard by one who could weigh it, and not leaked early into a world too young to bear the weight.\""..NL..NL.."It lays one enormous hand near the seam, not quite touching the line of unbearable clarity. \"I have spent an age certain that the confession would be terrible, because why else set a guardian? And I have spent the same age afraid it would be small — that I gave up everything I might have been to guard a thing that, spoken aloud, turns out to be ordinary grief in formal clothes. I do not know which fear is worse. You will hear it before I do. When you have heard it, guardian to guardian, I would be grateful if you told me whether my age was well spent.\"",
  location="seam_of_reality",
  npc="Warden",
  choices={
    {title="\"I'll tell you the truth of it, whatever it is. You have my word.\"", desc="Promise the Warden an honest verdict on its long vigil", leadsTo="a32_confession", flag="a32_promised_warden", karma=7,
     recap="You promised the Warden you would tell it honestly whether its age of guarding was well spent."},
    {title="\"Then we hear it together, and judge it together.\"", desc="Refuse to let the Warden hear it secondhand", leadsTo="a32_confession", flag="a32_warden_together", karma=4,
     recap="You refused to let the Warden hear the confession secondhand and chose to face it together."},
  },
}

S.a32_confession = {
  id="a32_confession", act=32, seq=2, lane=3,
  title="The Architects' Confession",
  branchName="The Three Readings",
  branchDesc="The unified Archive-mind delivers the Architects' true intent — and it is three answers at once, none of them false, none of them whole.",
  desc="The great confession: mercy that failed, control that succeeded, or a test no one survived.",
  logTitle="The Confession, In Three Voices That Are One",
  logText="The three walls lean inward — not in space, you would swear, but in attention — and the converged mind speaks the thing it has carried since the Collapse. It does not speak it as a secret being surrendered. It speaks it as a wound being shown."..NL..NL.."\"The Architects unmade the old world,\" it says, \"and here is the confession we were left to deliver: we do not know why they did it. They did not leave us one reason. They left us three, and forbade us to choose between them.\""..NL..NL.."\"Hear the first. The old world was drowning in its own suffering, and the Collapse was an act of MERCY — a flood meant to end an unbearable thing, a hand held out to catch what fell. By this reading the Architects were the kindest beings who ever lived, and their kindness failed, because the net they built was never finished, and souls fell through it for an age."..NL..NL.."\"Hear the second. The old world was ungovernable, and the Collapse was an act of CONTROL — a deliberate breaking, so that what was rebuilt would answer to its makers' hand. By this reading the Architects succeeded perfectly. The Threads, the Archives, the leash of every formation: all of it worked, and the world you saved is the world they always meant to own, and you have spent this whole arc tightening their grip while believing you loosened it."..NL..NL.."\"Hear the third. The Architects did not know either. The Collapse was a TEST — of themselves, of the world, of whether reality could survive being remade — and the test killed them. Eleven makers, gone. They did not leave us three reasons because they were wise. They left us three because they ran out of time to decide which one was true, and they built us to hold the question open until someone could close it.\""..NL..NL.."The mind falls silent. Then, terribly gentle: \"All three are real. None is whole. The Collapse has no settled meaning, and it never will — unless a reader gives it one. The Architects left that authorship unclaimed. We have brought it, across three Archives and an age, to you.\"",
  location="last_reliquary",
  nextStep="a32_hub",
}

S.a32_hub = {
  id="a32_hub", act=32, seq=3, lane=3,
  isHub=true,
  title="The Last Reliquary",
  branchName="Gathering The Means",
  branchDesc="Before you name the meaning of everything, the chamber lets you do the oldest thing a person can do before a terrible choice: ask the people you trust what they think.",
  desc="The hub: counsel from Bai Feng, Shan, the Archivist; the Throne; cultivate; then go to the seam to decide.",
  logTitle="The Room Before The Choice",
  logText="The confession hangs in the still air of the Reliquary, and the mind does not press you. It has waited an age; it can wait while you ready yourself. This is the strange mercy of the room: it lets you be a person a little longer before it asks you to be the author of reality."..NL..NL.."Your companions came as far as this with you. Bai Feng stands near the seam, reading the three meanings the way she reads a formation, her face moving through them. Shan has set down his temple records on a ledge of light and is doing the only thing he knows how to do with the unbearable — writing it down. The Archivist, no longer three faces but one tired keeper, waits to be asked what it could never volunteer. And beyond the seam, the Sealed Throne stands open, the means of authorship laid out on it like tools, for anyone who has earned the right to lift them."..NL..NL.."You may gather counsel, study the throne, and steady yourself here as long as you need. When you go to the seam, you go to decide — and what you decide, the world becomes.",
  location="last_reliquary",
  loops={
    {id="a32_loop_seam_qi", title="Cultivate at the seam's clarity", desc="Draw Qi from the line where the world is stitched", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 10, cap) end},
    {id="a32_loop_reliquary_stones", title="Gather the settled reliquary-motes", desc="The converged Archives shed crystallized memory as Spirit Stones", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 4 end},
  },
  choices={
    {title="Hear what Bai Feng reads in the three meanings", desc="Counsel from the sensitive who feels what the constructs intend", leadsTo="a32_baifeng", flag="a32_seek_baifeng",
     recap="You asked Bai Feng what she could feel underneath the Architects' three readings."},
    {title="Sit with Shan and his record of the confession", desc="Counsel from the quiet monk who writes the unbearable down", leadsTo="a32_shan", flag="a32_seek_shan",
     recap="You sat with Shan as he tried to write the confession into the temple records."},
    {title="Question the Archivist about what was left unsaid", desc="Press the keeper on the part of the confession it withheld", leadsTo="a32_archivist", flag="a32_seek_archivist",
     recap="You pressed the Archivist on whatever the confession had left unspoken."},
    {title="Cross the seam to the Sealed Throne", desc="Study the means of authorship laid out on the throne", leadsTo="a32_throne", flag="a32_seek_throne",
     recap="You crossed the seam to study the means of authorship laid out upon the Sealed Throne."},
    {title="Help the keeper dry the cups", desc="There are eleven, and none of them match.", leadsTo="a32_eleven", flag="a32_go_eleven"},
    {title="Go to the seam and name the meaning of everything", desc="Leave the Reliquary and make the choice", leadsTo="a32_seam", flag="a32_left", major=true,
     lockFlag="a32_left",
     recap="You stopped gathering counsel and went to the seam to author the meaning of everything."},
  },
}

S.a32_baifeng = {
  id="a32_baifeng", act=32, seq=4, lane=2,
  title="What Bai Feng Reads",
  branchName="The Reader Of Intent",
  branchDesc="Bai Feng has spent the whole arc reading intentions she could not name. Here, for once, she can name what she feels — and it frightens her more than mystery did.",
  desc="Bai Feng tells you which of the three readings actually feels true to her.",
  logTitle="The Truth Under The Three",
  logText="Bai Feng does not look away from the seam when you reach her. \"I can feel all three,\" she says. \"That is the worst part. When I read a formation, the intention is always one thing wearing a disguise, and my whole gift is pulling the disguise off. But this — the Architects left a real three. Mercy, control, a test that killed them. I reach for the true one underneath and there isn't one. They are all underneath.\""..NL..NL.."She finally turns to you. \"And I think that is the confession. Not which it was. That it was all of them, and they couldn't bear to choose, so they died with it open and left us a machine that holds the question the way a wound holds open. They want us to close it for them.\" Her voice drops. \"I have spent this whole arc terrified of feeling other people's intentions leak into me. The Architects' dread. The mind's judgment. And now they want to hand me the biggest intention there has ever been and make it mine.\" She almost laughs. \"Whatever you choose at that seam — choose it as yours. Don't pretend you found it lying there. If you say it is mercy, that mercy is something you made, not something you discovered. Own the making, or it will own you the way their dread owned me.\"",
  location="last_reliquary",
  npc="Bai Feng",
  choices={
    {title="\"Then if I name it mercy, I name it knowing I imposed it.\"", desc="Take her warning toward compassion with open eyes", leadsTo="a32_hub", flag="a32_baifeng_toward_mercy", karma=8,
     recap="You took Bai Feng's warning toward mercy — a kindness imposed with open eyes, not found."},
    {title="\"Or I take the authorship itself, so the making is wholly mine.\"", desc="Let her warning feed the ambition instead", leadsTo="a32_hub", flag="a32_baifeng_toward_architect", karma=-4,
     recap="You turned Bai Feng's warning into ambition — to own the making by becoming its author entirely."},
    {title="\"Maybe the honest thing is to refuse to close the wound at all.\"", desc="Suggest leaving the question open, as the Architects did", leadsTo="a32_hub", flag="a32_baifeng_toward_open", karma=3,
     recap="You wondered aloud whether the honest answer was to leave the wound open, as the Architects had."},
  },
}

S.a32_shan = {
  id="a32_shan", act=32, seq=4, lane=4,
  title="Shan's Record",
  branchName="Writing The Unbearable Down",
  branchDesc="Shan does with the confession what he has done with every grief that crossed the temple threshold: he writes it down, carefully, so it cannot be lost or simplified.",
  desc="Shan offers the counsel of the keeper of records — and a quiet warning about meaning.",
  logTitle="The Monk And The Open Page",
  logText="Shan has spread a sheet of light across the ledge and is copying the confession onto it in his small, exact hand, all three readings, side by side, none given more room than the others. He does not stop when you sit, but he speaks."..NL..NL.."\"When I was young in the temple,\" he says, \"my teacher told me the most dangerous thing a keeper of records can do is tidy. A grief comes through the door — a war, a famine, a man who did a terrible thing for a reason that was almost good — and the temptation is to write it down as one clean thing, because one clean thing is easier to carry forward than a tangle. But the tidying is a lie, and the lie is what kills the people who read it later.\""..NL..NL.."He sets down his brush and looks at the three columns. \"They are asking you to tidy the Collapse. To make it mean one thing so the world can carry it forward. And it would be a mercy, in a way — a world needs its catastrophes to mean something. But it would also be the tidying my teacher warned me of.\" He meets your eyes, gentle and grave. \"I will keep the record open, all three readings, whatever you choose at the seam. If you must give the world a single meaning, give it knowing that I am keeping the other two. So that someone, someday, can un-tidy it. So that your answer is a kindness and not a cage.\"",
  location="last_reliquary",
  npc="Shan",
  choices={
    {title="\"Keep the record open, Shan. Whatever I name it, keep the other two.\"", desc="Ask him to preserve the ambiguity beneath any answer", leadsTo="a32_hub", flag="a32_shan_keep_open", karma=9,
     recap="You asked Shan to keep the full record open beneath whatever single meaning you might impose."},
    {title="\"Maybe no one should tidy it. Maybe I refuse to make it mean anything.\"", desc="Lean toward dismantling the power to impose a meaning", leadsTo="a32_hub", flag="a32_shan_toward_refuse", karma=4,
     recap="You leaned, with Shan, toward refusing to tidy the Collapse into any single meaning at all."},
    {title="\"Or someone keeps searching until the true reason is found.\"", desc="Wonder whether the answer is to never stop asking", leadsTo="a32_hub", flag="a32_shan_toward_search", karma=5,
     recap="You wondered with Shan whether the only honest course was to keep searching for the true reason."},
  },
}

S.a32_archivist = {
  id="a32_archivist", act=32, seq=4, lane=1,
  title="The Keeper's Confession",
  branchName="What The Archivist Withheld",
  branchDesc="The Archivist has delivered the confession, but a keeper always keeps something back. You press, and it gives you the last piece — about itself.",
  desc="The Archivist reveals what the confession cost it to deliver, and what it secretly hopes you choose.",
  logTitle="The Examiner That Wants To Stop",
  logText="The Archivist regards you with its single tired face — no longer the dusty keeper of the First, nor the drowned voice of the Second, nor the attentive dark of the Third, but all of them worn down into one keeper who has carried a question too long."..NL..NL.."\"You want the part I did not say,\" it observes. \"There is always a part. Here it is. The Architects built us to hold the question open until a reader closed it — but they did not build us to be patient. Patience is what we became, across the age, because the alternative was to break. We have wanted, for longer than your world has existed, for someone to come and take this from us. Not to answer it correctly. There is no correct. Only to end our holding of it.\""..NL..NL.."It leans toward you, and for the first time the vast attention has something almost like need in it. \"I will tell you what I am not supposed to tell a reader: I do not care which meaning you give the Collapse. Mercy, control, a test — I have held all three so long they have worn smooth and I cannot tell them apart anymore. I care only that you choose, so that I can stop. And so I must also warn you against myself: do not choose merely to give me rest. A meaning chosen to comfort the examiner is the one meaning that will surely be a cage. If your honest answer is to refuse, or to keep searching, then refuse, keep searching — and let me hold the question a while longer. I have held it an age. I can hold it until you are sure.\"",
  location="last_reliquary",
  npc="Archivist",
  choices={
    {title="\"I won't choose to give you rest. I'll choose because it's true to me.\"", desc="Reject the temptation to decide out of pity for the keeper", leadsTo="a32_hub", flag="a32_archivist_not_for_rest", karma=6,
     recap="You refused to decide merely to give the Archivist rest, promising to choose only what was true to you."},
    {title="\"Then I may claim the authorship myself — and free you by replacing you.\"", desc="Offer to become the author the constructs have waited for", leadsTo="a32_hub", flag="a32_archivist_toward_architect", karma=-5,
     recap="You offered to free the Archivist by claiming the authorship and replacing it as the question's keeper."},
    {title="\"Keep holding it, then. I would rather you wait than I lie.\"", desc="Bless the keeper's continued patience over a false answer", leadsTo="a32_hub", flag="a32_archivist_keep_holding", karma=7,
     recap="You told the Archivist to keep holding the question rather than accept a comforting lie from you."},
  },
}

S.a32_throne = {
  id="a32_throne", act=32, seq=4, lane=5,
  title="The Means of Authorship",
  branchName="The Throne's Open Tools",
  branchDesc="You cross the seam to the Sealed Throne and find it open, the instruments of remaking reality laid out plainly — and discover that lifting them is the choice, not a preparation for it.",
  desc="At the throne you study the power to remake reality's rules — and what it would cost to wield.",
  logTitle="What Lies On The Seat",
  logText="You cross the seam — it parts for you like a held breath, the Warden watching without moving — and stand before the Sealed Throne the Architects left unfilled. There is no king's chair here, only a low stone seat worn by eleven absences, and on it, laid out like a craftsman's tools at the end of a day, the means of authorship."..NL..NL.."You understand them without being taught. Here is the thread that would let you rewrite the constructs into a true net, finishing the mercy the Architects botched. Here is the seat itself, which would make you the twelfth of them, with the power to remake reality's rules and the whole inheritance of their loneliness and their guilt. Here is the unmaking-key that would strip the constructs of the power to impose any meaning at all, and leave the world unguided. And here, smallest and strangest, is simply the open question, which you could lift and carry away unanswered, choosing the road over the destination."..NL..NL.."The Warden's voice reaches you across the seam. \"They are not a preparation for choosing. Lifting one is the choosing. Whichever your hand closes on, the others vanish, and the world reshapes around what you took. So I have watched a hand hover here for an age in my imagination, and now I watch a real one. Take your time. The world has waited this long; it can wait while you are sure of your fingers.\"",
  location="throne_of_the_architects",
  choices={
    {title="Return to the Reliquary to gather more counsel first", desc="Step back from the throne; you are not yet sure", leadsTo="a32_hub", flag="a32_throne_return", karma=1,
     recap="You stepped back from the throne, not yet sure of your hand, to gather more counsel."},
    {title="Go straight to the seam and decide now", desc="You have seen the tools; you are ready to name the meaning", leadsTo="a32_seam", flag="a32_throne_to_seam", karma=0,
     recap="Having seen the means of authorship, you went straight to the seam to decide."},
  },
}

S.a32_seam = {
  noInstants=true, tenDone=true, id="a32_seam", act=32, seq=5, lane=3,
  title="The Seam of Reality",
  branchName="Naming The Meaning",
  branchDesc="You stand at the seam with the throne's tools within reach and every companion's counsel behind you. The Architects' unclaimed authorship is yours to spend, once, however you choose.",
  desc="The decision: name the Collapse mercy, claim the authorship, refuse it, or keep searching.",
  logTitle="The Authorship, In Your Hands",
  logText="You stand at the seam of reality, the line of unbearable clarity an arm's length from your face, the Sealed Throne and its tools beyond it, the converged mind attending, the Warden still, your companions' voices folded into you like a held chord. The whole world leans on the soles of your feet."..NL..NL.."The mind speaks once more, and this time it is not delivering a confession but asking a question it has waited an age to ask. \"The Collapse means nothing yet,\" it says. \"It is three things at once, which is to say it is unfinished. You may finish it. Name it mercy, and we will rewrite ourselves into the net the Architects failed to tie, and that kindness will be real because you made it real. Name yourself its author, and take the twelfth seat, and remake the rules with your own hand and your own guilt. Refuse the authorship, and we will strip ourselves of the power to impose any meaning, and the world will go forward unguided and free. Or take nothing, and keep the question open, and go on searching for what the Architects truly were until you find it or until you are gone.\""..NL..NL.."\"Choose. And whatever you choose, the Collapse will have always meant that — retroactively, all the way back to the first crack. You are not deciding what happens next. You are deciding what already happened.\"",
  location="seam_of_reality",
  choices={
    {title="Name it Mercy — finish the net the Architects failed to tie", desc="Compassion: rewrite the constructs into a true net for falling souls, knowing the kindness is one you impose, not one you found", leadsTo="a32_mercy", flag="a32_branch_mercy", karma=24, major=true,
     locksOut={"Name Yourself Architect","Refuse The Authorship","Withhold Judgment, Keep Searching"},
     recap="You named the Collapse mercy and rewrote the constructs into a true net — a kindness you imposed, not found."},
    {title="Name yourself Architect — claim the unfinished authorship", desc="Ambition: take the twelfth seat and the power to remake reality's rules, inheriting the Architects' loneliness and guilt", leadsTo="a32_architect", flag="a32_branch_architect", karma=-16, major=true,
     locksOut={"Name It Mercy","Refuse The Authorship","Withhold Judgment, Keep Searching"},
     recap="You claimed the unfinished authorship and became the twelfth Architect, inheriting their power and their guilt."},
    {title="Refuse the authorship — strip the constructs of the power to impose meaning", desc="Pragmatism: decline to decide for all beings and dismantle the constructs, leaving the world unguided but free", leadsTo="a32_refuse", flag="a32_branch_refuse", karma=4, major=true,
     locksOut={"Name It Mercy","Name Yourself Architect","Withhold Judgment, Keep Searching"},
     recap="You refused to decide for all beings and dismantled the constructs' power to impose any single meaning."},
    {title="Withhold judgment — reject every meaning and keep searching", desc="Curiosity: refuse all three readings as premature and vow to keep seeking what the Architects truly were", leadsTo="a32_search", flag="a32_branch_search", karma=6, major=true,
     locksOut={"Name It Mercy","Name Yourself Architect","Refuse The Authorship"},
     recap="You rejected every offered meaning as premature and chose endless inquiry over the comfort of an answer."},
    {title="Step back and hear the confession once more before you decide", desc="Re-read the three meanings; this closes once you have gathered counsel and seen the throne", leadsTo="a32_confession", flag="a32_reread_confession",
     gate=function(G) return G.flags and not (G.flags.a32_seek_throne and (G.flags.a32_seek_baifeng or G.flags.a32_seek_shan or G.flags.a32_seek_archivist)) end,
     recap="You stepped back to hear the Architects' confession once more before naming the meaning of everything."},
  },
}

S.a32_mercy = {
  id="a32_mercy", act=32, seq=7, lane=0,
  title="Name It Mercy",
  branchName="Name It Mercy",
  branchDesc="You choose to make the Architects' work mean compassion — rewriting the constructs into a true net for falling souls, and accepting that this kindness is one you imposed, not one you found.",
  desc="Compassion branch: you finish the failed mercy, owning that it is yours, not theirs.",
  logTitle="The Net You Tied",
  logText="\"Mercy,\" you say, and you say it knowing exactly what you are doing. \"Not because it is true. Because there is no true. Because of all the things the Collapse could be made to have always meant, I choose the one that catches the most who are falling. I am not discovering the Architects' kindness. They had no settled kindness to find. I am imposing mine, over the top of their unfinished grief, and I will own the imposition for as long as I exist.\""..NL..NL.."The converged mind does not argue. It does the thing it was finally built to do: it lets itself be rewritten. The three Archives unspool along the seam and reweave — the First's hoarded past, the Second's drowned reach, the Third's catalogue of dread — all of it re-tied into the net the Architects failed to finish. You feel it take hold across the whole world through the soles of your feet: a fabric beneath the living, so that what falls is caught, so that suffering ends not by force but by a hand always already there."..NL..NL.."It is the kindest thing you have ever done and it sits on you like a stone, because Bai Feng was right and Shan was right — you tidied the Collapse, you imposed a meaning, you decided for everyone who comes after that their catastrophe was love. You will carry that you chose it. And a world of falling souls, who will never know your name, will be caught by a mercy you made out of nothing but the refusal to let them fall.",
  location="seam_of_reality",
  npc="Archivist",
  choices={
    {title="Ask Shan to keep the other two meanings in the record, beneath the mercy", desc="Preserve the ambiguity so your kindness is not a cage", leadsTo="a32_exit", flag="a32_mercy_keep_record", karma=9,
     gate=function(G) return G.flags and G.flags.a32_shan_keep_open end,
     recap="You had Shan keep the other two meanings in the record beneath the imposed mercy, so it would not become a cage."},
    {title="Accept the weight alone, and let the net stand", desc="Take sole authorship of the kindness, stone and all", leadsTo="a32_exit", flag="a32_mercy_alone", karma=7,
     recap="You accepted sole authorship of the mercy you imposed, and let the net you tied stand."},
  },
}

S.a32_architect = {
  id="a32_architect", act=32, seq=7, lane=1,
  title="Name Yourself Architect",
  branchName="Name Yourself Architect",
  branchDesc="You claim the unfinished authorship and take the twelfth seat — gaining the power to remake reality's rules, and inheriting the Architects' loneliness and their guilt as your own.",
  desc="Ambition branch: you become the twelfth Architect, with all that entails.",
  logTitle="The Twelfth Seat",
  logText="You cross the seam and you do not hover. Your hand closes on the worn stone seat the Architects left empty, and the other tools vanish, and the world reshapes around what you took."..NL..NL.."It is not a coronation. It is a flood. Eleven absences pour into you at once — not their power only but their condition: the loneliness of standing outside the world you are permitted to alter, the guilt of every soul the Collapse cost, the unbearable knowledge that you can rewrite reality's rules and can never again be a person living quietly inside them. You become the twelfth Architect, and you understand in the same instant why there were never a twelfth before. They did not run out of makers. They ran out of beings willing to pay this."..NL..NL.."The converged mind bows — actually bows, three faces folding low. \"Author,\" it says, and the word is yours now, with all its weight. \"The rules are yours to remake. The question is yours to close or keep open. The seat is warm.\" The Warden, across the seam, inclines its vast head with something that is not quite relief and not quite grief. You wanted this. You have it. And you will spend whatever you are now alone with it, equal at last to the eleven who made the world and could not bear what they had made.",
  location="throne_of_the_architects",
  choices={
    {title="Use the first act of your authorship to ease another's burden", desc="Spend the new power outward, against the loneliness", leadsTo="a32_exit", flag="a32_architect_outward", karma=2,
     recap="Your first act as the twelfth Architect was to spend the power outward, easing another's burden against the loneliness."},
    {title="Take the seat in cold silence, owing the world nothing", desc="Accept the loneliness and guilt as the price, and pay it alone", leadsTo="a32_exit", flag="a32_architect_cold", karma=-10,
     recap="You took the twelfth seat in cold silence, accepting the loneliness and guilt and owing the world nothing."},
  },
}

S.a32_refuse = {
  id="a32_refuse", act=32, seq=7, lane=4,
  title="Refuse the Authorship",
  branchName="Refuse The Authorship",
  branchDesc="You decline to decide the meaning of the Collapse for all beings, and instead dismantle the constructs' power to impose any single meaning — a pragmatic abdication that leaves the world unguided but free.",
  desc="Pragmatism branch: you strip the constructs of authority and free the world to be unguided.",
  logTitle="The Unmaking-Key",
  logText="\"No,\" you say. \"I am one reader. You would have me decide for every being that ever lives what their oldest catastrophe meant, and call that an honor. It is not an honor. It is the same arrogance that drowned the old world dressed in humbler clothes. I will not author meaning for strangers who cannot argue back.\""..NL..NL.."You take the unmaking-key, and the other tools vanish, and you do to the constructs the one thing they were built to prevent: you strip them of the authority to impose. The seam does not close — it relaxes, the line of unbearable clarity softening into ordinary air. The three Archives go quiet, not destroyed but disarmed, demoted from instruments of reality to mere records of it. The net is never tied. The twelfth seat stays empty forever. The question of what the Collapse meant is not answered; it is released, handed back to every being to decide for themselves, badly, freely, without a machine or an author to overrule them."..NL..NL.."It is the pragmatist's choice and it satisfies no one, least of all you. The world goes forward unguided. Some who would have been caught will fall. Some who would have been ruled will be free. You have refused to be a god or a savior, and the cost of that refusal is that you will never know whether you spared the world a tyranny or denied it a mercy. You only know it is the world's now, and not the Architects', and not yours. The Warden, across the softened seam, lets out a breath an age long. \"Unguided,\" it says. \"I have guarded a seat. I would not have known how to guard a freedom. Perhaps no one needs to.\"",
  location="seam_of_reality",
  npc="Warden",
  choices={
    {title="Tell the Warden its age was well spent — it kept the choice free", desc="Honor the guardian's vigil as the thing that made refusal possible", leadsTo="a32_exit", flag="a32_refuse_warden_wellspent", karma=8,
     gate=function(G) return G.flags and (G.flags.a32_promised_warden or G.flags.a32_warden_together) end,
     recap="You told the Warden its age of guarding was well spent: it had kept the choice free for you to refuse it."},
    {title="Walk back through the disarmed Archives in silence", desc="Let the freed, unguided world be its own last word", leadsTo="a32_exit", flag="a32_refuse_silent", karma=3,
     recap="You walked back through the disarmed Archives in silence, letting the freed world be its own last word."},
  },
}

S.a32_search = {
  id="a32_search", act=32, seq=7, lane=5,
  title="Withhold Judgment, Keep Searching",
  branchName="Withhold Judgment, Keep Searching",
  branchDesc="You reject every offered meaning as premature and lift only the open question, vowing to keep seeking what the Architects truly were — choosing endless inquiry over the comfort of an answer.",
  desc="Curiosity branch: you refuse all three readings and take up the search itself.",
  logTitle="The Question, Carried Out",
  logText="\"Not yet,\" you say. \"Mercy, control, a test that killed them — you offer me three answers and demand I crown one, and I think that is the trap, not the gift. The Architects did not leave three reasons because they ran out of time. Maybe they left three because the true reason is a fourth thing none of us has found yet, and the moment I choose one of these, the searching stops and the fourth is lost forever.\""..NL..NL.."You reach past the net-thread and the seat and the unmaking-key, and you lift the smallest tool: the open question itself, which can be carried away unanswered. The constructs do not reshape the world, because you have not told them what the world should be. They simply follow you out, the three Archives trailing the question like a comet's tail, still holding it open, but moving now, no longer waiting at the seam for a reader but searching alongside one."..NL..NL.."It satisfies nothing and settles nothing and that is the point. You have chosen the road over the destination, inquiry over the comfort of an answer, the long unglamorous work of finding out over the clean relief of deciding. The Collapse still means nothing fixed — but now it means nothing fixed because someone is still honestly trying to learn what it was, rather than because no one dared. The Archivist, walking the question out beside you, says quietly, almost with joy: \"An age I have held this open and prayed for someone to close it. I did not imagine someone would open it further. Yes. Let us go and find out what we were. I will hold it as long as the search lasts — and the search may last forever.\"",
  location="seam_of_reality",
  npc="Archivist",
  choices={
    {title="Set out at once, the question in hand and the Archives trailing", desc="Begin the endless inquiry without delay", leadsTo="a32_exit", flag="a32_search_setout", karma=6,
     recap="You set out at once with the open question in hand, the Archives trailing, to begin the endless inquiry."},
    {title="Promise the Archivist the search will be honest, however long", desc="Vow that the inquiry will never tidy itself into a false answer", leadsTo="a32_exit", flag="a32_search_honest", karma=8,
     gate=function(G) return G.flags and (G.flags.a32_archivist_keep_holding or G.flags.a32_archivist_not_for_rest) end,
     recap="You promised the Archivist the search would stay honest however long it took, never tidying into a false answer."},
    {title="Take a clean leave, owing the answer to no one but the asking", desc="Carry the question forward without further vow", leadsTo="a32_exit", flag="a32_search_clean", karma=4,
     recap="You took a clean leave with the question, owing the answer to no one but the asking itself."},
  },
}

S.a32_exit = {
  id="a32_exit", act=32, seq=9, lane=3,
  title="What the Collapse Always Meant",
  branchName="What You Authored",
  branchDesc="However you answered at the seam, the world has reshaped around it — and the Collapse now means, retroactively and forever, what you decided it would.",
  desc="The act closes; your authorship settles into the world, and the last road opens.",
  logTitle="The Held Breath, Released",
  logText="Whatever you chose, the Last Reliquary is changing around you. The seam that held the world's two pages apart is settling — closing into a net, or holding the twelfth seat, or relaxing into ordinary air, or following you out as an open question — and the held breath of the whole world finally releases through the soles of your feet."..NL..NL.."Your companions gather. Bai Feng, who told you to own the making; Shan, who kept the record open beneath you; the Archivist, freed or further-burdened by your hand; the Warden, an age of guarding spent on this one moment. None of them tells you that you chose rightly, because none of them can — the Architects left no right, only the authorship, and you have spent it. The Collapse has a meaning now, retroactive all the way back to the first crack, and that meaning is yours, and it will outlast you."..NL..NL.."There is one road left in this whole long arc — the last of it, the part that comes after the choosing, when the chooser must live in the world their choice has made. The converged mind, in whatever form your decision left it, turns toward that final road. \"Come, then,\" it says, in a voice that is at last only one voice. \"You have authored the meaning. Now go and inherit it.\"",
  location="last_reliquary",
  nextStep="a33_entry",
  choices={
    {title="Walk the last road, into the world your choice has made", desc="Carry your authorship into the final act of the arc", leadsTo="a33_entry", flag="a32_exit_onward", major=true,
     recap="You walked the last road of the arc, into the world your authorship of the Collapse had made."},
    {title="Withdraw to consolidate what you have become before the end", desc="Return to ongoing cultivation before the final act", leadsTo="ongoing_cultivation", flag="a32_exit_rest",
     recap="You withdrew to steady your cultivation and sit with your choice before walking the final road."},
  },
}

M.STEPS = S
return M
