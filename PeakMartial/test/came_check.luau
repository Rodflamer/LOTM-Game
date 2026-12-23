-- test/came_check.luau: every _came line in the beats finds exactly one choice, and every _to road exists (lune run test/came_check.luau)
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local STEPS = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local bad, n, flat = 0, 0, {}
local newest = {}          -- chapter -> { module number, line } : a later telling may replace an earlier one
for _, f in fs.readDir("new") do local k = tonumber(f:match("^XianBeats(%d+)%.luau$")); if k then for id, l in luau.load(fs.readFile("new/" .. f))()._came or {} do newest[id] = newest[id] or {}; for _, w in l do table.insert(newest[id], { k, w }) end end end end
local function replaced(f, id, w) local k = tonumber(f:match("(%d+)")); for _, x in newest[id] or {} do if x[1] > k and (x[2][1]:find(w[1], 1, true) or w[1]:find(x[2][1], 1, true) or type(w[3]) == "string" and w[3]:find(x[2][1], 1, true)) then return true end end return false end
for _, f in fs.readDir("new") do
	if f:match("^XianBeats%d+%.luau$") then
		local B = luau.load(fs.readFile("new/" .. f))()
		for id, l in B._came or {} do local s = STEPS[id]
			if not s then bad += 1; print("NO CHAPTER", f, id) else for _, w in l do n += 1; local hit = 0; for _, c in s.choices do if c.recap == w[2] then hit += 1 end end; if type(s.wait) == "table" and s.wait.recap == w[2] then hit += 1 end; if hit ~= 1 and not (hit == 0 and replaced(f, id, w)) then bad += 1; print("HITS " .. hit, id, w[1]) end end
				for _, c in s.choices do if not c.told and not c.realmLore and not c.pers and not c.how and not c.side and c.leadsTo ~= "gen_scene" then table.insert(flat, id .. ": " .. tostring(c.title)) end end end
		end
		for id, l in B._to or {} do for a, b in l do if not STEPS[b] then bad += 1; print("NO ROAD", id, b) end; for _, c in STEPS[id].choices do if c.leadsTo == a then bad += 1; print("STILL", id, a) end end end end
	end
end
print("lines", n, "bad", bad, "left as they were", #flat); if bad > 0 then print("FAIL") end
for _, x in flat do print("  " .. x) end
