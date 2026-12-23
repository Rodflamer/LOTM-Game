-- XianStory123: Act 23 — The Cartographer's Court (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

S.a23_entry = {
  id="a23_entry", act=23, seq=0, lane=3,
  title="The Brass Horizon",
  branchName="Across The Glass Waste",
  branchDesc="Word of the southern archives has outrun you. It reaches a desert kingdom that has been quietly mapping the Architects for centuries.",
  desc="Arrive at the edge of the desert courts.",
  logTitle="The Road Of Salt And Glass",
  logText="The kingdoms thin to dust, and then to glass. For three days the caravan road runs across a plain fused smooth by some old heat, so that the sky lies doubled beneath your feet and the camels walk on cloud. Riv would have hated it; there is nothing here to track but your own reflection. Wei Lan rides ahead with the stillness of a woman calculating odds, and Scholar Yuen keeps checking a wax-sealed letter as though it might escape."..NL..NL.."\"They already know we are coming,\" Wei Lan says, when the towers first prick the horizon — slender brass spires that catch the sun and throw it back like signal-fire. \"Word of the south travels faster than horses out here. The Court of Brass Meridians trades in nothing but knowledge of the Architects' works, and we arrive smelling of two archives. That is a scent they will not ignore.\""..NL..NL.."\"And the Third Archive?\" you ask. Wei Lan's mouth tilts. \"If a map to it exists anywhere in the living world, it hangs in their Cartographer-King's hall. The trouble is the price of looking. This is a court that collects cultivators the way other kings collect jade.\"",
  location="court_of_brass_meridians",
  nextStep="a23_gates",
}

S.a23_gates = {
  id="a23_gates", act=23, seq=1, lane=3,
  title="The Meridian Gate",
  branchName="What The Court Wants",
  branchDesc="At the gates of Brass Meridians, Wei Lan tells you plainly what kind of place you are entering, and what it will cost.",
  desc="Wei Lan briefs you at the gate.",
  logTitle="A Warning At The Threshold",
  logText="The gate of the court is a meridian made solid: a great brass arc inlaid with the wandering paths of stars, and beneath each star a name you almost recognize — not of gods, you realize slowly, but of constructs. Formations. Works the Architects left scattered across the world, charted here like cities. Robed astronomers note your arrival in ledgers. Behind a lattice screen, something that is not quite a man watches you with too-bright eyes, and does not move."..NL..NL.."\"Other kingdoms pray the Architects stay buried,\" Wei Lan murmurs as you wait on the ledger-keepers. \"This one made a religion of finding them. A construct charted is a construct owned, in their reckoning. They do not want to wake the works — they want to be the ones who knew where the works slept. Prestige, nothing more. Be careful what you let them see you want.\"",
  location="court_of_brass_meridians",
  npc="Wei Lan",
  choices={
    {title="\"You said they collect cultivators. Explain.\"", desc="ask about the caged immortals", leadsTo="a23_gates_collect", flag="a23_asked_collect", karma=3,
     recap="You pressed Wei Lan on her warning that the court keeps cultivators like relics."},
    {title="\"Then we hunt the map and give them nothing.\"", desc="keep it cold and direct", leadsTo="a23_hub", flag="a23_entered_cold", karma=-2,
     recap="You set the warnings aside, resolved to take the map and give the court nothing of yourself."},
    {title="\"Eyes open, then. Take me in.\"", desc="enter the court", leadsTo="a23_hub", flag="a23_entered", karma=1,
     recap="Forewarned of the court's hunger for prestige, you walked in."},
  },
}

S.a23_gates_collect = {
  id="a23_gates_collect", act=23, seq=1, lane=4,
  title="Ornaments That Breathe",
  branchName="The Caged Immortals",
  branchDesc="Wei Lan tells you the truth of the court's collection, living cultivators kept as ornaments, and lets slip a debt of her own.",
  desc="Wei Lan describes the caged cultivators.",
  logTitle="A King's Living Jade",
  logText="\"Look up, when you are inside,\" Wei Lan says. \"You will see galleries — beautiful ones — and in some, people. Cultivators of real attainment, each bound by oath-formation to a niche in the wall. A frost-walker. A flame-adept who has not been permitted to burn in forty years. The King calls them his Meridian Court. They came as envoys, or treasure-seekers, or fools who displayed too much power in a court that prizes it. Whatever they came as, they stay as decoration.\""..NL..NL.."Her voice does not change, but something behind it does. \"There is a woman in the third gallery, if she still lives. Sect-sister, once. She came here as my envoy, years ago, to buy a single map I wanted very badly. She bought it. The King kept the price. I told myself I came for the Third Archive. Perhaps I did. But I will not pretend I came for only that.\"",
  location="court_of_brass_meridians",
  npc="Wei Lan",
  choices={
    {title="\"Then her debt may become a shared one.\"", desc="signal you may act for the caged", leadsTo="a23_hub", flag="a23_wei_ally", karma=6,
     recap="You let Wei Lan know her old debt might become a cause you would share."},
    {title="\"First the map. Then we see about your ghosts.\"", desc="keep it pragmatic", leadsTo="a23_hub", flag="a23_wei_cool", karma=-2,
     recap="You put the map first and Wei Lan's debt second, and entered the court."},
  },
}

S.a23_hub = {
  id="a23_hub", act=23, seq=2, lane=3,
  title="Court Of Brass Meridians",
  branchName="The Glittering Court",
  branchDesc="A desert palace-city of astronomers, assassins, and rival envoys, all orbiting a King who maps the Architects. Linger, gather, and learn before you choose your move.",
  desc="The court hub — gather, talk, and decide.",
  logTitle="Inside The Meridian",
  logText="The court is a city folded inward, a hive of cool stone and hot brass built down into the rock to flee the sun. Astronomers in star-stitched robes argue over plates of beaten copper. Foreign envoys in a dozen liveries circle one another with smiles like drawn knives. Somewhere a fountain runs — water, here, the loudest boast of all. And above it all, in galleries of carved lattice, the caged cultivators stand in their niches, lit like saints, saying nothing."..NL..NL.."You are given quarters, a guide who is also a watcher, and the freedom to wander — for now. The Cartographer-King has not yet summoned you. That summons, everyone agrees, is only a matter of how interesting you choose to become."..NL..NL.."(This is a hub. Wander the court: the caged galleries, the desert observatory, the sand-bound relic vault, or seek out Scholar Yuen. Cultivate or trade when you wish. When you are ready, answer the King's pull and present yourself.)",
  location="court_of_brass_meridians",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a23_loop_fountain", title="Sit by the brass fountain", desc="Draw on the court's quiet, water-rich Qi", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a23_loop_bazaar", title="Trade in the meridian bazaar", desc="Sell curiosities to envoys hungry for southern news", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 5 end},
  },
  choices={
    {title="Walk the caged galleries", desc="see the King's living ornaments up close", leadsTo="a23_caged", flag="a23_visit_caged",
     recap="You walked the galleries where the King keeps cultivators as decoration."},
    {title="Ride out to the desert observatory", desc="visit the astronomers' great instrument", leadsTo="a23_observatory_visit", flag="a23_visit_obs",
     recap="You rode out to the desert observatory where the court triangulates constructs."},
    {title="Petition into the sand-bound relic vault", desc="glimpse the sealed charts with Yuen", leadsTo="a23_vault_peek", flag="a23_visit_vault",
     recap="You talked your way toward the sand-bound relic vault and its sealed charts."},
    {title="Find Scholar Yuen among the ledgers", desc="weigh the roads to the map", leadsTo="a23_yuen_talk", flag="a23_visit_yuen",
     recap="You sought out Scholar Yuen to weigh the honest roads to the map."},
    {title="See about the lamp that's gone out", desc="The man with his palms up has been trying to catch your eye.", leadsTo="a23_flame", flag="a23_go_flame"},
    {title="Answer the King's pull — present yourself", desc="leave the hub; go before the Cartographer-King", leadsTo="a23_audience", flag="a23_left", major=true, lockFlag="a23_left",
     recap="You stopped wandering and went before the Cartographer-King."},
  },
}

S.a23_caged = {
  id="a23_caged", act=23, seq=3, lane=1,
  title="The Living Galleries",
  branchName="Names Taken Into Ledgers",
  branchDesc="Up close, the caged are not statues. One speaks to you, names herself as Wei Lan's lost envoy, and in the stone you read how the cage is made and where its seam lies.",
  desc="The galleries of the bound immortals.",
  logTitle="A Lock With A Seam",
  logText="The galleries are colder than the rest of the court, kept so on purpose; cold preserves jade. Each niche holds a cultivator and a brass plate where a name has been filed smooth and replaced with a catalogue number. They do not beg. The oath-formation has worn that out of them, year by patient year — and as you let your senses sink into the stone the way Bai Feng taught you, you feel why. The Architects built bindings of consent, formations that hold only what agrees to be held. Some astronomer-king, generations back, found the seam between consent and coercion and pried it open. The cultivators agreed once, to a fair-seeming oath. The geometry simply never let them un-agree. Which means there is a seam — and locks, you remind yourself, are an argument, not a wall."..NL..NL.."In the third gallery, a woman with frost in her hair turns her head — slowly, as though it costs her — and looks at you with awful clarity. \"You smell of the south,\" she says, voice rusty from disuse. \"Of archives opened. So. He will want you very much.\" When you ask her name, something flickers in her face, a muscle remembering how to move. \"Sho Yi. I was Sho Yi, of the Pale Cascade — envoy of the Falling Lotus sect, for a woman named Wei Lan, if that name still means anything.\" Your silence is answer enough. Her eyes close. \"Then she came. After all. Tell her the map was real. And when the King offers it to you, traveler, ask him what it cost the ones who hang on his walls.\"",
  location="court_of_brass_meridians",
  npc="Wei Lan",
  choices={
    {title="\"I will tell Wei Lan. And I will not leave you here.\"", desc="make a quiet vow to Sho Yi", leadsTo="a23_hub", flag="a23_vow_sho_yi", karma=10,
     recap="You learned the frost-woman is Sho Yi, Wei Lan's lost envoy, and vowed not to leave her in the wall."},
    {title="\"This binding can be undone. I have seen its seam.\"", desc="promise nothing yet, but mark the seam", leadsTo="a23_hub", flag="a23_knows_seam", karma=4,
     recap="You learned the caging-formation has a seam that could be undone, and quietly resolved to remember it."},
    {title="\"I will carry your message. The rest I cannot promise.\"", desc="honest, but unbound — back to the court", leadsTo="a23_hub", flag="a23_no_vow", karma=2,
     recap="You promised Sho Yi her message but not her rescue, and carried the galleries' silence back into the court."},
  },
}

S.a23_observatory_visit = {
  id="a23_observatory_visit", act=23, seq=3, lane=4,
  title="The Desert Observatory",
  branchName="The Great Meridian Instrument",
  branchDesc="Beyond the dunes, the court's astronomers find Architect-constructs by the way they bend the night. Kessen is already here, fascinated, and confesses what the method would mean.",
  desc="The astronomers' instrument in the dunes.",
  logTitle="Reading The Bent Sky",
  logText="The observatory stands a half-day out, where the air is clean of lamplight: a ring of brass arcs taller than temple pillars, threaded with sighting-wires and pivoting mirrors, half-buried in a crater of glass. By night the astronomers lie beneath it and read the sky for flaws — for the small, telltale way a buried Architect-construct drags at starlight, like a stone under silk."..NL..NL.."Kessen sits on a fallen arc, hybrid-path restlessness for once gone still. \"They are not looking at the stars,\" Kessen says, without turning. \"They are looking at where the stars are wrong. Every construct out there leaves a wrongness, and they have a hundred years of wrongnesses written down. Whoever could read that ledger would not need any single map. They would have the method.\" Kessen finally looks at you, eyes bright and raw. \"You know what I am. Half of everything, whole of nothing. Every sect hands me someone else's map and calls it belonging. If I could read the sky myself, I would never again be a guest in anyone's knowing. It is not the Third Archive I want. It is that.\"",
  location="desert_observatory",
  npc="Kessen",
  choices={
    {title="\"Then we learn it. Tonight — let the King wait.\"", desc="commit to the method (this becomes your path)", leadsTo="a23_decode", flag="a23_path_decode", major=true,
     locksOut={"The Caged Set Free","The King's Favored","The Charts In The Dark"}, lockFlag="a23_chose",
     recap="At the observatory you chose the slow road outright: master the method with Kessen, and let the King's favor pass."},
    {title="\"Learn the basics. We keep our options open.\"", desc="take first lessons, return to the court", leadsTo="a23_hub", flag="a23_obs_basics", karma=4,
     recap="You took the first lessons of the sky-method with Kessen and returned to the court, still undecided."},
    {title="\"Owning knowing is this court's sickness, Kessen.\"", desc="warn against the court's vice, then return", leadsTo="a23_hub", flag="a23_warn_kessen", karma=2,
     recap="You warned Kessen that the hunger to own knowledge is the very disease of this court."},
  },
}

S.a23_vault_peek = {
  id="a23_vault_peek", act=23, seq=3, lane=2,
  title="The Sand-Bound Vault",
  branchName="Where The Charts Are Kept",
  branchDesc="You petition into the relic vault, where three thrice-sealed charts may point to the Third Archive. Scholar Yuen comes with you, and cannot hide his longing.",
  desc="The relic vault and its sealed charts.",
  logTitle="Glass, Oath, And Longing",
  logText="The vault is buried deepest of all, where even the desert's heat cannot reach: a long hall where the court's collected Architect-charts hang in cases of sand-clear glass. Most are curiosities. But three cases at the hall's end are kept under a triple oath-seal, and Scholar Yuen stops before them as though struck."..NL..NL.."\"These,\" he breathes. \"The meridian-lines converge off every other chart. They point somewhere none of the others do — a place the court has never reached.\" His anxious hands hover, not daring to touch. \"If the Third Archive can be found from any document in the living world, it is found from these three. And the King knows it. That is why they are sealed thrice and shown to no one.\" He swallows. \"He is showing them to us. Which means he has already decided to bargain.\" He looks, and looks, filing each line he can into the one ledger no thief can pick — his memory — until the vault-warden coughs him away. \"Not enough to triangulate,\" he admits later, pale. \"But enough to know he truly holds the road. Whatever we do here, we cannot leave empty. It is real, and it is in his hand.\"",
  location="sandbound_relic_vault",
  npc="Scholar Yuen",
  choices={
    {title="\"Could they be taken? Quietly?\"", desc="float the idea of theft", leadsTo="a23_yuen_theft", flag="a23_floated_theft", karma=-4,
     recap="You quietly asked Yuen whether the sealed charts could be stolen outright."},
    {title="\"Then the King has something we want. Good.\"", desc="resolve to bargain, return to the court", leadsTo="a23_hub", flag="a23_stakes_plain", karma=2,
     recap="You confirmed the King holds the road to the Third Archive, and returned to weigh your move."},
  },
}

S.a23_yuen_talk = {
  id="a23_yuen_talk", act=23, seq=4, lane=2,
  title="Yuen Among The Ledgers",
  branchName="The Anxious Scholar's Counsel",
  branchDesc="Scholar Yuen has been quietly counting the ways out of this court. In his precise, frightened way he lays the honest roads to the map before you, and one he could not bring himself to count.",
  desc="Scholar Yuen weighs the options.",
  logTitle="Three Roads, One Map",
  logText="You find Yuen in an alcove off the great ledger-hall, ink on his fingers and worry on his brow. \"I have been counting,\" he says, the way other men say they have been praying. \"Counting the ways to leave here with what we came for.\""..NL..NL.."He spreads three fingers. \"One: we please him. We show the King power enough that he gives us the map to keep us close — and we become his, after a fashion. Two: we take it. There is a thief among the foreign envoys who would lift those charts for the right price, and we vanish before the seal is missed — but a kingdom scorned hunts forever. Three: we never touch the map. We learn to read the sky as his astronomers do, and find the Archive ourselves.\" He hesitates, then adds, quieter, \"There is a fourth road I did not count, because it earns us nothing. The people in his walls. I have been unable to cross it off for two days, because the number will not come out right.\"",
  location="court_of_brass_meridians",
  npc="Scholar Yuen",
  choices={
    {title="\"Tell me about your thief.\"", desc="explore the theft road", leadsTo="a23_yuen_theft", flag="a23_yuen_thief_intro", karma=-3,
     recap="You asked Yuen to tell you more about the envoy-thief who could lift the charts."},
    {title="\"Some sums shouldn't come out even. Count the caged.\"", desc="affirm the fourth, uncounted road", leadsTo="a23_hub", flag="a23_affirm_conscience", karma=8,
     recap="You told Yuen that freeing the caged is a road worth walking even though it earns nothing, and he was quietly glad."},
    {title="Go re-walk the galleries before you decide", desc="revisit the caged to be sure of their faces", leadsTo="a23_caged", flag="a23_rewalk", karma=2,
     gate=function(G) return G.flags and not G.flags.a23_chose and not G.flags.a23_vow_sho_yi end,
     recap="Before choosing, you went back to re-walk the galleries and look the caged in the face once more."},
  },
}

S.a23_yuen_theft = {
  id="a23_yuen_theft", act=23, seq=4, lane=4,
  title="The Envoy-Thief",
  branchName="A Clean Theft",
  branchDesc="Yuen describes Mei the envoy-thief and her plan: lift the three charts, leave forgeries, ride before dawn. Clean, cold, and a knife in the back of the whole expedition's name.",
  desc="The theft plan takes shape.",
  logTitle="The Cost Of Clean",
  logText="\"Her name is not her name,\" Yuen says, \"but the Sapphire envoy's retinue knows her as Mei. She never takes the relic — she takes the knowing of it and leaves a copy so good the theft is found years too late. She would rubbing-copy all three charts in a single night. We would have everything the King has, and he would not know it was gone until we were far past his reach.\""..NL..NL.."\"And the price,\" you say. Yuen nods miserably. \"The price is that he learns, sooner or later. And a Cartographer-King robbed of his greatest prize does not hunt one thief. He hunts the expedition that smelled of southern archives and then vanished in the night. Wei Lan's name. The Archivist's. Yours. We would carry this kingdom's hatred into every court after this one. It is the cleanest road, and the dirtiest. I hate that I counted it.\"",
  location="sandbound_relic_vault",
  npc="Scholar Yuen",
  choices={
    {title="\"Do it. The map is worth a kingdom's hate.\"", desc="commit to the theft (this becomes your path)", leadsTo="a23_steal", flag="a23_path_steal", major=true,
     locksOut={"The Caged Set Free","The King's Favored","The Patient Sky"}, lockFlag="a23_chose",
     recap="You chose the clean theft — and the lasting enmity of a kingdom — to seize the charts whole."},
    {title="\"No. We will not buy the map with our name.\"", desc="refuse the theft, return to the court", leadsTo="a23_hub", flag="a23_refused_theft", karma=4,
     recap="You refused to spend the expedition's whole name on a theft, and returned to weigh other roads."},
  },
}

S.a23_audience = {
  id="a23_audience", act=23, seq=6, lane=3,
  title="The Cartographer-King",
  branchName="Before The Brass Throne",
  branchDesc="The King summons you at last, shows you the map you crossed a desert for, and names his price. Here the roads divide, and do not rejoin.",
  desc="The King's audience — the central crossroad.",
  logTitle="A Throne Made Of Maps",
  logText="The Cartographer-King receives you in a hall whose every surface is chart: walls papered in meridians, the floor a single vast map of a world half-buried in wonders, the ceiling a painted night. He is older than you expected and gentler in voice, which is somehow worse. Around the dais stand his Meridian Court — the caged, brought out to ornament his power — and among them, in the third rank, a woman with frost in her hair whom you know now is named Sho Yi."..NL..NL.."\"You have walked through two of the Architects' archives,\" the King says, pleased as a collector handed a rare coin. \"I have spent my life charting what you have touched. We are the only two alive who care for the right things.\" He gestures, and a servant unveils three charts on a brass easel — the road to the Third Archive, displayed like a lover's portrait. \"I will give you these. I ask only that you become part of my court. That what you find, you find as mine. A small price, for the only map in the world that matters.\""..NL..NL.."The hall waits. Wei Lan has gone very still beside you. Sho Yi does not look away. Every road you scouted in this court now lies open at your feet, and you may walk only one.",
  location="court_of_brass_meridians",
  npc="Wei Lan",
  choices={
    {title="\"Free the ones on your walls, and we will talk.\"", desc="demand the caged be freed — compassion", leadsTo="a23_free", flag="a23_path_free", karma=14, major=true,
     locksOut={"The King's Favored","The Charts In The Dark","The Patient Sky"}, lockFlag="a23_chose",
     recap="You answered the King's offer by demanding he free his caged cultivators — choosing mercy over the map."},
    {title="\"I accept. Let me show the court what I am.\"", desc="take his patronage — ambition", leadsTo="a23_favored", flag="a23_path_favored", karma=-10, major=true,
     locksOut={"The Caged Set Free","The Charts In The Dark","The Patient Sky"}, lockFlag="a23_chose",
     recap="You accepted the Cartographer-King's patronage, taking the map and binding yourself to his designs."},
    {title="Bow courteously; signal Yuen to wake the thief tonight", desc="play for the clean theft — pragmatism", leadsTo="a23_steal", flag="a23_path_steal2", karma=-6, major=true, gate=function(G) return G.flags and not G.flags.a23_path_steal end,
     locksOut={"The Caged Set Free","The King's Favored","The Patient Sky"}, lockFlag="a23_chose",
     recap="You stalled the King with courtesy and set Yuen's thief to lift the charts that very night."},
    {title="\"Keep your map. I will read the sky myself.\"", desc="refuse, and chase the method — curiosity", leadsTo="a23_decode", flag="a23_path_decode2", karma=4, major=true, gate=function(G) return G.flags and not G.flags.a23_path_decode end,
     locksOut={"The Caged Set Free","The King's Favored","The Charts In The Dark"}, lockFlag="a23_chose",
     recap="You refused the King's bargain entirely, choosing to learn the astronomers' method and find the Archive yourself."},
  },
}

S.a23_free = {
  id="a23_free", act=23, seq=7, lane=0,
  title="The Caged Set Free",
  branchName="The Caged Set Free",
  branchDesc="You stand at the binding's heart and withdraw a consent that was never freely given. The galleries empty. You leave with loyal allies and a clean conscience, and the lasting enmity of the only court that holds the Third Archive's map.",
  desc="You free the King's living ornaments.",
  logTitle="A Consent Withdrawn",
  logText="The King's gentle face does not stay gentle. \"They agreed,\" he says, when he understands you mean it. \"Every one, by oath.\" \"They agreed to a fair thing,\" you answer, \"and you gave them a cage. The Architects built bindings of consent. Consent can be taken back.\" And you step onto the great map-floor, to the device at the hall's heart where the oath-formation is rooted, and — with everything the gallery's seam and Bai Feng's old lessons taught you — you speak for the ones who have forgotten how."..NL..NL.."The geometry resists. The King's guards move. But Wei Lan is beside you now, sword drawn, and she did warn him she would not be neutral. One by one the niches release. Sho Yi steps down from the wall on legs that have not walked in years, and does not fall, because three other freed cultivators catch her. \"It was real,\" she tells you, weeping without tears, too long dry for them. \"The map. He really had it.\""..NL..NL.."You leave the Court of Brass Meridians with a frost-walker, a flame-adept, and a half-dozen others who owe you the rest of their lives — and with a king behind you who will spend the rest of his charting your ruin. You did not get the map. You got the people. In the long ledger of this arc, you will learn which was worth more.",
  location="court_of_brass_meridians",
  choices={
    {title="Ride out with the freed, into the glass waste", desc="leave the desert behind", leadsTo="a23_exit", flag="a23_free_done", karma=6,
     recap="You rode from the court with the freed cultivators at your back and the King's hatred behind you."},
  },
}

S.a23_favored = {
  id="a23_favored", act=23, seq=7, lane=5,
  title="The King's Favored",
  branchName="The King's Favored",
  branchDesc="You display power enough to delight a court that collects it, and the Cartographer-King makes you his favored. The map-fragments are yours, and so are his designs.",
  desc="You become the Cartographer-King's favored.",
  logTitle="A Gilded Thread",
  logText="You show them what you are. Not crudely — this is a court that prizes elegance — but enough: a working of Qi drawn from two archives' worth of understanding, a thing none of his caged ornaments could match. The hall breathes in. The King's eyes shine with the particular joy of a collector who has found the centerpiece of his collection, and you understand, even as you bow, that you have just hung yourself on his wall in all but name."..NL..NL.."The three sealed charts are pressed into your hands, copied fair onto travelling-silk. The road to the Third Archive, yours. His seal goes with it — his backing, his caravans, his court at your call. \"Find it as mine,\" he says warmly, \"and there is nothing in this desert I will not give you.\" Sho Yi, in the third rank, finally looks away from you. Wei Lan says nothing at all, which is its own kind of speech."..NL..NL.."You leave the Court of Brass Meridians with the map you crossed a desert for and a king's whole apparatus at your back — and bound, to his designs, his prestige, his quiet expectation that what the Architects buried will be found in his name. Ambition opened the door. You will find out, in the acts to come, what walked through it with you.",
  location="court_of_brass_meridians",
  choices={
    {title="Take the King's charts and the King's chains alike", desc="depart as his favored", leadsTo="a23_exit", flag="a23_favored_done", karma=-4,
     recap="You departed as the King's favored, the map in hand and his designs woven through your road."},
  },
}

S.a23_steal = {
  id="a23_steal", act=23, seq=7, lane=4,
  title="The Charts In The Dark",
  branchName="The Charts In The Dark",
  branchDesc="Mei lifts the three sealed charts in a single night and leaves forgeries behind. You ride before dawn with everything the King had, and turn a kingdom against the whole expedition for good.",
  desc="Yuen and the thief lift the charts.",
  logTitle="Gone Before The Seal Was Missed",
  logText="It is, as Yuen promised, clean. Mei moves through the sand-bound vault like a rumor; the triple oath-seal opens to a key she should not have and closes again, none the wiser. By the deep hour she has rubbing-copied all three charts and set forgeries so faithful the vault-warden bows to them each morning for a year. Yuen, white-knuckled and silent, files the true bearings into his memory as backup."..NL..NL.."You are a half-day into the glass waste before the court even wakes. You have the road to the Third Archive entire, taken whole, at no cost in coin or blood. The only cost is the one Yuen named: when the King learns — and he will — he will not hunt a thief he cannot find. He will hunt the expedition that smelled of southern archives and vanished in the night. Wei Lan's name. The Archivist's. Yours. Every desert court trades news; by the next kingdom, you will be the ones who robbed Brass Meridians."..NL..NL.."Behind you, the caged still hang in their galleries; you did not free them, and now never can. Sho Yi will wake to find the strangers who smelled of the south have gone, and taken the King's prize, and left her where she was. You leave richer by the only map that matters and poorer by a name you cannot buy back. The cleanest road, and the coldest.",
  location="sandbound_relic_vault",
  choices={
    {title="Vanish into the waste with the stolen road", desc="flee the desert with the charts", leadsTo="a23_exit", flag="a23_steal_done", karma=-4,
     recap="You vanished into the glass waste with the stolen charts and a kingdom's hatred at your heels."},
  },
}

S.a23_decode = {
  id="a23_decode", act=23, seq=7, lane=5,
  title="The Patient Sky",
  branchName="The Patient Sky",
  branchDesc="You spend your nights at the desert observatory, learning to triangulate constructs from a century of skewed stars. You leave with no single map, but with the method to find any door the Architects ever buried.",
  desc="You master the astronomers' method.",
  logTitle="To Read Every Door",
  logText="If you came here from the King's hall, you gave him his answer — courteous, final — and he was too proud to beg and too vain to threaten a guest who refused him; he simply had you watched, and let you go to the dunes. There, for many nights, you and Kessen and a young astronomer lie beneath the great brass instrument and learn the slow grammar of the bent sky. Where the light arrives too early. Where too late. Cross the errors of ninety years and find, at their crossing, a thing the Architects buried."..NL..NL.."It does not come quickly. Twice you are certain you have it and twice the sky corrects you, patient and merciless as scripture. But on a cold clear night near the act's end, the meridian-lines you have drawn yourself converge — and they point south and east of every chart the King ever sealed, to a region no court has reached. You have not been given the road to the Third Archive. You have learned to find it. The difference, Kessen says, eyes wet with something that is not quite the cold, is the difference between a guest and a cartographer."..NL..NL.."You leave the Court of Brass Meridians with no map at all, and a kingdom neither befriended nor betrayed — only quietly bypassed. What you carry out is worth more than any single chart and lighter than the smallest: the method itself, yours, owed to no king. Curiosity asked the hardest road, and the longest. It also asked the only one that left you free.",
  location="desert_observatory",
  choices={
    {title="Carry the method out of the desert, beholden to no one", desc="leave with the astronomers' art", leadsTo="a23_exit", flag="a23_decode_done", karma=5,
     recap="You carried the triangulation method out of the desert, owing the road to the Third Archive to no king."},
  },
}

S.a23_exit = {
  id="a23_exit", act=23, seq=9, lane=3,
  title="The Glass Waste Behind",
  branchName="What The Desert Cost",
  branchDesc="However you took it — by mercy, ambition, theft, or learning — the Court of Brass Meridians falls behind you, and the road to the hidden Third Archive opens ahead.",
  desc="Leave the desert; the Third Archive awaits.",
  logTitle="The Bearing South And East",
  logText="The brass towers sink behind the dunes one spire at a time, until the desert holds nothing again but glass and your doubled reflection. What you carry out is not the same in every hand. Some carry freed cultivators and a king's enmity. Some carry the map and the king's chains. Some carry stolen charts and a poisoned name. Some carry only a method and a clear conscience. The desert does not judge between them; it only lets you pass."..NL..NL.."But every road out of Brass Meridians points the same way now — south and east, to a region no court has reached, where the meridian-lines converge on the last and most hidden of the Architects' works. Wei Lan rides with her debt either paid or abandoned. Yuen rides changed, whichever road you chose. Kessen rides looking at the sky as though it finally belongs to them. And ahead, past the edge of every map the living world has drawn, the Third Archive waits to be found — or to find you first."..NL..NL.."You set your face to the bearing, and ride on out of the desert courts, toward the place where the charts run out and the real searching begins.",
  location="court_of_brass_meridians",
  nextStep="a24_entry",
  choices={
    {title="Ride on toward the hidden Third Archive", desc="leave the desert courts behind", leadsTo="a24_entry", flag="a23_to_a24", major=true,
     recap="You left the desert courts and turned toward the hidden Third Archive."},
  },
}

M.STEPS = S
return M
