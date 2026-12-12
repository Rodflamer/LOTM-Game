-- XianPools v14: the wider pools. Every fortune pool has at least 50 entries; each line is  id | Name | Rarity | icon | traits | line
-- traits are read by Core.traits; the first Legendary and better entries also carry a signature (Core.SIGNS).
local M = {}
local COL = { Common = { 176, 176, 180 }, Uncommon = { 90, 200, 130 }, Rare = { 90, 150, 255 }, Epic = { 185, 95, 255 }, Transcendent = { 100, 240, 220 }, Celestial = { 255, 220, 90 }, Legendary = { 255, 175, 50 }, Mythic = { 255, 80, 165 }, Divine = { 255, 242, 160 } }
local C, U, R, E, T, X, L, Y, D = "Common", "Uncommon", "Rare", "Epic", "Transcendent", "Celestial", "Legendary", "Mythic", "Divine"
local ELEM_BON = { Common = { 5, 50 }, Uncommon = { 0.1, 123 }, Rare = { 0.22, 345 }, Epic = { 0.5, 750 }, Transcendent = { 0.8, 1632 }, Celestial = { 1.2, 4562 }, Legendary = { 1.9, 9929 }, Mythic = { 3.7, 60414 }, Divine = { 6.5, 800000 } }
local QI = { Common = 0.5, Uncommon = 1.25, Rare = 1.75, Epic = 3.5, Transcendent = 6, Celestial = 9.5, Legendary = 15.5, Mythic = 24.5, Divine = 38.5 }
local VIT = { Common = 1.06, Uncommon = 1.15, Rare = 1.2, Epic = 1.35, Transcendent = 1.55, Celestial = 1.8, Legendary = 1.9, Mythic = 2.6, Divine = 4.5 }
local INS = { Common = 1, Uncommon = 1.1, Rare = 1.15, Epic = 1.2, Transcendent = 1.4, Celestial = 1.6, Legendary = 1.5, Mythic = 1.9, Divine = 2.5 }
local WM = { Common = 10, Uncommon = 29, Rare = 99, Epic = 250, Transcendent = 631, Celestial = 2144, Legendary = 5407, Mythic = 46308, Divine = 1000000 }

M.ELEMENTS = {
	{ "dew", "Morning Dew", C, "露", "mind", "Gathered before sunrise, drunk before thought." }, { "clay", "River Clay", C, "泥", "vigor", "It remembers every hand that shaped it." }, { "smoke", "Hearth Smoke", C, "烟", "fortune", "It leaves by the roof and carries wishes." }, { "salt", "Sea Salt", C, "盐", "guard", "What the tide could not take back." }, { "moss", "Old Moss", C, "苔", "vigor", "Patience, grown on a stone." },
	{ "amber", "Amber", U, "珀", "wealth", "A moment that never finished." }, { "rain", "Summer Rain", U, "雨", "flow", "It falls on saints and thieves alike." }, { "bamboo", "Bamboo", U, "竹", "break", "It bends for ten years and then it does not." }, { "copper", "Red Copper", U, "铜", "edge", "The first metal men went to war for." },
	{ "moonlight", "Moonlight", R, "月", "mind flow", "Borrowed light, returned every morning." }, { "lava", "Molten Vein", R, "熔", "might vigor", "The mountain's slow blood." }, { "echo_el", "Echo", R, "响", "haste fortune", "Half of it always arrives late." }, { "bone_el", "Bone", R, "骨", "guard might", "What is left when the argument ends." },
	{ "aurora", "Aurora", E, "极光", "flow fortune", "The sky's one attempt at silk." }, { "thunderbird", "Thunderbird Plume", E, "鹏", "might haste", "It hums when a storm is lying." }, { "deep_sea", "Abyssal Tide", E, "渊", "vigor drain", "Pressure made into a person." },
	{ "dream", "Dream", T, "梦", "mind fortune", "Nobody has ever proved you woke." }, { "karma_el", "Karma Thread", T, "业", "break fortune", "Tug one end and watch who turns." },
	{ "sunheart", "Sunheart", X, "日", "might flow", "Noon, kept in a closed fist." },
	{ "time_river", "River of Time", L, "时", "haste flow mind", "You may step in it twice. It notices." }, { "worldroot", "Worldroot", L, "界根", "vigor guard break", "Everything stands on it, mostly without thanks." },
	{ "first_word", "The First Word", Y, "言", "flow mind break", "It was not 'light'. It was 'again'." },
	{ "the_unnamed", "The Unnamed", D, "无名", "flow might break fortune", "The element left over after every list was finished." },
}
M.DEMONIC = {
	{ "rust", "Weeping Rust", C, "锈", "drain", "Iron that has given up." }, { "gravemud", "Grave Mud", C, "坟", "vigor", "It keeps what it is given." }, { "ratwind", "Rat Wind", C, "鼠", "wealth", "It knows every way in." }, { "soot", "Pyre Soot", C, "烬", "might", "Somebody, mostly." },
	{ "venom_el", "Viper Venom", U, "毒", "edge", "Patience with teeth." }, { "gallows", "Gallows Oak", U, "绞", "guard", "It has never once creaked." }, { "coldblood", "Cold Blood", U, "寒", "haste", "The heart need not be consulted." }, { "ashrain", "Ash Rain", U, "灰", "flow", "It fell for nine days on a city that deserved five." },
	{ "nightmare", "Nightmare", R, "魇", "mind might", "It sits on the chest and asks questions." }, { "plague", "Red Plague", R, "疫", "drain vigor", "It loves you. It loves everyone." }, { "ironhate", "Iron Hatred", R, "恨", "might edge", "Forged at the temperature of an insult." }, { "bloodmoon", "Blood Moon", R, "血月", "flow drain", "It rises when it is asked." },
	{ "corpse_lotus", "Corpse Lotus", E, "尸莲", "vigor mind", "It blooms in what others leave behind." }, { "hunger_el", "Hunger", E, "饥", "drain haste", "Older than mouths." }, { "oathbreak", "Broken Oath", E, "背誓", "fortune might", "Every one ever made weighs something." },
	{ "soul_rot", "Soul Rot", T, "魂腐", "drain flow", "The soft part goes first." }, { "dread", "Dread", T, "惧", "guard might", "It arrives before you do." }, { "black_sun", "Black Sun", T, "黑日", "flow break", "It casts light on what hides." },
	{ "devil_tongue", "Devil's Tongue", X, "魔舌", "fortune mind", "Every word of it is true." }, { "abyss_tide", "Tide of the Abyss", X, "冥潮", "vigor drain", "It comes in. It does not go out." }, { "ninth_hell", "Ninth Hell", X, "九狱", "might guard", "The quiet one." },
	{ "worm_heaven", "Heaven-Eating Worm", L, "噬天", "drain flow vigor", "It began with a small star." }, { "asura_el", "Asura Wrath", L, "修罗", "might edge haste", "He was a gardener once." },
	{ "end_of_kings", "End of Kings", Y, "王终", "might fortune wealth", "Each crown that fell is in it, still warm." }, { "mother_dark", "Mother of Dark", Y, "暗母", "flow drain mind", "She is not angry. She is waiting up." },
	{ "last_lie", "The Last Lie", D, "终谎", "flow fortune mind break", "Told once, believed by the universe." }, { "devourer", "That Which Devours", D, "吞", "drain might vigor flow", "It has never been full and never complained." },
}
M.BLOODLINES = {
	{ "ox_blood", "Ploughman's Blood", C, "牛", "vigor", "Nine generations of dawn and mud." }, { "fisher_blood", "Fisher's Blood", C, "渔", "fortune", "They always knew where the river was lying." }, { "potter_blood", "Potter's Blood", C, "陶", "mind", "Steady hands, even when the kingdom was not." }, { "crow_blood", "Crow Blood", C, "鸦", "wealth", "Bright things find you." },
	{ "fox_blood", "Red Fox Bloodline", U, "狐", "fortune", "One tail. It is being polite." }, { "hawk_blood", "Hawk Eye Bloodline", U, "鹰", "edge", "They saw the arrow leave." }, { "tortoise_blood", "Black Tortoise Remnant", U, "龟", "guard", "Slow to anger, slow to die." }, { "bamboo_blood", "Bamboo Scholar Line", U, "简", "mind", "Ink runs in it, thinly." },
	{ "serpent_blood", "White Serpent Bloodline", R, "蛇", "drain flow", "She married a mortal. It went badly and then it went well." }, { "tiger_blood", "Mountain Tiger Bloodline", R, "虎", "might edge", "The mountain is asleep. The tiger is not." }, { "crane_blood", "Immortal Crane Bloodline", R, "鹤", "haste mind", "A thousand years and not one hurried step." }, { "qilin_spark", "Qilin Spark", R, "麟", "fortune break", "It appears when a good ruler is due. It has been a while." },
	{ "kunpeng", "Kunpeng Bloodline", E, "鲲", "haste vigor", "A fish the size of a province, on its way to being a bird." }, { "bone_king", "Bone King's Line", E, "骸", "guard drain", "He is buried. He disagrees." }, { "thunder_ape", "Thunder Ape Bloodline", E, "猿", "might haste", "It argued with a storm and neither side would stop." }, { "nine_tail", "Nine-Tailed Bloodline", E, "九尾", "fortune mind", "Every tail is a life somebody lost to her." },
	{ "vermilion", "Vermilion Bird Bloodline", T, "朱雀", "flow might", "The south wakes when it opens its eyes." }, { "azure_dragon", "Azure Dragon Bloodline", T, "青龙", "flow break", "Spring is its slow breath out." }, { "white_tiger", "White Tiger Bloodline", T, "白虎", "might edge", "Autumn, with opinions." },
	{ "sun_crow", "Golden Sun Crow Blood", X, "金乌", "might flow", "Ten of them shone at once. Nine were shot. You descend from the other." }, { "moon_toad", "Moon Palace Blood", X, "蟾", "mind vigor", "It pounds the medicine. It never says what for." }, { "giant_blood", "Sky-Bearing Giant Blood", X, "巨", "guard vigor", "He put it down once. That was the flood." },
	{ "pangu_hair", "Hair of the First Giant", L, "盘", "vigor might break", "Forests grew from the rest of it." }, { "nuwa_clay", "Clay of the Mother", L, "娲", "vigor mind fortune", "You were one of the careful ones, before she got tired." },
	{ "unborn_king", "Blood of the Unborn King", Y, "未生", "flow break fortune", "He has not happened yet. He is grateful in advance." }, { "ash_phoenix", "Last Phoenix Blood", Y, "末凰", "flow vigor drain", "It has died of everything once." },
	{ "dao_child", "Child of the Dao", D, "道子", "flow mind break fortune", "The Dao had no hands, so it had you." }, { "empty_vein", "The Empty Vein", D, "空脉", "flow might drain guard", "Nothing runs in it. Nothing is very strong." },
}
M.CLANS = {
	{ "reed_clan", "Reed Marsh Clan", C, "芦", "spear", "vigor", "Their spears were fishing poles until the tax man came." }, { "cart_clan", "Cart Road Clan", C, "车", "blunt", "wealth", "They know what everything weighs." }, { "lantern_clan", "Lantern Street Clan", C, "灯", "dagger", "fortune", "Their street has never been robbed. They have robbed all the others." }, { "bell_clan", "Temple Bell Clan", C, "钟", "staff", "mind", "Up before the bell. They ring it." }, { "butcher_clan", "Red Apron Clan", C, "屠", "sabre", "might", "They apologise to the pig. Nobody else." },
	{ "salt_clan", "Salt Wind Sabre Clan", U, "咸", "sabre", "edge", "Pirates, in the sense that the sea is a pirate." }, { "owl_clan", "Night Owl Clan", U, "枭", "hidden", "haste", "You have met one. You did not notice." }, { "stone_drum", "Stone Drum Clan", U, "鼓", "blunt", "guard", "They settle quarrels by seeing who stops first." }, { "paper_clan", "Paper Crane Clan", U, "纸", "dual", "mind", "Every fold is a letter they decided not to send." },
	{ "frost_clan", "Frost Lake Sword Clan", R, "霜", "sword", "edge flow", "They draw at the speed of ice: suddenly, after a long time." }, { "ember_clan", "Ember Lash Clan", R, "炽", "whip", "might haste", "Lion tamers, four hundred years after the last lion." }, { "iron_monk", "Iron Monk Clan", R, "僧", "body", "guard vigor", "Vowed not to strike first. Still waiting." }, { "gold_scale", "Golden Scale Clan", R, "秤", "fist", "wealth fortune", "Everything has a price and they have it written down." },
	{ "thousand_hand", "Thousand Hand Clan", E, "千手", "fist", "might haste", "One master, forty disciples, one shadow." }, { "mirror_clan", "Mirror Lake Clan", E, "镜", "dual", "guard mind", "They only ever learn your style." }, { "ghost_bow", "Ghost Bow Clan", E, "幽弓", "bow", "edge haste", "The arrow is buried with the target. The bow is not found." },
	{ "dragon_gate", "Dragon Gate Clan", T, "龙门", "spear", "break might", "Every child is a carp until they jump." }, { "quiet_clan", "Clan of the Quiet Room", T, "静", "hidden", "mind drain", "The sign on the door says PLEASE." }, { "star_anvil", "Star Anvil Clan", T, "锻", "blunt", "might guard", "They hammer what falls." },
	{ "cloud_throne", "Cloud Throne Clan", X, "云", "staff", "flow fortune", "They own the sky above four provinces, on paper." }, { "moon_blade", "Moon-Severing Clan", X, "断月", "sword", "might edge", "It grew back. They are still proud." }, { "red_river", "Red River Clan", X, "赤河", "sabre", "drain might", "The river is named after them, not the other way." },
	{ "iron_heaven", "Iron Heaven Clan", L, "铁天", "body", "guard vigor might", "Lightning goes round." }, { "nine_suns", "Nine Suns Archery Clan", L, "九日", "bow", "edge flow haste", "They keep the count. It is nine. So far." },
	{ "first_family", "The First Family", Y, "元族", "fist", "vigor flow break", "Every surname is a nickname for theirs." }, { "clan_tomorrow", "The Clan of Tomorrow", Y, "明日", "dagger", "fortune haste break", "Founded next year. The duels have already happened." },
}
M.WEAPONS = {
	{ "sickle", "Harvest Sickle", C, "镰", "sabre", "wealth", "It has never cared what it cuts." }, { "oar", "Broken Oar", C, "桨", "staff", "vigor", "Half a boat is half a weapon." },
	{ "iron_fan", "Iron-Ribbed Fan", U, "扇", "hidden", "haste", "Polite until it opens." }, { "meteor_hammer", "Meteor Hammer", U, "锤", "blunt", "might", "It goes away. It comes back." },
	{ "butterfly", "Butterfly Knives", R, "蝶", "dual", "edge haste", "They land before you see the wings." }, { "umbrella", "Rain Umbrella Sword", R, "伞", "sword", "guard fortune", "For weather, and for the kind of weather people bring." },
	{ "dragon_staff", "Coiling Dragon Staff", E, "盘龙", "staff", "might guard", "Let go of it and it stays up." }, { "bone_flute", "Bone Flute", E, "笛", "hidden", "mind drain", "Three notes. The third is not heard by everyone." }, { "titan_club", "Titan's Knuckle", E, "拳骨", "blunt", "might vigor", "It was a small titan." },
	{ "river_whip", "Yellow River Whip", T, "黄河", "whip", "flow drain", "Nine bends, all of them sudden." }, { "shadow_twins", "The Shadow Twins", T, "影", "dual", "edge fortune", "One is real. They take turns." }, { "dawn_bow", "Bow of First Light", T, "晓", "bow", "might haste", "It shoots the moment before morning." },
	{ "kingmaker", "Kingmaker", X, "立王", "sabre", "fortune might", "It has crowned eleven and buried twelve." }, { "still_water", "Still Water", X, "止水", "sword", "guard mind", "The blade reflects whoever is about to lose." },
	{ "mountain_mover", "Mountain Mover", L, "移山", "fist", "might vigor break", "The mountain was asked first." },
	{ "pen_of_fate", "Pen of Fate", Y, "命笔", "hidden", "fortune mind break", "It edits." },
	{ "gate_key", "Key to the Last Gate", D, "终钥", "staff", "break flow guard might", "It opens whatever is in front of it. Everything is a gate." }, { "silence", "Silence", D, "寂", "sword", "edge might drain mind", "Drawn once. There has been no sound since that was not its echo." }, { "heaven_fist", "Hands That Made Heaven", D, "造天", "fist", "might vigor flow guard", "They are tired, and they are yours." },
}
-- fills every pool with entries in the shape the rest of the game already reads
function M.install(S, XD)
	if M.done then return end
	M.done = true
	local function col(r) local c = COL[r]; return Color3.fromRGB(c[1], c[2], c[3]) end
	local function have(list) local t = {}; for _, x in ipairs(list) do x.id = x.id or tostring(x.name):lower():gsub("%W+", "_"); t[x.id] = true end return t end
	local function elem(list, src, dem)
		local h = have(list)
		for _, e in ipairs(src) do if not h[e[1]] then local b = ELEM_BON[e[3]]; table.insert(list, { id = e[1], name = e[2], rarity = e[3], rarityColor = col(e[3]), icon = e[4], traits = e[5], desc = e[6], stat = "mult", bonus = b[1], multBonus = b[2], dmgMult = dem and 1.5 or nil, isCorrupt = dem or nil }) end end
	end
	elem(S.ELEMENTS, M.ELEMENTS); elem(XD.DEMONIC_ELEMENTS, M.DEMONIC, true)
	local h = have(S.BLOODLINES)
	for _, e in ipairs(M.BLOODLINES) do if not h[e[1]] then table.insert(S.BLOODLINES, { id = e[1], name = e[2], rarity = e[3], icon = e[4], traits = e[5], desc = e[6], color = col(e[3]), qiMult = QI[e[3]], vitalMult = VIT[e[3]], insightMult = INS[e[3]], karmaMod = 0 }) end end
	h = have(S.CLANS)
	for _, e in ipairs(M.CLANS) do if not h[e[1]] then table.insert(S.CLANS, { id = e[1], name = e[2], rarity = e[3], icon = e[4], weaponType = e[5], traits = e[6], desc = e[7], color = col(e[3]), qiMult = QI[e[3]], vitalMult = VIT[e[3]], insightMult = INS[e[3]], karmaMod = 0, martialSkills = {} }) end end
	h = have(XD.WEAPONS)
	for _, e in ipairs(M.WEAPONS) do if not h[e[1]] then table.insert(XD.WEAPONS, { id = e[1], name = e[2], rarity = e[3], rarityColor = col(e[3]), icon = e[4], weaponType = e[5], traits = e[6], desc = e[7], multBonus = WM[e[3]] }) end end
end
return M
