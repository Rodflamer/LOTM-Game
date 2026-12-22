-- XianWounds (v28 part 54): Quests > Old wounds. Every trauma you carry waits here to be fought.
-- The one who hurt you is remembered as stronger than they were: fear adds 10 to 35 percent, and each time you go back it adds less.
-- About one in five turns out smaller than you remembered. Winning closes the wound for good.
local RS = game:GetService("ReplicatedStorage")
local W = {}
local function F(G) G.flags = type(G.flags) == "table" and G.flags or {}; return G.flags end
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end; return h end
-- a wound nobody in particular gave you still has a shape: { who you fight, what it is like to go back, what is said when it is over }
W.SHAPE = {
	fire = { "The House on Fire", "You sit down in front of a candle, and look at it until it isn't a candle any more.", "It goes out. Your hands are perfectly steady. You light it again yourself, to see by." },
	blood = { "The One You Killed", "You wash your hands, and look up, and they are standing on the other bank. They have been waiting for you to look up.", "\"All right,\" they say. It isn't forgiveness. They sit down beside you, and after a while there is only the river." },
	cage = { "The Keeper of the Keys", "You shut the door behind you, on purpose, and listen to the lock.", "The door was never locked. You leave it standing open anyway." },
	defeat = { "The One Who Beat You", "You lie down in the dirt again, just as you were, and look up at who is standing over you.", "This time you are the one who holds out a hand. After a moment, it is taken." },
	loss = { "The One Who Walked Away", "You set two cups on the table, and pour both.", "You drink yours. The other one goes cold, and you let it. Then you wash them both, and put one back on the shelf." },
	heaven = { "The Bolt With Your Name on It", "You climb the highest hill you can find, in the worst weather you can find, and you stand up straight.", "The storm goes over. It was only ever weather. You are soaked to the skin, and laughing." },
	dark = { "What Was in the Dark", "Twenty steps of tunnel. You put out the lamp before you go in.", "It was you, breathing. It was only ever you, breathing. You walk out the far side with your hands in your sleeves." },
}
function W.list(G)
	local t, out = F(G).trauma, {}
	if type(t) ~= "table" then return out end
	for k, v in pairs(t) do if W.SHAPE[k] and type(v) == "table" then table.insert(out, k) end end
	table.sort(out); return out
end
-- who waits for you there: name, and how strong against you (1 = your equal)
function W.foe(G, kind)
	local v = type(F(G).trauma) == "table" and F(G).trauma[kind] or {}
	local S = W.SHAPE[kind]
	local name = v.foe or (kind == "blood" and tostring(v.why or ""):match("[Yy]ou killed (.-),")) or S[1]
	local me = G.majorRealm or 0
	local r = tonumber(v.realm) or me
	local real = math.clamp(1 + 0.4 * (r - me), 0.9, 2.2)          -- however far you have climbed, it is never nothing
	local h = hash(tostring(name) .. kind .. tostring(v.why))
	local small = h % 5 == 0
	local fear = small and 0.85 or (1.1 + (h // 5 % 26) / 100)
	if not small then fear = math.max(1, fear - 0.05 * (tonumber(v.tries) or 0)) end
	return { name = name, realm = r, fear = fear, small = small, diff = real * fear }
end
function W.ready(G, kind) local v = F(G).trauma and F(G).trauma[kind]; return type(v) == "table" and (os.time() - (tonumber(v.lastTry) or 0)) >= 60 end
-- it is over: the wound closes, your Will grows, your mind is lighter
function W.win(G, kind, S)
	local foe = W.foe(G, kind)
	local f = F(G)
	require(RS:WaitForChild("XianSoul")).heal(G, kind)
	f.woundsOver = type(f.woundsOver) == "table" and f.woundsOver or {}
	f.woundsOver[kind] = foe.name
	f.mindStrain = math.max(0, (tonumber(f.mindStrain) or 0) - 20)
	G.insight = math.clamp((tonumber(G.insight) or 0) + 10, 0, tonumber(G.insightMax) or 50)
	pcall(function() require(RS:WaitForChild("XianWill")).grow(G, S, 4, "You went back, and won.") end)
	return foe
end
-- opens the fight; after(won) is optional
function W.fight(S, kind, after)
	local G = S.G
	local cx = require(RS:WaitForChild("XianShared")).ctx
	if not cx or not cx.tabPanels or not W.SHAPE[kind] then return false end
	local ok, err = pcall(function()
		local P, Core, B, XC = require(RS.XianPanels), require(RS.XianCore), require(RS.XianBattle), require(RS.XianCombat)
		local foe = W.foe(G, kind)
		local v = F(G).trauma and F(G).trauma[kind]; if type(v) == "table" then v.lastTry = os.time() end
		local atk = math.max(5, XC.getPlayerAtk(G))
		local hp = math.floor(atk * 6 * foe.diff)
		local npc = { name = foe.name, maxHp = hp, currentHp = hp, atk = math.max(1, math.floor((G.hpMax or 50) * 0.11 * foe.diff)) }
		B.open(cx, P, Core, { mission = true, id = "old_wound", name = "Old wound:  " .. foe.name .. (foe.small and "  (smaller than you remember)" or "  (as strong as you are afraid of)"),
			onWin = function()
				W.win(G, kind, S)
				pcall(function() S.addLog("The wound closes: " .. foe.name .. ". " .. W.SHAPE[kind][3]) end)
				pcall(S.saveG)
				task.defer(function() if P.rebuild.wounds then pcall(P.rebuild.wounds) end; if after then after(true) end end)
				return { W.SHAPE[kind][3], "The wound is closed. Your Will grows, your Strain eases, +10 Insight." }
			end,
			onLose = function()
				local w = F(G).trauma and F(G).trauma[kind]; if type(w) == "table" then w.tries = (tonumber(w.tries) or 0) + 1 end
				pcall(function() S.addLog("You went back to " .. foe.name .. ", and it was too much. You know a little more about it now. Next time it will frighten you less.") end)
				pcall(S.saveG)
				task.defer(function() if P.rebuild.wounds then pcall(P.rebuild.wounds) end end)
			end }, npc)
	end)
	if not ok then warn("XianWounds: " .. tostring(err)) end
	return ok
end
-- ═════════════════════════════════ the page
function W.build(ctx, Shared)
	local P = require(RS:WaitForChild("XianPanels")); local K = P.kit
	local So = require(RS:WaitForChild("XianSoul"))
	local G, p = ctx.G, ctx.tabPanels.wounds
	local U, V2, C3 = UDim2.new, Vector2.new, Color3.fromRGB
	local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
	local GOLD, RED, DIM, INK, GREEN = C3(255, 205, 90), C3(235, 95, 90), C3(150, 142, 170), C3(232, 226, 242), C3(110, 230, 150)
	local function build()
		K.wipe(p)
		K.text(p, "Old wounds", 22, INK, BOLD)
		K.text(p, "What hurt you comes back stronger than it was. Fear does that. Each time you face it, it is a little smaller. Until you win, some choices in the story stay out of reach.", 13, DIM)
		local L = W.list(G)
		if #L == 0 then K.text(p, "Nothing is following you today. When a fight is lost, or someone is, it will be waiting here.", 14, INK) end
		for _, kind in ipairs(L) do
			local T = So.TRAUMA[kind]; local v = F(G).trauma[kind]; local foe = W.foe(G, kind)
			local c = K.card(p, RED, 12)
			K.text(c, T[1], 18, RED, BOLD)
			K.text(c, T[3], 14, INK)
			if (v.why or "") ~= "" then K.text(c, "Since " .. v.why .. ".", 13, DIM) end
			K.text(c, W.SHAPE[kind][2], 14, INK)
			K.text(c, ("Waiting there: %s.  %s"):format(foe.name, (tonumber(v.tries) or 0) > 0 and ("You have gone back %d time%s. It frightens you less than it did."):format(v.tries, v.tries == 1 and "" or "s") or "In your memory they have only grown."), 13, DIM)
			local ready = W.ready(G, kind)
			local r = K.row(c, 38)
			K.button(r, ready and "Go back, and face it" or "Catch your breath first", ready and GOLD or DIM, function()
				if not W.ready(G, kind) then P.toast("Give it a minute.", DIM, 3); build(); return end
				if G.path == nil or G.path == "none" then return end
				local X = require(RS:WaitForChild("XianStoryX"))
				W.fight(X._S or { G = G, addLog = ctx.addLog, saveG = ctx.saveG }, kind)
			end, { Size = U(0, 230, 0, 34) })
			if not ready then task.delay(61 - (os.time() - (tonumber(v.lastTry) or 0)), function() if p.Visible then build() end end) end
		end
		local over = F(G).woundsOver
		if type(over) == "table" and next(over) then
			K.text(p, "Closed", 16, GREEN, BOLD)
			for kind, name in pairs(over) do if So.TRAUMA[kind] then K.text(p, So.TRAUMA[kind][1] .. ":  " .. tostring(name) .. ". " .. W.SHAPE[kind][3], 13, DIM) end end
		end
	end
	P.rebuild.wounds = build; build()
	p:GetPropertyChangedSignal("Visible"):Connect(function() if p.Visible then build() end end)          -- always today's wounds
end
return W
