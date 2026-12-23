local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
-- test/lookup.luau (part 76): the whole of the opening, every way through it, remembering what you already know.
-- Once the game has answered you, been looked up, or handed back a refund, no choice may act surprised that something is odd.
local DENY = { "who said that", "it's a bug", "a voice line", "reads your files", "wasn't a bug", "typing mistake" }
local bad, done, ends, seen = 0, {}, 0, {}
local function no(x) bad += 1; print("BAD", x) end
local function walk(id, know, path)
	if id == "meet_xian" then ends += 1; return end
	local k = id .. (know and "+" or "-"); if path[k] then return no("loop " .. id) end; if done[k] then return end; done[k] = true; seen[id] = know and "knows" or seen[id] or "-"
	local s = S[id]; if not s then return no("no chapter " .. id) end
	local p = table.clone(path); p[k] = true
	local t = {}
	for _, c in s.choices or {} do local l = tostring(c.title):lower()
		if t[l] then no("twice in " .. id .. ": " .. l) end; t[l] = true
		if know then for _, d in DENY do if l:find(d, 1, true) then no(id .. ": " .. l) end end end
		walk(c.leadsTo, know or c.leadsTo == "pm_pro_boot_looked" or c.leadsTo == "pm_pro_refund" or c.flag == "pro_typed", p) end
	if know and (id == "pm_pro_voice" or id == "pm_pro_unplug" or id == "pm_pro_white_tub") then no("only for somebody who doesn't know: " .. id) end
end
walk("pregame", false, {})
for _, id in { "pm_pro_look", "pm_pro_refund", "pm_pro_again", "pm_pro_asked", "pm_pro_voice", "pm_pro_unplug", "pm_pro_rid_angry", "pm_pro_ask_hard" } do if not seen[id] then no("can't be reached: " .. id) end end
if S.meet_xian.logText:find("I asked you a question", 1, true) then no("meet_xian") end
local n = 0; for id, w in seen do n += 1 end
print("chapters", n, "ways out", ends, bad == 0 and "lookup PASS" or "lookup FAIL " .. bad)
