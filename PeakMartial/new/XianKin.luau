-- XianKin (v28 part 81): the beast path is not only a wolf. You fall, and find out what you are: mostly a wolf cub (bt_, as before), and more and more rarely
-- the fox who reads the wishes (fo_), the white tiger of the gate (tg_), the ember bird (ph_) or a small dragon (dr_). It's never a choice.
-- Each has its own place, people, weapon page (arm_), breathing page (lrn_), roads out into the world and endings. The words are in XianKinA and XianKinB; the pages an element is found on are below.
-- Saved: G.flags.kin = "dr" / "ph" / "tg" / "fo". Nothing there, or "bt", means the wolf, so every older beast life goes on as it was.
-- Installed after XianDays and before XianPast (the padders have been by then).
local RS = game:GetService("ReplicatedStorage")
local M = { K = {}, ORDER = { "bt", "fo", "tg", "ph", "dr" } }
for _, n in ipairs({ "XianKinA", "XianKinB" }) do for k, v in pairs(require(RS:WaitForChild(n, 10))) do M.K[k] = v end end
function M.of(G)          -- nil for a wolf, and for everybody who isn't a beast
	if type(G) ~= "table" or G.path ~= "beast" or G.hybridPath then return nil end
	local k = type(G.flags) == "table" and G.flags.kin; return M.K[k or ""] and k or nil
end
function M.id(id) local k = tostring(id):match("^(%a%a)_"); return M.K[k or ""] and k or nil end          -- whose chapter is this

-- which of them you turn out to be. Nobody asks you, and nobody shows you a chance: it's how you were made. It's the same however often you leave and come back,
-- and only another life (reincarnation, or nirvana) makes it something else. The rarer it is, the further along it is born and the faster it grows (Core.grown).
M.WOLF = { rarity = "Common", weight = 45, head = 0, pace = 1 }
function M.born(G, who)
	local seed = tostring(who or 0) .. ":" .. tostring(tonumber(G.reincarnations) or 0) .. ":" .. tostring(tonumber(G.nirvanas) or 0) .. ":beast"
	local h = 7; for _ = 1, 3 do for ch in seed:gmatch(".") do h = (h * 131 + ch:byte()) % 1000003 end end
	local at, all = 0, 0
	for _, k in ipairs(M.ORDER) do all += (M.K[k] or M.WOLF).weight end
	local x = h % 100000 / 100000 * all
	for _, k in ipairs(M.ORDER) do at += (M.K[k] or M.WOLF).weight; if x < at then return k end end
	return "bt"
end
function M.stats(G) local k = M.of(G); return k and M.K[k] or M.WOLF end

-- what you are, for anything that isn't a wolf. {title is the element's own}
M.ELM = {
fire = [[It's dark when you look. It's always dark, to start with.

Then there's a red dot, right down at the bottom of you, like the end of a stick that's been in the stove. You lean in to see it better, and it leans up to see you. It's quick. It's got no manners at all. It runs up the inside of your back, and out along every bit of you that's got an edge, and there you are, all drawn round in gold, with the shadows jumping.

It's fire. It doesn't burn. It only wants to know what there is to do here, and whether it can start now.]],
water = [[You look, and somebody's looking back. It takes you a moment to see that it's you, and that you can see right through.

There's a tide in there. You'd never noticed it. It comes in when you breathe in, and it goes out when you breathe out, and it's been doing it the whole of your life, very patiently, without once being asked. You put yourself down into it. It's cold, and then it's exactly as warm as you are.

So it's water. It isn't in any hurry. It's never yet met a thing that it couldn't get round.]],
wood = [[There's nothing. There's only earth, and quiet. You're going to have to tell them that there's nothing.

Then something tickles. It's a very small green thing, bent over like somebody coming in at a low door; and it gets its head up, and unfolds one leaf, and then it unfolds another. It's growing out of the last thing that you'd thought was finished. You can feel it all the way along you, putting down its feet.

It's wood. When you look up there's moss on the stone where you were leaning, and there hadn't been, and a bird's come down to see if you're a tree.]],
metal = [[It's a sound, before it's anything. It's one note, as thin as a wire, and as clear.

You go towards it. It's bright in there. It's all planes and edges, like frost, and in the middle there's a single straight line that's never once been bent, and you know it. It's whatever it was that got you out of bed on the bad days. You'd thought that it was only stubbornness.

It's metal. You breathe out, and every pot and nail and buckle for a hundred yards sings the same note back to you, very softly, and stops.]],
earth = [[You go down, and you go on going down, and it's a good while before you see that you're not falling. You're only very deep.

It's quiet. There are roots, and old rivers. There are things that were put away here for safety, and forgotten, and are still safe. You find that you know where they all are. It's got the feel of a big kind hand, held out flat, and you've been standing on it since the day that you came.

It's earth. You sit down in the middle of yourself, and nothing shakes. You don't think that anything's ever going to have to again.]],
wind = [[You can't get hold of it. Every time you look at it, it's just gone round the corner.

There's a smell of somewhere else. There's rain in it, and bread, and a place where nobody's ever been unhappy yet. You stop trying to catch it, and it comes back at once, to find out why. It goes in under you. It gives you a sort of a hitch, as you'd get a child up on your shoulders; and you look down, and there's a gap between you and your shadow.

It's wind. You're only up there for about as long as a breath. It's the first time since the White Room that you've been in the air and not minded.]],
lightning = [[Nothing happens. You wait. Nothing goes on happening, more and more, until you can hardly bear it.

Then it's white. It's over. You're sitting just where you were, and everything that you've got is standing on end, and there's a smell like a struck match. You think about moving your head, and find that you moved it a moment ago. You can feel it, going round and round in there, thin and blue and laughing, looking for a place to be that isn't here.

It's lightning. You'll have to learn to think slower than you go. You try it out, on a stone, over there; and there's the stone; and that's you, sitting on it, a bit surprised.]],
}
M.DO = { { "Show whoever's nearest", "They look. They don't say anything clever. They say, \"Oh,\" and they move up, and after a time there are the two of you looking at it, and that turns out to be the best part." }, { "Keep still, and get to know it", "You don't ask it to do anything. It goes round once or twice, like something that's come in out of the weather, and then it settles down against you. When you get up again it gets up as well." }, { "Try it out on something small", "It's a pebble. Nobody's ever going to miss the pebble. You're quite glad, afterwards, that you hadn't picked anything with a door." } }

-- installing
local NL = "\n\n"
local function tuple(id, i, c, base) return { title = c[1], desc = "", recap = c[2], told = true, rulesDesc = true, leadsTo = c[3], karma = c[4] or 0, fx = c[5], flag = (base or id) .. "_" .. i } end
local function put(STEPS, id, title, loc, text, choices, more)
	local s = { id = id, title = title, branchName = title, logTitle = title, location = loc, desc = "", logText = text, choices = choices,
		bespoke = true, tenDone = true, onlyWritten = true, noInstants = true, noLoops = true, loops = {}, noPlace = true, ownRoads = true, novel = true }
	for k, v in pairs(more or {}) do s[k] = v end
	STEPS[id] = s; return s
end
local function ends(id) return { tuple(id, 1, { "", "", "og_after" }, "ending"), tuple(id, 2, { "", "", "og_after" }, "ending") } end          -- XianEnds writes them
function M.install(STEPS)
	local n = 0
	local ok, Op = pcall(function() return require(RS:WaitForChild("XianOpening", 10)) end); if not ok then return 0 end
	local Say = require(RS:WaitForChild("XianWillS", 10)).SAY
	-- the landing: whatever you are, you find out by falling
	local land = STEPS.op_land; if land then local r = land.route; land.route = function(G)
		local to = r and r(G); if to ~= "op_land_bt" or not G or G.hybridPath or type(G.flags) ~= "table" then return to end
		if G.flags.kin ~= "bt" and not M.K[G.flags.kin or ""] then local lp = game:GetService("Players").LocalPlayer; G.flags.kin = M.born(G, lp and lp.UserId) end
		return "op_land_" .. G.flags.kin
	end end
	for k, v in pairs(M.K) do
		local c = {}; for i, x in ipairs(v.land[4]) do c[i] = tuple("op_land_" .. k, i, x) end
		put(STEPS, "op_land_" .. k, v.land[1], v.land[2], v.pull .. NL .. v.land[3], c, { opening = true })
		Say["op_land_" .. k] = v.land.will; n += 1
		for i, p in ipairs(v.ch) do
			local cs = {}; for j, x in ipairs(p[5]) do cs[j] = tuple(p[1], j, x) end
			local s = put(STEPS, p[1], p[2], p[3], p[4], cs, { origin = "beast", saga = v.name, sagaStart = i == 1 or nil })
			if p.wait then s.wait = { title = p.wait[1], desc = "", recap = p.wait[2], told = true, rulesDesc = true, leadsTo = p.wait[3], karma = 0, flag = p[1] .. "_w" } end
			if i == 1 and v.ask then s._talk = true; s.instants = { Op.ask("tk_" .. p[1], v.ask) } end
			Say[p[1]] = p.will; n += 1
		end
		for id, e in pairs(v.ends) do put(STEPS, id, e[1], e[2], e.text, ends(id), { origin = "beast", saga = v.name, ending = e[1], loopCount = 1, gateLoops = 0 }); n += 1 end
		Op.WHO[k] = v.who
	end
	Op.ways(STEPS)          -- nobody walks to a place they've never heard of
	return n
end
function M.shape(G) local k = M.of(G); return k and M.K[k].shape or nil end

-- when the weapon page, and the one about breathing, belong in the middle of one of these lives. Once the river's back, or the armies are at the gate, it isn't the time
M.LATE = { dr = { "dr_flood", "dr_dig", "dr_pearl" }, ph = { "ph_winter", "ph_moult" }, tg = { "tg_gate" }, fo = { "fo_night" } }
function M.root(G, a, b)          -- "arm", "lrn", or nothing
	local k = M.of(G); if not k or M.id(a.id) ~= k then return nil end
	local h = M.K[k].home
	if a.id == k .. "_wake" or tostring(b.id):match("^%a%a_p_") or a.location ~= h and b.location ~= h then return nil end
	local v = G.storyFlow and G.storyFlow.visited or {}
	for _, id in ipairs(M.LATE[k]) do if v[id] or a.id == id or b.id == id then return nil end end
	return k
end
return M
