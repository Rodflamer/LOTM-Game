-- XianQuests: Quest definitions, notifications, and reward system
-- Quests come from story events OR sect tab
-- Each quest has: NPC fight data, rewards (items + stats), description, difficulty

local XianQuests = {}
local NL = string.char(10)

-- ── Item Rarity System ────────────────────────────────────────────────────────
local RARITIES = {
	{name="Common",    weight=50, color=Color3.fromRGB(180,180,180)},
	{name="Uncommon",  weight=28, color=Color3.fromRGB(80,200,80)},
	{name="Rare",      weight=15, color=Color3.fromRGB(60,120,255)},
	{name="Epic",      weight=5,  color=Color3.fromRGB(160,60,220)},
	{name="Legendary", weight=1.5,color=Color3.fromRGB(255,180,20)},
	{name="Mythic",    weight=0.5,color=Color3.fromRGB(255,80,80)},
}

function XianQuests.rollRarity(difficultyMult)
	-- Higher difficulty = better loot (scale weights)
	difficultyMult = difficultyMult or 1
	local pool = {}
	local total = 0
	for _, r in ipairs(RARITIES) do
		local w = r.weight / difficultyMult  -- harder quest = lower common weight = better loot
		table.insert(pool, {name=r.name, color=r.color, w=w})
		total = total + w
	end
	local roll = math.random() * total
	local cum = 0
	for _, r in ipairs(pool) do
		cum = cum + r.w
		if roll <= cum then return r.name, r.color end
	end
	return "Common", Color3.fromRGB(180,180,180)
end

-- ── Item Pool ────────────────────────────────────────────────────────────────
-- Items can be: pills (qi boost), manuals (cultivation speed), weapons, equipment
local ITEM_TYPES = {
	-- Pills — time-limited qi boosts
	{id="qi_pill_minor",    name="Minor Qi Pill",     type="pill",   desc="Doubles Qi gain for 5 minutes.",      duration=300,  qiMultBonus=1.0, minRarity="Common"},
	{id="qi_pill_greater",  name="Greater Qi Pill",   type="pill",   desc="Triples Qi gain for 10 minutes.",     duration=600,  qiMultBonus=2.0, minRarity="Rare"},
	{id="qi_pill_supreme",  name="Supreme Qi Pill",   type="pill",   desc="5x Qi gain for 15 minutes.",          duration=900,  qiMultBonus=4.0, minRarity="Epic"},
	{id="merchant_pill",    name="Merchant Pill",      type="pill",   desc="Stolen or gifted pill — 15 min boost. Power scales with donor's realm.", duration=900, qiMultBonus=0, minRarity="Uncommon"},
	-- Cultivation manuals
	{id="manual_basic",     name="Basic Cultivation Manual",  type="manual", desc="+5% permanent Qi multiplier.",  permQiBonus=0.05, minRarity="Common"},
	{id="manual_advanced",  name="Advanced Cultivation Manual",type="manual",desc="+12% permanent Qi multiplier.", permQiBonus=0.12, minRarity="Rare"},
	{id="manual_supreme",   name="Supreme Cultivation Manual",type="manual", desc="+25% permanent Qi multiplier.", permQiBonus=0.25, minRarity="Epic"},
	-- Stat boosters
	{id="vitality_root",    name="Vitality Root",      type="consumable", desc="+10% permanent HP max.",    permHpBonus=0.10, minRarity="Uncommon"},
	{id="strength_fruit",   name="Strength Fruit",     type="consumable", desc="+8% permanent ATK.",        permAtkBonus=0.08,minRarity="Uncommon"},
	{id="element_crystal",  name="Element Crystal",    type="consumable", desc="+15% element ATK bonus.",   permElBonus=0.15, minRarity="Rare"},
	-- Weapons (equippable, scale ATK)
	{id="iron_sword",       name="Iron Sword",         type="weapon",  weaponType="Sword",  atkMult=1.10, minRarity="Common"},
	{id="spirit_spear",     name="Spirit Spear",       type="weapon",  weaponType="Spear",  atkMult=1.20, minRarity="Uncommon"},
	{id="divine_saber",     name="Divine Saber",       type="weapon",  weaponType="Saber",  atkMult=1.45, minRarity="Rare"},
	{id="void_staff",       name="Void Staff",         type="weapon",  weaponType="Staff",  atkMult=1.60, minRarity="Epic"},
	-- Cultivation ground deeds (from story encounter)
	{id="cultivation_ground",name="Cultivation Ground Access",type="special",desc="Access to a cultivation ground aligned with your element. +30% Qi for 30 min.", duration=1800, qiMultBonus=3.0, minRarity="Rare"},
}

function XianQuests.getItemById(id)
	for _, item in ipairs(ITEM_TYPES) do
		if item.id == id then return item end
	end
	return nil
end

-- Roll a loot table given a difficulty multiplier and item type filter
function XianQuests.rollLoot(difficulty, count, typeFilter)
	difficulty = difficulty or 1
	count = count or math.random(1, 3)
	local results = {}
	for _ = 1, count do
		-- Filter items by rarity
		local rarity, _ = XianQuests.rollRarity(difficulty)
		-- Find matching items
		local pool = {}
		local rarityOrder = {"Common","Uncommon","Rare","Epic","Legendary","Mythic"}
		local rarityIdx = {}
		for i, r in ipairs(rarityOrder) do rarityIdx[r] = i end
		for _, item in ipairs(ITEM_TYPES) do
			if not typeFilter or item.type == typeFilter then
				local minIdx = rarityIdx[item.minRarity or "Common"] or 1
				local rolledIdx = rarityIdx[rarity] or 1
				if rolledIdx >= minIdx then table.insert(pool, item) end
			end
		end
		if #pool > 0 then
			local picked = pool[math.random(1, #pool)]
			table.insert(results, {
				id = picked.id,
				name = picked.name,
				type = picked.type,
				rarity = rarity,
				desc = picked.desc or "",
				data = picked,
			})
		end
	end
	return results
end

-- ── Quest Definitions ────────────────────────────────────────────────────────
-- Quests are either story-triggered or sect-available
-- Each has: source (story/sect), npc template, rewards, description
XianQuests.QUESTS = {
	-- Story-triggered quests (appear from story choices/encounters)
	{
		id="q_beast_threat",
		source="story",
		name="Creature of the Wilds",
		desc="A powerful spirit beast has been terrorising the outskirts. Defeat it.",
		npcTemplate={
			name="Feral Spirit Beast",
			majorRealm=0, minorRealm=8,
			bloodline="Uncommon", element="Earth",
			weapon=nil, clan=nil, difficulty=0.85,
			loot={"vitality_root","qi_pill_minor"},
			description="A large earth-attuned beast with thick hide. Vulnerable to Wind and Lightning."
		},
		rewardItems={"vitality_root"},
		rewardSS=100, rewardXP=50,
		triggerFlag="outskirts_hunt",
		storyNotification="A spirit beast prowls the outskirts. The quest tab has updated.",
	},
	{
		id="q_ravine_shadow",
		source="story",
		name="Shadow of the Ravine",
		desc="The shadow entity in the dark ravine demands tribute — or combat.",
		npcTemplate={
			name="Ravine Shadow Entity",
			majorRealm=1, minorRealm=5,
			bloodline="Rare", element="Dark",
			weapon=nil, clan=nil, difficulty=1.2,
			description="An ancient shadow being. Resistant to Dark, weak to Light."
		},
		rewardItems={"qi_pill_greater","manual_basic"},
		rewardSS=350, rewardXP=200,
		triggerFlag="ravine_power",
		storyNotification="The shadow entity awaits your answer. Check your quest tab.",
	},
	{
		id="q_ironveil_shaft",
		source="story",
		name="What Lies Below Ironveil",
		desc="Descend the sealed shaft and face whatever drove the miners away.",
		npcTemplate={
			name="Sealed Shaft Remnant",
			majorRealm=1, minorRealm=0,
			bloodline="Uncommon", element="Earth",
			weapon="Axe", clan=nil, difficulty=1.0,
			description="A corrupted miner, preserved by earth Qi. Slow but devastating."
		},
		rewardItems={"strength_fruit","iron_sword"},
		rewardSS=200, rewardXP=120,
		triggerFlag="investigate_shaft",
		storyNotification="The shaft awaits. Your quest tab has been updated.",
	},
	{
		id="q_merchant_encounter",
		source="story",
		name="The Merchant's Gambit",
		desc="A merchant offers a powerful pill. Accept as a gift (+karma) or steal it (−karma, harder).",
		npcTemplate={
			name="Merchant Guard",
			majorRealm=0, minorRealm=12,
			bloodline="Common", element="Wind",
			weapon="Sword", clan=nil, difficulty=0.9,
			description="A seasoned caravan guard. Alert and skilled with a blade.",
		},
		rewardItems={"merchant_pill"},
		rewardSS=80, rewardXP=30,
		triggerFlag="caravan_wealth",
		alignment="steal",  -- only appears if player chose to steal
		storyNotification="You chose to take the pill by force. The guard stands between you and it.",
	},
	{
		id="q_warden_trial",
		source="story",
		name="The Warden's Trial",
		desc="Before the Sealed Throne can be approached, the Warden demands you prove your strength.",
		npcTemplate={
			name="Warden's Projection",
			majorRealm=5, minorRealm=0,
			bloodline="Legendary", element="Light",
			weapon="Staff", clan=nil, difficulty=1.5,
			description="A manifestation of the ancient Warden. Immensely powerful. Defeating it is not required — surviving 5 rounds is."
		},
		rewardItems={"cultivation_ground","manual_advanced"},
		rewardSS=2000, rewardXP=1000,
		triggerFlag="gate_honest",
		suriveRounds=5,  -- special: survive 5 rounds instead of defeating
		storyNotification="The Warden's trial begins. Survive 5 rounds — you need not win.",
	},
	-- Sect quests (available from sect tab based on sect rank)
	{
		id="sq_patrol",
		source="sect",
		name="Sect Patrol",
		desc="Clear a route of hostile cultivators on behalf of your sect.",
		npcTemplate={
			name="Rival Sect Scout",
			majorRealm=0, minorRealm=5,
			bloodline="Common", element=nil,
			weapon="Sword", clan=nil, difficulty=0.8,
			description="A low-rank scout from a rival faction.",
		},
		rewardItems={"qi_pill_minor"},
		rewardSS=50, rewardXP=25,
		minSectRank=1,
		cooldown=300,
	},
	{
		id="sq_resource_run",
		source="sect",
		name="Resource Collection",
		desc="Retrieve spirit herbs from a contested cultivation ground. A guardian stands watch.",
		npcTemplate={
			name="Cultivation Ground Guardian",
			majorRealm=0, minorRealm=10,
			bloodline="Uncommon", element="Nature",
			weapon="Spear", clan=nil, difficulty=1.1,
			description="Bound to the cultivation ground. Cannot be reasoned with.",
		},
		rewardItems={"vitality_root","qi_pill_greater"},
		rewardSS=150, rewardXP=80,
		minSectRank=2,
		cooldown=600,
	},
	{
		id="sq_elder_trial",
		source="sect",
		name="Elder's Proving Trial",
		desc="The sect elder tests your growth directly. Prove you are worthy of a higher rank.",
		npcTemplate={
			name="Sect Elder",
			majorRealm=3, minorRealm=0,
			bloodline="Rare", element="Fire",
			weapon="Saber", clan=nil, difficulty=1.4,
			description="A veteran sect elder who has walked the path for decades.",
		},
		rewardItems={"manual_advanced","strength_fruit"},
		rewardSS=500, rewardXP=300,
		minSectRank=3,
		cooldown=3600,
	},
}

-- Active quest state per player (managed by XianGame)
-- G.quests.active = {questId -> {status, npcState, startTime}}
-- G.quests.notifications = {questId -> true} (unread)

function XianQuests.getQuestById(id)
	for _, q in ipairs(XianQuests.QUESTS) do
		if q.id == id then return q end
	end
	return nil
end

function XianQuests.getSectQuests(sectRank)
	local available = {}
	for _, q in ipairs(XianQuests.QUESTS) do
		if q.source == "sect" and (q.minSectRank or 1) <= sectRank then
			table.insert(available, q)
		end
	end
	return available
end

function XianQuests.getStoryQuestForFlag(flag)
	for _, q in ipairs(XianQuests.QUESTS) do
		if q.source == "story" and q.triggerFlag == flag then return q end
	end
	return nil
end

return XianQuests
