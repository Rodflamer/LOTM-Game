-- XianStoryX v11: the branching story engine. Draws the Story tab and decides what the player can do in every part.
--  LOOPS     have goals; progress is saved per part. Reaching goals opens instant actions, choices and the way forward.
--  INSTANTS  happen once and cannot be undone. Some close choices in the same part: the card says so BEFORE you press it.
--  CHOICES   show their requirement when locked (alignment rank, path, realm, loop goals, earlier deeds) instead of hiding.
--  ARCS      (XianArcs) interrupt the road depending on who you are and what you have done, then return you to it.
-- The old steps (XianStory..XianStory133) all run through this, so every part has loops, instants and consequences.
local RS = game:GetService("ReplicatedStorage")
local X = {}
local Core
local function core() Core = Core or require(RS:WaitForChild("XianCore")); return Core end
local NL = string.char(10)

-- ───────────────────────────── state
function X.prog(G, id)
	G.storyProg = G.storyProg or {}
	local p = G.storyProg[id]; if type(p) ~= "table" then p = {}; G.storyProg[id] = p end
	p.loops = p.loops or {}; p.inst = p.inst or {}; p.closed = p.closed or {}
	return p
end
function X.deeds(G) G.deeds = G.deeds or {}; return G.deeds end
function X.deed(G, tag, n) if tag then local d = X.deeds(G); d[tag] = (d[tag] or 0) + (n or 1) end end
function X.kind(G) return G.hybridPath and "hybrid" or ((G.path and G.path ~= "none") and G.path or "none") end

-- ───────────────────────────── loop library: what you could DO in a place
-- kind: qi, stones, insight, hp, body, mastery, herbs, sect, karma+ / karma-
local L = {
	town = { { "Work the market stalls", "Haul, weigh, haggle. Honest coin.", "stones", 5 }, { "Listen in the teahouse", "Every rumour costs one cup.", "insight", 4 }, { "Patrol the lanes at night", "Someone should.", "karma+", 4 }, { "Collect debts for the broker", "Nobody asks how.", "karma-", 4 }, { "Spar with the town guard", "They are slow. You are learning.", "mastery", 6 } },
	temple = { { "Sit with the bell", "Breathe in when it rings. Breathe out when it stops.", "qi", 6 }, { "Copy the faded sutras", "Your hand learns before you do.", "insight", 6 }, { "Sweep the thousand steps", "The dust always returns. So do you.", "body", 5 }, { "Tend the sick at the gate", "They come before dawn.", "karma+", 4 } },
	wild = { { "Track the spirit herd", "Read broken grass like scripture.", "mastery", 5 }, { "Breathe with the forest", "Qi moves in sap and stone.", "qi", 6 }, { "Gather wild herbs", "Bitter roots, sweet profit.", "herbs", 5 }, { "Climb the wind ridge", "Hands bleed. Then they do not.", "body", 5 }, { "Hunt without mercy", "Leave nothing for the crows.", "karma-", 4 } },
	ruin = { { "Clear the fallen halls", "Stone by stone.", "body", 5 }, { "Decipher the wall script", "Half of it argues with the other half.", "insight", 6 }, { "Draw on the leyline crack", "It tastes of iron and old rain.", "qi", 6 }, { "Sift the rubble for relics", "Mostly nails. Not always.", "stones", 5 }, { "Feed the sealed thing", "It asks for very little. At first.", "karma-", 3 } },
	war = { { "Hold the line", "Nobody remembers the ones who stood.", "mastery", 6 }, { "Carry the wounded", "Both banners. Same blood.", "karma+", 4 }, { "Strip the fallen", "They will not need it.", "karma-", 4 }, { "Study both generals' maps", "One of them is wrong.", "insight", 5 }, { "Harden your body in the mud", "Drill until you stop counting.", "body", 5 } },
	throne = { { "Withstand the pressure", "The air here has weight.", "hp", 6 }, { "Circulate against the seal", "Push. Rest. Push.", "qi", 7 }, { "Read the warden's marks", "Each scratch is a year.", "insight", 6 }, { "Temper your weapon in seal-light", "It sings, very quietly.", "mastery", 6 }, { "Whisper to the prisoner", "It knows your name already.", "karma-", 4 }, { "Mend the broken wards", "Yours will not be the last hands.", "karma+", 4 } },
	archive = { { "Walk the index", "Nine thousand drawers. One is warm.", "insight", 6 }, { "Transcribe a dying scroll", "It ends when you lift the brush.", "karma+", 4 }, { "Meditate on a single character", "Today: 'return'.", "qi", 6 }, { "Trade copies to collectors", "Knowledge wants to be paid for.", "stones", 5 }, { "Burn what frightens you", "The ash has an opinion.", "karma-", 3 } },
	road = { { "March until the stars turn", "Distance is a kind of training.", "body", 5 }, { "Guard the caravan", "Wolves first. Then men.", "stones", 5 }, { "Share the fire with strangers", "Stories weigh nothing.", "karma+", 4 }, { "Rob the rich wagons", "Rich is a matter of opinion.", "karma-", 4 }, { "Circulate on the move", "One breath, eight steps.", "qi", 6 } },
	between = { { "Sit in the gray and listen", "No wind, no birds. Under the quiet, something like a heartbeat.", "qi", 6 }, { "Walk until the ground remembers", "Each step, the gray decides a little more what it is.", "insight", 5 }, { "Say your own name", "Here it slips away if you stop saying it.", "hp", 5 }, { "Trace the threads at the edge", "Fine lines run out of the gray to every life you have touched.", "mastery", 5 }, { "Let the old memories pass", "They drift in like fog. You watch them go and do not follow.", "karma+", 4 } },          -- part 41: the gray place between worlds
	cave = { { "Breathe the deep Qi", "Cold, thick, very old.", "qi", 7 }, { "Mine the spirit vein", "It pulses when you hit it.", "stones", 6 }, { "Go without light", "Your skin learns to see.", "insight", 5 }, { "Fight what crawls", "Something always crawls.", "mastery", 6 }, { "Endure the cold springs", "Count to a thousand. Again.", "hp", 5 } },
}
local PLACE = {}
for kind, words in pairs({ town = "town inn market shop outpost village city docks ferry waystation wayhouse camp lanqiao court_ mortal_world", temple = "temple peak shrine monast bell_ cairn", wild = "outskirts valley wild forest territor basin", ruin = "ruin abandoned cursed formation", war = "war battle siege border", throne = "throne", archive = "archive archivist library reliquary vault observatory kept_voices", road = "road caravan pilgrim dune desert waystone throne_road", cave = "cave shaft ravine abyss", between = "_between summoning seam_of veil_of unspent echo_sanctum stilled_hours world_spanning memory_deeps" }) do          -- part 41: between = the gray place
	for w in words:gmatch("%S+") do table.insert(PLACE, { w, kind }) end
end
table.sort(PLACE, function(a, b) if #a[1] ~= #b[1] then return #a[1] > #b[1] end return a[1] < b[1] end)          -- part 41: longest word first, so the match never depends on table order
function X.place(loc)
	loc = tostring(loc or ""):lower()
	for _, p in ipairs(PLACE) do if loc:find(p[1], 1, true) then return p[2] end end
	return "wild"
end
-- part 68: places with nothing to buy and nobody to ask. For "here and now" they are quiet: their own written spots, or only your thoughts
local QUIET = { "veil_of", "unspent", "echo_sanctum", "stilled_hours", "world_spanning", "memory_deeps", "kept_voices", "last_reliquary", "outer_seals", "archivists_threshold", "second_archive", "unfixed_expedition", "convergent_war", "third_archive", "convergence_of_archivists", "horizon_of", "cursed_village", "falling_city", "first_archive" }
function X.herePlace(loc) loc = tostring(loc or ""):lower(); for _, w in ipairs(QUIET) do if loc:find(w, 1, true) then return "quiet" end end return X.place(loc) end
local REWARD = { qi = "Qi", stones = "Spirit Stones", insight = "Insight", hp = "Vitality restored", body = "Body training", mastery = "Weapon mastery", herbs = "Herbs", sect = "Contribution", ["karma+"] = "+Karma", ["karma-"] = "-Karma, Qi" }

-- part 57: the old instant library (the same thirty deeds everywhere) is gone. See XianSense (places) and XianRed (the Red Lantern).
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end

-- ───────────────────────────── requirement check -> ok, reason
function X.check(G, req, step)
	if not req then return true end
	local C = core()
	local a = C.align(G.karma).rank
	if req.path then
		local k, ok = X.kind(G), false
		for p in req.path:gmatch("%a+") do if p == k or (p == G.path) then ok = true end end
		if not ok then return false, "Only the " .. req.path:gsub(" ", " or ") .. " path walks here" end
	end
	if req.align then          -- v26: an evil need means "this or darker", a good need "this or better"; only a range that crosses neutral keeps both ends
		local lo, hi = req.align[1], req.align[2]
		if hi < 0 then lo = -7 elseif lo > 0 then hi = 7 end
		if a < lo or a > hi then
			local you = "  (you: " .. C.alignName(a) .. ")"          -- v28: how close you are
			if hi < 0 then return false, "Alignment: " .. C.alignName(hi) .. " or darker" .. you end
			if lo > 0 then return false, "Alignment: " .. C.alignName(lo) .. " or better" .. you end
			return false, "Alignment: " .. C.alignName(lo) .. " to " .. C.alignName(hi) .. you
		end
	end
	local hard = G.flags and G.flags.hard          -- v27: HARD mode asks more of you
	if req.realm and (G.majorRealm or 0) < req.realm + (hard and 1 or 0) then return false, "Major realm " .. (req.realm + 1 + (hard and 1 or 0)) .. (hard and " (HARD)" or "") .. "  (you: " .. ((G.majorRealm or 0) + 1) .. ")" end
	if req.atk and (G.atk or 0) < req.atk * (hard and 1.6 or 1) then return false, "Attack " .. C.fmt(req.atk * (hard and 1.6 or 1)) .. "  (you: " .. C.fmt(G.atk or 0) .. ")" end
	if req.weapon and C.weaponRank(G) < req.weapon then return false, C.RARITIES[req.weapon] .. " weapon soul" end
	if req.blood and C.bloodRank(G) < req.blood then return false, C.RARITIES[req.blood] .. " bloodline" end
	if req.mastery and C.weaponData(G).mastery < req.mastery then return false, "Weapon mastery " .. req.mastery .. "  (you: " .. C.weaponData(G).mastery .. ")" end
	if req.house and C.abode(G).level < req.house then return false, C.HOUSES[req.house].name end
	if req.work and C.work(G).level < req.work then return false, "Work mastery " .. req.work .. "  (you: " .. C.work(G).level .. ")" end
	if req.harmony and (G.hybridLevel or 0) < req.harmony then return false, "Hybrid harmony " .. req.harmony .. "  (you: " .. (G.hybridLevel or 0) .. ")" end
	if req.reinc and (G.reincarnations or 0) < req.reinc then return false, "A soul that has lived " .. (req.reinc + 1) .. " lives" end
	if req.nirvana and (G.nirvanas or 0) < req.nirvana then return false, "One who has passed through Nirvana" .. (req.nirvana > 1 and (" " .. req.nirvana .. " times") or "") end
	if req.flag and not (G.flags and G.flags[req.flag]) then return false, req.flagText or "A deed you have not done" end
	if req.notFlag and G.flags and G.flags[req.notFlag] then return false, req.notText or "Closed by something you did" end
	if req.deed then for t, n in pairs(req.deed) do if (X.deeds(G)[t] or 0) < n then return false, ("Deeds of %s (%d/%d)"):format(t, X.deeds(G)[t] or 0, n) end end end
	if req.stones and (G.spiritStones or 0) < req.stones then return false, C.fmt(req.stones) .. " Spirit Stones" end
	if step and (req.loops or req.loop) then          -- v23: loop actions are optional; a count of them (req.loops) never locks a choice
		local done, total = X.loopsDone(G, step)
		if false and req.loops and done < math.min(req.loops, total) then return false, ("Finish %d loop action%s (%d done)"):format(math.min(req.loops, total), req.loops > 1 and "s" or "", done) end
		if req.loop then local p = X.prog(G, step.id); for _, lp in ipairs(X.loops(G, step)) do if lp.key == req.loop and (p.loops[lp.key] or 0) < lp.goal then return false, "Finish: " .. lp.title end end end
	end
	return true
end

-- ───────────────────────────── loops / instants of a step
local cacheL = {}
function X.loops(G, step)
	local key = step.id .. X.kind(G)
	if cacheL[key] then return cacheL[key] end
	local out, seen = {}, {}
	for i, lp in ipairs(step.loops or {}) do
		local k = lp.id or lp.title or ("l" .. i)
		table.insert(out, { key = k, title = lp.title, desc = lp.desc, reward = lp.reward, interval = math.min(3, (lp.interval or 4) * 0.5), onTick = lp.onTick, goal = math.max(2, math.ceil((lp.goal or (4 + hash(k) % 4)) * 0.5)), kind = lp.kind }  --[[ v2 (2026-12-15): loops take half as long ]]); seen[lp.title or k] = true
	end
	if not step.noLoops and step.id ~= "pregame" and step.id ~= "loading" and step.location ~= "void" and step.location ~= "real_world" then
		local want = step.loopCount or (step.isHub and 6) or (step.major and 5) or (3 + hash(step.id) % 3)       -- 3 to 5 in a normal part, 6 in a hub
		local lib = L[X.place(step.location)]
		local h = hash(step.id)
		for j = 0, #lib - 1 do
			if #out >= want then break end
			local d = lib[(h + j * 7) % #lib + 1]
			if not seen[d[1]] then seen[d[1]] = true; table.insert(out, { key = "g_" .. d[1], title = d[1], desc = d[2], kind = d[3], goal = math.max(2, math.ceil((d[4] + (step.long and 2 or 0)) * 0.5)), interval = 1.5 + (hash(d[1]) % 4) * 0.25, reward = REWARD[d[3]] }) end
		end
	end
	cacheL[key] = out
	return out
end
function X.loopsDone(G, step)
	local p, n, list = X.prog(G, step.id), 0, X.loops(G, step)
	for _, lp in ipairs(list) do if (p.loops[lp.key] or 0) >= lp.goal then n += 1 end end
	return n, #list
end
-- how many loop goals open the way forward (linear steps): authored, or 1-3 by length
function X.gateOf(G, step)
	do return 0 end          -- v23: loop actions are optional; they never hold up the way forward
	if step.gateLoops then return step.gateLoops end
	local n = #X.loops(G, step)
	if n == 0 or step.isHub or step.location == "void" or step.location == "real_world" then return 0 end
	return step.long and math.min(4, n) or (hash(step.id) % 3 == 0 and 2 or 1)
end
function X.instants(G, step)
	local out = {}
	local add
	do local done = X.prog(G, step.id).inst          -- part 57: an instant may open more of them (a question list), and may depend on what you know
		function add(i) local d = done[i.id or i.title]; local g = d or not i.gate or select(2, pcall(i.gate, G)) == true; if g then table.insert(out, i) end; if d and i.opens then for _, o in ipairs(i.opens) do add(o) end end end
		for _, i in ipairs(step.instants or {}) do add(i) end end
	local leaving = false          -- v28 part 22: the questions come at the END of the White Room, in the chapter whose roads lead out into the world
	if step.location == "void" then for _, c in ipairs(step.choices or {}) do if c.leadsTo == "enter_world" then leaving = true end end end
	if leaving then          -- v28: Xian's twenty questions, as an instant action, until you have answered them
		local okM, Mi = pcall(function() return require(RS.XianMind) end)
		if okM and Mi and not Mi.type(G) then
			local hard = G.flags and G.flags.hard
			table.insert(out, 1, { id = "xian_questions", title = hard and "Answer what asks you" or "Answer Xian's questions",
				text = hard and "Before the white lets you go, something in it wants to know what you are. Twenty questions. It does not say why." or "\"Before you go,\" Xian says, \"humour me.\" Twenty questions, about two minutes, before you leave the White Room. Your answers decide who you are.",
				need = 0, mindQuiz = true })
		end
	end
	for _, e in ipairs(X.echoesOf(G, step)) do table.insert(out, { id = e.id, title = e.title, text = e.text, fx = e.fx, tag = e.tag, need = 0, echo = e.line, flag = e.flag }) end
	local have = #out
	if step.way and not step.road and not tostring(step.id):match("^fd_") and step.id ~= "rd_go" then pcall(function() for _, i in ipairs(require(RS:WaitForChild("XianSpots", 10)).onTheWay(G, step)) do add(i) end end) end          -- part 61: on a journey there is time to think
	if step.noInstants or step.id == "pregame" or step.location == "void" or step.location == "real_world" then return out end
	do local sok, here = pcall(function() return require(RS:WaitForChild("XianSense", 10)).here(G, step, X.kind(G), (tostring(step.id):match("^pm_rest_") or tostring(step.id):match("^hz_") or tostring(step.id):match("^cxf_")) and "quiet" or X.herePlace(step.location)) end)          -- part 57: things that belong in this place, each once in a life
		if sok then for _, i in ipairs(here) do add(i) end else warn("XianSense.here: " .. tostring(here)) end end
	return out
end
-- echoes: up to two of your earlier deeds notice you in this chapter (each once per life)
function X.echoesOf(G, step)
	if step.arcTitle or step.fate or step.location == "void" or step.location == "real_world" or not X.arcs then return {} end
	G.echoSeen = G.echoSeen or {}
	local kind, out = X.place(step.location), {}
	for _, e in ipairs(X.arcs.echoes or {}) do if G.echoSeen[e.id] == step.id then table.insert(out, e) end end
	if #out == 0 then
		local pool = {}
		for _, e in ipairs(X.arcs.echoes or {}) do if G.flags and G.flags[e.flag] and not G.echoSeen[e.id] and (e.places == "any" or (" " .. e.places .. " "):find(" " .. kind .. " ", 1, true)) then table.insert(pool, e) end end
		local n = #pool > 4 and 2 or 1
		local h = hash(step.id)
		if #pool > 0 and (step.isHub or h % 2 == 0 or #pool > 6) then for i = 0, math.min(n, #pool) - 1 do local e = pool[(h + i * 3) % #pool + 1]; if G.echoSeen[e.id] == nil then G.echoSeen[e.id] = step.id; table.insert(out, e) end end end
	end
	return out
end
-- v28: a one-line button (Second Thoughts was a full card and took too much room)
function X.slim(par, text, col, fn)
	local b = Instance.new(fn and "TextButton" or "TextLabel"); b.Name = "Slim"; b.Size = UDim2.new(1, 0, 0, 24); b.BackgroundColor3 = col:Lerp(Color3.new(0, 0, 0), 0.82); b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.TextColor3 = col; b.TextXAlignment = Enum.TextXAlignment.Left; b.TextTruncate = Enum.TextTruncate.AtEnd; b.Text = "   " .. text
	if fn then b.AutoButtonColor = true; b.MouseButton1Click:Connect(fn) end
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
	b.Parent = par
	return b
end
-- which choices an instant closes: "kind" = the kindest, "cruel" = the cruellest, or an explicit list of titles
-- v28 (owner's option A): instants prepare, choices decide. An instant never closes a choice and never ends the chapter.
-- A kind instant prepares the kindest choice, a cruel one the cruellest: that choice opens even when you lack its needs.
function X.preparing(step, inst)
	local ch, pick = step.choices or {}, nil
	local want = inst.closes == "cruel" and 1 or inst.closes == "kind" and -1 or nil
	if not want then return nil end
	for _, c in ipairs(ch) do local k = (c.karma or 0) * want; if k > 0 and (not pick or k > (pick.karma or 0) * want) then pick = c end end
	return pick and pick.title or nil
end
function X.closing(step, inst)
	do return {} end
	local out, ch = {}, step.choices or {}
	if type(inst.closes) == "table" then for _, t in ipairs(inst.closes) do out[t] = true end return out end
	if not inst.closes or #ch < 3 then return out end          -- never closes a choice when fewer than three exist
	local pick
	for _, c in ipairs(ch) do
		local k = c.karma or 0
		if inst.closes == "kind" and k > 0 and (not pick or k > (pick.karma or 0)) then pick = c end
		if inst.closes == "cruel" and k < 0 and (not pick or k < (pick.karma or 0)) then pick = c end
	end
	if pick then out[pick.title] = true end
	return out
end

-- ───────────────────────────── effects
function X.apply(G, fx, S)
	local C, got = core(), {}
	local need = C.qiNeed(G.majorRealm or 0, G.minorRealm or 0)
	if fx.qi then local q = need * fx.qi * (fx.qi > 0 and X.QI or 1); G.qi = math.clamp((G.qi or 0) + q, 0, need); table.insert(got, "+" .. C.fmt(q) .. " Qi") end
	if fx.stones then local n = math.floor(fx.stones * (G.flags and G.flags.hard and (fx.stones > 0 and 0.6 or 1.5) or 1) * 60 * 2.2 ^ math.min(G.majorRealm or 0, 20) * C.incomeMult(G)); G.spiritStones = math.max(0, (G.spiritStones or 0) + n); table.insert(got, (n >= 0 and "+" or "") .. C.fmt(n) .. " Spirit Stones") end
	if fx.insight then G.insight = math.clamp((G.insight or 0) + fx.insight, 0, G.insightMax or 50); table.insert(got, "+" .. fx.insight .. " Insight") end
	if fx.hp then G.hp = G.hpMax; table.insert(got, "Vitality restored") end
	if fx.karma then G.karma = math.clamp((G.karma or 0) + fx.karma, -250, 250); table.insert(got, (fx.karma > 0 and "+" or "") .. fx.karma .. " Karma") end
	if fx.story then G.storyQi = math.clamp((G.storyQi or 0) + fx.story, -0.5, 3); table.insert(got, ("%+.1f%% Qi, permanent"):format(fx.story * 100)) end
	if fx.harmony and G.hybridPath and C.Life then if fx.harmony > 0 then for _ = 1, math.max(1, math.floor(fx.harmony)) do C.Life.feedLowest(G) end end; table.insert(got, fx.harmony > 0 and "Harmony deepens" or "Harmony strained") end
	if fx.body then G.body = G.body or {}; local st = ({ "strength", "agility", "endurance", "perception", "spiritRes", "qiAffinity" })[math.random(1, 6)]; G.body[st] = (G.body[st] or 1) + fx.body; table.insert(got, "+" .. fx.body .. " " .. st) end
	if fx.mastery and G.weapon then C.addMastery(G, fx.mastery); table.insert(got, "+" .. fx.mastery .. " weapon mastery") end
	if fx.herbs then G.alchemy = G.alchemy or { pillsCrafted = 0, ingredients = {} }; local h = ({ "Spirit Herb", "Fire Root", "Ice Petal", "Moon Lotus", "Thunder Moss", "Blood Ginseng", "Void Essence", "Star Sand", "Dragon Tear", "Phoenix Plume" })[math.min(10, 1 + math.floor(math.random() ^ 2.2 * 10))]; G.alchemy.ingredients = G.alchemy.ingredients or {}; G.alchemy.ingredients[h] = (G.alchemy.ingredients[h] or 0) + fx.herbs; table.insert(got, "+" .. fx.herbs .. " " .. h) end
	if fx.rolls then for _, r in ipairs(fx.rolls) do G[r] = (G[r] or 0) + 1; table.insert(got, "+1 " .. r:gsub("Rerolls", " reroll")) end end
	if fx.flag then G.flags[fx.flag] = true end
	if fx.breakPill then G.breakPill = (G.breakPill or 0) + fx.breakPill; table.insert(got, ("+%d%% next breakthrough"):format(fx.breakPill * 100)) end
	if S then pcall(S.recalcMult); pcall(S.recalcHp); pcall(S.updateArt); pcall(S.updateSidebar) end
	return table.concat(got, "   ")
end
X.QI = 0.4          -- part 54: Qi the story hands you, against what the chapters ask for
local TICK = { qi = { qi = 0.015 }, stones = { stones = 0.5 }, insight = { insight = 0.5 }, hp = { hp = 1, qi = 0.004 }, body = { qi = 0.005 }, mastery = { mastery = 2, qi = 0.004 }, herbs = { qi = 0.003 }, ["karma+"] = { karma = 0.5, insight = 0.2 }, ["karma-"] = { karma = -0.5, qi = 0.017 } }          -- part 54: halved, and X.QI on top
function X.tick(G, lp, S, firstTime)
	if lp.onTick then          -- part 54: an old loop may give at most 0.6% of a stage a turn, whatever it asks for
		local n, q0 = core().qiNeed(G.majorRealm or 0, G.minorRealm or 0), G.qi or 0
		pcall(lp.onTick, G, n, G.qiMultiplier or 1)
		if (G.qi or 0) > q0 then G.qi = math.min(n, q0 + n * 0.006) end
	end
	local fx = lp.kind and TICK[lp.kind]
	if fx then X.apply(G, fx) end
	if lp.kind == "body" and math.random() < 0.06 then X.apply(G, { body = 1 }) end
	if lp.kind == "herbs" and math.random() < 0.4 then X.apply(G, { herbs = 1 }) end
	pcall(function() require(RS.XianMenace).calm(G, lp) end)          -- v18: quiet work calms the menaces
	G.qi = math.min(G.qi or 0, core().qiNeed(G.majorRealm or 0, G.minorRealm or 0))
end

-- part 61: when every way on needed someone you killed, the story stopped for good. Now it goes on without them (XianMind.without tells it)
function X.deadEnd(G, step)
	local ST = X._S and X._S.STEPS; if not ST or type(step) ~= "table" then return false end
	local M = require(RS.XianMind); local n = 0
	for _, c in ipairs(step.choices or {}) do
		local t = c.leadsTo and ST[c.leadsTo]
		if (t or c.leadsTo == "__return") and not c.side and not c.genEntry and not c.will and not c.otherVoice and not c.gate then
			n += 1; if not t or not M.deadIn(G, (t.logText or "") .. " " .. (t.desc or "") .. " " .. (t.title or "")) then return false end
		end
	end
	return n > 0
end
-- may this choice be taken? (one rule, used by the screen and by the tests)
function X.allowed(G, c, step)
	do local S = X._S; local t = c.leadsTo and S and S.STEPS and S.STEPS[c.leadsTo]          -- v28 part 25: a road that needs someone you killed is closed
		if t then local ok, who = pcall(function() return require(RS.XianMind).deadIn(G, (t.logText or "") .. " " .. (t.desc or "") .. " " .. (t.title or "")) end)
			if ok and who and not X.deadEnd(G, step) then return false, who .. " is dead. You killed them, and this road died with them." end end end
	if c.will or c.wlFree then return true end          -- v28 part 46: Will does not ask whether you may
	do local pok, pw = pcall(function() return require(RS.XianPower) end); if pok and pw then local ok, why = pw.allowed(G, c); if not ok then return false, why end end end          -- v22: some roads need the strength to walk them
	do local tok, tw = pcall(function() return require(RS.XianSoul).locked(G, c, step) end); if tok and tw then return false, tw end end          -- v28 part 29: a wound can make a choice impossible
	local _, total = X.loopsDone(G, step)
	local ok, why = X.check(G, c.req, step)
	if not c.req and ok and math.abs(c.karma or 0) >= 20 then ok, why = X.check(G, { align = (c.karma > 0) and { -2, 7 } or { -7, 2 } }, step) end   -- extremes are out of character for the other extreme
	return ok, why
end
-- nobody may ever be stuck: with every loop goal met and nothing open, the mildest choice opens
function X.fallback(G, step)
	if step.isHub or step.isVariantNode then return nil end
	if step.nextStep then          -- part 61: "let it pass" is a way on, but a major choice never offers it
		local big = step.mustChoose; for _, c in ipairs(step.choices or {}) do if c.major and not c.side and not c.genEntry then big = true end end
		if not big then return nil end
	end
	local p = X.prog(G, step.id)
	local best
	for _, c in ipairs(step.choices or {}) do
		local g = not c.gate or select(2, pcall(c.gate, G)) == true
		if g and not c.genEntry and not p.closed[c.title] and X.allowed(G, c, step) then return nil end          -- a detour off the road is not a way on
		if c.leadsTo and (not best or math.abs(c.karma or 0) < math.abs(best.karma or 0)) then best = c end
	end
	return best
end

-- ───────────────────────────── arcs: the road bends according to who walks it
-- v26: every time the story leaves the drawn road (into a side arc and back), the map gets a line for it
function X.markJump(G, from, to)
	if not from or not to or from == to then return end
	G.storyFlow = G.storyFlow or { visited = {}, revealed = {} }; G.storyFlow.jumps = G.storyFlow.jumps or {}
	local J = G.storyFlow.jumps
	for _, j in ipairs(J) do if j[1] == from and j[2] == to then return end end
	table.insert(J, { from, to }); while #J > 120 do table.remove(J, 1) end
end
X.CUT = 4          -- part 54: chapters of your own road between one interruption and the next, whoever is interrupting
-- part 54: a choice you have made is made. It is not offered again in this life, and a fight you have won stays won
local function skey(t) return tostring(hash(tostring(t)) % 1000003) end
function X.spend(G, id, title)
	local sf = G.storyFlow; if type(sf) ~= "table" then return end
	sf.spent = type(sf.spent) == "table" and sf.spent or {}
	local s = sf.spent[id] or "|"; local k = skey(title)
	if not s:find("|" .. k .. "|", 1, true) then sf.spent[id] = s .. k .. "|" end
end
function X.isSpent(G, step, c)
	if step.id == "gen_scene" or step.life or step.badEnding or step.crossroads or c.will or c.genEntry or c.otherVoice or c.power or c.fromInst or c.goOn or (c.leadsTo == "__return" and c.side) or (c.cost and c.leadsTo == step.id) then return false end
	local sf = G.storyFlow; if type(sf) ~= "table" then return false end
	local s = type(sf.spent) == "table" and sf.spent[step.id]
	if type(s) == "string" and s:find("|" .. skey(c.title) .. "|", 1, true) then return true end
	local was = type(sf.choices) == "table" and sf.choices[step.id]
	return type(was) == "table" and was.title == c.title
end
-- part 61: things happen on the road only when there is a road. Two chapters in the same place, a choice and what comes of it, are never cut apart
function X.here(a, b)
	if not a or not b or a == b or not a.location or not b.location then return false end
	if a.location == b.location then return true end
	local ok, same = pcall(function() local Sc = require(RS.XianScene); return Sc.placeName(a.location) == Sc.placeName(b.location) end); return ok and same
end
function X.deadArc(G, arc)          -- part 61: a story about someone you killed doesn't begin
	if type(G.flags.voiceKilled) ~= "table" or not next(G.flags.voiceKilled) then return false end
	local s = X.STEPS and X.STEPS[arc.start]; local M = require(RS.XianMind)
	return M.deadIn(G, tostring(arc.title) .. " " .. tostring(s and s.logText or "")) ~= nil
end
function X.nextArc(G, targetId)
	local A = X.arcs; if not A then return nil end
	if (G.path == nil or G.path == "none") and not (G.storyFlow and G.storyFlow.visited and G.storyFlow.visited.crossroads) then return nil end          -- never inside the prologue. part 55: a life with no path is a life too; it never got a single saga
	local tg = X.STEPS and X.STEPS[targetId]; if tg and (tg.location == "void" or tg.location == "real_world") then return nil end
	local cur = X.STEPS and X.STEPS[G.flags.storyStep]          -- part 40: never cut into the middle of a conversation
	if tg and cur and tg.npc and tg.npc == cur.npc and (tg.act == nil or tg.act == cur.act) then return nil end
	if tostring(targetId):find("^a3[23]_") or targetId == "pm_after_go" or targetId == "gate_sit" or targetId == "gate_saga" then return nil end          -- part 49: nothing cuts into the last two acts
	G.arcSeen = G.arcSeen or {}
	if X.midAct(targetId) or X.here(cur, tg) then return nil end
	G.arcClock = (G.arcClock or 0) + 1
	if G.arcClock < 5 or (G.flags.cutN or 9) < X.CUT then return nil end                       -- part 54: at least five decisions of your own story between arcs (was two), and four after anything else cut in
	local k, best = X.kind(G), nil
	for _, arc in ipairs(A.list) do
		if not G.arcSeen[arc.id] and (arc.who == k or arc.who == "any") and not X.deadArc(G, arc) and X.check(G, arc.req) and (not arc.test or select(2, pcall(arc.test, G)) == true) then          -- v27: arcs may test anything
			local score = (arc.prio or 0) + (arc.who == k and 2 or 0) + hash(arc.id .. (G.reincarnations or 0)) % 10 / 10
			if not best or score > best.s then best = { arc = arc, s = score } end
		end
	end
	if best then G.arcClock = 0; G.arcSeen[best.arc.id] = true; G.flags.arcReturn = targetId; X.markJump(G, G.flags.storyStep, best.arc.start); return best.arc.start end
end

-- ───────────────────────────── drawing
-- S = helpers from XianGame: G,C,instCol,loopCol,choiceCol,STEPS,VARIANTS,mkInfo,mkAction,mkChoice,mkLocked,clearCol,updateBadge,
--     addLog,addLogEntry,saveG,recalcMult,recalcHp,updateArt,updateSidebar,doBreakthrough,getXianRevealText,corner,stroke,lbl,tw,MAJOR_REALMS
-- part 51: the five beats of a saga's act, and what it cost, are read in one go
-- part 61: under the hill, from the first level to the last ring, nothing cuts in
local TIGHT = {}; for w in ("crossroads_meeting crossroads_meeting_good crossroads_meeting_evil throne_road_decision throne_road_alliance throne_road_solo throne_road_neutral throne_gate throne_gate_vision throne_interior warden_speaks warden_questions throne_revelation throne_repair_path throne_council_path throne_deliberation northern_level_one northern_camp_notes northern_camp_investigation northern_threat_response northern_level_two northern_amplification northern_level_three_entrance northern_shuren_dialogue northern_shuren_counter northern_shuren_alternative northern_standoff northern_confrontation northern_resolution mechanism_chamber mechanism_last_moment mechanism_deactivation ninth_thread_activation unified_field_moment after_the_ninth shuren_after"):gmatch("%S+") do TIGHT[w] = true end
function X.midAct(id) return TIGHT[id] == true or tostring(id):match("^cx[wtfx]_") ~= nil or tostring(id):match("^dp_%w+_%d+[abcx]%d?$") ~= nil end
local running
local function txt(par, s, size, col, font)
	local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.new(1, 0, 0, 0); t.AutomaticSize = Enum.AutomaticSize.Y; t.TextWrapped = true
	t.TextXAlignment = Enum.TextXAlignment.Left; t.Font = font or Enum.Font.Gotham; t.TextSize = size; t.TextColor3 = col; t.Text = s; t.Parent = par
	return t
end
local function box(S, par, ac, thick, shade)
	local f = Instance.new("Frame"); f.Size = UDim2.new(1, 0, 0, 0); f.AutomaticSize = Enum.AutomaticSize.Y; f.BackgroundColor3 = ac:Lerp(Color3.new(0, 0, 0), shade or 0.82); f.BorderSizePixel = 0
	S.corner(f, 8); S.stroke(f, ac:Lerp(Color3.new(0, 0, 0), 0.3), thick or 1.2); f.Parent = par
	local p = Instance.new("UIPadding"); p.PaddingTop = UDim.new(0, 10); p.PaddingBottom = UDim.new(0, 10); p.PaddingLeft = UDim.new(0, 11); p.PaddingRight = UDim.new(0, 11); p.Parent = f
	local l = Instance.new("UIListLayout"); l.Padding = UDim.new(0, 4); l.SortOrder = Enum.SortOrder.LayoutOrder; l.Parent = f
	return f
end
local GREEN, RED, AMBER, GREY = Color3.fromRGB(110, 230, 150), Color3.fromRGB(235, 95, 90), Color3.fromRGB(255, 190, 90), Color3.fromRGB(120, 112, 140)

-- part 52: a side trip inside a side story used to overwrite the way back out of the first one, and the main story was lost
local function isMain(st) return type(st) == "table" and not st.arcTitle and not st.arrival and not st.returning and not st.detour and not st.braid and not st.life and not st.badEnding and not st.skipDetour and not st.crossroads and st.id ~= "gen_scene" and not tostring(st.id):find("^hb_") end          -- part 53: a detour is not the main road
function X.setRet(G, step, id)
	local f = G.flags
	if isMain(step) then f.retStack = nil
	elseif f.arcReturn and f.arcReturn ~= id then
		local s = type(f.retStack) == "string" and string.split(f.retStack, "|") or {}
		table.insert(s, f.arcReturn); while #s > 8 do table.remove(s, 1) end
		f.retStack = table.concat(s, "|")
	end
	f.arcReturn = id
end
function X.popRet(G)
	local f = G.flags; local id = f.arcReturn; f.arcReturn = nil
	if type(f.retStack) == "string" then
		local s = string.split(f.retStack, "|"); f.arcReturn = table.remove(s)
		f.retStack = #s > 0 and table.concat(s, "|") or nil
		if not id then id = f.arcReturn; f.arcReturn = nil end
	end
	return id
end
-- where your own road was going: on from the last main chapter you stood in
function X.mainNext(G, STEPS)
	local v = G.storyFlow and G.storyFlow.visited or {}; local at = STEPS and STEPS[G.flags.mainAt or ""]; if not at then return nil end
	local function ok(id) return id and id ~= "__return" and not v[id] and isMain(STEPS[id]) end
	local took = G.storyFlow.choices and G.storyFlow.choices[at.id]; if took and ok(took.leadsTo) then return took.leadsTo end
	if ok(at.nextStep) then return at.nextStep end
	for _, c in ipairs(at.choices or {}) do if not c.cross and ok(c.leadsTo) and not STEPS[c.leadsTo].detour then return c.leadsTo end end
	return X.onward(G, STEPS, at.id)
end
-- part 54: from a chapter you have already lived through, the first one ahead of it you haven't: down the road you took, and then the nearest way on from there
function X.onward(G, STEPS, from)
	local v, ch = G.storyFlow and G.storyFlow.visited or {}, G.storyFlow and G.storyFlow.choices or {}
	if v.a33_exit or v.epilogue and not v.new_threat_emerges then return nil end
	local here = STEPS[G.flags.storyStep or ""]; local act = tonumber(here and here.act or nil)
	local function can(id)
		local s = type(id) == "string" and id ~= "__return" and STEPS[id]
		if not s or not isMain(s) or s.ending or s.badEnding or tostring(s.id):find("^pm_") then return nil end
		if act and tonumber(s.act) and tonumber(s.act) < act or s.flagReq and not G.flags[s.flagReq] or (tonumber(s.realmReq) or 0) > (G.majorRealm or 0) then return nil end
		return s
	end
	local seen, at = {}, from
	while at and STEPS[at] and not seen[at] do          -- the road you took
		seen[at] = true
		local nx = ch[at] and ch[at].leadsTo; if not can(nx) then nx = STEPS[at].nextStep end
		if not can(nx) then break end
		if not v[nx] then return nx end
		if seen[nx] then break end
		at = nx
	end
	local q, i, saw = { at }, 1, { [at or ""] = true }
	while q[i] and i <= 60 do          -- and from where it stops, the nearest new chapter
		local s = STEPS[q[i]]; i += 1
		local to = { s.nextStep }
		for _, c in ipairs(s.choices or {}) do if not c.cross and not c.ret and not c.side and not c.genEntry and not c.web and not c.setPath and (not c.gate or select(2, pcall(c.gate, G)) == true) then table.insert(to, c.leadsTo or "") end end
		for _, id in pairs(to) do if not saw[id] and can(id) then saw[id] = true; if not v[id] then return id end; table.insert(q, id) end end
	end
	return nil
end
-- a main chapter you were in a moment ago can be gone back to while it still has something to say. An older one is behind you: the road goes on instead
function X.forward(G, STEPS, step, to)
	local t = STEPS[to]; local v = G.storyFlow and G.storyFlow.visited
	if not v or not v[to] or not isMain(t) or t.isHub or t.route or t.ending or not isMain(step) then return to end
	local l, n = type(G.flags.lastIds) == "string" and string.split(G.flags.lastIds, "|") or {}, 0
	local near = false
	for i = #l, 1, -1 do if isMain(STEPS[l[i]]) then n += 1; if l[i] == to then near = true end; if n >= 3 then break end end end
	if near then for _, c in ipairs(t.choices or {}) do if not c.side and not c.ret and not c.genEntry and not c.filler and not X.isSpent(G, t, c) and (not c.gate or select(2, pcall(c.gate, G)) == true) then return to end end end
	return X.onward(G, STEPS, to) or to
end
local function go(S, id, why)
	local G = S.G
	if running then running.stop = true; running = nil end
	do local sk = tostring(id):match("^dp_(%w+)$"); if sk and why ~= "test" and (G.flags["dp_" .. sk .. "_left"] or G.flags["dp_" .. sk .. "_done"]) then id = "__return" end end          -- part 51: a saga you finished or walked away from is not offered again
	if why ~= "test" and id ~= "__return" then for _, m in ipairs({ "XianExpand", "XianDeep", "XianBraid" }) do local ok, to = pcall(function() return require(RS[m]).step(G, tostring(id), S.STEPS) end); if not ok then warn(m .. ".step: " .. tostring(to)) elseif to and (to == "__return" or S.STEPS[to]) then id = to end end end          -- part 61: nothing is told twice in one life
	local fromId, asked, how = G.flags.storyStep, id, (id == "__return") and "return" or nil          -- v28 part 26: remembered for the journey passage
	if id == "__return" then
		local from = G.flags.storyStep
		local wb; pcall(function() wb = require(RS.XianWeb).pop(G) end)          -- v28: a crossing brings you back to the arc you left
		if wb and S.STEPS[wb] then id = wb else id = X.popRet(G) or X.mainNext(G, S.STEPS) or "ongoing_cultivation" end
		X.markJump(G, from, id)          -- v26: the way back from a side arc is drawn on the map
	end
	for _ = 1, 3 do local r = S.STEPS[id]; if not (r and r.route) then break end; local ok, to = pcall(r.route, G); if ok and to and to ~= id and S.STEPS[to] then id = to; if tostring(asked):match("^rd_go") or tostring(asked):match("^fd_to_") then asked = id end else break end end          -- v12: a person's story picks the chapter that fits where you are with them
	do local gok, gid = pcall(function() return require(RS.XianGates).due(G, id, S.STEPS) end); if gok and gid and S.STEPS[gid] then id = gid; if asked ~= "__return" then asked = gid end end end          -- part 56: later acts ask for a realm
	if not S.STEPS[id] then S.addLog("The road there is not written yet."); return end
	do local cok, cid = pcall(function() return require(RS.XianCross).due(G, id) end); if cok and cid and S.STEPS[cid] then G.flags.arcReturn = id; id = cid end end          -- v19: a crossroads takes over the chapter it guards, once
	local calm = asked == "__return" and tostring(fromId):match("^wl_") ~= nil or asked ~= "__return" and X.midAct(id)
	do local a, b = S.STEPS[fromId], S.STEPS[id]; if (a and (a.opening or a.way)) or (b and b.opening) then calm = true end end          -- part 57: nothing cuts into the fall, the landing, or the end of a journey
	if asked ~= "__return" and not G.flags.arcReturn then local tok, tid = pcall(function() local Th = require(RS.XianThreads); return Th.seam(fromId, id) and Th.due(G, id, S.STEPS, fromId, false) end); if not tok then warn("XianThreads.seam: " .. tostring(tid)) elseif tid and S.STEPS[tid] then id = tid; calm = true; G.flags.cutN = -1 end end          -- part 75: where the story leaves room for a night, the night comes first and nothing else cuts in
	local beforeCut = id
	if asked == "__return" then G.flags.cutN = 0 elseif not G.flags.arcReturn then G.flags.cutN = (G.flags.cutN or X.CUT) + 1 end
	local quiet = not calm and ((G.flags.cutN or 9) < X.CUT or X.here(S.STEPS[fromId], S.STEPS[id]))          -- part 54: one clock for everything that cuts in. While it runs, time still passes for your wounds, enemies and loves
	if quiet then pcall(function() local So = require(RS.XianSoul); G.flags.lifeN = (G.flags.lifeN or 0) + 1; So.process(G) end) end          -- part 51: nothing cuts in between two beats of a saga's act; v28 part 46: out of a Will chapter you come back to your own road, and nothing else jumps in
	if not calm and not quiet then local mok, mid = pcall(function() return require(RS.XianMenace).due(G, id, S.STEPS[id]) end); if mok and mid and S.STEPS[mid] then G.flags.arcReturn = id; S.STEPS[mid].route(G); id = mid end end          -- v18: a menace at 10 takes over the next chapter
	if not calm and not quiet then local wok, wid = pcall(function() return require(RS.XianOrigins2).due(G, id, S.STEPS) end); if wok and wid and S.STEPS[wid] then G.flags.arcReturn = id; id = wid end end          -- v21: let enough things pass and Xian comes to ask why
	if not calm or (id == "crossroads" and S.STEPS[fromId] and S.STEPS[fromId].way) then local aok, aid = pcall(function() return require(RS.XianArrivals).due(G, id, S.STEPS, quiet) end); if aok and aid and S.STEPS[aid] then G.flags.arcReturn = id; id = aid end end          -- v28 part 27: you ARRIVE at great places, and old faces come back
	if not calm and not quiet then local lok, lid = pcall(function() return require(RS.XianSoul).due(G, id, S.STEPS) end); if lok and lid and S.STEPS[lid] then G.flags.arcReturn = id; id = lid; local r = S.STEPS[lid].route; if r then pcall(r, G) end end end
	if not calm and not quiet then local vok, vid = pcall(function() return require(RS.XianWill).due(G, id, S.STEPS) end); if vok and vid and S.STEPS[vid] then G.flags.arcReturn = id; id = vid; pcall(S.STEPS[vid].route, G) end end          -- v28 part 29: wandering, nemeses, love, wounds, the heavens
	local talking = asked ~= "__return" and S.STEPS[id].novel and X.here(S.STEPS[fromId], S.STEPS[id])          -- part 74: somebody is in the middle of a sentence
	if id == beforeCut and not calm and not talking and (asked == "__return" or (G.flags.cutN or 9) >= X.CUT) then local ook, oid = pcall(function() return require(RS.XianOaths).due(G, id, S.STEPS) end); if not ook then warn("XianOaths.due: " .. tostring(oid)) elseif oid and S.STEPS[oid] then G.flags.arcReturn = id; id = oid; pcall(S.STEPS[oid].route, G) end end          -- part 63: easy power, and your word. It happens where you are, so you don't have to be travelling
	if id == beforeCut and asked == "__return" and not calm then local tok, tid = pcall(function() return require(RS.XianThreads).due(G, id, S.STEPS, fromId, true) end); if not tok then warn("XianThreads.due: " .. tostring(tid)) elseif tid and S.STEPS[tid] then id = tid end end          -- part 75: a night on the road, with the people you walk with
	if id == beforeCut and (asked == "__return" and not calm or asked ~= "__return" and (not calm and not quiet or tostring(fromId):match("_exit$") and tostring(id):match("_entry$"))) then local pok, pid = pcall(function() return require(RS.XianPast).due(G, id, S.STEPS, fromId, asked == "__return") end); if not pok then warn("XianPast.due: " .. tostring(pid)) elseif pid and S.STEPS[pid] then id = pid end end          -- part 76: the world remembers your last life
	if id == beforeCut and not calm and (not quiet or asked == "__return") then local dok, did = pcall(function() return require(RS.XianDays).due(G, id, S.STEPS, fromId, asked == "__return") end); if not dok then warn("XianDays.due: " .. tostring(did)) elseif did and S.STEPS[did] then id = did end end          -- part 61: something on the road
	if id ~= beforeCut then G.flags.cutN = 0 end
	do local rok, rt = pcall(function() return isMain(S.STEPS[id]) and require(RS.XianScene).recap(G, S.STEPS[id], S.STEPS, fromId) end); G.flags.actRecap = rok and type(rt) == "string" and { to = id, text = rt } or nil end          -- part 54
	do local sok, btxt = pcall(function()          -- v28 part 26: every journey is explained
			local wasAsked = asked ~= "__return" and asked ~= id and not (S.STEPS[asked] and S.STEPS[asked].route)
			local fs, ts = S.STEPS[fromId], S.STEPS[id]; local near = not how and not wasAsked and fs and ts and fs.act and fs.act == ts.act and X.APART[fs.location or ""] and X.APART[ts.location or ""]          -- part 49: next door, not a journey
			if not how and not wasAsked and fs and ts and ts.novel and not fs.night then          -- part 72: what you chose has a written result that takes you there, and the next chapter opens where you are. Nobody needs the milestones as well
				local took = G.storyFlow and G.storyFlow.choices and G.storyFlow.choices[fromId]
				if took and type(took.recap) == "string" and #took.recap > 30 then for _, c in ipairs(fs.choices or {}) do if c.told and c.recap == took.recap then return nil end end end
			end
			return require(RS.XianScene).bridge(G, fs, ts, how or (wasAsked and "taken" or nil), near)
		end)
		G.flags.bridge = (sok and type(btxt) == "string") and { to = id, text = btxt } or nil
	end
	do local tok, te = pcall(function() return require(RS.XianThreads).step(G, fromId, id, S.STEPS) end); if not tok then G.flags.thread = nil; warn("XianThreads.step: " .. tostring(te)) end end          -- part 75: what you carry, and what you've been doing
	if not G.flags.thread and G.flags.bridge then pcall(function() local l = require(RS.XianPast).line(G); if l then G.flags.thread = { to = id, text = l } end end) end          -- part 76: a world that's afraid of you
	if fromId == id and S.STEPS[id].gateAct then G.flags.bridge = nil end          -- part 56: you sat down, you did not travel
	if id == "gen_scene" and fromId ~= id and not how then pcall(function()          -- part 54: a wandering scene you walked away from is gone; the road does not deal you the same one again
		local Gen = require(RS.XianGen); local w = Gen.world(G)
		if w.cur and w.cur.met then w.last = nil; Gen.advance(G) end
		if w.cur then w.cur.met = true end
	end) end
	G.flags.storyStep = id
	-- v26: the karma reset at the start of a life's opening chapter is gone. It often fired right after a breakthrough and wiped karma players had earned.
	do local en = S.STEPS[id]; if en and en.ending then G.world = type(G.world) == "table" and G.world or {}; G.world.endings = G.world.endings or {}; if not G.world.endings[id] then G.world.endings[id] = os.time(); S.addLog("ENDING: " .. en.ending .. ". Every ending is a true one.") end end end          -- v20: endings are remembered
	local st = S.STEPS[id]
	G.storyFlow = G.storyFlow or { visited = {}, revealed = {} }; G.storyFlow.visited = G.storyFlow.visited or {}; local been = G.storyFlow.visited[id]; G.storyFlow.visited[id] = true
	do          -- part 53: a chapter you read a moment ago is not read out in full again when you come back to it
		local l = type(G.flags.lastIds) == "string" and string.split(G.flags.lastIds, "|") or {}
		G.flags.again = (id ~= "gen_scene" and not st.ending and (not st.npc or st.act) and (table.find(l, id) or st.again and been)) and id or nil
		if st.again and not been and type(G.flags.againAt) == "table" then G.flags.againAt[id] = nil end
		if G.flags.again then G.flags.againN = (tonumber(G.flags.againN) or 0) + 1; X.cameBack(G, G.flags.again) end          -- part 61: the welcomes come round in turn
		if st.gateAct then G.flags.gateN = (tonumber(G.flags.gateN) or 0) + 1 end
		table.insert(l, id); while #l > 15 do table.remove(l, 1) end
		G.flags.lastIds = table.concat(l, "|")
	end
	if isMain(st) then G.flags.mainAt = id; G.flags.retStack = nil end          -- part 52
	if st.location then G.flags.storyLocation = st.location end
	if not st.arrival then pcall(function() local k = require(RS.XianArrivals).placeOf(st.location); if k then G.flags.arrived = G.flags.arrived or {}; G.flags.arrived[k] = true end end) end          -- part 72: you've stood in it now, so nobody opens it in front of you like a hand next week
	S.addLogEntry(st.logTitle or st.title or "", X.text(G, st))
	if st.fx then local r = X.apply(G, st.fx, S); if r ~= "" then S.addLogEntry("Consequence", r, GREEN) end end
	if st.deed then X.deed(G, st.deed) end
	pcall(S.saveG); X.render(S)
end
-- texts may carry per-path / per-alignment endings: step.tail = { beast = "...", good = "...", evil = "..." }
local AGAIN = { "You are back. Nothing here has moved without you.", "You know this place by now, and it knows you.", "Back again. The question has waited for you.", "Everything is where you left it, and so is the choice.", "You have been here before. Not long ago.", "It looks smaller, the second time.",
	"You pick up the thread exactly where you put it down.", "Nobody asks where you went.", "The same place, a little later in the day.", "You come back to it with fresh eyes. It hasn't got any simpler.",
	"The light has moved round. Nothing else has.", "Somebody has kept your place for you.", "You half hoped that it would have sorted itself out.", "So. Where were you?", "It's all still going on. You're only a little late.", "You find that you'd been thinking about it the whole time.", "It was easier to leave than it is to come back.",
	"They look up when you come in, and go on.", "You stand where you stood before. There's nearly a mark.", "And here it is again, with its arms folded.", "You have had time to think. It hasn't helped as much as you'd like.", "Not much has changed. You have, a bit." }
local HOME = { "The flat hasn't changed. The cactus has its back to you.", "Same chair, same crumbs. The fridge hums to itself.", "You're back at the desk. It's still not half past anything." }          -- part 76: at home, before any of it
local WHITE = { "The white has not changed. It doesn't know how.", "Xian has not moved. Xian may not know that people do.", "You are still in the White Room, and it is still very white." }
-- part 66: a place with its own words for coming back (st.again, from B._again in an XianBeats) says each of them once, in turn
function X.cameBack(G, id)
	local a = X.STEPS and X.STEPS[id]; if not (a and a.again) then return end
	local at = type(G.flags.againAt) == "table" and G.flags.againAt or {}; at[id] = (tonumber(at[id]) or 0) + 1; G.flags.againAt = at
end
function X.backText(G, st, t)
	local n = tonumber(G.flags.againN) or 0; local k = st.again and type(G.flags.againAt) == "table" and tonumber(G.flags.againAt[st.id])
	if k then return st.again[k] or AGAIN[n % #AGAIN + 1] end
	return X.short(t, st.id, n)
end
function X.short(t, id, n)
	if #t < 420 then return t end
	local ps = {}; for p in (t .. NL):gmatch("([^\n]+)\n") do if p:find("%S") then table.insert(ps, p) end end
	local out, len = {}, 0
	local lp = ps[#ps]          -- a long last paragraph keeps only its last sentences
	if lp and (#lp > 420 or #ps == 1) then
		local ss, keep = {}, ""; for s in lp:gmatch("[^%.!%?]+[%.!%?]+[\"']?%s*") do table.insert(ss, s) end
		for i = #ss, 2, -1 do if #keep > 100 or #keep + #ss[i] > 320 then break end; keep = ss[i] .. keep end
		if select(2, keep:gsub('"', "")) % 2 == 1 then keep = "" end
		ps[#ps] = keep:gsub("^%s+", ""):gsub("%s+$", ""); if #ps == 1 then table.insert(ps, 1, "") end; if ps[#ps] == "" then table.remove(ps) end
	end
	for i = #ps, 2, -1 do if len >= 140 or (len > 0 and len + #ps[i] > 420) then break end; table.insert(out, 1, ps[i]); len += #ps[i] end
	local st = X.STEPS and X.STEPS[id]; local list = st and (st.location == "void" and WHITE or st.location == "real_world" and HOME) or AGAIN
	return list[n % #list + 1] .. (#out > 0 and NL .. NL .. table.concat(out, NL .. NL) or "")
end
-- part 61: what comes of a choice is told once in a life. A saying that comes round again is left out, and so is a bare stage note ("Incremental.")
local TOLD = { You = 1, It = 1, They = 1, He = 1, She = 1, Nobody = 1, Somebody = 1, Someone = 1, Everyone = 1, Nothing = 1 }
local ORDER = {}; for w in ("Go Find Take Make Keep Let Ask Show Speak Get Learn Look Start Do Give See Use Hold Wait Leave Stay Follow Turn Try Send Bring Put Tell Walk Run Fight Trust Understand Prepare Know Move Approach"):gmatch("%a+") do ORDER[w] = true end
function X.once(G, t)
	if type(t) ~= "string" or type(G.flags) ~= "table" then return t end
	G.flags.saidL = type(G.flags.saidL) == "table" and G.flags.saidL or {}
	local out = {}
	for _, p in ipairs(string.split(t, NL .. NL)) do
		local k = "h" .. hash(p); local bare = #p < 32 and not p:find("^[\"']") and not TOLD[p:match("^(%a+)") or ""]
		if #p < 48 and not p:find("[Yy]ou") and ORDER[p:match("^(%a+)") or ""] then bare = true end          -- "Go and see where the city stops." is what the card said, not what happened
		if not bare and not G.flags.saidL[k] then table.insert(out, p); G.flags.saidL[k] = 1 end
	end
	return table.concat(out, NL .. NL)
end
-- part 61: a life that begins on four legs: the first time it walks into the people's story, it is told how
function X.shape(G, st)
	do local v = G.storyFlow and G.storyFlow.visited or {}; local id = tostring(st.id)          -- the three you cut down at the waystone get to the Throne as well, and they have not forgotten
		if v.cxw_blood1 and (id == "throne_gate" or id == "crossroads_meeting" or id == "throne_interior") and (not G.flags.bloodMet or G.flags.bloodMet == id) then
			G.flags.bloodMet = id
			return "They've got here before you, after all. You don't know how.\n\nThe Sect Heir has a new sword, and she doesn't look at you. There's a line of neat black stitches across the Monk's chest. The Hunter's leg has been splinted with an arrow. She's got her bow across her knees, with the string on it, and she's looking at nothing else but you.\n\n\"Not here,\" says the Monk, to her, and not to you. \"It's listening.\"\n\nSo nobody says it. You stand in a line in front of the same thing, the four of you, with a good deal of space at your end."
		end end
	if G.path ~= "beast" or not st.location or st.location == "void" or st.location == "real_world" or st.location == "within" then return nil end
	local id = tostring(st.id)
	if G.flags.btShape and G.flags.btShape ~= id then return nil end
	if id == "bt_bridge" then G.flags.btShape = "bt_bridge"; return nil end
	if id == "beast_spring" or id:match("^bt_") or id:match("^o[gp]_") or id:match("^fd_") or id:match("^way_") or id:match("^hz_") or id:match("^menace") or id:match("^gate_") then return nil end
	G.flags.btShape = id
	return "The moon was full on the way. You lay down in the bracken as a wolf, and in the morning you had elbows.\n\nYou'd forgotten about elbows. It's a person's body, near enough: ash-grey hair, a mark like a crescent on the brow, and ears that you'll want to keep a hood over. You took a shirt and trousers off somebody's washing line, and left them a hare.\n\nThe wolf hasn't gone anywhere. You can feel it lying down just under the skin, with its chin on its paws. It'll get up when you ask."
end
function X.text(G, st)
	local t = st.logText or st.desc or ""
	do local ok, r = pcall(function() local Th = require(RS.XianThreads); return st.night and Th.text(G, st) or Th.PUT[st.id] and Th.put(G, st.id, t) end); if ok and type(r) == "string" then t = r end end          -- part 75
	do local ok, r = pcall(function() return require(RS.XianPast).text(G, st, t) end); if ok and type(r) == "string" then t = r elseif not ok then warn("XianPast.text: " .. tostring(r)) end end          -- part 76
	if G.flags and G.flags.again == st.id and type(t) == "string" then t = X.backText(G, st, t)          -- part 53
	elseif st.fall and G.flags then local ok, r = pcall(function() return require(RS.XianProse).fall(G, st) end); if ok and type(r) == "string" then t = r end end
	if st.gateAct and G.flags then local ok, r = pcall(function() return require(RS.XianGates).text(G, st, t) end); if ok and type(r) == "string" then t = r end end          -- part 61
	if st.before then local ok, r = pcall(st.before, G); if ok and type(r) == "string" then t = r .. NL .. NL .. t end end          -- part 57: how you came to be here
	if st.memory then local ok, r = pcall(st.memory, G); if ok and type(r) == "string" then t = t .. NL .. NL .. r end end
	if st.skipDetour then local ok, r = pcall(function() return require(RS.XianScene).skipText(G, t) end); if ok and type(r) == "string" then t = r end end          -- v28 part 26
	do local ok, r = pcall(function() return require(RS.XianSoul).text(G, st, t) end); if ok and type(r) == "string" then t = r end end          -- v28 part 29
	do local ok, r = pcall(function() return require(RS.XianMind).without(G, st, t) end); if ok and type(r) == "string" then t = r end end          -- part 61: nobody you killed speaks
	do local ok, r = pcall(X.shape, G, st); if ok and type(r) == "string" then t = r .. NL .. NL .. t end end          -- part 61: how a wolf comes to have hands
	do local r = G.flags and G.flags.thread; if type(r) == "table" and r.to == st.id and type(r.text) == "string" and G.flags.again ~= st.id then t = r.text .. NL .. NL .. t end end          -- part 75
	do local b = G.flags and G.flags.bridge; if type(b) == "table" and b.to == st.id and type(b.text) == "string" then t = b.text .. NL .. NL .. t end end          -- v28 part 26: why you are here
	do local r = G.flags and G.flags.actRecap; if type(r) == "table" and r.to == st.id and type(r.text) == "string" then t = r.text .. NL .. NL .. t end end          -- part 54: a new act remembers the last one
	if t:find("{name}", 1, true) then local lp = game:GetService("Players").LocalPlayer; t = t:gsub("{name}", lp and lp.Name or "You") end
	if st.tail then
		local a = core().align(G.karma).rank
		local add = st.tail[X.kind(G)] or (a >= 3 and st.tail.good) or (a <= -3 and st.tail.evil)
		if add then t = t .. NL .. NL .. add end
	end
	do local ok, r = pcall(function() return require(RS.XianProse).truth(G, t) end); if ok and type(r) == "string" then t = r end end          -- part 54: nothing the story says about you may be out of date
	return t
end

do          -- part 61: and nobody you killed is there to be talked to
	local all = X.instants
	function X.instants(G, step)
		local L = all(G, step)
		if type(L) ~= "table" or type(G.flags) ~= "table" or type(G.flags.voiceKilled) ~= "table" or not next(G.flags.voiceKilled) then return L end
		local M, out = require(RS.XianMind), {}
		for _, i in ipairs(L) do if type(i) ~= "table" or not M.deadIn(G, tostring(i.title) .. " " .. tostring(i.scene or i.text or i.desc or "")) then table.insert(out, i) end end
		return out
	end
end
local function loopCard(S, step, lp)
	local G, LA = S.G, Color3.fromRGB(80, 210, 145)
	local p = X.prog(G, step.id)
	local f = Instance.new("TextButton"); f.Text = ""; f.AutoButtonColor = false; f.Size = UDim2.new(1, 0, 0, 0); f.AutomaticSize = Enum.AutomaticSize.Y; f.BorderSizePixel = 0
	f.BackgroundColor3 = LA:Lerp(Color3.new(0, 0, 0), 0.84); S.corner(f, 8); S.stroke(f, LA:Lerp(Color3.new(0, 0, 0), 0.4), 1.3); f.Parent = S.loopCol
	local pd = Instance.new("UIPadding"); pd.PaddingTop = UDim.new(0, 9); pd.PaddingBottom = UDim.new(0, 9); pd.PaddingLeft = UDim.new(0, 10); pd.PaddingRight = UDim.new(0, 10); pd.Parent = f
	local l = Instance.new("UIListLayout"); l.Padding = UDim.new(0, 4); l.SortOrder = Enum.SortOrder.LayoutOrder; l.Parent = f
	local st = txt(f, "", 11, GREY, Enum.Font.GothamBold)
	txt(f, lp.title or "", 15, LA, Enum.Font.GothamBold); txt(f, lp.desc or "", 12, Color3.fromRGB(190, 184, 205))
	if lp.reward and lp.reward ~= "" then txt(f, "Each time: " .. lp.reward, 11, Color3.fromRGB(120, 230, 145), Enum.Font.GothamBold) end
	local track = Instance.new("Frame"); track.Size = UDim2.new(1, 0, 0, 6); track.BackgroundColor3 = Color3.fromRGB(20, 16, 36); track.BorderSizePixel = 0; S.corner(track, 3); track.Parent = f
	local fill = Instance.new("Frame"); fill.Size = UDim2.new(0, 0, 1, 0); fill.BackgroundColor3 = LA; fill.BorderSizePixel = 0; S.corner(fill, 3); fill.Parent = track
	local goalT = Instance.new("Frame"); goalT.Size = UDim2.new(1, 0, 0, 4); goalT.BackgroundColor3 = Color3.fromRGB(20, 16, 36); goalT.BorderSizePixel = 0; S.corner(goalT, 2); goalT.Parent = f
	local goalF = fill:Clone(); goalF.BackgroundColor3 = AMBER; goalF.Parent = goalT
	local function show(on)
		local n = math.min(p.loops[lp.key] or 0, lp.goal)
		st.Text = (on and "RUNNING" or "IDLE") .. "   " .. (n >= lp.goal and "DONE" or (n .. " / " .. lp.goal))          -- v23: no "goal" wording, loops are optional
		st.TextColor3 = n >= lp.goal and AMBER or on and GREEN or GREY
		goalF.Size = UDim2.fromScale(n / lp.goal, 1)
		f.BackgroundColor3 = LA:Lerp(Color3.new(0, 0, 0), on and 0.62 or 0.84)
	end
	show(running and running.key == lp.key and running.step == step.id)
	local function click()
		if running and running.key == lp.key then running.stop = true; running = nil; show(false); fill.Size = UDim2.new(0, 0, 1, 0); return end
		if running then running.stop = true; if running.off then running.off() end end                  -- one loop at a time: your attention is a choice too
		local me = { key = lp.key, step = step.id, off = function() if f.Parent then show(false); fill.Size = UDim2.new(0, 0, 1, 0) end end }
		running = me; show(true)
		task.spawn(function()
			while not me.stop and f.Parent do
				local t = 0
				while t < lp.interval and not me.stop and f.Parent do t += task.wait(); fill.Size = UDim2.fromScale(math.min(1, t / lp.interval), 1) end
				if me.stop or not f.Parent then break end
				local before = p.loops[lp.key] or 0
				p.loops[lp.key] = before + 1
				X.tick(G, lp, S)
				pcall(S.updateArt); pcall(S.updateSidebar)
				if before + 1 == lp.goal then S.addLog("Done: " .. lp.title); pcall(function() require(RS.XianPanels).count("loop") end); local dil = G.gamepasses and G.gamepasses.diligentHands; me.keep = not dil; X.renderSoon(S, step.id, not dil); break end          -- v22: Diligent Hands moves on by itself       -- opens whatever this unlocks
				show(true)
				if (G.qi or 0) >= core().qiNeed(G.majorRealm or 0, G.minorRealm or 0) and (G.majorRealm or 0) < 30 then task.spawn(S.doBreakthrough) end
			end
			if running == me and not me.keep then running = nil end
			if f.Parent then show(false) end
		end)
	end
	f.MouseButton1Click:Connect(click)
	return function() if not running then click() end end
end

local openConfirm          -- v26: only one confirmation at a time; a new one replaces the old
-- part 36: speech written as 'Like this.' is shown as "Like this." (apostrophes and lower-case quotes are left alone)
function X.speech(s)
	if not s:find("'", 1, true) then return s end
	local out, open, n, at, dq = {}, false, #s, 0, false          -- part 68: dq = inside "speech" already, where a 'quote' is somebody quoting, and stays as it is
	for i = 1, n do
		local ch = s:sub(i, i)
		if ch == "\n" and s:sub(i + 1, i + 1) == "\n" then open = false; dq = false end
		if ch == "\"" then dq = not dq end
		if ch == "'" then
			local p, q = i > 1 and s:sub(i - 1, i - 1) or " ", i < n and s:sub(i + 1, i + 1) or " "
			if not open and not dq and p:match("[%s%(%-\"]") and q:match("[^%s]") and (s:find("'", i + 1, true) or n + 1) < (s:find("\n\n", i, true) or n + 1) then ch = "\""; open = true; at = i
			elseif open and (p:match("[,%.!%?%-]") or q:match("[%s%.,!%?;:%)%-]") and p:match("[^%s]")) and not (p:match("%a") and q == " " and s:sub(at + 1, i):find("%s")) then ch = "\""; open = false end
		end
		out[i] = ch
	end
	return table.concat(out)
end
local function confirm(S, par, title, body, col, yes, labels)
	X._ask = os.clock()          -- part 53: a finished loop must not wipe an open question (see X.asking)
	do local y = yes; yes = function(...) X._ask = nil; return y(...) end end
	if openConfirm and openConfirm.Parent then openConfirm:Destroy() end
	local f = box(S, par, col, 2, 0.7); f.LayoutOrder = -5
	openConfirm = f
	txt(f, title, 14, col, Enum.Font.GothamBold); txt(f, body, 12, Color3.fromRGB(230, 220, 230))
	local row = Instance.new("Frame"); row.BackgroundTransparency = 1; row.Size = UDim2.new(1, 0, 0, 30); row.Parent = f
	for i, d in ipairs({ { labels and labels[1] or "Do it", col }, { labels and labels[2] or "Not yet", GREY } }) do
		local b = Instance.new("TextButton"); b.Size = UDim2.new(0.5, -4, 1, 0); b.Position = UDim2.new((i - 1) * 0.5, (i - 1) * 4, 0, 0); b.BackgroundColor3 = d[2]:Lerp(Color3.new(0, 0, 0), 0.55); b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.Text = d[1]; b.BorderSizePixel = 0; S.corner(b, 6); b.Parent = row
		b.MouseButton1Click:Connect(function() f:Destroy(); if i == 1 then yes() end end)
	end
	return f
end

-- ───────────────────────────── v18: memory you can see, pages, previews
local pageAt, readAll, foldOpen = {}, {}, {}
function X.why(G, flag)
	local w = type(G.world) == "table" and G.world or nil
	local t = flag and w and type(w.why) == "table" and w.why[flag]
	if t then return "Because you chose: " .. t end
	return "Because of something you did earlier in this life"
end
local function remember(G, flag, title)
	if not flag or not title then return end
	local ok, w = pcall(function() return require(RS.XianGen).world(G) end); if not ok then return end
	w.why = w.why or {}
	if not w.why[flag] then local n = 0; for _ in pairs(w.why) do n += 1 end; if n < 80 then w.why[flag] = (#title > 70 and title:sub(1, 67) .. "..." or title) end end
end
X.remember = remember
local function echoBox(S, tag, line)
	local col = Color3.fromRGB(255, 205, 90)
	local f = box(S, S.instCol, col, 1, 0.86)
	txt(f, "REMEMBERED   " .. tag, 11, col, Enum.Font.GothamBold)
	local t = txt(f, line, 13, Color3.fromRGB(232, 222, 200)); t.LineHeight = 1.12
end
local function words(s) return select(2, s:gsub("%S+", "")) end
-- v21: the story speaks to you. A page types itself out the first time you see it; click the text to show it all at once.
local typed = {}
local TYPE_CPS = 90
local function typeOut(t, k)
	if typed[k] then return end
	typed[k] = true
	local total = utf8.len(t.Text) or #t.Text
	if total <= 0 then return end
	t.MaxVisibleGraphemes = 0
	local t0, skip, conn = os.clock(), false, nil
	t.Active = true
	t.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then skip = true end end)
	conn = game:GetService("RunService").RenderStepped:Connect(function()
		if not t.Parent then conn:Disconnect(); return end
		local n = math.floor((os.clock() - t0) * TYPE_CPS)
		if skip or n >= total then t.MaxVisibleGraphemes = -1; conn:Disconnect() else t.MaxVisibleGraphemes = n end
	end)
end
local function pages(body)          -- long passages come in pages of about 120 words
	if words(body) <= 170 then return { body } end
	local out, cur, n = {}, {}, 0
	for para in (body .. NL .. NL):gmatch("(.-)" .. NL .. NL) do
		if para ~= "" then
			local pw = words(para)
			if n > 0 and n + pw > 120 then table.insert(out, table.concat(cur, NL .. NL)); cur, n = {}, 0 end
			table.insert(cur, para); n += pw
		end
	end
	if #cur > 0 then table.insert(out, table.concat(cur, NL .. NL)) end
	return out
end
-- v21: going on without choosing. It is remembered, it can lead somewhere of its own, and Xian keeps count.
function X.pass(S, step, w)
	local G = S.G
	G._undo = { from = step.id, karma = G.karma, flags = table.clone(G.flags), sf = G.storyFlow and G.storyFlow.choices and G.storyFlow.choices[step.id], sp = G.storyFlow and type(G.storyFlow.spent) == "table" and G.storyFlow.spent[step.id] or nil, title = "Do nothing" }          -- v22: Second Thoughts
	X.spend(G, step.id, "Do nothing")
	G.flags["passive_" .. step.id] = true; G.flags.passives = (G.flags.passives or 0) + 1
	if w.flag then G.flags[w.flag] = true; remember(G, w.flag, w.title) end
	if (w.karma or 0) ~= 0 then G.karma = math.clamp((G.karma or 0) + w.karma, -250, 250) end
	G.storyFlow = G.storyFlow or { visited = {}, revealed = {} }; G.storyFlow.choices = G.storyFlow.choices or {}
	local out = {}; for _, o in ipairs(step.choices or {}) do if not o.side and not o.genEntry then table.insert(out, o.title) end end
	G.storyFlow.choices[step.id] = { title = "Did nothing: " .. w.title, leadsTo = w.leadsTo, karma = w.karma or 0, recap = w.desc or "", branchName = step.branchName or step.title, lockedOut = out, passive = true }
	S.addLog("You did nothing: " .. w.title); S.addLogEntry("You did nothing.", w.title .. NL .. (w.desc or "") .. NL .. "Karma " .. math.floor(G.karma or 0) .. "  (" .. core().align(G.karma).name .. ")")
	go(S, w.leadsTo or step.nextStep)
end
local function preview(S, G, step, c, ch)          -- where a choice goes, what it closes, and who will remember it
	local L = {}
	if c.major then local n = 0; for _, o in ipairs(ch) do if o ~= c and o.leadsTo ~= c.leadsTo and not o.side then n += 1 end end; if n > 0 then table.insert(L, ("Closes %d other road%s for this life"):format(n, n > 1 and "s" or "")) end end
	if c.major or (type(c.gen) == "table" and (c.gen.dead or c.gen.fact)) then table.insert(L, "A major choice: it will be remembered") end          -- v26: only major choices are flagged
	local ok, f = pcall(function() return require(RS.XianMenace).feeds(G, c) end)
	if ok and type(f) == "string" then table.insert(L, f) end
	if c.fight then local fok, fl = pcall(function() return require(RS.XianFate).fightLine(G, step, c) end); if fok and fl then table.insert(L, 1, fl) end end          -- v27: a kill is a fight, and you see who you would face
	return #L > 0 and (NL .. table.concat(L, "   |   ")) or ""
end
local function render0(S, keepLoop)          -- v25: X.render (below) lays the columns out after this draws them
	local G = S.G
	if not (S.instCol and S.loopCol and S.choiceCol) then return end
	S._loopsEmptyNow = false
	X.VARIANTS = S.VARIANTS; X.STEPS = S.STEPS
	G.flags = G.flags or {}
	if running and running ~= keepLoop then running.stop = true end
	running = nil
	S.clearCol(S.instCol); S.clearCol(S.loopCol); S.clearCol(S.choiceCol)
	for _, c in ipairs({ S.instCol, S.loopCol, S.choiceCol }) do local l = c:FindFirstChildOfClass("UIListLayout"); if l then l.SortOrder = Enum.SortOrder.LayoutOrder end end
	local IA, CA, GD = Color3.fromRGB(255, 185, 80), Color3.fromRGB(205, 145, 255), Color3.fromRGB(255, 220, 130)
	local id = G.flags.storyStep or "pregame"
	local step = S.STEPS[id] or S.STEPS.pregame
	if step and step.regen then pcall(step.regen, G) end          -- v17: the unwritten road rebuilds its scene from the saved seed
	if not step then S.mkInfo(S.instCol, "Loading the story", "One moment.", IA); return end
	step.id = step.id or id
	local k = G.karma or 0
	if k >= 30 and S.STEPS[id .. "_good"] then step = S.STEPS[id .. "_good"] elseif k <= -30 and S.STEPS[id .. "_evil"] then step = S.STEPS[id .. "_evil"] end
	step.id = step.id or id
	S.updateBadge()
	-- gate
	local need = { realm = step.realmReq, atk = step.atkReq }
	local ok, why = X.check(G, need, step)
	if ok and step.hpReq and (G.hpMax or 50) < step.hpReq then ok, why = false, "Vitality " .. core().fmt(step.hpReq) end
	if ok and step.flagReq and not G.flags[step.flagReq] then ok, why = false, "Something you have not done yet" end
	if ok and step.clanTier and (G.clan and G.clan.tier or 0) < step.clanTier then ok, why = false, "A greater clan" end
	if ok and step.bloodline and not ((G.bloodline and G.bloodline.name or ""):lower():find(step.bloodline:lower(), 1, true)) then ok, why = false, "Another bloodline" end
	local prog = X.prog(G, step.id)
	local done, total = X.loopsDone(G, step)
	-- banner + text
	local b = box(S, S.instCol, IA, 1.8, 0.74)
	txt(b, (step.arcTitle and ("PERSONAL ARC   " .. step.arcTitle) or (step.act and "ACT " .. step.act or "YOUR STORY")) .. "   |   " .. tostring(step.location or ""):gsub("_", " "):upper(), 10, S.C.gold, Enum.Font.GothamBold)
	txt(b, step.branchName or step.title or "", 18, Color3.fromRGB(255, 236, 180), Enum.Font.GothamBold)
	if step.long then txt(b, "A long chapter: it takes more than three loop actions to see all of it.", 11, AMBER) end
	if step.isHub then txt(b, "You may linger here as long as you like.", 11, GREEN) end
	local body = X.text(G, step)
	do local dok, nb = pcall(function() return require(RS.XianDepth).open(G, step, body) end); if dok and type(nb) == "string" then body = nb elseif not dok then warn("XianDepth: " .. tostring(nb)) end end          -- v28 phase C: the place, the people
	if step.id == "xian_path_reveal" or step.id2 == "PATH_REVEAL" then body = S.getXianRevealText() end
	if type(body) == "string" then body = X.speech(body) end          -- part 36: one quote style for speech
	do local mok, ml = pcall(function() return require(RS.XianMenace).banner(G) end); if mok and type(ml) == "string" then txt(b, ml, 11, Color3.fromRGB(255, 120, 130), Enum.Font.GothamBold) end end
	if not step.crossroads then pcall(function() require(RS.XianCinema).strip(S, step) end) end          -- v19: the chapter's picture and the cinema screen
	X.slim(S.instCol, "\u{1F3AC}  Cinematic mode: " .. (G.flags.cineMode and "ON  (every chapter plays on the big screen, choices over the art)" or "OFF  (click to watch every chapter on the big screen)"), Color3.fromRGB(230, 190, 110), function()
		G.flags.cineMode = not G.flags.cineMode or nil; X._cineSeen = nil; pcall(S.saveG); X.render(S)
	end).LayoutOrder = 900          -- v28
	if not (step.id or ""):find("^pm_") and step.id ~= "pregame" and G.path and (G.path ~= "none" or G.flags.noPath) and not tostring(step.location or ""):lower():find("void") and not tostring(step.location or ""):lower():find("real") then          -- v28: Seek Battle, any time outside the prologue (part 36: not before a path is chosen)
		X.slim(S.instCol, "\u{2694}  Seek battle: find someone on the road who wants a fight (stones, mastery; once a minute)", Color3.fromRGB(235, 120, 110), function()
			local ok, why = require(RS.XianBattle).seek(); if not ok and why then pcall(S.addLog, why) end
		end).LayoutOrder = 901
		X.slim(S.instCol, "\u{1F9ED}  Where am I?  (this story, how you got here, the way back)", Color3.fromRGB(160, 205, 150), function()          -- v28
			local old = S.instCol:FindFirstChild("WhereAmI"); if old then old:Destroy(); return end
			local L = {}
			local function ttl(id) local s2 = X.STEPS and X.STEPS[id]; return s2 and (s2.title or id) or tostring(id) end
			table.insert(L, "Chapter:  " .. tostring(step.title or step.id))
			table.insert(L, "Story:  " .. tostring(step.arcTitle or "the main road"))
			table.insert(L, "Place:  " .. (tostring(step.location or "the road"):gsub("_", " "):gsub("^%l", string.upper)))
			local ws = G.flags.webStack
			if type(ws) == "string" and ws ~= "" then
				local s3 = string.split(ws, "|")
				table.insert(L, ("You crossed into this story from another one (%d deep). When it ends you go back to:  %s"):format(#s3, ttl(s3[#s3])))
			elseif G.flags.arcReturn and X.STEPS and X.STEPS[G.flags.arcReturn] then
				table.insert(L, "This is a side road. When it ends it brings you back to:  " .. ttl(G.flags.arcReturn))
			else
				table.insert(L, "You are on your own road. Choices on the right lead on; crossings lead into other stories and come back.")
			end
			local v = 0; for _ in pairs((G.storyFlow and G.storyFlow.visited) or {}) do v += 1 end
			table.insert(L, ("Chapters you have seen in this life:  %d.  The Story tab's map shows them all."):format(v))
			local f = Instance.new("TextLabel"); f.Name = "WhereAmI"; f.Size = UDim2.new(1, 0, 0, 0); f.AutomaticSize = Enum.AutomaticSize.Y; f.BackgroundColor3 = Color3.fromRGB(22, 30, 24); f.BorderSizePixel = 0
			f.Font = Enum.Font.Gotham; f.TextSize = 13; f.TextWrapped = true; f.TextXAlignment = Enum.TextXAlignment.Left; f.TextColor3 = Color3.fromRGB(215, 235, 210); f.Text = table.concat(L, "\n")
			local pd = Instance.new("UIPadding"); pd.PaddingTop = UDim.new(0, 8); pd.PaddingBottom = UDim.new(0, 8); pd.PaddingLeft = UDim.new(0, 10); pd.PaddingRight = UDim.new(0, 10); pd.Parent = f
			local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 8); cr.Parent = f
			f.LayoutOrder = 903; f.Parent = S.instCol
		end).LayoutOrder = 902
		X.slim(S.instCol, "\u{2728}  The Ladder of Heaven  (what your realm is, the next rung, your elements, your Ledger)", Color3.fromRGB(150, 185, 255), function()          -- part 42
			local old = S.instCol:FindFirstChild("Ladder"); if old then old:Destroy(); return end
			local lok, lt = pcall(function() return require(RS.XianRealms).text(G, S) end)
			local f = Instance.new("TextLabel"); f.Name = "Ladder"; f.Size = UDim2.new(1, 0, 0, 0); f.AutomaticSize = Enum.AutomaticSize.Y; f.BackgroundColor3 = Color3.fromRGB(20, 24, 38); f.BorderSizePixel = 0
			f.Font = Enum.Font.Gotham; f.TextSize = 13; f.TextWrapped = true; f.TextXAlignment = Enum.TextXAlignment.Left; f.TextColor3 = Color3.fromRGB(215, 225, 250); f.Text = lok and lt or ("The ladder is hidden: " .. tostring(lt))
			local pd = Instance.new("UIPadding"); pd.PaddingTop = UDim.new(0, 8); pd.PaddingBottom = UDim.new(0, 8); pd.PaddingLeft = UDim.new(0, 10); pd.PaddingRight = UDim.new(0, 10); pd.Parent = f
			local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 8); cr.Parent = f
			f.LayoutOrder = 905; f.Parent = S.instCol
		end).LayoutOrder = 904
	end
	do local mok, me = pcall(function() require(RS.XianMind).page(S, step) end); if not mok then warn("XianMind page: " .. tostring(me)) end end          -- v28 phase B: who you are
	if G._storyNote then local n = G._storyNote; G._storyNote = nil; local f = box(S, S.instCol, n.col or GREEN, 1.4, 0.8); txt(f, X.speech(tostring(n.title or "")), 12, n.col or GREEN, Enum.Font.GothamBold); txt(f, X.speech(tostring(n.text or "")), 13, Color3.fromRGB(225, 218, 238)) end
	if body ~= "" then          -- v18: long passages come in pages
		local key = tostring(step.id) .. "|" .. #body
		local pg = pages(body)
		local shown = readAll[key] and #pg or math.min(#pg, pageAt[key] or 1)
		local labels = {}
		for i, s in ipairs(pg) do local t = txt(S.instCol, s, 13, Color3.fromRGB(214, 206, 230)); t.LineHeight = 1.15; t.Visible = i <= shown; labels[i] = t; if i <= shown then typeOut(t, key .. "#" .. i) end end
		if shown < #pg then
			local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 30); btn.BackgroundColor3 = Color3.fromRGB(44, 36, 62); btn.BorderSizePixel = 0; btn.AutoButtonColor = true
			btn.Font = Enum.Font.GothamBold; btn.TextSize = 13; btn.TextColor3 = Color3.fromRGB(255, 220, 150); S.corner(btn, 6); btn.Parent = S.instCol
			local function lab() btn.Text = ("Read on   (page %d of %d)"):format(shown + 1, #pg) end; lab()
			btn.MouseButton1Click:Connect(function() shown += 1; pageAt[key] = shown; if labels[shown] then labels[shown].Visible = true; typeOut(labels[shown], key .. "#" .. shown) end; if shown >= #pg then readAll[key] = true; btn:Destroy() else lab() end end)
		end
	end
	for _, e in ipairs(X.echoesOf(G, step)) do echoBox(S, X.why(G, e.flag), e.line) end
	do local eok, e, tag = pcall(function() return require(RS.XianGen).echo(G, step) end); if eok and type(e) == "string" then echoBox(S, type(tag) == "string" and tag or "Because of the unwritten road", e) end end          -- v17: what you did on the unwritten road follows you
	if not ok then
		S.mkLocked(S.instCol, IA, "Locked: " .. why)
		for _, lp in ipairs(X.loops(G, step)) do loopCard(S, step, lp) end
		return
	end
	-- variants (the first fork)
	if step.isVariantNode and tostring(step.id) ~= "final_karma_split" then          -- part 72: the formation is not the White Room. It used to offer you a second fall out of the sky
		pcall(function() require(RS.XianOrigins).apply(S.VARIANTS) end)          -- v20: every path wakes somewhere of its own
		local vlist = (G.hybridPath and (S.VARIANTS["hy_" .. G.hybridPath] or S.VARIANTS.hybrid)) or S.VARIANTS[G.path or "none"] or S.VARIANTS.none          -- v21: every hybrid wakes somewhere of its own
		for _, v in ipairs(vlist) do
			S.mkAction(S.instCol, v.title, v.desc .. NL .. (#vlist == 1 and "Your own story begins here. Nobody else's starts the same way." or "Closes the other four roads for this life."), IA, function()
				G.flags.storyVariant = v.id; if (v.karma or 0) ~= 0 then G.karma = math.clamp((G.karma or 0) + v.karma, -250, 250) end
				X.deed(G, (v.karma or 0) > 0 and "mercy" or (v.karma or 0) < 0 and "ruthless" or "knowledge")
				if v.consequence == "sect_pact" and S.sectPact then S.sectPact() end
				go(S, v.nextStep)
			end)
		end
	end
	-- instants
	local insts = X.instants(G, step)
	local moveOn, openInst = {}, {}          -- v28: an instant that would move the story on is shown as a choice instead
	do local keep = {}; for _, i in ipairs(insts) do if i.leadsTo and S.STEPS[i.leadsTo] then table.insert(moveOn, i) else table.insert(keep, i) end end; insts = keep end
	if #insts > 0 then
		txt(S.instCol, "HERE AND NOW", 12, IA, Enum.Font.GothamBold)
		txt(S.instCol, "Look round, talk, think. The story waits for you.", 11, AMBER)
		for _, i in ipairs(insts) do
			local key = i.id or i.title
			if prog.inst[key] then
				local f = box(S, S.instCol, GREY, 1, 0.86); txt(f, "Done: " .. i.title, 12, GREY, Enum.Font.GothamBold)
			else
				local req = i.req or {}; local r = { loops = i.need, align = i.align, path = req.path, realm = req.realm, flag = req.flag, deed = req.deed, weapon = req.weapon, blood = req.blood, loop = req.loop, harmony = req.harmony, mastery = req.mastery }
				local cost = i.cost and math.floor(i.cost * 120 * 2.2 ^ math.min(G.majorRealm or 0, 20)) or nil
				r.stones = cost
				local iok, iwhy = X.check(G, r, step)
				local shut = {}
				for t in pairs(X.closing(step, i)) do if not prog.closed[t] then table.insert(shut, t) end end
				if not iok then
					local f = box(S, S.instCol, GREY, 1, 0.88); txt(f, i.title, 13, GREY, Enum.Font.GothamBold); txt(f, "Needs: " .. iwhy, 11, AMBER)
				else
					if not i.mindQuiz and not i.here then table.insert(openInst, i.title) end          -- part 38: the door asks the questions itself
					local pc = X.preparing(step, i)
					local d = (i.echo and (X.why(G, i.flag) .. "." .. NL) or "") .. (i.text or i.desc or "")
					local fx = {}; for n, v in pairs(i.fx or {}) do if n == "karma" then table.insert(fx, (v > 0 and "+" or "") .. v .. " Karma") end end
					if cost then table.insert(fx, "Costs " .. core().fmt(cost) .. " stones") end
					if #fx > 0 then d = d .. NL .. table.concat(fx, "   ") end
					if #shut > 0 then d = d .. NL .. "WARNING: closes the choice \"" .. table.concat(shut, "\", \"") .. "\"" end
					if pc then d = d .. NL .. "Prepares the choice \"" .. pc .. "\": it opens even if you lack its needs." end
					local function act(won)
						if i.mindQuiz then pcall(function() require(RS.XianMind).quiz(S) end); return end          -- v28: the questions open; the card stays until they are answered
						if won ~= true then          -- v28 part 26: an instant that kills someone is a real fight
							local kok, kills = pcall(function() return i.fight or require(RS.XianFate).isKill(i) end)
							if kok and kills then
								local fok, opened = pcall(function() return require(RS.XianFate).fight(S, step, { title = i.title, desc = i.text, fight = type(i.fight) == "table" and i.fight or {} }, function() act(true) end) end)
								if fok and opened then return end
							end
						end
						prog.inst[key] = true
						if pc then prog.prep = prog.prep or {}; prog.prep[pc] = i.title end
						if cost then G.spiritStones = math.max(0, (G.spiritStones or 0) - cost) end
						for _, t in ipairs(shut) do prog.closed[t] = i.title end
						X.deed(G, i.tag)
						do local vok, ve = pcall(function() require(RS.XianVows).onChoice(G, i, step, S, true) end); if not vok then warn("XianVows: " .. tostring(ve)) end end          -- part 62
						remember(G, i.fx and i.fx.flag, i.title)
						pcall(function() local wn = require(RS.XianMenace).after(G, i); if wn and #wn > 0 then S.addLog("Warning: your " .. table.concat(wn, " and ") .. " is close to breaking loose.") end end)
						local res = X.apply(G, i.fx or {}, S)
						local aft; pcall(function() local Sc = require(RS.XianScene); aft = Sc.after(G, step, i); Sc.done(G, step, i) end)          -- v28 part 26: the scene goes on
						if i.scene then aft = nil end; if i.on then pcall(i.on, G) end          -- part 57: a written result says it all
						local scene = (i.scene or i.text or "") .. (aft and (NL .. NL .. aft) or "")
						G._storyNote = { title = "YOU:  " .. i.title, text = scene, col = GD, here = not i.leadsTo }
						S.addLog("Instant: " .. i.title); S.addLogEntry(i.title, scene .. NL .. NL .. res, GD)
						if i.leadsTo then go(S, i.leadsTo) else pcall(S.saveG); X.render(S) end
					end
					local card; card = S.mkAction(S.instCol, i.title, d, #shut > 0 and Color3.fromRGB(255, 130, 90) or IA, function()
						if #shut > 0 then local c = confirm(S, S.instCol, "This cannot be undone", "It closes: " .. table.concat(shut, ", ") .. ". You will not be offered it again in this life.", RED, act) else act() end
					end)
				end
			end
		end
	end
	-- the way forward
	do local u = G._undo          -- v22: Second Thoughts (game pass): once a day, take back the last choice
		if u and not u.noUndo and G.gamepasses and G.gamepasses.secondThoughts and u.from ~= id and S.STEPS[u.from] then
			local today = math.floor(os.time() / 86400)
			if (G.flags.undoDay or -1) == today then X.slim(S.instCol, "Second Thoughts used today. Back tomorrow.", Color3.fromRGB(110, 130, 160))
			else local sb = X.slim(S.instCol, "Second Thoughts: take back \u{201C}" .. (tostring(u.title):gsub("^\u{201C}", ""):gsub("\u{201D}$", ""):gsub("^[\"']+", ""):gsub("[\"']+$", "")) .. "\u{201D}  (once a day)", Color3.fromRGB(150, 200, 255), function()
				for k2 in pairs(G.flags) do G.flags[k2] = nil end; for k2, v2 in pairs(u.flags) do G.flags[k2] = v2 end; G.karma = u.karma; G.flags.undoDay = today; G.flags.storyStep = u.from
				if G.storyFlow and G.storyFlow.choices then G.storyFlow.choices[u.from] = u.sf end
				if G.storyFlow and type(G.storyFlow.spent) == "table" then G.storyFlow.spent[u.from] = u.sp end
				G._undo = nil; S.addLog("Second thoughts: you went back to choose again."); pcall(S.updateSidebar); pcall(S.saveG); X.render(S)
			end); sb.TextTruncate = Enum.TextTruncate.None; sb.TextWrapped = true; sb.AutomaticSize = Enum.AutomaticSize.Y end
		end
	end
	local nxt = step.nextStep and S.STEPS[step.nextStep]
	local owed, big = 0, false
	for _, c in ipairs(step.choices or {}) do if not c.side and not c.genEntry then owed += 1; if c.major then big = true end end end
	if owed > 0 and not step.isVariantNode and not step.isHub then          -- v21
		local w = step.wait
		if not w and nxt and not big and not step.mustChoose and not tostring(step.location or ""):lower():find("void") and not tostring(step.location or ""):lower():find("real") then w = { title = "Let it pass", desc = "Choose none of these and walk on. Things will happen without you.", leadsTo = step.nextStep } end
		if w and S.STEPS[w.leadsTo or ""] then
			local g = X.gateOf(G, step)
			if done < g then S.mkLocked(S.instCol, IA, ("Doing nothing is a choice too. It opens after %d loop action%s reach their goal (%d / %d)."):format(g, g > 1 and "s" or "", done, g))
			elseif not X.isSpent(G, step, { title = "Do nothing" }) then S.mkAction(S.instCol, "Do nothing: " .. w.title, (w.desc or "") .. NL .. "Not choosing is a choice. It will be remembered.", Color3.fromRGB(150, 160, 190), function() X.pass(S, step, w) end) end
		else
			S.mkLocked(S.instCol, Color3.fromRGB(90, 84, 110), "Continue   (a choice must be made here)")
		end
	elseif nxt and not step.isVariantNode then
		local g = X.gateOf(G, step)
		if done < g then S.mkLocked(S.instCol, IA, ("The way on opens after %d loop action%s reach their goal (%d / %d)."):format(g, g > 1 and "s" or "", done, g))
		else
			S.mkAction(S.instCol, "Continue:  " .. (nxt.title or ""), nxt.desc or "", S.C.gold, function()
				local arc = (step.choices and #step.choices > 0) and nil or X.nextArc(G, step.nextStep)
				go(S, arc or step.nextStep)
			end)
		end
	elseif not nxt and #(step.choices or {}) == 0 and not step.isHub and not step.isVariantNode then S.mkLocked(S.instCol, IA, "This road ends here for now. Reincarnate to walk another.") end
	-- loops
	local loops = X.loops(G, step)
	S._loopsEmptyNow = #loops == 0
	if #loops == 0 then S.mkLocked(S.loopCol, Color3.fromRGB(80, 210, 145), "Nothing to repeat here. Read on.")
	else
		txt(S.loopCol, ("LOOP ACTIONS   (optional)   %d / %d done"):format(done, total), 12, Color3.fromRGB(80, 210, 145), Enum.Font.GothamBold)
		txt(S.loopCol, "You never have to do these to move on. They give Qi, stones and insight, and some open extra actions or choices.", 11, Color3.fromRGB(150, 160, 190))
		local starters = {}
		for _, lp in ipairs(loops) do starters[lp] = loopCard(S, step, lp) end
		if G.gamepasses and G.gamepasses.diligentHands and not running then          -- v22: Diligent Hands picks up the next unfinished loop
			local pr = X.prog(G, step.id)
			for _, lp in ipairs(loops) do if (pr.loops[lp.key] or 0) < lp.goal and starters[lp] then starters[lp](); break end end
		end
	end
	-- choices
	local ch = step.choices or {}
	if #moveOn > 0 then          -- v28: story-moving instants become choices
		local t = table.clone(ch)
		for _, i in ipairs(moveOn) do
			local req = i.req or {}; local r = { loops = i.need, align = i.align, path = req.path, realm = req.realm, flag = req.flag, deed = req.deed, weapon = req.weapon, blood = req.blood, loop = req.loop, harmony = req.harmony, mastery = req.mastery }
			local cost = i.cost and math.floor(i.cost * 120 * 2.2 ^ math.min(G.majorRealm or 0, 20)) or nil
			r.stones = cost
			local iok, iwhy = X.check(G, r, step)
			local fx = table.clone(i.fx or {}); local k = fx.karma; fx.karma = nil
			table.insert(t, { title = i.title, desc = i.text or i.desc, leadsTo = i.leadsTo, karma = k, fx = fx, tag = i.tag, cost = cost, fromInst = true,
				gate = function() return iok end, gateWhy = function() return "Needs: " .. tostring(iwhy) end })
		end
		ch = t
	end
	do local vok, vc = pcall(function() return require(RS.XianMind).otherVoice(G, step) end)          -- v28 part 24: the other voice adds a choice of its own
		if vok and vc then local t = {}; for _, c in ipairs(ch) do table.insert(t, c) end; table.insert(t, vc); ch = t end
	end
	do local wok, wc = pcall(function() return require(RS.XianWill).choices(G, step) end)          -- v28 part 46: there is always a Will choice
		if wok and wc and #wc > 0 then local t = {}; for _, c in ipairs(ch) do table.insert(t, c) end; for _, c in ipairs(wc) do table.insert(t, c) end; ch = t elseif not wok then warn("XianWill: " .. tostring(wc)) end
	end
	local opN, weakN = 0, 0
	do local pok, pw = pcall(function() return require(RS.XianPower) end)          -- v22: a cultivator far above this place sees other ways through it
		if pok and pw then
			local ex = pw.extra(G, step)
			if #ex > 0 then local t = {}; for _, c in ipairs(ex) do table.insert(t, c) end; for _, c in ipairs(ch) do table.insert(t, c) end; ch = t; opN = #ex end
			for _, c in ipairs(ch) do if c.power and (G.majorRealm or 0) < c.power then weakN += 1 end end
		end
	end
	if #ch > 0 then
		txt(S.choiceCol, "CHOICES", 12, CA, Enum.Font.GothamBold)
		if opN > 0 then txt(S.choiceCol, "Your cultivation far exceeds anyone here. Choices open that nobody else would have.", 11, Color3.fromRGB(255, 215, 110)) end
		if weakN > 0 then txt(S.choiceCol, "Some roads need more cultivation than you have. Cultivate, then come back.", 11, AMBER) end
		local fb = X.fallback(G, step)
		if fb then txt(S.choiceCol, "Every other door is shut. One stays open.", 11, AMBER) end
		-- v18: work out every card first, then show the strongest few and fold the rest under "Other paths"
		local cards = {}
		for _, c in ipairs(ch) do
			local shutBy = nil          -- v28: instants never close a choice
			local gateOk = not c.gate or select(2, pcall(c.gate, G)) == true
			local cok, cwhy = X.allowed(G, c, step)
			local prepBy = prog.prep and prog.prep[c.title]; if prepBy then cok = true end
			if not prepBy and cok then local ml; pcall(function() ml = require(RS.XianMind).locks(G, c, step) end); if ml then cok, cwhy = false, ml end end          -- v28: Strain 75%
			if fb == c then shutBy, gateOk, cok = nil, true, true end
			local st = shutBy and "shut" or (gateOk and cok) and "open" or "locked"
			local gw = st == "locked" and not gateOk and c.gateWhy and select(2, pcall(c.gateWhy, G)) or nil
			if not (st == "locked" and type(gw) ~= "string" and c.hidden) then table.insert(cards, { c = c, st = st, shutBy = shutBy, gw = gw, cwhy = cwhy, prep = prepBy }) end
		end
		if step.id ~= "gen_scene" and not step.crossroads then          -- part 54: no going round in circles. What you did here is done; when nothing is left, the road goes on
			local fresh, old = false, {}
			for _, d in ipairs(cards) do
				if X.isSpent(G, step, d.c) then old[d] = true
				elseif d.st == "open" and not d.c.will and not d.c.genEntry and not d.c.otherVoice and not d.c.side and d.c ~= fb then fresh = true end
			end
			if next(old) then
				local way = not fresh and (isMain(step) and X.mainNext(G, S.STEPS) or (not isMain(step) and not step.life and "__return")) or nil
				local kept = {}
				for _, d in ipairs(cards) do if not old[d] or (not fresh and not way and not d.c.fight) then table.insert(kept, d) end end
				if way then table.insert(kept, { c = { title = "Go on", desc = "You have done what there was to do here. The road is where you left it.", karma = 0, leadsTo = way, goOn = true, recap = "You had done what there was to do, and went on." }, st = "open" }) end
				if #kept > 0 then cards = kept; if S._ink then S._ink.cards = cards end end          -- part 56: the ink screen got the list from before "Go on" was added, and stopped there
			end
		end
		local head = {}
		local function free(d) return (d.c.leadsTo == "__return" and d.c.side) or d.c.genEntry or d.c.will end          -- the unwritten road's way back and its side door never count
		local function count() local n = 0; for d in pairs(head) do if not free(d) then n += 1 end end; return n end
		for _, d in ipairs(cards) do if d.c == fb or d.c.major or (d.c.web and not X.APART[step.location or ""]) or d.c.otherVoice or free(d) then head[d] = true end end          -- v28 part 24: the other voice is never folded away
		local nonfree = 0; for _, d in ipairs(cards) do if not free(d) then nonfree += 1 end end
		if nonfree <= 5 then for _, d in ipairs(cards) do head[d] = true end
		else
			local open = {}; for _, d in ipairs(cards) do if d.st == "open" and not free(d) and not head[d] then table.insert(open, d) end end
			local function openIn() local n = 0; for d in pairs(head) do if d.st == "open" and not free(d) then n += 1 end end; return n end
			local function want() return count() < 4 or openIn() < 2 end          -- four on show, and never fewer than two you can take now
			do local auth, rest2 = {}, {}          -- part 40: the chapter's own written choices come before the road's filler
				for _, d in ipairs(open) do if d.c.filler or d.c.added then table.insert(rest2, d) else table.insert(auth, d) end end
				if step.isHub then          -- part 68: in a hub, what you haven't done yet stands in front; what you have waits under "More paths"
					local at, fl = {}, G.flags or {}; for i, d in ipairs(auth) do at[d] = i + (d.c.flag and fl[d.c.flag] and 200 or d.c.side and 100 or 0) end
					table.sort(auth, function(a, b2) return at[a] < at[b2] end)
				end
				for _, d in ipairs(auth) do if count() < 6 then head[d] = true else table.insert(rest2, d) end end
				open = rest2
			end
			table.sort(open, function(a, b2) return (a.c.karma or 0) > (b2.c.karma or 0) end)
			if want() and open[1] then head[open[1]] = true end                 -- the kindest
			if want() and open[#open] then head[open[#open]] = true end         -- the cruellest
			table.sort(open, function(a, b2) return math.abs(a.c.karma or 0) < math.abs(b2.c.karma or 0) end)
			for _, d in ipairs(open) do if not want() then break end; head[d] = true end          -- then the calmest
		end
		pcall(function() require(RS:WaitForChild("XianNow", 5)).read(G, step, cards, X.instants(G, step), X.speech) end)          -- part 57
		for _, d in ipairs(cards) do d.head = head[d] == true end          -- v28 part 46: the ink screen folds the same ones
		local function draw(d, par)
			local c = d.c
			if d.st == "shut" then
				local f = box(S, par, RED, 1, 0.88); txt(f, X.speech(tostring(c.title)), 13, GREY, Enum.Font.GothamBold); txt(f, "Closed by: " .. d.shutBy, 11, RED)
			elseif d.st == "locked" then
				if type(d.gw) == "string" then local f = box(S, par, RED, 1, 0.88); txt(f, X.speech(tostring(c.title)), 13, GREY, Enum.Font.GothamBold); txt(f, d.gw, 11, RED)
				else local f = box(S, par, GREY, 1, 0.88); txt(f, X.speech(tostring(c.title)), 13, GREY, Enum.Font.GothamBold); txt(f, "Needs: " .. (d.cwhy or "something you have not become yet"), 11, AMBER) end
			else
				local fn
				local rolled = false
				fn = function(won)
					if won ~= "go" and won ~= true and won ~= "path" and not step.crossroads and c.ret ~= step.id and #openInst > 0 then          -- v28: a reminder, never a block
						confirm(S, S.choiceCol, ("You still have %d thing%s you could do here"):format(#openInst, #openInst > 1 and "s" or ""), table.concat(openInst, ", ") .. NL .. "Once you choose, this chapter is over.", CA, function() fn("go") end, { "Choose anyway", "Do them first" })
						return
					end
					if c.setPath and (G.path == nil or G.path == "none") and won ~= "path" and won ~= true then          -- part 36: the path is the biggest choice of a life; ask once
						confirm(S, S.choiceCol, "This choice sets your path for this life", (c.setPath == "none" and "NO PATH: nothing given, everything earned." or ("PATH OF THE " .. c.setPath:upper() .. ".")) .. NL .. "It shapes your Qi, your story and who you meet. Only rebirth changes it.", CA, function() fn("path") end, { "Walk this path", "Think again" })
						return
					end
					if c.will and not rolled then          -- part 57: in HARD, wanting it is not enough
						local wok, held = pcall(function() return require(RS.XianWill).try(G, c, step, S) end)
						if wok and held == false then X.spend(G, step.id, c.title); pcall(S.saveG); X.render(S); return end
						rolled = true
					end
					if c.fight and won ~= true then          -- v27: a kill choice is a real fight; lose it and the choice stays unmade
						local fok, opened = pcall(function() return require(RS.XianFate).fight(S, step, c, function() fn(true) end) end)
						if fok and opened then return end
					end
					if c.leadsTo == "enter_world" and not G.flags.xianAsked then          -- v28 part 22: Xian stops you at the door once to ask his questions
						local qok, Mi = pcall(function() return require(RS.XianMind) end)
						if qok and Mi and not Mi.type(G) then G.flags.xianAsked = true; pcall(Mi.quiz, S, function() fn("go") end); return end
					end
					pcall(function() require(RS.XianFate).afterChoice(G, step, c) end)
					do local wok, we = pcall(function() require(RS.XianWill).onChoice(G, c, step, S) end); if not wok then warn("XianWill.onChoice: " .. tostring(we)) end end          -- v28 part 46
					pcall(function() require(RS.XianMind).onChoice(G, c, step, S) end)          -- v28: Strain
					G._undo = { from = step.id, karma = G.karma, flags = table.clone(G.flags), sf = G.storyFlow and G.storyFlow.choices and G.storyFlow.choices[step.id], sp = G.storyFlow and type(G.storyFlow.spent) == "table" and G.storyFlow.spent[step.id] or nil, title = c.title, noUndo = (c.setPath or not tostring(c.title):find("%w") or tostring(step.location or ""):lower():find("void") or tostring(step.location or ""):lower():find("real")) and true or nil }          -- v22: Second Thoughts (part 38: never the path, a blank, or the prologue)
					if c.lockFlag then G.flags[c.lockFlag] = true end
					if c.cost then local cm = 1; pcall(function() cm = require(RS.XianMind).costMult(G, c) end); G.spiritStones = math.max(0, (G.spiritStones or 0) - math.floor(c.cost * cm)) end
					if c.cross and c.leadsTo ~= "__return" then G.flags.arcReturn = nil; G.flags.retStack = nil end          -- v19: an extreme road does not come back
					if c.ret then X.setRet(G, step, c.ret) end          -- a side story gives you back to the road you left
					if c.npc then pcall(function() require(RS.XianSide).act(G, c.npc) end) end
					if c.men then local mok, me = pcall(function() require(RS.XianMenace).act(G, c.men, S) end); if not mok then warn("XianMenace act: " .. tostring(me)) end end
					if c.gen then local gok, ge = pcall(function() require(RS.XianGen).act(G, c.gen, S) end); if not gok then warn("XianGen act: " .. tostring(ge)) end end
					if c.flag then G.flags[c.flag] = true; if c.major then remember(G, c.flag, c.title) end; if S.onFlag then pcall(S.onFlag, c.flag) end end
					if c.setPath and (G.path == nil or G.path == "none") then          -- the prologue's karmic stance is the path
						G.path = c.setPath; G.stageV = 10
						pcall(S.recalcMult); pcall(S.recalcHp); pcall(S.updateArt); pcall(S.updateSidebar)
						G.flags.noPath = c.setPath == "none" or nil
						S.addLog(c.setPath == "none" and "NO PATH: nothing given, everything earned. Your journey begins." or ("PATH OF THE " .. c.setPath:upper() .. ": your journey begins."))
						pcall(function() require(RS:WaitForChild("XianArt")).play(c.setPath, c.setPath == "none" and "NO PATH" or ("PATH OF THE " .. c.setPath:upper()), c.setPath == "none" and "Nothing given. Everything earned." or "Your journey begins.") end)          -- v27
						task.delay(1.2, function() pcall(function() require(RS.XianPanels).tutorial(false) end) end)
					end
					pcall(function() local wn = require(RS.XianMenace).after(G, c); if wn and #wn > 0 then S.addLog("Warning: your " .. table.concat(wn, " and ") .. " is close to breaking loose.") end end)
					X.deed(G, c.tag or ((c.karma or 0) >= 5 and "mercy") or ((c.karma or 0) <= -5 and "ruthless") or nil)
					G.storyFlow = G.storyFlow or { visited = {}, revealed = {} }; G.storyFlow.choices = G.storyFlow.choices or {}
					local out = {}; for _, o in ipairs(ch) do if o ~= c then table.insert(out, o.title) end end
					if not c.will and not c.genEntry and not c.goOn then X.spend(G, step.id, c.title) end          -- part 54
					G.storyFlow.choices[step.id] = { title = c.title, leadsTo = c.leadsTo, karma = c.karma or 0, npc = step.npc, recap = (tostring(c.recap or c.desc or ""):gsub("%s*Chance: about %d+%%%.", "")), branchName = step.branchName or step.title, lockedOut = out }
					if (c.karma or 0) ~= 0 then G.karma = math.clamp((G.karma or 0) + c.karma, -250, 250) end
					local res = c.fx and X.apply(G, c.fx, S) or ""
					if ((c.desc or "") ~= "" or (c.recap or "") ~= "") and not (c.noNote or c.goOn or c.web) then local cd = c.men and c.recap or X.plainDesc(c.desc); G._storyNote = { title = "YOU CHOSE:  " .. c.title, text = step.gateAct and (tonumber(G.flags.gateN) or 0) > 1 and c.leadsTo ~= "a" .. step.gateAct .. "_entry" and "" or ((c.realmLore or c.rulesDesc) and (c.recap or "") ~= "") and c.recap or ((step.act or c.told) and (c.recap or "") ~= "") and c.recap or cd .. (((c.recap or "") ~= "" and c.recap ~= cd) and (NL .. NL .. c.recap) or ""), col = Color3.fromRGB(205, 145, 255) }; G._storyNote.text = X.once(G, G._storyNote.text); if G._storyNote.text == "" then G._storyNote = nil end end          -- v26: what happens is told in the story, not on the card
					S.addLog("Choice: " .. c.title); S.addLogEntry("You chose:", c.title .. NL .. NL .. (c.recap or "") .. (res ~= "" and NL .. res or "") .. NL .. "Karma " .. math.floor(G.karma or 0) .. "  (" .. core().align(G.karma).name .. ")")
					if c.web then pcall(function() require(RS.XianWeb).take(G, c) end) end          -- v28: the web
					local to = c.leadsTo
					if to and to ~= "__return" and not c.ret and not c.side and not c.web then to = X.forward(G, S.STEPS, step, to) end          -- part 54
					if c.sagaExit then local N = tonumber(G.flags.lifeN) or 0; if N - (tonumber(G.flags.sagaAt) or 0) < 30 then to = "__return" else G.flags.sagaAt = N end end          -- part 54: not every small story turns into a long one straight away
					local joined = c.told and to and S.STEPS[to] and S.STEPS[to].novel and true or false          -- part 74: a written result runs straight on into its chapter; no saga begins in between, and none before the first act is over
					if to and to ~= "__return" and not step.way and not step.opening and not (S.STEPS[to] and S.STEPS[to].way) and not step.arcTitle and not c.ret and not c.major and not step.crossroads and not joined and G.storyFlow.visited and G.storyFlow.visited.crossroads then local arc = X.nextArc(G, to); if arc then to = arc end end
					do local sk = {}          -- v28 part 26: what you walked past here may follow you
						for _, i in ipairs(X.instants(G, step)) do if not prog.inst[i.id or i.title] and not i.mindQuiz and not i.echo and not i.fu and not i.scene then table.insert(sk, i) end end
						if #sk > 0 and not joined and (G.flags.cutN or 9) >= X.CUT and not X.here(step, S.STEPS[to]) then local dok, det = pcall(function() return require(RS.XianScene).skipDetour(G, step, sk, to) end); if dok and det and S.STEPS[det] then to = det; G.flags.cutN = 0 end end
					end
					if to then go(S, to) else pcall(S.saveG); X.render(S) end
				end
				d.act = fn
				if par then S.mkChoice(par, X.speech(tostring((select(2, pcall(function() return require(RS.XianMind).voice(G, c, step) end)) or c.title))), (c.setPath and ((c.setPath == "none" and "Sets your path:  NO PATH" or ("Sets your path:  PATH OF THE " .. c.setPath:upper())) .. NL) or "") .. (d.prep and ("Prepared by: " .. d.prep .. NL) or "") .. (select(2, pcall(function() return require(RS.XianMind).cardLine(G, c) end)) or "") .. (preview(S, G, step, c, ch):gsub("^%s+", "")), c.karma or 0, fn, c.major) end          -- v26: the card no longer says how people react
			end
		end
		if step.crossroads then          -- v19: a crossroads is played on the cinema screen, against the clock
			for _, d in ipairs(cards) do if d.st == "open" then draw(d, nil) end end
			local cok, ce = pcall(function() require(RS.XianCinema).crossCards(S, step, cards) end)
			if not cok then warn("XianCinema: " .. tostring(ce)); for _, d in ipairs(cards) do draw(d, S.choiceCol) end end
			return
		end
		local rest = {}
		for _, d in ipairs(cards) do if head[d] and not free(d) then draw(d, S.choiceCol) elseif not head[d] then table.insert(rest, d) end end
		if #rest > 0 then
			local fk = tostring(step.id)
			local hdr = Instance.new("TextButton"); hdr.Size = UDim2.new(1, 0, 0, 30); hdr.BackgroundColor3 = Color3.fromRGB(36, 28, 52); hdr.BorderSizePixel = 0; hdr.AutoButtonColor = true
			hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 13; hdr.TextColor3 = CA; hdr.TextXAlignment = Enum.TextXAlignment.Left; S.corner(hdr, 6); hdr.Parent = S.choiceCol
			local hp = Instance.new("UIPadding"); hp.PaddingLeft = UDim.new(0, 10); hp.Parent = hdr
			local fold = Instance.new("Frame"); fold.BackgroundTransparency = 1; fold.Size = UDim2.new(1, 0, 0, 0); fold.AutomaticSize = Enum.AutomaticSize.Y; fold.Parent = S.choiceCol
			local fl = Instance.new("UIListLayout"); fl.Padding = UDim.new(0, 6); fl.SortOrder = Enum.SortOrder.LayoutOrder; fl.Parent = fold
			local function upd() hdr.Text = (foldOpen[fk] and "-   " or "+   ") .. ("Other paths (%d)"):format(#rest); fold.Visible = foldOpen[fk] == true end
			for _, d in ipairs(rest) do draw(d, fold) end
			upd(); hdr.MouseButton1Click:Connect(function() foldOpen[fk] = not foldOpen[fk]; upd() end)
		end
		for _, d in ipairs(cards) do if head[d] and free(d) then draw(d, S.choiceCol) end end          -- the way back always sits last
		if G.flags.cineMode and not step.crossroads and X._cineSeen ~= step.id then          -- v28: cinematic mode plays each chapter once, choices over the art
			X._cineSeen = step.id
			local open = {}; for _, d in ipairs(cards) do if d.st == "open" and d.act then table.insert(open, d) end end
			if #open > 0 then local n = #openInst; task.defer(function() pcall(function() require(RS.XianCinema).play(S, step, { pick = { cards = open, inst = n } }) end) end) end
		end
	else S.mkLocked(S.choiceCol, CA, "No decision yet. Act, and one will find you.") end
end
-- v26: "Go to arc" (a testing door open to everyone). Cultivation is not adjusted; dying there resets story and cultivation.
function X.goArc(arc)
	local S = X._S; if not (S and arc and arc.start and S.STEPS[arc.start]) then return false end
	local G = S.G
	G.flags.arcTest = arc.id; G.flags.arcReturn = "ongoing_cultivation"
	G.arcSeen = G.arcSeen or {}; G.arcSeen[arc.id] = true
	X.markJump(G, G.flags.storyStep, arc.start)
	go(S, arc.start, "test")
	return true
end
function X.render(S, keepLoop)
	X._S = S
	render0(S, keepLoop)
	local ok, e = pcall(function() require(RS:WaitForChild("XianLayout")).apply(S, S.G, { loopsEmpty = S._loopsEmptyNow }) end)
	if not ok then warn("XianLayout: " .. tostring(e)) end
end
function X.busy() return running ~= nil or X.asking() end
-- part 41: a finished loop redraws the columns only when the player is not reaching for a choice (a click mid-redraw used to miss)
local lastPress, lastMove = 0, 0
function X.asking() return X._ask ~= nil and lastPress <= X._ask and os.clock() - X._ask < 60 end          -- part 53: any press after it opened answers it or leaves it
do local UIS = game:GetService("UserInputService")
	UIS.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then lastPress = os.clock() end end)
	UIS.InputChanged:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch then lastMove = os.clock() end end)
end
function X.renderSoon(S, stepId, keepRunning)
	local UIS, GS = game:GetService("UserInputService"), game:GetService("GuiService")
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < 8 or X.asking() do
			if (S.G.flags or {}).storyStep ~= stepId then return end          -- the player already moved on: that drew the page
			local over = false
			local col = S.choiceCol
			if col and col.Parent then
				local m = UIS:GetMouseLocation() - GS:GetGuiInset()
				local a, s = col.AbsolutePosition, col.AbsoluteSize
				over = m.X >= a.X and m.X <= a.X + s.X and m.Y >= a.Y and m.Y <= a.Y + s.Y and os.clock() - lastMove < 1          -- reaching, not resting
			end
			if not over and not X.asking() and os.clock() - lastPress > 0.35 and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then break end
			task.wait(0.1)
		end
		if (S.G.flags or {}).storyStep ~= stepId then return end
		X.render(S, keepRunning and running or nil)          -- keep whichever loop is running now, even one started while waiting
	end)
end
-- part 49: a choice's description without the signposts the padders add ("Leads on: ..."), for the story text
function X.plainDesc(d)
	d = tostring(d or "")
	for _, p in ipairs({ "  A person who can change your road%.", "  A strange road, several chapters long%.", "  Leads on: .*$", "  Then on to: .*$", "  Same road as \"[^\"]*\"%.", "  Turns off onto a side road%.", "  You cut past \"[^\"]*\" entirely%.", "  You turn back to the main road%.", "  Risky: about %d+%%%.", "  Costs [^ ]+ stones%.", "%s+Skips .- and rejoins at .*$" }) do d = d:gsub(p, "") end
	return d
end
-- part 49: sealed places. Doors into other storylines (a stranger, a child by the gate) wait under "More paths" here instead of standing in front
X.APART = {}
for w in ("archivists_threshold threshold_between memory_of_the_summoning last_reliquary seam_of_reality throne_of_the_architects third_archive_interior hall_of_unspent_futures hall_of_kept_voices second_archive_interior wardens_memory_deeps vigil_of_stilled_hours sealed_throne_interior sealed_throne_antechamber horizon_of_further_archives echo_sanctum shifting_third_archive first_archive forbidden_sutra_vault convergence_of_archivists"):gmatch("%S+") do X.APART[w] = true end
-- part 49: at a decision that closes roads, every choice that takes one of those roads closes the others too (realm, personality and other added choices used to skip the locks)
local function extra(c) return c.leadsTo and (c.mixed or c.added or c.filler or c.pers or c.realmGen or c.realmHard) and true or false end
function X.shareLocks(STEPS)
	local n = 0
	for _, s in pairs(STEPS) do
		if type(s) == "table" and type(s.choices) == "table" then
			local road, k = {}, 0
			for _, c in ipairs(s.choices) do if c.major and c.lockFlag and c.leadsTo and not extra(c) and not road[c.leadsTo] then road[c.leadsTo] = c; k += 1 end end
			if k >= 2 then for i = #s.choices, 1, -1 do local c = s.choices[i]; if extra(c) and road[c.leadsTo] then table.remove(s.choices, i) end end end          -- "Take notes" must never decide the story
			if k >= 1 then for _, c in ipairs(s.choices) do
				local o = c.leadsTo and road[c.leadsTo]
				if o and c ~= o and not c.lockFlag then
					c.lockFlag, c.locksOut, c.major = o.lockFlag, o.locksOut, true
					if not c.flag then c.flag = o.flag elseif o.flag and c.flag ~= o.flag then c.fx = table.clone(c.fx or {}); if not c.fx.flag then c.fx.flag = o.flag end end
					local mine, theirs = c.gate, o.gate
					if theirs then c.gate = mine and function(G) return mine(G) and theirs(G) end or theirs end
					n += 1
				end
			end end
		end
	end
	return n
end
function X.install(STEPS)
	X.arcs = require(RS:WaitForChild("XianArcs"))
	for _, m in ipairs(RS:GetChildren()) do
		if m:IsA("ModuleScript") and m.Name:match("^XianArcs%d+$") and not X.arcs.merged then
			local ok, a = pcall(require, m)
			if ok then for id, s in pairs(a.STEPS) do X.arcs.STEPS[id] = s end; for _, x in ipairs(a.list) do table.insert(X.arcs.list, x) end; X.arcs.echoes = X.arcs.echoes or {}; for _, e in ipairs(a.echoes or {}) do table.insert(X.arcs.echoes, e) end
			else warn("XianStoryX: " .. m.Name .. ": " .. tostring(a)) end
		end
	end
	X.arcs.merged = true; X.STEPS = STEPS
	pcall(function() require(RS.XianProse).plain(STEPS) end)
	for id, s in pairs(X.arcs.STEPS) do STEPS[id] = s end
	do local rok, re = pcall(function() require(RS:WaitForChild("XianRoads", 10)).install(STEPS) end); if not rok then warn("XianRoads: " .. tostring(re)) end end          -- part 49: written choices and hub text
	local ok, e = pcall(function() require(RS:WaitForChild("XianBridges")).install(STEPS) end); if not ok then warn("XianBridges: " .. tostring(e)) end
	do local sok, se = pcall(function() require(RS:WaitForChild("XianScene", 10)).install(STEPS) end); if not sok then warn("XianScene: " .. tostring(se)) end end          -- v28 part 26: detours
	do local aok, ae = pcall(function() require(RS:WaitForChild("XianArrivals", 10)).install(STEPS) end); if not aok then warn("XianArrivals: " .. tostring(ae)) end end          -- v28 part 27: arrivals
	do local lok, le = pcall(function() require(RS:WaitForChild("XianSoul", 10)).install(STEPS) end); if not lok then warn("XianSoul: " .. tostring(le)) end end          -- v28 part 29: personality choices, nemeses, love, wounds, heavens, wandering
	local ok2, e2 = pcall(function() require(RS:WaitForChild("XianExpand")).install(STEPS, X.arcs) end); if not ok2 then warn("XianExpand: " .. tostring(e2)) end
	local ok3, e3 = pcall(function() require(RS:WaitForChild("XianMenace")).install(STEPS) end); if not ok3 then warn("XianMenace: " .. tostring(e3)) end          -- v18
	local ok4, e4 = pcall(function() require(RS:WaitForChild("XianCross")).install(STEPS, X.arcs) end); if not ok4 then warn("XianCross: " .. tostring(e4)) end          -- v19: crossroads and fate roads
	local ok5, e5 = pcall(function() require(RS:WaitForChild("XianOrigins")).install(STEPS) end); if not ok5 then warn("XianOrigins: " .. tostring(e5)) end          -- v20: five beginnings, many true endings
	local ok7, e7 = pcall(function() require(RS:WaitForChild("XianMix")).install(STEPS) end); if not ok7 then warn("XianMix: " .. tostring(e7)) end          -- v23: good, neutral and dark choices in every chapter
	local ok6, e6 = pcall(function() require(RS:WaitForChild("XianPower")).install(STEPS) end); if not ok6 then warn("XianPower: " .. tostring(e6)) end          -- v22: cultivation shapes the story
	local ok8, e8 = pcall(function() return require(RS:WaitForChild("XianFate")).install(STEPS, X.arcs) end); if not ok8 then warn("XianFate: " .. tostring(e8)) end          -- v27: HARD, kills as fights, sects, bodies, the web
	do local bok, be = pcall(function() return require(RS:WaitForChild("XianBodies", 10)).install(STEPS, X.arcs) end); if not bok then warn("XianBodies: " .. tostring(be)) end end          -- part 44: 25 bodies, 75 arcs, the world-child's move
	do local rok, re = pcall(function() return require(RS.XianRealms).installGeneral(STEPS) end); if not rok then warn("XianRealms.general: " .. tostring(re)) end end          -- part 44: realm choices on the main road
	local ok9, e9 = pcall(function() return require(RS:WaitForChild("XianWeb")).install(STEPS, X.arcs) end); if not ok9 then warn("XianWeb: " .. tostring(e9)) end          -- v28: every arc crosses two others
	local ok10, e10 = pcall(function() return require(RS.XianWeb).widen(STEPS) end); if not ok10 then warn("XianWeb.widen: " .. tostring(e10)) end          -- v28: three ways on, everywhere
	pcall(X.shareLocks, STEPS)
	local beats = RS:GetChildren(); do local function n(m) return tonumber(m.Name:match("^XianBeats(%d+)$")) or 0 end; local at = {}; for i, m in ipairs(beats) do at[m] = i end; table.sort(beats, function(a, b) local x, y = n(a), n(b); if x ~= y then return x < y end; return at[a] < at[b] end) end          -- part 61: the newest telling is the one that stands
	for _, m in ipairs(beats) do          -- v28 part 15: the story beats rewritten at novel length (XianBeats1, 2, ...: chapter id -> text)
		if m:IsA("ModuleScript") and m.Name:match("^XianBeats%d+$") then
			local okB, B = pcall(require, m)
			if okB and type(B) == "table" then for id, l in pairs(type(B._again) == "table" and B._again or {}) do if STEPS[id] then STEPS[id].again = l end end; for id, t in pairs(B) do local s = STEPS[id]; if s and type(t) == "string" then s.logText = t; s.novel = true
					if type(B._recaps) == "table" then for _, c in ipairs(s.choices or {}) do if type(c) == "table" and c.flag and not c.filler and B._recaps[c.flag] then c.recap, c.told = B._recaps[c.flag], true end end end end end          -- part 65: and what each choice led to
				for id, l in pairs(type(B._to) == "table" and B._to or {}) do for sid, s in pairs(STEPS) do if sid == id or sid:sub(1, #id + 4) == id .. "_way" then for _, c in ipairs(s.choices or {}) do if l[c.leadsTo] and STEPS[l[c.leadsTo]] then c.leadsTo = l[c.leadsTo] end end end end end          -- part 72: a road that used to go back on itself (and the side tracks that rejoin it)
				for id, l in pairs(type(B._came) == "table" and B._came or {}) do local cs = {}; for _, c in ipairs(STEPS[id] and STEPS[id].choices or {}) do cs[#cs + 1] = c end; if STEPS[id] and type(STEPS[id].wait) == "table" then cs[#cs + 1] = STEPS[id].wait end; for _, c in ipairs(cs) do for _, w in ipairs(l) do if type(c.title) == "string" and not c.filler and c.title:find(w[1], 1, true) then c.recap, c.told = w[2], true; if w[3] then c.title = w[3] end; if w[4] and STEPS[w[4]] then c.leadsTo = w[4] end; break end end end end
				for _, loc in ipairs(type(B._bareAt) == "table" and B._bareAt or {}) do for _, s in pairs(STEPS) do if type(s) == "table" and s.location == loc then s.noPlace = true end end end          -- part 72: a place that tells itself
				for id, l in pairs(type(B._how) == "table" and B._how or {}) do if STEPS[id] then STEPS[id].howOwn = l end end          -- part 75: how you walk on from this one chapter
				for id, l in pairs(type(B._at) == "table" and B._at or {}) do if STEPS[id] then STEPS[id].location = l end end          -- part 72: where a chapter is really told
				for id, l in pairs(type(B._drop) == "table" and B._drop or {}) do local s = STEPS[id]; if s and type(s.choices) == "table" then local keep = {}; for _, c in ipairs(s.choices) do local out = false; for _, w in ipairs(l) do if tostring(c.title):find(w, 1, true) then out = true end end; if not out then table.insert(keep, c) end end; if #keep > 0 then s.choices = keep end end end          -- part 72: a choice that has no business in this place
				for _, id in ipairs(type(B._bare) == "table" and B._bare or {}) do if STEPS[id] then STEPS[id].noPlace = true end end          -- part 72: a chapter that is not an ordinary day in town          -- part 72: and what each choice led to, by its title
			else warn("XianStoryX: " .. m.Name .. ": " .. tostring(B)) end
		end
	end
	do local rok, re = pcall(function() return require(RS:WaitForChild("XianRed", 10)).install(STEPS) end); if not rok then warn("XianRed: " .. tostring(re)) end end          -- part 57: the Red Lantern, told in full
	do local sok, se = pcall(function() return require(RS:WaitForChild("XianSense", 10)).sweep(STEPS) end); if not sok then warn("XianSense: " .. tostring(se)) end end          -- part 57: choices that don't belong in the scene go
	do local wok, we = pcall(function() return require(RS:WaitForChild("XianWill", 10)).install(STEPS) end); if not wok then warn("XianWill: " .. tostring(we)) end end          -- v28 part 46: 20 Will storylines (written, so nothing pads them)
	do local dok, de = pcall(function() return require(RS:WaitForChild("XianDeep", 10)).install(STEPS) end); if not dok then warn("XianDeep: " .. tostring(de)) end end          -- v28 part 30: short arcs grow sagas (last, so no padder touches them)
	do local ook, oe = pcall(function() return require(RS:WaitForChild("XianOpening", 10)).install(STEPS) end); if not ook then warn("XianOpening: " .. tostring(oe)) end end          -- part 57: the drop, the landing, the way there
	do local dok, de = pcall(function() return require(RS:WaitForChild("XianDays", 10)).install(STEPS) end); if not dok then warn("XianDays: " .. tostring(de)) end end          -- part 61: the first days, stories on the road, what a mortal can't do
	do local pok, pe = pcall(function() return require(RS:WaitForChild("XianPast", 10)).install(STEPS) end); if not pok then warn("XianPast: " .. tostring(pe)) end end          -- part 76: past lives, and the end of the world
	do local tok, te = pcall(function() return require(RS:WaitForChild("XianThreads", 10)).install(STEPS) end); if not tok then warn("XianThreads: " .. tostring(te)) end end          -- part 75: nights on the road, keepsakes, daily life
	do local ook, oe = pcall(function() return require(RS:WaitForChild("XianOaths", 10)).install(STEPS) end); if not ook then warn("XianOaths: " .. tostring(oe)) end end          -- part 63: easy power, and your word
	do local gok, ge = pcall(function() return require(RS:WaitForChild("XianGates", 10)).install(STEPS) end); if not gok then warn("XianGates: " .. tostring(ge)) end end          -- part 56
	do local eok, ee = pcall(function() return require(RS:WaitForChild("XianExpand", 10)).sweep(STEPS) end); if not eok then warn("XianExpand.sweep: " .. tostring(ee)) end end          -- part 61
	do local nok, ne = pcall(function() return require(RS:WaitForChild("XianEnds", 10)).install(STEPS) end); if not nok then warn("XianEnds: " .. tostring(ne)) end end          -- part 70: every ending is the last chapter of its own telling
end
return X
