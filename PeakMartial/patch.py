# Applies the v11 hooks to the game's existing scripts: src/*.luau -> out/*.luau. Every replacement must match exactly once.
import os, re, shutil
R = os.path.dirname(os.path.abspath(__file__)); S, O = R + "/src/", R + "/out/"
os.makedirs(O, exist_ok=True)
def load(n): return open(S + n + ".luau", encoding="utf-8", newline="").read().rstrip("\n") + "\n"
def save(n, s): open(O + n + ".luau", "w", encoding="utf-8", newline="").write(s); print(n, len(s.encode()))
def rep(s, a, b, n=1):
    assert s.count(a) >= 1, ("missing", a[:90]); assert n == 0 or s.count(a) == n, (s.count(a), a[:90]); return s.replace(a, b)
def cut(s, a, b, new):      # replace from a up to (not including) b
    i = s.index(a); j = s.index(b, i); return s[:i] + new + s[j:]
NEWKEYS = '"abode","jobs","upgradeLevels","artifacts","weaponRerolls","gardenIngredients","pathsExperienced","reincPoints","pendingFreeRolls","weaponData","workData","meridians","artEq","artBag","forged","pity","sectDuties","contribution","counters","storyProg","deeds","arcSeen","arcClock","echoSeen","tree","techs","secrets","sectMissions","sectLeaveAt","achAtk","essence","miles","bestRealm","stageV","forest","conData","storyQi","hybridData","hybridLevel","breakPity","breakPill","awakenReady","lastSeen","trialUsed","achievements","achHp","autoWork","activeBoosts","_dragonBreakthroughMult",'

# ─────────────── XianGame
g = load("XianGame")
g = rep(g, '	"storyFlow",      -- visited story nodes (resets on reinc/nirvana)\n', '	"storyFlow",      -- visited story nodes (resets on reinc/nirvana)\n	' + NEWKEYS + '\n')
g = rep(g, 'local _dataLoaded = false', 'local X11 = {Core=require(ReplicatedStorage:WaitForChild("XianCore")),Panels=require(ReplicatedStorage:WaitForChild("XianPanels")),Story=require(ReplicatedStorage:WaitForChild("XianStoryX")),Shared=require(ReplicatedStorage:WaitForChild("XianShared")),loadOk=false}   -- v11: one table (200-local limit); loadOk = never save before a load succeeded\nlocal _dataLoaded = false')
g = rep(g, '_loadRE.OnClientEvent:Connect(function(data)\n', '_loadRE.OnClientEvent:Connect(function(data, ok)\n		if ok == false then warn("XianGame [DATA] Load failed; saving is off this session so your progress stays safe"); task.delay(6, function() pcall(XPanels.toast, "Your save could not be loaded. Rejoin: nothing will be overwritten.", Color3.fromRGB(235,95,90), 12) end) return end\n		_loadOk = true\n')
g = rep(g, '	if not _saveRE then return end\n	local now = tick()\n', '	if not _saveRE or not _loadOk then return end\n	local now = tick()\n')
g = rep(g, 'return math.max(1, math.floor(base * (MINOR_STAGE_RATE ^ min)))', 'return XCore.qiNeed(maj, min)')
# multiplier: one rules module
g = cut(g, 'local function recalcMult()', '-- recalcHp: HP max follows', 'local function recalcMult()\n	if (G.talent or 0) == 0 then G.talent = math.max(math.max(1, (G.nirvanas or 0) * 10), rollTalent(G.path)) end\n	G.talentMult = math.max(1, G.talent)\n	G.karmaLuck = getKarmaLuck()\n	local ca, ch = 1, 1\n	for _, con in ipairs(G.constitution or {}) do ca = ca * (con.atkMult or 1); ch = ch * (con.hpMult or 1) end\n	G.constitutionAtkMult, G.constitutionHpMult = ca, ch\n	XPanels.recalc()\n	local ev = XShared.event; if ev and ev.qi and os.clock() < ev.till then G.qiMultiplier = G.qiMultiplier * ev.qi end\nend\n\n')
g = rep(g, '	local newMax = math.max(55, math.floor(stageBase * endurMult * blMult * reincMult * conHpMult))', '	local hybHp = (G.hybridPath == "beast_human" and 0.06 or G.hybridPath == "beast_demon_human" and 0.05 or 0) * (G.hybridLevel or 0)\n	local newMax = math.max(55, math.floor(stageBase * endurMult * blMult * reincMult * conHpMult * (1 + XCore.abodeBonus(G, "hp") + hybHp + (G.achHp or 0) + XCore.techBonus(G, "marrow") + XCore.treeB(G, "hp") + ((G.sectData and G.sectData.hpMult or 1) - 1)) * XPanels.artBonus("hp", 1)))')
g = rep(g, '	qiValue.Text = math.floor(G.qi).."/"..qn\n', '	qiValue.Text = XCore.fmt(G.qi).." / "..XCore.fmt(qn)\n')
g = rep(g, 'vitalValue.Text = math.floor(G.hp).."/"..G.hpMax', 'vitalValue.Text = XCore.fmt(G.hp).." / "..XCore.fmt(G.hpMax)')
g = rep(g, '	local kMax = 100\n', '	local kMax = 250\n')
# breakthroughs: a new realm is a tribulation
g = rep(g, '	if G.breakingThrough then return end\n	G.breakingThrough = true\n	addLog("Breakthrough!")', '''	if G.breakingThrough then return end
	if (G.minorRealm or 0) >= 14 and not G._tribPass then
		if os.clock() < (G.tribSnooze or 0) then return end
		G.breakingThrough = true
		XPanels.tribulation(function(ok)
			G.breakingThrough = false
			if ok then G._tribPass = true; task.spawn(XShared.breakNow); else pcall(updateArt); pcall(updateSidebar) end
		end)
		return
	end
	G._tribPass = nil
	G.breakingThrough = true
	addLog("Breakthrough!")
	pcall(XPanels.count, "stage")''')
g = rep(g, 'local _cultivateCooldown = false\n', 'XShared.breakNow = doBreakthrough\nlocal _cultivateCooldown = false\n')
g = rep(g, '		local CLICK_TARGET = math.max(1, math.floor(80 * (1.13 ^ maj)))\n', '		local CLICK_TARGET = XCore.clickTarget(maj)\n')
g = rep(g, '		local pathMult = G.path=="demon" and 1.4 or G.path=="beast" and 1.2 or 1.0\n', '		local pathMult = 1\n')
g = cut(g, '		local sectMult = ((G.sect and G.sect.rankMultiplier) or 1.0)\n', '		G.qi = math.min((G.qi or 0) + gain, qiNeeded())\n', '''		-- v11: sect, reincarnation and boosts are inside qiMultiplier now (reincarnation used to count twice)
		recalcMult()
		local gain = math.max(1, math.floor(baseGain * G.qiMultiplier))
		do
			local _, _, er = XCore.breakdown(G, XPanels.extra())
			if er and er > 0 and math.random() < XCore.ELEM.proc[er] then gain = gain * 3; addLog("Resonance! x3 Qi") end
			XCore.addMastery(G, 1); XPanels.count("cultivate"); XCore.sectPress(G)
		end
''')
g = rep(g, 'cultivateStatus.Text = "+"..gain.." Qi  |  click again to continue"', 'cultivateStatus.Text = "+"..XCore.fmt(gain).." Qi"')
g = rep(g, 'G.autoCultivate and not cultivateCooldown and', 'G.autoCultivate and not _cultivateCooldown and')
g = rep(g, 'cultivateBtn.MouseButton1Click:Connect(doCultivateOnce)', 'cultivateBtn.MouseButton1Click:Connect(doCultivateOnce)\nXShared.cultivateOnce = doCultivateOnce')
# alignment ranks
g = cut(g, 'local function getKarmaAlignment()', '-- Story step definitions live', 'local function getKarmaAlignment()\n	local a = XCore.align(G.karma)\n	return a.name, Color3.fromRGB(a.col[1], a.col[2], a.col[3]), math.min(math.abs(G.karma or 0) / 250, 1), a.rank > 0 and true or a.rank < 0 and false or nil\nend\n')
# story engine
g = rep(g, 'local function render()\n	local instCol,loopCol,choiceCol = _instCol,_loopCol,_choiceCol\n', '''local SX
local function render()
	do
		if not SX then
			if next(STEPS) == nil then return end
			SX = {G=G,C=C,STEPS=STEPS,VARIANTS=VARIANTS,mkInfo=mkInfo,mkAction=mkAction,mkChoice=mkChoice,mkLocked=mkLocked,clearCol=clearCol,updateBadge=updateBadge,addLog=addLog,addLogEntry=addLogEntry,saveG=saveG,recalcMult=recalcMult,recalcHp=recalcHp,updateArt=updateArt,updateSidebar=updateSidebar,doBreakthrough=doBreakthrough,getXianRevealText=getXianRevealText,corner=corner,stroke=stroke,lbl=lbl,tw=tw,MAJOR_REALMS=MAJOR_REALMS}
			SX.sectPact = function()
				local pool={} for _,s in ipairs(XianData.SECTS) do if s.path=="demon" then table.insert(pool,s) end end
				if #pool>0 then local k=pool[math.random(1,#pool)]; G.sect.id=k.id; G.sect.name=k.name; G.sect.rank=1; G.sect.xp=0; G.sect.locked=true; G.sect.pactBonusActive=true; G.sect.pactQiBonus=0.3; addLog("PACT SEALED: "..k.name); recalcMult() end
			end
			SX.onFlag = function(flag)
				local XQ=require(ReplicatedStorage:WaitForChild("XianQuests",5)); local t=XQ.getStoryQuestForFlag(flag)
				if t and not (G.quests.completed and G.quests.completed[t.id]) and not (G.quests.active and G.quests.active[t.id]) then G.quests.notifications[t.id]=true; addLog("New quest: "..t.name) end
				for _,con in ipairs(XianData.CONSTITUTIONS or {}) do if con.source==flag then
					local has=false for _,e in ipairs(G.constitution or {}) do if e.id==con.id then has=true end end
					if not has then G.constitution=G.constitution or {}; table.insert(G.constitution,{id=con.id,name=con.name,desc=con.desc,qiMult=con.qiMult,atkMult=con.atkMult,hpMult=con.hpMult,rarity=con.rarity,icon=con.icon}); addLog("CONSTITUTION GAINED: "..con.name); recalcMult(); recalcHp() end
				end end
			end
			pcall(XStory.install, STEPS)
			XShared.storyRender = function() render() end
		end
		SX.instCol, SX.loopCol, SX.choiceCol = _instCol, _loopCol, _choiceCol
		return XStory.render(SX)
	end
end
local function renderOld()
	local instCol,loopCol,choiceCol = _instCol,_loopCol,_choiceCol
''')
g = rep(g, '	-- Defer render until story tab UI columns are ready\n', '	pcall(XStory.install, STEPS)\n	-- Defer render until story tab UI columns are ready\n')
# abode: rebuilt in XianPanels; stop the per-frame recalculation and the second source of the bonus
g = rep(g, '		G.abodeQiBonus = getAbodeQiBonus()\n		recalcMult()\n', '')
g = rep(g, '	RunService.Heartbeat:Connect(function()\n		if tabPanels.abode and tabPanels.abode.Visible then refreshAbodeCard() end\n	end)\n', '')
g = rep(g, '	RunService.Heartbeat:Connect(function()\n		ssBalLbl.Text="Spirit Stones  "..(G.spiritStones or 0)\n	end)\n', '	task.spawn(function() while ssBalLbl.Parent do ssBalLbl.Text="Spirit Stones  "..XCore.fmt(G.spiritStones or 0); task.wait(0.5) end end)\n')
g = rep(g, '	RunService.Heartbeat:Connect(function()\n		local name,col,frac,isGood=getKarmaAlignment(); local k=G.karma or 0\n', '	task.spawn(function() while task.wait(0.4) do\n		local name,col,frac,isGood=getKarmaAlignment(); local k=G.karma or 0\n')
g = rep(g, 'kbFill.BackgroundColor3=col; tw(kbFill,{Size=UDim2.new(math.clamp(frac,0,1),0,1,0)},0.3)\n	end)\n', 'kbFill.BackgroundColor3=col; tw(kbFill,{Size=UDim2.new(math.clamp(frac,0,1),0,1,0)},0.3)\n	end end)\n')
g = rep(g, '				G.incomeUpgrades[ud.id] = true\n', '				G.incomeUpgrades[ud.id] = true\n				pcall(XPanels.count, "stones")\n')
g = rep(g, '		panel.Visible = tid == id\n', '		panel.Visible = tabPanels[id] == panel      -- v11: aliases (garden = abode, upgrades = jobs) used to hide the panel they share\n')
g = g.replace('addLog("v10.0  -  The Sealed Throne")', 'addLog("v11  -  The Ten Thousand Roads")')
g = rep(g, 'calcAtk(', 'XCore.atk(', 0)      # calcAtk never existed: every press errored before its breakthrough check
g = cut(g, 'local function renderOld()', '-- STORY TAB: wrapped', '')
g = cut(g, 'do\n	local p=tabPanels.abode', '-- Share context with XianGame2', '')
g = g.replace('		_dataLoaded = true' + chr(10), '		_dataLoaded = true; task.defer(function() XShared.loaded = true end)' + chr(10))
for old, new in (("XCore", "X11.Core"), ("XPanels", "X11.Panels"), ("XStory.", "X11.Story."), ("XShared", "X11.Shared"), ("_loadOk", "X11.loadOk")): g = re.sub(r"(?<!\w)(?<![\w\])]\.)" + re.escape(old), new, g)
g = re.sub(r"(?<![\w.])SX(?=[ .){=,\n])", "X11.SX", g); g = g.replace("local X11.SX\n", "")
assert "XianShared" in g
g = rep(g, 'math.max(0.15, agiCD - bldCD - reincCD)', 'math.max(0.12, (agiCD - bldCD - reincCD) * (1 - X11.Core.techBonus(G, "flow")))')
g = rep(g, 'X11.Core.techBonus(G, "marrow")', 'X11.Core.techBonus(G, "marrow") + X11.Core.traitB(G, "hp")')
g = rep(g, '(1 - X11.Core.techBonus(G, "flow"))', '(1 - math.min(0.6, X11.Core.techBonus(G, "flow") + X11.Core.traitB(G, "haste")))')
g = rep(g, 'then gain = gain * 3; addLog("Resonance! x3 Qi") end', 'then gain = gain * 3; addLog("Resonance! x3 Qi") end\n			if X11.Core.hasSign(G, "twin") and math.random() < 0.08 then gain = gain * 2 end')
# v15
g = re.sub(r'local MINOR_STAGES = \{\n.*?\n\}', 'local MINOR_STAGES = { "Stage I", "Stage II", "Stage III", "Stage IV", "Stage V", "Stage VI", "Stage VII", "Stage VIII", "Stage IX", "Stage X" }', g, count=1, flags=re.S)
g = rep(g, 'if (G.minorRealm or 0) >= 14 and not G._tribPass then', 'if (G.minorRealm or 0) >= X11.Core.STAGES - 1 and not G._tribPass then')
g = rep(g, '	if G.minorRealm >= 15 then', '	if G.minorRealm >= X11.Core.STAGES then')
g = rep(g, '	local stageBase = hpMaxForStage(maj, min)', '	local stageBase = X11.Core.hpBase(maj, min)')
g = re.sub(r'\tlocal hybHp = \(G\.hybridPath == "beast_human".*?\n', '	local hybHp = X11.Core.hyB(G, "hp") + X11.Core.conB(G, "hp")\n', g, count=1)
g = rep(g, 'for _, con in ipairs(G.constitution or {}) do ca = ca * (con.atkMult or 1); ch = ch * (con.hpMult or 1) end', '-- constitutions are read by XianLife now')
g = rep(g, '+ X11.Core.traitB(G, "haste")', '+ X11.Core.traitB(G, "haste") + X11.Core.conB(G, "haste")')
g = rep(g, '		cultivateStatus.Text = "+"..X11.Core.fmt(gain).." Qi"', '		cultivateStatus.Text = "+"..X11.Core.fmt(gain).." Qi"\n		if X11.Shared.onPress then task.spawn(X11.Shared.onPress, gain) end')
g = rep(g, 'X11.Shared.loaded = true', 'if (G.stageV or 0) < 10 then G.minorRealm = math.clamp(math.floor((G.minorRealm or 0) * 10 / 15), 0, 9); G.stageV = 10 end; X11.Shared.loaded = true')
g = re.sub(r'local function applyArtStyle\(\)\n', 'local function applyArtStyle()\n	do return end          -- v15: the pictures are XianRealmArt\n', g, count=1)
g = re.sub(r'\t-- Realm hint\n.*?\nend\nlocal function doBreakthrough', '	qolLbl.Text = ""\nend\nlocal function doBreakthrough', g, count=1, flags=re.S)
# v15 strip
def between(s, a, b, put=''):
    i = s.index(a); j = s.index(b, i); return s[:i] + put + s[j:]
g = between(g, '	-- ── All 30 Realms dropdown toggle', '	qolLbl = lbl(p,"",11')
g = between(g, '-- ── Cultivate Stat Block', 'local _artAnimConn = nil')
g = between(g, 'local _artAnimConn = nil', 'local function updateArt()', 'local function applyArtStyle() end\n\n')
g = between(g, 'do\n	local p=tabPanels.upgrades', 'do\n	local RS2 = game:GetService("ReplicatedStorage")')
g = between(g, '-- ── makeRarityLegend', '-- ' if False else 'local tabBtns = {}') if False else g
g = g.replace('RunService.Heartbeat:Connect(function()', 'X11.slow(function()')
g = rep(g, 'local X11 = {', 'local X11 = {slow=function(f) task.spawn(function() while true do task.wait(0.5); pcall(f) end end) end,')
g = g.rstrip() + '\nX11.Shared.ready2 = true\n'
save("XianGame", g)

# ─────────────── XianGame2
h = load("XianGame2")
h = rep(h, 'print("Xian v10.0 loaded successfully.")', 'XianShared.checkSectRankUp = checkSectRankUp\nXianShared.ready2 = true\nprint("Xian v11 loaded")')
h = rep(h, 'G.weapon=w; G.artifactMultBonus=(G.artifactMultBonus or 0)+(w.multBonus or 0)\n', 'G.weapon=w; G.weaponData={refine=0,mastery=math.floor((G.weaponData and G.weaponData.mastery or 0)*0.5),xp=0}      -- v11: half your mastery carries over; rerolls no longer stack bonuses\n')
h = rep(h, '	RunService.Heartbeat:Connect(function() updateWeaponDisplay() end)\n', '	task.spawn(function() while task.wait(1) do updateWeaponDisplay() end end)\n')
h = rep(h, '			if not G.flags.tutorialDone and (G.reincarnations or 0) == 0 then\n', '			if false then      -- v11: replaced by XianPanels.tutorial\n')
# ultimates in battle
h = rep(h, '	local playerAtkVal = XianCombat.getPlayerAtk(G)\n', '	local playerAtkVal = XianCombat.getPlayerAtk(G)\n	local XCore = require(RS:WaitForChild("XianCore")); local XP = require(RS:WaitForChild("XianPanels"))\n	local ult, ultCharge, revived = XCore.ult(G), 0, false\n	local ultBtn\n	local function showUlt() if ultBtn and ult then local full = ultCharge >= ult.charge; ultBtn.Text = full and ("ULTIMATE: "..ult.name) or (ult.name.."  "..math.floor(ultCharge/ult.charge*100).."%"); ultBtn.BackgroundColor3 = full and Color3.fromRGB(180,70,40) or Color3.fromRGB(46,34,40) end end\n')
h = rep(h, '		local skillMult = skill and skill.dmgMult or 1.0\n', '''		local skillMult = skill and skill.dmgMult or 1.0
		local ws = XCore.weaponStats(G)
		if skillId == "__ult" then skillMult = ult.mult; ultCharge = 0; combatLog(ult.name.."!  x"..string.format("%.1f", ult.mult), Color3.fromRGB(255,170,110))
		else
			ultCharge = ultCharge + 18 + ws.rank * 2
			if math.random() < ws.crit then skillMult = skillMult * 1.8; combatLog("Critical strike!", C.gold) end
		end
		XCore.addMastery(G, 3)
''')
h = rep(h, '		playerHp = math.max(0, newPlayerHp)\n', '''		playerHp = math.max(0, newPlayerHp)
		do
			local br = XCore.bloodRank(G)
			if br >= 6 and playerHp > 0 then playerHp = math.min(playerMaxHp, playerHp + playerMaxHp * 0.02) end
			local steal = (br >= 8 and 0.1 or 0) + (G.hybridPath == "beast_demon" and 0.01 * (G.hybridLevel or 0) or 0)
			if steal > 0 and playerHp > 0 then playerHp = math.min(playerMaxHp, playerHp + playerAtkVal * skillMult * steal) end
			if br >= 7 and playerHp <= 0 and not revived then revived = true; playerHp = playerMaxHp * 0.3; combatLog("Your bloodline refuses to die!", Color3.fromRGB(255,90,90)) end
			showUlt()
		end
''')
h = rep(h, '		if won then\n			combatLog("VICTORY! You defeated "..npc.name.."!", C.green)\n', '		if won then\n			combatLog("VICTORY! You defeated "..npc.name.."!", C.green)\n			pcall(XP.count, "fight"); XCore.addMastery(G, 15)\n')
h = rep(h, '	-- Flee button\n	hline(overlay)\n', '''	if ult then
		ultBtn = btn(overlay, "", Color3.fromRGB(46,34,40), Color3.fromRGB(255,220,180), 14); ultBtn.Size = UDim2.new(1,0,0,36)
		ultBtn.MouseButton1Click:Connect(function() if not combatOver and ultCharge >= ult.charge then doRound("__ult") end end)
		showUlt()
	end
	-- Flee button
	hline(overlay)
''')
h = h.replace('addLog("v10.0  -  The Sealed Throne")', 'addLog("v11  -  The Ten Thousand Roads")')
h = rep(h, '	local function buildAdminPanel()\n', '	local function buildAdminPanel()\n		do return end          -- v11: XianGame3 builds the new panel\n')
h = rep(h, 'local questDone={}', 'local questDone=setmetatable({}, {__index=function(_,k) return G.questsDone and G.questsDone[k] end, __newindex=function(_,k,v) G.questsDone=G.questsDone or {}; G.questsDone[k]=v end})      -- v11: saved (rewards used to repeat on every rejoin)')
h = rep(h, 'RunService.Heartbeat:Connect(function()\n	for _,q in ipairs(QUESTS) do\n', 'RunService.Heartbeat:Connect(function()\n	if not G._gameHasStarted or os.clock()-(G._qT or 0)<1 then return end; G._qT=os.clock()\n	for _,q in ipairs(QUESTS) do\n')
h = rep(h, '			table.insert(G.quests.completed,q.name)\n', '')
h = rep(h, '	for _, ach in ipairs(ACHIEVEMENTS) do\n		local isDone = G.achievements[ach.id]\n', '	repeat task.wait(0.5) until G._gameHasStarted\n	G.achievements = G.achievements or {}\n	for _, ach in ipairs(ACHIEVEMENTS) do\n		local isDone = G.achievements[ach.id]\n')
h = rep(h, 'G.constitutionHpMult=(G.constitutionHpMult or 1)*1.10; recalcHp()', 'G.achHp=(G.achHp or 0)+0.10; recalcHp()')
h = rep(h, 'if pct then G.qiMultFromIncome=(G.qiMultFromIncome or 0)+(pct/100); recalcMult() end', 'if pct then G.storyQi=(G.storyQi or 0)+(pct/100); recalcMult() end')
h = rep(h, 'local denom = TIER_RAW[currId] or 1', 'local denom = 6 * 2.2 ^ math.min(G.majorRealm or 0, 20)      -- v11: scaled to your realm (tiers used to pay up to 1e21 stones)')
h = rep(h, 'local function buildQuestTab()', 'XianShared.openCombat = openCombat; XianShared.QUESTS = QUESTS; XianShared.playCutscene = playCutscene' + chr(10) + 'local function buildQuestTab()')
h = rep(h, '	repeat task.wait(0.5) until G._gameHasStarted' + chr(10), '	XianShared.ACHIEVEMENTS = ACHIEVEMENTS' + chr(10) + '	repeat task.wait(0.5) until G._gameHasStarted' + chr(10))
h = h.replace('RunService.Heartbeat:Connect(function()', 'XHB(function()')
h = rep(h, 'local ctx' + chr(10), '-- v13: one calm loop instead of dozens of per-frame ones' + chr(10) + 'local XHBL = {}' + chr(10) + 'local function XHB(f) table.insert(XHBL, f) end' + chr(10) + 'task.spawn(function() while true do task.wait(0.5); for i = #XHBL, 1, -1 do local ok = pcall(XHBL[i]); if not ok then XHBL[i .. "n"] = (XHBL[i .. "n"] or 0) + 1; if XHBL[i .. "n"] > 20 then table.remove(XHBL, i) end end end end end)' + chr(10) + 'local ctx' + chr(10), 1) if h.count('local ctx' + chr(10)) == 1 else h
save("XianGame2", h)

# ─────────────── XianSystems: exact rolls
s = load("XianSystems")
s = cut(s, 'function XianSystems.rollElement(G)', '-- ── Reincarnation Path Tree Nodes', '''local XCore = require(game:GetService("ReplicatedStorage"):WaitForChild("XianCore"))
XianSystems.RARITY_WEIGHTS, XianSystems.CLAN_WEIGHTS, XianSystems.BLOODLINE_WEIGHTS = XCore.WEIGHTS, XCore.WEIGHTS, XCore.WEIGHTS
local function evLuck() local ok, sh = pcall(require, game:GetService("ReplicatedStorage"):WaitForChild("XianShared")); local e = ok and sh.event; return (e and e.luck and os.clock() < e.till) and 1 or 0 end
local function pityOf(G, k) if not G then return {} end G.pity = G.pity or {}; G.pity[k] = G.pity[k] or {}; return G.pity[k] end
function XianSystems.rollElement(G)
	local list = XianSystems.ELEMENTS
	if G and G.path == "demon" then list = require(game.ReplicatedStorage.XianData).DEMONIC_ELEMENTS end
	local el = XCore.rollFrom(list, pityOf(G, "el"), (G and XCore.luck(G) or 0) + evLuck())
	-- affinity: when the rolled rarity holds your affinity, it is that much likelier to be the one
	local a = G and G.elementAffinity
	if a and a.rarity == el.rarity and math.random() < (a.bonusPct or 10) / 100 then for _, e in ipairs(list) do if e.id == a.id then el = e end end end
	return el
end

''')
s = cut(s, 'function XianSystems.rollClan()', '-- Calculate total clan qi mult bonus', '''function XianSystems.rollClan(G) return (XCore.rollFrom(XianSystems.CLANS, pityOf(G, "clan"), (G and XCore.luck(G) or 0) + evLuck())) end
function XianSystems.rollBloodline(G) return (XCore.rollFrom(XianSystems.BLOODLINES, pityOf(G, "blood"), (G and XCore.luck(G) or 0) + evLuck())) end

''')
s = cut(s, 'function XianSystems.rollWeapon(G)', '-- ============================================================\n-- MONSTER CORE', 'function XianSystems.rollWeapon(G) return (XCore.rollFrom(require(game.ReplicatedStorage.XianData).WEAPONS, pityOf(G, "weapon"), (G and XCore.luck(G) or 0) + evLuck())) end\n\n')
s = rep(s, '	local hybridKey = XianSystems.getHybridKey(G.pathsExperienced)\n', '	local hybridKey = XCore.hybridFor(G.pathsExperienced) or ""      -- v11: keeps the hybrid when a path repeats\n')
s = rep(s, '		G.reincMultBonus = G.reincMultBonus + hybridData.multBonus\n', '')
s = re.sub(r"\nXianSystems\.CLAN_WEIGHTS\s+=[^\n]*\nXianSystems\.BLOODLINE_WEIGHTS=[^\n]*", "\nXianSystems.CLAN_WEIGHTS, XianSystems.BLOODLINE_WEIGHTS = XCore.WEIGHTS, XCore.WEIGHTS", s)
s = rep(s, 'function XianSystems.applyReincarnation(G)\n', open(R + '/newlife.lua', encoding='utf-8').read() + 'function XianSystems.applyReincarnation(G)\n	XianSystems.newLife(G)\n')
a = s.index('function XianSystems.doNirvana(G)'); b = s.index(chr(10), a) + 1; s = s[:b] + '	XianSystems.newLife(G); local keepF = G.flags' + chr(10) + s[b:]; a = s.index('function XianSystems.doNirvana(G)'); b = s.index('	return G', a); s = s[:b] + '	G.flags = keepF; G.arcSeen = {}' + chr(10) + s[b:]
s = rep(s, 'XianSystems.BASE_MULT_PER_REINC + treeBonus', '0.12 + treeBonus          -- v13: the constant never existed, so every rebirth crashed here')
s = rep(s, 'G[key] = {strength=1, agility=1, endurance=1}', 'G[key] = {strength=1, agility=1, endurance=1, perception=1, spiritRes=1, qiAffinity=1}')
s = rep(s, 'G.hpMax = 30; G.insight = 1; G.insightMax = 10', 'G.hpMax = 30; G.insight = 1; G.insightMax = 50; G.quests = { active = {}, completed = {}, notifications = {}, sectCooldowns = {} }; G.majorRealm = 0; G.minorRealm = 0')
s = s.rstrip(); assert s.endswith('return XianSystems'); s = s[:-len('return XianSystems')] + 'do local ok, e = pcall(function() require(game.ReplicatedStorage.XianPools).install(XianSystems, require(game.ReplicatedStorage.XianData)) end); if not ok then warn("XianPools: " .. tostring(e)) end end      -- v14: every pool has 50+\nreturn XianSystems\n'
s = rep(s, '	-- Reset everything\n	for _, key in ipairs(nirData.resets) do', '	local keepItems = {}; for _, k in ipairs({ "bloodline", "weapon", "clan" }) do if XCore.rank(G[k] and G[k].rarity) >= 8 then keepItems[k] = G[k] end end      -- v14: Mythic and Divine survive the fire\n	-- Reset everything\n	for _, key in ipairs(nirData.resets) do')
s = rep(s, '	G.flags = keepF; G.arcSeen = {}', '	for k, v in pairs(keepItems) do G[k] = v end\n	G.flags = keepF; G.arcSeen = {}')
s = rep(s, '	local hybridKey = XCore.hybridFor(G.pathsExperienced) or ""      -- v11: keeps the hybrid when a path repeats\n', '	local hybridKey = ""          -- v15: you choose the fusion yourself\n')
s = rep(s, 'XianSystems.HYBRID_PATHS[hybridKey]', 'nil')          # hybridData = nil
save("XianSystems", s)
c = load("XianCombat")
c = rep(c, '	local atkMult = G.atkMult or 1.0\n', '	local atkMult = G.atkMult or 1.0\n	do\n		local K = require(game:GetService("ReplicatedStorage").XianCore); local P = require(game:GetService("ReplicatedStorage").XianPanels)\n		local ws = K.weaponStats(G)\n		local best = 0; for _, e in ipairs(P.extra().elements) do best = math.max(best, K.rank(e.rarity)) end\n		local hy = (G.hybridPath == "beast_demon" and 0.06 or G.hybridPath == "beast_demon_human" and 0.05 or 0) * (G.hybridLevel or 0)\n		atkMult = atkMult * (1 + ws.atk) * (1 + (K.ELEM.atk[best] or 0)) * (1 + K.abodeBonus(G, "atk") + hy) * P.artBonus("atk", 1)\n	end\n')
c = rep(c, 'P.artBonus("atk", 1)', 'P.artBonus("atk", 1) * (1 + K.techBonus(G, "bone") + K.treeB(G, "atk") + (G.achAtk or 0))')
c = rep(c, 'local hp  = math.floor(baseHp  * blMult * diffMult)', 'local hp  = math.floor(baseAtk * 6 * math.sqrt(blMult) * diffMult)      -- v13: measured in blows, so it scales with attack')
c = rep(c, 'local atk = math.floor(baseAtk * (1 + elBonus + wpBonus + clanBonus) * blMult * diffMult)', 'local atk = math.max(1, math.floor(baseHp * 0.11 * (1 + elBonus + wpBonus + clanBonus) * math.sqrt(blMult) * diffMult))')
c = rep(c, 'local npcPower = (npc.maxHp + npc.atk * 10)', 'local npcPower = (npc.maxHp / 6) * (npc.atk / 0.11)')
c = rep(c, 'local playerPower = (playerHpMax + playerAtk * 10)', 'local playerPower = playerHpMax * playerAtk')
c = rep(c, 'local ratio = npcPower / math.max(1, playerPower)', 'local ratio = math.sqrt(npcPower / math.max(1, playerPower))')
c = rep(c, 'WEAPON_ATK_BONUS[G.weapon.type or ""]', 'WEAPON_ATK_BONUS[((G.weapon.weaponType or G.weapon.type or ""):gsub("^%l", string.upper))]')
c = rep(c, 'if G.weapon.type == G.clan.weaponSpecialty then', 'if (G.weapon.weaponType or G.weapon.type) == G.clan.weaponSpecialty then')
c = rep(c, '(G.achAtk or 0))', '(G.achAtk or 0) + K.traitB(G, "atk"))')
c = rep(c, 'if G.clan and G.clan.weaponSpecialty and G.weapon then', 'if G.clan and (G.clan.weaponSpecialty or G.clan.weaponType) and G.weapon then')
c = rep(c, '== G.clan.weaponSpecialty then', '== (G.clan.weaponSpecialty or G.clan.weaponType) then')
c = re.sub(r'local hy = \(G\.hybridPath == "beast_demon".*?\n', 'local hy = K.hyB(G, "atk") + K.conB(G, "atk")\n', c, count=1)
c = rep(c, 'local baseHp  = math.floor(HP_BASE  * (HP_RATE  ^ i))', 'local KC = require(game:GetService("ReplicatedStorage").XianCore)\n	local baseHp  = math.floor(KC.hpBase(maj, min))')
c = rep(c, 'local baseAtk = math.floor(ATK_BASE * (ATK_RATE ^ i))', 'local baseAtk = math.floor(KC.atkBase(maj, min))')
save("XianCombat", c)
# ─────────────── server
v = load("XianServer")
v = rep(v, '	"storyFlow",     -- visited/revealed nodes for the Story Flow tab\n', '	"storyFlow",     -- visited/revealed nodes for the Story Flow tab\n	' + NEWKEYS + '\n')
v = rep(v, '	playerDataCache[userId] = save\n	local ok, err = pcall(function()\n		playerDataStore:SetAsync("player_"..userId, save)\n	end)\n', '''	playerDataCache[userId] = save
	if not loadedOk[player] then return end                    -- v11: never overwrite a save that failed to load
	if os.clock() - (lastWrite[player] or 0) < 20 then return end      -- cached; the 60 s loop, leaving and shutdown write it
	lastWrite[player] = os.clock()
	local ok, err = pcall(function()
		playerDataStore:UpdateAsync("player_"..userId, function() return save end)
	end)
''')
v = rep(v, 'local function savePlayerData(player, rawG)\n	if type(rawG) ~= "table" then return end\n', '''local loadedOk, lastWrite, lastSaveReq = {}, {}, {}
local function finite(n, lo, hi) return type(n) == "number" and n == n and math.clamp(n, lo, hi) or nil end
local function savePlayerData(player, rawG)
	if type(rawG) ~= "table" then return end
	if os.clock() - (lastSaveReq[player] or 0) < 2 then return end
	lastSaveReq[player] = os.clock()
	rawG.majorRealm = finite(rawG.majorRealm, 0, 30); rawG.minorRealm = finite(rawG.minorRealm, 0, 14); rawG.karma = finite(rawG.karma, -250, 250); rawG.talent = finite(rawG.talent, 0, 10000)
	rawG.spiritStones = finite(rawG.spiritStones, 0, 1e30); rawG.reincarnations = finite(rawG.reincarnations, 0, 1e5); rawG.nirvanas = finite(rawG.nirvanas, 0, 1e4)
''')
v = rep(v, '	local data\n	local ok, err = pcall(function()\n		data = playerDataStore:GetAsync("player_"..userId)\n	end)\n', '''	local data
	local ok, err
	for try = 1, 4 do
		ok, err = pcall(function() data = playerDataStore:GetAsync("player_"..userId) end)
		if ok then break end
		task.wait(1.5 * try)
	end
	loadedOk[player] = ok or nil
''')
v = rep(v, '	playerDataCache[userId] = data or {}\n	XianLoadData:FireClient(player, data)\n', '	playerDataCache[userId] = data\n	XianLoadData:FireClient(player, data, ok)\n')
v = rep(v, '	local cached = playerDataCache[userId]\n	if cached then\n		pcall(function() playerDataStore:SetAsync("player_"..userId, cached) end)\n', '	local cached = playerDataCache[userId]\n	if cached and loadedOk[player] then\n		pcall(function() playerDataStore:UpdateAsync("player_"..userId, function() return cached end) end)\n')
v = rep(v, 'TrackStat.OnServerEvent:Connect(function(player, statType, value)\n	if type(value) ~= "number" then return end\n', 'local trackAt = {}\nlocal TRACK_MAX = {reinc = 100000, realm = 31 * 15, nirvana = 10000}\nTrackStat.OnServerEvent:Connect(function(player, statType, value)\n	if type(value) ~= "number" or value ~= value or not TRACK_MAX[statType] or value < 0 or value > TRACK_MAX[statType] then return end\n	local k = player.UserId .. statType; if os.clock() - (trackAt[k] or 0) < 10 then return end; trackAt[k] = os.clock()\n')
v += '''
-- v11: periodic + shutdown saves
task.spawn(function()
	while task.wait(60) do
		for _, p in ipairs(Players:GetPlayers()) do
			local c = playerDataCache[tostring(p.UserId)]
			if c and loadedOk[p] then pcall(function() playerDataStore:UpdateAsync("player_" .. p.UserId, function() return c end) end) end
		end
	end
end)
game:BindToClose(function()
	local n = 0
	for _, p in ipairs(Players:GetPlayers()) do
		local c = playerDataCache[tostring(p.UserId)]
		if c and loadedOk[p] then n += 1; task.spawn(function() pcall(function() playerDataStore:UpdateAsync("player_" .. p.UserId, function() return c end) end); n -= 1 end) end
	end
	local t = os.clock(); while n > 0 and os.clock() - t < 20 do task.wait() end
end)
Players.PlayerRemoving:Connect(function(p) task.wait(5); loadedOk[p], lastWrite[p], lastSaveReq[p] = nil, nil, nil end)
'''
save("XianServer", v)
# v15: XianData without the tables nothing reads
d = open('src/XianData.luau', encoding='utf-8').read()
def drop(s, name):
    m = re.search(r'^' + re.escape(name) + r'\s*=\s*\{', s, re.M)
    if not m: print('no', name); return s
    i, depth, j, q = m.end() - 1, 0, m.end() - 1, None
    while True:
        ch = s[j]
        if q:
            if ch == '\\': j += 1
            elif ch == q: q = None
        elif ch in '"\'': q = ch
        elif s[j:j+2] == '--':
            j = s.index('\n', j)
        elif ch == '{': depth += 1
        elif ch == '}':
            depth -= 1
            if depth == 0: break
        j += 1
    return s[:m.start()] + s[j+1:]
for nme in ['ELEMENT_PITY', 'EXTRA_CLANS', 'HYBRID_BUFFS', 'PATH_WARNINGS', 'QUEST_STONE_CURRENCY', 'JOB_CURRENCY_BY_REALM', 'STORY_CONSEQUENCES', 'UPDATE_LOG', 'CONSTITUTIONS']: d = drop(d, 'XianData.' + nme)
d = re.sub(r'\n{3,}', '\n\n', d)
d = re.sub(r'for i=0,30 do XianData\.JOB_CURRENCY_BY_REALM.*?\n', '', d)
while True:
    m = re.search(r'table\.insert\(XianData\.UPDATE_LOG, \d, \{', d)
    if not m: break
    j, depth, q = m.end() - 1, 0, None
    while True:
        ch = d[j]
        if q:
            if ch == '\\': j += 1
            elif ch == q: q = None
        elif ch in '"\'': q = ch
        elif ch == '{': depth += 1
        elif ch == '}':
            depth -= 1
            if depth == 0: break
        j += 1
    e = d.index(')', j); d = d[:m.start()] + d[e + 1:]
open('out/XianData.luau', 'w', encoding='utf-8', newline='\n').write(d); print('XianData', len(d))
s = open('out/XianSystems.luau', encoding='utf-8').read()
for nme in ['REINC_NODES', 'HYBRID_PATHS', 'CLAN_RARITY_COLORS', 'CLAN_RARITY_MULT']: s = drop(s, 'XianSystems.' + nme)
s = re.sub(r'\n{3,}', '\n\n', s)
open('out/XianSystems.luau', 'w', encoding='utf-8', newline='\n').write(s); print('XianSystems', len(s))
import os as _os
if _os.path.exists('out/XianGame2.luau'): _os.remove('out/XianGame2.luau')

