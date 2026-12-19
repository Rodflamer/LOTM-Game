# Converts art/storymap.json (written by dump_chapters.luau) into the rows the story web page reads. Run from art/map.
import json, re
d = json.load(open('../storymap.json', encoding='utf-8'))
rows = []
for k, r in sorted(d.items()):
    if r.get('h'): continue
    y = 'people' if k.startswith('pp_') else 'wander' if (r.get('a') or '').startswith('Wandering:') else 'life' if re.match(r'(nm|rm|hv|tr)_', k) else ''
    c = [[x.get('t', ''), x.get('to', ''), (1 if x.get('f') else 0) | (2 if x.get('w') else 0) | (4 if x.get('g') else 0)] for x in r.get('c', [])]
    rows.append({'id': k, 't': r.get('t', k), 'l': r.get('l', ''), 'a': r.get('a', ''), 'o': r.get('o', ''), 'k': r.get('k', ''), 'y': y, 'e': 1 if r.get('e') else 0, 'c': c})
with open('storymap.json', 'w', encoding='utf-8') as f:
    f.write('[\n' + ',\n'.join(json.dumps(x, ensure_ascii=False) for x in rows) + '\n]\n')
print(len(rows), 'rows')
