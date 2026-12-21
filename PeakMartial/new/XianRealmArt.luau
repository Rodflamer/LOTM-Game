-- XianRealmArt v14: thirty-one living pictures, one for each realm. Each shows what a cultivator DOES there, and fills in as you
-- cultivate: f is this stage's Qi (0..1), p is the whole realm (0..1). Drawn from frames only; animated only while you look at it.
local RS, Run = game:GetService("ReplicatedStorage"), game:GetService("RunService")
local A = {}
local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local sin, cos, rad, floor, abs, clamp, pi = math.sin, math.cos, math.rad, math.floor, math.abs, math.clamp, math.pi
local WHITE, BLACK, GOLD = Color3.new(1, 1, 1), Color3.new(), C3(255, 214, 110)
local function mk(c, par, props) local o = Instance.new(c); for k, v in pairs(props) do o[k] = v end; o.Parent = par; return o end
local function rnd(o, r) mk("UICorner", o, { CornerRadius = UDim.new(0, r) }); return o end
local P0 = U(0.5, 0, 0.5, 0)
local function at(x, y) return U(0.5, x, 0.5, y) end
-- ─────────────────── pen: everything is placed from the middle of its parent, in pixels
local function box(par, x, y, w, h, col, o)
	o = o or {}
	local f = mk("Frame", par, { AnchorPoint = V2(0.5, 0.5), Position = at(x, y), Size = U(0, w, 0, h), BackgroundColor3 = col, BackgroundTransparency = o.t or 0, BorderSizePixel = 0, ZIndex = o.z or 2, Rotation = o.rot or 0 })
	if o.r then rnd(f, o.r) end
	if o.grad then mk("UIGradient", f, { Color = ColorSequence.new(o.grad[1], o.grad[2]), Rotation = o.grad[3] or 90, Transparency = o.grad[4] }) end
	return f
end
local function disc(par, x, y, r, col, o) o = o or {}; o.r = 400; return box(par, x, y, r * 2, r * 2, col, o) end
local function ring(par, x, y, r, col, th, o) o = o or {}; o.r = 400; o.t = 1; local f = box(par, x, y, r * 2, r * 2, col, o); local s = mk("UIStroke", f, { Color = col, Thickness = th or 2, Transparency = o.st or 0 }); return f, s end
local function glow(par, x, y, r, col, o) o = o or {}; local h = mk("Frame", par, { AnchorPoint = V2(0.5, 0.5), Position = at(x, y), Size = U(0, r * 2, 0, r * 2), BackgroundTransparency = 1, ZIndex = o.z or 1 }); for i = 1, 6 do local k = i / 6; rnd(mk("Frame", h, { AnchorPoint = V2(0.5, 0.5), Position = P0, Size = U(k, 0, k, 0), BackgroundColor3 = col, BackgroundTransparency = o.t or 0.9, BorderSizePixel = 0, ZIndex = o.z or 1 }), 400) end return h end
local function seg(par, x0, y0, x1, y1, th, col, o) o = o or {}; local dx, dy = x1 - x0, y1 - y0; o.rot = math.deg(math.atan2(dy, dx)); o.r = o.r or math.ceil(th / 2); return box(par, (x0 + x1) / 2, (y0 + y1) / 2, math.sqrt(dx * dx + dy * dy) + th * 0.6, th, col, o) end
local function reseg(f, x0, y0, x1, y1, th) local dx, dy = x1 - x0, y1 - y0; f.Position = at((x0 + x1) / 2, (y0 + y1) / 2); f.Size = U(0, math.sqrt(dx * dx + dy * dy) + th * 0.6, 0, th); f.Rotation = math.deg(math.atan2(dy, dx)) end
local function glyph(par, s, x, y, size, col, o) o = o or {}; return mk("TextLabel", par, { AnchorPoint = V2(0.5, 0.5), Position = at(x, y), Size = U(0, size * 2, 0, size * 1.4), BackgroundTransparency = 1, Text = s, Font = Enum.Font.GothamBold, TextSize = size, TextColor3 = col, TextTransparency = o.t or 0, ZIndex = o.z or 3 }) end
local function hold(par, x, y, w, h, o) o = o or {}; return mk("Frame", par, { AnchorPoint = o.a or V2(0.5, 0.5), Position = at(x, y), Size = U(0, w, 0, h), BackgroundTransparency = 1, ClipsDescendants = o.clip or false, ZIndex = o.z or 3, Rotation = o.rot or 0 }) end
local function dark(c, k) return c:Lerp(BLACK, k or 0.6) end
local function light(c, k) return c:Lerp(WHITE, k or 0.4) end
-- ─────────────────── people. Both are drawn in a 120 x 120 space around their own middle.
local function sitter(par, s, robe, skin, hair, z)
	z = z or 4
	local function b(x, y, w, h, c, r, rot, dz) return box(par, (x - 60) * s, (y - 60) * s, w * s, h * s, c, { r = r * s, rot = rot, z = z + (dz or 0) }) end
	local edge = dark(robe, 0.25)
	b(60, 95, 96, 22, edge, 11); b(27, 91, 34, 22, robe, 11, -8, 1); b(93, 91, 34, 22, robe, 11, 8, 1)
	b(60, 68, 42, 44, robe, 12); b(60, 53, 54, 18, robe, 9)
	b(37, 69, 17, 42, edge, 8, 14, 1); b(83, 69, 17, 42, edge, 8, -14, 1)
	b(60, 80, 34, 16, edge, 8, 0, 1)
	b(60, 84, 20, 10, skin, 5, 0, 2)
	b(60, 43, 10, 10, dark(skin, 0.15), 3); b(60, 28, 23, 26, skin, 12, 0, 1)
	b(60, 19, 26, 16, hair, 8, 0, 2); b(48, 27, 5, 18, hair, 3, 0, 2); b(72, 27, 5, 18, hair, 3, 0, 2); b(60, 8, 12, 12, hair, 6, 0, 2); b(60, 12, 18, 3, GOLD:Lerp(hair, 0.4), 2, 0, 3)
	b(55, 30, 5, 1.6, dark(hair, 0.2), 1, 0, 3); b(65, 30, 5, 1.6, dark(hair, 0.2), 1, 0, 3)
	seg(par, -9 * s, -14 * s, 0, 4 * s, 2.4 * s, light(robe, 0.35), { z = z + 2 }); seg(par, 9 * s, -14 * s, 0, 4 * s, 2.4 * s, light(robe, 0.35), { z = z + 2 })
end
local function stander(par, s, robe, skin, hair, la, ra, z)          -- la / ra: arm angles in degrees, 90 is straight down
	z = z or 4
	local function b(x, y, w, h, c, r, rot, dz) return box(par, (x - 60) * s, (y - 60) * s, w * s, h * s, c, { r = r * s, rot = rot, z = z + (dz or 0) }) end
	local edge = dark(robe, 0.25)
	b(51, 92, 20, 50, edge, 8, 5); b(69, 92, 20, 50, edge, 8, -5); b(60, 88, 30, 52, robe, 9, 0, 1); b(60, 50, 34, 38, robe, 10, 0, 1); b(60, 37, 42, 13, robe, 6, 0, 1)
	b(60, 66, 34, 5, GOLD:Lerp(robe, 0.5), 2, 0, 2)
	local out = {}
	for i, a in ipairs({ la, ra }) do
		local sx = i == 1 and 42 or 78; local ang = rad(a); local len = 36
		local ex, ey = sx + cos(ang) * len, 40 + sin(ang) * len
		out[i] = { seg(par, (sx - 60) * s, -20 * s, (ex - 60) * s, (ey - 60) * s, 11 * s, edge, { z = z + 2 }), disc(par, (ex - 60) * s, (ey - 60) * s, 4.6 * s, skin, { z = z + 3 }), sx = sx }
	end
	b(60, 29, 8, 8, dark(skin, 0.15), 3); b(60, 17, 19, 21, skin, 10, 0, 2); b(60, 10, 21, 13, hair, 7, 0, 3); b(60, 1, 10, 10, hair, 5, 0, 3); b(50, 18, 4, 16, hair, 2, 0, 3); b(70, 18, 4, 16, hair, 2, 0, 3)
	return out
end
local function figure(par, x, y, s, robe, o)          -- sitter or stander in its own holder
	o = o or {}
	local h = hold(par, x, y, 120 * s, 120 * s, { z = o.z or 4 })
	local skin, hair = o.skin or C3(226, 190, 160), o.hair or C3(34, 28, 38)
	if o.stand then h:SetAttribute("a", 1); return h, stander(h, s, robe, skin, hair, o.la or 100, o.ra or 80, o.z) end
	sitter(h, s, robe, skin, hair, o.z)
	return h
end
local function shade(par, x, y, s, col, o) o = o or {}; o.skin, o.hair = col, col; return figure(par, x, y, s, col, o) end          -- a pure silhouette
-- a figure that fills from the ground up
local function filler(par, x, y, s, base, full, o)
	shade(par, x, y, s, base, o)
	local clip = hold(par, x, y + 60 * s, 120 * s, 0, { a = V2(0.5, 1), clip = true, z = 6 })
	local inner = mk("Frame", clip, { AnchorPoint = V2(0.5, 1), Position = U(0.5, 0, 1, 0), Size = U(0, 120 * s, 0, 120 * s), BackgroundTransparency = 1, ZIndex = 6 })
	local oo = o or {}; if oo.stand then stander(inner, s, full, light(full, 0.45), dark(full, 0.35), oo.la or 100, oo.ra or 80, 6) else sitter(inner, s, full, light(full, 0.45), dark(full, 0.35), 6) end
	return function(f) clip.Size = U(0, 120 * s, 0, 120 * s * clamp(0.06 + f * 0.94, 0, 1)) end
end
local function motes(par, n, col, size, z) local t = {}; for i = 1, n do t[i] = { f = disc(par, 0, 0, size or 2, col, { z = z or 5 }), a = i * 2.399, k = (i * 0.754877) % 1 } end return t end
local function stars(par, n, col) local t = {}; for i = 1, n do local s = 0.6 + (i * 0.37 % 1) * 1.1; t[i] = disc(par, ((i * 0.618034) % 1 - 0.5) * 1300, ((i * 0.754877) % 1 - 0.5) * 240, s, col or WHITE, { t = 0.5, z = 1 }) end return function(T) for i, f in ipairs(t) do f.BackgroundTransparency = 0.45 + 0.4 * sin(T * 1.3 + i * 1.7) end end end
local function hills(par, col, y) for i = -8, 8 do box(par, i * 120 + (i % 2) * 30, y + 40 + (i % 2) * 14, 150, 150, col:Lerp(BLACK, (i % 2) * 0.2), { rot = 45, z = 1, r = 8 }) end end
local function ground(par, col, y) box(par, 0, y + 100, 2400, 200, col, { z = 2 }) end
local function rays(par, x, y, n, len, col, t) local h = hold(par, x, y, 4, 4, { z = 1 }); local L = {}; for i = 1, n do local a = i / n * pi * 2; L[i] = seg(h, cos(a) * 30, sin(a) * 30, cos(a) * len, sin(a) * len, 3, col, { t = t or 0.75, z = 1 }) end return h, L end
local function cloud(par, x, y, s, col, o) o = o or {}; local h = hold(par, x, y, 120 * s, 40 * s, { z = o.z or 3 }); for _, c in ipairs({ { -36, 6, 20 }, { -12, -4, 26 }, { 16, -2, 24 }, { 40, 7, 18 }, { 0, 10, 26 } }) do disc(h, c[1] * s, c[2] * s, c[3] * s, col, { t = o.t or 0, z = o.z or 3 }) end return h end

-- ─────────────────── the realms. S = { root, tint }. Each returns update(T, f, p)
local R = {}
R[0] = function(S, q)          -- Mortal Shell: an empty body, filling with Qi
	local s = S; hills(s, C3(20, 20, 34), 60); ground(s, C3(14, 14, 24), 78)
	glow(s, 0, 10, 120, q, { t = 0.96 })
	disc(s, 0, 80, 62, dark(q, 0.85), { z = 2 }).Size = U(0, 150, 0, 16)
	local fill = filler(s, 0, 10, 1.25, C3(62, 60, 92), q)
	local m = motes(s, 22, light(q), 2)
	return function(T, f) fill(f); for _, o in ipairs(m) do local k = (T * 0.22 + o.k) % 1; local r = 150 * (1 - k); o.f.Position = at(cos(o.a + T * 0.2) * r, 10 + sin(o.a + T * 0.2) * r * 0.7); o.f.BackgroundTransparency = 1 - k * 0.9 end end
end
R[1] = function(S, q)          -- Awakened Body: striking the stone post until it, and the bone, answers
	local s = S; hills(s, C3(30, 22, 22), 70); ground(s, C3(22, 17, 18), 74)
	local h, arms = figure(s, -60, 18, 1.15, C3(120, 60, 44), { stand = true, la = 120, ra = 0 })
	box(s, 60, 22, 44, 110, C3(92, 88, 96), { r = 6, z = 3 }); box(s, 60, -30, 52, 12, C3(110, 106, 114), { r = 4, z = 3 })
	local cr = {}; for i, c in ipairs({ { 44, 0, 62, -14 }, { 62, -14, 74, -34 }, { 44, 4, 58, 24 }, { 58, 24, 76, 36 }, { 62, -14, 78, 2 }, { 58, 24, 46, 52 }, { 78, 2, 70, 22 }, { 62, -14, 50, -34 } }) do cr[i] = seg(s, c[1], c[2], c[3], c[4], 3, q, { z = 5, t = 1 }) end
	local fl = glow(s, 38, 2, 34, q, { z = 6 }); local dust = motes(s, 10, C3(170, 160, 160), 2, 6)
	return function(T, f, p)
		local k = (T * 1.4) % 1; local push = k < 0.15 and k / 0.15 or math.max(0, 1 - (k - 0.15) / 0.5)
		h.Position = at(-60 + push * 14, 18); fl.Visible = k > 0.12 and k < 0.32
		for i, c in ipairs(cr) do c.BackgroundTransparency = clamp(1 - (p * 8 - i + 1), 0, 1) end
		for i, o in ipairs(dust) do local kk = clamp((k - 0.14) / 0.7, 0, 1); o.f.Position = at(40 + cos(o.a) * kk * 46, 4 + sin(o.a) * kk * 34 + kk * kk * 30); o.f.BackgroundTransparency = k < 0.14 and 1 or kk end
	end
end
R[2] = function(S, q)          -- Qi Condensed: vapour becomes a drop
	local s = S; glow(s, 0, 0, 150, q, { t = 0.965 }); shade(s, 0, 20, 1.15, C3(58, 58, 92))
	local mist = {}; for i = 1, 14 do mist[i] = { box(s, 0, 0, 46, 8, light(q, 0.2), { r = 4, t = 0.7, z = 3 }), i * 0.449, (i * 0.618) % 1 } end
	local drop = disc(s, 0, 38, 4, light(q, 0.5), { z = 9 }); local dg = glow(s, 0, 38, 40, q, { z = 8 })
	local vials = {}; for i = 1, 9 do vials[i] = disc(s, -120 + i * 24, 100, 5, C3(36, 36, 56), { z = 5 }) end
	return function(T, f, p)
		for _, m in ipairs(mist) do local k = (T * 0.12 + m[3]) % 1; local a = m[2] * 6.28 + k * 9; local r = 170 * (1 - k); m[1].Position = at(cos(a) * r, 38 + sin(a) * r * 0.55); m[1].Rotation = math.deg(a) + 90; m[1].Size = U(0, 10 + 44 * (1 - k), 0, 3 + 6 * (1 - k)); m[1].BackgroundTransparency = 0.9 - k * 0.5 end
		local r = 4 + f * 8 + sin(T * 3) * 0.8; drop.Size = U(0, r * 2, 0, r * 2.2); dg.Size = U(0, 40 + f * 50, 0, 40 + f * 50)
		for i, v in ipairs(vials) do v.BackgroundColor3 = i <= floor(p * 9 + 0.001) and light(q, 0.3) or C3(36, 36, 56) end
	end
end
R[3] = function(S, q)          -- Foundation Forged: nine terraces laid one on another under you
	local s = S; hills(s, C3(22, 24, 30), 80); local st, n = {}, 9
	for i = 1, n do local w = 260 - i * 20; st[i] = box(s, 0, 108 - i * 11, w, 11, C3(96, 92, 88):Lerp(q, i / n * 0.35), { r = 3, z = 2 + i }); box(s, 0, 108 - i * 11 - 4, w - 6, 2, light(q, 0.3), { z = 3 + i, t = 0.4 }) .Parent = st[i]; st[i]:FindFirstChildOfClass("Frame").Position = U(0.5, 0, 0, 2) end
	local h = figure(s, 0, -20, 0.95, C3(70, 78, 110), { z = 14 }); local g = glow(s, 0, 0, 60, q, { z = 13 })
	local sp = motes(s, 12, GOLD, 1.6, 15)
	return function(T, f, p)
		local built = p * n; local top = 108
		for i, b in ipairs(st) do local k = clamp(built - i + 1, 0, 1); b.Visible = k > 0.01; local drop = (1 - k) * -60; b.Position = at(0, 108 - i * 11 + drop); b.BackgroundTransparency = 1 - k; if k > 0.5 then top = 108 - i * 11 end end
		local y = top - 62; h.Position = at(0, y + sin(T * 1.2) * 1.5); g.Position = at(0, y + 20)
		for i, o in ipairs(sp) do local k = (T * 0.6 + o.k) % 1; o.f.Position = at(cos(o.a) * k * 110, top + 4 - sin(k * pi) * 26); o.f.BackgroundTransparency = k end
	end
end
R[4] = function(S, q)          -- Meridian Opened: twelve gates of the body lit in order
	local s = S; glow(s, 0, 4, 130, q, { t = 0.965 }); shade(s, 0, 6, 1.6, C3(44, 44, 74))
	local pts = { { 0, 46 }, { 0, 24 }, { 0, 2 }, { 0, -24 }, { -26, -12 }, { -38, 18 }, { -50, 52 }, { 26, -12 }, { 38, 18 }, { 50, 52 }, { 0, -46 }, { 0, -78 } }
	local links = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 6 }, { 6, 7 }, { 4, 8 }, { 8, 9 }, { 9, 10 }, { 4, 11 }, { 11, 12 } }
	local L, N = {}, {}
	for i, l in ipairs(links) do L[i] = { seg(s, pts[l[1]][1], pts[l[1]][2], pts[l[2]][1], pts[l[2]][2], 3, q, { z = 8, t = 0.8 }), l } end
	for i, c in ipairs(pts) do N[i] = { disc(s, c[1], c[2], 5, C3(60, 58, 84), { z = 10 }), glow(s, c[1], c[2], 18, q, { z = 9, t = 0.86 }) } end
	local run = motes(s, 8, WHITE, 2, 11)
	return function(T, f, p)
		local k = p * 12
		for i, n in ipairs(N) do local on = clamp(k - i + 1, 0, 1); n[1].BackgroundColor3 = C3(60, 58, 84):Lerp(light(q, 0.5), on); n[2].Visible = on > 0.1; local w = 22 + 10 * sin(T * 2 + i); n[2].Size = U(0, w + 14, 0, w + 14) end
		for _, l in ipairs(L) do l[1].BackgroundTransparency = (k >= l[2][2]) and 0.1 or 0.82 end
		for i, o in ipairs(run) do local l = links[(i - 1) % #links + 1]; local kk = (T * 0.8 + o.k) % 1; local a, b = pts[l[1]], pts[l[2]]; o.f.Position = at(a[1] + (b[1] - a[1]) * kk, a[2] + (b[2] - a[2]) * kk); o.f.BackgroundTransparency = k >= l[2] and 0.1 or 1 end
	end
end
R[5] = function(S, q)          -- Qi Sea Formed: the sea inside rises
	local s = S; local tw = stars(s, 30); disc(s, 150, -70, 26, C3(235, 235, 250), { z = 1 }); glow(s, 150, -70, 70, C3(200, 210, 255), { t = 0.95 })
	local h = figure(s, 0, 0, 1, C3(60, 90, 150), { z = 6 })
	local waves = {}; for i = 1, 3 do local w = hold(s, 0, 60, 900, 120, { z = 5 + i * 2 }); for k = -20, 20 do disc(w, k * 48 + i * 16, 60, 30, q:Lerp(BLACK, 0.55 - i * 0.13), { z = 5 + i * 2, t = 0.15 }) end; box(w, 0, 110, 2200, 110, q:Lerp(BLACK, 0.55 - i * 0.13), { z = 5 + i * 2, t = 0.15 }); waves[i] = w end
	return function(T, f, p)
		tw(T); local lvl = 70 - p * 46
		h.Position = at(0, lvl - 42 + sin(T * 1.1) * 4)
		for i, w in ipairs(waves) do w.Position = at(sin(T * (0.5 + i * 0.16) + i) * 26, lvl + i * 12 + sin(T * 1.3 + i * 2) * 4) end
	end
end
R[6] = function(S, q)          -- Golden Core: a sun the size of a thumb, turning in the dantian
	local s = S; glow(s, 0, 0, 170, GOLD, { t = 0.97 }); shade(s, 0, 4, 1.7, C3(84, 60, 44))
	local ry = rays(s, 0, 36, 16, 120, GOLD, 0.85)
	local g = glow(s, 0, 36, 60, GOLD, { z = 8, t = 0.82 }); local core = disc(s, 0, 36, 12, C3(255, 226, 130), { z = 10, grad = { WHITE, C3(255, 170, 40) } })
	local rg = {}; for i = 1, 3 do rg[i] = ring(s, 0, 36, 26 + i * 12, GOLD, 2, { z = 9 }) end
	local shell = motes(s, 18, C3(255, 200, 90), 2.2, 11)
	return function(T, f, p)
		local r = 6 + p * 16 + sin(T * 4) * 0.6; core.Size = U(0, r * 2, 0, r * 2); g.Size = U(0, 70 + p * 90, 0, 70 + p * 90); ry.Rotation = T * 8
		for i, x in ipairs(rg) do local k = abs(cos(T * (0.6 + i * 0.2) + i)); x.Size = U(0, (26 + i * 12) * 2, 0, (26 + i * 12) * 2 * (0.18 + 0.5 * k)); x.Rotation = T * (20 + i * 12) * (i % 2 == 0 and -1 or 1) end
		for _, o in ipairs(shell) do local k = (T * 0.4 + o.k) % 1; local rr = 110 * (1 - k) + r; o.f.Position = at(cos(o.a + k * 4) * rr, 36 + sin(o.a + k * 4) * rr * 0.8); o.f.BackgroundTransparency = 1 - k end
	end
end
R[7] = function(S, q)          -- Nascent Soul: a smaller you steps out of the crown
	local s = S; local tw = stars(s, 24, light(q)); figure(s, 0, 44, 1.05, C3(52, 50, 80))
	local beam = box(s, 0, -40, 40, 130, q, { z = 3, grad = { WHITE, WHITE, 90, NumberSequence.new(1, 0.5) } })
	local halo = glow(s, 0, -50, 70, q, { z = 4, t = 0.9 }); local baby = shade(s, 0, -50, 0.5, light(q, 0.55), { z = 8 }); local rr, rs = ring(s, 0, -50, 40, light(q), 2, { z = 5 })
	return function(T, f, p) tw(T); local y = 4 - p * 66 + sin(T * 1.6) * 4; baby.Position = at(0, y); halo.Position = at(0, y); rr.Position = at(0, y); halo.Size = U(0, 70 + p * 80, 0, 70 + p * 80); local k = (T * 0.5) % 1; rr.Size = U(0, 40 + k * 90, 0, 40 + k * 90); rs.Transparency = k; beam.Size = U(0, 20 + p * 40, 0, 130) end
end
R[8] = function(S, q)          -- Spirit Refining: sitting inside the furnace, dross leaving as smoke
	local s = S; glow(s, 0, 40, 170, C3(255, 110, 40), { t = 0.955 })
	local fl = {}; for i = 1, 26 do fl[i] = { disc(s, 0, 0, 14, C3(255, 120, 40), { z = (i % 2 == 0) and 3 or 8, t = 0.35 }), (i * 0.754877) % 1, ((i * 0.618034) % 1 - 0.5) * 210 } end
	local fill = filler(s, 0, 14, 1.15, C3(52, 34, 34), C3(255, 236, 200)); box(s, 0, 96, 230, 26, C3(70, 46, 36), { r = 12, z = 9 }); box(s, 0, 84, 250, 8, C3(120, 80, 50), { r = 4, z = 9 })
	local dr = motes(s, 14, C3(40, 34, 40), 4, 7)
	return function(T, f, p)
		fill(p)
		for _, o in ipairs(fl) do local k = (T * 0.8 + o[2]) % 1; local r = 20 * (1 - k) + 2; o[1].Position = at(o[3] * (1 - k * 0.6) + sin(T * 4 + o[2] * 20) * 6, 82 - k * 110); o[1].Size = U(0, r * 1.6, 0, r * 2.4); o[1].BackgroundColor3 = C3(255, 230, 120):Lerp(C3(220, 40, 20), k); o[1].BackgroundTransparency = 0.25 + k * 0.7 end
		for _, o in ipairs(dr) do local k = (T * 0.3 + o.k) % 1; o.f.Position = at(cos(o.a) * 40 + sin(T + o.a) * 14, 0 - k * 120); o.f.BackgroundTransparency = 0.3 + k * 0.7 end
	end
end
R[9] = function(S, q)          -- Void Tribulation: standing under the nine bolts
	local s = S; hills(s, C3(16, 14, 26), 70); ground(s, C3(10, 9, 18), 84); for i = -8, 8 do cloud(s, i * 92, -96 + (i % 2) * 10, 1.1, C3(40, 34, 60), { z = 6 }) end
	local h = figure(s, 0, 32, 0.95, C3(70, 50, 110), { stand = true, la = -110, ra = -70 }); local sh, ss = ring(s, 0, 26, 64, q, 3, { z = 5 })
	local bolts = {}; for i = 1, 9 do local b = {}; for k = 1, 6 do b[k] = seg(s, 0, 0, 1, 1, 4, C3(220, 200, 255), { z = 7 }) end; bolts[i] = b end
	local flash = box(s, 0, 0, 2400, 260, C3(210, 190, 255), { t = 1, z = 9 }); local cnt = {}; for i = 1, 9 do cnt[i] = disc(s, -88 + (i - 1) * 22, 108, 5, C3(50, 44, 70), { z = 9 }) end
	local last = -1
	return function(T, f, p)
		local n = clamp(floor(p * 9) + 1, 1, 9); local beat = floor(T * 1.6); local k = (T * 1.6) % 1
		if beat ~= last then last = beat; for i, b in ipairs(bolts) do local on = i == (beat % n) + 1; local x, y = (i - 5) * 46 + (beat * 37 % 40 - 20), -86; for j, sg in ipairs(b) do sg.Visible = on; if on then local tx, ty = x + (0 - x) * (j / 6) + ((beat * 13 + j * 29) % 36 - 18) * (j < 6 and 1 or 0), -86 + j * 15; reseg(sg, x + 0, y, tx, ty, 4); x, y = tx, ty end end end end
		for _, b in ipairs(bolts) do for _, sg in ipairs(b) do sg.BackgroundTransparency = k * 1.4 end end
		flash.BackgroundTransparency = 0.75 + k * 0.6; ss.Transparency = 0.2 + 0.6 * k; sh.Size = U(0, 128 + (1 - k) * 10, 0, 128 + (1 - k) * 10); h.Position = at(((1 - k) ^ 6) * ((beat % 2) * 4 - 2), 32)
		for i, c in ipairs(cnt) do c.BackgroundColor3 = i <= floor(p * 9) and q or C3(50, 44, 70) end
	end
end
R[10] = function(S, q)          -- Immortal Ascension: up the stair of light to the gate
	local s = S; local tw = stars(s, 34); glow(s, 130, -70, 130, GOLD, { t = 0.94 })
	box(s, 108, -66, 10, 84, C3(230, 200, 130), { z = 3, r = 3 }); box(s, 158, -66, 10, 84, C3(230, 200, 130), { z = 3, r = 3 }); box(s, 133, -110, 86, 12, C3(250, 220, 150), { z = 4, r = 5 }); box(s, 133, -96, 70, 6, C3(200, 160, 90), { z = 4, r = 3 }); box(s, 133, -62, 40, 80, WHITE, { z = 2, t = 0.5 })
	local st = {}; for i = 1, 15 do st[i] = box(s, -170 + i * 19, 100 - i * 8.6, 44, 6, light(GOLD, 0.2), { z = 3, r = 3 }) end
	for i = -2, 2 do cloud(s, i * 130, 108 + (i % 2) * 8, 1.1, C3(46, 48, 76), { z = 2 }) end
	local h = figure(s, 0, 0, 0.52, C3(220, 220, 240), { stand = true, la = 110, ra = 70, z = 6 }); local g = glow(s, 0, 0, 50, GOLD, { z = 5, t = 0.9 })
	return function(T, f, p) tw(T); local i = p * 14 + 1; local x, y = -170 + i * 19, 100 - i * 8.6 - 34; h.Position = at(x, y + abs(sin(T * 2.2)) * -3); g.Position = at(x, y); for k, b in ipairs(st) do b.BackgroundTransparency = k <= i + 1 and 0 or 0.8 - 0.1 * sin(T * 2 + k) end end
end
R[11] = function(S, q)          -- True Immortal: seated on a cloud, cranes going round
	local s = S; s.BackgroundColor3 = C3(30, 40, 66); disc(s, 0, -40, 74, C3(255, 240, 200), { z = 1, t = 0.1 }); glow(s, 0, -40, 130, C3(255, 230, 180), { t = 0.94 })
	local rg, rs = ring(s, 0, -6, 62, GOLD, 3, { z = 3 }); local h = figure(s, 0, 8, 1, C3(238, 236, 246), { z = 5 }); local c1 = cloud(s, 0, 86, 1.6, C3(226, 230, 244), { z = 9 }); cloud(s, -190, 84, 1.5, C3(120, 136, 176), { z = 2 }); cloud(s, 200, 70, 1.3, C3(120, 136, 176), { z = 2 })
	local cr = {}; for i = 1, 5 do local b = hold(s, 0, 0, 40, 20, { z = 7 }); box(b, 0, 2, 18, 5, WHITE, { r = 3, z = 7 }); local w1, w2 = seg(b, 0, 0, -14, -8, 4, C3(236, 236, 246), { z = 7 }), seg(b, 0, 0, 14, -8, 4, C3(236, 236, 246), { z = 7 }); disc(b, 12, -1, 2.4, C3(220, 60, 50), { z = 8 }); cr[i] = { b, w1, w2, i * 1.256 } end
	return function(T, f, p)
		h.Position = at(0, 8 + sin(T) * 3); c1.Position = at(0, 86 + sin(T) * 3); rs.Transparency = 0.2; rg.Size = U(0, 110 + p * 50, 0, 110 + p * 50)
		for i, c in ipairs(cr) do c[1].Visible = i <= 1 + floor(p * 4.99); local a = T * 0.5 + c[4]; c[1].Position = at(cos(a) * 180, -10 + sin(a) * 52); c[1].ZIndex = sin(a) > 0 and 11 or 2; local fl = sin(T * 6 + i) * 8; reseg(c[2], 0, 0, -14, -2 - fl, 4); reseg(c[3], 0, 0, 14, -2 - fl, 4) end
	end
end
R[12] = function(S, q)          -- Celestial Being: drawing your own constellation
	local s = S; local tw = stars(s, 70, C3(190, 205, 255)); shade(s, 0, 60, 0.9, C3(50, 56, 100))
	local pts = { { 0, 24 }, { -30, 0 }, { -66, 12 }, { -96, -20 }, { -70, -60 }, { -34, -80 }, { 0, -96 }, { 34, -80 }, { 70, -60 }, { 96, -20 }, { 66, 12 }, { 30, 0 } }
	local N, L = {}, {}; for i, c in ipairs(pts) do N[i] = { disc(s, c[1], c[2], 4, C3(70, 76, 110), { z = 6 }), glow(s, c[1], c[2], 18, C3(160, 190, 255), { z = 5, t = 0.88 }) }; local d = pts[i % #pts + 1]; L[i] = seg(s, c[1], c[2], d[1], d[2], 2, C3(170, 200, 255), { z = 4, t = 1 }) end
	return function(T, f, p) tw(T); local k = p * 12; for i, n in ipairs(N) do local on = clamp(k - i + 1, 0, 1); n[1].BackgroundColor3 = C3(70, 76, 110):Lerp(WHITE, on); n[2].Visible = on > 0.1; local w = 26 + 8 * sin(T * 3 + i); n[2].Size = U(0, w, 0, w); L[i].BackgroundTransparency = k >= i and 0.15 + 0.2 * sin(T * 2 + i) or 1 end end
end
R[13] = function(S, q)          -- Dao Comprehension: before the turning wheel, eight trigrams answered one by one
	local s = S; local w = hold(s, 0, -8, 150, 150, { z = 2 })
	disc(w, 0, 0, 75, C3(225, 225, 235), { z = 2 }); local half = mk("Frame", w, { Size = U(0.5, 0, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 3 }); rnd(mk("Frame", half, { Size = U(2, 0, 1, 0), BackgroundColor3 = C3(22, 20, 30), BorderSizePixel = 0, ZIndex = 3 }), 400)
	disc(w, 0, -37.5, 37.5, C3(22, 20, 30), { z = 4 }); disc(w, 0, 37.5, 37.5, C3(225, 225, 235), { z = 4 }); disc(w, 0, -37.5, 10, C3(225, 225, 235), { z = 5 }); disc(w, 0, 37.5, 10, C3(22, 20, 30), { z = 5 })
	local tri = {}; for i = 1, 8 do local a = i / 8 * pi * 2; local h = hold(s, cos(a) * 112, -8 + sin(a) * 100, 30, 30, { z = 4, rot = math.deg(a) + 90 }); local t = {}; for k = 1, 3 do if floor((i - 1) / 2 ^ (k - 1)) % 2 == 0 then table.insert(t, box(h, 0, (k - 2) * 8, 26, 4, WHITE, { z = 4 })) else table.insert(t, box(h, -8, (k - 2) * 8, 10, 4, WHITE, { z = 4 })); table.insert(t, box(h, 8, (k - 2) * 8, 10, 4, WHITE, { z = 4 })) end end; tri[i] = t end
	shade(s, 0, 82, 0.62, C3(8, 8, 14), { z = 8 })
	return function(T, f, p) w.Rotation = T * (8 + p * 20); local k = p * 8; for i, t in ipairs(tri) do local on = clamp(k - i + 1, 0, 1); for _, b in ipairs(t) do b.BackgroundColor3 = C3(60, 58, 76):Lerp(GOLD, on) end end end
end
R[14] = function(S, q)          -- Heaven Defying: a fist, and a sky that did not expect it
	local s = S; s.BackgroundColor3 = C3(34, 14, 22); ground(s, C3(14, 8, 12), 92); local fx = glow(s, 0, -80, 130, C3(255, 90, 70), { t = 0.94 })
	for i = -10, 10 do box(s, i * 78, -112, 84, 34, C3(58, 30, 44), { r = 12, z = 2 }) end
	local h = figure(s, 0, 46, 1, C3(150, 40, 46), { stand = true, la = 110, ra = -86 })
	local cr = {}; for i = 1, 14 do local a = -pi / 2 + (i - 7.5) * 0.42; local x0, y0 = 20, -62; local x1, y1 = x0 + cos(a) * 60, y0 + sin(a) * 40; local x2, y2 = x1 + cos(a + (i % 2 == 0 and 0.5 or -0.5)) * 90, y1 + sin(a) * 40; cr[i] = { seg(s, x0, y0, x1, y1, 4, WHITE, { z = 6 }), seg(s, x1, y1, x2, y2, 2.5, C3(255, 200, 180), { z = 6 }) } end
	local rg, rs = ring(s, 20, -56, 30, WHITE, 4, { z = 7 }); local deb = motes(s, 14, C3(90, 54, 66), 4, 5)
	return function(T, f, p)
		local k = (T * 0.8) % 1; rg.Size = U(0, 20 + k * 200, 0, 20 + k * 200); rs.Transparency = k; h.Position = at(0, 46 - math.max(0, 1 - k * 4) * 8)
		for i, c in ipairs(cr) do local on = clamp(p * 14 - i + 1.5, 0, 1); c[1].BackgroundTransparency = 1 - on * (0.6 + 0.4 * sin(T * 7 + i)); c[2].BackgroundTransparency = 1 - on * 0.8 end
		for _, o in ipairs(deb) do local kk = (T * 0.4 + o.k) % 1; o.f.Position = at(cos(o.a) * 240, -100 + kk * 200); o.f.Rotation = T * 90; o.f.BackgroundTransparency = kk end
	end
end
R[15] = function(S, q)          -- Primordial Qi: clear rises, turbid sinks, and you are the line between
	local s = S; local up = box(s, 0, -60, 2400, 120, C3(190, 214, 240), { z = 1, grad = { C3(230, 240, 255), C3(60, 70, 100) } }); local dn = box(s, 0, 60, 2400, 120, C3(70, 44, 36), { z = 1, grad = { C3(60, 44, 50), C3(30, 18, 16) } })
	local m1, m2 = motes(s, 20, WHITE, 3, 3), motes(s, 20, C3(130, 84, 60), 4, 3); glow(s, 0, 0, 90, q, { z = 3, t = 0.9 }); local h = shade(s, 0, -2, 0.95, C3(14, 12, 20), { z = 6 })
	return function(T, f, p) local d = 10 + p * 50; up.Position = at(0, -60 - d * 0.3); dn.Position = at(0, 60 + d * 0.3); s.BackgroundColor3 = q:Lerp(BLACK, 0.5); h.Position = at(0, -2 + sin(T) * 3)
		for _, o in ipairs(m1) do local k = (T * 0.18 + o.k) % 1; o.f.Position = at(cos(o.a) * 300, 10 - k * 130); o.f.BackgroundTransparency = k end
		for _, o in ipairs(m2) do local k = (T * 0.18 + o.k) % 1; o.f.Position = at(cos(o.a) * 300, -10 + k * 130); o.f.BackgroundTransparency = k end end
end
R[16] = function(S, q)          -- Sovereign: the throne, and more of them kneeling each time you look
	local s = S; s.BackgroundColor3 = C3(26, 16, 12); local ry = rays(s, 0, -30, 20, 220, GOLD, 0.9); ground(s, C3(34, 22, 16), 84)
	box(s, 0, -10, 96, 130, C3(120, 84, 34), { r = 16, z = 3 }); box(s, 0, -14, 76, 116, C3(150, 30, 34), { r = 12, z = 3 }); disc(s, 0, -80, 14, GOLD, { z = 4 }); box(s, -52, 34, 18, 60, C3(140, 98, 40), { r = 6, z = 6 }); box(s, 52, 34, 18, 60, C3(140, 98, 40), { r = 6, z = 6 }); box(s, 0, 74, 170, 16, C3(150, 108, 46), { r = 4, z = 6 }); box(s, 0, 90, 230, 16, C3(110, 78, 34), { r = 4, z = 6 })
	figure(s, 0, 10, 0.9, C3(230, 190, 90), { z = 5 })
	local kn = {}; for i = 1, 14 do local side = i % 2 == 0 and 1 or -1; local x = side * (134 + floor((i - 1) / 2) * 27); local k = hold(s, x, 92, 40, 40, { z = 7 }); box(k, 0, 6, 24, 18, C3(16, 11, 10), { r = 8, z = 7 }); disc(k, -side * 9, -3, 6, C3(16, 11, 10), { z = 7 }); kn[i] = k end
	return function(T, f, p) ry.Rotation = T * 4; for i, k in ipairs(kn) do local on = clamp(p * 14 - i + 1.4, 0, 1); k.Visible = on > 0; k.Position = at(k.Position.X.Offset, 96 - on * 4 + sin(T * 1.2 + i) * 1) end end
end
R[17] = function(S, q)          -- Half-Step Divine: gold climbs the body; the other half is still yours
	local s = S; glow(s, 0, 0, 160, GOLD, { t = 0.965 }); local ry, L = rays(s, 0, 0, 24, 170, GOLD, 0.85); figure(s, 0, 8, 1.5, C3(66, 62, 92), { z = 4 })
	local clip = hold(s, 0, 98, 180, 0, { a = V2(1, 1), clip = true, z = 9 }); local inner = mk("Frame", clip, { AnchorPoint = V2(0, 1), Position = U(1, -90, 1, 0), Size = U(0, 180, 0, 180), BackgroundTransparency = 1, ZIndex = 9 }); sitter(inner, 1.5, C3(255, 206, 90), C3(255, 236, 180), C3(190, 130, 40), 9)
	local crack = {}; for i = 1, 7 do crack[i] = seg(s, (i % 2 == 0 and 4 or -4), 92 - i * 22, (i % 2 == 0 and -4 or 4), 70 - i * 22, 3, WHITE, { z = 16 }) end
	return function(T, f, p) clip.Size = U(0, 180, 0, 180 * clamp(0.1 + p * 0.9, 0, 1)); ry.Rotation = T * 5; for i, c in ipairs(crack) do c.BackgroundTransparency = (p * 7 >= i - 1) and 0.2 + 0.4 * sin(T * 5 + i) or 1 end end
end
R[18] = function(S, q)          -- Divine: the thousand-armed form unfolds
	local s = S; s.BackgroundColor3 = C3(30, 22, 10); local ry = rays(s, 0, -6, 28, 240, GOLD, 0.88); local rg, rs = ring(s, 0, -10, 92, GOLD, 4, { z = 2 })
	local arms = {}; for i = 1, 16 do local a = -pi + (i - 0.5) / 16 * pi; local x0, y0, x1, y1 = cos(a) * 16, -6 + sin(a) * 10, cos(a) * 92, -6 + sin(a) * 84; arms[i] = { seg(s, x0, y0, x1, y1, 8, C3(214, 160, 60), { z = 3 }), disc(s, x1, y1, 7, C3(255, 226, 160), { z = 4 }), a } end
	figure(s, 0, 12, 1.15, C3(250, 200, 90), { z = 6, skin = C3(255, 232, 180), hair = C3(150, 96, 30) })
	return function(T, f, p) ry.Rotation = -T * 4; rs.Transparency = 0.3 + 0.2 * sin(T * 2); for i, r in ipairs(arms) do local ord = (i * 7) % 16; local on = clamp(p * 16 - ord + 0.5, 0, 1); local w = 1 + 0.04 * sin(T * 2 + i); local x1, y1 = cos(r[3]) * (16 + 76 * on) * w, -6 + sin(r[3]) * (10 + 74 * on) * w; reseg(r[1], cos(r[3]) * 16, -6 + sin(r[3]) * 10, x1, y1, 8); r[2].Position = at(x1, y1); r[1].Visible = on > 0.02; r[2].Visible = on > 0.02 end end
end
R[19] = function(S, q)          -- Transcendent: stepping out of the painting
	local s = S; s.BackgroundColor3 = C3(22, 20, 30); box(s, -50, 0, 260, 190, C3(120, 84, 44), { r = 4, z = 1 }); local pic = box(s, -50, 0, 240, 170, C3(196, 186, 160), { z = 2 }); pic.ClipsDescendants = true
	for i = -2, 2 do box(pic, i * 70, 70 + (i % 2) * 10, 90, 90, C3(120, 120, 110), { rot = 45, z = 2, r = 4 }) end; disc(pic, 70, -44, 18, C3(190, 80, 60), { z = 2 })
	glow(s, 120, 10, 110, q, { t = 0.94 }); local ink = shade(pic, 0, 20, 0.95, C3(40, 38, 40), { stand = true, la = 110, ra = 20, z = 3 }); local real = figure(s, 0, 20, 0.95, C3(90, 120, 190), { stand = true, la = 110, ra = 20, z = 7 })
	return function(T, f, p) local x = -70 + p * 190; ink.Position = at(x + 50, 20); real.Position = at(x, 20 + sin(T * 1.4) * 2); local outside = x > 60; for _, d in ipairs(real:GetChildren()) do if d:IsA("Frame") then d.BackgroundTransparency = clamp(1 - (x - 10) / 70, 0, 1) end end end
end
R[20] = function(S, q)          -- World Devourer: they come in, one orbit at a time
	local s = S; local tw = stars(s, 50); local g = glow(s, 0, 0, 120, C3(200, 60, 90), { t = 0.92 }); local sp = {}
	for i = 1, 30 do sp[i] = box(s, 0, 0, 30, 4, C3(220, 80, 110):Lerp(C3(255, 190, 120), i / 30), { r = 2, z = 3 }) end
	disc(s, 0, 0, 36, BLACK, { z = 6 }); local _, rs = ring(s, 0, 0, 38, C3(255, 170, 120), 3, { z = 7 }); shade(s, 0, 0, 0.5, C3(40, 14, 24), { z = 8 })
	local pl = {}; for i = 1, 7 do local c = Color3.fromHSV((i * 0.17) % 1, 0.45, 0.8); local b = hold(s, 0, 0, 36, 36, { z = 5 }); disc(b, 0, 0, 12, c, { z = 5, grad = { light(c), dark(c, 0.5), 45 } }); ring(b, 0, 0, 16, dark(c, 0.2), 1.5, { z = 5 }).Size = U(0, 36, 0, 10); pl[i] = { b, (i * 0.618) % 1, i * 2.1 } end
	return function(T, f, p) tw(T)
		for i, b in ipairs(sp) do local k = (T * 0.25 + i / 30) % 1; local r, a = 40 + (1 - k) * 130, i * 0.9 + k * 7 + T * 0.5; b.Position = at(cos(a) * r, sin(a) * r * 0.62); b.Rotation = math.deg(math.atan2(cos(a) * 0.62, -sin(a))); b.BackgroundTransparency = 1 - k * 0.8 end
		for i, o in ipairs(pl) do o[1].Visible = i <= 2 + floor(p * 5); local k = (T * 0.09 + o[2]) % 1; local r, a = 34 + (1 - k) * 230, o[3] + k * 6; o[1].Position = at(cos(a) * r, sin(a) * r * 0.55); local sc = clamp((1 - k) * 1.4 + 0.1, 0.1, 1); for _, d in ipairs(o[1]:GetChildren()) do if d:IsA("Frame") then d.Size = U(0, (d:FindFirstChildOfClass("UIStroke") and 36 or 24) * sc, 0, (d:FindFirstChildOfClass("UIStroke") and 10 or 24) * sc) end end end
		g.Size = U(0, 200 + sin(T * 3) * 14, 0, 200 + sin(T * 3) * 14) end
end
R[21] = function(S, q)          -- Eternal: the glass where the sand has been told to stop
	local s = S; glow(s, 0, 0, 150, q, { t = 0.965 }); local ticks = {}; for i = 1, 60 do local a = i / 60 * pi * 2 - pi / 2; ticks[i] = seg(s, cos(a) * 104, sin(a) * 104, cos(a) * (i % 5 == 0 and 92 or 98), sin(a) * (i % 5 == 0 and 92 or 98), i % 5 == 0 and 3 or 2, C3(90, 88, 110), { z = 3 }) end
	local h1, h2 = seg(s, 0, 0, 0, -60, 4, light(q, 0.5), { z = 4 }), seg(s, 0, 0, 40, 0, 5, light(q, 0.2), { z = 4 }); figure(s, 0, 10, 0.85, C3(210, 206, 226), { z = 7 })
	local sand = motes(s, 24, GOLD, 2, 5)
	return function(T, f, p) local slow = 1 - p * 0.97; local TT = T * slow; for i, t in ipairs(ticks) do t.BackgroundColor3 = i <= p * 60 and GOLD or C3(90, 88, 110) end
		local a = TT * 1.6 - pi / 2; reseg(h1, 0, 0, cos(a) * 80, sin(a) * 80, 4); local b = TT * 0.3; reseg(h2, 0, 0, cos(b) * 54, sin(b) * 54, 5)
		for _, o in ipairs(sand) do local k = (TT * 0.4 + o.k) % 1; o.f.Position = at(cos(o.a) * 150 + 30 * sin(o.a * 5), -120 + k * 240); o.f.BackgroundTransparency = 0.35 end end
end
R[22] = function(S, q)          -- Boundless: every horizon is a door into a larger one
	local s = S; local fr = {}; for i = 1, 8 do local b = box(s, 0, 0, 100, 60, BLACK, { t = 1, z = 1 }); local st = mk("UIStroke", b, { Color = q, Thickness = 2 }); fr[i] = { b, st } end
	glow(s, 0, 0, 80, light(q), { t = 0.92 }); local h = figure(s, 0, 4, 0.7, light(q, 0.6), { z = 6 })
	return function(T, f, p) for i, b in ipairs(fr) do local k = (T * 0.14 + i / 8) % 1; local w = 30 * 2 ^ (k * 5); b[1].Size = U(0, w * 1.7, 0, w); b[1].Rotation = k * 40 * (0.3 + p); b[2].Color = q:Lerp(Color3.fromHSV((i / 8 + T * 0.03) % 1, 0.5, 1), p); b[2].Transparency = 1 - sin(k * pi) end end
end
R[23] = function(S, q)          -- Formless: letting go of the outline
	local s = S; glow(s, 0, 6, 120, q, { t = 0.965 }); local body = shade(s, 0, 6, 1.35, light(q, 0.35), { z = 4 }); local m = motes(s, 70, light(q, 0.5), 2.2, 6)
	return function(T, f, p) for _, d in ipairs(body:GetChildren()) do if d:IsA("Frame") then d.BackgroundTransparency = 0.1 + p * 0.85 end end
		for i, o in ipairs(m) do local k = (T * 0.1 + o.k) % 1; local x, y = ((i * 0.618034) % 1 - 0.5) * 110, ((i * 0.5698403) % 1 - 0.5) * 130 + 10; o.f.Position = at(x + sin(T * 0.8 + i) * 12 + cos(o.a) * k * 210 * p, y - k * 70 * p + cos(T + i) * 5); o.f.BackgroundTransparency = (i / 70 < 0.15 + p) and 0.1 + k * 0.85 or 1 end end
end
R[24] = function(S, q)          -- Beyond Heaven: nine heavens below, and still climbing
	local s = S; local tw = stars(s, 50); local lay = {}; for i = 1, 9 do local c = Color3.fromHSV((0.55 + i * 0.045) % 1, 0.5, 0.85); lay[i] = { box(s, 0, 0, 340 - i * 14, 10, c, { r = 5, z = 10 - i, t = 0.25 }), box(s, 0, 0, 240 - i * 14, 4, WHITE, { r = 2, z = 10 - i, t = 0.6 }) } end
	local h = figure(s, 0, 0, 0.62, C3(240, 236, 250), { stand = true, la = 120, ra = 60, z = 12 }); local g = glow(s, 0, 0, 60, GOLD, { z = 11, t = 0.9 })
	return function(T, f, p) tw(T); local k = p * 9; for i, l in ipairs(lay) do local y = 108 - i * 18 + (i <= k and 0 or 0); l[1].Position = at(sin(T * 0.6 + i) * 8, y); l[2].Position = at(sin(T * 0.6 + i) * 8, y - 5); l[1].BackgroundTransparency = i <= k + 0.5 and 0.15 or 0.8 end; local y = 108 - math.min(9.4, k + 0.6) * 18 - 40; h.Position = at(0, y + sin(T * 1.8) * 3); g.Position = at(0, y) end
end
R[25] = function(S, q)          -- Dao Origin: the tree everything is a leaf of
	local s = S; glow(s, 0, -30, 160, C3(120, 255, 170), { t = 0.965 }); local br, leaf = {}, {}
	local function grow(x, y, a, len, th, d) local x1, y1 = x + cos(a) * len, y + sin(a) * len; table.insert(br, { x, y, x1, y1, th, d, seg(s, x, y, x1, y1, th, C3(200, 180, 120):Lerp(C3(140, 255, 190), d / 5), { z = 3 }) }); if d >= 5 then table.insert(leaf, disc(s, x1, y1, 4, C3(170, 255, 200), { z = 4 })) return end; grow(x1, y1, a - 0.42, len * 0.76, th * 0.7, d + 1); grow(x1, y1, a + 0.42, len * 0.76, th * 0.7, d + 1) end
	grow(0, 96, -pi / 2, 52, 9, 1)
	for i = -3, 3 do seg(s, 0, 92, i * 46, 116, 4, C3(200, 180, 120), { z = 2, t = 0.2 }) end
	shade(s, 0, 84, 0.5, C3(40, 62, 52), { z = 9 })
	return function(T, f, p) local k = p * 5 + 0.6; for _, b in ipairs(br) do local on = clamp(k - b[6] + 1, 0, 1); b[7].Visible = on > 0.02; reseg(b[7], b[1], b[2], b[1] + (b[3] - b[1]) * on, b[2] + (b[4] - b[2]) * on, b[5]) end; for i, l in ipairs(leaf) do local on = clamp(p * #leaf * 1.2 - i + 1, 0, 1) * clamp(k - 4, 0, 1); local r = (3 + 1.4 * sin(T * 2 + i)) * on; l.Size = U(0, r * 2, 0, r * 2); l.Visible = on > 0 end end
end
R[26] = function(S, q)          -- Chaos Realm: shards of every colour, taught to hold a ring
	local s = S; local sh = {}; for i = 1, 40 do sh[i] = { box(s, 0, 0, 16 + i % 4 * 5, 7, Color3.fromHSV(i / 40, 0.75, 1), { z = 3, t = 0.1 }), i * 2.399, (i * 0.618) % 1 } end; local g = glow(s, 0, 0, 70, WHITE, { t = 0.93 }); shade(s, 0, 4, 0.8, C3(34, 30, 48), { z = 6 })
	return function(T, f, p) for i, o in ipairs(sh) do local wr, wa = 60 + 110 * abs(sin(T * 0.7 + o[2])), T * (0.6 + o[3] * 1.6) + o[2]; local rr, ra = 92, i / 40 * pi * 2 + T * 0.4; local a, r = wa + (ra - wa % (pi * 2)) * 0, wr + (rr - wr) * p; a = (i / 40 < p) and ra or wa; o[1].Position = at(cos(a) * r * 1.2, sin(a) * r * 0.85); o[1].Rotation = (i / 40 < p) and math.deg(a) + 90 or T * 120 + i * 40; o[1].BackgroundColor3 = Color3.fromHSV((i / 40 + T * 0.05) % 1, 0.75 - p * 0.3, 1) end; g.Size = U(0, 120 + p * 60, 0, 120 + p * 60) end
end
R[27] = function(S, q)          -- Void Emperor: enthroned in the mouth of a black sun
	local s = S; local tw = stars(s, 60); local g = glow(s, 0, -6, 130, C3(150, 70, 255), { t = 0.94 }); local disk = {}; for i = 1, 5 do local r, st = ring(s, 0, -6, 70 + i * 10, C3(255, 190, 120):Lerp(C3(150, 60, 255), i / 5), 4, { z = 3 }); r.Size = U(0, (70 + i * 12) * 2, 0, (70 + i * 12) * 0.5); disk[i] = { r, st } end
	disc(s, 0, -6, 56, BLACK, { z = 4 }); local _, hs = ring(s, 0, -6, 57, C3(255, 220, 190), 2, { z = 5 }); box(s, 0, 10, 50, 70, C3(30, 18, 50), { r = 12, z = 5 }); figure(s, 0, 20, 0.72, C3(60, 30, 100), { z = 6, hair = C3(200, 180, 255) })
	local inn = motes(s, 26, C3(220, 180, 255), 1.8, 4)
	return function(T, f, p) tw(T); for i, d in ipairs(disk) do d[1].Rotation = -14 + sin(T * 0.5 + i) * 4; d[2].Transparency = i / 5 <= 0.2 + p * 0.8 and 0.15 + 0.2 * sin(T * 3 + i) or 0.9 end; for _, o in ipairs(inn) do local k = (T * 0.25 + o.k) % 1; local r, a = 210 * (1 - k) + 50, o.a + k * 5; o.f.Position = at(cos(a) * r, -6 + sin(a) * r * 0.5); o.f.BackgroundTransparency = 1 - k end; g.Size = U(0, 240 + p * 60 + sin(T * 2) * 8, 0, 240 + p * 60 + sin(T * 2) * 8) end
end
R[28] = function(S, q)          -- First Existence: one light, and an outline deciding to be someone
	local s = S; s.BackgroundColor3 = C3(2, 2, 4); local g = glow(s, 0, 0, 60, WHITE, { t = 0.9 })
	local o = { { -40, 78 }, { -62, 60 }, { -44, 44 }, { -32, 10 }, { -34, -14 }, { -14, -24 }, { -15, -46 }, { -10, -64 }, { 0, -74 }, { 10, -64 }, { 15, -46 }, { 14, -24 }, { 34, -14 }, { 32, 10 }, { 44, 44 }, { 62, 60 }, { 40, 78 }, { -40, 78 } }
	local L = {}; for i = 1, #o - 1 do L[i] = seg(s, o[i][1], o[i][2], o[i + 1][1], o[i + 1][2], 2.5, WHITE, { z = 4 }) end
	local pt = disc(s, 0, 0, 5, WHITE, { z = 6 }); local pg = glow(s, 0, 0, 40, light(q), { z = 5, t = 0.88 })
	return function(T, f, p) local k = p * (#o - 1); for i, l in ipairs(L) do local on = clamp(k - i + 1, 0, 1); l.Visible = on > 0.02; reseg(l, o[i][1], o[i][2], o[i][1] + (o[i + 1][1] - o[i][1]) * on, o[i][2] + (o[i + 1][2] - o[i][2]) * on, 2.5) end; local i = clamp(floor(k) + 1, 1, #o - 1); local kk = k - floor(k); local x, y = o[i][1] + (o[i + 1][1] - o[i][1]) * kk, o[i][2] + (o[i + 1][2] - o[i][2]) * kk; pt.Position = at(x, y); pg.Position = at(x, y); local r = 50 + p * 120 + sin(T * 1.5) * 10; g.Size = U(0, r * 2, 0, r * 2) end
end
R[29] = function(S, q)          -- Before All Things: the egg, and someone turning over inside it
	local s = S; s.BackgroundColor3 = C3(4, 3, 8); local g = glow(s, 0, 0, 140, GOLD, { t = 0.95 }); local egg = box(s, 0, 0, 150, 200, C3(70, 58, 84), { r = 400, z = 3, grad = { C3(150, 126, 120), C3(40, 30, 56) } }); local inn = shade(s, 0, 24, 0.9, C3(30, 20, 40), { z = 4 })
	local cr = {}; for i = 1, 12 do local a = i / 12 * pi * 2; local x0, y0 = cos(a) * 24, sin(a) * 34; local x1, y1 = cos(a + 0.25) * 48, sin(a + 0.25) * 66; local x2, y2 = cos(a) * 70, sin(a) * 94; cr[i] = { seg(s, x0, y0, x1, y1, 3, C3(255, 226, 150), { z = 5 }), seg(s, x1, y1, x2, y2, 3, C3(255, 226, 150), { z = 5 }) } end
	local ry, L = rays(s, 0, 0, 18, 260, GOLD, 1)
	return function(T, f, p) local sh = p > 0.6 and sin(T * 30) * (p - 0.6) * 4 or 0; egg.Position = at(sh, 0); inn.Position = at(sh, 24); inn.Rotation = sin(T * 0.7) * 6; for i, c in ipairs(cr) do local on = clamp(p * 12 - ((i * 5) % 12), 0, 1); for _, b in ipairs(c) do b.BackgroundTransparency = 1 - on * (0.7 + 0.3 * sin(T * 4 + i)) end end; for i, l in ipairs(L) do l.BackgroundTransparency = 1 - p * 0.3 end; ry.Rotation = T * 6; g.Size = U(0, 200 + p * 160 + sin(T * 2) * 10, 0, 200 + p * 160 + sin(T * 2) * 10) end
end
R[30] = function(S, q)          -- The One Before Creation: a universe, between two hands
	local s = S; s.BackgroundColor3 = C3(0, 0, 0); local aura = glow(s, 0, 0, 190, q, { t = 0.975 }); shade(s, 0, 6, 1.85, C3(48, 42, 74), { z = 3 }); local _, rs = ring(s, 0, -70, 44, GOLD, 2, { z = 2 })
	local core = disc(s, 0, 44, 6, WHITE, { z = 9 }); local cg = glow(s, 0, 44, 50, light(q), { z = 8, t = 0.9 }); local arms = {}
	for i = 1, 72 do arms[i] = { disc(s, 0, 0, 1 + (i % 3) * 0.6, Color3.fromHSV((0.55 + (i % 9) * 0.04) % 1, 0.35, 1), { z = 9 }), i } end
	local tw = stars(s, 60)
	return function(T, f, p) tw(T); local R0 = 20 + p * 70; for _, o in ipairs(arms) do local i = o[2]; local arm = i % 3; local k = i / 72; local a = arm / 3 * pi * 2 + k * 6 + T * (0.9 - k * 0.5); o[1].Position = at(cos(a) * R0 * k, 44 + sin(a) * R0 * k * 0.42); o[1].BackgroundTransparency = k < p + 0.2 and 0.1 or 1 end; cg.Size = U(0, 60 + p * 80, 0, 60 + p * 80); rs.Transparency = 0.3 + 0.3 * sin(T); core.Size = U(0, 8 + p * 8 + sin(T * 3), 0, 8 + p * 8 + sin(T * 3)) end
end
A.LINE = { [0] = "An empty body, filling with Qi.", "Strike until the stone answers.", "Vapour becomes a drop.", "Nine terraces under one seat.", "Twelve gates, opened in order.", "The sea inside is rising.", "A sun the size of a thumb.", "A smaller you steps out of the crown.", "What burns away was never you.", "Nine bolts. Count them.", "One stair, and then another.", "Cranes do not visit mortals.", "Draw your own constellation.", "The wheel asks eight questions.", "The sky did not expect it.", "Clear rises. Turbid sinks. You stay.", "More of them kneel each time you look.", "Half of you is still yours.", "A thousand arms, unfolding.", "Step out of the painting.", "They come in, one orbit at a time.", "The sand has been told to stop.", "Every horizon is a door.", "Let go of the outline.", "Nine heavens, and still climbing.", "Everything is a leaf of it.", "Teach the shards to hold a ring.", "A throne in the mouth of a black sun.", "One light, deciding to be someone.", "Someone turns over inside the egg.", "A universe, between two hands." }
A.R = R
A.kit = { box = box, disc = disc, ring = ring, glow = glow, seg = seg, reseg = reseg, glyph = glyph, hold = hold, figure = figure, shade = shade, motes = motes, cloud = cloud, at = at, stander = stander }
local PATHC = { demon = C3(235, 60, 90), beast = C3(235, 170, 60), human = C3(90, 180, 255), architect = C3(60, 220, 195), weaver = C3(180, 100, 255) }
function A.tint(G) return PATHC[G.path] or C3(160, 130, 255) end
-- v25: painted realms. realm -> rbxassetid. Same rule as the drawn ones: the picture fills in as you cultivate.
-- It starts under a dark veil; the veil lifts from the bottom as the realm's stages fill (p), with a gold line of Qi at its
-- edge that brightens with this stage's Qi (f). Your path's colour tints the light.
A.IMG = { [0] = "rbxassetid://107364191512777", [1] = "rbxassetid://108260237227863", [2] = "rbxassetid://111854290473224", [3] = "rbxassetid://130630802064521", [4] = "rbxassetid://107000769971946", [5] = "rbxassetid://74680626965896", [6] = "rbxassetid://96183001881084", [7] = "rbxassetid://124923041766039", [8] = "rbxassetid://84902004216967", [9] = "rbxassetid://94841305585611", [10] = "rbxassetid://90923415026633", [11] = "rbxassetid://104460125231064", [12] = "rbxassetid://91203181134594", [13] = "rbxassetid://138767260818029", [14] = "rbxassetid://107897897939396", [15] = "rbxassetid://107241724606266", [16] = "rbxassetid://121380945817748", [17] = "rbxassetid://78526826929793", [18] = "rbxassetid://87630697871746", [19] = "rbxassetid://96964673942969", [20] = "rbxassetid://106207000826257", [21] = "rbxassetid://91364119135296", [22] = "rbxassetid://76532329149076", [23] = "rbxassetid://139580051628034", [24] = "rbxassetid://75104287028382", [25] = "rbxassetid://102106851971175", [26] = "rbxassetid://129981872088528", [27] = "rbxassetid://98770032858581", [28] = "rbxassetid://104537568507348", [29] = "rbxassetid://139466728361931", [30] = "rbxassetid://108213027722495" }          -- 2026-12-17, Codex paintings; 18 and 21 repainted 2026-12-21 (the first ones were moderated)
local TS = game:GetService("TweenService")
local function painted(s, id, tint, realm)
	local img = mk("ImageLabel", s, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(1.08, 0, 1.08, 0), BackgroundTransparency = 1, Image = id, ScaleType = Enum.ScaleType.Crop, ZIndex = 31 })
	local dx = ((realm % 5) - 2) * 0.01
	TS:Create(img, TweenInfo.new(20, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = U(0.5 + dx, 0, 0.49, 0), Size = U(1.15, 0, 1.15, 0) }):Play()
	local wash = mk("Frame", s, { Size = U(1, 0, 1, 0), BackgroundColor3 = tint, BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 32 })
	local veil = mk("Frame", s, { Size = U(1, 0, 1, 0), BackgroundColor3 = C3(6, 5, 12), BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 33 })          -- part 36: was 0.18; the scene must read even at Stage I
	mk("UIGradient", veil, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.9, 0), NumberSequenceKeypoint.new(1, 1) }) })
	local edge = mk("Frame", s, { AnchorPoint = V2(0, 0.5), Size = U(1, 0, 0, 2), BackgroundColor3 = light(tint, 0.5), BorderSizePixel = 0, ZIndex = 34 })
	mk("UIGradient", edge, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) })
	local m = motes(s, 14, light(tint, 0.6), 2, 35)
	return function(T, f, p)
		local top = 1 - clamp(p, 0, 1)          -- the veil covers the part not yet earned
		veil.Size = U(1, 0, top * 1.1, 0)
		edge.Position = U(0, 0, top, 0); edge.BackgroundTransparency = 0.6 - 0.5 * f + 0.1 * sin(T * 3); edge.Visible = top > 0.01
		wash.BackgroundTransparency = 0.9 - 0.06 * f
		for i, o in ipairs(m) do local q = (T * 0.04 + o.k) % 1; o.f.Position = U(((i * 0.618) % 1), sin(T + i) * 6, 1 - q * (1 - top * 0.9), 0); o.f.BackgroundTransparency = 0.3 + 0.6 * q end
	end
end
-- one picture in one frame; returns update(T, f, p)
function A.draw(host, realm, tint)
	for _, c in ipairs(host:GetChildren()) do if c.Name == "XArt" then c:Destroy() end end
	local s = rnd(mk("Frame", host, { Name = "XArt", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(8, 8, 16), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 30 }), 14)
	local id = A.IMG[clamp(realm, 0, 30)]
	if id then local ok, fn = pcall(painted, s, id, tint, realm); if ok then return fn, s end; warn("XianRealmArt painted " .. realm .. ": " .. tostring(fn)) end
	local ok, fn = pcall(R[clamp(realm, 0, 30)], s, tint)
	if not ok then warn("XianRealmArt " .. realm .. ": " .. tostring(fn)); return function() end end
	return fn, s
end
function A.mount(ctx)
	local G, panel = ctx.G, ctx.tabPanels.cultivate
	local host; for _, c in ipairs(panel:GetChildren()) do if c:IsA("Frame") and c.Size.Y.Offset == 240 and c.ClipsDescendants then host = c break end end
	if not host then return warn("XianRealmArt: no stage") end
	host.Size = U(host.Size.X.Scale, host.Size.X.Offset, 0, 420)          -- v28: the realm painting is the centre of the tab, not a strip
	local cur, key, label, line
	local T, shown = 0, 0
	Run.Heartbeat:Connect(function(dt)
		if not panel.Visible then return end
		local m = G.majorRealm or 0
		if m > (G.bestRealm or 0) then G.bestRealm = m end
		local k = m .. (G.path or "")
		if k ~= key then
			key = k
			local s; cur, s = A.draw(host, m, A.tint(G)); shown = 0
			if s then
				label = mk("TextLabel", s, { BackgroundTransparency = 1, Position = U(0, 14, 0, 8), Size = U(1, -28, 0, 18), Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 40, Text = "", TextStrokeTransparency = 0.7 })
				line = mk("TextLabel", s, { BackgroundTransparency = 1, Position = U(0, 14, 0, 26), Size = U(1, -28, 0, 16), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C3(190, 186, 206), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 40, Text = A.LINE[m] or "", TextStrokeTransparency = 0.8 })
			end
		end
		T += dt
		local need = 1; local ok, Core = pcall(require, RS.XianCore); if ok then need = Core.qiNeed(m, G.minorRealm or 0) end
		local f = clamp((G.qi or 0) / math.max(1, need), 0, 1)
		local p = clamp(((G.minorRealm or 0) + f) / 10, 0, 1)
		shown += (p - shown) * math.min(1, dt * 4)
		if label then label.Text = ((ctx.MAJOR_REALMS[m + 1] or {}).name or "") .. "   " .. (ctx.MINOR_STAGES[(G.minorRealm or 0) + 1] or "") end
		if cur then local ok2, e = pcall(cur, T, f, shown); if not ok2 then warn("XianRealmArt " .. m .. ": " .. tostring(e)); cur = nil end end
	end)
end
-- the scroll of realms: every picture you have earned, small and still
function A.scroll(ctx, parent, kit)
	local G = ctx.G
	local g = mk("Frame", parent, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIGridLayout", g, { CellSize = U(1 / 3, -6, 0, 150), CellPadding = U(0, 8, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	for m = 0, 30 do
		local open = m <= math.max(G.majorRealm or 0, G.bestRealm or 0)
		local c = rnd(mk("Frame", g, { BackgroundColor3 = C3(16, 15, 23), BorderSizePixel = 0, LayoutOrder = m, ClipsDescendants = true }), 10)
		if open then
			local st = mk("Frame", c, { AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0, 0), Size = U(0, 560, 0, 240), BackgroundTransparency = 1 }); mk("UIScale", st, { Scale = 0.5 })
			local fn = A.draw(st, m, A.tint(G)); pcall(fn, 1.3 + m, 0.8, 0.85)
		end
		mk("TextLabel", c, { BackgroundTransparency = 1, AnchorPoint = V2(0, 1), Position = U(0, 10, 1, -5), Size = U(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = open and WHITE or C3(90, 86, 108), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = open and ((ctx.MAJOR_REALMS[m + 1] or {}).name or "") or "Not reached", ZIndex = 60 })
		if m % 3 == 2 then task.wait() end
	end
end
return A
