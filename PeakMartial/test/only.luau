-- test/only.luau <act> Name Name ...: chapters of an act that name one of these but none of the three
local process, fs, luau = require("@lune/process"), require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local a = process.args; local l = {}
for id, s in S do if id:sub(1, #a[1] + 1) == a[1] .. "_" and type(s.logText) == "string" then local t = s.logText; for _, c in s.choices or {} do t ..= "\n  > " .. tostring(c.title) .. " => " .. tostring(c.recap or c.desc) end
	local yes, no = false, false; for i = 2, #a do if t:find("%f[%w]" .. a[i] .. "%f[%W]") then yes = true end end; for _, w in { "Shan", "Riv", "Bai Feng" } do if t:find("%f[%w]" .. w .. "%f[%W]") then no = true end end
	if yes and not no then table.insert(l, "\n##### " .. id .. " | " .. tostring(s.title) .. "\n" .. t) end end end
table.sort(l); print(table.concat(l, "\n"))
