-- XianDuel (v28 part 77): the story's fights are fought in the new fighting system. This module only calls XianFight from outside; nothing in XianFight* is changed.
-- D.install(STEPS) marks the written fighting choices that had no fight on them. D.want(G, c, step): is this one fought? D.run(G, c, step, done): fights it, then done("win" | "lose" | "left" | "none").
local RS = game:GetService("ReplicatedStorage")
local D = {}
-- a storm, or a poison, is not somebody you can hit; and nobody makes you hit a child
local NOBODY = { "lightning", "third bolt", "second bolt", "^the bolt" }
local NOFIGHT = { "^eat something", "^poison ", "^speed the poison", "^eat the peach" }
-- choices that say you fight, and were only told
local SAYS = { "^fight h[ei][rm]%f[%A]", "^fight them", "^fight it head on", "^fight the sect", "^fight the biggest", "^fight your way", "^fight at the gate", "^fight side by side", "^fight beside", "^fight on the front", "^fight for the", "^fight for them", "^fight every round", "^fight with ", "^fight to save", "^fight, properly",
	"^stand and fight", "^step forward and fight", "^draw your weapon", "^strike first", "^challenge ", "^accept her challenge", "^spar with", "^test them in a real fight", "^charge, alone", "^stand your ground", "^leave your guard down", "^hold the breach", "^hold the steps", "^hold the wall", "^hold the gate" }
local ANY = { "^stand your ground", "^leave your guard down", "^charge, alone", "^fight side by side" }          -- the last page of a saga's act: always a fight
local function hit(t, l) for _, p in ipairs(l) do if t:find(p) then return true end end return false end
function D.install(STEPS)
	local n = 0
	for id, s in pairs(STEPS) do
		if type(s) == "table" and type(s.choices) == "table" and s.location ~= "void" and s.location ~= "real_world" and not s.opening then
			local saga = tostring(id):match("^dp_") ~= nil
			for _, c in ipairs(s.choices) do
				local t = tostring(c.title or ""):lower()
				if type(c.fight) == "table" then
					if hit(tostring(c.fight.name or ""):lower(), NOBODY) or hit(t, NOFIGHT) or tostring(c.fight.name):lower():find("%f[%a]child%f[%A]") or id == "sd_pebble_s1" then c.noDuel = true end
				elseif not c.genEntry and not c.side and not c.fight then
					if hit(t, ANY) or hit(t, SAYS) and id ~= "nn_flood" and (not saga or tostring(id):match("_%d+o$")) then c.fight = {}; n += 1 end          -- in the middle of a saga, "Try another way: fight" is a change of plan, not a blow
				end
			end
		end
	end
	return n
end
local function base(c) return type(c) == "table" and type(c.of) == "table" and c.of or c end          -- a Will choice stands for a written one (XianWill)
function D.want(G, c, step) c = base(c); return type(c) == "table" and type(c.fight) == "table" and not c.noDuel and type(step) == "table" and step.location ~= "void" and step.location ~= "real_world" end

-- who is standing in front of you
local VERB = { "^kill ", "^murder ", "^slay ", "^devour ", "^eat ", "^fight ", "^challenge ", "^cut ", "^hurt the ", "^ambush ", "^rob ", "^strangle ", "^feed on ", "^spar with ", "^butcher ", "^behead " }
local PRON = { him = true, her = true, them = true, it = true, everyone = true, someone = true, one = true, something = true, with = true, to = true, every = true, ["in"] = true, against = true }
local ONE = { refugees = "A refugee with nothing left to lose", travellers = "A traveller who can fight", monks = "A monk", beasts = "The biggest of them", hunters = "A hunter", elders = "An elder", miners = "A miner with a pick", pilgrims = "A pilgrim", disciples = "A disciple", archivists = "An archivist", sellers = "A stallholder" }
-- where the choice doesn't say: who it is, by chapter
local WHO = { bx_alpha_scent = "The wolf who left the mark", bx_moon_hunt = "The silver wolf", cx_winds = "The first monk up", dm_heretic = "The cage guard", dm_siege = "A soldier at the gate", dm_wake = "The nearest acolyte", hb_gate_a = "Their banner-bearer", hb_gate_d = "One with nothing left to lose", hb_xu_a = "Elder Xu", hb_xu_c = "Elder Xu", hb_xu_d = "Elder Xu's guard",
	hm_militia = "A sect swordsman", hy_war = "The first one over the wall", merchant_road_encounter = "The lead bandit", re_other_meet = "Your old disciple", rl_lamp_open = "The thing in your kitchen", sd_ash = "Ash-Mother", sd_ghost_2 = "The ghost bride", sd_huo = "Old Huo", sd_lan_s1 = "The first of the riders", sd_lan = "Lan Qiu", sd_monk = "The blind monk", sd_name_4 = "The old woman with one arm",
	sd_pebble = "Pebble", sd_zhou = "Zhou's bodyguard", sp_wc_purpose = "The seed of a world", sq_pupil_a = "Your old pupil", wl_mirror_1 = "You", yx_trial_door = "A champion of the other side" }
local BYTITLE = { { "sd_lan_s1", "^finish what", "Lan Qiu" }, { "yx_trial_door", "first blood", "A champion of the cities" }, { "yx_trial_door", "second life", "A champion of the hill clans" } }
local function who(id, low)
	for _, x in ipairs(BYTITLE) do if id == x[1] and low:find(x[2]) then return x[3] end end
	if WHO[id] then return WHO[id] end
	local a = id:match("^(sd_%a+)_"); return a and WHO[a] or nil
end
function D.foe(c, step)
	c = base(c); local f = c.fight or {}
	if type(f.name) == "string" and f.name ~= "" then return f.name end
	local raw = tostring(c.title or ""):gsub("^Try another way: ", ""); local low = raw:lower()
	do local w = who(tostring(step.id), low); if w then return w end end
	if low:find("^fight side by side") or low:find("^fight for ") or low:find("^fight your way") or low:find("^fight on ") or low:find("^fight at ") then return "The first of them" end
	for w, name in pairs(ONE) do if low:find("%f[%a]" .. w .. "%f[%A]") then return name end end
	if low:find("^spar with") and step.title then return tostring(step.title) end
	for _, v in ipairs(VERB) do
		local _, j = low:find(v)
		if j then
			local r = raw:sub(j + 1):gsub(" down$", ""):gsub("[,%.].*$", ""):gsub(" where .*$", ""):gsub(" while .*$", ""):gsub(" before .*$", ""):gsub(" when .*$", ""):gsub(" and .*$", ""):gsub(" for .*$", ""):gsub(" to see .*$", ""):gsub(" with a .*$", "")
			local first = r:lower():match("^(%a+)")
			if first and not PRON[first] and v ~= "^cut " or v == "^cut " and r:match("^%u%a+") then if #r > 2 and #r <= 34 then return r:sub(1, 1):upper() .. r:sub(2) end end
		end
	end
	return "The one in front"
end
local HANDS = {
	{ "daggers", "dagger knife knives assassin thief masked grey smuggler pocket shadow collector peddler fox mask hunter cartographer puppet" },
	{ "staff", "staff monk elder abbess sweeper pole poles river spear old scholar sage priest preacher toll trident ferry ox bridge crane tea archivist woodcutter clerk hermit warden" },
	{ "jian", "sword swords swordsmen blade captain champion marshal general guard guards regent princess prince queen king disciple sovereign envoy duel rival cultivator cultivators inspector commander soldier soldiers deserters lian brothers pavilion lord emperor young master" },
}
function D.hand(name)
	local t = " " .. tostring(name):lower() .. " "
	if t:find("%f[%a]wolf") or t:find("beast") or t:find("hound") or t:find("biggest of them") or t:find("thing") then return "fists" end
	for _, h in ipairs(HANDS) do for w in h[2]:gmatch("%S+") do if t:find("%f[%a]" .. w .. "%f[%A]") then return h[1] end end end
	local n = 0; local s = tostring(name); for i = 1, #s do n = (n * 31 + s:byte(i)) % 1000003 end          -- the same person always carries the same thing
	return ({ "fists", "jian", "staff", "daggers" })[n % 4 + 1]
end
local function key(c, step) c = base(c); return tostring(step.id) .. "|" .. tostring(c.title):sub(1, 40) end
function D.skill(G, c, step)
	c = base(c); local my = require(RS.XianCore).storyRealm(G); local r = tonumber((c.fight or {}).realm) or my
	local lost = type(G.flags.duelLost) == "table" and tonumber(G.flags.duelLost[key(c, step)]) or 0
	return math.clamp(0.2 + 0.03 * my + 0.05 * math.clamp(r - my, -4, 6), 0.1, 0.85) * 0.75 ^ math.min(lost, 6)          -- they get tired of hitting you, so nobody is stuck at a door for ever
end

function D.busy() return D.on == true end
function D.run(G, c, step, done)
	local Fight = require(RS:WaitForChild("XianFight"))
	if D.on or Fight.now or Fight.moving then return false end
	D.on = true
	local name, over, result = D.foe(c, step), false, nil
	local function finish(r) if over then return end; over = true; D.on = nil; D.last = { foe = name, result = r }; done(r, name) end
	local ok, err = pcall(Fight.enter, { me = G.flags.weapon or "fists", foe = D.hand(name), skill = D.skill(G, c, step),
		sound = require(RS.XianMusic).soundLevel(G), guide = ((G.counters or {}).fightKeysOff or 0) ~= 1, onEnd = function() finish(result or "left") end })
	if not ok then warn("XianDuel: " .. tostring(err)); finish("none") return true end
	task.spawn(function()
		local t0 = os.clock(); while not Fight.now and os.clock() - t0 < 30 and not over do task.wait() end
		local me = Fight.now
		if not me then if not over then warn("XianDuel: the fight did not open"); finish("none") end return end
		pcall(function() local l = me.hud.gui:FindFirstChild("Side2", true):FindFirstChild("Name", true); if l:IsA("TextLabel") then l.Text = name else for _, x in ipairs(l:GetDescendants()) do if x:IsA("TextLabel") then x.Text = name end end end end)
		while Fight.now == me do
			if not result and me.phase == "over" and me.winner and me.winner.wins >= 2 then result = me.winner == me.f[1] and "win" or "lose" end
			if result and me.phase == "over" and me.pt > 172 then Fight.leave() end          -- the story goes on from here: no "Fight again"
			task.wait()
		end
	end)
	return true
end
-- what the story says when it did not go your way. You are still standing in the same chapter.
D.LOSE = {
	"You wake up looking at the sky. It's a nice one. {foe} has gone to sit down, a little way off, and is getting their breath back. Nothing's broken. You count twice.",
	"You go over backwards and you stay there. {foe} waits to see if you'll get up, and when you don't, they step back. It's nearly polite.",
	"It's over sooner than you'd have liked. You've got grit in your teeth and one ear's ringing. {foe} looks as if they'd been expecting more.",
	"The ground comes up, and you've a good long look at it. There's an ant. When you've finished with the ant, {foe} is still there, and so are you.",
	"You had a plan. It was quite a good one. {foe} hadn't heard it. You get up in stages, holding on to things.",
	"Somebody's making a noise like a kettle, and it's you. {foe} has stopped. They could have gone on. You both know it.",
	"You lose. There's no other way of putting it. You find your feet, and then the rest of you, and {foe} watches you do it.",
	"You see the last one coming. That's an improvement. You're on your back again, all the same, and {foe} is shaking out their hand.",
}
D.LEFT = {
	"You step back, and lower your hands. {foe} doesn't follow. It could still go any way at all.",
	"You think better of it, about half-way through. {foe} is quite surprised. So are you.",
	"\"Hold on,\" you say, and rather to your own astonishment everybody does. {foe} keeps an eye on you.",
	"You get out of reach, and stay there. Nobody's won anything. {foe} spits, and waits.",
}
D.AGAIN = " You could try it again. There may be other ways."
function D.told(G, r, c, step, name)
	local f = G.flags; f.duels = type(f.duels) == "table" and f.duels or { won = 0, lost = 0 }
	if r == "win" then f.duels.won += 1; return nil end
	local l = r == "lose" and D.LOSE or D.LEFT
	if r == "lose" then f.duels.lost += 1; f.duelLost = type(f.duelLost) == "table" and f.duelLost or {}; local k = key(c, step); f.duelLost[k] = (tonumber(f.duelLost[k]) or 0) + 1 end
	f.duelSaid = (tonumber(f.duelSaid) or 0) + 1
	local t = l[f.duelSaid % #l + 1]:gsub("{foe}", function() return (name:gsub("^The ", "the "):gsub("^An? ", string.lower)) end)
	t = t:gsub("^%l", string.upper):gsub("([%.%?!] )(%l)", function(a, b) return a .. b:upper() end)
	return { title = r == "lose" and "YOU LOSE THE FIGHT" or "YOU BREAK IT OFF", text = t .. D.AGAIN, col = Color3.fromRGB(255, 130, 110), here = true }
end
-- the fighters' shapes are fetched while you are still reading
function D.ready(step)
	if D.asked then return end
	for _, c in ipairs(type(step) == "table" and step.choices or {}) do if type(c.fight) == "table" and not c.noDuel then D.asked = true; task.spawn(function() local ok = pcall(function() require(RS.XianFight).load() end); if not ok then D.asked = nil end end) return end end
end
return D
