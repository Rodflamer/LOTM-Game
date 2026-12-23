-- Who leads to a chapter, and by which choice: lune run test/parents.luau id id ...
local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
for _, want in process.args do for id, s in S do for _, c in s.choices or {} do if c.leadsTo == want then print(want .. " <- " .. id .. " | " .. tostring(c.title) .. " :: " .. tostring(c.recap or c.desc)) end end end end
