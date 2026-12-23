-- XianMenace v1 (2026-12-16): three bad meters that build up from how you live. At 10 one of them breaks loose and takes over
-- your next chapter with a scene of its own; loop actions (quiet, honest work) calm them. Stored in G.world.men (saved with `world`).
--   Heart Demon   cruelty and killing feed it; kindness and loops calm it
--   Qi Deviation  power taken the dark, fast way feeds it; loops settle it
--   Notoriety     infamy and fear feed it; honour and time wear it down
local RS = game:GetService("ReplicatedStorage")
local M = {}
local NL = string.char(10)
M.MAX = 10
M.ORDER = { "heart", "dev", "noto" }
M.KINDS = {
	heart = { name = "Heart Demon", col = Color3.fromRGB(225, 70, 105), grows = "Rises with cruelty and with every life you take.", falls = "Kindness and loop actions calm it.", step = "menace_heart" },
	dev = { name = "Qi Deviation", col = Color3.fromRGB(150, 110, 255), grows = "Rises when you take power the dark, fast way.", falls = "Loop actions settle your meridians.", step = "menace_dev" },
	noto = { name = "Notoriety", col = Color3.fromRGB(255, 150, 60), grows = "Rises with infamy and fear.", falls = "Honour and quiet loop work wear it down.", step = "menace_noto" },
}
local function core() return require(RS:WaitForChild("XianCore")) end
local function scale(G) return 60 * 2.2 ^ math.min(G.majorRealm or 0, 20) end
local function rank(G) local ok, a = pcall(function() return core().align(G.karma).rank end); return ok and a or 0 end

function M.state(G)
	local w = require(RS:WaitForChild("XianGen")).world(G)
	local m = w.men
	if type(m) ~= "table" then m = {}; w.men = m end
	for _, k in ipairs(M.ORDER) do m[k] = tonumber(m[k]) or 0 end
	m.n = m.n or {}; m.bound = m.bound or {}
	return m
end
local function add(G, k, d)
	local m = M.state(G)
	if d > 0 and m.bound[k] then d *= 0.5 end          -- a demon you let in has less to feed on
	m[k] = math.clamp(m[k] + d, 0, M.MAX)
end
M.add = add

-- what a choice or instant does to the meters. Returns the names of any meter that just crossed 7 (a warning).
local function gains(c)
	local g = type(c.gen) == "table" and c.gen or {}
	local fx = c.fx or g.fx or {}
	local k = c.karma or fx.karma or 0
	local rep = g.rep or {}
	local d = { heart = 0, dev = 0, noto = 0 }
	if k <= -14 then d.heart += 2.5 elseif k <= -8 then d.heart += 1.5 elseif k <= -4 then d.heart += 0.5 elseif k >= 5 then d.heart -= 0.75 end
	if g.dead or c.flag == "killed_someone" or g.flag == "killed_someone" then d.heart += 1; d.noto += 1 end
	if (fx.qi or 0) > 0 and k < 0 then d.dev += 1 + fx.qi * 3 end
	if c.tag == "hunger" then d.dev += 1 end
	d.noto += (rep.infamy or 0) * 1.5 + (rep.fear or 0)
	if (rep.honour or 0) > 0 then d.noto -= 0.5 end
	return d
end
function M.after(G, c)
	if not G.path or G.path == "none" or c.men then return {} end
	local m = M.state(G)
	local was = { heart = m.heart, dev = m.dev, noto = m.noto }
	for k, v in pairs(gains(c)) do if v ~= 0 then add(G, k, v) end end
	local out = {}
	for _, k in ipairs(M.ORDER) do if was[k] < 7 and m[k] >= 7 then table.insert(out, M.KINDS[k].name) end end
	return out
end
-- one line for the choice card: what this feeds
function M.feeds(G, c)
	if not G.path or G.path == "none" or c.men then return nil end
	local d, L = gains(c), {}
	for _, k in ipairs(M.ORDER) do if d[k] >= 1 then table.insert(L, M.KINDS[k].name) end end
	if #L == 0 then return nil end
	return "Feeds your " .. table.concat(L, " and ")
end
-- every loop action is a little quiet
function M.calm(G, lp)
	if not G.path or G.path == "none" then return end
	add(G, "heart", (lp and lp.kind == "karma+") and -0.4 or -0.2)
	add(G, "dev", (lp and lp.kind == "karma-") and 0.15 or -0.25)
	add(G, "noto", -0.08)
end
-- the line under the chapter banner, when any meter is high
function M.banner(G)
	if not G.path or G.path == "none" or type(G.world) ~= "table" or type(G.world.men) ~= "table" then return nil end
	local m, L = G.world.men, {}
	for _, k in ipairs(M.ORDER) do if (m[k] or 0) >= 5 then table.insert(L, ("%s %d / %d"):format(M.KINDS[k].name:upper(), math.floor(m[k]), M.MAX)) end end
	if #L == 0 then return nil end
	return table.concat(L, "    ") .. "    At 10 it breaks loose. Loop actions calm it."
end
-- on the way into a chapter: does a meter take it over?
function M.due(G, id, st)
	if not st or st.side or st.gen or st.menace or st.location == "void" or st.location == "real_world" then return nil end
	if not G.path or G.path == "none" or (G.flags and G.flags.arcReturn) then return nil end          -- never inside a side trip or an arc
	if type(G.world) ~= "table" or type(G.world.men) ~= "table" then return nil end
	local m, best = G.world.men, nil
	for _, k in ipairs(M.ORDER) do if (m[k] or 0) >= M.MAX and (not best or m[k] > m[best]) then best = k end end
	return best and M.KINDS[best].step or nil
end

-- ═══════════════════════════════════════════ the scenes
local function victim(G)          -- someone you wronged who is still alive, if the unwritten road has one
	local w = type(G.world) == "table" and G.world or {}
	local best
	for _, p in pairs(w.people or {}) do if p.alive ~= false and (p.att or 0) <= -2 and (not best or p.att < best.att) then best = p end end
	return best
end
local function pct(p) return math.floor(math.clamp(p, 0.05, 0.95) * 100 + 0.5) end
local ODDS = {
	heart = function(G) return 0.42 + math.min(0.3, (G.insight or 0) / 150) + (rank(G) >= 3 and 0.1 or 0) end,
	dev = function(G) return 0.45 + math.min(0.3, (G.insight or 0) / 150) + math.min(0.1, (G.breakPill or 0)) end,
	noto = function(G) return 0.5 + math.min(0.25, (G.minorRealm or 0) / 36) end,
	noto2 = function(G) return 0.4 + math.min(0.25, (G.minorRealm or 0) / 36) end,
}
local function C(title, desc, karma, men) return { title = title, desc = desc, karma = karma or 0, leadsTo = "__return", men = men, recap = desc } end
local function costed(c, G, frac)
	local need = math.floor(frac * scale(G))
	c.men.costN = need; c.desc = c.desc .. "  Costs " .. core().fmt(need) .. " stones."
	c.gate = function(G2) return (G2.spiritStones or 0) >= need end
	c.gateWhy = function() return "Needs " .. core().fmt(need) .. " Spirit Stones" end
	return c
end
local function risky(c, G, k) c.men.odds = k; c.desc = c.desc .. ("  Chance: about %d%%."):format(pct(ODDS[k](G))) return c end

local BUILD = {
	heart = function(G, st, again)
		st.logText = (again and "It is back. Of course it is back. You fed it, after all." .. NL .. NL or "")
			.. "You sit down to cultivate and someone is already sitting across from you." .. NL .. NL
			.. "It has your face. Then it has the faces of everyone you have hurt, one after another, like pages turning. It smiles with all of them." .. NL .. NL
			.. "'You made me,' it says. 'Every cruelty was a brick. I only moved in.'" .. NL .. NL
			.. "Your Qi will not move while it watches. Nothing else in your life will happen until you deal with it."
		local v = victim(G)
		st.choices = {
			risky(C("Face it, and endure", "Sit still while it shows you everything you did. Do not look away.", 5, { k = "heart", win = { set = 0, fx = { insight = 3, story = 0.01 }, flag = "menace_heart_endured", out = "It shows you all of it. You watch all of it. When it is done there is nothing left for it to stand on, and it drops through the floor of your mind like a stone through ice." }, lose = { set = 6, hurt = 0.5, out = "You look away. Only once. It is enough. It laughs, quietly, and settles deeper. You will meet it again, sooner." } }), G, "heart"),
			C("Let it in", "Stop fighting. Become what it says you are.", -15, { k = "heart", win = { set = 0, fx = { qi = 0.6 }, bind = true, flag = "heart_demon_bound", out = "You open the door. It walks in and sits down where you used to be. Your Qi roars. You feel wonderful. That is the worst part." } }),
			C(v and ("Go back to " .. v.name) or "Go back to where it started", v and ("Apologise to " .. v.name .. ", in person, without excuses.") or "Kneel where the first cruelty happened and stay there.", 8, { k = "heart", who = v and v.id or nil, win = { set = 2, noto = -2, att = 4, out = v and (v.name .. " does not forgive you. You did not expect them to. But the thing across from you flickers while you speak, and goes thin as paper.") or "You kneel there until morning. Nobody comes. Nobody needs to. The thing across from you goes thin as paper." } }),
			costed(C("Burn a calming incense", "Expensive smoke, and it works a little.", 0, { k = "heart", win = { set = 4, out = "The smoke is costly and it works, a little. The face across from you blurs. It is still there." } }), G, 0.8),
		}
	end,
	dev = function(G, st, again)
		st.logText = (again and "The cold spot is back." .. NL .. NL or "")
			.. "It starts as a cold spot under your ribs. Then your Qi turns round." .. NL .. NL
			.. "It runs up the meridians it should run down. Your fingertips go white, then grey. Every breath you take to cultivate feeds it." .. NL .. NL
			.. "All the power you took the quick way wants to leave the quick way too, and it does not care which way out it takes."
		st.choices = {
			risky(C("Force it back down", "Grip your own Qi like a rope and haul.", 0, { k = "dev", win = { set = 0, fx = { body = 1, insight = 2 }, out = "Hours of it. When it is over your meridians are scarred, and stronger for the scars." }, lose = { set = 5, hurt = 0.5, qiLoss = 0.3, out = "It throws you across the room. When you wake, a third of a stage of Qi is simply gone." } }), G, "dev"),
			C("Ride the reversal", "Let it run backwards and see where it goes.", -6, { k = "dev", win = { set = 3, fx = { qi = 0.8 }, hurt = 0.6, flag = "deviated_meridians", out = "You let it run. It runs through places Qi was never meant to go, and comes back carrying power. Your hands do not stop shaking for a week." } }),
			C("Stop cultivating and rest", "A season of nothing. Safe, and slow.", 2, { k = "dev", win = { set = 2, qiLoss = 0.15, fx = { hp = 1 }, out = "You do nothing for a season. It is the hardest thing you have ever done. The cold spot shrinks to the size of a coin." } }),
			costed(C("Pay a physician", "Needles, herbs, and no bedside manner.", 0, { k = "dev", win = { set = 0, out = "A physician with long needles reroutes you in an afternoon. 'Cultivate slower,' she says, taking your stones. 'Or do not, and pay me again.'" } }), G, 1),
		}
	end,
	noto = function(G, st, again)
		st.logText = (again and "They found you again." .. NL .. NL or "")
			.. "The posters went up a month ago. You laughed then." .. NL .. NL
			.. "Now six enforcers of a righteous alliance stand on the road ahead, in grey robes, with a list of names. Yours is at the top." .. NL .. NL
			.. "Behind them is a village that will not open its doors to you. Behind you, more of them are coming."
		st.choices = {
			risky(C("Fight through them", "Not around. Through.", 0, { k = "noto", win = { set = 2, fx = { mastery = 3, stones = 0.6 }, rep = { fear = 1 }, out = "You go through them. The ones who can still walk carry the story home, and it grows every time they tell it." }, lose = { set = 6, hurt = 0.5, fx = { stones = -0.5 }, out = "There were more of them than six. There always are. You get away with your life and not much else." } }), G, "noto"),
			C("Go to ground", "A new name, a quiet job, a season as nobody.", 2, { k = "noto", win = { set = 3, fx = { insight = 2 }, out = "You spend a season sweeping a teahouse floor under another name. It teaches you more than you expected. The posters fade in the rain." } }),
			costed(C("Pay the blood price", "Pay every family on their list.", 3, { k = "noto", win = { set = 0, rep = { infamy = -3 }, out = "It takes everything in your purse and some of your pride. The posters come down, one village at a time." } }), G, 1.2),
			risky(C("Make an example of them", "Leave one alive to carry the message.", -12, { k = "noto", win = { set = 4, heart = 3, rep = { fear = 2 }, flag = "killed_someone", out = "You leave one alive. The next group that comes is smaller. The one after that never comes at all." }, lose = { set = 8, hurt = 0.5, out = "They were ready for exactly that. You escape. The list gets longer." } }), G, "noto2"),
		}
	end,
}
local TITLE = { heart = "The Heart Demon", dev = "Qi Deviation", noto = "Hunted" }

function M.install(STEPS)
	for k, kind in pairs(M.KINDS) do
		local st = STEPS[kind.step] or {}
		st.id = kind.step; st.menace = k; st.title = TITLE[k]; st.branchName = TITLE[k]; st.logTitle = TITLE[k]
		st.arcTitle = kind.name:upper() .. " BREAKS LOOSE"; st.location = st.location or "within"
		st.noLoops = true; st.noInstants = true
		st.logText = st.logText or ""; st.choices = st.choices or {}
		st.regen = function(G) local m = M.state(G); pcall(BUILD[k], G, st, (m.n[k] or 0) > 0) end
		st.route = function(G) st.regen(G); return kind.step end
		STEPS[kind.step] = st
	end
end

-- a menace choice was picked
function M.act(G, men, S)
	local m = M.state(G)
	local k = men.k
	local X = require(RS:WaitForChild("XianStoryX"))
	local win = true
	if men.odds and ODDS[men.odds] then win = math.random() < ODDS[men.odds](G) end
	local o = win and men.win or men.lose or men.win
	local res = {}
	if men.costN then G.spiritStones = math.max(0, (G.spiritStones or 0) - men.costN); table.insert(res, "-" .. core().fmt(men.costN) .. " Spirit Stones") end
	if o.fx then local ok, s = pcall(X.apply, G, o.fx, S); if ok and s ~= "" then table.insert(res, s) end end
	if o.qiLoss then local need = core().qiNeed(G.majorRealm or 0, G.minorRealm or 0); G.qi = math.max(0, (G.qi or 0) - need * o.qiLoss); table.insert(res, ("-%d%% of a stage of Qi"):format(o.qiLoss * 100)) end
	if o.hurt then G.hp = math.max(1, math.floor((G.hp or 1) * o.hurt)); table.insert(res, "Vitality hurt") end
	local w = require(RS:WaitForChild("XianGen")).world(G)
	if o.rep then for rk, d in pairs(o.rep) do w.rep[rk] = math.max(0, (w.rep[rk] or 0) + d) end end
	if o.flag then G.flags = G.flags or {}; G.flags[o.flag] = true end
	if o.bind then m.bound[k] = true end
	if o.att and men.who and w.people[men.who] then local p = w.people[men.who]; p.att = math.clamp((p.att or 0) + o.att, -9, 9) end
	m[k] = math.clamp(o.set or 0, 0, M.MAX)
	if o.noto then add(G, "noto", o.noto) end
	if o.heart then add(G, "heart", o.heart) end
	m.n[k] = (m.n[k] or 0) + 1
	local kind = M.KINDS[k]
	local text = o.out .. (#res > 0 and (NL .. NL .. table.concat(res, "   ")) or "") .. NL .. NL .. ("%s is now %d / %d."):format(kind.name, math.floor(m[k]), M.MAX)
	G._storyNote = { title = kind.name:upper() .. (win and "" or "   (it went badly)"), text = o.out, col = kind.col }          -- part 61: the numbers are in the log, not in the story
	if S then S.addLogEntry(kind.name, text, kind.col); pcall(S.recalcHp); pcall(S.updateSidebar) end
	if type(w.facts) == "table" and win then table.insert(w.facts, 1, ({ heart = "You faced your Heart Demon.", dev = "You survived a Qi deviation.", noto = "You were hunted, and lived." })[k]); while #w.facts > 30 do table.remove(w.facts) end end
end
return M
