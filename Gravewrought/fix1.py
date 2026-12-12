s=open('make_gravewrought.py',encoding='utf8').read()
def cut(a,b,new):
    global s
    i=s.index(a); j=s.index(b,i); s=s[:i]+new+s[j:]
def r(a,b):
    global s
    if a not in s: print('MISS',a[:60])
    s=s.replace(a,b)
cut('    d = d.normalized(); s = d.cross(V((rnd','# ---------------------------------------------------------------- R15 player','''    d = d.normalized(); s = d.cross(V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-.4, 1)))).normalized(); k = rnd.choice((-1, 1)); pts = []; L *= 1.55
    for i in range(16):
        t = i / 15; pts.append(p - d * .06 + d * L * t * (1 - .30 * t) + s * k * L * (.15 * math.sin(t * 5.6) * (.4 + t) + .16 * t ** 4) + V((0, 0, 1)) * L * .30 * t * t)
    return tube(pts, lambda t: r * (1 - t) ** 1.1 * (1 + .25 * math.sin(t * 8)), mat, 7)

''')
cut('hull([HC - hd * .12','# ---------------------------------------------------------------- wing','''hull([HC + SD * a + SW * b_ * .30 + hd * c for a in (-.44, .40) for b_ in (-1, 1) for c in (-.52, -.12)], ROCK, "palm")
for k in range(5): shard(HC - hd * .40 + SD * rnd.uniform(-.4, .4) + SW * rnd.choice((-1, 1)) * .30, SD, SW, hd, .20, .12, .26, ROCK, .25)
for k in range(4):                                       # four thick fingers wrap under the grip, claws curl back up
    c = P(-.36 + k * .25, 0); a0 = math.radians(-38); at = lambda a, rr: c + (SW * math.cos(a) + hd * math.sin(a)) * rr
    for q in range(3):
        a1 = a0 + math.radians(64); p0, p1 = at(a0, .255), at(a1, .255); shard((p0 + p1) / 2, SD, ((p0 + p1) / 2 - c).normalized(), (p1 - p0).normalized(), .125, .115, (p1 - p0).length * .68, ROCK, .12); a0 = a1
    tube([at(a0 + math.radians(64) * x, .27 - .10 * x) for x in [i / 7 for i in range(8)]], lambda x: .10 * (1 - x) ** .8, OBS, 6, False, "claw")
tq = [P(.30, 0) - SW * .30 - hd * .30, P(.44, 0) - SW * .30 - hd * .02, P(.40, 0) - SW * .14 + hd * .24, P(.36, 0) + SW * .10 + hd * .30]
for a, b_ in zip(tq, tq[1:]): shard((a + b_) / 2, SD, SW, (b_ - a).normalized(), .12, .11, (b_ - a).length * .66, ROCK, .2)
''')
r('HC = WR + (WR - EL).normalized() * .42','HC = WR + (WR - EL).normalized() * .58')
r('(.07, .06, .065), .22)','(.06, .05, .055), .48)'); r('(.115, .115, .125), .5)','(.10, .10, .108), .66)')
r('To Min"].default_value = .62; mr.inputs["To Max"].default_value = -.02','To Min"].default_value = .34; mr.inputs["To Max"].default_value = -.13')
r('"From Min"].default_value = .45','"From Min"].default_value = .25')
r('e[0].position, e[0].color = .50, (0, 0, 0, 1); e[1].position, e[1].color = .66, (.93, .93, .93, 1)','e[0].position, e[0].color = .42, (0, 0, 0, 1); e[1].position, e[1].color = .74, (.95, .95, .95, 1)')
r('rnd.uniform(.35, .75), rnd.uniform(.045, .075))','rnd.uniform(.5, 1.0), rnd.uniform(.05, .085))')
r('for k in range(13):\n    t = k / 12; p = SH','for k in range(10):\n    t = k / 9; p = SH'); r('rnd.uniform(.4, .8), rnd.uniform(.05, .085))','rnd.uniform(.5, .85), rnd.uniform(.06, .095))')
r('for k in range(8): lick(P(1.1 + k * .5, .46)','for k in range(6): lick(P(1.1 + k * .6, .46)'); r('rnd.uniform(.25, .5), .04)','rnd.uniform(.3, .55), .05)')
r('.55), 26, .2,','.9), 9, .5,'); r('-.55), 26, .2,','-.9), 9, .5,')
r('(1, .004, .004), .4, 9)','(1, .003, .003), .4, 2.2)')
r('V((-.4, 17, 1.6)), MID, 48','V((-.4, 17, 1.6)), MID, 48') if False else None
r('MID = V((.3, 0, .7))','MID = V((-.5, 0, .75))')
r('"front", (-.4, 17, 1.6), MID, 48','"front", (-.9, 19, 1.8), MID, 46'); r('(-9, 14, 3.4), MID + V((-.4, 0, -.1)), 48','(-9, 16, 3.6), MID + V((-.9, 0, -.1)), 46'); r('(8, -15, 3.6), MID, 48','(8, -15, 3.6), MID + V((.8, 0, 0)), 46')
r('HC + V((-1.2, 3.8, .9)), HC, 60','HC + V((-3.6, 2.6, -.2)), HC, 58'); r('mid + V((-2.2, 6.6, 2.2)), mid, 50','mid + V((-1.6, 8.2, 2.6)), mid, 50')
open('make_gravewrought.py','w',encoding='utf8').write(s)
