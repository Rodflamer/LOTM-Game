-- which chapters can an arrival come in front of, and from where?  lune run test/arrive_before.luau
local process = require("@lune/process")
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("./storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local fsx = require("@lune/fs")
local W = { stonegate = { "stonegate" }, sealed = { "sealed_throne_gate", "sealed_throne_interior" }, shattered = { "shattered_waystone" }, dark = { "dark_ravine" }, northern = { "northern_cave" }, formation = { "formation" }, cold = { "cold_peak" }, abandoned = { "abandoned_village" }, sect = { "sect_warzone" }, ironveil = { "ironveil" }, mountain = { "mountain_temple" }, demon = { "demon_market" }, cursed = { "cursed_village" }, ninefold = { "ninefold" } }
local function at(l) l = tostring(l or "") for k, ps in W do for _, p in ps do if l:sub(1, #p) == p then return k end end end end
local par = {}
for id, s in S do for _, c in s.choices or {} do local t = c.leadsTo; if t and S[t] then par[t] = par[t] or {}; par[t][id] = true end end end
local out = {}
for id, s in S do
	local k = at(s.location)
	if k and not (s.ending or s.crossroads or s.arcTitle or s.arrival or s.skipDetour or s.returning or s.isHub or id:match("_arrive$") or id:match("_path$")) then
		local from = {}
		for p in par[id] or {} do if at(S[p].location) ~= k then table.insert(from, p) end end
		if #from > 0 then table.sort(from); out[k] = out[k] or {}; table.insert(out[k], id .. " (" .. tostring(s.title) .. ") <- " .. table.concat(from, ","):sub(1, 110)) end
	end
end
for k, l in out do print("== " .. k .. " " .. #l); table.sort(l); for i, x in l do if i <= 14 then print("  " .. x) end end end
