-- XianArt (v27 part 3, Phase E): the Codex paintings for every other screen, and three ways to show them.
--   A.banner(par, key, h)        a painted strip that drifts slowly, darker at the bottom (tabs and pages)
--   A.play(key or {keys}, caption, sub, done)   a full-screen moment that dissolves through the paintings (abode builds, a path taken)
--   A.rollKey(x, kind)           the painting that matches what a Fortune roll gave you
local TS = game:GetService("TweenService")
local A = {}
local ID = {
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
}
for k, v in pairs(ITEM) do ID[k] = v end
-- the prologue scenes for the cinema screen (XianCinema reads these as Cin.ART.steps), and the cold open (XianIntro)
A.STEPS = {
}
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
