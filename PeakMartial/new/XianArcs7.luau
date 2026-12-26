-- XianArcs7 v28 part 28: THE CAST. People who live in more than one story.
-- Each person has their own long thread, and WHO they are to you depends on who you are: the same princess is the girl you
-- pull out of an ambush on the refugee road, the royal who drafts you out of a sect, the general who burns your cult, the
-- inspector at your cage, or only a rumour in the forest. Anyone can die by your hand (a kill is always a fight, and some of
-- them are far stronger than you). A death is remembered: every road that needs that person closes, and the people who loved
-- them remember it too. The threads cross each other (and XianWeb joins them to every other arc), so the story is a web.
local M = { STEPS = {}, list = {}, echoes = {} }

-- a death is permanent: roads that need this person close (XianMind.deadIn), and the cast remembers
local function died(G, name, key)
	G.flags = G.flags or {}
	G.flags.voiceKilled = type(G.flags.voiceKilled) == "table" and G.flags.voiceKilled or {}
	G.flags.voiceKilled[name] = true
	G.flags["cs_dead_" .. key] = true
end
M.died = died
local function dead(G, key) return G.flags and G.flags["cs_dead_" .. key] end
local function f(G, k) return G.flags and G.flags[k] end

-- node: { key, title, text, choices = { { title, desc, karma, to ("end" = back to the road), {opts} } }, loc, route, dies = { name, key } }
-- opts: req, flag, tag, fx, recap, fight = { name, realm }, gate
local function arc(a)
	local first
	for _, n in ipairs(a.nodes) do
		local id = a.id .. "_" .. n[1]
		if n[1] == "start" then id = a.id end
		first = first or id
		local s = { id = id, title = n[2], branchName = n[2], arcTitle = a.title, desc = n.desc or "", logTitle = n[2], logText = n[3], location = n.loc or a.loc, cast = a.id, choices = {}, fx = n.fx, noLoops = true }
		if n.route then s.route = n.route end
		if n[1] == "start" then          -- a thread whose person is already dead: the road there is only a memory
			s.logText = "You hear the name in passing, and for a moment you think of going to find them. Then you remember. That story ended when they did."
			s.choices = { { title = "Walk on", desc = "Some roads are closed for good.", karma = 0, leadsTo = "__return", quiet = true } }
		end
		if n.dies then local who, key = n.dies[1], n.dies[2]; s.route = function(G) died(G, who, key); return nil end end
		for _, c in ipairs(n.choices or {}) do
			local o = c[5] or {}
			local to = c[4] == "end" and "__return" or (c[4]:find("^cs_") and c[4] or a.id .. "_" .. c[4])
			if n[1] == "start" then break end
			table.insert(s.choices, { title = c[1], desc = c[2], karma = c[3], leadsTo = to, req = o.req, flag = o.flag, tag = o.tag, fx = o.fx, recap = o.recap, fight = o.fight, gate = o.gate, major = o.major })
		end
		M.STEPS[id] = s
	end
	table.insert(M.list, { id = a.id, who = "any", start = first, prio = a.prio or 1, title = a.title, cast = true, test = function(G) return not dead(G, a.id:sub(4)) end })
end

-- ══════════════════════════════════════════════ PRINCESS YUE LIAN of the Red Dynasty
arc { id = "cs_yue", title = "The Runaway Princess", loc = "refugee_road", nodes = {
	{ "start", "The Runaway Princess", "", desc = "A princess on the run, and a throne that wants her dead.",
		route = function(G)
			if dead(G, "yue") then return "cs_yue_ghost" end
			local p = G.path
			if p == "demon" then return "cs_yue_purge" elseif p == "human" then return "cs_yue_guest" elseif p == "hybrid" then return "cs_yue_cages" elseif p == "beast" and not require(game:GetService("ReplicatedStorage"):WaitForChild("XianKin")).of(G) then return "cs_yue_rumour" end
			return "cs_yue_rescue"
		end },
	{ "rescue", "The Girl in the Ditch", "The refugee road is used to screaming, so nobody turns when it starts. You do.\n\nThree men in plain grey coats have a girl pinned in the ditch. She is dressed like everyone else on this road, in mud and rags, but she fights like someone who was taught to, and the men are not bandits. Bandits don't carry matching knives. Bandits don't say 'Your Highness' as they raise them.\n\nShe sees you over their shoulders. She doesn't beg. She just looks at you, the way a drowning person looks at the only rope in the river, and waits to see what kind of person you are.",
		choices = {
			{ "Pull them off her", "Three trained killers. You'll have to be faster than them.", 8, "flight", { flag = "cs_yue_friend", tag = "mercy", fight = { name = "The men in grey coats", realm = 0 }, recap = "You saved a girl in the ditch from three assassins. She is Princess Yue Lian." } },
			{ "Wait, then sell her to whoever pays most", "Royal blood is worth a fortune to someone.", -10, "sold", { tag = "guile", recap = "You watched the assassins fail, and took the princess to sell." } },
			{ "Keep walking", "Not your fight. Not your princess.", -2, "end", { flag = "cs_yue_ignored", recap = "You walked past a princess dying in a ditch." } } } },
	{ "guest", "The Tithe of Servants", "Every ten years the Red Dynasty takes a tithe from the sects: not gold, but people. This year the dynasty sends its princess to choose them herself.\n\nShe is younger than you expected, and colder. Princess Yue Lian walks down the line of Azure Bell servants as if she were choosing horses, and the elders bow so low that their beards touch the floor. She stops in front of you. Looks at your hands, your face, your eyes.\n\n'This one,' she says. 'This one looked at me as if I were a person. Nobody here has done that in a week.' She turns to the sect master. 'I'll take this one.'",
		choices = {
			{ "Go with her", "A servant at court is still a servant, but closer to the fire.", 2, "court", { flag = "cs_yue_friend", recap = "Princess Yue Lian took you from the Azure Bell to serve at court." } },
			{ "Refuse her in front of everyone", "Nobody refuses the dynasty. Somebody should.", 0, "hunted", { flag = "cs_yue_enemy", tag = "truth", recap = "You refused Princess Yue Lian in front of the whole sect." } },
			{ "Kill her where she stands", "One step, one strike. Then let the world burn.", -15, "dead", { tag = "ruthless", fight = { name = "Princess Yue Lian and her escort", realm = 1 } } } } },
	{ "purge", "The Princess Who Burns Temples", "The faithful come running down the catacomb stairs with soot on their faces. Soldiers, they say. Red banners. A woman leading them.\n\nYou go up to see. The Red Dynasty has come for your cult, and at its head, on a white horse, is Princess Yue Lian, who has burned eleven temples this year and means this to be twelve. She looks at you, standing at the mouth of your own catacomb, and you can see her decide what you are: a false god, and a short afternoon's work.\n\n'Come out,' she says. 'Kneel, and I will let your worshippers go home. Fight, and I won't.'",
		choices = {
			{ "Face her yourself", "Gods don't kneel.", -2, "duel", { flag = "cs_yue_enemy", tag = "dominion", recap = "You refused to kneel to Princess Yue Lian at the catacomb mouth." } },
			{ "Kneel, and go with her as a hostage", "Your faithful live. You find out what she really wants.", 8, "court", { flag = "cs_yue_hostage", tag = "sacrifice", recap = "You knelt to Princess Yue Lian to save your faithful." } },
			{ "Kill the princess before her soldiers can move", "Strike first. Strike the head.", -12, "dead", { tag = "ruthless", fight = { name = "Princess Yue Lian on her white horse", realm = 2 } } } } },
	{ "cages", "The Inspector at the Bars", "The halfblood hunters who caged you answer to someone, and today she comes to look at what she is paying for.\n\nPrincess Yue Lian walks down the row of cages with a cloth over her nose. The hunters are nervous around her. She stops at yours. She looks at the fresh ink on your skin, at the bars, at the bowl of grey water on the floor, and something moves in her face that she doesn't let reach her voice.\n\n'Tell me,' she says quietly, so that the hunters can't hear, 'what they told me about you, and what is true.'",
		choices = {
			{ "Tell her everything they do here", "Let her look at it properly.", 6, "flight", { flag = "cs_yue_friend", tag = "truth", recap = "You told Princess Yue Lian the truth about the cages, and she opened yours." } },
			{ "Say nothing, and spit at her feet", "She pays for this. She can live with it.", -2, "hunted", { flag = "cs_yue_enemy", recap = "You spat at Princess Yue Lian's feet through the bars." } },
			{ "Snatch her sleeve through the bars", "She came close enough. Let her guards come and get her.", -15, "dead", { tag = "hunger", fight = { name = "Princess Yue Lian", realm = 0 } } } } },
	{ "rumour", "Soldiers in the Forest", "There are men in the forest today, the kind that smell of oil and iron. They are searching for someone. You hear them call it 'Her Highness' and 'the girl' and, when they think nobody is listening, 'the body'.\n\nThe pack doesn't care about human business. But the wind is from the east, and on the east wind there is a scent: one frightened human, alone, hiding somewhere the soldiers haven't thought to look yet.",
		choices = {
			{ "Leave the humans to their business", "Their kings and queens are nothing to the forest.", 0, "end", { flag = "cs_yue_never", recap = "Soldiers searched the forest for a princess. You let them." } },
			{ "Follow the frightened scent", "Something in you wants to see.", 4, "wolfmeet", { tag = "bond" } } } },
	{ "wolfmeet", "Bread in a Hollow Tree", "She is hiding in a hollow oak, a girl in torn red silk, with a broken arrow in her hand that she holds like a knife. When she sees you she freezes. Then, slowly, she tears a piece off the bread in her pocket and holds it out.\n\n'You're not one of them,' she whispers. 'Please don't be one of them.'\n\nThe soldiers' voices are getting closer.",
		choices = {
			{ "Lead the soldiers away from her", "They will chase a wolf before they search a tree.", 8, "flight", { flag = "cs_yue_friend", tag = "mercy", recap = "You led the soldiers away from Princess Yue Lian's hiding place." } },
			{ "Howl, and let them find her", "This is human business after all.", -6, "end", { flag = "cs_yue_betrayed", recap = "You howled and the soldiers found the princess." } } } },
	{ "flight", "The Regent's Lie", "Two days later she tells you who she is, and why the men in grey wanted her dead.\n\n'My father didn't die of a fever,' Yue Lian says. She is sitting by your fire, eating with her fingers, and she looks younger than any princess should. 'My uncle Shao poisoned him and called it a fever, and now he is Regent, and I am a problem he is solving.' She throws a bone into the flames. 'Captain Huo Ren is waiting for me in Stonegate with forty loyal men. If I reach him, I can take the throne back. If I don't, nobody will ever know what my uncle did.'\n\nShe looks at you. 'You don't owe me anything. I know that.'",
		choices = {
			{ "Take her to Stonegate", "Forty loyal men and a stolen throne. Why not.", 6, "court", { flag = "cs_yue_friend", recap = "You brought Princess Yue Lian to Captain Huo Ren in Stonegate." } },
			{ "Tell her to give up the throne and live", "Thrones eat people. She could just be free.", 3, "free", { tag = "harmony" } },
			{ "Send word to the Regent", "He would pay well for her.", -12, "sold", { tag = "guile", recap = "You sent word to the Regent about the princess." } } } },
	{ "sold", "The Price of a Princess", "The Regent's men pay in sealed bags of Spirit Stones and do not count the change. They bind her hands with silk rope, gently, as if that makes it better.\n\nYue Lian doesn't scream. She doesn't curse you either. She just looks at you as they lead her away, and you will remember that look for longer than you will remember the money.",
		choices = {
			{ "Take the money and go", "It's done.", -8, "end", { fx = { stones = 8 }, flag = "cs_yue_betrayed", recap = "You sold Princess Yue Lian to the Regent." } },
			{ "Change your mind and fight for her", "Too late to be good. Not too late to be useful.", 6, "flight", { fight = { name = "The Regent's men", realm = 1 }, flag = "cs_yue_friend", recap = "You sold the princess, then fought to take her back." } } } },
	{ "hunted", "The Princess Remembers", "You thought it was over. It isn't. The Red Dynasty has a long memory, and its princess has a longer one.\n\nThere are posters with your face on them in every town now. Bounty hunters follow you at a careful distance, waiting for a sign that you are weak. And at the head of the hunt, they say, rides Captain Huo Ren, the princess's own sworn guard, who has never once failed to bring back what she asked for.",
		choices = {
			{ "Keep running", "Let them chase you until they are tired.", 0, "duel", { recap = "You ran from the Red Dynasty's hunters." } },
			{ "Ambush the captain", "Cut off the hunt at its head.", -6, "duel", { fight = { name = "Captain Huo Ren", realm = 2 }, flag = "cs_huo_beaten", recap = "You ambushed Captain Huo Ren on the road." } },
			{ "Walk into her camp and surrender", "End this with words, if words still work.", 6, "court", { flag = "cs_yue_hostage", tag = "sacrifice", recap = "You surrendered to Princess Yue Lian." } } } },
	{ "duel", "Red Silk, Bare Steel", "In the end, there is nobody between you. The soldiers are gone or dead or watching from a distance. Princess Yue Lian stands in front of you with a sword she knows how to use, and the wind pulls at her red sleeves.\n\n'I could have liked you,' she says. 'In another story.'",
		choices = {
			{ "Kill her", "There is only this story.", -15, "dead", { fight = { name = "Princess Yue Lian", realm = 1 }, tag = "ruthless" } },
			{ "Beat her, and let her go", "Prove you could have.", 6, "end", { fight = { name = "Princess Yue Lian", realm = 1 }, flag = "cs_yue_spared", tag = "mercy", recap = "You beat Princess Yue Lian and spared her life." } },
			{ "Lower your weapon and offer a truce", "Two people tired of the same war.", 4, "end", { flag = "cs_yue_truce", tag = "harmony", recap = "You and Princess Yue Lian agreed to a truce." } } } },
	{ "court", "The Red Court", "The Red Court is a hall of lacquer and gold so bright that it looks wet. Regent Shao sits on the throne that isn't his, an old man with soft hands and a hard smile, and the whole court is holding its breath.\n\nYue Lian walks in with you at her side and Captain Huo Ren's loyal men at her back, and says to the court, clearly, 'My uncle murdered my father.' The court looks at the Regent. The Regent looks at you.\n\n'Prove it,' he says.",
		loc = "red_court_throne",
		choices = {
			{ "Read Wen Sheng's stolen proof aloud", "The scholar found the poisoner's ledger.", 8, "crown", { req = { flag = "cs_wen_proof" }, fx = { insight = 6 }, recap = "You read the Regent's poison ledger aloud in the Red Court." } },
			{ "Strike the Regent down before he can answer", "Proof is for people who have time.", -6, "crown", { fight = { name = "Regent Shao and his guard", realm = 3 }, flag = "cs_regent_dead", recap = "You killed Regent Shao on the throne steps." } },
			{ "Let her argue it, and protect her while she does", "It is her throne. Her fight.", 6, "crown", { flag = "cs_regent_exiled", recap = "Yue Lian won the court with words while you guarded her." } },
			{ "Kill the princess and take the throne yourself", "The Regent showed you how it's done.", -20, "usurp", { fight = { name = "Princess Yue Lian and Captain Huo Ren", realm = 3 }, tag = "dominion" } } } },
	{ "crown", "Sworn to the Throne", "Queen Yue Lian is crowned on a grey morning, in a hall that still smells of smoke. She looks tired. She looks like she might be good at this.\n\nAfterwards she finds you on the palace steps. 'I have a title for you,' she says. 'Sworn sibling of the throne. It means the dynasty owes you, forever. It also means the dynasty's enemies are yours, forever.' She smiles a little. 'I'd understand if you said no.'",
		loc = "red_court_throne",
		choices = {
			{ "Accept, and become her sworn sibling", "A queen for family. Her enemies for yours.", 6, "end", { flag = "cs_yue_sworn", fx = { story = 0.03 }, major = true, recap = "You became the sworn sibling of Queen Yue Lian." } },
			{ "Refuse, and walk on as you are", "Friends don't need titles.", 3, "end", { flag = "cs_yue_crowned", fx = { insight = 4 }, recap = "You helped Yue Lian take her throne and walked away free." } } } },
	{ "free", "A Girl With Short Hair", "She cuts her hair with your knife that night, all of it, and throws the long black ropes of it into the fire. 'There,' she says. 'Princess Yue Lian died in a ditch on the refugee road. Ask anyone.'\n\nIn the morning she is just a girl called Lian, who wants to learn to fish, and doesn't know how to cook rice, and laughs more than you ever heard her laugh as a princess. The Regent keeps his stolen throne. Somewhere, Captain Huo Ren keeps waiting.",
		choices = {
			{ "Teach her to fish, then let her go her own way", "Everyone deserves a small life, if they want one.", 6, "end", { flag = "cs_yue_free", tag = "mercy", recap = "Yue Lian gave up her crown and became nobody, with your help." } },
			{ "Keep her with you", "Two nobodies are safer than one.", 4, "end", { flag = "cs_yue_companion", tag = "bond", recap = "Lian, who was once a princess, travels with you now." } } } },
	{ "usurp", "The Stolen Stolen Throne", "The throne is very uncomfortable. Nobody tells you that.\n\nThe court kneels to you because the alternative is lying on the floor beside the bodies. Regent Shao kneels first, which tells you everything about him. Outside, the city is already rioting, and in the provinces, generals are counting their soldiers and wondering how strong you really are.",
		loc = "red_court_throne", dies = { "Yue Lian", "yue" },
		choices = { { "Rule by fear", "It is the only thing they understand now.", -10, "end", { flag = "cs_usurper", fx = { stones = 10 }, major = true, recap = "You murdered the princess and seized the Red Throne." } } } },
	{ "dead", "A Dynasty in Mourning", "Princess Yue Lian is dead by your hand.\n\nThe news travels faster than you do. Bells ring in the Red Dynasty's capital for three days. On the fourth, the Regent declares a day of mourning, and smiles through all of it. Her loyal guard, Captain Huo Ren, swears an oath in front of the whole city that he will not sleep under a roof until you are dead.\n\nEvery road that needed her is closed now. Some of them were roads you might have wanted.",
		dies = { "Yue Lian", "yue" },
		choices = { { "Live with it", "There is no other way to live with it.", -4, "end", { flag = "cs_feud_red", recap = "You killed Princess Yue Lian. The Red Dynasty will not forget." } } } },
	{ "ghost", "Her Name on Every Wall", "The Red Dynasty is still in mourning for the princess you killed. Her portrait hangs in every inn, black ribbons on the frame. People stop talking when you walk in.",
		choices = { { "Keep your head down", "They don't know your face. Yet.", 0, "end" } } },
} }

-- ══════════════════════════════════════════════ CAPTAIN HUO REN, the princess's sworn guard
arc { id = "cs_huo", title = "The Sworn Guard", loc = "stonegate_town", nodes = {
	{ "start", "The Sworn Guard", "", desc = "A captain who has never once failed his princess.",
		route = function(G)
			if dead(G, "huo") then return nil end
			if dead(G, "yue") or f(G, "cs_feud_red") then return "cs_huo_vengeance" end
			if f(G, "cs_yue_friend") or f(G, "cs_yue_sworn") or f(G, "cs_yue_crowned") then return "cs_huo_oath" end
			if f(G, "cs_yue_enemy") then return "cs_huo_hunter" end
			return "cs_huo_stranger"
		end },
	{ "stranger", "The Captain at the Inn", "He sits alone at the back of the Stonegate inn with a cup he hasn't touched, a big scarred man in a captain's coat with the badges torn off. Forty soldiers sit at the other tables, quietly, the way soldiers wait when they don't know what for.\n\nWhen you sit near him he says, without looking up, 'I am looking for a girl. Nineteen. Clever. Runs like a deer and fights like her mother did. Have you seen her on the road?' He finally looks at you. 'I'll pay anything. I have nothing left, but I will pay it.'",
		choices = {
			{ "Promise to look for her on the refugee road", "Somebody should.", 6, "cs_yue", { recap = "You promised Captain Huo Ren you would look for his princess." } },
			{ "Tell him to give up. She's dead", "You don't know that. You say it anyway.", -4, "drink", { recap = "You told Captain Huo Ren his princess was dead." } },
			{ "Offer to sell him information you don't have", "A desperate man is a rich man, for a while.", -8, "drink", { fx = { stones = 3 }, tag = "guile" } } } },
	{ "drink", "The Captain's Cup", "He drinks his tea, finally, all of it, stone cold, and pours another, and by midnight his forty men have quietly left one by one, and he is alone. He tells you about her: the time she climbed the palace roof, the time she bit a duke. He laughs at the stories, and then he stops laughing.",
		choices = {
			{ "Sit with him until morning", "Grief shouldn't sit alone.", 4, "end", { flag = "cs_huo_friend", tag = "bond", recap = "You sat with Captain Huo Ren through the worst night of his life." } },
			{ "Leave him to it", "His grief is not yours.", 0, "end" } } },
	{ "oath", "A Soldier's Thanks", "Captain Huo Ren finds you before dawn, in full armour, and kneels on the wet stones of the courtyard. It takes a long time. His knees are old.\n\n'You brought her back to me,' he says. 'I swore my life to the princess when she was six. I have nothing else to swear. So I will swear you this instead: whatever comes for you, I will stand in front of it once. Just once. Choose when well.'",
		choices = {
			{ "Ask him to teach you to fight like a soldier", "Real fighting, not sect dances.", 2, "training", { flag = "cs_huo_friend" } },
			{ "Raise him up and tell him there's no debt", "He's given enough.", 6, "end", { flag = "cs_huo_friend", fx = { insight = 3 }, recap = "Captain Huo Ren offered you his oath. You told him there was no debt." } } } },
	{ "training", "Mud and Shields", "He trains you the way soldiers are trained: badly fed, short of sleep, and in the mud. No techniques with poetic names. Just how to stand so you don't fall, how to keep your guard up when your arms are dead, how to keep killing when every part of you has stopped wanting to.\n\n'Sects teach you how to win,' he says, knocking you into the mud for the twentieth time. 'Armies teach you how to survive losing. Up.'",
		choices = {
			{ "Get up. Again", "And again.", 4, "end", { flag = "cs_huo_trained", fx = { body = 2, mastery = 3 }, recap = "Captain Huo Ren taught you to fight like a soldier." } } } },
	{ "hunter", "The Captain on Your Trail", "You know he's coming before you see him. Captain Huo Ren doesn't hide. He rides behind you openly, one day back, then half a day, then close enough that at night you can see his fire.\n\nOn the fifth night he walks into your camp alone, sits down across your fire, and says, 'She wants you brought back. Alive, she says. I am going to try to do what she says.'",
		choices = {
			{ "Go with him", "Let the princess say it to your face.", 4, "cs_yue_court", { flag = "cs_yue_hostage", recap = "You let Captain Huo Ren take you to the princess." } },
			{ "Fight him", "He'll have to drag you.", -2, "end", { fight = { name = "Captain Huo Ren", realm = 2 }, flag = "cs_huo_beaten", recap = "You beat Captain Huo Ren in single combat." } },
			{ "Kill him", "He'll never stop. Make him stop.", -12, "dead", { fight = { name = "Captain Huo Ren", realm = 2 }, tag = "ruthless" } } } },
	{ "vengeance", "No Roof Until You Die", "He has kept his oath. You can see it in him: the beard grown wild, the armour rusting at the joints, the cough of a man who has slept in the rain for a season. Captain Huo Ren has not slept under a roof since you killed his princess, and he has found you.\n\nHe doesn't make a speech. He has had months to make a speech and has decided against it. He draws his sword.",
		choices = {
			{ "Kill him too", "Finish what you started.", -10, "dead", { fight = { name = "Captain Huo Ren, who swore to kill you", realm = 3 }, tag = "ruthless" } },
			{ "Let him take one strike, and walk away", "You owe him that.", 6, "end", { fx = { hp = 1 }, flag = "cs_huo_spared", recap = "You let Captain Huo Ren strike you once, for the princess." } },
			{ "Run", "He's old. He's tired. He'll keep coming.", -2, "end", { flag = "cs_huo_hunting" } } } },
	{ "dead", "The Captain Falls", "Captain Huo Ren dies the way he lived, facing the right way, and his last word is her name.\n\nYou bury him because nobody else will. It is not much of a grave. It is more than he would have given you.",
		dies = { "Huo Ren", "huo" },
		choices = { { "Walk on", "Two of them now.", -2, "end", { recap = "You killed Captain Huo Ren." } } } },
} }

-- ══════════════════════════════════════════════ LADY MEI, the fox-headed stallholder of the Demon Market
arc { id = "cs_mei", title = "The Fox of the Night Market", loc = "demon_market", nodes = {
	{ "start", "The Fox of the Night Market", "", desc = "She sells years, memories and promises, and she has noticed you.",
		route = function(G)
			if dead(G, "mei") then return nil end
			if G.path == "demon" then return "cs_mei_patron" end
			return "cs_mei_debt"
		end },
	{ "debt", "A Year You Didn't Spend", "You wake in the Demon Market with no memory of arriving, a taste of plums in your mouth, and a receipt in your hand. It is beautifully written. It says that you, of your own free will, have sold one year of your life to Lady Mei, to be collected at her convenience.\n\nShe is waiting at her stall, the fox head smiling, as always. 'You were very charming last night,' she says. 'Don't look so worried. I almost never collect. Unless you do me a favour, of course, and then I tear it up.' She leans closer. 'There is a little thief in Stonegate who took something of mine. A girl called Sparrow. Bring her to me.'",
		choices = {
			{ "Agree to find Sparrow", "A girl for a year. It's only business.", -4, "hunt", { flag = "cs_mei_deal" } },
			{ "Refuse. Let her collect", "You won't buy back your life with someone else's.", 6, "collect", { tag = "sacrifice" } },
			{ "Find a way to cheat the contract", "Every contract has a crack.", 0, "cheat", { tag = "guile" } } } },
	{ "patron", "A Sponsor for a Small God", "Lady Mei visits your catacomb in person, which no one from the Demon Market has done in a hundred years. She brings gifts: incense that makes the faithful weep, a lantern that never goes out, a book of prayers written by gods who no longer exist.\n\n'You are a very young god,' she says. 'Young gods die. Let me help. I ask so little in return: a tenth of your faithful's prayers, sent my way. They will never even notice.'",
		choices = {
			{ "Accept her patronage", "Gods need friends too.", -6, "end", { flag = "cs_mei_patron", fx = { story = 0.02, stones = 4 }, recap = "Lady Mei of the Demon Market became your cult's patron." } },
			{ "Refuse her, politely", "Your faithful's prayers are not for sale.", 6, "end", { flag = "cs_mei_refused", recap = "You refused Lady Mei's patronage." } },
			{ "Refuse her, rudely", "Let her know what you think of fox merchants.", 0, "collect", { flag = "cs_mei_enemy" } } } },
	{ "hunt", "Hunting a Sparrow", "Finding Sparrow is easy. Everyone in Stonegate knows her: a skinny girl of twelve or so, fast hands, faster mouth, sleeping in the bell tower with a family of pigeons. Catching her is harder. Deciding what to do when you have her is the hardest part.\n\nShe stops fighting when she realises you're stronger. 'It's the fox, isn't it,' she says. 'I knew she'd send someone. I only took back what she stole from my mother.'",
		loc = "stonegate_town",
		choices = {
			{ "Take her to Lady Mei", "A deal is a deal.", -10, "delivered", { flag = "cs_sparrow_sold", tag = "ruthless" } },
			{ "Let her go, and lie to Lady Mei", "Foxes aren't the only ones who can lie.", 4, "cheat", { flag = "cs_sparrow_friend", tag = "guile" } },
			{ "Ask what the fox stole from her mother", "There is always a story.", 4, "cs_sparrow", { flag = "cs_sparrow_friend" } } } },
	{ "delivered", "The Receipt Torn Up", "Lady Mei tears up your receipt with a little flourish, and puts Sparrow in a birdcage behind her stall. A big one, gilded, with a perch. The girl sits in it with her knees under her chin and doesn't look at you.\n\n'Lovely doing business with you,' says Lady Mei. 'Do come again.'",
		choices = { { "Leave", "Don't look back.", -4, "end", { recap = "You sold Sparrow to Lady Mei to buy back a year of your life." } } } },
	{ "collect", "The Fox Collects", "She collects. It doesn't hurt. You feel it only as a kind of tiredness, as if someone had walked behind you and quietly taken something out of your pack. When you look in a mirror, there is a grey hair you are sure wasn't there before.\n\n'You are no fun,' says Lady Mei. But she looks at you differently after that, the way merchants look at a customer who can't be cheated.",
		choices = {
			{ "Walk away a year poorer", "And a lot freer.", 4, "end", { fx = { insight = 5 }, flag = "cs_mei_respect", recap = "Lady Mei took a year of your life, and respects you for it." } },
			{ "Kill the fox", "Nobody steals a year from you.", -6, "dead", { fight = { name = "Lady Mei of the Demon Market", realm = 3 } } } } },
	{ "cheat", "The Crack in the Contract", "Every contract has a crack, and you find hers in the third line: the year you sold is 'one of the years of your life,' and it doesn't say which one. You offer her the year you spent dead, between your old world and this one.\n\nLady Mei stares at you for a long time. Then she laughs, a real laugh, the first real thing you've heard from her. 'Oh, I like you,' she says. 'That's very dangerous for you.'",
		choices = {
			{ "Bow, and leave before she changes her mind", "Quit while you're ahead.", 2, "end", { flag = "cs_mei_respect", fx = { insight = 6 }, recap = "You cheated Lady Mei's contract, and she liked you for it." } },
			{ "Offer to work for her", "Someone who can cheat a fox is worth hiring.", -2, "end", { flag = "cs_mei_agent", fx = { stones = 5 }, recap = "You became one of Lady Mei's agents in the Demon Market." } } } },
	{ "dead", "The Market Goes Dark", "When Lady Mei dies, every lantern in the Demon Market goes out at once.\n\nIn the dark, a thousand voices start whispering. Debts are cancelled. Contracts burn. People who sold their names to her centuries ago suddenly remember who they were, and some of them weep, and some of them start looking for you, because a market without its fox is a market where anything can happen.",
		dies = { "Lady Mei", "mei" },
		choices = { { "Get out before the lights come back", "Run.", -2, "end", { flag = "cs_mei_killed", recap = "You killed Lady Mei, and the Demon Market went dark." } } } },
} }

-- ══════════════════════════════════════════════ SPARROW, the bell-tower thief of Stonegate
arc { id = "cs_sparrow", title = "Sparrow of the Bell Tower", loc = "stonegate_town", nodes = {
	{ "start", "Sparrow of the Bell Tower", "", desc = "A child thief with fast hands, and a stolen story.",
		route = function(G)
			if dead(G, "sparrow") then return nil end
			if f(G, "cs_sparrow_sold") then return "cs_sparrow_cage" end
			return "cs_sparrow_pocket"
		end },
	{ "pocket", "Light Fingers", "Your purse is gone. You didn't feel a thing. You look round in time to see a skinny girl in a too-big coat vanish into the market crowd, and when you catch her (you are a cultivator, after all), she bites you.\n\n'Fine,' she says, when she's done biting. 'You caught me. Congratulations. I'm Sparrow. Do you want your money back, or do you want to know something worth more than your money?'",
		choices = {
			{ "Hear what she knows", "Children see everything.", 3, "secret", { flag = "cs_sparrow_friend" } },
			{ "Take your money and let her go", "No harm done. Mostly.", 2, "end", { recap = "A child thief called Sparrow robbed you in Stonegate." } },
			{ "Hand her to the town guard", "Theft is theft.", -4, "end", { flag = "cs_sparrow_jailed", recap = "You handed Sparrow to the Stonegate guard." } } } },
	{ "secret", "What the Fox Took", "Sparrow takes you up into the bell tower, where she lives with a family of pigeons and a box of stolen treasures, and shows you the one thing she won't sell: a little jade comb.\n\n'It was my mother's,' she says. 'She sold her name to the fox lady in the Demon Market to feed me. Then she didn't know who she was anymore, and she walked into the river.' Sparrow puts the comb away carefully. 'I stole back her name. It's in a bottle. I don't know how to give it to her. She's dead.'\n\nShe looks at you. 'You're a cultivator. Do you know what to do with a dead woman's name?'",
		choices = {
			{ "Take her to Mother Gu in Mudwater", "The herbalist knows old things.", 4, "cs_gu", { flag = "cs_sparrow_name" } },
			{ "Teach her to be careful. The fox will come", "She needs to survive, first.", 3, "end", { flag = "cs_sparrow_friend", fx = { insight = 3 }, recap = "Sparrow showed you the name she stole back from the Demon Market." } },
			{ "Take the bottle and sell it yourself", "A name is worth a lot to the right buyer.", -10, "end", { flag = "cs_sparrow_robbed", fx = { stones = 6 }, recap = "You stole the bottled name from a child." } } } },
	{ "cage", "The Girl in the Gilded Cage", "She's still there, in the birdcage behind Lady Mei's stall. Thinner. Quieter. She has stopped biting people.\n\nWhen she sees you she turns her back. When you don't leave, she says, without turning round, 'Are you here to buy me again?'",
		loc = "demon_market",
		choices = {
			{ "Break the cage open and run with her", "Lady Mei will not forgive this.", 8, "escape", { flag = "cs_mei_enemy", fight = { name = "Lady Mei's guards", realm = 1 } } },
			{ "Buy her back", "Whatever the fox wants.", 4, "escape", { fx = { stones = -6 }, flag = "cs_sparrow_bought" } },
			{ "Walk away again", "You already decided once.", -6, "end", { recap = "You found Sparrow in Lady Mei's cage and left her there." } } } },
	{ "escape", "Out of the Cage", "Sparrow doesn't thank you. She doesn't say anything for two days. On the third day, out of nowhere, she says, 'You came back,' and then she cries for an hour, and after that she's mostly herself again: rude, quick, and a terrible cook.",
		choices = {
			{ "Find her somewhere safe to live", "Stonegate has an orphanage, and Mother Gu has a spare room.", 6, "end", { flag = "cs_sparrow_safe", recap = "You freed Sparrow and found her somewhere safe." } },
			{ "Let her travel with you", "She'll steal for you. She'll also watch your back.", 4, "end", { flag = "cs_sparrow_companion", fx = { stones = 2 }, recap = "Sparrow, the thief from Stonegate, travels with you now." } } } },
} }

-- ══════════════════════════════════════════════ TIE SHOU, the counting man of Ironveil
arc { id = "cs_tie", title = "The Counting Man", loc = "ironveil_town", nodes = {
	{ "start", "The Counting Man", "", desc = "Ironveil's foreman counts the miners home every night. One night the number is wrong.",
		route = function(G) if dead(G, "tie") then return nil end return "cs_tie_count" end },
	{ "count", "Forty-Two", "'Forty-three,' says Tie Shou, at the bottom of the steps, with his ledger. 'Forty-three went down. Forty-two came up.' He says it to nobody, and then he says it again, and the miners walking past don't stop.\n\nHe sees you watching. 'It's a boy called Little Pan,' he says. 'Fourteen. He's down in the new shaft that the owner opened last month. It isn't safe. I said it wasn't safe. I wrote it down.' He holds up the ledger like evidence. 'Nobody reads what I write.'",
		choices = {
			{ "Go down the new shaft for Little Pan", "Fourteen is too young for this.", 8, "shaft", { tag = "mercy" } },
			{ "Ask who owns the mine", "Somebody decided this shaft was safe enough.", 2, "owner", {} },
			{ "Tell him boys die in mines", "It's true. That doesn't make it kind.", -4, "end", { recap = "You left Tie Shou counting at the bottom of Ironveil's steps." } } } },
	{ "shaft", "The New Shaft", "The new shaft goes down at a bad angle into rock that sweats. Halfway down, the props are already cracking. At the bottom, Little Pan is pinned under a fallen beam, alive and very quiet, the way children get when they are too frightened to cry.\n\nAbove you, the mountain groans.",
		loc = "ironveil_shaft",
		choices = {
			{ "Lift the beam and carry him out", "Your body is stronger than a mountain's patience. Hopefully.", 8, "union", { flag = "cs_tie_pan_saved", fx = { body = 1 }, recap = "You carried Little Pan out of the collapsing shaft in Ironveil." } },
			{ "Hold the roof up with your Qi while he crawls out", "It will cost you.", 6, "union", { flag = "cs_tie_pan_saved", fx = { qi = -0.2, insight = 5 } } } } },
	{ "owner", "The Man Who Owns a Mountain", "The mine belongs to Master Fu, who lives in a white house at the top of Ironveil where the smoke doesn't reach. He receives you in a garden full of rare birds. He is polite. He is very, very rich.\n\n'Shafts collapse,' he says. 'Men know the risks. I pay them for the risk. If I closed every shaft a foreman didn't like, there would be no Ironveil.' He feeds a bird a seed from his palm. 'Was there anything else?'",
		choices = {
			{ "Threaten him until he closes the shaft", "Make him afraid of something.", -2, "union", { flag = "cs_tie_fu_afraid" } },
			{ "Kill Master Fu among his birds", "One death for all the deaths he bought.", -12, "union", { fight = { name = "Master Fu and his hired guards", realm = 1 }, flag = "cs_tie_fu_dead" } },
			{ "Take his money to look the other way", "He offers. Of course he offers.", -10, "end", { fx = { stones = 7 }, flag = "cs_tie_bought", recap = "Master Fu paid you to forget Ironveil's dead." } } } },
	{ "union", "The Miners' Oath", "That night, Tie Shou calls the miners together in the slag yard, hundreds of them with their lamps lit, and reads out his ledger. Every name. Every shaft. Every day the owner was warned. It takes three hours. Nobody leaves.\n\nWhen he's done, he closes the book and looks at you. 'They'll listen to you,' he says. 'You're a cultivator. Tell them what to do.'",
		choices = {
			{ "Tell them to stop work until the mine is safe", "A mountain can wait.", 6, "end", { flag = "cs_tie_strike", tag = "order", recap = "You helped Ironveil's miners strike until the mine was made safe." } },
			{ "Tell them to take the mine for themselves", "The mountain is theirs. They dug it.", 2, "end", { flag = "cs_tie_seized", tag = "dominion", recap = "Ironveil's miners seized their own mine." } },
			{ "Tell them it's Tie Shou's decision, not yours", "He's earned it.", 4, "end", { flag = "cs_tie_leader", fx = { insight = 4 }, recap = "You stood behind Tie Shou while he led Ironveil's miners." } } } },
} }

-- ══════════════════════════════════════════════ HUNTER KANG
arc { id = "cs_kang", title = "The Hunter's Bargain", loc = "deep_wild_forest", nodes = {
	{ "start", "The Hunter's Bargain", "", desc = "An old hunter who has killed one of everything, and wants one more.",
		route = function(G)
			if dead(G, "kang") then return nil end
			if G.path == "beast" and not require(game:GetService("ReplicatedStorage"):WaitForChild("XianKin")).of(G) then return "cs_kang_prey" elseif G.path == "hybrid" then return "cs_kang_jailer" end
			return "cs_kang_mentor"
		end },
	{ "prey", "Iron Teeth in the Grass", "The trap closes on your leg with a sound like a bell, and the old hunter steps out of the trees as if he'd been waiting all morning. He probably has.\n\n'Moon-marked,' says Hunter Kang, crouching to look at your fur. 'I've killed one of everything in this forest. Never one of you.' He doesn't raise his spear. Not yet. 'They say your kind can talk. If you can, now's the time.'",
		loc = "grey_moon_forest",
		choices = {
			{ "Speak to him", "Let him hear a wolf talk.", 4, "talk", { tag = "truth" } },
			{ "Tear free and go for his throat", "Iron or no iron.", -6, "dead", { fight = { name = "Hunter Kang", realm = 1 }, tag = "wild" } },
			{ "Lie still and wait for him to come close", "Prey can be patient too.", 0, "talk", { tag = "control" } } } },
	{ "talk", "The Hunter Listens", "He listens for a long time. Then he takes the trap off your leg, slowly, the way you'd take a splinter out of a child's hand.\n\n'Forty years I've hunted,' he says. 'My sister keeps telling me to stop. She's an herbalist in Mudwater, Mother Gu, and she says I'll die out here with a spear in my hand and no one to bury me.' He stands up, knees cracking. 'Maybe I'll stop. Go on. Before I change my mind.'",
		choices = {
			{ "Go, and leave him in peace", "One hunter fewer in the forest.", 6, "end", { flag = "cs_kang_friend", recap = "Hunter Kang let you go, and swore off hunting your kind." } },
			{ "Stay, and hunt with him once", "Wolves and hunters both know the forest.", 4, "end", { flag = "cs_kang_friend", fx = { qi = 0.2 }, recap = "You hunted once beside Hunter Kang." } } } },
	{ "jailer", "The Old Man Who Holds the Keys", "Of all the halfblood hunters, Hunter Kang is the oldest and the only one who looks at you as if you were alive. He brings the water himself. He doesn't laugh with the others.\n\nOne night he sits outside your cage with two bowls of soup and says, 'They pay me well for this. Too well. My sister won't take the money.' He pushes one of the bowls through the bars. 'Tell me what you are. I keep catching you and I don't even know.'",
		loc = "border_fort_outpost",
		choices = {
			{ "Tell him. All of it", "Somebody here should know.", 6, "talk", { tag = "truth" } },
			{ "Steal his keys while he eats", "He's old, and he's looking at his soup.", -2, "end", { flag = "cs_kang_robbed", recap = "You stole Hunter Kang's keys and escaped." } },
			{ "Kill him when he comes close", "He holds the keys. He's the enemy.", -8, "dead", { fight = { name = "Hunter Kang", realm = 1 } } } } },
	{ "mentor", "One of Everything", "There is an old hunter on the forest road skinning something you can't identify. He doesn't look up when you pass, but he says, 'You walk like a city person. Everything in this forest can hear you coming. Half of it is laughing. The other half is hungry.'\n\nHunter Kang has killed, he tells you, one of everything in this forest. He is very proud of it and also, you think, very tired of it. 'Sit,' he says. 'I'll teach you to walk. Then maybe you won't be one of the things I find later.'",
		choices = {
			{ "Learn to track and walk unseen", "The forest's first lesson.", 3, "end", { flag = "cs_kang_friend", fx = { insight = 4, body = 1 }, recap = "Hunter Kang taught you to move through the forest unseen." } },
			{ "Ask him why he keeps hunting", "He doesn't look like he enjoys it.", 3, "talk", {} } } },
	{ "dead", "The Last Hunt", "Hunter Kang dies in the long grass, and he doesn't seem surprised. His last words are 'Tell my sister,' and he doesn't finish them.\n\nYou don't know who his sister is. You will find out.",
		dies = { "Kang", "kang" },
		choices = { { "Leave him for the forest", "It is what hunters get.", -4, "end", { flag = "cs_kang_killed", recap = "You killed Hunter Kang." } } } },
} }

-- ══════════════════════════════════════════════ MOTHER GU, herbalist of Mudwater
arc { id = "cs_gu", title = "Mother Gu's Garden", loc = "mudwater_village", nodes = {
	{ "start", "Mother Gu's Garden", "", desc = "An old herbalist who heals anyone. Almost anyone.",
		route = function(G)
			if dead(G, "gu") then return nil end
			if dead(G, "kang") then return "cs_gu_grief" end
			return "cs_gu_garden"
		end },
	{ "garden", "The Herbalist of Mudwater", "Mother Gu's garden is the only beautiful thing in Mudwater. Everything else is brown, but her garden is every colour at once: herbs, flowers, little trees in pots, bees that don't sting. She is in the middle of it, very old and very small, pulling weeds with her bare hands.\n\n'You're hurt,' she says, without looking up. 'Not on the outside. Sit down. I'll make you something.' She does. It tastes terrible. You feel better than you have in months.",
		choices = {
			{ "Ask to learn from her", "Healing is a kind of cultivation too.", 4, "learn", {} },
			{ "Ask about the name in Sparrow's bottle", "If you have it with you.", 4, "name", { req = { flag = "cs_sparrow_name" } } },
			{ "Thank her and go", "She has other patients.", 2, "end", { fx = { hp = 1 }, recap = "Mother Gu healed you in Mudwater." } } } },
	{ "learn", "Weeds and Roots", "She makes you weed. For three days you do nothing but pull weeds, until you can tell which ones are weeds and which ones only look like weeds and which ones are medicine wearing a weed's clothes.\n\n'Everyone wants to learn the pills,' she says. 'Nobody wants to learn the dirt. The dirt is where the pills come from.'",
		choices = { { "Keep pulling weeds", "It's oddly peaceful.", 4, "end", { flag = "cs_gu_student", fx = { herbs = 3, insight = 3 }, recap = "Mother Gu taught you the dirt that medicine grows in." } } } },
	{ "name", "Giving a Name Back", "Mother Gu holds the little bottle up to the light for a long time. 'Yes,' she says. 'I can't give it back to the mother. But a name wants to be somewhere. I can plant it.'\n\nShe plants it under a plum tree in the corner of her garden, and Sparrow kneels beside the hole and says her mother's name out loud for the first time in two years. In the spring, the plum tree flowers out of season. Sparrow comes to sit under it, sometimes, when she thinks nobody's watching.",
		choices = { { "Leave them in the garden", "Some things are better without you.", 8, "end", { flag = "cs_sparrow_mourned", fx = { insight = 6 }, major = true, recap = "Mother Gu planted Sparrow's mother's name under a plum tree." } } } },
	{ "grief", "The Sister", "Mother Gu knows who you are before you say a word. Somebody must have told her what happened to her brother, Hunter Kang, in the long grass. She doesn't run. She doesn't shout. She keeps pulling weeds.\n\n'I always said he'd die out there,' she says. 'I didn't think it would be someone like you.' She stands up slowly, her knees cracking just like his did. 'You're hurt. Not on the outside. I can see it.' She looks at you for a long time. 'I won't heal you. I'm sorry. I'm not that good a person.'",
		choices = {
			{ "Tell her how he died", "She deserves to know.", 4, "end", { flag = "cs_gu_told", fx = { insight = 4 }, recap = "You told Mother Gu how her brother Kang died." } },
			{ "Leave without a word", "There is nothing to say.", 0, "end", { flag = "cs_gu_shut", recap = "Mother Gu refused to heal the one who killed her brother." } },
			{ "Kill her so she can't tell anyone else", "Loose ends.", -15, "dead", { fight = { name = "Mother Gu", realm = -2 }, tag = "ruthless" } } } },
	{ "dead", "The Garden Dies", "Within a week of Mother Gu's death, her garden is brown like the rest of Mudwater. The bees leave. The little trees in pots die one by one, because no one in the village knows how to keep them alive.\n\nPeople in Mudwater get sick that winter and stay sick.",
		dies = { "Mother Gu", "gu" },
		choices = { { "Walk away from Mudwater", "Don't look at the garden.", -6, "end", { flag = "cs_gu_killed", recap = "You killed Mother Gu, and Mudwater's garden died with her." } } } },
} }

-- ══════════════════════════════════════════════ WEN SHENG, scholar-thief of the Shadow Library
arc { id = "cs_wen", title = "The Scholar Who Steals Books", loc = "shadow_library_archive", nodes = {
	{ "start", "The Scholar Who Steals Books", "", desc = "A scholar who steals books, and has stolen one that could crown a queen.",
		route = function(G) if dead(G, "wen") then return nil end return "cs_wen_meet" end },
	{ "meet", "A Book Under His Coat", "Wen Sheng is the worst thief you have ever met. He is trying to walk out of the Shadow Library with a book the size of a gravestone under his coat, and he is sweating, and he keeps apologising to the shelves.\n\nWhen he sees you watching him, he goes white. 'Please,' he says. 'Please don't call the keepers. This book is a ledger from the Red Court. It's the Regent's poison ledger. It proves he killed the old king.' He swallows. 'And I would very much like not to die for it.'",
		choices = {
			{ "Help him get it out", "A ledger like that could change a dynasty.", 6, "escape", { tag = "guile" } },
			{ "Call the keepers", "Rules are rules.", -2, "end", { flag = "cs_wen_caught", recap = "You turned the scholar Wen Sheng in to the Shadow Library's keepers." } },
			{ "Take the ledger from him", "He'll only drop it.", -6, "end", { flag = "cs_wen_proof", recap = "You took the Regent's poison ledger from the scholar Wen Sheng." } } } },
	{ "escape", "Down the Library Stairs", "Getting a book that size out of the Shadow Library involves two staircases, a laundry chute, a very surprised cat and a keeper who is still, as far as you know, locked in a cupboard.\n\nOutside, in the rain, Wen Sheng hugs the ledger and laughs like a madman. 'The princess,' he says. 'The princess needs to see this. If she's alive. Do you know if she's alive?'",
		choices = {
			{ "Carry the ledger to whoever can use it", "You'll know when you find them.", 6, "end", { flag = "cs_wen_proof", fx = { insight = 4 }, recap = "You and Wen Sheng stole the Regent's poison ledger from the Shadow Library." } },
			{ "Sell the ledger to the Regent", "He would pay anything to burn it.", -12, "end", { flag = "cs_wen_sold", fx = { stones = 9 }, recap = "You sold the Regent's poison ledger back to the Regent." } },
			{ "Kill the scholar and keep the ledger", "No one else needs to know you have it.", -12, "dead", { fight = { name = "Wen Sheng", realm = -2 }, flag = "cs_wen_proof" } } } },
	{ "dead", "Ink on the Cobbles", "Wen Sheng dies in the rain, still apologising. The ledger is heavy in your arms and heavier on your mind.",
		dies = { "Wen Sheng", "wen" },
		choices = { { "Walk on with it", "It is yours now, and so is this.", -4, "end", { recap = "You killed the scholar Wen Sheng for the Regent's ledger." } } } },
} }

return M
