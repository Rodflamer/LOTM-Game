# recast/delta.py: packs a regenerated XianBeats file as copy-ops from text already live in Studio. Run from PeakMartial BEFORE committing (it compares with HEAD)
import re,glob,subprocess,os,sys
S=os.path.dirname(os.path.abspath(__file__))
def H(b):
    x=0
    for c in b:x=(x*31+c)%2147483647
    return x
head=lambda p:subprocess.run(['git','show','HEAD:PeakMartial/'+p],capture_output=True).stdout.replace(b'\r\n',b'\n')
MAPS=[b'']
for f in ('j1_road','j2_palace','j3_east0','j3_east1','j4_north','j5_south'):
    MAPS.append(re.search(rb'!map - (.*)',open('recast/%s.txt'%f,'rb').read()).group(1).strip())
def ap(b,m):
    for kv in m.split(b';') if m else []:
        k,v=kv.split(b'='); b=re.sub(rb'(?<![A-Za-z0-9])'+k+rb'(?![A-Za-z0-9])',v,b)
    return b
files=sorted([os.path.basename(p)[:-5] for p in glob.glob('new/XianBeats*.luau') if '51' not in p])
files=['XianBeats50']+[f for f in files if f!='XianBeats50']
src={}
for f in files:
    b=head('new/%s.luau'%f); 
    if f=='XianBeats50' or re.search(rb'\b(Shan|Riv|Bai Feng|the Monk|The Monk|Hunter|Sect Heir)\b',b): src[f]=b
for p in glob.glob('src/XianStory*.luau')+glob.glob('new/XianStory*.luau'):
    n=os.path.basename(p)[:-5]
    if re.match(r'XianStory\d*$',n): src[n]=head(p) or open(p,'rb').read()
print({k:len(v) for k,v in src.items()})
K=20;idx={};cor=[]
for f,b in src.items():
    for mi,m in enumerate(MAPS):
        t=ap(b,m)
        if mi and t==b: continue
        ci=len(cor);cor.append((f,mi,t))
        for i in range(0,len(t)-K,5): idx.setdefault(t[i:i+K],(ci,i))if False else idx.setdefault(t[i:i+K],[]).append((ci,i))
print('corpora',len(cor),'grams',len(idx))
def enc(t):
    i=0;ops=[];lit=b''
    while i<len(t):
        best=None
        for s in range(5):
            for ci,j in idx.get(t[i+s:i+s+K],())[:60]:
                c=cor[ci][2]; a=j-s
                if a<0 or c[a:a+s]!=t[i:i+s]: continue
                n=s+K
                while i+n+64<=len(t) and c[a+n:a+n+64]==t[i+n:i+n+64]: n+=64
                while i+n<len(t) and a+n<len(c) and c[a+n]==t[i+n]: n+=1
                if best is None or n>best[0]: best=(n,ci,a)
        if best and best[0]>=26:
            if lit: ops.append(lit);lit=b''
            ops.append(best);i+=best[0]
        else: lit+=t[i:i+1];i+=1
    if lit: ops.append(lit)
    return ops
used={}
res={}
for n in ('XianBeats50','XianBeats51'):
    t=open('new/%s.luau'%n,'rb').read().replace(b'\r\n',b'\n'); ops=enc(t); chk=b''.join(o if isinstance(o,bytes) else cor[o[1]][2][o[2]:o[2]+o[0]] for o in ops); assert chk==t
    out=[]
    for o in ops:
        if isinstance(o,bytes): out.append(b'%d:'%len(o)+o)
        else:
            u=used.setdefault(o[1],len(used)+1); out.append(b'@%d,%d,%d;'%(u,o[2],o[0]))
    d=b''.join(out); res[n]=d; print(n,len(t),H(t),'delta',len(d),'ops',len(ops)); assert b']=]' not in d
    open(S+'/%s.delta'%n,'wb').write(d)
print('USED',[(cor[c][0],cor[c][1],len(src[cor[c][0]])) for c in used])
print(MAPS)
