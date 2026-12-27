-- test/stock.luau (part 87): the choices the game adds by itself, in play order from the crossroads. lune run test/stock.luau [show <from> <to>]
local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local count = {}; for _, s in S do for _, c in s.choices or {} do if c.added and not s.detour then count[c.title] = (count[c.title] or 0) + 1 end end end
local seen, q, i, list = { crossroads = true }, { "crossroads" }, 1, {}
local function go() while q[i] do local s = S[q[i]]; for _, c in s.choices or {} do if c.added and not s.detour and c.leadsTo ~= "gen_scene" and count[c.title] > 1 then table.insert(list, { q[i], c }) end; local t = c.leadsTo; if t and S[t] and not seen[t] then seen[t] = true; table.insert(q, t) end end; i += 1 end end
go(); local first = #list
local rest = {}; for id in S do table.insert(rest, id) end; table.sort(rest); for _, id in rest do if not seen[id] then seen[id] = true; table.insert(q, id); go() end end
print("stock choices still used more than once:", #list, "on the road from the crossroads:", first)
if process.args[1] == "show" then local last; for k = tonumber(process.args[2]), math.min(#list, tonumber(process.args[3])) do local id, c = list[k][1], list[k][2]; local s = S[id]
	if id ~= last then print("\n### " .. k .. " " .. id .. " | " .. tostring(s.branchName or s.title) .. " | " .. tostring(s.location)); print((tostring(s.logText):gsub("\n+", "\n"))); for _, d in s.choices do if d ~= c and not d.web and not d.gate then print("  - " .. tostring(d.title)) end end; last = id end
	print("  ** [" .. tostring(c.karma) .. "] " .. c.title .. " -> " .. tostring(c.leadsTo)) end end
