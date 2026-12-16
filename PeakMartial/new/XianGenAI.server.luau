-- XianGenAI v1 (2026-12-16): the optional AI rewrite for the Unwritten Road (XianGen). OFF. Costs nothing while off.
-- When ENABLED is true, a client that has just built a procedural scene may ask the server to rewrite the scene's prose
-- (never its choices, rewards or memory: those stay procedural and fair). The server rate-limits, calls the model,
-- runs the result through Roblox text filtering, and hands it back. If anything fails, the procedural text stays.
-- To switch on later:
--   1. Game Settings > Security: allow HTTP requests.
--   2. Creator Dashboard > the experience > Secrets: add your provider key as GEN_AI_KEY.
--   3. Fill in callModel below with your provider's HTTP call (HttpService:RequestAsync), then set ENABLED = true.
local ENABLED = false
local COOLDOWN = 8          -- seconds between rewrites per player
local MAX_IN = 1800          -- characters of scene text sent

local RS, Http, TextService = game:GetService("ReplicatedStorage"), game:GetService("HttpService"), game:GetService("TextService")
local rf = RS:FindFirstChild("XianGenAI") or Instance.new("RemoteFunction")
rf.Name = "XianGenAI"; rf.Parent = RS
rf:SetAttribute("Enabled", ENABLED)

local PROMPT = "Rewrite this scene from a wuxia cultivation story in vivid second person, present tense, under 120 words. "
	.. "Keep every name, place and fact exactly. Do not add choices, rewards or new people. Reply with the scene text only." .. string.char(10) .. string.char(10)

-- Fill this in when you can afford it. Return the rewritten text, or nil to keep the procedural text.
local function callModel(prompt)
	local ok, key = pcall(function() return Http:GetSecret("GEN_AI_KEY") end)
	if not ok or not key then return nil end
	-- local res = Http:RequestAsync({ Url = "<provider endpoint>", Method = "POST", Headers = { ... key ... }, Body = Http:JSONEncode({ ... prompt ... }) })
	-- return <text pulled out of Http:JSONDecode(res.Body)>
	return nil
end

local last = {}
rf.OnServerInvoke = function(player, title, text)
	if not ENABLED then return nil end
	if type(title) ~= "string" or type(text) ~= "string" then return nil end
	local now = os.clock()
	if last[player] and now - last[player] < COOLDOWN then return nil end
	last[player] = now
	local ok, out = pcall(callModel, PROMPT .. title .. string.char(10) .. text:sub(1, MAX_IN))
	if not ok or type(out) ~= "string" or out == "" then return nil end
	local fok, filtered = pcall(function() return TextService:FilterStringAsync(out:sub(1, 1500), player.UserId, Enum.TextFilterContext.PublicChat):GetNonChatStringForBroadcastAsync() end)
	if not fok then return nil end
	return filtered
end
game:GetService("Players").PlayerRemoving:Connect(function(p) last[p] = nil end)
