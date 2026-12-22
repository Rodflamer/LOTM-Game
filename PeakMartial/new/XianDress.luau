-- XianDress (v28 phase A): every tab sits on a painting, like a page of an illustrated novel.
-- One backdrop behind the tab content follows the open tab: the tab's own painting (XianArt "tab_<name>") when it exists,
-- otherwise the closest painting the game already has. On top: a faint brush title, drifting gold motes and a hairline frame.
-- Nothing here touches a panel's own layout, so tabs that rebuild themselves keep working.
local RS, TS, Run = game:GetService("ReplicatedStorage"), game:GetService("TweenService"), game:GetService("RunService")
local D = {}
local U, V2, C3 = UDim2.new, Vector2.new, Color3.fromRGB
local function mk(c, p, props) local o = Instance.new(c); for k, v in pairs(props or {}) do o[k] = v end; o.Parent = p; return o end

-- tab id -> { painting keys in order of preference, brush title }
D.TABS = {
	cultivate = { { "tab_cultivate", "loading" }, "修 炼" },
	realms = { { "tab_realms", "loading" }, "境 界" },
	body = { { "tab_body", "forest3" }, "炼 体" },
	abode = { { "abode2", "abode1" }, "洞 府" },
	forest = { { "wood_whisper", "forest1" }, "山 林" },
	alchemy = { { "tab_alchemy", "abode3" }, "炼 丹" },
	story = { { "tab_journey", "story_map" }, "道 途" },
	chronicle = { { "tab_chronicle", "story_map" }, "史 记" },
	storyflow = { {}, "天 命" },          -- the story map draws its own painting
	library = { { "tab_secrets", "nirvana" }, "秘 闻" },
	quest = { { "tab_quests", "forest1" }, "任 务" },
	wounds = { { "none", "nirvana" }, "旧 伤" },
	jobs = { { "tab_work", "abode1" }, "营 生" },
	gacha = { { "tab_rolls", "bloodline" }, "机 缘" },
	artifact = { { "tab_arsenal", "sword" }, "兵 器" },
	reincarnation = { { "reincarnate" }, "轮 回" },
	reinctree = { { "rebirth_tree" }, "道 树" },
	hybrid = { { "tab_hybrid", "hybrid" }, "混 血" },
	stats = { { "tab_stats", "none" }, "修 士" },
	inventory = { { "inventory" }, "行 囊" },
	leaderboard = { { "tab_ranks", "clan" }, "天 榜" },
	store = { { "tab_store", "inventory" }, "商 铺" },
}
D.ALPHA = 0.74          -- how faint the painting sits behind the text (1 = gone)

function D.mount(ctx)
	local PA = require(RS:WaitForChild("XianArt"))
	local any = ctx.tabPanels and ctx.tabPanels.cultivate
	local host = any and any.Parent
	if not host then return warn("XianDress: no tab content") end
	local back = mk("Frame", host, { Name = "XDress", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(9, 8, 14), BorderSizePixel = 0, ZIndex = 0, ClipsDescendants = true })
	local img = mk("ImageLabel", back, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1.1, 0, 1.1, 0), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, ZIndex = 0 })
	TS:Create(img, TweenInfo.new(26, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = U(0.52, 0, 0.49, 0), Size = U(1.18, 0, 1.18, 0) }):Play()
	-- ink: the left side (where most text is) stays darker, the right side lets the painting breathe
	local ink = mk("Frame", back, { Size = U(1, 0, 1, 0), BackgroundColor3 = C3(6, 5, 10), BorderSizePixel = 0, ZIndex = 0 })
	mk("UIGradient", ink, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.55, 0.62), NumberSequenceKeypoint.new(1, 0.8) }) })
	local brush = mk("TextLabel", back, { AnchorPoint = V2(1, 1), Position = U(1, -26, 1, -18), Size = U(0, 120, 0.8, 0), BackgroundTransparency = 1, Font = Enum.Font.SourceSansBold, TextScaled = true, TextColor3 = C3(230, 190, 110), TextTransparency = 0.9, TextYAlignment = Enum.TextYAlignment.Bottom, ZIndex = 0, Text = "" })
	mk("UITextSizeConstraint", brush, { MaxTextSize = 96 })
	local frame = mk("Frame", back, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1, -12, 1, -12), BackgroundTransparency = 1, ZIndex = 0 })
	mk("UIStroke", frame, { Color = C3(200, 160, 90), Transparency = 0.78, Thickness = 1 }); mk("UICorner", frame, { CornerRadius = UDim.new(0, 10) })
	local motes = {}
	for i = 1, 14 do
		local m = mk("Frame", back, { AnchorPoint = V2(0.5, 0.5), Size = U(0, 3, 0, 3), BackgroundColor3 = C3(255, 214, 140), BorderSizePixel = 0, ZIndex = 0 })
		mk("UICorner", m, { CornerRadius = UDim.new(1, 0) })
		motes[i] = { m, math.random(), math.random() * 0.6 + 0.2, math.random() * 6.28 }
	end
	local cur
	local function pick(id)
		local d = D.TABS[id]
		if not d then return nil, "" end
		for _, k in ipairs(d[1]) do local a = PA.id(k); if a then return a, d[2] end end
		return false, d[2]
	end
	local T = 0
	Run.Heartbeat:Connect(function(dt)
		local open
		for id, p in pairs(ctx.tabPanels) do if p.Visible and p.Parent == host then open = id break end end
		back.Visible = open ~= nil
		if not open then return end
		if open ~= cur then
			cur = open
			local a, name = pick(open)
			brush.Text = name or ""
			if a then
				img.ImageTransparency = 1; img.Image = a
				TS:Create(img, TweenInfo.new(0.8), { ImageTransparency = D.ALPHA }):Play()
			else img.ImageTransparency = 1 end
		end
		T += dt
		for _, o in ipairs(motes) do
			local k = (T * 0.03 * o[3] + o[2]) % 1
			o[1].Position = U(0.5 + 0.45 * math.sin(o[4] + T * 0.07 * o[3]), 0, 1 - k, 0)
			o[1].BackgroundTransparency = 0.45 + 0.5 * math.abs(1 - 2 * k)
		end
	end)
	return back
end
return D
