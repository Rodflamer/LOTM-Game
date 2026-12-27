-- test/same_result.luau (part 84): two choices in one chapter must not tell the same result. lune run test/same_result.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local n, all = 0, 0
for id, s in S do local seen = {}; for _, c in s.choices or {} do local r = c.recap; if type(r) == "string" and #r > 20 and not c.web then all += 1; if seen[r] then n += 1; print("SAME", id, seen[r], "||", c.title) end; seen[r] = c.title end end end
print("results", all, "told twice", n, n == 0 and "PASS" or "FAIL")
