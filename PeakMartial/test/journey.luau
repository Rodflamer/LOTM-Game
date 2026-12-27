-- test/journey.luau (part 85): one road through the story, in play order, with what each choice led to. lune run test/journey.luau <start> <chapters> <seed>
local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local id, n, seed = process.args[1] or "crossroads", tonumber(process.args[2]) or 40, tonumber(process.args[3]) or 1
local seen = {}
for i = 1, n do local s = S[id]; if not s then print("END", id) break end; seen[id] = true
	print("\n### " .. i .. " " .. id .. " | " .. tostring(s.title) .. " | " .. tostring(s.location)); print((tostring(s.logText):gsub("\n\n", "\n")))
	local open = {}
	for _, c in s.choices or {} do if c.leadsTo and S[c.leadsTo] and not seen[c.leadsTo] and not c.gate and not c.added and not c.how and not c.web and not tostring(c.leadsTo):match("^sd_") and c.leadsTo ~= "gen_scene" then table.insert(open, c) end end
	if #open == 0 then print("-- no unseen road on; choices: " .. #(s.choices or {})) break end
	local c = open[(seed * 7 + i * seed) % #open + 1]; if seed == 0 then c = open[1] end
	print(">>> " .. tostring(c.title) .. "\n" .. tostring(c.recap or c.desc)); id = c.leadsTo end
