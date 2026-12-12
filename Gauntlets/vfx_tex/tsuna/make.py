# Tsuna-style soft flame tongue, 4x4 looping flipbook (our own procedural art): pale rim, gold body, orange heart
import numpy as np
from PIL import Image
S=256
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def frame(f,pal):
    p=2*np.pi*f/16
    y,x=np.mgrid[0:S*2,0:S*2]/(S*2-1.0); v=1-y; u=x*2-1
    v=(v-0.04)/0.92
    # scrolling, time-periodic warp: licks travel up
    wx=0.07*np.sin(9*v-p*2+1.3*np.sin(5*u+p))+0.04*np.sin(17*v-p*3+2*u)
    def tongue(cx,lean,h,w,ph):
        vv=np.clip(v/h,0,1.001)
        c=cx+lean*vv**1.6+0.16*np.sin(4.0*vv-p+ph)*vv**1.3
        wd=w*np.clip(vv+0.10,0,1)**0.42*np.clip(1-vv,0,1)**0.72
        d=wd-np.abs(u+wx*vv-c)
        base=ss(-0.02,0.10,v)
        return np.where(v<h,d,-1)*base-(1-base)*0.2
    d=np.maximum.reduce([tongue(0,0.02,0.96,0.62,0),tongue(-0.30,-0.22,0.62+0.05*np.sin(p),0.36,1.7),tongue(0.31,0.24,0.54+0.06*np.sin(p+2),0.34,3.1)])
    # a drop that breaks off the tip
    ly=0.80+0.16*((f%8)/8); r=0.075*(1-((f%8)/8)); dd=r-np.hypot((u-0.18*np.sin(p+2))*1.0,(v-ly)*1.5); d=np.where((f%8)>1,np.maximum(d,dd),d)
    a=ss(0.0,0.07,d)
    rim=np.exp(-(np.clip(d,0,None)/0.085)**2)
    heart=ss(0.13,0.42,d)*ss(0.75,0.1,v)
    cav=ss(0.25,0.0,np.abs(d-0.2-0.05*np.sin(12*v-p*2)))*0.18
    C=lambda k: np.array(pal[k],float)[None,None,:]
    col=C('body')+(C('heart')-C('body'))*np.clip(heart+cav,0,1)[...,None]
    col=col+(C('rim')-col)*(rim*0.9)[...,None]
    al=a*(0.62+0.38*np.clip(rim+heart*0.6,0,1))*ss(-0.02,0.30,v)
    im=np.dstack([np.clip(col,0,255),al*255]).astype(np.uint8)
    return Image.fromarray(im,'RGBA').resize((S,S),Image.LANCZOS)
for n,pal in {'tsuna_gold':dict(rim=(255,244,190),body=(255,186,70),heart=(242,104,26)),'tsuna_blue':dict(rim=(225,245,255),body=(96,180,255),heart=(28,92,240))}.items():
    sh=Image.new('RGBA',(S*4,S*4))
    for f in range(16): sh.paste(frame(f,pal),((f%4)*S,(f//4)*S))
    sh.save(n+'_4x4.png')
bg=Image.new('RGBA',(1024,512),(30,18,14,255)); a=Image.open('tsuna_gold_4x4.png').resize((512,512)); b=Image.open('tsuna_blue_4x4.png').resize((512,512)); bg.alpha_composite(a,(0,0)); bg.alpha_composite(b,(512,0)); bg.convert('RGB').save('preview.jpg',quality=80)
