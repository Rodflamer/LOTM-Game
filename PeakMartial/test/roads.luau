-- test/roads.luau (part 88): how long every main road is. lune run test/roads.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local function own(id) local s = S[id]; return s and not s.detour and not s.braid and id ~= "gen_scene" end
local function outs(id) local t, seen = {}, {}; for _, c in S[id].choices or {} do local to = c.leadsTo; if to and S[to] and not c.web and not c.cross and not c.gate then for _ = 1, 8 do if S[to] and not own(to) and to ~= "gen_scene" then local n = nil; for _, d in S[to].choices or {} do if d.leadsTo and S[d.leadsTo] and d.leadsTo ~= "gen_scene" and not d.web and not d.gate then n = d.leadsTo break end end; if not n then break end; to = n else break end end; if own(to) and to ~= id and not seen[to] then seen[to] = true; table.insert(t, to) end end end; return t end
-- every story line (arcTitle): chapters, words, shortest way through
local A = {}; for id, s in S do if own(id) and s.arcTitle then local a = A[s.arcTitle] or { n = 0, w = 0, ids = {} }; A[s.arcTitle] = a; a.n += 1; a.ids[id] = true; for _ in tostring(s.logText):gmatch("%S+") do a.w += 1 end end end
local inn = {}; for id in S do if own(id) then for _, t in outs(id) do inn[t] = inn[t] or {}; inn[t][id] = true end end end
local L = {}
for name, a in A do
	local st = {}; for id in a.ids do local from = false; for p in inn[id] or {} do if a.ids[p] then from = true end end; if not from then table.insert(st, id) end end
	table.sort(st); if #st == 0 then for id in a.ids do table.insert(st, id) end; table.sort(st); st = { st[1] } end
	local best, at = nil, nil
	for _, s0 in st do local d, q, i = { [s0] = 1 }, { s0 }, 1; while q[i] do local x = q[i]; local leaves = #outs(x) == 0; for _, t in outs(x) do if a.ids[t] then if not d[t] then d[t] = d[x] + 1; table.insert(q, t) end else leaves = true end end; if leaves and (best == nil or d[x] < best) then best, at = d[x], s0 .. " .. " .. x end; i += 1 end end
	table.insert(L, { name, a.n, a.w, best or 0, at or "" }) end
table.sort(L, function(x, y) if x[2] ~= y[2] then return x[2] < y[2] end return x[1] < y[1] end)
print("story lines", #L); for i, l in L do if i <= 70 then print(l[2], l[3], l[4], l[1], l[5]) end end
-- the spine: chapters without a story line, from the crossroads
local d, from, q, i = { crossroads = 1 }, {}, { "crossroads" }, 1; while q[i] do local x = q[i]; for _, t in outs(x) do if not d[t] then d[t] = d[x] + 1; from[t] = x; table.insert(q, t) end end; i += 1 end
print("reached from the crossroads", #q)
local first = {}; for _, r in outs("crossroads") do table.insert(first, r) end; print("roads out of the crossroads: " .. table.concat(first, " "))
for _, n in { "path_world_outside", "world_aftermath_1", "northern_level_two", "a16_entry", "a17_entry", "a18_entry", "a19_entry", "a20_entry", "a24_entry", "a30_entry", "a31_entry" } do if d[n] then local p, x = {}, n; while x do table.insert(p, 1, x); x = from[x] end; print(n, d[n], #p <= 40 and table.concat(p, " > ") or "") end end
-- the big roads: from each way out of the Throne to Act 16, and the shortest way through every act
local function dist(a, stop) local dd, fr, qq, k = { [a] = 1 }, {}, { a }, 1; while qq[k] do local x = qq[k]; if stop(x) and x ~= a then local p, y = {}, x; while y do table.insert(p, 1, y); y = fr[y] end; return dd[x], p end; for _, t in outs(x) do if not dd[t] then dd[t] = dd[x] + 1; fr[t] = x; table.insert(qq, t) end end; k += 1 end; return nil end
for _, hub in { "throne_deliberation", "throne_paths_open", "warden_seventeen", "the_world_rebuilt" } do for _, t in S[hub] and outs(hub) or {} do local n, p = dist(t, function(x) return x == "a16_entry" end); print("OUT", hub, "->", t, n or "never", p and table.concat(p, " > "):sub(1, 700) or "") end end
for k = 16, 40 do local a = "a" .. k .. "_"; local e = a .. "entry"; if S[e] then local n, p = dist(e, function(x) return x:sub(1, #a) ~= a end); local c = 0; for id in S do if own(id) and id:sub(1, #a) == a then c += 1 end end; print("ACT", k, "chapters", c, "shortest", n and n - 1, p and table.concat(p, " > ") or "") end end
