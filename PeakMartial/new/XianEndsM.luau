-- XianEndsM (v28 part 88): the last chapters of the stories in XianMains, for XianEnds.
local RS = game:GetService("ReplicatedStorage")
local E = {}
for id, e in pairs(require(RS:WaitForChild("XianMains", 10)).ENDS) do E[id] = { text = e.text, m = e.m, x = e.x, y = e.y, wake = e.wake, max = e.max } end
return E
