"""Lecture BVH + remise à plat (numpy pur) : positions et rotations globales, repère Blender (z haut, face à -y)."""
import numpy as np
AX={'X':0,'Y':1,'Z':2}; C=np.array([[1,0,0],[0,0,-1],[0,1,0]],float)
def rot(ax,a):
    c,s=np.cos(a),np.sin(a); o,z=np.ones_like(a),np.zeros_like(a)
    m={0:[[o,z,z],[z,c,-s],[z,s,c]],1:[[c,z,s],[z,o,z],[-s,z,c]],2:[[c,-s,z],[s,c,z],[z,z,o]]}[ax]; return np.moveaxis(np.array(m),2,0)
class Bvh:
    def __init__(s,p,step=1,maxf=None):
        T=open(p).read().split('MOTION'); s.n=[];s.par=[];s.off=[];ch=[];st=[];cur=-1
        for l in T[0].split('\n'):
            w=l.split()
            if not w: continue
            if w[0] in('ROOT','JOINT'): s.n.append(w[1]);s.par.append(cur);s.off.append([0,0,0]);ch.append([]);cur=len(s.n)-1
            elif w[0]=='End': s.n.append(s.n[cur]+'_fin');s.par.append(cur);s.off.append([0,0,0]);ch.append([]);cur=len(s.n)-1
            elif w[0]=='OFFSET': s.off[cur]=[float(x) for x in w[1:4]]
            elif w[0]=='CHANNELS': ch[cur]=w[2:]
            elif w[0]=='}': cur=s.par[cur]
        L=T[1].strip().split('\n'); s.dt=float(L[1].split()[-1])*step; D=np.array([np.array(l.split(),float) for l in L[2:][::step][:maxf]])
        F=len(D); s.F=F; s.off=np.array(s.off); N=len(s.n); s.G=np.zeros((F,N,3,3)); s.P=np.zeros((F,N,3)); k=0
        for i in range(N):
            R=np.broadcast_to(np.eye(3),(F,3,3)); t=np.broadcast_to(s.off[i],(F,3)).copy()
            for c in ch[i]:
                if 'pos' in c: t[:,AX[c[0]]]=D[:,k]+(0 if s.par[i]<0 else s.off[i][AX[c[0]]])
                else: R=R@rot(AX[c[0]],np.radians(D[:,k]))
                k+=1
            if s.par[i]<0: s.G[:,i]=R; s.P[:,i]=t
            else: q=s.par[i]; s.G[:,i]=s.G[:,q]@R; s.P[:,i]=s.P[:,q]+np.einsum('fij,j->fi',s.G[:,q],s.off[i])
        s.R0=np.zeros((N,3))
        for i in range(N): s.R0[i]=s.off[i]+(s.R0[s.par[i]] if s.par[i]>=0 else 0)
        s.G=C@s.G@C.T; s.P=s.P@C.T; s.R0=s.R0@C.T; s.ix={a:i for i,a in enumerate(s.n)}
