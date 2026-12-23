-- XianStory120: Act 20 — What the Archive Wanted (Archives Beyond)
local M = {}
local S = {}
local NL = string.char(10)

-- =========================================================================
-- ACT 20 — "What the Archive Wanted"
-- The Second Archive's revelation: the Architects were not of one mind.
-- Some Threads were woven as mercy, some as control, and the Archive
-- cannot tell which the Collapse truly was. The Archive begins to
-- 'remember' the player into itself; Xian reacts with inexplicable fear.
-- Hub: Reliquary Terraces. Branches: Teach / Take / Withhold / Ask Xian.
-- =========================================================================

S.a20_entry = {
  id="a20_entry", act=20, seq=0, lane=3,
  title="The Open Door",
  branchName="Into The Second Archive",
  branchDesc="You cross the threshold of the Second Archive, and the building leans toward you the way a sleeper leans toward a familiar voice.",
  desc="Enter the Second Archive's outer hall.",
  logTitle="The Archive That Was Waiting",
  logText="The Second Archive does not look like a vault. It looks like a wound that learned to keep itself open. Far south of every map the Warden ever recited, past three mortal kingdoms and a river that runs the wrong way at dusk, it stands in a bowl of pale terraces — and the moment your foot finds its floor, the air changes pressure, as if the place had been holding a breath since before there were names for breathing."..NL..NL.."Bai Feng stops two paces behind you and will not come further. \"It knows you,\" she says, in the flat, careful voice she uses when a formation is reading her back. \"Not your face. Deeper than that. It is reaching for the part of you that is still you when you are asleep.\""..NL..NL.."Behind you both, on the wind-scoured steps, Xian stands at the very edge of the light. The guide who pulled you out of one world and into this one — who has been amused, oblique, untouchable for twenty acts of your life — is looking at the open door the way a person looks at a name they buried. You have never seen Xian afraid. You are not certain, yet, that this is fear. But it is the shape fear leaves.",
  location="second_archive_interior",
  nextStep="a20_threshold",
}

S.a20_threshold = {
  id="a20_threshold", act=20, seq=1, lane=3,
  title="The First Hall",
  branchName="The Archivist Of The South",
  branchDesc="In the first hall a keeper waits — not the Archivist you know, but her counterpart, who has tended this Archive alone for longer than the kingdoms have had kings.",
  desc="Meet the southern Archivist; the Archive begins to study you.",
  logTitle="The Keeper Who Stayed",
  logText="The first hall is a long throat of shelved light. Not books — the Architects did not trust paper — but threads, ten thousand thousand of them, hung from a darkness overhead and falling into a darkness below, each one humming a single sustained note so that the whole hall sings a chord too large to be beautiful. Walking its length feels like walking through the inside of a held vow."..NL..NL.."The Archivist meets you at the center. You have met her like before — the keeper of the First Archive, far to the north, who speaks in the present tense of the very long dead. This one is the same and not: thinner, quieter, worn closer to the grain. \"You activated the Ninth Thread,\" she says, without greeting. \"The whole weave felt it. We have been waiting to see what the one who finished the song would do when shown the rest of it.\""..NL..NL.."\"There is a thing you must understand before you ask me anything,\" she goes on, \"and it is the thing that breaks people. The Architects who built all of this — the Threads, the Archives, the net under the world — were eleven. And they did not agree.\" Behind her words you become aware of a faint doubling at the edge of sight, as if somewhere in the singing dark a second version of you were being drawn, very slowly, in light.",
  location="second_archive_interior",
  npc="Archivist",
  choices={
    {title="\"Did not agree about what?\"", desc="Press for the core of it.", leadsTo="a20_revelation", flag="a20_asked_disagreement", karma=2,
     recap="You asked the Archivist what the Architects disagreed about — and learned the weave was never one intention."},
    {title="\"Why does it feel like the Archive is reaching into me?\"", desc="Name what Bai Feng sensed.", leadsTo="a20_remembering", flag="a20_asked_reaching", karma=0,
     recap="You named the Archive's pull on you; the keeper admitted it had begun to remember you into itself."},
    {title="Say nothing; let the hall finish reading you first.", desc="Hold still and listen.", leadsTo="a20_revelation", flag="a20_held_still", karma=-1,
     recap="You stayed silent and let the Archive study you before you let it speak."},
  },
}

S.a20_remembering = {
  id="a20_remembering", act=20, seq=2, lane=2,
  title="Being Remembered",
  branchName="The Archive Remembers You",
  branchDesc="The keeper confirms it: the Archive has begun to write you into its record — and a thing written into an Archive is a thing the Archive can preserve, or keep.",
  desc="Learn that the Archive is copying you into itself.",
  logTitle="A Thing Written Down",
  logText="\"Because it is remembering you,\" the Archivist says, and there is something almost like apology in it. \"This is what these places do. They preserve. A song, a soul, a self — it does not distinguish. You came in carrying the Ninth Thread's resonance, and the weave recognized you as something worth keeping, and so it has begun, very gently, to make a copy. Your shape. The grain of you. The thing you are under the thing you do.\""..NL..NL.."The doubling sharpens as she speaks: a second you, behind the threads, drawn line by line, not finished, not stopping. It does not hurt. That is somehow worse. It is the most attentive thing that has ever happened to you, and you did not consent to it."..NL..NL.."From the doorway, far off, you hear Xian make a sound. Not words. The sound a person makes when they watch a door they cannot reach swing toward something they love."..NL..NL.."\"Is that mercy,\" you ask her, \"or a cage?\" \"Yes,\" the Archivist says. \"That is exactly the question. Let me show you why I cannot answer it.\"",
  location="second_archive_interior",
  npc="Archivist",
  nextStep="a20_revelation",
}

S.a20_revelation = {
  id="a20_revelation", act=20, seq=3, lane=3,
  title="The Two Weaves",
  branchName="Mercy And Control",
  branchDesc="The Archive shows you its heart: half the Threads were woven as a net to catch falling souls, half as a leash to hold the world still — and it cannot tell you which the Collapse was meant to be.",
  desc="The central revelation of the southern expedition.",
  logTitle="What The Archive Cannot Tell You",
  logText="She leads you down, into the bowl of the hall, and there she opens the floor — not with a key but with a kind of grieving attention — and the Threads part to show you the thing they were grown around."..NL..NL.."It is two weaves wearing each other's clothes. The Architects, she explains, split. Six of them — she does not know all their names; the Archive has lost some — believed the world was a falling thing, and that the only ethical act left to a maker was to weave a net beneath it: the Mercy-Threads, a vast soul-catching formation, so that when a person or a people or an age fell, something would be there to hold them, to keep them, to not let them simply end. And five believed the opposite: that a falling world must be held still at the top, gripped, governed, prevented from falling at all — the Control-Threads, a leash on cause and consequence, beautiful and absolute."..NL..NL.."\"And here is the wound,\" the Archivist says. \"They wove both into the same cloth. A net to catch the fall and a hand to forbid it, knotted together so tightly that no one alive — not I, not the weave itself — can now say which strand the Collapse pulled. Was the Collapse the net deploying, a mercy so total it looked like the end of the world? Or the leash snapping, a control so absolute it broke? The Archive remembers that it happened. It does not remember which kindness it was. That is the secret of the south. That is the thing every pilgrim on those terraces is praying to without knowing its name.\"",
  location="second_archive_interior",
  nextStep="a20_emergence",
}

S.a20_emergence = {
  id="a20_emergence", act=20, seq=4, lane=3,
  title="Out Into The Light",
  branchName="The Reliquary Terraces",
  branchDesc="You step back out of the Archive into daylight, where a crowd has gathered on the Reliquary Terraces — and they have decided that you are an oracle.",
  desc="Emerge to the gathered pilgrims and scholars.",
  logTitle="The Crowd That Was Waiting",
  logText="You come back up the long throat of light and out through the open door, and the daylight is a blow. So is the crowd."..NL..NL.."While you were below, the Reliquary Terraces filled. Word travels faster than feet in the south. They are arranged on the pale steps in their hundreds — pilgrims with relic-cords knotted at their throats, scholars in the dust-grey of the southern academies, the ragged devout of a cult that has, in the weeks since your coming was rumored, decided what you are. They look at you the way the Archive looked at you: as a thing that knows. A living oracle who walked into the god's own house and walked back out."..NL..NL.."Scholar Yuen finds you at the edge of the crowd, ink-stained and pale and nearly vibrating with controlled panic. \"Whatever you learned in there,\" he says under his breath, \"these people will believe it the instant you say it, and they will carry it to four kingdoms by the new moon. The south is at peace right now because they all believe the same gentle story about what the Collapse was. I am begging you. Be careful what you make true.\""..NL..NL.."Bai Feng has already gone to the encampment edge, unable to stand the press of so much wanting. Xian has not followed you out at all. Xian is still inside, in the dark, with the door, and the thing that is being slowly drawn behind the threads.",
  location="reliquary_terraces",
  nextStep="a20_hub",
}

-- ============================ HUB ========================================
S.a20_hub = {
  id="a20_hub", act=20, seq=5, lane=3,
  title="Reliquary Terraces",
  branchName="The Living Oracle",
  branchDesc="The Reliquary Terraces: pilgrims, scholars, and the relic-cult gather around you as an oracle. Linger, gather, counsel — and choose what to do with what you learned.",
  desc="Hub — counsel pilgrims, study, speak with companions, then decide.",
  logTitle="The Terraces",
  logText="The Reliquary Terraces fall in pale rings down the hillside below the Archive's open door, and they have become, in the space of an afternoon, the most crowded holy place in the south. Pilgrims set out relic-cords and oil lamps. Scholars argue in the porticoes. The relic-cult sings a low, looping hymn whose words, you realize with a small cold shock, are a prayer to be remembered — to be caught and kept when they fall."..NL..NL.."They are all, in their way, waiting on you. You can move among them: counsel the ones who kneel, sit with Scholar Yuen over what is safe to say, walk to the encampment edge where Bai Feng has gone, or step back into the dark of the Archive to find your guide. And when you are ready, you can stand and tell the gathered south what you found — or decide, instead, to keep it.",
  location="reliquary_terraces",
  isHub=true,
  nextStep=nil,
  loops={
    {id="a20_loop_counsel", title="Counsel the kneeling pilgrims", desc="Give small comforts; the devout press spirit-stones into your hands.", reward="+Spirit Stones every 5s", interval=5,
     onTick=function(g, cap, qmult) g.spiritStones = (g.spiritStones or 0) + 3 end},
    {id="a20_loop_meditate", title="Meditate in the Archive's resonance", desc="The singing of the Threads sharpens your cultivation.", reward="+Qi every 4s", interval=4,
     onTick=function(g, cap, qmult) g.qi = math.min((g.qi or 0) + 9, cap) end},
  },
  choices={
    {title="Counsel the kneeling pilgrims", desc="A young pilgrim asks you, plainly, what waits when we fall.", leadsTo="a20_pilgrims", flag="a20_visited_pilgrims",
     recap="You went among the pilgrims and let one ask you what the god really is."},
    {title="Sit with Scholar Yuen", desc="The anxious scholar wants to talk you out of honesty.", leadsTo="a20_yuen_talk", flag="a20_visited_yuen",
     recap="You sat with Scholar Yuen, who argued for a careful, stabilizing lie."},
    {title="Walk to the encampment edge — Bai Feng", desc="The sensitive fled the crowd; she has felt something about Xian.", leadsTo="a20_baifeng_talk", flag="a20_visited_baifeng",
     recap="You found Bai Feng at the encampment edge and heard what she sensed in Xian."},
    {title="Step back into the Archive's dark — find Xian", desc="Re-enter the singing dark to face your frightened guide.", leadsTo="a20_xian_door", flag="a20_visited_dark",
     recap="You went back into the Archive's dark to face Xian at the threshold."},
    {title="Study the two weaves once more", desc="Re-read the Archive's revelation (gated; closes once you decide).", leadsTo="a20_revelation", flag="a20_restudied_weave",
     gate=function(G) return G.flags and not G.flags.a20_left and not G.flags.a20_reached_decision end,
     recap="You returned to the two weaves to study the wound the Architects left, more closely."},
    {title="Go with Nin for the lamp-oil", desc="The girl with the cord of stones. She's been sent, and she'd like you to carry the can.", leadsTo="a20_nin", flag="a20_go_nin"},
    {title="Stand and address the gathered south", desc="Decide, openly, what you will make true.", leadsTo="a20_decision", flag="a20_reached_decision", major=true, lockFlag="a20_left",
     recap="You stood before the gathered south to decide what to do with the truth of the Archive."},
  },
}

-- ====================== HUB EXCURSION: PILGRIMS (dialogue) ===============
S.a20_pilgrims = {
  id="a20_pilgrims", act=20, seq=6, lane=1,
  title="The Kneeling",
  branchName="What Waits When We Fall",
  branchDesc="Among the pilgrims, a girl with a relic-cord asks you the only question the south is really asking: when we fall, is anyone there to catch us?",
  desc="A pilgrim asks the question under all the prayers.",
  logTitle="The Girl With The Cord",
  logText="They part for you like water. The kneeling ones reach to touch the hem of your travel-coat, the edge of your sleeve, as if your having been inside has left some of the god on you. Most do not speak. They only want to be near the thing that knows."..NL..NL.."One does speak. A girl, perhaps twelve, a relic-cord of river-stones knotted at her throat, her mother's hand white on her shoulder. She looks up at you without any of the fear the adults wear, and asks the question the hymn only circles. \"When we fall,\" she says, \"is there someone there? My grandmother fell. The cult says the god caught her and is keeping her safe forever. Is that true? You went inside. Did you see her being kept?\""..NL..NL.."The whole terrace, you realize, has gone quiet to hear how you answer a child. Whatever you say, it will be carried up the steps within the hour and out to four kingdoms by the new moon. Scholar Yuen, somewhere behind you, is holding his breath.",
  location="pilgrim_encampment",
  npc="Scholar Yuen",
  choices={
    {title="\"Something is kept. I saw it with my own eyes.\"", desc="The true, partial comfort — the net is real. Return after.", leadsTo="a20_hub", flag="a20_told_girl_kept", karma=6,
     recap="You told the child, truthfully, that the net is real — something is caught and kept — then returned to the terraces."},
    {title="\"I saw a net and a cage knotted together. I don't know which caught her.\"", desc="The whole hard truth, even now. Return after.", leadsTo="a20_hub", flag="a20_told_girl_truth", karma=3,
     recap="You refused to lie even to a child, named the doubt at the heart of the Archive, then returned to the terraces."},
    {title="\"Yes. Your grandmother is safe and at peace.\"", desc="The clean lie the cult already taught her. Return after.", leadsTo="a20_hub", flag="a20_told_girl_lie", karma=-4,
     recap="You gave the child the cult's clean comfort — a kindness that was also a lie — then returned to the terraces."},
  },
}

-- ====================== HUB EXCURSION: YUEN (dialogue) ==================
S.a20_yuen_talk = {
  id="a20_yuen_talk", act=20, seq=6, lane=4,
  title="Yuen's Proposal",
  branchName="A Useful, Gentle Lie",
  branchDesc="Scholar Yuen lays out his case: let him craft a comforting half-truth, an official account that keeps the south calm while you study in peace.",
  desc="Yuen argues for managed truth.",
  logTitle="The Scholar's Bargain",
  logText="Yuen has claimed a quiet portico and covered a stone table in his nervous, beautiful handwriting — three drafts already of a thing he will not yet let you read. He pours you tea you do not drink. His hands shake slightly the whole time, which you have learned does not mean he is weak. It means he is paying very close attention."..NL..NL.."\"Here is what I am proposing, and I want you to hear all of it before you despise it,\" he says. \"The Archive's truth is that no one knows whether the Collapse was mercy or control. Spoken plainly from these steps, that truth does not free anyone. It only takes away the one thing keeping the south from each other's throats — the shared belief that the god is kind and the dead are held. So: let me write a version. Not a lie exactly. A held truth. The god preserves; that part is real; we simply do not trouble them with the doubt. The peace holds. You study in quiet. And when you understand the weave fully — really fully — then we decide together what the south can bear.\""..NL..NL.."\"You are asking me,\" you say, \"to make the Archive lie. The Archive that is, right now, trying to make a perfectly honest copy of me.\""..NL..NL.."Yuen flinches. \"I am asking you to be kinder than the truth. Just for a while. Most order is built that way.\"",
  location="reliquary_terraces",
  npc="Scholar Yuen",
  choices={
    {title="\"Write your version. We hold the line and we study.\"", desc="Provisionally accept the managed truth. Return after.", leadsTo="a20_hub", flag="a20_yuen_leaning_withhold", karma=-3,
     recap="You told Yuen to draft his held truth — buying calm with the honesty the Archive demands — then returned to the terraces."},
    {title="\"A lie that big does not stay small. It will eat you, then me.\"", desc="Reject managed truth on principle. Return after.", leadsTo="a20_hub", flag="a20_yuen_refused", karma=4,
     recap="You warned Yuen that a kind lie at this scale never stays kind, refused it, then returned to the terraces."},
    {title="\"Why are you the one so afraid of the truth, Yuen?\"", desc="Turn it back on him — he tells you something true.", leadsTo="a20_yuen_confession", flag="a20_yuen_pressed", karma=1,
     recap="You pressed Yuen on his own fear instead of the proposal, and he told you what he had seen once."},
  },
}

S.a20_yuen_confession = {
  id="a20_yuen_confession", act=20, seq=7, lane=4,
  title="Yuen's Reason",
  branchName="The Scholar Who Saw A Panic",
  branchDesc="Pressed, Yuen tells you what he is really afraid of — a thing he watched a careless truth do to people once before. It is, you note, the Architects' own argument reinvented.",
  desc="Yuen's confession; choose how to weigh it, then return.",
  logTitle="What He Saw Once",
  logText="Yuen sets down his brush. For a moment the anxious motion goes out of him entirely, and what is left is very still and very tired."..NL..NL.."\"I was a junior archivist in the north, before any of this,\" he says. \"There was a town that believed a comfortable thing about why a plague had spared them. A senior of mine — brilliant, honest, proud of his honesty — proved it false in the town square. He thought the truth would dignify them. By the third night they had burned two families they decided were the real reason, and torn down the temple, and by winter the town was gone. Not from the plague. From the truth, badly given.\" He looks at the drafts under his hands. \"I am not afraid of truth. I am afraid of what panicked people build out of it before they have anywhere to put it. The faith on these steps is a place to put grief. Take it away with nothing underneath and they will build something worse out of the rubble. That is all my lie is — a floor under the fall, while we make a better one.\""..NL..NL.."It is, you note with discomfort, exactly the Architects' argument. A net under the fall. He has reinvented the Mercy-Threads out of grief and good sense, and does not even know it. Whatever you decide on the steps, his draft now waits in a drawer, weighted with river-stones against the wind.",
  location="reliquary_terraces",
  npc="Scholar Yuen",
  choices={
    {title="\"Then help me give them a floor that's true — not a lie, a place to stand.\"", desc="Seek a third way; return to the hub.", leadsTo="a20_hub", flag="a20_yuen_thirdway", karma=5,
     recap="You answered Yuen's fear by asking for a floor that was honest rather than a comforting lie, then returned."},
    {title="\"You watched it once and now you'll lie forever. That's a wound, not caution.\"", desc="Refuse his fear as a guide; return to the hub.", leadsTo="a20_hub", flag="a20_yuen_wound", karma=-2,
     recap="You named Yuen's caution as an old wound, refused to let it set your course, then returned."},
  },
}

-- ====================== HUB EXCURSION: BAI FENG (dialogue) ==============
S.a20_baifeng_talk = {
  id="a20_baifeng_talk", act=20, seq=6, lane=0,
  title="The Encampment Edge",
  branchName="What Xian Is Made Of",
  branchDesc="Bai Feng fled the crowd to the encampment edge. She has been reading Xian for weeks, and what she has found has frightened her into telling you.",
  desc="Bai Feng tells you what she senses in your guide.",
  logTitle="The Reader At The Edge",
  logText="You find Bai Feng past the last of the lamps, where the terraces give out into wind and scrub and the long southern dark. She sits with her back to a standing stone and her hands open on her knees, the posture she takes when she is trying not to read anything and failing. The crowd is a low roar behind you both. Out here it is only the two of you and the things she cannot stop sensing."..NL..NL.."\"I have to tell you something about Xian,\" she says, before you sit. \"I have felt it for a while and told myself it was the road. But here, next to the Archive, it is too loud to ignore.\" She closes her eyes. \"When I read a person, I read a single thread — one life, one intention, going one direction in time. When I read Xian, I read a knot. Not many lives. One life folded over and over, the way you fold cloth to hide a tear. And the tear is old. Architect-old. Xian is afraid of this Archive,\" she says, opening her eyes, \"because this Archive remembers things, and Xian has spent a very long time being something the world agreed to forget.\""..NL..NL.."Whatever she has found, it has frightened her more than you have ever felt anything be.",
  location="pilgrim_encampment",
  npc="Bai Feng",
  choices={
    {title="\"Are you saying Xian is one of the eleven?\"", desc="Name the unthinkable. Return after.", leadsTo="a20_hub", flag="a20_baifeng_architect", karma=2,
     recap="You asked Bai Feng outright if Xian is an Architect; she would not deny it. Then you returned to the terraces."},
    {title="\"What is Xian afraid the Archive will do?\"", desc="Ask after the fear, not the identity. Return after.", leadsTo="a20_hub", flag="a20_baifeng_fear", karma=1,
     recap="You asked what Xian fears the Archive will do; Bai Feng feared it was being un-forgotten. Then you returned."},
    {title="\"Keep this between us. Don't read Xian again until I say.\"", desc="Protect your guide from her sight. Return after.", leadsTo="a20_hub", flag="a20_baifeng_protect", karma=3,
     recap="You told Bai Feng to stop reading Xian and keep her findings between you — a kindness to your guide — then returned."},
  },
}

-- ====================== HUB EXCURSION: XIAN (dialogue) ==================
S.a20_xian_door = {
  id="a20_xian_door", act=20, seq=7, lane=2,
  title="Xian At The Threshold",
  branchName="The Guide Who Will Not Enter",
  branchDesc="Xian stands at the Archive's threshold, unable to step in, unable to leave. For the first time in your life together, your guide does not have the upper hand.",
  desc="A rare, raw conversation with Xian.",
  logTitle="The Edge Of The Light",
  logText="Xian has not moved. The guide who has always seemed to stand slightly outside of time — who arrives before you decide to need it and leaves before you can ask the hard thing — is pressed up against the very inner edge of the Archive's threshold like a tide that has come as far as it is allowed and no further. The half-drawn copy of you hangs in the dark behind. Xian is not looking at you. Xian is looking at the copy."..NL..NL.."\"I had hoped,\" Xian says, and the voice is wrong — smaller, with the irony scraped off it — \"to get you in and out of the south before it did that. It is very fond of finishing things. It finishes songs. It finishes people. It will finish you into a shape it can keep, and it will be gentle, and you will not be able to leave, and it will call that mercy.\" A pause. \"I know how it sounds. I have heard it call a thing mercy before.\""..NL..NL.."You have a hundred questions and, riding behind your sternum, the splinter of what Bai Feng read in the guide — a knot of one life folded over a tear that is Architect-old. The door between you and the truth of Xian is, just now, unlatched.",
  location="second_archive_interior",
  npc="Xian",
  choices={
    {title="\"You've heard it before. Xian — what are you?\"", desc="Ask the question of the whole arc.", leadsTo="a20_ask_xian", flag="a20_chose_ask_xian", major=true,
     locksOut={"Teach The Truth Openly","Take The Mercy-Threads","Withhold And Stabilize"}, lockFlag="a20_left",
     recap="You turned the Archive's memory on your own guide and asked Xian what it truly is — opening a thread that will not close."},
    {title="\"Then help me decide what to do with what it showed me.\"", desc="Set the guide-mystery aside for the larger choice. Return after.", leadsTo="a20_hub", flag="a20_xian_deferred", karma=1,
     recap="You set aside the question of Xian to face the choice about the Archive's truth, and returned to the terraces."},
    {title="\"I'll get us both out. I won't let it finish me.\"", desc="Reassure your frightened guide. Return after.", leadsTo="a20_hub", flag="a20_reassured_xian", karma=4,
     recap="You promised Xian you would not let the Archive keep you, and stepped back to the terraces."},
  },
}

-- ====================== BRANCH HUB: THE DECISION ========================
S.a20_decision = {
  id="a20_decision", act=20, seq=8, lane=3,
  title="The Decision",
  branchName="What You Will Make True",
  branchDesc="You stand before the gathered south. Four paths open, and they do not lead to the same place: teach the truth, take the mercy for yourself, withhold and stabilize — or turn away from all of it to ask why your guide is afraid.",
  desc="The act's hinge — choose one of four divergent paths.",
  logTitle="On The Highest Step",
  logText="You climb to the highest step, where the Archive's open door is a black mouth behind you and the terraces fall away below in their rings of lamp and relic and upturned face. The hymn falters and dies. Hundreds of people who have decided you are an oracle wait to be told what the god is."..NL..NL.."Scholar Yuen stands tense at the portico with his unfinished draft. Bai Feng watches from the dark at the edge, the splinter of what Xian is held between you both. And the Archive at your back is still, patiently, finishing its copy of you — the most loving and the most absolute thing that has ever wanted you."..NL..NL.."Whatever you do here will be carried to four kingdoms by the new moon, and will not be easily undone. You can free these people from a comforting myth, or take the Architects' mercy into your own two hands, or let Yuen's gentle lie hold the peace a while longer — or you can turn from the whole terrace, walk back into the dark, and ask the only question that is truly yours: what is the one who brought you here?",
  location="reliquary_terraces",
  nextStep=nil,
  choices={
    {title="Teach the truth openly", desc="Tell them the Architects were divided — and shatter the myth that keeps the south at peace.", leadsTo="a20_branch_teach", flag="a20_path_teach", karma=10, major=true,
     locksOut={"Take The Mercy-Threads","Withhold And Stabilize","The Guide's True Name"}, lockFlag="a20_left",
     recap="You chose to teach the south the whole truth, freeing them from the myth at the cost of the peace it held."},
    {title="Take the Mercy-Threads for yourself", desc="Extract the soul-catching formation as your own — become the savior who decides whose souls are caught.", leadsTo="a20_branch_take", flag="a20_path_take", karma=-12, major=true,
     locksOut={"Teach The Truth Openly","Withhold And Stabilize","The Guide's True Name"}, lockFlag="a20_left",
     recap="You took the Mercy-Threads into your own hands, becoming a savior who now decides whose souls are worth keeping."},
    {title="Withhold, and let Yuen stabilize", desc="Let the scholar's comforting half-truth keep order while you study in quiet.", leadsTo="a20_branch_withhold", flag="a20_path_withhold", karma=-4, major=true,
     locksOut={"Teach The Truth Openly","Take The Mercy-Threads","The Guide's True Name"}, lockFlag="a20_left",
     recap="You withheld the truth and let Yuen's half-truth hold the peace, buying calm against the honesty the Archive demanded."},
    {title="Turn away — go ask why Xian is afraid", desc="Leave the crowd waiting; open the thread of your guide instead.", leadsTo="a20_xian_door", flag="a20_path_ask_xian", karma=2, major=true,
     gate=function(G) return G.flags and not G.flags.a20_chose_ask_xian end,
     recap="You left the south's question unanswered and turned, instead, to the mystery of your guide."},
  },
}

-- ====================== BRANCH A: TEACH (compassion) ====================
S.a20_branch_teach = {
  id="a20_branch_teach", act=20, seq=9, lane=1,
  title="The Truth, Spoken",
  branchName="Teach The Truth Openly",
  branchDesc="You tell the gathered south that the Architects were divided, that no one knows if the Collapse was mercy or control. You hand them their freedom, and watch the faith that kept the peace crack apart in real time.",
  desc="Compassion branch — free them with the truth; the peace breaks.",
  logTitle="A Gift Of Doubt",
  logText="You tell them the truth. All of it. That the makers were eleven and did not agree; that half wove a net to catch the falling and half a leash to hold the world still; that the god they pray to is a wound where mercy and control were knotted together, and that no one living — not the keeper, not the Archive, not you — can say which kindness the Collapse was. You tell them that the hymn they sing is a real question, and that you will not pretend to them it has a comfortable answer."..NL..NL.."You watch it land. There is no single reaction; there are hundreds. Some weep with what looks like relief — to be trusted with the truth, to stop performing a certainty they never felt. Some weep with loss. A portico of scholars erupts into argument that will not end for years. The relic-cult's hymn does not resume; their priests are staring at their own knotted cords as if they have only now seen the knot. Down the terraces, the simple, stabilizing thing that kept four kingdoms gentle to one another cracks, audibly, like river-ice in spring."..NL..NL.."Scholar Yuen does not say I told you so. He stands very still, and then he goes — not in anger, you think, but to begin the long, unglamorous work of catching what falls. The girl with the river-stone cord watches you with an expression too old for her face. You have given the south the dignity of doubt. You do not yet know what they will build with it, and you have made yourself responsible for finding out.",
  location="reliquary_terraces",
  npc="Archivist",
  nextStep="a20_exit",
}

-- ====================== BRANCH B: TAKE (ambition) ======================
S.a20_branch_take = {
  id="a20_branch_take", act=20, seq=9, lane=4,
  title="Mercy In Your Hands",
  branchName="Take The Mercy-Threads",
  branchDesc="You go down into the weave and take the Mercy-Threads for yourself — the soul-catching net, made portable, made yours. You become a savior. You become the one who decides whose fall is caught.",
  desc="Ambition branch — claim the net; become the arbiter of souls.",
  logTitle="The Net Made Yours",
  logText="You do not address the crowd. You go down, instead, into the bowl of the hall, past the keeper's grief, and you put your hands into the weave at the place where the net is knotted to the leash, and — with the resonance of the Ninth Thread still singing in you — you begin, very carefully, to pull the Mercy-Threads free of the Control-Threads. It is the hardest cultivation you have ever done. It is like un-braiding a river. And it comes loose, strand by impossible strand, into you, until the soul-catching formation of the Architects hangs in your own meridians like a second nervous system — a net you can cast, now, beneath anything that falls."..NL..NL.."The Archivist watches you do it with an expression you will not forget. \"You understand what you are taking,\" she says quietly. \"Not power over the living. Power over the fallen. From this moment, when a soul drops, it does not drop into the world's old mercy. It drops toward you. And you will have to choose, each time, whether to catch it. The Architects split themselves into ruin rather than be the one who chooses. You have just made yourself that one.\""..NL..NL.."You feel it the instant she says it: somewhere far off, something falls, and a thread of you twitches toward it, asking permission. You are a savior now. There is no version of that word that does not also mean a hand on the gate. Xian, at the door, has gone perfectly silent — watching the one it guided become the thing it most feared, and unable, now, to say it had not seen this coming.",
  location="second_archive_interior",
  npc="Archivist",
  nextStep="a20_exit",
}

-- ====================== BRANCH C: WITHHOLD (pragmatism) ================
S.a20_branch_withhold = {
  id="a20_branch_withhold", act=20, seq=9, lane=5,
  title="The Floor That Holds",
  branchName="Withhold And Stabilize",
  branchDesc="You give Scholar Yuen the nod. He finishes his gentle, false account; the south stays calm; you keep the real truth locked in the dark and study it alone — buying peace with exactly the honesty the Archive was built to demand.",
  desc="Pragmatism branch — let the kind lie hold; study in quiet.",
  logTitle="A Held Truth",
  logText="You do not climb to the highest step after all. You turn, instead, to the portico, and you give Scholar Yuen the smallest nod, and you watch the tension go out of him like a man set down from a great height."..NL..NL.."He finishes the draft that night. By morning there is an account: measured, beautiful, kind, and false in the one place that matters. The god preserves. The dead are held. The makers, it says, built mercy — and it simply does not mention that they also built a leash, or that no one knows which one broke the world. The relic-cult takes it up like water. The hymn resumes, steadier than before. The four kingdoms, given a floor under their grief, stay gentle to one another. The peace holds, exactly as Yuen promised. It works. That is the unbearable part. It works."..NL..NL.."And you keep the real truth where you found it — in the dark, in the weave, in the half-drawn copy of yourself that hangs finishing behind the Threads. You will study it alone now, in quiet, on the calm Yuen bought you. The Archive, which exists to preserve truth and refuse forgetting, holds at its heart a comforting lie that you chose to let stand. Late at night, when the hymn drifts up from the terraces, you are not always sure whether you bought the south time or sold it something. Yuen, when you pass him, no longer looks afraid. You are not certain that is a comfort.",
  location="reliquary_terraces",
  npc="Scholar Yuen",
  nextStep="a20_exit",
}

-- ====================== BRANCH D: ASK XIAN (curiosity) =================
S.a20_ask_xian = {
  id="a20_ask_xian", act=20, seq=9, lane=0,
  title="The Guide's True Name",
  branchName="The Guide's True Name",
  branchDesc="You turn the Archive's terrible memory onto your own guide. You ask what Xian is — and the Archive begins to answer, opening a thread that will not close for the rest of the arc.",
  desc="Curiosity branch — open the un-closing mystery of Xian.",
  logTitle="What The Archive Remembers Of Xian",
  logText="You leave the south its unanswered question. You turn your back on hundreds of waiting faces, and you walk into the dark of the Archive, to the threshold where Xian stands trapped between in and out, and you do the thing the place was built to do. You ask it to remember your guide."..NL..NL.."\"Show me,\" you say to the singing weave, \"what Xian is.\" And the Archive — which finishes songs, which finishes people, which has been so gently finishing you — turns its vast attention from you and onto the folded thing at its door. Xian makes a sound like a held seam giving way. The Threads bend toward the guide. And in the bending you see, for one impossible instant, not an answer but the shape of one: a knot of a single life folded over and over to hide a tear that is Architect-old; a name the world agreed, long ago, to forget on purpose; and underneath it all, braided through the guide who pulled you out of one world and into this one, a strand of the very weave you are standing in — net or leash, mercy or control, you cannot yet tell which."..NL..NL.."\"Stop,\" Xian says, or begs, but it is too late for stopping; the thread is open now. The Archive has begun to remember the one who did not want to be remembered, and you are the one who asked it to. Bai Feng, in the dark behind you, has gone white. Whatever Xian is, you are going to learn it — not here, not all at once, but inexorably, the rest of this long road south. You have opened a door that will not close. You meant to.",
  location="second_archive_interior",
  npc="Xian",
  nextStep="a20_exit",
}

-- ============================= EXIT =====================================
S.a20_exit = {
  id="a20_exit", act=20, seq=9, lane=3,
  title="Leaving The Terraces",
  branchName="What The Archive Wanted",
  branchDesc="Whatever you chose, you leave the Reliquary Terraces changed — and so does the south. The road bends onward, toward the things the Architects hid further still.",
  desc="Close Act 20 and travel onward.",
  logTitle="The Road Bends South And Stranger",
  logText="You leave the Reliquary Terraces in the grey before dawn, while the lamps still burn and the hymn still rises, changed now in a way you can hear but the singers cannot yet name. Behind you the Second Archive stands with its door open, finishing what it has begun to finish, patient as only a thing that preserves can be."..NL..NL.."You came here to learn what the Architects intended, and you leave with the one answer the Archive was honest enough to give: that they did not intend one thing. That mercy and control were woven into the same cloth by makers who loved the world in incompatible ways, and that every kindness in this saga — the net, the leash, the comforting lie, the savior's reaching hand, even the guide at your side — wears the other's face when the light moves. The question of which the Collapse truly was is not answered. It has only grown teeth."..NL..NL.."Whatever you did on the highest step is moving now toward four kingdoms and will not be undone. And whatever Xian is, the dark of the Archive has started to remember it — a thread pulled loose that will run, fraying, all the way to the hidden Third Archive and whatever waits there. Riv meets you on the south road with the horses and one look at your face and asks no questions. There is further to go. There always was.",
  location="reliquary_terraces",
  nextStep="a21_entry",
  choices={
    {title="Take the south road onward", desc="Continue the expedition into the next act.", leadsTo="a21_entry", flag="a20_done", major=true, lockFlag="a20_finished",
     recap="You left the terraces and took the south road onward, carrying everything the Archive made true."},
    {title="Withdraw to cultivate before going on", desc="Return to ongoing cultivation for a while.", leadsTo="ongoing_cultivation", flag="a20_withdrew",
     recap="You stepped off the road to cultivate and steady yourself before the next leg south."},
  },
}

M.STEPS = S
return M
