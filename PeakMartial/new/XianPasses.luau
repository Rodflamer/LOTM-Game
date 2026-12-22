-- XianPasses (v22): every game pass in one list, read by the server (ownership) and the client (store, effects).
-- kind: "qol" = sold, quality of life. "retired" = no longer sold, still honoured for anyone who bought it.
-- "donate" = donation pass: a title, and the amount counts on the donor board. Nothing here buys story progress.
local P = {}
P.LIST = {
	{ id = 1746843229, key = "autoCultivate", kind = "qol", name = "Auto Cultivate", desc = "Cultivates for you, even while you are in other tabs.", col = { 255, 200, 50 } },
	{ id = 0, key = "autoBreak", kind = "qol", name = "Auto Breakthrough", desc = "Faces every breakthrough for you as soon as you are ready. Same chance as doing it by hand.", col = { 190, 170, 255 } },          -- part 54: paste the pass id here once it exists on Roblox; 0 shows "Soon"
	{ id = 2129930470, key = "secondThoughts", kind = "qol", name = "Second Thoughts", desc = "Once a day, undo your last story choice and choose again.", col = { 150, 200, 255 } },
	{ id = 2129326476, key = "diligentHands", kind = "qol", name = "Diligent Hands", desc = "Loop actions start by themselves, and the next one begins when one is done.", col = { 80, 210, 145 } },
	{ id = 1761394484, key = "chosenTalent", kind = "retired", name = "Chosen Talent", desc = "Doubles what your talent does." },
	{ id = 1760248482, key = "supremeTalent", kind = "retired", name = "Supreme Talent", desc = "Quadruples what your talent does." },
	{ id = 1761244458, key = "doubleSS", kind = "retired", name = "Spirit Stone Mine", desc = "Spirit Stone income is doubled." },
	{ id = 1760152499, key = "qiSurge", kind = "retired", name = "Qi Surge", desc = "Five times the Qi for 15 minutes, once each time you join." },
	{ id = 1761364454, key = "don10", kind = "donate", amount = 10, name = "Small Offering", title = "Offering-Giver" },
	{ id = 1759660514, key = "don50", kind = "donate", amount = 50, name = "Spirit Donation", title = "Spirit Donor" },
	{ id = 1760326502, key = "don100", kind = "donate", amount = 100, name = "Cultivator's Gift", title = "Benefactor" },
	{ id = 1760668491, key = "don500", kind = "donate", amount = 500, name = "Celestial Patron", title = "Celestial Patron" },
	{ id = 2132114365, key = "don1000", kind = "donate", amount = 1000, name = "Immortal Patron", title = "Immortal Patron" },
}
function P.byId(id) for _, p in ipairs(P.LIST) do if p.id ~= 0 and p.id == id then return p end end end
function P.byKey(k) for _, p in ipairs(P.LIST) do if p.key == k then return p end end end
-- the highest donation title a player owns, or nil
function P.titleOf(set)
	local best
	for _, p in ipairs(P.LIST) do if p.kind == "donate" and set and set[p.key] and (not best or p.amount > best.amount) then best = p end end
	return best and best.title or nil
end
return P
