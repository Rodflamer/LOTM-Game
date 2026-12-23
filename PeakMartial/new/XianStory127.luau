-- XianStory127: Act 27 — The Mirror of Shuren (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =====================================================================
-- SPINE ENTRY
-- =====================================================================
S.a27_entry = {
  id="a27_entry", act=27, seq=0, lane=3,
  title="The Nine Names",
  branchName="The Monastery Of Nine Names",
  branchDesc="You reach the high monastery where the Architects are said to have left a lesser construct — and where a vault has been kept sealed for longer than the monks can explain.",
  desc="Arrive at the Monastery of Nine Names and descend toward its hidden vault.",
  logTitle="A Door That Was Always Locked",
  logText="The Monastery of Nine Names clings to a shoulder of stone above the cloud-line, its bells silent under frost. Nine doorways front the long hall, and behind the ninth — the one the monks have never opened in living memory — the floor drops away into a stair the mountain itself seems to have grown around a secret."..NL..NL.."The Archivist meets you at the threshold, lantern trembling in the thin air. 'Below us is a resonance-chamber,' she says. 'The Architects built it to hold a voice — any voice, pressed into the rock and kept. The monks called it the Echo Sanctum and forbade themselves the stair. I have read enough of the First Archive to know why now.' She lifts the lantern toward the dark. 'Someone reached it before us. Someone we both knew.'"..NL..NL.."You already feel it: a thread of intent in the stone, faint and stubborn, shaped like an argument never finished. It feels like Shuren.",
  location="monastery_of_nine_names",
  nextStep="a27_descent",
}

S.a27_descent = {
  id="a27_descent", act=27, seq=1, lane=3,
  title="The Long Stair",
  branchName="Descent To The Sanctum",
  branchDesc="The stair carries you down past nine landings, each carved with a single word, into a chamber built to remember.",
  desc="Descend the carved stair into the Echo Sanctum.",
  logTitle="Nine Words, Going Down",
  logText="The stair turns nine times, and at each landing a word is cut into the wall — Mercy. Measure. Mistake. The Archivist reads them aloud as you pass, her voice flattening against the close stone. 'These are not commandments,' she murmurs. 'They are the questions the builders argued over. The chamber below was where they let the argument speak for itself.'"..NL..NL.."Dawei is already there, at the bottom, where the stair opens into a round room of black resonant stone. He has not lit a lamp. He stands with one hand flat against the curved wall as if taking a pulse, and when he turns to you his face is the face of a man who has heard something he cannot un-hear. 'You feel him too,' Dawei says. It is not a question. 'My old master is still speaking. He left himself here, and he has been waiting.'",
  location="echo_sanctum",
  nextStep="a27_first_voice",
}

S.a27_first_voice = {
  id="a27_first_voice", act=27, seq=1, lane=3,
  title="The Recorded Intent",
  branchName="Shuren's Preserved Voice",
  branchDesc="The Echo Sanctum gives back a voice — Shuren's, pressed into stone before vanishing, an intent you can hear and answer.",
  desc="The chamber wakes; Shuren's recorded intent speaks for the first time.",
  logTitle="What Was Left Behind",
  logText="When the Archivist sets her lantern in the chamber's center, the black stone drinks the light and gives back sound. Not a ghost — a recording cut into the resonance of the room, the way a name is cut into a bell so the bell will say it forever when struck."..NL..NL.."'If you are hearing this,' Shuren's voice says — measured, tired, unmistakably alive at the moment it was made — 'then I did not vanish. I went on. I found one of the lesser works, and through it a door, and I chose to walk through rather than turn back to argue with a man who had already won. I do not regret the world you made. I regret only that you made it certain. Certainty is the one mercy the Architects refused themselves, and I have learned why.'"..NL..NL.."The voice pauses, as recordings do not pause — as if the chamber is letting the words settle. Dawei has gone very still. The Archivist whispers, 'It will answer you. The room is built to be argued with. That is its whole purpose.'",
  location="echo_sanctum",
  nextStep="a27_hub",
}

-- =====================================================================
-- HUB — THE ECHO SANCTUM
-- =====================================================================
S.a27_hub = {
  id="a27_hub", act=27, seq=2, lane=3,
  title="The Echo Sanctum",
  branchName="The Echo Sanctum",
  branchDesc="A resonance-chamber where a dead rival still argues. Linger here: cultivate in the standing harmonics, speak with those who came with you, and approach the four things you might do with Shuren's voice.",
  desc="Hub: cultivate, speak with Dawei, Kessen, and Wei Lan, and choose what to do with the recording.",
  logTitle="The Room That Argues Back",
  logText="The Echo Sanctum holds its single dim lantern like a held breath. Shuren's voice waits in the stone, neither pressing nor fading; it will say more only when you press it. Around you your companions arrange themselves at their own distances from the dead man's words."..NL..NL.."Dawei keeps his hand on the wall, listening to a master he thought he had buried. Kessen prowls the curve of the room, restless, scenting power in the unfinished research the voice keeps circling. Wei Lan watches the doorway and the politics behind it — for she has learned, on the road south, exactly whose zealotry was built from Shuren's ruins."..NL..NL.."The resonance here is dense enough to cultivate within; it gathers loose Qi and turns it slowly in the dark. When you are ready, you must decide what Shuren's mirror is for: a wound to heal, a work to seize, a weapon to turn, or a door to pry open with questions.",
  location="echo_sanctum",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a27_loop_resonance", title="Cultivate in the standing harmonics", desc="The chamber's resonance gathers Qi.", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
    {id="a27_loop_shards", title="Gather resonance-shards from the floor", desc="Flaked stone holds a little stored value.", reward="+Spirit Stones every 6s", interval=6,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
  },
  choices={
    {title="Speak with Dawei at the wall", desc="They're hearing Shuren's voice again, for the first time in years", leadsTo="a27_talk_dawei", flag="a27_saw_dawei",
     recap="You sat with Dawei beneath the voice of the master who shaped him."},
    {title="Hear Kessen's restless reading", desc="The hybrid-path arrival scents power in the work", leadsTo="a27_talk_kessen", flag="a27_saw_kessen",
     recap="You let Kessen argue for seizing what Shuren left unfinished."},
    {title="Confer with Wei Lan on Ironwood", desc="What the sect-master learned about the enemy's roots", leadsTo="a27_talk_weilan", flag="a27_saw_weilan",
     recap="Wei Lan showed you that Ironwood's zealotry was grown from a fragment of Shuren's reasoning."},
    {title="Walk to the waystone antechamber", desc="Where Shuren's marker still stands", leadsTo="a27_waystone", flag="a27_saw_waystone",
     recap="You examined Shuren's waystone, the marker left at the door they walked through."},
    {title="Leave the Sanctum and act", desc="Carry your decision out of the mountain", leadsTo="a27_resolution_gate", flag="a27_ready_to_act", major=true, lockFlag="a27_left",
     recap="You stopped deliberating and went to do the thing you had chosen."},
  },
}

-- =====================================================================
-- DIALOGUE: DAWEI
-- =====================================================================
S.a27_talk_dawei = {
  id="a27_talk_dawei", act=27, seq=3, lane=3,
  title="Dawei At The Wall",
  branchName="The Disciple's Divided Heart",
  branchDesc="Dawei must finally choose between the master who shaped him and the one who walked another road. He needs to hear where you stand before he can stand anywhere.",
  desc="A conversation with Dawei beneath Shuren's recorded voice.",
  logTitle="He Left Me A Sentence",
  logText="Dawei does not take his hand from the wall. 'When he turned aside,' he says, 'I told myself he had been wrong, because that was the only way to follow you and still sleep. Now he is in this rock telling me he was not wrong — only too certain — and I do not know which of you to grieve.'"..NL..NL.."He finally looks at you. 'He left a sentence in here, near the end. A location, I think, or the shape of one. I have not been able to make myself listen to all of it. I keep stopping it where he says my name.' His jaw works. 'Tell me plainly. What do you mean to do with him? Because what you do decides what I am.'",
  location="echo_sanctum",
  npc="Dawei",
  nextStep=nil,
  choices={
    {title="'Shuren was right about a lot of it. I should have listened sooner.'", desc="Say that the kinder answer had something in it", leadsTo="a27_dawei_forgive", flag="a27_dawei_told_forgive", karma=10,
     recap="You told Dawei his master had been right about mercy, and you wrong to be so sure."},
    {title="'It isn't finished. I mean to finish it, and go further.'", desc="Claim the legacy for yourself", leadsTo="a27_dawei_claim", flag="a27_dawei_told_claim", karma=-6,
     recap="You told Dawei you would take Shuren's work and go past it, leaving him to choose sides."},
    {title="'Those words are a tool now. I'll use them where they cut deepest.'", desc="Treat the recording as leverage", leadsTo="a27_dawei_pragmatic", flag="a27_dawei_told_pragmatic", karma=-2,
     recap="You told Dawei plainly that you saw his master's voice as a weapon."},
    {title="'I don't know yet. Help me ask.'", desc="Don't decide. Question the voice together", leadsTo="a27_dawei_unsure", flag="a27_dawei_told_unsure", karma=4,
     recap="You admitted you hadn't decided, and asked Dawei to interrogate the recording at your side."},
  },
}

S.a27_dawei_forgive = {
  id="a27_dawei_forgive", act=27, seq=4, lane=4,
  title="Something Unclenches",
  branchName="A Wound Begins To Close",
  branchDesc="Dawei hears you concede his master's worth, and the loyalty he has been splitting in two begins, painfully, to become whole.",
  desc="Dawei responds to your willingness to honor Shuren.",
  logTitle="Then I Can Stop Choosing",
  logText="Something goes out of Dawei's shoulders — not relief exactly, but the end of a long bracing. 'Then I can stop choosing which of you to betray,' he says quietly. 'You don't know what you're giving me.'"..NL..NL.."He takes his hand from the wall at last. 'If you mean it — if you can stand in front of this room and say he was not a fool — then I will follow you the rest of the way to the last archive, and I will do it whole, not as a man hedging against the day you turn out to be him.' He almost smiles. 'Go and tell the room. Not me. It has waited longer.'",
  location="echo_sanctum",
  npc="Dawei",
  nextStep=nil,
  choices={
    {title="Return to the Sanctum", desc="Carry this back to the chamber's heart", leadsTo="a27_hub", flag="a27_dawei_forgive_done",
     recap="You left Dawei lighter than you found him and returned to the Sanctum."},
    {title="Go now to forgive Shuren's path", desc="Speak it to the recording itself", leadsTo="a27_forgive", flag="a27_to_forgive_via_dawei",
     recap="You went straight to the voice to concede that Shuren's mercy had been right."},
  },
}

S.a27_dawei_claim = {
  id="a27_dawei_claim", act=27, seq=4, lane=2,
  title="The Cost Named Aloud",
  branchName="Loyalty Or Exile",
  branchDesc="Told you mean to seize and surpass his master's work, Dawei names the price of standing with you — and asks whether you will pay it honestly.",
  desc="Dawei reckons with your ambition to claim Shuren's research.",
  logTitle="Then You Are Asking Me To Bury Him Twice",
  logText="Dawei's hand closes against the stone. 'Then you are asking me to bury him twice,' he says, low. 'Once when he turned aside, and once when you take the only thing of him that's left and put your name on it.' He is not shouting. That is worse."..NL..NL.."'I won't pretend I don't understand the hunger,' he goes on. 'He had it too. It's how the Architects catch you — they leave power lying around and let you decide you've earned it.' He studies you. 'I can follow a thief who admits he's stealing. I cannot follow a man who tells himself it's an inheritance. So when you take it, take it with your eyes open. Or send me away now, while I still respect you.'",
  location="echo_sanctum",
  npc="Dawei",
  nextStep=nil,
  choices={
    {title="'Eyes open. I'm taking it, and it's theft.'", desc="Keep Dawei by being honest about ambition", leadsTo="a27_claim", flag="a27_claim_honest", karma=-4,
     recap="You owned the theft to Dawei's face, and he stayed — a thief's honest disciple."},
    {title="'It's my inheritance now. Follow or don't.'", desc="Drive Dawei toward exile", leadsTo="a27_dawei_exile", flag="a27_claim_proud", karma=-12, major=true,
     locksOut={"A Wound Begins To Close"},
     recap="You called it an inheritance, and Dawei chose exile over a lie."},
    {title="Step back from the wall and reconsider", desc="Return to the Sanctum undecided", leadsTo="a27_hub", flag="a27_claim_paused",
     recap="You stepped back from the choice and returned to the Sanctum to think."},
  },
}

S.a27_dawei_exile = {
  id="a27_dawei_exile", act=27, seq=5, lane=1,
  title="The Empty Landing",
  branchName="Dawei Departs",
  branchDesc="Rather than follow a man who lies to himself, Dawei climbs the nine-word stair and is gone. The work is yours; the witness who would have kept you honest is not.",
  desc="Dawei leaves the expedition rather than endorse a comfortable lie.",
  logTitle="He Took The Stair",
  logText="Dawei does not argue further. He inclines his head, the way a disciple bows to a master one last time, and walks to the stair. 'When it costs you more than you meant to spend,' he says without turning, 'remember I told you it would. That's the only loyalty I have left to give.'"..NL..NL.."His footsteps climb past the nine words — Mercy, Measure, Mistake — and do not stop. The Archivist watches him go and says nothing; Kessen, by the wall, watches you instead, and there is something like approval in it that you do not enjoy. The Sanctum feels larger and worse for being emptier.",
  location="echo_sanctum",
  nextStep=nil,
  choices={
    {title="Take Shuren's work alone", desc="Go on and claim the research without Dawei", leadsTo="a27_claim", flag="a27_claim_alone",
     recap="With Dawei gone, you went to seize Shuren's work alone."},
    {title="Return to the Sanctum's heart", desc="Sit with what you traded away", leadsTo="a27_hub", flag="a27_exile_lingered",
     recap="You returned to the Sanctum, the cost of Dawei's exile sitting in your chest."},
  },
}

S.a27_dawei_pragmatic = {
  id="a27_dawei_pragmatic", act=27, seq=4, lane=4,
  title="A Tool, He Says",
  branchName="The Honest Cruelty",
  branchDesc="You tell Dawei outright that his master's voice is a weapon. He does not flinch — and offers, coldly, to help you aim it, if it ends Ironwood.",
  desc="Dawei reacts to your intent to weaponize the recording.",
  logTitle="He Would Have Hated It. Do It Anyway.",
  logText="Dawei is quiet for a long moment. 'A tool,' he repeats. 'He would have hated that. He spent his whole turning-aside trying not to be used.' Then, surprising you: 'And Ironwood used him anyway. Took half a thought of his and grew a knife from it.'"..NL..NL.."He nods slowly, as if settling a debt. 'If your blade is pointed at the people who made my master into their excuse, then I will hold the words steady while you swing. I won't call it honoring him. I'll call it correcting them.' His eyes are hard. 'Just don't lie to me that it's kindness. I've had enough men in my life who needed their cruelty to be kind.'",
  location="echo_sanctum",
  npc="Dawei",
  nextStep=nil,
  choices={
    {title="'It isn't kindness. It's a clean cut. Help me aim.'", desc="Recruit Dawei to the pragmatic stroke", leadsTo="a27_weaponize", flag="a27_to_weaponize_via_dawei", karma=-3,
     recap="You agreed it was no kindness, and Dawei steadied the dead man's words to strike Ironwood."},
    {title="Return to the Sanctum to decide the target", desc="Carry the plan back to the chamber", leadsTo="a27_hub", flag="a27_pragmatic_paused",
     recap="You returned to the Sanctum to be sure where the cut should fall."},
  },
}

S.a27_dawei_unsure = {
  id="a27_dawei_unsure", act=27, seq=4, lane=2,
  title="Then We Ask Together",
  branchName="Ask Him With Me",
  branchDesc="You admit you have not decided, and ask Dawei to question the recording at your side. He agrees — and warns you the room gives back more than comfort.",
  desc="Dawei agrees to help you interrogate Shuren's voice.",
  logTitle="He Built This To Be Argued With",
  logText="The admission seems to cost you nothing and gain you everything: Dawei looks at you as though seeing a person rather than a verdict. 'Good,' he says. 'He built this to be argued with. He always trusted a question more than an answer.'"..NL..NL.."'But understand what you're doing,' he warns. 'The room will answer past what he meant to leave. Press it hard enough and it will give up the location he was hiding even from himself — the third one, the hidden archive. He did not want that found by anyone certain enough to misuse it.' Dawei exhales. 'If we ask, we ask knowing he would rather we didn't. Are you willing to take what a dead man tried to keep?'",
  location="echo_sanctum",
  npc="Dawei",
  nextStep=nil,
  choices={
    {title="'Yes. Let's interrogate the recording.'", desc="Begin questioning the voice for the Third Archive", leadsTo="a27_interrogate", flag="a27_to_interrogate_via_dawei", karma=0,
     recap="With Dawei beside you, you set about prying the Third Archive's location from Shuren's voice."},
    {title="'Not yet. Let me hear the others first.'", desc="Return to the Sanctum to consult the rest", leadsTo="a27_hub", flag="a27_unsure_paused",
     recap="You held off, returning to the Sanctum to weigh the others' counsel."},
  },
}

-- =====================================================================
-- DIALOGUE: KESSEN
-- =====================================================================
S.a27_talk_kessen = {
  id="a27_talk_kessen", act=27, seq=3, lane=2,
  title="Kessen Prowls The Curve",
  branchName="The Restless Reading",
  branchDesc="Kessen, hybrid-path and hungry, reads the chamber the way a predator reads a wounded thing — for the opening. He argues for taking everything Shuren left and asking forgiveness never.",
  desc="A conversation with Kessen about seizing Shuren's unfinished work.",
  logTitle="A Dead Man's Half-Built Power",
  logText="Kessen does not sit. He moves along the curved wall with a hand trailing the stone, head tilted, as if the chamber were an animal he could feel breathing. 'You hear an old grief,' he says. 'I hear a half-built engine. Whatever construct your rival walked through, he was mid-thought when he left. Mid-formation. That research is just lying here in the resonance for anyone with the nerve to pull it out.'"..NL..NL.."He stops, restless eyes on you. 'I came to this world with nothing but a path nobody wanted me on. I know the smell of power that's been left unguarded because the dead are sentimental about it. Take it. Finish what he couldn't. Let the monk and the disciple mourn — mourning never moved a realm.'",
  location="echo_sanctum",
  npc="Kessen",
  nextStep=nil,
  choices={
    {title="'You're right. There's power here unspent. I'll take it.'", desc="Side with Kessen's ambition", leadsTo="a27_kessen_eager", flag="a27_kessen_yes", karma=-6,
     recap="You agreed with Kessen: Shuren's half-built work was power left unguarded, and you would take it."},
    {title="'Power isn't the only thing he left. I won't strip a grave.'", desc="Refuse the purely acquisitive read", leadsTo="a27_kessen_rebuked", flag="a27_kessen_no", karma=8,
     recap="You refused Kessen's appetite, telling him you would not strip a grave for an engine."},
    {title="'There may be a use for it that isn't greed. Against Ironwood.'", desc="Redirect his hunger toward the enemy", leadsTo="a27_kessen_redirect", flag="a27_kessen_redirect", karma=-1,
     recap="You turned Kessen's hunger outward, toward Ironwood rather than toward yourself."},
  },
}

S.a27_kessen_eager = {
  id="a27_kessen_eager", act=27, seq=4, lane=1,
  title="He Bares His Teeth",
  branchName="Kessen Approves",
  branchDesc="Kessen grins, all hunger and relief, and tells you how to draw the research out of the stone — the price being that you become, a little, the thing your rival feared.",
  desc="Kessen endorses claiming the work and tells you how.",
  logTitle="Now You Sound Like Someone Worth Following",
  logText="Kessen's grin is sudden and sharp. 'Now you sound like someone worth following,' he says. 'The recording isn't just a voice — it's keyed to his unfinished formation. Argue with it, agree with it, doesn't matter; make it run its reasoning to the end and the construct-logic spills out with it. You'll hold what he held, and more, because you'll know how it broke him.'"..NL..NL.."He steps back, satisfied. 'The disciple won't like it. He's still half his master's man. But you're not building this for him.' He watches you with frank, restless approval. 'Go take it.'",
  location="echo_sanctum",
  npc="Kessen",
  nextStep=nil,
  choices={
    {title="Go and claim Shuren's unfinished work", desc="Pull the research from the resonance", leadsTo="a27_claim", flag="a27_to_claim_via_kessen",
     recap="Kessen showed you how, and you went to draw Shuren's unfinished work out of the stone."},
    {title="Return to the Sanctum first", desc="Settle matters with the others", leadsTo="a27_hub", flag="a27_kessen_eager_paused",
     recap="You returned to the Sanctum before taking what Kessen urged you to seize."},
  },
}

S.a27_kessen_rebuked = {
  id="a27_kessen_rebuked", act=27, seq=4, lane=1,
  title="A Grave Is Not A Mine",
  branchName="The Refused Appetite",
  branchDesc="You name Kessen's hunger for what it is. He does not apologize — but something in him, the part that came here with nothing, hears you.",
  desc="Kessen reacts to being refused.",
  logTitle="Then Tell Me Why You Came",
  logText="Kessen's jaw tightens. 'A grave,' he says flatly. 'You think I haven't robbed graves? I survived on what the dead were too proud to use.' But he stops his prowling. 'Fine. You won't strip it. Then tell me why you came down a forbidden stair to listen to a man you beat.'"..NL..NL.."When you don't answer at once, he almost laughs. 'You don't know either. At least I'm honest about my hunger.' He leans against the cold wall, restless energy banked but not gone. 'I'll stay. But if mercy is all that's down here, don't be surprised when it can't fight what's coming.'",
  location="echo_sanctum",
  npc="Kessen",
  nextStep=nil,
  choices={
    {title="Return to the Sanctum", desc="Leave Kessen to his banked hunger", leadsTo="a27_hub", flag="a27_kessen_rebuked_done",
     recap="You left Kessen unconvinced but staying, and returned to the Sanctum."},
  },
}

S.a27_kessen_redirect = {
  id="a27_kessen_redirect", act=27, seq=4, lane=4,
  title="Point It Outward",
  branchName="Hunger With A Target",
  branchDesc="You turn Kessen's appetite toward Ironwood. He likes the shape of it — a use for the dead man's words that ends with an enemy split, not merely a vault robbed.",
  desc="Kessen warms to using the recording against Ironwood.",
  logTitle="A Knife Has To Point Somewhere",
  logText="Kessen considers it, head tilted. 'Against Ironwood,' he says, tasting it. 'They built their faith on a piece of him. So we play them the whole of him, and watch the faith crack.' His restlessness focuses to a point. 'That's not mourning. That's not even greed. That's using the only weapon a dead man can still be.'"..NL..NL.."He nods, slow. 'I can work with that. A knife has to point somewhere. Better at the people who'd burn us than at our own reflection.'",
  location="echo_sanctum",
  npc="Kessen",
  nextStep=nil,
  choices={
    {title="Go and turn the message against Ironwood", desc="Take the pragmatic stroke", leadsTo="a27_weaponize", flag="a27_to_weaponize_via_kessen",
     recap="You and Kessen resolved to aim Shuren's whole voice at Ironwood's borrowed faith."},
    {title="Return to the Sanctum to confirm with Wei Lan", desc="The politics need her hand", leadsTo="a27_hub", flag="a27_redirect_paused",
     recap="You returned to the Sanctum to set the stroke with Wei Lan's knowledge."},
  },
}

-- =====================================================================
-- DIALOGUE-ADJACENT: WEI LAN
-- =====================================================================
S.a27_talk_weilan = {
  id="a27_talk_weilan", act=27, seq=3, lane=4,
  title="Wei Lan At The Door",
  branchName="The Root Of Ironwood",
  branchDesc="Wei Lan reveals what she pieced together on the road: Ironwood's whole creed is a fragment of Shuren's reasoning, torn loose and hardened into zealotry. The full recording could shatter it.",
  desc="Wei Lan explains how Ironwood corrupted Shuren's reasoning.",
  logTitle="They Quote A Man They Never Met",
  logText="Wei Lan stands near the stair-mouth where she can watch both the room and the way out — habit, in a woman who has survived three sects. 'I have been listening to that voice the way I listen to envoys,' she says. 'For the seams. And I have heard the Ironwood creed enough times to know its bones. They are the same bones.'"..NL..NL.."She turns to you. 'Ironwood preaches that the world must be made certain — sealed, finished, beyond change — or it will Collapse again. They think they quote scripture. They quote half a sentence of your rival's, torn off before the part where he doubts himself. They took his fear and threw away his mercy, and called the wreckage faith.' Her eyes are very steady. 'If the others heard the whole of him — the doubt, the turning-aside — some of them would break from the rest. You could split Ironwood with a dead man's second thoughts.'",
  location="echo_sanctum",
  npc="Wei Lan",
  nextStep=nil,
  choices={
    {title="'Then we play them the whole man. Split them.'", desc="Commit to the pragmatic stroke", leadsTo="a27_weilan_scheme", flag="a27_weilan_scheme", karma=-2,
     recap="You and Wei Lan resolved to break Ironwood with the full, doubting recording of Shuren."},
    {title="'Using his doubt as a weapon dishonors it. There must be another way.'", desc="Resist weaponizing the recording", leadsTo="a27_weilan_scruple", flag="a27_weilan_scruple", karma=7,
     recap="You balked at weaponizing Shuren's doubt, and Wei Lan made you defend the scruple."},
    {title="'First I need to know where he went. The archive he hid.'", desc="Prioritize the Third Archive's location", leadsTo="a27_weilan_archive", flag="a27_weilan_archive", karma=1,
     recap="You told Wei Lan the hidden archive mattered more than the enemy, for now."},
  },
}

S.a27_weilan_scheme = {
  id="a27_weilan_scheme", act=27, seq=4, lane=5,
  title="A Cold Clean Plan",
  branchName="The Wedge Is Cut",
  branchDesc="Wei Lan lays out how to carry the recording's truth into Ironwood's own ranks. It is elegant, and it is ruthless, and it will work.",
  desc="Wei Lan details the plan to split Ironwood.",
  logTitle="Doubt Is Contagious If You Aim It",
  logText="Wei Lan's plan is laid out the way a formation-master lays threads. 'We do not argue with their leaders — leaders cannot afford doubt. We reach the ones who joined for fear, not power. We let them hear him turn aside. We let them hear that the man whose certainty they worship died choosing uncertainty.' Her voice is even, almost gentle, which is somehow worse. 'Doubt is contagious if you aim it. Half their faithful will not be able to un-hear it.'"..NL..NL.."She studies you for hesitation and, finding the right amount, nods. 'It is a cruelty. I will not insult you by pretending otherwise. But it spends a dead man's words instead of our living friends' blood, and that is the trade I will make every time.'",
  location="echo_sanctum",
  npc="Wei Lan",
  nextStep=nil,
  choices={
    {title="Go and turn the message against Ironwood", desc="Enact the wedge", leadsTo="a27_weaponize", flag="a27_to_weaponize_via_weilan",
     recap="You took Wei Lan's cold plan to the voice and prepared to split Ironwood with it."},
    {title="Return to the Sanctum to weigh it", desc="Carry the plan back to the chamber", leadsTo="a27_hub", flag="a27_scheme_paused",
     recap="You returned to the Sanctum to be certain the cruelty was worth its yield."},
  },
}

S.a27_weilan_scruple = {
  id="a27_weilan_scruple", act=27, seq=4, lane=5,
  title="The Politician's Patience",
  branchName="A Scruple, Defended",
  branchDesc="Wei Lan does not mock your reluctance — she tests it. If you will not weaponize the dead, she asks, what will you do with the living enemy still marching toward you?",
  desc="Wei Lan probes your refusal to weaponize the recording.",
  logTitle="Mercy Is A Choice You Pay For Later",
  logText="Wei Lan does not argue. She inclines her head, the way she might to a rival whose position she respects. 'A scruple,' she says. 'Good. A leader with no scruples is just a faster kind of disaster.' Then, sharper: 'But Ironwood will not return your courtesy. They are coming whether you spend his doubt or not. If you keep your hands clean here, you keep them clean for a fight that will be bloodier.'"..NL..NL.."She lets that sit. 'I will follow either choice. But choose it knowing the price is not refunded. Mercy is a thing you pay for later, in coin you did not expect.'",
  location="echo_sanctum",
  npc="Wei Lan",
  nextStep=nil,
  choices={
    {title="'Then I'll pay it later. I won't strip his doubt for a wedge.'", desc="Hold to the merciful line; lean toward forgiveness", leadsTo="a27_forgive", flag="a27_to_forgive_via_weilan", karma=9,
     locksOut={"The Wedge Is Cut"},
     recap="You refused the wedge for good, choosing to honor Shuren's doubt rather than spend it."},
    {title="Return to the Sanctum, still uncertain", desc="Keep the question open", leadsTo="a27_hub", flag="a27_scruple_paused",
     recap="You returned to the Sanctum with the scruple intact but the path undecided."},
  },
}

S.a27_weilan_archive = {
  id="a27_weilan_archive", act=27, seq=4, lane=5,
  title="First The Door He Hid",
  branchName="Priorities Of A Survivor",
  branchDesc="Wei Lan agrees the hidden archive outranks the enemy — a sect-master knows that ground taken is worth more than a rival shamed. She points you back to the recording, to question it.",
  desc="Wei Lan endorses pursuing the Third Archive first.",
  logTitle="Take The Ground Before The Grudge",
  logText="Wei Lan's mouth twitches toward approval. 'A survivor's order of operations,' she says. 'The grudge will keep. The hidden archive will not — not if Ironwood finds it first, or if your rival's voice fades from this stone before we wring the location from it.'"..NL..NL.."She gestures at the dark heart of the chamber. 'Go and question it, then. The room was built to be argued with. Argue well, and it gives up more than its maker intended. Take the ground before you settle the grudge — I have lost more wars to vengeance than to retreat.'",
  location="echo_sanctum",
  npc="Wei Lan",
  nextStep=nil,
  choices={
    {title="Go and interrogate the recording", desc="Press the voice for the Third Archive", leadsTo="a27_interrogate", flag="a27_to_interrogate_via_weilan",
     recap="On Wei Lan's counsel you went to wring the hidden archive's location from the voice."},
    {title="Return to the Sanctum first", desc="Consult the others before questioning", leadsTo="a27_hub", flag="a27_weilan_archive_paused",
     recap="You returned to the Sanctum to gather counsel before interrogating the voice."},
  },
}

-- =====================================================================
-- EXCURSION: SHUREN'S WAYSTONE
-- =====================================================================
S.a27_waystone = {
  id="a27_waystone", act=27, seq=3, lane=1,
  title="Shuren's Waystone",
  branchName="The Marker At The Door",
  branchDesc="In an antechamber off the Sanctum stands the waystone Shuren left at the threshold they walked through — a stone marker, half-instruction and half-confession, for whoever followed.",
  desc="Examine the waystone Shuren left at the door they walked through.",
  logTitle="For Whoever Comes After",
  logText="A low side-passage opens onto a smaller chamber, and there stands the waystone: a plain shaft of grey rock, set by hand, the way travelers mark a fork in a road so the next soul will not be lost. Shuren carved it before stepping through whatever door the lesser construct had opened."..NL..NL.."The carving is spare. 'I go to see whether the builders meant mercy or merely a longer leash. If you are reading this, you survived the world you chose, and I am glad — gladder than I expected to be. The door behind this stone does not open the way I came. The way on lies elsewhere, in the work I could not finish. I have hidden it well. Find it only if you can be less certain than I was.' Below, smaller, almost private: 'Dawei — if it is you — I was not angry. Be braver than loyal.'"..NL..NL.."The waystone hums faintly when you lay a hand on it, tuned to the same resonance as the chamber behind you. It remembers being spoken to.",
  location="shurens_waystone",
  nextStep=nil,
  choices={
    {title="Press the waystone for the way on (re-question it)", desc="It answers only so far before pointing back to the recording", leadsTo="a27_waystone_press", flag="a27_pressed_waystone",
     recap="You pressed the waystone, which only pointed you back toward the recording itself."},
    {title="Bring Dawei their message", desc="It wasn't meant for anyone else", leadsTo="a27_hub", flag="a27_carried_message",
     recap="You resolved to carry Shuren's private words back to Dawei."},
    {title="Return to the Sanctum", desc="Leave the antechamber", leadsTo="a27_hub", flag="a27_left_waystone",
     recap="You left the waystone and returned to the Sanctum."},
  },
}

S.a27_waystone_press = {
  id="a27_waystone_press", act=27, seq=4, lane=0,
  title="The Stone's Limit",
  branchName="It Points You Inward",
  branchDesc="The waystone gives only a fragment — a direction, not a destination — and insists the rest was left in the chamber's deeper voice. To learn more, you must argue with the recording.",
  desc="The waystone yields only part of the way; the rest is in the recording.",
  logTitle="The Rest He Kept In The Voice",
  logText="You press your will into the stone and it answers, grudging, the way Shuren himself once answered — a fragment, a bearing, a sense of distance southward and deeper than any kingdom you have crossed. Then it goes quiet, as if it has said the part it could bear to say plainly."..NL..NL.."The meaning is clear enough: the waystone is only the marker. The map was kept where Shuren felt safest hiding it — inside the argument, inside the recording, where only someone willing to debate a dead man could pry it loose. The stone, having pointed, points you back the way you came.",
  location="shurens_waystone",
  nextStep=nil,
  choices={
    {title="Go interrogate the recording for the rest", desc="Take the fragment back to the voice", leadsTo="a27_interrogate", flag="a27_to_interrogate_via_waystone",
     recap="The waystone's fragment sent you to interrogate the recording for the whole map."},
    {title="Press the waystone again", desc="Re-read the marker once more", leadsTo="a27_waystone", flag="a27_waystone_reread",
     gate=function(G) return G.flags and not G.flags.a27_to_interrogate_via_waystone end,
     recap="You returned to the waystone to read its carving once more."},
    {title="Return to the Sanctum", desc="Leave the antechamber", leadsTo="a27_hub", flag="a27_waystone_press_back",
     recap="You left the waystone antechamber and returned to the Sanctum."},
  },
}

-- =====================================================================
-- BRANCH A — FORGIVE (compassion)
-- =====================================================================
S.a27_forgive = {
  id="a27_forgive", act=27, seq=6, lane=5,
  title="Forgive Shuren's Path",
  branchName="Forgive Shuren's Path",
  branchDesc="You stand before the recording and concede that the rival's mercy held truth — that your certainty may have been the error. You heal an old wound, welcome Dawei whole, and let the cost be your own pride.",
  desc="You concede Shuren's mercy had truth, healing the wound and welcoming Dawei.",
  logTitle="You Were Not Wrong, Only Sure",
  logText="You step to the center of the chamber, where the resonance is thickest, and you speak to the voice as if to the man. 'You were not wrong,' you tell it. 'You were only sure I was. And I was sure you were. We made certainty into a quarrel, and the world had to live in the answer.' The room takes your words and holds them, the way it holds his. 'I made it certain because I was afraid of a world that could break again. You tried to leave it merciful enough to bend. I think now you saw something I refused to.'"..NL..NL.."Whether the recording can hear or not, something releases — in the stone, or only in you. Dawei comes to stand beside you. 'He left a sentence I could never finish hearing,' he says. 'Will you hear it with me?' And when the voice gives up its last words — gentle, doubting, glad — Dawei does not stop it at his name. He lets it run to the end."..NL..NL.."The wound between two visions does not vanish. But it closes enough to walk on. You have conceded that your choice may have been wrong, and the world feels neither safer nor sorrier for it — only truer.",
  location="echo_sanctum",
  nextStep=nil,
  choices={
    {title="Welcome Dawei fully, and turn toward the last hunt", desc="A reconciled company leaves the mountain", leadsTo="a27_exit", flag="a27_forgave", karma=14, major=true,
     locksOut={"Claim Shuren's Unfinished Work","Use The Message Against Ironwood"},
     recap="You forgave Shuren's path, welcomed Dawei whole, and led a reconciled company onward."},
    {title="Sit a while longer with the closing wound", desc="Return to the Sanctum before leaving", leadsTo="a27_hub", flag="a27_forgive_linger",
     gate=function(G) return G.flags and not G.flags.a27_left end,
     recap="You lingered in the Sanctum with the wound newly closed before moving on."},
  },
}

-- =====================================================================
-- BRANCH B — CLAIM (ambition)
-- =====================================================================
S.a27_claim = {
  id="a27_claim", act=27, seq=6, lane=1,
  title="Claim Shuren's Unfinished Work",
  branchName="Claim Shuren's Unfinished Work",
  branchDesc="You draw the rival's unfinished construct-research out of the resonance and make it yours — surpassing them in a stroke, gaining power and finality, and forcing every companion to see exactly what you are willing to become.",
  desc="You seize Shuren's construct-research to surpass them outright.",
  logTitle="What He Could Not Finish, You Will",
  logText="You set both hands to the black stone and make the recording run — not to mourn it, but to mine it. You agree where agreeing makes it speak, you press where pressing makes it spill, and you drive Shuren's reasoning to the end he never reached aloud. The construct-logic comes loose in a flood: the formation he was building when he walked away, the half-solved geometry of a mercy he could not make hold."..NL..NL.."It pours into you cold and vast. You feel your understanding leap — realms of formation-craft folding open, the unfinished work finishing itself against the whetstone of your will. You hold now what your rival held, and you know the place where it broke him, and you intend not to break there. It is power, and it is finality: there will be no second voice arguing in this stone after you. You have surpassed Shuren by consuming the argument whole."..NL..NL.."The Archivist watches with something between awe and grief. And you understand that you have crossed a line your rival drew and could not himself cross — and that whoever still follows you now follows the thing you have become.",
  location="echo_sanctum",
  nextStep=nil,
  choices={
    {title="Carry the finished work toward the last hunt", desc="Power in hand, the company tested", leadsTo="a27_exit", flag="a27_claimed", karma=-10, major=true,
     locksOut={"Forgive Shuren's Path","Use The Message Against Ironwood"},
     recap="You claimed and finished Shuren's work, surpassing the rival and carrying that power onward."},
    {title="Test the new understanding in the harmonics", desc="Return to the Sanctum to refine it", leadsTo="a27_hub", flag="a27_claim_linger",
     gate=function(G) return G.flags and not G.flags.a27_left end,
     recap="You returned to the Sanctum to refine the formation-craft you had seized."},
  },
}

-- =====================================================================
-- BRANCH C — WEAPONIZE (pragmatism)
-- =====================================================================
S.a27_weaponize = {
  id="a27_weaponize", act=27, seq=6, lane=5,
  title="Use The Message Against Ironwood",
  branchName="Use The Message Against Ironwood",
  branchDesc="You take a faithful copy of the recording — the whole man, doubt and turning-aside included — and aim it at Ironwood's borrowed creed. A cold stroke that splits the enemy sect by weaponizing a dead rival's second thoughts.",
  desc="You weaponize the full recording to fracture Ironwood from within.",
  logTitle="Play Them The Whole Of Him",
  logText="You and the Archivist work the resonance like a copyist works gold leaf, lifting the recording whole — not the slogan Ironwood cut from it, but the entire man: the fear, yes, but also the doubt, the turning-aside, the final gladness that the world went on without his certainty. You will carry this into the ears of the faithful who joined Ironwood afraid, and you will let them hear that the prophet of certainty died choosing uncertainty."..NL..NL.."'It will break them,' Wei Lan says quietly, and she is right. Faith built on half a sentence cannot survive the other half. The ones who came for power will stay; the ones who came for fear will not be able to un-hear a frightened man admitting he was wrong. You have made a dead rival's second thoughts into a wedge, and driven it into the only seam an enemy of zealots ever has."..NL..NL.."It is bloodless and it is merciless, both at once. Somewhere south, Ironwood will begin to argue with itself, and an army that argues is an army you do not have to fight whole. You feel the cold satisfaction of a clean stroke — and, underneath it, the faint chill of having used the dead to do the cutting.",
  location="echo_sanctum",
  nextStep=nil,
  choices={
    {title="Send the wedge south and march on the last hunt", desc="A divided enemy behind you", leadsTo="a27_exit", flag="a27_weaponized", karma=-4, major=true,
     locksOut={"Forgive Shuren's Path","Claim Shuren's Unfinished Work"},
     recap="You weaponized the full recording to split Ironwood, then turned toward the final hunt."},
    {title="Refine the copy before sending it", desc="Return to the Sanctum to perfect the cut", leadsTo="a27_hub", flag="a27_weaponize_linger",
     gate=function(G) return G.flags and not G.flags.a27_left end,
     recap="You returned to the Sanctum to perfect the recording before sending the wedge south."},
  },
}

-- =====================================================================
-- RESOLUTION GATE — the commit-point reached when leaving the hub
-- =====================================================================
S.a27_resolution_gate = {
  id="a27_resolution_gate", act=27, seq=5, lane=3,
  title="At The Chamber's Heart",
  branchName="What The Mirror Is For",
  branchDesc="You have heard them all out. Now, with your hand on the resonant stone, you must decide once and for all what Shuren's preserved voice is for — and there is no taking it back.",
  desc="A four-way commit: forgive, claim, weaponize, or interrogate the recording.",
  logTitle="No Taking It Back",
  logText="You stand at the heart of the Echo Sanctum with everyone's counsel weighed and nothing left to defer. Shuren's voice waits in the black stone, patient as only a recording can be, and your companions hold their breath at their separate distances. Whatever you do now, the chamber will remember it longer than any of you will live."..NL..NL.."There are four things this mirror can be. A wound, if you forgive the rival's path and concede that mercy held the truth your certainty missed. A work, if you seize the unfinished research and surpass the dead outright. A weapon, if you turn the whole of his doubting voice against Ironwood and split the enemy with it. Or a door, if you simply argue — press the recording until it yields the hidden Third Archive it tried to keep from anyone too certain to be trusted with it."..NL..NL.."You set your hand to the stone. It is time to choose what you came down here to do.",
  location="echo_sanctum",
  nextStep=nil,
  choices={
    {title="Forgive Shuren's path", desc="Concede the rival's mercy; heal the wound (compassion)", leadsTo="a27_forgive", flag="a27_gate_forgive", karma=6,
     recap="At the chamber's heart you chose to forgive Shuren's path."},
    {title="Claim Shuren's unfinished work", desc="Seize and surpass the rival's research (ambition)", leadsTo="a27_claim", flag="a27_gate_claim", karma=-6,
     recap="At the chamber's heart you chose to claim and finish Shuren's unfinished work."},
    {title="Use the message against Ironwood", desc="Weaponize the doubting voice to split the enemy (pragmatism)", leadsTo="a27_weaponize", flag="a27_gate_weaponize", karma=-2,
     recap="At the chamber's heart you chose to turn Shuren's recording against Ironwood."},
    {title="Interrogate the recording", desc="Argue out the hidden Third Archive (curiosity)", leadsTo="a27_interrogate", flag="a27_gate_interrogate", karma=2,
     recap="At the chamber's heart you chose to interrogate the recording for the Third Archive."},
  },
}

-- =====================================================================
-- BRANCH D — INTERROGATE (curiosity)  [loops back into itself]
-- =====================================================================
S.a27_interrogate = {
  id="a27_interrogate", act=27, seq=6, lane=1,
  title="Interrogate The Recording",
  branchName="Interrogate The Recording",
  branchDesc="You argue with Shuren's preserved intent — pressing, contradicting, refusing its evasions — to wring out the true location and nature of the hidden Third Archive, learning more than the rival meant to leave behind.",
  desc="You argue with the recording to extract the Third Archive's location.",
  logTitle="The Room Was Built To Be Argued With",
  logText="You do what Shuren trusted more than answers: you ask. You contradict the recording where it hedges; you follow its reasoning past the point it tries to fall silent; you treat the dead man not as a relic but as an opponent across a board. The chamber, true to its making, gives back more each time you press — but it does not give freely, and it warns you, in his own cadence, that it was hidden 'from anyone certain enough to misuse it.'"..NL..NL.."Piece by piece the shape of the Third Archive surfaces: not far south like the Second, but folded into a place the maps refuse — a drowned reach beyond the desert courts, where a construct still runs the old mercy in the dark. The recording resists at the threshold of the exact bearing, looping back, testing whether you will batter through or yield."..NL..NL.."'Ask it once more,' Dawei murmurs, 'or let it keep the last of him.' The choice is yours: press the voice until it breaks open the final secret, or accept what you have learned and leave the dead the dignity of one withheld word.",
  location="echo_sanctum",
  nextStep=nil,
  choices={
    {title="Press it once more for the exact bearing", desc="Argue past its last evasion (loops the interrogation)", leadsTo="a27_interrogate", flag="a27_pressed_again",
     gate=function(G) return G.flags and not G.flags.a27_got_full_archive and not G.flags.a27_left_word end,
     recap="You pressed the recording again, refusing to let it keep its last evasion."},
    {title="Take the full location, more than he meant to give", desc="Extract everything; the Third Archive is found", leadsTo="a27_exit", flag="a27_got_full_archive", karma=2, major=true,
     locksOut={"Forgive Shuren's Path"},
     recap="You wrung the Third Archive's full location from the voice, learning more than Shuren meant to leave."},
    {title="Leave Shuren one word unsaid, and go with what you have", desc="Honor the dignity of the dead; depart", leadsTo="a27_exit", flag="a27_left_word", karma=6, major=true,
     recap="You stopped short of the last secret, leaving Shuren one withheld word, and went with what you had."},
    {title="Step back and consult the others", desc="Return to the Sanctum mid-argument", leadsTo="a27_hub", flag="a27_interrogate_paused",
     gate=function(G) return G.flags and not G.flags.a27_left end,
     recap="You broke off the interrogation to take counsel back in the Sanctum."},
  },
}

-- =====================================================================
-- SPINE EXIT — convergence-of-consequence
-- =====================================================================
S.a27_exit = {
  id="a27_exit", act=27, seq=9, lane=3,
  title="Where Everyone Stands",
  branchName="The Mirror, Answered",
  branchDesc="Whatever you chose, the dead rival's mirror has shown each companion their own face, and forced them to declare a side before the final hunt for the Third Archive.",
  desc="The act closes; every companion has declared where they stand. The road turns toward the last archive.",
  logTitle="Before The Last Hunt",
  logText="You climb back past the nine words — Mercy, Measure, Mistake — and the mountain's cold air feels different against a company that is no longer pretending. Shuren's mirror has done what mirrors do: shown each of them their own face, and made them choose whether they could live with it."..NL..NL.."Dawei walks where he walks now by decision and not by default — beside you, or one careful step apart, or not at all, depending on what you made him watch. Kessen's hunger has a direction. Wei Lan has filed the day away as either a weapon spent or a mercy banked, against the reckoning she knows is coming. And the Archivist, last up the stair, pauses at the ninth door and looks back into the dark where a voice waits, saying what it will always say when struck."..NL..NL.."'The hidden one is the last of them,' she says. 'The Third Archive. After this, there is no further south, no stranger place to find — only the question the Architects were really asking, and our answer to it.' She closes the ninth door. 'You have heard your rival out. Now we go and learn whether he was right.'",
  location="monastery_of_nine_names",
  nextStep="a28_entry",
  choices={
    {title="Descend the mountain toward the Third Archive", desc="Begin the final hunt", leadsTo="a28_entry", flag="a27_to_act28", major=true,
     recap="You left the Monastery of Nine Names and turned toward the hunt for the Third Archive."},
    {title="Withdraw to steady your cultivation first", desc="Return to ongoing practice before the last hunt", leadsTo="ongoing_cultivation", flag="a27_to_ongoing",
     recap="Before the final hunt, you withdrew to steady your cultivation."},
  },
}

M.STEPS = S
return M
