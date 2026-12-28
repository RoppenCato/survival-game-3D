"""Counts what jumps between the pictures of game/tests/pops.gd: python tools/pops.py folder..."""
import sys,glob,os
import numpy as np
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
def one(q):
    f,g=q
    a=np.asarray(Image.open(f),dtype=np.float32); b=np.asarray(Image.open(g),dtype=np.float32)
    d=np.abs(a-b).mean(-1); H,W=d.shape
    t=d[:H//8*8,:W//8*8].reshape(H//8,8,W//8,8).mean((1,3))     # tiles of 16 px at Robin's size
    m=t>6.0
    # patches that hang together
    seen=np.zeros_like(m); P=[]
    for y,x in np.argwhere(m):
        if seen[y,x]: continue
        q=[(y,x)]; seen[y,x]=True; c=[]
        while q:
            i,j=q.pop(); c.append((i,j))
            for u in (-1,0,1):
                for v in (-1,0,1):
                    A,B=i+u,j+v
                    if 0<=A<m.shape[0] and 0<=B<m.shape[1] and m[A,B] and not seen[A,B]: seen[A,B]=True; q.append((A,B))
        c=np.array(c); P.append((len(c),float(t[c[:,0],c[:,1]].mean()),int(c[:,1].min()*8),int(c[:,0].min()*8),int(c[:,1].max()*8+8),int(c[:,0].max()*8+8)))
    return f,P,float((d>12).mean()*100)
STEP=0.1; RUN=6.1     # metres between the two pictures (pops.gd), metres he runs in a second
C=["treeNear","treeFar","plantNear","plantEnd","restNear","restEnd","ground","house"]
if __name__=='__main__':
    for d in sys.argv[1:]:
        fs=sorted(glob.glob(d+'/*_a.png')); n=len(fs); k1=RUN/(max(n,1)*STEP); print(os.path.basename(d),n,'places')
        with ProcessPoolExecutor(12) as ex:
            for k in C:
                R=list(ex.map(one,[(f,f.replace('_a.','_'+k+'.')) for f in fs])); allp=[(p,f) for f,P,_ in R for p in P]; A=np.array([p[0] for p,_ in allp]) if allp else np.zeros(0)
                w=max(allp,key=lambda e:e[0][0]*e[0][1]) if allp else None
                print('  %-10s a second of running: %5.1f patches jump, %5.1f of 32 px or more, %5.2f large | worst %s'%(k,len(A)*k1,(A>=4).sum()*k1,(A>=12).sum()*k1,(os.path.basename(w[1])[:4],w[0][0],round(w[0][1]),w[0][2:]) if w else '-'))
