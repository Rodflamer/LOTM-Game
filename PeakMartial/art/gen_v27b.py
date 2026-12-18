# v27 part 4b: story art groups A (beginnings), B (shared-world landmarks), C (crossroads). See ARC_ART_PLAN.md.
import json
hy = json.load(open('C:/Users/tyren/AppData/Local/Temp/claude/s/245090948824/scratchpad/hyb.json'))
jobs = {}
def add(k, v): jobs['out\\steps\\%s.png' % k] = v
add('ar_wake', "a city built for giants at night, eight enormous finished stairs climbing into mist and a ninth stair stopping in mid-air; at the foot, a small figure seen from behind being pulled out of wet mortar in the foundation by a mason in an apron")
add('wv_wake', "a dark temple of looms at night, a small figure seen from behind tangled in glowing red threads of fate that run from their fingers to every person in the room, an old blind woman cutting them free with a bone needle")
for k, h in hy.items():
    add('hz_%s_wake' % k, "%s. %s The figure %s waits nearby. The player is a small figure seen from behind." % (h['title'], h['wake'].replace("'", ""), h['fig']))
B = {
 'crossroads': "the Crossroads of Three Winds: three roads meeting on a windswept plain at night, a monk, a hunter and a young sect heir in fine robes waiting at the waystone, a small figure approaching from behind",
 'throne_gate': "the gate of the Sealed Throne: a colossal sealed stone gate in a mountain wall, chains of light across it, a small figure before it seen from behind",
 'throne_revelation': "the Last Warden inside the Sealed Throne hall: an ancient armoured guardian kneeling before an empty throne that glows like a keystone, threads of Qi running from it into the walls of the world",
 'throne_deliberation': "the empty Sealed Throne at night, a monk, a hunter and a sect heir standing around it arguing, the seat glowing and unclaimed",
 'council_assembly': "the Council of Seven: seven great clan leaders in a ring of stone seats under the night sky, banners of dragon, sword and void behind them",
 'abyss_signal': "a crack of the Abyss opening in a mountainside at night, violet darkness pouring out, a lone young man walking out of it",
 'eastern_valley_explore': "the Eastern Door: an enormous ancient door carved into a valley wall at night, half buried, the valley around it overgrown and silent",
 'archive_entrance': "the First Archive: an endless hall of scroll shelves inside a mountain at night, lanterns floating, an archivist holding a lamp at the entrance",
 'northern_arrival': "the frozen North at night: a camp of tents at the foot of a distorted ice fortress, the air bending around it, aurora above",
 'ninth_thread_activation': "the ninth thread: eight great threads of light holding the world in a formation, and a ninth thread igniting in the hands of a small figure seen from behind",
 'council_formation': "the Formation of Eight: eight cultivators standing on eight points of a vast glowing formation circle carved into a mountain top, light rising between them",
 'throne_interior': "inside the Sealed Throne: a vast dark hall of pillars, inscriptions glowing faintly on the walls, the throne far away at the end in a pool of gold light",
}
for k, v in B.items(): add(k, v)
C = {
 'cx_winds': "The Knife at the Three Winds: a tense night standoff at a windswept crossroads, a hidden knife glinting in a hand, three travellers frozen in the moment before",
 'cx_throne': "The Empty Seat: the glowing empty Sealed Throne, cracks of light running through it, a hand reaching toward it, everything holding its breath",
 'cx_formation': "The Ninth Hour: a giant glowing formation in the sky with eight threads lit and the ninth flickering, a vast dark abyss opening beneath it",
 'cx_xian': "The Guide's Throat: Xian, a tall faceless figure of pure white light, standing very still in the dark while a small figure faces it, a choice between them",
}
for k, v in C.items(): add(k, v)
json.dump(jobs, open('jobs_v27b.json', 'w', encoding='utf-8'), indent=0, ensure_ascii=False)
print(len(jobs))
