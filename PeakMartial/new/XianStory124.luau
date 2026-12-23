-- XianStory124: Act 24 — Kessen's Hunger (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

S.a24_entry = {
  id="a24_entry", act=24, seq=0, lane=3,
  title="The Desert's Edge",
  branchName="Where Broken Paths Gather",
  branchDesc="You reach the Wayhouse of Splintered Paths, a caravanserai at the rim of the dune sea, and feel Kessen change beside you.",
  desc="Arrive at the Wayhouse; Kessen grows restless near the desert.",
  logTitle="The Wayhouse of Splintered Paths",
  logText="The road south finally surrenders to sand. The Wayhouse of Splintered Paths rises out of the haze like a thing built by people who no longer believed in arriving anywhere: a low sprawl of mud-brick and leaning towers, its courtyards full of cultivators whose meridians run two ways at once. Beast-eyed men who flinch from their own claws. Women who exhale demon-smoke and weep at the smell of it. Here the path-broken come to trade what little wholeness they have left, and to despair in good company."..NL..NL.."Kessen has been quiet for three days. Now, as the gates take you in, something in him leans toward the dunes the way iron leans toward a lodestone. 'Do you feel that,' he says, not really a question. His pupils have gone the wrong shape — slit, then round, then slit again, as if two animals were arguing behind his eyes. 'Something out there knows my name. Not the name I was given. The other one. The one underneath.' He laughs, and it is not a steady sound. 'I think it has been waiting for me a very long time.'",
  location="wayhouse_splintered_paths",
  nextStep="a24_riv_warning",
}

S.a24_riv_warning = {
  id="a24_riv_warning", act=24, seq=1, lane=4,
  title="Riv's Read",
  branchName="The Tracker's Warning",
  branchDesc="Riv has been watching Kessen the way she watches a wounded predator — and she does not like what the tracks tell her.",
  desc="Dialogue: Riv warns that Kessen is being hunted, or hunting.",
  logTitle="What Riv Saw in the Sand",
  logText="Riv catches your sleeve before you can follow Kessen inside. She has the flat, unhappy look she wears when the wild is telling her something the words have not caught up to yet."..NL..NL.."'I've been reading his trail since the river towns,' she says. 'He doesn't sleep. He walks off in the dark and stands facing south till dawn. Three nights back I followed.' She unrolls a strip of hide where she has scratched a map in charcoal. 'There's a shrine out in the dune sea. Old. Older than the sects, older than the kingdoms. The relics in it are singing to him, and he has started singing back.' She looks at you, and for once Riv — who is afraid of nothing that bleeds — looks uneasy. 'A beast caught between two natures will chew its own leg off to get free of the trap. He is the same. He is looking for something to make him one thing instead of two. And out here, somebody is offering.'",
  location="wayhouse_splintered_paths",
  npc="Riv",
  choices={
    {title="\"Who is offering?\"", desc="Press her for the threat.", leadsTo="a24_riv_ironwood", flag="a24_asked_offer", karma=2,
     recap="You asked Riv who was baiting Kessen, and learned the Ironwood sect had reached the desert before you."},
    {title="\"He's a grown cultivator. Let him choose.\"", desc="Defer to Kessen's autonomy.", leadsTo="a24_riv_autonomy", flag="a24_defer_kessen", karma=3,
     recap="You told Riv that Kessen's path was his own to walk, and she warned you that choice and hunger are not the same thing."},
    {title="\"Then we watch him. Quietly.\"", desc="Resolve to keep an eye on Kessen, and move into the Wayhouse.", leadsTo="a24_hub", flag="a24_resolve_watch", karma=-2,
     recap="You and Riv agreed to watch Kessen without his knowing — the first thread of a control you had not yet named."},
  },
}

S.a24_riv_ironwood = {
  id="a24_riv_ironwood", act=24, seq=2, lane=4,
  title="The Ironwood Scent",
  branchName="A Familiar Rot",
  branchDesc="The Ironwood sect has men inside the Wayhouse, and they have been buying Kessen's despair by the cup.",
  desc="Riv confirms Ironwood agents are working Kessen.",
  logTitle="Ironwood at the Desert's Edge",
  logText="'Ironwood,' Riv says, and spits the word into the sand. 'Two of them, dressed as relic-traders. They have sat with Kessen every night he has been here, pouring his tea, telling him the shrine can finish what the Architects started in him. That the constructs answer to hybrids because hybrids are the key the Architects cut. They want him whole.' She grinds the charcoal flat under her thumb. 'Not for his sake. A hybrid made whole on Architect-stuff would be a weapon you could point at an Archive. They want to point him.'"..NL..NL.."She rolls the hide shut. 'You should know the shape of it before you walk in there. Whatever you decide about Kessen — decide it before Ironwood decides it for you.' The wind off the dunes carries a faint, metallic chiming, like distant bells made of broken swords. Kessen's voice, somewhere in the courtyard, has gone soft and rapt.",
  location="wayhouse_splintered_paths",
  npc="Riv",
  nextStep="a24_hub",
}

S.a24_riv_autonomy = {
  id="a24_riv_autonomy", act=24, seq=2, lane=5,
  title="Choice and Hunger",
  branchName="Not The Same Thing",
  branchDesc="Riv argues that a starving creature does not choose its meal — it only obeys the hollow place.",
  desc="Riv challenges your faith in Kessen's free choice.",
  logTitle="The Difference Riv Names",
  logText="'Choose.' Riv turns the word over like she is checking it for rot. 'You and me, we choose. Full belly, clear head, we choose. A wolf three winters starved does not choose the trap-bait. It just stops being able to want anything else.' She nods toward the courtyard, where Kessen stands too still, listening to something none of you can hear. 'That is not a man weighing his options. That is a man with a hole in him the size of half a soul, and someone out in that sand holding exactly the right shape to fill it.'"..NL..NL.."'I am not saying cage him,' she adds, gruff, as if the word tastes bad. 'I am saying do not mistake the hunger for the man. If you want to let Kessen choose, then feed him first. Help him not need it. Otherwise you are not respecting his freedom — you are just watching the trap close and calling it his idea.' It is, you think, the wisest thing you have ever heard Riv say, and she looks faintly disgusted to have said it.",
  location="wayhouse_splintered_paths",
  npc="Riv",
  nextStep="a24_hub",
}

S.a24_hub = {
  id="a24_hub", act=24, seq=3, lane=3,
  title="The Wayhouse",
  branchName="The Caravanserai of the Lost",
  branchDesc="The Wayhouse of Splintered Paths: trade, drink, read the lost, and decide what to do about Kessen before the desert does it for you.",
  desc="Hub: trade and talk at the Wayhouse; investigate before deciding.",
  logTitle="A Roof Over the Path-Broken",
  logText="The Wayhouse never fully sleeps. Lamps burn in a hundred niches; the air is thick with cardamom, incense, and the strange ozone-smell of meridians fighting themselves. Traders haggle over relic-shards wrapped in oiled cloth. A demon-pathed woman with a deer's gentle eyes sells water by the thimble. In the long common-room, cultivators who could not hold one nature trade rumors of places that might make them whole — and warn each other, in the same breath, that every such place is a lie."..NL..NL.."Kessen drifts through it all like a sleepwalker drawn to a fire. You have a little time, and the desert is patient. Decide what to learn, and whom to trust, before you decide what Kessen becomes.",
  location="wayhouse_splintered_paths",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a24_loop_meditate", title="Cultivate in the Wayhouse shrine-nook", desc="Draw Qi from the crossroads of paths.", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 8, cap) end},
    {id="a24_loop_trade", title="Trade relic-rumors for spirit stones", desc="Sell what you know to desperate traders.", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Sit with Bai Feng and ask what she reads in Kessen", desc="Dialogue: the sensitive's view.", leadsTo="a24_baifeng_read", flag="a24_visit_baifeng", karma=2,
     recap="You sat with Bai Feng to ask what she felt moving inside Kessen."},
    {title="Follow Kessen across the dunes to the hybrid relic shrine", desc="Excursion: the source of the singing.", leadsTo="a24_relic_shrine", flag="a24_visit_shrine", karma=0,
     recap="You crossed the shifting dune sea and followed Kessen to the hybrid relic shrine itself."},
    {title="Shadow the Ironwood traders in the common-room", desc="Excursion: catch the deal forming.", leadsTo="a24_ironwood_contact", flag="a24_visit_ironwood", karma=-1,
     recap="You shadowed the Ironwood traders to see what bargain they were dangling before Kessen."},
    {title="Leave the Wayhouse and confront Kessen at the dunes' edge", desc="Move on — the desert will not wait.", leadsTo="a24_confront", flag="a24_to_confront", karma=0, major=true,
     lockFlag="a24_left",
     recap="You stopped gathering and went to face Kessen where the sand begins."},
  },
}

S.a24_baifeng_read = {
  id="a24_baifeng_read", act=24, seq=4, lane=2,
  title="Bai Feng Listens",
  branchName="The Reader of Intentions",
  branchDesc="Bai Feng turns her haunted sensitivity on Kessen and tells you what wholeness would truly cost him.",
  desc="Dialogue: Bai Feng reads Kessen's divided nature.",
  logTitle="Two Songs in One Throat",
  logText="Bai Feng sits apart from the crowd, as she always does, in the corner where the cross-currents of intention are thinnest. Even so she looks worn down to the wick. 'I can hear him from here,' she says before you sit. 'Kessen. He is like a chord played on a cracked bell. Two notes that will not agree, and the crack between them where all the sound leaks out.'"..NL..NL.."She wraps her hands around a cup she is not drinking. 'The constructs love him for it. That is the part that frightens me. When I read the shrine-song, it is not trying to heal him. It is trying to choose for him — to pick one note and silence the other, and call the silence wholeness.' She lifts her eyes, and they are very tired. 'But the crack is where he is. The wanting, the grief, the two animals arguing — that is Kessen. Smooth it out and you do not fix him. You replace him with something that no longer hurts because it no longer is.'",
  location="wayhouse_splintered_paths",
  npc="Bai Feng",
  choices={
    {title="\"Could the shrine truly make him whole?\"", desc="Ask whether the cure is real.", leadsTo="a24_baifeng_cure", flag="a24_bf_askcure", karma=2,
     recap="You asked Bai Feng whether the shrine's wholeness was real; she called it a mold that keeps its promise by emptying the vessel."},
    {title="\"Then he has to accept the crack. How?\"", desc="Ask how acceptance might work.", leadsTo="a24_baifeng_peace", flag="a24_bf_askpeace", karma=4,
     recap="You asked Bai Feng how Kessen might learn to live inside his divided nature rather than escape it."},
    {title="\"Why do the Architects' works reach for him at all?\"", desc="Ask what the design wants.", leadsTo="a24_relic_shrine", flag="a24_bf_askwhy", karma=1,
     gate=function(G) return G.flags and not G.flags.a24_visit_shrine end,
     recap="Bai Feng felt the shrine was cut to fit a hybrid soul on purpose, and you resolved to go feel it for yourself."},
  },
}

S.a24_baifeng_cure = {
  id="a24_baifeng_cure", act=24, seq=5, lane=1,
  title="The Lie of Completion",
  branchName="No Vessel Holds It",
  branchDesc="Bai Feng warns that 'wholeness' poured into the wrong vessel does not complete a person — it overwrites them.",
  desc="Bai Feng explains why the relics' promise is a lie.",
  logTitle="The Shape of the Promise",
  logText="'A true cure?' Bai Feng almost laughs, and it costs her. 'I have felt what is in that shrine. It is not medicine. It is a mold. It takes a divided thing and presses it into a single shape — beautiful, seamless, powerful. And empty of everything the division was carrying.' She presses two fingers to her own breastbone. 'I am a cracked bell too. I hear too much, and it never stops, and some nights I would give anything to be quiet. So I understand him better than anyone. Which is how I know: the quiet they are selling is not peace. It is just the part of you that could still feel pain, ground down until it is gone.'"..NL..NL.."'If you let him drink the shrine,' she says, 'you will get back a Kessen who is finally at peace. And he will be at peace the way a sword is at peace. He will love you, even — but only because loving you is now simply what he is for. That is the lie of completion. It always keeps its promise. That is the terrible part.'",
  location="wayhouse_splintered_paths",
  npc="Bai Feng",
  choices={
    {title="Return to the Wayhouse", desc="Back to the hub.", leadsTo="a24_hub", flag="a24_ret_bfcure", karma=0,
     recap="You carried Bai Feng's warning about the lie of completion back into the Wayhouse."},
  },
}

S.a24_baifeng_peace = {
  id="a24_baifeng_peace", act=24, seq=5, lane=1,
  title="Living in the Crack",
  branchName="Peace Without a Cure",
  branchDesc="Bai Feng describes the harder mercy: teaching Kessen to stand inside his fracture instead of fleeing it.",
  desc="Bai Feng describes how Kessen might find peace unbroken.",
  logTitle="How a Cracked Bell Learns to Ring",
  logText="'How?' Bai Feng is quiet a long time. 'The same way I do, on the good days. You stop trying to make the two notes agree. You let them both be true. The beast in him is not a sickness. The man is not a cure. They are both Kessen, and the war between them is just the sound of him being more than one thing.'"..NL..NL.."She turns the untouched cup in her hands. 'It will not make him powerful. That is the cruelty of it — what Ironwood offers is real strength, and what I am describing is only a way to keep being himself while it hurts. If you walk him toward acceptance, you save him and you weaken the party. He stays cracked. He stays in pain some nights. But he stays.' Her tired eyes find yours. 'I cannot tell you that is the right trade. I only know which Kessen I would rather sit beside. The one who still flinches. The flinch means he is still in there.'",
  location="wayhouse_splintered_paths",
  npc="Bai Feng",
  choices={
    {title="Return to the Wayhouse", desc="Back to the hub.", leadsTo="a24_hub", flag="a24_ret_bfpeace", karma=0,
     recap="You weighed Bai Feng's harder mercy — peace without a cure — and returned to the Wayhouse."},
  },
}

S.a24_relic_shrine = {
  id="a24_relic_shrine", act=24, seq=5, lane=4,
  title="The Hybrid Relic Shrine",
  branchName="Where Two Become One",
  branchDesc="Across the shifting dunes, the Architects' relics offer Kessen exactly what he has starved for — and let you feel how true, and how cut-to-fit, the offer is.",
  desc="Excursion: the shrine offers Kessen completion.",
  logTitle="The Offer Made Flesh",
  logText="You cross the shifting dune sea to reach it — sand that marches against the wind, leaning toward one hidden center as if the desert were being drawn down a drain. The shrine is no building. It is a wound in the world the Architects dressed in stone: a ring of black pillars around a depression where reality runs thin, and in the thin place float the relics — shards of formation-work, threads of frozen intent, turning slowly and chiming like bells of broken swords. The moment Kessen steps into the ring his two natures stop fighting. For the first time since you have known him, his eyes hold a single shape. He weeps with relief at the mere preview of it."..NL..NL.."You lay two fingers to a turning thread, to understand it, and it speaks — not in words but in fit, the way a lock speaks to the one key that turns it. The fit is exact. A single-path cultivator this construct would shred; a hybrid it cradles. It was machined, filament by filament, to mesh with a soul that runs two ways at once. 'They built this for me,' Kessen breathes. 'For ones like me. It says so, in the part of me that has no words. Help me take it. Please. I will never ask you for anything again.' And the worst of it is, you can feel that he is telling the truth.",
  location="hybrid_relic_shrine",
  choices={
    {title="\"Not like this. Step back from the ring.\"", desc="Refuse the shrine, for now; return to the Wayhouse.", leadsTo="a24_hub", flag="a24_shrine_refuse", karma=4,
     recap="At the shrine you pulled Kessen back from the relics' offer, unwilling to let him be remade on the spot."},
    {title="Linger to map how the construct is cut to fit him", desc="Study the design before returning.", leadsTo="a24_hub", flag="a24_shrine_studied", karma=1,
     recap="You studied the shrine's deliberate fitness — proof the Paths themselves may have been designed — then drew Kessen back to the Wayhouse."},
  },
}

S.a24_ironwood_contact = {
  id="a24_ironwood_contact", act=24, seq=4, lane=5,
  title="The Ironwood Bargain",
  branchName="The Traders' Whisper",
  branchDesc="You overhear the deal the Ironwood agents are pressing on Kessen: a relic-fragment now, in exchange for what he will become.",
  desc="Excursion: witness, break, or steal the Ironwood offer.",
  logTitle="Tea and a Fragment",
  logText="The two Ironwood men have taken the darkest table, and Kessen sits between them like a moth they are taking turns breathing on. They have dressed as relic-traders, but you have smelled the Ironwood rot too many times to miss it under the cardamom. One of them turns a small wrapped object on the table — a fragment, a sliver of the shrine's work, close enough to make Kessen's hands shake from across the room."..NL..NL.."'We cannot carry you the whole shrine, friend,' the elder is murmuring. 'But a fragment? A taste of being one thing? That we can give you tonight. All we ask is that when you are whole — when you are the weapon the Architects always meant their key to be — you remember who fed you first. The Archives are coming. Better to walk in already complete. Better to walk in ours.' Kessen's fingers creep toward the fragment. He has not noticed you. He has not noticed anything but the wrapped little promise and the hole it could fill.",
  location="wayhouse_splintered_paths",
  choices={
    {title="Step in and break the deal openly", desc="Confront Ironwood; Kessen resents the rescue.", leadsTo="a24_hub", flag="a24_iw_break", karma=3,
     recap="You stepped between Kessen and the Ironwood men, breaking their bargain in the open — and spending his trust to do it."},
    {title="Slip the fragment away while they drink", desc="Steal it; make yourself the keeper of his hunger.", leadsTo="a24_hub", flag="a24_iw_steal", karma=-4,
     recap="You quietly stole the Ironwood fragment, choosing to ration what Kessen could reach rather than confront the bargain."},
    {title="Withdraw with what you have learned", desc="Return to the hub, the deal still hanging.", leadsTo="a24_hub", flag="a24_iw_withdraw", karma=-2,
     recap="You withdrew from the Ironwood table with what you had learned, leaving the bargain unbroken."},
  },
}

S.a24_confront = {
  id="a24_confront", act=24, seq=7, lane=3,
  title="At the Dunes' Edge",
  branchName="What Kessen Becomes",
  branchDesc="Where the Wayhouse ends and the walking sand begins, Kessen stands ready to go to the shrine. What you decide here, the desert will keep.",
  desc="The decision: choose what to do about Kessen's hunger.",
  logTitle="The Choice at the Sand's Edge",
  logText="You find Kessen where the last mud-brick wall gives way to the dune sea. He has stopped pretending to sleep, to eat, to wait. The shrine's chiming has worked its way so deep into him that he hums it without knowing, a man turned into a tuning fork for someone else's intent. Riv stands off to one side, bow unstrung but in her hand. Bai Feng hangs back further, hands pressed to her ears against the noise of him."..NL..NL.."'I am going,' Kessen says simply. 'Tonight. With you or without you. I have been two halves of a torn thing my whole life and the rest of me is out there in that sand and I am done bleeding for the lack of it.' He looks at you, and beneath the hunger there is still, just barely, the restless friend who arrived all those acts ago, asking only to belong somewhere. 'You have always known what to do. So tell me. What do I become?' The wind off the dunes holds its breath. Whatever you choose now, it will not unhappen.",
  location="shifting_dune_sea",
  choices={
    {title="\"You don't need to be one thing. Let me help you carry both.\"", desc="Guide him to accept his divided nature.", leadsTo="a24_peace", flag="a24_path_peace", karma=16, major=true,
     locksOut={"Forge Him Into A Weapon", "Bind His Choices", "Study What The Paths Are For"}, lockFlag="a24_chose",
     recap="You chose compassion: to help Kessen accept his fracture and live whole-in-division, saving him but refusing the power his 'completion' would bring."},
    {title="\"Then become everything. Take the shrine. I'll stand with you.\"", desc="Forge him into a whole, terrible weapon.", leadsTo="a24_forge", flag="a24_path_forge", karma=-14, major=true,
     locksOut={"Help Him Make Peace Within", "Bind His Choices", "Study What The Paths Are For"}, lockFlag="a24_chose",
     recap="You chose ambition: to feed Kessen the shrine and gain a devastating, complete ally who now believes the Archives exist to perfect his kind."},
    {title="\"You're not going anywhere. I've already cut your road.\"", desc="Bind his access; keep the party intact by force.", leadsTo="a24_bind", flag="a24_path_bind", karma=-6, major=true,
     locksOut={"Help Him Make Peace Within", "Forge Him Into A Weapon", "Study What The Paths Are For"}, lockFlag="a24_chose",
     recap="You chose control: to quietly bind Kessen's access to relics and Ironwood, holding the party together at the cost of his trust forever."},
    {title="\"First — tell me what made you. Why do the works want you?\"", desc="Turn the crisis toward the Architects' design.", leadsTo="a24_study", flag="a24_path_study", karma=6, major=true,
     locksOut={"Help Him Make Peace Within", "Forge Him Into A Weapon", "Bind His Choices"}, lockFlag="a24_chose",
     recap="You chose curiosity: to interrogate why the constructs answer hybrids at all, uncovering that the Architects designed the Paths themselves."},
  },
}

S.a24_peace = {
  id="a24_peace", act=24, seq=8, lane=1,
  title="Whole in Division",
  branchName="Help Him Make Peace Within",
  branchDesc="You refuse to let Kessen be smoothed into a weapon, and walk him instead toward the harder mercy of being two things at once.",
  desc="Compassion: Kessen learns to live unbroken in his fracture.",
  logTitle="The Mercy That Costs Power",
  logText="'You don't need to be one thing,' you tell him, and you take both his hands — the one that wants to be a claw and the one that wants to be a man. 'The shrine does not want to heal you. It wants to pick a half and silence the rest and call the quiet a gift. But the war in you is not a wound, Kessen. It is the sound of you being more than they ever planned for. Let me help you carry both. Not cure it. Carry it.'"..NL..NL.."It is the hardest thing you have ever asked of anyone. Across the night, with Bai Feng's tired guidance and Riv's blunt patience, Kessen does not become whole. He becomes something rarer: a man who stops fleeing his own fracture. The chiming still calls; he stops answering. He weeps, not with the shrine's borrowed relief, but with the grief of a thing he will carry the rest of his life — and the strange peace of having decided to carry it anyway. The party gains no terrible weapon tonight. It keeps Kessen, still cracked, still flinching, still here. Bai Feng, who knows this peace, simply takes his hand and holds it, two cracked bells ringing quietly in the dark.",
  location="shifting_dune_sea",
  nextStep="a24_exit",
}

S.a24_forge = {
  id="a24_forge", act=24, seq=8, lane=0,
  title="The Whole and Terrible Thing",
  branchName="Forge Him Into A Weapon",
  branchDesc="You give Kessen the shrine, and he comes back from it complete, magnificent, and convinced the Archives exist to perfect beings like him.",
  desc="Ambition: Kessen is made whole into a devastating ally.",
  logTitle="Completion's Kept Promise",
  logText="'Then become everything,' you say. 'Take the shrine. I will stand with you.' Kessen's face breaks open with a joy so total it is almost unbearable to watch. You cross the walking dunes together, and at the shrine's heart you do not pull him back. You help him in. The relics close over his fracture like water over a stone, and the two animals that have warred in him all his life finally, finally agree."..NL..NL.."What rises out of the ring is no longer torn. Kessen stands single-shaped at last, his Qi running every path at once in perfect, terrible harmony — beast and human and demon braided into one cold, beautiful weapon. He turns to you with a devotion that is seamless and just slightly wrong, the love of a thing that has been completed and now knows what it is for. 'You were right,' he says, and his voice has lost its tremor, lost the crack where Bai Feng said he lived. 'This is what the Archives are. Not knowledge. Perfection. They built them to finish us — the keys they cut. And now I am ready to turn.' Behind you Bai Feng begins, very softly, to cry. You have gained a devastating ally. You try not to wonder what you have lost.",
  location="hybrid_relic_shrine",
  nextStep="a24_exit",
}

S.a24_bind = {
  id="a24_bind", act=24, seq=8, lane=5,
  title="The Cut Road",
  branchName="Bind His Choices",
  branchDesc="You keep the party whole by quietly walling Kessen off from every relic and every Ironwood hand — a kindness he will never call one.",
  desc="Pragmatism: you bind Kessen's access; he never forgives it.",
  logTitle="Holding the Party Together by Force",
  logText="'You're not going anywhere,' you tell him. 'I have already cut your road.' And you have. The Ironwood fragment, if it ever reached this table, is hidden where he cannot find it; you have paid the demon-eyed water-seller and three caravan masters to refuse him a mount; Riv has scouted and closed every quiet way into the dune sea. Ironwood's men will find their next well watched. You have spent the night building a cage out of small mercies, and Kessen wakes inside it without bars he can point to."..NL..NL.."He understands anyway. He always understands. 'You moved the fragment,' he says, very quietly, and the quiet is worse than rage. 'You bought the road out from under me. You decided my hunger was a thing to be managed.' He does not shout. He looks at you the way a wolf looks at the hand that gentled it before it felt the chain. 'You have kept your party together. I will grant you that. I am still here. I will fight beside you, even — I have nowhere else to go now, have I.' The party is intact. Kessen stays. But something between the two of you has gone cold and stayed cold, and you know, watching him turn away, that he will never forgive this, and that he is right not to.",
  location="wayhouse_splintered_paths",
  nextStep="a24_exit",
}

S.a24_study = {
  id="a24_study", act=24, seq=8, lane=2,
  title="What the Paths Are For",
  branchName="Study What The Paths Are For",
  branchDesc="You turn Kessen's hunger into a question, and the answer reaches back past the Collapse to the Architects' coldest secret.",
  desc="Curiosity: you uncover that the Architects designed the Paths.",
  logTitle="The Key Was Always Cut",
  logText="'First,' you say, 'tell me what made you. Why do the works want you, and not Riv, not me?' It is not the answer Kessen wanted, and for a moment the hunger flares — but he is, beneath it all, a cultivator who has spent his life asking why he is the shape he is. So instead of going to the shrine to be devoured by it, you all go to study it. Bai Feng reads the song. Riv reads the land. You lay your hand to the relic-threads and feel the exact, machined fit of them against a divided soul."..NL..NL.."And the truth assembles itself, colder than the desert night. The constructs do not tolerate hybrids — they were tuned for them, filament by filament, by makers who knew precisely where a two-natured soul would have its seams. Which means the Paths were never nature. The Beast, the Human, the Demon, the Hybrid — they were not roads the soul discovers. They were cut. Issued. The Architects did not build reality and find that cultivators happened to walk four ways through it. They designed the four ways, and they made the Archives the lock that one particular cut key was always meant to turn. Kessen stares at the shrine with new eyes — not as the thing that will complete him, but as the keyhole he was manufactured to fill. 'Then I am not broken,' he says slowly. 'I am a tool that has not been used yet.' He steps back from the ring. The hunger is still there. But now, for the first time, it has a question wrapped around it, and a question is a thing a man can hold without it eating him. You leave the shrine unentered, carrying a clue that turns the whole arc on its head.",
  location="hybrid_relic_shrine",
  nextStep="a24_exit",
}

S.a24_exit = {
  id="a24_exit", act=24, seq=9, lane=3,
  title="South Again",
  branchName="The Desert Keeps Its Answer",
  branchDesc="Whatever Kessen has become, the Wayhouse falls behind and the road runs on toward the next of the Architects' works.",
  desc="Leave the Wayhouse; carry Kessen's fate onward toward the Archives.",
  logTitle="What You Carry Out of the Sand",
  logText="By dawn the chiming has faded behind you, or perhaps you have simply stopped being able to hear it. The Wayhouse of Splintered Paths shrinks into the haze, its courtyards still full of the path-broken trading their despair by the cup, still telling each other that every place which promises wholeness is a lie. You did not prove them wrong. Perhaps you proved them right. Kessen rides with you — or rides differently with you — and the thing that happened at the dunes' edge rides too, settled in among the rest of what you carry south."..NL..NL.."Riv breaks the silence first, because she always does. 'Whatever he is now,' she says, glancing at Kessen, 'the works wanted him for it. That is the part that will not leave me. The Architects did not just build doors. They built the hands meant to open them.' Bai Feng says nothing; she only watches Kessen, the way you watch weather. Ahead, the mortal kingdoms thin toward stranger country, and somewhere past them the next Archive waits — patient as erosion, patient as the desert, patient as a lock that has waited a very long time for the right key to come walking out of the sand.",
  location="shifting_dune_sea",
  nextStep="a25_entry",
}

M.STEPS = S
return M
