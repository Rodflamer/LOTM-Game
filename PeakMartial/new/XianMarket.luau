-- XianMarket (v28 part 58): the Lantern Market. A page under Fortune: the stall (named goods, fixed prices), nine games, and the Fence.
-- The rules, the prizes and the reasons nothing here is a bet are in XianMarketRules. This file only draws and listens.
-- Everything on the page is drawn (no paintings yet). A painting named "tab_market" in XianArt shows up behind it by itself.
local RS, RunS, UIS, SS = game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("SoundService")
local Ink, V, K, Help = require(RS:WaitForChild("XianInk")), require(RS:WaitForChild("XianInkViews")), require(RS:WaitForChild("XianMarketRules")), require(RS:WaitForChild("XianMarketHelp"))
local C, new = Ink.C, Ink.new
local M = {}
local V2, U, UO, rgb = Vector2.new, UDim2.new, UDim2.fromOffset, Color3.fromRGB
local W, H = 640, 480          -- the table every game is played on, in its own units; it is scaled to fit whatever is left of the screen
local ctx, Shell, G, P, Core
local rnd = Random.new()
local GHOST, JADE, RED, RUST = rgb(120, 230, 200), rgb(120, 214, 160), rgb(214, 70, 58), rgb(122, 78, 52)

-- ───────────────────────── sound: one soft note for each thing you should notice
M.SOUND = { murmur = { 9114011146, 0.2 }, wood = { 9120917813, 0.45 }, slide = { 9126268670, 0.3 }, chip = { 9116751108, 0.35 }, crack = { 9113959343, 0.5 }, heart = { 78450512221142, 0.6 }, steam = { 9116495722, 0.25 }, bell = { 9114059172, 0.3 }, gong = { 9114630421, 0.35 }, coin = { 9116178852, 0.45 }, thud = { 9120885223, 0.5 } }
local bank = {}
local function muted() local ok, m = pcall(function() return require(RS.XianMusic).muted(G) end); return ok and m end
local function snd(n)
	if not bank[n] then local d = M.SOUND[n]; bank[n] = new("Sound", { Name = "Market_" .. n, SoundId = "rbxassetid://" .. d[1], Volume = d[2], Looped = n == "murmur", Parent = SS }) end
	return bank[n]
end
local function play(n, speed) if muted() then return end; local s = snd(n); s.PlaybackSpeed = speed or 1; s.TimePosition = 0; s:Play() end
local function murmur(level)          -- the crowd drops when a game starts, so the small sounds can be heard
	local s = snd("murmur"); if level > 0 and not muted() then if not s.IsPlaying then s.Volume = 0; s:Play() end; Ink.tween(s, 0.8, { Volume = level }) else s:Stop() end
end

-- ───────────────────────── small shapes
local function round(o, r) new("UICorner", { CornerRadius = r or UDim.new(0.5, 0), Parent = o }); return o end
local function rect(par, x, y, w, h, col, z, a, rot) return new("Frame", { BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = UO(x, y), Size = UO(w, h), BackgroundColor3 = col, BackgroundTransparency = a or 0, ZIndex = z or 1, Rotation = rot or 0, Parent = par }) end
local function disc(par, x, y, d, col, z, a) return round(rect(par, x, y, d, d, col, z, a)) end
local function edge(o, col, t, a) return new("UIStroke", { Color = col, Thickness = t or 1.5, Transparency = a or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o }) end
local function glow(par, x, y, d, col, z, a) local f = new("Frame", { Name = "Glow", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UO(x, y), Size = UO(d, d), ZIndex = z or 1, Parent = par }); for i = 1, 6 do disc(f, d / 2, d / 2, d * i / 6, col, z or 1, a or 0.93) end; return f end
local function hit(par, x, y, w, h, z, fn) local b = new("TextButton", { Name = "Hit", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UO(x, y), Size = UO(w, h), ZIndex = z or 20, Parent = par }); b.Activated:Connect(fn); return b end
local function say(par, t, x, y, size, col, z, w) return Ink.text({ text = t, size = size or 19, color = col, anchor = V2(0.5, 0.5), pos = UO(x, y), z = z or 6, parent = par, alignX = Enum.TextXAlignment.Center, wrap = w ~= nil, auto = w and Enum.AutomaticSize.Y or nil, sizeUDim = w and UO(w, 0) or nil }) end
local function lv(stat) return math.floor(tonumber(G.body and G.body[stat]) or 1) end
local function changed() for _, f in ipairs({ ctx.recalcMult, ctx.recalcHp, ctx.updateSidebar, ctx.saveG }) do pcall(f) end end
local function income() local ok, v = pcall(Core.incomeMult, G); return ok and tonumber(v) or 1 end
M.income = income

-- ───────────────────────── THE GAMES. Each gets T: { stage, on() still being played, step(fn(dt)), wait(s), line(text, colour), done(grade, text, table) }
local PLAY = {}; M.PLAY = PLAY

function PLAY.bowls(T)
	local won = 0
	for r = 1, 3 do
		local q = K.bowls(G, r, rnd); local st = T.fresh()
		local function X(i) return W * i / (q.n + 1) end
		rect(st, W / 2, 330, 580, 6, rgb(92, 66, 48), 2); rect(st, W / 2, 352, 600, 40, rgb(46, 32, 28), 1)
		local bead = disc(st, X(q.start), 312, 28, JADE, 3); edge(bead, C.flame, 2, 0.3)
		local at = {}
		for i = 1, q.n do
			local b = new("Frame", { Name = "Bowl", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UO(X(i), 326), Size = UO(112, 76), ZIndex = 5, Parent = st })
			local d = round(rect(b, 56, 40, 96, 72, rgb(66, 92, 120), 5), UDim.new(0.45, 0)); new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(150, 190, 214), rgb(70, 80, 110)), Parent = d }); edge(d, rgb(180, 214, 230), 1.5, 0.4)
			round(rect(b, 56, 71, 112, 12, rgb(120, 156, 182), 6)); round(rect(b, 56, 7, 38, 10, rgb(120, 156, 182), 6))
			at[i] = b
		end
		local function lift(i, up) Ink.tween(at[i], 0.28, { Position = UO(X(i), up and 236 or 326) }, Enum.EasingStyle.Quad) end
		T.line(("Round %d of 3. There it is."):format(r))
		lift(q.start, true); if not T.wait(1.1) then return end
		lift(q.start, false); if not T.wait(0.32) then return end; play("wood"); bead.Visible = false; if not T.wait(0.3) then return end
		for _, s in ipairs(q.swaps) do
			local a, b, t0 = at[s[1]], at[s[2]], os.clock(); local xa, xb = X(s[1]), X(s[2]); play("slide", 1.1 + rnd:NextNumber(0, 0.3)); a.ZIndex = 8
			while true do
				local k = math.min(1, (os.clock() - t0) / q.time); local e = 0.5 - 0.5 * math.cos(math.pi * k); local y = math.sin(math.pi * k) * 26
				a.Position, b.Position = UO(xa + (xb - xa) * e, 326 + y), UO(xb + (xa - xb) * e, 326 - y)
				if k >= 1 then break end; if not T.wait() then return end
			end
			a.ZIndex = 5; at[s[1]], at[s[2]] = b, a; if not T.wait(0.05) then return end
		end
		T.line("Which bowl?")
		local pick; for i = 1, q.n do hit(st, X(i), 290, 130, 130, 20, function() pick = pick or i end) end
		while not pick do if not T.wait() then return end end
		bead.Position = UO(X(q.stop), 312); bead.Visible = true; lift(pick, true); play("wood", 1.2)
		local right = pick == q.stop; if right then won += 1; T.line("There it is. \"Hm,\" says Auntie Lu.", JADE); play("bell") else T.line("Empty.", RED); if not T.wait(0.5) then return end; lift(q.stop, true) end
		if not T.wait(1.2) then return end
	end
	T.done(won, ({ [0] = "Three empty bowls. \"Watch the bowl,\" says Auntie Lu, kindly.", "One in three. Auntie Lu counts out your stones without looking at them.", "Two in three. Auntie Lu looks at your face for the first time.", "All three. She checks her own sleeves." })[won])
end

function PLAY.rocks(T)
	local rk = K.rocks(G, rnd); local cr = K.crowd(rk, rnd); local st = T.fresh()
	local rocks, sel, cut, feelAt = {}, nil, false, 0
	local function X(i) return 72 + (i - 1) * 124 end
	rect(st, W / 2, 262, 620, 8, rgb(92, 66, 48), 2)
	-- Old Gao's hand
	local hand = new("Frame", { Name = "Hand", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = UO(W / 2, 40), Size = UO(90, 90), ZIndex = 8, Parent = st })
	round(rect(hand, 45, 26, 54, 44, rgb(196, 158, 126), 8), UDim.new(0.3, 0)); rect(hand, 45, 2, 46, 18, rgb(80, 70, 92), 8)
	local fing = {}; for f = 1, 4 do fing[f] = round(rect(hand, 24 + (f - 1) * 14, 58, 10, 34, rgb(196, 158, 126), 8)) end
	for i = 1, 5 do
		local r = new("Frame", { Name = "Rock" .. i, BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UO(X(i), 214), Size = UO(110, 90), ZIndex = 4, Parent = st })
		local g = rgb(84 + i * 5, 80 + i * 3, 92); local s1 = round(rect(r, 52, 50, 88 + (i * 37) % 18, 66, g, 4, 0, i * 11 % 17 - 8), UDim.new(0.36, 0)); new("UIGradient", { Rotation = 70, Color = ColorSequence.new(rgb(255, 255, 255), rgb(90, 84, 110)), Parent = s1 })
		round(rect(r, 70, 30, 44, 36, g, 4, 0, 24), UDim.new(0.3, 0)); rect(r, 40, 52, 34, 2, rgb(50, 46, 58), 5, 0.3, 30 - i * 14)
		rocks[i] = r
		hit(st, X(i), 214, 118, 100, 20, function() if not cut then sel, feelAt = i, os.clock(); play("slide", 0.8); Ink.tween(hand, 0.3, { Position = UO(X(i), 74) }, Enum.EasingStyle.Quad); T.line("Old Gao passes his hand over it.") end end)
	end
	say(st, "A young master in gold thread points at rock " .. cr.young .. ".  " .. cr.youngSay, W / 2, 300, 17, rgb(232, 198, 128), 6, 600)
	say(st, "A man with empty pockets nods at rock " .. cr.loser .. ".  " .. cr.loserSay, W / 2, 342, 17, C.grey, 6, 600)
	for i = 1, 5 do say(st, tostring(i), X(i), 276, 16, C.dim) end
	T.line("Touch a rock, and watch his fingers.")
	T.step(function() for f, o in ipairs(fing) do local a = sel and rk.twitch[sel] or 0; local t = os.clock(); o.Position = UO(24 + (f - 1) * 14, 58 + a * 26 * math.max(0, math.sin(t * 17 + f * 1.9)) + math.sin(t * 1.3 + f) * 1.2) end end)
	local go = Ink.word({ text = "Cut this one", size = 24, bullet = true, color = C.flame, anchor = V2(0.5, 0.5), pos = UO(W / 2, 410), z = 21, parent = st, onClick = function() if sel and os.clock() - feelAt > 0.3 then cut = true else T.line("Choose a rock first.") end end })
	while not cut do if not T.wait() then return end end
	go.button.Visible = false; hand.Visible = false
	for i, r in ipairs(rocks) do if i ~= sel then Ink.fade(r, 0.3) end end
	Ink.tween(rocks[sel], 0.4, { Position = UO(W / 2, 150) }); for _, o in ipairs(st:GetChildren()) do if o:IsA("TextLabel") or o.Name == "Hit" then o:Destroy() end end
	-- three strikes: the line crosses the seam
	local clean = 0
	local bar = round(rect(st, W / 2, 360, 480, 26, rgb(34, 30, 44), 3), UDim.new(0, 6)); edge(bar, C.dim, 1, 0.5)
	for n = 1, 3 do
		local c = rnd:NextNumber(0.25, 0.75); local zone = round(rect(bar, 480 * c, 13, 480 * rk.zone * 2, 26, JADE, 4, 0.35), UDim.new(0, 6)); local mark = rect(bar, 0, 13, 4, 40, C.flame, 6)
		local t0, x, struck = os.clock(), 0, false; local h = hit(st, W / 2, H / 2, W, H, 25, function() struck = true end)
		T.line(("Strike %d of 3. Touch when the line crosses the seam."):format(n))
		while not struck do local k = (os.clock() - t0) * rk.speed * (1 + 0.12 * n); x = 1 - math.abs(k % 2 - 1); mark.Position = UO(480 * x, 13); if not T.wait() then return end end
		h:Destroy(); local good = math.abs(x - c) <= rk.zone; if good then clean += 1 end; play(good and "chip" or "thud", good and 1 + n * 0.08 or 0.9)
		T.line(good and "A clean bite. The rock rings." or "It skids.", good and JADE or RED); Ink.pulse(rocks[sel], good and JADE or RED); rect(rocks[sel], 34 + n * 14, 48, 3, good and 60 or 22, C.flame, 9, 0.2, 8)
		if not T.wait(0.7) then return end; zone:Destroy(); mark:Destroy()
	end
	bar.Visible = false
	local g = rk.grade[sel]; local grade = K.cut(g, clean)
	local col = ({ [0] = rgb(96, 90, 100), rgb(150, 190, 160), JADE, rgb(170, 255, 214) })[clean > 0 and g or 0]; play("crack", 0.7)
	local a, b = rocks[sel], rocks[sel]:Clone(); b.Parent = st; Ink.tween(a, 0.6, { Position = UO(W / 2 - 84, 160), Rotation = -14 }); Ink.tween(b, 0.6, { Position = UO(W / 2 + 84, 160), Rotation = 14 })
	if g > 0 and clean > 0 then glow(st, W / 2, 160, 90 + g * 50, col, 2, 0.88) end; local gem = rect(st, W / 2, 160, 10, 10, col, 8, 0, 45); Ink.tween(gem, 0.7, { Size = UO(22 + g * 12, 22 + g * 12) }, Enum.EasingStyle.Back)
	if not T.wait(0.9) then return end
	T.done(grade, g == 0 and "Stone, all the way through. Old Gao pats it. \"It was a good rock,\" he says." or clean == 0 and "There was jade in it. There is green dust on the table." or ({ "A thread of pale jade. Enough for a ring.", "Good green, with a cloud in it. The crowd breathes in.", "It lights the underside of his bandages. \"Ah,\" says Old Gao. \"That one.\"" })[g])
end

function PLAY.bones(T)
	local q = K.bones(G, rnd); local st = T.fresh(); local caught, left = 0, 75
	say(st, "Make:  " .. q.pattern[1], W / 2, 150, 28, C.flame)
	-- the array's eye
	local eye = new("Frame", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UO(W / 2, 72), Size = UO(150, 80), ZIndex = 5, Parent = st }); local white = round(rect(eye, 75, 40, 130, 8, rgb(226, 216, 196), 5)); edge(white, RED, 2); local pupil = disc(eye, 75, 40, 30, RED, 6)
	local eyeSay = say(st, "", W / 2, 120, 17, C.dim)
	local function lid(k) white.Size = UO(130, 6 + 58 * k); pupil.Size = UO(34 * k, 34 * k) end
	local d, PIP = {}, { { 5 }, { 1, 9 }, { 1, 5, 9 }, { 1, 3, 7, 9 }, { 1, 3, 5, 7, 9 }, { 1, 3, 4, 6, 7, 9 } }
	for i = 1, 3 do
		local x = W / 2 + (i - 2) * 150; local f = round(rect(st, x, 262, 104, 104, rgb(226, 218, 200), 4), UDim.new(0, 18)); local e = edge(f, rgb(120, 100, 80), 3)
		local pips = {}; for n = 1, 9 do pips[n] = disc(f, 26 + ((n - 1) % 3) * 26, 26 + ((n - 1) // 3) * 26, 17, rgb(60, 30, 34), 5) end
		d[i] = { f = f, e = e, pips = pips, off = rnd:NextInteger(0, 5), sp = 1 + (i - 2) * 0.13, v = 1 }
	end
	local t0, phase, pt = os.clock(), "shut", 0
	local function show(x, v) if x.shown ~= v then x.shown = v; for n = 1, 9 do x.pips[n].Visible = table.find(PIP[v], n) ~= nil end end end
	for i, x in ipairs(d) do hit(st, W / 2 + (i - 2) * 150, 262, 130, 130, 20, function()
		if phase == "open" then caught += 1; play("gong"); T.line(("The eye turns to you. %s"):format(({ "\"Hands,\" says the house.", "\"Hands,\" says the house, less kindly.", "" })[math.min(caught, 3)]), RED); for _, y in ipairs(d) do y.held = nil end; Ink.pulse(eye, RED); return end
		x.held = not x.held or nil; play("wood", x.held and 1.3 or 0.8); T.line(x.held and "It settles." or "You let it turn again.")
	end) end
	local incense = round(rect(st, W / 2, 440, 400, 6, rgb(200, 120, 70), 4)); T.line("Touch a bone to settle it. Never while the eye is open.")
	while true do
		local dt = T.wait(); if not dt then return end; left -= dt; pt += dt; incense.Size = UO(math.max(0, 400 * left / 75), 6)
		if phase == "shut" and pt > q.shut then phase, pt = "warn", 0; play("bell", 0.8) elseif phase == "warn" and pt > q.warn then phase, pt = "open", 0 elseif phase == "open" and pt > q.open then phase, pt = "shut", 0; q.shut = q.shut * rnd:NextNumber(0.85, 1.15) end
		lid(phase == "open" and 1 or phase == "warn" and 0.35 * pt / q.warn or 0); eyeSay.Text = phase == "open" and "The eye is open. Hands still" or phase == "warn" and "It stirs" or "It sleeps"; eyeSay.TextColor3 = phase == "shut" and JADE or RED
		local all = true
		for _, x in ipairs(d) do if not x.held then all = false; x.v = (math.floor((os.clock() - t0) / q.face * x.sp) + x.off) % 6 + 1 end; show(x, x.v); x.e.Color = x.held and C.gold or rgb(120, 100, 80); x.f.Rotation = x.held and 0 or math.sin(os.clock() * 6 + x.off) * 4 end
		if all and q.pattern[2](d[1].v, d[2].v, d[3].v) then if not T.wait(0.5) then return end; return T.done(3 - math.min(caught, 2), caught == 0 and "All three lie still. The array saw nothing at all, and there was nothing to see." or "It lies as asked. The house has a look at your sleeves, and pays.") end
		if caught >= 3 then return T.done(0, "You're walked to the edge of the lantern-light by two polite men. \"Tomorrow,\" they say. They mean in a minute.") end
		if left <= 0 then return T.done(0, "The incense goes out before the bones lie right.") end
	end
end

function PLAY.cauldron(T)
	local q = K.cauldron(G); local st = T.fresh(); local press, good, bad = 0.3, 0, 0
	local KIND = { { "Fire", rgb(226, 84, 60) }, { "Poison", rgb(110, 200, 90) }, { "Yang", rgb(240, 200, 96) } }
	round(rect(st, W / 2, 268, 210, 150, rgb(70, 62, 78), 4), UDim.new(0.4, 0)); round(rect(st, W / 2, 200, 236, 20, rgb(98, 86, 104), 5)); for _, x in ipairs({ -66, 66 }) do rect(st, W / 2 + x, 348, 20, 34, rgb(60, 52, 66), 3) end
	local lid = round(rect(st, W / 2, 184, 180, 22, rgb(110, 96, 116), 5)); disc(st, W / 2, 166, 20, rgb(130, 110, 130), 5)
	local gauge = round(rect(st, 590, 230, 26, 280, rgb(30, 26, 38), 3), UDim.new(0, 8)); edge(gauge, C.dim, 1, 0.4); local fill = new("Frame", { BorderSizePixel = 0, AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0, 0), BackgroundColor3 = JADE, ZIndex = 4, Parent = gauge }); round(fill, UDim.new(0, 8)); say(st, "Pressure", 590, 386, 16, C.dim)
	local puffs = {}; for i = 1, 7 do puffs[i] = disc(st, 80, 200, 20, C.white, 3, 0.4) end; round(rect(st, 84, 264, 90, 18, rgb(90, 76, 70), 4)); local smokeSay = say(st, "", 84, 296, 19); say(st, "Her brazier", 84, 320, 15, C.dim)
	local score = say(st, "0 of 7", W / 2, 268, 26, C.flame)
	local now, till, gap = nil, 0, 0.6
	local function vent(i)
		if not now then return end; play("steam", i == now and 1.3 or 0.7)
		if i == now then good += 1; press -= q.good; T.line("A long sigh. It settles.", JADE) else bad += 1; press += q.bad; T.line("Wrong valve. The lid jumps.", RED); Ink.pulse(lid, RED) end
		score.Text = good .. " of 7"; now, gap = nil, 0.45
	end
	for i, k in ipairs(KIND) do local x = W / 2 + (i - 2) * 130; local b = disc(st, x, 418, 62, k[2], 5, 0.15); edge(b, C.white, 2, 0.5); rect(b, 31, 31, 42, 8, rgb(30, 26, 34), 6); rect(b, 31, 31, 8, 42, rgb(30, 26, 34), 6); say(st, k[1], x, 462, 18, k[2]); hit(st, x, 424, 122, 104, 20, function() vent(i) end) end
	T.line("Vent the Qi that matches the smoke.")
	local last = 0
	while true do
		local dt = T.wait(); if not dt then return end; press = math.max(0, press + q.rise * dt); till -= dt; gap -= dt
		if now and till <= 0 then now, gap = nil, 0.3 end
		if not now and gap <= 0 then local n = rnd:NextInteger(1, 3); if n == last then n = n % 3 + 1 end; now, last, till = n, n, q.smoke end
		for i, f in ipairs(puffs) do local k = (os.clock() * 0.5 + i / 7) % 1; f.Position = UO(84 + math.sin(k * 6 + i) * 14, 250 - k * 150); local s = 16 + k * 34; f.Size = UO(s, s); f.BackgroundTransparency = now and 0.35 + 0.6 * k or 1; if now then f.BackgroundColor3 = KIND[now][2] end end
		smokeSay.Text = now and KIND[now][1] or ""; if now then smokeSay.TextColor3 = KIND[now][2] end
		fill.Size = U(1, 0, math.min(1, press), 0); fill.BackgroundColor3 = JADE:Lerp(RED, math.clamp(press * 1.3 - 0.3, 0, 1)); lid.Rotation = math.sin(os.clock() * 30) * math.max(0, press - 0.6) * 8
		if good >= q.need then play("gong", 1.4); return T.done(bad == 0 and 3 or bad == 1 and 2 or 1, bad == 0 and "The seal opens by itself, as if it had been meaning to. She takes her mask off to look. She puts it back on." or "The seal gives. What's inside is not what the label says. It's better.") end
		if press >= 1 then play("thud", 0.6); return T.done(0, "BOOM. When the smoke clears there is soot on everyone, in a very fair way. \"Failed batch,\" says the alchemist.") end
	end
end

function PLAY.egg(T)
	local q = K.egg(G); local st = T.fresh(); local heat, light, crack, t, beat = 0.35, 0, 0, 0, 0; local down, early = false, false
	local halo = glow(st, 250, 220, 330, C.gold, 1, 0.97)
	local e = round(rect(st, 250, 220, 160, 210, rgb(196, 188, 206), 4)); new("UIGradient", { Rotation = 80, Color = ColorSequence.new(rgb(255, 255, 255), rgb(120, 104, 150)), Parent = e }); round(rect(st, 250, 336, 220, 34, rgb(66, 48, 44), 3))
	local G1, R1 = {}, {}; for i = 1, 6 do local a = i * 1.05; G1[i] = rect(e, 80 + math.cos(a) * 34, 105 + math.sin(a) * 54, 4, 52, C.flame, 6, 1, i * 47); R1[i] = rect(e, 80 + math.cos(a + 0.5) * 44, 105 + math.sin(a + 0.5) * 66, 4, 40, RED, 7, 1, i * 71) end
	local g = round(rect(st, 520, 220, 34, 340, rgb(30, 26, 38), 3), UDim.new(0, 10)); edge(g, C.dim, 1, 0.4); local band = round(rect(g, 17, 170, 34, 340 * q.band, C.gold, 4, 0.45), UDim.new(0, 8)); local mark = rect(g, 17, 170, 52, 5, C.white, 6); say(st, "Warmth", 520, 404, 16, C.dim)
	local pct = say(st, "", 250, 384, 18, C.gold)
	local pad = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UO(W, 400), ZIndex = 20, Parent = st })
	pad.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then down = true end end)
	T.keep(UIS.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then down = false end end))
	local open = Ink.word({ text = "Open it now", size = 22, bullet = true, color = C.grey, anchor = V2(0.5, 0.5), pos = UO(250, 440), z = 22, parent = st, onClick = function() if K.eggGrade(light) > 0 then early = true else T.line("It isn't ready. There's nothing in there yet that could walk.") end end })
	T.line("Hold to pour in Qi. Let go to cool."); local told = 0
	while true do
		local dt = T.wait(); if not dt then return end; t += dt; beat += dt; heat = math.clamp(heat + (down and q.up or -q.down) * dt, 0, 1)
		local c = K.eggBand(t); local off = heat - c; local inside = math.abs(off) <= q.band / 2
		if inside then light = math.min(1, light + q.fill * dt) elseif off > 0 then crack += q.crack * dt * (1 + off) else light = math.max(0, light - 0.03 * dt) end
		band.Position = UO(17, 340 * (1 - c)); mark.Position = UO(17, 340 * (1 - heat)); mark.BackgroundColor3 = inside and C.flame or off > 0 and RED or rgb(140, 190, 255)
		for i = 1, 6 do G1[i].BackgroundTransparency = light * 6 > i - 0.5 and 0.1 or 1; R1[i].BackgroundTransparency = crack * 6 > i - 0.5 and 0 or 1 end
		e.Rotation = math.sin(t * 9) * (light * 4 + crack * 5); halo.Visible = inside; pct.Text = ("%d%%"):format(light * 100); open.label.TextColor3 = K.eggGrade(light) > 0 and C.flame or C.dim
		if beat > 1.25 - 0.75 * light then beat = 0; play("heart", 0.9 + 0.35 * light); Ink.pulse(e, inside and C.gold or off > 0 and RED or C.white) end
		if told ~= (inside and 1 or off > 0 and 2 or 3) then told = inside and 1 or off > 0 and 2 or 3; T.line(told == 1 and "Gold cracks. It likes that." or told == 2 and "Red cracks. Too hot." or "It's getting cold.", told == 1 and C.gold or told == 2 and RED or rgb(140, 190, 255)); if told == 2 then play("crack", 1.3) end end
		if crack >= 1 then play("thud", 0.7); return T.done(0, "The shell goes grey, and quiet. The Pit-Master puts a cloth over it. \"Asleep,\" he says firmly. \"It'll keep for someone gentler.\"") end
		if light >= 1 or early then
			local gr = K.eggGrade(light); local list = K.BEAST[gr]; local b = list[rnd:NextInteger(1, #list)]; local cc = G.counters; cc["mk_e_" .. b] = (tonumber(cc["mk_e_" .. b]) or 0) + 1
			play("crack"); Ink.tween(e, 0.5, { Size = UO(200, 30), Position = UO(250, 320) }, Enum.EasingStyle.Quad); glow(st, 250, 230, 120 + gr * 60, C.flame, 5, 0.86); say(st, b, 250, 230, 34, C.pure, 9); if not T.wait(1.2) then return end
			return T.done(gr, ("%s. It looks at you, and decides something, and goes home with the Pit-Master, who will write. You are in its book now."):format(b))
		end
	end
end

local SHAPE = { ["Notched sabre"] = { { 0, 0, 12, 92, 24 }, { -16, 40, 34, 8, 24 } }, ["Cracked jade slip"] = { { 0, 0, 34, 84, 0 } }, ["Tarnished ring"] = { { 0, 0, 58, 58, 0, 1 } }, ["Bronze mirror"] = { { 0, -10, 64, 64, 0, 1 }, { 0, 36, 10, 32, 0 } }, ["Rusted bell"] = { { 0, 0, 54, 60, 0 }, { 0, 30, 70, 10, 0 }, { 0, -36, 14, 14, 0, 1 } }, ["Broken fan"] = { { -14, 0, 6, 80, -30 }, { 0, -4, 6, 80, 0 }, { 14, 0, 6, 80, 30 } }, ["Clay seal"] = { { 0, 14, 54, 44, 0 }, { 0, -20, 24, 28, 0 } }, ["Green-black dagger"] = { { 0, -10, 14, 60, -20 }, { 12, 28, 34, 8, -20 } }, ["Iron flute"] = { { 0, 0, 10, 96, 60 } }, ["Bent hairpin"] = { { -8, 0, 5, 84, 10 }, { 8, 0, 5, 84, -6 }, { 0, -40, 18, 18, 0, 1 } } }
function PLAY.relic(T)
	local q = K.relics(G, rnd); local st = T.fresh(); local sel, looks, seen, holding = nil, q.looks, 0, false; local cards, broker = {}, nil
	local count = say(st, "", W / 2, 14, 17, C.dim)
	for i, x in ipairs(q.list) do
		local cx, cy = 110 + ((i - 1) % 3) * 210, 92 + ((i - 1) // 3) * 144; local f = round(rect(st, cx, cy, 190, 130, rgb(30, 26, 40), 2, 0.2), UDim.new(0, 8)); local e = edge(f, C.dim, 1.5, 0.6)
		local au = glow(f, 95, 56, 120, GHOST, 3, 1); local bits = {}; for _, s in ipairs(SHAPE[x.name]) do local b = rect(f, 95 + s[1] * 0.8, 56 + s[2] * 0.8, s[3] * 0.8, s[4] * 0.8, RUST, 4, 0, s[5]); if s[6] then round(b) else round(b, UDim.new(0, 3)) end; table.insert(bits, b) end
		say(f, x.name, 95, 114, 17, C.grey); cards[i] = { f = f, e = e, au = au, bits = bits }
		hit(st, cx, cy, 190, 130, 20, function()
			if holding then return end; if looks <= 0 and sel ~= i then T.line("\"That's enough looking,\" says the Broker. Choose one of them now."); sel = i else if sel ~= i then looks -= 1; seen += 1 end; sel = i; play("slide"); T.line("The Broker leans in.  " .. x.say) end
			for j, c in ipairs(cards) do c.e.Color = j == i and C.flame or C.dim; c.e.Transparency = j == i and 0 or 0.6 end; count.Text = ("%d looks left"):format(looks)
		end)
	end
	count.Text = ("%d looks left"):format(looks); T.line("Look at them. Mind which ones he praises.")
	T.step(function() for i, c in ipairs(cards) do local a = sel == i and (q.list[i].real and q.aura or q.false_) * (0.6 + 0.4 * math.sin(os.clock() * 3)) or 0; for _, d in ipairs(c.au:GetChildren()) do d.BackgroundTransparency = 1 - a * 0.42 end end end)
	local ring = round(rect(st, W / 2, 398, 300, 48, rgb(60, 44, 30), 5), UDim.new(0, 10)); edge(ring, C.gold, 1.5, 0.2); local bar = round(new("Frame", { BorderSizePixel = 0, Size = U(0, 0, 1, 0), BackgroundColor3 = C.ember, BackgroundTransparency = 0.3, ZIndex = 6, Parent = ring }), UDim.new(0, 10)); say(ring, "Hold it under the lamp", 150, 24, 20, C.flame, 7)
	local b = hit(st, W / 2, 398, 300, 60, 21, function() end); b.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then if sel then holding = true else T.line("Choose one first.") end end end)
	T.keep(UIS.InputEnded:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then holding = false end end))
	local k = 0
	while k < 1 do local dt = T.wait(); if not dt then return end; k = math.clamp(k + (holding and dt / q.burn or -dt * 0.6), 0, 1); bar.Size = U(k, 0, 1, 0); if sel then for _, o in ipairs(cards[sel].bits) do o.BackgroundColor3 = RUST:Lerp(C.ember, k) end end end
	holding = true; b.Visible = false; local real = sel == q.real; for _, o in ipairs(cards[sel].bits) do Ink.tween(o, 0.6, { BackgroundColor3 = real and rgb(255, 240, 190) or rgb(70, 66, 74), BackgroundTransparency = real and 0 or 0.4 }) end; play(real and "gong" or "thud", real and 1.2 or 1)
	if not real then cards[q.real].e.Color, cards[q.real].e.Transparency = GHOST, 0 end
	if not T.wait(1.1) then return end
	T.done(real and (seen <= 6 and 3 or seen <= 9 and 2 or 1) or 0, real and "The rust runs off it like water, and it hums one clear note. The Broker's smile stays exactly where it was, and gets very thin." or ("Under the rust there is more rust. The real one was the %s. \"I did tell you to ignore it,\" says the Broker."):format(q.list[q.real].name:lower()))
end

function PLAY.cages(T)
	local won = 0
	for r = 1, 3 do
		local q = K.cages(G, r, rnd); local st = T.fresh(); local function X(i) return 100 + (i - 1) * 147 end; local cg = {}
		rect(st, W / 2, 262, 620, 6, rgb(92, 66, 48), 2)
		for i = 1, 4 do
			local f = new("Frame", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UO(X(i), 260), Size = UO(110, 120), ZIndex = 4, Parent = st }); local cl = round(rect(f, 55, 66, 104, 106, rgb(74, 44, 66), 4), UDim.new(0, 14)); new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(120, 100, 130)), Parent = cl })
			for n = 0, 3 do rect(f, 16 + n * 26, 70, 2, 92, rgb(46, 26, 44), 5, 0.4, n * 3 - 4) end; disc(f, 55, 8, 16, C.gold, 5); say(st, tostring(i), X(i), 278, 17, C.dim); cg[i] = f
		end
		local men = {}; for m = 1, 2 do local f = new("Frame", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UO(0, 440), Size = UO(60, 130), ZIndex = 8, Parent = st }); round(rect(f, 30, 86, 46, 84, m == 1 and rgb(70, 96, 120) or rgb(110, 80, 62), 8), UDim.new(0.3, 0)); disc(f, 30, 28, 34, rgb(206, 170, 138), 9); round(rect(f, 30, 16, 36, 16, rgb(40, 34, 44), 10)); men[m] = f end
		T.line(("Round %d of 3. Watch the assistants, not the cages."):format(r)); local span = q.time * 4; local t0 = os.clock(); local rattle, rt = 0, 0
		while true do
			local t = os.clock() - t0; local k = t / span; if k >= q.passes then break end
			for m, f in ipairs(men) do
				local u = (k % 1); local fwd = (math.floor(k) + m) % 2 == 0; if not fwd then u = 1 - u end
				local x = 20 + 600 * u; local tilt = 0; for i = 1, 4 do local dx = (x - X(i)) / 52; tilt += q.lean[i] * math.exp(-dx * dx) end
				f.Position = UO(x, 440 + tilt * 34 + math.abs(math.sin(t * 9 + m)) * -5); f.Rotation = (fwd and -1 or 1) * tilt * 34
			end
			if t > rt then rt = t + rnd:NextNumber(0.5, 1.1); rattle = rnd:NextInteger(1, 4); if rattle == q.worst then rattle = rattle % 4 + 1 end; play("wood", 1.5) end          -- the noisy cage is never the worst one
			for i, f in ipairs(cg) do f.Rotation = i == rattle and rt - t > 0.35 and math.sin(t * 40) * 3 or 0 end
			if not T.wait() then return end
		end
		for _, f in ipairs(men) do Ink.fade(f, 0.3) end; for _, f in ipairs(cg) do f.Rotation = 0 end
		T.line("Which one frightened them?"); local pick; for i = 1, 4 do hit(st, X(i), 200, 130, 150, 20, function() pick = pick or i end) end
		while not pick do if not T.wait() then return end end
		local right = pick == q.worst; if right then won += 1; play("bell"); T.line("\"How did you know?\" says one of them. \"We were very calm.\"", JADE) else play("thud"); T.line("That one's a hen.", RED) end
		Ink.pulse(cg[q.worst], RED); for _, x in ipairs({ -14, 14 }) do disc(cg[q.worst], 55 + x, 60, 12, rgb(255, 90, 60), 9) end; if not T.wait(1.4) then return end
	end
	T.done(won, ({ [0] = "Three hens. The assistants are very relieved, and then a little hurt.", "One in three. \"We hid it well,\" they agree.", "Two in three. They have started walking further apart.", "All three. The Pit-Master looks at his assistants for a long time." })[won])
end

-- waiting is the whole game. The carp comes close and turns away, and you do nothing, until it stops and shines
function PLAY.pond(T)
	local won = 0; local cx, cy, R = 320, 226, 196
	for r = 1, 3 do
		local q = K.pond(G, r, rnd); local st = T.fresh()
		local water = disc(st, cx, cy, R * 2 + 36, rgb(26, 56, 70), 2); new("UIGradient", { Rotation = 70, Color = ColorSequence.new(rgb(170, 215, 225), rgb(70, 100, 130)), Parent = water }); edge(water, rgb(96, 104, 104), 7, 0.25)
		for i = 1, 5 do local a = i * 1.27 + r; disc(st, cx + math.cos(a) * (R - 6), cy + math.sin(a) * (R - 6), 30 + i * 5 % 17, rgb(54, 104, 72), 7, 0.1) end          -- lily pads
		local rr = R * 2 * K.POND.ring; local ring = disc(st, cx, cy, rr, C.gold, 3, 0.94); local line = edge(ring, C.gold, 2, 0.45); glow(st, cx + 150, cy - 130, 90, C.gold, 3, 0.96)
		local fish = new("Frame", { Name = "Carp", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Size = UO(74, 34), ZIndex = 5, Parent = st })
		local shine = glow(fish, 37, 17, 120, C.gold, 4, 0.9); shine.Visible = false
		local tail = rect(fish, 10, 17, 24, 18, rgb(214, 96, 60), 5, 0.15); round(tail, UDim.new(0.45, 0)); local body = round(rect(fish, 42, 17, 52, 24, rgb(232, 118, 70), 6)); disc(fish, 34, 13, 13, rgb(245, 236, 224), 7); disc(fish, 58, 12, 4, rgb(20, 18, 22), 8)
		local x, y, face, tm = cx + R * 0.85, cy, 0, 0
		local function at(a, d, dt, still)
			local nx, ny = cx + math.cos(a) * R * d, cy + math.sin(a) * R * d; local dx, dy = nx - x, ny - y
			if dx * dx + dy * dy > 0.05 then local to = math.atan2(dy, dx); local df = (to - face + math.pi) % (2 * math.pi) - math.pi; face += df * math.min(1, dt * 9) end
			x, y = nx, ny; tm += dt; fish.Position = UO(x, y); fish.Rotation = math.deg(face); tail.Rotation = still and 0 or math.sin(tm * 11) * 26
		end
		local touched = false; hit(st, W / 2, cy, 560, 440, 20, function() touched = true end)
		T.line(("Carp %d of 3. Wait."):format(r)); local a, d = rnd:NextNumber(0, 6), 0.86; M.pond = nil
		-- glide from where it is to (a2, d2) in t seconds. False = you touched the water, nil = you left
		local function swim(a2, d2, t)
			local a1, d1, u = a, d, 0
			while u < 1 do
				local dt = T.wait(); if not dt then return nil end; u = math.min(1, u + dt / t); local e = u * u * (3 - 2 * u); a, d = a1 + (a2 - a1) * e, d1 + (d2 - d1) * e; at(a, d, dt)
				if touched then return false end
			end
			return true
		end
		local ok = swim(a + 1.6, 0.84, 2)
		for i, p in ipairs(q.turns) do
			if not ok then break end
			ok = swim(a + p.turn, p.near, p.time); if ok then ok = swim(a + p.turn * 0.5 + 0.9, 0.86, p.away + 0.7) end
			if ok and i == 2 then T.line("It's looking at your hand.") end
		end
		if ok then ok = swim(a + 1, 0, q.time) end
		local got = false
		if ok then
			shine.Visible = true; line.Transparency = 0; body.BackgroundColor3 = rgb(255, 196, 92); M.pond = os.clock(); local left = q.rest          -- M.pond: when it began to shine
			while left > 0 do local dt = T.wait(); if not dt then return end; left -= dt; at(a, 0, dt, true); if touched then got = true; break end end
			M.pond = nil; shine.Visible = false; line.Transparency = 0.45; if not got then body.BackgroundColor3 = rgb(232, 118, 70) end
		elseif ok == nil then return end
		if got then won += 1; play("bell", 1 + won * 0.12); Ink.ripple(st, UO(cx, cy), 260, C.gold, 9); T.line("It let you. Cold, and heavy, and quite calm.", C.gold)
		else play("slide", 0.8); local soon = touched; touched = false; if soon then Ink.ripple(st, UO(x, y), 200, C.grey, 9); T.line("Too soon. The whole pond jumps.", RED) else T.line("It waited for you, and you were still thinking. It goes.", RED) end; if swim(a + 2, 1.05, 0.5) == nil then return end end
		if not T.wait(1.3) then return end
	end
	local n = K.pondWill(math.max(1, won), won > 0 and K.left(G, "pond") > 0); if n > 0 then pcall(function() require(RS.XianWill).grow(G, nil, n, nil) end) end
	T.done(won, ({ [0] = "Uncle Heron opens one eye. He looks at the water, and at you, and shuts it again. There's no hurry.", "One. \"The other two,\" says Uncle Heron, \"were you.\"", "Two. He moves over a very little, so that there's room for you on the stone.", "All three. Uncle Heron turns his whole head to look at you. Somebody at the next stall drops a tray." })[won] .. (n > 0 and ("  Will +%d."):format(n) or ""))
end

function PLAY.chess(T)
	local X, level = K.X, nil; local st = T.fresh()
	say(st, "Who will you sit down against?", W / 2, 34, 26, C.flame)
	for i, L in ipairs(K.CHESS) do
		local y = 104 + (i - 1) * 92; local f = round(rect(st, W / 2, y, 560, 80, rgb(34, 28, 44), 2, 0.25), UDim.new(0, 8)); edge(f, C.gold, 1.2, 0.75 - i * 0.12)
		Ink.text({ text = L.name, size = 25, color = C.pure, pos = UO(20, 10), z = 5, parent = f }); Ink.text({ text = L.who, size = 17, color = C.grey, pos = UO(20, 46), z = 5, parent = f })
		Ink.text({ text = Core.fmt(K.worth(G, "chess", math.min(i, 3), income(), i)) .. " Spirit Stones", size = 20, color = C.gold, anchor = V2(1, 0), pos = UO(544, 12), z = 5, parent = f }); if K.left(G, "chess") > 0 then Ink.text({ text = "and " .. L.jade .. " market jade", size = 17, color = JADE, anchor = V2(1, 0), pos = UO(544, 46), z = 5, parent = f }) end
		hit(st, W / 2, y, 560, 86, 20, function() level = i end)
	end
	T.line("The harder the table, the more a win is worth.")
	while not level do if not T.wait() then return end end
	st = T.fresh(); local L = K.CHESS[level]; local b, turn, sel, moves, letters, last = X.new(), 1, nil, {}, false, nil; local Q = 46; local ox, oy = 34, 32
	local function at(i) local r, c = X.rc(i); return ox + (c - 1) * Q, oy + (r - 1) * Q end
	local bd = round(rect(st, ox + 4 * Q, oy + 4.5 * Q, 8 * Q + 56, 9 * Q + 54, rgb(150, 112, 72), 1), UDim.new(0, 6)); new("UIGradient", { Rotation = 60, Color = ColorSequence.new(rgb(255, 255, 255), rgb(170, 160, 170)), Parent = bd })
	local LC, LW = rgb(56, 34, 26), Ink.isSmall(M.root) and 3 or 1.5; for r = 0, 9 do rect(st, ox + 4 * Q, oy + r * Q, 8 * Q, LW, LC, 2) end
	for c = 0, 8 do if c == 0 or c == 8 then rect(st, ox + c * Q, oy + 4.5 * Q, LW, 9 * Q, LC, 2) else rect(st, ox + c * Q, oy + 2 * Q, LW, 4 * Q, LC, 2); rect(st, ox + c * Q, oy + 7 * Q, LW, 4 * Q, LC, 2) end end
	for _, r in ipairs({ 1, 8 }) do for _, a in ipairs({ 45, -45 }) do rect(st, ox + 4 * Q, oy + r * Q, 2 * Q * 1.414, 1.2, LC, 2, 0.2, a) end end; Ink.text({ text = "楚 河          漢 界", size = 22, color = LC, outline = false, anchor = V2(0.5, 0.5), pos = UO(ox + 4 * Q, oy + 4.5 * Q), z = 2, parent = st })
	local layer = new("Frame", { Name = "Pieces", BackgroundTransparency = 1, Size = UO(W, H), ZIndex = 5, Parent = st }); local side = new("Frame", { Name = "Side", BackgroundTransparency = 1, Position = UO(446, 20), Size = UO(190, 440), ZIndex = 5, Parent = st })
	Ink.text({ text = L.name, size = 24, color = C.flame, z = 6, parent = side }); local info = V.para({ text = "", width = 186, size = 17, color = C.grey, z = 6, parent = side }); info.Position = UO(0, 38); info.AutomaticSize, info.Size, info.TextYAlignment = Enum.AutomaticSize.None, UO(186, 130), Enum.TextYAlignment.Top
	local LET = { "G", "A", "E", "H", "R", "C", "S" }
	local function draw()
		layer:ClearAllChildren()
		if last then for _, i in ipairs({ last // 100, last % 100 }) do local x, y = at(i); round(rect(layer, x, y, 44, 44, C.flame, 5, 0.72), UDim.new(0, 6)) end end
		for i = 1, 90 do local p = b[i]; if p ~= 0 then
			local x, y = at(i); local k = math.abs(p); local d = disc(layer, x, y, 41, rgb(240, 226, 196), 6); edge(d, i == sel and C.flame or p > 0 and rgb(176, 40, 34) or rgb(34, 30, 38), i == sel and 4 or 2)
			new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.SourceSansBold, TextSize = letters and 26 or 28, Text = letters and LET[k] or (p > 0 and X.RED or X.BLACK)[k], TextColor3 = p > 0 and rgb(176, 32, 28) or rgb(28, 24, 32), ZIndex = 7, Parent = d }):SetAttribute("InkSkip", true)
		end end
		for _, m in ipairs(moves) do local x, y = at(m % 100); if b[m % 100] ~= 0 then edge(round(rect(layer, x, y, 46, 46, C.white, 8, 1)), JADE, 3) else disc(layer, x, y, 16, JADE, 8, 0.15) end end
	end
	local want, whispers, leave = nil, 1 + math.floor(4 * math.max(K.ease(G, "qiAffinity"), K.ease(G, "perception") * 0.7)), false
	for i = 1, 90 do local x, y = at(i); hit(st, x, y, Q, Q, 20, function()
		if turn ~= 1 then return end
		for _, m in ipairs(moves) do if m % 100 == i then want = m; return end end
		if b[i] > 0 then sel = i; moves = X.moves(b, 1, i); play("wood", 1.5); info.Text = X.NAME[b[i]] .. ".  " .. X.RULE[b[i]] .. (#moves == 0 and "\n\nIt has nowhere to go." or "") else sel, moves = nil, {} end; draw()
	end) end
	local hint; hint = Ink.word({ text = "A whisper", value = "(" .. whispers .. ")", size = 20, bullet = true, color = GHOST, pos = UO(0, 268), z = 21, parent = side, onClick = function()
		if turn ~= 1 or whispers <= 0 then return end; whispers -= 1; hint.set("A whisper", "(" .. whispers .. ")"); if whispers <= 0 then hint.enable(false) end
		local m = X.think(table.clone(b), 1, 2, nil); if m then sel = m // 100; moves = { m }; draw(); play("bell", 1.4); info.Text = "Your Qi leans toward the " .. X.NAME[b[sel]] .. "." end end })
	Ink.word({ text = "Letters or signs", size = 20, bullet = true, color = C.grey, pos = UO(0, 316), z = 21, parent = side, onClick = function() letters = not letters; draw() end })
	Ink.word({ text = "Give up", size = 20, bullet = true, color = C.grey, pos = UO(0, 364), z = 21, parent = side, onClick = function() leave = true end })
	local seenAt, n = {}, 0; draw(); info.Text = "You are red, and you move first. Touch a piece."; T.line("Trap the enemy general.")
	while true do
		local m
		if turn == 1 then
			if #X.moves(b, 1) == 0 then return T.done(0, X.check(b, 1) and "Your general has nowhere left to stand. He lays his own down beside it, so that it won't be alone." or "You have no move left, and that is a loss as well. \"The quiet ones are the worst,\" he says.") end
			while not want do if leave then return T.done(0, "\"Good,\" he says. \"Knowing when is most of it.\"") end; if not T.wait() then return end end; m, want = want, nil
		else
			T.line(({ "He thinks with his whole face.", "He sips.", "He looks at the board for a while.", "He closes his eyes." })[level]); local t0, slice = os.clock(), os.clock(); if not T.wait(0.3) then return end; slice = os.clock()
			m = K.think(table.clone(b), -1, level, rnd, function() if os.clock() - slice > 0.012 then RunS.Heartbeat:Wait(); slice = os.clock() end end); M.thought = os.clock() - t0
			if not T.on() then return end
			if not m then return T.done(math.min(level, 3), ({ "The boy looks at the board, then at you, then at his grandfather, who is trying not to laugh.", "Sung puts the tea down. \"Again,\" he says. \"With the tea over there.\"", "He stands up, and bows, the short bow, between soldiers.", "Nobody speaks. Then General Sung turns his own general over, gently, and it takes him a moment to let go of it." })[level], level) end
			while os.clock() - t0 < 0.75 do if not T.wait() then return end end
		end
		sel, moves = nil, {}; local took = X.play(b, m); last = m; turn = -turn; n += 1; play("wood", took ~= 0 and 0.75 or 1); draw()
		if took ~= 0 then n = 0; seenAt = {} end
		if X.check(b, turn) then T.line(turn == 1 and "Your general is in danger." or "His general is in danger.", turn == 1 and RED or JADE); play("bell", 0.7) elseif turn == 1 then T.line("Your move.") end
		local key = table.concat(b, ",") .. turn; seenAt[key] = (seenAt[key] or 0) + 1
		if seenAt[key] >= 4 or n >= 100 then return T.done(0, "You go round and round. \"Even,\" says the old man, and tips the board. It's a draw, and nobody pays for a draw.") end
	end
end

-- ───────────────────────── THE PAGE
local CROWD = { "\"Not the green ones,\" somebody is saying. \"I said that, didn't I? I said not the green ones.\"", "A child is asleep under the noodle stall with her hand round somebody else's sword.", "The lantern over your head goes out. It thinks about it, and comes back.", "\"No flying. No fighting,\" reads the array. Under it, in chalk: \"No, not even you.\"", "An old man wins, and looks round for somebody to tell.", "Somebody has tied a red talisman to the drain. Nobody goes near the drain.", "\"I'm only looking,\" says a woman with four bags.", "The Pit-Master is singing to an egg. He stops when he sees you looking." }
function M.build()
	local root = V.scene(ctx.gui, "XInkMarket", { phone = 1.35, minW = 980 }); local EDGE = 0.34; M.root = root
	local function nw() return math.min(370, math.floor(root.Size.X.Offset * EDGE) - 78) end          -- the left column is narrow on a phone
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(190, 150, 200)), Parent = root.Ground }); root.Ground.BackgroundColor3 = rgb(24, 18, 34)
	local pic = V.painting(root, 1); pic.BackgroundTransparency = 1; pic.ImageTransparency = 1; pcall(function() local id = require(RS.XianArt).id("tab_market"); if id then pic.Image = id; pic.ImageTransparency = 0.45 end end)
	-- ghost-fire lanterns and talismans on their strings, and the one good lamp over the table
	local lamps = {}          -- the ones over the table go dark while you play
	for i, x in ipairs({ 0.05, 0.18, 0.3, 0.44, 0.58, 0.72, 0.87 }) do
		local len = 46 + (i * 53) % 70; local l = new("Frame", { Name = "Lantern", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(x, -0.02), Size = UO(50, len + 60), ZIndex = 2, Parent = root }); if x > EDGE then table.insert(lamps, l) end; rect(l, 25, len / 2, 1.5, len, C.dim, 2, 0.5)
		if i % 3 == 0 then local t = rect(l, 25, len + 26, 22, 56, RED, 2, 0.25); for n = 1, 3 do rect(t, 11, 10 + n * 12, 12 - n * 2, 2, rgb(40, 14, 16), 3, 0.2, n * 20 - 40) end else local gl = glow(l, 25, len + 20, 96, GHOST, 2, 0.965); local b = round(rect(l, 25, len + 20, 26, 34, GHOST, 3, 0.35), UDim.new(0.4, 0)); Ink.every(b, function(t) local k = 0.5 + 0.5 * math.sin(t * (2.3 + i * 0.4) + math.sin(t * 7 + i)); b.BackgroundTransparency = 0.3 + 0.35 * k; gl.Visible = k < 0.96 end) end
		Ink.every(l, function(t) l.Rotation = math.sin(t * 0.7 + i * 1.7) * 3 end)
	end
	Ink.motes(root, 14, { z = 2, color = GHOST, color2 = C.ember, alpha = 0.5 })
	V.cut(root, UDim.new(EDGE, 0), { z = 2, alpha = 0.25 })

	local left = V.box("Left", { Position = UO(44, 84), ZIndex = 5, Parent = root }, { V.list(nil, 2) })
	Ink.text({ text = "Lantern Market", size = 32, color = C.pure, order = 0, parent = left }); local purse = V.para({ text = "", width = nw(), size = 19, color = C.gold, order = 1, parent = left })
	local kinds = V.box("Kinds", { LayoutOrder = 2, Parent = left }, { V.list(nil, 0) }); local note = V.box("Note", { LayoutOrder = 3, Parent = left }, { V.list(nil, 7) })
	local list = V.scroll({ Name = "List", Position = U(EDGE, 40, 0, 84), Size = U(1 - EDGE, -84, 1, -156), ZIndex = 5, Parent = root }); V.list(nil, 0).Parent = list
	local caption = Ink.text({ name = "Crowd", text = "", size = 18, color = C.dim, anchor = V2(0.5, 1), pos = U(EDGE + (1 - EDGE) / 2, 0, 1, -30), z = 5, wrap = true, alignX = Enum.TextXAlignment.Center, auto = Enum.AutomaticSize.Y, sizeUDim = U(1 - EDGE, -100, 0, 0), parent = root })
	local area = new("Frame", { Name = "Area", BackgroundTransparency = 1, Position = U(EDGE, 24, 0, 70), Size = U(1 - EDGE, -48, 1, -140), ZIndex = 5, Visible = false, Parent = root }); glow(area, 0, 0, 640, C.ember, 1, 0.985).Position = UDim2.fromScale(0.5, 0.4)
	local words, mode, cur, token = {}, "games", nil, 0
	local show, sit, seat

	local function stop() token += 1; if cur then for _, c in ipairs(cur.conns) do c:Disconnect() end; cur.stage:Destroy(); cur = nil end; area.Visible = false end
	local function foot(t, col) caption.Text = t; caption.TextColor3 = col or C.grey end
	local function paint() purse.Text = ("%s Spirit Stones\n%d market jade"):format(Core.fmt(G.spiritStones or 0), K.num(G, "mk_jade")); for k, w in pairs(words) do w.choose(k == mode); w.label.TextColor3 = k == mode and C.pure or C.sub end end

	-- how to play. The first time you choose a game you see this before you sit down. over = the game underneath waits (chess), so you go back to the same board
	local function guide(g, over)
		local was = caption.Text; if not over then stop(); mode = "rules"; for _, l in ipairs(lamps) do l.Visible = false end end
		G.counters["mk_r_" .. g.id] = 1; area.Visible, kinds.Visible, list.Visible = false, false, true; list.CanvasPosition = V2(); V.clear(list); V.clear(note); caption.Text = ""
		Help.draw(list, g.id, math.floor(root.Size.X.Offset * (1 - EDGE)) - 120, Ink, V, { rect = rect, disc = disc, round = round, edge = edge, line = Ink.isSmall(root) and 2.5 or 1.5 })
		Ink.text({ text = g.name, size = 27, color = C.flame, order = 1, parent = note }); V.para({ text = g.who, width = nw(), size = 18, color = C.dim, order = 2, parent = note })
		V.para({ text = ("%s and %s help: %s."):format(K.STAT[g.stat], K.STAT[g.stat2], g.helps), width = nw(), size = 18, color = JADE, order = 3, parent = note })
		if over then Ink.word({ text = "Back to the board", size = 24, bullet = true, color = C.flame, order = 4, parent = note, onClick = function() list.Visible, area.Visible = false, true; seat(g); if caption.Text == "" then caption.Text = was end end })
		else Ink.word({ text = "Sit down and play", size = 24, bullet = true, color = C.flame, order = 4, parent = note, onClick = function() sit(g) end }); Ink.word({ text = "Back to the games", size = 21, bullet = true, color = C.grey, order = 5, parent = note, onClick = function() show("games") end }) end
	end
	M.guide = function(id) guide(K.BY[id]) end
	function seat(g)          -- the left column while you play
		V.clear(note)
		Ink.text({ text = g.name, size = 27, color = C.flame, order = 1, parent = note }); V.para({ text = g.who, width = nw(), size = 18, color = C.dim, order = 2, parent = note }); if not Ink.isSmall(root) then V.para({ text = g.say[rnd:NextInteger(1, #g.say)], width = nw(), size = 19, color = C.speaker, order = 3, parent = note }) end; V.para({ text = g.how, width = nw(), size = 19, color = C.grey, order = 4, parent = note })
		V.para({ text = ("%s %d and %s %d help: %s."):format(K.STAT[g.stat], lv(g.stat), K.STAT[g.stat2], lv(g.stat2), g.helps), width = nw(), size = 18, color = JADE, order = 5, parent = note })
		Ink.word({ text = "How to play", size = 21, bullet = true, color = C.gold, order = 6, parent = note, onClick = function() guide(g, g.id == "chess") end })
		Ink.word({ text = "Leave the table", size = 21, bullet = true, color = C.grey, order = 7, parent = note, onClick = function() show("games") end })
	end

	function sit(g)          -- sit down at a game
		stop(); murmur(0.03); mode = "play"; for _, l in ipairs(lamps) do l.Visible = false end; list.Visible, area.Visible = false, true; caption.Text = ""; local sm = Ink.isSmall(root); area.Position, area.Size = U(EDGE, sm and 6 or 24, 0, sm and 58 or 70), U(1 - EDGE, sm and -20 or -48, 1, sm and -112 or -140)
		local my = token; local T = { conns = {} }; cur = T; local sc; kinds.Visible = false
		T.stage = new("Frame", { Name = "Table", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UO(W, H), ZIndex = 5, Parent = area }); sc = new("UIScale", { Parent = T.stage })
		local function fit() local us = root.UIScale.Scale; sc.Scale = math.clamp(math.min(area.AbsoluteSize.X / us / W, area.AbsoluteSize.Y / us / H), 0.3, 1.35) end; fit(); table.insert(T.conns, area:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
		function T.on() return token == my and root.Visible end
		function T.fresh() T.stage:ClearAllChildren(); sc = new("UIScale", { Parent = T.stage }); fit(); return T.stage end
		function T.step(fn) table.insert(T.conns, RunS.RenderStepped:Connect(function(dt) if T.on() then fn(dt) end end)) end
		function T.keep(c) table.insert(T.conns, c) end
		function T.wait(s) local t0 = os.clock(); repeat RunS.RenderStepped:Wait() until not T.on() or os.clock() - t0 >= (s or 0); return T.on() and math.min(0.1, os.clock() - t0) or nil end
		T.line = foot
		function T.done(grade, line, level)
			if not T.on() then return end
			token += 1; my = token; for _, c in ipairs(T.conns) do c:Disconnect() end; T.conns = {}; fit()
			local veil = new("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = C.ink, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 30, Parent = T.stage }); Ink.tween(veil, 0.4, { BackgroundTransparency = 0.18 }); caption.Text = ""
			if grade > 0 then
				local got, full = K.pay(G, g.id, grade, income(), level); play("coin"); changed(); say(veil, K.GRADE[grade], W / 2, 110, 40, C.flame, 31)
				say(veil, "+" .. Core.fmt(got[1][2]) .. " Spirit Stones" .. (got[2] and ("     +" .. got[2][2] .. " market jade") or ""), W / 2, 164, 24, C.gold, 31); if not full then say(veil, "You've had today's three full prizes here. This one is mostly for fun.", W / 2, 196, 17, C.dim, 31) end
				Ink.ripple(veil, UO(W / 2, 110), 260, C.gold, 31)
			else say(veil, "Not this time", W / 2, 120, 38, C.grey, 31); say(veil, "It cost you nothing.", W / 2, 166, 20, C.dim, 31) end
			say(veil, line or "", W / 2, 256, 21, C.white, 31, 540); paint()
			Ink.word({ text = "Play again", size = 25, bullet = true, color = C.flame, anchor = V2(0.5, 0.5), pos = UO(W / 2 - 120, 390), z = 32, parent = veil, onClick = function() sit(g) end }); Ink.word({ text = "Walk on", size = 25, bullet = true, color = C.grey, anchor = V2(0.5, 0.5), pos = UO(W / 2 + 120, 390), z = 32, parent = veil, onClick = function() show("games") end })
			M.last = { id = g.id, grade = grade, level = level }
		end
		seat(g)
		paint(); task.spawn(function() local ok, e = pcall(PLAY[g.id], T); if not ok then warn("XianMarket " .. g.id .. ": " .. tostring(e)); if token == my then show("games") end end end)
	end
	M.sit = function(id) sit(K.BY[id]) end

	function show(m)
		if m == "rules" then m = "games" end; stop(); murmur(0.2); for _, l in ipairs(lamps) do l.Visible = true end; if m ~= mode then list.CanvasPosition = V2() end; mode = m; list.Visible, kinds.Visible = true, true; V.clear(list); V.clear(note); paint(); local w = math.floor(root.Size.X.Offset * (1 - EDGE)) - 110; foot(CROWD[rnd:NextInteger(1, #CROWD)], C.dim)
		if m == "games" then
			V.para({ text = "Everything here is free to play, and nothing you own is ever at stake. Win by watching, timing and thinking. A trained body helps.", width = nw(), size = 18, color = C.grey, order = 1, parent = note })
			if Shell.N and Shell.N.open(G, "body") then Ink.word({ text = "Train your body", size = 20, bullet = true, color = JADE, order = 2, parent = note, onClick = function() Shell.open("body") end }) end
			local eggs = 0; for _, l in ipairs(K.BEAST) do for _, b in ipairs(l) do if K.num(G, "mk_e_" .. b) > 0 then eggs += 1 end end end; if eggs > 0 then V.para({ text = eggs .. " of 12 beasts hatched", width = nw(), size = 18, color = C.gold, order = 3, parent = note }) end
			V.bullet({ text = "How to play", detail = "The rules of every game, step by step", size = 24, width = w, order = 0, parent = list, onClick = function() show("help") end })
			for i, g in ipairs(K.GAMES) do
				local n = K.left(G, g.id); local prize = g.id == "chess" and ("Up to " .. Core.fmt(K.worth(G, "chess", 3, income(), 4))) or ("Up to " .. Core.fmt(K.worth(G, g.id, 3, income())))
				V.bullet({ text = g.name, detail = ("%s.  %s and %s help.\n%s Spirit Stones.  %s."):format(g.who, K.STAT[g.stat], K.STAT[g.stat2], prize, n > 0 and (n .. (n == 1 and " full prize left today" or " full prizes left today")) or "today's full prizes are won"), size = 24, width = w, order = i, parent = list, onClick = function() if K.num(G, "mk_r_" .. g.id) == 0 then guide(g) else sit(g) end end })
			end
		elseif m == "help" then
			V.para({ text = "Choose a game to read its rules. " .. Help.PRIZE, width = nw(), size = 18, color = C.grey, order = 1, parent = note }); Ink.word({ text = "Back to the games", size = 21, bullet = true, color = C.grey, order = 2, parent = note, onClick = function() show("games") end })
			for i, g in ipairs(K.GAMES) do V.bullet({ text = g.name, detail = Help.RULES[g.id][1][2], size = 24, width = w, order = i, parent = list, onClick = function() guide(g) end }) end
		elseif m == "stall" then
			V.para({ text = "Named goods at fixed prices. What it says is what you get. Market jade is only won at the games. The shelves fill up again every day.", width = nw(), size = 18, color = C.grey, order = 1, parent = note })
			for i, s in ipairs(K.STOCK) do
				local p, n = K.price(G, s), K.stockLeft(G, s); local have = s.cur == "jade" and K.num(G, "mk_jade") or tonumber(G.spiritStones) or 0
				V.bullet({ text = s.name .. ('   <font size="19" color="%s">%s</font>'):format(s.cur == "jade" and "#78d6a0" or "#e8c680", s.cur == "jade" and (p .. " market jade") or (Core.fmt(p) .. " Spirit Stones")), detail = s.what .. ".  " .. (n > 0 and (n .. " left today") or "Sold out until tomorrow") .. ((n > 0 and have < p) and ".  You can't afford it yet" or ""), size = 23, width = w, order = i, parent = list, dim = n <= 0 or have < p, onClick = function()
					local ok, why = K.buy(G, s.id); if ok then play("coin"); changed(); P.toast(s.name .. ": " .. s.what, C.gold) else P.toast(why, RED) end; local at = list.CanvasPosition; show("stall"); list.CanvasPosition = at end })
			end
		else
			V.para({ text = "He stands where the light doesn't. He buys herbs at seven tenths of what they're worth, and asks nothing. \"I ask nothing,\" he says. \"That's the other three tenths.\"", width = nw(), size = 18, color = C.grey, order = 1, parent = note })
			local a, any = G.alchemy and G.alchemy.ingredients or {}, 0; local hs = {}; for h in pairs(K.HERBS) do if (a[h] or 0) >= 1 then table.insert(hs, h) end end; table.sort(hs, function(x, y) return K.HERBS[x] < K.HERBS[y] end)
			for i, h in ipairs(hs) do any += 1; V.bullet({ text = ("%s   <font size=\"19\" color=\"#c9d2da\">you have %d</font>"):format(h, a[h]), detail = "Sell one for " .. Core.fmt(K.fencePrice(G, h)) .. " Spirit Stones", size = 23, width = w, order = i, parent = list, onClick = function() local got = K.fence(G, h); if got > 0 then play("coin"); changed(); P.toast("+" .. Core.fmt(got) .. " Spirit Stones", C.gold) end; local at = list.CanvasPosition; show("fence"); list.CanvasPosition = at end }) end
			if any == 0 then V.para({ text = "You have no herbs. He looks at your hands, and then past you, as if you had already gone.", width = w, size = 21, color = C.grey, order = 1, parent = list }) end
		end
	end
	M.show = function(m) show(m) end
	for i, k in ipairs({ { "stall", "The stall" }, { "games", "The games" }, { "fence", "The Fence" } }) do words[k[1]] = Ink.word({ text = k[2], size = 25, bullet = true, color = C.sub, order = i, h = 44, parent = kinds, onClick = function() show(k[1]) end }) end
	task.spawn(function() while root.Parent do task.wait(11); if root.Visible and mode ~= "play" and mode ~= "rules" then foot(CROWD[rnd:NextInteger(1, #CROWD)], C.dim) end end end)
	root:GetPropertyChangedSignal("Visible"):Connect(function() if not root.Visible then stop(); murmur(0); mode = "games"; pcall(changed) end end)
	Shell.addScene("market", { root = root, show = function() show(mode == "play" and "games" or mode) end })
	-- and a way in from the Rolls page, where you'd look for it
	task.spawn(function()
		local rolls = ctx.gui:WaitForChild("XInkRolls", 60); local ks = rolls and rolls:WaitForChild("Kinds", 10); if not ks then return end
		Ink.word({ name = "Merchant", text = "Merchant", size = 26, bullet = true, color = C.gold, order = 9, h = 46, parent = ks, onClick = function() Shell.open("market") end })
	end)
end

function M.start(c)
	ctx = c; G = c.G; Shell, P, Core = require(RS:WaitForChild("XianInkShell")), require(RS:WaitForChild("XianPanels")), require(RS:WaitForChild("XianCore"))
	if not c.tabPanels.market then require(RS:WaitForChild("XianHome")).page(c, "market") end
	M.build()
end
return M
