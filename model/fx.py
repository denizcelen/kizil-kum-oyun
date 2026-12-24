"""Işıklı efektler (numpy) → /opt/b3d/son/*.png + json (pt: noktadaki boy, isik: toplamalı karışım)"""
import numpy as np, json, sys; from PIL import Image; from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc
S='/opt/b3d/son/'; q=np.random.default_rng(12); K=2.6
def izg(w,h): y,x=np.mgrid[0:int(h*K),0:int(w*K)]; return (x+.5)/K-w/2,(y+.5)/K-h/2
def yaz(ad,L,w,h,isik=True,tek=True):
    """L: kare listesi; her kare (h,w,3) ışık ya da (h,w,4)"""
    o=[]
    for a in L:
        if a.shape[-1]==3: a=1-np.exp(-np.clip(a,0,None)*1.25); m=np.clip(a.max(-1,keepdims=True),1e-4,1); a=np.concatenate([a/m,m],-1)
        o.append((np.clip(a,0,1)*255).astype('u1'))
    im=Image.fromarray(np.concatenate(o,1)); im.save(S+ad+'.png',optimize=True); json.dump(dict(kare=len(L),w=o[0].shape[1],h=o[0].shape[0],pt=[w,h],isik=isik),open(S+ad+'.json','w'))
def r(c): c=c if isinstance(c,tuple) else ((c>>16&255)/255,(c>>8&255)/255,(c&255)/255); return np.array(c)
def g(d,s): return np.exp(-(d/s)**2)[...,None]
def gur(n,us=1.6,t=0):
    z=np.random.default_rng(t); f=np.hypot(*np.meshgrid(np.fft.fftfreq(n),np.fft.fftfreq(n))); f[0,0]=1; a=np.real(np.fft.ifft2((z.normal(size=(n,n))+1j*z.normal(size=(n,n)))/f**us)); a-=a.min(); return a/a.max()
B=np.ones(3)
def kenar(x,y,w,h): return np.clip((1-np.maximum(np.abs(x)/(w/2),np.abs(y)/(h/2)))*6,0,1)[...,None]

# ==== Boyanmış ışık: net kademeler + renk kayması + yumuşak hale ====
PAL={'altin':(0xC01048,0xFF4A08,0xFFA818,0xFFF0A0),'kizil':(0x7A0868,0xF01838,0xFF7A28,0xFFE8B0),'mavi':(0x3A10B8,0x1458FF,0x30C8FF,0xE8FFFF),'lim':(0x08706A,0x28C020,0xC0F818,0xFFFFD0),'mor':(0x3808A0,0x8A20F8,0xE070FF,0xFFF0FF),'beyaz':(0x909090,0xC0C0C0,0xE8E8E8,0xFFFFFF)}
sm=lambda x,a,b: (lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def boya(I,pal,hale=1.0,yum=.055,es=(.10,.32,.58,.82),hb=5.5):
    """I: 0..1 yoğunluk → kademeli boya + aynı renkte hale (RGBA)"""
    c=[r(x) for x in PAL[pal]]; H_,W_=I.shape; dk=mc(gur(256,1.35,31),np.mgrid[0:H_,0:W_]*1.7%255,order=1); I0=I; I=np.clip(I+(dk-.5)*.22*np.clip(I*3,0,1)*np.clip((1-I)*3,0,1),0,1); C=np.ones(I.shape+(3,))*c[0]
    for e,k in zip(es[1:],c[1:]): m=sm(I,e-yum,e+yum)[...,None]; C=C*(1-m)+k*m
    X_=[0]+[(es[i]+(es[i+1] if i<3 else 1))/2 for i in range(4)]; G_=np.stack([np.interp(gf(I,1.2),X_,[c[0][k]]+[q_[k] for q_ in c]) for k in range(3)],-1); C=np.clip(C*.5+G_*.5+np.clip(gf(I0,1.5)-.72,0,1)[...,None]*1.1,0,1); A=sm(I,es[0]-yum,es[0]+yum); H=np.clip(gf(A,hb*K/2)*.62*hale+gf(A,hb*K)*.4*hale,0,.8); T=A+H*(1-A); hc=c[1]*.75+c[2]*.25; return np.dstack([(C*A[...,None]+hc*(H*(1-A))[...,None])/np.maximum(T,1e-4)[...,None],T])
def nz(X,Y,t,ol=5.0,us=1.5): return mc(gur(256,us,t),[(Y*ol+t*37)%255,(X*ol+128+t*11)%255],order=1,mode='wrap')
def kes(a,X,Y,w,h): a=a.copy(); a[...,3]*=kenar(X,Y,w,h)[...,0]; return a
def y_(ad,L,w,h): yaz(ad,L,w,h,False)
# yıldız parlaması: iki takım keskin ışın + çekirdek
X,Y=izg(100,100); D=np.hypot(X,Y); T=np.arctan2(Y,X)
def isin(n,don,boy,kal): z=np.abs(np.sin((T-don)*n/2)); return np.clip(1-D/boy-z*D/kal*np.sqrt(D/boy+.05),0,1)
I=np.maximum.reduce([isin(4,.12,48,7),isin(4,.90,30,6)*.95,isin(8,.5,22,6)*.8,np.clip(1.15-D/15,0,1)]); yaz('e_parlama',[((sm(I,.02,.5)*1.0+sm(I,.35,.6)*1.4+np.exp(-D/13)*.5)[...,None]*kenar(X,Y,100,100))*B],100,100)
# şok halkası: kalınlığı değişen fırça darbesi
n=nz(np.cos(T)*9,np.sin(T)*9,3,6); n2=nz(np.cos(T)*22,np.sin(T)*22,5,6); R0=40; u=(D-R0)/(.7+2.6*n**1.5); I=np.where(u>0,np.exp(-(u*1.4)**2),np.exp(-(u*.55)**2))*sm(n2+n*.5,.35,.6); yaz('e_halka',[((sm(I,.25,.42)*1.1+I*.35+np.where(D<R0,np.exp(-(R0-D)/9),0)*.22)[...,None]*kenar(X,Y,100,100))*B],100,100)
x,y=izg(10,32); s=np.clip((16+y)/24,0,1)**1.4*np.sqrt(np.clip((14-y)/7,0,1)); yaz('e_kivilcim',[((sm(1-np.abs(x)/(2.6*s+.05),0,.35)*1.6+np.exp(-(x/(2.6*s+.3))**2)*s*.5)[...,None])*B],10,32)
x,y=izg(34,34); a_=np.abs(x);b_=np.abs(y); I=np.clip(1-(a_**.5+b_**.5)**2/15.5,0,1); yaz('e_parilti',[((sm(I,.02,.22)*1.7+np.exp(-np.hypot(x,y)/5)*.45)[...,None]*kenar(x,y,34,34))*B],34,34)
# şimşek topu: kalından inceye kırık dallar
def dalc(im,p,yon,boy,kal,der,z):
    from PIL import ImageDraw; n=max(int(boy/5),2); yon+=0
    for i in range(n):
        a=yon+z.uniform(-.75,.75); q2=p+np.array([np.cos(a),np.sin(a)])*boy/n; w=max(kal*(1-i/n*.75),.4)*K; ImageDraw.Draw(im).line([tuple((p+C0)*K*2),tuple((q2+C0)*K*2)],fill=255,width=max(int(w*2),1)); p=q2
        if der and z.random()<.5: dalc(im,p,a+z.choice([-1,1])*z.uniform(.5,1.1),boy*.42,w/K*.6,der-1,z)
def simsek(w,t,pal,n=6):
    global C0; C0=np.array([w/2,w/2]); z=np.random.default_rng(t); im=Image.new('L',(int(w*K)*2,)*2); f=z.uniform(0,6.28); [dalc(im,np.zeros(2),f+i*6.283/n+z.uniform(-.3,.3),w*z.uniform(.33,.46),2.1,2,z) for i in range(n)]
    m=np.asarray(im.resize((int(w*K),)*2,Image.LANCZOS),dtype='f')/255; X,Y=izg(w,w); D=np.hypot(X,Y); I=np.maximum(gf(m,.35)*1.0,np.clip(1.25-D/(w*.13)*.85-.3*nz(X,Y,t),0,1)); I=np.maximum(I,gf(m,1.6)*.75); return kes(boya(I,pal,1.1),X,Y,w,w)
y_('e_yildirimUc',[simsek(50,i,'mavi') for i in range(4)],50,50); y_('m_simsek',[simsek(52,i+20,'mavi',7) for i in range(4)],52,52)
x,y=izg(8,8); yaz('e_kum',[sm(1-np.hypot(x,y*1.15+.3*x)/3,0,.3)[...,None]*1.5*B],8,8,False)
x,y=izg(13,15); d=np.hypot(x,(y+1)*.85); A=sm(5.2-d,0,.8); C=np.clip(.42+.35*sm(-(x+y),-3,4)+sm(1.7-np.hypot(x+1.7,y+2.6),0,.7)*.6+sm(d,3.4,4.6)*sm(x+y,0,4)*.35,0,1); y_('e_damla',[np.dstack([C,C,C,A])],13,15)
# alev: yukarı kıvrılan diller (ucu yukarıda)
def alev(w,h,t,n,pal='altin',dil=3):
    X,Y=izg(w,h); f=2*np.pi*t/n; v=(h/2-Y)/h; yk=np.clip(v,0,1); S=X/w+.16*yk*np.sin(yk*6-f)+.07*np.sin(yk*13-2*f); I=np.zeros(X.shape)
    for j in range(dil): c=(j-(dil-1)/2)/max(dil-1,1); bo=.93-.42*abs(c)+.09*np.sin(f+j*2.1); en=(.27 if j==(dil-1)/2 else .19); y0=.24; u=(yk-y0)/(bo-y0); g2=np.where(yk<y0,np.sqrt(np.clip(1-((y0-yk)/(y0-.05))**2,0,1)),np.clip(1-u,0,1)**.8*(1+.5*np.clip(u,0,1))); I=np.maximum(I,np.clip(1.12-np.abs(S-c*.42*(1-.35*yk))/(en*g2+.002),0,1)*np.clip(1.25-u*.75,.25,1))
    return kes(boya(np.clip(I,0,1),pal,.8,es=(.08,.26,.5,.78)),X,Y,w,h)
y_('e_alevParca',[alev(30,40,i,4) for i in range(4)],30,40)
def topalev(w,t,n,pal='altin'):
    X,Y=izg(w,w); D=np.hypot(X,Y)/(w/2); T=np.arctan2(Y,X); f=6.283*t/n; b=D*4.2-f; dal=np.clip(.5+.32*np.sin(4*T+b*1.1+1.6*np.sin(2*T-f))+.38*np.sin(7*T-b*.9+f+t)*np.sin(3*T+1.3*t)+.5*(nz(X,Y,3+t,7)-.5),0,1); k=.42+.44*dal**1.5; I=np.clip((k-D)/k*1.35+.10*(nz(X,Y,7+t)-.5),0,1); return kes(boya(I,pal,.8,es=(.07,.24,.46,.74)),X,Y,w,w)
y_('m_alev',[topalev(54,i,6) for i in range(6)],54,54)
# kalkan: petekli kristal küre
x,y=izg(92,92); d=np.hypot(x,y); q_=np.stack([x,y],-1)/8.5; best=np.full(x.shape,9.); sec=best.copy()
for off in ((0,0),(.866,1.5)):
    cx=np.round((q_[...,0]-off[0])/1.732)*1.732+off[0]; cy=np.round((q_[...,1]-off[1])/3)*3+off[1]
    for dx in(-1.732,0,1.732):
        for dy in(-3,0,3): e=np.hypot(q_[...,0]-cx-dx,q_[...,1]-cy-dy); sec=np.where(e<best,best,np.minimum(sec,np.where(e>best+1e-6,e,9))); best=np.minimum(best,e)
cz=sm(.16-(sec-best),0,.1); ic=(d<39); yaz('e_kalkan',[((sm(2.2-np.abs(d-39),0,1.2)*1.5+ic*(cz*(.12+.75*(d/39)**2)+(d/39)**5*.55)+sm(7-np.hypot((x+17)*.8+(y+20)*.6,((y+20)*.8-(x+17)*.6)*2.6),0,3)*.5)[...,None])*B],92,92)
# motor: kademeli jet + şok elmasları
def motor(t,ic):
    w,h=30,78; X,Y=izg(w,h); v=(Y+h/2)/h; f=1.571*t; s=np.sqrt(np.clip(v*9,0,1))*(1-v)**.8; S=X+1.2*np.sin(v*9-f)*v; el=.5+.5*np.cos(v*30-f); I=np.clip(1-np.abs(S)/((4.2 if ic else 9.0)*s*(1+.12*el)+.05),0,1)*np.clip(1.25-v,0,1); return ((sm(I,.05,.3)*(1.1 if ic else .65)+sm(I,.5,.7)*(.9 if ic else .45)+el*sm(I,.2,.6)*(.5 if ic else .15))[...,None]*kenar(X,Y,w,h))*B

def motorb(t):
    w,h=34,82; X,Y=izg(w,h); v=np.clip((Y+h/2)/h,0,1); f=1.571*t; s=np.sqrt(np.clip(v*11,0,1))*(1-v)**.75; S=X+1.8*np.sin(v*8-f)*v; dil=.5+.5*np.sin(v*22-2*f+np.sign(X)*1.1); I=np.clip(1.12-np.abs(S)/(11.5*s*(.80+.22*dil)+.05),0,1)*np.clip(1.22-v*1.0,0,1); return kes(boya(I,'mavi',.9,es=(.08,.30,.52,.78)),X,Y,w,h)
y_('e_motor',[motorb(i) for i in range(4)],34,82); yaz('e_motorIc',[motor(i,1) for i in range(4)],30,78)
# mermiler: net silüetli kuyruklu yıldızlar
def ok(w,h,pal,uc=.24,kal=.27,dis=.35,t=1,n=1):
    X,Y=izg(w,h); v=(Y+h/2)/h; vv=np.clip((v-.04)/.93,0,1); s=np.where(vv<uc,np.sqrt(np.clip(1-((uc-vv)/uc)**2,0,1)),np.clip(1-(vv-uc)/(1-uc),0,1)**1.15); yir=dis*np.clip(vv-uc,0,1)*(.5+.5*np.sin(np.abs(X)/w*34+vv*9+t*6.283/max(n,1))); I=np.clip(1.08-np.abs(X)/(w*kal*s+.03)-yir,0,1)*np.clip(1.3-vv*.85,0,1); return I,X,Y
def tek(w,h,pal,**k): I,X,Y=ok(w,h,pal,**k); return kes(boya(I,pal),X,Y,w,h)
y_('m_gunes',[tek(30,60,'altin',t=i,n=3) for i in range(3)],30,60)
def gunes2(t): I,X,Y=ok(46,80,'altin',t=t,n=3); d=np.hypot(X,Y+19); T=np.arctan2(Y+19,X); tac=np.clip(1-(d-7)/(6+5*np.abs(np.cos(T*4+t*.5))**3),0,1)*(d>5)*.72; return kes(boya(np.maximum(I,tac),'altin'),X,Y,46,80)
y_('m_gunes_2',[gunes2(i) for i in range(3)],46,80)
def sacma():
    w,h=34,40; T=0
    for x0,y0 in((-9,5),(0,-3),(9,5)): X,Y=izg(w,h); hh=30; v=np.clip((Y-y0+hh/2)/hh,0,1); s=np.where(v<.22,np.sqrt(np.clip(1-((.22-v)/.22)**2,0,1)),(1-(v-.22)/.78)); T=np.maximum(T,np.clip(1.1-np.abs(X-x0*(1-.35*v))/(3.9*s+.03),0,1)*np.clip(1.25-.7*v,0,1)*(np.abs(Y-y0)<hh/2))
    return kes(boya(T,'kizil',.8),X,Y,w,h)
y_('m_sacma',[sacma()],34,40)
def yelpaze(w,h,n):
    X,Y=izg(w,h); T=np.zeros(X.shape)
    for i in range(n): c=(i-(n-1)/2); x0=c*w*.80/n; y0=abs(c)**1.5*h*.055; L=h*(.9-.05*abs(c))-y0; v=np.clip((Y+h/2-y0-2)/L,0,1); s=np.where(v<.16,np.sqrt(np.clip(1-((.16-v)/.16)**2,0,1)),(1-(v-.16)/.84)**1.0); T=np.maximum(T,np.clip(1.1-np.abs(X-x0*(1+.12*v))/(w*.44/n*1.25*s+.03),0,1)*np.clip(1.3-1.05*v,0,1))
    return kes(boya(T,'lim',.9,es=(.08,.24,.46,.78)),X,Y,w,h)
y_('m_zehir',[yelpaze(50,64,5)],50,64); y_('m_zehir_2',[yelpaze(68,80,7)],68,80)
def ayaz(w,h):
    I,X,Y=ok(w,h,'mavi',uc=.34,kal=.2,dis=.1); yy=Y+h*.13
    for a in(0,1.047,2.094): c,s=np.cos(a),np.sin(a); x2,y2=X*c+yy*s,-X*s+yy*c; I=np.maximum(I,np.clip(1.05-np.abs(x2)/(2.0*np.clip(1-np.abs(y2)/(w*.40),0,1)+.02),0,1)*.95)
    return kes(boya(I,'mavi'),X,Y,w,h)
y_('m_ayaz',[ayaz(38,56)],38,56); y_('m_mizrak',[tek(34,104,'mor',uc=.3,kal=.24,dis=.5)],34,104); y_('m_mizrak_2',[tek(48,128,'mor',uc=.3,kal=.27,dis=.5)],48,128)
# örgü ışın: kalınlığı değişen şeritler, düğümlerinde parıltı (dikeyde döşenir)
def orgu(t,ic):
    w,h=52,96; X,Y=izg(w,h); v=(Y+h/2)/h*2*np.pi; T=np.zeros(X.shape); z=np.random.default_rng(3); f0=t*6.283
    for i in range(7):
        k=z.integers(1,3); A_=w*z.uniform(.12,.30); f=z.uniform(0,6.28); fz=k*v+f+f0; xx=A_*np.sin(fz); en=(1.9+1.5*np.cos(fz))*(.62 if ic else 1.5)*z.uniform(.7,1.2); T=np.maximum(T,sm(1-np.abs(X-xx)/(en+.25),0,.4)*(.42+.38*np.cos(fz))*(1 if ic else .75))
    g3=w*(.045 if ic else .075)*(1+.25*np.sin(2*v-f0)); T=np.maximum(T,sm(1-np.abs(X)/g3,0,.45)); return ((T*1.35+gf(T,(0,5))*.45*(not ic))*np.clip((1-np.abs(X)/(w/2))*5,0,1))[...,None]*B
yaz('e_orgu',[orgu(i/6,0) for i in range(6)],52,96); yaz('e_orguIc',[orgu(i/6,1)*1.2 for i in range(6)],52,96)
# hortum: kurdele kurdele kum sarmalı
def hort(t):
    X,Y=izg(96,96); D=np.hypot(X,Y)+.01; T=np.arctan2(Y,X); u=T+np.log(D)*2.2+t*2.094; s=.5+.5*np.sin(3*u); s2=.5+.5*np.sin(5*u+1.7); I=np.clip((s*.75+s2*.35-.28)*1.2,0,1)*sm(46-D,0,14)*sm(D,2,9); c=[r(0x6A2C4A),r(0xC0703A),r(0xF0B860),r(0xFFF0C0)]; C=np.ones(I.shape+(3,))*c[0]
    for e,k in zip((.3,.55,.8),c[1:]): m=sm(I,e-.06,e+.06)[...,None]; C=C*(1-m)+k*m
    return np.dstack([C,sm(I,.06,.24)*.92])
y_('m_hortum',[hort(i/4) for i in range(4)],96,96)
x,y=izg(64,64); d=np.hypot(x,y); yaz('e_yerisik',[np.exp(-(d/17)**2)[...,None]*.9*kenar(x,y,64,64)*B],64,64)
# ==== tuzaklar: bulutlar, girdap, hortum, gayzer
def bulutt(renkler,t,n,w=130):
    """Hacimli duman topaklarından bulut; topaklar yavaşça salınır (önce patlama.py e_duman çalışmalı)"""
    d=Image.open('/opt/b3d/son/e_duman.png').convert('RGBA'); q=d.height; P=[d.crop((i*q,0,i*q+q,q)) for i in range(d.width//q)]; W=int(w*K); c=Image.new('RGBA',(W,W),(0,0,0,0)); z=np.random.default_rng(6); f=6.283*t/n
    for i in range(11): a=i*2.4; u=W*.29*np.sqrt((10.5-i)/11); b=int(W*z.uniform(.36,.50)); p=P[i%4].rotate(z.uniform(0,360)+0,resample=Image.BICUBIC).resize((b,b),Image.LANCZOS); fz=z.uniform(0,6.28); yy,xx=np.mgrid[0:b,0:b]/b-.5; o=np.array(p,dtype='f'); o[...,:3]*=np.clip(.52-.85*(xx*.6+yy*.8)-.5*np.hypot(xx,yy),.08,1)[...,None]; p=Image.fromarray(o.astype('u1')); c.alpha_composite(p,(int(W/2+u*np.cos(a)+W*.018*np.cos(f+fz)-b/2),int(W/2+u*np.sin(a)+W*.018*np.sin(f+fz)-b/2)))
    m=np.asarray(c,dtype='f')/255; L=np.clip((m[...,:3].mean(-1)-.06)/.74,0,1); X,Y=izg(w,w); C=np.stack([np.interp(L,(0,.35,.7,1),[r(x)[k] for x in renkler]) for k in range(3)],-1); return np.dstack([C,m[...,3]*.80])
y_('t_zehir',[bulutt((0x0C3A3A,0x2E8A2C,0xA6D820,0xF4FFB0),i,4) for i in range(4)],130,130); y_('t_ayaz',[bulutt((0x2A2C78,0x4A78D8,0xA8E0FF,0xFFFFFF),i,4) for i in range(4)],130,130)
y_('t_hortum',[hort(i/4) for i in range(4)],96,96)
def girdap(t):
    w=134; X,Y=izg(w,w); D=np.hypot(X,Y)+.01; T=np.arctan2(Y,X); u=T+np.log(D)*2.6+t*2.094; s=.5+.5*np.sin(3*u); s2=.5+.5*np.sin(7*u+1.2); I=np.clip(s*.7+s2*.3,0,1)*sm(D,8,40); c=[r(0x140818),r(0x4A2038),r(0xA8603A),r(0xF0C078)]; C=np.ones(I.shape+(3,))*c[0]
    for e,k in zip((.22,.52,.82),c[1:]): m=sm(I,e-.09,e+.09)[...,None]; C=C*(1-m)+k*m
    return np.dstack([C,sm(66-D,0,20)*(.95-.25*sm(D,30,66))])
y_('t_girdap',[girdap(i/4) for i in range(4)],134,134)
def catlak():
    global C0; w=68; C0=np.array([w/2,w/2]); z=np.random.default_rng(8); im=Image.new('L',(int(w*K)*2,)*2); [dalc(im,np.zeros(2),i*1.0472+z.uniform(-.3,.3),w*z.uniform(.34,.46),2.6,2,z) for i in range(6)]
    m=np.asarray(im.resize((int(w*K),)*2,Image.LANCZOS),dtype='f')/255; X,Y=izg(w,w); D=np.hypot(X,Y); return kes(boya(np.maximum(np.maximum(gf(m,.5),gf(m,2)*.8),np.clip(1.1-D/11,0,1)),'altin',1.2),X,Y,w,w)
y_('t_gayzer',[catlak()],68,68)
def sutun(t,n):
    w,h=62,176; X,Y=izg(w,h); f=6.283*t/n; v=(h/2-Y)/h; s=(.30+.55*np.clip(v,0,1)**1.5)*sm(v,.0,.07)*(1+.12*np.sin(v*19-2*f)); u=X/(w/2)+.10*np.sin(v*11-f); I=np.clip(1.15-np.abs(u)/(s+.01),0,1)*np.clip(1.35-1.0*v,0,1)+(nz(X,Y+(t/n)*0,5+t,4,1.4)-.5)*.5*np.clip(v*2,0,1); I=np.clip(I,0,1)*sm(1-v,0,.18)*sm(1.0-np.abs(u),0,.25); return kes(boya(I,'altin',.8,es=(.10,.30,.52,.80)),X,Y,w,h)
y_('te_gayzer',[sutun(i,4) for i in range(4)],62,176)
