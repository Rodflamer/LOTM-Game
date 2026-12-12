local fs = require("@lune/fs")
local luau = require("@lune/luau")
local B = luau.load(fs.readFile("new/XianBattle.luau"))()
local function play(diff, smart, fam, mult)
	local s = B.new({ hp = 100, max = 100, atk = 20, crit = 0.04, ult = { name = "u", mult = mult or 4, charge = 100 }, rank = 1, family = fam or "pierce", regen = 0, steal = 0 }, { name = "x", hp = 120 * diff, max = 120 * diff, atk = 11 * diff })
	local n = 0
	while not s.over do
		n += 1
		if n > 300 then return "stuck", n end
		local id = "strike"
		if smart then
			if B.can(s, "ult") and s.intent ~= "heavy" then id = "ult"
			elseif s.intent == "heavy" or s.intent == "release" then id = "guard"
			elseif s.me.hp < 45 and B.can(s, "breathe") and s.intent ~= "gather" then id = "breathe"
			elseif s.intent == "guard" then id = (B.can(s, "element") and s.me.family == "pierce") and "element" or "strike"
			elseif B.can(s, "burst") then id = "burst"
			elseif B.can(s, "element") and s.me.family ~= "pierce" then id = "element"
			elseif B.can(s, "twin") then id = "twin" end
		end
		assert(B.act(s, id), id)
		assert(s.focus >= 0 and s.focus <= B.FOCUS)
	end
	return s.over, n
end
for _, d in { 0.75, 0.95, 1.2, 1.6, 2.2, 3 } do
	for _, sm in { false, true } do
		local w, r = 0, 0
		for _ = 1, 2000 do local o, n = play(d, sm); if o == "won" then w += 1 end; r += n end
		print(d, sm and "smart" or "spam", w / 20 .. "%", r / 2000)
	end
end
for _, f in { "pierce", "burn", "stun", "chill", "drain", "mend" } do local w = 0; for _ = 1, 1000 do if play(1.6, true, f) == "won" then w += 1 end end; print(f, w / 10) end
print(B.family("Mist"), B.family("Inferno Flame"), B.family("Steel"))
