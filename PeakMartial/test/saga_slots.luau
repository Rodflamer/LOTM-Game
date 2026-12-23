-- where a saga may begin on the main road after the crossroads: lune run test/saga_slots.luau
local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local seen, q, n = { crossroads = true }, { "crossroads" }, 0
local ways, told, untold = {}, 0, 0
while #q > 0 do
	local id = table.remove(q, 1); local s = S[id]; n += 1
	if s.way then table.insert(ways, id .. "@" .. tostring(s.location)) end
	for _, c in s.choices or {} do local t = c.leadsTo
		if t and S[t] and not S[t].arcTitle and not s.arcTitle then
			if S[t].location ~= s.location and not s.way and not S[t].way then if c.told then told += 1 else untold += 1 end end
			if not seen[t] then seen[t] = true; table.insert(q, t) end
		end
	end
end
print("chapters", n, "journeys", #ways, "moves told", told, "moves not told", untold); table.sort(ways); print(table.concat(ways, " "):sub(1, 2500))
