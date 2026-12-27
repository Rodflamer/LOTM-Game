-- test/old_names.luau (part 86): Shan, Riv and Bai Feng are gone (Qing Shan the woodcutter and Widow Shan of the orchard are other people): not in any title, log title, text, choice or result a player can read. lune run test/old_names.luau
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local n, bad = 0, 0
local function look(id, k, t) if type(t) ~= "string" then return end; t = t:gsub("Qing Shan", ""):gsub("Widow Shan", ""); for _, w in { "Shan", "Riv", "Bai Feng" } do local i = t:find("%f[%w]" .. w .. "%f[%W]"); if i then bad += 1; print("FAIL", id, k, t:sub(math.max(1, i - 40), i + 60)) end end end
for id, s in S do n += 1; for _, k in { "title", "branchName", "logTitle", "arcTitle", "logText", "npc" } do look(id, k, s[k]) end
	for _, c in s.choices or {} do look(id, "choice", c.title); look(id, "result", c.recap or c.desc) end end
print(bad == 0 and "PASS" or "FAIL", n .. " chapters", bad .. " bad")
