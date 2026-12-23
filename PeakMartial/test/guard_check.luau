-- the anti-cheat: honest players of every speed get through, forged saves don't
local M = require("../new/XianGuard.server-module"); local bad = 0
local function ok(c, w) if not c then bad += 1; print("FAIL " .. w) end end
local R = { reinc = function(n) return math.min(30, 5 + n), 0 end, nirvana = function(n) return math.floor(3 * 1.8 ^ n + n * 5) end }
local function G(i, x) local g = { majorRealm = i // 10, minorRealm = i % 10, spiritStones = 0, reincarnations = 0, nirvanas = 0 }; for k, v in x or {} do g[k] = v end; return g end
-- honest lives: stages every `sec` seconds, saved every `gap`
local function live(name, from, to, sec, gap, lives)
	local s = M.open(G(from, { reincarnations = lives }), 0, 1); local t, i, last, no = 0, from, 0, 0
	while i < to do t += sec; i += 1; if t - last >= gap then last = t; local y = M.judge(s, G(i, { reincarnations = lives, spiritStones = i * 1e4 }), t, 1, R); if not y then no += 1; ok(false, name .. " refused at " .. i .. " " .. s.why) break end end end
end
live("first life", 0, 299, 60, 30, 0); live("very lucky first life", 0, 80, 1.2, 30, 0); live("lucky and deep", 80, 299, 8, 30, 0); live("many lives, as fast as fingers go", 0, 300, 1.1, 30, 9); live("the same, saved late", 0, 300, 1.1, 90, 9)
-- a rebirth, and a nirvana
local s = M.open(G(52), 0, 1); ok(M.judge(s, G(0, { reincarnations = 1 }), 30, 1, R), "an honest rebirth"); ok(M.judge(s, G(9, { reincarnations = 1 }), 60, 1, R), "after it")
s = M.open(G(300, { reincarnations = 3 }), 0, 1); ok(M.judge(s, G(0, { reincarnations = 3, nirvanas = 1 }), 30, 1, R), "an honest nirvana")
s = M.open(nil, 0, 1); ok(M.judge(s, G(0), 5, 1, R), "a new player"); ok(M.judge(s, G(20, { spiritStones = 1e6 }), 6, 1, R) , "a new player's first big prize")
s = M.open(G(200), 0, 1); ok(M.judge(s, G(0), 5, 1, R), "a lost life in hard mode"); ok(M.judge(s, G(20, { spiritStones = 9e5 }), 65, 1, R), "and on")
-- forgeries
local function forge(name, from, x, idx) local s = M.open(G(from), 0, 1); local y = M.judge(s, G(idx or from, x), 30, 1, R); ok(not y, "let through: " .. name); local out; for t = 60, 150, 30 do local _, _, k = M.judge(s, G(idx or from, x), t, 1, R); out = out or k and t end; return out end
ok(forge("the last realm", 3, nil, 300) == 120, "sent home"); forge("stones", 20, { spiritStones = 1e30 }); forge("stones late", 290, { spiritStones = 1e30 }); forge("lives", 299, { reincarnations = 50 }); forge("a life from nothing", 3, { reincarnations = 1 }); forge("nirvana", 3, { nirvanas = 1 }); forge("deep jump", 100, nil, 160); forge("no realm", 3, { majorRealm = "x" })
s = M.open(G(3), 0, 1); s.free = 100; ok(M.judge(s, G(200, { spiritStones = 1e30 }), 30, 1, R), "an admin's gift"); ok(M.judge(s, G(201, { spiritStones = 1e30 }), 130, 1, R), "and after it"); s = M.open(G(5), 0, 1); M.judge(s, G(300), 5, 1, R); ok(M.judge(s, G(6), 10, 1, R), "back to the truth")
-- the most a forger can do if they go slowly and stay under every limit
local s2 = M.open(G(0), 0, 1); local t, i = 0, 0; while i < 299 do t += 5; if M.judge(s2, G(i + 1), t, 1, R) then i += 1 end end; print(("slow forger, one stage a save: %.0f min"):format(t / 60))
local c = M.clean({ talent = 1e9, karma = 0 / 0, weaponData = { mastery = 1e9 }, body = { strength = 1 / 0 }, spiritStones = "x" }); ok(c.talent == 10000 and c.karma == nil and c.weaponData.mastery == 50 and c.body.strength == 1e5 and c.spiritStones == nil, "clean")
M.owned.a = { autoBreak = true }; local sv = { gamepasses = { supremeTalent = true } }; M.passes("a", sv); ok(sv.gamepasses.autoBreak and not sv.gamepasses.supremeTalent, "passes")
print(bad == 0 and "guard_check PASS" or "guard_check FAILED " .. bad); if bad > 0 then require("@lune/process").exit(1) end
