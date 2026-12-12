local V = require("../new/XianVoice")
local Core = require("../new/XianCore") local L = require("../new/XianLife") L.attach(Core) Core.Life = L
local seen = {}
for r = 0, 30 do assert(V.lines[r] and #V.lines[r] == 20, "realm " .. r .. " " .. #(V.lines[r] or {})) for _, s in V.lines[r] do assert(#s > 5 and not seen[s], s) seen[s] = 1 end end
local a, b = {}, {} for _ = 1, 60 do local x = V.next(3) assert(x) a[x] = (a[x] or 0) + 1 end for _, n in a do assert(n == 3) end
-- house
local G = { spiritStones = 1e16, majorRealm = 30, path = "human", abode = { level = 1, up = { meditation = 5 } }, reincarnations = 0, pathsExperienced = { "beast", "demon", "human", "architect", "weaver" }, body = {}, alchemy = { ingredients = {} } }
assert(L.migrateHouse(G) > 0 and next(G.abode.up) == nil and L.migrateHouse(G) == 0)
local ids = {} for h, l in L.UPS do assert(#l == 5) for _, u in l do assert(not ids[u[1]], u[1]) ids[u[1]] = 1 assert(L.STATN[u[4]], u[4]) end end
assert(not L.canUp(G, "thund") and L.buyUp(G, "mat") and not L.buyUp(G, "mat"))
G.abode.level = 10 for id in ids do L.buyUp(G, id) end
for s in L.STATN do io = L.houseBonus(G, s) assert(io > 0, s) end print("house qi", L.houseBonus(G, "qi"), "hp", L.houseBonus(G, "hp"), "brk", L.houseBonus(G, "brk"))
-- hybrids
local n = 0 for k, h in L.HYBRIDS do n += 1 assert(#h.nodes == 3) for _, p in h.paths do assert(L.PB[p]) end assert(table.concat(h.paths, "_") == k) end assert(n == 26, n)
assert(#L.options(G) == 26)
for k in L.HYBRIDS do G.hybridPath = k G.hybridLevel = 0 G.hybridData = nil for _ = 1, 400 do L.feedLowest(G) end assert(G.hybridLevel == 30, k .. G.hybridLevel) end
G.hybridPath = "beast_demon" G.hybridData = { a = 4, b = 3 } assert(L.hyData(G).beast == 4)
for _, k in { "beast_demon", "architect_beast_demon", "architect_beast_demon_human_weaver" } do G.hybridPath = k G.hybridLevel = 30 print(k, L.hyQi(G), "atk", L.hyB(G, "atk"), L.hyText(G, L.HYBRIDS[k])) end
-- constitutions
G.karma = 0 local new = L.conCheck(G) print("constitutions", #L.CON, "met at once", #new) for _, c in L.CON do assert(Core.rank(c[3]) > 0) assert(L.conText(c, 1) ~= "") end
G.alchemy.ingredients["Spirit Herb"] = 500 local id = new[1][1] assert(L.temper(G, id)) assert(G.conData.own[id] == 2)
-- forest
local f = L.forest(G) assert(f.e == 30 and L.spend(G, 5) and L.forest(G).e == 25)
for w = 1, 8 do L.herb(G, w, 20) end local got = {} for _ = 1, 3000 do local p = L.track(G, 8) got[p[3]] = (got[p[3]] or 0) + 1 end local o = {} for _, r in Core.RARITIES do table.insert(o, r .. " " .. (got[r] or 0) / 30) end print("wood 8", table.concat(o, " "))
for _ = 1, 400 do L.catch(G, L.track(G, 1 + math.random(0, 7)), 2) end local c = 0 for _ in f.pets do c += 1 end print("pets", c, #L.PETS, "out", #f.out)
assert(#L.petItems(G) == 3 and #Core.loadout(G) >= 3) G.alchemy.ingredients["Dragon Tear"] = 5 assert(L.feedPet(G, f.out[1], "Dragon Tear"))
for m = 0, 30, 5 do print(m, "hp", Core.fmt(Core.hpBase(m, 0)), Core.fmt(Core.hpBase(m, 9)), "atk", Core.fmt(Core.atkBase(m, 0)), Core.fmt(Core.atkBase(m, 9)), "qi", Core.fmt(Core.qiNeed(m, 0)), "target", math.floor(Core.clickTarget(m))) end
