-- main-road choices whose result is one thin line: lune run test/thin.luau
local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local n, l = 0, {}
for id, s in S do if s.novel and not s.arcTitle then for _, c in s.choices or {} do local r = tostring(c.recap or c.desc or "")
	if #r < 45 and c.leadsTo and c.leadsTo ~= "__return" and not c.goOn then n += 1; table.insert(l, id .. " | " .. tostring(c.title) .. " | " .. r) end end end end
table.sort(l); print(n); for i, x in l do if i <= 900 then print(x:sub(1, 170)) end end
local g = {}
for id, s in S do if s.novel and not s.arcTitle then for _, c in s.choices or {} do local r = tostring(c.recap or c.desc or ""); local k = tostring(c.title) .. " => " .. r; g[k] = (g[k] or 0) + 1 end end end
local o = {} for k, v in g do if v >= 3 then table.insert(o, { v, k }) end end table.sort(o, function(a, b) return a[1] > b[1] end)
print("-- repeated", #o) for _, x in o do print(x[1], x[2]:sub(1, 150)) end
