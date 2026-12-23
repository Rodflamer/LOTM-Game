-- Walks the main road breadth first and prints each chapter with what it leads to: lune run test/spine.luau <start> [depth]
local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local start, max = process.args[1] or "crossroads", tonumber(process.args[2]) or 40
local seen, q, i = { [start] = 0 }, { start }, 1
while q[i] do
	local id = q[i] i += 1
	local out, had = {}, {}
	for _, c in S[id] and S[id].choices or {} do
		local n = c.leadsTo
		if n and S[n] and not c.side and not c.genEntry and not n:match("^gen") and not n:match("^sd_") then
			if not had[n] then had[n] = true table.insert(out, n) end
			if not seen[n] and seen[id] < max then seen[n] = seen[id] + 1 table.insert(q, n) end
		end
	end
	print(seen[id], id, "->", table.concat(out, " "))
end
