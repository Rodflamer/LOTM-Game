-- XIAN: PATH OF CULTIVATION - v10.0 "The Sealed Throne"
-- Single unified script, no layered patches, no blocking waits

local RNG = Random.new() -- shared random instance used throughout

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local XianSystems = require(game.ReplicatedStorage:WaitForChild("XianSystems"))
local XianData    = require(game.ReplicatedStorage:WaitForChild("XianData"))

local player = Players.LocalPlayer
local pgui   = player:WaitForChild("PlayerGui")
local gui    = pgui:WaitForChild("XianGui")
local BG     = gui:WaitForChild("BG")
local Sidebar = BG:WaitForChild("Sidebar")
local Content = BG:WaitForChild("Content")

local qiValue      = Sidebar.QiCard.Value
local qiBar        = Sidebar.QiCard.BarBG.Fill
local vitalValue   = Sidebar.VitalCard.Value
local vitalBar     = Sidebar.VitalCard.BarBG.Fill
local insightValue = Sidebar.InsightCard.Value
local insightBar   = Sidebar.InsightCard.BarBG.Fill
local karmaValue   = Sidebar.KarmaCard.Value
local karmaBar     = Sidebar.KarmaCard.BarBG.Fill
local realmName    = Sidebar.RealmBox.RealmName
local realmStage   = Sidebar.RealmBox.RealmStage
local progressFill = Sidebar.ProgressBG.ProgressFill
local flagsBox     = Sidebar.FlagsBox

-- ATK card: created dynamically, styled to match the existing KarmaCard
local atkCard = Instance.new("Frame")
atkCard.Name = "AtkCard"
atkCard.Size = UDim2.new(1,-24,0,44)
atkCard.Position = UDim2.new(0,12,0,220)
atkCard.BackgroundColor3 = Color3.fromRGB(14,8,30)
atkCard.BorderSizePixel = 0
atkCard.ZIndex = 5
atkCard.LayoutOrder = 99
atkCard.Parent = Sidebar
local _atkCorner = Instance.new("UICorner"); _atkCorner.CornerRadius = UDim.new(0,8); _atkCorner.Parent = atkCard
local _atkStroke = Instance.new("UIStroke"); _atkStroke.Color = Color3.fromRGB(200,80,60); _atkStroke.Thickness = 1; _atkStroke.Parent = atkCard
local _atkLabel = Instance.new("TextLabel")
_atkLabel.BackgroundTransparency = 1
_atkLabel.Size = UDim2.new(0.55,0,1,0)
_atkLabel.Position = UDim2.new(0,10,0,0)
_atkLabel.Font = Enum.Font.GothamBold
_atkLabel.TextSize = 11
_atkLabel.TextColor3 = Color3.fromRGB(180,120,100)
_atkLabel.TextXAlignment = Enum.TextXAlignment.Left
_atkLabel.Text = "ATK"
_atkLabel.ZIndex = 6
_atkLabel.Parent = atkCard
local atkValue = Instance.new("TextLabel")
atkValue.BackgroundTransparency = 1
atkValue.Size = UDim2.new(0.5,0,1,0)
atkValue.Position = UDim2.new(0.5,0,0,0)
atkValue.Font = Enum.Font.GothamBold
atkValue.TextSize = 16
atkValue.TextColor3 = Color3.fromRGB(255,140,100)
atkValue.TextXAlignment = Enum.TextXAlignment.Right
atkValue.Text = "0"
atkValue.ZIndex = 6
atkValue.Parent = atkCard
-- right-padding
local _atkPad = Instance.new("UIPadding"); _atkPad.PaddingRight = UDim.new(0,10); _atkPad.Parent = atkCard
local topBar       = Content.TopBar
local chapterLabel = topBar.ChapterLabel
local scrollArea   = Content.ScrollArea
local restartBtn   = scrollArea.RestartBtn

local function safeHide(inst) if inst then inst.Visible = false end end
safeHide(scrollArea:FindFirstChild("StoryBox"))
safeHide(scrollArea:FindFirstChild("QuoteBox"))
safeHide(scrollArea:FindFirstChild("ChoiceHeader"))
safeHide(scrollArea:FindFirstChild("ChoicesOuter"))
safeHide(scrollArea:FindFirstChild("EventLog"))
safeHide(scrollArea:FindFirstChild("RestartBtn"))  -- hide until reincarnation
safeHide(topBar)   -- hide the legacy TopBar so it doesn't overlap tab content
scrollArea.Visible = false  -- hide the whole ScrollArea; it intercepts scroll input on tabs
BG.Visible = false  -- hidden until BEGIN; prevents tabs showing through the start menu

local C = {
	bg=Color3.fromRGB(6,4,14),       panel=Color3.fromRGB(12,9,22),
	border=Color3.fromRGB(40,35,60), text=Color3.fromRGB(210,200,180),
	dim=Color3.fromRGB(120,110,100), accent=Color3.fromRGB(130,80,200),
	gold=Color3.fromRGB(200,160,60), stone=Color3.fromRGB(150,220,255),
	red=Color3.fromRGB(200,70,70),   green=Color3.fromRGB(70,180,100),
	blue=Color3.fromRGB(80,140,220), grey=Color3.fromRGB(80,80,90),
	beast=Color3.fromRGB(180,100,40),demon=Color3.fromRGB(160,40,60),
	human=Color3.fromRGB(60,160,180),
}

-- Core utility functions (defined early - used by updateSidebar and others)
local TweenServiceX = game:GetService("TweenService")
local function tw(inst, props, t, style, dir)
	if not inst or not inst.Parent then return end
	TweenServiceX:Create(inst, TweenInfo.new(t or 0.3, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props):Play()
end
local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

-- ── Global game state ────────────────────────────────────────────────────────
local G = {
	-- Core cultivation stats
	qi=0, qiMax=50, hp=50, hpMax=50,  -- base vitality = 50
	insight=1, insightMax=50,
	karma=0,  -- starts at 0, range -250 to +250
	spiritStones=0,
	majorRealm=0, minorRealm=0,
	qiMultiplier=1.0, upgradeMultBonus=0, artifactMultBonus=0,
	questMultBonus=0, reincMultBonus=0, path="none",
	-- Body / training
	upgradeLevels={},
	body={strength=1,agility=1,endurance=1,perception=1,spiritRes=1,qiAffinity=1},
	-- Combat stats — exponential scaling same as HP but ATK factors in bloodline/clan/element/weapon
	atk=5, atkMult=1.0,  -- base ATK = 5 at realm 0
	constitutionAtkMult=1.0, constitutionHpMult=1.0,
	-- Sect
	sect={name="None",rank=1,xp=0,rankMultiplier=1.0,locked=false,pactBonusActive=false,pactQiBonus=nil},
	constitution={},
	-- Inventory — items received from quests/story, each is {id,name,type,rarity,desc,data,equipped}
	inventory={},
	-- Quests — active quests, notifications, completed
	quests={
		active={},          -- questId -> {status="pending"/"fighting"/"complete", npcState={}, startTime}
		notifications={},   -- questId -> true (unread badge)
		completed={},       -- questId -> {completedAt, rewardsClaimed}
		sectCooldowns={},   -- questId -> lastCompletedTime
	},
	-- Story flow — tracks which nodes player has visited (resets on reinc/nirvana)
	storyFlow={
		visited={},         -- stepId -> true
		revealed={},        -- stepId -> true (visible in story flow tab)
	},
	-- Active timed bonuses (pills, cultivation grounds)
	activeBoosts={},        -- {id, name, qiMultBonus, endsAt, desc}
	-- Other progression
	jobs={workCount=0},
	alchemy={pillsCrafted=0, ingredients={}},
	abode={level=1,rooms={"Main Chamber"}},
	artifacts={inventory={}},
	logLines={}, flags={},
	breakingThrough=false,
	reincarnations=0, nirvanas=0,
	reincPoints=0, reincTreeNodes={},
	pathsExperienced={}, hybridPath=nil, hybridPathData=nil,
	pendingFreeRolls=0, elements={}, weapons={},
	clan=nil, bloodline=nil,
	_voidCounter=0, _voidBurstRemaining=0,
	_dragonCultivateCount=0, _dragonBreakthroughMult=0,
	clanRerolls=3, bloodlineRerolls=1, elementRerolls=3, elementPityCount=0,
	redeemedCodes={},
	talent=0, talentMult=1.0,
	autoCultivate=false, taintBreakthroughs=0, taintDebuffMult=1.0, _prevPath="none",
	weapon=nil, weaponRerolls=1,
	gardenIngredients={},
	karmaLuck=0, nirvanaMinTalentBonus=0, nirvanaQiBonus=0,
	gamepasses={}, insightLearned={},
	ancestorMaxInsight=false, sectWork={},
	elementAffinity=nil,
	friendBonus=0,
}

-- ── DataStore integration ─────────────────────────────────────────────────────
-- Wait for remotes (XianServer creates them on start)
local _remotes   = ReplicatedStorage:WaitForChild("XianRemotes", 10)
local _saveRE    = _remotes and _remotes:WaitForChild("XianSaveData", 10)
local _loadRE    = _remotes and _remotes:WaitForChild("XianLoadData", 10)

-- Fields restored from save (must match server SAVE_KEYS whitelist)
local RESTORE_KEYS = {
	"qi","qiMax","hp","hpMax","insight","insightMax","karma",
	"spiritStones","majorRealm","minorRealm","qiMultiplier",
	"path","talent","talentMult","reincarnations","nirvanas",
	"upgradeMultBonus","artifactMultBonus","questMultBonus","reincMultBonus",
	"qiMultFromIncome","abodeLevel","abodeQiBonus",
	"elements","bloodline","clan","sect","gamepasses","weapon",
	"body","incomeUpgrades","abodeUpgrades","workUpgrades",
	"reincTreeLevels","reincTreeNodes","reincRP","totalRP",
	"flags","redeemedCodes","elementRerolls","bloodlineRerolls",
	"clanRerolls","elementPityCount","questsDone",
	"hybridPath","hybridPathData",
	"ancestorMaxInsight","nirvanaMinTalentBonus","nirvanaQiBonus",
	"taintBreakthroughs","taintDebuffMult","atk","atkMult",
	"alchemy","sectWork","insightLearned","friendBonus","elementAffinity",
	"constitution",   -- body refinements, persist through reincarnation
	"inventory",      -- item inventory from quests/story
	"quests",         -- active/completed/notifications
	"storyFlow",      -- visited story nodes (resets on reinc/nirvana)
	"activeBoosts",   -- timed qi boosts from pills etc.
}

local _dataLoaded = false
local _savedData  = nil  -- raw table from server, applied after UI builds


-- ── Elemental Affinity ────────────────────────────────────────────────────────
-- Assigned once on first spawn. Increases roll chance for that element by bonusPct.
local AFFINITY_BONUS_PCT  = {Common=10,Uncommon=12,Rare=14,Epic=17,Transcendent=20,Celestial=20,Legendary=20,Mythic=20,Divine=20}
local AFFINITY_MULT_BONUS = {Common=0.05,Uncommon=0.08,Rare=0.12,Epic=0.18,Transcendent=0.25,Celestial=0.35,Legendary=0.50,Mythic=0.70,Divine=1.0}

local function assignElementAffinity()
	if G.elementAffinity then return end
	local pool = XianSystems.ELEMENTS or {}
	if #pool == 0 then return end
	local el = pool[math.random(1, #pool)]
	G.elementAffinity = {
		id       = el.id,
		name     = el.name,
		icon     = el.icon,
		rarity   = el.rarity,
		bonusPct = AFFINITY_BONUS_PCT[el.rarity] or 10,
		multBonus= AFFINITY_MULT_BONUS[el.rarity] or 0.05,
	}
	-- addLog may not exist yet at data-load time; defer the notification safely
	task.defer(function()
		if addLog then
			addLog("Elemental Affinity: "..el.icon.." "..el.name.." ["..el.rarity.."]  +"..G.elementAffinity.bonusPct.."% roll chance")
		end
	end)
end
-- Receive loaded data from server
if _loadRE then
	_loadRE.OnClientEvent:Connect(function(data)
		_savedData = data
		_dataLoaded = true
		if type(data) == "table" then
			for _, key in ipairs(RESTORE_KEYS) do
				if data[key] ~= nil then G[key] = data[key] end
			end
			-- ── Post-load cleanup ─────────────────────────────────────────────
			-- Purge expired active boosts (pills from old sessions)
			if G.activeBoosts then
				local now = tick()
				for i = #G.activeBoosts, 1, -1 do
					if G.activeBoosts[i].endsAt <= now then table.remove(G.activeBoosts, i) end
				end
			end
			-- Purge stale quest notifications that are already active or completed
			if G.quests and G.quests.notifications then
				for qid in pairs(G.quests.notifications) do
					local alreadyActive = G.quests.active and G.quests.active[qid]
					local alreadyDone   = G.quests.completed and G.quests.completed[qid]
					if alreadyActive or alreadyDone then
						G.quests.notifications[qid] = nil
					end
				end
			end
			-- Ensure quests sub-tables always exist (guard against partial old saves)
			if not G.quests then G.quests={active={},notifications={},completed={},sectCooldowns={}} end
			G.quests.active       = G.quests.active       or {}
			G.quests.notifications= G.quests.notifications or {}
			G.quests.completed    = G.quests.completed    or {}
			G.quests.sectCooldowns= G.quests.sectCooldowns or {}
			-- Ensure storyFlow sub-tables exist
			if not G.storyFlow then G.storyFlow={visited={},revealed={}} end
			G.storyFlow.visited  = G.storyFlow.visited  or {}
			G.storyFlow.revealed = G.storyFlow.revealed or {}
			-- ─────────────────────────────────────────────────────────────────
			print("XianGame [DATA] Save data applied for "..player.Name)
			task.defer(assignElementAffinity)
		else
			print("XianGame [DATA] No save data - fresh start for "..player.Name)
			task.defer(assignElementAffinity)
		end
		-- Re-render story tab after data loads so karma, flags, and storyStep
		-- reflect the saved state (buildStoryTab runs before data arrives)
		task.spawn(function()
			-- Wait until story tab UI columns are built before re-rendering
			local waited = 0
			while not _instCol and waited < 15 do task.wait(0.1); waited = waited + 0.1 end
			if render then
				-- Clear and repopulate the log entries from saved history
				if logF then
					for _, child in ipairs(logF:GetChildren()) do
						if child:IsA("Frame") then child:Destroy() end
					end
					logEntryCount = 0
					local XW = Color3.fromRGB(240,240,255)
					local STEP_ORDER = {
						"pregame","loading_screen","sucked_in","meet_xian","xian_path_reveal","enter_world",
						"crossroads","crossroads_meeting","throne_approach","throne_gate","throne_gate_vision",
						"throne_interior","warden_speaks","throne_choice","throne_ascend","throne_alternative",
						"throne_delegation","throne_retreat","throne_aftermath","evil_formation_crisis",
						"seventh_recruitment","council_formation","abyss_signal","realm_gate_abyss_commune_3",
						"warden_last_secret_3","eighth_search","eighth_found","formation_complete",
						"world_after","epilogue",
					}
					local curId = G.flags and G.flags.storyStep or "pregame"
					for _, sid in ipairs(STEP_ORDER) do
						local s2 = STEPS[sid]
						if s2 then
							local lt = s2.logText
							if sid == "xian_path_reveal" then lt = getXianRevealText() end
							if lt and lt ~= "" then addLogEntry(s2.logTitle or sid, lt, sid=="meet_xian" and XW or nil) end
						end
						if sid == curId then break end
					end
				end
				render()
				recalcMult()
				recalcHp()
			end
		end)
	end)  -- end OnClientEvent:Connect
end  -- end if _loadRE

-- Send G to server to save (throttled - at most once per 30s, plus on key events)
local _lastSaveTime = 0
local function saveG()
	if not _saveRE then return end
	local now = tick()
	if now - _lastSaveTime < 5 then return end  -- don't spam
	_lastSaveTime = now
	-- Build a clean serialisable copy (no functions/instances)
	local function clean(t, depth)
		if type(t) ~= "table" or depth > 5 then return t end
		local c = {}
		for k,v in pairs(t) do
			local vt = type(v)
			if vt == "string" or vt == "number" or vt == "boolean" then c[k] = v
			elseif vt == "table" then c[k] = clean(v, depth+1) end
		end
		return c
	end
	local snapshot = {}
	for _, key in ipairs(RESTORE_KEYS) do
		if G[key] ~= nil then snapshot[key] = clean(G[key], 0) end
	end
	_saveRE:FireServer(snapshot)
end

-- Auto-save every 30 seconds
RunService.Heartbeat:Connect(function()
	local now = tick()
	if now - _lastSaveTime >= 30 then saveG() end
end)
-- 30 Major Realms - names, art keys, and Qi requirements for breakthrough
-- Requirements are for Stage X breakthrough (the hardest minor stage).
-- Each major realm is ~3-5x the previous, with a steep jump at trillion+.
local MAJOR_REALMS = {
	{name="Mortal Shell",            art="circle",      qiReq=3700},
	{name="Awakened Body",           art="liquid",      qiReq=15400},
	{name="Qi Condensed",            art="crystal",     qiReq=64800},
	{name="Foundation Forged",       art="core",        qiReq=185000},
	{name="Meridian Opened",         art="meridian",    qiReq=641000},
	{name="Qi Sea Formed",           art="sea",         qiReq=1975000},
	{name="Golden Core",             art="goldcore",    qiReq=6170000},
	{name="Nascent Soul",            art="soul",        qiReq=18510000},
	{name="Spirit Refining",         art="flame",       qiReq=55540000},
	{name="Void Tribulation",        art="void",        qiReq=138900000},
	{name="Immortal Ascension",      art="star",        qiReq=432000000},
	{name="True Immortal",           art="trueimm",     qiReq=1080000000},
	{name="Celestial Being",         art="celest",      qiReq=2592000000},
	{name="Dao Comprehension",       art="dao",         qiReq=6480000000},
	{name="Heaven Defying",          art="hdef",        qiReq=16200000000},
	{name="Primordial Qi",           art="primqi",      qiReq=38880000000},
	{name="Sovereign",               art="sov",         qiReq=97200000000},
	{name="Half-Step Divine",        art="halfdiv",     qiReq=237600000000},
	{name="Divine",                  art="divine",      qiReq=583200000000},
	{name="Transcendent",            art="trans",       qiReq=1404000000000},
	{name="World Devourer",          art="wdevour",     qiReq=3.5e12},
	{name="Eternal",                 art="eternal",     qiReq=8.75e12},
	{name="Boundless",               art="boundless",   qiReq=2.19e13},
	{name="Formless",                art="formless",    qiReq=5.47e13},
	{name="Beyond Heaven",           art="beyondh",     qiReq=1.37e14},
	{name="Dao Origin",              art="daoorig",     qiReq=3.42e14},
	{name="Chaos Realm",             art="chaos",       qiReq=8.55e14},
	{name="Void Emperor",            art="voidemperor", qiReq=2.14e15},
	{name="First Existence",         art="firstex",     qiReq=9e21},
	{name="Before All Things",       art="beforeall",   qiReq=4e22},
	{name="The One Before Creation", art="onebefore",   qiReq=2e23},
}

-- 15 minor stages per major realm
local MINOR_STAGES = {
	"Stage I","Stage II","Stage III","Stage IV","Stage V",
	"Stage VI","Stage VII","Stage VIII","Stage IX","Stage X",
	"Stage XI","Stage XII","Stage XIII","Stage XIV","Stage XV",
}


-- ── Two-Tier Qi Curve — BIG gap between major realms ──────────────────────
-- Each major realm has a BASE cost (exponential per realm, large multiplier)
-- Within each realm, minor stages grow gently (1.08 per stage)
-- This creates the correct feel: Stage I-XV within a realm feel grindable,
-- but crossing into the NEXT realm requires massively more Qi
--
-- Example: Realm 1 Stage XV ≈ 330   vs   Realm 2 Stage I ≈ 4,000   (12x gap)
--          Realm 2 Stage XV ≈ 11,200  vs   Realm 3 Stage I ≈ 140,000 (12x gap)
local REALM_BASE_QI = {}  -- precomputed base cost for Stage I of each major realm
do
	local startQi = 50            -- Realm 1 Stage I base Qi requirement
	-- Realm jump: each realm's Stage I costs 20x the previous realm's Stage I
	-- This gives a visible gear-check gap without being astronomical
	-- R1:50 → R2:1000 → R5:16M → R10:500B → visible but not infinite
	local realmMult = 20.0
	for maj = 0, 30 do
		REALM_BASE_QI[maj] = math.floor(startQi * (realmMult ^ maj))
	end
end
local MINOR_STAGE_RATE = 1.08  -- gentle growth within a realm (Stage XV = 3.4x Stage I)

local function qiForStage(maj, min)
	local base = REALM_BASE_QI[maj] or math.floor(60 * (12 ^ maj))
	return math.max(1, math.floor(base * (MINOR_STAGE_RATE ^ min)))
end
local function qiNeeded() return qiForStage(G.majorRealm, G.minorRealm) end

-- ── Continuous global Vitality (HP max) curve ──────────────────────────────
-- Same principle as Qi: HP_BASE * HP_RATE^i, strictly increasing across all 450 stages
-- Realm 1 Stage I base HP = 30, Realm 30 Stage XV ≈ 10,000,000
-- Every minor stage advancement increases hpMax, not just major breakthroughs
local HP_BASE = 55      -- R1S1 = 55 HP base; slightly higher per-breakthrough scaling
local HP_RATE = 1.03420 -- Calibrated for R1S1=55 → R30S15≈130M HP; ~1.5x more than before

local function hpMaxForStage(maj, min)
	local i = maj * 15 + min
	return math.max(30, math.floor(HP_BASE * (HP_RATE ^ i)))
end

-- ── STAGE_VITAL_BONUS kept for realm dropdown display only (now unused in recalcHp) ──
local STAGE_VITAL_BONUS = {
	0, 0.005, 0.010, 0.015, 0.020,
	0.025, 0.030, 0.040, 0.050, 0.060,
	0.075, 0.090, 0.110, 0.140, 0.200,
}

local function getKarmaLuck()
	return math.clamp(G.karma / 250, -1, 1)  -- karma 250 = max luck, -250 = min luck
end

local TALENT_NAMES = {
	[1]="Mortal Bone",[2]="Yellow Earth",[3]="Earth",[4]="Bronze",[5]="Iron",
	[6]="Steel",[7]="Silver",[8]="Gold",[9]="Jade",[10]="Crystal",
	[11]="Cyan Dragon",[12]="Azure",[13]="Vermilion",[14]="Spirit",[15]="Heaven",
	[16]="True Heaven",[17]="King",[18]="Emperor",[19]="Sovereign",[20]="Peerless",
	[21]="Half-Saint",[22]="Saint",[23]="Holy",[24]="Divine",[25]="Supreme Divine",
	[26]="Ancestral",[27]="Primordial",[28]="Chaos",[29]="Void",[30]="Dao Heart",
	[31]="True Dao",[32]="Eternal",[33]="Boundless",[34]="Formless",[35]="Absolute",
	[36]="Heaven Defying",[37]="World Breaking",[38]="Celestial",[39]="Transcendent",[40]="Apex Mortal",
	[41]="Half-Immortal",[42]="Immortal Seed",[43]="True Immortal",[44]="Dao Origin",[45]="Before Heaven",
	[46]="First Breath",[47]="Chaos Origin",[48]="Void Emperor",[49]="One Before All",[50]="Legendary",
	[51]="Beyond Legend",[52]="Myth",[53]="Ancient",[54]="Primeval",[55]="Supreme",
	[56]="Half-God",[57]="God",[58]="True God",[59]="Almighty",[60]="Omniscient",
	[61]="Omnipotent",[62]="Absolute God",[63]="Creator Seed",[64]="First Light",[65]="Before Dark",
	[66]="Above All",[67]="Unfathomable",[68]="Incomprehensible",[69]="Ineffable",[70]="Singular",
	[71]="The Apex",[72]="Near Origin",[73]="Origin Touched",[74]="Origin",[75]="Creation",
	[76]="Pre-Creation",[77]="The Unseen",[78]="The Unnamed",[79]="The Formless One",[80]="The First",
	[81]="Before The First",[82]="The Last",[83]="Beyond The Last",[84]="The Eternal Void",[85]="Absolute Zero",
	[86]="Paradox",[87]="Beyond Paradox",[88]="The Contradiction",[89]="Singularity",[90]="The Infinite",
	[91]="Beyond Infinite",[92]="The Unwritten",[93]="The Forgotten",[94]="The Remembered",[95]="The Dream",
	[96]="Beyond Dreams",[97]="The Waking",[98]="The Origin Dream",[99]="Near Perfect",[100]="One With Creation",
}
local function getTalentName(t)
	local tier = math.floor(t / 100)
	if tier <= 0 then tier = 1 end
	return TALENT_NAMES[tier] or ("Tier "..tier)
end

local TALENT_RARITY_WEIGHTS = {
	{1,    500,   7500},  -- Common       (1-500)       ~75%
	{501,  1000,  1000},  -- Uncommon     (501-1000)    ~10%
	{1001, 2500,   750},  -- Rare         (1001-2500)   ~7.5%
	{2501, 4000,   400},  -- Epic         (2501-4000)   ~4%
	{4001, 6500,   200},  -- Transcendent (4001-6500)   ~2%
	{6501, 7500,    80},  -- Celestial    (6501-7500)   ~0.8%
	{7501, 8500,    50},  -- Legendary    (7501-8500)   ~0.5%
	{8501, 9000,    15},  -- Mythic       (8501-9000)   ~0.15%
	{9001, 10000,    5},  -- Divine       (9001-10000)  ~0.05%
}
local function rollTalent(path)
	local totalW = 0
	for _,r in ipairs(TALENT_RARITY_WEIGHTS) do totalW = totalW + r[3] end
	local r = RNG:NextNumber() * totalW
	local cum = 0
	local chosen = {1, 500, 7500}
	for _,tier in ipairs(TALENT_RARITY_WEIGHTS) do
		cum = cum + tier[3]
		if r <= cum then chosen = tier; break end
	end
	local t = RNG:NextInteger(chosen[1], chosen[2])
	if path == "demon" then
		t = math.min(10000, math.floor(t * 1.5))
	end
	return t
end

local function recalcMult()
	local XianData = require(game.ReplicatedStorage.XianData)
	local base = 1.0
	local extTrainRaw = G.qiMultFromIncome or 0
	local extTrainMult = math.min(5.0, 1.0 + extTrainRaw)
	G.upgradeMultBonus = extTrainRaw
	local rtBonus    = XianSystems.getReincQiBonus(G)
	local clanMult   = XianSystems.getClanQiMult(G)
	local bloodMult  = XianSystems.getBloodlineQiMult(G)
	local dragonBonus = 1.0 + (G._dragonBreakthroughMult or 0)
	local hybridBonus = 0
	if G.hybridPathData then hybridBonus = G.hybridPathData.multBonus or 0 end
	if G.hybridPath then
		local hb = XianData.HYBRID_BUFFS and (XianData.HYBRID_BUFFS[G.hybridPath] or XianData.HYBRID_BUFFS.default)
		if hb then hybridBonus = hybridBonus + (hb.qiMult or 0) end
	end
	if (G.talent or 0) == 0 then
		local minT = math.max(1, (G.nirvanas or 0) * 10)
		local TALENT_TIERS = {
			{min=1,    max=100,   weight=75,   rarity="Common"},
			{min=101,  max=500,   weight=10,   rarity="Uncommon"},
			{min=501,  max=2000,  weight=7.5,  rarity="Rare"},
			{min=2001, max=4000,  weight=4,    rarity="Epic"},
			{min=4001, max=6500,  weight=2,    rarity="Transcendent"},
			{min=6501, max=7500,  weight=0.8,  rarity="Celestial"},
			{min=7501, max=8500,  weight=0.5,  rarity="Legendary"},
			{min=8501, max=9000,  weight=0.15, rarity="Mythic"},
			{min=9001, max=10000, weight=0.05, rarity="Divine"},
		}
		local totalW = 0; for _,t in ipairs(TALENT_TIERS) do totalW = totalW + t.weight end
		local roll = math.random() * totalW
		local chosen = TALENT_TIERS[1]
		local acc = 0
		for _,t in ipairs(TALENT_TIERS) do
			acc = acc + t.weight
			if roll <= acc then chosen = t; break end
		end
		G.talent = math.max(minT, math.random(chosen.min, chosen.max))
	end
	G.talentMult = math.max(1, G.talent or 1)
	local talentBonus = math.max(0, (G.talent or 1) - 1)
	local talentGpMult = 1.0
	if G.gamepasses and G.gamepasses.supremeTalent then
		talentGpMult = 4.0
	elseif G.gamepasses and G.gamepasses.chosenTalent then
		talentGpMult = 2.0
	end
	talentBonus = talentBonus * talentGpMult
	G.karmaLuck = getKarmaLuck()
	local karmaBonus = 1.0 + G.karmaLuck * 0.05
	local debuffMult = 1.0
	if (G.taintBreakthroughs or 0) > 0 then
		debuffMult = G.taintDebuffMult or 0.80
	end
	local abodeBonus = G.abodeQiBonus or 0
	local body = G.body or {}
	local spiritResBonus = ((body.spiritRes or 1) - 1) * 0.01
	local qiAffinityMult = 1.0 + ((body.qiAffinity or 1) - 1) * 0.008
	-- Nirvana Qi bonus
	local nirvanaBonus = (G.nirvanas or 0) * 25
	G.nirvanaQiBonus = nirvanaBonus
	-- Path Tree level bonuses
	local levels = G.reincTreeLevels or {}
	local function lv(id) return type(levels[id])=="number" and levels[id] or ((G.reincTreeNodes or {})[id] and 1 or 0) end
	local treeMult1Bonus = lv("rt_mult1") * 0.15  -- base mult additive
	local treePathBonus  = lv("rt_mult2") * 0.20  -- path bonus additive
	local treeNirvBonus  = lv("rt_nirvana4") * 5  -- extra nirvana Qi per level
	nirvanaBonus = nirvanaBonus + treeNirvBonus * (G.nirvanas or 0)
	-- Additive sum — base is always 1, talent and all bonuses multiply off that floor
	-- addSum starts at 1.5 (base floor for all players) — talent & bonuses only add on top
	local addSum = 1.5  -- base floor: everyone starts at 1.5x, talent & bonuses multiply up from here
		+ talentBonus         -- talent scales everything else up from here
		+ abodeBonus
		+ spiritResBonus
		+ nirvanaBonus
		+ (G.artifactMultBonus or 0)
		+ (G.questMultBonus    or 0)
		+ (G.reincMultBonus    or 0)
		+ hybridBonus
		+ treeMult1Bonus
		+ treePathBonus
	-- Qi Surge gamepass: 5x when active
	local surgeMult = (G._qiSurgeActive and tick() < (G._qiSurgeEnd or 0)) and 5.0 or 1.0
	-- Constitution Qi multiplier (additive into addSum, so it stacks with everything)
	local constitutionQiBonus = 0
	local constitutionAtkMult = 1.0
	local constitutionHpMult  = 1.0
	for _, con in ipairs(G.constitution or {}) do
		constitutionQiBonus = constitutionQiBonus + (con.qiMult or 0)
		constitutionAtkMult = constitutionAtkMult * (con.atkMult or 1.0)
		constitutionHpMult  = constitutionHpMult  * (con.hpMult  or 1.0)
	end
	addSum = addSum + constitutionQiBonus
	G.constitutionAtkMult = constitutionAtkMult
	G.constitutionHpMult  = constitutionHpMult
	-- External training MULTIPLICATIVE (capped at 5x)
	G.qiMultiplier = addSum * clanMult * bloodMult * rtBonus * dragonBonus * karmaBonus
		* debuffMult * qiAffinityMult * surgeMult * extTrainMult
	G.qiMultiplier = math.max(1.5, G.qiMultiplier)  -- final floor: never below 1.5x base
end

-- recalcHp: HP max follows the same continuous exponential as Qi
-- hpMaxForStage(maj,min) is the raw base — multiplied by bloodline/endurance/constitution
-- Called on every minor stage breakthrough AND major realm advance
local function recalcHp()
	local maj = G.majorRealm or 0
	local min = G.minorRealm or 0
	-- Continuous exponential base (matches qiForStage growth, separate rate)
	local stageBase = hpMaxForStage(maj, min)
	-- Endurance training: each level adds +2% to the stage base (continuous scaling)
	local endurMult = 1.0 + ((G.body and G.body.endurance or 1) - 1) * 0.02
	-- Bloodline HP multiplier
	local BLOODLINE_HP_MULT = {
		Common=1.0, Uncommon=1.1, Rare=1.25, Epic=1.5,
		Transcendent=1.8, Celestial=2.2, Legendary=2.8, Mythic=3.5, Divine=5.0
	}
	local blMult = 1.0
	if G.bloodline and G.bloodline.rarity then
		blMult = BLOODLINE_HP_MULT[G.bloodline.rarity] or 1.0
	end
	-- Reincarnation tree HP bonus (multiplicative at high reinc counts)
	local reincMult = 1.0
	if G.reincTreeNodes and G.reincTreeNodes["rt_hp1"] then
		reincMult = 1.0 + (G.reincarnations or 0) * 0.05
	end
	-- Constitution HP multiplier
	local conHpMult = G.constitutionHpMult or 1.0
	local newMax = math.max(55, math.floor(stageBase * endurMult * blMult * reincMult * conHpMult))
	local ratio = G.hpMax and G.hpMax > 0 and (G.hp / G.hpMax) or 1.0
	G.hpMax = newMax
	G.hp = math.min(math.floor(newMax * ratio), newMax)
end


local function updateSidebar()
	local qn = qiNeeded()
	qiValue.Text = math.floor(G.qi).."/"..qn
	tw(qiBar, {Size=UDim2.new(clamp(G.qi/qn,0,1),0,1,0)}, 0.2)
	vitalValue.Text = math.floor(G.hp).."/"..G.hpMax
	tw(vitalBar, {Size=UDim2.new(clamp(G.hp/G.hpMax,0,1),0,1,0)}, 0.2)
	insightValue.Text = math.floor(G.insight).."/"..G.insightMax
	tw(insightBar, {Size=UDim2.new(clamp(G.insight/G.insightMax,0,1),0,1,0)}, 0.2)
	local kMax = 100
	karmaValue.Text = tostring(math.floor(G.karma))
	tw(karmaBar, {Size=UDim2.new(clamp((G.karma+kMax)/(kMax*2),0,1),0,1,0)}, 0.2)
	-- ATK card
	atkValue.Text = tostring(G.atk or 0).."  (x"..string.format("%.2f", G.atkMult or 1.0)..")"
	local mr = MAJOR_REALMS[G.majorRealm+1] or MAJOR_REALMS[1]
	realmName.Text = mr.name
	local stageLabel = MINOR_STAGES[G.minorRealm+1] or "Stage I"
	-- Show exact Qi needed for next breakthrough
	local function fmtQi(n)
		if n >= 1e12 then return string.format("%.2fT",n/1e12)
		elseif n >= 1e9 then return string.format("%.2fB",n/1e9)
		elseif n >= 1e6 then return string.format("%.2fM",n/1e6)
		elseif n >= 1e3 then return string.format("%.1fK",n/1e3)
		else return tostring(math.floor(n)) end
	end
	realmStage.Text = stageLabel.."  ("..fmtQi(qn).." Qi)"
	local prog = qn > 0 and clamp(G.qi/qn,0,1) or 0
	tw(progressFill, {Size=UDim2.new(prog,0,1,0)}, 0.2)
	local kStr = G.karma > 0 and " ✦" or (G.karma < 0 and " ✗" or "")
	local XianDataS = require(game.ReplicatedStorage.XianData)
	local rg = XianDataS.getRealmGroup and XianDataS.getRealmGroup(G.majorRealm)
	local groupStr = rg and ("  ["..rg.label.."]") or ""
	local nirvStr = (G.nirvanas and G.nirvanas > 0) and ("  Nirvana x"..G.nirvanas) or ""
	flagsBox.Text = "Path:"..G.path:upper().."  Life:"..(G.reincarnations or 0)..nirvStr..kStr..groupStr
end

local function corner(f, r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 8); c.Parent=f; return c end
local function stroke(f, col, t) local s=Instance.new("UIStroke"); s.Color=col or C.border; s.Thickness=t or 1; s.Parent=f; return s end
local function pad(f,t,b,l,r) local p=Instance.new("UIPadding"); p.PaddingTop=UDim.new(0,t or 10); p.PaddingBottom=UDim.new(0,b or 10); p.PaddingLeft=UDim.new(0,l or 12); p.PaddingRight=UDim.new(0,r or 12); p.Parent=f; return p end
local function vlst(f, sp) local l=Instance.new("UIListLayout"); l.FillDirection=Enum.FillDirection.Vertical; l.Padding=UDim.new(0,sp or 8); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Parent=f; return l end

local function lbl(parent, text, size, color, font, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text or ""
	l.TextSize = size or 15          -- default 15 — clearly readable
	l.TextColor3 = color or C.text
	l.Font = font or Enum.Font.GothamBold  -- bold by default for thickness
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.Size = UDim2.new(1,0,0,0)
	l.Parent = parent
	return l
end
local function btn(parent, text, bg, tc, size)
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = bg or C.panel
	b.TextColor3 = tc or C.text
	b.Text = text or ""
	b.TextSize = size or 15          -- default 15, thick GothamBold
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = false
	b.Size = UDim2.new(1,0,0,36)
	b.AutomaticSize = Enum.AutomaticSize.None
	b.Parent = parent
	corner(b, 6)
	return b
end

local function hline(parent)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1,0,0,1)
	f.BackgroundColor3 = C.border
	f.BorderSizePixel = 0
	f.Parent = parent
	return f
end

-- Standard rarity color palette - used everywhere for consistency
-- Every rarity tier has exactly ONE canonical color. All dropdowns, cards, etc.
-- resolve through this table so nothing appears in a random/mismatched color.
local RARITY_COLORS = {
	Common      = Color3.fromRGB(160,160,170),  -- grey-silver
	Uncommon    = Color3.fromRGB(80,200,120),   -- green
	Rare        = Color3.fromRGB(80,140,255),   -- blue
	Epic        = Color3.fromRGB(180,80,255),   -- purple
	Transcendent= Color3.fromRGB(100,240,220),  -- teal-cyan
	Celestial   = Color3.fromRGB(255,215,0),    -- gold
	Legendary   = Color3.fromRGB(255,140,30),   -- orange
	Mythic      = Color3.fromRGB(220,50,255),   -- magenta-violet
	Divine      = Color3.fromRGB(255,245,130),  -- bright yellow-white
}
local function rarityColor(r) return RARITY_COLORS[r] or Color3.fromRGB(120,110,100) end


-- ── makeRarityLegend: redesigned rarity grid ─────────────────────────────
-- Vertical cards with rarity name, weight bar, and percentage — clean and dark
local function makeRarityLegend(parent, weights, title)
	weights = weights or {Common=55.89,Uncommon=25,Rare=10,Epic=5,Transcendent=2.5,Celestial=1,Legendary=0.5,Mythic=0.1,Divine=0.01}
	local RARITY_ORDER = {"Common","Uncommon","Rare","Epic","Transcendent","Celestial","Legendary","Mythic","Divine"}
	local total = 0; for _,w in pairs(weights) do total = total + w end
	local maxW = 0; for _,w in pairs(weights) do if w > maxW then maxW = w end end

	-- Section title
	if title then
		local t = lbl(parent, title, 12, C.dim, Enum.Font.GothamBold)
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Size = UDim2.new(1,0,0,16)
	end

	-- Outer container
	local legendFrame = Instance.new("Frame")
	legendFrame.Size = UDim2.new(1,0,0,0)
	legendFrame.AutomaticSize = Enum.AutomaticSize.Y
	legendFrame.BackgroundTransparency = 1
	legendFrame.Parent = parent

	local pad = Instance.new("UIPadding"); pad.PaddingTop=UDim.new(0,4); pad.PaddingBottom=UDim.new(0,4); pad.Parent=legendFrame

	-- 3-column grid, 3 rows for 9 rarities
	local grid = Instance.new("UIGridLayout")
	grid.CellSize    = UDim2.new(0.333,-3,0,54)
	grid.CellPadding = UDim2.new(0,4,0,4)
	grid.SortOrder   = Enum.SortOrder.LayoutOrder
	grid.Parent      = legendFrame

	for i, rName in ipairs(RARITY_ORDER) do
		local rc  = rarityColor(rName)
		local w   = weights[rName] or 0
		local pct = total > 0 and string.format("%.1f%%", w/total*100) or "--"
		local barFrac = maxW > 0 and (w/maxW) or 0

		local cell = Instance.new("Frame")
		cell.BackgroundColor3 = Color3.fromRGB(8,6,16)
		cell.BorderSizePixel  = 0
		cell.LayoutOrder      = i
		corner(cell, 8)
		-- Left accent border
		local accentBar = Instance.new("Frame"); accentBar.Size=UDim2.new(0,3,1,0); accentBar.BackgroundColor3=rc; accentBar.BorderSizePixel=0; corner(accentBar,3); accentBar.Parent=cell
		-- Right side content
		local rNameLbl = Instance.new("TextLabel"); rNameLbl.BackgroundTransparency=1
		rNameLbl.Position=UDim2.new(0,10,0,6); rNameLbl.Size=UDim2.new(1,-14,0,16)
		rNameLbl.TextSize=11; rNameLbl.Font=Enum.Font.GothamBold
		rNameLbl.TextColor3=rc; rNameLbl.TextXAlignment=Enum.TextXAlignment.Left
		rNameLbl.Text=rName; rNameLbl.TextTruncate=Enum.TextTruncate.AtEnd; rNameLbl.Parent=cell
		-- Weight bar track
		local track = Instance.new("Frame"); track.Position=UDim2.new(0,10,0,26); track.Size=UDim2.new(1,-16,0,4)
		track.BackgroundColor3=Color3.fromRGB(20,16,32); track.BorderSizePixel=0; corner(track,2); track.Parent=cell
		local fill = Instance.new("Frame"); fill.Size=UDim2.new(barFrac,0,1,0); fill.BackgroundColor3=rc:Lerp(Color3.new(1,1,1),0.1); fill.BorderSizePixel=0; corner(fill,2); fill.Parent=track
		-- Percentage
		local pctLbl = Instance.new("TextLabel"); pctLbl.BackgroundTransparency=1
		pctLbl.Position=UDim2.new(0,10,0,34); pctLbl.Size=UDim2.new(1,-14,0,14)
		pctLbl.TextSize=12; pctLbl.Font=Enum.Font.GothamBold
		pctLbl.TextColor3=rc:Lerp(Color3.new(1,1,1),0.2); pctLbl.TextXAlignment=Enum.TextXAlignment.Left
		pctLbl.Text=pct; pctLbl.Parent=cell

		cell.Parent = legendFrame
	end
	return legendFrame
end

-- ── makeRatesDropdown: redesigned collapsible item list ───────────────────
local function makeRatesDropdown(parent, items, title)
	title = title or "View Rates"
	local RARITY_ORDER_DD = {Common=1,Uncommon=2,Rare=3,Epic=4,Transcendent=5,Celestial=6,Legendary=7,Mythic=8,Divine=9}
	local RARITY_WEIGHTS  = {Common=55.89,Uncommon=25,Rare=10,Epic=5,Transcendent=2.5,Celestial=1,Legendary=0.5,Mythic=0.1,Divine=0.01}
	local sorted = {}; for i,v in ipairs(items) do sorted[i]=v end
	table.sort(sorted, function(a,b) return (RARITY_ORDER_DD[a.rarity] or 99) < (RARITY_ORDER_DD[b.rarity] or 99) end)
	local totalW = 0; for _,it in ipairs(sorted) do totalW = totalW + (RARITY_WEIGHTS[it.rarity] or 1) end

	local isOpen = false
	-- Toggle button
	local togBtn = Instance.new("TextButton")
	togBtn.Size=UDim2.new(1,0,0,30); togBtn.BackgroundColor3=Color3.fromRGB(10,8,20)
	togBtn.TextSize=12; togBtn.Font=Enum.Font.GothamBold; togBtn.TextColor3=C.dim
	togBtn.AutoButtonColor=false; togBtn.Text="  "..title.."  ▾"
	togBtn.TextXAlignment=Enum.TextXAlignment.Center
	corner(togBtn,6); stroke(togBtn,C.border,1); togBtn.Parent=parent

	-- Scroll container
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size=UDim2.new(1,0,0,0); scroll.CanvasSize=UDim2.new(0,0,0,0)
	scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.ScrollBarThickness=3
	scroll.ScrollBarImageColor3=Color3.fromRGB(60,50,100); scroll.BackgroundColor3=Color3.fromRGB(6,4,12)
	scroll.BorderSizePixel=0; scroll.ClipsDescendants=true; scroll.Visible=false
	corner(scroll,6); scroll.Parent=parent
	local listLayout=Instance.new("UIListLayout"); listLayout.SortOrder=Enum.SortOrder.LayoutOrder; listLayout.Padding=UDim.new(0,2); listLayout.Parent=scroll
	local listPad=Instance.new("UIPadding"); listPad.PaddingLeft=UDim.new(0,6); listPad.PaddingRight=UDim.new(0,6); listPad.PaddingTop=UDim.new(0,6); listPad.PaddingBottom=UDim.new(0,6); listPad.Parent=scroll

	local RARITY_ORDER_LIST = {"Common","Uncommon","Rare","Epic","Transcendent","Celestial","Legendary","Mythic","Divine"}
	local buckets = {}
	for _, it in ipairs(sorted) do
		local r = it.rarity or "Common"
		if not buckets[r] then buckets[r] = {} end
		table.insert(buckets[r], it)
	end
	local rowIdx = 0; local totalRows = 0
	for _, rarityName in ipairs(RARITY_ORDER_LIST) do
		local bucket = buckets[rarityName]
		if bucket then
			local rc = rarityColor(rarityName)
			local w  = RARITY_WEIGHTS[rarityName] or 1
			local pct = totalW>0 and string.format("%.1f%%", w/totalW*100) or "?"
			-- Rarity header
			rowIdx=rowIdx+1; totalRows=totalRows+1
			local hdr=Instance.new("Frame"); hdr.Size=UDim2.new(1,0,0,24); hdr.LayoutOrder=rowIdx*10
			hdr.BackgroundColor3=rc:Lerp(Color3.new(0,0,0),0.82); hdr.BorderSizePixel=0; corner(hdr,4); hdr.Parent=scroll
			local hBar=Instance.new("Frame"); hBar.Size=UDim2.new(0,3,1,0); hBar.BackgroundColor3=rc; hBar.BorderSizePixel=0; corner(hBar,2); hBar.Parent=hdr
			local hRare=Instance.new("TextLabel"); hRare.BackgroundTransparency=1; hRare.TextSize=12; hRare.Font=Enum.Font.GothamBold
			hRare.TextColor3=rc; hRare.TextXAlignment=Enum.TextXAlignment.Left; hRare.Position=UDim2.new(0,10,0,0); hRare.Size=UDim2.new(0.6,0,1,0)
			hRare.Text=rarityName; hRare.Parent=hdr
			local hPct=Instance.new("TextLabel"); hPct.BackgroundTransparency=1; hPct.TextSize=12; hPct.Font=Enum.Font.GothamBold
			hPct.TextColor3=rc:Lerp(Color3.new(1,1,1),0.3); hPct.TextXAlignment=Enum.TextXAlignment.Right; hPct.Position=UDim2.new(0.6,0,0,0); hPct.Size=UDim2.new(0.37,0,1,0)
			hPct.Text=pct; hPct.Parent=hdr
			-- Item rows
			for _, it in ipairs(bucket) do
				rowIdx=rowIdx+1; totalRows=totalRows+1
				local row=Instance.new("Frame"); row.Size=UDim2.new(1,0,0,22); row.LayoutOrder=rowIdx*10+1
				row.BackgroundColor3=Color3.fromRGB(10,7,18); row.BorderSizePixel=0; corner(row,4); row.Parent=scroll
				local iBar=Instance.new("Frame"); iBar.Size=UDim2.new(0,2,1,0); iBar.BackgroundColor3=rc; iBar.BackgroundTransparency=0.5; iBar.BorderSizePixel=0; iBar.Parent=row
				local nLbl=Instance.new("TextLabel"); nLbl.BackgroundTransparency=1; nLbl.TextSize=11; nLbl.Font=Enum.Font.Gotham
				nLbl.TextColor3=Color3.fromRGB(200,190,215); nLbl.TextXAlignment=Enum.TextXAlignment.Left; nLbl.Position=UDim2.new(0,8,0,0); nLbl.Size=UDim2.new(0.68,0,1,0)
				nLbl.Text=(it.icon and it.icon.." " or "")..it.name; nLbl.TextTruncate=Enum.TextTruncate.AtEnd; nLbl.Parent=row
				if it.extra and it.extra~="" then
					local eLbl=Instance.new("TextLabel"); eLbl.BackgroundTransparency=1; eLbl.TextSize=11; eLbl.Font=Enum.Font.GothamBold
					eLbl.TextColor3=rc; eLbl.TextXAlignment=Enum.TextXAlignment.Right; eLbl.Position=UDim2.new(0.7,0,0,0); eLbl.Size=UDim2.new(0.28,0,1,0)
					eLbl.Text=it.extra; eLbl.Parent=row
				end
			end
		end
	end
	local maxH = math.min(totalRows*26, 200)
	togBtn.MouseButton1Click:Connect(function()
		isOpen=not isOpen
		scroll.Visible=isOpen; scroll.Size=UDim2.new(1,0,0,isOpen and maxH or 0)
		togBtn.Text=(isOpen and "  "..title.."  ▴" or "  "..title.."  ▾")
		togBtn.TextColor3=isOpen and C.gold or C.dim
		stroke(togBtn, isOpen and C.gold or C.border, isOpen and 1.5 or 1)
	end)
end


local mainFrame = Instance.new("Frame")
mainFrame.Name = "XianMain"
mainFrame.Size = UDim2.new(1,0,1,0)
mainFrame.BackgroundTransparency = 1
mainFrame.Parent = Content

local TAB_BAR_H = 96 -- two rows of tabs (bigger)

local TabBarOuter = Instance.new("Frame")
TabBarOuter.Name = "TabBarOuter"
TabBarOuter.Size = UDim2.new(1,0,0,TAB_BAR_H)
TabBarOuter.BackgroundColor3 = Color3.fromRGB(6,4,14)
TabBarOuter.BorderSizePixel = 0
TabBarOuter.ZIndex = 10
TabBarOuter.Parent = mainFrame
local tabSep = Instance.new("Frame")
tabSep.Size = UDim2.new(1,0,0,1)
tabSep.AnchorPoint = Vector2.new(0,1)
tabSep.Position = UDim2.new(0,0,1,0)
tabSep.BackgroundColor3 = C.accent
tabSep.BorderSizePixel = 0
tabSep.ZIndex = 11
tabSep.Parent = TabBarOuter

local TabRow1 = Instance.new("Frame")
TabRow1.Size = UDim2.new(1,0,0,47)
TabRow1.Position = UDim2.new(0,0,0,0)
TabRow1.BackgroundTransparency = 1
TabRow1.Parent = TabBarOuter
local r1L = Instance.new("UIListLayout")
r1L.FillDirection = Enum.FillDirection.Horizontal
r1L.Padding = UDim.new(0,1)
r1L.SortOrder = Enum.SortOrder.LayoutOrder
r1L.Parent = TabRow1

local TabRow2 = Instance.new("Frame")
TabRow2.Size = UDim2.new(1,0,0,48)
TabRow2.Position = UDim2.new(0,0,0,48)
TabRow2.BackgroundTransparency = 1
TabRow2.Parent = TabBarOuter
local r2L = Instance.new("UIListLayout")
r2L.FillDirection = Enum.FillDirection.Horizontal
r2L.Padding = UDim.new(0,1)
r2L.SortOrder = Enum.SortOrder.LayoutOrder
r2L.Parent = TabRow2

local TabContent = Instance.new("Frame")
TabContent.Name = "TabContent"
TabContent.Position = UDim2.new(0,0,0,TAB_BAR_H)
TabContent.Size = UDim2.new(1,0,1,-TAB_BAR_H)
TabContent.BackgroundTransparency = 1
TabContent.ClipsDescendants = true
TabContent.Parent = mainFrame

local TAB_LIST = {
	-- Row 1: core gameplay
	{id="cultivate",     label="Cultivate",   icon="Qi",  row=1, lo=1,  accent=C.accent},
	{id="story",         label="Story",        icon="St",  row=1, lo=2,  accent=Color3.fromRGB(160,200,220)},
	{id="quest",         label="Quests",       icon="Qe",  row=1, lo=3,  accent=Color3.fromRGB(255,200,80)},
	{id="inventory",     label="Inventory",    icon="Iv",  row=1, lo=4,  accent=Color3.fromRGB(180,140,255)},
	{id="sect",          label="Sect",         icon="Sc",  row=1, lo=5,  accent=Color3.fromRGB(200,160,255)},
	{id="storyflow",     label="Story Flow",   icon="Sf",  row=1, lo=6,  accent=Color3.fromRGB(120,200,180)},
	{id="jobs",          label="Work",         icon="Wk",  row=1, lo=7,  accent=Color3.fromRGB(100,200,140)},
	{id="alchemy",       label="Alchemy",      icon="Al",  row=1, lo=8,  accent=Color3.fromRGB(220,180,80)},
	{id="store",         label="Store",        icon="$",   row=1, lo=9,  accent=Color3.fromRGB(255,120,180)},
	-- Row 2: progression & meta
	{id="gacha",         label="Elements",     icon="El",  row=2, lo=1,  accent=Color3.fromRGB(255,160,80)},
	{id="bloodline",     label="Bloodline",    icon="Bl",  row=2, lo=2,  accent=Color3.fromRGB(220,60,80)},
	{id="reincarnation", label="Rebirth",      icon="Rb",  row=2, lo=3,  accent=Color3.fromRGB(200,100,255)},
	{id="reinctree",     label="Path Tree",    icon="Pt",  row=2, lo=4,  accent=Color3.fromRGB(100,220,180)},
	{id="abode",         label="Abode",        icon="Ab",  row=2, lo=5,  accent=Color3.fromRGB(130,170,100)},
	{id="artifact",      label="Artifacts",    icon="Ar",  row=2, lo=6,  accent=Color3.fromRGB(255,220,100)},
	{id="stats",         label="Stats",        icon="In",  row=2, lo=7,  accent=Color3.fromRGB(100,220,220)},
	{id="hybrid",        label="Hybrid",       icon="Hy",  row=2, lo=8,  accent=Color3.fromRGB(255,180,60)},
	{id="leaderboard",   label="Ranks",        icon="Rk",  row=2, lo=9,  accent=Color3.fromRGB(255,200,50)},
	{id="updates",       label="Updates",      icon="Up",  row=2, lo=10, accent=Color3.fromRGB(100,200,255)},
	{id="incomeugrade",  label="Stones",       icon="SS",  row=2, lo=11, accent=Color3.fromRGB(180,220,100)},
	{id="library",       label="Library",      icon="Lb",  row=2, lo=12, accent=Color3.fromRGB(140,180,255)},
}
-- Row 1 (8): Cultivate  Work  Stones  Alchemy  Sect  Quests  Story  Library
-- Row 2 (10): Elements  Bloodline  Rebirth  PathTree  Home  Artifacts  Stats  Hybrid  Ranks  Updates
-- Clan removed. Work=Work+Upgrades. Home=Abode+Garden. Codes=stub (no bar button).
-- NOTE: "abode" tab hosts both Abode AND Garden content (combined)
-- NOTE: Clan tab completely removed
-- Stub panels for removed/renamed tabs so existing code references don't error

local tabBtns = {}
local tabPanels = {}
local tabMeta = {} -- stores {accent, iconLbl, textLbl, bar} per tab id (NOT on Instance)
local currentTab = nil

local function switchTab(id)
	currentTab = id
	for tid, btn_ in pairs(tabBtns) do
		local active = tid == id
		local meta = tabMeta[tid] or {}
		local ac = meta.accent or C.accent
		btn_.BackgroundColor3 = active and ac:Lerp(Color3.new(0,0,0),0.55) or Color3.fromRGB(8,6,18)
		if meta.iconLbl then meta.iconLbl.TextColor3 = active and ac or C.dim end
		if meta.textLbl then meta.textLbl.TextColor3 = active and Color3.new(1,1,1) or C.dim end
		if meta.bar then
			meta.bar.BackgroundTransparency = active and 0 or 1
			meta.bar.BackgroundColor3 = active and ac or C.accent
		end
	end
	for tid, panel in pairs(tabPanels) do
		panel.Visible = tid == id
	end
end

for _, td in ipairs(TAB_LIST) do
	local rowFrame = td.row == 1 and TabRow1 or TabRow2
	local b = Instance.new("TextButton")
	b.Name = "Tab_"..td.id
	b.Text = ""
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.BackgroundColor3 = Color3.fromRGB(8,6,18)
	b.AutoButtonColor = false
	b.Size = UDim2.new(0,58,1,0)   -- fixed width, no overflow
	b.LayoutOrder = td.lo
	b.ZIndex = 10
	b.ClipsDescendants = true
	corner(b,5)
	b.Parent = rowFrame

	local iconLbl = Instance.new("TextLabel")
	iconLbl.AnchorPoint = Vector2.new(0.5,0)
	iconLbl.Position = UDim2.new(0.5,0,0,2)
	iconLbl.Size = UDim2.new(1,0,0,22)
	iconLbl.BackgroundTransparency = 1
	iconLbl.Text = td.icon
	iconLbl.Font = Enum.Font.GothamBold
	iconLbl.TextSize = 16
	iconLbl.TextColor3 = C.dim
	iconLbl.TextXAlignment = Enum.TextXAlignment.Center
	iconLbl.ZIndex = 11
	iconLbl.Parent = b

	local textLbl = Instance.new("TextLabel")
	textLbl.AnchorPoint = Vector2.new(0.5,1)
	textLbl.Position = UDim2.new(0.5,0,1,-2)
	textLbl.Size = UDim2.new(1,-2,0,13)
	textLbl.BackgroundTransparency = 1
	textLbl.Text = td.label
	textLbl.Font = Enum.Font.GothamBold
	textLbl.TextSize = 10
	textLbl.TextScaled = true          -- scales down to fit, never overflows
	textLbl.TextColor3 = C.dim
	textLbl.TextXAlignment = Enum.TextXAlignment.Center
	textLbl.ZIndex = 11
	textLbl.Parent = b
	local fc = Instance.new("UITextSizeConstraint")
	fc.MaxTextSize = 11; fc.MinTextSize = 6; fc.Parent = textLbl

	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0,1)
	bar.Position = UDim2.new(0,0,1,0)
	bar.Size = UDim2.new(1,0,0,3)
	bar.BackgroundTransparency = 1
	bar.BorderSizePixel = 0
	bar.ZIndex = 12
	bar.Parent = b

	tabBtns[td.id] = b
	tabMeta[td.id] = {accent=td.accent, iconLbl=iconLbl, textLbl=textLbl, bar=bar}

	local f = Instance.new("ScrollingFrame")
	f.Name = "Panel_"..td.id
	f.Size = UDim2.new(1,0,1,0)
	f.CanvasSize = UDim2.new(0,0,0,0)
	f.AutomaticCanvasSize = Enum.AutomaticSize.Y
	f.ScrollBarThickness = 4
	f.ScrollBarImageColor3 = C.border
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.Visible = false
	f.Parent = TabContent
	vlst(f, 10)
	pad(f, 10,10,12,12)
	tabPanels[td.id] = f

	local tid = td.id
	b.MouseButton1Click:Connect(function() switchTab(tid) end)
end
-- Stub panels for tabs that were removed or merged - prevents nil errors in existing code
local function makeStubPanel()
	local f = Instance.new("ScrollingFrame")
	f.Size=UDim2.new(1,0,1,0); f.CanvasSize=UDim2.new(0,0,0,0); f.AutomaticCanvasSize=Enum.AutomaticSize.Y
	f.ScrollBarThickness=4; f.BackgroundTransparency=1; f.BorderSizePixel=0; f.Visible=false
	f.Parent=TabContent; vlst(f,10); pad(f,10,10,12,12)
	return f
end
-- Tab aliases: merged content flows into parent tab panels
tabPanels.upgrades = tabPanels.jobs   -- upgrades section appears in Work tab (scroll down)
tabPanels.garden   = tabPanels.abode  -- garden section appears in Home tab (scroll down)
-- Stub: clan completely removed; codes has no bar button but content still builds into its panel
tabPanels.clan    = makeStubPanel()
tabPanels.codes   = makeStubPanel()  -- codes moved to Settings overlay

-- ── Quest notification dot on tab button ───────────────────────────────────────
do
	local questBtn = tabBtns["quest"]
	if questBtn then
		local notifDot = Instance.new("Frame")
		notifDot.Name = "QuestNotifDot"
		notifDot.Size = UDim2.new(0,9,0,9)
		notifDot.Position = UDim2.new(1,-10,0,4)
		notifDot.BackgroundColor3 = Color3.fromRGB(255,60,60)
		notifDot.BorderSizePixel = 0
		notifDot.ZIndex = 20
		notifDot.Visible = false
		local dotCorner = Instance.new("UICorner"); dotCorner.CornerRadius=UDim.new(1,0); dotCorner.Parent=notifDot
		notifDot.Parent = questBtn
		-- Update dot visibility every second
		local _dotLast = 0
		RunService.Heartbeat:Connect(function()
			local now = tick()
			if now - _dotLast < 1 then return end
			_dotLast = now
			local hasNotif = false
			if G.quests and G.quests.notifications then
				for _ in pairs(G.quests.notifications) do hasNotif=true; break end
			end
			notifDot.Visible = hasNotif
		end)
	end
end
-- ────────────────────────────────────────────────────────────────────────────────

-- fmtSS defined here so ctx can reference it before the full definition below
local function fmtSS(n)
	if n >= 1e9  then return string.format("%.1fB",n/1e9)
	elseif n >= 1e6  then return string.format("%.1fM",n/1e6)
	elseif n >= 1e3  then return string.format("%.1fK",n/1e3)
	else return tostring(math.floor(n)) end
end
-- Publish context early so XianGame2 can start building in parallel
do
	local _xs = require(game:GetService("ReplicatedStorage"):WaitForChild("XianShared",10))
	if _xs then
		_xs.ctx = {
			G=G, C=C, tabPanels=tabPanels,
			XianSystems=XianSystems, XianData=XianData,
			addLog=addLog, recalcMult=recalcMult, recalcHp=recalcHp,
			updateSidebar=updateSidebar, updateArt=updateArt,
			lbl=lbl, btn=btn, hline=hline, corner=corner,
			stroke=stroke, pad=pad, tw=tw, fmtSS=fmtSS,
			makeRarityLegend=makeRarityLegend,
			makeRatesDropdown=makeRatesDropdown,
			gui=gui, getTalentName=getTalentName, vlst=vlst, switchTab=switchTab,
			refreshUpgradeUI=refreshUpgradeUI, chapterLabel=chapterLabel, restartBtn=restartBtn,
			BG=BG, logFrame=logFrame,
			MAJOR_REALMS=MAJOR_REALMS, MINOR_STAGES=MINOR_STAGES,
			saveG=saveG,
		}
	end
end
-- store tab is a real tab in TAB_LIST so tabPanels.store already created above
local _settingsOpen = false
local _multOpen = false
local settingsOverlay, multOverlay

-- Settings button
local settingsBtn = Instance.new("TextButton")
settingsBtn.Size = UDim2.new(0,72,0,28)
settingsBtn.AnchorPoint = Vector2.new(1,0)
settingsBtn.Position = UDim2.new(1,-2,0,2)
settingsBtn.BackgroundColor3 = Color3.fromRGB(14,10,28)
settingsBtn.TextColor3 = Color3.fromRGB(180,160,220)
settingsBtn.Font = Enum.Font.GothamBold
settingsBtn.TextSize = 12
settingsBtn.Text = "Settings"
settingsBtn.AutoButtonColor = false
settingsBtn.ZIndex = 15
corner(settingsBtn, 6); stroke(settingsBtn, C.border, 0.8)
settingsBtn.Parent = TabBarOuter

-- Multipliers button (next to settings)
local multBtn = Instance.new("TextButton")
multBtn.Size = UDim2.new(0,72,0,28)
multBtn.AnchorPoint = Vector2.new(1,0)
multBtn.Position = UDim2.new(1,-78,0,2)
multBtn.BackgroundColor3 = Color3.fromRGB(14,10,28)
multBtn.TextColor3 = Color3.fromRGB(150,220,255)
multBtn.Font = Enum.Font.GothamBold
multBtn.TextSize = 12
multBtn.Text = "x Mults"
multBtn.AutoButtonColor = false
multBtn.ZIndex = 15
corner(multBtn, 6); stroke(multBtn, C.border, 0.8)
multBtn.Parent = TabBarOuter

-- Settings overlay panel
settingsOverlay = Instance.new("Frame")
settingsOverlay.Size = UDim2.new(0,240,0,0)
settingsOverlay.AutomaticSize = Enum.AutomaticSize.Y
settingsOverlay.AnchorPoint = Vector2.new(1,0)
settingsOverlay.Position = UDim2.new(1,-2,1,2)
settingsOverlay.BackgroundColor3 = Color3.fromRGB(10,7,22)
settingsOverlay.BorderSizePixel = 0
settingsOverlay.ZIndex = 50
settingsOverlay.Visible = false
corner(settingsOverlay, 8); stroke(settingsOverlay, C.border, 1)
settingsOverlay.Parent = TabBarOuter
local _soL = Instance.new("UIListLayout"); _soL.SortOrder=Enum.SortOrder.LayoutOrder; _soL.Padding=UDim.new(0,4); _soL.Parent=settingsOverlay
local _soPad = Instance.new("UIPadding"); _soPad.PaddingTop=UDim.new(0,8); _soPad.PaddingBottom=UDim.new(0,8); _soPad.PaddingLeft=UDim.new(0,10); _soPad.PaddingRight=UDim.new(0,10); _soPad.Parent=settingsOverlay
local _soTitle = Instance.new("TextLabel"); _soTitle.BackgroundTransparency=1; _soTitle.TextSize=14; _soTitle.Font=Enum.Font.GothamBold; _soTitle.TextColor3=C.gold; _soTitle.Size=UDim2.new(1,0,0,18); _soTitle.Text="SETTINGS"; _soTitle.Parent=settingsOverlay

-- _soToggle: desc uses AutomaticSize so it never clips
local function _soToggle(label, desc, getState, setState)
	local row = Instance.new("Frame")
	row.Size=UDim2.new(1,0,0,0); row.AutomaticSize=Enum.AutomaticSize.Y
	row.BackgroundColor3=C.panel; corner(row,6); stroke(row,C.border,0.6); row.Parent=settingsOverlay
	local rPad=Instance.new("UIPadding"); rPad.PaddingTop=UDim.new(0,4); rPad.PaddingBottom=UDim.new(0,6); rPad.PaddingLeft=UDim.new(0,8); rPad.PaddingRight=UDim.new(0,66); rPad.Parent=row
	local rList=Instance.new("UIListLayout"); rList.SortOrder=Enum.SortOrder.LayoutOrder; rList.Padding=UDim.new(0,2); rList.Parent=row
	local nm = Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.TextSize=13; nm.Font=Enum.Font.GothamBold; nm.TextColor3=C.text; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Size=UDim2.new(1,0,0,16); nm.Text=label; nm.LayoutOrder=1; nm.Parent=row
	local ds = Instance.new("TextLabel"); ds.BackgroundTransparency=1; ds.TextSize=10; ds.Font=Enum.Font.Gotham; ds.TextColor3=C.dim; ds.TextXAlignment=Enum.TextXAlignment.Left; ds.TextWrapped=true; ds.Size=UDim2.new(1,0,0,0); ds.AutomaticSize=Enum.AutomaticSize.Y; ds.Text=desc; ds.LayoutOrder=2; ds.Parent=row
	local tb = Instance.new("TextButton"); tb.Size=UDim2.new(0,52,0,24); tb.AnchorPoint=Vector2.new(1,0.5); tb.Position=UDim2.new(1,-6,0.5,0); tb.BackgroundColor3=C.bg; tb.Font=Enum.Font.GothamBold; tb.TextSize=12; tb.AutoButtonColor=false; corner(tb,6); tb.ZIndex=52; tb.Parent=row
	local function refresh() local on=getState(); tb.Text=on and "ON" or "OFF"; tb.TextColor3=on and C.green or C.dim; tb.BackgroundColor3=on and Color3.fromRGB(10,30,10) or C.bg end
	refresh()
	tb.MouseButton1Click:Connect(function() setState(not getState()); refresh() end)
	return row
end

-- G flag for event log state (persists toggle across frames)
G._showEventLog = true
_soToggle("Show Event Log", "Show the scrolling event log at the bottom of the screen.",
	function() return G._showEventLog end,
	function(v)
		G._showEventLog = v
		-- logFrame may not exist yet at settings build time - searched on toggle
		local lf = mainFrame and mainFrame:FindFirstChild("EventLog")
		if lf then lf.Visible = v end
	end)

-- Compact tab bar: shrinks both rows + all tab buttons
G._compactTabs = false
_soToggle("Compact Tab Bar", "Shrink tab buttons so both rows fit without overlapping content.",
	function() return G._compactTabs end,
	function(v)
		G._compactTabs = v
		local newH = v and 68 or 96
		local r1H  = v and 33 or 47
		local r2H  = v and 34 or 48
		local r2Y  = v and 33 or 48
		local btnW = v and 48 or 58
		local iconSz = v and 13 or 16
		local textSz = v and 8  or 10
		TAB_BAR_H = newH
		TabBarOuter.Size = UDim2.new(1,0,0,newH)
		TabRow1.Size     = UDim2.new(1,0,0,r1H)
		TabRow2.Size     = UDim2.new(1,0,0,r2H)
		TabRow2.Position = UDim2.new(0,0,0,r2Y)
		TabContent.Position = UDim2.new(0,0,0,newH)
		TabContent.Size     = UDim2.new(1,0,1,-newH)
		for _, b in pairs(tabBtns) do
			b.Size = UDim2.new(0,btnW,1,0)
		end
		for _, meta in pairs(tabMeta) do
			if meta.iconLbl then meta.iconLbl.TextSize = iconSz end
			if meta.textLbl then meta.textLbl.TextSize = textSz end
		end
	end)

-- Codes section inside Settings overlay
do
	local sep = Instance.new("Frame"); sep.Size=UDim2.new(1,0,0,1); sep.BackgroundColor3=C.border; sep.BorderSizePixel=0; sep.Parent=settingsOverlay
	local codesTitle = Instance.new("TextLabel"); codesTitle.BackgroundTransparency=1; codesTitle.TextSize=12; codesTitle.Font=Enum.Font.GothamBold; codesTitle.TextColor3=C.gold; codesTitle.Size=UDim2.new(1,0,0,16); codesTitle.Text="REDEEM CODE"; codesTitle.Parent=settingsOverlay
	local inputF = Instance.new("Frame"); inputF.Size=UDim2.new(1,0,0,32); inputF.BackgroundColor3=Color3.fromRGB(8,6,18); corner(inputF,6); stroke(inputF,Color3.fromRGB(80,180,120),1); inputF.Parent=settingsOverlay
	local inputDisplay = Instance.new("TextLabel"); inputDisplay.BackgroundTransparency=1; inputDisplay.Position=UDim2.new(0,8,0,0); inputDisplay.Size=UDim2.new(0.80,0,1,0); inputDisplay.Font=Enum.Font.Code; inputDisplay.TextSize=12; inputDisplay.TextColor3=C.dim; inputDisplay.TextXAlignment=Enum.TextXAlignment.Left; inputDisplay.Text="tap to enter code..."; inputDisplay.Parent=inputF
	local inputBox = Instance.new("TextBox"); inputBox.BackgroundTransparency=1; inputBox.Position=UDim2.new(0,8,0,0); inputBox.Size=UDim2.new(0.80,0,1,0); inputBox.Font=Enum.Font.Code; inputBox.TextSize=12; inputBox.TextColor3=Color3.fromRGB(180,255,200); inputBox.TextXAlignment=Enum.TextXAlignment.Left; inputBox.PlaceholderText="enter code..."; inputBox.PlaceholderColor3=C.dim; inputBox.Text=""; inputBox.ClearTextOnFocus=true; inputBox.Parent=inputF
	local redeemBtn = Instance.new("TextButton"); redeemBtn.AnchorPoint=Vector2.new(1,0.5); redeemBtn.Position=UDim2.new(1,-4,0.5,0); redeemBtn.Size=UDim2.new(0.18,0,0,22); redeemBtn.BackgroundColor3=Color3.fromRGB(20,80,40); redeemBtn.Font=Enum.Font.GothamBold; redeemBtn.TextSize=11; redeemBtn.TextColor3=C.green; redeemBtn.Text="APPLY"; redeemBtn.AutoButtonColor=false; corner(redeemBtn,5); redeemBtn.Parent=inputF
	local resultLbl = Instance.new("TextLabel"); resultLbl.BackgroundTransparency=1; resultLbl.TextSize=10; resultLbl.Font=Enum.Font.Gotham; resultLbl.TextColor3=C.dim; resultLbl.Size=UDim2.new(1,0,0,14); resultLbl.Text=""; resultLbl.TextXAlignment=Enum.TextXAlignment.Center; resultLbl.Parent=settingsOverlay

	local function tryRedeem()
		local code = inputBox.Text:match("^%s*(.-)%s*$"):upper()
		if #code == 0 then resultLbl.Text="Enter a code first!"; resultLbl.TextColor3=C.dim; return end
		if not G.redeemedCodes then G.redeemedCodes = {} end
		if G.redeemedCodes[code] then resultLbl.Text="Already redeemed!"; resultLbl.TextColor3=C.dim; return end
		local ACTIVE_CODES = {}  -- filled by server/config
		local found = false
		for _, cd in ipairs(ACTIVE_CODES) do
			if cd.code == code then
				found = true; G.redeemedCodes[code] = true
				if (cd.ss or 0) > 0 then G.spiritStones=(G.spiritStones or 0)+cd.ss end
				if (cd.mult or 0) > 0 then G.questMultBonus=(G.questMultBonus or 0)+cd.mult; recalcMult() end
				if (cd.eReroll or 0) > 0 then G.elementRerolls=(G.elementRerolls or 0)+cd.eReroll end
				resultLbl.Text="Redeemed: "..code.."!"; resultLbl.TextColor3=C.green
				addLog("Code redeemed: "..code)
				break
			end
		end
		if not found then resultLbl.Text="Invalid code: "..code; resultLbl.TextColor3=Color3.fromRGB(220,80,80) end
		inputBox.Text = ""
	end
	redeemBtn.MouseButton1Click:Connect(tryRedeem)
	inputBox.FocusLost:Connect(function(ep) if ep then tryRedeem() end end)
end

-- Multipliers overlay panel
multOverlay = Instance.new("Frame")
multOverlay.Size = UDim2.new(0,260,0,0)
multOverlay.AutomaticSize = Enum.AutomaticSize.Y
multOverlay.AnchorPoint = Vector2.new(1,0)
multOverlay.Position = UDim2.new(1,-78,1,2)
multOverlay.BackgroundColor3 = Color3.fromRGB(10,7,22)
multOverlay.BorderSizePixel = 0
multOverlay.ZIndex = 50
multOverlay.Visible = false
corner(multOverlay, 8); stroke(multOverlay, Color3.fromRGB(80,140,200), 1)
multOverlay.Parent = TabBarOuter
local _moL = Instance.new("UIListLayout"); _moL.SortOrder=Enum.SortOrder.LayoutOrder; _moL.Padding=UDim.new(0,2); _moL.Parent=multOverlay
local _moPad = Instance.new("UIPadding"); _moPad.PaddingTop=UDim.new(0,8); _moPad.PaddingBottom=UDim.new(0,8); _moPad.PaddingLeft=UDim.new(0,10); _moPad.PaddingRight=UDim.new(0,10); _moPad.Parent=multOverlay
local _moTitle = Instance.new("TextLabel"); _moTitle.BackgroundTransparency=1; _moTitle.TextSize=14; _moTitle.Font=Enum.Font.GothamBold; _moTitle.TextColor3=Color3.fromRGB(150,220,255); _moTitle.Size=UDim2.new(1,0,0,18); _moTitle.Text="ALL QI MULTIPLIERS"; _moTitle.Parent=multOverlay
-- Dynamic multiplier rows (populated on open)
local _moRows = {}
local _MOlabels = {}
local MULT_SOURCES = {
	{key="base",         label="Base Mult",          tab="Cultivate"},
	{key="upgradeBonus", label="Upgrade Purchases",  tab="Stones"},
	{key="artifactMult", label="Elements/Weapons",   tab="Elements"},
	{key="questMult",    label="Quest Rewards",       tab="Quests"},
	{key="reincMult",    label="Reincarnation Bonus", tab="Rebirth"},
	{key="clanMult",     label="Clan Bonus",          tab="(Clan)"},
	{key="bloodMult",    label="Bloodline Bonus",     tab="Bloodline"},
	{key="sectMult",     label="Sect Rank Bonus",     tab="Sect"},
	{key="talentMult",   label="Talent",              tab="Rebirth"},
	{key="abodeMult",    label="Abode Level",         tab="Home"},
}
for _, ms in ipairs(MULT_SOURCES) do
	local row = Instance.new("Frame"); row.Size=UDim2.new(1,0,0,20); row.BackgroundTransparency=1; row.Parent=multOverlay
	local nl = Instance.new("TextLabel"); nl.BackgroundTransparency=1; nl.TextSize=11; nl.Font=Enum.Font.Gotham; nl.TextColor3=C.dim; nl.TextXAlignment=Enum.TextXAlignment.Left; nl.Size=UDim2.new(0.55,0,1,0); nl.Text=ms.label; nl.Parent=row
	local tl = Instance.new("TextLabel"); tl.BackgroundTransparency=1; tl.TextSize=10; tl.Font=Enum.Font.Gotham; tl.TextColor3=Color3.fromRGB(80,140,200); tl.TextXAlignment=Enum.TextXAlignment.Left; tl.Size=UDim2.new(0.25,0,1,0); tl.Position=UDim2.new(0.55,0,0,0); tl.Text="["..ms.tab.."]"; tl.Parent=row
	local vl = Instance.new("TextLabel"); vl.BackgroundTransparency=1; vl.TextSize=11; vl.Font=Enum.Font.GothamBold; vl.TextColor3=Color3.fromRGB(150,220,255); vl.TextXAlignment=Enum.TextXAlignment.Right; vl.Size=UDim2.new(0.20,0,1,0); vl.Position=UDim2.new(0.80,0,0,0); vl.Text="x?"; vl.Parent=row
	_MOlabels[ms.key] = vl
end
local _moTotal = Instance.new("TextLabel"); _moTotal.BackgroundTransparency=1; _moTotal.TextSize=13; _moTotal.Font=Enum.Font.GothamBold; _moTotal.TextColor3=C.gold; _moTotal.Size=UDim2.new(1,0,0,18); _moTotal.Text="TOTAL: x?"; _moTotal.Parent=multOverlay

RunService.Heartbeat:Connect(function()
	if not multOverlay.Visible then return end
	if _MOlabels.base then _MOlabels.base.Text = "x"..string.format("%.3f",1.0) end
	if _MOlabels.upgradeBonus then _MOlabels.upgradeBonus.Text = "+"..string.format("%.3f",(G.upgradeMultBonus or 0)) end
	if _MOlabels.artifactMult then _MOlabels.artifactMult.Text = "+"..string.format("%.3f",(G.artifactMultBonus or 0)) end
	if _MOlabels.questMult then _MOlabels.questMult.Text = "+"..string.format("%.3f",(G.questMultBonus or 0)) end
	if _MOlabels.reincMult then _MOlabels.reincMult.Text = "+"..string.format("%.3f",(G.reincMultBonus or 0)) end
	if _MOlabels.clanMult then _MOlabels.clanMult.Text = "x"..string.format("%.3f",XianSystems.getClanQiMult(G)) end
	if _MOlabels.bloodMult then _MOlabels.bloodMult.Text = "x"..string.format("%.3f",XianSystems.getBloodlineQiMult(G)) end
	if _MOlabels.sectMult then _MOlabels.sectMult.Text = "x"..string.format("%.3f",(G.sect and G.sect.rankMultiplier or 1.0)) end
	if _MOlabels.talentMult then _MOlabels.talentMult.Text = "x"..string.format("%.3f",(G.talentMult or 1.0)) end
	if _MOlabels.abodeMult then
		local ab = G.abodeLevel or 0
		local XD2 = require(game.ReplicatedStorage.XianData)
		local abBon = XD2.ABODE_QI_BONUSES and XD2.ABODE_QI_BONUSES[ab] or 0
		_MOlabels.abodeMult.Text = "+"..string.format("%.3f",abBon)
	end
	if _moTotal then _moTotal.Text = "TOTAL: x"..string.format("%.4f",G.qiMultiplier or 1.0) end
end)

settingsBtn.MouseButton1Click:Connect(function()
	_settingsOpen = not _settingsOpen
	settingsOverlay.Visible = _settingsOpen
	if _settingsOpen then _multOpen=false; multOverlay.Visible=false end
	settingsBtn.TextColor3 = _settingsOpen and C.gold or Color3.fromRGB(180,160,220)
end)
multBtn.MouseButton1Click:Connect(function()
	_multOpen = not _multOpen
	multOverlay.Visible = _multOpen
	if _multOpen then _settingsOpen=false; settingsOverlay.Visible=false end
	multBtn.TextColor3 = _multOpen and C.gold or Color3.fromRGB(150,220,255)
end)

-- Event log: dedicated ScreenGui, bottom-left, compact, easy to read
local _logSg = Instance.new("ScreenGui")
_logSg.Name = "XianEventLog"
_logSg.DisplayOrder = 5
_logSg.ResetOnSpawn = false
_logSg.IgnoreGuiInset = true
_logSg.ZIndexBehavior = Enum.ZIndexBehavior.Global
_logSg.Parent = game:GetService("Players").LocalPlayer.PlayerGui

local logFrame = Instance.new("Frame")
logFrame.Name = "EventLog"
logFrame.AnchorPoint = Vector2.new(0,1)
logFrame.Position = UDim2.new(0,6,1,-8)
logFrame.Size = UDim2.new(0.48,0,0,72)
logFrame.BackgroundColor3 = Color3.fromRGB(6,4,16)
logFrame.BackgroundTransparency = 0.05
logFrame.ZIndex = 2
corner(logFrame, 8)
local _logStroke = Instance.new("UIStroke")
_logStroke.Color = Color3.fromRGB(80,60,120)
_logStroke.Thickness = 1.5
_logStroke.Transparency = 0.2
_logStroke.Parent = logFrame
logFrame.Parent = _logSg
logFrame.Visible = false  -- hidden until game starts (BEGIN button reveals it)

-- Close (hide) button
local logCloseBtn = Instance.new("TextButton")
logCloseBtn.Size = UDim2.new(0,22,0,18)
logCloseBtn.AnchorPoint = Vector2.new(1,0)
logCloseBtn.Position = UDim2.new(1,-3,0,3)
logCloseBtn.BackgroundColor3 = Color3.fromRGB(50,25,70)
logCloseBtn.Font = Enum.Font.GothamBold
logCloseBtn.TextSize = 11
logCloseBtn.TextColor3 = Color3.fromRGB(180,140,220)
logCloseBtn.Text = "hide"
logCloseBtn.AutoButtonColor = false
logCloseBtn.ZIndex = 5
corner(logCloseBtn, 4)
logCloseBtn.Parent = logFrame
logCloseBtn.MouseButton1Click:Connect(function()
	logFrame.Visible = false
	G._showEventLog = false
end)

-- Log label: bigger text, brighter colour, left-aligned
local logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1,-8,1,-4)
logLabel.Position = UDim2.new(0,6,0,2)
logLabel.BackgroundTransparency = 1
logLabel.TextColor3 = Color3.fromRGB(200,210,240)
logLabel.TextSize = 11
logLabel.Font = Enum.Font.Gotham
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.TextYAlignment = Enum.TextYAlignment.Bottom
logLabel.TextWrapped = true
logLabel.ZIndex = 3
logLabel.Parent = logFrame
G._logLabel = logLabel

-- Reopen tab: small persistent button in bottom-left when log is hidden
local logReopenBtn = Instance.new("TextButton")
logReopenBtn.Name = "LogReopenBtn"
logReopenBtn.Size = UDim2.new(0,56,0,20)
logReopenBtn.AnchorPoint = Vector2.new(0,1)
logReopenBtn.Position = UDim2.new(0,6,1,-8)
logReopenBtn.BackgroundColor3 = Color3.fromRGB(30,18,50)
logReopenBtn.Font = Enum.Font.GothamBold
logReopenBtn.TextSize = 11
logReopenBtn.TextColor3 = Color3.fromRGB(160,130,200)
logReopenBtn.Text = "[ log ]"
logReopenBtn.AutoButtonColor = false
logReopenBtn.ZIndex = 5
logReopenBtn.Visible = false
corner(logReopenBtn, 5)
local _reopenStroke = Instance.new("UIStroke")
_reopenStroke.Color = Color3.fromRGB(80,55,120)
_reopenStroke.Thickness = 1
_reopenStroke.Parent = logReopenBtn
logReopenBtn.Parent = _logSg
logReopenBtn.MouseButton1Click:Connect(function()
	logFrame.Visible = true
	logReopenBtn.Visible = false
	G._showEventLog = true
end)

-- Keep reopen button visibility in sync; hide both until game actually starts (BEGIN pressed)
RunService.Heartbeat:Connect(function()
	local gameStarted = G._gameHasStarted == true  -- only true after BEGIN button pressed
	local show = gameStarted and (G._showEventLog ~= false)
	if logFrame.Visible ~= show then
		logFrame.Visible = show
		logReopenBtn.Visible = gameStarted and not show
	end
end)

local function addLog(msg)
	table.insert(G.logLines, 1, msg)
	if #G.logLines > 8 then G.logLines[9] = nil end
	local lbl = G._logLabel
	if lbl then lbl.Text = table.concat(G.logLines, string.char(10)) end
end

-- AdminReceiveElement: server relays this when admin gives an element to this player
task.spawn(function()
	local RS = game:GetService("ReplicatedStorage")
	local remote = RS:WaitForChild("AdminReceiveElement", 30)
	if not remote then return end
	remote.OnClientEvent:Connect(function(elementId)
		local XianDataRE = require(RS.XianData)
		local allEls = {}
		for _, el in ipairs(XianDataRE.ELEMENTS or {}) do table.insert(allEls, el) end
		for _, el in ipairs(XianDataRE.DEMONIC_ELEMENTS or {}) do table.insert(allEls, el) end
		local found = nil
		for _, el in ipairs(allEls) do
			if el.id == elementId or el.name:lower() == elementId:lower() then found = el; break end
		end
		if not found then addLog("[GIFT] Element not found: "..tostring(elementId)); return end
		if not G.elements then G.elements = {} end
		table.insert(G.elements, found)
		G.artifactMultBonus = (G.artifactMultBonus or 0) + (found.multBonus or 0)
		if found.stat == "qi" then G.qiMax = (G.qiMax or 0) + (found.bonus or 0)
		elseif found.stat == "hp" then
			G.hpMax = (G.hpMax or 30) + (found.bonus or 0)
			G.hp = math.min((G.hp or 0) + (found.bonus or 0), G.hpMax)
		end
		recalcMult()
		addLog("[GIFT] You received: "..found.name.." ["..found.rarity.."] from an admin!")
	end)
end)

local function fmtQiRL(n)
	if n >= 1e21 then return string.format("%.2fSx",n/1e21)
	elseif n >= 1e18 then return string.format("%.2fQt",n/1e18)
	elseif n >= 1e15 then return string.format("%.2fQ",n/1e15)
	elseif n >= 1e12 then return string.format("%.2fT",n/1e12)
	elseif n >= 1e9  then return string.format("%.2fB",n/1e9)
	elseif n >= 1e6  then return string.format("%.2fM",n/1e6)
	elseif n >= 1e3  then return string.format("%.2fK",n/1e3)
	else return tostring(math.floor(n)) end
end

local ciQi, ciMult, cultivateBtn, cultivateStatus, pathBonusLbl, artDesc, artSymbol, artFill, artRing, artFrame, artRealmLbl, qolLbl
local artAvatar, artOrbit1, artOrbit2, artOrbit3, artGalaxy1, artGalaxy2, artShockwave, artElementLbls, artStars
local artMedContainer, artMedFill, medGlow  -- meditating figure fill animation
do
	local p = tabPanels.cultivate

	artFrame = Instance.new("Frame")
	artFrame.Size = UDim2.new(1,0,0,240)
	artFrame.BackgroundColor3 = C.bg
	artFrame.ClipsDescendants = true
	corner(artFrame,14)
	-- stroke removed: was causing visible border box around cultivate art
	artFrame.Parent = p

	artStars = {}
	for i=1,22 do
		local s=Instance.new("Frame"); s.Size=UDim2.new(0,RNG:NextInteger(1,3),0,RNG:NextInteger(1,3))
		s.Position=UDim2.new(RNG:NextNumber(),0,RNG:NextNumber(),0)
		s.BackgroundColor3=Color3.fromRGB(210,200,255); s.BackgroundTransparency=1; s.BorderSizePixel=0; s.ZIndex=1; s.Parent=artFrame
		artStars[i]=s
	end

	artFill = Instance.new("Frame")
	artFill.AnchorPoint = Vector2.new(0.5,1)
	artFill.Position = UDim2.new(0.5,0,0.88,0)
	artFill.Size = UDim2.new(0,72,0,2)
	artFill.BackgroundColor3 = C.accent
	artFill.BackgroundTransparency = 0.5
	artFill.BorderSizePixel = 0
	artFill.ZIndex = 3
	corner(artFill,6)
	artFill.Parent = artFrame

	artRing = Instance.new("Frame")
	artRing.AnchorPoint = Vector2.new(0.5,0.5)
	artRing.Position = UDim2.new(0.5,0,0.5,0)
	artRing.Size = UDim2.new(0,110,0,110)
	artRing.BackgroundTransparency = 1
	artRing.ZIndex = 4
	corner(artRing,55)
	stroke(artRing,C.accent,2)
	artRing.Parent = artFrame

	artSymbol = Instance.new("TextLabel")
	artSymbol.AnchorPoint = Vector2.new(0.5,0.5)
	artSymbol.Position = UDim2.new(0.5,0,0.5,0)
	artSymbol.Size = UDim2.new(0,90,0,90)
	artSymbol.BackgroundTransparency = 1
	artSymbol.Font = Enum.Font.GothamBold
	artSymbol.TextSize = 44
	artSymbol.TextColor3 = C.accent
	artSymbol.Text = "◯"
	artSymbol.ZIndex = 5
	artSymbol.Parent = artFrame

	artAvatar = Instance.new("TextLabel")
	artAvatar.AnchorPoint = Vector2.new(0.5,0.5)
	artAvatar.Position = UDim2.new(0.5,0,0.5,10)
	artAvatar.Size = UDim2.new(0,80,0,80)
	artAvatar.BackgroundTransparency = 1
	artAvatar.Font = Enum.Font.GothamBold
	artAvatar.TextSize = 42
	artAvatar.TextColor3 = Color3.fromRGB(200,200,255)
	artAvatar.Text = "Qi"  -- GUI art: text label stands for meditating cultivator
	artAvatar.Visible = false
	artAvatar.ZIndex = 5
	artAvatar.Parent = artFrame

	local function makeOrbit(r,z)
		local o=Instance.new("Frame"); o.AnchorPoint=Vector2.new(0.5,0.5); o.Position=UDim2.new(0.5,0,0.5,0)
		o.Size=UDim2.new(0,r*2,0,r*2); o.BackgroundTransparency=1; o.ZIndex=z; corner(o,r); stroke(o,C.border,1); o.Parent=artFrame
		return o
	end
	artOrbit1 = makeOrbit(68, 3)
	artOrbit2 = makeOrbit(90, 2)
	artOrbit3 = makeOrbit(112,2)
	artOrbit1.Visible=false; artOrbit2.Visible=false; artOrbit3.Visible=false

	artElementLbls = {}
	for i=1,3 do
		local el=Instance.new("TextLabel"); el.AnchorPoint=Vector2.new(0.5,0.5)
		el.Size=UDim2.new(0,26,0,26); el.BackgroundTransparency=1; el.Font=Enum.Font.GothamBold
		el.TextSize=18; el.TextColor3=C.gold; el.ZIndex=6; el.Text="?"; el.Visible=false; el.Parent=artFrame
		artElementLbls[i]=el
	end

	artGalaxy1 = Instance.new("TextLabel"); artGalaxy1.AnchorPoint=Vector2.new(0.5,0.5); artGalaxy1.Position=UDim2.new(0.5,0,0.5,0)
	artGalaxy1.Size=UDim2.new(0,200,0,200); artGalaxy1.BackgroundTransparency=1; artGalaxy1.Font=Enum.Font.GothamBold
	artGalaxy1.TextSize=120; artGalaxy1.TextColor3=Color3.fromRGB(100,80,200); artGalaxy1.Text="*"; artGalaxy1.Visible=false; artGalaxy1.ZIndex=1; artGalaxy1.Parent=artFrame

	artGalaxy2 = Instance.new("TextLabel"); artGalaxy2.AnchorPoint=Vector2.new(0.5,0.5); artGalaxy2.Position=UDim2.new(0.5,0,0.5,0)
	artGalaxy2.Size=UDim2.new(0,160,0,160); artGalaxy2.BackgroundTransparency=1; artGalaxy2.Font=Enum.Font.GothamBold
	artGalaxy2.TextSize=80; artGalaxy2.TextColor3=Color3.fromRGB(180,100,255); artGalaxy2.Text="✦"; artGalaxy2.Visible=false; artGalaxy2.ZIndex=2; artGalaxy2.Parent=artFrame

	artShockwave = Instance.new("Frame"); artShockwave.AnchorPoint=Vector2.new(0.5,0.5); artShockwave.Position=UDim2.new(0.5,0,0.5,0)
	artShockwave.Size=UDim2.new(0,10,0,10); artShockwave.BackgroundTransparency=1; artShockwave.ZIndex=3
	corner(artShockwave,50); stroke(artShockwave,Color3.fromRGB(255,80,40),3); artShockwave.Parent=artFrame
	artShockwave.Visible=false

	artRealmLbl = Instance.new("TextLabel")
	artRealmLbl.AnchorPoint = Vector2.new(0.5,0)
	artRealmLbl.Position = UDim2.new(0.5,0,0,8)
	artRealmLbl.Size = UDim2.new(0.95,0,0,20)
	artRealmLbl.BackgroundTransparency = 1
	artRealmLbl.TextSize = 13
	artRealmLbl.Font = Enum.Font.GothamBold
	artRealmLbl.TextColor3 = C.gold
	artRealmLbl.TextXAlignment = Enum.TextXAlignment.Center
	artRealmLbl.ZIndex = 6
	artRealmLbl.Parent = artFrame

	artDesc = Instance.new("TextLabel")
	artDesc.AnchorPoint = Vector2.new(0.5,1)
	artDesc.Position = UDim2.new(0.5,0,1,-8)
	artDesc.Size = UDim2.new(0.9,0,0,18)
	artDesc.BackgroundTransparency = 1
	artDesc.TextSize = 11
	artDesc.Font = Enum.Font.GothamBold
	artDesc.TextColor3 = C.dim
	artDesc.TextXAlignment = Enum.TextXAlignment.Center
	artDesc.ZIndex = 6
	artDesc.Parent = artFrame

	-- ── Meditating Figure — pure GUI art, no emojis ──────────────────────────
	-- Outer glow ring
	local medGlow = Instance.new("Frame"); medGlow.AnchorPoint=Vector2.new(0.5,0.5)
	medGlow.Position=UDim2.new(0.5,0,0.5,0); medGlow.Size=UDim2.new(0,108,0,108)
	medGlow.BackgroundColor3=C.accent; medGlow.BackgroundTransparency=0.85; medGlow.BorderSizePixel=0
	local _mg=Instance.new("UICorner"); _mg.CornerRadius=UDim.new(1,0); _mg.Parent=medGlow
	medGlow.ZIndex=3; medGlow.Parent=artFrame
	-- Body circle (torso)
	local medBody = Instance.new("Frame"); medBody.AnchorPoint=Vector2.new(0.5,0.5)
	medBody.Position=UDim2.new(0.5,0,0.5,8); medBody.Size=UDim2.new(0,38,0,48)
	medBody.BackgroundColor3=Color3.fromRGB(60,50,90); medBody.BorderSizePixel=0
	local _mb=Instance.new("UICorner"); _mb.CornerRadius=UDim.new(0,12); _mb.Parent=medBody
	medBody.ZIndex=4; medBody.Parent=artFrame
	-- Head circle
	local medHead = Instance.new("Frame"); medHead.AnchorPoint=Vector2.new(0.5,0.5)
	medHead.Position=UDim2.new(0.5,0,0.5,-22); medHead.Size=UDim2.new(0,22,0,22)
	medHead.BackgroundColor3=Color3.fromRGB(60,50,90); medHead.BorderSizePixel=0
	local _mh=Instance.new("UICorner"); _mh.CornerRadius=UDim.new(1,0); _mh.Parent=medHead
	medHead.ZIndex=4; medHead.Parent=artFrame
	-- Left leg bar
	local medLegL = Instance.new("Frame"); medLegL.AnchorPoint=Vector2.new(1,0.5)
	medLegL.Position=UDim2.new(0.5,-4,0.5,28); medLegL.Size=UDim2.new(0,28,0,8)
	medLegL.BackgroundColor3=Color3.fromRGB(60,50,90); medLegL.BorderSizePixel=0
	local _mll=Instance.new("UICorner"); _mll.CornerRadius=UDim.new(0,4); _mll.Parent=medLegL
	medLegL.ZIndex=4; medLegL.Parent=artFrame
	-- Right leg bar
	local medLegR = Instance.new("Frame"); medLegR.AnchorPoint=Vector2.new(0,0.5)
	medLegR.Position=UDim2.new(0.5,4,0.5,28); medLegR.Size=UDim2.new(0,28,0,8)
	medLegR.BackgroundColor3=Color3.fromRGB(60,50,90); medLegR.BorderSizePixel=0
	local _mlr=Instance.new("UICorner"); _mlr.CornerRadius=UDim.new(0,4); _mlr.Parent=medLegR
	medLegR.ZIndex=4; medLegR.Parent=artFrame
	-- Qi fill container (clips and grows from bottom up)
	local medFillContainer = Instance.new("Frame"); medFillContainer.AnchorPoint=Vector2.new(0.5,1)
	medFillContainer.Position=UDim2.new(0.5,0,0.5,36); medFillContainer.Size=UDim2.new(0,108,0,0)
	medFillContainer.BackgroundTransparency=1; medFillContainer.ClipsDescendants=true; medFillContainer.ZIndex=5; medFillContainer.Parent=artFrame
	-- Fill bar inside clip (the glowing fill)
	local medFillBar = Instance.new("Frame"); medFillBar.AnchorPoint=Vector2.new(0.5,1)
	medFillBar.Position=UDim2.new(0.5,0,1,0); medFillBar.Size=UDim2.new(1,0,0,108)
	medFillBar.BackgroundColor3=C.accent; medFillBar.BackgroundTransparency=0.5; medFillBar.BorderSizePixel=0
	medFillBar.ZIndex=5; medFillBar.Parent=medFillContainer
	-- Expose for updateArt (artMedFill repurposed as fill bar frame)
	artMedContainer = medFillContainer; artMedFill = medFillBar

	-- Row 1: Qi | Mult
	local ciRow = Instance.new("Frame")
	ciRow.Size = UDim2.new(1,0,0,30)
	ciRow.BackgroundColor3 = C.panel
	ciRow.Parent = p
	corner(ciRow,6); stroke(ciRow)
	local ciL = Instance.new("UIListLayout"); ciL.FillDirection=Enum.FillDirection.Horizontal; ciL.Padding=UDim.new(0,0); ciL.Parent=ciRow

	ciQi = Instance.new("TextLabel")
	ciQi.Size = UDim2.new(0.5,0,1,0)
	ciQi.BackgroundTransparency=1; ciQi.TextSize=12; ciQi.Font=Enum.Font.GothamBold
	ciQi.TextColor3=C.blue; ciQi.TextXAlignment=Enum.TextXAlignment.Center
	ciQi.Parent=ciRow

	ciMult = Instance.new("TextLabel")
	ciMult.Size = UDim2.new(0.5,0,1,0)
	ciMult.BackgroundTransparency=1; ciMult.TextSize=12; ciMult.Font=Enum.Font.GothamBold
	ciMult.TextColor3=Color3.fromRGB(150,220,255); ciMult.TextXAlignment=Enum.TextXAlignment.Center
	ciMult.Parent=ciRow

	-- Row 2: ATK | Insight
	local ciRow2 = Instance.new("Frame")
	ciRow2.Size = UDim2.new(1,0,0,28)
	ciRow2.BackgroundColor3 = C.panel
	ciRow2.Parent = p
	corner(ciRow2,6); stroke(ciRow2)
	local ciL2 = Instance.new("UIListLayout"); ciL2.FillDirection=Enum.FillDirection.Horizontal; ciL2.Padding=UDim.new(0,0); ciL2.Parent=ciRow2

	local ciAtk = Instance.new("TextLabel")
	ciAtk.Size = UDim2.new(0.5,0,1,0)
	ciAtk.BackgroundTransparency=1; ciAtk.TextSize=11; ciAtk.Font=Enum.Font.GothamBold
	ciAtk.TextColor3=Color3.fromRGB(255,120,100); ciAtk.TextXAlignment=Enum.TextXAlignment.Center
	ciAtk.Parent=ciRow2

	local ciInsight = Instance.new("TextLabel")
	ciInsight.Size = UDim2.new(0.5,0,1,0)
	ciInsight.BackgroundTransparency=1; ciInsight.TextSize=11; ciInsight.Font=Enum.Font.GothamBold
	ciInsight.TextColor3=Color3.fromRGB(180,220,255); ciInsight.TextXAlignment=Enum.TextXAlignment.Center
	ciInsight.Parent=ciRow2

	-- keep these updated every heartbeat
	RunService.Heartbeat:Connect(function()
		local atk = G.atk or 0
		local atkMult = G.atkMult or 1.0
		ciAtk.Text = "ATK  "..tostring(atk).."  (x"..string.format("%.2f",atkMult)..")"
		ciInsight.Text = "Insight  "..math.floor(G.insight or 0).."/"..math.floor(G.insightMax or 50)
	end)

	cultivateBtn = btn(p,"CULTIVATE",C.accent,Color3.new(1,1,1),18)
	cultivateBtn.Size = UDim2.new(1,0,0,54)

	cultivateStatus = lbl(p,"",11,C.dim,nil,Enum.TextXAlignment.Center)
	cultivateStatus.AutomaticSize = Enum.AutomaticSize.None
	cultivateStatus.Size = UDim2.new(1,0,0,16)

	pathBonusLbl = lbl(p,"",11,C.dim,nil,Enum.TextXAlignment.Center)
	pathBonusLbl.AutomaticSize = Enum.AutomaticSize.None
	pathBonusLbl.Size = UDim2.new(1,0,0,14)

	-- ── All 30 Realms dropdown toggle ──────────────────────────────────────
	local rlToggleBtn = Instance.new("TextButton")
	rlToggleBtn.Size = UDim2.new(1,0,0,28)
	rlToggleBtn.BackgroundColor3 = Color3.fromRGB(8,5,20)
	rlToggleBtn.TextColor3 = Color3.fromRGB(130,80,200)
	rlToggleBtn.Font = Enum.Font.GothamBold
	rlToggleBtn.TextSize = 12
	rlToggleBtn.Text = "▼  All 30 Realms  &  Stage Requirements"
	rlToggleBtn.AutoButtonColor = false
	corner(rlToggleBtn, 6); stroke(rlToggleBtn, Color3.fromRGB(80,50,130), 0.8)
	rlToggleBtn.Parent = p
	rlToggleBtn.MouseButton1Click:Connect(function()
		local rlp = tabPanels._realmList
		if rlp then
			rlp.Visible = not rlp.Visible
			rlToggleBtn.Text = (rlp.Visible and "▲" or "▼").."  All 30 Realms  &  Stage Requirements"
			rlToggleBtn.TextColor3 = rlp.Visible and C.gold or Color3.fromRGB(130,80,200)
		end
	end)
	-- Build the realm/stage list panel (hidden by default, toggled by rlToggleBtn)
	do
		local rlp = Instance.new("Frame")
		rlp.Size = UDim2.new(1,0,0,0); rlp.AutomaticSize = Enum.AutomaticSize.Y
		rlp.BackgroundColor3 = Color3.fromRGB(6,4,16); rlp.BorderSizePixel=0
		corner(rlp,8); stroke(rlp, Color3.fromRGB(80,50,130), 0.8); rlp.Parent=p; rlp.Visible=false
		tabPanels._realmList = rlp
		local rlPad=Instance.new("UIPadding"); rlPad.PaddingTop=UDim.new(0,8); rlPad.PaddingBottom=UDim.new(0,8); rlPad.PaddingLeft=UDim.new(0,8); rlPad.PaddingRight=UDim.new(0,8); rlPad.Parent=rlp
		local rlList=Instance.new("UIListLayout"); rlList.Padding=UDim.new(0,4); rlList.SortOrder=Enum.SortOrder.LayoutOrder; rlList.Parent=rlp
		-- Header row
		local hdr=Instance.new("Frame"); hdr.Size=UDim2.new(1,0,0,18); hdr.BackgroundTransparency=1; hdr.Parent=rlp
		local function hdrlbl(txt,xpos,wd,col)
			local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.TextSize=11; l.Font=Enum.Font.GothamBold
			l.TextColor3=col or C.gold; l.TextXAlignment=Enum.TextXAlignment.Center
			l.Position=UDim2.new(xpos,0,0,0); l.Size=UDim2.new(wd,0,1,0); l.Text=txt; l.Parent=hdr
		end
		hdrlbl("REALM",0,0.20); hdrlbl("STAGE",0.20,0.14); hdrlbl("QI REQUIRED",0.34,0.32)
		hdrlbl("HP MAX",0.66,0.18,Color3.fromRGB(100,230,140)); hdrlbl("ATK MULT",0.84,0.16,Color3.fromRGB(255,180,80))
		-- Separator
		local sep=Instance.new("Frame"); sep.Size=UDim2.new(1,0,0,1); sep.BackgroundColor3=Color3.fromRGB(80,50,130); sep.BorderSizePixel=0; sep.Parent=rlp
		-- Realm colour ramp
		local REALM_COLS = {
			Color3.fromRGB(180,180,200), Color3.fromRGB(160,200,240), Color3.fromRGB(120,220,200),
			Color3.fromRGB(100,240,160), Color3.fromRGB(200,240,120), Color3.fromRGB(255,220,80),
			Color3.fromRGB(255,180,60),  Color3.fromRGB(255,130,60),  Color3.fromRGB(255,80,80),
			Color3.fromRGB(230,60,180),  Color3.fromRGB(180,60,230),  Color3.fromRGB(140,80,255),
			Color3.fromRGB(100,140,255), Color3.fromRGB(80,200,255),  Color3.fromRGB(60,240,220),
			Color3.fromRGB(120,255,180), Color3.fromRGB(200,255,140), Color3.fromRGB(255,255,120),
			Color3.fromRGB(255,200,100), Color3.fromRGB(255,140,80),  Color3.fromRGB(255,80,60),
			Color3.fromRGB(240,60,120),  Color3.fromRGB(200,60,180),  Color3.fromRGB(160,60,220),
			Color3.fromRGB(120,80,255),  Color3.fromRGB(80,120,255),  Color3.fromRGB(60,180,255),
			Color3.fromRGB(60,240,255),  Color3.fromRGB(160,255,220), Color3.fromRGB(255,255,255),
		}
		local function fmtNum(n)
			if     n>=1e33 then return string.format("%.1fDc",n/1e33)
			elseif n>=1e30 then return string.format("%.1fNo",n/1e30)
			elseif n>=1e27 then return string.format("%.1fOc",n/1e27)
			elseif n>=1e24 then return string.format("%.1fSp",n/1e24)
			elseif n>=1e21 then return string.format("%.1fSx",n/1e21)
			elseif n>=1e18 then return string.format("%.1fQi",n/1e18)
			elseif n>=1e15 then return string.format("%.1fQ",n/1e15)
			elseif n>=1e12 then return string.format("%.1fT",n/1e12)
			elseif n>=1e9  then return string.format("%.1fB",n/1e9)
			elseif n>=1e6  then return string.format("%.1fM",n/1e6)
			elseif n>=1e3  then return string.format("%.1fK",n/1e3)
			else return tostring(math.floor(n)) end
		end
		local row = 0
		for maj = 0, 30 do
			local mr = MAJOR_REALMS[maj+1]
			if not mr then break end
			local rc = REALM_COLS[maj+1] or C.gold
			-- Realm header row
			local rHdr=Instance.new("Frame"); rHdr.Size=UDim2.new(1,0,0,16); rHdr.BackgroundColor3=rc:Lerp(Color3.new(0,0,0),0.7); rHdr.BorderSizePixel=0; corner(rHdr,4); rHdr.LayoutOrder=row; rHdr.Parent=rlp; row=row+1
			local hpI = hpMaxForStage(maj, 0); local hpXV = hpMaxForStage(maj, 14)
			local rl=Instance.new("TextLabel"); rl.BackgroundTransparency=1; rl.TextSize=11; rl.Font=Enum.Font.GothamBold; rl.TextColor3=rc; rl.TextXAlignment=Enum.TextXAlignment.Left; rl.Size=UDim2.new(1,-8,1,0); rl.Position=UDim2.new(0,6,0,0)
			rl.Text="Realm "..(maj+1).."  "..mr.name.."   Qi "..fmtNum(qiForStage(maj,0)).."→"..fmtNum(qiForStage(maj,14)).."   HP "..fmtNum(hpI).."→"..fmtNum(hpXV); rl.Parent=rHdr
			local function stlbl(parent,txt,xpos,wd,col2)
				local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.TextSize=10; l.Font=Enum.Font.Gotham
				l.TextColor3=col2 or Color3.fromRGB(180,170,200); l.TextXAlignment=Enum.TextXAlignment.Center
				l.Position=UDim2.new(xpos,0,0,0); l.Size=UDim2.new(wd,0,1,0); l.Text=txt; l.Parent=parent
			end
			for min = 0, 14 do
				local qiCost = qiForStage(maj, min)
				local hpVal  = hpMaxForStage(maj, min)
				local atk    = string.format("x%.3f", 1.06^min)
				local r=Instance.new("Frame"); r.Size=UDim2.new(1,0,0,14); r.BackgroundColor3=(min%2==0 and Color3.fromRGB(9,7,18) or Color3.fromRGB(12,9,22)); r.BorderSizePixel=0; r.LayoutOrder=row; r.Parent=rlp; row=row+1
				stlbl(r, mr.name,             0,    0.20, rc:Lerp(Color3.new(1,1,1),0.3))
				stlbl(r, MINOR_STAGES[min+1], 0.20, 0.14, Color3.fromRGB(200,190,220))
				stlbl(r, fmtNum(qiCost),      0.34, 0.32, Color3.fromRGB(120,200,255))
				stlbl(r, fmtNum(hpVal),       0.66, 0.18, Color3.fromRGB(100,230,140))
				stlbl(r, atk,                 0.84, 0.16, Color3.fromRGB(255,180,80))
			end
		end  -- for maj
	end  -- do realm list

	local autoRow = Instance.new("Frame"); autoRow.Size=UDim2.new(1,0,0,36); autoRow.BackgroundColor3=C.panel; corner(autoRow,8); stroke(autoRow,Color3.fromRGB(255,200,50),0.8); autoRow.Parent=p
	local autoLbl = lbl(autoRow,"⚡ AUTO-CULTIVATE  [Gamepass]",13,Color3.fromRGB(255,200,50),Enum.Font.GothamBold); autoLbl.Position=UDim2.new(0,10,0.5,-8); autoLbl.Size=UDim2.new(0.62,0,0,16)
	local autoBtn = btn(autoRow,"OFF",C.bg,C.dim,12); autoBtn.Size=UDim2.new(0,70,0,24); autoBtn.AnchorPoint=Vector2.new(1,0.5); autoBtn.Position=UDim2.new(1,-8,0.5,0); corner(autoBtn,6)
	autoBtn.MouseButton1Click:Connect(function()
		local XianDataGP = require(game.ReplicatedStorage.XianData)
		local hasPass = G.gamepasses and G.gamepasses.autoCultivate
		if not hasPass then
			addLog("Auto-Cultivate requires the Auto-Cultivate Gamepass! Visit the shop to unlock.")
			tw(autoBtn,{BackgroundColor3=C.red},0.1); task.wait(0.4); tw(autoBtn,{BackgroundColor3=C.bg},0.3)
			return
		end
		G.autoCultivate = not G.autoCultivate
		if G.autoCultivate then
			autoLbl.Text="⚡ AUTO-CULTIVATE: ON"; autoLbl.TextColor3=C.green
			autoBtn.Text="ON"; autoBtn.TextColor3=C.green; autoBtn.BackgroundColor3=Color3.fromRGB(10,30,10)
		else
			autoLbl.Text="⚡ AUTO-CULTIVATE: OFF"; autoLbl.TextColor3=Color3.fromRGB(255,200,50)
			autoBtn.Text="OFF"; autoBtn.TextColor3=C.dim; autoBtn.BackgroundColor3=C.bg
		end
	end)
	RunService.Heartbeat:Connect(function()
		local hasPass = G.gamepasses and G.gamepasses.autoCultivate
		autoBtn.TextColor3 = hasPass and (G.autoCultivate and C.green or C.dim) or C.grey
	end)

	local function getSpiritTiers()
		local XianData = require(game.ReplicatedStorage.XianData)
		local currs = XianData.SPIRIT_CURRENCIES
		local rate = XianData.SPIRIT_CURRENCY_CONVERT_RATE or 1000000
		local raw = math.floor(G.spiritStones or 0)
		local tiers = {}
		local remaining = raw
		for i = #currs, 1, -1 do
			local c = currs[i]
			if G.majorRealm >= (c.unlockRealm or 0) then
				local amt = math.floor(remaining / (rate ^ (i-1)))
				remaining = remaining % (rate ^ (i-1))
				if amt > 0 then
					table.insert(tiers, c.icon.." "..amt)
				end
			end
		end
		if #tiers == 0 then return "SS "..(G.spiritStones or 0) end
		return table.concat(tiers, "  ")
	end
	local ssCard = Instance.new("Frame"); ssCard.Size=UDim2.new(1,0,0,36); ssCard.BackgroundColor3=Color3.fromRGB(8,16,28); corner(ssCard,6); stroke(ssCard,Color3.fromRGB(60,120,180),0.5); ssCard.Parent=p
	local ssTitle = Instance.new("TextLabel"); ssTitle.BackgroundTransparency=1; ssTitle.TextSize=12; ssTitle.Font=Enum.Font.GothamBold; ssTitle.TextColor3=Color3.fromRGB(100,160,220); ssTitle.TextXAlignment=Enum.TextXAlignment.Left; ssTitle.Position=UDim2.new(0,8,0,2); ssTitle.Size=UDim2.new(1,-16,0,12); ssTitle.Text="SPIRIT CURRENCY"; ssTitle.Parent=ssCard
	local ssLbl = Instance.new("TextLabel"); ssLbl.BackgroundTransparency=1; ssLbl.TextSize=14; ssLbl.Font=Enum.Font.GothamBold; ssLbl.TextColor3=Color3.fromRGB(150,220,255); ssLbl.TextXAlignment=Enum.TextXAlignment.Center; ssLbl.Position=UDim2.new(0,4,0,14); ssLbl.Size=UDim2.new(1,-8,0,16); ssLbl.Text="SS 0"; ssLbl.Parent=ssCard
	RunService.Heartbeat:Connect(function() ssLbl.Text=getSpiritTiers() end)

	hline(p)

	lbl(p,"EXTERNAL TRAINING",16,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Forge your body and mind to amplify Qi cultivation. Each stat grants unique bonuses.",12,C.dim)

	-- Extended stat definitions: 6 stats total
	local extStats = {
		{key="strength",   icon="STR", name="Strength",    desc="Each level: +0.5 Qi base gain. Forges the body foundation.",              base=200, bonus=function(lv) G.body.strength=lv end,              col=Color3.fromRGB(220,100,60)},
		{key="agility",    icon="AGI", name="Agility",     desc="Each level: -0.1s cultivate cooldown (min 0.2s). Speed multiplies power.",base=250, bonus=function(lv) G.body.agility=lv end,               col=Color3.fromRGB(80,200,140)},
		{key="endurance",  icon="END", name="Endurance",   desc="Each level: +15 max HP. Iron body outlasts all opposition.",               base=350, bonus=function(lv) G.body.endurance=lv; G.hpMax=G.hpMax+15; G.hp=math.min(G.hp+15,G.hpMax) end, col=Color3.fromRGB(60,160,220)},
		{key="spiritRes",  icon="SRS", name="Spirit Res",  desc="Each level: +0.01 Qi mult (permanent). Resist spiritual turbulence.",     base=500, bonus=function(lv) G.body.spiritRes=lv; recalcMult() end,col=Color3.fromRGB(150,220,255)},
		{key="qiAffinity", icon="QIA", name="Qi Affinity", desc="Each level: +0.008 to all Qi multiplier sources. Harmony with the Dao.", base=600, bonus=function(lv) G.body.qiAffinity=lv; recalcMult() end,col=Color3.fromRGB(255,215,0)},
		{key="perception", icon="PER", name="Perception",  desc="Each level: +0.14% ATK damage. Sharp eyes strike true.",             base=400, bonus=function(lv) G.body.perception=lv; G.atk = calcAtk(G.majorRealm, G.minorRealm, G.talent, G.body.strength) end, col=Color3.fromRGB(200,160,255)},
	}
	local EXT_MAX = 9999  -- no hard cap on external training

	local function extCostNext(base, lv)
		return math.floor(base * (1.6 ^ (lv - 1)))
	end
	local function fmtSS(n)
		if n>=1e12 then return string.format("%.1fT",n/1e12)
		elseif n>=1e9 then return string.format("%.1fB",n/1e9)
		elseif n>=1e6 then return string.format("%.1fM",n/1e6)
		elseif n>=1e3 then return string.format("%.1fK",n/1e3)
		else return tostring(math.floor(n)) end
	end

	-- Ensure all body keys exist
	if not G.body.perception  then G.body.perception  = 1 end
	if not G.body.spiritRes   then G.body.spiritRes   = 1 end
	if not G.body.qiAffinity  then G.body.qiAffinity  = 1 end

	-- Progress summary card
	local extSummary = Instance.new("Frame")
	extSummary.Size = UDim2.new(1,0,0,36)
	extSummary.BackgroundColor3 = Color3.fromRGB(8,6,18)
	corner(extSummary,8); stroke(extSummary,C.border,0.8)
	extSummary.Parent = p
	local extSumLbl = Instance.new("TextLabel")
	extSumLbl.BackgroundTransparency=1; extSumLbl.TextSize=11; extSumLbl.Font=Enum.Font.Gotham
	extSumLbl.TextColor3=C.dim; extSumLbl.TextWrapped=true; extSumLbl.TextXAlignment=Enum.TextXAlignment.Center
	extSumLbl.Size=UDim2.new(1,-16,1,0); extSumLbl.Position=UDim2.new(0,8,0,0)
	extSumLbl.Parent = extSummary
	RunService.Heartbeat:Connect(function()
		local b=G.body
		extSumLbl.Text = string.format(
			"STR %d  AGI %d  END %d  PER %d  SRS %d  QIA %d",
			b.strength or 1, b.agility or 1, b.endurance or 1,
			b.perception or 1, b.spiritRes or 1, b.qiAffinity or 1)
	end)

	local function buildStatCards()
	for _, sd in ipairs(extStats) do
		local key = sd.key
		local ef = Instance.new("Frame")
		ef.Size=UDim2.new(1,0,0,82); ef.BackgroundColor3=C.panel; corner(ef,8); stroke(ef); ef.Parent=p
		-- Colored left bar
		local bar=Instance.new("Frame"); bar.Size=UDim2.new(0,3,1,0); bar.BackgroundColor3=sd.col; bar.BorderSizePixel=0; bar.Parent=ef
		-- Level label
		local eLbl = lbl(ef, sd.icon.."  "..sd.name.." Lv"..(G.body[key] or 1).."/"..EXT_MAX, 13, C.text, Enum.Font.GothamBold)
		eLbl.Position=UDim2.new(0,12,0,5); eLbl.Size=UDim2.new(0.60,0,0,18)
		-- Level progress bar
		local lvBG = Instance.new("Frame"); lvBG.Size=UDim2.new(0.60,-12,0,4); lvBG.Position=UDim2.new(0,12,0,26); lvBG.BackgroundColor3=Color3.fromRGB(15,12,28); lvBG.Parent=ef; corner(lvBG,2)
		local lvFill = Instance.new("Frame"); lvFill.Size=UDim2.new((G.body[key] or 1)/EXT_MAX,0,1,0); lvFill.BackgroundColor3=sd.col; lvFill.Parent=lvBG; corner(lvFill,2)
		-- Description
		local eDesc = lbl(ef, sd.desc, 10, C.dim)
		eDesc.Position=UDim2.new(0,12,0,34); eDesc.Size=UDim2.new(0.60,0,0,26); eDesc.TextWrapped=true
		-- Cost label
		local lv0 = G.body[key] or 1
		local costNow = extCostNext(sd.base, lv0)
		local eCost = lbl(ef, "SS "..fmtSS(costNow), 11, C.stone, Enum.Font.GothamBold)
		eCost.Position=UDim2.new(0,12,0,63); eCost.Size=UDim2.new(0.55,0,0,14)
		-- TRAIN +1 button
		local eTrn = btn(ef,"TRAIN +1",sd.col:Lerp(Color3.fromRGB(0,0,0),0.45),Color3.new(1,1,1),11)
		eTrn.Size=UDim2.new(0,80,0,30); eTrn.AnchorPoint=Vector2.new(1,1); eTrn.Position=UDim2.new(1,-8,1,-8)
		-- MAX button
		local eMax = btn(ef,"MAX",Color3.fromRGB(24,40,16),C.gold,10)
		eMax.Size=UDim2.new(0,42,0,22); eMax.AnchorPoint=Vector2.new(1,0); eMax.Position=UDim2.new(1,-8,0,6)
		-- +10 button
		local eTen = btn(ef,"+10",sd.col:Lerp(Color3.fromRGB(0,0,0),0.6),Color3.new(1,1,1),10)
		eTen.Size=UDim2.new(0,42,0,22); eTen.AnchorPoint=Vector2.new(1,0); eTen.Position=UDim2.new(1,-54,0,6)

		-- Use do-block to scope refs and avoid outer register overflow
		do local sdRef,lblRef,costRef,fillRef = sd,eLbl,eCost,lvFill
		local function doTrain(levels)
			levels = levels or 1
			local trained = 0
			for _=1,levels do
				local lv = G.body[sdRef.key] or 1
				local cost = extCostNext(sdRef.base, lv)
				if (G.spiritStones or 0) < cost then break end
				G.spiritStones = G.spiritStones - cost
				G.body[sdRef.key] = lv + 1
				sdRef.bonus(G.body[sdRef.key])
				trained = trained + 1
			end
			if trained > 0 then
				local newLv = G.body[sdRef.key] or 1
				lblRef.Text = sdRef.icon.."  "..sdRef.name.." Lv"..newLv.."/"..EXT_MAX
				costRef.Text = "SS "..fmtSS(extCostNext(sdRef.base,newLv))
				fillRef.Size = UDim2.new(math.min(newLv/EXT_MAX,1),0,1,0)
				addLog(sdRef.name.." trained x"..trained.." - Lv"..newLv)
				recalcMult(); updateSidebar()
			else
				addLog(sdRef.name..": Not enough Spirit Stones!")
				tw(eTrn,{BackgroundColor3=C.red},0.1); task.wait(0.3); tw(eTrn,{BackgroundColor3=sdRef.col:Lerp(Color3.fromRGB(0,0,0),0.45)},0.3)
			end
		end
		eTrn.MouseButton1Click:Connect(function() doTrain(1) end)
		eTen.MouseButton1Click:Connect(function() doTrain(10) end)
		eMax.MouseButton1Click:Connect(function() doTrain(9999) end)

		-- Heartbeat live update
		RunService.Heartbeat:Connect(function()
			local lv = G.body[sdRef.key] or 1
			lblRef.Text = sdRef.icon.."  "..sdRef.name.." Lv"..lv.."/"..EXT_MAX
			fillRef.Size = UDim2.new(math.min(lv/EXT_MAX,1),0,1,0)
			if lv >= EXT_MAX then
				costRef.Text = "MAX LEVEL"; costRef.TextColor3=C.gold
				eTrn.Text="MAXED"; eTrn.BackgroundColor3=Color3.fromRGB(30,25,10)
			else
				local nc = extCostNext(sdRef.base, lv)
				local canAfford = (G.spiritStones or 0) >= nc
				costRef.Text = "SS "..fmtSS(nc)
				costRef.TextColor3 = canAfford and C.stone or C.red
			end
		end)
		end  -- do sdRef scope
	end  -- for _,sd
	end  -- buildStatCards
	buildStatCards()
	-- Passive bonus summary
	hline(p)
	lbl(p,"PASSIVE TRAINING BONUSES",13,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	local passiveLbl = lbl(p,"",11,Color3.fromRGB(150,200,180))
	passiveLbl.TextWrapped=true; passiveLbl.AutomaticSize=Enum.AutomaticSize.Y; passiveLbl.Size=UDim2.new(1,-8,0,0)
	RunService.Heartbeat:Connect(function()
		local b = G.body
		local str = (b.strength or 1) - 1
		local agi = (b.agility or 1) - 1
		local endr = (b.endurance or 1) - 1
		local per  = (b.perception or 1) - 1
		local srs  = (b.spiritRes or 1) - 1
		local qia  = (b.qiAffinity or 1) - 1
		passiveLbl.Text = string.format(
			"+%.1f Qi base (STR)  |  -%.1fs CD (AGI)  |  +%d HP (END)"..string.char(10).."+%.0f%% ATK (PER)  |  +%.2fx Qi (SRS)  |  +%.3fx all mults (QIA)",
			str*0.5, agi*0.1, endr*15, math.min(15,per*0.14), srs*0.01, qia*0.008)
	end)

	qolLbl = lbl(p,"",11,C.dim,nil,Enum.TextXAlignment.Center)
	qolLbl.TextWrapped = true
	qolLbl.AutomaticSize = Enum.AutomaticSize.Y
	qolLbl.Size = UDim2.new(1,-8,0,0)
	qolLbl.TextColor3 = Color3.fromRGB(140,120,180)
end

-- ── Cultivate Stat Block — own function scope to avoid local register overflow
local function buildCultivateStatBlock()
	local p = tabPanels.cultivate
	local statBlock = Instance.new("Frame"); statBlock.Size=UDim2.new(1,0,0,0); statBlock.AutomaticSize=Enum.AutomaticSize.Y
	statBlock.BackgroundColor3=Color3.fromRGB(8,6,18); statBlock.BorderSizePixel=0; corner(statBlock,8); stroke(statBlock,C.border,1); statBlock.Parent=p
	local sbPad=Instance.new("UIPadding"); sbPad.PaddingLeft=UDim.new(0,12); sbPad.PaddingRight=UDim.new(0,12); sbPad.PaddingTop=UDim.new(0,10); sbPad.PaddingBottom=UDim.new(0,10); sbPad.Parent=statBlock
	Instance.new("UIListLayout",statBlock).Padding=UDim.new(0,5)
	local function statRow(lTxt,vDef,vCol)
		local row=Instance.new("Frame"); row.Size=UDim2.new(1,0,0,16); row.BackgroundTransparency=1; row.Parent=statBlock
		local ll=Instance.new("TextLabel"); ll.BackgroundTransparency=1; ll.TextSize=13; ll.Font=Enum.Font.GothamBold; ll.TextColor3=C.dim; ll.TextXAlignment=Enum.TextXAlignment.Left; ll.Size=UDim2.new(0.55,0,1,0); ll.Text=lTxt; ll.Parent=row
		local vl=Instance.new("TextLabel"); vl.BackgroundTransparency=1; vl.TextSize=13; vl.Font=Enum.Font.GothamBold; vl.TextColor3=vCol or C.text; vl.TextXAlignment=Enum.TextXAlignment.Right; vl.Size=UDim2.new(0.45,0,1,0); vl.Position=UDim2.new(0.55,0,0,0); vl.Text=tostring(vDef); vl.Parent=row
		return vl
	end
	local sbRealm    = statRow("Realm:",        "Mortal Shell I",   C.gold)
	local sbQiAmt    = statRow("Current Qi:",   "0",                Color3.fromRGB(120,180,255))
	local sbQiMult   = statRow("Qi Mult Rate:", "x1.000",           Color3.fromRGB(150,220,255))
	local sbVitality = statRow("Vitality:",     "50 / 50",          Color3.fromRGB(80,220,120))
	local sbAtk      = statRow("Attack:",       "5",                Color3.fromRGB(255,140,80))
	local sbBoost    = statRow("Active Boost:", "None",             Color3.fromRGB(255,200,80))
	local function fmtN(n)
		if n>=1e33 then return string.format("%.1fD",n/1e33)  -- decillion
		elseif n>=1e30 then return string.format("%.1fN",n/1e30)  -- nonillion
		elseif n>=1e27 then return string.format("%.1fO",n/1e27)  -- octillion
		elseif n>=1e24 then return string.format("%.1fSp",n/1e24) -- septillion
		elseif n>=1e21 then return string.format("%.1fSx",n/1e21) -- sextillion
		elseif n>=1e18 then return string.format("%.1fQi",n/1e18) -- quintillion
		elseif n>=1e15 then return string.format("%.1fQ",n/1e15)  -- quadrillion
		elseif n>=1e12 then return string.format("%.1fT",n/1e12)
		elseif n>=1e9  then return string.format("%.1fB",n/1e9)
		elseif n>=1e6  then return string.format("%.1fM",n/1e6)
		elseif n>=1e3  then return string.format("%.1fK",n/1e3)
		else return tostring(math.floor(n)) end
	end
	RunService.Heartbeat:Connect(function()
		if not tabPanels.cultivate.Visible then return end
		local mr = MAJOR_REALMS[G.majorRealm+1]
		local stageName = MINOR_STAGES and MINOR_STAGES[(G.minorRealm or 0)+1] or "Stage "..(G.minorRealm+1)
		sbRealm.Text    = (mr and mr.name or "Immortal").." "..stageName
		sbQiAmt.Text    = fmtN(math.floor(G.qi)).." / "..fmtN(qiNeeded())
		sbQiMult.Text   = "x"..string.format("%.3f",G.qiMultiplier)
		sbVitality.Text = fmtN(math.floor(G.hp or 50)).." / "..fmtN(G.hpMax or 50)
		sbAtk.Text      = fmtN(math.floor((G.atk or 5)*(G.atkMult or 1)))
		local boostTxt  = "None"
		if G.activeBoosts and #G.activeBoosts>0 then
			local now=tick(); for i=#G.activeBoosts,1,-1 do if G.activeBoosts[i].endsAt<=now then table.remove(G.activeBoosts,i) end end
			if #G.activeBoosts>0 then local b=G.activeBoosts[1]; local rem=math.max(0,math.ceil(b.endsAt-now)); boostTxt=b.name.." +"..string.format("%.0f",b.qiMultBonus).."x ("..string.format("%d:%02d",math.floor(rem/60),rem%60)..")" end
		end
		sbBoost.Text = boostTxt
	end)
end
buildCultivateStatBlock()

local _artAnimConn = nil  -- current running animation connection/thread
local _artAnimCleanup = nil

local function stopArtAnim()
	if _artAnimCleanup then pcall(_artAnimCleanup) end
	_artAnimCleanup = nil
end

local function applyArtStyle()
	stopArtAnim()

	local mr = G.majorRealm
	local mn = G.minorRealm
	local qn = qiNeeded()
	local prog = qn > 0 and clamp(G.qi/qn,0,1) or 0

	local REALM_STYLES = {
		[0] = {
			bgColor   = Color3.fromRGB(8,6,18),
			ringColor = Color3.fromRGB(100,80,180),
			fillColor = Color3.fromRGB(100,80,220),
			sym       = "◯",
			symSize   = 50,
			desc      = "The vessel breathes. Qi stirs within the mortal shell.",
		},
		[1] = {
			bgColor   = Color3.fromRGB(6,10,20),
			ringColor = Color3.fromRGB(80,130,220),
			fillColor = Color3.fromRGB(60,120,255),
		sym       = "Qi",
			symSize   = 42,
			desc      = "The cultivator sits still. Foundation paths align.",
			avatar    = true,
		},
		[2] = {
			bgColor   = Color3.fromRGB(6,14,12),
			ringColor = Color3.fromRGB(80,210,170),
			fillColor = Color3.fromRGB(60,200,160),
			sym       = "🧘",
		sym       = "El",
			desc      = "Elemental Qi crystallises into formation...",
			avatar    = true, orbits = true,
		},
		[3] = {
			bgColor   = Color3.fromRGB(14,10,6),
			ringColor = Color3.fromRGB(180,140,80),
			fillColor = Color3.fromRGB(200,160,80),
			sym       = "柱",
			symSize   = 46,
			desc      = "The Foundation is Forged. Stone-solid Qi roots into the earth.",
			avatar    = true, orbits = true,
		},
		[4] = {
			bgColor   = Color3.fromRGB(4,12,16),
			ringColor = Color3.fromRGB(60,200,220),
			fillColor = Color3.fromRGB(40,190,210),
			sym       = "脈",
			symSize   = 46,
			desc      = "The Meridians open. Qi flows unimpeded through every channel.",
			orbits    = true, triRing = true,
		},
		[5] = {
			bgColor   = Color3.fromRGB(4,6,20),
			ringColor = Color3.fromRGB(60,100,255),
			fillColor = Color3.fromRGB(40,80,240),
			sym       = "海",
			symSize   = 48,
			desc      = "The Qi Sea forms  -  vast, deep and limitless as the ocean.",
			orbits    = true, triRing = true, soul = true,
		},
		[6] = {
			bgColor   = Color3.fromRGB(16,12,4),
			ringColor = C.gold,
			fillColor = Color3.fromRGB(255,190,40),
			sym       = "核",
			symSize   = 46,
			desc      = "The Golden Core forged  -  a sun burns within.",
			orbits    = true, triRing = true,
		},
		[7] = {
			bgColor   = Color3.fromRGB(14,6,18),
			ringColor = Color3.fromRGB(200,100,240),
			fillColor = Color3.fromRGB(180,80,220),
			sym       = "魂",
			symSize   = 48,
			desc      = "The Nascent Soul rises  -  spirit untethered from flesh.",
			orbits    = true, triRing = true, soul = true,
		},
		[8] = {
			bgColor   = Color3.fromRGB(4,4,14),
			ringColor = Color3.fromRGB(220,80,40),
			fillColor = Color3.fromRGB(255,60,20),
			sym       = "炎",
			symSize   = 50,
			desc      = "Spirit is refined in fire. Stars bow before the cultivator.",
			triRing   = true, galaxy = true,
		},
		[9] = {
			bgColor   = Color3.fromRGB(2,2,8),
			ringColor = Color3.fromRGB(140,60,255),
			fillColor = Color3.fromRGB(120,40,240),
			sym       = "劫",
			symSize   = 52,
			desc      = "Heaven descends its Tribulation. Only the worthy survive.",
			triRing   = true, galaxy = true, shockwave = true,
		},
		[10] = {
			bgColor   = Color3.fromRGB(2,2,6),
			ringColor = Color3.fromRGB(255,220,80),
			fillColor = Color3.fromRGB(255,200,40),
			sym       = "仙",
			symSize   = 54,
			desc      = "Immortal Ascension. The heavens tremble at your name.",
			triRing   = true, galaxy = true, shockwave = true,
		},
	}

	local clampedMr = math.min(mr, 10)
	local st = REALM_STYLES[clampedMr] or REALM_STYLES[0]

	local pathTint = C.accent
	if mr >= 8 then
		if G.path=="demon" then pathTint=Color3.fromRGB(200,40,40)
		elseif G.path=="beast" then pathTint=Color3.fromRGB(220,140,40)
		elseif G.path=="architect" then pathTint=Color3.fromRGB(40,200,180)
		elseif G.path=="weaver" then pathTint=Color3.fromRGB(160,60,240)
		else pathTint=C.gold end
		st.ringColor = pathTint
	end

	tw(artFrame, {BackgroundColor3=st.bgColor}, 0.5)
	stroke(artRing, st.ringColor, 2 + mn*0.6)
	tw(artRing, {BackgroundTransparency=1}, 0.1)

	local fillH = math.max(4, 80 * prog)
	local fillW = mr == 0 and 72 or 48
	tw(artFill, {
		Size = UDim2.new(0,fillW,0,fillH),
		BackgroundColor3 = st.fillColor,
		BackgroundTransparency = mr==0 and 0.3 or 0.6,
	}, 0.4)

	if st.avatar then
		artSymbol.Visible = false
		artAvatar.Visible = true
		artAvatar.TextSize = st.symSize
	else
		artSymbol.Visible = true
		artAvatar.Visible = false
		artSymbol.Text = st.sym
		artSymbol.TextSize = st.symSize
		artSymbol.TextColor3 = st.ringColor
	end

	local showOrbits = st.orbits or false
	local showTriple = st.triRing or false
	artOrbit1.Visible = showOrbits
	artOrbit2.Visible = showTriple
	artOrbit3.Visible = showTriple

	if showOrbits then
		stroke(artOrbit1, st.ringColor, 1)
	end
	if showTriple then
		stroke(artOrbit2, st.ringColor:Lerp(Color3.new(0,0,0),0.4), 1)
		stroke(artOrbit3, st.ringColor:Lerp(Color3.new(0,0,0),0.6), 1)
	end

	if showOrbits and G.elements and #G.elements > 0 then
		local ELEM_GLYPHS = {
			["fire"]="Fi",["water"]="Wa",["earth"]="Ea",["wind"]="Wi",["lightning"]="Lt",
			["ice"]="Ic",["shadow"]="Sh",["light"]="Lg",["void"]="Vo",["chaos"]="Ch",
			["sword qi"]="Sw",["fist qi"]="Fq",["soul qi"]="魂",["fate qi"]="命",
			["heaven sword qi"]="劍",["void fist qi"]="虛",
		}
		for i=1,3 do
			local el = artElementLbls[i]
			local elem = G.elements[i]
			if elem then
				el.Visible = true
				el.Text = ELEM_GLYPHS[elem.name:lower()] or "✦"
				el.TextColor3 = st.ringColor
			else
				el.Visible = i==1 and #G.elements>=1
				if el.Visible then el.Text = "✦" end
			end
		end
	else
		for _,el in ipairs(artElementLbls) do el.Visible=false end
	end

	artGalaxy1.Visible = st.galaxy or false
	artGalaxy2.Visible = st.galaxy or false
	if st.galaxy then
		tw(artGalaxy1,{TextColor3=pathTint:Lerp(Color3.new(0,0,0),0.4)},0.6)
		tw(artGalaxy2,{TextColor3=pathTint},0.6)
	end

	for _,s in ipairs(artStars) do
		tw(s,{BackgroundTransparency = mr>=4 and RNG:NextNumber(0.3,0.8) or 1},0.8)
	end

	artShockwave.Visible = st.shockwave or false

	local mr_ = MAJOR_REALMS[mr+1] or MAJOR_REALMS[1]
	artRealmLbl.Text = (mr_.name or "Unknown").."   -   "..(MINOR_STAGES[mn+1] or "Stage I")
	artDesc.Text = st.desc

	local alive = true
	_artAnimCleanup = function() alive=false end

	if mr == 0 then
		task.spawn(function()
			while alive and artFill and artFill.Parent do
				tw(artFill,{BackgroundTransparency=0.15},0.7+prog*0.4)
				task.wait(0.8)
				tw(artFill,{BackgroundTransparency=0.5},0.7)
				task.wait(0.8)
			end
		end)

	elseif mr == 1 then
		task.spawn(function()
			while alive and artRing and artRing.Parent do
				tw(artRing,{Size=UDim2.new(0,122,0,122)},2.0)
				task.wait(2.1)
				tw(artRing,{Size=UDim2.new(0,106,0,106)},1.8)
				task.wait(1.9)
			end
		end)

	elseif mr == 2 then
		task.spawn(function()
			local t=0; local r=56
			while alive and artFrame and artFrame.Parent do
				t=t+0.04
				for i,el in ipairs(artElementLbls) do
					if el.Visible then
						local ang = t + (i-1)*(math.pi*2/3)
						el.Position = UDim2.new(0.5,math.cos(ang)*r-13,0.5,math.sin(ang)*r-13)
					end
				end
				task.wait(0.033)
			end
		end)

	elseif mr == 3 then
		task.spawn(function()
			local t=0; local r=56
			while alive and artFrame and artFrame.Parent do
				t=t+0.06
				for i,el in ipairs(artElementLbls) do
					if el.Visible then
						local ang = t + (i-1)*(math.pi*2/3)
						el.Position = UDim2.new(0.5,math.cos(ang)*r-13,0.5,math.sin(ang)*r-13)
					end
				end
				task.wait(0.033)
			end
		end)
		task.spawn(function()
			while alive and artOrbit1 and artOrbit1.Parent do
				tw(artRing,{Size=UDim2.new(0,118,0,118)},1.0)
				tw(artOrbit1,{Size=UDim2.new(0,148,0,148)},1.2)
				task.wait(1.3)
				tw(artRing,{Size=UDim2.new(0,108,0,108)},0.9)
				tw(artOrbit1,{Size=UDim2.new(0,136,0,136)},1.0)
				task.wait(1.1)
			end
		end)

	elseif mr == 4 then
		task.spawn(function()
			while alive and artSymbol and artSymbol.Parent do
				tw(artSymbol,{Position=UDim2.new(0.5,0,0.5,-20),TextTransparency=0},1.4)
				task.wait(1.5)
				tw(artSymbol,{Position=UDim2.new(0.5,0,0.5,-32),TextTransparency=0.3},1.4)
				task.wait(1.5)
			end
		end)
		artSymbol.Visible=true; artAvatar.Visible=true -- both visible: soul above avatar
		artSymbol.Text="魂"; artSymbol.TextSize=34; artSymbol.TextColor3=Color3.fromRGB(200,100,240)
		artAvatar.Visible=true
		task.spawn(function()
			local t=0; local r=56
			while alive and artFrame and artFrame.Parent do
				t=t+0.05
				for i,el in ipairs(artElementLbls) do
					if el.Visible then
						local ang = t + (i-1)*(math.pi*2/3)
						el.Position = UDim2.new(0.5,math.cos(ang)*r-13,0.5,math.sin(ang)*r-13)
					end
				end
				task.wait(0.033)
			end
		end)

	elseif mr == 5 then
		task.spawn(function()
			while alive and artGalaxy1 and artGalaxy1.Parent do
				tw(artGalaxy1,{Rotation=artGalaxy1.Rotation+360},8)
				task.wait(8.1)
			end
		end)
		task.spawn(function()
			while alive and artRing and artRing.Parent do
				tw(artRing,{Size=UDim2.new(0,130,0,130)},1.5)
				stroke(artRing,Color3.fromRGB(255,100,40),3)
				task.wait(1.6)
				tw(artRing,{Size=UDim2.new(0,110,0,110)},1.3)
				stroke(artRing,pathTint,2)
				task.wait(1.4)
			end
		end)

	elseif mr >= 6 then
		task.spawn(function()
			while alive and artShockwave and artShockwave.Parent do
				artShockwave.Size=UDim2.new(0,10,0,10); artShockwave.BackgroundTransparency=1
				tw(artShockwave,{Size=UDim2.new(0,240,0,240),BackgroundTransparency=0},0.1)
				task.wait(0.2)
				tw(artShockwave,{Size=UDim2.new(0,320,0,320),BackgroundTransparency=1},1.8)
				task.wait(3.5+RNG:NextNumber(0,2))
			end
		end)
		task.spawn(function()
			while alive and artGalaxy1 and artGalaxy1.Parent do
				tw(artGalaxy1,{Rotation=artGalaxy1.Rotation+360},5)
				task.wait(5.1)
			end
		end)
		task.spawn(function()
			while alive and artGalaxy2 and artGalaxy2.Parent do
				tw(artGalaxy2,{TextTransparency=0.8},2.0)
				task.wait(2.1)
				tw(artGalaxy2,{TextTransparency=0},1.8)
				task.wait(1.9)
			end
		end)
	end

	if mr >= 4 then
		task.spawn(function()
			while alive and artFrame and artFrame.Parent do
				local s=artStars[RNG:NextInteger(1,#artStars)]
				if s then tw(s,{BackgroundTransparency=RNG:NextNumber(0.1,0.95)},RNG:NextNumber(0.5,1.5)) end
				task.wait(RNG:NextNumber(0.3,0.8))
			end
		end)
	end
end

local function updateArt()
	applyArtStyle()
	local qn = qiNeeded()
	local frac = qn > 0 and math.clamp(G.qi / qn, 0, 1) or 0
	-- Update Qi/mult labels
	local function fmt(n) if n>=1e9 then return string.format("%.1fB",n/1e9) elseif n>=1e6 then return string.format("%.1fM",n/1e6) elseif n>=1e3 then return string.format("%.1fK",n/1e3) else return tostring(math.floor(n)) end end
	ciQi.Text = "Qi  "..fmt(math.floor(G.qi)).." / "..fmt(qn)
	ciMult.Text = "x"..string.format("%.3f",G.qiMultiplier).."  Qi Mult"
	-- Meditating figure fill — colour by path, fills bottom→top
	if artMedContainer and artMedFill then
		local pathFillCol = G.path=="demon" and Color3.fromRGB(220,40,80)
			or G.path=="beast" and Color3.fromRGB(220,160,40)
			or G.path=="human" and Color3.fromRGB(60,180,255)
			or G.path=="neutral" and Color3.fromRGB(160,120,255)
			or C.accent
		artMedFill.BackgroundColor3 = pathFillCol
		-- Container height scales with qi fraction (0 → 108px)
		tw(artMedContainer, {Size=UDim2.new(0,108,0,math.floor(frac*108))}, 0.3)
		-- Also tint the figure parts
		if medGlow then medGlow.BackgroundColor3 = pathFillCol end
	end
	updateSidebar()
	-- Realm hint
	local XianDataH = require(game.ReplicatedStorage.XianData)
	local hints = XianDataH.REALM_HINTS and XianDataH.REALM_HINTS[G.majorRealm + 1]
	if hints and #hints > 0 then
		local hintIdx = (math.floor(tick() / 8) % #hints) + 1
		qolLbl.Text = "〜 " .. hints[hintIdx] .. " 〜"
	else
		local comment = XianSystems.getCultivateComment(G.majorRealm, frac)
		qolLbl.Text = comment ~= "" and ("〜 "..comment.." 〜") or ""
	end
end
local function doBreakthrough()
	if G.breakingThrough then return end
	G.breakingThrough = true
	addLog("Breakthrough!")
	tw(artFrame, {BackgroundColor3=C.gold}, 0.3)
	task.wait(0.5)
	G.minorRealm = G.minorRealm + 1
	if G.minorRealm >= 15 then
		G.minorRealm = 0
		G.majorRealm = G.majorRealm + 1
		local mr = MAJOR_REALMS[G.majorRealm+1]
		local XianDataBT = require(game.ReplicatedStorage.XianData)
		local rg = XianDataBT.getRealmGroup and XianDataBT.getRealmGroup(G.majorRealm)
		local groupTag = rg and ("  ["..rg.label.."]") or ""
		addLog("★ Major Breakthrough → "..(mr and mr.name or "Immortal")..groupTag)
		chapterLabel.Text = (mr and mr.name or "Immortal")..groupTag
		if (G.taintBreakthroughs or 0) > 0 then
			G.taintBreakthroughs = G.taintBreakthroughs - 1
			recalcMult()
			if G.taintBreakthroughs == 0 then addLog("Demonic Taint has faded. Full Qi restored.") end
		end
	end
	G.qi = 0
	recalcHp()  -- exponential HP scaling: realm + bloodline rarity + endurance
	if G.bloodline and G.bloodline.specialBloodlineEffect then
		local sbe = G.bloodline.specialBloodlineEffect
		if sbe.hpRestoreOnBreak then G.hp = math.floor(G.hpMax * sbe.hpRestoreOnBreak) end
		if sbe.hpPerStage then G.hpMax = G.hpMax + sbe.hpPerStage end
		if sbe.hpPerBreakthrough then G.hpMax = G.hpMax + sbe.hpPerBreakthrough end
	end
	if G.clan and G.clan.specialAbility then
		local sa = G.clan.specialAbility
		if sa.id == "dragon_bloodline_surge" then
			G._dragonBreakthroughMult = (G._dragonBreakthroughMult or 0) + (sa.multPerBreakthrough or 0.1)
			addLog("Dragon Surge: breakthrough mult stacked!")
		end
		if sa.id == "phoenix_rebirth" then
			G.hp = math.min(G.hp + math.floor(G.hpMax * (sa.hpOnBreakthrough or 0.3)), G.hpMax)
		end
		if sa.id == "heaven_edict" and sa.insightPerBreakthrough then
			G.insight = math.min(G.insight + sa.insightPerBreakthrough, G.insightMax)
		end
	end
	recalcMult()
	tw(artFrame, {BackgroundColor3=C.bg}, 0.6)
	updateArt()
	G.breakingThrough = false
	saveG()  -- save on every breakthrough
end

local _cultivateCooldown = false
local function doCultivateOnce()
	if G.path == "none" then cultivateStatus.Text = "Choose a path first."; return end
	if _cultivateCooldown then return end
	_cultivateCooldown = true
	cultivateBtn.Active = false
	cultivateBtn.Text = "..."
	-- Calculate cooldown duration
	local agiCD = math.max(0.2, 1.5 - ((G.body.agility or 1)-1)*0.1)
	local bldCD = XianSystems.getBloodlineCDReduction(G)
	local reincCD = XianSystems.getReincCDReduction(G)
	local finalCD = math.max(0.15, agiCD - bldCD - reincCD)
	-- Apply Qi gain inside pcall so cooldown always resets
	local ok, err = pcall(function()
		-- ── Per-realm click target (grows 1.13x each realm) ───────────────
		local maj = G.majorRealm or 0
		local CLICK_TARGET = math.max(1, math.floor(80 * (1.13 ^ maj)))
		local qiReq = qiNeeded()
		local pathMult = G.path=="demon" and 1.4 or G.path=="beast" and 1.2 or 1.0
		local strBonus = ((G.body.strength or 1) - 1) * 0.5
		local baseGain = math.max(1, (qiReq / CLICK_TARGET) * pathMult + strBonus)
		-- ── All multipliers ───────────────────────────────────────────────
		local sectMult = ((G.sect and G.sect.rankMultiplier) or 1.0)
			+ ((G.sect and G.sect.pactBonusActive and G.sect.pactQiBonus) or 0)
		local reincQiBonus = XianSystems.getReincQiBonus(G)
		local boostMult = 1.0
		if G.activeBoosts then
			local now = tick()
			for i = #G.activeBoosts, 1, -1 do
				local b = G.activeBoosts[i]
				if b.endsAt <= now then table.remove(G.activeBoosts, i)
				else boostMult = boostMult + (b.qiMultBonus or 0) end
			end
		end
		local gain = math.max(1, math.floor(baseGain * G.qiMultiplier * sectMult * reincQiBonus * boostMult))
		G.qi = math.min((G.qi or 0) + gain, qiNeeded())
		local pathName = (G.path ~= "none" and G.path or "human"):upper()
		cultivateStatus.Text = "+"..gain.." Qi  |  click again to continue"
		pathBonusLbl.Text = pathName.." PATH  x"..string.format("%.3f", G.qiMultiplier)
		updateArt()
		-- ── Clan / bloodline procs ────────────────────────────────────────
		local clanExtraMult, clanDoubled = XianSystems.checkClanCultivateProc(G)
		local blExtraMult, blHpBonus, _ = XianSystems.checkBloodlineCultivateProc(G)
		if clanDoubled or blExtraMult > 0 or clanExtraMult > 0 then
			local procGain = math.max(1, math.floor(baseGain * G.qiMultiplier
				* ((clanDoubled and 1 or 0) + blExtraMult + clanExtraMult)))
			G.qi = math.min((G.qi or 0) + procGain, qiNeeded())
			if clanDoubled then addLog("Clan proc! +"..procGain.." Qi") end
			if blExtraMult > 0 then addLog("Bloodline surge! +"..procGain.." Qi") end
			updateArt()
		end
		if blHpBonus > 0 then G.hp = math.min((G.hp or 50) + blHpBonus, G.hpMax) end
		local perAtkPct = math.min(0.15, ((G.body.perception or 1)-1) * (0.14/100))
		G.atk = calcAtk(G.majorRealm, G.minorRealm, G.talent, G.body.strength)
		G.atkMult = (1.0 + perAtkPct) * (G.constitutionAtkMult or 1.0)
		local kMod = XianSystems.getBloodlineKarmaMod(G)
		if kMod ~= 0 then G.karma = math.clamp((G.karma or 0) + kMod, -250, 250) end
		if G.path == "demon" then G.karma = math.clamp((G.karma or 0) - 0.05, -250, 250) end
		if (G.qi or 0) >= qiNeeded() and (G.majorRealm or 0) < 30 then task.spawn(doBreakthrough) end
	end)
	if not ok then warn("Cultivate error: "..tostring(err)) end
	-- ── Cooldown countdown displayed on button ────────────────────────────
	task.spawn(function()
		local remaining = finalCD
		while remaining > 0.05 do
			local pathCol = G.path=="demon" and C.demon or G.path=="beast" and C.beast or C.accent
			cultivateBtn.BackgroundColor3 = pathCol:Lerp(Color3.fromRGB(6,4,14), 0.5)
			cultivateBtn.Text = string.format("%.1fs", math.max(0, remaining))
			task.wait(0.1)
			remaining = remaining - 0.1
		end
		tw(cultivateBtn, {BackgroundColor3=C.accent}, 0.2)
		cultivateBtn.Text = "CULTIVATE"
		cultivateBtn.Active = true
		_cultivateCooldown = false
	end)
end
cultivateBtn.MouseButton1Click:Connect(doCultivateOnce)


task.spawn(function()
	while true do
		task.wait(0.1)
		if G.autoCultivate and not cultivateCooldown and G.path ~= "none" then
			doCultivateOnce()
		end
	end
end)

-- ── Neutral Karma Storyline Introduction ─────────────────────────────────────
-- First-time players with no karma see the Neutral storyline opening notification
task.defer(function()
	task.wait(2)  -- wait for UI to settle after game start
	if not G.flags then G.flags = {} end
	if (G.karma or 0) == 0 and not G.flags.neutralIntroShown then
		G.flags.neutralIntroShown = true
		pcall(saveG)
		addLog("─────────────────────────────────")
		addLog("STORYLINE UNLOCKED:  Neutral  — The Mortal Beginning")
		addLog("You begin with no alignment. Your choices will shape your fate.")
		addLog("Open the Story tab to begin your journey.")
		addLog("─────────────────────────────────")
	end
end)


-- ── Karma Alignment Tables (file scope to avoid local register overflow) ──────
local KARMA_GOOD = {
	{min=1,   max=9,   name="Lawful",             col=Color3.fromRGB(180,220,255)},
	{min=10,  max=29,  name="Orthodox",            col=Color3.fromRGB(140,200,255)},
	{min=30,  max=59,  name="Righteous",           col=Color3.fromRGB(100,180,255)},
	{min=60,  max=99,  name="Benevolent",          col=Color3.fromRGB(80,210,180)},
	{min=100, max=149, name="Saintly",             col=Color3.fromRGB(120,240,160)},
	{min=150, max=199, name="Divine Virtue",       col=Color3.fromRGB(200,255,160)},
	{min=200, max=250, name="Heavenly Dao",        col=Color3.fromRGB(255,255,180)},
}
local KARMA_BAD = {
	{min=-1,   max=-9,   name="Wayward",           col=Color3.fromRGB(220,160,160)},
	{min=-10,  max=-29,  name="Wicked",            col=Color3.fromRGB(220,120,120)},
	{min=-30,  max=-59,  name="Malicious",         col=Color3.fromRGB(220,80,80)},
	{min=-60,  max=-99,  name="Sinister",          col=Color3.fromRGB(200,60,60)},
	{min=-100, max=-149, name="Demonic",           col=Color3.fromRGB(180,40,100)},
	{min=-150, max=-199, name="Calamitous",        col=Color3.fromRGB(160,20,80)},
	{min=-200, max=-250, name="Heaven Defying Evil",col=Color3.fromRGB(140,0,60)},
}
local function getKarmaAlignment()
	local k = G.karma or 0
	if k >= 1 then
		for _, tier in ipairs(KARMA_GOOD) do
			if k >= tier.min and k <= tier.max then return tier.name, tier.col, k/250, true end
		end
		return KARMA_GOOD[#KARMA_GOOD].name, KARMA_GOOD[#KARMA_GOOD].col, math.min(k/250,1), true
	elseif k <= -1 then
		for _, tier in ipairs(KARMA_BAD) do
			if k >= tier.min and k <= tier.max then return tier.name, tier.col, math.min(math.abs(k)/250,1), false end
		end
		return KARMA_BAD[#KARMA_BAD].name, KARMA_BAD[#KARMA_BAD].col, math.min(math.abs(k)/250,1), false
	end
	return "Neutral", Color3.fromRGB(160,160,160), 0, nil
end
-- Story step definitions live at file scope to avoid local register limits
local NL2 = string.char(10)
-- Load the main story module and merge into STEPS
local STEPS = {}
local _XianStory = require(game.ReplicatedStorage.XianStory)
-- Wrap XianStory steps into STEPS with runtime G references injected into onTick closures
for id, step in pairs(_XianStory) do
	-- Patch loop onTick functions to receive live G/qiNeeded/hpMax references
	if step.loops then
		for _, lp in ipairs(step.loops) do
			if lp.onTick then
				local origTick = lp.onTick
				lp.onTick = function()
					origTick(G, qiNeeded, G.hpMax or 50)
				end
			end
		end
	end
	STEPS[id] = step
end
-- ── Story card builder functions (file scope) ────────────────────────────────
-- Colours used by card builders; assigned once story tab builds, re-used each render
local _storyIA = Color3.fromRGB(255,185,80)
local _storyLA = Color3.fromRGB(80,210,145)
local _storyCA = Color3.fromRGB(205,145,255)
local function mkInfo(par,title,desc,ac)
	local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,0); f.AutomaticSize=Enum.AutomaticSize.Y
	f.BackgroundColor3=ac:Lerp(Color3.new(0,0,0),0.85); f.BorderSizePixel=0; corner(f,8)
	stroke(f,ac:Lerp(Color3.new(0,0,0),0.35),1.3); f.Parent=par
	local pp=Instance.new("UIPadding"); pp.PaddingTop=UDim.new(0,11); pp.PaddingBottom=UDim.new(0,11); pp.PaddingLeft=UDim.new(0,11); pp.PaddingRight=UDim.new(0,11); pp.Parent=f
	local ll=Instance.new("UIListLayout"); ll.Padding=UDim.new(0,5); ll.Parent=f
	local tl=Instance.new("TextLabel"); tl.BackgroundTransparency=1; tl.TextSize=15; tl.Font=Enum.Font.GothamBold; tl.TextColor3=ac; tl.TextXAlignment=Enum.TextXAlignment.Left; tl.TextWrapped=true; tl.Size=UDim2.new(1,0,0,0); tl.AutomaticSize=Enum.AutomaticSize.Y; tl.Text=title; tl.Parent=f
	local dl=Instance.new("TextLabel"); dl.BackgroundTransparency=1; dl.TextSize=13; dl.Font=Enum.Font.Gotham; dl.TextColor3=C.dim; dl.TextXAlignment=Enum.TextXAlignment.Left; dl.TextWrapped=true; dl.Size=UDim2.new(1,0,0,0); dl.AutomaticSize=Enum.AutomaticSize.Y; dl.Text=desc; dl.Parent=f
	return f
end
local function mkAction(par,title,desc,ac,onClick)
	local f=Instance.new("TextButton"); f.Size=UDim2.new(1,0,0,0); f.AutomaticSize=Enum.AutomaticSize.Y
	f.BackgroundColor3=ac:Lerp(Color3.new(0,0,0),0.78); f.AutoButtonColor=false; f.BorderSizePixel=0; f.Text=""; corner(f,8)
	stroke(f,ac:Lerp(Color3.new(0,0,0),0.2),2); f.Parent=par
	local pp=Instance.new("UIPadding"); pp.PaddingTop=UDim.new(0,11); pp.PaddingBottom=UDim.new(0,11); pp.PaddingLeft=UDim.new(0,11); pp.PaddingRight=UDim.new(0,11); pp.Parent=f
	local ll=Instance.new("UIListLayout"); ll.Padding=UDim.new(0,5); ll.Parent=f
	local ar=Instance.new("TextLabel"); ar.BackgroundTransparency=1; ar.TextSize=12; ar.Font=Enum.Font.GothamBold; ar.TextColor3=ac; ar.TextXAlignment=Enum.TextXAlignment.Left; ar.Size=UDim2.new(1,0,0,16); ar.Text=">> SELECT"; ar.Parent=f
	local tl=Instance.new("TextLabel"); tl.BackgroundTransparency=1; tl.TextSize=16; tl.Font=Enum.Font.GothamBold; tl.TextColor3=ac; tl.TextXAlignment=Enum.TextXAlignment.Left; tl.TextWrapped=true; tl.Size=UDim2.new(1,0,0,0); tl.AutomaticSize=Enum.AutomaticSize.Y; tl.Text=title; tl.Parent=f
	local dl=Instance.new("TextLabel"); dl.BackgroundTransparency=1; dl.TextSize=13; dl.Font=Enum.Font.Gotham; dl.TextColor3=Color3.fromRGB(215,205,230); dl.TextXAlignment=Enum.TextXAlignment.Left; dl.TextWrapped=true; dl.Size=UDim2.new(1,0,0,0); dl.AutomaticSize=Enum.AutomaticSize.Y; dl.Text=desc; dl.Parent=f
	f.MouseEnter:Connect(function() tw(f,{BackgroundColor3=ac:Lerp(Color3.new(0,0,0),0.50)},0.1) end)
	f.MouseLeave:Connect(function() tw(f,{BackgroundColor3=ac:Lerp(Color3.new(0,0,0),0.78)},0.15) end)
	f.MouseButton1Click:Connect(onClick or function() end)
	return f
end
local _activeLoops = {}
local function mkLoop(par,loopId,title,desc,reward,intervalSecs,onTick)
	local isActive = false
	local interval = intervalSecs or 4
	local LA = _storyLA
	local f=Instance.new("TextButton"); f.Size=UDim2.new(1,0,0,0); f.AutomaticSize=Enum.AutomaticSize.Y
	f.BackgroundColor3=LA:Lerp(Color3.new(0,0,0),0.82); f.AutoButtonColor=false; f.BorderSizePixel=0; f.Text=""; corner(f,8)
	stroke(f,LA:Lerp(Color3.new(0,0,0),0.4),1.3); f.Parent=par
	local pp=Instance.new("UIPadding"); pp.PaddingTop=UDim.new(0,10); pp.PaddingBottom=UDim.new(0,8); pp.PaddingLeft=UDim.new(0,9); pp.PaddingRight=UDim.new(0,9); pp.Parent=f
	local ll=Instance.new("UIListLayout"); ll.Padding=UDim.new(0,4); ll.Parent=f
	local statusLbl=Instance.new("TextLabel"); statusLbl.BackgroundTransparency=1; statusLbl.TextSize=11; statusLbl.Font=Enum.Font.GothamBold; statusLbl.TextColor3=C.dim; statusLbl.TextXAlignment=Enum.TextXAlignment.Left; statusLbl.Size=UDim2.new(1,0,0,14); statusLbl.Text="[ IDLE ]"; statusLbl.Parent=f
	local tl=Instance.new("TextLabel"); tl.BackgroundTransparency=1; tl.TextSize=15; tl.Font=Enum.Font.GothamBold; tl.TextColor3=LA; tl.TextXAlignment=Enum.TextXAlignment.Left; tl.TextWrapped=true; tl.Size=UDim2.new(1,0,0,0); tl.AutomaticSize=Enum.AutomaticSize.Y; tl.Text=title; tl.Parent=f
	local dl=Instance.new("TextLabel"); dl.BackgroundTransparency=1; dl.TextSize=13; dl.Font=Enum.Font.Gotham; dl.TextColor3=C.dim; dl.TextXAlignment=Enum.TextXAlignment.Left; dl.TextWrapped=true; dl.Size=UDim2.new(1,0,0,0); dl.AutomaticSize=Enum.AutomaticSize.Y; dl.Text=desc; dl.Parent=f
	local rl=Instance.new("TextLabel"); rl.BackgroundTransparency=1; rl.TextSize=12; rl.Font=Enum.Font.GothamBold; rl.TextColor3=Color3.fromRGB(120,230,145); rl.TextXAlignment=Enum.TextXAlignment.Left; rl.Size=UDim2.new(1,0,0,15); rl.Text=reward or ""; rl.Parent=f
	local barTrack=Instance.new("Frame"); barTrack.Size=UDim2.new(1,0,0,5); barTrack.BackgroundColor3=Color3.fromRGB(20,16,36); barTrack.BorderSizePixel=0; corner(barTrack,3); barTrack.Parent=f
	local barFill=Instance.new("Frame"); barFill.Size=UDim2.new(0,0,1,0); barFill.BackgroundColor3=LA; barFill.BorderSizePixel=0; corner(barFill,3); barFill.Parent=barTrack
	f.MouseButton1Click:Connect(function()
		isActive = not isActive
		_activeLoops[loopId] = isActive
		if isActive then
			statusLbl.Text="[ RUNNING ]"; statusLbl.TextColor3=Color3.fromRGB(100,230,140)
			tw(f,{BackgroundColor3=LA:Lerp(Color3.new(0,0,0),0.60)},0.12)
			task.spawn(function()
				while _activeLoops[loopId] and f.Parent do
					local elapsed,step = 0,0.05
					barFill.Size=UDim2.new(0,0,1,0)
					while elapsed<interval and _activeLoops[loopId] and f.Parent do
						elapsed=elapsed+step; barFill.Size=UDim2.new(math.min(elapsed/interval,1),0,1,0); task.wait(step)
					end
					if not (_activeLoops[loopId] and f.Parent) then break end
					barFill.Size=UDim2.new(1,0,1,0)
					if onTick then
						local bq=G.qi or 0; onTick(G, qiNeeded(), G.qiMultiplier or 1)
						if (G.qi or 0)>bq then
							G.qi=math.min(G.qi,qiNeeded()); updateArt(); updateSidebar()
							if G.qi>=qiNeeded() and G.majorRealm<30 then task.spawn(doBreakthrough) end
						else updateSidebar() end
					end
					tw(f,{BackgroundColor3=LA:Lerp(Color3.new(0,0,0),0.45)},0.10); task.wait(0.12)
					tw(f,{BackgroundColor3=LA:Lerp(Color3.new(0,0,0),0.60)},0.20); barFill.Size=UDim2.new(0,0,1,0)
				end
				if f.Parent then statusLbl.Text="[ IDLE ]"; statusLbl.TextColor3=C.dim; tw(f,{BackgroundColor3=LA:Lerp(Color3.new(0,0,0),0.82)},0.2); barFill.Size=UDim2.new(0,0,1,0) end
			end)
		else
			_activeLoops[loopId]=false; statusLbl.Text="[ IDLE ]"; statusLbl.TextColor3=C.dim
			tw(f,{BackgroundColor3=LA:Lerp(Color3.new(0,0,0),0.82)},0.2); barFill.Size=UDim2.new(0,0,1,0)
		end
	end)
	return f
end
local function mkChoice(par,title,desc,karmaEffect,onClick,isMajor)
	local CA = _storyCA
	local kc=karmaEffect>0 and Color3.fromRGB(100,225,155) or karmaEffect<0 and Color3.fromRGB(225,90,90) or C.dim
	local ks=karmaEffect>0 and ("+"..karmaEffect.." Karma") or karmaEffect<0 and (karmaEffect.." Karma") or "Neutral"
	local borderCol=isMajor and C.gold or CA:Lerp(Color3.new(0,0,0),0.28)
	local bgCol=isMajor and Color3.fromRGB(22,18,6) or CA:Lerp(Color3.new(0,0,0),0.82)
	local f=Instance.new("TextButton"); f.Size=UDim2.new(1,0,0,0); f.AutomaticSize=Enum.AutomaticSize.Y
	f.BackgroundColor3=bgCol; f.AutoButtonColor=false; f.BorderSizePixel=0; f.Text=""; corner(f,8)
	stroke(f,borderCol,isMajor and 2.0 or 1.6); f.Parent=par
	local pp=Instance.new("UIPadding"); pp.PaddingTop=UDim.new(0,11); pp.PaddingBottom=UDim.new(0,11); pp.PaddingLeft=UDim.new(0,11); pp.PaddingRight=UDim.new(0,11); pp.Parent=f
	local ll=Instance.new("UIListLayout"); ll.Padding=UDim.new(0,4); ll.Parent=f
	if isMajor then
		local badge=Instance.new("TextLabel"); badge.BackgroundTransparency=1; badge.TextSize=10; badge.Font=Enum.Font.GothamBold
		badge.TextColor3=C.gold; badge.TextXAlignment=Enum.TextXAlignment.Left
		badge.Size=UDim2.new(1,0,0,13); badge.Text="★ MAJOR CHOICE: shapes your story for good"; badge.Parent=f
	end
	local tl=Instance.new("TextLabel"); tl.BackgroundTransparency=1; tl.TextSize=14; tl.Font=Enum.Font.GothamBold
	tl.TextColor3=isMajor and C.gold or CA; tl.TextXAlignment=Enum.TextXAlignment.Left; tl.TextWrapped=true
	tl.Size=UDim2.new(1,0,0,0); tl.AutomaticSize=Enum.AutomaticSize.Y; tl.Text=title; tl.Parent=f
	local dl=Instance.new("TextLabel"); dl.BackgroundTransparency=1; dl.TextSize=12; dl.Font=Enum.Font.Gotham
	dl.TextColor3=Color3.fromRGB(205,190,218); dl.TextXAlignment=Enum.TextXAlignment.Left; dl.TextWrapped=true
	dl.Size=UDim2.new(1,0,0,0); dl.AutomaticSize=Enum.AutomaticSize.Y; dl.Text=desc; dl.Parent=f
	local kl=Instance.new("TextLabel"); kl.BackgroundTransparency=1; kl.TextSize=11; kl.Font=Enum.Font.GothamBold
	kl.TextColor3=kc; kl.TextXAlignment=Enum.TextXAlignment.Left; kl.Size=UDim2.new(1,0,0,13); kl.Text=ks; kl.Parent=f
	local hoverBg=isMajor and Color3.fromRGB(35,28,8) or CA:Lerp(Color3.new(0,0,0),0.58)
	f.MouseEnter:Connect(function() tw(f,{BackgroundColor3=hoverBg},0.1) end)
	f.MouseLeave:Connect(function() tw(f,{BackgroundColor3=bgCol},0.15) end)
	f.MouseButton1Click:Connect(function()
		tw(f,{BackgroundColor3=isMajor and Color3.fromRGB(50,40,10) or CA:Lerp(Color3.new(1,1,1),0.12)},0.08); task.wait(0.15)
		tw(f,{BackgroundColor3=bgCol},0.2)
		if onClick then onClick() end
	end)
	return f
end
local function mkLocked(par,ac,msg)
	local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,50); f.BackgroundColor3=Color3.fromRGB(10,8,18); f.BorderSizePixel=0; corner(f,8); stroke(f,ac:Lerp(Color3.new(0,0,0),0.6),0.7); f.Parent=par
	local l=lbl(f,msg or "Locked",13,C.dim); l.Size=UDim2.new(1,-12,1,0); l.Position=UDim2.new(0,6,0,0); l.TextWrapped=true; l.TextXAlignment=Enum.TextXAlignment.Center
end
-- Event log (file scope so addLogEntry can be referenced from consequence engine)
local logF = nil  -- assigned when story tab builds
local logEntryCount = 0
local function addLogEntry(title,body,titleCol)
	if not logF then return end
	logF.Visible=true
	logEntryCount=logEntryCount+1
	local entryNum=logEntryCount
	local entryFrame=Instance.new("Frame"); entryFrame.Size=UDim2.new(1,0,0,0); entryFrame.AutomaticSize=Enum.AutomaticSize.Y
	entryFrame.BackgroundTransparency=1; entryFrame.BorderSizePixel=0; entryFrame.LayoutOrder=-entryNum; entryFrame.Parent=logF
	local eList=Instance.new("UIListLayout"); eList.Padding=UDim.new(0,4); eList.SortOrder=Enum.SortOrder.LayoutOrder; eList.Parent=entryFrame
	local sep=Instance.new("Frame"); sep.Size=UDim2.new(1,0,0,1); sep.BackgroundColor3=Color3.fromRGB(60,50,80); sep.BorderSizePixel=0; sep.LayoutOrder=1; sep.Parent=entryFrame
	local numLbl=Instance.new("TextLabel"); numLbl.BackgroundTransparency=1; numLbl.TextSize=10; numLbl.Font=Enum.Font.GothamBold
	numLbl.TextColor3=Color3.fromRGB(100,85,140); numLbl.TextXAlignment=Enum.TextXAlignment.Left
	numLbl.Size=UDim2.new(1,0,0,13); numLbl.Text="#"..entryNum.."  (latest)"; numLbl.LayoutOrder=2; numLbl.Parent=entryFrame
	local et=Instance.new("TextLabel"); et.BackgroundTransparency=1; et.TextSize=16; et.Font=Enum.Font.GothamBold; et.TextColor3=titleCol or Color3.fromRGB(255,205,100); et.TextXAlignment=Enum.TextXAlignment.Left; et.TextWrapped=true; et.Size=UDim2.new(1,0,0,0); et.AutomaticSize=Enum.AutomaticSize.Y; et.Text=title; et.LayoutOrder=3; et.Parent=entryFrame
	local ed=Instance.new("TextLabel"); ed.BackgroundTransparency=1; ed.TextSize=13; ed.Font=Enum.Font.Gotham; ed.TextColor3=Color3.fromRGB(200,192,222); ed.TextXAlignment=Enum.TextXAlignment.Left; ed.TextWrapped=true; ed.Size=UDim2.new(1,0,0,0); ed.AutomaticSize=Enum.AutomaticSize.Y; ed.Text=body; ed.LayoutOrder=4; ed.Parent=entryFrame
	for _, child in ipairs(logF:GetChildren()) do
		if child:IsA("Frame") and child ~= entryFrame then
			local nl=child:FindFirstChildWhichIsA("TextLabel")
			if nl and nl.Text:find("%(latest%)") then nl.Text=nl.Text:gsub("  %(latest%)","") end
		end
	end
end
-- VARIANTS (file scope)
local VARIANTS = {}
VARIANTS.none = {
	{id="v_wander",  title="Wander the outskirts",            desc="Step into the open wilds with no plan. Let the world show you what you are.",              karma=0,  nextStep="outskirts_wander", location="outskirts"},
	{id="v_town",    title="Head to Ironveil Town",           desc="Smoke on the horizon. A mining settlement — people, work, honest coin.",                   karma=2,  nextStep="ironveil_arrive",  location="ironveil_town"},
	{id="v_temple",  title="Seek the mountain temple",        desc="An ancient structure crowns the nearest peak. Silence, meditation, hidden texts.",          karma=3,  nextStep="temple_arrive",    location="mountain_temple"},
	{id="v_ravine",  title="Descend into the dark ravine",    desc="Cold wind from a shadowed gorge. Something powerful waits below.",                          karma=-3, nextStep="ravine_arrive",    location="dark_ravine"},
	{id="v_caravan", title="Join a merchant caravan",         desc="A caravan passes. The merchant offers a place. See the world and earn coin.",               karma=0,  nextStep="caravan_life",     location="caravan_road"},
}
VARIANTS.beast = {
	{id="bv_hunt",   title="Hunt the spirit beasts",          desc="You are drawn to the wild hierarchy. The strong eat. The weak feed them.",                 karma=-3, nextStep="outskirts_hunt",   location="outskirts"},
	{id="bv_lair",   title="Find a beast's den",              desc="A powerful beast's territory. Claim it or learn from observing its dominance.",             karma=0,  nextStep="outskirts_wander", location="outskirts"},
	{id="bv_bond",   title="Attempt to tame a spirit beast",  desc="Strength through trust rather than conquest. Another way entirely.",                        karma=5,  nextStep="outskirts_wander", location="outskirts"},
	{id="bv_river",  title="Follow the spirit river upstream",desc="The beasts all drink from the same source. Follow the Qi — an ancient beast spring awaits.",karma=0,  nextStep="beast_spring",     location="outskirts"},
	{id="bv_alone",  title="Retreat deep into wilderness",    desc="No settlements. No cultivators. Just you and the land. Pure instinct.",                     karma=1,  nextStep="outskirts_hunt",   location="outskirts"},
}
VARIANTS.human = {
	{id="hv_temple", title="Dedicate yourself to the temple", desc="Discipline, scripture, and breathing. The human path begins with structure.",               karma=5,  nextStep="temple_enlighten", location="mountain_temple"},
	{id="hv_protect",title="Offer protection to Ironveil",    desc="The town is vulnerable. A cultivator who protects the innocent builds true strength.",      karma=8,  nextStep="ironveil_arrive",  location="ironveil_town"},
	{id="hv_scholar",title="Seek a master cultivator",        desc="Wisdom before power. Find someone who walked this road before you.",                         karma=3,  nextStep="outskirts_wander", location="mortal_world"},
	{id="hv_heal",   title="Offer healing to the sick",       desc="A village has no physician. The elder you heal turns out to be a retired sect master.",      karma=8,  nextStep="sage_encounter",   location="mortal_world"},
	{id="hv_court",  title="Petition the local magistrate",   desc="Order and law govern the mortal world. Work within the system before transcending it.",     karma=3,  nextStep="ironveil_arrive",  location="ironveil_town"},
}
VARIANTS.demon = {
	{id="dv_dominate",title="Seize control of the ravine",   desc="Power is taken. The shadow entity in the gorge will yield or be destroyed.",                 karma=-20,nextStep="ravine_arrive",    location="dark_ravine", major=true},
	{id="dv_consume", title="Absorb a weakened cultivator",  desc="You sense a wounded cultivator nearby. Their Qi would accelerate your growth.",              karma=-20,nextStep="outskirts_hunt",   location="outskirts",   major=true},
	{id="dv_pact",    title="Strike a pact with a dark sect",desc="Those who worship power will find you worthy. The pact is permanent.",                        karma=-15,nextStep="ravine_arrive",    location="dark_ravine", consequence="sect_pact"},
	{id="dv_suffer",  title="Enter a cursed ruins",          desc="Pain sharpens the will. The ruins hold immense forbidden knowledge — and a body reforging.",  karma=-8, nextStep="body_reforge",     location="dark_ravine"},
	{id="dv_alone",   title="Hunt alone in the blood fields",desc="No alliances. Pure predation. The demon path is walked alone or not at all.",                 karma=-5, nextStep="outskirts_hunt",   location="outskirts"},
}
VARIANTS.hybrid = {
	{id="hyv_balance",title="Walk the line between two worlds",desc="You carry both paths. Find your own truth in the space between.",                           karma=2,  nextStep="outskirts_wander", location="mortal_world"},
	{id="hyv_war",    title="Let your paths war within you",   desc="Do not resolve the conflict. Use the tension itself as fuel.",                               karma=-2, nextStep="outskirts_wander", location="mortal_world"},
	{id="hyv_synth",  title="Synthesise both into something new",desc="What emerges from the forge of both paths is unprecedented.",                             karma=3,  nextStep="outskirts_wander", location="mortal_world"},
	{id="hyv_hide",   title="Conceal your hybrid nature",     desc="Move in secret until you are too strong to stop.",                                            karma=-2, nextStep="outskirts_wander", location="mortal_world"},
	{id="hyv_reveal", title="Announce yourself openly",       desc="You are something new. Let the world know. Some will follow. Most will oppose.",              karma=5,  nextStep="outskirts_wander", location="mortal_world"},
}
-- File-scope refs for story tab UI (assigned inside do -- STORY TAB)
local _instCol, _loopCol, _choiceCol, _sbLbl
local function clearCol(col)
	for _, c in ipairs(col:GetChildren()) do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
	end
end
local function updateBadge()
	if not _sbLbl then return end
	local path=G.path or "none"; local hybrid=G.hybridPath; local reinc=G.reincarnations or 0; local nirv=G.nirvanas or 0
	local pathName=hybrid and ("Hybrid: "..tostring(hybrid)) or (path~="none" and (path:sub(1,1):upper()..path:sub(2)) or "Neutral")
	local suffix=reinc>0 and ("  [Reinc "..reinc.."]") or nirv>0 and ("  [Nirvana "..nirv.."]") or ""
	local IA=_storyIA
	_sbLbl.Text="ACTIVE STORYLINE:  "..pathName..suffix.."  -  "..(G.flags and G.flags.storyStep and G.flags.storyStep:gsub("_"," "):upper() or "The Mortal Beginning")
end
local function getXianRevealText()
	local path=G.path or "none"; local reinc=G.reincarnations or 0; local nirv=G.nirvanas or 0
	local hybrid=G.hybridPath; local karma=G.karma or 0; local prevPath=G._prevPath or "none"
	local karmaDesc=karma>30 and "radiantly virtuous" or karma>10 and "tending toward the light"
		or karma<-30 and "darkened by ambition" or karma<-10 and "edging toward shadow" or "balanced at the centre"
	if reinc>0 or nirv>0 then
		local L={}
		L[#L+1]="Xian regards you with something that might be recognition."; L[#L+1]=""
		if nirv>0 then L[#L+1]="'You have undergone Nirvana "..nirv.." time"..(nirv>1 and "s" or "")..",' Xian says. 'The fire that burns away everything. You chose dissolution over stagnation. That is not nothing.'" end
		if reinc>0 then L[#L+1]="'You have reincarnated "..reinc.." time"..(reinc>1 and "s" or "")..".' A pause. 'Each life leaves a mark the next carries, whether it knows it or not.'" end
		L[#L+1]=""
		if hybrid then
			L[#L+1]="'You have walked the "..prevPath.." path. Then the "..path.." path. Something new formed from both — the "..tostring(hybrid).." path. It has never existed before you.'"
			L[#L+1]=""; L[#L+1]="'So. You carry "..prevPath.." in your bones and "..path.." in your Qi. You are "..karmaDesc.." in karma. How will your story go now?'"
		else
			L[#L+1]="'You still walk the "..path.." path. Your karma is "..karmaDesc..". The choices ahead are not the same ones you faced before.'"
			L[#L+1]=""; L[#L+1]="'What do you choose this time?'"
		end
		return table.concat(L, NL2)
	else
		if path=="none" then
			return "Xian looks at you for a long moment."..NL2..NL2.."'You have not yet chosen a path. That is not a flaw.'"..NL2..NL2.."'Your karma is "..math.floor(karma).."  —  "..karmaDesc..". The choices ahead are yours.'"
		elseif path=="beast" then
			return "Xian tilts its head."..NL2..NL2.."'The beast path. Instinct and hunger, rawness and power.'"..NL2..NL2.."'Your karma stands at "..math.floor(karma).." — "..karmaDesc..". The beasts will recognise something in you.'"
		elseif path=="human" then
			return "Xian seems almost warmer."..NL2..NL2.."'The human path. Structure, virtue, discipline.'"..NL2..NL2.."'Your karma is "..math.floor(karma).." — "..karmaDesc..". This path rewards patience.'"
		elseif path=="demon" then
			return "Xian does not flinch."..NL2..NL2.."'The demon path. Ambition without ceiling. Power at any cost.'"..NL2..NL2.."'Your karma is "..math.floor(karma).." — "..karmaDesc..". Every action echoes.'"
		else
			return "Xian sees your path — "..path.." — and nods once."..NL2..NL2.."'Your karma is "..math.floor(karma).." — "..karmaDesc.."."..NL2..NL2.."'Every choice here is real.'"
		end
	end
end
-- Load XianStory steps async
task.spawn(function()
	local xs = game.ReplicatedStorage:WaitForChild("XianStory", 30)
	if not xs then warn("XianGame: XianStory not found after 30s"); return end
	task.wait()
	local XianStory = require(xs)
	if type(XianStory) ~= "table" then warn("XianGame: XianStory not a table"); return end
	local stepsTable = XianStory.STEPS
	if type(stepsTable) ~= "table" then
		warn("XianGame: STEPS not a table, got "..type(stepsTable).." | module keys: "..table.concat((function() local k={} for key in pairs(XianStory) do table.insert(k,tostring(key)) end return k end)(), ","))
		return
	end
	local count, skip = 0, 0
	for id, s in pairs(stepsTable) do
		if type(s) == "table" then
			STEPS[id] = s; count = count + 1
		else skip = skip + 1 end
	end
	print("XianGame: XianStory loaded — "..count.." steps merged, "..skip.." skipped")
	-- Also load every additional story module (XianStory2, XianStory3, ... — Acts 9+ and expansions)
	-- Auto-discovered by name so new content modules merge automatically.
	for _, m in ipairs(game.ReplicatedStorage:GetChildren()) do
		if m:IsA("ModuleScript") and m.Name:match("^XianStory%d+$") then
			task.wait()
			local ok2, mod2 = pcall(require, m)
			if ok2 and type(mod2)=="table" and type(mod2.STEPS)=="table" then
				local count2 = 0
				for id, s in pairs(mod2.STEPS) do
					if type(s)=="table" then STEPS[id]=s; count2=count2+1 end
				end
				print("XianGame: "..m.Name.." loaded — "..count2.." steps merged")
			else
				warn("XianGame: "..m.Name.." skipped — "..tostring(mod2))
			end
		end
	end
	-- ── Bridges: make new/auxiliary arcs reachable from existing hubs ──────────────
	local function addBridge(hostId, target, choice)
		local host = STEPS[hostId]; if not host then return end
		host.choices = host.choices or {}
		for _,c in ipairs(host.choices) do if c.leadsTo==target then return end end
		table.insert(host.choices, choice)
	end
	if STEPS.a16_entry then
		local ab = {title="Set out for the Archives Beyond", desc="A harmonic in the new weave leans south. Follow it past the mortal kingdoms toward the Second Archive.", leadsTo="a16_entry", flag="began_archives_beyond", karma=0, major=true, recap="You tell everybody that you're only going down to Lanqiao, about some pears. The Warden has packed you a bag for a year."}
		addBridge("ongoing_cultivation","a16_entry",ab); addBridge("second_archive_begins","a16_entry",ab); addBridge("the_world_rebuilt","a16_entry",ab)
	end
	if STEPS.road_day1 then
		local rd = {title="Take the long road to the Throne with your companions", desc="Travel overland through Stonegate and the river-villages rather than pressing straight on.", leadsTo="road_day1", flag="took_companion_road", karma=2, major=true, recap="You chose the long companion road to the Throne, through Stonegate and the river-villages."}
		addBridge("throne_road_decision","road_day1",rd); addBridge("crossroads_meeting","road_day1",rd)
	end
	-- Defer render until story tab UI columns are ready
	task.spawn(function()
		local waited = 0
		while not _instCol and waited < 10 do task.wait(0.1); waited=waited+0.1 end
		if render and _instCol then pcall(render) end
	end)
end)
local function render()
	local instCol,loopCol,choiceCol = _instCol,_loopCol,_choiceCol
	local IA,LA,CA = _storyIA,_storyLA,_storyCA
	local XW = Color3.fromRGB(240,240,255)
	local GD = Color3.fromRGB(255,220,130)
	local NL = NL2
	if not (instCol and loopCol and choiceCol) then return end
	if not G.flags then G.flags = {} end
	clearCol(instCol); clearCol(loopCol); clearCol(choiceCol)
	local stepId = G.flags.storyStep or "pregame"
	local step = STEPS[stepId]
	if not step then step = STEPS.pregame end
	-- Final fallback if STEPS is completely empty (XianStory failed to load)
	if not step then
		step = {id="loading",title="Loading Story...",desc="The story engine is initialising. Please wait a moment.",logTitle="",logText="",nextStep=nil,location="void",loops={},choices={}}
	end
	-- Karma variant routing: if a _good / _evil / _neutral variant exists for this step, use it
	local karma = G.karma or 0
	if karma >= 30 and STEPS[stepId.."_good"] then step = STEPS[stepId.."_good"]
	elseif karma <= -30 and STEPS[stepId.."_evil"] then step = STEPS[stepId.."_evil"]
	end
	-- Realm/stat gate: if step requires higher realm/atk/hp, show locked message
	local realmOk = not step.realmReq or (G.majorRealm or 0) >= step.realmReq
	local atkOk   = not step.atkReq   or (G.atk or 0)       >= step.atkReq
	local hpOk    = not step.hpReq    or (G.hpMax or 50)    >= step.hpReq
	local flagOk  = not step.flagReq  or (G.flags and G.flags[step.flagReq])
	local bl = G.bloodline and G.bloodline.name or ""
	local blOk = not step.bloodline or bl:lower():find(step.bloodline:lower())
	local clanTier = G.clan and G.clan.tier or 0
	local clanOk = not step.clanTier or clanTier >= step.clanTier
	if not (realmOk and atkOk and hpOk and flagOk and blOk and clanOk) then
		local mr = MAJOR_REALMS[step.realmReq] or {name="higher realm"}
		mkInfo(instCol, step.title, "This story path requires "..mr.name.." or above.", IA)
		mkLocked(instCol, IA, "Continue cultivating to unlock this step.")
		updateBadge(); return
	end
	updateBadge()
	-- ── Branch banner: the NAME + DESCRIPTION of the story part the player reached ──
	do
		local bName = step.branchName or step.title or "Your Story Continues"
		local bDesc = step.branchDesc or step.desc or ""
		local bf=Instance.new("Frame"); bf.Size=UDim2.new(1,0,0,0); bf.AutomaticSize=Enum.AutomaticSize.Y
		bf.BackgroundColor3=IA:Lerp(Color3.new(0,0,0),0.72); bf.BorderSizePixel=0; corner(bf,8); stroke(bf,C.gold,1.8); bf.Parent=instCol
		local bp=Instance.new("UIPadding"); bp.PaddingTop=UDim.new(0,12); bp.PaddingBottom=UDim.new(0,12); bp.PaddingLeft=UDim.new(0,12); bp.PaddingRight=UDim.new(0,12); bp.Parent=bf
		local bll=Instance.new("UIListLayout"); bll.Padding=UDim.new(0,5); bll.Parent=bf
		local tag=Instance.new("TextLabel"); tag.BackgroundTransparency=1; tag.TextSize=11; tag.Font=Enum.Font.GothamBold; tag.TextColor3=C.gold; tag.TextXAlignment=Enum.TextXAlignment.Left; tag.Size=UDim2.new(1,0,0,14); tag.Text="★ STORY BRANCH REACHED"; tag.Parent=bf
		local nm=Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.TextSize=19; nm.Font=Enum.Font.GothamBold; nm.TextColor3=Color3.fromRGB(255,236,180); nm.TextXAlignment=Enum.TextXAlignment.Left; nm.TextWrapped=true; nm.Size=UDim2.new(1,0,0,0); nm.AutomaticSize=Enum.AutomaticSize.Y; nm.Text=bName; nm.Parent=bf
		if bDesc~="" then
			local ds=Instance.new("TextLabel"); ds.BackgroundTransparency=1; ds.TextSize=13; ds.Font=Enum.Font.Gotham; ds.TextColor3=Color3.fromRGB(222,212,192); ds.TextXAlignment=Enum.TextXAlignment.Left; ds.TextWrapped=true; ds.Size=UDim2.new(1,0,0,0); ds.AutomaticSize=Enum.AutomaticSize.Y; ds.Text=bDesc; ds.Parent=bf
		end
		if step.isHub then
			local hb=Instance.new("TextLabel"); hb.BackgroundTransparency=1; hb.TextSize=12; hb.Font=Enum.Font.GothamBold; hb.TextColor3=Color3.fromRGB(120,230,160); hb.TextXAlignment=Enum.TextXAlignment.Left; hb.TextWrapped=true; hb.Size=UDim2.new(1,0,0,0); hb.AutomaticSize=Enum.AutomaticSize.Y; hb.Text="↻ You can return to this place — explore freely until you choose to move on."; hb.Parent=bf
		end
	end
	-- Show the full narrative logText as the main story body
	if step.logTitle and step.logTitle ~= "" then
		local lt=Instance.new("TextLabel"); lt.BackgroundTransparency=1; lt.Size=UDim2.new(1,0,0,0)
		lt.AutomaticSize=Enum.AutomaticSize.Y; lt.Font=Enum.Font.GothamBold; lt.TextSize=14
		lt.TextColor3=Color3.fromRGB(255,220,130); lt.TextXAlignment=Enum.TextXAlignment.Left
		lt.TextWrapped=true; lt.Text=step.logTitle; lt.Parent=instCol
	end
	if step.logText and step.logText ~= "" then
		local lg=Instance.new("TextLabel"); lg.BackgroundTransparency=1; lg.Size=UDim2.new(1,0,0,0)
		lg.AutomaticSize=Enum.AutomaticSize.Y; lg.Font=Enum.Font.Gotham; lg.TextSize=12
		lg.TextColor3=Color3.fromRGB(210,200,230); lg.TextXAlignment=Enum.TextXAlignment.Left
		lg.TextWrapped=true; lg.Text=step.logText; lg.Parent=instCol
	end
	-- Location label
	if step.location and step.location ~= "" and step.location ~= "void" then
		local locLbl=Instance.new("TextLabel"); locLbl.BackgroundTransparency=1; locLbl.Size=UDim2.new(1,0,0,14)
		locLbl.Font=Enum.Font.Gotham; locLbl.TextSize=10; locLbl.TextColor3=Color3.fromRGB(130,110,160)
		locLbl.TextXAlignment=Enum.TextXAlignment.Left
		locLbl.Text="Location: "..step.location:gsub("_"," "):upper(); locLbl.Parent=instCol
	end
	if step.isVariantNode then
		local varList = (G.hybridPath and VARIANTS.hybrid) or VARIANTS[G.path or "none"] or VARIANTS.none
		for _, v in ipairs(varList) do
			local vc = v
			mkAction(instCol, vc.title, vc.desc, IA, function()
				G.flags.storyStep=vc.nextStep; G.flags.storyLocation=vc.location; G.flags.storyVariant=vc.id
				if (vc.karma or 0)~=0 then G.karma=math.clamp((G.karma or 0)+vc.karma,-250,250) end
				addLog("Story: "..step.id.." -> "..vc.id)
				if STEPS[vc.nextStep] then addLogEntry(STEPS[vc.nextStep].logTitle or vc.title, STEPS[vc.nextStep].logText or vc.desc) end
				if vc.consequence=="sect_pact" then
					local XD=require(game.ReplicatedStorage.XianData); local pool={}
					for _,s in ipairs(XD.SECTS) do if s.path=="demon" then table.insert(pool,s) end end
					if #pool>0 then
						local picked=pool[math.random(1,#pool)]
						G.sect.id=picked.id; G.sect.name=picked.name; G.sect.rank=1; G.sect.xp=0
						G.sect.locked=true; G.sect.pactBonusActive=true; G.sect.pactQiBonus=0.3
						addLog("PACT SEALED — "..picked.name.." has claimed you.")
						addLogEntry("Dark Sect Pact","You entered a blood pact with the "..picked.name.."."..NL.."Qi buffs enhanced. Cannot leave until you betray them or are reborn.")
						recalcMult()
					end
				end
				pcall(saveG); render()
			end)
		end
	else
		if step.id=="xian_path_reveal" or step.id2=="PATH_REVEAL" then
			step.logText=getXianRevealText()
			local xc=Instance.new("Frame"); xc.Size=UDim2.new(1,0,0,0); xc.AutomaticSize=Enum.AutomaticSize.Y; xc.BackgroundColor3=Color3.fromRGB(18,16,30); xc.BorderSizePixel=0; corner(xc,8); stroke(xc,XW,1.8); xc.Parent=instCol
			local xp=Instance.new("UIPadding"); xp.PaddingTop=UDim.new(0,12); xp.PaddingBottom=UDim.new(0,12); xp.PaddingLeft=UDim.new(0,12); xp.PaddingRight=UDim.new(0,12); xp.Parent=xc
			Instance.new("UIListLayout").Parent=xc
			local xt=Instance.new("TextLabel"); xt.BackgroundTransparency=1; xt.TextSize=15; xt.Font=Enum.Font.GothamBold; xt.TextColor3=XW; xt.TextXAlignment=Enum.TextXAlignment.Center; xt.Size=UDim2.new(1,0,0,22); xt.Text="~ XIAN SPEAKS ~"; xt.Parent=xc
			local xb=Instance.new("TextLabel"); xb.BackgroundTransparency=1; xb.TextSize=13; xb.Font=Enum.Font.Gotham; xb.TextColor3=Color3.fromRGB(220,215,240); xb.TextXAlignment=Enum.TextXAlignment.Left; xb.TextWrapped=true; xb.Size=UDim2.new(1,0,0,0); xb.AutomaticSize=Enum.AutomaticSize.Y; xb.Text=step.logText; xb.Parent=xc
		end
		local nxt=step.nextStep and STEPS[step.nextStep]
		if nxt then
			mkAction(instCol,nxt.title,nxt.desc,IA,function()
				G.flags.storyStep=nxt.id; G.flags.storyLocation=nxt.location or step.location
				addLog("Story: "..nxt.logTitle); addLogEntry(nxt.logTitle,nxt.logText)
				if nxt.id=="xian_path_reveal" or nxt.id2=="PATH_REVEAL" then
					nxt.logText=getXianRevealText(); addLogEntry("~ Xian speaks ~",nxt.logText,XW)
				end
				pcall(saveG); render()
			end)
		else
			if step.isHub then
				mkLocked(instCol,IA,"This is a place you can linger. Choose an action on the right — you remain here until you decide to leave.")
			elseif step.choices and #step.choices>0 then
				-- choices drive progression here; no linear next step needed
			else
				mkLocked(instCol,IA,"More story coming in a future update...")
			end
		end
	end
	mkLocked(instCol,IA,"Further actions unlock as the story progresses")
	local loops=step.loops or {}
	if #loops==0 then mkLocked(loopCol,LA,"Loops unlock when your journey begins")
	else for _,lv in ipairs(loops) do mkLoop(loopCol,lv.id or lv.title,lv.title,lv.desc,lv.reward,lv.interval,lv.onTick) end end
	mkLocked(loopCol,LA,"More loops unlock as your story progresses")
	local choices=step.choices or {}
	if #choices>0 then
		local hd=Instance.new("TextLabel"); hd.BackgroundTransparency=1; hd.TextSize=14; hd.Font=Enum.Font.GothamBold; hd.TextColor3=GD; hd.TextXAlignment=Enum.TextXAlignment.Center; hd.TextWrapped=true; hd.Size=UDim2.new(1,0,0,0); hd.AutomaticSize=Enum.AutomaticSize.Y; hd.Text="NPC INTERACTION"; hd.Parent=choiceCol
		for _,ch in ipairs(choices) do
			local cv = ch
			local cv = ch  -- alias so closures capture the right value
			-- Gate check: hide choices the player doesn't qualify for yet
			if not cv.gate or cv.gate(G) then
			mkChoice(choiceCol,cv.title,cv.desc,cv.karma or 0,function()
				-- ── Lock-out flag: leave-area / one-way choices set a flag that gates returns ──
				if cv.lockFlag then G.flags[cv.lockFlag]=true end
				-- ── Record this choice as a recap for the Story Flow tab ──────────────────────
				do
					if not G.storyFlow then G.storyFlow={visited={},revealed={},choices={}} end
					G.storyFlow.choices = G.storyFlow.choices or {}
					local lockedOut = {}
					if type(cv.locksOut)=="table" then
						for _,t in ipairs(cv.locksOut) do lockedOut[#lockedOut+1]=t end
					else
						for _,oc in ipairs(choices) do
							if oc~=cv and oc.leadsTo and oc.leadsTo~=cv.leadsTo then lockedOut[#lockedOut+1]=oc.title end
						end
					end
					G.storyFlow.choices[step.id] = {
						title=cv.title, leadsTo=cv.leadsTo, karma=cv.karma or 0,
						npc=step.npc, recap=cv.recap or cv.desc or "",
						branchName=step.branchName or step.title, lockedOut=lockedOut,
					}
					G.storyFlow.revealed = G.storyFlow.revealed or {}
					if cv.leadsTo then G.storyFlow.revealed[cv.leadsTo]=true end
				end
				if cv.flag then
					G.flags[cv.flag]=true
					-- ── Quest notification hook ──────────────────────────────
					pcall(function()
						local XQ = require(game.ReplicatedStorage:WaitForChild("XianQuests",5))
						local triggered = XQ.getStoryQuestForFlag(cv.flag)
						if triggered then
							if not G.quests then G.quests={active={},notifications={},completed={},sectCooldowns={}} end
							local alreadyDone   = G.quests.completed  and G.quests.completed[triggered.id]
							local alreadyActive = G.quests.active     and G.quests.active[triggered.id]
							if not alreadyDone and not alreadyActive then
								G.quests.notifications[triggered.id] = true
								addLog("⚔ New quest available: "..triggered.name.." — check the Quest tab!")
								addLogEntry("⚔ Quest Unlocked", triggered.name..NL..NL..(triggered.storyNotification or triggered.desc), Color3.fromRGB(255,180,60))
							end
						end
					end)
					-- ─────────────────────────────────────────────────────────
					local XD=require(game.ReplicatedStorage.XianData)
					for _,con in ipairs(XD.CONSTITUTIONS or {}) do
						if con.source==cv.flag then
							local already=false
							for _,ex in ipairs(G.constitution or {}) do if ex.id==con.id then already=true; break end end
							if not already then
								G.constitution=G.constitution or {}
								table.insert(G.constitution,{id=con.id,name=con.name,desc=con.desc,qiMult=con.qiMult,atkMult=con.atkMult,hpMult=con.hpMult,rarity=con.rarity,icon=con.icon})
								addLog("CONSTITUTION GAINED: "..con.icon.." "..con.name)
								addLogEntry(con.icon.." "..con.name.." (Constitution)",con.desc..NL..NL.."Qi Mult +"..con.qiMult.."x  ATK x"..string.format("%.2f",con.atkMult).."  HP x"..string.format("%.2f",con.hpMult).." ["..con.rarity.."]",Color3.fromRGB(255,220,80))
								recalcMult(); recalcHp()
							end
						end
					end
				end
				local ks=(cv.karma or 0)>0 and ("+"..cv.karma.." Karma") or (cv.karma or 0)<0 and (cv.karma.." Karma") or "Neutral"
				if (cv.karma or 0)~=0 then
					G.karma=math.clamp((G.karma or 0)+cv.karma,-250,250)
					addLog("Choice: "..cv.title.."  "..ks.."  (now "..math.floor(G.karma)..")")
					addLogEntry("You chose:",cv.title..NL..NL..ks.."  |  Total: "..math.floor(G.karma))
				else
					addLog("Choice: "..cv.title); addLogEntry("You chose:",cv.title)
				end
				if cv.leadsTo and STEPS[cv.leadsTo] then G.flags.storyStep=cv.leadsTo; pcall(saveG); render()
				else
					pcall(saveG); clearCol(choiceCol)
					local dl=Instance.new("TextLabel"); dl.BackgroundTransparency=1; dl.TextSize=14; dl.Font=Enum.Font.GothamBold; dl.TextColor3=Color3.fromRGB(255,205,100); dl.TextXAlignment=Enum.TextXAlignment.Center; dl.TextWrapped=true; dl.Size=UDim2.new(1,0,0,0); dl.AutomaticSize=Enum.AutomaticSize.Y; dl.Text="Choice recorded."..NL.."Further interactions appear as your story develops."; dl.Parent=choiceCol
				end
			end, cv.major)
			end  -- gate check
		end  -- for choices
	else
		local nc=Instance.new("TextLabel"); nc.BackgroundTransparency=1; nc.TextSize=13; nc.Font=Enum.Font.Gotham; nc.TextColor3=C.dim; nc.TextXAlignment=Enum.TextXAlignment.Center; nc.TextWrapped=true; nc.Size=UDim2.new(1,0,0,0); nc.AutomaticSize=Enum.AutomaticSize.Y; nc.Text="No active NPC interactions."..NL.."Choices appear when you encounter story characters."; nc.Parent=choiceCol
	end
	mkLocked(choiceCol,CA,"More choices appear as the story unfolds")
end
-- STORY TAB: wrapped in its own function to avoid outer-function local register overflow
local function buildStoryTab()
	local p = tabPanels.story
	-- colours (local to this function scope only)
	local IA = _storyIA; local LA = _storyLA; local CA = _storyCA
	local XW = Color3.fromRGB(240,240,255)
	-- header
	lbl(p,"STORY",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Your choices define your path. Your karma shapes your fate.",15,C.dim,Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(p)
	-- Active storyline badge
	local sbF=Instance.new("Frame"); sbF.Size=UDim2.new(1,0,0,40); sbF.BackgroundColor3=Color3.fromRGB(10,8,22)
	corner(sbF,8); stroke(sbF,Color3.fromRGB(100,160,220),1.5); sbF.Parent=p
	Instance.new("Frame",sbF).Size=UDim2.new(0,4,1,0)  -- left bar
	local sbLbl=lbl(sbF,"ACTIVE STORYLINE:  Neutral  -  The Mortal Beginning",16,Color3.fromRGB(160,210,255),Enum.Font.GothamBold)
	sbLbl.Position=UDim2.new(0,14,0,0); sbLbl.Size=UDim2.new(1,-18,1,0)
	_sbLbl = sbLbl  -- assign to file-scope var
	hline(p)
	-- Karma alignment bar
	local kbF=Instance.new("Frame"); kbF.Size=UDim2.new(1,0,0,54); kbF.BackgroundColor3=Color3.fromRGB(8,6,18); kbF.BorderSizePixel=0; corner(kbF,8); stroke(kbF,Color3.fromRGB(60,50,80),1); kbF.Parent=p
	local kbPad=Instance.new("UIPadding"); kbPad.PaddingLeft=UDim.new(0,10); kbPad.PaddingRight=UDim.new(0,10); kbPad.PaddingTop=UDim.new(0,6); kbPad.PaddingBottom=UDim.new(0,6); kbPad.Parent=kbF
	Instance.new("UIListLayout").Parent=kbF
	local kbRow=Instance.new("Frame"); kbRow.Size=UDim2.new(1,0,0,16); kbRow.BackgroundTransparency=1; kbRow.Parent=kbF
	local kbTypeLbl=Instance.new("TextLabel"); kbTypeLbl.BackgroundTransparency=1; kbTypeLbl.Size=UDim2.new(0.5,0,1,0); kbTypeLbl.TextSize=13; kbTypeLbl.Font=Enum.Font.GothamBold; kbTypeLbl.TextColor3=Color3.fromRGB(160,160,160); kbTypeLbl.TextXAlignment=Enum.TextXAlignment.Left; kbTypeLbl.Text="Karma Alignment: Neutral"; kbTypeLbl.Parent=kbRow
	local kbValLbl=Instance.new("TextLabel"); kbValLbl.BackgroundTransparency=1; kbValLbl.Size=UDim2.new(0.5,0,1,0); kbValLbl.Position=UDim2.new(0.5,0,0,0); kbValLbl.TextSize=11; kbValLbl.Font=Enum.Font.Gotham; kbValLbl.TextColor3=C.dim; kbValLbl.TextXAlignment=Enum.TextXAlignment.Right; kbValLbl.Text="0 / 250"; kbValLbl.Parent=kbRow
	local kbTrack=Instance.new("Frame"); kbTrack.Size=UDim2.new(1,0,0,10); kbTrack.BackgroundColor3=Color3.fromRGB(20,16,32); kbTrack.BorderSizePixel=0; corner(kbTrack,5); kbTrack.Parent=kbF
	local kbFill=Instance.new("Frame"); kbFill.Size=UDim2.new(0,0,1,0); kbFill.BackgroundColor3=Color3.fromRGB(160,160,160); kbFill.BorderSizePixel=0; corner(kbFill,5); kbFill.Parent=kbTrack
	RunService.Heartbeat:Connect(function()
		local name,col,frac,isGood=getKarmaAlignment(); local k=G.karma or 0
		kbTypeLbl.Text="Karma Alignment: "..name; kbTypeLbl.TextColor3=col
		kbValLbl.Text=(k>=0 and "+" or "")..math.floor(k).." / "..(isGood==true and "250" or isGood==false and "-250" or "250")
		kbFill.BackgroundColor3=col; tw(kbFill,{Size=UDim2.new(math.clamp(frac,0,1),0,1,0)},0.3)
	end)
	hline(p)
	-- Column headers
	local hRow=Instance.new("Frame"); hRow.Size=UDim2.new(1,0,0,28); hRow.BackgroundTransparency=1; hRow.Parent=p
	local function hLbl(t,x,c) local l=lbl(hRow,t,15,c,Enum.Font.GothamBold); l.Position=UDim2.new(x,0,0,0); l.Size=UDim2.new(0.333,0,1,0); l.TextXAlignment=Enum.TextXAlignment.Center end
	hLbl("INSTANT ACTIONS",0,IA); hLbl("LOOP ACTIONS",0.333,LA); hLbl("CHOICES",0.666,CA)
	-- Three columns
	local colCont=Instance.new("Frame"); colCont.Size=UDim2.new(1,0,0,0); colCont.AutomaticSize=Enum.AutomaticSize.Y; colCont.BackgroundTransparency=1; colCont.Parent=p
	local function mkCol(x,ac)
		local col=Instance.new("Frame"); col.Size=UDim2.new(0.328,0,1,0); col.Position=UDim2.new(x+0.003,0,0,0)
		col.AutomaticSize=Enum.AutomaticSize.Y; col.BackgroundColor3=Color3.fromRGB(8,6,18); col.BorderSizePixel=0; corner(col,8)
		stroke(col,ac:Lerp(Color3.new(0,0,0),0.5),1); col.Parent=colCont
		local cp=Instance.new("UIPadding"); cp.PaddingTop=UDim.new(0,8); cp.PaddingBottom=UDim.new(0,8); cp.PaddingLeft=UDim.new(0,7); cp.PaddingRight=UDim.new(0,7); cp.Parent=col
		Instance.new("UIListLayout",col).Padding=UDim.new(0,9)
		return col
	end
	_instCol=mkCol(0,IA); _loopCol=mkCol(0.336,LA); _choiceCol=mkCol(0.672,CA)
	-- Event log
	hline(p); lbl(p,"EVENT LOG  (newest first)",15,C.dim,Enum.Font.GothamBold)
	local lF=Instance.new("Frame"); lF.Size=UDim2.new(1,0,0,0); lF.AutomaticSize=Enum.AutomaticSize.Y
	lF.BackgroundColor3=Color3.fromRGB(6,4,14); lF.BorderSizePixel=0; corner(lF,8); stroke(lF,Color3.fromRGB(60,50,100),1); lF.Visible=false; lF.Parent=p
	local lPad=Instance.new("UIPadding"); lPad.PaddingTop=UDim.new(0,12); lPad.PaddingBottom=UDim.new(0,12); lPad.PaddingLeft=UDim.new(0,12); lPad.PaddingRight=UDim.new(0,12); lPad.Parent=lF
	local lList=Instance.new("UIListLayout"); lList.Padding=UDim.new(0,10); lList.SortOrder=Enum.SortOrder.LayoutOrder; lList.Parent=lF
	logF = lF  -- assign to file-scope var
	-- Restore log from saved step history
	local STEP_ORDER={"pregame","loading_screen","sucked_in","meet_xian","xian_path_reveal","enter_world","crossroads","crossroads_meeting","throne_approach","throne_gate","throne_gate_vision","throne_interior","warden_speaks","throne_choice","throne_ascend","throne_alternative","throne_delegation","throne_retreat","throne_aftermath","evil_formation_crisis","seventh_recruitment","council_formation","abyss_signal","realm_gate_abyss_commune_3","warden_last_secret_3","eighth_search","eighth_found","formation_complete","world_after","epilogue"}
	local curId=G.flags and G.flags.storyStep or "pregame"
	for _,sid in ipairs(STEP_ORDER) do
		local s2=STEPS[sid]
		if s2 then
			local lt=s2.logText
			if sid=="xian_path_reveal" then lt=getXianRevealText() end
			if lt and lt~="" then addLogEntry(s2.logTitle or sid, lt, sid=="meet_xian" and XW or nil) end
		end
		if sid==curId then break end
	end
	render()
end
-- Call buildStoryTab and schedule a safety re-render in case XianStory loads after
buildStoryTab()
-- If XianStory already loaded (fast machine), render again now with full steps
task.delay(0.5, function() if render and _instCol then pcall(render) end end)
do
	local p=tabPanels.upgrades
	local XianData=require(game.ReplicatedStorage.XianData)
	-- Section divider for combined Work + Upgrades tab
	local divider = Instance.new("Frame"); divider.Size=UDim2.new(1,0,0,2); divider.BackgroundColor3=Color3.fromRGB(100,80,200); divider.BorderSizePixel=0; divider.Parent=p
	lbl(p,"QI MULTIPLIER UPGRADES",17,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"One-time Spirit Stone purchases. Each upgrade permanently boosts your Qi multiplier.",13,C.dim)
	hline(p)
	local ssBalLbl=lbl(p,"Spirit Stones: 0",13,Color3.fromRGB(150,220,255),Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	RunService.Heartbeat:Connect(function()
		ssBalLbl.Text="Spirit Stones  "..(G.spiritStones or 0)
	end)
	hline(p)
	local UPGRADE_DEFS = XianData.INCOME_UPGRADES or {}
	local CURR_ICONS_UPG = {spirit_stone="SS", mid_spirit_stone="MSS", high_spirit_stone="HSS", immortal_stone="IS", god_stone="GS", chaos_pebble="CP"}
	local function getStoneBalance() return G.spiritStones or 0 end
	local function deductUpgStones(cost) G.spiritStones = math.max(0, (G.spiritStones or 0) - cost); pcall(saveG) end
	local upgradeBuyBtns = {}
	local function refreshUpgradeUI()
		if not G.incomeUpgrades then G.incomeUpgrades = {} end
		for id, bb in pairs(upgradeBuyBtns) do
			if G.incomeUpgrades[id] then
				bb.Text = "Purchased"; bb.TextColor3 = C.green; bb.BackgroundColor3 = Color3.fromRGB(8,22,8)
			else
				bb.BackgroundColor3 = Color3.fromRGB(14,22,36); bb.TextColor3 = Color3.fromRGB(150,220,255)
			end
		end
	end
	-- Wrapped in its own function to avoid outer-scope local register overflow
	local function buildUpgradeCards()
		local tierIcons = {[1]="I",[2]="II",[3]="III",[4]="IV",[5]="V",[6]="VI"}
		for _, ud in ipairs(UPGRADE_DEFS) do
			local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,64); card.BackgroundColor3=C.panel; corner(card,8); stroke(card); card.Parent=p
			local ic=Instance.new("TextLabel"); ic.BackgroundTransparency=1; ic.TextSize=20; ic.Font=Enum.Font.GothamBold; ic.TextColor3=C.accent; ic.TextXAlignment=Enum.TextXAlignment.Center; ic.Position=UDim2.new(0,4,0,4); ic.Size=UDim2.new(0,36,0,32); ic.Text="T"..(tierIcons[ud.tier] or tostring(ud.tier or 1)); ic.Parent=card
			local nm=Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.TextSize=14; nm.Font=Enum.Font.GothamBold; nm.TextColor3=C.text; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Position=UDim2.new(0,44,0,5); nm.Size=UDim2.new(0.50,0,0,18); nm.Text=ud.name or ""; nm.Parent=card
			local ds=Instance.new("TextLabel"); ds.BackgroundTransparency=1; ds.TextSize=12; ds.Font=Enum.Font.Gotham; ds.TextColor3=C.dim; ds.TextXAlignment=Enum.TextXAlignment.Left; ds.Position=UDim2.new(0,44,0,26); ds.Size=UDim2.new(0.50,0,0,14); ds.Text=(ud.desc or "").."  (Req Realm "..(ud.minMaj or 0)..")"; ds.Parent=card
			local ic0 = CURR_ICONS_UPG[ud.currency] or "SS"
			local bb=Instance.new("TextButton"); bb.Size=UDim2.new(0.42,0,0,36); bb.AnchorPoint=Vector2.new(1,0.5); bb.Position=UDim2.new(1,-8,0.5,0); bb.BackgroundColor3=Color3.fromRGB(14,22,36); bb.TextColor3=Color3.fromRGB(150,220,255); bb.Text=ic0.." "..tostring(ud.stoneCost or 0)..string.char(10).."+"..tostring(ud.value or 0); bb.TextSize=12; bb.Font=Enum.Font.GothamBold; bb.AutoButtonColor=false; bb.TextWrapped=true; corner(bb,7); bb.Parent=card
			upgradeBuyBtns[ud.id] = bb
			bb.MouseButton1Click:Connect(function()
				if G.incomeUpgrades and G.incomeUpgrades[ud.id] then addLog(ud.name..": already purchased!"); return end
				if G.majorRealm<(ud.minMaj or 0) or (G.majorRealm==(ud.minMaj or 0) and G.minorRealm<(ud.minMin or 0)) then
					local RNAMES = {"Mortal Shell","Awakened Body","Qi Condensed","Foundation Forged","Meridian Opened","Qi Sea Formed","Golden Core"}
					local stageNum = (ud.minMin or 0) + 1
					addLog(ud.name..": requires "..(RNAMES[(ud.minMaj or 0)+1] or "Realm "..(ud.minMaj or 0)).." (Stage "..stageNum..")"); return
				end
				local bal = getStoneBalance()
				if bal < (ud.stoneCost or 0) then
					local function fc(n) if n>=1e9 then return string.format("%.1fB",n/1e9) elseif n>=1e6 then return string.format("%.1fM",n/1e6) elseif n>=1e3 then return string.format("%.1fK",n/1e3) else return tostring(math.floor(n)) end end
					addLog(ud.name..": need SS "..fc(ud.stoneCost or 0).." (have "..fc(bal)..")"); return
				end
				deductUpgStones(ud.stoneCost or 0)
				if not G.incomeUpgrades then G.incomeUpgrades={} end
				G.incomeUpgrades[ud.id] = true
				G.qiMultFromIncome = (G.qiMultFromIncome or 0) + (ud.value or 0)
				recalcMult()
				addLog("Purchased: "..ud.name.."  +"..tostring(ud.value or 0).."  (permanent)")
				refreshUpgradeUI()
			end)
		end
	end
	buildUpgradeCards()
end
do
	local p=tabPanels.alchemy
	local NLal=string.char(10)
	lbl(p,"ALCHEMY",20,Color3.fromRGB(255,200,60),Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Craft pills and elixirs to boost cultivation. Ingredients collected from quests and story.",13,C.dim,Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(p)

	-- Current ingredients display
	lbl(p,"INGREDIENTS",13,Color3.fromRGB(200,160,80),Enum.Font.GothamBold)
	local ingFrame=Instance.new("Frame"); ingFrame.Size=UDim2.new(1,0,0,60); ingFrame.BackgroundColor3=Color3.fromRGB(8,6,14); ingFrame.BorderSizePixel=0; corner(ingFrame,8); stroke(ingFrame,Color3.fromRGB(160,120,40),1); ingFrame.Parent=p
	local ingPad=Instance.new("UIPadding"); ingPad.PaddingLeft=UDim.new(0,10); ingPad.PaddingTop=UDim.new(0,8); ingPad.Parent=ingFrame
	local ingList=Instance.new("UIListLayout"); ingList.FillDirection=Enum.FillDirection.Horizontal; ingList.Padding=UDim.new(0,14); ingList.Parent=ingFrame
	local ING_DEFS = {"Spirit Herb","Fire Root","Ice Petal","Void Essence","Dragon Tear"}
	local ingLabels = {}
	for _, ing in ipairs(ING_DEFS) do
		local ingL=Instance.new("TextLabel"); ingL.BackgroundTransparency=1; ingL.TextSize=11; ingL.Font=Enum.Font.Gotham; ingL.TextColor3=C.dim; ingL.Text=ing..": 0"; ingL.Size=UDim2.new(0,88,1,0); ingL.Parent=ingFrame
		ingLabels[ing]=ingL
	end
	RunService.Heartbeat:Connect(function()
		if not tabPanels.alchemy.Visible then return end
		local ings = G.alchemy and G.alchemy.ingredients or {}
		for _, ing in ipairs(ING_DEFS) do
			local n = ings[ing] or 0
			ingLabels[ing].Text=ing..": "..n
			ingLabels[ing].TextColor3=n>0 and Color3.fromRGB(200,180,100) or C.dim
		end
	end)
	hline(p)

	-- Pill crafting recipes
	lbl(p,"RECIPES",13,Color3.fromRGB(200,160,80),Enum.Font.GothamBold)
	local RECIPES = {
		{name="Minor Qi Pill",    desc="Doubles Qi gain for 5 min.",    cost={["Spirit Herb"]=2},               duration=300,  multBonus=1.0, minRealm=0, col=Color3.fromRGB(100,200,120)},
		{name="Fire Elixir",      desc="+20% Qi for 10 min (fire path)",cost={["Fire Root"]=3,["Spirit Herb"]=1}, duration=600, multBonus=0.20,minRealm=1, col=Color3.fromRGB(255,140,60)},
		{name="Frost Condensate", desc="+15% HP + Qi for 8 min.",       cost={["Ice Petal"]=3},                  duration=480, multBonus=0.15,hpBonus=true,minRealm=2,col=Color3.fromRGB(120,200,255)},
		{name="Void Catalyst",    desc="Triples Qi gain for 3 min.",     cost={["Void Essence"]=2},               duration=180, multBonus=2.0, minRealm=5, col=Color3.fromRGB(160,80,255)},
		{name="Supreme Pill",     desc="5x Qi gain for 15 min.",         cost={["Dragon Tear"]=1,["Spirit Herb"]=3,["Fire Root"]=2},duration=900,multBonus=4.0,minRealm=10,col=Color3.fromRGB(255,215,0)},
	}
	local function fmtSS3(n) if n>=1e6 then return string.format("%.1fM",n/1e6) elseif n>=1e3 then return string.format("%.1fK",n/1e3) else return tostring(math.floor(n)) end end
	local function buildAlchemyCards()
	for _, recipe in ipairs(RECIPES) do
		local rc=recipe
		local canAfford = true
		for ing, amt in pairs(rc.cost) do
			if ((G.alchemy and G.alchemy.ingredients and G.alchemy.ingredients[ing]) or 0) < amt then canAfford=false; break end
		end
		local realmOk = (G.majorRealm or 0) >= rc.minRealm
		local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,70); card.BackgroundColor3=Color3.fromRGB(10,8,16); card.BorderSizePixel=0; corner(card,8); stroke(card,rc.col:Lerp(Color3.new(0,0,0),0.5),1); card.Parent=p
		local cBar=Instance.new("Frame"); cBar.Size=UDim2.new(0,3,1,0); cBar.BackgroundColor3=rc.col; cBar.BorderSizePixel=0; cBar.Parent=card
		local nm=Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.Position=UDim2.new(0,10,0,6); nm.Size=UDim2.new(0.6,0,0,18); nm.Font=Enum.Font.GothamBold; nm.TextSize=13; nm.TextColor3=rc.col; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Text=rc.name; nm.Parent=card
		local ds=Instance.new("TextLabel"); ds.BackgroundTransparency=1; ds.Position=UDim2.new(0,10,0,26); ds.Size=UDim2.new(0.65,0,0,14); ds.Font=Enum.Font.Gotham; ds.TextSize=11; ds.TextColor3=C.dim; ds.TextXAlignment=Enum.TextXAlignment.Left; ds.Text=rc.desc.."  (Realm "..rc.minRealm.."+)"; ds.Parent=card
		-- Cost display
		local costParts = {}; for ing, amt in pairs(rc.cost) do table.insert(costParts, amt.."x "..ing) end
		local costLbl=Instance.new("TextLabel"); costLbl.BackgroundTransparency=1; costLbl.Position=UDim2.new(0,10,0,42); costLbl.Size=UDim2.new(0.65,0,0,14); costLbl.Font=Enum.Font.Gotham; costLbl.TextSize=10; costLbl.TextColor3=C.dim; costLbl.TextXAlignment=Enum.TextXAlignment.Left; costLbl.TextWrapped=true; costLbl.Text="Requires: "..table.concat(costParts,", "); costLbl.Parent=card
		-- Craft button
		local craftBtn=btn(card,"CRAFT",canAfford and realmOk and rc.col:Lerp(Color3.new(0,0,0),0.6) or C.border,canAfford and realmOk and rc.col or C.dim,11)
		craftBtn.Size=UDim2.new(0,70,0,28); craftBtn.AnchorPoint=Vector2.new(1,0.5); craftBtn.Position=UDim2.new(1,-8,0.5,0)
		craftBtn.MouseButton1Click:Connect(function()
			if (G.majorRealm or 0) < rc.minRealm then addLog(rc.name..": requires Realm "..rc.minRealm); return end
			local ings2 = G.alchemy and G.alchemy.ingredients or {}
			for ing, amt in pairs(rc.cost) do
				if (ings2[ing] or 0) < amt then addLog(rc.name..": need "..amt.."x "..ing.." (have "..(ings2[ing] or 0)..")"); return end
			end
			-- Deduct ingredients
			if not G.alchemy then G.alchemy={pillsCrafted=0,ingredients={}} end
			for ing, amt in pairs(rc.cost) do G.alchemy.ingredients[ing]=(G.alchemy.ingredients[ing] or 0)-amt end
			G.alchemy.pillsCrafted=(G.alchemy.pillsCrafted or 0)+1
			-- Apply boost
			if not G.activeBoosts then G.activeBoosts={} end
			table.insert(G.activeBoosts,{id=rc.name:lower():gsub(" ","_"),name=rc.name,qiMultBonus=rc.multBonus,endsAt=tick()+rc.duration,desc=rc.desc})
			if rc.hpBonus then G.hp=math.min((G.hp or 50)+math.floor((G.hpMax or 50)*0.20),G.hpMax or 50) end
			addLog("Crafted "..rc.name.." — active for "..math.floor(rc.duration/60).." min!")
			recalcMult(); pcall(saveG)
		end)
	end  -- for recipe
	end  -- buildAlchemyCards
	buildAlchemyCards()

	hline(p)
	lbl(p,"INGREDIENT SOURCES",12,C.dim,Enum.Font.GothamBold)
	lbl(p,"Spirit Herb — common quest reward  |  Fire Root, Ice Petal — rare quest drops  |  Void Essence — story events  |  Dragon Tear — legendary quest drops",11,C.dim).TextWrapped=true
end


do
	local p=tabPanels.abode
	local NLa = string.char(10)
	lbl(p,"ABODE",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Your personal cultivation grounds. Upgrade your chamber to boost Qi gain permanently.",13,C.dim,Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(p)

	-- Current abode status card
	local abodeCard=Instance.new("Frame"); abodeCard.Size=UDim2.new(1,0,0,70); abodeCard.BackgroundColor3=Color3.fromRGB(10,8,18); abodeCard.BorderSizePixel=0; corner(abodeCard,10); stroke(abodeCard,C.gold,1.5); abodeCard.Parent=p
	local aLvlLbl=Instance.new("TextLabel"); aLvlLbl.BackgroundTransparency=1; aLvlLbl.Position=UDim2.new(0,12,0,6); aLvlLbl.Size=UDim2.new(0.5,0,0,20); aLvlLbl.Font=Enum.Font.GothamBold; aLvlLbl.TextSize=16; aLvlLbl.TextColor3=C.gold; aLvlLbl.TextXAlignment=Enum.TextXAlignment.Left; aLvlLbl.Text="Chamber Lv 1"; aLvlLbl.Parent=abodeCard
	local aQiLbl=Instance.new("TextLabel"); aQiLbl.BackgroundTransparency=1; aQiLbl.Position=UDim2.new(0,12,0,28); aQiLbl.Size=UDim2.new(0.7,0,0,14); aQiLbl.Font=Enum.Font.Gotham; aQiLbl.TextSize=12; aQiLbl.TextColor3=Color3.fromRGB(120,200,255); aQiLbl.TextXAlignment=Enum.TextXAlignment.Left; aQiLbl.Text="Qi Bonus: +0%"; aQiLbl.Parent=abodeCard
	local aRoomLbl=Instance.new("TextLabel"); aRoomLbl.BackgroundTransparency=1; aRoomLbl.Position=UDim2.new(0,12,0,44); aRoomLbl.Size=UDim2.new(0.7,0,0,14); aRoomLbl.Font=Enum.Font.Gotham; aRoomLbl.TextSize=11; aRoomLbl.TextColor3=C.dim; aRoomLbl.TextXAlignment=Enum.TextXAlignment.Left; aRoomLbl.Text="Rooms: Main Chamber"; aRoomLbl.Parent=abodeCard

	-- Upgrade definitions: each costs spirit stones and gives Qi bonus
	local ABODE_UPGRADES = {
		{level=1,  name="Qi Gathering Array",    cost=500,   qiBonus=0.05,  desc="A basic formation that concentrates ambient Qi.",            realmReq=0},
		{level=2,  name="Spirit Stone Inlay",    cost=2000,  qiBonus=0.10,  desc="Spirit stones embedded in the walls amplify cultivation.",   realmReq=1},
		{level=3,  name="Meditation Chamber",    cost=8000,  qiBonus=0.18,  desc="A sealed room designed for deep cultivation.",               realmReq=2},
		{level=4,  name="Element Resonance Pool",cost=30000, qiBonus=0.28,  desc="A pool attuned to your element. Major Qi acceleration.",     realmReq=3},
		{level=5,  name="Ancestor Altar",        cost=120000,qiBonus=0.40,  desc="Channel the power of those who came before you.",            realmReq=5},
		{level=6,  name="Heaven-Facing Spire",   cost=500000,qiBonus=0.55,  desc="A tower that reaches toward heaven. Qi flows freely here.",  realmReq=7},
		{level=7,  name="Void Convergence Node", cost=2e6,   qiBonus=0.75,  desc="A point where multiple Qi streams converge.",                realmReq=10},
		{level=8,  name="Sacred Ground Seal",    cost=10e6,  qiBonus=1.00,  desc="The chamber itself becomes a sacred cultivation ground.",    realmReq=14},
		{level=9,  name="Immortal's Retreat",    cost=50e6,  qiBonus=1.50,  desc="A space partially outside the mortal realm.",               realmReq=18},
		{level=10, name="Heavenly Palace",        cost=200e6, qiBonus=2.00,  desc="An abode that rivals the palaces of ancient immortals.",     realmReq=24},
	}
	local ROOM_UNLOCKS = {[3]="Pill Room",[5]="Treasure Vault",[7]="Formation Hall",[10]="Ancestral Library"}

	local function fmtSS2(n) if n>=1e9 then return string.format("%.1fB",n/1e9) elseif n>=1e6 then return string.format("%.1fM",n/1e6) elseif n>=1e3 then return string.format("%.1fK",n/1e3) else return tostring(math.floor(n)) end end
	local function getAbodeLevel() return G.abode and G.abode.level or 1 end
	local function getAbodeQiBonus()
		local lvl = getAbodeLevel()
		local total = 0
		for _, u in ipairs(ABODE_UPGRADES) do if u.level <= lvl then total = u.qiBonus end end
		return total
	end

	local function refreshAbodeCard()
		local lvl = getAbodeLevel()
		aLvlLbl.Text = "Chamber Level "..lvl
		aQiLbl.Text = "Qi Cultivation Bonus: +"..string.format("%.0f", getAbodeQiBonus()*100).."%"
		local rooms = G.abode and G.abode.rooms or {"Main Chamber"}
		aRoomLbl.Text = "Rooms: "..table.concat(rooms, ", ")
		G.abodeQiBonus = getAbodeQiBonus()
		recalcMult()
	end
	refreshAbodeCard()

	hline(p)
	lbl(p,"CHAMBER UPGRADES",13,Color3.fromRGB(200,180,100),Enum.Font.GothamBold)

	local function buildUpgradeCards()
		for _, u in ipairs(ABODE_UPGRADES) do
			local lvl = getAbodeLevel()
			local isOwned = lvl >= u.level
			local isNext = lvl + 1 == u.level
			local canAfford = (G.spiritStones or 0) >= u.cost
			local realmOk = (G.majorRealm or 0) >= u.realmReq
			local borderC = isOwned and C.green or isNext and C.gold or C.border
			local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,72); card.BackgroundColor3=Color3.fromRGB(isOwned and 8 or 6, isOwned and 10 or 5, isOwned and 20 or 12); card.BorderSizePixel=0; corner(card,8); stroke(card,borderC,isNext and 1.8 or 1); card.Parent=p
			local lvlTag=Instance.new("TextLabel"); lvlTag.BackgroundColor3=borderC:Lerp(Color3.new(0,0,0),0.5); lvlTag.BorderSizePixel=0; lvlTag.Size=UDim2.new(0,28,0,28); lvlTag.Position=UDim2.new(0,8,0.5,-14); lvlTag.Font=Enum.Font.GothamBold; lvlTag.TextSize=13; lvlTag.TextColor3=borderC; lvlTag.TextXAlignment=Enum.TextXAlignment.Center; lvlTag.Text="L"..u.level; corner(lvlTag,4); lvlTag.Parent=card
			local nm=Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.Position=UDim2.new(0,44,0,6); nm.Size=UDim2.new(0.6,0,0,18); nm.Font=Enum.Font.GothamBold; nm.TextSize=13; nm.TextColor3=isOwned and C.green or C.text; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Text=(isOwned and "✓  " or "")..u.name; nm.Parent=card
			local ds=Instance.new("TextLabel"); ds.BackgroundTransparency=1; ds.Position=UDim2.new(0,44,0,26); ds.Size=UDim2.new(0.6,0,0,28); ds.Font=Enum.Font.Gotham; ds.TextSize=11; ds.TextColor3=C.dim; ds.TextXAlignment=Enum.TextXAlignment.Left; ds.TextWrapped=true; ds.Text=u.desc.." (Realm "..u.realmReq.."+)"; ds.Parent=card
			local costLbl=Instance.new("TextLabel"); costLbl.BackgroundTransparency=1; costLbl.AnchorPoint=Vector2.new(1,0.5); costLbl.Position=UDim2.new(1,-8,0.5,0); costLbl.Size=UDim2.new(0.28,0,0,44); costLbl.Font=Enum.Font.GothamBold; costLbl.TextSize=11; costLbl.TextXAlignment=Enum.TextXAlignment.Center; costLbl.TextWrapped=true; costLbl.Parent=card
			if isOwned then
				costLbl.Text="OWNED"..NLa.."+"..string.format("%.0f",u.qiBonus*100).."% Qi"; costLbl.TextColor3=C.green
			elseif isNext then
				costLbl.Text=fmtSS2(u.cost).." SS"..NLa.."+"..string.format("%.0f",u.qiBonus*100).."% Qi"; costLbl.TextColor3=canAfford and C.gold or Color3.fromRGB(180,100,60)
				local upBtn=btn(card,"UPGRADE",canAfford and realmOk and C.gold or C.border,canAfford and realmOk and Color3.fromRGB(6,4,14) or C.dim,11)
				upBtn.Size=UDim2.new(0,72,0,24); upBtn.AnchorPoint=Vector2.new(1,1); upBtn.Position=UDim2.new(1,-8,1,-6)
				upBtn.MouseButton1Click:Connect(function()
					if not canAfford then addLog("Need "..fmtSS2(u.cost).." Spirit Stones"); return end
					if not realmOk then addLog("Requires Realm "..u.realmReq); return end
					G.spiritStones=(G.spiritStones or 0)-u.cost
					if not G.abode then G.abode={level=1,rooms={"Main Chamber"}} end
					G.abode.level=u.level
					if ROOM_UNLOCKS[u.level] then
						G.abode.rooms=G.abode.rooms or {"Main Chamber"}
						table.insert(G.abode.rooms,ROOM_UNLOCKS[u.level])
					end
					addLog("Abode upgraded: "..u.name)
					refreshAbodeCard(); pcall(saveG)
				end)
			else
				costLbl.Text=fmtSS2(u.cost).." SS"..NLa.."+"..string.format("%.0f",u.qiBonus*100).."% Qi"; costLbl.TextColor3=C.dim
			end
		end
	end
	buildUpgradeCards()

	hline(p)
	lbl(p,"ABODE ROOMS",13,Color3.fromRGB(160,200,160),Enum.Font.GothamBold)
	lbl(p,"Special rooms unlock at Chamber levels 3, 5, 7, and 10. Each room provides unique cultivation benefits.",12,C.dim).TextWrapped=true
	RunService.Heartbeat:Connect(function()
		if tabPanels.abode and tabPanels.abode.Visible then refreshAbodeCard() end
	end)
end

-- Share context with XianGame2
do
	local RS2 = game:GetService("ReplicatedStorage")
	local XianShared2 = require(RS2:WaitForChild("XianShared", 10))
	if XianShared2 then
		XianShared2.ctx = {
			G=G, C=C, tabPanels=tabPanels,
			XianSystems=XianSystems, XianData=XianData,
			addLog=addLog, recalcMult=recalcMult, recalcHp=recalcHp,
			updateSidebar=updateSidebar, updateArt=updateArt,
			lbl=lbl, btn=btn, hline=hline, corner=corner,
			stroke=stroke, pad=pad, tw=tw,
			fmtSS=fmtSS,
			makeRarityLegend=makeRarityLegend,
			makeRatesDropdown=makeRatesDropdown,
			gui=gui, getTalentName=getTalentName, vlst=vlst, switchTab=switchTab,
			refreshUpgradeUI=refreshUpgradeUI, chapterLabel=chapterLabel, restartBtn=restartBtn,
			BG=BG, logFrame=logFrame,
			MAJOR_REALMS=MAJOR_REALMS, MINOR_STAGES=MINOR_STAGES,
			saveG=saveG,
		}
	end
end
print("Xian v10.0 loaded successfully.")
