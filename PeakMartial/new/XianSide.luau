-- XianSide v1 (2026-12-15): people who change your road, bizarre roads, and ten choices at every decision.
--  NPCS   six people you can meet from the main road. Each has three stages that open as you climb realms; what you
--         did at the last stage decides which version of the next you get. Kill one and every later stage of theirs is
--         gone for this life (the main road shows the choice as closed, in red, and the world remembers).
--  DARK   bizarre roads (sell your shadow, marry a ghost, the Red Ledger...) that run several chapters each.
--  TEN    every decision on the road is topped up to ten choices: a person, a strange road, and side actions that
--         lead on to the same places but leave marks (debts, false names, vows) the road brings back later.
local S = {}
local function hash(s) local h = 5381; for i = 1, #s do h = (h * 33 + s:byte(i)) % 2147483647 end return h end
S.stats = {}
-- ─────────────────────────────── relationship state
function S.npc(G, id) G.npcs = G.npcs or {}; return G.npcs[id] end
function S.act(G, o)
	if type(o) ~= "table" or not o.id then return end
	G.npcs = G.npcs or {}; G.flags = G.flags or {}
	local n = G.npcs[o.id] or { stage = 1, bond = 0 }; G.npcs[o.id] = n
	n.met = true; G.flags["npc_" .. o.id .. "_met"] = true
	if o.bond then n.bond = (n.bond or 0) + o.bond end
	if o.set then n.set = o.set; G.flags["npc_" .. o.id .. "_" .. o.set] = true end
	if o.adv then n.stage = (n.stage or 1) + 1 end
	if o.done then n.stage = 99 end
	if o.kill then n.dead = true; G.flags["npc_" .. o.id .. "_dead"] = true; G.flags.killed_someone = true end
end

-- ─────────────────────────────── content
-- node: { key, title, text, choices = { { title, desc, karma, to, opts } } }   to = node key | "end" | "@stepId"
-- opts: npc = { bond, set, adv, done, kill }, fx, flag, req
local NPCS = {
{ id = "pebble", name = "Pebble", loc = "town", realms = { 0, 3, 7 }, places = "town road",
  meet = { "Look at the child by the gate", "Thin wrists, a stone held like a weapon, eyes on your hands." },
  again = { "Seek out Pebble", "The orphan from the gate. You wonder what they have become." },
  dead = "Pebble died by your hand. Whatever they would have become is a road nobody walks.",
  nodes = {
	{ "s1", "A Child at the Gate", "A child sits where the gate's shadow is coldest, the spot even beggars avoid. Thin wrists, a stone in one fist held like a weapon. They call themselves Pebble, because nobody ever gave them anything else. They are not watching your face. They are watching your hands, to see whether you will give or take.", choices = {
		{ "Give them food and walk on", "A small thing to you. Not to them.", 4, "end", { npc = { bond = 1, adv = true } } },
		{ "Take them in as your ward", "You have nothing to offer but a road. They take it.", 10, "s1w", { npc = { bond = 3, set = "ward" } } },
		{ "Teach them one breathing form", "Ten minutes. A thread of Qi. Enough to change a life, maybe.", 6, "s1t", { npc = { bond = 2, set = "taught" }, fx = { insight = 3 } } },
		{ "Sell them to a sect recruiter", "The recruiter pays well for good bones. Pebble's are very good.", -14, "s1s", { npc = { set = "sold" }, fx = { stones = 2 } } },
		{ "Use them for demonic cultivation", "A child nobody will miss. The old texts say the young carry the purest Qi. You know what that means.", -40, "@sd_ledger_1", { npc = { kill = true } } },
		{ "Ignore them", "Every gate has one. You cannot carry them all.", -1, "end", { npc = { adv = true } } } } },
	{ "s1w", "Two Steps Behind", "Pebble walks two steps behind you with a pack nearly their own size and refuses every offer of help. That night they ask, very carefully, whether you are going to sell them. You realise someone already tried.", choices = {
		{ "Promise you never will", "They don't believe you. They start to.", 6, "end", { npc = { bond = 2, adv = true, set = "promised" } } },
		{ "Tell them the truth: you might", "Honest, and cold. They sleep with the stone in their fist.", -2, "end", { npc = { bond = -1, adv = true } } },
		{ "Leave them with a temple", "Safe walls, warm rice, and a door that is not yours.", 3, "end", { npc = { adv = true, set = "temple" } } } } },
	{ "s1t", "It's Warm", "They get it wrong four times and right on the fifth, and then their eyes go very wide. 'It's warm,' Pebble says. 'Is it meant to be warm?' Somewhere far off, the heavens notice one more cultivator.", choices = {
		{ "Promise to come back", "You mean it when you say it.", 3, "end", { npc = { bond = 1, adv = true, set = "promised" } } },
		{ "Tell them never to say who taught them", "Some debts are safer unspoken.", 0, "end", { npc = { adv = true } } } } },
	{ "s1s", "Counted Twice", "The recruiter counts the stones twice and the child once. Pebble doesn't cry. They look at you the way they looked at your hands at the gate, and you understand that they were right to.", choices = {
		{ "Walk away", "The stones are heavier than they look.", 0, "end", { npc = { adv = true } } },
		{ "Buy them back at twice the price", "You undo it. Not all of it.", 8, "end", { npc = { adv = true, bond = -1, set = "bought" }, fx = { stones = -3 } } } } },
	{ "s2", "Pebble, Grown a Little", "Pebble is taller now and much harder to surprise. They wear a borrowed sect robe and carry a question they have been saving for years: will you take them as your disciple, or should they find a master who will?", choices = {
		{ "Accept them as your disciple", "You promised, once.", 8, "s2d", { npc = { bond = 2, set = "disciple" }, req = { flag = "npc_pebble_promised", flagText = "You never promised them anything" } } },
		{ "Send them to a better master", "You know your limits. They will go further without you.", 4, "end", { npc = { adv = true, set = "sent" }, fx = { insight = 4 } } },
		{ "Test them in a real fight first", "Words are cheap. Bruises are honest.", 0, "s2t", {} },
		{ "Refuse: you walk alone", "They nod as if they expected it. They did.", -3, "end", { npc = { bond = -2, adv = true, set = "refused" } } },
		{ "Kill them before they outgrow you", "Some talents are threats. You end this one early.", -30, "s2k", { npc = { kill = true } } } } },
	{ "s2_sold", "The Stone on a Cord", "A disciple of the Iron Gate sect blocks your road: taller, colder, a small stone hanging from a cord around their neck. 'You sold me for two handfuls,' Pebble says. 'I practised what I'd say to you. I've decided not to say it.'", choices = {
		{ "Apologise, and mean it", "It does not fix anything. It is still the right thing.", 8, "end", { npc = { bond = 1, adv = true, set = "forgiven" } } },
		{ "Fight them", "They came here for this. So be it.", -4, "s2u", {} },
		{ "Pay them ten times what you were paid", "Money cannot buy a childhood back. It can buy a start.", 4, "end", { npc = { bond = 1, adv = true }, fx = { stones = -4 } } },
		{ "Kill them before they kill you", "You don't wait to find out.", -25, "s2k", { npc = { kill = true } } } } },
	{ "s2d", "Forehead to the Dirt", "Pebble kneels the old way, forehead to the dirt, and you don't stop them. Whatever else you are, you are now somebody's teacher. It weighs exactly as much as you feared.", choices = {
		{ "Teach them your own path", "Your way, mistakes included.", 3, "end", { npc = { adv = true }, fx = { story = 0.02 } } },
		{ "Teach them a better path than yours", "Everything you wish you had known.", 6, "end", { npc = { adv = true, bond = 1 }, fx = { insight = 8 } } } } },
	{ "s2t", "Three Falls", "They lose. They get up. They lose again, differently. The third time, they nearly don't.", choices = {
		{ "Accept them", "That third fall decided it.", 5, "end", { npc = { adv = true, bond = 1, set = "disciple" } } },
		{ "Send them away, kindly", "Not everyone is meant to be yours.", 1, "end", { npc = { adv = true, set = "sent" } } } } },
	{ "s2u", "Next Time", "They fight like someone who learned by being hit. You win, barely. They lie in the dust and laugh. 'Next time,' they say. There will be a next time.", choices = {
		{ "Spare them", "A rival is a kind of teacher too.", 5, "end", { npc = { adv = true, set = "rival" } } },
		{ "Finish it", "There will not be a next time.", -20, "s2k", { npc = { kill = true } } } } },
	{ "s2k", "A Road Nobody Walks", "It is quick. They don't understand it, and you will remember both of those things for longer than you want. Whatever Pebble would have become is now a road that nobody will ever walk.", choices = {
		{ "Walk on", "The road is quieter now.", 0, "end", { fx = { qi = 0.3 } } } } },
	{ "s3", "The Gate Stone Sect", "Pebble has founded a sect. Not a large one: twelve orphans in a rebuilt mill with a stone over the door. It is the most important thing Pebble has ever made, and you could end it in an afternoon.", choices = {
		{ "Become its grand elder", "Your old disciple asks you to stand behind them.", 10, "s3e", { req = { flag = "npc_pebble_disciple", flagText = "Only Pebble's master is asked" }, npc = { set = "elder" } } },
		{ "Make peace with your old rival", "Two old enemies, one cup of tea.", 10, "end", { req = { flag = "npc_pebble_rival", flagText = "You were never their rival" }, npc = { done = true }, fx = { insight = 10, story = 0.02 } } },
		{ "Give it your name and protection", "Anyone who troubles the mill troubles you.", 8, "end", { npc = { done = true }, fx = { story = 0.03 } } },
		{ "Take the sect for yourself", "Twelve students and a mill. Yours now.", -15, "s3t", {} },
		{ "Burn it down", "You built them. You can unbuild them.", -35, "s3b", { npc = { kill = true } } },
		{ "Leave without a word", "Some things are better not touched.", 0, "end", { npc = { done = true } } } } },
	{ "s3e", "Twelve Bows", "Twelve children bow to you. In ten years they will be forty; in a hundred, a sect spoken of in the same breath as yours. You did this by stopping at a gate once.", choices = {
		{ "Teach the first lesson", "Breathe in. It's warm. It's meant to be warm.", 6, "end", { npc = { done = true }, fx = { story = 0.04 }, flag = "pebble_elder" } },
		{ "Name Pebble your heir", "Everything you are goes on, through them.", 8, "end", { npc = { done = true }, fx = { story = 0.03, insight = 6 }, flag = "pebble_heir" } } } },
	{ "s3t", "A Key Without a Fight", "Pebble hands you the key without a fight. That is the worst part.", choices = {
		{ "Rule it", "Twelve students learn what you are.", -8, "end", { npc = { done = true }, fx = { stones = 6 } } },
		{ "Give it back", "You were never going to keep it.", 10, "end", { npc = { done = true, bond = 2 } } } } },
	{ "s3b", "Old Wood Burns Well", "The mill burns well; it was old wood. Pebble's students scatter into the hills and carry the story of you with them. In every version you are the villain, which is fair.", choices = {
		{ "Walk on", "The smoke follows you a long way.", 0, "end", { fx = { qi = 0.6, story = 0.02 } } } } } } },

{ id = "huo", name = "Old Huo", loc = "wild_forest", realms = { 1, 4, 8 }, places = "wild cave road",
  meet = { "Share a fire with the burned alchemist", "An old man cooking pills over a fire too small for them, one hand scarred to the wrist." },
  again = { "Find Old Huo's fire again", "The alchemist with the burned hand. He owes you, or you owe him." },
  dead = "Old Huo died by your hand. His furnace is cold, his recipes are ash.",
  nodes = {
	{ "s1", "The Burned Hand", "An old man squats over a fire too small for the furnace on it, his right hand scarred shiny to the wrist. 'Sit, if you're sitting,' says Old Huo. 'If you're robbing me, do it quickly, the pill's nearly done.' The smoke smells of ash and something sweeter underneath.", choices = {
		{ "Sit and watch him work", "He talks while he works. Most of it is useful.", 4, "s1l", { npc = { bond = 1 } } },
		{ "Offer him herbs from your pack", "He weighs them in his good hand and grunts. High praise.", 6, "s1l", { npc = { bond = 2 }, fx = { insight = 2 } } },
		{ "Buy his recipe book", "He names a price. It is fair, and steep.", 0, "end", { npc = { adv = true, set = "client" }, fx = { stones = -1, insight = 4 } } },
		{ "Rob him", "Old men don't run fast.", -12, "end", { npc = { adv = true, set = "robbed" }, fx = { stones = 2, herbs = 2 } } },
		{ "Kill him for his furnace manual", "A manual like that is worth a life. His, anyway.", -28, "s1k", { npc = { kill = true } } } } },
	{ "s1l", "Ash and Something Sweeter", "'Every pill is a small argument with heaven,' Old Huo says, turning the furnace with his good hand. 'You put three things in that hate each other and make them agree. Most of the time they don't. That's how I got this.' He waves the scar. Then he shows you a combination you would never have tried.", choices = {
		{ "Ask to learn properly", "He laughs. Then he says yes.", 5, "end", { npc = { adv = true, bond = 1, set = "student" }, flag = "huo_dreamash" } },
		{ "Thank him and go", "One lesson is plenty for one night.", 2, "end", { npc = { adv = true }, flag = "huo_dreamash" } } } },
	{ "s1k", "A Cold Furnace", "The manual is heavier than it looks and mostly smudged. The pill on the fire cracks and goes black while you read. Nobody will ever finish it now.", choices = {
		{ "Take the manual and go", "Half of it is unreadable. Half is enough.", 0, "end", { fx = { insight = 6, herbs = 2 } } } } },
	{ "s2", "Pill Poison", "Old Huo is thinner. His skin has the faint green shine of a man who has tested too many of his own pills. 'Forty years of arguing with heaven,' he says. 'I think heaven's winning.' He is not asking for help. He would accept it.", choices = {
		{ "Brew him a cure together", "His hands, your Qi, one long night.", 10, "s2c", { npc = { bond = 2 } } },
		{ "Sit with him to the end", "It is not the end yet. He's glad of the company.", 6, "end", { npc = { adv = true, bond = 1 }, fx = { insight = 6 } } },
		{ "Ask for his notes before he dies", "Practical. He respects that, mostly.", -2, "end", { npc = { adv = true }, fx = { insight = 8 } } },
		{ "Speed the poison along", "Why wait for heaven to finish the argument?", -25, "s1k", { npc = { kill = true } } } } },
	{ "s2_robbed", "He Remembers Your Face", "Old Huo is camped where you robbed him, as if he had been waiting. 'Took my herbs,' he says. 'Left the furnace. Amateur.' He doesn't seem angry. He seems curious about what you did with them.", choices = {
		{ "Pay him back with interest", "He counts it, then hands half back.", 8, "end", { npc = { adv = true, bond = 2, set = "client" }, fx = { stones = -2 } } },
		{ "Rob him again", "If he hasn't learned, that's his lesson.", -12, "end", { npc = { adv = true } , fx = { stones = 2 } } },
		{ "Ask him what you did wrong with them", "He tells you. In great detail.", 3, "end", { npc = { adv = true, bond = 1 }, fx = { insight = 6 } } } } },
	{ "s2c", "One Long Night", "It takes all night and most of your Qi. Near dawn the green leaves his skin and he swears at you, which is how you know it worked. 'Now I owe you,' he says, appalled.", choices = {
		{ "Tell him he owes you nothing", "That only makes it worse for him. You enjoy that.", 8, "end", { npc = { adv = true, bond = 2, set = "saved" }, fx = { story = 0.02 } } } } },
	{ "s3", "The Last Pill", "Old Huo has built one last furnace, taller than he is, out of a temple bell. 'One pill,' he says. 'The one I've argued about my whole life. I need a second pair of hands and a fool brave enough to take it.' He is looking at you.", choices = {
		{ "Be the hands", "You work the furnace for nine days.", 8, "s3p", { npc = { bond = 2 } } },
		{ "Be the fool who takes it", "If it kills you, at least it was interesting.", 2, "s3p", { npc = { set = "taker" } } },
		{ "Take the recipe and leave him", "He'll never finish it alone. You might.", -10, "end", { npc = { done = true }, flag = "huo_heaven" } },
		{ "Kill him and take the bell", "A temple bell furnace. Worth more than he is.", -26, "s1k", { npc = { kill = true } } } } },
	{ "s3p", "An Argument Won", "On the ninth night the furnace rings like the bell it used to be, and something inside it settles. Old Huo laughs until he coughs. 'Agreed,' he says to the sky. 'Finally.' He presses the recipe into your hands. 'Don't burn yours.'", choices = {
		{ "Take the recipe and his blessing", "And a furnace better than yours.", 10, "end", { npc = { done = true }, flag = "huo_heaven", fx = { story = 0.03 } } },
		{ "Make him keep it and teach it", "His name should be on it, not yours.", 12, "end", { npc = { done = true }, fx = { insight = 15, story = 0.02 } } } } } } },

{ id = "lan", name = "Lan Qiu", loc = "road", realms = { 1, 5, 9 }, places = "road war wild",
  meet = { "Help the wounded swordswoman", "Someone is bleeding into a ditch, sword still drawn, sect robe torn off the shoulder." },
  again = { "Look for Lan Qiu", "The disgraced swordswoman. Her old sect still wants her dead." },
  dead = "Lan Qiu died by your hand. Her name will never be cleared now.",
  nodes = {
	{ "s1", "A Sword in the Ditch", "A woman lies in a ditch with her sword still drawn and the badge of a sect torn off her shoulder. 'If you're one of them,' says Lan Qiu, 'make it quick. If you're not, you'll want to be somewhere else in about a minute.' You can hear riders.", choices = {
		{ "Hide her", "You throw your cloak over her and stand in the road.", 8, "s1h", { npc = { bond = 2 } } },
		{ "Stand and fight beside her", "Six riders. Two of you. Bad odds, good story.", 6, "s1f", { npc = { bond = 3, set = "comrade" } } },
		{ "Hand her over for the bounty", "Her sect pays well for traitors.", -12, "end", { npc = { adv = true, set = "betrayed" }, fx = { stones = 3 } } },
		{ "Finish what her sect started", "One quick cut. They'll pay you for that too.", -26, "s1k", { npc = { kill = true } } },
		{ "Walk on", "Not your fight.", -2, "end", { npc = { adv = true } } } } },
	{ "s1h", "Riders Pass", "The riders ask. You lie well. When they are gone she climbs out of the ditch and looks at you for a long time. 'They said I murdered my master,' she says. 'I didn't. I found out who did.'", choices = {
		{ "Believe her", "Her eyes say it. So does the sword she never drew on you.", 6, "end", { npc = { adv = true, bond = 1, set = "believer" } } },
		{ "Ask for proof", "She has none. Yet.", 0, "end", { npc = { adv = true } } } } },
	{ "s1f", "Six Riders", "It is ugly and short. When it is over she is laughing and you are both bleeding. 'Lan Qiu,' she says, offering a hand. 'Remember it. I'm going to be famous or dead.'", choices = {
		{ "Swear to help clear her name", "An oath in blood is still an oath.", 8, "end", { npc = { adv = true, bond = 2, set = "sworn" }, fx = { mastery = 4 } } },
		{ "Part ways as friends", "You'll hear of her. Everyone will.", 4, "end", { npc = { adv = true, bond = 1 }, fx = { mastery = 3 } } } } },
	{ "s1k", "A Torn Badge", "Her sect pays the bounty without asking questions. That should bother you. Later it will: when you learn she was telling the truth.", choices = {
		{ "Walk on", "The badge is still in your pocket.", 0, "end", { fx = { stones = 2 } } } } },
	{ "s2", "The Name to Clear", "Lan Qiu has her proof: a letter in her dead master's hand naming the elder who poisoned him. That elder now leads her old sect. 'I'm going up the mountain,' she says. 'Alone, if I have to.'", choices = {
		{ "Go up the mountain with her", "Two blades against a sect.", 8, "s2m", { npc = { bond = 2 } } },
		{ "Take the letter to the sect's rivals", "Let politics do the killing.", 0, "end", { npc = { adv = true, set = "schemer" }, fx = { stones = 2, insight = 4 } } },
		{ "Sell the letter to the guilty elder", "He will pay anything to bury it.", -18, "end", { npc = { adv = true, set = "sold" }, fx = { stones = 5 } } },
		{ "Talk her out of it", "Revenge is a long road to nowhere.", 2, "end", { npc = { adv = true, bond = -1 } } } } },
	{ "s2_betrayed", "Out of Prison", "Lan Qiu is free. She broke out of her sect's prison with nothing but a spoon and spite, and the first face she came looking for was yours.", choices = {
		{ "Beg her forgiveness", "On your knees, in the road.", 8, "end", { npc = { adv = true, bond = 1, set = "forgiven" } } },
		{ "Fight her", "She is thinner. She is angrier.", -4, "end", { npc = { adv = true, set = "enemy" }, fx = { mastery = 5 } } },
		{ "Kill her for good this time", "Loose ends.", -24, "s1k", { npc = { kill = true } } } } },
	{ "s2m", "Up the Mountain", "Three hundred steps, sixty disciples, one old man who knew this day would come. When it is done, the letter is read aloud in the hall and Lan Qiu's master's name is cleaned of her blood.", choices = {
		{ "Let her take the sect", "It was her master's. Now it is hers.", 8, "end", { npc = { adv = true, set = "sectlord" }, fx = { story = 0.03 } } },
		{ "Take it yourself", "You did half the fighting.", -12, "end", { npc = { adv = true, bond = -3, set = "usurped" }, fx = { stones = 5 } } } } },
	{ "s3", "Lan Qiu's Question", "Years and blood later, Lan Qiu finds you on a quiet road. She has a question she has rehearsed and keeps forgetting.", choices = {
		{ "Become sworn siblings", "One bowl of tea, two names, one fate.", 10, "end", { npc = { done = true }, flag = "lan_sworn", fx = { story = 0.04, mastery = 8 } } },
		{ "Become dao companions", "She finally gets the question out. You say yes.", 12, "end", { npc = { done = true }, flag = "lan_companion", fx = { story = 0.05, hp = 1 } } },
		{ "Accept her challenge: one final duel", "Rivals until the end.", 0, "end", { npc = { done = true }, fx = { mastery = 15 } } },
		{ "Refuse her and walk on", "Some roads run beside each other and never join.", -2, "end", { npc = { done = true } } },
		{ "Kill her while she trusts you", "The greatest sword on the road, unguarded for one breath.", -35, "s1k", { npc = { kill = true } } } } } } },

{ id = "zhou", name = "Zhou the Third", loc = "town_market", realms = { 2, 5, 9 }, places = "town archive road",
  meet = { "Hear out the merchant heir", "A young man in too much silk, with an offer and two nervous guards." },
  again = { "Call on Zhou the Third", "The merchant heir. His family's fortune moves with the wind, and so does he." },
  dead = "Zhou the Third died by your hand. His house remembers, and pays others to remember too.",
  nodes = {
	{ "s1", "Too Much Silk", "Zhou the Third is the youngest son of a merchant house and the only one who reads the ledgers. 'My brothers want to sell salt,' he says. 'I want to sell spirit stones to people who don't know they need them yet. I need a cultivator who can carry one. Interested?'", choices = {
		{ "Become his partner", "A share of the profit, a share of the risk.", 2, "end", { npc = { adv = true, bond = 2, set = "partner" }, fx = { stones = 2 } } },
		{ "Work as his guard, for wages", "Honest pay, no stake.", 3, "end", { npc = { adv = true, bond = 1 }, fx = { stones = 1 } } },
		{ "Swindle him", "He reads ledgers, not people.", -10, "end", { npc = { adv = true, set = "swindled" }, fx = { stones = 4 } } },
		{ "Kill him and take the purse", "Silk is easy to cut.", -24, "s1k", { npc = { kill = true } } } } },
	{ "s1k", "A House Remembers", "The purse is fat. The merchant house of Zhou has a long memory and a longer reach: from now on someone on every road is paid to watch for your face.", choices = {
		{ "Walk on", "Faster than before.", 0, "end", { fx = { stones = 4 }, flag = "zhou_hunted" } } } },
	{ "s2", "The Brothers' War", "Zhou's elder brothers have decided he is a threat. Ledgers are burning, warehouses are burning, and Zhou the Third is hiding in a teahouse with a box of deeds. 'I need one more favour,' he says. 'A large one.'", choices = {
		{ "Protect him through it", "Three nights. Many knives.", 6, "end", { npc = { adv = true, bond = 2, set = "loyal" }, fx = { mastery = 5 } } },
		{ "Switch sides to the brothers", "They pay better and there are more of them.", -12, "end", { npc = { adv = true, set = "turncoat" }, fx = { stones = 4 } } },
		{ "Broker a peace between them", "Merchants understand a good deal.", 8, "end", { npc = { adv = true, bond = 1 }, fx = { insight = 6, stones = 2 } } },
		{ "Steal the box of deeds", "Whoever holds the deeds wins the war.", -16, "end", { npc = { adv = true, set = "thief" }, fx = { stones = 6 } } } } },
	{ "s3", "The Merchant Throne", "Zhou the Third heads the house now, or what is left of it. He offers you a seat at the table, a tenth of everything, and a question: 'Do you want to be rich, or do you want to be free? Because I can only make you one.'", choices = {
		{ "Rich", "A tenth of a merchant empire, forever.", 0, "end", { npc = { done = true }, fx = { stones = 12 }, flag = "zhou_rich" } },
		{ "Free", "He burns your debts and every record of your name.", 4, "end", { npc = { done = true }, fx = { story = 0.03 }, flag = "zhou_free" } },
		{ "Ask him to fund a sect", "Coin can build halls as well as warehouses.", 6, "end", { npc = { done = true }, fx = { stones = 6, story = 0.02 } } },
		{ "Take the house from him", "He built it. You will keep it.", -20, "s1k", { npc = { kill = true } } } } } } },

{ id = "monk", name = "Brother Nothing", loc = "temple", realms = { 3, 7, 11 }, places = "temple ruin throne",
  meet = { "Sit with the blind monk", "A monk with bound eyes asks every traveller the same question." },
  again = { "Visit Brother Nothing", "The blind monk who asks about the sky. He knows more than a monk should." },
  dead = "Brother Nothing died by your hand. What he was keeping sealed is loose now, somewhere.",
  nodes = {
	{ "s1", "Describe the Sky", "A monk with bound eyes sits by the temple gate. He calls himself Brother Nothing. He asks every traveller the same thing: 'Describe the sky to me.' Most say blue. He thanks them and says nothing else.", choices = {
		{ "Describe it honestly", "Clouds like torn paper, one hawk, a bruise of rain in the east.", 6, "end", { npc = { adv = true, bond = 2 }, fx = { insight = 5 } } },
		{ "Describe a sky that isn't there", "Red, with two moons. He smiles.", 0, "end", { npc = { adv = true, bond = 1, set = "liar" }, fx = { insight = 3 } } },
		{ "Ask why he asks", "'Because I knew it once. A different one.'", 2, "end", { npc = { adv = true, bond = 1 }, fx = { insight = 4 } } },
		{ "Unbind his eyes", "Nobody has dared. You dare.", -6, "s1u", { npc = { set = "unbound" } } },
		{ "Kill him", "A blind monk can't see it coming.", -28, "s1k", { npc = { kill = true } } } } },
	{ "s1u", "Behind the Cloth", "Behind the cloth there are no eyes, only two old seals burned into the skin, and they are both cracked. 'Ah,' says Brother Nothing, very quietly. 'You shouldn't have done that. Help me put it back.'", choices = {
		{ "Bind it back with your own Qi", "It costs you. The seals hold.", 8, "end", { npc = { adv = true, bond = 2 }, fx = { qi = -0.2, story = 0.02 } } },
		{ "Watch what happens", "Something behind the seals is watching you back.", -8, "end", { npc = { adv = true }, fx = { qi = 0.4 }, flag = "monk_seen" } } } },
	{ "s1k", "Something Loose", "He doesn't resist. As he falls the cloth slips, and behind it two seals crack all the way through. Something leaves him. It is not his soul. It goes north, laughing.", choices = {
		{ "Walk on", "Whatever it was, it knows your face.", 0, "end", { fx = { qi = 0.5 }, flag = "monk_loosed" } } } },
	{ "s2", "What He Was", "'I was a demon lord,' Brother Nothing says over tea, as you might mention a former job. 'Nine hundred years of it. Then I met a child who asked me to describe the sky, and I couldn't, because I had never looked. So I sealed myself and became a monk. The seals are weakening.'", choices = {
		{ "Help him strengthen the seals", "A demon who chose to be good deserves help staying that way.", 10, "end", { npc = { adv = true, bond = 2, set = "warden" }, fx = { insight = 8 } } },
		{ "Ask him to teach you demon arts", "Nine hundred years of knowledge, sitting right there.", -8, "end", { npc = { adv = true, set = "pupil" }, fx = { qi = 0.6, story = 0.02 } } },
		{ "Report him to the righteous sects", "A demon lord is a demon lord.", -4, "end", { npc = { adv = true, set = "reported" }, fx = { stones = 4 } } },
		{ "Kill him while he's weak", "You'll never get a better chance.", -20, "s1k", { npc = { kill = true } } } } },
	{ "s3", "The Seals Break", "The last seal goes at midnight. Brother Nothing stands in the courtyard, nine feet tall and wearing his old shape like an ill-fitting robe. 'Quickly,' he says, in a voice that cracks stones. 'Before I remember how much I liked it.'", choices = {
		{ "Seal him forever, at great cost", "Your Qi, his will, one more lifetime of peace.", 12, "end", { npc = { done = true }, fx = { story = 0.04, qi = -0.3 }, flag = "monk_saved" } },
		{ "Take the demon lord's power into yourself", "Someone has to hold it.", -18, "end", { npc = { done = true }, fx = { story = 0.08, qi = 1 }, flag = "monk_power" } },
		{ "Let him be what he is", "Nine hundred years of being a monk. Perhaps it took.", 0, "end", { npc = { done = true }, flag = "monk_free" } },
		{ "Destroy him", "The kindest thing, maybe. The safest, certainly.", -6, "s1k", { npc = { kill = true } } } } } } },

{ id = "ash", name = "Ash-Mother", loc = "ruin", realms = { 2, 6, 10 }, places = "ruin cave war",
  meet = { "Follow the woman in grey", "A woman in grey ash-robes leads three silent children through the ruins." },
  again = { "Seek Ash-Mother", "The demonic cultivator who collects lost children. She has been expecting you." },
  dead = "Ash-Mother died by your hand. Her lost children are lost again.",
  nodes = {
	{ "s1", "The Woman in Grey", "A woman in robes the colour of cold ash walks the ruins with three silent children behind her. 'I collect the ones nobody wants,' says Ash-Mother. 'I feed them, I teach them, and in return they give me a little of their Qi. A fair trade, wouldn't you say? You have the look of someone nobody wanted, once.'", choices = {
		{ "Accept her teaching", "Demonic arts, gently offered.", -10, "end", { npc = { adv = true, bond = 2, set = "pupil" }, fx = { qi = 0.5 } } },
		{ "Take the children from her", "They come with you. One looks back.", 10, "end", { npc = { adv = true, set = "foe" }, flag = "ash_rescue" } },
		{ "Ask what happens to the children", "'They grow up,' she says. 'Mostly.'", 0, "end", { npc = { adv = true }, fx = { insight = 4 } } },
		{ "Kill her where she stands", "Some evils are simple.", 6, "s1k", { npc = { kill = true } } } } },
	{ "s1k", "The Children Scatter", "Ash-Mother dies easier than you expected, as if she had been waiting. The children run into the ruins and do not come back when you call.", choices = {
		{ "Search for them", "You find one. The others are gone.", 6, "end", { fx = { insight = 3 } } },
		{ "Walk on", "You cannot save everyone.", 0, "end", {} } } },
	{ "s2", "Her Test", "Ash-Mother has a test for you. In a cage in her hall there is a righteous cultivator who killed four of her children. 'Do as you like with him,' she says. 'I want to see what you are.'", choices = {
		{ "Free him", "Justice is not hers to keep in a cage.", 8, "end", { npc = { adv = true, bond = -2, set = "foe" } } },
		{ "Judge him fairly", "A trial, in a demon's hall. Strange, and right.", 4, "end", { npc = { adv = true, bond = 1 }, fx = { insight = 6 } } },
		{ "Drain him for her", "She smiles like a mother.", -22, "end", { npc = { adv = true, bond = 3, set = "heir" }, fx = { qi = 0.8, story = 0.02 } } },
		{ "Turn on her instead", "Two prisoners in this hall. One of them is free.", 2, "s1k", { npc = { kill = true } } } } },
	{ "s3", "The Ash Throne", "Ash-Mother is dying, slowly, of the Qi she took. 'Someone has to feed them,' she says, meaning the children, meaning more than children. 'It could be you.'", choices = {
		{ "Take her throne", "Mother of ash. Feeder of the unwanted.", -24, "end", { npc = { done = true }, flag = "ash_throne", fx = { story = 0.07, qi = 1 }, req = { flag = "npc_ash_heir", flagText = "She only offers it to her heir" } } },
		{ "Free the children and close the hall", "Let them grow up without paying for it.", 12, "end", { npc = { done = true }, fx = { story = 0.03 } } },
		{ "Raise them yourself, kindly", "A sect of the unwanted, without the hunger.", 14, "end", { npc = { done = true }, flag = "ash_kindsect", fx = { story = 0.04 } } },
		{ "End her suffering", "One mercy for a merciless woman.", 0, "s1k", { npc = { kill = true } } } } } } },
}

local DARK = {
{ id = "shadow", title = "The Shadow Peddler", hook = { "Sell your shadow to the peddler", "A man with a cart of other people's shadows makes you an offer." }, loc = "town_market", nodes = {
	{ "1", "Shadows for Sale", "His cart is full of shadows folded like laundry, each labelled in neat handwriting. 'Yours is a good one,' says the peddler, holding a measuring tape up to it. 'Dark, well-shaped, hardly used. I'll give you a hundred years of luck for it.'", choices = {
		{ "Sell it", "It peels off like wet paper. You feel lighter. Too light.", -10, "2", { fx = { stones = 4 } } },
		{ "Haggle for more", "He gives you luck and a little Qi.", -8, "2", { fx = { stones = 3, qi = 0.3 } } },
		{ "Buy someone else's shadow instead", "The label says 'General Wu, very brave'.", -4, "3", {} },
		{ "Refuse and leave", "He tips his hat. He'll be back.", 2, "end", {} } } },
	{ "2", "No Shadow", "Without a shadow, dogs bark at you and mirrors take a moment to decide. Children notice. Ghosts nod at you as one of their own. And your luck is impossible: coins, arrows and roof tiles all fall your way.", choices = {
		{ "Use your luck to cultivate recklessly", "Nothing goes wrong. That is what frightens you.", -4, "4", { fx = { qi = 0.6 } } },
		{ "Go and buy it back", "The peddler raises the price. Of course he does.", 4, "4", { fx = { stones = -3 } } },
		{ "Make friends with the ghosts", "They have so much to tell someone who can hear.", 0, "4", { fx = { insight = 10 }, flag = "dk_ghostfriend" } } } },
	{ "3", "A Borrowed Shadow", "General Wu's shadow fits badly. It stands at attention when you slouch and draws its sword when you are nervous. In fights, it fights. It is very brave.", choices = {
		{ "Let it lead", "It knows things about war you don't.", 0, "4", { fx = { mastery = 10 } } },
		{ "Find out who General Wu was", "A traitor. The shadow does not know.", 2, "4", { fx = { insight = 6 } } } } },
	{ "4", "The Peddler Returns", "On a night with no moon the peddler comes back. 'Interest is due,' he says, and the shadows in his cart all turn to look at you.", choices = {
		{ "Pay with a year of your life", "He takes it gently.", 0, "end", { fx = { story = 0.02 } } },
		{ "Pay with someone else's", "You know someone who won't miss a year. Probably.", -12, "end", { fx = { story = 0.03, qi = 0.4 } } },
		{ "Steal his whole cart", "A hundred shadows, all yours.", -16, "end", { fx = { story = 0.05 }, flag = "dk_shadowking" } },
		{ "Refuse to pay", "He laughs and leaves. Your luck leaves with him.", 0, "end", { fx = { stones = -2 } } } } } } },
{ id = "ghost", title = "The Ghost Bride", hook = { "Answer the ghost's proposal", "A red sedan chair with no bearers stops in front of you. Someone inside is waiting for an answer." }, loc = "outskirts", nodes = {
	{ "1", "A Red Sedan Chair", "A red wedding chair floats a hand's width above the road with no bearers. Inside sits a bride who died the night before her wedding three hundred years ago. 'They never let me marry,' she says. 'You'll do.'", choices = {
		{ "Marry her", "A wedding at midnight, guests who are mostly fog.", 2, "2", { flag = "dk_ghostwed" } },
		{ "Find the groom she was promised to", "He must have a grave somewhere.", 6, "3", {} },
		{ "Exorcise her", "Back into the dark, unmarried.", -8, "end", { fx = { qi = 0.3 } } },
		{ "Flee", "The chair follows for three villages.", 0, "end", {} } } },
	{ "2", "Married to the Dead", "Your wife is cold, polite, and very good at chess. She cannot leave the chair by day. By night she tells you how the world was three hundred years ago, and it is more useful than any library.", choices = {
		{ "Help her pass on", "A wedding was all she wanted. She has it.", 8, "4", { fx = { story = 0.03 } } },
		{ "Keep her", "A ghost wife is still a wife.", 0, "4", { fx = { insight = 12 }, flag = "dk_ghostwife" } },
		{ "Feed on her Yin Qi", "She notices. She lets you.", -14, "4", { fx = { qi = 0.9 } } } } },
	{ "3", "The Groom's Grave", "The groom's grave is in a field now used for cabbages. His ghost is there, very old and very tired, and has been waiting just as long.", choices = {
		{ "Bring them together", "Two ghosts and a cabbage field, finally married.", 12, "4", { fx = { story = 0.04 } } },
		{ "Tell her he forgot her", "A lie. A cruel one.", -10, "4", { fx = { qi = 0.4 } } } } },
	{ "4", "After the Wedding", "Whatever you chose, the red chair is gone in the morning. A single red thread is tied around your wrist, and it will not untie.", choices = {
		{ "Keep the thread", "Sometimes it tugs, towards something.", 2, "end", { fx = { insight = 5 } } },
		{ "Cut it", "It bleeds a little. So do you.", -2, "end", { fx = { qi = 0.3 } } } } } } },
{ id = "grave", title = "Forty-Nine Days Underground", hook = { "Bury yourself alive for forty-nine days", "An old manual swears that the earth will teach you what the sky never will." }, loc = "valley", nodes = {
	{ "1", "The Hole", "You dig it yourself, which the manual says is important. Seven feet. A breathing reed. A jar of water. Someone has to fill it in, and the only person here is a farmer who thinks you are mad.", choices = {
		{ "Pay the farmer to bury you", "He asks three times if you are sure.", 0, "2", { fx = { stones = -0.5 } } },
		{ "Bury yourself with a formation", "Harder. Lonelier.", 0, "2", { fx = { insight = 3 } } },
		{ "Come to your senses", "You fill in the hole and go home.", 0, "end", {} } } },
	{ "2", "Day Twenty", "Somewhere around day twenty you stop being afraid. Around day thirty the worms start talking, or you start understanding them. Around day forty the earth's slow Qi moves through you like a river through a cave.", choices = {
		{ "Stay all forty-nine days", "The full teaching.", 0, "3", { fx = { qi = 0.6, body = 2 } } },
		{ "Dig out early", "You have learned enough. You hope.", 0, "end", { fx = { qi = 0.3 } } },
		{ "Stay longer", "The manual didn't say you couldn't.", -2, "3", { fx = { qi = 0.9 }, flag = "dk_rooted" } } } },
	{ "3", "Rising", "You dig out into a spring morning. The farmer has died of old age, apparently, which means you were down there much longer than you counted. Your skin smells of soil, and grass leans towards you when you walk.", choices = {
		{ "Visit the farmer's grave", "He was kind, in his way.", 6, "end", { fx = { story = 0.03 } } },
		{ "Walk on", "Time went on without you. Catch up.", 0, "end", { fx = { story = 0.03 } } } } } } },
{ id = "offering", title = "The Mountain God's Offering", hook = { "Eat the mountain god's offering", "On the shrine: a bowl of rice, a peach, a cup of tea. Untouched for a century. Hungry?" }, loc = "temple_peak", nodes = {
	{ "1", "One Peach", "The offering has not rotted in a hundred years, which tells you everything. You eat the peach. It tastes like a summer you never had. Then the mountain clears its throat.", choices = {
		{ "Apologise to the mountain", "It is very large. You are very small.", 4, "2", {} },
		{ "Have the rice and the tea too", "In for a peach, in for a feast.", -8, "3", { fx = { qi = 0.8 } } },
		{ "Run", "Mountains are slow. Mostly.", 0, "end", { fx = { qi = 0.3 } } } } },
	{ "2", "The Mountain's Errand", "The mountain god is not angry, exactly. It is lonely. Nobody has visited in a century. It wants you to carry a message to the river god on the plain, its old friend, who stopped writing.", choices = {
		{ "Carry the message", "A long walk, and two gods owe you.", 10, "4", { fx = { story = 0.03 } } },
		{ "Read the message first", "It is a love letter. Two hundred lines.", 0, "4", { fx = { insight = 8 } } } } },
	{ "3", "The God's Hunger", "You ate a god's meal. Now you have a god's hunger. Ordinary food is ash. Only Qi will do, and the mountain is watching to see where you will take it from.", choices = {
		{ "Take it from the mountain itself", "You and the mountain, arguing over its own heart.", -14, "4", { fx = { qi = 1, story = 0.03 } } },
		{ "Starve it out", "Forty days of hunger. You win.", 6, "4", { fx = { body = 3 } } } } },
	{ "4", "Gods Remember", "The mountain remembers you now. So does the river, probably. Gods have long memories and short tempers, and you are in both.", choices = {
		{ "Become the mountain's keeper", "Visit once a year. Bring peaches.", 6, "end", { flag = "dk_mountainfriend", fx = { qi = 0.3 } } },
		{ "Walk on", "The mountain watches you go.", 0, "end", {} } } } } },
{ id = "name", title = "A Dead Man's Name", hook = { "Take the name of the man in the coffin", "A rich man is being buried. Nobody at the funeral has seen his face in twenty years." }, loc = "town", nodes = {
	{ "1", "Nobody Knew His Face", "The dead man was a recluse, rich, with no living family. His lawyer is reading the will to an empty room. It would be so easy to walk in and say you are his long-lost son.", choices = {
		{ "Claim to be his son", "You cry convincingly.", -10, "2", { fx = { stones = 5 }, flag = "dk_falseheir" } },
		{ "Claim to be the dead man himself", "Bolder. You lie in a coffin first, for effect.", -14, "3", {} },
		{ "Find his real heir", "Somewhere there must be one.", 8, "end", { fx = { insight = 5 } } } } },
	{ "2", "The Inheritance", "You have his house, his money, and his enemies, who are numerous and patient. You also find his diary. He was a cultivator once.", choices = {
		{ "Learn his art from the diary", "He was better than you. Now you are better than you were.", 0, "4", { fx = { story = 0.03 } } },
		{ "Sell everything and vanish", "Rich and gone by morning.", -4, "end", { fx = { stones = 6 } } } } },
	{ "3", "Back From the Dead", "The town believes you. Too well. Within a week people are bringing you their sick to touch and their dead to bless, because anyone who came back from a coffin must be holy.", choices = {
		{ "Play the saint", "You heal some of them. Really.", 4, "4", { fx = { insight = 6 } } },
		{ "Found a cult", "Followers, donations, devotion.", -16, "4", { fx = { stones = 8, qi = 0.4 }, flag = "dk_cult" } } } },
	{ "4", "His Enemies Arrive", "The dead man's enemies come at last: a sect he betrayed, forty years ago. They don't care that you are not him. You have his name. You will do.", choices = {
		{ "Fight them as him", "You become the name.", 0, "end", { fx = { mastery = 10, story = 0.02 } } },
		{ "Tell them the truth", "They laugh, and leave you a debt.", 4, "end", { fx = { stones = -3 } } },
		{ "Give them his grave", "They dig. You run.", -6, "end", { fx = { qi = 0.3 } } } } } } },
{ id = "pig", title = "The Pig That Would Be a Dragon", hook = { "Raise a pig into a spirit beast", "A farmer is selling a very ordinary pig. It looks at you like it has ambitions." }, loc = "village", nodes = {
	{ "1", "An Ordinary Pig", "It is a pig. It is spotted, round, and it watches you eat with naked envy. The farmer will sell it for a handful of coins. 'Don't feed it pills,' he says. 'Last fellow fed it pills.'", choices = {
		{ "Buy it and feed it pills", "Obviously.", 0, "2", { fx = { stones = -0.5 } } },
		{ "Ask what happened to the last fellow", "'Pig ate him,' says the farmer.", 0, "2", { fx = { insight = 3 } } },
		{ "Eat it", "Pork is pork.", -2, "end", { fx = { hp = 1 } } } } },
	{ "2", "Pig, Ascending", "The pig grows. Then it grows Qi. Then it grows opinions. By the third month it has a spiritual root, a sense of destiny, and a single golden scale on its snout.", choices = {
		{ "Train it as your companion", "It follows you everywhere. Loudly.", 6, "3", { flag = "dk_pig" } },
		{ "Sell it to a sect", "A spirit pig fetches a fortune.", -4, "end", { fx = { stones = 8 } } },
		{ "Harvest its core", "It sees it coming.", -10, "end", { fx = { qi = 0.8 } } } } },
	{ "3", "Dragon Gate", "There is a waterfall called the Dragon Gate. Carp leap it to become dragons. Your pig stares at it for a long time and then looks at you.", choices = {
		{ "Help it leap", "It cannot possibly work.", 8, "end", { fx = { story = 0.05 }, flag = "dk_pigdragon" } },
		{ "Tell it pigs can't", "It sulks for a week.", -2, "end", { fx = { hp = 1 } } } } } } },
{ id = "ledger", title = "The Red Ledger", noHook = true, loc = "ruin", nodes = {
	{ "1", "The Red Ledger", "It works. That is the worst of it. The Qi is clean and bright and very young, and it fills you like a held breath. In the morning a red book is lying beside you that was not there before. Its first page has one name on it, in a hand that is not yours.", choices = {
		{ "Open the ledger", "Every page after the first is blank, waiting.", -10, "2", { fx = { qi = 1, story = 0.03 }, flag = "dk_ledger" } },
		{ "Burn it", "It does not burn.", 0, "2", {} },
		{ "Bury it and run", "You will dream of it.", 0, "end", { fx = { qi = 0.5 } } } } },
	{ "2", "Blank Pages", "The ledger wants more names. Not now; it is patient. But every time you cultivate you feel how much faster it would be. In the ruins, Ash-Mother is waiting with three silent children. 'I heard,' she says. 'Welcome.'", choices = {
		{ "Join Ash-Mother", "She has been waiting a long time for someone like you.", -12, "3", { npc = { id = "ash", set = "heir", bond = 3 } } },
		{ "Write a second name", "Someone no one will miss.", -30, "3", { fx = { qi = 1.2, story = 0.04 }, flag = "dk_ledger2" } },
		{ "Close it forever", "It is the hardest thing you have ever done.", 10, "4", {} } } },
	{ "3", "The Ledger Grows", "Your name is spoken in the righteous sects now, carefully, the way people speak of storms. You are very strong. You are hunted. The ledger is getting heavy.", choices = {
		{ "Embrace it: become a demon sovereign", "Let them hunt. You will be waiting.", -30, "end", { fx = { story = 0.1, qi = 1.5 }, flag = "dk_sovereign" } },
		{ "Seek atonement", "There is a temple that takes anyone. Even you.", 20, "4", {} },
		{ "Give the ledger to someone else", "Let it be their burden.", -10, "end", { fx = { story = 0.04 } } } } },
	{ "4", "The Weight of a Small Name", "You carry the first name in the ledger everywhere, written on a strip of cloth. You do good things now, sometimes. They do not balance anything. You do them anyway.", choices = {
		{ "Build a home for orphans", "Every child in it has a name.", 20, "end", { fx = { story = 0.04 }, flag = "dk_atoned" } },
		{ "Walk on, carrying it", "Some things are never put down.", 4, "end", { fx = { insight = 10 } } } } } } },
}

-- filler side actions: { title, desc, karma, fx, flag }
local FILL = {
	{ "Help someone on the way", "A stuck cart, a lost goat, an old man's ladder. It costs an hour.", 5, { insight = 1 }, "f_kindness" },
	{ "Leave a debt behind", "You eat and sleep on credit and are gone before dawn.", -5, { stones = 0.6 }, "f_debt" },
	{ "Travel under a false name", "Nobody will know who you were. That is the point.", -1, { insight = 2 }, "f_falsename" },
	{ "Train until you drop first", "You set out at dawn with bleeding hands.", 0, { body = 1 } },
	{ "Cultivate through the night first", "The Qi is thin here. You take it anyway.", 0, { qi = 0.06 } },
	{ "Swear a vow to the sky", "Out loud, so the sky has no excuse.", 3, { story = 0.005 }, "f_vow" },
	{ "Settle an old grudge on the way", "Someone here wronged you once. Not again.", -6, { mastery = 3 }, "f_grudge" },
	{ "Carry sacks at the market first", "A morning's work. You walk away richer, and an inch shorter.", -2, { stones = 0.9 } },
	{ "Give your coin to the poor", "Empty pockets are lighter.", 7, { stones = -0.3, insight = 2 } },
	{ "Listen to an old soldier's stories", "Half of it is lies. The other half saves your life later.", 2, { insight = 3 } },
	{ "Steal a manual on the way out", "Badly guarded, badly written, still useful.", -5, { insight = 4 }, "f_thief" },
	{ "Bury the unclaimed dead", "Nobody else will.", 6, { insight = 1 }, "f_witness" },
	{ "Pick a fight with the strongest here", "You lose. You learn.", -1, { mastery = 4 } },
	{ "Drink until morning", "You remember none of it. Everyone else remembers all of it.", -1, { hp = 1 }, "f_drunk" },
	{ "Gather herbs before you go", "Your pack smells of the hills.", 0, { herbs = 1 } },
	{ "Pray at the roadside shrine", "You don't believe. You pray anyway.", 2, { qi = 0.03, insight = 1 } },
	{ "Let the stray dog follow you", "It decided. You didn't.", 3, { hp = 1 }, "f_dog" },
	{ "Write a letter home", "There is no home. You write it anyway.", 1, { insight = 2 } },
	{ "Sell your spare robe", "Cold, but solvent.", 0, { stones = 0.5 } },
	{ "Spread lies about a rival", "Rumours are cheaper than swords.", -4, { stones = 0.3 }, "f_liar" },
	{ "Carry a wounded stranger", "Heavy. Slow. Worth it, probably.", 7, { body = 1 }, "f_carried" },
	{ "Meditate on your failures", "There are a lot of them. It takes a while.", 0, { insight = 3 } },
	{ "Break a small law, on purpose", "Just to see if you still can.", -3, { qi = 0.05 } },
	{ "Teach a village to dig a well", "Forty families drink clean water. Nobody learns your name.", 8, { insight = 1 } },
	{ "Take a trophy from the fallen", "A ring, a tooth, a name.", -6, { stones = 0.6 } },
	{ "Study the local formation", "Somebody clever built this place.", 0, { insight = 2, qi = 0.02 } },
	{ "Leave at night, unseen", "Nobody can say you passed this way.", -1, { qi = 0.04 }, "f_unseen" },
	{ "Leave a gift at a stranger's door", "They will never know who.", 5, { insight = 1 } },
	{ "Sleep a full day first", "You needed it more than you knew.", 0, { hp = 1, qi = 0.02 } },
	{ "Buy a round for everyone", "Strangers become drinking friends, briefly.", 3, { stones = -0.2, insight = 2 } },
}
-- part 51: a wolf has no coin, no robe and no letters to write
local BFILL = {
	{ "Bring the first bite to the oldest wolf", "She takes it without looking at you. That is a kind of thanks.", 5, { insight = 1 } },
	{ "Sleep in the sun first", "The rock is warm. The world can wait for one afternoon.", 0, { hp = 1, qi = 0.02 } },
	{ "Follow a strange scent, just to know", "It ends at cold water. Something bigger than you drank here.", 0, { insight = 2 } },
	{ "Take the best piece before anyone wakes", "They will smell it on you. Let them.", -5, { hp = 1, qi = 0.04 } },
	{ "Let the hare go", "You weren't that hungry. It will never understand why it is alive.", 5, { insight = 1 } },
	{ "Run until your legs give out", "You lie in the snow with your tongue out, and feel wonderful.", 0, { body = 1 } },
	{ "Sing at the moon, or where it should be", "Far away, someone answers. You don't know the voice.", 2, { insight = 2 } },
	{ "Pick a fight with a badger", "You lose. You learn.", -1, { mastery = 4 } },
	{ "Dig up what the others buried", "Bones, a boot, half a deer. Now it is yours.", -4, { hp = 1 } },
	{ "Lick the small one's wounds clean", "It takes all night. By morning the small one can stand.", 6, { insight = 1 } },
	{ "Watch the humans from the trees", "They carry fire about as if it were tame.", 0, { insight = 3 } },
	{ "Scare the crows off a dead thing, and eat", "They call you names from the branches until dusk.", -3, { qi = 0.05 } },
	{ "Stand guard over the den until dawn", "Nothing comes. That was the point of you.", 4, { body = 1 } },
	{ "Breathe the cold Qi off the river", "It goes in like a knife and settles like snow.", 0, { qi = 0.06 } },
	{ "Break the hunters' snares, every one", "Your mouth bleeds a little. Something will live because of it.", 6, { insight = 1 } },
	{ "Leave the slow ones behind", "The pack moves faster. Nobody howls that night.", -6, { mastery = 2 } },
}
-- part 51: and in the places outside the world there is nobody to dig a well for
local AFILL = {
	{ "Sit down and breathe until you are sure you still do", "In. Out. It is a small thing to be proud of.", 0, { hp = 1, qi = 0.02 } },
	{ "Say your own name out loud", "It sounds thin here. It is still yours.", 1, { insight = 2 } },
	{ "Think of one person who would miss you", "You find one. It helps more than it should.", 4, { insight = 1 } },
	{ "Put your hand on the wall and listen", "Something on the other side is doing the same.", 0, { insight = 2 } },
	{ "Take a small piece of this place with you", "Nobody stops you. That is what bothers you, later.", -4, { qi = 0.06 } },
	{ "Count your steps, forwards and back", "They don't match. You count again.", 0, { insight = 1, qi = 0.02 } },
	{ "Lie to the silence", "You tell it you are not afraid. It lets you finish.", -2, { insight = 1 } },
	{ "Tidy up after whoever was here last", "A cup, a cushion, a line of dust. It takes a minute.", 3, { insight = 1 } },
	{ "Run through your forms, slowly, once", "The air is not used to being moved.", 0, { mastery = 2 } },
	{ "Drink in the Qi, though it isn't offered", "It is very old. It goes down like cold iron.", -3, { qi = 0.08 } },
}
-- the road brings your marks back
local ECHO = {
	{ "npc_pebble_dead", "town road", "An Empty Place at the Gate", "A child begs at this gate. Not the one you remember. That one you will never see again.", { insight = 2 } },
	{ "npc_huo_dead", "town", "Cold Ash", "Someone sells smudged copies of an alchemy manual. You know whose it was.", { herbs = 1 } },
	{ "npc_lan_dead", "road war", "A Torn Badge", "A ballad about a swordswoman who died a traitor. You know the last verse is a lie.", { mastery = 2 } },
	{ "npc_zhou_dead", "town archive", "Paid Eyes", "A man in Zhou colours notes your face, and hurries off to tell someone.", { stones = -0.3 } },
	{ "npc_monk_dead", "temple ruin throne", "Something Laughing in the North", "Travellers speak of a laughing thing in the north that asks people to describe the sky, and eats the ones who say blue.", { qi = 0.1 } },
	{ "npc_ash_dead", "ruin cave", "Lost Again", "A grey-robed child watches you from a ruin, and runs.", { insight = 2 } },
	{ "npc_pebble_disciple", "any", "Your Disciple's Letter", "A letter from Pebble finds you: badly spelled, very proud. They passed their first trial.", { insight = 3 } },
	{ "npc_lan_sworn", "road war", "Your Sworn Sister's Name", "Someone tells a story about Lan Qiu. You correct the details.", { mastery = 2 } },
	{ "f_debt", "town", "The Debt Collector", "A woman with a ledger and a cudgel has your description. Your old debts have found you.", { stones = -0.4 } },
	{ "f_falsename", "any", "Someone Knows the Name", "A stranger greets you by your false name, warmly. You have no idea what that name has been up to.", { insight = 2 } },
	{ "f_dog", "any", "The Dog Again", "The stray dog is still with you. It has opinions about strangers, and it is usually right.", { hp = 1 } },
	{ "f_vow", "any", "The Sky Remembers", "Thunder rolls on a clear day, right overhead. You remember what you swore.", { story = 0.005 } },
	{ "f_grudge", "town road", "The Grudge Comes Back", "The brother of the one you settled a grudge with is waiting at the crossroads.", { mastery = 2 } },
	{ "f_carried", "any", "The One You Carried", "The stranger you carried brings friends. They fight on your side, this time.", { qi = 0.08 } },
	{ "dk_ledger", "any", "The Ledger Is Heavier Today", "You feel the red book in your pack. One more page has filled in by itself.", { qi = 0.15 } },
	{ "dk_pig", "any", "Your Pig Is Hungry", "The spirit pig glares at a field of turnips with naked ambition.", { hp = 1 } },
	{ "killed_someone", "town temple war", "Whispers", "People here lower their voices when you pass. Word of what you did travels faster than you.", { insight = 1 } },
}

-- ─────────────────────────────── build
local function nodeId(p, k) return "sd_" .. p .. "_" .. k end
local function build(STEPS, A, pre, title, loc, nodes, npcId)
	for _, n in ipairs(nodes) do
		local id = nodeId(pre, n[1])
		local s = { id = id, title = n[2], branchName = n[2], arcTitle = title, logTitle = n[2], logText = n[3], desc = n[3]:sub(1, 120), location = loc, side = true,
			loopCount = n[1]:match("^s%d$") and 2 or nil, noLoops = not n[1]:match("^s%d$") and true or nil, noInstants = true, choices = {} }
		for _, c in ipairs(n.choices or {}) do
			local o = c[5] or {}
			local to = c[4] == "end" and "__return" or (c[4]:sub(1, 1) == "@" and c[4]:sub(2)) or nodeId(pre, c[4])
			local npc = o.npc and table.clone(o.npc) or nil
			if npc and not npc.id then npc.id = npcId end
			table.insert(s.choices, { title = c[1], desc = c[2], karma = c[3], leadsTo = to, recap = c[2], fx = o.fx, flag = o.flag, req = o.req, npc = npc })
		end
		STEPS[id] = s
	end
end
S.WRONG = { sold = true, betrayed = true, robbed = true, swindled = true, turncoat = true, thief = true, enemy = true, usurped = true, foe = true, reported = true }
local function stageOf(G, id) local n = S.npc(G, id); return n and n.stage or 1 end
function S.install(STEPS, A)
	A = A or {}; A.list = A.list or {}; A.echoes = A.echoes or {}
	local seen = {}; for _, a in ipairs(A.list) do seen[a.id] = true end
	local nN, nD = 0, 0
	for _, p in ipairs(NPCS) do
		build(STEPS, A, p.id, p.name, p.loc, p.nodes, p.id); nN += #p.nodes
		local rid = "sd_" .. p.id
		local rest, wait = rid .. "_rest", rid .. "_wait"
		STEPS[wait] = { id = wait, title = p.name .. ": Not Yet", branchName = p.name .. ": not yet", arcTitle = p.name, location = p.loc, side = true, noInstants = true, loopCount = 2,
			logTitle = p.name, logText = p.name .. " is living their own life, and some things cannot be hurried. The next part of your story together waits for a stronger you.", choices = {
			{ title = "Spend a day with " .. p.name, desc = "Nothing happens. It is the kind of nothing that matters.", karma = 2, leadsTo = "__return", fx = { insight = 2 }, npc = { id = p.id, bond = 1 } },
			{ title = "Send a gift and go", desc = "Something useful, and a note.", karma = 1, leadsTo = "__return", fx = { stones = -0.3 }, npc = { id = p.id, bond = 1 } },
			{ title = "Leave them be", desc = "You will come back stronger.", karma = 0, leadsTo = "__return" } } }
		STEPS[rest] = { id = rest, title = p.name .. ", Later", branchName = p.name .. ", later", arcTitle = p.name, location = p.loc, side = true, noInstants = true, loopCount = 2,
			logTitle = p.name, logText = "Your story with " .. p.name .. " is told. You visit anyway. Some people stay part of your road after their chapter ends.", choices = {
			{ title = "Stay and eat", desc = "Old stories, and the good bowls.", karma = 2, leadsTo = "__return", fx = { hp = 1 } },
			{ title = "Practise until it's dark", desc = "Everybody here has seen your worst side already.", karma = 0, leadsTo = "__return", fx = { mastery = 3 } },
			{ title = "Say what's been on your mind", desc = "It sounds smaller, said out loud in this place.", karma = 1, leadsTo = "__return", fx = { insight = 3 } } } }
		-- part 61: the dead are not visited as if they were alive, and somebody you wronged does not pour you tea
		local gone, cold = rid .. "_gone", rid .. "_cold"
		STEPS[gone] = { id = gone, title = "Where " .. p.name .. " Was", branchName = "Where " .. p.name .. " was", arcTitle = p.name, location = p.loc, side = true, noInstants = true, loopCount = 2,
			logTitle = p.name, logText = "You go back to where " .. p.name .. " used to be. Nobody is there.", choices = {
			{ title = "Stay for a while", desc = "Nobody's waiting. You stay anyway.", karma = 2, leadsTo = "__return", fx = { insight = 2 } },
			{ title = "Put things straight before you go", desc = "It's small, and it's all that there is to do.", karma = 3, leadsTo = "__return" },
			{ title = "Go, and don't look back", desc = "You look back.", karma = 0, leadsTo = "__return" } } }
		STEPS[cold] = { id = cold, title = p.name .. " Has Not Forgotten", branchName = p.name .. " has not forgotten", arcTitle = p.name, location = p.loc, side = true, noInstants = true, loopCount = 2,
			logTitle = p.name, logText = p.name .. " remembers what you did, and will not see you today.", choices = {
			{ title = "Say that you were wrong", desc = "You say it to nobody in particular. It gets there.", karma = 5, leadsTo = "__return", fx = { insight = 3 }, npc = { id = p.id, bond = 1 } },
			{ title = "Leave what you owe, and go", desc = "You put it down where it'll be found. You don't leave a note.", karma = 3, leadsTo = "__return", fx = { stones = -0.5 } },
			{ title = "Shrug, and take the road", desc = "It goes on mattering for about a mile. Then for another mile.", karma = -3, leadsTo = "__return" } } }
		local realms = p.realms
		STEPS[rid] = { id = rid, title = p.name, branchName = p.name, arcTitle = p.name, location = p.loc, side = true, router = true, choices = {},
			route = function(G)
				local n = S.npc(G, p.id) or { stage = 1 }
				if n.dead then return gone end
				local k = n.stage or 1
				if k > 3 then return S.WRONG[n.set or ""] and cold or rest end
				if k > 1 and require(script.Parent:WaitForChild("XianCore")).storyRealm(G) < (realms[k] or 0) then return S.WRONG[n.set or ""] and cold or wait end          -- meeting someone is always open; later chapters wait for you to grow
				local v = nodeId(p.id, "s" .. k .. "_" .. tostring(n.set)); if STEPS[v] then return v end
				return nodeId(p.id, "s" .. k)
			end }
		for k = 1, 3 do local x = STEPS[nodeId(p.id, "s" .. k)]; if x then table.insert(STEPS[rid].choices, { title = x.title, leadsTo = x.id }) end end
		if not seen[rid] then table.insert(A.list, { id = rid, who = "side", start = rid, title = p.name, prio = -99 }) end
	end
	for _, d in ipairs(DARK) do
		build(STEPS, A, d.id, d.title, d.loc, d.nodes); nD += #d.nodes
		local st = STEPS[nodeId(d.id, "1")]; st.fx = { flag = "dk_" .. d.id }
		if not seen["sd_" .. d.id] then table.insert(A.list, { id = "sd_" .. d.id, who = "side", start = st.id, title = d.title, prio = -99 }) end
	end
	local hasE = false; for _, e in ipairs(A.echoes) do if e.id == "sde1" then hasE = true end end
	if not hasE then for i, e in ipairs(ECHO) do table.insert(A.echoes, { id = "sde" .. i, flag = e[1], places = e[2], title = e[3], line = e[4], text = e[4], fx = e[5], tag = "truth" }) end end
	S.stats = { npcNodes = nN, darkNodes = nD }
	S.stats.ten = S.ten(STEPS)
	return S.stats
end

-- ─────────────────────────────── ten choices at every decision
local KIND = {}          -- which people turn up in which kind of place
for _, p in ipairs(NPCS) do for w in p.places:gmatch("%S+") do KIND[w] = KIND[w] or {}; table.insert(KIND[w], p) end end
local function placeOf(loc)
	local X = require(script.Parent:WaitForChild("XianStoryX"))
	return X.place(loc)
end
local function hookNpc(p, ret)
	local meet = { title = p.meet[1], desc = p.meet[2] .. "  A person who can change your road.", karma = 0, leadsTo = "sd_" .. p.id, ret = ret, side = true, hidden = true,
		gate = function(G) local n = S.npc(G, p.id); return not (n and n.met) end }
	local again = { title = p.again[1], desc = p.again[2], karma = 0, leadsTo = "sd_" .. p.id, ret = ret, side = true, hidden = true,
		gate = function(G) local n = S.npc(G, p.id); local ch = G.storyFlow and G.storyFlow.choices and G.storyFlow.choices[ret]          -- part 71: you've only just come from there
			return n and n.met and not n.dead and not (type(ch) == "table" and ch.leadsTo == "sd_" .. p.id) or false end,
		gateWhy = function(G) local n = S.npc(G, p.id); return n and n.dead and p.dead or nil end }
	return meet, again
end
local function hookDark(d, ret)
	return { title = d.hook[1], desc = d.hook[2] .. "  A strange road, several chapters long.", karma = 0, leadsTo = nodeId(d.id, "1"), ret = ret, side = true, hidden = true,
		gate = function(G) return not (G.flags and G.flags["dk_" .. d.id]) end,
		gateWhy = function() return "You walked this strange road already in this life. Once was enough." end }
end
function S.ten(STEPS)
	local ids = {}; for id, s in pairs(STEPS) do if type(s) == "table" and type(id) == "string" then table.insert(ids, id) end end
	table.sort(ids)
	local added, steps = 0, 0
	for _, id in ipairs(ids) do
		local s = STEPS[id]
		local ch = s.choices
		if type(ch) == "table" and #ch >= 1 and #ch < 10 and not s.tenDone and not s.router and not s.isVariantNode and not s.badEnding and not s.stub
			and s.location ~= "void" and s.location ~= "real_world" and id ~= "pregame" and not id:find("^pm_pro") then
			local skip = false
			for _, c in ipairs(ch) do if c.setPath or c.hidden then skip = true end end
			local live = {}
			local sibOf = {}
			if not skip then for _, c in ipairs(ch) do
				local kill = type(c.npc) == "table" and c.npc.kill
				if c.leadsTo and not kill and not (STEPS[c.leadsTo] and STEPS[c.leadsTo].badEnding) and not sibOf[c.leadsTo] then table.insert(live, c.leadsTo); sibOf[c.leadsTo] = c end
			end end
			if not skip and #live > 0 then
				s.tenDone = true; steps += 1
				local h = hash(id)
				local ret = nil; for _, t in ipairs(live) do if t ~= "__return" then ret = t break end end
				do local on = 0; for t, c in pairs(sibOf) do if t ~= "__return" then on += 1; if c.major or c.lockFlag then on += 1 end end end; if ret and on > 1 then ret = s.isHub and id or nil end end          -- part 71: nobody wanders off in the middle of a decision (coming back used to make the first choice for you); from a hub you come back to the hub
				local main = not s.arcTitle and not s.side and ret
				local far = false; pcall(function() far = require(game:GetService("ReplicatedStorage").XianStoryX).APART[s.location or ""] == true end); if far then main = nil end          -- part 51: no child by the gate where there is no gate
				do local an = tonumber(id:match("^a(%d%d)_")); if (an and an >= 16 and not s.isHub and not id:match("_entry$") and not id:match("_exit$")) or id:match("^pm_rest_.*_scene$") then main = nil end end          -- part 68: nobody sells you a pig in the middle of a talk; those roads leave from the hubs and the open road
				local titles = {}; for _, c in ipairs(ch) do titles[c.title] = true end
				if main and #ch < 10 then          -- a person who can change your road
					local pool = KIND[placeOf(s.location)] or KIND.road
					local p = pool[h % #pool + 1]
					local a, b = hookNpc(p, ret); table.insert(ch, a); table.insert(ch, b); added += 1
				end
				if main and #ch < 10 and h % 3 ~= 1 then          -- a strange road
					local pool = {}; for _, d in ipairs(DARK) do if not d.noHook then table.insert(pool, d) end end
					table.insert(ch, hookDark(pool[(h // 7) % #pool + 1], ret)); added += 1
				end
				local vis = 0; for _, c in ipairs(ch) do if not c.hidden then vis += 1 end end
				vis += (main and 1 or 0) + ((main and h % 3 ~= 1) and 1 or 0)
				local j = 0
				local FP = (id:find("^bt_") or id:find("^og_bt_")) and BFILL or far and AFILL or FILL
				while vis < 10 and j < #FP do
					local f = FP[(h + j * 7) % #FP + 1]; j += 1
					local to = live[(j - 1) % #live + 1]
					if not titles[f[1]] and not (sibOf[to] and (sibOf[to].major or sibOf[to].lockFlag)) then          -- part 40: a side errand never stands in for a life-changing choice
						titles[f[1]] = true
						local T = STEPS[to]
						local sib = sibOf[to]
						local fx = table.clone(f[4]); if f[5] then fx.flag = f[5] end
						if type(sib.fx) == "table" and sib.fx.flag then fx.flag = sib.fx.flag end          -- a side action still does what the road needs
						table.insert(ch, { title = f[1], desc = f[2] .. (T and #live > 1 and ("  Then on to: " .. tostring(T.branchName or T.title or to) .. ".") or ""), karma = f[3], fx = fx, leadsTo = to, recap = f[2], added = true, filler = true,
							flag = sib.flag, lockFlag = sib.lockFlag, req = sib.req, gate = sib.gate, major = sib.major, npc = sib.npc })
						vis += 1; added += 1
					end
				end
			end
		end
	end
	return { steps = steps, added = added }
end
return S
