-- Choice titles with a quoted phrase inside them, which the reader turns into mismatched marks: lune run test/quotes.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local n = 0
for id, s in S do for _, c in s.choices or {} do local t = tostring(c.title); if t:find("%s'%a") and t:find("%a[%.!%?]?'[%s%.]") and not t:match("^'") and not t:match('^"') then n += 1 print(id .. " | " .. t) end end end
print("titles", n)
