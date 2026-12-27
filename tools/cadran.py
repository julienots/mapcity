"""Cadran du clocher de Valombre."""
from PIL import Image,ImageDraw,ImageFont,ImageFilter
import math,numpy as np
R=1024; im=Image.new('RGBA',(R,R),(0,0,0,0)); d=ImageDraw.Draw(im); c=R/2; f=ImageFont.truetype('/opt/src/fonts/UncialAntiqua-Regular.ttf',92)
d.ellipse((8,8,R-8,R-8),fill=(38,30,24,255)); d.ellipse((34,34,R-34,R-34),fill=(196,182,150,255)); d.ellipse((190,190,R-190,R-190),outline=(120,84,40,255),width=7); d.ellipse((60,60,R-60,R-60),outline=(60,44,30,255),width=6)
for i,t in enumerate(['XII','I','II','III','IIII','V','VI','VII','VIII','IX','X','XI']):
    a=math.radians(i*30); g=Image.new('RGBA',(280,140),(0,0,0,0)); ImageDraw.Draw(g).text((140,70),t,font=f,fill=(34,25,20,255),anchor='mm'); g=g.rotate(-i*30,expand=True,resample=Image.BICUBIC); im.alpha_composite(g,(int(c+math.sin(a)*376-g.width/2),int(c-math.cos(a)*376-g.height/2)))
for i in range(60):
    a=math.radians(i*6); g=i%5==0; d.line([(c+math.sin(a)*(430 if g else 440),c-math.cos(a)*(430 if g else 440)),(c+math.sin(a)*452,c-math.cos(a)*452)],fill=(40,30,24,255),width=9 if g else 4)
def aig(a,l,w):
    a=math.radians(a); u=(math.sin(a),-math.cos(a)); v=(-u[1],u[0]); p=lambda s,t:(c+u[0]*s+v[0]*t,c+u[1]*s+v[1]*t); d.polygon([p(-70,w*.6),p(l*.62,w),p(l,0),p(l*.62,-w),p(-70,-w*.6)],fill=(22,18,18,255))
aig(301,250,26); aig(18,360,17); d.ellipse((c-30,c-30,c+30,c+30),fill=(130,92,44,255))
im=im.resize((512,512),Image.LANCZOS); a=np.asarray(im).astype(float); r=np.random.default_rng(3).random((24,24))*255; n=np.asarray(Image.fromarray(r.astype('uint8')).resize((512,512),Image.BICUBIC)).astype(float)/255
a[...,:3]*=(.72+.36*n)[...,None]; Image.fromarray(a.clip(0,255).astype('uint8')).save('/home/user/umna/game/assets/tex/cadran.png')
