-- test/descs.luau: what each choice says came of it, act by act (lune run test/descs.luau 1 5). For reading, not a check
local fs, luau = require("@lune/fs"), require("@lune/luau")
local args = require("@lune/process").args
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', '__files')
local files = require("./storyfiles")
local genv = { __files = files, require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8", "warn", "typeof", "coroutine", "buffer", "vector" } do genv[k] = getfenv and getfenv()[k] or nil end
local STEPS = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local ids = {}; for id, s in STEPS do if tonumber(s.act) and tonumber(s.act) >= tonumber(args[1]) and tonumber(s.act) <= tonumber(args[2]) or args[1] == "0" and not s.act then table.insert(ids, id) end end
table.sort(ids)
for _, id in ids do local s = STEPS[id]; local out = {}
	for _, c in s.choices or {} do if not c.side and not c.realmLore and not c.how and not c.added and not c.pers and not c.web and not c.genEntry and not c.told and not c.cross and not s.deep then table.insert(out, "  " .. tostring(c.title) .. " :: " .. tostring(c.desc) .. (c.recap and c.recap ~= c.desc and " || " .. c.recap or "")) end end
	if #out > 0 and not s.arcTitle then print("#" .. id .. " a" .. tostring(s.act)); print(table.concat(out, "\n")) end
end
