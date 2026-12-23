import sys;from PIL import Image;import numpy as np;from scipy.ndimage import gaussian_filter as G
p=sys.argv[1];a=np.asarray(Image.open(p).convert("RGBA")).astype(np.float32);al=a[...,3:]/255;w=(al>.35).astype(np.float32);rgb=a[...,:3]*w;acc=rgb.copy();ww=w.copy()
for r in (1.5,3,6,12,24,60):
    b=np.stack([G(rgb[...,i],r) for i in range(3)],-1);bw=G(w[...,0],r)[...,None];m=(ww<.5)&(bw>.003);acc=np.where(m,b/np.maximum(bw,1e-5),acc);ww=np.where(m,1,ww)
Image.fromarray(np.concatenate([acc.clip(0,255),a[...,3:]],-1).astype(np.uint8)).save(p)
