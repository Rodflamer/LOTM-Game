-- XianGen v1 (2026-12-16): the Unwritten Road. Option 3, the hybrid:
--   * the hand-written story stays the backbone (XianStory*, arcs, XianSide people);
--   * between chapters, "Step off the road" opens endless side scenes built by a seeded generator;
--   * every choice writes to a world memory (G.world): people met, who is dead and who they left behind,
--     debts, grudges, reputation, rumours. Those come due later as their own scenes, and they echo into
--     the hand-written chapters too (Gen.echo);
--   * an AI rewrite of a scene's text can be switched on later (XianGenAI, OFF by default, costs nothing while off).
-- No web calls here. One step id (gen_scene) is rebuilt from w.cur.seed, so a rejoin shows the same scene.
local RS = game:GetService("ReplicatedStorage")
local Gen = {}
local SID = "gen_scene"
Gen.SID = SID
local NL = string.char(10)

local function pick(r, t) return t[r:NextInteger(1, #t)] end
local function fill(s, v) if type(s) ~= "string" then return s end; return (s:gsub("{(%w+)}", function(k) local x = v[k]; return x ~= nil and tostring(x) or "" end)) end
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end; return h end
local function core() return require(RS:WaitForChild("XianCore")) end
local function scale(G) return 60 * 2.2 ^ math.min(G.majorRealm or 0, 20) end
local function power(G) return (G.majorRealm or 0) + (G.minorRealm or 0) / 10 end
local function chance(G, pow) return math.clamp(0.62 + (power(G) - (pow or 0)) * 0.22, 0.08, 0.95) end
local function rank(G) local ok, a = pcall(function() return core().align(G.karma).rank end); return ok and a or 0 end

-- ═══════════════════════════════════════════ memory
function Gen.world(G)
	local w = G.world
	if type(w) ~= "table" then w = {}; G.world = w end
	w.seed = w.seed or math.random(1, 1000000000)
	w.n = w.n or 0
	w.people = w.people or {}          -- id -> { id, name, kind, att (-9..9), alive, kin, pow, met, seen, owes, where }
	w.threads = w.threads or {}        -- { kind, due, who }: consequences waiting to happen
	w.facts = w.facts or {}            -- newest first, short sentences about what you did
	w.rep = w.rep or { honour = 0, infamy = 0, fear = 0 }
	return w
end
local function fact(w, s) if type(s) == "string" and s ~= "" then table.insert(w.facts, 1, s); while #w.facts > 30 do table.remove(w.facts) end end end
local function prune(w)
	local ids = {}; for id in pairs(w.people) do table.insert(ids, id) end
	if #ids <= 40 then return end
	local held = {}; for _, t in ipairs(w.threads) do if t.who then held[t.who] = true end end
	if w.follower then held[w.follower] = true end
	local function worth(p) return math.abs(p.att or 0) + (p.alive and 0 or 4) + (p.owes and p.owes ~= 0 and 3 or 0) + (p.seen or p.met or 0) * 0.05 end          -- strangers you barely touched go first; graves and debts stay
	table.sort(ids, function(a, b) return worth(w.people[a]) < worth(w.people[b]) end)
	local n = #ids
	for _, id in ipairs(ids) do if n <= 40 then break end; if not held[id] then w.people[id] = nil; n -= 1 end end
end

-- ═══════════════════════════════════════════ ingredients
local KINDS = {
	{ k = "swordsman", label = "a wandering swordsman", pow = 0, rich = 1, kin = 0.3, looks = { "a notched blade across the back", "one sleeve tied shut where an arm used to be", "eyes that count the exits before the faces" } },
	{ k = "herbalist", label = "a herb gatherer", pow = -2, rich = 0.6, kin = 0.7, innocent = true, looks = { "a basket of roots still wet with dirt", "green-stained fingers and a careful smile", "a hat woven so tight the rain gives up" } },
	{ k = "merchant", label = "a travelling merchant", pow = -2, rich = 2, kin = 0.6, innocent = true, looks = { "a mule loaded higher than it is tall", "rings on every finger and a nervous laugh", "an abacus worn on a cord like a charm" } },
	{ k = "orphan", label = "an orphan", pow = -4, rich = 0.1, kin = 0.15, innocent = true, looks = { "bare feet and a stolen bun", "a scar across the nose and no fear at all", "a wooden sword painted gold" } },
	{ k = "monk", label = "a mendicant monk", pow = 0, rich = 0.3, kin = 0.2, innocent = true, looks = { "a begging bowl with a crack mended in gold", "prayer beads, one of them black", "a smile that has outlasted three dynasties" } },
	{ k = "bandit", label = "a bandit", pow = 0, rich = 1.2, kin = 0.5, looks = { "a stolen sect robe with the crest cut off", "teeth filed to points for effect", "a saber with more nicks than ambition" } },
	{ k = "elder", label = "a disgraced sect elder", pow = 1, rich = 1, kin = 0.4, looks = { "the faded mark of a sect that cast them out", "hands that shake until they hold a brush", "a long beard knotted around a grudge" } },
	{ k = "disciple", label = "an inner disciple of a great sect", pow = 0, rich = 1.4, kin = 0.8, looks = { "spotless white robes on a muddy road", "a jade token they make sure you see", "the posture of someone never once told no" } },
	{ k = "hunter", label = "a spirit-beast hunter", pow = 0, rich = 1, kin = 0.5, looks = { "a necklace of teeth, none of them small", "a bow strung with something's sinew", "smoke-dark skin and patient eyes" } },
	{ k = "fox", label = "a woman who is plainly a fox spirit", pow = 1, rich = 0.8, kin = 0.6, looks = { "a tail she forgets to hide when she laughs", "eyes that catch the lamplight wrong", "a voice like a door left open" } },
	{ k = "widow", label = "a widow", pow = -3, rich = 0.5, kin = 0.9, innocent = true, looks = { "mourning white gone grey with travel", "a husband's sword she cannot lift", "a child asleep on her back" } },
	{ k = "physician", label = "a wandering physician", pow = -1, rich = 1, kin = 0.5, innocent = true, looks = { "a chest of little drawers strapped to the back", "needles pinned along both sleeves", "the smell of bitter tea" } },
	{ k = "beggar", label = "a beggar who might be a sage", pow = 2, rich = 0.1, kin = 0.1, looks = { "rags, and a gourd that never empties", "black toes and eyes clear as well water", "a laugh at a joke no one told" } },
	{ k = "assassin", label = "an assassin", pow = 1, rich = 1.5, kin = 0.3, looks = { "no face you will remember", "gloves in summer", "a polite bow that never takes its eyes off you" } },
	{ k = "youngmaster", label = "a clan's young master", pow = 0, rich = 2, kin = 1, looks = { "a fan with a poem he did not write", "four guards and a bored expression", "a horse worth more than a village" } },
	{ k = "farmer", label = "a farmer", pow = -4, rich = 0.3, kin = 0.9, innocent = true, looks = { "a hoe and a sunburned neck", "a cart of turnips and a bad back", "hands like tree roots" } },
}
local KBY = {}; for _, k in ipairs(KINDS) do KBY[k.k] = k end
Gen.KINDS = KBY
local SUR = { "Lin", "Wei", "Zhao", "Qin", "Mo", "Bai", "Han", "Su", "Yun", "Xiao", "Gu", "Feng", "Shen", "Lu", "Tang", "Jiang", "Ye", "Hua", "Shi", "Ruan", "Ou", "Kong", "Lan", "Cao" }
local GIV = { "Yi", "Rou", "Chen", "Hao", "Xue", "Ming", "Ling", "Ran", "Feng", "Jin", "Yue", "Tao", "Qing", "An", "Shan", "Hui", "Zhu", "Lei", "Xi", "Bo", "Ning", "Wen", "Kai", "Yao" }
local PLACES = { "on the salt road", "at a ferry crossing on the Grey River", "in a teahouse with one short table leg", "beside a burnt shrine", "deep in a bamboo forest", "at the top of a mountain pass", "in a market town that smells of fish", "outside an abandoned spirit-stone mine", "at a crossroads inn with no name", "on the ice of a frozen lake", "in a field of broken swords", "below the outer gate of a sect", "at the edge of an old battlefield", "in a village that went quiet last week" }
local TIMES = { "At dusk", "In the rain", "At the hour of the ox", "Under a red moon", "In fog thick as congee", "In the white heat of noon", "In the first snow", "Just before dawn" }
local KIN = { "younger brother", "daughter", "sworn sister", "old master", "husband", "son", "elder sister", "only friend" }
local TROUBLE = { "bleeding from a wound that will not close", "lost, and pretending very hard not to be", "feverish, talking to people who are not there", "pinned under a cart that slid in the mud", "being followed by something they cannot see", "starving, and too proud to ask", "poisoned, and only just realising it", "weeping over a letter they cannot read" }
local RUMORS = { "They say the sect by the river has been buying orphans, and nobody asks what for.", "They say a sword fell out of a clear sky onto the frozen lake, and nobody can lift it.", "They say the old general in the hills is not dead, only waiting.", "They say the tea at the crossroads inn makes you forget one thing. You choose which.", "They say a fox spirit has been marrying merchants and leaving them richer and sadder.", "They say there is a mine where the spirit stones scream when you cut them.", "They say the next tribulation storm will come early this year.", "They say a beggar in the market town beat a sect elder with a chopstick." }
local ITEMS = { "a pill that smells of thunder", "a map drawn on something that was once skin", "a jade slip holding half a technique", "a caged firefly that burns like a coal", "a sword that hums near water", "a seed that drinks blood", "a mirror that shows you a few seconds late", "a bell with no clapper that rings anyway" }
local RUINS = { "a collapsed sect library, its shelves full of mud", "the grave of a cultivator whose name was scratched off", "a cave sealed with talismans gone brown with age", "an old alchemist's furnace room, still warm", "a sunken shrine where the water stands still", "a battlefield cairn with a spear driven through it" }
local BEASTS = { "a three-tailed fox with a wound in its side", "a river serpent coiled around a drowned boat", "a white tiger cub calling for something that will not come", "a crane that speaks in your mother's voice", "a boar with jade tusks", "a moth the size of a door" }
local OMENS = { "a ghost in a wedding dress sitting by the road", "an old man playing go against no one, and losing", "a dream you have while still awake", "a crow that knows your name from before", "a lantern floating upstream", "footprints that start where you stand" }

local function person(r, G, w, slot, kinds)
	local K = kinds and KBY[pick(r, kinds)] or pick(r, KINDS)
	local p = { id = "p" .. w.n .. slot, name = pick(r, SUR) .. " " .. pick(r, GIV), kind = K.k, att = 0, alive = true,
		kin = r:NextNumber() < K.kin, pow = power(G) + K.pow + r:NextInteger(-1, 1) * 0.5, met = w.n, look = pick(r, K.looks) }
	return p, K
end
local function rumor(r, w)
	local f = w.facts
	if #f > 0 and r:NextNumber() < 0.45 then local s = f[r:NextInteger(1, #f)]:gsub("^You ", "a cultivator who looks a lot like you, who "); return "\"There is a story going round,\" they say, \"about " .. s .. "\" They look at you sideways." end
	return pick(r, RUMORS)
end
local function C(title, desc, k, g) return { title = title, desc = desc, karma = k or 0, leadsTo = SID, side = true, gen = g or {} } end

-- ═══════════════════════════════════════════ scenes. Each returns { title, text, list (9 choices), v (fill values) }
local SH = {}

SH.need = function(r, G, w)
	local p, K = person(r, G, w, "a")
	local v = { name = p.name, label = K.label, look = p.look, place = pick(r, PLACES), time = pick(r, TIMES), trouble = pick(r, TROUBLE) }
	local dark = rank(G) <= -2
	return { v = v, title = pick(r, { "A Stranger in Trouble", "Someone on the Road", "A Face in the Ditch", "The Wounded and the Willing" }),
		text = fill("{time}, {place}, you come upon {label}: {look}." .. NL .. NL .. "{name} is {trouble}. They see you see it." .. (w.rep.honour >= 3 and " Then they see who you are, and something in their shoulders lets go." or w.rep.infamy >= 3 and " Then they see who you are, and they go very still." or ""), v),
		list = {
			C("Help {name} back to their feet", "Stay until they can stand.", 4, { who = p, att = 3, keep = true, rep = { honour = 1 }, fx = { insight = 1 }, thread = r:NextNumber() < 0.6 and { "gratitude", 4, 8 } or nil, out = "You stay until {name} can stand. They have nothing to give, so they give you their name twice, to be sure you keep it.", fact = "You helped {name}, {label}, {place}." }),
			C("Heal them with your own Qi", "It will cost you. It will cost them nothing.", 6, { who = p, att = 4, owes = 1, keep = true, qiCost = 0.15, rep = { honour = 1 }, fx = { insight = 2 }, thread = { "gratitude", 3, 6 }, out = "Your Qi goes into {name} like water into dry ground. You are lighter for it, and somehow not poorer.", fact = "You poured your own Qi into {name}, {label}." }),
			C("Pay a physician to see to them", "Coin is easier to give than time.", 4, { who = p, att = 2, keep = true, cost = 0.4, rep = { honour = 1 }, out = "The physician takes your stones and {name}'s gratitude, and only one of those is honest.", fact = "You paid for {name}'s healing." }),
			C("Ask what your help is worth to them", "Kindness has a price. You set it.", -2, { who = p, att = -1, keep = true, fx = { stones = 0.3 * K.rich + 0.1 }, out = "{name} pays. They do not argue. They do look at you for a long moment, the way you memorise a face for later." }),
			C("Rob {name} while they cannot stop you", "No one will see. Someone always sees.", -8, { who = p, att = -5, keep = true, fx = { stones = 0.6 * K.rich + 0.2, herbs = 1 }, rep = { infamy = 1 }, thread = { "grudge", 4, 7 }, out = "You take what there is. {name} does not beg. That is worse.", fact = "You robbed {name}, {label}, {place}." }),
			C("End {name}'s suffering", "A blade is also a mercy, if you say so.", K.innocent and -15 or -10, { who = p, dead = true, keep = true, rep = { infamy = 1, fear = 1 }, flag = "killed_someone", fx = { qi = 0.05 }, out = "It is quick. The road is very quiet afterwards. Even the insects wait.", fact = "You killed {name}, {label}, {place}." }),
			C("Offer {name} a place at your side", "Every cultivator needs someone to carry the lamp.", 2, { who = p, att = 2, keep = true, follower = true, thread = { "follower", 3, 5 }, out = "{name} hesitates, then picks up their things. \"Where are we going?\" Nowhere good, you tell them. They come anyway.", fact = "{name}, {label}, travels with you now." }),
			C("Ask {name} about the road ahead", "Strangers say what locals will not.", 0, { who = p, fx = { insight = 1 }, out = rumor(r, w) }),
			dark and C("Drink what is left of their Qi", "They are dying anyway. Waste is the only sin.", -16, { who = p, dead = true, keep = true, fx = { qi = 0.25 }, rep = { infamy = 2 }, flag = "killed_someone", out = "You take all of it. Their Qi tastes of home cooking and of {place}. You will remember the taste longer than the face.", fact = "You drained {name}, {label}, dry." })
				or C("Walk past", "You have your own road.", -1, { out = "You walk on. Behind you, {name} says something. The wind takes it." }),
		} }
end

SH.ambush = function(r, G, w)
	local p, K = person(r, G, w, "a", { "bandit", "assassin", "youngmaster", "disciple" })
	local boss = person(r, G, w, "b", { "youngmaster", "elder", "disciple" })
	local line = ({ bandit = "Toll road. Everything you carry, and you keep your teeth.", assassin = "Nothing personal. Somebody paid for your name.", youngmaster = "You looked at me. My father will want an apology. So will I.", disciple = "Hand over what you stole from our sect." })[p.kind]
	local v = { name = p.name, label = K.label, look = p.look, place = pick(r, PLACES), time = pick(r, TIMES), line = line, n = r:NextInteger(3, 7), boss = boss.name, bosslabel = KBY[boss.kind].label }
	local pw = p.pow + 0.5
	return { v = v, title = pick(r, { "Steel in the Road", "An Ambush", "Toll", "Unfriendly Company" }),
		text = fill("{time}, {place}, {n} figures step out where there was no one. In front: {label}, {look}." .. NL .. NL .. "\"{line}\"", v),
		list = {
			C("Fight", "Clear the road the honest way.", 0, { risk = pw, who = p, keep = true, att = -2, fx = { stones = 0.6 * K.rich, mastery = 2 }, out = "Steel, then quiet. You are still standing. They are standing somewhere else, quickly.", lose = "They were better than they looked. You wake in a ditch, lighter by a purse.", lfx = { stones = -0.3 } }),
			C("Kill every one of them", "Leave nobody to tell it.", -8, { risk = pw, who = p, dead = true, keep = true, rep = { fear = 2, infamy = 1 }, flag = "killed_someone", fx = { stones = 1 * K.rich }, out = "None of them walk away. The story will, all the same.", lose = "You meant to kill them all. They had the same idea, and more of them.", lfx = { stones = -0.3 }, fact = "You killed {name} and their whole band {place}." }),
			C("Beat them, then spare {name}", "Let the leader live and owe you.", 3, { risk = pw, who = p, keep = true, att = 1, owes = 1, thread = { "repay", 4, 8 }, fx = { stones = 0.4 }, out = "{name} kneels in the mud. You let them get up. They will not forget which one you were.", lose = "You tried to be generous before you had won. {name} was not.", lfx = { stones = -0.3 }, fact = "You spared {name}, {label}, after beating them." }),
			C("Pay the toll", "It is only money.", -1, { cost = 0.3, who = p, keep = true, att = 1, out = "{name} counts it twice and waves you through with real courtesy. Robbery is a business, after all." }),
			C("Talk them down", "Nobody here truly wants to bleed.", 4, { ins = 8, who = p, keep = true, att = 2, fx = { insight = 1 }, out = "You talk. {name} listens, then laughs, then sits on a rock and tells you about their mother. Nobody dies." }),
			C("Let your aura fall on them", "Show them what they are standing in front of.", -2, { risk = pw - 1.5, rep = { fear = 1 }, out = "Your Qi leans on them like a mountain. They remember urgent business elsewhere.", lose = "Your aura flickers. They laugh. Then they stop laughing and start hitting." }),
			C("Run", "Live now. Be brave later.", 0, { out = "You run. It is not dignified. It is very effective." }),
			C("Ask who sent them", "Somebody always sends them.", 0, { ins = 6, also = { p = boss, att = -3 }, fx = { insight = 2 }, thread = { "rival", 5, 9, boss.id }, out = "It takes some persuading. The name is {boss}, {bosslabel}. Now you know who to look for, and they will soon know you know.", fact = "You learned that {boss}, {bosslabel}, wants you dead." }),
			C("Offer to join them for a cut", "You know this road better than they do.", -6, { who = p, keep = true, att = 3, rep = { infamy = 1 }, fx = { stones = 0.5 }, thread = { "bounty", 6, 10 }, out = "By evening you are their partner. By morning, somehow, their leader. Somewhere a magistrate writes your description down.", fact = "You rode with {name}'s bandits for a while." }),
		} }
end

SH.merchant = function(r, G, w)
	local p, K = person(r, G, w, "a", { "merchant", "fox", "beggar", "elder" })
	local item = pick(r, ITEMS)
	local prize = pick(r, { { qi = 0.25 }, { insight = 3 }, { herbs = 3 }, { breakPill = 0.05 }, { body = 1 }, { story = 0.004 } })
	local v = { name = p.name, label = K.label, look = p.look, place = pick(r, PLACES), time = pick(r, TIMES), item = item }
	return { v = v, title = pick(r, { "A Strange Bargain", "Something for Sale", "The Merchant's Cloth" }),
		text = fill("{time}, {place}, {label} has spread a cloth by the road: {look}. Most of it is junk. One thing is not: {item}." .. NL .. NL .. "{name} watches you notice it. \"Ah,\" they say. \"You have taste. Or bad luck. They look the same from here.\"", v),
		list = {
			C("Buy {item}", "Pay the asking price.", 0, { cost = 0.6, who = p, keep = true, att = 2, fx = prize, out = "You pay. {name} wraps it like a gift and does not quite let go of it for a second too long." }),
			C("Haggle", "Nobody pays the asking price.", 0, { ins = 6, cost = 0.3, who = p, keep = true, att = 1, fx = prize, out = "You haggle like a fishwife. {name} enjoys it more than the money. You get it for half." }),
			C("Steal it", "Quick hands, quicker feet.", -6, { risk = p.pow + 0.5, who = p, keep = true, att = -4, fx = prize, thread = { "grudge", 4, 8 }, out = "It is in your sleeve before {name} turns round. By the time they shout, you are a rumour.", lose = "{name} catches your wrist with a grip like a trap. The beating is educational.", fact = "You stole {item} from {name}." }),
			C("Kill {name} and take it", "The cheapest price is a life.", K.innocent and -15 or -10, { risk = p.pow, who = p, dead = true, keep = true, rep = { infamy = 1 }, flag = "killed_someone", fx = prize, out = "You take {item} from a hand that is still warm.", lose = "{name} was not what they seemed. You barely get away.", fact = "You killed {name}, {label}, for {item}." }),
			C("Examine it without buying", "Looking is free. Usually.", 0, { fx = { insight = 2 }, out = "You look until you understand what {item} is. Then you understand why it is cheap. Knowledge is its own sort of purchase." }),
			C("Warn {name} they are being followed", "Two men have trailed this stall since the last village.", 3, { who = p, keep = true, att = 3, owes = 1, thread = { "gratitude", 4, 8 }, out = "{name} goes pale, packs in a heartbeat, and presses your hand. \"I owe you. I always pay what I owe.\"", fact = "You warned {name} of thieves." }),
			C("Promise a favour instead of coin", "Your word has value. Doesn't it?", 0, { who = p, keep = true, owes = -1, fx = prize, thread = { "debt", 5, 9 }, out = "{name} smiles too widely. \"A favour. Done. I will know where to find you.\"", fact = "You owe {name}, {label}, a favour." }),
			C("Ask where it came from", "Things like this come from somewhere.", 0, { fx = { insight = 1 }, next = "ruin", out = "{name} describes a place. The description is too exact for a lie. You decide to go and look." }),
			C("Walk on", "You have managed without it so far.", 0, { out = "You walk on. Some nights afterwards you wonder about {item}. That is its own kind of price." }),
		} }
end

SH.ruin = function(r, G, w)
	local v = { place = pick(r, PLACES), time = pick(r, TIMES), ruin = pick(r, RUINS) }
	local pw = power(G) + r:NextInteger(0, 2) * 0.5
	return { v = v, title = pick(r, { "Something Old", "A Place Forgotten", "The Dead Keep Things" }),
		text = fill("{time}, a little way off the road {place}, you find {ruin}." .. NL .. NL .. "Nobody has been here in a long time. Something has.", v),
		list = {
			C("Search it carefully", "Touch nothing you do not understand.", 0, { fx = { insight = 1, herbs = 2 }, out = "Slowly, carefully, you find what the careless missed: a few dry herbs, a few readable lines." }),
			C("Take everything of value", "The dead have no use for it.", -4, { fx = { stones = 1.4 }, thread = { "curse", 3, 6 }, out = "You leave with full sleeves. On the way out, the air behind you gets colder, and stays colder.", fact = "You plundered {ruin}." }),
			C("Leave an offering", "Whoever this was, they were someone.", 4, { cost = 0.1, fx = { insight = 2 }, rep = { honour = 1 }, out = "You burn incense you cannot really afford. The silence afterwards feels like thanks." }),
			C("Meditate here", "Old places hold old Qi.", 0, { fx = { qi = 0.2 }, out = "The Qi here is stale, thick and strong. You take what you can hold." }),
			C("Break the seals and go deeper", "The best things are never near the door.", 0, { risk = pw, fx = { qi = 0.3, stones = 0.8 }, out = "Under the seals: a sealed room, and in it the reason someone sealed it. You come out stronger.", lose = "Under the seals: the reason someone sealed it. You come out, which is more than it planned." }),
			C("Desecrate it", "Show the dead what you think of them.", -10, { fx = { qi = 0.3 }, rep = { infamy = 1 }, thread = { "curse", 2, 4 }, out = "You do what you came to do. The Qi that bursts out is foul and strong. Something notices.", fact = "You desecrated {ruin}." }),
			C("Seal it again, properly", "Some doors should stay shut.", 3, { fx = { insight = 1 }, rep = { honour = 1 }, out = "You redo the talismans with fresh blood and better calligraphy. Whatever is inside settles back to sleep." }),
			C("Map it and sell the map", "Let someone braver take the risk.", -2, { fx = { stones = 0.6 }, out = "A sect quartermaster pays well and asks no questions. You hear later that only half the expedition came back." }),
			C("Leave it be", "Not every door is an invitation.", 0, { out = "You leave. Whatever was waiting in there keeps waiting." }),
		} }
end

SH.dispute = function(r, G, w)
	local bully, KB = person(r, G, w, "a", { "youngmaster", "disciple", "bandit" })
	local vic, KV = person(r, G, w, "b", { "farmer", "widow", "orphan", "herbalist", "physician" })
	local v = { name = bully.name, label = KB.label, look = bully.look, vname = vic.name, vlabel = KV.label, place = pick(r, PLACES), time = pick(r, TIMES), what = pick(r, { "a debt that was paid twice already", "a look, held a second too long", "a field that happens to sit on a spirit vein", "a daughter", "a spilled cup of wine" }) }
	local pw = bully.pow + 0.3
	return { v = v, title = pick(r, { "A Quarrel", "The Strong and the Weak", "Not Your Business" }),
		text = fill("{time}, {place}, a crowd has made a ring and is pretending not to watch. In the middle, {label}, {look}, has {vname}, {vlabel}, by the collar." .. NL .. NL .. "It is about {what}. It is not really about anything.", v),
		list = {
			C("Step in for {vname}", "Somebody has to.", 6, { risk = pw, who = bully, keep = true, att = -3, also = { p = vic, att = 3 }, rep = { honour = 1 }, thread = { "rival", 5, 9 }, fx = { insight = 1 }, out = "You put {name} on the ground in front of everyone. The crowd stops pretending and cheers. {name} will not forget the cheering.", lose = "You stepped in. {name} stepped harder. {vname} helps you up afterwards, which is its own humiliation.", fact = "You shamed {name} to save {vname}." }),
			C("Side with {name}", "The strong are usually right, in the end.", -6, { who = bully, keep = true, att = 3, also = { p = vic, att = -4 }, fx = { stones = 0.5 }, out = "You hold {vname}'s arms. {name} tips you afterwards like a servant, and you take it.", fact = "You helped {name} beat {vname}." }),
			C("Settle it with words", "Make both of them feel they won.", 3, { ins = 10, who = bully, keep = true, att = 1, also = { p = vic, att = 1 }, fx = { insight = 2 }, out = "You talk until {name} thinks it was their idea to let go. {vname} slips away while they are still agreeing with themselves." }),
			C("Kill {name}", "End it, and every one after it.", -3, { risk = pw, who = bully, dead = true, keep = true, also = { p = vic, att = 2 }, rep = { fear = 2 }, flag = "killed_someone", out = "One move. The ring of people becomes a ring of space. {vname} thanks you with eyes that are afraid of you now too.", lose = "You went for the kill. {name}'s guards were waiting for exactly that.", fact = "You killed {name}, {label}, {place}." }),
			C("Rob both of them", "Why pick a side when you can pick pockets?", -10, { fx = { stones = 0.8 }, rep = { infamy = 1 }, also = { p = vic, att = -3 }, out = "While everyone stares, you help yourself. Both of them, it turns out, had more than they let on." }),
			C("Make {name} pay {vname} back", "Justice, with interest.", 2, { risk = pw - 0.5, who = bully, keep = true, att = -4, also = { p = vic, att = 3 }, fx = { stones = 0.2 }, thread = { "rival", 4, 8 }, out = "{name} pays {vname}, and pays you for the lesson. Their face says the lesson will be repaid.", lose = "{name} decides you can pay instead.", lfx = { stones = -0.3 } }),
			C("Report {name} to their elders", "Let their own house deal with them.", 1, { who = bully, keep = true, att = -2, fx = { insight = 1 }, out = "The elders thank you formally and do nothing visibly. Somewhere, {name} is told who talked." }),
			C("Take {vname} away from here", "No speeches. Just leave together.", 4, { also = { p = vic, att = 3 }, who = vic, keep = true, thread = { "gratitude", 5, 9 }, out = "You walk {vname} out of the ring like it is the most normal thing in the world. Nobody quite dares to stop you." }),
			C("Walk away", "Not your village. Not your problem.", -2, { out = "You walk away. Behind you the crowd makes a sound, and then a quieter one." }),
		} }
end

SH.beast = function(r, G, w)
	local v = { place = pick(r, PLACES), time = pick(r, TIMES), beast = pick(r, BEASTS) }
	local pw = power(G) + r:NextInteger(-1, 3) * 0.5
	return { v = v, title = pick(r, { "A Spirit Beast", "Eyes in the Trees", "Not an Animal" }),
		text = fill("{time}, {place}, you meet {beast}." .. NL .. NL .. "It has seen you first. It is deciding what you are.", v),
		list = {
			C("Hunt it", "Its core, its hide, its teeth: all worth something.", -2, { risk = pw, fx = { stones = 0.6, herbs = 1, body = 1 }, out = "It is a long fight and a clean kill. You thank it, which helps a little.", lose = "It decided what you are: prey, briefly." }),
			C("Tame it", "Spirit beasts can be friends. Rarely.", 2, { risk = pw + 0.5, flag = "gen_beast_friend", fx = { insight = 2 }, out = "It takes hours. In the end it puts its head under your hand. You will find it again when you need it.", lose = "It does not want a friend. It wants you to leave, and says so with its claws.", fact = "You befriended {beast}." }),
			C("Feed it", "Hungry things are rarely evil.", 3, { cost = 0.1, fx = { insight = 1 }, rep = { honour = 1 }, out = "It eats from the ground, not your hand. Then it bows its head, once, and is gone." }),
			C("Kill it for its core", "A spirit core is a year of cultivation.", -5, { risk = pw, fx = { qi = 0.3 }, out = "You take the core while it is still bright. The forest goes silent around you for a mile.", lose = "It is stronger than its core suggested." }),
			C("Protect its young", "There are hunters close. You can smell them.", 6, { risk = power(G) - 0.5, fx = { insight = 2 }, rep = { honour = 1 }, flag = "gen_beast_friend", out = "You turn the hunters away. The beast watches from the trees and does not forget a face.", lose = "The hunters do not turn. You do, eventually, bleeding." }),
			C("Watch it", "Learn how something wild moves.", 0, { fx = { insight = 2 }, out = "You watch until it forgets you. You learn more about Qi from its stillness than from a month of manuals." }),
			C("Sell its den to hunters", "Someone will pay to know.", -4, { fx = { stones = 0.6 }, out = "The hunters pay well. Later you hear what they got, and how much it screamed." }),
			C("Lead it away from the village", "It is drifting toward people.", 4, { fx = { insight = 1 }, rep = { honour = 1 }, out = "You walk it away with noise and patience. The village never knows how close it came." }),
			C("Back away slowly", "Respect is a kind of survival.", 0, { out = "You back away slowly. It lets you. That is the whole lesson." }),
		} }
end

SH.omen = function(r, G, w)
	local v = { place = pick(r, PLACES), time = pick(r, TIMES), omen = pick(r, OMENS) }
	return { v = v, title = pick(r, { "An Omen", "Something Strange", "The Road Is Thin Here" }),
		text = fill("{time}, {place}, there is {omen}." .. NL .. NL .. "It is waiting for you specifically. You are almost sure of it.", v),
		list = {
			C("Listen", "Let it say what it came to say.", 0, { fx = { insight = 2 }, out = rumor(r, w) }),
			C("Follow it", "It wants to show you something.", 0, { next = "ruin", fx = { insight = 1 }, out = "You follow. The road bends in a way roads do not bend, and you are somewhere else." }),
			C("Trade it some years for power", "It is offering. You can tell.", -5, { fx = { qi = 0.35 }, out = "The bargain is struck in a language you did not know you spoke. You are stronger. You are not sure what you paid.", fact = "You traded something you cannot name to {omen}." }),
			C("Exorcise it", "Strange things belong elsewhere.", 3, { ins = 8, fx = { insight = 1 }, out = "Talisman, word, gesture. It goes. The air afterwards is ordinary in a way that feels like grief." }),
			C("Ask it about your past life", "You have dreamed of things you never did.", 0, { fx = { insight = 2 }, out = "It tells you. Some of it fits. Most of it fits too well.", fact = "Something on the road told you who you were before." }),
			C("Accept whatever it gives you", "Hold out your hand.", 0, { fx = pick(r, { { qi = 0.2 }, { insight = 3 }, { stones = 0.8 }, { herbs = 2 }, { hp = 1 } }), out = "It puts something in your hand and is gone. Your hand stays warm for days." }),
			C("Mock it", "You are not a peasant to be frightened.", -2, { thread = { "curse", 3, 6 }, out = "You laugh at it. It stops being there. Something in the laugh stays with you, though, and it is not yours." }),
			C("Write it all down", "Somebody will want to know.", 0, { fx = { insight = 1 }, out = "You write until your brush runs dry. Reading it back later, some of the words are not ones you wrote." }),
			C("Pretend you did not see it", "Some things only exist if you look.", 0, { out = "You look away. When you look back, there is just {place}, behaving itself." }),
		} }
end

-- someone you already know. Friends and enemies get different scenes
SH.again = function(r, G, w, p)
	local K = KBY[p.kind] or KINDS[1]
	local v = { name = p.name, label = K.label, place = pick(r, PLACES), time = pick(r, TIMES) }
	if (p.att or 0) >= 0 then
		local fol = w.follower == p.id
		return { v = v, title = fol and (p.name .. ", Beside You") or ("Again, " .. p.name), text = fill(fol and "{time}, {place}. {name} has been walking at your side long enough that you have stopped noticing. Today they have something to say." or "{time}, {place}, a voice calls your name. {name}, {label}. They remember you, and they look glad about it.", v),
			list = {
				C("Share a meal", "Talk about nothing for an evening.", 2, { who = p, att = 1, fx = { hp = 1 }, out = "Rice, salt fish, bad wine and good talk. You sleep better than you have in a month." }),
				C("Train together", "Two cultivators sharpen each other.", 1, { who = p, att = 1, fx = { qi = 0.12, mastery = 1 }, out = "You spar until your arms shake. {name} is better than you remembered. So are you." }),
				C("Ask {name} for a favour", "They did say to ask.", 0, { who = p, att = -1, fx = { stones = 0.5 }, out = "{name} helps without asking why. You notice that they did not ask." }),
				C("Give {name} a gift", "Something to remember you by.", 3, { cost = 0.2, who = p, att = 2, out = "They turn it over in their hands like it might break. It is the first gift anyone has given them in years." }),
				C("Ask for news", "What have they heard on the road?", 0, { who = p, fx = { insight = 1 }, out = rumor(r, w) }),
				fol and C("Send {name} ahead to scout", "Eyes ahead of you on the road.", 0, { who = p, fx = { stones = 0.4, insight = 1 }, thread = { "follower", 4, 7 }, out = "{name} goes ahead and comes back with a purse they found and a warning they did not want to give." })
					or C("Ask {name} to travel with you", "The road is long and quieter than it should be.", 2, { who = p, att = 1, follower = true, thread = { "follower", 3, 6 }, out = "\"I was hoping you would ask,\" {name} says, and is already packed.", fact = "{name}, {label}, travels with you now." }),
				C("Teach {name} something", "Pass on a little of what you know.", 4, { who = p, att = 2, fx = { insight = 1 }, rep = { honour = 1 }, out = "You teach. They learn badly and then suddenly well. Teaching shows you the holes in your own understanding." }),
				C("Part ways for good", "Some roads should not keep crossing.", 0, { who = p, forget = true, fx = { insight = 1 }, out = "You say goodbye properly, which almost nobody does. {name} bows, and does not look back, and neither do you." }),
				C("Betray {name}", "They trust you. That is worth something to the right buyer.", -14, { who = p, dead = true, keep = true, rep = { infamy = 2 }, flag = "killed_someone", fx = { stones = 0.6 * K.rich + 0.4, qi = 0.1 }, out = "They never see it coming, because they never once looked. You will see it, though, again and again.", fact = "You betrayed and killed {name}, who trusted you." }),
			} }
	end
	local pw = (p.pow or power(G)) + 0.5
	return { v = v, title = "Again, " .. p.name, text = fill("{time}, {place}, you hear your name said the way people say a curse. {name}, {label}. They have not forgotten you. They have practised.", v),
		list = {
			C("Apologise", "Mean it, if you can.", 3, { who = p, att = 3, out = "The apology costs more than you expected. {name} takes it, slowly, like medicine." }),
			C("Fight {name}", "Settle it.", 0, { risk = pw, who = p, att = -1, fx = { mastery = 2, stones = 0.3 }, out = "You beat them again. It settles nothing, but it settles today.", lose = "They really have practised." }),
			C("Kill {name}", "Finish what is between you.", -6, { risk = pw, who = p, dead = true, rep = { fear = 1 }, flag = "killed_someone", out = "It ends. It feels smaller than you expected.", lose = "You meant to end it. {name} meant it more.", fact = "You killed {name}, who hated you." }),
			C("Pay them off", "Everything has a price.", 1, { cost = 0.5, who = p, att = 3, out = "{name} takes the stones and spits, but takes the stones." }),
			C("Challenge {name} to a formal duel", "Witnesses, rules, and an end to it.", 2, { risk = pw - 0.3, who = p, att = 2, rep = { honour = 1 }, fx = { mastery = 3 }, out = "A proper duel, with a crowd and a judge. You win, and bow, and for the first time {name} bows back.", lose = "A proper duel, and you lose it properly. Strangely, {name} seems to respect you more." }),
			C("Talk it through", "You were both different people then.", 2, { ins = 8, who = p, att = 3, fx = { insight = 1 }, out = "It takes all night. In the morning you are not friends. You are not enemies either." }),
			C("Set a trap", "They came to you. Make that a mistake.", -5, { risk = pw - 1, who = p, dead = true, flag = "killed_someone", out = "They walk into it exactly as you planned. It is not a good feeling to be right about someone.", lose = "They saw the trap. Of course they did. They have been thinking about you for months." }),
			C("Mock {name}", "Remind them how the last time went.", -3, { who = p, att = -2, thread = { "rival", 4, 8 }, out = "You laugh at them. They go white, then quiet, then away. Quiet is worse." }),
			C("Avoid them", "Take another street.", 0, { who = p, out = "You take another street. And another. {name} is patient." }),
		} }
end

-- consequences. who = the remembered person the thread is about
SH.revenge = function(r, G, w, p)
	local sur = (p.name or "Lin"):match("^(%S+)") or "Lin"
	local kin = { id = "p" .. w.n .. "k", name = sur .. " " .. pick(r, GIV), kind = pick(r, { "swordsman", "disciple", "hunter", "elder" }), att = -6, alive = true, kin = r:NextNumber() < 0.35, pow = power(G) + 0.8, met = w.n }
	local v = { name = kin.name, dead = p.name, rel = pick(r, KIN), where = p.where or "on a road you barely remember", place = pick(r, PLACES), time = pick(r, TIMES) }
	local bad = not (KBY[p.kind] or {}).innocent
	return { v = v, title = "Blood Remembers",
		text = fill("{time}, {place}. Someone has been asking after you for days, and now they have found you." .. NL .. NL .. "{name} plants their feet in the road. \"{dead} was my {rel}. You killed them {where}. I was not there. I am here now.\"", v),
		list = {
			C("Fight, but do not kill", "Disarm them. End it without another grave.", 3, { risk = kin.pow, who = kin, keep = true, att = 2, fx = { mastery = 2 }, out = "You take the sword out of {name}'s hand and give it back hilt first. They cry, which neither of you expected.", lose = "{name} has trained for nothing but this. You live, barely. They let you, so you would know it." }),
			C("Kill {name} too", "Finish the family business.", -8, { risk = kin.pow, who = kin, dead = true, keep = true, rep = { infamy = 1, fear = 1 }, flag = "killed_someone", out = "Now there are two graves with the same name on them.", lose = "Grief made {name} stronger than you planned for.", fact = "You killed {name}, who came to avenge {dead}." }),
			C("Let {name} strike you once", "A debt paid in your own blood.", 6, { who = kin, keep = true, att = 4, hurt = 0.4, fx = { insight = 2 }, out = "The blow is everything they have. You stay on your feet. {name} looks at the blood on the blade for a long time, then leaves it with you." }),
			C("Pay the blood price", "An old custom. It still means something.", 5, { cost = 0.8, who = kin, keep = true, att = 3, out = "You pay. It is not enough. It is never enough. But it is what is done, and {name} accepts it as what is done." }),
			C("Tell them who {dead} really was", bad and "It was not murder. It was the end of a bandit's road." or "Tell the truth, whatever it costs.", bad and 2 or 0, { ins = 6, who = kin, keep = true, att = bad and 3 or -2, out = bad and "You tell them what {dead} did. {name} knew. They had hoped you would lie." or "You tell the truth. There was no good reason. {name} hears it, and it is worse than any lie." }),
			C("Lie: it was someone else", "You were never there.", -4, { ins = 6, who = kin, keep = true, att = 0, thread = { "revenge2", 6, 10 }, out = "{name} believes you, for now. People who search that hard eventually find out." }),
			C("Take {name} as your student", "Teach them to be strong enough to kill you.", 4, { who = kin, keep = true, att = 2, follower = true, thread = { "follower", 4, 7 }, out = "{name} accepts, because it is the only way to get close enough. You both know it. You teach them anyway.", fact = "You took {name}, kin of {dead}, as your student." }),
			C("Run", "Not today.", 0, { who = kin, keep = true, thread = { "revenge2", 3, 6 }, out = "You run. {name} does not chase. They do not need to. They know your face now." }),
			C("Kneel at the grave together", "Grief needs somewhere to go.", 7, { who = kin, keep = true, att = 5, fx = { insight = 2 }, rep = { honour = 1 }, out = "You kneel beside {name} at {dead}'s grave all night. In the morning, they leave without a word. The sword stays sheathed." }),
		} }
end
SH.revenge2 = function(r, G, w, p) return SH.again(r, G, w, p) end

SH.gratitude = function(r, G, w, p)
	local K = KBY[p.kind] or KINDS[1]
	local v = { name = p.name, label = K.label, place = pick(r, PLACES), time = pick(r, TIMES) }
	local gift = pick(r, { { qi = 0.2 }, { insight = 3 }, { stones = 1 }, { herbs = 3 }, { breakPill = 0.04 }, { body = 1 } })
	return { v = v, title = "Kindness Comes Back",
		text = fill("{time}, {place}, somebody runs to catch you up. {name}, {label}. Better fed than when you met, and grinning." .. NL .. NL .. "\"I said I would remember,\" they say. \"I remembered.\"", v),
		list = {
			C("Accept their gift", "It would be rude not to.", 0, { who = p, att = 1, fx = gift, out = "They press it into your hands and will not hear a word about it." }),
			C("Ask for knowledge instead", "What do they know that you do not?", 0, { who = p, fx = { insight = 3 }, out = "They know one thing very well, and they teach it to you properly." }),
			C("Ask {name} to travel with you", "Kindness is a good foundation.", 2, { who = p, att = 1, follower = true, thread = { "follower", 3, 6 }, out = "They say yes before you finish asking.", fact = "{name}, {label}, travels with you now." }),
			C("Keep the favour for later", "A friend who owes you is worth more than a gift.", 0, { who = p, owes = 1, thread = { "repay", 5, 9 }, out = "\"Later, then,\" {name} says. \"Whenever you need it.\"" }),
			C("Refuse kindly", "You did not help them to be paid.", 3, { who = p, att = 2, rep = { honour = 1 }, out = "They argue. You win. They will tell this story for years." }),
			C("Help them again", "They look like they still need it.", 4, { cost = 0.3, who = p, att = 2, out = "You give again. Kindness compounds, like interest." }),
			C("Demand more", "That is all? After what you did?", -6, { who = p, att = -4, fx = { stones = 0.5 }, thread = { "grudge", 5, 9 }, out = "They give you everything they have, and something goes out of their face that does not come back." }),
			C("Ask for news", "What has the road been saying?", 0, { who = p, fx = { insight = 1 }, out = rumor(r, w) }),
			C("Share a meal", "Celebrate surviving.", 2, { who = p, att = 1, fx = { hp = 1 }, out = "They pay. They insist. It is the best meal you have had in a year." }),
		} }
end
SH.repay = SH.gratitude

SH.grudge = function(r, G, w, p)
	local K = KBY[p.kind] or KINDS[1]
	local v = { name = p.name, label = K.label, place = pick(r, PLACES), time = pick(r, TIMES) }
	local pw = (p.pow or power(G)) + 1
	return { v = v, title = "What You Took",
		text = fill("{time}, {place}. {name}, {label}, the one you wronged, has found friends. The friends have found you." .. NL .. NL .. "\"Remember me?\" {name} says. You do.", v),
		list = {
			C("Fight them all", "You beat {name} once.", 0, { risk = pw, who = p, att = -2, fx = { mastery = 2 }, out = "You win again. It does not feel like winning this time.", lose = "They take it back, with interest, out of your hide.", lfx = { stones = -0.5 } }),
			C("Kill {name}", "No more of this.", -10, { risk = pw, who = p, dead = true, rep = { infamy = 1 }, flag = "killed_someone", out = "It ends. The friends scatter. Every one of them will tell this story.", lose = "The friends were the point. You were outnumbered on purpose.", fact = "You killed {name}, whom you had already robbed." }),
			C("Give back what you took", "With a little more on top.", 5, { cost = 0.6, who = p, att = 4, out = "You pay it back and then some. {name} counts it with shaking hands. It was never about the money. It is a little about the money." }),
			C("Apologise", "You were wrong. Say it.", 3, { ins = 4, who = p, att = 2, out = "You say it. {name} did not expect it, and does not know what to do with it." }),
			C("Let them take what they want", "Pay in kind.", 2, { who = p, att = 2, fx = { stones = -0.5 }, out = "They empty your pockets the way you emptied theirs. Fair is fair." }),
			C("Pay them double", "Buy the grudge outright.", 4, { cost = 1.2, who = p, att = 5, out = "Double. {name} stares at it, then at you, and laughs for the first time. \"Fine. We are even.\"" }),
			C("Frighten them off", "They are not as brave as they think.", -3, { risk = pw - 1, who = p, att = -2, rep = { fear = 1 }, out = "You let them see what you have become. The friends remember appointments elsewhere.", lose = "They are exactly as brave as they think." }),
			C("Run", "Live with it a while longer.", 0, { who = p, thread = { "grudge", 4, 7 }, out = "You run. {name} lets you, this time." }),
			C("Mock them", "Robbed once, robbed twice.", -4, { who = p, att = -3, out = "You laugh. {name} does not. Someone in the group draws a knife, and you leave quickly." }),
		} }
end

SH.debt = function(r, G, w, p)
	local K = KBY[p.kind] or KINDS[1]
	local v = { name = p.name, label = K.label, place = pick(r, PLACES), time = pick(r, TIMES), job = pick(r, { "carry a sealed box to a man who must not open it", "stand guard over a grave for one night", "lose a duel on purpose", "steal back a letter", "forget a face" }) }
	return { v = v, title = "The Favour Comes Due",
		text = fill("{time}, {place}, {name}, {label}, is waiting for you as if you had arranged to meet. \"You owe me a favour,\" they say. \"I would like it now.\"" .. NL .. NL .. "The favour: {job}.", v),
		list = {
			C("Do it", "A debt is a debt.", 2, { risk = power(G), who = p, att = 3, owes = 1, fx = { stones = 0.4 }, out = "It is done. You do not ask questions afterwards. {name} seems to like that best of all.", lose = "It goes wrong in every way it could. {name} is unhappy, but the debt counts as paid." }),
			C("Pay in stones instead", "Buy your way out.", 0, { cost = 0.6, who = p, att = 1, owes = 1, out = "\"Money,\" {name} says, disappointed, and takes it." }),
			C("Refuse", "You never meant to be owned.", -4, { who = p, att = -4, thread = { "grudge", 4, 8 }, out = "{name} smiles. \"Of course,\" they say, and you understand that you have made an enemy, politely." }),
			C("Negotiate", "Something smaller.", 0, { ins = 6, who = p, att = 1, owes = 1, out = "You talk them down to something you can live with. It still costs you a night's sleep." }),
			C("Kill {name}", "No creditor, no debt.", -12, { risk = p.pow or power(G), who = p, dead = true, rep = { infamy = 1 }, flag = "killed_someone", out = "The debt dies with them. People notice who you are when you owe them.", lose = "{name} expected that. Everyone expects that.", fact = "You killed {name} rather than pay a debt." }),
			C("Run", "They will have to find you.", -2, { who = p, att = -2, thread = { "debt", 3, 6 }, out = "You run. Debts keep better than fish." }),
			C("Do it, and refuse payment", "Make them owe you.", 3, { risk = power(G), who = p, att = 4, owes = 2, thread = { "repay", 5, 9 }, out = "You do it and refuse the bonus. Now {name} owes you, and they hate that.", lose = "It goes wrong. The debt is paid; the bonus would not have been." }),
			C("Serve them a while", "Work it off.", 1, { who = p, att = 2, owes = 1, follower = true, fx = { mastery = 1 }, out = "You work for {name} for a month. You learn more than you expected about how the world really runs." }),
			C("Ask forgiveness", "Maybe they will just let it go.", 1, { who = p, att = -1, out = "{name} thinks about it, and lets it go. You will never be sure it is really gone." }),
		} }
end

SH.rival = function(r, G, w, p)
	local K = KBY[p.kind] or KINDS[1]
	local v = { name = p.name, label = K.label, place = pick(r, PLACES), time = pick(r, TIMES) }
	local pw = (p.pow or power(G)) + 1.5
	p.pow = pw
	return { v = v, title = "A Rival Grown Strong",
		text = fill("{time}, {place}. {name}, {label}. The last time, you made them small. Since then they have done nothing but grow." .. NL .. NL .. "They do not threaten you. They do not have to.", v),
		list = {
			C("Accept the duel", "It was always going to come to this.", 0, { risk = pw, who = p, att = 1, rep = { honour = 1 }, fx = { mastery = 3, qi = 0.1 }, out = "The duel lasts a whole afternoon. You win by a breath. {name} bows, and for once means it.", lose = "You lose. {name} does not gloat. They do not need to." }),
			C("Kill {name} before they get stronger", "There is no rule against it.", -6, { risk = pw, who = p, dead = true, flag = "killed_someone", out = "You strike first and last. Somewhere, a teacher wonders where their best student went.", lose = "They were ready for you. Of course they were.", fact = "You killed your rival {name}." }),
			C("Apologise for last time", "You were young. They were in the way.", 3, { who = p, att = 4, out = "{name} blinks. In all the years of training, they never imagined this. They do not know where to put their anger now." }),
			C("Offer an alliance", "Two strong people are stronger together.", 2, { ins = 8, who = p, att = 3, thread = { "repay", 6, 10 }, out = "It takes a long time to agree. You do not trust each other. That is what makes it work." }),
			C("Ambush them first", "Duels are for people who can afford to lose.", -6, { risk = pw - 1, who = p, att = -3, rep = { infamy = 1 }, out = "You win, dishonourably. They will remember the dishonour longer than the defeat.", lose = "Your ambush meets their ambush." }),
			C("Teach {name} what you know", "Make your rival better. Make yourself better.", 5, { who = p, att = 3, fx = { insight = 2 }, out = "You teach your rival. They learn fast. It makes you better too, and terrified." }),
			C("Mock them again", "It worked last time.", -4, { who = p, att = -3, thread = { "rival", 5, 9 }, out = "It does not work this time. They just smile, and the smile follows you home." }),
			C("Refuse the duel", "You have nothing to prove.", 0, { who = p, att = -1, out = "You walk away. People talk. Let them." }),
			C("Train harder", "Next time.", 0, { fx = { qi = 0.1 }, thread = { "rival", 4, 7 }, out = "You train harder than you ever have. Next time." }),
		} }
end

SH.curse = function(r, G, w)
	local v = { place = pick(r, PLACES), time = pick(r, TIMES) }
	return { v = v, title = "Something Followed You",
		text = fill("{time}, {place}. Since that place, something has walked one step behind you. Tonight it finally speaks, in your own voice, too close to your ear.", v),
		list = {
			C("Pay it with Qi", "Feed it until it is full.", 2, { qiCost = 0.2, out = "It drinks. It is satisfied, or at least sleepy. It goes." }),
			C("Exorcise it", "Talisman, word, gesture.", 3, { ins = 10, fx = { insight = 2 }, out = "It goes, screaming in your voice. You never quite like your voice again." }),
			C("Endure it", "Let it do its worst.", 0, { hurt = 0.5, fx = { body = 1 }, out = "It does its worst. You are still here. It gives up first." }),
			C("Find a monk", "Someone whose job this is.", 1, { cost = 0.4, out = "The monk sighs at you like a disappointed uncle and does it properly." }),
			C("Return what you took", "Give it back.", 4, { fx = { stones = -0.5 }, rep = { honour = 1 }, out = "You go back and return it all. The cold goes out of the air behind you on the walk home." }),
			C("Bargain with it", "Everything wants something.", -5, { fx = { qi = 0.2 }, thread = { "curse", 5, 9 }, out = "It wants something small, for now. You agree. It will want more later." }),
			C("Take it into yourself", "Make it yours.", -10, { fx = { qi = 0.3 }, rep = { infamy = 1 }, out = "You open the door and it walks in. It is quiet now. You are a little less alone, and a little less yourself.", fact = "You swallowed a curse and kept it." }),
			C("Burn incense every night", "Slow, polite, patient.", 1, { cost = 0.1, out = "Night after night. Eventually it seems embarrassed to stay." }),
			C("Ignore it", "It is only a voice.", 0, { hurt = 0.7, thread = { "curse", 3, 6 }, out = "It is only a voice, you tell yourself. It is still talking when you fall asleep." }),
		} }
end

SH.bounty = function(r, G, w)
	local p, K = person(r, G, w, "a", { "hunter", "assassin", "swordsman" })
	local v = { name = p.name, label = K.label, look = p.look, place = pick(r, PLACES), time = pick(r, TIMES) }
	local pw = p.pow + 1
	return { v = v, title = "A Price on Your Head",
		text = fill("{time}, {place}, {label} sits down at your table uninvited: {look}. They unroll a poster. It is a very good likeness of you." .. NL .. NL .. "\"{name},\" they say. \"I am told you are worth a great deal.\"", v),
		list = {
			C("Fight", "Collect the bounty on bounty hunters.", 0, { risk = pw, who = p, keep = true, att = -3, fx = { stones = 0.6 }, out = "{name} leaves without the bounty and without their dignity. Others will come.", lose = "{name} is good at this. You escape with your life and not much else.", lfx = { stones = -0.5 } }),
			C("Kill {name}", "Send a message to the next one.", -6, { risk = pw, who = p, dead = true, keep = true, rep = { fear = 2, infamy = 1 }, flag = "killed_someone", out = "The message is received. The price goes up.", lose = "The message is received, by you.", fact = "You killed the bounty hunter {name}." }),
			C("Bribe {name}", "Bounty hunters have prices too.", -1, { cost = 0.7, who = p, keep = true, att = 2, out = "\"Never saw you,\" {name} says, pocketing it. \"Good likeness, though.\"" }),
			C("Give a false name", "You are clearly someone else.", -1, { ins = 8, out = "You are so convincingly someone else that {name} apologises for the trouble." }),
			C("Pay the fine yourself", "Settle your account with the magistrate.", 4, { cost = 1, rep = { infamy = -3 }, out = "You pay your crimes off like a tax. The posters come down. Some of them." }),
			C("Ask who posted it", "Somebody wants this very badly.", 0, { fx = { insight = 2 }, out = rumor(r, w) }),
			C("Hire {name} yourself", "Better to own the hunter than be hunted.", 0, { cost = 0.9, who = p, keep = true, att = 3, follower = true, thread = { "follower", 4, 7 }, out = "{name} considers, then shakes your hand. \"The other client paid less,\" they say.", fact = "You hired the bounty hunter {name}." }),
			C("Run", "Out the back, now.", 0, { out = "You are out the back window before the tea is poured. The poster stays on the table." }),
			C("Laugh", "Is that all you are worth?", -2, { rep = { fear = 1 }, out = "You read the price aloud and laugh. {name} rolls up the poster slowly and leaves. You have frightened them more than any sword would." }),
		} }
end

SH.plea = function(r, G, w)
	local v = { place = pick(r, PLACES), time = pick(r, TIMES), threat = pick(r, { "a bandit lord who takes their grain", "a spirit beast that takes their goats, and lately their children", "a sect that takes their sons", "a ghost that will not let the river run clean" }) }
	local pw = power(G) + 0.5
	return { v = v, title = "They Have Heard of You",
		text = fill("{time}, {place}, a village elder is waiting with three nervous farmers and a basket of eggs. They have heard of a cultivator who helps people." .. NL .. NL .. "Their problem is {threat}.", v),
		list = {
			C("Defend the village", "This is what strength is for.", 6, { risk = pw, rep = { honour = 1 }, fx = { insight = 2, qi = 0.1 }, out = "It is not quick and it is not pretty, but it is done. They name a well after you.", lose = "You fail them. They bandage you anyway, which is worse.", fact = "You defended a village from {threat}." }),
			C("Teach them to defend themselves", "Help that lasts.", 5, { ins = 6, rep = { honour = 1 }, fx = { insight = 2 }, out = "A month of drills. They are terrible, then less terrible, then enough." }),
			C("Help them, for a price", "Heroes eat too.", 1, { risk = pw, fx = { stones = 0.6 }, out = "You save them and they pay you. Everyone feels slightly cheated and entirely alive.", lose = "You fail, and they pay you anyway." }),
			C("Demand tribute to protect them", "From now on, they are yours.", -8, { fx = { stones = 0.9 }, rep = { infamy = 1 }, out = "They pay. They will keep paying. You are not so different from what they feared." }),
			C("Send them to a sect", "This is what sects are for.", 1, { fx = { insight = 1 }, out = "You write a letter of introduction. Whether the sect helps is another matter." }),
			C("Leave them a talisman", "A gift, and a warning to whatever comes.", 4, { cost = 0.3, rep = { honour = 1 }, out = "The talisman will hold for a year, maybe two. Long enough for them to grow braver." }),
			C("Ask what really happened", "Stories like this always have a second half.", 0, { fx = { insight = 2 }, out = "The second half is about a well they poisoned themselves, years ago. You decide what to do with that." }),
			C("Refuse", "You cannot save everyone.", -2, { out = "You cannot save everyone. You walk past the well they would have named after you." }),
			C("Eat the eggs and leave", "They did offer.", -4, { fx = { hp = 1 }, out = "Good eggs. You do not look back at the village. It does not look back at you either." }),
		} }
end

SH.follower = function(r, G, w, p) return SH.again(r, G, w, p) end

-- ═══════════════════════════════════════════ advancing and building
local FRESH = { { "need", 3 }, { "ambush", 2 }, { "merchant", 2 }, { "ruin", 2 }, { "dispute", 2 }, { "beast", 2 }, { "omen", 1.5 } }
function Gen.advance(G)
	local w = Gen.world(G)
	w.n += 1
	local r = Random.new(w.seed + w.n * 104729)
	local cur = { seed = r:NextInteger(1, 1000000000) }
	if w.force then cur.shape = w.force; w.force = nil end
	if not cur.shape then          -- a consequence that has come due
		for i, t in ipairs(w.threads) do
			if w.n >= (t.due or 0) and (not t.who or w.people[t.who]) and (t.kind ~= "follower" or w.follower == t.who) then cur.shape = t.kind; cur.who = t.who; table.remove(w.threads, i); break end
		end
	end
	if w.n % 4 == 0 then for k, x in pairs(w.rep) do if x > 0 then w.rep[k] = x - 1 end end end          -- the road forgets, slowly
	if not cur.shape and (w.rep.infamy or 0) >= 3 and r:NextNumber() < 0.12 then cur.shape = "bounty"; w.rep.infamy -= 1 end
	if not cur.shape and (w.rep.honour or 0) >= 3 and r:NextNumber() < 0.1 then cur.shape = "plea"; w.rep.honour -= 1 end
	if not cur.shape then          -- someone you already know
		local ids = {}; for id, p in pairs(w.people) do if p.alive and w.n - (p.seen or p.met or 0) >= 3 then table.insert(ids, id) end end; table.sort(ids)
		if #ids > 0 and r:NextNumber() < 0.22 then cur.shape = "again"; cur.who = ids[r:NextInteger(1, #ids)] end
	end
	if not cur.shape then
		local tot = 0; for _, f in ipairs(FRESH) do if f[1] ~= w.lastShape then tot += f[2] end end
		local x = r:NextNumber() * tot
		for _, f in ipairs(FRESH) do if f[1] ~= w.lastShape then x -= f[2]; if x <= 0 then cur.shape = f[1]; break end end end
		cur.shape = cur.shape or "need"
	end
	if cur.who and w.people[cur.who] then w.people[cur.who].seen = w.n end
	w.cur = cur; w.lastShape = cur.shape
end

-- part 61: what takes cultivation says so. 1 = Awakened Body, 2 = Qi Condensed
local LOCK = { ["Heal them with your own Qi"] = { 1, "You have no Qi of your own to give yet." }, ["Drink what is left of their Qi"] = { 1, "You wouldn't know what to do with it." }, ["Let your aura fall on them"] = { 2, "You haven't got an aura. You'd only be standing there." },
	["Exorcise it"] = { 1, "It would take more than words." }, ["Pay it with Qi"] = { 1, "You have no Qi of your own to pay with." }, ["Break the seals and go deeper"] = { 1, "The seals don't notice a mortal's hands." }, ["Take it into yourself"] = { 1, "There is nowhere in you yet to put it." } }
local function finish(G, list, v)
	local out = {}
	for _, c in ipairs(list) do if c then
		local g = c.gen
		c.title = fill(c.title, v); c.desc = fill(c.desc, v); c.recap = c.desc
		g.out = fill(g.out, v); g.lose = fill(g.lose, v); g.fact = fill(g.fact, v)
		if g.risk then c.desc = c.desc .. ("  Risky: about %d%%."):format(math.floor(chance(G, g.risk) * 100 + 0.5)) end
		local need, ins = g.cost and math.floor(g.cost * scale(G)) or nil, g.ins
		g.costN = need
		if need then c.desc = c.desc .. "  Costs " .. core().fmt(need) .. " stones." end
		if need or ins then
			c.gate = function(G2) return (not need or (G2.spiritStones or 0) >= need) and (not ins or (G2.insight or 0) >= ins) end
			c.gateWhy = function(G2) if need and (G2.spiritStones or 0) < need then return "Needs " .. core().fmt(need) .. " Spirit Stones" end; return "Needs " .. ins .. " Insight" end
		end
		local lk = LOCK[c.title]
		if lk then
			local g0, w0 = c.gate, c.gateWhy
			c.gate = function(G2) return (G2.majorRealm or 0) >= lk[1] and (not g0 or g0(G2)) end
			c.gateWhy = function(G2) if (G2.majorRealm or 0) < lk[1] then return lk[2] .. " Reach " .. (lk[1] == 1 and "Awakened Body (the second realm)" or "Qi Condensed (the third realm)") .. " first." end; return w0 and w0(G2) or "" end
		end
		table.insert(out, c)
	end end
	return out
end

function Gen.build(G, st)
	local w = Gen.world(G)
	if not w.cur then Gen.advance(G) end
	local cur = w.cur
	local who = cur.who and w.people[cur.who]
	local fn = SH[cur.shape]
	if not fn or (cur.who and not who) then fn = SH.need end
	local ok, sc = pcall(fn, Random.new(cur.seed), G, w, who)
	if not ok or type(sc) ~= "table" then warn("XianGen " .. tostring(cur.shape) .. ": " .. tostring(sc)); sc = SH.need(Random.new(cur.seed), G, w) end
	cur.place = sc.v.place
	local pre = ""
	if w.last and w.last.text then pre = w.last.text .. ((w.last.res or "") ~= "" and (NL .. w.last.res) or "") .. NL .. NL .. "~" .. NL .. NL end
	local body = (cur.ai and cur.ai.title == sc.title and cur.ai.text) or sc.text          -- an AI rewrite of this exact scene, if XianGenAI is on
	st.title, st.branchName, st.logTitle = sc.title, sc.title, sc.title
	st.logText = pre .. body
	st.genRaw = { title = sc.title, text = sc.text, seed = cur.seed }
	local list = finish(G, sc.list, sc.v)
	table.insert(list, { noNote = true, title = "Return to your road", desc = "The unwritten road will still be here. So will everyone on it.", karma = 0, leadsTo = "__return", side = true, recap = "You went back to your road." })
	st.choices = list
	-- optional AI rewrite of the prose only (XianGenAI). Off by default; when off the remote says so and nothing is sent
	local rf = RS:FindFirstChild("XianGenAI")
	if rf and rf:GetAttribute("Enabled") and not cur.aiAsked and Gen.S then
		cur.aiAsked = true
		local want = cur.seed
		task.spawn(function()
			local ok, txt = pcall(function() return rf:InvokeServer(sc.title, sc.text) end)
			if ok and type(txt) == "string" and txt ~= "" and w.cur and w.cur.seed == want then
				w.cur.ai = { title = sc.title, text = txt }
				if G.flags and G.flags.storyStep == SID then pcall(function() require(RS:WaitForChild("XianStoryX")).render(Gen.S) end) end
			end
		end)
	end
end

-- ═══════════════════════════════════════════ a choice was made
local function commit(w, p)
	if not p then return nil end
	local rec = w.people[p.id]
	if not rec then rec = table.clone(p); w.people[p.id] = rec end
	return rec
end
function Gen.act(G, g, S)
	local w = Gen.world(G)
	if S then Gen.S = S end
	if g.op == "enter" then w.last = nil; Gen.advance(G); return end
	local X = require(RS:WaitForChild("XianStoryX"))
	local r = Random.new((w.cur and w.cur.seed or 1) + 7)
	local win = not g.risk or r:NextNumber() < chance(G, g.risk)
	local res = {}
	if g.costN then G.spiritStones = math.max(0, (G.spiritStones or 0) - g.costN); table.insert(res, "-" .. core().fmt(g.costN) .. " Spirit Stones") end
	if g.qiCost then local need = core().qiNeed(G.majorRealm or 0, G.minorRealm or 0); G.qi = math.max(0, (G.qi or 0) - need * g.qiCost); table.insert(res, ("-%d%% of a stage of Qi"):format(g.qiCost * 100)) end
	local fx = win and g.fx or (not win and g.lfx) or nil
	if fx then local ok, s = pcall(X.apply, G, fx, S); if ok and s ~= "" then table.insert(res, s) end end
	if g.hurt or not win then G.hp = math.max(1, math.floor((G.hp or 1) * (g.hurt or 0.5))); table.insert(res, "Vitality badly hurt") end
	local rec = (g.keep or g.dead or g.att or g.owes or g.follower or g.forget or g.thread) and commit(w, g.who) or (g.who and w.people[g.who.id])
	if rec then
		rec.seen = w.n
		if win then
			if g.att then rec.att = math.clamp((rec.att or 0) + g.att, -9, 9) end
			if g.owes then rec.owes = (rec.owes or 0) + g.owes end
			if g.dead then
				rec.alive = false; rec.where = w.cur and w.cur.place or nil
				if w.follower == rec.id then w.follower = nil end
				if rec.kin then table.insert(w.threads, { kind = "revenge", due = w.n + r:NextInteger(3, 6), who = rec.id }) end
			end
			if g.follower then w.follower = rec.id end
			if g.forget then w.people[rec.id] = nil; if w.follower == rec.id then w.follower = nil end end
		else rec.att = math.clamp((rec.att or 0) - 1, -9, 9) end
	end
	if win and g.also and g.also.p then local a = commit(w, g.also.p); a.seen = w.n; a.att = math.clamp((a.att or 0) + (g.also.att or 0), -9, 9) end
	if win and g.thread then local t = g.thread; local who = t[4] or (rec and rec.id); if not who or w.people[who] then table.insert(w.threads, { kind = t[1], due = w.n + r:NextInteger(t[2], t[3]), who = who }) end end
	while #w.threads > 8 do table.remove(w.threads, 1) end
	if win and g.rep then for k, d in pairs(g.rep) do w.rep[k] = math.max(0, (w.rep[k] or 0) + d) end end
	if win and g.flag then G.flags = G.flags or {}; G.flags[g.flag] = true end
	if win then fact(w, g.fact) end
	if win and g.next then w.force = g.next end
	w.last = { text = win and g.out or (g.lose or "It goes badly."), res = table.concat(res, "   ") }
	prune(w)
	if S then pcall(S.recalcHp); pcall(S.updateSidebar) end
	Gen.advance(G)
end

-- ═══════════════════════════════════════════ the memory echoes into the hand-written story
-- One line, at most, appended to a main chapter: someone you met is seen again, your reputation arrives first, a grave you made.
function Gen.echo(G, step)
	local w = G.world
	if type(w) ~= "table" or not step or step.side or step.gen or not step.id then return nil end
	local h = hash(step.id .. "|" .. tostring(w.seed or 0))
	if h % 3 ~= 0 then return nil end
	local ids = {}; for id in pairs(w.people or {}) do table.insert(ids, id) end; table.sort(ids)
	local L = {}
	if #ids > 0 then
		local p = w.people[ids[h % #ids + 1]]
		local lab = (KBY[p.kind] or { label = "someone" }).label
		if not p.alive then table.insert(L, { "Somewhere at the back of your mind, " .. p.name .. " is still lying " .. (p.where or "on the road") .. ". You did that. The thought arrives uninvited, and stays a while.", "Because you killed " .. p.name })
		elseif w.follower == p.id then table.insert(L, { p.name .. " walks a step behind you through all of this, saying nothing, missing nothing.", "Because " .. p.name .. " chose to follow you" })
		elseif (p.att or 0) >= 3 then table.insert(L, { "In the crowd you think you see " .. p.name .. ", " .. lab .. ". They raise a hand to you before the crowd closes.", "Because you were good to " .. p.name })
		elseif (p.att or 0) <= -3 then table.insert(L, { "For a moment you feel eyes on your back. " .. p.name .. " has not forgotten you. You have not forgotten them either.", "Because you wronged " .. p.name }) end
	end
	local rp = w.rep or {}
	if (rp.infamy or 0) >= 3 then table.insert(L, { "People here have heard of you. They step out of your way, and they do not meet your eyes.", "Because of your infamy" }) end
	if (rp.honour or 0) >= 3 then table.insert(L, { "Someone here has heard of you. An old woman presses a warm bun into your hand and will not take a coin.", "Because of your good name" }) end
	if (rp.fear or 0) >= 4 then table.insert(L, { "A child sees you and is pulled indoors. The shutter closes very quietly.", "Because people fear you" }) end
	if #L == 0 then return nil end
	local e = L[(h // 3) % #L + 1]
	return e[1], e[2]          -- v18: the line, and a tag that names the deed it remembers
end

-- ═══════════════════════════════════════════ install: the step, and the doors off the main road
local ENTRY = { "Step off the road for a while", "Follow a path that is not on any map", "Take the long way round", "Wander, and see what finds you", "Turn down the side track" }
function Gen.install(STEPS)
	local st = STEPS[SID] or {}
	st.id = SID; st.gen = true; st.side = true; st.tenDone = true; st.noLoops = true; st.noInstants = true          -- the scene is the whole page: no generic loops or instants
	st.title = st.title or "The Unwritten Road"; st.branchName = st.branchName or st.title
	st.arcTitle = "The Unwritten Road"; st.location = "unwritten_road"
	st.logText = st.logText or "The road unspools ahead of you."; st.choices = st.choices or {}
	st.route = function(G) Gen.build(G, st); return SID end
	st.regen = function(G) Gen.build(G, st) end
	STEPS[SID] = st
	local doors = 0
	for id, s in pairs(STEPS) do
		if type(s) == "table" and type(id) == "string" and s.tenDone and not s.side and not s.arcTitle and not s.router and type(s.choices) == "table" then
			local has = false; for _, c in ipairs(s.choices) do if c.genEntry then has = true end end
			if has then doors += 1
			elseif hash(id) % 2 == 0 then
				for _, c in ipairs(s.choices) do
					if c.filler and c.leadsTo and c.leadsTo ~= SID and c.leadsTo ~= "__return" then
						c.genEntry = true; c.ret = id; c.leadsTo = SID; c.gen = { op = "enter" }; c.side = true          -- a detour: you come back to this chapter, so it can never skip a gate
						c.req, c.gate, c.gateWhy, c.flag, c.lockFlag, c.fx, c.major, c.npc, c.hidden, c.karma = nil, nil, nil, nil, nil, nil, nil, nil, nil, 0          -- always open, changes nothing in the main story
						c.title = ENTRY[hash(id .. "e") % #ENTRY + 1]
						c.desc = "An unwritten road: people, trouble and luck, built from what you have done. You can come back here any time."; c.recap = "You left the road at the place where nobody had written down what came next."; c.rulesDesc = true
						doors += 1; break
					end
				end
			end
		end
	end
	return doors
end
Gen.SHAPES = SH
function Gen.label(kind) return (KBY[kind] or { label = "someone" }).label end          -- v18: for the Chronicle
return Gen
