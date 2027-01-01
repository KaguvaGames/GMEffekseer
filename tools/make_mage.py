# The mage of the demo's duel: a distance field, meshed, made lighter, and packed small. Looks to +x, z up, feet at 0
import numpy as np, sys, struct, zlib
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter, map_coordinates
import trimesh, fast_simplification
def L(*a): return np.sqrt(sum(x*x for x in a))
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b+(a-b)*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
def ell(x,y,z,c,r):
    k0=L((x-c[0])/r[0],(y-c[1])/r[1],(z-c[2])/r[2]); k1=L((x-c[0])/r[0]**2,(y-c[1])/r[1]**2,(z-c[2])/r[2]**2); return k0*(k0-1)/np.maximum(k1,1e-6)
def cap(x,y,z,a,b,ra,rb,hollow=0):
    a=np.array(a,float); b=np.array(b,float); d=b-a; h=np.clip(((x-a[0])*d[0]+(y-a[1])*d[1]+(z-a[2])*d[2])/d.dot(d),0,1)
    return L(x-a[0]-d[0]*h,y-a[1]-d[1]*h,z-a[2]-d[2]*h)-(ra+(rb-ra)*h)
def parts(x,y,z):
    D=[]; m=np.abs(y)
    # the robe: leans forward, its hem blows back
    t=np.clip((2.35-z)/2.35,0,1); cx=.10-.05*t-.55*t*t; a=np.arctan2(y,x-cx)
    rx=.34+.42*t+.28*t**3; ry=.40+.26*t+.10*t**3
    fold=1+(.10*np.sin(a*7+z*1.2)+.05*np.sin(a*13-z*2.1+1))*t**1.1
    r=L((x-cx)/rx,y/ry)/fold
    hem=.05+.10*np.sin(a*3+1)+.10*np.sin(a*5)*.5-.10*np.cos(a)*-1
    d=(r-1)*.40; d=smax(d,z-2.42,.25); d=smax(d,hem-z,.04)
    d=smax(d,-np.maximum((L((x-cx)/(rx-.09),y/(ry-.09))/fold-1)*.34,z-.6),.03)  # open below
    D.append(d)
    # belt and its ends
    D.append(smax(np.abs((L((x-.06)/.47,y/.47)-1)*.47)-.045,np.abs(z-1.72+.05*x)-.06,.03)); D.append(cap(x,y,z,(.5,.10,1.68),(.56,.16,1.05),.05,.035))
    # boots
    D.append(smin(cap(x,y,z,(.55,-.25,.13),(.28,-.24,.15),.12,.14),cap(x,y,z,(.28,-.24,.15),(.16,-.2,.8),.14,.16),.08))
    D.append(smin(cap(x,y,z,(-.42,.28,.13),(-.68,.3,.15),.12,.14),cap(x,y,z,(-.66,.3,.15),(-.3,.2,.9),.14,.16),.08))
    # cape of the shoulders
    q=ell(x,y,z,(.10,0,2.34),(.50,.66,.36)); e=.05*np.sin(np.arctan2(y,x-.1)*9); q=smax(q,2.12+e-z,.05); D.append(q)
    # arms: forward, wide sleeves
    s=cap(x,m,z,(.16,.46,2.30),(.62,.40,2.06),.17,.17); s=smin(s,cap(x,m,z,(.62,.40,2.06),(1.10,.20,2.16),.16,.29),.1)
    drop=smax(np.abs(m-.28-.18*(1.1-x))-.07,ell(x,m,z,(.96,.24,1.86),(.28,.3,.42)),.05); s=smin(s,drop,.10)
    s=smax(s,-cap(x,m,z,(.92,.26,2.13),(1.5,.06,2.24),.15,.32),.03); D.append(s)
    h=smin(cap(x,m,z,(.9,.27,2.13),(1.28,.17,2.20),.075,.075),ell(x,m,z,(1.36,.155,2.24),(.07,.10,.13)),.05)
    for k in range(4): h=smin(h,cap(x,m,z,(1.37,.085+.05*k,2.33),(1.43,.07+.075*k,2.50-.02*abs(k-1.5)),.027,.022),.02)
    h=smin(h,cap(x,m,z,(1.36,.08,2.2),(1.44,.0,2.28),.03,.024),.02); D.append(h)
    # hood: pointed behind, open in front
    H=ell(x,y,z,(.17,0,2.78),(.37,.34,.42)); H=smin(H,cap(x,y,z,(.0,0,2.98),(-.50,0,3.02),.24,.05),.16); H=smin(H,cap(x,y,z,(-.50,0,3.02),(-.72,0,2.84),.06,.02),.05)
    H=smin(H,ell(x,y,z,(.12,0,2.48),(.40,.42,.2)),.1)
    H=smax(H,-ell(x,y,z,(.44,0,2.74),(.36,.235,.33)),.035); D.append(H)
    f=ell(x,y,z,(.16,0,2.72),(.2,.2,.27)); D.append(f)  # a face in the dark
    D.append(L(x-.335,m-.085,(z-2.79)*1.5)-.035)      # eyes
    return D
EYES=10; GOLD=[1,2]; SKIN=[7]; BOOT=[3,4]; DARK=[9]
if __name__=='__main__':
    s=.02; lo=np.array([-1.5,-1.05,-.05]); hi=np.array([1.65,1.05,3.4]); n=((hi-lo)/s).astype(int)
    g=[k.astype(np.float32) for k in np.meshgrid(*[lo[i]+s*np.arange(n[i]) for i in range(3)],indexing='ij')]
    D=parts(*g); v=D[0]
    for i,e in enumerate(D[1:]): v=smin(v,e,.025 if i<6 else .008)
    v=gaussian_filter(v,.7); p,f,_,_=marching_cubes(v,0,spacing=(s,)*3); p+=lo
    m=trimesh.Trimesh(p,f); P=[q for q in m.split(only_watertight=False) if len(q.faces)>40]; m=trimesh.util.concatenate(P); print(len(P),len(m.faces))
    pv,pf=fast_simplification.simplify(m.vertices.astype(np.float32),m.faces.astype(np.int32),target_count=15000,agg=5)
    G=np.stack(np.gradient(v),0); nn=np.stack([map_coordinates(G[k],((pv-lo)/s).T,order=1) for k in range(3)],1); nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9
    w=np.argmin(np.stack(parts(*pv.T)),0); kind=np.zeros(len(pv),int)  # 0 cloth 1 gold 2 skin 3 leather 4 dark 5 eyes
    for k,l in ((1,GOLD),(2,SKIN),(3,BOOT),(4,DARK),(5,[EYES])): kind[np.isin(w,l)]=k
    print(np.bincount(kind))
    ao=np.ones(len(pv))
    for dist,c in ((.05,.3),(.12,.3),(.28,.35),(.5,.3)):
        q=map_coordinates(v,((pv+nn*dist-lo)/s).T,order=1,mode='nearest'); ao-=c*np.clip((dist-q)/dist,0,1)
    ao=np.clip(ao,0,1)
    k=trimesh.Trimesh(pv,pf,process=False); k.export('mage.ply'); pf=pf[np.argsort(pf.min(axis=1),kind='stable')]
    u=np.round((pv-lo)/(hi-lo)*65535).astype('<u2')
    raw=struct.pack('<4sII6f',b'MAG1',len(pv),len(pf),*lo,*hi)+u.tobytes()+np.round(nn*127).astype('i1').tobytes()+(np.round(ao*31)*8+kind).astype(np.uint8).tobytes()+pf.astype('<u2').tobytes()
    z=zlib.compress(raw,9); open('mage.bin','wb').write(z); print(len(pv),len(pf),len(raw),len(z))
