-- test/cast_list.luau: chapters that still name the three old companions, by act. lune run test/cast_list.luau [act] [full]
local process, fs, luau = require("@lune/process"), require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local W = { "Shan", "Riv", "Bai Feng", "the Monk", "The Monk", "the Hunter", "The Hunter", "the Sect Heir", "The Sect Heir" }
local by = {}
for id, s in S do if type(s.logText) ~= "string" or s.logText == "" then continue end
	local t = s.logText; for _, c in s.choices or {} do t ..= "\n  > " .. tostring(c.title) .. " => " .. tostring(c.recap or c.desc) end
	local n = 0; for _, w in W do for _ in t:gmatch("%f[%w]" .. w .. "%f[%W]") do n += 1 end end
	if n > 0 then local a = id:match("^a(%d+)_") or id:match("^nt_") and "night" or id:match("^cx") and "cross" or s.act and ("act" .. tostring(s.act)) or s.arcTitle and "arcs" or "other"; by[a] = by[a] or {}; table.insert(by[a], { id, n, #t, t, s.title }) end end
local want, full = process.args[1], process.args[2]
local T = 0; local ks = {}; for a in by do table.insert(ks, a) end; table.sort(ks)
for _, a in ks do local l = by[a]; table.sort(l, function(x, y) return x[1] < y[1] end); T += #l; local ch = 0; for _, x in l do ch += x[3] end
	if not want or want == "sum" then print(a, #l, ch) elseif want == a then for _, x in l do print(full and ("\n##### " .. x[1] .. " | " .. tostring(x[5]) .. "\n" .. x[4]) or (x[1] .. " " .. x[2])) end end end
print("TOTAL", T)
