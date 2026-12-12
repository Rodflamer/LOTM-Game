-- XianGame2: continuation of XianGame UI building (split to stay under 200K char limit)
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local XianShared = require(RS:WaitForChild("XianShared", 30))
if not XianShared then warn("XianGame2: XianShared not found"); return end

local ctx
for _ = 1, 600 do
	ctx = XianShared.ctx
	if ctx then break end
	RunService.Heartbeat:Wait()
end
if not ctx then warn("XianGame2: context never set by XianGame"); return end

local G             = ctx.G
local C             = ctx.C
local tabPanels     = ctx.tabPanels
local XianSystems   = ctx.XianSystems
local XianData      = ctx.XianData
local addLog        = ctx.addLog
local recalcMult    = ctx.recalcMult
local recalcHp      = ctx.recalcHp or function() end  -- HP recalc, may not exist on old ctx
local saveG         = ctx.saveG    or function() end  -- save, may not exist on old ctx
local updateSidebar = ctx.updateSidebar
local updateArt     = ctx.updateArt
local lbl           = ctx.lbl
local btn           = ctx.btn
local hline         = ctx.hline
local corner        = ctx.corner
local stroke        = ctx.stroke
local pad           = ctx.pad
local tw            = ctx.tw
local fmtSS         = ctx.fmtSS
local makeRarityLegend  = ctx.makeRarityLegend
local makeRatesDropdown = ctx.makeRatesDropdown
local refreshUpgradeUI  = ctx.refreshUpgradeUI
local switchTab         = ctx.switchTab
local getTalentName     = ctx.getTalentName or function(t)
	if t>=9001 then return "Divine Bone"
	elseif t>=8501 then return "Mythic Bone"
	elseif t>=7501 then return "Legendary Bone"
	elseif t>=6501 then return "Celestial Bone"
	elseif t>=4001 then return "Transcendent Bone"
	elseif t>=2501 then return "Epic Bone"
	elseif t>=1001 then return "Rare Bone"
	elseif t>=501  then return "Uncommon Bone"
	else return "Mortal Bone" end
end
local gui = ctx.gui
local chapterLabel      = ctx.chapterLabel
local restartBtn        = ctx.restartBtn
local MAJOR_REALMS      = ctx.MAJOR_REALMS or {}
local MINOR_STAGES      = ctx.MINOR_STAGES or {"Stage I","Stage II","Stage III","Stage IV","Stage V","Stage VI","Stage VII","Stage VIII","Stage IX","Stage X"}
local vlst              = ctx.vlst
local BG                = ctx.BG
local logFrame          = ctx.logFrame
local RNG               = Random.new()
local function fmtNum(n)
	if n>=1e12 then return string.format("%.1fT",n/1e12)
	elseif n>=1e9 then return string.format("%.1fB",n/1e9)
	elseif n>=1e6 then return string.format("%.1fM",n/1e6)
	elseif n>=1e3 then return string.format("%.1fK",n/1e3)
	else return tostring(math.floor(n)) end
end

local function playCutscene(kind, col, cb)
	if cb then task.spawn(cb) end
end

-- Single authoritative rarity color table — all bloodline/clan/element UI uses these
local BL_RARITY_COLORS = {
	Common       = Color3.fromRGB(160,160,160),
	Uncommon     = Color3.fromRGB(80,200,120),
	Rare         = Color3.fromRGB(80,140,255),
	Epic         = Color3.fromRGB(180,80,255),
	Transcendent = Color3.fromRGB(100,240,220),
	Celestial    = Color3.fromRGB(255,215,0),
	Legendary    = Color3.fromRGB(255,180,40),
	Mythic       = Color3.fromRGB(255,60,160),
	Divine       = Color3.fromRGB(255,240,140),
}
local BL_WEIGHTS = {Common=40,Uncommon=28,Rare=18,Epic=8,Transcendent=3,Celestial=1.5,Legendary=0.9,Mythic=0.4,Divine=0.2}

local refreshBloodlineUI
local refreshHybridCard

print("XianGame2: context received, building UI...")

do
do
	local p = tabPanels.artifact
	lbl(p,"ARTIFACTS",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Equip powerful artifacts to boost your cultivation stats permanently.",13,C.dim,Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(p)
	-- Artifact stub banner (full system coming soon)
	local banner=Instance.new("Frame"); banner.Size=UDim2.new(1,0,0,60); banner.BackgroundColor3=Color3.fromRGB(18,12,4); banner.BorderSizePixel=0; corner(banner,10); stroke(banner,Color3.fromRGB(200,140,40),1.5); banner.Parent=p
	local bl=Instance.new("TextLabel"); bl.BackgroundTransparency=1; bl.Size=UDim2.new(1,0,1,0); bl.Font=Enum.Font.GothamBold; bl.TextSize=14; bl.TextColor3=Color3.fromRGB(255,200,60); bl.TextXAlignment=Enum.TextXAlignment.Center; bl.Text="Artifact System — Coming in a future update"; bl.Parent=banner
	lbl(p,"Artifacts will be obtainable from high-difficulty quests and story events. They provide permanent multipliers to Qi, HP, and ATK.",12,C.dim).TextWrapped=true
end

local questDone={}
local questStatusLbls={}
local QUESTS={
	{id="q_first",name="First Breath",      desc="Cultivate for the first time.",    yen=20,   mult=0,   karma=0,  stones=0,  eReroll=0,bReroll=0,cReroll=0, chk=function() return G.qi>0 or G.majorRealm>0 end},
	{id="q_body", name="Body Tempering",    desc="Train any body stat to level 3.",  yen=50,   mult=0,   karma=2,  stones=5,  eReroll=1,bReroll=0,cReroll=0, chk=function() return G.body.strength>=3 or G.body.agility>=3 or G.body.endurance>=3 end},
	{id="q_pills",name="Pill Mastery",      desc="Craft 3 pills.",                   yen=80,   mult=0,   karma=1,  stones=10, eReroll=1,bReroll=0,cReroll=0, chk=function() return G.alchemy and G.alchemy.pillsCrafted>=3 end},
	{id="q_r1",   name="First Breakthrough",desc="Reach Major Realm 1.",             yen=150,  mult=0.1, karma=0,  stones=10, eReroll=1,bReroll=0,cReroll=0, chk=function() return G.majorRealm>=1 end},
	{id="q_sect", name="The Chosen Hall",   desc="Join a sect.",                     yen=100,  mult=0,   karma=3,  stones=5,  eReroll=0,bReroll=0,cReroll=0, chk=function() return G.sect and G.sect.name~="None" end},
	{id="q_path", name="The Chosen Path",   desc="Select your cultivation path.",    yen=30,   mult=0,   karma=0,  stones=5,  eReroll=1,bReroll=0,cReroll=0, chk=function() return G.path~="none" end},
	{id="q_r3",   name="Golden Threshold",  desc="Reach Major Realm 3.",             yen=1000, mult=0.5, karma=5,  stones=25, eReroll=2,bReroll=1,cReroll=0, chk=function() return G.majorRealm>=3 end},
	{id="q_r5",   name="Spirit Touched",    desc="Reach Major Realm 5.",             yen=5000, mult=1.0, karma=10, stones=50, eReroll=2,bReroll=1,cReroll=0, chk=function() return G.majorRealm>=5 end},
	{id="q_r7",   name="Void Walker",       desc="Reach Major Realm 7.",             yen=15000,mult=2.0, karma=15, stones=100,eReroll=3,bReroll=2,cReroll=0, chk=function() return G.majorRealm>=7 end},
	{id="q_r9",   name="Tribulation Passed",desc="Reach Major Realm 9.",             yen=50000,mult=3.0, karma=20, stones=200,eReroll=3,bReroll=2,cReroll=1, chk=function() return G.majorRealm>=9 end},
	{id="q_imm",  name="The Eternal Path",  desc="Reach Immortal Ascension.",        yen=200000,mult=5.0,karma=30, stones=500,eReroll=5,bReroll=3,cReroll=2, chk=function() return G.majorRealm>=10 end},
}
-- ── QUEST TAB — full interactive quest system ─────────────────────────────

-- ── Combat Overlay ────────────────────────────────────────────────────────────
local _combatOverlay = nil
local function openCombat(quest, npcState)
	local XianCombat = require(game.ReplicatedStorage:WaitForChild("XianCombat",10))
	local XianQuests  = require(game.ReplicatedStorage:WaitForChild("XianQuests",10))
	local NL = string.char(10)
	-- Destroy previous overlay
	if _combatOverlay and _combatOverlay.Parent then _combatOverlay:Destroy() end

	-- Full-screen overlay
	local overlay = Instance.new("Frame"); overlay.Size=UDim2.new(1,0,1,0); overlay.Position=UDim2.new(0,0,0,0)
	overlay.BackgroundColor3=Color3.fromRGB(4,3,10); overlay.BackgroundTransparency=0.05; overlay.ZIndex=100; overlay.Parent=gui
	_combatOverlay = overlay
	local oPad=Instance.new("UIPadding"); oPad.PaddingLeft=UDim.new(0,16); oPad.PaddingRight=UDim.new(0,16); oPad.PaddingTop=UDim.new(0,12); oPad.PaddingBottom=UDim.new(0,12); oPad.Parent=overlay
	local oList=Instance.new("UIListLayout"); oList.Padding=UDim.new(0,10); oList.Parent=overlay

	-- Header
	lbl(overlay,"[ COMBAT ]  "..quest.name,18,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(overlay,npcState.name.."  |  Realm "..(npcState.majorRealm+1).."-"..(npcState.minorRealm+1).."  |  "..npcState.bloodline.." Bloodline",13,Color3.fromRGB(200,160,255),Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(overlay)

	-- HP bars row
	local hpRow=Instance.new("Frame"); hpRow.Size=UDim2.new(1,0,0,50); hpRow.BackgroundTransparency=1; hpRow.Parent=overlay
	local hpList=Instance.new("UIListLayout"); hpList.FillDirection=Enum.FillDirection.Horizontal; hpList.Padding=UDim.new(0,10); hpList.Parent=hpRow
	-- Player HP bar
	local function makeHpBar(parent, label, col)
		local f=Instance.new("Frame"); f.Size=UDim2.new(0.5,-5,1,0); f.BackgroundTransparency=1; f.Parent=parent
		local fl=Instance.new("UIListLayout"); fl.Padding=UDim.new(0,4); fl.Parent=f
		local nameLbl=lbl(f,label,12,col,Enum.Font.GothamBold); nameLbl.Size=UDim2.new(1,0,0,14)
		local track=Instance.new("Frame"); track.Size=UDim2.new(1,0,0,10); track.BackgroundColor3=Color3.fromRGB(20,16,32); track.BorderSizePixel=0; corner(track,5); track.Parent=f
		local fill=Instance.new("Frame"); fill.Size=UDim2.new(1,0,1,0); fill.BackgroundColor3=col; fill.BorderSizePixel=0; corner(fill,5); fill.Parent=track
		local hpLbl=lbl(f,"",11,col); hpLbl.Size=UDim2.new(1,0,0,12)
		return fill, hpLbl
	end
	local playerHpFill, playerHpLbl = makeHpBar(hpRow,"YOU",Color3.fromRGB(60,220,120))
	local npcHpFill, npcHpLbl = makeHpBar(hpRow,npcState.name,Color3.fromRGB(220,60,60))

	-- Combat log
	hline(overlay)
	lbl(overlay,"BATTLE LOG",13,C.dim,Enum.Font.GothamBold)
	local logFrame=Instance.new("ScrollingFrame"); logFrame.Size=UDim2.new(1,0,0,120); logFrame.BackgroundColor3=Color3.fromRGB(6,4,14); logFrame.BorderSizePixel=0; corner(logFrame,8); logFrame.ScrollBarThickness=3; logFrame.Parent=overlay
	local logList=Instance.new("UIListLayout"); logList.SortOrder=Enum.SortOrder.LayoutOrder; logList.Parent=logFrame
	local logEntry = 0
	local function combatLog(msg, col)
		logEntry = logEntry + 1
		local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.TextSize=12; l.Font=Enum.Font.Gotham; l.TextColor3=col or C.text; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextWrapped=true; l.Size=UDim2.new(1,0,0,0); l.AutomaticSize=Enum.AutomaticSize.Y; l.Text=msg; l.LayoutOrder=logEntry; l.Parent=logFrame
		logFrame.CanvasSize=UDim2.new(0,0,0,logList.AbsoluteContentSize.Y+10)
		logFrame.CanvasPosition=Vector2.new(0,logFrame.CanvasSize.Y.Offset)
	end

	-- Skill buttons
	hline(overlay)
	lbl(overlay,"YOUR ACTIONS",13,C.dim,Enum.Font.GothamBold)
	local skillRow=Instance.new("Frame"); skillRow.Size=UDim2.new(1,0,0,36); skillRow.BackgroundTransparency=1; skillRow.Parent=overlay
	local skillList=Instance.new("UIListLayout"); skillList.FillDirection=Enum.FillDirection.Horizontal; skillList.Padding=UDim.new(0,6); skillList.Parent=skillRow

	-- Combat state
	local playerHp = G.hpMax or 50
	local playerMaxHp = G.hpMax or 50
	local playerAtkVal = XianCombat.getPlayerAtk(G)
	local npc = npcState
	local roundNum = 0
	local combatOver = false
	local surviveRounds = quest.surviveRounds  -- special quest type
	local roundsSurvived = 0

	local function updateHpBars()
		local pFrac = math.clamp(playerHp/playerMaxHp,0,1)
		local nFrac = math.clamp(npc.currentHp/npc.maxHp,0,1)
		tw(playerHpFill,{Size=UDim2.new(pFrac,0,1,0)},0.3)
		tw(npcHpFill,{Size=UDim2.new(nFrac,0,1,0)},0.3)
		playerHpLbl.Text = math.floor(playerHp).." / "..playerMaxHp
		npcHpLbl.Text    = math.floor(npc.currentHp).." / "..npc.maxHp
	end

	local function endCombat(won)
		combatOver = true
		if won then
			combatLog("VICTORY! You defeated "..npc.name.."!", C.green)
			-- Grant rewards
			if not G.inventory then G.inventory={} end
			local loot = XianQuests.rollLoot(quest.npcTemplate.difficulty or 1, 2)
			for _, item in ipairs(loot) do
				table.insert(G.inventory, item)
				combatLog("  + "..item.rarity.." "..item.name, Color3.fromRGB(255,200,80))
			end
			G.spiritStones = (G.spiritStones or 0) + (quest.rewardSS or 0)
			combatLog("  + "..tostring(quest.rewardSS or 0).." Spirit Stones", Color3.fromRGB(120,230,140))
			if not G.quests.completed then G.quests.completed={} end
			G.quests.completed[quest.id] = {completedAt=tick()}
			G.quests.active[quest.id] = nil
			pcall(addLog,"Quest complete: "..quest.name)
		else
			combatLog("✗ DEFEATED. You can try again after resting.", Color3.fromRGB(220,80,60))
			G.hp = math.max(1, math.floor(playerMaxHp * 0.1))  -- survive at 10% HP
		end
		pcall(saveG)
		task.wait(1)
		-- Show close button
		local closeBtn=btn(overlay,"CLOSE",C.panel,C.text,14); closeBtn.Size=UDim2.new(1,0,0,36)
		closeBtn.MouseButton1Click:Connect(function() overlay:Destroy() end)
	end

	local function doRound(skillId)
		if combatOver then return end
		roundNum = roundNum + 1
		roundsSurvived = roundsSurvived + 1
		combatLog("── Round "..roundNum.." ──", C.dim)
		local skill = nil
		for _, s in ipairs(XianCombat.SKILLS) do if s.id==skillId then skill=s; break end end
		local skillMult = skill and skill.dmgMult or 1.0
		local isDefend = skillId == "defend"
		local defenseBonus = isDefend and 0.5 or 1.0

		local newPlayerHp, newNpcHp, log = XianCombat.doRound(playerHp, playerAtkVal, npc, skillMult)
		-- Apply defense reduction if defending
		if isDefend then
			local dmgTaken = playerHp - newPlayerHp
			newPlayerHp = playerHp - math.floor(dmgTaken * 0.5)
			combatLog("Defensive stance — incoming damage halved!", C.blue)
		end
		playerHp = math.max(0, newPlayerHp)
		for _, l in ipairs(log) do combatLog(l) end
		updateHpBars()

		-- Check win/lose
		if surviveRounds and roundsSurvived >= surviveRounds then
			combatLog("You survived "..surviveRounds.." rounds! Trial complete.", C.gold)
			endCombat(true); return
		end
		if npc.currentHp <= 0 then endCombat(true); return end
		if playerHp <= 0 then endCombat(false); return end
	end

	-- Build skill buttons
	updateHpBars()
	combatLog("Battle begins! "..npc.name.." readies itself.", C.gold)
	if npc.description and npc.description~="" then combatLog(npc.description, C.dim) end
	if surviveRounds then combatLog("Objective: Survive "..surviveRounds.." rounds.", Color3.fromRGB(255,200,80)) end

	for _, skill in ipairs(XianCombat.SKILLS) do
		local sc = skill.qiCost==0 and Color3.fromRGB(60,60,80) or Color3.fromRGB(40,40,70)
		local sb=btn(skillRow,skill.name,sc,C.text,10); sb.Size=UDim2.new(0,90,1,0); sb.TextWrapped=true
		local sk = skill
		sb.MouseButton1Click:Connect(function()
			if combatOver then return end
			-- Check qi cost
			if sk.qiCost>0 and (G.qi or 0)<sk.qiCost then combatLog("Not enough Qi for "..sk.name.."!",Color3.fromRGB(220,80,60)); return end
			if sk.qiCost>0 then G.qi=math.max(0,(G.qi or 0)-sk.qiCost) end
			doRound(sk.id)
		end)
	end

	-- Flee button
	hline(overlay)
	local fleeBtn=btn(overlay,"FLEE COMBAT",Color3.fromRGB(60,20,20),Color3.fromRGB(220,100,100),13)
	fleeBtn.Size=UDim2.new(1,0,0,30)
	fleeBtn.MouseButton1Click:Connect(function()
		G.karma = math.clamp((G.karma or 0)-3,-250,250)
		combatLog("You fled! -3 Karma.", Color3.fromRGB(220,80,60))
		pcall(addLog,"Fled from: "..quest.name)
		task.wait(0.8); overlay:Destroy()
	end)
end

local function buildQuestTab()
	local p = tabPanels.quest
	local XianQuests = require(game.ReplicatedStorage:WaitForChild("XianQuests",10))
	local XianCombat = require(game.ReplicatedStorage:WaitForChild("XianCombat",10))
	local NL = string.char(10)

	lbl(p,"QUESTS",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Accept quests from story events or your sect. Complete them in turn-based combat.",13,C.dim)
	hline(p)

	-- Notification badge (set via G.quests.notifications)
	local notifBadge=Instance.new("TextLabel"); notifBadge.BackgroundColor3=Color3.fromRGB(220,60,60)
	notifBadge.Size=UDim2.new(0,20,0,20); notifBadge.Position=UDim2.new(1,-24,0,4)
	notifBadge.TextSize=11; notifBadge.Font=Enum.Font.GothamBold; notifBadge.TextColor3=Color3.new(1,1,1)
	notifBadge.TextXAlignment=Enum.TextXAlignment.Center; notifBadge.Text="!"; notifBadge.Visible=false
	corner(notifBadge,10); notifBadge.Parent=p

	-- Active quests section
	lbl(p,"ACTIVE QUESTS",14,C.gold,Enum.Font.GothamBold)
	local activeFrame=Instance.new("Frame"); activeFrame.Size=UDim2.new(1,0,0,0); activeFrame.AutomaticSize=Enum.AutomaticSize.Y
	activeFrame.BackgroundTransparency=1; activeFrame.Parent=p
	local activeList=Instance.new("UIListLayout"); activeList.Padding=UDim.new(0,8); activeList.Parent=activeFrame

	local noActiveLabel=lbl(activeFrame,"No active quests. Progress the story or visit your sect.",13,C.dim)
	noActiveLabel.TextWrapped=true; noActiveLabel.Size=UDim2.new(1,0,0,32)

	hline(p)
	-- Sect quests section
	lbl(p,"SECT QUESTS",14,Color3.fromRGB(200,160,255),Enum.Font.GothamBold)
	local sectQFrame=Instance.new("Frame"); sectQFrame.Size=UDim2.new(1,0,0,0); sectQFrame.AutomaticSize=Enum.AutomaticSize.Y
	sectQFrame.BackgroundTransparency=1; sectQFrame.Parent=p
	local sectQList=Instance.new("UIListLayout"); sectQList.Padding=UDim.new(0,8); sectQList.Parent=sectQFrame

	hline(p)
	-- Completed quests
	lbl(p,"COMPLETED",14,C.dim,Enum.Font.GothamBold)
	local doneFrame=Instance.new("Frame"); doneFrame.Size=UDim2.new(1,0,0,0); doneFrame.AutomaticSize=Enum.AutomaticSize.Y
	doneFrame.BackgroundTransparency=1; doneFrame.Parent=p
	local doneList=Instance.new("UIListLayout"); doneList.Padding=UDim.new(0,4); doneList.Parent=doneFrame

	-- Build a quest card (used for both active and sect quests)
	local function buildQuestCard(parent, quest, isAccepted)
		local npcData = XianCombat.buildNPC(quest.npcTemplate)
		local diffLabel, diffColor = XianCombat.getDifficulty(npcData, G.hpMax or 50, G.atk or 5)

		local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,0); card.AutomaticSize=Enum.AutomaticSize.Y
		card.BackgroundColor3=Color3.fromRGB(10,8,20); card.BorderSizePixel=0; corner(card,8)
		stroke(card,diffColor,1.5); card.Parent=parent
		local cPad=Instance.new("UIPadding"); cPad.PaddingTop=UDim.new(0,10); cPad.PaddingBottom=UDim.new(0,10); cPad.PaddingLeft=UDim.new(0,10); cPad.PaddingRight=UDim.new(0,10); cPad.Parent=card
		local cList=Instance.new("UIListLayout"); cList.Padding=UDim.new(0,5); cList.Parent=card

		-- Quest name + difficulty
		local headerRow=Instance.new("Frame"); headerRow.Size=UDim2.new(1,0,0,18); headerRow.BackgroundTransparency=1; headerRow.Parent=card
		local qName=Instance.new("TextLabel"); qName.BackgroundTransparency=1; qName.TextSize=15; qName.Font=Enum.Font.GothamBold
		qName.TextColor3=C.gold; qName.TextXAlignment=Enum.TextXAlignment.Left; qName.Size=UDim2.new(0.6,0,1,0); qName.Text=quest.name; qName.Parent=headerRow
		local diffLbl=Instance.new("TextLabel"); diffLbl.BackgroundTransparency=1; diffLbl.TextSize=12; diffLbl.Font=Enum.Font.GothamBold
		diffLbl.TextColor3=diffColor; diffLbl.TextXAlignment=Enum.TextXAlignment.Right; diffLbl.Size=UDim2.new(0.4,0,1,0); diffLbl.Position=UDim2.new(0.6,0,0,0); diffLbl.Text="[ "..diffLabel.." ]"; diffLbl.Parent=headerRow

		-- Description
		local descLbl=lbl(card,quest.desc,12,C.dim); descLbl.Size=UDim2.new(1,0,0,0); descLbl.AutomaticSize=Enum.AutomaticSize.Y; descLbl.TextWrapped=true

		-- NPC info
		local npcLbl=lbl(card,"Opponent: "..npcData.name.."  |  Realm "..(npcData.majorRealm+1).."-"..(npcData.minorRealm+1).."  |  HP "..math.floor(npcData.maxHp).."  |  ATK "..math.floor(npcData.atk),11,Color3.fromRGB(180,160,200))
		npcLbl.Size=UDim2.new(1,0,0,0); npcLbl.AutomaticSize=Enum.AutomaticSize.Y; npcLbl.TextWrapped=true
		if quest.npcTemplate.description and quest.npcTemplate.description ~= "" then
			local npcDesc=lbl(card,quest.npcTemplate.description,11,C.dim)
			npcDesc.Size=UDim2.new(1,0,0,0); npcDesc.AutomaticSize=Enum.AutomaticSize.Y; npcDesc.TextWrapped=true
		end

		-- Rewards preview
		local rewardStr = "Rewards: "..tostring(quest.rewardSS or 0).." Spirit Stones"
		if quest.rewardItems and #quest.rewardItems > 0 then
			local itemNames = {}
			for _, iid in ipairs(quest.rewardItems) do
				local item = XianQuests.getItemById(iid)
				if item then table.insert(itemNames, item.name) end
			end
			if #itemNames > 0 then rewardStr = rewardStr.."  +  "..table.concat(itemNames, ", ") end
		end
		lbl(card,rewardStr,11,Color3.fromRGB(120,230,140)).Size=UDim2.new(1,0,0,14)

		-- Accept / Fight button
		if not isAccepted then
			local acceptBtn=btn(card,"ACCEPT QUEST",C.accent,Color3.new(1,1,1),13)
			acceptBtn.Size=UDim2.new(1,0,0,30)
			acceptBtn.MouseButton1Click:Connect(function()
				if not G.quests then G.quests={active={},notifications={},completed={},sectCooldowns={}} end
				G.quests.active[quest.id] = {status="pending", npcState=XianCombat.buildNPC(quest.npcTemplate), startTime=tick()}
				addLog("Quest accepted: "..quest.name)
				acceptBtn.Text = "QUEST ACCEPTED ✓"; acceptBtn.BackgroundColor3=C.green
				acceptBtn.Active=false
				pcall(saveG)
			end)
		else
			-- Fight button — launches turn-based combat
			local fightBtn=btn(card,"BEGIN COMBAT",Color3.fromRGB(180,40,40),Color3.new(1,1,1),13)
			fightBtn.Size=UDim2.new(1,0,0,30)
			fightBtn.MouseButton1Click:Connect(function()
				openCombat(quest, G.quests.active[quest.id].npcState)
				addLog("Entering combat: "..quest.name)
			end)
		end
		return card
	end

	-- Refresh function called periodically and on tab open
	local function refreshQuestTab()
		-- Clear
		for _, c in ipairs(activeFrame:GetChildren()) do if c~=activeList and c~=noActiveLabel then c:Destroy() end end
		for _, c in ipairs(sectQFrame:GetChildren()) do if c~=sectQList then c:Destroy() end end
		for _, c in ipairs(doneFrame:GetChildren()) do if c~=doneList then c:Destroy() end end

		-- Active quests (story-triggered, pending/fighting)
		local hasActive = false
		if G.quests and G.quests.active then
			for qid, state in pairs(G.quests.active) do
				local quest = XianQuests.getQuestById(qid)
				if quest and state.status ~= "complete" then
					hasActive = true
					buildQuestCard(activeFrame, quest, true)
				end
			end
		end
		-- Pending notifications (newly triggered quests to accept)
		if G.quests and G.quests.notifications then
			for qid, _ in pairs(G.quests.notifications) do
				local quest = XianQuests.getQuestById(qid)
				if quest and (not G.quests.active or not G.quests.active[qid]) then
					hasActive = true
					buildQuestCard(activeFrame, quest, false)
				end
				G.quests.notifications[qid] = nil  -- clear notification on view
			end
		end
		noActiveLabel.Visible = not hasActive

		-- Sect quests (based on rank)
		local sectRank = G.sect and G.sect.rank or 1
		local sectQ = XianQuests.getSectQuests(sectRank)
		for _, q in ipairs(sectQ) do
			buildQuestCard(sectQFrame, q, false)
		end
		if #sectQ == 0 then lbl(sectQFrame,"Join a sect to unlock sect quests.",12,C.dim) end

		-- Completed
		local compList = (G.quests and G.quests.completed) or {}
		local count = 0
		for qid, _ in pairs(type(compList)=="table" and compList or {}) do
			local q = XianQuests.getQuestById(qid)
			if q then
				local dl=lbl(doneFrame,"✓  "..q.name,12,C.green); dl.Size=UDim2.new(1,0,0,16); count=count+1
			end
		end
		if count == 0 then lbl(doneFrame,"No quests completed yet.",12,C.dim) end

		-- ── ACHIEVEMENTS ────────────────────────────────────────────────────
		-- (built once, outside refresh loop — static definitions)

		-- Notification badge
		local notifCount = 0
		if G.quests and G.quests.notifications then
			for _ in pairs(G.quests.notifications) do notifCount=notifCount+1 end
		end
		notifBadge.Text = tostring(notifCount)
		notifBadge.Visible = notifCount > 0
	end

	-- Only refresh once when tab opens, not on every heartbeat (prevents glitch)
	local _questTabWasVisible = false
	RunService.Heartbeat:Connect(function()
		if not tabPanels.quest then return end
		local vis = tabPanels.quest.Visible
		if vis and not _questTabWasVisible then
			refreshQuestTab()  -- rebuild only on first open
		end
		_questTabWasVisible = vis
		-- Update notification badge without rebuilding
		if vis then
			local n = 0
			if G.quests and G.quests.notifications then for _ in pairs(G.quests.notifications) do n=n+1 end end
			notifBadge.Text=tostring(n); notifBadge.Visible=n>0
		end
	end)
end
task.spawn(buildQuestTab)

-- ── ACHIEVEMENTS — built once after quest tab ─────────────────────────────
task.spawn(function()
	local p = tabPanels.quest
	if not p then return end
	task.wait(0.5)  -- let quest tab build first

	local NLa = string.char(10)
	local achHline=Instance.new("Frame"); achHline.Size=UDim2.new(1,0,0,1); achHline.BackgroundColor3=C.border; achHline.BorderSizePixel=0; achHline.Parent=p
	lbl(p,"ACHIEVEMENTS",14,C.gold,Enum.Font.GothamBold)
	lbl(p,"Permanent milestones. Achievements unlock automatically as you progress.",12,C.dim)

	local function sf(id) return G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[id] or false end
	local function fl(id) return G.flags and G.flags[id] or false end
	local ACHIEVEMENTS = {
		-- ── Cultivation Milestones ─────────────────────────────────────────
		{id="ach_first_bt",   name="First Step",           desc="Complete your first Qi breakthrough.",                     icon="I",  check=function() return (G.majorRealm or 0)>0 or (G.minorRealm or 0)>0 end,      reward="+50 Spirit Stones"},
		{id="ach_realm2",     name="Awakened",             desc="Reach Realm 2 — Awakened Body.",                          icon="II", check=function() return (G.majorRealm or 0)>=1 end,                               reward="+150 Spirit Stones"},
		{id="ach_realm5",     name="Foundation Forged",    desc="Reach Realm 5.",                                          icon="V",  check=function() return (G.majorRealm or 0)>=4 end,                               reward="+800 Spirit Stones"},
		{id="ach_realm10",    name="Qi Sea Formed",        desc="Reach Realm 10.",                                         icon="X",  check=function() return (G.majorRealm or 0)>=9 end,                               reward="+3000 Spirit Stones"},
		{id="ach_realm15",    name="Golden Core",          desc="Reach Realm 15.",                                         icon="XV", check=function() return (G.majorRealm or 0)>=14 end,                              reward="+8000 Spirit Stones"},
		{id="ach_realm20",    name="Nascent Soul",         desc="Reach Realm 20.",                                         icon="XX", check=function() return (G.majorRealm or 0)>=19 end,                              reward="1 Bloodline Reroll"},
		{id="ach_realm25",    name="Spirit Severing",      desc="Reach Realm 25.",                                         icon="25", check=function() return (G.majorRealm or 0)>=24 end,                              reward="1 Clan Reroll"},
		{id="ach_realm30",    name="Immortal",             desc="Reach Realm 30 — the pinnacle of cultivation.",           icon="30", check=function() return (G.majorRealm or 0)>=29 end,                              reward="2 Element Rerolls"},
		{id="ach_first_reinc",name="Reborn",               desc="Reincarnate for the first time.",                         icon="RB", check=function() return (G.reincarnations or 0)>=1 end,                           reward="1 Bloodline Reroll"},
		{id="ach_five_reinc", name="Cycle Walker",         desc="Reincarnate five times.",                                 icon="RB", check=function() return (G.reincarnations or 0)>=5 end,                           reward="+5% Qi mult"},
		-- ── Karma ─────────────────────────────────────────────────────────
		{id="ach_karma_gd",   name="Righteous",            desc="Reach Good karma alignment (50+).",                       icon="GD", check=function() return (G.karma or 0)>=50 end,                                   reward="+5% Qi mult"},
		{id="ach_karma_hg",   name="Heavenly Intent",      desc="Reach maximum good alignment (200+).",                    icon="HG", check=function() return (G.karma or 0)>=200 end,                                  reward="1 Element Reroll"},
		{id="ach_karma_ev",   name="Wayward",              desc="Reach Evil karma alignment (-50).",                       icon="EV", check=function() return (G.karma or 0)<=-50 end,                                  reward="+5% Qi mult"},
		{id="ach_karma_de",   name="Heaven Defying",       desc="Reach maximum evil alignment (-200).",                    icon="DE", check=function() return (G.karma or 0)<=-200 end,                                 reward="1 Clan Reroll"},
		-- ── Story — Act I/II ──────────────────────────────────────────────
		{id="ach_enter",      name="Into the World",       desc="Enter the cultivation world.",                            icon="EW", check=function() return sf("enter_world") end,                                     reward="+100 Spirit Stones"},
		{id="ach_merchant",   name="Road Companion",       desc="Travel the merchant road with Bao.",                      icon="MR", check=function() return sf("merchant_road") end,                                  reward="+200 Spirit Stones"},
		{id="ach_bao_pill",   name="Gift Accepted",        desc="Accept the merchant's unnamed pill.",                     icon="BP", check=function() return fl("mr_took_pill") end,                                   reward="+5% Qi mult"},
		{id="ach_ruins",      name="The Dead City",        desc="Find the ancient ruins and the scholar within.",          icon="RS", check=function() return sf("ruins_scholar_path") end,                             reward="+200 Spirit Stones"},
		{id="ach_library",    name="Scholar's Trust",      desc="Pass the scholar's test and earn library access.",        icon="SL", check=function() return sf("ruins_scholar_result") end,                           reward="1 Element Reroll"},
		{id="ach_cursed",     name="Not Afraid",           desc="Enter the cursed village.",                               icon="CV", check=function() return sf("cursed_village_path") end,                           reward="+150 Spirit Stones"},
		{id="ach_seal",       name="Liberator",            desc="Break the cursed village's seal.",                        icon="LB", check=function() return fl("cv_broke_seal") end,                                  reward="+10% HP permanent"},
		{id="ach_ascetic",    name="The Peak",             desc="Find the ascetic who has not moved in fifty years.",      icon="AP", check=function() return sf("peak_ascetic_path") end,                             reward="+200 Spirit Stones"},
		{id="ach_technique",  name="Moving Cultivation",   desc="Learn the ascetic's moving technique.",                   icon="MT", check=function() return fl("pa_technique_accepted") end,                         reward="+8% Qi mult"},
		{id="ach_market",     name="Beneath the Surface",  desc="Discover the demon market.",                             icon="DM", check=function() return sf("demon_market_path") end,                             reward="+250 Spirit Stones"},
		{id="ach_city",       name="When Cities Fall",     desc="Respond to the falling city crisis.",                     icon="FC", check=function() return sf("falling_city_path") end,                             reward="+300 Spirit Stones"},
		{id="ach_sectwar",    name="Between Two Flags",    desc="Navigate the sect war zone.",                             icon="SW", check=function() return sf("sect_war_path") end,                                 reward="+200 Spirit Stones"},
		{id="ach_siyan",      name="Touched by Mastery",   desc="Meet the senior cultivator Siyan after the sect war.",   icon="SY", check=function() return sf("sect_war_senior") end,                               reward="+6% Qi mult"},
		-- ── Story — Act III ────────────────────────────────────────────────
		{id="ach_crossroads", name="Where Roads Meet",     desc="Reach the Crossroads of Three Winds.",                   icon="CR", check=function() return sf("crossroads") end,                                     reward="1 Element Reroll"},
		{id="ach_night",      name="Around the Fire",      desc="Spend a night at the crossroads with the three others.",  icon="NF", check=function() return sf("crossroads_the_night") end,                         reward="+400 Spirit Stones"},
		{id="ach_heir",       name="Older Than History",   desc="Learn what Bai Feng's sect truly is.",                   icon="BF", check=function() return sf("crossroads_heir_revelation") end,                    reward="+300 Spirit Stones"},
		-- ── Story — Acts IV–VII ────────────────────────────────────────────
		{id="ach_gate",       name="The Gate",             desc="Reach and touch the Sealed Throne's gate.",              icon="GT", check=function() return sf("throne_gate") end,                                   reward="+500 Spirit Stones"},
		{id="ach_warden",     name="Ancient Eyes",         desc="Wake the last Warden of the Sealed Throne.",             icon="WD", check=function() return sf("warden_speaks") end,                                 reward="1 Bloodline Reroll"},
		{id="ach_throne_ch",  name="The Choice",           desc="Stand before the throne and make your decision.",        icon="TC", check=function() return sf("throne_paths_open") end,                            reward="+1000 Spirit Stones"},
		-- ── Physique & Body ────────────────────────────────────────────────
		{id="ach_physique",   name="Body of Myth",         desc="Obtain any physique through story events.",              icon="PH", check=function() local f=G.flags or {}; return f.sw_physique_accepted or f.rs_found_technique or f.fc_went_core or f.dm_bought_seed or f.cv_broke_seal end, reward="+10% HP permanent"},
		{id="ach_allelmt",    name="All-Element Body",     desc="Awaken the All-Element Channeling Physique.",            icon="AE", check=function() return fl("rs_found_technique") end,                            reward="+12% Qi mult"},
		{id="ach_demoncore",  name="Infernal Core",        desc="Allow the Demon Core to integrate.",                    icon="DC", check=function() return fl("dm_bought_seed") or fl("dm_stole_seed") end,          reward="+8% Qi mult"},
		-- ── Gacha & Social ─────────────────────────────────────────────────
		{id="ach_bl_rare",    name="Noble Blood",          desc="Roll a Rare+ bloodline.",                               icon="NB", check=function() local bl=G.bloodline; return bl and bl.rarity~="Common" and bl.rarity~="Uncommon" end, reward="1 Clan Reroll"},
		{id="ach_bl_leg",     name="Legendary Bloodline",  desc="Roll a Legendary+ bloodline.",                          icon="LG", check=function() local bl=G.bloodline; return bl and (bl.rarity=="Legendary" or bl.rarity=="Mythic" or bl.rarity=="Divine") end, reward="+15% Qi mult"},
		{id="ach_abode5",     name="Spirit Chamber",       desc="Upgrade your Abode to Level 5.",                        icon="A5", check=function() return (G.abode and G.abode.level or 1)>=5 end,                  reward="+300 Spirit Stones"},
		{id="ach_abode10",    name="Heavenly Palace",      desc="Upgrade your Abode to max Level 10.",                   icon="A10",check=function() return (G.abode and G.abode.level or 1)>=10 end,                 reward="1 Bloodline Reroll"},
		{id="ach_quest1",     name="Quester",              desc="Complete your first quest.",                            icon="Q1", check=function() for _ in pairs((G.quests and G.quests.completed) or {}) do return true end; return false end, reward="1 Element Reroll"},
		{id="ach_abode_qi",   name="Cultivator's Home",    desc="Reach Abode Level 3 (Meditation Chamber).",             icon="A3", check=function() return (G.abode and G.abode.level or 1)>=3 end,                  reward="+3% Qi mult"},
	}

	if not G.achievements then G.achievements = {} end

	for _, ach in ipairs(ACHIEVEMENTS) do
		local isDone = G.achievements[ach.id]
		-- Check and grant new achievements
		if not isDone and pcall(function() return ach.check() end) then
			local ok2, result = pcall(ach.check)
			if ok2 and result then
				isDone = true
				G.achievements[ach.id] = true
				-- Grant reward
				-- Parse reward string and apply
				local r = ach.reward
				if r == "1 Bloodline Reroll" then G.bloodlineRerolls=(G.bloodlineRerolls or 0)+1
				elseif r == "2 Bloodline Rerolls" then G.bloodlineRerolls=(G.bloodlineRerolls or 0)+2
				elseif r == "1 Clan Reroll" then G.clanRerolls=(G.clanRerolls or 0)+1
				elseif r == "1 Element Reroll" then G.elementRerolls=(G.elementRerolls or 0)+1
				elseif r == "2 Element Rerolls" then G.elementRerolls=(G.elementRerolls or 0)+2
				elseif r == "+10% HP permanent" then G.constitutionHpMult=(G.constitutionHpMult or 1)*1.10; recalcHp()
				elseif r:find("Qi mult") then
					local pct = tonumber(r:match("(%d+)%%"))
					if pct then G.qiMultFromIncome=(G.qiMultFromIncome or 0)+(pct/100); recalcMult() end
				elseif r:find("Spirit Stones") then
					local n = tonumber(r:match("(%d+)"))
					if n then G.spiritStones=(G.spiritStones or 0)+n end
				end
				pcall(addLog,"Achievement unlocked: "..ach.name.."  — "..ach.reward)
				pcall(saveG)
			end
		end

		-- Build card
		local rc = isDone and C.gold or C.dim
		local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,54); card.BackgroundColor3=isDone and Color3.fromRGB(14,12,8) or Color3.fromRGB(8,7,14); card.BorderSizePixel=0; corner(card,8); stroke(card,rc,isDone and 1.5 or 0.7); card.Parent=p
		local iconL=Instance.new("TextLabel"); iconL.BackgroundTransparency=1; iconL.Position=UDim2.new(0,8,0,0); iconL.Size=UDim2.new(0,32,1,0); iconL.Font=Enum.Font.GothamBold; iconL.TextSize=14; iconL.TextColor3=rc; iconL.TextXAlignment=Enum.TextXAlignment.Center; iconL.Text=(isDone and "✓" or ach.icon); iconL.Parent=card
		local nm=Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.Position=UDim2.new(0,46,0,5); nm.Size=UDim2.new(0.65,0,0,18); nm.Font=Enum.Font.GothamBold; nm.TextSize=13; nm.TextColor3=rc; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Text=ach.name; nm.Parent=card
		local ds=Instance.new("TextLabel"); ds.BackgroundTransparency=1; ds.Position=UDim2.new(0,46,0,24); ds.Size=UDim2.new(0.65,0,0,14); ds.Font=Enum.Font.Gotham; ds.TextSize=11; ds.TextColor3=C.dim; ds.TextXAlignment=Enum.TextXAlignment.Left; ds.Text=ach.desc; ds.Parent=card
		local rw=Instance.new("TextLabel"); rw.BackgroundTransparency=1; rw.AnchorPoint=Vector2.new(1,0.5); rw.Position=UDim2.new(1,-8,0.5,0); rw.Size=UDim2.new(0.28,0,0,40); rw.Font=Enum.Font.GothamBold; rw.TextSize=10; rw.TextColor3=isDone and C.green or C.dim; rw.TextXAlignment=Enum.TextXAlignment.Right; rw.TextWrapped=true; rw.Text=(isDone and "EARNED"..NLa or "")..ach.reward; rw.Parent=card
	end
end)
RunService.Heartbeat:Connect(function()
	for _,q in ipairs(QUESTS) do
		if not questDone[q.id] and q.chk() then
			questDone[q.id]=true
			table.insert(G.quests.completed,q.name)
						if (q.stones or 0)>0 then
				local XianDataQ = require(game.ReplicatedStorage.XianData)
				local QUEST_CURR = XianDataQ.QUEST_STONE_CURRENCY or {}
				local currId = QUEST_CURR[q.id] or "spirit_stone"
				local TIER_RAW = {spirit_stone=1,mid_spirit_stone=1e6,high_spirit_stone=1e12,immortal_stone=1e18,god_stone=1e24,chaos_pebble=1e30}
				local CURR_ICONS2={spirit_stone="SS"}
				local denom = TIER_RAW[currId] or 1
				local questSSMult = 1
				if G.gamepasses and G.gamepasses.doubleSS then questSSMult = questSSMult * 2 end
				if G.gamepasses and G.gamepasses.supremeTalent then questSSMult = questSSMult * 4
				elseif G.gamepasses and G.gamepasses.chosenTalent then questSSMult = questSSMult * 2 end
				G.spiritStones = (G.spiritStones or 0) + math.floor(q.stones * denom * questSSMult)
				local icon2 = CURR_ICONS2[currId] or "SS"
				local rerollLog2=""
				if (q.eReroll or 0)>0 then rerollLog2=rerollLog2.." +"..q.eReroll.."ElemR" end
				if (q.bReroll or 0)>0 then rerollLog2=rerollLog2.." +"..q.bReroll.."BloodR" end
				if (q.cReroll or 0)>0 then rerollLog2=rerollLog2.." +"..q.cReroll.."ClanR" end
				if addLog then addLog("Quest: "..q.name.." ".." +"..q.stones.." "..icon2..(q.mult>0 and " +x"..q.mult.." Qi!" or "")..rerollLog2) end
			else
				local rerollLog2=""
				if (q.eReroll or 0)>0 then rerollLog2=rerollLog2.." +"..q.eReroll.."ElemR" end
				if (q.bReroll or 0)>0 then rerollLog2=rerollLog2.." +"..q.bReroll.."BloodR" end
				if (q.cReroll or 0)>0 then rerollLog2=rerollLog2.." +"..q.cReroll.."ClanR" end
				if addLog then addLog("Quest: "..q.name.." "..(q.mult>0 and " +x"..q.mult.." Qi!" or "")..rerollLog2) end
			end
			if q.karma>0 then G.karma=G.karma+q.karma end
			if q.mult>0 then G.questMultBonus=(G.questMultBonus or 0)+q.mult; recalcMult() end
			if (q.eReroll or 0)>0 then G.elementRerolls=(G.elementRerolls or 0)+q.eReroll end
			if (q.bReroll or 0)>0 then G.bloodlineRerolls=(G.bloodlineRerolls or 0)+q.bReroll end
			if (q.cReroll or 0)>0 then G.clanRerolls=(G.clanRerolls or 0)+q.cReroll end
			local sl=questStatusLbls[q.id]; if sl then sl.Text="Done"; sl.TextColor3=C.green end
			if refreshUpgradeUI then refreshUpgradeUI() end; updateSidebar()
		end
	end
end)

local SECT_RANKS={
	{name="Outer Disciple", xpNeeded=0,    mult=1.00},
	{name="Inner Disciple", xpNeeded=100,  mult=1.15},
	{name="Core Disciple",  xpNeeded=300,  mult=1.35},
	{name="Deacon",         xpNeeded=700,  mult=1.60},
	{name="Elder",          xpNeeded=1500, mult=2.00},
	{name="Grand Elder",    xpNeeded=3500, mult=2.80},
}
local sectNameLbl,sectRankLbl,sectXpLbl,sectMultLbl,sectXpBarFill
local sectQuestDone={}
local sectQuestLbls={}
local sectPactLbl  -- label showing pact status in sect tab
local sectBuffsLbl -- label showing enhanced pact buffs
local function updateSectUI()
	local rk = SECT_RANKS[G.sect.rank] or SECT_RANKS[1]
	local nrk = SECT_RANKS[G.sect.rank+1]
	if sectNameLbl then
		local pactTag = G.sect.locked and "  [PACT BOUND]" or ""
		sectNameLbl.Text = "Sect: "..G.sect.name..pactTag
		sectNameLbl.TextColor3 = G.sect.locked and Color3.fromRGB(255,100,80) or C.text
	end
	if sectRankLbl then sectRankLbl.Text = "Rank: "..rk.name end
	if sectXpLbl then sectXpLbl.Text = "XP: "..G.sect.xp..(nrk and " / "..nrk.xpNeeded or " (MAX)") end
	if sectXpBarFill and nrk then tw(sectXpBarFill,{Size=UDim2.new(math.clamp(G.sect.xp/nrk.xpNeeded,0,1),0,1,0)},0.3) end
	G.sect.rankMultiplier = rk.mult
	-- Pact bonus: +30% additive on top of base rank Qi mult
	local pactBonus = G.sect.pactBonusActive and (G.sect.pactQiBonus or 0.3) or 0
	local displayMult = rk.mult + pactBonus
	if sectMultLbl then
		if pactBonus > 0 then
			sectMultLbl.Text = "x"..string.format("%.2f",displayMult).." Qi  (+"..string.format("%.0f",pactBonus*100).."% pact)"
			sectMultLbl.TextColor3 = Color3.fromRGB(255,120,60)
		else
			sectMultLbl.Text = "x"..string.format("%.2f",rk.mult).." Qi"
			sectMultLbl.TextColor3 = C.gold
		end
	end
	-- Pact buff line
	if sectPactLbl then
		if G.sect.locked then
			sectPactLbl.Text = "PACT ACTIVE: Buffs enhanced +30% | Debuffs -50% severity | Cannot leave"
			sectPactLbl.Visible = true
		elseif sectPactLbl then
			sectPactLbl.Visible = false
		end
	end
end
local function checkSectRankUp()
	if G.sect.name=="None" then return end
	local nrk=SECT_RANKS[G.sect.rank+1]
	while nrk and G.sect.xp>=nrk.xpNeeded do
		G.sect.rank=G.sect.rank+1
		addLog("Sect rank UP: "..SECT_RANKS[G.sect.rank].name)
		nrk=SECT_RANKS[G.sect.rank+1]
	end
	updateSectUI()
end
local SECT_QUESTS={
	{id="sq1",name="First Steps",     desc="Complete your first breakthrough.",xp=20,  yen=30,  chk=function() return G.majorRealm>0 or G.minorRealm>0 end},
	{id="sq2",name="Disciple's Duty", desc="Work any job 5 times.",           xp=40,  yen=60,  chk=function() return (G.jobs.workCount or 0)>=5 end},
	{id="sq3",name="Pill Initiate",   desc="Craft 5 pills.",                  xp=60,  yen=80,  chk=function() return G.alchemy.pillsCrafted>=5 end},
	{id="sq4",name="Body Forging",    desc="Train body stat to level 5.",     xp=80,  yen=100, chk=function() return G.body.strength>=5 or G.body.agility>=5 or G.body.endurance>=5 end},
	{id="sq5",name="Breaking Limits", desc="Reach Major Realm 2.",            xp=150, yen=200, chk=function() return G.majorRealm>=2 end},
	{id="sq6",name="Inner Circle",    desc="Reach Major Realm 3.",            xp=300, yen=500, chk=function() return G.majorRealm>=3 end},
	{id="sq7",name="Elder's Approval",desc="Reach Major Realm 4.",            xp=600, yen=1200,chk=function() return G.majorRealm>=4 end},
	{id="sq8",name="The Grand Elder", desc="Reach Major Realm 5.",            xp=1500,yen=5000,chk=function() return G.majorRealm>=5 end},
}
do
	local p=tabPanels.sect
	local XianData = require(game.ReplicatedStorage.XianData)
	lbl(p,"SECT",17,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Join a sect aligned with your path. Each sect grants unique Qi buffs  -  but carries debuffs too.",14,C.dim)
	hline(p)
	local sif=Instance.new("Frame"); sif.Size=UDim2.new(1,0,0,88); sif.BackgroundColor3=C.panel; corner(sif,8); stroke(sif); sif.Parent=p
	sectNameLbl=Instance.new("TextLabel"); sectNameLbl.BackgroundTransparency=1; sectNameLbl.Position=UDim2.new(0,10,0,6); sectNameLbl.Size=UDim2.new(0.72,0,0,18); sectNameLbl.TextSize=14; sectNameLbl.Font=Enum.Font.GothamBold; sectNameLbl.TextColor3=C.text; sectNameLbl.TextXAlignment=Enum.TextXAlignment.Left; sectNameLbl.Text="Sect: None"; sectNameLbl.Parent=sif
	sectRankLbl=Instance.new("TextLabel"); sectRankLbl.BackgroundTransparency=1; sectRankLbl.Position=UDim2.new(0,10,0,26); sectRankLbl.Size=UDim2.new(0.72,0,0,14); sectRankLbl.TextSize=14; sectRankLbl.Font=Enum.Font.Gotham; sectRankLbl.TextColor3=C.accent; sectRankLbl.TextXAlignment=Enum.TextXAlignment.Left; sectRankLbl.Text="Rank: --"; sectRankLbl.Parent=sif
	sectXpLbl=Instance.new("TextLabel"); sectXpLbl.BackgroundTransparency=1; sectXpLbl.Position=UDim2.new(0,10,0,42); sectXpLbl.Size=UDim2.new(0.72,0,0,14); sectXpLbl.TextSize=14; sectXpLbl.Font=Enum.Font.Gotham; sectXpLbl.TextColor3=C.dim; sectXpLbl.TextXAlignment=Enum.TextXAlignment.Left; sectXpLbl.Text="XP: 0 / 100"; sectXpLbl.Parent=sif
	local xpBG=Instance.new("Frame"); xpBG.Position=UDim2.new(0,10,0,60); xpBG.Size=UDim2.new(0.72,0,0,8); xpBG.BackgroundColor3=Color3.fromRGB(20,15,35); xpBG.Parent=sif; corner(xpBG,4)
	sectXpBarFill=Instance.new("Frame"); sectXpBarFill.Size=UDim2.new(0,0,1,0); sectXpBarFill.BackgroundColor3=C.accent; sectXpBarFill.Parent=xpBG; corner(sectXpBarFill,4)
	sectMultLbl=Instance.new("TextLabel"); sectMultLbl.BackgroundTransparency=1; sectMultLbl.AnchorPoint=Vector2.new(1,0.5); sectMultLbl.Position=UDim2.new(1,-10,0.5,0); sectMultLbl.Size=UDim2.new(0.22,0,0,40); sectMultLbl.TextSize=13; sectMultLbl.Font=Enum.Font.GothamBold; sectMultLbl.TextColor3=C.gold; sectMultLbl.TextXAlignment=Enum.TextXAlignment.Center; sectMultLbl.TextWrapped=true; sectMultLbl.Text="x1.00 Qi"; sectMultLbl.Parent=sif
	-- Pact status label (shown below sect info frame when pact is active)
	sectPactLbl=Instance.new("TextLabel"); sectPactLbl.BackgroundTransparency=1
	sectPactLbl.Size=UDim2.new(1,0,0,16); sectPactLbl.TextSize=11; sectPactLbl.Font=Enum.Font.GothamBold
	sectPactLbl.TextColor3=Color3.fromRGB(255,100,60); sectPactLbl.TextXAlignment=Enum.TextXAlignment.Center
	sectPactLbl.TextWrapped=true; sectPactLbl.Text=""; sectPactLbl.Visible=false; sectPactLbl.Parent=p
	-- Leave button + 10-minute cooldown display
	local SECT_CD = 600  -- 10 minutes in seconds
	local _sectCooldownUntil = 0  -- tick() timestamp when cooldown expires
	local leaveCDLbl = Instance.new("TextLabel")
	leaveCDLbl.BackgroundTransparency = 1
	leaveCDLbl.TextSize = 11; leaveCDLbl.Font = Enum.Font.Gotham
	leaveCDLbl.TextColor3 = Color3.fromRGB(255,120,60)
	leaveCDLbl.TextXAlignment = Enum.TextXAlignment.Right
	leaveCDLbl.AnchorPoint = Vector2.new(1,1)
	leaveCDLbl.Position = UDim2.new(1,-8,1,-2)
	leaveCDLbl.Size = UDim2.new(0.55,0,0,14)
	leaveCDLbl.Text = ""; leaveCDLbl.ZIndex = 2; leaveCDLbl.Parent = sif
	local leaveBtn=btn(sif,"Leave Sect",Color3.fromRGB(60,15,15),Color3.fromRGB(255,80,60),11)
	leaveBtn.Size=UDim2.new(0,90,0,24); leaveBtn.AnchorPoint=Vector2.new(1,0); leaveBtn.Position=UDim2.new(1,-8,0,6)
	leaveBtn.MouseButton1Click:Connect(function()
		if G.sect.name=="None" then return end
		-- Pact lock: blood pact prevents leaving until betrayal story flag or reinc/nirvana
		if G.sect.locked then
			if G.flags.story_betray_sect then
				-- Player found the betrayal story path — allow leaving with penalty
				G.sect.locked = false
				G.sect.pactBonusActive = false
				G.sect.pactQiBonus = nil
				G.karma = math.max(-100, (G.karma or 0) - 20)
				addLog("You betrayed the "..G.sect.name..". Karma -20. The pact is broken.")
				-- fall through to normal leave
			else
				addLog("PACT BOUND — You cannot leave the "..G.sect.name.." while the pact holds.")
				addLog("Progress the story to find a betrayal path, or reincarnate/nirvana to break it.")
				return
			end
		end
		local now = tick()
		if now < _sectCooldownUntil then
			local rem = math.ceil(_sectCooldownUntil - now)
			local m = math.floor(rem/60); local s = rem%60
			addLog(string.format("Sect cooldown: %d:%02d remaining.", m, s)); return
		end
		addLog("Left sect: "..G.sect.name)
		G.sect.name="None"; G.sect.rank=1; G.sect.xp=0; G.sect.id=nil
		G.sect.locked=false; G.sect.pactBonusActive=false; G.sect.pactQiBonus=nil
		_sectCooldownUntil = tick() + SECT_CD
		recalcMult(); updateSectUI()
	end)
	-- Join button also enforces cooldown (checked in join handler via _sectCooldownUntil)
	-- Heartbeat: update cooldown label
	RunService.Heartbeat:Connect(function()
		local rem = math.max(0, math.ceil(_sectCooldownUntil - tick()))
		if rem > 0 then
			local m = math.floor(rem/60); local s = rem%60
			leaveCDLbl.Text = string.format("Cooldown: %d:%02d", m, s)
			leaveBtn.TextColor3 = Color3.fromRGB(120,60,60)
		else
			leaveCDLbl.Text = ""
			leaveBtn.TextColor3 = Color3.fromRGB(255,80,60)
		end
	end)
	hline(p)
	lbl(p,"JOIN A SECT",12,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Sects are locked to a specific path unless noted otherwise.",10,C.dim)
	local PCLR={demon=Color3.fromRGB(180,40,60),beast=Color3.fromRGB(180,100,40),human=Color3.fromRGB(60,160,180),architect=Color3.fromRGB(80,160,100),weaver=Color3.fromRGB(140,80,180)}
	local PREQUIRE={architect="Architect Path (3+ Reincarnations)",weaver="Weaver Path (5+ Reincarnations)"}
	local sectJoinBtns={}
	for _,sect in ipairs(XianData.SECTS) do
		local pclr=PCLR[sect.path] or C.accent
		local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,100); card.BackgroundColor3=C.panel; corner(card,8); stroke(card,pclr,1.5); card.Parent=p
		local iconLbl=lbl(card,sect.icon.."  "..sect.name,15,C.text,Enum.Font.GothamBold)
		iconLbl.Position=UDim2.new(0,10,0,6); iconLbl.Size=UDim2.new(0.68,0,0,18)
		local pathBadge=lbl(card,sect.path:upper(),11,pclr,Enum.Font.GothamBold)
		pathBadge.Position=UDim2.new(0,10,0,26); pathBadge.Size=UDim2.new(0.45,0,0,14)
		local dLbl=lbl(card,sect.desc,12,C.dim)
		dLbl.Position=UDim2.new(0,10,0,42); dLbl.Size=UDim2.new(0.68,0,0,36); dLbl.TextWrapped=true
		if sect.debuffs and #sect.debuffs > 0 then
			local dbStr = "⚠ "..table.concat(sect.debuffs,", ")
			local dbLbl=lbl(card,dbStr,10,Color3.fromRGB(255,120,80),Enum.Font.Gotham)
			dbLbl.Position=UDim2.new(0,10,0,80); dbLbl.Size=UDim2.new(0.68,0,0,14); dbLbl.TextWrapped=false
		end
		local qLbl=lbl(card,"x"..string.format("%.2f",sect.qiMult).."  Qi",14,C.gold,Enum.Font.GothamBold)
		qLbl.Position=UDim2.new(0.72,0,0,4); qLbl.Size=UDim2.new(0.26,0,0,36); qLbl.TextXAlignment=Enum.TextXAlignment.Center
		local jb=btn(card,"JOIN",pclr,Color3.new(0,0,0),12); jb.Size=UDim2.new(0.26,0,0,28); jb.AnchorPoint=Vector2.new(1,1); jb.Position=UDim2.new(1,-8,1,-6)
		sectJoinBtns[sect.id]=jb
		sectJoinBtns[sect.id]=jb
		local sRef=sect
		jb.MouseButton1Click:Connect(function()
			if G.sect.name~="None" then addLog("Already in "..G.sect.name..". Leave first."); return end
			local now = tick()
			if now < _sectCooldownUntil then
				local rem = math.ceil(_sectCooldownUntil - now)
				local m = math.floor(rem/60); local s = rem%60
				addLog(string.format("Sect join cooldown: %d:%02d remaining.", m, s)); return
			end
			if sRef.lock and G.path~=sRef.path then addLog("Requires "..sRef.path.." path!"); return end
			if not sRef.lock and sRef.path~="any" and G.path~=sRef.path then
				addLog("This sect prefers the "..sRef.path.." path."); return
			end
			G.sect.id=sRef.id; G.sect.name=sRef.name; G.sect.rank=1; G.sect.xp=0
			addLog("Joined: "..sRef.name.."  "..sRef.icon); recalcMult(); updateSectUI()
		end)
	end
	RunService.Heartbeat:Connect(function()
		for id,jb in pairs(sectJoinBtns) do
			for _,s in ipairs(XianData.SECTS) do
				if s.id==id then
					local locked=(s.lock and G.path~=s.path) or (not s.lock and s.path~="any" and G.path~=s.path)
					jb.TextTransparency = locked and 0.5 or 0
					jb.BackgroundTransparency = locked and 0.6 or 0
				end
			end
		end
		if G.sect.name=="None" then return end
		for _,sq in ipairs(SECT_QUESTS) do
			if not sectQuestDone[sq.id] and sq.chk() then
				sectQuestDone[sq.id]=true
				pcall(function() addLog("Sect Quest: "..sq.name.."  +"..sq.xp.." XP") end)
				local sl=sectQuestLbls[sq.id]; if sl then sl.Text="Done"; sl.TextColor3=C.green end
				checkSectRankUp()
			end
		end
	end)
	hline(p)
	lbl(p,"SECT QUESTS",12,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	for _,sq in ipairs(SECT_QUESTS) do
		local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,58); card.BackgroundColor3=C.panel; corner(card,8); stroke(card); card.Parent=p
		local n=Instance.new("TextLabel"); n.BackgroundTransparency=1; n.TextSize=13; n.Font=Enum.Font.GothamBold; n.TextColor3=C.text; n.TextXAlignment=Enum.TextXAlignment.Left; n.Position=UDim2.new(0,10,0,5); n.Size=UDim2.new(0.68,0,0,16); n.Text=sq.name; n.Parent=card
		local d=Instance.new("TextLabel"); d.BackgroundTransparency=1; d.TextSize=13; d.Font=Enum.Font.Gotham; d.TextColor3=C.dim; d.TextXAlignment=Enum.TextXAlignment.Left; d.Position=UDim2.new(0,10,0,22); d.Size=UDim2.new(0.68,0,0,12); d.Text=sq.desc; d.Parent=card
		local r=Instance.new("TextLabel"); r.BackgroundTransparency=1; r.TextSize=13; r.Font=Enum.Font.Gotham; r.TextColor3=C.stone; r.TextXAlignment=Enum.TextXAlignment.Left; r.Position=UDim2.new(0,10,0,38); r.Size=UDim2.new(0.68,0,0,12); r.Text="Reward: ".."  +"..sq.xp.." XP"; r.Parent=card
		local sl=Instance.new("TextLabel"); sl.BackgroundTransparency=1; sl.TextSize=14; sl.Font=Enum.Font.GothamBold; sl.TextColor3=C.dim; sl.TextXAlignment=Enum.TextXAlignment.Center; sl.Position=UDim2.new(0.7,0,0.5,-8); sl.Size=UDim2.new(0.28,0,0,16); sl.Text="Incomplete"; sl.Parent=card
		sectQuestLbls[sq.id]=sl
	end

	-- ── Repeatable Sect Work Quests ───────────────────────────────────────────
	hline(p)
	lbl(p,"SECT WORK",13,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Timed contributions to your sect. Higher ranks unlock longer - and richer - tasks.",11,C.dim)

	if not G.sectWork then G.sectWork = {} end

	local SECT_WORK_DEFS = {
		-- {id, name, duration_seconds, xpReward, ssReward, rankReq}
		{id="sw_1m",   name="Morning Meditation",     dur=60,    xp=5,   ss=200,   rankReq=1, icon="🧘"},
		{id="sw_5m",   name="Sect Patrol",            dur=300,   xp=20,  ss=800,   rankReq=1, icon="⚔"},
		{id="sw_10m",  name="Herb Collection",        dur=600,   xp=40,  ss=1800,  rankReq=2, icon="🌿"},
		{id="sw_30m",  name="Formation Study",        dur=1800,  xp=120, ss=6000,  rankReq=2, icon="📜"},
		{id="sw_1h",   name="Qi Condensation",        dur=3600,  xp=260, ss=14000, rankReq=3, icon="气"},
		{id="sw_3h",   name="Secret Realm Expedition",dur=10800, xp=800, ss=45000, rankReq=4, icon="🗺"},
		{id="sw_5h",   name="Elder Escort Mission",   dur=18000, xp=1400,ss=80000, rankReq=5, icon="🛡"},
		{id="sw_12h",  name="Dao Comprehension",      dur=43200, xp=3500,ss=220000,rankReq=6, icon="道"},
	}

	local function fmtDur(s)
		if s >= 3600 then return string.format("%.0fh", s/3600)
		elseif s >= 60 then return string.format("%.0fm", s/60)
		else return s.."s" end
	end

	local swCards = {}
	for _, wd in ipairs(SECT_WORK_DEFS) do
		local wid = wd.id
		local card = Instance.new("Frame"); card.Size=UDim2.new(1,0,0,62); card.BackgroundColor3=C.panel; corner(card,8); stroke(card,C.border,0.8); card.Parent=p
		local leftBar=Instance.new("Frame"); leftBar.Size=UDim2.new(0,3,1,0); leftBar.BackgroundColor3=C.accent; leftBar.BorderSizePixel=0; leftBar.Parent=card
		local iconLbl=Instance.new("TextLabel"); iconLbl.BackgroundTransparency=1; iconLbl.TextSize=18; iconLbl.Font=Enum.Font.GothamBold; iconLbl.TextColor3=C.gold; iconLbl.Position=UDim2.new(0,8,0,8); iconLbl.Size=UDim2.new(0,24,0,24); iconLbl.Text=wd.icon; iconLbl.Parent=card
		local nameLbl=Instance.new("TextLabel"); nameLbl.BackgroundTransparency=1; nameLbl.TextSize=13; nameLbl.Font=Enum.Font.GothamBold; nameLbl.TextColor3=C.text; nameLbl.TextXAlignment=Enum.TextXAlignment.Left; nameLbl.Position=UDim2.new(0,36,0,6); nameLbl.Size=UDim2.new(0.55,0,0,16); nameLbl.Text=wd.name; nameLbl.Parent=card
		local rewardLbl=Instance.new("TextLabel"); rewardLbl.BackgroundTransparency=1; rewardLbl.TextSize=10; rewardLbl.Font=Enum.Font.Gotham; rewardLbl.TextColor3=C.dim; rewardLbl.TextXAlignment=Enum.TextXAlignment.Left; rewardLbl.Position=UDim2.new(0,36,0,24); rewardLbl.Size=UDim2.new(0.6,0,0,12); rewardLbl.Text=fmtDur(wd.dur).."  +  +"..wd.xp.." XP  +  SS "..wd.ss.."  +  Rank "..wd.rankReq.."+"; rewardLbl.Parent=card
		-- Progress bar
		local pbBG=Instance.new("Frame"); pbBG.Size=UDim2.new(0.58,0,0,5); pbBG.Position=UDim2.new(0,36,0,40); pbBG.BackgroundColor3=Color3.fromRGB(20,16,36); pbBG.BorderSizePixel=0; corner(pbBG,3); pbBG.Parent=card
		local pbFill=Instance.new("Frame"); pbFill.Size=UDim2.new(0,0,1,0); pbFill.BackgroundColor3=C.accent; pbFill.BorderSizePixel=0; corner(pbFill,3); pbFill.Parent=pbBG
		local timerLbl=Instance.new("TextLabel"); timerLbl.BackgroundTransparency=1; timerLbl.TextSize=11; timerLbl.Font=Enum.Font.GothamBold; timerLbl.TextColor3=C.dim; timerLbl.TextXAlignment=Enum.TextXAlignment.Left; timerLbl.Position=UDim2.new(0,36,0,48); timerLbl.Size=UDim2.new(0.55,0,0,12); timerLbl.Text=""; timerLbl.Parent=card
		-- Start/Collect button
		local wBtn=Instance.new("TextButton"); wBtn.Size=UDim2.new(0,72,0,38); wBtn.AnchorPoint=Vector2.new(1,0.5); wBtn.Position=UDim2.new(1,-6,0.5,0); wBtn.BackgroundColor3=Color3.fromRGB(18,14,36); wBtn.Font=Enum.Font.GothamBold; wBtn.TextSize=12; wBtn.TextColor3=C.dim; wBtn.AutoButtonColor=false; wBtn.Text="START"; corner(wBtn,6); stroke(wBtn,C.border,0.8); wBtn.Parent=card

		wBtn.MouseButton1Click:Connect(function()
			if G.sect.name=="None" then addLog("Join a sect first!"); return end
			if (G.sect.rank or 1) < wd.rankReq then addLog(wd.name..": requires sect Rank "..wd.rankReq); return end
			local sw = G.sectWork[wid]
			if sw and sw.active then
				-- Check if done
				if tick() >= sw.startTime + wd.dur then
					-- Collect
					G.sect.xp = (G.sect.xp or 0) + wd.xp
					G.spiritStones = (G.spiritStones or 0) + wd.ss
					G.sectWork[wid] = nil
						addLog("Sect Work: "..wd.name.." complete!  +"..wd.xp.." XP  +SS "..wd.ss)
					checkSectRankUp()
					updateSectUI()
				else
					local rem = math.ceil((sw.startTime + wd.dur) - tick())
					addLog(wd.name..": in progress ("..fmtDur(rem).." left)")
				end
			else
				-- Start
				G.sectWork[wid] = {active=true, startTime=tick()}
				addLog("Started: "..wd.name.."  ("..fmtDur(wd.dur)..")")
			end
		end)

		table.insert(swCards, {wd=wd, wBtn=wBtn, pbFill=pbFill, timerLbl=timerLbl, leftBar=leftBar, nameLbl=nameLbl})
	end

	-- Update sect work cards on heartbeat (throttled)
	local _lastSwUpdate = 0
	RunService.Heartbeat:Connect(function()
		local now = tick()
		if now - _lastSwUpdate < 0.5 then return end
		_lastSwUpdate = now
		if G.sect.name == "None" then return end
		local rank = G.sect.rank or 1
		for _, sc in ipairs(swCards) do
			local wd = sc.wd
			local locked = rank < wd.rankReq
			local sw = G.sectWork[wd.id]
			if locked then
				sc.wBtn.Text = "Rank "..wd.rankReq
				sc.wBtn.TextColor3 = C.dim
				sc.wBtn.BackgroundColor3 = Color3.fromRGB(12,10,24)
				sc.pbFill.Size = UDim2.new(0,0,1,0)
				sc.timerLbl.Text = "Unlocks at Rank "..wd.rankReq
				sc.leftBar.BackgroundColor3 = C.border
			elseif sw and sw.active then
				local elapsed = now - sw.startTime
				local pct = math.min(elapsed / wd.dur, 1)
				sc.pbFill.Size = UDim2.new(pct,0,1,0)
				if pct >= 1 then
					sc.wBtn.Text = "COLLECT"
					sc.wBtn.TextColor3 = C.gold
					sc.wBtn.BackgroundColor3 = Color3.fromRGB(25,45,15)
					sc.timerLbl.Text = "READY!"
					sc.timerLbl.TextColor3 = C.green
					sc.leftBar.BackgroundColor3 = C.green
					stroke(sc.wBtn, C.gold, 1)
				else
					local rem = math.ceil(wd.dur - elapsed)
					sc.wBtn.Text = fmtDur(rem)
					sc.wBtn.TextColor3 = Color3.fromRGB(150,200,255)
					sc.wBtn.BackgroundColor3 = Color3.fromRGB(14,22,38)
					sc.timerLbl.Text = string.format("%.0f%% complete", pct*100)
					sc.timerLbl.TextColor3 = C.dim
					sc.leftBar.BackgroundColor3 = Color3.fromRGB(80,140,255)
					stroke(sc.wBtn, C.border, 0.8)
				end
			else
				sc.pbFill.Size = UDim2.new(0,0,1,0)
				sc.wBtn.Text = "START"
				sc.wBtn.TextColor3 = C.text
				sc.wBtn.BackgroundColor3 = Color3.fromRGB(18,14,36)
				sc.timerLbl.Text = ""
				sc.leftBar.BackgroundColor3 = C.accent
				stroke(sc.wBtn, C.border, 0.8)
			end
		end
	end)

	-- ── CONSTITUTIONS panel ──────────────────────────────────────────────────
	hline(p)
	lbl(p,"CONSTITUTIONS",13,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Special body refinements earned from fortunate story encounters. Persist through reincarnation.",11,C.dim)
	local conFrame=Instance.new("Frame"); conFrame.Size=UDim2.new(1,0,0,0); conFrame.AutomaticSize=Enum.AutomaticSize.Y
	conFrame.BackgroundTransparency=1; conFrame.Parent=p
	local conList=Instance.new("UIListLayout"); conList.Padding=UDim.new(0,6); conList.Parent=conFrame
	local noConLbl=lbl(conFrame,"No constitutions yet. Explore story paths to discover fortunate encounters.",12,C.dim)
	noConLbl.TextWrapped=true; noConLbl.Size=UDim2.new(1,0,0,32)
	local function refreshConstitutionUI()
		-- Clear old entries (keep noConLbl and conList)
		for _, child in ipairs(conFrame:GetChildren()) do
			if child ~= conList and child ~= noConLbl then child:Destroy() end
		end
		local cons = G.constitution or {}
		noConLbl.Visible = #cons == 0
		for _, con in ipairs(cons) do
			local rarityColors = {Common=C.dim, Rare=Color3.fromRGB(80,160,255), Epic=Color3.fromRGB(180,80,255), Legendary=Color3.fromRGB(255,200,50)}
			local rc = rarityColors[con.rarity] or C.text
			local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,0); card.AutomaticSize=Enum.AutomaticSize.Y
			card.BackgroundColor3=Color3.fromRGB(10,8,22); card.BorderSizePixel=0; corner(card,8); stroke(card,rc,1.5); card.Parent=conFrame
			local pp=Instance.new("UIPadding"); pp.PaddingTop=UDim.new(0,8); pp.PaddingBottom=UDim.new(0,8); pp.PaddingLeft=UDim.new(0,10); pp.PaddingRight=UDim.new(0,10); pp.Parent=card
			local ll=Instance.new("UIListLayout"); ll.Padding=UDim.new(0,3); ll.Parent=card
			local tl=lbl(card,con.icon.."  "..con.name.."  ["..con.rarity.."]",14,rc,Enum.Font.GothamBold)
			tl.Size=UDim2.new(1,0,0,18)
			local dl=lbl(card,con.desc,11,C.dim); dl.Size=UDim2.new(1,0,0,0); dl.AutomaticSize=Enum.AutomaticSize.Y; dl.TextWrapped=true
			local statStr="Qi +"..con.qiMult.."x  |  ATK x"..string.format("%.2f",con.atkMult).."  |  HP x"..string.format("%.2f",con.hpMult)
			local sl=lbl(card,statStr,11,Color3.fromRGB(120,230,145),Enum.Font.GothamBold); sl.Size=UDim2.new(1,0,0,14)
		end
	end
	refreshConstitutionUI()
	-- Refresh on heartbeat if constitutions change (throttled)
	local _lastConCount = -1
	RunService.Heartbeat:Connect(function()
		local n = #(G.constitution or {})
		if n ~= _lastConCount then
			_lastConCount = n
			refreshConstitutionUI()
			updateSectUI()
		end
	end)
end

do
	local p=tabPanels.gacha
	local XianData = require(game.ReplicatedStorage.XianData)
	lbl(p,"ELEMENTS",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Your elemental affinity, current element, weapon soul, and clan lineage.",13,C.dim,Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(p)
	lbl(p,"ELEMENTAL AFFINITY",13,Color3.fromRGB(180,210,255),Enum.Font.GothamBold)
	local affinityCard = Instance.new("Frame")
	affinityCard.Size = UDim2.new(1,0,0,74)
	affinityCard.BackgroundColor3 = Color3.fromRGB(9,7,20)
	corner(affinityCard,10); stroke(affinityCard,C.accent,1.5); affinityCard.Parent=p
	-- Left icon
	local afIcon = Instance.new("TextLabel"); afIcon.BackgroundTransparency=1
	afIcon.AnchorPoint=Vector2.new(0,0.5); afIcon.Position=UDim2.new(0,10,0.5,0)
	afIcon.Size=UDim2.new(0,44,0,44); afIcon.Font=Enum.Font.GothamBold; afIcon.TextSize=30
	afIcon.TextColor3=C.gold; afIcon.Text="?"; afIcon.Parent=affinityCard
	-- Right info
	local afName = Instance.new("TextLabel"); afName.BackgroundTransparency=1
	afName.Position=UDim2.new(0,60,0,8); afName.Size=UDim2.new(0.65,0,0,18)
	afName.Font=Enum.Font.GothamBold; afName.TextSize=15; afName.TextColor3=C.text
	afName.TextXAlignment=Enum.TextXAlignment.Left; afName.Text="Discovering..."; afName.Parent=affinityCard
	local afRarity = Instance.new("TextLabel"); afRarity.BackgroundTransparency=1
	afRarity.Position=UDim2.new(0,60,0,28); afRarity.Size=UDim2.new(0.65,0,0,14)
	afRarity.Font=Enum.Font.GothamBold; afRarity.TextSize=12; afRarity.TextColor3=C.dim
	afRarity.TextXAlignment=Enum.TextXAlignment.Left; afRarity.Text=""; afRarity.Parent=affinityCard
	local afBonus = Instance.new("TextLabel"); afBonus.BackgroundTransparency=1
	afBonus.Position=UDim2.new(0,60,0,44); afBonus.Size=UDim2.new(0.65,0,0,20)
	afBonus.Font=Enum.Font.Gotham; afBonus.TextSize=12; afBonus.TextColor3=Color3.fromRGB(160,220,160)
	afBonus.TextXAlignment=Enum.TextXAlignment.Left; afBonus.TextWrapped=true
	afBonus.Text="Roll chance bonus loading..."; afBonus.Parent=affinityCard
	-- Mult badge top-right
	local afMult = Instance.new("TextLabel"); afMult.BackgroundTransparency=1
	afMult.AnchorPoint=Vector2.new(1,0.5); afMult.Position=UDim2.new(1,-10,0.5,0)
	afMult.Size=UDim2.new(0,60,0,44); afMult.Font=Enum.Font.GothamBold; afMult.TextSize=16
	afMult.TextColor3=C.gold; afMult.TextXAlignment=Enum.TextXAlignment.Center
	afMult.Text=""; afMult.Parent=affinityCard
	-- Heartbeat updater for the affinity card
	RunService.Heartbeat:Connect(function()
		if not tabPanels.gacha.Visible then return end
		local af = G.elementAffinity
		if af then
			local rc = BL_RARITY_COLORS[af.rarity] or C.gold
			afIcon.Text = af.icon or "?"
			afIcon.TextColor3 = rc
			afName.Text = af.name or "Unknown"
			afName.TextColor3 = rc
			afRarity.Text = "["..( af.rarity or "?").."]"
			afRarity.TextColor3 = rc
			afBonus.Text = "+"..tostring(af.bonusPct or 10).."% roll chance  •  +"..string.format("%.2f",af.multBonus or 0).."x passive Qi"
			afMult.Text = "+"..string.format("%.2f",af.multBonus or 0).."x"
			afMult.TextColor3 = rc
			stroke(affinityCard, rc, 1.5)
		else
			afIcon.Text = "?"
			afName.Text = "Affinity not yet assigned"
			afRarity.Text = ""; afBonus.Text = "Assigned when you first spawn"; afMult.Text = ""
		end
	end)
	hline(p)

	-- ── CURRENT ELEMENT card (shows only the latest element, no history list) ──
	local curElemCard = Instance.new("Frame")
	curElemCard.Size = UDim2.new(1,0,0,68)
	curElemCard.BackgroundColor3 = Color3.fromRGB(9,7,20)
	corner(curElemCard,10); stroke(curElemCard,C.accent,1.5); curElemCard.Parent=p
	local curIcon = Instance.new("TextLabel"); curIcon.BackgroundTransparency=1
	curIcon.AnchorPoint=Vector2.new(0,0.5); curIcon.Position=UDim2.new(0,12,0.5,0)
	curIcon.Size=UDim2.new(0,44,0,44); curIcon.Font=Enum.Font.GothamBold; curIcon.TextSize=30
	curIcon.TextColor3=C.dim; curIcon.Text="?"; curIcon.Parent=curElemCard
	local curName = Instance.new("TextLabel"); curName.BackgroundTransparency=1
	curName.Position=UDim2.new(0,62,0,8); curName.Size=UDim2.new(0.6,0,0,18)
	curName.Font=Enum.Font.GothamBold; curName.TextSize=15; curName.TextColor3=C.text
	curName.TextXAlignment=Enum.TextXAlignment.Left; curName.Text="No element yet"; curName.Parent=curElemCard
	local curRarity = Instance.new("TextLabel"); curRarity.BackgroundTransparency=1
	curRarity.Position=UDim2.new(0,62,0,28); curRarity.Size=UDim2.new(0.6,0,0,14)
	curRarity.Font=Enum.Font.GothamBold; curRarity.TextSize=12; curRarity.TextColor3=C.dim
	curRarity.TextXAlignment=Enum.TextXAlignment.Left; curRarity.Text="Roll to discover your element"; curRarity.Parent=curElemCard
	local curMult = Instance.new("TextLabel"); curMult.BackgroundTransparency=1
	curMult.AnchorPoint=Vector2.new(1,0.5); curMult.Position=UDim2.new(1,-10,0.5,0)
	curMult.Size=UDim2.new(0,60,0,40); curMult.Font=Enum.Font.GothamBold; curMult.TextSize=16
	curMult.TextColor3=C.gold; curMult.TextXAlignment=Enum.TextXAlignment.Center
	curMult.Text=""; curMult.Parent=curElemCard
	local curCount = Instance.new("TextLabel"); curCount.BackgroundTransparency=1
	curCount.Position=UDim2.new(0,62,0,44); curCount.Size=UDim2.new(0.55,0,0,14)
	curCount.Font=Enum.Font.Gotham; curCount.TextSize=11; curCount.TextColor3=C.dim
	curCount.TextXAlignment=Enum.TextXAlignment.Left; curCount.Text=""; curCount.Parent=curElemCard

	local function updateCurrentElementCard()
		if not G.elements or #G.elements == 0 then
			curIcon.Text="?"; curIcon.TextColor3=C.dim
			curName.Text="No element yet"; curName.TextColor3=C.text
			curRarity.Text="Roll to discover your element"; curRarity.TextColor3=C.dim
			curMult.Text=""; curCount.Text=""
			stroke(curElemCard,C.accent,1.5); return
		end
		-- Resolve latest element
		local latestId = G.elements[#G.elements]
		local XianDataR = require(game.ReplicatedStorage.XianData)
		local allPools = {}
		for _, el in ipairs(XianSystems.ELEMENTS or {}) do allPools[el.id]=el end
		for _, el in ipairs(XianDataR.EXTRA_ELEMENTS or {}) do allPools[el.id]=el end
		for _, el in ipairs(XianDataR.DEMONIC_ELEMENTS or {}) do allPools[el.id]=el end
		local el = type(latestId)=="table" and latestId or allPools[tostring(latestId)]
		if not el then return end
		local rc = BL_RARITY_COLORS[el.rarity] or C.gold
		curIcon.Text=el.icon or "?"; curIcon.TextColor3=rc
		curName.Text=el.name; curName.TextColor3=rc
		curRarity.Text="["..el.rarity.."]"; curRarity.TextColor3=rc
		curMult.Text="+"..tostring(el.multBonus).."x"; curMult.TextColor3=rc
		curCount.Text="Total collected: "..#G.elements
		stroke(curElemCard,rc,2)
	end
	updateCurrentElementCard()

	-- ── SPINNING GACHA DISPLAY ───────────────────────────────────────────────
	-- A cycling display that spins through elements before landing on the result
	local gachaFrame = Instance.new("Frame")
	gachaFrame.Size = UDim2.new(1,0,0,110)
	gachaFrame.BackgroundColor3 = Color3.fromRGB(6,4,16)
	gachaFrame.ClipsDescendants = true; gachaFrame.Visible = false
	corner(gachaFrame,12); stroke(gachaFrame,C.accent,2); gachaFrame.Parent=p
	-- Spinning icon (large, centered)
	local spinIcon = Instance.new("TextLabel"); spinIcon.BackgroundTransparency=1
	spinIcon.AnchorPoint=Vector2.new(0.5,0.5); spinIcon.Position=UDim2.new(0.5,0,0.42,0)
	spinIcon.Size=UDim2.new(0,80,0,60); spinIcon.Font=Enum.Font.GothamBold; spinIcon.TextSize=44
	spinIcon.TextColor3=C.gold; spinIcon.TextXAlignment=Enum.TextXAlignment.Center
	spinIcon.Text="?"; spinIcon.Parent=gachaFrame
	-- Rolling label
	local spinLabel = Instance.new("TextLabel"); spinLabel.BackgroundTransparency=1
	spinLabel.AnchorPoint=Vector2.new(0.5,1); spinLabel.Position=UDim2.new(0.5,0,1,-6)
	spinLabel.Size=UDim2.new(0.9,0,0,20); spinLabel.Font=Enum.Font.GothamBold; spinLabel.TextSize=13
	spinLabel.TextColor3=C.dim; spinLabel.TextXAlignment=Enum.TextXAlignment.Center
	spinLabel.Text="Rolling..."; spinLabel.Parent=gachaFrame
	-- Glow bar at bottom
	local spinGlow = Instance.new("Frame"); spinGlow.Size=UDim2.new(0,0,0,3)
	spinGlow.AnchorPoint=Vector2.new(0.5,1); spinGlow.Position=UDim2.new(0.5,0,1,0)
	spinGlow.BackgroundColor3=C.gold; spinGlow.BorderSizePixel=0; spinGlow.Parent=gachaFrame

	-- updateCollectionUI is a no-op stub (no history box shown)
	local function updateCollectionUI() end

	local _rollLocked = false
	local function applyElement(el, corruptTag)
		table.insert(G.elements, el.id)
		G.artifactMultBonus = (G.artifactMultBonus or 0) + (el.multBonus or 0)
		if el.stat=="qi" then G.qiMax=(G.qiMax or 0)+(el.bonus or 0)
		elseif el.stat=="hp" then G.hpMax=(G.hpMax or 50)+(el.bonus or 0); G.hp=math.min((G.hp or 50)+(el.bonus or 0),G.hpMax) end
		addLog("Element: "..el.name.."  ["..el.rarity.."]"..(corruptTag or "").."  +"..tostring(el.multBonus or 0).."x")
		updateCurrentElementCard()
		pcall(refreshUpgradeUI); pcall(updateArt)
		pcall(saveG)
	end

	-- Shared spin function used by ALL roll types (elements, bloodline, clan, weapon)
	local function doSpinReveal(pool, resultEl, resultCol, resultLabel, onApply)
		if _rollLocked then return end
		_rollLocked = true
		gachaFrame.Visible = true
		stroke(gachaFrame, resultCol, 2)
		tw(gachaFrame,{BackgroundColor3=Color3.fromRGB(6,4,16)},0)
		spinIcon.TextColor3 = C.dim; spinLabel.TextColor3 = C.dim
		spinIcon.Text = "?"; spinLabel.Text = "Rolling..."
		local spinTime = 3.0; local elapsed = 0; local interval = 0.06
		task.spawn(function()
			while elapsed < spinTime do
				local delay = math.min(0.3, interval + elapsed * 0.05)
				if pool and #pool > 0 then
					local randEl = pool[math.random(1, #pool)]
					if randEl then
						local rc2 = BL_RARITY_COLORS[(randEl.rarity or resultEl.rarity)] or C.gold
						local icon = randEl.icon or randEl.name and randEl.name:sub(1,2) or "?"
						spinIcon.Text = icon; spinIcon.TextColor3 = rc2
						spinLabel.Text = randEl.name or ""; spinLabel.TextColor3 = rc2
						tw(spinGlow,{Size=UDim2.new(math.random(30,90)/100,0,0,3),BackgroundColor3=rc2},delay*0.7)
					end
				end
				task.wait(delay); elapsed = elapsed + delay
			end
			-- Reveal result
			local icon = resultEl.icon or (resultEl.name and resultEl.name:sub(1,2)) or "?"
			spinIcon.Text = icon; spinIcon.TextColor3 = resultCol
			spinLabel.Text = resultLabel; spinLabel.TextColor3 = resultCol
			tw(spinGlow,{Size=UDim2.new(1,0,0,3),BackgroundColor3=resultCol},0.25)
			tw(gachaFrame,{BackgroundColor3=resultCol:Lerp(Color3.new(0,0,0),0.82)},0.25)
			task.wait(1.2)
			if onApply then onApply() end
			task.wait(0.4)
			tw(gachaFrame,{BackgroundColor3=Color3.fromRGB(6,4,16)},0.35)
			task.wait(0.4)
			gachaFrame.Visible = false
			_rollLocked = false
		end)
	end

	local function showRollResult(el)
		local isDemonic = el.isCorrupt or el.isDemonic or false
		local displayCol = (isDemonic and G.path=="demon") and Color3.fromRGB(220,60,60) or (el.rarityColor or BL_RARITY_COLORS[el.rarity] or C.gold)
		local corruptTag = (isDemonic and G.path=="demon") and "  [CORRUPT]" or ""
		local pool = XianSystems.ELEMENTS or {}
		doSpinReveal(pool, el, displayCol, el.name.."  ["..el.rarity.."]"..corruptTag, function()
			applyElement(el, corruptTag)
		end)
	end
	local rollBtn=btn(p,"ROLL FOR ELEMENT  (50 Robux)",C.gold,Color3.fromRGB(6,4,14),14)
	rollBtn.Size=UDim2.new(1,0,0,46)
	rollBtn.MouseButton1Click:Connect(function()
		if XianSystems.ROLL_PRODUCT_ID==0 then addLog("Set ROLL_PRODUCT_ID to enable Robux rolls."); return end
		MarketplaceService:PromptProductPurchase(player,XianSystems.ROLL_PRODUCT_ID)
	end)
	local freeRollBtn=btn(p,"REDEEM FREE ROLL",Color3.fromRGB(20,14,6),C.green,13)
	freeRollBtn.Size=UDim2.new(1,0,0,34); freeRollBtn.Visible=false
	freeRollBtn.MouseButton1Click:Connect(function()
		if G.pendingFreeRolls<=0 then return end
		G.pendingFreeRolls=G.pendingFreeRolls-1; freeRollBtn.Visible=(G.pendingFreeRolls>0)
		if requestFreeRoll then requestFreeRoll:FireServer() end
	end)

	local eRerollLbl = lbl(p,"Element Rerolls: 0  (earn via Quests & Codes)",13,C.dim)
	local ePityLbl = lbl(p,"✦ FREE PITY: 0 / 10 rolls  (Rare+ guaranteed at 10)",13,Color3.fromRGB(255,200,80))
	local eRerollBtn = btn(p,"↺  USE ELEMENT REROLL  (costs 1)",Color3.fromRGB(20,28,40),C.dim,13)
	eRerollBtn.Size = UDim2.new(1,0,0,38)
	local ePathLbl = lbl(p,"",12,Color3.fromRGB(180,120,120))
	local function updateERerollDisplay()
		local isDemon = G.path=="demon"
		local pityAt = 10
		local pityCount = G.elementPityCount or 0
		eRerollLbl.Text = "Element Rerolls: "..tostring(G.elementRerolls or 0).."  (earn via Quests & Codes)"
		ePityLbl.Text = "PITY: "..pityCount.." / "..pityAt.." rolls  (Rare+ guaranteed at "..pityAt.." - free!)"
		ePityLbl.TextColor3 = pityCount >= pityAt-1 and Color3.fromRGB(255,220,50) or Color3.fromRGB(180,200,120)
		eRerollBtn.TextColor3 = (G.elementRerolls or 0)>0 and (isDemon and Color3.fromRGB(255,80,80) or Color3.fromRGB(100,220,255)) or C.dim
		eRerollBtn.BackgroundColor3 = isDemon and Color3.fromRGB(30,8,8) or Color3.fromRGB(20,28,40)
		eRerollBtn.Text = isDemon and "ROLL CORRUPT ELEMENT  (costs 1)" or "USE ELEMENT REROLL  (costs 1)"
		-- Demon path warning label (red, prominent)
		if isDemon then
			ePathLbl.Text = "DEMON PATH: You only access the Corrupt Element pool."
			ePathLbl.TextColor3 = Color3.fromRGB(220,60,60)
		else
			ePathLbl.Text = ""
		end
	end
	updateERerollDisplay()
	local _eRerollPending = false
	eRerollBtn.MouseButton1Click:Connect(function()
		if _rollLocked then addLog("Still animating — wait a moment."); return end
		if (G.elementRerolls or 0)<=0 then
			addLog("No element rerolls! Earn them from Quests or Codes."); return
		end

		-- Perform the roll to preview rarity before confirming
		local XianDataPity = require(game.ReplicatedStorage.XianData)
		local pityAt = XianDataPity.ELEMENT_PITY and XianDataPity.ELEMENT_PITY.pityAt or 10
		local isPity = (G.elementPityCount or 0) + 1 >= pityAt
		local el = XianSystems.rollElement(G)
		if not el then return end

		-- Pity override before confirmation
		if isPity then
			local PITY_MIN = {Rare=true,Epic=true,Transcendent=true,Celestial=true,Legendary=true,Mythic=true,Divine=true}
			local attempts = 0
			while not PITY_MIN[el.rarity] and attempts < 30 do
				el = XianSystems.rollElement(G); attempts = attempts + 1
			end
		end

		-- Rare+ confirmation dialog
		local RARE_PLUS = {Rare=true,Epic=true,Transcendent=true,Celestial=true,Legendary=true,Mythic=true,Divine=true}
		local function commitRoll()
			G.elementRerolls = G.elementRerolls - 1
			G.elementPityCount = (G.elementPityCount or 0) + 1
			if isPity then G.elementPityCount = 0; addLog("PITY TRIGGERED! Guaranteed Rare+") end
			showRollResult(el)
			local tag = G.path=="demon" and " [CORRUPT]" or ""
			local pityStr = isPity and " PITY" or (" ("..G.elementPityCount.."/"..pityAt..")")
			addLog("Element Roll: "..el.icon.." "..el.name.." ["..el.rarity.."]"..tag..pityStr)
			updateERerollDisplay()
		end

		if RARE_PLUS[el.rarity] then
			-- Show confirmation overlay
			if _eRerollPending then return end
			_eRerollPending = true
			local confirmFrame = Instance.new("Frame")
			confirmFrame.Size = UDim2.new(1,0,0,90)
			confirmFrame.BackgroundColor3 = Color3.fromRGB(10,6,24)
			confirmFrame.ZIndex = 50
			corner(confirmFrame,10); stroke(confirmFrame, Color3.fromRGB(200,160,40), 1.5)
			confirmFrame.Parent = p

			local rarCol = BL_RARITY_COLORS[el.rarity] or C.gold
			local cLbl = Instance.new("TextLabel"); cLbl.BackgroundTransparency=1
			cLbl.Size=UDim2.new(1,0,0,40); cLbl.Font=Enum.Font.GothamBold; cLbl.TextSize=14
			cLbl.TextColor3=rarCol; cLbl.TextXAlignment=Enum.TextXAlignment.Center
			cLbl.Text="! "..el.rarity:upper().." ELEMENT INCOMING !  "..el.icon.." "..el.name
			cLbl.ZIndex=51; cLbl.Parent=confirmFrame

			local btnRow = Instance.new("Frame"); btnRow.BackgroundTransparency=1
			btnRow.Size=UDim2.new(1,-16,0,32); btnRow.Position=UDim2.new(0,8,0,48)
			btnRow.ZIndex=51; btnRow.Parent=confirmFrame
			local brl = Instance.new("UIListLayout"); brl.FillDirection=Enum.FillDirection.Horizontal
			brl.Padding=UDim.new(0,8); brl.Parent=btnRow

			local yesBtn = btn(btnRow,"CLAIM IT",Color3.fromRGB(20,50,20),C.green,13)
			yesBtn.Size=UDim2.new(0.5,-4,1,0); yesBtn.ZIndex=52
			local noBtn  = btn(btnRow,"CANCEL",Color3.fromRGB(40,10,10),C.red,13)
			noBtn.Size=UDim2.new(0.5,-4,1,0); noBtn.ZIndex=52

			yesBtn.MouseButton1Click:Connect(function()
				_eRerollPending=false; confirmFrame:Destroy(); commitRoll()
			end)
			noBtn.MouseButton1Click:Connect(function()
				_eRerollPending=false; confirmFrame:Destroy()
				addLog("Roll cancelled.")
			end)
		else
			commitRoll()
		end
	end)
	RunService.Heartbeat:Connect(function() updateERerollDisplay() end)

	do
		local elRatesFrame = Instance.new("Frame"); elRatesFrame.Size=UDim2.new(1,0,0,0); elRatesFrame.AutomaticSize=Enum.AutomaticSize.Y; elRatesFrame.BackgroundTransparency=1; elRatesFrame.Parent=p
		local elRatesLayout = Instance.new("UIListLayout"); elRatesLayout.Parent=elRatesFrame
		local regularItems, corruptItems = {}, {}
		for _, el in ipairs(XianSystems.ELEMENTS) do
			table.insert(regularItems, {name=el.name, rarity=el.rarity, rarityColor=el.rarityColor, icon=el.icon, extra=el.stat and (el.stat.."+"..(el.bonus or 0)) or ""})
		end
		local XianDataE = require(game.ReplicatedStorage.XianData)
		for _, el in ipairs(XianDataE.DEMONIC_ELEMENTS or {}) do
			-- Corrupt elements always render in red tones in the rates list
			local corruptCol = el.rarityColor and el.rarityColor:Lerp(Color3.fromRGB(200,40,40),0.5) or Color3.fromRGB(200,60,60)
			table.insert(corruptItems, {name=el.name, rarity=el.rarity, rarityColor=corruptCol, icon=el.icon, extra=el.stat and (el.stat.."+"..(el.bonus or 0)) or ""})
		end
		-- Rarity legend - always visible, shows all rarities Common to Divine
		local EL_WEIGHTS = {Common=40,Uncommon=28,Rare=16,Epic=8,Transcendent=4,Celestial=2,Legendary=1,Mythic=0.5,Divine=0.05}
		makeRarityLegend(elRatesFrame, EL_WEIGHTS, "Element Rarities  (Common → Divine)")
		local regDrop = Instance.new("Frame"); regDrop.Size=UDim2.new(1,0,0,0); regDrop.AutomaticSize=Enum.AutomaticSize.Y; regDrop.BackgroundTransparency=1; regDrop.Parent=elRatesFrame
		makeRatesDropdown(regDrop, regularItems, "All Elements by Rarity")
		local corrDrop = Instance.new("Frame"); corrDrop.Size=UDim2.new(1,0,0,0); corrDrop.AutomaticSize=Enum.AutomaticSize.Y; corrDrop.BackgroundTransparency=1; corrDrop.Visible=false; corrDrop.Parent=elRatesFrame
		makeRatesDropdown(corrDrop, corruptItems, "Corrupt Element Rates  (demon pool)")
		RunService.Heartbeat:Connect(function()
			local d = G.path=="demon"
			regDrop.Visible = not d
			corrDrop.Visible = d
		end)
	end
	do
		local XianData = require(game.ReplicatedStorage.XianData)
		local wItems = {}
		for _, w in ipairs(XianData.WEAPONS) do
			local rc = w.rarityColor or C.dim
			local extra = w.weaponType or ""
			table.insert(wItems, {name=w.name, rarity=w.rarity, rarityColor=rc, icon=nil, extra=extra})
		makeRatesDropdown(p, wItems, "Weapon Rates")
	end
	task.spawn(function()
		task.wait(6)
		if rollGranted then rollGranted.OnClientEvent:Connect(function(el) showRollResult(el) end) end
		if freeRollGranted then freeRollGranted.OnClientEvent:Connect(function(el) showRollResult(el) end) end
	end)
	G._gachaFreeRollBtn=freeRollBtn
	G._updateCollectionUI=updateCollectionUI

	hline(p)
	lbl(p,"WEAPON AFFINITY",13,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Each cultivator has a weapon soul. Roll to discover yours.",10,C.dim)
	local wpCard=Instance.new("Frame"); wpCard.Size=UDim2.new(1,0,0,54); wpCard.BackgroundColor3=C.panel; corner(wpCard,8); stroke(wpCard,C.gold,1); wpCard.Parent=p
	local wpIcon=lbl(wpCard,"兵",22,C.gold,Enum.Font.GothamBold); wpIcon.Position=UDim2.new(0,8,0.5,-12); wpIcon.Size=UDim2.new(0,28,0,26)
	local wpName=lbl(wpCard,"No Weapon Affinity",13,C.text,Enum.Font.GothamBold); wpName.Position=UDim2.new(0,42,0,7); wpName.Size=UDim2.new(0.55,0,0,16)
	local wpRarity=lbl(wpCard,"Roll to discover",10,C.dim); wpRarity.Position=UDim2.new(0,42,0,25); wpRarity.Size=UDim2.new(0.55,0,0,12)
	local wpMult=lbl(wpCard,"+0 Mult",11,C.green,Enum.Font.GothamBold); wpMult.AnchorPoint=Vector2.new(1,0.5); wpMult.Position=UDim2.new(1,-8,0.5,0); wpMult.Size=UDim2.new(0.22,0,0,36); wpMult.TextXAlignment=Enum.TextXAlignment.Center; wpMult.TextWrapped=true
	local function updateWeaponDisplay()
		local w=G.weapon
		if w then
			wpIcon.Text=w.icon or "兵"
			wpName.Text=w.name; wpName.TextColor3=w.rarityColor or C.text
			wpRarity.Text="["..w.rarity.."]"
			wpMult.Text="+"..tostring(w.multBonus).." Mult"
		end
	end
	updateWeaponDisplay()
	RunService.Heartbeat:Connect(function() updateWeaponDisplay() end)
	local wpRerollLbl=lbl(p,"Weapon Rerolls: 1  (earn via Quests)",11,C.dim)
	RunService.Heartbeat:Connect(function() wpRerollLbl.Text="Weapon Rerolls: "..(G.weaponRerolls or 0).."  (earn via Quests)" end)
	local wpRollBtn=btn(p,"ROLL WEAPON SOUL  (free first roll)",C.accent,Color3.new(1,1,1),13)
	wpRollBtn.Size=UDim2.new(1,0,0,40)
	wpRollBtn.MouseButton1Click:Connect(function()
		if _rollLocked then addLog("Still animating..."); return end
		if (G.weaponRerolls or 0)<=0 then addLog("No weapon rerolls! Earn from quests."); return end
		G.weaponRerolls=G.weaponRerolls-1
		local w=XianSystems.rollWeapon(G)
		if w then
			local rc = BL_RARITY_COLORS[w.rarity] or C.gold
			local spinPool = {}; local XianDataW=require(game.ReplicatedStorage.XianData)
			for _,wp in ipairs(XianDataW.WEAPONS or {}) do table.insert(spinPool,{name=wp.name,rarity=wp.rarity}) end
			doSpinReveal(spinPool,{name=w.name,rarity=w.rarity},rc,w.name.."  ["..w.rarity.."]  +"..w.multBonus.."x", function()
				G.weapon=w; G.artifactMultBonus=(G.artifactMultBonus or 0)+(w.multBonus or 0)
				updateWeaponDisplay(); addLog("Weapon Soul: "..w.name.." ["..w.rarity.."]  +"..w.multBonus.." Mult")
				recalcMult()
			end)
		end
	end)



	-- ══ CLAN SECTION (merged into Bloodline tab) ═════════════════════════════
	hline(p)
	lbl(p,"CLAN AFFILIATION",15,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p, "Your martial lineage. Clans grant Qi bonuses and weapon synergies.", 12, C.dim)
	hline(p)

	-- Clan roll odds dropdown — built from CLAN_WEIGHTS per rarity
	do
		local CLAN_W = XianSystems.CLAN_WEIGHTS or {Common=55.89,Uncommon=25,Rare=10,Epic=5,Transcendent=2.5,Celestial=1,Legendary=0.5}
		-- Count clans per rarity so we can show per-clan odds
		local rarityCounts = {}
		for _, c in ipairs(XianSystems.CLANS) do
			rarityCounts[c.rarity] = (rarityCounts[c.rarity] or 0) + 1
		end
		local clanItems = {}
		for _, c in ipairs(XianSystems.CLANS) do
			local poolWeight  = CLAN_W[c.rarity] or 0
			local count       = rarityCounts[c.rarity] or 1
			local perClanPct  = poolWeight / count
			local rc          = BL_RARITY_COLORS[c.rarity] or C.dim
			table.insert(clanItems, {
				name       = c.name,
				rarity     = c.rarity,
				rarityColor= rc,
				icon       = c.icon or "族",
				extra      = string.format("%.2f%%", perClanPct),
			})
		end
		makeRatesDropdown(p, clanItems, "Clan Roll Odds")
	end

	-- Current clan card
	local clanCard=Instance.new("Frame"); clanCard.Size=UDim2.new(1,0,0,82); clanCard.BackgroundColor3=C.panel; corner(clanCard,10); stroke(clanCard,C.dim,1); clanCard.Parent=p
	local clanIcon=Instance.new("TextLabel"); clanIcon.AnchorPoint=Vector2.new(0,0.5); clanIcon.Position=UDim2.new(0,10,0.5,0); clanIcon.Size=UDim2.new(0,36,0,36); clanIcon.BackgroundTransparency=1; clanIcon.Font=Enum.Font.GothamBold; clanIcon.TextSize=20; clanIcon.TextColor3=C.dim; clanIcon.Text="族"; clanIcon.Parent=clanCard
	local clanName=Instance.new("TextLabel"); clanName.BackgroundTransparency=1; clanName.Position=UDim2.new(0,52,0,6); clanName.Size=UDim2.new(0.6,0,0,16); clanName.Font=Enum.Font.GothamBold; clanName.TextSize=13; clanName.TextColor3=C.text; clanName.TextXAlignment=Enum.TextXAlignment.Left; clanName.Text="No Clan - Roll First"; clanName.Parent=clanCard
	local clanRare=Instance.new("TextLabel"); clanRare.BackgroundTransparency=1; clanRare.Position=UDim2.new(0,52,0,24); clanRare.Size=UDim2.new(0.6,0,0,12); clanRare.Font=Enum.Font.GothamBold; clanRare.TextSize=11; clanRare.TextColor3=C.dim; clanRare.TextXAlignment=Enum.TextXAlignment.Left; clanRare.Text=""; clanRare.Parent=clanCard
	local clanStat=Instance.new("TextLabel"); clanStat.BackgroundTransparency=1; clanStat.Position=UDim2.new(0,52,0,38); clanStat.Size=UDim2.new(0.6,0,0,12); clanStat.Font=Enum.Font.Gotham; clanStat.TextSize=11; clanStat.TextColor3=C.stone; clanStat.TextXAlignment=Enum.TextXAlignment.Left; clanStat.Text=""; clanStat.Parent=clanCard
	local clanSpec=Instance.new("TextLabel"); clanSpec.BackgroundTransparency=1; clanSpec.Position=UDim2.new(0,52,0,52); clanSpec.Size=UDim2.new(0.6,0,0,22); clanSpec.Font=Enum.Font.Gotham; clanSpec.TextSize=10; clanSpec.TextColor3=C.dim; clanSpec.TextXAlignment=Enum.TextXAlignment.Left; clanSpec.TextWrapped=true; clanSpec.Text=""; clanSpec.Parent=clanCard

	local function refreshClanCard()
		local cl = G.clan
		if not cl then return end
		local rc = BL_RARITY_COLORS[cl.rarity] or C.dim
		clanIcon.Text = cl.icon or "Clan"; clanIcon.TextColor3 = rc
		clanName.Text = cl.name; clanName.TextColor3 = rc
		clanRare.Text = "["..cl.rarity.."]  "..((cl.weaponType or ""):upper()); clanRare.TextColor3 = rc
		clanStat.Text = "+"..tostring(cl.qiMult or 0).."x Qi  |  HP x"..tostring(cl.vitalMult or 1)
		clanSpec.Text = cl.specialAbility and ("★ "..(cl.specialAbility.name or cl.specialAbility.desc or "Special")) or "No special ability"
		stroke(clanCard, rc, 1.5)
	end
	refreshClanCard()

	local clanRerollsLbl = lbl(p, "Clan Rerolls: 0  (earn via Quests)", 11, C.dim)
	local clanRollBtn = btn(p, "⚄  ROLL FOR CLAN", C.accent, Color3.new(1,1,1), 14)
	clanRollBtn.Size = UDim2.new(1,0,0,44)
	local clanRerollBtn = btn(p, "↺  USE REROLL  (costs 1)", Color3.fromRGB(30,20,50), C.dim, 12)
	clanRerollBtn.Size = UDim2.new(1,0,0,34)

	local function updateClanRerollDisplay()
		clanRerollsLbl.Text = "Clan Rerolls: "..tostring(G.clanRerolls or 0).."  (earn via Quests)"
		clanRerollBtn.TextColor3 = (G.clanRerolls or 0)>0 and Color3.fromRGB(180,130,255) or C.dim
	end
	updateClanRerollDisplay()

	local function rollClan()
		if _rollLocked then addLog("Still animating..."); return end
		local CLAN_WEIGHT_LIST = {{"Common",55.89},{"Uncommon",25},{"Rare",10},{"Epic",5},{"Transcendent",2.5},{"Celestial",1},{"Legendary",0.5},{"Mythic",0.1},{"Divine",0.01}}
		local total=0; for _,v in ipairs(CLAN_WEIGHT_LIST) do total=total+v[2] end
		local r=RNG:NextNumber()*total; local cum=0; local chosenRarity="Common"
		for _,v in ipairs(CLAN_WEIGHT_LIST) do cum=cum+v[2]; if r<=cum then chosenRarity=v[1]; break end end
		local pool={}; for _,c in ipairs(XianSystems.CLANS) do if c.rarity==chosenRarity then table.insert(pool,c) end end
		if #pool==0 then for _,c in ipairs(XianSystems.CLANS) do table.insert(pool,c) end end
		local picked = pool[RNG:NextInteger(1,#pool)]
		local rc = BL_RARITY_COLORS[picked.rarity] or C.gold
		local spinPool = {}; for _,c in ipairs(XianSystems.CLANS) do table.insert(spinPool,{icon=c.icon or "族",name=c.name,rarity=c.rarity}) end
		doSpinReveal(spinPool, {icon=picked.icon or "族",name=picked.name,rarity=picked.rarity}, rc,
			picked.name.."  ["..picked.rarity.."]", function()
				G.clan = picked
				refreshClanCard(); updateClanRerollDisplay()
				addLog("Clan: "..picked.name.."  ["..picked.rarity.."]")
				recalcMult()
			end)
	end

	clanRollBtn.MouseButton1Click:Connect(function()
		if G.clan then addLog("Already have a clan! Use rerolls to change."); return end
		rollClan()
	end)
	clanRerollBtn.MouseButton1Click:Connect(function()
		if (G.clanRerolls or 0)<=0 then addLog("No clan rerolls!"); return end
		G.clanRerolls = G.clanRerolls - 1
		rollClan()
	end)

	RunService.Heartbeat:Connect(function() updateClanRerollDisplay() end)
end
do
	local p=tabPanels.reincarnation
	lbl(p,"REINCARNATION",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Reach Immortal Stage III to REINCARNATE. Each life adds a permanent multiplier.",12,C.dim)
	hline(p)
	local reqCard=Instance.new("Frame"); reqCard.Size=UDim2.new(1,0,0,58); reqCard.BackgroundColor3=C.panel; corner(reqCard,8); stroke(reqCard); reqCard.Parent=p
	local _initMaj = XianSystems.getReincReq(G.reincarnations)
	local _initName = (MAJOR_REALMS and MAJOR_REALMS[_initMaj+1] and MAJOR_REALMS[_initMaj+1].name) or ("Realm ".._initMaj)
	local reqLbl=Instance.new("TextLabel"); reqLbl.BackgroundTransparency=1; reqLbl.TextSize=12; reqLbl.Font=Enum.Font.GothamBold; reqLbl.TextColor3=C.text; reqLbl.TextXAlignment=Enum.TextXAlignment.Left; reqLbl.Position=UDim2.new(0,10,0,7); reqLbl.Size=UDim2.new(1,-20,0,16); reqLbl.Text="Requirement: ".._initName.." (Major ".._initMaj..")"; reqLbl.Parent=reqCard
	local reqStatus=Instance.new("TextLabel"); reqStatus.BackgroundTransparency=1; reqStatus.TextSize=14; reqStatus.Font=Enum.Font.Gotham; reqStatus.TextColor3=C.red; reqStatus.TextXAlignment=Enum.TextXAlignment.Left; reqStatus.Position=UDim2.new(0,10,0,26); reqStatus.Size=UDim2.new(1,-20,0,14); reqStatus.Text="Not yet eligible"; reqStatus.Parent=reqCard
	local reincCountLbl=Instance.new("TextLabel"); reincCountLbl.BackgroundTransparency=1; reincCountLbl.TextSize=13; reincCountLbl.Font=Enum.Font.Gotham; reincCountLbl.TextColor3=C.dim; reincCountLbl.TextXAlignment=Enum.TextXAlignment.Left; reincCountLbl.Position=UDim2.new(0,10,0,42); reincCountLbl.Size=UDim2.new(1,-20,0,12); reincCountLbl.Text="REINCARNATIONS: 0  |  RP: 0  |  Reinc Mult: +0.00"; reincCountLbl.Parent=reqCard
	G._reincReqStatus = reqStatus; G._reincCountLbl = reincCountLbl; G._reincReqLbl = reqLbl  -- stashed for cross-block access
	local talCard=Instance.new("Frame"); talCard.Size=UDim2.new(1,0,0,58); talCard.BackgroundColor3=C.panel; corner(talCard,8); stroke(talCard,C.gold,1); talCard.Parent=p
	local talTitle=lbl(talCard,"TALENT",13,C.gold,Enum.Font.GothamBold); talTitle.Position=UDim2.new(0,10,0,4); talTitle.Size=UDim2.new(0.55,0,0,16)
	local talValLbl=lbl(talCard,"-- / 10000",16,Color3.fromRGB(255,220,100),Enum.Font.GothamBold); talValLbl.Position=UDim2.new(0,10,0,22); talValLbl.Size=UDim2.new(0.55,0,0,20)
	local talNameLbl=lbl(talCard,"",11,C.dim); talNameLbl.Position=UDim2.new(0,10,0,42); talNameLbl.Size=UDim2.new(0.55,0,0,13)
	-- Right side: just the multiplier number, no bar
	local talMultLbl=lbl(talCard,"",22,Color3.fromRGB(255,200,80),Enum.Font.GothamBold)
	talMultLbl.AnchorPoint=Vector2.new(1,0.5); talMultLbl.Position=UDim2.new(1,-8,0.5,0)
	talMultLbl.Size=UDim2.new(0.38,0,0,40); talMultLbl.TextXAlignment=Enum.TextXAlignment.Center; talMultLbl.TextWrapped=true
	RunService.Heartbeat:Connect(function()
		local t=G.talent or 0
		talValLbl.Text=tostring(t).." / 10000"
		talNameLbl.Text=getTalentName(t)
		local tm = G.talentMult or 1.0
		-- Show as e.g. "25x" not "x25.0000"
		talMultLbl.Text=string.format("%.0f",tm).."x"
		talMultLbl.TextColor3 = tm>=10 and Color3.fromRGB(255,100,255) or tm>=3 and Color3.fromRGB(255,200,50) or C.gold
	end)

	-- ── Cutscene helper: fullscreen overlay for Nirvana and Reincarnation ─────
	-- mode: "nirvana" = purple dissolution void
	--       "reinc"   = white flash → path color radiance → new life
	local function playCutscene(mode, pathColor, onComplete)
		local cs = Instance.new("ScreenGui")
		cs.Name = "XianCutscene"; cs.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		cs.DisplayOrder = 998; cs.ResetOnSpawn = false; cs.IgnoreGuiInset = true
		cs.Parent = game.Players.LocalPlayer.PlayerGui

		local bg2 = Instance.new("Frame"); bg2.Size=UDim2.new(1,0,1,0)
		bg2.BackgroundColor3 = mode=="nirvana" and Color3.fromRGB(8,0,18) or Color3.fromRGB(0,0,0)
		bg2.BackgroundTransparency=1; bg2.BorderSizePixel=0; bg2.ZIndex=1; bg2.Parent=cs

		-- Central glow orb
		local orb = Instance.new("Frame"); orb.Size=UDim2.new(0,60,0,60)
		orb.AnchorPoint=Vector2.new(0.5,0.5); orb.Position=UDim2.new(0.5,0,0.5,0)
		orb.BackgroundColor3 = mode=="nirvana" and Color3.fromRGB(180,60,255) or (pathColor or Color3.fromRGB(255,255,255))
		orb.BackgroundTransparency=0; orb.BorderSizePixel=0; orb.ZIndex=5; orb.Parent=cs
		local orbC=Instance.new("UICorner"); orbC.CornerRadius=UDim.new(1,0); orbC.Parent=orb

		-- Ring 1
		local ring1=Instance.new("Frame"); ring1.Size=UDim2.new(0,80,0,80)
		ring1.AnchorPoint=Vector2.new(0.5,0.5); ring1.Position=UDim2.new(0.5,0,0.5,0)
		ring1.BackgroundTransparency=1; ring1.BorderSizePixel=0; ring1.ZIndex=4; ring1.Parent=cs
		local r1c=Instance.new("UICorner"); r1c.CornerRadius=UDim.new(1,0); r1c.Parent=ring1
		local r1s=Instance.new("UIStroke"); r1s.Color=orb.BackgroundColor3; r1s.Thickness=2; r1s.Transparency=0.2; r1s.Parent=ring1

		-- Ring 2
		local ring2=Instance.new("Frame"); ring2.Size=UDim2.new(0,120,0,120)
		ring2.AnchorPoint=Vector2.new(0.5,0.5); ring2.Position=UDim2.new(0.5,0,0.5,0)
		ring2.BackgroundTransparency=1; ring2.BorderSizePixel=0; ring2.ZIndex=3; ring2.Parent=cs
		local r2c=Instance.new("UICorner"); r2c.CornerRadius=UDim.new(1,0); r2c.Parent=ring2
		local r2s=Instance.new("UIStroke"); r2s.Color=orb.BackgroundColor3; r2s.Thickness=1.5; r2s.Transparency=0.4; r2s.Parent=ring2

		-- Flavour text
		local txtLbl=Instance.new("TextLabel"); txtLbl.BackgroundTransparency=1
		txtLbl.Size=UDim2.new(0.7,0,0,40); txtLbl.AnchorPoint=Vector2.new(0.5,0.5)
		txtLbl.Position=UDim2.new(0.5,0,0.72,0); txtLbl.TextTransparency=1
		txtLbl.Font=Enum.Font.GothamBold; txtLbl.TextSize=22; txtLbl.ZIndex=6
		txtLbl.TextXAlignment=Enum.TextXAlignment.Center
		txtLbl.TextColor3 = mode=="nirvana" and Color3.fromRGB(220,180,255) or Color3.fromRGB(255,255,200)
		txtLbl.Text = mode=="nirvana" and "NIRVANA" or "REINCARNATION"
		txtLbl.Parent=cs

		local subtLbl=Instance.new("TextLabel"); subtLbl.BackgroundTransparency=1
		subtLbl.Size=UDim2.new(0.6,0,0,22); subtLbl.AnchorPoint=Vector2.new(0.5,0.5)
		subtLbl.Position=UDim2.new(0.5,0,0.79,0); subtLbl.TextTransparency=1
		subtLbl.Font=Enum.Font.Gotham; subtLbl.TextSize=14; subtLbl.ZIndex=6
		subtLbl.TextXAlignment=Enum.TextXAlignment.Center
		subtLbl.TextColor3 = Color3.fromRGB(180,180,200)
		subtLbl.Text = mode=="nirvana" and "All dissolves. The soul is refined in the void." or "A new life begins. The Dao remembers."
		subtLbl.Parent=cs

		task.spawn(function()
			-- Fade bg in
			TweenService:Create(bg2,TweenInfo.new(0.5,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=0}):Play()
			task.wait(0.3)

			-- Orb expands dramatically
			TweenService:Create(orb,TweenInfo.new(1.4,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),
				{Size=UDim2.new(0,500,0,500), BackgroundTransparency=0.6}):Play()
			TweenService:Create(ring1,TweenInfo.new(1.6,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=UDim2.new(0,600,0,600)}):Play()
			TweenService:Create(ring2,TweenInfo.new(1.8,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=UDim2.new(0,700,0,700)}):Play()
			task.wait(0.6)

			-- Text reveals
			TweenService:Create(txtLbl,TweenInfo.new(0.7,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TextTransparency=0}):Play()
			task.wait(0.2)
			TweenService:Create(subtLbl,TweenInfo.new(0.7,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TextTransparency=0}):Play()

			task.wait(1.8)

			-- Execute the actual action
			if onComplete then pcall(onComplete) end

			task.wait(0.3)

			-- Flash white then fade to black revealing new game state
			local flash=Instance.new("Frame"); flash.Size=UDim2.new(1,0,1,0)
			flash.BackgroundColor3=Color3.new(1,1,1); flash.BackgroundTransparency=1
			flash.BorderSizePixel=0; flash.ZIndex=10; flash.Parent=cs
			TweenService:Create(flash,TweenInfo.new(0.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=0}):Play()
			task.wait(0.35)
			TweenService:Create(flash,TweenInfo.new(1.0,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),{BackgroundTransparency=1}):Play()
			TweenService:Create(bg2,TweenInfo.new(0.8,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),{BackgroundTransparency=1}):Play()
			task.wait(1.1)
			cs:Destroy()
		end)
	end

	-- ── NIRVANA / TALENT description tabs ────────────────────────────────────
	hline(p)

	-- Tab header row with two buttons: NIRVANA and TALENT
	local descTabRow = Instance.new("Frame")
	descTabRow.Size = UDim2.new(1,0,0,30)
	descTabRow.BackgroundTransparency = 1
	descTabRow.Parent = p
	local dtLayout = Instance.new("UIListLayout")
	dtLayout.FillDirection = Enum.FillDirection.Horizontal
	dtLayout.SortOrder = Enum.SortOrder.LayoutOrder
	dtLayout.Padding = UDim.new(0,4)
	dtLayout.Parent = descTabRow

	local colNirv   = Color3.fromRGB(200,120,255)
	local colTalent = Color3.fromRGB(255,200,60)

	local function makeDescTab(label, col, lo)
		local tb = Instance.new("TextButton")
		tb.Size = UDim2.new(0.5,-4,1,0)
		tb.BackgroundColor3 = col:Lerp(Color3.new(0,0,0),0.7)
		tb.Font = Enum.Font.GothamBold; tb.TextSize = 12
		tb.TextColor3 = col; tb.Text = label
		tb.AutoButtonColor = false; tb.LayoutOrder = lo
		corner(tb,6); tb.Parent = descTabRow
		return tb
	end

	local dtNirvBtn   = makeDescTab("NIRVANA", colNirv, 1)
	local dtTalentBtn = makeDescTab("TALENT",  colTalent, 2)

	-- NIRVANA description panel
	local nirvDescCard = Instance.new("Frame")
	nirvDescCard.Size = UDim2.new(1,0,0,0)
	nirvDescCard.AutomaticSize = Enum.AutomaticSize.Y
	nirvDescCard.BackgroundColor3 = Color3.fromRGB(14,6,28)
	corner(nirvDescCard,8); stroke(nirvDescCard,colNirv,1)
	nirvDescCard.Parent = p
	local nirvDescPad = Instance.new("UIPadding"); nirvDescPad.PaddingTop=UDim.new(0,8); nirvDescPad.PaddingBottom=UDim.new(0,8); nirvDescPad.PaddingLeft=UDim.new(0,10); nirvDescPad.PaddingRight=UDim.new(0,10); nirvDescPad.Parent=nirvDescCard
	local nirvDescLayout = Instance.new("UIListLayout"); nirvDescLayout.SortOrder=Enum.SortOrder.LayoutOrder; nirvDescLayout.Padding=UDim.new(0,4); nirvDescLayout.Parent=nirvDescCard
	local nirvDescTitle = Instance.new("TextLabel"); nirvDescTitle.BackgroundTransparency=1; nirvDescTitle.TextSize=13; nirvDescTitle.Font=Enum.Font.GothamBold; nirvDescTitle.TextColor3=colNirv; nirvDescTitle.TextXAlignment=Enum.TextXAlignment.Left; nirvDescTitle.Size=UDim2.new(1,0,0,16); nirvDescTitle.Text="WHAT IS NIRVANA?"; nirvDescTitle.LayoutOrder=1; nirvDescTitle.Parent=nirvDescCard
	local nirvDescText = Instance.new("TextLabel"); nirvDescText.BackgroundTransparency=1; nirvDescText.TextSize=11; nirvDescText.Font=Enum.Font.Gotham; nirvDescText.TextColor3=C.dim; nirvDescText.TextXAlignment=Enum.TextXAlignment.Left; nirvDescText.TextWrapped=true; nirvDescText.Size=UDim2.new(1,0,0,0); nirvDescText.AutomaticSize=Enum.AutomaticSize.Y; nirvDescText.LayoutOrder=2; nirvDescText.Parent=nirvDescCard
	nirvDescText.Text = "NIRVANA is total dissolution - path, power, elements, sect, and memory are all erased. Unlike REINCARNATION (which preserves some progress), NIRVANA resets everything to nothing."..string.char(10)..string.char(10).."In exchange, your minimum Talent floor rises permanently by +10 per NIRVANA, and each NIRVANA grants a permanent +25x additive Qi multiplier to every future life."..string.char(10)..string.char(10).."NIRVANA is not a reset. It is a refinement. Requires Realm 30 and a minimum number of REINCARNATIONS."

	-- TALENT description panel (hidden by default)
	local talDescCard = Instance.new("Frame")
	talDescCard.Size = UDim2.new(1,0,0,0)
	talDescCard.AutomaticSize = Enum.AutomaticSize.Y
	talDescCard.BackgroundColor3 = Color3.fromRGB(20,14,4)
	talDescCard.Visible = false
	corner(talDescCard,8); stroke(talDescCard,colTalent,1)
	talDescCard.Parent = p
	local talDescPad = Instance.new("UIPadding"); talDescPad.PaddingTop=UDim.new(0,8); talDescPad.PaddingBottom=UDim.new(0,8); talDescPad.PaddingLeft=UDim.new(0,10); talDescPad.PaddingRight=UDim.new(0,10); talDescPad.Parent=talDescCard
	local talDescLayout = Instance.new("UIListLayout"); talDescLayout.SortOrder=Enum.SortOrder.LayoutOrder; talDescLayout.Padding=UDim.new(0,4); talDescLayout.Parent=talDescCard
	local talDescTitle = Instance.new("TextLabel"); talDescTitle.BackgroundTransparency=1; talDescTitle.TextSize=13; talDescTitle.Font=Enum.Font.GothamBold; talDescTitle.TextColor3=colTalent; talDescTitle.TextXAlignment=Enum.TextXAlignment.Left; talDescTitle.Size=UDim2.new(1,0,0,16); talDescTitle.Text="WHAT IS TALENT  (骨相)?"; talDescTitle.LayoutOrder=1; talDescTitle.Parent=talDescCard
	local talDescText = Instance.new("TextLabel"); talDescText.BackgroundTransparency=1; talDescText.TextSize=11; talDescText.Font=Enum.Font.Gotham; talDescText.TextColor3=C.dim; talDescText.TextXAlignment=Enum.TextXAlignment.Left; talDescText.TextWrapped=true; talDescText.Size=UDim2.new(1,0,0,0); talDescText.AutomaticSize=Enum.AutomaticSize.Y; talDescText.LayoutOrder=2; talDescText.Parent=talDescCard
	talDescText.Text = "TALENT (骨相) is your innate soul potential - rolled once at birth and locked permanently. It cannot be trained or earned. Talent directly amplifies your base Qi multiplier: a talent of 100 adds +100x, a talent of 9001+ is Divine rarity."..string.char(10)..string.char(10).."TALENT TIERS:"..string.char(10).."Common 75%: 1-100     Uncommon 10%: 101-500"..string.char(10).."Rare 7.5%: 501-2000    Epic 4%: 2001-4000"..string.char(10).."Transcendent 2%: 4001-6500   Celestial 0.8%: 6501-7500"..string.char(10).."Legendary 0.5%: 7501-8500   Mythic 0.15%: 8501-9000"..string.char(10).."Divine 0.05%: 9001-10000"..string.char(10)..string.char(10).."Each NIRVANA raises the talent minimum floor by +10. Each REINCARNATION re-rolls talent with the new floor applied. Chosen Talent gamepass doubles bonus; Supreme Talent quadruples it."

	-- Talent tier rarity legend
	local TALENT_RARITY_ROWS = {
		{label="Common",       pct="75%   (1-100)",     col=Color3.fromRGB(160,160,160)},
		{label="Uncommon",     pct="10%   (101-500)",   col=Color3.fromRGB(80,200,120)},
		{label="Rare",         pct="7.5%  (501-2000)",  col=Color3.fromRGB(80,140,255)},
		{label="Epic",         pct="4%    (2001-4000)",  col=Color3.fromRGB(180,80,255)},
		{label="Transcendent", pct="2%    (4001-6500)", col=Color3.fromRGB(100,240,220)},
		{label="Celestial",    pct="0.8%  (6501-7500)", col=Color3.fromRGB(255,215,0)},
		{label="Legendary",    pct="0.5%  (7501-8500)", col=Color3.fromRGB(255,180,40)},
		{label="Mythic",       pct="0.15% (8501-9000)", col=Color3.fromRGB(255,60,160)},
		{label="Divine",       pct="0.05% (9001-10000)",col=Color3.fromRGB(255,240,140)},
	}
	local talLegend = Instance.new("Frame"); talLegend.BackgroundTransparency=1; talLegend.Size=UDim2.new(1,0,0,0); talLegend.AutomaticSize=Enum.AutomaticSize.Y; talLegend.LayoutOrder=3; talLegend.Parent=talDescCard
	local talLegL = Instance.new("UIListLayout"); talLegL.SortOrder=Enum.SortOrder.LayoutOrder; talLegL.Padding=UDim.new(0,2); talLegL.Parent=talLegend
	for _, row in ipairs(TALENT_RARITY_ROWS) do
		local rRow = Instance.new("Frame"); rRow.BackgroundTransparency=1; rRow.Size=UDim2.new(1,0,0,14); rRow.Parent=talLegend
		local rLabel = Instance.new("TextLabel"); rLabel.BackgroundTransparency=1; rLabel.Size=UDim2.new(0.6,0,1,0); rLabel.Font=Enum.Font.GothamBold; rLabel.TextSize=10; rLabel.TextColor3=row.col; rLabel.TextXAlignment=Enum.TextXAlignment.Left; rLabel.Text=row.label; rLabel.Parent=rRow
		local rPct = Instance.new("TextLabel"); rPct.BackgroundTransparency=1; rPct.Size=UDim2.new(0.4,0,1,0); rPct.Position=UDim2.new(0.6,0,0,0); rPct.Font=Enum.Font.Gotham; rPct.TextSize=10; rPct.TextColor3=C.dim; rPct.TextXAlignment=Enum.TextXAlignment.Right; rPct.Text=row.pct; rPct.Parent=rRow
	end

	-- Tab switching logic
	local function showDescTab(tab)
		nirvDescCard.Visible = (tab == "nirv")
		talDescCard.Visible  = (tab == "talent")
		dtNirvBtn.BackgroundColor3   = tab=="nirv"   and colNirv:Lerp(Color3.new(0,0,0),0.4)   or colNirv:Lerp(Color3.new(0,0,0),0.75)
		dtTalentBtn.BackgroundColor3 = tab=="talent" and colTalent:Lerp(Color3.new(0,0,0),0.4) or colTalent:Lerp(Color3.new(0,0,0),0.75)
	end
	showDescTab("nirv")
	dtNirvBtn.MouseButton1Click:Connect(function() showDescTab("nirv") end)
	dtTalentBtn.MouseButton1Click:Connect(function() showDescTab("talent") end)

	hline(p)


	local nirvCard=Instance.new("Frame"); nirvCard.Size=UDim2.new(1,0,0,90); nirvCard.BackgroundColor3=C.panel; corner(nirvCard,8); stroke(nirvCard,Color3.fromRGB(180,80,255),1.5); nirvCard.Parent=p
	local nirvTitle=lbl(nirvCard,"NIRVANA",15,Color3.fromRGB(200,120,255),Enum.Font.GothamBold); nirvTitle.Position=UDim2.new(0,10,0,6); nirvTitle.Size=UDim2.new(0.7,0,0,18)
	local nirvCountLbl=lbl(nirvCard,"NIRVANAS: 0  |  Min Talent Bonus: 0",13,C.dim); nirvCountLbl.Position=UDim2.new(0,10,0,26); nirvCountLbl.Size=UDim2.new(0.8,0,0,16)
	local nirvBtn=btn(nirvCard,"NIRVANA",Color3.fromRGB(40,0,60),Color3.fromRGB(200,120,255),12); nirvBtn.Size=UDim2.new(0,80,0,30); nirvBtn.AnchorPoint=Vector2.new(1,0.5); nirvBtn.Position=UDim2.new(1,-8,0.5,0)
	nirvBtn.MouseButton1Click:Connect(function()
		if G.majorRealm < 30 then addLog("NIRVANA requires reaching The One Before Creation (Realm 30)."); return end
		local canDo, reason = XianSystems.canNirvana(G)
		if not canDo then addLog("NIRVANA: "..reason); tw(nirvBtn,{BackgroundColor3=C.red},0.1); task.wait(0.4); tw(nirvBtn,{BackgroundColor3=Color3.fromRGB(40,0,60)},0.3); return end
		-- Play nirvana cutscene, then execute the actual nirvana inside it
		playCutscene("nirvana", Color3.fromRGB(180,60,255), function()
			XianSystems.doNirvana(G)
			-- Gate: if insight was maxed this life, unlock Inherit Knowledge permanently
			if (G.insight or 1) >= (G.insightMax or 50) then G.ancestorMaxInsight = true end
			-- Reset insight - earned through study each life
			G.insight = 1; G.insightMax = 50
			-- insightLearned persists (Inherit Knowledge button uses it)
			nirvCountLbl.Text="NIRVANAS: "..G.nirvanas.."  |  Min Talent Bonus: +"..G.nirvanaMinTalentBonus
			addLog("NIRVANA - Life dissolved. Talent floor +"..G.nirvanaMinTalentBonus.."  |  Nirvana Qi Bonus: +"..(((G.nirvanas or 0)*25)).."x")
			local TrackStat = game.ReplicatedStorage:FindFirstChild("TrackStat")
			if TrackStat then pcall(function() TrackStat:FireServer("nirvana", G.nirvanas) end) end
			recalcMult(); updateArt(); updateSidebar()
		end)
	end)
	RunService.Heartbeat:Connect(function()
		local n = G.nirvanas or 0
		local req = XianSystems.getNirvanaReincReq(n)
		nirvCountLbl.Text="NIRVANAS: "..n.."  |  Floor Talent: +"..(G.nirvanaMinTalentBonus or 0).."  |  Next req: "..req.." REINCARNATIONS"
	end)
end  -- end first reincarnation do block (split to stay under 200 local limit)

-- Second reincarnation block: path selection, reincarnate button, heartbeat
do
	local p = tabPanels.reincarnation
	local hybridCard=Instance.new("Frame"); hybridCard.Size=UDim2.new(1,0,0,86); hybridCard.BackgroundColor3=C.panel; corner(hybridCard,8); stroke(hybridCard); hybridCard.Parent=p
	local hybridLbl=Instance.new("TextLabel"); hybridLbl.BackgroundTransparency=1; hybridLbl.TextSize=13; hybridLbl.Font=Enum.Font.GothamBold; hybridLbl.TextColor3=C.dim; hybridLbl.TextXAlignment=Enum.TextXAlignment.Left; hybridLbl.Position=UDim2.new(0,10,0,6); hybridLbl.Size=UDim2.new(1,-20,0,16); hybridLbl.Text="HYBRID PATH:  None yet"; hybridLbl.Parent=hybridCard
	local hybridDesc=Instance.new("TextLabel"); hybridDesc.BackgroundTransparency=1; hybridDesc.TextSize=13; hybridDesc.Font=Enum.Font.Gotham; hybridDesc.TextColor3=C.dim; hybridDesc.TextXAlignment=Enum.TextXAlignment.Left; hybridDesc.TextWrapped=true; hybridDesc.Position=UDim2.new(0,10,0,25); hybridDesc.Size=UDim2.new(1,-20,0,24); hybridDesc.Text="Choose a different path on reincarnation to forge a hybrid."; hybridDesc.Parent=hybridCard
	local hybridExtsLbl=Instance.new("TextLabel"); hybridExtsLbl.BackgroundTransparency=1; hybridExtsLbl.TextSize=12; hybridExtsLbl.Font=Enum.Font.GothamBold; hybridExtsLbl.TextColor3=C.gold; hybridExtsLbl.TextXAlignment=Enum.TextXAlignment.Left; hybridExtsLbl.Position=UDim2.new(0,10,0,52); hybridExtsLbl.Size=UDim2.new(1,-20,0,12); hybridExtsLbl.Text=""; hybridExtsLbl.Parent=hybridCard
	local hybridMultLbl=Instance.new("TextLabel"); hybridMultLbl.BackgroundTransparency=1; hybridMultLbl.TextSize=14; hybridMultLbl.Font=Enum.Font.GothamBold; hybridMultLbl.TextColor3=C.gold; hybridMultLbl.TextXAlignment=Enum.TextXAlignment.Right; hybridMultLbl.AnchorPoint=Vector2.new(1,0); hybridMultLbl.Position=UDim2.new(1,-10,0,6); hybridMultLbl.Size=UDim2.new(0,80,0,16); hybridMultLbl.Text=""; hybridMultLbl.Parent=hybridCard
	local function refreshHybridCard()
		if not G.hybridPath then return end
		local hk = XianSystems.getHybridKey(G.pathsExperienced or {})
		local hd = XianSystems.HYBRID_PATHS and XianSystems.HYBRID_PATHS[hk]
		if hd then
			hybridLbl.Text="HYBRID PATH: "..hd.name.."  "..hd.icon; hybridLbl.TextColor3=hd.color
			hybridDesc.Text=hd.desc; hybridDesc.TextColor3=C.dim
			hybridExtsLbl.Text=table.concat(hd.pathExtensions or {},",  ")
			hybridMultLbl.Text="+"..string.format("%.0f",(hd.multBonus or 0)*100).."%"
			stroke(hybridCard, hd.color, 1.5)
		end
	end
	RunService.Heartbeat:Connect(refreshHybridCard)
	local nextPathSelected="none"; local npBtns={}
	local PATH_OPTS={
		{id="beast",     label="BEAST",     icon="虎", color=C.beast,                   unlockReinc=0, shortDesc="Raw power. High Qi. Body focus. Beastly Tendencies on exit.",          warnColor=Color3.fromRGB(255,140,40)},
		{id="demon",     label="DEMON",     icon="魔", color=C.demon,                   unlockReinc=0, shortDesc="Highest Qi gain. Karma corrodes -0.05/cultivate. Demonic Taint on exit.", warnColor=Color3.fromRGB(255,60,60)},
		{id="human",     label="HUMAN",     icon="道", color=C.human,                   unlockReinc=0, shortDesc="Balanced. Insight bonus. Sect synergy. Slight penalty going Beast.",      warnColor=Color3.fromRGB(180,220,255)},
		{id="architect", label="ARCHITECT", icon="術", color=Color3.fromRGB(60,200,180),unlockReinc=3, shortDesc="Formation mastery. Sect amplifier. Req 3 REINCARNATIONS.",                warnColor=Color3.fromRGB(60,200,180)},
		{id="weaver",    label="WEAVER",    icon="縷", color=Color3.fromRGB(200,100,240),unlockReinc=5, shortDesc="Soul/fate mastery. Karma control. Req 5 REINCARNATIONS.",                warnColor=Color3.fromRGB(200,100,240)},
	}
	local npGrid=Instance.new("Frame"); npGrid.Size=UDim2.new(1,0,0,0); npGrid.AutomaticSize=Enum.AutomaticSize.Y; npGrid.BackgroundTransparency=1; npGrid.Parent=p
	local npGL=Instance.new("UIListLayout"); npGL.SortOrder=Enum.SortOrder.LayoutOrder; npGL.Padding=UDim.new(0,4); npGL.Parent=npGrid
	for _,pd in ipairs(PATH_OPTS) do
		local locked = G.reincarnations < pd.unlockReinc
		local cardColor = locked and Color3.fromRGB(12,10,22) or Color3.fromRGB(10,8,20)
		local pathColor = locked and C.dim or pd.color
		local card=Instance.new("TextButton"); card.Size=UDim2.new(1,0,0,54); card.BackgroundColor3=cardColor; card.AutoButtonColor=false; card.Parent=npGrid; corner(card,8); stroke(card,pathColor,locked and 0.5 or 1)
		local iconL=Instance.new("TextLabel"); iconL.BackgroundTransparency=1; iconL.TextSize=22; iconL.Font=Enum.Font.GothamBold; iconL.TextColor3=pathColor; iconL.TextXAlignment=Enum.TextXAlignment.Left; iconL.Position=UDim2.new(0,10,0,4); iconL.Size=UDim2.new(0,28,0,28); iconL.Text=pd.icon; iconL.Parent=card
		local nameL=Instance.new("TextLabel"); nameL.BackgroundTransparency=1; nameL.TextSize=13; nameL.Font=Enum.Font.GothamBold; nameL.TextColor3=pathColor; nameL.TextXAlignment=Enum.TextXAlignment.Left; nameL.Position=UDim2.new(0,44,0,4); nameL.Size=UDim2.new(0.55,0,0,16); nameL.Text=pd.label..(locked and "  🔒" or ""); nameL.Parent=card
		local descL=Instance.new("TextLabel"); descL.BackgroundTransparency=1; descL.TextSize=8; descL.Font=Enum.Font.Gotham; descL.TextColor3=locked and C.dim or C.dim; descL.TextXAlignment=Enum.TextXAlignment.Left; descL.TextWrapped=true; descL.Position=UDim2.new(0,44,0,22); descL.Size=UDim2.new(0.55,0,0,24); descL.Text=pd.shortDesc; descL.Parent=card
		if locked then
			local lockLbl=Instance.new("TextLabel"); lockLbl.BackgroundTransparency=1; lockLbl.TextSize=12; lockLbl.Font=Enum.Font.GothamBold; lockLbl.TextColor3=Color3.fromRGB(220,180,60); lockLbl.TextXAlignment=Enum.TextXAlignment.Right; lockLbl.AnchorPoint=Vector2.new(1,0.5); lockLbl.Position=UDim2.new(1,-8,0.5,0); lockLbl.Size=UDim2.new(0.32,0,0,28); lockLbl.Text="Req: "..pd.unlockReinc.." Reincs"; lockLbl.TextWrapped=true; lockLbl.Parent=card
		else
			local wc2 = pd.warnColor or pathColor
			local ws=Instance.new("Frame"); ws.Size=UDim2.new(0,100,1,0); ws.Position=UDim2.new(1,-104,0,0); ws.BackgroundColor3=wc2:Lerp(Color3.new(0,0,0),0.7); ws.BackgroundTransparency=1; ws.ZIndex=6; corner(ws,8); ws.Parent=card
			local wt=Instance.new("TextLabel"); wt.BackgroundTransparency=1; wt.TextSize=7; wt.Font=Enum.Font.GothamBold; wt.TextColor3=wc2; wt.TextWrapped=true; wt.TextXAlignment=Enum.TextXAlignment.Center; wt.Position=UDim2.new(0,3,0,3); wt.Size=UDim2.new(1,-6,1,-6); wt.Text="!"; wt.TextTransparency=1; wt.ZIndex=7; wt.Parent=card
			card.MouseEnter:Connect(function() tw(ws,{BackgroundTransparency=0.55},0.12); tw(wt,{TextTransparency=0},0.12) end)
			card.MouseLeave:Connect(function() tw(ws,{BackgroundTransparency=1},0.18); tw(wt,{TextTransparency=1},0.18) end)
		end
		npBtns[pd.id]={b=card,c=pd.color,locked=locked}
		local pid=pd.id
		card.MouseButton1Click:Connect(function()
			if G.reincarnations < pd.unlockReinc then
					addLog(pd.label.." Path locked. Need "..pd.unlockReinc.." REINCARNATIONS.")
				tw(card,{BackgroundColor3=Color3.fromRGB(60,20,20)},0.1); task.wait(0.3); tw(card,{BackgroundColor3=cardColor},0.3)
				return
			end
			nextPathSelected=pid
			for xid,xpd in pairs(npBtns) do tw(xpd.b,{BackgroundColor3=xid==pid and xpd.c:Lerp(Color3.new(0,0,0),0.6) or Color3.fromRGB(10,8,20)},0.15) end
			local debuffRule = nil
			for _, rule in ipairs((require(game.ReplicatedStorage.XianData).PATH_KARMA_RULES) or {}) do
				if rule.from == G.path and rule.to == pid and rule.debuff then debuffRule = rule; break end
			end
			if debuffRule then
				tw(taintCard,{BackgroundTransparency=0},0.2); taintCard.Visible=true
				taintTitle.Text="! PATH TRANSITION WARNING"
				taintDesc.Text=debuffRule.desc or ""
			else
				tw(taintCard,{BackgroundTransparency=1},0.2)
				task.delay(0.25,function() taintCard.Visible=false end)
			end
		end)
	end
	local taintCard=Instance.new("Frame"); taintCard.Size=UDim2.new(1,0,0,56); taintCard.BackgroundColor3=Color3.fromRGB(60,10,0); taintCard.BackgroundTransparency=1; taintCard.Visible=false; corner(taintCard,8); stroke(taintCard,Color3.fromRGB(200,60,20),1.5); taintCard.Parent=p
	local taintIcon=Instance.new("TextLabel"); taintIcon.BackgroundTransparency=1; taintIcon.TextSize=20; taintIcon.Font=Enum.Font.GothamBold; taintIcon.TextColor3=Color3.fromRGB(255,80,40); taintIcon.Position=UDim2.new(0,8,0,8); taintIcon.Size=UDim2.new(0,28,0,28); taintIcon.Text="!"; taintIcon.Parent=taintCard
	local taintTitle=Instance.new("TextLabel"); taintTitle.BackgroundTransparency=1; taintTitle.TextSize=12; taintTitle.Font=Enum.Font.GothamBold; taintTitle.TextColor3=Color3.fromRGB(255,100,60); taintTitle.TextXAlignment=Enum.TextXAlignment.Left; taintTitle.Position=UDim2.new(0,42,0,6); taintTitle.Size=UDim2.new(1,-50,0,16); taintTitle.Text="DEMONIC TAINT WARNING"; taintTitle.Parent=taintCard
	local taintDesc=Instance.new("TextLabel"); taintDesc.BackgroundTransparency=1; taintDesc.TextSize=12; taintDesc.Font=Enum.Font.Gotham; taintDesc.TextColor3=Color3.fromRGB(220,150,130); taintDesc.TextWrapped=true; taintDesc.TextXAlignment=Enum.TextXAlignment.Left; taintDesc.Position=UDim2.new(0,42,0,24); taintDesc.Size=UDim2.new(1,-50,0,26); taintDesc.Text="Leaving Demon Path carries residual dark Qi. Your karma starts at -10 and Qi mult is reduced by 20% for the first 5 breakthroughs."; taintDesc.Parent=taintCard
	local reincBtn=btn(p,"REINCARNATE  (Immortal Stage III Required)",Color3.fromRGB(30,10,50),C.gold,13)
	reincBtn.Size=UDim2.new(1,0,0,44)
	local reincStatus=Instance.new("TextLabel"); reincStatus.BackgroundTransparency=1; reincStatus.TextSize=14; reincStatus.Font=Enum.Font.Gotham; reincStatus.TextColor3=C.dim; reincStatus.TextXAlignment=Enum.TextXAlignment.Center; reincStatus.Size=UDim2.new(1,0,0,14); reincStatus.Text=""; reincStatus.Parent=p
	local pathsLbl=lbl(p,"",11,C.dim)
	G._reincPathsLbl = pathsLbl  -- stashed for cross-block access
	local chapterLabel_ref = chapterLabel
	reincBtn.MouseButton1Click:Connect(function()
		local _reqMaj, _reqMin = XianSystems.getReincReq(G.reincarnations)
		if G.majorRealm < _reqMaj or (G.majorRealm == _reqMaj and G.minorRealm < _reqMin) then
			local rname = (MAJOR_REALMS[_reqMaj+1] and MAJOR_REALMS[_reqMaj+1].name) or ("Realm "..tostring(_reqMaj))
			reincStatus.Text = "Not eligible. Reach "..rname.." (Major "..tostring(_reqMaj)..")."
			tw(reincStatus,{TextColor3=C.red},0.1); task.wait(0.5); tw(reincStatus,{TextColor3=C.dim},0.5); return
		end
		if nextPathSelected=="none" then reincStatus.Text="Choose your next life path first."; tw(reincStatus,{TextColor3=C.red},0.1); task.wait(0.5); tw(reincStatus,{TextColor3=C.dim},0.5); return end
		-- Determine path color for cutscene
		local pathCols = {beast=C.beast, demon=C.demon, human=C.human}
		local nextPathCol = pathCols[nextPathSelected] or C.gold
		-- Play reincarnation cutscene wrapping the actual logic
		playCutscene("reinc", nextPathCol, function()
			local hybridData=XianSystems.applyReincarnation(G)
			local fromPath = G._prevPath or G.path
			G._prevPath = nextPathSelected
			G.path = nextPathSelected
			-- Gate: if insight was maxed this life, unlock Inherit Knowledge permanently
			if (G.insight or 1) >= (G.insightMax or 50) then
				G.ancestorMaxInsight = true
			end
			-- Reset insight each reincarnation - ancestors remember through InheritKnowledge
			G.insight = 1; G.insightMax = 50
			local XianData = require(game.ReplicatedStorage.XianData)
			local debuffApplied = false
			for _, rule in ipairs(XianData.PATH_KARMA_RULES or {}) do
				if rule.from == fromPath and rule.to == nextPathSelected and rule.debuff then
					G.taintBreakthroughs = rule.breaksBurn or 5
					G.taintDebuffMult    = rule.qiMult or 0.80
					-- Demonic path: extra severe penalties when joining from non-demon
					if nextPathSelected == "demon" and fromPath ~= "demon" then
						G.taintBreakthroughs = (G.taintBreakthroughs or 5) + 3
						G.karma = math.min(G.karma or 0, -20)
						addLog("⚠ DEMONIC CORRUPTION: Entering demon path from "..fromPath..". Severe taint applied.")
					end
					if rule.karmaStart then G.karma = math.min(G.karma or 0, rule.karmaStart) end
					if rule.hpBonus    then G.hpMax = math.max(10, (G.hpMax or 30) + rule.hpBonus) end
					addLog("Path Shift: "..rule.desc)
					debuffApplied = true
					break
				end
			end
			if not debuffApplied then G.taintBreakthroughs = 0; G.taintDebuffMult = 1.0 end
			if G.hybridPath then
				local hb = XianData.HYBRID_BUFFS and (XianData.HYBRID_BUFFS[G.hybridPath] or XianData.HYBRID_BUFFS.default)
				if hb and hb.hpBonus then G.hpMax = math.max(10, (G.hpMax or 30) + hb.hpBonus) end
			end
			local TrackStat = game.ReplicatedStorage:FindFirstChild("TrackStat")
			if TrackStat then pcall(function() TrackStat:FireServer("reinc", G.reincarnations) end) end
			refreshHybridCard()  -- defined at top of this do-block
			if hybridData then
				addLog("HYBRID PATH: "..hybridData.name.."  +"..hybridData.multBonus.."x!")
			end
			if G._reincCountLbl then G._reincCountLbl.Text="REINCARNATIONS: "..G.reincarnations.."  |  RP: "..G.reincPoints.."  |  Reinc Mult: +"..string.format("%.2f",G.reincMultBonus) end
			reincCountLbl.Text="REINCARNATIONS: "..G.reincarnations.."  |  RP: "..G.reincPoints.."  |  Reinc Mult: +"..string.format("%.2f",G.reincMultBonus)
			if G._gachaFreeRollBtn then G._gachaFreeRollBtn.Visible=(G.pendingFreeRolls>0) end
			recalcMult(); updateArt(); updateSidebar()
			pcall(saveG)  -- save immediately on reincarnation
		end)
		end)
	RunService.Heartbeat:Connect(function()
		local reqS = G._reincReqStatus; local rcLbl = G._reincCountLbl; local pLbl = G._reincPathsLbl; local rqLbl = G._reincReqLbl
		if not reqS or not rcLbl or not pLbl then return end
		local _rMaj, _rMin = XianSystems.getReincReq(G.reincarnations)
		local eligible = G.majorRealm >= _rMaj and G.minorRealm >= _rMin
		local _rName = (MAJOR_REALMS[_rMaj+1] and MAJOR_REALMS[_rMaj+1].name) or ("Realm ".._rMaj)
		reqS.Text = eligible and "ELIGIBLE  -  Ready to reincarnate!" or ("Need: ".._rName.." (Realm ".._rMaj..")")
		reqS.TextColor3 = eligible and C.green or C.dim
		if rqLbl then rqLbl.Text = "Requirement: ".._rName.." (Major ".._rMaj..")" end
		rcLbl.Text = "REINCARNATIONS: "..G.reincarnations.."  |  RP: "..G.reincPoints.."  |  Reinc Mult: +"..string.format("%.2f",G.reincMultBonus)
		pLbl.Text = "Paths this cycle: "..(#G.pathsExperienced>0 and table.concat(G.pathsExperienced,", ") or "None")
	end)
end

do
	local p = tabPanels.reinctree
	lbl(p,"PATH TREE",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Spend Reincarnation Points (RP) to unlock permanent upgrades. Click a node to inspect it.",12,C.dim,Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(p)
	if not G.reincTreeLevels then G.reincTreeLevels = {} end
	for nid, v in pairs(G.reincTreeNodes or {}) do
		if v==true and not G.reincTreeLevels[nid] then G.reincTreeLevels[nid]=1 end
	end

	-- RP bar
	local rpRow=Instance.new("Frame"); rpRow.Size=UDim2.new(1,0,0,30); rpRow.BackgroundColor3=Color3.fromRGB(8,6,18); rpRow.BorderSizePixel=0; corner(rpRow,6); stroke(rpRow,C.gold,1); rpRow.Parent=p
	local rpLbl=Instance.new("TextLabel"); rpLbl.BackgroundTransparency=1; rpLbl.Size=UDim2.new(1,0,1,0); rpLbl.Font=Enum.Font.GothamBold; rpLbl.TextSize=14; rpLbl.TextColor3=C.gold; rpLbl.TextXAlignment=Enum.TextXAlignment.Center; rpLbl.Text="Reincarnation Points: 0"; rpLbl.Parent=rpRow
	RunService.Heartbeat:Connect(function() rpLbl.Text="Reincarnation Points:  "..tostring(G.reincPoints or 0).."  RP" end)

	-- Split layout: left=skill tree canvas, right=description panel
	-- Split layout fills entire remaining panel height
	local splitFrame=Instance.new("Frame"); splitFrame.Size=UDim2.new(1,0,1,-120); splitFrame.BackgroundTransparency=1; splitFrame.Parent=p
	-- Left: skill tree (60% width)
	local leftPane=Instance.new("Frame"); leftPane.Size=UDim2.new(0.60,-4,1,0); leftPane.Position=UDim2.new(0,0,0,0); leftPane.BackgroundTransparency=1; leftPane.Parent=splitFrame
	-- Right: description panel (40% width)
	local rightPane=Instance.new("Frame"); rightPane.Size=UDim2.new(0.40,-4,1,0); rightPane.Position=UDim2.new(0.60,4,0,0); rightPane.BackgroundColor3=Color3.fromRGB(8,6,18); rightPane.BorderSizePixel=0; corner(rightPane,10); stroke(rightPane,C.border,1); rightPane.Parent=splitFrame
	local rPad=Instance.new("UIPadding"); rPad.PaddingLeft=UDim.new(0,12); rPad.PaddingRight=UDim.new(0,12); rPad.PaddingTop=UDim.new(0,12); rPad.PaddingBottom=UDim.new(0,12); rPad.Parent=rightPane
	local rList=Instance.new("UIListLayout"); rList.Padding=UDim.new(0,8); rList.Parent=rightPane
	-- Right pane content (updated on node click)
	local rTitle=Instance.new("TextLabel"); rTitle.BackgroundTransparency=1; rTitle.Size=UDim2.new(1,0,0,0); rTitle.AutomaticSize=Enum.AutomaticSize.Y; rTitle.Font=Enum.Font.GothamBold; rTitle.TextSize=15; rTitle.TextColor3=C.gold; rTitle.TextXAlignment=Enum.TextXAlignment.Left; rTitle.TextWrapped=true; rTitle.Text="Select a node"; rTitle.Parent=rightPane
	local rTier=Instance.new("TextLabel"); rTier.BackgroundTransparency=1; rTier.Size=UDim2.new(1,0,0,14); rTier.Font=Enum.Font.GothamBold; rTier.TextSize=11; rTier.TextColor3=C.dim; rTier.TextXAlignment=Enum.TextXAlignment.Left; rTier.Text=""; rTier.Parent=rightPane
	local rSep=Instance.new("Frame"); rSep.Size=UDim2.new(1,0,0,1); rSep.BackgroundColor3=C.border; rSep.BorderSizePixel=0; rSep.Parent=rightPane
	-- Scrollable description area so long node text doesn't overflow
	local rDescScroll=Instance.new("ScrollingFrame"); rDescScroll.Size=UDim2.new(1,0,1,-120); rDescScroll.BackgroundTransparency=1; rDescScroll.BorderSizePixel=0; rDescScroll.ScrollBarThickness=3; rDescScroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; rDescScroll.CanvasSize=UDim2.new(0,0,0,0); rDescScroll.Parent=rightPane
	local rDesc=Instance.new("TextLabel"); rDesc.BackgroundTransparency=1; rDesc.Size=UDim2.new(1,-4,0,0); rDesc.AutomaticSize=Enum.AutomaticSize.Y; rDesc.Font=Enum.Font.Gotham; rDesc.TextSize=11; rDesc.TextColor3=C.text; rDesc.TextXAlignment=Enum.TextXAlignment.Left; rDesc.TextWrapped=true; rDesc.Text="Click any skill node on the left to see its full description, cost, and current level."; rDesc.Parent=rDescScroll
	local rLevel=Instance.new("TextLabel"); rLevel.BackgroundTransparency=1; rLevel.Size=UDim2.new(1,0,0,14); rLevel.Font=Enum.Font.GothamBold; rLevel.TextSize=12; rLevel.TextColor3=C.dim; rLevel.TextXAlignment=Enum.TextXAlignment.Left; rLevel.Text=""; rLevel.Parent=rightPane
	local rCost=Instance.new("TextLabel"); rCost.BackgroundTransparency=1; rCost.Size=UDim2.new(1,0,0,14); rCost.Font=Enum.Font.GothamBold; rCost.TextSize=12; rCost.TextColor3=C.gold; rCost.TextXAlignment=Enum.TextXAlignment.Left; rCost.Text=""; rCost.Parent=rightPane
	local rReq=Instance.new("TextLabel"); rReq.BackgroundTransparency=1; rReq.Size=UDim2.new(1,0,0,0); rReq.AutomaticSize=Enum.AutomaticSize.Y; rReq.Font=Enum.Font.Gotham; rReq.TextSize=11; rReq.TextColor3=C.dim; rReq.TextXAlignment=Enum.TextXAlignment.Left; rReq.TextWrapped=true; rReq.Text=""; rReq.Parent=rightPane

	local TIER_COLS = {[1]=Color3.fromRGB(100,160,220),[2]=Color3.fromRGB(80,200,140),[3]=Color3.fromRGB(200,100,220),[4]=Color3.fromRGB(255,215,0)}
	local TIER_NAMES = {[1]="Foundation",[2]="Growth",[3]="Power",[4]="Pinnacle"}

	local function showNodeInfo(node)
		local tc = TIER_COLS[node.tier] or C.gold
		local maxLv = node.maxLevels or 10
		local lv = G.reincTreeLevels and G.reincTreeLevels[node.id] or 0
		rTitle.TextColor3 = tc; rTitle.Text = node.name
		rTier.TextColor3 = tc; rTier.Text = "Tier "..node.tier.."  —  "..(TIER_NAMES[node.tier] or "")
		rSep.BackgroundColor3 = tc:Lerp(Color3.new(0,0,0),0.5)
		rDesc.Text = node.desc or "No description available."
		rLevel.TextColor3 = lv>=maxLv and C.green or tc
		rLevel.Text = "Level: "..lv.." / "..maxLv..(lv>=maxLv and "  (MAXED)" or "")
		rCost.Text = node.cost.." RP per level  |  "..((maxLv-lv)*node.cost).." RP to max"
		rReq.Text = node.requires and ("Requires: "..node.requires.." (level 1+)") or "No prerequisite"
	end

	-- Store showNodeInfo for node cards to call
	local _showNodeInfo = showNodeInfo
	-- Skill tree: horizontal scrollable canvas
	local NODES_ORDER = XianSystems.REINC_NODES or {}
	local NODE_W, NODE_H = 130, 80
	local COL_GAP, ROW_GAP = 160, 110
	local COLS_PER_ROW = 4
	local PAD = 14

	-- Assign grid positions: tier = col group, index within tier = row
	local tierCounts = {}; local tierIdx = {}
	for _, n in ipairs(NODES_ORDER) do
		tierCounts[n.tier]=(tierCounts[n.tier] or 0)+1
	end
	for t in pairs(tierCounts) do tierIdx[t]=0 end

	local nodePositions = {}
	for _, n in ipairs(NODES_ORDER) do
		tierIdx[n.tier]=tierIdx[n.tier]+1
		nodePositions[n.id]={
			x = PAD + (n.tier-1)*COL_GAP,
			y = PAD + (tierIdx[n.tier]-1)*ROW_GAP,
		}
	end

	-- Canvas
	local maxTier = 0; for _, n in ipairs(NODES_ORDER) do if n.tier>maxTier then maxTier=n.tier end end
	local maxPerTier = 0; for _, c in pairs(tierCounts) do if c>maxPerTier then maxPerTier=c end end
	local canvasW = PAD*2 + maxTier*COL_GAP
	local canvasH = PAD*2 + maxPerTier*ROW_GAP

	local canvas=Instance.new("ScrollingFrame"); canvas.Size=UDim2.new(1,0,1,0)
	canvas.CanvasSize=UDim2.new(0,canvasW,0,canvasH); canvas.BackgroundColor3=Color3.fromRGB(5,4,10)
	canvas.BorderSizePixel=0; canvas.ScrollBarThickness=4; canvas.ScrollingDirection=Enum.ScrollingDirection.XY
	corner(canvas,8); canvas.Parent=leftPane
	for t=1,maxTier do
		local tc=TIER_COLS[t] or C.gold
		local tl=Instance.new("TextLabel"); tl.BackgroundTransparency=1; tl.ZIndex=2
		tl.Position=UDim2.new(0,PAD+(t-1)*COL_GAP,0,0); tl.Size=UDim2.new(0,NODE_W,0,18)
		tl.Font=Enum.Font.GothamBold; tl.TextSize=10; tl.TextColor3=tc; tl.TextXAlignment=Enum.TextXAlignment.Center
		tl.Text=(TIER_NAMES[t] or ("Tier "..t)):upper(); tl.Parent=canvas
	end

	-- Draw connection lines
	for _, n in ipairs(NODES_ORDER) do
		if n.requires then
			local a = nodePositions[n.requires]; local b = nodePositions[n.id]
			if a and b then
				local ax=a.x+NODE_W/2; local ay=a.y+NODE_H/2+20
				local bx=b.x; local by=b.y+NODE_H/2+20
				-- horizontal connector
				local ln=Instance.new("Frame"); ln.BackgroundColor3=Color3.fromRGB(60,50,90); ln.BorderSizePixel=0; ln.ZIndex=1
				ln.Position=UDim2.new(0,ax,0,ay-1); ln.Size=UDim2.new(0,bx-ax,0,2); ln.Parent=canvas
				-- Arrow tip
				local tip=Instance.new("Frame"); tip.BackgroundColor3=Color3.fromRGB(100,80,140); tip.BorderSizePixel=0; tip.ZIndex=1
				tip.Position=UDim2.new(0,bx-6,0,ay-4); tip.Size=UDim2.new(0,6,0,8); tip.Parent=canvas
			end
		end
	end

	-- Draw nodes
	local nodeCards = {}
	for _, node in ipairs(NODES_ORDER) do
		local tc = TIER_COLS[node.tier] or C.border
		local pos = nodePositions[node.id]
		if not pos then continue end
		local maxLv = node.maxLevels or 10
		local nid = node.id

		local card=Instance.new("Frame"); card.Size=UDim2.new(0,NODE_W,0,NODE_H)
		card.Position=UDim2.new(0,pos.x,0,pos.y+20); card.BackgroundColor3=Color3.fromRGB(10,8,20)
		card.BorderSizePixel=0; corner(card,8); card.ZIndex=2; card.Parent=canvas
		local cstroke=Instance.new("UIStroke"); cstroke.Color=tc; cstroke.Thickness=1; cstroke.Parent=card

		-- Top accent bar
		local acBar=Instance.new("Frame"); acBar.Size=UDim2.new(1,0,0,3); acBar.BackgroundColor3=tc; acBar.BorderSizePixel=0; corner(acBar,3); acBar.ZIndex=3; acBar.Parent=card

		-- Name
		local nm=Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.ZIndex=3
		nm.Position=UDim2.new(0,6,0,6); nm.Size=UDim2.new(1,-12,0,16)
		nm.Font=Enum.Font.GothamBold; nm.TextSize=11; nm.TextColor3=tc
		nm.TextXAlignment=Enum.TextXAlignment.Center; nm.TextWrapped=true; nm.Text=node.name; nm.Parent=card

		-- Level bar
		local lvTrack=Instance.new("Frame"); lvTrack.Position=UDim2.new(0,6,0,25); lvTrack.Size=UDim2.new(1,-12,0,6)
		lvTrack.BackgroundColor3=Color3.fromRGB(20,16,32); lvTrack.BorderSizePixel=0; corner(lvTrack,3); lvTrack.ZIndex=3; lvTrack.Parent=card
		local lvFill=Instance.new("Frame"); lvFill.Size=UDim2.new(0,0,1,0); lvFill.BackgroundColor3=tc; lvFill.BorderSizePixel=0; corner(lvFill,3); lvFill.ZIndex=4; lvFill.Parent=lvTrack

		-- Level text
		local lvTxt=Instance.new("TextLabel"); lvTxt.BackgroundTransparency=1; lvTxt.ZIndex=3
		lvTxt.Position=UDim2.new(0,6,0,34); lvTxt.Size=UDim2.new(0.5,-3,0,12)
		lvTxt.Font=Enum.Font.GothamBold; lvTxt.TextSize=10; lvTxt.TextColor3=tc
		lvTxt.TextXAlignment=Enum.TextXAlignment.Left; lvTxt.Text="0/"..maxLv; lvTxt.Parent=card

		-- Cost text
		local cstLbl=Instance.new("TextLabel"); cstLbl.BackgroundTransparency=1; cstLbl.ZIndex=3
		cstLbl.Position=UDim2.new(0.5,0,0,34); cstLbl.Size=UDim2.new(0.5,-3,0,12)
		cstLbl.Font=Enum.Font.Gotham; cstLbl.TextSize=9; cstLbl.TextColor3=C.dim
		cstLbl.TextXAlignment=Enum.TextXAlignment.Right; cstLbl.Text=node.cost.." RP"; cstLbl.Parent=card

		-- Upgrade button
		local upBtn=Instance.new("TextButton"); upBtn.Size=UDim2.new(1,-12,0,20)
		upBtn.Position=UDim2.new(0,6,1,-24); upBtn.BackgroundColor3=tc:Lerp(Color3.new(0,0,0),0.7)
		upBtn.Font=Enum.Font.GothamBold; upBtn.TextSize=10; upBtn.TextColor3=tc
		upBtn.AutoButtonColor=false; upBtn.Text="UNLOCK"; corner(upBtn,4); upBtn.ZIndex=3; upBtn.Parent=card

		local function refreshNode()
			local lv=G.reincTreeLevels[nid] or 0
			local prereqMet=(not node.requires) or ((G.reincTreeLevels[node.requires] or 0)>=1)
			local frac=lv/maxLv
			tw(lvFill,{Size=UDim2.new(frac,0,1,0)},0.3)
			lvTxt.Text=lv.."/"..maxLv
			card.BackgroundColor3=lv>=maxLv and Color3.fromRGB(14,22,14) or not prereqMet and Color3.fromRGB(8,6,14) or Color3.fromRGB(10,8,20)
			cstroke.Thickness=lv>=maxLv and 2 or 1
			if lv>=maxLv then upBtn.Text="MAXED"; upBtn.TextColor3=C.green; upBtn.BackgroundColor3=Color3.fromRGB(14,28,14)
			elseif not prereqMet then upBtn.Text="LOCKED"; upBtn.TextColor3=C.dim; upBtn.BackgroundColor3=Color3.fromRGB(8,6,16)
			else upBtn.Text="UNLOCK"; upBtn.TextColor3=tc; upBtn.BackgroundColor3=tc:Lerp(Color3.new(0,0,0),0.7) end
		end
		refreshNode()
		nodeCards[nid] = refreshNode
		-- Click card body to show description on right panel
		card.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				_showNodeInfo(node)
				-- Highlight selected card
				stroke(card, tc, 2.5)
				task.delay(0.1, function() stroke(card, tc, cstroke and cstroke.Thickness or 1) end)
			end
		end)

		upBtn.MouseButton1Click:Connect(function()
			local lv=G.reincTreeLevels[nid] or 0
			if lv>=maxLv then addLog(node.name..": already maxed!"); return end
			local prereqMet=(not node.requires) or ((G.reincTreeLevels[node.requires] or 0)>=1)
			if not prereqMet then addLog(node.name..": unlock prerequisite first"); return end
			if (G.reincPoints or 0)<node.cost then addLog(node.name..": need "..node.cost.." RP"); return end
			G.reincPoints=(G.reincPoints or 0)-node.cost
			G.reincTreeLevels[nid]=(lv+1)
			G.reincTreeNodes=G.reincTreeNodes or {}; G.reincTreeNodes[nid]=true
			addLog("Path Tree: "..node.name.." -> Lv "..(lv+1))
			refreshNode()
			recalcMult(); pcall(updateArt); pcall(saveG)
		end)
	end
end
if not G.clanRerolls then G.clanRerolls = 0 end
if not G.bloodlineRerolls then G.bloodlineRerolls = 0 end
if not G.elementRerolls then G.elementRerolls = 0 end

-- Ordered weight tables for roll functions (pairs() order is undefined - must use arrays)
local RARITY_WEIGHT_LIST = {
	{"Common",55.89},{"Uncommon",25},{"Rare",10},{"Epic",5},
	{"Transcendent",2.5},{"Celestial",1},{"Legendary",0.5},{"Mythic",0.1},{"Divine",0.01}
}
-- rollWeighted: accepts either an ordered array {{rarity,weight},...} or a dict (legacy, sorted by RARITY_WEIGHT_LIST order)
local function rollWeighted(weightTable)
	-- detect array vs dict
	local list = weightTable
	if type(weightTable[1]) ~= "table" then
		-- dict - convert to ordered list using canonical rarity order
		list = {}
		for _, v in ipairs(RARITY_WEIGHT_LIST) do
			local w = weightTable[v[1]]
			if w then table.insert(list, {v[1], w}) end
		end
	end
	local total = 0
	for _, v in ipairs(list) do total = total + v[2] end
	local r = RNG:NextNumber() * total
	local cum = 0
	for _, v in ipairs(list) do
		cum = cum + v[2]
		if r <= cum then return v[1] end
	end
	return list[1][1]  -- safe fallback
end
do
local refreshClanUI = function() end
G._refreshClanUI = refreshClanUI
end

local refreshBloodlineUI
do
	local p = tabPanels.bloodline
	lbl(p,"BLOODLINE",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Your blood determines your body's potential. Roll once — rerolls earned via quests.",13,C.dim,Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(p)
	lbl(p,"RARITY RATES",13,Color3.fromRGB(220,180,255),Enum.Font.GothamBold)

	-- Bloodline roll-odds - clean dropdown using the shared helper
	do
		local blItems = {}
		local BL_RARITY_ORDER_DD = {Common=1,Uncommon=2,Rare=3,Epic=4,Transcendent=5,Celestial=6,Legendary=7,Mythic=8,Divine=9}
		for _, b in ipairs(XianSystems.BLOODLINES) do
			local rc = BL_RARITY_COLORS[b.rarity] or C.dim  -- rarity color only, no custom overrides
			local extra = (b.qiMult and b.qiMult > 1) and ("Qi x"..string.format("%.2f",b.qiMult)) or ""
			table.insert(blItems, {name=b.name, rarity=b.rarity, rarityColor=rc, icon=b.icon, extra=extra})
		end
		makeRarityLegend(p, BL_WEIGHTS, "Bloodline Rarities  (Common → Divine)")
		makeRatesDropdown(p, blItems, "All Bloodlines by Rarity")
	end

	local blCard = Instance.new("Frame"); blCard.Size=UDim2.new(1,0,0,90); blCard.BackgroundColor3=C.panel; corner(blCard,10); stroke(blCard,C.dim,1); blCard.Parent=p
	local blIcon = Instance.new("TextLabel"); blIcon.AnchorPoint=Vector2.new(0,0.5); blIcon.Position=UDim2.new(0,10,0.5,0); blIcon.Size=UDim2.new(0,36,0,36); blIcon.BackgroundTransparency=1; blIcon.Font=Enum.Font.GothamBold; blIcon.TextSize=20; blIcon.TextColor3=C.dim; blIcon.Text="?"; blIcon.Parent=blCard
	local blNameLbl = Instance.new("TextLabel"); blNameLbl.BackgroundTransparency=1; blNameLbl.Position=UDim2.new(0,54,0,6); blNameLbl.Size=UDim2.new(0.65,0,0,16); blNameLbl.Font=Enum.Font.GothamBold; blNameLbl.TextSize=13; blNameLbl.TextColor3=C.text; blNameLbl.TextXAlignment=Enum.TextXAlignment.Left; blNameLbl.Text="No Bloodline  -  Roll First"; blNameLbl.Parent=blCard
	local blRarityLbl = Instance.new("TextLabel"); blRarityLbl.BackgroundTransparency=1; blRarityLbl.Position=UDim2.new(0,54,0,24); blRarityLbl.Size=UDim2.new(0.65,0,0,12); blRarityLbl.Font=Enum.Font.GothamBold; blRarityLbl.TextSize=13; blRarityLbl.TextColor3=C.dim; blRarityLbl.TextXAlignment=Enum.TextXAlignment.Left; blRarityLbl.Text=""; blRarityLbl.Parent=blCard
	local blStatLbl = Instance.new("TextLabel"); blStatLbl.BackgroundTransparency=1; blStatLbl.Position=UDim2.new(0,54,0,38); blStatLbl.Size=UDim2.new(0.65,0,0,12); blStatLbl.Font=Enum.Font.Gotham; blStatLbl.TextSize=13; blStatLbl.TextColor3=C.stone; blStatLbl.TextXAlignment=Enum.TextXAlignment.Left; blStatLbl.Text=""; blStatLbl.Parent=blCard
	local blMultLbl = Instance.new("TextLabel"); blMultLbl.BackgroundTransparency=1; blMultLbl.AnchorPoint=Vector2.new(1,0.5); blMultLbl.Position=UDim2.new(1,-8,0.5,0); blMultLbl.Size=UDim2.new(0.2,0,0,44); blMultLbl.Font=Enum.Font.GothamBold; blMultLbl.TextSize=14; blMultLbl.TextColor3=C.gold; blMultLbl.TextXAlignment=Enum.TextXAlignment.Center; blMultLbl.TextWrapped=true; blMultLbl.Text=""; blMultLbl.Parent=blCard

	local blDescBox = Instance.new("Frame"); blDescBox.Size=UDim2.new(1,0,0,80); blDescBox.BackgroundColor3=Color3.fromRGB(8,6,20); corner(blDescBox,8); stroke(blDescBox,C.dim,1); blDescBox.Visible=false; blDescBox.Parent=p
	local blDescTitle = Instance.new("TextLabel"); blDescTitle.BackgroundTransparency=1; blDescTitle.Position=UDim2.new(0,10,0,6); blDescTitle.Size=UDim2.new(1,-20,0,14); blDescTitle.Font=Enum.Font.GothamBold; blDescTitle.TextSize=12; blDescTitle.TextColor3=C.text; blDescTitle.TextXAlignment=Enum.TextXAlignment.Left; blDescTitle.Text=""; blDescTitle.Parent=blDescBox
	local blDescBody = Instance.new("TextLabel"); blDescBody.BackgroundTransparency=1; blDescBody.Position=UDim2.new(0,10,0,22); blDescBody.Size=UDim2.new(1,-20,0,52); blDescBody.Font=Enum.Font.Gotham; blDescBody.TextSize=13; blDescBody.TextColor3=C.dim; blDescBody.TextXAlignment=Enum.TextXAlignment.Left; blDescBody.TextWrapped=true; blDescBody.Text=""; blDescBody.Parent=blDescBox

	local blRerollLbl = lbl(p, "Bloodline Rerolls: 0  (earn via Quests)", 11, C.dim)
	local blRollBtn = btn(p, "ROLL FOR BLOODLINE", C.accent, Color3.new(1,1,1), 14)
	blRollBtn.Size = UDim2.new(1,0,0,44)
	local blRerollBtn = btn(p, "USE REROLL  (costs 1)", Color3.fromRGB(30,40,60), C.dim, 12)
	blRerollBtn.Size = UDim2.new(1,0,0,36)

	local function updateBLRerollDisplay()
		blRerollLbl.Text = "Bloodline Rerolls: "..tostring(G.bloodlineRerolls).."  (earn via Quests)"
		blRerollBtn.TextColor3 = G.bloodlineRerolls > 0 and Color3.fromRGB(200,100,255) or C.dim
	end

	refreshBloodlineUI = function()
		if not G.bloodline then return end
		local bl = G.bloodline
		local rc = BL_RARITY_COLORS[bl.rarity] or C.dim  -- rarity color only
		blIcon.Text = bl.icon or "?"; blIcon.TextColor3 = rc
		blNameLbl.Text = bl.name; blNameLbl.TextColor3 = rc
		blRarityLbl.Text = "["..bl.rarity.."]"; blRarityLbl.TextColor3 = rc
		local kstr = bl.karmaMod > 0 and "+Karma "..bl.karmaMod or (bl.karmaMod < 0 and "Karma "..bl.karmaMod or "Neutral karma")
		blStatLbl.Text = "Qi x"..(bl.qiMult or 1).."  HP x"..(bl.vitalMult or 1).."  "..kstr
		blMultLbl.Text = "x"..string.format("%.2f", XianSystems.getBloodlineQiMult(G)).."  Vit x"..string.format("%.2f", XianSystems.getBloodlineVitalMult(G))
		stroke(blCard, rc, 2)
		blDescBox.Visible = true; stroke(blDescBox, rc, 1)
		blDescTitle.Text = (bl.icon or "?").."  "..bl.name.."  ["..bl.rarity.."]"
		blDescTitle.TextColor3 = rc
		local info = "Qi x"..(bl.qiMult or 1).."  HP x"..(bl.vitalMult or 1).."  "..kstr
		if bl.pathAffinity then info = info.."  Affinity: "..bl.pathAffinity:upper() end
		if bl.specialBloodlineEffect then info = info.."  ★ "..bl.specialBloodlineEffect.desc
		elseif bl.desc then info = info.."  "..(bl.desc or "") end
		blDescBody.Text = info
		updateBLRerollDisplay()
	end
	G._refreshBloodlineUI = refreshBloodlineUI
	updateBLRerollDisplay()

	local function doBLRoll()
		if _rollLocked then addLog("Still animating..."); return end
		local rolledRarity = rollWeighted(BL_WEIGHTS)
		local pool = {}
		for _, bl in ipairs(XianSystems.BLOODLINES) do if bl.rarity==rolledRarity then table.insert(pool,bl) end end
		if #pool==0 then for _, bl in ipairs(XianSystems.BLOODLINES) do table.insert(pool,bl) end end
		local picked = pool[RNG:NextInteger(1,#pool)]
		local rc = BL_RARITY_COLORS[picked.rarity] or C.gold
		local spinPool = {}
		for _, bl in ipairs(XianSystems.BLOODLINES) do table.insert(spinPool,{icon=bl.icon,name=bl.name,rarity=bl.rarity}) end
		doSpinReveal(spinPool, {icon=picked.icon,name=picked.name,rarity=picked.rarity}, rc,
			picked.name.."  ["..picked.rarity.."]", function()
				G.bloodline = picked
				addLog("Bloodline: ["..rolledRarity.."] "..picked.name)
				refreshBloodlineUI(); recalcMult(); recalcHp(); updateArt()
			end)
	end

	blRollBtn.MouseButton1Click:Connect(function()
		if G.bloodline then addLog("Already have a bloodline! Use Reroll to change."); return end
		doBLRoll()
	end)
	blRerollBtn.MouseButton1Click:Connect(function()
		if G.bloodlineRerolls <= 0 then addLog("No bloodline rerolls! Complete quests to earn them."); return end
		G.bloodlineRerolls = G.bloodlineRerolls - 1
		doBLRoll(); updateBLRerollDisplay()
	end)

	hline(p)
	do
		local blItems = {}
		for _, b in ipairs(XianSystems.BLOODLINES) do
			local rc = b.color or C.dim
			local extra = ""
			if b.qiMult and b.qiMult > 1 then extra = "Qi x"..string.format("%.2f",b.qiMult) end
			table.insert(blItems, {name=b.name, rarity=b.rarity, rarityColor=rc, icon=b.icon, extra=extra})
		end
		makeRatesDropdown(p, blItems, "Bloodline Rates  (all rarities)")
	end
	lbl(p, "ALL BLOODLINES  (reference)", 11, C.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	lbl(p, "You cannot select bloodlines freely. Roll above to receive one.", 9, C.dim)
	local BL_RARITY_ORDER = {Common=1,Uncommon=2,Rare=3,Epic=4,Transcendent=5,Celestial=6,Legendary=7,Mythic=8,Divine=9}
	local sortedBL = {}; for _,b in ipairs(XianSystems.BLOODLINES) do table.insert(sortedBL, b) end
	table.sort(sortedBL, function(a,b) return (BL_RARITY_ORDER[a.rarity] or 0) < (BL_RARITY_ORDER[b.rarity] or 0) end)
	for _, bl in ipairs(sortedBL) do
		local rc = BL_RARITY_COLORS[bl.rarity] or C.dim  -- rarity color only, no custom overrides
		local card = Instance.new("Frame"); card.Size=UDim2.new(1,0,0,76); card.BackgroundColor3=C.panel; corner(card,8); stroke(card,rc,1); card.Parent=p
		local bi = Instance.new("TextLabel"); bi.AnchorPoint=Vector2.new(0,0.5); bi.Position=UDim2.new(0,8,0.5,0); bi.Size=UDim2.new(0,24,0,24); bi.BackgroundTransparency=1; bi.Font=Enum.Font.GothamBold; bi.TextSize=15; bi.TextColor3=rc; bi.Text=bl.icon or "?"; bi.Parent=card
		local bn = Instance.new("TextLabel"); bn.BackgroundTransparency=1; bn.TextSize=12; bn.Font=Enum.Font.GothamBold; bn.TextColor3=rc; bn.TextXAlignment=Enum.TextXAlignment.Left; bn.Position=UDim2.new(0,40,0,4); bn.Size=UDim2.new(0.75,0,0,14); bn.Text=bl.name; bn.Parent=card
		local br = Instance.new("TextLabel"); br.BackgroundTransparency=1; br.TextSize=12; br.Font=Enum.Font.Gotham; br.TextColor3=rc; br.TextXAlignment=Enum.TextXAlignment.Left; br.Position=UDim2.new(0,40,0,20); br.Size=UDim2.new(0.75,0,0,11); br.Text="["..bl.rarity.."]  "..(bl.pathAffinity and ("Affinity: "..bl.pathAffinity:upper()) or "No affinity"); br.Parent=card
		local kstr2 = bl.karmaMod>0 and ("+Karma "..bl.karmaMod) or (bl.karmaMod<0 and ("Karma "..bl.karmaMod) or "Neutral")
		local bst = Instance.new("TextLabel"); bst.BackgroundTransparency=1; bst.TextSize=12; bst.Font=Enum.Font.Gotham; bst.TextColor3 = rc; bst.TextXAlignment=Enum.TextXAlignment.Left; bst.Position=UDim2.new(0,40,0,33); bst.Size=UDim2.new(0.75,0,0,11); bst.Text="Qi x"..(bl.qiMult or 1).."  HP x"..(bl.vitalMult or 1).."  "..kstr2; bst.Parent=card
		local bef = Instance.new("TextLabel"); bef.BackgroundTransparency=1; bef.TextSize=8; bef.Font=Enum.Font.Gotham; bef.TextColor3=bl.specialBloodlineEffect and C.gold or C.grey; bef.TextXAlignment=Enum.TextXAlignment.Left; bef.TextWrapped=true; bef.Position=UDim2.new(0,40,0,46); bef.Size=UDim2.new(0.75,0,0,14); bef.Text=bl.specialBloodlineEffect and ("★ "..(bl.specialBloodlineEffect.desc or ""):sub(1,60)) or (bl.desc or ""):sub(1,60); bef.Parent=card
	end
end
do
	-- ── Full-screen star background ──────────────────────────────────────────
	local sm = Instance.new("Frame")
	sm.Name             = "StartMenu"
	sm.Size             = UDim2.new(1,0,1,0)
	sm.BackgroundColor3 = Color3.fromRGB(3,2,10)
	sm.BorderSizePixel  = 0
	sm.ZIndex           = 100
	sm.Parent           = gui
	sm.BackgroundTransparency = 1  -- starts hidden; entrance animation fades in

	local function spawnMenuStar(minSz, maxSz, minAlpha, maxAlpha, zIdx, driftAmt)
		local s = Instance.new("Frame")
		s.Size             = UDim2.new(0,RNG:NextInteger(minSz,maxSz),0,RNG:NextInteger(minSz,maxSz))
		s.Position         = UDim2.new(RNG:NextNumber(),0,RNG:NextNumber(),0)
		local b            = RNG:NextInteger(170,255)
		local tint         = RNG:NextInteger(1,3)
		if tint==2 then s.BackgroundColor3=Color3.fromRGB(b-15,b-8,b)
		elseif tint==3 then s.BackgroundColor3=Color3.fromRGB(b,b-8,b-22)
		else s.BackgroundColor3=Color3.fromRGB(b,b,b) end
		s.BackgroundTransparency = RNG:NextNumber(minAlpha,maxAlpha)
		s.BorderSizePixel        = 0
		s.ZIndex                 = zIdx
		s.Parent                 = sm
		local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(1,0); c.Parent=s
		local function twinkle()
			if not s.Parent then return end
			tw(s,{BackgroundTransparency=RNG:NextNumber(0.1,0.85)},RNG:NextNumber(1.2,3.5))
			task.delay(RNG:NextNumber(1.2,3.5), twinkle)
		end
		task.spawn(twinkle)
		if driftAmt > 0 then
			local cx,cy = s.Position.X.Scale, s.Position.Y.Scale
			local t0    = tick()+RNG:NextNumber(0,80)
			RunService.Heartbeat:Connect(function()
				if not s.Parent then return end
				local t = tick()-t0
				s.Position = UDim2.new((cx+math.sin(t*driftAmt)*0.003)%1,0,(cy+math.cos(t*driftAmt*0.6)*0.0015)%1,0)
			end)
		end
	end
	for _=1,160 do spawnMenuStar(1,2,0.15,0.55,101,0)     end
	for _=1,50  do spawnMenuStar(2,3,0.10,0.45,102,0.012) end
	for _=1,16  do spawnMenuStar(3,4,0.05,0.30,103,0.035) end


	local mc = Instance.new("ScrollingFrame")
	mc.AnchorPoint          = Vector2.new(0.5,0.5)
	mc.Position             = UDim2.new(0.5,0,0.5,0)
	mc.Size                 = UDim2.new(0,500,0.90,0)
	mc.CanvasSize           = UDim2.new(0,0,0,0)
	mc.AutomaticCanvasSize  = Enum.AutomaticSize.Y
	mc.ScrollBarThickness   = 3
	mc.ScrollBarImageColor3 = Color3.fromRGB(100,80,160)
	mc.BackgroundColor3     = Color3.fromRGB(7,5,16)
	mc.BackgroundTransparency = 0
	mc.BorderSizePixel      = 0
	mc.ZIndex               = 104
	corner(mc,14)
	stroke(mc, Color3.fromRGB(80,55,140), 1.5)
	mc.Parent = sm
	vlst(mc,12); pad(mc,28,28,28,28)
	-- Start hidden — staggered entrance runs after all content is built
	mc.Position             = UDim2.new(0.5, 0, 0.68, 0)
	mc.BackgroundTransparency = 1


	local mt = Instance.new("TextLabel")
	mt.Text="XIAN"; mt.Font=Enum.Font.GothamBold; mt.TextSize=76
	mt.TextColor3=C.gold; mt.BackgroundTransparency=1
	mt.Size=UDim2.new(1,0,0,82); mt.TextXAlignment=Enum.TextXAlignment.Center
	mt.ZIndex=105; mt.Parent=mc

	local ms = Instance.new("TextLabel")
	ms.Text="THE PATH OF XIAN"; ms.Font=Enum.Font.GothamBold; ms.TextSize=15
	ms.TextColor3=Color3.fromRGB(150,195,255); ms.BackgroundTransparency=1
	ms.Size=UDim2.new(1,0,0,20); ms.TextXAlignment=Enum.TextXAlignment.Center
	ms.ZIndex=105; ms.Parent=mc

	local mv = Instance.new("TextLabel")
	mv.Text="v10.0  -  The Sealed Throne"; mv.Font=Enum.Font.GothamSemibold; mv.TextSize=11
	mv.TextColor3=C.dim; mv.BackgroundTransparency=1
	mv.Size=UDim2.new(1,0,0,14); mv.TextXAlignment=Enum.TextXAlignment.Center
	mv.ZIndex=105; mv.Parent=mc

	task.spawn(function()
		while mc and mc.Parent do
			tw(mt,{TextTransparency=0.12},2.0); task.wait(2.1)
			tw(mt,{TextTransparency=0},2.0);    task.wait(2.1)
		end
	end)

	local function mdiv() local f=hline(mc); f.ZIndex=105; f.BackgroundColor3=Color3.fromRGB(60,45,100); return f end
	mdiv()

	local cpl = Instance.new("TextLabel")
	cpl.Text="CHOOSE YOUR PATH"; cpl.Font=Enum.Font.GothamBold; cpl.TextSize=14
	cpl.TextColor3=C.gold; cpl.BackgroundTransparency=1
	cpl.Size=UDim2.new(1,0,0,20); cpl.TextXAlignment=Enum.TextXAlignment.Center
	cpl.ZIndex=105; cpl.Parent=mc

	local pgrid = Instance.new("Frame")
	pgrid.Size=UDim2.new(1,0,0,0); pgrid.AutomaticSize=Enum.AutomaticSize.Y
	pgrid.BackgroundTransparency=1; pgrid.ZIndex=105; pgrid.Parent=mc
	local pgl=Instance.new("UIListLayout"); pgl.SortOrder=Enum.SortOrder.LayoutOrder; pgl.Padding=UDim.new(0,8); pgl.Parent=pgrid

	local row1=Instance.new("Frame"); row1.Size=UDim2.new(1,0,0,148); row1.BackgroundTransparency=1; row1.LayoutOrder=1; row1.ZIndex=105; row1.Parent=pgrid
	local r1l=Instance.new("UIListLayout"); r1l.FillDirection=Enum.FillDirection.Horizontal; r1l.Padding=UDim.new(0,7); r1l.HorizontalAlignment=Enum.HorizontalAlignment.Center; r1l.Parent=row1
	local row2=Instance.new("Frame"); row2.Size=UDim2.new(1,0,0,148); row2.BackgroundTransparency=1; row2.LayoutOrder=2; row2.ZIndex=105; row2.Parent=pgrid
	local r2l=Instance.new("UIListLayout"); r2l.FillDirection=Enum.FillDirection.Horizontal; r2l.Padding=UDim.new(0,7); r2l.HorizontalAlignment=Enum.HorizontalAlignment.Center; r2l.Parent=row2

	local PATHS = {
		{id="beast",     label="BEAST",     icon="虎", color=C.beast,                    row=row1, unlockReinc=0,
		 desc="Raw power and primal instinct. Body multiplier x2, HP scales with realm. Monster cores provide massive Qi bursts.",
		 warn="PRIMAL PATH: Beastly Tendencies linger when leaving. HP bonus but Qi penalty on exit.", warnColor=Color3.fromRGB(255,140,40)},
		{id="demon",     label="DEMON",     icon="魔", color=C.demon,                    row=row1, unlockReinc=0,
		 desc="Highest base Qi gain in the game. Karma corrodes -0.05 per cultivate. Unlocks demonic elements and Asura clans.",
		 warn="DARK PATH: Karma corrodes each cultivate. All path exits carry Demonic Taint.", warnColor=Color3.fromRGB(255,60,60)},
		{id="human",     label="HUMAN",     icon="道", color=C.human,                    row=row1, unlockReinc=0,
		 desc="Balance, insight and wisdom. Bonus Spirit Stones from all sources. Sect synergies amplified. Stable karma growth.",
		 warn="BALANCED PATH: Slight instinct penalty when going Beast. No penalty choosing Demon.", warnColor=Color3.fromRGB(180,220,255)},
		{id="architect", label="ARCHITECT", icon="術", color=Color3.fromRGB(60,200,180), row=row2, unlockReinc=3,
		 desc="Formation mastery and tactical Qi redirection. Sect bonuses amplified. Lower Abode karma requirements. Requires 3 reincarnations.",
		 warn="FORMATION PATH: Vulnerable to Demonic Taint on entry. Requires 3 reincarnations.", warnColor=Color3.fromRGB(60,200,180)},
		{id="weaver",    label="WEAVER",    icon="縷", color=Color3.fromRGB(200,100,240),row=row2, unlockReinc=5,
		 desc="Soul and fate manipulation. Insight doubled. Rare gacha drop rates increased. Karma control mastery. Requires 5 reincarnations.",
		 warn="FATE PATH: Vulnerable to Demonic Taint. Karma control reduces penalties. Requires 5 reincarnations.", warnColor=Color3.fromRGB(200,100,240)},
	}

	local selectedPath = "none"
	local pathBtns_    = {}
	local baseCol      = Color3.fromRGB(9,7,20)

	local mst = Instance.new("TextLabel")
	mst.Text="Select a path above, then begin your cultivation."
	mst.Font=Enum.Font.GothamBold; mst.TextSize=12
	mst.TextColor3=C.dim; mst.BackgroundTransparency=1
	mst.Size=UDim2.new(1,0,0,28); mst.TextXAlignment=Enum.TextXAlignment.Center
	mst.TextWrapped=true; mst.ZIndex=105

	for _, pd in ipairs(PATHS) do
		local locked  = G.reincarnations < pd.unlockReinc
		local pathCol = locked and Color3.fromRGB(65,60,80) or pd.color
		local wc_     = pd.warnColor or pathCol

		local pb = Instance.new("TextButton")
		pb.Size=UDim2.new(0,146,0,148); pb.BackgroundColor3=baseCol; pb.AutoButtonColor=false
		pb.Text=""; pb.ZIndex=106; pb.Parent=pd.row
		corner(pb,10); stroke(pb, pathCol, locked and 0.5 or 1.8)

		local band = Instance.new("Frame")
		band.Size=UDim2.new(1,0,0,56); band.BackgroundColor3=pathCol:Lerp(Color3.new(0,0,0),0.75)
		band.BorderSizePixel=0; band.ZIndex=107; corner(band,10); band.Parent=pb

		local iconLbl = Instance.new("TextLabel")
		iconLbl.Text=locked and "?" or pd.icon; iconLbl.Font=Enum.Font.GothamBold; iconLbl.TextSize=36
		iconLbl.TextColor3=pathCol; iconLbl.BackgroundTransparency=1
		iconLbl.Size=UDim2.new(1,0,1,0); iconLbl.TextXAlignment=Enum.TextXAlignment.Center
		iconLbl.ZIndex=108; iconLbl.Parent=band

		local nl = Instance.new("TextLabel")
		nl.Text=locked and (pd.label.." [LOCKED]") or pd.label; nl.Font=Enum.Font.GothamBold; nl.TextSize=12
		nl.TextColor3=locked and Color3.fromRGB(90,85,110) or C.text; nl.BackgroundTransparency=1
		nl.Size=UDim2.new(1,0,0,16); nl.Position=UDim2.new(0,0,0,58)
		nl.TextXAlignment=Enum.TextXAlignment.Center; nl.ZIndex=107; nl.Parent=pb

		local dl = Instance.new("TextLabel")
		dl.Text=locked and ("LOCKED — Unlock at "..pd.unlockReinc.." Reincarnations") or pd.desc
		dl.Font=Enum.Font.Gotham; dl.TextSize=10
		dl.TextColor3=locked and Color3.fromRGB(200,170,60) or C.dim; dl.BackgroundTransparency=1
		dl.TextWrapped=true; dl.Size=UDim2.new(1,-10,0,62); dl.Position=UDim2.new(0,5,0,76)
		dl.TextXAlignment=Enum.TextXAlignment.Center; dl.ZIndex=107; dl.Parent=pb

		if not locked then
			local warnOverlay=Instance.new("Frame"); warnOverlay.Size=UDim2.new(1,0,0,148); warnOverlay.Position=UDim2.new(0,0,0,0)
			warnOverlay.BackgroundColor3=wc_:Lerp(Color3.new(0,0,0),0.70); warnOverlay.BackgroundTransparency=1
			warnOverlay.BorderSizePixel=0; warnOverlay.ZIndex=110; corner(warnOverlay,10); warnOverlay.Parent=pb
			local warnTxt=Instance.new("TextLabel"); warnTxt.BackgroundTransparency=1; warnTxt.TextSize=11
			warnTxt.Font=Enum.Font.GothamBold; warnTxt.TextColor3=wc_; warnTxt.TextWrapped=true
			warnTxt.TextXAlignment=Enum.TextXAlignment.Center; warnTxt.Position=UDim2.new(0,8,0,62)
			warnTxt.Size=UDim2.new(1,-16,0,76); warnTxt.Text="⚠  "..(pd.warn or "")
			warnTxt.TextTransparency=1; warnTxt.ZIndex=111; warnTxt.Parent=pb
			pb.MouseEnter:Connect(function()
				tw(nl,{TextTransparency=1},0.10); tw(dl,{TextTransparency=1},0.10)
				tw(warnOverlay,{BackgroundTransparency=0.40},0.14); tw(warnTxt,{TextTransparency=0},0.14)
			end)
			pb.MouseLeave:Connect(function()
				tw(nl,{TextTransparency=0},0.16); tw(dl,{TextTransparency=0},0.16)
				tw(warnOverlay,{BackgroundTransparency=1},0.18); tw(warnTxt,{TextTransparency=1},0.18)
			end)
		end

		pathBtns_[pd.id]={b=pb,c=pd.color,locked=locked}
		local pid=pd.id; local unlockR=pd.unlockReinc; local pdWarn=pd.warn; local pdWC=pd.warnColor
		pb.MouseButton1Click:Connect(function()
			if G.reincarnations < unlockR then
					addLog(pd.label.." locked - need "..unlockR.." REINCARNATIONS")
				tw(pb,{BackgroundColor3=Color3.fromRGB(55,15,15)},0.10)
				task.delay(0.28, function() tw(pb,{BackgroundColor3=baseCol},0.28) end); return
			end
			selectedPath=pid
			for xid,xpd in pairs(pathBtns_) do
				local chosen=xid==pid
				tw(xpd.b,{BackgroundColor3=chosen and xpd.c:Lerp(Color3.new(0,0,0),0.52) or baseCol},0.14)
				stroke(xpd.b, chosen and xpd.c or (xpd.locked and Color3.fromRGB(65,60,80) or xpd.c), chosen and 2.5 or 1)
			end
			if pdWarn then mst.Text="⚠  "..pdWarn; tw(mst,{TextColor3=pdWC or C.red},0.10)
			else mst.Text="Path chosen. Begin your cultivation below."; tw(mst,{TextColor3=C.green},0.18) end
		end)
	end

	mst.Parent=mc
	mdiv()

	local beginBtn=Instance.new("TextButton"); beginBtn.Size=UDim2.new(1,0,0,52); beginBtn.BackgroundColor3=C.accent
	beginBtn.Font=Enum.Font.GothamBold; beginBtn.TextSize=17; beginBtn.TextColor3=Color3.new(1,1,1)
	beginBtn.Text="  BEGIN YOUR JOURNEY  "; beginBtn.AutoButtonColor=false; beginBtn.ZIndex=105
	corner(beginBtn,10); stroke(beginBtn,C.gold,0.8); beginBtn.Parent=mc

	task.spawn(function()
		while mc and mc.Parent do
			if selectedPath~="none" then
				tw(beginBtn,{BackgroundColor3=C.accent:Lerp(Color3.fromRGB(180,110,255),0.28)},0.9); task.wait(0.95)
				tw(beginBtn,{BackgroundColor3=C.accent},0.9); task.wait(0.95)
			else task.wait(0.2) end
		end
	end)
	beginBtn.MouseEnter:Connect(function() if selectedPath~="none" then tw(beginBtn,{BackgroundColor3=C.accent:Lerp(Color3.new(1,1,1),0.07)},0.10) end end)
	beginBtn.MouseLeave:Connect(function() tw(beginBtn,{BackgroundColor3=C.accent},0.14) end)

	mdiv()

	local devName=Instance.new("TextLabel"); devName.BackgroundTransparency=1; devName.TextSize=14; devName.Font=Enum.Font.GothamBold
	devName.TextColor3=C.gold; devName.TextXAlignment=Enum.TextXAlignment.Center
	devName.Size=UDim2.new(1,0,0,18); devName.Text="Mugenr  (tyrengramm)"; devName.ZIndex=105; devName.Parent=mc
	local devSub=Instance.new("TextLabel"); devSub.BackgroundTransparency=1; devSub.TextSize=10; devSub.Font=Enum.Font.Gotham
	devSub.TextColor3=C.dim; devSub.TextXAlignment=Enum.TextXAlignment.Center
	devSub.Size=UDim2.new(1,0,0,13); devSub.Text="THE PATH OF XIAN"; devSub.ZIndex=105; devSub.Parent=mc


	-- ── Menu entrance: staggered reveal after all content is built ─────────
	task.spawn(function()
		-- Phase 1: background fades in
		task.wait(0.05)
		tw(sm, {BackgroundTransparency = 0}, 0.85)

		-- Phase 2: card sweeps up from below and fades in (0.20s after bg starts)
		task.wait(0.20)
		tw(mc, {Position = UDim2.new(0.5,0,0.5,0), BackgroundTransparency = 0}, 0.52)

		-- Phase 3: stagger-reveal mc children by LayoutOrder
		task.wait(0.22)
		local children = mc:GetChildren()
		table.sort(children, function(a, b)
			local ao = (a:IsA("GuiObject") and a.LayoutOrder) or 999
			local bo = (b:IsA("GuiObject") and b.LayoutOrder) or 999
			return ao < bo
		end)
		local staggerDelay = 0
		for _, child in ipairs(children) do
			if child:IsA("GuiObject") then
				-- Hide text elements initially
				pcall(function() child.TextTransparency = 1 end)
				pcall(function() child.ImageTransparency = 1 end)
				local c = child
				task.delay(staggerDelay, function()
					if c and c.Parent then
						pcall(function() tw(c, {TextTransparency = 0, ImageTransparency = 0}, 0.30) end)
					end
				end)
				staggerDelay = staggerDelay + 0.04
			end
		end
	end)
	local _journeyStarted = false  -- hard debounce: journey can only begin once per session
	beginBtn.MouseButton1Click:Connect(function()
		if _journeyStarted then return end  -- block all subsequent clicks
		if selectedPath=="none" then
			tw(mst,{TextColor3=C.red},0.08); mst.Text="Please choose a path first."
			tw(beginBtn,{BackgroundColor3=Color3.fromRGB(70,18,18)},0.08)
			task.delay(0.26,function() tw(beginBtn,{BackgroundColor3=C.accent},0.28) end)
			task.delay(1.4,function() if selectedPath=="none" then mst.Text="Select a path above, then begin your cultivation."; tw(mst,{TextColor3=C.dim},0.3) end end)
			return
		end
		_journeyStarted = true  -- lock immediately — no more clicks
		beginBtn.Active = false; beginBtn.AutoButtonColor = false  -- visual lock
		G.path = selectedPath

		-- ── Cinematic transition: menu → gameplay ───────────────────────────
		task.spawn(function()
			local pathCol = selectedPath=="demon" and Color3.fromRGB(160,30,220)
				or selectedPath=="beast" and Color3.fromRGB(60,180,80)
				or Color3.fromRGB(80,140,255)
			local pathColDim = selectedPath=="demon" and Color3.fromRGB(60,8,90)
				or selectedPath=="beast" and Color3.fromRGB(12,50,18)
				or Color3.fromRGB(14,28,70)

			-- 1. BEGIN button pulses to path color
			tw(beginBtn, {BackgroundColor3 = pathCol}, 0.10)
			task.wait(0.12)

			-- 2. Card shakes (offset left-right twice) then compresses
			tw(mc, {Position = UDim2.new(0.51,0,0.5,0)}, 0.05)
			task.wait(0.05)
			tw(mc, {Position = UDim2.new(0.49,0,0.5,0)}, 0.05)
			task.wait(0.05)
			tw(mc, {Position = UDim2.new(0.5,0,0.5,0), Size = UDim2.new(0,360,mc.Size.Y.Scale,0)}, 0.14)
			task.wait(0.08)

			-- 3. Path-color radial bloom: expand from card center outward
			local bloom = Instance.new("Frame")
			bloom.AnchorPoint = Vector2.new(0.5,0.5)
			bloom.Position = UDim2.new(0.5,0,0.5,0)
			bloom.Size = UDim2.new(0,0,0,0)
			bloom.BackgroundColor3 = pathCol
			bloom.BackgroundTransparency = 0.2
			bloom.BorderSizePixel = 0
			bloom.ZIndex = 190
			bloom.Parent = gui
			local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1,0); bc.Parent = bloom
			tw(bloom, {Size=UDim2.new(2.8,0,2.8,0), BackgroundTransparency=1}, 0.45)
			task.wait(0.12)

			-- 4. White flash — soul leaving the mortal realm
			local flash = Instance.new("Frame")
			flash.Size = UDim2.new(1,0,1,0)
			flash.BackgroundColor3 = Color3.new(1,1,1)
			flash.BackgroundTransparency = 0
			flash.BorderSizePixel = 0
			flash.ZIndex = 195
			flash.Parent = gui
			tw(flash, {BackgroundTransparency = 1}, 0.18)
			task.wait(0.10)

			-- 5. Black cover slams in
			local cover = Instance.new("Frame")
			cover.Size = UDim2.new(1,0,1,0)
			cover.BackgroundColor3 = Color3.new(0,0,0)
			cover.BackgroundTransparency = 1
			cover.BorderSizePixel = 0
			cover.ZIndex = 200
			cover.Parent = gui
			tw(cover, {BackgroundTransparency = 0}, 0.28)
			task.wait(0.32)



			-- 6. Destroy menu, reveal game — ALL wrapped so cover always fades even on error
			local ok, err = pcall(function()
				pcall(function() sm:Destroy() end)
				pcall(function() bloom:Destroy() end)
				pcall(function() flash:Destroy() end)
				G._gameHasStarted = true
				if ctx and ctx.BG then ctx.BG.Visible = true end
				if ctx and ctx.logFrame then ctx.logFrame.Visible = true end
				pcall(function() recalcMult() end)
				pcall(function() switchTab("story") end)
				pcall(function() updateArt() end)
				pcall(function() updateSidebar() end)
				pcall(function() refreshUpgradeUI() end)
				pcall(function() addLog("PATH OF "..G.path:upper().." — your journey begins.") end)
				pcall(function() chapterLabel.Text = "Path: "..G.path:sub(1,1):upper()..G.path:sub(2) end)
			end)
			if err then warn("XianGame2 transition error: "..tostring(err)) end

			-- 7. ALWAYS fade and destroy the cover — no error can leave screen black
			local TS = game:GetService("TweenService")
			cover.BackgroundColor3 = pathColDim
			TS:Create(cover, TweenInfo.new(0.20, Enum.EasingStyle.Quad), {BackgroundTransparency=0.7}):Play()
			task.wait(0.22)
			cover.BackgroundColor3 = Color3.new(0,0,0)
			TS:Create(cover, TweenInfo.new(0.55, Enum.EasingStyle.Quad), {BackgroundTransparency=1}):Play()
			task.wait(0.60)
			pcall(function() cover:Destroy() end)

			-- ── TUTORIAL (first-time players only) ─────────────────────────
			if not G.flags.tutorialDone and (G.reincarnations or 0) == 0 then
				task.spawn(function()
					-- Wait until XianIntroScreen is fully gone before showing tutorial
					local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
					local deadline = tick() + 15
					while tick() < deadline do
						if not pg:FindFirstChild("XianIntroScreen") then break end
						task.wait(0.2)
					end
					task.wait(0.6) -- brief pause after intro clears

					local nl = string.char(10)

					-- ── Step data ──────────────────────────────────────────────
					local STEPS = {
						-- ── STORY MODE FIRST ─────────────────────────────────
						{title="STORY MODE  -  The Heart of Xian",
						 body="Welcome to Xian: Path of Cultivation."..nl..nl.."You are not just playing a game. You were pulled inside one."..nl..nl.."STORY MODE is the main feature. Everything  -  your path, your karma, your loops, your choices  -  flows from the Story tab."..nl..nl.."Start there. Read 'An ordinary afternoon'. Click through each instant action. The god Xian will speak to you. Your journey begins the moment you make your first choice."},
						{title="How Story Mode Works",
						 body="The STORY tab has three columns:"..nl..nl.."INSTANT ACTIONS (left)  -  your story steps. The top card shows where you are. The glowing card below it is the next step. Click it to advance forever."..nl..nl.."LOOP ACTIONS (middle)  -  repeating rewards at your current location. Click to start, click to stop. They run automatically."..nl..nl.."CHOICES (right)  -  NPC conversations and major decisions. Each one affects your karma and branches your story."},
						{title="Xian Speaks to You",
						 body="When you reach 'Enter the World', the god Xian addresses you directly."..nl..nl.."What Xian says depends on your path:"..nl.."  - No path chosen: Xian sees raw potential"..nl.."  - Beast path: Xian speaks of instinct and hunger"..nl.."  - Human path: Xian speaks of discipline and virtue"..nl.."  - Demon path: Xian speaks of power and consequence"..nl..nl.."After reincarnation or Nirvana, Xian remembers your past life, your hybrid path, and asks: how will your story go now?"},
						{title="Five Paths After Entry",
						 body="After 'Enter the World', five instant action cards appear simultaneously."..nl..nl.."The options change based on your chosen cultivation path:"..nl.."  - Neutral: wander, town, temple, ravine, or caravan"..nl.."  - Beast: hunt, bond, river, den, or wilderness"..nl.."  - Human: temple, protect, scholar, healer, or court"..nl.."  - Demon: seize, consume, pact, ruins, or blood fields"..nl.."  - Hybrid path: its own five options"..nl..nl.."Each path leads to different loop rewards, different NPCs, and different story branches."},
						{title="Karma  -  The Force That Shapes You",
						 body="Every choice carries a karma value shown on the card."..nl..nl.."Positive karma: virtue, mercy, restraint"..nl.."Negative karma: ambition, predation, selfishness"..nl.."Neutral: balanced or calculating"..nl..nl.."Karma affects:"..nl.."  - Which story paths Xian opens to you"..nl.."  - Your gacha roll luck"..nl.."  - How NPCs react in later chapters"..nl.."  - Your alignment when you reincarnate"..nl..nl.."Karma follows you across lifetimes. Choose with intent."},
						{title="The Cultivate Tab",
						 body="CULTIVATE is your progression engine. Press the button to accumulate Qi."..nl..nl.."There are 15 stages per Major Realm:"..nl.."  Stages I-X: equal weight (5% each)"..nl.."  Stages XI-XIII: heavier (8.3% each)"..nl.."  Stage XIV: the wall (16.7%)"..nl.."  Stage XV: the breakthrough gate (25%)"..nl..nl.."There are 30 Major Realms total. Choose your path (Beast / Human / Demon) to begin. Your path determines your base Qi gain and your story variants."},
						{title="Your Qi Multiplier",
						 body="Your total Qi multiplier compounds from many sources:"..nl.."  - Path bonus (Beast=3x, Human=2.5x, Demon=5x base)"..nl.."  - Bloodline rarity bonus"..nl.."  - Clan bonus"..nl.."  - Elemental affinity mult"..nl.."  - Sect multiplier"..nl.."  - Upgrade purchases (Stones tab)"..nl.."  - Reincarnation tree bonuses"..nl..nl.."Stack every source. A fully invested player at high realm is thousands of times faster than a new player. That gap is the game."},
						{title="Spirit Stones and Upgrades",
						 body="SPIRIT STONES are the secondary currency."..nl..nl.."Earn them from: Jobs, Quests, story loop actions, and the caravan/town story paths."..nl..nl.."Spend them in the STONES tab for permanent Qi multiplier upgrades. These never reset on reincarnation."..nl..nl.."The upgrade tiers are named for stone types: Spirit Stone (early), Mid-Grade (realm 3+), High-Grade (realm 6+), Immortal Stone (realm 10+), up to Chaos Pebble (realm 20+)."},
						{title="Elements, Bloodlines and Clans",
						 body="Three gacha systems add permanent power:"..nl..nl.."ELEMENTS  -  roll in the Elements tab. Each roll permanently adds mult and biases future rolls. The spinning gacha display shows your roll in real time over 5 seconds."..nl..nl.."BLOODLINE  -  your ancestral power. Rolls persist through all reincarnations. Divine is the rarest."..nl..nl.."CLAN  -  your martial lineage. 10-minute join/leave cooldown. Clan bonus multiplies on top of everything else."},
						{title="Reincarnation and Nirvana",
						 body="When you hit the required realm, REINCARNATE on the Rebirth tab."..nl..nl.."You keep: Bloodline, Clan, Elements, Path Tree upgrades."..nl.."You reset: Realm, Qi, path (must re-choose)."..nl..nl.."After reincarnation, Xian speaks again  -  acknowledging your past, your hybrid path if formed, asking how your new story goes."..nl..nl.."NIRVANA is the deeper reset. Clears more but permanently raises your talent floor and grants +25x Qi mult per Nirvana completed."},
						{title="Your First Steps  -  Begin Here",
						 body="Follow this order:"..nl..nl.."  1.  Open the STORY tab"..nl.."  2.  Read 'An ordinary afternoon'  -  click NEXT"..nl.."  3.  Progress through: Loading Screen, Pulled In, Meet Xian"..nl.."  4.  Choose your response when Xian addresses you"..nl.."  5.  Click 'Enter the World'"..nl.."  6.  Select one of the five path options"..nl.."  7.  Start a loop action at your location"..nl.."  8.  Open Cultivate and choose your path"..nl.."  9.  Begin cultivating"..nl..nl.."The Story tab is not a side feature. It is the game. Everything else is in service of it."},
						{title="You Are Ready",
						 body="The god Xian is watching."..nl..nl.."Your karma follows you across lifetimes. Your choices are permanent. Your path shapes the story that follows."..nl..nl.."The EVENT LOG at the bottom of the Story tab records every decision. All tabs are in the two rows at the top of the screen."..nl..nl.."May your Qi flow without obstruction."..nl.."- Xian: Path of Cultivation  v9.5"},
					}
					local stepIndex = 1

					-- ── Build the overlay ──────────────────────────────────────
					local tOver = Instance.new("ScreenGui")
					tOver.Name = "TutorialOverlay"
					tOver.DisplayOrder = 1000  -- above intro (999) so it's always on top when it does appear
					tOver.IgnoreGuiInset = true
					tOver.ResetOnSpawn = false
					tOver.Parent = game:GetService("Players").LocalPlayer.PlayerGui

				-- Dark backdrop — starts transparent for entrance
					local backdrop = Instance.new("Frame")
					backdrop.Size = UDim2.new(1,0,1,0)
					backdrop.BackgroundColor3 = Color3.fromRGB(0,0,0)
					backdrop.BackgroundTransparency = 1  -- hidden initially
					backdrop.BorderSizePixel = 0
					backdrop.ZIndex = 1
					backdrop.Parent = tOver

				-- Central card — starts above screen for drop-in entrance
					local card = Instance.new("Frame")
					card.AnchorPoint = Vector2.new(0.5, 0.5)
					card.Position = UDim2.new(0.5, 0, -0.3, 0)  -- off-screen above
					card.Size = UDim2.new(0, 520, 0, 0)
					card.AutomaticSize = Enum.AutomaticSize.Y
					card.BackgroundColor3 = Color3.fromRGB(8, 5, 22)
					card.BackgroundTransparency = 1  -- hidden initially
					card.BorderSizePixel = 0
					card.ZIndex = 2
					card.Parent = tOver
					local cs = Instance.new("UIStroke"); cs.Color = C.gold; cs.Thickness = 1.5; cs.Parent = card
					local cp = Instance.new("UIPadding")
					cp.PaddingTop = UDim.new(0,22); cp.PaddingBottom = UDim.new(0,22)
					cp.PaddingLeft = UDim.new(0,26); cp.PaddingRight = UDim.new(0,26)
					cp.Parent = card
					local cl = Instance.new("UIListLayout")
					cl.FillDirection = Enum.FillDirection.Vertical
					cl.Padding = UDim.new(0,12)
					cl.SortOrder = Enum.SortOrder.LayoutOrder
					cl.Parent = card

					-- Title label
					local titleLbl = Instance.new("TextLabel")
					titleLbl.BackgroundTransparency = 1
					titleLbl.Size = UDim2.new(1,0,0,0)
					titleLbl.AutomaticSize = Enum.AutomaticSize.Y
					titleLbl.Font = Enum.Font.GothamBold
					titleLbl.TextSize = 20
					titleLbl.TextColor3 = C.gold
					titleLbl.TextWrapped = true
					titleLbl.TextXAlignment = Enum.TextXAlignment.Left
					titleLbl.Text = ""
					titleLbl.LayoutOrder = 1
					titleLbl.ZIndex = 3
					titleLbl.Parent = card

					-- Step counter
					local progLbl = Instance.new("TextLabel")
					progLbl.BackgroundTransparency = 1
					progLbl.Size = UDim2.new(1,0,0,14)
					progLbl.Font = Enum.Font.Gotham
					progLbl.TextSize = 11
					progLbl.TextColor3 = C.dim
					progLbl.TextXAlignment = Enum.TextXAlignment.Left
					progLbl.Text = ""
					progLbl.LayoutOrder = 2
					progLbl.ZIndex = 3
					progLbl.Parent = card

					-- Divider
					local divF = Instance.new("Frame")
					divF.Size = UDim2.new(1,0,0,1)
					divF.BackgroundColor3 = Color3.fromRGB(50,40,80)
					divF.BorderSizePixel = 0
					divF.LayoutOrder = 3
					divF.ZIndex = 3
					divF.Parent = card

					-- Body label
					local bodyLbl = Instance.new("TextLabel")
					bodyLbl.BackgroundTransparency = 1
					bodyLbl.Size = UDim2.new(1,0,0,0)
					bodyLbl.AutomaticSize = Enum.AutomaticSize.Y
					bodyLbl.Font = Enum.Font.Gotham
					bodyLbl.TextSize = 14
					bodyLbl.TextColor3 = Color3.fromRGB(220,215,240)
					bodyLbl.TextWrapped = true
					bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
					bodyLbl.LineHeight = 1.35
					bodyLbl.Text = ""
					bodyLbl.LayoutOrder = 4
					bodyLbl.ZIndex = 3
					bodyLbl.Parent = card

					-- Progress bar
					local pbBG = Instance.new("Frame")
					pbBG.Size = UDim2.new(1,0,0,5)
					pbBG.BackgroundColor3 = Color3.fromRGB(18,14,36)
					pbBG.BorderSizePixel = 0
					pbBG.LayoutOrder = 5
					pbBG.ZIndex = 3
					pbBG.Parent = card
					local pbC = Instance.new("UICorner"); pbC.CornerRadius = UDim.new(0,3); pbC.Parent = pbBG
					local pbFill = Instance.new("Frame")
					pbFill.Size = UDim2.new(0,0,1,0)
					pbFill.BackgroundColor3 = C.gold
					pbFill.BorderSizePixel = 0
					pbFill.ZIndex = 4
					pbFill.Parent = pbBG
					local pbFC = Instance.new("UICorner"); pbFC.CornerRadius = UDim.new(0,3); pbFC.Parent = pbFill

					-- Button row
					local btnRow = Instance.new("Frame")
					btnRow.BackgroundTransparency = 1
					btnRow.Size = UDim2.new(1,0,0,44)
					btnRow.LayoutOrder = 6
					btnRow.ZIndex = 3
					btnRow.Parent = card
					local brl = Instance.new("UIListLayout")
					brl.FillDirection = Enum.FillDirection.Horizontal
					brl.HorizontalAlignment = Enum.HorizontalAlignment.Right
					brl.VerticalAlignment = Enum.VerticalAlignment.Center
					brl.Padding = UDim.new(0,10)
					brl.Parent = btnRow

					local skipBtn = Instance.new("TextButton")
					skipBtn.Size = UDim2.new(0,130,0,38)
					skipBtn.BackgroundColor3 = Color3.fromRGB(22,16,38)
					skipBtn.Font = Enum.Font.GothamBold
					skipBtn.TextSize = 12
					skipBtn.TextColor3 = C.dim
					skipBtn.Text = "SKIP TUTORIAL"
					skipBtn.AutoButtonColor = false
					skipBtn.ZIndex = 4
					skipBtn.Parent = btnRow
					local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0,8); sc.Parent = skipBtn
					local ss = Instance.new("UIStroke"); ss.Color = Color3.fromRGB(60,50,90); ss.Thickness = 1; ss.Parent = skipBtn

					local nextBtn = Instance.new("TextButton")
					nextBtn.Size = UDim2.new(0,140,0,38)
					nextBtn.BackgroundColor3 = C.accent
					nextBtn.Font = Enum.Font.GothamBold
					nextBtn.TextSize = 14
					nextBtn.TextColor3 = Color3.new(1,1,1)
					nextBtn.Text = "NEXT  >"
					nextBtn.AutoButtonColor = false
					nextBtn.ZIndex = 4
					nextBtn.Parent = btnRow
					local nc = Instance.new("UICorner"); nc.CornerRadius = UDim.new(0,8); nc.Parent = nextBtn

					-- ── Logic ──────────────────────────────────────────────────
			local function closeTutorial()
					G.flags.tutorialDone = true
					pcall(saveG)
					task.spawn(function()
						-- Phase 1: card + all children fade out
						tw(card, {BackgroundTransparency = 1}, 0.22)
						for _, child in ipairs(card:GetChildren()) do
							pcall(function() tw(child, {TextTransparency = 1, ImageTransparency = 1}, 0.18) end)
						end
						task.wait(0.18)
						-- Phase 2: black cover fades in over the whole overlay (0.35s)
						local cover = Instance.new("Frame")
						cover.Size                 = UDim2.new(1,0,1,0)
						cover.BackgroundColor3     = Color3.new(0,0,0)
						cover.BackgroundTransparency = 1
						cover.BorderSizePixel      = 0
						cover.ZIndex               = 1100
						cover.Parent               = tOver
						tw(cover, {BackgroundTransparency = 0}, 0.35)
						task.wait(0.40)
						-- Phase 3: destroy the tutorial overlay — game is now showing under the cover
						pcall(function() tOver:Destroy() end)
						-- Phase 4: hold full black for 2 seconds so the transition feels deliberate
						local Players = game:GetService("Players")
						local pg = Players.LocalPlayer.PlayerGui
						local holdGui = Instance.new("ScreenGui")
						holdGui.DisplayOrder   = 999
						holdGui.IgnoreGuiInset = true
						holdGui.ResetOnSpawn   = false
						holdGui.Parent         = pg
						local holdFrame = Instance.new("Frame")
						holdFrame.Size                  = UDim2.new(1,0,1,0)
						holdFrame.BackgroundColor3       = Color3.new(0,0,0)
						holdFrame.BackgroundTransparency = 0
						holdFrame.BorderSizePixel        = 0
						holdFrame.Parent                 = holdGui
						task.wait(1.0)  -- hold black for 1 second
						-- Phase 5: single smooth fade out into the game
						tw(holdFrame, {BackgroundTransparency = 1}, 0.55)
						task.wait(0.60)
						pcall(function() holdGui:Destroy() end)
					end)
				end

					local function showStep(idx)
						local step = STEPS[idx]
						if not step then closeTutorial(); return end
						titleLbl.Text = step.title
						bodyLbl.Text  = step.body
						progLbl.Text  = "Step " .. idx .. " of " .. #STEPS
						tw(pbFill, {Size = UDim2.new(idx / #STEPS, 0, 1, 0)}, 0.25)
						local isLast = idx == #STEPS
						nextBtn.Text = isLast and "BEGIN CULTIVATION" or "NEXT  >"
						nextBtn.BackgroundColor3 = isLast and C.green or C.accent
					end

				-- ── Tutorial entrance animation ────────────────────────────
					-- Phase 1: backdrop fades in
					tw(backdrop, {BackgroundTransparency = 0.45}, 0.30)
					task.wait(0.15)
					-- Phase 2: card drops from above with slight overshoot then settles
					card.BackgroundTransparency = 0
					tw(card, {Position = UDim2.new(0.5,0,0.52,0)}, 0.28)  -- overshoots slightly below center
					task.wait(0.28)
					tw(card, {Position = UDim2.new(0.5,0,0.50,0)}, 0.16)  -- snaps back to center
					task.wait(0.18)

					showStep(1)

					nextBtn.MouseButton1Click:Connect(function()
						stepIndex = stepIndex + 1
						if stepIndex > #STEPS then
							closeTutorial()
						else
							showStep(stepIndex)
						end
					end)

					skipBtn.MouseButton1Click:Connect(function()
						closeTutorial()
					end)
				end)
			end
			-- ── END TUTORIAL ──────────────────────────────────────────────────
			-- ── END TUTORIAL ────────────────────────────────────────────────────
		end)
	end)
end

-- Codes tab removed from tab bar - redeem codes via Settings overlay

-- ── STORE TAB ──────────────────────────────────────────────────────────────
do
	local MPS     = game:GetService("MarketplaceService")
	local Players = game:GetService("Players")
	local lp      = Players.LocalPlayer
	local p       = tabPanels.store

	lbl(p, "STORE", 20, Color3.fromRGB(255,120,180), Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	lbl(p, "Support the game - gamepasses grant permanent perks.", 12, C.dim)
	hline(p)

	-- ── Gamepass definitions (all real IDs) ─────────────────────────────────
	-- Qi Surge is a timed gamepass: grants 5x Qi for 15 min per use
	local GAMEPASSES = {
		{
			id   = 1746843229,
			name = "Auto-Cultivate",
			desc = "Automatically cultivates Qi for you. Hands-free progression even while browsing other tabs.",
			color = Color3.fromRGB(255,200,50),
			key  = "autoCultivate",
		},
		{
			id   = 1761244458,
			name = "Spirit Stone Mine",
			desc = "All Spirit Stone income from jobs and quests is permanently doubled. Best value for active players.",
			color = Color3.fromRGB(150,220,255),
			key  = "doubleSS",
		},
		{
			id   = 1761394484,
			name = "Chosen Talent",
			desc = "Grants a 2x base talent multiplier. All income, Qi, and Spirit Stones are doubled permanently.",
			color = Color3.fromRGB(100,220,180),
			key  = "chosenTalent",
		},
		{
			id   = 1760248482,
			name = "Supreme Talent",
			desc = "Grants a 4x base talent multiplier. The ultimate edge - all income, Qi, and Spirit Stones quadrupled permanently.",
			color = Color3.fromRGB(255,215,0),
			key  = "supremeTalent",
		},
		{
			id   = 1760152499,
			name = "Qi Surge",
			desc = "Activate to gain 5x Qi gain for 15 minutes. Can be activated once per session. Reusable each time you rejoin.",
			color = Color3.fromRGB(200,100,255),
			key  = "qiSurge",
			timed = true,
		},
	}

	lbl(p, "GAMEPASSES", 13, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	hline(p)

	-- Price cache: load async so UI isn't blocked
	local priceCache = {}
	task.spawn(function()
		for _, gp in ipairs(GAMEPASSES) do
			if gp.id and gp.id > 0 then
				local ok, info = pcall(function()
					return MPS:GetProductInfo(gp.id, Enum.InfoType.GamePass)
				end)
				if ok and info then
					priceCache[gp.id] = info.PriceInRobux
				end
			end
		end
	end)

	for _, gp in ipairs(GAMEPASSES) do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1,0,0,86)
		card.BackgroundColor3 = Color3.fromRGB(9,6,20)
		corner(card,8); stroke(card, gp.color, 1); card.Parent=p

		local acBar = Instance.new("Frame")
		acBar.Size=UDim2.new(0,4,1,-6); acBar.Position=UDim2.new(0,0,0,3)
		acBar.BackgroundColor3=gp.color; acBar.BorderSizePixel=0; corner(acBar,2); acBar.Parent=card

		local nameLbl = Instance.new("TextLabel"); nameLbl.BackgroundTransparency=1
		nameLbl.Position=UDim2.new(0,12,0,8); nameLbl.Size=UDim2.new(0.60,0,0,16)
		nameLbl.Font=Enum.Font.GothamBold; nameLbl.TextSize=14; nameLbl.TextColor3=gp.color
		nameLbl.TextXAlignment=Enum.TextXAlignment.Left; nameLbl.Text=gp.name
		nameLbl.ZIndex=2; nameLbl.Parent=card

		local descLbl = Instance.new("TextLabel"); descLbl.BackgroundTransparency=1
		descLbl.Position=UDim2.new(0,12,0,26); descLbl.Size=UDim2.new(0.60,0,0,52)
		descLbl.Font=Enum.Font.Gotham; descLbl.TextSize=11; descLbl.TextColor3=C.dim
		descLbl.TextXAlignment=Enum.TextXAlignment.Left; descLbl.TextWrapped=true
		descLbl.Text=gp.desc; descLbl.ZIndex=2; descLbl.Parent=card

		local priceLbl = Instance.new("TextLabel"); priceLbl.BackgroundTransparency=1
		priceLbl.AnchorPoint=Vector2.new(1,0); priceLbl.Position=UDim2.new(1,-8,0,8)
		priceLbl.Size=UDim2.new(0.28,0,0,14)
		priceLbl.Font=Enum.Font.GothamBold; priceLbl.TextSize=11; priceLbl.TextColor3=C.gold
		priceLbl.TextXAlignment=Enum.TextXAlignment.Right; priceLbl.Text="..."
		priceLbl.ZIndex=2; priceLbl.Parent=card

		local buyBtn = Instance.new("TextButton")
		buyBtn.AnchorPoint=Vector2.new(1,1); buyBtn.Position=UDim2.new(1,-8,1,-8)
		buyBtn.Size=UDim2.new(0.28,0,0,30)
		buyBtn.Font=Enum.Font.GothamBold; buyBtn.TextSize=12
		buyBtn.AutoButtonColor=false; corner(buyBtn,6); buyBtn.ZIndex=2; buyBtn.Parent=card

		local gpId  = gp.id
		local gpKey = gp.key
		local isTimed = gp.timed

		local function refreshBtn()
			local isOwned = G.gamepasses and G.gamepasses[gpKey]
			-- Update price label
			if priceCache[gpId] then
				priceLbl.Text = priceCache[gpId].." R$"
			elseif gpId == 0 then
				priceLbl.Text = "Coming"
			else
				priceLbl.Text = "..."
			end
			if isTimed then
				-- Timed: show ACTIVATE if owned, BUY if not
				if isOwned then
					local used = G._qiSurgeUsed
					if used then
						local remaining = math.max(0, (G._qiSurgeEnd or 0) - tick())
						if remaining > 0 then
							buyBtn.Text = math.ceil(remaining).."s"
							buyBtn.BackgroundColor3 = Color3.fromRGB(30,20,50)
							buyBtn.TextColor3 = Color3.fromRGB(200,150,255)
						else
							buyBtn.Text = "ACTIVATE"
							buyBtn.BackgroundColor3 = gp.color:Lerp(Color3.new(0,0,0),0.3)
							buyBtn.TextColor3 = Color3.new(0,0,0)
						end
					else
						buyBtn.Text = "ACTIVATE"
						buyBtn.BackgroundColor3 = gp.color:Lerp(Color3.new(0,0,0),0.3)
						buyBtn.TextColor3 = Color3.new(0,0,0)
					end
				else
					buyBtn.Text = "BUY"
					buyBtn.BackgroundColor3 = gp.color:Lerp(Color3.new(0,0,0),0.5)
					buyBtn.TextColor3 = Color3.new(1,1,1)
				end
			else
				if isOwned then
					buyBtn.Text = "OWNED"
					buyBtn.BackgroundColor3 = Color3.fromRGB(18,44,18)
					buyBtn.TextColor3 = C.green
				else
					buyBtn.Text = "BUY"
					buyBtn.BackgroundColor3 = gp.color:Lerp(Color3.new(0,0,0),0.5)
					buyBtn.TextColor3 = Color3.new(1,1,1)
				end
			end
		end
		refreshBtn()

		buyBtn.MouseButton1Click:Connect(function()
			local isOwned = G.gamepasses and G.gamepasses[gpKey]
			if isTimed then
				if not isOwned then
					if gpId == 0 then addLog(gp.name.." not yet published."); return end
					pcall(function() MPS:PromptGamePassPurchase(lp, gpId) end)
				else
					local now = tick()
					local remaining = math.max(0, (G._qiSurgeEnd or 0) - now)
					if remaining > 0 then
						addLog("QI SURGE active - "..math.ceil(remaining).."s remaining.")
					elseif G._qiSurgeUsed then
						addLog("QI SURGE already used this session. Rejoin to use again.")
					else
						-- Activate 5x Qi buff for 15 min
						G._qiSurgeUsed = true
						G._qiSurgeEnd  = now + 900  -- 15 min = 900 sec
						G._qiSurgeActive = true
						recalcMult()
						addLog("QI SURGE activated! 5x Qi for 15 minutes.")
					end
				end
				return
			end
			if isOwned then addLog(gp.name.." is already owned."); return end
			if gpId == 0 then addLog(gp.name.." - not yet published."); return end
			pcall(function() MPS:PromptGamePassPurchase(lp, gpId) end)
		end)

		-- Heartbeat: update countdown + surge expiry
		RunService.Heartbeat:Connect(function()
			if isTimed and G._qiSurgeActive then
				local remaining = math.max(0, (G._qiSurgeEnd or 0) - tick())
				if remaining <= 0 and G._qiSurgeActive then
					G._qiSurgeActive = false
					recalcMult()
					addLog("QI SURGE has expired.")
				end
			end
			refreshBtn()
		end)
	end

	hline(p)
	lbl(p, "DONATIONS", 13, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	lbl(p, "All donations are voluntary. 100% supports development of Xian: Path of Cultivation.", 11, C.dim)
	hline(p)

	local DONATIONS = {
		{id=1761364454, amount=10,  label="Small Offering",    color=Color3.fromRGB(200,180,120)},
		{id=1759660514, amount=50,  label="Spirit Donation",   color=Color3.fromRGB(150,220,255)},
		{id=1760326502, amount=100, label="Cultivators Gift",  color=Color3.fromRGB(200,100,255)},
		{id=1760668491, amount=500, label="Celestial Patron",  color=Color3.fromRGB(255,215,0)},
	}

	local donGrid = Instance.new("Frame"); donGrid.Size=UDim2.new(1,0,0,0)
	donGrid.AutomaticSize=Enum.AutomaticSize.Y; donGrid.BackgroundTransparency=1; donGrid.Parent=p
	local donGridL = Instance.new("UIGridLayout")
	donGridL.CellSize=UDim2.new(0.5,-4,0,68)
	donGridL.CellPadding=UDim2.new(0,6,0,6)
	donGridL.SortOrder=Enum.SortOrder.LayoutOrder; donGridL.Parent=donGrid

	for _, don in ipairs(DONATIONS) do
		local dc = Instance.new("TextButton")
		dc.BackgroundColor3=Color3.fromRGB(9,6,20); dc.Text=""
		dc.Font=Enum.Font.GothamBold; dc.TextSize=11; dc.AutoButtonColor=false
		corner(dc,8); stroke(dc, don.color, 1); dc.Parent=donGrid

		local dname = Instance.new("TextLabel"); dname.BackgroundTransparency=1
		dname.Text=don.label; dname.Font=Enum.Font.GothamBold; dname.TextSize=12
		dname.TextColor3=don.color; dname.Size=UDim2.new(1,-8,0,18)
		dname.Position=UDim2.new(0,4,0,8); dname.TextXAlignment=Enum.TextXAlignment.Center
		dname.ZIndex=2; dname.Parent=dc

		local damt = Instance.new("TextLabel"); damt.BackgroundTransparency=1
		damt.Text=don.amount.." R$"; damt.Font=Enum.Font.GothamBold; damt.TextSize=13
		damt.TextColor3=C.gold; damt.Size=UDim2.new(1,0,0,16)
		damt.Position=UDim2.new(0,0,0,30); damt.TextXAlignment=Enum.TextXAlignment.Center
		damt.ZIndex=2; damt.Parent=dc

		local dsub = Instance.new("TextLabel"); dsub.BackgroundTransparency=1
		dsub.Text="One-time donation"; dsub.Font=Enum.Font.Gotham; dsub.TextSize=9
		dsub.TextColor3=C.dim; dsub.Size=UDim2.new(1,0,0,12)
		dsub.Position=UDim2.new(0,0,0,48); dsub.TextXAlignment=Enum.TextXAlignment.Center
		dsub.ZIndex=2; dsub.Parent=dc

		local donId = don.id
		dc.MouseButton1Click:Connect(function()
			if donId == 0 then addLog(don.label.." - not yet published."); return end
			pcall(function() MPS:PromptProductPurchase(lp, donId) end)
		end)
	end

	lbl(p, "Donations are developer products and do not grant in-game advantages.", 10, C.dim)
end

do
	local XianData = require(game.ReplicatedStorage.XianData)
	local p = tabPanels.incomeugrade
	lbl(p,"SPIRIT STONE UPGRADES",15,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Each upgrade has 10 levels. Level 1 costs less; cost scales back to full by level 10.",12,C.dim)
	hline(p)
	local ssUpgDisplay = lbl(p,"Spirit Stones: 0",13,Color3.fromRGB(150,220,255),Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	if not G.incomeUpgrades  then G.incomeUpgrades  = {} end
	if not G.upgradeLevels   then G.upgradeLevels   = {} end
	if not G.incomeMult      then G.incomeMult      = 1.0 end
	if not G.jobMult         then G.jobMult         = 1.0 end
	if not G.sectXpMult      then G.sectXpMult      = 1.0 end
	if not G.insightIncomeMult then G.insightIncomeMult = 1.0 end
	if not G.qiMultFromIncome  then G.qiMultFromIncome  = 0   end
	if not G.breakBonus      then G.breakBonus      = 0   end

	local TIER_COLORS = {
		[1]=Color3.fromRGB(180,200,255), [2]=Color3.fromRGB(100,200,140),
		[3]=Color3.fromRGB(80,140,255),  [4]=Color3.fromRGB(180,80,255),
		[5]=Color3.fromRGB(255,180,40),  [6]=Color3.fromRGB(255,60,160),
	}
	local CURR_ICONS = {spirit_stone="SS"}
	local TIER_RAW = {spirit_stone=1,mid_spirit_stone=1e6,high_spirit_stone=1e12,immortal_stone=1e18}

	local function getBalance(currId)
		return math.floor((G.spiritStones or 0) / (TIER_RAW[currId] or 1))
	end
	local function deductStones(currId, amount)
		G.spiritStones = math.max(0, (G.spiritStones or 0) - amount * (TIER_RAW[currId] or 1))
	end
	-- Price at level lv (1-10): starts at 20% of full price, scales linearly to 100% at lv 10
	local function levelCost(baseCost, lv)
		local frac = 0.20 + 0.80 * ((lv - 1) / 9)
		return math.max(1, math.floor(baseCost * frac))
	end
	local MAX_LVL = 10

	for _, upg in ipairs(XianData.INCOME_UPGRADES) do
		local currId  = upg.currency or "spirit_stone"
		local tc      = TIER_COLORS[upg.tier] or C.border
		local currIcon= CURR_ICONS[currId] or "SS"
		local uid     = upg.id
		if not G.upgradeLevels[uid] then G.upgradeLevels[uid] = 0 end

		local card = Instance.new("Frame")
		card.Size = UDim2.new(1,0,0,86)
		card.BackgroundColor3 = C.panel; corner(card,8); stroke(card,tc,1); card.Parent=p

		-- Tier label
		local tierLbl = Instance.new("TextLabel"); tierLbl.BackgroundTransparency=1
		tierLbl.TextSize=11; tierLbl.Font=Enum.Font.GothamBold; tierLbl.TextColor3=tc
		tierLbl.TextXAlignment=Enum.TextXAlignment.Left
		tierLbl.Position=UDim2.new(0,10,0,4); tierLbl.Size=UDim2.new(0.55,0,0,12)
		tierLbl.Text=currIcon.." Upgrade"; tierLbl.Parent=card

		-- Name
		local nameL = Instance.new("TextLabel"); nameL.BackgroundTransparency=1
		nameL.TextSize=13; nameL.Font=Enum.Font.GothamBold; nameL.TextColor3=C.text
		nameL.TextXAlignment=Enum.TextXAlignment.Left
		nameL.Position=UDim2.new(0,10,0,17); nameL.Size=UDim2.new(0.55,0,0,15)
		nameL.Text=upg.name; nameL.Parent=card

		-- Desc
		local descL = Instance.new("TextLabel"); descL.BackgroundTransparency=1
		descL.TextSize=11; descL.Font=Enum.Font.Gotham; descL.TextColor3=C.dim
		descL.TextXAlignment=Enum.TextXAlignment.Left; descL.TextWrapped=true
		descL.Position=UDim2.new(0,10,0,33); descL.Size=UDim2.new(0.55,0,0,22)
		descL.Text=upg.desc; descL.Parent=card

		-- Level progress bar bg
		local lvBG = Instance.new("Frame"); lvBG.Size=UDim2.new(0.55,-12,0,5)
		lvBG.Position=UDim2.new(0,10,0,57); lvBG.BackgroundColor3=Color3.fromRGB(15,12,28)
		lvBG.BorderSizePixel=0; corner(lvBG,2); lvBG.Parent=card
		local lvFill = Instance.new("Frame"); lvFill.Size=UDim2.new(0,0,1,0)
		lvFill.BackgroundColor3=tc; lvFill.BorderSizePixel=0; corner(lvFill,2); lvFill.Parent=lvBG

		-- Level label
		local lvLbl = Instance.new("TextLabel"); lvLbl.BackgroundTransparency=1
		lvLbl.TextSize=11; lvLbl.Font=Enum.Font.GothamBold; lvLbl.TextColor3=tc
		lvLbl.TextXAlignment=Enum.TextXAlignment.Left
		lvLbl.Position=UDim2.new(0,10,0,63); lvLbl.Size=UDim2.new(0.55,0,0,12)
		lvLbl.Text="Level 0 / "..MAX_LVL; lvLbl.Parent=card

		-- Cost label (right)
		local costL = Instance.new("TextLabel"); costL.BackgroundTransparency=1
		costL.TextSize=13; costL.Font=Enum.Font.GothamBold; costL.TextColor3=tc
		costL.TextXAlignment=Enum.TextXAlignment.Center
		costL.AnchorPoint=Vector2.new(1,0.5); costL.Position=UDim2.new(1,-8,0.35,0)
		costL.Size=UDim2.new(0.36,0,0,32); costL.TextWrapped=true; costL.Parent=card

		-- Buy button
		local buyBtn = Instance.new("TextButton")
		buyBtn.AnchorPoint=Vector2.new(1,1); buyBtn.Position=UDim2.new(1,-8,1,-6)
		buyBtn.Size=UDim2.new(0.3,0,0,26); buyBtn.BackgroundColor3=tc
		buyBtn.Font=Enum.Font.GothamBold; buyBtn.TextSize=13
		buyBtn.TextColor3=Color3.new(0,0,0); buyBtn.Text="BUY"
		buyBtn.AutoButtonColor=false; corner(buyBtn,6); buyBtn.Parent=card

		-- Refresh card UI from G.upgradeLevels
		local function refreshCard()
			local lv = G.upgradeLevels[uid] or 0
			local atMax = lv >= MAX_LVL
			lvLbl.Text = "Level "..lv.." / "..MAX_LVL
			lvFill.Size = UDim2.new(lv/MAX_LVL, 0, 1, 0)
			if atMax then
				buyBtn.Text = "MAX"; buyBtn.BackgroundColor3=Color3.fromRGB(40,60,40)
				buyBtn.TextColor3=C.gold; costL.Text="MAX LEVEL"; costL.TextColor3=C.dim
			else
				local nextLv = lv + 1
				local cost = levelCost(upg.stoneCost, nextLv)
				local canAfford = getBalance(currId) >= cost
				buyBtn.Text = "LV "..nextLv
				buyBtn.BackgroundColor3 = canAfford and tc or Color3.fromRGB(30,20,40)
				buyBtn.TextColor3 = canAfford and Color3.new(0,0,0) or C.dim
				costL.Text = currIcon.." "..fmtSS(cost)..string.char(10).."(Lv "..nextLv..")"
				costL.TextColor3 = canAfford and tc or C.dim
			end
		end
		refreshCard()

		buyBtn.MouseButton1Click:Connect(function()
			local lv = G.upgradeLevels[uid] or 0
			if lv >= MAX_LVL then addLog(upg.name.." is already at max level!"); return end
			local nextLv = lv + 1
			local cost = levelCost(upg.stoneCost, nextLv)
			if getBalance(currId) < cost then
				addLog("Need "..fmtSS(cost).." "..currIcon.." for "..upg.name.." Lv "..nextLv)
				tw(buyBtn,{BackgroundColor3=C.red},0.1); task.wait(0.3); tw(buyBtn,{BackgroundColor3=tc},0.3); return
			end
			deductStones(currId, cost)
			G.upgradeLevels[uid] = nextLv
			-- Apply the effect once per level
			if upg.effect=="qiMultFlat" then G.qiMultFromIncome=(G.qiMultFromIncome or 0)+upg.value; recalcMult()
			elseif upg.effect=="incomeMult"  then G.incomeMult=(G.incomeMult or 1.0)+upg.value
			elseif upg.effect=="jobMult"     then G.jobMult=(G.jobMult or 1.0)+upg.value
			elseif upg.effect=="sectXpMult"  then G.sectXpMult=(G.sectXpMult or 1.0)+upg.value
			elseif upg.effect=="insightMult" then G.insightIncomeMult=(G.insightIncomeMult or 1.0)+upg.value
			elseif upg.effect=="hpFlat"      then G.hpMax=(G.hpMax or 30)+upg.value; G.hp=math.min(G.hp+upg.value,G.hpMax)
			elseif upg.effect=="breakBonus"  then G.breakBonus=(G.breakBonus or 0)+upg.value
			end
			addLog("Upgraded: "..upg.name.." → Lv "..nextLv)
			refreshCard()
		end)

		-- Live update buy button affordability each heartbeat
		RunService.Heartbeat:Connect(function()
			local lv = G.upgradeLevels[uid] or 0
			if lv < MAX_LVL then
				local cost = levelCost(upg.stoneCost, lv+1)
				local canAfford = getBalance(currId) >= cost
				buyBtn.BackgroundColor3 = canAfford and tc or Color3.fromRGB(30,20,40)
				buyBtn.TextColor3 = canAfford and Color3.new(0,0,0) or C.dim
			end
		end)
	end

	RunService.Heartbeat:Connect(function()
		if ssUpgDisplay then ssUpgDisplay.Text="Spirit Stones  "..fmtSS(G.spiritStones or 0) end
	end)
end

do
	local p = tabPanels.leaderboard
	lbl(p,"RANKINGS",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Top cultivators of the realm.",12,C.dim)
	hline(p)

	local LB_CATS = {
		{id="donators", label="Top Donators 施主",       color=Color3.fromRGB(255,200,50),  note="Donation gamepasses only"},
		{id="reinc",    label="Most Reincarnated 轮回",  color=Color3.fromRGB(200,100,255), note="Highest total reincarnations"},
		{id="realm",    label="Highest Realm 境界",      color=Color3.fromRGB(100,200,255), note="Highest major realm reached"},
		{id="nirvana",  label="Most Nirvanas 涅槃",      color=Color3.fromRGB(180,255,255), note="Total nirvan completions"},
	}
	local catFrame = Instance.new("Frame"); catFrame.Size=UDim2.new(1,0,0,36); catFrame.BackgroundTransparency=1; catFrame.Parent=p
	local catL = Instance.new("UIListLayout"); catL.FillDirection=Enum.FillDirection.Horizontal; catL.Padding=UDim.new(0,6); catL.HorizontalAlignment=Enum.HorizontalAlignment.Center; catL.Parent=catFrame
	local activeCat = "donators"
	local lbContentFrame = Instance.new("Frame"); lbContentFrame.Size=UDim2.new(1,0,0,0); lbContentFrame.AutomaticSize=Enum.AutomaticSize.Y; lbContentFrame.BackgroundTransparency=1; lbContentFrame.Parent=p
	local lbList = Instance.new("UIListLayout"); lbList.SortOrder=Enum.SortOrder.LayoutOrder; lbList.Padding=UDim.new(0,4); lbList.Parent=lbContentFrame
	local lbStatusLbl = lbl(p,"Loading leaderboard...",11,C.dim,nil,Enum.TextXAlignment.Center)
	local refreshTimerLbl = lbl(p,"Next refresh: 10:00",10,C.dim,nil,Enum.TextXAlignment.Center)
	local catBtns = {}
	local currentLBData = {}

	local function renderLeaderboard(data, cat)
		for _, c in ipairs(lbContentFrame:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		local catInfo = nil
		for _, c in ipairs(LB_CATS) do if c.id == cat then catInfo = c break end end
		local col = catInfo and catInfo.color or C.gold
		if #data == 0 then
			lbStatusLbl.Text = "No data yet. Be the first!"
			return
		end
		lbStatusLbl.Text = (catInfo and catInfo.note or "")
		for i, entry in ipairs(data) do
			local row = Instance.new("Frame"); row.Size=UDim2.new(1,0,0,36); row.BackgroundColor3=C.panel; corner(row,6); stroke(row,i<=3 and col or C.border,i<=3 and 1.5 or 1); row.LayoutOrder=i; row.Parent=lbContentFrame
			local rankL = Instance.new("TextLabel"); rankL.BackgroundTransparency=1; rankL.TextSize=14; rankL.Font=Enum.Font.GothamBold; rankL.TextColor3=(i==1 and Color3.fromRGB(255,215,0) or i==2 and Color3.fromRGB(200,200,200) or i==3 and Color3.fromRGB(180,120,60) or C.dim); rankL.Position=UDim2.new(0,8,0,0); rankL.Size=UDim2.new(0,26,1,0); rankL.Text="#"..i; rankL.Parent=row
			local nameL = Instance.new("TextLabel"); nameL.BackgroundTransparency=1; nameL.TextSize=12; nameL.Font=Enum.Font.GothamBold; nameL.TextColor3=C.text; nameL.TextXAlignment=Enum.TextXAlignment.Left; nameL.Position=UDim2.new(0,38,0,0); nameL.Size=UDim2.new(0.6,0,1,0); nameL.Text=entry.name or "Unknown"; nameL.Parent=row
			local valStr = cat=="donators" and (tostring(entry.value).." R") or tostring(entry.value)
			local valL = Instance.new("TextLabel"); valL.BackgroundTransparency=1; valL.TextSize=14; valL.Font=Enum.Font.GothamBold; valL.TextColor3=col; valL.TextXAlignment=Enum.TextXAlignment.Right; valL.AnchorPoint=Vector2.new(1,0.5); valL.Position=UDim2.new(1,-10,0.5,0); valL.Size=UDim2.new(0.3,0,0,22); valL.Text=valStr; valL.Parent=row
		end
	end

	local catMeta = {}

	local function switchLBCat(id)
		activeCat = id
		for cid, cb in pairs(catBtns) do
			local ac = catMeta[cid] or C.gold
			cb.BackgroundColor3 = cid==id and ac:Lerp(Color3.new(0,0,0),0.5) or C.panel
			cb.TextColor3 = cid==id and Color3.new(1,1,1) or C.dim
		end
		renderLeaderboard(currentLBData[id] or {}, id)
	end

	for _, cat in ipairs(LB_CATS) do
		local cb = Instance.new("TextButton"); cb.Size=UDim2.new(0,0,1,0); cb.AutomaticSize=Enum.AutomaticSize.X; cb.BackgroundColor3=C.panel; cb.Font=Enum.Font.GothamBold; cb.TextSize=13; cb.TextColor3=C.dim; cb.AutoButtonColor=false; cb.Text=cat.label; corner(cb,6); cb.Parent=catFrame
		local cbPad = Instance.new("UIPadding"); cbPad.PaddingLeft=UDim.new(0,8); cbPad.PaddingRight=UDim.new(0,8); cbPad.Parent=cb
		catBtns[cat.id] = cb
		catMeta[cat.id] = cat.color
		local cid = cat.id
		cb.MouseButton1Click:Connect(function() switchLBCat(cid) end)
	end

	local LeaderboardUpdate = game.ReplicatedStorage:FindFirstChild("LeaderboardUpdate")
	if LeaderboardUpdate then
		LeaderboardUpdate.OnClientEvent:Connect(function(data)
			currentLBData = data or {}
			renderLeaderboard(currentLBData[activeCat] or {}, activeCat)
			lbStatusLbl.Text = "Updated."
		end)
	end

	local lbTimerSec = 600
	task.spawn(function()
		while true do
			task.wait(1)
			lbTimerSec = lbTimerSec - 1
			if lbTimerSec <= 0 then lbTimerSec = 600 end
			local m = math.floor(lbTimerSec/60)
			local s = lbTimerSec % 60
			if refreshTimerLbl then
				refreshTimerLbl.Text = string.format("Next refresh: %d:%02d", m, s)
			end
		end
	end)

	switchLBCat("donators")
end
do
	local p = tabPanels.updates
	lbl(p,"UPDATE LOG",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Every change to Xian: Path of Cultivation.",12,C.dim,Enum.Font.Gotham,Enum.TextXAlignment.Center)
	hline(p)

	local CHANGELOG = {
		{
			version="v10.0", title="The World Update", date="May 2026",
			col=Color3.fromRGB(255,200,60),
			changes={
				"MAJOR: Pushed to Version 10.0 — The World Update",
				"Story: 144 story steps across 12 acts — 7 diverging Act II paths, 4 new Act III convergence nodes",
				"Story: Full narrative arc — The Sealed Throne — with four distinct endings",
				"Story: Physique events: All-Element Channeling, Demon Core Integration, Scorched Pathways (permanent buffs/debuffs)",
				"Story: NPC dialogue nodes throughout — the Monk (Shan), the Hunter (Riv), the Sect Heir (Bai Feng) have full backstories",
				"Gacha: Elements and Bloodline tabs completely redesigned — rarity cards with weight bars and percentages",
				"Gacha: Spin animation now only plays on the FIRST roll. Rerolls use a quick 0.8s flash reveal",
				"Gacha: Element rerolls fixed — reroll button now properly checks animation lock before firing",
				"Cultivate: Button always resets after use — can never get stuck",
				"Cultivate: Qi Multiplier display unified — same value shown everywhere",
				"Cultivate: Stat block added showing Realm, Qi, Mult Rate, Vitality, ATK, and Active Boosts",
				"Cultivate: Meditating figure fills with path colour as Qi approaches breakthrough",
				"Qi Scaling: Two-tier formula — each realm's Stage I costs 30x the previous realm's Stage I (massive breakthrough gap)",
				"Vitality (HP): Continuous exponential curve, strictly increasing across all 450 stages",
				"ATK: Accounts for bloodline, clan weapon specialty, element affinity, and equipped weapon",
				"Inventory tab: Full item grid with filter buttons and character model viewport for equipped items",
				"Quest tab: Event-driven refresh (no more glitch), quests only appear when triggered by story flags",
				"Quest tab: Turn-based combat system with skills, HP bars, battle log, and flee option",
				"Story Flow tab: Interactive tree graph — nodes shown as ??? until reached, colour-coded by act",
				"Path Tree: Full skill tree visual with connection lines, tier headers, level bars, and lock states",
				"Abode tab: Completely reworked — 10 upgrade levels, each giving permanent Qi cultivation bonus",
				"Active boosts: Pills and cultivation grounds give timed Qi multipliers visible in cultivate stat block",
				"Begin Journey: Hard debounce prevents multiple clicks and overlapping tutorial sequences",
				"Karma: Fixed reset bug — karma now correctly loads from save regardless of story step",
				"All emojis removed from game UI — replaced with pure GUI art",
			}
		},
		{
			version="v9.5", title="The Storyline Update", date="April 2026",
			col=Color3.fromRGB(180,160,255),
			changes={
				"Added full story system with 93+ steps across 7 acts",
				"Karma alignment bar with 7 good and 7 bad stages (-250 to +250)",
				"Constitution system with 6 body types persisting through reincarnation",
				"Qi continuous curve with exponential per-stage growth",
				"HP and ATK scaling system introduced",
				"Story flow tab showing visited nodes",
				"Quest system with sect quests and story-triggered encounters",
				"Inventory system with item grid and equippable weapons",
			}
		},
	}

	for _, entry in ipairs(CHANGELOG) do
		local headerCard=Instance.new("Frame"); headerCard.Size=UDim2.new(1,0,0,50); headerCard.BackgroundColor3=Color3.fromRGB(8,6,18); headerCard.BorderSizePixel=0; corner(headerCard,10); stroke(headerCard,entry.col,2); headerCard.Parent=p
		local vLbl=Instance.new("TextLabel"); vLbl.BackgroundTransparency=1; vLbl.TextSize=16; vLbl.Font=Enum.Font.GothamBold; vLbl.TextColor3=entry.col; vLbl.TextXAlignment=Enum.TextXAlignment.Left; vLbl.Position=UDim2.new(0,12,0,5); vLbl.Size=UDim2.new(0.7,0,0,20); vLbl.Text=entry.version.."  —  "..entry.title; vLbl.Parent=headerCard
		local dateLbl=Instance.new("TextLabel"); dateLbl.BackgroundTransparency=1; dateLbl.TextSize=11; dateLbl.Font=Enum.Font.Gotham; dateLbl.TextColor3=C.dim; dateLbl.TextXAlignment=Enum.TextXAlignment.Right; dateLbl.AnchorPoint=Vector2.new(1,0); dateLbl.Position=UDim2.new(1,-10,0,6); dateLbl.Size=UDim2.new(0.28,0,0,14); dateLbl.Text=entry.date; dateLbl.Parent=headerCard
		local hLine=Instance.new("Frame"); hLine.Size=UDim2.new(1,0,0,1); hLine.Position=UDim2.new(0,0,0,32); hLine.BackgroundColor3=entry.col:Lerp(Color3.new(0,0,0),0.6); hLine.BorderSizePixel=0; hLine.Parent=headerCard
		-- Change entries
		for i, change in ipairs(entry.changes) do
			local isMajor = change:sub(1,6)=="MAJOR:"
			local cl=Instance.new("TextLabel"); cl.BackgroundTransparency=1
			cl.TextSize=isMajor and 12 or 11; cl.Font=isMajor and Enum.Font.GothamBold or Enum.Font.Gotham
			cl.TextColor3=isMajor and entry.col or C.text
			cl.TextXAlignment=Enum.TextXAlignment.Left; cl.TextWrapped=true
			cl.AutomaticSize=Enum.AutomaticSize.Y; cl.Size=UDim2.new(1,-16,0,0)
			cl.Text=(isMajor and "  " or "  ·  ")..change; cl.Parent=p
		end
		hline(p)
	end
end

-- ══ STATS TAB ════════════════════════════════════════════════════════════════
do
	local p = tabPanels.stats
	lbl(p, "STATS", 20, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	lbl(p, "A full overview of your cultivator's power and identity.", 12, C.dim)
	hline(p)

	-- Helper: stat row with live label
	local statRows = {}
	local function statRow(label, icon, col, getter)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1,0,0,40)
		card.BackgroundColor3 = Color3.fromRGB(10,8,20)
		corner(card,6); stroke(card, col:Lerp(Color3.new(0,0,0),0.65), 0.8)
		card.Parent = p

		local iconL = Instance.new("TextLabel")
		iconL.Size=UDim2.new(0,26,1,0); iconL.Position=UDim2.new(0,8,0,0)
		iconL.BackgroundTransparency=1; iconL.Font=Enum.Font.GothamBold
		iconL.TextSize=16; iconL.TextColor3=col; iconL.Text=icon
		iconL.TextXAlignment=Enum.TextXAlignment.Center; iconL.Parent=card

		local nameL = Instance.new("TextLabel")
		nameL.Size=UDim2.new(0.45,0,1,0); nameL.Position=UDim2.new(0,38,0,0)
		nameL.BackgroundTransparency=1; nameL.Font=Enum.Font.GothamBold
		nameL.TextSize=12; nameL.TextColor3=Color3.fromRGB(180,180,200)
		nameL.Text=label; nameL.TextXAlignment=Enum.TextXAlignment.Left; nameL.Parent=card

		local valL = Instance.new("TextLabel")
		valL.Size=UDim2.new(0.50,0,1,0); valL.Position=UDim2.new(0.50,0,0,0)
		valL.BackgroundTransparency=1; valL.Font=Enum.Font.GothamBold
		valL.TextSize=13; valL.TextColor3=col
		valL.TextXAlignment=Enum.TextXAlignment.Right; valL.Parent=card

		table.insert(statRows, {lbl=valL, get=getter})
		return valL
	end

	statRow("ATK", "⚔", Color3.fromRGB(255,100,80), function()
		local strBonus = ((G.body and G.body.strength or 1) - 1) * 0.5
		local baseAtk = math.floor((G.majorRealm or 0) * 10 + (G.talent or 0) / 100 + strBonus)
		local perLv = (G.body and G.body.perception or 1) - 1
		local perPct = math.min(15, math.floor(perLv * 0.14))
		return tostring(baseAtk).."  (+"..perPct.."% from Perception)"
	end)
	statRow("Major Realm", "R", C.accent, function()
		local mr = MAJOR_REALMS[G.majorRealm+1]
		return (mr and mr.name or "?").." (Lv "..tostring(G.majorRealm)..")"
	end)
	statRow("Stage", "S", Color3.fromRGB(140,180,255), function()
		return MINOR_STAGES[G.minorRealm+1] or "Stage I"
	end)
	statRow("Qi Multiplier", "x", C.gold, function()
		return "x"..string.format("%.4f", G.qiMultiplier or 1.0)
	end)
	statRow("Vitality", "HP", Color3.fromRGB(255,80,80), function()
		return math.floor(G.hp or 0).." / "..math.floor(G.hpMax or 30)
	end)
	statRow("Insight", "IN", Color3.fromRGB(180,220,255), function()
		return math.floor(G.insight or 1).." / "..math.floor(G.insightMax or 10)
	end)
	statRow("Karma", "K", Color3.fromRGB(200,180,120), function()
		return string.format("%.1f", G.karma or 0)
	end)
	statRow("Talent", "T", Color3.fromRGB(255,220,100), function()
		local t = G.talent or 0
		return tostring(t).." / 10000  ("..getTalentName(t)..")"
	end)

	hline(p)
	lbl(p, "IDENTITY", 13, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)

	statRow("Sect", "SC", Color3.fromRGB(200,160,255), function()
		local s = G.sect
		if not s or s.name == "None" then return "No sect" end
		return s.name.."  (Rank "..tostring(s.rank or 1)..")"
	end)
	statRow("Bloodline", "BL", Color3.fromRGB(220,60,80), function()
		if not G.bloodline then return "None - roll on Bloodline tab" end
		return G.bloodline.name.."  ["..G.bloodline.rarity.."]"
	end)
	statRow("Clan", "CL", Color3.fromRGB(180,130,255), function()
		if not G.clan then return "None" end
		return G.clan.name.."  ["..G.clan.rarity.."]"
	end)
	statRow("Elements", "EL", Color3.fromRGB(255,160,80), function()
		if not G.elements or #G.elements == 0 then return "None collected yet" end
		return "#"..tostring(#G.elements).." collected  (+"..string.format("%.2f", G.artifactMultBonus or 0).."x)"
	end)
	statRow("Path", "P", Color3.fromRGB(100,220,180), function()
		local p2 = G.path or "none"
		return p2:sub(1,1):upper()..p2:sub(2)
	end)
	statRow("Reincarnations", "LF", Color3.fromRGB(200,100,255), function()
		return tostring(G.reincarnations or 0).."  (Nirvanas: "..(G.nirvanas or 0)..")"
	end)
	statRow("Hybrid Path", "HY", Color3.fromRGB(255,180,60), function()
		if not G.hybridPath then return "None - reincarnate across paths to forge one" end
		local hd = G.hybridPathData
		if hd then return (hd.icon or "").." "..hd.name.."  +"..string.format("%.2f",hd.multBonus).."x" end
		return G.hybridPath
	end)
	statRow("Nirvana Qi Bonus", "NQ", Color3.fromRGB(200,120,255), function()
		local n = G.nirvanas or 0
		return "+"..tostring(n*25).."x additive  ("..n.." nirvanas x 25x)"
	end)

	hline(p)
	lbl(p, "TRAINING", 13, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)

	local ET_DEFS = {
		{key="strength",   label="Strength",    col=Color3.fromRGB(255,140,80),  effect="+0.5 flat Qi/lv"},
		{key="agility",    label="Agility",     col=Color3.fromRGB(80,200,140),  effect="-0.1s CD/lv"},
		{key="endurance",  label="Endurance",   col=Color3.fromRGB(60,160,220),  effect="+15 HP/lv"},
		{key="perception", label="Perception",  col=Color3.fromRGB(200,160,255), effect="+0.14% ATK/lv"},
		{key="spiritRes",  label="Spirit Res",  col=Color3.fromRGB(150,220,255), effect="+1% Qi/lv"},
		{key="qiAffinity", label="Qi Affinity", col=Color3.fromRGB(255,215,0),   effect="+0.8% mult/lv"},
	}
	for _, ed in ipairs(ET_DEFS) do
		local k = ed.key
		statRow(ed.label, "TR", ed.col, function()
			local lv = G.body and G.body[k] or 1
			return "Lv "..tostring(lv).." / 150  ("..ed.effect..")"
		end)
	end

	-- ── PHYSIQUE SECTION ────────────────────────────────────────────────────
	hline(p)
	lbl(p,"PHYSIQUE",13,Color3.fromRGB(200,180,255),Enum.Font.GothamBold)
	lbl(p,"Special body types obtained through story events. Permanent, cannot be removed.",11,C.dim)

	local physiqueFrame=Instance.new("Frame"); physiqueFrame.Size=UDim2.new(1,0,0,0); physiqueFrame.AutomaticSize=Enum.AutomaticSize.Y; physiqueFrame.BackgroundTransparency=1; physiqueFrame.Parent=p
	local physiqueList=Instance.new("UIListLayout"); physiqueList.Padding=UDim.new(0,6); physiqueList.Parent=physiqueFrame
	local noPhysiqueLbl=lbl(physiqueFrame,"No physique events yet — explore story branches to discover them.",12,C.dim)
	noPhysiqueLbl.TextWrapped=true; noPhysiqueLbl.Size=UDim2.new(1,0,0,32)

	-- Physique definitions — matched to story flags
	local PHYSIQUE_DEFS = {
		{flag="sw_physique_accepted", name="Refined Qi Pathways",       rarity="Rare",        col=Color3.fromRGB(60,120,255),   icon="PH", desc="Siyan's intervention realigned your Qi pathways. +12% permanent Qi gain. Movement-based cultivation accelerated.", qiMult=0.12},
		{flag="pa_technique_accepted",name="The Moving Technique",      rarity="Uncommon",    col=Color3.fromRGB(80,200,140),   icon="MT", desc="The ascetic's technique: +8% Qi while moving, -5% Qi while still.", qiMult=0.08},
		{flag="pa_technique_partial", name="Partial Moving Technique",  rarity="Common",      col=Color3.fromRGB(120,160,120),  icon="pm", desc="A partial adoption of the ascetic's technique. +4% Qi cultivation.", qiMult=0.04},
		{flag="cv_broke_seal",        name="Weight of the Bound",       rarity="Rare",        col=Color3.fromRGB(160,100,255),  icon="WB", desc="Breaking the cursed village's seal left residual spirit Qi in your core. +10% HP, +6% Qi.", hpMult=1.10, qiMult=0.06},
		{flag="fc_went_core",         name="Scorched Qi Pathways",      rarity="Epic",        col=Color3.fromRGB(220,140,60),   icon="SQ", desc="Formation feedback scorched and rerouted your pathways. -8% Qi speed, but unlocks previously inaccessible cultivation routes.", qiMult=-0.08, special="scorched"},
		{flag="dm_bought_seed",       name="Demon Core Integration",    rarity="Epic",        col=Color3.fromRGB(180,40,80),    icon="DC", desc="The demon core seed has integrated. 3x Qi in dark environments, 0.5x in light environments.", qiMult=0, special="demon_core"},
		{flag="dm_stole_seed",        name="Demon Core Integration",    rarity="Epic",        col=Color3.fromRGB(180,40,80),    icon="DC", desc="The stolen demon core seed integrated under duress. 2.5x Qi in dark environments, 0.5x in light.", qiMult=0, special="demon_core"},
		{flag="rs_found_technique",   name="All-Element Channeling",    rarity="Legendary",   col=Color3.fromRGB(255,215,0),   icon="AE", desc="Your Qi pathways can channel all element types without resistance. +15% Qi, all element affinities active simultaneously.", qiMult=0.15, special="all_element"},
		{flag="mr_took_pill",         name="Bao's Nameless Pill",       rarity="Uncommon",    col=Color3.fromRGB(180,220,120),  icon="BP", desc="An alchemist's unknown pill altered your Qi absorption. +6% permanent Qi gain.", qiMult=0.06},
	}
	local RARITY_ORDER_P = {Common=1,Uncommon=2,Rare=3,Epic=4,Legendary=5,Mythic=6,Divine=7}

	local function refreshPhysiqueSection()
		for _, c in ipairs(physiqueFrame:GetChildren()) do if c~=physiqueList and c~=noPhysiqueLbl then c:Destroy() end end
		local found = 0
		-- Also check constitution table
		local constitutions = G.constitution or {}
		for _, con in ipairs(constitutions) do
			found = found + 1
			local conCard=Instance.new("Frame"); conCard.Size=UDim2.new(1,0,0,58); conCard.BackgroundColor3=Color3.fromRGB(10,8,20); conCard.BorderSizePixel=0; corner(conCard,8); conCard.Parent=physiqueFrame
			local rc=C.gold
			stroke(conCard,rc,1.5)
			local bar=Instance.new("Frame"); bar.Size=UDim2.new(0,3,1,0); bar.BackgroundColor3=rc; bar.BorderSizePixel=0; bar.Parent=conCard
			local nm=Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.Position=UDim2.new(0,10,0,5); nm.Size=UDim2.new(1,-60,0,18); nm.Font=Enum.Font.GothamBold; nm.TextSize=13; nm.TextColor3=rc; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Text=(con.icon or "").."  "..con.name; nm.Parent=conCard
			local rl=Instance.new("TextLabel"); rl.BackgroundTransparency=1; rl.Position=UDim2.new(0,10,0,25); rl.Size=UDim2.new(1,-14,0,14); rl.Font=Enum.Font.Gotham; rl.TextSize=11; rl.TextColor3=C.dim; rl.TextXAlignment=Enum.TextXAlignment.Left; rl.TextWrapped=true; rl.Text=con.desc or ""; rl.Parent=conCard
			local stats=Instance.new("TextLabel"); stats.BackgroundTransparency=1; stats.Position=UDim2.new(0,10,0,40); stats.Size=UDim2.new(1,-14,0,12); stats.Font=Enum.Font.GothamBold; stats.TextSize=10; stats.TextColor3=rc; stats.TextXAlignment=Enum.TextXAlignment.Left; stats.Text="Qi x"..tostring(con.qiMult or 1).."  HP x"..tostring(con.hpMult or 1).."  ATK x"..tostring(con.atkMult or 1).."  ["..tostring(con.rarity or "Rare").."]"; stats.Parent=conCard
		end
		-- Story flag physiques
		if G.flags then
			for _, ph in ipairs(PHYSIQUE_DEFS) do
				if G.flags[ph.flag] then
					found = found + 1
					local rc = ph.col
					local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,60); card.BackgroundColor3=Color3.fromRGB(10,8,20); card.BorderSizePixel=0; corner(card,8); card.Parent=physiqueFrame
					stroke(card,rc,1.5)
					local bar=Instance.new("Frame"); bar.Size=UDim2.new(0,3,1,0); bar.BackgroundColor3=rc; bar.BorderSizePixel=0; bar.Parent=card
					local nm=Instance.new("TextLabel"); nm.BackgroundTransparency=1; nm.Position=UDim2.new(0,10,0,5); nm.Size=UDim2.new(0.7,0,0,18); nm.Font=Enum.Font.GothamBold; nm.TextSize=13; nm.TextColor3=rc; nm.TextXAlignment=Enum.TextXAlignment.Left; nm.Text=ph.icon.."  "..ph.name; nm.Parent=card
					local rl_tag=Instance.new("TextLabel"); rl_tag.BackgroundTransparency=1; rl_tag.Position=UDim2.new(0.7,0,0,5); rl_tag.Size=UDim2.new(0.28,0,0,14); rl_tag.Font=Enum.Font.GothamBold; rl_tag.TextSize=10; rl_tag.TextColor3=rc; rl_tag.TextXAlignment=Enum.TextXAlignment.Right; rl_tag.Text="["..ph.rarity.."]"; rl_tag.Parent=card
					local ds=Instance.new("TextLabel"); ds.BackgroundTransparency=1; ds.Position=UDim2.new(0,10,0,26); ds.Size=UDim2.new(1,-14,0,0); ds.AutomaticSize=Enum.AutomaticSize.Y; ds.Font=Enum.Font.Gotham; ds.TextSize=11; ds.TextColor3=C.dim; ds.TextXAlignment=Enum.TextXAlignment.Left; ds.TextWrapped=true; ds.Text=ph.desc; ds.Parent=card
					-- Apply permanent buff to G if not already applied
					local appliedKey = "_physique_applied_"..ph.flag
					if not G.flags[appliedKey] then
						G.flags[appliedKey] = true
						if ph.qiMult and ph.qiMult ~= 0 then
							G.qiMultFromIncome = (G.qiMultFromIncome or 0) + ph.qiMult
						end
						if ph.hpMult and ph.hpMult ~= 1 then
							G.constitutionHpMult = (G.constitutionHpMult or 1) * ph.hpMult
						end
						recalcMult(); recalcHp()
					end
				end
			end
		end
		noPhysiqueLbl.Visible = found == 0
	end
	refreshPhysiqueSection()

	-- Single heartbeat to update all stat rows + physique
	local _lastStatUpdate = 0
	RunService.Heartbeat:Connect(function()
		if not tabPanels.stats.Visible then return end
		local now = tick()
		if now - _lastStatUpdate < 0.5 then return end
		_lastStatUpdate = now
		for _, sr in ipairs(statRows) do sr.lbl.Text = sr.get() end
		refreshPhysiqueSection()
	end)
end

-- ══ LIBRARY TAB ══════════════════════════════════════════════════════════════
do
	local p = tabPanels.library
	lbl(p, "LIBRARY", 20, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	lbl(p, "Study ancient texts to gain Insight. Insight resets each rebirth - but knowledge endures.", 12, C.dim)
	hline(p)

	-- ── Insight Display ────────────────────────────────────────────────────────
	local insightCard = Instance.new("Frame"); insightCard.Size=UDim2.new(1,0,0,52); insightCard.BackgroundColor3=Color3.fromRGB(8,14,28); corner(insightCard,8); stroke(insightCard,Color3.fromRGB(80,160,255),1); insightCard.Parent=p
	local insightTitle = Instance.new("TextLabel"); insightTitle.BackgroundTransparency=1; insightTitle.TextSize=12; insightTitle.Font=Enum.Font.GothamBold; insightTitle.TextColor3=Color3.fromRGB(120,180,255); insightTitle.TextXAlignment=Enum.TextXAlignment.Left; insightTitle.Position=UDim2.new(0,10,0,4); insightTitle.Size=UDim2.new(0.5,0,0,14); insightTitle.Text="INSIGHT"; insightTitle.Parent=insightCard
	local insightValLbl = Instance.new("TextLabel"); insightValLbl.BackgroundTransparency=1; insightValLbl.TextSize=18; insightValLbl.Font=Enum.Font.GothamBold; insightValLbl.TextColor3=Color3.fromRGB(150,220,255); insightValLbl.TextXAlignment=Enum.TextXAlignment.Left; insightValLbl.Position=UDim2.new(0,10,0,18); insightValLbl.Size=UDim2.new(0.5,0,0,24); insightValLbl.Text="1 / 50"; insightValLbl.Parent=insightCard
	local insightNoteLbl = Instance.new("TextLabel"); insightNoteLbl.BackgroundTransparency=1; insightNoteLbl.TextSize=10; insightNoteLbl.Font=Enum.Font.Gotham; insightNoteLbl.TextColor3=C.dim; insightNoteLbl.TextXAlignment=Enum.TextXAlignment.Right; insightNoteLbl.Position=UDim2.new(0.5,0,0,4); insightNoteLbl.Size=UDim2.new(0.48,0,0,44); insightNoteLbl.TextWrapped=true; insightNoteLbl.Text="Resets on Nirvana/Rebirth."..string.char(10).."Use 'Inherit' to fast-restore."; insightNoteLbl.Parent=insightCard
	RunService.Heartbeat:Connect(function()
		if not insightValLbl.Parent then return end
		insightValLbl.Text = tostring(math.floor(G.insight or 1)).." / "..tostring(G.insightMax or 50)
	end)

	-- ── Inherit Knowledge button (visible only if any topic was previously learned) ──
	local inheritBtn = Instance.new("TextButton"); inheritBtn.Size=UDim2.new(1,0,0,38); inheritBtn.BackgroundColor3=Color3.fromRGB(12,28,48)
	inheritBtn.Font=Enum.Font.GothamBold; inheritBtn.TextSize=14; inheritBtn.AutoButtonColor=false; inheritBtn.ZIndex=3
	inheritBtn.TextColor3=Color3.fromRGB(100,200,255); corner(inheritBtn,8); stroke(inheritBtn,Color3.fromRGB(60,140,220),1)
	inheritBtn.Text="INHERIT KNOWLEDGE FROM ANCESTOR  (max insight this life)"; inheritBtn.Parent=p
	inheritBtn.Visible = false  -- shown once any topic learned

	local function refreshInheritBtn()
		-- Available ONLY if: previously maxed insight (ancestorMaxInsight=true)
		-- OR currently at max insight this life
		local hasAncestorRight = G.ancestorMaxInsight or ((G.insight or 1) >= (G.insightMax or 50))
		local anyLearned = false
		for _ in pairs(G.insightLearned or {}) do anyLearned = true; break end
		-- Show button only if gated condition met AND some topics were studied
		inheritBtn.Visible = hasAncestorRight and anyLearned
		if inheritBtn.Visible then
			local full = (G.insight or 1) >= (G.insightMax or 50)
			inheritBtn.TextColor3 = full and C.dim or Color3.fromRGB(100,200,255)
			inheritBtn.Text = full and "Insight already at maximum this life"
				or "INHERIT KNOWLEDGE FROM ANCESTOR  (max insight this life)"
		end
	end
	refreshInheritBtn()

	inheritBtn.MouseButton1Click:Connect(function()
		local hasAncestorRight = G.ancestorMaxInsight or ((G.insight or 1) >= (G.insightMax or 50))
		local anyLearned = false
		for _ in pairs(G.insightLearned or {}) do anyLearned = true; break end
		if not hasAncestorRight then addLog("Inherit Knowledge requires reaching max Insight in a previous or current life first."); return end
		if not anyLearned then addLog("No ancestral knowledge to inherit. Study a topic first."); return end
		if (G.insight or 1) >= (G.insightMax or 50) then addLog("Insight already at maximum."); return end
		G.insight = G.insightMax or 50
		addLog("Ancestral knowledge inherited - Insight maximized: "..G.insight.." / "..(G.insightMax or 50))
		refreshInheritBtn()
	end)

	hline(p)
	lbl(p, "ANCIENT TEXTS", 12, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	lbl(p, "Study a topic to gain +5 Insight (max 50). Once learned, 'Inherit Knowledge' restores insight instantly next life.", 11, C.dim)
	hline(p)

	local LIB_SECTIONS = {
		-- SECTION 1 (+5) : Cultivation fundamentals
		{id="cultivation", title="THE CULTIVATION PATH", color=C.accent,
		 entries={
			{q="ON THE TAO", t="The Tao that can be named is not the eternal Tao. What you cultivate is real - but the words that describe it are always incomplete. Seek the space between action and stillness."},
			{q="ON QI", t="Qi is the fundamental life force woven through all things. Through cultivation, a practitioner refines their body and spirit to hold ever-greater quantities of this primordial energy. Each breakthrough opens new meridians and expands the Qi reservoir."},
			{q="ON REALMS", t="Thirty major realms separate the mortal from the divine. Each realm demands exponentially more Qi to transcend. The gap between Mortal Shell and The One Before Creation is not measured in years - it is measured in lifetimes."},
			{q="ON MINOR STAGES", t="Each major realm is divided into ten stages, each exponentially harder than the last. The tenth stage is the breakthrough threshold. Nirvana and Reincarnation bonuses directly reduce effective Qi requirements."},
		}},
		-- SECTION 2 (+5) : Elements
		{id="elements", title="ELEMENTS", color=Color3.fromRGB(255,160,80),
		 entries={
			{q="ON ELEMENTS", t="Elements are affinities rolled from the primordial weave of the world. Each element collected adds to the Qi multiplier permanently. There is no limit to how many elements a cultivator can hold."},
			{q="CORRUPT ELEMENTS", t="Demon path cultivators draw exclusively from the Corrupt Element pool. These elements are powerful but warped. They carry demonic resonance that intensifies the Taint. Corrupt elements are displayed in red."},
			{q="RARITY TIERS", t="Elements follow the universal rarity system: Common (55.89%), Uncommon (25%), Rare (10%), Epic (5%), Transcendent (2.5%), Celestial (1%), Legendary (0.5%), Mythic (0.1%), Divine (0.01%). The Divine elements are spoken of in whispers."},
			{q="ELEMENT PITY", t="Every 10 element rolls guarantees a Rare or better result. This pity system resets after a Rare+ pull. Serious cultivators track their pity count - a Divine element is simply a matter of patience and accumulated fate."},
		}},
		-- SECTION 3 (+5) : Weapon Qi
		{id="weapons", title="WEAPON QI", color=Color3.fromRGB(200,160,80),
		 entries={
			{q="WEAPON SOULS", t="Every cultivator carries a weapon soul - a spiritual affinity for a particular class of weapon. When your weapon soul matches your clan's martial type, a synergy bonus activates. The bonus scales with clan rarity."},
			{q="WEAPON QI THEORY", t="Weapon Qi is the refinement of Qi into martial intent. A cultivator who aligns their Qi flow with their weapon soul receives a passive multiplier that grows with realm advancement. Weapon Qi cannot be suppressed - only focused."},
			{q="ON WEAPON RARITY", t="Weapon souls are rolled from a tiered pool. Common weapons are blunt instruments of power. Divine weapons - the Heaven-Piercing Sword, the Void Lance - are said to exist outside the normal rarity framework entirely."},
			{q="WEAPON SYNERGY", t="A cultivator whose weapon soul, clan martial type, and path are aligned achieves a state of perfect resonance. This triad synergy is not guaranteed by rolling - it must be discovered through reincarnation and experimentation."},
		}},
		-- SECTION 4 (+5) : Nirvana & Reincarnation
		{id="nirvana", title="NIRVANA & REINCARNATION", color=Color3.fromRGB(200,120,255),
		 entries={
			{q="ON REINCARNATION", t="To reincarnate is to surrender all progress in exchange for a permanent multiplier bonus and Reincarnation Points. Insight resets but knowledge endures in the ancestral record. Each life lived leaves an echo in the soul."},
			{q="ON NIRVANA", t="Nirvana is total dissolution. All progress resets completely. In exchange, the minimum talent floor rises permanently and each Nirvana grants +25x additive Qi multiplier. What survives the fire was always meant to."},
			{q="ON TALENT", t="Talent is the innate potential of the soul. It cannot be trained - only rolled at birth or reincarnation. Higher talent amplifies the Qi multiplier base. A Divine talent (9976-10000) is vanishingly rare."},
			{q="REINCARNATION POINTS", t="Each reincarnation grants one Reincarnation Point. These are spent in the Path Tree to permanently amplify Qi gain, ATK, HP, Spirit Stone income, and more. Tier 4 upgrades require reaching Tier 3 first - plan your path carefully."},
		}},
		-- SECTION 5 (+5) : The Three Paths
		{id="paths", title="THE THREE PATHS", color=Color3.fromRGB(180,100,255),
		 entries={
			{q="BEAST PATH", t="The path of primal instinct. Beast cultivators draw power from their physical body and raw force of nature. Qi gain is high; insight is secondary. Beastly Tendencies accrue with each life on this path."},
			{q="DEMON PATH", t="The path of unbounded hunger. Demon cultivators access the Corrupt Element pool. Karma erodes with every cultivation session. The demonic Taint grows the longer one walks this road."},
			{q="HUMAN PATH", t="The balanced path. Human cultivators gain bonus Insight and synergize with sects. Their element pool is broader in rarity access - but what they lack in raw power they recoup through compounding wisdom and sect amplification."},
			{q="HYBRID PATHS", t="Reincarnating across different paths forges a Hybrid. Blood Demon, Wild Sage, Shadow Scholar, Tri-Path Sovereign. Each is rarer and more powerful than any single path alone. The Tri-Path Sovereign requires three distinct path lives."},
		}},
		-- SECTION 6 (+5) : Clans & Bloodlines
		{id="clans", title="CLANS & BLOODLINES", color=Color3.fromRGB(220,60,80),
		 entries={
			{q="ON CLANS", t="A clan is a martial lineage - a tradition of combat and cultivation passed down through generations. Clan membership grants Qi multipliers and weapon synergy bonuses. You cannot choose your clan; it chooses you through the roll."},
			{q="ON BLOODLINES", t="A bloodline is deeper than a clan - it is written in the blood itself. Bloodlines modify Qi gain, vitality, and karma. Some carry special effects that activate under specific paths or conditions."},
			{q="BLOODLINE RARITY", t="Bloodlines follow the standard nine-tier rarity system. Legendary and Mythic bloodlines carry powerful passive effects. A Divine bloodline has never been documented in the historical records - those who claim otherwise are either lying or no longer living."},
			{q="CLAN SYNERGY", t="Matching your clan's martial weapon type to your rolled weapon soul grants a synergy multiplier. The stronger the clan rarity, the larger this bonus. A Divine clan with a matching weapon soul and aligned path is the rarest combination possible."},
		}},
		-- SECTION 7 (+5) : Spirit Stones & Economy
		{id="economy", title="SPIRIT STONES & ECONOMY", color=Color3.fromRGB(150,220,255),
		 entries={
			{q="ON SPIRIT STONES", t="Spirit Stones are the currency of the cultivation world. They are earned through jobs, quests, and sect work. Every upgrade that amplifies your Qi multiplier requires Spirit Stones of increasing grade."},
			{q="STONE GRADES", t="Spirit Stones exist in six grades: common, mid-grade, high-grade, immortal, divine, and chaos. Each grade is one million times more valuable than the last. Upgrades unlock as you reach higher major realms."},
			{q="SECT WORK", t="Joining a sect grants access to sect work missions. These pay in Spirit Stones and XP that raises your sect rank. Higher sect ranks multiply your Qi gain passively. The strongest cultivators have always stood on the shoulders of institutions."},
			{q="INVESTMENT STRATEGY", t="The Qi Multiplier upgrade tree scales exponentially. Early investment in lower-tier upgrades compounds massively over time. Never hoard Spirit Stones - every moment unspent is Qi lost. The Dao rewards those who act."},
		}},
		-- SECTION 8 (+5) : Body Training
		{id="training", title="EXTERNAL TRAINING", color=Color3.fromRGB(220,100,60),
		 entries={
			{q="THE SIX PILLARS", t="External training develops six attributes: Strength, Agility, Endurance, Perception, Spirit Resistance, and Qi Affinity. Each has a distinct effect on your cultivation. Neglecting any one pillar is a path to stagnation."},
			{q="ON STRENGTH", t="Strength increases the base Qi gained per cultivation tick. At high levels the difference becomes significant. A body forged through ten thousand sessions of training will outpace a gifted but lazy cultivator every time."},
			{q="ON PERCEPTION", t="Perception increases ATK damage output. While combat is not the heart of cultivation, a sharp mind that perceives the flow of Qi in an opponent is the root of all martial achievement. Fifteen levels of Perception is the cap - but the cap is high."},
			{q="ON QI AFFINITY", t="Qi Affinity scales all Qi multiplier sources by a small percentage per level. Unlike other stats which have linear returns, Qi Affinity compounds multiplicatively with the rest of your build. It is the last stat trained and the first to show results."},
		}},
		-- SECTION 9 (+5) : Karma & Fate
		{id="karma", title="KARMA & FATE", color=Color3.fromRGB(200,180,120),
		 entries={
			{q="ON KARMA", t="Karma reflects the moral weight of your actions across lifetimes. Positive karma improves element roll outcomes and influences breakthrough success. Negative karma does the opposite. The Dao is not blind - it watches."},
			{q="KARMIC DEBT", t="The Demon path naturally erodes karma with each cultivation session. This is not a flaw in the path - it is the path. A demon who understands this accepts the debt. The debt can be managed but never erased while the Taint holds."},
			{q="KARMIC LUCK", t="High karma subtly shifts element rolls toward rarer outcomes. The mechanic is not visible in the UI but its effects compound over hundreds of rolls. A cultivator of pure karma who rolls ten thousand times will statistically see more Rare outcomes than one of neutral karma."},
			{q="FATE VERSUS WILL", t="The ancient texts debate whether fate or will governs cultivation. The evidence suggests both are true simultaneously. Talent sets the ceiling. Will determines how close to that ceiling you ever get. Most cultivators never reach their own potential."},
		}},
		-- SECTION 10 (+5) : Advanced Theory
		{id="advanced", title="ADVANCED CULTIVATION THEORY", color=Color3.fromRGB(100,240,220),
		 entries={
			{q="THE MULTIPLIER STACK", t="Your final Qi gain is the product of many independent multipliers: base rate, talent, path bonus, clan bonus, bloodline bonus, element bonus, upgrade bonus, realm multiplier, Nirvana bonus, and external training. Each multiplier amplifies all others - this is why late-game growth feels exponential."},
			{q="BREAKTHROUGH THEORY", t="A breakthrough occurs when accumulated Qi meets the threshold for the current stage. The threshold scales steeply with each minor stage, especially stages 8 through 10. Reincarnation multipliers and Nirvana bonuses directly lower these thresholds."},
			{q="ON DIMINISHING RETURNS", t="There are no diminishing returns on Qi multipliers in this system - every source stacks multiplicatively at full value. This is by design. The Dao rewards the comprehensive cultivator who pursues every avenue, not the specialist who maxes a single stat."},
			{q="THE PINNACLE", t="Reaching the thirtieth major realm - The One Before Creation - is the stated goal of all cultivation. Those who achieve it are said to exist outside the normal rules of time and causality. Whether the game allows you to reach it is a different question entirely."},
		}},
	}

	-- Each section gives +5 insight when studied (first time per life → marks insightLearned)
	-- Sections loop: build toggle header + entries + STUDY button per section
	for _, sec in ipairs(LIB_SECTIONS) do
		local secId = sec.id
		local secOpen = false
		-- Section header button
		local togBtn = Instance.new("TextButton")
		togBtn.Size=UDim2.new(1,0,0,34); togBtn.BackgroundColor3=Color3.fromRGB(10,8,20)
		togBtn.Font=Enum.Font.GothamBold; togBtn.TextSize=12; togBtn.AutoButtonColor=false
		togBtn.TextColor3=sec.color; togBtn.TextXAlignment=Enum.TextXAlignment.Left
		togBtn.Text="▶  "..sec.title; corner(togBtn,6); stroke(togBtn,sec.color:Lerp(Color3.new(0,0,0),0.6),0.8)
		togBtn.Parent=p

		local entryContainer = Instance.new("Frame")
		entryContainer.Size=UDim2.new(1,0,0,0); entryContainer.AutomaticSize=Enum.AutomaticSize.Y
		entryContainer.BackgroundTransparency=1; entryContainer.Visible=false; entryContainer.Parent=p
		local ecL=Instance.new("UIListLayout"); ecL.SortOrder=Enum.SortOrder.LayoutOrder; ecL.Padding=UDim.new(0,3); ecL.Parent=entryContainer

		for _, entry in ipairs(sec.entries) do
			local qLbl=Instance.new("TextLabel"); qLbl.Size=UDim2.new(1,0,0,0); qLbl.AutomaticSize=Enum.AutomaticSize.Y
			qLbl.BackgroundTransparency=1; qLbl.Font=Enum.Font.GothamBold; qLbl.TextSize=12; qLbl.TextColor3=sec.color
			qLbl.TextXAlignment=Enum.TextXAlignment.Left; qLbl.TextWrapped=true; qLbl.Text="  "..entry.q; qLbl.Parent=entryContainer
			local tLbl=Instance.new("TextLabel"); tLbl.Size=UDim2.new(1,-16,0,0); tLbl.AutomaticSize=Enum.AutomaticSize.Y
			tLbl.Position=UDim2.new(0,8,0,0); tLbl.BackgroundTransparency=1; tLbl.Font=Enum.Font.Gotham
			tLbl.TextSize=11; tLbl.TextColor3=C.dim; tLbl.TextXAlignment=Enum.TextXAlignment.Left; tLbl.TextWrapped=true
			tLbl.Text=entry.t; tLbl.Parent=entryContainer
			local div=Instance.new("Frame"); div.Size=UDim2.new(1,0,0,1); div.BackgroundColor3=C.border
			div.BorderSizePixel=0; div.BackgroundTransparency=0.6; div.Parent=entryContainer
		end

		-- Study button at bottom of each section
		local studyRow = Instance.new("Frame"); studyRow.Size=UDim2.new(1,0,0,32); studyRow.BackgroundTransparency=1; studyRow.Parent=entryContainer
		local studyBtn = Instance.new("TextButton"); studyBtn.Size=UDim2.new(0.55,0,0,28); studyBtn.AnchorPoint=Vector2.new(0,0.5)
		studyBtn.Position=UDim2.new(0,0,0.5,0); studyBtn.Font=Enum.Font.GothamBold; studyBtn.TextSize=12
		studyBtn.AutoButtonColor=false; studyBtn.ZIndex=3; corner(studyBtn,6); studyBtn.Parent=studyRow
		local studyStatusLbl=Instance.new("TextLabel"); studyStatusLbl.BackgroundTransparency=1; studyStatusLbl.TextSize=11
		studyStatusLbl.Font=Enum.Font.Gotham; studyStatusLbl.TextColor3=C.dim; studyStatusLbl.TextXAlignment=Enum.TextXAlignment.Right
		studyStatusLbl.Position=UDim2.new(0.57,0,0,0); studyStatusLbl.Size=UDim2.new(0.42,0,1,0); studyStatusLbl.Parent=studyRow

		local function refreshStudyBtn()
			local alreadyLearned = G.insightLearned and G.insightLearned[secId]
			local insightFull = (G.insight or 1) >= (G.insightMax or 50)
			if alreadyLearned then
				-- This life: show if insight is full or available
				if insightFull then
					studyBtn.Text = "✓ Already studied"; studyBtn.BackgroundColor3=Color3.fromRGB(14,24,14); studyBtn.TextColor3=C.dim
					stroke(studyBtn, C.border, 0.6); studyStatusLbl.Text = "Insight: "..math.floor(G.insight or 1).." / "..(G.insightMax or 50)
				else
					studyBtn.Text = "Re-study (+5 Insight)"; studyBtn.BackgroundColor3=Color3.fromRGB(14,26,44); studyBtn.TextColor3=Color3.fromRGB(100,200,255)
					stroke(studyBtn, Color3.fromRGB(60,140,220), 0.8); studyStatusLbl.Text = "Insight: "..math.floor(G.insight or 1).." / "..(G.insightMax or 50)
				end
			else
				studyBtn.Text = "📖 Study (+5 Insight)"; studyBtn.BackgroundColor3=sec.color:Lerp(Color3.new(0,0,0),0.65); studyBtn.TextColor3=Color3.new(1,1,1)
				stroke(studyBtn, sec.color, 0.7); studyStatusLbl.Text = "Not yet studied this life"
			end
		end
		refreshStudyBtn()

		studyBtn.MouseButton1Click:Connect(function()
			local insightFull = (G.insight or 1) >= (G.insightMax or 50)
			if insightFull then addLog("Insight already at maximum ("..G.insightMax..")."); return end
			local gain = math.min(5, (G.insightMax or 50) - (G.insight or 1))
			G.insight = (G.insight or 1) + gain
			if not G.insightLearned then G.insightLearned = {} end
			G.insightLearned[secId] = true
			addLog("Studied: "..sec.title.."  +"..(gain).." Insight → "..math.floor(G.insight).." / "..(G.insightMax or 50))
			-- If insight hits max this life, unlock Inherit Knowledge permanently
			if (G.insight or 1) >= (G.insightMax or 50) then
				G.ancestorMaxInsight = true
			end
			refreshStudyBtn()
			refreshInheritBtn()
		end)

		togBtn.MouseButton1Click:Connect(function()
			secOpen = not secOpen
			entryContainer.Visible = secOpen
			togBtn.Text = (secOpen and "▼  " or "▶  ")..sec.title
			togBtn.TextColor3 = secOpen and C.gold or sec.color
			refreshStudyBtn()
		end)
	end
end

-- HYBRID PATH TAB
do
	local p = tabPanels.hybrid
	lbl(p, "HYBRID PATH", 20, C.gold, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	lbl(p, "Coming in a future update.", 11, C.dim, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	hline(p)
	hline(p)

	-- Under-construction banner
	local banner = Instance.new("Frame"); banner.Size=UDim2.new(1,0,0,180); banner.BackgroundColor3=Color3.fromRGB(8,5,18)
	corner(banner,12); stroke(banner,Color3.fromRGB(255,180,60),2); banner.Parent=p
	for i=0,12 do
		local stripe=Instance.new("Frame"); stripe.Size=UDim2.new(0,24,0,240)
		stripe.Position=UDim2.new(0,i*32-16,-0.1,0); stripe.Rotation=15; stripe.BorderSizePixel=0
		stripe.BackgroundColor3=(i%2==0) and Color3.fromRGB(255,180,60) or Color3.fromRGB(8,5,18)
		stripe.BackgroundTransparency=(i%2==0) and 0.72 or 1; stripe.ZIndex=1; stripe.Parent=banner
	end
	local warnIcon=Instance.new("TextLabel"); warnIcon.BackgroundTransparency=1; warnIcon.TextSize=44; warnIcon.Font=Enum.Font.GothamBold
	warnIcon.TextColor3=Color3.fromRGB(255,200,60); warnIcon.TextXAlignment=Enum.TextXAlignment.Center
	warnIcon.AnchorPoint=Vector2.new(0.5,0.5); warnIcon.Position=UDim2.new(0.5,0,0.35,0); warnIcon.Size=UDim2.new(1,0,0,52); warnIcon.Text="~"; warnIcon.ZIndex=2; warnIcon.Parent=banner
	local warnTitle=Instance.new("TextLabel"); warnTitle.BackgroundTransparency=1; warnTitle.TextSize=18; warnTitle.Font=Enum.Font.GothamBold
	warnTitle.TextColor3=Color3.fromRGB(255,200,60); warnTitle.TextXAlignment=Enum.TextXAlignment.Center
	warnTitle.AnchorPoint=Vector2.new(0.5,0.5); warnTitle.Position=UDim2.new(0.5,0,0.62,0); warnTitle.Size=UDim2.new(1,0,0,22); warnTitle.Text="HYBRID PATH"; warnTitle.ZIndex=2; warnTitle.Parent=banner
	local warnSub=Instance.new("TextLabel"); warnSub.BackgroundTransparency=1; warnSub.TextSize=13; warnSub.Font=Enum.Font.Gotham
	warnSub.TextColor3=Color3.fromRGB(200,170,100); warnSub.TextXAlignment=Enum.TextXAlignment.Center
	warnSub.AnchorPoint=Vector2.new(0.5,0.5); warnSub.Position=UDim2.new(0.5,0,0.82,0); warnSub.Size=UDim2.new(1,0,0,18); warnSub.Text="Under Construction - Fully arriving in v9.5"; warnSub.ZIndex=2; warnSub.Parent=banner

	hline(p)

	-- Current hybrid status card (live)
	local hybStatCard=Instance.new("Frame"); hybStatCard.Size=UDim2.new(1,0,0,70); hybStatCard.BackgroundColor3=C.panel
	corner(hybStatCard,8); stroke(hybStatCard,Color3.fromRGB(255,180,60),1); hybStatCard.Parent=p
	local hybNameLbl=lbl(hybStatCard,"HYBRID PATH:  None yet",14,Color3.fromRGB(255,180,60),Enum.Font.GothamBold)
	hybNameLbl.Position=UDim2.new(0,10,0,6); hybNameLbl.Size=UDim2.new(1,-20,0,18)
	local hybDescLbl=lbl(hybStatCard,"Reincarnate across different paths to forge a hybrid lineage.",12,C.dim)
	hybDescLbl.Position=UDim2.new(0,10,0,26); hybDescLbl.Size=UDim2.new(1,-20,0,14); hybDescLbl.TextWrapped=true
	local hybMultLbl=lbl(hybStatCard,"",13,C.gold,Enum.Font.GothamBold)
	hybMultLbl.Position=UDim2.new(0,10,0,44); hybMultLbl.Size=UDim2.new(1,-20,0,14)
	RunService.Heartbeat:Connect(function()
		if not tabPanels.hybrid.Visible then return end
		local hd = G.hybridPathData
		if hd then
			hybNameLbl.Text=(hd.icon or "HYBRID").." "..hd.name; hybNameLbl.TextColor3=hd.color or Color3.fromRGB(255,180,60)
			hybDescLbl.Text=(hd.desc or "")
			hybMultLbl.Text="Qi Bonus: +"..string.format("%.2f",hd.multBonus).."x  |  Paths: "..table.concat(hd.pathExtensions or {},"/")
		elseif G.hybridPath then
			hybNameLbl.Text="Hybrid: "..G.hybridPath; hybNameLbl.TextColor3=Color3.fromRGB(255,180,60)
			hybDescLbl.Text="Path data loading..."
			hybMultLbl.Text=""
		else
			hybNameLbl.Text="No hybrid path yet"; hybNameLbl.TextColor3=C.dim
			hybDescLbl.Text="Reincarnate across different paths to forge a hybrid lineage."
			hybMultLbl.Text=""
		end
	end)

	hline(p)

	-- Preview of what's coming
	lbl(p, "PREVIEW  (v9.5)", 13, Color3.fromRGB(255,180,60), Enum.Font.GothamBold, Enum.TextXAlignment.Center)
	local HYBRIDS_PREVIEW = {
		{name="Blood Demon     血魔",     paths="Demon + Beast",  mult="+8x",   desc="The hunger of the beast fused with demonic corruption. Highest raw Qi. Brutal karma cost."},
		{name="Wild Sage        野賢",    paths="Beast + Human",  mult="+5x",   desc="Primal intuition sharpened by wisdom. Body and mind in equilibrium. High HP and Insight."},
		{name="Shadow Scholar  影學",     paths="Demon + Human",  mult="+6x",   desc="Dark knowledge without full corruption. Insight amplified by demonic hunger. Unstable but powerful."},
		{name="Tri-Path Sovereign  三道皇",paths="All Three",     mult="+15x",  desc="Rarest hybrid. Requires three distinct reincarnation paths. Transcends the normal multiplier ceiling."},
	}
	for _, h in ipairs(HYBRIDS_PREVIEW) do
		local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,62); card.BackgroundColor3=Color3.fromRGB(10,8,20)
		corner(card,8); stroke(card,Color3.fromRGB(80,60,30),0.8); card.Parent=p
		local nl=lbl(card,h.name,13,Color3.fromRGB(200,160,80),Enum.Font.GothamBold); nl.Position=UDim2.new(0,10,0,5); nl.Size=UDim2.new(0.6,0,0,16)
		local pl=lbl(card,h.paths,11,C.dim); pl.Position=UDim2.new(0,10,0,23); pl.Size=UDim2.new(0.6,0,0,12)
		local dl=lbl(card,h.desc,10,Color3.fromRGB(120,110,90)); dl.Position=UDim2.new(0,10,0,37); dl.Size=UDim2.new(0.75,0,0,22); dl.TextWrapped=true
		local ml=lbl(card,h.mult,16,C.gold,Enum.Font.GothamBold); ml.AnchorPoint=Vector2.new(1,0.5); ml.Position=UDim2.new(1,-8,0.5,0); ml.Size=UDim2.new(0.18,0,0,30); ml.TextXAlignment=Enum.TextXAlignment.Center
		local comingSoon=lbl(card,"v9.5",9,Color3.fromRGB(100,80,40)); comingSoon.AnchorPoint=Vector2.new(1,1); comingSoon.Position=UDim2.new(1,-6,1,-4); comingSoon.Size=UDim2.new(0.15,0,0,10)
	end
end

-- Artifact detail/upgrade section (second block — currently stub)
do
	local p = tabPanels.artifact
	hline(p)
	lbl(p,"ARTIFACT SLOTS",13,Color3.fromRGB(220,170,80),Enum.Font.GothamBold)
	lbl(p,"Artifacts occupy slots below. Equip them from your Inventory once obtained.",12,C.dim)
	-- Placeholder slot grid
	local slotFrame=Instance.new("Frame"); slotFrame.Size=UDim2.new(1,0,0,0); slotFrame.AutomaticSize=Enum.AutomaticSize.Y; slotFrame.BackgroundTransparency=1; slotFrame.Parent=p
	local grid=Instance.new("UIGridLayout"); grid.CellSize=UDim2.new(0,80,0,80); grid.CellPadding=UDim2.new(0,8,0,8); grid.Parent=slotFrame
	for i=1,6 do
		local slot=Instance.new("Frame"); slot.BackgroundColor3=Color3.fromRGB(10,8,18); slot.BorderSizePixel=0; corner(slot,8); stroke(slot,Color3.fromRGB(60,50,90),1); slot.Parent=slotFrame
		local sl=Instance.new("TextLabel"); sl.BackgroundTransparency=1; sl.Size=UDim2.new(1,0,1,0); sl.Font=Enum.Font.Gotham; sl.TextSize=11; sl.TextColor3=Color3.fromRGB(60,55,80); sl.TextXAlignment=Enum.TextXAlignment.Center; sl.Text="Empty"; sl.Parent=slot
	end
	-- Show equipped artifacts from inventory
	RunService.Heartbeat:Connect(function()
		if not tabPanels.artifact.Visible then return end
		local inv = G.inventory or {}
		for _, child in ipairs(slotFrame:GetChildren()) do
			if child:IsA("Frame") then
				child:FindFirstChildOfClass("TextLabel").Text = "Empty"
				child:FindFirstChildOfClass("TextLabel").TextColor3 = Color3.fromRGB(60,55,80)
				stroke(child, Color3.fromRGB(60,50,90), 1)
			end
		end
	end)
end
	lbl(p,"Equip powerful relics to boost your cultivation path.",11,C.dim)
	hline(p)
end

restartBtn.MouseButton1Click:Connect(function()
	G.qi=0; G.hp=30; G.hpMax=30; G.insight=1; G.karma=0; 	G.majorRealm=0; G.minorRealm=0; G.qiMax=50; G.qiMultiplier=1.0
	G.upgradeMultBonus=0; G.artifactMultBonus=0; G.questMultBonus=0
	G.logLines={}; G.flags={}; G.path="none"
	G.upgradeLevels={}; G.body={strength=1,agility=1,endurance=1,perception=1,spiritRes=1,qiAffinity=1}
	G.sect={name="None",rank=1,xp=0,rankMultiplier=1.0,locked=false,pactBonusActive=false,pactQiBonus=nil}
	G._gameHasStarted = false  -- hide log while back at menu
	updateArt(); updateSidebar()
	addLog("Cultivation reset."); switchTab("cultivate")
end)

-- Startup calls (XianGame handles BG/scrollArea; these are fallback no-ops)
pcall(function() if ctx.BG then ctx.BG.Visible = true end end)
pcall(function() if ctx.scrollArea then ctx.scrollArea.Visible = false end end)
pcall(function() switchTab("cultivate") end)
pcall(function() updateArt() end)
pcall(function() updateSidebar() end)
pcall(function() addLog("v10.0  -  The Sealed Throne") end)



-- ============================================================
-- ADMIN PANEL REMOTE LISTENERS
-- Server fires AdminShow/AdminHide to grant/revoke panel visibility
-- Works for all players - tyrengramm always retains panel (server enforces)
-- ============================================================
task.spawn(function()
	local RS = game:GetService("ReplicatedStorage")
	local Players = game:GetService("Players")
	local lp = Players.LocalPlayer
	local ADMIN_ROOT_NAME = "tyrengramm"

	-- Build admin panel for this player (called when AdminShow fires)
	local function buildAdminPanel()
		-- Check if panel already exists
		if lp.PlayerGui:FindFirstChild("XianAdminPanel") then return end

		local sg = lp.PlayerGui:WaitForChild("XianGui", 10)
		if not sg then return end

		local UserInputService = game:GetService("UserInputService")
		local TweenService = game:GetService("TweenService")
		local C = {
			gold=Color3.fromRGB(255,200,50),
			green=Color3.fromRGB(80,220,100),
			red=Color3.fromRGB(220,60,60),
			dim=Color3.fromRGB(120,110,140),
			panel=Color3.fromRGB(12,8,22),
			grey=Color3.fromRGB(80,80,90),
		}
		local function corner(f,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 6);c.Parent=f end
		local function stroke_(f,col,t) local s=Instance.new("UIStroke");s.Color=col;s.Thickness=t or 1;s.Parent=f end

		local frame = Instance.new("Frame")
		-- frame: fixed header + expandable body; NO UIListLayout on frame itself
		-- (UIListLayout fights AutomaticSize.None when minimizing)
		frame.AutomaticSize = Enum.AutomaticSize.None
		frame.Size = UDim2.new(0,240,0,0)  -- will be set properly after body builds

		-- No layout on frame - hRow is absolute at top, body sits below it
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft=UDim.new(0,6); pad.PaddingRight=UDim.new(0,6)
		pad.Parent = frame

		-- Header row - absolute position at top of frame
		local hRow = Instance.new("Frame")
		hRow.Size = UDim2.new(1,0,0,30); hRow.Position=UDim2.new(0,0,0,0)
		hRow.BackgroundTransparency=1; hRow.ZIndex=201; hRow.Parent=frame
		local hLbl = Instance.new("TextLabel")
		hLbl.BackgroundTransparency=1; hLbl.TextSize=14; hLbl.Font=Enum.Font.GothamBold
		hLbl.TextColor3=Color3.fromRGB(200,100,255); hLbl.TextXAlignment=Enum.TextXAlignment.Left
		hLbl.Size=UDim2.new(0.75,0,1,0); hLbl.Text="⚙  ADMIN  ["..lp.Name.."]"; hLbl.ZIndex=202; hLbl.Parent=hRow

		local minBtn = Instance.new("TextButton")
		minBtn.AnchorPoint=Vector2.new(1,0.5); minBtn.Position=UDim2.new(1,0,0.5,0)
		minBtn.Size=UDim2.new(0,22,0,18); minBtn.BackgroundColor3=Color3.fromRGB(30,10,50)
		minBtn.Font=Enum.Font.GothamBold; minBtn.TextSize=12; minBtn.TextColor3=Color3.fromRGB(200,100,255)
		minBtn.Text="−"; minBtn.AutoButtonColor=false; minBtn.ZIndex=202; corner(minBtn,4); minBtn.Parent=hRow

		-- Body - sits below header, has its own list layout and auto-sizes
		local body = Instance.new("Frame")
		body.Position=UDim2.new(0,0,0,30)
		body.Size=UDim2.new(1,0,0,0); body.AutomaticSize=Enum.AutomaticSize.Y
		body.BackgroundTransparency=1; body.ZIndex=201; body.Parent=frame
		local bodyPad=Instance.new("UIPadding"); bodyPad.PaddingTop=UDim.new(0,4); bodyPad.PaddingBottom=UDim.new(0,8); bodyPad.Parent=body
		local bLayout=Instance.new("UIListLayout"); bLayout.SortOrder=Enum.SortOrder.LayoutOrder; bLayout.Padding=UDim.new(0,3); bLayout.Parent=body

		-- Resize frame to fit header + body content
		local function syncFrameSize()
			if not minimized then
				-- frame height = header(30) + body content height
				local bh = body.AbsoluteSize.Y
				frame.Size = UDim2.new(0,240,0, 30 + bh)
			end
		end
		-- Keep frame in sync as body grows
		bLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncFrameSize)

		local minimized = false
		minBtn.MouseButton1Click:Connect(function()
			minimized = not minimized
			body.Visible = not minimized
			minBtn.Text = minimized and "+" or "−"
			if minimized then
				frame.AutomaticSize = Enum.AutomaticSize.None
				frame.Size = UDim2.new(0, 240, 0, 30)
			else
				frame.AutomaticSize = Enum.AutomaticSize.None
				syncFrameSize()
			end
		end)

		-- Drag
		local dragging,dragStart,startPos=false,nil,nil
		hLbl.InputBegan:Connect(function(inp)
			if inp.UserInputType==Enum.UserInputType.MouseButton1 then
				dragging=true; dragStart=inp.Position; startPos=frame.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(inp)
			if dragging and inp.UserInputType==Enum.UserInputType.MouseMovement then
				local d=inp.Position-dragStart
				frame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
			end
		end)
		UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
		end)

		-- Helper: button in body
		local function aBtn(label, col, onClick)
			local b=Instance.new("TextButton")
			b.Size=UDim2.new(1,0,0,24); b.BackgroundColor3=col or Color3.fromRGB(30,20,50)
			b.Font=Enum.Font.GothamBold; b.TextSize=13; b.TextColor3=Color3.new(1,1,1)
			b.Text=label; b.AutoButtonColor=false; b.ZIndex=201; corner(b,5); b.Parent=body
			b.MouseButton1Click:Connect(onClick); return b
		end

		-- Input row helper
		local inputs = {}
		local function aInput(label, default)
			local row=Instance.new("Frame")
			row.Size=UDim2.new(1,0,0,22); row.BackgroundTransparency=1; row.ZIndex=201; row.Parent=body
			local nl=Instance.new("TextLabel"); nl.BackgroundTransparency=1; nl.TextSize=12; nl.Font=Enum.Font.GothamBold
			nl.TextColor3=Color3.fromRGB(180,180,180); nl.TextXAlignment=Enum.TextXAlignment.Left
			nl.Size=UDim2.new(0.48,0,1,0); nl.Text=label; nl.ZIndex=201; nl.Parent=row
			local box=Instance.new("TextBox")
			box.Size=UDim2.new(0.51,0,1,0); box.Position=UDim2.new(0.49,0,0,0)
			box.BackgroundColor3=Color3.fromRGB(20,14,36); box.TextColor3=Color3.new(1,1,1)
			box.Font=Enum.Font.Gotham; box.TextSize=13; box.ClearTextOnFocus=false
			box.Text=default or "0"; box.ZIndex=201; corner(box,4); stroke_(box,Color3.fromRGB(100,60,180),0.8); box.Parent=row
			return box
		end

		-- Popup for grant/revoke
		local popup=Instance.new("Frame")
		popup.Size=UDim2.new(0,180,0,80); popup.BackgroundColor3=Color3.fromRGB(10,6,22)
		popup.Position=UDim2.new(1,6,0,0); popup.ZIndex=210; popup.Visible=false
		corner(popup,8); stroke_(popup,Color3.fromRGB(180,60,255),1); popup.Parent=frame
		local pTitle=Instance.new("TextLabel"); pTitle.BackgroundTransparency=1; pTitle.TextSize=13; pTitle.Font=Enum.Font.GothamBold
		pTitle.TextColor3=Color3.fromRGB(200,100,255); pTitle.Position=UDim2.new(0,8,0,6); pTitle.Size=UDim2.new(1,-16,0,14)
		pTitle.Text="Player Name:"; pTitle.ZIndex=211; pTitle.Parent=popup
		local pBox=Instance.new("TextBox"); pBox.Size=UDim2.new(1,-16,0,22); pBox.Position=UDim2.new(0,8,0,22)
		pBox.BackgroundColor3=Color3.fromRGB(20,14,36); pBox.TextColor3=Color3.new(1,1,1)
		pBox.Font=Enum.Font.Gotham; pBox.TextSize=14; pBox.Text=""; pBox.ClearTextOnFocus=false
		pBox.ZIndex=211; corner(pBox,4); stroke_(pBox,Color3.fromRGB(100,60,180),0.8); pBox.Parent=popup
		local pConfirm=Instance.new("TextButton"); pConfirm.Size=UDim2.new(0.48,0,0,22); pConfirm.Position=UDim2.new(0,8,0,50)
		pConfirm.BackgroundColor3=Color3.fromRGB(40,20,80); pConfirm.Font=Enum.Font.GothamBold; pConfirm.TextSize=13
		pConfirm.TextColor3=Color3.new(1,1,1); pConfirm.Text="CONFIRM"; pConfirm.AutoButtonColor=false
		pConfirm.ZIndex=211; corner(pConfirm,5); pConfirm.Parent=popup
		local pCancel=Instance.new("TextButton"); pCancel.Size=UDim2.new(0.45,0,0,22); pCancel.Position=UDim2.new(0.53,0,0,50)
		pCancel.BackgroundColor3=Color3.fromRGB(60,10,10); pCancel.Font=Enum.Font.GothamBold; pCancel.TextSize=13
		pCancel.TextColor3=Color3.new(1,1,1); pCancel.Text="CANCEL"; pCancel.AutoButtonColor=false
		pCancel.ZIndex=211; corner(pCancel,5); pCancel.Parent=popup
		pCancel.MouseButton1Click:Connect(function() popup.Visible=false; pBox.Text="" end)

		local pAction = nil
		pConfirm.MouseButton1Click:Connect(function()
			local targetName = pBox.Text
			if targetName and #targetName > 1 then
				if pAction == "grant" then
					local r = RS:FindFirstChild("AdminGrant")
					if r then r:FireServer(targetName) end
					addLog("[ADMIN] Grant fired for: "..targetName)
				elseif pAction == "revoke" then
					if targetName == ADMIN_ROOT_NAME then
						addLog("[ADMIN] Cannot revoke root admin.")
					else
						local r = RS:FindFirstChild("AdminRevoke")
						if r then r:FireServer(targetName) end
						addLog("[ADMIN] Revoke fired for: "..targetName)
					end
				end
			else addLog("[ADMIN] Enter a player name.") end
			popup.Visible=false; pBox.Text=""
		end)

		-- Input rows
		local iSS    = aInput("SpiritStones:")
		local iQi    = aInput("Qi:")
		local iHP    = aInput("HP:")
		local iKarma = aInput("Karma:")
		local iReinc = aInput("Reincarnations:")
		local iNirv  = aInput("Nirvanas:")
		local iMajor = aInput("MajorRealm:")
		local iMinor = aInput("MinorRealm:")

		-- Apply stats button
		aBtn("APPLY STATS", Color3.fromRGB(20,40,80), function()
			local function n(box) return tonumber(box.Text) or 0 end
			if n(iSS)    ~= 0 then G.spiritStones = math.max(0, G.spiritStones + n(iSS)) end
			if n(iQi)    ~= 0 then G.qi = math.max(0, G.qi + n(iQi)) end
			if n(iHP)    ~= 0 then G.hp = math.clamp(G.hp + n(iHP), 0, G.hpMax) end
			if n(iKarma) ~= 0 then G.karma = G.karma + n(iKarma) end
			if n(iReinc) ~= 0 then G.reincarnations = math.max(0, G.reincarnations + n(iReinc)) end
			if n(iNirv)  ~= 0 then G.nirvanas = math.max(0, G.nirvanas + n(iNirv)) end
			if n(iMajor) ~= 0 then G.majorRealm = math.max(0, n(iMajor)) end
			if n(iMinor) ~= 0 then G.minorRealm = math.max(0, n(iMinor)) end
			recalcMult(); updateSidebar()
			addLog("[ADMIN] Stats applied.")
		end)

		aBtn("MAX ALL UPGRADES", Color3.fromRGB(30,20,60), function()
			local XianDataA = require(game.ReplicatedStorage.XianData)
			for _, ud in ipairs(UPGRADE_DEFS or {}) do
				if not G.incomeUpgrades[ud.id] then
					G.incomeUpgrades[ud.id] = true
					G.qiMultFromIncome = (G.qiMultFromIncome or 0) + (ud.multBonus or 0)
				end
			end
			recalcMult(); refreshUpgradeUI()
			addLog("[ADMIN] All upgrades maxed.")
		end)

		aBtn("RESET UPGRADES", Color3.fromRGB(50,10,10), function()
			G.incomeUpgrades = {}; G.qiMultFromIncome = 0
			recalcMult(); refreshUpgradeUI()
			addLog("[ADMIN] Upgrades reset.")
		end)

		aBtn("MAX ALL REROLLS 🎲", Color3.fromRGB(20,40,60), function()
			G.elementRerolls   = 999
			G.bloodlineRerolls = 999
			G.clanRerolls      = 999
			G.weaponRerolls    = 999
			addLog("[ADMIN] All rerolls set to 999.")
			updateSidebar()
		end)

		-- Give Element (admin bypass - ignores path requirement)
		local iElemName = aInput("ElementName (self):")
		aBtn("GIVE ELEMENT TO SELF", Color3.fromRGB(15,40,60), function()
			local name = iElemName.Text:match("^%s*(.-)%s*$"):lower()
			if #name == 0 then addLog("[ADMIN] Enter element name."); return end
			local XianDataAE = require(game.ReplicatedStorage.XianData)
			local allEls = {}
			for _, el in ipairs(XianDataAE.ELEMENTS or {}) do table.insert(allEls, el) end
			for _, el in ipairs(XianDataAE.DEMONIC_ELEMENTS or {}) do table.insert(allEls, el) end
			local found = nil
			for _, el in ipairs(allEls) do
				if el.name:lower() == name or el.id:lower() == name then found = el; break end
			end
			if not found then
				-- partial match fallback
				for _, el in ipairs(allEls) do
					if el.name:lower():find(name, 1, true) then found = el; break end
				end
			end
			if not found then addLog("[ADMIN] Element not found: "..iElemName.Text); return end
			if not G.elements then G.elements = {} end
			table.insert(G.elements, found)
			G.artifactMultBonus = (G.artifactMultBonus or 0) + (found.multBonus or 0)
			if found.stat == "qi" then G.qiMax = G.qiMax + (found.bonus or 0)
			elseif found.stat == "hp" then G.hpMax = G.hpMax + (found.bonus or 0); G.hp = math.min(G.hp + (found.bonus or 0), G.hpMax)
			end
			recalcMult()
			addLog("[ADMIN] Gave element: "..found.name.." ["..found.rarity.."] to self")
		end)

		-- Give element to another player by name
		local iTargetPlayerEl = aInput("TargetPlayer (elem):")
		local iTargetElemName = aInput("ElementName (target):")
		aBtn("GIVE ELEMENT TO PLAYER", Color3.fromRGB(10,30,50), function()
			local targetName = iTargetPlayerEl.Text:match("^%s*(.-)%s*$")
			local elemName   = iTargetElemName.Text:match("^%s*(.-)%s*$"):lower()
			if #targetName < 1 or #elemName < 1 then addLog("[ADMIN] Enter player and element name."); return end
			local XianDataAE2 = require(game.ReplicatedStorage.XianData)
			local allEls2 = {}
			for _, el in ipairs(XianDataAE2.ELEMENTS or {}) do table.insert(allEls2, el) end
			for _, el in ipairs(XianDataAE2.DEMONIC_ELEMENTS or {}) do table.insert(allEls2, el) end
			local foundEl = nil
			for _, el in ipairs(allEls2) do
				if el.name:lower() == elemName or el.id:lower() == elemName then foundEl = el; break end
			end
			if not foundEl then
				for _, el in ipairs(allEls2) do
					if el.name:lower():find(elemName, 1, true) then foundEl = el; break end
				end
			end
			if not foundEl then addLog("[ADMIN] Element not found: "..iTargetElemName.Text); return end
			-- Fire to server to relay to target player
			local AdminGiveEl = game.ReplicatedStorage:FindFirstChild("AdminGiveElement")
			if not AdminGiveEl then
				AdminGiveEl = Instance.new("RemoteEvent")
				AdminGiveEl.Name = "AdminGiveElement"
				AdminGiveEl.Parent = game.ReplicatedStorage
			end
			AdminGiveEl:FireServer(targetName, foundEl.id)
			addLog("[ADMIN] Sent element "..foundEl.name.." to player: "..targetName)
		end)


		aBtn("▶  RARITY BOOST ON", Color3.fromRGB(10,40,10), function()
			G._adminRarityBoost = true
			addLog("[ADMIN] Rarity boost ON.")
		end)

		aBtn("RARITY BOOST OFF", Color3.fromRGB(40,10,10), function()
			G._adminRarityBoost = false
			addLog("[ADMIN] Rarity boost OFF.")
		end)

		-- Grant / Revoke admin buttons
		aBtn("GRANT ADMIN ▶", Color3.fromRGB(20,50,20), function()
			pAction = "grant"; pTitle.Text = "Grant admin to:"; popup.Visible = true; pBox:CaptureFocus()
		end)

		aBtn("REVOKE ADMIN ✕", Color3.fromRGB(50,10,10), function()
			pAction = "revoke"; pTitle.Text = "Revoke admin from:"; popup.Visible = true; pBox:CaptureFocus()
		end)

		-- ── Finalize: name, style, and parent the frame ─────────────────────
		frame.Name = "XianAdminPanel"
		frame.BackgroundColor3 = Color3.fromRGB(10, 6, 22)
		frame.BorderSizePixel = 0
		frame.Position = UDim2.new(0, 12, 0, 120)
		frame.ZIndex = 200
		corner(frame, 8)
		stroke_(frame, Color3.fromRGB(140, 60, 220), 1.5)

		-- Parent to a dedicated ScreenGui so it floats above everything
		local adminSg = Instance.new("ScreenGui")
		adminSg.Name = "XianAdminPanel"
		adminSg.DisplayOrder = 500
		adminSg.ResetOnSpawn = false
		adminSg.IgnoreGuiInset = true
		adminSg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		adminSg.Parent = lp.PlayerGui
		frame.Parent = adminSg

		-- Sync size once body has rendered
		task.wait(0.1)
		syncFrameSize()
	end

	-- Listen for server telling this client to show/hide the panel
	-- Both tyrengramm and sunaharaa are root admins (client-side check)
	local ADMIN_NAMES = {tyrengramm=true, sunaharaa=true}

	local showRemote = RS:WaitForChild("AdminShow", 30)
	local hideRemote = RS:WaitForChild("AdminHide", 30)
	local panelVisible = false

	-- M keybind: toggle panel open/close (admins only)
	local UIS2 = game:GetService("UserInputService")
	UIS2.InputBegan:Connect(function(inp, gp)
		if gp then return end
		if inp.KeyCode ~= Enum.KeyCode.M then return end
		if not ADMIN_NAMES[lp.Name] then return end
		local pg = lp.PlayerGui
		local panel = pg:FindFirstChild("XianAdminPanel", true)
		if not panel then
			buildAdminPanel()
			panel = pg:FindFirstChild("XianAdminPanel", true)
		end
		-- panel is the ScreenGui; the actual draggable frame is inside it
		if panel then
			local sg = panel:IsA("ScreenGui") and panel or panel:FindFirstAncestorWhichIsA("ScreenGui")
			local f  = sg and sg:FindFirstChildWhichIsA("Frame")
			if f then
				panelVisible = not panelVisible
				f.Visible = panelVisible
			end
		end
	end)

	if showRemote then
		showRemote.OnClientEvent:Connect(function()
			buildAdminPanel()
		end)
	end

	if hideRemote then
		hideRemote.OnClientEvent:Connect(function()
			if ADMIN_NAMES[lp.Name] then return end
			local pg = lp.PlayerGui
			local panel = pg:FindFirstChild("XianAdminPanel", true)
			if panel then panel:Destroy() end
		end)
	end

	-- Root admins always get panel immediately
	if ADMIN_NAMES[lp.Name] then
		buildAdminPanel()
		-- Start hidden; press M to open
		local pg = lp.PlayerGui
		task.wait(0.1)
		local adminSg = pg:FindFirstChild("XianAdminPanel")
		if adminSg then
			local f = adminSg:FindFirstChildWhichIsA("Frame")
			if f then f.Visible = false end
		end
		if addLog then addLog("[ADMIN] Panel ready - press [M] to open.") end
	end
end)

-- ── INVENTORY TAB ─────────────────────────────────────────────────────────────
local function buildInventoryTab()
	local p = tabPanels.inventory
	if not p then return end
	local XianQuests = require(game.ReplicatedStorage:WaitForChild("XianQuests",10))
	local NL = string.char(10)

	lbl(p,"INVENTORY",20,C.gold,Enum.Font.GothamBold,Enum.TextXAlignment.Center)
	lbl(p,"Items received from quests and story events. Equip or use them here.",13,C.dim)
	hline(p)

	-- Avatar display row
	local avatarRow=Instance.new("Frame"); avatarRow.Size=UDim2.new(1,0,0,160); avatarRow.BackgroundColor3=Color3.fromRGB(8,6,18); avatarRow.BorderSizePixel=0; corner(avatarRow,10); avatarRow.Parent=p
	-- Left side: player avatar model viewport
	local vp=Instance.new("ViewportFrame"); vp.Size=UDim2.new(0,120,0,140); vp.Position=UDim2.new(0,10,0,10)
	vp.BackgroundColor3=Color3.fromRGB(12,9,22); vp.BorderSizePixel=0; corner(vp,8); vp.Parent=avatarRow
	-- Populate viewport with player character
	local Players = game:GetService("Players")
	task.spawn(function()
		local char = Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()
		if char then
			local clone = char:Clone()
			-- Remove scripts from clone
			if clone then
				for _, s in ipairs(clone:GetDescendants()) do if s:IsA("Script") or s:IsA("LocalScript") then s:Destroy() end end
				local cam=Instance.new("Camera"); cam.CFrame=CFrame.new(Vector3.new(0,3,8),Vector3.new(0,3,0)); vp.CurrentCamera=cam; cam.Parent=vp
				clone.Parent=vp
			end
		end
	end)
	-- Right side: equipped items summary
	local equippedFrame=Instance.new("Frame"); equippedFrame.Size=UDim2.new(1,-140,1,-10); equippedFrame.Position=UDim2.new(0,140,0,5); equippedFrame.BackgroundTransparency=1; equippedFrame.Parent=avatarRow
	local eList=Instance.new("UIListLayout"); eList.Padding=UDim.new(0,4); eList.Parent=equippedFrame
	lbl(equippedFrame,"EQUIPPED",13,C.gold,Enum.Font.GothamBold)
	local eqWeapon = lbl(equippedFrame,"Weapon:  None",12,C.dim)
	local eqArmor  = lbl(equippedFrame,"Armor:   None",12,C.dim)

	hline(p)
	-- Item filter buttons
	local filterRow=Instance.new("Frame"); filterRow.Size=UDim2.new(1,0,0,28); filterRow.BackgroundTransparency=1; filterRow.Parent=p
	local fList=Instance.new("UIListLayout"); fList.FillDirection=Enum.FillDirection.Horizontal; fList.Padding=UDim.new(0,4); fList.Parent=filterRow
	local filters = {"ALL","PILLS","MANUALS","WEAPONS","CONSUMABLES","SPECIAL"}
	local activeFilter = "ALL"
	local filterBtns = {}
	for _, f in ipairs(filters) do
		local fb=btn(filterRow,f,Color3.fromRGB(14,10,28),C.dim,10)
		fb.Size=UDim2.new(0,70,1,0)
		fb.MouseButton1Click:Connect(function()
			activeFilter = f
			for _, b in pairs(filterBtns) do b.BackgroundColor3=Color3.fromRGB(14,10,28); b.TextColor3=C.dim end
			fb.BackgroundColor3=C.accent; fb.TextColor3=Color3.new(1,1,1)
		end)
		filterBtns[f] = fb
	end
	filterBtns["ALL"].BackgroundColor3=C.accent; filterBtns["ALL"].TextColor3=Color3.new(1,1,1)

	-- Item grid
	local itemGrid=Instance.new("Frame"); itemGrid.Size=UDim2.new(1,0,0,0); itemGrid.AutomaticSize=Enum.AutomaticSize.Y; itemGrid.BackgroundTransparency=1; itemGrid.Parent=p
	local gridLayout=Instance.new("UIGridLayout"); gridLayout.CellSize=UDim2.new(0,80,0,90); gridLayout.CellPadding=UDim2.new(0,8,0,8); gridLayout.Parent=itemGrid
	local noItemsLbl=lbl(p,"Your inventory is empty. Complete quests and story events to earn items.",13,C.dim)
	noItemsLbl.TextWrapped=true; noItemsLbl.Size=UDim2.new(1,0,0,40)

	local RARITY_COLORS={Common=Color3.fromRGB(180,180,180),Uncommon=Color3.fromRGB(80,200,80),Rare=Color3.fromRGB(60,120,255),Epic=Color3.fromRGB(160,60,220),Legendary=Color3.fromRGB(255,180,20),Mythic=Color3.fromRGB(255,80,80)}

	local function refreshInventory()
		for _, c in ipairs(itemGrid:GetChildren()) do if c~=gridLayout then c:Destroy() end end
		local inv = G.inventory or {}
		local shown = 0
		for i, item in ipairs(inv) do
			local typeMatch = activeFilter=="ALL" or item.type:upper() == activeFilter
			if typeMatch then
				shown = shown + 1
				local rc = RARITY_COLORS[item.rarity] or Color3.fromRGB(180,180,180)
				local slot=Instance.new("TextButton"); slot.Size=UDim2.new(0,80,0,90); slot.BackgroundColor3=Color3.fromRGB(10,8,22); slot.AutoButtonColor=false; slot.Text=""; slot.BorderSizePixel=0; corner(slot,8); stroke(slot,rc,1.5); slot.Parent=itemGrid
				local icon=Instance.new("TextLabel"); icon.BackgroundTransparency=1; icon.Size=UDim2.new(1,0,0,40); icon.TextSize=28; icon.Font=Enum.Font.GothamBold; icon.TextColor3=rc; icon.TextXAlignment=Enum.TextXAlignment.Center
				local typeIcon = item.type=="pill" and "💊" or item.type=="weapon" and "⚔️" or item.type=="manual" and "📜" or item.type=="special" and "✦" or "◈"
				icon.Text=typeIcon; icon.Parent=slot
				local name=Instance.new("TextLabel"); name.BackgroundTransparency=1; name.Size=UDim2.new(1,0,0,28); name.Position=UDim2.new(0,0,0,40); name.TextSize=9; name.Font=Enum.Font.GothamBold; name.TextColor3=C.text; name.TextXAlignment=Enum.TextXAlignment.Center; name.TextWrapped=true; name.Text=item.name; name.Parent=slot
				local rlab=Instance.new("TextLabel"); rlab.BackgroundTransparency=1; rlab.Size=UDim2.new(1,0,0,14); rlab.Position=UDim2.new(0,0,0,72); rlab.TextSize=8; rlab.Font=Enum.Font.GothamBold; rlab.TextColor3=rc; rlab.TextXAlignment=Enum.TextXAlignment.Center; rlab.Text=item.rarity; rlab.Parent=slot
				if item.equipped then stroke(slot,C.gold,2) end
				-- Use/Equip on click
				slot.MouseButton1Click:Connect(function()
					if item.type=="pill" or item.type=="consumable" or item.type=="special" then
						-- Use the item
						if item.data and item.data.qiMultBonus and item.data.qiMultBonus > 0 then
							local dur = item.data.duration or 900
							if not G.activeBoosts then G.activeBoosts={} end
							table.insert(G.activeBoosts,{id=item.id,name=item.name,qiMultBonus=item.data.qiMultBonus,endsAt=tick()+dur,desc=item.desc})
							addLog("Used "..item.name.." — +"..item.data.qiMultBonus.."x Qi for "..math.floor(dur/60).." min")
							table.remove(inv,i)
							G.inventory = inv
						end
						if item.data and item.data.permQiBonus then G.qiMultFromIncome=(G.qiMultFromIncome or 0)+item.data.permQiBonus; recalcMult(); addLog("Manual learned: +"..(item.data.permQiBonus*100).."% Qi permanent"); table.remove(inv,i); G.inventory=inv end
						if item.data and item.data.permHpBonus then G.constitutionHpMult=(G.constitutionHpMult or 1)*(1+item.data.permHpBonus); recalcHp(); addLog("Vitality Root consumed: +"..(item.data.permHpBonus*100).."% HP permanent"); table.remove(inv,i); G.inventory=inv end
						if item.data and item.data.permAtkBonus then G.atkMult=(G.atkMult or 1)*(1+item.data.permAtkBonus); recalcMult(); addLog("Strength Fruit consumed: +"..(item.data.permAtkBonus*100).."% ATK permanent"); table.remove(inv,i); G.inventory=inv end
						if item.data and item.data.permElBonus then G.artifactMultBonus=(G.artifactMultBonus or 0)+item.data.permElBonus; recalcMult(); addLog("Element Crystal consumed: +"..(item.data.permElBonus*100).."% Element ATK permanent"); table.remove(inv,i); G.inventory=inv end
					elseif item.type=="weapon" then
						-- Equip weapon
						for _, it in ipairs(inv) do if it.type=="weapon" then it.equipped=false end end
						item.equipped=not item.equipped
						if item.equipped then G.weapon={id=item.id,name=item.name,type=item.data and item.data.weaponType or "Sword",atkMult=item.data and item.data.atkMult or 1}; addLog("Equipped: "..item.name) end
						recalcMult()
					end
					pcall(saveG)
					refreshInventory()
				end)
			end
		end
		noItemsLbl.Visible = shown == 0
		-- Update equipped display
		local eq = G.weapon
		eqWeapon.Text = "Weapon:  "..(eq and eq.name or "None")
		eqWeapon.TextColor3 = eq and C.gold or C.dim
	end

	-- Refresh when visible (throttled to 2x/sec)
	local _lastInvRefresh = 0
	RunService.Heartbeat:Connect(function()
		if tabPanels.inventory and tabPanels.inventory.Visible then
			local now = tick()
			if now - _lastInvRefresh >= 0.5 then
				_lastInvRefresh = now
				refreshInventory()
			end
		end
	end)
	refreshInventory()
end
task.spawn(buildInventoryTab)

-- ── STORY FLOW TAB — tree graph visual matching the template image ────────────
-- ── STORY FLOW TAB — complete 144-step tree graph ─────────────────────────
local function buildStoryFlowTab()
	local p = tabPanels.storyflow
	if not p then return end
	lbl(p,"Story Flow",18,C.gold,Enum.Font.GothamBold)
	lbl(p,"Every story node and branch. ??? until you reach it. Resets on Reincarnation.",11,C.dim)
	hline(p)

	-- Load story steps from EVERY XianStory* module (XianStory, XianStory2, XianStory3, ...)
	game.ReplicatedStorage:WaitForChild("XianStory",10)
	local S = {}
	for _, m in ipairs(game.ReplicatedStorage:GetChildren()) do
		if m:IsA("ModuleScript") and m.Name:match("^XianStory%d*$") then
			local ok, mod = pcall(require, m)
			if ok and type(mod)=="table" and type(mod.STEPS)=="table" then
				for id, s in pairs(mod.STEPS) do if type(s)=="table" then S[id]=s end end
			end
		end
	end

	-- ── Manual act/column/row layout for all 144 steps ────────────────────
	-- Format: [id] = {col, row, act}
	-- col = horizontal position (0-based), row = vertical lane (0-based)
	-- This covers the full narrative tree
	-- Bridge the new "Archives Beyond" arc into the flow graph so the edge from the
	-- existing hubs is drawn (idempotent; shares the same step tables as the engine).
	do
		local function fb(hostId, target, choice)
			local h=S[hostId]; if not h then return end
			h.choices = h.choices or {}
			for _,c in ipairs(h.choices) do if c.leadsTo==target then return end end
			table.insert(h.choices, choice)
		end
		local ab={title="Set out for the Archives Beyond", desc="Seek the Second Archive in the south.", leadsTo="a16_entry", flag="began_archives_beyond", major=true}
		fb("ongoing_cultivation","a16_entry",ab); fb("second_archive_begins","a16_entry",ab); fb("the_world_rebuilt","a16_entry",ab)
		local rd={title="Take the long road to the Throne", desc="Through Stonegate and the river-villages.", leadsTo="road_day1", flag="took_companion_road", major=true}
		fb("throne_road_decision","road_day1",rd); fb("crossroads_meeting","road_day1",rd)
	end

	local LAYOUT = {
		-- ACT I (col 0-2)
		pregame={col=0,row=3,act=1},loading_screen={col=1,row=3,act=1},sucked_in={col=2,row=3,act=1},
		meet_xian={col=3,row=3,act=1},xian_path_reveal={col=4,row=3,act=1},enter_world={col=5,row=3,act=1},
		-- ACT II PATHS (col 6-9, rows spread wide)
		-- Outskirts path
		outskirts_wander={col=6,row=0,act=2},outskirts_encounter={col=7,row=0,act=2},
		outskirts_hunter={col=8,row=0,act=2},outskirts_underground={col=8,row=1,act=2},
		outskirts_hunt={col=6,row=2,act=2},beast_spring={col=7,row=1,act=2},
		sage_encounter={col=7,row=2,act=2},purify_body={col=8,row=2,act=2},
		-- Ironveil path
		ironveil_arrive={col=6,row=3,act=2},ironveil_elder={col=7,row=3,act=2},
		shaft_descent={col=8,row=3,act=2},
		-- Temple path
		temple_arrive={col=6,row=4,act=2},temple_test={col=7,row=4,act=2},
		-- Ravine path
		ravine_arrive={col=6,row=5,act=2},ravine_shadow_deal={col=7,row=5,act=2},
		-- Merchant road
		merchant_road={col=6,row=6,act=2},merchant_road_encounter={col=7,row=6,act=2},
		merchant_road_resolution={col=8,row=6,act=2},
		-- Sect war
		sect_war_path={col=6,row=7,act=2},sect_war_choice={col=7,row=7,act=2},
		sect_war_senior={col=8,row=7,act=2},
		-- Ruins scholar
		ruins_scholar_path={col=6,row=8,act=2},ruins_scholar_dialogue={col=7,row=8,act=2},
		ruins_scholar_result={col=8,row=8,act=2},physique_all_element={col=9,row=8,act=2},
		-- Cursed village
		cursed_village_path={col=6,row=9,act=2},cursed_village_investigation={col=7,row=9,act=2},
		cursed_village_resolution={col=8,row=9,act=2},
		-- Peak ascetic
		peak_ascetic_path={col=6,row=10,act=2},peak_ascetic_dialogue={col=7,row=10,act=2},
		peak_ascetic_gift={col=8,row=10,act=2},
		-- Demon market
		demon_market_path={col=6,row=11,act=2},demon_market_interaction={col=7,row=11,act=2},
		demon_market_result={col=8,row=11,act=2},physique_demon_core={col=9,row=11,act=2},
		-- Falling city
		falling_city_path={col=6,row=12,act=2},falling_city_action={col=7,row=12,act=2},
		falling_city_resolution={col=8,row=12,act=2},physique_scorched={col=9,row=12,act=2},
		-- Clan special paths
		clan_divine_call={col=6,row=13,act=2},clan_divine_1={col=7,row=13,act=2},
		clan_legendary_sword={col=6,row=14,act=2},clan_mythic_dragon={col=6,row=15,act=2},
		clan_transcendent_echo={col=6,row=16,act=2},
		-- Caravan life
		caravan_life={col=6,row=17,act=2},
		-- ACT III CONVERGENCE (col 10-13)
		crossroads={col=10,row=6,act=3},crossroads_investigation={col=11,row=5,act=3},
		crossroads_heir_revelation={col=12,row=5,act=3},crossroads_the_night={col=11,row=7,act=3},
		crossroads_morning_decision={col=12,row=7,act=3},crossroads_meeting={col=13,row=6,act=3},
		crossroads_meeting_good={col=13,row=5,act=3},crossroads_meeting_evil={col=13,row=7,act=3},
		-- ACT IV – THE ROAD (col 14)
		throne_road_decision={col=14,row=6,act=4},throne_road_alliance={col=15,row=5,act=4},
		throne_road_solo={col=15,row=7,act=4},throne_road_neutral={col=15,row=6,act=4},
		-- Clan paths from road
		clan_legacy={col=14,row=4,act=4},seven_converge={col=14,row=8,act=4},
		-- ACT V – THE GATE (col 16-17)
		throne_approach={col=16,row=6,act=5},throne_gate={col=17,row=6,act=5},
		throne_gate_vision={col=18,row=6,act=5},
		-- ACT VI – THE INTERIOR (col 19-22)
		throne_interior={col=19,row=6,act=6},warden_speaks={col=20,row=6,act=6},
		warden_questions={col=21,row=6,act=6},throne_revelation={col=22,row=6,act=6},
		throne_deliberation={col=23,row=6,act=6},throne_repair_path={col=24,row=5,act=6},
		throne_council_path={col=24,row=7,act=6},
		-- Realm gate branches
		realm_gate_abyss_commune={col=21,row=4,act=6},realm_gate_abyss_commune_2={col=22,row=4,act=6},
		-- Warden secret branches
		warden_last_secret={col=21,row=8,act=6},warden_last_secret_2={col=22,row=8,act=6},
		-- Seven path arcs
		path_repair_first={col=23,row=4,act=6},seven_training_arc={col=24,row=4,act=6},
		-- ACT VII – THE CHOICE (col 25-27)
		throne_paths_open={col=25,row=6,act=7},final_approach={col=25,row=5,act=7},
		final_karma_split={col=26,row=6,act=7},
		path_claim={col=27,row=3,act=7},path_delegation_monk={col=27,row=4,act=7},
		path_repair_path={col=27,row=5,act=7},path_council_option={col=27,row=7,act=7},
		path_outside_attempt={col=27,row=8,act=7},path_temp_holder={col=27,row=6,act=7},
		path_world_outside={col=28,row=6,act=7},
		-- ACT VIII – KARMA BRANCHES (col 29-31)
		world_aftermath_1={col=28,row=4,act=8},world_aftermath_2={col=29,row=4,act=8},
		world_crisis_1={col=30,row=4,act=8},world_crisis_response={col=31,row=4,act=8},
		karma_good_formation={col=28,row=3,act=8},karma_neutral_formation={col=28,row=6,act=8},
		karma_evil_formation={col=28,row=9,act=8},
		good_choice_point={col=29,row=3,act=8},good_cost_arrives={col=30,row=3,act=8},
		neutral_long_work={col=29,row=6,act=8},
		evil_formation_response={col=29,row=9,act=8},
		good_opens={col=31,row=3,act=8},neutral_opens={col=31,row=6,act=8},
		evil_crossroads={col=31,row=9,act=8},
		-- ACT IX–XII – CONTINUATION (col 32-38)
		evil_formation_crisis={col=32,row=9,act=9},seventh_cultivator={col=32,row=8,act=9},
		seventh_recruitment={col=33,row=7,act=9},council_formation={col=34,row=6,act=10},
		abyss_signal={col=35,row=6,act=10},realm_gate_abyss_commune_3={col=36,row=6,act=10},
		warden_last_secret_3={col=37,row=6,act=11},eighth_search={col=37,row=5,act=11},
		eighth_found={col=38,row=5,act=11},formation_complete={col=39,row=6,act=12},
		world_after={col=40,row=6,act=12},epilogue={col=41,row=6,act=12},
	}
	-- Add XianStory2 nodes (Acts 9-20) to LAYOUT dynamically
	local XS2_LAYOUT = {
		-- Act 9: Eastern Territories
		eastern_investigation={col=42,row=6,act=9},eastern_night_camp={col=43,row=5,act=9},
		eastern_shan_secret={col=44,row=4,act=9},eastern_riv_origin={col=44,row=6,act=9},
		eastern_timing_connection={col=45,row=6,act=9},eastern_warden_omission={col=46,row=6,act=9},
		eastern_warden_justification={col=47,row=6,act=9},eastern_pre_collapse_clue={col=45,row=4,act=9},
		eastern_riv_confession={col=45,row=7,act=9},eastern_valley_explore={col=43,row=7,act=9},
		eastern_ruins_deeper={col=44,row=8,act=9},eastern_group_chamber={col=45,row=8,act=9},
		shan_recognition={col=46,row=7,act=9},riv_stone_message={col=46,row=9,act=9},
		bai_feng_revelation={col=47,row=8,act=9},eastern_sect_origin={col=48,row=8,act=9},
		warden_origin_confirmation={col=48,row=6,act=9},eastern_door_response={col=49,row=6,act=9},
		eastern_departure={col=43,row=9,act=9},eastern_monk_examine={col=43,row=3,act=9},
		-- Act 10: First Archive
		archive_case_of_mistaken={col=50,row=5,act=10},archive_entrance={col=50,row=6,act=10},
		archivist_origin={col=51,row=5,act=10},archivist_wellbeing={col=52,row=4,act=10},
		archivist_ninth={col=51,row=7,act=10},archivist_collapse={col=51,row=8,act=10},
		archivist_separation_device={col=52,row=8,act=10},archivist_location={col=53,row=8,act=10},
		archive_extended_stay={col=52,row=6,act=10},archivist_unified_detail={col=53,row=5,act=10},
		archivist_architects_personal={col=53,row=6,act=10},archive_the_farmer={col=54,row=6,act=10},
		archive_preparation={col=54,row=7,act=10},archivist_fate={col=55,row=7,act=10},
		archive_crisis_decision={col=52,row=7,act=10},archivist_request={col=51,row=6,act=10},
		archivist_reason={col=51,row=9,act=10},archivist_worth={col=52,row=9,act=10},
		archivist_risks={col=52,row=10,act=10},
		-- Act 11: Northern Depths
		northern_journey_begins={col=55,row=6,act=11},northern_distortion_camp={col=56,row=5,act=11},
		northern_warden_contact={col=56,row=7,act=11},northern_arrival={col=57,row=6,act=11},
		northern_level_one={col=58,row=6,act=11},northern_camp_notes={col=59,row=5,act=11},
		northern_camp_investigation={col=59,row=7,act=11},northern_threat_response={col=60,row=6,act=11},
		northern_level_two={col=60,row=7,act=11},northern_amplification={col=61,row=6,act=11},
		northern_level_three_entrance={col=61,row=7,act=11},northern_shuren_dialogue={col=62,row=6,act=11},
		northern_shuren_counter={col=63,row=5,act=11},northern_shuren_alternative={col=63,row=7,act=11},
		northern_standoff={col=62,row=8,act=11},northern_resolution={col=64,row=6,act=11},
		mechanism_chamber={col=65,row=6,act=11},mechanism_last_moment={col=66,row=5,act=11},
		mechanism_deactivation={col=66,row=6,act=11},
		-- Act 12: The Ninth Thread
		ninth_thread_activation={col=67,row=6,act=12},unified_field_moment={col=68,row=6,act=12},
		after_the_ninth={col=69,row=6,act=12},shuren_after={col=69,row=7,act=12},
		-- Acts 13-15: Return and World Response
		return_to_world={col=70,row=6,act=13},warden_seventeen={col=71,row=5,act=13},
		world_changes_report={col=71,row=7,act=13},the_world_rebuilt={col=72,row=6,act=13},
		new_arrivals={col=73,row=6,act=13},arrival_sect_master={col=74,row=4,act=13},
		arrival_hybrid={col=74,row=5,act=13},arrival_scholar={col=74,row=7,act=13},
		arrival_shuren_companion={col=74,row=8,act=13},
		hostile_sect_response={col=73,row=8,act=14},ironwood_invited={col=74,row=9,act=14},
		wei_lan_advice={col=74,row=10,act=14},
		-- Acts 15-20: The Other Archives
		architects_remaining_work={col=73,row=4,act=15},second_archive_preview={col=74,row=3,act=15},
		second_archive_begins={col=75,row=4,act=15},third_archive_mystery={col=73,row=3,act=15},
		ongoing_cultivation={col=76,row=6,act=15},
		ongoing_cultivation={col=76,row=6,act=15},
		-- ACT 4: THE ROAD (XianStory2 nodes)
		road_day1={col=14,row=9,act=4},road_camp1={col=15,row=9,act=4},
		road_town_arrive={col=16,row=10,act=4},
		-- STONEGATE HUB (Act 4)
		stonegate_hub={col=17,row=10,act=4},stonegate_library={col=18,row=8,act=4},
		stonegate_library_theory={col=19,row=8,act=4},stonegate_library_mountain={col=19,row=9,act=4},
		stonegate_market={col=18,row=10,act=4},stonegate_dao_merchant={col=19,row=10,act=4},
		stonegate_dao_theory={col=20,row=10,act=4},stonegate_dao_guide={col=21,row=10,act=4},
		stonegate_dao_witnesses={col=20,row=11,act=4},stonegate_supply_shop={col=18,row=11,act=4},
		stonegate_supply_lone_return={col=19,row=11,act=4},
		stonegate_sect_outpost={col=18,row=12,act=4},stonegate_outpost_notice={col=19,row=12,act=4},
		stonegate_innkeeper={col=18,row=13,act=4},stonegate_innkeeper_theory={col=19,row=13,act=4},
		stonegate_innkeeper_jian_reason={col=20,row=13,act=4},stonegate_innkeeper_returned={col=19,row=14,act=4},
		stonegate_innkeeper_knows={col=19,row=15,act=4},
		stonegate_departure={col=22,row=10,act=4},stonegate_departure_baifeng={col=23,row=10,act=4},
		-- ACT 5: EASTERN ROAD (XianStory2)
		eastern_road_day1={col=16,row=16,act=5},eastern_road_day1_baifeng={col=17,row=16,act=5},
		eastern_road_village={col=18,row=16,act=5},
		village_hall={col=19,row=16,act=5},village_plots={col=19,row=17,act=5},
		village_tracks={col=19,row=18,act=5},
		eastern_road_day2={col=20,row=16,act=5},formation_perimeter={col=21,row=16,act=5},
		-- ACT 8: MORTAL WORLD CHANGES (XianStory2)
		mortal_world_ripple={col=32,row=10,act=8},mortal_world_formation_defense={col=33,row=10,act=8},
		mortal_world_bai_sect={col=33,row=11,act=8},mortal_world_bai_sect_stop={col=34,row=11,act=8},
		mortal_world_decision={col=34,row=10,act=8},mortal_world_xu_reason={col=35,row=10,act=8},
	}
	for id, pos in pairs(XS2_LAYOUT) do LAYOUT[id] = pos end

	-- ── Auto-layout: any node that carries an `act` field but has no manual LAYOUT
	--    entry (new content modules) is placed into a clean per-act column band. ──
	do
		local baseCol = 0
		for _, pos in pairs(LAYOUT) do if pos.col > baseCol then baseCol = pos.col end end
		baseCol = baseCol + 4
		local byAct = {}
		for id, step in pairs(S) do
			if not LAYOUT[id] and type(step.act)=="number" then
				byAct[step.act] = byAct[step.act] or {}
				table.insert(byAct[step.act], id)
			end
		end
		local acts = {}
		for a in pairs(byAct) do table.insert(acts, a) end
		table.sort(acts)
		local colCursor = baseCol
		for _, a in ipairs(acts) do
			local ids = byAct[a]
			table.sort(ids, function(x,y)
				local sx=S[x].seq or 0; local sy=S[y].seq or 0
				if sx~=sy then return sx<sy end
				return x<y
			end)
			local maxSeq, autoSeq, laneCursor = 0, 0, 0
			for _, id in ipairs(ids) do
				local step = S[id]
				local seq, lane = step.seq, step.lane
				if type(seq)~="number" then seq = autoSeq; autoSeq = autoSeq + 1 end
				if type(lane)~="number" then lane = laneCursor; laneCursor = (laneCursor+1)%6 end
				if seq > maxSeq then maxSeq = seq end
				LAYOUT[id] = {col = colCursor + seq, row = lane, act = a}
			end
			colCursor = colCursor + maxSeq + 3
		end
	end

	-- Act colour palette
	-- Act colour palette — bright, fits dark GUI
	local ACT_COLORS = {
		[1]=Color3.fromRGB(100,180,255), -- bright sky blue
		[2]=Color3.fromRGB(80,220,150),  -- bright mint
		[3]=Color3.fromRGB(255,220,80),  -- bright gold
		[4]=Color3.fromRGB(255,160,60),  -- bright orange
		[5]=Color3.fromRGB(255,90,90),   -- bright red
		[6]=Color3.fromRGB(200,100,255), -- bright purple
		[7]=Color3.fromRGB(255,200,60),  -- bright amber
		[8]=Color3.fromRGB(60,220,220),  -- bright cyan
		[9]=Color3.fromRGB(255,120,120), -- bright coral
		[10]=Color3.fromRGB(120,200,255),-- bright azure
		[11]=Color3.fromRGB(220,160,255),-- bright lavender
		[12]=Color3.fromRGB(255,240,100),-- bright yellow
		[13]=Color3.fromRGB(100,255,180),-- bright seafoam
		[14]=Color3.fromRGB(255,180,100),-- bright peach
		[15]=Color3.fromRGB(180,255,120),-- bright lime
	}
	-- Extend act colours for acts beyond 15 (new content) via a bright hue rotation
	for a=16,40 do
		if not ACT_COLORS[a] then ACT_COLORS[a]=Color3.fromHSV((a*0.137)%1,0.55,1) end
	end

	-- Node dimensions and spacing
	local NW,NH = 100,30
	local COL_W,ROW_H = 120,46
	local PAD_X,PAD_Y = 16,16

	-- Compute canvas size
	local maxCol,maxRow = 0,0
	for _,pos in pairs(LAYOUT) do
		if pos.col>maxCol then maxCol=pos.col end
		if pos.row>maxRow then maxRow=pos.row end
	end
	local canvasW = PAD_X*2 + (maxCol+1)*COL_W
	local canvasH = PAD_Y*2 + (maxRow+1)*ROW_H

	-- Scrollable canvas
	local canvas=Instance.new("ScrollingFrame")
	canvas.Size=UDim2.new(1,0,1,-70); canvas.CanvasSize=UDim2.new(0,canvasW,0,canvasH)
	canvas.BackgroundColor3=Color3.fromRGB(5,4,11); canvas.BorderSizePixel=0
	canvas.ScrollBarThickness=5; canvas.ScrollingDirection=Enum.ScrollingDirection.XY
	corner(canvas,8); canvas.Parent=p

	-- Detail / recap modal (shown when a reached node or choice pip is clicked)
	local screenGui = p:FindFirstAncestorWhichIsA("ScreenGui")
	local detail=Instance.new("Frame"); detail.Name="FlowDetail"
	detail.Size=UDim2.new(0,440,0,240); detail.Position=UDim2.new(0.5,-220,0.5,-120)
	detail.BackgroundColor3=Color3.fromRGB(17,13,30); detail.BorderSizePixel=0
	detail.Visible=false; detail.ZIndex=200; corner(detail,10); stroke(detail,C.gold,1.8); detail.Parent=screenGui or p
	local dPad=Instance.new("UIPadding"); dPad.PaddingTop=UDim.new(0,8); dPad.PaddingBottom=UDim.new(0,8); dPad.PaddingLeft=UDim.new(0,10); dPad.PaddingRight=UDim.new(0,10); dPad.Parent=detail
	local dClose=Instance.new("TextButton"); dClose.Size=UDim2.new(0,22,0,22); dClose.Position=UDim2.new(1,-24,0,2)
	dClose.BackgroundColor3=Color3.fromRGB(70,44,44); dClose.Text="X"; dClose.TextColor3=Color3.new(1,1,1)
	dClose.Font=Enum.Font.GothamBold; dClose.TextSize=12; dClose.ZIndex=203; dClose.BorderSizePixel=0; corner(dClose,6); dClose.Parent=detail
	dClose.MouseButton1Click:Connect(function() detail.Visible=false end)
	local dScroll=Instance.new("ScrollingFrame"); dScroll.Size=UDim2.new(1,0,1,0); dScroll.BackgroundTransparency=1
	dScroll.BorderSizePixel=0; dScroll.ScrollBarThickness=4; dScroll.CanvasSize=UDim2.new(0,0,0,0)
	dScroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; dScroll.ZIndex=200; dScroll.Parent=detail
	local dListL=Instance.new("UIListLayout"); dListL.Padding=UDim.new(0,4); dListL.SortOrder=Enum.SortOrder.LayoutOrder; dListL.Parent=dScroll
	local function dLine(txt,size,col,font)
		local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.Size=UDim2.new(1,-26,0,0); l.AutomaticSize=Enum.AutomaticSize.Y
		l.Font=font or Enum.Font.Gotham; l.TextSize=size or 13; l.TextColor3=col or C.text
		l.TextXAlignment=Enum.TextXAlignment.Left; l.TextWrapped=true; l.ZIndex=201; l.Text=txt; l.Parent=dScroll; return l
	end
	local function showDetail(id)
		for _,c in ipairs(dScroll:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
		local step=S[id]
		local actN=(LAYOUT[id] and LAYOUT[id].act) or (step and step.act)
		local ac=ACT_COLORS[actN] or C.gold
		dLine((step and (step.branchName or step.title)) or id:gsub("_"," "), 17, ac, Enum.Font.GothamBold)
		local locTxt=(step and step.location and step.location~="" and step.location~="void") and ("   |   "..step.location:gsub("_"," "):upper()) or ""
		dLine((actN and ("ACT "..actN) or "STORY")..locTxt, 11, C.dim, Enum.Font.GothamBold)
		if step and (step.branchDesc or step.desc) then dLine(step.branchDesc or step.desc, 13, Color3.fromRGB(216,206,186)) end
		if step and step.isHub then dLine("Returnable area - you can linger here and come back until you choose to leave.", 12, Color3.fromRGB(120,225,160)) end
		local rec = G.storyFlow and G.storyFlow.choices and G.storyFlow.choices[id]
		if rec then
			dLine("-- What you did here --", 12, C.gold, Enum.Font.GothamBold)
			if rec.npc and rec.npc~="" then
				dLine("You spoke with "..rec.npc..". You said:", 12, Color3.fromRGB(150,200,255), Enum.Font.GothamBold)
			else
				dLine("You chose:", 12, Color3.fromRGB(150,200,255), Enum.Font.GothamBold)
			end
			dLine('"'..(rec.title or "")..'"', 13, Color3.fromRGB(236,226,255), Enum.Font.GothamMedium)
			if rec.recap and rec.recap~="" then dLine(rec.recap, 12, Color3.fromRGB(206,197,177)) end
			if rec.leadsTo and S[rec.leadsTo] then dLine("Led to:  "..((S[rec.leadsTo].branchName or S[rec.leadsTo].title) or rec.leadsTo), 12, Color3.fromRGB(120,225,160), Enum.Font.GothamBold) end
			if rec.karma and rec.karma~=0 then dLine((rec.karma>0 and "+" or "")..rec.karma.." Karma", 11, rec.karma>0 and Color3.fromRGB(120,225,160) or Color3.fromRGB(230,110,110), Enum.Font.GothamBold) end
			if rec.lockedOut and #rec.lockedOut>0 then dLine("This locked you out of:  "..table.concat(rec.lockedOut, "   |   "), 12, Color3.fromRGB(236,132,132)) end
		elseif step and step.choices and #step.choices>0 then
			dLine("-- Choices here --", 12, C.gold, Enum.Font.GothamBold)
			for _, ch in ipairs(step.choices) do
				local tgt=(ch.leadsTo and S[ch.leadsTo] and (S[ch.leadsTo].branchName or S[ch.leadsTo].title)) or ch.leadsTo or "?"
				dLine("?  "..ch.title.."    >  "..tgt, 12, Color3.fromRGB(210,200,235))
			end
		elseif step and step.logText and step.logText~="" then
			dLine(step.logText, 12, Color3.fromRGB(206,197,177))
		end
		detail.Visible=true
	end

	-- Helper: node pixel position
	local function nodeXY(col,row)
		return PAD_X+col*COL_W, PAD_Y+row*ROW_H
	end

	-- Build edge list from actual STEPS data
	local drawn = {}  -- avoid duplicate edges
	local function drawEdge(fromId, toId, col)
		local key = fromId.."->"..toId
		if drawn[key] then return end
		drawn[key]=true
		local fa=LAYOUT[fromId]; local fb=LAYOUT[toId]
		if not fa or not fb then return end
		local ax=PAD_X+fa.col*COL_W+NW/2; local ay=PAD_Y+fa.row*ROW_H+NH/2
		local bx=PAD_X+fb.col*COL_W; local by=PAD_Y+fb.row*ROW_H+NH/2
		col=col or Color3.fromRGB(70,60,100)
		-- Horizontal then vertical connector (L-shape)
		local midX = (ax+bx)/2
		local h1=Instance.new("Frame"); h1.BackgroundColor3=col; h1.BorderSizePixel=0; h1.ZIndex=1
		h1.Position=UDim2.new(0,math.min(ax,midX),0,ay-1); h1.Size=UDim2.new(0,math.max(1,math.abs(midX-ax)),0,2); h1.Parent=canvas
		if math.abs(ay-by)>2 then
			local v=Instance.new("Frame"); v.BackgroundColor3=col; v.BorderSizePixel=0; v.ZIndex=1
			v.Position=UDim2.new(0,midX-1,0,math.min(ay,by)); v.Size=UDim2.new(0,2,0,math.abs(by-ay)); v.Parent=canvas
		end
		local h2=Instance.new("Frame"); h2.BackgroundColor3=col; h2.BorderSizePixel=0; h2.ZIndex=1
		h2.Position=UDim2.new(0,math.min(midX,bx),0,by-1); h2.Size=UDim2.new(0,math.max(1,math.abs(bx-midX)),0,2); h2.Parent=canvas
	end

	-- Draw all edges from STEPS data
	for id, step in pairs(S) do
		if LAYOUT[id] then
			local actCol = ACT_COLORS[LAYOUT[id].act] or Color3.fromRGB(70,60,100)
			local edgeCol = actCol:Lerp(Color3.new(0,0,0),0.4)
			if step.nextStep and LAYOUT[step.nextStep] then drawEdge(id,step.nextStep,edgeCol) end
			for _, ch in ipairs(step.choices or {}) do
				if ch.leadsTo and LAYOUT[ch.leadsTo] then drawEdge(id,ch.leadsTo,edgeCol) end
			end
		end
	end

	-- Act column headers
	local actNames = {[1]="Act I",[2]="Act II",[3]="Act III",[4]="Act IV",
		[5]="Act V",[6]="Act VI",[7]="Act VII",[8]="Act VIII",
		[9]="Act IX",[10]="Act X",[11]="Act XI",[12]="Act XII",
		[13]="Act XIII",[14]="Act XIV",[15]="Act XV",[16]="Act XVI",
		[17]="Act XVII",[18]="Act XVIII",[19]="Act XIX",[20]="Act XX",
		[21]="Act XXI",[22]="Act XXII",[23]="Act XXIII",[24]="Act XXIV"}
	local actCols = {}  -- act -> min col for header placement
	for _,pos in pairs(LAYOUT) do
		local a=pos.act
		if not actCols[a] or pos.col<actCols[a] then actCols[a]=pos.col end
	end
	for act,minCol in pairs(actCols) do
		local ac=ACT_COLORS[act] or C.gold
		local hx=PAD_X+minCol*COL_W
		local hl=Instance.new("TextLabel"); hl.BackgroundTransparency=1; hl.ZIndex=3
		hl.Position=UDim2.new(0,hx,0,0); hl.Size=UDim2.new(0,NW*2,0,14)
		hl.Font=Enum.Font.GothamBold; hl.TextSize=9; hl.TextColor3=ac
		hl.TextXAlignment=Enum.TextXAlignment.Left; hl.Text=(actNames[act] or "Act "..act):upper()
		hl.Parent=canvas
	end

	-- Draw all nodes
	local SHORT_LABELS = {
		pregame="Ordinary Day",loading_screen="Game Installs",sucked_in="Pulled In",
		meet_xian="Xian Speaks",xian_path_reveal="Your Nature",enter_world="Enter World",
		outskirts_wander="Outskirts",outskirts_encounter="Encounter",outskirts_hunter="The Hunter",
		outskirts_underground="Underground",outskirts_hunt="The Hunt",beast_spring="Spirit Spring",
		sage_encounter="Sage",purify_body="Purification",ironveil_arrive="Ironveil",
		ironveil_elder="The Elder",shaft_descent="The Shaft",temple_arrive="Temple",
		temple_test="The Test",ravine_arrive="Ravine",ravine_shadow_deal="Shadow Deal",
		merchant_road="Merchant Road",merchant_road_encounter="Ambush",merchant_road_resolution="Aftermath",
		sect_war_path="Sect War",sect_war_choice="War's End",sect_war_senior="Siyan",
		ruins_scholar_path="Ruins",ruins_scholar_dialogue="Scholar Test",ruins_scholar_result="Library",
		physique_all_element="All-Element",cursed_village_path="Cursed Village",
		cursed_village_investigation="Spirit",cursed_village_resolution="Village After",
		peak_ascetic_path="The Peak",peak_ascetic_dialogue="Fifty Years",peak_ascetic_gift="Technique",
		demon_market_path="Demon Market",demon_market_interaction="The Wares",demon_market_result="Exit",
		physique_demon_core="Demon Core",falling_city_path="Falling City",falling_city_action="The Core",
		falling_city_resolution="City Saved",physique_scorched="Scorched",
		clan_divine_call="Divine Call",clan_divine_1="Divine Path",clan_legendary_sword="Legend Sword",
		clan_mythic_dragon="Mythic Dragon",clan_transcendent_echo="Trans. Echo",caravan_life="Caravan",
		crossroads="Crossroads",crossroads_investigation="Waystone",crossroads_heir_revelation="Heir Secret",
		crossroads_the_night="The Night",crossroads_morning_decision="Dawn",crossroads_meeting="Three Paths",
		crossroads_meeting_good="Good Meeting",crossroads_meeting_evil="Evil Meeting",
		throne_road_decision="The Decision",throne_road_alliance="Alliance",throne_road_solo="Alone",
		throne_road_neutral="Neutral",clan_legacy="Clan Legacy",seven_converge="Seven Unite",
		throne_approach="The Road",throne_gate="The Gate",throne_gate_vision="Gate Vision",
		throne_interior="The Palace",warden_speaks="Warden Wakes",warden_questions="Old Answers",
		throne_revelation="Revelation",throne_deliberation="Deliberation",
		throne_repair_path="Repair Path",throne_council_path="Council Path",
		realm_gate_abyss_commune="Abyss Commune",realm_gate_abyss_commune_2="Commune 2",
		warden_last_secret="Warden Secret",warden_last_secret_2="Secret 2",
		path_repair_first="First Repair",seven_training_arc="7 Train",
		throne_paths_open="Paths Open",final_approach="Final Approach",final_karma_split="Karma Split",
		path_claim="Claim Throne",path_delegation_monk="Monk's Way",path_repair_path="Repair",
		path_council_option="Council",path_outside_attempt="Outside",path_temp_holder="Temp Hold",
		path_world_outside="World Outside",world_aftermath_1="Aftermath 1",world_aftermath_2="Aftermath 2",
		world_crisis_1="Crisis",world_crisis_response="Crisis End",karma_good_formation="Good Form",
		karma_neutral_formation="Neutral Form",karma_evil_formation="Evil Form",
		good_choice_point="Good Choice",good_cost_arrives="The Cost",neutral_long_work="Long Work",
		evil_formation_response="Evil Response",good_opens="Good Ending",neutral_opens="Neutral Ending",
		evil_crossroads="Evil Crossroads",evil_formation_crisis="Crisis",seventh_cultivator="7th Cult.",
		seventh_recruitment="7th Joins",council_formation="Council of 8",abyss_signal="Abyss Signal",
		realm_gate_abyss_commune_3="Commune 3",warden_last_secret_3="Secret 3",
		eighth_search="Search 8th",eighth_found="8th Found",formation_complete="Formation Done",
		world_after="World After",epilogue="Epilogue",
		-- XianStory2 labels
		eastern_investigation="The Door East",eastern_night_camp="Valley Night",eastern_shan_secret="Shan's Secret",eastern_riv_origin="Riv's Trail",eastern_timing_connection="The Connection",eastern_warden_omission="Warden Kept Back",eastern_warden_justification="Warden's Reason",eastern_pre_collapse_clue="Monk's Record",eastern_riv_confession="Riv Confesses",eastern_valley_explore="Valley Ruins",eastern_ruins_deeper="Below the Floor",eastern_group_chamber="The Chamber",shan_recognition="Shan Knows",riv_stone_message="Stone's Message",bai_feng_revelation="Bai Feng Reads",eastern_sect_origin="Sect Origin",warden_origin_confirmation="Warden Confirms",eastern_door_response="Door Opens",eastern_departure="Leave Valley",archive_case_of_mistaken="Archive Recalibrates",archive_entrance="First Archive",archivist_origin="Archivist's Origin",archivist_wellbeing="Are You Well",archivist_ninth="9th Thread",archivist_collapse="The Collapse",archivist_separation_device="Separation Device",archivist_location="Location Found",archive_extended_stay="Two Weeks Inside",archivist_unified_detail="Unified Field",archivist_architects_personal="The Eleven",archive_the_farmer="The Farmer",archive_preparation="Prepare North",archivist_fate="Archivist's Fate",archive_crisis_decision="The Decision",archivist_request="The Request",archivist_reason="Why Reset",archivist_worth="Was It Worth It",archivist_risks="The Risks",northern_journey_begins="North",northern_distortion_camp="Study Distortion",northern_warden_contact="Warden Contact",northern_arrival="Cave Entrance",northern_level_one="Level One",northern_camp_notes="The Plan Found",northern_camp_investigation="Camp Study",northern_threat_response="Others Here",northern_level_two="Level Two",northern_amplification="Amplification",northern_level_three_entrance="Level Three",northern_shuren_dialogue="Shuren Speaks",northern_shuren_counter="Shuren's Counter",northern_shuren_alternative="Alternative",northern_standoff="Standoff",northern_resolution="Resolution",mechanism_chamber="The Mechanism",mechanism_last_moment="Before",mechanism_deactivation="Deactivation",ninth_thread_activation="9th Activates",unified_field_moment="Unified Field",after_the_ninth="After",shuren_after="Shuren After",return_to_world="Return Home",warden_seventeen="17 Minutes",world_changes_report="World Changed",the_world_rebuilt="World Rebuilt",new_arrivals="New Arrivals",arrival_sect_master="Wei Lan",arrival_hybrid="Kessen",arrival_scholar="Scholar Yuen",arrival_shuren_companion="Dawei",hostile_sect_response="Hostile Sect",ironwood_invited="Ironwood Arrives",wei_lan_advice="Wei Lan's Counsel",architects_remaining_work="Other Archives",second_archive_preview="2nd Archive",second_archive_begins="Go South",third_archive_mystery="3rd Mystery",ongoing_cultivation="Ongoing...",
		-- XianStory2 nodes (Acts 4-8)
		road_day1="First Day East",road_camp1="Shan's Story",road_town_arrive="Stonegate",
		stonegate_hub="Explore Stonegate",stonegate_library="The Library",stonegate_library_theory="Shan's Theory",
		stonegate_library_mountain="Mountain Records",stonegate_market="The Market",stonegate_dao_merchant="Merchant Dao",
		stonegate_dao_theory="Dao's Theory",stonegate_dao_guide="A Guide",stonegate_dao_witnesses="Witnesses",
		stonegate_supply_shop="Supply Shop",stonegate_supply_lone_return="He Who Returned",
		stonegate_sect_outpost="Sect Outpost",stonegate_outpost_notice="Old Notice",
		stonegate_innkeeper="Innkeeper Jian",stonegate_innkeeper_theory="Jian's Theory",
		stonegate_innkeeper_jian_reason="Why Jian Went",stonegate_innkeeper_returned="The Three",
		stonegate_innkeeper_knows="You Know",stonegate_departure="Leave Stonegate",
		stonegate_departure_baifeng="Bai Feng Reveals",
		eastern_road_day1="Day One East",eastern_road_day1_baifeng="Bai Feng Feels",
		eastern_road_village="Abandoned Village",village_hall="The Hall",village_plots="The Plots",
		village_tracks="The Tracks",eastern_road_day2="Day Two",formation_perimeter="Assessment",
		mortal_world_ripple="World Stirs",mortal_world_formation_defense="Defense",
		mortal_world_bai_sect="Bai Feng's Sect",mortal_world_bai_sect_stop="Can They Stop",
		mortal_world_decision="Two Weeks",mortal_world_xu_reason="Elder Xu",
	}
	-- Major choice nodes
	local MAJOR = {enter_world=1,xian_path_reveal=1,crossroads=1,crossroads_meeting=1,
		throne_gate=1,throne_revelation=1,throne_paths_open=1,final_karma_split=1,formation_complete=1,epilogue=1}

	-- Brighter, act-coloured box styling + label + choice-pip state, kept in one place
	-- so the initial draw and the tab-open refresh always agree.
	local function boxColors(visited, isCurrent, ac)
		if isCurrent then
			return ac, Color3.new(1,1,1), Color3.fromRGB(14,10,20)
		elseif visited then
			return ac:Lerp(C.bg, 0.60), ac, ac:Lerp(Color3.new(1,1,1), 0.45)
		else
			return ac:Lerp(C.bg, 0.86), ac:Lerp(C.bg, 0.45), ac:Lerp(C.bg, 0.25)
		end
	end
	local function nodeLabelFor(id, visited, isCurrent)
		if not (visited or isCurrent) then return "???" end
		local t = SHORT_LABELS[id] or (S[id] and (S[id].branchName or S[id].title)) or id:gsub("_"," ")
		if #t > 24 then t = t:sub(1,23).."." end
		if MAJOR[id] then t = "* "..t end
		return t
	end
	local function pipVisual(id, ch, visited, isCurrent)
		local rec = G.storyFlow and G.storyFlow.choices and G.storyFlow.choices[id]
		if not (visited or isCurrent) then
			return "?", Color3.fromRGB(34,30,52), Color3.fromRGB(140,130,170)
		end
		if rec and rec.title == ch.title then
			return "*", Color3.fromRGB(52,150,86), Color3.new(1,1,1)
		end
		local okGate = true
		if ch.gate then local ok,r = pcall(ch.gate, G); okGate = (ok and r) and true or false end
		if not okGate then
			return "x", Color3.fromRGB(86,40,46), Color3.fromRGB(225,150,150)
		end
		return "?", Color3.fromRGB(48,42,74), Color3.fromRGB(205,195,230)
	end
	local function applyNodeVisual(id, nd)
		local visited = G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[id]
		local isCurrent = G.flags and G.flags.storyStep == id
		local bg, border, text = boxColors(visited, isCurrent, nd.ac)
		nd.frame.BackgroundColor3 = bg; nd.frame.TextColor3 = text
		nd.stroke.Color = border; nd.stroke.Thickness = isCurrent and 2 or 1
		nd.frame.Text = nodeLabelFor(id, visited, isCurrent)
		nd.visited = visited; nd.isCurrent = isCurrent
		for _, pp in ipairs(nd.pips) do
			local tt, bgc, tc = pipVisual(id, pp.ch, visited, isCurrent)
			pp.inst.Text = tt; pp.inst.BackgroundColor3 = bgc; pp.inst.TextColor3 = tc
		end
	end

	local nodeFrames = {}
	for id, pos in pairs(LAYOUT) do
		local ac = ACT_COLORS[pos.act] or C.gold
		local step = S[id]
		local visited = G.storyFlow and G.storyFlow.visited and G.storyFlow.visited[id]
		local isCurrent = G.flags and G.flags.storyStep == id
		local bgCol = isCurrent and ac:Lerp(Color3.new(1,1,1),0.12)
			or visited and Color3.fromRGB(12,10,22)
			or Color3.fromRGB(7,6,14)
		local borderCol = isCurrent and ac or visited and ac:Lerp(Color3.new(0,0,0),0.3) or Color3.fromRGB(42,36,64)
		local textCol = isCurrent and Color3.new(1,1,1) or visited and ac or Color3.fromRGB(80,74,104)
		local x,y = nodeXY(pos.col, pos.row)
		local node=Instance.new("TextButton"); node.Size=UDim2.new(0,NW,0,NH)
		node.Position=UDim2.new(0,x,0,y+16); node.BackgroundColor3=bgCol
		node.TextSize=8; node.Font=Enum.Font.GothamBold; node.TextColor3=textCol
		node.AutoButtonColor=false; node.TextWrapped=true; node.ZIndex=2; node.BorderSizePixel=0
		corner(node,4)
		local st=Instance.new("UIStroke"); st.Color=borderCol; st.Thickness=isCurrent and 2 or 1; st.Parent=node
		local label = (visited or isCurrent) and (SHORT_LABELS[id] or id:gsub("_"," ")) or "???"
		if MAJOR[id] and (visited or isCurrent) then label="★ "..label end
		node.Text=label; node.Parent=canvas
		nodeFrames[id] = {frame=node, stroke=st, visited=visited, isCurrent=isCurrent, ac=ac, pos=pos, pips={}}
		do
			local nd = nodeFrames[id]
			node.MouseButton1Click:Connect(function() showDetail(id) end)
			if step and step.choices and #step.choices>0 then
				local n = math.min(#step.choices, 6)
				local pw = math.floor((NW-2)/n)
				for i=1,n do
					local pip=Instance.new("TextButton"); pip.ZIndex=3; pip.BorderSizePixel=0
					pip.Size=UDim2.new(0,math.max(8,pw-2),0,11); pip.Position=UDim2.new(0,x+(i-1)*pw,0,y+16+NH+2)
					pip.Font=Enum.Font.GothamBold; pip.TextSize=8; pip.AutoButtonColor=false
					corner(pip,3); pip.Parent=canvas
					pip.MouseButton1Click:Connect(function() showDetail(id) end)
					nd.pips[i]={inst=pip, ch=step.choices[i]}
				end
			end
			applyNodeVisual(id, nd)
		end
	end

	-- Refresh on tab open
	local _wasVis=false
	RunService.Heartbeat:Connect(function()
		if not tabPanels.storyflow then return end
		local vis=tabPanels.storyflow.Visible
		if vis and not _wasVis then
			for id, nd in pairs(nodeFrames) do applyNodeVisual(id, nd) end
		end
		_wasVis=vis
	end)
end
task.spawn(buildStoryFlowTab)
-- Wire story flow tracking — mark steps as visited when player reaches them
-- This hooks into the render() function's step advancement
task.spawn(function()
	while true do
		task.wait(2)
		-- Check current story step and mark visited
		if G.flags and G.flags.storyStep then
			if not G.storyFlow then G.storyFlow={visited={},revealed={}} end
			if not G.storyFlow.visited then G.storyFlow.visited={} end
			if not G.storyFlow.revealed then G.storyFlow.revealed={} end
			local currentStep = G.flags.storyStep
			G.storyFlow.visited[currentStep] = true
			G.storyFlow.revealed[currentStep] = true
		end
	end
end)

-- ── Story quest triggers — watch G.flags for story quest flags ────────────────
task.spawn(function()
	local XianQuestsRef = nil
	local ok, xq = pcall(require, game.ReplicatedStorage:WaitForChild("XianQuests",30))
	if ok then XianQuestsRef = xq end
	while true do
		task.wait(3)
		if XianQuestsRef and G.flags then
			for _, quest in ipairs(XianQuestsRef.QUESTS) do
				if quest.source == "story" and quest.triggerFlag then
					if G.flags[quest.triggerFlag] then
						-- Check not already notified or active
						if not G.quests then G.quests={active={},notifications={},completed={},sectCooldowns={}} end
						local alreadyActive = G.quests.active and G.quests.active[quest.id]
						local alreadyDone = G.quests.completed and G.quests.completed[quest.id]
						local alreadyNotified = G.quests.notifications and G.quests.notifications[quest.id]
						if not alreadyActive and not alreadyDone and not alreadyNotified then
							G.quests.notifications[quest.id] = true
							pcall(function() addLog("NEW QUEST: "..quest.name.." — check your Quest tab!") end)
						end
					end
				end
			end
		end
	end
end)
end -- close gacha/elements do block (opened line 882)

print("Xian v10.0 loaded successfully.")
