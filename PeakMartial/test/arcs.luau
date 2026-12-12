local A = require("../new/XianArcs")
local n, bad, ch, inc = 0, {}, 0, {}
for id, s in A.STEPS do n += 1 for _, c in s.choices do ch += 1 if c.leadsTo ~= "__return" then if not A.STEPS[c.leadsTo] then table.insert(bad, id .. "->" .. c.leadsTo) end inc[c.leadsTo] = true end end if #s.choices == 0 then table.insert(bad, "dead " .. id) end end
local starts = {} for _, a in A.list do starts[a.start] = true end
for id in A.STEPS do if not inc[id] and not starts[id] then table.insert(bad, "orphan " .. id) end end
print(#A.list, "arcs", n, "nodes", ch, "choices", table.concat(bad, " "))
