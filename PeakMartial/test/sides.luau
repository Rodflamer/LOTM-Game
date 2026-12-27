-- test/sides.luau (part 87): every side road told by hand is reached from its own chapter, plays wherever it is, and comes back to the road. lune run test/sides.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local n, bad = 0, 0; local function no(id, w) print("BAD", id, w); bad += 1 end
for _, f in fs.readDir("new") do if f:match("^XianBeats%d+%.luau$") then local t = fs.readFile("new/" .. f); local at = t:find("\nB._side = {", 1, true); if at then
	for id in t:sub(at):gmatch("\n\t([%w_]+) = { \"") do n += 1; local s, p = S[id], S[(id:gsub("_way$", ""))]
		if not s or not s.ownSide then no(id, "not placed") continue end
		if not t:find("\nB." .. id .. " = [[", 1, true) then no(id, "no text") end
		local from = false; for _, c in p.choices do if c.leadsTo == id then from = true; if c.recap == nil or c.filler and not c.told then no(id, "led to by a stock choice") end end end; if not from then no(id, "nothing leads here") end
		if #s.choices < 3 then no(id, "choices") end; for _, c in s.choices do if not S[c.leadsTo] or S[c.leadsTo].detour then no(id, "goes on to " .. tostring(c.leadsTo)) end end
	end end end end
print("side roads told by hand", n, "bad", bad, bad == 0 and n > 0 and "PASS" or "FAIL")
