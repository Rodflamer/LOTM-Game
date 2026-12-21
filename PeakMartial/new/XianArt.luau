-- XianArt (v27 part 3, Phase E): the Codex paintings for every other screen, and three ways to show them.
--   A.banner(par, key, h)        a painted strip that drifts slowly, darker at the bottom (tabs and pages)
--   A.play(key or {keys}, caption, sub, done)   a full-screen moment that dissolves through the paintings (abode builds, a path taken)
--   A.rollKey(x, kind)           the painting that matches what a Fortune roll gave you
local TS = game:GetService("TweenService")
local A = {}
local ID = {
	intro = 135471683200605,          -- v28: the cold open (XianIntro)
	loading = 81460015710907, abode1 = 83582024766430, abode2 = 115784047089715, abode3 = 132989116836016,
	forest1 = 139937388504670, forest2 = 96715553327451, forest3 = 129817949143460, rebirth_tree = 137736459592633,
	story_map = 112661670701993, hybrid = 112696635007417, nirvana = 113179039677901, reincarnate = 137126758905514, inventory = 116218059424795,
	human = 109270543158868, beast = 102436952767312, demon = 74437262819582, architect = 105477490084066, weaver = 78675337057541, none = 135461223955331,
	fire = 79983037949746, lightning = 99122643962771, ice = 82368959615087, water = 96727693184605, dark = 84276757584916, light = 136153117379735,
	wood = 98669903587946, earth = 80406665336639, wind = 79657425043071, metal = 85158685613160, poison = 97041380370282, star = 90058945784038,
	sword = 138596012206811, saber = 139434633429022, fist = 126160290702484, staff = 109776355066340, whip = 132912279084198, dual = 82021439977265,
	dagger = 83322702355743, bloodline = 72226677979666, clan = 77075436201922,
}
-- v27 part 4: one painting per item, keyed el_/de_/bl_/cl_/wp_ + the item's id (art/jobs_v27.json). Filled in when the images are imported.
local ITEM = {
	bl_ancient_sage = 92540734711360, bl_ash_phoenix = 95743452000253, bl_azure_dragon = 126017082732620, bl_bamboo_blood = 74674006281252,
	bl_bone_king = 103222782872636, bl_celestial_root = 122620865395323, bl_crane_blood = 83328173481852, bl_crow_blood = 75867027232594,
	bl_dao_child = 82280659143487, bl_dao_seed_blood = 107148965543265, bl_demon_king_heir = 136259524453246, bl_dragon_vein = 108663839399053,
	bl_earth_root = 93773404835352, bl_empty_vein = 89892556096143, bl_fallen_immortal = 107326218844976, bl_first_blood = 81444502653348,
	bl_fisher_blood = 90767982432768, bl_fox_blood = 93846977150767, bl_giant_blood = 138708438987844, bl_hawk_blood = 118005744739755,
	bl_heaven_dao_vein = 75827560282845, bl_heaven_fragment = 105639076764196, bl_immortal_marrow = 90524742110856, bl_iron_flesh = 126149339128599,
	bl_kunpeng = 136900475307841, bl_moon_toad = 107178692256897, bl_mortal_vein = 76794795737230, bl_nine_tail = 138053802642827,
	bl_nuwa_clay = 77522763868606, bl_ox_blood = 106491688921421, bl_pangu_hair = 78691081632739, bl_phoenix_blood = 105215596919297,
	bl_potter_blood = 138479171376243, bl_primordial_ancestor = 85390573867507, bl_primordial_chaos = 81958886069536, bl_qilin_spark = 124096915357508,
	bl_river_born = 110114992314481, bl_sage_root = 84021684881252, bl_serpent_blood = 138739057034384, bl_shadow_born = 99738234832669,
	bl_star_meridian = 119212936576016, bl_storm_heir = 133317736865264, bl_sun_crow = 90653595960676, bl_thunder_ape = 90098990535304,
	bl_tiger_blood = 135617026405652, bl_tortoise_blood = 122982820014186, bl_true_dragon = 104739839092162, bl_unborn_king = 98448526002771,
	bl_vermilion = 118309558543751, bl_void_emperor = 87968132385088, bl_void_origin = 119179359982014, bl_void_touched = 98960737011720,
	bl_white_tiger = 114996666686051, bl_wolf_blood = 76954543679430, cl_azure_sword = 88692162981344, cl_beast_claw = 119465149344341,
	cl_blood_spear = 97357533668656, cl_cart_clan = 137258465413905, cl_celestial_sword = 132447196608991, cl_creation_sword = 134120529876767,
	cl_dao_blade = 93030559179540, cl_demon_spear = 137467912750383, cl_flame_sabre = 77011815370940, cl_ghost_dual = 126824719170513,
	cl_heaven_sovereign = 139957580429144, cl_immortal_body = 90778478087814, cl_iron_spear = 91954496572688, cl_jade_fist = 120611023733662,
	cl_lantern_clan = 124688778555835, cl_phoenix_whip = 135063756359738, cl_primordial_body = 114043701203689, cl_reed_clan = 102939486791793,
	cl_river_bow = 117076724309961, cl_shadow_hidden = 82031693774630, cl_silk_whip = 102090556784947, cl_starborn_spear = 104589149883390,
	cl_stone_fist = 86864147297725, cl_storm_bow = 121489343821598, cl_tao_sword = 138357408234771, cl_twin_fang = 116421818271686,
	cl_void_body_divine = 79095598047101, cl_void_fist = 115418832263978, cl_void_staff = 109472326980667, cl_void_weave = 72519769263815,
	cl_willow_staff = 94351999605034, de_abyss_tide = 89643208577545, de_abyssal_water = 87002418772898, de_annihilation_dark = 71910512523813,
	de_ash_sand = 88033644849359, de_ashrain = 117456298076060, de_asura_el = 85795553721774, de_black_sun = 109340353602875,
	de_blight_wood = 131710599993538, de_blood_earth = 80709025338378, de_blood_nirvana = 83705549170102, de_bloodmoon = 131135887608275,
	de_coldblood = 121055171693199, de_corpse_lotus = 76407788623667, de_cursed_earth = 100655108907630, de_cursed_thunder = 114030021102550,
	de_death_mist = 138202836151375, de_death_nirvana = 137704272947576, de_death_wind = 93058712599952, de_demon_aether = 127823263951006,
	de_demon_creation_spark = 74673747641725, de_demon_dragon = 73849778251866, de_demon_heaven_will = 83110082525789, de_demon_star = 98951776269019,
	de_devil_tongue = 91893513278004, de_devourer = 82992508393844, de_dread = 90158691808526, de_end_of_kings = 128896743260140,
	de_fallen_dao_root = 123477184345339, de_fallen_tao = 124904507962115, de_gallows = 72269031059036, de_gravemud = 79189037501289,
	de_hellfire = 87634500018044, de_hunger_el = 83802544856344, de_infernal_phoenix = 115305992345597, de_ironhate = 124108049523527,
	de_last_lie = 111670432363257, de_mother_dark = 99642838717061, de_nightmare = 129192176473506, de_ninth_hell = 127632979127143,
	de_oathbreak = 78572870979740, de_plague = 121490669099803, de_poison_ice = 97759733767214, de_primordial_chaos = 89142972699931,
	de_ratwind = 89816971799375, de_rust = 75892067388357, de_soot = 136727983716435, de_soul_earth = 78374820405399, de_soul_rot = 95690224039568,
	de_soul_wind = 113496697807966, de_venom_el = 123126505728300, de_void_abyss = 75786346391580, de_void_dark = 134667592412934,
	de_void_shadow = 101900887590584, de_worm_heaven = 79867188920596, el_aether = 82195983412944, el_amber = 97104397346045,
	el_annihilation = 92497298747895, el_astral = 130523666510379, el_aurora = 139917391202131, el_bamboo = 112294666542281,
	el_bone_el = 81679942718664, el_chaos = 71496620630446, el_clay = 73043125688107, el_copper = 111162419971488, el_creation = 103275393804977,
	el_creation_spark = 79816454021146, el_dao_root = 128706432095671, el_deep_sea = 115637979236806, el_dew = 97509911493459,
	el_dragon = 87719652429568, el_dream = 119054008770221, el_earth = 133311755359788, el_earth_vein = 71838349114051, el_echo_el = 72461184146821,
	el_eternity = 129217915738605, el_fire = 96916333610215, el_first_word = 96729686744009, el_heaven = 110120758510292,
	el_heaven_will = 138879103915164, el_ice = 137247038993801, el_karma_el = 101469829026932, el_lava = 82443202858311, el_metal = 131944134586556,
	el_mist = 74495083197559, el_moonlight = 116631990310526, el_moss = 103149848243215, el_nirvana = 105705574808539, el_phoenix = 138647987109944,
	el_primordial = 127660172036705, el_rain = 77732674274445, el_salt = 110592584243603, el_sand = 118987856528068, el_smoke = 89020813643763,
	el_soul_fire = 105093501176596, el_starlight = 81588114837742, el_sunheart = 123631636299260, el_tao = 98800350545735,
	el_the_unnamed = 87414409294504, el_thunder = 121367255397948, el_thunderbird = 140552570693782, el_time_river = 109697652296829,
	el_void = 83346688773281, el_void_dao = 137811711555814, el_void_heart = 99242683580994, el_water = 136615400483600, el_wind = 135302958256457,
	el_wood = 96024276261261, el_worldroot = 121405204075294,
}
for k, v in pairs(ITEM) do ID[k] = v end
A.ARCS = {          -- v28: one painting per personal arc and trial (arc title -> image id)
	["A Crown Nobody Wears"] = 80530198934119,
	["An Oath in the Rain"] = 97941682856454,
	["An Offer from Above"] = 82501766608121,
	["Ash-Mother"] = 108117880376437,
	["Both Sides of the Door"] = 72476737358830,
	["Brother Nothing"] = 92557734091933,
	["Hunted"] = 120863842783516,
	["Lan Qiu"] = 118056281620453,
	["Men with Nets"] = 124839967800836,
	["Old Huo"] = 121055278069970,
	["Pebble"] = 110956236052940,
	["Someone You Forgot to Kill"] = 83086318684745,
	["Something in the House"] = 130512550702859,
	["The Blade Asks"] = 119307777513562,
	["The Coin with Three Faces"] = 123699304370206,
	["The Emperor's Physician"] = 135338448262453,
	["The Hall of What You Took"] = 125575866548635,
	["The Lamp That Will Not Go Out"] = 71950402791150,
	["The Ledger of Teeth"] = 138285721435931,
	["The Master Who Lied"] = 79935375161896,
	["The Moon That Hunts"] = 77114061734762,
	["The Old Alpha"] = 135358857733707,
	["The Saint at the Well"] = 75345659413967,
	["The Stone-Lender's Daughter"] = 135675467415690,
	["The Third Road"] = 122563567035589,
	["Trial: Beast Blood Awakening"] = 117595202221662,
	["Trial: Body of Ash"] = 107434400299182,
	["Trial: Body of Scars"] = 79527413100130,
	["Trial: Body of the Wheel"] = 73517396360912,
	["Trial: Clear Eye"] = 94526301933405,
	["Trial: Dark Core Infusion"] = 104665672083080,
	["Trial: Enlightened Mind"] = 86621035869530,
	["Trial: Eye of the Abyss"] = 79116496892152,
	["Trial: Forest Blood"] = 75516013656208,
	["Trial: Golden Gut"] = 99795108538870,
	["Trial: Hundred-Herb Belly"] = 118667627517555,
	["Trial: Innate Dao Body"] = 122839438657738,
	["Trial: Iron Skin"] = 99175348664148,
	["Trial: Labourer's Marrow"] = 88636841300887,
	["Trial: Ox Frame"] = 118956659006328,
	["Trial: Primordial Chaos Body"] = 131125232133672,
	["Trial: Pure Healing Core"] = 103676701558517,
	["Trial: Purified Meridians"] = 115606548798352,
	["Trial: Reforged Physique"] = 102253267585379,
	["Trial: Saint's Bone"] = 89260216469541,
	["Trial: Star-Map Body"] = 139084957845297,
	["Trial: Swift Bone"] = 94059508136831,
	["Trial: Thunder Marrow"] = 113331908611226,
	["Trial: Tidal Heart"] = 85992430074087,
	["Trial: Unmarred Jade Body"] = 85002941805308,
	["Two in the Water"] = 98176114298554,
	["Zhou the Third"] = 98316143512047,
}
-- the prologue scenes for the cinema screen (XianCinema reads these as Cin.ART.steps), and the cold open (XianIntro)
A.STEPS = {
	bt_wake = 108037042348994, dm_wake = 72976618335894, hm_wake = 135373793094173, hy_wake = 72746003439494, meet_xian = 86753173034099,
	nn_wake = 121817392416896, pregame = 117926369195345, pm_pro_doorway = 120837428267883, pm_pro_fall = 86044773365200,
	pm_pro_rid_angry = 126082290475930, pm_pro_stance = 120397714800737, pm_pro_unplug = 81439979720357, pm_pro_white = 78246882941545,
	pm_pro_white_hard = 140631812096141,
	hard_rain = 140139413469498,          -- v28 part 41: hard mode's first own painting
}
-- v28 part 12: the paintings the retry run finished (weapons, clans, spirit woods, tab backdrops, and story scenes by chapter id)
local MORE = {
	abyss_signal = 74123665566809, ar_wake = 127171120975366, archive_entrance = 110571619639612, cl_bell_clan = 90584940852759,
	cl_butcher_clan = 123989556016523, cl_clan_tomorrow = 83363069741838, cl_cloud_throne = 101761521203137, cl_dragon_gate = 128016388329185,
	cl_ember_clan = 100683127547011, cl_first_family = 76094403643477, cl_frost_clan = 92420990481296, cl_ghost_bow = 135048535135596,
	cl_gold_scale = 78080686088126, cl_iron_heaven = 126831668266112, cl_iron_monk = 101911495534636, cl_mirror_clan = 90267202885679,
	cl_moon_blade = 106620253489729, cl_nine_suns = 94255329672625, cl_owl_clan = 140241954100193, cl_paper_clan = 76820433540246,
	cl_quiet_clan = 76342414131741, cl_red_river = 80663667747991, cl_salt_clan = 105517766376428, cl_star_anvil = 109727425484326,
	cl_stone_drum = 84019030075181, cl_thousand_hand = 133713316767167, council_assembly = 106752702191238, council_formation = 90088741873189,
	crossroads = 83584974005169, cx_formation = 120459772991200, cx_throne = 117207571656712, cx_winds = 96036184311454, cx_xian = 105940527849250,
	eastern_valley_explore = 117179682142008, hz_architect_beast_demon_human_wake = 74141408455630,
	hz_architect_beast_demon_human_weaver_wake = 71104965217411, hz_architect_beast_demon_wake = 119501057584914,
	hz_architect_beast_demon_weaver_wake = 124634374140151, hz_architect_beast_human_wake = 113939498072038,
	hz_architect_beast_human_weaver_wake = 103836031194288, hz_architect_beast_wake = 101489469909266, hz_architect_beast_weaver_wake = 77864247374346,
	hz_architect_demon_human_wake = 139952749452829, hz_architect_demon_human_weaver_wake = 132968726515289, hz_architect_demon_wake = 88940331575930,
	hz_architect_demon_weaver_wake = 80961979118389, hz_architect_human_wake = 110899683612421, hz_architect_human_weaver_wake = 139941004913383,
	hz_architect_weaver_wake = 101008078718188, hz_beast_demon_human_wake = 120494829600701, hz_beast_demon_human_weaver_wake = 139061280742607,
	hz_beast_demon_wake = 82938541558145, hz_beast_demon_weaver_wake = 121193278545116, hz_beast_human_wake = 117204252087213,
	hz_beast_human_weaver_wake = 85416643485664, hz_beast_weaver_wake = 80485055395080, hz_demon_human_wake = 134603620022789,
	hz_demon_human_weaver_wake = 130950377786769, hz_human_weaver_wake = 96841396895787,
	ninth_thread_activation = 136530634969220, northern_arrival = 102511774467389, tab_alchemy = 75942175300091, tab_arsenal = 105884659664876,
	tab_body = 135527318736363, tab_chronicle = 114617351115782, tab_cultivate = 102464588844029, tab_hybrid = 81301290945608,
	tab_journey = 126100463815107, tab_quests = 85225139341702, tab_ranks = 84691617364988, tab_realms = 86689050388206, 	tab_secrets = 72861401954618, tab_stats = 139405831254585, tab_store = 122093104903965, tab_work = 115708079038125,
	throne_deliberation = 134849361678977, throne_gate = 96970358008600, throne_interior = 99813538545263, throne_revelation = 103655070997833,
	wood_frostpine = 105019558822244, wood_mistfang = 101182463143343, wood_nameless = 115807747125286, wood_redroot = 98911891720075,
	wood_starfall = 77143393085724, wood_sunken = 95826138208327, wood_thunder = 136435746811217, wood_whisper = 125660616811806,
	wp_bone_flute = 75417101452443, wp_bow = 88174639254574, wp_butterfly = 127739462567445, wp_celestial_fist = 139554477530694,
	wp_celestial_iron_fist = 85701154417868, wp_chain_whip = 106253788644510, wp_chaos_gauntlets = 86818399494594, wp_club = 122501308001312,
	wp_creation_blade = 100095843847296, wp_dagger = 94000327509111, wp_dao_blade = 73824856072721, wp_dawn_bow = 121417116029385,
	wp_demon_claw = 100944983475528, wp_dragon_spear = 76066680654186, wp_dragon_staff = 94009684709819, wp_fist = 91627494211201,
	wp_flame_spear = 93075149769633, wp_gate_key = 77607340836938, wp_ghost_blade = 98746161410591, wp_heaven_fist = 114935881145247,
	wp_heaven_glaive = 103535349908474, wp_heaven_piercing_spear = 94526510269565, wp_heaven_s_edge_sabre = 136849474739693,
	wp_heavenly_bow = 102933081082677, wp_hidden_needles = 107355748370805, wp_hook_sword = 128715550713508, wp_iron_fan = 121208994311753,
	wp_iron_fist = 111442769271518, wp_kingmaker = 107593537539559, wp_long_bow = 126600468486253, wp_meteor_hammer = 72638629772163,
	wp_mountain_mover = 76671554883877, wp_needle_of_infinite_tao = 94476650610905, wp_oar = 121393429083678, wp_pen_of_fate = 103734966057521,
	wp_phoenix_whip = 139113687831050, wp_primordial_spear = 102827662884741, wp_qi_blade = 103349898509985, wp_river_whip = 139149460530193,
	wp_saber = 113889397594424, wp_shadow_twins = 132882341909403, wp_sickle = 92055353192489, wp_silence = 95575295974917,
	wp_silk_fan = 97903563517289, wp_soul_binding_whip = 75923792209020, wp_spear = 99222276166936, wp_staff = 133081739400030,
	wp_starfall_bow = 127865565964022, wp_steel_spear = 85588390529783, wp_steel_sword = 101439099590629, wp_still_water = 75778244754309,
	wp_sword = 114909114602271, wp_tao_needle = 123704431553291, wp_the_first_blade = 128732604340864, wp_titan_club = 85945759425223,
	wp_twin_daggers = 125616247244072, wp_umbrella = 104230001720596, wp_void_bow = 82675389097811, wp_void_edge = 128584301150347,
	wp_void_step_blade = 87482060820855, wp_whip = 109838498325320, wv_wake = 122561682619241,
}
for k, v in pairs(MORE) do ID[k] = v; if not (k:find("^wp_") or k:find("^cl_") or k:find("^wood_") or k:find("^tab_")) then A.STEPS[k] = v end end
A.ID = ID
function A.id(key) return ID[key] and ("rbxassetid://" .. ID[key]) or nil end
local U, V2, C3 = UDim2.new, Vector2.new, Color3.fromRGB
local function mk(c, p, props) local o = Instance.new(c); for k, v in pairs(props or {}) do o[k] = v end; o.Parent = p; return o end

function A.banner(par, key, h, caption)
	local id = A.id(key); if not id then return nil end
	local s = mk("Frame", par, { Name = "Art_" .. key, Size = U(1, 0, 0, h or 150), BackgroundColor3 = C3(8, 7, 14), BorderSizePixel = 0, ClipsDescendants = true })
	mk("UICorner", s, { CornerRadius = UDim.new(0, 10) })
	local img = mk("ImageLabel", s, { AnchorPoint = V2(0.5, 0.5), Position = U(0.49, 0, 0.5, 0), Size = U(1.08, 0, 1.08, 0), BackgroundTransparency = 1, Image = id, ScaleType = Enum.ScaleType.Crop, ZIndex = 1 })
	TS:Create(img, TweenInfo.new(20, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = U(0.51, 0, 0.49, 0), Size = U(1.15, 0, 1.15, 0) }):Play()
	local fl = mk("Frame", s, { AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0.5, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2 })
	mk("UIGradient", fl, { Rotation = 90, Transparency = NumberSequence.new(1, 0.3) })
	if caption then
		mk("TextLabel", s, { AnchorPoint = V2(0, 1), Position = U(0, 14, 1, -10), Size = U(1, -28, 0, 20), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C3(240, 232, 250),
			TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.6, Text = caption, ZIndex = 3 })
	end
	return s
end

local playing
function A.play(keys, caption, sub, done)
	if type(keys) == "string" then keys = { keys } end
	local gui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui"); gui = gui and gui:FindFirstChild("XianGui")
	if not gui or playing then if done then task.spawn(done) end return end
	playing = true
	local f = mk("TextButton", gui, { Name = "XArtPlay", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(6, 5, 10), BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 400 })
	local finished = false
	local function finish()
		if finished then return end; finished = true
		TS:Create(f, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("ImageLabel") then TS:Create(d, TweenInfo.new(0.4), { ImageTransparency = 1 }):Play() elseif d:IsA("TextLabel") then TS:Create(d, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play() end
		end
		task.delay(0.45, function() f:Destroy(); playing = false; if done then done() end end)
	end
	f.MouseButton1Click:Connect(finish)          -- a click skips it
	TS:Create(f, TweenInfo.new(0.3), { BackgroundTransparency = 0 }):Play()
	local imgs = {}
	for i, k in ipairs(keys) do
		local img = mk("ImageLabel", f, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1.04, 0, 1.04, 0), BackgroundTransparency = 1, Image = A.id(k) or "", ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, ZIndex = 400 + i })
		imgs[i] = img
	end
	local band = mk("Frame", f, { AnchorPoint = V2(0, 1), Position = U(0, 0, 1, 0), Size = U(1, 0, 0.42, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 420 })
	mk("UIGradient", band, { Rotation = 90, Transparency = NumberSequence.new(1, 0.15) })
	local t1 = mk("TextLabel", f, { AnchorPoint = V2(0.5, 1), Position = U(0.5, 0, 0.86, 0), Size = U(1, -40, 0, 44), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 34, TextColor3 = C3(255, 222, 150),
		TextStrokeTransparency = 0.5, TextTransparency = 1, Text = caption or "", ZIndex = 421 })
	local t2 = mk("TextLabel", f, { AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0.87, 0), Size = U(1, -40, 0, 22), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 16, TextColor3 = C3(225, 215, 240),
		TextStrokeTransparency = 0.6, TextTransparency = 1, Text = sub or "", ZIndex = 421 })
	local per = #keys > 1 and 1.5 or 2.6
	task.spawn(function()
		for i, img in ipairs(imgs) do
			if finished then return end
			TS:Create(img, TweenInfo.new(0.6), { ImageTransparency = 0 }):Play()
			TS:Create(img, TweenInfo.new(per + 0.8, Enum.EasingStyle.Sine), { Size = U(1.12, 0, 1.12, 0) }):Play()
			if i == #imgs then TS:Create(t1, TweenInfo.new(0.5), { TextTransparency = 0 }):Play(); TS:Create(t2, TweenInfo.new(0.7), { TextTransparency = 0 }):Play() end
			task.wait(per)
		end
		task.wait(1.4); finish()
	end)
end

-- what a roll gave you -> its painting. Elements go by the words in their name; weapons by their type.
local WORDS = {
	{ "fire", { "fire", "flame", "blaze", "ember", "inferno", "sun", "phoenix", "lava", "magma", "burn", "heat", "ash" } },
	{ "lightning", { "lightning", "thunder", "storm", "bolt", "tribulation", "spark" } },
	{ "ice", { "ice", "frost", "snow", "cold", "glacier", "winter" } },
	{ "water", { "water", "rain", "tide", "sea", "ocean", "river", "mist", "wave" } },
	{ "dark", { "dark", "shadow", "void", "night", "abyss", "death", "yin", "soul", "blood", "demon", "ghost", "corrupt" } },
	{ "light", { "light", "holy", "radiant", "yang", "dawn", "heaven", "divine", "sacred" } },
	{ "wood", { "wood", "life", "leaf", "tree", "vine", "bloom", "spring", "flower" } },
	{ "earth", { "earth", "stone", "rock", "mountain", "sand", "dust", "crystal", "jade" } },
	{ "wind", { "wind", "air", "gale", "cloud", "sky" } },
	{ "metal", { "metal", "iron", "steel", "gold", "blade", "sword", "edge", "fist", "force" } },
	{ "poison", { "poison", "venom", "toxic", "plague", "rot" } },
	{ "star", { "star", "cosmic", "galaxy", "moon", "space", "time", "chaos", "dao", "fate" } },
}
local WEAP = { sword = "sword", saber = "saber", sabre = "saber", fist = "fist", body = "fist", blunt = "fist", staff = "staff", spear = "staff", whip = "whip", dual = "dual", dagger = "dagger", hidden = "dagger", bow = "dagger" }
function A.rollKey(x, kind)
	if type(x) ~= "table" then return nil end
	do          -- v27 part 4: its own painting first
		local id = x.id and tostring(x.id) or string.lower(tostring(x.name or "")):gsub("%W+", "_")
		local pre = kind == "Bloodline" and { "bl_" } or kind == "Clan" and { "cl_" } or kind == "Weapon" and { "wp_" } or { "el_", "de_" }
		for _, p in ipairs(pre) do if ID[p .. id] then return p .. id end end
	end
	if kind == "Bloodline" then return "bloodline" end
	if kind == "Clan" then return "clan" end
	if kind == "Weapon" then
		local t = string.lower(tostring(x.weaponType or ""))
		if WEAP[t] then return WEAP[t] end
		local n = string.lower(tostring(x.name or ""))
		for w, k in pairs(WEAP) do if n:find(w) then return k end end
		return "sword"
	end
	local s = string.lower(tostring(x.id or "") .. " " .. tostring(x.name or ""))
	for _, e in ipairs(WORDS) do for _, w in ipairs(e[2]) do if s:find(w, 1, true) then return e[1] end end end
	return "star"
end
return A
