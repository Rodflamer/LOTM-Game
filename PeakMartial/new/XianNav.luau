-- XianNav (story-only build, 2026-12-25): what is in the menu and when it opens, and the three settings that ask before they act.
-- The menu itself is drawn by XianInkShell and XianHub. To add a page later: give XianGame a panel for its id, and put the id in GROUPS.
local RS = game:GetService("ReplicatedStorage")
local N = { ink = true, topH = 88 }
local C3 = Color3.fromRGB
N.GROUPS = {
	{ "Story", C3(255, 190, 90), { { "story", "Journey" }, { "chronicle", "Chronicle" }, { "storyflow", "Story map" } } },
	{ "Self", C3(110, 200, 230), { { "stats", "Who you are" }, { "steady", "Breath & Vow" }, { "reincarnation", "A new life" } } },
	{ "Fight", C3(220, 90, 70), { { "spar", "Sparring" } } },
}
function N.chosen(G) return G.path ~= nil and G.path ~= "none" or (G.flags and G.flags.noPath) == true end
function N.open(G, id)
	if id == "steady" then local ok, l = pcall(function() return require(game:GetService("ReplicatedStorage").XianRoot).learned(G) end); if ok and not l then return false end end          -- part 77: nobody can cultivate until the story has shown them how
	return id == "story" or id == "spar" or N.chosen(G)
end          -- until a path is chosen there is only the prologue (and sparring, while the fights are being made)

-- ask; the second press on yes is the one that counts
local function sure(line, more, yes, act)
	local armed, busy = false, false
	require(RS:WaitForChild("XianInkViews")).ask({ name = "XResetConfirm", line = line, more = more, dim = 0.12, options = {
		{ label = "No, go back", act = function(close) if not busy then close() end end },
		{ label = yes, act = function(close, w)
			if busy then return end
			if not armed then armed = true; w.set("Press again to confirm") return end
			busy = act(close, w) == true          -- true: it is under way, and the player is about to be sent out
			if not busy then armed = false end
		end },
	} })
end
function N.build(ctx, Shared)
	local function remote(name) local r = RS:FindFirstChild("XianRemotes"); return r and r:FindFirstChild(name) end
	N.settingActs = {
		storyReset = function()
			sure("Restart the story?", "It goes back to the very first chapter: chapters, choices, your path, your personality, your Will and your vows. Your karma stays, and so do the endings you have seen.", "Yes, restart the story", function(close)
				close()
				if Shared.storyReset then Shared.storyReset() end
			end)
		end,
		restore = function()          -- returns why not, or nothing when it asked
			local r = remote("XianRestoreBackup")
			if not r then return "Could not reach the server" end
			local ok, has, day = pcall(function() return r:InvokeServer() end)
			if not (ok and has) then return tostring(day or "Could not reach the server") end
			sure("Go back to your " .. tostring(day) .. " save?", "Each day you play, the game keeps a copy of your save as it was when you first joined that day (UTC). Restoring puts that copy back, and everything since is lost. You will be sent out and can rejoin straight away.", "Yes, restore it", function(_, w)
				w.set("Restoring...")
				local ok2, done, msg = pcall(function() return r:InvokeServer("RESTORE") end)
				if ok2 and done then return true end
				w.set(tostring(msg or "Restore failed"))
			end)
		end,
		resetAll = function()
			sure("Erase all your progress?", "Your story, its endings, your lives and everything else will be deleted, and you will start again from the very beginning. This cannot be undone.", "Yes, erase everything", function(_, w)
				local r = remote("XianResetData")
				if not r then w.set("Could not reach the server") return end
				w.set("Erasing...")
				r:FireServer("ERASE")
				return true
			end)
		end,
	}
	require(RS:WaitForChild("XianInkShell")).build(ctx, Shared, N, { main = ctx.main, content = ctx.content })
end
function N.start(ctx, Shared) require(RS:WaitForChild("XianInkShell")).start(ctx, Shared) end
return N