-- XianBattle v13: turn battles you can read. The foe shows its next move; Focus pays for your answers. Rules are pure (tested headless).
local B = {}
B.FOCUS = 6
B.ARTS = {
	{ id = "strike", name = "Strike", cost = 0, desc = "Solid hit. Gain 1 extra Focus." },
	{ id = "twin", name = "Twin Strike", cost = 1, desc = "Two fast hits, each can crit." },
	{ id = "guard", name = "Guard", cost = 0, desc = "Take 35% and counter attacks." },
	{ id = "element", name = "Element Art", cost = 2, desc = "" },
	{ id = "breathe", name = "Circulate", cost = 2, desc = "Restore 20% vitality." },
	{ id = "burst", name = "Qi Burst", cost = 3, desc = "One huge blow." },
	{ id = "punch", name = "Punch", cost = 0, desc = "A quick jab. Gain 2 extra Focus." },          -- v28 part 31: basics for the moveset
	{ id = "kick", name = "Kick", cost = 1, desc = "A heavy kick. May knock it off balance (weaker next attack)." },
}
B.BASIC_PCT = { strike = 100, twin = 150, guard = 0, element = 130, breathe = 0, burst = 230, punch = 70, kick = 120 }
B.INTENT = {
	strike = { "Attack", 1, "It will attack." }, heavy = { "Heavy blow", 2, "A heavy blow is coming. Guard it." },
	guard = { "Guarding", 0, "It is guarding: your hits are halved." }, gather = { "Gathering Qi", 0, "It is gathering Qi. Strike hard now, guard next." },
	release = { "Release", 2.4, "It will release all its Qi. Guard!" },
}
local FAM = {
	{ "burn", { "fire", "flame", "ember", "lava", "magma", "sun", "ash", "blaze" }, "Burns for three rounds." },
	{ "stun", { "lightning", "thunder", "storm", "time", "sound" }, "May stun the foe." },
	{ "chill", { "ice", "frost", "snow", "water", "mist", "river", "ocean", "rain" }, "Weakens its next attack." },
	{ "drain", { "dark", "shadow", "void", "blood", "death", "chaos", "poison", "moon", "yin" }, "Drains vitality." },
	{ "mend", { "light", "wood", "nature", "life", "holy", "yang", "star" }, "Heals you a little." },
}
local TRAIT = { drain = "drain", flow = "chill", vigor = "mend", might = "burn", haste = "stun", mind = "stun", guard = "chill", fortune = "mend", wealth = "pierce", ["break"] = "pierce", edge = "pierce" }
local FAMTXT = {}; for _, f in ipairs(FAM) do FAMTXT[f[1]] = f[3] end; FAMTXT.pierce = "Breaks through guards."
function B.family(name, traits)
	local n = string.lower(name or "")
	for _, f in ipairs(FAM) do for _, w in ipairs(f[2]) do if string.find(n, w, 1, true) then return f[1], f[3] end end end
	local t = TRAIT[tostring(traits or ""):match("%a+") or ""]          -- v28 part 31: elements with no telling word go by their first trait
	if t then return t, FAMTXT[t] end
	return "pierce", "Breaks through guards."
end
-- v28: real move sets. Each element family and each weapon type has 4 arts; you carry 4 (your arsenal) into every fight.
-- m = damage x attack, n = hits, fx = burn / stun / chill / drain / mend / pierce / guard / focus
local function mv(id, name, cost, m, n, fx, desc) return { id = id, name = name, cost = cost, m = m, n = n or 1, fx = fx, desc = desc } end
B.MOVES = {
	burn = { mv("burn1", "Ember Palm", 1, 0.9, 1, "burn", "A hot palm. Burns for three rounds."), mv("burn2", "Ash Wind", 2, 0.6, 3, "burn", "Three gusts of cinders."),
		mv("burn3", "Furnace Heart", 2, 0.4, 1, "focus", "Stoke your core: +2 Focus."), mv("burn4", "Sunfall", 3, 2.4, 1, "burn", "The sky's fire, brought down.") },
	stun = { mv("stun1", "Spark Finger", 1, 0.8, 1, "stun", "A jolt to a nerve. May stun."), mv("stun2", "Rolling Thunder", 2, 0.55, 3, "stun", "Three cracks of lightning."),
		mv("stun3", "Storm Step", 1, 0.7, 1, "guard", "Strike and slip aside: you are guarding."), mv("stun4", "Heaven's Verdict", 3, 2.2, 1, "stun", "A bolt that judges.") },
	chill = { mv("chill1", "Frost Touch", 1, 0.8, 1, "chill", "Numbs. Its next attack is weaker."), mv("chill2", "River Coil", 2, 0.5, 3, "chill", "Water wraps and squeezes."),
		mv("chill3", "Still Pond", 1, 0.3, 1, "mend", "Calm water closes your wounds."), mv("chill4", "Glacier Fall", 3, 2.3, 1, "chill", "A mountain of ice.") },
	drain = { mv("drain1", "Shadow Bite", 1, 0.9, 1, "drain", "Takes a little of its life."), mv("drain2", "Hungry Dark", 2, 0.55, 3, "drain", "Three mouths in the dark."),
		mv("drain3", "Void Veil", 1, 0.4, 1, "guard", "Wrap yourself in nothing: you are guarding."), mv("drain4", "Night Eats the Sun", 3, 2.2, 1, "drain", "Everything it has, yours.") },
	mend = { mv("mend1", "Green Breath", 1, 0.7, 1, "mend", "A blow that heals you."), mv("mend2", "Thorn Rain", 2, 0.5, 3, "pierce", "Thorns through any guard."),
		mv("mend3", "Root and Bough", 2, 0.3, 1, "mend", "Deep roots: a large heal."), mv("mend4", "Dawn Bloom", 3, 2.0, 1, "mend", "Light that cuts and mends.") },
	pierce = { mv("pierce1", "Needle Qi", 1, 0.9, 1, "pierce", "Through any guard."), mv("pierce2", "Split the Seam", 2, 0.55, 3, "pierce", "Three hits at the weak point."),
		mv("pierce3", "Mountain Stance", 1, 0.4, 1, "focus", "Root yourself: +2 Focus."), mv("pierce4", "The Unbroken Line", 3, 2.3, 1, "pierce", "One line that nothing stops.") },
	sword = { mv("sword1", "Rising Swallow", 1, 1.0, 1, nil, "A clean upward cut."), mv("sword2", "Plum Blossom Thrusts", 2, 0.5, 4, nil, "Four quick points."),
		mv("sword3", "Sword Wall", 1, 0.5, 1, "guard", "Cut and keep the blade between you."), mv("sword4", "Sword Intent", 3, 2.5, 1, "pierce", "The idea of a sword, through anything.") },
	sabre = { mv("sabre1", "Wolf Cleave", 1, 1.1, 1, nil, "A heavy chop."), mv("sabre2", "Tide Slashes", 2, 0.7, 2, nil, "Two crashing cuts."),
		mv("sabre3", "Reverse Edge", 1, 0.6, 1, "guard", "The back of the blade, and a guard."), mv("sabre4", "Crimson Wave", 3, 2.6, 1, "burn", "A cut that leaves the wound burning.") },
	spear = { mv("spear1", "Dragon Fang", 1, 1.0, 1, "pierce", "A thrust through the guard."), mv("spear2", "Hundred Bird Rain", 2, 0.35, 5, nil, "Five thrusts like falling birds."),
		mv("spear3", "Planted Shaft", 1, 0.5, 1, "guard", "Brace the spear: you are guarding."), mv("spear4", "Piercing the Clouds", 3, 2.5, 1, "pierce", "All your weight behind the point.") },
	fist = { mv("fist1", "Iron Knuckle", 1, 1.0, 1, nil, "A straight punch."), mv("fist2", "Hundred Palms", 2, 0.3, 6, nil, "Six palms faster than thought."),
		mv("fist3", "Mountain Breath", 1, 0.3, 1, "focus", "Settle and breathe: +2 Focus."), mv("fist4", "Collapse", 3, 2.6, 1, "stun", "A blow that stops the heart for a moment.") },
	bow = { mv("bow1", "Quick Shot", 1, 0.9, 1, nil, "An arrow from the hip."), mv("bow2", "Crescent Volley", 2, 0.45, 4, nil, "Four arrows in an arc."),
		mv("bow3", "Distance", 1, 0.5, 1, "guard", "Step back and loose: you are guarding."), mv("bow4", "Star Hunter", 3, 2.4, 1, "pierce", "An arrow that finds the gap.") },
	staff = { mv("staff1", "Sweep", 1, 0.9, 1, "chill", "Knocks its feet away: weaker next attack."), mv("staff2", "Wheel of Blows", 2, 0.5, 3, nil, "The staff spins and lands three times."),
		mv("staff3", "Pillar Guard", 1, 0.4, 1, "guard", "The staff upright between you."), mv("staff4", "Sea-Turning Sweep", 3, 2.4, 1, "stun", "A sweep that turns the world over.") },
	whip = { mv("whip1", "Serpent Flick", 1, 0.8, 1, "chill", "Stings and slows."), mv("whip2", "Nine Lashes", 2, 0.3, 5, nil, "Five cracks in a breath."),
		mv("whip3", "Coil", 1, 0.5, 1, "stun", "Wrap its arm. May stun."), mv("whip4", "Binding of Fate", 3, 2.2, 1, "stun", "The whip ties it to the ground.") },
	dual = { mv("dual1", "Twin Swallows", 1, 0.55, 2, nil, "Two blades at once."), mv("dual2", "Yin-Yang Storm", 2, 0.4, 4, nil, "Four cuts, left and right."),
		mv("dual3", "Crossed Blades", 1, 0.5, 1, "guard", "Cross them and catch the blow."), mv("dual4", "Mirror of Two Suns", 3, 1.25, 2, "burn", "Two great cuts that burn.") },
	dagger = { mv("dagger1", "Ghost Step", 1, 0.9, 1, "pierce", "From where it isn't looking."), mv("dagger2", "Thousand Cuts", 2, 0.25, 6, nil, "Small wounds, many of them."),
		mv("dagger3", "Vanish", 1, 0.3, 1, "guard", "You are not where it strikes."), mv("dagger4", "Heartseeker", 3, 2.7, 1, "drain", "Straight for the heart.") },
	hidden = { mv("hidden1", "Needle Rain", 1, 0.3, 3, nil, "Three needles."), mv("hidden2", "Poisoned Darts", 2, 0.5, 2, "drain", "Darts that keep taking."),
		mv("hidden3", "Smoke Pellet", 1, 0.2, 1, "guard", "Smoke, and you are guarding."), mv("hidden4", "Shadow Bloom", 3, 0.5, 6, "pierce", "A flower of blades from every side.") },
	body = { mv("body1", "Shoulder Charge", 1, 1.0, 1, "stun", "All of you, at once. May stun."), mv("body2", "Iron Body Rush", 2, 0.7, 2, nil, "Two crushing rushes."),
		mv("body3", "Iron Shirt", 1, 0.2, 1, "mend", "Harden and heal."), mv("body4", "Titan's Descent", 3, 2.6, 1, "stun", "You fall on it like a mountain.") },
	blunt = { mv("blunt1", "Earth Drum", 1, 1.1, 1, "stun", "A booming blow. May stun."), mv("blunt2", "Meteor Hammer", 2, 0.8, 2, nil, "Two falling stars."),
		mv("blunt3", "Gong Guard", 1, 0.4, 1, "guard", "Ring it and stand behind it."), mv("blunt4", "World-Splitting Gong", 3, 2.6, 1, "pierce", "Through guard, bone and stone.") },
}
B.MOVE = {}; for fam, l in pairs(B.MOVES) do for _, m in ipairs(l) do m.fam = fam; B.MOVE[m.id] = m end end
function B.wtype(G) local t = G.weapon and G.weapon.weaponType or nil; if t == "saber" then t = "sabre" end; return t and B.MOVES[t] and t or nil end
-- the arts you know: your element family's four, and your weapon's four
function B.known(G)
	local out = {}
	for _, m in ipairs(B.MOVES[(B.family(G.elementAffinity and G.elementAffinity.name))] or {}) do table.insert(out, m.id) end
	local w = B.wtype(G); if w then for _, m in ipairs(B.MOVES[w]) do table.insert(out, m.id) end end
	return out
end
-- ═════════ v28 part 31: Pokemon-style movesets. Every element you own teaches 4 moves of its own, your weapon teaches 4, and
-- you carry FIVE into a fight (G.flags.moveset = "id|id|id|id|id"), basics (Strike, Punch, Kick, Guard...) included.
-- Damage is a % of your ATK, and the % grows with the rarity of the element or weapon that taught it.
B.RARITY = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Transcendent = 5, Celestial = 6, Legendary = 7, Mythic = 8, Divine = 9 }
function B.rmult(r) return 1 + 0.1 * ((B.RARITY[r or ""] or 1) - 1) end          -- Common x1.0 ... Divine x1.8
B.SLOTS = 5
local ETPL = {          -- {E} = the element's own name
	burn = { { "{E} Palm", 1, 0.9, 1, "burn", "Burns for three rounds." }, { "{E} Gale", 2, 0.6, 3, "burn", "Three gusts that burn." }, { "{E} Heart", 2, 0.4, 1, "focus", "Stoke your core: +2 Focus." }, { "{E} Descends", 3, 2.4, 1, "burn", "The whole of it, brought down." } },
	stun = { { "{E} Finger", 1, 0.8, 1, "stun", "A jolt to a nerve. May stun." }, { "{E} Thunderclap", 2, 0.55, 3, "stun", "Three cracks. May stun." }, { "{E} Step", 1, 0.7, 1, "guard", "Strike and slip aside: you are guarding." }, { "{E} Verdict", 3, 2.2, 1, "stun", "One blow that judges." } },
	chill = { { "{E} Touch", 1, 0.8, 1, "chill", "Numbs: its next attack is weaker." }, { "{E} Coil", 2, 0.5, 3, "chill", "Wraps and squeezes three times." }, { "{E} Pool", 1, 0.3, 1, "mend", "Calm closes your wounds." }, { "{E} Avalanche", 3, 2.3, 1, "chill", "All of it at once." } },
	drain = { { "{E} Bite", 1, 0.9, 1, "drain", "Takes a little of its life." }, { "{E} Mouths", 2, 0.55, 3, "drain", "Three mouths that feed you." }, { "{E} Veil", 1, 0.4, 1, "guard", "Wrap yourself in it: you are guarding." }, { "{E} Devours", 3, 2.2, 1, "drain", "Everything it has, yours." } },
	mend = { { "{E} Breath", 1, 0.7, 1, "mend", "A blow that heals you." }, { "{E} Thorns", 2, 0.5, 3, "pierce", "Through any guard, three times." }, { "{E} Roots", 2, 0.3, 1, "mend", "Deep roots: a large heal." }, { "{E} Bloom", 3, 2.0, 1, "mend", "It cuts and it mends." } },
	pierce = { { "{E} Needle", 1, 0.9, 1, "pierce", "Through any guard." }, { "{E} Seams", 2, 0.55, 3, "pierce", "Three hits at the weak point." }, { "{E} Stance", 1, 0.4, 1, "focus", "Root yourself: +2 Focus." }, { "{E} Line", 3, 2.3, 1, "pierce", "One line that nothing stops." } },
}
local function cp(m, id, name, k, src) return { id = id, name = name, cost = m.cost, m = m.m * k, n = m.n, fx = m.fx, desc = m.desc, fam = m.fam, src = src } end
function B.elemMoves(e)
	if type(e) ~= "table" or not e.name then return {} end
	local fam = B.family(e.name, e.traits)
	local k, short, out = B.rmult(e.rarity), tostring(e.name):gsub("^The ", ""), {}
	for i, t in ipairs(ETPL[fam]) do
		out[i] = cp({ cost = t[2], m = t[3], n = t[4], fx = t[5], desc = t[6], fam = fam }, "el:" .. tostring(e.id or e.name) .. ":" .. i, (t[1]:gsub("{E}", short)), k, e.name .. " (" .. tostring(e.rarity or "Common") .. ")")
	end
	return out
end
function B.weaponMoves(G)
	local w = B.wtype(G); if not w then return {} end
	local k, out = B.rmult(G.weapon.rarity), {}
	for i, m in ipairs(B.MOVES[w]) do out[i] = cp(m, m.id, i == 4 and (tostring(G.weapon.name) .. ": " .. m.name) or m.name, k, tostring(G.weapon.name) .. " (" .. tostring(G.weapon.rarity or "Common") .. ")") end
	return out
end
-- everything you could equip: basics, then every element you own (best first), then your weapon. els = list of element tables.
function B.pool(G, els)
	local list, seen = {}, {}
	for _, id in ipairs({ "strike", "punch", "kick", "guard", "breathe", "twin", "burst" }) do
		for _, a in ipairs(B.ARTS) do if a.id == id then table.insert(list, { id = a.id, name = a.name, cost = a.cost, desc = a.desc, basic = true, src = "Basic" }) end end
	end
	local all = {}
	if type(G.elementAffinity) == "table" then table.insert(all, G.elementAffinity) end
	for _, e in ipairs(els or {}) do table.insert(all, e) end
	table.sort(all, function(a, b) local x, y = B.RARITY[a.rarity or ""] or 0, B.RARITY[b.rarity or ""] or 0; if x ~= y then return x > y end return tostring(a.name) < tostring(b.name) end)
	for _, e in ipairs(all) do local key = tostring(e.id or e.name); if not seen[key] then seen[key] = true; for _, m in ipairs(B.elemMoves(e)) do table.insert(list, m) end end end
	for _, m in ipairs(B.weaponMoves(G)) do table.insert(list, m) end
	pcall(function()          -- part 44: moves from your constitutions and the world-child
		for _, x in ipairs(require(game:GetService("ReplicatedStorage").XianBodies).moves(G)) do
			table.insert(list, { id = x.id, name = x.name, cost = x.cost, m = x.m * B.rmult(x.rarity), n = x.n or 1, fx = x.fx, desc = x.desc, src = x.src })
		end
	end)
	return list
end
function B.pct(m)
	if m.basic then local p = B.BASIC_PCT[m.id] or 0; return p > 0 and (p .. "% ATK") or "" end
	local p = math.floor(m.m * 100 + 0.5)
	return (m.n or 1) > 1 and (m.n .. " x " .. p .. "% ATK") or (p .. "% ATK")
end
-- the five you carry
function B.moveset(G, els)
	local pool, by = B.pool(G, els), {}
	for _, m in ipairs(pool) do by[m.id] = m end
	local out, used = {}, {}
	for id in tostring((G.flags or {}).moveset or ""):gmatch("[^|]+") do if by[id] and not used[id] and #out < B.SLOTS then used[id] = true; table.insert(out, by[id]) end end
	if #out == 0 then          -- default: Strike, Guard, your best element's opener and finisher, your weapon's opener (or Circulate)
		local first, w = nil, B.weaponMoves(G)
		for _, m in ipairs(pool) do if m.id:sub(1, 3) == "el:" then first = first or m.id:match("^(el:.+):%d$") end end
		for _, id in ipairs({ "strike", "guard", first and (first .. ":1") or "kick", first and (first .. ":4") or "burst", w[1] and w[1].id or "breathe" }) do
			if by[id] and not used[id] and #out < B.SLOTS then used[id] = true; table.insert(out, by[id]) end
		end
	end
	return out, pool
end
-- your arsenal: the four you carry (G.flags.arsenal = "id|id|id|id"); by default two of each
function B.arsenal(G)
	local k, set = B.known(G), {}; for _, id in ipairs(k) do set[id] = true end
	local out = {}
	for id in tostring((G.flags or {}).arsenal or ""):gmatch("[^|]+") do if set[id] and #out < 4 then table.insert(out, id) end end
	if #out == 0 then
		local pick = { k[1], k[2], k[5] or k[3], k[6] or k[4] }
		for _, id in ipairs(pick) do if id and #out < 4 then table.insert(out, id) end end
	end
	return out
end
-- v28: a foe can have a signature move (foe.sig = { name, m, tell, fx }); fx: drain (heals it), rend (takes your Focus), shatter (ignores guard)
function B.intentOf(s)
	if s.intent == "sig" and s.foe.sig then return { s.foe.sig.name, s.foe.sig.m, s.foe.sig.tell } end
	return B.INTENT[s.intent] or B.INTENT.strike
end
local function nextIntent(s)
	if s.intent == "gather" then return "release" end
	local r = s.rnd()
	if s.foe.sig and s.intent ~= "sig" and r >= 0.80 and r < 0.92 then return "sig" end
	return r < 0.5 and "strike" or r < 0.74 and "heavy" or r < 0.88 and "guard" or "gather"
end
-- me: hp max atk crit ult(nil or {name mult charge}) rank family regen steal revive     foe: name hp max atk
function B.new(me, foe, o)
	o = o or {}
	return { me = me, foe = foe, focus = 2 + (me.tide and 3 or 0), round = 1, charge = 0, burn = 0, chill = false, rounds = o.rounds, rnd = o.rnd or math.random, intent = "strike" }
end
function B.can(s, id)
	if s.over then return false end
	if id == "ult" then return s.me.ult ~= nil and s.charge >= s.me.ult.charge end
	local mm = s.me.moves and s.me.moves[id] or B.MOVE[id]
	if mm then return s.focus >= mm.cost end
	for _, a in ipairs(B.ARTS) do if a.id == id then return s.focus >= a.cost end end
	return false
end
local function r0(x) return math.max(1, math.floor(x)) end
function B.act(s, id, fmt)
	if not B.can(s, id) then return nil end
	fmt = fmt or tostring
	local me, foe, out = s.me, s.foe, { dealt = 0, taken = 0, lines = {} }
	local function say(t, k) table.insert(out.lines, { t, k or "n" }) end
	local function hit(m, pierce, label)
		local crit = s.rnd() < me.crit
		local d = r0(me.atk * m * (0.9 + s.rnd() * 0.2) * (crit and 1.8 or 1) * ((s.intent == "guard" and not pierce) and 0.5 or 1))
		foe.hp = math.max(0, foe.hp - d); out.dealt += d; out.crit = out.crit or crit
		if me.steal > 0 then me.hp = math.min(me.max, me.hp + d * me.steal) end
		say(("%s hits for %s%s"):format(label, fmt(d), crit and ", critical" or ""), crit and "g" or "n")
	end
	local guard, stun = false, false
	for _, a in ipairs(B.ARTS) do if a.id == id then s.focus -= a.cost end end
	local mvx = s.me.moves and s.me.moves[id] or B.MOVE[id]
	if mvx then
		s.focus -= mvx.cost
		local fx = mvx.fx
		for i = 1, mvx.n do if foe.hp > 0 then hit(mvx.m, fx == "pierce", mvx.n > 1 and (mvx.name .. " " .. i) or mvx.name) end end
		if fx == "burn" then s.burn = 3 elseif fx == "stun" then stun = s.rnd() < 0.45 elseif fx == "chill" then s.chill = true
		elseif fx == "drain" then me.hp = math.min(me.max, me.hp + me.max * 0.08) elseif fx == "mend" then local h = me.max * (mvx.m < 0.35 and 0.22 or 0.1); me.hp = math.min(me.max, me.hp + h); say("You restore " .. fmt(r0(h)), "b")
		elseif fx == "guard" then guard = true; say("You are guarding", "b") elseif fx == "focus" then s.focus += 2; say("+2 Focus", "b") end
	end
	if id == "strike" then hit(1, false, "Strike"); s.focus += 1
	elseif id == "punch" then hit(0.7, false, "Punch"); s.focus += 2
	elseif id == "kick" then hit(1.2, false, "Kick"); if s.rnd() < 0.35 then s.chill = true; say("It staggers", "b") end
	elseif id == "twin" then hit(0.75, false, "First strike"); hit(0.75, false, "Second strike")
	elseif id == "guard" then guard = true; say("You raise your guard", "b")
	elseif id == "burst" then hit(2.3, false, "Qi Burst")
	elseif id == "breathe" then local h = me.max * 0.2; me.hp = math.min(me.max, me.hp + h); say("You restore " .. fmt(r0(h)), "b")
	elseif id == "element" then
		hit(1.3, me.family == "pierce", "Element Art")
		if me.family == "burn" then s.burn = 3 elseif me.family == "stun" then stun = s.rnd() < 0.45 elseif me.family == "chill" then s.chill = true
		elseif me.family == "drain" then me.hp = math.min(me.max, me.hp + me.max * 0.07) elseif me.family == "mend" then me.hp = math.min(me.max, me.hp + me.max * 0.08) end
	elseif id == "ult" then s.charge = 0; hit(me.ult.mult, true, me.ult.name) end
	if id ~= "ult" then s.charge = math.min(me.ult and me.ult.charge or 100, s.charge + (18 + (me.rank or 0) * 2) * (1 + (me.mind or 0))) end
	if foe.hp > 0 and s.burn > 0 then s.burn -= 1; local d = r0(me.atk * 0.35); foe.hp = math.max(0, foe.hp - d); out.dealt += d; say("Fire burns for " .. fmt(d), "g") end
	-- the foe's turn
	local I = B.intentOf(s)
	if foe.hp > 0 then
		if stun then say(foe.name .. " is stunned", "b")
		elseif I[2] > 0 then
			if s.rnd() < 0.08 then say("You slip past " .. foe.name, "b")
			else
				local d = r0(foe.atk * I[2] * (0.85 + s.rnd() * 0.3) * ((guard and not (s.intent == "sig" and s.foe.sig and s.foe.sig.fx == "shatter")) and 0.35 or 1) * (s.chill and 0.5 or 1) * (1 - (me.guard or 0)))
				if me.iron then me.iron = false; d = 0; say("Iron Hour: the blow does nothing", "b") end
				me.hp = math.max(0, me.hp - d); out.taken = d; s.chill = false
				say(("%s: %s for %s"):format(foe.name, I[1]:lower(), fmt(d)), "r")
				if s.intent == "sig" and foe.sig then
					if foe.sig.fx == "drain" then foe.hp = math.min(foe.max, foe.hp + d * 0.5); say(foe.name .. " drinks your strength", "r")
					elseif foe.sig.fx == "rend" then s.focus = math.max(0, s.focus - 1); say("You lose 1 Focus", "r") end
				end
			end
			if guard and me.hp > 0 then hit(I[2] > 1 and 0.9 or 0.5, true, "Counter") end
		end
	end
	if me.hp > 0 and me.regen > 0 then me.hp = math.min(me.max, me.hp + me.max * me.regen) end
	if me.hp <= 0 and me.revive then me.revive = false; me.hp = me.max * 0.3; say("Your bloodline refuses to die", "g") end
	s.focus = math.min(B.FOCUS, s.focus + 1)
	if foe.hp <= 0 then s.over = "won" elseif me.hp <= 0 then s.over = "lost" elseif s.rounds and s.round >= s.rounds then s.over = "won"; say("You endured " .. s.rounds .. " rounds", "g") end
	s.round += 1; s.intent = nextIntent(s)
	return out
end

function B.instinct(s)
	if B.can(s, "ult") and s.intent ~= "heavy" and s.intent ~= "release" and s.intent ~= "sig" then return "ult" end
	if s.intent == "heavy" or s.intent == "release" or (s.intent == "sig" and s.foe.sig and s.foe.sig.fx ~= "shatter") then return "guard" end
	if s.me.hp < s.me.max * 0.4 and B.can(s, "breathe") then return "breathe" end
	if s.intent == "guard" then return (s.me.family == "pierce" and B.can(s, "element")) and "element" or "strike" end
	if B.can(s, "burst") then return "burst" end
	return B.can(s, "twin") and "twin" or "strike"
end
function B.clanUlt(G)          -- v28: no weapon soul? your clan has a secret art
	if not (G.clan and G.clan.name) then return nil end
	return { name = G.clan.name .. ": Secret Art", form = 1, mult = 2.6 + (G.clan.tier or 0) * 0.25, charge = 100 }
end
function B.els(P) local ok, x = pcall(function() return P.extra(true).elements end); return ok and x or {} end
function B.me(G, P, Core, XC)
	local br, ws = Core.bloodRank(G), Core.weaponStats(G)
	local moves = {}; for _, m in ipairs((B.moveset(G, B.els(P)))) do if not m.basic then moves[m.id] = m end end
	return { moves = moves, hp = G.hpMax or 50, max = G.hpMax or 50, atk = math.max(1, XC.getPlayerAtk(G)), crit = ws.crit, ult = Core.ult(G) or B.clanUlt(G), rank = ws.rank, family = (B.family(G.elementAffinity and G.elementAffinity.name, G.elementAffinity and G.elementAffinity.traits)), regen = br >= 6 and 0.02 or 0, revive = br >= 7, tide = Core.hasSign(G, "tide"), iron = Core.hasSign(G, "iron"), guard = math.min(0.6, Core.traitB(G, "guard") + Core.hyB(G, "guard") + Core.conB(G, "guard")), mind = Core.traitB(G, "mind") + Core.conB(G, "mind"), steal = math.min(0.6, Core.traitB(G, "drain") + Core.hyB(G, "drain") + Core.conB(G, "drain") + (br >= 8 and 0.1 or 0)) }
end
function B.quick(me, foe) local s = B.new(me, foe); local n = 0; while not s.over and n < 60 do n += 1; B.act(s, B.instinct(s)) end return s.over == "won", n, s end

-- ═════════════════════════════════ the screen
-- the moveset picker (battle screen and Arsenal tab): tap to equip or unequip, five at most
function B.picker(parent, K, G, els, onDone, z)
	z = z or 1
	local mk, text, button, round = K.mk, K.text, K.button, K.round
	local C3, U = Color3.fromRGB, UDim2.new
	local ON, OFF = C3(70, 100, 160), C3(52, 48, 66)
	local cur, pool = B.moveset(G, els)
	local chosen, order = {}, {}
	for _, m in ipairs(cur) do chosen[m.id] = true; table.insert(order, m.id) end
	local pk = mk("Frame", parent, { Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C3(28, 25, 40), BorderSizePixel = 0, ZIndex = z }); round(pk, 10)
	mk("UIPadding", pk, { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
	mk("UIListLayout", pk, { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
	local head = text(pk, "", 14, C3(255, 205, 90), Enum.Font.GothamBold, { ZIndex = z + 1 })
	local function count() return #order end
	local function upd() head.Text = ("YOUR MOVESET  %d / %d     Tap a move to equip or remove it."):format(count(), B.SLOTS) end
	local lastSrc
	for _, m in ipairs(pool) do
		if m.src ~= lastSrc then lastSrc = m.src; text(pk, m.src == "Basic" and "BASICS" or ("FROM " .. m.src:upper()), 11, C3(150, 142, 170), Enum.Font.GothamBold, { ZIndex = z + 1 }) end
		local b, mark; b = button(pk, "", chosen[m.id] and ON or OFF, function()
			if chosen[m.id] then chosen[m.id] = nil; table.remove(order, table.find(order, m.id))
			elseif count() < B.SLOTS then chosen[m.id] = true; table.insert(order, m.id) end
			mark(); upd()
		end, { Size = U(1, 0, 0, 40), ZIndex = z + 1 })
		b.Name = "PMT_M_" .. m.id
		local pc = B.pct(m)
		text(b, ("%s   %s   %s"):format(m.name, m.cost > 0 and (m.cost .. " Focus") or "free", pc), 13, C3(232, 226, 242), Enum.Font.GothamBold, { Position = U(0, 10, 0, 3), Size = U(1, -20, 0, 16), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, ZIndex = z + 2 })
		local eq = text(b, "", 11, C3(110, 230, 150), Enum.Font.GothamBold, { Position = U(1, -100, 0, 4), Size = U(0, 90, 0, 16), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = z + 3 })
		mark = function()          -- part 44: the skin keeps the border it was born with, so say it in words and repaint the border too
			b.BackgroundColor3 = chosen[m.id] and ON or OFF; eq.Text = chosen[m.id] and "EQUIPPED" or ""
			local st = b:FindFirstChildOfClass("UIStroke"); if st then st.Color = chosen[m.id] and C3(110, 150, 230) or C3(70, 70, 76) end
		end
		task.defer(mark)
		text(b, m.desc or "", 11, C3(200, 198, 214), Enum.Font.Gotham, { Position = U(0, 10, 0, 21), Size = U(1, -20, 0, 16), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = z + 2 })
	end
	local done = button(pk, "Save moveset", C3(110, 230, 150), function()
		if count() == 0 then return end
		G.flags = G.flags or {}; G.flags.moveset = table.concat(order, "|")
		if onDone then onDone() end
	end, { Size = U(1, 0, 0, 36), ZIndex = z + 1 })
	done.Name = "PMT_SaveMoves"
	upd()
	return pk
end
function B.open(ctx, P, Core, quest, npc)
	local RS, Tween = game:GetService("ReplicatedStorage"), game:GetService("TweenService")
	local K, G = P.kit, ctx.G
	local mk, card, text, button, row, bar, round, line = K.mk, K.card, K.text, K.button, K.row, K.bar, K.round, K.line
	local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
	local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
	local GOLD, GREEN, RED, BLUE, DIM, INK, GREY = C3(255, 205, 90), C3(110, 230, 150), C3(235, 95, 90), C3(130, 195, 255), C3(150, 142, 170), C3(232, 226, 242), C3(86, 80, 104)
	local XC, XQ = require(RS.XianCombat), require(RS.XianQuests)
	local gui = ctx.tabPanels.cultivate:FindFirstAncestorOfClass("ScreenGui")
	local old = gui:FindFirstChild("XBattle"); if old then old:Destroy() end
	G.quests = G.quests or {}; for _, k in ipairs({ "active", "completed", "notifications" }) do if type(G.quests[k]) ~= "table" then G.quests[k] = {} end end
	local _, famText = B.family(G.elementAffinity and G.elementAffinity.name)
	local s = B.new(B.me(G, P, Core, XC),
		{ name = npc.name, hp = math.floor(npc.currentHp * ((G.flags and G.flags.hard) and 1.5 or 1)), max = math.floor(npc.maxHp * ((G.flags and G.flags.hard) and 1.5 or 1)), atk = math.max(1, math.floor(npc.atk * ((G.flags and G.flags.hard) and 1.5 or 1))), sig = npc.sig }, { rounds = quest.surviveRounds })          -- v27: HARD foes hit harder
	local ov = mk("TextButton", gui, { Name = "XBattle", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(4, 3, 9), BackgroundTransparency = 0.12, AutoButtonColor = false, Text = "", ZIndex = 200 })
	do local dim = Instance.new("Frame"); dim.Name = "Dim"; dim:SetAttribute("InkSkip", true); dim.Size = U(1, 0, 1, 0); dim.BackgroundColor3 = C3(4, 3, 9); dim.BackgroundTransparency = 0.12; dim.BorderSizePixel = 0; dim.ZIndex = 199; dim.Parent = ov end          -- part 54: the theme clears the overlay itself, and the page behind showed through the fight
	local box = mk("ScrollingFrame", ov, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1, -32, 1, -24), BackgroundColor3 = C3(15, 14, 21), BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = U(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 201 })
	round(box, 12); line(box, C3(60, 54, 80), 1); mk("UISizeConstraint", box, { MaxSize = V2(760, 560) })
	mk("UIPadding", box, { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) })
	local bl = mk("UIListLayout", box, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	box.AutomaticCanvasSize = Enum.AutomaticSize.None          -- v28 part 30: automatic sizing left the Close/Flee row below the scroll range
	local function canvas() box.CanvasSize = U(0, 0, 0, bl.AbsoluteContentSize.Y + 40) end
	bl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(canvas); task.defer(canvas)
	text(box, quest.name, 20, INK, BOLD)
	pcall(function()          -- v28: a painted battle screen (your weapon, or your element)
		local A = require(RS.XianArt)
		local wt = B.wtype(G); if wt == "sabre" then wt = "saber" end
		local key = (wt and A.ID[wt] and wt) or (G.elementAffinity and A.rollKey(G.elementAffinity, "Element"))
		if key then A.banner(box, key, 110) end
	end)
	local hp = row(box, 60)
	local function side(x, name, col)
		local f = round(mk("Frame", hp, { Position = U(x, x > 0 and 5 or 0, 0, 0), Size = U(0.5, -5, 1, 0), BackgroundColor3 = C3(22, 20, 31), BorderSizePixel = 0 }), 10)
		mk("UIPadding", f, { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
		text(f, name, 14, col, BOLD, { Size = U(0.6, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
		local v = text(f, "", 13, INK, BOLD, { Size = U(0.4, 0, 0, 18), Position = U(0.6, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
		local b = bar(f, col, 10); b.Parent.Position = U(0, 0, 0, 28)
		return { f = f, v = v, b = b }
	end
	local A, Z = side(0, "You", GREEN), side(0.5, npc.name, RED)
	local ic = card(box, RED, 10); local it = text(ic, "", 14, RED, BOLD)
	local fr = row(box, 20); text(fr, "Focus", 13, BLUE, BOLD, { Size = U(0, 60, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
	local pips = {}
	for i = 1, B.FOCUS do pips[i] = round(mk("Frame", fr, { AnchorPoint = V2(0, 0.5), Position = U(0, 40 + i * 22, 0.5, 0), Size = U(0, 14, 0, 14), BackgroundColor3 = BLUE, BorderSizePixel = 0 }), 7) end
	local gr = mk("Frame", box, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIGridLayout", gr, { CellSize = U(1 / 3, -6, 0, 62), CellPadding = U(0, 8, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	local btn, act = {}, nil
	local show = (B.moveset(G, B.els(P)))          -- v28 part 31: the five moves you equipped, nothing else
	for i, a in ipairs(show) do
		local b = button(gr, "", a.cost > 0 and C3(70, 100, 160) or GREY, function() act(a.id) end, { LayoutOrder = i, ClipsDescendants = true })
		text(b, a.name, 14, INK, BOLD, { Position = U(0, 10, 0, 8), Size = U(1, -70, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false })
		text(b, a.cost > 0 and (a.cost .. " Focus") or "free", 12, a.cost > 0 and BLUE or DIM, BOLD, { Position = U(0, 10, 0, 8), Size = U(1, -20, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
		b.Name = "PMT_Move" .. i
		text(b, (B.pct(a) ~= "" and (B.pct(a) .. ".  ") or "") .. (a.id == "element" and famText or a.desc), 12, C3(200, 198, 214), REG, { Position = U(0, 10, 0, 27), Size = U(1, -20, 0, 32), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Top })
		btn[a.id] = b
	end
	do          -- v28 part 31: change your five before the first blow
		local cb = button(box, "Change moveset  (before the first blow)", C3(60, 56, 84), function()
			if s.round > 1 or s.over then return end
			local pk = B.picker(box, K, G, B.els(P), function() pcall(ctx.saveG); B.open(ctx, P, Core, quest, npc) end, 205)
			pk.LayoutOrder = -1
		end, { Size = U(1, 0, 0, 30), TextSize = 13 })
		cb.Name = "PMT_ChangeMoves"
		task.spawn(function() while cb.Parent do if s.round > 1 or s.over then cb:Destroy() break end task.wait(0.2) end end)          -- gone once the first blow lands
	end
	local ub = s.me.ult and button(box, "", C3(255, 140, 80), function() act("ult") end, { Size = U(1, 0, 0, 40), TextSize = 14 }) or nil
	local uf = ub and round(mk("Frame", ub, { BackgroundColor3 = C3(255, 140, 80), BackgroundTransparency = 0.65, BorderSizePixel = 0, Size = U(0, 0, 1, 0) }), 7) or nil
	local lg = mk("Frame", box, { BackgroundTransparency = 1, Size = U(1, 0, 0, 112), ClipsDescendants = true }); mk("UIListLayout", lg, { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder })
	local lines = {}
	local COL = { n = INK, g = GOLD, b = BLUE, r = RED }
	local function say(t, k)
		table.insert(lines, 1, text(lg, t, 13, COL[k] or INK, REG, { ZIndex = 202 }))
		while #lines > 6 do table.remove(lines):Destroy() end
		for i, l in ipairs(lines) do l.LayoutOrder = i; l.TextTransparency = (i - 1) * 0.12 end
	end
	local foot = row(box, 36)
	local fb = button(foot, quest.mission and "Withdraw" or "Flee   -3 karma", GREY, nil, { Size = U(0, 180, 1, 0) })
	local function pop(f, t, col)
		local l = text(f, t, 20, col, BOLD, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(0, 160, 0, 24), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4, ZIndex = 220 })
		Tween:Create(l, TweenInfo.new(0.7, Enum.EasingStyle.Quad), { Position = U(0.5, 0, 0, -6), TextTransparency = 1, TextStrokeTransparency = 1 }):Play(); task.delay(0.8, function() l:Destroy() end)
	end
	for _, d in ipairs(box:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 202 end end
	for _, b in pairs(btn) do for _, t in ipairs(b:GetChildren()) do if t:IsA("GuiObject") then t.ZIndex = 203 end end end
	if uf then uf.ZIndex = 201; ub.ZIndex = 202 end
	local function draw()
		local function s1(X, c, m) X.v.Text = Core.fmt(math.ceil(c)) .. " / " .. Core.fmt(m); Tween:Create(X.b, TweenInfo.new(0.2), { Size = U(math.clamp(c / m, 0, 1), 0, 1, 0) }):Play() end
		s1(A, s.me.hp, s.me.max); s1(Z, s.foe.hp, s.foe.max)
		-- part 54: the music listens to these: an extreme fight is one against somebody far above you, or one you are close to losing
		if not ov:GetAttribute("Extreme") and ((s.foe.max * s.foe.atk) >= (s.me.max * s.me.atk) * 1.6 or s.me.hp <= s.me.max * 0.35 or npc.boss) then ov:SetAttribute("Extreme", true) end
		ov:SetAttribute("Result", s.over or nil)
		local I = B.intentOf(s)
		it.Text = s.over and (s.over == "won" and "Victory" or "Defeat") or (I[3] .. (s.rounds and ("    Endure: round %d of %d"):format(s.round, s.rounds) or ""))
		it.TextColor3 = s.over == "won" and GREEN or (s.over or I[2] >= 2) and RED or I[2] == 0 and BLUE or GOLD
		local st = ic:FindFirstChildOfClass("UIStroke"); if st then st.Color = it.TextColor3 end
		for i, p in ipairs(pips) do p.BackgroundTransparency = i <= s.focus and 0 or 0.8 end
		for id, b in pairs(btn) do local on = B.can(s, id); b.BackgroundTransparency = on and 0 or 0.6; for _, t in ipairs(b:GetChildren()) do if t:IsA("TextLabel") then t.TextTransparency = on and 0 or 0.55 end end end
		if ub then
			local k = s.charge / s.me.ult.charge
			ub.Text = k >= 1 and ("ULTIMATE   " .. s.me.ult.name) or ("%s   %d%%"):format(s.me.ult.name, math.floor(k * 100)); ub.BackgroundTransparency = k >= 1 and 0 or 0.5
			Tween:Create(uf, TweenInfo.new(0.2), { Size = U(math.clamp(k, 0, 1), 0, 1, 0) }):Play()
		end
	end
	local function finish()
		if s.over == "won" then
			pcall(P.count, "fight"); Core.addMastery(G, 15)
			if quest.onWin then for _, l in ipairs(quest.onWin() or {}) do say(l, "g") end; fb.Text = "Close"; gr.Visible = false; task.defer(function() box.CanvasPosition = V2(0, 1e5) end); for _, f in ipairs({ ctx.updateSidebar, ctx.saveG }) do pcall(f) end return end
			G.inventory = G.inventory or {}
			local got = {}
			for _, i in ipairs(XQ.rollLoot(quest.npcTemplate and quest.npcTemplate.difficulty or 1, Core.hasSign(G, "reap") and 3 or 2)) do table.insert(G.inventory, i); table.insert(got, i.name) end
			G.spiritStones = (G.spiritStones or 0) + (quest.rewardSS or 0)
			say("Won " .. Core.fmt(quest.rewardSS or 0) .. " stones" .. (#got > 0 and (", " .. table.concat(got, ", ")) or ""), "g")
			G.quests.completed = G.quests.completed or {}; G.quests.completed[quest.id] = { completedAt = os.time() }; G.quests.active[quest.id] = nil
		else
			G.quests.active[quest.id] = nil; local lost = quest.onLose and quest.onLose() or nil
			if G.flags and G.flags.arcTest and ctx.arcTestDeath then task.defer(ctx.arcTestDeath) end          -- v26: dying on a test arc resets story and cultivation
			say(type(lost) == "string" and lost or quest.mission and "You are carried home. Nothing is lost." or "You lost. Grow stronger and return.", "r")
		end
		for _, f in ipairs({ ctx.updateSidebar, ctx.saveG }) do pcall(f) end
		fb.Text = "Close"
		gr.Visible = false          -- v28 part 30: the fight is over, so hide the moves and bring Close into view
		task.defer(function() box.CanvasPosition = V2(0, 1e5) end)
		for _, id in ipairs({ "sect", "quest" }) do if P.rebuild[id] then pcall(P.rebuild[id]) end end
	end
	local busy = 0
	act = function(id)
		if os.clock() < busy or not B.can(s, id) then return end
		busy = os.clock() + 0.22
		local o = B.act(s, id, Core.fmt); if not o then return end
		Core.addMastery(G, 3)
		for _, l in ipairs(o.lines) do say(l[1], l[2]) end
		if o.dealt > 0 then pop(Z.f, "-" .. Core.fmt(o.dealt), o.crit and GOLD or INK) end
		if o.taken > 0 then pop(A.f, "-" .. Core.fmt(o.taken), RED) end
		if s.over then finish() end
		draw()
	end
	fb.MouseButton1Click:Connect(function()
		if not s.over then G.quests.active[quest.id] = nil; if not quest.mission then G.karma = math.clamp((G.karma or 0) - 3, -250, 250) end end
		ov:Destroy()
	end)
	if npc.description and npc.description ~= "" then say(npc.description, "n") end
	if G.flags and G.flags.hard then say("HARD: this foe is half as strong again.", "r") end          -- v28: HARD shows where it bites
	draw()
	return s
end
-- v28: Seek Battle. Someone on the road wants a fight; stones and mastery if you win. Once a minute.
local FOES = {          -- v28: everyone on the road has a move of their own, and a reason to be there
	{ "a bandit chief", "He has eleven men behind him and wants you to see all of them. He came alone to this part, which tells you something.", { name = "Toll of the Pass", m = 1.6, tell = "He hefts the toll-axe. Guard!", fx = "rend" } },
	{ "a sect's sword-for-hire", "Paid to test strangers on this road. She looks bored. She stops looking bored when you draw.", { name = "Hired Edge", m = 1.8, tell = "A paid, perfect cut is coming. Guard!", fx = nil } },
	{ "a rogue cultivator", "Thrown out of three sects for the same reason. He smiles like the reason is a joke you will get soon.", { name = "Stolen Technique", m = 1.5, tell = "He is using someone else's art. It drinks.", fx = "drain" } },
	{ "a starving spirit wolf", "Ribs like a ladder. It does not want to fight you. It wants to eat, and you are what there is.", { name = "Hunger Bite", m = 1.7, tell = "It crouches to bite. It will drink your strength.", fx = "drain" } },
	{ "an arrogant young master", "Silk, jade, and a retinue that keeps a careful distance. 'Kneel,' he says, 'and I will forget your face.'", { name = "Family Treasure", m = 2.2, tell = "He pulls out a treasure he did not earn. It breaks guards.", fx = "shatter" } },
	{ "a tomb guardian", "Stone and old orders. It does not know the dynasty it guards has been gone for four hundred years.", { name = "Seal of the Dead", m = 1.6, tell = "It raises the seal. Your Focus will slip.", fx = "rend" } },
	{ "a bounty hunter with your face on a poster", "The likeness is poor. The price is good. He folds the poster neatly before he starts.", { name = "Net and Hook", m = 1.5, tell = "The net is coming. Your Focus will slip.", fx = "rend" } },
	{ "a street singer who used to be famous", "Forty years ago they sang about him. He still knows every word, and the fists that went with them.", { name = "The Old Song", m = 2.0, tell = "He starts to sing. Nothing you hold up will stop this.", fx = "shatter" } },
}
function B.seek()
	local RS = game:GetService("ReplicatedStorage")
	local sh = require(RS.XianShared); local cx = sh and sh.ctx; if not (cx and cx.tabPanels) then return false end
	local G = cx.G; G.flags = G.flags or {}
	local now = os.time(); if (G.flags.seekAt or 0) > now then return false, "You are still catching your breath." end
	G.flags.seekAt = now + 60
	local P, Core, XC = require(RS.XianPanels), require(RS.XianCore), require(RS.XianCombat)
	local diff = 0.8 + math.random() * 0.8
	local atk = math.max(5, XC.getPlayerAtk(G)); local hp = math.floor(atk * 6 * diff)
	local F = FOES[math.random(#FOES)]; local name = F[1]
	local npc = { name = (name:gsub("^%l", string.upper)), maxHp = hp, currentHp = hp, atk = math.max(1, math.floor((G.hpMax or 50) * 0.11 * diff)), description = F[2], sig = F[3] }
	local reward = math.floor(120 * 2.2 ^ math.min(G.majorRealm or 0, 20) * diff * Core.incomeMult(G))
	B.open(cx, P, Core, { mission = true, id = "seek_battle", name = "Seek battle:  " .. name, onWin = function()
		G.spiritStones = (G.spiritStones or 0) + reward; Core.addMastery(G, 10)
		return { ("You win. %s stones, and the road remembers your name a little better."):format(Core.fmt(reward)) }
	end }, npc)
	return true
end
return B
