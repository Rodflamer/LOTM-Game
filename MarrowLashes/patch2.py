s=open('make_lashes.py',encoding='utf8').read()
def r(a,b):
    global s
    if a not in s: print('MISS',a[:60])
    s=s.replace(a,b)
r('th = node(nt, "ShaderNodeMath", operation="MULTIPLY"); L.new(sp.outputs[0], th.inputs[0]); L.new(n2.outputs["Fac"], th.inputs[1])',
 'pw = node(nt, "ShaderNodeMath", operation="POWER"); pw.inputs[1].default_value = 2.6; L.new(sp.outputs[0], pw.inputs[0]); na = node(nt, "ShaderNodeMath", operation="MULTIPLY_ADD"); na.inputs[1].default_value = .8; na.inputs[2].default_value = .5; L.new(n2.outputs["Fac"], na.inputs[0]); th = node(nt, "ShaderNodeMath", operation="MULTIPLY"); L.new(pw.outputs[0], th.inputs[0]); L.new(na.outputs[0], th.inputs[1])')
r('e[0].position = .40; e[1].position = .52','e[0].position = .46; e[1].position = .62')
r('(.050, .085, .150, 1)','(.028, .050, .095, 1)'); r('(.006, .010, .022, 1)','(.003, .005, .012, 1)')
r('rr = radius(s, R) * 1.08','rr = radius(s, R) * 1.17')
open('make_lashes.py','w',encoding='utf8').write(s)
