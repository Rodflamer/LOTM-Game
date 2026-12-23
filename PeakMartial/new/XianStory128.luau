-- XianStory128: Act 28 — The Vault That Hides Itself (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- ============================================================================
-- SPINE ENTRY
-- ============================================================================
S.a28_entry = {
  id="a28_entry", act=28, seq=0, lane=3,
  title="The Place That Is Not",
  branchName="Arrival At The Edge",
  branchDesc="You reach the rumored proximity of the Third Archive and find nothing there — and a camp built to chase the nothing.",
  desc="The hunt arrives at its object, which refuses to be an object.",
  logTitle="A Vault Woven To Flee",
  logText="For weeks the maps disagreed with themselves. Riv would mark the Third Archive at a bend in the salt-flats one morning; by dusk her own marker pointed forty li east, and she had not moved it. The Architects did not bury this work. They taught it to run."..NL..NL.."You stand where every reading converges and find an emptiness so clean it aches — a flatness of pale dust under a colorless sky, no horizon, no shadow that falls true. The Third Archive is here. It is also, by the time your eye finishes crossing the plain, already elsewhere. To look at it is to push it away. The Architects built a thing they wished even themselves to forget, and the wishing took root and learned to walk."..NL..NL.."At the edge of the void stands a camp lashed to sledges, draft-beasts kept perpetually harnessed — a base that never unpacks, because it must move the moment the Archive does. Scholar Yuen meets you between the beasts, an inkboard clutched to his chest. 'Do not name distances aloud,' he says without greeting. 'Do not point. Do not try to memorize the way in — this construct reads attention the way a lamp draws moths, except it flies the other way. The camp moves every nine hours whether we are ready or not.' Behind him, Bai Feng stands very still, both hands pressed flat over her eyes.",
  location="unfixed_expedition_camp",
  nextStep="a28_hub",
}

-- ============================================================================
-- THE HUB — Unfixed Camp
-- ============================================================================
S.a28_hub = {
  id="a28_hub", act=28, seq=1, lane=3,
  title="Unfixed Camp",
  branchName="The Camp That Chases",
  branchDesc="A base lashed to sledges at the shifting edge of the Third Archive. Gather, speak, study, cultivate — then choose how to approach a thing that will not be approached.",
  desc="Hub: provision, speak with Bai Feng, Yuen, and Riv, study the veil — then commit to an approach.",
  isHub=true,
  location="unfixed_expedition_camp",
  nextStep=nil,
  loops={
    {id="a28_loop_watch", title="Stand The Unfocused Watch", desc="Let your gaze go soft over the plain; Qi settles in the not-looking.",
     reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 8, cap) end},
    {id="a28_loop_salvage", title="Pick The Old Camp-Lines", desc="Glean spirit-salt and abandoned cordage from where the camp stood nine hours ago.",
     reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
    {id="a28_loop_copy", title="Copy Yuen's Drift-Charts", desc="Transcribe the camp's migration log; the discipline sharpens the mind.",
     reward="+Qi every 5s", interval=5,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 5, cap) end},
  },
  choices={
    {title="Sit with Bai Feng at the camp's edge", desc="The sensitive who can see what flees — and is unraveling for it.", leadsTo="a28_baifeng_talk", flag="a28_saw_baifeng",
     recap="You went to Bai Feng first, before deciding how she would be used."},
    {title="Press Scholar Yuen on the construct's nature", desc="Understand the not-seeing before you attempt it.", leadsTo="a28_yuen_talk", flag="a28_saw_yuen",
     recap="You questioned Scholar Yuen about how a thing hides itself from its own makers."},
    {title="Walk to the Veil of Unseeing with Riv", desc="The membrane at the camp's edge where the Archive's flight becomes visible as absence.", leadsTo="a28_veil_study", flag="a28_saw_veil",
     recap="You and Riv studied the Veil of Unseeing, the edge where the Archive's evasion can be felt."},
    {title="Provision and steady yourself", desc="Trade for salt-lamps, mend gear, cultivate in the soft watch.", leadsTo="a28_provision", flag="a28_provisioned",
     recap="You took time at the Unfixed Camp to provision and cultivate before committing."},
    {title="Help Hobb with the washing-up", desc="The cook used to draw maps. He's got ninety bowls to do.", leadsTo="a28_hobb", flag="a28_go_hobb"},
    {title="Convene the council and choose how to approach the Vault", desc="Commit to a way in. There may be no returning to undecided ground.", leadsTo="a28_approach_council", flag="a28_left", major=true,
     locksOut={"Outfitting The Chase"},
     recap="You left the indecision of the camp behind and convened the approach council."},
  },
}

-- ============================================================================
-- HUB EXCURSION: Provision
-- ============================================================================
S.a28_provision = {
  id="a28_provision", act=28, seq=2, lane=4,
  title="Salt-Lamps And Cordage",
  branchName="Outfitting The Chase",
  branchDesc="You ready yourself at the camp's quartermaster sledge before the harder choices.",
  desc="Trade, mend, and cultivate; then return to the hub.",
  logTitle="Goods For A Moving House",
  logText="The quartermaster is a woman named Oru who has not slept in a fixed bed in two years and seems calmer for it. She trades salt-lamps that burn without casting a directional shadow — 'so the Archive can't read which way you face by your own light,' she says — and lengths of cordage already greased for the next strike-and-move."..NL..NL.."'Everything here is built to be left behind,' Oru tells you, not sadly. 'You learn to love things you can abandon in nine hours. It is a strange way to live. It is the only way to live this close to a thing that hates being seen.' She presses a salt-lamp into your hands whether you trade for it or not.",
  location="unfixed_expedition_camp",
  choices={
    {title="Cultivate in the soft watch, then return", desc="Settle into the not-looking and gather Qi before deciding.", leadsTo="a28_hub", flag="a28_prov_cultivated",
     recap="You cultivated in the camp's soft watch and returned to the hub."},
    {title="Return to the Unfixed Camp", desc="Back to the hub.", leadsTo="a28_hub", flag="a28_prov_return",
     recap="You finished provisioning and returned to the hub."},
  },
}

-- ============================================================================
-- DIALOGUE: Bai Feng (with gated loop-back follow-up)
-- ============================================================================
S.a28_baifeng_talk = {
  id="a28_baifeng_talk", act=28, seq=2, lane=1,
  title="The One Who Can See It",
  branchName="Bai Feng's Fracture",
  branchDesc="Bai Feng's broken sight may be the only key into the Archive — or the thing that kills her if she uses it.",
  desc="A conversation with Bai Feng about the cost of seeing the unseeable.",
  logTitle="Eyes That Will Not Close",
  logText="Bai Feng does not lower her hands when you sit. Through the gaps between her fingers you can see that her eyes are open, and that they are tracking something that is not where she is facing."..NL..NL.."'I can see it,' she says quietly. 'That is the trouble. Everyone else's gaze slides off — the Architects made certain of that. But my sight broke a long time ago, in the Formation of Eight. It does not slide. It catches. When I look at the Archive it does not flee from me — it flees toward me, into me, like water finding the one crack in a wall.' Her hands tremble. 'Yuen thinks I am the way in. He is right. The part he is too kind to say is that a door is not meant to survive being walked through.'"..NL..NL.."She lowers her hands at last. Her eyes are wet and very steady. 'It is not death, exactly. When I hold the Archive in my sight long enough for you to enter, I become the channel it flees through. Everything it carries crosses me on its way to nowhere. I do not think I would keep my name afterward, or the memory of any of you. And the worst of it — a part of me wants to be the door. A part of me has wanted, since the Threads, to finally not-see anything at all. That frightens me more than the cost does.'",
  location="unfixed_expedition_camp",
  npc="Bai Feng",
  choices={
    {title="'Then you will not be used. We find another way.'", desc="Refuse to spend her — even at the cost of the prize.", leadsTo="a28_baifeng_spared", flag="a28_promise_protect", karma=14,
     recap="You promised Bai Feng she would not be used as a key, whatever it cost the expedition."},
    {title="Ask her once more what she herself truly wants", desc="Re-question Bai Feng before deciding (closes once you have asked).", leadsTo="a28_baifeng_talk", flag="a28_reasked_baifeng",
     gate=function(G) return G.flags and not G.flags.a28_reasked_baifeng end,
     recap="You returned to ask Bai Feng once more what she herself wanted."},
    {title="Say nothing yet; return to the hub to weigh it", desc="Leave undecided — her cost against everyone's.", leadsTo="a28_hub", flag="a28_baifeng_deferred",
     recap="You left Bai Feng without promising, to weigh her cost against everyone's."},
  },
}

S.a28_baifeng_spared = {
  id="a28_baifeng_spared", act=28, seq=4, lane=0,
  title="A Promise Against The Prize",
  branchName="She Will Not Be Spent",
  branchDesc="You have committed to sparing Bai Feng's sight. The slow mortal road is now the only honorable way in — and the Archive may slip away forever.",
  desc="The compassion path opens: spare her, and risk losing the Archive.",
  logTitle="The Cost Of Mercy Is The Prize",
  logText="Bai Feng presses her brow to the back of your hand, once, and then sits straighter than she has in days. 'Then I am a person again instead of a key,' she says. 'Thank you. You should know what you have spent for it.'"..NL..NL.."What you have spent is the certain way in. Without her catching sight, the Archive will keep fleeing, and the camp will keep chasing it across the salt until the beasts founder or the season turns. There is a mortal road — slow, blind, feeling the way by indirection like a man crossing a dark room with his hands — but it may take longer than the world will give you, and the Archive may simply outrun you forever, content to be forgotten."..NL..NL.."You have chosen the person over the door. Now you must find out whether the door can be reached without breaking anyone on its hinge.",
  location="unfixed_expedition_camp",
  choices={
    {title="Commit to the slow mortal road into the Archive", desc="Compassion's path: feel the way in blind, sparing all. Forecloses pinning or stalking it.", leadsTo="a28_slow_road", flag="a28_path_compassion", major=true,
     locksOut={"Force It To Hold", "Track It Like Prey"}, lockFlag="a28_chose_compassion",
     recap="Having spared Bai Feng, you committed to the slow blind mortal road into the Archive."},
    {title="Return to the hub still holding the promise", desc="Keep the vow; decide the approach later.", leadsTo="a28_hub", flag="a28_spared_return",
     recap="You kept your promise to Bai Feng and returned to camp to choose the approach."},
  },
}

-- ============================================================================
-- DIALOGUE: Scholar Yuen
-- ============================================================================
S.a28_yuen_talk = {
  id="a28_yuen_talk", act=28, seq=2, lane=2,
  title="The Logic Of Hiding",
  branchName="Why A Thing Hides From Itself",
  branchDesc="Scholar Yuen lays out the construct's terrible cleverness — and lets slip what he hopes to do with Bai Feng.",
  desc="A conversation with Scholar Yuen about not-seeing and observation.",
  logTitle="Attention As A Force",
  logText="Yuen spreads his drift-charts across a sledge's flat side, weighting the corners with salt-lamps. The lines spiral and double back; the Archive's recorded positions make a shape like a thing trying to outrun its own shadow."..NL..NL.."'Observation is not passive,' he says, almost feverish. 'We pretend the looker takes nothing from the looked-at. The Architects knew better. They wove this construct so that attention — any attention — applies force. To see it is to shove it. The harder you look, the farther it leaps. It is the perfect lock, because the act of trying the key turns the bolt.'"..NL..NL.."He hesitates, and you see him decide to be honest. 'There is one exception. Sight that is already broken does not push — it pulls. Bai Feng. She is, mathematically, the only door. I have not been able to make myself tell her what crossing through a door does to the door.'",
  location="unfixed_expedition_camp",
  npc="Scholar Yuen",
  choices={
    {title="'Could a person learn to not-see? To look without pushing?'", desc="Ask whether the discipline itself can be cultivated.", leadsTo="a28_yuen_notseeing", flag="a28_asked_notseeing", karma=6,
     recap="You asked Yuen whether the Architects' unobservation could be learned and cultivated."},
    {title="'Could enough eyes pin it? Overwhelm the flight?'", desc="Ask whether massed observation could trap it instead.", leadsTo="a28_yuen_pin", flag="a28_asked_pin", karma=-2,
     recap="You asked Yuen whether overwhelming observation could pin the Archive in place."},
    {title="'You will tell her. Or I will. She decides, not your conscience.'", desc="Refuse to let Yuen carry the choice for her.", leadsTo="a28_baifeng_talk", flag="a28_sent_to_baifeng", karma=10,
     recap="You insisted Bai Feng be told the truth and sent yourself to her directly."},
  },
}

S.a28_yuen_notseeing = {
  id="a28_yuen_notseeing", act=28, seq=3, lane=2,
  title="The Discipline Of Unobservation",
  branchName="To Look Without Pushing",
  branchDesc="Yuen describes the Architects' own discipline — a way of perceiving that takes nothing, and why they may have wished to vanish.",
  desc="The curiosity path opens: learn to not-see, as the Architects did.",
  logTitle="What The Makers Practiced",
  logText="'There are fragments,' Yuen says, pulling a brittle leaf of notes from his collar. 'The Architects left a discipline. Not a formation — a way of attending. They called it, as near as it translates, the open hand of the eye. You learn to perceive a thing without closing your attention around it. You let it remain itself. You take nothing by looking.'"..NL..NL.."'It is monstrously hard. It runs against everything a cultivator is taught — we are trained to grasp, to fix, to seize the dao of a thing and hold it. This asks the opposite. And the fragments hint at why the Architects wanted, at the end, to be forgotten.' He swallows. 'They had spent an age seizing reality with their attention. I think they came to believe that to be seen by them was to be diminished. The Third Archive is their apology. They hid it so that even they could no longer reduce it by knowing it.'",
  location="unfixed_expedition_camp",
  npc="Scholar Yuen",
  choices={
    {title="Commit to mastering the not-seeing yourself", desc="Curiosity's path: cultivate unobservation, and glimpse why they wished to vanish. Forecloses forcing it still.", leadsTo="a28_notseeing_path", flag="a28_path_curiosity_yuen", major=true,
     locksOut={"Force It To Hold"}, lockFlag="a28_chose_curiosity",
     gate=function(G) return G.flags and not G.flags.a28_chose_ambition and not G.flags.a28_chose_pragmatism end,
     recap="You committed to learning the Architects' discipline of unobservation yourself."},
    {title="Return to the hub to weigh the disciplines", desc="Take Yuen's fragment back and decide.", leadsTo="a28_hub", flag="a28_notseeing_return",
     recap="You took Yuen's fragment on unobservation back to camp to decide."},
  },
}

S.a28_yuen_pin = {
  id="a28_yuen_pin", act=28, seq=3, lane=4,
  title="A Formation Of Ten Thousand Eyes",
  branchName="To Pin What Flees",
  branchDesc="Yuen reluctantly admits the Archive could be held still by overwhelming observation — and warns that the same force might shatter it.",
  desc="The ambition path opens: build a formation to pin the Vault, risking its ruin.",
  logTitle="The Lock Turned Backward",
  logText="Yuen goes quiet, then answers as a scholar must, against his own fear. 'Yes. In principle. The construct leaps a fixed distance per unit of attention. If you applied attention from every direction at once — a formation of watchers, mirrors, scrying-plates, eyes upon eyes, all converging — it would have nowhere to flee. Every leap would land it inside another stare. You could pin it like an insect on a board.'"..NL..NL.."'But understand what you are doing.' His hands are flat on the chart to stop them shaking. 'You would be applying to a fragile woven thing the exact force it was built, above all else, to escape. We do not know its tolerance. We would be holding a fleeing animal so tightly it might die in the hand. You would have the Third Archive — and you might have only the corpse of it, every secret it carried scattered into the dust the instant it could no longer run.'",
  location="unfixed_expedition_camp",
  npc="Scholar Yuen",
  choices={
    {title="Commit to building the pinning formation", desc="Ambition's path: overwhelm it with observation. May shatter the Archive. Forecloses sparing it gently or not-seeing.", leadsTo="a28_pin_formation", flag="a28_path_ambition_yuen", major=true, karma=-12,
     locksOut={"She Will Not Be Spent", "To Look Without Pushing"}, lockFlag="a28_chose_ambition",
     gate=function(G) return G.flags and not G.flags.a28_chose_compassion and not G.flags.a28_chose_curiosity end,
     recap="You committed to building a formation to pin the Archive by force, risking its destruction."},
    {title="Step back from it; return to the hub", desc="The risk is too naked. Decide later.", leadsTo="a28_hub", flag="a28_pin_return",
     recap="You stepped back from the pinning formation and returned to camp to reconsider."},
  },
}

-- ============================================================================
-- EXCURSION + DIALOGUE (Riv): the Veil of Unseeing
-- ============================================================================
S.a28_veil_study = {
  id="a28_veil_study", act=28, seq=3, lane=3,
  title="The Veil Of Unseeing",
  branchName="The Edge Of The Flight",
  branchDesc="At the camp's edge the Archive's evasion thins reality into a membrane you can almost touch — and Riv reads it like a hunted thing's trail.",
  desc="Study the Veil with Riv; a road toward not-seeing or toward the hunt.",
  logTitle="Where Absence Becomes A Surface",
  logText="Riv walks the Veil's edge the way she reads a game-trail, head tilted, saying little. 'It's a thing that doesn't want to be here,' she says at last. 'I've tracked plenty of those. A deer that knows it's hunted moves like this — never where you put your eye, always at the corner.' She spits into the dust. 'Difference is, a deer gets tired. This thing doesn't.'"..NL..NL.."The Veil itself is hard to hold in mind. Faced directly it is only pale air; let your gaze drift past it and it resolves into a shimmer, a held breath, the exact texture of being looked-away-from. To stand here is to feel the Archive stop flinching, just slightly, whenever your attention opens like an unclenched fist."..NL..NL.."Riv watches you and grunts. 'Two ways I see it. You learn to look at it soft, the way the old ones did — saw what that road did to Bai Feng, so think hard. Or you quit treating it like a riddle and let me treat it like an animal. Things that run, run in a shape. Even smart things.'",
  location="veil_of_unseeing",
  npc="Riv",
  choices={
    {title="Sink into the discipline of not-seeing", desc="Curiosity's path: master unobservation here at the Veil. Forecloses forcing it still.", leadsTo="a28_notseeing_path", flag="a28_path_curiosity_veil", major=true,
     locksOut={"Force It To Hold"}, lockFlag="a28_chose_curiosity",
     gate=function(G) return G.flags and not G.flags.a28_chose_ambition and not G.flags.a28_chose_pragmatism end,
     recap="At the Veil you sank into the discipline of not-seeing, taking the Architects' road."},
    {title="Ask Riv to hunt it like a thing that never tires", desc="Pragmatism's path: let the tracker treat the vault as migrating prey.", leadsTo="a28_track_path", flag="a28_path_pragmatism_veil", major=true,
     locksOut={"To Look Without Pushing", "She Will Not Be Spent"}, lockFlag="a28_chose_pragmatism",
     gate=function(G) return G.flags and not G.flags.a28_chose_curiosity end,
     recap="You asked Riv to hunt the vault as prey, taking the pragmatist's stalking road."},
    {title="Step back to the Unfixed Camp", desc="Return to the hub.", leadsTo="a28_hub", flag="a28_veil_back",
     recap="You stepped back from the Veil and returned to camp."},
  },
}

-- ============================================================================
-- BRANCH A — COMPASSION: the slow mortal road
-- ============================================================================
S.a28_slow_road = {
  id="a28_slow_road", act=28, seq=6, lane=0,
  title="The Blind Crossing",
  branchName="A Slower, Mortal Door",
  branchDesc="Sparing Bai Feng, the company feels its way toward the Archive by indirection — never looking, only inferring — a crossing that may take everything and still fail.",
  desc="Compassion's path: enter blind and slow, sparing everyone, risking the prize.",
  logTitle="Crossing A Dark Room By Touch",
  logText="You go in the way a person crosses an unlit room they half-remember: never looking where you are going, because looking shoves the Archive away, but inferring it from everything around it. Where the dust lies undisturbed too perfectly. Where Riv's salt-lamp throws no shadow at all. Where Bai Feng — eyes bound now in cloth, kept safe, kept whole — says quietly, 'warmer,' or 'colder,' reading not the Archive but the shape of the hole it leaves in the world."..NL..NL.."It is agonizingly slow. Twice the camp must strike and move while you are mid-approach, and you begin again from a new edge. The beasts are gaunt. Yuen's charts are a ruin of crossings-out. But on the ninth day, feeling along a wall you cannot see, your hand finds an edge that does not flinch from you — because you were not looking at it, and so it did not know to flee."..NL..NL.."A door. Mortal-found, by patience instead of sacrifice. Bai Feng, still herself, still named, lets out a breath that is half a sob. 'You did it without me,' she says. 'You did it without spending anyone.'",
  location="shifting_third_archive",
  choices={
    {title="Step through into the Archive that let itself be found", desc="Enter by mercy's patient road.", leadsTo="a28_exit", flag="a28_entered_compassion", karma=10,
     recap="You entered the Third Archive by the slow merciful road, sparing everyone."},
  },
}

-- ============================================================================
-- BRANCH B — AMBITION: the pinning formation (with a mercy fork inside)
-- ============================================================================
S.a28_pin_formation = {
  id="a28_pin_formation", act=28, seq=6, lane=4,
  title="Ten Thousand Watchers",
  branchName="The Vault Pinned",
  branchDesc="You ring the Archive's likeliest position with mirrors, scrying-plates, and watchers until it has nowhere to leap — and feel the woven thing strain against the cage of attention.",
  desc="Ambition's path: force the Archive still by overwhelming observation; it may shatter.",
  logTitle="Held Until It Cannot Run",
  logText="It takes everything the camp has and the better part of a week. Mirrors angled on stakes. Scrying-plates borrowed, bought, and pressed from every cultivator Wei Lan could be persuaded to send. A ring of watchers facing inward, instructed never to blink in unison. You build a net of pure attention, and then you draw it closed."..NL..NL.."The Archive leaps — and lands inside a stare. Leaps again — and lands inside another. You feel the moment it understands it cannot flee, because the whole plain shudders with something that is almost a scream, a fabric pulled taut past any tolerance. Yuen is shouting numbers, his face grey. The pale dust cracks into geometry as the Third Archive, for the first time since the Architects wove it, is forced to hold still and be wholly seen."..NL..NL.."It holds. It is yours, fixed and trembling and yours. And every thread of it is singing under a strain you do not know it can survive. You came to study a thing. You are throttling it into stillness to do so.",
  location="shifting_third_archive",
  choices={
    {title="Hold the formation and enter while it cannot flee", desc="Take the prize, whatever the strain costs it.", leadsTo="a28_exit", flag="a28_entered_ambition", karma=-10, major=true,
     recap="You held the cage of attention and entered the pinned, straining Archive."},
    {title="Ease the formation a fraction — let it breathe", desc="Relent at the last; the watchers soften, and the Archive, given a breath, neither shatters nor flees but seems to choose to stay.", leadsTo="a28_exit", flag="a28_eased_formation", karma=12,
     recap="At the last moment you eased the formation; the Archive stayed of its own accord."},
  },
}

-- ============================================================================
-- BRANCH C — PRAGMATISM: track it like prey (with a mercy fork inside)
-- ============================================================================
S.a28_track_path = {
  id="a28_track_path", act=28, seq=6, lane=5,
  title="Stalking The Migration",
  branchName="Track It Like Prey",
  branchDesc="Riv stops treating the Archive as a riddle and treats it as an animal — reading its flight for pattern, herding it by indirection toward a place of her choosing, at the cost of grinding the company to the bone.",
  desc="Pragmatism's path: stalk the moving vault to exhaustion until it can be cornered.",
  logTitle="It Runs, So We Hunt",
  logText="'Quit calling it a vault,' Riv says, and from that hour she hunts it. She does not look at it — she reads its leavings: the direction the dust settles, the way the cold pools where it passed, the rhythm of its leaps. 'Everything that runs, runs in a shape,' she says. 'Especially smart things — they think they're random and they're not.' She charts the flight as a migration and begins, patiently, to herd it: closing off the easy directions, leaving open only the way she wants it to go."..NL..NL.."It works. It also nearly kills the company. There is no rest in a hunt that does not let its quarry rest; the camp moves and moves and moves, the beasts foundering, Yuen falling asleep on his feet, Bai Feng's bound eyes weeping under the cloth from sensing the thing without being allowed to look. On the eleventh day, exhausted to the marrow, you stand at the throat of a salt-canyon Riv has herded it into, where it has nowhere left to leap but one."..NL..NL.."'There,' Riv says, swaying. 'Cornered. Didn't have to break it and didn't have to break the girl. Just had to outlast the bastard.'",
  location="shifting_third_archive",
  choices={
    {title="Enter the cornered Archive before it recovers", desc="Take it by the hunter's road, on the company's last strength.", leadsTo="a28_exit", flag="a28_entered_pragmatism", karma=2,
     recap="You entered the Archive Riv herded into a corner, on the company's last strength."},
    {title="Call a halt — let the exhausted company rest", desc="Refuse to spend the last of them; rest, and the cornered Archive does something a hunted thing should not — it waits.", leadsTo="a28_exit", flag="a28_entered_halt", karma=10,
     recap="You let the spent company rest, and entered the Archive that chose to wait."},
  },
}

-- ============================================================================
-- BRANCH D — CURIOSITY: master the not-seeing
-- ============================================================================
S.a28_notseeing_path = {
  id="a28_notseeing_path", act=28, seq=6, lane=1,
  title="The Open Hand Of The Eye",
  branchName="Learn To Not-See",
  branchDesc="You take up the Architects' own discipline, cultivating a way of perceiving that grasps nothing — and through it begin to understand why beings of immense sight chose, at the last, to be forgotten.",
  desc="Curiosity's path: master unobservation, gain a profound cultivation, glimpse the makers' grief.",
  logTitle="To Perceive Without Seizing",
  logText="You sit at the Veil and you practice the hardest thing a cultivator can attempt: to look at the Third Archive and take nothing from it. Every instinct of your training screams to grasp — to fix its dao, to seize and hold and know. The discipline asks you to unclench. To let the thing remain wholly itself, undiminished by your knowing of it. Again and again the Archive flees, because again and again you grip without meaning to. Days pass. Yuen feeds you. You barely notice."..NL..NL.."And then, between one breath and the next, your attention opens like a hand that has finally tired of being a fist — and the Archive does not flee. It does not have to. You are looking straight at it and taking nothing, and so there is nothing for it to escape. It hangs before you, perfect and unreduced, and you feel the edge of what the Architects felt: that to be a god of attention is to shrink everything you love by looking at it, and that the only mercy left to such a being is to learn, at last, to set things down. They did not hide this Archive from enemies. They hid it from the violence of their own regard."..NL..NL.."A new cultivation settles into you, quiet as snowfall — the open hand of the eye. You offer it, too, to Bai Feng, whose catching sight has spent years grasping everything it touched; she tries it, and fails, and tries again, and then weeps — not from strain. 'It let go,' she breathes. 'For the first time since the Threads.' And the door stands plainly before you both, because you have finally earned the right to see it by ceasing to take it.",
  location="shifting_third_archive",
  npc="Bai Feng",
  choices={
    {title="Step through with the not-seeing held in you", desc="Enter as the Architects intended, taking nothing.", leadsTo="a28_exit", flag="a28_entered_curiosity", karma=12, major=true,
     recap="You mastered unobservation and entered the Archive without diminishing it."},
  },
}

-- ============================================================================
-- APPROACH COUNCIL — convergence point that fans into the four branches
-- ============================================================================
S.a28_approach_council = {
  id="a28_approach_council", act=28, seq=5, lane=3,
  title="The Approach Council",
  branchName="How To Reach The Unreachable",
  branchDesc="The expedition gathers to commit to a method. Four roads lie open, and they do not lead to the same place — or leave the same people whole.",
  desc="Choose the approach: spare Bai Feng, pin the vault, stalk it, or learn to not-see.",
  logTitle="Four Roads, No Return",
  logText="They gather in the lee of a sledge as the light goes flat and colorless: Yuen with his ruined charts, Riv whetting a knife she does not need, Bai Feng with her hands not quite over her eyes. Whatever you choose now, the others will follow, and some of the roads cannot be walked back."..NL..NL.."'We have argued it to death,' Yuen says. 'It comes to four. We spare Bai Feng and feel our way in blind, and maybe lose the thing forever. We pin it with a forest of eyes and maybe crush it. We let Riv hunt it like a beast and grind ourselves to nothing doing it. Or'— he touches the brittle leaf of Architect-notes— 'we learn to stop seeing, and become a little like the ones who made it.' He looks at you. So do the others. 'It is your hand on the lock. It always has been.'",
  location="unfixed_expedition_camp",
  choices={
    {title="'We spare Bai Feng. We find the slow mortal door.'", desc="Compassion. Go to her and make the promise real.", leadsTo="a28_baifeng_talk", flag="a28_council_compassion", karma=10,
     gate=function(G) return G.flags and not G.flags.a28_chose_ambition and not G.flags.a28_chose_pragmatism and not G.flags.a28_chose_curiosity end,
     recap="At the council you chose to spare Bai Feng and seek the slow mortal door."},
    {title="'We pin it. Build the formation of ten thousand eyes.'", desc="Ambition. Force the vault to hold still.", leadsTo="a28_pin_formation", flag="a28_council_ambition", karma=-12, major=true,
     locksOut={"She Will Not Be Spent", "To Look Without Pushing"}, lockFlag="a28_chose_ambition",
     gate=function(G) return G.flags and not G.flags.a28_chose_compassion and not G.flags.a28_chose_curiosity and not G.flags.a28_chose_pragmatism end,
     recap="At the council you chose to pin the Archive with overwhelming observation."},
    {title="'Riv hunts it. We stalk it like prey to exhaustion.'", desc="Pragmatism. Corner the migrating vault.", leadsTo="a28_track_path", flag="a28_council_pragmatism", major=true,
     locksOut={"To Look Without Pushing", "She Will Not Be Spent"}, lockFlag="a28_chose_pragmatism",
     gate=function(G) return G.flags and not G.flags.a28_chose_compassion and not G.flags.a28_chose_curiosity and not G.flags.a28_chose_ambition end,
     recap="At the council you chose to let Riv hunt the Archive like migrating prey."},
    {title="'We learn to not-see. We become a little like them.'", desc="Curiosity. Master the Architects' discipline.", leadsTo="a28_notseeing_path", flag="a28_council_curiosity", major=true,
     locksOut={"Force It To Hold", "Track It Like Prey"}, lockFlag="a28_chose_curiosity",
     gate=function(G) return G.flags and not G.flags.a28_chose_ambition and not G.flags.a28_chose_pragmatism end,
     recap="At the council you chose to learn the discipline of not-seeing yourself."},
  },
}

-- ============================================================================
-- SPINE EXIT
-- ============================================================================
S.a28_exit = {
  id="a28_exit", act=28, seq=9, lane=3,
  title="Within The Vault That Hid",
  branchName="The Third Archive Opens",
  branchDesc="By whichever road you chose, you stand inside the construct woven to be forgotten — and learn what the Architects could not bear to let even themselves remember.",
  desc="You enter the Third Archive; the act closes and the road runs onward.",
  logTitle="What Was Hidden Even From Its Makers",
  logText="The Third Archive does not open into a hall. It opens into a stillness — the particular stillness of a thing that has spent an age running and is, for the first time, at rest under your regard. However you reached it, the difference is written in what greets you: whether the construct trembles like a creature throttled, or waits like a guest, or simply is, undiminished, because you learned to take nothing from it."..NL..NL.."Within, there are no shelves. There is a single held memory, vast as a sky: the Architects at the very end, eleven beings who had spent reality itself like coin, choosing to weave one last work whose only purpose was to escape their own knowing. Not to be lost to enemies. To be lost to themselves — because they had finally understood that to be seen by a god is to be made smaller, and that the last mercy they could offer the world was to look away. The Third Archive is their abdication. Their apology. The held breath of beings learning, too late, to set things down."..NL..NL.."And folded inside that memory, like a letter left for whoever proved able to find what did not wish to be found, is a bearing — faint, deliberate. Not a map. A direction, toward the last of the works, and toward the question the whole arc has been circling: what, in the end, did the Architects truly intend? You carry it out of the stillness with you. The salt-flats are bright and ordinary again. The road runs on.",
  location="shifting_third_archive",
  nextStep="a29_entry",
  choices={
    {title="Follow the bearing the Archive left toward the last works", desc="Carry what you learned onward into the next expedition.", leadsTo="a29_entry", flag="a28_onward", major=true,
     recap="You left the Third Archive carrying its bearing toward the final works."},
    {title="Rest first, and consolidate what you have become", desc="Return to ongoing cultivation before the last road.", leadsTo="ongoing_cultivation", flag="a28_rest_first",
     recap="You paused to consolidate your cultivation before pursuing the last works."},
  },
}

M.STEPS = S
return M
