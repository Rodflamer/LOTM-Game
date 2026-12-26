# v27 part 4: one painting per element, demon element, bloodline, clan and weapon, plus the intro splash and the prologue scenes.
import json, re
I = json.load(open('items_v27.json', encoding='utf-8'))
RC = {'Common': 'only a faint, humble glow', 'Uncommon': 'a gentle glow', 'Rare': 'a clear glow', 'Epic': 'a strong glow', 'Legendary': 'a brilliant glow',
      'Mythic': 'a fierce, overwhelming glow', 'Transcendent': 'a dazzling glow', 'Celestial': 'a starry, otherworldly glow', 'Divine': 'a blinding divine radiance'}
WT = {'fist': 'pair of fighting gauntlets', 'sword': 'straight double-edged jian sword', 'spear': 'spear', 'dagger': 'dagger', 'staff': 'long staff', 'sabre': 'curved dao sabre',
      'blunt': 'heavy blunt weapon', 'dual': 'pair of matched short blades', 'bow': 'bow', 'whip': 'whip', 'hidden': 'hidden weapon', 'body': 'set of iron claws'}
ITEM = ' Shown as ONE object or force, large and centred, glowing against the dark, like a treasure revealed. No text, no letters.'
def clean(d): return re.sub(r'\s*(Qi x[\d.]+.*)$', '', d).replace('  -  ', ', ').strip()
jobs = {}
def add(path, scene): jobs[path] = scene
# the cold open, then the prologue (ART_LIST tier 2) and the two hard-mode scenes
add(r'out\screens\intro.png', 'the cold open of a cultivation game: an endless range of ink-wash mountain peaks at night under a huge pale moon, layered mist, a thin river of gold Qi far below, wide empty dark sky across the upper middle of the frame, no people')
STEPS = {
 'pregame': "a small modern apartment at dusk: a cardboard box of desk things by the door, a cactus, a glowing PC, a warm lamp, lonely",
 'pm_pro_fall': "the same small apartment at night: a toppled office chair, a headset cable, a cold room lit only by the monitor",
 'pm_pro_rid_angry': "a city apartment block at night seen from the street, every single window and screen inside glowing the same cold white at once, the street lamps going dark one by one",
 'pm_pro_doorway': "a modern apartment doorway at night, lights off, a tall faceless figure of pure white light standing by the desk inside",
 'pm_pro_unplug': "a small bathroom lit by one buzzing mirror light; in the mirror a faceless white figure of light stands in the bathtub",
 'pm_pro_white': "the White Room: endless soft white light with no walls or floor, one small figure in sweatpants seen from behind, a faint taller white shape ahead",
 'pm_pro_white_hard': "the White Room darkened: endless white light with a vast black ink stain spreading across it like an angry storm, a small figure seen from behind, a calm faceless white figure of light standing between them and the darkness",
 'meet_xian': "Xian: a tall faceless figure of pure white light against white, calm, the light bending around it",
 'pm_pro_stance': "the White Room with three shapes rising from the white: a beast with its head low, a crowned shadow, a hand holding a brush",
 'dm_wake': "a hunger cult's shrine hall full of red lanterns, worshippers bowing toward a small figure seen from behind on the altar",
 'bt_wake': "a moon-marked spirit wolf cub in a snowy pine forest under a huge grey moon",
 'hm_wake': "a stone sect courtyard at dawn, a well, servants in grey robes, a great blue bronze bell",
 'hy_wake': "a cage on a hunters' cart in a dark forest, two kinds of light, gold and violet, glowing from the prisoner's hands",
 'nn_wake': "a long refugee road in grey rain at night, carts and bundles, small figures walking away, nobody looking back",
}
for k, v in STEPS.items(): add(r'out\steps\%s.png' % k, v)
for x in I['el']: add(r'out\items\el_%s.png' % x['id'], "a cultivation element called %s: %s The element as a living force, with %s." % (x['name'], clean(x['desc']), RC.get(x['rarity'], 'a glow')) + ITEM)
for x in I['de']: add(r'out\items\de_%s.png' % x['id'], "a corrupted demonic element called %s: %s The element as a living force in crimson, black and sickly colours, with %s." % (x['name'], clean(x['desc']), RC.get(x['rarity'], 'a glow')) + ITEM)
for x in I['bl']: add(r'out\items\bl_%s.png' % x['id'], "a bloodline called %s: %s Its ancestral spirit (the creature, power or people it comes from) rising out of a single glowing pearl of light, with %s." % (x['name'], clean(x['desc']), RC.get(x['rarity'], 'a glow')) + ' Large and centred, glowing against the dark. No text, no letters.')
for x in I['cl']: add(r'out\items\cl_%s.png' % x['id'], "a martial clan called %s: %s Their ancestral hall gate at night with the clan's %s displayed beneath a great plain banner, %s." % (x['name'], clean(x['desc']), WT.get(x['wt'], 'weapon'), RC.get(x['rarity'], 'a glow')) + ' Centred and readable on a phone. No text, no letters, no writing on the banner.')
for x in I['wp']: add(r'out\items\wp_%s.png' % x['id'], "a weapon called %s, a %s: %s Shown alone, floating, with %s." % (x['name'], WT.get(x['wt'], 'weapon'), clean(x['desc']), RC.get(x['rarity'], 'a glow')) + ITEM)
json.dump(jobs, open('jobs_v27.json', 'w', encoding='utf-8'), indent=0, ensure_ascii=False)
print(len(jobs))
