# Hard mode art (the world hates the player): its own set in out\hard\, its own mood (style_hard.txt), never the regular paintings.
# Takes every hard-only chapter from chapters.json (hard_* ids, chapters flagged hard, and the refund-path prologue scenes).
# As the hard story is written, gen_art.ps1 re-runs the dump and this builder, so new hard chapters are queued automatically.
import json, re, sys
c = json.load(open(sys.argv[1] if len(sys.argv) > 1 else 'chapters.json', encoding='utf-8'))
HARD = {'pm_pro_white_hard', 'pm_pro_rid_angry', 'pm_pro_refund', 'fate_hunt_ran', 'pm_pro_doorway', 'pm_pro_white_door'}
jobs = {}
for k in sorted(c):
    v = c[k]
    if not (k in HARD or k.startswith('hard_') or v.get('hard')) or not re.fullmatch(r'[a-z0-9_]+', k): continue
    t = v.get('t') or k
    where = (v.get('loc') or '').replace('_', ' ')
    scene = '%s%s. %s' % (t, (' (in ' + where + ')') if where else '', (v.get('txt') or '')[:380])
    scene += ' Show the key action of this moment like a single comic-book panel, readable at a glance, without any text or speech bubbles.'
    jobs['out\\hard\\%s.png' % k] = scene
json.dump(jobs, open('jobs_hard.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(jobs), 'hard jobs')
