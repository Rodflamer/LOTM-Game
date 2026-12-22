-- XianStory122: Act 22 — The Price of Knowing (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- ACT 22 — THE PRICE OF KNOWING
-- Aftermath of the Second Archive. The wounded company climbs to the
-- Coldhearth Waystation to tend injuries, bury losses, and reckon with
-- what the south cost them. Bai Feng's mind is fraying — Archive-memory
-- bleeds into hers; she sometimes speaks as the dead. Dawei carries
-- Shuren's true objection to the Ninth Thread, and it reframes the road.
-- Locations: high_pass_road, coldhearth_waystation, memorial_cairns
-- Four non-reconverging branches: Anchor (compassion), Conduit (ambition),
-- Confession (curiosity), Cut Losses (pragmatism).
-- =====================================================================

-- ---------------------------------------------------------------------
-- ENTRY (spine: seq 0, lane 3)
-- ---------------------------------------------------------------------
S.a22_entry = {
  id="a22_entry", act=22, seq=0, lane=3,
  title="The Long Climb Up",
  branchName="Out Of The South",
  branchDesc="The expedition staggers up the high-pass road, carrying its wounded and its dead, toward the only shelter for fifty li: the Coldhearth Waystation.",
  desc="The company climbs out of the south, broken and counting losses.",
  logTitle="The High-Pass Road",
  logText="The south is behind you now, and it did not let you leave whole. You climb the high-pass road in a thin column, slower than you have ever moved, because the wounded set the pace and the dead set the silence. Snow has not yet come to these heights, but the wind has, scouring the switchbacks, carrying the cold smell of stone that has never been warm."..NL..NL.."Riv walks point out of habit, though there is nothing to track up here but weather. Shan keeps to the rear with the litters, murmuring the small words a monk keeps for the hurt. And in the middle of the line walks Bai Feng, who read the Second Archive too deeply, who has not spoken in her own voice since the chamber closed. When she does speak, it is not always her. Ahead, a lantern burns against the dusk — the Coldhearth Waystation, a long house of black timber set into the mountain's shoulder, where caravans winter and confessions come easy. A keeper with a face like a dried apple opens the door without a word, sees the litters and the bandages and the way Bai Feng stares through her, and steps back to let you all in.",
  location="high_pass_road",
  nextStep="a22_hub",
  choices={
    {title="Push to reach the lantern before full dark", desc="Get the wounded under a roof.", leadsTo="a22_hub", flag="a22_pushed_on", karma=4,
     recap="You drove the column hard to get the wounded under a roof before nightfall."},
    {title="Call a halt and let the litters rest on the climb", desc="A slower, gentler ascent.", leadsTo="a22_hub", flag="a22_eased_climb", karma=3,
     recap="You let the litters rest on the climb, choosing the wounded's comfort over speed."},
  },
}

-- ---------------------------------------------------------------------
-- HUB — Coldhearth Waystation (seq 1, lane 3)
-- ---------------------------------------------------------------------
S.a22_hub = {
  id="a22_hub", act=22, seq=1, lane=3,
  title="Coldhearth Waystation",
  branchName="The Coldhearth Hearth",
  branchDesc="The waystation is your refuge for as long as you need it. Tend the wounded, sit with Bai Feng, hear Dawei out, climb to the cairns, resupply — or decide it is time to go.",
  desc="Hub: rest, tend the wounded, sit with the broken, and choose your reckonings.",
  logTitle="A Place To Mend",
  logText="Days settle over the Coldhearth like the snow that has not yet come. The keeper feeds you, mends what cloth can be mended, asks nothing until everyone is by the fire with broth in their hands, and lets you be. Caravan folk drift through — a salt train going down, a furrier's string going up — trading news and spirit stones by the fire, careful around your wounded, careful around the woman who sometimes answers questions no one asked."..NL..NL.."Here you can let the wound of the south close, or refuse to. Bai Feng sits by the eastern window where the light is, fraying. Dawei keeps to the woodpile and the dark, carrying something he has not said. Above the inn the memorial cairns wait for hands to stack them, because the ground up here is too hard to dig. Shan moves among all of it, gentle, keeping the records of who you were when you came in. This is the hour the journey slows to a human scale — and what you choose to spend it on will shape every road after.",
  location="coldhearth_waystation",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a22_loop_hearthfire", title="Cultivate by the hearthfire", desc="Draw warmth and Qi from the old fire while you rest.", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 8, cap) end},
    {id="a22_loop_trade", title="Trade by the fire with caravan folk", desc="Barter salvage and news for spirit stones.", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Sit with Bai Feng at the eastern window", desc="Tend the friend who is fraying.", leadsTo="a22_baifeng_window", flag="a22_visit_baifeng",
     recap="You went to sit with Bai Feng, who reads the world and is being unwritten by it."},
    {title="Find Dawei at the woodpile", desc="Press the conflicted man on what he carries.", leadsTo="a22_dawei_fire", flag="a22_visit_dawei",
     recap="You sought out Dawei, who has carried Shuren's warning unspoken since the south."},
    {title="Climb to the memorial cairns", desc="Tend the dead the road left you.", leadsTo="a22_cairns", flag="a22_visit_cairns",
     recap="You climbed to the cairns to reckon with the company's losses."},
    {title="Help Shan tend the wounded and the records", desc="Quiet work; a quiet conversation.", leadsTo="a22_shan_ward", flag="a22_visit_shan",
     recap="You worked beside Shan among the wounded, keeping the company together."},
    {title="Resupply from the caravans and the keeper", desc="Buy stores, herbs, and warmth for the road ahead.", leadsTo="a22_supplies", flag="a22_visit_supply",
     recap="You spent time provisioning the company for whatever road comes next."},
    {title="Decide it is time to leave the Coldhearth", desc="Take the high pass onward — the warmth is behind you now.", leadsTo="a22_depart_prep", flag="a22_chose_leave", major=true, lockFlag="a22_left",
     recap="You decided the company had mended all it would mend, and turned to the pass."},
  },
}

-- ---------------------------------------------------------------------
-- EXCURSION/DIALOGUE: Bai Feng at the window (seq 2, lane 2)
-- gateway to BRANCH A (anchor) and BRANCH B (conduit)
-- ---------------------------------------------------------------------
S.a22_baifeng_window = {
  id="a22_baifeng_window", act=22, seq=2, lane=2,
  title="The Eastern Window",
  branchName="The One Who Is Fraying",
  branchDesc="Bai Feng read the Second Archive too deeply. Now its dead bleed into her — she answers in voices not her own, and her own past is going thin. You must choose how to hold her.",
  desc="A conversation with Bai Feng, whose self is coming unwoven.",
  logTitle="Bai Feng, At The Light",
  logText="She sits in the one bright corner, knees drawn up, watching the pass road as if waiting for someone who died a thousand years ago to come around the bend. When you sit, she does not turn at once. Then she says, in a man's flat northern accent that is not hers: \"The granaries held until the third winter. After that we ate the seed.\" A pause. Her own voice surfaces, frightened and small: \"I'm sorry. That was a man named Oru. He's been in my head since the chamber. They all have.\""..NL..NL.."Her hands are shaking. \"I read too far. I wanted to understand what the Architects left, and I do now, but it came in with their dead inside it. Names. Last days. The way a woman's kitchen smelled the morning the Collapse came. I can't tell anymore where their grief stops and mine starts. I can feel it eating the parts of me that aren't useful. My mother's face went yesterday. I went to find it and there was just a door, and the wrong house behind it.\" She finally looks at you, clear-eyed and terrified. \"It isn't haunting. Haunting is when something dead wants something. These don't want — they're just kept. The Archive didn't record what the Architects knew. It recorded who paid for it. And I'm the only place those people exist now. To save myself I have to let the last souls who knew the truth finish dying. So I keep not choosing. Unless someone chooses for me.\"",
  location="coldhearth_waystation",
  npc="Bai Feng",
  nextStep=nil,
  choices={
    {title="\"Then we anchor you. We sit here as long as it takes. Let them go.\"", desc="Offer to hold her to herself, whatever the cost in time.", leadsTo="a22_anchor", flag="a22_offer_anchor", karma=15, major=true,
     locksOut={"The Voice Of The Dead"}, lockFlag="a22_path_anchor",
     recap="You promised Bai Feng you would anchor her to herself, even if it cost the expedition weeks."},
    {title="\"The dead in you know where the Third Archive is. Let me ask them.\"", desc="Encourage her to channel the Archive-dead for answers.", leadsTo="a22_conduit", flag="a22_offer_conduit", karma=-13, major=true,
     locksOut={"Holding Her Whole"}, lockFlag="a22_path_conduit",
     recap="You asked Bai Feng to channel the Archive-dead for the Third Archive's location, knowing it would cost her more of herself."},
    {title="\"I can't choose this yet.\" — Sit with her, then carry it back to the fire", desc="Listen; do not decide. Return to the hub.", leadsTo="a22_hub", flag="a22_baifeng_deferred", karma=6,
     gate=function(G) return G.flags and not G.flags.a22_path_anchor and not G.flags.a22_path_conduit end,
     recap="You could not yet choose for or against Bai Feng, and carried the weight back to the fire."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH A — ANCHOR (compassion) (seq 4, lane 1) -> exit
-- ---------------------------------------------------------------------
S.a22_anchor = {
  id="a22_anchor", act=22, seq=4, lane=1,
  title="Anchor Her To Herself",
  branchName="Holding Her Whole",
  branchDesc="You stop the expedition. For weeks you feed Bai Feng her own past back to her one detail at a time, until the dead recede and a frightened, intact friend remains. The Third Archive grows colder by the day. You do not care.",
  desc="Weeks of patient work keep Bai Feng whole — and cost you the head start.",
  logTitle="The Long Anchoring",
  logText="It takes weeks, and it is the slowest work you have ever done. Every day you sit with her in the bright corner and give her back to herself, piece by stubborn piece. You make her say her own name until it stops sounding borrowed. Shan brings the temple's mind-stilling rites; Riv, who has no patience for any of this, sits the night watches anyway so you can sleep. When the dead surface — Oru's granaries, a kitchen's smell, a thousand-year-old last morning — you name them aloud and then you name her louder, and slowly the door in her stops opening onto the wrong house."..NL..NL.."One grey morning she wakes and says, in her own voice, \"My mother had a gap in her teeth. She whistled when she laughed. I have her back.\" And she weeps, and it is grief and not unmaking, which is the difference between a wound and a haunting. The Archive's dead are mostly washed out of her now — and the Third Archive's location went with them, if it was ever truly in there at all. Somewhere far off, Ironwood is moving, unhindered. You have spent your head start on a single friend, and when you look at her whole, you find you would spend it again. The pass road waits north. You will find the Third Archive the slow, honest way, or not at all.",
  location="coldhearth_waystation",
  npc="Bai Feng",
  nextStep="a22_exit",
  choices={
    {title="\"You're worth more than a head start. Always were.\"", desc="Accept the cost; the company is whole, the hunt is cold.", leadsTo="a22_exit", flag="a22_anchored_done", karma=12,
     recap="You held Bai Feng whole and accepted that the Third Archive's trail had gone cold — a friend over a head start."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH B — CONDUIT (ambition) (seq 4, lane 5) -> exit
-- ---------------------------------------------------------------------
S.a22_conduit = {
  id="a22_conduit", act=22, seq=4, lane=5,
  title="Use Her As A Conduit",
  branchName="The Voice Of The Dead",
  branchDesc="You ask Bai Feng to stop fighting and let the Archive's dead speak. Night after night she opens, and the dead pour out answers about the Third Archive — and take a little more of her with each one. You learn where to go. You are not sure who comes back.",
  desc="You channel the Archive-dead for the Third Archive — and lose more of Bai Feng.",
  logTitle="What The Dead Will Tell",
  logText="She does not refuse. That is the worst of it — she is too far gone, or too kind, or too curious herself, and she says, \"All right. Ask them.\" So you ask, night after night, and night after night she opens like a door and lets them through. Shan will not be in the room for it. Riv stands outside with her jaw set. You write down everything: a name for the Third Archive's keeping-place, a star to steer by, a drowned road, a price. The dead are precise. They were made to be."..NL..NL.."And each answer costs her. After the star, she cannot remember learning to read formations, though she still can. After the drowned road, she calls Shan by a stranger's name and means it. On the last night she gives you the Third Archive's bearing in a chorus of voices, none of them hers, and when it is done she looks at you with borrowed eyes and asks, politely, who you are. Then, surfacing for one terrible moment, entirely herself: \"Did we get it? Was it worth me?\" You have the bearing. You are weeks ahead of Ironwood now. The woman who got it for you is mostly somewhere else, and you understand at last that the Archive's true cruelty was never the dead it held — it was making the living choose how much of themselves to trade for them.",
  location="coldhearth_waystation",
  npc="Bai Feng",
  nextStep="a22_exit",
  choices={
    {title="\"It was worth it. We have the Third Archive.\"", desc="Take the knowledge; carry what's left of her onward.", leadsTo="a22_exit", flag="a22_conduit_done", karma=-12,
     recap="You took the Third Archive's bearing from the Archive-dead, at the cost of most of who Bai Feng was."},
  },
}

-- ---------------------------------------------------------------------
-- EXCURSION/DIALOGUE: Dawei at the woodpile (seq 2, lane 4)
-- gateway to BRANCH C (confession), with a gated loop-back via spare
-- ---------------------------------------------------------------------
S.a22_dawei_fire = {
  id="a22_dawei_fire", act=22, seq=2, lane=4,
  title="The Woodpile",
  branchName="Shuren's Old Companion",
  branchDesc="Dawei followed Shuren before he followed you. Since the south he has carried something unsaid — the real shape of Shuren's objection to the Ninth Thread. Press him, ask after the man, or let him keep it.",
  desc="Dawei, conflicted, is ready to say the thing he has carried since the Throne.",
  logTitle="Dawei, In The Dark",
  logText="He is splitting wood the company does not need, in the cold past the lantern's reach, because the work gives his hands something to do that is not remembering. When you come near he sets the axe down and looks at you a long moment, and you can see him deciding."..NL..NL.."\"The south broke something loose in me,\" he says. \"Watching that Archive. Watching her read it.\" He means Bai Feng. \"Shuren tried to tell me, before the Throne, before you turned him aside. I didn't want to hear it then, because hearing it meant we were on the wrong road. I think I have to say it now, to someone, or it'll rot in me like it rotted in him.\" He turns a split log over in his hands. \"Or you can tell me to keep splitting wood and we'll both pretend I never started. Your call. I owe you that much — to let it be your call.\"",
  location="coldhearth_waystation",
  npc="Dawei",
  nextStep=nil,
  choices={
    {title="\"Say it. What did Shuren really object to?\"", desc="Press him; hear the warning out, whatever it reframes.", leadsTo="a22_confession", flag="a22_press_dawei", karma=4, major=true,
     recap="You pressed Dawei to finally speak Shuren's true objection to the Ninth Thread."},
    {title="\"Shuren was your friend for thirty years. What did leaving him cost YOU?\"", desc="Ask about the man, not the doctrine — then hear the warning.", leadsTo="a22_confession", flag="a22_dawei_personal_q", karma=8, major=true,
     recap="You asked Dawei what leaving Shuren cost him before letting him speak the warning."},
    {title="\"Keep it. Some truths only weigh more once they're shared.\"", desc="Let him keep splitting wood; spare you both — for now.", leadsTo="a22_dawei_spare", flag="a22_spared_dawei", karma=2,
     recap="You let Dawei keep Shuren's warning unspoken, choosing not to carry it yourself."},
  },
}

-- Dawei spared follow-up (seq 3, lane 5) -> gated LOOP-BACK to confession or hub
S.a22_dawei_spare = {
  id="a22_dawei_spare", act=22, seq=3, lane=5,
  title="Let Him Keep It",
  branchName="The Unspoken Thing",
  branchDesc="You tell Dawei to keep Shuren's warning. He nods, relieved and not relieved. The thing stays in the dark between you — and you can change your mind, until you leave the Coldhearth.",
  desc="You spare Dawei the telling; the warning waits, if you ever want it.",
  logTitle="Wood For The Fire",
  logText="He nods slowly, and picks up the axe again, and there is relief in his shoulders and something heavier underneath it. \"All right,\" he says. \"Maybe that's the kindness.\" He splits another log. \"But it's here if you want it. I'm not going to carry it down to the Third Archive and have it come out sideways at the worst moment. So — while we're at this fire. That's the window.\""..NL..NL.."You leave him to the woodpile and the cold. The thing he did not say stands in the dark between you like an eleventh companion, patient, unsleeping. You can go back to it, while you are still at the Coldhearth. Once you take the pass, the window he gave you closes, and whatever Shuren knew goes back into the dark with the man who knew it.",
  location="coldhearth_waystation",
  npc="Dawei",
  nextStep=nil,
  choices={
    {title="Reconsider — go back and ask him after all", desc="Reopen the confession while the window is still open.", leadsTo="a22_confession", flag="a22_reopened_confession", major=true,
     gate=function(G) return G.flags and not G.flags.a22_left and not G.flags.a22_heard_confession end,
     recap="You changed your mind and went back to hear Shuren's warning before leaving Coldhearth."},
    {title="Leave it in the dark and return to the fire", desc="Back to the hub; the warning stays unsaid.", leadsTo="a22_hub", flag="a22_left_it_dark",
     recap="You left Shuren's warning unspoken and returned to the company's fire."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH C — CONFESSION (curiosity) (seq 5, lane 5) -> exit
-- ---------------------------------------------------------------------
S.a22_confession = {
  id="a22_confession", act=22, seq=5, lane=5,
  title="Hear Dawei's Confession Out",
  branchName="What The Threads Take",
  branchDesc="Shuren's true objection was never about which solution was elegant. It was that the Threads do not draw their strength from nothing — they draw it from the living bound near them, slowly, forever. You changed the world. The world is now drinking from everyone in it.",
  desc="Shuren's real warning: the Ninth Thread, and all of them, feed on the living.",
  logTitle="The Real Objection",
  logText="Dawei sets the axe down for good. \"Shuren wasn't a villain. People keep needing him to have been, and he wasn't. He was my friend for thirty years, and at the Throne he was wrong about the one thing that mattered, and I left him there. He didn't curse me. He just looked at me like he understood, and said: go on then, see it for yourself. And I did.\" He breathes out, white in the cold. \"His fight was never which solution was prettier. Eight threads, nine, eighteen — that was never it. It was the thing underneath.\""..NL..NL.."\"The Threads don't make order out of nothing. Nothing does. They make it out of the living. Everyone bound near a Thread — every soul in a sect, a town, a kingdom inside its reach — gives a little. A thread of life, of years, of the small private music a person makes just by existing. So slowly no one feels it leave. The world holds together because it is quietly drinking everyone in it. The Architects knew — the Second Archive is full of it, the arithmetic of who paid. That's what's eating your friend. The Collapse happened because the eleven took too much too fast and the cup ran dry. And Shuren's whole objection to the Ninth Thread was: you're refilling the cup. You're making the world drink again, gently, for ten thousand years, instead of letting it end clean.\" He looks at you, without accusation, only the weight of a thing finally set down. \"You didn't save the world. You put it back on the slow knife. That's what he couldn't make himself say to your face. Now you have to decide what to do, knowing it.\"",
  location="coldhearth_waystation",
  npc="Dawei",
  nextStep="a22_exit",
  choices={
    {title="\"Then the Third Archive isn't a prize. It's the ledger. We have to read it.\"", desc="Reframe the hunt: knowledge first, judgment after.", leadsTo="a22_exit", flag="a22_heard_confession", karma=6,
     recap="Dawei's warning reframed the Third Archive as the ledger of what the Threads take — and made reading it the priority."},
    {title="\"Shuren can be right and still be a coward for not saying it to my face.\"", desc="Reject the warning's hold on you; press on regardless.", leadsTo="a22_exit", flag="a22_rejected_warning", karma=-4,
     recap="You heard Shuren's warning but refused to let it slow you, judging his silence cowardice."},
  },
}

-- ---------------------------------------------------------------------
-- EXCURSION: Memorial cairns (seq 2, lane 5)
-- gateway to BRANCH D (cut losses); grief choices return to hub
-- ---------------------------------------------------------------------
S.a22_cairns = {
  id="a22_cairns", act=22, seq=2, lane=5,
  title="The Memorial Cairns",
  branchName="The Stacked-Stone Dead",
  branchDesc="Above the inn, the road's dead are remembered in cairns, because the ground is too hard to dig. Here you decide what your grief is for — and whether you have time for it at all.",
  desc="The cairns above the waystation: where you bury the south's losses.",
  logTitle="Stones For The Fallen",
  logText="The cairns stand on the slope above the Coldhearth, scores of them, some old enough to have grown lichen, some raw. Caravan-dead, pass-dead, the unlucky of fifty years of winters. The keeper has shown you the stone-pile where the company may build its own. You did not bring all of them out of the south. You brought enough to need cairns. Shan has come up with you, his hands already grey with stone-dust, and waits to see what you will do with your grief."..NL..NL.."\"Grief is not delay,\" he says quietly, when he sees you hesitate. \"It is the toll the living pay to stay human. The ones who skip it think they have saved time. What they have done is begin to die in a different way — the way that does not need a wound. But there is honesty in haste too: the wounded below are also owed, and a monk who lets them worsen so the dead can be wept over has mistaken which sorrow he serves.\" He folds his ruined hands. \"So. Slowly, and name each one? Quickly, and back to the living? Or not at all — there are those who would say Ironwood will not wait for our mourning.\" The wind says the names you have not yet spoken.",
  location="memorial_cairns",
  npc="Shan",
  nextStep=nil,
  choices={
    {title="Build slowly, and speak each name into the stone", desc="Give the dead their full hour, whatever it delays.", leadsTo="a22_hub", flag="a22_grieved_full", karma=12,
     recap="You built each cairn slowly and named every fallen companion, giving grief its full measure, then returned to the fire."},
    {title="Stack the cairns and turn back to the living below", desc="Honest, brief; the wounded still need you.", leadsTo="a22_hub", flag="a22_grieved_brief", karma=4,
     recap="You honored the dead briefly and turned your remaining hours to the living, then returned to the fire."},
    {title="\"There's no time for this. Ironwood won't wait for our mourning.\"", desc="Refuse the grief; harden the survivors and march.", leadsTo="a22_cutlosses", flag="a22_refuse_grief", karma=-10, major=true,
     locksOut={"The Stacked-Stone Dead"}, lockFlag="a22_cut_losses",
     recap="You refused to spend time on grief, insisting the company harden and move before Ironwood regrouped."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH D — CUT LOSSES (pragmatism) (seq 6, lane 4) -> exit
-- ---------------------------------------------------------------------
S.a22_cutlosses = {
  id="a22_cutlosses", act=22, seq=6, lane=4,
  title="Cut Losses And Move",
  branchName="Harden And Go",
  branchDesc="You call the company up before they are ready. No full mourning, no weeks for Bai Feng, no slow confession by the fire. You spend grief like a currency you cannot afford and march the survivors into something colder and more capable. They will hate you a little. They will also live.",
  desc="You refuse the waystation's mercies and drive the survivors onward, harder.",
  logTitle="No Time For The Dead",
  logText="\"Up,\" you tell them, while the cairns are still half-built and Bai Feng is still half a stranger and Dawei's confession is still half-said. \"Ironwood doesn't winter. They're moving south right now, and every day we spend grieving is a day they spend gaining. We mourn by living. We mourn by getting there first.\" Riv meets your eye and nods once — she, at least, understands. Shan does not argue aloud, but something in his face closes like a book."..NL..NL.."They follow. They always follow. But the company that comes down off the Coldhearth slope is not the one that climbed up. It is harder, quieter, more efficient, a degree colder all the way through — survivors who have learned that you will spend their grief to keep them alive, and who are not sure whether to thank you or fear you for it. Bai Feng walks unanchored, the dead murmuring in her, useful and unwhole. You have lost no time at all. You will spend the rest of the road finding out what you traded for it.",
  location="coldhearth_waystation",
  nextStep="a22_exit",
  choices={
    {title="\"We grieve by getting there first. Move out.\"", desc="Take the cold, capable company onward.", leadsTo="a22_exit", flag="a22_cutlosses_done", karma=-8,
     recap="You hardened the survivors and marched them off the Coldhearth without grief, time, or mercy spent."},
  },
}

-- ---------------------------------------------------------------------
-- EXCURSION/DIALOGUE: Shan and the wounded (seq 2, lane 1) -> hub
-- ---------------------------------------------------------------------
S.a22_shan_ward = {
  id="a22_shan_ward", act=22, seq=2, lane=1,
  title="The Warm Wall",
  branchName="Keeper Of Who You Were",
  branchDesc="Shan tends the wounded along the warm wall and keeps the company's true records — not of supplies, but of people: who came in, who they were, what the south did to them. He has been watching you, too.",
  desc="Quiet work and quiet counsel with Shan among the wounded.",
  logTitle="Shan, Among The Hurt",
  logText="Shan moves along the pallets with broth and clean cloth and the small unhurried attention that is his whole art. You join him, and for a while you simply work — lifting, turning, changing dressings, the wordless companionship of people keeping others alive. When he finally speaks it is low, so the wounded won't wake."..NL..NL.."\"I keep the records,\" he says, \"not because anyone will read them, but because someone should remember what each of us was before this road files us down. You came into the south one person; you will leave it another. The question that matters at a place like Coldhearth is not what you will do next — it is which version of you decides it.\" He ties off a bandage. \"Bai Feng frays. Dawei carries his stone. The dead wait on the slope. You cannot do all of it rightly; a place like this gives you only enough hours for some of it. None of those roads is the coward's road — that is the cruelty of Coldhearth, it offers you only honest sins. So go and commit one. I will write down which, and the reason you gave. And one day, when you are someone new, you will read it and know exactly who you were on this mountain.\"",
  location="coldhearth_waystation",
  npc="Shan",
  nextStep=nil,
  choices={
    {title="\"Keep an honest record. Even the parts I'd rather you didn't.\"", desc="Ask him to write you truthfully, flaws and all.", leadsTo="a22_hub", flag="a22_asked_honest", karma=8,
     recap="You asked Shan to record you honestly, including the choices you might regret, and returned to the fire."},
    {title="\"Then point me where I'm needed most.\"", desc="Ask Shan to weigh the choices — he names them, and sends you to choose.", leadsTo="a22_hub", flag="a22_asked_counsel", karma=6,
     recap="You asked Shan's counsel; he named each road honestly and left the choice to you."},
    {title="Finish the work in silence and return to the fire", desc="No counsel needed; back to the hub.", leadsTo="a22_hub", flag="a22_silent_work", karma=4,
     recap="You worked the ward in silence beside Shan and returned to the fire without seeking counsel."},
  },
}

-- ---------------------------------------------------------------------
-- EXCURSION: Resupply (seq 2, lane 0) -> gated re-buy loop-back + hub
-- ---------------------------------------------------------------------
S.a22_supplies = {
  id="a22_supplies", act=22, seq=2, lane=0,
  title="Stores For The Pass",
  branchName="Provisioning The Road",
  branchDesc="The caravans wintering at Coldhearth will trade — herbs for the wounded, cold-weather gear, rumors of the road ahead. Spend stones, gather strength.",
  desc="Trade with the caravans for herbs, gear, and rumor.",
  logTitle="The Caravan Trade",
  logText="The salt train and the furrier's string are glad of custom and gladder of company that isn't bandits, and they spread their goods on the long table: hardpacked travel-stores, mountain herbs that Shan eyes hungrily for the wounded, oiled furs against the pass-cold, and the loose freight of rumor that always rides with caravans. A bearer with a scarred lip leans close and trades you a thing worth more than salt — word that an Ironwood column was seen on the lower road three days past, moving fast, not stopping to grieve anything."..NL..NL.."You restock the company's strength here, and the knowledge that Ironwood is already moving settles cold in your gut. Whatever you choose at Coldhearth, the clock has a face now, and it is unkind. You can keep trading and gathering, or carry the news back to the fire.",
  location="coldhearth_waystation",
  nextStep=nil,
  loops={
    {id="a22_loop_haggle", title="Haggle for herbs and stores", desc="Trade salvage for spirit stones and supplies.", reward="+Spirit Stones every 5s", interval=5,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 4 end},
  },
  choices={
    {title="Buy deep — outfit the company for a hard road", desc="Spend stones for stores and herbs; stay and trade more.", leadsTo="a22_supplies", flag="a22_bought_deep",
     gate=function(G) return G.flags and not G.flags.a22_left end,
     recap="You provisioned the company deeply for the road beyond the pass."},
    {title="Carry the Ironwood rumor back to the fire", desc="Return to the hub with the news.", leadsTo="a22_hub", flag="a22_supply_done",
     recap="You brought word of the moving Ironwood column back to the company's fire."},
  },
}

-- ---------------------------------------------------------------------
-- DEPART PREP — pre-exit gather (seq 7, lane 3) -> gated turn-back + exit
-- ---------------------------------------------------------------------
S.a22_depart_prep = {
  id="a22_depart_prep", act=22, seq=7, lane=3,
  title="Breaking The Camp",
  branchName="The Last Morning",
  branchDesc="You have spent what you came to spend at the Coldhearth. The company gathers at the door, each carrying down the mountain whatever the waystation gave or took from them.",
  desc="The company readies to leave; the waystation's reckoning is complete.",
  logTitle="Leaving Coldhearth",
  logText="On the last morning the keeper gives you cold rations and a long look and says the only sentence she has spoken to you directly: \"Most who come up broken go down broken different. You'll do.\" It is, you understand, high praise from a woman who has watched the worst of fifty winters pass through her door."..NL..NL.."The company assembles at the threshold. You take their measure in the grey light — whoever Bai Feng is now, whatever Dawei set down by the woodpile, whichever dead got their full hour and which got only stones, however cold or whole the survivors have become. The Coldhearth did to each of you exactly what such places do: it slowed the journey to a human scale and made you pay your tolls in something other than blood. The pass road climbs north and east toward the long hunt for the Third Archive. You shoulder your share.",
  location="high_pass_road",
  nextStep="a22_exit",
  choices={
    {title="Go back inside — there's one more reckoning here", desc="Return to the hub while you still can.", leadsTo="a22_hub", flag="a22_one_more_thing",
     gate=function(G) return G.flags and not G.flags.a22_left end,
     recap="At the threshold you turned back for one last reckoning at the Coldhearth."},
    {title="Take the pass and do not look back", desc="Leave the waystation behind for good.", leadsTo="a22_exit", flag="a22_took_the_pass", karma=2,
     recap="You took the high pass north and left the Coldhearth, and its mercies, behind."},
  },
}

-- ---------------------------------------------------------------------
-- EXIT (spine: last node) -> a23_entry
-- ---------------------------------------------------------------------
S.a22_exit = {
  id="a22_exit", act=22, seq=9, lane=3,
  title="The Pass North",
  branchName="The Price, Paid",
  branchDesc="The expedition leaves the Coldhearth changed by what it cost. Whatever you chose — a whole friend or a conduit, a full grief or a cold march, a truth heard or left in the dark — you carry it north toward the hidden Third Archive.",
  desc="The company crosses the high pass, carrying the south's price into the next leg.",
  logTitle="What You Carry North",
  logText="The high pass crests under a white sky, and from the top you can see the whole north laid out cold and immense — ridge beyond ridge, mortal kingdoms hazed blue in the distance, and somewhere past all of it the Third Archive, still hidden, still waiting, still quietly doing whatever the Architects built it to do. Behind you, the Coldhearth's lantern is already lost in the folds of the mountain."..NL..NL.."You did not leave the south whole, and you did not leave Coldhearth unchanged, and that is the price of knowing — that you cannot read what the Architects left and remain the person who began reading. The company that follows you over the pass is the one your choices made: whole or hollowed, grieving or hardened, carrying Shuren's terrible arithmetic or refusing to. Dawei walks with his stone set down at last. Shan keeps the record of who you became on the mountain. And the world, below and all around you, holds together the only way it ever has — by quietly drinking from everyone in it. The road north begins. You know too much now to walk it the way you came.",
  location="high_pass_road",
  nextStep="a23_entry",
  choices={
    {title="Descend the north face toward the hidden Third Archive", desc="Press on into the next leg of the hunt.", leadsTo="a23_entry", flag="a22_into_north", karma=3, major=true,
     recap="You crossed the pass and turned the company north, toward the hunt for the hidden Third Archive."},
    {title="Pause at the crest to steady the company before the descent", desc="A breath at the top of the world, then onward.", leadsTo="a23_entry", flag="a22_crest_breath", karma=4,
     recap="You let the company breathe at the pass's crest, then led them down toward the Third Archive."},
  },
}

M.STEPS = S
return M
