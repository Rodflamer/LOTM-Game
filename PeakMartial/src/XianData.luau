-- XianData ModuleScript v9.0
-- All game data: Elements, Paths, Clans, Bloodlines, Upgrades, Jobs, Gamepasses
-- NO raw newlines inside strings. Single-line strings only.

local XianData = {}

-- ============================================================
-- GAMEPASS IDs (replace 0 with real IDs before publishing)
-- ============================================================
XianData.GAMEPASSES = {
	AUTO_CULTIVATE    = {id=1746843229, name="Auto Cultivate",   price=99,  desc="Automatically cultivates for you. Passive Qi gain while idle."},
	ELEMENT_DOUBLE    = {id=0, name="Element Resonance", price=299, desc="All element multBonus doubled permanently."},
	ELEMENT_TRIPLE    = {id=0, name="Element Trinity", price=499, desc="All element multBonus tripled permanently."},
	CLAN_REROLL       = {id=0, name="Clan Reroll",       price=149, desc="Reroll your clan once per day for free."},
	CLAN_DOUBLE_MULT  = {id=0, name="Ancestral Power",   price=399, desc="Clan Qi multiplier doubled permanently."},
	BLOODLINE_AWAKEN  = {id=0, name="Bloodline Awakening",price=249,desc="Unlock a second bloodline slot permanently."},
	BLOODLINE_BOOST   = {id=0, name="Bloodline Surge",   price=199, desc="All bloodline multBonus +50% permanently."},
	-- Donation gamepasses (ONLY these count toward donator leaderboard)
	DONATE_SMALL      = {id=0, name="Supporter",         price=99,  donate=true, donateAmt=99,  desc="Support the developer! Cosmetic title: Supporter."},
	DONATE_MED        = {id=0, name="Patron",            price=299, donate=true, donateAmt=299, desc="Generous patron title + golden name tag."},
	DONATE_LARGE      = {id=0, name="Benefactor",        price=799, donate=true, donateAmt=799, desc="Benefactor title + exclusive chat colour."},
	DONATE_WHALE      = {id=0, name="Celestial Patron",  price=1999,donate=true, donateAmt=1999,desc="Celestial Patron + name in the Immortal Register."},
}

-- ============================================================
-- EXTRA ELEMENTS (15 new, weapon/martial Qi specialties)
-- Added on top of the 20 in XianSystems
-- ============================================================
XianData.EXTRA_ELEMENTS = {
	-- MARTIAL QI SERIES (Uncommon 30% pool)
	{id="sword_qi",   name="Sword Qi",      rarity="Uncommon",  rarityColor=Color3.fromRGB(180,220,255), icon="劍氣", desc="Condensed will along a blade's edge  -  the first breath of a swordsman's Dao.", stat="mult", bonus=0.10, multBonus=0.10},
	{id="fist_qi",    name="Fist Qi",        rarity="Uncommon",  rarityColor=Color3.fromRGB(220,140,80),  icon="拳氣", desc="Raw kinetic force refined into pure spiritual pressure.", stat="hp",   bonus=25,   multBonus=0.08},
	{id="spear_qi",   name="Spear Qi",       rarity="Uncommon",  rarityColor=Color3.fromRGB(180,100,60),  icon="槍氣", desc="Piercing intent that reaches across any distance.", stat="mult", bonus=0.09, multBonus=0.09},
	{id="sabre_qi",   name="Sabre Qi",       rarity="Uncommon",  rarityColor=Color3.fromRGB(240,80,80),   icon="刀氣", desc="The momentum of a single devastating cut, crystallised.", stat="mult", bonus=0.11, multBonus=0.11},
	{id="bow_qi",     name="Bow Qi",         rarity="Uncommon",  rarityColor=Color3.fromRGB(100,200,120), icon="弓氣", desc="Intent launched across space  -  the arrow exists before it is drawn.", stat="insight",bonus=5, multBonus=0.07},
	{id="staff_qi",   name="Staff Qi",       rarity="Rare",      rarityColor=Color3.fromRGB(140,200,100), icon="杖氣", desc="Flowing circular force that neither begins nor ends.", stat="mult", bonus=0.13, multBonus=0.13},
	{id="hidden_qi",  name="Hidden Qi",      rarity="Rare",      rarityColor=Color3.fromRGB(80,80,140),   icon="暗氣", desc="Qi that conceals itself within the body, erupting without warning.", stat="mult", bonus=0.16, multBonus=0.16},
	{id="dual_qi",    name="Dual Harmony Qi",rarity="Rare",      rarityColor=Color3.fromRGB(200,150,255), icon="雙氣", desc="Two flows of Qi moving in perfect opposition  -  twice the edge.", stat="mult", bonus=0.18, multBonus=0.18},
	{id="body_qi",    name="Body Tempering Qi",rarity="Rare",    rarityColor=Color3.fromRGB(200,100,60),  icon="體氣", desc="Qi that hardens the flesh into something beyond iron or jade.", stat="hp",  bonus=50,  multBonus=0.14},
	-- RARE SPECIAL QI (Rare 18% pool)
	{id="whip_qi",    name="Whip Qi",        rarity="Rare",      rarityColor=Color3.fromRGB(200,80,160),  icon="鞭氣", desc="Qi that coils and lashes  -  unpredictable as a serpent's strike.", stat="mult", bonus=0.17, multBonus=0.17},
	-- EPIC SPECIAL QI
	{id="slaughter_qi",name="Slaughter Qi",  rarity="Epic",      rarityColor=Color3.fromRGB(255,40,40),   icon="殺氣", desc="The accumulated killing intent of a thousand battles, made manifest.", stat="mult", bonus=0.40, multBonus=0.40},
	{id="soul_qi",    name="Soul Qi",        rarity="Epic",      rarityColor=Color3.fromRGB(160,80,255),  icon="魂氣", desc="Qi refined from one's own soul essence  -  dangerous but transcendent.", stat="mult", bonus=0.38, multBonus=0.38},
	{id="fate_qi",    name="Fate Qi",        rarity="Epic",      rarityColor=Color3.fromRGB(255,220,120), icon="命氣", desc="Woven from the threads of destiny itself  -  the rarest martial gift.", stat="mult", bonus=0.45, multBonus=0.45},
	-- LEGENDARY SPECIAL QI
	{id="heaven_sword",name="Heaven Sword Qi",rarity="Legendary",rarityColor=Color3.fromRGB(200,240,255), icon="天劍", desc="A single slash of Heaven Sword Qi can cleave the laws of the world.", stat="mult", bonus=0.85, multBonus=0.85},
	{id="void_fist",  name="Void Fist Qi",   rarity="Legendary", rarityColor=Color3.fromRGB(100,40,200),  icon="虛拳", desc="A fist strike that hits the void between things  -  nothing can block it.", stat="mult", bonus=0.80, multBonus=0.80},
}

-- ============================================================
-- ALL 5 MAIN PATHS (with descriptions + unlock requirements)
-- ============================================================
XianData.PATHS = {
	{
		id="beast", name="BEAST PATH", icon="虎", color=Color3.fromRGB(220,120,40),
		desc="Commune with primal nature. Raw strength, fast Qi gain, HP regen. The way of tooth and claw.",
		shortDesc="Raw power. High Qi per click. Body focus.",
		unlockReinc=0,
		qiBase=3, hpRegen=true,
	},
	{
		id="demon", name="DEMON PATH", icon="魔", color=Color3.fromRGB(180,40,60),
		desc="Embrace forbidden power. Highest Qi gain, karma corruption, accelerated but dangerous cultivation.",
		shortDesc="Highest Qi gain. Karma risk. Fast breakthroughs.",
		unlockReinc=0,
		qiBase=5, karmaCorrupt=true,
	},
	{
		id="human", name="HUMAN PATH", icon="道", color=Color3.fromRGB(100,160,220),
		desc="Walk the central way. Balanced growth, insight bonus, sect harmony. The way of understanding.",
		shortDesc="Balanced. Insight bonus. Sect synergy.",
		unlockReinc=0,
		qiBase=2, insightGain=true,
	},
	{
		id="architect", name="ARCHITECT PATH", icon="術", color=Color3.fromRGB(60,200,180),
		desc="Manipulate the laws of the environment. Formation mastery, tactical Qi redirection, sect bonuses amplified.",
		shortDesc="Formation mastery. Sect amplifier. Tactical Qi.",
		unlockReinc=3, -- Requires 3 reincarnations to unlock
		qiBase=3, sectBonus=true, formationMaster=true,
	},
	{
		id="weaver", name="WEAVER PATH", icon="縷", color=Color3.fromRGB(200,100,240),
		desc="Manipulate soul and fate. Insight multiplied, karma control, fate Qi bonus, hybrid path bonuses amplified.",
		shortDesc="Soul/fate manipulation. Insight x2. Karma mastery.",
		unlockReinc=5, -- Requires 5 reincarnations to unlock
		qiBase=2, insightDouble=true, fateControl=true,
	},
}

-- ============================================================
-- HYBRID PATHS v7 (all 10 two-path combos + 10 three-path + rarer)
-- KEY = alphabetical path IDs joined by _
-- ============================================================
XianData.HYBRID_PATHS_V7 = {
	-- ─── 2-WAY COMBOS ───────────────────────────────────────────
	architect_beast = {id="architect_beast", name="Iron Formation", icon="鐵陣", color=Color3.fromRGB(150,200,100),
		desc="Beast instinct guided by tactical formation mastery. Overwhelming area control.",
		multBonus=0.30, pathExtensions={"Terrain Crush","Living Formation","Beast Array"}},
	architect_demon = {id="architect_demon", name="Forbidden Array", icon="禁陣", color=Color3.fromRGB(160,60,160),
		desc="Demonic will inscribed into unbreakable formations. None may enter without suffering.",
		multBonus=0.35, pathExtensions={"Curse Matrix","Demon Seal","Array of Ruin"}},
	architect_human  = {id="architect_human",  name="Heaven Blueprint", icon="天圖", color=Color3.fromRGB(80,200,200),
		desc="Human understanding elevated to divine architectural law. The perfect cultivator's domain.",
		multBonus=0.28, pathExtensions={"Perfect Domain","Law Inscription","Heaven Seal"}},
	architect_weaver = {id="architect_weaver", name="Fate Architect",   icon="命術", color=Color3.fromRGB(140,200,220),
		desc="Build new laws into the weave of fate. The world itself becomes your formation.",
		multBonus=0.55, pathExtensions={"World Law","Fate Formation","Reality Anchor"}},
	beast_demon      = {id="beast_demon",      name="Blood Demon",      icon="血魔", color=Color3.fromRGB(200,60,80),
		desc="The savage hunger of the beast meets the dark will of the demon. Unrestrained destruction.",
		multBonus=0.30, pathExtensions={"Blood Fang","Crimson Domain","Howling Abyss"}},
	beast_human      = {id="beast_human",      name="Wild Sage",        icon="野聖", color=Color3.fromRGB(120,180,80),
		desc="The instinct of the beast guided by human wisdom. Nature itself as your ally.",
		multBonus=0.25, pathExtensions={"Spirit Bond","Ancient Grove","Primal Dao"}},
	beast_weaver     = {id="beast_weaver",     name="Primal Weaver",    icon="原縷", color=Color3.fromRGB(180,140,60),
		desc="Weave fate with primal force. Every strike is written in the stars.",
		multBonus=0.38, pathExtensions={"Destiny Fang","Fate Hunt","Primal Thread"}},
	demon_human      = {id="demon_human",      name="Shadow Scholar",   icon="暗聖", color=Color3.fromRGB(140,80,200),
		desc="Human insight corrupted by demonic power. Knowledge without limits.",
		multBonus=0.28, pathExtensions={"Void Inscription","Soul Eater","Dark Enlightenment"}},
	demon_weaver     = {id="demon_weaver",     name="Soul Corruptor",   icon="魂魔", color=Color3.fromRGB(180,40,160),
		desc="Demonic power woven through the soul itself. The will becomes an unbreakable weapon.",
		multBonus=0.40, pathExtensions={"Soul Chain","Curse Weave","Demon Thread"}},
	human_weaver     = {id="human_weaver",     name="Fate Scholar",     icon="命聖", color=Color3.fromRGB(100,180,255),
		desc="Human wisdom elevated to see the threads of fate. Every choice becomes inevitable.",
		multBonus=0.32, pathExtensions={"Dao Thread","Insight Weave","Fate Meridian"}},
	-- ─── 3-WAY COMBOS ───────────────────────────────────────────
	architect_beast_demon   = {id="architect_beast_demon",   name="Warlord",          icon="武王", color=Color3.fromRGB(220,80,60),
		desc="Tactical formations, beast ferocity, demonic power. An army of one.",
		multBonus=0.60, pathExtensions={"War Domain","Beast Array","Demon Phalanx"}},
	architect_beast_human   = {id="architect_beast_human",   name="Heaven General",   icon="天將", color=Color3.fromRGB(180,200,80),
		desc="Wise commanders who fight like beasts within perfect formations.",
		multBonus=0.55, pathExtensions={"Heaven Array","Beast Command","General's Law"}},
	architect_beast_weaver  = {id="architect_beast_weaver",  name="Fate Marshal",     icon="命帥", color=Color3.fromRGB(160,220,180),
		desc="A general who writes the battlefield into fate before the fight begins.",
		multBonus=0.65, pathExtensions={"Predestined Field","Living Formation","Fate Ambush"}},
	architect_demon_human   = {id="architect_demon_human",   name="Grand Artificer",  icon="大工", color=Color3.fromRGB(140,100,220),
		desc="Demonic craft and human law fused into world-altering formations.",
		multBonus=0.58, pathExtensions={"Grand Seal","Demonic Blueprint","Law Array"}},
	architect_demon_weaver  = {id="architect_demon_weaver",  name="Curse Architect",  icon="咒術", color=Color3.fromRGB(160,40,200),
		desc="Build curses into the very fabric of the world. None can escape.",
		multBonus=0.68, pathExtensions={"World Curse","Fate Lock","Doom Formation"}},
	architect_human_weaver  = {id="architect_human_weaver",  name="Heaven Scribe",    icon="天書", color=Color3.fromRGB(100,220,220),
		desc="Write the laws of heaven into fate itself. The universe obeys.",
		multBonus=0.62, pathExtensions={"Heaven's Will","Fate Law","Scribe's Domain"}},
	beast_demon_human       = {id="beast_demon_human",       name="Tri-Path Sovereign",icon="三道皇",color=Color3.fromRGB(255,200,50),
		desc="One who has walked all three mortal paths and transcended their limits.",
		multBonus=0.60, pathExtensions={"Heaven Sovereign","Eternal Convergence","Beyond All Paths"}},
	beast_demon_weaver      = {id="beast_demon_weaver",      name="Chaos Weaver",     icon="亂縷", color=Color3.fromRGB(220,60,200),
		desc="Beast fury and demonic will woven into fate's very fabric. Pure chaos made inevitable.",
		multBonus=0.65, pathExtensions={"Chaos Thread","Destiny Fang","Soul Rend"}},
	beast_human_weaver      = {id="beast_human_weaver",      name="Nature Sage",      icon="自然聖",color=Color3.fromRGB(120,220,140),
		desc="Nature's wisdom woven through instinct and fate. The world moves for you.",
		multBonus=0.60, pathExtensions={"Nature Thread","Primal Insight","Sage's Hunt"}},
	demon_human_weaver      = {id="demon_human_weaver",      name="Shadow Seer",      icon="暗見", color=Color3.fromRGB(160,80,220),
		desc="Forbidden knowledge of the soul woven with human reason. Nothing is hidden.",
		multBonus=0.62, pathExtensions={"Soul Sight","Fate Corruption","Shadow Thread"}},
	-- ─── 4-WAY COMBOS ───────────────────────────────────────────
	architect_beast_demon_human   = {id="architect_beast_demon_human",  name="World Emperor",  icon="世皇", color=Color3.fromRGB(255,180,60),
		desc="Four mortal paths converge into absolute dominion over the world's laws.",
		multBonus=1.00, pathExtensions={"Emperor's Domain","World Law","Sovereign Array","Primordial Command"}},
	architect_beast_demon_weaver  = {id="architect_beast_demon_weaver", name="Chaos Emperor",  icon="亂皇", color=Color3.fromRGB(255,60,180),
		desc="The chaos of all paths woven into one unstoppable force.",
		multBonus=1.10, pathExtensions={"Chaos Domain","Fate Phalanx","Demon Weave","Beast Law"}},
	architect_beast_human_weaver  = {id="architect_beast_human_weaver", name="Nature Emperor", icon="自然皇",color=Color3.fromRGB(120,255,180),
		desc="Nature, law, fate, and formation in perfect harmony.",
		multBonus=1.05, pathExtensions={"Nature Domain","Heaven Hunt","Fate Grove","Living Law"}},
	architect_demon_human_weaver  = {id="architect_demon_human_weaver", name="Void Emperor",   icon="虛皇", color=Color3.fromRGB(100,80,255),
		desc="Forbidden knowledge woven into every law of the cosmos. The void bows.",
		multBonus=1.08, pathExtensions={"Void Domain","Soul Seal","Fate Array","Cosmic Law"}},
	beast_demon_human_weaver      = {id="beast_demon_human_weaver",     name="Mortal Sovereign",icon="凡皇",color=Color3.fromRGB(255,220,100),
		desc="All mortal paths mastered  -  the pinnacle of mortal cultivation with fate woven in.",
		multBonus=1.00, pathExtensions={"Mortal Domain","Eternal Thread","Soul Hunt","Dao Rend"}},
	-- ─── 5-WAY (ALL PATHS) ──────────────────────────────────────
	architect_beast_demon_human_weaver = {id="architect_beast_demon_human_weaver", name="Primordial Sovereign", icon="原皇", color=Color3.fromRGB(255,255,200),
		desc="All five paths mastered across countless reincarnations. The heavens themselves acknowledge your sovereignty.",
		multBonus=2.00, pathExtensions={"Primordial Domain","Heaven's End","All Paths Return","Sovereign Dao","World Origin"}},
}

-- ============================================================
-- JOBS (Sect income system)
-- Base income per job action, scaled by upgrades
-- ============================================================
-- Jobs: income increased 25%, cooldown reduced 60% (baseCooldown = 8s -> 3.2s for realm 0 jobs)
-- Work now awards spiritStones at rate matching realm level:
--   realms 0-2: spirit_stone, 3-5: mid_spirit_stone, 6-9: high_spirit_stone, 10-14: immortal_stone, 15+: god_stone
XianData.JOBS = {
	-- Income scales exponentially: each job roughly 2.5x the previous
	-- Gap between unlock realms grows wider at higher tiers
	{id="disciple_work",  name="Disciple Chores",      icon="掃", income=100,       desc="Sweep courtyards and carry water.",                        unlockRealm=0,  cooldown=4},
	{id="herb_gather",    name="Herb Gathering",        icon="草", income=250,       desc="Gather spiritual herbs from the inner mountain.",          unlockRealm=0,  cooldown=4},
	{id="ore_mine",       name="Ore Mining",            icon="矿", income=600,       desc="Mine spirit ore from the dedicated quarry.",               unlockRealm=1,  cooldown=5},
	{id="pill_assist",    name="Pill Assistance",       icon="丹", income=1500,      desc="Assist the alchemy hall with pill refinement.",            unlockRealm=2,  cooldown=5},
	{id="formation_work", name="Formation Upkeep",      icon="陣", income=4000,      desc="Maintain the sect's defensive formations.",                unlockRealm=3,  cooldown=6},
	{id="spirit_hunt",    name="Spirit Beast Hunt",     icon="獸", income=10000,     desc="Hunt spirit beasts for cores and pelts.",                  unlockRealm=4,  cooldown=6},
	{id="artifact_craft", name="Artifact Crafting",     icon="器", income=25000,     desc="Craft low-grade artifacts under elder supervision.",       unlockRealm=5,  cooldown=7},
	{id="mission_hall",   name="Mission Hall",          icon="令", income=65000,     desc="Take on ranked missions from the sect's mission hall.",    unlockRealm=6,  cooldown=7},
	{id="elder_guard",    name="Elder Guard",           icon="護", income=180000,    desc="Guard the elders' hall. High trust required.",             unlockRealm=7,  cooldown=8},
	{id="outer_patrol",   name="Outer Realm Patrol",    icon="巡", income=500000,    desc="Patrol the dangerous outer territories.",                  unlockRealm=8,  cooldown=8},
	{id="sect_envoy",     name="Sect Envoy",            icon="使", income=1400000,   desc="Negotiate with other sects as official representative.",   unlockRealm=9,  cooldown=9},
	{id="core_refinement",name="Core Refinement",       icon="核", income=4000000,   desc="Refine spirit cores for the sect treasury.",               unlockRealm=10, cooldown=9},
	{id="immortal_escort",name="Immortal Escort",       icon="護仙",income=12000000, desc="Escort immortal-realm dignitaries across the planes.",     unlockRealm=11, cooldown=10},
	{id="heavenly_forge", name="Heavenly Forging",      icon="鍛天",income=35000000, desc="Forge celestial-grade weapons in the divine smithy.",      unlockRealm=12, cooldown=10},
	{id="dao_scribe",     name="Dao Scribe",            icon="道文",income=100000000,desc="Transcribe Dao fragments for the heavenly archive.",       unlockRealm=13, cooldown=12},
	{id="sovereign_work", name="Sovereign Commission",  icon="皇令",income=3e8,      desc="Carry out commissions from Sovereign-realm patrons.",      unlockRealm=15, cooldown=12},
	{id="divine_harvest", name="Divine Harvest",        icon="神採",income=1e9,      desc="Harvest divine-tier materials from collapsed realms.",     unlockRealm=17, cooldown=14},
	{id="void_patrol",    name="Void Patrol",           icon="虛巡",income=5e9,      desc="Patrol the void between realms for the Void Emperor.",     unlockRealm=20, cooldown=14},
	{id="creation_work",  name="Creation Labour",       icon="造化",income=2e10,     desc="Assist primordial entities with creation-scale tasks.",    unlockRealm=23, cooldown=16},
	{id="first_mandate",  name="First Mandate",         icon="初命",income=1e11,     desc="Fulfil mandates left by First Existence itself.",          unlockRealm=26, cooldown=18},
}

-- Jobs always pay in spirit stones (display icon 灵石 regardless of realm)
-- Higher tiers are reflected in the income amount, not a different currency
XianData.JOB_CURRENCY_BY_REALM = {}
for i=0,30 do XianData.JOB_CURRENCY_BY_REALM[i]="spirit_stone" end

-- ============================================================
-- SPIRIT STONE UPGRADES   -  100x prices, exponential gaps
-- All in spirit_stone raw value. Higher tiers cost astronomically more.
-- ============================================================
XianData.INCOME_UPGRADES = {
	-- Tier 1: Spirit Stone (realms 0-2)  -  costs in raw spirit stones
	{id="ss_qi1",    name="Stone Breathing I",    desc="Qi mult +0.10",           stoneCost=5000,      currency="spirit_stone",     tier=1, effect="qiMultFlat",  value=0.10,  minMaj=0, minMin=0},
	{id="ss_qi2",    name="Stone Breathing II",   desc="Qi mult +0.25",           stoneCost=20000,     currency="spirit_stone",     tier=1, effect="qiMultFlat",  value=0.25,  minMaj=0, minMin=0},
	{id="ss_qi3",    name="Stone Breathing III",  desc="Qi mult +0.50",           stoneCost=80000,     currency="spirit_stone",     tier=1, effect="qiMultFlat",  value=0.50,  minMaj=0, minMin=0},
	{id="ss_hp1",    name="Stone Body",           desc="Max HP +100",             stoneCost=8000,      currency="spirit_stone",     tier=1, effect="hpFlat",      value=100,   minMaj=0, minMin=0},
	{id="ss_inc1",   name="Stone Purse",          desc="Income +50%",             stoneCost=15000,     currency="spirit_stone",     tier=1, effect="incomeMult",  value=0.50,  minMaj=0, minMin=0},
	-- Tier 2: Mid-Grade (realm 3+)  -  costs in raw spirit stones (1 mid = 1e6 raw)
	{id="ms_qi1",    name="Mid Breathing I",      desc="Qi mult +0.75",           stoneCost=50000000,  currency="spirit_stone",     tier=2, effect="qiMultFlat",  value=0.75,  minMaj=3, minMin=0},
	{id="ms_qi2",    name="Mid Breathing II",     desc="Qi mult +1.50",           stoneCost=200000000, currency="spirit_stone",     tier=2, effect="qiMultFlat",  value=1.50,  minMaj=3, minMin=0},
	{id="ms_qi3",    name="Mid Breathing III",    desc="Qi mult +3.00",           stoneCost=800000000, currency="spirit_stone",     tier=2, effect="qiMultFlat",  value=3.00,  minMaj=3, minMin=0},
	{id="ms_hp1",    name="Mid Body",             desc="Max HP +500",             stoneCost=80000000,  currency="spirit_stone",     tier=2, effect="hpFlat",      value=500,   minMaj=3, minMin=0},
	{id="ms_inc1",   name="Mid Purse",            desc="Income +100%",            stoneCost=150000000, currency="spirit_stone",     tier=2, effect="incomeMult",  value=1.00,  minMaj=3, minMin=0},
	{id="ms_job1",   name="Trade Routes",         desc="Job income +75%",         stoneCost=100000000, currency="spirit_stone",     tier=2, effect="jobMult",     value=0.75,  minMaj=3, minMin=0},
	-- Tier 3: High-Grade (realm 6+)  -  1 high = 1e12 raw
	{id="hs_qi1",    name="High Breathing I",     desc="Qi mult +5",              stoneCost=2e12,      currency="spirit_stone",     tier=3, effect="qiMultFlat",  value=5,     minMaj=6, minMin=0},
	{id="hs_qi2",    name="High Breathing II",    desc="Qi mult +12",             stoneCost=8e12,      currency="spirit_stone",     tier=3, effect="qiMultFlat",  value=12,    minMaj=6, minMin=0},
	{id="hs_qi3",    name="High Breathing III",   desc="Qi mult +25",             stoneCost=3e13,      currency="spirit_stone",     tier=3, effect="qiMultFlat",  value=25,    minMaj=6, minMin=0},
	{id="hs_hp1",    name="High Body",            desc="Max HP +2000",            stoneCost=3e12,      currency="spirit_stone",     tier=3, effect="hpFlat",      value=2000,  minMaj=6, minMin=0},
	{id="hs_insight1",name="High Mind",           desc="Insight gain +100%",      stoneCost=5e12,      currency="spirit_stone",     tier=3, effect="insightMult", value=1.00,  minMaj=6, minMin=0},
	-- Tier 4: Immortal (realm 10+)  -  1 immortal = 1e18 raw
	{id="is_qi1",    name="Immortal Breath I",    desc="Qi mult +50",             stoneCost=2e18,      currency="spirit_stone",     tier=4, effect="qiMultFlat",  value=50,    minMaj=10,minMin=0},
	{id="is_qi2",    name="Immortal Breath II",   desc="Qi mult +150",            stoneCost=1e19,      currency="spirit_stone",     tier=4, effect="qiMultFlat",  value=150,   minMaj=10,minMin=0},
	{id="is_hp1",    name="Immortal Flesh",       desc="Max HP +10000",           stoneCost=3e18,      currency="spirit_stone",     tier=4, effect="hpFlat",      value=10000, minMaj=10,minMin=0},
	{id="is_job1",   name="Immortal Trade",       desc="Job income x3",           stoneCost=5e18,      currency="spirit_stone",     tier=4, effect="jobMult",     value=3.00,  minMaj=10,minMin=0},
	-- Tier 5: God Stone (realm 15+)  -  1 god = 1e24 raw
	{id="gs_qi1",    name="Divine Breath I",      desc="Qi mult +500",            stoneCost=2e24,      currency="spirit_stone",     tier=5, effect="qiMultFlat",  value=500,   minMaj=15,minMin=0},
	{id="gs_qi2",    name="Divine Breath II",     desc="Qi mult +2000",           stoneCost=1e25,      currency="spirit_stone",     tier=5, effect="qiMultFlat",  value=2000,  minMaj=15,minMin=0},
	{id="gs_hp1",    name="God Flesh",            desc="Max HP +50000",           stoneCost=3e24,      currency="spirit_stone",     tier=5, effect="hpFlat",      value=50000, minMaj=15,minMin=0},
	-- Tier 6: Chaos Pebble (realm 20+)  -  1 chaos = 1e30 raw
	{id="cp_qi1",    name="Chaos Breath I",       desc="Qi mult +10000",          stoneCost=2e30,      currency="spirit_stone",     tier=6, effect="qiMultFlat",  value=10000, minMaj=20,minMin=0},
	{id="cp_qi2",    name="Chaos Breath II",      desc="Qi mult +50000",          stoneCost=1e31,      currency="spirit_stone",     tier=6, effect="qiMultFlat",  value=50000, minMaj=20,minMin=0},
	{id="cp_all1",   name="Primordial Mastery",   desc="Job income x10",          stoneCost=5e30,      currency="spirit_stone",     tier=6, effect="jobMult",     value=10.00, minMaj=20,minMin=0},
}

-- ============================================================
-- BLOODLINES v7 (full list with karma and path effects)
-- ============================================================
XianData.BLOODLINES = {



	-- COMMON



	{id="mortal_blood",   name="Mortal Blood",    rarity="Common",    rarityColor=Color3.fromRGB(160,160,160), icon="凡", desc="No awakened bloodline. Every cultivator begins here.",  qiMult=0.00,    hpMult=0.00,    insightMult=0, karmaBonus=0},



	{id="stone_body",     name="Stone Body",      rarity="Common",    rarityColor=Color3.fromRGB(160,130,90),  icon="石體",desc="Hardy constitution, slow but unbreakable.",              qiMult=0.00, hpMult=0.00, insightMult=0, karmaBonus=0},



	{id="swift_vein",     name="Swift Vein",      rarity="Common",    rarityColor=Color3.fromRGB(180,220,255), icon="疾脈",desc="Fast meridians, slightly faster Qi circulation.",        qiMult=0.00, hpMult=0.00,    insightMult=0, karmaBonus=0},



	-- UNCOMMON



	{id="fire_blood",     name="Fire Blood",      rarity="Uncommon",  rarityColor=Color3.fromRGB(240,100,40),  icon="火血",desc="Bloodline touched by flame. Demon path synergy.",          qiMult=0.19, hpMult=0.10, insightMult=0, karmaBonus=-1, pathSynergy="demon"},



	{id="jade_pulse",     name="Jade Pulse",      rarity="Uncommon",  rarityColor=Color3.fromRGB(80,200,140),  icon="玉脈",desc="Steady jade energy. Human path synergy.",                  qiMult=0.19, hpMult=0.10, insightMult=0.15, karmaBonus=1, pathSynergy="human"},



	{id="iron_meridian",  name="Iron Meridian",   rarity="Uncommon",  rarityColor=Color3.fromRGB(180,180,200), icon="鐵脈",desc="Iron-hard meridians. Beast path synergy.",                 qiMult=0.19, hpMult=0.10, insightMult=0, karmaBonus=0, pathSynergy="beast"},



	-- RARE



	{id="dragon_vein",    name="Dragon Vein",     rarity="Rare",      rarityColor=Color3.fromRGB(255,140,0),   icon="龍脈",desc="Trace dragon bloodline. Qi surges on breakthroughs.",      qiMult=0.40, hpMult=0.25, insightMult=0.10, karmaBonus=0, breakthroughBonus=true},



	{id="phoenix_soul",   name="Phoenix Soul",    rarity="Rare",      rarityColor=Color3.fromRGB(255,80,40),   icon="凰魂",desc="Phoenix essence grants HP regen and fire cultivation.",    qiMult=0.40, hpMult=0.25, insightMult=0, karmaBonus=0, hpRegen=true},



	{id="void_born",      name="Void Born",       rarity="Rare",      rarityColor=Color3.fromRGB(120,60,200),  icon="虚生",desc="Born from the void. Huge Qi mult, karma corruption.",      qiMult=0.40, hpMult=0.25,    insightMult=0.20, karmaBonus=-3, pathSynergy="demon"},



	{id="formation_root", name="Formation Root",  rarity="Rare",      rarityColor=Color3.fromRGB(60,200,180),  icon="陣根",desc="Natural affinity for formations. Architect synergy.",      qiMult=0.40, hpMult=0.25, insightMult=0.25, karmaBonus=2, pathSynergy="architect"},



	{id="fate_thread",    name="Fate Thread",     rarity="Rare",      rarityColor=Color3.fromRGB(200,100,240), icon="命縷",desc="A thread of fate runs through this bloodline. Weaver synergy.", qiMult=0.40, hpMult=0.25, insightMult=0.30, karmaBonus=0, pathSynergy="weaver"},



	-- EPIC



	{id="celestial_blood",name="Celestial Blood", rarity="Epic",      rarityColor=Color3.fromRGB(200,180,255), icon="天血",desc="Heavenly bloodline. All stats elevated. Good karma.",      qiMult=0.56, hpMult=0.40, insightMult=0.40, karmaBonus=3},



	{id="demon_king_line",name="Demon King Line", rarity="Epic",      rarityColor=Color3.fromRGB(200,40,60),   icon="魔王脈",desc="Descended from a Demon King. Massive Qi, severe karma loss.", qiMult=0.56, hpMult=0.40, insightMult=0.10, karmaBonus=-5, pathSynergy="demon"},



	{id="heaven_root",    name="Heaven Root",     rarity="Epic",      rarityColor=Color3.fromRGB(255,240,180), icon="天根",desc="True Heaven Root  -  one in ten million awakens this.",      qiMult=0.56, hpMult=0.40, insightMult=0.50, karmaBonus=5},



	-- LEGENDARY



	{id="immortal_seed",  name="Immortal Seed",   rarity="Legendary", rarityColor=Color3.fromRGB(255,215,0),   icon="仙種",desc="A seed of immortality lies dormant within this blood.",    qiMult=1.09, hpMult=1.10, insightMult=0.80, karmaBonus=0, breakthroughBonus=true},



	{id="primordial_vein",name="Primordial Vein",  rarity="Legendary", rarityColor=Color3.fromRGB(255,255,200), icon="原脈",desc="Bloodline from before the world divided. Absolute.",       qiMult=1.09, hpMult=1.10, insightMult=1.00, karmaBonus=0},



	-- MYTHIC bloodlines
	{id="heaven_devourer", name="Heaven Devourer",  rarity="Mythic", rarityColor=Color3.fromRGB(180,60,255),  icon="吞天", desc="Blood that consumes heavenly qi directly. Realm breakthroughs accelerated.", qiMult=1.47, hpMult=1.80, insightMult=1.50, karmaBonus=0},
	{id="void_touched",    name="Void Touched",     rarity="Mythic", rarityColor=Color3.fromRGB(100,20,160),  icon="虛觸", desc="Touched by the void between realms. Qi output is immense.", qiMult=1.47, hpMult=1.80, insightMult=1.80, karmaBonus=-5},
	-- TRANSCENDENT bloodlines
	{id="heaven_fragment", name="Heaven Fragment", rarity="Transcendent", rarityColor=Color3.fromRGB(100,240,220), icon="天碎", desc="Fragment of heavenly qi in the blood. Cultivation accelerated.", qiMult=0.72, hpMult=0.60, insightMult=1.30, karmaBonus=0},
	{id="star_meridian",   name="Star Meridian",   rarity="Transcendent", rarityColor=Color3.fromRGB(180,200,255), icon="星脈", desc="Meridians aligned with stars. Insight gain doubled.", qiMult=0.72, hpMult=0.60, insightMult=1.50, karmaBonus=0},
	{id="dao_seed_blood",  name="Dao Seed",        rarity="Transcendent", rarityColor=Color3.fromRGB(160,255,180), icon="道種", desc="Dao seed in mortal blood. Grows per reincarnation.", qiMult=0.72, hpMult=0.60, insightMult=1.40, karmaBonus=3},
	-- CELESTIAL bloodlines
	{id="immortal_marrow", name="Immortal Marrow",  rarity="Celestial",    rarityColor=Color3.fromRGB(255,215,0),   icon="仙髓", desc="Marrow beyond mortality. Breakthroughs always succeed.", qiMult=0.93, hpMult=0.85, insightMult=1.60, karmaBonus=0},
	{id="heaven_dao_vein", name="Heaven Dao Vein",  rarity="Celestial",    rarityColor=Color3.fromRGB(240,240,180), icon="天道脈",desc="Veins carry heaven's will. Karma irrelevant.", qiMult=0.93, hpMult=0.85, insightMult=1.80, karmaBonus=10},
	-- DIVINE bloodlines
	{id="first_blood",     name="First Bloodline",  rarity="Divine",       rarityColor=Color3.fromRGB(255,240,120), icon="初血", desc="The first cultivator's blood. All path bonuses apply.", qiMult=2.00, hpMult=3.00, insightMult=3.00, karmaBonus=0},
	{id="void_origin",     name="Void Origin",       rarity="Divine",       rarityColor=Color3.fromRGB(200,180,255), icon="虛源", desc="Blood from before creation. Scales with reincarnations.", qiMult=2.00, hpMult=3.00, insightMult=2.50, karmaBonus=0},
}




-- ============================================================


-- CLANS v7 (full expanded list  -  already in XianSystems, mirrored here for reference)


-- Extended with Architect and Weaver synergy clans


-- ============================================================


-- Architect-synergy clans (formation focus)


XianData.EXTRA_CLANS = {

	{

		id="heaven_formation", name="Heaven Formation Clan", rarity="Rare",

		icon="陣", weaponType="staff",

		desc="Ancient formation masters. Their staff techniques carve qi arrays in the air.",

		qiMult=0.40, vitalMult=1.20, insightMult=1.20, karmaMod=2,

		martialSkills={"Array Strike","Formation Carve","Heaven Seal Step","Qi Grid","Sealing Blow"},

		specialAbility={name="Formation Genius", desc="Architect path Qi mult +15%", pathBonus="architect", bonus=0.15},

	},

	{

		id="void_thread", name="Void Thread Clan", rarity="Rare",

		icon="縷", weaponType="hidden",

		desc="Weavers of hidden qi threads. Attacks come from nowhere, tied to fate.",

		qiMult=0.40, vitalMult=1.20, insightMult=1.25, karmaMod=0,

		martialSkills={"Thread Pierce","Fate Bind","Invisible Hand","Soul Thread","Void Stitch"},

		specialAbility={name="Fate Weave", desc="Weaver path Qi mult +15%", pathBonus="weaver", bonus=0.15},

	},

	{

		id="sovereign_fist", name="Sovereign Fist Clan", rarity="Legendary",

		icon="皇拳", weaponType="fist",

		desc="Their fists carry the weight of a sovereign's will  -  each strike rewrites local laws.",

		qiMult=1.09, vitalMult=1.90, insightMult=1.10, karmaMod=0,

		martialSkills={"Emperor Strike","Law Shatter","Heaven Smash","Sovereign Stance","Dao Fist","Primal Command"},

		specialAbility={name="Sovereign Qi", desc="Every 20 cultivations, gain a free qi burst equal to 10x normal gain.", effect="sovereignBurst", burstEvery=20},

	},

	{

		id="heaven_sword", name="Heaven Sword Clan", rarity="Legendary",

		icon="天劍", weaponType="sword",

		desc="Their sword qi can split the clouds. Said to descend from a heavenly sword immortal.",

		qiMult=1.09, vitalMult=1.90, insightMult=1.30, karmaMod=0,

		martialSkills={"Heaven Slash","Cloud Splitter","Sword Domain","Immortal Edge","Sky Pierce","Dao of the Sword"},

		specialAbility={name="Heaven Sword Qi", desc="Every cultivate has 5% chance to double Qi gain.", effect="swordDouble", chance=0.05},

	},

	{

		id="primordial_body", name="Primordial Body Clan", rarity="Legendary",

		icon="原體", weaponType="body",

		desc="A bloodline so ancient their body IS the weapon. No techniques needed  -  pure force.",

		qiMult=1.09, vitalMult=1.90, insightMult=1.0, karmaMod=0,

		martialSkills={"Primordial Slam","Law Crush","Heaven Stomp","Absolute Defense","Origin Strike","Null Void"},

		specialAbility={name="Primordial Physique", desc="HP max +200 flat. HP regen each cultivate.", effect="primordialRegen", hpFlat=200, hpRegenPerCult=5},

	},

}


-- ============================================================

-- UPDATE LOG (all versions)

-- ============================================================

XianData.UPDATE_LOG = {
	{version="v10.0", date="2026-05-01", title="The Sealed Throne", changes={
		"MAJOR: Complete story overhaul — 144 story nodes across 12 acts with 7 diverging Act 2 paths",
		"NEW: The Sealed Throne — main neutral storyline (Acts I-XII) now fully written and connected",
		"NEW: Act 2 — 7 diverging paths: Merchant Road, Sect Wars, Ruins Scholar, Cursed Village, Peak Ascetic, Demon Market, Falling City",
		"NEW: Act 3 — 4 convergence nodes at the crossroads before the Throne (investigation, heir revelation, the night, morning decision)",
		"NEW: Physique Events — permanent buffs/debuffs from story choices: All-Element Channeling, Demon Core Integration, Scorched Qi Pathways",
		"NEW: Quest System — story-triggered quests, sect quests, turn-based RPG combat with difficulty ratings",
		"NEW: Inventory Tab — item grid with filter, viewport character model, equip/use directly",
		"NEW: Story Flow Tab — visual branching tree showing your story path (nodes hidden until reached)",
		"NEW: Inventory persists across sessions — items from quests/story saved properly",
		"FIX: Cultivate button always resets — no more getting stuck in cooldown state",
		"FIX: Element reroll now displays result correctly on all rerolls (not just first)",
		"FIX: Spin animation only plays on first roll — rerolls show instant reveal",
		"FIX: Quest tab only refreshes when opened, not every heartbeat — no more glitch",
		"FIX: Karma correctly starts at 0 for all new players",
		"BALANCE: Two-tier Qi curve — major realm gaps are now 10-30x larger than minor stage gaps",
		"BALANCE: Vitality (HP) follows same exponential as Qi — increases every minor stage",
		"BALANCE: ATK accounts for bloodline, clan, element, and weapon multipliers",
		"UI: Bloodline and Elements tabs completely redesigned — cleaner rarity grid with bar chart",
		"UI: Cultivate tab stat block added — shows Realm, Qi, Mult Rate, Vitality, ATK, Active Boost",
		"UI: Story flow tab redesigned to match branching tree layout",
		"UI: All tab headers cleaned up, version bumped to v10.0",
	}},
	{version="v7.0", date="2026-03-13", title="The Five Paths Update", changes={
		"Added Architect Path  -  tactical formation cultivation (unlock: 3 reincs)",
		"Added Weaver Path  -  soul and fate manipulation (unlock: 5 reincs)",
		"All 10 two-path hybrid combos added",
		"All 10 three-path + 5 four-path + 1 five-path combinations added",
		"15 new elements added: Sword Qi, Fist Qi, Spear Qi, Sabre Qi, Bow Qi, Staff Qi, Hidden Qi, Dual Harmony Qi, Body Tempering Qi, Whip Qi, Slaughter Qi, Soul Qi, Fate Qi, Heaven Sword Qi, Void Fist Qi",
		"New Architect/Weaver synergy clans: Heaven Formation Clan, Void Thread Clan",
		"Legendary clans added: Sovereign Fist Clan, Heaven Sword Clan, Primordial Body Clan",
		"Income upgrade system added (15 upgrades across 5 tiers)",
		"12 sect jobs added with realm unlock requirements",
		"Leaderboard system: Top Donators (donation gamepasses only), Highest Reincarnation, Highest Realm",
		"Update Log tab added",
		"Tab bar moved to top of screen  -  prominent and always visible",
		"Gamepasses: Element Pity, Element Resonance, Ancestral Power, Bloodline Awakening, Bloodline Surge",
		"Donation gamepasses: Supporter (99R), Patron (299R), Benefactor (799R), Celestial Patron (1999R)",
	}},
	{version="v6.0", date="2026-03-13", title="Clans and Bloodlines Update", changes={
		"Full clan system: 15+ clans across 5 rarities with weapon-type martial skills",
		"Bloodline system with Qi, HP, Insight, and Karma modifiers",
		"Clan special abilities on Legendary/Mythic clans",
		"16-tab GUI: cultivate, story, jobs, upgrades, external, alchemy, abode, garden, artifact, quest, sect, gacha, reincarnation, reinctree, clan, bloodline",
		"Gacha collection tab with element inventory display",
		"Clan and bloodline UI fully implemented",
	}},
	{version="v5.0", date="2026-03-13", title="Gacha and Reincarnation Update", changes={
		"Elements gacha: 20 world elements across 5 rarities (50 Robux per roll)",
		"Reincarnation system: access at Immortal Major 6 Stage III",
		"Each reincarnation adds permanent base multiplier",
		"Hybrid path system: choose different paths across reincarnations",
		"Reincarnation Upgrade Tree: 10 nodes across 4 tiers",
		"Quality of Life cultivation comments: 70 total (10 per major realm)",
	}},
	{version="v4.0", date="2026-03-13", title="Cultivation Overhaul", changes={
		"7 major realms: Mortal Shell, Awakened Body, Condensed Qi, Golden Core, Nascent Soul, Spirit Refining, Immortal",
		"5 minor stages per major realm",
		"Beast, Demon, Human path system with different Qi gains and effects",
		"Sect system with ranks and multipliers",
		"Artifacts, quests, alchemy, abode, and garden systems",
	}},
}

-- ============================================================
-- SECTS v8 (5 per path, buffs and debuffs)
-- lock=true means requires that path to join
-- SECTS v8 (5 per path, buffs and debuffs)
-- lock=true means requires that path to join
-- ============================================================
XianData.SECTS = {
	-- DEMON PATH SECTS
	{id="blood_devil",    name="Blood Devil Sect",    path="demon",  icon="血魔", lock=false,
	 desc="Embrace carnage. Qi x1.60, karma -1 per cultivate. Breakthrough gives +10% bonus Qi to next stage.",
	 buffs={"Qi x1.60","Breakthrough Qi carry +10%"}, debuffs={"Karma -1 per cultivate"},
	 qiMult=1.60, karmaDrain=1, breakthroughCarry=0.10, rankMult={1.0,1.4,1.8,2.4,3.2}},
	{id="void_abyss",     name="Void Abyss Sect",     path="demon",  icon="虛淵", lock=false,
	 desc="Cultivate in pure darkness. Qi x1.50, HP max -15%, talent roll floor +500.",
	 buffs={"Qi x1.50","Talent roll +500"}, debuffs={"HP max -15%"},
	 qiMult=1.50, hpMult=0.85, talentFlat=500, rankMult={1.0,1.3,1.7,2.2,3.0}},
	{id="slaughter_dao",  name="Slaughter Dao Sect",  path="demon",  icon="殺道", lock=false,
	 desc="The Dao of killing. Qi x1.80, karma -2 per cultivate. Spirit Stone gain +20%.",
	 buffs={"Qi x1.80","Spirit Stone gain +20%"}, debuffs={"Karma -2 per cultivate"},
	 qiMult=1.80, karmaDrain=2, ssGainMult=1.20, rankMult={1.0,1.5,2.0,2.8,4.0}},
	{id="devil_emperor",  name="Devil Emperor Sect",  path="demon",  icon="魔皇", lock=false,
	 desc="Rule through fear. Qi x2.00, sect rank mult x1.5, karma -3 per breakthrough.",
	 buffs={"Qi x2.00","Sect rank mult x1.5"}, debuffs={"Karma -3 per breakthrough"},
	 qiMult=2.00, karmaDrainBreak=3, rankMult={1.0,1.6,2.2,3.0,5.0}},
	{id="chaos_devil",    name="Chaos Devil Sect",    path="demon",  icon="混魔", lock=false,
	 desc="Chaos begets power. Qi averages +15%, 20% chance of x2 Qi proc each cultivate.",
	 buffs={"Average Qi +15%","Chaos proc: x2 Qi (20%)"}, debuffs={"Qi gain variance (+/-50%)"},
	 qiMult=1.45, chaosProc=0.20, rankMult={1.0,1.4,1.9,2.6,3.8}},

	-- BEAST PATH SECTS
	{id="iron_fang",      name="Iron Fang Sect",      path="beast",  icon="鐵牙", lock=false,
	 desc="Train the body as a weapon. Body training speed x1.30, HP max +20%, Qi x1.40.",
	 buffs={"Body training speed x1.30","HP max +20%","Qi x1.40"}, debuffs={"Spirit Stone gain -10%"},
	 qiMult=1.40, bodyMult=1.30, hpMult=1.20, ssPenalty=0.90, rankMult={1.0,1.3,1.7,2.2,3.0}},
	{id="wild_hunt",      name="Wild Hunt Sect",       path="beast",  icon="野獵", lock=false,
	 desc="Prey and predator. Qi x1.45, element reroll chance +1 every 5 reincarnations.",
	 buffs={"Qi x1.45","Element reroll bonus per reinc"}, debuffs={"Karma never gained from good deeds"},
	 qiMult=1.45, coreBuffMult=1.50, rankMult={1.0,1.3,1.8,2.4,3.2}},
	{id="primal_roar",    name="Primal Roar Sect",     path="beast",  icon="原吼", lock=false,
	 desc="Channel the primal scream. Qi x1.60, HP regen +10 per cultivate tick.",
	 buffs={"Qi x1.60","HP regen +10 per cultivate"}, debuffs={"Spirit Stone gain -15%"},
	 qiMult=1.60, hpRegen=10, ssPenalty=0.85, rankMult={1.0,1.4,1.9,2.5,3.5}},
	{id="ancient_beast",  name="Ancient Beast Sect",   path="beast",  icon="古獸", lock=false,
	 desc="Inherit ancient monster power. Qi x1.50, HP max +25%, karma -0.5 per cultivate.",
	 buffs={"Qi x1.50","HP max +25%"}, debuffs={"Karma -0.5 per cultivate"},
	 qiMult=1.50, hpMult=1.25, karmaDrain=0.5, rankMult={1.0,1.5,2.0,2.8,4.2}},
	{id="heaven_beast",   name="Heaven Beast Sect",    path="beast",  icon="天獸", lock=false,
	 desc="Transcend mortal beast limits. Qi x1.55, talent roll +300, ATK mult +15%.",
	 buffs={"Qi x1.55","Talent roll +300","ATK +15%"}, debuffs={"HP max -10%"},
	 qiMult=1.55, talentFlat=300, atkBoost=0.15, hpMult=0.90, rankMult={1.0,1.4,2.0,2.8,4.0}},

	-- HUMAN PATH SECTS
	{id="jade_heart",     name="Jade Heart Sect",      path="human",  icon="玉心", lock=false,
	 desc="Cultivate virtue. Karma +1 per cultivate, Qi x1.10, Spirit Stone gain +15%.",
	 buffs={"Karma +1 per cultivate","Spirit Stone gain +15%","Qi x1.10"}, debuffs={},
	 qiMult=1.10, karmaGain=1, ssGainMult=1.15, rankMult={1.0,1.2,1.5,1.9,2.8}},
	{id="heavenly_dao",   name="Heavenly Dao Sect",    path="human",  icon="天道", lock=false,
	 desc="Follow heaven's laws. Qi x1.40, karma +0.5 per cultivate, breakthrough bonus Qi +20%.",
	 buffs={"Qi x1.40","Karma +0.5 per cultivate","Breakthrough Qi carry +20%"}, debuffs={"Breakthrough requires Karma >= 10"},
	 qiMult=1.40, karmaGain=0.5, breakthroughKarmaReq=10, breakthroughCarry=0.20, rankMult={1.0,1.3,1.7,2.2,3.0}},
	{id="seven_stars",    name="Seven Stars Sect",     path="human",  icon="七星", lock=false,
	 desc="Align with heaven. Qi x1.20, talent roll +200, Spirit Stone gain +25%.",
	 buffs={"Qi x1.20","Talent roll +200","Spirit Stone +25%"}, debuffs={},
	 qiMult=1.20, talentFlat=200, ssGainMult=1.25, rankMult={1.0,1.3,1.8,2.4,3.5}},
	{id="mortal_saint",   name="Mortal Saint Sect",    path="human",  icon="聖人", lock=false,
	 desc="Achieve sainthood. Qi x1.55, karma +2 per cultivate. Qi mult halved if karma < 0.",
	 buffs={"Qi x1.55","Karma +2 per cultivate"}, debuffs={"Qi mult x0.5 if karma goes negative"},
	 qiMult=1.55, karmaGain=2, karmaLock=true, rankMult={1.0,1.4,1.9,2.6,3.8}},
	{id="iron_will",      name="Iron Will Sect",       path="human",  icon="鐵意", lock=false,
	 desc="Perseverance above all. Qi doubles below 50% Qi bar. HP +30%, ATK +10%.",
	 buffs={"Qi x2 below 50% Qi","HP +30%","ATK +10%"}, debuffs={"Spirit Stone gain -10%"},
	 qiMult=1.35, lowQiDouble=true, hpMult=1.30, atkBoost=0.10, ssPenalty=0.90, rankMult={1.0,1.3,1.8,2.3,3.3}},

	-- ARCHITECT PATH SECTS (locked to architect)
	{id="void_array",     name="Void Array Sect",      path="architect", icon="虛陣", lock=true,
	 desc="Masters of spatial formations. Qi x1.65, talent roll +300, ATK +20%.",
	 buffs={"Qi x1.65","Talent roll +300","ATK +20%"}, debuffs={"HP max -10%"},
	 qiMult=1.65, talentFlat=300, atkBoost=0.20, hpMult=0.90, rankMult={1.0,1.5,2.0,2.8,4.5}},
	{id="heaven_seal",    name="Heaven Seal Sect",     path="architect", icon="天封", lock=true,
	 desc="Seal the laws of heaven. Qi x1.55, breakthrough speed +20%, Spirit Stone +15%.",
	 buffs={"Qi x1.55","Breakthrough speed +20%","Spirit Stone +15%"}, debuffs={"Karma -0.5 per cultivate"},
	 qiMult=1.55, breakthroughBoost=0.20, ssGainMult=1.15, karmaDrain=0.5, rankMult={1.0,1.4,2.0,2.8,4.2}},
	{id="grand_array",    name="Grand Array Sect",     path="architect", icon="大陣", lock=true,
	 desc="The grandest formation school. Qi x1.75, talent roll +200, ATK +25%.",
	 buffs={"Qi x1.75","Talent roll +200","ATK +25%"}, debuffs={"HP max -10%"},
	 qiMult=1.75, talentFlat=200, atkBoost=0.25, hpMult=0.90, rankMult={1.0,1.6,2.2,3.2,5.0}},
	{id="dao_formation",  name="Dao Formation Sect",   path="architect", icon="道陣", lock=true,
	 desc="Formations that touch the Dao. Qi x1.45, all body training +10%, Spirit Stone +20%.",
	 buffs={"Qi x1.45","Body training +10%","Spirit Stone +20%"}, debuffs={},
	 qiMult=1.45, bodyMult=1.10, ssGainMult=1.20, rankMult={1.0,1.5,2.1,3.0,5.0}},
	{id="sky_pillar",     name="Sky Pillar Sect",      path="architect", icon="天柱", lock=true,
	 desc="Pillars reaching heaven. Qi x1.35, HP max +30%, karma +0.5 per cultivate.",
	 buffs={"Qi x1.35","HP max +30%","Karma +0.5"}, debuffs={},
	 qiMult=1.35, hpMult=1.30, karmaGain=0.5, rankMult={1.0,1.3,1.8,2.5,4.0}},

	-- WEAVER PATH SECTS (locked to weaver)
	{id="fate_loom",      name="Fate Loom Sect",       path="weaver",  icon="命機", lock=true,
	 desc="Weave fate threads. Qi x1.30, karma luck effect +20%, talent roll +200.",
	 buffs={"Qi x1.30","Karma luck +20%","Talent roll +200"}, debuffs={"HP max -5%"},
	 qiMult=1.30, karmaLuckBoost=0.20, talentFlat=200, hpMult=0.95, rankMult={1.0,1.5,2.0,2.8,4.5}},
	{id="soul_tapestry",  name="Soul Tapestry Sect",   path="weaver",  icon="魂織", lock=true,
	 desc="Weave soul strands. Qi x1.25, Spirit Stone +20%, element reroll chance x2.",
	 buffs={"Qi x1.25","Spirit Stone +20%","Element reroll x2"}, debuffs={"Karma -0.5 per cultivate"},
	 qiMult=1.25, ssGainMult=1.20, karmaDrain=0.5, eRerollMult=2, rankMult={1.0,1.4,1.9,2.7,4.2}},
	{id="void_weaver",    name="Void Weaver Sect",     path="weaver",  icon="虛織", lock=true,
	 desc="Weave through the void. Qi x1.45, talent roll +400, ATK +20%.",
	 buffs={"Qi x1.45","Talent roll +400","ATK +20%"}, debuffs={"HP max -20%"},
	 qiMult=1.45, talentFlat=400, atkBoost=0.20, hpMult=0.80, rankMult={1.0,1.6,2.3,3.3,5.5}},
	{id="heaven_needle",  name="Heaven Needle Sect",   path="weaver",  icon="天針", lock=true,
	 desc="Pierce heaven. Qi x1.35, breakthrough speed +25%, Spirit Stone +15%.",
	 buffs={"Qi x1.35","Breakthrough speed +25%","Spirit Stone +15%"}, debuffs={},
	 qiMult=1.35, breakthroughBoost=0.25, ssGainMult=1.15, rankMult={1.0,1.5,2.1,3.0,5.0}},
	{id="eternal_thread", name="Eternal Thread Sect",  path="weaver",  icon="永縷", lock=true,
	 desc="Threads lasting through reincarnation. Qi x1.50, sect rank preserved through NIRVANA.",
	 buffs={"Qi x1.50","Sect rank preserved through NIRVANA"}, debuffs={"Karma -1 per cultivate"},
	 qiMult=1.50, karmaDrain=1, nirvanaKeepRank=true, rankMult={1.0,1.7,2.5,3.5,6.0}},
}

-- ============================================================
-- CONSTITUTIONS — special body refinements from story encounters
-- Persist through reincarnation. Stack with each other.
-- qiMult   = additive bonus into recalcMult addSum (e.g. 2.0 = +2x qi)
-- atkMult  = multiplicative ATK bonus
-- hpMult   = multiplicative HP max bonus
-- source   = which story flag grants this
-- ============================================================
XianData.CONSTITUTIONS = {
	-- Granted by: purify_body story step (fortunate encounter, outskirts path)
	{id="purified_meridians",   name="Purified Meridians",
	 desc="Your meridians were cleansed of all impurities. Qi flows without resistance.",
	 qiMult=2.0, atkMult=1.0,  hpMult=1.0,  rarity="Rare",    icon="◈",
	 source="story_purify_body"},
	-- Granted by: body_reforge story step (fortunate encounter, ravine path)
	{id="reforged_physique",    name="Reforged Physique",
	 desc="Your body was broken down to its essence and rebuilt. A second foundation stronger than the first.",
	 qiMult=1.5, atkMult=1.5,  hpMult=1.3,  rarity="Epic",    icon="◉",
	 source="story_body_reforge"},
	-- Granted by: ancient_spring story step (beast path, river variant)
	{id="beast_blood_awakening",name="Beast Blood Awakening",
	 desc="An ancient beast spring ran through your veins. Wild Qi multiplied.",
	 qiMult=3.0, atkMult=1.3,  hpMult=1.2,  rarity="Epic",    icon="◆",
	 source="story_beast_spring"},
	-- Granted by: hv_heal choice leading to grateful sage encounter
	{id="pure_healing_core",    name="Pure Healing Core",
	 desc="A grateful sage refined your core in gratitude. Your body regenerates faster and cultivates purer Qi.",
	 qiMult=1.5, atkMult=1.0,  hpMult=1.5,  rarity="Rare",    icon="◇",
	 source="story_sage_gratitude"},
	-- Granted by: temple_enlightenment (human path, temple arrival)
	{id="enlightened_mind",     name="Enlightened Mind",
	 desc="The ancient temple's formations refined your mind. Insight flows freely and Qi doubles.",
	 qiMult=2.5, atkMult=1.0,  hpMult=1.0,  rarity="Rare",    icon="◎",
	 source="story_temple_enlighten"},
	-- Granted by: consuming the ravine's dark energy (demon path)
	{id="dark_core_infusion",   name="Dark Core Infusion",
	 desc="You consumed the ravine's shadow essence. Power at a cost — karma bleeds but Qi roars.",
	 qiMult=4.0, atkMult=1.8,  hpMult=0.85, rarity="Legendary", icon="◈",
	 source="story_ravine_consume"},
}

-- ============================================================
-- STORY CONSEQUENCES — what happens when a specific story choice or variant is taken
-- Applied in the story render callback, stored in G.flags.
-- type = "sect_pact"     → randomly assign a sect of that path, lock it, apply pact bonus
-- type = "constitution"  → grant a constitution by id
-- type = "both"          → both of the above
-- ============================================================
XianData.STORY_CONSEQUENCES = {
	-- dv_pact: Strike a pact with a dark sect
	{flag="dv_pact", type="sect_pact", path="demon",
	 pactDesc="Your pact with the dark sect is sealed in blood. You cannot leave until you betray them or are reborn.",
	 pactQiBonus=0.3,      -- +30% on top of normal sect qiMult
	 pactDebuffReduction=0.5,  -- debuffs are half as severe while pact is active
	 unlockFlag="story_betray_sect"},  -- flag that frees them later in story

	-- hv_heal: Offer healing → grateful sage grants Pure Healing Core constitution
	{flag="hv_heal", type="constitution", constitutionId="pure_healing_core"},

	-- hv_temple / temple_arrive: enlightenment at the temple
	{flag="story_temple_enlighten", type="constitution", constitutionId="enlightened_temple"},

	-- bv_river: Following the beast spring
	{flag="bv_river", type="constitution", constitutionId="beast_blood_awakening"},

	-- dv_suffer: Enter cursed ruins → dark core infusion from ravine energy
	{flag="dv_suffer", type="constitution", constitutionId="dark_core_infusion"},
}

-- ============================================================
-- DEMONIC ELEMENTS (demon path ONLY - replaces normal elements for demons)
-- Corrupt variants of every base element + higher rarities
-- Demons ONLY see these, not the regular element pool
-- ============================================================
XianData.DEMONIC_ELEMENTS = {

	-- Corrupt Common variants

	{id="cursed_earth",   name="Cursed Earth",    rarity="Common",      rarityColor=Color3.fromRGB(100,60,20),   icon="咒土", stat="qi",     bonus=8,    multBonus=75,   dmgMult=1.5, desc="Earth rotted by demonic qi. Feeds on decay.", isCorrupt=true},
	{id="blight_wood",    name="Blight Wood",      rarity="Common",      rarityColor=Color3.fromRGB(60,80,20),    icon="枯木", stat="insight",bonus=3,    multBonus=75,   dmgMult=1.5, desc="Rot-wood that grows from demonic energy.", isCorrupt=true},
	{id="soul_wind",      name="Soul Wind",         rarity="Common",      rarityColor=Color3.fromRGB(120,100,140),icon="魂風", stat="qi",     bonus=6,    multBonus=75,   dmgMult=1.5, desc="Wind that tears souls from the living.", isCorrupt=true},
	{id="ash_sand",       name="Ash Sand",          rarity="Common",      rarityColor=Color3.fromRGB(140,120,100),icon="灰沙", stat="qi",     bonus=7,    multBonus=75,   dmgMult=1.5, desc="Sand made of the ashes of the damned.", isCorrupt=true},

	-- Corrupt Uncommon variants

	{id="hellfire",       name="Hellfire",          rarity="Uncommon",    rarityColor=Color3.fromRGB(255,60,0),   icon="獄火", stat="qi",     bonus=18,   multBonus=185,  dmgMult=2,   desc="Fire tainted by the underworld.", isCorrupt=true},
	{id="abyssal_water",  name="Abyssal Water",     rarity="Uncommon",    rarityColor=Color3.fromRGB(0,30,180),   icon="淵水", stat="qi",     bonus=18,   multBonus=185,  dmgMult=2,   desc="Water from the deepest abyss.", isCorrupt=true},
	{id="poison_ice",     name="Poison Ice",         rarity="Uncommon",    rarityColor=Color3.fromRGB(100,200,160),icon="毒冰", stat="qi",     bonus=16,   multBonus=185,  dmgMult=2,   desc="Ice laced with lethal toxin.", isCorrupt=true},
	{id="cursed_thunder", name="Cursed Thunder",     rarity="Uncommon",    rarityColor=Color3.fromRGB(200,80,255), icon="咒雷", stat="insight",bonus=5,    multBonus=185,  dmgMult=2,   desc="Lightning blessed by a devil god.", isCorrupt=true},
	{id="death_mist",     name="Death Mist",         rarity="Uncommon",    rarityColor=Color3.fromRGB(140,100,160),icon="死霧", stat="insight",bonus=5,    multBonus=185,  dmgMult=2,   desc="Mist that erases the boundary between life and death.", isCorrupt=true},

	-- Corrupt Rare variants

	{id="death_wind",     name="Death Wind",         rarity="Rare",        rarityColor=Color3.fromRGB(120,180,100),icon="死風", stat="qi",     bonus=30,   multBonus=520,  dmgMult=2,   desc="Wind that carries the breath of death.", isCorrupt=true},
	{id="void_dark",      name="Dark Void",           rarity="Rare",        rarityColor=Color3.fromRGB(60,20,100),  icon="暗虛", stat="qi",     bonus=28,   multBonus=520,  dmgMult=2,   desc="Void swallowed by demonic corruption.", isCorrupt=true},
	{id="demon_star",     name="Demon Star",           rarity="Rare",        rarityColor=Color3.fromRGB(160,80,160), icon="魔星", stat="insight",bonus=8,    multBonus=520,  dmgMult=2,   desc="Light from a dying star consumed by demons.", isCorrupt=true},
	{id="blood_earth",    name="Blood Earth",          rarity="Rare",        rarityColor=Color3.fromRGB(160,20,20),  icon="血土", stat="qi",     bonus=30,   multBonus=520,  dmgMult=2,   desc="Earth soaked in the blood of countless slain.", isCorrupt=true},

	-- Corrupt Epic variants

	{id="soul_earth",     name="Soul Earth",           rarity="Epic",        rarityColor=Color3.fromRGB(150,80,20),  icon="魂土", stat="hp",     bonus=200,  multBonus=1125, dmgMult=2,   desc="Earth soaked in ancient demonic blood. Immovable.", isCorrupt=true},
	{id="demon_dragon",   name="Demon Dragon Qi",      rarity="Epic",        rarityColor=Color3.fromRGB(200,60,0),   icon="魔龍", stat="qi",     bonus=50,   multBonus=1125, dmgMult=2.5, desc="Dragon qi corrupted by demonic essence.", isCorrupt=true},
	{id="infernal_phoenix",name="Infernal Phoenix",    rarity="Epic",        rarityColor=Color3.fromRGB(220,40,80),  icon="獄凰", stat="qi",     bonus=45,   multBonus=1125, dmgMult=2.5, desc="A phoenix reborn in hellfire rather than light.", isCorrupt=true},

	-- Corrupt Transcendent variants

	{id="void_shadow",    name="Void Shadow",          rarity="Transcendent",rarityColor=Color3.fromRGB(80,0,120),   icon="虛影", stat="qi",     bonus=80,   multBonus=2450, dmgMult=3,   desc="Shadow existing between dimensions.", isCorrupt=true},
	{id="demon_aether",   name="Demon Aether",         rarity="Transcendent",rarityColor=Color3.fromRGB(140,60,180), icon="魔靈", stat="insight",bonus=12,   multBonus=2450, dmgMult=3,   desc="Corrupted refined essence. Raw demonic power.", isCorrupt=true},

	-- Corrupt Celestial variants

	{id="fallen_tao",     name="Fallen Tao",           rarity="Celestial",   rarityColor=Color3.fromRGB(180,80,255), icon="墮道", stat="hp",     bonus=400,  multBonus=6843, dmgMult=3.5, desc="The Tao fallen into corruption. Inverted truth.", isCorrupt=true},
	{id="death_nirvana",  name="Death Nirvana",        rarity="Celestial",   rarityColor=Color3.fromRGB(100,200,200),icon="死涅", stat="insight",bonus=15,   multBonus=6843, dmgMult=3.5, desc="Dissolution without rebirth. The ending truth.", isCorrupt=true},

	-- Corrupt Legendary variants

	{id="demon_creation_spark",name="Demon Spark",       rarity="Legendary",   rarityColor=Color3.fromRGB(180,80,20),   icon="魔創", stat="qi",     bonus=150,  multBonus=14893, dmgMult=3.5, desc="Creation energy consumed by demonic fire. Forges without mercy.", isCorrupt=true},
	{id="void_abyss",         name="Void Abyss",          rarity="Legendary",   rarityColor=Color3.fromRGB(40,0,80),     icon="淵虛", stat="hp",     bonus=600,  multBonus=14893, dmgMult=3.5, desc="The abyss gazes back. Hatred of existence crystallized.", isCorrupt=true},
	{id="blood_nirvana",      name="Blood Nirvana",        rarity="Legendary",   rarityColor=Color3.fromRGB(160,20,60),   icon="血涅", stat="qi",     bonus=180,  multBonus=14893, dmgMult=3.5, desc="Nirvana corrupted  -  rebirth as destruction rather than transcendence.", isCorrupt=true},

	-- Corrupt Mythic variants

	{id="demon_heaven_will",  name="Demon Heaven's Will",  rarity="Mythic",      rarityColor=Color3.fromRGB(160,60,0),    icon="魔天", stat="hp",     bonus=1000, multBonus=90620, dmgMult=4.5, desc="Heaven's will inverted. The universe ordered to destroy itself.", isCorrupt=true},
	{id="fallen_dao_root",    name="Fallen Dao Root",       rarity="Mythic",      rarityColor=Color3.fromRGB(100,0,60),    icon="墮道根",stat="qi",     bonus=800,  multBonus=90620, dmgMult=5,   desc="The root of the Tao ripped and poisoned with demonic qi.", isCorrupt=true},

	-- Corrupt Divine variants

	{id="primordial_chaos",name="Primordial Chaos",   rarity="Divine",      rarityColor=Color3.fromRGB(255,200,0),  icon="初混", stat="qi",     bonus=1200, multBonus=1500000, dmgMult=5,   desc="The first chaos before creation. Pure destructive power.", isCorrupt=true},
	{id="annihilation_dark",name="Dark Annihilation", rarity="Divine",      rarityColor=Color3.fromRGB(60,0,20),    icon="暗滅", stat="hp",     bonus=2000, multBonus=1500000, dmgMult=6,   desc="The element of total unmaking. Nothing survives.", isCorrupt=true},
}


-- ============================================================

-- WEAPONS v8 (rollable in Elements tab, same gacha as elements)

-- All clans have a weapon specialty (weaponType)

-- ============================================================

-- RARITY COLORS (shared by all gacha systems)

XianData.RARITY_COLORS = {
	Common   = Color3.fromRGB(180,180,180),
	Uncommon = Color3.fromRGB(80,200,120),
	Rare     = Color3.fromRGB(80,140,255),
	Epic     = Color3.fromRGB(180,80,255),
	Legendary= Color3.fromRGB(255,180,40),
	Mythic   = Color3.fromRGB(255,60,160),
}

-- WEAPONS  -  5-7 per tier, basic weapons Common, variants/new weapons rarer
-- multBonus halved from original values
XianData.WEAPONS = {

	-- COMMON (fists/basic unarmed + simplest weapons)

	{id="fist",         name="Bare Fist",        rarity="Common",   rarityColor=Color3.fromRGB(180,180,180), icon="拳", weaponType="fist",   multBonus=10,   hpBonus=30,  desc="Body is the weapon. Qi x1.03 + HP +30."},

	{id="sword",        name="Iron Sword",        rarity="Common",   rarityColor=Color3.fromRGB(180,180,180), icon="劍", weaponType="sword",  multBonus=10,   desc="The balanced weapon. Qi x1.03."},

	{id="spear",        name="Short Spear",       rarity="Common",   rarityColor=Color3.fromRGB(180,180,180), icon="槍", weaponType="spear",  multBonus=10,   desc="Reach and thrust. Qi x1.03."},

	{id="dagger",       name="Dagger",            rarity="Common",   rarityColor=Color3.fromRGB(180,180,180), icon="匕", weaponType="dagger", multBonus=10,   desc="Quick and close. Qi x1.03."},

	{id="staff",        name="Wooden Staff",      rarity="Common",   rarityColor=Color3.fromRGB(180,180,180), icon="棍", weaponType="staff",  multBonus=10,   desc="Spinning force. Qi x1.03."},

	{id="saber",        name="Iron Saber",        rarity="Common",   rarityColor=Color3.fromRGB(180,180,180), icon="刀", weaponType="sabre",  multBonus=10,   desc="Swift and aggressive. Qi x1.03."},

	{id="club",         name="Stone Club",        rarity="Common",   rarityColor=Color3.fromRGB(180,180,180), icon="棒", weaponType="blunt",  multBonus=10,   hpBonus=20,  desc="Brute force. Qi x1.03 + HP +20."},

	-- UNCOMMON (named variants of basics, bows, whips)

	{id="steel_sword",  name="Steel Longsword",   rarity="Uncommon", rarityColor=Color3.fromRGB(80,200,120),  icon="鋼劍",weaponType="sword",  multBonus=29,   desc="A longer, sharper blade. Qi x1.06."},

	{id="steel_spear",  name="Steel Spear",       rarity="Uncommon", rarityColor=Color3.fromRGB(80,200,120),  icon="鋼槍",weaponType="spear",  multBonus=29,   hpBonus=15,  desc="Reinforced shaft. Qi x1.06 + HP +15."},

	{id="twin_daggers", name="Twin Daggers",       rarity="Uncommon", rarityColor=Color3.fromRGB(80,200,120),  icon="双匕",weaponType="dual",   multBonus=29,   desc="Dual concealed blades. Qi x1.07."},

	{id="bow",          name="Hunting Bow",        rarity="Uncommon", rarityColor=Color3.fromRGB(80,200,120),  icon="弓", weaponType="bow",    multBonus=29,   insightBonus=3, desc="Distance and precision. Qi x1.06 + Insight +3."},

	{id="whip",         name="Leather Whip",       rarity="Uncommon", rarityColor=Color3.fromRGB(80,200,120),  icon="鞭", weaponType="whip",   multBonus=29,   desc="Flexible reach. Qi x1.06."},

	{id="hook_sword",   name="Hook Sword",         rarity="Uncommon", rarityColor=Color3.fromRGB(80,200,120),  icon="鈎劍",weaponType="sword",  multBonus=29,   desc="Trapping and cutting in one. Qi x1.07."},

	-- RARE (qi-infused variants, exotic weapon types)

	{id="qi_blade",     name="Qi-Infused Blade",  rarity="Rare",     rarityColor=Color3.fromRGB(80,140,255),  icon="气劍",weaponType="sword",  multBonus=99,  desc="Blade channels inner Qi. Qi x1.10."},

	{id="flame_spear",  name="Flame Spear",        rarity="Rare",     rarityColor=Color3.fromRGB(80,140,255),  icon="炎槍",weaponType="spear",  multBonus=99,  hpBonus=30,  desc="Fire-tempered point. Qi x1.10 + HP +30."},

	{id="iron_fist",    name="Iron Fist Gauntlets",rarity="Rare",     rarityColor=Color3.fromRGB(80,140,255),  icon="鐵拳",weaponType="fist",   multBonus=99,  hpBonus=60,  desc="Iron-reinforced fists. Qi x1.10 + HP +60."},

	{id="long_bow",     name="War Bow",            rarity="Rare",     rarityColor=Color3.fromRGB(80,140,255),  icon="長弓",weaponType="bow",    multBonus=99,  insightBonus=6, desc="Heavy draw weight. Qi x1.10 + Insight +6."},

	{id="chain_whip",   name="Chain Whip",         rarity="Rare",     rarityColor=Color3.fromRGB(80,140,255),  icon="鏈鞭",weaponType="whip",   multBonus=99,  desc="Iron links on leather. Qi x1.10."},

	{id="hidden_needles",name="Poison Needles",    rarity="Rare",     rarityColor=Color3.fromRGB(80,140,255),  icon="毒针",weaponType="hidden", multBonus=99,  desc="Unseen strikes. Qi x1.11."},

	-- EPIC (legendary weapon forms, exotic materials)

	{id="dragon_spear", name="Dragon Blood Spear", rarity="Epic",     rarityColor=Color3.fromRGB(180,80,255),  icon="龍槍",weaponType="spear",  multBonus=250, hpBonus=100, desc="Soaked in dragon blood. Qi x1.20 + HP +100."},

	{id="heavenly_bow", name="Heavenly Composite Bow",rarity="Epic",  rarityColor=Color3.fromRGB(180,80,255),  icon="天弓",weaponType="bow",    multBonus=250, insightBonus=15,desc="Forged in the upper realm. Qi x1.20 + Insight +15."},

	{id="ghost_blade",  name="Ghost-Step Dual Blades",rarity="Epic",  rarityColor=Color3.fromRGB(180,80,255),  icon="幽双",weaponType="dual",   multBonus=250, desc="Blades that flicker between realms. Qi x1.20."},

	{id="demon_claw",   name="Demon Iron Claw",    rarity="Epic",     rarityColor=Color3.fromRGB(180,80,255),  icon="魔爪",weaponType="body",   multBonus=250, hpBonus=80,  desc="Forged from demon-iron ore. Qi x1.20 + HP +80."},

	{id="silk_fan",     name="Celestial Silk Fan", rarity="Epic",     rarityColor=Color3.fromRGB(180,80,255),  icon="扇", weaponType="hidden", multBonus=250, insightBonus=12,desc="Each fold hides a blade. Qi x1.21 + Insight +12."},

	-- LEGENDARY (transcendent weapons, weapon dao)

	{id="dao_blade",    name="Dao-Touched Blade",  rarity="Legendary",rarityColor=Color3.fromRGB(255,180,40),  icon="道刃",weaponType="sword",  multBonus=5407, insightBonus=20,desc="A blade that found the Tao. Qi x1.30 + Insight +20."},

	{id="heaven_glaive",name="Heaven Glaive",      rarity="Legendary",rarityColor=Color3.fromRGB(255,180,40),  icon="天戟",weaponType="spear",  multBonus=5407, hpBonus=200, desc="Forged in heavenly fire. Qi x1.30 + HP +200."},

	{id="phoenix_whip", name="Phoenix Fire Whip",  rarity="Legendary",rarityColor=Color3.fromRGB(255,180,40),  icon="凰鞭",weaponType="whip",   multBonus=5407, hpBonus=150, desc="Wreathed in undying phoenix flame. Qi x1.30 + HP +150."},

	{id="void_bow",     name="Void-Piercing Bow",  rarity="Legendary",rarityColor=Color3.fromRGB(255,180,40),  icon="虛弓",weaponType="bow",    multBonus=5407, insightBonus=30,desc="Arrows that ignore distance. Qi x1.31 + Insight +30."},

	{id="celestial_fist",name="Celestial Iron Gauntlets",rarity="Legendary",rarityColor=Color3.fromRGB(255,180,40),icon="天拳",weaponType="fist",multBonus=5407,hpBonus=300,desc="Heaven-forged fists. Qi x1.30 + HP +300."},

	-- MYTHIC (one-of-a-kind transcendent weapons)

	{id="void_edge",    name="Void Edge",          rarity="Mythic",   rarityColor=Color3.fromRGB(255,60,160),  icon="虛刃",weaponType="sword",  multBonus=46308,insightBonus=50,desc="Cuts the void itself. Qi x1.50 + Insight +50."},

	{id="primordial_spear",name="Spear of the First War",rarity="Mythic",rarityColor=Color3.fromRGB(255,60,160),icon="原槍",weaponType="spear",multBonus=46308,hpBonus=500,desc="The first weapon ever forged. Qi x1.50 + HP +500."},

	{id="chaos_gauntlets",name="Gauntlets of Chaos",rarity="Mythic", rarityColor=Color3.fromRGB(255,60,160),  icon="乱拳",weaponType="fist",   multBonus=46308,hpBonus=600,desc="Born from primordial chaos. Qi x1.50 + HP +600."},

	{id="tao_needle",   name="Needle of Absolute Tao",rarity="Mythic",rarityColor=Color3.fromRGB(255,60,160), icon="道针",weaponType="hidden", multBonus=46308,insightBonus=80,desc="Strikes at the soul. Qi x1.52 + Insight +80."},

	{id="creation_blade",name="Blade Before Creation",rarity="Mythic",rarityColor=Color3.fromRGB(255,60,160), icon="初刃",weaponType="sword",  multBonus=46308,insightBonus=100,hpBonus=500,desc="Existed before heaven and earth. Qi x1.60."},

	-- TRANSCENDENT weapons (2.5%)  multBonus=631
	{name="Void-Step Blade",      rarity="Transcendent", icon="虛刃", weaponType="sword",  multBonus=631, hpBonus=200, insightBonus=20, desc="A blade that moves through space itself. Strikes from impossible angles."},
	{name="Heaven-Piercing Spear",rarity="Transcendent", icon="天穿", weaponType="spear",  multBonus=631, hpBonus=180, insightBonus=15, desc="Forged from a lightning bolt that struck the heavens and returned."},
	{name="Soul-Binding Whip",     rarity="Transcendent", icon="魂縛", weaponType="whip",   multBonus=631, hpBonus=160, insightBonus=25, desc="Threads of condensed soul qi. Wraps around the opponent's spirit itself."},
	-- CELESTIAL weapons (1%)  multBonus=2144
	{name="Celestial Iron Fist",   rarity="Celestial",    icon="仙鐵", weaponType="fist",   multBonus=2144, hpBonus=500, insightBonus=30, desc="Gauntlets refined in the celestial forge. Each punch reshapes stone."},
	{name="Starfall Bow",          rarity="Celestial",    icon="星墜", weaponType="bow",     multBonus=2144, hpBonus=400, insightBonus=40, desc="Draws stars from the sky as ammunition. Never misses its mark."},
	{name="Heaven's Edge Sabre",   rarity="Celestial",    icon="天刃", weaponType="sabre",   multBonus=2144, hpBonus=450, insightBonus=35, desc="The edge exists outside of physical space. Cuts through all formations."},
	-- DIVINE weapons (0.01%)  multBonus=1000000
	{name="The First Blade",       rarity="Divine",       icon="初劍", weaponType="sword",   multBonus=1000000, hpBonus=2000, insightBonus=100, desc="The sword that cleaved heaven from earth. No defence can stand against it."},
	{name="Needle of Infinite Tao",rarity="Divine",       icon="道針", weaponType="hidden",  multBonus=1000000, hpBonus=1500, insightBonus=150, desc="A single needle containing the infinite Tao. Even gods bleed from this wound."},
}


-- ============================================================

-- NIRVANA DATA v8

-- Nirvana resets everything (path, hybrid, sects, elements, etc.)

-- but preserves: reincarnation count (leaderboard), nirvana count

-- Each nirvana adds +10 minimum talent (cap 10000)

-- ============================================================

XianData.NIRVANA = {
	desc="Nirvana dissolves your entire existence - path, power, memory - and reforges you from nothing. The number of times you have Nirvanad is eternal and cannot be erased.",
	talentBonusPerNirvana=10,
	talentBonusMax=10000,
	-- Reincarnations required for each Nirvana (exponential: 1st=3, 2nd=8, 3rd=18, 4th=35, 5th=60...)
	-- Formula: math.floor(3 * (1.8 ^ nirvanasCompleted) + nirvanasCompleted * 5)
	reincReqBase=3, reincReqMult=1.8, reincReqFlat=5,
	preserves={"reincarnations","nirvanas","nirvanaMinTalentBonus"},
	resets={"path","hybridPath","hybridPathData","sect","elements","weapons","weapon","clan","bloodline","elementRerolls","weaponRerolls","clanRerolls","bloodlineRerolls","majorRealm","minorRealm","qi","hp","karma","yen","spiritStones","talent","upgradeLevels","abode","artifacts","quests","flags","body","alchemy"},
}

-- ============================================================
-- FREE PITY SYSTEM  -  available to all players, no gamepass required
-- Every Nth element roll guarantees at least Rare+. Resets after pity hit.
XianData.ELEMENT_PITY = {
	pityAt     = 10,   -- guarantee triggers on roll number N
	minRarity  = "Rare",  -- minimum rarity guaranteed at pity
	desc       = "Every 10th element roll is guaranteed Rare or better. Free for all players.",
}

-- SPIRIT STONE CURRENCIES  -  1M of lower = 1 of next tier
-- Spread across major realms (drop rate/display tied to realm)
-- ============================================================
-- Spread across major realms (drop rate/display tied to realm)
-- ============================================================
XianData.SPIRIT_CURRENCIES = {
	{id="spirit_stone",     name="Spirit Stone",      icon="灵石",  color=Color3.fromRGB(180,220,255),  unlockRealm=0,  desc="The most basic cultivation currency. 1,000,000 = 1 Mid-Grade Stone."},
	{id="mid_spirit_stone", name="Mid-Grade Stone",   icon="中灵",  color=Color3.fromRGB(100,200,140),  unlockRealm=3,  desc="Refined spirit essence. 1,000,000 = 1 High-Grade Stone."},
	{id="high_spirit_stone",name="High-Grade Stone",  icon="高灵",  color=Color3.fromRGB(80,140,255),   unlockRealm=6,  desc="Concentrated spirit ore. 1,000,000 = 1 Immortal Stone."},
	{id="immortal_stone",   name="Immortal Stone",    icon="仙石",  color=Color3.fromRGB(180,80,255),   unlockRealm=10, desc="Formed under immortal pressure. 1,000,000 = 1 God Stone."},
	{id="god_stone",        name="God Stone",         icon="神石",  color=Color3.fromRGB(255,180,40),   unlockRealm=15, desc="The crystallized will of gods. 1,000,000 = 1 Pebble of Chaos."},
	{id="chaos_pebble",     name="Pebble of Chaos",   icon="混沌",  color=Color3.fromRGB(255,60,160),   unlockRealm=20, desc="A fragment of the primordial chaos. The ultimate currency."},
}
XianData.SPIRIT_CURRENCY_CONVERT_RATE = 1000000

-- ============================================================
-- REALM GROUPS  -  category names for major realm brackets
-- Used in UI to display realm category above the realm name
-- ============================================================
XianData.REALM_GROUPS = {
	{label="Mortal Shell",       minRealm=0,  maxRealm=2,  color=Color3.fromRGB(160,150,140), desc="The first stirrings of cultivation. Flesh and breath."},
	{label="Awakening",          minRealm=3,  maxRealm=5,  color=Color3.fromRGB(100,200,120), desc="Qi begins to flow. The body remembers its nature."},
	{label="Golden Core",        minRealm=6,  maxRealm=8,  color=Color3.fromRGB(255,200,50),  desc="A core of condensed Qi forms in the dantian."},
	{label="Nascent Soul",       minRealm=9,  maxRealm=11, color=Color3.fromRGB(100,180,255), desc="The soul separates from the flesh. True immortality nears."},
	{label="Spirit Sovereign",   minRealm=12, maxRealm=14, color=Color3.fromRGB(180,100,255), desc="Dominion over the spirit world. Heaven takes notice."},
	{label="Void Walker",        minRealm=15, maxRealm=17, color=Color3.fromRGB(80,200,220),  desc="Between realms. Neither living nor dead. Pure Qi."},
	{label="Celestial Monarch",  minRealm=18, maxRealm=20, color=Color3.fromRGB(255,230,100), desc="A celestial body. Stars bow to your cultivation."},
	{label="Dao Sovereign",      minRealm=21, maxRealm=24, color=Color3.fromRGB(255,160,60),  desc="The laws of the world bend to your will."},
	{label="Beyond Heaven",      minRealm=25, maxRealm=28, color=Color3.fromRGB(255,80,120),  desc="Even the heavens are beneath you now."},
	{label="One Before Creation",minRealm=29, maxRealm=30, color=Color3.fromRGB(255,255,220), desc="The final step. The threshold before nothing and everything."},
}

-- Helper: get realm group for a major realm index
function XianData.getRealmGroup(majorRealm)
	for _, g in ipairs(XianData.REALM_GROUPS) do
		if majorRealm >= g.minRealm and majorRealm <= g.maxRealm then return g end
	end
	return XianData.REALM_GROUPS[#XianData.REALM_GROUPS]
end

-- QUEST spirit stone tier: higher realm quests award higher spirit currencies
-- returns the currency id for quest reward based on quest difficulty
XianData.QUEST_STONE_CURRENCY = {
	q_first="spirit_stone", q_body="spirit_stone", q_pills="spirit_stone",
	q_path="spirit_stone",  q_sect="spirit_stone",  q_y500="spirit_stone",
	q_r1="spirit_stone",    q_r3="mid_spirit_stone", q_r5="mid_spirit_stone",
	q_r7="high_spirit_stone", q_r9="immortal_stone", q_imm="immortal_stone",
}

-- ============================================================
-- QI SCALING  -  exponential per minor/major realm
-- Base: 50 (Qi Gathering Stage 1). Each minor realm ~x1.5. Each major realm x10 on top.
-- Formula: base * (1.5 ^ minorRealm) * (10 ^ majorRealm)
-- Approximate targets: QG1=50, QG2=75, QG10=~2000, Core1=~20000, Immortal=~2B
-- ============================================================
XianData.QI_SCALE = {
	base = 50,
	minorMult = 1.50,  -- each minor stage multiplies requirement by 1.5
	majorMult = 10.0,  -- each major realm multiplies requirement by 10
}

-- ============================================================
-- PATH KARMA TRANSITIONS v8 - all paths get debuffs
-- ============================================================
XianData.PATH_KARMA_RULES = {
	-- Demon path exits (carry dark Qi)
	{from="demon", to="human",     debuff="tainted_human",    qiMult=0.75, karmaStart=-30, karmaRecover=1,   breaksBurn=5,  desc="Demonic taint lingers. Qi x0.75, Karma -30, recovers 1/cultivate. Lasts 5 breakthroughs."},
	{from="demon", to="beast",     debuff="tainted_beast",    qiMult=0.90, karmaStart=-15, karmaRecover=0,   breaksBurn=3,  desc="Demonic influence. Qi x0.90, Karma -15. Lasts 3 breakthroughs."},
	{from="demon", to="architect", debuff="tainted_architect",qiMult=0.80, karmaStart=-20, karmaRecover=0,   breaksBurn=4,  desc="Demonic patterns disrupt formations. Qi x0.80. Lasts 4 breakthroughs."},
	{from="demon", to="weaver",    debuff="tainted_weaver",   qiMult=0.85, karmaStart=-18, karmaRecover=0,   breaksBurn=4,  desc="Chaotic threads from demonic Qi. Qi x0.85. Lasts 4 breakthroughs."},
	-- Beast path exits (beastly tendencies)
	{from="beast", to="human",     debuff="beastly_human",    qiMult=0.92, hpBonus=50,     breaksBurn=3,     desc="Beastly instincts clash with civilization. Qi x0.92, +50 HP (residual). Lasts 3 breakthroughs."},
	{from="beast", to="architect", debuff="beastly_architect",qiMult=0.95, hpBonus=30,     breaksBurn=2,     desc="Primal force disrupts formations. Qi x0.95 for 2 breakthroughs."},
	{from="beast", to="weaver",    debuff="beastly_weaver",   qiMult=0.95, hpBonus=30,     breaksBurn=2,     desc="Beast nature simplifies fate threads. Qi x0.95 for 2 breakthroughs."},
	-- Human path exits (leaving civility)
	{from="human", to="beast",     debuff="civilized_beast",  qiMult=0.95, breaksBurn=3,   desc="Human caution limits beast instincts. Qi x0.95 for 3 breakthroughs."},
	{from="human", to="demon",     debuff=nil,                desc=nil},  -- choosing darkness is empowering
	-- Neutral transitions (no debuff - same or compatible paths)
	{from="beast", to="demon",     debuff=nil,                desc=nil},
	{from="architect",to="demon",  debuff=nil,                desc=nil},
	{from="weaver",   to="demon",  debuff=nil,                desc=nil},
}

-- ============================================================
-- PATH WARNING MESSAGES (for path selection UI)
-- ============================================================
XianData.PATH_WARNINGS = {
	demon    = "DARK PATH: Karma corrodes each cultivate. Switching away incurs Demonic Taint.",
	beast    = "PRIMAL PATH: Beastly Tendencies persist on exit. HP bonus but Qi penalty when leaving.",
	human    = "BALANCED PATH: Slight instinct penalty when going Beast. No penalty choosing Demon.",
	architect= "FORMATION PATH: Vulnerable to Demonic Taint on entry. Requires 3 reincarnations.",
	weaver   = "FATE PATH: Vulnerable to Demonic Taint. Requires 5 reincarnations to unlock.",
}

-- ============================================================
-- HYBRID PATH BUFFS  -  traits from combining paths
-- Each hybrid gets a buff for HP, damage (qi mult), and Qi
-- ============================================================
XianData.HYBRID_BUFFS = {
	-- Beast + Demon: Predatory fury - high HP, high Qi, brutal
	beast_demon   = {hpBonus=150, qiMult=0.15, damageBonus=0.10, trait="Predatory Fury: HP +150, Qi +15%, raw damage +10%."},
	demon_beast   = {hpBonus=150, qiMult=0.15, damageBonus=0.10, trait="Predatory Fury: HP +150, Qi +15%, raw damage +10%."},
	-- Beast + Human: Tempered wild - balanced HP and Qi
	beast_human   = {hpBonus=100, qiMult=0.08, insightBonus=5,   trait="Tempered Wild: HP +100, Qi +8%, Insight +5."},
	human_beast   = {hpBonus=100, qiMult=0.08, insightBonus=5,   trait="Tempered Wild: HP +100, Qi +8%, Insight +5."},
	-- Demon + Human: Fallen saint - huge Qi, reduced HP
	demon_human   = {hpBonus=-20, qiMult=0.20, karmaBonus=5,     trait="Fallen Saint: Qi +20%, Karma recovery +5, HP -20."},
	human_demon   = {hpBonus=-20, qiMult=0.20, karmaBonus=5,     trait="Fallen Saint: Qi +20%, Karma recovery +5, HP -20."},
	-- Architect + Beast: Formation predator - tactical HP and Qi
	architect_beast={hpBonus=80,  qiMult=0.12, damageBonus=0.06,  trait="Formation Predator: HP +80, Qi +12%, damage +6%."},
	-- Architect + Demon: Dark formation - Qi surge, some karma
	architect_demon={hpBonus=0,   qiMult=0.18, karmaBonus=-2,     trait="Dark Formation: Qi +18%, but Karma -2/cycle."},
	-- Weaver + Human: Fate-weaver - insight and Qi
	weaver_human  = {hpBonus=30,  qiMult=0.12, insightBonus=15,  trait="Fate-Weaver: Qi +12%, Insight +15, HP +30."},
	human_weaver  = {hpBonus=30,  qiMult=0.12, insightBonus=15,  trait="Fate-Weaver: Qi +12%, Insight +15, HP +30."},
	-- Weaver + Beast: Wild fate - HP and insight
	weaver_beast  = {hpBonus=80,  qiMult=0.10, insightBonus=10,  trait="Wild Fate: HP +80, Qi +10%, Insight +10."},
	-- Default for any unlisted combo
	default       = {hpBonus=50,  qiMult=0.05, desc="Mixed heritage."},
}

-- ============================================================
-- UPDATE LOG addition for v9.5
-- ============================================================
table.insert(XianData.UPDATE_LOG, 1, {
	version="v9.5", date="2026-04-07", title="The Storyline Update", changes={
		"Story tab completely redesigned: three-column layout with Instant Actions, Loop Actions, and Upgrades",
		"Dynamic story system: instant actions advance the narrative, previous action removed, next step appears",
		"Location system: selecting travel actions updates loop and upgrade columns to match the destination",
		"Ironveil Town introduced: mining work and hauling goods loops, Mining Calluses and Town Knowledge upgrades",
		"Event log moved to bottom of story tab, entries persist across sessions via G.flags",
		"Spinning gacha display added: 5-second roll animation with progressive slowdown before reveal",
		"Collected elements history box removed: only current element displayed in a clean card",
		"All Japanese and Chinese characters removed from UI for a cleaner look",
		"Updates tab restored as a proper tab in the main tab bar (row 2)",
		"Rarity legend redesigned: 3x3 grid, 42px cells, bold percentage in rarity color, wraps long names",
		"Tutorial black hold reduced from 2 seconds to 1 second",
		"Action buttons raised to 70px, loop and upgrade cards taller with more internal padding",
		"Game version bumped to v9.5 across all scripts",
	},
})
-- ============================================================
-- UPDATE LOG addition for v9
-- ============================================================
table.insert(XianData.UPDATE_LOG, 1, {
	version="v9.0", date="2026-03-17", title="The Convergence Update", changes={
		"External Training expanded to 6 stats: Strength, Agility, Endurance, Perception, Spirit Resilience, Qi Affinity",
		"Training cap raised from 100 to 150 per stat. New +10 button added to every stat card.",
		"All 6 body stats now affect gameplay: Strength (+Qi), Agility (-CD), Endurance (+HP), Perception (+Insight mult), Spirit Res (+Qi mult), Qi Affinity (x all mults)",
		"Clan tab removed  -  clan system preserved in code but no longer shown in the tab bar",
		"Work tab now contains Upgrades section (scroll down), separated by a purple divider",
		"Home tab now contains Garden section (scroll down), separated by a green divider",
		"Stats tab added: live overview of all cultivator stats, identity, and training levels",
		"Library tab added: study ancient texts to gain Insight, Inherit Knowledge button, lore sections on all game systems",
		"Corrupt Elements (Demon path only): red display, [CORRUPT] tag, separate roll pool and rates dropdown",
		"28 Demonic Elements (Common through Divine, all with isCorrupt=true)  -  only accessible on the Demon path",
		"All rarity dropdowns now use the unified makeRatesDropdown system with colored headers and percentage display",
		"Bloodline odds replaced with clean rarity-grouped dropdown",
		"Settings button and x Mults live overlay added to the top-right of the tab bar",
		"Realm panel header box symbol removed",
		"Intro cinematic updated to v3: blackhole singularity with photon ring, gravitational glow, and star layers",
	},
})
-- UPDATE LOG addition for v8
-- ============================================================
table.insert(XianData.UPDATE_LOG, 2, {
	version="v8.0", date="2026-03-13", title="The Great Expansion", changes={
		"20 new major realms added: True Immortal through The One Before Creation (realms 11-30)",
		"Spirit Stones quest currency added",
		"5 sects per path (25 total) with buffs and debuffs",
		"Architect and Weaver sect branches locked to those paths",
		"Karma luck system: higher karma = better gacha rolls",
		"Talent system: 1-10000 with 100 named tiers, demon path +50% talent rate",
		"Auto-cultivate toggle added",
		"Nirvana system: resets everything except reincarnation count",
		"Nirvana leaderboard added",
		"Path karma transition system: changing from demon to human incurs taint debuff",
		"Demonic elements added for demon path only (Hellfire, Abyssal Water etc.)",
		"Weapon roll system added to Elements tab",
		"Human path limited to base elements",
		"Alchemy tab added (WIP - requires garden ingredients)",
		"Beast path monster core buffs",
		"Body training moved to Cultivate tab as External Training",
		"Jobs income increased, upgrades require Yen",
		"Clan/bloodline/element multipliers scaled 100x on high rarities",
		"Demon path warning on path hover",
		"All em-dashes removed from game text",
	}
})

-- ============================================================
-- REALM HINTS  -  15 flavour lines per major realm (index = majorRealm+1)
-- Rotate every 8 seconds in the cultivation tab QoL label
-- ============================================================
XianData.REALM_HINTS = {
	{"Your body is unrefined. Begin cultivating.","Breathe slowly. Feel the Qi around you.","Every immortal began here, in mortal flesh.","The first step is the hardest. Take it.","Your potential is unwritten. That is a gift.","Quiet your mind. Qi flows to the calm.","No cultivation technique is too humble to start.","The path of a thousand realms begins with one breath.","Your body is a vessel. Fill it with intent.","Even the weakest spark can ignite a sun.","Do not rush. The Dao rewards patience.","Your meridians are sealed. Break them open.","Others have stood here before you. Rise past them.","The mortal coil binds you. Shed it.","One day this realm will feel like a dream."},
	{"Your body stirs. Qi flows through you for the first time.","The numbness in your limbs begins to fade.","Each cultivate session rewrites your cells.","Your senses sharpen. The world is more vivid.","The first meridian cracked open. Many remain.","A mortal would notice the change in your eyes.","Your appetite has changed. You crave Qi now.","The path ahead is steep but your legs are stronger.","Small gains now will compound into power later.","You are no longer entirely mortal.","The body remembers every session of cultivation.","This realm is the foundation of all that follows.","Pain is your body adapting. Embrace it.","Qi flows where intention goes.","You have begun. That matters more than anything."},
	{"The Qi inside you thickens and crystallises.","Your punch carries weight it never had before.","Condensed Qi is more efficient. Less waste.","You can hold your breath twice as long as before.","Minor wounds seal faster than they should.","The air around you feels charged when you cultivate.","Spirit beasts can sense what you are becoming.","Your eyes glow faintly in darkness now.","The first bottleneck approaches. Push through.","Dense Qi is the precursor to Core formation.","Others in the same realm will feel your pressure.","Your cultivation speed is visibly accelerating.","Each major realm doubles what came before.","You are starting to understand why cultivators live long.","Condensation is just compression. Compress further."},
	{"Your foundation is laid. The tower can now rise.","A solid base multiplies every realm above it.","Cultivators who skip this suffer later. You did not.","Your bones have begun to refine themselves.","The Foundation realm separates the serious from the casual.","Qi now courses through all 12 primary meridians.","Your lifespan has quietly extended by decades.","The body you were born with is gone. This is better.","You can feel Qi in the environment without effort.","Foundation-realm cultivators are feared by mortals.","Your internal Qi pressure is measurable now.","Each minor stage here adds structural integrity.","Breakthrough trembles the earth slightly beneath you.","Your blood has changed colour in the light.","The forge is complete. Now for tempering."},
	{"The secondary meridians crack open one by one.","108 meridians. You have opened more than half.","Each open meridian increases Qi flow exponentially.","The Meridian realm is where speed diverges.","Some cultivators spend decades here. You will not.","Your movement speed has increased without trying.","The pain of opening meridians fades with time.","Your Qi multiplier now reflects true channelling ability.","Opponents at this level are genuinely dangerous.","A master once said: meridians are rivers, not creeks.","Open every last one. Leave none blocked.","You feel the Qi network inside you like a web of light.","The final meridian is always the hardest.","Breakthrough from this realm reshapes the body entirely.","The next realm requires a Sea. Build it here."},
	{"A vast sea of Qi swells in your dantian.","The Qi Sea is the reservoir that feeds everything above.","Tidal forces of Qi move through you with each breath.","Your Qi capacity has grown tenfold.","Others in your presence feel the pressure of your sea.","The Qi Sea realm is where talent truly shows.","High talent cultivators fill their seas faster than others.","Your aura is now visible to those with spiritual sight.","Storms form in your dantian during intense cultivation.","The sea is calm now. Make it an ocean.","Cultivators at this stage reshape the land around them.","Your sect grows nervous at your advancement speed.","The next realm requires condensing the sea into a core.","Every drop of your Qi Sea is pure energy.","Breathe. The sea answers."},
	{"The Qi Sea collapses inward and crystallises into a Core.","Golden light radiates from your chest during breakthrough.","A Golden Core means you are no longer a mortal cultivator.","Your Core pulses with each heartbeat. Feel it.","The Golden Core realm is the first true threshold.","Mortals kneel instinctively in your presence now.","Your lifespan extends by centuries at this breakthrough.","The Core amplifies every technique you know.","Sects fight over Golden Core cultivators as elders.","Your Core is as unique as your cultivation path.","Demon path cores glow red. Human cores glow gold.","Beast path cores pulse with primal rhythm.","Break every impurity from your Core before ascending.","A flawed Core at this stage will limit you forever.","Perfection here echoes through every realm above."},
	{"A soul forms within your Core. You and the Dao are linked.","The Nascent Soul can survive outside the body briefly.","Your soul is now a weapon as much as your fists.","Soul-realm cultivators can sense deaths across provinces.","You have crossed the threshold most never reach.","Your Nascent Soul whispers truths to you in sleep.","The soul grows with cultivation. Feed it.","Enemies who wound your soul now face true danger.","Soul attacks become possible at this realm.","The Nascent Soul remembers across reincarnations.","You feel echoes of past lives stirring.","The Dao has taken notice of you.","Your presence alone suppresses lesser cultivators.","The next realm demands you refine the soul like iron.","Souls forged here survive the tribulation above."},
	{"Your spirit is thrown into the furnace of cultivation.","Only the purest essence remains after refining.","Each session burns away another layer of impurity.","The flame inside you is visible during combat.","Spirit Refining is agony and ecstasy at once.","Impurities expelled here manifest as black smoke.","Your spirit is becoming something beyond human.","The spiritual pressure you exert cracks stone.","Refined spirit responds to intent faster than thought.","Your cultivation speed accelerates again dramatically.","Those around you grow stronger just from proximity.","The final refinement is the self. Strip everything away.","What survives the fire was always meant to.","You are reforging yourself from the inside out.","After this: the Void. Prepare yourself."},
	{"Heaven itself sends tribulation lightning to test you.","The Void Tribulation is where weak cultivators die.","Lightning that strikes you here is made of pure Dao.","Survive this and Heaven acknowledges your existence.","Three waves of tribulation. The third is always the worst.","Your body rebuilds itself after each lightning strike.","The Void between realms opens briefly during tribulation.","Tribulation lightning is the Dao pruning the unworthy.","Demon path cultivators face harder tribulations.","Call upon everything you have learned to survive.","The Void does not care about your talent.","Fear is just tribulation you apply to yourself.","Absorb what you can from each strike.","You will emerge changed in ways you cannot predict.","This is not an ending. It is a violent beginning."},
	{"You have ascended. Mortality is a memory.","The mortal world grows small beneath you.","Immortal Ascension is just the start of the real path.","Your lifespan is now measured in millennia.","The stars feel closer than they used to.","Lower realm cultivators flee from your shadow.","Your Qi multiplier reflects true immortal power.","The Dao speaks to you directly now.","Reincarnation from this point carries permanent echoes.","True immortals reshape the world with intent alone.","You are a landmark. Others orient themselves by you.","The heavenly realm watches with cautious interest.","Your path diverges here based on what you choose to be.","Ascension is not the peak. It is a new base camp.","What lies above makes this realm look mortal."},
	{"The prefix True separates you from ordinary immortals.","Your cultivation now bends minor laws of heaven.","True Immortals do not age. Not even slightly.","Your Qi output is enough to raze cities.","Heaven-realm beasts bow their heads as you pass.","The Dao is a river you now swim in, not just drink from.","True Immortal is the threshold of legendary status.","Your name has begun appearing in celestial records.","You understand why most immortals stop here. Do not.","Every breakthrough above this adds to legend.","The True Immortal realm reveals paths you could not see.","Your cultivation insights benefit those around you.","Spirit Stones flow to you naturally now.","The gap between you and mortal cultivators is a chasm.","True Immortal is not an achievement. It is a launchpad."},
	{"Celestial energy replaces ordinary Qi in your meridians.","You radiate a faint celestial light at all times.","Celestial Beings are worshipped by lower realms.","Your cultivation now affects the weather.","The heavenly court has sent observers.","Celestial-grade Qi burns anything it touches.","Your body has transcended biological limitation.","At this level, even thought is a weapon.","Your bloodline effects amplify tenfold.","The Celestial realm is where Dao comprehension begins.","You can see the threads of fate now, if you focus.","Minor deities feel your presence and grow uneasy.","The Dao is not something you follow. It follows you.","Celestial cultivation techniques unlock here.","You move through the world like a comet. Nothing stops you."},
	{"The Dao is no longer a concept. It is you.","You comprehend a fragment of the primordial law.","Each Dao fragment you hold multiplies your power.","Other cultivators sense your Dao from provinces away.","Dao Comprehension is where immortals stop and stagnate.","You did not stop. That separates you from thousands.","The Dao you understand bends slightly to your will.","Ancient texts make perfect sense to you now.","Your cultivation insights are worth entire sects.","The Dao of your path sharpens here.","You understand the void between realms instinctively.","Even time feels different at this comprehension level.","Your enemies cannot hide their intent from you.","The next realm requires you to challenge heaven.","Dao is not wisdom. It is truth. You are beginning to touch it."},
	{"You have turned to face heaven and raised your fist.","Heaven sends constant tribulation at this realm. Ignore it.","Every breakthrough here is an act of defiance.","The heavenly order wants cultivators like you suppressed.","Heaven-defying cultivators reshape the rules of cultivation.","Your Dao is no longer borrowed. It is your own.","Other immortals watch your progress with awe and fear.","Tribulation at this level arrives without warning.","You no longer fear the Void. You are part of it.","The Celestial Dao strains against your existence.","Heavens rules break a little each time you advance.","Legends tell of cultivators who reached beyond this. Become one.","Your path blazes a trail others will one day follow.","The more heaven resists, the stronger you become.","Defy. Endure. Ascend."},
	{"You touch the Qi that existed before the universe formed.","Primordial Qi predates the heavenly laws. It ignores them.","Your cultivation speed is incomprehensible to mortals.","The weight of your presence bends the air.","Primordial cultivators are myths to lesser realms.","You can unmake and remake small things with a thought.","The Primordial Qi realm is older than cultivation itself.","Ancient divine beasts kneel in your presence.","Your lifespan is effectively infinite now.","The Dao no longer guides you. You guide it.","Creation feels possible. That feeling is accurate.","Primordial energy hums in everything you touch.","The boundary between you and the Dao is thinning.","Lesser tribulations simply dissipate against your aura.","You are approaching something ancient beyond words."},
	{"A Sovereign commands the laws of their domain.","You are a living law. What you declare, becomes.","The title Sovereign is earned, never given.","Entire planes of reality respond to your Qi.","Lesser realms treat Sovereigns as gods.","Your sovereignty over Qi is absolute in your domain.","Other Sovereigns will seek you out as allies or rivals.","The weight of a Sovereigns gaze reshapes fate.","Your cultivation creates ripples across dimensions.","A Sovereign does not follow the path. They are the path.","Heaven no longer tests you. It avoids you.","Sovereign-level insights are sealed in sacred texts.","The void bows when you enter it.","Those who reach Sovereign status are never forgotten.","Rule, then transcend what ruling means."},
	{"One foot stands in the divine. The other has not yet lifted.","The threshold of divinity is the hardest step of all.","Your Qi vibrates at a frequency mortals cannot perceive.","You exist partially outside the mortal framework now.","Half-Step Divine cultivators reshape entire civilisations.","The divine realm reaches toward you as you reach toward it.","Your body has begun to dissolve physical limitations.","Other realms feel your approach like a rising tide.","The final step requires you to abandon everything mortal.","You are neither god nor mortal. That liminal state is power.","Tribulation storms gather around you permanently.","Your cultivation is a beacon that crosses dimensions.","The Half-Step realm has turned back many great cultivators.","You will not turn back.","One final step. Make it count."},
	{"You have stepped into divinity. Heaven trembles.","Divine cultivators exist outside the normal order.","Your Qi is indistinguishable from the Dao itself.","Creation bends around you like water around stone.","You are worshipped across a thousand worlds.","Divine-realm cultivators cannot truly die.","Your intent reshapes matter at a subatomic level.","The heavenly court dispatches armies to contain you.","You are the living proof that heavens rules are suggestions.","Every mortal path leads here, for those who walk far enough.","Divine Qi heals anything in your presence.","You remember every reincarnation simultaneously.","The gap between Divine and anything below is a chasm.","Even other divines pause when you speak.","Divinity is not the peak. It is another beginning."},
	{"You transcend the concept of divine.","The word cultivator no longer applies to you.","You exist in all places simultaneously when you choose.","Transcendence means the rules no longer see you.","Ancient primordial beings bow their heads.","Your cultivation has become something the Dao cannot measure.","The universe is a garden you walk through.","Lower realms worship relics of your passage.","Time is a suggestion at this level.","Your Qi multiplier exceeds anything the system was built for.","Transcendent beings leave echoes in the Dao permanently.","You have surpassed every cultivator in known history.","The void speaks to you as an equal.","There are rumours of realms above this. They are true.","Transcend again. The path has no end."},
	{"You consume the Dao of entire realms for sustenance.","Worlds orbit you now. Literally.","The title World Devourer was given in terror, not honour.","You can feel every living thing across a solar system.","Lesser cosmologies collapse when you pass through.","Your Qi is measured in planetary masses.","The Dao tried to stop you here. It failed.","Even transcendent beings tread carefully around you.","You hunger for higher realms. That hunger is the path.","World Devourer is a realm that should not exist.","Ancient seals were placed to prevent reaching this point.","You broke them.","The cosmic order rewrites itself to accommodate you.","Stars dim slightly when you cultivate.","What you become next has no name yet."},
	{"Time itself bows before you.","You existed before the current universe. You remember.","Eternal cultivators persist across universal resets.","Your Qi outlasts the stars it was born among.","The concept of death is theoretical to you now.","You have outlived gods who once judged you.","Eternity is not a duration. It is a state of being.","Your presence stabilises dimensional rifts.","Other Eternals nod when they sense you.","The Dao is something you helped write.","Cultivators who reach here are listed in the Akashic Record.","Universes have been born and died in your lifetime.","You are a constant in an equation that changes everything else.","What you seek now is not power. It is understanding.","The eternal path winds further than sight allows."},
	{"No boundary contains you. Not realm. Not law. Not concept.","Your Qi extends as far as existence itself.","You have broken through the framework of cultivation.","Boundless cultivators reshape what it means to be.","The multiverse is a room you walk freely between.","Other Boundless beings are vanishingly rare.","Your cultivation is a force of nature.","The Dao does not constrain the Boundless. They define it.","Ancient texts end at this realm. You write what comes next.","Every law you encounter is one you can rewrite.","You are a primordial constant the universe did not plan for.","The void is your home. You furnished it.","Entities that predate reality acknowledge you.","You have become something the Dao cannot categorise.","There is still further to go. That thrills you."},
	{"Form is a choice you make, not a constraint.","Your true state is pure Qi. Everything else is costume.","The Formless realm dissolves the last illusion of self.","You can be anywhere by choosing not to be somewhere.","Other realms perceive you as a pattern in probability.","Your cultivation does not cause ripples. It IS the ripple.","The Formless are older than the concept of age.","You have become abstract in the most powerful sense.","Even primordial voids look solid compared to you.","Form returns when you wish it. Thats all it ever was.","The Dao is a garment youve worn so long it became skin.","At this level, cultivation and existence are the same thing.","You leave impressions in reality simply by existing.","Lesser realms cannot perceive you at all.","The Formless realm is the last before true singularity."},
	{"Heaven was always a ceiling. You are above it.","The Heavenly Dao cannot reach this altitude.","Cultivators who reach here have surpassed the system entirely.","Beyond Heaven is not a metaphor.","The heavens you defied are now below your feet.","Your Qi is indistinguishable from the fabric of existence.","Reality itself is a cultivator at your level.","You remember when Heaven seemed impossibly large.","The Dao rewards those who exceed its design.","Ancient primordials called this the Limit.","You know it is not the Limit.","Other Beyond Heaven beings speak of something higher.","The rumours are true.","What lies above responds to your presence.","Ascend. Always ascend."},
	{"You touch the Origin of the Dao. The moment it was written.","From here you see the entire cultivator framework as a sketch.","The Dao Origin is where creation began.","You are adjacent to the first cause.","Reality is younger than you now.","The Dao Origin gives you authorship over small truths.","What you understand at this level rewrites base reality.","Other Dao Origin beings are singular, ancient, and watching.","You have reached the source code of existence.","The Qi you wield predates the universe that produced it.","Even Boundless beings speak of Dao Origin in hushed tones.","You are a co-author of the laws governing reality.","Each insight here alters the Dao for everyone.","The weight of what you are is immeasurable.","Origins lead to other origins. Look deeper."},
	{"Before order: chaos. You return to the source.","Chaos is not disorder. It is infinite potential.","Your cultivation now bends probability itself.","The Chaos Realm exists before the Dao.","You are older than causality at this point.","Reality shivers when you modify your Qi.","Other Chaos beings appear as storms of possibility.","The concepts of past and future are yours to reorder.","Chaos cultivation is instantaneous and total.","The void between realms quivers at your passage.","What happens at this level has no observer but you.","Chaos is not the end. It is the beginning before beginnings.","You have exceeded the design of everything.","The next realm requires you to become the concept itself.","Chaos bows to your chaos. The recursion is intentional."},
	{"The Void itself yields a throne. You sit on it.","Void Emperors rule the space between all things.","Your domain is nothingness. It is boundless.","The void obeys your cultivation intent.","Everything that exists does so against your permission.","Other Void Emperors acknowledge you with silence.","The silence of the void carries your will.","Existence is grateful for your tolerance.","You unmake flawed realities with a thought.","The Dao fears what a Void Emperor might decide.","Your Qi is the negative space in all equations.","Even chaos bows when the Void Emperor speaks.","The concept of nothing is your divine art.","You have mastered both being and unbeing.","Two realms remain. They have been waiting for you."},
	{"You were first. All else came after.","First Existence is the primordial witness.","You remember the moment before the first moment.","The Dao was written to contain beings like you.","It failed.","First Existence is both a title and a fact.","Other entities that remember the beginning are few.","You and they nod across the void. Nothing else is needed.","Your cultivation has circled back to absolute simplicity.","Simple and total are the same thing at this level.","The next realm is named for something beyond existence.","You have already glimpsed it.","First Existence is not the beginning of the end.","It is the end of the beginning.","One realm stands between you and what you truly are."},
	{"Before all things: you.","You predate the concept of predate.","The Dao, the void, the chaos. All post-date your existence.","You did not arrive here. You were always here.","This realm acknowledges what has always been true.","Before All Things is a state of recognition, not achievement.","The final realm calls to you.","It called before you started. You are finally close enough to hear.","Cultivation at this level is remembering.","What you remember reshapes reality into what it was meant to be.","The last realm is not a reward. It is a homecoming.","Everything you cultivated was already inside you.","The path led inward all along.","One more step.","You have always known what comes next."},
	{"You are The One Before Creation. The path is complete.","There is no realm above this. There does not need to be.","Creation began because you allowed it.","The Dao was written in your image.","All cultivators everywhere are echoes of your path.","The concept of cultivation exists because you cultivated.","You are the origin, the journey, and the destination.","Every sect, every technique, every breakthrough. Yours first.","The void is silent. It has always been your silence.","Reincarnate if you wish. You carry everything.","The cycle serves you now, not the reverse.","Other realms of existence send pilgrims to witness you.","Your name is carved into the Dao.","This is not the end.","It never was."},
}
-- (DEMONIC_ELEMENTS defined earlier at line 637  -  isCorrupt flag added there)
-- ============================================================
-- ABODE QI BONUSES  -  indexed by abode level (0-10)
-- ============================================================
XianData.ABODE_QI_BONUSES = {
	[0]  = 0,
	[1]  = 0.02,
	[2]  = 0.05,
	[3]  = 0.10,
	[4]  = 0.18,
	[5]  = 0.30,
	[6]  = 0.45,
	[7]  = 0.65,
	[8]  = 0.90,
	[9]  = 1.25,
	[10] = 2.00,
}

return XianData
