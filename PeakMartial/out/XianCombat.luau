-- XianCombat: Turn-based RPG battle system for quest encounters
-- Both player and NPC have HP, ATK, skills based on realm/bloodline/clan/element/weapon

local XianCombat = {}

-- ── NPC Templates ─────────────────────────────────────────────────────────────
-- NPCs scale similarly to players: hpBase * HP_RATE^(maj*15+min), atkBase * ATK_RATE^i
local HP_BASE = 50; local HP_RATE = 1.03284101
local ATK_BASE = 5; local ATK_RATE = 1.08

local BLOODLINE_MULTS = {
	Common=1.0, Uncommon=1.1, Rare=1.3, Epic=1.6,
	Transcendent=2.0, Celestial=2.5, Legendary=3.2, Mythic=4.0, Divine=6.0
}
local ELEMENT_ATK_BONUS = {
	Fire=0.15, Water=0.08, Earth=0.05, Wind=0.12,
	Lightning=0.18, Ice=0.10, Void=0.25, Light=0.10, Dark=0.20, Nature=0.06
}
local WEAPON_ATK_BONUS = {
	Sword=0.12, Spear=0.10, Fist=0.08, Bow=0.14,
	Staff=0.18, Saber=0.11, Axe=0.13, Dagger=0.09, Whip=0.07, Fan=0.16
}
local CLAN_ATK_BONUS = {
	-- Each clan has a weapon specialty, gives +20% to that weapon type
	-- Maps clan name -> bonus (simplified)
	default = 0.05
}

-- Difficulty labels relative to player
local DIFF_LABELS = {
	{threshold=0.3,  label="Effortless", color=Color3.fromRGB(100,230,100)},
	{threshold=0.6,  label="Easy",       color=Color3.fromRGB(150,220,80)},
	{threshold=0.9,  label="Moderate",   color=Color3.fromRGB(220,200,60)},
	{threshold=1.2,  label="Hard",       color=Color3.fromRGB(220,140,40)},
	{threshold=1.8,  label="Dangerous",  color=Color3.fromRGB(220,80,40)},
	{threshold=999,  label="Extreme",    color=Color3.fromRGB(200,40,40)},
}

local function fmtNum(n)
	if n>=1e9 then return string.format("%.1fB",n/1e9)
	elseif n>=1e6 then return string.format("%.1fM",n/1e6)
	elseif n>=1e3 then return string.format("%.1fK",n/1e3)
	else return tostring(math.floor(n)) end
end

-- Build an NPC stat block from a template definition
function XianCombat.buildNPC(template)
	-- template: {name, majorRealm, minorRealm, bloodline, element, weapon, clan, difficulty}
	local maj = template.majorRealm or 0
	local min = template.minorRealm or 0
	local i = maj * 15 + min

	local KC = require(game:GetService("ReplicatedStorage").XianCore)
	local baseHp  = math.floor(KC.hpBase(maj, min))
	local baseAtk = math.floor(KC.atkBase(maj, min))

	local blMult  = BLOODLINE_MULTS[template.bloodline or "Common"] or 1.0
	local elBonus = ELEMENT_ATK_BONUS[template.element or ""] or 0
	local wpBonus = WEAPON_ATK_BONUS[template.weapon or ""] or 0
	local clanBonus = CLAN_ATK_BONUS[template.clan or ""] or CLAN_ATK_BONUS.default
	local diffMult = template.difficulty or 1.0

	local hp  = math.floor(baseAtk * 6 * math.sqrt(blMult) * diffMult)      -- v13: measured in blows, so it scales with attack
	local atk = math.max(1, math.floor(baseHp * 0.11 * (1 + elBonus + wpBonus + clanBonus) * math.sqrt(blMult) * diffMult))

	return {
		name = template.name or "Cultivator",
		majorRealm = maj, minorRealm = min,
		bloodline = template.bloodline or "Common",
		element = template.element,
		weapon  = template.weapon,
		clan    = template.clan,
		maxHp = hp, currentHp = hp,
		atk   = atk,
		skills = template.skills or {},
		loot   = template.loot or {},
		xp     = template.xp or (baseAtk * 10),
		spiritStones = template.spiritStones or math.floor(baseAtk * 0.5),
		description = template.description or "",
	}
end

-- Get difficulty label compared to player
function XianCombat.getDifficulty(npc, playerHpMax, playerAtk)
	local npcPower = (npc.maxHp / 6) * (npc.atk / 0.11)
	local playerPower = playerHpMax * playerAtk
	local ratio = math.sqrt(npcPower / math.max(1, playerPower))
	for _, d in ipairs(DIFF_LABELS) do
		if ratio <= d.threshold then return d.label, d.color end
	end
	return "Extreme", Color3.fromRGB(200,40,40)
end

-- Calculate player ATK including all modifiers
function XianCombat.getPlayerAtk(G)
	local base = G.atk or 0
	local atkMult = G.atkMult or 1.0
	do
		local K = require(game:GetService("ReplicatedStorage").XianCore); local P = require(game:GetService("ReplicatedStorage").XianPanels)
		local ws = K.weaponStats(G)
		local best = 0; for _, e in ipairs(P.extra().elements) do best = math.max(best, K.rank(e.rarity)) end
		local hy = K.hyB(G, "atk") + K.conB(G, "atk")
		atkMult = atkMult * (1 + ws.atk) * (1 + (K.ELEM.atk[best] or 0)) * (1 + K.abodeBonus(G, "atk") + hy) * P.artBonus("atk", 1) * (1 + K.techBonus(G, "bone") + K.treeB(G, "atk") + (G.achAtk or 0) + K.traitB(G, "atk"))
	end
	-- Weapon bonus
	local wpBonus = 0
	if G.weapon and G.weapon.id then
		wpBonus = WEAPON_ATK_BONUS[((G.weapon.weaponType or G.weapon.type or ""):gsub("^%l", string.upper))] or 0
	end
	-- Element bonus
	local elBonus = 0
	if G.elementAffinity then
		elBonus = ELEMENT_ATK_BONUS[G.elementAffinity.name or ""] or 0
	end
	-- Clan weapon specialty
	local clanBonus = 0
	if G.clan and (G.clan.weaponSpecialty or G.clan.weaponType) and G.weapon then
		if (G.weapon.weaponType or G.weapon.type) == (G.clan.weaponSpecialty or G.clan.weaponType) then clanBonus = 0.20 end
	end
	return math.floor(base * atkMult * (1 + wpBonus + elBonus + clanBonus))
end

-- Combat round: player attacks NPC, NPC counterattacks
-- Returns {playerDmg, npcDmg, playerHpAfter, npcHpAfter, log}
function XianCombat.doRound(playerHp, playerAtk, npc, skillBonus)
	skillBonus = skillBonus or 1.0
	local log = {}

	-- Player attacks NPC (with small variance ±10%)
	local variance = 0.9 + math.random() * 0.2
	local playerDmg = math.max(1, math.floor(playerAtk * skillBonus * variance))
	-- NPC has 15% chance to dodge if minor realm > player
	local dodged = false
	if npc.minorRealm > 10 and math.random() < 0.10 then dodged = true end
	if not dodged then
		npc.currentHp = math.max(0, npc.currentHp - playerDmg)
		table.insert(log, "You strike for "..fmtNum(playerDmg).." damage.")
	else
		table.insert(log, npc.name.." dodges your attack!")
	end

	-- NPC counterattacks (with small variance ±15%)
	local npcDmg = 0
	if npc.currentHp > 0 then
		local npcVar = 0.85 + math.random() * 0.30
		npcDmg = math.max(1, math.floor(npc.atk * npcVar))
		-- Player has 10% base dodge + agility bonus
		local playerDodge = 0.08
		if math.random() < playerDodge then
			table.insert(log, "You dodge "..npc.name.."'s strike!")
			npcDmg = 0
		else
			playerHp = math.max(0, playerHp - npcDmg)
			table.insert(log, npc.name.." strikes for "..fmtNum(npcDmg).." damage.")
		end
	end

	return playerHp, npc.currentHp, log
end

-- Combat skills available to player
XianCombat.SKILLS = {
	{id="basic_strike",    name="Basic Strike",     qiCost=0,    dmgMult=1.0,  desc="A straightforward attack."},
	{id="focused_qi",      name="Focused Qi Strike",qiCost=5,    dmgMult=1.6,  desc="Channel Qi into a powerful blow. +60% damage."},
	{id="swift_strike",    name="Swift Strike",     qiCost=3,    dmgMult=0.8,  desc="Two rapid hits. Each 80% damage. Attacks twice."},
	{id="defend",          name="Defensive Stance", qiCost=2,    dmgMult=0,    desc="Reduce incoming damage by 50% this round."},
	{id="qi_burst",        name="Qi Burst",         qiCost=15,   dmgMult=2.5,  desc="Unleash a burst of pure Qi. +150% damage."},
	{id="element_strike",  name="Element Strike",   qiCost=8,    dmgMult=1.8,  desc="Channel elemental energy. +80% damage + element effect."},
}

function XianCombat.formatNPC(npc)
	return string.format("%s | Realm %d-%d | HP %s | ATK %s | %s %s",
		npc.name, npc.majorRealm+1, npc.minorRealm+1,
		fmtNum(npc.maxHp), fmtNum(npc.atk),
		npc.bloodline or "Common",
		npc.element and ("| "..npc.element) or "")
end

return XianCombat
