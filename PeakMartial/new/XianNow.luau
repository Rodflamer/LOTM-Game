-- XianNow: what the story screen tells you about a line before you press it. Client only.
--   * HERE AND NOW: actions that don't move the story on stand in their own jade box
--   * small notes on the choices themselves: how likely your Will is to hold (HARD), and whether a choice would break today's vow
-- It wraps the ink screen while the game runs. It never edits it.
local RS = game:GetService("ReplicatedStorage")
local M = { notes = {}, now = {} }
local JADE, AMBER, RED = Color3.fromRGB(126, 226, 178), Color3.fromRGB(255, 205, 110), Color3.fromRGB(255, 128, 110)

-- worked out by XianStoryX each time a chapter is drawn: label -> { text, colour }
function M.read(G, step, cards, insts, speech)
	M.notes, M.now, M.step = {}, {}, step
	local Sense, Will, X
	pcall(function() Sense = require(RS.XianSense) end); pcall(function() Will = require(RS.XianWill) end)
	local prog = nil; pcall(function() X = require(RS.XianStoryX); prog = X.prog(G, step.id) end)
	for _, i in ipairs(insts or {}) do
		if not i.leadsTo and not (prog and prog.inst[i.id or i.title]) then
			local t = Sense and Sense.gives(i) or nil
			do local vok, vw = pcall(function() return require(RS.XianVows).warn(G, i) end); if vok and vw then t = t and (t .. ", " .. vw) or vw end end          -- part 62
			M.now[speech(tostring(i.title))] = { t = t, more = i.opens ~= nil }
		end
	end
	local hard = G.flags and G.flags.hard
	for _, d in ipairs(cards or {}) do
		local c, t, col = d.c, nil, nil
		if d.st == "open" then
			if c.will and hard and Will and Will.odds then local p = Will.odds(G, c, step); if p then t, col = ("%d%% to hold"):format(math.floor(p * 100 + 0.5)), p >= 0.6 and JADE or p >= 0.4 and AMBER or RED end end
		end
		if d.st == "open" then local vok, vw = pcall(function() return require(RS.XianVows).warn(G, c) end); if vok and vw then t, col = t and (t .. ", and " .. vw) or vw, col or AMBER end end          -- part 62
		if t then M.notes[speech(tostring(c.title))] = { t = t, col = col } end
	end
end

local function wrapStory()
	local V = require(RS:WaitForChild("XianInkStory", 20)); if not V or V._now then return end
	V._now = true
	local bullet, draw = V.bullet, V.drawChoices
	V.bullet = function(self, e, order)
		local own = M.notes[e.label]
		if own and not e.note and not e.dim then e = table.clone(e); e.note = own.t end
		local b, text = bullet(self, e, order)
		local col = e.jade and JADE
		if own and text and not col then text.Text = text.Text:gsub('(<font size="15" color=")[^"]*(">)', function(a, z) return a .. "#" .. (own.col or AMBER):ToHex() .. z end) end
		if col and b and text then
			text.TextColor3 = col
			b.BackgroundColor3 = col; b.BackgroundTransparency = 0.9
			local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
			local st = Instance.new("UIStroke"); st.Color = col; st.Transparency = 0.55; st.Thickness = 1; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Parent = b
			text:GetPropertyChangedSignal("TextColor3"):Connect(function() if text.TextColor3 == Color3.new(1, 1, 1) then text.TextColor3 = col end end)
		end
		return b, text
	end
	V.drawChoices = function(self, m)
		local now, go, notes = {}, {}, {}
		for _, e in ipairs(m.entries or {}) do
			local n = M.now[e.label]
			if n and e.act and not e.dim then local x = table.clone(e); x.jade = true; x.note = n.t; table.insert(now, x) else table.insert(go, e) end
		end
		for _, t in ipairs(m.notes or {}) do table.insert(notes, t) end
		if #now == 0 then return draw(self, m) end
		self:clearChoices()
		local n, sig = 0, { self.key or "" }
		local function cap(t, size, col) n += 1; self:caption(t, n, size, col); table.insert(sig, t) end
		for _, t in ipairs(notes) do cap(t) end
		if #now > 0 then
			cap("HERE AND NOW.  Look round, talk, think. The story waits for you.", 15, JADE)
			for _, e in ipairs(now) do n += 1; self:bullet(e, n); table.insert(sig, tostring(e.label) .. tostring(e.note)) end
			if #go > 0 then cap("YOUR CHOICE.  The story goes on from here.", 15, Color3.fromRGB(200, 196, 214)) end
		end
		for _, e in ipairs(go) do n += 1; self:bullet(e, n); table.insert(sig, tostring(e.label) .. tostring(e.note)) end
		self.choices.CanvasPosition = Vector2.zero
		sig = table.concat(sig, "|")
		self.choicesIn = self.choiceSig == sig and self.choicesIn
		self.choiceSig = sig
	end
end
function M.start()
	task.spawn(function() local ok, e = pcall(wrapStory); if not ok then warn("XianNow story: " .. tostring(e)) end end)
end
return M
