-- XianStory133: Act 33 — The Archives Beyond (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- ============================================================================
-- ACT 33 — THE ARCHIVES BEYOND  (FINAL ACT OF THE ARC)
-- The living-out of the player's choice and its irreversible cost. The arc's
-- four threads — mercy, ambition, pragmatism, curiosity — DO NOT reconverge.
-- The hub is the Rebuilt Threshold at Lanqiao, the river-town where the
-- journey south began, now the seat of whatever order the player authored.
-- The Architects' machines fall silent; the closing revelation is that there
-- are 'archives beyond' even these — the work of understanding reality is
-- never finished, only inherited.
-- NPCs: Shan, Bai Feng, Xian, the Warden.
-- Locations: lanqiao_rebuilt_threshold, ninefold_ferry_docks,
--            horizon_of_further_archives.
-- 15 nodes.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SPINE ENTRY
-- ----------------------------------------------------------------------------
S.a33_entry = {
  id="a33_entry", act=33, seq=0, lane=3,
  title="The River Town, Returned",
  branchName="The Archives Beyond",
  branchDesc="The long road south has folded back on itself, and you stand again at Lanqiao — the river-town where it all began, now unrecognizably yours.",
  desc="You return to Lanqiao, where the journey south first set out.",
  logTitle="Back To Where The Road Began",
  logText="You came back the way water comes back to a river it left as rain. Lanqiao is the same bend of the same green water it always was, the same ferry-bells, the same smell of wet rope and frying river-fish — and it is nothing like the town you left, because you left it, and what you did out there past the mortal kingdoms came home ahead of you."..NL..NL.."The Threshold has been rebuilt. Where there was a half-ruined gatehouse when you first stepped off the boat, there is now a low broad hall of pale stone, and people moving through it who came here on purpose, drawn by a thing they cannot name and you can: the order you authored when you stood at the gate of the Third Archive and answered the listener to its face. The Architects' machines are quiet now. The world they wove still turns, nine-threaded and whole, and somewhere under it the work you set in motion goes on without asking your leave."..NL..NL.."Shan is waiting on the steps, older around the eyes, a ledger under one arm as ever. Bai Feng stands a little apart at the water's edge, whole and still and watching the current. And half a step behind your shoulder, where they have stood since the first day they pulled you out of your old life and into this one, is Xian. The end of the arc is here. It only remains to live it.",
  location="lanqiao_rebuilt_threshold",
  nextStep="a33_hub",
}

-- ----------------------------------------------------------------------------
-- THE HUB — Lanqiao Rebuilt Threshold
-- ----------------------------------------------------------------------------
S.a33_hub = {
  id="a33_hub", act=33, seq=1, lane=3,
  isHub=true,
  title="Lanqiao Rebuilt Threshold",
  branchName="The Rebuilt Threshold",
  branchDesc="The seat of the order you authored: a hall of pale stone above the green water, where the souls drawn here come and go. Tend it, gather, speak, cultivate — until you choose what becomes of you.",
  desc="Hub: walk the hall, speak with Shan, Bai Feng, and Xian, go down to the ferry or up to the seam, cultivate — then choose your ending.",
  location="lanqiao_rebuilt_threshold",
  nextStep=nil,
  loops={
    {id="a33_loop_settle", title="Sit In The New Hall", desc="Draw Qi from the quiet of a thing finally finished and at rest.",
     reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a33_loop_tithe", title="Receive The Threshold's Tithe", desc="Pilgrims drawn to Lanqiao leave Spirit Stones at the door.",
     reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 4 end},
    {id="a33_loop_records", title="Copy Shan's New Records", desc="Help keep the ledger of all who now arrive; the discipline steadies the mind.",
     reward="+Qi every 5s", interval=5,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 5, cap) end},
  },
  choices={
    {title="Sit with Shan on the Threshold steps", desc="The keeper of records, who has watched this place become yours.", leadsTo="a33_shan_talk", flag="a33_saw_shan",
     recap="You sat with Shan on the steps of the hall you built, before deciding anything."},
    {title="Go to Bai Feng at the water's edge", desc="Whole at last — and the first to feel which way you are leaning.", leadsTo="a33_baifeng_talk", flag="a33_saw_baifeng",
     recap="You went down to Bai Feng at the river to hear what she felt in you."},
    {title="Speak plainly with Xian", desc="Your guide, whose own fate is bound up in whatever you choose.", leadsTo="a33_xian_talk", flag="a33_saw_xian",
     recap="You spoke plainly with Xian about the choice the whole arc had been moving toward."},
    {title="Walk down to the Ninefold Ferry", desc="The docks where you first arrived — and where the Warden now sits at the oar.", leadsTo="a33_ferry", flag="a33_saw_ferry",
     recap="You walked down to the Ninefold Ferry docks where your journey first began."},
    {title="Climb to the seam and read what lies beyond", desc="Where the order you authored thins, and something further glimmers past it.", leadsTo="a33_horizon", flag="a33_saw_horizon",
     recap="You went to the seam of the world and looked past it at the further archives."},
    {title="See who's asking for you on the steps", desc="She's come for her stone.", leadsTo="a33_nin", flag="a33_go_nin"},
    {title="Go down to supper", desc="Riv's found a door. They've put it up on barrels, by the water.", leadsTo="a33_table", flag="a33_go_table"},
    {title="Climb to the high room and decide what you become", desc="Stop tending the door. Choose your ending. There is no returning from this.", leadsTo="a33_decision", flag="a33_left", major=true,
     locksOut={"Tending The Door"},
     recap="You stopped tending the Threshold and climbed to the high room to choose your ending."},
  },
}

-- ----------------------------------------------------------------------------
-- DIALOGUE: Shan  (talk -> souls -> back to hub)
-- ----------------------------------------------------------------------------
S.a33_shan_talk = {
  id="a33_shan_talk", act=33, seq=2, lane=2,
  title="Shan on the Steps",
  branchName="Tending The Door",
  branchDesc="Shan has kept this place since before it was yours. He has watched the lost begin to wash up at Lanqiao, caught by the net you wove, and he wants you to see them before you choose.",
  desc="A conversation with Shan about the souls the order has begun to gather.",
  logTitle="The Keeper Of A New Record",
  logText="Shan moves over to make room, and you sit on stone still cool from the river-mist. He does not open the ledger. For a while he just watches the people crossing the hall below — a woman with a child who flickers faintly at the edges, two cultivators arguing softly over a Thread-reading, an old man asleep against a pillar who arrived three days ago and will not say from where."..NL..NL.."\"I have kept the temple records most of my life,\" Shan says. \"Births, deaths, who owed grain to whom. Small true things. Now I keep a record of the ones who arrive here because of what you did, and I do not know what most of them are. Souls the old net would have let fall, I think. People half-pulled out of somewhere, the way you were pulled out of your world. The mercy you authored has a shape, and the shape is them.\" He glances at you, gentle and grave. \"Before you decide what you become, I want you to understand what stays behind if you go. Ask me. I will tell you plainly.\"",
  location="lanqiao_rebuilt_threshold",
  npc="Shan",
  choices={
    {title="\"Who are they, really? The ones washing up here.\"", desc="Ask after the souls the order now gathers.", leadsTo="a33_shan_souls", flag="a33_asked_souls", karma=5,
     recap="You asked Shan who the lost souls gathering at Lanqiao truly were."},
    {title="\"You taught me not to build peace on a person staying. Good.\"", desc="Take the freedom an old monk is offering you.", leadsTo="a33_hub", flag="a33_seed_freedom", karma=1,
     recap="You took the freedom in Shan's bearing — that no one's peace should hang on your staying."},
    {title="\"You've carried records your whole life. Are you tired?\"", desc="Turn the question to the old monk himself.", leadsTo="a33_shan_souls", flag="a33_asked_shan_self", karma=6,
     recap="You set the cosmic question aside to ask Shan, simply, whether he was tired."},
  },
}

S.a33_shan_souls = {
  id="a33_shan_souls", act=33, seq=3, lane=2,
  title="The Caught Souls",
  branchName="Caught By The Net",
  branchDesc="Shan tells you what the order has gathered: the in-between people, neither fully here nor fully gone, held now by the mercy you chose at the gate — and what your leaving would cost them.",
  desc="Shan explains the souls the rebuilt order shelters, and weighs your departure.",
  logTitle="Those The Old World Let Fall",
  logText="\"They are the in-between,\" Shan says. \"In the old weave, before the Ninth Thread, the world had gaps — places where a soul could slip through and simply be lost, unrecorded, unmourned. The thing you set at the gate closed some of those gaps. So they come here instead of falling. A child half-died and half-called back. A man who walked out of a war history does not remember holding. People the net of the world catches now because you told it, in the Hall of Unspent Futures, to be merciful.\""..NL..NL.."He turns the ledger over without opening it. \"If you leave? The Threshold stands; stone does not need you. But some of them came because they felt you here, the way iron filings feel a lodestone. If the lodestone goes, some filings scatter. Not all.\" A small, unfrightened smile. \"I have buried teachers and outlived sects. I learned long ago not to build my peace on whether a person stays. So go or stay — but do it for what is true about you, not for my sake. That is the only record that reads clean a hundred years on.\"",
  location="lanqiao_rebuilt_threshold",
  npc="Shan",
  choices={
    {title="\"Then someone has to stay and keep the door. Maybe me.\"", desc="Let the weight of them begin to root you.", leadsTo="a33_hub", flag="a33_root_compassion", karma=8,
     recap="Hearing of the caught souls, you felt the first pull to stay and keep the door yourself."},
    {title="\"The world should hold them without me. That's the point.\"", desc="Insist the order must stand alone to be worth anything.", leadsTo="a33_hub", flag="a33_seed_pragmatism", karma=2,
     recap="You insisted the order must hold the lost without your hand to be worth anything."},
    {title="Sit with him a while, then return to the hall", desc="Let the knowing settle before you decide.", leadsTo="a33_hub", flag="a33_ret_shan", karma=3,
     recap="You sat with Shan and the knowledge of the caught souls before returning to the hall."},
  },
}

-- ----------------------------------------------------------------------------
-- DIALOGUE: Bai Feng  (talk -> wish -> back to hub)
-- ----------------------------------------------------------------------------
S.a33_baifeng_talk = {
  id="a33_baifeng_talk", act=33, seq=2, lane=4,
  title="Bai Feng at the Water",
  branchName="The Reader, Whole",
  branchDesc="Bai Feng is whole now — the inherited dread lifted from her in the Third Archive. She can read you more clearly than ever, and she already feels which way you lean.",
  desc="A conversation with Bai Feng, who reads the choice forming in you.",
  logTitle="She Reads The Tide In You",
  logText="Bai Feng does not turn when you come down to the water, but she knows it is you. The terror that used to ride her like a second spine is gone — she stands easy in her own body for the first time since you met her, watching the green current braid and unbraid itself."..NL..NL.."\"I can read you better now that I am not drowning,\" she says. \"Do you know that is the cruelest part of being whole? I used to feel everyone's intentions like weather and it nearly killed me. Now I feel them like music, and I can choose to listen.\" She finally looks at you. \"And I am listening to you, and there is a tide going out in you. I can't tell yet whether you mean to ride it past the edge of everything, or set down the oar and let it carry the others without you, or stay and hold the shore. But it is moving. Tell me which. I would rather hear it from your mouth than read it off your back.\"",
  location="lanqiao_rebuilt_threshold",
  npc="Bai Feng",
  choices={
    {title="\"If I go far past the edge — could you follow?\"", desc="Test whether anyone could come where ambition leads.", leadsTo="a33_baifeng_wish", flag="a33_asked_follow", karma=-2,
     recap="You asked Bai Feng whether she could follow you past the edge of everything."},
    {title="\"What would you do, if the choice were yours?\"", desc="Ask the whole woman what she wants now.", leadsTo="a33_baifeng_wish", flag="a33_asked_baifeng_wish", karma=4,
     recap="You asked Bai Feng what she herself would choose, now that she is whole."},
    {title="\"You're whole. That was the point. The rest is mine to carry.\"", desc="Free her from your decision entirely.", leadsTo="a33_hub", flag="a33_freed_baifeng", karma=6,
     recap="You told Bai Feng her wholeness was enough, and freed her from your decision."},
  },
}

S.a33_baifeng_wish = {
  id="a33_baifeng_wish", act=33, seq=3, lane=4,
  title="What the Whole Woman Wants",
  branchName="What She Wants",
  branchDesc="Bai Feng answers both halves of it: that no one can follow you past the edge, and that, freed of her dread, the thing she wants now is small, human, and entirely her own.",
  desc="Bai Feng names the loneliness of ambition and her own quiet wish.",
  logTitle="Small And Entirely Her Own",
  logText="\"No, I couldn't follow you past the edge,\" she says, without hurt. \"I have stood at enough seams with you to know what's there — not a place, a scale. You wouldn't be going somewhere I'm too weak to walk. You'd be becoming something I'm too small to read. I would feel you out there the way I feel a storm three valleys off. Present. Enormous. Gone.\""..NL..NL.."Then she surprises herself, and softens. \"You want to know what I'd choose? I want to be bored. My whole life I wanted to walk into a room and feel nothing pressing on me. To read a thing because I chose to, and stop when I'm tired. To grow old somewhere green and dull and be no one's instrument. That's what wholeness is for, isn't it — not to do more, but to finally get to want ordinary things.\" She meets your eyes. \"Whatever you choose, I'm already free. You did that. So choose for yourself, not for me. I've spent enough lifetimes being the weather in other people's plans.\"",
  location="lanqiao_rebuilt_threshold",
  npc="Bai Feng",
  choices={
    {title="\"Then I'll make this a place you can be bored in safely.\"", desc="Let her ordinary wish root you in tending the world.", leadsTo="a33_hub", flag="a33_root_compassion2", karma=8,
     recap="Bai Feng's wish for an ordinary life moved you to stay and make Lanqiao safe for it."},
    {title="\"And I'll leave the world able to hold you without me.\"", desc="Take her freedom as permission to lay it down.", leadsTo="a33_hub", flag="a33_seed_pragmatism2", karma=4,
     recap="You took Bai Feng's freedom as permission to set your own burden down."},
    {title="\"Then I cross the edge knowing the shore lets go.\"", desc="Accept the loneliness of the ambitious road.", leadsTo="a33_hub", flag="a33_seed_ambition", karma=-4,
     recap="You accepted that crossing the edge means being unread, and let the ambition harden."},
  },
}

-- ----------------------------------------------------------------------------
-- DIALOGUE: Xian  (talk -> hub seeds, and one line travels to the seam)
-- ----------------------------------------------------------------------------
S.a33_xian_talk = {
  id="a33_xian_talk", act=33, seq=2, lane=1,
  title="Xian, Half a Step Behind",
  branchName="The Guide's Own Fate",
  branchDesc="Xian has walked you the whole length of your life in this world. Now, for the first time, your guide's own freedom hangs on what you choose — and Xian will not put a thumb on the scale.",
  desc="A conversation with Xian about what your ending means for the guide itself.",
  logTitle="The One Who Walked You Here",
  logText="Xian falls in beside you in the colonnade where the light comes off the river in moving coins. Since the Third Archive you have known what your guide is — the kindness of the examiner, sent out to live a life beside the examined, bound to the silent mind the way a voice is bound to a throat. Knowing it has not made the warmth less real. If anything it has made it heavier."..NL..NL.."\"The machines are quiet,\" Xian says. \"You understand what that means for me. The mind that made me is not gone, but it is no longer reaching. The thread of it that became me is, for the first time, slack. What you choose now decides whether I am freed to be only myself, or bound back into the work, or whether I simply end with the arc, the way a guide ends when the road does.\" Xian looks at you with the old, unbearable fondness. \"And I will not tell you which to want. I have walked too many to the gate to start steering at the last step. Ask me what you need. I will answer true.\"",
  location="lanqiao_rebuilt_threshold",
  npc="Xian",
  choices={
    {title="\"If I take the Architects' seat — what becomes of you?\"", desc="Ask after Xian's fate under ambition.", leadsTo="a33_hub", flag="a33_xian_bound_answer", karma=0,
     recap="Xian told you that to inherit the constructs is to inherit the guide as an instrument."},
    {title="\"If I lay it all down — are you free? Even at their cost?\"", desc="Ask after Xian's fate under release.", leadsTo="a33_hub", flag="a33_xian_free_answer", karma=3,
     recap="Xian told you that laying the burden down would cut the thread and set the guide free."},
    {title="\"Come with me. Past the edge, to the archives beyond.\"", desc="Offer Xian the unending search — go look at it together.", leadsTo="a33_horizon", flag="a33_xian_beyond", karma=4,
     recap="You offered Xian the road to the further archives, and went with them to see the seam."},
  },
}

-- ----------------------------------------------------------------------------
-- DIALOGUE/TRAVEL: Ninefold Ferry — the Warden
-- ----------------------------------------------------------------------------
S.a33_ferry = {
  id="a33_ferry", act=33, seq=2, lane=5,
  title="The Ninefold Ferry",
  branchName="Where Everyone Crosses",
  branchDesc="The docks where you first stepped into this world. The old ferryman is gone; in his place, impossibly, the Warden has come down off the Sealed Throne to sit at the oar.",
  desc="At the docks you find the Warden, come down from the Throne to ferry souls.",
  logTitle="The Warden At The Oar",
  logText="The Ninefold Ferry docks are the same weathered planks you stepped onto on your first day, when everything was strange and Xian's hand on your shoulder was the only fixed point in a spinning world. Nine ferry-ropes now, where there were once a handful — one for each Thread, the boatmen say, though they don't know why."..NL..NL.."At the end of the longest pier sits a figure you never expected to see anywhere but the Sealed Throne. The Warden. Ancient, patient, vast with memory, holding a ferryman's oar across both knees as if it were the most natural thing in the world."..NL..NL.."\"You stabilized the Formation,\" the Warden says, in that voice that speaks in long memory, addressing the water more than you. \"You woke the Ninth Thread. The Throne I guarded does not need guarding now; the thing it sealed was unsealed when the world was remade. So I came down. An immortal must do something with forever, and I find I would rather carry people across a river than keep them from a door. Sit. Before you choose what you become, hear what I have learned about thrones — and about endings.\"",
  location="ninefold_ferry_docks",
  npc="the Warden",
  choices={
    {title="\"You guarded a throne for an age. Tell me what they cost.\"", desc="Ask the immortal what power does to the one who holds it.", leadsTo="a33_hub", flag="a33_asked_thrones", karma=4,
     recap="The Warden warned you that a throne corrupts not into tyranny but into function."},
    {title="\"Why a ferry? Of all the things forever could be.\"", desc="Ask why the immortal chose this small, endless work.", leadsTo="a33_hub", flag="a33_asked_ferry_why", karma=5,
     recap="The Warden taught you it prefers the work that never finishes — and that endings should too."},
    {title="Take an oar and cross the river once, in silence", desc="Work the ferry beside the Warden; let the river answer.", leadsTo="a33_hub", flag="a33_took_oar", karma=6,
     recap="You took an oar and crossed the river beside the Warden without a word."},
  },
}

-- ----------------------------------------------------------------------------
-- TRAVEL/REVELATION: Horizon of Further Archives (also the loop-back target
-- from the decision, and the Xian-offer follow-up)
-- ----------------------------------------------------------------------------
S.a33_horizon = {
  id="a33_horizon", act=33, seq=4, lane=0,
  title="The Seam of the World",
  branchName="The Horizon Beyond",
  branchDesc="At the edge of the order you authored, the world thins to a seam — and past it, faint and uncountable, glimmer the archives beyond even the three. The work is never finished. Only inherited.",
  desc="You stand where the world thins and glimpse the further constructs.",
  logTitle="Archives Beyond The Archives",
  logText="There is a place above Lanqiao where a stair you do not remember anyone building climbs to a ledge of pale stone, and at the ledge the world thins. Not ends — thins, the way a held note thins at the top of a singer's range, where you can hear the silence pressing in behind the sound."..NL..NL.."And through the thinness, past the seam of the reality the Architects wove and you remade, there is more. You feel it before you can make yourself believe it: further constructs, fainter and stranger and older or younger than the three, an uncountable receding of works behind works. The First Archive held the past. The Second held the reach. The Third held the feared futures. And beyond them, beyond the gate you answered, archives beyond the archives, going back past where the Architects themselves could see."..NL..NL.."This is the closing revelation, and it is very simple and it breaks something open in you: the work of understanding reality is never finished, only inherited — handed from one set of hands to the next, like an oar, like a ledger, like a child half-called back from the dark. The Architects did not complete it. The listener did not. You will not. Whatever you choose down in the hall, this will still be here, glimmering, the morning after.",
  location="horizon_of_further_archives",
  choices={
    {title="\"Then let someone inherit it from me. I'll stay and tend.\"", desc="Let the unfinishable work be a reason to root, not roam.", leadsTo="a33_hub", flag="a33_root_compassion3", karma=6,
     recap="Facing the unfinishable work, you leaned toward staying and letting someone inherit it from you."},
    {title="\"Then I refuse to stop. I'll go out to meet it.\"", desc="Let the further archives call you onward.", leadsTo="a33_hub", flag="a33_seed_curiosity", karma=4,
     recap="The further archives called you, and you leaned toward going out to meet them."},
    {title="\"Then no one should sit a throne over a thing this large.\"", desc="Let the scale of it argue for laying power down.", leadsTo="a33_hub", flag="a33_seed_pragmatism3", karma=3,
     recap="The sheer scale of the further archives leaned you toward laying all power down."},
    {title="Descend the stair to the hall, the seam at your back", desc="Carry the revelation down to the place of decision.", leadsTo="a33_hub", flag="a33_ret_horizon", karma=2,
     recap="You descended from the seam of the world, carrying its revelation down to the hall."},
  },
}

-- ----------------------------------------------------------------------------
-- THE DECISION (fork: four non-reconverging branches + gated loop-back)
-- ----------------------------------------------------------------------------
S.a33_decision = {
  noInstants=true, tenDone=true, id="a33_decision", act=33, seq=5, lane=3,
  title="The High Room",
  branchName="What You Become",
  branchDesc="You climb to the high room of the Threshold, where the whole river bends below and the seam of the world glimmers at the edge of sight. Here the four roads part, and they do not meet again.",
  desc="The irreversible choice: four endings that will not reconverge.",
  logTitle="The Parting Of The Four Roads",
  logText="The high room of the Threshold is bare except for a window that takes in everything — the green bend of the river, the nine ropes of the ferry, the rooftops full of arrived strangers, and far off the pale glimmer where the world thins toward the archives beyond. You climbed here to stop tending the door and decide what you are."..NL..NL.."You have carried the whole arc to this room: the towns and the border courts, the drowned ruin, the desert and the monasteries, the three Archives and the silent mind you answered at the gate. The Architects left mercy, or control, or a test, and you have spent the saga learning it was all three and none, and that the answer was never theirs to give. It is yours. And it is one answer, made once, that will not be unmade."..NL..NL.."Four roads part from this window, and the cruelty and the mercy of an ending is that they do not converge again. Tend the world you healed. Ascend past the threshold. Lay the burden down. Or set out for the archives beyond. Choose, and become it.",
  location="lanqiao_rebuilt_threshold",
  choices={
    {title="Tend the world you healed — stay, and keep the door", desc="Compassion. Root the once-modern outsider here for good; care for the souls the net now catches.", leadsTo="a33_end_tend", flag="a33_chose_tend", karma=20, major=true,
     locksOut={"Ascend Beyond The Threshold","Lay The Burden Down","Set Out For The Archives Beyond"}, lockFlag="a33_path_tend",
     gate=function(G) return G.flags and not G.flags.a33_path_ascend and not G.flags.a33_path_layd and not G.flags.a33_path_seek end,
     recap="You chose to stay and tend the world you healed, rooting yourself here for good."},
    {title="Ascend beyond the threshold — take Architect-authority past the seam", desc="Ambition. An apotheosis that leaves the human scale and your companions behind.", leadsTo="a33_end_ascend", flag="a33_chose_ascend", karma=-16, major=true,
     locksOut={"Tend The World You Healed","Lay The Burden Down","Set Out For The Archives Beyond"}, lockFlag="a33_path_ascend",
     gate=function(G) return G.flags and not G.flags.a33_path_tend and not G.flags.a33_path_layd and not G.flags.a33_path_seek end,
     recap="You chose to ascend past the seam of reality, leaving the human scale behind."},
    {title="Lay the burden down — walk away from power entirely", desc="Pragmatism. A peace that frees you, frees Xian, and abandons those who relied on your hand.", leadsTo="a33_end_layd", flag="a33_chose_layd", karma=-2, major=true,
     locksOut={"Tend The World You Healed","Ascend Beyond The Threshold","Set Out For The Archives Beyond"}, lockFlag="a33_path_layd",
     gate=function(G) return G.flags and not G.flags.a33_path_tend and not G.flags.a33_path_ascend and not G.flags.a33_path_seek end,
     recap="You chose to lay the whole burden down and let the world govern itself."},
    {title="Set out for the archives beyond — refuse the ending", desc="Curiosity. Choose the unending search and a journey the saga leaves open.", leadsTo="a33_end_seek", flag="a33_chose_seek", karma=8, major=true,
     locksOut={"Tend The World You Healed","Ascend Beyond The Threshold","Lay The Burden Down"}, lockFlag="a33_path_seek",
     gate=function(G) return G.flags and not G.flags.a33_path_tend and not G.flags.a33_path_ascend and not G.flags.a33_path_layd end,
     recap="You refused the ending and set out for the archives beyond, into the unending search."},
    {title="Go back down and walk the Threshold once more before you choose", desc="Re-read the place and its people; closes once you have heard them all and seen the seam.", leadsTo="a33_hub", flag="a33_rewalk_before_choice",
     gate=function(G) return G.flags and not (G.flags.a33_saw_horizon and G.flags.a33_saw_shan and G.flags.a33_saw_baifeng and G.flags.a33_saw_xian and G.flags.a33_saw_ferry) end,
     recap="You went back down to walk the Threshold once more before making the final choice."},
  },
}

-- ----------------------------------------------------------------------------
-- ENDING 1 — TEND (compassion)
-- ----------------------------------------------------------------------------
S.a33_end_tend = {
  id="a33_end_tend", act=33, seq=7, lane=4,
  title="Tend the World You Healed",
  branchName="Tend The World You Healed",
  branchDesc="You set the choice down like a stone into still water and stay. The outsider who was pulled from another world roots here for good, keeper of the net's gentle catch. Bai Feng gets her ordinary afternoons; Shan, a hand that will not leave.",
  desc="Compassion ending: you remain, and care for the souls the mercy gathers.",
  logTitle="The Outsider, Rooted",
  logText="You do not ascend. You do not walk away. You go back down the stair and you take the ledger from Shan's hands — not to replace him, but to stand beside him — and you stay."..NL..NL.."It is the smallest of the four endings and you feel its size anyway. The souls the net catches will keep arriving at Lanqiao, the half-called and the in-between, and now there is a hand here that will not leave: yours. The modern person who was pulled out of another world by an enigmatic guide, who cultivated up through the Realms and walked the length of the Architects' work, lays all of that down into one green river-town and becomes, at last, of this world. Not its master. Its keeper. Bai Feng gets her ordinary afternoons and you are there to make them safe. Shan teaches you the records and you teach the one who comes after."..NL..NL.."Far off, the seam of the world still glimmers toward the archives beyond. You see it some mornings from the high window. You do not go. You stay, and you tend, and you let someone, someday, inherit the glimmer from you. The threads of ambition and curiosity and easy freedom are roads you can see from here and will never walk — and that, you decide, is exactly what it means to have chosen. This is what the once-modern outsider was for.",
  location="lanqiao_rebuilt_threshold",
  nextStep="a33_exit",
  choices={
    {title="Take up the keeper's life, and let the arc come to rest", desc="The compassionate ending; root here for good.", leadsTo="a33_exit", flag="a33_tend_final", karma=12, major=true,
     recap="You took up the keeper's life at Lanqiao and let the long arc come to rest."},
  },
}

-- ----------------------------------------------------------------------------
-- ENDING 2 — ASCEND (ambition)
-- ----------------------------------------------------------------------------
S.a33_end_ascend = {
  id="a33_end_ascend", act=33, seq=7, lane=0,
  title="Ascend Beyond the Threshold",
  branchName="Ascend Beyond The Threshold",
  branchDesc="You take the Architect-authority you earned at the gate and carry it past the seam of reality. The human scale falls away below you, and your companions with it — Bai Feng's storm three valleys off, Xian inherited or cut loose, the warm small life set down at the bottom of the stair.",
  desc="Ambition ending: an apotheosis that leaves the human scale behind.",
  logTitle="Past The Seam, And Larger",
  logText="You take the seat. Not the throne of a sect or a kingdom — the authority of the ones who wove reality, which you earned by deed when you stabilized the Formation and woke the Ninth Thread and answered the silent mind at its own gate. And you do not hold it here, in a river-town, at human size. You carry it up the stair to the seam of the world, and you step through."..NL..NL.."Bai Feng was right. It is not a place, it is a scale. You feel yourself unfold past the edges that loved ones could hold. The rooftops of Lanqiao become a pattern, then a principle, then a fond and distant fact. Shan's ledger, the Warden's oar, Bai Feng at the water — they recede not because you stop caring but because caring at this size is a different and lonelier thing, a weather felt three valleys off. Whatever Xian became when you reached for the seat — your instrument now, or a thread you cut to spare them — you go up alone into work no human hand was meant to do."..NL..NL.."You become an Architect, late and self-made, and you bend yourself to the archives beyond not as a searcher but as a force. It is an apotheosis. It is everything ambition promised, and the roads of mercy and easy peace are forever closed behind you. And it is paid for exactly as the river-town warned: in the warm small scale of a life, set down at the bottom of the stair, where the people who could find your edges are still standing, looking up at a brightness that used to have a face.",
  location="horizon_of_further_archives",
  nextStep="a33_exit",
  choices={
    {title="Cross the seam, and let the human scale fall away", desc="The ambitious apotheosis; leave the small life behind.", leadsTo="a33_exit", flag="a33_ascend_final", karma=-10, major=true,
     recap="You crossed the seam into apotheosis and let the human scale fall away below you."},
  },
}

-- ----------------------------------------------------------------------------
-- ENDING 3 — LAY IT DOWN (pragmatism)
-- ----------------------------------------------------------------------------
S.a33_end_layd = {
  id="a33_end_layd", act=33, seq=7, lane=5,
  title="Lay the Burden Down",
  branchName="Lay The Burden Down",
  branchDesc="You claim nothing and command nothing. You set every thread of authority down and let the world govern itself — a clean freedom that frees you and frees Xian into a small mortal life, and abandons the ones who reached for your hand to a world that will hold most of them and drop a few.",
  desc="Pragmatism ending: you walk away from power, and the world stands or falls alone.",
  logTitle="The Hand, Opened",
  logText="You open your hand. That is the whole of it, and it is the hardest thing you have done in this world. You take no seat. You command no construct. You let the order you authored become a thing that runs without an author, and you let the world govern itself, because a world that needs your hand forever is not healed, only held."..NL..NL.."The thread that bound Xian goes slack and then parts, clean, and your guide becomes a person — smaller than they have ever been, free for the first time since the Architects made them, blinking in the river-light like someone stepping out of a very long room. That, at least, is a mercy with no asterisk. But you make yourself look squarely at the cost, because pragmatism that lies about its costs is just ambition in a humbler coat. The souls Shan keeps, the half-called and the in-between, the filings that gathered to your lodestone — some of them will scatter now. The world will hold most and drop a few, and the few are real, and you are choosing to let the world be responsible for them instead of you."..NL..NL.."It is a peace. A true one. You walk down to the ferry and you are no one's keeper and no one's force and no one's instrument — just a person who did an enormous thing and then, wisely or coldly, declined to keep doing it forever. The roads of staying and of apotheosis are shut behind you for good. The Warden nods from the oar, one finished guardian to another, and asks if your hands have remembered what they are for now that the holding is over.",
  location="ninefold_ferry_docks",
  nextStep="a33_exit",
  choices={
    {title="Walk away free, and let the world stand on its own", desc="The pragmatic peace; lay it all down for good.", leadsTo="a33_exit", flag="a33_layd_final", karma=0, major=true,
     recap="You walked away free, laying every burden down and letting the world stand alone."},
  },
}

-- ----------------------------------------------------------------------------
-- ENDING 4 — SEEK (curiosity)  → the road the saga leaves open
-- ----------------------------------------------------------------------------
S.a33_end_seek = {
  id="a33_end_seek", act=33, seq=7, lane=1,
  title="Set Out for the Archives Beyond",
  branchName="Set Out For The Archives Beyond",
  branchDesc="You refuse the ending. The machines have fallen silent, but the seam still glimmers, and you choose the one road with no gate at its end — the unending search the saga leaves deliberately open. Xian walks beside you, or you go alone with the whole arc folded into you.",
  desc="Curiosity ending: you depart toward the further constructs, the search unfinished.",
  logTitle="The Road With No Gate",
  logText="You will not let it end. Not because you fear stillness, but because you stood at the seam and felt the truth of the closing revelation in your teeth: the work of understanding reality is never finished, only inherited — and you find you would rather carry it than hand it on. So you refuse the ending the way you once refused Shuren's solution, the way you refused to let the listener judge the ones who came after. You pack light. You go to the seam."..NL..NL.."If you asked Xian to come, your guide is there at the foot of the stair, no longer an examiner's kindness delivering you to a gate, but a companion stepping onto the one road they were never built for — a road with no gate, no handing-over, no end. If you go alone, you go with the whole arc folded into you and the warmth of those you leave lifted in farewell. Either way you climb, and the green river-town drops behind, and the seam opens not onto apotheosis and not onto peace but onto more: the archives beyond the three, the constructs behind the constructs, going back past where even the Architects could see."..NL..NL.."The Architects' machines have fallen silent. The saga of the Threads is done. And your story refuses to be, because some part of you was always the modern person who could not stop asking what was on the other side of the door. The roads of rooting and of laying it down are shut behind you, and you do not look back at them. You step through the seam into the unending search, and the last thing this telling sees of you is your back, and the dark ahead full of faint and uncountable lights, and a road the saga will not follow — because it was always meant to be yours to walk, into questions it deliberately leaves open.",
  location="horizon_of_further_archives",
  nextStep="a33_exit",
  choices={
    {title="Step through the seam, into the questions left open", desc="The unending search; refuse the ending and go.", leadsTo="a33_exit", flag="a33_seek_final", karma=6, major=true,
     recap="You stepped through the seam into the unending search the saga leaves open."},
  },
}

-- ----------------------------------------------------------------------------
-- SPINE EXIT — denouement coda (branch-aware), routes to ongoing_cultivation
-- ----------------------------------------------------------------------------
S.a33_exit = {
  id="a33_exit", act=33, seq=9, lane=3,
  title="The Machines Fall Silent",
  branchName="The Archives Beyond",
  branchDesc="However you chose, the Architects' constructs go quiet at last. The arc is finished — but the closing truth remains: there are archives beyond even these, and the work is never finished, only inherited.",
  desc="The denouement: the machines fall silent, and the saga returns to a familiar place made new.",
  logTitle="What Is Inherited, Never Finished",
  logText="One by one, the Architects' machines fall silent. The First Archive's patient dust, the Second's drowned shelves, the Third's catalogue of dread, the silent mind that wore three faces and judged the world from the dark — all of it goes quiet, its long work answered, its question carried out of its hands and into yours, and then past yours, whichever ending you authored."..NL..NL.."And Lanqiao remains. The river bends green below the Rebuilt Threshold the way it did the morning you first stepped off the boat into a world you did not understand, with a stranger's hand on your shoulder. The place is the same and it is utterly changed, because you walked the whole length of the Archives Beyond and came back and made a choice that cannot be unmade — to tend, to ascend, to lay it down, or to go on searching — and each of those is a different world now, rooted permanently in which thread you followed when the threads refused to reconverge. Bai Feng whole or a storm three valleys off; Xian freed, inherited, or walking beside you into the dark; the caught souls held or scattered. There is no taking it back, and that is what made it mean anything."..NL..NL.."But the closing revelation outlasts every ending. There are archives beyond even these. Behind the constructs, more constructs; behind the questions, more questions; and the work of understanding what reality is for is never finished — only inherited, handed from one set of mortal or immortal hands to the next, forever. The machines are quiet. The saga is told. And somewhere past the seam of the world, faint and uncountable, the further lights go on glimmering, waiting for whoever comes next to begin again. Go on. The cultivation never truly ends.",
  location="lanqiao_rebuilt_threshold",
  nextStep="ongoing_cultivation",
  choices={
    {title="Return to your endless cultivation", desc="The arc is finished; let the practice go on without end.", leadsTo="ongoing_cultivation", flag="a33_to_ongoing", major=true,
     recap="With the arc finished and the machines silent, you returned to the cultivation that never ends."},
  },
}

M.STEPS = S
return M
