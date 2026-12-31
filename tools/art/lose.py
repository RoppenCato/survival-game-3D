"""Of the pictures of bot=flat_look (see=near,far): where the farther shape has lost the near one's lines, worst first. Take them from four sides (turn=0, 1.57, 3.14, 4.71): a tower open behind showed its bare inside to a whole town.
    python tools/art/lose.py <folder of pictures>"""
import sys,glob,os,numpy as np
from PIL import Image
d=sys.argv[1]; R=[]
def en(p,size=None):
    im=Image.open(p).convert('L')
    if size: im=im.resize(size)
    a=np.asarray(im,float); g=np.abs(np.diff(a,axis=0))[:,:-1]+np.abs(np.diff(a,axis=1))[:-1]; b=24; h,w=(g.shape[0]//b)*b,(g.shape[1]//b)*b
    return np.minimum(g[:h,:w],60).reshape(h//b,b,w//b,b).mean((1,3)),im.size
for p in glob.glob(d+'/*.near.jpg'):
    f=p.replace('.near.','.far.')
    if not os.path.exists(f): continue
    n,s=en(p); q,_=en(f,s); bad=(q<1.6)&(n>4.5); R.append((bad.sum()*24*24/1000, bad.mean(), os.path.basename(p)[:-9]))
R.sort(reverse=True)
for r in R[:60]: print('%6.0f %.2f %s'%r)
