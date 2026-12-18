# v28 part 13: one painting per chapter (every story, plus the hard-mode chapters), in play order: prologue, beginnings, main roads, then arcs.
# chapters.json comes from the headless loader (every STEPS entry after install). Chapters that already have a painting in XianArt are skipped.
import json, re, sys
c = json.load(open(sys.argv[1], encoding='utf-8'))
art = open('../new/XianArt.luau', encoding='utf-8').read()
have = set(re.findall(r'^\s*([a-z][a-z0-9_]*)\s*=\s*\d{9,}', art.split('A.STEPS = {')[1], re.M)) | set(re.findall(r'([a-z][a-z0-9_]*) = \d{9,}', art.split('local MORE = {')[1].split('}')[0]))
HARD = {'pm_pro_white_hard', 'pm_pro_rid_angry', 'pm_pro_refund', 'fate_hunt_ran', 'pm_pro_doorway', 'pm_pro_white_door'}
def rank(k):
    v = c[k]
    if k.startswith('pm_pro') or k in HARD: return 0
    if re.match(r'(hz|hy|wv|ar|o)_', k) or k.endswith('_wake'): return 1
    if not v.get('arc'): return 2
    return 3
jobs, skipped = {}, 0
for k in sorted(c, key=lambda k: (rank(k), k)):
    if k in have or not re.fullmatch(r'[a-z0-9_]+', k): skipped += 1; continue
    v = c[k]; t = v.get('t') or k
    where = (v.get('loc') or '').replace('_', ' ')
    scene = '%s%s. %s' % (t, (' (in ' + where + ')') if where else '', (v.get('txt') or '')[:380])
    scene += ' Show the key action of this moment like a single comic-book panel, readable at a glance, without any text or speech bubbles.'
    if k in HARD: scene += ' HARD MODE: the world is colder and crueller here: grey sleet, frost, a bruised sky, and something vast and patient watching from the dark.'
    jobs['out\\chapters\\%s.png' % k] = scene
json.dump(jobs, open('jobs_v28e.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(jobs), 'jobs;', skipped, 'skipped (already painted)')
