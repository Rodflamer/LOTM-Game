-- XianHome v15: the house and its living yard, the realm ladder, the body (training and constitutions), hybrids, the store, and the
-- line you think when you press Cultivate.
local RS, Run, Tween = game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("TweenService")
local Core, P, Life = require(RS:WaitForChild("XianCore")), require(RS:WaitForChild("XianPanels")), require(RS:WaitForChild("XianLife"))
local Art, Voice = require(RS:WaitForChild("XianRealmArt")), require(RS:WaitForChild("XianVoice"))
local PA = require(RS:WaitForChild("XianArt"))          -- v27: Codex paintings
local K = P.kit
local mk, card, text, button, row, bar, wipe, round, line = K.mk, K.card, K.text, K.button, K.row, K.bar, K.wipe, K.round, K.line
local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
local GOLD, GREEN, RED, DIM, INK, GREY = C3(255, 205, 90), C3(110, 230, 150), C3(235, 95, 90), C3(150, 142, 170), C3(232, 226, 242), C3(86, 80, 104)
local H = {}
local ctx, G, panels, Shared
local function rc(r) return (ctx.XianData.RARITY_COLORS and ctx.XianData.RARITY_COLORS[r]) or C3(180, 180, 180) end
local function changed() for _, f in ipairs({ ctx.recalcMult, ctx.recalcHp, ctx.updateSidebar, ctx.saveG }) do pcall(f) end end
local function title(p, a, b) text(p, a, 22, INK, BOLD); if b then text(p, b, 13, DIM) end end
-- a new page, made the way the old ones are
function H.page(c, id)
	local from = c.tabPanels.cultivate
	local f = mk("ScrollingFrame", from.Parent, { Name = "X_" .. id, Size = U(1, 0, 1, 0), CanvasSize = U(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false })
	mk("UIListLayout", f, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }); mk("UIPadding", f, { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 44), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 20) })
	c.tabPanels[id] = f
	return f
end
local function fold(par, label, fill, open0)
	local c = card(par, nil, 10); local open, body = false, nil
	local h = mk("TextButton", c, { BackgroundTransparency = 1, Size = U(1, 0, 0, 22), Text = "", AutoButtonColor = false })
	local t = text(h, "+  " .. label, 13, INK, BOLD, { Size = U(1, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
	local function flip()
		open = not open; t.Text = (open and "-  " or "+  ") .. label
		if open and not body then body = mk("Frame", c, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIListLayout", body, { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }); fill(body) end
		if body then body.Visible = open end
	end
	h.MouseButton1Click:Connect(flip); if open0 then flip() end
	return c
end

-- ═════════════════════════════════ THE YARD. Each piece is drawn in an 80 x 80 holder, ground at y = 34; some move.
local k = Art.kit
local box, disc, ring, glow, seg, reseg, hold, figure, shade, motes, cloud, at = k.box, k.disc, k.ring, k.glow, k.seg, k.reseg, k.hold, k.figure, k.shade, k.motes, k.cloud, k.at
local WOOD, STONE, LEAF, WATER, GOLDC, INKC = C3(120, 84, 52), C3(140, 138, 146), C3(86, 150, 84), C3(90, 160, 215), C3(240, 196, 96), C3(40, 34, 46)
local sin, cos = math.sin, math.cos
local function plant(h, x, y, s, c) seg(h, x, y, x, y - 10 * s, 2, C3(60, 110, 60), { z = 6 }); disc(h, x - 3 * s, y - 8 * s, 4 * s, c or LEAF, { z = 6 }); disc(h, x + 3 * s, y - 10 * s, 4 * s, c or LEAF, { z = 6 }); disc(h, x, y - 14 * s, 3.4 * s, (c or LEAF):Lerp(Color3.new(1, 1, 1), 0.2), { z = 7 }) end
local function bed(h, n, w, c) box(h, 0, 32, w, 10, C3(92, 62, 42), { r = 3, z = 5 }); for i = 1, n do plant(h, -w / 2 + (i - 0.5) * w / n, 30, 0.9, c and c[(i - 1) % #c + 1]) end end
local function lamp(h, x, y) seg(h, x, 34, x, y, 2, WOOD, { z = 5 }); glow(h, x, y, 14, C3(255, 170, 90), { z = 5, t = 0.9 }); return box(h, x, y, 9, 12, C3(255, 150, 80), { r = 4, z = 6 }) end
local function pool(h, w, c) local a = box(h, 0, 30, w, 18, c or WATER, { r = 40, z = 4 }); mk("UIStroke", a, { Color = STONE, Thickness = 3 }); return a end
local function bird(h, x, y, s, body) local b = hold(h, x, y, 30 * s, 30 * s, { z = 7 }); seg(b, 0, 14 * s, 0, 2 * s, 1.6, C3(200, 120, 70), { z = 7 }); box(b, 0, -2 * s, 16 * s, 8 * s, body, { r = 5, z = 7 }); seg(b, 6 * s, -4 * s, 10 * s, -13 * s, 2.4, body, { z = 7 }); disc(b, 11 * s, -14 * s, 2.6 * s, C3(220, 60, 50), { z = 8 }); return b end
local A = {}
A.mat = function(h) box(h, 0, 32, 64, 9, C3(190, 150, 96), { r = 4, z = 5 }); local f = figure(h, 0, 4, 0.5, C3(84, 110, 180), { z = 6 }); local m = motes(h, 10, C3(150, 210, 255), 1.6, 9); return function(T) f.Position = at(0, 4 + sin(T * 1.4) * 1.2); for _, o in ipairs(m) do local q = (T * 0.3 + o.k) % 1; o.f.Position = at(cos(o.a) * 34 * (1 - q), 8 + sin(o.a) * 22 * (1 - q)); o.f.BackgroundTransparency = 1 - q end end end
A.jar = function(h) box(h, 0, 22, 22, 26, C3(150, 100, 70), { r = 9, z = 5 }); box(h, 0, 10, 16, 5, C3(110, 74, 52), { r = 3, z = 6 }); local f = disc(h, 0, 6, 3.4, C3(110, 190, 90), { z = 7 }); return function(T) f.Position = at(0, 6 - math.max(0, sin(T * 2)) * 4) end end
A.post = function(h) seg(h, 0, 34, 0, -16, 9, WOOD, { z = 5 }); for i = 0, 3 do box(h, 0, -8 + i * 7, 13, 3, C3(210, 190, 150), { z = 6 }) end; local f, arms = figure(h, -26, 12, 0.36, C3(140, 70, 60), { stand = true, la = 110, ra = 10, z = 6 }); return function(T) local q = (T * 1.6) % 1; f.Position = at(-26 + (q < 0.2 and q * 30 or math.max(0, 6 - q * 8)), 12) end end
A.bed = function(h) bed(h, 4, 56) end
A.chest = function(h) box(h, 0, 24, 30, 20, WOOD, { r = 3, z = 5 }); box(h, 0, 17, 32, 6, C3(90, 60, 38), { r = 3, z = 6 }); box(h, 0, 23, 5, 7, GOLDC, { r = 1, z = 7 }) end
A.chime = function(h) seg(h, -18, -10, 18, -10, 3, WOOD, { z = 5 }); local t = {}; for i = 1, 4 do t[i] = box(h, -14 + i * 5.6, 4, 2.6, 20, C3(220, 210, 170), { r = 1, z = 6 }) end; return function(T) for i, b in ipairs(t) do b.Rotation = sin(T * 1.7 + i) * 7 end end end
A.bamboo = function(h) local t = {}; for i = 1, 6 do local x = -24 + i * 7; t[i] = box(h, x, -2 - (i % 3) * 6, 4, 74 + (i % 3) * 12, C3(100, 160, 80), { r = 2, z = 4 + i % 2 }); for j = 1, 3 do seg(h, x, -20 + j * 12, x + 9, -26 + j * 12, 2.4, C3(120, 186, 90), { z = 5 }) end end; return function(T) for i, b in ipairs(t) do b.Rotation = sin(T * 0.9 + i) * 2 end end end
A.well = function(h) box(h, 0, 26, 36, 18, STONE, { r = 5, z = 5 }); box(h, 0, 17, 30, 5, INKC, { r = 4, z = 6 }); seg(h, -15, 18, -15, -10, 3, WOOD, { z = 5 }); seg(h, 15, 18, 15, -10, 3, WOOD, { z = 5 }); box(h, 0, -13, 46, 7, C3(120, 60, 50), { r = 3, z = 6 }); seg(h, 0, -8, 0, 10, 1.4, C3(220, 200, 160), { z = 6 }); box(h, 0, 11, 9, 8, WOOD, { r = 2, z = 7 }) end
A.stove = function(h) box(h, 0, 25, 26, 18, C3(120, 70, 60), { r = 4, z = 5 }); box(h, 0, 28, 10, 8, C3(255, 150, 70), { r = 3, z = 6 }); box(h, 0, 11, 16, 11, INKC, { r = 6, z = 6 }); local s = {}; for i = 1, 4 do s[i] = disc(h, 0, 0, 4, Color3.new(1, 1, 1), { z = 7 }) end; return function(T) for i, d in ipairs(s) do local q = (T * 0.4 + i / 4) % 1; d.Position = at(sin(T * 2 + i) * 4, 4 - q * 34); d.BackgroundTransparency = 0.5 + q * 0.5 end end end
A.lamps = function(h) local l = {}; for i, x in ipairs({ -110, -55, 55, 110 }) do l[i] = lamp(h, x, 2) end; return function(T) for i, b in ipairs(l) do b.BackgroundTransparency = 0.1 + 0.1 * sin(T * 3 + i * 2) end end end
A.ring = function(h) local r = box(h, 0, 30, 76, 22, C3(196, 176, 130), { r = 40, z = 4 }); mk("UIStroke", r, { Color = C3(150, 60, 50), Thickness = 3 }); local a, b = figure(h, 0, 0, 0.34, C3(170, 60, 60), { stand = true, la = 60, ra = 0, z = 6 }), figure(h, 0, 0, 0.34, C3(60, 90, 170), { stand = true, la = 180, ra = 120, z = 6 }); return function(T) a.Position = at(cos(T) * 22, 10 + sin(T) * 6); b.Position = at(-cos(T) * 22, 10 - sin(T) * 6) end end
A.desk = function(h) box(h, 0, 20, 44, 5, WOOD, { r = 2, z = 6 }); seg(h, -18, 22, -18, 34, 3, WOOD, { z = 5 }); seg(h, 18, 22, 18, 34, 3, WOOD, { z = 5 }); box(h, -6, 15, 20, 5, C3(240, 232, 210), { r = 1, z = 7 }); seg(h, 14, 16, 17, 4, 2, INKC, { z = 7 }) end
A.hens = function(h) local t = {}; for i = 1, 3 do local b = hold(h, 0, 0, 20, 20, { z = 6 }); box(b, 0, 2, 13, 10, C3(240, 230, 210), { r = 6, z = 6 }); disc(b, 6, -4, 3.4, C3(240, 230, 210), { z = 6 }); disc(b, 7, -8, 1.8, C3(220, 60, 50), { z = 7 }); t[i] = b end; return function(T) for i, b in ipairs(t) do b.Position = at(sin(T * 0.5 + i * 2) * 32, 22 + math.abs(sin(T * 5 + i)) * -2 + i * 3); b.Rotation = sin(T * 4 + i) > 0.6 and 16 or 0 end end end
A.shelf = function(h) box(h, 0, 10, 36, 48, C3(96, 64, 42), { r = 3, z = 5 }); for i = 0, 2 do box(h, 0, -6 + i * 15, 32, 2, C3(60, 40, 28), { z = 6 }); for j = 0, 3 do box(h, -11 + j * 7.4, -11 + i * 15, 5, 8, Color3.fromHSV((i * 0.2 + j * 0.13) % 1, 0.4, 0.85), { r = 2, z = 6 }) end end end
A.gate = function(h) local r = ring(h, 0, 2, 30, C3(200, 196, 190), 7, { z = 5 }); box(h, 0, 36, 70, 6, STONE, { r = 2, z = 5 }) end
A.forge = function(h) box(h, -10, 20, 30, 28, C3(80, 70, 74), { r = 4, z = 5 }); local f = box(h, -10, 24, 16, 12, C3(255, 130, 50), { r = 4, z = 6 }); local g = glow(h, -10, 22, 26, C3(255, 120, 40), { z = 6, t = 0.9 }); box(h, 20, 26, 20, 6, INKC, { r = 2, z = 6 }); box(h, 20, 31, 9, 6, INKC, { z = 6 }); local sp = motes(h, 8, GOLDC, 1.5, 8); return function(T) local q = 0.9 + 0.1 * sin(T * 9); f.BackgroundTransparency = 1 - q; for _, o in ipairs(sp) do local n = (T * 0.9 + o.k) % 1; o.f.Position = at(20 + cos(o.a) * n * 20, 22 - n * 24); o.f.BackgroundTransparency = n end end end
A.stele = function(h) box(h, 0, 8, 24, 48, C3(110, 112, 122), { r = 5, z = 5 }); box(h, 0, 33, 36, 7, C3(90, 92, 100), { r = 2, z = 5 }); k.glyph(h, "祖", 0, 4, 16, GOLDC, { z = 7 }); for _, x in ipairs({ -9, 9 }) do local s = seg(h, x, 30, x, 24, 2, C3(200, 80, 60), { z = 7 }) end end
A.drum = function(h) seg(h, -12, 34, -6, 10, 3, WOOD, { z = 5 }); seg(h, 12, 34, 6, 10, 3, WOOD, { z = 5 }); local d = disc(h, 0, 4, 19, C3(170, 40, 40), { z = 6 }); disc(h, 0, 4, 14, C3(236, 220, 190), { z = 7 }); return function(T) local q = (T * 0.7) % 1; local r = 38 + (q < 0.1 and 4 or 0); d.Size = U(0, r, 0, r) end end
A.pond = function(h) pool(h, 76); for i, x in ipairs({ -22, 4, 24 }) do disc(h, x, 30 + (i % 2) * 4, 7, C3(70, 130, 80), { z = 5 }).Size = U(0, 16, 0, 7); disc(h, x, 26 + (i % 2) * 4, 4, C3(250, 170, 200), { z = 6 }) end end
A.bench = function(h) box(h, 0, 24, 50, 5, STONE, { r = 2, z = 6 }); box(h, -18, 30, 7, 10, STONE, { z = 5 }); box(h, 18, 30, 7, 10, STONE, { z = 5 }) end
A.pillars = function(h) local g = {}; for i, x in ipairs({ -150, -100, 100, 150 }) do box(h, x, 2, 11, 66, C3(90, 190, 150), { r = 4, z = 4 }); box(h, x, 35, 18, 6, C3(60, 130, 110), { r = 2, z = 4 }); g[i] = glow(h, x, -20, 20, C3(120, 255, 200), { z = 4, t = 0.93 }) end; return function(T) for i, x in ipairs(g) do local w = 36 + 8 * sin(T * 2 + i); x.Size = U(0, w, 0, w) end end end
A.beds = function(h) box(h, 0, 20, 64, 8, C3(92, 62, 42), { r = 3, z = 4 }); for i = 1, 5 do plant(h, -30 + i * 10, 18, 0.8, C3(150, 190, 90)) end; box(h, 0, 34, 80, 8, C3(92, 62, 42), { r = 3, z = 5 }); for i = 1, 6 do plant(h, -38 + i * 11, 32, 0.9, Color3.fromHSV(0.75 + i * 0.04, 0.4, 0.9)) end end
A.furnace = function(h) box(h, 0, 12, 34, 32, C3(150, 110, 60), { r = 14, z = 6 }); box(h, 0, -8, 18, 10, C3(120, 86, 46), { r = 5, z = 6 }); for _, x in ipairs({ -10, 0, 10 }) do seg(h, x, 26, x, 34, 4, C3(110, 78, 42), { z = 5 }) end; local e = box(h, 0, 14, 12, 12, C3(255, 120, 60), { r = 6, z = 7 }); local s = {}; for i = 1, 5 do s[i] = disc(h, 0, 0, 4, C3(190, 170, 230), { z = 5 }) end; return function(T) e.BackgroundTransparency = 0.2 + 0.2 * sin(T * 4); for i, d in ipairs(s) do local q = (T * 0.3 + i / 5) % 1; d.Position = at(sin(T + i * 2) * 8, -14 - q * 34); d.BackgroundTransparency = 0.4 + q * 0.6 end end end
A.cranes = function(h) local a, b = bird(h, -14, 20, 1, Color3.new(1, 1, 1)), bird(h, 16, 24, 0.9, C3(236, 236, 244)); return function(T) a.Rotation = sin(T * 0.8) * 6; b.Rotation = sin(T * 0.9 + 2) * 6 end end
A.vault = function(h) box(h, 0, 12, 44, 46, C3(90, 92, 104), { r = 4, z = 5 }); ring(h, 0, 12, 12, GOLDC, 3, { z = 7 }); disc(h, 0, 12, 4, GOLDC, { z = 7 }) end
A.bridge = function(h) local t = {}; for i = 1, 7 do t[i] = box(h, -42 + i * 11, 20 - sin(i / 8 * math.pi) * 18, 10, 5, C3(230, 232, 250), { r = 2, z = 5, rot = (4 - i) * -7 }) end; return function(T) for i, b in ipairs(t) do b.BackgroundTransparency = 0.25 + 0.25 * sin(T * 0.8 + i * 0.6) end end end
A.gong = function(h) seg(h, -18, 34, -18, -14, 3, WOOD, { z = 5 }); seg(h, 18, 34, 18, -14, 3, WOOD, { z = 5 }); seg(h, -20, -14, 20, -14, 4, WOOD, { z = 5 }); local d = disc(h, 0, 4, 14, C3(220, 170, 70), { z = 6 }); local r, s = ring(h, 0, 4, 16, GOLDC, 2, { z = 6 }); return function(T) local q = (T * 0.25) % 1; r.Size = U(0, 30 + q * 70, 0, 30 + q * 70); s.Transparency = math.min(1, 0.3 + q * 1.2); d.Rotation = sin(T * 12) * math.max(0, 6 - q * 20) end end
A.koi = function(h) pool(h, 84, C3(60, 90, 150)); local f = {}; for i = 1, 4 do f[i] = box(h, 0, 0, 10, 4, ({ C3(255, 120, 60), C3(255, 255, 255), C3(255, 210, 90), C3(160, 190, 255) })[i], { r = 2, z = 5 }) end; return function(T) for i, b in ipairs(f) do local q = T * (0.5 + i * 0.07) + i * 1.6; b.Position = at(cos(q) * 30, 30 + sin(q) * 5); b.Rotation = cos(q) > 0 and -8 or 8 end end end
A.array = function(h) local r = {}; for i = 1, 3 do local o, s = ring(h, 0, 32, 20 + i * 18, C3(120, 200, 255), 2, { z = 3 }); o.Size = U(0, (20 + i * 18) * 2, 0, (20 + i * 18) * 0.5); r[i] = s end; return function(T) for i, s in ipairs(r) do s.Transparency = 0.45 + 0.35 * sin(T * 1.6 + i) end end end
A.puppets = function(h) local a, b = shade(h, -15, 10, 0.4, C3(92, 96, 110), { stand = true, la = 90, ra = 20, z = 6 }), shade(h, 17, 12, 0.4, C3(92, 96, 110), { stand = true, la = 160, ra = 90, z = 6 }); return function(T) a.Position = at(-15 + sin(T * 3) * 2, 10); b.Position = at(17 - sin(T * 3) * 2, 12) end end
A.spring = function(h) pool(h, 60, C3(120, 210, 230)); local m = motes(h, 14, C3(220, 250, 255), 2, 7); return function(T) for _, o in ipairs(m) do local q = (T * 0.8 + o.k) % 1; o.f.Position = at(cos(o.a) * 22 * q, 24 - sin(q * math.pi) * 34 + q * 4); o.f.BackgroundTransparency = q * 0.8 end end end
A.library = function(h) box(h, 0, 4, 60, 60, C3(86, 56, 38), { r = 3, z = 5 }); for i = 0, 3 do for j = 0, 7 do box(h, -24 + j * 7, -18 + i * 15, 5, 11, Color3.fromHSV((i * 0.17 + j * 0.09) % 1, 0.45, 0.7), { z = 6 }) end end; local b = box(h, 0, -30, 12, 8, C3(240, 230, 200), { r = 1, z = 7 }); return function(T) b.Position = at(sin(T * 0.7) * 24, -32 + sin(T * 1.9) * 5); b.Rotation = sin(T) * 14 end end
A.pine = function(h) seg(h, 0, 34, -4, -6, 8, C3(90, 62, 46), { z = 5 }); seg(h, -4, 0, 18, -18, 5, C3(90, 62, 46), { z = 5 }); local c = {}; for i, p in ipairs({ { -14, -18 }, { 6, -28 }, { 24, -22 }, { -4, -34 }, { 14, -10 } }) do c[i] = box(h, p[1], p[2], 36, 14, C3(50, 110, 80):Lerp(C3(90, 160, 110), i / 5), { r = 8, z = 6 }) end; return function(T) for i, b in ipairs(c) do b.Position = at(({ -14, 6, 24, -4, 14 })[i] + sin(T * 0.8 + i) * 1.4, ({ -18, -28, -22, -34, -10 })[i]) end end end
A.lions = function(h) for _, x in ipairs({ -190, 190 }) do box(h, x, 30, 30, 8, STONE, { r = 2, z = 8 }); box(h, x, 14, 22, 24, C3(170, 168, 176), { r = 8, z = 8 }); disc(h, x, 0, 11, C3(180, 178, 186), { z = 9 }); disc(h, x - 4, -2, 1.8, INKC, { z = 10 }); disc(h, x + 4, -2, 1.8, INKC, { z = 10 }) end end
A.dock = function(h) box(h, 0, 32, 70, 5, WOOD, { r = 1, z = 6 }); local b = hold(h, 0, 0, 60, 60, { z = 7 }); box(b, 0, 8, 44, 10, C3(140, 80, 50), { r = 5, z = 7 }); seg(b, 0, 4, 0, -28, 2, WOOD, { z = 7 }); box(b, 10, -14, 20, 24, C3(230, 210, 170), { r = 3, z = 7 }); return function(T) b.Position = at(sin(T * 0.4) * 16, 12 + sin(T * 1.3) * 2); b.Rotation = sin(T) * 2 end end
A.orrery = function(h) box(h, 0, 30, 24, 10, STONE, { r = 3, z = 5 }); local r = {}; for i = 1, 3 do local o = ring(h, 0, -2, 12 + i * 8, GOLDC, 1.6, { z = 6 }); r[i] = o end; disc(h, 0, -2, 6, C3(255, 230, 150), { z = 7 }); local p = {}; for i = 1, 3 do p[i] = disc(h, 0, 0, 2.6, Color3.fromHSV(i * 0.3, 0.5, 1), { z = 8 }) end; return function(T) for i = 1, 3 do local a = T * (1.2 - i * 0.25) + i; local rr = 12 + i * 8; r[i].Size = U(0, rr * 2, 0, rr * 2 * (0.45 + i * 0.12)); p[i].Position = at(cos(a) * rr, -2 + sin(a) * rr * (0.45 + i * 0.12)) end end end
A.swords = function(h) for i, p in ipairs({ { -26, 16, -8 }, { -13, 8, 5 }, { 0, 12, -3 }, { 13, 6, 8 }, { 25, 18, -6 } }) do local s = hold(h, p[1], p[2], 20, 60, { z = 5 + i % 2, rot = p[3] }); box(s, 0, 2, 4, 40, C3(200, 206, 220), { z = 6 }); box(s, 0, -18, 14, 3, GOLDC, { z = 7 }); box(s, 0, -24, 3, 10, C3(90, 50, 40), { z = 7 }) end; box(h, 0, 35, 70, 8, C3(84, 74, 66), { r = 4, z = 8 }) end
A.phoenix = function(h) seg(h, 0, 34, 0, -8, 5, WOOD, { z = 5 }); seg(h, -20, -8, 20, -8, 4, WOOD, { z = 5 }); local g = glow(h, 0, -22, 34, C3(255, 140, 60), { z = 5, t = 0.9 }); box(h, 0, -20, 16, 20, C3(240, 110, 50), { r = 8, z = 6 }); disc(h, 0, -34, 6, C3(255, 170, 80), { z = 7 }); local t = {}; for i = 1, 4 do t[i] = seg(h, 0, -14, -10 + i * 4, 12, 3, C3(255, 190, 90), { z = 5 }) end; return function(T) local w = 60 + sin(T * 2) * 8; g.Size = U(0, w, 0, w); for i, s in ipairs(t) do reseg(s, 0, -14, -14 + i * 6 + sin(T * 1.4 + i) * 4, 14, 3) end end end
A.wheels = function(h) seg(h, -32, 34, 32, 34, 3, WOOD, { z = 5 }); local t = {}; for i = 1, 4 do local b = box(h, -38 + i * 15, 16, 11, 26, C3(170, 60, 50), { r = 4, z = 6 }); t[i] = box(b, 0, 0, 3, 26, GOLDC, { z = 7 }) end; return function(T) for i, b in ipairs(t) do b.Position = U(0.5 + 0.4 * sin(T * 1.5 + i), 0, 0.5, 0) end end end
A.skybeds = function(h) local b = {}; for i = 1, 3 do local f = hold(h, 0, 0, 60, 40, { z = 5 }); box(f, 0, 8, 44, 8, C3(110, 84, 120), { r = 4, z = 5 }); for j = 1, 3 do plant(f, -22 + j * 11, 6, 0.8, Color3.fromHSV(0.5 + j * 0.1, 0.4, 1)) end; b[i] = f end; return function(T) for i, f in ipairs(b) do f.Position = at(-30 + (i - 1) * 30, -14 + i % 2 * 18 + sin(T + i * 2) * 4) end end end
A.altar = function(h) box(h, 0, 26, 54, 14, C3(70, 66, 90), { r = 3, z = 5 }); box(h, 0, 16, 36, 10, C3(90, 84, 116), { r = 3, z = 5 }); local b = {}; for i = 1, 4 do b[i] = seg(h, 0, 0, 1, 1, 3, C3(200, 190, 255), { z = 7 }) end; local last = -1; return function(T) local n = math.floor(T * 0.9); local q = (T * 0.9) % 1; if n ~= last then last = n; local x, y = math.random(-14, 14), -40; for i, s in ipairs(b) do local tx, ty = i == 4 and 0 or math.random(-10, 10), -40 + i * 13; reseg(s, x, y, tx, ty, 3); x, y = tx, ty end end; for _, s in ipairs(b) do s.BackgroundTransparency = math.min(1, q * 3) end end end
A.banners = function(h) local t = {}; for i = 1, 6 do local x = -175 + i * 50; seg(h, x, 34, x, -34, 2.4, WOOD, { z = 4 }); t[i] = box(h, x + 8, -20, 15, 30, Color3.fromHSV(i / 6, 0.6, 0.8), { r = 2, z = 5 }) end; return function(T) for i, b in ipairs(t) do b.Rotation = sin(T * 1.6 + i) * 4 end end end
A.mist = function(h) local c = {}; for i = 1, 7 do c[i] = cloud(h, 0, 0, 1.5, C3(236, 238, 252), { z = 12, t = 0.45 }) end; return function(T) for i, x in ipairs(c) do x.Position = at(-330 + ((i * 110 + T * 12) % 720), 34 + (i % 2) * 8) end end end
A.anvil2 = function(h) box(h, 0, 4, 58, 16, C3(60, 60, 74), { r = 4, z = 5 }); box(h, 0, 20, 26, 22, C3(50, 50, 62), { r = 2, z = 5 }); box(h, 0, 33, 50, 8, C3(44, 44, 56), { r = 2, z = 5 }); local g = box(h, 0, -6, 30, 5, C3(255, 190, 90), { r = 2, z = 6 }); return function(T) g.BackgroundColor3 = C3(255, 120, 50):Lerp(C3(255, 220, 140), 0.5 + 0.5 * sin(T * 3)) end end
A.moon = function(h) local g = glow(h, 0, -60, 46, C3(220, 226, 255), { z = 4, t = 0.9 }); local d = disc(h, 0, -60, 18, C3(240, 240, 252), { z = 5 }); local c = seg(h, 0, 34, 0, -40, 1.4, C3(200, 200, 220), { z = 4 }); return function(T) local y = -60 + sin(T * 0.6) * 6; d.Position = at(0, y); g.Position = at(0, y); reseg(c, 0, 34, 0, y + 18, 1.4) end end
A.seed = function(h) local g = glow(h, 0, 14, 40, C3(140, 255, 190), { z = 5, t = 0.88 }); local s = disc(h, 0, 20, 9, C3(150, 240, 180), { z = 7 }); local r = {}; for i = 1, 5 do local a = -math.pi * i / 6; r[i] = seg(h, 0, 20, cos(a) * 30, 20 + sin(a) * 30, 3, C3(120, 220, 150), { z = 6 }) end; return function(T) local q = 0.5 + 0.5 * sin(T * 0.8); for i, x in ipairs(r) do local a = -math.pi * i / 6; reseg(x, 0, 20, cos(a) * (14 + 26 * q), 20 + sin(a) * (14 + 26 * q), 3) end; g.Size = U(0, 60 + q * 40, 0, 60 + q * 40) end end
A.clock = function(h) ring(h, 0, 2, 26, C3(220, 210, 180), 4, { z = 6 }); disc(h, 0, 2, 24, C3(26, 22, 40), { z = 5 }); local a, b = seg(h, 0, 2, 0, -14, 3, GOLDC, { z = 7 }), seg(h, 0, 2, 10, 2, 3, GOLDC, { z = 7 }); box(h, 0, 33, 20, 8, STONE, { r = 2, z = 5 }); return function(T) local q = math.floor(T * 2) % 8 < 4 and T or math.floor(T); reseg(a, 0, 2, cos(q) * 18, 2 + sin(q) * 18, 3) end end
A.ogate = function(h) local g = glow(h, 0, -30, 90, C3(200, 160, 255), { z = 2, t = 0.93 }); local r = {}; for i = 1, 3 do local o, s = ring(h, 0, -30, 50 + i * 9, C3(255, 230, 255), 3, { z = 3 }); r[i] = s end; return function(T) for i, s in ipairs(r) do s.Transparency = 0.3 + 0.3 * sin(T * 1.3 + i * 2); s.Color = Color3.fromHSV((T * 0.05 + i * 0.1) % 1, 0.35, 1) end end end
A.host = function(h) local f = {}; for i = 1, 4 do f[i] = figure(h, 0, 0, 0.3, Color3.fromHSV(0.1 + i * 0.17, 0.4, 0.9), { stand = true, la = 110, ra = 70, z = 8 }) end; return function(T) for i, x in ipairs(f) do x.Position = at(sin(T * 0.3 + i * 1.7) * 120, 10 + i * 4 + math.abs(sin(T * 2 + i)) * -2) end end end
A.stars = function(h) local m = motes(h, 40, Color3.new(1, 1, 1), 1.8, 9); return function(T) for i, o in ipairs(m) do local q = (T * 0.05 + o.k) % 1; o.f.Position = at(-340 + q * 680, 26 + sin(q * 9 + i) * 10); o.f.BackgroundColor3 = Color3.fromHSV((0.55 + (i % 7) * 0.05) % 1, 0.4, 1); o.f.BackgroundTransparency = 0.2 + 0.3 * sin(T * 2 + i) end end end
H.ART = A
-- the house, big, with everything you have built round it. returns update(T)
function H.scene(par, tier, owned, h)
	local s = P.drawHouse(par, tier, h, 35)
	local ups = {}
	for hh, list in ipairs(Life.UPS) do for _, u in ipairs(list) do
		if owned[u[1]] and A[u[6]] then
			local f = mk("Frame", s, { Name = u[1], AnchorPoint = V2(0.5, 1), Position = U(u[7] / 100, 0, (36 + u[8] * 23.5) / 60, 0), Size = U(0, 80, 0, 80), BackgroundTransparency = 1, ZIndex = 6 + math.floor(u[8] * 10) })
			local ok, up = pcall(A[u[6]], f); if not ok then warn("yard " .. u[1] .. ": " .. tostring(up)) elseif type(up) == "function" then table.insert(ups, up) end
		end
	end end
	return s, function(T) for _, f in ipairs(ups) do f(T) end end
end
function H.abode()
	local p = panels.abode
	local back = Life.migrateHouse(G); if back > 0 then P.toast("Your old rooms were sold for " .. Core.fmt(back) .. " stones", GOLD, 6) end
	local tick, T, acc = nil, 0, 0
	Run.Heartbeat:Connect(function(dt) if not panels.abode.Visible or not tick then return end; T += dt; acc += dt; if acc < 0.04 then return end; acc = 0; local ok, e = pcall(tick, T); if not ok then warn("yard: " .. tostring(e)); tick = nil end end)
	local view
	local build
	build = function()
		wipe(p)
		local a = Core.abode(G); local own = Life.yard(G); view = math.clamp(view or a.level, 1, #Core.HOUSES)
		local h = Core.HOUSES[view]
		local stage = mk("Frame", p, { BackgroundTransparency = 1, Size = U(1, 0, 0, 380) })
		local s; s, tick = H.scene(stage, view, own, 380)
		local tp = mk("Frame", s, { Size = U(1, 0, 0, 62), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 40 }); mk("UIGradient", tp, { Rotation = 90, Transparency = NumberSequence.new(0, 1) })
		text(s, h.name, 22, Color3.new(1, 1, 1), BOLD, { Position = U(0, 16, 0, 10), Size = U(0.6, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.None, ZIndex = 41, TextStrokeTransparency = 0.6 })
		text(s, view == a.level and "Your home" or view < a.level and "Where you used to live" or "Not yet built", 13, view == a.level and GOLD or C3(220, 216, 230), REG, { Position = U(0, 16, 0, 36), Size = U(0.6, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.None, ZIndex = 41, TextStrokeTransparency = 0.7 })
		local function arrow(x, t, d) button(s, t, C3(60, 54, 80), function() view = math.clamp(view + d, 1, #Core.HOUSES); build() end, { AnchorPoint = V2(1, 0), Position = U(1, x, 0, 14), Size = U(0, 34, 0, 34), ZIndex = 42, TextSize = 16 }) end
		arrow(-52, "<", -1); arrow(-12, ">", 1)
		-- what it gives
		local c = card(p, GOLD, 12); text(c, h.desc, 13, DIM)
		local now = { ("House Qi +%.0f%%"):format(Core.HOUSES[a.level].qi * 100) }
		for _, st in ipairs({ "qi", "hp", "atk", "stones", "luck", "brk", "weapon", "blood", "pill", "offline", "sect", "herbs" }) do local v = Core.abodeBonus(G, st); if v > 0 then table.insert(now, st == "herbs" and ("Herbs +" .. v .. " / 5 min") or ("%s +%.1f%%"):format(st == "qi" and "Yard Qi" or Life.STATN[st], v * 100)) end end
		text(c, table.concat(now, "     "), 13, GREEN, BOLD)
		-- the next house
		local n = Core.HOUSES[a.level + 1]
		if n then
			local ok, why = Core.canUpgradeHouse(G)
			button(c, ok and ("BUILD  " .. n.name .. "     " .. Core.fmt(n.cost)) or (n.name .. "     " .. why), ok and GOLD or GREY, function()
				local done, r = Core.upgradeHouse(G); if done then view = nil; ctx.addLog("Your house is now a " .. r.name .. "."); changed(); PA.play({ "abode1", "abode2", "abode3" }, "A new home: " .. r.name, "Raised beam by beam, and yours.", function() P.toast("A new home: " .. r.name, GOLD, 5); build() end) else P.toast(r, RED) end
			end, { Size = U(1, 0, 0, 40), TextSize = 14 })
		end
		-- the upgrades of the house being looked at; they stay when you move
		local done = 0; for _, u in ipairs(Life.UPS[view]) do if own[u[1]] then done += 1 end end
		text(p, "Yard of the " .. h.name .. "     " .. done .. " / 5", 15, INK, BOLD)
		for j, u in ipairs(Life.UPS[view]) do
			local got = own[u[1]]
			local kk = card(p, got and C3(90, 140, 100) or nil, 10); local r = row(kk, 44)
			text(r, u[2], 14, INK, BOLD, { Size = U(1, -170, 0, 20), AutomaticSize = Enum.AutomaticSize.None })
			text(r, u[3], 12, DIM, REG, { Position = U(0, 0, 0, 22), Size = U(1, -170, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
			text(r, Life.upText(u), 13, GREEN, BOLD, { Position = U(0, 0, 0, 0), Size = U(1, -170, 0, 20), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
			local ok, why, cost = Life.canUp(G, u[1])
			button(r, got and "Built" or ok and Core.fmt(cost) or why, ok and GOLD or GREY, function() local y, w = Life.buyUp(G, u[1]); if y then P.count("stones"); P.toast(u[2], GREEN); ctx.addLog("Built: " .. u[2]); changed(); build() else P.toast(w, RED) end end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 150, 0, 34) })
		end
	end
	P.rebuild.abode = function() build() end; build()
	panels.abode:GetPropertyChangedSignal("Visible"):Connect(function() if panels.abode.Visible and view ~= Core.abode(G).level then view = nil; build() end end)
end

-- ═════════════════════════════════ REALMS
local ALL = { "Mortal", "Mortal", "Mortal", "Mortal", "Spirit", "Spirit", "Spirit", "Spirit", "Spirit", "Immortal", "Immortal", "Immortal", "Immortal", "Immortal", "Sovereign", "Sovereign", "Sovereign", "Sovereign", "Divine", "Divine", "Divine", "Divine", "Divine", "Divine", "Origin", "Origin", "Origin", "Origin", "Origin", "Origin", "Origin" }
function H.realms()
	local p = panels.realms
	local build
	build = function()
		wipe(p); title(p, "Realms", "Ten stages to a realm. A stage is a step; a realm is a leap, and a tribulation stands in the door.")
		local m, s = G.majorRealm or 0, G.minorRealm or 0
		local now
		for r = 0, 30 do
			local name = (ctx.MAJOR_REALMS[r + 1] or {}).name or "?"
			local tot = 0; for i = 0, Core.STAGES - 1 do tot += Core.qiNeed(r, i) end
			local known = r <= math.max(m, G.bestRealm or 0) + 1
			local state = r == m and ("Stage " .. (s + 1) .. " of 10") or r < m and "Passed" or (r == m + 1 and "Next" or "")
			local c = fold(p, ("%d   %s     %s     %s"):format(r + 1, name, ALL[r + 1], state), function(b)
				if not known then text(b, "You cannot see that far yet.", 12, DIM) return end
				text(b, Art.LINE[r] or "", 13, C3(200, 196, 214))
				text(b, ("Vitality x%s     Attack x%s     (first stage, before your own bonuses)"):format(Core.fmt(Core.hpBase(r, 0) / 50), Core.fmt(Core.atkBase(r, 0) / 5)), 12, GREEN, BOLD)
				text(b, r > 0 and ("The leap into it: vitality x%.2f, attack x%.2f. Each stage: x1.04 and x1.06"):format(Core.hpBase(r, 0) / Core.hpBase(r - 1, 9), Core.atkBase(r, 0) / Core.atkBase(r - 1, 9)) or "Each stage: vitality x1.04, attack x1.06", 12, DIM)
				text(b, ("Qi: %s in all, from %s to %s a stage     about %d presses a stage at your multiplier"):format(Core.fmt(tot), Core.fmt(Core.qiNeed(r, 0)), Core.fmt(Core.qiNeed(r, 9)), math.max(1, (function() local o = G.majorRealm; G.majorRealm = r; local n = math.ceil(Core.presses(G, G.qiMultiplier or 1)); G.majorRealm = o; return n end)())), 12, DIM)
				if r < 30 then local old = G.majorRealm; G.majorRealm = r; local ch = Core.breakChance(G); G.majorRealm = old; text(b, ("To leave it: fill stage X, then pass the tribulation (%.0f%% for you). Failing costs %s of the Qi."):format(ch * 100, G.flags and G.flags.hard and "half" or "a quarter"), 12, GOLD) end
				if r == m then
					local g = mk("Frame", b, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIGridLayout", g, { CellSize = U(0.2, -6, 0, 40), CellPadding = U(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
					for i = 0, 9 do local q = round(mk("Frame", g, { BackgroundColor3 = i < s and C3(40, 70, 50) or i == s and C3(90, 72, 30) or C3(28, 25, 38), BorderSizePixel = 0, LayoutOrder = i }), 7); text(q, ctx.MINOR_STAGES[i + 1], 12, i == s and GOLD or INK, BOLD, { Position = U(0, 8, 0, 4), Size = U(1, -16, 0, 16), AutomaticSize = Enum.AutomaticSize.None }); text(q, Core.fmt(Core.qiNeed(r, i)) .. " Qi", 11, DIM, REG, { Position = U(0, 8, 0, 20), Size = U(1, -16, 0, 16), AutomaticSize = Enum.AutomaticSize.None }) end
				end
			end, r == m)
			if r == m then now = c; line(c, GOLD, 1.5) elseif r > m + 1 then for _, d in ipairs(c:GetDescendants()) do if d:IsA("TextLabel") then d.TextColor3 = C3(110, 104, 130) end end end
		end
		task.defer(function() task.wait(); if now and now.Parent then p.CanvasPosition = V2(0, math.max(0, now.AbsolutePosition.Y - p.AbsolutePosition.Y + p.CanvasPosition.Y - 80)) end end)
	end
	P.rebuild.realms = build
	p:GetPropertyChangedSignal("Visible"):Connect(function() if p.Visible then build() end end)
end

-- ═════════════════════════════════ BODY: training, and what the body has become
local ST = { { "strength", "Strength", 200, "+0.5 base Qi" }, { "agility", "Agility", 250, "-0.1 s between presses" }, { "endurance", "Endurance", 350, "+2% vitality" }, { "perception", "Perception", 400, "+0.14% attack" }, { "spiritRes", "Spirit resistance", 500, "+1% Qi" }, { "qiAffinity", "Qi affinity", 600, "+1.2% Qi" } }
function H.body()
	local p = panels.body
	local build
	local function cost(base, lv, n) local t = 0; for i = 0, n - 1 do t += math.floor(base * 1.6 ^ (lv - 1 + i)) end return t end
	build = function()
		wipe(p); title(p, "Body", "Train it, and let what you live through change what it is.")
		G.body = G.body or {}
		local c = card(p, nil, 12); text(c, "Training", 15, INK, BOLD)
		for _, s in ipairs(ST) do
			local lv = G.body[s[1]] or 1
			local r = row(c, 34)
			text(r, s[2] .. "   " .. lv, 13, INK, BOLD, { Size = U(0.4, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center })
			text(r, s[4], 12, DIM, REG, { Position = U(0.32, 0, 0, 0), Size = U(0.3, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center })
			local function buy(n) local ct = cost(s[3], lv, n); if (G.spiritStones or 0) < ct then P.toast("Need " .. Core.fmt(ct) .. " stones", RED) return end; G.spiritStones -= ct; G.body[s[1]] = lv + n; P.count("stones"); changed(); build() end
			for i, n in ipairs({ 1, 5 }) do local ct = cost(s[3], lv, n); local ok = (G.spiritStones or 0) >= ct; button(r, "+" .. n .. "   " .. Core.fmt(ct), ok and GOLD or GREY, function() buy(n) end, { AnchorPoint = V2(1, 0.5), Position = U(1, i == 1 and -128 or 0, 0.5, 0), Size = U(0, 120, 0, 30), TextSize = 12 }) end
		end
		local new = Life.conCheck(G); for _, x in ipairs(new) do P.toast("Constitution: " .. x[2], rc(x[3]), 6) end; if #new > 0 then task.defer(changed) end
		local d = Life.conData(G); local slots = Life.conSlots(G)
		local n = 0; for _ in pairs(d.own) do n += 1 end
		text(p, ("Constitutions     %d of %d"):format(n, #Life.CON), 15, INK, BOLD)
		text(p, "Your body changes through what happens to you in the story. You cannot choose one: every constitution you have works at once. Tempering deepens one by 15% a level.", 12, DIM)
		for pass = 1, 2 do for _, x in ipairs(Life.CON) do
			local lv = d.own[x[1]]
			if (pass == 1) == (lv ~= nil) then
				local on = table.find(d.on, x[1])
				local kk = card(p, lv and rc(x[3]) or nil, 10)
				if lv then
					local r = row(kk, 40)
					text(r, x[4] .. "   " .. x[2] .. (lv > 1 and ("   +" .. (lv - 1)) or ""), 15, rc(x[3]), BOLD, { Size = U(1, -270, 0, 20), AutomaticSize = Enum.AutomaticSize.None })
					text(r, x[5], 12, DIM, REG, { Position = U(0, 0, 0, 21), Size = U(1, -270, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
					text(r, "ACTIVE", 13, GREEN, BOLD, { AnchorPoint = V2(1, 0.5), Position = U(1, -134, 0.5, 0), Size = U(0, 120, 0, 34), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center })          -- v26: nothing to choose
					local ct, hb = Life.temperCost(G, x[1])
					button(r, lv >= 9 and "Perfect" or ("Temper  " .. Core.fmt(ct)), lv < 9 and GOLD or GREY, function() local ok, why = Life.temper(G, x[1]); if ok then P.toast(x[2] .. " +" .. (d.own[x[1]] - 1), GREEN); changed(); build() else P.toast("Need " .. why, RED) end end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 124, 0, 34), TextSize = 12 })
					text(kk, Life.conText(x, lv) .. (lv < 9 and ("          temper: " .. hb .. " Spirit Herb") or ""), 12, GREEN, BOLD)
				else text(kk, "???   " .. x[3], 14, C3(120, 114, 138), BOLD); text(kk, "Found in the story.", 12, DIM) end
			end
		end end
	end
	P.rebuild.body = build
	p:GetPropertyChangedSignal("Visible"):Connect(function() if p.Visible then build() end end)
	task.spawn(function() while true do task.wait(6); if Shared.loaded and G._gameHasStarted then local new = Life.conCheck(G); for _, x in ipairs(new) do P.toast("Your body has changed: " .. x[2], rc(x[3]), 6); ctx.addLog("Constitution: " .. x[2]) end; if #new > 0 then changed(); if p.Visible then build() end end end end end)
end

-- ═════════════════════════════════ HYBRID
function H.hybrid()
	local p = panels.hybrid
	local PC = { beast = C3(230, 150, 70), demon = C3(225, 70, 90), human = C3(100, 170, 255), architect = C3(70, 210, 190), weaver = C3(180, 110, 250) }
	local build
	build = function()
		wipe(p); title(p, "Hybrid", "Paths from earlier lives do not leave. Fuse any two or more of them: there are twenty-six ways.")
		PA.banner(p, "hybrid", 150)          -- v27
		text(p, "How it works: every path you walked in an earlier life stays in your soul. Light two or more below and they braid into one hybrid path with its own name and bonus. Feed each path spirit stones to raise harmony, and keep them in balance: a lopsided hybrid barely grows. Becoming a different hybrid halves your harmony.", 12, DIM)
		local w = Life.walked(G); local has = {}; for _, x in ipairs(w) do has[x] = true end
		local c = card(p, nil, 12); local r = row(c, 38)
		for i, x in ipairs({ "human", "beast", "demon", "architect", "weaver" }) do
			local b = round(mk("TextLabel", r, { Size = U(0.2, -6, 1, 0), Position = U((i - 1) / 5, 0, 0, 0), BackgroundColor3 = has[x] and PC[x]:Lerp(Color3.new(), 0.6) or C3(26, 24, 36), Text = Life.pathName(x) .. (G.path == x and "\n(this life)" or ""), Font = BOLD, TextSize = 12, TextColor3 = has[x] and INK or C3(100, 94, 118) }), 8); if has[x] then line(b, PC[x], 1.2) end
		end
		local h = Life.HYBRIDS[G.hybridPath or ""]
		if h then
			local d = Life.hyData(G); local lv = G.hybridLevel or 0
			local q = card(p, GOLD, 14); text(q, h.icon .. "   " .. h.name, 20, GOLD, BOLD); text(q, h.line, 13, DIM)
			text(q, ("Harmony %d / 30     Qi x%.2f"):format(lv, Life.hyQi(G)), 14, GREEN, BOLD); text(q, "Each harmony:   " .. Life.hyText(G, h), 12, GREEN)
			bar(q, GOLD, 8).Size = U(lv / 30, 0, 1, 0)
			local hi = 1; for _, x in ipairs(h.paths) do hi = math.max(hi, d[x]) end
			local low = math.huge; for _, x in ipairs(h.paths) do low = math.min(low, d[x]) end
			local ct = Life.hyCost(G); local ok = (G.spiritStones or 0) >= ct
			for _, x in ipairs(h.paths) do
				local rr = row(q, 34); text(rr, Life.pathName(x) .. "   " .. d[x], 13, PC[x], BOLD, { Size = U(0, 130, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center })
				local bb = mk("Frame", rr, { BackgroundTransparency = 1, Position = U(0, 136, 0.5, -4), Size = U(1, -300, 0, 8) }); bar(bb, PC[x], 8).Size = U(d[x] / hi, 0, 1, 0)
				button(rr, "Feed  " .. Core.fmt(ct), ok and (d[x] == low and GOLD or C3(110, 100, 130)) or GREY, function() if (G.spiritStones or 0) < ct then P.toast("Need " .. Core.fmt(ct) .. " stones", RED) return end; G.spiritStones -= ct; if Life.feed(G, x) then P.toast("Harmony " .. G.hybridLevel, GOLD) end; changed(); build() end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 150, 0, 30), TextSize = 12 })
			end
			text(q, hi - low <= 1 and "In balance. Harmony grows at full speed." or "Out of balance. Feed the weakest path: a lopsided hybrid barely grows.", 12, hi - low <= 1 and GREEN or C3(255, 170, 90))
			for i, nm in ipairs(h.nodes) do local need = ({ 3, 9, 18 })[i]; text(q, ("%s     harmony %d     Qi +8%%"):format(nm, need), 13, lv >= need and GREEN or DIM, BOLD) end
		end
		local opt = Life.options(G)
		local av = {}; for _, x in ipairs(opt) do av[x.key] = true end
		text(p, #opt > 0 and (h and "Become something else (harmony starts again at half)" or "You can become") or "Reincarnate onto a second path to open the first fusions.", 14, INK, BOLD)
		for _, x in ipairs(opt) do if x.key ~= G.hybridPath then
			local q = card(p, C3(110, 100, 150), 10); local rr = row(q, 40)
			text(rr, x.icon .. "   " .. x.name, 15, INK, BOLD, { Size = U(1, -150, 0, 20), AutomaticSize = Enum.AutomaticSize.None }); text(rr, x.line, 12, DIM, REG, { Position = U(0, 0, 0, 21), Size = U(1, -150, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
			button(rr, h and "Change" or "Fuse", GOLD, function()
				local was = Life.HYBRIDS[G.hybridPath or ""]; local grow = was and #x.paths > #was.paths
				if was and not grow then G.hybridLevel = math.floor((G.hybridLevel or 0) / 2) end
				local oldd = G.hybridData; G.hybridPath = x.key; G.hybridPathData = nil; G.hybridData = {}
				if grow and type(oldd) == "table" then for _, pp in ipairs(x.paths) do G.hybridData[pp] = oldd[pp] or 0 end elseif not was then G.hybridLevel = G.hybridLevel or 0 end
				P.toast("You are now " .. x.name, GOLD, 5); ctx.addLog("Hybrid: " .. x.name); changed(); build()
			end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 130, 0, 34) })
			local ns = {}; for _, pp in ipairs(x.paths) do table.insert(ns, Life.pathName(pp)) end; text(q, table.concat(ns, " + ") .. "          each harmony:   " .. Life.hyText(G, x), 12, GREEN)
		end end
		fold(p, "All twenty-six", function(b)
			local l = {}; for _, x in pairs(Life.HYBRIDS) do table.insert(l, x) end; table.sort(l, function(a, z) if #a.paths ~= #z.paths then return #a.paths < #z.paths end return a.name < z.name end)
			for _, x in ipairs(l) do local ns = {}; for _, pp in ipairs(x.paths) do table.insert(ns, Life.pathName(pp)) end; text(b, x.icon .. "  " .. x.name .. "     " .. table.concat(ns, " + "), 13, x.key == G.hybridPath and GREEN or av[x.key] and INK or DIM, BOLD) end
		end)
	end
	P.rebuild.hybrid = build; build()
end

-- ═════════════════════════════════ STORE
-- v22: the pass list lives in XianPasses; the server says what you own (XianPassServer -> XianPassOwned)
local PASSES = require(game:GetService("ReplicatedStorage"):WaitForChild("XianPasses"))
local function rgb(t) return t and C3(t[1], t[2], t[3]) or C3(170, 160, 200) end
function H.store()
	local p = panels.store
	local MPS, lp = game:GetService("MarketplaceService"), game:GetService("Players").LocalPlayer
	local price = {}
	local build
	build = function()
		wipe(p); title(p, "Store", "Nothing here is needed to finish the story. Passes make it more comfortable; donations support the game.")
		local ttl = PASSES.titleOf(G.gamepasses)
		if ttl then text(p, "Your title: " .. ttl .. ". Thank you for supporting Peak Martial.", 13, GOLD, BOLD) end
		text(p, "Quality of life", 15, INK, BOLD)
		for _, g in ipairs(PASSES.LIST) do
			local own = G.gamepasses and G.gamepasses[g.key]
			if g.kind == "qol" or (g.kind == "retired" and own) then
				local col = g.kind == "retired" and C3(150, 140, 170) or rgb(g.col)
				local c = card(p, col, 12); local r = row(c, 40)
				text(r, g.name .. (g.kind == "retired" and "   (no longer sold, still yours)" or ""), 15, col, BOLD, { Size = U(1, -160, 0, 20), AutomaticSize = Enum.AutomaticSize.None }); text(r, g.desc, 12, DIM, REG, { Position = U(0, 0, 0, 21), Size = U(1, -160, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
				local left = math.max(0, math.ceil((G._qiSurgeEnd or 0) - tick()))
				local lbl = own and (g.key == "qiSurge" and (left > 0 and (left .. " s left") or G._qiSurgeUsed and "Used" or "Activate") or "Owned") or (g.id == 0 and "Soon" or price[g.id] and (price[g.id] .. " R$") or "Buy")
				button(r, lbl, own and GREEN or col, function()
					if not own then if g.id ~= 0 then pcall(function() MPS:PromptGamePassPurchase(lp, g.id) end) end return end
					if g.key == "qiSurge" and not G._qiSurgeUsed then G._qiSurgeUsed = true; G._qiSurgeEnd = tick() + 900; G._qiSurgeActive = true; pcall(ctx.recalcMult); P.toast("Qi Surge: x5 for 15 minutes", GOLD); build() end
				end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 140, 0, 34) })
			end
		end
		text(p, "Donations", 15, INK, BOLD); text(p, "Voluntary. They buy no advantage: you get a title and a place on the donor board.", 12, DIM)
		local g = mk("Frame", p, { BackgroundTransparency = 1, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }); mk("UIGridLayout", g, { CellSize = U(0.2, -7, 0, 62), CellPadding = U(0, 8, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
		for i, d in ipairs(PASSES.LIST) do if d.kind == "donate" then
			local own = G.gamepasses and G.gamepasses[d.key]
			local b = button(g, d.name .. "\n" .. (own and "Thank you!" or ((price[d.id] or d.amount) .. " R$")) .. "\n" .. d.title, own and C3(70, 120, 80) or C3(120, 104, 70), function()
				if not own and d.id ~= 0 then pcall(function() MPS:PromptGamePassPurchase(lp, d.id) end) end
			end, { TextSize = 11 }); b.LayoutOrder = i
		end end
	end
	P.rebuild.store = build; build()
	task.spawn(function() for _, g in ipairs(PASSES.LIST) do if g.id ~= 0 then local ok, i = pcall(function() return MPS:GetProductInfo(g.id, Enum.InfoType.GamePass) end); if ok and i then price[g.id] = i.PriceInRobux end end end; build() end)
	do          -- v22: ownership comes from the server, and is merged in again once the save has loaded
		local re = game:GetService("ReplicatedStorage"):WaitForChild("XianRemotes"):WaitForChild("XianPassOwned", 30)
		local last = {}
		local function apply(set) if type(set) == "table" then last = set end; G.gamepasses = type(G.gamepasses) == "table" and G.gamepasses or {}; for k, v in pairs(last) do if v then G.gamepasses[k] = true end end; pcall(ctx.recalcMult); if P.rebuild.store then pcall(P.rebuild.store) end end
		if re then
			re.OnClientEvent:Connect(apply)
			task.spawn(function() local t0 = os.clock(); while not Shared.loaded and os.clock() - t0 < 60 do task.wait(0.5) end; apply(); re:FireServer() end)
		end
	end
	task.spawn(function() while true do task.wait(1); if G._qiSurgeActive and tick() > (G._qiSurgeEnd or 0) then G._qiSurgeActive = false; pcall(ctx.recalcMult); P.toast("Qi Surge has ended", GREY) end; if p.Visible and G._qiSurgeActive then build() end end end)
end

-- ═════════════════════════════════ the line under the button
function H.voice()
	local p = panels.cultivate
	local btn; for _, c in ipairs(p:GetChildren()) do if c:IsA("TextButton") and c.Text == "CULTIVATE" then btn = c end end
	for _, c in ipairs(p:GetChildren()) do if c:IsA("TextLabel") and c ~= btn then c.Visible = false; c:GetPropertyChangedSignal("Visible"):Connect(function() if c.Visible then c.Visible = false end end) end end
	for _, c in ipairs(p:GetChildren()) do if c:IsA("Frame") and not c.ClipsDescendants then c.Visible = false end end          -- the old number rows: the sidebar says it
	local f = mk("Frame", p, { Name = "XVoice", BackgroundTransparency = 1, Size = U(1, 0, 0, 58), LayoutOrder = btn and btn.LayoutOrder or 0 })
	local gain = text(f, "", 16, GOLD, BOLD, { Size = U(1, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center })
	local say = text(f, "Sit. Breathe. Begin.", 15, C3(206, 200, 222), Enum.Font.GothamMedium, { Position = U(0, 0, 0, 26), Size = U(1, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center })
	local ar = card(p, C3(90, 84, 60), 8); ar.LayoutOrder = f.LayoutOrder + 1
	local r = row(ar, 30); text(r, "Auto-cultivate", 13, GOLD, BOLD, { Size = U(0.6, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center })
	local ab; local function at() local has = G.gamepasses and G.gamepasses.autoCultivate; ab.Text = not has and "Gamepass" or G.autoCultivate and "ON" or "OFF"; ab.TextColor3 = has and G.autoCultivate and GREEN or INK end
	ab = button(r, "", GREY, function() if G.gamepasses and G.gamepasses.autoCultivate then G.autoCultivate = not G.autoCultivate; at() else ctx.switchTab("store") end end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 110, 0, 28) })
	at(); task.spawn(function() while ab.Parent do task.wait(2); at() end end)
	do          -- part 54: the Auto Breakthrough pass
		local br = card(p, C3(78, 70, 104), 8); br.LayoutOrder = f.LayoutOrder + 2
		local r2 = row(br, 30); text(r2, "Auto-breakthrough", 13, C3(190, 170, 255), BOLD, { Size = U(0.6, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center })
		local bb; local function bt() local has = G.gamepasses and G.gamepasses.autoBreak; local on = has and not (G.flags and G.flags.autoBreakOff); bb.Text = not has and "Gamepass" or on and "ON" or "OFF"; bb.TextColor3 = on and GREEN or INK end
		bb = button(r2, "", GREY, function() if G.gamepasses and G.gamepasses.autoBreak then G.flags = G.flags or {}; G.flags.autoBreakOff = not G.flags.autoBreakOff or nil; bt() else ctx.switchTab("store") end end, { AnchorPoint = V2(1, 0.5), Position = U(1, 0, 0.5, 0), Size = U(0, 110, 0, 28) })
		bt(); task.spawn(function() while bb.Parent do task.wait(2); bt() end end)
	end
	local n = 0
	Shared.onPress = function(g)
		n += 1; local my = n
		gain.Text = "+" .. Core.fmt(g) .. " Qi"; gain.TextTransparency = 0; gain.Position = U(0, 0, 0, 4); Tween:Create(gain, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Position = U(0, 0, 0, 0) }):Play()
		say.Text = Voice.next(G.majorRealm or 0); say.TextTransparency = 0.8; Tween:Create(say, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
		task.delay(1.2, function() if my == n then Tween:Create(gain, TweenInfo.new(0.6), { TextTransparency = 1 }):Play() end end)
	end
end
function H.build(c, sh)
	ctx, G, panels, Shared = c, c.G, c.tabPanels, sh
	for _, n in ipairs({ "abode", "realms", "body", "hybrid", "store", "voice" }) do local ok, e = pcall(H[n]); if not ok then warn("XianHome " .. n .. ": " .. tostring(e)) end end
end
return H
