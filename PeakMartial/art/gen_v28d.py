# v28 phase D: one painting per story arc (the cinema screen's arcs["Arc Title"]), from STORY_BREAKDOWN.md section 9 and XianDepth.
import json, re
md = open('../STORY_BREAKDOWN.md', encoding='utf-8').read().split('## 9.')[1]
dep = open('../new/XianDepth.luau', encoding='utf-8').read()
jobs, names = {}, {}
def slug(t): return re.sub(r'[^a-z0-9]+', '_', t.lower()).strip('_')
def add(title, scene):
    k = 'arc_' + slug(title)
    jobs['out\\arcs\\%s.png' % k] = scene + ' The player is a small figure seen from behind.'
    names[k] = title
for m in re.finditer(r'^- \*\*([^*]+)\*\* \(([^)]*)\)\. (.+?)(?: Karma| Crosses| One fight| Two bad| -?\d+\.\.)', md, re.M):
    t, prem = m.group(1), m.group(3)
    if '/' in t or 'reckonings' in t: continue
    add(t, '%s: %s' % (t, prem))
for m in re.finditer(r'\["([^"]+)"\] = "([^"]+)"', dep):
    k, v = m.group(1), m.group(2)
    if k in ('Ash-Mother', 'Old Huo', 'Lan Qiu', 'Brother Nothing', 'Pebble', 'Zhou the Third'):
        add(k, 'A portrait of a cultivation-world character. ' + v)
    else:
        add('Trial: ' + k, 'A cultivator undergoing a body trial in a misty mountain courtyard while a wandering elder watches. ' + v)
json.dump(jobs, open('jobs_v28d.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
json.dump(names, open('names_v28d.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(jobs))
