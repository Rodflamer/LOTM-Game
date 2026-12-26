local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
-- test/cast.luau (part 77): how much of the story leans on the same few people. lune run test/cast.luau [list <act>]
local W = { Shan = { "Shan", "the Monk", "The Monk" }, Riv = { "Riv", "the Hunter", "The Hunter" }, Bai = { "Bai Feng", "the Sect Heir", "The Sect Heir" }, Xian = { "Xian" }, RenShu = { "Ren Shu" }, Sui = { "Sui", "the Returned" }, Wei = { "Wei Lan" }, Yuen = { "Yuen" }, Warden = { "the Warden", "The Warden" }, Jeo = { "Jeo" }, Kessen = { "Kessen" }, Sable = { "Sable" }, Dawei = { "Dawei" }, Orsa = { "Orsa" }, Suli = { "Suli" }, Osk = { "Osk" }, Corrin = { "Corrin" }, Teodor = { "Teodor" }, Nin = { "Nin" } }
local tot, by, all, chars = {}, {}, 0, 0
local function has(t, n) for _, w in W[n] do if t:find("%f[%w]" .. w .. "%f[%W]") then return true end end end
local perAct, main3 = {}, 0
for id, s in S do local t = type(s.logText) == "string" and s.logText or ""; if t ~= "" then all += 1; local full = t; for _, c in s.choices or {} do full ..= "\n" .. tostring(c.title) .. "\n" .. tostring(c.recap or c.desc) end
	local a = id:match("^a(%d+)_") or (id:match("^bt_") or id:match("^dr_") or id:match("^ph_") or id:match("^tg_") or id:match("^fo_")) and "beast" or id:match("^hz_") and "hybrid" or id:match("^nt_") and "night" or id:match("^cx") and "cross" or id:match("^hard_") and "hard" or s.act and ("act" .. tostring(s.act)) or s.arcTitle and "arcs" or "other"
	perAct[a] = perAct[a] or { 0, 0, 0 }; perAct[a][1] += 1
	local m = false
	for n in W do if has(full, n) then tot[n] = (tot[n] or 0) + 1; if n == "Shan" or n == "Riv" or n == "Bai" then m = true end end end
	if m then main3 += 1; perAct[a][2] += 1; perAct[a][3] += #full; chars += #full end end end
print("chapters", all, "with Shan/Riv/Bai", main3, "characters of text in them", chars)
local o = {}; for n, k in tot do table.insert(o, { n, k }) end; table.sort(o, function(x, y) return x[2] > y[2] end); for _, x in o do print(x[1], x[2]) end
local p = {}; for a, k in perAct do table.insert(p, { a, k }) end; table.sort(p, function(x, y) return (tonumber(x[1]) or 999) < (tonumber(y[1]) or 999) end); for _, x in p do print(x[1], "chapters " .. x[2][1], "with them " .. x[2][2], "chars " .. x[2][3]) end
