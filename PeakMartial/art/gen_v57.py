# v28 part 57: painted first, before everything else.
#   out\home\home_realm_N.png    the title screen, one for every great realm, as exaggerated as that realm allows (XianNow.HOME)
#   out\modern\<chapter>.png     everything that happens in the modern world: same brush, present-day clothes, rooms and streets (replaces the old ones too)
#   out\drop\<chapter>.png       the long fall out of the White Room, and the landings
import json, re
c = json.load(open('chapters.json', encoding='utf-8'))
jobs = {}
YOU = 'The hero, seen from behind or in profile, '
REALM = [
 'Mortal Shell: training a bare human body to the very limit. {y}in rough training trousers and wrapped fists, holds a boulder the size of a house on their shoulders on a cliff at dawn, one knee off the ground, sweat steaming, the stone under their feet cracking in rings, a waterfall and a row of broken iron training posts behind. No magic at all: only muscle, breath and will.',
 'Awakened Body: the first time a body holds Qi. {y}stands in horse stance in a mountain river that has stopped flowing around them; lines of white-gold light run under the skin of both arms; lightning, flame, frost and wind break out of the air by themselves in a ring around them; pebbles and river water hang in the air.',
 'Qi Condensed: Qi pressed until it becomes liquid. {y}holds a single shining drop between two palms, and the clouds of an entire valley are being pulled down into it in one enormous spiral funnel; trees bend toward it.',
 'Foundation Forged: {y}sits on top of nine gigantic stone terraces that are rising out of a splitting mountain range, each terrace glowing at the seams, whole hills sliding off their edges.',
 'Meridian Opened: {y}stands with arms wide while twelve towering gates of light stand open in a circle in the sky, and a river of Qi as wide as a city pours out of every one of them through the body.',
 'Qi Sea Formed: {y}stands on a small rock while a whole luminous ocean stands upright around them in walls a mile high, great fish of light swimming in it.',
 'Golden Core: night. {y}floats above a dark mountain range with a small golden sun burning in the belly; its light throws the shadows of the mountains out for a hundred miles, and it is day only there.',
 'Nascent Soul: {y}sits in lotus on a peak; behind them rises a second self made of pale light, as tall as the mountain, with its eyes just opening, holding the moonless sky up with one hand.',
 'Spirit Refining: a colossal furnace made of storm clouds hangs over the land; {y}stands calmly in its white-blue heart while their spirit is hammered by hammers of lightning the size of towers.',
 'Void Tribulation: the sky is torn open to black nothing, and nine rivers of lightning fall together on one tiny figure; {y}raises a single open hand and has stopped all nine.',
 'Immortal Ascension: {y}climbs a stair of light out of the clouds; the entire continent, its rivers and tiny lit cities, lies curved far below, and the clouds bow on both sides.',
 'True Immortal: {y}walks across a sea of clouds between floating palaces; every footstep leaves a garden growing in empty air; dragons of mist turn their heads to watch.',
 'Celestial Being: {y}sits among the stars using a constellation as a seat, drawing new lines between the stars with one finger.',
 'Dao Comprehension: {y}stands before an endless wall of unreadable shining strokes that is the sky itself, and with one touch of a finger the strokes re-arrange across the whole horizon.',
 'Heaven Defying: {y}pushes up with both hands against the sky, which is a cracked stone ceiling, and it is lifting; broken pieces of heaven fall past like burning moons.',
 'Primordial Qi: {y}breathes out, and the breath is the first mist of a world: mountains, seas and beasts forming inside a single exhaled cloud that fills everything.',
 'Sovereign: {y}sits on a throne made from a mountain range; the rivers of the land run toward it, forests lean, and a thousand banners the size of hills hang still in the wind.',
 'Half-Step Divine: {y}stands with one foot on the last mountain and the other on a sun, a halo of broken star rings turning slowly behind.',
 'Divine: {y}opens one eye of light over a dark world, and dawn, spring and rain arrive under that gaze all at once across a whole continent.',
 'Transcendent: {y}steps out through the frame of the sky as through a paper screen, leaving a person-shaped hole with starlight pouring in.',
 'World Devourer: {y}cups a small glowing planet in the palms like a bowl of tea, steam of clouds rising from it, dozens more worlds circling like lanterns.',
 'Eternal: {y}sits unmoving in the centre while a forest, a city, a ruin, a desert, an ocean and a forest again rise and fall in rings around them, all ages visible at once.',
 'Boundless: {y}is a silhouette with no edge, a whole night sky full of galaxies inside the outline, standing over a horizon that curves upward.',
 'Formless: only empty robes of light stand on a mountaintop, and the wind, the pines, the river and the clouds together make the shape of a gigantic calm person.',
 'Beyond Heaven: {y}stands above a stack of thirty-three glowing heavens laid one on another like pages, looking up into colourless light.',
 'Dao Origin: {y}kneels by a small spring in absolute darkness; every river, road and thread of light in existence begins in it and spreads outward.',
 'Chaos Realm: {y}stands at the eye of a storm made of fire, water, stone, time and colour not yet separated, conducting it with two fingers.',
 'Void Emperor: {y}sits on a throne of nothing, a hole in the picture; dead stars kneel in long rows before it.',
 'First Existence: total blackness, and {y}strikes one spark between two fingers; the spark is the first light there ever was, and shapes flinch into being around it.',
 'Before All Things: an unpainted scroll of raw silk; {y}is the only thing painted on it, holding the brush, and the ink running from the brush is becoming the sea.',
 'The One Before Creation: {y}sits quietly, enormous, with folded hands; the whole of creation, every world, turns slowly as a tiny lit wheel between their palms.',
]
HOME = ('STYLE (strict): painted wuxia/xianxia scenery in ink wash with soft colour, 16:9 landscape, dark as a game title screen: deep indigo and near-black, strong vignette, thin mist, with one brilliant light source in the middle third. EXAGGERATED and awe-inspiring: impossible scale, a tiny or towering figure, one clear idea. '
        'Keep the left third calm and dark (menu text sits there). The person is fully clothed. No text, letters, numbers, logos, watermarks, UI, gore, or anything from an existing game, film, anime or book.')
for i, t in enumerate(REALM): jobs['out\\home\\home_realm_%d.png' % i] = t.replace('{y}', YOU) + ' ' + HOME
MODERN = ('STYLE (strict): the same painted ink-wash brush with soft colour as a wuxia painting, 16:9 landscape, night, near-black indigo and purple shadows, strong vignette, one small warm light as the brightest thing. BUT the scene is the MODERN WORLD of today: a small rented flat or a city street, a laptop, cables, plastic, concrete, streetlights. '
          'Every person wears ordinary present-day clothes (hoodie, T-shirt, jeans, work shirt, trainers) and has a short everyday haircut. NO robes, NO swords, NO topknots, NO pagodas, NO lanterns, NO mountains, nothing ancient. The main person is a tired adult of thirty-five in a grey hoodie, seen from behind or in profile. '
          'No smoking, alcohol, gambling, nudity, gore, readable text, letters, logos, watermarks or UI, and nothing from an existing game, film, anime or book.')
SCENE = {
 'pregame': 'First evening without a job. The person sits on the edge of a bed in a tiny flat, a cardboard box of desk things (a mug, a small cactus) at their feet, an old laptop glowing on a crowded desk.',
 'pm_pro_boot': 'The person leans toward an old laptop on a crowded desk; its light is the only light in the room; on the screen, a small blurred farm field in a game; a cheap desk fan, a noodle cup with its lid on.',
 'pm_pro_creepy': 'The person has gone very still with one hand on the mouse: the laptop screen lights their face from below, and in the dark window behind the desk their own reflection is looking the other way.',
 'pm_pro_refund': 'The person sits back from the laptop with a phone to their ear and a bank card on the desk, trying to give the game back; the laptop screen is a flat, dead grey square of light and the whole room has turned the same grey, except one small warm light standing by the door where nobody is.',
 'pm_pro_again': 'The person sits down again at the desk with a towel round the neck after walking away; the laptop has turned itself to face them; cold blue light on an unmade bed.',
 'pm_pro_voice': 'Every sound in the flat has stopped: a drip of water hangs under the kitchen tap, the desk fan is frozen mid-turn, a moth hangs in the air, and the person is half out of the chair, turning toward the laptop, whose light is now warm gold.',
 'pm_pro_unplug': 'The person crouches under a desk with a pulled power plug in one hand, looking up: the laptop above is still shining.',
 'pm_pro_fall': 'A desk chair tipping over backwards in a small flat, the person falling with it in a hoodie and socks, a noodle cup and a mouse on its cable flying, the laptop blazing with white-gold light.',
 'cxx_home1': 'Home again: the same small modern flat, a laptop still on, a drink still cold, a coat on the chair; the person in a hoodie stands in the doorway and touches the wall as if it might not be there.',
 'pm_pro_look': "Seen from straight above, like a map: a small round kitchen table, the person's two hands and the top of their head at one edge, a phone glowing in the middle of the table with five empty grey star shapes on it, and dozens of scribbled-out paper notes spread all round it like a search that found nothing.",
 'pm_pro_clip': 'Two in the morning, remembered: the person lies on their back on a sofa in total darkness holding a phone above their face; the only light is the phone, and the shadow it throws on the ceiling is one tall mountain with a tiny figure climbing it.',
 'pm_pro_boot_looked': "The view from under the desk, at floor level: a dusty second-hand PC tower with its side panel off and its fan spinning so hard that dust and paper lift around it, glowing orange inside like a small oven; beyond it only the person's shins, socks and trainers.",
 'pm_pro_asked': 'The view from INSIDE the screen looking out: a very small farm boy, seen from behind, has taken off his straw hat and holds it to his chest at the foot of an ink mountain; in front of him, huge as the sky behind a pane of glass, is the astonished face of the person, softly lit.',
 'pm_pro_voice_typed': 'Wide view of a tiny kitchen where everything has stopped: the fridge door hangs open with its light out, a tea towel is frozen in mid-fall, steam stands still above a kettle, and the person stands barefoot in the middle with one hand on their own left ear. No computer in the picture.',
 'pm_pro_voice_back': 'The person sits calmly, both hands flat on their knees, eyes closed, side view, like somebody expecting a visitor; behind the chair, close to the left ear, the dark air has bent into the faint outline of someone leaning down politely to speak; rain has stopped in mid-air outside the window.',
 'pm_pro_studio': "A crumpled paper street map spread on a bare floor under a torch beam, the person kneeling over it with a finger on one small building; through the window behind, the very same building's front door and street lamp can be seen across the courtyard, exactly as on the map.",
 'pm_pro_wall': 'A long narrow stairwell landing under a harsh timed ceiling light: a wall painted green to elbow height and cream above, a red fire extinguisher at the end, a bicycle outside one door; the person has one palm on the blank wall, and at the foot of that blank wall, where there is no door, lies a brand-new doormat.',
 'pm_pro_write': "Very close on a keyboard from the side: one fingertip about to press a single key, and that one key has already sunk down by itself; the person's half-lit suspicious face is out of focus above, three small glowing star shapes reflected in their glasses.",
 'pm_pro_rid2': 'Morning, pale grey light: the person stands in the doorway of the bedroom in a T-shirt with a bowl of cold rice, chopsticks halfway up, staring across the room at a whole wall lit by a giant ink mountain shining out of a small open laptop on the floor.',
 'pm_pro_rid3': 'A completely emptied, freshly swept white room with nothing in it but a bare desk; the person, tiny in the far corner with a broom, looks back at the one thing standing in the exact middle of the desk: a small toy-like farm boy made of light, waving.',
 'pm_pro_rid8': "The inside of an open fridge late at night, seen from the front, filling the picture: bare shelves, half a lemon, and on the middle shelf a dripping wet laptop, open and switched on, river weed hanging off one corner, a small fish flapping on its keyboard, water running down onto the kitchen floor; the person's astonished face is lit by it from the side at the edge of the door.",
 'pm_pro_rid9': 'An oil drum in a wet car park behind a block of flats, a tall straight column of green and blue fire rising out of it into the night although the bin bags and washing lines around it are blown sideways by wind; the person stands well back with an arm across their brow.',
 'pm_pro_creepy_looked': "Extreme close-up over a mouse: the person's hand has jumped back from it, fingers spread, blurred in front; filling the rest of the picture is a glowing screen with a painted ink hill on it, and high on the hill a small farm boy in a wide straw hat and patched peasant clothes (the one old-fashioned thing in the picture) sits on a rock with a stick across his knees, looking straight out at the viewer with polite interest.",
 'pm_pro_rid10': 'Seen from the wet car park outside at night: a long low roadside motel with a blank buzzing neon tube sign, every window dark except one; in that window the person sits upright on the edge of a bed, wide awake, lit by a television that is showing a large ink mountain.',
 'loading_screen': 'Close on an old laptop in a dark flat; for a moment, reflected in the glass, a stranger stands behind the person in the hoodie.',
}
for k, v in c.items():
    if k in ('pm_pro_stance', 'pm_pro_rid_angry', 'pm_pro_doorway') or not (v.get('loc') == 'real_world' or k in SCENE) or not re.fullmatch(r'[a-z0-9_]+', k): continue
    jobs['out\\modern\\%s.png' % k] = 'SCENE: ' + (SCENE.get(k) or '%s. %s' % (v.get('t') or k, (v.get('txt') or '')[:380])) + ' ' + MODERN
DROP = ('STYLE (strict): painted ink wash with soft colour, 16:9 landscape, deep indigo and near-black, strong vignette, one small warm light. The falling person is an adult from the MODERN world: grey hoodie, jeans, socks; everything below them is an ancient xianxia world. '
        'Dramatic, enormous sense of height. No text, letters, logos, UI, gore, or anything from an existing game, film, anime or book.')
FALL = {
 'enter_world': 'A pure white endless room whose floor has just opened like a trapdoor under the person; far, far below through the square hole is a dark world with rivers and tiny lights.',
 'op_fall': 'The person falls head-first through layers of night cloud, hoodie snapping in the wind; under them a whole ancient continent: mountain ranges, a wall of a city, a single road, all turning up toward them.',
}
for k, t in FALL.items(): jobs['out\\drop\\%s.png' % k] = t + ' ' + DROP
for k, v in c.items():
    b = re.match(r'op_land_(dr|ph|tg|fo)$', k)          # part 81: falling, and turning into something small
    if b: jobs['out\\drop\\%s.png' % k] = 'The last second of a long fall. %s: %s ' % (v.get('t') or k, (v.get('txt') or '')[-420:]) + DROP.replace('an adult from the MODERN world: grey hoodie, jeans, socks', {'dr': 'already a very small, thin, blue eastern water dragon with whiskers', 'ph': 'already a small round ember bird with red-gold feathers', 'tg': 'already a white tiger cub with dark stripes', 'fo': 'already a young red fox with a bushy tail'}[b.group(1)] + ', with no human body left')
    elif re.match(r'op_land_', k): jobs['out\\drop\\%s.png' % k] = 'The last second of the fall and the landing. %s: %s ' % (v.get('t') or k, (v.get('txt') or '')[:380]) + DROP
for k, t in {
 'op_land_wv': "Seen from the floor of an old temple looking UP: a round hole in the roof full of moonlight, and through it a small distant figure is being lowered gently in a hammock woven of a thousand fine red silk threads that fan out to every beam like the strings of a harp; below, seen from behind, an old weaver woman sits at a wooden loom as big as a house and moves her teacup out of the way. The threads are bright dry silk and touch nobody's skin.",
 'op_land_dm': 'Seen from the bottom of a deep round shaft looking UP: a ring of three hundred small lanterns held by a crowd of hooded villagers standing shoulder to shoulder, all their faces lifted; far above them the opening is a coin of night sky, and in it, tiny, one small person with arms and legs spread is coming down like a leaf. Warm amber lantern light on black rock. No altar, no rope, no red, no pit of fire.',
 'op_land_bt': 'A snowy silver pine forest at night, seen from ground level: an empty grey hoodie flaps away over the treetops like a large tired bird; in the foreground under the roots of a huge pine a warm den, where an enormous sleepy silver mother wolf curls round one tiny fluffy wolf pup with snow on its nose that has just tumbled in. Tender and cosy.',
 'op_land_hy': 'A walled yard with four tall wooden watchtowers, seen from high on the side: a great square net of glowing golden cords strung between the towers, hung with hundreds of small blank shining paper charms; in the middle of the net a person in a grey hoodie bounces softly as on a trampoline, half the net glowing warm orange and the other half cool blue; on the wall two tiny excited scholars wave their arms and carry a huge inkpot.',
 'op_land_nn': 'Grey early morning after rain, wide flat brown farmland, no mountains: one endless straight road crowded with small tired travellers with bundles and handcarts, none of them looking round; in the foreground a wide splash of brown water still hanging over a flooded field, a gap in a hedge the shape of a person, and a muddy, wide awake, very annoyed person in a grey hoodie sitting upright in a grassy ditch, wringing brown water out of one sleeve, with leaves in their hair and a small frog on one knee.',
}.items(): jobs['out\\drop\\%s.png' % k] = t + ' STYLE (strict): painted ink wash with soft colour, 16:9 landscape, dark with a strong vignette, one warm light. No blood, wounds or dead people. No text, letters, logos, UI, or anything from an existing game, film, anime or book.'          # 2026-12-27: these landings looked alike or could be misread
# part 58: the Lantern Market (XianMarket). tab_market is the page's backdrop; the rest are one painting per stall and game.
MARKET = ('STYLE (strict): painted wuxia/xianxia scenery in ink wash with soft colour, 16:9 landscape, dark as a game screen: deep indigo and near-black, jade-green lantern light as the brightest thing, strong vignette, thin mist. Keep the left third calm and dark (menu text sits there). '
          'A cheerful night fair of skill and wit. NO coins, money, chips, betting, dice cups, cards or gambling of any kind; no smoking, pipes, alcohol, nudity or gore. No text, letters, numbers, logos, watermarks or UI, and nothing from an existing game, film, anime or book.')
STALL = {
 'tab_market': 'A hidden night market in a ravine: crooked stalls on wooden platforms one above the other, hundreds of jade-green paper lanterns, red talisman strips hanging on cords, robed shoppers of every size, a small roofed bridge crossing over.',
 'market_stall': 'A merchant stall seen close: shelves of herb bundles, jade slips, sealed clay jars and small wooden boxes under two green lanterns; a round, smiling merchant weighs a root on a hand scale.',
 'market_fence': 'The dark end of the market where one lantern has gone out: a thin figure in a hooded cloak holds the cloak open to show rows of dried herbs pinned inside it.',
 'market_bowls': 'A quick old woman with rolled sleeves slides three blue porcelain bowls across a wooden table so fast they leave streaks; a green jade bead glows for an instant under one; children lean in.',
 'market_rocks': 'An old craftsman with a clean cloth tied over his eyes rests one hand on a row of rough grey boulders and listens; one boulder is split in half and brilliant green jade light spills out.',
 'market_chess': 'A retired general in a plain grey robe sits upright at a stone xiangqi board under a pine and a lantern, the round wooden pieces blank and smooth; behind him the mist takes the shape of two faint armies.',
 'market_bones': 'Three large carved beast-bone cubes with swirling cloud patterns hang spinning in the air over a bronze array disc; in the disc a great half-closed eye of red light is falling asleep.',
 'market_cauldron': 'A masked alchemist in a dark robe turns the valve of a bronze cauldron as tall as a house; red, green and gold steam roars from three spouts; the lid is lifting on a blaze of light.',
 'market_egg': 'A huge pearl-coloured egg on a stone altar, warm light turning inside it and the curled shadow of a small beast; two open hands pour a ribbon of soft Qi into it.',
 'market_relic': 'A broker with a finger to their lips holds a tiny soul-lamp over a table of rusted things; under the light, the rust on a broken fan burns away and gold shows beneath.',
 'market_cages': 'Two nervous assistants carry a big cage covered in purple cloth between them, leaning as far away from it as they can; two glowing round eyes peep from under the hem.',
}
for k, t in STALL.items(): jobs['out\\market\\%s.png' % k] = t + ' ' + MARKET
json.dump(jobs, open('jobs_v57.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(jobs), 'part 57 jobs')
