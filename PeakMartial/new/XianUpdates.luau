-- XianUpdates (v23): the player-facing update log. Shown from the title screen ("WHAT'S NEW"); newest first.
local U = {}
U.LOG = {
	{ "v25  Living Pictures", "Make the Journey tab your own.", "Drag the bar between the story and the rest to give the story more room (double-click it to reset). A- and A+ change the text size, and an empty loop column now shrinks out of the way. Chapter paintings move now: a slow drift, with mist, embers or fireflies to suit the place." },
	{ "v24  Painted Places", "A new painted title screen.", "Chapters now show a painting of where they happen: town, temple, wilds, ruins, war, throne, archive, road and cave. Tap the picture to watch the chapter." },
	{ "v23  Every Kind of Choice", "Every chapter now offers a good choice, a neutral one and a dark one, with at least four in all. What you pick still shapes your karma.", "Some choices need cultivation. They stay on screen, greyed out, and tell you the realm you need. Cultivate, then come back.", "Loop actions are optional. They pay out Qi, Spirit Stones and insight and can open extra choices, but you never need them to move on.", "The prologue: try to refund the game, or pull the plug when the voice speaks, and the story takes you a different way to the White Room." },
	{ "v22  Passes, Power and a Fresh Start", "Cultivation shapes the story. Some roads need a strong cultivator, and someone far above a chapter sees other ways through it.", "New passes: Second Thoughts (take back your last choice once a day) and Diligent Hands (loop actions run by themselves). Auto Cultivate is cheaper.", "Donation passes work again, with a new Immortal Patron tier. Every donor is thanked on the board.", "Settings: Reset story (back to the first chapter, keep everything else) and Reset all progress (start from nothing). Both ask twice." },
	{ "v21  No Path, and Ninety Endings", "No Path: refuse Xian's offer and begin as nobody on a refugee road. Nothing given, everything earned.", "The prologue gives no karma; every life starts neutral.", "Every hybrid path has a beginning of its own, and the Architect and Weaver have their own sagas.", "Doing nothing is a choice: where it is allowed, letting a moment pass takes the story its own way.", "Chapter text types itself out (click to skip). 90 endings in all." },
	{ "v20  Five Beginnings", "There is no single main story any more. Each path wakes somewhere of its own after the White Room, with its own saga and true endings.", "Demon wakes as the god a hunger cult summoned. Beast wakes as a moon-marked wolf cub. Human wakes as a sect's lowest servant, and a hybrid wakes caged by halfblood hunters." },
	{ "v19  Crossroads", "Four crossroads: a scene, a single button, then ten seconds to choose. Waiting is a choice too.", "Chapters can open as a cinema screen with their own picture." },
	{ "v18  The Road Remembers", "Echoes show what they remember: \"Because you chose...\" cards in every chapter that answers an old decision.", "Choices preview what they close and what they will be remembered for.", "Chronicle tab: everyone you met, everything you did, and what is hunting you.", "Menaces: people and things you wronged follow you, and quiet work keeps them at bay." },
	{ "v17  The Unwritten Road", "A new prologue: day one of unemployment, a game bought with the last of the money, and a voice that asks a question.", "Step off the road: endless side scenes that remember who you met, who died and what you owe.", "A new intro and title screen, and a guided tour of every tab for new players.", "Safer saves: a failed load can no longer overwrite your progress." },
	{ "v16  People and Strange Roads", "Every decision on the road now has ten choices. Side actions lead on to the same places but leave marks: debts, false names, vows. The road brings them back.", "Six people you can meet, each with three chapters across your life. What you did last time decides which chapter you get. Kill one and their road is gone for good.", "Six strange roads: sell your shadow, marry a ghost, raise a pig into a dragon, and worse. The Red Ledger is the worst.", "Alchemy rebuilt: ten herbs, 23 pills, a craft rank, success and quality rolls, a furnace, secret recipes found by experiment, and a herb market.", "Every roll now leaves essence. Guaranteed rolls cost more. Each tab explains itself in three lines the first time you open it." },
	{ "v15  Ten stages", "Ten stages to a realm. Each realm is a leap in vitality and attack; each stage a step. See them all under Cultivate, Realms.", "Your house is the view, and its yard fills with what you build. Fifty upgrades, five to a house, and they stay.", "Forest: eight woods to hunt, forage and find thirty pets in.", "All twenty-six hybrids of the five paths. Twenty-five constitutions, earned and tempered, under Body.", "Twenty thoughts for every realm. Global chat. A calmer story map: your road, or everything.", "Old rooms were refunded in stones. A great deal of dead code is gone." },
	{ "v14  One flow", "The story map is one connected flow: arcs leave the road and come back to it. Jump to your chapter, tap any chapter you have lived to recall it.", "71 chapters nothing led to are now on the road, and four opening roads that led nowhere are written.", "Every realm has its own living picture. The scroll of realms is under Cultivator.", "About 300 milestones, most of them story: chapters, hidden roads, arcs, deeds and fates.", "Every fortune pool has 50 or more. Each entry has traits; Legendary and better have a signature; Mythic and Divine bloodlines, weapons and clans survive Nirvana.", "New chances, a Divine guarantee, and essence: rolls you turn down buy rolls that cannot go low." },
	{ "v13   The Clear Sky", "Every tab rebuilt: grouped navigation, one clean style, no repeated lists.", "Story Flow is a branching map of the whole story, with your road lit.", "Sect quests are for members only, and each sect has its own.", "The Library is the Hall of Secrets: 25 true hidden rules, earned and understood.", "New stories for the reborn and for those who passed through Nirvana.", "Techniques replace two overlapping upgrade lists. Inventory weapons are absorbed as mastery." },
	{ "v12   Lives That Remember", "Exclusive Roads, sequels, twelve Fates, 156 echoes. Rebirth restarts the story." },
	{ "v11   The Ten Thousand Roads", "Branching story engine, exact rolls with pity, tribulations, jobs, houses, arsenal, hybrid, sect duties." },
}
U.LATEST = U.LOG[1][1]

-- a full-screen reader over the title screen
function U.show(parent, z)
	z = z or 400
	local C3 = Color3.fromRGB
	local function mk(cls, par, props) local o = Instance.new(cls); for k, v in pairs(props or {}) do o[k] = v end; o.Parent = par; return o end
	local function corner(o, r) mk("UICorner", o, { CornerRadius = UDim.new(0, r) }) end
	local back = mk("TextButton", parent, { Name = "XianUpdatesView", AutoButtonColor = false, Text = "", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3(4, 3, 8), BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = z })
	local box = mk("Frame", back, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 660, 0.82, 0), BackgroundColor3 = C3(14, 12, 22), BorderSizePixel = 0, ZIndex = z + 1 }); corner(box, 14)
	mk("UISizeConstraint", box, { MaxSize = Vector2.new(660, 900), MinSize = Vector2.new(280, 200) })
	mk("UIStroke", box, { Color = C3(130, 104, 64), Thickness = 1.2 })
	mk("TextLabel", box, { BackgroundTransparency = 1, Position = UDim2.new(0, 22, 0, 14), Size = UDim2.new(1, -90, 0, 30), Font = Enum.Font.GothamBold, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C3(255, 205, 90), Text = "WHAT'S NEW", ZIndex = z + 2 })
	local close = mk("TextButton", box, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.new(0, 36, 0, 36), BackgroundColor3 = C3(30, 26, 44), Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C3(232, 226, 242), Text = "X", ZIndex = z + 2 }); corner(close, 8)
	local sc = mk("ScrollingFrame", box, { Position = UDim2.new(0, 14, 0, 56), Size = UDim2.new(1, -28, 1, -70), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = C3(130, 104, 64), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = z + 2 })
	mk("UIListLayout", sc, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	mk("UIPadding", sc, { PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8) })
	for i, u in ipairs(U.LOG) do
		local card = mk("Frame", sc, { LayoutOrder = i, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = i == 1 and C3(28, 22, 38) or C3(20, 17, 30), BorderSizePixel = 0, ZIndex = z + 3 }); corner(card, 10)
		mk("UIPadding", card, { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
		mk("UIListLayout", card, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		mk("TextLabel", card, { LayoutOrder = 0, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, Font = Enum.Font.GothamBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C3(255, 205, 90), Text = u[1] .. (i == 1 and "     LATEST" or ""), ZIndex = z + 4 })
		for k = 2, #u do
			mk("TextLabel", card, { LayoutOrder = k, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C3(222, 216, 234), Text = "•  " .. u[k], ZIndex = z + 4 })
		end
	end
	local function shut() back:Destroy() end
	close.MouseButton1Click:Connect(shut)
	back.MouseButton1Click:Connect(shut)
	return back
end
return U
