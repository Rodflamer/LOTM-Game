-- v12: a new life walks the story again. Old fates and half of your deeds come with you.
function XianSystems.newLife(G)
	local old, keep = G.flags or {}, {}
	for f, v in pairs(old) do
		if f == 'tutorialDone' or f == 'tutorial11' or f == 'neutralIntroShown' or tostring(f):match('^past_') then keep[f] = v end
		local fate = tostring(f):match('^fate_(%a+)$'); if fate then keep['past_' .. fate] = true end
	end
	G.reincPoints = (G.reincPoints or 0) + 1
	keep.storyStep = 'enter_world'; G.flags = keep
	G.storyProg, G.arcSeen, G.echoSeen, G.arcClock = {}, {}, {}, 0
	for t, n in pairs(G.deeds or {}) do G.deeds[t] = math.floor(n * math.min(0.95, 0.5 + require(game:GetService('ReplicatedStorage').XianCore).treeB(G, 'deeds'))) end
	G.storyFlow = { visited = {}, revealed = {} }; G.storyQi = (G.storyQi or 0) * math.min(1, 0.75 + require(game:GetService('ReplicatedStorage').XianCore).treeB(G, 'story')); G.karma = math.floor((G.karma or 0) * 0.5)
end
