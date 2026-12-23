-- XianStory126: Act 26 — The Sect of Nine Names (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- SPINE: ENTRY
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_entry = {
  id="a26_entry", act=26, seq=0, lane=3,
  title="The Bearing North",
  branchName="The Stair Of A Thousand Bells",
  branchDesc="The bearing from the Second Archive draws you up a mountain road to a monastery no map admits — the Sect of Nine Names.",
  desc="Follow the bearing to a hidden mountain sect.",
  logTitle="The Stair Of A Thousand Bells",
  logText="For three days the bearing pointed at empty mountains, and on the fourth the mountains answered. A stair appeared where the goat-track ended — stone risers worn into smooth bowls by feet you would never meet, climbing into cloud. Small bronze bells hung from the pines along it, and when the wind moved they did not ring so much as breathe, a low metal sighing that made the whole slope feel like a sleeping thing."..NL..NL.."\"This is on no record I keep,\" Shan says, and there is wonder in it, not unease. \"And yet someone has swept these steps within the month. Someone keeps a road that leads nowhere a traveler would go.\" He runs a thumb over a bell. The Architects' lore did not lead you here by accident; the Second Archive's fragments gave a bearing, and the bearing ends at a door in the cloud. Wei Lan climbs a pace behind, saying nothing, her eyes already counting the bells.",
  location="monastery_of_nine_names",
  npc="Shan",
  nextStep=nil,
  choices={
    {title="Climb openly, hands shown, as a guest", desc="announce yourselves and ask for the gate", leadsTo="a26_arrival_gate", flag="a26_climbed_open", karma=4,
     recap="You came to the Sect of Nine Names as a guest, not a force, climbing the stair with empty hands."},
    {title="Climb fast and unannounced, to see them unguarded", desc="reach the gate before word of you does", leadsTo="a26_arrival_gate", flag="a26_climbed_fast", karma=-3,
     recap="You climbed quietly, wanting to see the sect before it could compose a face for visitors."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- SPINE: ARRIVAL GATE (dialogue)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_arrival_gate = {
  id="a26_arrival_gate", act=26, seq=1, lane=3,
  title="The Ninefold Gate",
  branchName="A Door That Was Expecting You",
  branchDesc="The monks of Nine Names already know who you are. The question is whether your arrival is the salvation they prayed for or the desecration they feared.",
  desc="Meet the gate-monk and learn the sect was waiting.",
  logTitle="A Door That Was Expecting You",
  logText="The gate had nine lintels, each carved with a different name for the same word — Keeper, Mourner, Mason, Mercy, Warden, Snare, the others worn past reading. An old monk waited in the threshold as if he had waited there your whole life. He did not ask who you were."..NL..NL.."\"You activated the Ninth Thread,\" he says. It is not a greeting; it is an accusation, or a hymn — you cannot tell. \"We felt it the night it happened. The whole mountain rang and would not stop for a day. Some of us wept. Some of us armed the vault.\" Behind him, up a stair of terraces, you can hear voices already rising in a debate-hall — many voices, not in agreement. \"We are the Sect of Nine Names. For nine generations we have kept what the Architects left in trust, and told no soul. And now the soul who finished their work has walked up our stair. You understand that you have broken us simply by arriving.\"",
  location="monastery_of_nine_names",
  npc="Shan",
  nextStep=nil,
  choices={
    {title="\"I came to listen, not to take. Show me your sect.\"", desc="enter as a guest who will be judged", leadsTo="a26_hub", flag="a26_entered_guest", karma=5,
     recap="You entered the monastery vowing to listen first — and let the sect judge you before you judged it."},
    {title="\"Then your waiting is over. I finish what the Architects began.\"", desc="claim the mantle openly", leadsTo="a26_hub", flag="a26_claimed_mantle", karma=-4,
     recap="You claimed the Architects' unfinished work as your own at the gate — and the old monk's face closed like a fist."},
    {title="Say nothing; bow, and let them lead you in", desc="give them no face to read", leadsTo="a26_hub", flag="a26_bowed_silent", karma=2,
     recap="You answered the gate-monk with silence and a bow, giving the fractured sect nothing to fear yet."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- HUB: MONASTERY OF NINE NAMES
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_hub = {
  id="a26_hub", act=26, seq=2, lane=3,
  title="Monastery Of Nine Names",
  branchName="The Cliff That Holds A Library",
  branchDesc="A monastery clinging to a cliff: bell-terraces above, debate-halls within, and a sealed vault below that even the abbots fear. Walk it, weigh it, and choose when to decide.",
  desc="Hub — explore the monastery; return until you choose to leave.",
  logTitle="The Cliff That Holds A Library",
  logText="The Monastery of Nine Names hangs on the cliff like writing on a page — terraces of bells stepping up into the mist, debate-halls of black wood where monks argue scripture you have never heard, and below them all, cut into the living rock, a vault with a door of nine bolts that no living abbot has opened. The monks watch you everywhere you walk, and they do not watch you the same way: some with hope so naked it hurts, some with a hatred kept polite by vow."..NL..NL.."Wei Lan has already made the refectory her court. Shan has found the sutra-copyists and lost himself among them. Scholar Yuen paces the terraces with a fragment of the Second Archive in his shaking hands, certain he is close to something and frightened of what. You may linger here, learn what the sect is, and decide its fate — or yours — when you are ready.",
  location="monastery_of_nine_names",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a26_loop_bells", title="Sit cultivation on the bell-terraces", desc="the breathing bells settle the Qi", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a26_loop_copy", title="Copy sutras for the scriptorium", desc="paid in spirit stones for a steady hand", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 5 end},
  },
  choices={
    {title="Walk the bell-terraces with Shan", desc="talk with Shan about faith and the work", leadsTo="a26_bell_terraces", flag="a26_go_terraces",
     recap="You walked the high terraces with Shan and spoke of what the sect keeps."},
    {title="Take counsel with Wei Lan in the refectory", desc="hear the sect-master's design", leadsTo="a26_weilan_counsel", flag="a26_go_weilan",
     recap="You heard Wei Lan's plan for the monastery in the refectory below."},
    {title="Help Scholar Yuen with his translation", desc="read the Second Archive fragment together", leadsTo="a26_yuen_translation", flag="a26_go_yuen",
     recap="You sat with Scholar Yuen over the Second Archive fragment and helped him read it."},
    {title="Scout the forbidden vault's outer door", desc="study the nine bolts the abbots fear", leadsTo="a26_vault_door", flag="a26_go_vault",
     recap="You went down to the sealed vault and read the warnings the abbots left on its door."},
    {title="See who's sawing in the kitchen", desc="It's after the last bell. Somebody's having trouble with a chair.", leadsTo="a26_chair", flag="a26_go_chair"},
    {title="Call the convocation — it is time to decide", desc="leave the hub and force the question", leadsTo="a26_council", flag="a26_left", major=true, lockFlag="a26_left",
     recap="You ended your wandering of the monastery and called the convocation that would decide its fate."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- EXCURSION: BELL TERRACES (Shan dialogue)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_bell_terraces = {
  id="a26_bell_terraces", act=26, seq=3, lane=2,
  title="The Bell Terraces",
  branchName="What Is Kept, And Why",
  branchDesc="High on the terraces, Shan tells you what nine generations of monks chose to carry — and asks you, quietly, what you mean to do with people who kept faith in the dark.",
  desc="A conversation with Shan among the breathing bells.",
  logTitle="What Is Kept, And Why",
  logText="The highest terrace is all bells and wind and the long fall of the cliff. Shan stands among the bronze, letting the breeze speak through them. He has spent the morning with the copyists, and something in him has gone tender and grave."..NL..NL.."\"They are not hoarding power,\" he says. \"I thought we would find that — a sect sitting on a secret like a dragon on gold. Instead I found old men who have spent their whole lives copying warnings they do not fully understand, in case the day came when someone could read them. They kept faith with the dead. They asked nothing.\" He turns to you, and the bells breathe behind him. \"And now we are the day they waited for. Whatever you decide here, you will be deciding it about people, not about a prize. I want you to feel the weight of that before Wei Lan makes it sound light.\"",
  location="bell_terraces",
  npc="Shan",
  nextStep=nil,
  choices={
    {title="\"Then we honor them. We take nothing they don't give.\"", desc="commit, here, to their vows", leadsTo="a26_hub", flag="a26_leaned_honor", karma=8,
     recap="On the terraces you told Shan you would honor the monks' vows and take nothing unoffered."},
    {title="\"Faith kept a warning sealed. The world may need it open.\"", desc="press the harder question back at him", leadsTo="a26_hub", flag="a26_leaned_open", karma=-2,
     recap="You argued to Shan that the monks' faith had sealed away knowledge the world might still need."},
    {title="\"People or prize, knowledge spreads or it dies with them.\"", desc="put the pragmatist's case", leadsTo="a26_hub", flag="a26_leaned_trade", karma=0,
     recap="You told Shan that lore shared, even widely, outlives lore kept by frightened old men."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- EXCURSION: WEI LAN COUNSEL (dialogue)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_weilan_counsel = {
  id="a26_weilan_counsel", act=26, seq=3, lane=4,
  title="The Refectory Court",
  branchName="An Empire Of Knowledge",
  branchDesc="Wei Lan has seen what you have not: a sect with archives, warriors, and no heir to its tradition. She offers you an empire of knowledge — if you will end this place to build it.",
  desc="A conversation with Wei Lan about absorbing the sect.",
  logTitle="An Empire Of Knowledge",
  logText="Wei Lan has taken the refectory's high table without asking, and three of the younger monks already pour her tea. She does not pretend otherwise. \"Look at what they are,\" she says, low, when you sit. \"A library guarded by men who will die in a generation with no novices to teach. Their abbots argue about whether your existence is blasphemy. This place is a ripe fruit that has forgotten how to fall.\""..NL..NL.."She sets down the cup. \"Fold them into our alliance. Their archives become ours; their warrior-monks become ours; their warnings stop rotting in a vault and start serving a living power — yours. Centuries of independence end, yes. But independence ending in irrelevance is just a slower death. I am offering them a future. I am offering you the keys to the Architects' whole inheritance. All you must do is be willing to be the one who closes the old book.\"",
  location="monastery_of_nine_names",
  npc="Wei Lan",
  nextStep=nil,
  choices={
    {title="\"Say on. How would the absorption be done?\"", desc="entertain her plan in earnest", leadsTo="a26_weilan_plan", flag="a26_weilan_listen", karma=-4,
     recap="You let Wei Lan lay out, in earnest, how she would fold the sect into your alliance."},
    {title="\"You'd end a thing that asked nothing of you. No.\"", desc="refuse the bid to her face", leadsTo="a26_hub", flag="a26_refused_weilan", karma=7,
     recap="You refused Wei Lan's bid to absorb the sect, telling her it had asked nothing and deserved better."},
    {title="\"A swap, not a conquest. Lore for lore — both sides keep their feet.\"", desc="offer her a colder middle road", leadsTo="a26_hub", flag="a26_floated_trade", karma=-1,
     recap="You countered Wei Lan with a trade instead of a conquest — lore exchanged, the sect left standing."},
  },
}

-- DEEPER WEI LAN BEAT (sub-dialogue off the counsel)
S.a26_weilan_plan = {
  id="a26_weilan_plan", act=26, seq=4, lane=4,
  title="The Closing Of The Book",
  branchName="How A Tradition Ends",
  branchDesc="Wei Lan shows you exactly how a centuries-old sect is dismantled — gently, legally, irreversibly. You can carry this plan to the convocation, or set it down.",
  desc="Wei Lan details the mechanics of absorption.",
  logTitle="How A Tradition Ends",
  logText="\"It is not violence,\" Wei Lan says, almost gentle. \"Violence makes martyrs and martyrs make sects. We do it with patronage. We endow them — stones, grain, protection from Ironwood, which they badly need. In exchange the vault's catalogue opens to our scholars. The warrior-monks take our colors as 'allied disciples.' Within a generation the novices are ours, the lineage is ours, and the Sect of Nine Names is a wing of a larger house that happens to bear our banner.\""..NL..NL.."She watches you take it in. \"No one is harmed. Everyone is fed. And a thing that has been free since before your grandmother's grandmother quietly stops being free. That is the price, and I will not lie to you that there is no price. The only question is whether you would rather be the one who paid it, or the one who let the chance rot because it felt unkind.\"",
  location="monastery_of_nine_names",
  npc="Wei Lan",
  nextStep=nil,
  choices={
    {title="\"Bring the plan to the convocation. I'll back it.\"", desc="commit early to absorbing the sect", leadsTo="a26_hub", flag="a26_backed_absorb", karma=-6,
     recap="You told Wei Lan you would back her absorption of the sect when the convocation came."},
    {title="\"I've heard enough. I'll decide in the open, not at your table.\"", desc="withhold judgment for the convocation", leadsTo="a26_hub", flag="a26_held_judgment", karma=2,
     recap="You heard Wei Lan's full plan but withheld your decision for the open convocation."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- EXCURSION: SCHOLAR YUEN TRANSLATION (dialogue, enables trade branch)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_yuen_translation = {
  id="a26_yuen_translation", act=26, seq=3, lane=1,
  title="Yuen's Fragment",
  branchName="The Key That Fits Two Locks",
  branchDesc="Scholar Yuen realizes the Second Archive's fragments and the monks' sealed sutras are halves of one cipher — each side holds the key to the other. A trade becomes thinkable.",
  desc="Help Scholar Yuen read the Second Archive fragment.",
  logTitle="The Key That Fits Two Locks",
  logText="Scholar Yuen has not slept. The Second Archive fragment is spread across a copying-desk and weighted with bells, and his hands shake as he points. \"Look — look here. This passage is broken. It cites a 'sutra of the third house' that we do not have. But the monks do. I have seen it in their open library, half of it, the other half sealed in the vault.\" He laughs, a thin frightened sound. \"Don't you see what this means? Our fragments explain their sutras. Their sutras complete our fragments. The Architects split the key in two and gave each half to a different keeper, so no one keeper could ever read the whole.\""..NL..NL.."He sits back, suddenly afraid of his own discovery. \"Which means the Third Archive's location — if it is anywhere — is written in the join. We cannot read it. Neither can they. But together... together it could be read. And once it is read, it cannot be unread by anyone. That frightens me more than the vault does.\"",
  location="monastery_of_nine_names",
  npc="Scholar Yuen",
  nextStep=nil,
  choices={
    {title="\"Then a trade is possible. Our halves for theirs.\"", desc="grasp the pragmatic exchange", leadsTo="a26_hub", flag="a26_trade_unlocked", karma=0,
     recap="With Yuen you saw that the Second Archive's halves could be traded for the monks' sutras — and unlocked that road."},
    {title="\"If neither side alone can read it, maybe neither side should.\"", desc="counsel that the key stay split", leadsTo="a26_hub", flag="a26_counsel_split", karma=6,
     recap="You suggested to Yuen that the key was split for a reason and perhaps should stay that way."},
    {title="\"Write down everything. We may need to read it without them.\"", desc="quietly copy toward opening the vault", leadsTo="a26_hub", flag="a26_copied_toward_vault", karma=-3,
     recap="You had Yuen copy everything, quietly preparing to read the cipher with or without the monks' consent."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- EXCURSION: VAULT DOOR (loop-back lives here)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_vault_door = {
  id="a26_vault_door", act=26, seq=4, lane=5,
  title="The Door Of Nine Bolts",
  branchName="What The Abbots Fear",
  branchDesc="The forbidden sutra-vault is sealed by interdict, not by lock — the monks could open it any day and choose, every day, not to. The warning on its door is in the Architects' own hand.",
  desc="Examine the sealed vault and its interdict.",
  logTitle="What The Abbots Fear",
  logText="The vault is below everything, where the cliff turns to cold stone and the bells cannot be heard. Its door has nine bolts, all drawn back — Yuen was right, it is not locked. It is forbidden. A line of script runs across it at eye height, and unlike the worn lintels above, this is sharp, fresh-cut, recopied by every generation so it never fades: WE WHO MADE THE WORLD ASK THE ONES WHO KEEP THIS DOOR — DO NOT READ WHAT IS WITHIN UNTIL YOU CAN BEAR TO FORGIVE US. SOME OF YOU WILL NOT BE ABLE TO. SEAL IT AGAIN FOR THEM."..NL..NL.."A young monk guards it, though it has no lock to guard. \"The abbots could open it any morning,\" she says, watching you read. \"That is the whole of our discipline. Every day we choose not to. My grandmother chose not to for forty years and died not knowing what is in there. She said the not-knowing was her offering.\" She studies your face. \"You are going to make us choose differently. I can see it.\"",
  location="forbidden_sutra_vault",
  npc=nil,
  nextStep=nil,
  choices={
    {title="Go back up and ask Yuen what the join would reveal", desc="re-question Yuen before deciding", leadsTo="a26_yuen_translation", flag="a26_reasked_yuen",
     gate=function(G) return G.flags and not G.flags.a26_left end,
     recap="Standing at the vault, you climbed back to press Scholar Yuen once more on what the cipher hid."},
    {title="Lay your hand on the cold door and read the warning again", desc="let the Architects' plea sink in", leadsTo="a26_hub", flag="a26_touched_door", karma=3,
     recap="You laid your hand on the forbidden vault, weighing the Architects' plea to leave it sealed."},
    {title="Mark the bolts and the watch — note how it would open", desc="appraise the vault coldly", leadsTo="a26_hub", flag="a26_appraised_vault", karma=-4,
     recap="You studied the unlocked vault the way a thief studies a house, noting how easily it would open."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- CONVERGENCE: THE CONVOCATION (the great fork — does NOT reconverge)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_council = {
  id="a26_council", act=26, seq=6, lane=3,
  title="The Convocation",
  branchName="The Sect Fractures",
  branchDesc="In the great debate-hall the sect of Nine Names splits before your eyes — for you, against you, terrified of you. The choice you make now will not be taken back.",
  desc="The decision point — four roads, none of which return.",
  logTitle="The Sect Fractures",
  logText="They convene in the largest debate-hall, and the fracture you have felt all along becomes a thing with faces. On one bench, monks who see in you the answer to nine generations of waiting, who would give you everything to be free of the weight. On another, monks who would rather burn the vault than see an outsider near it. Between them sit the abbots, ancient and silent, and Wei Lan at the room's edge, patient as a held breath. Shan stands at your shoulder. Scholar Yuen will not meet anyone's eyes."..NL..NL.."The eldest abbot rises at last. \"We have argued for nine days and we are no closer. So we give it to you — not because you have earned it, but because you are the only one the dead seem to have addressed. Tell us, then. What becomes of the Sect of Nine Names, and of the door we have not opened?\" The hall goes silent. Whatever you say next, these people will live inside it for the rest of their lives.",
  location="monastery_of_nine_names",
  npc=nil,
  nextStep=nil,
  choices={
    {title="\"Keep your vows. We seek the Third Archive without your lore.\"", desc="HONOR THE MONKS' VOWS — compassion; lose the shortcut", leadsTo="a26_honor_vows", flag="a26_path_honor", karma=18, major=true,
     locksOut={"An Empire Of Knowledge","A Trade Of Two Halves","The Architects' Confession"},
     recap="At the convocation you chose to honor the monks' vows — seeking the Third Archive the hard way, taking nothing they did not freely give."},
    {title="\"This sect joins our house. Wei Lan, it is yours to fold in.\"", desc="ABSORB THE SECT — ambition; end the tradition, gain all", leadsTo="a26_absorb_sect", flag="a26_path_absorb", karma=-22, major=true,
     locksOut={"Honoring The Vows","A Trade Of Two Halves","The Architects' Confession"},
     recap="At the convocation you folded the Sect of Nine Names into your alliance, ending nine generations of independence to seize its whole inheritance."},
    {title="\"We trade. Our Second-Archive halves for your sealed sutras.\"", desc="TRADE LORE FOR LORE — pragmatism; spread the knowledge", leadsTo="a26_trade_lore", flag="a26_path_trade", karma=-6, major=true,
     gate=function(G) return G.flags and (G.flags.a26_trade_unlocked or G.flags.a26_floated_trade or G.flags.a26_leaned_trade) end,
     locksOut={"Honoring The Vows","An Empire Of Knowledge","The Architects' Confession"},
     recap="At the convocation you brokered a trade — the Second Archive's halves for the monks' sutras — spreading the Architects' dangerous key wider than it had ever been."},
    {title="\"The door opens. I will read what they hid — now.\"", desc="OPEN THE FORBIDDEN VAULT — curiosity; break the interdict", leadsTo="a26_open_vault", flag="a26_path_vault", karma=-10, major=true,
     locksOut={"Honoring The Vows","An Empire Of Knowledge","A Trade Of Two Halves"},
     recap="At the convocation you broke the abbots' interdict and ordered the forbidden vault opened, to read what nine generations had refused to."},
  },
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- BRANCH A: HONOR THE VOWS (compassion)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_honor_vows = {
  id="a26_honor_vows", act=26, seq=7, lane=1,
  title="Honoring The Vows",
  branchName="Honoring The Vows",
  branchDesc="You leave the vault sealed and the sect free. They give you no shortcut — only their blessing, and a road made longer by your mercy.",
  desc="You honor the sect's vows and seek the Third Archive the hard way.",
  logTitle="Honoring The Vows",
  logText="You tell them to keep their vows. The hall does not erupt; it exhales. The monks who feared you weep with a relief that shames you a little — they had been so sure you would take everything. The eldest abbot bows so low his forehead nearly meets the stone. \"You could have had it all,\" he says. \"You chose to leave us our small fidelity. We will not forget which kind of person stood here.\""..NL..NL.."Wei Lan says nothing, but her silence has a temperature. You have cost yourself a shortcut to the Third Archive; you walk away with no sutra, no catalogue, nothing but the long way around. Shan walks beside you down the stair, and for once he does not lecture. \"They will pray for you now,\" he says simply. \"Nine generations of them. I am not sure that buys anything. But I am glad to be the kind of expedition that earns it.\" Behind you, the bells breathe, and the vault stays shut, and somewhere a frightened world keeps a secret it was meant to keep.",
  location="monastery_of_nine_names",
  npc=nil,
  nextStep="a26_exit",
  choices={},
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- BRANCH B: ABSORB THE SECT (ambition)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_absorb_sect = {
  id="a26_absorb_sect", act=26, seq=7, lane=0,
  title="The Old Book Closed",
  branchName="An Empire Of Knowledge",
  branchDesc="The Sect of Nine Names becomes a wing of your alliance. You gain its archives and its warriors — and the small, terrible sound of a free thing learning it is no longer free.",
  desc="You fold the sect into your house; the tradition ends.",
  logTitle="An Empire Of Knowledge",
  logText="You give the sect to Wei Lan, and she is gracious in victory, which is worse than gloating. The endowment is announced before the convocation can object — stones, grain, protection from Ironwood. The warrior-monks are renamed allied disciples and take your colors by sundown. The vault's catalogue opens to your scholars; the sutras are yours to read at leisure now, the cipher's second half within reach. You have, in a single afternoon, doubled the Architects' inheritance under your hand."..NL..NL.."The eldest abbot does not weep or curse. He simply takes off the nine-knotted cord that marked his office and lays it on the floor, because there is no longer an office to wear it for. \"We kept faith for nine generations,\" he says, to no one. \"And it ended not with an enemy at the gate but with a friend at the table.\" The young vault-guard will not look at you. Wei Lan's bloc has grown by a mountain and a library, and you are its center now — an empire of knowledge, built on the quiet closing of an old, faithful book. The bells still breathe. They belong to you.",
  location="monastery_of_nine_names",
  npc=nil,
  nextStep="a26_exit",
  choices={},
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- BRANCH C: TRADE LORE FOR LORE (pragmatism)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_trade_lore = {
  id="a26_trade_lore", act=26, seq=7, lane=4,
  title="A Trade Of Two Halves",
  branchName="A Trade Of Two Halves",
  branchDesc="You exchange the Second Archive's fragments for the monks' sealed sutras. The cipher can now be read — by you, by them, and in time by anyone who copies either half.",
  desc="You broker a swap; the dangerous key spreads.",
  logTitle="A Trade Of Two Halves",
  logText="You propose the trade and, to the relief of the monks who feared conquest, the abbots find it bearable — an exchange between equals leaves them their feet, their cord, their cliff. Yuen oversees the copying with the white face of a man handing matches to children. Your Second-Archive halves pass into their library; their sutras pass into yours; and for the first time in nine generations the Architects' split key sits whole, in two places at once."..NL..NL.."\"You understand this cannot be undone,\" Yuen says quietly as the seals are broken. \"They were split so no single keeper could read the whole. Now two keepers can. And a copied page does not care who copies it next.\" He is right, and you both know it; the Third Archive's bearing is in the join, and the join is now legible, and legible things travel. The monks keep their independence and their pride. Wei Lan is irritated to have been denied a conquest but not displeased to see the knowledge loosed. You leave with the sutras and a cold certainty: you have not closed a book or kept one shut. You have made copies — and copies outrun their makers. The bells breathe behind you, indifferent, as the secret begins, very slowly, to spread.",
  location="monastery_of_nine_names",
  npc=nil,
  nextStep="a26_exit",
  choices={},
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- BRANCH D: OPEN THE FORBIDDEN VAULT (curiosity) — two nodes
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_open_vault = {
  id="a26_open_vault", act=26, seq=7, lane=5,
  title="Breaking The Interdict",
  branchName="The Architects' Confession",
  branchDesc="You order the vault opened against the abbots' interdict. The bolts were already drawn; only their will held the door. You break that will, and the door swings.",
  desc="You break the interdict and enter the forbidden vault.",
  logTitle="Breaking The Interdict",
  logText="There is no lock to break, only a discipline, and you break it with a sentence. The young vault-guard steps aside because you have not left her a way to refuse that would not be martyrdom; the eldest abbot turns his back so as not to witness, which is its own kind of weeping. The nine bolts are already drawn. You set your hand to the cold door, beneath the line that begs you not to until you can bear to forgive, and you push."..NL..NL.."It is colder inside than the cliff explains. The forbidden sutras hang on rods, generations of recopied silence, and at the heart of the vault is not a weapon or a map but a single long confession in the Architects' own hand — eleven voices set down across one endless page. Shan reads the first line aloud before he can stop himself, and his voice cracks on it. Whatever the monks feared was in here, it is not power. It is the truth about what the Architects did, and meant, and could not undo.",
  location="forbidden_sutra_vault",
  npc=nil,
  nextStep="a26_vault_confession",
  choices={},
}

S.a26_vault_confession = {
  id="a26_vault_confession", act=26, seq=8, lane=5,
  title="What The Dead Wrote",
  branchName="What The Dead Wrote",
  branchDesc="The vault holds the Architects' confession: not a boast of power, but an admission. You read what nine generations chose not to — and the monastery's trust dies as you do.",
  desc="You read the Architects' confession; the sect's order breaks.",
  logTitle="What The Dead Wrote",
  logText="The confession does not explain how to build a world. It explains why they broke the last one. The Collapse was not an accident of the Threads — it was a choice, eleven Architects deciding that a reality past saving should be ended cleanly so that something kinder could be woven in its place. They wrote down their reasoning, their dissent, the two among them who refused and were overruled, and the one line they recopied onto the door so that whoever inherited the choice would understand the cost: that mercy and murder, at the scale of worlds, wear the same face, and only the dead can tell you which one they meant."..NL..NL.."You have read it. It cannot be unread. The monks who trusted you stand in the cold doorway with the look of people whose church has been opened and found to contain a man's terrible honesty instead of a god. The order of the place — nine generations of the discipline of not-looking — ends in the moment of your looking. Shan closes the book gently, as if it could still be hurt. \"Now we know,\" he says, and it is not triumph. \"Now we are the ones who have to carry it. They warned us. The cost was the trust of everyone who let us in.\" The vault is open. It will never be shut the same way again.",
  location="forbidden_sutra_vault",
  npc=nil,
  nextStep="a26_exit",
  choices={},
}

-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
-- SPINE: EXIT  (routes onward to Act 27)
-- ───────────────────────────────────────────────────────────────────────────────────────────────────────────
S.a26_exit = {
  id="a26_exit", act=26, seq=9, lane=3,
  title="Down From The Mountain",
  branchName="The Bearing Sharpens",
  branchDesc="Whatever you chose, the mountain gave up its piece of the puzzle. The Third Archive's bearing is clearer now — and the cost of clarity is already walking down the stair beside you.",
  desc="Leave the Sect of Nine Names; the road to the Third Archive opens.",
  logTitle="The Bearing Sharpens",
  logText="You descend the stair of a thousand bells with what you came for, or with the deliberate weight of having refused it. The monastery shrinks into cloud above you — fractured, healed, ended, or merely changed, depending on the words you spoke in the hall. Scholar Yuen walks with a new bearing folded against his chest, drawn from the join of two halves of a key however you managed to read it, and his hands have stopped shaking, which somehow troubles you more than when they shook."..NL..NL.."\"South and west,\" he says quietly, when the bells have faded to nothing. \"The Third Archive. The mountain pointed the way. Whatever it costs us to have come here — and it cost us something, I felt it go — we are not lost anymore.\" Shan looks back up the slope one last time, at the breathing bronze, at the people you decided the fate of. Then he turns to the descending road. The Sect of Nine Names is behind you. What the Architects truly intended is still ahead — and closer now than it has ever been.",
  location="monastery_of_nine_names",
  npc=nil,
  nextStep="a27_entry",
  choices={
    {title="Take up the new bearing and march for the Third Archive", desc="onward — the hidden archive at last", leadsTo="a27_entry", flag="a26_to_act27", karma=2,
     recap="You left the mountain with the Third Archive's bearing in hand and turned south and west toward it."},
  },
}

M.STEPS = S
return M
