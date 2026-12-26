-- XianMusic (v28 part 54): the score. One track at a time, faded in and out. What plays follows, in this order:
--   the fight you are in (duel, or epic when it is going badly or the foe is far above you), what the chapter is about
--   (grim, tense, chase, eerie, mystery, sorrow, tender, hope, triumph, heaven, calm: read from its own words), and then the place.
-- Free Creator Store music, by id: { id, loudness measured in the game }, so every track sits at the same level.
-- G.counters.musicPct (0 to 100) and G.counters.musicMute are kept with the save; both are in Settings.
-- So are soundPct and soundMute, for the sounds of a fight (XianFightSound); they are only kept here, beside the music's.
local RS, SS, Tween, Players = game:GetService("ReplicatedStorage"), game:GetService("SoundService"), game:GetService("TweenService"), game:GetService("Players")
local M = {}
M.TRACKS = {
	-- places
	town = { { 86013843214614, 124 }, { 130497568169440, 150 }, { 128490631579488, 150 } },
	road = { { 93077635280217, 122 }, { 91777820873800, 150 }, { 79744810541810, 150 } },
	wild = { { 115335972203212, 236 }, { 124688300753461, 150 } },
	peak = { { 86279612648826, 322 }, { 113780446812530, 150 } },
	water = { { 96296618101706, 150 }, { 100459581939648, 150 } },
	ruin = { { 71281395165080, 196 }, { 72757633968527, 110 } },
	deep = { { 1842083922, 26 }, { 1842084891, 45 } },
	void = { { 1842084891, 45 }, { 1840777443, 26 } },
	war = { { 109925170637787, 141 }, { 85773471616697, 124 } },
	home = { { 105295183348263, 150 }, { 134890152734685, 259 } },
	-- scenes
	grim = { { 1837630684, 121 }, { 1846865440, 96 }, { 1841041776, 252 } },
	tense = { { 1843821342, 170 }, { 1843867230, 75 }, { 1843736088, 57 } },
	chase = { { 1848090337, 212 }, { 1847683499, 203 }, { 1842956488, 270 } },
	eerie = { { 1841595283, 41 }, { 92503519122743, 214 } },
	mystery = { { 73731220283940, 134 }, { 1848354327, 71 } },
	sorrow = { { 126606412005305, 103 }, { 108175435079333, 157 }, { 138629065241702, 164 }, { 1837163693, 93 } },
	tender = { { 128713897966405, 184 }, { 92442052211886, 259 }, { 129707408234435, 210 } },
	hope = { { 84002131639340, 64 }, { 73452033739655, 109 } },
	triumph = { { 1843533344, 114 }, { 85166948070495, 111 } },
	rise = { { 1843533344, 114 }, { 1837945639, 198 } },
	heaven = { { 1840764603, 86 }, { 104183559378650, 183 } },
	calm = { { 95926177657638, 150 }, { 134890152734685, 259 } },
	-- fights
	duel = { { 91628804945837, 137 }, { 74553068502659, 92 }, { 9038221558, 94 }, { 1848179325, 167 } },
	epic = { { 9046674561, 123 }, { 9038214603, 190 }, { 9046414224, 92 }, { 1839772553, 229 }, { 1839526371, 293 }, { 91572314653289, 148 } },
	won = { { 1837945639, 198 }, { 1843533344, 114 } },
	ending = { { 94670318320622, 120 } },
	-- the fights of XianFight: one piece for the bout, another when it is one round each
	battle = { { 91628804945837, 137 }, { 74553068502659, 92 } },
	last = { { 91572314653289, 148 } },
}
M.TRACKS.lost = M.TRACKS.sorrow          -- after a lost bout; a mood of its own, so it ends as soon as the fight is left
-- how loud each mood should be beside the others
M.LEVEL = { battle = 1.05, last = 1.15, lost = 0.85, duel = 1.05, epic = 1.3, chase = 1.05, war = 0.95, won = 1, triumph = 1.05, grim = 0.9, tense = 0.8, eerie = 0.75, void = 0.7, deep = 0.7, calm = 0.75, tender = 0.8, sorrow = 0.85, mystery = 0.8, home = 0.75 }
M.MAX = 0.45
local FADE = 2.5
-- what a chapter is about, from the words in it. Two of them, or one in the title, and its music leaves the place for the scene.
M.WORDS = {
	{ "chase", { "chase", "pursu", "hunters", "run!", "you run", "flee", "fleeing", "behind you, closer", "gaining on", "hoofbeats", "escape" } },
	{ "grim", { "corpse", "slaughter", "massacre", "murder", "blood on", "black blood", "burned to", "burning village", "executed", "torture", "devour", "poison", "assassin", "ambush", "kill you", "will die", "going to die", "the dead lie", "no survivors", "knife", "hunger", "cruel", "enslave", "screaming", "threat" } },
	{ "tense", { "too quiet", "holds its breath", "hold your breath", "nobody moves", "surrounded", "trap", "watching you", "being followed", "blades out", "hand on", "demand", "ultimatum", "siege", "warning", "betray", "traitor", "spy", "one wrong", "choose", "deadline", "danger", "war ", "enemy", "enemies", "threaten", "refuse", "blade", "price" } },
	{ "eerie", { "ghost", "haunt", "whisper", "shadow", "grave", "coffin", "no reflection", "wrong with", "nobody has lived", "empty eyes", "bones", "tomb", "demon", "possess", "cold hand", "should not be" } },
	{ "mystery", { "sealed", "secret", "riddle", "ancient", "script", "nobody knows", "strange", "forgotten", "record", "archive", "formation", "hidden", "map ", "clue", "ten thousand years" } },
	{ "sorrow", { "grief", "mourn", "weep", "wept", "tears", "funeral", "buried", "farewell", "never see", "is dead", "died", "alone now", "goodbye", "loss", "too late", "regret", "ashes", "miss them", "orphan", "tablet" } },
	{ "tender", { "kiss", "holds your hand", "your hand in", "in love", "loves you", "love you", "beside you all night", "leans against you", "blush", "red thread", "marry", "wedding", "tenderly", "gently" } },
	{ "hope", { "hope", "thank you", "grateful", "healed", "saved", "kindness", "forgive", "home again", "spring ", "sunrise", "laugh", "smile", "children", "gift", "promise" } },
	{ "triumph", { "cheer", "victory", "you won", "they kneel", "kneels to you", "banner", "roar", "crowned", "breakthrough", "ascend", "it holds", "stands complete", "your name is", "awake", "wakes" } },
	{ "heaven", { "heaven", "the sky opens", "golden script", "tribulation", "decree", "celestial", "immortal", "the gods" } },
	{ "calm", { "tea ", "rest ", "sleep", "quiet morning", "fishing", "garden", "breathe", "still water", "meditat", "soup", "the fire is warm", "snow falls" } },
}
-- some kinds of chapter always sound the same way
M.KIND = { { "^hv_", "heaven" }, { "^rm_", "tender" }, { "^nm_", "grim" }, { "^wl_train_war", "tense" }, { "^wl_", "calm" }, { "^sd_ghost", "eerie" }, { "^sd_grave", "eerie" }, { "^sd_shadow", "eerie" } }
local STRONG = { grim = 1.15, chase = 1.5, tender = 1.3, sorrow = 1.2, triumph = 1.2, calm = 0.7, hope = 0.8, mystery = 0.7, eerie = 0.95, heaven = 1.1 }          -- a loud word outweighs a common one
-- the big scenes, set by hand
M.SCENE = {}
for m, ids in pairs({
	epic = "a17_break_siege a21_branch_turn a21_branch_shield a21_branch_drown hy_war dm_war bt_war final_approach formation_complete ar_fall",
	war = "dm_siege a21_entry a21_hub a21_cult_muster a21_seals_kessen a31_council a31_kessen_method hm_militia",
	grim = "dm_wake dm_rite dm_vessel dm_flight hy_wake hy_cages hy_break cxf_stolen2 cxx_devour1 cxx_devour2 cxt_seized1 cxt_seized2 a24_confront a16_xian_why",
	eerie = "a25_echoes_walk a28_entry a30_entry a29_xian_excursion eastern_road_village cursed_village_path cursed_village_investigation hm_secret a18_cult_shrine a31_news",
	mystery = "a31_entry a28_baifeng_talk a28_notseeing_path a28_veil_study a28_yuen_pin a28_pin_formation a17_yuen_survey a21_riv_lines a19_feng_history a27_first_voice",
	tense = "a31_hub a31_seize a31_provision a31_dawei_price a31_kessen_talk cx_xian cx_winds cx_throne cx_formation a16_docks",
	sorrow = "a22_dawei_fire a25_dawei_left a30_dawei_cost a33_shan_talk cxt_broken1 after_the_ninth",
	hope = "a16_baifeng_spared a24_baifeng_peace a28_baifeng_spared a24_peace a33_entry a33_hub a33_baifeng_talk a33_baifeng_wish",
	triumph = "a23_free formation_perimeter council_formation",
	calm = "a18_hub a19_branch_slow a33_ferry a28_exit",
}) do for id in ids:gmatch("%S+") do M.SCENE[id] = m end end
local memo = {}
local function flat(t) return " " .. t:lower():gsub("[^%a']+", " ") .. " " end          -- words are matched from their first letter
function M.read(st)
	local id = tostring(st.id or st)
	if memo[id] ~= nil then return memo[id] or nil end
	if M.SCENE[id] then memo[id] = M.SCENE[id]; return M.SCENE[id] end
	for _, k in ipairs(M.KIND) do if id:match(k[1]) then memo[id] = k[2]; return k[2] end end
	local body = type(st.logText) == "string" and st.logText or type(st.desc) == "string" and st.desc or ""
	local title, text = flat(tostring(st.title or "")), flat(body)
	local best, bs = nil, 0
	for _, w in ipairs(M.WORDS) do
		local n = 0
		for _, k in ipairs(w[2]) do
			k = " " .. k:gsub("[^%a']+", " ")
			local _, e = text:find(k, 1, true)
			if e then n += 1; if text:find(k, e, true) then n += 0.5 end end
			if title:find(k, 1, true) then n += 1.6 end
		end
		n *= STRONG[w[1]] or 1
		if n > bs then best, bs = w[1], n end
	end
	-- a scene somebody can die in is never cosy
	local fight = false
	for _, c in ipairs(st.choices or {}) do if c.fight then fight = true end end
	local need = fight and 1 or 1.55
	local r = bs >= need and best or nil
	if fight and (r == nil or r == "calm" or r == "hope" or r == "mystery") then r = "tense" end
	memo[id] = r or false
	return r
end
local ctx, group, cur, mood, listenAt
local turnOf = {}
local function C(G) G.counters = type(G.counters) == "table" and G.counters or {}; return G.counters end          -- counters outlive a rebirth
function M.pct(G) return math.clamp(math.floor(tonumber(C(G).musicPct) or 60), 0, 100) end
function M.muted(G) return (tonumber(C(G).musicMute) or 0) == 1 end
function M.volume(G) return M.muted(G) and 0 or M.pct(G) / 100 * M.MAX end
function M.soundPct(G) return math.clamp(math.floor(tonumber(C(G).soundPct) or 70), 0, 100) end
function M.soundMuted(G) return (tonumber(C(G).soundMute) or 0) == 1 end
function M.soundLevel(G) return M.soundMuted(G) and 0 or M.soundPct(G) / 100 end
-- what should be playing now
function M.mood(G, STEPS, gui)
	local score = workspace:GetAttribute("XianFightScore")          -- XianFight says how the fight stands
	if score then return score end
	local bt = gui and gui:FindFirstChild("XBattle")
	if bt then
		local r = bt:GetAttribute("Result")
		if r == "won" then return "won" elseif r then return "sorrow" end
		return bt:GetAttribute("Extreme") and "epic" or "duel"
	end
	local id = G.flags and G.flags.storyStep
	local st = STEPS and STEPS[id or ""]
	if G.path == nil or G.path == "none" and not (G.flags or {}).noPath then return "void" end
	if not st then return "home" end
	if st.ending then return "ending" end
	local arc = tostring(st.arcTitle or ""); local sid = tostring(id)
	if sid:match("^tr_") or arc == "Old Wounds" or st.badEnding or sid:match("_grief") then return "sorrow" end
	local scene = M.read(st); if scene then return scene end
	local loc = tostring(st.location or "")
	if loc == "void" or loc == "white_room" or loc == "within" then return "void" end
	if loc == "real_world" then return "sorrow" end
	local ok, r = pcall(function() return require(RS.XianWander).region(loc) end)
	return ok and M.TRACKS[r] and r or "road"
end
local function stop(s, t) if not s then return end; t = t or FADE; Tween:Create(s, TweenInfo.new(t), { Volume = 0 }):Play(); task.delay(t + 0.1, function() s:Destroy() end) end
local FAST = { battle = true, last = true, lost = true, rise = true, duel = true, epic = true, won = true, chase = true }
local function play(G, m)
	local list = M.TRACKS[m]
	turnOf[m] = (turnOf[m] or math.random(0, 7)) + 1
	local tr = list[turnOf[m] % #list + 1]
	local s = Instance.new("Sound"); s.Name = "Score_" .. m; s.SoundId = "rbxassetid://" .. tr[1]; s.Volume = 0; s.SoundGroup = group; s.Parent = group
	local quick = FAST[m] or FAST[mood]
	stop(cur, quick and 0.9 or FADE); cur, mood = s, m
	s:Play()
	Tween:Create(s, TweenInfo.new(quick and 0.6 or FADE), { Volume = math.clamp(140 / tr[2], 0.45, 5) * (M.LEVEL[m] or 1) }):Play()
	s.Ended:Connect(function() if cur == s then cur = nil; listenAt = os.clock() + (FAST[m] and 0 or math.random(4, 10)) end end)          -- a little quiet between two pieces
	return s
end
function M.apply(G)
	if not group then return end
	local v = M.volume(G)
	Tween:Create(group, TweenInfo.new(0.25), { Volume = v }):Play()
	if v == 0 and cur then stop(cur, 0.4); cur, mood = nil, nil end
end
function M.set(G, pct) C(G).musicPct = math.clamp(math.floor(pct + 0.5), 0, 100); M.apply(G) end
function M.mute(G, on) C(G).musicMute = on and 1 or nil; listenAt = 0; M.apply(G) end
function M.now() return mood, cur and cur.SoundId, cur and cur.IsLoaded, cur and cur.IsPlaying, group and group.Volume end
-- the two rows in Settings, music and sounds: the word mutes, the line beside it is the volume
local MUSIC = { label = "Music", order = 4, pct = M.pct, muted = M.muted, mute = function(G, on) M.mute(G, on) end, set = function(G, p) if M.muted(G) then C(G).musicMute = nil; listenAt = 0 end; M.set(G, p) end }          -- moving the volume also unmutes
local function sample(G)          -- a blow to judge the volume by
	local S = require(RS:WaitForChild("XianFightSound")); S.load(); S.volume(M.soundLevel(G))
	task.spawn(function() local t = os.clock(); while S.ready() == 0 and os.clock() - t < 3 do task.wait() end; S.play("fist", 0.26); S.play("heavy", 0.26) end)
end
local SOUND = { label = "Sounds", order = 5, pct = M.soundPct, muted = M.soundMuted, mute = function(G, on) C(G).soundMute = on and 1 or nil; if not on then sample(G) end end, set = function(G, p) C(G).soundMute = nil; C(G).soundPct = math.clamp(math.floor(p + 0.5), 0, 100) end, done = sample }
local function addSwitch(top)
	if not top:IsA("GuiObject") or top.Name ~= "Switches" or top:FindFirstChild("MusicRow") then return end
	local root = top:FindFirstAncestor("XInkSettings"); if not root then return end
	local ok, err = pcall(function()
		local UIS = game:GetService("UserInputService")
		local Ink = require(RS:WaitForChild("XianInk", 5)); local G = ctx.G
		local function mk(c, par, p) local i = Instance.new(c); for k, v in pairs(p) do i[k] = v end; i.Parent = par; return i end
		local function volume(o)
		local row = mk("Frame", top, { Name = o.label == "Music" and "MusicRow" or "SoundRow", BackgroundTransparency = 1, Size = UDim2.fromOffset(440, 46), LayoutOrder = o.order })
		local function word() return o.muted(G) and "Muted" or "On" end
		local show
		local w
		w = Ink.word({ name = o.label, text = o.label, value = word(), size = 23, valueSize = 23, valueGap = 18, valueColor = Ink.C.gold, h = 46, parent = row, onClick = function()
			o.mute(G, not o.muted(G)); show(); pcall(ctx.saveG); pcall(Ink.pulse, w.value)
		end })
		local hit = mk("TextButton", row, { Name = "Volume", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(172, 0), Size = UDim2.fromOffset(180, 46) })
		local bar = mk("Frame", hit, { Name = "Line", BackgroundColor3 = Color3.fromRGB(70, 74, 84), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 4) })
		local fill = mk("Frame", bar, { Name = "Fill", BackgroundColor3 = Ink.C.gold, BorderSizePixel = 0, Size = UDim2.fromScale(0.5, 1) })
		local knob = mk("Frame", bar, { Name = "Knob", BackgroundColor3 = Ink.C.white, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(13, 13), Rotation = 45 })
		local num = Ink.text({ name = "Percent", size = 19, color = Ink.C.dim, anchor = Vector2.new(0, 0.5), pos = UDim2.new(0, 372, 0.5, 0), parent = row })
		function show()
			local p, off = o.pct(G) / 100, o.muted(G)
			w.set(o.label, word()); num.Text = o.pct(G) .. "%"
			fill.Size = UDim2.fromScale(p, 1); knob.Position = UDim2.fromScale(p, 0.5)
			fill.BackgroundTransparency = off and 0.7 or 0; knob.BackgroundTransparency = off and 0.6 or 0
		end
		local function at(x) o.set(G, (x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X) * 100); show() end
		local held
		hit.InputBegan:Connect(function(io) if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then held = io; at(io.Position.X) end end)
		local a = UIS.InputChanged:Connect(function(io) if held and (io == held or (held.UserInputType == Enum.UserInputType.MouseButton1 and io.UserInputType == Enum.UserInputType.MouseMovement)) then at(io.Position.X) end end)
		local b = UIS.InputEnded:Connect(function(io) if held and (io == held or io.UserInputType == held.UserInputType) then held = nil; if o.done then o.done(G) end; pcall(ctx.saveG) end end)
		row.Destroying:Connect(function() a:Disconnect(); b:Disconnect() end)
		show()
		root:GetPropertyChangedSignal("Visible"):Connect(function() if root.Visible then show() end end)
		end
		volume(MUSIC); volume(SOUND)
		-- part 56: on a phone the drawer covers the whole screen, so it needs its own way out, and seven rows have to fit
		local page, sc = top.Parent, top:FindFirstChildOfClass("UIScale")
		local shut = Ink.word({ name = "Close", text = "Close", size = 30, h = 60, anchor = Vector2.new(1, 0), z = 4, parent = page, onClick = function() require(RS:WaitForChild("XianInkShell")).settings.close() end })
		local function squeeze()
			local small = Ink.isSmall(root)
			shut.button.Position = UDim2.fromOffset(small and 880 or 470, small and 60 or 80)
			if not sc or root.AbsoluteSize.Y < 10 then return end
			local whole = top.AbsoluteSize.Y / math.max(0.01, sc.Scale)
			local room = page.AbsoluteSize.Y - (top.AbsolutePosition.Y - page.AbsolutePosition.Y) - 6
			sc.Scale = math.clamp(room / math.max(1, whole), 0.6, small and 1.25 or 1)
		end
		root:GetPropertyChangedSignal("Size"):Connect(function() task.defer(squeeze) end)
		root:GetPropertyChangedSignal("Visible"):Connect(function() if root.Visible then task.defer(squeeze) end end)
		task.defer(squeeze)
	end)
	if not ok then warn("XianMusic switch: " .. tostring(err)) end
end
function M.start(c, Shared)
	if group then return end
	ctx = c
	group = Instance.new("SoundGroup"); group.Name = "XianScore"; group.Volume = M.volume(ctx.G); group.Parent = SS
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, d in ipairs(pg:GetDescendants()) do if d.Name == "Switches" then task.defer(addSwitch, d) end end
	pg.DescendantAdded:Connect(function(d) if d.Name == "Switches" then task.defer(addSwitch, d) end end)
	local gui = pg:FindFirstChild("XianGui")
	local want, since, began = nil, 0, 0
	task.spawn(function()
		while group.Parent do
			local G = ctx.G
			if M.volume(G) > 0 then
				local ok, m = pcall(M.mood, G, require(RS.XianStoryX).STEPS, gui)
				m = ok and m or "road"
				if m ~= want then want, since = m, os.clock() end
				-- a fight or a chase cuts in at once; danger soon; anything gentler waits until the piece has had time to be heard
				local dark = want == "grim" or want == "tense" or want == "eerie" or want == "sorrow" or want == "ending"
				local wait_ = (FAST[want] or FAST[mood]) and 0.4 or dark and 2.5 or 5
				local hold = (FAST[want] or FAST[mood]) and 0 or dark and 12 or 25
				if cur and want ~= mood and os.clock() - since > wait_ and os.clock() - began > hold then began = os.clock(); play(G, want)
				elseif not cur and os.clock() > (listenAt or 0) then began = os.clock(); play(G, want) end
			end
			task.wait(0.4)
		end
	end)
end
return M
