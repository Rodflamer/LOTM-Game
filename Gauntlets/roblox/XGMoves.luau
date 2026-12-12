-- ReplicatedStorage.EmberGauntlets.XGMoves (2026-11-21): the X-Gloves v4 moveset (Gauntlets/X-GLOVES_MOVESET_V4.md),
-- shared by the server (rules) and the client (key binds, the move panel, charge bars).
--   key      keyboard key           id    move id (server MOVES[id], client FX[id])
--   cd       cooldown (s)           charge {min, max} seconds: HOLD to charge, release to fire (more charge = stronger)
--   hold     held move (Q guard): begin on press, end on release
--   anim     the pose while charging / holding
-- Every move has an AIR variant (the server picks it when you are flying or airborne).
local M = {}
M.STATES = { "base", "dw", "udw" }
-- 2026-11-24 (user: "make sure each mode has accurate moves"): every move is one of Tsuna's own techniques. base = the X-Gloves,
-- dw = Hyper Dying Will Mode with the Vongola Gear (XX-Burner, Mitena, Mantello, X-Cannon, Oath Flame), udw = Ultimate Dying Will
-- (the Hyper Dying Will techniques with the whole body engulfed). Removed as not his: Harmony-less stomps, Sky Pillar, Eruption, Barrage.
M.LIST = {
	base = {
		{ key = "Z", id = "XBurner", name = "X-Burner", air = "X-Burner Air", cd = 9, charge = { 0.3, 2.5 }, anim = "ChargeFwd" },
		{ key = "X", id = "Axle", name = "Burning Axle", air = "Burning Axle", cd = 6, charge = { 0.2, 1.5 }, anim = "ChargeFist" },
		{ key = "C", id = "SkyStep", name = "Flame Propulsion", air = "Flame Propulsion", cd = 1.1 },
		{ key = "V", id = "Zero", name = "Zero Point Breakthrough: First Edition", air = "Zero Point Breakthrough: First Edition", cd = 10, charge = { 0.2, 1.6 }, anim = "ChargeSeal" },
		{ key = "Q", id = "SkyGuard", name = "X Guard (flame shield)", air = "X Guard (flame shield)", cd = 3, hold = true, anim = "Guard" },
		{ key = "E", id = "Pulse", name = "Sky Harmony", air = "Sky Harmony", cd = 7, charge = { 0.2, 1.8 }, anim = "ChargePulse" },
		{ key = "R", id = "FPunch", name = "Flame-Enhanced Punch", air = "Flame-Enhanced Punch", cd = 4, charge = { 0.15, 1.2 }, anim = "ChargeFist" },
		{ key = "T", id = "Rise", name = "Thruster Uppercut", air = "Thruster Dive", cd = 8, charge = { 0.15, 1.2 }, anim = "ChargeUpper" },
		{ key = "G", id = "XStream", name = "X-Stream", air = "X-Stream", cd = 9, charge = { 0.2, 1.4 }, anim = "ChargeLow" },
		{ key = "H", id = "Absorb", name = "Zero Point Breakthrough: Revised", air = "Zero Point Breakthrough: Revised", cd = 12 },
	},
	dw = {
		{ key = "Z", id = "TwinBurner", name = "XX-Burner", air = "XX-Burner Air", cd = 12, charge = { 0.5, 3 }, anim = "ChargeX" },
		{ key = "X", id = "BigBang", name = "Big Bang Axle", air = "Big Bang Axle", cd = 8, charge = { 0.2, 1.6 }, anim = "ChargeFist" },
		{ key = "C", id = "HyperStream", name = "Hyper X-Stream", air = "Hyper X-Stream", cd = 10, charge = { 0.2, 1.6 }, anim = "ChargeLow" },
		{ key = "V", id = "Nova", name = "Mitena di Vongola Primo", air = "Mitena di Vongola Primo", cd = 11, charge = { 0.3, 1.8 }, anim = "ChargeFist" },
		{ key = "Q", id = "Mantle", name = "Mantello di Vongola Primo", air = "Mantello di Vongola Primo", cd = 14 },
		{ key = "E", id = "Overdrive", name = "Cambio Forma: Attack", air = "Cambio Forma: Attack", cd = 15 },
		{ key = "R", id = "XCannon", name = "X-Cannon", air = "X-Cannon", cd = 7, charge = { 0.2, 1.4 }, anim = "ChargeGrip" },
		{ key = "T", id = "ZeroDW", name = "Zero Point Breakthrough: First Edition", air = "Zero Point Breakthrough: First Edition", cd = 10, charge = { 0.2, 1.6 }, anim = "ChargeSeal" },
		{ key = "G", id = "AbsorbDW", name = "Zero Point Breakthrough: Revised", air = "Zero Point Breakthrough: Revised", cd = 12 },
		{ key = "H", id = "Condensed", name = "Condensed X-Burner", air = "Condensed X-Burner", cd = 9, charge = { 0.3, 2 }, anim = "ChargeFwd" },
		{ key = "Y", id = "Oath", name = "Oath Flame", air = "Oath Flame", cd = 30 },
	},
	udw = {
		{ key = "Z", id = "UBurner", name = "X-Burner", air = "X-Burner Air", cd = 9, charge = { 0.3, 2.5 }, anim = "ChargeFwd" },
		{ key = "X", id = "UAxle", name = "Burning Axle", air = "Burning Axle", cd = 8, charge = { 0.2, 1.6 }, anim = "ChargeFist" },
		{ key = "C", id = "Rush", name = "Flame Flight Rush", air = "Flame Flight Rush", cd = 10 },
		{ key = "V", id = "UZero", name = "Zero Point Breakthrough: First Edition", air = "Zero Point Breakthrough: First Edition", cd = 12, charge = { 0.2, 1.6 }, anim = "ChargeSeal" },
		{ key = "Q", id = "URevised", name = "Zero Point Breakthrough: Revised", air = "Zero Point Breakthrough: Revised", cd = 12 },
		{ key = "E", id = "Intuition", name = "Hyper Intuition", air = "Hyper Intuition", cd = 14 },
		{ key = "R", id = "UPunch", name = "Flame-Enhanced Punch", air = "Flame-Enhanced Punch", cd = 5, charge = { 0.15, 1.2 }, anim = "ChargeFist" },
		{ key = "T", id = "UTwin", name = "XX-Burner", air = "XX-Burner Air", cd = 14, charge = { 0.5, 3 }, anim = "ChargeX" },
		{ key = "G", id = "UStream", name = "Hyper X-Stream", air = "Hyper X-Stream", cd = 11, charge = { 0.2, 1.6 }, anim = "ChargeLow" },
		{ key = "H", id = "UCondensed", name = "Condensed X-Burner", air = "Condensed X-Burner", cd = 10, charge = { 0.3, 2 }, anim = "ChargeFwd" },
	},
}
-- 2026-11-23 TESTING (user): every move has a 1 second cooldown. Set TEST_CD = nil to go back to the cd written above.
local TEST_CD = 1
-- 2026-11-23: the stance each move charges in (it now leads straight into the move's own pose)
local CHARGE = { Axle = "ChargeFist", BigBang = "ChargeFist", Nova = "ChargeFist", Zero = "ChargeSeal", Pulse = "ChargePulse", Rise = "ChargeUpper", RisingSun = "ChargeUpper",
	Stomp = "ChargeUp", Eruption = "ChargeUp", TwinBurner = "ChargeX", Volley = "ChargeBoth" }
for _, list in pairs(M.LIST) do for _, d in ipairs(list) do
	d.cdReal = d.cd; if TEST_CD then d.cd = TEST_CD end
	d.anim = CHARGE[d.id] or d.anim
end end
M.BY_ID = {}
for st, list in pairs(M.LIST) do for i, d in ipairs(list) do d.state = st; d.order = i; M.BY_ID[d.id] = d end end
-- state attribute on the character: XGState = "base" | "dw" | "udw"
return M
