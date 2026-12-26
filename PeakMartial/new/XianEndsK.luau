-- XianEndsK (v28 part 81): the last chapters of the dragon, the ember bird, the white tiger and the fox, for XianEnds. The words are with the rest of each story, in XianKinA and XianKinB.
local RS = game:GetService("ReplicatedStorage")
local E = {}
for _, k in pairs(require(RS:WaitForChild("XianKin", 10)).K) do for id, e in pairs(k.ends) do E[id] = { text = e.text, m = e.m, x = e.x, y = e.y, wake = e.wake } end end
return E
