-- XianDress: which painting stands beside each page (XianInkViews.backdrop and XianInkShell read it).
-- page id -> { painting keys in XianArt, in order of preference }
local D = {}
D.TABS = {
	story = { { "tab_journey", "story_map" } },
	chronicle = { { "tab_chronicle", "story_map" } },
	storyflow = { {} },          -- the story map draws its own painting
	stats = { { "tab_stats", "none" } },
	steady = { { "tab_stats" } },
	reincarnation = { { "reincarnate" } },
	spar = { { "sword" } },
}
return D