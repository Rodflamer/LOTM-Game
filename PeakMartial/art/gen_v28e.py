# v28 part 13: one painting per chapter (every story; hard mode gets its own set later), in play order: prologue, beginnings, main roads, then arcs.
# chapters.json comes from the headless loader (every STEPS entry after install). Chapters that already have a painting in XianArt are skipped.
import json, re, sys
c = json.load(open(sys.argv[1] if len(sys.argv) > 1 else 'chapters.json', encoding='utf-8'))          # chapters.json: lune run art/dump_chapters.luau
art = open('../new/XianArt.luau', encoding='utf-8').read()
have = set(re.findall(r'^\s*([a-z][a-z0-9_]*)\s*=\s*\d{9,}', art.split('A.STEPS = {')[1], re.M)) | set(re.findall(r'([a-z][a-z0-9_]*) = \d{9,}', art.split('local MORE = {')[1].split('}')[0]))
HARD = {'pm_pro_white_hard', 'pm_pro_rid_angry', 'pm_pro_refund', 'fate_hunt_ran', 'pm_pro_doorway', 'pm_pro_white_door'}
PRE = {'real_world', 'void', 'white_room', 'within'}
ARCORDER = ['wl_', 'og_', 'bx_', 'dx_', 'hx_', 'yx_', 'nx_', 'sq_', 'gx_', 'ex_', 'kx_', 'rx_', 'wx_', 'ax_', 'lx_', 're_', 'nv_', 'sd_', 'cs_', 'sp_']
def rank(k):          # v28 part 29: everything before the game is installed first, then the earliest arcs in play order
    v = c[k]
    if k.startswith('pm_pro') or k in HARD or (v.get('loc') or '') in PRE: return (0, 0)
    if re.match(r'(hz|hy|wv|ar|o)_', k) or k.endswith('_wake'): return (1, 0)
    if not v.get('arc'): return (2, 0)
    for i, p in enumerate(ARCORDER):
        if k.startswith(p): return (3, i)
    if re.match(r'(pp|nm|rm|hv|tr)_', k): return (5, 0)          # recurring people, nemeses, romance, heavens, wounds: last
    return (4, 0)
# v28 part 36: every painting must pass Roblox image moderation (reviewed 2026-12-19: 5 of 933 pulled)
SAFE = 'ROBLOX-SAFE (strict, for all ages; a painting was pulled and the account warned on 2026-12-26): EVERY person is whole: a complete visible head on every figure, never hidden by shadow, mist, leaves or the edge of a cloth; seen from behind means the back of the head and hair is clearly painted; no empty clothes standing up like a person. NO blood of any colour, NO wounds, cuts or injuries, NO dead or dying people or animals, NO bodies lying on the ground, NO corpses or bones of people, NO weapon or claw touching anybody, NO attack landing. If the text has a fight or a death in it, paint the calm moment BEFORE it, or the place and the weather, or an empty thing left behind (a cloak, a lamp, tracks in snow): tension shown by posture and light, never by harm. No hanged or hanging figures, executions, torture, chains on people, no smoking, pipes or tobacco, no gambling (dice, dice cups, cards, coins on tables, gaming tables, fortune wheels), no drugs, alcohol, nudity or sexual content. Everyone fully clothed. Original designs only: nothing from an existing game, film, anime or book.'
SAFER = {          # chapters whose first painting broke the rule: the scene to paint instead
    "sq_pupil_o1": "Morning in the dusty yard of an old mountain temple. Two friends in plain robes sit side by side on the ground after a long practice match, both laughing up at the sky, tired and happy, dust on their sleeves. Two wooden practice swords lie crossed on the ground well away from them. Nobody is lying down, nobody is hurt, no weapon is held or pointed.",
    "dm_coup": "A vast lantern hall. Three hundred people in red robes stand in quiet rows, each holding a small paper lantern in both hands, all looking toward one traveller seen from behind on the steps of a plain stone altar. On the altar a dull crystal on a chain beside one lit lantern. Everybody is waiting. All hands are open or on lanterns. No blades, no weapons, nobody hurt.",
    "mn_nm_1": "A big warm farmhouse kitchen at night, wet black coats hung to dry on chairs, beams and over the clock. Twelve old people sit round a long table with their hoods off, grey hair in the lamplight, one with his feet in a steaming basin, one dozing with chin on chest. At the near end of the table a traveller sits with them, seen from behind, dark hair in a topknot clearly lit by the lamp. Nobody is standing.",
    "pm_nosect_trail": "Heavy rain on a leafy hedge by a country road. Two travellers crouch side by side under the overhanging leaves, both shown whole, heads and shoulders clearly visible from behind; one holds up a small odd gold coin to look at it, the other points along the road at a line of footprints. No marks or lines near their heads.",
    "re_other_bow": "A wide muddy plain at dusk. An old wanderer in dark robes bows deeply, hands together, to a boy of sixteen who stands very straight with empty hands. Far behind on both sides two crowds of soldiers stand still and silent, their spears and banners laid down on the ground. No drawn swords, no red sky, no smoke.",
    "sd_lan_s1": "A grassy ditch beside a country road at dusk. A woman in a torn grey silk robe sits up in the long grass, back straight, watching the road with steady eyes; her sword is in its plain wooden scabbard across her knees. A traveller has stopped on the road above her, seen from behind, holding a small lantern. Far off, a little dust on the road.",
    "sd_ash_s2": "The one roofed corner of a ruined hall, swept clean and warm with braziers. An old woman in ash-grey sits on a low stool and holds out a large iron key on her open palm to a traveller seen from behind. Children sit quietly along the walls with their knees drawn up, watching the key. Nobody else is in the picture, and there is no cage.",
    "sd_pebble_s3b": "The morning after, in a green valley: an empty, roofless old watermill of blackened beams, its wheel still, a cracked name-stone lying in the grass. No fire and no people. Twelve sets of small footprints go off through the dew in twelve different directions towards the hills.",
    "sd_ghost_4": "An empty road through dewy grass in early morning. Where a red bridal chair stood there are only four small square marks in the dew. One very fine red silk thread runs loosely along the grass from the marks and away over the hill, shining. A traveller stands and looks along it, seen small and from behind, hands inside their sleeves.",
    "sd_grave_1": "An empty dark field at the end of a valley in the evening. A traveller seen from behind leans on an ordinary spade beside a neat square of freshly dug garden earth, with a very old open book, a jar of water and a long cut reed laid on the grass. An old farmer and his wife lean on the gate, watching with interest. Nobody is in the ground.",
    "sd_grave_3": "A green field in bright early light, violets in the grass. A traveller with earth on their robe sits comfortably on the grass and stretches both arms up to the sky, seen from behind. A farmer in shirtsleeves sits on the gate, offering a piece of bread. A little heap of loose garden earth beside them. Everyone is well and cheerful.",
    "a16_road_scout": "A bare ridge road at noon under a wide sky. A traveller sits on a milestone, seen from behind, with an open cloth on their knees holding a rice ball and an apple, both hands resting on it, looking along miles of empty skyline road. Nothing near their mouth, no smoke and no glow.",
    "sd_ledger_3": "A great council hall at night, seen from the back: elders in robes of different sects sit round a long table by lamplight, speaking with lowered heads, and on the wall hangs a large board with a plain drawn portrait of a hooded stranger. Through the high window, a tiny lone figure walks along a far moonlit ridge, whole and upright, head clearly visible.",
    "re_other_meet": "A wide muddy plain under pale grey smoke-like mist. Two people stand still, a long way apart, facing each other: an old wanderer in dark robes and a boy of sixteen in a coat too big for him, his practice staff lowered to the ground. A drift of white plum blossom blows between them. The ground is plain brown earth and grey water. No red anywhere, no weapons raised.",
    "re_other_duel": "Dusk on a wide trampled plain. Two people in robes bow deeply to each other, several steps apart, their swords sheathed at their sides. Two long quiet lines of soldiers sit on the grass far behind on either side, watching like an audience. A few plum petals in the air. No drawn blades.",
    "a18_hire_cult": "Under clear green lake water, a drowned street with steps and shuttered houses. A big old bronze bell hangs in the water like a diving bell, warm lantern light inside it and a cushion, a traveller sitting safely in its air. Six lively old swimmers with bright eyes and tied-back sleeves swim round it strongly like otters, arms stretched out, guiding it by ropes, bubbles rising from their smiles.",
    "nv_ash_one_way_bd1": "Seen from behind: a traveller kneels on stepping stones beside a cold clear stream among old ruined pillars and dries both hands on a sleeve, looking down at how still the hands are. The stream is empty and clear, with only ripples and the reflected evening sky in it, no face and no figure.",
    "wx_master_guard": "A ruined temple at night. A fine straight sword floats upright in the air by itself in the middle of the empty floor, point down, glowing softly, like a guard at a door. A traveller stands on one side of it with open empty hands, astonished. On the far side a rough man in a fur collar runs away through the archway. The sword is far from everybody.",
    "a19_decision": "The round middle of a vast dim library, seen from above. Five travellers in robes stand together on the open floor in a loose circle, one of them holding a lantern, all standing upright and whole, clear floor and no mist around them. Four tall wooden doors stand round the walls, each one a little open, a different colour of light in each.",
    "hb_relic_a": "The highest of many stone terraces above the clouds. A climber pulls themself up on to a wide flat ledge and reaches a hand towards a small plain wooden box, open, with warm golden light coming out of it. Far below, tiny pilgrims on the lower steps. Nothing red, nothing wrapped.",
    'bt_alpha': 'A snowy forest clearing at moonrise. A young grey wolf stands calm and upright with a small crescent of moonlight on its brow. Far off, an old grey wolf walks away uphill between the pines, seen from behind. Other wolves sit in a wide ring, all upright, looking at the young one.',
    'fd_to_nn_road': 'An empty dirt road at dusk seen from the height of somebody who has just sat up in it: a pair of dusty shoes in front, long evening light, low hills, one crow on a milestone. Nobody is lying down.',
    'demon_market_path': 'The Underground Market (in demon market). A cave market lit by red torches that give no heat; stalls covered with draped cloth, sealed jars and lidded crates; hooded sellers watch from the shadows as you walk down worn stone steps into it. Show the key action of this moment like a single comic-book panel, readable at a glance, without any text or speech bubbles.',
    'hz_architect_demon_human_end_pow': 'Order, at Any Price (in iron foundry city). Seen from behind, you sit at a desk in a high control room and sign an order by lamplight; through the great window, an iron foundry city at dawn, cranes and furnaces, ten thousand workers standing in perfect rows. Cold, perfect, oppressive. Show the key action of this moment like a single comic-book panel, readable at a glance, without any text or speech bubbles.',
    'hz_demon_weaver_end_uni': 'The Thief Who Gave It Back (in gambling den town). Glowing threads of fate float out of your open hands and drift back to the people in the misty street, each one tied back on; a shadowy collector closes its ledger and fades. Show the key action of this moment like a single comic-book panel, readable at a glance, without any text or speech bubbles.',
    'hz_demon_weaver_rise': 'One Blood Rises (in gambling den town). In a crowded lantern-lit teahouse, you stand as one blood surges up: hundreds of glowing fate threads appear around every person in the room, tangled and bright, and you reach for them. Show the key action of this moment like a single comic-book panel, readable at a glance, without any text or speech bubbles.',
    'hz_demon_weaver_still': 'While You Lay Still (in gambling den town). You sit very still on a bench in a dim teahouse, hands in your lap; a frayed glowing thread trails from a weeping merchant walking out the door, and a woman in many-layered silk sits down across from you. Show the key action of this moment like a single comic-book panel, readable at a glance, without any text or speech bubbles.',
}
SCRUB = [          # v28 part 36: Roblox warned about smoking and gambling; scrub them out of the scene text itself
    (r'smoking and playing dice', 'talking quietly'), (r'(gambling|gaming) (den|hall|house)', 'teahouse'), (r'gambling table|green table|gaming table', 'tea table'),
    (r'\b(gambl\w*|dice cups?|dice|wagers?|betting|bets)\b', 'luck'), (r'full of smoke', 'full of lamplight'), (r'\b(smoking|tobacco|opium)\b', ''),
    (r'\bGilded Den\b', 'Gilded Teahouse'),
    # part 81: no blood, wounds or bodies reach the painter at all
    (r'\bblood(ied|y|stained|-stained)?\b(?! ?line)', 'red light'), (r'\b(corpses?|dead (body|bodies|man|men|woman|women|wolf))\b', 'fallen cloaks'), (r'\b(opens? (his|her|your|its) (throat|shoulder)[^.]*)', 'stands very still'),
    (r'\b(gore|guts|entrails|severed|beheaded|decapitat\w*|slaughter\w*|butcher\w*)\b', 'ruin'), (r'\b(stab\w*|slash(es|ed|ing)?|bleed\w*|bled)\b', 'falters'),
]
# part 79: in these the reader is a wolf, and the painter had drawn a person. REDO: painted again, first in the list, though the game already has a painting
MAN = {'bt_bridge', 'bt_council', 'bt_end_moon', 'bt_end_truce', 'bt_p_moon'}          # full-moon nights, on two legs
REDO = set()          # empty again: the seven wolf scenes went in at part 81
KIN = { 'dr': 'a very small, thin, blue water DRAGON of the eastern kind, about as long as a skipping rope, with four little feet and two whiskers', 'ph': 'a small round ember BIRD with glowing red-gold feathers, no bigger than a hen',
    'tg': 'a young WHITE TIGER cub with dark stripes', 'fo': 'a young red FOX with a bushy tail' }
def wolf(k): return (k in ('arm_bt', 'lrn_bt') or k.startswith('bt_') and not k.startswith('bt_p_moon') or k.startswith('elm_') and k.endswith('_wolf')) and k not in MAN
# part 77: the pages a player reaches first are painted first (steps from the beginning, by the choices in storymap.json); the generated side stories (dp_) come last
from collections import deque
sm = json.load(open('storymap.json', encoding='utf-8'))
depth = {k: 0 for k in sm if k == 'pregame' or k.startswith('op_land_') or k in ('ongoing_cultivation', 'crossroads')}
q = deque(depth)
while q:
    k = q.popleft()
    for x in sm[k].get('c', []):
        if x['to'] in sm and x['to'] not in depth: depth[x['to']] = depth[k] + 1; q.append(x['to'])
# 2026-12-27 (the user: "unique art for every scene, go back to the start"): strictly from the start of the story outwards. No road jumps the queue any more; the generated side scenes (dp_) come last but they do come.
def act(k): m = re.match(r'a(\d+)_', k); return int(m.group(1)) if m else 0
def order(k): return (k not in REDO, k not in SAFER, k.startswith('dp_'), depth.get(k, 9999), rank(k), act(k), c[k].get('arc') or '', k)
jobs, skipped = {}, 0
for k in sorted(c, key=order):
    if not (c[k].get('txt') or '').strip(): continue          # only a signpost: it has no page of its own
    if (k in have and k not in REDO) or k == 'pm_pro_white_hard' or not re.fullmatch(r'[a-z0-9_]+', k): skipped += 1; continue
    if c[k].get('loc') == 'real_world' or k in ('enter_world', 'op_fall') or k.startswith('op_land_'): continue          # part 57: gen_v57.py paints these
    if k in HARD or k.startswith('hard_') or c[k].get('hard'): continue          # hard mode has its own art (gen_hard.py)
    v = c[k]; t = v.get('t') or k
    where = (v.get('loc') or '').replace('_', ' ')
    scene = '%s%s. %s' % (t, (' (in ' + where + ')') if where else '', (v.get('txt') or '')[:900])
    scene += ' Paint exactly this moment: the people, place, time of day and objects the text names, and nothing it does not. Its own composition and camera angle, unlike any other picture of the same place. Show the key action like a single comic-book panel, readable at a glance, without any text or speech bubbles.'
    kin = next((v for x, v in KIN.items() if k.startswith(x + '_') or k in ('arm_' + x, 'lrn_' + x)), None)          # part 81: the other beasts
    if kin: scene += ' IMPORTANT: "you" in this text is ' + kin + ', never a person: show the reader as that animal, or look out through its eyes. No human figure stands for the reader.'
    if wolf(k): scene += ' IMPORTANT: "you" in this text is a young grey WOLF on four paws, never a person: show the reader as that wolf, or look out through its eyes. No human figure stands for the reader.'
    scene = SAFER.get(k, scene)
    for a, b in SCRUB: scene = re.sub(a, b, scene, flags=re.I)
    scene += ' ' + SAFE
    jobs['out\\chapters\\%s.png' % k] = scene
json.dump(jobs, open('jobs_v28e.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(jobs), 'jobs;', skipped, 'skipped (already painted)')
