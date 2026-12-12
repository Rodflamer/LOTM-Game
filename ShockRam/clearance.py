import bpy
from mathutils import Matrix as M
from mathutils.bvhtree import BVHTree
def tree(os,mt):
    v=[];f=[]
    for o in os:
        n=len(v); v+=[mt@x.co for x in o.data.vertices]; f+=[[n+i for i in p.vertices] for p in o.data.polygons]
    return BVHTree.FromPolygons(v,f)
P={}
for o in bpy.data.objects:
    if 'piece' in o: P.setdefault(o['piece'],[]).append(o)
mvn=('Drum','Ram1','Ram2','Ram3')
st={p:tree(P[p],M()) for p in P if p not in mvn}
D=M.Translation((1.62,0,-.05)); tot=0
for s in range(21):
    t=s/20; T=D@M.Rotation(1.0472*t,4,'Y')@D.inverted()
    for m in mvn:
        w=tree(P[m],T@M.Translation((0,0 if m=='Drum' else 1.15*t,0)))
        for p,q in st.items():
            h=len(w.overlap(q))
            if h: tot+=h; print('CLR',t,m,p,h)
print('CLR total',tot)
