-- XianStory131: Act 31 — The Lesser Constructs Awaken (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- ACT 31 — THE LESSER CONSTRUCTS AWAKEN
-- Your passage through the three Archives has roused the 'other works'
-- the Architects scattered across the world: soul-nets, fate-looms,
-- memory-wells. Now they stir and begin to act on their last buried
-- instructions, and Ironwood and frightened kingdoms race to claim or
-- kill them. The world itself becomes the battlefield. The hub is the
-- Convergent Camp, a war-council where every faction and companion you
-- have gathered (or alienated) assembles for the wide-canvas climax
-- before the final philosophical choice of Act 32.
-- Hub: Convergent Camp.
-- =====================================================================

-- ---------------------------------------------------------------------
-- SPINE ENTRY
-- ---------------------------------------------------------------------
S.a31_entry = {
  id="a31_entry", act=31, seq=0, lane=3,
  title="The Day the Quiet Works Woke",
  branchName="The Lesser Constructs Awaken",
  branchDesc="You return from the Archives to find the world shaking — every small hidden work the Architects left behind has opened its eyes at once.",
  desc="The constructs scattered across the world stir on the same night.",
  logTitle="Eleven Sleepers, One Waking",
  logText="You came down out of the south expecting to rest. Instead you walk into a world that has begun to hum. It started the night you crossed out of the Third Archive — Bai Feng felt it first, sitting bolt upright with both hands over her ears though there was no sound, only the sense of a thousand sleeping things all turning over at once."..NL..NL.."The Architects did not leave only Archives. They seeded the world with lesser works, quiet machines tucked under cities and rivers and mountain roads, each built to do one small thing forever: a soul-net strung beneath a fishing kingdom that catches the drowned and will not let them pass on; a fate-loom in a desert court that has been weaving the luck of three dynasties; a memory-well in a forest town from which the grieving have always drawn one last conversation with their dead. For an age they ran so gently no one knew they were machines at all. They were simply how the world was."..NL..NL.."Now they are awake. Your walking of the Archives was a key turning in a lock none of you knew was connected — and across the world, every lesser construct has roused and begun, patiently and without malice, to carry out the last instruction the Architects ever gave it. No one alive knows what that instruction is. And everyone with power is already racing to own the machines, or to break them, before they find out.",
  location="world_spanning_constructs",
  nextStep="a31_news",
}

S.a31_news = {
  id="a31_news", act=31, seq=1, lane=3,
  title="The Riders' Tally",
  branchName="The World's Alarm Arrives",
  branchDesc="Riders come from every direction at once with the same impossible news — the awakened works are acting, the kingdoms are panicking, and Ironwood is already marching.",
  desc="Reports converge: the constructs act, kingdoms panic, Ironwood marches.",
  logTitle="Every Road Brings the Same Word",
  logText="They come in over three days, the riders, foundering their beasts to reach you: a fisher-priest from the southern coast, a desert envoy with sand still in the seams of his armor, a forester woman who wept the whole last li. They do not know each other. They carry the same news in different shapes."..NL..NL.."On the coast the soul-net has stopped merely holding the drowned and begun gathering them — drawing every untethered spirit for a hundred li into its weave, and the living who go to grieve at the shore do not always come back. In the desert the fate-loom has ceased weaving luck and started weaving a single pattern, the same thread over and over, and the court astrologers say it is counting down. In the forest the memory-well has begun offering the living not their own dead but other people's, and some who drink will not surface from the borrowed grief."..NL..NL.."And behind all of it, one shape moves with purpose where everyone else moves in fear: the Ironwood sect. They have raised a grand host and split it into hands, one reaching for each waking work, and they are not asking the kingdoms' leave. Wei Lan's scouts put their banners three days from the coast already. 'They mean to harvest the constructs,' the envoy says, 'or unmake them. We could not tell which frightens the kingdoms more.'",
  location="world_spanning_constructs",
  nextStep="a31_hub",
}

-- ---------------------------------------------------------------------
-- THE HUB — CONVERGENT CAMP
-- ---------------------------------------------------------------------
S.a31_hub = {
  id="a31_hub", act=31, seq=2, lane=3,
  isHub=true,
  title="Convergent Camp",
  branchName="The Convergent Camp",
  branchDesc="A war-camp pitched at the crossroads of the waking world, where every faction and companion you have gathered — or alienated — has assembled to look to you.",
  desc="Hub: the war-council. Speak with Wei Lan, Kessen, Riv, and Dawei; provision and cultivate; then call the council and choose the world's course.",
  logTitle="Everyone You Gathered, In One Place",
  logText="The Convergent Camp sprawls across a high crossroads where four kingdoms' roads meet, and into it has come everyone the whole long expedition ever touched. Wei Lan's banners and her newly-sworn allies. The remnants of river-towns and border courts that owe you their lives or their grievances. Hunters Riv has called in from the wild. Scholars, refugees, sworn swords, and the wary envoys of frightened kings — all of them pitched in uneasy rings around one central fire, and all of them, you realize as you walk in, looking at you."..NL..NL.."This is what an arc of choices builds: not an army, but a gravity. They came because at every Archive, in every town, you were the hand on the lock. Now the locks are all open at once, and the council that must decide what to do with a waking world is going to look to you to choose its shape."..NL..NL.."There is time, yet, before the host reaches the coast. Time to walk the camp. Wei Lan will press you toward the kingdoms' fear. Kessen prowls the edge of it, scenting the godhood that all these unowned machines represent. Riv reads the whole thing like weather rolling in. And Dawei — Dawei came back up through the door he once chased Shuren into, carrying something he learned on the far side, and he has not yet told anyone what. When you have heard them, call the council, and commit.",
  location="convergent_war_camp",
  nextStep=nil,
  loops={
    {id="a31_loop_drill", title="Cultivate at the council fire", desc="The gathered intent of everyone you saved steadies your own.",
     reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a31_loop_levy", title="Take the kingdoms' tribute", desc="Frightened courts send Spirit Stones to buy your favor.",
     reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 4 end},
    {id="a31_loop_muster", title="Walk the muster lines", desc="Hearing the camp's hopes and fears sharpens your resolve.",
     reward="+Qi every 5s", interval=5,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 5, cap) end},
  },
  choices={
    {title="Hear Wei Lan and the frightened kingdoms", desc="The political read: contain the threat before it spreads.", leadsTo="a31_weilan_talk", flag="a31_saw_weilan",
     recap="You went first to Wei Lan, to hear the kingdoms' fear and her counsel of containment."},
    {title="Walk the camp's edge with Kessen", desc="The restless arrival who sees a network of unowned godhood.", leadsTo="a31_kessen_talk", flag="a31_saw_kessen",
     recap="You sought out Kessen, who prowls the camp scenting the power in the unowned machines."},
    {title="Read the weather with Riv", desc="The tracker who reads a waking world like a storm-front.", leadsTo="a31_riv_talk", flag="a31_saw_riv",
     recap="You went to Riv to read the shape of the crisis like weather rolling in."},
    {title="Find Dawei, returned from beyond the door", desc="They came up the south road this morning, with a hat on, and they haven't said why.", leadsTo="a31_dawei_talk", flag="a31_saw_dawei",
     recap="You found Dawei, returned from beyond the door, carrying something he had not yet told anyone."},
    {title="Provision and steady the camp", desc="Trade, mend, cultivate, and settle the gathered host.", leadsTo="a31_provision", flag="a31_provisioned",
     recap="You took time at the Convergent Camp to provision and steady the gathered host."},
    {title="See what the shouting is about, by the horses", desc="Somebody's walked in under a cut branch.", leadsTo="a31_corrin", flag="a31_go_corrin"},
    {title="Look in at the end tent, where there's a light", desc="Queen Sable's up. It's gone two in the morning.", leadsTo="a31_sable", flag="a31_go_sable"},
    {title="Call the council and choose the world's course", desc="Commit the camp to a road. There is no undeciding once the host moves.", leadsTo="a31_council", flag="a31_left", major=true,
     lockFlag="a31_left",
     locksOut={"Provisioning The Host"},
     recap="You left the open camp behind and called the council to commit the world to a single course."},
  },
}

-- ---------------------------------------------------------------------
-- HUB EXCURSION: Provision
-- ---------------------------------------------------------------------
S.a31_provision = {
  id="a31_provision", act=31, seq=3, lane=4,
  title="The Quartermasters' Ring",
  branchName="Provisioning The Host",
  branchDesc="You move through the camp's trade-rings, readying yourself and the gathered host before the hardest choice of the whole expedition.",
  desc="Trade, mend, and cultivate among the gathered factions; then return to the hub.",
  logTitle="Goods for a War of Mercy or Knives",
  logText="The trade-rings of the Convergent Camp are a strange market: a desert envoy bartering star-charts against a river-town's smoked fish, a hunter trading beast-sign for a scholar's ink. They deal with the brittle courtesy of people who do not trust each other but have nowhere else to stand. Everyone is buying what they think the coming days will demand — and what they buy tells you what they expect you to choose."..NL..NL.."The kingdoms' factors press salves and wards on you, hoping for a campaign of containment. Kessen's hangers-on offer binding-cord and resonance-anchors, the tools of one who means to grasp. Riv's hunters quietly stock for a long pursuit. An old woman from a town you once spared sews a charm into your sleeve and will not be paid. 'Whatever you choose up at that fire,' she says, 'choose it knowing some of us followed you here on foot.'",
  location="convergent_war_camp",
  choices={
    {title="Cultivate at the council fire, then return", desc="Settle the gathered intent into Qi before deciding.", leadsTo="a31_hub", flag="a31_prov_cultivated",
     recap="You cultivated at the council fire and returned to the hub."},
    {title="Return to the Convergent Camp", desc="Back to the hub.", leadsTo="a31_hub", flag="a31_prov_return",
     recap="You finished provisioning and returned to the hub."},
  },
}

-- ---------------------------------------------------------------------
-- DIALOGUE: Wei Lan  (politics -> destroy)
-- ---------------------------------------------------------------------
S.a31_weilan_talk = {
  id="a31_weilan_talk", act=31, seq=3, lane=2,
  title="The Kingdoms' Fear",
  branchName="Wei Lan's Containment",
  branchDesc="Wei Lan lays out the political truth: the kingdoms will not survive machines they cannot understand, and fear has only ever had one cure.",
  desc="A conversation with Wei Lan about the kingdoms, Ironwood, and the case for destruction.",
  logTitle="What Frightened Powers Do",
  logText="Wei Lan has her maps out, weighted at the corners with the seals of four kingdoms, and she does not look up when you sit. 'Let me tell you how this ends if we are slow,' she says. 'The coast kingdom is already arming. The desert court has begun human sacrifice to its own loom, hoping to bribe the thing it cannot read. Frightened powers do not study a mystery. They surround it and they put it to the sword, and they do it badly, and the doing kills thousands.'"..NL..NL.."She taps the Ironwood banners on the map, three days from the sea. 'Ironwood understands this better than any of us. That is why they are winning. They are not asking what the constructs are for. They are simply going to unmake every one they can reach, and call it safety, and the kingdoms will thank them and follow them. If we mean to lead instead, we cannot offer the kingdoms a riddle. We must offer them the same thing Ironwood does — an end to the fear — only cleaner, and first.'"..NL..NL.."She finally looks up. 'I know what that sounds like, coming from me. I have spent this whole road learning that the Ironwood I hate grew out of Shuren's despair. I am telling you the despair was not entirely wrong.'",
  location="convergent_war_camp",
  npc="Wei Lan",
  choices={
    {title="\"Some of these works are mercies. Destroying them kills mercy too.\"", desc="Push back on the cost of the scorched road.", leadsTo="a31_weilan_cost", flag="a31_weilan_pushed", karma=6,
     recap="You pushed back on Wei Lan, naming the mercies that a campaign of destruction would erase."},
    {title="\"You're right that fear must be answered. Show me how, cleanly.\"", desc="Take the political case seriously.", leadsTo="a31_weilan_case", flag="a31_weilan_heard", karma=0,
     recap="You took Wei Lan's case for containment seriously and asked how it could be done cleanly."},
    {title="\"And if I told you I mean to keep them, not break them?\"", desc="Float the ambition and watch her react.", leadsTo="a31_weilan_case", flag="a31_weilan_floated_seize", karma=-4,
     recap="You floated keeping the constructs rather than breaking them, and let Wei Lan see the ambition in you."},
  },
}

S.a31_weilan_cost = {
  id="a31_weilan_cost", act=31, seq=4, lane=2,
  title="The Mercy in the Machine",
  branchName="What Breaking Would Cost",
  branchDesc="Wei Lan does not flinch from the cost. She names it herself — and argues that a ruler who cannot pay it should not pretend to rule.",
  desc="Wei Lan weighs the mercies against the threats, and stands by the knife.",
  logTitle="A Politician's Honest Arithmetic",
  logText="'You think I do not know,' Wei Lan says, and for once there is no maneuver in her voice. 'The memory-well in the forest has let three generations say goodbye to their dead. The soul-net, before it turned, was the gentlest afterlife a drowned sailor could hope for. If we lead a coalition to break the dangerous works, we will not be able to spare the kind ones. They are too tangled together, and a frightened coalition cannot be trusted to make fine distinctions with a blade.'"..NL..NL.."She rolls the map closed. 'So yes. We would burn mercies to be sure of the threats. We would tell a forest town that they may no longer speak to their dead, because we could not prove the well safe in time. That is the arithmetic. It is monstrous. It is also smaller than the number that dies if a fate-loom finishes counting down to something we did not bother to stop.' She holds your eye. 'I am not asking you to feel good about it. I am asking whether you can do a hard thing on purpose, or only soft things by accident.'",
  location="convergent_war_camp",
  npc="Wei Lan",
  choices={
    {title="\"I can do hard things. Lead the coalition to dismantle them.\"", desc="Pragmatism. Commit to the scorched-reality campaign.", leadsTo="a31_destroy", flag="a31_path_pragmatism_weilan", karma=-10, major=true,
     locksOut={"Shepherd Them Gently","Bind The Network","Read The Last Instructions"}, lockFlag="a31_chose_pragmatism",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_ambition and not G.flags.a31_chose_curiosity end,
     recap="Persuaded by Wei Lan, you committed to lead a coalition to dismantle the dangerous works by force."},
    {title="\"Or I spare every one I can, and let you call it weakness.\"", desc="Reject the knife for the gentle road.", leadsTo="a31_shepherd", flag="a31_reject_for_shepherd", karma=12, major=true,
     locksOut={"Destroy What You Cannot Control","Bind The Network"}, lockFlag="a31_chose_compassion",
     gate=function(G) return G.flags and not G.flags.a31_chose_pragmatism and not G.flags.a31_chose_ambition end,
     recap="You rejected Wei Lan's knife and chose to spare every construct you could, whatever she called it."},
    {title="Return to the camp to weigh it", desc="Take her arithmetic back undecided.", leadsTo="a31_hub", flag="a31_weilan_cost_return",
     recap="You carried Wei Lan's hard arithmetic back to camp, still undecided."},
  },
}

S.a31_weilan_case = {
  id="a31_weilan_case", act=31, seq=4, lane=2,
  title="A Cleaner Ending",
  branchName="The Coalition's Shape",
  branchDesc="Wei Lan sketches how a coalition under your banner could outpace Ironwood and break the dangerous works without becoming Ironwood.",
  desc="Wei Lan details the political machinery of a coalition of destruction.",
  logTitle="To Out-Ironwood Ironwood",
  logText="'Here is how it is done,' Wei Lan says, and now she is in her element, pieces moving across the map. 'You do not lead the kingdoms by frightening them more than Ironwood does. You lead them by being the only one who frightens them less. Ironwood will tear down the constructs and tear down the towns around them and call it necessary. We tear down only what is proven dangerous, we evacuate before we break, and we let every king see that our knife is narrower than Ironwood's.'"..NL..NL.."'It is still a campaign of unmaking. Do not mistake me. Things that have shaped this world since the Collapse will simply cease, by our hand, and the world will be smaller and safer and grayer for it. But the kingdoms will follow us instead of Ironwood, and a coalition that follows you is a coalition Ironwood cannot beat to the coast.' She lets the pieces fall still. 'The window is days. After that the host arrives and the choice is made for us, badly.'",
  location="convergent_war_camp",
  npc="Wei Lan",
  choices={
    {title="\"Then we lead it. A narrower knife than Ironwood's.\"", desc="Pragmatism. Commit to the coalition of destruction.", leadsTo="a31_destroy", flag="a31_path_pragmatism_case", karma=-8, major=true,
     locksOut={"Shepherd Them Gently","Bind The Network","Read The Last Instructions"}, lockFlag="a31_chose_pragmatism",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_ambition and not G.flags.a31_chose_curiosity end,
     recap="You committed to lead Wei Lan's coalition of destruction — a narrower knife than Ironwood's."},
    {title="\"Before we break anything, I want to know what they were told to do.\"", desc="Turn toward the last instructions instead.", leadsTo="a31_dawei_talk", flag="a31_case_to_curiosity", karma=4,
     recap="You refused to break anything blind and turned toward learning the constructs' last instructions first."},
    {title="Return to the camp to decide", desc="Carry her plan back undecided.", leadsTo="a31_hub", flag="a31_case_return",
     recap="You carried Wei Lan's coalition plan back to camp, still undecided."},
  },
}

-- ---------------------------------------------------------------------
-- DIALOGUE: Kessen  (ambition -> seize the network)
-- ---------------------------------------------------------------------
S.a31_kessen_talk = {
  id="a31_kessen_talk", act=31, seq=3, lane=1,
  title="A Network Nobody Owns",
  branchName="Kessen's Temptation",
  branchDesc="Kessen sees what the frightened kingdoms cannot: not threats, but a single unclaimed instrument of godhood lying open across the world.",
  desc="A conversation with Kessen about binding the constructs into one instrument.",
  logTitle="The Hybrid's Clear Eyes",
  logText="Kessen is at the camp's edge where the firelight gives out, looking south as if he can already see the coast. He does not turn when you join him. 'Everyone in that camp is afraid,' he says. 'You can smell it. Fear like wet ash. And not one of them has noticed what is actually happening.'"..NL..NL.."'These works are awake and acting on old orders, yes. But awake means reachable. For an age they ran sealed, untouchable, doing their one quiet task. Now every one of them is sitting up, listening, looking for the hand that turned the key.' He finally faces you, and his restless eyes are very bright. 'That hand was yours. They are already half-turned toward you. A soul-net, a fate-loom, a hundred memory-wells, every lesser engine the Architects ever hid — and they are all, right now, looking for an instruction. You could give them one. You could bind the whole waking network into a single instrument and hold it. Not break it like Wei Lan wants. Not coddle it. Hold it. Whoever holds that is not a sect master or a king.'"..NL..NL.."He says the next part softly, because it does not need volume. 'Whoever holds that is the twelfth Architect. The first new one since the Collapse. Tell me you have not thought it.'",
  location="convergent_war_camp",
  npc="Kessen",
  choices={
    {title="\"I have thought it. Tell me it could actually be done.\"", desc="Admit the hunger and ask for the method.", leadsTo="a31_kessen_method", flag="a31_kessen_admit", karma=-6,
     recap="You admitted the ambition aloud and asked Kessen whether the network could truly be bound."},
    {title="\"Godhood that turns every ally against me is a lonely throne.\"", desc="Name the cost Kessen is skating over.", leadsTo="a31_kessen_cost", flag="a31_kessen_warned", karma=4,
     recap="You named the isolation of Kessen's throne — the allies it would cost you."},
    {title="\"I won't hold them. I'll help them put themselves down gently.\"", desc="Refuse the grasp for the gentle road.", leadsTo="a31_shepherd", flag="a31_refuse_for_shepherd", karma=12, major=true,
     locksOut={"Bind The Network","Destroy What You Cannot Control"}, lockFlag="a31_chose_compassion",
     gate=function(G) return G.flags and not G.flags.a31_chose_pragmatism and not G.flags.a31_chose_ambition end,
     recap="You refused Kessen's throne outright and chose to help the constructs put themselves down gently."},
  },
}

S.a31_kessen_method = {
  id="a31_kessen_method", act=31, seq=4, lane=1,
  title="The Binding Hand",
  branchName="How to Hold a World",
  branchDesc="Kessen describes the means — and does not hide that the binding turns wary allies into enemies the moment they understand what you are reaching for.",
  desc="Kessen lays out how to bind the network, and what it will cost in trust.",
  logTitle="What the Grasp Demands",
  logText="'It is not even hard, that is the terrible part,' Kessen says, crouching to draw in the ash. 'Each construct is reaching for an instruction. You do not fight them. You answer them. You give every waking work the same command in the Architects' own grammar — bind to this hand — and you anchor it through yourself, the one the Archives already judged and could not break. They will come to you because you are already the shape they recognize.'"..NL..NL.."He marks a single point and rings it. 'The cost is not the doing. The cost is that the instant you reach for all of them, everyone watching understands exactly what you are becoming, and not one of them will follow a person reaching for godhood. Wei Lan will turn. The kingdoms will turn. Riv will look at you like you are weather that turned bad. Bai Feng — ' he pauses. 'Bai Feng will feel the grasp in you before you finish making it. You will hold the whole network and you will hold it alone. That is the price. I am not pretending otherwise. I am telling you it might be worth it.'"..NL..NL.."'I am a hybrid thing that has never belonged anywhere. I would rather follow a god I helped make than die safe and small under Ironwood's narrow knife. So I will help you reach. But you reach knowing the camp empties behind you.'",
  location="convergent_war_camp",
  npc="Kessen",
  choices={
    {title="\"Then I reach. Bind the network through me, and let them turn.\"", desc="Ambition. Grasp for godhood; lose your allies.", leadsTo="a31_seize", flag="a31_path_ambition_kessen", karma=-16, major=true,
     locksOut={"Shepherd Them Gently","Destroy What You Cannot Control","Read The Last Instructions"}, lockFlag="a31_chose_ambition",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_pragmatism and not G.flags.a31_chose_curiosity end,
     recap="You chose to bind the whole waking network through yourself, reaching for godhood and letting your allies turn."},
    {title="\"Not yet. I won't move blind. First — what were they told to do?\"", desc="Turn toward the last instructions before grasping.", leadsTo="a31_dawei_talk", flag="a31_method_to_curiosity", karma=2,
     recap="You held back from the grasp until you knew the constructs' last instructions, and turned to Dawei."},
    {title="Return to the camp to weigh the throne", desc="Carry the temptation back undecided.", leadsTo="a31_hub", flag="a31_method_return",
     recap="You carried Kessen's offered throne back to camp, still undecided."},
  },
}

S.a31_kessen_cost = {
  id="a31_kessen_cost", act=31, seq=4, lane=0,
  title="The Lonely Throne",
  branchName="The Price of the Grasp",
  branchDesc="You make Kessen reckon with the loneliness of what he is offering — and he reckons with it honestly, which is worse.",
  desc="Kessen concedes the isolation, and argues it is still worth the world.",
  logTitle="He Does Not Look Away",
  logText="'A lonely throne, yes,' Kessen agrees, and that he agrees so readily unsettles you more than argument would. 'I am not selling you a happy ending. I am a restless thing from nowhere; I know exactly what it is to belong to no one. I am telling you that the people in that camp will follow you right up until the moment you become large enough to actually fix this, and then they will flee you, because mortals love a savior and fear a god, and the line between is exactly the line you would be crossing.'"..NL..NL.."He shrugs, restless even in stillness. 'But look at the alternative they offer. Wei Lan breaks everything and the world goes gray. Your gentle friends soothe the machines and Ironwood eats the ones you can't reach in time. Both of those are also lonely, in the end — just lonely and small. At least the throne is lonely and vast.' He studies you. 'You wanted me to flinch at the cost. I won't. The cost is real and I would pay it. The only question that matters is whether you would.'",
  location="convergent_war_camp",
  npc="Kessen",
  choices={
    {title="\"I would. Show me how to bind them.\"", desc="Accept the loneliness; go to the method.", leadsTo="a31_kessen_method", flag="a31_accept_lonely", karma=-8,
     recap="You told Kessen you would pay the loneliness, and asked him to show you the binding."},
    {title="\"No. A throne that empties the camp behind me isn't worth the camp.\"", desc="Refuse the throne, name the people as the point.", leadsTo="a31_hub", flag="a31_refuse_throne", karma=8,
     recap="You refused Kessen's throne, naming the people of the camp as worth more than godhood."},
  },
}

-- ---------------------------------------------------------------------
-- DIALOGUE: Riv  (pragmatism / weather -> shepherd vs destroy)
-- ---------------------------------------------------------------------
S.a31_riv_talk = {
  id="a31_riv_talk", act=31, seq=3, lane=4,
  title="Reading the Storm-Front",
  branchName="Riv's Plain Weather",
  branchDesc="Riv has no politics and no temptation. She reads the waking world the way she reads a coming storm, and tells you the two honest things a hunter knows.",
  desc="A conversation with Riv, who cuts the crisis down to what can actually be done.",
  logTitle="What a Tracker Sees",
  logText="Riv is squatting by the horse-lines mending a girth-strap, and she keeps mending it while you talk, which is her way of taking a thing seriously. 'Been listening to all of them argue,' she says. 'Wei Lan wants to burn it. The hybrid wants to own it. Heard the scholars want to read it. Lot of fancy words for weather.'"..NL..NL.."'Here's what I see, plain. These machines are spooked animals now — old, and acting on something bred so deep into them they don't question it. You got spooked animals, you got two honest choices. You put them down, quick and clean, before they hurt anybody. Or you get close enough to gentle them, slow, one at a time, knowing some'll bolt and hurt folks while you're busy with the others. That's it. That's the whole thing.'"..NL..NL.."She pulls the strap tight and finally looks up. 'The owning-it idea — Kessen's — that's not a third choice. That's a man deciding he'd rather be the storm than weather it. I've seen what happens to folks who decide that. So. Quick and clean, or slow and gentle. Which kind of person are you, when the thing in front of you is scared and dangerous and didn't ask to be either?'",
  location="convergent_war_camp",
  npc="Riv",
  choices={
    {title="\"Slow and gentle. We get close and put them down kindly, one by one.\"", desc="Compassion. Take the shepherd's patient road.", leadsTo="a31_shepherd", flag="a31_path_compassion_riv", karma=12, major=true,
     locksOut={"Destroy What You Cannot Control","Bind The Network"}, lockFlag="a31_chose_compassion",
     gate=function(G) return G.flags and not G.flags.a31_chose_pragmatism and not G.flags.a31_chose_ambition end,
     recap="You took Riv's gentle road: get close and retire each construct kindly, one by one."},
    {title="\"Quick and clean. Some animals you don't get to save.\"", desc="Pragmatism. Take the hunter's hard road.", leadsTo="a31_destroy", flag="a31_path_pragmatism_riv", karma=-8, major=true,
     locksOut={"Shepherd Them Gently","Bind The Network","Read The Last Instructions"}, lockFlag="a31_chose_pragmatism",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_ambition and not G.flags.a31_chose_curiosity end,
     recap="You took Riv's hard road: put the dangerous works down quick and clean."},
    {title="\"Before I choose how to handle them — I need to know what they want.\"", desc="Send yourself to Dawei and the last instructions.", leadsTo="a31_dawei_talk", flag="a31_riv_to_curiosity", karma=3,
     recap="You told Riv you needed to know what the constructs wanted before handling them, and went to Dawei."},
  },
}

-- ---------------------------------------------------------------------
-- DIALOGUE: Dawei  (curiosity -> read the last instructions)
-- ---------------------------------------------------------------------
S.a31_dawei_talk = {
  id="a31_dawei_talk", act=31, seq=3, lane=5,
  title="What He Carried Back",
  branchName="Dawei's Returned Secret",
  branchDesc="Dawei came back up through the door he once chased Shuren into. On the far side he learned where the last instructions are written — and that Ironwood is racing him to them.",
  desc="A conversation with Dawei about the constructs' final orders, and the race to read them.",
  logTitle="The Thing He Did Not Tell the Council",
  logText="Dawei has kept apart from the council fire, and when you find him he is sitting with his back to a wagon-wheel, turning something over in his hands — a shard of dark resonant stone, the same black stone as the Echo Sanctum where you last heard his master's voice. 'I went through,' he says quietly. 'After Shuren. I told you all I would. I did not tell you what I found.'"..NL..NL.."'I did not find him. I found where he had been — and what he had been doing. Shuren spent his last free years learning to read the Architects' deepest grammar, the layer beneath the Threads. The layer where they wrote the instructions.' He turns the shard so it catches the firelight. 'Every lesser construct carries a last command, sealed so deep that for an age no one could even see it was there. Shuren learned to read it. He left me the key to reading it too. That is what I carried back.'"..NL..NL.."His jaw tightens. 'Here is the part that frightens me. Ironwood has a fragment of the same key. They took it from a work Shuren cracked and abandoned. They are not only marching to break the constructs — some hand of their host is racing to read the last instruction first, because whoever reads it learns what these machines were truly built to do. Mercy, or control, or some test we haven't guessed. If Ironwood reads it before we do, they will know the Architects' true intent before anyone, and they will shape the whole world's answer around it. We could reach it first. But it is a race, and the reading is not safe.'",
  location="convergent_war_camp",
  npc="Dawei",
  choices={
    {title="\"What does the reading cost? Tell me plainly.\"", desc="Ask the true price before committing to the race.", leadsTo="a31_dawei_price", flag="a31_dawei_asked_price", karma=4,
     recap="You asked Dawei the true cost of reading the Architects' last instructions."},
    {title="\"If Ironwood gets there first, what exactly do they win?\"", desc="Weigh the stakes of losing the race.", leadsTo="a31_dawei_stakes", flag="a31_dawei_asked_stakes", karma=3,
     recap="You asked Dawei what Ironwood would win if they read the last instruction first."},
    {title="\"Then we race them. I have to know what they were made for.\"", desc="Curiosity. Commit at once to reading the last instructions.", leadsTo="a31_read", flag="a31_path_curiosity_fast", karma=6, major=true,
     locksOut={"Shepherd Them Gently","Bind The Network","Destroy What You Cannot Control"}, lockFlag="a31_chose_curiosity",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_ambition and not G.flags.a31_chose_pragmatism end,
     recap="You committed at once to racing Ironwood to read the Architects' last instructions."},
  },
}

S.a31_dawei_price = {
  id="a31_dawei_price", act=31, seq=4, lane=5,
  title="The Cost of Reading",
  branchName="What the Key Demands",
  branchDesc="Dawei names what it took from Shuren to read the deep grammar — and what it may take from whoever reads it now, with the constructs awake and listening.",
  desc="Dawei explains the danger of reading the last instructions in a waking world.",
  logTitle="To Read a Thing That Reads You Back",
  logText="'When the works were sealed, reading the instruction was only difficult,' Dawei says. 'You sat with a dead machine and you decoded it, slowly, the way Shuren did, and it cost you years and your sleep but not your self. That is over. The constructs are awake now. Awake, they read back.'"..NL..NL.."He sets the shard down between you. 'To read a waking instruction you must open your own grammar to it — let it see the layer of you beneath the Threads, the way it lets you see the layer beneath it. It is mutual or it is nothing. And these are not gentle machines anymore. A soul-net that has started gathering the living. A loom counting down. You open yourself to read what it was told to do, and for that moment it can read, and reach for, what you are.'"..NL..NL.."'Shuren survived it because he read sealed works. We would be reading awake ones, in a race, with Ironwood's hand on our heels and no time to be careful. It might tell us everything. It might also take something out of us on the way. I will not pretend I can promise which. But I think the truth is worth the risk, or I would not have carried the key back up through that door.'",
  location="convergent_war_camp",
  npc="Dawei",
  choices={
    {title="\"Worth it. We race them and we read it, whatever it reads in us.\"", desc="Curiosity. Commit to the dangerous reading.", leadsTo="a31_read", flag="a31_path_curiosity_price", karma=5, major=true,
     locksOut={"Shepherd Them Gently","Bind The Network","Destroy What You Cannot Control"}, lockFlag="a31_chose_curiosity",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_ambition and not G.flags.a31_chose_pragmatism end,
     recap="You accepted the danger and committed to reading the awake instructions, whatever they read in you."},
    {title="Ask Dawei once more whether Shuren truly survived it whole", desc="Re-question him before you decide (closes once asked).", leadsTo="a31_dawei_talk", flag="a31_reasked_dawei",
     gate=function(G) return G.flags and not G.flags.a31_reasked_dawei end,
     recap="You returned to ask Dawei once more whether his master had truly come through the reading whole."},
    {title="Return to the camp to weigh the risk", desc="Carry the danger back undecided.", leadsTo="a31_hub", flag="a31_price_return",
     recap="You carried the danger of the reading back to camp, still undecided."},
  },
}

S.a31_dawei_stakes = {
  id="a31_dawei_stakes", act=31, seq=4, lane=5,
  title="If Ironwood Reads First",
  branchName="The Stakes of the Race",
  branchDesc="Dawei lays out what is lost if Ironwood learns the Architects' true intent before you do — not a battle, but the authorship of the world's answer.",
  desc="Dawei explains why losing the race to read matters more than any single construct.",
  logTitle="Whoever Reads First Writes the Ending",
  logText="'Think past the machines for a moment,' Dawei says. 'This whole arc has been one question wearing many masks: what did the Architects actually intend? Mercy for a broken world? Control of a thing they did not trust? A test, to see what we would become? Every Archive circled it. None of them answered it. The last instructions answer it. They are the Architects' final word on their own purpose, written into the machines that carry it out.'"..NL..NL.."'Whoever reads that word first does not just learn a secret. They get to be the one who tells the world what it means. If Ironwood reads it first, then whatever it says, they will frame it. If it is mercy, they will call it weakness and break the works anyway. If it is control, they will seize that control as their right. If it is a test, they will declare themselves the ones who passed.' He meets your eyes. 'I do not fully trust myself with that power either. But I trust Ironwood with it less than I trust anyone alive. That is why I came back. Not to win a fight. To make sure the right hand turns the last page.'",
  location="convergent_war_camp",
  npc="Dawei",
  choices={
    {title="\"Then the right hand will be ours. We race them to the page.\"", desc="Curiosity. Commit to winning the race to read.", leadsTo="a31_read", flag="a31_path_curiosity_stakes", karma=6, major=true,
     locksOut={"Shepherd Them Gently","Bind The Network","Destroy What You Cannot Control"}, lockFlag="a31_chose_curiosity",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_ambition and not G.flags.a31_chose_pragmatism end,
     recap="You resolved that the right hand would turn the last page, and committed to outracing Ironwood to read it."},
    {title="\"Or no one reads it. Some endings shouldn't be authored at all.\"", desc="Turn from the page toward gently retiring the works instead.", leadsTo="a31_shepherd", flag="a31_stakes_to_shepherd", karma=10, major=true,
     locksOut={"Destroy What You Cannot Control","Bind The Network"}, lockFlag="a31_chose_compassion",
     gate=function(G) return G.flags and not G.flags.a31_chose_pragmatism and not G.flags.a31_chose_ambition end,
     recap="You decided some endings should not be authored at all, and turned toward gently retiring the works instead."},
    {title="Return to the camp to decide", desc="Carry the stakes back undecided.", leadsTo="a31_hub", flag="a31_stakes_return",
     recap="You carried the stakes of the race back to camp, still undecided."},
  },
}

-- ---------------------------------------------------------------------
-- COUNCIL — the four-way commit that fans into the branches
-- ---------------------------------------------------------------------
S.a31_council = {
  id="a31_council", act=31, seq=5, lane=3,
  title="The Council of the Waking World",
  branchName="Four Roads for a Waking World",
  branchDesc="The whole camp gathers at the central fire. Four roads lie open, and they do not lead to the same world — or leave the same people standing beside you.",
  desc="Choose the world's course: shepherd the works gently, bind them, destroy them, or read their last instructions.",
  logTitle="The Last Council Before the Choice",
  logText="They gather at the central fire as the light fails: Wei Lan with her four kingdoms' seals, Kessen restless at the edge of the ring, Riv with her arms crossed, Dawei with the dark shard closed in his fist. Behind them, the whole gathered weight of the expedition — every town and court and companion the road ever gave you — waiting to see which way you will turn the world."..NL..NL.."'It comes to four,' Wei Lan says, because someone must say it. 'We move to soothe and safely retire every construct we can reach, a vast and gentle labor that will let Ironwood seize the ones we are too slow to save. We bind the whole waking network into a single instrument under one hand — and become something the rest of us will not follow. We lead a coalition and break the dangerous works outright, scorching the mercies along with the threats. Or we race Ironwood to read the last instruction the Architects left, and learn at last what all of this was for.'"..NL..NL.."She does not soften it. 'These roads do not meet again. Choose the gentle one and you cannot also be sure. Choose the knife and the mercies burn. Reach for the network and you reach alone. Race for the truth and you may not come back from the reading the same person. It is your hand on the lock. It has been your hand the whole way. Choose, and we will move before the host reaches the sea.'",
  location="convergent_war_camp",
  choices={
    {title="\"We shepherd them. Gently, every one we can, whatever it costs us.\"", desc="Compassion. Soothe and retire the constructs; let enemies seize the rest.", leadsTo="a31_shepherd", flag="a31_council_compassion", karma=14, major=true,
     locksOut={"Bind The Network","Destroy What You Cannot Control","Read The Last Instructions"}, lockFlag="a31_chose_compassion",
     gate=function(G) return G.flags and not G.flags.a31_chose_ambition and not G.flags.a31_chose_pragmatism and not G.flags.a31_chose_curiosity end,
     recap="At the council you chose to shepherd the constructs gently, sparing the entangled even as enemies seized the rest."},
    {title="\"We bind them. One network, one hand. Mine.\"", desc="Ambition. Grasp for godhood; the camp empties behind you.", leadsTo="a31_seize", flag="a31_council_ambition", karma=-16, major=true,
     locksOut={"Shepherd Them Gently","Destroy What You Cannot Control","Read The Last Instructions"}, lockFlag="a31_chose_ambition",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_pragmatism and not G.flags.a31_chose_curiosity end,
     recap="At the council you chose to bind the waking network into a single instrument under your hand alone."},
    {title="\"We break them. A narrower knife than Ironwood's, but a knife.\"", desc="Pragmatism. Dismantle the dangerous works; the mercies burn too.", leadsTo="a31_destroy", flag="a31_council_pragmatism", karma=-10, major=true,
     locksOut={"Shepherd Them Gently","Bind The Network","Read The Last Instructions"}, lockFlag="a31_chose_pragmatism",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_ambition and not G.flags.a31_chose_curiosity end,
     recap="At the council you chose to lead a coalition to dismantle the dangerous works, mercies and all."},
    {title="\"We read them. Beat Ironwood to the last page, whatever it does to us.\"", desc="Curiosity. Race to learn the Architects' true intent.", leadsTo="a31_read", flag="a31_council_curiosity", karma=6, major=true,
     locksOut={"Shepherd Them Gently","Bind The Network","Destroy What You Cannot Control"}, lockFlag="a31_chose_curiosity",
     gate=function(G) return G.flags and not G.flags.a31_chose_compassion and not G.flags.a31_chose_ambition and not G.flags.a31_chose_pragmatism end,
     recap="At the council you chose to race Ironwood to read the Architects' last instructions and learn the true intent."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH A — COMPASSION: shepherd the constructs gently
-- ---------------------------------------------------------------------
S.a31_shepherd = {
  id="a31_shepherd", act=31, seq=7, lane=0,
  title="The Gentle Retirement",
  branchName="Shepherd Them Gently",
  branchDesc="You commit the whole camp to the slowest, kindest labor: reaching each waking construct in turn and easing it safely to sleep, freeing the people tangled in it — while across the world, Ironwood takes the ones your hands cannot reach in time.",
  desc="Compassion's path: soothe and retire the works one by one; lose the ones you cannot reach.",
  logTitle="To Save the Entangled, You Must Be Slow",
  logText="You give the order, and the camp turns from a war-host into something stranger: a great patient column of healers, sensitives, and the gentlest hands you have, fanning out toward the waking works to soothe them down rather than break them. Bai Feng goes at the head of it, because she can feel the people caught inside each machine — the drowned in the soul-net, the grieving lost in the memory-well — and she will not let a single one be counted as acceptable loss."..NL..NL.."It is the hardest thing the expedition has ever done, because it is the slowest. To retire a soul-net safely you must first walk every trapped spirit out of it, one by one, before you let the weave go slack. To still a fate-loom without tearing the luck of three dynasties you must unpick it thread by thread. While you spend three days saving one forest town's memory-well intact, riders bring word that Ironwood reached two other works and simply tore them apart, killing whatever was inside, and moved on. You are buying lives with the only currency that buys them, which is time, and there is not enough time, and you knew that when you chose this, and you chose it anyway."..NL..NL.."Riv rides back from the coast grim and quiet. 'Got the ones we got out clean,' she says. 'Lost the ones we didn't reach. That's the trade. You wanted it gentle. Gentle is slow. Slow means Ironwood eats the leftovers.' She looks at you a long moment. 'For what it's worth — the towns we did reach are still standing, with their dead laid properly to rest. I've followed worse trades.'",
  location="world_spanning_constructs",
  choices={
    {title="Drive the column harder — try to save even the far works", desc="Spend yourselves to the bone reaching for the ones Ironwood is closing on.", leadsTo="a31_exit", flag="a31_shepherd_overreach", karma=10,
     recap="You drove the gentle column to its limit, spending everyone to reach even the far works before Ironwood."},
    {title="Hold the pace; save whom you can, mourn whom you cannot", desc="Accept the trade honestly and keep every rescue clean.", leadsTo="a31_exit", flag="a31_shepherd_steady", karma=12,
     recap="You held the gentle pace, saved whom you could, and let yourself mourn the ones lost to Ironwood."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH B — AMBITION: bind the network
-- ---------------------------------------------------------------------
S.a31_seize = {
  id="a31_seize", act=31, seq=7, lane=1,
  title="The Twelfth Architect",
  branchName="Bind The Network",
  branchDesc="You answer every waking construct in the Architects' own grammar — bind to this hand — and one by one the lesser works of the world turn toward you and obey. You become what no one has been since the Collapse. And the camp behind you empties.",
  desc="Ambition's path: bind the network into a single instrument; lose your allies.",
  logTitle="The World Answers to One Hand",
  logText="You stand at the center of the camp and you reach. Not with force — Kessen was right, force is for people who cannot speak the language. You give every waking work in range the same command in the deep grammar beneath the Threads, anchored through the one self the Archives judged and could not break, and you feel them turn toward you across the curve of the world. The soul-net on the coast. The fate-loom in the desert. A hundred memory-wells in a hundred forest towns. They were reaching for an instruction. You are the instruction now."..NL..NL.."It is the most enormous thing you have ever felt, and it is exactly as lonely as you were promised. Behind you, you hear the camp empty — not in panic, but in dreadful understanding. Wei Lan does not curse you; she simply withdraws her seals, her face closed, and rides for her kingdoms to warn them of what you have become. The hunters fade into the wild. And Bai Feng — Bai Feng feels the grasp complete in you from across the camp and turns to look at you with a grief so total it is almost the Archives' own, because she felt godhood close over a person she had loved, and she does not run, but she does not come closer either."..NL..NL.."Only Kessen stays, restless and bright at your shoulder, the one creature who would rather follow a made god than die small. 'There,' he breathes. 'The twelfth. The first new Architect since the Collapse, and you hold every quiet engine of the world in one hand.' You do. You are vast, and you are answered, and you are nearly alone, and the world that fits in your grip no longer fits anyone beside you.",
  location="world_spanning_constructs",
  npc="Kessen",
  choices={
    {title="Hold the whole network and bear the loneliness as the price of power", desc="Take the throne entire; let the camp's emptiness be the cost you pay.", leadsTo="a31_exit", flag="a31_seize_entire", karma=-14,
     recap="You held the entire network and accepted the emptied camp as the price of godhood."},
    {title="Hold the network, but leave the mercy-works free of your hand", desc="Keep the threats and the engines, but refuse to own the soul-nets and memory-wells.", leadsTo="a31_exit", flag="a31_seize_spare_mercies", karma=-4,
     recap="You bound the network but spared the mercy-works, refusing to own the soul-nets and memory-wells."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH C — PRAGMATISM: destroy what you cannot control
-- ---------------------------------------------------------------------
S.a31_destroy = {
  id="a31_destroy", act=31, seq=7, lane=4,
  title="The Narrower Knife",
  branchName="Destroy What You Cannot Control",
  branchDesc="You lead a coalition of frightened kingdoms to do the hard thing on purpose: dismantle the dangerous works before they finish their last instructions — and you cannot save the mercies tangled among them.",
  desc="Pragmatism's path: a scorched-reality campaign that erases mercy-works with the threats.",
  logTitle="A Hard Thing, Done on Purpose",
  logText="You take Wei Lan's hand and the coalition forms behind you almost gratefully — frightened kings who wanted permission to stop being afraid. You give it to them. The campaign is brutal and efficient and faster than Ironwood, because you evacuate before you break and the kingdoms trust you for it: get the living clear, then unmake the work, and move to the next before its last instruction can complete."..NL..NL.."The fate-loom counting down in the desert is torn from its loom-stone before it can finish whatever it was counting toward, and the relief in the desert court is real, and so is the silence where three dynasties' luck used to hum. But the works do not sort themselves neatly into threats and mercies, and a coalition cannot make fine cuts at speed. The soul-net comes apart, and the drowned it was wrongly gathering are freed — and the drowned it had been gently keeping for an age are freed too, all at once, into a final dispersal that the fisher-priests will mourn for a generation. The forest memory-well, which only ever let the grieving say goodbye, is broken because you could not prove it safe in the days you had, and a forest town will never speak to its dead again."..NL..NL.."Wei Lan stands beside you in the ash of it and does not pretend it is clean. 'We did what fear does,' she says, 'but we did it smaller and straighter than Ironwood would have, and the world will live. Gray, and safe, and smaller. That is the bargain. You did a hard thing on purpose. Remember that you chose it with your eyes open, because a great many people will sleep tonight who would not have, and a great many will grieve a comfort we took. Both are true. Carry both.'",
  location="world_spanning_constructs",
  npc="Wei Lan",
  choices={
    {title="Finish the campaign whole — break every dangerous work, spare nothing uncertain", desc="See the scorched road through to the end; safety over mercy, completely.", leadsTo="a31_exit", flag="a31_destroy_total", karma=-12,
     recap="You finished the scorched campaign whole, breaking every uncertain work for the sake of safety."},
    {title="Spare the proven-harmless works at the campaign's edge, even at the cost of certainty", desc="Draw the knife back from the gentlest machines, accepting some risk to save some mercy.", leadsTo="a31_exit", flag="a31_destroy_spare_some", karma=4,
     recap="You drew the knife back from the proven-harmless works, accepting some risk to spare some mercy."},
  },
}

-- ---------------------------------------------------------------------
-- BRANCH D — CURIOSITY: read the last instructions
-- ---------------------------------------------------------------------
S.a31_read = {
  id="a31_read", act=31, seq=7, lane=5,
  title="The Last Page",
  branchName="Read The Last Instructions",
  branchDesc="You and Dawei race Ironwood to a waking construct and open your own grammar to it, reading the final command the Architects sealed in the deep layer — and letting it read you in turn.",
  desc="Curiosity's path: learn the Architects' true intent before Ironwood; the reading reads you back.",
  logTitle="What the Architects Truly Told Their Machines",
  logText="You ride hard with Dawei for the nearest waking work — the great soul-net on the coast, because it is the largest and carries the deepest instruction — and you beat Ironwood's hand to it by half a day, the enemy's banners already a smudge on the northern road as you reach the shore. There is no time to be careful. Dawei presses the dark shard into your joined hands, and together you open your own grammar to the machine, the layer of yourselves beneath the Threads laid bare so that you can read the layer beneath it."..NL..NL.."And you read it. Sealed under an age of quiet labor, beneath the Threads, beneath even the Archives' judgment, the Architects left their machines one last instruction, and it is none of the three things you guessed and somehow all of them. It says, as near as the deep grammar can be put into words: hold gently until they are ready, and when they are ready, let go. Not control. Not a test. Not even mercy as you understood it. The lesser constructs were never meant to rule the world or to judge it. They were meant to carry it — to hold the broken, the drowned, the grieving, the luckless — gently, for exactly as long as the world could not yet hold itself, and then to release everything and quietly end. They woke because the Archives told them the world had finally grown able. They are not malfunctioning. They are trying to say goodbye, and doing it clumsily, because no one taught them how to be let go of."..NL..NL.."It is the truth, whole, and you reach it before Ironwood — but the reading was mutual, and you feel the soul-net read you in the same instant, feel something of yourself drawn into its vast patient weave and held there, the way it has held the drowned for an age. Dawei is shaking beside you. 'Shuren knew,' he whispers. 'This is why he stopped arguing and walked through the door. He read it, and he could not unknow it.' You have the Architects' true intent in your hands, first, before the enemy. You also do not come away from the page entirely whole.",
  location="world_spanning_constructs",
  npc="Dawei",
  choices={
    {title="Carry the truth out and refuse to let Ironwood frame it", desc="Take the whole instruction to the world yourself, and pay what the reading cost.", leadsTo="a31_exit", flag="a31_read_carry_truth", karma=8,
     recap="You carried the Architects' true intent out yourself, denying Ironwood the authorship, and paid the reading's price."},
    {title="Let the soul-net keep the piece of you it took, in exchange for one last mercy", desc="Bargain part of yourself to the waking machine to ease its goodbye.", leadsTo="a31_exit", flag="a31_read_bargain_self", karma=10,
     recap="You let the soul-net keep the piece of you it took, trading part of yourself to ease its long goodbye."},
  },
}

-- ---------------------------------------------------------------------
-- SPINE EXIT
-- ---------------------------------------------------------------------
S.a31_exit = {
  id="a31_exit", act=31, seq=9, lane=3,
  title="The Field After the Choosing",
  branchName="What the World Becomes",
  branchDesc="However you turned it, the waking of the lesser constructs is decided — the world is changed by your hand, and only the final philosophical reckoning remains.",
  desc="The act closes; the consequences of the whole expedition come due, and the last choice waits.",
  logTitle="All of It Comes Due",
  logText="The dust settles over a world your hand has reshaped. Whichever road you chose, the lesser constructs of the Architects will never again be the quiet, unnoticed machinery they were — they have been soothed to sleep, or bound to your grip, or broken on the kingdoms' knives, or read to their last sealed word. The whole long expedition, every Archive and every town and every companion you gathered or alienated, has come due in these few violent days, and the account is closed."..NL..NL.."The camp is quieter now, smaller in some way that has nothing to do with numbers. Those who stayed gather loosely around a fire that has burned down to coals. Riv mends his gear. Wei Lan writes her letters. Kessen watches the south. Dawei holds his shard. Bai Feng sits near you, and whatever the choice did to the distance between you, she is still here. And somewhere just beyond the firelight, Xian waits — your guide, who you now know is a thread of the very mind that built all of this, closer than ever and stranger than ever, watching to see what you understood."..NL..NL.."Because the works are decided, but the question beneath them is not. What the Architects intended, what the world is for, what mercy and control and freedom were ever supposed to mean — all of it is still unspoken, gathered now to a single point ahead of you. You have spent the whole arc choosing how to act. The last thing left is to choose what it all meant. The road runs on, into the final reckoning.",
  location="convergent_war_camp",
  nextStep="a32_entry",
  choices={
    {title="Walk on toward the final reckoning", desc="Carry everything you have done into the last choice of the arc.", leadsTo="a32_entry", flag="a31_onward", major=true,
     recap="You walked on from the field of the choosing toward the final philosophical reckoning of the arc."},
    {title="Rest at the fire first, and consolidate what you have become", desc="Return to ongoing cultivation before the last road.", leadsTo="ongoing_cultivation", flag="a31_rest_first",
     recap="You paused at the council fire to consolidate what you had become before the final reckoning."},
  },
}

M.STEPS = S
return M
