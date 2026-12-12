-- XianChat v15: global chat. Every message is filtered by Roblox on the server before anyone sees it (XianServer2), and shared
-- between servers. This is only the window.
local RS, Players, UIS = game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("UserInputService")
local P = require(RS:WaitForChild("XianPanels"))
local K = P.kit
local mk, text, button, round, line = K.mk, K.text, K.button, K.round, K.line
local V2, U, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local BOLD, REG = Enum.Font.GothamBold, Enum.Font.Gotham
local GOLD, DIM, INK = C3(255, 205, 90), C3(150, 142, 170), C3(232, 226, 242)
local C = {}
function C.build(ctx, top)
	local ev = RS:WaitForChild("XianChatEv", 15); if not ev then return end
	local gui = ctx.gui
	local me = Players.LocalPlayer
	local btn = button(top, "Chat", C3(80, 74, 110), nil, { AnchorPoint = V2(1, 0), Position = U(1, -104, 0, 12), Size = U(0, 74, 0, 30), ZIndex = 60, TextSize = 13 })
	local dot = round(mk("Frame", btn, { AnchorPoint = V2(0.5, 0.5), Position = U(1, -2, 0, 2), Size = U(0, 9, 0, 9), BackgroundColor3 = C3(235, 80, 80), BorderSizePixel = 0, ZIndex = 61, Visible = false }), 9)
	local f = round(mk("Frame", gui, { Name = "XChat", AnchorPoint = V2(1, 1), Position = U(1, -14, 1, -50), Size = U(0, 360, 0, 380), BackgroundColor3 = C3(14, 13, 20), BorderSizePixel = 0, Visible = false, ZIndex = 150, Active = true }), 12); line(f, C3(70, 64, 96), 1)
	mk("UISizeConstraint", f, { MaxSize = V2(420, 440) })
	text(f, "Global chat", 15, INK, BOLD, { Position = U(0, 14, 0, 10), Size = U(1, -60, 0, 20), AutomaticSize = Enum.AutomaticSize.None, ZIndex = 151 })
	button(f, "x", C3(80, 74, 100), function() f.Visible = false end, { AnchorPoint = V2(1, 0), Position = U(1, -10, 0, 8), Size = U(0, 26, 0, 26), ZIndex = 152 })
	local s = mk("ScrollingFrame", f, { Position = U(0, 12, 0, 40), Size = U(1, -24, 1, -92), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = U(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 151 })
	local lay = mk("UIListLayout", s, { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
	local tb = round(mk("TextBox", f, { AnchorPoint = V2(0, 1), Position = U(0, 12, 1, -10), Size = U(1, -92, 0, 34), BackgroundColor3 = C3(26, 24, 36), BorderSizePixel = 0, Font = REG, TextSize = 14, TextColor3 = INK, PlaceholderText = "Say something", PlaceholderColor3 = DIM, Text = "", TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ZIndex = 152, MaxVisibleGraphemes = 200 }), 8); mk("UIPadding", tb, { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
	local n = 0
	local function add(m, quiet)
		n += 1
		local mine = m.name == me.Name
		local l = text(s, "", 13, INK, REG, { RichText = true, LayoutOrder = n, ZIndex = 152 })
		local function esc(t) return (tostring(t):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
		l.Text = m.sys and ('<font color="#968eaa">' .. esc(m.text) .. "</font>") or ('<font color="#968eaa">[' .. esc(m.realm or "Mortal Shell") .. ']</font> <b><font color="' .. (mine and "#ffcd5a" or "#8cc8ff") .. '">' .. esc(m.name) .. "</font></b>  " .. esc(m.text))
		local kids = {}; for _, c in ipairs(s:GetChildren()) do if c:IsA("TextLabel") then table.insert(kids, c) end end
		if #kids > 80 then table.sort(kids, function(a, b) return a.LayoutOrder < b.LayoutOrder end); kids[1]:Destroy() end
		task.defer(function() s.CanvasPosition = V2(0, math.max(0, s.AbsoluteCanvasSize.Y)) end)
		if not f.Visible and not quiet then dot.Visible = true end
	end
	ev.OnClientEvent:Connect(function(m) if type(m) == "table" then if m[1] then for _, x in ipairs(m) do add(x, true) end else add(m) end end end)
	local last = 0
	local function send()
		local t = tb.Text:gsub("^%s+", ""):gsub("%s+$", ""); if t == "" then return end
		if os.clock() - last < 2 then add({ sys = true, text = "A little slower." }) return end
		last = os.clock(); tb.Text = ""
		ev:FireServer(t:sub(1, 200), (ctx.MAJOR_REALMS[(ctx.G.majorRealm or 0) + 1] or {}).name)
	end
	tb.FocusLost:Connect(function(enter) if enter then send() end end)
	button(f, "Send", GOLD, send, { AnchorPoint = V2(1, 1), Position = U(1, -12, 1, -10), Size = U(0, 70, 0, 34), ZIndex = 152 })
	btn.MouseButton1Click:Connect(function() f.Visible = not f.Visible; if f.Visible then dot.Visible = false end end)
	UIS.InputBegan:Connect(function(i, gp) if not gp and i.KeyCode == Enum.KeyCode.Return and f.Visible and not UIS:GetFocusedTextBox() then tb:CaptureFocus() end end)
	ev:FireServer("@hello")
	add({ sys = true, text = "Be kind. Messages reach every server and are filtered." }, true)
end
return C
