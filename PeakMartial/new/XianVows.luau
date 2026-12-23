-- XianVows (v28 part 62): two ways to train Will without choosing a Will choice. Rules only, nothing is drawn here (see XianVowPage).
--   * BREATH: a ring breathes, and you breathe with it. The longer you stay steady, the more Will. Three sittings a day count
--   * THE VOW: one small promise a day, kept over your next choices in the story. Keeping it builds Will, breaking it costs some
-- Saved in G.flags.steady = { vow, left, have, day, last, streak, kept, lost, bd, bn, best, prev }
local RS = game:GetService("ReplicatedStorage")
local V = {}

local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
function V.today() return math.floor(os.time() / 86400) end
function V.get(G)
	local f = F(G); if type(f.steady) ~= "table" then f.steady = {} end
	local s = f.steady
	for _, k in ipairs({ "left", "have", "streak", "kept", "lost", "bn", "best" }) do s[k] = tonumber(s[k]) or 0 end
	for _, k in ipairs({ "day", "last", "bd" }) do s[k] = tonumber(s[k]) or -9 end
	if s.vow and not V.BY[s.vow] then s.vow = nil end
	return s
end
local function grow(G, S, n, why) local ok, e = pcall(function() require(RS.XianWill).grow(G, S, n, why) end); if not ok then warn("XianVows: " .. tostring(e)) end end

-- ═════════════════════════════════════ BREATH
V.SITS = 3                             -- sittings a day that build Will; after that it is only practice
V.MARKS = { 10, 25, 45, 60 }           -- seconds held for each step
V.GAIN = { 1, 2, 3, 4 }                -- Will for each step
V.LEN = 60
V.JOLTS = { 13, 24, 34, 43, 51 }       -- something happens, and your breath jumps
local B = {}; V.B = B
function B.help(G) local e = math.max(1, tonumber(G.body and G.body.endurance) or 1); return (e - 1) / (e + 24) end          -- Endurance: 0 for a beginner, never quite 1
function B.new(help) return { t = 0, ph = 0, r = 0.23, v = 0, calm = 1, help = help or 0, c = 0.23, w = 0.14, jolt = 0, k = 1, n = 0 } end
function B.step(s, dt, held, rnd)          -- returns true while you are still sitting
	dt = math.min(dt, 0.1)
	s.t += dt
	local far = math.min(1, s.t / V.LEN)
	local n = math.floor(s.ph / (2 * math.pi)); if n > s.n then s.n = n; s.k = 0.8 + 0.45 * (rnd and rnd() or 0.5) end          -- no two breaths are the same length
	local T = (7 - 1.8 * far) * s.k          -- one breath, in and out: it quickens as you tire
	s.ph += dt * 2 * math.pi / T
	s.c = 0.5 - 0.27 * math.cos(s.ph)
	s.w = 0.14 - 0.065 * far
	local want = ((held and 0.86 or 0.14) - s.r) * 4.6 / T
	s.v += (want - s.v) * math.min(1, dt * 7)
	local nx = V.JOLTS[s.jolt + 1]
	if nx and s.t >= nx then s.jolt += 1; s.v += (rnd and rnd() or 0.5) < 0.5 and -0.5 or 0.5; s.hit = true end
	s.r = math.clamp(s.r + s.v * dt, 0, 1)
	local off = math.abs(s.r - s.c) - s.w
	s.inside = off <= 0
	if s.inside then s.calm = math.min(1, s.calm + 0.03 * dt)
	elseif s.t > 2.5 then s.calm -= (0.24 + 2 * off) * (1 - 0.4 * s.help) * dt end
	return s.calm > 0 and s.t < V.LEN
end
function V.grade(t) local g = 0; for i, m in ipairs(V.MARKS) do if t >= m - 0.05 then g = i end end; return g end
function V.sitsLeft(G) local s = V.get(G); return s.bd == V.today() and math.max(0, V.SITS - s.bn) or V.SITS end
-- a sitting is over. Returns the Will it gave, the step reached, and whether it finished a vow
function V.sat(G, t, S)
	local s, g = V.get(G), V.grade(t)
	s.best = math.max(s.best, math.floor(t + 0.05))
	if g == 0 then return 0, 0 end          -- too short to count, so it doesn't use a sitting up either
	local n = 0
	if V.sitsLeft(G) > 0 then
		if s.bd ~= V.today() then s.bd, s.bn = V.today(), 0 end
		s.bn += 1; n = V.GAIN[g]; grow(G, S, n, "You sat and breathed, and held it.")
		local f = F(G); if (tonumber(f.mindStrain) or 0) > 0 then f.mindStrain = math.max(0, f.mindStrain - g) end
	end
	local done
	if s.vow == "breath" and g >= 2 then done = V.finish(G, S, true) end
	return n, g, done
end

V.JOLT = {
	"Your nose itches.", "A fly lands on your knee and settles in.", "Somebody shouts a name outside. It isn't yours.", "Your left foot has gone to sleep.",
	"You remember something you said to someone, years ago.", "A dog barks twice, and then thinks better of it.", "You wonder whether you shut the door.", "Your stomach has an opinion.",
	"The wind gets in under your collar.", "A drop of water falls somewhere. You wait for the next one.", "You notice your own heartbeat. It notices you.", "A bird walks past. It looks at you the way you'd look at a stump.",
	"You think: this is going well. That was a mistake.", "Somebody nearby is eating something fried.", "Your back would like a word.", "An old song comes into your head, the second line only.",
}
V.ENDS = {
	[0] = { "You open your eyes. You had it for a moment, and then you were thinking about lunch.", "It goes. It's only breathing. You've done it all your life, and never once on purpose.", "You lose the count at four, and sit there feeling watched." },
	{ "Not long. But for a little while there was only the one thing, and you were doing it.", "You lose it, and you know where you lost it. That's worth having.", "You come up like somebody who's been underwater, and the room is louder than you left it." },
	{ "When you look up, the light has moved. Your shoulders have come down from round your ears.", "Somewhere in the middle of it you stopped counting. You only noticed when you started again.", "Your hands are warm. You turn them over and look at them, as if someone had given them back." },
	{ "A sparrow has come right up to your foot. It leaves when you blink.", "You could have got up any time. You kept on not getting up. That's all it is, in the end.", "It gets hard, and then it goes on being hard, and you find that you can live there." },
	{ "All the way to the end. You sit a little longer, for nobody, because it's quiet.", "The last breath goes out by itself. You didn't push it. Nothing pushed you.", "You stand up slowly. The day is where you left it, but it seems to be waiting for you to go first." },
}

-- ═════════════════════════════════════ THE VOW
local function kill(c) if c.fight then return type(c.fight) == "table" and c.fight.fatal == true or V.isKill(c) end; return V.isKill(c) end
function V.isKill(c) local ok, r = pcall(function() return require(RS.XianFate).isKill(c) end); return ok and r == true end
local function kar(c) return tonumber(c.karma) or tonumber(c.fx and c.fx.karma) or 0 end
-- n: how many choices it lasts. bad(c): this choice breaks it. good(c, here): this counts towards it, need times (here = a "here and now" action)
V.LIST = {
	{ id = "blood", name = "Kill nobody", what = "No killing. Fights are allowed, if everyone walks home from them.", n = 12, bad = kill,
		kept = { "Nobody died of you today. It's an odd thing to be proud of, and you are.", "You wash your hands out of habit. The water stays clear.", "There's somebody out on the road tonight who has no idea how close it was." },
		broke = { "You said nobody. You remember saying it. The words are still in the room when you get back.", "It was quick, and you had good reasons. You had them this morning as well, when you promised." } },
	{ id = "hand", name = "Raise your hand to no one", what = "No fights at all. Talk, walk off, or take the long way round.", n = 10, bad = function(c) return c.fight ~= nil or V.isKill(c) end,
		kept = { "Your knuckles haven't a mark on them. You keep looking, all evening.", "You talked, or you walked. Twice you bit your tongue, and it's still sore.", "A whole day, and the sword never left your side. It seems a little offended." },
		broke = { "Your hand was up before you'd thought about it. That's what the vow was for.", "You won, or you didn't. Either way, you'd said you wouldn't." } },
	{ id = "hide", name = "Do nothing you'd hide", what = "No choice that costs you karma.", n = 8, bad = function(c) return kar(c) < 0 end, when = function(G) return (tonumber(G.karma) or 0) > -40 end,
		kept = { "You go back over the day, looking for the bit you'd leave out if anyone asked. There isn't one.", "If they carved today on a stone, you'd let them.", "You sleep well. You'd forgotten that it was something you could do on purpose." },
		broke = { "You're already working out how you'd tell it. That's how you know.", "It wasn't a big thing. You'd still rather nobody had seen it." } },
	{ id = "still", name = "Ask the world for nothing", what = "No Will choices. Let things be as they are.", n = 10, bad = function(c) return c.will ~= nil and c.will ~= false and not c.wlLeave and not c.wlTrain and not c.evolve end,
		kept = { "You left the world alone all day. It got on without you, more or less.", "You had your hand on it, more than once. You took your hand away. It turns out that's the harder thing.", "It rained when it wanted to. You got wet. You found you didn't mind." },
		broke = { "You leaned on the world, only a little. It moved, the way it does. You'd promised it a day off.", "You wanted it, and you pushed. It's hard to stop doing something you're good at." } },
	{ id = "look", name = "Look before you leave", what = "Take three \"here and now\" actions before you've made twenty choices.", n = 20, need = 3, good = function(_, here) return here end,
		kept = { "You stopped and looked, three times. You couldn't say what for. You could describe every one of them, though.", "It's surprising how much was there. It must have been there yesterday as well.", "You've been slow today. Nothing got away." },
		broke = { "You've come all this way and couldn't say what colour any of it was.", "You meant to stop. There was always something just ahead." } },
	{ id = "kind", name = "Do three kindnesses", what = "Three acts that raise your karma, before you've made twelve choices.", n = 12, need = 3, good = function(c) return kar(c) > 0 end, when = function(G) return (tonumber(G.karma) or 0) > -60 end,
		kept = { "Three. The third one didn't thank you. You find that you like that one best.", "None of it cost much. You keep turning that over, as if there'd been a mistake in the bill.", "Someone waves to you on the way back. It takes you a moment to work out why." },
		broke = { "You were going to get round to it. So was everyone they met today.", "You counted at the end, and counted again, and it still didn't come to three." } },
	{ id = "breath", name = "Sit, and hold a long breath", what = "Stay steady for 25 seconds, once, before you've made eight choices.", n = 8, sit = true,
		kept = { "You said you'd sit down, and you sat down. It's a small thing to have been right about.", "Everyone you know was in a hurry today. You had an appointment with nothing, and kept it.", "It took less time than you spend looking for your other boot." },
		broke = { "You were going to do it when things got quiet. Things didn't get quiet.", "You had time. You remember having it." } },
	{ id = "cold", name = "Owe nobody a kindness", what = "No choice that raises your karma. Nobody is to thank you today.", n = 8, bad = function(c) return kar(c) > 0 end, when = function(G) return (tonumber(G.karma) or 0) <= -20 end,
		kept = { "Nobody thanked you. Nobody would dare to. It's very quiet, up here.", "They asked. You let them ask. You counted how long it took before they stopped.", "You go to bed owing nothing and owed nothing, like a stone in a field." },
		broke = { "You helped. It was hardly anything. They'll remember it, though, and that's the trouble with it.", "Your hand went out on its own. You look at it for a while afterwards." } },
}
V.BY = {}; for _, v in ipairs(V.LIST) do V.BY[v.id] = v end
V.KEEP, V.RUN, V.BREAK, V.DROP = 6, 4, -4, -2          -- kept, the most a run of days adds, broken, let go of

function V.current(G) local s = V.get(G); return s.vow and V.BY[s.vow] or nil, s end
function V.reward(G) local s = V.get(G); local day = s.vow and s.day or V.today(); local run = day - s.last <= 1 and s.streak or 0; return V.KEEP + math.min(V.RUN, run) end
-- the three vows on offer today. The same three all day, and never the one you had last
function V.offers(G)
	local s, day, pool, out = V.get(G), V.today(), {}, {}
	for i = 0, #V.LIST - 1 do
		local v = V.LIST[(day * 3 + i) % #V.LIST + 1]
		if v.id ~= s.prev and (not v.when or v.when(G)) then table.insert(pool, v) end
	end
	for i = 1, math.min(3, #pool) do out[i] = pool[i] end
	return out
end
function V.canTake(G) local s = V.get(G); return not s.vow and s.day ~= V.today() end
function V.take(G, id)
	local v = V.BY[id]; if not v or not V.canTake(G) then return false end
	local s = V.get(G); s.vow, s.left, s.have, s.day = id, v.n, 0, V.today()
	return true
end
local function tell(text, good) task.spawn(function() pcall(function() require(RS.XianPanels).toast(text, good and Color3.fromRGB(126, 226, 178) or Color3.fromRGB(235, 95, 90), 9) end) end) end
function V.finish(G, S, ok, dropped)
	local s = V.get(G); local v = V.BY[s.vow]; if not v then return end
	local n, line
	if ok then
		n = V.reward(G); s.streak = s.day - s.last <= 1 and s.streak + 1 or 1; s.last = s.day; s.kept += 1
		line = v.kept[(s.kept - 1) % #v.kept + 1]
	elseif dropped then n, s.streak = V.DROP, 0; line = "You let go of it out loud, so that at least it wasn't a secret."
	else n, s.streak = V.BREAK, 0; s.lost += 1; line = v.broke[(s.lost - 1) % #v.broke + 1] end
	s.prev, s.vow, s.left, s.have = s.vow, nil, 0, 0
	grow(G, S, n, ok and "You kept your vow: " .. v.name .. "." or dropped and "You let go of your vow." or "You broke your vow: " .. v.name .. ".")
	if S and S.addLog then pcall(S.addLog, line) end
	if S and not dropped then tell((ok and "Vow kept (Will +%d). %s" or "Vow broken (Will %d). %s"):format(n, line), ok) end
	return { ok = ok, n = n, line = line, vow = v }
end
-- every choice in the story passes here (XianWill.onChoice), and every "here and now" action (XianStoryX, here = true)
function V.onChoice(G, c, _, S, here)
	local v, s = V.current(G); if not v or type(c) ~= "table" or c.goOn then return end
	if v.bad and v.bad(c, here) then return V.finish(G, S, false) end
	if v.good and v.good(c, here) then s.have += 1; if s.have >= v.need then return V.finish(G, S, true) end end
	if here then return end
	s.left -= 1
	if s.left <= 0 then return V.finish(G, S, v.bad ~= nil) end
end
function V.warn(G, c)          -- the note on a choice that would break it
	local v = V.current(G); return v and v.bad and v.bad(c) and "breaks your vow" or nil
end
function V.progress(G)
	local v, s = V.current(G); if not v then return nil end
	local t = ("%d choice%s to go"):format(s.left, s.left == 1 and "" or "s")
	return v.need and ("%d of %d, %s"):format(s.have, v.need, t) or t
end
return V
