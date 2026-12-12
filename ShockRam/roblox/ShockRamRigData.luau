-- right hand, character space (studs, HRP at 0). name|parent|kind|pivot|axis|max|pieces ; centres measured from the imported parts
local J = [[Forearm||root|1.5 0.0506 0|1 0 0|0|Sleeve Keel CoilCore HosePlugs Coil1 Coil2 Coil3 Coil4 Coil5 Coil6 Coil7 Coil8
Wrist|Forearm|ball|1.5 -1.12 0|0 0 1|0|Hand
Index_1|Wrist|hinge|1.5456 -1.648 -0.4256|0 -0.0413 0.9991|0|
Index_2|Index_1|hinge|1.3459 -1.8495 -0.439|0 -0.0413 0.9991|0|
Index_3|Index_2|hinge|1.0966 -1.8702 -0.4403|0 -0.0413 0.9991|0|
Middle_1|Wrist|hinge|1.5456 -1.648 -0.1444|0 -0.0138 0.9999|0|
Middle_2|Middle_1|hinge|1.3294 -1.8664 -0.1492|0 -0.0138 0.9999|0|
Middle_3|Middle_2|hinge|1.0596 -1.8888 -0.1497|0 -0.0138 0.9999|0|
Ring_1|Wrist|hinge|1.5456 -1.648 0.1444|0 0.0138 0.9999|0|
Ring_2|Ring_1|hinge|1.3397 -1.856 0.149|0 0.0138 0.9999|0|
Ring_3|Ring_2|hinge|1.0827 -1.8773 0.1495|0 0.0138 0.9999|0|
Little_1|Wrist|hinge|1.5456 -1.648 0.4256|0 0.0413 0.9991|0|
Little_2|Little_1|hinge|1.3685 -1.8267 0.4375|0 0.0413 0.9991|0|
Little_3|Little_2|hinge|1.1475 -1.845 0.4387|0 0.0413 0.9991|0|
Thumb_1|Wrist|hinge|1.424 -1.24 -0.456|0.7801 -0.4922 0.3863|0|
Thumb_2|Thumb_1|hinge|1.3395 -1.4019 -0.6162|0.8032 -0.2334 0.5481|0|
Thumb_3|Thumb_2|hinge|1.2745 -1.5854 -0.6463|0.8319 -0.0403 0.5535|0|
ShellRearR|Forearm|hinge|1.1048 -0.28 0.2584|0 -1 0|48|
ShellRearL|Forearm|hinge|1.1048 -0.28 -0.2584|0 1 0|48|
ShellCuffR|Forearm|hinge|1.006 -0.92 0.3496|0 -1 0|48|
ShellCuffL|Forearm|hinge|1.006 -0.92 -0.3496|0 1 0|48|
LatchRear1|ShellRearL|hinge|2.032 -0.26 -0.114|0 1 0|100|
LatchRear2|ShellRearL|hinge|2.032 -0.432 -0.114|0 1 0|100|
LatchCuff|ShellCuffL|hinge|2.1232 -0.928 -0.114|0 1 0|100|
DrumMount|ShellCuffR|weld|1.462 -0.936 1.2312|0 -1 0|0|
Drum|DrumMount|hinge|1.462 -0.936 1.2312|0 -1 0|360|
Ram1|Drum|slide|1.462 -1.032 1.425|0 -1 0|0.69|
Ram2|Drum|slide|1.6298 -1.032 1.1343|0 -1 0|0.69|
Ram3|Drum|slide|1.2942 -1.032 1.1343|0 -1 0|0.69|]]
local C = [[Coil1 1.97011 -0.62760 -0.15811
Coil2 1.73970 -0.62760 -0.47111
Coil3 1.34821 -0.62760 -0.48970
Coil4 1.04774 -0.62760 -0.24969
Coil5 1.02988 -0.62760 0.15811
Coil6 1.26030 -0.62760 0.47111
Coil7 1.65179 -0.62760 0.48970
Coil8 1.95226 -0.62760 0.24969
CoilCore 1.50000 -0.62800 0.00000
Drum 1.46200 -0.96600 1.23120
DrumMount 1.46200 -0.79085 1.10304
Hand 1.61096 -1.45450 0.00000
HosePlugs 1.48480 -0.51501 0.55980
Index_1 1.45514 -1.73427 -0.42637
Index_2 1.26385 -1.85882 -0.43898
Index_3 1.02600 -1.83265 -0.44035
Keel 1.02880 -0.59000 0.00000
LatchCuff 2.15170 -0.92800 0.00000
LatchRear1 2.06484 -0.26000 0.00000
LatchRear2 2.06562 -0.43200 0.00000
Little_1 1.46646 -1.72422 0.42596
Little_2 1.29921 -1.83533 0.43746
Little_3 1.08732 -1.81298 0.43868
Middle_1 1.44690 -1.74283 -0.14475
Middle_2 1.23812 -1.87632 -0.14908
Middle_3 0.98141 -1.84699 -0.14933
Ram1 1.46200 -1.03200 1.42500
Ram2 1.62984 -1.03200 1.13430
Ram3 1.29416 -1.03200 1.13430
Ring_1 1.45205 -1.73825 0.14472
Ring_2 1.25420 -1.86563 0.14884
Ring_3 1.00928 -1.83804 0.14909
ShellCuffL 1.58298 -0.92873 -0.39714
ShellCuffR 1.58298 -0.92873 0.39714
ShellRearL 1.58586 -0.20159 -0.35405
ShellRearR 1.58586 -0.20159 0.35405
Sleeve 1.50000 -0.58900 0.00000
Thumb_1 1.40665 -1.28618 -0.51742
Thumb_2 1.32984 -1.45255 -0.62570
Thumb_3 1.27447 -1.63940 -0.63706]]
local function nums(s: string): { number }
	local t = {}
	for w in string.gmatch(s, "%S+") do
		table.insert(t, tonumber(w) :: number)
	end
	return t
end
local joints, centres = {}, {}
for line in string.gmatch(J, "[^\n]+") do
	local f = string.split(line, "|")
	local pieces = if f[7] == "" then { f[1] } else string.split(f[7], " ")
	joints[f[1]] = { parent = if f[2] == "" then nil else f[2], kind = f[3], pivot = nums(f[4]), axis = nums(f[5]), hi = tonumber(f[6]), pieces = pieces }
end
for line in string.gmatch(C, "[^\n]+") do
	local n, rest = string.match(line, "^(%S+) (.+)$")
	centres[n :: string] = nums(rest :: string)
end
return {
	joints = joints,
	centres = centres,
	open = { Index = { 34, 42, 36 }, Middle = { 34, 42, 36 }, Ring = { 34, 42, 36 }, Little = { 34, 42, 36 }, Thumb = { 4, 14, 14 } },
	fist = { Index = { 34, 26, 36 }, Middle = { 22, 30, 36 }, Ring = { 34, 18, 36 }, Little = { 22, 26, 36 }, Thumb = { -24, 20, 20 } },
	lower_arm = { 1.50001, -0.22407, 0 },
	wrist_limit = 10,
	glow = 1.5,
}
