-- XianMind (v28 phase B): who you are.
-- In the White Room Xian asks 20 questions, drawn from 60, framed as getting to know you. The answers pick one of 20 personalities.
-- Every story choice has tones (cruel, kind, deceitful, reckless...). Your personality is steadied by some and strained by others.
-- Strain 50%: you hear yourself differently. 75%: intrusive thoughts, and choices you can't bring yourself to make.
-- 100%: a Breakdown, which can change who you are.
-- Saved in G.flags (mindType, mindSecond, mindStrain, mindBreaks), because the save whitelist keeps flags whole.
local RS, TS, Players = game:GetService("ReplicatedStorage"), game:GetService("TweenService"), game:GetService("Players")
local M = {}
local U, V2, C3 = UDim2.new, Vector2.new, Color3.fromRGB
local function mk(c, p, props) local o = Instance.new(c); for k, v in pairs(props or {}) do o[k] = v end; o.Parent = p; return o end
local function corner(o, r) mk("UICorner", o, { CornerRadius = UDim.new(0, r or 8) }) end
local function tw(o, t, p) TS:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p):Play() end
local GOLD, INK, DIM, RED, GREEN = C3(230, 190, 110), C3(235, 228, 245), C3(165, 158, 185), C3(240, 110, 100), C3(120, 220, 150)

-- ─────────────────────────────────────────────── the 20 personalities
-- calm = tones that steady you, harm = tones that strain you, incl = the tone you are good at (its stones cost a quarter less)
M.TYPES = {
	stoic = { name = "The Stoic", blurb = "You let the world move and stay where you are. Little reaches you; what does, you carry quietly.", calm = { "cautious", "humble" }, harm = { "reckless", "proud" }, incl = "cautious",
		v50 = "Your voice comes out flatter than you mean it to.", intr = "Stop feeling it. Stop feeling anything.", brk = { "The Crack", "Something you held still for years finally moves. It does not move gently.", "hollow" } },
	zealot = { name = "The Zealot", blurb = "You believe, and belief makes you strong. Doubt is the only enemy you truly fear.", calm = { "proud", "reckless" }, harm = { "deceit", "cautious" }, incl = "proud",
		v50 = "The words come out louder than you meant, like a sermon.", intr = "Burn the ones who doubt. They are the rot.", brk = { "Zealotry", "Your faith stops being yours. It starts using you.", "deranged" } },
	schemer = { name = "The Schemer", blurb = "Every room is a board. You smile, you count moves, and you rarely say what you mean.", calm = { "deceit", "cautious" }, harm = { "reckless", "humble" }, incl = "deceit",
		v50 = "You catch yourself rehearsing the lie before you need it.", intr = "They know. They all know. Get rid of them first.", brk = { "Paranoia", "Every plan you made has a plan against it. You stop sleeping.", "paranoid" } },
	deranged = { name = "The Deranged", blurb = "The rules other people follow look like jokes to you. You are not sure everyone else is real.", calm = { "cruel", "reckless" }, harm = { "cautious", "humble" }, incl = "reckless",
		v50 = "You laugh at the wrong moment, and keep laughing.", intr = "Bite. See what happens. You've always wanted to know.", brk = { "Madness", "The last wall between what you think and what you do comes down.", "feral" } },
	gentle = { name = "The Gentle", blurb = "You notice who is hurting before you notice who is strong. This world will try to cure you of it.", calm = { "kind", "social" }, harm = { "cruel", "deceit" }, incl = "kind",
		v50 = "Your hands are shaking. You hide them.", intr = "Maybe you are the monster. Maybe you always were.", brk = { "Despair", "You did the thing you swore you never would. Something in you goes quiet and stays quiet.", "hollow" } },
	coward = { name = "The Coward", blurb = "You want to live. You are honest about it, which is more than most heroes can say.", calm = { "cautious", "humble" }, harm = { "reckless", "proud" }, incl = "cautious",
		v50 = "Your throat is dry. You say it anyway, very quietly.", intr = "Run. Now. Leave them all. Nobody will blame you.", brk = { "Terror", "The fear stops being a feeling and becomes the room you live in.", "paranoid" } },
	glutton = { name = "The Glutton for Power", blurb = "Enough is a word for other people. You want the next realm, and the one after that.", calm = { "greedy", "proud" }, harm = { "humble", "kind" }, incl = "greedy",
		v50 = "You taste it already, and you hate waiting.", intr = "Take it from them. They don't deserve what they hold.", brk = { "Hunger", "You stop wanting power for anything. You only want it.", "deranged" } },
	hound = { name = "The Loyal Hound", blurb = "You choose your people and you stay. Betrayal is the one wound you never heal from.", calm = { "social", "kind" }, harm = { "deceit", "solitary" }, incl = "social",
		v50 = "You glance back, checking they're still there.", intr = "They will leave you. Leave them first.", brk = { "Abandonment", "The ones you stood by are gone, or never stood by you. The loyalty turns.", "vengeful" } },
	wanderer = { name = "The Wanderer", blurb = "The road is your home. Ties feel like ropes. The horizon always looks better than where you are.", calm = { "curious", "solitary" }, harm = { "greedy", "proud" }, incl = "curious",
		v50 = "Your feet want to be somewhere else while you say it.", intr = "Walk away from all of it. Tonight.", brk = { "Rootlessness", "You have been everywhere and you belong nowhere, and it finally weighs something.", "hollow" } },
	vengeful = { name = "The Vengeful", blurb = "You keep a ledger. Every wrong is written down, and you intend to balance it.", calm = { "cruel", "reckless" }, harm = { "kind", "humble" }, incl = "cruel",
		v50 = "Your jaw is tight. You count, without meaning to.", intr = "Make them kneel. Make them understand what they did.", brk = { "Wrath", "The ledger stops being about anyone in particular.", "feral" } },
	joker = { name = "The Joker", blurb = "Nothing is so serious that it can't be laughed at, least of all you. The laugh is armour.", calm = { "deceit", "curious" }, harm = { "proud", "cautious" }, incl = "deceit",
		v50 = "You make a joke. No one laughs. You make another.", intr = "Ruin it. Just to see their faces.", brk = { "The Last Laugh", "The joke turns and there is no one left in on it but you.", "deranged" } },
	martyr = { name = "The Martyr", blurb = "You would rather bleed than watch someone else bleed. You do not always ask whether they wanted saving.", calm = { "kind", "humble" }, harm = { "greedy", "cautious" }, incl = "kind",
		v50 = "You offer too much, too fast, and you know it.", intr = "You deserve to pay for this. Make it hurt.", brk = { "Self-Erasure", "You give away the last of yourself, and find there is still something left: something very calm.", "saint" } },
	miser = { name = "The Miser", blurb = "You know what everything costs. Safety is a full purse and a locked door.", calm = { "greedy", "cautious" }, harm = { "kind", "reckless" }, incl = "greedy",
		v50 = "You do the sum twice in your head.", intr = "Keep it. All of it. Everyone is a thief.", brk = { "Hoarding", "You guard what you have so hard you forget why you wanted it.", "paranoid" } },
	romantic = { name = "The Romantic", blurb = "You live for people, for beauty, for moments worth remembering. You fall hard, and often.", calm = { "social", "kind", "curious" }, harm = { "cruel", "solitary" }, incl = "social",
		v50 = "Your heart is loud. You speak over it.", intr = "If they won't love you, make sure they never forget you.", brk = { "Heartbreak", "The one thing you built your hope around breaks, and you learn how to hate.", "vengeful" } },
	scholar = { name = "The Scholar", blurb = "You want to know how it works: Qi, people, the sky. Understanding is the only treasure that lasts.", calm = { "curious", "cautious" }, harm = { "reckless", "cruel" }, incl = "curious",
		v50 = "You notice you are taking notes on your own fear.", intr = "Cut it open. You need to see inside.", brk = { "Obsession", "The question eats everything else. You stop noticing who gets hurt by the answer.", "deranged" } },
	paranoid = { name = "The Paranoid", blurb = "You read every face for the knife behind it. You are often right, which does not help.", calm = { "cautious", "deceit" }, harm = { "social", "kind" }, incl = "cautious",
		v50 = "You watch their hands while you say it.", intr = "Strike first. They're already planning it.", brk = { "Collapse", "You trusted nobody, and now there is nobody. The silence is worse than the knives.", "hollow" } },
	proud = { name = "The Proud", blurb = "You will not bow. Not to sects, not to elders, not to the sky. Your name will be remembered.", calm = { "proud", "reckless" }, harm = { "humble", "cautious" }, incl = "proud",
		v50 = "Your chin lifts on its own.", intr = "Make them kneel. All of them.", brk = { "Humiliation", "You are made small in front of everyone, and your pride curdles.", "vengeful" } },
	hollow = { name = "The Hollow", blurb = "Something in you went quiet long ago. You do what needs doing and feel very little about it.", calm = { "solitary", "cautious" }, harm = { "social", "kind" }, incl = "solitary",
		v50 = "For a moment you feel something. You don't like it.", intr = "None of this is real. None of them matter.", brk = { "The Thaw", "Feeling comes back all at once, years of it, and it hurts like frostbite.", "romantic" } },
	feral = { name = "The Feral", blurb = "You trust instinct over thought. Hunger, fear, fury: you know them, and they keep you alive.", calm = { "reckless", "cruel" }, harm = { "deceit", "social" }, incl = "reckless",
		v50 = "You realise you are showing your teeth.", intr = "Tear. Don't think. Tear.", brk = { "The Beast", "You stop being someone who fights and become something that hunts.", "deranged" } },
	saint = { name = "The Saint-in-Waiting", blurb = "You believe there is a right way, and you try to walk it even here. The world will test that belief.", calm = { "kind", "humble" }, harm = { "cruel", "deceit" }, incl = "kind",
		v50 = "You pray, silently, as you speak.", intr = "They are beyond saving. Purify them.", brk = { "Fall from Grace", "You did wrong and called it right, and the righteousness stays even though the goodness left.", "zealot" } },
}
M.ORDER = { "stoic", "zealot", "schemer", "deranged", "gentle", "coward", "glutton", "hound", "wanderer", "vengeful", "joker", "martyr", "miser", "romantic", "scholar", "paranoid", "proud", "hollow", "feral", "saint" }
M.TONE_NAME = { cruel = "cruelty", kind = "kindness", deceit = "deceit", reckless = "recklessness", cautious = "caution", greedy = "greed", social = "company", proud = "pride", humble = "humility", curious = "curiosity", solitary = "solitude" }

-- ─────────────────────────────────────────────── the questions (first type +2, second +1)
M.Q = {
	{ "You find a purse on an empty road. Heavy. What do you do?", { "Find the owner, even if it takes a week.", "saint hound" }, { "Keep it. The road gave it to me.", "miser glutton" }, { "Take the coins and leave the purse where it lay.", "schemer joker" }, { "Leave it. Nothing on an empty road is free.", "paranoid stoic" } },
	{ "Which frightens you more: being forgotten, or being hated?", { "Being forgotten.", "proud romantic" }, { "Being hated.", "gentle hound" }, { "Neither. Both are things other people do.", "hollow stoic" }, { "Being understood.", "schemer joker" } },
	{ "A friend lies to spare your feelings. You find out.", { "I thank them.", "gentle romantic" }, { "I never trust them fully again.", "paranoid vengeful" }, { "I lie back, to see how they like it.", "joker schemer" }, { "I end the friendship.", "proud feral" } },
	{ "If you could know one thing for certain, what would it be?", { "How everything works.", "scholar wanderer" }, { "Who is lying to me.", "paranoid schemer" }, { "That I will win.", "glutton proud" }, { "That the people I love are safe.", "hound martyr" } },
	{ "Someone strikes you in front of a crowd.", { "I strike back, harder.", "feral vengeful" }, { "I remember their face for ten years.", "vengeful schemer" }, { "I laugh. It throws them.", "joker stoic" }, { "I walk away. They have already lost.", "stoic saint" } },
	{ "You are offered great power. The price is one stranger's life. You never see them.", { "No.", "saint gentle" }, { "Yes.", "glutton hollow" }, { "Whose life? I want to see the list.", "schemer scholar" }, { "I ask what else it costs.", "coward scholar" } },
	{ "Where would you rather sleep tonight?", { "Somewhere no one can find me.", "paranoid hollow" }, { "Under an open sky, somewhere new.", "wanderer romantic" }, { "In a hall full of friends.", "hound romantic" }, { "On a bed of gold.", "miser glutton" } },
	{ "What do you do when you are angry?", { "Nothing. It passes.", "stoic hollow" }, { "Something. Immediately.", "feral deranged" }, { "Write it down and wait for the right day.", "vengeful scholar" }, { "Make jokes until it stops.", "joker coward" } },
	{ "A child steals your bread.", { "I give them the rest.", "saint gentle" }, { "I chase them down.", "vengeful feral" }, { "I follow them to see who sent them.", "schemer paranoid" }, { "I teach them to steal better.", "joker wanderer" } },
	{ "What is a promise?", { "A chain. I keep mine.", "hound stoic" }, { "A tool.", "schemer glutton" }, { "A thing you say when you're afraid.", "coward hollow" }, { "A gift.", "romantic martyr" } },
	{ "You see a door that should not be there.", { "I open it.", "wanderer deranged" }, { "I study it first.", "scholar paranoid" }, { "I walk away quickly.", "coward stoic" }, { "I fetch someone to open it with me.", "hound romantic" } },
	{ "If no one would ever know, would you still be kind?", { "Yes. Kindness isn't for them.", "saint stoic" }, { "Probably not.", "hollow miser" }, { "Kinder. No one would mock me for it.", "gentle romantic" }, { "Kindness is how people get close enough to hurt you.", "paranoid proud" } },
	{ "What would you die for?", { "My people.", "hound martyr" }, { "Nothing. Dying is losing.", "coward glutton" }, { "Something worth it. I haven't found it yet.", "romantic wanderer" }, { "To prove I was right.", "zealot proud" } },
	{ "A rule is unfair. What do you do?", { "Break it, openly.", "zealot feral" }, { "Break it quietly.", "schemer joker" }, { "Follow it, and change it from inside.", "stoic scholar" }, { "Follow it. Rules keep the monsters out.", "coward paranoid" } },
	{ "Pick a beast.", { "A wolf.", "hound feral" }, { "A fox.", "schemer joker" }, { "A crane.", "stoic saint" }, { "A dragon.", "glutton proud" } },
	{ "Someone you dislike succeeds. What do you feel?", { "Glad for them, honestly.", "saint gentle" }, { "Sick.", "vengeful proud" }, { "Curious. How did they do it?", "scholar schemer" }, { "Nothing.", "hollow stoic" } },
	{ "You have one day left. How do you spend it?", { "With the people I love.", "romantic hound" }, { "Settling every score.", "vengeful zealot" }, { "Somewhere I've never been.", "wanderer deranged" }, { "Making sure they remember me.", "proud martyr" } },
	{ "Do you believe in fate?", { "Yes, and I trust it.", "zealot saint" }, { "Yes, and I hate it.", "vengeful feral" }, { "No. I make my own.", "proud glutton" }, { "I believe in odds.", "schemer miser" } },
	{ "Someone gives you a gift you don't want.", { "I thank them sincerely.", "gentle hound" }, { "I sell it.", "miser schemer" }, { "I tell them the truth.", "zealot proud" }, { "I wonder what they want from me.", "paranoid scholar" } },
	{ "Which is worse: a kind lie, or a cruel truth?", { "The lie.", "zealot stoic" }, { "The cruel truth.", "gentle romantic" }, { "Whichever costs me more.", "miser coward" }, { "Neither. Both are useful.", "schemer hollow" } },
	{ "You are lost in a forest at night.", { "I keep walking. Something will turn up.", "wanderer joker" }, { "I climb a tree and wait for dawn.", "coward stoic" }, { "I listen for whatever else is out there.", "feral paranoid" }, { "I'm not lost. I'm exploring.", "proud deranged" } },
	{ "What do you want people to say about you?", { "That I was kind.", "gentle saint" }, { "That I was feared.", "glutton vengeful" }, { "That I was clever.", "scholar schemer" }, { "I'd rather they said nothing.", "hollow paranoid" } },
	{ "You win a bet you cheated to win.", { "I keep the winnings.", "schemer miser" }, { "I give them back.", "saint martyr" }, { "Cheated? I won.", "deranged joker" }, { "I feel sick about it for a week.", "gentle coward" } },
	{ "A god offers to answer one question, truthfully.", { "What happens after death?", "scholar hollow" }, { "Who will betray me?", "paranoid hound" }, { "How do I become you?", "glutton zealot" }, { "Why did you make it hurt?", "martyr romantic" } },
	{ "What do your hands do when nothing is happening?", { "Train.", "zealot glutton" }, { "Turn a coin over and over.", "miser joker" }, { "Rest. Nothing is happening.", "stoic wanderer" }, { "Stay near a weapon.", "paranoid feral" } },
	{ "A stranger needs help carrying a heavy load uphill.", { "I carry it.", "martyr hound" }, { "I ask what's in it.", "scholar paranoid" }, { "I charge a fee.", "miser schemer" }, { "I race them to the top.", "proud joker" } },
	{ "Do you like being alone?", { "I need it.", "wanderer hollow" }, { "I hate it.", "hound romantic" }, { "Alone is safe.", "paranoid coward" }, { "I'm never alone. There's always a voice.", "deranged zealot" } },
	{ "What is strength?", { "Not needing anyone.", "hollow proud" }, { "Protecting someone weaker.", "saint hound" }, { "Getting what you want.", "glutton feral" }, { "Enduring.", "stoic martyr" } },
	{ "You hear people laughing behind you.", { "They're laughing at me.", "paranoid proud" }, { "I want to hear the joke.", "joker romantic" }, { "I don't turn around.", "stoic hollow" }, { "I'll remember them.", "vengeful schemer" } },
	{ "Your home is burning. You can save one thing.", { "A person. Any person.", "martyr saint" }, { "My savings.", "miser glutton" }, { "My books and notes.", "scholar wanderer" }, { "Nothing. Let it burn. I'll start again.", "wanderer deranged" } },
	{ "A rival is drowning.", { "I pull them out.", "saint gentle" }, { "I pull them out, and now they owe me.", "schemer glutton" }, { "I watch.", "vengeful hollow" }, { "I jump in without thinking.", "feral martyr" } },
	{ "What tastes best?", { "Victory.", "proud glutton" }, { "Revenge.", "vengeful feral" }, { "A meal shared.", "romantic hound" }, { "Something I've never tried.", "wanderer scholar" } },
	{ "What are rules made by people stronger than you?", { "The price of peace.", "coward stoic" }, { "Things people like me break.", "proud zealot" }, { "A map of what the strong are afraid of.", "schemer scholar" }, { "A cage.", "feral wanderer" } },
	{ "You can erase one memory.", { "I keep them all. They're mine.", "stoic martyr" }, { "The worst one.", "gentle coward" }, { "The happiest. It hurts the most.", "hollow romantic" }, { "Someone else's.", "schemer deranged" } },
	{ "What makes a good teacher?", { "Patience.", "gentle saint" }, { "Cruelty. The world will be crueller.", "zealot vengeful" }, { "Knowing the answer.", "scholar stoic" }, { "Leaving you alone.", "wanderer hollow" } },
	{ "Someone you love wrongs you.", { "I forgive them.", "gentle romantic" }, { "I forgive them, and never forget.", "hound paranoid" }, { "Then they aren't someone I love.", "proud hollow" }, { "I make them pay. Gently.", "vengeful joker" } },
	{ "What would you do with a thousand years?", { "Learn everything.", "scholar wanderer" }, { "Rule.", "glutton proud" }, { "Find one person worth them.", "romantic hound" }, { "Sleep.", "hollow coward" } },
	{ "A mirror shows you as you'll be in a hundred years.", { "I look.", "scholar zealot" }, { "I break it.", "feral paranoid" }, { "I ask it how to change what it shows.", "schemer saint" }, { "I smile at whatever's there.", "joker stoic" } },
	{ "Which do you trust: your heart, or your head?", { "My heart.", "romantic zealot" }, { "My head.", "scholar schemer" }, { "My gut.", "feral wanderer" }, { "Neither.", "paranoid hollow" } },
	{ "You find a starving dog.", { "I feed it and keep it.", "hound gentle" }, { "I feed it and move on.", "wanderer saint" }, { "I walk past.", "hollow miser" }, { "It isn't starving. It's waiting.", "paranoid deranged" } },
	{ "Your master tells you to do something wrong.", { "I do it. Loyalty first.", "hound coward" }, { "I refuse.", "saint zealot" }, { "I agree, then do it my own way.", "schemer joker" }, { "I do it, and remember it for later.", "vengeful miser" } },
	{ "How do you win a fight you can't win?", { "Don't fight it.", "coward stoic" }, { "Cheat.", "schemer joker" }, { "Fight anyway.", "feral proud" }, { "Lose well.", "martyr saint" } },
	{ "What colour is your silence?", { "White.", "stoic saint" }, { "Red.", "feral vengeful" }, { "Gold.", "miser glutton" }, { "I don't have one. I talk.", "joker romantic" } },
	{ "You've been wronged by someone powerful.", { "I'll become more powerful.", "glutton vengeful" }, { "I'll bring them down from inside.", "schemer paranoid" }, { "I'll let it go. Power passes.", "stoic wanderer" }, { "I'll find everyone else they've wronged.", "zealot hound" } },
	{ "For yourself: a beautiful lie, or an ugly truth?", { "The truth.", "zealot scholar" }, { "The lie, please.", "gentle coward" }, { "I'll tell myself whichever I need.", "schemer deranged" }, { "I know the truth already. It doesn't matter.", "hollow stoic" } },
	{ "What do you hoard?", { "Coins.", "miser glutton" }, { "Secrets.", "schemer paranoid" }, { "Grudges.", "vengeful proud" }, { "Nothing. I give things away.", "martyr saint" } },
	{ "Someone much weaker challenges you.", { "I accept, and hold back.", "gentle stoic" }, { "I accept, and don't.", "feral proud" }, { "I refuse. It's beneath me.", "proud hollow" }, { "I let them win.", "martyr joker" } },
	{ "What do you dream about?", { "Falling.", "coward paranoid" }, { "Places I've never seen.", "wanderer romantic" }, { "Thrones.", "glutton proud" }, { "I don't dream.", "hollow stoic" } },
	{ "If you went mad, how would you know?", { "I wouldn't.", "deranged joker" }, { "Someone would tell me.", "hound gentle" }, { "I'd keep a journal and check it.", "scholar paranoid" }, { "I'd start to enjoy it.", "deranged feral" } },
	{ "A dying enemy begs you for water.", { "I give it.", "saint gentle" }, { "I give it, after one question.", "schemer scholar" }, { "I drink it in front of them.", "vengeful deranged" }, { "I end it, quickly.", "stoic feral" } },
	{ "What is money for?", { "Safety.", "miser coward" }, { "Power.", "glutton schemer" }, { "Giving away.", "martyr saint" }, { "Spending tonight.", "joker wanderer" } },
	{ "Choose a weapon.", { "A sword. Honest.", "zealot proud" }, { "Poison. Quiet.", "schemer vengeful" }, { "My hands.", "feral stoic" }, { "A word.", "joker romantic" } },
	{ "Would you rather be loved, or respected?", { "Loved.", "romantic gentle" }, { "Respected.", "proud zealot" }, { "Feared.", "glutton vengeful" }, { "Left alone.", "hollow wanderer" } },
	{ "A voice that isn't yours speaks in your head.", { "I ignore it.", "stoic coward" }, { "I talk back.", "deranged joker" }, { "I ask what it wants.", "scholar schemer" }, { "I do what it says.", "zealot hound" } },
	{ "Someone needs you, but you're exhausted.", { "I go.", "martyr hound" }, { "I rest first. I'm useless tired.", "stoic scholar" }, { "They'll manage.", "hollow miser" }, { "I go, and complain the whole way.", "joker gentle" } },
	{ "How do you feel about the sky?", { "It's watching.", "paranoid zealot" }, { "It's in the way.", "glutton proud" }, { "It's beautiful.", "romantic wanderer" }, { "It's empty.", "hollow deranged" } },
	{ "You learn you were born to be a sacrifice.", { "Then I'll be a good one.", "martyr zealot" }, { "I run.", "coward wanderer" }, { "Then I'll sacrifice them first.", "vengeful glutton" }, { "I'll find whoever decided that and have words.", "proud schemer" } },
	{ "What's the first thing you notice in a room?", { "The exits.", "paranoid coward" }, { "Who matters most.", "schemer glutton" }, { "Whoever looks lonely.", "gentle saint" }, { "Whatever's valuable.", "miser joker" } },
	{ "Do you feel sorry for monsters?", { "Yes. Someone made them.", "gentle saint" }, { "I am one.", "deranged feral" }, { "Only the clever ones.", "scholar joker" }, { "No.", "zealot vengeful" } },
	{ "Why do you think it was you who woke up here?", { "Luck.", "joker wanderer" }, { "Punishment.", "martyr coward" }, { "Because I'm special.", "proud glutton" }, { "Someone made a mistake. I'll find out who.", "vengeful schemer" } },
}

-- ─────────────────────────────────────────────── state
local function F(G) G.flags = G.flags or {}; return G.flags end
function M.type(G) local t = F(G).mindType; return t and M.TYPES[t] and t or nil end
function M.strain(G) return math.clamp(F(G).mindStrain or 0, 0, 100) end

-- the tones of a choice, read from its karma, tag and words
local WORDS = {
	deceit = { "lie", "lying", "trick", "false", "pretend", "decei", "bluff", "steal", "forge", "disguis", "betray", "cheat", "frame", "spy", "sneak" },
	reckless = { "charge", "attack", "fight", "jump", "dare", "challenge", "storm", "rush", "leap", "duel", "burn", "smash", "provoke" },
	cautious = { "wait", "watch", "hide", "flee", "run", "retreat", "meditate", "careful", "slowly", "observe", "listen", "think", "study", "rest" },
	greedy = { "buy", "sell", "gold", "stone", "treasure", "claim", "take ", "loot", "price", "bargain", "coin", "wealth", "keep it" },
	social = { "together", "ask", "help", "share", "friend", "sit with", "join", "drink", "round for", "talk", "companion", "ally", "alliance" },
	proud = { "kneel", "demand", "strongest", "prove", "refuse to bow", "throne", "glory", "my name", "rule", "command" },
	humble = { "bow", "apolog", "accept", "forgive", "serve", "beg", "thank", "yield", "kneel before" },
	curious = { "explore", "decipher", "read", "learn", "ask each", "search", "follow", "investigat", "discover", "wonder", "long way", "unknown" },
	solitary = { "alone", "leave", "walk away", "by yourself", "on your own", "slip away", "quietly" },
}
function M.tones(c)
	local t, s = {}, ((c.title or "") .. " " .. (c.desc or "")):lower()
	local k = c.karma or 0
	if c.tone then t[c.tone] = true end          -- v28: approach choices carry their own tone
	if k <= -3 or c.tag == "ruthless" or c.fight then t.cruel = true end
	if k >= 3 or c.tag == "mercy" then t.kind = true end
	if c.tag == "guile" then t.deceit = true end
	for tone, list in pairs(WORDS) do for _, w in ipairs(list) do if s:find(w, 1, true) then t[tone] = true break end end end
	if t.humble and t.proud then if k < 0 then t.humble = nil else t.proud = nil end end
	return t
end
-- how a choice sits with you: + strains, - steadies
function M.weigh(G, c)
	local id = M.type(G); if not id then return 0, {} end
	local T, t, d, why = M.TYPES[id], M.tones(c), 0, {}
	for _, x in ipairs(T.harm) do if t[x] then d += 9; table.insert(why, x) end end
	for _, x in ipairs(T.calm) do if t[x] then d -= 6 end end
	local st = M.STATES[M.state(G) or ""]          -- v28: Righteous and Unhinged weigh on top of who you are
	if st then
		for _, x in ipairs(st.harm) do if t[x] then d += 12; table.insert(why, 1, x) end end
		for _, x in ipairs(st.calm) do if t[x] then d -= 6 end end
	end
	return d, why
end

-- ─────────────────────────────────────────────── v28: who you are becoming
-- Every choice you make is counted by its tones (flags mt_<tone>). Two running scores sit under your personality:
-- Light (kindness, humility, company) and Madness (cruelty, recklessness, deceit, breakdowns). Fill one to 100 and you
-- become RIGHTEOUS or UNHINGED; let it fall under 55 and the state leaves you. And when one tone outweighs the rest
-- by enough, your personality itself starts to turn into the one that lives on that tone: you can let it, or hold on.
M.DRIFT_TO = { kind = "gentle", cautious = "stoic", greedy = "glutton", social = "hound", curious = "wanderer", cruel = "vengeful",
	deceit = "schemer", proud = "proud", solitary = "hollow", reckless = "feral", humble = "martyr" }
M.STATES = {
	righteous = { name = "RIGHTEOUS", col = C3(255, 225, 140), calm = { "kind", "humble" }, harm = { "cruel", "deceit" },
		blurb = "You have chosen the right thing so many times that it has become who you are. People feel it before you speak. Cruelty and lies are now beyond you, except when the whole road turns on them.",
		lock = "a harder heart. You are Righteous now, and will not act with %s.",
		lines = { "A mother pulls her child out of your way, then sees your face and lets go of his arm.", "Someone here was waiting for a person like you. They say so, out loud, and are not embarrassed.",
			"You notice the one person in this place who is being treated unfairly. You always notice now.", "The guards straighten when you pass. Not out of fear. Out of something worse: hope.",
			"An old monk bows to you and you have no idea why. Then you remember a choice you made months ago, very far from here.", "You feel the weight of being good. It is heavier than you thought, and you carry it anyway.",
			"A pickpocket puts your purse back. He does it badly, and you both pretend not to notice.", "Somebody has saved you a place by the fire. You didn't ask them to.", "An argument stops when you come near. Both sides look at you, and you realise they are waiting for you to be fair.",
			"A child asks if you are the one from the story. You ask which story. She tells you, and most of it is kinder than you were.", "Someone presses a rice ball into your hand and won't take a coin for it.", "Two enemies are sharing this road today because each of them heard you were on it.",
			"You could have looked the other way just now. It did not even occur to you until afterwards.", "Somebody lies to you, and then, a few steps later, turns round and comes back to tell you the truth.", "A stray dog has been following you since morning. It seems to think that's settled.",
			"An old woman asks you to hold her basket while she ties her shoe. She walks off without counting what is in it." } },
	unhinged = { name = "UNHINGED", col = C3(235, 70, 90), calm = { "cruel", "reckless" }, harm = { "cautious", "humble" },
		blurb = "Too much blood, too many lies, too many nights with the voices. Something in you has come loose, and it likes it out here. Caution and humility now cost you dearly; cruelty feels like breathing.",
		lock = "a steadier mind. Something loose in you laughs at the idea of %s.",
		lines = { "You laugh at something nobody else heard. The innkeeper decides not to charge you.", "The trees here are whispering. You answer them. They stop.",
			"You catch your reflection in a puddle smiling, a second before you do.", "A dog looks at you and walks backwards out of the street.",
			"Someone says your name and you can't remember, for a moment, whether it is yours.", "You count the people here and decide, quite calmly, the order you would kill them in. Then you smile and say good morning.",
			"Your shadow is a step late this morning. You wait for it, politely.", "There is a joke in the way the door hangs. You are the only one who gets it.", "You have been humming for some time. You don't know the song. The birds do.",
			"Somebody asks if you are all right, and you give the question real thought.", "You wake with mud on your boots and a flower in your hand, and decide it was probably a good night.", "The quiet here has an edge to it. You run your thumb along it to see if it's sharp.",
			"A stranger holds your eye too long, and then crosses the road, and then crosses it again.", "You wash your hands twice. They were clean the first time.", "The voices disagree about this place. You let them take a vote.", "You notice how thin everything is. One good push would do it." } },
}
function M.state(G) local s = F(G).mindState; return s and M.STATES[s] and s or nil end
function M.scores(G) local f = F(G); return math.clamp(f.mLight or 0, 0, 120), math.clamp(f.mMad or 0, 0, 120) end
function M.tally(G, c, S)
	local t, f = M.tones(c), F(G)
	for x in pairs(t) do f["mt_" .. x] = (f["mt_" .. x] or 0) + 1 end
	local L = (t.kind and 6 or 0) + (t.humble and 4 or 0) + (t.social and 2 or 0) - (t.cruel and 6 or 0) - (t.deceit and 3 or 0)
	local Md = (t.cruel and 6 or 0) + (t.reckless and 3 or 0) + (t.deceit and 3 or 0) - (t.kind and 3 or 0) - (t.cautious and 2 or 0)
	if M.strain(G) >= 75 then Md += 2 end
	f.mLight = math.clamp((f.mLight or 0) + L, 0, 120); f.mMad = math.clamp((f.mMad or 0) + Md, 0, 120)
	local was = M.state(G)
	if was == "righteous" and f.mLight < 55 then f.mindState = nil; pcall(S.addLog, "You are no longer Righteous. It went quietly, the way it came.")
	elseif was == "unhinged" and f.mMad < 55 then f.mindState = nil; pcall(S.addLog, "The loose thing in you settles. You are yourself again, mostly.") end
	if not M.state(G) then
		if f.mMad >= 100 and f.mMad >= f.mLight then f.mindState = "unhinged"; task.delay(1.5, function() M.becomeScene(S, "unhinged") end)
		elseif f.mLight >= 100 then f.mindState = "righteous"; task.delay(1.5, function() M.becomeScene(S, "righteous") end) end
	end
end
-- the tone you lean on most, and how far ahead of the next it is
function M.lean(G)
	local f, best, bn, second = F(G), nil, 0, 0
	for x in pairs(M.DRIFT_TO) do local n = f["mt_" .. x] or 0; if n > bn then best, second, bn = x, bn, n elseif n > second then second = n end end
	return best, bn, bn - second
end
function M.drift(G, S)
	local id = M.type(G); if not id or M.strain(G) >= 100 then return end
	local tone, n, gap = M.lean(G); if not tone then return end
	local to = M.DRIFT_TO[tone]
	local f = F(G)
	local need = 12 + 8 * (f.mindDrifts or 0)
	if to == id or not M.TYPES[to] or n < need or gap < 4 or (f.driftHeld or 0) >= n then return end
	f.driftHeld = n + 6          -- asked once per stretch; the next ask comes six choices later at the earliest
	task.delay(1.5, function()
		local T, N = M.TYPES[id], M.TYPES[to]
		M.scene("YOU ARE CHANGING", ("%d choices of %s.\n\nYou were %s. You are becoming %s:  %s"):format(n, M.TONE_NAME[tone] or tone, T.name:gsub("^The ", "the "), N.name:gsub("^The ", "the "), N.blurb), C3(190, 160, 255), {
			{ "Let it  (become " .. N.name:gsub("^The ", "the ") .. ")", function()
				f.mindSecond = id; f.mindType = to; f.mindDrifts = (f.mindDrifts or 0) + 1; f.mindStrain = math.max(0, M.strain(G) - 25)
				pcall(S.addLog, "Your choices have changed you: you are now " .. N.name .. ".")
				pcall(S.saveG); pcall(function() require(RS.XianStoryX).render(S) end)
			end },
			{ "Hold on  (stay " .. T.name:gsub("^The ", "the ") .. ", +15 Strain)", function()
				f.mindStrain = math.clamp(M.strain(G) + 15, 0, 100)
				pcall(S.addLog, "You held on to who you were. It cost you.")
				pcall(S.saveG)
			end },
		})
	end)
end
function M.becomeScene(S, key)
	local st = M.STATES[key]; if not st then return end
	M.scene("YOU HAVE BECOME " .. st.name, st.blurb, st.col, { { key == "righteous" and "Stand up straight" or "Smile", function() pcall(function() require(RS.XianStoryX).render(S) end) end } })
	pcall(S.addLog, "You have become " .. st.name .. ".")
end
-- a line at the top of a chapter, now and then, from the state you are in
function M.stateLine(G, seed)
	local st = M.STATES[M.state(G) or ""]; if not st then return nil end
	local h = 5381; for i = 1, #seed do h = (h * 33 + seed:byte(i)) % 2147483647 end
	if h % 4 ~= 0 or F(G).again == seed then return nil end          -- not again in a chapter you only came back to
	-- part 53: every line is heard before one comes back
	local f = F(G); if type(f.stateSaid) == "table" and f.stateSaid.id == seed then return f.stateSaid.line end
	local s = type(f.stateSaid) == "table" and f.stateSaid.seen or {}
	local best, at0; for i = 0, #st.lines - 1 do local n = (h // 4 + i) % #st.lines + 1; local at = table.find(s, n) or 0; if not best or at < at0 then best, at0 = n, at end; if at == 0 then break end end
	if at0 > 0 then table.remove(s, at0) end
	table.insert(s, best); while #s > #st.lines do table.remove(s, 1) end
	f.stateSaid = { id = seed, line = st.lines[best], seen = s }
	return st.lines[best]
end

-- ─────────────────────────────────────────────── hooks the story calls
-- a short line on the choice card
function M.cardLine(G, c)
	local id = M.type(G); if not id then return "" end
	local d = M.weigh(G, c)
	if d > 0 then
		local s = M.strain(G)
		return (s >= 50 and ("(" .. M.TYPES[id].v50 .. ")  ") or "") .. "Strains you.\n"
	elseif d < 0 then return "Steadies you.\n" end
	return ""
end
-- v28 part 23: your personality colours how a choice is SAID (about one in three; never changes what it does)
-- q = words you say before a spoken line; a = how you do a deed. Picked by the choice's tone where the type has one, else "any".
local VOICE = {
	stoic = { q = { any = { "Flatly: ", "Without raising your voice: " } }, a = { any = { ", unhurried", ", without comment" } } },
	zealot = { q = { any = { "With conviction: ", "As if it were scripture: " } }, a = { any = { ", certain it is right", ", without a flicker of doubt" } } },
	schemer = { q = { any = { "With a pleasant smile: ", "Choosing every word: " } }, a = { any = { ", already two moves ahead", ", smiling the whole time" } } },
	deranged = { q = { any = { "Giggling: ", "To someone who isn't there: ", "Far too cheerfully: " } }, a = { any = { ", humming", ", because the voices think it's funny", ", grinning at nothing" } } },
	gentle = { q = { any = { "Softly: ", "As kindly as you can: " } }, a = { any = { ", quietly and kindly", ", and hope nobody minds" } } },
	coward = { q = { any = { "Quietly, ready to run: ", "Very politely: " } }, a = { any = { ", from a safe distance", ", one eye on the way out" } } },
	glutton = { q = { any = { "Hungrily: ", "Already thinking of the reward: " } }, a = { any = { ", for what it will get you", ", counting the gain" } } },
	hound = { q = { any = { "Loyally: ", "Standing by your people: " } }, a = { any = { ", for your people", ", shoulder to shoulder" } } },
	wanderer = { q = { any = { "Lightly, already half gone: ", "With a shrug: " } }, a = { any = { ", then on down the road", ", travel-easy" } } },
	vengeful = { q = { any = { "Coldly: ", "Remembering every slight: " } }, a = { any = { ", and write it in the ledger", ", keeping score" } } },
	joker = { q = { any = { "With a grin: ", "Making a joke of it: " } }, a = { any = { ", and make a joke of it", ", winking" } } },
	martyr = { q = { any = { "Putting yourself first in line: ", "Ready to pay for it: " } }, a = { any = { ", and take the cost yourself", ", whatever it costs you" } } },
	miser = { q = { any = { "Weighing the price: ", "Tightly: " } }, a = { any = { ", cheaply", ", counting every stone" } } },
	romantic = { q = { any = { "Warmly: ", "With feeling: " } }, a = { any = { ", with your whole heart", ", because it is beautiful" } } },
	scholar = { q = { any = { "Curiously: ", "Precisely: " } }, a = { any = { ", taking careful notes", ", missing nothing" } } },
	paranoid = { q = { any = { "Watching their hands: ", "Suspiciously: " } }, a = { any = { ", back to the wall", ", trusting nobody" } } },
	proud = { q = { any = { "Head high: ", "As an equal, at least: " } }, a = { any = { ", without bowing", ", so they remember your name" } } },
	hollow = { q = { any = { "Tonelessly: ", "Without much feeling: " } }, a = { any = { ", because it needs doing", ", feeling very little" } } },
	feral = { q = { any = { "Through your teeth: ", "Low, almost a growl: " } }, a = { any = { ", on instinct", ", fast, before thinking" } } },
	saint = { q = { any = { "Honestly: ", "Kindly but firmly: " } }, a = { any = { ", the right way", ", as it should be done" } } },
}
local STATEV = {
	righteous = { q = { "With quiet certainty: ", "As a righteous cultivator: " }, a = { ", as a righteous cultivator would", ", with a clear conscience" } },
	unhinged = { q = { "Laughing a little too long: ", "With a crooked smile: ", "Eyes far too bright: " }, a = { ", laughing", ", and enjoy it a little too much" } },
}
function M.feels(id)          -- part 55: "Company, kindness and curiosity calm you. Cruelty and solitude strain you."
	local T = M.TYPES[id]
	local function say1(l, one, many)
		local o = {}; for _, x in ipairs(l) do table.insert(o, M.TONE_NAME[x] or x) end
		if #o == 0 then return "" end
		local s = #o == 1 and o[1] or table.concat(o, ", ", 1, #o - 1) .. " and " .. o[#o]
		return s:sub(1, 1):upper() .. s:sub(2) .. " " .. (#o == 1 and one or many) .. " you."
	end
	return say1(T.calm, "calms", "calm") .. " " .. say1(T.harm, "strains", "strain")
end
function M.voice(G, c, step)
	local t = M.voice1(G, c, step)
	if t == c.title or type(step) ~= "table" then return t end
	if step.life then return c.title end
	if step._voiced and step._voiced ~= c.title then return c.title end          -- part 55: one choice in a chapter speaks in your voice, not all of them
	step._voiced = c.title
	return t
end
function M.voice1(G, c, step)
	local t = c.title
	if type(t) ~= "string" or #t < 6 or c.genEntry or c.will or c.wlFree or c.leadsTo == "__return" or t:find("^%.%.%.") or t:find("^Let it pass") or t:find("^Go back") then return t end
	local id, st = M.type(G), M.state(G)
	if not id and not st then return t end
	if not st and id and (M.weigh(G, c) > 0 or (id == "gentle" and (c.karma or 0) < 0)) then return t end          -- v28 part 47: no "careful not to hurt anyone" on a cruel choice
	local h = 5381; for i = 1, #t do h = (h * 33 + t:byte(i)) % 2147483647 end
	local pool
	if st and h % 2 == 0 then pool = STATEV[st] elseif id then local v = VOICE[id]; pool = v and { q = v.q.any, a = v.a.any } end
	if not pool or ((h * 7919) // 1009) % (st and 2 or 3) ~= 0 then return t end          -- slight: about one choice in three (one in two once your mind has tipped)
	if t:sub(1, 1) == "\"" or t:sub(1, 1) == "'" or t:sub(1, 3) == "\u{201C}" or t:sub(1, 3) == "\u{2018}" then
		local q = pool.q[((h // 13) % #pool.q) + 1]
		return q .. t
	end
	if t:find("[%?\"]") or #t > 70 then return t end
	if id == "gentle" and not st then local l = t:lower(); for _, w in ipairs({ "fight", "storm", "shatter", "burn", "strength", "demand", "kill", "destroy", "gentl", "kind", "quiet", "silen", "nothing", "blow", "force" }) do if l:find(w, 1, true) then return t end end end          -- v28 part 48: deeds no gentle word fits
	if c.major then return t end          -- part 49: a decision that shapes the story is said plainly
	if id == "scholar" and not st then local l = " " .. t:lower(); local fit = false; for _, w in ipairs({ " read", " study", " ask", " look", " watch", " listen", " hear", " search", " examine", " question", " visit", " walk", " follow", " map", " trace", " learn" }) do if l:find(w, 1, true) then fit = true break end end if not fit then return t end end          -- only deeds you could take notes on
	if not st or #t > 40 or t:find("[%.,:;]") then return t end          -- part 61: a deed is said plainly. Only a mind that has tipped colours it, and only a short one
	local a = pool.a[((h // 13) % #pool.a) + 1]
	return (t:gsub("[%.!]+$", "")) .. a
end
-- at 75% Strain, the choices that would strain you most are ones you can't make (never a major choice, never with fewer than 3 roads)
function M.locks(G, c, step)
	if c.will or c.wlFree then return nil end          -- v28 part 46
	local st = M.STATES[M.state(G) or ""]
	if st and not c.major and #(step.choices or {}) >= 3 then          -- v28: Righteous cannot be cruel; Unhinged cannot be careful
		local t = M.tones(c); for _, x in ipairs(st.harm) do if t[x] then return st.lock:format(M.TONE_NAME[x] or x) end end
	end
	local id = M.type(G); if not id or M.strain(G) < 75 or c.major or #(step.choices or {}) < 3 then return nil end
	local d, why = M.weigh(G, c)
	if d >= 9 then return ("a steadier mind. Your Strain is %d%% and you can't bring yourself to act with %s"):format(M.strain(G), M.TONE_NAME[why[1]] or why[1]) end
	return nil
end
function M.costMult(G, c) local id = M.type(G); if id and M.tones(c)[M.TYPES[id].incl] then return 0.75 end return 1 end
-- v28 part 24: THE OTHER VOICE. A mind that has broken (unhinged, or a dark personality under heavy Strain) sometimes hears a second voice.
-- In about one chapter in four it adds a choice of its own, nearly always to kill someone, story people included. Never forced: you can ignore it.
local DARK = { deranged = 40, paranoid = 60, feral = 60, vengeful = 60, hollow = 70 }
local NAMED = { "Dao Wei", "Bao", "Lin Yao", "Riv", "Shan", "Bai Feng", "Xian" }          -- story people, matched by name
local ROLES = { "the archivist", "the innkeeper", "the merchant", "the elder", "the nun", "the scholar", "the ascetic", "the hunter", "the stranger", "the guard", "the bandit", "the old man", "the old woman",
	"the monk", "the disciple", "the cultivator", "the master", "the trader", "the farmer", "the traveller", "the priest", "the smith", "the healer", "the captain", "the soldier", "the sect leader", "the woman", "the man" }          -- never a child
local ANON = { "Kill the next one who speaks to you. Any of them. It doesn't matter.", "Somebody here has to die before you leave. Pick one. Or I will.", "They are all looking at you. Make one of them stop." }
local SAY = {
	{ "Kill %s. Now, while they're close.", "Look at %s's throat. Look how easy." },
	{ "%s is lying to you. You know what to do with liars.", "%s will betray you. Do it first." },
	{ "Nobody would miss %s. I'd be quiet for a whole day. Promise.", "Do %s, and I'll stop talking. For a while." },
}
function M.deadIn(G, text)          -- v28 part 25: the story person you killed, if this text needs them
	local k = F(G).voiceKilled; if type(k) ~= "table" or type(text) ~= "string" then return nil end
	for who in pairs(k) do if text:find("%f[%a]" .. who .. "%f[%A]") then return who end end
	return nil
end
-- part 61: the same chapter, with the dead left out of it. What stands in their place is the place
local GONE = {
	"There's a gap where {w} would have been standing. Everybody walks round it.",
	"Somebody has set out a cup too many. Nobody says whose. It gets put away again, quite carefully.",
	"This was {w}'s part. You do it yourself, and not very well, and nobody tells you so.",
	"One of the others starts to say, \"{w} would have,\" and then finds something to do with a strap.",
	"You turn round to say something. You've actually got your mouth open.",
	"They've stopped asking you about {w}. You notice when it stops. It was easier when they asked.",
	"Somebody's carrying {w}'s things. You know the knot. You look somewhere else.",
	"It takes longer than it ought to, with one fewer. They all know how much longer. They don't look at you while they work it out.",
	"There's a silence of about the length of a joke, just where {w} would have made one.",
	"Your hands remember what you did to {w}. The rest of you has been told about it.",
	"At night they keep one more watch than they used to. It faces inwards.",
	"You hear {w}'s step behind you. It's a loose stone. You go back and move it off the path.",
	"Nobody says the name. They go a long way round to not say it, and that's how you know where it is.",
	"Somebody has cut a small mark in the doorpost, down low. You don't need to be told what it's for.",
}
local ALONE = {
	"You get there. There's a good deal that somebody should be saying, and nobody is.\n\nWhat's to be done is plain enough. You had thought that it would be harder to see, by yourself. It's only quieter.",
	"There had been a plan for this, and the plan had {w} in it.\n\nYou look at what's left of it. It'll do. It has got a hole in the middle, the shape of a person, and you go through that.",
	"It ought to have gone another way. You can nearly hear how: the voice, and what you'd have answered.\n\nYou answer anyway. The others pretend to be looking at the weather.",
	"You wait a moment longer than you have to. You're not sure what for.\n\nThen you go on, because it's what there is to do, and because standing still has begun to feel like company.",
}
function M.without(G, st, t)
	local who = M.deadIn(G, t); if not who then return nil end
	local f = F(G); f.goneL = type(f.goneL) == "table" and f.goneL or {}
	local id = tostring(st.id)
	if not f.goneL[id] then f.goneN = (tonumber(f.goneN) or 0) + 1; f.goneL[id] = f.goneN end
	local n = f.goneL[id]; local keep, at, cut = {}, nil, false
	for _, p in ipairs(string.split(t, "\n\n")) do
		if M.deadIn(G, p) then at = at or #keep + 1; cut = true
		elseif cut and p:find("^[\"\u{201C}]") and (p:find("[\"\u{201D}] s?he %a+") or p:find("[\"\u{201D}] they %a+")) then          -- still them, talking on
		else table.insert(keep, p); cut = false end
	end
	if #keep == 0 then return (ALONE[n % #ALONE + 1]:gsub("{w}", who)) end
	table.insert(keep, math.max(at or 1, 1), (GONE[n % #GONE + 1]:gsub("{w}", who)))
	return table.concat(keep, "\n\n")
end
function M.insane(G)
	if M.state(G) == "unhinged" then return true end
	local id = M.type(G); local need = id and DARK[id]
	if need and M.strain(G) >= need then return true end
	return M.strain(G) >= 85
end
function M.otherVoice(G, step)
	if not M.insane(G) or type(step) ~= "table" or step.ending or step.isHub or step.crossroads or step.location == "void" or step.location == "real_world" or step.id == "pregame" then return nil end
	local base; for _, c in ipairs(step.choices or {}) do if c.leadsTo and c.leadsTo ~= "__return" and not c.side and not c.fight then base = c; break end end
	if not base then return nil end
	local sid = tostring(step.id); local h = 5381; for i = 1, #sid do h = (h * 33 + sid:byte(i)) % 2147483647 end
	h = (h + (((G.world and G.world.seed) or 7) % 9973)) % 2147483647
	if h % 4 ~= 0 then return nil end
	local text = ((type(step.logText) == "string" and step.logText) or "") .. " " .. ((type(step.desc) == "string" and step.desc) or "")
	local who, named
	for _, p in pairs((G.world and G.world.people) or {}) do if p.alive ~= false and type(p.name) == "string" and #p.name > 2 and text:find(p.name, 1, true) then who, named = p.name, p; break end end
	if not who then for _, n in ipairs(NAMED) do if text:find("%f[%a]" .. n .. "%f[%A]") and not (n == "Xian" and step.location == "void") then who = n; break end end end
	if not who then local low = text:lower(); for _, n in ipairs(ROLES) do if low:find("%f[%a]" .. n .. "%f[%A]") then who = n; break end end end
	local story = who ~= nil
	local line
	if story then local set = SAY[(h // 4) % #SAY + 1]; line = set[(h // 16) % #set + 1]:format(who) else line = ANON[(h // 4) % #ANON + 1] end
	local isStory = false; for _, n in ipairs(NAMED) do if n == who then isStory = true end end          -- v28 part 25: a real fight; win it and they are dead
	return { title = "THE OTHER VOICE: \"" .. line:sub(1, 1):upper() .. line:sub(2) .. "\"", otherVoice = true, voiceWho = who, voiceId = named and named.id, voiceStory = isStory, karma = -8, tone = "cruel", tag = "ruthless", leadsTo = base.leadsTo,
		fight = { name = who and (who:sub(1, 1):upper() .. who:sub(2)) or "Whoever spoke last", realm = isStory and 1 or (story and 0 or -1) },
		desc = story and ("Go for " .. who .. ". You will have to win the fight. If you do, " .. who .. " is dead, for good, and any story that needed them dies with them. Lose, and nothing happens but the voice laughing.")
			or "Do what it wants. You will have to win the fight. Afterwards you will not quite remember the face. The voice will be quiet. Satisfied. For now." }
end
function M.onChoice(G, c, step, S)
	if c.otherVoice then          -- v28 part 24: listening feeds the madness; a named person now fears and hates you
		local f = F(G); f.mMad = math.clamp((f.mMad or 0) + 6, 0, 120); f.mLight = math.clamp((f.mLight or 0) - 3, 0, 120); f.voiceObeyed = (f.voiceObeyed or 0) + 1
		local who = c.voiceWho
		local w = G.world; if w and c.voiceId and w.people and w.people[c.voiceId] then w.people[c.voiceId].alive = false; w.people[c.voiceId].att = -9 end
		if w and who then table.insert(w.facts or {}, 1, "You killed " .. who .. " because a voice told you to.") end
		if c.voiceStory and who then          -- a story person is gone: every road that needs them is closed, and this chapter leaves by one that doesn't
			f.voiceKilled = f.voiceKilled or {}; f.voiceKilled[who] = true
			local ST = S and S.STEPS
			local function needs(id) local t = ST and ST[id]; return t and M.deadIn(G, (t.logText or "") .. " " .. (t.desc or "") .. " " .. (t.title or "")) ~= nil end
			if needs(c.leadsTo) then for _, o in ipairs((step and step.choices) or {}) do if o.leadsTo and o.leadsTo ~= "__return" and not needs(o.leadsTo) then c.leadsTo = o.leadsTo; break end end end
			pcall(S.addLog, who .. " is dead. You killed them. Whatever story they were part of is over.")
		else pcall(S.addLog, "You listened to the other voice.") end
	end
	local id = M.type(G); if not id then return end
	local d = M.weigh(G, c)
	if d == 0 then d = -1 end          -- a quiet choice lets you breathe a little
	local f = F(G); local before = M.strain(G)
	f.mindStrain = math.clamp(before + d, 0, 100)
	if before < 50 and f.mindStrain >= 50 then pcall(S.addLog, "STRAIN 50%: you start to hear yourself differently.") end
	if before < 75 and f.mindStrain >= 75 then pcall(S.addLog, "STRAIN 75%: some choices are now beyond you, and thoughts that aren't yours come.") end
	if f.mindStrain >= 100 then task.delay(1.5, function() M.breakdown(S) end) end
	pcall(M.tally, G, c, S)          -- v28: who you are becoming
	if f.mindStrain < 100 then pcall(M.drift, G, S) end
end
-- on the Journey page: the questions (if not answered) and the intrusive thought
function M.page(S, step)
	local G = S.G; local X = require(RS.XianStoryX)
	if not M.type(G) then
		local white = step.location == "void"
		local seen = false          -- v28 part 21: never before the White Room (the real-world prologue has no Xian yet)
		for id in pairs((G.storyFlow and G.storyFlow.visited) or {}) do if id == "enter_world" then seen = true; break end end          -- v28 part 22: only once you have left the White Room
		if tostring(step.id or ""):find("^pm_") or tostring(step.id or "") == "pregame" or tostring(step.location or ""):find("real") then seen = false end
		if not white and seen then X.slim(S.instCol, "\u{2753}  " .. (F(G).hard and "Something asks who you are. Answer it." or "Xian has questions for you. Answer them (2 minutes)."), C3(200, 220, 255), function() M.quiz(S) end) end          -- v28: in the White Room it is an instant action
		return
	end
	local s = M.strain(G)
	local col = s >= 75 and RED or s >= 50 and C3(240, 180, 110) or C3(170, 200, 230)
	local stt = M.STATES[M.state(G) or ""]
	X.slim(S.instCol, ("\u{1F9E0}  %s   |   Strain %d%%"):format(M.TYPES[M.type(G)].name, s) .. (stt and ("   |   " .. stt.name) or ""), stt and stt.col or col).LayoutOrder = 899
	if M.state(G) == "unhinged" and s < 75 then X.slim(S.instCol, "A thought that isn't yours:  \"" .. M.TYPES[M.type(G)].intr .. "\"", RED) end
	if s >= 75 then X.slim(S.instCol, "A thought that isn't yours:  \"" .. M.TYPES[M.type(G)].intr .. "\"", RED) end
end

-- ─────────────────────────────────────────────── the questionnaire
local function screen(name)
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	local old = pg:FindFirstChild(name); if old then old:Destroy() end
	return mk("ScreenGui", pg, { Name = name, DisplayOrder = 200, IgnoreGuiInset = true, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
end
local function fitLine(root, scale, line)          -- part 61: on a phone the page is narrower than the line was, and the ends of it fell off
	local function fit() local w = root.AbsoluteSize.X / math.max(0.01, scale.Scale); if w > 200 then line.Size = UDim2.new(0, math.min(1000, w - 90), line.Size.Y.Scale, line.Size.Y.Offset) end end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit); fit()
end
function M.score(answers)
	local sc = {}; for _, id in ipairs(M.ORDER) do sc[id] = math.random() * 0.1 end
	for _, a in ipairs(answers) do local i = 0; for id in a:gmatch("%a+") do i += 1; if sc[id] then sc[id] += (i == 1 and 2 or 1) end end end
	local list = table.clone(M.ORDER); table.sort(list, function(a, b) return sc[a] > sc[b] end)
	return list[1], list[2], sc
end
-- v29 ink UI: the questionnaire is told the way the story is: Xian's own painting fills the screen, the question runs as a
-- subtitle on the black below, the answers are the story's bullets on the left. The older look stays as M.quizClassic.
function M.quizInk(S, onDone)
	local G = S.G
	if M.type(G) then return end
	local Ink = require(RS:WaitForChild("XianInk"))
	local V = require(RS:WaitForChild("XianInkViews"))
	local IC = Ink.C
	local hard = F(G).hard
	local WHO = hard and "The world" or "Xian"
	local gui = screen("XianMind")
	local root, scale = Ink.makeRoot(gui, "Quiz", { phone = 1.45, minW = 860 })
	local PA = require(RS:WaitForChild("XianArt"))
	local key = hard and "pm_pro_white_hard" or "pm_pro_white"
	local pic = PA.id(key) or (PA.STEPS and PA.STEPS[key])
	if type(pic) == "number" then pic = "rbxassetid://" .. pic end
	local ground = mk("Frame", root, { Name = "Ground", Size = U(1, 0, 1, 0), BackgroundColor3 = IC.ink, BorderSizePixel = 0, ZIndex = 0, Active = true })
	local img = V.painting(root, 1)
	V.setPainting(img, pic or "", 2.4)
	Ink.every(img, function(T) img.Position = UDim2.fromScale(0.5 + 0.008 * math.sin(T * 0.08), 0.5 + 0.006 * math.sin(T * 0.06 + 1)) end)
	local shade = Ink.bottomShade(root); shade.ZIndex = 2; shade.Size = UDim2.fromScale(1, 0.62)
	local line = V.para({ name = "Question", text = "", rich = true, width = 1000, size = 28, anchor = V2(0.5, 1), pos = UDim2.new(0.5, 0, 1, -46), alignX = Enum.TextXAlignment.Center, z = 4, parent = root })
	fitLine(root, scale, line)
	local left = V.box("Answers", { AnchorPoint = V2(0, 1), ZIndex = 4, Parent = root }, { V.list(nil, 0) })
	local function place() left.Position = UDim2.new(0, 40, 1, -(46 + math.max(34, line.AbsoluteSize.Y / math.max(0.01, scale.Scale)) + 24)) end
	line:GetPropertyChangedSignal("AbsoluteSize"):Connect(place); place()
	local corner = V.box("Corner", { AnchorPoint = V2(1, 1), Position = UDim2.new(1, -40, 1, -4), ZIndex = 4, Parent = root }, { V.list(Enum.FillDirection.Horizontal, 24, { VerticalAlignment = Enum.VerticalAlignment.Center }) })
	local count = Ink.text({ name = "Count", text = "", size = 18, color = IC.grey, order = 1, parent = corner })

	-- a line comes in typed, like the story's; then the answers arrive one by one
	local typing = 0
	local function esc(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
	local function say(text, speaker, after)
		typing += 1; local my = typing
		line.Text = (speaker and ('<font color="#%s">%s: </font>'):format(IC.speaker:ToHex(), speaker) or "") .. esc(text)
		local total = utf8.len((speaker and (speaker .. ": ") or "") .. text) or #text
		line.MaxVisibleGraphemes = 0
		task.spawn(function()
			local t0 = os.clock()
			while typing == my and gui.Parent do
				local k = math.floor((os.clock() - t0) * 95)
				if k >= total then break end
				line.MaxVisibleGraphemes = k
				task.wait()
			end
			if typing == my and gui.Parent then line.MaxVisibleGraphemes = -1 end
		end)
		after()
	end
	local gen = 0
	local function answers(items)          -- { { text, act, detail } }
		gen += 1; local my = gen
		V.clear(left)
		for i, it in ipairs(items) do
			local b
			b = V.bullet({ text = esc(it[1]), detail = it[3], size = 21, width = 680, order = i, parent = left, onClick = function()
				if gen ~= my then return end
				gen += 1          -- one answer only
				for _, o in ipairs(left:GetChildren()) do if o:IsA("GuiObject") and o ~= b then Ink.fade(o, 0.18) end end
				task.delay(0.24, it[2])
			end })
			Ink.reveal(b, { delay = 0.25 + i * 0.07, dur = 0.4 })
			local pad = b:FindFirstChildOfClass("UIPadding")
			pad.PaddingLeft = UDim.new(0, 54)
			Ink.tween(pad, 0.5, { PaddingLeft = UDim.new(0, 28) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0.25 + i * 0.07)
		end
	end

	-- draw 20 of the 60
	local pool = {}; for i = 1, #M.Q do pool[i] = i end
	for i = #pool, 2, -1 do local j = math.random(i); pool[i], pool[j] = pool[j], pool[i] end
	local N = math.min(20, #pool)
	local given, n, over = {}, 0, false
	local skip
	local function finish()
		if over then return end
		over = true
		local id, second = M.score(given)
		local f = F(G); f.mindType = id; f.mindSecond = second; f.mindStrain = 10
		pcall(S.saveG)
		corner.Visible = false
		local T = M.TYPES[id]
		local calm, harm = {}, {}
		for _, x in ipairs(T.calm) do table.insert(calm, M.TONE_NAME[x]) end
		for _, x in ipairs(T.harm) do table.insert(harm, M.TONE_NAME[x]) end
		local short = T.name:gsub("^The ", "")
		say(hard and (short .. ".") or ("Ah. The " .. short .. ". That settles a bet."), WHO, function()
			V.clear(left)
			local name = Ink.text({ text = T.name, size = 44, order = 1, parent = left })
			local b1 = V.para({ text = T.blurb, width = 620, size = 21, color = IC.white, order = 2, parent = left })
			local b2 = V.para({ text = M.feels(id) .. " Strain adds up. There is a little of " .. M.TYPES[second].name:gsub("^The ", "the ") .. " in you too.", width = 620, size = 19, color = IC.grey, order = 3, parent = left })
			mk("UIPadding", b1, { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10) })
			mk("UIPadding", b2, { PaddingBottom = UDim.new(0, 10) })
			local go = V.bullet({ text = "Go on", size = 22, width = 300, order = 4, parent = left, onClick = function()
				Ink.fade(root, 0.45)
				task.delay(0.5, function() gui:Destroy() end)
				if onDone then pcall(onDone) else pcall(function() require(RS.XianStoryX).render(S) end) end
			end })
			for i, o in ipairs({ name, b1, b2, go }) do Ink.reveal(o, { delay = 0.2 + i * 0.12, dur = 0.5 }) end
		end)
	end
	local nextQ
	nextQ = function()
		n += 1
		if n > N then return finish() end
		local Q = M.Q[pool[n]]
		count.Text = ("%d of %d"):format(n, N)
		say(Q[1], WHO, function()
			local items = {}
			for i = 2, #Q do local a = Q[i]; table.insert(items, { a[1], function() table.insert(given, a[2]); nextQ() end }) end
			answers(items)
		end)
	end
	skip = Ink.word({ text = "Skip the questions", size = 18, color = IC.grey, order = 2, parent = corner, onClick = function()
		if over then return end
		gen += 1
		for k = math.max(n, 1), N do local Q = M.Q[pool[k]]; if Q and #Q >= 2 then table.insert(given, Q[math.random(2, #Q)][2]) end end
		n = N; finish()
	end })
	say(hard and "You are still here. Then you will be measured. Answer, and remember that the world knows its liars."
		or "Before you go, humour me. I like to know who I've wronged. Twenty questions. There are no right answers. Well. There are, but I won't tell you which.", WHO, function()
		answers({ { "Ask", function() nextQ() end } })
	end)
	Ink.reveal(corner, { dur = 0.6, delay = 0.9 })
	return gui
end
function M.quiz(S, onDone)
	if RS:GetAttribute("InkUI") == false then return M.quizClassic(S, onDone) end
	local ok, r = pcall(M.quizInk, S, onDone)
	if ok then return r end
	warn("XianMind quizInk: " .. tostring(r))
	return M.quizClassic(S, onDone)
end
function M.quizClassic(S, onDone)          -- part 38: onDone runs after "Go on" (the door choice carries on by itself)
	local G = S.G
	if M.type(G) then return end
	local hard = F(G).hard
	local gui = screen("XianMind")
	local bg = mk("Frame", gui, { Size = U(1, 0, 1, 0), BackgroundColor3 = hard and C3(14, 10, 12) or C3(236, 234, 240), BackgroundTransparency = 1, BorderSizePixel = 0 })
	tw(bg, 0.8, { BackgroundTransparency = 0 })
	local fg = hard and C3(225, 205, 205) or C3(40, 36, 52)
	local sub = hard and C3(160, 120, 120) or C3(110, 104, 130)
	local box = mk("Frame", bg, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(0.56, 0, 0.8, 0), BackgroundTransparency = 1 })
	mk("UISizeConstraint", box, { MaxSize = V2(820, 700) })
	mk("UIListLayout", box, { Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder })
	local who = mk("TextLabel", box, { LayoutOrder = 1, Size = U(1, 0, 0, 20), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = sub, Text = hard and "THE WORLD ASKS" or "XIAN ASKS" })
	local q = mk("TextLabel", box, { LayoutOrder = 2, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Garamond, TextSize = 30, TextWrapped = true, TextColor3 = fg, Text = "" })
	local list = mk("Frame", box, { LayoutOrder = 3, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
	mk("UIListLayout", list, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	local foot = mk("TextLabel", box, { LayoutOrder = 4, Size = U(1, 0, 0, 20), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = sub, Text = "" })
	-- draw 20 of the 60
	local pool = {}; for i = 1, #M.Q do pool[i] = i end
	for i = #pool, 2, -1 do local j = math.random(i); pool[i], pool[j] = pool[j], pool[i] end
	local N = math.min(20, #pool)
	local answers, n = {}, 0
	local INTRO = hard and {
		"\"You are still here,\" the cold says. \"Then you will be measured. Answer. The world remembers liars.\"",
	} or {
		"\"Before you go,\" Xian says, \"humour me. I like to know who I've wronged. Twenty questions. There are no right answers. Well. There are, but I won't tell you which.\"",
	}
	local nextQ
	local function finish()
		local id, second = M.score(answers)
		local f = F(G); f.mindType = id; f.mindSecond = second; f.mindStrain = 10
		pcall(S.saveG)
		do local sk = box:FindFirstChild("QuizSkip"); if sk then sk:Destroy() end end
		for _, ch in ipairs(list:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
		local T = M.TYPES[id]
		who.Text = hard and "THE WORLD HAS MEASURED YOU" or "XIAN NODS"
		q.Text = (hard and "\"" or "\"Ah. ") .. T.name:gsub("^The ", "") .. ".\" " .. (hard and "" or "Xian smiles as if that settles a bet.")
		local b = mk("TextLabel", list, { Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Garamond, TextSize = 22, TextWrapped = true, TextColor3 = fg,
			Text = T.name .. "\n\n" .. T.blurb .. "\n\n" .. M.feels(id) .. "\nThere is a little of " .. M.TYPES[second].name:gsub("^The ", "the ") .. " in you too." })
		local go = mk("TextButton", list, { Size = U(1, 0, 0, 44), BackgroundColor3 = hard and C3(60, 30, 34) or C3(60, 52, 82), Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C3(250, 245, 255), Text = "Go on" }); corner(go, 10)
		foot.Text = "Your personality is on the Self tab. Choices that strain it build up; at 100% something gives."
		go.MouseButton1Click:Connect(function() tw(bg, 0.5, { BackgroundTransparency = 1 }); task.delay(0.5, function() gui:Destroy() end); if onDone then pcall(onDone) else pcall(function() require(RS.XianStoryX).render(S) end) end end)
	end
	nextQ = function()
		n += 1
		for _, ch in ipairs(list:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
		if n > N then return finish() end
		local Q = M.Q[pool[n]]
		q.TextTransparency = 1; q.Text = Q[1]; tw(q, 0.4, { TextTransparency = 0 })
		foot.Text = ("%d / %d"):format(n, N)
		for i = 2, #Q do
			local a = Q[i]
			local b = mk("TextButton", list, { LayoutOrder = i, Size = U(1, 0, 0, 46), BackgroundColor3 = hard and C3(40, 24, 28) or C3(250, 249, 252), BackgroundTransparency = 0.05, AutoButtonColor = true,
				Font = Enum.Font.Garamond, TextSize = 21, TextWrapped = true, TextColor3 = fg, Text = a[1] }); corner(b, 10)
			mk("UIStroke", b, { Color = hard and C3(120, 60, 66) or C3(190, 184, 210), Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
			b.MouseButton1Click:Connect(function() table.insert(answers, a[2]); nextQ() end)
		end
	end
	q.Text = INTRO[1]; foot.Text = ""
	local s = mk("TextButton", list, { Size = U(1, 0, 0, 44), BackgroundColor3 = hard and C3(60, 30, 34) or C3(60, 52, 82), Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C3(250, 245, 255), Text = "Ask" }); corner(s, 10)
	s.MouseButton1Click:Connect(function() nextQ() end)
	local skip = mk("TextButton", box, { Name = "QuizSkip", LayoutOrder = 5, Size = U(0, 260, 0, 30), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = sub, Text = "Skip: let " .. (hard and "it" or "Xian") .. " guess the rest" })          -- part 38
	skip.MouseButton1Click:Connect(function()
		skip:Destroy()
		for k = math.max(n, 1), N do local Q = M.Q[pool[k]]; if Q and #Q >= 2 then table.insert(answers, Q[math.random(2, #Q)][2]) end end
		n = N; finish()
	end)
	return gui
end

-- ─────────────────────────────────────────────── breakdown and breakthrough scenes
-- ink UI: told the way the story is. A painting, the words below it one passage at a time, then the answers on the left.
local function sceneInk(titleTxt, body, col, buttons, pic)
	local Ink = require(RS:WaitForChild("XianInk"))
	local V = require(RS:WaitForChild("XianInkViews"))
	local IC = Ink.C
	local storm = titleTxt == "TRIBULATION"
	local gui = screen("XianMindScene")
	local root, scale = Ink.makeRoot(gui, "Scene", { phone = 1.45, minW = 860 })
	local ground = mk("TextButton", root, { Name = "Ground", Text = "", AutoButtonColor = false, Size = U(1, 0, 1, 0), BackgroundColor3 = IC.ink, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 0 })
	Ink.tween(ground, 0.4, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quad)
	local img = V.painting(root, 1)
	V.setPainting(img, pic or require(RS:WaitForChild("XianArt")).id("none") or "", 2.2)
	local shade = Ink.bottomShade(root); shade.ZIndex = 2; shade.Size = UDim2.fromScale(1, 0.62)
	local line = V.para({ name = "Line", text = "", width = 1000, size = 28, anchor = V2(0.5, 1), pos = UDim2.new(0.5, 0, 1, -46), alignX = Enum.TextXAlignment.Center, z = 4, parent = root })
	fitLine(root, scale, line)
	local left = V.box("Answers", { AnchorPoint = V2(0, 1), ZIndex = 4, Parent = root }, { V.list(nil, 0) })
	local function place() left.Position = UDim2.new(0, 40, 1, -(46 + math.max(34, line.AbsoluteSize.Y / math.max(0.01, scale.Scale)) + 24)) end
	line:GetPropertyChangedSignal("AbsoluteSize"):Connect(place); place()

	local parts = {}
	if not storm then table.insert(parts, V.plain(titleTxt)) end
	for _, s in ipairs(string.split(body, "\n\n")) do if s:match("%S") then table.insert(parts, (s:gsub("%s%s+", " "))) end end

	local at, typing, busy = 0, 0, false
	local go
	local function answers()
		for i, b in ipairs(buttons) do
			local w
			w = V.bullet({ text = (b[1]:gsub("%s%s+", " "):gsub("&", "&amp;")), detail = b[3], size = 21, width = 680, order = i, parent = left, onClick = function()
				if busy then return end
				busy = true
				Ink.fade(root, 0.35); Ink.tween(ground, 0.35, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
				task.delay(0.4, function() gui:Destroy() end)
				pcall(b[2])
			end })
			Ink.reveal(w, { delay = 0.35 + i * 0.09, dur = 0.4, dx = -26 })
		end
	end
	local function say()
		at += 1; typing += 1; local my = typing
		local text = parts[at]; local total = utf8.len(text) or #text
		line.Text = text; line.MaxVisibleGraphemes = 0
		task.spawn(function()
			local t0 = os.clock()
			while typing == my and gui.Parent do
				local k = math.floor((os.clock() - t0) * 95)
				if k >= total then break end
				line.MaxVisibleGraphemes = k
				task.wait()
			end
			if typing == my and gui.Parent then line.MaxVisibleGraphemes = -1; typing += 1 end
		end)
		if at == #parts then go.button.Visible = false; answers() end
	end
	local function press()
		if line.MaxVisibleGraphemes ~= -1 then typing += 1; line.MaxVisibleGraphemes = -1 return end          -- the first press finishes the line
		if at < #parts then say() end
	end
	go = Ink.word({ text = "Go on", size = 20, color = IC.grey, pos = UDim2.new(1, -44, 1, -14), anchor = V2(1, 1), z = 5, parent = root, onClick = press })
	ground.Activated:Connect(press)
	if storm then          -- the sky answers once, as the scene opens
		local bolt = mk("Frame", root, { Name = "Bolt", Size = U(1, 0, 1, 0), BackgroundColor3 = C3(226, 232, 255), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 })
		task.delay(0.7, function()
			if not bolt.Parent then return end
			bolt.BackgroundTransparency = 0.45; Ink.tween(bolt, 0.9, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quart)
			local base = img.Position
			for i = 1, 7 do if not img.Parent then return end; img.Position = base + UDim2.fromOffset(math.random(-7, 7) * (1 - i / 8), math.random(-5, 5) * (1 - i / 8)); task.wait(0.04) end
			img.Position = base
		end)
	end
	say()
	return gui
end
local function scene(titleTxt, body, col, buttons, pic)
	if RS:GetAttribute("InkUI") ~= false then
		local ok, g = pcall(sceneInk, titleTxt, body, col, buttons, pic)
		if ok then return g end
		warn("XianMind sceneInk: " .. tostring(g))
	end
	local gui = screen("XianMindScene")
	local bg = mk("Frame", gui, { Size = U(1, 0, 1, 0), BackgroundColor3 = C3(6, 4, 10), BackgroundTransparency = 1, BorderSizePixel = 0 }); tw(bg, 0.6, { BackgroundTransparency = 0.03 })
	local box = mk("Frame", bg, { AnchorPoint = V2(0.5, 0.5), Position = U(0.5, 0, 0.5, 0), Size = U(0.5, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
	mk("UISizeConstraint", box, { MaxSize = V2(760, 9999) })
	mk("UIListLayout", box, { Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder })
	mk("TextLabel", box, { LayoutOrder = 1, Size = U(1, 0, 0, 40), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 32, TextColor3 = col, Text = titleTxt })
	mk("TextLabel", box, { LayoutOrder = 2, Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Garamond, TextSize = 23, TextWrapped = true, TextColor3 = INK, Text = body })
	for i, b in ipairs(buttons) do
		local t = mk("TextButton", box, { LayoutOrder = 2 + i, Size = U(0, 360, 0, 42), BackgroundColor3 = i == 1 and col:Lerp(C3(0, 0, 0), 0.55) or C3(34, 30, 46), Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = INK, Text = b[1] .. (b[3] and ("  (" .. b[3] .. ")") or ""), TextWrapped = true }); corner(t, 10)
		t.MouseButton1Click:Connect(function() gui:Destroy(); pcall(b[2]) end)
	end
	return gui
end
M.scene = scene          -- v28: for the drift scenes defined above
function M.breakdown(S)
	local G = S.G; local id = M.type(G); if not id or M.strain(G) < 100 then return end
	local T = M.TYPES[id]; local b = T.brk; local to = M.TYPES[b[3]]
	scene("BREAKDOWN:  " .. b[1]:upper(), b[2] .. "\n\nYour Strain has reached its limit. You can let it change you, or hold on.", RED, {
		{ "Let it change me  (become " .. to.name:gsub("^The ", "the ") .. ")", function()
			local f = F(G); f.mindBreaks = (f.mindBreaks or 0) + 1; f["brk_" .. id] = true
			f.mindSecond = id; f.mindType = b[3]; f.mindStrain = 30; f.mMad = math.clamp((f.mMad or 0) + 25, 0, 120)          -- v28: a breakdown feeds the Madness
			pcall(S.addLog, "BREAKDOWN (" .. b[1] .. "): you are now " .. to.name .. ".")
			pcall(S.saveG); pcall(function() require(RS.XianStoryX).render(S) end)
		end },
		{ "Hold on  (stay " .. T.name:gsub("^The ", "the ") .. ", Strain stays high)", function()
			local f = F(G); f.mindBreaks = (f.mindBreaks or 0) + 1; f["held_" .. id] = true; f.mindStrain = 80
			pcall(S.addLog, "You held on through " .. b[1] .. ". It left a mark.")
			pcall(S.saveG); pcall(function() require(RS.XianStoryX).render(S) end)
		end },
	})
end
-- each major breakthrough: a tribulation scene (v28 part 19). The sky tests the body, the inner demon tests the dao heart.
-- Tier by realm, a line for your path, an inner demon shaped by Righteous / Unhinged / karma, and one small choice that nudges the drift.
local TRIB = {
	{ "The clouds gather low and grey over the place where you sit, like a lid being lowered. The first bolt is small, almost polite: a test. It goes down your spine and out through your heels, and the earth under you turns to glass.",
	  "The air goes still. Birds stop. Then the sky clears its throat, and lightning finds you as if it had your address. It hurts the way growing hurts: everywhere, and in the right direction." },
	{ "Nine bolts. You count them, because counting is the only thing that keeps you whole. By the fifth your meridians are singing like plucked wire. By the ninth you are not sure you have a body, only a shape the lightning keeps walking through.",
	  "The tribulation cloud is a mile wide and purple at the heart. It does not strike at once. It waits, the way a cat waits, and when it falls it falls all together, and for a long moment you are the brightest thing for a hundred miles." },
	{ "This time the sky does not send lightning. It sends weight: the whole heaven pressing down, asking one question in a voice like a mountain settling. Why should you be allowed? You answer with the only thing you have, which is that you are still here.",
	  "The clouds turn the colour of iron and begin, very slowly, to rotate. Mortals in villages a day away look up and shut their doors. Heaven is not angry. Heaven is checking its accounts, and you are an entry it did not expect." },
	{ "There is no storm. There is silence so complete it rings. The world steps back from you the way a crowd steps back from a fire, and in the hush you hear the Dao itself breathing, slow and huge, deciding whether to let you any closer.",
	  "The tribulation comes from inside the sky, not from it: a seam opening, white and soundless, and through it a pressure that is not hostile, only enormous. Few have stood here. Fewer kept their names." },
}
local PATHL = {
	demon = "The hunger in you drinks the lightning and asks for more.", beast = "Something in your blood howls back at the sky, and the sky, oddly, seems to respect it.",
	human = "You hold on the way your kind always has: stubbornly, one breath at a time.", architect = "You feel the tribulation's shape the way you feel a load in stone, and you lean into the weak point.",
	weaver = "For a heartbeat you see the threads of the storm, and which one, if pulled, would make it miss.", none = "Nobody gave you a road. You walk through the storm anyway, on foot.",
}
local DEMON = {
	righteous = { "When the light fades, your inner demon sits across from you. It wears the face of someone you could not save. It does not accuse you. It only asks, gently, whether you are sure you tried hard enough.",
		"Your inner demon comes as a judge in white, with a ledger of everyone you were kind to. It reads the list aloud. Then it asks how many of them you helped for your own sake." },
	unhinged = { "Your inner demon arrives smiling. It has your face, and it is laughing at a joke you have not heard yet. It holds out its hand to shake. The worst part is how much you want to.",
		"The inner demon does not come to fight. It sits down beside you, puts an arm round your shoulders like an old friend, and whispers that the storm was the funniest thing it has ever seen." },
	good = { "In the quiet afterwards an inner demon rises, made of doubt: how many paid for your purity without knowing? It is a fair question. That is what makes it dangerous.",
		"Your inner demon is small and tired, and asks only whether mercy was ever anything more than pride with better manners." },
	evil = { "The inner demon rises from your own hunger, and it is not a voice so much as a direction. More. It points. It is already looking for the next one.",
		"Your inner demon wears the faces of the people you stepped on, all at once, like a crowd pressed into one mask. None of them look angry. They look patient." },
	none = { "Your inner demon is the strangest of all: it looks like you, standing in your old room, asking whether any of this is real.",
		"In the hush after the storm, the inner demon arrives as a simple thought: you are stronger, and nothing is different. It sits with you, and waits to see if that is enough." },
}
function M.tribulation(G, maj, realmName)
	local tier = maj >= 20 and 4 or maj >= 10 and 3 or maj >= 4 and 2 or 1
	local t = TRIB[tier]; local open = t[(maj % #t) + 1]
	local st = M.state(G); local k = G.karma or 0
	local key = st == "righteous" and "righteous" or st == "unhinged" and "unhinged" or (k >= 30 and "good") or (k <= -30 and "evil") or "none"
	local d = DEMON[key]; local demon = d[(maj % #d) + 1]
	local pl = PATHL[G.path or "none"] or PATHL.none
	local tail = (realmName and realmName ~= "") and ("\n\nWhen it is over you sit in the ash and the glass, and you have reached " .. realmName .. ".") or ""
	return open .. " " .. pl .. "\n\n" .. demon .. tail, key
end
function M.breakthrough(ctx, maj)
	local G = ctx.G
	M.risenAt = os.clock()          -- part 54: the music hears this
	local rn = ctx.MAJOR_REALMS and (ctx.MAJOR_REALMS[maj + 1] or {}).name or ""
	-- part 54: every realm has its own breakthrough, and its three choices do something (XianBreak)
	local B = require(RS:WaitForChild("XianBreak"))
	if M.type(G) then local f = F(G); f.mindStrain = math.max(0, M.strain(G) - 10) end
	if G._autoBroke then          -- the Auto Breakthrough pass spends it the way you spent the last one
		G._autoBroke = nil
		local way = B.tally(G).last or "heart"; local _, gain = B.take(G, maj, way, ctx)
		task.delay(2.6, function() pcall(function() require(RS.XianPanels).toast(rn .. ": " .. gain, GOLD, 6) end) end)
		return
	end
	local line = B.scene(G, maj, rn)

	local okA, RA = pcall(function() return require(RS:WaitForChild("XianRealmArt")) end)
	local pic = okA and RA.IMG and RA.IMG[math.clamp(maj, 0, 30)] or nil          -- the realm just reached
	local opts = {}
	for i, way in ipairs(B.WAYS) do table.insert(opts, { B.R[math.clamp(maj, 1, 30)][i + 1][1], function()
		local said, gain = B.take(G, maj, way, ctx)
		task.delay(0.45, function() scene(rn, said .. "\n\n" .. gain .. ".", GOLD, { { "Go on", function() end } }, pic) end)
	end, B.GAIN[way] }) end
	task.delay(2.6, function() scene(B.STORM[maj] and "TRIBULATION" or rn, line, GOLD, opts, pic) end)
end

-- ─────────────────────────────────────────────── the Cultivator tab section
function M.card(p, ctx, rebuild)
	local G = ctx.G
	local f = mk("Frame", p, { Name = "MindCard", Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C3(24, 20, 34), BackgroundTransparency = 0.15, BorderSizePixel = 0 }); corner(f, 10)
	mk("UIPadding", f, { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
	mk("UIListLayout", f, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local function t(s, size, col, font) return mk("TextLabel", f, { Size = U(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = font or Enum.Font.Gotham, TextSize = size, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = col, Text = s }) end
	pcall(function() local look = require(RS:WaitForChild("XianDepth")).look(G); t("How you look", 16, INK, Enum.Font.GothamBold); t(look, 13, DIM) end)          -- v28 phase C
	pcall(function() local B = require(RS:WaitForChild("XianBreak")).look(G); if B then t("How you broke through", 16, INK, Enum.Font.GothamBold); t(B, 13, DIM) end end)          -- part 54
	t("Who you are", 16, INK, Enum.Font.GothamBold)
	local id = M.type(G)
	if not id then
		t(F(G).hard and "Something in this world wants to know what you are. Answer it on the Journey." or "Xian never asked you the twenty questions. Answer them on the Journey and find out who you are.", 13, DIM)
		return f
	end
	local T = M.TYPES[id]; local s = M.strain(G)
	t(T.name, 20, GOLD, Enum.Font.Garamond)
	t(T.blurb, 13, DIM)
	local function names(l) local o = {}; for _, x in ipairs(l) do table.insert(o, M.TONE_NAME[x]) end; return table.concat(o, ", ") end
	t("Steadied by: " .. names(T.calm), 13, GREEN)
	t("Strained by: " .. names(T.harm), 13, RED)
	t("Gift: choices of " .. M.TONE_NAME[T.incl] .. " cost you a quarter fewer Spirit Stones.", 13, INK)
	if F(G).mindSecond and M.TYPES[F(G).mindSecond] then t("A little of " .. M.TYPES[F(G).mindSecond].name:gsub("^The ", "the ") .. " in you too.", 12, DIM) end
	local barBg = mk("Frame", f, { Size = U(1, 0, 0, 14), BackgroundColor3 = C3(40, 34, 52), BorderSizePixel = 0 }); corner(barBg, 7)
	local col = s >= 75 and RED or s >= 50 and C3(240, 180, 110) or C3(120, 180, 230)
	local bar = mk("Frame", barBg, { Size = U(s / 100, 0, 1, 0), BackgroundColor3 = col, BorderSizePixel = 0 }); corner(bar, 7)
	t(("Strain %d%%   |   50%%: you hear yourself differently   75%%: some choices are beyond you   100%%: Breakdown"):format(s), 12, col)
	if (F(G).mindBreaks or 0) > 0 then t("Breakdowns survived: " .. F(G).mindBreaks, 12, DIM) end
	do          -- v28: who you are becoming
		local st = M.STATES[M.state(G) or ""]
		if st then t(st.name, 18, st.col, Enum.Font.GothamBlack); t(st.blurb, 13, DIM) end
		local L, Md = M.scores(G)
		local function meter(label, v, c2)
			t(("%s  %d / 100"):format(label, math.min(100, v)), 12, c2)
			local bg2 = mk("Frame", f, { Size = U(1, 0, 0, 8), BackgroundColor3 = C3(40, 34, 52), BorderSizePixel = 0 }); corner(bg2, 4)
			local b2 = mk("Frame", bg2, { Size = U(math.min(1, v / 100), 0, 1, 0), BackgroundColor3 = c2, BorderSizePixel = 0 }); corner(b2, 4)
		end
		meter("Light  (kindness, humility, company)", L, C3(255, 225, 140))
		meter("Madness  (cruelty, recklessness, deceit, breakdowns)", Md, C3(235, 70, 90))
		local tone, n = M.lean(G)
		if tone and n > 0 then
			local to = M.TYPES[M.DRIFT_TO[tone]]
			t(("You lean on %s (%d choices).%s"):format(M.TONE_NAME[tone] or tone, n, (to and M.DRIFT_TO[tone] ~= id) and ("  Keep it up and you may become " .. to.name:gsub("^The ", "the ") .. ".") or ""), 12, DIM)
		end
		if (F(G).mindDrifts or 0) > 0 then t("Times your choices changed who you are: " .. F(G).mindDrifts, 12, DIM) end
	end
	return f
end

return M
