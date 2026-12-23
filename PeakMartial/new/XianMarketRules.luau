-- XianMarketRules (v28 part 58): the Lantern Market, rules only (no screen), so it can be tested without Studio.
-- WHAT THIS IS, AND WHAT IT MUST STAY: Roblox counts "exchanging in-game items of value for a game of chance" as gambling, even simulated.
-- So: playing is always free, nothing is ever staked, nothing can be lost, and every game is decided by watching, timing or thinking.
-- The merchant sells named goods at fixed prices. Do not add entry fees, bets, or anything bought that turns out to be random.
-- Save: numbers only, in G.counters (kept through a rebirth): mk_day, mk_jade, mk_w_<game> (wins today), mk_b_<goods> (bought today), mk_t_<game> (wins ever), mk_e_<beast>.
local K = {}
local floor, max, min = math.floor, math.max, math.min

local function C(G) G.counters = type(G.counters) == "table" and G.counters or {}; return G.counters end
local function num(G, k) return tonumber(C(G)[k]) or 0 end
K.num = num

-- ───────────────────────── the body helps. 0 for an untrained stat, 0.5 near level 18, never quite 1
K.STAT = { strength = "Strength", agility = "Agility", endurance = "Endurance", perception = "Perception", spiritRes = "Spirit resistance", qiAffinity = "Qi affinity" }
function K.ease(G, stat) local lv = tonumber(G.body and G.body[stat]) or 1; return 1 - math.exp(-max(0, lv - 1) / 25) end

K.GAMES = {
	{ id = "bowls", name = "Three Bowls", who = "Quick Auntie Lu", stat = "perception", stat2 = "agility", helps = "slows the bowls in your eyes",
		how = "One jade bead, three bowls. Watch where it goes, then touch the bowl. Three rounds, each faster.",
		say = { "\"Eyes on the bowl, not on my face. Everyone looks at the face.\"", "\"I never palm it. I don't need to.\"" } },
	{ id = "rocks", name = "The Blind Jade-Cutter", who = "Old Gao, bandaged eyes, Spirit Saw", stat = "strength", stat2 = "perception", helps = "a wider cut, and clearer hints",
		how = "Pass your hand over each rock and watch Old Gao, not the rock. Choose one. Then strike when the line crosses the seam.",
		say = { "\"I don't look at them. Looking is how you get fooled.\"", "\"Listen. No. You're breathing over it.\"" } },
	{ id = "chess", name = "Daoist Chess", who = "General Sung, retired", stat = "qiAffinity", stat2 = "perception", helps = "more whispered hints",
		how = "Xiangqi. Trap the enemy general. Touch a piece to see where it may go.",
		say = { "\"I lost a war once. I have not lost a chess game since. I'd have preferred it the other way round.\"", "\"Take your time. I have retired.\"" } },
	{ id = "bones", name = "Spirit Bones", who = "The house of Nine Lanterns", stat = "qiAffinity", stat2 = "spiritRes", helps = "slower bones, and a sleepier array",
		how = "Three bones carved from spirit beasts keep turning. Settle each with a touch of Qi to make the pattern asked for. Never while the array's eye is open.",
		say = { "\"Everybody nudges them. The art is in not being seen.\"", "\"The array has eyes. It also blinks.\"" } },
	{ id = "cauldron", name = "Sealed Cauldrons", who = "The Masked Alchemist", stat = "spiritRes", stat2 = "endurance", helps = "slows the pressure",
		how = "The smoke in her brazier shows which Qi is calm. Vent that valve and no other. Seven good vents and the furnace opens.",
		say = { "\"Red is fire. Green is poison. Gold is yang. Everything else is my own business.\"", "\"It's a failed batch. That only means nobody knows what it is.\"" } },
	{ id = "egg", name = "The Egg Altar", who = "The Pit-Master", stat = "endurance", stat2 = "agility", helps = "a wider safe warmth",
		how = "Hold to pour in Qi, let go to cool. Keep the warmth inside the golden band until it hatches. You may open it early.",
		say = { "\"Gold cracks, good. Red cracks, stop.\"", "\"It can hear you. Don't swear at it.\"" } },
	{ id = "relic", name = "The Soul-Lamp", who = "The Whispering Broker", stat = "perception", stat2 = "qiAffinity", helps = "you see more of the real one's aura",
		how = "Six rusted things, one of them real. Look at each, and mind what the Broker says. Then hold it under the lamp until the rust burns off.",
		say = { "\"Fresh from an Immortal's tomb! Nearly all of it!\"", "\"I would never lie to you about the good ones.\"" } },
	{ id = "cages", name = "The Tasters", who = "The Pit-Master's two assistants", stat = "agility", stat2 = "perception", helps = "you catch smaller flinches",
		how = "Four covered cages. The assistants carry them past each other, and lean away from the worst. Name it. Three rounds.",
		say = { "\"We're not scared,\" says one of them, from behind the other.", "\"It's asleep,\" they say, in different voices." } },
	{ id = "pond", name = "The Still Pond", who = "Uncle Heron, who hasn't moved since spring", stat = "endurance", stat2 = "spiritRes", helps = "the fish rest for longer", will = true,
		how = "Hold out your hand over the water, and wait. The carp will come, and turn away, and come again. Touch only when it lies still in the ring and shines.",
		say = { "\"...\" says Uncle Heron.", "\"Most of them only wanted to be quick,\" he says, some time later." } },
}
K.BY = {}; for _, g in ipairs(K.GAMES) do K.BY[g.id] = g end

-- ───────────────────────── the day
K.FULL = 3          -- wins a day, in each game, that pay in full. After that it's for fun, and a few stones
function K.today(G, now)
	local d = floor((now or os.time()) / 86400)
	if num(G, "mk_day") ~= d then
		local c = C(G); for k in pairs(c) do if type(k) == "string" and (k:match("^mk_w_") or k:match("^mk_b_")) then c[k] = nil end end
		c.mk_day = d
	end
	return d
end
function K.left(G, id) K.today(G); return max(0, K.FULL - num(G, "mk_w_" .. id)) end

-- one "unit" of stones is what a small story reward pays at your realm
function K.unit(G) return 60 * 2.2 ^ min(tonumber(G.majorRealm) or 0, 20) end
K.GRADE = { "Well played", "Finely done", "Flawless" }
-- chess: you choose who you sit down against. The harder the table, the more it pays
-- depth = how many moves ahead he looks; noise = how loosely he judges; slip = how often he plays any old move
K.CHESS = {
	{ id = 1, name = "Courtyard", who = "His grandson, who has just learned", depth = 1, noise = 30, slip = 0.3, mult = 1, jade = 1 },
	{ id = 2, name = "Garrison", who = "General Sung, with his eyes on his tea", depth = 1, noise = 6, slip = 0, mult = 2, jade = 2 },
	{ id = 3, name = "Campaign", who = "General Sung, sitting up straight", depth = 2, noise = 3, slip = 0, mult = 4, jade = 3 },
	{ id = 4, name = "Last Stand", who = "General Sung, as he was", depth = 3, noise = 1, slip = 0, mult = 8, jade = 5 },
}
function K.think(b, s, lv, rnd, breathe)
	local L = K.CHESS[lv]
	if L.slip > 0 and rnd:NextNumber() < L.slip then local ms = K.X.moves(b, s); return #ms > 0 and ms[rnd:NextInteger(1, #ms)] or nil end
	return (K.X.think(b, s, L.depth, rnd, breathe, L.noise))
end
-- the stones a win would give, for showing on the table before you sit down
function K.worth(G, id, grade, income, lv)
	return floor(({ 4, 6, 9 })[grade] * K.unit(G) * (income or 1) * (lv and K.CHESS[lv].mult or 1) * (K.left(G, id) > 0 and 1 or 0.2) * (G.flags and G.flags.hard and 0.6 or 1))
end
-- what a win gives. grade 1 to 3, lv = the chess table. Returns a list of lines. Losing gives nothing and takes nothing.
function K.pay(G, id, grade, income, lv)
	grade = math.clamp(floor(grade), 1, 3)
	local full, n = K.left(G, id) > 0, K.worth(G, id, grade, income, lv)
	local c = C(G); c["mk_w_" .. id] = num(G, "mk_w_" .. id) + 1; c["mk_t_" .. id] = num(G, "mk_t_" .. id) + 1
	G.spiritStones = (tonumber(G.spiritStones) or 0) + n
	local got = { { "stones", n } }
	if full then local j = lv and K.CHESS[lv].jade or grade; c.mk_jade = num(G, "mk_jade") + j; table.insert(got, { "jade", j }) end
	return got, full
end

-- ───────────────────────── the stall: named goods, fixed prices. cur: "stones" (units) or "jade" (market jade, only won here, never sold for Robux)
local function herbs(list) return function(G) G.alchemy = G.alchemy or { pillsCrafted = 0 }; local a = G.alchemy; a.ingredients = a.ingredients or {}; for h, n in pairs(list) do a.ingredients[h] = (a.ingredients[h] or 0) + n end end end
local function reroll(k) return function(G) G[k] = (tonumber(G[k]) or 0) + 1 end end
K.STOCK = {
	{ id = "tea", name = "Pot of ginger tea", what = "Full vitality", cur = "stones", cost = 3, day = 10, give = function(G) G.hp = G.hpMax or G.hp end },
	{ id = "slip", name = "Second-hand jade slip", what = "+10 Insight", cur = "stones", cost = 8, day = 3, give = function(G) G.insight = min(tonumber(G.insightMax) or 50, (tonumber(G.insight) or 0) + 10) end },
	{ id = "herb1", name = "Bundle of field herbs", what = "3 Spirit Herb, 2 Fire Root, 1 Ice Petal", cur = "stones", cost = 6, day = 5, give = herbs({ ["Spirit Herb"] = 3, ["Fire Root"] = 2, ["Ice Petal"] = 1 }) },
	{ id = "herb2", name = "Box of night herbs", what = "2 Moon Lotus, 1 Thunder Moss, 1 Blood Ginseng", cur = "stones", cost = 14, day = 3, give = herbs({ ["Moon Lotus"] = 2, ["Thunder Moss"] = 1, ["Blood Ginseng"] = 1 }) },
	{ id = "trib", name = "Tribulation Pill", what = "+12% on your next realm breakthrough", cur = "stones", cost = 25, day = 1, give = function(G) G.breakPill = (tonumber(G.breakPill) or 0) + 0.12 end },
	{ id = "el", name = "Element reroll", what = "One roll for an element", cur = "jade", cost = 5, day = 2, give = reroll("elementRerolls") },
	{ id = "wp", name = "Weapon reroll", what = "One roll for a weapon soul", cur = "jade", cost = 8, day = 1, give = reroll("weaponRerolls") },
	{ id = "bl", name = "Bloodline reroll", what = "One roll for a bloodline", cur = "jade", cost = 10, day = 1, give = reroll("bloodlineRerolls") },
	{ id = "cl", name = "Clan reroll", what = "One roll for a clan", cur = "jade", cost = 10, day = 1, give = reroll("clanRerolls") },
	{ id = "body", name = "Body Tempering Pill", what = "+1 to every body stat", cur = "jade", cost = 12, day = 1, give = function(G) G.body = G.body or {}; for s in pairs(K.STAT) do G.body[s] = (tonumber(G.body[s]) or 1) + 1 end end },
	{ id = "star", name = "Pinch of Star Sand", what = "1 Star Sand, 1 Void Essence", cur = "jade", cost = 6, day = 2, give = herbs({ ["Star Sand"] = 1, ["Void Essence"] = 1 }) },
}
K.GOODS = {}; for _, s in ipairs(K.STOCK) do K.GOODS[s.id] = s end
function K.price(G, s) return s.cur == "jade" and s.cost or floor(s.cost * K.unit(G) * (G.flags and G.flags.hard and 1.5 or 1)) end
function K.stockLeft(G, s) K.today(G); return max(0, s.day - num(G, "mk_b_" .. s.id)) end
function K.buy(G, id)
	local s = K.GOODS[id]; if not s then return false, "The stall doesn't sell that" end
	if K.stockLeft(G, s) <= 0 then return false, "Sold out until tomorrow" end
	local p, c = K.price(G, s), C(G)
	if s.cur == "jade" then if num(G, "mk_jade") < p then return false, "Needs " .. p .. " market jade" end; c.mk_jade = num(G, "mk_jade") - p
	else if (tonumber(G.spiritStones) or 0) < p then return false, "Not enough Spirit Stones" end; G.spiritStones -= p end
	c["mk_b_" .. id] = num(G, "mk_b_" .. id) + 1
	s.give(G)
	return true
end
-- the Fence: buys any herb at 70% of its market price, no questions
K.HERBS = { ["Spirit Herb"] = 1, ["Fire Root"] = 1.5, ["Ice Petal"] = 2.5, ["Moon Lotus"] = 3, ["Thunder Moss"] = 5, ["Blood Ginseng"] = 6, ["Void Essence"] = 10, ["Star Sand"] = 14, ["Dragon Tear"] = 25, ["Phoenix Plume"] = 40 }
function K.fencePrice(G, h) return floor(floor((K.HERBS[h] or 0) * 40 * 2.2 ^ min(tonumber(G.majorRealm) or 0, 20)) * 0.7) end
function K.fence(G, h)
	local a = G.alchemy and G.alchemy.ingredients; if not a or (a[h] or 0) < 1 or not K.HERBS[h] then return 0 end
	local p = K.fencePrice(G, h); a[h] -= 1; G.spiritStones = (tonumber(G.spiritStones) or 0) + p; return p
end

-- ───────────────────────── how each round is laid out (rnd = Random)
-- bowls: the swaps, and where the bead ends
function K.bowls(G, round, rnd)
	local e = max(K.ease(G, "perception"), K.ease(G, "agility") * 0.7)
	local n = round == 3 and 4 or 3
	local at = rnd:NextInteger(1, n); local s, pos = {}, at
	for _ = 1, 4 + round * 2 do local a = rnd:NextInteger(1, n); local b = (a - 1 + rnd:NextInteger(1, n - 1)) % n + 1; table.insert(s, { a, b }); if pos == a then pos = b elseif pos == b then pos = a end end
	return { n = n, start = at, swaps = s, stop = pos, time = ({ 0.46, 0.34, 0.27 })[round] * (1 + 0.9 * e) }
end
-- rocks: grade 0 (dull) to 3. Exactly one is a 3. twitch = how much Old Gao's fingers move over it, 0..1
function K.rocks(G, rnd)
	local g = { 0, 0, 1, 2, 3 }; for i = #g, 2, -1 do local j = rnd:NextInteger(1, i); g[i], g[j] = g[j], g[i] end
	local e = K.ease(G, "perception"); local tw = {}
	for i, x in ipairs(g) do tw[i] = ({ [0] = 0, 0.12, 0.3, 0.55 })[x] * (1 + 0.8 * e) end
	return { grade = g, twitch = tw, zone = 0.11 * (1 + 1.4 * K.ease(G, "strength")), speed = 0.95 }
end
-- how the cut went: rock grade (0..3) and clean strikes (0..3) -> grade of the win, 0 = only dust
function K.cut(rock, clean) if rock == 0 or clean == 0 then return 0 end; return math.clamp(floor((rock + clean) / 2), 1, 3) end
-- bones: what is asked for
K.PATTERN = {
	{ "Three alike", function(a, b, c) return a == b and b == c end }, { "Three in a row", function(a, b, c) local t = { a, b, c }; table.sort(t); return t[2] == t[1] + 1 and t[3] == t[2] + 1 end },
	{ "Fifteen or more", function(a, b, c) return a + b + c >= 15 end }, { "Six or less", function(a, b, c) return a + b + c <= 6 end }, { "All odd, none alike", function(a, b, c) return a % 2 == 1 and b % 2 == 1 and c % 2 == 1 and a ~= b and b ~= c and a ~= c end },
	{ "All even, none alike", function(a, b, c) return a % 2 == 0 and b % 2 == 0 and c % 2 == 0 and a ~= b and b ~= c and a ~= c end },
}
function K.bones(G, rnd) return { face = 0.42 * (1 + 0.8 * K.ease(G, "qiAffinity")), shut = 1.5 * (1 + 0.7 * K.ease(G, "spiritRes")), open = 1.1, warn = 0.35, pattern = K.PATTERN[rnd:NextInteger(1, #K.PATTERN)] } end
-- cauldron: pressure a second; a good vent, a bad vent; how long one smoke lasts
function K.cauldron(G) local e = max(K.ease(G, "spiritRes"), K.ease(G, "endurance") * 0.8); return { rise = 0.105 * (1 - 0.45 * e), good = 0.17, bad = 0.2, smoke = 2.3 * (1 + 0.5 * e), need = 7 } end
-- egg: warmth 0..1, a band that drifts; time in the band fills the shell's light
function K.egg(G) local e = max(K.ease(G, "endurance"), K.ease(G, "agility") * 0.7); return { band = 0.2 * (1 + 0.8 * e), up = 0.55, down = 0.4, fill = 1 / 16, crack = 0.16 * (1 - 0.4 * e) } end
function K.eggBand(t) return 0.5 + 0.2 * math.sin(t * 0.55) + 0.09 * math.sin(t * 1.37 + 1) end
function K.eggGrade(light) return light >= 0.999 and 3 or light >= 0.66 and 2 or light >= 0.33 and 1 or 0 end
K.BEAST = { { "Ash Sparrow", "Mud Tortoise", "Paper Moth", "Salt Toad" }, { "Lantern Fox", "Storm Magpie", "Jade Mantis", "Bell Carp" }, { "Moon Hare", "Ink Qilin", "Ember Roc", "Cloud Serpent" } }
-- relics: which is real, how much it shows, and what the Broker says about each (he praises rubbish and runs the real one down)
K.THING = { "Notched sabre", "Cracked jade slip", "Tarnished ring", "Bronze mirror", "Rusted bell", "Broken fan", "Clay seal", "Green-black dagger", "Iron flute", "Bent hairpin" }
K.PRAISE = { "\"An Immortal wept on this. You can see the mark.\"", "\"Three people have offered me their houses.\"", "\"Feel the age! Don't touch it. But feel it.\"", "\"This one hums at night. My wife complains.\"", "\"The last of its kind. I have two others.\"", "\"I shouldn't even show you this.\"", "\"A sect was burned down for that.\"" }
K.SCORN = { "\"That? It props the door. Move along.\"", "\"Scrap. I'd be ashamed to take your time with it.\"", "\"Ignore that one, it came with the box.\"" }
function K.relics(G, rnd)
	local pool, t = table.clone(K.THING), {}; local real = rnd:NextInteger(1, 6); local honest = {}
	local scorned = { [real] = true }; do local j; repeat j = rnd:NextInteger(1, 6) until j ~= real; scorned[j] = true end          -- he also runs down one piece of rubbish, so his scorn alone is not enough
	local pr = table.clone(K.PRAISE); local sc = table.clone(K.SCORN)
	for i = 1, 6 do t[i] = { name = table.remove(pool, rnd:NextInteger(1, #pool)), real = i == real, say = scorned[i] and table.remove(sc, rnd:NextInteger(1, #sc)) or table.remove(pr, rnd:NextInteger(1, #pr)) } end
	local e = K.ease(G, "perception")
	return { list = t, real = real, aura = 0.1 + 0.4 * e, false_ = 0.05, burn = 2.6 * (1 - 0.35 * K.ease(G, "qiAffinity")), looks = 9 + floor(5 * e) }
end
-- cages: who is worst, and how far the assistants lean from each (0..1)
function K.cages(G, round, rnd)
	local e = max(K.ease(G, "agility"), K.ease(G, "perception") * 0.7); local worst = rnd:NextInteger(1, 4); local lean = {}
	for i = 1, 4 do lean[i] = i == worst and (0.62 - 0.1 * round) * (1 + 0.6 * e) or rnd:NextNumber(0.03, 0.12 + 0.05 * round) end
	return { worst = worst, lean = lean, passes = 2, time = 0.95 - 0.12 * round }
end

-- pond: how many times the carp comes and turns away, how near it gets (0 = the middle, 1 = the bank), how long it takes over it, and how long it rests at the end
K.POND = { ring = 0.24, turns = { { 1, 2 }, { 2, 4 }, { 3, 5 } }, rest = { 1.5, 1.2, 0.95 } }
function K.pond(G, round, rnd)
	local e = max(K.ease(G, "endurance"), K.ease(G, "spiritRes") * 0.7); local t = K.POND.turns[round]; local n = rnd:NextInteger(t[1], t[2]); local list = {}
	for i = 1, n do list[i] = { near = i == n and n > 1 and rnd:NextNumber(0.05, 0.14) or rnd:NextNumber(0.16, 0.5), time = rnd:NextNumber(1.5, 2.6) - 0.15 * round, away = rnd:NextNumber(0.9, 2.2), turn = rnd:NextNumber(-1.6, 1.6) } end
	return { turns = list, rest = K.POND.rest[round] * (1 + 0.9 * e), time = 2.2 }
end
-- Will for a win here: only for the three full prizes of the day, so it can't be ground out
function K.pondWill(grade, full) return full and ({ 1, 2, 3 })[grade] or 0 end

-- the crowd at the rocks. The Young Master always wants the dearest dud (he works here); the Desperate Loser means well and is right about half the time
K.YOUNG = { "\"This one! Wrap it! I don't even look at the price.\"", "\"My father's Ancestor would weep to hold this.\"", "\"Stand aside. I have an eye for quality.\"" }
K.LOSER = { "\"That one's warm. I swear it. I touched it on Tuesday.\"", "\"Not the big one. Never the big one. The one with the vein.\"", "\"I dreamed about that one. Twice.\"" }
function K.crowd(rk, rnd)
	local dud, good, any = {}, nil, rnd:NextInteger(1, #rk.grade)
	for i, g in ipairs(rk.grade) do if g == 0 then table.insert(dud, i) elseif g == 3 then good = i end end
	return { young = dud[rnd:NextInteger(1, #dud)], youngSay = K.YOUNG[rnd:NextInteger(1, #K.YOUNG)], loser = rnd:NextNumber() < 0.45 and good or any, loserSay = K.LOSER[rnd:NextInteger(1, #K.LOSER)] }
end

-- ═════════════════════════ XIANGQI. b[1..90], row 1 = Black's back rank, row 10 = Red's (you). Red > 0, Black < 0.
local X = {}; K.X = X
local KING, ADV, ELE, HOR, ROO, CAN, PAW = 1, 2, 3, 4, 5, 6, 7
X.RED = { "帥", "仕", "相", "傌", "俥", "炮", "兵" }; X.BLACK = { "將", "士", "象", "馬", "車", "砲", "卒" }
X.NAME = { "General", "Advisor", "Elephant", "Horse", "Chariot", "Cannon", "Soldier" }
X.RULE = { "One step, inside the palace. Generals may never face each other on an open file.", "One step diagonally, inside the palace.", "Two steps diagonally. It can't cross the river or jump.", "One step straight, then one out diagonally. A piece beside it blocks its leg.",
	"Any distance in a straight line.", "Moves like the chariot. To capture it must jump over exactly one piece.", "One step forward. Across the river, sideways too. Never back." }
function X.at(r, c) return (r - 1) * 9 + c end
function X.rc(i) return (i - 1) // 9 + 1, (i - 1) % 9 + 1 end
function X.new()
	local b = table.create(90, 0); local back = { 5, 4, 3, 2, 1, 2, 3, 4, 5 }
	for c = 1, 9 do b[c] = -back[c]; b[81 + c] = back[c] end
	b[X.at(3, 2)], b[X.at(3, 8)], b[X.at(8, 2)], b[X.at(8, 8)] = -CAN, -CAN, CAN, CAN
	for c = 1, 9, 2 do b[X.at(4, c)] = -PAW; b[X.at(7, c)] = PAW end
	return b
end
local ORTH, DIAG = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }, { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local LEG = { { 1, 0, 2, 1 }, { 1, 0, 2, -1 }, { -1, 0, -2, 1 }, { -1, 0, -2, -1 }, { 0, 1, 1, 2 }, { 0, 1, -1, 2 }, { 0, -1, 1, -2 }, { 0, -1, -1, -2 } }
local function palace(r, c, s) return c >= 4 and c <= 6 and (s > 0 and r >= 8 or s < 0 and r <= 3) end
-- every move the piece can make, before asking whether it leaves its own general open. Appends from*100+to
function X.piece(b, i, out)
	local p = b[i]; local s = p > 0 and 1 or -1; local k = p * s; local r, c = (i - 1) // 9 + 1, (i - 1) % 9 + 1
	local function try(r2, c2) if r2 >= 1 and r2 <= 10 and c2 >= 1 and c2 <= 9 then local j = (r2 - 1) * 9 + c2; if b[j] * s <= 0 then out[#out + 1] = i * 100 + j end end end
	if k == KING then for _, d in ipairs(ORTH) do if palace(r + d[1], c + d[2], s) then try(r + d[1], c + d[2]) end end
	elseif k == ADV then for _, d in ipairs(DIAG) do if palace(r + d[1], c + d[2], s) then try(r + d[1], c + d[2]) end end
	elseif k == ELE then for _, d in ipairs(DIAG) do local r2, c2 = r + 2 * d[1], c + 2 * d[2]; if c2 >= 1 and c2 <= 9 and (s > 0 and r2 >= 6 and r2 <= 10 or s < 0 and r2 <= 5 and r2 >= 1) and b[(r + d[1] - 1) * 9 + c + d[2]] == 0 then try(r2, c2) end end
	elseif k == HOR then for _, d in ipairs(LEG) do local lr, lc = r + d[1], c + d[2]; if lr >= 1 and lr <= 10 and lc >= 1 and lc <= 9 and b[(lr - 1) * 9 + lc] == 0 then try(r + d[3], c + d[4]) end end
	elseif k == PAW then try(r - s, c); if s > 0 and r <= 5 or s < 0 and r >= 6 then try(r, c - 1); try(r, c + 1) end
	else
		for _, d in ipairs(ORTH) do
			local r2, c2, jumped = r + d[1], c + d[2], false
			while r2 >= 1 and r2 <= 10 and c2 >= 1 and c2 <= 9 do
				local j = (r2 - 1) * 9 + c2; local q = b[j]
				if k == ROO then if q * s <= 0 then out[#out + 1] = i * 100 + j end; if q ~= 0 then break end
				elseif not jumped then if q == 0 then out[#out + 1] = i * 100 + j else jumped = true end
				elseif q ~= 0 then if q * s < 0 then out[#out + 1] = i * 100 + j end; break end
				r2 += d[1]; c2 += d[2]
			end
		end
	end
end
-- is side s's general under attack (or facing the other general)?
function X.check(b, s)
	local ki; for i = 1, 90 do if b[i] == s then ki = i break end end
	if not ki then return true end
	local r, c = (ki - 1) // 9 + 1, (ki - 1) % 9 + 1
	for _, d in ipairs(ORTH) do
		local r2, c2, n = r + d[1], c + d[2], 0
		while r2 >= 1 and r2 <= 10 and c2 >= 1 and c2 <= 9 do
			local q = b[(r2 - 1) * 9 + c2] * -s
			if q ~= 0 then n += 1
				if n == 1 then if q == ROO or (q == KING and d[2] == 0) then return true end
					if q == PAW and math.abs(r2 - r) + math.abs(c2 - c) == 1 and (d[2] ~= 0 or d[1] == -s) then return true end
				elseif n == 2 then if q == CAN then return true end; break end
			end
			r2 += d[1]; c2 += d[2]
		end
	end
	for _, d in ipairs(LEG) do          -- a horse at (r + d3, c + d4): its leg is the square beside IT, on the diagonal toward the general
		local hr, hc = r + d[3], c + d[4]
		if hr >= 1 and hr <= 10 and hc >= 1 and hc <= 9 and b[(hr - 1) * 9 + hc] == -s * HOR then
			local lr, lc = hr, hc; if math.abs(d[3]) == 2 then lr = hr - (d[3] > 0 and 1 or -1) else lc = hc - (d[4] > 0 and 1 or -1) end
			if b[(lr - 1) * 9 + lc] == 0 then return true end
		end
	end
	return false
end
function X.moves(b, s, from)
	local raw, out = {}, {}
	for i = from or 1, from or 90 do if b[i] * s > 0 then X.piece(b, i, raw) end end
	for _, m in ipairs(raw) do local a, z = m // 100, m % 100; local t = b[z]; b[z] = b[a]; b[a] = 0; if not X.check(b, s) then out[#out + 1] = m end; b[a] = b[z]; b[z] = t end
	return out
end
function X.play(b, m) local a, z = m // 100, m % 100; local t = b[z]; b[z] = b[a]; b[a] = 0; return t end
local VAL = { 10000, 20, 20, 42, 95, 48, 10 }
local function eval(b)          -- + is good for Red
	local v = 0
	for i = 1, 90 do local p = b[i]; if p ~= 0 then
		local s = p > 0 and 1 or -1; local k = p * s; local r, c = (i - 1) // 9 + 1, (i - 1) % 9 + 1; local adv = s > 0 and 10 - r or r - 1; local mid = 4 - math.abs(c - 5)
		local x = VAL[k]; if k == PAW then x += (adv >= 5 and adv <= 8) and 8 + mid * 2 or 0 elseif k == HOR then x += mid + min(adv, 6) elseif k == ROO then x += mid + (adv > 0 and 3 or 0) elseif k == CAN then x += mid * 1.5 end
		v += x * s
	end end
	return v
end
X.eval = eval
-- the best move for side s. depth 1 to 3. breathe() is called often, so a screen can keep drawing
function X.think(b, s, depth, rnd, breathe, noise)
	noise = rnd and (noise or 3) or 0
	local nodes = 0
	local function order(ms) table.sort(ms, function(m, n) local x, y = math.abs(b[m % 100]), math.abs(b[n % 100]); local vx, vy = x > 0 and VAL[x] - VAL[math.abs(b[m // 100])] / 100 or -1, y > 0 and VAL[y] - VAL[math.abs(b[n // 100])] / 100 or -1; if vx == vy then return m < n end; return vx > vy end) end
	local function search(side, d, lo, hi, quiet)
		nodes += 1; if breathe and nodes % 60 == 0 then breathe() end
		local raw = {}; for i = 1, 90 do if b[i] * side > 0 then X.piece(b, i, raw) end end
		if d <= 0 then
			local stand = eval(b) * side; if stand >= hi or quiet <= 0 then return stand end; lo = max(lo, stand)
			local caps = {}; for _, m in ipairs(raw) do if b[m % 100] ~= 0 then caps[#caps + 1] = m end end; raw = caps
		end
		order(raw)
		local best = d <= 0 and lo or -99999
		for _, m in ipairs(raw) do
			local a, z = m // 100, m % 100; local t = b[z]
			if t == -side then return 90000 + d end
			b[z] = b[a]; b[a] = 0
			local v = -search(-side, d - 1, -hi, -lo, d <= 0 and quiet - 1 or quiet)
			b[a] = b[z]; b[z] = t
			if v > best then best = v end; if v > lo then lo = v end; if lo >= hi then break end
		end
		return best
	end
	local ms = X.moves(b, s); if #ms == 0 then return nil end; order(ms)
	local top, pick = -math.huge, nil
	for _, m in ipairs(ms) do
		local t = X.play(b, m); local v = -search(-s, depth - 1, -math.huge, -(top - noise - 1), 2); X.play(b, (m % 100) * 100 + m // 100); b[m % 100] = t
		v += noise > 0 and rnd:NextNumber(0, noise) or 0
		if v > top then top, pick = v, m end
	end
	return pick, top, nodes
end
return K
