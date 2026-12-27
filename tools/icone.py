"""Icône : le portrait calculé par film.py (plan icone), front assombri, yeux renforcés, deux cadrages."""
from PIL import Image,ImageFilter,ImageDraw,ImageEnhance,ImageChops
O='/home/user/umna/game/assets/ui/'; im=Image.open('/opt/src/film/icone/0000.png').convert('RGB')
f=Image.new('L',im.size,0); ImageDraw.Draw(f).polygon([(340,440),(450,430),(460,560),(425,588),(380,565)],fill=200); f=f.filter(ImageFilter.GaussianBlur(7)); im=Image.composite(im.point(lambda v:int(v*.22)),im,f)
y=im.crop((0,575,864,630)).point(lambda v:max(0,(v-215)*6)); e=Image.new('RGB',im.size); e.paste(y.crop((345,0,510,55)),(345,575)); 
for r,k in ((9,1.0),(26,1.3)): im=ImageChops.screen(im,e.filter(ImageFilter.GaussianBlur(r)).point(lambda v:min(255,int(v*k))))
def cadre(cx,cy,c): return im.crop((int(cx-c/2),int(cy-c/2),int(cx+c/2),int(cy+c/2)))
def fini(i):
    g=ImageEnhance.Color(i.filter(ImageFilter.GaussianBlur(i.width/38))).enhance(1.5); return ImageEnhance.Contrast(ImageChops.screen(i,g.point(lambda v:int(v*.34)))).enhance(1.06)
p=fini(cadre(462,470,690)); p.resize((512,512),Image.LANCZOS).save(O+'icone.png'); p.resize((192,192),Image.LANCZOS).save(O+'icone_192.png')
g=fini(cadre(462,468,864)); g.resize((432,432),Image.LANCZOS).convert('RGBA').save(O+'icone_av.png')
if __name__=='__main__':
    W=Image.new('RGB',(1000,432),(90,90,100)); m=Image.new('L',(432,432),0); ImageDraw.Draw(m).ellipse((72,72,360,360),fill=255); W.paste(p.resize((400,400)),(10,16)); W.paste(g.resize((432,432)),(420,0),m); W.paste(p.resize((96,96)),(880,160)); W.save('/tmp/ico.png')
