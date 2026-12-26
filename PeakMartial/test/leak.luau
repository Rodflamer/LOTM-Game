-- test/leak.luau (part 83): sentences where a new local person still carries an old companion's life. lune run test/leak.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local WHO = { "Ivo", "Harrow", "Ninglu", "Cook", "Scout", "Copyist", "Oswin", "Tansy", "Minru", "Bracken", "Ketta" }
local W = { "monk", "temple", "sandal", "robe", "hymn", "pray", "bow", "arrow", "quiver", "track", "trap", "deer", "hunt", "bald", "head's bare", "sash", "heir", "sect", "crossroads", "waystone", "the road", "first night", "remember", "Stonegate", "all this time", "years ago", "since the", "aunt", "great-grandmother", "abbot", "bead", "brush", "handkerchief", "known you", "always" }
local ids = {}; for id in S do table.insert(ids, id) end; table.sort(ids)
for _, id in ids do local s = S[id]; if type(s.logText) ~= "string" then continue end
	local t = s.logText; for _, c in s.choices or {} do t ..= "\n>" .. tostring(c.title) .. " => " .. tostring(c.recap or c.desc) end
	for p in t:gmatch("[^\n]+") do local a; for _, w in WHO do if p:find("%f[%w]" .. w .. "%f[%W]") then a = w end end
		if a then for _, w in W do if p:find("%f[%w]" .. w) then print(id .. " [" .. w .. "] " .. p:sub(1, 420)); break end end end end end
