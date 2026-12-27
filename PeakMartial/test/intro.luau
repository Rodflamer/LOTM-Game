-- test/intro.luau (part 84): can you meet a person's name before anybody has told you who they are? lune run test/intro.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
-- name -> words that count as saying who they are, in the same chapter
local WHO = { Halden = { "Halden, the monk", "only Halden" }, Vesh = { "Vesh Carrow", "Vesh doesn't walk" }, Yezi = { '"Yezi," says the Sect Heir', "Yezi is three steps" },
	Ivo = { "That's the Cook", "who does the cooking", "in from the kitchen" }, Harrow = { "Harrow's the Scout", "meant to be scouting" }, Ninglu = { "who's the Copyist", "Ninglu, the Copyist", "copied it out" },
	Scout = { "The Hunter sent her", "the Hunter sent you", "on loan from the Hunter", "who isn't one of them" }, Copyist = { "the Sect Heir's cousin", "asked not to be guessed at" }, Cook = { "from the Monk's temple", "That's the Cook" },
	Oswin = { "lay brother" }, Tansy = { "ratcatcher", "catches rats" }, Minru = { "gravestones" }, Bracken = { "who does roofs" }, Ketta = { "handcart", "carter called Ketta" } }
local START = { "crossroads" }
local names = {}; for n in WHO do table.insert(names, n) end; table.sort(names)
local total = 0
for _, n in names do
	local function says(id) local t = tostring(S[id].logText); for _, w in WHO[n] do if t:find(w, 1, true) then return true end end end
	local from, q, bad = { crossroads = "" }, { "crossroads" }, {}
	local i = 1
	while q[i] do local id = q[i]; i += 1; local s = S[id]
		if s.location == "eastern_valley" and id ~= "arr_east" and says("arr_east") then continue end          -- the first time you come into the valley, arr_east is told in front of it (XianArrivals)
		if says(id) then continue end
		if tostring(s.logText):find("%f[%w]" .. n .. "%f[%W]") then local p = {}; local x = id; while x ~= "" and #p < 4 do table.insert(p, x); x = from[x] end; table.insert(bad, table.concat(p, " < ")); continue end
		for _, c in s.choices or {} do local r = tostring(c.recap or c.desc)
			local told = false; for _, w in WHO[n] do if r:find(w, 1, true) then told = true end end
			if told then continue end
			if r:find("%f[%w]" .. n .. "%f[%W]") or tostring(c.title):find("%f[%w]" .. n .. "%f[%W]") then table.insert(bad, id .. " [choice: " .. tostring(c.title):sub(1, 50) .. "]") end
			if c.leadsTo and S[c.leadsTo] and not from[c.leadsTo] then from[c.leadsTo] = id; table.insert(q, c.leadsTo) end end end
	total += #bad; print("== " .. n .. " reached " .. #q .. " unintroduced " .. #bad); for _, b in bad do print("   " .. b) end end
print(total == 0 and "PASS" or "OPEN " .. total)
