-- recast/recast.luau (part 79): the three old companions leave the story. Reads recast/aNN.txt and writes new/XianBeats48 and up. lune run recast/recast.luau
-- !map act Old=New;...   renames in every chapter of the act (act "-": only the chapters named in the file) | @chapter ~New Title | -old line(s) +new line(s) (after the renames) | =start of a choice's title|new title|new result
local fs, luau = require("@lune/fs"), require("@lune/luau")
for i = 48, 55 do local p = "new/XianBeats" .. i .. ".luau"; if fs.isFile(p) then fs.removeFile(p) end end          -- three files: one would be past what a script may hold
local src = fs.readFile("test/peek.luau"):gsub("for _, id in require%b()%.args do.*$", "") .. "\nreturn STEPS"
src = src:gsub('require%("%./storyfiles"%)', "__files")
local genv = { __files = require("../test/storyfiles"), require = function(p) return require(p) end }
for _, k in { "math", "string", "table", "pairs", "ipairs", "next", "type", "tostring", "tonumber", "pcall", "select", "print", "assert", "error", "setmetatable", "bit32", "os", "utf8" } do genv[k] = getfenv()[k] end
local S = luau.load(src, { debugName = "peek", environment = genv, injectGlobals = true })()
local out, bad, used = {}, 0, 0
local came, titles, npcs, hows = {}, {}, {}, {}
local function word(t, a, b) return (t:gsub("%f[%w]" .. a .. "%f[%W]", b)) end
local function q(s) return string.format("%q", s):gsub("\\\n", "\\n") end
local files = {}; for _, f in fs.readDir("recast") do if f:match("%.txt$") then table.insert(files, f) end end; table.sort(files)
local cut          -- part 87: zNN_*.txt go into a module of their own, so a new batch leaves the others as they are
for _, f in files do
	if f:sub(1, 1) == "z" and not cut then cut = #came end
	local raw = fs.readFile("recast/" .. f):gsub("\r", ""); local act, map, ed, cur, mode = nil, {}, {}, nil, nil
	for line in (raw .. "\n"):gmatch("(.-)\n") do
		local c = line:sub(1, 1)
		if line:sub(1, 5) == "!ids " then for id in line:sub(6):gmatch("%S+") do ed[id] = ed[id] or { subs = {}, ch = {} } end; mode = nil          -- part 83: chapters that only need the names changed
		elseif c == "!" then local a, m = line:match("^!map (%S+) (.+)$"); act = a; for x, y in m:gmatch("([^=;]+)=([^;]+)") do table.insert(map, { x, y }) end; mode = nil
		elseif c == "@" then local id, t = line:match("^@(%S+)%s*~?(.*)$"); cur = ed[id] or { subs = {}, ch = {} }; if t ~= "" then cur.title = t end; ed[id] = cur; mode = nil
		elseif c == "-" then mode = { line:sub(2) }; table.insert(cur.subs, mode)
		elseif c == "+" then mode[2] = line:sub(2)
		elseif c == "=" then local a, b, r = line:match("^=([^|]*)|([^|]*)|(.*)$"); assert(a, line); table.insert(cur.ch, { a, b, r }); mode = nil
		elseif c == "*" then mode = { line:sub(2) }; cur.full = mode          -- part 83: the whole chapter, told again
		elseif mode then local k = mode[2] and 2 or 1; mode[k] ..= "\n" .. line end
	end
	for id, e in ed do if not S[id] then print("NO CHAPTER", id); bad += 1 end; for _, s in e.subs do s[1] = s[1]:gsub("\n+$", ""); s[2] = (s[2] or ""):gsub("\n+$", "") end end
	local ids = {}; for id in S do if act == "-" and ed[id] or id:sub(1, #act + 1) == act .. "_" then table.insert(ids, id) end end; table.sort(ids)
	for _, id in ids do local s, e = S[id], ed[id]; if type(s.logText) ~= "string" then continue end
		local t = s.logText; for _, m in map do t = word(t, m[1], m[2]) end
		if e and e.full then t = e.full[1]:gsub("\n+$", "") end
		for _, x in e and e.subs or {} do local i, j = t:find(x[1], 1, true); if not i then print("NOT FOUND", id, x[1]:sub(1, 90)); bad += 1 elseif t:find(x[1], j + 1, true) then print("TWICE", id, x[1]:sub(1, 60)); bad += 1 else t = t:sub(1, i - 1) .. x[2] .. t:sub(j + 1); used += 1 end end
		if t ~= s.logText then assert(not t:find("]]", 1, true)); table.insert(out, "B." .. id .. " = [[" .. t .. "]]\n") end
		local l, hw, hn, own = {}, {}, 0, false; local hit = {}
		for _, c in s.choices or {} do local tt, r = tostring(c.title), tostring(c.recap or c.desc or ""); local nt, nr = tt, r
			for _, m in map do nt, nr = word(nt, m[1], m[2]), word(nr, m[1], m[2]) end
			for k, x in e and e.ch or {} do if tt:sub(1, #x[1]) == x[1] then hit[k] = true; if x[2] ~= "" then nt = x[2] end; if x[3] ~= "" then nr = x[3] end end end
			if c.how then hn += 1; if nt ~= tt and nr ~= r then own = true; hw[hn] = "{ " .. q(nt) .. ", " .. q(nr) .. ", " .. tostring(c.karma or 0) .. " }" else hw[hn] = "false" end; continue end          -- part 87: how you walk on, told for this chapter
			if nt ~= tt or nr ~= r then table.insert(l, "{ " .. q(tt) .. ", " .. q(nr) .. (nt ~= tt and ", " .. q(nt) or "") .. " }") end end
		for k, x in e and e.ch or {} do if not hit[k] then print("NO CHOICE", id, x[1]); bad += 1 end end
		if #l > 0 then table.insert(came, "\t" .. id .. " = { " .. table.concat(l, ", ") .. " }") end
		if own then table.insert(hows, "\t" .. id .. " = { " .. table.concat(hw, ", ") .. " }") end
		local was = tostring(s.branchName or s.title)          -- the title a player sees
		local ti = e and e.title or was; if not (e and e.title) then for _, m in map do ti = word(ti, m[1], m[2]) end end
		if s.npc then local w = s.npc; for _, m in map do w = word(w, m[1], m[2]) end; if w ~= s.npc then table.insert(npcs, "\t" .. id .. " = " .. q(w)) end end          -- who you spoke with
		local old = false; for _, k in { "title", "logTitle" } do for _, m in map do if type(s[k]) == "string" and word(s[k], m[1], m[2]) ~= s[k] then old = true end end end          -- part 86: the name the story log keeps
		if ti ~= was or old then table.insert(titles, "\t" .. id .. " = " .. q(ti)) end end end
local HEAD = "-- XianBeats%d (part 79): nobody walks with you. Every place has its own people, met there and left there. Made by recast/recast.luau from recast/*.txt: change those, not this\nlocal B = {}\n\n"
local own = {}; if cut then for i = cut + 1, #came do table.insert(own, came[i]) end; for i = #came, cut + 1, -1 do table.remove(came, i) end end
local tail = "B._title = {\n" .. table.concat(titles, ",\n") .. ",\n}\n\nB._npc = {\n" .. table.concat(npcs, ",\n") .. ",\n}\n\nB._came = {\n" .. table.concat(came, ",\n") .. ",\n}\n"
local parts, cur = {}, { 0 }; local size = 0
for _, t in out do if size + #t > 140000 then table.insert(parts, cur); cur = { 0 }; size = 0 end; table.insert(cur, t); size += #t end; table.insert(parts, cur)
if size + #tail > 180000 then table.insert(parts, { 0 }) end; table.insert(parts[#parts], tail)
if #own + #hows > 0 then table.insert(parts, { 0, "B._came = {\n" .. table.concat(own, ",\n") .. ",\n}\n\nB._how = {\n" .. table.concat(hows, ",\n") .. ",\n}\n" }) end
assert(#parts <= 8, "too many parts")
for i, p in parts do table.remove(p, 1); local t = HEAD:format(47 + i) .. table.concat(p, "\n") .. "\nreturn B\n"; fs.writeFile("new/XianBeats" .. (47 + i) .. ".luau", t); print("XianBeats" .. (47 + i), #t) end
print("edits", used, "problems", bad)
