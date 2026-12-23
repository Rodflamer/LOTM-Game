-- XianFate v1 (v27, Phase B round 1, 2026-12-17): the story's teeth.
--  1. RID     the prologue's refund road becomes the game you cannot get rid of: 5-10 tries (random per player), each a new way,
--             each time it comes back, suspiciously in view. Insist past the last try and it gets angry: flags.hard (HARD mode:
--             see F.HARD for every penalty).
--  2. KILL    every "kill" choice starts a real fight. The card shows the target's cultivation. Lose and nothing happens.
--  3. PEOPLE  key people you turned away come back, rarely, in other roles (a friend now, not what they were going to be).
--  4. SECTS   every sect is good, neutral or evil. Drift too far and you are expelled; much too far and they hunt you.
--  5. BODIES  constitutions come only from the story: trial arcs (the old conditions open them) with a death chance by rarity
--             that falls as you cultivate. The Dragon Graveyard is the first great one.
--  6. WEB     a chapter with only one way on gets a side road off it, so the map branches instead of running in a line.
local RS = game:GetService("ReplicatedStorage")
local F = { stats = {} }
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end
local NL = string.char(10)
local function ctx() local ok, sh = pcall(function() return require(RS.XianShared) end); return ok and sh and sh.ctx end

-- ══════════════════════════════════════════════ 1. the game you cannot get rid of
-- { choice title to try it, chapter title, what happens }
local RID = {
	{ "Try to refund it. Be responsible.", "The Responsible Thing", nil },
	{ "Uninstall it. Properly this time.", "Uninstall",
[[Control Panel. Programs. Peak Martial. Uninstall.

The progress bar fills from right to left, which is not how progress bars work. You decide not to think about it. "Peak Martial has been removed," says the box, and you click OK so hard the mouse squeaks.

You eat cold rice standing up and go to bed early, like a person with a plan.

In the morning the icon is pinned to the taskbar. It has also become your wallpaper: an ink mountain, very large, very patient. A small notification in the corner says "Welcome back!" with a smiley face you did not know a game could mean.]] },
	{ "Wipe the whole drive. Start clean.", "Factory Settings",
[[You back up nothing, because nothing on there matters more than this. Reset this PC. Remove everything. Six hours of a spinning circle and a fan that sounds like it is praying.

It is clean. It is empty. It asks for your name like a stranger, and you type it in, and you feel lighter than you have all week.

"Thank you, {name}," says the setup screen. "Restoring your games."

There is one. It is already running. Suspiciously in view, right in the middle of a desktop that has nothing else on it at all.]] },
	{ "Sell the whole computer. Problem solved.", "Sold, Sixty Dollars",
[[A man called Dev comes for it in a car with one working headlight. He pays sixty dollars, in cash, and doesn't test it, and carries it down the stairs like a sleeping child. You stand at the window and watch the headlight go.

Sixty dollars. Rent minus a lot, but still. You buy noodles. Good ones.

When you get back there is a parcel at your door. A laptop, new, still in the plastic. The delivery note says PAID IN FULL and, where the sender's name should be, a small drawing of a mountain. You open the lid. It boots straight to the title screen.]] },
	{ "Take a hammer to it.", "The Hammer",
[[You borrow the hammer from the super, who doesn't ask why, which tells you something about this building.

It takes longer than films suggest. The screen goes first, then the keys, which come off in little plastic teeth. You keep going until there's nothing to keep going on, then sweep it all into a bin bag and sit on the floor, breathing hard and feeling, honestly, great.

You wake on the floor. The laptop is on the desk. Not a scratch. The hammer is on the desk beside it, and the head of the hammer is bent, very neatly, into a little bow.]] },
	{ "Drive it to the dump.", "The Compactor",
[[You take two buses to the municipal dump with the laptop in a carrier bag. A man in a high-visibility vest points at a skip, and you say "no, the crusher," and he looks at you for a long time and then lets you watch.

It goes under the plate with a sound like a knuckle cracking. You thank the man. He says nobody's ever thanked him before.

On the bus home every advert screen shows the same thing: an ink mountain, and a line of text typing itself out one letter at a time. The laptop is on your pillow when you get in. Someone has turned the covers down.]] },
	{ "Give it to the neighbour's kid.", "A Gift",
[[The kid across the landing is about eleven and has been watching you through the gap in their door since you moved in. You knock and hold out the laptop and say, "Free game. Don't tell your mum."

The kid takes it with both hands like it is a sword in a story.

That night there's a knock. The kid is in the doorway in pyjamas, holding the laptop out to you, very pale. "It says it's not mine," they whisper. "It said it nicely. But it said it a lot."]] },
	{ "Throw it off the bridge.", "The River",
[[Midnight. The old bridge. Nobody watching, which is the point. You hold it out over the rail for a second for the drama of it, and then you let go.

It doesn't splash so much as get swallowed. The river closes over it and carries on like a river.

At home you open the fridge for a sandwich you don't have. The laptop is on the middle shelf, cold, dripping river water, and on. The fan is running. On the screen a small loading wheel turns, as if it's been waiting for you to get back.]] },
	{ "Burn it. Nobody comes back from fire.", "Ash",
[[There's an oil drum in the lot behind the building. You build a fire in it with the free newspapers and the box your desk things came in, and you put the laptop in last, and you stand back.

It burns green for a while, then blue, then a colour you don't have a word for. The smoke goes straight up even though there's wind. You stay until it's ash.

In the morning the ash on your windowsill has arranged itself into a little drawing of a mountain. The laptop is in your bed. It is warm, like something that has been sleeping there.]] },
	{ "Move out. Leave it all behind.", "The Motel",
[[You don't take anything. Not the cactus, not the mug, not the box. You put on real shoes and walk to the edge of town and pay for three nights at a motel with a sign that buzzes.

The room smells of carpet. The television is bolted to the dresser. You lie on the bedspread and stare at the ceiling and feel, for the first time in days, like nobody knows where you are.

The television turns itself on. Channel one is an ink mountain. On the nightstand, between the Bible and the remote, there is a laptop that was not there a second ago.]] },
}
F.RID = RID
local ANGRY = [[You open your mouth to say something to the laptop, and it gets there first.

Every screen in the building comes on at once. You hear them through the walls: the couple downstairs, the kid across the landing, the super's little television, the cash machine on the corner. Every one of them shows the same black screen, and on every one of them a line of white text types itself out, one letter at a time.

YOU ARE BEING VERY RUDE.

Then all the lights go out, the whole street, and in the dark something that is not a sound says, very calmly, right beside your ear: "Then we will do this the hard way."

Somewhere very deep down, something has written your name in a ledger.]]
-- every penalty HARD mode applies, in one place, so the White Room and the stats panel say exactly what the code does
F.HARD = {
	"Your Qi gathers at little more than half of what it should. (Qi x0.6)",
	"Breaking through fails more often, and a failure costs half of what you had gathered. (-12% chance, -50% Qi)",
	"Every road that asks for a realm asks one more of you, and every road that asks for strength asks far more. (+1 realm, +60% attack)",
	"Everything you fight is half as strong again. (Foes +50% health and attack)",
	"Lose a fight in the story, and it is lost: that road closes, and they take a fifth of your Spirit Stones and your Qi. In a war, losing is death, and your story begins again.",
	"Your Will can fail. The stronger it is, the likelier it holds; the chance is shown before you try, and a failure hurts.",
	"Trials that can kill you are far more likely to. (Death chance x1.75)",
	"The world has heard of you. Rewards are smaller, prices are higher, and nobody is pleased to see you. (Stones x0.6, costs x1.5)",
}
F.HARD_SHORT = "slower cultivation (Qi x0.6), breakthroughs that fail more and cost more, harder requirements (+1 realm, +60% attack), stronger enemies (+50%), fights you only get to lose once, a Will that can break, deadlier trials (x1.75), wars that end your life, and a world that has heard of you."
function F.hardList() local t = {}; for _, x in ipairs(F.HARD) do table.insert(t, "  •  " .. x) end; return "WHAT THE WORLD WILL DO:" .. NL .. table.concat(t, NL) end
local WHITE_HARD = [[You wake up, which is the first surprise.

There is no pain. There is a room, if a room can be made entirely of white: no walls you can find, no floor you can feel, a light that comes from everywhere. Except it is not all white. Far off, at the edge of everything, something dark is spreading through the white like ink dropped in milk. Slowly. Deliberately. You get the feeling it is looking at you.

You are standing. Real shoes, for once. On the back of your hand, in ink that will not rub off, someone has written your name.

"Ah," says a voice. Calm, and in front of you: the white figure from your apartment. It is standing between you and the dark, and you get the feeling that is on purpose. "You are awake. Good. Before anything else, I need you to understand something, because nobody explained it to the last one and it went badly.

"I am not the game. I am not the world. I keep the door, that is all. The world on the other side is far older than me, and it chose you. It reached through that machine because it wanted you. I only came to carry you across.

"And you refused it. Once is caution. Twice is sense. But you threw it away, and you kept throwing it away, and when it asked nicely you were very rude to it. Worlds are not used to being refused. It is offended. I am afraid it is not wrong.

"I cannot make it forgive you. I can only tell you what it means."]]
local WHITE_HARD2 = [["It will not kill you for it. It will make you work. Earn its regard and it may soften one day; or do not, and climb anyway. Plenty have climbed out of deeper holes than this."

It turns its back on the dark, which takes a certain kind of nerve.

"Now. Let me introduce myself properly."]]
local ASK_HARD = [["I beg your pardon?" says the figure.

You say it again. You've had a year of forms and hold music. You've had a manager who called it *an opportunity*. If there's a world on the other side of this, then you don't want it to be nice to you. You'd like to know, for once, that whatever you got, you got.

It puts its head on one side. It looks past you, for some time, at a place where the white's a little less white.

"There's something over there that would be glad to oblige you," it says slowly. "It's the world. It's a good deal older than I am, and it doesn't care for visitors. I usually ask it to be patient with them. I could not ask." It turns back. "I would have to tell you first. I'd never forgive myself. It's this."]]
local ASK_HARD2 = [["It wouldn't be out of spite," it adds. "It would only stop holding back."

Far off, at the edge of everything, something dark has pricked up its ears.

"You may change your mind," says the figure. "I rather wish that you would."]]
local function ridId(k) return k == 1 and "pm_pro_refund" or ("pm_pro_rid" .. k) end
function F.ridMax(G)
	G.flags = G.flags or {}
	if not G.flags.ridMax then G.flags.ridMax = Random.new(os.time() + hash(tostring(G.userId or G.name or ""))):NextInteger(5, 10) end
	return G.flags.ridMax
end
local function ridChoices(k)
	local nxt = RID[k + 1]
	local t = {}
	table.insert(t, { title = nxt and nxt[1] or "Try again. Anything. Something.", desc = "It has to work eventually. That's how things work.", karma = 0, leadsTo = nxt and ridId(k + 1) or "pm_pro_rid_angry", flag = "pro_rid_" .. (k + 1) })
	table.insert(t, { title = "Fine. Install it and play.", desc = "You sit down. The chair seems pleased.", karma = 0, leadsTo = "pm_pro_boot", flag = "pro_gave_in" })
	table.insert(t, { title = "Ask it, out loud, what it wants.", desc = "The fan spins up. You decide that means yes.", karma = 1, leadsTo = "pm_pro_boot", flag = "pro_asked_game" })
	return t
end
local function installRid(STEPS)
	local ref = STEPS.pm_pro_refund; if not ref then return end
	local endA = "It's dark by the time you come back up the stairs with the bag."
	local t = ref.logText or ""
	local i = t:find(endA, 1, true)
	if i then t = t:sub(1, i - 1) end
	ref.logText = t .. "It's dark by the time you come back up the stairs with the bag. The computer is on. You didn't leave it on.\n\nIn the middle of the desktop, where nothing has ever been, sits one icon: an ink mountain, and under it, PEAK MARTIAL. Installed. A notification in the corner says \"Thank you for your purchase!\"\n\nIt is, you can't help feeling, suspiciously in view."
	ref.desc = "The refund goes through. The game does not go anywhere."
	ref.route = function(G) F.ridMax(G); return nil end
	ref.choices = ridChoices(1)
	for k = 2, #RID do
		local id = ridId(k)
		STEPS[id] = { id = id, title = RID[k][2], branchName = RID[k][2], desc = "The game comes back. It always comes back.", location = "real_world", noLoops = true, noInstants = true, loops = {}, logTitle = RID[k][2], logText = RID[k][3],
			route = function(G) if k > F.ridMax(G) then return "pm_pro_rid_angry" end return nil end, choices = ridChoices(k) }
	end
	STEPS.pm_pro_rid_angry = { id = "pm_pro_rid_angry", title = "You Are Being Very Rude", branchName = "HARD MODE", desc = "The game has run out of patience.", location = "real_world", noLoops = true, noInstants = true, loops = {},
		logTitle = "You Are Being Very Rude", logText = ANGRY .. "\n\nHARD MODE: " .. F.HARD_SHORT, fx = { flag = "hard", karma = 0 },
		choices = {
			{ title = "Feel for the light switch.", desc = "Your hand finds the wall. The wall finds your hand.", karma = 0, leadsTo = "pm_pro_doorway", flag = "pro_angry_switch" },
			{ title = "Say sorry. Mean it a bit.", desc = "\"Noted,\" says the dark.", karma = 2, leadsTo = "pm_pro_doorway", flag = "pro_angry_sorry" },
			{ title = "Tell it you're not scared of a video game.", desc = "Something in the dark sounds amused.", karma = -2, leadsTo = "pm_pro_doorway", flag = "pro_angry_brave" },
		} }
	-- v27 part 4: on the angry road the White Room is different. Xian is not the world; the world pulled you in, and you offended it.
	STEPS.pm_pro_white_hard = { id = "pm_pro_white_hard", title = "The White Room", branchName = "HARD MODE", desc = "You wake up. Something else is awake too.", location = "void", noLoops = true, noInstants = true, loops = {}, bespoke = true,
		logTitle = "The White Room", logText = WHITE_HARD .. "\n\n" .. F.hardList() .. "\n\n" .. WHITE_HARD2,
		choices = {
			{ title = "\"So you're not the one I was rude to.\"", desc = "\"No. I am the one who has to apologise for it.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_hard_notyou" },
			{ title = "\"Can I say sorry to it?\"", desc = "\"You can try. It listens. It does not often answer.\"", karma = 2, leadsTo = "meet_xian", flag = "pro_hard_sorry" },
			{ title = "\"It's a world. It'll get over it.\"", desc = "Far off, the dark spreads a little faster.", karma = -2, leadsTo = "meet_xian", flag = "pro_hard_shrug" },
			{ title = "Look at the name on your hand.", desc = "It is spelled correctly. Somehow that is worse.", karma = 0, leadsTo = "meet_xian", flag = "pro_hard_name" },
		} }
	local wd = STEPS.pm_pro_white_door
	if wd then wd.route = function(G) if F.hard(G) then return "pm_pro_white_hard" end return nil end end
	-- part 63: the other way in. You don't have to insult anybody, you can ask
	if wd then
		for _, id in ipairs({ "pm_pro_white", "pm_pro_white_door", "pm_pro_white_tub" }) do          -- three ways to fall, three White Rooms
			if STEPS[id] then table.insert(STEPS[id].choices, { title = "\"Don't make it easy for me.\"", desc = "HARD MODE. It tells you exactly what that means before you decide.", recap = "You say it before you've thought about it. It comes out quite loud.", rulesDesc = true, karma = 0, leadsTo = "pm_pro_ask_hard", flag = "pro_wants_hard" }) end
		end
		STEPS.pm_pro_ask_hard = { id = "pm_pro_ask_hard", title = "Nobody Asks for That", branchName = "Nobody Asks for That", desc = "The white figure isn't sure that it heard you.", location = "void", noLoops = true, noInstants = true, loops = {}, bespoke = true,
			logTitle = "Nobody Asks for That", logText = ASK_HARD .. "\n\n" .. F.hardList() .. "\n\n" .. ASK_HARD2,
			choices = {
				{ title = "\"Tell it I said please.\"", desc = "HARD MODE, for this whole story, and for the lives after it. Only the world can take it back.", recap = "\"It heard you,\" says the figure. A long way off, very slowly, something sits up.", rulesDesc = true, karma = 0, leadsTo = "meet_xian", flag = "pro_asked_hard", fx = { flag = "hard" } },
				{ title = "\"...The ordinary amount of trouble, then.\"", desc = "\"Oh, good,\" it says, and its shoulders come down. \"There's plenty of that.\"", karma = 0, leadsTo = "meet_xian", flag = "pro_not_hard" },
			} }
	end
	-- the doorway is now where the angry road ends
	local d = STEPS.pm_pro_doorway; if d and d.logText then d.logText = d.logText:gsub("^Your key sticks in the lock, the way it always does%.", "The lights come back on in the stairwell, one floor at a time, as if they are following you up. Your key sticks in the lock, the way it always does.") end
end
function F.hard(G) return G and G.flags and G.flags.hard == true end

-- ══════════════════════════════════════════════ arcs, built like XianArcs
local function build(STEPS, A, a)
	local first
	for _, n in ipairs(a.nodes) do
		local id = a.id .. "_" .. n[1]; first = first or id
		local s = { id = id, title = n[2], branchName = n[2], arcTitle = a.title, desc = "", logTitle = n[2], logText = n[3], location = n.loc or a.loc or "outskirts", choices = {},
			noInstants = n.quiet, noLoops = n.quiet, loops = n.quiet and {} or nil, loopCount = (not n.quiet) and 2 or nil, route = n.route, fx = n.fx, badEnding = n.bad, bespoke = n.bad }
		for _, c in ipairs(n.choices or {}) do
			local o = c[5] or {}
			local to = c[4] == "end" and "__return" or (c[4]:sub(1, 1) == "@" and c[4]:sub(2)) or (a.id .. "_" .. c[4])
			table.insert(s.choices, { title = c[1], desc = c[2], karma = c[3], leadsTo = to, recap = c[2], req = o.req, flag = o.flag, fx = o.fx, major = o.major, fight = o.fight, npc = o.npc })
		end
		STEPS[id] = s
	end
	for _, x in ipairs(A.list) do if x.id == a.id then return first end end
	table.insert(A.list, { id = a.id, who = a.who or "any", start = first, req = a.req, test = a.test, need = a.need, prio = a.prio or 0, title = a.title })
	return first
end
F.build = build

-- ══════════════════════════════════════════════ 2. kill choices are fights
local KILLW = { "^kill ", "^kill$", "^murder", "^slay", "^execute ", "^assassinate", "^cut down", "^cut (%a+) down", "^end (%a+) here", "^strike (%a+) down", "^finish (%a+) off" }
-- v28 part 26: eating, devouring, feeding on or breaking someone is a kill too, so it is a fight (food is not)
local KILLW2 = { "^devour ", "^feed on ", "^eat (%a+)", "neck", "throat", "^behead", "^strangle", "^tear (%a+) apart", "^gut ", "^butcher " }
local FOOD = { "soup", "rice", "bread", "meal", "fruit", "herb", "pill", "last", "first", "together", "alone", "slowly", "well", "the fear", "your fill", "something", "dinner", "supper", "breakfast", "it", "what", "the offering", "the worship", "offering", "offerings", "god's" }
local function isKill(c)
	if type(c.npc) == "table" and c.npc.kill then return true end
	local t = tostring(c.title or ""):lower()
	for _, w in ipairs(KILLW) do if t:find(w) then return true end end
	for _, w in ipairs(KILLW2) do
		if t:find(w) then
			local food = false; for _, f in ipairs(FOOD) do if t:find("%f[%a]" .. f .. "%f[%A]") then food = true end end
			if not food then return true end
		end
	end
	return false
end
F.isKill = isKill
-- how strong the one you are about to fight is, from who they are (a clerk is not an elder)
local STRONG = { { 4, { "sovereign", "immortal", "ancestor", "god", "demon king", "dragon", "emperor", "empress", "hierophant", "patriarch", "matriarch", "sect master", "sect leader" } },
	{ 2, { "elder", "general", "abbot", "warden", "master", "captain", "champion", "guardian", "beast king", "witch" } },
	{ -2, { "clerk", "servant", "farmer", "beggar", "child", "boy", "girl", "merchant", "trader", "acolyte", "villager", "scribe", "innkeeper", "cook", "refugee", "prisoner" } } }
local function strength(text)
	text = tostring(text or ""):lower()
	for _, s in ipairs(STRONG) do for _, w in ipairs(s[2]) do if text:find("%f[%a]" .. w .. "%f[%A]") then return s[1] end end end
	return nil
end
local NPCNAME = { pebble = "Pebble", huo = "Old Huo", lan = "Lan Qiu", zhou = "Zhou the Third", monk = "Brother Nothing", ash = "Ash-Mother" }
-- v28 part 29: strength is never shown. Who they are gives clues, and some people are not what they look like: a mysterious old man
-- is more likely a hidden master than a fool, and a beggar may be either. The real number shows only after the fight.
local MYST = { "old man", "old woman", "old sweeper", "old drunk", "hermit", "beggar", "blind", "sweeper", "drunk", "monk", "stranger", "child", "granny", "fisherman", "woodcutter", "cripple", "nun", "tea" }
local function mystery(text) text = tostring(text or ""):lower(); for _, w in ipairs(MYST) do if text:find(w, 1, true) then return true end end return false end
-- v28 part 30: a fight with no named enemy used to take the arc's title ("Fight: The Ledger of Teeth"). Name them from what the choice says.
local ROLEWORD = {
	{ "grudge", "The One Who Wronged You" }, { "bandit", "A Road Bandit" }, { "thief", "The Thief" }, { "guard", "A Gate Guard" },
	{ "assassin", "The Assassin" }, { "hunter", "The Hunter" }, { "beast", "A Wild Beast" }, { "wolf", "A Grey Wolf" }, { "elder", "The Elder" },
	{ "disciple", "A Sect Disciple" }, { "young master", "The Young Master" }, { "merchant", "The Merchant's Guard" }, { "soldier", "A Soldier" },
	{ "cultist", "A Cultist" }, { "demon", "A Lesser Demon" }, { "ghost", "The Ghost" }, { "corpse", "A Walking Corpse" }, { "monk", "The Monk" },
	{ "rival", "Your Rival" }, { "champion", "The Champion" }, { "pirate", "A River Pirate" }, { "mercenar", "A Mercenary" }, { "slaver", "The Slaver" },
}
local STRANGER = { "A Hard-Faced Cultivator", "A Stranger With a Sword", "A Scarred Wanderer", "A Masked Fighter", "A Man Who Won't Give His Name", "A Woman in Grey" }
function F.foeName(step, c)
	local t = (tostring(c.title or "") .. " " .. tostring(c.desc or "")):lower()
	for _, r in ipairs(ROLEWORD) do if t:find(r[1], 1, true) then return r[2] end end
	return STRANGER[hash(tostring(step.id) .. tostring(c.title)) % #STRANGER + 1]
end
function F.foe(G, step, c)          -- who you would be fighting, and how strong they really are
	local f = c.fight or {}
	local name = f.name or (type(c.npc) == "table" and NPCNAME[c.npc.id]) or step.npcName or F.foeName(step, c)
	local me = G.majorRealm or 0
	local h = hash(tostring(step.id) .. tostring(c.title))
	local blob = tostring(c.title) .. " " .. tostring(c.desc or "") .. " " .. tostring(f.name or "")
	local off = f.realm or strength(blob)
	local myst = mystery(f.name or c.title)
	if off == nil and myst then          -- some quiet old people are the strongest thing on the mountain
		local r = hash(tostring(name) .. tostring((G.world and G.world.seed) or 7)) % 20
		off = (r < 7 and 5) or (r < 10 and 3) or (r < 12 and 0) or -3
	end
	off = off or ((h % 3) - 1)
	if not f.realm and not myst then off += ((h // 11) % 3) - 1 end          -- nobody is exactly what their title says
	local r = math.max(0, me + off)
	return { name = name, realm = r, stage = (h // 7) % 9 + 1, myst = myst, gap = r - me }
end
function F.realmName(r)
	local cx = ctx(); local R = cx and cx.MAJOR_REALMS
	return (R and R[r + 1] and R[r + 1].name) or ("Realm " .. (r + 1))
end
local CLUE = {
	far = { "The air around them is heavy, the way it is before a storm.", "Your instincts are screaming at you to run.", "Insects have gone silent for a hundred paces around them.", "They haven't even looked at you yet, and your knees want to bend." },
	above = { "They stand like someone who has done this many times.", "There is no wasted movement in anything they do.", "Their weapon is old, well kept, and has been used.", "They are watching your feet, not your hands. That is a bad sign." },
	even = { "You can't tell who would win. Neither can they.", "They look about as nervous as you feel.", "Their breathing is steady. So is yours. For now." },
	below = { "Their stance is wrong, and they don't know it.", "Their hands are shaking, just slightly.", "They keep glancing at the way out." },
	myst = { "They look frail. The birds nearby have stopped singing.", "Nothing about them should frighten you. Something does.", "They don't look worried. People who should be worried usually look worried.", "Their eyes are old and calm and very, very patient." },
}
function F.fightLine(G, step, c)
	local f = F.foe(G, step, c)
	local h = hash(tostring(f.name))
	local set = f.myst and CLUE.myst or (f.gap >= 3 and CLUE.far) or (f.gap >= 1 and CLUE.above) or (f.gap <= -1 and CLUE.below) or CLUE.even
	return ("STARTS A FIGHT:  %s.  %s"):format(f.name, set[h % #set + 1])
end
F.CLUE = CLUE
-- part 57: HARD. You went to war, and you lost. This life is over; the story begins again
function F.dieInWar(S, who, what)
	local cx = ctx()
	S.addLog("You lost " .. tostring(what or "the war") .. ", and your life with it.")
	pcall(function() require(RS.XianPanels).toast("YOU DIED.  " .. tostring(who) .. " took " .. tostring(what or "the war") .. ". Your story begins again.", Color3.fromRGB(255, 90, 80), 10) end)
	task.defer(function() if F.onWarDeath then F.onWarDeath() elseif cx and cx.arcTestDeath then cx.arcTestDeath() end end)
end
-- opens the battle; after(true) runs the choice when you win. Returns false if the battle screen is not available.
function F.fight(S, step, c, after)
	local cx = ctx(); if not cx or not cx.tabPanels then return false end
	local G = S.G
	if c.wound then          -- part 54: an old wound is fought as an old wound
		local W = require(RS:WaitForChild("XianWounds"))
		if type(G.flags.trauma) == "table" and G.flags.trauma[c.wound] then return W.fight(S, c.wound, function() after() end) end
		return false
	end
	local ok, err = pcall(function()
		local P, Core, B, XC = require(RS.XianPanels), require(RS.XianCore), require(RS.XianBattle), require(RS.XianCombat)
		local f = F.foe(G, step, c)
		local diff = math.clamp(1 + 0.4 * (f.realm - (G.majorRealm or 0)), 0.5, 2.5)          -- XianBattle adds HARD's half on top
		local atk = math.max(5, XC.getPlayerAtk(G))
		local hp = math.floor(atk * 6 * diff)
		local npc = { name = f.name, maxHp = hp, currentHp = hp, atk = math.max(1, math.floor((G.hpMax or 50) * 0.11 * diff)) }
		local real = F.realmName(f.realm) .. " stage " .. f.stage
		B.open(cx, P, Core, { mission = true, id = "story_fight", name = "Fight:  " .. f.name .. "  (strength unknown)",
			onWin = function() task.defer(function() after() end); return { "You win. They were " .. real .. ". What happens next is up to you." } end,
			onLose = function()
				local hard = F.hard(G)
				if hard and type(c.fight) == "table" and c.fight.fatal then F.dieInWar(S, f.name, c.fight.what); return "You do not get up. This life ends here." end          -- part 57
				if hard then
					local st = math.floor((G.spiritStones or 0) * 0.2); G.spiritStones = math.max(0, (G.spiritStones or 0) - st); G.qi = math.floor((G.qi or 0) * 0.8)
					S.addLog("They take " .. Core.fmt(st) .. " Spirit Stones off you, and a fifth of your Qi goes with them. That road is closed.")
					pcall(function() local X = require(RS.XianStoryX); X.spend(G, step.id, c.title); task.defer(X.render, S) end)
				end
				local out = hard and "They leave you where you fell, and take what they like." or nil
				S.addLog(f.name .. " beat you. They were " .. real .. ". You get away with your life, and the choice stays unmade."); pcall(function() require(RS.XianSoul).trauma(G, "defeat", "the day " .. f.name .. " beat you", { name = f.name, realm = f.realm }) end); pcall(S.saveG); return out end }, npc)
	end)
	if not ok then warn("XianFate.fight: " .. tostring(err)) end
	return ok
end
local function installKills(STEPS)
	local n = 0
	for _, st in pairs(STEPS) do
		if type(st) == "table" and type(st.choices) == "table" and st.location ~= "void" and st.location ~= "real_world" then
			for _, c in ipairs(st.choices) do if type(c) == "table" and not c.fight and isKill(c) then c.fight = {}; n += 1 end end
		end
	end
	return n
end

-- ══════════════════════════════════════════════ 3. key people come back in other roles
local CAMEO = {
	{ "pebble", "A Stone on the Table", "tavern", [[A tea house at a crossroads, too loud and too warm. Someone sets a small stone down on your table and sits opposite you without asking.

Pebble. Older, harder, in a courier's plain coat with a sect seal sewn inside the collar where only the right people would look. "Don't say my name," they say quietly. "I'm carrying something to someone, and three people in this room want it."

They don't need a master any more. They might, it turns out, need a friend.]],
		{ { "Watch their back until the job's done", "Two hours. Three people who change their minds.", 6, { fx = { insight = 3 }, flag = "cameo_pebble_friend" } },
		  { "Buy them a meal and ask nothing", "They eat like someone who's learned not to count on the next one.", 4, { fx = { hp = 1 }, flag = "cameo_pebble_friend" } },
		  { "Ask what the package is worth", "They look at you the way they looked at your hands, once.", -3, { fx = { stones = 1 } } } } },
	{ "huo", "Old Huo's Stall", "town", [[A night market, and a stall that smells of burned sugar and something stronger. The old man behind it has a scarred hand and a furnace no bigger than a teapot.

Old Huo doesn't make pills for cultivators any more. He makes sweets for children, with a pinch of Qi in each, and he is happier than you have ever seen him. "You again," he says, as if it has been a week. "Sit. Try this. Tell me it's not the best thing you've ever eaten."]],
		{ { "Tell him it is, and mean it", "It is. Annoyingly.", 5, { fx = { qi = 0.1 }, flag = "cameo_huo_friend" } },
		  { "Help him at the stall for a night", "You are terrible at it. He laughs the whole time.", 6, { fx = { herbs = 2 }, flag = "cameo_huo_friend" } },
		  { "Ask for one real recipe, for old times", "He gives you one. It's for toffee.", 0, { fx = { insight = 2 } } } } },
	{ "lan", "The Sword in the Corner", "road", [[A ferry crossing in the rain. A woman in a borrowed coat sits in the stern with a long bundle across her knees and her hood pulled low.

Lan Qiu. She is not on the road you would have walked with her; she cleared her own name, alone, and the bundle is the sword they gave back to her. She is travelling now on a secret errand for a sect that once wanted her dead. "Small world," she says. "Sit. Nobody looks twice at two people out of the rain."]],
		{ { "Trade stories until the far bank", "Neither of you tells the whole truth. Both of you laugh.", 5, { fx = { mastery = 3 }, flag = "cameo_lan_friend" } },
		  { "Offer to help with her errand", "She thinks about it. 'Next time,' she says. She means it.", 4, { fx = { insight = 2 }, flag = "cameo_lan_friend" } },
		  { "Ask who wants her dead now", "'Fewer people,' she says. 'Not none.'", 1, { fx = { insight = 2 } } } } },
	{ "zhou", "A Rich Man's Errand", "town_market", [[A teahouse with silk on the walls. At the best table, a man in deliberately plain clothes is pretending to read a ledger while watching the door.

Zhou the Third. He runs his family's house now, and he is here in disguise on an errand his brothers must never hear about. He sees you and his face does something complicated. "Sit," he says. "If anyone asks, you're my cousin from the country."]],
		{ { "Play the country cousin, badly", "He nearly chokes on his tea. It's the best cover he's ever had.", 5, { fx = { stones = 2 }, flag = "cameo_zhou_friend" } },
		  { "Ask what he's really doing here", "He tells you. You're both surprised he did.", 3, { fx = { insight = 3 }, flag = "cameo_zhou_friend" } },
		  { "Charge him for your silence", "He pays. He also remembers.", -6, { fx = { stones = 3 } } } } },
	{ "monk", "The Blind Man at the Well", "temple", [[A village well, at dusk. A monk with bound eyes is drawing water for an old woman who can't lift the bucket any more.

Brother Nothing. He has left his temple; whatever he was keeping sealed, he gave to someone else to keep. Now he walks village to village fixing roofs and asking children to describe the sky. "Ah," he says, without turning round. "You. Tell me what colour it is tonight."]],
		{ { "Describe the sky, carefully", "He listens like it matters. Maybe it does.", 6, { fx = { insight = 4 }, flag = "cameo_monk_friend" } },
		  { "Carry the bucket for him", "He lets you. That's the gift.", 4, { fx = { hp = 1 }, flag = "cameo_monk_friend" } },
		  { "Ask what he gave away", "'Something heavy,' he says. 'You're carrying something too.'", 2, { fx = { qi = 0.1 } } } } },
	{ "ash", "Grey at the Edge of the Fair", "town", [[A harvest fair, lanterns and noise. At the edge of it, a woman in grey sits on a cart while a crowd of children she doesn't seem to be watching very carefully runs wild.

Ash-Mother. She isn't hiding them any more. She runs an orphanage two valleys over, openly, with a sign. The demonic cultivation is still there in her eyes, banked low, like a fire somebody decided to cook on instead of burn down a house with. "Don't look so surprised," she says. "People change. You did."]],
		{ { "Win the children a prize at the stalls", "Seven prizes. They are very demanding.", 6, { fx = { insight = 2 }, flag = "cameo_ash_friend" } },
		  { "Leave a donation for the orphanage", "She takes it without thanks. The children say it for her.", 5, { fx = { stones = -0.5 }, flag = "cameo_ash_friend" } },
		  { "Ask whether she still feeds on fear", "'Only on yours,' she says, and laughs.", -1, { fx = { qi = 0.1 } } } } },
}
local TURNED = { refused = true, sold = true, sent = true, temple = true, swindled = true }
local function installCameos(STEPS, A)
	for _, cm in ipairs(CAMEO) do
		local id = cm[1]
		local ch = {}
		for _, x in ipairs(cm[5]) do table.insert(ch, { x[1], x[2], x[3], "end", x[4] }) end
		build(STEPS, A, { id = "cameo_" .. id, title = NPCNAME[id] .. ", Elsewhere", loc = cm[3], prio = 1,
			test = function(G)
				local n = G.npcs and G.npcs[id]
				if not n or n.dead or not n.met then return false end
				if not (TURNED[n.set or ""] or (n.stage or 1) >= 99) then return false end
				return (G.majorRealm or 0) >= 2 and math.random() < 0.2          -- rare
			end,
			nodes = { { "1", cm[2], cm[4], choices = ch } } })
	end
end

-- ══════════════════════════════════════════════ 4. sects by alignment
F.SECT_ALIGN = {
	blood_devil = "evil", void_abyss = "neutral", slaughter_dao = "evil", devil_emperor = "evil", chaos_devil = "neutral", penitent_flame = "good",
	iron_fang = "neutral", wild_hunt = "evil", primal_roar = "neutral", ancient_beast = "evil", heaven_beast = "good",
	jade_heart = "good", heavenly_dao = "good", seven_stars = "neutral", mortal_saint = "good", iron_will = "neutral", hollow_crown = "evil",
	void_array = "neutral", heaven_seal = "evil", grand_array = "neutral", dao_formation = "neutral", sky_pillar = "good",
	fate_loom = "neutral", soul_tapestry = "evil", void_weaver = "evil", heaven_needle = "good", eternal_thread = "neutral",
}
F.NEW_SECTS = {
	{ id = "penitent_flame", name = "Penitent Flame Sect", path = "demon", icon = "悔焰", lock = false,
	  desc = "Demons who hold the hunger down. Qi x1.30, karma +0.5 per cultivate, Spirit Stone gain +10%.",
	  buffs = { "Qi x1.30", "Karma +0.5 per cultivate", "Spirit Stone +10%" }, debuffs = { "ATK -5%" },
	  qiMult = 1.30, karmaGain = 0.5, ssGainMult = 1.10, atkBoost = -0.05, rankMult = { 1.0, 1.3, 1.8, 2.4, 3.4 } },
	{ id = "hollow_crown", name = "Hollow Crown Sect", path = "human", icon = "空冠", lock = false,
	  desc = "Rule by any means. Qi x1.45, ATK +15%, karma -1 per cultivate.",
	  buffs = { "Qi x1.45", "ATK +15%" }, debuffs = { "Karma -1 per cultivate" },
	  qiMult = 1.45, atkBoost = 0.15, karmaDrain = 1, rankMult = { 1.0, 1.4, 1.9, 2.6, 3.8 } },
}
local LIMIT = { good = { join = function(a) return a >= 0 end, expel = function(a) return a <= -2 end, hunt = function(a) return a <= -4 end, need = "Neutral or better" },
	evil = { join = function(a) return a <= 0 end, expel = function(a) return a >= 2 end, hunt = function(a) return a >= 4 end, need = "Neutral or darker" },
	neutral = { join = function(a) return math.abs(a) <= 3 end, expel = function(a) return math.abs(a) >= 4 end, hunt = function(a) return math.abs(a) >= 6 end, need = "close to the middle road" } }
F.LIMIT = LIMIT
function F.sectTag(id) return F.SECT_ALIGN[id or ""] or "neutral" end
local wrapped = false
function F.installSects()
	local cx = ctx()
	local D = (cx and cx.XianData) or select(2, pcall(function() return require(RS.XianData) end))
	if type(D) == "table" and type(D.SECTS) == "table" then
		local have = {}; for _, s in ipairs(D.SECTS) do have[s.id] = true end
		for _, s in ipairs(F.NEW_SECTS) do if not have[s.id] then table.insert(D.SECTS, table.clone(s)) end end
		for _, s in ipairs(D.SECTS) do local t = F.sectTag(s.id); s.alignTag = (t == "good" and "Righteous sect" or t == "evil" and "Unorthodox sect" or "Neutral sect"); s.alignKind = t end
	end
	local Sy = cx and cx.XianSystems
	if Sy and Sy.canJoinSect and not wrapped then
		wrapped = true
		local old = Sy.canJoinSect
		Sy.canJoinSect = function(G, sect)
			if G.flags and G.flags["expelled_" .. tostring(sect.id)] then return false, "They expelled you. They remember." end
			local Core = require(RS.XianCore)
			local a, t = Core.align(G.karma).rank, F.sectTag(sect.id)
			if not LIMIT[t].join(a) then return false, "Needs alignment " .. LIMIT[t].need end
			return old(G, sect)
		end
	end
end
-- runs every couple of seconds: drift too far and the sect throws you out; much too far and it hunts you
function F.sectTick(G, cx)
	pcall(F.installSects)
	if not G or not G.sect or not G.sect.id or G.sect.name == "None" then return end
	local Core = require(RS.XianCore)
	local a, t = Core.align(G.karma).rank, F.sectTag(G.sect.id)
	local L = LIMIT[t]
	if not L.expel(a) then return end
	local id, name = G.sect.id, G.sect.name
	G.flags = G.flags or {}
	G.flags["expelled_" .. id] = true
	G.sect = { name = "None", rank = 1, xp = 0, rankMultiplier = 1 }; G.sectDuties, G.sectMissions = nil, nil; G.sectLeaveAt = os.time() + 1800
	local hunted = L.hunt(a)
	if hunted then G.flags.huntedBy = id; G.flags.huntedName = name; G.flags["hunt_done_" .. id] = nil end
	local P = require(RS.XianPanels)
	local msg = hunted and ("The " .. name .. " has cast you out, and sent its elders after you.") or ("The " .. name .. " has expelled you. Your alignment no longer fits it.")
	pcall(P.toast, msg, Color3.fromRGB(235, 95, 90), 6)
	if cx then pcall(cx.addLog, msg); pcall(cx.recalcMult); pcall(cx.updateSidebar); pcall(cx.saveG) end
end
local function installHunt(STEPS, A)
	build(STEPS, A, { id = "fate_hunt", title = "Hunted", loc = "road", prio = 6,
		test = function(G) local h = G.flags and G.flags.huntedBy; return h ~= nil and not G.flags["hunt_done_" .. h] end,
		nodes = {
			{ "1", "They Found You", [[Three figures on the road ahead, in robes you used to wear. They don't hurry. They don't need to.

"You know why we're here," says the eldest. "The sect does not forget the ones who shamed it. You can come quietly and kneel at the gate for a hundred days. Or you can not."]],
				choices = {
					{ "Fight them", "You were taught by these people. You remember their openings.", -4, "won", { fight = { name = "Sect elders", realm = 1 } } },
					{ "Run, and keep running", "They will find you again. They always do.", 0, "ran" },
					{ "Pay them to report you dead", "Every sect has a price. Theirs is high.", -2, "end", { fx = { stones = -3, flag = "hunt_paid" } } },
					{ "Kneel at the gate for a hundred days", "Your knees will never forgive you. The sect might.", 8, "end", { fx = { insight = 4, flag = "hunt_knelt" } } } } },
			{ "won", "Robes in the Dust", "The elders lie on the road. The sect will hear of it, and decide that you are not worth any more elders. For now.", quiet = true,
				choices = { { "Walk on", "Lighter, and heavier.", 0, "end", { fx = { mastery = 5, flag = "hunt_won" } } } } },
			{ "ran", "Still Running", "You lose them in the hills. For a while. Somewhere behind you, they are still walking.", quiet = true,
				choices = { { "Keep moving", "Always moving.", 0, "end" } } },
		} })
	-- a finished hunt closes it for good; running reopens it later
	for _, k in ipairs({ "fate_hunt_won", "fate_hunt_1" }) do
		local s = STEPS[k]; if s then for _, c in ipairs(s.choices) do if c.leadsTo == "__return" then c.huntEnds = true end end end
	end
	local r = STEPS.fate_hunt_ran; if r then for _, c in ipairs(r.choices) do c.reopen = "fate_hunt" end end
end
function F.afterChoice(G, step, c)
	if c.huntEnds and G.flags.huntedBy then G.flags["hunt_done_" .. G.flags.huntedBy] = true end
	if c.reopen and G.arcSeen then G.arcSeen[c.reopen] = nil end
end

-- ══════════════════════════════════════════════ 5. constitutions come from the story
F.DEATH = { Common = 0.03, Uncommon = 0.05, Rare = 0.09, Epic = 0.15, Legendary = 0.24, Mythic = 0.34, Divine = 0.45 }
function F.deathChance(G, rarity, prep)
	local p = (F.DEATH[rarity] or 0.1) * 0.88 ^ (G.majorRealm or 0)
	if prep then p *= 0.7 end
	if F.hard(G) then p *= 1.75 end
	return math.clamp(p, 0.01, 0.9)
end
local NEWCON = { "dragon_bone", "Dragon Bone Body", "Legendary", "龍", "Your bones remember being enormous.", "Fuse a dragon's marrow in the Graveyard", { atk = 0.35, hp = 0.35, qi = 0.25 } }
local RARITY_WORD = { Common = "a hard road", Uncommon = "a long road", Rare = "a road few walk", Epic = "a road that kills", Legendary = "a road out of legend", Mythic = "a road out of myth", Divine = "a road the heavens guard" }
-- part 63: more ways to be told, to begin and to come out of it, so that two trials in one life never read the same. They're dealt in order: your first trial gets the first, and so on
-- MORE_ASK takes how, name, line, rarity; MORE_SIT the name; WON the name and the line
local MORE_ASK = {
	"You fall asleep in somebody's hayloft, and dream about a queue. When you get to the front of it there's a clerk.\n\n\"%s,\" says the clerk, and stamps something. \"You're entitled to %s. '%s' It's %s. Sign here if you've understood.\" You say that you haven't. \"Nobody has,\" says the clerk.\n\nYou wake up with ink on your thumb. You know the way, as you'd know the way to your own kitchen.",
	"There's a stone by the road with writing on it. You must have walked past a hundred of them. This one's still wet.\n\n\"To whoever it is,\" it says. \"%s. Good. Then %s is yours to try for. '%s' It is %s. I didn't manage it, but I did like the walk.\"\n\nThere's an arrow underneath. Whoever cut it had to have three goes at the point.",
	"A tortoise is sitting in the middle of the path. You go round it. A bit further on it's there again.\n\n\"%s,\" says the tortoise, when you've done this four times. \"I've got a message, and I've come a long way with it, so don't be clever. %s. '%s' It is %s. That's the message.\"\n\nIt turns round, which takes a while. You're to follow it, it seems. You get there before it does.",
	"The doctor holds your wrist for much longer than he needs to. He gets a book down. He blows on it.\n\n\"%s,\" he reads, and looks at you over the top. \"Well, that would do it. Your pulse has got a second one behind it. It wants to be %s. '%s' I should tell you that it's %s.\"\n\nHe writes down an address, where another man would have written down a medicine.",
}
local MORE_SIT = {
	"It's a bath. It's an ordinary stone bath, out on a hillside, and it's full of something that isn't water and isn't quite light.\n\nThere's a stool to put your clothes on. If you come up again, you'll come up as %s. The stool has been worn quite smooth, and you try to work out whether that's a good sign.",
	"You had been told to bring nothing, so you've brought nothing, and now you don't know what to do with your hands.\n\nThe floor of the cave's as warm as a stove. You lie down on it. That's all there is to it, for you. The rest will be done by %s, coming up through the rock, to see if you'll fit.",
	"There's somebody here already. She's sitting with her back to you, very straight, and it's a while before you see that she's made of salt.\n\n\"Don't mind her,\" you tell yourself, out loud. You sit down next to her. She nearly had it: there's a look on her face like somebody about to sneeze. It's called %s. You shut your eyes.",
	"It's just a tree. You put your back against it, as you've been told to, and you wait to feel foolish.\n\nThen the tree leans back.\n\nIt has done this before. It's going to push, and you're going to let it, and either there'll be %s standing here in the morning or there'll be a slightly taller tree.",
}
local WON = {
	"It hurts in a way that has no edges. Then it stops, and you are different all the way through.\n\n%s: '%s'",
	"There's a moment, about halfway, when you could still say no. It's very polite about it. It waits.\n\nYou get up in the morning, and your shadow's a beat behind you, catching up.\n\n%s: '%s'",
	"You scream for a bit. Then you've finished screaming, and it's still going on, so you start to hum. You're on the third verse when you notice that you've stopped hurting.\n\n%s: '%s'",
	"It takes you to pieces, and it's careful. It lays you out in order. You see that there's a bit left over at the end, and it looks at it, and throws it away.\n\nYou never do find out what that was. You don't miss it.\n\n%s: '%s'",
	"Something in your chest goes *click*, like a door that's been painted shut for years.\n\nThat's all. You'd braced yourself for so much more that you fall over.\n\n%s: '%s'",
	"You die, you think. It isn't for long. You're only just getting used to it when somebody breathes in, and it's you.\n\nThe air tastes of tin and apples.\n\n%s: '%s'",
	"It asks you one question, over and over, all night, and it isn't in words. Towards dawn you understand that you've been answering it. You've been answering it by staying.\n\n%s: '%s'",
	"You come out on your hands and knees. There's a beetle on the path. You can hear its feet.\n\nYou stay down there with it for a while, getting used to how much of everything there is.\n\n%s: '%s'",
}
local DEAD = {
	"The change starts, and then it stops halfway, and you understand very clearly that it is not going to finish.\n\nWhite.\n\n\"Not that one,\" Xian says gently. \"Not yet.\" And sends you back, with something broken that does not quite heal.",
	"It's going well. It's going so well that you think about what you'll tell people, and that's when you feel it change its mind.\n\nWhite.\n\nXian's sitting on the floor, next to you, which is new. \"It wasn't anything that you did,\" they say. You both know that this isn't quite true. You go back with a piece of you still missing.",
	"You run out. It's as simple as that. You had a certain amount, and it needed a bit more.\n\nWhite.\n\n\"You were very close,\" says Xian. \"I don't suppose that helps.\" It doesn't. You wake with a pain in a place where you're nearly sure that you haven't got a place.",
	"You hold on. You were told not to, and at the very worst moment you hold on, with both hands, to the person that you were.\n\nWhite.\n\n\"I'd have done the same,\" says Xian, after a time. They put you back as well as they can. It isn't perfect. One of your hands stays cold.",
}
local function dealt(G, aid)          -- how many other trials have come to you in this life
	local n = (tonumber(G.reincarnations) or 0) * 3
	for k in pairs(type(G.arcSeen) == "table" and G.arcSeen or {}) do if k ~= aid and tostring(k):sub(1, 3) == "cx_" then n += 1 end end
	return n
end
local function trial(STEPS, A, c, oldTest)
	local id, name, rar, line, how = c[1], c[2], c[3], c[5], c[6]
	local ASK, SIT, LATER          -- filled in below, once the pages exist
	local function deal(G)
		if not ASK then return end
		local n = dealt(G, "cx_" .. id)
		local function put(k, t) local s = STEPS["cx_" .. id .. k]; if s and t then s.logText = t end end
		local a, b = n % 8 + 1, n % 4 + 1
		put("_1", (ASK[a] or MORE_ASK[a - 4]):format(how, name, line, RARITY_WORD[rar] or "a hard road")); put("_2", (SIT[a] or MORE_SIT[a - 4]):format(name)); put("_won", WON[a]:format(name, line)); put("_dead", DEAD[b]); put("_later", LATER[b])
	end
	local aid = "cx_" .. id
	local roll = aid .. "_roll"
	local function pct(G) return math.floor(F.deathChance(G, rar, G.flags and G.flags[aid .. "_prep"]) * 100 + 0.5) end
	build(STEPS, A, { id = aid, title = "Trial: " .. name, loc = "cave", prio = 2,
		need = function(G) if G.flags and G.flags["con_" .. id] then return false end local ok, v = pcall(oldTest, G); if ok and v == true then deal(G); return true end return false end,
		test = function(G) if G.flags and G.flags["con_" .. id] then return false end local ok, v = pcall(oldTest, G); if ok and v == true then deal(G); return true end return false end,
		nodes = {
			{ "1", "A Body Calls", ((function(t) ASK = t; return t end)({ "A wandering elder stops you on the road and looks at you the way a smith looks at good iron.\n\n\"You have done it,\" they say. \"%s. Most never do. The body that follows is called %s: '%s' It is %s. Some who try it die.\"\n\nThey draw you a map on the back of your hand, in ink that will not wash off.",
				"There's a letter for you at the inn. Nobody saw who left it.\n\n\"%s,\" it begins, without a good morning. \"We keep a list of the people who have. It's short. What comes next is called %s. '%s' It is %s, and we would be lying if we said that they all came back.\"\n\nThere's a map on the other side. It's been drawn by somebody who had to stop and rest in the middle.",
				"The old woman who sells you your dumplings doesn't let go of the bowl.\n\n\"%s,\" she says. \"Don't look at me like that. It shows, in the wrists.\" She has got a scar that goes all the way up her arm and in at the collar. \"There's a body that goes with it. They call it %s. '%s' It is %s. I got halfway.\"\n\nShe tells you where to go. She won't take your money.",
				"You're being followed by a boy with a lantern, in the middle of the day. When you turn round, he bows.\n\n\"My master's too old to walk,\" he says, and shuts his eyes to remember it properly. \"%s. So you may be told. It is called %s. '%s' It is %s. If you die of it my master is very sorry.\"\n\nHe gives you the lantern. The way to the place is painted on the paper, and you can only read it when it's lit." })[(function() local h = 0; for i = 1, #id do h += id:byte(i) * i end; return h end)() % 4 + 1]):format(how, name, line, RARITY_WORD[rar] or "a hard road"),
				choices = {
					{ "Go to the trial now", "Before you lose your nerve.", 0, "2" },
					{ "Prepare for a season first", "Fewer people die who come ready.", 2, "2", { fx = { insight = 2, flag = aid .. "_prep" } } },
					{ "Not yet", "The map will still be there.", 0, "later" } } },
			{ "2", "The Trial of " .. name, ((function(t) SIT = t; return t end)({ "The place on the map is real. It always is.\n\nWhat waits there is simple to describe and hard to survive: you open yourself, and either your body becomes %s, or it doesn't, and you die. The elder's last words follow you in: \"Stronger cultivators live more often. That is all the advice there is.\"",
				"It's further than it looked, and smaller. You'd walk past it if you weren't looking: a flat stone, and a hollow in the stone, the size of somebody sitting down.\n\nYou're to sit in it and stop holding yourself together. If it goes well, you'll get up again as %s. A good many people have sat here. The hollow's quite deep.",
				"Somebody keeps the place swept. There's a broom, and a jug of water with a cloth over it, and a row of shoes along the wall. Some of the shoes are very old.\n\nYou take yours off, and put them at the end. It's called %s, what you came for. It'll come in when you let it, and then it will either have you or it won't.",
				"You had thought that there would be a door. There's only a place where the birds stop.\n\nYou go in under the quiet, and stand there. You can feel it looking you over, for the join, for somewhere to start. All that you have to do is let it. By the evening there'll be %s, or there'll be a pair of boots." })[(function() local h = 0; for i = 1, #id do h += id:byte(i) * i end; return h end)() % 4 + 1]):format(name),
				route = function(G)
					deal(G)
					local s = STEPS[aid .. "_2"]
					if s and s.choices[1] then s.choices[1].title = ("Begin the trial  (death chance %d%%)"):format(pct(G)) end
					return nil
				end,
				choices = {
					{ "Begin the trial", "No going back from here.", 0, "roll", { major = true } },
					{ "Turn back", "Alive is also a kind of strength.", 0, "later" } } },
			{ "roll", "The Trial", "...", quiet = true, choices = {}, route = function(G)
				local p = F.deathChance(G, rar, G.flags and G.flags[aid .. "_prep"])
				return math.random() < p and (aid .. "_dead") or (aid .. "_won")
			end },
			{ "won", name, WON[1]:format(name, line), quiet = true, fx = { flag = "con_" .. id },
				choices = { { "Walk out changed", "Your body is yours, and more.", 0, "end" } } },
			{ "dead", "BAD ENDING: The Body Refused You", DEAD[1], quiet = true, bad = true,
				fx = { story = -0.01, karma = -2, flag = aid .. "_died" },
				choices = { { "Wake on the road", "Xian sends you back. Something stays broken.", 0, "end", { flag = "died_once" } } } },
			{ "later", "Not Yet", (function(t) LATER = t; return t end)({ "You fold the map and put it away. The ink on your hand itches when you are strong enough to come back.", "Not today. You say it out loud, so as to have heard somebody say it.\n\nThe way there doesn't go anywhere. It only stops being the way that you're walking.", "You get as far as putting one foot over the line, and then you think about soup. You decide that it's a sign.\n\nIt'll be here. Things like this are very good at waiting.", "You turn round. You'd thought that you'd feel like a coward. What you feel is your own two knees, both of them, working.\n\nYou'll come back when you'd miss them less." })[(function() local h = 0; for i = 1, #id do h += id:byte(i) * i end; return h end)() % 4 + 1], quiet = true,
				choices = { { "Walk on", "It will wait.", 0, "end" } } },
		} })
	for _, k in ipairs({ "_later", "_dead" }) do local s = STEPS[aid .. k]; if s then for _, ch in ipairs(s.choices) do ch.reopen = aid end end end          -- you can come back to it
end
local function installDragon(STEPS, A)
	local aid = "fx_dragon"
	local function pct(G) return math.floor(F.deathChance(G, "Legendary", G.flags and G.flags.dragon_prep) * 100 + 0.5) end
	build(STEPS, A, { id = aid, title = "The Dragon Graveyard", loc = "ruin", prio = 5,
		test = function(G) return (G.majorRealm or 0) >= 3 and not (G.flags and G.flags.con_dragon_bone) end,
		need = function(G) return (G.majorRealm or 0) >= 3 and not (G.flags and G.flags.con_dragon_bone) end,
		nodes = {
			{ "1", "The Graveyard Opens", [[Once a century the sky over the northern wastes tears like wet paper, and behind it is a valley of bones.

Every cultivator within a thousand li comes. Sect disciples in matching robes, rogue cultivators with too many scars, old monsters who have been waiting ninety-nine years for this one week. The rumour is always the same: somewhere in the Graveyard, the marrow of a true dragon is still warm, and whoever fuses with it will never be human-sized again.

The tear will close in seven days. Anyone still inside stays inside.]],
				choices = {
					{ "Go in alone", "Fewer people to betray you.", 0, "2" },
					{ "Join a party of rogue cultivators", "Strength in numbers, until there isn't.", 0, "2", { flag = "dragon_party" } },
					{ "Sell your way in to the rich", "A sect heir will pay a fortune for a guide.", -2, "2", { fx = { stones = 2 } } },
					{ "Stay out. Let the fools die.", "You watch the tear from a hilltop. It is very beautiful.", 0, "end", { fx = { insight = 2 } } } } },
			{ "2", "Bones the Size of Hills", [[Inside, the sky is the colour of old ivory. Ribs rise out of the ground like the pillars of a temple nobody built. Some of the bones are still humming.

Day two, and already the valley is full of fights. You pass a sect disciple sitting against a vertebra the size of a house, holding his side and a map. He sees you looking at the map.]],
				choices = {
					{ "Help him, and share the map", "He tells you where the marrow chamber is. He might even be telling the truth.", 8, "3", { fx = { insight = 2 } } },
					{ "Kill him and take the map", "He is in no state to stop you. Probably.", -16, "3", { fight = { name = "Wounded sect disciple", realm = 0 } } },
					{ "Climb the skull and look for yourself", "From the top you can see the whole valley, and the steam rising from one place.", 0, "3", { fx = { mastery = 3 } } },
					{ "Follow the scavengers who know the way", "They know. They also know you're following.", -2, "3" } } },
			{ "3", "The Marrow Chamber", [[Deep in the dragon's skull, where its brain would have been, there is a chamber of pale bone and in the middle of it a shard of marrow the length of your arm. It glows. It is warm. It is, quite clearly, alive in some way that has nothing to do with being alive.

Someone has to try it. The cultivators who tried before you are lying around the edges of the chamber, and none of them got up.]],
				route = function(G)
					local s = STEPS[aid .. "_3"]
					if s and s.choices[1] then s.choices[1].title = ("Fuse with the marrow now  (death chance %d%%)"):format(pct(G)) end
					return nil
				end,
				choices = {
					{ "Fuse with the marrow now", "Into the fire.", 0, "roll", { major = true } },
					{ "Carry it out and prepare first", "Slower. Safer. Others will want it.", 2, "4", { fx = { flag = "dragon_prep" } } },
					{ "Sell it to the highest bidder outside", "Dragon marrow buys a mountain.", -4, "end", { fx = { stones = 8 } } },
					{ "Give it to the dying disciple at the door", "He might live. He might become something.", 14, "end", { fx = { story = 0.01 } } } } },
			{ "4", "The Way Out", [[You wrap the shard in your outer robe and walk. It is heavy in a way that has nothing to do with weight.

On the last day, at the edge of the tear, a group of masked cultivators is waiting at the exit, checking everyone who leaves.]],
				route = function(G)
					local s = STEPS[aid .. "_4"]
					if s and s.choices[1] then s.choices[1].title = ("Fuse with it here, before they take it  (death chance %d%%)"):format(pct(G)) end
					return nil
				end,
				choices = {
					{ "Fuse with it here, before they take it", "Prepared enough. It will have to be.", 0, "roll", { major = true } },
					{ "Fight your way past them", "They wanted it badly. You want it more.", -6, "4b", { fight = { name = "Masked cultivators", realm = 1 } } },
					{ "Hand it over and walk free", "Alive, and poorer than you could have been.", 2, "end" } } },
			{ "4b", "Past the Masks", "They do not get up. The tear is closing behind you, and the shard is still warm under your robe.", quiet = true,
				choices = { { "Fuse with it, out here in the snow", "Now.", 0, "roll", { major = true } } } },
			{ "roll", "The Fusion", "...", quiet = true, choices = {}, route = function(G)
				local p = F.deathChance(G, "Legendary", G.flags and G.flags.dragon_prep)
				return math.random() < p and (aid .. "_dead") or (aid .. "_won")
			end },
			{ "won", "Dragon Bone Body", "The marrow goes into you like a river into the sea. Every bone you own cracks, all at once, and grows back longer, denser, older.\n\nWhen you stand up, the snow around you has melted in a circle. Your bones remember being enormous.", quiet = true, fx = { flag = "con_dragon_bone" },
				choices = { { "Walk out of the north", "Something that was a dragon walks with you.", 0, "end" } } },
			{ "dead", "BAD ENDING: Too Small for a Dragon", "The marrow goes into you, and keeps going, and you are not big enough for what it wants to be.\n\nWhite.\n\n\"A dragon,\" says Xian, a little impressed. \"Ambitious. Again, perhaps, when you are larger.\"", quiet = true, bad = true,
				fx = { story = -0.01, karma = -2, flag = "fx_dragon_died" },
				choices = { { "Wake on the road", "Xian sends you back. Something stays broken.", 0, "end", { flag = "died_once" } } } },
		} })
	local s = STEPS[aid .. "_dead"]; if s then for _, ch in ipairs(s.choices) do ch.reopen = aid end end
end
local function installBodies(STEPS, A)
	local ok, Life = pcall(function() return require(RS.XianLife) end)
	if not ok or type(Life) ~= "table" or not Life.CON then return 0 end
	if not Life.CONBY[NEWCON[1]] then
		local c = table.clone(NEWCON); c[8] = function(G) return G.flags and G.flags.con_dragon_bone == true end
		table.insert(Life.CON, c); Life.CONBY[c[1]] = c
	end
	local n = 0
	for _, c in ipairs(Life.CON) do
		if c[1] ~= NEWCON[1] then
			local old = c.oldTest or c[8]; c.oldTest = old
			local id = c[1]
			c[8] = function(G) return G.flags and G.flags["con_" .. id] == true end          -- only the story gives a body now
			trial(STEPS, A, c, old); n += 1
		end
	end
	installDragon(STEPS, A)
	return n
end

-- ══════════════════════════════════════════════ hand-written: Xian Addresses Your Nature (the fan the owner pointed at)
local REVEAL = {
	{ key = "ready", q = "'I understand. I am ready.'", flag = "xian_ready", karma = 0,
		{ "Ready Is a Big Word", [[Xian tilts its head, and the light tilts with it.

"Ready," it says, tasting the word. "The last one who told me that was ready for about a day and a half. Then she met a river with opinions."

It does not sound unkind. It sounds like someone who has watched a great many people step off a great many edges.

"Tell me what you think ready means."]],
			{ { "'It means I won't run.'", "A promise to yourself, said out loud.", 3, "ready2" }, { "'It means I don't know, and I'm going anyway.'", "Honest, at least.", 1, "ready2" }, { "'It means I'll take what I need.'", "Xian's light cools a shade.", -3, "ready2" }, { "'Actually, tell me about karma first.'", "Ready can wait.", 0, "karma1" } } },
		{ "The Edge of the White", [["Good," says Xian, whatever you said. "Then hear the only advice I give everyone, because everyone ignores it.

"The world below will offer you power many times, and most of those times the price will be written very small. Read the small writing. That is all."

The white thins under your feet like ice in spring.]],
			{ { "Step through", "Into the world.", 0, "enter_world" }, { "'Will you be watching?'", "\"Always. It is rude, I know.\"", 1, "enter_world" }, { "'Wait. What happens if I walk every path?'", "One more question.", 0, "hybrid1" } } } },
	{ key = "karma", q = "'Tell me more about karma.'", flag = "asked_karma", karma = 3,
		{ "Karma Is Resonance", [["Karma," says Xian, "is not a scale and I am not holding it."

It lifts a hand, and the white rings faintly, like a struck bowl.

"Everything you do strikes the world. The world rings back. Kindness rings sweetly and a long way. Cruelty rings loud and close. Cultivators who forget this go deaf, and then they wonder why heaven answers them in thunder."]],
			{ { "'Then I'll be kind.'", "\"Easy to say in a white room.\"", 3, "karma2" }, { "'Loud and close sounds useful.'", "Xian looks at you a long time.", -3, "karma2" }, { "'And if I do nothing at all?'", "\"Silence rings too.\"", 1, "karma2" } } },
		{ "What Rings Back", [["You will see it in small ways first," Xian says. "Doors that open. Doors that don't. A dog that likes you. Crows that do.

"Later you will see it in large ways. Sects will choose you or hunt you by it. Some paths will only open for the saintly, and some only for the damned.

"I don't mind which you are. I mind that you know."]],
			{ { "'I'll remember.'", "You won't. Not always.", 2, "enter_world" }, { "'Can I change what I am?'", "\"Every day. That is the whole point.\"", 2, "path1" }, { "Step into the world", "Enough talking.", 0, "enter_world" } } } },
	{ key = "path", q = "'Can I choose a different path than the one you see?'", flag = "challenged_path", karma = 2,
		{ "Tendencies, Not Destiny", [[Xian laughs, and it is the first time you have heard it laugh. It sounds like wind chimes in an empty house.

"You think I see a path and nail you to it? No. I see the way you lean. A tree leans toward the light, but a gardener with patience can grow it any shape at all."

"Are you the gardener?" you ask.

"You are," says Xian. "I just own the garden."]],
			{ { "'Then I'll lean where I choose.'", "Defiant, and fair.", 2, "path2" }, { "'What do you see me leaning toward?'", "It tells you, plainly.", 0, "path2" }, { "'What if I lean toward the dark?'", "\"Then lean carefully.\"", -2, "path2" } } },
		{ "The Gardener", [["Choose your road in the world, not here," Xian says. "Here is only talk. There, every choice will pull you a little toward demon, or beast, or human, or something between. You will feel it in your meridians before you see it in your face.

"And if you change your mind halfway?" It shrugs, a ripple through the white. "Then you will be interesting."]],
			{ { "Step into the world", "Lean.", 0, "enter_world" }, { "'Tell me about karma, then.'", "If choices pull, karma must be the rope.", 1, "karma1" }, { "'And all three paths at once?'", "Xian goes very still.", 0, "hybrid1" } } } },
	{ key = "hybrid", q = "'What happens if I walk all three paths?'", flag = "asked_hybrid", karma = 5,
		{ "That Has Happened Once", [[Xian is quiet for a long moment. The white around it dims, as if it is remembering something it would rather not.

"Once," it says. "A woman who wanted to be everything. Demon in her hunger, beast in her body, human in her heart. She climbed further than any of them alone.

"Then she climbed past the place where a self can hold together."]],
			{ { "'What happened to her?'", "You ask gently.", 2, "hybrid2" }, { "'Show me how she did it.'", "Xian's light flickers.", -2, "hybrid2" }, { "'I'll be more careful than she was.'", "\"She said that too.\"", 0, "hybrid2" } } },
		{ "What Was Left of Her", [["She is still out there," says Xian. "In pieces. A sect worships one of them. A mountain is another. Some nights I think the wind is a third.

"If you walk her road, you will meet her. Be kind to whatever you find. She was my friend."

The white begins to thin.]],
			{ { "'I will.'", "A promise you might keep.", 4, "enter_world" }, { "Say nothing, and step through", "Some promises are better not said.", 0, "enter_world" }, { "'Is that what you want from me?'", "\"I want you to be ready.\"", 1, "ready1" } } } },
}
local function installReveal(STEPS)
	local st = STEPS.xian_path_reveal
	if not st or type(st.choices) ~= "table" or st.revealWeb then return end
	local loc = st.location or "void"
	local ids = {}
	for _, r in ipairs(REVEAL) do ids[r.key .. "1"] = "xr_" .. r.key .. "_1"; ids[r.key .. "2"] = "xr_" .. r.key .. "_2" end
	for _, r in ipairs(REVEAL) do
		for n = 1, 2 do
			local node = r[n]
			local ch = {}
			for _, c in ipairs(node[3]) do
				local to = c[4]
				local dest = ids[to] or to
				table.insert(ch, { title = c[1], desc = c[2], karma = c[3], leadsTo = dest, hidden = dest:find("^xr_") and true or nil, gate = dest:find("^xr_") and function(G) return not (G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[dest]) end or nil })          -- part 38: a question Xian already answered is not offered again
			end
			local id = "xr_" .. r.key .. "_" .. n
			STEPS[id] = { id = id, title = node[1], logTitle = node[1], logText = node[2], desc = "Xian, in the white.", location = loc, loops = {}, noLoops = true, noInstants = true, bespoke = true, choices = ch, nextStep = "enter_world" }
		end
	end
	for _, c in ipairs(st.choices) do
		for _, r in ipairs(REVEAL) do if c.flag == r.flag then c.leadsTo = "xr_" .. r.key .. "_1" end end
	end
	st.revealWeb = true
end

-- ══════════════════════════════════════════════ the world hates you (HARD)
local function installHard(STEPS, A)
	local function hardTest(G) return F.hard(G) end
	build(STEPS, A, { id = "hard_inn", title = "The Innkeeper Has Heard of You", loc = "town", prio = 3, test = hardTest, nodes = {
		{ "1", "No Rooms", "\"No rooms,\" says the innkeeper, before you have said anything. Behind him, every key is on its hook. \"Not for you. I don't know why. I just know.\"\n\nThe whole street has gone quiet. People are finding reasons to be indoors.", choices = {
			{ "Sleep in the stable", "The horses don't mind you. Small mercies.", 0, "end", { fx = { hp = 1 } } },
			{ "Pay him triple", "He takes it, and still looks at you like weather.", 0, "end", { fx = { stones = -1 } } },
			{ "Make him find a room", "He finds one. Nobody in town will sell to you tomorrow.", -6, "end", { fx = { qi = 0.1 } } } } } } })
	build(STEPS, A, { id = "hard_rain", title = "Rain, Specifically", loc = "road", prio = 3, test = hardTest, nodes = {
		{ "1", "Rain, Specifically", "It rains. Only on you. Ten steps to the left the road is dry and dusty and a farmer is squinting at you over his cart.\n\nThe rain keeps pace when you walk. It waits when you stop. It is a very patient rain.", choices = {
			{ "Cultivate in it anyway", "Cold Qi is still Qi.", 0, "end", { fx = { qi = 0.08 } } },
			{ "Shout at the sky", "The sky rains harder. You feel better.", -1, "end", { fx = { insight = 1 } } },
			{ "Thank it for the company", "It stops, confused. For an hour.", 3, "end", { fx = { insight = 2 } } } } } } })
	build(STEPS, A, { id = "hard_price", title = "The Merchant's Price", loc = "town_market", prio = 3, test = hardTest, nodes = {
		{ "1", "Prices Go Up When You Walk In", "Every price in the market doubles as you pass. You watch a stallholder rub out a number and write a bigger one without looking up, like his hand did it by itself.", choices = {
			{ "Buy nothing", "You are getting good at nothing.", 0, "end" },
			{ "Pay what they ask", "Your purse weeps.", 1, "end", { fx = { stones = -1, herbs = 1 } } },
			{ "Take what you need and leave", "Nobody stops you. Everybody remembers.", -8, "end", { fx = { stones = 1 } } } } } } })
end

-- ══════════════════════════════════════════════ 6. no straight lines
local SIDE = { "Take the long way round", "Follow a stranger off the road", "Turn down the side street", "Leave the road for a day", "Chase a rumour sideways" }
local function exits(st)
	local d, n = {}, 0
	for _, c in ipairs(st.choices or {}) do if type(c) == "table" and c.leadsTo and c.leadsTo ~= "__return" and not d[c.leadsTo] then d[c.leadsTo] = true; n += 1 end end
	return n, d
end
function F.audit(STEPS)
	local single, total = 0, 0
	for id, st in pairs(STEPS) do
		if type(st) == "table" and st.location ~= "void" and st.location ~= "real_world" and not st.ending and not st.badEnding and not st.router and not st.route and type(st.choices) == "table" and #st.choices > 0 then
			total += 1; if exits(st) == 1 then single += 1 end
		end
	end
	return single, total
end
local function installWeb(STEPS)
	local roads = {}
	for id, st in pairs(STEPS) do if type(st) == "table" and (id:match("^sd_%a+$") or id:match("^sd_%a+_1$")) and st.side then table.insert(roads, id) end end
	table.sort(roads)
	if #roads == 0 then return 0 end
	local n = 0
	for id, st in pairs(STEPS) do
		if type(st) == "table" and not st.arcTitle and not st.side and not st.onlyWritten and not id:match("^a33_e[nx]") and st.location ~= "void" and st.location ~= "real_world" and not st.ending and not st.badEnding and not st.route and not st.crossroads and type(st.choices) == "table" and #st.choices > 0 then
			local k, d = exits(st)
			if k == 1 and not st.webbed then
				local dest = next(d)
				local h = hash(id)
				table.insert(st.choices, { title = SIDE[h % #SIDE + 1], desc = "A detour. The road will still be there when you get back.", karma = 0, leadsTo = roads[h % #roads + 1], ret = dest, side = true, recap = "You left the road for a while." })
				st.webbed = true; n += 1
			end
		end
	end
	return n
end

-- the checker (roadmap B2): chapters with one way on, fans whose choices all go to one place, and forks whose roads meet again within N chapters
local function dests(st)
	local d = {}
	for _, c in ipairs(st.choices or {}) do if type(c) == "table" and c.leadsTo and c.leadsTo ~= "__return" then d[c.leadsTo] = true end end
	return d
end
function F.check(STEPS, N)
	N = N or 3
	local out = { single = {}, fans = {}, rejoin = {}, byArc = {}, n = 0 }
	local function reach(start)
		local seen, frontier = { [start] = 0 }, { start }
		for depth = 1, N do
			local nxt = {}
			for _, id in ipairs(frontier) do local st = STEPS[id]; if type(st) == "table" then for to in pairs(dests(st)) do if seen[to] == nil then seen[to] = depth; table.insert(nxt, to) end end end end
			frontier = nxt
		end
		return seen
	end
	local function note(kind, id, st, extra)
		local a = st.arcTitle or (st.side and "side") or st.location or "?"
		out.byArc[a] = out.byArc[a] or { single = 0, fans = 0, rejoin = 0 }
		out.byArc[a][kind] += 1
		table.insert(out[kind], { id = id, t = st.title, arc = a, x = extra })
	end
	for id, st in pairs(STEPS) do
		if type(st) == "table" and type(st.choices) == "table" and #st.choices > 0 and not st.ending and not st.badEnding and not st.route and not st.router then
			out.n += 1
			local d, k = dests(st), 0
			for _ in pairs(d) do k += 1 end
			if k == 1 then
				note("single", id, st, #st.choices)
				if #st.choices >= 2 then note("fans", id, st, #st.choices) end
			elseif k >= 2 then
				local sets, ids = {}, {}
				for to in pairs(d) do table.insert(ids, to); sets[to] = reach(to) end
				local best          -- every road meets at one chapter, and the longest of them is shorter than N
				for node, d0 in pairs(sets[ids[1]]) do
					local worst = d0
					for i = 2, #ids do local di = sets[ids[i]][node]; if not di then worst = nil break end; if di > worst then worst = di end end
					if worst and (not best or worst < best) then best = worst end
				end
				if best and best < N then note("rejoin", id, st, best) end
			end
		end
	end
	return out
end
local function report(STEPS)
	local RunService = game:GetService("RunService")
	if not (RunService:IsClient() and RunService:IsStudio()) then return end          -- a dev check: Studio only
	local ok, r = pcall(F.check, STEPS, 2)
	if not ok then warn("XianFate.check: " .. tostring(r)); return end
	local arcs = {}
	for a, v in pairs(r.byArc) do table.insert(arcs, { a = a, s = v.single, f = v.fans, r = v.rejoin }) end
	table.sort(arcs, function(x, y) return (x.s + x.r) > (y.s + y.r) end)
	local function cap(t, n) local o = {}; for i = 1, math.min(n, #t) do o[i] = t[i] end; return o end
	local lp = game:GetService("Players").LocalPlayer
	if lp then lp:SetAttribute("FateCheck", game:GetService("HttpService"):JSONEncode({ stats = F.stats, n = r.n, single = #r.single, fans = #r.fans, rejoin = #r.rejoin, arcs = cap(arcs, 60), fanList = cap(r.fans, 80) })) end
	if lp and not F._jump then          -- Studio-only test door: fire RS.FateJump with a step id to jump there (test saves only)
		F._jump = true
		local be = Instance.new("BindableEvent"); be.Name = "FateJump"; be.Parent = RS
		be.Event:Connect(function(id)
			if type(id) == "table" then          -- v28: Studio only: set test fields on the save ({ flags = {...}, majorRealm = n, clan = {...} }), then id.go / id.seek
				if not game:GetService("RunService"):IsStudio() then return end
				local G = require(RS:WaitForChild("XianShared")).ctx.G
				for k, v in pairs(id) do if k == "flags" then for f, x in pairs(v) do G.flags[f] = x end elseif k ~= "go" and k ~= "seek" then G[k] = v end end
				if id.seek then pcall(function() require(RS:WaitForChild("XianBattle")).seek() end) end
				id = id.go; if not id then return end
			end
			pcall(function() require(RS:WaitForChild("XianStoryX")).goArc({ id = "fate_test", title = "Test", start = id }) end)
		end)
	end
end

-- ══════════════════════════════════════════════ install (called last by XianStoryX.install)
function F.install(STEPS, A)
	A = A or {}; A.list = A.list or {}
	local before = F.audit(STEPS)
	installRid(STEPS)
	installReveal(STEPS)
	local aok, hand = pcall(function() return require(RS:WaitForChild("XianArcsB")).install(STEPS) end)          -- hand-written branches
	if not aok then warn("XianArcsB: " .. tostring(hand)); hand = 0 end
	installCameos(STEPS, A)
	installHunt(STEPS, A)
	local bodies = installBodies(STEPS, A)
	installHard(STEPS, A)
	local kills = installKills(STEPS)
	local bok, fans, braids = pcall(function() return require(RS:WaitForChild("XianBraid")).install(STEPS) end)          -- fans become three roads
	if not bok then warn("XianBraid: " .. tostring(fans)); fans, braids = 0, 0 end
	local webbed = installWeb(STEPS)
	pcall(F.installSects)
	local after, total = F.audit(STEPS)
	F.stats = { kills = kills, bodies = bodies, hand = hand, fans = fans, braids = braids, webbed = webbed, singleBefore = before, singleAfter = after, steps = total }
	pcall(report, STEPS)
	return F.stats
end
return F
