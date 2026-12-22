-- XianMix (v23): every chapter that asks for a choice offers a real spread of them.
--   * at least one good, one neutral and one dark choice, and at least four in all
--   * an added choice walks the same road as the written choice nearest to it in karma (same flags, requirements, return)
--   * some added choices need strength: XianPower (installed after this) greys them out for a weak cultivator
local M = {}
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end
M.MIN = 4

M.POOL = {
good = {
	{ "Make sure the frightened ones get out first", "You stand at the door until the last of them is through." },
	{ "Give back what isn't yours to keep", "It would have been easy to keep it. That's why you give it back." },
	{ "Tell the truth, even though it costs you", "The lie would have been simpler. You don't tell it." },
	{ "Forgive the one who wronged you", "Not for them. So you can stop carrying it." },
	{ "Carry the wounded one yourself", "They are heavier than they look. You don't put them down." },
	{ "Pay the debt nobody is collecting", "You owe it. That's enough." },
	{ "Offer your hand to the one nobody trusts", "Someone has to go first." },
	{ "Spend your Qi to heal instead of to fight", "It leaves you weaker. It leaves them alive." },
	{ "Take the blame so the young one doesn't have to", "They'll never know. You will." },
	{ "Stop and help, even though you're in a hurry", "The road will still be there. They might not." },
	{ "Stand against them to protect the ones who can't", "You are the only thing between them and the harm." },
	{ "Defend the village, whatever it costs", "Walls of wood, a handful of farmers, and you." },
	{ "Free them, all of them, not just the useful ones", "Every lock. Every chain. It takes all night." },
	{ "Share your teacher's secret with someone who needs it", "Knowledge that is hoarded rots. You let it breathe." },
	{ "Keep watch so the others can sleep", "The night is long. You don't mind." },
	{ "Bury the dead properly before you go", "Nobody asked you to. They deserved it anyway." },
	{ "Send word home for the ones who can't", "A few lines each. It's the least you can do." },
	{ "Turn down the reward and ask them to keep it", "They need it more than you do." },
	{ "Speak up when everyone else stays quiet", "Your voice shakes. You say it anyway." },
	{ "Rescue the ones who were left behind", "You go back in. Of course you go back in." },
},
neutral = {
	{ "Wait and watch which way the wind turns", "There's no rush. There rarely is." },
	{ "Ask the oldest person here what they think", "Old people have seen this before. Usually." },
	{ "Look for a third way nobody has mentioned", "There usually is one. It's usually harder." },
	{ "Gather more information before you commit", "You ask around. People talk." },
	{ "Strike a fair bargain and nothing more", "Nobody wins. Nobody loses. Everyone walks away." },
	{ "Meditate on it first", "An hour cross-legged. The answer doesn't change, but you do." },
	{ "Follow the rules exactly as they're written", "Not the spirit. The letter." },
	{ "Keep to yourself and keep walking", "It's not your fight. Probably." },
	{ "Trade what you know for what they know", "Information for information. Clean." },
	{ "Let fate decide: toss a spirit stone", "Heads, you go on. Tails, you go on anyway." },
	{ "Ask a sharp question and read their face", "The words lie. The face rarely does." },
	{ "Map the area before you decide anything", "North, south, the river, the cliff. Now you know." },
	{ "Stay neutral and let both sides come to you", "Being needed by both is a kind of power." },
	{ "Take notes. You'll want to remember this", "Brush, ink, a cramped hand." },
	{ "Force the truth out of the silence", "You keep looking at them until someone breaks." },
	{ "Test their strength before you trust them", "A light spar. A few exchanges. Enough to know." },
	{ "Find someone who has done this before", "Two villages over, an old cultivator nods slowly." },
	{ "Do exactly what was asked, and no more", "A job is a job." },
	{ "Sleep on it", "Morning makes most things clearer." },
	{ "Listen to the Qi of the place", "It's telling you something. You try to hear it." },
},
dark = {
	{ "Take the reward and the credit", "Somebody has to have it. Why not you?" },
	{ "Lie, smoothly and without blinking", "They believe every word." },
	{ "Leave them to deal with it alone", "They got themselves into this." },
	{ "Threaten them until they agree", "It only takes one look. They agree." },
	{ "Steal the manual while nobody's looking", "It slides into your sleeve like it was made to." },
	{ "Sell them out to the highest bidder", "Loyalty has a price. You find it." },
	{ "Crush the one who stands in your way", "One step, one blow. The road is clear." },
	{ "Seize their cultivation resources for yourself", "They wouldn't have used them properly anyway." },
	{ "Turn them against each other", "A whisper here, a rumour there. They do the rest." },
	{ "Make an example of the weakest one", "The others fall in line very quickly." },
	{ "Blackmail the one with the most to lose", "Everybody has something. You found theirs." },
	{ "Burn it down so nobody else can have it", "If it can't be yours, it can't be anyone's." },
	{ "Devour the spirit beast's core while it's still warm", "Power is power. It tastes like iron." },
	{ "Break their pride in front of everyone", "They will never look at you the same way again." },
	{ "Promise to help, then don't", "They'll wait a long time." },
	{ "Take a hostage, just to be safe", "Insurance. Nothing personal." },
	{ "Let the trap close on someone else", "Better them than you." },
	{ "Kill the witness", "Clean. Quiet. Done." },
	{ "Charge a price they can't really afford", "Desperate people always pay." },
	{ "Feed on their fear until it fills you", "It's warm, and it's yours." },
},
}
-- part 51: the same three moods for a life on four legs
M.WILD = {
	good = { { "Share the kill with the ones who ate last", "They eat fast, watching you, waiting for the trick. There isn't one." }, { "Stand between them and the weak one", "You are not big enough for this. You stand there anyway." }, { "Lie down beside the frightened one", "You say nothing. Wolves don't. The shaking stops after a while." }, { "Go back for the one who fell behind", "The snow has almost covered the tracks. Almost." } },
	neutral = { { "Lie low and watch", "Chin on paws, ears up. Things show themselves if you let them." }, { "Put your nose down and read the ground", "Who came, how many, how scared. It is all written there." }, { "Circle once before you go in", "Downwind, slow. Old habit, good habit." }, { "Do what the pack does", "It has kept wolves alive for a long time." } },
	dark = { { "Go for the throat first", "It is over before the others have finished growling." }, { "Take it from a weaker mouth", "One snarl. It lets go." }, { "Show them all your teeth until they lie down", "One by one, they do." }, { "Drive the old one out", "He looks back once from the trees." } },
}
M.KARMA = { good = { 3, 6 }, neutral = { 0, 0 }, dark = { -6, -3 } }
local function tone(k) k = k or 0; return k > 0 and "good" or k < 0 and "dark" or "neutral" end
local function skip(s, id)
	return type(s) ~= "table" or rawget(s, "deep") or s.onlyWritten or s.ending or s.badEnding or s.crossroads or s.isHub or s.isVariantNode or s.stub or s.location == "void" or s.location == "real_world"
		or id == "pregame" or tostring(id):sub(1, 7) == "pm_pro_"
end
local function owedOf(s) local t = {}; for _, c in ipairs(s.choices or {}) do if not c.side and not c.genEntry and c.leadsTo and c.leadsTo ~= "__return" and not c.setPath then table.insert(t, c) end end; return t end

local function make(s, kind, sib, used, salt)
	local wolf = tostring(s.id):find("^bt_") or tostring(s.id):find("^og_bt_")
	local pool = (wolf and M.WILD or M.POOL)[kind]; local start = hash(s.id .. kind .. salt) % #pool
	local e
	for i = 0, #pool - 1 do local x = pool[(start + i) % #pool + 1]; if not used[x[1]] then e = x; break end end
	if not e then return nil end
	used[e[1]] = true
	local lo, hi = M.KARMA[kind][1], M.KARMA[kind][2]
	local c = { title = e[1], desc = e[2], recap = e[2], karma = lo + hash(s.id .. e[1]) % (hi - lo + 1), mixed = true }
	c.leadsTo, c.req, c.major, c.flag, c.lockFlag, c.gate, c.gateWhy, c.ret, c.cross = sib.leadsTo, sib.req, sib.major, sib.flag, sib.lockFlag, sib.gate, sib.gateWhy, sib.ret, sib.cross
	if kind == "neutral" then c.fx = { insight = 2 } elseif kind == "dark" then c.fx = { stones = 0.3 } end
	return c
end

function M.install(STEPS)
	local added, touched = 0, 0
	for id, s in pairs(STEPS) do
		if not skip(s, id) then
			local owed = owedOf(s)
			if #owed > 0 then
				local have, used = { good = 0, neutral = 0, dark = 0 }, {}
				for _, c in ipairs(s.choices) do used[c.title] = true end
				for _, c in ipairs(owed) do have[tone(c.karma)] += 1 end
				local want = {}
				for _, k in ipairs({ "good", "neutral", "dark" }) do if have[k] == 0 then table.insert(want, k) end end
				local n = #owed + #want
				local order = { "neutral", "good", "dark" }
				local i = hash(id) % 3
				while n < M.MIN do i += 1; table.insert(want, order[i % 3 + 1]); n += 1 end
				local before = #s.choices
				for w, k in ipairs(want) do
					local sib = owed[1]          -- the written choice nearest in karma to the tone we add
					local target = k == "good" and 5 or k == "dark" and -5 or 0
					for _, c in ipairs(owed) do if math.abs((c.karma or 0) - target) < math.abs((sib.karma or 0) - target) then sib = c end end
					local c = make(s, k, sib, used, w)
					if c then table.insert(s.choices, c); added += 1 end
				end
				if #s.choices > before then touched += 1 end
			end
		end
	end
	M.added, M.touched = added, touched
	return added, touched
end
return M
