# v28 part 13: one painting per chapter (every story; hard mode gets its own set later), in play order: prologue, beginnings, main roads, then arcs.
# chapters.json comes from the headless loader (every STEPS entry after install). Chapters that already have a painting in XianArt are skipped.
import json, re, sys
c = json.load(open(sys.argv[1] if len(sys.argv) > 1 else 'chapters.json', encoding='utf-8'))          # chapters.json: lune run art/dump_chapters.luau
art = open('../new/XianArt.luau', encoding='utf-8').read()
have = set(re.findall(r'^\s*([a-z][a-z0-9_]*)\s*=\s*\d{9,}', art.split('A.STEPS = {')[1], re.M)) | set(re.findall(r'([a-z][a-z0-9_]*) = \d{9,}', art.split('local MORE = {')[1].split('}')[0]))
HARD = {'pm_pro_white_hard', 'pm_pro_rid_angry', 'pm_pro_refund', 'fate_hunt_ran', 'pm_pro_doorway', 'pm_pro_white_door'}
PRE = {'real_world', 'void', 'white_room', 'within'}
ARCORDER = ['og_', 'bx_', 'dx_', 'hx_', 'yx_', 'nx_', 'sq_', 'gx_', 'ex_', 'kx_', 'rx_', 'wx_', 'ax_', 'lx_', 're_', 'nv_', 'sd_', 'cs_', 'sp_']
def rank(k):          # v28 part 29: everything before the game is installed first, then the earliest arcs in play order
    v = c[k]
    if k.startswith('pm_pro') or k in HARD or (v.get('loc') or '') in PRE: return (0, 0)
    if re.match(r'(hz|hy|wv|ar|o)_', k) or k.endswith('_wake'): return (1, 0)
    if not v.get('arc'): return (2, 0)
    for i, p in enumerate(ARCORDER):
        if k.startswith(p): return (3, i)
    if re.match(r'(pp|nm|rm|hv|tr)_', k): return (5, 0)          # recurring people, nemeses, romance, heavens, wounds: last
    return (4, 0)
jobs, skipped = {}, 0
for k in sorted(c, key=lambda k: (rank(k), c[k].get("arc") or "", k)):
    if k in have or k == 'pm_pro_white_hard' or not re.fullmatch(r'[a-z0-9_]+', k): skipped += 1; continue
    if k in HARD or k.startswith('hard_') or c[k].get('hard'): continue          # hard mode has its own art (gen_hard.py)
    v = c[k]; t = v.get('t') or k
    where = (v.get('loc') or '').replace('_', ' ')
    scene = '%s%s. %s' % (t, (' (in ' + where + ')') if where else '', (v.get('txt') or '')[:380])
    scene += ' Show the key action of this moment like a single comic-book panel, readable at a glance, without any text or speech bubbles.'
    jobs['out\\chapters\\%s.png' % k] = scene
json.dump(jobs, open('jobs_v28e.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(jobs), 'jobs;', skipped, 'skipped (already painted)')
