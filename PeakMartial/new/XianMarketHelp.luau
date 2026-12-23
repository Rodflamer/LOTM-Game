-- XianMarketHelp (v28 part 60): how to play each game in the Lantern Market, in plain words, for somebody who has never seen it.
-- H.RULES[game] is a list of { heading, text }. H.draw fills a scrolling list with them. If a number changes in XianMarketRules, change it here too (test/market.luau checks the ones it can).
local H = {}
local PRIZE = "Playing is free and losing costs nothing. In each game, your first three wins of the day pay in full, with market jade on top. After that a win pays a fifth of the stones."
H.RULES = {
	bowls = {
		{ "Goal", "Find the jade bead. It sits under one bowl, and the bowls are shuffled." },
		{ "How to play", "1. A bowl lifts to show you the bead.\n2. The bowls swap places. Keep your eyes on that one bowl.\n3. When they stop, touch the bowl you think it's under." },
		{ "Good to know", "There are three rounds. Each has more swaps, and they're faster. The last round has a fourth bowl." },
		{ "Winning", "One right is Well played, two is Finely done, all three is Flawless." },
		{ "Tip", "Don't try to follow every bowl. Follow one, and ignore the rest." },
	},
	rocks = {
		{ "Goal", "Five rocks. Two are plain stone, and three have jade inside. Find the best one and cut it cleanly." },
		{ "Choosing", "1. Touch a rock, and Old Gao's hand moves over it.\n2. Watch his fingers. The more they tremble, the better the jade. If they're still, it's only stone.\n3. Try as many as you like, then press Cut this one." },
		{ "Cutting", "A line slides along a bar with a green seam on it. Touch the screen while the line is on the green. You get three strikes, each a little faster." },
		{ "Winning", "Better jade and more clean strikes make a better prize. Plain stone, or no clean strike at all, wins nothing. The best rock with three clean strikes is Flawless." },
		{ "Tip", "People in the crowd point at rocks. They aren't Old Gao. Trust his fingers." },
	},
	bones = {
		{ "Goal", "Three bones keep turning, and each shows one to six dots. Stop them so that together they make the pattern written above them." },
		{ "How to play", "1. Touch a bone to stop it. Touch it again to let it turn.\n2. Stop all three with the right numbers and you win.\n3. Watch the eye at the top. It sleeps, stirs, then opens for about a second. Never touch a bone while it's open." },
		{ "The patterns", "Three alike: 4, 4, 4.\nThree in a row: 2, 3, 4, in any order.\nFifteen or more, or Six or less: add the three together.\nAll odd, none alike: 1, 3 and 5.\nAll even, none alike: 2, 4 and 6." },
		{ "Being caught", "If you touch a bone while the eye is open, all three start turning again. The third time, you're out. You're also out when the incense at the bottom burns away, after 75 seconds." },
		{ "Winning", "Never caught is Flawless. Caught once is Finely done. Caught twice is Well played." },
		{ "Tip", "The dots always go round in the same order, 1 to 6. Count along, and touch just as your number comes." },
	},
	cauldron = {
		{ "Goal", "Open the cauldron by letting out the right kind of Qi seven times, before the pressure fills the bar." },
		{ "How to play", "1. Look at the smoke in the brazier on the left. Its colour and its name tell you which valve is safe: red is Fire, green is Poison, gold is Yang.\n2. Touch the valve of that colour before the smoke changes.\n3. Wait for the next smoke, and do it again." },
		{ "The pressure", "It climbs all the time. The right valve lets some out. The wrong valve pushes it up. If the bar fills, the cauldron bursts and you lose." },
		{ "Winning", "No wrong valves is Flawless. One is Finely done. More than one is Well played." },
		{ "Tip", "If there's no smoke, wait. There's nothing to touch until it comes back." },
	},
	egg = {
		{ "Goal", "Keep the egg at the right warmth until it hatches." },
		{ "How to play", "1. Hold anywhere on the table to warm the egg. Let go and it cools.\n2. The white mark on the bar is the egg's warmth. Keep it inside the golden band.\n3. The band moves slowly up and down, so follow it." },
		{ "Too hot, too cold", "Inside the band the egg fills with light. Above it, red cracks spread, and they never heal. If they cover the egg, you lose. Below it, a little light fades, and nothing worse happens." },
		{ "Winning", "At 100% light it hatches by itself, and that's Flawless. You can also press Open it now: from 33% it's Well played, and from 66% it's Finely done. Better prizes hatch rarer beasts." },
		{ "Tip", "Tap in short bursts rather than one long hold. Too cold is always safer than too hot. If the cracks are bad, open it early." },
	},
	relic = {
		{ "Goal", "Six rusty things lie on the table. One is a real relic. Find it, and burn the rust off it." },
		{ "How to play", "1. Touch a thing to look at it. Each look uses one of your looks.\n2. Watch for a green glow around it. The real one glows most.\n3. When you're sure, choose it and hold the bar at the bottom until it fills. The one you have chosen is the one that gets cleaned." },
		{ "The Broker", "He says something about everything you look at, and he doesn't want you to find the real one. Think about why he praises one thing and is rude about another." },
		{ "Winning", "Right in six looks or fewer is Flawless. Up to nine is Finely done. More than that is Well played. If you choose a false one, you win nothing." },
		{ "Tip", "Every glow comes and goes. Give each thing a few seconds before you move on." },
	},
	cages = {
		{ "Goal", "Four covered cages. Something very bad is in one of them. Work out which, by watching the two assistants." },
		{ "How to play", "1. The assistants walk past the cages, there and back.\n2. They lean away from the ones that frighten them. The one they lean away from most is the worst.\n3. When they've gone, touch that cage." },
		{ "Good to know", "There are three rounds. Each time they walk faster and hide it better." },
		{ "Winning", "One right is Well played, two is Finely done, all three is Flawless." },
		{ "Tip", "Cages rattle now and then. That's only a trick to make you look away from the men." },
	},
	pond = {
		{ "Goal", "Touch the carp while it lies still in the ring. There are three carp, one after another." },
		{ "How to play", "1. A carp swims round the pond, and then it comes towards the ring in the middle.\n2. Most times it turns away again. Do nothing.\n3. When it stops in the ring and shines gold, touch anywhere on the pond." },
		{ "Too soon, too late", "If you touch while it's still moving, it's gone, and so is that round. If you wait too long when it's shining, it swims off, and that round's gone as well." },
		{ "Good to know", "Each carp is warier than the last. It turns away more often, comes closer first, and rests for less time." },
		{ "Winning", "One carp is Well played, two is Finely done, all three is Flawless." },
		{ "Will", "This game trains your Will too. Each of today's three full prizes here gives +1, +2 or +3 Will." },
		{ "Tip", "Don't watch how near it is. Watch its tail. It isn't ready until the tail stops." },
	},
	chess = {
		{ "Goal", "This is xiangqi, Chinese chess. You are red, at the bottom, and you move first. Trap the black general, so that he can be taken whatever Black does." },
		{ "How to play", "1. Touch one of your red pieces. Green dots show every place it may go.\n2. Touch a dot to move there. A green ring means you can take that piece.\n3. Then Black moves. You take turns, one move each." },
		{ "The board", "Pieces stand where the lines cross, not in the squares. The gap across the middle is the river. The box with the X at each end is a palace, and the generals never leave theirs." },
		{ "PIECES", "" },
		{ "Danger", "When a piece could take a general on the next move, that general is in danger, and the game says so. If it's yours, you have to get him out of it: move him, block the way, or take the attacker. The game won't let you make a move that leaves him in danger." },
		{ "The two generals", "They may never face each other down an open line with nothing between them. You can use that to trap him." },
		{ "How it ends", "Trap the black general and you win. If Black has no legal move left at all, you win too. The same goes for you: if you have no move, you lose. Going round and round, or a hundred moves with nothing taken, is a draw, and a draw pays nothing." },
		{ "Help at the table", "A whisper shows you a good move. You have a few each game, and more with Qi affinity. Letters or signs changes the Chinese signs to letters, which are easier to tell apart at first." },
		{ "First moves to try", "Slide a cannon to the middle column. Then bring out your horses, and then your chariots, which are your strongest pieces. Before you move, check whether anything of yours can be taken." },
		{ "Which table", "Start with Courtyard. The harder tables pay more, but they think further ahead." },
	},
}
-- the seven pieces: the red and the black sign, the letter, the name, what it does, and a little picture of it on a five by five corner of the board.
-- at = where it stands { column, row }, to = where it may go, take = what it can take, own = a piece in the way
H.PIECES = {
	{ "帥", "將", "G", "General", "One step up, down, left or right. He stays inside his palace. Lose him and you lose.", at = { 3, 3 }, to = { { 3, 2 }, { 3, 4 }, { 2, 3 }, { 4, 3 } } },
	{ "仕", "士", "A", "Advisor", "One step along a diagonal. Stays inside the palace and guards the general.", at = { 3, 3 }, to = { { 2, 2 }, { 4, 2 }, { 2, 4 }, { 4, 4 } } },
	{ "相", "象", "E", "Elephant", "Exactly two steps along a diagonal. It can't jump over a piece, and it can't cross the river.", at = { 3, 3 }, to = { { 1, 1 }, { 5, 1 }, { 1, 5 }, { 5, 5 } } },
	{ "傌", "馬", "H", "Horse", "One step straight, then one step out along a diagonal. If a piece stands right beside it, it can't go that way.", at = { 3, 3 }, to = { { 2, 1 }, { 4, 1 }, { 2, 5 }, { 4, 5 }, { 1, 2 }, { 1, 4 }, { 5, 2 }, { 5, 4 } } },
	{ "俥", "車", "R", "Chariot", "As far as it likes in a straight line, until something is in the way. Your strongest piece.", at = { 3, 3 }, to = { { 3, 1 }, { 3, 2 }, { 3, 4 }, { 3, 5 }, { 1, 3 }, { 2, 3 }, { 4, 3 }, { 5, 3 } } },
	{ "炮", "砲", "C", "Cannon", "Moves like the chariot. To take something it must jump over exactly one piece, either colour, on the way.", at = { 3, 5 }, to = { { 3, 4 }, { 1, 5 }, { 2, 5 }, { 4, 5 }, { 5, 5 } }, own = { 3, 3 }, take = { 3, 1 } },
	{ "兵", "卒", "S", "Soldier", "One step forward. Once it has crossed the river it can step sideways too. It never goes back.", at = { 3, 4 }, to = { { 3, 3 }, { 2, 4 }, { 4, 4 } } },
}
H.PRIZE = PRIZE

-- Ink, V = the ink kit; list = a scrolling list; w = its width; d = the small drawing helpers from XianMarket
function H.draw(list, id, w, Ink, V, d)
	local C, n = Ink.C, 0
	local function add(head, text) n += 1; local b = V.box("Rule", { LayoutOrder = n, Parent = list }, { V.list(nil, 4), Ink.new("UIPadding", { PaddingBottom = UDim.new(0, 16) }) })
		Ink.text({ text = head, size = 24, color = C.flame, order = 1, parent = b }); if text ~= "" then V.para({ text = text, width = w, size = 20, color = C.white, order = 2, lineHeight = 1.25, parent = b }) end; return b end
	for _, r in ipairs(H.RULES[id]) do
		if r[1] ~= "PIECES" then add(r[1], r[2]) else
			local b = add("The pieces", "Green dots are where it may go."); local red, black, wood, line = Color3.fromRGB(176, 32, 28), Color3.fromRGB(28, 24, 32), Color3.fromRGB(150, 112, 72), Color3.fromRGB(56, 34, 26)
			local function piece(par, x, y, size, sign, col, z) local o = d.disc(par, x, y, size, Color3.fromRGB(240, 226, 196), z); d.edge(o, col, 1.5); Ink.new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.SourceSansBold, TextSize = math.floor(size * 0.68), Text = sign, TextColor3 = col, ZIndex = z + 1, Parent = o }):SetAttribute("InkSkip", true); return o end
			for i, p in ipairs(H.PIECES) do
				local row = V.box("Piece" .. i, { LayoutOrder = 2 + i, Parent = b }, { V.list(Enum.FillDirection.Horizontal, 18), Ink.new("UIPadding", { PaddingTop = UDim.new(0, 8) }) })
				local g = Ink.new("Frame", { Name = "Board", BackgroundColor3 = wood, BorderSizePixel = 0, Size = UDim2.fromOffset(124, 124), LayoutOrder = 1, ZIndex = 5, Parent = row }); d.round(g, UDim.new(0, 6))
				local function at(q) return 14 + (q[1] - 1) * 24, 14 + (q[2] - 1) * 24 end
				for k = 0, 4 do d.rect(g, 62, 14 + k * 24, 96, d.line, line, 6); d.rect(g, 14 + k * 24, 62, d.line, 96, line, 6) end
				for _, q in ipairs(p.to) do local x, y = at(q); d.disc(g, x, y, 11, Color3.fromRGB(40, 150, 90), 7) end
				if p.own then local x, y = at(p.own); piece(g, x, y, 22, "兵", red, 8) end
				if p.take then local x, y = at(p.take); d.edge(piece(g, x, y, 22, "卒", black, 8), Color3.fromRGB(40, 170, 100), 3) end
				local x, y = at(p.at); piece(g, x, y, 24, p[1], red, 8)
				local t = V.box("Text", { LayoutOrder = 2, Parent = row }, { V.list(nil, 3) }); local top = Ink.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(w - 150, 34), LayoutOrder = 1, Parent = t })
				piece(top, 17, 17, 32, p[1], red, 6); piece(top, 55, 17, 32, p[2], black, 6); Ink.text({ text = p[4] .. "  (" .. p[3] .. ")", size = 22, color = C.pure, anchor = Vector2.new(0, 0.5), pos = UDim2.fromOffset(82, 17), z = 6, parent = top })
				V.para({ text = p[5], width = w - 150, size = 18, color = C.white, order = 2, parent = t })
			end
		end
	end
	add("Prizes", PRIZE)
end
return H
