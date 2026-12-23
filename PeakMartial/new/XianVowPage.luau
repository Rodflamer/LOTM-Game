-- XianVowPage (v28 part 62): the Breath & Vow page under Cultivate, and the two lines that lead to it from the Cultivate page. The rules are in XianVows.
local RS, RunS, UIS, SS = game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("SoundService")
local Ink, V, R = require(RS:WaitForChild("XianInk")), require(RS:WaitForChild("XianInkViews")), require(RS:WaitForChild("XianVows"))
local L, O = require(RS:WaitForChild("XianLoad")), require(RS:WaitForChild("XianOaths"))          -- part 63
local C, new = Ink.C, Ink.new
local M = {}
local V2, UO, rgb = Vector2.new, UDim2.fromOffset, Color3.fromRGB
local JADE, RED = rgb(126, 226, 178), rgb(235, 110, 96)
local ctx, G, Shell
local rnd = Random.new()
local EDGE = 0.36
local SIZE = 440          -- the breathing circle's own square; it is scaled to the room there is
local function rad(r) return 46 + r * 160 end

local bell
local function ring(speed)
	local ok, m = pcall(function() return require(RS.XianMusic).muted(G) end); if ok and m then return end
	bell = bell or new("Sound", { Name = "BreathBell", SoundId = "rbxassetid://9114059172", Volume = 0.25, Parent = SS }); bell.PlaybackSpeed = speed; bell.TimePosition = 0; bell:Play()
end
local function disc(par, name, col, z, a) return new("Frame", { Name = name, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = col, BackgroundTransparency = a or 0, ZIndex = z, Parent = par }, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) }) end
local function size(o, r) o.Size = UO(r * 2, r * 2) end
local function pick(t, last) local i = rnd:NextInteger(1, #t); if #t > 1 and i == last then i = i % #t + 1 end; return t[i], i end
local function willLine() local ok, t = pcall(function() local W = require(RS.XianWill); local w, st = W.get(G), W.stage(G); local nx = W.STAGES[st + 1]; return ("Will: %s, %d%s"):format(W.STAGES[st][1], w.s, nx and " of " .. nx[2] or ""), W.ready(G) end); return ok and t or "Will" end
local function ready() local ok, r = pcall(function() return require(RS.XianWill).ready(G) end); return ok and r end
local function save() for _, f in ipairs({ ctx.updateSidebar, ctx.saveG }) do pcall(f) end end

function M.build()
	local root = V.scene(ctx.gui, "XInkBreath", { phone = 1.35, minW = 940 }); M.root = root
	root.Ground.BackgroundColor3 = rgb(12, 17, 22)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(150, 190, 200)), Parent = root.Ground })
	Ink.motes(root, 10, { z = 2, color = JADE, color2 = C.ember, alpha = 0.6 })
	V.cut(root, UDim.new(EDGE, 0), { z = 2, alpha = 0.25 })
	local function nw() return math.min(380, math.floor(root.Size.X.Offset * EDGE) - 78) end
	local left = V.box("Left", { Position = UO(44, 84), ZIndex = 5, Parent = root }, { V.list(nil, 2) })
	Ink.text({ text = "Train your Will", size = 32, color = C.pure, order = 0, parent = left })
	local will = V.para({ name = "Will", text = "", width = nw(), size = 19, color = C.gold, order = 1, parent = left })
	local kinds = V.box("Kinds", { LayoutOrder = 2, Parent = left }, { V.list(nil, 0) })
	local note = V.box("Note", { LayoutOrder = 3, Parent = left }, { V.list(nil, 8) })
	local list = V.scroll({ Name = "List", Position = UDim2.new(EDGE, 40, 0, 84), Size = UDim2.new(1 - EDGE, -84, 1, -120), ZIndex = 5, Parent = root }); V.list(nil, 4).Parent = list
	local area = new("Frame", { Name = "Area", BackgroundTransparency = 1, Position = UDim2.new(EDGE, 20, 0, 64), Size = UDim2.new(1 - EDGE, -40, 1, -180), ZIndex = 5, Parent = root })
	local say = Ink.text({ name = "Say", text = "", size = 20, color = C.grey, anchor = V2(0.5, 1), pos = UDim2.new(EDGE + (1 - EDGE) / 2, 0, 1, -22), z = 6, wrap = true, alignX = Enum.TextXAlignment.Center, auto = Enum.AutomaticSize.Y, sizeUDim = UDim2.new(1 - EDGE, -90, 0, 0), parent = root })

	-- ───── the circle
	local stage = new("Frame", { Name = "Circle", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UO(SIZE, SIZE), ZIndex = 5, Parent = area }); local sc = new("UIScale", { Parent = stage })
	local function fit() local us = math.max(0.01, root.UIScale.Scale); sc.Scale = math.clamp(math.min(area.AbsoluteSize.X, area.AbsoluteSize.Y) / us / SIZE, 0.3, 1.25) end
	fit(); area:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	local halo = disc(stage, "Halo", JADE, 5, 0.94); size(halo, 214)
	local outer, inner = disc(stage, "Outer", rgb(58, 104, 100), 6, 0.25), disc(stage, "Inner", rgb(13, 19, 24), 7)
	local mine = disc(stage, "Mine", C.flame, 9, 1); local line = new("UIStroke", { Color = C.flame, Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = mine })
	local clock = Ink.text({ name = "Clock", text = "", size = 34, color = C.pure, anchor = V2(0.5, 0.5), pos = UDim2.new(0.5, 0, 0.5, -4), z = 10, parent = stage })
	local under = Ink.text({ name = "Under", text = "", size = 17, color = C.dim, anchor = V2(0.5, 0.5), pos = UDim2.new(0.5, 0, 0.5, 22), z = 10, parent = stage })
	local calmBack = new("Frame", { Name = "Calm", BorderSizePixel = 0, BackgroundColor3 = C.track, AnchorPoint = V2(0.5, 1), Position = UDim2.new(EDGE + (1 - EDGE) / 2, 0, 1, -104), Size = UO(300, 8), ZIndex = 6, Parent = root })
	local calm = new("Frame", { Name = "Fill", BorderSizePixel = 0, BackgroundColor3 = JADE, Size = UDim2.fromScale(1, 1), ZIndex = 7, Parent = calmBack })
	local press = new("TextButton", { Name = "Press", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = area })

	local mode, sit, held, lastEnd, lastJolt, words = "breath", nil, false, nil, nil, {}
	local show
	local function draw(s) size(outer, rad(s.c + s.w)); size(inner, math.max(4, rad(s.c - s.w))); size(mine, rad(s.r)); calm.Size = UDim2.fromScale(math.clamp(s.calm, 0, 1), 1); calm.BackgroundColor3 = s.calm > 0.5 and JADE or s.calm > 0.25 and C.ember or RED end
	local function tell(t, col) say.Text = t; say.TextColor3 = col or C.grey end
	local function idle(t, col) clock.Text = "Begin"; under.Text = "press and hold"; tell(t or "Press and hold to breathe in. Let go to breathe out. Keep the bright ring inside the pale one.", col) end
	local function side()          -- the left column
		will.Text = willLine() .. (ready() and "\nReady to grow. Look for the choice in your next main chapter." or "")
		for k, w in pairs(words) do w.choose(k == mode); w.label.TextColor3 = k == mode and C.pure or C.sub end
		V.clear(note); local s = R.get(G)
		local function p(t, col, o) V.para({ text = t, width = nw(), size = 18, color = col or C.dim, order = o, parent = note }) end
		if mode == "breath" then
			local n = R.sitsLeft(G)
			p(n > 0 and ("%d of %d sittings left today"):format(n, R.SITS) or "No sittings left today. You can still practise.", n > 0 and JADE or C.ember, 1)
			p(("Stay steady for %d, %d, %d or %d seconds: Will +%d, +%d, +%d or +%d."):format(R.MARKS[1], R.MARKS[2], R.MARKS[3], R.MARKS[4], R.GAIN[1], R.GAIN[2], R.GAIN[3], R.GAIN[4]), C.grey, 2)
			local e = math.floor(tonumber(G.body and G.body.endurance) or 1)
			p(e > 1 and ("Endurance %d helps: a slip costs you %d%% less."):format(e, math.floor(R.B.help(G) * 40 + 0.5)) or "Train Endurance under Body, and slips cost you less.", C.dim, 3)
			if s.best > 0 then p(("Your longest: %d seconds"):format(s.best), C.gold, 4) end
		elseif mode == "load" then
			local on, l = L.worn(G), L.get(G); p("Wear them while you cultivate. Your Qi comes in slower, and your Will grows.", C.grey, 1)
			if on then p(l.got >= on.cap and "Today's Will from weights is all yours." or ("Today: Will +%d of %d"):format(l.got, on.cap), l.got >= on.cap and C.ember or JADE, 2); if l.got < on.cap then p(("%d more breaths to the next"):format(on.every - l.n), C.dim, 3) end end
			if l.all > 0 then p(("Will from weights so far: %d"):format(l.all), C.gold, 4) end
		elseif mode == "word" then
			local o = O.get(G); p("Promises to other people, and the offers you've turned down.", C.grey, 1)
			if o.kept + o.broke > 0 then p(("Kept %d, broken %d"):format(o.kept, o.broke), C.gold, 2) end; if o.no + o.took > 0 then p(("Easy power: refused %d, taken %d"):format(o.no, o.took), C.gold, 3) end
		else
			p(("One promise a day. Keep it: Will +%d. Break it: Will %d."):format(R.reward(G), R.BREAK), C.grey, 1)
			p("Days in a row add up to 4 more.", C.dim, 2)
			if s.streak > 0 then p(("%d in a row"):format(s.streak), C.gold, 3) end
			if s.kept + s.lost > 0 then p(("Kept %d, broken %d"):format(s.kept, s.lost), C.dim, 4) end
		end
	end
	local function finish()
		local s = sit; if not s then return end
		sit, held = nil, false; local n, g, vow = R.sat(G, s.t); local t; t, lastEnd = pick(R.ENDS[g], lastEnd)
		ring(g >= 4 and 0.8 or 1); clock.Text = ("%d s"):format(math.floor(s.t + 0.05)); under.Text = "again?"
		tell((n > 0 and "Will +" .. n .. ".  " or g == 0 and "Not long enough to count.  " or "Practice.  ") .. t .. (vow and "  Vow kept: Will +" .. vow.n .. "." or ""), n > 0 and JADE or C.grey)
		s.calm = math.max(0, s.calm); draw(s); if g > 0 then Ink.ripple(area, UDim2.fromScale(0.5, 0.5), 1.4, JADE, 6) end
		M.ended = os.clock(); side(); save()
	end
	local function start() sit = R.B.new(R.B.help(G)); under.Text = ""; tell(""); ring(1.3); M.sit = sit end
	local function down() if not root.Visible or mode ~= "breath" then return end; if not sit then if os.clock() - (M.ended or -9) < 0.8 then return end; start() end; held = true end
	press.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then down() end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch or i.KeyCode == Enum.KeyCode.Space then held = false end end)
	UIS.InputBegan:Connect(function(i) if i.KeyCode == Enum.KeyCode.Space and not UIS:GetFocusedTextBox() then down() end end)
	UIS.WindowFocusReleased:Connect(function() held = false end)
	RunS.RenderStepped:Connect(function(dt)
		if not sit then return end
		if not root.Visible then sit, held = nil, false; return end          -- you walked off: it doesn't count, and costs nothing
		local on = R.B.step(sit, dt, held, function() return rnd:NextNumber() end)
		draw(sit); line.Color = sit.inside and C.flame or RED
		clock.Text = tostring(math.floor(sit.t)); local up = math.sin(sit.ph) > 0; under.Text = up and "in" or "out"
		if sit.hit then sit.hit = nil; local t; t, lastJolt = pick(R.JOLT, lastJolt); tell(t, C.ember) end
		if not on then finish() end
	end)

	-- ───── the vow
	local asked, loads, word
	local function vows(res)
		V.clear(list); list.CanvasPosition = V2(); local w = math.floor(root.Size.X.Offset * (1 - EDGE)) - 120; local o = 0
		local function p(t, z, col) o += 1; return V.para({ text = t, width = w, size = z, color = col, order = o, parent = list }) end
		local function b(t, d, col, fn) o += 1; V.bullet({ text = t, detail = d, size = 24, width = w, color = col, order = o, parent = list, onClick = fn }) end
		if res then p(res.line, 21, res.ok and JADE or C.grey); p(("Will %s%d"):format(res.n > 0 and "+" or "", res.n), 19, C.gold) end
		local v, s = R.current(G)
		if v then
			p("Today you promised:", 19, C.dim); p(v.name, 32, C.pure); p(v.what, 20, C.grey); p(R.progress(G), 20, JADE)
			p(v.bad and "A choice that would break it says so before you press it." or v.sit and "The circle is under Breath." or "Make your choices in the story as you always do.", 18, C.dim)
			if v.sit then b("Sit down now", nil, C.flame, function() show("breath") end) end
			if asked then b("Yes, let go of it", ("Will %d, and your days in a row start again. You can't promise anything else today."):format(R.DROP), RED, function() asked = false; local r = R.finish(G, nil, false, true); save(); side(); vows(r) end); b("No. I said I would.", nil, C.flame, function() asked = false; vows() end)
			else b("Let go of it", ("Costs %d Will. Breaking it costs %d."):format(-R.DROP, -R.BREAK), C.sub, function() asked = true; vows() end) end
		elseif R.canTake(G) then
			p("Promise yourself something small.", 26, C.pure); p("Nobody is listening. That's rather the point.", 19, C.dim)
			for _, x in ipairs(R.offers(G)) do b(x.name, x.what .. (x.need and "" or not x.sit and (" For your next %d choices in the story."):format(x.n) or ""), C.flame, function() if R.take(G, x.id) then ring(0.9); save(); side(); vows() end end) end
			p("Second Thoughts takes back a choice. It doesn't mend a promise.", 17, C.dim)
		else p("That was today's.", 26, C.pure); p("There'll be three new ones tomorrow. One a day is as many as most people can keep.", 19, C.dim) end
	end
	-- ───── part 63: training weights, and the promises you've made in the story
	local function page() V.clear(list); list.CanvasPosition = V2(); local w = math.floor(root.Size.X.Offset * (1 - EDGE)) - 120; local o = 0
		return function(t, z, col) o += 1; return V.para({ text = t, width = w, size = z, color = col, order = o, parent = list }) end, function(t, d, col, fn, dim) o += 1; V.bullet({ text = t, detail = d, size = 24, width = w, color = col, order = o, dim = dim, parent = list, onClick = fn }) end
	end
	local function changed() for _, f in ipairs({ ctx.recalcMult, ctx.updateArt }) do pcall(f) end; save(); side() end
	function loads()
		local p, b = page(); local on = L.worn(G); p(on and "You're wearing: " .. on.name or "You aren't wearing any.", 26, C.pure)
		if on then b("Take them off", "Your Qi goes back to its full speed at once.", C.flame, function() L.wear(G, nil); changed(); loads() end) end
		for _, x in ipairs(L.LIST) do local can = L.can(G, x); if x ~= on then
			b(x.name, ("%s\nQi x%s.  Will +1 every %d breaths of cultivation, up to %d a day.%s"):format(x.what, tostring(x.qi), x.every, x.cap, can and "" or ("  Needs Endurance %d; yours is %d."):format(x.need, L.endurance(G))), C.flame, function() if L.wear(G, x.id) then ring(0.7); changed(); loads() elseif Shell.N and Shell.N.open(G, "body") then Shell.open("body") end end, not can)
		end end
	end
	function word()
		local p, b = page(); local s = O.get(G)
		if s.open then local what, who = O.what(s.open.key); p("You promised " .. who:sub(1, 1):lower() .. who:sub(2) .. ":", 19, C.dim); p(what .. ".", 28, C.pure); p("It'll come back to you on the road, and it won't pick a good moment. What you do then is up to you.", 20, C.grey)
		else p("You haven't promised anybody anything.", 26, C.pure); p("Now and then in the story, somebody will ask you to. You can always say no.", 20, C.grey) end
		p(("Keep your word: Will +%d or +%d.  Break it: Will %d."):format(O.GAIN.keep, O.GAIN.best, O.GAIN.broke), 19, JADE)
		p("Easy power", 26, C.pure); p("Somebody will offer you a great deal for very little, too. The power's real.", 20, C.grey); p(("Turn it down: Will +%d.  Find another way: Will +%d.  Take it: Will %d."):format(O.GAIN.refuse, O.GAIN.turn, O.GAIN.take), 19, JADE)
	end
	function show(k)
		mode = k; sit, held, asked = nil, false, false; local br = k == "breath"
		area.Visible, calmBack.Visible, say.Visible, list.Visible = br, br, br, not br
		if br then draw(R.B.new()); idle() elseif k == "load" then loads() elseif k == "word" then word() else vows() end; side()
	end
	M.show = show
	words.breath = Ink.word({ name = "Breath", text = "Breath", size = 25, bullet = true, order = 1, h = 44, parent = kinds, onClick = function() show("breath") end })
	words.load = Ink.word({ name = "Load", text = "Weights", size = 25, bullet = true, order = 3, h = 44, parent = kinds, onClick = function() show("load") end })
	words.word = Ink.word({ name = "Word", text = "Your word", size = 25, bullet = true, order = 4, h = 44, parent = kinds, onClick = function() show("word") end })
	words.vow = Ink.word({ name = "Vow", text = "Vow", size = 25, bullet = true, order = 2, h = 44, parent = kinds, onClick = function() show("vow") end })
	Shell.addScene("steady", { root = root, show = function() show(M.want or mode); M.want = nil end })

	-- the way in, on the Cultivate page itself
	task.spawn(function()
		local page = ctx.gui:WaitForChild("XInkCultivate", 90); local act = page and page:WaitForChild("Act", 10); if not act then return end
		local function go(k) return function() M.want = k; Shell.open("steady") end end
		local a = Ink.word({ name = "BreathWay", text = "Hold a breath", value = "", size = 21, color = C.grey, valueColor = C.gold, order = -2, parent = act, onClick = go("breath") })
		local v = Ink.word({ name = "VowWay", text = "Today's vow", value = "", size = 21, color = C.grey, valueColor = C.gold, order = -1, parent = act, onClick = go("vow") })
		local ld = Ink.word({ name = "LoadWay", text = "Weights", value = "", size = 21, color = C.grey, valueColor = C.gold, order = 0, parent = act, onClick = go("load") })
		local function fresh()
			if not page.Visible then return end
			local n = R.sitsLeft(G); a.set("Hold a breath", n > 0 and n .. " left" or "Done")
			local cur, s = R.current(G); v.set("Today's vow", cur and s.left .. " to go" or R.canTake(G) and "None yet" or "Done")
			local on = L.worn(G); ld.set("Weights", on and ("Qi x" .. on.qi) or "None")
		end
		page:GetPropertyChangedSignal("Visible"):Connect(fresh); fresh()
	end)
end

function M.start(c)
	ctx = c; G = c.G; Shell = require(RS:WaitForChild("XianInkShell"))
	if not c.tabPanels.steady then require(RS:WaitForChild("XianHome")).page(c, "steady") end
	M.build()
end
return M
