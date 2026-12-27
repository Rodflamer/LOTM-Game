-- test/dump.luau (part 87): every choice in the story on one line, to compare two versions. lune run test/dump.luau > file
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local out = {}; for id, s in S do for i, c in s.choices or {} do if not c.gate then local l = `{id}|{i}|{c.title}|{c.recap or c.desc}|{c.leadsTo}|{c.karma}|{c.flag}`; l = l:gsub("\n", " "); table.insert(out, l) end end end
table.sort(out); fs.writeFile(require("@lune/process").args[1], table.concat(out, "\n"))
