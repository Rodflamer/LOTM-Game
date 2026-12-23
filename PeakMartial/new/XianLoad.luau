-- XianLoad (v28 part 63): training weights. You wear them while you cultivate: your Qi comes in slower, and your Will grows with the presses.
-- Rules only (XianVowPage draws the page). Saved in G.flags.load = { k, day, got, n, all }: what you wear, today's Will from it, presses towards the next point, Will ever
local RS = game:GetService("ReplicatedStorage")
local L = {}
-- qi = what your cultivation is multiplied by; every = presses for one Will; cap = the most Will in a day; need = Endurance
L.LIST = {
	{ id = "sand", name = "Sand wraps", what = "Two strips of canvas, sewn into pockets. They leak.", qi = 0.9, every = 40, cap = 2, need = 1 },
	{ id = "iron", name = "Iron cuffs", what = "They were made for a prisoner. He kept them on afterwards, it's said, for his health.", qi = 0.8, every = 35, cap = 4, need = 5 },
	{ id = "stone", name = "A stone vest", what = "Black river stone, one plate in front and one behind. You find out how often you bend down.", qi = 0.7, every = 30, cap = 6, need = 12 },
	{ id = "star", name = "Fallen-star chains", what = "Nine links. The smith carried them to the counter one at a time.", qi = 0.55, every = 25, cap = 9, need = 25 },
}
L.BY = {}; for _, x in ipairs(L.LIST) do L.BY[x.id] = x end
local SAY = { "Your arms have stopped complaining. They've only gone quiet.", "You'd forgotten that you had them on. Then you stood up.", "One more. It wasn't any lighter than the last.", "It'd be so easy to take them off. That's most of the exercise." }

function L.today() return math.floor(os.time() / 86400) end
function L.get(G)
	G.flags = type(G.flags) == "table" and G.flags or {}
	if type(G.flags.load) ~= "table" then G.flags.load = {} end
	local s = G.flags.load
	for _, k in ipairs({ "got", "n", "all" }) do s[k] = tonumber(s[k]) or 0 end
	s.day = tonumber(s.day) or -9
	if s.k and not L.BY[s.k] then s.k = nil end
	if s.day ~= L.today() then s.day, s.got = L.today(), 0 end
	return s
end
function L.endurance(G) return math.floor(tonumber(G.body and G.body.endurance) or 1) end
function L.can(G, x) return L.endurance(G) >= x.need end
function L.worn(G) local f = G.flags; local s = type(f) == "table" and f.load; return type(s) == "table" and L.BY[s.k] or nil end          -- reads only: the Qi speed asks this all the time
function L.mult(G) local x = L.worn(G); return x and x.qi or 1 end
function L.wear(G, id)          -- nil takes them off
	local s = L.get(G); if id and (not L.BY[id] or not L.can(G, L.BY[id])) then return false end
	if s.k ~= id then s.n = 0 end          -- what you'd half earned stays with the old ones
	s.k = id; return true
end
function L.press(G)          -- one breath of cultivation with them on
	local x = L.worn(G); if not x then return 0 end
	local s = L.get(G); if s.got >= x.cap then return 0 end          -- one count for the day, whichever you wear, so changing them doesn't start it again
	s.n += 1; if s.n < x.every then return 0 end
	s.n = 0; s.got += 1; s.all += 1
	local ok, e = pcall(function() require(RS.XianWill).grow(G, nil, 1, nil) end); if not ok then warn("XianLoad: " .. tostring(e)) end
	pcall(function() local P = require(RS.XianPanels); P.toast(("Will +1.  %s"):format(s.got >= x.cap and "That's all that " .. x.name:lower():gsub("^a ", "the ") .. " can teach you today." or SAY[s.all % #SAY + 1]), Color3.fromRGB(126, 226, 178)) end)
	return 1
end
return L
