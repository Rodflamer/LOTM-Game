-- XianPower (v22): cultivation is part of the story.
--   * every chapter gets a tier: how far it lies from the start of its beginning
--   * choices that need strength (fight, break, seize, hold up...) need the realm the story expects by then
--   * a cultivator far above the chapter gets choices nobody else sees: end it in one breath, or the mercy of the strong
local P = {}
P.NAMES = { "Mortal Shell", "Awakened Body", "Qi Condensed", "Foundation Forged", "Meridian Opened", "Qi Sea Formed", "Golden Core", "Nascent Soul", "Spirit Refining", "Void Tribulation",
	"Immortal Ascension", "True Immortal", "Celestial Being", "Dao Comprehension", "Heaven Defying", "Primordial Qi", "Sovereign", "Half-Step Divine", "Divine", "Transcendent" }
-- the realm the story expects grows with the square root of the distance: 2 chapters in = realm 1, 4 = 2, 9 = 3, 25 = 5, 100 = 10
P.FAR_ABOVE = 3          -- realms above the chapter before it treats you as overwhelming
local WORDS = { "fight", "kill", "break the", "break free", "break out", "break through", "break its", "break his", "break her", "break their", "crush", "duel", "challenge", "attack", "defeat", "smash", "storm", "force", "hold up", "hold the", "tear",
	"seize", "strike", "slay", "destroy", "overpower", "devour", "bring it down", "burn", "raid", "hunt", "charge", "stand against", "defend", "protect",
	"battle", "rescue", "free them", "kneel", "eat", "conquer", "lead the stampede", "take the throne", "win" }

function P.strong(title)
	local t = " " .. tostring(title or ""):lower():gsub("[^%a ]", " ") .. " "
	for _, w in ipairs(WORDS) do if t:find(" " .. w .. "[ s]") or t:find(" " .. w .. "ing ") or t:find(" " .. w .. "e?d ") then return true end end
	return false
end
function P.name(r) return P.NAMES[(r or 0) + 1] or ("Realm " .. ((r or 0) + 1)) end
function P.need(tier) return math.floor(math.sqrt(tier or 0)) end
function P.expected(step) return step and step.tier and P.need(step.tier) or nil end

local function skip(s) return not s or s.ending or s.crossroads or s.isHub or s.isVariantNode or s.arcTitle end
local function owedOf(s) local t = {}; for _, c in ipairs(s.choices or {}) do if not c.side and not c.genEntry and c.leadsTo ~= "__return" then table.insert(t, c) end end; return t end

-- tiers by distance from every beginning, then mark the strength choices
function P.install(STEPS)
	local depth, q, h = {}, {}, 1
	for id, s in pairs(STEPS) do if s.sagaStart then depth[id] = 0; table.insert(q, id) end end
	while q[h] do
		local id = q[h]; h += 1
		local s = STEPS[id]; local d = depth[id] + 1
		local function push(to) if to and STEPS[to] and depth[to] == nil then depth[to] = d; table.insert(q, to) end end
		for _, c in ipairs(s.choices or {}) do push(c.leadsTo) end
		push(s.nextStep); if s.wait then push(s.wait.leadsTo) end
	end
	local tagged = 0
	for id, d in pairs(depth) do
		local s = STEPS[id]; s.tier = d
		local need = P.need(d)
		if need >= 1 and not skip(s) then
			local owed, mark = owedOf(s), {}
			for _, c in ipairs(owed) do if not (c.req and c.req.realm) and P.strong(c.title) then table.insert(mark, c) end end
			if #mark > 0 and (#mark < #owed or s.wait or s.nextStep) then          -- never shut every road: something weaker always stays open
				for _, c in ipairs(mark) do c.power = need; tagged += 1 end
			end
		end
	end
	P.tagged = tagged
	return tagged
end

function P.allowed(G, c)
	if c.power and (G.majorRealm or 0) < c.power then return false, "Cultivation: reach " .. P.name(c.power) .. ". You are not strong enough for this yet." end
	return true
end

-- choices only a cultivator far above this chapter sees (built once per chapter, so closing and the log see the same table)
local cache = {}
function P.extra(G, step)
	local need = P.expected(step)
	if not need or skip(step) or (G.majorRealm or 0) < math.max(2, need + P.FAR_ABOVE) then return {} end
	if cache[step.id] then return cache[step.id] end
	local owed, strong, kind = owedOf(step), nil, nil
	for _, c in ipairs(owed) do
		if c.major or c.lockFlag or c.gate then continue end          -- part 49: a shortcut never makes a story-shaping decision for you (it skipped the locks)
		if c.power or P.strong(c.title) then if not strong or (c.karma or 0) < (strong.karma or 0) then strong = c end end
		if (c.karma or 0) > 0 and (not kind or c.karma > kind.karma) then kind = c end
	end
	local out = {}
	if strong then table.insert(out, { title = "Overwhelming strength: end it in one breath", leadsTo = strong.leadsTo, karma = strong.karma or 0, flag = "o_op_" .. step.id, op = true,
		desc = "Nobody here can stand against a cultivator of your realm. \"" .. strong.title .. "\" is over before anyone can draw breath." }) end
	if kind and kind ~= strong then table.insert(out, { title = "Mercy of the strong: nobody can force your hand", leadsTo = kind.leadsTo, karma = (kind.karma or 0) + 4, flag = "o_opm_" .. step.id, op = true,
		desc = "You are strong enough that nobody here can make you fight. You choose \"" .. kind.title .. "\", and nobody dares argue." }) end
	cache[step.id] = out
	return out
end
return P
