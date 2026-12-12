s=open('make_game.py',encoding='utf8').read()
def r(a,b):
    global s
    if a not in s: print('MISS',a[:60])
    s=s.replace(a,b)
r('if depth < 3 and rnd.random() < .62','if depth < 2 and rnd.random() < .36')
r('math.radians(a), .085, 0, 0)','math.radians(a), .105, 0, 0)'); r('math.radians(a), .075, 0, 0)','math.radians(a), .095, 0, 0)'); r('math.radians(a), .085, .05, 0)','math.radians(a), .10, .05, 0)')
r('for k in range(9): a = k * 40','for k in range(8): a = k * 45')
r('wid * .80, dist, dist + L)); u, v, wid, dist = nu, nv, wid * .80','wid * .86, dist, dist + L)); u, v, wid, dist = nu, nv, wid * .86')
r('wid * .78, dist, depth + 1)','wid * .80, dist, depth + 1)')
r('e[0].position = .38; e[1].position = .46','e[0].position = .41; e[1].position = .465'); r('x = e.new(.54)','x = e.new(.535)'); r('x = e.new(.62)','x = e.new(.59)')
r('cm = lambda u: 1 if .44 < u < .56 else sm(.38, .44, u) if u < .5 else 1 - sm(.56, .62, u)','cm = lambda u: 1 if .465 < u < .535 else sm(.41, .465, u) if u < .5 else 1 - sm(.535, .59, u)')
r('rnd.choice((-1, 1)) * rnd.uniform(16, 44)','(1 if i % 2 else -1) * rnd.choice((1, 1, -1)) * rnd.uniform(14, 40)')
open('make_game.py','w',encoding='utf8').write(s)
