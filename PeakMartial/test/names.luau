-- test/names.luau: which chapters name somebody, by act. lune run test/names.luau Kessen Yuen ...
local process, fs, luau = require("@lune/process"), require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
for _, w in process.args do local o = {}
	for id, s in S do local t = tostring(s.logText) .. tostring(s.title); for _, c in s.choices or {} do t ..= "\n" .. tostring(c.title) .. " " .. tostring(c.recap or c.desc) end
		if t:find("%f[%w]" .. w .. "%f[%W]") then local a = id:match("^(a%d+)_") or id:match("^(%a+)_") or id; o[a] = (o[a] or 0) + 1 end end
	local l = {}; for a, n in o do table.insert(l, a .. ":" .. n) end; table.sort(l); print("== " .. w, table.concat(l, " ")) end
