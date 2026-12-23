-- XianDeep (v28 part 30): no story ends early any more. When a short arc reaches its way back to the road, it goes on as a saga
-- of five acts (open, three roads of five chapters each, then what came of it). Each saga casts its own enemy, ally, treasure and
-- faction from the arc it grew out of, so the same names come back act after act and what you did to them is remembered.
-- Genre shapes (research notes in Obsidian "Peak Martial/19 Story craft research"): the auction and the secret realm (Martial Peak),
-- a second life's foresight (Tales of Demons and Gods), the sealed god and the price of knowing (Lord of the Mysteries),
-- a world and a Heaven that keep score and hate you for defying them (Lightning Is the Only Way, Paragon of Sin).
-- Text and choices are built when they are first read, so twenty thousand chapters cost little until you walk them.
local RS = game:GetService("ReplicatedStorage")
local M = { ARCS = {}, LIST = {} }
local NL = "\n"
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end
local function F(G) G.flags = G.flags or {}; return G.flags end
local function pick(t, h) return t[h % #t + 1] end
local function soul() local ok, S = pcall(function() return require(RS.XianSoul) end); return ok and S or nil end
local function plain(d, k) local v = d[k]; if k == "arc" and v ~= nil then v = tostring(v):gsub(", Elsewhere$", "") end; return v end          -- part 65: "Zhou the Third", not "Zhou the Third, Elsewhere"
local function fill(t, d) return (t:gsub("{(%a+)}", function(k) local v = plain(d, k); return v ~= nil and tostring(v) or "{" .. k .. "}" end):gsub("(%l%l)s's%f[%A]", function(p) return (p == "nt" or p == "rn") and p .. "s'" or nil end)) end          -- "the Golden Scale Merchants' men"
local function fillS(t, d)          -- part 51: the same, with a capital where a sentence starts
	local function cap(pre, k) local v = plain(d, k); if v == nil then return nil end; v = tostring(v); return pre .. v:sub(1, 1):upper() .. v:sub(2) end
	t = t:gsub("^(){(%a+)}", function(_, k) return cap("", k) end):gsub("(\n){(%a+)}", cap):gsub("([%.%?!] ){(%a+)}", cap)
	return fill(t, d)
end
local function nice(s)
	if tostring(s):find("^sealed_throne_[gi]") then return "the last village before the Throne" end          -- part 61: nobody keeps an inn at the gate itself
	-- part 51: "the caravan road", not "caravan road"
	if s == nil or s == "" then return "the road" end
	local ok, n = pcall(function() return require(RS.XianScene).placeName(s) end)
	return ok and type(n) == "string" and n or "the " .. tostring(s):gsub("_", " ")
end

-- ═════════════════════════════════════════ WHO A SAGA IS ABOUT (cast once per arc, from its title)
local SUR = { "Li", "Wang", "Zhao", "Chen", "Lin", "Xu", "Su", "Han", "Gu", "Mo", "Yan", "Qin", "Shen", "Lu", "Feng", "Ye", "Tang", "Jiang", "Wei", "Huang", "Pei", "Ning", "Cao", "Ou" }
local GIV = { "Tian", "Ming", "Rou", "Jian", "Xue", "Hao", "Lan", "Yun", "Ci", "Ling", "Shan", "Wu", "Yi", "Qiu", "Zhen", "Heng", "Kai", "Yao", "Sheng", "Ruo", "Bing", "Zhi", "Xian", "Ao" }
local FOET = { "Young Master", "Elder", "Steward", "Envoy", "Hall Master", "Old Ancestor", "Third Prince", "Lady", "Patriarch", "Deacon", "Inspector", "Sword Lord" }
local ALLY = { "a disciple named {n} who failed every exam but this one", "a hired blade called {n} who laughs at the wrong moments", "an apothecary's daughter called {n} who keeps a knife in her sleeve",
	"a disgraced guard named {n} who still salutes out of habit", "a beggar boy who calls himself {n} and lies about everything except loyalty", "a one-armed swordswoman named {n}",
	"a runaway scholar named {n} with ink on every finger", "a quiet mountain girl named {n} who can track a bird by its shadow", "an old servant named {n} who used to be someone important" }
local WHO = { "an old man selling roasted chestnuts", "a blind woman with a zither", "a beggar who never begs", "a monk with a cracked bowl", "a child who knows too many names", "an old sweeper at the gate", "a singer who never finishes the song", "a fisherman with no river" }
local MINION = { "{foeS}'s guards", "hired swords from {faction}", "enforcers from {faction}", "masked men in grey", "{foeS}'s sworn brothers", "a pack of cultivators who work for coin",
	"three brothers who share one sword style", "deserters with good armour and no pay", "{foeS}'s old students", "a line of silent archers", "river fighters with hooked poles", "{faction}'s debt collectors", "swordsmen from the losing side of an old war", "bounty hunters who have never met {foeS}" }
local ADJ = { "Nine-Dragon", "Withered", "Azure", "Blood-Moon", "Silent", "Thousand-Year", "Starfall", "Hollow", "Burning", "Frost-Lotus", "Black Tortoise", "Heaven-Swallowing", "Ninth-Bell", "Ash-Crane" }
local NOUN = { "Pearl", "Sword Embryo", "Scripture", "Core", "Seal", "Lamp", "Bell", "Root", "Mirror", "Pill", "Bone", "Map" }
local FAC = { "the Crimson Cloud Sect", "the Myriad Treasure Pavilion", "the Iron Lotus Guild", "the Ninth Bell Temple", "the Jade Abyss Clan", "the House of Hanging Lanterns", "the Black River Gang",
	"the Grey Moon Lodge", "the Heavenly Ledger Bureau", "the Seven Star Alliance", "the Bone Orchard Sect", "the Golden Scale Merchants" }
local function cast(title, loc)
	local h = hash(title)
	local function nm(k) return SUR[(h // k) % #SUR + 1] .. " " .. GIV[(h // (k + 7)) % #GIV + 1] end
	local foeS = nm(3)
	local E = { arc = title, place = nice(loc) == "the road" and "the last village" or nice(loc), foeS = foeS, foe = FOET[(h // 11) % #FOET + 1] .. " " .. foeS, faction = FAC[(h // 13) % #FAC + 1],
		item = "the " .. ADJ[(h // 17) % #ADJ + 1] .. " " .. NOUN[(h // 19) % #NOUN + 1], who = WHO[(h // 23) % #WHO + 1] }
	local an = nm(29); if an == foeS then an = nm(31) end
	E.allyN = an; E.ally = fill(ALLY[(h // 37) % #ALLY + 1], { n = an })
	E.minion = fill(MINION[(h // 41) % #MINION + 1], E)
	return E
end

-- ═════════════════════════════════════════ THE LOOK OF A PLACE (one line per chapter, by region)
local SENSE = {
	peak = { "Up here the wind tastes of iron and snow, and every breath costs something.", "Clouds move below you like a slow grey sea.", "Prayer flags crack in the wind, faded past any colour.", "The stone stairs are worn into bowls by a thousand years of feet.", "A crane lands on a pine branch and watches you with one red eye.",
		"Your breath freezes on your collar and stays there.", "Bells, from a temple you cannot see, on a peak you had not noticed.", "The sun is warm on one side of your face. The other side has gone numb.", "Far down, a village the size of a coin puts up one thread of smoke.", "Stones fall somewhere, for a long time." },
	water = { "The river talks to itself all night, and none of it is kind.", "Mist lies on the water so thick the boats seem to float on nothing.", "Wet rope, fish scales, lantern oil: the docks smell like money and drowning.", "Somewhere a ferryman is singing, badly, to keep the ghosts away.", "The water is clear enough to see the bones on the bottom.",
		"Herons stand in the shallows like people waiting for bad news.", "Nets hang drying on every wall, and everything drips.", "The current is faster than it looks. Everyone here tells you so.", "A lantern goes by on the water with nobody holding it.", "Rain on the river: a thousand small mouths opening and closing." },
	deep = { "The dark down here has weight. It sits on your shoulders like a hand.", "Water drips somewhere, slow as a clock.", "Old chisel marks cover the walls. Someone dug this place by hand, for years.", "Your torch makes the shadows dance, and some of them dance wrong.", "The air is warm and wet and smells of stone that has never seen the sun.",
		"Something pale and blind moves out of the way of your light.", "You can hear your own blood. After a while you can hear other things.", "The ceiling comes down until you have to walk bent, like someone asking a favour.", "A draught touches your neck. It comes from below.", "Someone has left a row of small shoes along the wall. You don't ask." },
	war = { "Smoke from a hundred cooking fires hangs over the camp like a lid.", "Every face here is tired in the same way.", "A war drum beats somewhere, too slowly, like a heart about to stop.", "Broken spears are stacked by the gate for firewood.", "Crows sit on the palisade and wait. They are always right in the end.",
		"Men sharpen things that are already sharp.", "The mud has boots in it, and not all of them are empty.", "Somebody is writing letters for the ones who can't. The line is long.", "At night the enemy's fires look exactly like yours.", "A cook sings while he works, and nobody tells him to stop." },
	ruin = { "Vines have pulled down half the walls. The other half are only waiting.", "Carved faces look out from the stone, their eyes worn smooth.", "Dust lies over everything like snow that never melts.", "The silence here is old. It does not like being broken.", "A formation line still glows faintly in the floor, after a thousand years.",
		"A stair goes up four steps and ends in the sky.", "Somebody swept here, not long ago. There is no sign of who.", "Your footsteps come back to you from the wrong direction.", "A tree has grown up through the altar and is doing better than the god did.", "Broken jars, broken roof, one unbroken cup." },
	wild = { "The forest is loud with insects and louder with things that eat insects.", "Sunlight comes down through the leaves in long green blades.", "Spirit herbs grow in the shade here. So do the snakes that guard them.", "The grass is taller than you, and it moves when there is no wind.", "A waterfall roars somewhere close, and the air is full of cold spray.",
		"Something has rubbed the bark off the trees, higher than you can reach.", "The birds stop. Then, one by one, they decide you are nobody.", "It smells of rain, mushrooms and old leaves.", "Moonlight gets through in coins, and you walk across them.", "A deer path runs beside you for a while, then thinks better of it." },
	town = { "Lanterns, hawkers, frying oil, a hundred arguments at once: the town never sleeps.", "Washing hangs between the upper windows like flags of a poor country.", "A bell sells something nobody wants. A child sells something nobody should.", "The gutters run with rain and rumour.", "Every inn here has a back door, and every back door has a man watching it.",
		"Steam rolls out of a dumpling shop and follows you down the street.", "Two old men have been playing the same board since morning. Both are losing.", "The night watch goes by, knocking wood on wood. All is well, he says. He doesn't sound sure.", "Roof tiles, wet and black, step down towards the river.", "Somebody is practising the flute behind a wall, and has been getting the same note wrong for an hour." },
	road = { "The road unrolls ahead, grey and patient.", "Milestones lean at angles, half their names worn away.", "A merchant caravan passes, bells ringing, guards counting you with their eyes.", "Dust, sky, and the long ache of walking.", "A shrine by the road has fresh incense. Someone passed here not long ago.",
		"A cart has lost its wheel, and its owner has lost his temper.", "The fields on both sides are bare and combed, waiting.", "A crow walks ahead of you for a whole li, as if it were showing the way.", "Rain comes, thinks about it, and goes somewhere else.", "An inn sign creaks. The inn behind it burned down years ago." },
}

-- ═════════════════════════════════════════ HOW YOU GO ABOUT IT (three ways down every road)
-- go = the way forward, alt = the same way with a harder or softer heart. One entry per stage (1 to 5).
local STYLE = {
	bold = { k = 0, fx = { mastery = 1 }, tag = "courage",
		how = { { "You walk straight in. If anyone wants to stop you, they will have to do it to your face.", "You don't hide. Hiding is for people with something to lose, and you have decided you don't.", "You give your real name at the first door. It opens faster than you expected." },
			{ "You meet it head on, the way water meets a rock: again and again until one of you breaks.", "You plant your feet. Whatever this is, it is going to go through you or not at all.", "You hit it until something gives. For a while you aren't sure it won't be you." },
			{ "It is not what you thought. You stand there and make yourself look at it anyway.", "The truth hits like a fist. You let it, and stay standing.", "You say it out loud, in front of everyone, because nobody else is going to." },
			{ "Everything is on fire, and you walk into the middle of it because someone has to.", "There is no clever way out of this. There is only through.", "People are running. You go the other way, against all of them." },
			{ "You finish it the way you started it: in the open, with everyone watching.", "When it is over, your hands are steady. You are a little surprised by that.", "You stay where everyone can see you until it is done. Then you sit down." } },
		go = { { "Walk straight in", "No tricks. Let them see you coming." }, { "Break through", "The obstacle is only as strong as you let it be." }, { "Face what you've learned", "Ugly truths don't get prettier for waiting." }, { "Stand your ground", "Someone has to be the wall." }, { "End it openly", "Win where everyone can see it." } },
		alt = { { "Kick the door in", "Loud, rude, effective." }, { "Make an example of someone", "Fear travels faster than you do." }, { "Demand answers with a blade", "Politeness has had its chance." }, { "Charge, alone", "You don't wait for anyone." }, { "Leave nothing standing", "Finish it so it stays finished." } } },
	sly = { k = -2, fx = { insight = 1 }, tag = "guile",
		how = { { "You go in sideways: a borrowed coat, a false name, a smile you don't mean.", "You listen first. People tell you everything if you let them think you're stupid.", "By the time anyone wonders who let you in, you have been there for two days." },
			{ "You find the crack in it and slide a knife in, gently.", "You don't fight the obstacle. You make it somebody else's problem.", "You watch it for a day and a night. It has a habit. Everything has a habit." },
			{ "You knew something was wrong. You just didn't know it was this wrong.", "Your lie and their lie meet in the middle and recognise each other.", "You keep your face still. Later you will let yourself think about it." },
			{ "You keep three plans in your head and two of them are already burning.", "The trap is closing. The only question is whose trap it is.", "Everyone looks at the fire. That was what the fire was for." },
			{ "When it ends, it ends quietly, the way the best knives do.", "Nobody will ever know exactly what you did here. That is the point.", "You are already gone when they start counting what is missing." } },
		go = { { "Go in disguised", "A different name, a different walk." }, { "Find the weak point", "Everything has one. Everyone too." }, { "Use what you've learned", "A secret is a key. Find the lock." }, { "Spring your own trap first", "Be the one holding the rope." }, { "End it in the dark", "No witnesses, no songs." } },
		alt = { { "Bribe your way in", "Every door has a price." }, { "Set them against each other", "Let your enemies do the work." }, { "Sell the secret to the highest bidder", "Information is the only coin that grows." }, { "Sacrifice a pawn", "Someone has to be caught. Make sure it isn't you." }, { "Frame someone else for it", "The story they tell afterwards will be your story." } } },
	kind = { k = 3, fx = { harmony = 1 }, tag = "mercy",
		how = { { "You talk to the people nobody bothers to talk to: the cook, the gatekeeper, the widow at the well.", "You offer help first and ask questions later. It opens more doors than threats do.", "You carry water for an old man all morning. In the afternoon he tells you what he saw." },
			{ "You get people out of the way before anything else. It costs you time. You pay it.", "Every person you help becomes a pair of eyes that is on your side.", "You go back twice for people who were too frightened to move. The second time is worse." },
			{ "The truth is sad more than it is wicked. You hold on to that.", "You learn why they did it. It doesn't make it right. It makes it human.", "Somebody has to sit with the ones this was done to. You sit with them." },
			{ "You keep everyone together while the world comes apart around you.", "You choose the people over the prize, and hope you won't regret it.", "You hold the door. One by one they go past you, and you count them." },
			{ "You end it with as few graves as you can manage.", "When it is over, the people you saved come out one by one to see the sky.", "Someone puts a bowl of rice in your hands. You hadn't noticed you were shaking." } },
		go = { { "Ask the ones nobody asks", "Servants see everything." }, { "Get the innocent clear first", "The fight can wait. They can't." }, { "Try to understand them", "Every enemy was somebody's child." }, { "Protect the others", "Your back is their shield now." }, { "End it with mercy", "Fewer graves. Always fewer graves." } },
		alt = { { "Pay for everyone's dinner", "Kindness is cheap. Gratitude isn't." }, { "Take a blow meant for someone else", "It hurts. It also matters." }, { "Forgive what you just learned", "Carrying it would only slow you down." }, { "Stay behind so others can run", "Someone has to be last out." }, { "Offer your enemy a way out", "Even now. Especially now." } } },
}
-- part 54: a saga runs for up to twelve acts, and the same five words on every card made each act feel like the last. Two more sets, in turn
STYLE.bold.go2 = { { { "Knock, and give your real name", "Let them wonder what sort of person does that." }, { "Take the front steps two at a time", "If they are going to see you, let them see you in a hurry." } }, { { "Lean on it until it gives", "It has been holding for years. You have only just started." }, { "Go over the top", "They built it high. They did not build it for you." } }, { { "Say it to their face", "Some things should not be said behind a back." }, { "Read it out loud", "Every word, in front of everyone it was hidden from." } }, { { "Plant your feet", "This far. You have picked the spot." }, { "Walk towards the noise", "Everybody else is walking away from it." } }, { { "Finish it at noon", "No shadows to hide in, for either of you." }, { "Ask for a circle, and step into it", "The old way. Everyone understands the old way." } } }
STYLE.bold.alt2 = { { { "Break the lock, then the door, then the frame", "You were never good at waiting." }, { "Set off every alarm they have", "Let them come to you, tired and in their nightshirts." } }, { { "Go through the people guarding it", "They were paid to stand there. They were not paid enough." }, { "Burn it down and walk over the ashes", "It is only an obstacle while it is standing." } }, { { "Shake the rest out of them", "There is always a little more, and they always say there isn't." }, { "Make them say it on their knees", "You want to remember how it looked." } }, { { "Leave your guard down and swing", "You will bleed for it. So will they, more." }, { "Use the crowd as cover", "You will not like yourself tomorrow." } }, { { "Break everything they built", "Down to the foundation stones, so nobody builds on them." }, { "Nail your name to the gate", "Let the next one read it first." } } }
STYLE.sly.go2 = { { { "Arrive with the laundry", "Nobody has ever looked twice at a basket of sheets." }, { "Take a job in the kitchen", "Three days of onions, and you know every name in the house." } }, { { "Wait for the change of guard", "There is a yawn between every two shifts." }, { "Copy the key", "It takes a bar of soap and a steady hand." } }, { { "Let them think you don't know", "It is the only thing you have that they want." }, { "Swap the letter for one of your own", "The seal is easy. The handwriting takes all night." } }, { { "Be somewhere else when it goes off", "And be seen there, laughing, by a dozen people." }, { "Tell each of them a different hour", "Then watch who turns up when." } }, { { "Leave by the way you came, whistling", "By the time they count, you will be a mile off." }, { "Let someone else take the credit", "They will enjoy it, and nobody will ever ask you a thing." } } }
STYLE.sly.alt2 = { { { "Buy the gatekeeper's debts", "Now he works for you. He just hasn't been told." }, { "Bring a forged order", "People will do nearly anything for a big red stamp." } }, { { "Drop one rumour in two places", "Come back in the morning and step over what is left." }, { "Poison the well a little", "Not enough to kill. Enough for a quiet afternoon." } }, { { "Keep it, and send them a hint every month", "A secret pays better when it is not sold all at once." }, { "Trade it for a favour with no name on it", "You will know what to ask for when the day comes." } }, { { "Give them the name of a friend", "They will look there first. It buys you an hour." }, { "Cut the rope while they are still on it", "They would have done it to you. You tell yourself that." } }, { { "Leave a dead man's ring where it will be found", "Let them hunt a ghost for a year or two." }, { "Sell both sides the same map", "Neither of them will ever compare." } } }
STYLE.kind.go2 = { { { "Sit down with the old men by the gate", "It takes a pot of tea, and it is worth every cup." }, { "Mend something while you wait", "People talk to a person whose hands are busy." } }, { { "Open the back way for the servants", "None of this was ever their quarrel." }, { "Carry the ones who can't walk", "It is slow. You did not come here to be fast." } }, { { "Ask what it cost them", "Nobody has ever asked. You can tell by their face." }, { "Let them tell it their own way", "It takes most of the night, and you don't interrupt." } }, { { "Put yourself between them", "Arms out. No weapon in either hand." }, { "Count heads, and count again", "One is missing. You go back for that one." } }, { { "Bury both sides together", "The ground does not mind who they fought for." }, { "Send them home with bread for the road", "It is a long way, and they are only people now." } } }
STYLE.kind.alt2 = { { { "Give the gatekeeper your coat", "It is cold, and his has holes in it." }, { "Sit up all night with a sick child", "The way in can wait until the fever breaks." } }, { { "Hold it up so the others can pass under", "Your arms shake. They keep coming. You keep holding." }, { "Give your place in the line away", "Somebody behind you needs it more." } }, { { "Tell them you would have done the same", "It might even be true." }, { "Burn the proof", "It would only have hurt someone who has been hurt enough." } }, { { "Take the blame for it", "They were looking for somebody to be angry with." }, { "Give yourself up in their place", "They let the others go. That was all you asked." } }, { { "Ask them to stay for supper", "There is enough. There is always enough if you cut it small." }, { "Give back what they lost", "It was never yours. It feels lighter to hand it over." } } }
local STYLES = { "bold", "sly", "kind" }
M.STYLE = STYLE

-- ═════════════════════════════════════════ BUILDING A SAGA
M.TYPES = {}
for _, T in ipairs(require(RS:WaitForChild("XianDeepT"))) do table.insert(M.TYPES, T) end
for _, T in ipairs(require(RS:WaitForChild("XianDeepT2"))) do table.insert(M.TYPES, T) end          -- v28 part 32: second-book acts (ph 6-10)
M.MIN = 60          -- arcs with fewer chapters than this grow a saga
local PH = { {}, {}, {}, {}, {}, {}, {}, {}, {}, {} }
for i, T in ipairs(M.TYPES) do table.insert(PH[T.ph], i) end
local ROMAN = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII" }
local SKIPARC = { "^People of the Road", "^Romance", "^Hunted", "^The Heavens", "^Old Wounds", "^More Than One", "^HARD", "^Fate$", "BREAKS LOOSE", "^Detour", "^The Watcher" }
local ENTRY = "You think it's over. You walk away from {arc} the way you walk away from everything, without looking back.\n\nBut stories don't end just because you've stopped listening to them. A week later, on the road out of {place}, you hear a name for the first time: {foe}, of {faction}. They are looking for {item}. And somebody has told them that you know where it is.\n\nThat night, at the inn, {ally} sits down across from you without asking and says: 'You're the one they're hunting, aren't you? Good. So am I.'"
-- part 52: eight ways for the trouble to find you, and eight ways to say no to it
local ENTRIES = { ENTRY,
	"{arc} is over. You have decided it is over, which is not the same thing.\n\nThree nights later, in a rented room near {place}, you wake to find {ally} sitting on the end of your bed with a finger to their lips.\n\n'Don't shout,' they say. 'There are people downstairs asking for you. They work for {foe}, of {faction}, and they think you have {item}.' They look at you for a moment. 'You don't, do you?'",
	"Somebody has put your face on a wall near {place}. It is not a good likeness, but the words under it are clear enough: {foe}, of {faction}, will pay for news of whoever walked away from {arc} with {item}.\n\nYou never had it. You never even saw it.\n\n'They spelled your name wrong,' says a voice at your shoulder. It belongs to {ally}. 'Mine is on the next wall. They spelled that one right. Shall we talk?'",
	"That business is finished, and you have started to sleep again. Then a letter finds you on the road out of {place}. No seal, no greeting.\n\nTHEY THINK YOU HAVE IT, it says. {foe}, of {faction}. {item}. RUN, OR COME AND ASK ME WHY.\n\nThe one who wrote it is waiting at the next inn with two cups already poured: {ally}. 'You came and asked,' they say. 'Good. The last one ran.'",
	"It begins with small things. A fruit seller near {place} who won't meet your eye. A bag that has been searched, and packed again very neatly. Then one evening your door is open, and {ally} is standing in what is left of your room.\n\n'This wasn't me,' they say. 'This was {foe}, of {faction}. They are looking for {item}. Somebody who was there for {arc} told them you have it.' They pick up a chair and set it back on its legs. 'They did my room yesterday.'",
	"The dead man by the road out of {place} has your name on a piece of paper in his fist. Under it, in the same careful hand, are two more words: FIND IT.\n\n'He was one of theirs,' says {ally}, coming out of the trees with both hands where you can see them. '{foe}, of {faction}. They want {item}, and ever since {arc} they've been sure you have it. There will be another one behind him. There always is.'",
	"You tell the story of {arc} once, at a fire near {place}, because somebody asks and the night is long. It is a mistake. By morning one of the listeners is gone, and by the next evening everyone on the road knows that {foe}, of {faction}, is looking for {item}, and for you.\n\nOne of the other listeners stayed: {ally}. 'I would have told you not to,' they say. 'But it was a good story. And I'm in the next part of it, I'm afraid.'",
	"'Is it true?' the child asks. Word of {arc} has got as far as {place}, and it has grown on the way. In the child's version you walked off with {item} and laughed.\n\nThe child isn't the only one who has heard it. {foe}, of {faction}, has heard it too, and has sent forty people to ask you the same question less politely.\n\nIt is {ally} who tells you, out of breath, having run ahead of them. 'I know it isn't true,' they say. 'Nobody is going to care.'",
}
local LETGO = { "Not every story needs you in it. This one will go on without you.", "Somebody else can chase it. You have a road of your own.", "You wish them luck, and you mean it, and you walk the other way.", "Ten steps later it is already somebody else's story.",
	"You say no. It is a short word, and it holds.", "They look at you for a moment, nod, and go on alone.", "You let this one go past, the way you let a cart go past on a narrow road.", "You have learned to tell which doors are yours. This one isn't." }
local function sid(k, a, s, b)
	if s == -1 then return a > 0 and ("dp_%s_%db"):format(k, a) or "dp_" .. k end          -- a > 0: the second book's way in
	if s == 0 then return ("dp_%s_%do"):format(k, a) end
	if s == 6 then return ("dp_%s_%dx"):format(k, a) end
	return ("dp_%s_%d%s%d"):format(k, a, ("abc"):sub(b, b), s)
end
local function region(loc) local W; pcall(function() W = require(RS.XianWander) end); return W and W.region(loc) or "road" end
-- part 65: some acts can't be told in a cave. If a saga lives where such an act could not happen, you travel for it, and travel back
local ACTAT = {
	auction = { { town = true }, "spirit_market_town" }, tournament = { { town = true, war = true }, "riverbend_town", "lowland_town" }, plague = { { town = true }, "mudwater_village", "lowfield_village" },
	siege = { { town = true, war = true, temple = true }, "river_bridge_town", "border_fort_outpost" }, court = { {}, "red_dynasty_city" },
}
local function actAt(E, a)
	local T = M.TYPES[E.acts and E.acts[a] or 0]; local A = T and ACTAT[T.key]; if not A then return nil end
	local ok, kind = pcall(function() return require(RS.XianScene).kind(E.loc) end)
	if not ok or A[1][kind] then return nil end
	return A[3] and hash(tostring(E.arc) .. a) % 2 == 1 and A[3] or A[2]
end
local function env(E, a)          -- the second book has its own foe, item and faction
	local e = (a or 0) >= 8 and E.B or E
	if (a or 0) < 1 or not e then return e end
	local c = rawget(e, "_act"); if not c then c = {}; rawset(e, "_act", c) end          -- part 54: every act sends somebody new after you. The ones you beat stay beaten
	if not c[a] then c[a] = setmetatable({ minion = fill(MINION[(hash(tostring(E.arc)) // 41 + a) % #MINION + 1], e) }, { __index = e }); local l = a < 8 and actAt(e, a); if l then c[a].loc = l; c[a].place = nice(l); c[a].reg = region(l) end end
	return c[a]
end
local ENTRY2 = "Seasons pass. You tell yourself that {arc} is behind you now, a story you survived, and for a while it is true.\n\nThen {who} finds you on the road out of {place}, and says the name you hoped never to hear again: {oldfoeS}. Not because {oldfoeS} is back. Because of who came after. {foe}, of {faction}, has taken up everything {oldfoeS} left unfinished, and wants {item}, the thing {olditem} was only ever a piece of.\n\n{allyN} is already packing when you get back to the inn. 'I knew it,' they say. 'Stories like ours don't end. They just take a breath.'"
local HAND = {}          -- v28 part 33: every second book written by hand (XianDeepB2), keyed by saga title
pcall(function() HAND = require(RS:WaitForChild("XianDeepB2", 5)) or {} end)
local function hand(E, a) local H = a >= 8 and E.hand; return H and H[a - 7] end
local HAND3 = {}         -- v28 part 34: every Book Two beat written by hand (XianDeepB3)
pcall(function() HAND3 = require(RS:WaitForChild("XianDeepB3", 5)) or {} end)
pcall(function() for k, v in require(RS:WaitForChild("XianDeepB3b", 5)) do HAND3[k] = v end end) -- v28 part 35: second half (200k script cap)
local function beat(E, a, s) local Bt = a >= 8 and s >= 1 and s <= 5 and E.beats; local A = Bt and Bt[a - 7]; if A then return A[s * 2 - 1], A[s * 2] end end
local function shortName(nm)
	local s = tostring(nm):match("^(.-),") or tostring(nm)
	local cut
	for _, sep in ipairs({ " the ", " of ", " and " }) do local i = s:find(sep, 1, true); if i and (not cut or i < cut) then cut = i end end
	return cut and s:sub(1, cut - 1) or s
end
local function ch(t, d, k, to, o) local c = { title = t, desc = d, karma = k, leadsTo = to }; for kk, v in pairs(o or {}) do c[kk] = v end; return c end

local function words(st)
	local d = st.deep; local E = env(M.ARCS[d.k], d.a); local h = hash(st.id)
	local T = d.a > 0 and (M.TYPES[E.acts[d.a]] or M.TYPES[E.acts[#E.acts]]) or nil          -- part 36: 3 five-act sagas carry orphan act 6-7 chapters; never crash on them
	local out = {}
	if d.s == -1 then table.insert(out, (d.a > 0 and E.entry2) or E.entry or pick(ENTRIES, hash(tostring(d.k) .. "way")))
	elseif d.s == 0 then table.insert(out, (hand(E, d.a) or {})[2] or T.o)
	elseif d.s == 6 then table.insert(out, (hand(E, d.a) or {})[3] or T.x)
	else local _, bl = beat(E, d.a, d.s); table.insert(out, bl or T.s[d.s]) end
	-- part 51: the place is looked at when an act opens and once in its middle, and every line is used before one comes back
	local look = SENSE[E.reg] or SENSE.road; local h0 = hash(tostring(d.k)); local a = math.max(d.a, 1)
	if d.s == 0 or d.s == 3 then table.insert(out, look[(h0 + a * 2 + (d.s == 3 and 1 or 0)) % #look + 1]) end
	if d.s >= 1 and d.s <= 5 then local how = STYLE[STYLES[d.b]].how[d.s]; table.insert(out, how[(h0 + a) % #how + 1]) end
	local x = {}; for i = 2, #out do table.insert(x, (fillS(out[i], E):gsub("Wandering: ", ""))) end; rawset(st, "extra", x)          -- the lines that other sagas own as well
	return (fillS(table.concat(out, NL .. NL), E):gsub("Wandering: ", ""))
end

local function choices(st)
	local d = st.deep; local k, a, s, b = d.k, d.a, d.s, d.b
	local E = env(M.ARCS[k], a); local h = hash(st.id)
	local So = soul()
	local L = {}
	local function add(c) table.insert(L, c) end
	local function word(sty, what, n)          -- part 54: a different set of words each act
		local v = (hash(tostring(k)) + a + n) % 3
		return v == 0 and sty[what][n] or sty[what .. "2"][n][v]
	end
	local function cross(xk, why)          -- v28 part 32: the web. Step sideways into a story that is tangled with this one
		local X = xk and M.ARCS[xk]; if not X then return end
		add(ch("Go with " .. X.allyN .. " into their story", why or ("Their story, " .. X.arc .. ", is tied up with yours. Follow it a while."), 1, sid(xk, 1, 0),
			{ flag = "dpx_" .. k .. "_" .. xk, gate = function(G) return M.fresh(G, xk) and not F(G)["dp_" .. xk .. "_done"] and not F(G)["dpx_" .. k .. "_" .. xk] end, recap = "You followed " .. X.allyN .. " into " .. X.arc .. "." }))
	end
	if s == -1 and a > 0 then          -- the second book's way in
		add(ch("Follow it to the end this time", "It was never finished. You both know it.", 0, sid(k, a, 0), { flag = "dp_" .. k .. "_in2" }))
		add(ch("Go with " .. E.allyN .. ", as before", "Whatever comes, it comes for both of you.", 2, sid(k, a, 0), { flag = "dp_" .. k .. "_ally", tag = "bond" }))
		add(ch("Let it go. You've done enough", "Some stories you are allowed to put down.", 0, "__return", { flag = "dp_" .. k .. "_left2" }))
		return L
	end
	if s == -1 then
		add(ch("Follow the story", ({ "It isn't finished with you. You might as well find out how it ends.", "You'd only lie awake.", "You've been called worse things than curious.", "It's on your way, more or less. Most things are, if you squint.", "You say that you'll give it a day. You know what that means, by now." })[hash(k .. "f") % 5 + 1], 0, sid(k, 1, 0), { flag = "dp_" .. k .. "_in" }))
		add(ch("Take " .. E.allyN .. " with you", ({ "Two people hunted by the same enemy might as well walk the same road.", "They've already packed. You hadn't asked yet.", "It's quieter with two. You can't explain that, but it is.", "\"I walk fast,\" they say. They don't, as it turns out.", "You could use somebody to watch the other direction." })[hash(k .. "w") % 5 + 1], 2, sid(k, 1, 0), { flag = "dp_" .. k .. "_ally", tag = "bond" }))
		add(ch("Let it go", pick(LETGO, hash(tostring(k) .. "no")), 0, "__return", { flag = "dp_" .. k .. "_left" }))
		return L
	end
	local T = M.TYPES[E.acts[a]]
	if s == 0 then
		for bb = 1, 3 do local sty = STYLE[STYLES[bb]]; add(ch(fill(T.br[bb], E), word(sty, "go", 1)[2], sty.k, sid(k, a, 1, bb), { tag = sty.tag, fx = sty.fx })) end
		if a >= 2 then add(ch("Walk away from all of this", "The story will go on without you. Stories do.", 0, "__return", { flag = "dp_" .. k .. "_left" })) end
		return L
	end
	if s == 6 then
		local B = M.ARCS[k].B
		local last = a == #E.acts or (B and a == 7)
		local two = a >= 8
		if not last then
			add(ch("Press on", ({ "You don't so much decide to as find that you've already started walking.", "You've come this far. That isn't a reason, but it's what you've got.", "There's more of this, and it's coming whether you are ready or not.", "You tighten the strap that you always tighten, and go.", "It would be easy to stop. You notice that, and go on.", "Nobody's making you. That's rather the point." })[(a - 1) % 6 + 1], 0, sid(k, a + 1, 0)))
			add(ch("Rest first, and tend your wounds", "One night of sleep. Maybe two.", 1, sid(k, a + 1, 0), { fx = { hp = 20 } }))
			add(ch("Walk away now", "You have done enough. Let someone else carry the rest.", 0, "__return", { flag = "dp_" .. k .. "_left" }))
			if T.ph == 7 then cross(E.xk) end
		elseif two then          -- the end of the second book
			local done = { flag = "dp_" .. k .. "_done2" }
			add(ch("Take " .. E.item .. " for yourself", "Two books of blood. It's yours now, all of it.", -3, "__return", { flag = "dp_" .. k .. "_power2", fx = { insight = 5, mastery = 5, flag = done.flag }, major = true, recap = "You took " .. E.item .. " for yourself." }))
			add(ch("Destroy " .. E.item .. ", and every piece of it", "End the whole story, not just this chapter of it.", 8, "__return", { flag = "dp_" .. k .. "_destroy2", fx = { harmony = 5, flag = done.flag }, major = true, recap = "You destroyed " .. E.item .. " for good." }))
			add(ch("Give " .. E.item .. " to " .. E.allyN, "They have earned it twice over.", 5, "__return", { flag = "dp_" .. k .. "_gift2", fx = { harmony = 4, flag = done.flag }, major = true, recap = "You gave " .. E.item .. " to " .. E.allyN .. "." }))
			add(ch("Kill " .. E.foeS, "No heirs this time. No one left to come after.", -10, "__return", { flag = "lx_hurt_dpkill2_" .. k, fight = { name = E.foe }, fx = { flag = done.flag }, major = true, tag = "ruthless", recap = "You killed " .. E.foe .. "." }))
			add(ch("Let " .. E.foeS .. " go, and end the feud", "Somebody has to be the first to stop.", 6, "__return", { flag = "dp_" .. k .. "_spare2", fx = { flag = done.flag }, major = true, tag = "mercy", recap = "You let " .. E.foe .. " go, and the feud ended with you." }))
			cross(E.xk2 or E.xk, "It's over here. But " .. tostring(E.xarc or "another story") .. " isn't, and you could still help.")
		else
			local nxt = B and sid(k, 8, -1) or "__return"          -- a stub saga's first book leads into its second
			local done = { flag = "dp_" .. k .. "_done" }
			add(ch("Take " .. E.item .. " for yourself", "You bled for it. It's yours.", -3, nxt, { flag = "dp_" .. k .. "_power", fx = { insight = 4, mastery = 4, flag = done.flag }, major = true, recap = "You took " .. E.item .. " for yourself." }))
			add(ch("Destroy " .. E.item, "Nobody should have this. Not even you.", 8, nxt, { flag = "dp_" .. k .. "_destroy", fx = { harmony = 4, flag = done.flag }, major = true, recap = "You destroyed " .. E.item .. "." }))
			add(ch("Give " .. E.item .. " to " .. E.allyN, "They stood with you all the way here. Let them carry it.", 5, nxt, { flag = "dp_" .. k .. "_gift", fx = { harmony = 3, flag = done.flag }, major = true, recap = "You gave " .. E.item .. " to " .. E.allyN .. "." }))
			add(ch("Kill " .. E.foeS, "End it. Here. Forever.", -10, nxt, { flag = "dpq_nem_" .. k, fight = { name = E.foe }, fx = { flag = done.flag }, major = true, tag = "ruthless", recap = "You killed " .. E.foe .. "." }))
			add(ch("Let " .. E.foeS .. " go", "They have lost everything already. That will have to be enough.", 6, nxt, { flag = "dp_" .. k .. "_spare", fx = { flag = done.flag }, major = true, tag = "mercy", recap = "You let " .. E.foe .. " walk away." }))
		end
		return L
	end
	-- one of the five beats on one of the three roads
	local sty = STYLE[STYLES[b]]
	local nxt = s < 5 and sid(k, a, s + 1, b) or sid(k, a, 6)
	local other = b % 3 + 1
	local altK = b == 3 and 5 or -5
	local aw, gw = word(sty, "alt", s), word(sty, "go", s)
	local alt = ch(aw[1], aw[2], altK, nxt, { tag = b == 3 and "mercy" or "ruthless", fx = b == 2 and { stones = 4 } or b == 1 and { mastery = 2, hp = -8 } or { harmony = 2 } })
	if b ~= 3 and altK < 0 and s >= 2 then alt.flag = "lx_hurt_dp" .. k .. a .. b .. s end          -- cruelty is seen by Heaven, and Heaven judges
	if s == 4 then alt.flag = "dpq_tr_" .. T.tr .. "_" .. k .. a; alt.desc ..= " It will cost you something that doesn't heal." end
	add(ch(gw[1], gw[2], sty.k, nxt, { tag = sty.tag, fx = sty.fx }))
	add(alt)
	add(ch("Try another way: " .. fill(T.br[other], E):lower(), ({ "You stop, think it over, and start again from the other side.", "The first way was the obvious one. You leave it, and try this.", "It isn't too late to do this differently. Not yet.", "You change your mind halfway through a step.", "Something about it feels wrong. You go round.", "Everyone expects you to go on as you began. So you don't.",
		"You have a hand on the door when you think of the window.", "It would have worked. You'd just have had to be somebody else afterwards.", "You sleep on it. In the morning you've got a different plan, and cold feet.", "Somebody says, \"Or you could,\" and then thinks better of it. But you'd heard.", "You put that idea down, and pick up the one that was underneath it.",
		"That's how you'd have done it a year ago.", "You take three steps, and stop, and take them back again.", "There's a quicker way than that. There's a better one, too, and they aren't the same.", "You look at it from the other side of the table. It's a different shape from there." })[(hash(k) // 7 + a * 5 + s) % 15 + 1], 0, s < 5 and sid(k, a, s + 1, other) or nxt))
	if s == 2 then
		local foeName = T.key == "master" and E.who:gsub("^%l", string.upper) or E.minion:gsub("^%l", string.upper)
		add(ch("Fight " .. (T.key == "master" and E.who or E.minion), "Nobody tells you how strong they are. You'll find out.", -1, nxt, { fight = { name = foeName }, flag = "dp_" .. k .. "_fought" .. a }))
	elseif s == 3 and So and So.GROUPS and So.groupGate then
		local g = So.GROUPS[h % #So.GROUPS + 1]
		add(ch(fill(g.t, { who = E.foeS }), g.d, g.k, nxt, { tag = g.tag, fx = g.fx, pers = g.key, gate = So.groupGate(g), hidden = true, flag = g.flag and (g.flag .. "_dp" .. k .. a) or nil }))
	elseif s == 4 then
		add(ch("Cut " .. E.foeS .. " down", "Not the end of them. But they will carry what you give them today.", -3, nxt, { fight = { name = E.foe }, flag = "dp_" .. k .. "_hurt" .. (a >= 8 and "2" or ""), tag = "courage", hidden = true,
			gate = function(G) return not F(G)["dp_" .. k .. "_hurt" .. (a >= 8 and "2" or "")] end }))          -- part 54: you only cut them down once
		do local okR, rc = pcall(function() return require(RS.XianRealms).deepChoice(E, h, nxt, sid(k, a, s, b)) end); if okR and rc then add(rc) end end          -- part 43: a choice for realms 17-30
		if So and So.eatGate then add(ch("Eat one of them", "They caught one. Nobody is watching. You are so hungry.", -15, nxt, { fight = { name = "A captive from " .. E.faction }, gate = So.eatGate, pers = "eat", hidden = true, tag = "hunger", flag = "lx_ate_dp" .. k .. a })) end
	end
	return L
end

-- part 61: an act is told once in a life. A saga that would tell one again goes on to its next act, and a saga with too little left to tell isn't begun
local function acts1(E) return math.min(#E.acts, 7) end
function M.fresh(G, k)
	local E = M.ARCS[k]; if not E then return true end
	local seen = F(G).dpT; if type(seen) ~= "table" then return true end
	local n, last = 0, acts1(E)
	for a = 1, last do local o = seen["t" .. E.acts[a]]; if not o or o:match("^(.-):") == k then n += 1 elseif a == last then return false end end
	return n >= 3
end
function M.step(G, id)
	local k = id:match("^dp_(%x+)$")
	if k then return M.fresh(G, k) and id or "__return" end
	local ks, as = id:match("^dp_(%x+)_(%d+)o$"); local E = ks and M.ARCS[ks]; if not E then return id end
	local a = tonumber(as); if a >= 8 then return id end
	local f = F(G); f.dpT = type(f.dpT) == "table" and f.dpT or {}
	while a < acts1(E) do local o = f.dpT["t" .. E.acts[a]]; if not o or o == ks .. ":" .. a then break end; a += 1 end
	f.dpT["t" .. E.acts[a]] = f.dpT["t" .. E.acts[a]] or ks .. ":" .. a
	return sid(ks, a, 0)
end

local MT = { __index = function(st, key)
	if key == "logText" then return words(st) end
	if key == "choices" then local c = choices(st); rawset(st, "choices", c); return c end
	if key == "desc" then return "" end
	return nil
end }
local function mk(STEPS, E, k, a, s, b)
	local id = sid(k, a, s, b)
	local T = a > 0 and M.TYPES[E.acts[a]] or nil
	local V = env(E, a)
	local H = a > 0 and hand(V, a)
	local nm = T and fill(H and H[1] or T.name, V)
	local title = s == -1 and (a > 0 and (E.arc .. ", Book Two") or "What Came After") or s == 0 and nm or s == 6 and (nm .. ": What It Cost") or fillS((beat(V, a, s)) or T.t[s], V)
	local st = setmetatable({ id = id, title = title, branchName = title, road = s >= 1 and s <= 5 and fill(T.br[b], V) or nil, logTitle = title, location = V.loc or E.loc, arcTitle = E.arc,
		noInstants = true, noLoops = true, bespoke = true, tenDone = true, deep = { k = k, a = a, s = s, b = b } }, MT)          -- every chapter gets its own painting (by id), none shared
	STEPS[id] = st
	return 1
end

function M.install(STEPS)
	local arcs, order = {}, {}
	for id, s in pairs(STEPS) do
		if type(id) == "string" and type(s) == "table" and type(s.arcTitle) == "string" and not rawget(s, "deep") then
			local a = arcs[s.arcTitle]
			if not a then a = { n = 0, ids = {}, ok = true }; arcs[s.arcTitle] = a; table.insert(order, s.arcTitle) end
			a.n += 1; table.insert(a.ids, id)
			if s.hard or id:match("^hard_") or s.life or s.people or id:match("^pm_pro") then a.ok = false end
			local loc = s.location
			if loc == "void" or loc == "real_world" or loc == "white_room" or loc == "within" then a.ok = false end
			if type(loc) == "string" and not a.loc then a.loc = loc end
		end
	end
	table.sort(order)
	local made, sagas = 0, 0
	for _, title in ipairs(order) do
		local a = arcs[title]
		local skip = not a.ok or a.n >= M.MIN
		for _, p in ipairs(SKIPARC) do if title:find(p) then skip = true end end
		if not skip then
			local exits = {}
			for _, id in ipairs(a.ids) do
				local s = STEPS[id]
				if not s.ending and not s.badEnding and type(s.choices) == "table" then
					for _, c in ipairs(s.choices) do if type(c) == "table" and c.leadsTo == "__return" and not c.side and not c.genEntry and not c.setPath then table.insert(exits, c) end end
				end
			end
			if #exits > 0 then
				local k = ("%06x"):format(hash(title) % 16777216)
				local E = cast(title, a.loc); E.loc = a.loc or "road"; E.reg = region(a.loc); E.k = k
				local h = hash(title .. "acts"); E.acts = {}
				local PHS = a.n <= 5 and { 1, 2, 2, 3, 4, 4, 5 } or { 1, 2, 3, 4, 5 }          -- the shortest arcs get seven acts
				for p, ph in ipairs(PHS) do
					local pool = PH[ph]; local i = (h // (p * 7 + 3)) % #pool + 1
					if p > 1 and PHS[p - 1] == ph and pool[i] == E.acts[p - 1] then i = i % #pool + 1 end
					E.acts[p] = pool[i]
				end
				M.ARCS[k] = E; table.insert(M.LIST, k)
				for _, c in ipairs(exits) do c.leadsTo = sid(k, 0, -1); c.sagaExit = true end          -- the arc's ways out now lead on into its saga
				made += mk(STEPS, E, k, 0, -1, 0)
				for ai = 1, #E.acts do
					made += mk(STEPS, E, k, ai, 0, 0)
					for bb = 1, 3 do for ss = 1, 5 do made += mk(STEPS, E, k, ai, ss, bb) end end
					made += mk(STEPS, E, k, ai, 6, 0)
				end
				sagas += 1
			end
		end
	end
	-- v28 part 31: the stubs. Small stories that still just stop (trials, chance meetings, side branches the first pass could not
	-- rewire) and every person of the road get a whole saga of their own, reached by a new choice where they end. Nothing is removed.
	local okLoc = {}; for _, t in ipairs(order) do local a = arcs[t]; if a.ok and a.loc then table.insert(okLoc, a.loc) end end
	local SYS = { "^Hunted", "^Fate$", "^The Watcher", "^HARD", "BREAKS LOOSE", "^Romance", "^The Heavens", "^Old Wounds", "^More Than One", "^Detour" }
	local groups, gorder = {}, {}
	for id, st in pairs(STEPS) do
		if type(id) == "string" and type(st) == "table" and not rawget(st, "deep") and not id:match("^hard_") and not st.hard and type(st.choices) == "table"
			and (st.arrival or id:match("^rm_[^_]+_%d+$") or not (st.ending or st.badEnding or st.life or st.wander or st.cast or st.isHub or st.crossroads or st.returning or st.isVariantNode or st.skipDetour)) then
			local exit = false
			for _, c in ipairs(st.choices) do if type(c) == "table" and c.leadsTo == "__return" and not c.side and not c.genEntry and not c.setPath then exit = true end end
			local person = st.people and id:match("^pp_([^_]+)_") and not id:match("_dead") and not id:match("_eaten") and id:match("^pp_([^_]+)_")
			if (exit and not st.people) or person then
				local rom = id:match("^rm_([^_]+)_%d+$")
				local g = person and ("~pp_" .. person) or (st.arrival and ("~arr_" .. id)) or (rom and ("~rm_" .. rom)) or st.arcTitle or ("~" .. (id:match("^(.-)_[^_]+$") or id))
				local sys = false; for _, p in ipairs(SYS) do if g:find(p) then sys = true end end
				if g:match("^~rm_") or g:match("^~arr_") then sys = false end
				if not sys then
					if not groups[g] then groups[g] = { ids = {}, loc = nil, person = person, arrival = st.arrival and st.title, lover = rom and tostring(st.arcTitle or ""):match("^Romance: (.+)$"), title = st.arcTitle or st.title }; table.insert(gorder, g) end
					table.insert(groups[g].ids, id); groups[g].loc = groups[g].loc or st.location
				end
			end
		end
	end
	table.sort(gorder)
	local P; pcall(function() P = require(RS.XianPeople) end)
	local who = {}; for _, p in ipairs(P and P.PEOPLE or {}) do who[p[1]] = p end
	for _, g in ipairs(gorder) do
		local G0 = groups[g]
		table.sort(G0.ids)
		local pp = G0.person and who[G0.person]
		local short = pp and shortName(pp[2])
		local title = pp and (short .. "'s Trouble") or (G0.arrival and ("The Secrets of " .. tostring(G0.arrival):gsub("^The ", "the "))) or (G0.lover and (G0.lover .. ", and After")) or tostring(G0.title or g):gsub("^~", "")
		local k = ("%06x"):format(hash(title .. "|stub") % 16777216)
		if not M.ARCS[k] then
			local loc = G0.loc
			if not loc or loc == "void" or loc == "real_world" or loc == "white_room" or loc == "within" then loc = #okLoc > 0 and okLoc[hash(title) % #okLoc + 1] or "road" end
			local E = cast(title, loc); E.loc = loc; E.reg = region(loc); E.k = k
			if pp then
				E.allyN = short; E.ally = short .. ", " .. tostring(pp[6] or "an old acquaintance")
				E.entry = ({ false,          -- part 53: four ways to be asked
					"'Can I tell you something?' " .. short .. " asks, and then doesn't, for the length of a whole pot of tea.\n\n'It's about {foe},' they say at last, to the empty cup. 'Of {faction}. He's looking for {item}. He thinks I took it.' They turn the cup over. 'I didn't. I know who did. That's worse.'\n\nIt is a while before they look at you. 'I wasn't going to ask. I'm asking.'",
					"You find " .. short .. " packing in the dark. Not much. The things you take when you don't mean to come back for the rest.\n\n'{foe},' they say, before you can ask. 'Of {faction}. He wants {item}, and somebody has told him I have it.' They try to tie the bundle, and their fingers won't do it. 'I was going to leave you a letter. It wasn't a very good letter.'",
					"It takes " .. short .. " three tries to say it. The first is a joke. The second is about the weather.\n\n'There are people from {faction} in the next town,' is the third. '{foe}'s people. They want {item}. They've already asked everyone I know, and they weren't polite.' They look at the road behind you, and then at you. 'You're the only one they haven't asked yet. I thought you should hear it from me.'" })[hash(short .. "ask") % 4 + 1] or "You have known " .. short .. " a while now. Long enough to see what they hide: the letters they burn unread, the name they flinch at, the way they look over their shoulder in crowded streets.\n\nTonight they stop pretending. 'There's a man called {foe},' they say, 'of {faction}. He wants {item}, and he thinks I have it. I don't. But I know who does, and I can't do this alone.'\n\nThey look at you for a long moment. 'You don't owe me anything. I'm asking anyway.'"
			elseif G0.lover then
				E.allyN = G0.lover; E.ally = G0.lover .. ", who has chosen you, and whom you chose"
				E.entry = "It is the quiet after, when love stops being a story and starts being a life. Mornings. Arguments about nothing. " .. G0.lover .. " asleep with one hand on your sleeve, as if you might vanish.\n\nThen a letter comes for " .. G0.lover .. ", sealed in the colours of {faction}, and they read it twice and burn it, and will not look at you. 'There's something I never told you,' they say at last. '{foe} is coming for {item}. And for me.'"
			elseif G0.arrival then
				E.entry = "Every place has the story it tells strangers, and the story under that one. You have heard the first. Tonight, in {place}, you hear the second.\n\n{who} tells it to you for the price of a bowl of noodles: how {faction} came here a generation ago looking for {item}, how they never found it, and how {foe} has come back to finish the search, and does not care who is standing in the way.\n\n'Ask {ally},' the old voice says. 'They were there the first time.'"
			else
				E.entry = "It should have ended there. {arc}: done, survived, put behind you.\n\nBut the world is not a scroll you can roll up and put on a shelf. Three days later {who} stops you on the road out of {place} and says your name like a warning. Somebody called {foe}, of {faction}, has heard what you did. They think it means you know where to find {item}.\n\nAnd {ally} is already waiting for you at the crossroads, as if they knew you'd come."
			end
			local h = hash(title .. "acts"); E.acts = {}
			local PHS = { 1, 2, 2, 3, 4, 4, 5 }          -- every stub is small, so every stub gets the long form
			for p, ph in ipairs(PHS) do
				local pool = PH[ph]; local i = (h // (p * 7 + 3)) % #pool + 1
				if p > 1 and PHS[p - 1] == ph and pool[i] == E.acts[p - 1] then i = i % #pool + 1 end
				E.acts[p] = pool[i]
			end
			M.ARCS[k] = E; table.insert(M.LIST, k)
			made += mk(STEPS, E, k, 0, -1, 0)
			for ai = 1, #E.acts do
				made += mk(STEPS, E, k, ai, 0, 0)
				for bb = 1, 3 do for ss = 1, 5 do made += mk(STEPS, E, k, ai, ss, bb) end end
				made += mk(STEPS, E, k, ai, 6, 0)
			end
			-- v28 part 32: the second book. Same ally, a new foe who inherits the old one's work, five more acts
			local c2 = cast(title .. "|II", loc)
			if c2.item == E.item then c2 = cast(title .. "|III", loc) end
			local B = setmetatable({ foe = c2.foe, foeS = c2.foeS, faction = c2.faction, item = c2.item, who = c2.who, minion = c2.minion,
				oldfoe = E.foe, oldfoeS = E.foeS, olditem = E.item, oldfaction = E.faction, entry2 = ENTRY2, xarc = "another story", xallyN = "a stranger", xfoe = "a stranger" }, { __index = E })
			if B.foeS == E.foeS then B.foeS = c2.allyN; B.foe = "Heir " .. c2.allyN end
			B.minion = fill(B.minion:gsub(c2.foeS, B.foeS), B)
			E.B = B
			local hw = HAND[title]; if hw then B.hand = hw; B.entry2 = hw.e or ENTRY2; M.written = (M.written or 0) + 1 end
			local hb = HAND3[title]; if hb then B.beats = hb; M.beatsWritten = (M.beatsWritten or 0) + 1 end
			local h2 = hash(title .. "book2")
			for p = 1, 5 do local pool = PH[5 + p]; E.acts[7 + p] = pool[(h2 // (p * 7 + 3)) % #pool + 1] end
			made += mk(STEPS, E, k, 8, -1, 0)
			for ai = 8, 12 do
				made += mk(STEPS, E, k, ai, 0, 0)
				for bb = 1, 3 do for ss = 1, 5 do made += mk(STEPS, E, k, ai, ss, bb) end end
				made += mk(STEPS, E, k, ai, 6, 0)
			end
			M.book2 = (M.book2 or 0) + 1
			sagas += 1; M.stubs = (M.stubs or 0) + 1
			local flag = "dps_" .. k
			for _, id in ipairs(G0.ids) do
				local st = STEPS[id]
				local t, dsc = "Follow where this leads", "It isn't over. You can feel it."
				if pp then t, dsc = "Ask " .. short .. " what is really wrong", "They have been carrying something heavy for a long time."
				elseif G0.lover then t, dsc = "Ask " .. G0.lover .. " what they're afraid of", "Love means knowing the worst of each other."
				elseif G0.arrival then t, dsc = "Look for the story under this place", "Every town has one. This one is still being written." end
				table.insert(st.choices, ch(t, dsc, 0, sid(k, 0, -1),
					{ flag = flag, hidden = G0.arrival and true or nil, gate = function(G) return not (G0.arrival and st.noPlace) and not F(G)[flag] and M.fresh(G, k) end, recap = "You followed the story of " .. title .. " further than anyone expected." }))
			end
		end
	end
	-- v28 part 32: the web. Every second book crosses into one or two other sagas from the same kind of country
	for _, k in ipairs(M.LIST) do
		local E = M.ARCS[k]
		if E.B then
			local cands = {}
			for _, x in ipairs(M.LIST) do if x ~= k and M.ARCS[x].reg == E.reg then table.insert(cands, x) end end
			if #cands < 2 then for _, x in ipairs(M.LIST) do if x ~= k then table.insert(cands, x) end end end
			local xk = cands[hash(k .. "x") % #cands + 1]; local X = M.ARCS[xk]
			E.B.xk = xk; E.B.xarc = (X.arc:gsub(":.*$", "")); E.B.xallyN = X.allyN; E.B.xfoe = X.foe
			local x2 = cands[hash(k .. "y") % #cands + 1]; if x2 ~= xk then E.B.xk2 = x2 end
		end
	end
	M.made = { chapters = made, sagas = sagas, stubs = M.stubs or 0, book2 = M.book2 or 0, written = M.written or 0, beats = M.beatsWritten or 0 }
	return made
end

-- v28 part 33: the sagas as arcs for the Story map (XianFlow), each hung on the chapter whose choice opens it
local FLOW
function M.flowArcs(STEPS)
	if FLOW then return FLOW end
	local at = {}
	for id, st in pairs(STEPS) do
		if type(st) == "table" and not rawget(st, "deep") then
			for _, c in ipairs(rawget(st, "choices") or {}) do
				local to = type(c) == "table" and c.leadsTo
				if type(to) == "string" and to:sub(1, 3) == "dp_" and not at[to] and M.ARCS[to:sub(4)] then at[to] = id end
			end
		end
	end
	FLOW = {}
	for _, k in ipairs(M.LIST) do local E = M.ARCS[k]
		table.insert(FLOW, { id = "dp_" .. k, start = "dp_" .. k, title = E.arc, who = "any", at = at["dp_" .. k], req = {}, deep = true })
	end
	return FLOW
end

-- ═════════════════════════════════════════ WHAT YOU DID STAYS WITH YOU
local function process(G)
	local f = F(G); local todo = {}
	for key, v in pairs(f) do if v == true and type(key) == "string" and key:match("^dpq_") then table.insert(todo, key) end end
	local So = soul()
	for _, key in ipairs(todo) do
		f[key] = nil
		local kind, k = key:match("^dpq_tr_(%a+)_(%x%x%x%x%x%x)")
		if kind and So and So.trauma then local E = M.ARCS[k]; pcall(So.trauma, G, kind, "what happened in the story of " .. (E and E.arc or "that place")) end
		local nk = key:match("^dpq_nem_(%x+)$")
		if nk then
			local E = M.ARCS[nk]
			f["lx_hurt_dpkill_" .. nk] = true; f["dp_" .. nk .. "_killed"] = true
			if E and So and So.NEM and So.makeNemesis and hash(nk) % 3 == 0 then
				local key2 = "dp_" .. nk
				So.NEM[key2] = So.NEM[key2] or { name = E.faction, look = "riders in " .. E.faction .. "'s colours, with " .. E.foeS .. "'s name stitched in black on their sleeves", group = true, strong = 2 }
				pcall(So.makeNemesis, G, key2, "You killed " .. E.foe .. ", and " .. E.faction .. " has sworn to bury you beside them.")
			end
		end
	end
end
M.process = process
function M.text(G, st, t)
	pcall(process, G)
	local d = rawget(st, "deep"); if type(d) ~= "table" or type(t) ~= "string" then return t end
	local f = F(G); local E = M.ARCS[d.k]; if not E then return t end
	local k = d.k
	local mem = {}
	f.dpL = type(f.dpL) == "table" and f.dpL or {}
	for _, l in ipairs(rawget(st, "extra") or {}) do          -- part 61: and a line that you've read in another chapter is left out of this one
		local key = "h" .. hash(l); local o = f.dpL[key]
		if not o then f.dpL[key] = st.id elseif o ~= st.id then local i, j = t:find(NL .. NL .. l, 1, true); if i then t = t:sub(1, i - 1) .. t:sub(j + 1) end end
	end
	if d.s == -1 and d.a == 0 and not E.entry then          -- part 61: trouble doesn't find you the same way twice
		f.dpE = type(f.dpE) == "table" and f.dpE or {}
		local was = hash(tostring(k) .. "way") % #ENTRIES + 1; local n = table.find(f.dpE, k)
		if not n then local w = was; for i = 0, #ENTRIES - 1 do local c = (was + i - 1) % #ENTRIES + 1; local used = false; for _, x in ipairs(f.dpEn or {}) do if x == c then used = true end end; if not used then w = c; break end end; f.dpEn = f.dpEn or {}; table.insert(f.dpE, k); table.insert(f.dpEn, w); n = #f.dpE end
		local w = f.dpEn[n]
		if w and w ~= was and ENTRIES[w] and pick(ENTRIES, hash(tostring(k) .. "way")) == ENTRIES[was] then local a, b = fillS(ENTRIES[was], env(E, 0)), fillS(ENTRIES[w], env(E, 0)); local i, j = t:find(a, 1, true); if i then t = t:sub(1, i - 1) .. b .. t:sub(j + 1) end end
	end
	-- part 54: a fight you won stays won, and the next page knows it
	local took = G.storyFlow and G.storyFlow.choices
	local function won(s, pre) if took then for b = 1, 3 do local c = took[sid(k, d.a, s, b)]; if type(c) == "table" and tostring(c.title):sub(1, #pre) == pre then return true end end end return false end
	if d.s == 3 and won(2, "Fight ") then
		local mn = env(E, d.a).minion
		table.insert(mem, (mn:gsub("^%l", string.upper)) .. ({ " are behind you now, on the ground or on the run. Nobody else gets up to stop you.", " will not try that again. The way on is open, and very quiet.", " are finished. One of them held the door for you afterwards, with the hand that still worked.", " have gone. They left a kettle on, and you took it off the fire on your way past.", " are sitting in a row along the wall, being looked at by a doctor. The doctor doesn't look at you.", " took their hats off when you came out. You hadn't expected that. You nodded.", " ran in four directions. One of them ran past you twice.", " won't be coming back to work. You heard one say so, quite cheerfully, to the ditch that he was lying in.", " are down, and your hands have begun to shake. They were good enough to wait until it was over.", " have put their weapons in a pile. Nobody told them to. It's a very tidy pile.", " got up again, and thought about it, and lay back down.", " are carrying each other home. The biggest one's being carried by the smallest." })[(hash(k) + d.a) % 12 + 1])
	elseif d.s == 5 and won(4, "Cut ") then
		table.insert(mem, env(E, d.a).foeS .. ({ " is bleeding, and has stopped smiling. You did that. They will be more careful from here on, and so will everyone who works for them.", " got away, holding one arm with the other. They looked back once. It was more like somebody learning a face than somebody afraid of it.", " went out through the wall, and not on purpose. There's a sleeve on the floor, a good one, with a cut in it. You'd felt that one land.", " has been carried off by two people who won't look at you. For the first time, they had to be.", " left a boot behind. It's a strange thing to have won.", " knows what your blade sounds like now. You saw them flinch at a dropped spoon.", " went down on one knee, and it wasn't to bow. They got up again. It took two tries.", " is gone, and there's a line of drops across the floor, as neat as stitching, that stops at the window.", " has a new scar coming. You've got one as well. You'll both know when it's going to rain.", " said your name as they went. They said it properly, for once, as if they'd had to look it up.", " dropped something on the way out: a comb, with three teeth gone. You don't know why you kept it.", " backed out of the door, and shut it behind them, quietly. You stood there listening for a long time." })[(hash(k .. "cut") + d.a) % 12 + 1])
	end
	if d.s == 0 and d.a >= 9 and f["dp_" .. k .. "_hurt2"] and E.B then table.insert(mem, E.B.foeS .. " still carries the wound you gave them.") end
	if d.s == 0 and d.a >= 2 and d.a <= 7 then
		if f["dp_" .. k .. "_hurt"] and (not f["dp_" .. k .. "_hurtS"] or f["dp_" .. k .. "_hurtS"] == d.a) then f["dp_" .. k .. "_hurtS"] = d.a; table.insert(mem, E.foeS .. " still carries the wound you gave them. They have not forgiven it, and they have not forgotten your face.") end
		if f["dp_" .. k .. "_ally"] then table.insert(mem, E.allyN .. ({ " is still beside you, as they have been since the inn on the road out of " .. E.place .. ".", " walks half a step behind you now, where a friend walks, or a bodyguard.", " has stopped asking whether you are sure.", " has mended your coat without being asked, badly.", " knows your bad side by now, and stays on it." })[(d.a - 2) % 5 + 1]) end
		for ai = 1, d.a - 1 do if f["lx_ate_dp" .. k .. ai] then table.insert(mem, "People have started whispering about what you ate. They step aside when you pass, and do not look at your mouth."); break end end
		for ai = 1, d.a - 1 do if f["dp_" .. k .. "_fought" .. ai] then table.insert(mem, ({ "Word of the fight has spread. Some people want to test you now. Some just want to stay out of your way.", "Somebody has made a song about the fight. You're taller in it.", "You're still stiff from the fight. You go down stairs sideways, when nobody's looking.", "A boy asks if you're the one from the fight. You say no. He doesn't believe you.", "Your knuckles have healed crooked. It'll do for a souvenir." })[(hash(k) // 3 + d.a) % 5 + 1]); break end end
	end
	if d.s == -1 and d.a > 0 then
		if f["dp_" .. k .. "_power"] then table.insert(mem, "You kept " .. E.item .. ". Some nights you can feel it pulling at you, like a tide.")
		elseif f["dp_" .. k .. "_destroy"] then table.insert(mem, "You destroyed " .. E.item .. ". You were sure that would be the end of it.")
		elseif f["dp_" .. k .. "_gift"] then table.insert(mem, E.allyN .. " still carries " .. E.item .. ". They have never once complained about the weight.") end
		if f["dp_" .. k .. "_killed"] then table.insert(mem, E.foeS .. " is dead by your hand. Dead people leave a lot behind.")
		elseif f["dp_" .. k .. "_spare"] then table.insert(mem, "You let " .. E.foeS .. " go. You have wondered, since, whether that was kindness or a mistake.") end
	end
	if d.a >= 9 and d.s == 0 and E.B then for kk, v in pairs(f) do if v == true and type(kk) == "string" and kk:sub(1, #("dpx_" .. k)) == "dpx_" .. k then table.insert(mem, "You have walked in " .. tostring(E.B.xallyN) .. "'s story too. Some of it is still on your boots."); break end end end
	if #mem == 0 then return t end
	return table.concat(mem, " ") .. NL .. NL .. t
end

return M
