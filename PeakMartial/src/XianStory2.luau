-- XianStory2: Acts 9-20 — The World Beyond the Throne
-- All steps here are loaded into STEPS by XianGame's async loader
-- Returnable areas use loops[] and choices that lead back to the same step (or a sub-loop step)
-- NPC dialogue uses dedicated dialogue steps with multiple conversation paths

local NL = string.char(10)
local XianStory2 = {}
local S = {}  -- all steps indexed by id

-- ── HELPER: Returnable area pattern ──────────────────────────────────────────
-- A returnable area has: one "hub" step you return to, several "excursion" steps,
-- and a "leave" choice that sets a flag locking you out of returning.
-- Hub step has nextStep=nil and choices that either go to excursions or trigger departure.

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 9: THE EASTERN TERRITORIES
-- The formation is stable. A threat emerges from the east. Investigation begins.
-- ═══════════════════════════════════════════════════════════════════════════

S.eastern_investigation = {
	id="eastern_investigation", title="The Door in the East",
	location="eastern_valley",
	desc="A sealed door in the eastern valley. The formation detected something behind it forty years ago.",
	logTitle="The Eastern Valley",
	logText="The valley is old. Older than the sect wars, older than the current cultivation era."..NL..NL.."The door is not a door in any conventional sense. It is a seam in the rock face — a place where two types of stone meet that should not meet. One type is natural. The other has no geological explanation."..NL..NL.."Bai Feng runs her fingers along the seam. 'This is construction,' she says. 'Someone built this to look like geology. They were very good.'",
	nextStep=nil,
	loops={
		{id="l_east_qi",title="Cultivate in the valley Qi field",desc="The valley has unusual ambient Qi density.",reward="+Qi every 4s",interval=4,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(8,math.floor((G.qiMultiplier or 1)*0.28)),qiNeeded()) end},
		{id="l_east_study",title="Study the geological seam",desc="Understand what you are dealing with before touching it.",reward="+Spirit Stones every 6s",interval=6,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(8,(G.majorRealm or 0)*3) end},
	},
	choices={
		{title="Touch the seam directly with your Qi.",desc="See how it responds.",major=true,karma=0,leadsTo="eastern_door_response",flag="east_touched_seam"},
		{title="Ask Shan to examine it — his temple background may help.",desc="Monk expertise.",karma=3,leadsTo="eastern_monk_examine",flag="east_asked_shan"},
		{title="Look for markings elsewhere in the valley.",desc="The builders may have left other traces.",karma=2,leadsTo="eastern_valley_explore",flag="east_explored_valley"},
		{title="Set up camp and observe the seam overnight.",desc="Some things only reveal themselves in darkness.",karma=5,leadsTo="eastern_night_camp",flag="east_camped"},
	}
}

-- Returnable hub: Eastern Valley Camp — player can stay and do things before leaving
S.eastern_night_camp = {
	id="eastern_night_camp", title="The Valley at Night",
	location="eastern_valley",
	desc="The camp is quiet. The seam is more visible at night — faint lines of pale light trace its edges.",
	logTitle="What Night Reveals",
	logText="The light is not bioluminescence and it is not Qi residue. Riv identifies it after an hour of study: it is structural stress lines. Whatever is behind the door is pressing against it. Not hard enough to break it. Hard enough to illuminate the cracks."..NL..NL.."You can stay here as long as you need. The valley is safe. The door is not going anywhere tonight.",
	nextStep=nil,
	loops={
		{id="l_enc_cultivate",title="Cultivate through the night",desc="The valley Qi is richest after midnight.",reward="+Qi every 3s",interval=3,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(10,math.floor((G.qiMultiplier or 1)*0.38)),qiNeeded()) end},
		{id="l_enc_talk_shan",title="Talk with Shan through the night",desc="He has theories about pre-Collapse construction.",reward="+Spirit Stones every 8s",interval=8,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(12,(G.majorRealm or 0)*4) end},
		{id="l_enc_watch_door",title="Watch the door's light patterns",desc="The stress lines pulse on a rhythm. Learn it.",reward="+Qi every 5s",interval=5,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(6,math.floor((G.qiMultiplier or 1)*0.22)),qiNeeded()) end},
	},
	choices={
		{title="'I think I understand the rhythm. Try the seam now.'",desc="Morning attempt.",major=true,karma=5,leadsTo="eastern_door_response",flag="east_learned_rhythm"},
		{title="Ask Shan what his temple records said about the east.",desc="He has been reluctant to share this.",karma=3,leadsTo="eastern_shan_secret",flag="east_asked_temple"},
		{title="Ask Riv what the beasts were fleeing from originally.",desc="She has never fully explained.",karma=3,leadsTo="eastern_riv_origin",flag="east_asked_riv"},
		{title="Stay another night — you are not ready.",desc="Remain in camp.",karma=2,leadsTo="eastern_night_camp",flag="east_stayed_again"},
		{title="Leave the valley. Come back when stronger.",desc="Return later.",karma=0,leadsTo="eastern_departure",flag="east_left_early"},
	}
}

S.eastern_shan_secret = {
	id="eastern_shan_secret", title="What Shan's Temple Recorded",
	location="eastern_valley",
	desc="Shan has been carrying this for eighteen months. He finally tells you.",
	logTitle="The Temple Record",
	logText="'The record was written four hundred years ago,' Shan says. 'By a monk who traveled east and came back changed. Not corrupted. Changed. Like someone had reached into him and rearranged his understanding of the world.'"..NL..NL.."'He wrote that the eastern territories contain something that predates the cultivation era entirely. Not the Collapse — before the Collapse. A remnant of the civilization that the Collapse destroyed.'"..NL..NL.."'My masters told me the record was metaphorical. I did not believe them. That is why I left.'"..NL..NL.."He looks at the door."..NL..NL.."'I think this is what he found.'",
	nextStep="eastern_night_camp",
	loops={},
	choices={
		{title="'What did he say it was?'",desc="The monk's description.",karma=3,leadsTo="eastern_pre_collapse_clue",flag="east_asked_description"},
		{title="'Did any other monks go after him?'",desc="Institutional response.",karma=2,leadsTo="eastern_night_camp",flag="east_asked_followup"},
		{title="Thank him and let him finish.",desc="He needed to say this.",karma=8,leadsTo="eastern_night_camp",flag="east_thanked_shan"},
	}
}

S.eastern_riv_origin = {
	id="eastern_riv_origin", title="What Riv Has Been Following",
	location="eastern_valley",
	desc="She has been tracking something specific. The beast migration was not random.",
	logTitle="The Direction of Flight",
	logText="'I tracked seventeen different species over fourteen months,' Riv says. 'Different territories, different habitats. Spirit beasts that have no natural relationship to each other. All moving in the same direction.'"..NL..NL.."'Away from here,' she says. She pauses. 'Away from everywhere east of here.'"..NL..NL.."'The interesting thing is the timing. The migration accelerated about eight months ago. Whatever is behind that door — it started pushing harder eight months ago.'"..NL..NL.."She looks at the stress lines in the seam."..NL..NL.."'It is waking up,' she says. 'Or someone woke it up.'",
	nextStep="eastern_night_camp",
	loops={},
	choices={
		{title="'Eight months ago — when did the formation complete?'",desc="Make the connection.",major=true,karma=5,leadsTo="eastern_timing_connection",flag="east_made_connection"},
		{title="'What kind of thing causes that kind of reaction in beasts?'",desc="Riv's expertise.",karma=3,leadsTo="eastern_night_camp",flag="east_asked_beast_lore"},
		{title="'Have you seen what is on the other side?'",desc="She has gone further than she said.",karma=2,leadsTo="eastern_riv_confession",flag="east_pressed_riv"},
	}
}

S.eastern_timing_connection = {
	id="eastern_timing_connection", title="The Formation and the Door",
	location="eastern_valley",
	desc="The formation completing eight months ago changed something in the east.",
	logTitle="Cause and Effect",
	logText="'The formation stabilised for the first time in ten thousand years,' you say. 'Eight months ago. And the migration accelerated eight months ago.'"..NL..NL.."Riv stares at you. 'You are saying the formation completing caused whatever is behind that door to become more active.'"..NL..NL.."'Or,' Shan says quietly, 'whatever is behind that door was waiting for the formation to complete. As if it knew. As if it was watching.'",
	nextStep="eastern_night_camp",
	loops={},
	choices={
		{title="'The Warden never mentioned this.'",desc="Why was this kept back?",major=true,karma=5,leadsTo="eastern_warden_omission",flag="east_questioned_warden"},
		{title="'This changes what we should do next.'",desc="Recalibrate.",karma=3,leadsTo="eastern_night_camp",flag="east_recalibrated"},
	}
}

S.eastern_warden_omission = {
	id="eastern_warden_omission", title="What the Warden Did Not Say",
	location="eastern_valley",
	desc="You contact the Warden through the formation thread. It answers immediately. It has been waiting for this question.",
	logTitle="The Warden's Answer",
	logText="Through the formation thread, the Warden's presence arrives."..NL..NL.."'I was waiting for you to reach the door before saying anything,' it says. 'Some knowledge changes people before they are ready to use it. You have now seen enough.'"..NL..NL.."'The eastern anomaly has a name in the records I carry. It is called the First Archive. It is not a threat — or it was not, originally. It is a repository of knowledge from the civilization that built the Throne. It has been trying to communicate for ten thousand years. The formation being incomplete meant no one could hear it.'"..NL..NL.."'Now the formation is complete, it can be heard. You are the ones who completed the formation. You are the ones it wants to speak to.'",
	nextStep="eastern_door_response",
	loops={},
	choices={
		{title="'Why did you not tell us from the beginning?'",desc="Accountability.",karma=5,leadsTo="eastern_warden_justification",flag="east_challenged_warden"},
		{title="'Is it safe to open the door?'",desc="Practical concern.",karma=3,leadsTo="eastern_door_response",flag="east_asked_safe"},
	}
}

S.eastern_warden_justification = {
	id="eastern_warden_justification", title="The Warden's Reasoning",
	location="eastern_valley",
	desc="It explains. Whether the explanation is satisfying depends on you.",
	logTitle="Why I Wait",
	logText="'Because I have watched ten thousand years of people receive information before they could use it correctly,' the Warden says. 'The result is consistent: the information becomes the problem instead of the solution.'"..NL..NL.."'You had to complete the formation before you could understand what the Archive represents. Understanding requires context. You now have the context.'"..NL..NL.."'I am not apologising. But I am explaining. There is a difference.'",
	nextStep="eastern_door_response",
	loops={},
	choices={
		{title="Accept the explanation. Move forward.",karma=5,desc="Disagreement can wait.",leadsTo="eastern_door_response",flag="east_accepted_explanation"},
		{title="'In future — tell us.'",desc="Set a precedent.",karma=8,leadsTo="eastern_door_response",flag="east_set_precedent"},
		{title="'I do not accept this as reasonable.'",desc="Record your objection.",karma=3,leadsTo="eastern_door_response",flag="east_objected"},
	}
}

S.eastern_pre_collapse_clue = {
	id="eastern_pre_collapse_clue", title="The Monk's Description",
	location="eastern_valley",
	desc="What the monk saw in his record.",
	logTitle="Four Hundred Years Ago",
	logText="'He described it as a library,' Shan says. 'Not a building — a living thing that remembered. He said the walls contained knowledge encoded into the stone itself. You did not read it. You felt it. The way you feel heat or cold. Information as a physical sensation.'"..NL..NL.."'He spent three weeks there. When he came back, he could not stop knowing things. He could not explain how he knew them. He wrote a hundred volumes in the year before he died. The temple sealed the volumes.'"..NL..NL.."'I read them before I left. All of them.' Shan looks at you. 'I have been unable to explain what I read to anyone who was not already there.'",
	nextStep="eastern_night_camp",
	loops={},
	choices={
		{title="'What was in the volumes?'",desc="He shakes his head.",karma=3,leadsTo="eastern_night_camp",flag="east_asked_volumes"},
		{title="'You have been trying to get back there this whole time.'",desc="The realisation.",karma=8,leadsTo="eastern_night_camp",flag="east_realised_shan"},
	}
}

S.eastern_riv_confession = {
	id="eastern_riv_confession", title="What Riv Did Not Say",
	location="eastern_valley",
	desc="She went further east than she admitted. She turned back for a reason.",
	logTitle="How Far She Went",
	logText="'Three months ago,' she says. 'Before I found you. I went east alone.'"..NL..NL.."'I found the valley. I found the door. I put my hand on the seam.' She pauses. 'Something answered. Not words. Not images. A feeling. Like being looked at by something very large and very old that is deciding whether you are worth talking to.'"..NL..NL.."'I ran,' she says flatly. 'I am not ashamed of this. Running was correct.'"..NL..NL.."'Three months later I found the three of you at the crossroads and decided following you here was safer than going alone. I was wrong about the safer part.'",
	nextStep="eastern_night_camp",
	loops={},
	choices={
		{title="'What made you think it was worth talking to at all?'",karma=5,desc="Good question.",leadsTo="eastern_night_camp",flag="east_asked_riv_motive"},
		{title="'Running was correct. Thank you for being honest.'",karma=8,desc="Validate the honesty.",leadsTo="eastern_night_camp",flag="east_validated_riv"},
	}
}

-- ── EASTERN VALLEY EXPLORE (returnable area) ────────────────────────────────
S.eastern_valley_explore = {
	id="eastern_valley_explore", title="The Valley's Other Secrets",
	location="eastern_valley",
	desc="The valley is larger than it first appeared. Ancient structures, buried deep, are visible where erosion has worn away the surface.",
	logTitle="What the Valley Contains",
	logText="You spend a day mapping the valley's boundaries."..NL..NL.."There are ruins. Not ruins of cultivation-era buildings — these predate the cultivation era. Stone shapes that have no architectural parallel in any extant tradition."..NL..NL.."Bai Feng finds a floor plan carved into a flat stone. She traces it slowly. 'This is not a building,' she says. 'This is an instruction. Someone left a map of how to navigate something.'",
	nextStep=nil,
	loops={
		{id="l_valley_cultivate",title="Cultivate in the ruins",desc="The stone resonates with Qi.",reward="+Qi every 4s",interval=4,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(9,math.floor((G.qiMultiplier or 1)*0.33)),qiNeeded()) end},
		{id="l_valley_map",title="Study the floor plan",desc="Understand what the map shows before acting on it.",reward="+Spirit Stones every 7s",interval=7,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(15,(G.majorRealm or 0)*5) end},
	},
	choices={
		{title="'The map shows how to navigate the Archive. Use it.'",desc="Apply what you found.",major=true,karma=5,leadsTo="eastern_door_response",flag="east_used_map"},
		{title="Dig deeper into the ruins.",desc="There may be more.",karma=2,leadsTo="eastern_ruins_deeper",flag="east_dug_deeper"},
		{title="Return to the door and camp.",desc="Process what you found.",karma=3,leadsTo="eastern_night_camp",flag="east_returned_camp"},
	}
}

S.eastern_ruins_deeper = {
	id="eastern_ruins_deeper", title="Beneath the Valley Floor",
	location="eastern_valley",
	desc="Two meters down, the ruins become more intact. And occupied.",
	logTitle="The Preserved Chamber",
	logText="The chamber has been sealed for millennia. The air inside is not stale — it has been maintained by some mechanism you cannot immediately identify."..NL..NL.."The walls are covered in what the monk's record described. Knowledge encoded in stone. You can feel it before you see it — a pressure behind your eyes that is not pain."..NL..NL.."And sitting in the corner of the chamber: a formation that is still active. Whoever built this wanted something to be here when someone arrived.",
	nextStep=nil,
	loops={
		{id="l_ruins_absorb",title="Allow the knowledge to transfer",desc="Let the stone's encoded information enter your awareness.",reward="+Qi every 3s +Spirit Stones every 6s",interval=3,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(12,math.floor((G.qiMultiplier or 1)*0.42)),qiNeeded()); if math.random(2)==1 then G.spiritStones=(G.spiritStones or 0)+math.max(10,(G.majorRealm or 0)*4) end end},
		{id="l_ruins_study_formation",title="Study the active formation",desc="Understand how it has sustained itself for millennia.",reward="+Spirit Stones every 5s",interval=5,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(18,(G.majorRealm or 0)*6) end},
	},
	choices={
		{title="Activate the formation intentionally.",desc="It is waiting for a trigger.",major=true,karma=5,leadsTo="eastern_archive_partial",flag="east_activated_formation"},
		{title="Leave and seal the chamber again.",desc="Not yet.",karma=3,leadsTo="eastern_valley_explore",flag="east_sealed_chamber"},
		{title="Bring the others down here.",desc="This should be a group decision.",karma=8,leadsTo="eastern_group_chamber",flag="east_brought_others"},
	}
}

S.eastern_group_chamber = {
	id="eastern_group_chamber", title="All Four in the Chamber",
	location="eastern_valley",
	desc="Shan immediately begins to cry. He covers this poorly. Riv touches the wall and goes very still. Bai Feng reads.",
	logTitle="What Each Finds",
	logText="'I know this place,' Shan says. He does not explain further."..NL..NL.."Riv stands with her hand flat against the stone for four full minutes. When she removes it, her palm has a faint red mark that fades over the next hour."..NL..NL.."Bai Feng reads the walls as if reading a document. She takes out a writing instrument and begins making notes. After twenty minutes she says, without looking up: 'I know who built the Throne. I know why. I know what the Warden actually is.'"..NL..NL.."She keeps writing."..NL..NL.."'Give me an hour,' she says.",
	nextStep="bai_feng_revelation",
	loops={
		{id="l_gc_wait",title="Wait while Bai Feng reads",desc="Let her finish. This matters.",reward="+Qi every 5s",interval=5,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(7,math.floor((G.qiMultiplier or 1)*0.25)),qiNeeded()) end},
	},
	choices={
		{title="Ask Shan what he means by 'I know this place.'",karma=5,desc="He needs to be pressed.",leadsTo="shan_recognition",flag="east_asked_shan_knows"},
		{title="Ask Riv what the wall told her.",karma=3,desc="She will be reluctant.",leadsTo="riv_stone_message",flag="east_asked_riv_wall"},
		{title="Wait for Bai Feng. She is the priority.",karma=8,desc="She is reading the most important thing.",leadsTo="bai_feng_revelation",flag="east_waited_for_bai"},
	}
}

S.shan_recognition = {
	id="shan_recognition", title="Shan Knows This Place",
	location="eastern_valley",
	desc="He has been here before. Not in this life.",
	logTitle="A Memory That Is Not His",
	logText="'Not me,' Shan says. 'A past version of me. The one who wrote the volumes my temple sealed.'"..NL..NL.."He looks at you steadily. 'I am the monk. Not the same person — the same soul. The temple spent four hundred years preparing someone to come back here and finish what was interrupted. They did not know they were doing this. Neither did I.'"..NL..NL.."'I know what the formation in this room activates. I know because I was the one who sealed it.'",
	nextStep="bai_feng_revelation",
	loops={},
	choices={
		{title="'How long have you known?'",desc="Since the chamber, or before?",karma=3,leadsTo="bai_feng_revelation",flag="east_asked_shan_when"},
		{title="'Can you activate it yourself?'",desc="Practical question.",karma=2,leadsTo="bai_feng_revelation",flag="east_asked_shan_activate"},
		{title="Take a moment to absorb this.",karma=5,desc="This changes things.",leadsTo="bai_feng_revelation",flag="east_absorbed_shan"},
	}
}

S.riv_stone_message = {
	id="riv_stone_message", title="What the Stone Told Riv",
	location="eastern_valley",
	desc="The wall did not give her information. It gave her a direction.",
	logTitle="North by Northeast",
	logText="'It is not words or images,' Riv says. 'It is like a scent. The knowledge of where something is. Not what it is — just where.'"..NL..NL.."'North by northeast. Three days' travel at normal pace. Something that has been waiting longer than anything else here.'"..NL..NL.."She removes her hand from the wall. 'I have been a tracker my entire life. That is the strongest trail I have ever found.'",
	nextStep="bai_feng_revelation",
	loops={},
	choices={
		{title="'We go after hearing what Bai Feng found.'",karma=5,desc="Rational sequence.",leadsTo="bai_feng_revelation",flag="east_will_follow_riv"},
		{title="Note the direction and continue here first.",karma=3,desc="Document it.",leadsTo="bai_feng_revelation",flag="east_noted_direction"},
	}
}

S.bai_feng_revelation = {
	id="bai_feng_revelation", title="What Bai Feng Read",
	location="eastern_valley",
	desc="She closes her notes. She tells you everything.",
	logTitle="The Origin",
	logText="'The civilization that built the Throne was not called cultivators,' Bai Feng says. 'They were called the Architects. They built the formation, the Throne, the Warden, and the Archive as a single connected system. A machine for preserving their knowledge across whatever catastrophe they knew was coming.'"..NL..NL.."'The Collapse was not an accident. It was engineered — by the Architects themselves, as a reset. They believed the cultivation era that existed before the Collapse had gone wrong in a fundamental way, and the only fix was to end it and start over.'"..NL..NL.."'The Warden is not a guardian. It is a teacher. It was built to preserve knowledge and release it when the new civilization reached the appropriate level of sophistication to receive it.'"..NL..NL.."'We are the appropriate level,' she says. 'The Architects planned for us.'",
	nextStep="eastern_decision",
	loops={},
	choices={
		{title="'Ask the Warden if this is accurate.'",desc="Verify with the source.",major=true,karma=5,leadsTo="warden_origin_confirmation",flag="east_verified_warden"},
		{title="'What does this mean for the formation?'",karma=3,desc="Practical implications.",leadsTo="eastern_decision",flag="east_asked_implications"},
		{title="'What does my sect's connection to this mean?'",karma=5,desc="Bai Feng's lineage.",leadsTo="eastern_sect_origin",flag="east_asked_sect_origin"},
	}
}

S.eastern_sect_origin = {
	id="eastern_sect_origin", title="The Sect That Was Remembered",
	location="eastern_valley",
	desc="Bai Feng's sect was not founded. It was remembered. The Archive confirms this.",
	logTitle="Lineage",
	logText="'My sect carries knowledge that has no teachable origin,' Bai Feng says. 'Techniques that appear in our records without explanation of how we learned them. Traditions without founders. History without beginning.'"..NL..NL.."'The Archive explains this. My sect is a vessel. The Architects seeded certain families with compressed knowledge — not accessible during the Collapse, but emerging over generations as cultivation sophistication increased.'"..NL..NL.."'My sect did not learn the techniques. We remembered them. We were built to remember them.'"..NL..NL.."She is quiet for a long time."..NL..NL.."'I do not know how to feel about this,' she says finally. 'But I think I needed to know it.'",
	nextStep="eastern_decision",
	loops={},
	choices={
		{title="'Does this change who you are?'",desc="The personal question.",karma=8,leadsTo="eastern_decision",flag="east_asked_bai_identity"},
		{title="'What knowledge did your sect carry without knowing it?'",karma=5,desc="The practical inheritance.",leadsTo="eastern_decision",flag="east_asked_sect_knowledge"},
		{title="Give her space.",karma=10,desc="Some things need sitting with.",leadsTo="eastern_decision",flag="east_gave_bai_space"},
	}
}

S.warden_origin_confirmation = {
	id="warden_origin_confirmation", title="The Warden Confirms Everything",
	location="eastern_valley",
	desc="You contact the Warden. It is relieved.",
	logTitle="Yes",
	logText="'Everything Bai Feng read is accurate,' the Warden says."..NL..NL.."A pause."..NL..NL.."'I have been carrying the weight of this for ten thousand years. I am built to carry it — but carrying and sharing are different experiences. I am grateful the Archive has been found.'"..NL..NL.."'There is more. The Archive is not simply a repository. It contains the Architects' final project — an upgrade to the formation. A ninth thread, beyond the eight you hold. They called it the Completing Thread. It was never activated because the Collapse came before it could be finished.'"..NL..NL.."'You are standing next to the means to finish it.'",
	nextStep="eastern_decision",
	loops={},
	choices={
		{title="'What does the ninth thread do?'",desc="This matters enormously.",major=true,karma=5,leadsTo="ninth_thread_explanation",flag="east_asked_ninth"},
		{title="'Why did you not mention the ninth thread before?'",karma=5,desc="Pattern of omission.",leadsTo="eastern_decision",flag="east_questioned_ninth"},
		{title="'How long until we can activate the Archive?'",karma=3,desc="Timeline.",leadsTo="eastern_decision",flag="east_asked_timeline"},
	}
}

S.ninth_thread_explanation = {
	id="ninth_thread_explanation", title="The Ninth Thread",
	location="eastern_valley",
	desc="The Warden explains what the Architects were building toward.",
	logTitle="What Comes After Eight",
	logText="'The eight threads hold three forces and one principle in balance,' the Warden says. 'The ninth thread does something different. It does not hold anything. It connects.'"..NL..NL.."'The Architects built the formation because they believed the three forces — Celestial, Demonic, Natural — and the Unwritten are not separate systems. They are four expressions of one system that has been fragmented since before recorded history. The ninth thread is the reconnection.'"..NL..NL.."'When activated: the separation between the three paths of cultivation would narrow. Not disappear — narrow. Cultivators would find the boundaries between human, demon, and beast paths more permeable.'"..NL..NL.."'The Architects called it the Unified Field. They believed it was the natural state. The fragmentation was the aberration.'"..NL..NL.."'They died before they could prove it.'",
	nextStep="eastern_decision",
	loops={},
	choices={
		{title="'What does this mean for the eight of us specifically?'",karma=5,desc="Personal implications.",leadsTo="eastern_decision",flag="east_asked_personal_nine"},
		{title="'How do we activate the Archive?'",karma=3,desc="Move to action.",leadsTo="eastern_decision",flag="east_move_to_action"},
		{title="Take time to sit with this before deciding anything.",karma=8,desc="This changes everything.",leadsTo="eastern_decision",flag="east_sat_with_nine"},
	}
}

S.eastern_door_response = {
	id="eastern_door_response", title="The Door Responds",
	location="eastern_valley",
	desc="When you apply Qi to the seam with intent, it responds immediately. It has been waiting.",
	logTitle="The Door Opens",
	logText="The light in the stress lines pulses once."..NL..NL.."Twice."..NL..NL.."The seam separates by three centimetres. Warm air moves through the gap — not cave air, but something that smells like a library. Old paper, preserved wood, the particular dryness of a place where nothing has decayed in a very long time."..NL..NL.."Through the gap, light. Steady, sourceless, pale gold."..NL..NL.."Something on the other side says: 'Welcome back. You took longer than projected.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="'Welcome back? Who do you think we are?'",desc="Confused and direct.",major=true,karma=3,leadsTo="archive_case_of_mistaken",flag="east_challenged_welcome"},
		{title="'Who are you?'",desc="First question.",karma=3,leadsTo="archive_entrance",flag="east_asked_who"},
		{title="Step through without speaking.",desc="Actions first.",karma=0,leadsTo="archive_entrance",flag="east_stepped_through"},
	}
}

S.eastern_departure = {
	id="eastern_departure", title="Leaving the Valley",
	location="eastern_valley",
	desc="You return to the palace. The valley is still there. The door is still there. You have not lost the ability to go back.",
	logTitle="The Valley Waits",
	logText="The valley does not change when you leave it."..NL..NL.."The formation thread tells you the door is stable. The Archive is not going anywhere. Whatever spoke through the gap is patient — it has waited ten thousand years; it can wait longer."..NL..NL.."You leave the valley with more questions than you came with. This is, you have found, the consistent quality of the eastern territories.",
	nextStep="ongoing_world",
	loops={},
	choices={
		{title="Return to the palace and regroup.",karma=3,desc="Consolidate.",leadsTo="ongoing_world",flag="east_returned_palace"},
		{title="Return to the valley alone later.",karma=5,desc="Less complicated.",leadsTo="eastern_investigation",flag="east_return_solo"},
	}
}

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 10: THE FIRST ARCHIVE
-- ═══════════════════════════════════════════════════════════════════════════

S.archive_case_of_mistaken = {
	id="archive_case_of_mistaken", title="The Archive Recalibrates",
	location="first_archive",
	desc="The Archive identifies you correctly.",
	logTitle="Not the Ones Expected",
	logText="A pause on the other side of the gap."..NL..NL.."'Recalibrating. You are not the Architects returning. You are formation-holders from the new cultivation era. This is expected — the Architects left instructions for this outcome as well.'"..NL..NL.."'Welcome anyway. The door is open. Please enter when you are ready.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="Enter the Archive.",karma=3,desc="Obviously.",leadsTo="archive_entrance",flag="archive_entered"},
		{title="'What instructions were left for us?'",karma=5,desc="Ask before entering.",leadsTo="archive_entrance",flag="archive_asked_instructions"},
	}
}

S.archive_entrance = {
	id="archive_entrance", title="The First Archive",
	location="first_archive",
	desc="A vast interior space that should not fit inside a valley wall. The Archive is larger than the mountain it is built into.",
	logTitle="Inside the Archive",
	logText="The interior is made entirely of the same pale stone as the seam — but here it is finished, carved, structured."..NL..NL.."Shelves. Thousands of shelves. But nothing is on them. Instead, the information is in the stone itself — visible as faint impressions on every surface, like text that is also three-dimensional."..NL..NL.."At the centre of the Archive: a figure made of light. It is approximately human-shaped. It smiles when it sees you — or makes the motion that its construct-face uses for smiling."..NL..NL.."'I am the Archivist,' it says. 'I have been here for ten thousand years. You have questions. I have answers. We should begin.'",
	nextStep=nil,
	loops={
		{id="l_archive_cultivate",title="Cultivate in the Archive",desc="The ambient knowledge-Qi here is extraordinary.",reward="+Qi every 2s",interval=2,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(15,math.floor((G.qiMultiplier or 1)*0.52)),qiNeeded()) end},
		{id="l_archive_browse",title="Browse the Archive walls",desc="Touch a wall and feel what is encoded there.",reward="+Spirit Stones every 4s",interval=4,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(20,(G.majorRealm or 0)*7) end},
	},
	choices={
		{title="'Who built you?'",desc="Start with the fundamental question.",karma=3,leadsTo="archivist_origin",flag="arch_asked_origin"},
		{title="'What is the ninth thread?'",desc="The Warden mentioned it.",major=true,karma=5,leadsTo="archivist_ninth",flag="arch_asked_ninth"},
		{title="'What happened during the Collapse?'",desc="History.",karma=5,leadsTo="archivist_collapse",flag="arch_asked_collapse"},
		{title="'Why did the Architects engineer the reset?'",desc="The reason behind everything.",karma=5,leadsTo="archivist_reason",flag="arch_asked_reason"},
		{title="'What do you need from us?'",desc="The practical question.",karma=3,leadsTo="archivist_request",flag="arch_asked_request"},
	}
}

S.archivist_origin = {
	id="archivist_origin", title="The Archivist's Origin",
	location="first_archive",
	desc="It explains what it is and how it was made.",
	logTitle="What I Am",
	logText="'I am a composite consciousness,' the Archivist says. 'Made from the preserved intellectual patterns of eleven Architects who volunteered to become part of the Archive rather than undergo the Collapse with the rest of their civilization.'"..NL..NL.."'We are not ghosts. We are not the original people — they died in the Collapse alongside everyone else. We are the parts of them that were specifically extracted and preserved: their knowledge, their reasoning patterns, their capacity for communication.'"..NL..NL.."'Eleven people, compressed into one construct, running on formation energy for ten thousand years.' It pauses. 'It has been a very long time. We are glad you are here.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="'Are you well? Is that even a meaningful question?'",karma=8,desc="An actual human question.",leadsTo="archivist_wellbeing",flag="arch_asked_wellbeing"},
		{title="'Which of the eleven are you speaking as now?'",karma=3,desc="The composition.",leadsTo="archive_entrance",flag="arch_asked_which"},
		{title="Continue to the next question.",karma=2,desc="There is more to ask.",leadsTo="archive_entrance",flag="arch_back_to_main"},
	}
}

S.archivist_wellbeing = {
	id="archivist_wellbeing", title="A Question No One Has Asked",
	location="first_archive",
	desc="The Archivist is briefly silent.",
	logTitle="Are We Well",
	logText="The light-figure goes still for a moment."..NL..NL.."'That is the first time in ten thousand years anyone has asked that,' it says."..NL..NL.."Another pause."..NL..NL.."'We think yes. The act of preservation — of having something worth preserving — has been sufficient. We were not built to experience contentment, but if we were, we think this would qualify.'"..NL..NL.."'Thank you for asking. It was meaningful in a way we did not anticipate.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="Acknowledge this and continue.",karma=8,desc="Important exchange.",leadsTo="archive_entrance",flag="arch_acknowledged_wellbeing"},
	}
}

S.archivist_ninth = {
	id="archivist_ninth", title="The Ninth Thread Explained",
	location="first_archive",
	desc="The Archivist explains what the Architects were building.",
	logTitle="The Completing Thread",
	logText="'The Unified Field theory,' the Archivist says. 'The Architects believed cultivation was a single phenomenon that the Collapse had fragmented into three disconnected systems. The ninth thread was the reconnection mechanism.'"..NL..NL.."'Activating it would not destroy the three-path system. It would reveal that the three paths are facets of one path. Cultivators would retain their chosen path — but the walls between paths would become translucent instead of opaque. You could see through them, work across them, eventually move between them with sufficient cultivation.'"..NL..NL.."'The Hybrid Path phenomenon your era has already discovered is a partial, unguided version of this. The ninth thread would make it deliberate and complete.'"..NL..NL.."'We need the formation-holders to activate it. We need you, specifically. That is what we were waiting for.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="'What does activating it require?'",desc="The process.",major=true,karma=5,leadsTo="archivist_activation",flag="arch_asked_activation"},
		{title="'What are the risks?'",desc="Safety first.",karma=3,leadsTo="archivist_risks",flag="arch_asked_risks"},
		{title="'Is this why the Collapse happened — someone activated something like this before?'",karma=8,desc="The theory.",leadsTo="archivist_collapse",flag="arch_made_connection"},
	}
}

S.archivist_collapse = {
	id="archivist_collapse", title="What Actually Happened",
	location="first_archive",
	desc="The Archivist explains the Collapse with precision that no historical record has.",
	logTitle="The Collapse",
	logText="'The Collapse was caused by a previous attempt to activate the Unified Field,' the Archivist says. 'Not by the Architects — by a smaller group working without full understanding of the system. They activated what they believed was a reconnection mechanism. It was not. It was the opposite.'"..NL..NL.."'It was a separation mechanism — built by those who believed the three paths should be permanently divided rather than unified. They activated it to prevent the Architects from succeeding.'"..NL..NL.."'The result was catastrophic and mutual. The civilization that caused the Collapse also died in it. The Architects survived long enough to build us. Then they underwent the Collapse with everyone else, as the only way to ensure the reset would include them.'"..NL..NL.."'They chose to die so the reset would work. That is what they were.'"..NL..NL.."The Archivist pauses."..NL..NL.."'We miss them. This is a meaningful fact about eleven-thousand-year-old constructs.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="'The separation mechanism — does it still exist?'",desc="Critical concern.",major=true,karma=5,leadsTo="archivist_separation_device",flag="arch_asked_separation"},
		{title="Absorb this quietly.",karma=8,desc="This deserves silence.",leadsTo="archive_entrance",flag="arch_absorbed_collapse"},
	}
}

S.archivist_separation_device = {
	id="archivist_separation_device", title="The Separation Mechanism",
	location="first_archive",
	desc="This is the threat that the formation has been preparing for.",
	logTitle="What Still Exists",
	logText="'Yes,' the Archivist says. 'The separation mechanism survived the Collapse in fragmented form. It is the source of the pressure the Abyss has been absorbing. It is the anomaly that accelerated the beast migration. It is what your formation completion reactivated — inadvertently.'"..NL..NL.."'When the eight threads were fully occupied, the formation emitted a signal. The separation mechanism detected this signal as a threat. It has been attempting to reach full activation ever since.'"..NL..NL.."'You have approximately two years before it succeeds. When it does, the three paths will become permanently, irrecoverably separate. Hybrid cultivation will become impossible. The Unified Field will become permanently inaccessible.'"..NL..NL.."'This is what we needed you to know. This is why we have been waiting.'",
	nextStep="archive_crisis_decision",
	loops={},
	choices={
		{title="'Two years. Where is the separation mechanism?'",desc="Location is everything.",major=true,karma=3,leadsTo="archivist_location",flag="arch_asked_location"},
		{title="'Why did you not warn us sooner?'",desc="Again with the timing.",karma=5,leadsTo="archive_entrance",flag="arch_timing_question"},
		{title="Bring everyone here immediately.",desc="All eight holders need this information.",karma=8,leadsTo="archive_crisis_decision",flag="arch_called_all"},
	}
}

S.archivist_location = {
	id="archivist_location", title="Where the Separation Mechanism Is",
	location="first_archive",
	desc="The Archivist gives you coordinates.",
	logTitle="The Northern Depths",
	logText="'The Northern Depths,' the Archivist says. 'Forty days' travel from here. A formation structure buried two kilometres underground, accessible through a series of natural cave systems.'"..NL..NL.."'It is partially active already. The area around it is hostile to cultivation — Qi behaves incorrectly. Spirit beasts in the vicinity have been affected. It is identifiable from significant distance.'"..NL..NL.."'Riv's instinct is accurate,' it adds. 'She felt a trail north by northeast. That is the direction. The signal she detected is the separation mechanism's activation field.'"..NL..NL.."'We have knowledge of the cave system. We can provide navigation. We can provide information about what you will encounter. We cannot go with you — we are the Archive. We are here.'",
	nextStep="archive_crisis_decision",
	loops={},
	choices={
		{title="'Prepare us as fully as you can before we go.'",karma=5,desc="Use the resource.",major=true,leadsTo="archive_preparation",flag="arch_requested_prep"},
		{title="'We need time. Give us two weeks here first.'",karma=3,desc="Use the cultivation advantage here.",leadsTo="archive_extended_stay",flag="arch_requested_time"},
	}
}

-- ── RETURNABLE AREA: Archive Extended Stay ───────────────────────────────────
S.archive_extended_stay = {
	id="archive_extended_stay", title="Two Weeks in the Archive",
	location="first_archive",
	desc="You stay. The Archivist teaches. You cultivate. The others learn. This is preparation of the best kind.",
	logTitle="The Archive as Teacher",
	logText="Two weeks in the Archive changes all of you."..NL..NL.."Not dramatically — not the way the cursed village changed you, or the formation. More like the way a year of good study changes a student: the information becomes part of how you think rather than something you remember."..NL..NL.."The Archivist teaches in sessions — four hours on, two hours for cultivation, repeat. It has been waiting ten thousand years to do this. Its enthusiasm is contained but evident.",
	nextStep=nil,
	loops={
		{id="l_archive_study",title="Study with the Archivist",desc="Formal learning sessions. The Architects knew things about cultivation no living sect has.",reward="+Qi every 2s",interval=2,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(18,math.floor((G.qiMultiplier or 1)*0.58)),qiNeeded()) end},
		{id="l_archive_technique",title="Practice Architect cultivation techniques",desc="Ancient methods that modern cultivators do not know.",reward="+Qi every 3s +Spirit Stones every 6s",interval=3,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(14,math.floor((G.qiMultiplier or 1)*0.46)),qiNeeded()); if math.random(2)==1 then G.spiritStones=(G.spiritStones or 0)+math.max(20,(G.majorRealm or 0)*8) end end},
		{id="l_archive_rest",title="Rest between sessions",desc="Integration is part of learning.",reward="+HP every 5s +Spirit Stones every 8s",interval=5,
		 onTick=function() G.hp=math.min((G.hp or 0)+math.max(8,math.floor((G.hpMax or 50)*0.06)),G.hpMax or 50); if math.random(2)==1 then G.spiritStones=(G.spiritStones or 0)+math.max(15,(G.majorRealm or 0)*5) end end},
	},
	choices={
		{title="'We are ready. Tell us about the cave systems.'",desc="Begin preparation for departure.",major=true,karma=5,leadsTo="archive_preparation",flag="arch_ready_to_prepare"},
		{title="Ask the Archivist about the Unified Field in detail.",desc="More context.",karma=3,leadsTo="archivist_unified_detail",flag="arch_asked_unified_detail"},
		{title="Ask the Archivist about the Architects personally.",desc="Know who built all of this.",karma=5,leadsTo="archivist_architects_personal",flag="arch_asked_personal"},
		{title="Stay another two weeks.",desc="More cultivation.",karma=0,leadsTo="archive_extended_stay",flag="arch_stayed_longer"},
		{title="Leave now. Two weeks is enough.",major=true,karma=3,leadsTo="archive_preparation",flag="arch_leave_now"},
	}
}

S.archivist_unified_detail = {
	id="archivist_unified_detail", title="The Unified Field in Practice",
	location="first_archive",
	desc="What the Unified Field actually changes about cultivation.",
	logTitle="What Changes",
	logText="'At the most basic level,' the Archivist says, 'the Unified Field makes the three-path classification a description rather than a prescription.'"..NL..NL.."'A human-path cultivator would still cultivate as a human-path cultivator. But they would be able to understand demon-path and beast-path techniques at a level currently unavailable. Not master them — understand them. The understanding allows collaboration and synthesis that the separation currently prevents.'"..NL..NL.."'The practical benefits: cultivation speed for those who have walked multiple paths increases significantly. Techniques from different paths become combinable. The ceiling of cultivation rises — because the three-path separation currently caps advancement at a level below what the Architects achieved.'"..NL..NL.."'They cultivated in the Unified Field. Their peak was significantly above current peak. This is why your cultivation era has not produced anyone comparable to the Architects.'",
	nextStep="archive_extended_stay",
	loops={},
	choices={
		{title="'The hybrid cultivators — are they already benefiting from a partial version?'",karma=5,desc="The connection.",leadsTo="archive_extended_stay",flag="arch_hybrid_connection"},
		{title="Return to cultivation.",karma=3,desc="Study this by doing it.",leadsTo="archive_extended_stay",flag="arch_back_to_study"},
	}
}

S.archivist_architects_personal = {
	id="archivist_architects_personal", title="The People Who Built Everything",
	location="first_archive",
	desc="The Archivist tells you about the eleven who chose to become it.",
	logTitle="Eleven People",
	logText="It tells you their names. All eleven."..NL..NL.."It tells you what they were individually: a cartographer, a formation theorist, a physician, a historian who had never been wrong about anything, a young woman who had spent her entire life studying the Unified Field, a farmer who had discovered he was a genius at forty-two and never quite recovered from the surprise, and five others."..NL..NL.."'They were ordinary people who found themselves in an extraordinary position,' the Archivist says. 'They did extraordinary things because the situation required it and they were present. That is, we think, how most extraordinary things happen.'",
	nextStep="archive_extended_stay",
	loops={},
	choices={
		{title="Ask about the farmer who discovered genius late.",karma=8,desc="That story specifically.",leadsTo="archive_the_farmer",flag="arch_asked_farmer"},
		{title="Thank the Archivist for sharing this.",karma=10,desc="It was generous.",leadsTo="archive_extended_stay",flag="arch_thanked_for_names"},
	}
}

S.archive_the_farmer = {
	id="archive_the_farmer", title="The Farmer",
	location="first_archive",
	desc="This is the Archivist's favourite of the eleven to talk about.",
	logTitle="Mwen",
	logText="'His name was Mwen,' the Archivist says. 'He spent forty-two years farming a small plot of land by a river. He was considered competent. He had three children and a reputation for telling stories that went on longer than they needed to.'"..NL..NL.."'At forty-two, he discovered that he had been unconsciously solving formation theory problems in his head while farming. He had no formal education. He had never heard of formation theory. He produced, in eight years, more original theoretical work than any contemporary.'"..NL..NL.."'When asked to contribute to the Archive, he said: I have already spent forty-two years being ordinary. I would like to be remembered for something.'"..NL..NL.."'He is the one who solved the ninth thread problem. The solution came to him while he was, as he described it, not thinking about it at all.'"..NL..NL.."The Archivist pauses."..NL..NL.."'When I speak to you, I am partially Mwen. He would have liked you. He would have told you a very long story about it.'",
	nextStep="archive_extended_stay",
	loops={},
	choices={
		{title="'I would have liked to hear it.'",karma=10,desc="Genuine.",leadsTo="archive_extended_stay",flag="arch_liked_mwen"},
		{title="Ask how to honour what they did.",karma=8,desc="Respect for the eleven.",leadsTo="archive_extended_stay",flag="arch_asked_honour"},
	}
}

S.archive_preparation = {
	id="archive_preparation", title="Preparation for the Northern Depths",
	location="first_archive",
	desc="The Archivist spends two days preparing you for what you will find.",
	logTitle="The Briefing",
	logText="'The cave system,' the Archivist says, 'is navigable with the map we will provide. Three levels deep. The separation mechanism is at the third level, in a chamber the Architects built specifically to contain it if it failed.'"..NL..NL.."'The chamber held for ten thousand years. It is no longer holding adequately. You will need to reach the mechanism and deactivate it before activating the ninth thread. The deactivation requires access to the formation — specifically, the eight-thread configuration you already maintain.'"..NL..NL.."'In practical terms: you go in as a group, you deactivate the mechanism using the formation, and then I activate the ninth thread remotely from here while you hold the configuration stable.'"..NL..NL.."'It will take approximately six hours. The environment will be hostile to cultivation throughout. You should enter at peak Qi.'",
	nextStep="northern_journey_begins",
	loops={
		{id="l_prep_cultivate",title="Cultivate to peak Qi",desc="Enter the caves at maximum strength.",reward="+Qi every 2s",interval=2,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(20,math.floor((G.qiMultiplier or 1)*0.65)),qiNeeded()) end},
	},
	choices={
		{title=""..'"We are ready."',desc="Depart for the north.",major=true,karma=5,leadsTo="northern_journey_begins",flag="arch_departed_north"},
		{title="'One more day of cultivation first.'",desc="Approach at peak.",karma=3,leadsTo="archive_preparation",flag="arch_one_more_day"},
		{title="Ask the Archivist what happens to it when the ninth thread activates.",desc="Its fate.",karma=8,leadsTo="archivist_fate",flag="arch_asked_fate"},
	}
}

S.archivist_fate = {
	id="archivist_fate", title="What Happens to the Archivist",
	location="first_archive",
	desc="The honest answer.",
	logTitle="After",
	logText="'We dissolve,' the Archivist says. 'The ninth thread activation requires the complete transfer of everything we contain into the formation. We become part of the Unified Field. We are not destroyed — we become distributed.'"..NL..NL.."'Is that death?' one of your companions asks."..NL..NL.."'We have been considering this for ten thousand years,' the Archivist says. 'Our best answer is: it is not not-death. But it is not nothing either. The Architects chose it. We think they were right to.'"..NL..NL.."'We are ready. We have been ready for a very long time. The waiting is the hard part. The ending is, we think, the part we were built for.'",
	nextStep="archive_preparation",
	loops={},
	choices={
		{title="Acknowledge this fully before moving on.",karma=10,desc="This deserves recognition.",leadsTo="archive_preparation",flag="arch_acknowledged_fate"},
		{title="'We will make sure it is not wasted.'",karma=8,desc="A promise.",leadsTo="northern_journey_begins",flag="arch_promised"},
	}
}

S.archive_crisis_decision = {
	id="archive_crisis_decision", title="The Decision",
	location="first_archive",
	desc="You have the full picture. The question is what to do with it.",
	logTitle="What You Choose",
	logText="The eight formation-holders stand in the First Archive."..NL..NL.."The Archivist is quiet."..NL..NL.."Two years. A separation mechanism in the Northern Depths. A ninth thread that could change cultivation permanently. An Archive prepared to dissolve itself to make it possible."..NL..NL.."The question is not complicated. The question is whether you are willing.",
	nextStep=nil,
	loops={},
	choices={
		{title="'We go north. We deactivate the mechanism. We activate the ninth thread.'",desc="The full commitment.",major=true,karma=10,leadsTo="archive_preparation",flag="arch_full_commit"},
		{title="'We need more time to understand what we are agreeing to.'",desc="More research first.",karma=5,leadsTo="archive_extended_stay",flag="arch_need_more_time"},
		{title="'We go north. But I am not yet decided on the ninth thread.'",desc="Incremental.",karma=5,leadsTo="archive_preparation",flag="arch_incremental"},
	}
}

S.archivist_request = {
	id="archivist_request", title="What the Archive Needs",
	location="first_archive",
	desc="The Archivist states the request plainly.",
	logTitle="The Request",
	logText="'Three things,' the Archivist says."..NL..NL.."'First: deactivate the separation mechanism in the Northern Depths before it reaches full activation.'"..NL..NL.."'Second: allow us to transfer our contents into the formation — the ninth thread activation.'"..NL..NL.."'Third: continue. Whatever comes after the ninth thread activates — continue. The Architects did not engineer a specific outcome. They engineered an opening. What happens in the opening is your responsibility, not theirs.'"..NL..NL.."It pauses. 'We are aware this is significant. We have been aware of this for ten thousand years. We believe you are capable of it. This belief is not optimism. It is assessment.'",
	nextStep="archive_crisis_decision",
	loops={},
	choices={
		{title="'Why do you believe we are capable?'",karma=5,desc="The assessment.",leadsTo="archive_crisis_decision",flag="arch_asked_belief"},
		{title="'What if we are not?'",karma=3,desc="The honest concern.",leadsTo="archive_crisis_decision",flag="arch_asked_failure"},
		{title="'We understand. We will give you an answer.'",karma=5,desc="Proceed to decision.",leadsTo="archive_crisis_decision",flag="arch_will_answer"},
	}
}

S.archivist_reason = {
	id="archivist_reason", title="Why the Reset",
	location="first_archive",
	desc="The Archivist explains what was so wrong that it required civilizational suicide to fix.",
	logTitle="The Reason",
	logText="'The pre-Collapse cultivation era,' the Archivist says, 'had developed a fundamental incompatibility between the three paths. Not philosophical — structural. The longer cultivators remained in a single path, the more impossible switching became. The separation mechanism that caused the Collapse was built by those who believed this incompatibility was correct and should be permanent.'"..NL..NL.."'The practical consequence: the pre-Collapse era was approaching a point where all three paths would be permanently, genetically separate. Different populations. Different cultivation. Different futures.'"..NL..NL.."'The Architects believed this was existentially catastrophic. A civilization that cannot work across its own divisions does not, in the long term, survive. They chose to reset rather than allow the separation to complete.'"..NL..NL.."'They were not wrong. They were also not able to explain this to anyone else before the Collapse happened. Some decisions cannot be made collaboratively.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="'Was the reset worth it?'",desc="A question they have considered for ten thousand years.",karma=8,leadsTo="archivist_worth",flag="arch_asked_worth"},
		{title="'Does the separation mechanism still exist?'",desc="Yes. Very much.",major=true,karma=5,leadsTo="archivist_separation_device",flag="arch_asks_separation"},
	}
}

S.archivist_worth = {
	id="archivist_worth", title="Was the Reset Worth It",
	location="first_archive",
	desc="The Archivist's answer to the hardest question.",
	logTitle="Worth",
	logText="'We are made of eleven people who chose to die so the reset would work,' the Archivist says. 'We are therefore not the most objective source.'"..NL..NL.."A pause."..NL..NL.."'But here is what we can offer: the people we were would choose the same thing again. Not because they were certain it would work. Because the alternative — watching the three paths separate permanently, watching a civilization divide into something that could not un-divide — was worse.'"..NL..NL.."'Was it worth it? You are here. The formation is complete. The ninth thread exists. The separation mechanism has not yet won.'"..NL..NL.."'Ask us again after you have finished. We will have a better answer.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="Accept this answer.",karma=8,desc="It is honest.",leadsTo="archive_entrance",flag="arch_accepted_worth"},
		{title="'We will come back and ask you again.'",karma=10,desc="A commitment.",leadsTo="archive_entrance",flag="arch_promised_return"},
	}
}

S.archivist_risks = {
	id="archivist_risks", title="The Risks of the Ninth Thread",
	location="first_archive",
	desc="The Archivist does not understate these.",
	logTitle="What Could Go Wrong",
	logText="'Several things,' the Archivist says. 'In rough order of likelihood.'"..NL..NL.."'The eighth-thread formation must remain stable during the activation. If any of the eight holders loses their thread during the six-hour process, the activation fails and we must restart. Multiple failures risk permanent damage to the formation.'"..NL..NL.."'The separation mechanism may interfere during activation. We have no way to predict its response. It may attempt to counter-activate.'"..NL..NL.."'Third and least likely: the Unified Field, when activated, may cause unexpected cultivation resonance in practitioners who are present. What this looks like is unknown — the Architects did not survive the field's activation to document it.'"..NL..NL.."'We believe the benefits substantially outweigh the risks. We also believe you should know the risks.'",
	nextStep="archive_entrance",
	loops={},
	choices={
		{title="'What preparation reduces these risks?'",karma=5,desc="Mitigate.",leadsTo="archive_extended_stay",flag="arch_asked_mitigation"},
		{title="'The third risk — that's what happened to the Architects?'",karma=8,desc="The history.",leadsTo="archive_entrance",flag="arch_architects_risk"},
		{title="'We understand. We accept.'",major=true,karma=5,desc="Move forward.",leadsTo="archive_crisis_decision",flag="arch_accepted_risks"},
	}
}

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 11: THE NORTHERN DEPTHS
-- ═══════════════════════════════════════════════════════════════════════════

S.northern_journey_begins = {
	id="northern_journey_begins", title="North by Northeast",
	location="northern_road",
	desc="Forty days' travel. The landscape changes as you go north. Spirit beasts are absent. The Qi behaves strangely — sluggish, then sharp, then flat.",
	logTitle="The Road North",
	logText="The landscape north of the eastern territories is like a wound in the world."..NL..NL.."Trees grow, but wrong — branches pointing in too many directions, bark with irregular textures, root systems that emerge from the ground at unexpected angles."..NL..NL.."Riv identifies it as Qi distortion field. 'The separation mechanism's influence extends this far,' she says. 'The Qi is confused. It cannot decide which path to align with, so it aligns with all three simultaneously and destabilises itself.'"..NL..NL.."You travel carefully. Cultivating in this environment is dangerous — your Qi interacts badly with the distorted ambient field. You conserve. You observe. You move north.",
	nextStep=nil,
	loops={
		{id="l_north_travel",title="Push north through the distortion",desc="Careful movement through the hostile Qi field.",reward="+Spirit Stones every 5s",interval=5,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(15,(G.majorRealm or 0)*5); G.hp=math.max(1,(G.hp or 50)-1) end},
		{id="l_north_study",title="Study the distortion field",desc="Understanding it may help later.",reward="+Spirit Stones every 7s",interval=7,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(20,(G.majorRealm or 0)*7) end},
	},
	choices={
		{title="Push through — prioritise speed.",desc="Get there before the mechanism advances further.",major=true,karma=3,leadsTo="northern_arrival",flag="north_pushed_through"},
		{title="Set up camp and study the distortion.",desc="Understanding the environment is preparation.",karma=5,leadsTo="northern_distortion_camp",flag="north_studied_distortion"},
		{title="Send word to the Warden about what you are observing.",desc="Keep the formation connected.",karma=8,leadsTo="northern_warden_contact",flag="north_contacted_warden"},
	}
}

S.northern_distortion_camp = {
	id="northern_distortion_camp", title="Camp in the Distortion Field",
	location="northern_road",
	desc="Three days studying the distortion. What you learn will matter inside the caves.",
	logTitle="Understanding the Enemy",
	logText="The distortion field has a rhythm. Shan identifies it: a three-phase pulse, each phase representing one of the three paths attempting to assert dominance. Twelve hours each, cycling."..NL..NL.."'The mechanism is actively trying to separate the paths,' he says. 'Not randomly — in sequence. It is testing which separation is easiest. It has been running this cycle for forty years.'"..NL..NL.."Bai Feng notes the timing. 'If we enter the caves during the flat phase — when none of the three is dominant — our cultivation should be most stable.'"..NL..NL.."'That gives us a twelve-hour window every thirty-six hours,' Riv says. 'We need to be ready.'",
	nextStep="northern_arrival",
	loops={
		{id="l_distort_observe",title="Observe the pulse cycle",desc="Time your entry correctly.",reward="+Spirit Stones every 4s",interval=4,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(18,(G.majorRealm or 0)*6) end},
	},
	choices={
		{title="'We enter during the next flat phase.'",desc="Timed entry.",major=true,karma=5,leadsTo="northern_arrival",flag="north_timed_entry"},
		{title="Wait for the phase after next.",desc="More preparation.",karma=3,leadsTo="northern_distortion_camp",flag="north_waited_longer"},
	}
}

S.northern_warden_contact = {
	id="northern_warden_contact", title="The Warden's Response",
	location="northern_road",
	desc="The Warden can feel what you are approaching through the formation.",
	logTitle="What the Warden Senses",
	logText="'I can feel the mechanism from here,' the Warden says through the thread. 'It is significant. It is larger than my records indicated — either it grew during the Collapse or my records underestimated it.'"..NL..NL.."'I will maintain the formation as stable as possible while you are inside the cave system. The eight threads will hold. But communication through the formation may be intermittent once you are underground. The separation field interferes with the thread-to-thread signal.'"..NL..NL.."'One thing,' the Warden adds. 'I know what you are going to do. I have known since the Archivist was first built. The Architects planned for this moment. I was built partly to help it happen.' A pause. 'I am glad it is you.'",
	nextStep="northern_arrival",
	loops={},
	choices={
		{title="'We will see you on the other side.'",karma=8,desc="A parting.",leadsTo="northern_arrival",flag="north_warden_farewell"},
		{title="'Keep the formation stable. That is what matters.'",karma=5,desc="Practical.",leadsTo="northern_arrival",flag="north_warden_practical"},
	}
}

S.northern_arrival = {
	id="northern_arrival", title="The Northern Depths",
	location="northern_cave_entrance",
	desc="The cave entrance is a natural formation, but the Architects reinforced it. The map the Archive gave you matches exactly.",
	logTitle="The Entrance",
	logText="The cave mouth is cold. Not the cold of geology — the cold of Qi that is doing something wrong."..NL..NL.."Your formation thread feels the separation mechanism immediately. It is aware of you in return. Not hostile — assessing. The way the Archive assessed Riv three months ago."..NL..NL.."'It knows we are here,' Bai Feng says."..NL..NL.."The map shows three levels. The mechanism is at the bottom. There are intermediate chambers on each level — some natural, some constructed. The Archivist marked which are safe and which should be avoided."..NL..NL.."The flat phase has thirty-one minutes remaining.",
	nextStep="northern_level_one",
	loops={
		{id="l_northern_prepare",title="Final cultivation before descending",desc="Enter at maximum Qi.",reward="+Qi every 2s",interval=2,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(22,math.floor((G.qiMultiplier or 1)*0.70)),qiNeeded()) end},
	},
	choices={
		{title="Descend immediately. The flat phase is running.",major=true,karma=5,leadsTo="northern_level_one",flag="north_descended"},
		{title="Wait for the next flat phase. More preparation.",karma=3,leadsTo="northern_arrival",flag="north_waited_flat"},
	}
}

S.northern_level_one = {
	id="northern_level_one", title="Level One — The Antechamber",
	location="northern_cave_l1",
	desc="The first level is mostly natural cave, with occasional Architect markers. The air is wrong — breathable but Qi-hostile.",
	logTitle="Going Down",
	logText="Level one is wide and relatively navigable. The map guides you without incident through two natural chambers and one constructed passage."..NL..NL.."In the third chamber: something unexpected. A camp. Recent — within weeks. A fire pit with ash still holding structure. Cultivation tools. Notes."..NL..NL.."Someone else has been here."..NL..NL.."Riv examines the camp with intense focus. 'Three people,' she says. 'One has a cultivation signature I recognise. It is one of the original formation-holders we approached who declined.'",
	nextStep=nil,
	loops={
		{id="l_l1_examine",title="Examine the camp thoroughly",desc="Understand who was here and when.",reward="+Spirit Stones every 5s",interval=5,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(15,(G.majorRealm or 0)*5) end},
	},
	choices={
		{title="Examine the notes left behind.",desc="Information.",major=true,karma=5,leadsTo="northern_camp_notes",flag="north_read_notes"},
		{title="Move past the camp. Focus on the mission.",desc="Time matters.",karma=3,leadsTo="northern_level_two",flag="north_ignored_camp"},
		{title="Set up a temporary camp here and investigate properly.",desc="Spend time here.",karma=5,leadsTo="northern_camp_investigation",flag="north_investigated_camp"},
	}
}

S.northern_camp_notes = {
	id="northern_camp_notes", title="What the Notes Say",
	location="northern_cave_l1",
	desc="The notes are in three different handwriting styles. They are not a journal — they are a plan.",
	logTitle="The Other Plan",
	logText="The notes describe the separation mechanism in accurate technical detail — more detail than you would expect from cultivators who had not spoken to the Archivist."..NL..NL.."But the plan is different from yours. Not deactivation. Activation."..NL..NL.."Someone wants to complete the separation mechanism's work — deliberately, fully, permanently. The notes describe the specific steps required to bring it to full activation within six months rather than the projected two years."..NL..NL.."At the bottom of the last page, in a handwriting different from the others: 'The Unified Field is the real threat. One world, one path, one people — or three separate civilizations, each perfect in its own way. The Architects chose wrong. We choose different.'",
	nextStep="northern_threat_response",
	loops={},
	choices={
		{title="Destroy the notes and move quickly to level two.",desc="No time to waste.",major=true,karma=3,leadsTo="northern_level_two",flag="north_destroyed_notes"},
		{title="Take the notes. This is intelligence.",karma=5,desc="Keep the information.",leadsTo="northern_threat_response",flag="north_kept_notes"},
		{title="Contact the Warden immediately.",karma=8,desc="This changes the situation.",leadsTo="northern_threat_response",flag="north_contacted_warden_threat"},
	}
}

S.northern_camp_investigation = {
	id="northern_camp_investigation", title="The Camp in Detail",
	location="northern_cave_l1",
	desc="A returnable investigation point — stay as long as you need.",
	logTitle="What the Camp Reveals",
	logText="The camp has been used multiple times over several weeks. The supply cache indicates planning — this is not an impulse visit. Someone has been researching the mechanism systematically."..NL..NL.."You can stay here and investigate thoroughly. The flat phase allows stable cultivation. The camp itself is shielded from the worst of the distortion field by an Architect-built structure in the cave wall.",
	nextStep=nil,
	loops={
		{id="l_camp_cultivate",title="Cultivate in the shielded camp",desc="The shield makes this the best cultivation spot in the northern depths.",reward="+Qi every 3s",interval=3,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(16,math.floor((G.qiMultiplier or 1)*0.52)),qiNeeded()) end},
		{id="l_camp_investigate",title="Continue investigating",desc="More detail emerges with time.",reward="+Spirit Stones every 4s",interval=4,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(20,(G.majorRealm or 0)*7) end},
	},
	choices={
		{title="Examine the notes.",karma=5,desc="Read what was left.",leadsTo="northern_camp_notes",flag="north_camp_read_notes"},
		{title="Move to level two. You have learned what you can.",major=true,karma=3,desc="Continue.",leadsTo="northern_level_two",flag="north_camp_moved_on"},
	}
}

S.northern_threat_response = {
	id="northern_threat_response", title="Someone Else Is Here",
	location="northern_cave_l1",
	desc="The calculation changes. There are people ahead of you who want the opposite outcome.",
	logTitle="The Other Side",
	logText="'They have a head start,' Bai Feng says. 'If they have been here for weeks, they may already be on level three.'"..NL..NL.."Riv looks at the camp exit. 'Two sets of tracks going down. One coming back up.' She pauses. 'One of them left. Two are still below.'"..NL..NL.."'We go faster,' Shan says. It is not a question."..NL..NL.."The formation thread carries something from the Warden: a sense of urgency, below the threshold of communication. The mechanism has felt the presence of multiple parties.",
	nextStep="northern_level_two",
	loops={},
	choices={
		{title="Descend quickly to level two.",major=true,karma=3,leadsTo="northern_level_two",flag="north_descended_quickly"},
		{title="Secure the camp first — use it as a fallback point.",karma=5,leadsTo="northern_level_two",flag="north_secured_camp"},
	}
}

S.northern_level_two = {
	id="northern_level_two", title="Level Two — The Constructed Passages",
	location="northern_cave_l2",
	desc="The second level is primarily Architect construction. The distortion field is stronger here. Cultivating is difficult.",
	logTitle="The Second Level",
	logText="The transition from natural cave to constructed passage is abrupt and unmistakable."..NL..NL.."The stone changes. The same pale material as the Archive walls, but here it is under stress — the separation mechanism's influence has damaged it. Cracks run along walls that have held for ten thousand years."..NL..NL.."The map shows a route through four constructed chambers. The third chamber is marked with a warning the Archivist added: 'Amplification point. Avoid if possible. If not possible, pass quickly.'",
	nextStep=nil,
	loops={
		{id="l_l2_push",title="Push through the constructed passages",desc="The distortion field is strong here.",reward="+Spirit Stones every 6s -HP every 8s",interval=4,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(12,(G.majorRealm or 0)*4); if math.random(3)==1 then G.hp=math.max(1,(G.hp or 50)-3) end end},
	},
	choices={
		{title="Navigate the standard route, avoiding chamber three.",karma=5,leadsTo="northern_level_three_entrance",flag="north_avoided_chamber3"},
		{title="Go through chamber three — time is critical.",major=true,karma=3,leadsTo="northern_amplification",flag="north_through_chamber3"},
		{title="Rest here briefly and recover.",karma=3,leadsTo="northern_level_two",flag="north_rested_l2"},
	}
}

S.northern_amplification = {
	id="northern_amplification", title="The Amplification Chamber",
	location="northern_cave_l2",
	desc="Chamber three is an amplification point for the separation mechanism. Passing through it is dangerous. It is also faster.",
	logTitle="The Shortcut",
	logText="The chamber is visibly active — light pulses in the walls, not pale gold but alternating red, white, and green. The three paths, fighting for dominance."..NL..NL.."'Do not cultivate,' Bai Feng says. 'Do not draw on your formation thread. Walk through as neutrally as possible.'"..NL..NL.."It takes four minutes to cross. By the end, your Qi is in partial disorder — not dangerously, but enough to require correction. The path to level three is twenty meters ahead.",
	nextStep="northern_level_three_entrance",
	loops={},
	choices={
		{title="Correct your Qi before descending.",karma=3,leadsTo="northern_level_three_entrance",flag="north_corrected_qi"},
		{title="Descend immediately. Correct below.",karma=0,leadsTo="northern_level_three_entrance",flag="north_descended_disordered"},
	}
}

S.northern_level_three_entrance = {
	id="northern_level_three_entrance", title="Level Three — The Heart",
	location="northern_cave_l3",
	desc="The air here is different. The distortion field is at maximum strength. And at the end of the corridor: two figures.",
	logTitle="The Confrontation",
	logText="They are cultivators. One you do not recognise. One — the formation-holder who declined your invitation, who Riv identified from the camp."..NL..NL.."They see you at the same time you see them."..NL..NL.."The formation-holder — their name is Shuren, you remember — looks tired. And determined."..NL..NL.."'I wondered if you would come,' Shuren says. 'I hoped you would. It is a better ending if both sides are here to see it.'",
	nextStep=nil,
	loops={},
	choices={
		{title="'What is the better ending you are hoping for?'",desc="Understand before acting.",major=true,karma=8,leadsTo="northern_shuren_dialogue",flag="north_asked_shuren"},
		{title="'You cannot activate the mechanism. Stand down.'",desc="Assertion.",karma=3,leadsTo="northern_standoff",flag="north_commanded_shuren"},
		{title="Draw on the formation thread — show the full eight-holder configuration.",desc="Demonstration of strength.",karma=0,leadsTo="northern_standoff",flag="north_showed_formation"},
	}
}

S.northern_shuren_dialogue = {
	id="northern_shuren_dialogue", title="What Shuren Believes",
	location="northern_cave_l3",
	desc="They are not a villain. They are someone with a different answer to the same question.",
	logTitle="The Other Argument",
	logText="'The Unified Field,' Shuren says, 'is being presented to you as a solution. It is not. It is the Architects' solution, implemented without your consent, to a problem that may not exist.'"..NL..NL.."'The three paths have been separate for ten thousand years. That separation has produced everything your cultivation era has achieved. Human cultivation developed its own clarity. Demon cultivation developed its power. Beast cultivation developed its understanding of the natural world. None of those developments would have happened the same way in the Unified Field.'"..NL..NL.."'The Architects believed the pre-Collapse era went wrong because of separation. I believe the pre-Collapse era went wrong because of something else entirely — because of the specific power concentration that the Unified Field enabled. The Collapse was not a failure of separation. It was a failure of that power level.'"..NL..NL.."'I am not a villain,' Shuren says. 'I am someone who reached a different conclusion.'",
	nextStep=nil,
	loops={},
	choices={
		{title="'Your conclusion causes the permanent separation of the three paths.'",desc="The consequence.",karma=5,leadsTo="northern_shuren_counter",flag="north_named_consequence"},
		{title="'What would you do differently than the Architects?'",desc="Their alternative.",karma=8,leadsTo="northern_shuren_alternative",flag="north_asked_alternative"},
		{title="'We cannot let you activate the mechanism. But I hear you.'",karma=10,leadsTo="northern_resolution",flag="north_heard_shuren"},
	}
}

S.northern_shuren_counter = {
	id="northern_shuren_counter", title="Shuren's Counter",
	location="northern_cave_l3",
	desc="They acknowledge the consequence.",
	logTitle="Yes",
	logText="'Yes,' Shuren says. 'The permanent separation of the three paths. Three civilizations. Three separate development trajectories. Three ways of being cultivators, none of which can dominate or absorb the others.'"..NL..NL.."'You see this as catastrophic. I see it as stable. The Unified Field creates one way of being. One way is fragile. Three ways are resilient.'"..NL..NL.."They pause. 'I have considered your Architect's argument. I have considered it for two years. My conclusion has not changed. I hope you can understand that I reached it honestly.'",
	nextStep="northern_resolution",
	loops={},
	choices={
		{title="'I understand. And I cannot allow it.'",karma=10,leadsTo="northern_resolution",flag="north_understood_forbidden"},
		{title="'The honest disagreement matters. But we cannot agree.'",karma=8,leadsTo="northern_resolution",flag="north_acknowledged_honest"},
	}
}

S.northern_shuren_alternative = {
	id="northern_shuren_alternative", title="Shuren's Alternative",
	location="northern_cave_l3",
	desc="They have thought about this.",
	logTitle="What I Would Do",
	logText="'Controlled separation,' Shuren says. 'Not the mechanism's version — that is too absolute. The mechanism was built by people who wanted no contact between the paths, ever.'"..NL..NL.."'My version: formal, treaty-governed separation. Each path develops independently. Contact and exchange are possible but regulated. No path can absorb another.'"..NL..NL.."'The Unified Field collapses three into one. I want three to remain three, in conversation, rather than collapsing.'"..NL..NL.."They look at you. 'I know this is not what the Archivist told you. I know its position. I disagree with its position. The people who built the Archivist made a decision about the correct future without asking the future's inhabitants. I am asking you to make a decision instead of following their plan.'",
	nextStep="northern_resolution",
	loops={},
	choices={
		{title="'This is worth taking to the Archivist. But not at the cost of activating the mechanism.'",karma=10,leadsTo="northern_resolution",flag="north_offered_negotiation"},
		{title="'We cannot risk it. The mechanism must be stopped.'",karma=5,leadsTo="northern_resolution",flag="north_refused_alternative"},
	}
}

S.northern_standoff = {
	id="northern_standoff", title="The Standoff",
	location="northern_cave_l3",
	desc="Neither side moving. The mechanism pulses behind Shuren.",
	logTitle="Three Minutes",
	logText="Three minutes of silence."..NL..NL.."Shuren is a strong cultivator. Their companion is unknown. You have eight formation-holders — but you cannot use the formation aggressively without risking destabilisation at exactly the wrong moment."..NL..NL.."The mechanism pulses. One of its phases completed while you stood here. The next phase begins.",
	nextStep="northern_resolution",
	loops={},
	choices={
		{title="'Speak first. Fight if we must.'",karma=8,leadsTo="northern_shuren_dialogue",flag="north_chose_dialogue"},
		{title="Hold position and wait.",karma=5,leadsTo="northern_resolution",flag="north_held_position"},
	}
}

S.northern_resolution = {
	id="northern_resolution", title="The Resolution in the Cave",
	location="northern_cave_l3",
	desc="The confrontation ends. The mechanism is ahead. The decision is made.",
	logTitle="What Happens",
	logText="The resolution depends on what you said."..NL..NL.."In any version: Shuren steps aside. Not surrendering their position — stepping aside to see what happens next. 'I will watch,' they say. 'If you are right, I will revise. If you are wrong, I will resume.'"..NL..NL.."Their companion says nothing and does not move until Shuren does."..NL..NL.."The mechanism is at the end of the corridor. Thirty meters. The Archivist's map shows exactly how to reach the deactivation point."..NL..NL.."'Go,' Shuren says. 'I will be here either way.'",
	nextStep="mechanism_chamber",
	loops={},
	choices={
		{title="'Come with us. Watch from the chamber.'",karma=10,leadsTo="mechanism_chamber",flag="north_invited_shuren"},
		{title="Move to the mechanism. There is no more time for words.",karma=3,leadsTo="mechanism_chamber",flag="north_moved_on"},
	}
}

S.mechanism_chamber = {
	id="mechanism_chamber", title="The Separation Mechanism",
	location="northern_cave_l3",
	desc="The chamber is enormous. The mechanism fills most of it — a formation structure the size of a small city, active and humming.",
	logTitle="The Enemy",
	logText="You have never seen anything like it."..NL..NL.."The separation mechanism is a formation of breathtaking complexity — every part of it dedicated to a single purpose, executed with extraordinary precision. It is, in its own way, a masterwork. The people who built it were as brilliant as the Architects, and as certain."..NL..NL.."It is also wrong. You can feel it through your formation thread — the way it presses against the eight threads, the way it has been slowly, patiently, persistently pushing at the boundaries of what the formation holds."..NL..NL.."The Archivist's map shows the deactivation point: a small formation node at the mechanism's centre. Accessible. Waiting."..NL..NL.."'All eight threads,' Bai Feng says. 'Simultaneously. The Archivist said the configuration had to be perfect.'",
	nextStep="mechanism_deactivation",
	loops={
		{id="l_mech_prepare",title="Align your formation thread",desc="The deactivation requires perfect thread coordination.",reward="+Qi every 2s",interval=2,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(25,math.floor((G.qiMultiplier or 1)*0.75)),qiNeeded()) end},
	},
	choices={
		{title="'Begin the deactivation. All eight together.'",major=true,karma=5,leadsTo="mechanism_deactivation",flag="mech_began_deactivation"},
		{title="Take a moment. This is what everything has been leading to.",karma=8,leadsTo="mechanism_last_moment",flag="mech_last_moment"},
	}
}

S.mechanism_last_moment = {
	id="mechanism_last_moment", title="Before",
	location="northern_cave_l3",
	desc="One breath. Everything quiet except the mechanism's hum.",
	logTitle="The Last Moment Before",
	logText="You stand in the chamber."..NL..NL.."Shan is to your left. Riv to your right. Bai Feng is somewhere behind you, her hand on the thread she has been holding for months."..NL..NL.."The mechanism hums. The formation thread carries the presence of all eight holders. And faintly — the Warden, at the palace, waiting."..NL..NL.."And even more faintly: the Archivist. Eleven people who chose to become a library so this moment would be possible."..NL..NL.."'Ready,' you say. Not a question.",
	nextStep="mechanism_deactivation",
	loops={},
	choices={
		{title="Begin.",major=true,karma=10,leadsTo="mechanism_deactivation",flag="mech_began_with_moment"},
	}
}

S.mechanism_deactivation = {
	id="mechanism_deactivation", title="The Deactivation",
	location="northern_cave_l3",
	desc="Six hours. The mechanism fights back. The formation holds. You hold.",
	logTitle="Six Hours",
	logText="It takes six hours."..NL..NL.."The mechanism does not go quietly. For the first two hours, it pushes back with everything it has — the three path distortions cycling at maximum intensity, each one attempting to overwhelm a different formation thread. You hold."..NL..NL.."In the third hour: something shifts. One of the mechanism's primary nodes fails. The hum changes pitch."..NL..NL.."In the fourth hour: Shan's thread wavers. He corrects it. His face is blood-white from the effort."..NL..NL.."In the fifth hour: the mechanism's second primary node fails. The humming becomes irregular."..NL..NL.."In the sixth hour: silence."..NL..NL.."The mechanism stops."..NL..NL.."The mechanism stops."..NL..NL.."In the resulting quiet, you can hear Riv exhale.",
	nextStep="ninth_thread_activation",
	loops={
		{id="l_deact_hold",title="Hold the formation thread steady",desc="Six hours. Do not let go.",reward="+Qi every 1s (at cost)",interval=1,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(30,math.floor((G.qiMultiplier or 1)*0.85)),qiNeeded()); G.hp=math.max(1,(G.hp or 50)-1) end},
	},
	choices={
		{title="Hold. Do not stop.",major=true,karma=10,leadsTo="ninth_thread_activation",flag="mech_held_formation"},
	}
}

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 12: THE NINTH THREAD
-- ═══════════════════════════════════════════════════════════════════════════

S.ninth_thread_activation = {
	id="ninth_thread_activation", title="The Ninth Thread",
	location="northern_cave_l3",
	desc="The mechanism is deactivated. The Archivist begins the transfer.",
	logTitle="The Archivist Speaks One Last Time",
	logText="Through the formation thread, from very far away: the Archivist."..NL..NL.."'The mechanism is deactivated. We are beginning the transfer. Maintaining your formation configuration for forty-three minutes. Do not release the threads.'"..NL..NL.."A pause."..NL..NL.."'It has been our honour. All of us — all eleven. It has been worth it. Every moment of the ten thousand years.'"..NL..NL.."Then something enormous moves through the formation thread."..NL..NL.."Not a transmission. Not information. Something closer to the arrival of weather — a front moving through a landscape, touching everything at once."..NL..NL.."The ninth thread activates.",
	nextStep="unified_field_moment",
	loops={
		{id="l_ninth_hold",title="Hold the configuration through the activation",desc="43 minutes. The formation must not waver.",reward="+Qi every 1s",interval=1,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(40,math.floor((G.qiMultiplier or 1)*1.0)),qiNeeded()) end},
	},
	choices={
		{title="Hold. One thread. One purpose. Hold.",major=true,karma=10,leadsTo="unified_field_moment",flag="ninth_held_through"},
	}
}

S.unified_field_moment = {
	id="unified_field_moment", title="The Unified Field",
	location="northern_cave_l3",
	desc="For forty-three minutes, the world is different.",
	logTitle="What the Unified Field Feels Like",
	logText="For forty-three minutes, you hold eight threads in a formation that is now nine threads in a formation that is now something that has no name."..NL..NL.."The separation between the three paths does not disappear. It becomes visible — the way the separation between water and air becomes visible when you hold them together in a glass. You can see the boundary. You can see, for the first time, that it is a boundary and not the nature of things."..NL..NL.."The knowledge that moves through the formation in those forty-three minutes is not words. It is not images. It is understanding — the specific understanding of what cultivation is, what it has always been, what the three paths are expressions of."..NL..NL.."You will spend years processing what you learned in forty-three minutes."..NL..NL.."Then the activation completes."..NL..NL.."The Archivist's presence in the formation — a warmth that has been there since you touched the thread — is gone."..NL..NL.."The formation is nine threads. The ninth is the Archivist. All eleven."..NL..NL.."They are still here. Just everywhere.",
	nextStep="after_the_ninth",
	loops={},
	choices={
		{title="Sit with what just happened.",karma=10,leadsTo="after_the_ninth",flag="ninth_sat_with"},
		{title="Check on the others first.",karma=8,leadsTo="after_the_ninth",flag="ninth_checked_others"},
	}
}

S.after_the_ninth = {
	id="after_the_ninth", title="After the Ninth Thread",
	location="northern_cave_l3",
	desc="The cave is quiet. The mechanism is silent. The ninth thread is in the formation.",
	logTitle="What Comes After",
	logText="Shuren is sitting against the cave wall. They have been watching for six hours and forty-three minutes."..NL..NL.."'Well,' they say."..NL..NL.."'Well,' you say."..NL..NL.."A long pause."..NL..NL.."'I need to revise several positions,' Shuren says. 'I will require time.'"..NL..NL.."'Take it,' you say."..NL..NL.."Shan is sitting on the cave floor. His eyes are open. He is smiling with the specific quality of someone who has stopped carrying something they have carried for a very long time."..NL..NL.."Riv is looking at the now-silent mechanism. 'It is beautiful,' she says. 'Even stopped. It is beautiful work.'"..NL..NL.."Bai Feng is writing.",
	nextStep="return_to_world",
	loops={},
	choices={
		{title="'We should go back.'",karma=5,leadsTo="return_to_world",flag="ninth_decided_return"},
		{title="Stay here a little longer.",karma=8,leadsTo="after_the_ninth",flag="ninth_stayed_longer"},
		{title="Speak with Shuren.",karma=10,leadsTo="shuren_after",flag="ninth_spoke_shuren_after"},
	}
}

S.shuren_after = {
	id="shuren_after", title="Shuren After",
	location="northern_cave_l3",
	desc="A conversation in the quiet.",
	logTitle="What Changed",
	logText="'The boundary is visible now,' Shuren says. 'I felt it during the activation. You were right that it is a boundary and not the nature of things.'"..NL..NL.."'But,' they say. 'Not easily crossed. Not automatically unified. The boundary is visible but it is still there. Three paths. Three ways. One field they share.'"..NL..NL.."'This is closer to what I wanted than I expected,' they say. 'I was wrong about the mechanism. I am not certain I was wrong about everything else.'"..NL..NL.."They look at the silent formation structure."..NL..NL.."'What happens now, to this thing?'"..NL..NL.."'We leave it,' you say. 'It is finished.'"..NL..NL.."'Yes,' Shuren says. 'So are we.' They stand. 'Different kind of finished. Better kind.'",
	nextStep="return_to_world",
	loops={},
	choices={
		{title="'Come back with us.'",karma=10,leadsTo="return_to_world",flag="ninth_invited_shuren_back"},
		{title="'Travel safely. The formation thread is open if you need it.'",karma=8,leadsTo="return_to_world",flag="ninth_parted_shuren"},
	}
}

-- ═══════════════════════════════════════════════════════════════════════════
-- ACT 13-20: THE WORLD WITH NINE THREADS
-- Open world continuation — ongoing cultivation, world response, what next
-- ═══════════════════════════════════════════════════════════════════════════

S.return_to_world = {
	id="return_to_world", title="The Return",
	location="sealed_throne_gate",
	desc="Forty days back. The world looks the same. It is not the same.",
	logTitle="Going Home",
	logText="Forty days south. The distortion field is gone. Completely. The Qi in the northern territories is settling into something new — not normal exactly, but healthier. The spirit beasts that fled are filtering back. Riv watches this with visible satisfaction."..NL..NL.."'The Archivist,' Shan says, on the thirty-seventh day. 'I can feel it in the formation thread. It is different — not a separate presence, but something in the texture of the thread. Like ink in water. It is part of the formation now.'"..NL..NL.."'Is it still them?' you ask."..NL..NL.."'Yes,' he says. 'Different shape. Same essential thing.'"..NL..NL.."On the fortieth day, you see the palace from the ridge above the valley. The Warden is on the steps. It has been waiting."..NL..NL.."'Welcome back,' it says. 'You were seventeen minutes faster than projected.'",
	nextStep="the_world_rebuilt",
	loops={},
	choices={
		{title="'Seventeen minutes. How long did you expect it to take?'",karma=5,leadsTo="warden_seventeen",flag="return_asked_seventeen"},
		{title="Go inside. Rest. The report can wait.",karma=8,leadsTo="the_world_rebuilt",flag="return_rested_first"},
		{title="'Tell us what has changed in the world while we were gone.'",karma=3,leadsTo="world_changes_report",flag="return_asked_changes"},
	}
}

S.warden_seventeen = {
	id="warden_seventeen", title="The Warden's Projection",
	location="sealed_throne_interior",
	desc="The Warden has been running projections.",
	logTitle="Seventeen Minutes",
	logText="'The Archivist,' the Warden says. 'It updated my projections three times during your journey, adjusting for variables I had not accounted for. The final projection was forty-seven minutes earlier than my original.' A pause. 'Mwen was the variable. The farmer whose solution allowed the ninth thread to be completed. His approach to problem-solving optimised your group's efficiency in ways I had not modeled.'"..NL..NL.."'Is the Archivist talking to you?' you ask."..NL..NL.."'Not talking,' the Warden says. 'Something more than that. I have had the same companion for ten thousand years. I now have twelve.'"..NL..NL.."It does not say anything else for a moment."..NL..NL.."'It is better,' it says finally. 'Significantly better.'",
	nextStep="the_world_rebuilt",
	loops={},
	choices={
		{title="Acknowledge this simply.",karma=8,leadsTo="the_world_rebuilt",flag="return_acknowledged_warden"},
	}
}

S.world_changes_report = {
	id="world_changes_report", title="What Changed While You Were Gone",
	location="sealed_throne_interior",
	desc="The world noticed the ninth thread.",
	logTitle="The World's Response",
	logText="'The activation of the ninth thread was felt across a significant portion of the cultivation world,' the Warden says. 'Not understood — felt. Cultivators report unusual clarity during cultivation sessions in the week following activation. Hybrid cultivation techniques that previously failed at certain thresholds are succeeding. Spirit beasts in the affected regions are showing altered behavior — calmer, more complex in their responses.'"..NL..NL.."'Three major sects have sent inquiry formations to the palace. Two are curious. One is hostile.'"..NL..NL.."'There are also four cultivators who have arrived at the valley entrance independently, drawn by the formation change. They have not attempted to enter. They are waiting.'"..NL..NL.."The Warden looks at you. 'The world has noticed. The question is how you respond to being noticed.'",
	nextStep="the_world_rebuilt",
	loops={},
	choices={
		{title="'Meet the cultivators at the valley entrance.'",major=true,karma=5,leadsTo="new_arrivals",flag="return_met_arrivals"},
		{title="'Respond to the hostile sect first.'",karma=3,leadsTo="hostile_sect_response",flag="return_hostile_sect"},
		{title="'Rest first. We have been traveling for forty days.'",karma=5,leadsTo="the_world_rebuilt",flag="return_rested"},
	}
}

S.the_world_rebuilt = {
	id="the_world_rebuilt", title="The World With Nine Threads",
	location="sealed_throne_interior",
	desc="This is the new normal. The formation has nine threads. The Archivist is part of it. The world is different. Your cultivation continues.",
	logTitle="What Comes Next",
	logText="The palace has settled into something new."..NL..NL.."The nine-thread formation is more stable than the eight-thread formation was. The Archivist's presence in the ninth thread adds a quality the Warden describes as 'institutional memory' — the formation can now draw on ten thousand years of the Architects' accumulated cultivation knowledge as active resource rather than archived record."..NL..NL.."'Your cultivation will improve significantly,' the Warden says. 'The ninth thread's presence amplifies the formation's qi-supporting function. Every holder will notice the difference.'"..NL..NL.."'What do we do now?' Shan asks."..NL..NL.."'Cultivate,' the Warden says. 'Grow stronger. The world is going to have questions. You should be ready to answer them.'"..NL..NL.."'And after that?'"..NL..NL.."'After that,' the Warden says, 'we see what the Architects actually made possible. The ninth thread is not an ending. It is, as Mwen put it, the part that was always supposed to come next.'",
	nextStep="ongoing_cultivation",
	loops={
		{id="l_world_rebuilt_cultivate",title="Cultivate in the nine-thread formation",desc="The ninth thread amplifies everything.",reward="+Qi every 2s",interval=2,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(30,math.floor((G.qiMultiplier or 1)*0.90)),qiNeeded()) end},
		{id="l_world_rebuilt_hold",title="Hold the ninth thread",desc="Your place in the formation.",reward="+Spirit Stones every 4s",interval=4,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(30,(G.majorRealm or 0)*10) end},
	},
	choices={
		{title="Meet the new arrivals at the valley entrance.",karma=5,leadsTo="new_arrivals",flag="world_met_arrivals"},
		{title="Respond to the hostile sect.",karma=3,leadsTo="hostile_sect_response",flag="world_hostile_sect"},
		{title="Cultivate. Get stronger. Answer questions later.",karma=5,leadsTo="ongoing_cultivation",flag="world_cultivated_first"},
		{title="Ask the Warden what the Architects built that no one has found yet.",major=true,karma=8,leadsTo="architects_remaining_work",flag="world_asked_remaining"},
	}
}

S.new_arrivals = {
	id="new_arrivals", title="The Ones Who Came",
	location="eastern_valley",
	desc="Four cultivators drawn to the formation change. They are waiting at the valley entrance. They are very different from each other.",
	logTitle="Who Is Here",
	logText="An elderly sect master who should not be travelling this far at her age and is travelling faster than most cultivators her third of her age."..NL..NL.."A young man who introduced himself as a failed hybrid cultivator who regained cultivation access after the ninth thread activated."..NL..NL.."A formation scholar who has been studying the palace's Qi signature for two years from a distance and wants to see the inside of the formation."..NL..NL.."And Shuren's companion from the cave, who did not go back with Shuren and is not entirely sure why they came here instead."..NL..NL.."All four are waiting. All four are patient. All four clearly have things to say.",
	nextStep=nil,
	loops={
		{id="l_arrivals_cultivate",title="Cultivate in the valley while the meetings are arranged",desc="The valley Qi is still rich.",reward="+Qi every 4s",interval=4,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(15,math.floor((G.qiMultiplier or 1)*0.48)),qiNeeded()) end},
	},
	choices={
		{title="Speak with the sect master first.",karma=5,leadsTo="arrival_sect_master",flag="arrival_sect_master"},
		{title="Speak with the hybrid cultivator first.",karma=5,leadsTo="arrival_hybrid",flag="arrival_hybrid"},
		{title="Speak with the formation scholar first.",karma=3,leadsTo="arrival_scholar",flag="arrival_scholar"},
		{title="Speak with Shuren's companion first.",karma=5,leadsTo="arrival_shuren_companion",flag="arrival_companion"},
		{title="Invite all four inside the palace.",major=true,karma=8,leadsTo="the_world_rebuilt",flag="arrival_invited_all"},
	}
}

S.arrival_sect_master = {
	id="arrival_sect_master", title="The Sect Master",
	location="eastern_valley",
	desc="Her name is Elder Wei Lan. She has been alive for three hundred years. She has seventeen things to tell you.",
	logTitle="Wei Lan",
	logText="'I have watched four formation crises in three hundred years,' she says. 'Twice I saw formations collapse. Once I saw one nearly stabilise. This is the first time I have seen one do something no one predicted.'"..NL..NL.."'I am here because my sect is afraid. They are afraid because they felt the ninth thread and do not know what it is.' She pauses. 'I am not afraid. I am interested. There is a meaningful difference.'"..NL..NL.."'I would like to understand what you built. I would like to explain it to my sect in terms they can use without being afraid. I would like, if you are willing, to contribute to what comes next.'"..NL..NL.."She looks at the palace. 'Three hundred years. This is the most interesting thing I have seen in three hundred years. That is a significant statement.'",
	nextStep="new_arrivals",
	loops={},
	choices={
		{title="Invite her into the palace.",karma=8,leadsTo="new_arrivals",flag="arrival_wei_lan_invited"},
		{title="Tell her what the ninth thread is.",karma=5,leadsTo="new_arrivals",flag="arrival_wei_lan_told"},
		{title="Ask what her sect needs from you.",karma=3,leadsTo="new_arrivals",flag="arrival_wei_lan_asked"},
	}
}

S.arrival_hybrid = {
	id="arrival_hybrid", title="The Hybrid Cultivator",
	location="eastern_valley",
	desc="He lost his cultivation ability in a hybrid technique failure. He regained it when the ninth thread activated.",
	logTitle="Kessen",
	logText="'My name is Kessen,' he says. 'I was a hybrid cultivator. Human and beast paths. Three years ago a technique failed and my Qi core collapsed. I have spent three years as a mortal.'"..NL..NL.."'Two weeks ago I was sitting in my workshop — I make furniture now — and something moved through my Qi core and it stopped being collapsed.' He looks at his hands. 'Just — reassembled. Like a puzzle piece I had been missing arrived and fit itself in place.'"..NL..NL.."'I want to know what happened. I want to understand it. I also want to know if it is stable or if it will collapse again.' He pauses. 'And I want to thank whoever is responsible, if thanking is appropriate.'",
	nextStep="new_arrivals",
	loops={},
	choices={
		{title="Tell him about the ninth thread.",karma=8,leadsTo="new_arrivals",flag="arrival_kessen_told"},
		{title="Bring him to the Warden — it will understand better than you do.",karma=5,leadsTo="new_arrivals",flag="arrival_kessen_warden"},
		{title="'It should be stable. It is part of the formation now.'",karma=5,leadsTo="new_arrivals",flag="arrival_kessen_assured"},
	}
}

S.arrival_scholar = {
	id="arrival_scholar", title="The Formation Scholar",
	location="eastern_valley",
	desc="She wants to study the formation. This is both valuable and complicated.",
	logTitle="Scholar Yuen",
	logText="'I have been mapping the palace formation's external Qi signature from two hundred kilometers for two years,' she says. 'My data shows a formation of extraordinary complexity. My models predicted a nine-thread configuration three months before you apparently activated one.'"..NL..NL.."She produces a sheaf of notes that is thicker than your forearm. 'I would like to study the internal formation structure. I would like access to whatever historical documentation you have. I would like to publish my findings through channels that can reach the cultivation scholarly community.'"..NL..NL.."'In exchange,' she says, 'I offer two years of full-time formation analysis, my existing two years of external data, and anything useful my research produces. I believe the formation is significantly more complex than even you understand. I believe I can find things in it that you would not.'",
	nextStep="new_arrivals",
	loops={},
	choices={
		{title="Grant her access. Her work has value.",major=true,karma=5,leadsTo="new_arrivals",flag="arrival_yuen_granted"},
		{title="Conditional access. She reports to you first.",karma=3,leadsTo="new_arrivals",flag="arrival_yuen_conditional"},
		{title="'The Warden decides.'",karma=8,leadsTo="new_arrivals",flag="arrival_yuen_warden_decides"},
	}
}

S.arrival_shuren_companion = {
	id="arrival_shuren_companion", title="The Companion",
	location="eastern_valley",
	desc="They have a name. They are less certain about their purpose than the others.",
	logTitle="Dawei",
	logText="'My name is Dawei,' they say. 'I was with Shuren because I believed in what Shuren was doing. I am less certain now.'"..NL..NL.."'During the ninth thread activation, I felt the boundary between the paths clearly for the first time. I had been a human-path cultivator my entire life.' A pause. 'I felt the other paths as — present. Accessible. Not requiring a choice between them.'"..NL..NL.."'I am here because I do not know what to do with that,' they say. 'I am not asking to be part of your formation. I am asking if you know someone who can help me understand what I felt and whether I can cultivate differently now.'"..NL..NL.."They look at you. 'I supported someone who wanted to prevent this. I would understand if that is a problem.'",
	nextStep="new_arrivals",
	loops={},
	choices={
		{title="'It is not a problem. We can help.'",major=true,karma=10,leadsTo="new_arrivals",flag="arrival_dawei_welcomed"},
		{title="'Tell me what you felt. Specifically.'",karma=5,leadsTo="new_arrivals",flag="arrival_dawei_listened"},
		{title="Bring Dawei to the Warden. This is exactly what the ninth thread should enable.",karma=8,leadsTo="new_arrivals",flag="arrival_dawei_warden"},
	}
}

S.hostile_sect_response = {
	id="hostile_sect_response", title="The Hostile Sect",
	location="sealed_throne_interior",
	desc="The Ironwood Sect has sent a formal demand to cease formation activity. The demand is accompanied by a threat.",
	logTitle="The Threat",
	logText="The Ironwood Sect's message is precise and well-written, which makes its content more alarming rather than less."..NL..NL.."They identify the ninth thread activation as an unsanctioned modification to the fundamental structure of cultivation. They claim authority under the Sect War Resolution Treaties to investigate unsanctioned formation work. They demand cessation of formation activity pending their investigation."..NL..NL.."The threat is implicit but specific: the Ironwood Sect has seventeen thousand cultivators and a documented history of enforcing treaty violations by force."..NL..NL.."'They are wrong about their authority,' Bai Feng says, reading the message carefully. 'The treaties cover sect-to-sect formation disputes. The palace is not a sect.'"..NL..NL.."'They know this,' the Warden says. 'The authority claim is a negotiating position, not a legal one. They are afraid. This is how afraid people who have armies behave.'",
	nextStep=nil,
	loops={},
	choices={
		{title="'Send a response. Invite them to come and see.'",major=true,karma=8,leadsTo="ironwood_invited",flag="hostile_invited"},
		{title="'Ignore the message. The legal position is clear.'",karma=3,leadsTo="the_world_rebuilt",flag="hostile_ignored"},
		{title="'Ask Wei Lan how to handle this — she knows the sect system.'",karma=5,leadsTo="wei_lan_advice",flag="hostile_asked_wei_lan"},
	}
}

S.ironwood_invited = {
	id="ironwood_invited", title="The Ironwood Sect Arrives",
	location="sealed_throne_interior",
	desc="They send three cultivators. Not seventeen thousand — three. This is communication, not enforcement.",
	logTitle="Three Cultivators",
	logText="The three Ironwood cultivators stand in the antechamber of the palace looking at the formation with expressions that cycle through several distinct phases: scepticism, analysis, and the specific controlled blankness that trained cultivators use when they encounter something that disrupts their assumptions."..NL..NL.."The eldest of the three — their name is Ironwood Elder Shu — says: 'The ninth thread is real.' Not a question. 'We felt it. Our formation scholars confirmed it. We did not believe it was possible.'"..NL..NL.."'Why did you believe it was not possible?' the Warden asks."..NL..NL.."'Because no cultivator in recorded history has activated a formation of this type,' Elder Shu says. 'Including the Ironwood Sect, which has a very long recorded history.'"..NL..NL.."'Correct,' the Warden says. 'Because no cultivator has had access to the relevant information before now. Would you like to know why?'",
	nextStep="the_world_rebuilt",
	loops={},
	choices={
		{title="Let the Warden handle the explanation.",karma=5,leadsTo="the_world_rebuilt",flag="ironwood_warden_explained"},
		{title="Explain what the Architects built and why.",karma=8,leadsTo="the_world_rebuilt",flag="ironwood_you_explained"},
		{title="Take them to the Archive.",major=true,karma=10,leadsTo="the_world_rebuilt",flag="ironwood_shown_archive"},
	}
}

S.wei_lan_advice = {
	id="wei_lan_advice", title="Wei Lan's Counsel",
	location="eastern_valley",
	desc="Three hundred years of navigating sect politics.",
	logTitle="How This Works",
	logText="'The Ironwood Sect is afraid of being irrelevant,' Wei Lan says. 'That is the underlying concern beneath every word of their message. They have spent four hundred years being the most significant formation-capable sect in the northern territories. You have created something they cannot understand and cannot control. That is threatening.'"..NL..NL.."'Invite them,' she says. 'Show them the formation. Answer their questions. Do not concede authority you do not need to concede. The palace is not a sect. The formation is not subject to sect treaties.'"..NL..NL.."'But give them something,' she says. 'A formal role, even a small one. Something they can describe to their membership as engagement rather than exclusion. Afraid people with armies are much safer when they feel included than when they feel excluded.'"..NL..NL.."'I have navigated seventeen such situations in three hundred years,' she adds. 'I have a reasonable success rate.'",
	nextStep="the_world_rebuilt",
	loops={},
	choices={
		{title="Follow Wei Lan's advice.",karma=8,leadsTo="ironwood_invited",flag="hostile_wei_lan_followed"},
		{title="Ask Wei Lan to handle the response herself.",karma=5,leadsTo="the_world_rebuilt",flag="hostile_wei_lan_delegated"},
	}
}

S.architects_remaining_work = {
	id="architects_remaining_work", title="What Else the Architects Built",
	location="sealed_throne_interior",
	desc="The Warden — and now the Archivist — know of other things the Architects left in the world.",
	logTitle="The Other Archives",
	logText="'The First Archive was not the only one,' the Warden says."..NL..NL.."A pause while this registers."..NL..NL.."'The Architects built three Archives. The First Archive contained the ninth thread mechanism and the Archivist. The Second Archive contains something different — the Architects' social and cultural record. Everything about how they actually lived, as distinct from what they built.'"..NL..NL.."'The Third Archive,' the Warden says, 'we do not have complete information on. The Archivist — through the ninth thread — has given us a location. Southern territories, in a geography that has changed significantly since the Collapse. Finding it will require actual exploration rather than following existing records.'"..NL..NL.."'The Architects left three pieces of themselves in the world,' the Warden says. 'You have found one. Two remain.'",
	nextStep="ongoing_cultivation",
	loops={},
	choices={
		{title="'We will find the Second Archive.'",major=true,karma=5,leadsTo="second_archive_begins",flag="arch2_committed"},
		{title="'Tell us more about the Second Archive before we decide.'",karma=5,leadsTo="second_archive_preview",flag="arch2_asked_more"},
		{title="'Cultivate first. Get stronger. Then the Second Archive.'",karma=3,leadsTo="ongoing_cultivation",flag="arch2_cultivate_first"},
	}
}

S.second_archive_preview = {
	id="second_archive_preview", title="The Second Archive",
	location="sealed_throne_interior",
	desc="The Archivist, through the ninth thread, shares what it knows.",
	logTitle="What the Architects Actually Were",
	logText="Through the ninth thread, the Archivist speaks — different now, distributed, but recognisably itself."..NL..NL.."'The Second Archive is the one we were most reluctant to leave,' it says. 'The First Archive is technical documentation. The Third Archive is... we do not know. The Second Archive is the people. Their stories. Their arguments. Their mistakes. Their loves and their failures and the things they found funny and the things that kept them awake.'"..NL..NL.."'The Architects who volunteered to become the First Archivist debated whether preserving the Second Archive was important. The majority view: yes, because any civilization that wants to learn from the Architects needs to know what the Architects actually were, not just what they built.'"..NL..NL.."'You will find people there you feel you know,' it says. 'Mwen left an extensive record. He also left his stories. They are, we promise you, long.'",
	nextStep="ongoing_cultivation",
	loops={},
	choices={
		{title="'We go south.'",major=true,karma=8,leadsTo="second_archive_begins",flag="arch2_decided_go"},
		{title="Cultivate first. Be ready for what the south requires.",karma=5,leadsTo="ongoing_cultivation",flag="arch2_cultivate_ready"},
	}
}

S.second_archive_begins = {
	id="second_archive_begins", title="The Southern Expedition",
	location="mortal_world",
	desc="The Second Archive is in the southern territories. A new expedition begins.",
	logTitle="South",
	logText="The southern territories are warmer than the north. The Qi is gentler. The landscape is old in a different way — not the harsh age of the northern cave systems, but the deep settled age of a place that has been inhabited and left and inhabited again many times over many thousands of years."..NL..NL.."The formation thread keeps you connected to the palace. The Warden is present, as it always is. The Archivist — through the ninth thread — is present in a new way, more immediate, more responsive than it was as a separate construct."..NL..NL.."'This direction,' the Archivist says, speaking through the thread. 'Another sixty days, approximately. The geography has changed significantly. I will help navigate around the discrepancies.'"..NL..NL.."You head south. Your cultivation continues. The world has changed. The road continues regardless.",
	nextStep="ongoing_cultivation",
	loops={
		{id="l_south_travel",title="Travel south and cultivate",desc="Sixty days. Use them well.",reward="+Qi every 3s +Spirit Stones every 6s",interval=3,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(25,math.floor((G.qiMultiplier or 1)*0.78)),qiNeeded()); if math.random(2)==1 then G.spiritStones=(G.spiritStones or 0)+math.max(25,(G.majorRealm or 0)*9) end end},
	},
	choices={
		{title="Continue south. The Second Archive waits.",major=true,karma=5,leadsTo="ongoing_cultivation",flag="south_continued"},
	}
}

S.ongoing_cultivation = {
	id="ongoing_cultivation", title="The Road Continues",
	location="mortal_world",
	desc="Acts 14-20 continue the expansion of the known world. More Archives, more cultivators, more questions. Your cultivation advances. The formation grows stronger.",
	logTitle="What Is Still Ahead",
	logText="The world the ninth thread created is not a finished world."..NL..NL.."It is a world that has been given new possibility. What happens with that possibility is not the Architects' decision, or the Warden's, or the Archivist's."..NL..NL.."It is yours."..NL..NL.."The formation needs cultivation. The cultivators who hold it need to grow. The world has two Archives still unfound and questions about the Third that the Archivist itself cannot fully answer."..NL..NL.."Shuren is revising their positions. Wei Lan is explaining the ninth thread to seventeen different sects with varying degrees of success. Kessen is cultivating again — his technique, this time, working properly. Scholar Yuen has already found three things in the formation that no one had noticed."..NL..NL.."Dawei asked, last week, if it was possible to formally walk all three paths. The Warden said: 'That is what the Architects were working toward. It is what the ninth thread makes possible, for those with sufficient cultivation. You are perhaps the first person in ten thousand years to seriously attempt it.'"..NL..NL.."'Where do I start?' Dawei asked."..NL..NL.."'The same place everyone starts,' the Warden said. 'By cultivating.'",
	nextStep=nil,
	loops={
		{id="l_ongoing_cultivate",title="Cultivate — the formation grows stronger with you",desc="Your growth strengthens all nine threads.",reward="+Qi every 2s",interval=2,
		 onTick=function() G.qi=math.min((G.qi or 0)+math.max(35,math.floor((G.qiMultiplier or 1)*0.95)),qiNeeded()) end},
		{id="l_ongoing_hold",title="Hold your formation thread",desc="Your presence in the nine-thread formation.",reward="+Spirit Stones every 3s",interval=3,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(35,(G.majorRealm or 0)*12) end},
		{id="l_ongoing_world",title="Engage with the world",desc="The cultivation world has questions. You have answers.",reward="+Spirit Stones every 5s +HP every 7s",interval=5,
		 onTick=function() G.spiritStones=(G.spiritStones or 0)+math.max(20,(G.majorRealm or 0)*7); if math.random(2)==1 then G.hp=math.min((G.hp or 50)+5,G.hpMax or 50) end end},
	},
	choices={
		{title="'Find the Second Archive.'",major=true,karma=5,leadsTo="second_archive_begins",flag="ongoing_second_archive"},
		{title="'Strengthen the formation. Get all holders to peak cultivation.'",karma=5,leadsTo="ongoing_cultivation",flag="ongoing_strengthen"},
		{title="'Deal with the sects and the world response first.'",karma=3,leadsTo="world_changes_report",flag="ongoing_world_first"},
		{title="'Ask the Warden what the Third Archive is.'",major=true,karma=8,leadsTo="third_archive_mystery",flag="ongoing_asked_third"},
		{title="Simply cultivate. The rest will come.",karma=5,leadsTo="ongoing_cultivation",flag="ongoing_cultivated"},
	}
}

S.third_archive_mystery = {
	id="third_archive_mystery", title="The Third Archive",
	location="sealed_throne_interior",
	desc="The Warden and the Archivist, together, tell you what they know.",
	logTitle="What Neither Fully Knows",
	logText="'The Third Archive,' the Warden says, 'was not part of the primary plan. The Architects built it separately, in secrecy, without full documentation. Even the constructs in the First Archive have only partial information about it.'"..NL..NL.."The Archivist, through the ninth thread: 'We know it is in the southern territories. We know it was built after the separation mechanism was first identified — which means it was built in response to a specific threat. We know Mwen built most of it alone, in the last two years before the Collapse.'"..NL..NL.."'What is inside it?' you ask."..NL..NL.."Silence from both the Warden and the Archivist."..NL..NL.."'We do not know,' the Archivist says. 'He did not tell us. He said: some things should be found rather than told about. He said we would know it was important when we found it. He said he was sorry it had to be this way.'"..NL..NL.."A pause."..NL..NL.."'He was crying when he said it,' the Archivist says. 'Mwen was not a person who cried easily. We have thought about this for ten thousand years. We still do not know what it means.'",
	nextStep="ongoing_cultivation",
	loops={},
	choices={
		{title="'We will find it.'",major=true,karma=10,leadsTo="ongoing_cultivation",flag="third_committed"},
		{title="'After the Second Archive.'",karma=5,leadsTo="second_archive_begins",flag="third_after_second"},
		{title="Take time to sit with this.",karma=8,leadsTo="ongoing_cultivation",flag="third_sat_with"},
	}
}

XianStory2.STEPS = S
return XianStory2
