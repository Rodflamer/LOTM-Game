-- XianLayout (v25, 2026-12-17): the Journey tab's layout, set by the player.
--   * a drag bar between the story column and the rest (double-click / double-tap resets it)
--   * text size for the three columns (A- / A+)
--   * an empty loop column shrinks to a thin strip, so the story and the choices get the room
-- Saved in G.world.ui = { split = 0..1, text = 0.85..1.5 }. Called at the end of XianStoryX.render.
local UIS = game:GetService("UserInputService")
local L = {}
local U, V2, C3 = UDim2.new, Vector2.new, Color3.fromRGB
local MIN, MAX, DEF = 0.24, 0.72, 0.38
local TMIN, TMAX = 0.85, 1.5
local GAP = 0.006

local function ui(G) G.world = G.world or {}; G.world.ui = G.world.ui or {}; return G.world.ui end
local function mk(cls, par, p) local i = Instance.new(cls); for k, v in pairs(p or {}) do i[k] = v end; i.Parent = par; return i end

-- widths of the three columns, as fractions of the row
local function widths(split, loopsEmpty)
	local rest = 1 - split
	local wl = loopsEmpty and 0 or rest / 2          -- part 36: no loops = no middle column
	return split, wl, rest - wl
end

local function place(S, G)
	local u = ui(G)
	local a, b, c = widths(u.split or DEF, S._loopsEmpty)
	S.instCol.Position = U(GAP / 2, 0, 0, 0); S.instCol.Size = U(a - GAP, 0, 1, 0)
	S.loopCol.Position = U(a + GAP / 2, 0, 0, 0); S.loopCol.Size = U(math.max(0, b - GAP), 0, 1, 0); S.loopCol.Visible = b > 0.01
	S.choiceCol.Position = U(a + b + GAP / 2, 0, 0, 0); S.choiceCol.Size = U(c - GAP, 0, 1, 0)
	local h = S.instCol.Parent and S.instCol.Parent:FindFirstChild("SplitHandle")
	if h then h.Position = U(a, 0, 0, 0) end
end

-- text size: every label and button in the columns, scaled from the size it was drawn at
local function scaleText(S, G)
	local k = ui(G).text or 1.15          -- v26: larger by default
	for _, col in ipairs({ S.instCol, S.loopCol, S.choiceCol }) do
		for _, d in ipairs(col:GetDescendants()) do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and not d:GetAttribute("noScale") then
				local b = d:GetAttribute("b0"); if not b then b = d.TextSize; d:SetAttribute("b0", b) end
				d.TextSize = math.floor(b * k + 0.5)
			end
		end
	end
end

local function handle(S, G, save)
	local row = S.instCol.Parent
	if not row or row:FindFirstChild("SplitHandle") then return end
	local h = mk("TextButton", row, { Name = "SplitHandle", AnchorPoint = V2(0.5, 0), Size = U(0, 14, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 20 })
	local line = mk("Frame", h, { AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0, 6), Size = U(0, 2, 1, -12), BackgroundColor3 = C3(120, 104, 160), BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 20 })
	local grip = mk("Frame", h, { AnchorPoint = V2(0.5, 0), Position = U(0.5, 0, 0, 40), Size = U(0, 8, 0, 46), BackgroundColor3 = C3(150, 132, 196), BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 21 })
	mk("UICorner", grip, { CornerRadius = UDim.new(0, 4) })
	for i = -1, 1 do mk("Frame", grip, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, i * 8), Size = U(0, 4, 0, 2), BackgroundColor3 = C3(30, 24, 46), BorderSizePixel = 0, ZIndex = 22 }) end
	local dragging, last = nil, 0
	local function hot(on) line.BackgroundTransparency = on and 0.1 or 0.6; grip.BackgroundTransparency = on and 0 or 0.25 end
	h.MouseEnter:Connect(function() hot(true) end)
	h.MouseLeave:Connect(function() if not dragging then hot(false) end end)
	h.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if os.clock() - last < 0.35 then ui(G).split = DEF; place(S, G); save(); last = 0; return end          -- double-click: back to normal
			last = os.clock(); dragging = i; hot(true)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not dragging or not row.Parent then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i == dragging or i.UserInputType == Enum.UserInputType.Touch then
			local w = row.AbsoluteSize.X; if w < 50 then return end
			ui(G).split = math.clamp((i.Position.X - row.AbsolutePosition.X) / w, MIN, MAX)
			place(S, G)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then dragging = nil; hot(false); save() end
	end)
end

-- the little bar at the top of the story column: text size and reset
local function bar(S, G, save)
	local f = mk("Frame", S.instCol, { Name = "LayoutBar", Size = U(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = -1000 })
	mk("UIListLayout", f, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local function b(t, w, n, fn, tip)
		local x = mk("TextButton", f, { Size = U(0, w, 0, 22), BackgroundColor3 = C3(28, 22, 44), BorderSizePixel = 0, Text = t, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C3(200, 186, 232), AutoButtonColor = true, LayoutOrder = n })
		x:SetAttribute("noScale", true); mk("UICorner", x, { CornerRadius = UDim.new(0, 5) })
		x.MouseButton1Click:Connect(fn); return x
	end
	local lab = mk("TextLabel", f, { Size = U(0, 70, 0, 22), BackgroundTransparency = 1, Text = "Text size", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C3(140, 130, 166), TextXAlignment = Enum.TextXAlignment.Right, LayoutOrder = 1 })
	lab:SetAttribute("noScale", true)
	local function text(d) local u = ui(G); u.text = math.clamp(math.floor(((u.text or 1.15) + d) * 20 + 0.5) / 20, TMIN, TMAX); scaleText(S, G); save() end
	b("A-", 30, 2, function() text(-0.1) end)
	b("A+", 30, 3, function() text(0.1) end)
	b("Reset layout", 96, 4, function() local u = ui(G); u.split, u.text = DEF, 1.15; place(S, G); scaleText(S, G); save() end)
end

function L.apply(S, G, o)
	o = o or {}
	if not (S and S.instCol and S.loopCol and S.choiceCol) then return end
	S._loopsEmpty = o.loopsEmpty
	local save = function() if S.saveG then pcall(S.saveG) end end
	handle(S, G, save)
	bar(S, G, save)
	place(S, G)
	scaleText(S, G)
end
L.place, L.scaleText = place, scaleText
return L
