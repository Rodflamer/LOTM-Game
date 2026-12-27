-- test/called.luau (part 85): Vesh, Yezi and Halden say their names in path_world_outside. No chapter that can only come after it goes back to "the Hunter", "the Sect Heir" or "the Monk". lune run test/called.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local function walk(from, stop) local seen, q, i = { [from] = true }, { from }, 1
	while q[i] do if q[i] ~= stop then for _, c in S[q[i]].choices or {} do local t = c.leadsTo; if t and S[t] and not seen[t] then seen[t] = true; table.insert(q, t) end end end; i += 1 end
	return seen end
local pre, post = walk("crossroads", "path_world_outside"), walk("path_world_outside")
local n, bad = 0, 0
local function look(id, t) for _, w in { "[Tt]he Hunter", "[Tt]he Sect Heir", "[Tt]he Monk" } do local a = tostring(t):gsub("Hunter's Bargain", ""); if a:find(w .. "%f[%W]") then bad += 1; print("FAIL", id, a:match("[^\n]*" .. w .. "[^\n]*"):sub(1, 160)) end end end
for id in post do if pre[id] or id == "path_world_outside" or id:match("^cx") or id:match("^nm_lodge") then continue end          -- cx: the endings at the throne, before anybody has gone home
	n += 1; look(id, S[id].logText); for _, c in S[id].choices or {} do look(id .. " [" .. tostring(c.title):sub(1, 40) .. "]", c.recap or "") end end
for _, id in { "world_aftermath_2", "world_crisis_response", "unknown_cultivator_2", "council_assembly", "council_assembly_2" } do assert(post[id] and not pre[id], "not looked at: " .. id) end
print(bad == 0 and "ok" or "FAIL", n .. " chapters after the names", bad .. " bad")
