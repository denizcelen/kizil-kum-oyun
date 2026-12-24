"""Düşman mermileri (numpy, Blender gerekmez) → /opt/b3d/son/dm_*.png + json. dmermi.py [ad…]; sonra paketle.py --ek
Kural: baş (vuran yer) net ve dolgun, tam çapada durur; kuyruk yumuşak ve zararsız görünür. Baş aşağı bakar (+y), kuyruk yukarı.
Tehlike dili: koyu ince dış çizgi + maddenin kendi parlak kenarı; türler silüetle ayrılır, renkle değil."""
import numpy as np, json, sys; from PIL import Image; from scipy.ndimage import gaussian_filter as gf, distance_transform_edt as edt
S = '/opt/b3d/son/'; K = 8  # nokta başına örnek; çıktı 2'ye iner
hx = lambda h: np.array([(h >> 16 & 255)/255, (h >> 8 & 255)/255, (h & 255)/255])
sm = lambda x, a, b: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
ISIK = np.array([-.48, -.62, .62]); ISIK = ISIK/np.linalg.norm(ISIK)  # sol üstten, oyundaki ışıkla aynı
KOYU = hx(0x1C0A24)

class Kare:
    """Saydam tuval; orijin mermi başının ortası"""
    def __init__(s, w, ust, alt): s.w, s.h, s.ust = w, ust+alt, ust; y, x = np.mgrid[0:s.h*K, 0:w*K]; s.x, s.y = (x+.5)/K-w/2, (y+.5)/K-ust; s.c = np.zeros(x.shape+(3,)); s.a = np.zeros(x.shape)
    def koy(s, renk, a):
        """renk'i a saydamlığıyla üste boyar"""
        a = np.clip(a, 0, 1)*np.clip((1-np.abs(s.x)/(s.w/2))*8, 0, 1)*np.clip((s.y+s.ust)/3, 0, 1)*np.clip((s.h-s.ust-s.y)/3, 0, 1); T = a+s.a*(1-a)
        s.c = (np.asarray(renk)*a[..., None]+s.c*(s.a*(1-a))[..., None])/np.maximum(T, 1e-5)[..., None]; s.a = T
    def son(s): im = np.dstack([s.c*s.a[..., None], s.a]); im = im.reshape(s.h*2, K//2, s.w*2, K//2, 4).mean((1, 3)); a = im[..., 3:]; return np.dstack([im[..., :3]/np.maximum(a, 1e-5), a])
def gam(v, *r): """0..1 → renk geçişi"""; q = np.linspace(0, 1, len(r)); C = np.array([hx(i) for i in r]); return np.stack([np.interp(v, q, C[:, k]) for k in range(3)], -1)
def don(n, a, eks): c, s = np.cos(a), np.sin(a); M = {'x': [[1, 0, 0], [0, c, -s], [0, s, c]], 'y': [[c, 0, s], [0, 1, 0], [-s, 0, c]], 'z': [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[eks]; return n @ np.array(M).T
def yuzlu(k, N, d):
    """Dışbükey kesme cisim (taş, kristal, diken): yüz normalleri N, uzaklıkları d → maske, yüz no, normal, yüz kenarına uzaklık"""
    N = np.where(np.abs(N) < 1e-3, 1e-3, N); on, ar = N[:, 2] > 0, N[:, 2] < 0; f = lambda i: (d[i]-N[i, 0]*k.x-N[i, 1]*k.y)/N[i, 2]
    F = np.stack([f(i) for i in np.where(on)[0]]); A = np.stack([f(i) for i in np.where(ar)[0]]); o = np.argsort(F, 0); z = np.take_along_axis(F, o[:1], 0)[0]; z2 = np.take_along_axis(F, o[1:2], 0)[0]
    m = z > A.max(0); return m, np.where(on)[0][o[0]], N[on][o[0]], z2-z
def isikla(n, puruz=.35): L = n @ ISIK; H = ISIK+[0, 0, 1]; H = H/np.linalg.norm(H); return np.clip(L, 0, 1), np.clip(n @ H, 0, 1)**(2/puruz**2)
def cizgi(k, m, en=1.15, a=.92): """başın ardına koyu dış çizgi"""; D = edt(~m)/K; k.koy(KOYU, np.maximum(sm(en*.62+.3-D, 0, .6), .55*np.exp(-(D/(en*1.5))**2))*a)
def hale(k, renk, r, a, x=0, y=0): k.koy(hx(renk), a*np.exp(-((k.x-x)**2+(k.y-y)**2)/r**2))
def dalga(k, f, t, n=5, us=1.0):
    """Kuyruk boyunca akan yumuşak gürültü (döngülü)"""
    z = np.random.default_rng(t); q = 0
    for i in range(n): b = z.uniform(.12, .55); c = z.uniform(-.8, .8); q = q+np.sin(k.y*b*us+k.x*c+f*z.integers(1, 3)+z.uniform(0, 6.28))/n**.5
    return q
def kuyruk(k, f, boy, en, t, sac=.35, uc=1.0):
    """Baştan geriye daralan, saçaklı kuyruk yoğunluğu 0..1"""
    v = np.clip(-k.y/boy, 0, 1); e = en*(1-v)**uc*(1+.18*dalga(k, f, t+1)); x = k.x+1.3*v*np.sin(k.y*.32+f)
    return np.clip(1.15-np.abs(x)/(e+.02), 0, 1)*(k.y < 2)*np.clip(1-v*(.75+sac*dalga(k, f, t)), 0, 1)*sm(-k.y, -3, 2)
def tas(t, n=22, pay=.16): z = np.random.default_rng(t); i = np.arange(n)+.5; q = 1-2*i/n; a = i*2.39996; r = np.sqrt(1-q*q); N = np.c_[r*np.cos(a), r*np.sin(a), q]+z.normal(0, .16, (n, 3)); return N/np.linalg.norm(N, axis=1)[:, None], 1-z.uniform(0, pay*2, n)
def taneler(k, f, t, n, boy, en, renk, r=(.5, 1.0), a=.95):
    """Geriye savrulan tanecikler (döngülü akar)"""
    z = np.random.default_rng(t)
    for i in range(n):
        u = (z.random()+f/6.283) % 1; x0 = z.uniform(-1, 1)*en; y = -2-u*boy; x = x0*(.55+.7*u)+1.2*np.sin(u*7+i); q = z.uniform(*r)*(1.1-.7*u); d = np.hypot(k.x-x, (k.y-y)*.62)
        k.koy(KOYU, sm(q+.55-d, 0, .5)*.6*(1-u)); k.koy(hx(renk[i % len(renk)]), sm(q-d, -.15, .25)*a*min(1, (1-u)*2.2))

def kum(f):  # yuvarlanan kumtaşı topağı, ardında dökülen kum
    k = Kare(30, 38, 12); T = kuyruk(k, f, 32, 7.0, 3, .5); k.koy(gam(T, 0x7A4030, 0xC8824A, 0xF6CC86), T*.62); taneler(k, f, 5, 11, 32, 6, (0xFFDC9A, 0xE8A860, 0xFFF0C8))
    N, d = tas(7); N = don(don(N, .5, 'y'), -f, 'x'); m, no, n, ke = yuzlu(k, N, d*7.4); cizgi(k, m); L, P = isikla(n); z = np.random.default_rng(2).uniform(-.09, .09, len(d)); g = np.clip(.20+.78*L+z[no]+.05*dalga(k, 0, 9, 7, 3)+.10*np.clip(gf(np.random.default_rng(1).normal(size=k.x.shape), 2.2)*7, -1, 1), 0, 1)
    C = gam(g, 0x6A2E2A, 0xB8683A, 0xF0B060, 0xFFEEC0); C = C+(sm(.55-ke, 0, .5)*.16*L)[..., None]; k.koy(np.clip(C, 0, 1), m*1.); R = m*sm(1.5-edt(m)/K, 0, 1.4); k.koy(hx(0xFFF2CC), R*(.25+.6*sm(-(k.x*.5+k.y*.8)/7, -.6, .8))); return k
def kor(f):  # çatlaklarından kor sızan volkan taşı, kızıl-mor alev
    k = Kare(34, 46, 12); hale(k, 0xF01848, 12, .42, 0, -3); T = kuyruk(k, f, 41, 9.4, 11, .55, .8); T = np.maximum(T, .95*np.clip(1.25-np.hypot(k.x, k.y+1)/10.2, 0, 1)); k.koy(gam(np.clip(T*1.15, 0, 1), 0x5A0A60, 0xC01050, 0xFF4030, 0xFF9A38, 0xFFE0A0), sm(T, .06, .3)*.95)
    taneler(k, f, 8, 7, 40, 8, (0xFFC060, 0xFF7040), (.4, .8)); N, d = tas(21, 18, .10); N = don(don(N, .8, 'z'), -f, 'x'); m, no, n, ke = yuzlu(k, N, d*7.6); cizgi(k, m, 1.0); L, P = isikla(n)
    C = gam(np.clip(.12+.75*L, 0, 1), 0x26101F, 0x5E2A30, 0xB0665A); k.koy(C, m*1.); kal = np.clip(.75+.75*dalga(k, f, 33, 6, 2.2)+.05*k.y, .12, 1.5); ck = np.clip(sm(kal-ke, 0, .75)+.45*np.exp(-(ke/(1.1+kal))**2), 0, 1)*m; k.koy(gam(ck, 0xC01030, 0xFF5A18, 0xFFC850, 0xFFF4C8), ck*1.0); R = m*sm(1.3-edt(m)/K, 0, 1.2); k.koy(hx(0xFF9A50), R*(.35+.5*sm(k.y, -4, 6))); return k
def zehir(f):  # titreyen parlak zehir damlası, kopan damlacıklar
    k = Kare(30, 40, 13); hale(k, 0x3CC020, 12, .34, 0, -2); s = 1+.07*np.sin(f); R0 = 7.5; v = np.clip(-k.y/(21*s), 0, 1); sal = 1.5*v*np.sin(f-k.y*.22); e = np.where(k.y > 0, np.sqrt(np.clip((R0/s**.5)**2-k.y**2/1.0, 0, None)), R0/s**.5*(1-v)**1.35*(1+.9*v)*(k.y > -21*s)); x = k.x-sal; m = np.abs(x) < e
    D = edt(m)/K; pas = []
    for i in range(3): u = ((f/6.283)+i/3) % 1; r = (2.3-.5*i)*(1-u*.65); pas.append((1.8*np.sin(i*2.4+1), -17-u*17, r, 1-u**2))
    for a, b, r, o in pas: d = np.hypot(k.x-a, (k.y-b)*.85); k.koy(KOYU*.6+hx(0x0A3A20)*.4, sm(r+1.1-d, 0, .6)*.85*o); k.koy(gam(np.clip(.9-d/r*.6-(k.x-a+k.y-b)*.08, 0, 1), 0x1E8A1A, 0x8CE018, 0xF4FFA8), sm(r-d, 0, .4)*o)
    cizgi(k, m, 1.25); q = np.clip(D/6.5, 0, 1); C = gam(np.clip(.15+.75*q**.7-.02*(x*.6+k.y*.5), 0, 1), 0x0E5A28, 0x36B01C, 0x98EC1C, 0xE4FF70); k.koy(C, m*1.)
    alt = m*sm(1.6-np.abs(D-1.3), 0, 1.5)*sm(x*.6+k.y*.8, 1.5, 6); k.koy(hx(0xEAFF90), alt*.75); k.koy(np.ones(3), .95*sm(1.9-np.hypot((x+2.6)*.9+(k.y+2.2)*.45, ((k.y+2.2)*.9-(x+2.6)*.45)*1.9), 0, .7)); k.koy(np.ones(3), .8*sm(.8-np.hypot(x+.2, k.y+4.6), 0, .5))
    for i, (a, b) in enumerate(((2.4, .6), (.9, -5.5))): b2 = b-1.5*np.sin(f+i*2); d = np.hypot(x-a, k.y-b2); k.koy(hx(0x1E7A1C), m*sm(.45-np.abs(d-(.95-.35*i)), 0, .35)*.5)
    return k
def uzun(n, r, uc, dip, bas=0):
    """Sivri uzun prizma normalleri: +y ucu uzun, −y dibi kısa"""
    a = np.arange(n)/n*6.2832+bas; N, d = [], []
    for u, s in ((uc, 1), (dip, -1)): q = np.hypot(u, r); N += [(np.cos(b)*u/q, s*r/q, np.sin(b)*u/q) for b in a]; d += [r*u/q]*n
    return np.array(N), np.array(d)
def buz(f):  # yuvarlanan dikenli dolu tanesi, kırağı izi (mavi cevhere benzemesin: toplanan şey sivri dikenli olmaz)
    k = Kare(34, 40, 14); hale(k, 0x3078FF, 13, .30, 0, -2); T = kuyruk(k, f, 34, 7.0, 17, .6, .9); k.koy(gam(T, 0x3A60D0, 0xA0D8FF, 0xFFFFFF), T*.75); taneler(k, f, 19, 9, 32, 6.5, (0xFFFFFF, 0xD0F0FF), (.35, .8))
    z = np.random.default_rng(6); n = 13; i = np.arange(n)+.5; q = 1-2*i/n; a = i*2.39996; r = np.sqrt(1-q*q); Y = don(don(np.c_[r*np.cos(a), r*np.sin(a), q]+z.normal(0, .10, (n, 3)), .4, 'y'), -f, 'x'); Y /= np.linalg.norm(Y, axis=1)[:, None]; boy = z.uniform(9.0, 12.2, n); Q = []
    for y, b, o in zip(Y, boy, range(n)):
        e = np.cross(y, [.31, .2, .93]); e /= np.linalg.norm(e); N, d = uzun(4, 2.5, b, 3, .3*o); N = N[:, :1]*e+N[:, 1:2]*y+N[:, 2:]*np.cross(e, y); Q.append((y[2], yuzlu(k, N, d)))
    N, d = tas(9, 18); Q.append((.12, yuzlu(k, don(N, -f, 'x'), d*5.9))); Q.sort(key=lambda x: x[0]); M = np.any([x[1][0] for x in Q], 0); cizgi(k, M, 1.25)
    for zz, (m, no, n_, ke) in Q: L, P = isikla(n_, .5); g = np.clip(.10+.62*L+.24*zz, 0, 1); k.koy(gam(g, 0x3C4C98, 0x7CA4E0, 0xCDE8FF, 0xFFFFFF), m*1.); k.koy(np.ones(3), m*sm(.55-ke, 0, .5)*.6)
    k.koy(hx(0xF4FCFF), M*sm(.8-edt(M)/K, 0, .8)*.55); return k
def diken(f):  # kaktüs dikeni: kemik rengi uç, koyu dip, ince hava izi
    k = Kare(18, 34, 18); v = np.clip(-k.y/30, 0, 1); T = np.clip(1.1-np.abs(k.x+.5*np.sin(k.y*.5+f)*v)/(3.0*(1-v)+.02), 0, 1)*(k.y < 0)*(1-v)*(.75+.25*np.sin(k.y*.7+f)); k.koy(gam(T, 0xC04878, 0xFFC0A0, 0xFFFFFF), T*.55)
    N, d = uzun(5, 3.5, 16, 10, .35+0*f); N = don(N, .0, 'y'); y0 = -1.5; d = d+N[:, 1]*y0; q = yuzlu(k, N, d); m, no, n, ke = q; M = m.copy(); yan = []
    for s, yy in ((-1, -7), (1, -5), (-1, -2.5)): N2, d2 = uzun(4, 1.2, 5.2, 2.5, .4); N2 = don(N2, -s*2.25, 'z'); d2 = d2+N2[:, 0]*s*2.6+N2[:, 1]*(yy+0); yan.append(yuzlu(k, N2, d2)); M |= yan[-1][0]
    cizgi(k, M, 1.2)
    for m2, no2, n2, ke2 in yan: k.koy(gam(np.clip(.3+.8*isikla(n2)[0], 0, 1), 0x3A5020, 0x9AB848, 0xF4F0B0), m2*1.)
    L, P = isikla(n, .5); u = sm(k.y, -9, 5); g = np.clip(.28+.75*L, 0, 1)[..., None]; C = gam(g[..., 0], 0x24481E, 0x5C9434, 0xC4E070)*(1-u[..., None])+gam(g[..., 0], 0xB06038, 0xF8D090, 0xFFFFF0)*u[..., None]; k.koy(C, m*1.); k.koy(hx(0xFFFFE8), m*sm(.5-ke, 0, .45)*.55); return k
def kemik(f):  # dönen lanetli kemik (oyun döndürür): çevresinde mor ruh alevi
    k = Kare(36, 18, 18); D = np.hypot(k.x, k.y); A = np.arctan2(k.y, k.x); kol = np.cos(A*2-2*(np.pi/2)+.22*(D-3))*.5+.5; T = np.clip(1.1-D/16.5, 0, 1)*kol**1.6*(.8+.2*np.sin(D*.9-f)); k.koy(gam(np.clip(T*1.6, 0, 1), 0x4A18A0, 0xA040F0, 0xF0B8FF), np.clip(T*1.5, 0, .75))
    P = [(-2.5, -9.6, 3.3), (2.6, -9.2, 3.1), (-2.5, 9.3, 3.1), (2.5, 9.7, 3.3)]; Z = np.full(k.x.shape, -9.); n = np.zeros(k.x.shape+(3,))
    def top(x, y, r, dy=0): nonlocal Z, n; q = r*r-(k.x-x)**2-(k.y-y)**2; z = np.sqrt(np.clip(q, 0, None)); u = (q > 0) & (z > Z); Z = np.where(u, z, Z); n = np.where(u[..., None], np.dstack([(k.x-x)/r, (k.y-y)/r, z/r]), n)
    for y in np.linspace(-8.5, 8.5, 90): top(.35*np.sin(y*.25), y, 2.0+.9*(abs(y)/8.5)**2.5)
    for p in P: top(*p)
    n = np.stack([gf(n[..., i], 2.5) for i in range(3)], -1); n /= np.maximum(np.linalg.norm(n, axis=-1), 1e-4)[..., None]; m = Z > -9; cizgi(k, m, 1.25); L, Pp = isikla(n, .5); g = np.clip(.22+.8*L+.04*dalga(k, 0, 4, 6, 3), 0, 1); k.koy(gam(g, 0x7A4A62, 0xD8AC80, 0xFFF0CC, 0xFFFFFF), m*1.); k.koy(np.ones(3), m*Pp*.5)
    for y, s in ((-3.2, 1), (1.0, -1), (4.4, 1)): k.koy(hx(0x6A3050), m*sm(.42-np.abs(k.y-y-.35*k.x*s-.3*np.sin(k.x*3)), 0, .3)*sm(k.x*s, -1.6, -.2)*.75)
    R = m*sm(1.0-edt(m)/K, 0, .9); k.koy(hx(0xE8B0FF), R*.45); return k
def simsek(f):  # çatırdayan yıldırım topu
    k = Kare(38, 34, 19); i = int(round(f/6.2832*6)); z = np.random.default_rng(50+i); hale(k, 0x7A28F0, 14, .5, 0, -2); I = np.zeros(k.x.shape)
    def dal(x, y, a, boy, r):
        nonlocal I; n = max(int(boy/2.6), 2)
        for j in range(n):
            b = a+z.uniform(-.8, .8); x2, y2 = x+np.cos(b)*boy/n, y+np.sin(b)*boy/n; t = np.clip(((k.x-x)*(x2-x)+(k.y-y)*(y2-y))/((x2-x)**2+(y2-y)**2), 0, 1); d = np.hypot(k.x-x-t*(x2-x), k.y-y-t*(y2-y)); w = r*(1-.65*j/n); I = np.maximum(I, np.clip(1.15-d/(w*1.9), 0, 1)); x, y = x2, y2
            if r > .5 and z.random() < .35: dal(x, y, b+z.choice([-1, 1])*.9, boy*.35, r*.6)
    for j in range(5): a = j*1.2566+z.uniform(-.4, .4); dal(np.cos(a)*5, np.sin(a)*5, a, z.uniform(6, 10), .55)
    for s in (-1, 1): dal(s*2.6, -5, -1.57+s*.05, 21-3*s, .62)
    T = kuyruk(k, f, 29, 6.2, 41, .6); k.koy(gam(T, 0x4A14C0, 0xA050FF, 0xF0D0FF), T*.75)
    G = np.clip(gf(I, 9)*2.0, 0, 1); k.koy(hx(0x8A30FF), G*.7); k.koy(gam(I, 0x7A28F0, 0xC878FF, 0xFFF4FF), sm(I, .1, .7)); D = np.hypot(k.x, k.y); A = np.arctan2(k.y, k.x); R = 7.2+.45*np.sin(A*5+f)+.35*np.sin(A*8-f*2); m = D < R; cizgi(k, m, .9, .75); q = np.clip(D/R, 0, 1); pl = .5+.5*np.sin(A*3+D*.9-f+1.6*np.sin(A*2+f)); C = gam(np.clip(1.12-q**1.7*.85+.22*(pl-.5), 0, 1), 0x5A14D8, 0xA83CFF, 0xEAA8FF, 0xFFFFFF); k.koy(C, m*1.); k.koy(hx(0xF6D8FF), m*sm(1.3-edt(m)/K, 0, 1.1)*.75); return k
def sargi(f):  # çözülen mumya sargısı: içinden lanet ışığı sızan yumak, dalgalanan şeritler
    k = Kare(34, 46, 12); hale(k, 0xA030E0, 12, .38, 0, -2); M = np.zeros(k.x.shape, bool); S_ = []
    for j, (x0, boy, en, fz) in enumerate(((-3.2, 33, 1.9, 0), (3.4, 28, 1.7, 2.2), (.2, 41, 2.1, 4.1))): v = np.clip(-k.y/boy, 0, 1); a = k.y*.26+f+fz; x = x0*(1-.5*v)+(1+3.4*v)*np.sin(a)*sm(v, 0, .25); kiv = np.cos(a); e = en*(.55+.45*np.abs(np.cos(a*.5+1)))*(1-.45*v); d = np.abs(k.x-x); yr = -boy+2.2*np.sin(k.x*2.4); m = (d < e) & (k.y < 0) & (k.y > yr); S_.append((m, kiv, k.x-x, e, v)); M |= m
    cizgi(k, M, .9, .8)
    for m, kiv, d, e, v in S_: g = np.clip(.58+.36*kiv-.12*d/e, 0, 1); k.koy(gam(g, 0x7A4A4A, 0xCFA070, 0xFFF0C8), m*(1-.35*v)); k.koy(hx(0x7A4A40), m*sm(.3-np.abs(np.abs(d)-e*.62), 0, .25)*.35)
    D = np.hypot(k.x, k.y); R = 7.6; m = D < R; cizgi(k, m, 1.2); z = np.sqrt(np.clip(R*R-D*D, 0, None)); n = np.dstack([k.x/R, k.y/R, z/R]); L, P = isikla(n, .7); C = np.zeros(k.x.shape+(3,))+hx(0xD040FF); C = gam(np.clip(1.1-D/R*.7, 0, 1), 0x7010B0, 0xE050FF, 0xFFE0FF); k.koy(C, m*1.)
    for j, (a, o) in enumerate(((.5, -4.4), (-.35, -1.0), (.75, 2.2), (-.6, 4.9), (1.35, .4))):
        q = -np.sin(a)*k.x+np.cos(a)*k.y-o+.10*(np.cos(a)*k.x+np.sin(a)*k.y)**2*(.35 if j % 2 else -.35); w = 1.75; b = m & (np.abs(q) < w); go = m & (np.abs(q-.5) < w+.5); k.koy(KOYU, go*.45); g = np.clip(.24+.74*L-.10*q/w+.05*np.sin((k.x*np.cos(a)+k.y*np.sin(a))*5), 0, 1); k.koy(gam(g, 0x7A4650, 0xD0A070, 0xFFEFC4, 0xFFFFF4), b*1.); k.koy(hx(0x8A5A48), b*sm(.28-np.abs(np.abs(q)-w+.5), 0, .25)*.5)
    k.koy(hx(0xF4C8FF), m*sm(1.0-edt(m)/K, 0, .9)*.45); return k
AD = {'kum': (kum, 8), 'diken': (diken, 3), 'zehir': (zehir, 6), 'kor': (kor, 8), 'buz': (buz, 8), 'kemik': (kemik, 4), 'simsek': (simsek, 6), 'sargi': (sargi, 6)}
if __name__ == '__main__':
    for ad in sys.argv[1:] or AD:
        fn, n = AD[ad]; L = [fn(6.2832*i/n) for i in range(n)]; k = L[0]; im = np.concatenate([(np.clip(x.son(), 0, 1)*255+.5).astype('u1') for x in L], 1); Image.fromarray(im).save(f'{S}dm_{ad}.png'); json.dump(dict(kare=n, w=k.w*2, h=k.h*2, pt=[k.w, k.h], capa=round(1-k.ust/k.h, 3)), open(f'{S}dm_{ad}.json', 'w')); print(ad, n, k.w, k.h)
