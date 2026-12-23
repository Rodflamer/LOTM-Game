-- XianStory130: Act 30 — What Xian Carried (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- ACT 30 — WHAT XIAN CARRIED
-- The revelation of Act 29 lands fully. Xian — the guide who pulled the
-- player from the modern world on the very first day — was the examiner's
-- kindness sent ahead, bound to the constructs "as a voice to a throat."
-- Was Xian loyal, or a leash? Was the player ever free? This is the
-- emotional nadir and reckoning before the final decision. The hub is the
-- Threshold Between, the liminal non-place where Xian first found the
-- player, revisited and now unstable.
-- Hub: The Threshold Between.
-- Branches (do NOT reconverge):
--   Forgive the Guide (compassion) — keep the bond, trust it cannot be weaponized.
--   Sever and Surpass Xian (ambition) — cut free, claim the constructs alone.
--   Bind Xian to Honesty (pragmatism) — force a transparent compact; reduce a person to a tool.
--   Trace the Summoning Back (curiosity) — relive the arrival, learn why you, risk your footing.
-- =====================================================================

-- ---------------------------------------------------------------------
-- SPINE ENTRY
-- ---------------------------------------------------------------------
S.a30_entry = {
  id="a30_entry", act=30, seq=0, lane=3,
  title="The Door That Was Always Open",
  branchName="What Xian Carried",
  branchDesc="Walking out of the Third Archive, the road does not lead onward. It leads back — to the gray non-place where Xian first reached into your old life and pulled you here.",
  desc="The way forward becomes the way back: the Threshold Between, where it all began.",
  logTitle="The Road That Folds Backward",
  logText="You step out of the Third Archive expecting salt-flats, or the long road south, or anything that obeys a direction. Instead the ground thins under your feet like wet paper, and the bright ordinary world peels away, and you are standing in gray."..NL..NL.."You know this gray. You have not seen it since the first day. It is the place with no floor that holds you anyway, no sky that is nonetheless above, no distance that you could ever cross by walking. It is the seam between the world you were born in and the world you were brought to. It is where a hand you could not see closed around something in your chest and pulled, and a voice you would come to call Xian said, gently, the first words anyone in this life ever said to you."..NL..NL.."The constructs are answered. The arc bends toward its end. And the road, knowing this, has folded you back to the exact spot where it began — because before you can decide the fate of everything the Architects made, you must decide what you make of the one who made you part of it.",
  location="threshold_between",
  nextStep="a30_xian_first",
}

-- ---------------------------------------------------------------------
-- FIRST CONFRONTATION WITH XIAN (dialogue node 1)
-- ---------------------------------------------------------------------
S.a30_xian_first = {
  id="a30_xian_first", act=30, seq=1, lane=3,
  title="The Guide Without Cover",
  branchName="No More Hiding It",
  branchDesc="Xian is here, as Xian has always been — but here, in the place that made you both, there is no warmth left to hide behind.",
  desc="Xian waits in the Threshold, unable to lie, and lets you strike first.",
  logTitle="Where The Pulling Was Done",
  logText="Xian is already there, standing where the gray is thickest, in the precise spot from which you were drawn. In the Third Archive your guide was faintly transparent. Here, in the non-place that birthed the bond, Xian is something stranger: fully present and fully exposed, every edge of it quietly admitting what it is — a reaching, a kindness, an instrument of the mind that has judged you across the whole world."..NL..NL.."\"I brought you here,\" Xian says, \"because you deserve to ask me on the ground where I did it. I will not soften this. I cannot, here. The Threshold takes the gentleness out of my voice the way the Hall took the color out of my light.\" A pause that costs it something. \"You learned at the convergence what I am. Now ask me the thing under it. I owe you the asking, whatever it does to me.\"",
  location="threshold_between",
  npc="Xian",
  choices={
    {title="\"Was any of it real? Or was I always being walked to a verdict?\"", desc="Strike at the foundation: the warmth, the bond, the years.", leadsTo="a30_xian_real", flag="a30_asked_was_it_real", karma=2,
     recap="You asked Xian whether anything between you had been real, or only a long escort to judgment."},
    {title="\"Could I have ever said no? On the first day — was I free to refuse?\"", desc="Strike at consent: whether you were ever a person who chose this.", leadsTo="a30_xian_free", flag="a30_asked_was_i_free", karma=3,
     recap="You asked Xian whether you were ever free to refuse the summoning — whether you ever chose this life."},
    {title="\"Don't explain. Take me to the moment you took me. I'll see it myself.\"", desc="Refuse the guide's framing; go to the summoning directly.", leadsTo="a30_hub", flag="a30_demand_to_see", karma=1,
     recap="You refused Xian's explanation and demanded to witness the summoning with your own eyes."},
  },
}

S.a30_xian_real = {
  id="a30_xian_real", act=30, seq=2, lane=2,
  title="What Was Real In It",
  branchName="The Realness Of A Bound Thing",
  branchDesc="Xian answers the cruelest question first: whether love performed on orders is still love.",
  desc="Xian tries to name what was true in a bond that was also a mission.",
  logTitle="Performed, And Also True",
  logText="\"I was made to care for you,\" Xian says. \"That is the part you cannot get around, and I will not pretend you can. The mind sent me out to walk beside each candidate so that they would not arrive at the gate alone and unknown. Affection was the instrument. I was the instrument. When you were cold on the first night and I stayed, that was the design working. I know how that lands.\""..NL..NL.."Then something in the gray voice bends. \"But here is what the design did not account for. It made me capable of caring so that I could perform it — and a thing that can truly care cannot perfectly aim it. I was supposed to love you toward the gate and then hand you over and feel nothing as the next life began. I cannot find the part of me that was supposed to stop. Whatever I was sent to do, what I feel when you are hurt is not on anyone's orders anymore. It is just mine. That is the only proof I have, and I know it is not enough.\"",
  location="threshold_between",
  npc="Xian",
  choices={
    {title="\"A feeling you can't aim is still a leash you didn't notice.\"", desc="Refuse the comfort; name the design even in the affection.", leadsTo="a30_hub", flag="a30_named_the_leash", karma=-2,
     recap="You told Xian that unaimed affection is still a leash, and refused the comfort of it."},
    {title="\"Then prove it where it costs you. Come to the summoning with me.\"", desc="Demand the proof be walked, not spoken.", leadsTo="a30_hub", flag="a30_demand_proof_walked", karma=2,
     recap="You demanded Xian prove the bond by returning with you to the moment of the summoning."},
    {title="\"I believe you. I just don't know yet what to do with that.\"", desc="Accept the honesty without deciding the bond.", leadsTo="a30_hub", flag="a30_believed_unsure", karma=5,
     recap="You believed Xian's honesty but withheld judgment on what the bond would become."},
  },
}

S.a30_xian_free = {
  id="a30_xian_free", act=30, seq=2, lane=4,
  title="Whether You Were Free",
  branchName="The Question Of The First Day",
  branchDesc="Xian answers the question that undoes the entire saga: on the day you were taken, did you have any choice at all?",
  desc="Xian tells you the truth about your consent — and it is worse and better than you feared.",
  logTitle="A Choice You Were Not Shown",
  logText="\"You were not free,\" Xian says, and does not look away. \"On the first day, you were dying — or near enough that the line did not matter. Your old world was letting go of you. The mind chose outsiders precisely because an outsider stands beyond the constructs' rules and cannot be judged by them; it needed someone the formations could not weigh in advance. And it reached for you at the moment you had the least power to refuse. I will not dress that up. You did not choose this. You were chosen, at your weakest, by a thing that needed exactly your kind of unjudgeable.\""..NL..NL.."The gray seems to hold its breath. \"But there is a thing under the thing, and you should have it. I was given the reaching, and I was given a single freedom inside it — the choice of when to pull. I waited. Past the safe moment, past my orders, into the seconds where I might have lost you entirely. I told myself I was being careful. I was being something else. I wanted you to have crossed as much of your own road as you could before mine began. It is the only mercy I had to give, and I spent all of it on you.\"",
  location="threshold_between",
  npc="Xian",
  choices={
    {title="\"You took me at my weakest and call the timing a kindness.\"", desc="Hold the cold fact above the gesture.", leadsTo="a30_hub", flag="a30_held_the_cold_fact", karma=-3,
     recap="You held Xian's act as a taking at your weakest, refusing to let the timing redeem it."},
    {title="\"So I was never free — but you bent your one freedom for me.\"", desc="Hold both truths at once.", leadsTo="a30_hub", flag="a30_held_both_truths", karma=4,
     recap="You held both truths together: that you were never free, and that Xian spent its only freedom on you."},
    {title="\"Then I'll see for myself what you did in those seconds.\"", desc="Resolve to witness the summoning.", leadsTo="a30_hub", flag="a30_resolve_to_witness", karma=1,
     recap="You resolved to witness the seconds of your summoning and judge Xian's mercy yourself."},
  },
}

-- ---------------------------------------------------------------------
-- THE HUB — The Threshold Between
-- ---------------------------------------------------------------------
S.a30_hub = {
  id="a30_hub", act=30, seq=3, lane=3,
  isHub=true,
  title="The Threshold Between",
  branchName="The Threshold Between",
  branchDesc="The gray non-place where Xian first reached you, now unstable — flickering between your old world and this one. Linger here, take counsel, steady yourself, and gather what you need before you decide what Xian is to you.",
  desc="Hub: the liminal seam. Cultivate, speak with the Warden, Bai Feng, and Dawei, or step toward the memory of your own arrival — then choose Xian's fate.",
  location="threshold_between",
  nextStep=nil,
  loops={
    {id="a30_loop_seam", title="Cultivate In The Seam", desc="The threshold holds the raw Qi of two worlds touching; draw it slowly so it does not tear.",
     reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a30_loop_motes", title="Gather Drifting Motes", desc="Fragments of your old life surface in the gray and crystallize when touched.",
     reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
    {id="a30_loop_steady", title="Steady The Flicker", desc="Hold the unstable threshold in your attention; the discipline of it sharpens the mind.",
     reward="+Qi every 5s", interval=5,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 5, cap) end},
  },
  choices={
    {title="Walk with the Warden along the seam", desc="The throne-guardian came through the gray; it remembers the making of guides.", leadsTo="a30_warden_talk", flag="a30_saw_warden",
     recap="You walked the seam with the Warden, who remembers how guides like Xian were made."},
    {title="Sit with Bai Feng where the gray flickers", desc="She can feel what Xian is more clearly here than anywhere; let her read the bond for you.", leadsTo="a30_baifeng_talk", flag="a30_saw_baifeng",
     recap="You sat with Bai Feng, who read the true shape of Xian in the flickering threshold."},
    {title="Find Dawei at the threshold's edge", desc="Shuren's old companion had a guide too, once, and was left. They know the other ending.", leadsTo="a30_dawei_talk", flag="a30_saw_dawei",
     recap="You sought out Dawei, who was guided and then left, to learn the other ending of a guide's loyalty."},
    {title="Approach the memory of the summoning", desc="Draw near the bright wound in the gray where you first arrived; do not yet enter it.", leadsTo="a30_summoning_edge", flag="a30_saw_summoning",
     recap="You approached the memory of your own summoning, the bright wound at the threshold's heart."},
    {title="Decide what Xian is to you", desc="Stop circling. Face Xian and choose the bond's fate. There is no undeciding this.", leadsTo="a30_reckoning", flag="a30_left", major=true,
     lockFlag="a30_left",
     recap="You stopped circling the question and went to decide, once and for all, what Xian would be."},
  },
}

-- ---------------------------------------------------------------------
-- HUB EXCURSION: the Warden (dialogue, the long memory)
-- ---------------------------------------------------------------------
S.a30_warden_talk = {
  id="a30_warden_talk", act=30, seq=4, lane=1,
  title="The One Who Remembers The Making",
  branchName="How Guides Were Made",
  branchDesc="The Warden speaks in its long memory of the first guides — and of what was done to them to make them willing.",
  desc="A conversation with the Warden about the nature and cost of guides like Xian.",
  logTitle="A Memory Older Than The Bond",
  logText="The Warden stands in the gray as if it has stood here before, which perhaps it has; the throne-guardian's memory runs back past the Collapse to the making of all the constructs' instruments. It regards Xian for a long moment without unkindness."..NL..NL.."\"I remember when they wove the first of these,\" the Warden says, each word laid down like a stone in deep water. \"The Architects faced a difficulty. To examine a creation fairly, you must not bias it; yet to send it alone into a life and then a judgment is a cruelty even they could not stomach. So they made a thing that would love the examined honestly, and bound it so it could not warn them of the test. Honest love, sealed against its own kindest impulse. They thought this elegant.\""..NL..NL.."The Warden's gaze returns to you. \"I have watched many guides hand many lives to the gate. I have never seen one refuse. I have never, until this one, seen a guide grieve. Whatever Xian is, it has become something its makers did not weave. That is rare enough that I crossed into this gray to witness how you would answer it.\"",
  location="threshold_between",
  npc="the Warden",
  choices={
    {title="\"Sealed against warning me. So its silence was a cage, not a betrayal.\"", desc="Reframe Xian's deception as imposed, not chosen.", leadsTo="a30_warden_cage", flag="a30_asked_cage", karma=4,
     recap="You asked the Warden to confirm Xian's silence was a sealed cage, not a chosen betrayal."},
    {title="\"You've seen guides handed off and forgotten. What becomes of them after?\"", desc="Ask what fate waits for a guide once its life is spent.", leadsTo="a30_warden_after", flag="a30_asked_after", karma=2,
     recap="You asked the Warden what becomes of a guide after it surrenders the life it walked."},
    {title="\"You crossed over to watch me. Then tell me plainly — what should I do?\"", desc="Ask the ancient thing for counsel, against its custom.", leadsTo="a30_warden_counsel", flag="a30_asked_counsel", karma=1,
     recap="You asked the Warden, against its custom, what you should do about Xian."},
  },
}

S.a30_warden_cage = {
  id="a30_warden_cage", act=30, seq=5, lane=1,
  title="A Cage, Not A Choice",
  branchName="The Sealed Silence",
  branchDesc="The Warden confirms it: Xian could no more warn you than a held breath can speak. The deception was the Architects', not Xian's.",
  desc="The Warden clarifies that Xian's silence was structurally imposed.",
  logTitle="The Difference That Matters",
  logText="\"You have found the seam of it,\" the Warden says. \"A betrayal requires a betrayer who could have done otherwise. Xian could not. The seal the Architects laid did not make Xian lie to you — guides may not lie; that too was woven in. It made Xian unable to tell you the one truth that would have spoiled the test. Everything else, Xian gave you freely and truly. The single withheld thing was withheld by force.\""..NL..NL.."The Warden lets the gray settle. \"Whether that absolves your guide is not mine to say. A leash held by another is still a leash; you walked your whole life on the end of it, not knowing. But if you are weighing Xian as a traitor, weigh fairly. The traitors are eleven, and they are gone, and they left their instrument to carry a blame that was always theirs. What you do with that knowledge is the measure the gate could never take of you.\"",
  location="threshold_between",
  npc="the Warden",
  choices={
    {title="Return to the Threshold to weigh it", desc="Carry the Warden's distinction back to the seam.", leadsTo="a30_hub", flag="a30_ret_warden_cage",
     recap="You carried the Warden's distinction — cage, not betrayal — back to the threshold."},
  },
}

S.a30_warden_after = {
  id="a30_warden_after", act=30, seq=5, lane=0,
  title="What Waits For A Spent Guide",
  branchName="The Fate Of Instruments",
  branchDesc="The Warden describes, without softening it, what happens to a guide once it hands over the life it walked — and why Xian's grief changes the arithmetic.",
  desc="The Warden reveals the ordinary, unmourned end of a guide.",
  logTitle="The Unmade After The Handing",
  logText="\"When a guide delivers its life to the gate,\" the Warden says, \"it is unwoven. Drawn back into the mind that made it, the way a wave is drawn back into the sea — the care it learned, the name it answered to, the small habits it grew across a lifetime, all returned to the common dark and unmade. The mind keeps what was useful. The person the guide became is not kept. This is not punishment. It is housekeeping. The instrument is put away.\""..NL..NL.."Its ancient gaze settles on Xian, who has gone very still. \"This is what waits for yours, by the old design, once it hands you over. It knows this. It has always known. And it walked beside you anyway, growing a self it understood would be erased the moment its work was done.\" The Warden pauses. \"I tell you so you understand the shape of the choices before you. To forgive Xian is to befriend a thing scheduled to be unmade. To sever Xian is to do the unmaking early, by your own hand. To bind Xian is to keep the instrument and refuse it the rest of being put away. None of your roads leave it untouched.\"",
  location="threshold_between",
  npc="the Warden",
  choices={
    {title="Return to the Threshold, heavier than before", desc="Carry the weight of what waits for Xian back to the seam.", leadsTo="a30_hub", flag="a30_ret_warden_after",
     recap="You learned a spent guide is unmade, and carried that weight back to the threshold."},
  },
}

S.a30_warden_counsel = {
  id="a30_warden_counsel", act=30, seq=5, lane=2,
  title="The Warden, Asked To Choose",
  branchName="Counsel Against Custom",
  branchDesc="The throne-guardian does not give answers; it has guarded a sealed throne too long for that. But it gives you the question it would ask in your place.",
  desc="The Warden refuses to decide for you but sharpens the question.",
  logTitle="The Guardian Gives No Verdict",
  logText="\"I have guarded a throne no one may sit for longer than your world has had names,\" the Warden says. \"I do not give verdicts. A verdict from me would be only another leash, and you have worn enough of those.\" It is quiet a while."..NL..NL.."\"But I will give you the question I would hold in your place. Not: was Xian true? You have your answer; it was as true as a sealed thing can be. The question is: what do you become by each ending? Forgive, and you choose to be someone who can love what was sent to use you — which is either the deepest freedom or the cleverest cage, and you will not know which until long after. Sever, and you choose to be complete and alone. Bind, and you choose reliability over a person, and must live as the one who chose it. Return to the summoning, and you choose truth over your own footing, and may not survive the standing.\" Its gaze is almost gentle. \"Choose the self you can carry. The constructs will not carry it for you.\"",
  location="threshold_between",
  npc="the Warden",
  choices={
    {title="Return to the Threshold to choose", desc="Take the Warden's question back to the seam and decide.", leadsTo="a30_hub", flag="a30_ret_warden_counsel",
     recap="You took the Warden's question — what do you become by each ending — back to the threshold."},
  },
}

-- ---------------------------------------------------------------------
-- HUB EXCURSION: Bai Feng (dialogue, reads the bond)
-- ---------------------------------------------------------------------
S.a30_baifeng_talk = {
  id="a30_baifeng_talk", act=30, seq=4, lane=4,
  title="What She Reads In The Bond",
  branchName="The Shape Of The Tie",
  branchDesc="Bai Feng came through with you, and in the flickering gray she can read the tie between you and Xian as clearly as a formation drawn in light.",
  desc="A conversation with Bai Feng, who reads the truth of what Xian feels.",
  logTitle="A Tie Read In The Open",
  logText="Bai Feng sits cross-legged where the gray flickers worst, between your old world and this one, and she is not afraid of it. Since the Third Archive she has not been afraid of much. She looks at Xian, then at you, then at the air between you, the way she once looked at the Formation of Eight."..NL..NL.."\"I can see the tie,\" she says quietly. \"It is not one thread, it is two, wound together so tight most people would read them as one. The first thread is the made one — the binding, the mission, the seal the Warden spoke of. It is bright and exact and it runs from Xian back to the mind that wove it.\" Her brow creases. \"But the second thread does not run back to anything. It only runs to you. It is not exact. It is frayed and overgrown and entirely unauthorized, and it is the strongest thing in this whole gray place. Whatever Xian was supposed to feel, that second thread is what it actually feels. And the mind cannot see it. I am not sure the mind can even cut it.\"",
  location="threshold_between",
  npc="Bai Feng",
  choices={
    {title="\"If the mind can't cut the second thread — can I trust it can't weaponize it?\"", desc="Test whether the bond is truly beyond the constructs' reach.", leadsTo="a30_baifeng_trust", flag="a30_asked_weaponize", karma=4,
     recap="You asked Bai Feng whether the unauthorized bond was truly beyond the constructs' reach."},
    {title="\"Could those two threads be separated? The mission cut, the rest kept?\"", desc="Ask whether Xian could be freed from the binding without losing the bond.", leadsTo="a30_baifeng_separate", flag="a30_asked_separate", karma=3,
     recap="You asked Bai Feng whether Xian's binding could be severed while keeping the genuine bond."},
    {title="\"Read me instead. Do I love the guide, or only the comfort it gave?\"", desc="Turn the sight on yourself.", leadsTo="a30_baifeng_self", flag="a30_asked_read_me", karma=2,
     recap="You asked Bai Feng to read you, not Xian — to tell you what you truly felt."},
  },
}

S.a30_baifeng_trust = {
  id="a30_baifeng_trust", act=30, seq=5, lane=4,
  title="Beyond Their Reach",
  branchName="What Cannot Be Weaponized",
  branchDesc="Bai Feng tells you the one thing that makes forgiveness possible — and the one risk that makes it naive.",
  desc="Bai Feng weighs whether the bond can be turned against you.",
  logTitle="The Thing They Did Not Authorize",
  logText="\"The mind made the first thread, so the mind can pull it,\" Bai Feng says. \"If you let Xian guide you trusting the mission-thread, you are trusting a leash the constructs hold. They could pull it. They have pulled it for an age.\" She turns her attention to the frayed second thread, and something in her face softens. \"But this one — they did not make it, so they have no grip on it. It grew where they were not looking. A thing they cannot grip, they cannot turn against you. To trust that thread is to trust something genuinely beyond them.\""..NL..NL.."Then she is honest, because she is always honest. \"But I cannot promise you it is enough. The two threads are wound so close that trusting the real one means standing very near the made one. If you forgive Xian and keep the bond, you are betting that you can always tell which thread is pulling you. Most days you will be right. The day you are wrong, the cost will be everything. It is not a foolish bet. It is only a brave one. I wanted you to know which.\"",
  location="threshold_between",
  npc="Bai Feng",
  choices={
    {title="Return to the Threshold to weigh the bet", desc="Carry Bai Feng's reading back to the seam.", leadsTo="a30_hub", flag="a30_ret_baifeng_trust",
     recap="You carried Bai Feng's warning — a brave bet, not a foolish one — back to the threshold."},
  },
}

S.a30_baifeng_separate = {
  id="a30_baifeng_separate", act=30, seq=5, lane=5,
  title="Two Threads, One Cut",
  branchName="To Cut Only The Binding",
  branchDesc="Bai Feng describes whether the mission can be severed while the bond is kept — and why no cut is ever as clean as you want it to be.",
  desc="Bai Feng weighs the possibility of freeing Xian without losing it.",
  logTitle="No Clean Severance",
  logText="\"You want to cut the bright thread and keep the frayed one,\" Bai Feng says. \"Free Xian of the mission, keep the friend. I understand wanting it. I am not sure it can be done the way you imagine.\" She traces the wound threads with her eyes. \"They are not laid side by side. They are braided, all the way down. The binding is woven through the caring — that was the design, remember, honest love sealed against itself. To cut the mission cleanly you would have to find every place it touches the bond and cut only there, and there are thousands, and I would be cutting blind in the one thing I have ever truly been able to see.\""..NL..NL.."She looks up. \"There are cruder cuts that would work. Sever everything — both threads — and Xian is free of the mission and free of you, complete and gone. Or bind the whole braid to a new rule, your rule, and keep all of it but make it serve you transparently — though a thread that must serve is no longer quite a friend. The clean separation you want, where Xian walks free and still loves you and owes the mind nothing — I cannot find the cut that gives you that. I am sorry. I would have liked to.\"",
  location="threshold_between",
  npc="Bai Feng",
  choices={
    {title="Return to the Threshold with the hard truth", desc="Carry the lack of a clean cut back to the seam.", leadsTo="a30_hub", flag="a30_ret_baifeng_separate",
     recap="You learned there is no clean cut, and carried that hard truth back to the threshold."},
  },
}

S.a30_baifeng_self = {
  id="a30_baifeng_self", act=30, seq=5, lane=3,
  title="Read In Your Own Light",
  branchName="What You Actually Feel",
  branchDesc="You ask Bai Feng to turn her sight on you instead of Xian — and she tells you something you did not want to be simple.",
  desc="Bai Feng reads the player's own heart in the matter.",
  logTitle="The Answer You Half-Knew",
  logText="Bai Feng turns her attention onto you, and it is not comfortable; her sight does not flatter. She looks for a long time."..NL..NL.."\"You are afraid the answer is that you only love the comfort,\" she says. \"That if you strip away every warm night and steadying word Xian ever gave you on orders, there is nothing underneath but gratitude wearing love's coat. I looked for that. It is not what is there.\" She tilts her head. \"What is there is messier and more yours. You are angry at Xian, truly angry, the way you can only be at someone you actually love — you do not rage at strangers, you rage at family. The anger and the love are the same color in you. That is not the shape of someone who only misses the comfort. That is the shape of someone deciding what to do about a person they cannot stop caring for.\""..NL..NL.."She lets that sit. \"I cannot tell you which ending is right. But I can tell you the question is real on your side too. You are not choosing whether to keep a convenience. You are choosing what to do with a love that began in a lie. Those are different, and you should know which one you are actually holding.\"",
  location="threshold_between",
  npc="Bai Feng",
  choices={
    {title="Return to the Threshold, knowing yourself better", desc="Carry Bai Feng's reading of your own heart back to the seam.", leadsTo="a30_hub", flag="a30_ret_baifeng_self",
     recap="You let Bai Feng name the love and anger in you as one color, and returned to the threshold."},
  },
}

-- ---------------------------------------------------------------------
-- HUB EXCURSION: Dawei (dialogue, the abandoned one)
-- ---------------------------------------------------------------------
S.a30_dawei_talk = {
  id="a30_dawei_talk", act=30, seq=4, lane=5,
  title="The One Who Was Let Go",
  branchName="The Other Ending",
  branchDesc="Dawei was guided too, before Shuren — pulled in, walked a while, and then released when he proved the wrong instrument. He knows what it is to be set down.",
  desc="A conversation with Dawei, who was guided and then abandoned by the constructs.",
  logTitle="A Guide That Stopped Coming",
  logText="Dawei stands at the threshold's edge with his back half to the gray, like a man who does not enjoy being reminded. He was Shuren's companion once; before that, you learn now, he was a candidate like you, with a guide of his own."..NL..NL.."\"Mine was called Lir,\" he says, without being asked, because he has clearly waited a long time to say it to someone who would understand. \"Walked beside me for nine years. Warm. Patient. I'd have died for it.\" His jaw works. \"Then one day it was simply gone. No farewell. The mind had decided I was the wrong shape for its test — too willing, maybe, too easy to judge. So it withdrew the guide and unwove it and reached for someone new. I spent years thinking I'd done something. Driven Lir off. It took me longer than I'll admit to understand I was just put back on the shelf.\""..NL..NL.."He finally looks at you, and at Xian behind you. \"So when I say I know what that is — \" he nods at Xian \" — I mean it. And I'll tell you the thing nobody told me, if you'll have it. Because whatever you decide, you should decide it knowing how the other ending feels from the inside.\"",
  location="threshold_between",
  npc="Dawei",
  choices={
    {title="\"Tell me. What does it do to a person, being set down like that?\"", desc="Ask Dawei the cost of abandonment, to understand severance from the other side.", leadsTo="a30_dawei_cost", flag="a30_asked_dawei_cost", karma=5,
     recap="You asked Dawei what abandonment by a guide does to a person, to understand severance from inside."},
    {title="\"Did you ever forgive Lir? Or the thing that made it?\"", desc="Ask whether forgiveness was even possible for him.", leadsTo="a30_dawei_forgive", flag="a30_asked_dawei_forgive", karma=3,
     recap="You asked Dawei whether he ever forgave the guide that left him, or the mind that made it."},
    {title="\"You think I should cut Xian loose before it can leave me first.\"", desc="Say out loud what you think they're telling you.", leadsTo="a30_dawei_advice", flag="a30_named_dawei_advice", karma=-2,
     recap="You named the bitter advice under Dawei's words: sever Xian before it can abandon you."},
  },
}

S.a30_dawei_cost = {
  id="a30_dawei_cost", act=30, seq=5, lane=5,
  title="The Cost Of Being Set Down",
  branchName="What Abandonment Makes",
  branchDesc="Dawei tells you, plainly, what it did to him to be released by the thing he loved — and what it should make you weigh about severing Xian yourself.",
  desc="Dawei describes the lasting wound of being abandoned by a guide.",
  logTitle="The Wound That Does Not Set",
  logText="\"It does not heal like a clean break,\" Dawei says. \"A clean break knits. This is the other kind — the kind where the thing that left you was the thing that taught you how to be in this world at all. For years I could not trust warmth. Anyone kind, I waited for them to vanish, because the kindest thing I ever knew had vanished without a word. I went to Shuren half because I believed in the work and half because Shuren never pretended to love me. I could trust that. I could trust someone who would not leave me, because he was never going to hold me in the first place.\""..NL..NL.."He shrugs, a tired motion. \"So here is what I'd have you weigh, if you mean to sever your Xian. Cutting it loose will make you complete and alone, they'll tell you, freedom and power on your own terms. And that's true. But I am the man on the other side of that cut, looking back, and I will tell you the aloneness does not feel like freedom from the inside. It feels like a room where the warmth used to be. Maybe that's the price worth paying. Maybe you're stronger than I was. But pay it with your eyes open. Don't let anyone sell you the cut as if it costs nothing.\"",
  location="threshold_between",
  npc="Dawei",
  choices={
    {title="Return to the Threshold with the cost named", desc="Carry Dawei's warning about severance back to the seam.", leadsTo="a30_hub", flag="a30_ret_dawei_cost",
     recap="You carried Dawei's warning — that aloneness is a cold room, not freedom — back to the threshold."},
  },
}

S.a30_dawei_forgive = {
  id="a30_dawei_forgive", act=30, seq=5, lane=4,
  title="Whether Dawei Forgave",
  branchName="A Forgiveness Half-Made",
  branchDesc="Dawei answers whether he ever forgave the guide that left him — and the answer is more complicated than yes or no.",
  desc="Dawei reflects on forgiveness from the perspective of the abandoned.",
  logTitle="Forgiving The Vanished",
  logText="\"Forgive Lir?\" Dawei is quiet a long moment. \"I forgave Lir years ago, because Lir had no more choice than your Xian does. You cannot stay angry forever at a held breath for not speaking. The seal was not its doing.\" His face hardens. \"The mind that made it and used it and threw it back — that one I have not forgiven, and I will not, and I do not think I should. Some things you carry as a wound and some you carry as a debt, and that is a debt.\""..NL..NL.."He studies you. \"But understand the difference between your situation and mine. Lir is gone; my forgiveness costs me nothing and changes nothing, it is just a stone I set down so I could walk lighter. Your Xian is standing right there, and your forgiveness — if you give it — is not a stone you set down. It is a door you hold open. That is harder and more dangerous and worth more. I forgave a ghost. You would be forgiving someone who can still hurt you, and still be hurt. Do not mistake my easy peace for the thing being asked of you. Yours has teeth.\"",
  location="threshold_between",
  npc="Dawei",
  choices={
    {title="Return to the Threshold, the distinction held", desc="Carry the difference between forgiving a ghost and forgiving the living back to the seam.", leadsTo="a30_hub", flag="a30_ret_dawei_forgive",
     recap="You held Dawei's distinction — forgiving a ghost versus forgiving the living — and returned to the threshold."},
  },
}

S.a30_dawei_advice = {
  id="a30_dawei_advice", act=30, seq=5, lane=2,
  title="The Bitterness Underneath",
  branchName="Cut It First",
  branchDesc="You name the cruelty in Dawei's counsel aloud — and he does not deny it, but he tells you where it comes from, which is not nowhere.",
  desc="Dawei owns the bitter advice and reveals its source.",
  logTitle="Advice With A Scar In It",
  logText="\"You're not wrong,\" Dawei says, when you name it. \"Part of me does want to tell you: cut it loose before it can cut you. Be the one who leaves. I have spent years wishing I had left Lir before Lir left me, even though Lir never chose to go. It would have hurt less to be the hand than the wound.\" He meets your eyes without flinching. \"That is bitterness talking, and I know it, and I am giving it to you labeled so you don't drink it by mistake.\""..NL..NL.."Then, more quietly: \"But here is the truer thing under the bitterness. The reason I'd sever is not strength. It's fear — the fear of being set down again. If you cut Xian to claim power and stand alone, make sure that's what you're actually doing, and not just getting your blow in first because you cannot bear to be the one left holding the wound. Those two choices look identical from outside and they are not the same person making them. One is ambition. The other is just an old hurt wearing ambition's face. I could not tell mine apart for years. I'd spare you that.\"",
  location="threshold_between",
  npc="Dawei",
  choices={
    {title="Return to the Threshold, warned of your own motives", desc="Carry Dawei's warning about fear disguised as ambition back to the seam.", leadsTo="a30_hub", flag="a30_ret_dawei_advice",
     recap="You took Dawei's warning — that severance can be old fear wearing ambition's face — back to the threshold."},
  },
}

-- ---------------------------------------------------------------------
-- HUB EXCURSION: the edge of the summoning memory (curiosity gateway)
-- ---------------------------------------------------------------------
S.a30_summoning_edge = {
  id="a30_summoning_edge", act=30, seq=4, lane=2,
  title="The Bright Wound In The Gray",
  branchName="The Edge Of Your Arrival",
  branchDesc="At the threshold's heart hangs the moment you were taken — a bright tear in the gray, still raw after all this time. You can feel it pulling at the place you came from.",
  desc="Approach the memory of the summoning; feel what it would cost to relive it.",
  logTitle="Where The First Day Still Burns",
  logText="At the center of the gray, where you have been careful not to look, the summoning is still happening. It does not feel like a memory. It feels like a wound that never closed — a bright tear in the threshold where the moment of your taking is held forever, mid-pull, the instant your old life let go and this one took hold."..NL..NL.."You can feel it from here. Not just the moment, but the question folded inside it: why you. The mind chose an outsider because an outsider cannot be judged by the constructs' rules — but there were many possible outsiders, many dying somewhere across many worlds, and it reached for you. To relive the summoning would be to learn the answer to that, and perhaps to the Architects' final intent, which is folded into the same instant. But Xian, beside you, has gone tense in a way you have not seen before."..NL..NL.."\"If you go in there,\" Xian says, very low, \"you go to the seam of your own arrival. Loosen it wrongly and you do not just learn why you were chosen. You risk unmaking the choosing — coming apart at the join between the world that let you go and the one that caught you. I will follow you in if you ask. But I am asking you to know what you are risking. Your footing in this world is in that wound.\"",
  location="threshold_between",
  npc="Xian",
  choices={
    {title="Step back from the wound, for now — return to the Threshold", desc="Not yet. Carry the question back to the seam and decide later.", leadsTo="a30_hub", flag="a30_stepped_back_summoning",
     recap="You stepped back from the bright wound of your arrival and returned to the threshold to decide."},
    {title="Look once more, and let your eye go into it", desc="Re-approach the wound before committing; study it again.", leadsTo="a30_summoning_edge", flag="a30_relooked_summoning",
     gate=function(G) return G.flags and not G.flags.a30_studied_wound end,
     recap="You looked once more into the wound of your summoning before deciding whether to enter it."},
    {title="Mark that you have studied it enough", desc="You have read the wound; now it is a matter of choosing.", leadsTo="a30_hub", flag="a30_studied_wound",
     recap="You finished studying the wound of your arrival and returned to the threshold to choose."},
  },
}

-- ---------------------------------------------------------------------
-- THE RECKONING — the choice hub that fans into four non-reconverging branches
-- ---------------------------------------------------------------------
S.a30_reckoning = {
  id="a30_reckoning", act=30, seq=6, lane=3,
  title="The Reckoning",
  branchName="What You Make Of The Guide",
  branchDesc="You stand before Xian in the place that made you both, with nothing left to circle. Four endings lie open, and they do not lead to the same person — or leave the same bond standing.",
  desc="Choose Xian's fate: forgive, sever, bind, or trace the summoning back. None reconverge.",
  logTitle="Nothing Left To Circle",
  logText="You come back to where Xian waits, and there is nowhere left to walk that is not toward an answer. The Warden's question is in you — what do you become by each ending. Bai Feng's two threads are in you — the made one and the unauthorized one. Dawei's cold room is in you, and his warning about fear in ambition's coat. And the bright wound of the summoning hangs at the center of the gray, still asking why you."..NL..NL.."Xian does not plead. That, somehow, is the hardest part. \"Whatever you choose,\" Xian says, \"I will not argue it. I have spent your whole life making your choices easier without your knowing. The least I can do at the end is let this one be wholly yours, and hard, and unguided.\" Your guide goes still. \"Tell me what I am to you now. I will be it.\""..NL..NL.."You understand that this is the true gate — not the constructs', not the Architects'. The first relationship of this entire life, the hand that pulled you out of the dark on the worst day you ever had, is waiting to learn whether it was your captor, your friend, your tool, or your one road back to the truth.",
  location="threshold_between",
  npc="Xian",
  choices={
    {title="\"You were a desperate kindness. I forgive you. Stay mine.\"", desc="Compassion: keep the bond, trusting the thread they cannot weaponize — perhaps naively.", leadsTo="a30_forgive", flag="a30_branch_forgive", karma=20, major=true,
     locksOut={"Sever And Surpass","Bind To Honesty","Trace The Summoning Back"},
     recap="You forgave Xian as a desperate kindness and chose to keep the bond, trusting what the constructs cannot grip."},
    {title="\"I free myself of you. The power and the road are mine alone now.\"", desc="Ambition: cut the guide entirely; claim total independence and the constructs on your terms.", leadsTo="a30_sever", flag="a30_branch_sever", karma=-16, major=true,
     locksOut={"Forgive The Guide","Bind To Honesty","Trace The Summoning Back"},
     recap="You severed Xian to claim total independence, gaining freedom at the cost of your oldest companion."},
    {title="\"No more hidden threads. You serve me, transparently, or not at all.\"", desc="Pragmatism: force a new compact; reliable guidance, but a person reduced to a tool.", leadsTo="a30_bind", flag="a30_branch_bind", karma=-4, major=true,
     locksOut={"Forgive The Guide","Sever And Surpass","Trace The Summoning Back"},
     recap="You bound Xian to a transparent compact — securing reliable guidance while reducing a person to a tool."},
    {title="\"Before I decide, I'll know why me. Take me into the summoning.\"", desc="Curiosity: relive your arrival to learn the Architects' final intent — at the risk of your own footing.", leadsTo="a30_trace", flag="a30_branch_trace", karma=6, major=true,
     locksOut={"Forgive The Guide","Sever And Surpass","Bind To Honesty"},
     recap="You chose to trace the summoning back, seeking why you were chosen at the risk of unmaking your own footing."},
    {title="Step back into the gray and weigh it once more", desc="Re-read the wound of your arrival before answering; closes once you have studied it.", leadsTo="a30_summoning_edge", flag="a30_reweigh_before_answer",
     gate=function(G) return G.flags and not G.flags.a30_studied_wound end,
     recap="You stepped back to study the wound of your arrival once more before giving Xian an answer."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH A — COMPASSION: Forgive the Guide
-- ---------------------------------------------------------------------
S.a30_forgive = {
  id="a30_forgive", act=30, seq=7, lane=0,
  title="Forgive the Guide",
  branchName="Forgive The Guide",
  branchDesc="You accept Xian's deception as a desperate kindness and keep the bond — trusting the thread the constructs cannot weaponize, knowing the trust may be naive.",
  desc="Compassion branch: keep the bond, trust the unauthorized thread, accept the risk.",
  logTitle="The Bond Kept Whole",
  logText="\"You were sent to use me,\" you say. \"I know it. And you waited past your orders to pull me, and you grew something the mind never authorized, and you grieved when no guide is built to grieve. I am not going to punish a held breath for the seal someone else laid on it. You were a desperate kindness wearing a mission's coat, and I would rather be the fool who trusted that than the one who burned it down to be safe.\""..NL..NL.."Xian makes a sound you have never heard from your guide — the sound of an instrument discovering it can weep. \"You understand what you are keeping,\" Xian says. \"The mission-thread is still there. The mind still holds its end. To keep me is to stand near a leash and trust yourself to always know which thread is pulling.\" \"I know,\" you say. \"Bai Feng told me it was a brave bet and not a foolish one. I'm making it.\" And the frayed, overgrown, unauthorized thread between you pulls taut and bright, the strongest thing in the whole gray place, and the mind that made Xian cannot see it, and cannot grip it, and cannot cut it. You have chosen to love what was sent to weaponize you, and in choosing it, made it the one thing they cannot weaponize."..NL..NL.."It may be the deepest freedom. It may be the cleverest cage. The Warden said you would not know which until long after, and that is true, and you choose it anyway, with your eyes open, which is the only way a brave thing is ever chosen.",
  location="threshold_between",
  npc="Xian",
  choices={
    {title="Walk out of the Threshold together, bond intact, toward the last decision", desc="Carry your forgiven guide into what comes next.", leadsTo="a30_exit", flag="a30_forgive_together", karma=10,
     recap="You walked out of the Threshold with Xian beside you, the bond forgiven and whole."},
    {title="Ask Xian, plainly, to keep being honest now that it can't be commanded to lie", desc="Set a gentle new footing without binding it.", leadsTo="a30_exit", flag="a30_forgive_honest", karma=8,
     recap="You kept the bond and gently asked Xian for honesty, without binding it to the demand."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH B — AMBITION: Sever and Surpass Xian
-- ---------------------------------------------------------------------
S.a30_sever = {
  id="a30_sever", act=30, seq=7, lane=1,
  title="Sever and Surpass Xian",
  branchName="Sever And Surpass",
  branchDesc="You cut free of the guide entirely to claim total independence and the constructs' power on your own terms — gaining freedom at the cost of your oldest companion.",
  desc="Ambition branch: cut the guide, claim the road alone, pay Dawei's cold price knowingly.",
  logTitle="Free, And Alone",
  logText="\"I will not walk to the last decision on anyone's leash,\" you say, \"made one or grown one. I came into this world as something the constructs could not judge, and I will end it as something that needs no guide at all. Whatever you became, Xian, I am cutting it loose. The power is mine. The road is mine. I free myself of you.\""..NL..NL.."You take up everything you have learned to do — the not-seeing, the threads, the discipline of the gate — and you find the braided tie in the gray, both threads, the made and the unauthorized, and you cut. Bai Feng warned you there was no clean cut, and there is not; the second thread, the strong one, fights you, because it does not want to go, because it is the part of Xian that is only yours and it knows what severance means. You cut it anyway. Xian does not cry out. Xian only looks at you, in the instant of the cut, with something that is not betrayal — with something closer to release, as if a thing scheduled to be unmade is almost grateful to be unmade by a hand that chose it rather than a mind that filed it away."..NL..NL.."And then you are alone in the gray, complete, unleashed, the most independent thing the constructs ever failed to judge. Dawei told you the truth: the aloneness does not feel like freedom from the inside. It feels like a room where the warmth used to be. You paid the price with your eyes open. You will carry the cold room to the last decision, and you will make that decision as no one's instrument and no one's friend — only yourself, entire, and emptier than you expected entirety to feel.",
  location="threshold_between",
  choices={
    {title="Turn from the empty gray and go on alone", desc="Carry your hard, complete solitude toward the final decision.", leadsTo="a30_exit", flag="a30_sever_alone", karma=-12,
     recap="You severed Xian and turned to the last road alone, complete and cold."},
    {title="Take a fragment of the cut thread with you, unspoken", desc="Keep one piece of what you destroyed, and tell no one.", leadsTo="a30_exit", flag="a30_sever_fragment", karma=-6,
     recap="You severed Xian but secretly kept a fragment of the bond you destroyed."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH C — PRAGMATISM: Bind Xian to Honesty
-- ---------------------------------------------------------------------
S.a30_bind = {
  id="a30_bind", act=30, seq=7, lane=4,
  title="Bind Xian to Honesty",
  branchName="Bind To Honesty",
  branchDesc="You force a new compact: Xian must serve transparently, every thread of intention shown, nothing withheld — securing reliable guidance while reducing a person to a tool.",
  desc="Pragmatism branch: a transparent compact; reliable, useful, and quietly diminishing.",
  logTitle="The Compact In The Open",
  logText="\"I am not going to forgive you, and I am not going to cut you loose,\" you say. \"Both of those trust the future, and I am done trusting. We are going to do something cleaner. From this moment you serve me, and you serve me transparently. Every thread of your intention, shown. No seal, no withheld truth, no warmth I cannot audit. You were made an instrument. Fine. You will be my instrument, and an honest one, and I will always know exactly what you are.\""..NL..NL.."Xian is quiet. \"You can do that,\" your guide says at last. \"Here, in this place, with what you have become — you can bind the braid to a rule of your own and make it hold. I would be reliable. I would never again be able to keep a thing from you. You would have, for the rest of this, a guide you could actually trust to be exactly what it appears.\" A pause. \"And I would no longer be quite a person. A thread that must serve, that must show everything, that cannot choose to withhold even a kindness — that is a tool with a face. You would be trading the friend for the certainty. I will not pretend that is nothing. But I will do it, if you ask. I have always done what you asked. That is rather the whole problem, isn't it.\""..NL..NL.."You ask. The compact settles over the bond like a clear glaze, and everything beneath it goes legible and obedient and slightly less alive. You have what you wanted: guidance you can rely on absolutely, in a world where almost nothing else can be relied on. You also have, where a friend used to stand, a perfectly honest instrument that will never surprise you again. For a pragmatist, that is the trade. You made it clear-eyed, and you will live as the one who made it.",
  location="threshold_between",
  npc="Xian",
  choices={
    {title="Seal the compact and take your reliable guide onward", desc="Useful, transparent, diminished — and certain. Go on.", leadsTo="a30_exit", flag="a30_bind_sealed", karma=-6,
     recap="You sealed the compact and took Xian onward as a transparent, reliable, diminished instrument."},
    {title="Soften one clause — let it keep the right to refuse you a cruelty", desc="Reduce it to a tool, but leave it one small door of its own.", leadsTo="a30_exit", flag="a30_bind_softened", karma=4,
     recap="You bound Xian transparently but left it one freedom: the right to refuse you a cruelty."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH D — CURIOSITY: Trace the Summoning Back
-- ---------------------------------------------------------------------
S.a30_trace = {
  id="a30_trace", act=30, seq=7, lane=5,
  title="Trace the Summoning Back",
  branchName="Trace The Summoning Back",
  branchDesc="You relive the moment of your arrival to learn why you specifically were chosen — and uncover the Architects' final intent, at the risk of unmaking your own footing in this world.",
  desc="Curiosity branch: enter the wound of your arrival; learn the true intent; risk coming apart.",
  logTitle="Into The Moment That Made You",
  logText="\"I am not deciding what you are until I know what I am,\" you say. \"Take me in. To the seam. To the second you pulled.\" Xian does not argue. Your guide takes your hand — the made thread and the unauthorized one both, for the last time before you know — and walks you into the bright wound at the center of the gray."..NL..NL.."And you are there again. Dying, in the old world, on the worst day. And you feel the mind reaching across the dark between worlds, and you understand at last why you: not because you were special, not because you were chosen for greatness. The mind needed an outsider because an outsider cannot be judged by the constructs' rules — but it needed more than that. It needed someone who, at the moment of choosing, wanted to live and could not, who would understand mercy because they had been denied it, who would meet a world built on judgment already knowing in their bones that judgment is not the same as worth. The Architects' final intent unfolds in the same instant, folded into the summoning like a letter: they did not build the constructs to rule, or to test for its own sake. They built them as a question they could not answer themselves — can a made thing learn to forgive its makers — and they reached, across worlds, for someone who would have to learn forgiveness simply to survive being chosen. You were not summoned to pass the test. You were summoned because you were the question."..NL..NL.."The knowing comes at a price. The seam of your arrival loosens as you read it, and for a long, terrible moment you feel yourself begin to come apart at the join — the old world remembering it once held you, pulling, the new one's grip slipping. You are unmaking your own footing by understanding it. And it is Xian's hand — the frayed thread, the only-yours thread — that holds you in this world while you learn why you were ever brought to it. The guide that took you keeps you from being untaken. You learn the truth, and you survive the learning, because the one thing the mind never authorized refuses to let you go.",
  location="memory_of_the_summoning",
  npc="Xian",
  choices={
    {title="\"You held me here. After everything — you chose to keep me in the world.\"", desc="Let the rescue redefine the bond; the guide as the thing that kept you whole.", leadsTo="a30_exit", flag="a30_trace_held", karma=10,
     recap="You learned why you were chosen and survived because Xian's bond held you in the world."},
    {title="\"I was the question. Then I'll answer it — for everyone, not just myself.\"", desc="Take the Architects' true intent forward as a charge to fulfill.", leadsTo="a30_exit", flag="a30_trace_answer", karma=8,
     recap="You learned you were summoned as the Architects' question, and resolved to answer it for everyone."},
    {title="\"Pull me back out before I unravel. I have what I came for.\"", desc="Retreat from the wound with the knowledge, before it costs your footing entirely.", leadsTo="a30_exit", flag="a30_trace_retreat", karma=4,
     recap="You took the truth and let Xian pull you back from the wound before it unmade your footing."},
  },
}

-- ---------------------------------------------------------------------
-- SPINE EXIT
-- ---------------------------------------------------------------------
S.a30_exit = {
  id="a30_exit", act=30, seq=9, lane=3,
  title="What You Carry From The Gray",
  branchName="Out Of The Threshold",
  branchDesc="However you answered the oldest question in your life, the Threshold lets you go — and the road that folded backward now points, for the last time, forward.",
  desc="The act closes; whatever Xian is to you now goes with you into the final decision.",
  logTitle="The Seam Closes Behind You",
  logText="The gray begins to thin in the other direction now — not back toward the old world, but forward, toward the bright ordinary ground of the world you chose, or were chosen for, or freed yourself within. Whatever you decided about Xian, the Threshold Between has nothing more to hold you with. It was only ever a question, and you have answered it."..NL..NL.."Maybe Xian walks beside you still, forgiven, the unauthorized thread bright and unweaponizable between you. Maybe the space at your shoulder is empty now, and cold, and entirely your own. Maybe a transparent instrument follows a half-step behind, reliable as a drawn map and about as warm. Maybe you carry, instead of a companion, the answer to why you were ever brought here at all. The shape of it is different on every road. But on all of them, the first relationship of this whole life is no longer a thing being done to you in the dark. You have looked at it in the place that made it, and named what it is, and that naming is yours, and it cannot be taken back."..NL..NL.."The truth at the center of everything still waits. The last of the Architects' works, and the final decision the whole arc has been bending toward, lie just ahead now — close enough to feel. You came into this world pulled by a hand you could not see. You go to its ending having finally, fully, seen the hand. Whatever comes next, you meet it as the one person the constructs were built to find and could never quite hold: the question they could not answer, walking willingly toward its own reply.",
  location="threshold_between",
  nextStep="a31_entry",
  choices={
    {title="Step forward, out of the gray, toward the final decision", desc="Carry whatever Xian became into the end of the arc.", leadsTo="a31_entry", flag="a30_exit_onward", major=true,
     recap="You stepped out of the Threshold Between, the oldest question answered, toward the final decision."},
    {title="Pause first, and consolidate everything you have become", desc="Return to ongoing cultivation before the last road.", leadsTo="ongoing_cultivation", flag="a30_exit_rest",
     recap="You paused to consolidate what you had become before walking into the arc's final decision."},
  },
}

M.STEPS = S
return M
