-- XianChronicle v1 (2026-12-16): the Chronicle tab. Everything the world remembers about this life, read from G.world:
-- the three menaces, your reputation, the people you met (the dead, friends, enemies, debts), what you did, and the choices
-- that will come back. Nothing here changes the game; it shows the memory so players can see that it matters.
local RS = game:GetService("ReplicatedStorage")
local P = require(RS:WaitForChild("XianPanels"))
local K = P.kit
local mk, card, text, row, bar, wipe = K.mk, K.card, K.text, K.row, K.bar, K.wipe
local U, C3 = UDim2.new, Color3.fromRGB
local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
local GOLD, GREEN, RED, DIM, INK, GREY = C3(255, 205, 90), C3(110, 230, 150), C3(235, 95, 90), C3(150, 142, 170), C3(232, 226, 242), C3(86, 80, 104)
local Ch = {}

local function kv(par, a, b, col)
	local r = row(par, 20)
	text(r, a, 13, DIM, REG, { Size = U(0.6, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
	text(r, b, 13, col or INK, BOLD, { Size = U(0.4, 0, 1, 0), Position = U(0.6, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
end
local function section(p, title, sub) text(p, title, 16, INK, BOLD); if sub then text(p, sub, 12, DIM) end end

function Ch.draw(ctx, p)
	local G = ctx.G
	wipe(p)
	text(p, "Chronicle", 22, INK, BOLD)
	text(p, "What the world remembers about this life. Everyone here can come back.", 13, DIM)
	local Gen, Men = require(RS:WaitForChild("XianGen")), require(RS:WaitForChild("XianMenace"))
	local w = Gen.world(G)
	-- the menaces
	local m = Men.state(G)
	section(p, "Menaces", "They build up from how you live. At 10, one breaks loose and takes over your next chapter.")
	for _, k in ipairs(Men.ORDER) do
		local kind = Men.KINDS[k]
		local v = m[k] or 0
		local c = card(p, v >= 7 and kind.col or nil, 10)
		kv(c, kind.name, ("%d / %d"):format(math.floor(v), Men.MAX), v >= 7 and kind.col or INK)
		bar(c, kind.col, 7).Size = U(v / Men.MAX, 0, 1, 0)
		text(c, kind.grows .. "  " .. kind.falls, 12, DIM)
		local n = m.n[k] or 0
		if n > 0 or m.bound[k] then text(c, (n > 0 and ("Broke loose %d time%s."):format(n, n > 1 and "s" or "") or "") .. (m.bound[k] and "  You let it in. It feeds slower now, because it is you." or ""), 12, kind.col) end
	end
	-- reputation
	local rp = w.rep or {}
	section(p, "Reputation", "Rises with what you do on the unwritten road, and fades with time.")
	local rc = card(p, nil, 10)
	kv(rc, "Honour", tostring(math.floor(rp.honour or 0)), GREEN); kv(rc, "Infamy", tostring(math.floor(rp.infamy or 0)), RED); kv(rc, "Fear", tostring(math.floor(rp.fear or 0)), C3(255, 150, 60))
	if w.follower and w.people[w.follower] then kv(rc, "Walking with you", w.people[w.follower].name, GOLD) end
	-- people
	local dead, friends, foes, debts, others = {}, {}, {}, {}, 0
	for _, pp in pairs(w.people or {}) do
		if pp.alive == false then table.insert(dead, pp)
		elseif (pp.att or 0) >= 3 then table.insert(friends, pp)
		elseif (pp.att or 0) <= -3 then table.insert(foes, pp)
		else others += 1 end
		if pp.alive ~= false and (pp.owes or 0) ~= 0 then table.insert(debts, pp) end
	end
	local function byName(a, b) return tostring(a.name) < tostring(b.name) end
	for _, l in ipairs({ dead, friends, foes, debts }) do table.sort(l, byName) end
	local known = #friends + #foes + #dead + #debts
	section(p, "People", (known + others > 0) and (("%d %s you. %d other%s passed through your life without much of a mark."):format(known, known == 1 and "person remembers" or "people remember", others, others == 1 and "" or "s")) or nil)
	local function list(title, l, col, line)
		if #l == 0 then return end
		local c = card(p, col, 10)
		text(c, title .. "   (" .. #l .. ")", 13, col, BOLD)
		for _, pp in ipairs(l) do text(c, line(pp), 12, INK) end
	end
	list("The dead", dead, RED, function(pp) return pp.name .. ", " .. Gen.label(pp.kind) .. (pp.where and (", " .. pp.where) or "") end)
	list("Friends", friends, GREEN, function(pp) return pp.name .. ", " .. Gen.label(pp.kind) end)
	list("Enemies", foes, C3(255, 150, 60), function(pp) return pp.name .. ", " .. Gen.label(pp.kind) end)
	list("Debts", debts, GOLD, function(pp) return pp.name .. ((pp.owes or 0) > 0 and " owes you" or " is owed by you") end)
	if #dead + #friends + #foes + #debts == 0 then text(card(p, nil, 10), "Nobody yet. Step off the road (the Unwritten Road door in some chapters) and the world starts keeping count.", 12, DIM) end
	local th = #(w.threads or {})
	if th > 0 then text(card(p, C3(205, 145, 255), 10), ("%d consequence%s %s on the way. You will not know which until it arrives."):format(th, th > 1 and "s" or "", th > 1 and "are" or "is"), 12, C3(205, 145, 255)) end
	-- deeds
	if #(w.facts or {}) > 0 then
		section(p, "What you did", "Newest first.")
		local c = card(p, nil, 10)
		for _, f in ipairs(w.facts) do text(c, f, 12, INK) end
	end
	-- choices the world will bring back
	local why = {}
	for _, t in pairs(type(w.why) == "table" and w.why or {}) do table.insert(why, t) end
	table.sort(why)
	if #why > 0 then
		section(p, "Choices that will come back", "Chapters later in this life can remember these.")
		local c = card(p, GOLD, 10)
		for _, t in ipairs(why) do text(c, t, 12, INK) end
	end
end

function Ch.build(ctx)
	local p = ctx.tabPanels.chronicle or require(RS:WaitForChild("XianHome")).page(ctx, "chronicle")
	local function go() local ok, e = pcall(Ch.draw, ctx, p); if not ok then warn("XianChronicle: " .. tostring(e)) end end
	P.rebuild.chronicle = go
	p:GetPropertyChangedSignal("Visible"):Connect(function() if p.Visible then go() end end)
end
return Ch
