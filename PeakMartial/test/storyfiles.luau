-- every XianStory module in the repo (src/ and new/), oldest number first; new/ wins if a file is in both
local fs = require("@lune/fs")
return function()
	local at = {}
	for _, dir in { "src", "new" } do for _, f in fs.readDir(dir) do
		local n = f:match("^XianStory(%d*)%.luau$")
		if n then at[tonumber(n) or 1] = dir .. "/" .. f end
	end end
	local nums, out = {}, {}
	for n in at do table.insert(nums, n) end
	table.sort(nums)
	for _, n in nums do table.insert(out, at[n]) end
	return out
end
