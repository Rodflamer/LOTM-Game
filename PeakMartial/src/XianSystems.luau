-- XianSystems ModuleScript v5.0
-- Contains: Elements Gacha, Reincarnation, Reincarnation Paths, Upgrade Tree, QoL Comments
-- All strings single-line only.

local XianSystems = {}

-- ============================================================
-- REINCARNATION REQUIREMENTS
-- Base: Major Realm 3, Minor Stage 0 (Qi Condensed or higher)
-- Scales up +1 major realm per reincarnation (capped at realm 10)
-- Use getReincReq(reincCount) to get {major, minor} for current life
-- ============================================================
XianSystems.REINC_MAJOR_REQ = 3   -- first reincarnation: reach Major Realm 3
XianSystems.REINC_MINOR_REQ = 0   -- Stage I minimum (any stage at that realm)

-- Returns the requirement for the NEXT reincarnation based on how many have occurred
function XianSystems.getReincReq(reincCount)
	local maj = math.min(10, 3 + math.floor((reincCount or 0) * 0.75))
	local min = 0
	return maj, min
end


-- ============================================================
-- ELEMENTS GACHA DATA
-- Elements that make up the world - 5 rarities
-- ============================================================
-- Element multBonus scaled to rarity: Common=50, Uncommon=123, Rare=345, Epic=750,
-- Transcendent=1632, Celestial=4562, Legendary=9929, Mythic=60414, Divine=800000
XianSystems.ELEMENTS = {
	-- COMMON (55.89%)  multBonus=50
	{id="earth",     name="Earth",       rarity="Common",      rarityColor=Color3.fromRGB(160,130,90),  icon="土", desc="Solid and enduring, the base of all creation.",          stat="qi",     bonus=5,    multBonus=50},
	{id="water",     name="Water",       rarity="Common",      rarityColor=Color3.fromRGB(80,160,220),  icon="水", desc="Flowing freely, water shapes the world over time.",      stat="hp",     bonus=10,   multBonus=50},
	{id="wood",      name="Wood",        rarity="Common",      rarityColor=Color3.fromRGB(80,180,80),   icon="木", desc="Life force of the forest, patient and growing.",          stat="insight",bonus=2,    multBonus=50},
	{id="wind",      name="Wind",        rarity="Common",      rarityColor=Color3.fromRGB(200,220,240), icon="風", desc="Invisible yet unstoppable, wind carries all secrets.",    stat="cd",     bonus=0.2,  multBonus=50},
	{id="sand",      name="Sand",        rarity="Common",      rarityColor=Color3.fromRGB(220,200,140), icon="沙", desc="Countless grains, each one a world unto itself.",          stat="qi",     bonus=4,    multBonus=50},
	-- UNCOMMON (25%)  multBonus=123
	{id="fire",      name="Fire",        rarity="Uncommon",    rarityColor=Color3.fromRGB(240,100,40),  icon="火", desc="Consuming and transforming, fire purifies all things.",   stat="mult",   bonus=0.08, multBonus=123},
	{id="metal",     name="Metal",       rarity="Uncommon",    rarityColor=Color3.fromRGB(200,200,220), icon="金", desc="Forged under pressure, metal holds the sharpest edge.",  stat="hp",     bonus=30,   multBonus=123},
	{id="ice",       name="Ice",         rarity="Uncommon",    rarityColor=Color3.fromRGB(180,220,255), icon="冰", desc="Stillness made manifest, ice preserves what fire cannot.",stat="qi",     bonus=18,   multBonus=123},
	{id="thunder",   name="Thunder",     rarity="Uncommon",    rarityColor=Color3.fromRGB(255,220,60),  icon="雷", desc="Heaven's wrath made audible, thunder shakes the world.",  stat="mult",   bonus=0.12, multBonus=150},
	{id="mist",      name="Mist",        rarity="Uncommon",    rarityColor=Color3.fromRGB(190,210,230), icon="霧", desc="Neither water nor air, mist blurs the line of all things.",stat="insight",bonus=6,   multBonus=123},
	-- RARE (10%)  multBonus=345
	{id="void",      name="Void",        rarity="Rare",        rarityColor=Color3.fromRGB(120,60,200),  icon="虚", desc="The absence of all things is itself a form of power.",    stat="mult",   bonus=0.22, multBonus=345},
	{id="starlight", name="Starlight",   rarity="Rare",        rarityColor=Color3.fromRGB(200,180,255), icon="星", desc="Light from dead suns still illuminates the living world.", stat="mult",   bonus=0.18, multBonus=345},
	{id="chaos",     name="Chaos",       rarity="Rare",        rarityColor=Color3.fromRGB(200,80,180),  icon="乱", desc="Before order, there was chaos. It fuels all creation.",   stat="mult",   bonus=0.28, multBonus=400},
	{id="earth_vein",name="Earth Vein",  rarity="Rare",        rarityColor=Color3.fromRGB(140,100,60),  icon="脉", desc="Deep veins of spiritual ore run through the mortal world.",stat="qi",    bonus=40,   multBonus=345},
	-- EPIC (5%)  multBonus=750
	{id="dragon",    name="Dragon Qi",   rarity="Epic",        rarityColor=Color3.fromRGB(255,140,0),   icon="龍", desc="Dragon veins run beneath the earth, thrumming with power.",stat="mult",  bonus=0.50, multBonus=750},
	{id="phoenix",   name="Phoenix Ash", rarity="Epic",        rarityColor=Color3.fromRGB(255,80,40),   icon="凰", desc="Born from destruction, the phoenix grants endless rebirth.",stat="mult", bonus=0.45, multBonus=750},
	{id="heaven",    name="Heaven Qi",   rarity="Epic",        rarityColor=Color3.fromRGB(160,200,255), icon="天", desc="The breath of heaven itself, felt only on mountain peaks.", stat="mult",  bonus=0.55, multBonus=800},
	-- TRANSCENDENT (2.5%)  multBonus=1632
	{id="aether",    name="Aether",      rarity="Transcendent",rarityColor=Color3.fromRGB(100,240,220), icon="靈", desc="The refined essence above the five elements. Pure cultivation energy.",stat="mult",bonus=0.80,multBonus=1632},
	{id="soul_fire",  name="Soul Fire",  rarity="Transcendent",rarityColor=Color3.fromRGB(255,120,200), icon="魂火",desc="Flame born from the soul itself. Burns what the body cannot.",stat="mult",bonus=0.75,multBonus=1632},
	{id="astral",    name="Astral Light",rarity="Transcendent",rarityColor=Color3.fromRGB(180,255,200), icon="星靈",desc="Light from between the stars. Resonates with the celestial body.",stat="mult",bonus=0.90,multBonus=1800},
	-- CELESTIAL (1%)  multBonus=4562
	{id="primordial",name="Primordial",  rarity="Celestial",   rarityColor=Color3.fromRGB(255,215,0),   icon="原", desc="The first element. Before heaven and earth were divided.", stat="mult",   bonus=1.10, multBonus=4562},
	{id="tao",       name="True Tao",    rarity="Celestial",   rarityColor=Color3.fromRGB(255,255,200), icon="道", desc="The Tao that can be named is not the eternal Tao.",        stat="mult",   bonus=1.40, multBonus=5000},
	{id="nirvana",   name="Nirvana",     rarity="Celestial",   rarityColor=Color3.fromRGB(180,255,255), icon="涅", desc="Complete dissolution and rebirth - the final truth.",       stat="mult",   bonus=1.25, multBonus=4562},
	{id="void_dao",  name="Void Dao",    rarity="Celestial",   rarityColor=Color3.fromRGB(140,80,255),  icon="虚道",desc="The Dao of nothingness. Even concepts dissolve before it.",stat="mult",  bonus=1.30, multBonus=4562},
	-- LEGENDARY (0.5%)  multBonus=9929
	{id="creation_spark",name="Creation Spark",rarity="Legendary",rarityColor=Color3.fromRGB(255,230,80), icon="創光",desc="A fragment of the original creation force.",stat="mult",bonus=1.80,multBonus=9929},
	{id="void_heart", name="Void Heart", rarity="Legendary",   rarityColor=Color3.fromRGB(100,20,180),  icon="虚心",desc="The beating core of nothingness itself.",stat="mult",bonus=2.00,multBonus=10500},
	-- MYTHIC (0.1%)  multBonus=60414
	{id="heaven_will",name="Heaven's Will",rarity="Mythic",    rarityColor=Color3.fromRGB(255,255,100), icon="天意",desc="The will of the heavens given elemental form.",stat="mult",bonus=3.50,multBonus=60414},
	{id="dao_root",  name="Dao Root",    rarity="Mythic",      rarityColor=Color3.fromRGB(200,255,220), icon="道根",desc="The root of the Dao itself, before it had a name.",stat="mult",bonus=4.00,multBonus=65000},
	-- DIVINE (0.01%)  multBonus=800000
	{id="creation",  name="Creation",    rarity="Divine",      rarityColor=Color3.fromRGB(255,240,140), icon="創", desc="The element of making. Universes are born from this force.",stat="mult",  bonus=6.00, multBonus=800000},
	{id="annihilation",name="Annihilation",rarity="Divine",    rarityColor=Color3.fromRGB(80,20,40),    icon="滅", desc="The element of unmaking. The final word of existence.",    stat="mult",   bonus=6.00, multBonus=800000},
	{id="eternity",  name="Eternity",    rarity="Divine",      rarityColor=Color3.fromRGB(220,220,255), icon="永", desc="Time itself crystallised. Neither past nor future binds it.",stat="mult", bonus=8.00, multBonus=900000},
}

-- Gacha weight table - 3 new rarities above Epic
-- Rarity weights  -  sum exactly 100. Rare+ values are exact as specified.
-- Common absorbs remainder so Rare/Epic/etc. percentages are preserved precisely.
XianSystems.RARITY_WEIGHTS = {Common=55.89, Uncommon=25, Rare=10, Epic=5, Transcendent=2.5, Celestial=1, Legendary=0.5, Mythic=0.1, Divine=0.01}
XianSystems.ROLL_ROBUX_COST = 50
XianSystems.ROLL_PRODUCT_ID = 0 -- REPLACE WITH YOUR DEVELOPER PRODUCT ID

-- rollElement: Demon path ONLY sees DEMONIC_ELEMENTS (corrupt pool). All others see regular ELEMENTS.
-- Human path: limited to Common/Uncommon/Rare regular elements only.
function XianSystems.rollElement(G)
	local pool = {}
	local karmaLuck = G and math.clamp((G.karma or 0) / 100, -1, 1) or 0
	local isDemon   = G and G.path == "demon"
	local isHuman   = G and G.path == "human"
	local affinityId = G and G.elementAffinity and G.elementAffinity.id
	local affinityPct = G and G.elementAffinity and (G.elementAffinity.bonusPct or 10) or 0

	local weights = {
		Common       = math.max(5,   55.89 - karmaLuck * 20),
		Uncommon     = math.max(3,   25.00 - karmaLuck * 8),
		Rare         = math.max(1,   10.00 + karmaLuck * 5),
		Epic         = math.max(0.5,  5.00 + karmaLuck * 3),
		Transcendent = math.max(0.2,  2.50 + karmaLuck * 2),
		Celestial    = math.max(0.1,  1.00 + karmaLuck * 1.5),
		Legendary    = math.max(0.05, 0.50 + karmaLuck * 1.0),
		Mythic       = math.max(0.01, 0.10 + karmaLuck * 0.5),
		Divine       = math.max(0.005,0.01 + karmaLuck * 0.3),
	}

	local function insertEl(el, extraBoost)
		local w = weights[el.rarity] or 1
		-- Affinity boost: add extra copies proportional to bonusPct (10–20% more)
		local boost = (affinityId == el.id) and math.ceil(w * (affinityPct / 100)) or 0
		local copies = math.max(1, math.floor(w)) + boost + (extraBoost or 0)
		for _ = 1, copies do table.insert(pool, el) end
	end

	if isDemon then
		local XianData = require(game.ReplicatedStorage.XianData)
		for _, el in ipairs(XianData.DEMONIC_ELEMENTS) do insertEl(el) end
	elseif isHuman then
		for _, el in ipairs(XianSystems.ELEMENTS) do
			if el.rarity=="Common" or el.rarity=="Uncommon" or el.rarity=="Rare" then
				insertEl(el)
			end
		end
	else
		for _, el in ipairs(XianSystems.ELEMENTS) do insertEl(el) end
	end

	if #pool == 0 then return XianSystems.ELEMENTS[1] end
	local RNG = Random.new()
	return pool[RNG:NextInteger(1, #pool)]
end

-- ── Reincarnation Path Tree Nodes ────────────────────────────────────────────
local _NL = string.char(10)
XianSystems.REINC_NODES = {
	-- TIER 1: Foundation
	{id="rt_mult1",   name="Qi Awakening",       tier=1,cost=1,maxLevels=10,effect="baseMult",value=0.15,
	 desc="Open your meridians and awaken the sleeping Qi within your body. Each level draws more of the world's energy into your core, amplifying your cultivation speed at its most fundamental level."..
	 _NL.._NL.."Side note: The ancient masters said Qi Awakening is not learned but remembered — as if your body always knew how, and merely needed reminding."..
	 _NL.._NL.."Effect: +15% Qi multiplier per level (max +150%)."},
	{id="rt_qi1",     name="Qi Reservoir",        tier=1,cost=1,maxLevels=10,effect="qiMax",value=50,
	 desc="Expand the vessel that holds your cultivated energy. A larger reservoir means you accumulate more Qi before breaking through, and sustain longer cultivation sessions without exhausting your foundation."..
	 _NL.._NL.."Side note: Think of it as widening a river channel — the flow does not increase, but the river carries more."..
	 _NL.._NL.."Effect: +50 maximum Qi per level (max +500)."},
	{id="rt_hp1",     name="Iron Constitution",   tier=1,cost=1,maxLevels=10,effect="hpMax",value=20,
	 desc="Temper your physical body through each rebirth, preserving the lessons your flesh learned in previous lives. Vitality grows with every reincarnation, making your body increasingly resistant to damage and spiritual backlash."..
	 _NL.._NL.."Side note: The body remembers what the mind forgets. Each scar becomes a lesson your next body inherits as strength."..
	 _NL.._NL.."Effect: +20 maximum HP per level (max +200)."},
	{id="rt_ss1",     name="Stone Intuition",     tier=1,cost=1,maxLevels=10,effect="ssIncome",value=0.05,
	 desc="Develop an instinct for spirit stone energy, allowing you to accumulate wealth more efficiently in each life. Over multiple reincarnations, this intuition becomes almost supernatural — you sense where value hides before others see it."..
	 _NL.._NL.."Side note: Cultivation masters who could feel spirit stone deposits were called Stone Speakers. You are becoming one."..
	 _NL.._NL.."Effect: +5% Spirit Stone income per level (max +50%)."},
	-- TIER 2: Growth
	{id="rt_mult2",   name="Path Resonance",      tier=2,cost=2,maxLevels=10,effect="pathMult",value=0.20,requires="rt_mult1",
	 desc="Deepen your connection to your chosen cultivation path, amplifying its natural bonuses. Whether you walk the human, demon, or beast road, your alignment grows stronger with each reincarnation, drawing out hidden potential the first life never accessed."..
	 _NL.._NL.."Side note: Paths are not roads — they are rivers. Resonance means your Qi flows downstream instead of fighting the current."..
	 _NL.._NL.."Requires: Qi Awakening. Effect: +20% path bonus per level (max +200%)."},
	{id="rt_qi2",     name="Deep Meridians",      tier=2,cost=2,maxLevels=10,effect="qiMax",value=100,requires="rt_qi1",
	 desc="Excavate deeper Qi channels in your spiritual body that persist through reincarnation as ghost memories in your new form. These deep meridians carry Qi at greater volume and speed than surface channels ever could."..
	 _NL.._NL.."Side note: Standard meridian charts show 108 channels. Deep meridian work opens 36 additional channels that only exist in those who have lived before."..
	 _NL.._NL.."Requires: Qi Reservoir. Effect: +100 maximum Qi per level (max +1000)."},
	{id="rt_hpmax2",  name="Titan Frame",         tier=2,cost=2,maxLevels=10,effect="hpMax",value=40,requires="rt_hp1",
	 desc="Your reborn body arrives denser than the last — not in physical size, but in spiritual density. Muscles that remember combat, bones that remember impact, flesh that remembers survival. The frame grows harder with each life lived."..
	 _NL.._NL.."Side note: Old cultivators joked that Titan Frame meant they kept getting harder to kill. They were not entirely joking."..
	 _NL.._NL.."Requires: Iron Constitution. Effect: +40 maximum HP per level (max +400)."},
	{id="rt_karma2",  name="Karma Clarity",       tier=2,cost=2,maxLevels=10,effect="karmaLuck",value=0.1,requires="rt_ss1",
	 desc="Sharpen your perception of karmic cause and effect, allowing you to navigate moral consequences with greater precision. Each reincarnation brings sharper clarity about which choices carry debt forward."..
	 _NL.._NL.."Side note: Karma Clarity does not make you good or evil. It makes you aware of the weight of each decision before you make it."..
	 _NL.._NL.."Requires: Stone Intuition. Effect: +0.1 karma luck per level (max +1.0)."},
	{id="rt_talent2", name="Ancestral Bone",      tier=2,cost=2,maxLevels=10,effect="talentFloor",value=100,requires="rt_mult1",
	 desc="Your fundamental talent — the quality of your spiritual bones — improves with each rebirth. Previous-life insights carve themselves into your nascent spiritual body before you are born, elevating your starting cultivation potential."..
	 _NL.._NL.."Side note: The difference between a genius and an ordinary cultivator is often just how many lives they have lived."..
	 _NL.._NL.."Requires: Qi Awakening. Effect: +100 talent floor per level (max +1000 talent)."},
	-- TIER 3: Power
	{id="rt_nirvana3",name="Nirvana Clarity",     tier=3,cost=3,maxLevels=10,effect="nirvanaQiBonus",value=5,requires="rt_mult2",
	 desc="The near-death of Nirvana leaves a mark on your soul that persists across reincarnations. Each time you undergo Nirvana, these accumulated marks compound, providing a growing bonus to Qi cultivation that no technique or pill can replicate."..
	 _NL.._NL.."Side note: The Nirvana state lasts only moments, but those who survive it agree: time works differently inside it."..
	 _NL.._NL.."Requires: Path Resonance. Effect: +5 Qi gain per Nirvana per level."},
	{id="rt_qi3",     name="Celestial Veins",     tier=3,cost=3,maxLevels=10,effect="qiMax",value=200,requires="rt_qi2",
	 desc="Your Qi channels have been refined across multiple lifetimes until they carry energy at a celestial grade. These veins are faintly visible as silver lines beneath your skin during peak cultivation states, drawing ambient Qi from great distances."..
	 _NL.._NL.."Side note: Rare individuals are born with Celestial Veins naturally. You have earned yours the hard way."..
	 _NL.._NL.."Requires: Deep Meridians. Effect: +200 maximum Qi per level (max +2000)."},
	{id="rt_hpmax3",  name="Diamond Body",        tier=3,cost=3,maxLevels=10,effect="hpMax",value=80,requires="rt_hpmax2",
	 desc="Your body's spiritual density has reached a point where ordinary weapons pass through you as if striking water. The Diamond Body is the convergence of every lesson your flesh has ever learned, crystallised into something that refuses to break."..
	 _NL.._NL.."Side note: The legendary Diamond Body is said to be achieved by those who have survived things they should not have, enough times."..
	 _NL.._NL.."Requires: Titan Frame. Effect: +80 maximum HP per level (max +800)."},
	{id="rt_asc",     name="Ascendant Will",      tier=3,cost=3,maxLevels=5,effect="reincQiBonus",value=0.50,requires="rt_nirvana3",
	 desc="Your will to cultivate has transcended ordinary ambition and become closer to a force of nature. At this level of spiritual refinement, Qi responds to you differently — not because you command it, but because you and the Qi are no longer entirely separate things."..
	 _NL.._NL.."Side note: Masters who reached Ascendant Will reported that cultivation stopped feeling like work and started feeling like breathing."..
	 _NL.._NL.."Requires: Nirvana Clarity. Effect: +50% reincarnation Qi bonus per level (max +250%)."},
	{id="rt_ss3",     name="Wealth Meridian",     tier=3,cost=3,maxLevels=10,effect="ssIncome",value=0.10,requires="rt_karma2",
	 desc="A spiritual channel dedicated entirely to the flow of material wealth. Those who develop the Wealth Meridian report an almost magnetic pull toward spirit stones, as if the stones themselves wish to be found by someone who will use them properly."..
	 _NL.._NL.."Side note: Whether this is an actual meridian or refined intuition operating below conscious awareness is a debate that has lasted several hundred years."..
	 _NL.._NL.."Requires: Karma Clarity. Effect: +10% Spirit Stone income per level (max +100%)."},
	{id="rt_atk3",    name="Sovereign Strike",    tier=3,cost=3,maxLevels=10,effect="atkMult",value=0.08,requires="rt_talent2",
	 desc="Combat knowledge accumulated across multiple lives crystallises into something beyond technique. The Sovereign Strike is not a move — it is a state. Every strike carries the full weight of every fight you have ever fought in every life you have ever lived."..
	 _NL.._NL.."Side note: Opponents facing a Sovereign Strike cultivator have described the experience as fighting someone who already knows how the fight ends."..
	 _NL.._NL.."Requires: Ancestral Bone. Effect: +8% ATK multiplier per level (max +80%)."},
	-- TIER 4: Pinnacle
	{id="rt_pinnacle",name="Primordial Return",   tier=4,cost=5,maxLevels=10,effect="freeRoll",value=2,requires="rt_asc",
	 desc="You have cycled through enough lives that you begin to approach the state the ancient texts called Primordial Return — where the boundaries between your current self and all previous selves become permeable. Element affinities become available for free, as if past lives are lending their gains to the present."..
	 _NL.._NL.."Side note: The Primordial Return state is profoundly disorienting at first, then profoundly peaceful. You stop being one person and start being a lineage."..
	 _NL.._NL.."Requires: Ascendant Will. Effect: Every 5 reincs, +2 free element rerolls per level."},
	{id="rt_dao",     name="Dao Heart",           tier=4,cost=5,maxLevels=10,effect="allMult",value=0.05,requires="rt_qi3",
	 desc="At the pinnacle of cultivation theory lies not power but understanding. The Dao Heart is perfect clarity — every cultivation technique, Qi flow, and breakthrough threshold is seen not as a challenge but as a pattern you have always known. All multipliers amplify because you are no longer fighting your own cultivation."..
	 _NL.._NL.."Side note: The master Xu Wei spent forty years pursuing the Dao Heart before deciding it was not worth it. He then immediately had his best cultivation session in four decades."..
	 _NL.._NL.."Requires: Celestial Veins. Effect: +5% to ALL Qi multipliers per level (max +50%)."},
	{id="rt_nirvana4",name="Dissolution Mastery", tier=4,cost=5,maxLevels=10,effect="nirvanaQiBonus",value=10,requires="rt_hpmax3",
	 desc="True mastery of the Nirvana state means you no longer fear it — you seek it. Each dissolution becomes a deliberate act of self-refinement, burning away impurities at the soul level that no pill or formation can reach. The Qi bonus is almost secondary to what you become in the aftermath."..
	 _NL.._NL.."Side note: Most cultivators survive their first Nirvana by accident. Those who pursue Dissolution Mastery experience it deliberately — very wise or very foolish depending on who you ask."..
	 _NL.._NL.."Requires: Diamond Body. Effect: +10 additive Qi mult per Nirvana per level (max +100)."},
	{id="rt_fortune", name="Heaven's Treasury",   tier=4,cost=5,maxLevels=10,effect="ssIncome",value=0.15,requires="rt_ss3",
	 desc="The pinnacle of material cultivation — a state where the flow of resources toward you becomes almost automatic. Heaven's Treasury cultivators do not pursue wealth. Wealth arrives, as if the universe has decided they are the appropriate custodians of its material abundance."..
	 _NL.._NL.."Side note: There is a story about a Heaven's Treasury cultivator who sat down in a field to meditate and accidentally sat on a deposit of high-grade spirit stones. This surprised no one who knew them."..
	 _NL.._NL.."Requires: Wealth Meridian. Effect: +15% Spirit Stone income per level (max +150%). Doubles at max."},
	{id="rt_warlord", name="Eternal Warlord",     tier=4,cost=5,maxLevels=10,effect="atkMult",value=0.12,requires="rt_atk3",
	 desc="Beyond technique, beyond power — the Eternal Warlord has been in enough fights across enough lifetimes that their body has become a weapon in the purest sense. Not a sword that was forged, but a mountain worn by time into a cutting edge."..
	 _NL.._NL.."Side note: The term Eternal Warlord was originally meant as an insult — implying someone too stubborn to die properly. The people it was used against treated it as a compliment."..
	 _NL.._NL.."Requires: Sovereign Strike. Effect: +12% ATK per level (max +120%). +50 HP per level."},
}

-- ============================================================
-- REINCARNATION PATHS
-- Main paths: beast, demon, human
-- When player reincarnates and chooses a DIFFERENT main path, a hybrid sub-path is created.
-- Hybrid path = combination of both paths chosen across reincarnations.
-- ============================================================

-- All possible main path combinations -> hybrid sub-path definition
-- Key format: "pathA_pathB" (alphabetical order)
XianSystems.HYBRID_PATHS = {
	-- Beast + Demon = Blood Demon (savage power)
	beast_demon = {
		id="beast_demon", name="Blood Demon",  icon="血魔",
		color=Color3.fromRGB(200, 60, 80),
		desc="The savage hunger of the beast meets the dark will of the demon. Unrestrained destruction.",
		qiBase=7, hpRegen=true, karmaHalf=true,
		multBonus=0.30,
		pathExtensions={"Blood Fang","Crimson Domain","Howling Abyss"},
	},
	-- Beast + Human = Wild Sage (primal wisdom)
	beast_human = {
		id="beast_human", name="Wild Sage",    icon="野聖",
		color=Color3.fromRGB(120, 180, 80),
		desc="The instinct of the beast guided by human wisdom. Nature itself as your ally.",
		qiBase=4, hpRegen=true, insightGain=true,
		multBonus=0.25,
		pathExtensions={"Spirit Bond","Ancient Grove","Primal Dao"},
	},
	-- Demon + Human = Shadow Scholar (forbidden knowledge)
	demon_human = {
		id="demon_human", name="Shadow Scholar", icon="暗聖",
		color=Color3.fromRGB(140, 80, 200),
		desc="Human insight corrupted by demonic power. Knowledge without limits, wisdom without mercy.",
		qiBase=6, insightGain=true, karmaHalf=true,
		multBonus=0.28,
		pathExtensions={"Void Inscription","Soul Eater","Dark Enlightenment"},
	},
	-- All three paths across reincs -> Tri-Path Convergence
	beast_demon_human = {
		id="beast_demon_human", name="Tri-Path Sovereign", icon="三道皇",
		color=Color3.fromRGB(255, 200, 50),
		desc="One who has walked all three paths and transcended their limits. The pinnacle of mortal cultivation.",
		qiBase=9, hpRegen=true, insightGain=true, karmaHalf=true,
		multBonus=0.60,
		pathExtensions={"Heaven Sovereign","Eternal Convergence","Beyond All Paths"},
	},
}

-- Derive hybrid key from a set of paths experienced
function XianSystems.getHybridKey(pathsExperienced)
	-- pathsExperienced is an array of path ids (e.g. {"beast","demon"})
	local unique = {}
	local seen = {}
	for _, p in ipairs(pathsExperienced) do
		if not seen[p] then seen[p]=true; table.insert(unique, p) end
	end
	table.sort(unique)
	return table.concat(unique, "_")
end

-- ============================================================
-- QoL CULTIVATION COMMENTS
-- 10 comments per major realm, themed to realm power level
-- Displayed in the Cultivate tab under the cultivate button
-- ============================================================
XianSystems.CULTIVATE_COMMENTS = {
	-- Major Realm 0: Mortal Shell (Qi Gathering) - humble beginnings
	[0] = {
		"You sit beneath a cherry blossom tree, letting petals guide your breathing.",
		"A sparrow lands on your knee as you absorb the morning mist.",
		"You trace qi pathways with your fingers in the dirt, learning their shapes.",
		"The village elder watches you meditate by the river, nodding approvingly.",
		"You chase fireflies at dusk, each one a flicker of qi waiting to be caught.",
		"Seated by a stream, you count your breaths alongside the flowing water.",
		"A gentle rain falls as you cultivate under the temple eaves.",
		"You practice basic breathing forms, your qi barely stirring like still water.",
		"Mortal children play nearby as you hold your first true cultivation pose.",
		"A stick of incense burns as you attempt to circulate qi through your meridians.",
	},
	-- Major Realm 1: Awakened Body - becoming something more
	[1] = {
		"You spar with outer disciples at dawn, your body growing stronger with each blow.",
		"Cold mountain springs no longer chill you  -  your body generates its own warmth.",
		"You run the sect's training circuit three times before breakfast, barely winded.",
		"Your punches shatter stone now. The sect elders take note of your progress.",
		"You meditate atop a waterfall, letting the crashing qi wash through you.",
		"Fellow disciples challenge you in mock combat; you deflect their Qi blasts easily.",
		"You climb a cliff face bare-handed, feeling the mountain's own qi seep into you.",
		"Night cultivation is your favourite  -  the world's qi pools in darkness.",
		"Your meridians ache with expansion. You push through  -  the body must be remade.",
		"You lift a boulder the outer disciples struggled with, then crush it between your palms.",
	},
	-- Major Realm 2: Condensed Qi - hardening your core
	[2] = {
		"You forge your qi into a blade of compressed crystal in open combat training.",
		"The alchemy master invites you to assist  -  your qi control is now precise enough.",
		"Spirit beasts in the outer forest scatter when they sense your condensed aura.",
		"Your qi, once like water, now rings like struck jade against enemy attacks.",
		"You compress a full day's worth of qi into a single crystallised sphere in seconds.",
		"Sect elders debate giving you an inner chamber for your advancing cultivation.",
		"You shatter a spirit stone with your bare resonance alone  -  other disciples watch in awe.",
		"Your condensed qi forms visible ripples in the air as you exhale.",
		"You take on a commission hunting rogue spirit beasts near the sect outskirts.",
		"The sect formation master asks you to help reinforce the outer barrier  -  you agree.",
	},
	-- Major Realm 3: Golden Core - power made manifest
	[3] = {
		"Your Golden Core pulses. You sense the sect's entire formation map in your mind.",
		"You challenge an elder to a sparring match and hold your own for thirty exchanges.",
		"A golden aura surrounds you when you draw upon the Core. Disciples part before you.",
		"You are sent to negotiate with a rival sect  -  your core radiates enough pressure to end the argument before it begins.",
		"A rogue cultivator sect attempts to ambush your trade caravan. They flee after one look at your aura.",
		"You begin taking on disciples of your own. The responsibility weighs pleasantly.",
		"Spirit beasts of the inner mountain bow their heads as you pass through.",
		"You sit in deep trance for three days, refining gold threads throughout your vessel.",
		"The sect patriarch invites you to inner council meetings. You have arrived.",
		"You craft your first Earth-grade pill single-handedly. The alchemy hall erupts in cheers.",
	},
	-- Major Realm 4: Nascent Soul - self becomes something more
	[4] = {
		"Your nascent soul floats above your body during deep meditation, exploring the spirit realm.",
		"You attend a sect conference as a representative  -  other Nascent Soul cultivators regard you as an equal.",
		"Rival sect masters challenge you to spirit-realm duels. You walk away victorious.",
		"You project your nascent soul across the mountain range to scout for threats.",
		"Demons of the outer planes begin to take notice of your soul's resonance.",
		"You spend a week fused with the spirit of a sky-born eagle, learning its sight.",
		"The mountains tremble faintly when you draw on your full soul resonance.",
		"You awaken an ancient spirit formation buried beneath the sect for centuries.",
		"In your dreams, past lives speak. You are not the first to walk this path.",
		"You sit at the boundary between the mortal and spirit realms, perfectly balanced.",
	},
	-- Major Realm 5: Spirit Refining - fire that burns the self clean
	[5] = {
		"You engage in open battle against a sect master who once challenged the patriarch. You end it in minutes.",
		"Fighting against a sect master who commands a hundred disciples, you hold them all at bay with your aura alone.",
		"A heavenly tribulation descends. You stand in the lightning and laugh.",
		"Other Spirit Refining cultivators journey weeks to seek your counsel.",
		"You refine a core impurity that has plagued you for decades  -  it burns away in an instant.",
		"The void itself ripples when you exert full power. Space folds around your strikes.",
		"Ancient demonic beasts of the Spirit Refining stage kneel in submission before you.",
		"You spend a full season fused with a world-vein, absorbing its primordial memories.",
		"Sect masters of lesser sects prostrate themselves when you enter their territory.",
		"You construct a personal domain  -  a pocket realm seeded from your own spirit sea.",
	},
	-- Major Realm 6: Immortal - beyond all mortal limits
	[6] = {
		"Stars bend to acknowledge your presence as you ascend through the heavenly barrier.",
		"You sit in council with true immortals who have lived ten thousand years.",
		"The heavenly dao inscribes your name in the immortal register. The world knows it.",
		"Mortal kingdoms rise and fall in the time it takes you to complete one breathing cycle.",
		"Deities of lesser heavens approach you as a peer. Some bow.",
		"You reshape a mountain range with a gesture, carving your personal cultivation ground.",
		"Ancient immortal weapons recognise your authority and offer themselves freely.",
		"You walk between realms at will, the boundary between planes as thin as mist.",
		"The primordial chaos from before creation whispers its secrets to you alone.",
		"You look back at the mortal world from which you came and feel only peace.",
	},
}

-- Pick a random QoL comment based on current major realm and qi progress (0-1)
-- qiProgress closer to 1 = later comments (stronger flavor)
function XianSystems.getCultivateComment(majorRealm, qiProgress)
	local pool = XianSystems.CULTIVATE_COMMENTS[majorRealm] or XianSystems.CULTIVATE_COMMENTS[0]
	-- Weight toward later comments as qiProgress increases
	local minIdx = 1
	local maxIdx = #pool
	local weightedIdx = math.floor(minIdx + (maxIdx - minIdx) * qiProgress)
	weightedIdx = math.max(minIdx, math.min(maxIdx, weightedIdx))
	-- Add some randomness around the weighted index
	local lo = math.max(1, weightedIdx - 2)
	local hi = math.min(#pool, weightedIdx + 2)
	return pool[math.random(lo, hi)]
end

-- ============================================================
-- REINC STATE HELPERS
-- ============================================================
-- Call this when player reincarnates
function XianSystems.applyReincarnation(G)
	G.reincarnations = (G.reincarnations or 0) + 1
	if not G.pathsExperienced then G.pathsExperienced = {} end
	table.insert(G.pathsExperienced, G.path)
	G.reincPoints = (G.reincPoints or 0) + 1
	local treeBonus = 0
	if G.reincTreeNodes and G.reincTreeNodes["rt_mult1"] then treeBonus = treeBonus + 0.25 end
	if G.reincTreeNodes and G.reincTreeNodes["rt_asc"] then treeBonus = treeBonus * 1.5 end
	local perReincMult = XianSystems.BASE_MULT_PER_REINC + treeBonus
	G.reincMultBonus = (G.reincMultBonus or 0) + perReincMult
	if G.reincTreeNodes and G.reincTreeNodes["rt_pinnacle"] and G.reincarnations % 5 == 0 then
		G.pendingFreeRolls = (G.pendingFreeRolls or 0) + 1
	end
	-- Hybrid path
	local hybridKey = XianSystems.getHybridKey(G.pathsExperienced)
	local hybridData = XianSystems.HYBRID_PATHS[hybridKey]
	if hybridData then
		G.hybridPath = hybridKey
		G.hybridPathData = hybridData
		G.reincMultBonus = G.reincMultBonus + hybridData.multBonus
	end
	-- Re-roll talent on reincarnation
	-- Minimum = nirvanas * 10 (first nirvana = min 10, second = min 20, etc.)
	-- rt_talent_floor node adds +500 on top of nirvana floor
	local RNG = Random.new()
	local nirvanaMin = math.max(1, (G.nirvanas or 0) * 10)
	local minTalent = nirvanaMin
	if G.reincTreeNodes and G.reincTreeNodes["rt_talent_floor"] then
		minTalent = minTalent + 500
	end
	minTalent = math.min(minTalent, 9999)  -- cap so there's always some variance
	local rawRoll = RNG:NextInteger(minTalent, 10000)
	G.talent = math.max(minTalent, rawRoll)
	G.talentMult = G.talent  -- display only; recalcMult computes from G.talent directly
	-- Reset cultivation progress
	G.qi = 0; G.majorRealm = 0; G.minorRealm = 0
	G.hpMax = 30 + G.reincarnations * (G.reincTreeNodes and G.reincTreeNodes["rt_hp1"] and 30 or 0)
	G.hp = G.hpMax; G.qiMax = 50
	G.upgradeMultBonus = 0
	G.upgradeLevels = {focus=0,breath=0,vessel=0,seedlink=0,dao=0}
	return hybridData
end

-- Get required reincarnations for Nirvana N (exponential)
-- 1st: 3, 2nd: ~8, 3rd: ~18, 4th: ~35, 5th: ~60
function XianSystems.getNirvanaReincReq(nirvanasCompleted)
	local n = nirvanasCompleted or 0
	return math.floor(3 * (1.8 ^ n) + n * 5)
end

-- Check if player can perform Nirvana
function XianSystems.canNirvana(G)
	local req = XianSystems.getNirvanaReincReq(G.nirvanas or 0)
	if G.reincarnations < req then
		return false, "Need "..req.." reincarnations. (Have "..G.reincarnations..")"
	end
	return true, ""
end

-- Calculate CD reduction from reincarnation tree
function XianSystems.getReincCDReduction(G)
	if not G.reincTreeNodes then return 0 end
	local reduction = 0
	if G.reincTreeNodes["rt_cd2"] then
		reduction = reduction + 0.5 * (G.reincarnations or 0)
	end
	return math.min(reduction, 2.0) -- cap at -2s reduction
end

-- Calculate qi gain bonus from reincarnation tree
function XianSystems.getReincQiBonus(G)
	local levels = G.reincTreeLevels or G.reincTreeNodes or {}
	local bonus = 1.0
	local reincs = G.reincarnations or 0

	-- Tier 1-3 Qi nodes: each level adds value * reincs
	local function lv(id) return type(levels[id])=="number" and levels[id] or (levels[id] and 1 or 0) end
	bonus = bonus + lv("rt_qi1") * 0.05 * reincs   -- +5%/lv/reinc
	bonus = bonus + lv("rt_qi2") * 0.10 * reincs   -- +10%/lv/reinc
	bonus = bonus + lv("rt_qi3") * 0.15 * reincs   -- +15%/lv/reinc
	-- Tier 4 all-mult node
	local daoLv = lv("rt_dao")
	if daoLv > 0 then bonus = bonus * (1 + daoLv * 0.02) end
	return math.max(1.0, bonus)
end


-- ============================================================
-- CLAN SYSTEM v8.0
-- Clans have: rarity, weapon/martial type, qi multiplier,
-- special ability (all rarities: weapon synergy if player rolled matching weapon),
-- and unique martial skills.
-- ============================================================

-- Rarity tier multipliers
XianSystems.CLAN_RARITY_MULT = {
	Common    = 0.10,
	Uncommon  = 0.25,
	Rare      = 0.45,
	Epic      = 0.70,
	Legendary = 1.10,
	Mythic    = 2.00,
}

-- Unified rarity color table  -  covers all rarities including new element tiers
XianSystems.CLAN_RARITY_COLORS = {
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

-- Weapon synergy bonus per rarity (Qi mult bonus when weapon type matches clan type)
XianSystems.WEAPON_SYNERGY_BONUS = {
	Common       = 0.05,
	Uncommon     = 0.10,
	Rare         = 0.18,
	Epic         = 0.30,
	Transcendent = 0.45,
	Celestial    = 0.65,
	Legendary    = 0.50,
	Mythic       = 1.00,
	Divine       = 1.50,
}

-- Returns extra Qi mult if player's weapon matches clan weaponType
function XianSystems.getWeaponSynergyBonus(G)
	if not G.clan or not G.weapon then return 0 end
	local clan, weapon = G.clan, G.weapon
	if not clan.weaponType or not weapon.weaponType then return 0 end
	if clan.weaponType == weapon.weaponType then
		return XianSystems.WEAPON_SYNERGY_BONUS[clan.rarity] or 0
	end
	return 0
end

-- weaponType: "sword","spear","fist","bow","staff","sabre","whip","hidden","dual","body","dagger","blunt"
-- specialAbility now present on ALL rarities (weapon synergy); Legendary/Mythic get stronger abilities
-- qiMult: base mult added; vitalMult: HP mult; insightMult; karmaMod: per-cultivate karma

XianSystems.CLANS = {





	-- ===================== COMMON CLANS =====================




	{




		id="stone_fist", name="Stone Fist Clan", rarity="Common",




		icon="石", weaponType="fist",




		desc="A clan of common laborers who refined their bodies into weapons.",




		qiMult=0.50, vitalMult=1.05, insightMult=1.0, karmaMod=0,




		martialSkills={"Iron Body Strike","Rock Smash","Seismic Stomp"},




		specialAbility=nil,




	},




	{




		id="river_bow", name="River Bend Bowmen", rarity="Common",




		icon="弓", weaponType="bow",




		desc="Hunters who learned to read the wind and shoot between heartbeats.",




		qiMult=0.50, vitalMult=1.05, insightMult=1.05, karmaMod=0,




		martialSkills={"Wind-Read Arrow","Still-Water Shot","Triple Loose"},




		specialAbility=nil,




	},




	{




		id="willow_staff", name="Willow Branch Clan", rarity="Common",




		icon="杖", weaponType="staff",




		desc="Wandering monks who use staff-work as moving meditation.",




		qiMult=0.50, vitalMult=1.05, insightMult=1.08, karmaMod=1,




		martialSkills={"Sweeping Branch","Monk's Pivot","Heaven-Ground Press"},




		specialAbility=nil,




	},





	-- ===================== UNCOMMON CLANS =====================




	{




		id="twin_fang", name="Twin Fang Sabre Clan", rarity="Uncommon",




		icon="双", weaponType="dual",




		desc="Practitioners of paired sabres  -  one strikes as the other guards.",




		qiMult=1.25, vitalMult=1.10, insightMult=1.0, karmaMod=0,




		martialSkills={"Mirror Slash","Fang Split","Spinning Chaos Form","Cross Reap"},




		specialAbility=nil,




	},




	{




		id="iron_spear", name="Iron Blood Spear Clan", rarity="Uncommon",




		icon="矛", weaponType="spear",




		desc="A clan whose spearwork is said to pierce through formations alone.",




		qiMult=1.25, vitalMult=1.10, insightMult=1.0, karmaMod=0,




		martialSkills={"Dragon Thrust","Formation Pierce","Sky Sweep","Blood Rush Charge"},




		specialAbility=nil,




	},




	{




		id="silk_whip", name="Silk Thread Whip Clan", rarity="Uncommon",




		icon="鞭", weaponType="whip",




		desc="Their whipwork flows like silk but strikes like thunder.",




		qiMult=1.25, vitalMult=1.10, insightMult=1.10, karmaMod=0,




		martialSkills={"Thread Bind","Lashing Wave","Coil and Strike","Viper's Tongue"},




		specialAbility=nil,




	},




	{




		id="shadow_hidden", name="Shadow Needle Clan", rarity="Uncommon",




		icon="针", weaponType="hidden",




		desc="Masters of hidden weapons  -  their attacks come from nowhere.",




		qiMult=1.25, vitalMult=1.10, insightMult=1.15, karmaMod=-1,




		martialSkills={"Needle Storm","Pressure Point Strike","Ghost Step","Vanishing Throw"},




		specialAbility=nil,




	},





	-- ===================== RARE CLANS =====================




	{




		id="flame_sabre", name="Crimson Flame Sabre Clan", rarity="Rare",




		icon="炎", weaponType="sabre",




		desc="Their sabre techniques channel fire qi, leaving trails of combustion.",




		qiMult=1.75, vitalMult=1.20, insightMult=1.0, karmaMod=0,




		martialSkills={"Flame Draw","Inferno Arc","Cinder Dash","Burning Sun Form","Ember Finish"},




		specialAbility=nil,




	},




	{




		id="jade_fist", name="Jade Mountain Fist Clan", rarity="Rare",




		icon="碧", weaponType="fist",




		desc="Their body tempering method condenses qi into jade-hard flesh.",




		qiMult=1.75, vitalMult=1.20, insightMult=1.0, karmaMod=0,




		martialSkills={"Jade Barrier Break","Mountain Root Stance","Avalanche Palm","Fissure Kick","Iron Jade Mantle"},




		specialAbility=nil,




	},




	{




		id="storm_bow", name="Stormcaller Bow Clan", rarity="Rare",




		icon="風弓", weaponType="bow",




		desc="They summon storm qi into each shot, each arrow carrying lightning.",




		qiMult=1.75, vitalMult=1.20, insightMult=1.12, karmaMod=0,




		martialSkills={"Thunderhead Shot","Rain of Arrows","Cyclone Draw","Lightning Loose","Eye of the Storm"},




		specialAbility=nil,




	},




	{




		id="void_staff", name="Void Resonance Staff Clan", rarity="Rare",




		icon="虚杖", weaponType="staff",




		desc="Their staff techniques open micro-tears in space, destabilising opponents.",




		qiMult=1.75, vitalMult=1.20, insightMult=1.15, karmaMod=0,




		martialSkills={"Spatial Crack","Void Slam","Resonance Pulse","Staff of Nothingness","Collapse Point"},




		specialAbility=nil,




	},





	-- ===================== EPIC CLANS =====================




	{




		id="azure_sword", name="Azure Heaven Sword Clan", rarity="Epic",




		icon="蒼剑", weaponType="sword",




		desc="The foremost sword clan of the human path. Their techniques reach toward heaven.",




		qiMult=3.50, vitalMult=1.35, insightMult=1.20, karmaMod=2,




		martialSkills={"Heaven Splitting Slash","Azure Parry","Sword Intent Burst","Rising Dragon Thrust","Celestial Edge Form","Star-Step Slash"},




		specialAbility=nil,




	},




	{




		id="blood_spear", name="Blood Tide Spear Clan", rarity="Epic",




		icon="血矛", weaponType="spear",




		desc="A demon-path spear clan that draws power from wounds  -  their own and enemies'.",




		qiMult=3.50, vitalMult=1.35, insightMult=1.0, karmaMod=-3,




		martialSkills={"Blood Tide Surge","Wound Harvest","Crimson Formation Breaker","Demon Spiral Thrust","Red Tide Form","Soul Pierce"},




		specialAbility=nil,




	},




	{




		id="beast_claw", name="Primal Beast Claw Clan", rarity="Epic",




		icon="爪", weaponType="body",




		desc="Beast-path practitioners who shed weapons entirely, fighting with qi-infused claws.",




		qiMult=3.50, vitalMult=1.35, insightMult=1.0, karmaMod=0,




		martialSkills={"Rending Strike","Predator's Rush","Beast Howl Burst","Claw Tornado","Primordial Frenzy","Alpha's Roar"},




		specialAbility=nil,




	},




	{




		id="ghost_dual", name="Ghost Step Dual Blade Clan", rarity="Epic",




		icon="幽双", weaponType="dual",




		desc="Their dual-blade footwork is so refined they appear to fight as ghosts.",




		qiMult=3.50, vitalMult=1.35, insightMult=1.18, karmaMod=-1,




		martialSkills={"Ghost Flicker","Dual Phantom Slash","Phase Step","Mirror Image Form","Shadow Reap","Vanishing Finale"},




		specialAbility=nil,




	},





	-- ===================== LEGENDARY CLANS =====================




	{




		id="celestial_sword", name="Celestial Edict Sword Clan", rarity="Legendary",




		icon="天剑", weaponType="sword",




		desc="Heaven itself acknowledged their sword dao. Their blade carries the weight of divine law.",




		qiMult=15.50, vitalMult=1.90, insightMult=1.30, karmaMod=5,




		martialSkills={"Edict Slash","Heaven's Judgment","Divine Parry","Sword Soul Manifestation","Celestial Form  -  Seven Stars","Law of the Blade","Immortal Edge"},




		specialAbility={




			id="heaven_edict", name="Heaven's Edict",




			desc="When cultivating, 10% chance to proc a divine pulse: doubles Qi gain for that press. Insight +1 per breakthrough.",




			triggerChance=0.10, qiDoublePulse=true, insightPerBreakthrough=1,




		},




	},




	{




		id="void_fist", name="Void Annihilation Fist Clan", rarity="Legendary",




		icon="虚拳", weaponType="fist",




		desc="They discovered that the void between atoms holds infinite power.",




		qiMult=15.50, vitalMult=1.90, insightMult=1.15, karmaMod=0,




		martialSkills={"Void Crush","Annihilation Palm","Null Field Strike","Collapse Fist","Space-Rend Uppercut","Void God Form","Zero Point Burst"},




		specialAbility={




			id="void_annihilation", name="Void Annihilation",




			desc="Every 10 cultivations, release a void burst: +25% Qi gain for 5 presses. Ignores 20% of enemy defense (cosmetic).",




			triggerEvery=10, qiBurstPercent=0.25, burstDuration=5,




		},




	},




	{




		id="phoenix_whip", name="Undying Phoenix Whip Clan", rarity="Legendary",




		icon="凰鞭", weaponType="whip",




		desc="Their whip techniques are fuelled by phoenix fire  -  wounds heal as they fight.",




		qiMult=15.50, vitalMult=1.90, insightMult=1.10, karmaMod=3,




		martialSkills={"Rebirth Lash","Phoenix Coil","Undying Loop","Scorching Silk","Flame Veil Form","Feather's Edge","Resurrection Strike"},




		specialAbility={




			id="phoenix_rebirth", name="Phoenix Rebirth",




			desc="On breakthrough, restore 30% max HP. Cultivation restores +1 HP each press.",




			hpOnBreakthrough=0.30, hpPerCultivate=1,




		},




	},




	{




		id="demon_spear", name="Asura Demon Spear Clan", rarity="Legendary",




		icon="修矛", weaponType="spear",




		desc="Forged in the deepest demon wars. Their spear form embodies Asura's wrath.",




		qiMult=15.50, vitalMult=1.90, insightMult=1.0, karmaMod=-8,




		martialSkills={"Asura's Wrath","Demon King Thrust","Blood River Form","Hell Gate Pierce","Ten-Thousand Spears","Titan Sweep","Oblivion Finish"},




		specialAbility={




			id="asura_wrath", name="Asura's Wrath",




			desc="Negative karma powers you: for every -10 karma below 0, gain +0.05 Qi multiplier (max +0.50).",




			karmaMultPerTen=0.05, maxKarmaBonus=0.50,




		},




	},





	-- ===================== MYTHIC CLANS =====================




	{




		id="primordial_body", name="Primordial Dragon Body Clan", rarity="Mythic",




		icon="元龍", weaponType="body",




		desc="Descendants of the first dragon who shed its form to seed the mortal world. Their bodies are the weapon.",




		qiMult=24.50, vitalMult=2.50, insightMult=1.50, karmaMod=0,




		martialSkills={"Dragon Sovereign Strike","World Shaking Stomp","True Dragon Roar","Scales of Heaven","Primordial Breath","Coiling Abyss Form","Heaven-Rending Claw","Origin Dragon Ascent"},




		specialAbility={




			id="dragon_bloodline_surge", name="Dragon Bloodline Surge",




			desc="Every major realm breakthrough: permanent +0.10 Qi multiplier (stacks). Dragon aura intimidates  -  +2 Karma per cultivation cycle.",




			multPerBreakthrough=0.10, karmaPerCycle=2, cycleLength=20,




		},




	},




	{




		id="tao_sword", name="True Tao Sword Clan", rarity="Mythic",




		icon="道剑", weaponType="sword",




		desc="They did not learn the sword. They became it. Their technique has no name because it IS the Tao.",




		qiMult=24.50, vitalMult=2.50, insightMult=2.00, karmaMod=10,




		martialSkills={"Nameless Cut","Tao Resonance Form","Heaven and Earth Cleave","The Formless Blade","Wordless Scripture Strike","One With All Things","Final Tao Edge","Beyond Technique"},




		specialAbility={




			id="tao_resonance", name="True Tao Resonance",




			desc="Insight fuels Qi: every 10 Insight, gain +0.05 permanent Qi multiplier. Cultivate comment always shows pinnacle flavour.",




			insightMultPer10=0.05, pinnacleComments=true,




		},




	},





	-- ===================== TRANSCENDENT CLANS (2.5%) =====================
	{
		id="heaven_sovereign", name="Heaven Sovereign Clan", rarity="Transcendent",
		icon="天尊", weaponType="sword",
		desc="Descendants of those who once sat alongside heaven. Their sword qi reshapes the battlefield.",
		qiMult=6.00, vitalMult=1.50, insightMult=1.30, karmaMod=0,
		martialSkills={"Heaven Decree Strike","Sovereign Edict","Celestial Edge","Throne Slash","Heavenly Mandate"},
		specialAbility=nil,
	},
	{
		id="void_weave", name="Void Weave Clan", rarity="Transcendent",
		icon="虛織", weaponType="hidden",
		desc="Masters of spatial technique. Their hidden weapons phase through defenses.",
		qiMult=6.00, vitalMult=1.50, insightMult=1.60, karmaMod=-2,
		martialSkills={"Phase Needle","Space Fold Strike","Dimensional Cut","Ghost Void Throw","Nullspace Pierce"},
		specialAbility=nil,
	},
	{
		id="starborn_spear", name="Starborn Spear Clan", rarity="Transcendent",
		icon="星矛", weaponType="spear",
		desc="Forged under falling stars. Their spear techniques carry the weight of collapsed suns.",
		qiMult=6.00, vitalMult=1.50, insightMult=1.20, karmaMod=0,
		martialSkills={"Meteor Thrust","Comet Sweep","Star Collapse Form","Nova Lance","Supernova Finish"},
		specialAbility=nil,
	},
	-- ===================== CELESTIAL CLANS (1%) =====================
	{
		id="dao_blade", name="Dao Blade Clan", rarity="Celestial",
		icon="道刃", weaponType="sword",
		desc="Their swordsmanship has transcended technique  -  each strike is a law of the universe.",
		qiMult=9.50, vitalMult=1.70, insightMult=1.50, karmaMod=0,
		martialSkills={"Dao Principle Cut","Universal Law Slash","Nameless Sword","The Edge of Heaven","One True Strike"},
		specialAbility={id="dao_resonance", desc="Dao Resonance: each cultivate tick has 5% chance to grant +0.1 Qi mult for 10s.", procChance=0.05, tempMultBonus=0.1, tempDuration=10},
	},
	{
		id="immortal_body", name="Immortal Iron Body Clan", rarity="Celestial",
		icon="仙體", weaponType="fist",
		desc="Their flesh has been refined past the point of mortality. Blows that would kill gods merely inconvenience them.",
		qiMult=9.50, vitalMult=1.70, insightMult=1.10, karmaMod=0,
		martialSkills={"Undying Fist","Immortal Fortress","Heaven Crushing Blow","Iron Will Strike","Transcendence Palm"},
		specialAbility={id="iron_immortal", desc="Iron Immortal: HP lost in combat recovered 50% on breakthrough.", hpRestoreOnBreak=0.50},
	},
	-- ===================== DIVINE CLANS (0.01%) =====================
	{
		id="creation_sword", name="Sword of Creation Clan", rarity="Divine",
		icon="創劍", weaponType="sword",
		desc="Legend says their ancestor split heaven from earth with a single stroke. They carry that memory in their blood.",
		qiMult=38.50, vitalMult=4.00, insightMult=2.00, karmaMod=0,
		martialSkills={"World Severing Cut","Heaven-Earth Divide","The First Sword","Creation Arc","Primordial Stroke"},
		specialAbility={id="first_sword", desc="First Sword: breakthrough always gives +1.0 Qi mult bonus (permanent).", multPerBreak=1.0},
	},
	{
		id="void_body_divine", name="Divine Void Body Clan", rarity="Divine",
		icon="神虛", weaponType="body",
		desc="Their bodies have become one with the void. They exist in all places and none simultaneously.",
		qiMult=38.50, vitalMult=4.00, insightMult=2.50, karmaMod=0,
		martialSkills={"Omnipresent Strike","Void Manifestation","Non-Being Form","Boundless Void Crush","The Last Art"},
		specialAbility={id="void_body", desc="Void Body: immune to Qi drain debuffs. All multipliers +20% while HP above 80%.", immuneToQiDrain=true, highHpMult=0.20},
	},
}





-- ============================================================




-- BLOODLINE SYSTEM




-- Bloodlines give permanent stat multipliers across ALL lives.




-- Some paths cause karma debuffs via bloodline resonance.




-- ============================================================




XianSystems.BLOODLINES = {




	-- ===================== COMMON BLOODLINES =====================



	{



		id="mortal_vein", name="Mortal Vein", rarity="Common",



		icon="凡", color=Color3.fromRGB(160,160,160),



		desc="The blood of ordinary people. No special power, but resilience and stubbornness run deep.",



		qiMult=0.50, vitalMult=1.05, insightMult=1.0, karmaMod=0,



		pathAffinity=nil,



	},



	{



		id="earth_root", name="Earth Root Bloodline", rarity="Common",



		icon="根", color=Color3.fromRGB(140,110,70),



		desc="Descended from mountain hermits. Their qi is slow but accumulates like stone.",



		qiMult=0.50, vitalMult=1.08, insightMult=1.0, karmaMod=0,



		pathAffinity=nil,



	},



	{



		id="river_born", name="River Born Bloodline", rarity="Common",



		icon="河", color=Color3.fromRGB(80,160,220),



		desc="Born beside great rivers, they absorb water qi passively.",



		qiMult=0.50, vitalMult=1.10, insightMult=1.02, karmaMod=0,



		pathAffinity=nil,



	},




	-- ===================== UNCOMMON BLOODLINES =====================



	{



		id="wolf_blood", name="Wolf Blood", rarity="Uncommon",



		icon="狼", color=Color3.fromRGB(160,180,200),



		desc="Hunters' descendants. Their vital force surges in dangerous moments.",



		qiMult=1.25, vitalMult=1.20, insightMult=1.0, karmaMod=0,



		pathAffinity="beast",



		pathAffinityBonus={qiMult=0.05},



	},



	{



		id="shadow_born", name="Shadow Born", rarity="Uncommon",



		icon="影", color=Color3.fromRGB(80,60,120),



		desc="Their shadow is deeper than normal. They feel at home in darkness and deception.",



		qiMult=1.25, vitalMult=1.0, insightMult=1.15, karmaMod=-2,



		pathAffinity="demon",



		pathAffinityBonus={qiMult=0.08, karmaMod=-1},



	},



	{



		id="sage_root", name="Sage Root Bloodline", rarity="Uncommon",



		icon="賢", color=Color3.fromRGB(100,180,240),



		desc="Descendants of wandering scholars. Insight flows naturally to them.",



		qiMult=1.25, vitalMult=1.0, insightMult=1.25, karmaMod=1,



		pathAffinity="human",



		pathAffinityBonus={insightMult=0.10, karmaMod=2},



	},



	{



		id="iron_flesh", name="Iron Flesh Bloodline", rarity="Uncommon",



		icon="鉄", color=Color3.fromRGB(180,180,200),



		desc="Their skin has a faint metallic sheen. Blows that would break others merely dent them.",



		qiMult=1.25, vitalMult=1.30, insightMult=1.0, karmaMod=0,



		pathAffinity=nil,



	},




	-- ===================== RARE BLOODLINES =====================



	{



		id="phoenix_blood", name="Phoenix Bloodline", rarity="Rare",



		icon="凰血", color=Color3.fromRGB(255,100,60),



		desc="A spark of the undying phoenix lives in their veins. They cultivate faster after hardship.",



		qiMult=1.75, vitalMult=1.25, insightMult=1.10, karmaMod=0,



		pathAffinity=nil,



		specialBloodlineEffect={desc="On breakthrough: Qi restored to 20% of new cap automatically.", hpRestoreOnBreak=0.20},



	},



	{



		id="void_touched", name="Void-Touched Bloodline", rarity="Rare",



		icon="虚血", color=Color3.fromRGB(120,80,200),



		desc="Something beyond the void brushed their ancestor. Space folds near them.",



		qiMult=1.75, vitalMult=1.0, insightMult=1.20, karmaMod=-3,



		pathAffinity="demon",



		pathAffinityBonus={qiMult=0.10},



		specialBloodlineEffect={desc="Void-touched: cultivate CD reduced by 0.3s.", cdReduction=0.3},



	},



	{



		id="storm_heir", name="Storm Heir Bloodline", rarity="Rare",



		icon="雷血", color=Color3.fromRGB(220,200,60),



		desc="Lightning runs in their blood. Their qi crackles with unspent thunder.",



		qiMult=1.75, vitalMult=1.10, insightMult=1.10, karmaMod=0,



		pathAffinity=nil,



		specialBloodlineEffect={desc="Thunder pulse: 5% chance per cultivate to double Qi gain.", thunderChance=0.05},



	},



	{



		id="ancient_sage", name="Ancient Sage Bloodline", rarity="Rare",



		icon="古賢", color=Color3.fromRGB(160,220,200),



		desc="Their lineage stretches to the first human cultivators. Wisdom echoes in their bones.",



		qiMult=1.75, vitalMult=1.05, insightMult=1.35, karmaMod=3,



		pathAffinity="human",



		pathAffinityBonus={insightMult=0.15, karmaMod=3},



		specialBloodlineEffect={desc="Insight over 15 gives +0.02 Qi mult per point above 15.", insightThresholdMult=0.02},



	},




	-- ===================== EPIC BLOODLINES =====================



	{



		id="dragon_vein", name="Dragon Vein Bloodline", rarity="Epic",



		icon="龍脉", color=Color3.fromRGB(255,160,0),



		desc="True dragon blood  -  diluted over centuries, but still roars when provoked.",



		qiMult=3.50, vitalMult=1.40, insightMult=1.20, karmaMod=0,



		pathAffinity=nil,



		specialBloodlineEffect={desc="Dragon vein: HP max grows by +5 every major realm breakthrough. Aura visible to NPCs.", hpPerBreakthrough=5},



	},



	{



		id="demon_king_heir", name="Demon King Heir", rarity="Epic",



		icon="魔王裔", color=Color3.fromRGB(180,40,80),



		desc="Descended from a fallen demon king. Immense raw power, unstable karma.",



		qiMult=3.50, vitalMult=1.35, insightMult=1.0, karmaMod=-6,



		pathAffinity="demon",



		pathAffinityBonus={qiMult=0.20, vitalMult=0.10, karmaMod=-4},



		specialBloodlineEffect={desc="Below -30 karma: +0.20 bonus Qi mult. Below -60 karma: +0.40 bonus Qi mult.", demonicSurge=true},



	},



	{



		id="celestial_root", name="Celestial Root Bloodline", rarity="Epic",



		icon="天根", color=Color3.fromRGB(200,220,255),



		desc="Heaven left a thread of itself in this line. They advance faster toward immortality.",



		qiMult=3.50, vitalMult=1.15, insightMult=1.45, karmaMod=5,



		pathAffinity="human",



		pathAffinityBonus={insightMult=0.20, karmaMod=5, qiMult=0.10},



		specialBloodlineEffect={desc="Qi needed per stage -10% (breakthrough comes 10% faster).", qiNeededReduction=0.10},



	},




	-- ===================== LEGENDARY BLOODLINES =====================



	{



		id="true_dragon", name="True Dragon Blood", rarity="Legendary",



		icon="真龍", color=Color3.fromRGB(255,215,0),



		desc="Undiluted. A single drop of true dragon blood courses through them. The world bows.",



		qiMult=15.50, vitalMult=2.00, insightMult=1.50, karmaMod=0,



		pathAffinity=nil,



		specialBloodlineEffect={



			desc="Dragon Sovereign: +0.15 Qi mult per major realm (permanent). +10 HP per stage breakthrough. 10% chance of double Qi per cultivate.",



			multPerRealm=0.15, hpPerStage=10, doubleQiChance=0.10,



		},



	},



	{



		id="fallen_immortal", name="Fallen Immortal Bloodline", rarity="Legendary",



		icon="墮仙", color=Color3.fromRGB(200,180,255),



		desc="An immortal once fell from grace and left descendants. Power and tragedy in equal measure.",



		qiMult=15.50, vitalMult=1.50, insightMult=1.70, karmaMod=-10,



		pathAffinity=nil,



		specialBloodlineEffect={



			desc="Fallen Grace: karma below -20 gives +0.30 Qi mult. Insight permanently generates +0.01 mult per 5 insight above 10.",



			fallenGraceThreshold=-20, fallenGraceBonus=0.30, insightMult2=0.01,



		},



	},



	{



		id="primordial_chaos", name="Primordial Chaos Bloodline", rarity="Legendary",



		icon="混沌", color=Color3.fromRGB(220,100,200),



		desc="Before yin and yang, there was chaos. They carry it.",



		qiMult=15.50, vitalMult=1.60, insightMult=1.60, karmaMod=0,



		pathAffinity=nil,



		specialBloodlineEffect={



			desc="Chaos Surge: every cultivation, 8% chance of a random bonus (double Qi, +5 HP, or +1 Insight).",



			chaosSurgeChance=0.08,



		},



	},

	-- ===================== MYTHIC BLOODLINES =====================
	{
		id="void_emperor", name="Void Emperor Bloodline", rarity="Mythic",
		icon="虛皇", color=Color3.fromRGB(180,60,255),
		desc="Born from the boundary between existence and void. Reality itself bends to their will.",
		qiMult=24.50, vitalMult=2.80, insightMult=2.00, karmaMod=0,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Void Sovereign: Every 10 cultivations grants +0.5 Qi mult (stacks). Breakthrough always 100%.",
			cultivateStackBonus=0.5, cultivateStackInterval=10, alwaysBreakthrough=true,
		},
	},
	{
		id="primordial_ancestor", name="Primordial Ancestor Blood", rarity="Mythic",
		icon="始祖", color=Color3.fromRGB(255,200,50),
		desc="Blood of those who existed before the heavens were formed. The oldest power.",
		qiMult=24.50, vitalMult=2.80, insightMult=1.80, karmaMod=0,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Ancient Authority: Qi mult x1.5 after every major breakthrough. Sect ranks need 30% less XP.",
			postBreakthroughMult=1.5, sectXpReduction=0.30,
		},
	},

	-- ===================== TRANSCENDENT BLOODLINES (2.5%) =====================
	{
		id="heaven_fragment", name="Heaven Fragment Blood", rarity="Transcendent",
		icon="天碎", color=Color3.fromRGB(100,240,220),
		desc="A fragment of heavenly qi crystallised in the blood. Accelerates all cultivation.",
		qiMult=6.00, vitalMult=1.60, insightMult=1.30, karmaMod=0,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Heaven Pulse: every 5th cultivate grants +0.2 qi mult bonus for 30 seconds.",
			pulseInterval=5, tempMult=0.2, tempDuration=30,
		},
	},
	{
		id="star_meridian", name="Star Meridian Blood", rarity="Transcendent",
		icon="星脈", color=Color3.fromRGB(180,200,255),
		desc="Meridians aligned with stellar patterns. Qi flows faster than any mortal vessel.",
		qiMult=6.00, vitalMult=1.60, insightMult=1.50, karmaMod=0,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Stellar Flow: insight gain doubled permanently.",
			insightDouble=true,
		},
	},
	{
		id="dao_seed_blood", name="Dao Seed Blood", rarity="Transcendent",
		icon="道種", color=Color3.fromRGB(160,255,180),
		desc="A seed of the Dao planted in mortal blood. Grows stronger with each reincarnation.",
		qiMult=6.00, vitalMult=1.60, insightMult=1.40, karmaMod=3,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Dao Growth: base qi mult +0.10 per reincarnation (stacks).",
			multPerReinc=0.10,
		},
	},

	-- ===================== CELESTIAL BLOODLINES (1%) =====================
	{
		id="immortal_marrow", name="Immortal Marrow Blood", rarity="Celestial",
		icon="仙髓", color=Color3.fromRGB(255,215,0),
		desc="Marrow refined beyond mortality. Breakthrough failures are impossible.",
		qiMult=9.50, vitalMult=1.85, insightMult=1.60, karmaMod=0,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Immortal Bones: major realm breakthroughs always succeed. HP max +5 per realm.",
			alwaysBreakthrough=true, hpPerRealm=5,
		},
	},
	{
		id="heaven_dao_vein", name="Heaven Dao Vein", rarity="Celestial",
		icon="天道脈", color=Color3.fromRGB(240,240,180),
		desc="Veins that carry the will of heaven itself. Karma is irrelevant to this blood.",
		qiMult=9.50, vitalMult=1.85, insightMult=1.80, karmaMod=10,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Heaven's Will: karma decay halved. Qi mult +0.5 per 20 karma above 0.",
			karmaDecayHalf=true, karmaQiBonus=0.5, karmaThreshold=20,
		},
	},

	-- ===================== DIVINE BLOODLINES (0.01%) =====================
	{
		id="first_blood", name="First Bloodline", rarity="Divine",
		icon="初血", color=Color3.fromRGB(255,240,120),
		desc="The bloodline of the first cultivator. Before paths existed, this blood forged them all.",
		qiMult=38.50, vitalMult=5.00, insightMult=3.00, karmaMod=0,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Origin: all path bonuses apply simultaneously. Qi mult x2 after nirvana.",
			allPaths=true, postNirvanaMult=2.0,
		},
	},
	{
		id="void_origin", name="Void Origin Blood", rarity="Divine",
		icon="虛源", color=Color3.fromRGB(200,180,255),
		desc="Blood from before creation. The void itself recognises this lineage.",
		qiMult=38.50, vitalMult=5.00, insightMult=2.50, karmaMod=0,
		pathAffinity=nil,
		specialBloodlineEffect={
			desc="Void Origin: qi multiplier scales with total reincarnations x0.5 each (permanent).",
			multPerReinc=0.50,
		},
	},
}

-- Clan and bloodline roll weights aligned with new rarity system (sum=100)
XianSystems.CLAN_WEIGHTS     = {Common=55.89, Uncommon=25, Rare=10, Epic=5, Transcendent=2.5, Celestial=1, Legendary=0.5, Mythic=0.1, Divine=0.01}
XianSystems.BLOODLINE_WEIGHTS= {Common=55.89, Uncommon=25, Rare=10, Epic=5, Transcendent=2.5, Celestial=1, Legendary=0.5, Mythic=0.1, Divine=0.01}

function XianSystems.rollClan()
	local pool = {}
	for _, c in ipairs(XianSystems.CLANS) do
		local w = XianSystems.CLAN_WEIGHTS[c.rarity] or 1
		for _ = 1, w do table.insert(pool, c) end
	end
	return pool[math.random(1, #pool)]
end

function XianSystems.rollBloodline()
	local pool = {}
	for _, b in ipairs(XianSystems.BLOODLINES) do
		local w = XianSystems.BLOODLINE_WEIGHTS[b.rarity] or 1
		for _ = 1, w do table.insert(pool, b) end
	end
	return pool[math.random(1, #pool)]
end

-- Calculate total clan qi mult bonus for a player
function XianSystems.getClanQiMult(G)
	if not G.clan then return 1.0 end
	local base = G.clan.qiMult or 0
	-- Weapon synergy: matching weapon type gives bonus based on clan rarity
	base = base + XianSystems.getWeaponSynergyBonus(G)
	-- Asura wrath: negative karma adds mult
	if G.clan.specialAbility and G.clan.specialAbility.id == "asura_wrath" then
		local karmaBelow = math.max(0, -(G.karma or 0))
		local bonus = math.min(G.clan.specialAbility.maxKarmaBonus, math.floor(karmaBelow/10) * G.clan.specialAbility.karmaMultPerTen)
		base = base + bonus
	end
	-- Tao resonance: insight fuels mult
	if G.clan and G.clan.specialAbility and G.clan.specialAbility.id == "tao_resonance" then
		local insightBonus = math.floor((G.insight or 0) / 10) * G.clan.specialAbility.insightMultPer10
		base = base + insightBonus
	end
	return 1.0 + base
end

-- Calculate total bloodline qi mult bonus for a player
function XianSystems.getBloodlineQiMult(G)
	if not G.bloodline then return 1.0 end
	local base = G.bloodline.qiMult or 1.0
	local bl = G.bloodline
	-- Path affinity bonus
	if bl.pathAffinity and G.path == bl.pathAffinity and bl.pathAffinityBonus then
		base = base + (bl.pathAffinityBonus.qiMult or 0)
	end
	-- Demon king heir: demonic surge
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.demonicSurge then
		local karma = G.karma or 0
		if karma <= -60 then base = base + 0.40
		elseif karma <= -30 then base = base + 0.20 end
	end
	-- Celestial root: qi needed reduction (applied elsewhere)
	-- Dragon vein: handled in breakthrough
	-- Ancient sage: insight threshold
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.insightThresholdMult then
		local extra = math.max(0, (G.insight or 0) - 15)
		base = base + extra * bl.specialBloodlineEffect.insightThresholdMult
	end
	-- True dragon: mult per major realm
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.multPerRealm then
		base = base + (G.majorRealm or 0) * bl.specialBloodlineEffect.multPerRealm
	end
	-- Fallen immortal: fallen grace
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.fallenGraceThreshold then
		if (G.karma or 0) <= bl.specialBloodlineEffect.fallenGraceThreshold then
			base = base + bl.specialBloodlineEffect.fallenGraceBonus
		end
		local insightAbove = math.max(0, (G.insight or 0) - 10)
		base = base + math.floor(insightAbove / 5) * (bl.specialBloodlineEffect.insightMult2 or 0)
	end
	return base
end

-- Get bloodline karma modifier per cultivation
function XianSystems.getBloodlineKarmaMod(G)
	if not G.bloodline then return 0 end
	local mod = G.bloodline.karmaMod or 0
	local bl = G.bloodline
	if bl.pathAffinity and G.path == bl.pathAffinity and bl.pathAffinityBonus then
		mod = mod + (bl.pathAffinityBonus.karmaMod or 0)
	end
	-- Dragon bloodline surge (clan)
	if G.clan and G.clan.specialAbility and G.clan.specialAbility.id == "dragon_bloodline_surge" then
		local sa = G.clan.specialAbility
		if (G._dragonCultivateCount or 0) >= sa.cycleLength then
			G._dragonCultivateCount = 0
			return mod + sa.karmaPerCycle
		end
		G._dragonCultivateCount = (G._dragonCultivateCount or 0) + 1
	end
	return mod
end

-- Check if clan procs a special effect this cultivation (returns bonus qi mult or 0)
function XianSystems.checkClanCultivateProc(G)
	if not G.clan or not G.clan.specialAbility then return 0, false end
	local sa = G.clan.specialAbility
	local extraMult = 0
	local doubled = false
	-- Heaven edict: 10% double Qi proc
	if sa.id == "heaven_edict" and math.random() < (sa.triggerChance or 0) then
		doubled = true
	end
	-- Void annihilation: burst counter
	if sa.id == "void_annihilation" then
		G._voidCounter = (G._voidCounter or 0) + 1
		if G._voidCounter >= sa.triggerEvery then
			G._voidCounter = 0
			G._voidBurstRemaining = sa.burstDuration or 5
		end
		if (G._voidBurstRemaining or 0) > 0 then
			G._voidBurstRemaining = G._voidBurstRemaining - 1
			extraMult = sa.qiBurstPercent or 0
		end
	end
	return extraMult, doubled
end

-- Check bloodline proc on cultivate (returns extra mult, hp bonus, insight bonus)
function XianSystems.checkBloodlineCultivateProc(G)
	if not G.bloodline then return 0, 0, 0 end
	local bl = G.bloodline
	local extraMult, hpBonus, insightBonus = 0, 0, 0
	-- Storm heir thunder chance
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.thunderChance then
		if math.random() < bl.specialBloodlineEffect.thunderChance then
			extraMult = extraMult + 1.0 -- doubles Qi this press
		end
	end
	-- True dragon double chance
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.doubleQiChance then
		if math.random() < bl.specialBloodlineEffect.doubleQiChance then
			extraMult = extraMult + 1.0
		end
	end
	-- Primordial chaos surge
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.chaosSurgeChance then
		if math.random() < bl.specialBloodlineEffect.chaosSurgeChance then
			local roll = math.random(1,3)
			if roll == 1 then extraMult = extraMult + 1.0
			elseif roll == 2 then hpBonus = 5
			else insightBonus = 1 end
		end
	end
	-- Phoenix bloodline hp regen per press (via separate specialBloodlineEffect)
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.hpRestoreOnBreak == nil and bl.id == "phoenix_blood" then
		hpBonus = hpBonus + 0 -- handled on breakthrough
	end
	-- Void touched CD reduction applied in getCultivateCD
	return extraMult, hpBonus, insightBonus
end

-- Get total CD reduction from bloodline
function XianSystems.getBloodlineCDReduction(G)
	if not G.bloodline then return 0 end
	local bl = G.bloodline
	if bl.specialBloodlineEffect and bl.specialBloodlineEffect.cdReduction then
		return bl.specialBloodlineEffect.cdReduction
	end
	return 0
end

-- Get bloodline vital multiplier
function XianSystems.getBloodlineVitalMult(G)
	if not G.bloodline then return 1.0 end
	local base = G.bloodline.vitalMult or 1.0
	local bl = G.bloodline
	if bl.pathAffinity and G.path == bl.pathAffinity and bl.pathAffinityBonus then
		base = base + (bl.pathAffinityBonus.vitalMult or 0)
	end
	return base
end

-- Get clan vital multiplier
function XianSystems.getClanVitalMult(G)
	if not G.clan then return 1.0 end
	return G.clan.vitalMult or 1.0
end

-- Get clan/bloodline insight mult
function XianSystems.getInsightMult(G)
	local clan = G.clan and (G.clan.insightMult or 1.0) or 1.0
	local bl = G.bloodline and (G.bloodline.insightMult or 1.0) or 1.0
	if G.bloodline and G.bloodline.pathAffinity and G.path == G.bloodline.pathAffinity and G.bloodline.pathAffinityBonus then
		bl = bl + (G.bloodline.pathAffinityBonus.insightMult or 0)
	end
	return clan * bl
end

-- ============================================================
-- NIRVANA HELPER v8
-- ============================================================
function XianSystems.doNirvana(G)
	local XianData = require(game.ReplicatedStorage.XianData)
	local nirData = XianData.NIRVANA
	-- Preserve counters
	local keepReincs = G.reincarnations or 0
	local keepNirv = (G.nirvanas or 0) + 1
	local keepMinTalent = math.min(10000, (G.nirvanaMinTalentBonus or 0) + nirData.talentBonusPerNirvana)
	-- Reset everything
	for _, key in ipairs(nirData.resets) do
		if key == "elements" or key == "weapons" then G[key] = {}
		elseif key == "upgradeLevels" or key == "quests" or key == "flags" or key == "artifacts" then G[key] = {}
		elseif key == "abode" then G[key] = {level=1, rooms={"Main Chamber"}}
		elseif key == "body" then G[key] = {strength=1, agility=1, endurance=1}
		elseif key == "alchemy" then G[key] = {pillsCrafted=0, ingredients={}}
		elseif key == "sect" then G[key] = {name="None", rank=1, xp=0, rankMultiplier=1.0}
		elseif key == "talent" then G[key] = 0
		elseif key == "path" then G[key] = "none"
		elseif key == "hybridPath" or key == "hybridPathData" or key == "clan" or key == "bloodline" or key == "weapon" then G[key] = nil
		elseif type(G[key]) == "number" then G[key] = 0
		end
	end
	-- Restore preserved
	G.reincarnations = keepReincs
	G.nirvanas = keepNirv
	G.nirvanaMinTalentBonus = keepMinTalent
	-- Re-roll talent with new nirvana floor: nirvanas*10 (e.g. 1st nirvana = min 10)
	local nirv_min = math.min(9999, math.max(1, keepNirv * 10))
	local RNG2 = Random.new()
	G.talent = RNG2:NextInteger(nirv_min, 10000)
	G.talentMult = G.talent
	-- Restore starting rerolls
	G.elementRerolls = 3
	G.weaponRerolls = 1
	G.clanRerolls = 1
	G.bloodlineRerolls = 1
	G.qi = 0; G.qiMax = 50; G.hp = 30; G.hpMax = 30; G.insight = 1; G.insightMax = 10
	return G
end

-- ============================================================
-- SECT HELPERS v8
-- ============================================================
function XianSystems.getSectQiMult(G)
	if not G.sectData then return 1.0 end
	local s = G.sectData
	local base = s.qiMult or 1.0
	-- Low Qi double for iron_will
	if s.lowQiDouble and G.qi and G.qiMax and G.qi < G.qiMax * 0.5 then
		base = base * 2.0
	end
	-- Karma lock check
	if s.karmaLock and G.karma < 0 then base = base * 0.5 end
	-- Rank bonus
	local rankMults = s.rankMult or {1.0,1.0,1.0,1.0,1.0}
	local rank = math.clamp(G.sect.rank or 1, 1, #rankMults)
	local result = base * (rankMults[rank] or 1.0)
	-- ── Demonic path amplification ────────────────────────────────────────────
	-- Demon path players in a demon/dark sect get +50% Qi multiplier from sect
	-- Non-demon path joining a demon sect gets a -30% debuff penalty
	if s.path == "demon" or s.isDemonic then
		if G.path == "demon" then
			result = result * 1.50  -- +50% for demons in their sect
		else
			result = result * 0.70  -- -30% for non-demons in demon sect (severe punishment)
		end
	end
	return result
end

function XianSystems.applySectEffects(G)
	if not G.sectData then return end
	local s = G.sectData
	-- karma drain per cultivate
	if s.karmaDrain then G.karma = G.karma - s.karmaDrain end
	-- karma gain per cultivate
	if s.karmaGain then G.karma = G.karma + s.karmaGain end
end

function XianSystems.canJoinSect(G, sect)
	if sect.lock and sect.path ~= G.path then return false, "Requires "..sect.path.." path" end
	-- Demon path in non-demon sect: allowed but warned
	if G.path == "demon" and sect.path ~= "demon" and not sect.isDemonic then
		-- Still allowed  -  but getSectQiMult will apply penalty automatically
		-- Return true with a warning string (nil = no warning)
		return true, "⚠ Demon path in non-demon sect: Qi bonus reduced by 30%"
	end
	-- Non-demon in demon sect: allowed but penalized
	if G.path ~= "demon" and (sect.path == "demon" or sect.isDemonic) then
		return true, "⚠ Non-demon in demon sect: -30% Qi bonus. Severe taint risk."
	end
	return true, nil
end

-- ============================================================
-- PATH KARMA DEBUFF HELPER v8
-- ============================================================
function XianSystems.getPathTransitionDebuff(fromPath, toPath)
	local XianData = require(game.ReplicatedStorage.XianData)
	for _, rule in ipairs(XianData.PATH_KARMA_RULES) do
		if rule.from == fromPath and rule.to == toPath then
			return rule.debuff, rule.desc
		end
	end
	return nil, nil
end

-- ============================================================
-- WEAPON ROLL HELPER v8
-- ============================================================
function XianSystems.rollWeapon(G)
	local XianData = require(game.ReplicatedStorage.XianData)
	local WEAPONS = XianData.WEAPONS
	local karmaLuck = G and math.clamp((G.karma or 0) / 100, -1, 1) or 0
	local weights = {
		Common=math.max(5,40-karmaLuck*15), Uncommon=math.max(5,30-karmaLuck*5),
		Rare=math.max(1,18+karmaLuck*8), Epic=math.max(0.5,9+karmaLuck*6),
		Legendary=math.max(0.1,3+karmaLuck*6), Mythic=math.max(0.05,0.5+karmaLuck*0.5),
	}
	local pool = {}
	for _, w in ipairs(WEAPONS) do
		local wt = weights[w.rarity] or 1
		for _ = 1, math.max(1, math.floor(wt)) do table.insert(pool, w) end
	end
	if #pool == 0 then return WEAPONS[1] end
	local RNG = Random.new()
	return pool[RNG:NextInteger(1, #pool)]
end

-- ============================================================
-- MONSTER CORE BUFF HELPER v8 (Beast path)
-- ============================================================
XianSystems.MONSTER_CORES = {
	{id="weak_core",   name="Weak Core",   mult=1.5,  baseDuration=300, desc="A weak monster core. Qi x1.5 for 5 minutes."},
	{id="mid_core",    name="Mid Core",    mult=2.0,  baseDuration=420, desc="A mid-rank core. Qi x2.0 for 7 minutes."},
	{id="strong_core", name="Strong Core", mult=3.0,  baseDuration=600, desc="A strong core. Qi x3.0 for 10 minutes."},
	{id="beast_king",  name="Beast King Core", mult=5.0, baseDuration=900, desc="A beast king's core. Qi x5.0 for 15 minutes."},
}

function XianSystems.eatMonsterCore(G, coreId)
	if G.path ~= "beast" then return false, "Only beast path can eat monster cores." end
	local core
	for _, c in ipairs(XianSystems.MONSTER_CORES) do
		if c.id == coreId then core = c; break end
	end
	if not core then return false, "Core not found." end
	local sectBoost = G.sectData and (G.sectData.coreBuffMult or 1.0) or 1.0
	local ancientBoost = G.sectData and (G.sectData.coreMult or 1.0) or 1.0
	local duration = core.baseDuration * sectBoost
	G.monsterCoreBuff = {mult=core.mult * ancientBoost, expiresAt=os.clock()+duration, name=core.name}
	return true, core.name.." active! Qi x"..tostring(core.mult * ancientBoost).." for "..math.floor(duration/60).."min"
end

function XianSystems.getMonsterCoreMult(G)
	if G.path ~= "beast" then return 1.0 end
	if not G.monsterCoreBuff then return 1.0 end
	if os.clock() > G.monsterCoreBuff.expiresAt then G.monsterCoreBuff = nil; return 1.0 end
	return G.monsterCoreBuff.mult or 1.0
end

return XianSystems
