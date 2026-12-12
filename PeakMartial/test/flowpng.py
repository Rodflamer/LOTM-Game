import json,sys
from PIL import Image, ImageDraw
J=json.load(open('test/flow.json')); k=float(sys.argv[1])
PAL=[(140,198,63),(0,162,224),(241,90,36),(199,92,170),(255,203,5),(0,146,69),(110,198,235),(237,28,36),(142,106,66),(146,39,143),(215,223,35),(247,147,30),(226,180,140),(0,128,160)]
im=Image.new('RGB',(int(J['w']*k),int(J['h']*k)),(13,12,19)); d=ImageDraw.Draw(im); N=J['n']
for a,b,bk in J['m']:
    A,B=N[a-1],N[b-1]; x0,y0,x1,y1=A[0],A[1]+30,B[0],B[1]+30; pts=[]
    if bk and abs(x1-x0)>1200: continue
    dx=max(30,abs(x1-x0)*.5)
    for i in range(25):
        t=i/24; u=1-t
        pts.append(((u**3*x0+3*u*u*t*(x0+dx)+3*u*t*t*(x1-dx)+t**3*x1)*k,(u**3*y0+3*u*u*t*y0+3*u*t*t*y1+t**3*y1)*k))
    d.line(pts,fill=(70,60,90) if bk else (110,105,125),width=1)
for x,y,p,h,c,arc,o in N:
    col=PAL[(h-1)%14]; y+=30
    if p:
        P=N[p-1]; d.line([(P[0]*k,(P[1]+30)*k),(P[0]*k,y*k),(x*k,y*k)],fill=col,width=max(1,int(5*k)))
for x,y,p,h,c,arc,o in N:
    r=8*k; y+=30; d.ellipse([x*k-r,y*k-r,x*k+r,y*k+r],fill=(240,240,245) if o else PAL[(h-1)%14])
im.save('test/flow.png'); print(im.size)
