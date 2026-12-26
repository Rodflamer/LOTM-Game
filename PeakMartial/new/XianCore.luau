-- XianCore (story-only build, 2026-12-25): numbers and time as text, the alignment ladder, and how far along this life is.
-- The old rules (Qi, realms, rarity rolls, work, combat, houses) are in ServerStorage.PM_backup_full_v976.
local Core = {}

local SUF = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "UDc", "DDc", "TDc" }
function Core.fmt(n)
	n = tonumber(n) or 0
	if n ~= n then return "0" end
	local neg = n < 0; n = math.abs(n)
	local s
	if n < 1000 then s = (n % 1 == 0 or n >= 100) and tostring(math.floor(n)) or string.format("%.1f", n)
	else
		local e = math.min(math.floor(math.log10(n) / 3 + 1e-9), #SUF - 1)
		local v = n / 10 ^ (e * 3)
		s = v >= 1000 and string.format("%.2e", n) or string.format(v >= 100 and "%.0f%s" or v >= 10 and "%.1f%s" or "%.2f%s", v, SUF[e + 1])
	end
	return neg and "-" .. s or s
end
function Core.time(s)
	s = math.max(0, math.floor(s))
	if s >= 86400 then return string.format("%dd %dh", s // 86400, s % 86400 // 3600) end
	if s >= 3600 then return string.format("%dh %dm", s // 3600, s % 3600 // 60) end
	if s >= 60 then return string.format("%dm %ds", s // 60, s % 60) end
	return s .. "s"
end
local clamp = math.clamp

local RANK = {}


-- ───────────────────────────── alignment
Core.ALIGN = {
	{ rank = -7, min = -250, max = -200, id = "hde", name = "Heaven Defying Evil", col = { 140, 0, 60 } },
	{ rank = -6, min = -199, max = -150, id = "calamitous", name = "Calamitous", col = { 160, 20, 80 } },
	{ rank = -5, min = -149, max = -100, id = "demonic", name = "Demonic", col = { 180, 40, 100 } },
	{ rank = -4, min = -99, max = -60, id = "sinister", name = "Sinister", col = { 200, 60, 60 } },
	{ rank = -3, min = -59, max = -30, id = "malicious", name = "Malicious", col = { 220, 80, 80 } },
	{ rank = -2, min = -29, max = -10, id = "wicked", name = "Wicked", col = { 220, 120, 120 } },
	{ rank = -1, min = -9, max = -5, id = "wayward", name = "Wayward", col = { 220, 160, 160 } },
	{ rank = 0, min = -4, max = 4, id = "neutral", name = "Neutral", col = { 170, 170, 175 } },
	{ rank = 1, min = 5, max = 9, id = "lawful", name = "Lawful", col = { 180, 220, 255 } },
	{ rank = 2, min = 10, max = 29, id = "orthodox", name = "Orthodox", col = { 140, 200, 255 } },
	{ rank = 3, min = 30, max = 59, id = "righteous", name = "Righteous", col = { 100, 180, 255 } },
	{ rank = 4, min = 60, max = 99, id = "benevolent", name = "Benevolent", col = { 80, 210, 180 } },
	{ rank = 5, min = 100, max = 149, id = "saintly", name = "Saintly", col = { 120, 240, 160 } },
	{ rank = 6, min = 150, max = 199, id = "virtue", name = "Divine Virtue", col = { 200, 255, 160 } },
	{ rank = 7, min = 200, max = 250, id = "dao", name = "Heavenly Dao", col = { 255, 255, 180 } },
}
function Core.align(k)
	k = k or 0
	local f = k > 0 and math.max(1, math.floor(k)) or k < 0 and math.min(-1, math.ceil(k)) or 0
	f = clamp(f, -250, 250)
	for _, a in ipairs(Core.ALIGN) do if f >= a.min and f <= a.max then return a end end
	return Core.ALIGN[8]
end
function Core.alignName(rank) for _, a in ipairs(Core.ALIGN) do if a.rank == rank then return a.name end end return "Neutral" end

-- ───────────────────────────── how far along this life is, 0 to 12
-- Written chapters speak of "realms". Nothing is trained any more, so the story itself carries you: the chapters you have
-- lived through (flags.lifeN), and never less than the act you have reached. Used for pacing side stories and for what the text says of you.
local LIVED = { 8, 18, 30, 45, 60, 78, 96, 116, 138, 162, 188, 216 }
local ACT = { [16] = 2, [18] = 3, [20] = 4, [22] = 5, [24] = 6, [26] = 7, [28] = 8, [30] = 9, [32] = 10 }
local function far(G, pace)
	local f = type(G) == "table" and type(G.flags) == "table" and G.flags or {}
	local n, r = (tonumber(f.lifeN) or 0) * pace, 0
	if f.armAt and not f.cult then return 0 end          -- part 77: nobody has shown you how to breathe yet
	for i, at in ipairs(LIVED) do if n >= at then r = i end end
	local v = type(G) == "table" and type(G.storyFlow) == "table" and G.storyFlow.visited
	if type(v) == "table" then for act, least in pairs(ACT) do if least > r and v["a" .. act .. "_entry"] then r = least end end end
	return r
end
function Core.storyRealm(G) return far(G, 1) end          -- the plain count. XianDuel asks this one: what you were born as doesn't change a fight
-- part 81: the same, for a beast that was born further along and grows faster (XianKin: head, pace). Everything the story tells and opens asks this one
function Core.grown(G)
	if type(G) ~= "table" or G.path ~= "beast" then return far(G, 1) end
	local k = require(script.Parent:WaitForChild("XianKin")).stats(G); local f = type(G.flags) == "table" and G.flags or {}
	return math.min(#LIVED, far(G, k.pace) + (f.armAt and not f.cult and 0 or k.head))
end
return Core
