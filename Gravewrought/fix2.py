s=open('make_gravewrought.py',encoding='utf8').read()
def r(a,b):
    global s
    if a not in s: print('MISS',a[:60])
    s=s.replace(a,b)
r('To Min"].default_value = .34; mr.inputs["To Max"].default_value = -.13','To Min"].default_value = .46; mr.inputs["To Max"].default_value = -.06'); r('"From Min"].default_value = .25','"From Min"].default_value = .42')
r('p = a[int(q * 16)].lerp(b_[int(q * 16)], t); lick(p,','p = a[int(q * 13.5)].lerp(b_[int(q * 13.5)], t) + V((-.34, -.92, -.13)) * .22 * math.sin(math.pi * t) * q * .84; lick(p,')
r('rnd.uniform(.5, 1.0), rnd.uniform(.05, .085))','rnd.uniform(.8, 1.3), rnd.uniform(.07, .11))')
r('HC + V((-3.6, 2.6, -.2)), HC, 58','HC + V((-1.7, -3.2, -.9)), HC, 56')
r('wp(1.05, 1.35), wp(1.75, 2.55); TIPS = [(4.9, 3.75), (5.35, 1.95), (4.75, .05), (3.2, -1.45)]','wp(1.15, 1.5), wp(1.95, 2.85); TIPS = [(5.6, 4.1), (6.1, 2.1), (5.4, .0), (3.6, -1.7)]')
r('MID = V((-.5, 0, .75))','MID = V((-.1, 0, .95))')
open('make_gravewrought.py','w',encoding='utf8').write(s)
