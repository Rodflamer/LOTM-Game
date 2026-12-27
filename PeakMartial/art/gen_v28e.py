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
SAFE = 'ROBLOX-SAFE (strict, for all ages; a painting was pulled and the account warned on 2026-12-26): NO blood of any colour, NO wounds, cuts or injuries, NO dead or dying people or animals, NO bodies lying on the ground, NO corpses or bones of people, NO weapon or claw touching anybody, NO attack landing. If the text has a fight or a death in it, paint the calm moment BEFORE it, or the place and the weather, or an empty thing left behind (a cloak, a lamp, tracks in snow): tension shown by posture and light, never by harm. No hanged or hanging figures, executions, torture, chains on people, no smoking, pipes or tobacco, no gambling (dice, dice cups, cards, coins on tables, gaming tables, fortune wheels), no drugs, alcohol, nudity or sexual content. Everyone fully clothed. Original designs only: nothing from an existing game, film, anime or book.'
SAFER = {          # chapters whose first painting broke the rule: the scene to paint instead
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
def order(k): return (k not in REDO, not k.startswith(('arm_', 'lrn_', 'elm_')), k.startswith('dp_'), depth.get(k, 9999), rank(k), c[k].get('arc') or '', k)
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
