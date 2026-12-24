"""Düşmanlar 1: tilki, çıngırak, akbaba, sırtlan, kirpi, kaktüs, varan, tatu, kobra, devekuşu, yarasa, vatoz"""
from kit import *
from mathutils import Matrix, Euler
from scipy.interpolate import CubicSpline
A = np.array; TAU = 2*math.pi; sin, cos = math.sin, math.cos
def S(f, faz=0): return sin(TAU*f-faz)
def C(h): return A(hx(h))

# ---- yardımcılar ----
class grup:
    """İçinde kurulan parçaları birlikte döndürür/taşır/ölçekler (doku nesneyle gider, kaymaz)"""
    def __init__(s, don=(0, 0, 0), yer=(0, 0, 0), mer=(0, 0, 0), olc=1): s.M = Matrix.Translation(Vector(mer)+Vector(yer)) @ Euler(don).to_matrix().to_4x4() @ Matrix.Scale(olc, 4) @ Matrix.Translation(-Vector(mer))
    def __enter__(s): s.o = set(o.name for o in D.objects); return s
    def yeni(s): return [o for o in D.objects if o.name not in s.o and o.type not in ('LIGHT', 'CAMERA')]
    def __exit__(s, *a):
        for o in s.yeni(): o.matrix_basis = s.M @ o.matrix_basis
class cirp(grup):
    """Kanat çırpma: x0'dan dışa doğru artan bükülme. Tüyler katı döner, kalan ağlar bükülür"""
    def __init__(s, f, x0=.3, z0=.3, a=.45, b=.35, gec=.9, dur=0): s.x0, s.z0 = x0, z0; s.X = np.linspace(0, 5, 400); s.F = dur+a*S(f)+b*s.X*S(f, gec); d = s.X[1]; s.cx = np.cumsum(np.cos(s.F))*d; s.cz = np.cumsum(np.sin(s.F))*d
    def __exit__(s, *a):
        for o in s.yeni():
            M = np.array(o.matrix_basis); me = o.data; v = np.zeros(len(me.vertices)*3); me.vertices.foreach_get('co', v); v = v.reshape(-1, 3)@M[:3, :3].T+M[:3, 3]
            if o.name.startswith('yaprak'):
                k = v[:9].mean(0); i = 1 if k[0] > 0 else -1; d = max(abs(k[0])-s.x0, 0); fi = np.interp(d, s.X, s.F); y = (i*(s.x0+np.interp(d, s.X, s.cx)-(k[2]-s.z0)*sin(fi)), k[1], s.z0+np.interp(d, s.X, s.cz)+(k[2]-s.z0)*cos(fi)) if abs(k[0]) > s.x0 else k
                o.matrix_basis = Matrix.Translation(Vector(y)) @ Euler((0, -i*fi, 0)).to_matrix().to_4x4() @ Matrix.Translation(-Vector(k)) @ o.matrix_basis
            else:
                i = np.sign(v[:, 0]); d = np.maximum(np.abs(v[:, 0])-s.x0, 0); fi = np.interp(d, s.X, s.F); ic = d <= 0; h = v[:, 2]-s.z0; w = v.copy(); w[:, 0] = i*(s.x0+np.interp(d, s.X, s.cx)-h*np.sin(fi)); w[:, 2] = s.z0+np.interp(d, s.X, s.cz)+h*np.cos(fi); w[ic] = v[ic]
                me.vertices.foreach_set('co', w.ravel()); me.update(); o.matrix_basis = Matrix.Identity(4)
_on = {}
def govde(ad, kurucu, m, sinir, n=110, sus=None):
    """Marching cubes gövdeyi bir kez hesapla, sonraki karelerde yeniden kullan"""
    if ad not in _on:
        g = kurucu(Govde()); g.kur(ad, m, sinir, n, sus); me = g.o.data; _on[ad] = (g.v, [tuple(p.vertices) for p in me.polygons], g.renkler); return g.o
    v, t, c = _on[ad]; return ag(ad, v, t, m, renk=c)
class tup:
    """Eğri boyunca boru; r: yarıçap dizisi, renk: (t, açı) → renk; kab: boyuna oluk sayısı; açı π/2 = üst"""
    def __init__(s, n, r, m, renk, nu=28, nv=150, yas=1, ust=(0, 0, 1), kab=0, kabd=.1):
        n = A(n, float); s.t = t = np.linspace(0, 1, nv); s.c = c = CubicSpline(np.linspace(0, 1, len(n)), n)(t)
        d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; s.d = d; r = np.interp(t, np.linspace(0, 1, len(r)), r); s.r = r; u = A(ust, float); U = []
        for j in range(nv): u = u-(u@d[j])*d[j]; u /= np.linalg.norm(u); U.append(u)
        s.u = U = A(U); s.x = X = np.cross(d, U); w = np.arange(nu)/nu*TAU; q = r[:, None]*(1+(kabd*np.cos(kab*w) if kab else 0*w)); v = c[:, None]+X[:, None]*(q*np.cos(w))[..., None]+U[:, None]*(q*np.sin(w)*yas)[..., None]
        R = np.zeros((nv, nu, 3)); W, TT = np.meshgrid(w, t); R[:] = renk(TT, W) if callable(renk) else C(renk); f = [(j*nu+i, j*nu+(i+1) % nu, (j+1)*nu+(i+1) % nu, (j+1)*nu+i) for j in range(nv-1) for i in range(nu)]+[tuple(range(nu))[::-1], tuple(range((nv-1)*nu, nv*nu))]
        s.o = ag('tup', v.reshape(-1, 3), f, m, renk=R.reshape(-1, 3))
    def al(s, t): j = int(round(t*(len(s.t)-1))); return s.c[j], s.d[j], s.u[j], s.x[j], s.r[j]
def kar(a, b, k): k = np.clip(k, 0, 1)[..., None]; return a*(1-k)+b*k
def tuykanat(i, m, katlar, a0=-1.1, a1=.85, kok=(.38, .15, .42), yay=(.72, .42, .25), kol=None, nur_=None, tohum=1, dag=0, kalk=.18):
    """katlar: (adet, boy, en, malzeme, tırtık) dizisi; tüyler kola dizilir"""
    q = np.random.default_rng(tohum)
    for kt, (n, L0, w, mm, tr) in enumerate(katlar):
        for j in range(n):
            t = j/(n-1); a = a0+(a1-a0)*t; e = min(t*1.35, 1); k = (i*(kok[0]+yay[0]*e), kok[1]+yay[1]*e+.05*kt, kok[2]+.075*kt+yay[2]*e); L = L0*(.7+.36*sin(t*2.3))*(1+dag*q.uniform(-1, .5)); d = A((i*cos(a), sin(a), kalk+.1*t+q.normal(0, .03)))
            yaprak(k, d, (0, -.2, 1), L, w, mm, .25, .1, 1.1, .5, .03, .35, tirtik=tr, nu=8, nv=14)
            if kt == 0 and nur_: yaprak(A(k)+d*L*.52+A((0, -.02, .045)), d, (0, -.2, 1), L*.36, .03, nur_, .2, .05, 1, .4, .02, 0, nu=8, nv=8)
    if kol: x, y, z = kok; boynuz([(i*(x-.12), y-.1, z+.1), (i*(x+yay[0]*.5), y+yay[1]*.6, z+.24+yay[2]*.4), (i*(x+yay[0]), y+yay[1]*1.05, z+.28+yay[2]), (i*(x+yay[0]*1.3), y+yay[1]*2, z+.36+yay[2])], .14, kol, halka=9, uc=(0xD08A38, 0xFFF0C0))
def zarkanat(i, omuz, bilek, uclar, kalca, zar, kemik, ic, kenar, r=.07, dal=.3, tohum=1, delik=2, sark=.12):
    """Yarasa kanadı: parmak kemikleri arasında kenarı yırtık zar"""
    q = np.random.default_rng(tohum); X = lambda p: A((i*p[0], p[1], p[2]), float); K, W, H = X(omuz), X(bilek), X(kalca); s = np.linspace(0, 1, 26); P = []
    for T in uclar: T = X(T); m = (W+T)/2+A((i*.06, .12, .10)); P.append(((1-s)**2)[:, None]*W+(2*s*(1-s))[:, None]*m+(s*s)[:, None]*T)
    for p in P: boynuz(p[::5], r*.62, kemik, uc=(0xC9A77A, 0xFFF4DC), kenar=8)
    boynuz([K, (K+W)/2+A((0, .05, .1)), W, W+(W-K)*.12], r*1.5, kemik, uc=(0xB08A60, 0xFFF4DC), halka=6); boynuz([W, W+A((i*.05, -.22, .12)), W+A((i*-.03, -.36, .06))], r*.9, kemik, uc=(0xB08A60, 0xFFFFFF)); P.append(K+(H-K)*s[:, None]); v, f, c = [], [], []; nt = 27; t = np.linspace(0, 1, nt)
    for j in range(len(P)-1):
        kes = dal*np.sin(np.pi*t)**.75
        for _ in range(3): kes += np.maximum(0, 1-np.abs(t-q.uniform(.12, .88))/.07)*q.uniform(.08, .26)
        b = len(v); D_ = [(q.uniform(.45, .75), q.uniform(.25, .75), q.uniform(.05, .1), q.uniform(.07, .14)) for _ in range(delik if j % 2 == 0 else 0)]
        for a in range(len(s)):
            for e in range(nt): z = s[a]*(1-kes[e]*s[a]); p = [A([np.interp(z, s, P[jj][:, x]) for x in range(3)]) for jj in (j, j+1)]; v.append(p[0]*(1-t[e])+p[1]*t[e]+A((0, 0, -sark*sin(math.pi*t[e])*z))); c.append(kar(C(ic), C(kenar), A(s[a]**3*.95+.28*(abs(sin(t[e]*3*math.pi+s[a]*2)) < .16)*s[a])))
        for a in range(len(s)-1):
            for e in range(nt-1):
                if any(((s[a]-x)/ry)**2+((t[e]-y)/rt)**2 < 1 for x, y, ry, rt in D_): continue
                g = b+a*nt+e; f.append((g, g+1, g+nt+1, g+nt))
    ag('zar', v, f, zar, renk=A(c))
def kaya(k, r, m, tohum=3, n=16):
    q = np.random.default_rng(tohum); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=1, location=k); o = bpy.context.object; N = q.normal(size=(n, 3)); N /= np.linalg.norm(N, axis=1)[:, None]; h = q.uniform(.72, .95, n)
    v = A([x.co[:] for x in o.data.vertices]); e = v@N.T; l = np.where(e > .1, h/np.maximum(e, .1), 9).min(1); o.data.vertices.foreach_set('co', (v*np.minimum(l, 1.05)[:, None]*r).ravel()); o.data.update(); o.data.materials.append(m); return o
def halka(k, yon, R, r, m, boy=(1, 1, 1)):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=40, location=k); o = bpy.context.object; o.rotation_euler = Vector(yon).to_track_quat('Z', 'Y').to_euler(); o.scale = boy; o.data.materials.append(m); bpy.ops.object.shade_smooth(); return o
def pence(k, yon, m, n=3, boy=.24, r=.045, ac=.16, uc=(0xCDB88A, 0xFFFFFF)):
    y = A(yon, float); y /= np.linalg.norm(y); x = np.cross(y, (0, 0, 1)); x /= np.linalg.norm(x); k = A(k, float)
    for j in range(n): e = (j-(n-1)/2)*ac; boynuz([k+x*e, k+x*e*1.35+y*boy*.55+A((0, 0, .05)), k+x*e*1.5+y*boy+A((0, 0, -.06))], r, m, uc=uc, kenar=8)
TEN = lambda ad, **k: mat(ad, 'nokta', puruz=.48, kat=.25, kabart=('gurultu', 18, .6), **k)
AYAR = {}

# ---- 1 Fennek · göz: iri badem, altın sürmeli ----
def d_tilki(f):
    m = malzeme(); K = 0xC8581A; tr = zirh('tr', 0xF07818, .7, .26, 0xFFE0A0, None, 3, .7); ob = zirh('ob2', 0x3A2C54, .5, .22, 0xE0C8F0, None, 2.6, 1); mv = nur('kr', 0xFF5A00, 1); al = m['altin']
    with grup(yer=(0, 0, .09*S(f, 2.4))):
        govde('tilki', lambda g: [g.elips((0, .35, .2), (.46, .75, .42), K, .2).elips((0, 1.0, .1), (.3, .45, .28), K, .2).boru((0, -.1, .5), (0, -.5, .8), .33, .24, K, .16)]+[g.boru((i*.32, .1, .0), (i*.45, -.45, -.3), .17, .1, K, .1).elips((i*.45, -.62, -.34), (.13, .18, .1), 0x2A1C32, .06) for i in (-1, 1)] and g, TEN('deri'), ((-1, -1.2, -.8), (1, 2.1, 1.5)))
        with grup(olc=1.45, mer=(0, -.2, .9), yer=(0, -.12, -.12), don=(.07*S(f, 1), 0, 0)):
            yaprak((0, -.35, 1.2), (0, -1, -.42), (0, -.3, 1), 1.08, .32, tr, .55, .05, .8, .3, .05, .35); yaprak((0, -.3, 1.27), (0, -1, -.4), (0, -.3, 1), .9, .12, al, .5, .02, 1, .3, .05, .5); kure((0, -1.32, .78), .07, m['obsd'], (1.2, 1, .8))
            for i in (-1, 1):
                yaprak((i*.1, -.42, 1.02), (i*.18, -1, -.42), (i*1, -.2, .35), .85, .24, ob, .4, .02, .9, .3, .045, .1); d = (i*(.72+.05*S(f, 1.5)), .5, 1); yaprak((i*.17, -.36, 1.2), d, (i*.3, -1, .3), 1.36, .37, ob, -.5, -.1, .85, .36, .05, 0); yaprak((i*.185, -.41, 1.23), d, (i*.3, -1, .3), 1.14, .24, tr, -.4, -.1, .85, .36, .03, 0); yaprak((i*.2, -.45, 1.3), d, (i*.3, -1, .3), .8, .05, mv, -.3, -.1, .9, .4, .02, 0)
                goz((i*.25, -.7, 1.07), (i*.5, -1, .5), .115, 0xFFB010, 0xE0A040, 1.1, 'dikey', .4, (1.4, .95), .9); yaprak((i*.09, -.62, 1.22), (i*1, .4, .3), (0, -.7, 1), .5, .06, al, .5, -.1, 1, .3, .04, .2); yaprak((i*.36, -.62, 1.04), (i*1, .25, -.25), (i*.4, -1, .5), .38, .045, al, .5, .15, 1, .2, .03, .2); yaprak((i*.24, -.8, .97), (i*.25, -.6, -.8), (i*.5, -1, .4), .32, .045, al, .5, .1, 1, .2, .03, .2)
        for i in (-1, 1):
            with cirp(f, .35, .42, .5, .45): tuykanat(i, m, ((8, 1.45, .2, ob, 0), (7, 1.0, .18, tr, 0), (5, .6, .16, al, 0)), -1.05, .95, kol=al, nur_=mv)
            for j in range(3): boynuz([(i*(.38+.07*j), -.72, -.34), (i*(.37+.08*j), -.94, -.42)], .035, m['dis'])
        for j in range(5): yaprak((0, .0+j*.28, .72-.07*j), (0, .8, .75), (0, -1, .8), .42, .15, al if j % 2 else tr, .4, -.15, .8, .3, .04, .4)
        for j in range(7): a = (j-3)*.2; yaprak((0, 1.2, .15), (sin(a)+.12*S(f, 2), 1, .35+.2*cos(a)), (0, -.4, 1), 1.15-.07*abs(j-3), .17, tr if j % 2 else ob, .4, -.12, .9, .55, .04, .3)
AYAR['d_tilki'] = dict(genis=5.4, kaydir=(0, .75), isik=((1, .5, .16), (.5, .6, 1)))

# ---- 2 Çıngıraklı yılan · göz: dar yarık, elmas bebek ----
def d_cingirak(f):
    m = malzeme(); t = np.linspace(0, 1, 60); am = 1.2*np.sin(np.clip(t*1.12, 0, 1)*math.pi)**.6; x = am*np.sin(TAU*1.2*t-TAU*f+.6)*(1-np.clip((t-.86)/.14, 0, 1)**2); n = np.c_[x, -1.3+2.5*t, .42-.55*np.sin(t*math.pi)+.75*np.clip((t-.72)/.28, 0, 1)**1.6]; y0, y1, y2, y3 = C(0xF6C24C), C(0x5A2A10), C(0xFFE9A8), C(0xD8861C)
    def rk(T, W): u = (T*10) % 1; e = np.abs(u-.5)*2; w = np.abs((W-math.pi/2+math.pi) % TAU-math.pi)/1.15; k = e+w; c = np.where((k < .95)[..., None], y1, y0); c = np.where(((k >= .95) & (k < 1.18))[..., None], y2, c); return np.where((k < .4)[..., None], y3, c)
    pul = mat('pl', 'nokta', metal=.25, puruz=.3, kat=.6, kabart=('pul', 15, 1)); g = tup(n, [.24, .3, .4, .45, .46, .42, .36, .28, .2, .15], pul, rk, nv=220, yas=.86); al = zirh('sari', 0xF4B434, .85, .25, 0xFFF6D0)
    for j in range(17): p, d, u, _, r = g.al(.08+.77*j/16); yaprak(p+u*r*.72, d*.9+u*.6, u-d*.4, .4+.16*sin(j/16*math.pi), .17, al, .5, -.1, .9, .35, .05, .4, nu=8, nv=10)
    p = g.al(1)[0]; s = .035*sin(TAU*f*2); q = p.copy(); isil = nur('cin', 0xFFC828, 1.1); T = A((s*3, .35, 1.0)); T /= np.linalg.norm(T)  # çıngırak
    for j in range(6): R = .36-.034*j; o = kure(q, R, m['kemik'] if j % 2 == 0 else isil, (1, 1, .52) if j % 2 == 0 else (.86, .86, .5)); o.rotation_euler = Vector(T).to_track_quat('Z', 'Y').to_euler(); q = q+T*R*.66+A((s, 0, 0))
    boynuz([q-T*.05, q+T*.4], .13, m['dis'], uc=(0xFFC828, 0xFFFFFF))
    p = g.al(0)[0]
    with grup(don=(0, 0, .12*S(f, 1.2)), olc=1.65, yer=p+A((0, .12, .03))):
        yaprak((0, .1, .05), (0, -1, -.3), (0, -.3, 1), 1.02, .42, al, .45, .12, .62, .34, .05, .35); yaprak((0, .05, .15), (0, -1, -.28), (0, -.3, 1), .8, .12, m['kemik'], .5, .12, .8, .4, .04, .5); kure((0, -.4, -.18), .2, mat('agiz', 0xB02018, puruz=.35, kat=.6, isima=.25), (1, 1.5, .4)); yaprak((0, -.05, -.2), (0, -1, -.95), (0, -1, 1), .8, .3, m['bronz'], -.3, .1, .7, .35, .05, .1)
        for i in (-1, 1): goz((i*.26, -.42, .1), (i*.4, -1, .8), .125, 0xFFE040, 0xB07A24, .55, 'elmas', .5, (1.5, .9), .4); yaprak((i*.1, -.3, .2), (i*.9, -.25, .2), (0, -.4, 1), .5, .1, m['bronz'], .5, -.05, 1, .3, .05, .5); boynuz([(i*.2, -.1, .16), (i*.34, .02, .42), (i*.42, .0, .76)], .1, m['boynuz'], halka=6); boynuz([(i*.16, -.72, -.1), (i*.18, -.84, -.3), (i*.15, -.8, -.54)], .055, m['dis'], uc=(0xE8D8A8, 0xFFFFFF)); boynuz([(0, -.6, -.4), (i*.03, -.95, -.6), (i*.14, -1.15+.05*S(f*2), -.66)], .03, mat('dil', 0xFF3A50, puruz=.3, isima=.5) if not D.materials.get('dil') else D.materials['dil'])
AYAR['d_cingirak'] = dict(genis=6.3, kaydir=(0, .24), isik=((1, .7, .3), (.5, .6, 1)))

# ---- 3 Akbaba · göz: küçük yuvarlak, kapaksıza yakın, kızıl ten halkalı ----
def d_akbaba(f):
    m = malzeme(); bo = zirh('bordo', 0xB81840, .45, .3, 0xFF9AA8, None, 3, .7); bk = zirh('bordok', 0x64122E, .4, .3, 0xE06A80, None, 3, .7); K = 0x7A1830; tn = mat('kten', 0xC83A3A, puruz=.45, kat=.3); ke = m['kemik']
    with grup(yer=(0, 0, .12*S(f, 2.4))):
        govde('akbaba', lambda g: [g.elips((0, .45, .15), (.5, .8, .42), K, .2)]+[g.boru((i*.28, .2, -.05), (i*.3, -.2, -.42), .19, .1, K, .1).boru((i*.3, -.2, -.42), (i*.22, -.42, -.62), .08, .07, 0xD8B070, .05) for i in (-1, 1)] and g, TEN('deri'), ((-1, -1.3, -.9), (1, 1.5, 1.2)), 90)
        for i in (-1, 1):
            with cirp(f, .35, .4, .5, .4): tuykanat(i, m, ((9, 1.5, .21, bk, 5), (7, 1.12, .21, bo, 4), (6, .62, .18, ke, 0)), -1.2, .68, yay=(.92, .3, .2), kol=ke, tohum=5+i, dag=.22)
        for j in range(13): a = (j/12-.5)*4.6; yaprak((.22*sin(a), -.3+.05*cos(a), .5+.2*cos(a)), (sin(a)*1.1, .28, cos(a)*.9+.15), (sin(a)*.2, -1, .4), .6, .15, ke, .35, .12, 1, .45, .03, .3, tirtik=3, nu=8, nv=12)
        with grup(olc=1.35, mer=(0, -.5, .7), yer=(0, .08, .05), don=(.06*S(f, 1.4), 0, 0)):
            govde('akbas', lambda g: g.boru((0, -.15, .45), (0, -.62, .7), .22, .17, 0xC8605A, .12).elips((0, -.8, .78), (.25, .3, .22), 0xE08070, .1), TEN('deri2'), ((-.5, -1.3, 0), (.5, .2, 1.2)), 70)
            for i in (-1, 1): k = A((i*.215, -.9, .88)); y = (i*.7, -1, .65); goz(k, y, .08, 0xFFF0A0, 0xB02A30, 2.0, 'nokta', .1, (1, 1), 2.0); halka(k, y, .135, .035, tn); halka(k-A(y)*.02, y, .185, .025, tn)
            yaprak((0, -.9, 1.0), (0, -1, -.34), (0, -.3, 1), .78, .17, ke, .8, .35, .7, .3, .06, .35); boynuz([(0, -1.3, .82), (0, -1.66, .66), (0, -1.8, .4), (0, -1.72, .2)], .16, m['dis'], uc=(0xF0DDB0, 0xFFF8E0)); yaprak((0, -.95, .66), (0, -1, -.55), (0, -.4, -1), .55, .12, m['bronz'], .6, 0, .8, .35, .05, 0)
            for j in range(3): yaprak((0, -.72+.14*j, 1.02-.03*j), (0, .7, .8), (0, -1, .6), .4, .08, m['altin'] if j == 1 else bo, .4, -.2, 1, .4, .03, .3)
        for j in range(7): a = (j-3)*.17; yaprak((0, 1.05, .2), (sin(a), 1, .12), (0, -.3, 1), .95-.06*abs(j-3), .16, bk if j % 2 else bo, .3, .1, .9, .6, .03, .35, tirtik=4)
        kaya((0, -.62, -1.0), .46, zirh('tas', 0x9A8270, .1, .6, 0xFFE8C8, 0xFF5A00, 1.7, .1)).rotation_euler = (.3, .2, .12*S(f))
        for i in (-1, 1):
            for j in range(3): e = (j-1)*.24+i*.26; boynuz([(i*.24+e*.3, -.5, -.6), (e, -.95, -.68), (e*1.1, -1.16, -.95), (e*.95, -1.06, -1.18)], .07, m['dis'], uc=(0xE0B060, 0xFFFFFF))
AYAR['d_akbaba'] = dict(genis=6.5, kaydir=(0, .1), isik=((1, .4, .35), (.5, .6, 1)))

# ---- 5 Kirpi · göz: kemik oyuğunda kor ----
def d_kirpi(f):
    m = malzeme(); q = np.random.default_rng(4); K = 0x4A4458; sr = zirh('srk', 0xF4A828, .9, .25, 0xFFF2C0); mo = zirh('kmor', 0x383444, .5, .22, 0xE0C8FF, None, 3, 1); nf = .5+.5*S(f); ke = m['kemik']
    govde('kirpi', lambda g: g.elips((0, .4, .15), (.85, 1.05, .6), K).elips((0, -.55, .1), (.5, .5, .38), K, .25), TEN('deri'), ((-1.2, -1.3, -.8), (1.2, 1.7, 1)), 90)
    for i in (-1, 1):
        for y, fz in ((-.35, 0), (.95, 2)):
            with grup(don=(.32*S(f, fz+i*1.57), 0, 0), mer=(i*.6, y, 0)): tup([(i*.55, y, .05), (i*1.0, y-.2, -.1), (i*1.14, y-.6, -.3)], [.28, .22, .19], TEN('bc'), K, nv=30); kure((i*1.15, y-.7, -.33), .22, mo, (1, 1.25, .7)); pence((i*1.15, y-.85, -.36), (0, -1, -.25), m['dis'], 3, .34, .065, .15)
        for j in range(3): yaprak((i*(.42+.12*j), -.18+.42*j, .52), (i*1, -.35+.2*j, -.5), (i*.7, -.3, 1), .82, .44, mo if j != 1 else sr, .4, .35, .9, .4, .06, .25)
    with grup(olc=1.25, mer=(0, -.4, .4), yer=(0, .03, .05), don=(.06*S(f, 1), 0, 0)):
        yaprak((0, -.35, .62), (0, -1, -.55), (0, -.5, 1), 1.12, .34, ke, .6, .08, .75, .35, .06, .4)
        for i in (-1, 1):
            yaprak((i*.12, -.45, .5), (i*.35, -1, -.6), (i*1, -.3, .5), .85, .26, ke, .45, .05, .8, .35, .05, .1); yaprak((i*.03, -.72, .64), (i*1, .1, .32), (0, -.8, 1), .62, .13, sr, .5, -.1, 1, .3, .05, .4); yanan_goz((i*.28, -.87, .43), (i*.45, -1, .55), .13, 0xFF7A10, (1.1, .95), .45, ke)
            boynuz([(i*.24, -1.0, .08), (i*.5, -1.35, -.05), (i*.55, -1.62, .3), (i*.42, -1.7, .62)], .1, m['boynuz'], halka=5); boynuz([(i*.42, -.5, .42), (i*.82, -.8, .52), (i*.98, -1.2, .8)], .11, m['boynuz'], halka=7)
        diken([(i*.05*j, -1.32+.07*j, .06) for i in (-1, 1) for j in (1, 2, 3)], [(0, -.15, -1)]*6, [.2]*6, [.03]*6, m['dis'], (0xCDB88A, 0xFFFFFF))
    P, Y, L = [], [], []
    for s in range(5):
        for j in range(13-s): a = (j/(12-s)-.5)*(2.6+.25*nf); P.append((sin(a)*.72, -.05+s*.28+.1*abs(sin(a)), .32+.42*cos(a))); Y.append((sin(a)*1.15+q.normal(0, .04), .55+.15*s-.12*nf, .35+cos(a)*(1.0-.09*s))); L.append((1.1+.12*s)*q.uniform(.85, 1.1)*(1-.18*abs(sin(a)))*(.95+.08*nf))
    diken(P, Y, L, [.09]*len(P), mat('dik', 'nokta', puruz=.16, kat=1), (0x1C1826, 0x5A5068), 7); T = A(P)+A(Y)/np.linalg.norm(A(Y), axis=1)[:, None]*A(L)[:, None]*.6; diken(T, Y, A(L)*.42, [.058]*len(P), nur('uc', 0xFFA810, .9), (0, 0), 6)
AYAR['d_kirpi'] = dict(genis=5.2, kaydir=(0, .75), isik=((1, .65, .2), (.5, .6, 1)))

# ---- 6 Kaktüs · göz: maskede dikey elmas oyuk, içinde ışık ----
def pem2(k=0):
    ad = 'pem%d' % k; return D.materials.get(ad) or mat(ad, (0xF0207C, 0xFF5AA0, 0xFFB070)[k], puruz=.32, kat=.6, isima=(.2, .25, .4)[k])
def d_kaktus(f):
    m = malzeme(); fr = mat('frz', 'nokta', metal=.1, puruz=.34, kat=.7, kabart=('gurultu', 16, .35)); g0, g1 = C(0x07605E), C(0x34DCC0); rk = lambda k: lambda T, W: kar(g0, g1, .5+.5*np.cos(k*W)); L, Y, B = [], [], []; al = m['altin']; ke = m['kemik']
    def dizi(t, k, n, boy):
        for j in range(n):
            p, d, u, x, r = t.al((j+.6)/n)
            for e in range(k): w = e/k*TAU; o = x*cos(w)+u*sin(w); L.append(p+o*r*1.05); Y.append(o+d*.25); B.append(boy)
    with grup(don=(-.42, .07*S(f), 0), yer=(0, .1, .1*S(f, 1))):
        t = tup([(0, 0, -1.0), (0, 0, -.5), (0, 0, .2), (0, 0, .8), (0, 0, 1.12)], [.3, .5, .6, .64, .62, .5, .2], fr, rk(10), nu=80, nv=60, ust=(0, 1, 0), kab=10, kabd=.14); dizi(t, 10, 5, .36)
        for i in (-1, 1):
            s = .13*S(f, 1.2 if i > 0 else 2.2); t = tup([(i*.4, 0, -.25+.1*i), (i*.95, -.02, -.28+.1*i), (i*1.3, -.02, .1+.1*i), (i*(1.32+s), -.02, .62+.12*i), (i*(1.28+2*s), -.02, 1.1+.14*i)], [.26, .3, .34, .34, .32, .24, .05], fr, rk(7), nu=63, nv=70, ust=(0, 1, 0), kab=7, kabd=.15); dizi(t, 7, 6, .3); p = t.al(1)[0]
            for j in range(6): a = j/6*TAU; yaprak(p-A((0, 0, .1)), (cos(a), sin(a), .8), (0, 0, 1), .4, .14, pem2(), .4, -.1, .8, .5, .03, .2, nu=6, nv=8)
        diken(L, Y, B, [.045]*len(L), m['dis'], (0xE8C880, 0xFFFFFF), 6)
        with grup(olc=1.12, mer=(0, -.6, .2)):  # totem maske
            yaprak((0, -.52, .92), (0, -.06, -1), (0, -1, .1), 1.6, .62, ke, .4, -.03, .6, .32, .08, .12); yaprak((0, -.72, .98), (0, -.05, -1), (0, -1, .1), 1.02, .13, al, .7, -.02, .8, .5, .06, .5)
            ov = mat('oyuk', 0x07050A, puruz=.95); ovn = nur('oyn', 0xFFB010, 1)
            for i in (-1, 1):
                k = A((i*.29, -.76, .34)); e = i*.25  # elmas göz: altın çerçeve > kara oyuk > ışık
                for uz, en, ml, on in ((.32, .2, al, .02), (.25, .135, ov, .07), (.15, .05, ovn, .11)):
                    for y in (1, -1): yaprak(k+A((0, -on, 0)), (e*y, 0, y), (i*.3, -1, .05), uz, en, ml, .12, 0, .75, .02, .03, 0, nu=8, nv=10)
                yaprak((i*.05, -.82, .7), (i*1, .12, .3), (0, -1, .2), .66, .1, al, .5, .1, 1, .35, .06, .4); yaprak((i*.4, -.7, .04), (i*.2, .02, -1), (i*.6, -1, 0), .42, .08, pem2(), .4, .1, .8, .4, .05, .3)
                for j in range(3): yaprak((i*.42, -.45, .85-.2*j), (i*1, .2, .75-.5*j), (0, -1, .2), .55, .14, (al, pem2(), al)[j], .4, 0, 1, .4, .04, .3)
            kure((0, -.75, -.16), .2, ov, (1.35, .5, .62))
            for j in range(5): boynuz([(-.2+.1*j, -.88, -.04), (-.19+.095*j, -.9, -.26)], .05, m['dis'], uc=(0xF0E0B8, 0xFFFFFF), kenar=8)
        for kt, (n, b, e, z) in enumerate(((9, .95, .27, .3), (8, .72, .22, .8), (6, .45, .15, 1.6))):  # çiçek taç
            for j in range(n): a = (j+.5*kt)/n*TAU; yaprak((.12*cos(a), .12*sin(a), 1.02+.05*kt), (cos(a), sin(a), z*(1+.12*S(f))), (-cos(a)*.3, -sin(a)*.3, 1), b, e, pem2(kt), .4, -.15, .75, .55, .03, .2, nu=8, nv=12)
        kure((0, 0, 1.3), .15, al)
        for j in range(7): a = j/7*TAU; e = .1*S(f, j*.9); boynuz([(.18*cos(a), .18*sin(a), -.9), (.34*cos(a), .3*sin(a), -1.2), (.24*cos(a)+e, .3*sin(a), -1.5), (.36*cos(a)+2*e, .3*sin(a), -1.85)], .12, m['boynuz'], uc=(0x7A4A28, 0xE8B870), kenar=8)
AYAR['d_kaktus'] = dict(genis=4.6, kaydir=(0, .1), isik=((1, .5, .7), (.3, .9, 1)), ana=2.2)

# ---- 7 Varan · göz: yanda, yatay bebek, halkalı bukalemun kapağı ----
def d_varan(f):
    m = malzeme(); t = np.linspace(0, 1, 50); x = (.1+.62*np.clip(t-.3, 0, 1))*np.sin(TAU*1.05*t-TAU*f)*np.clip(t*3, 0, 1)*1.1; n = np.c_[x, -1.1+3.5*t, .25-.15*t]; z0, z1, z2 = C(0x86A024), C(0xF0C838), C(0x3A5012)
    def rk(T, W): c = kar(z2, z0, .5+.5*np.sin(W)); b = np.sin(T*48+1.2*np.cos(W*2)); return np.where((b > .6)[..., None], z1, c)
    g = tup(n, [.26, .34, .48, .54, .5, .4, .3, .23, .17, .12, .08, .02], mat('pl', 'nokta', metal=.25, puruz=.3, kat=.7, kabart=('pul', 13, 1)), rk, nv=200, yas=.72); zy = zirh('zey', 0x94AC24, .6, .27, 0xFFF0A0, None, 3, .7); al = zirh('zal', 0xF0BC34, .95, .24, 0xFFF6D0)
    for j in range(14):
        u_ = .1+.76*j/13; p, d, u, xx, r = g.al(u_); b = .24+.46*sin(min(1, u_*1.7)*math.pi)
        yaprak(p+u*r*.6, d*.7+u*.8, u*.8-d, b+.14, .2, al, .5, -.1, .9, .35, .05, .45, nu=8, nv=10)
        if j < 9:
            for i in (-1, 1): yaprak(p+u*r*.5+xx*i*r*.5, d*.8+xx*i*.75+u*.25, u+xx*i*.4, b*.95+.06, .19, zy, .4, .1, .9, .35, .035, .3, nu=8, nv=10)
    for i in (-1, 1):
        for y, fz in ((-.45, 0), (.85, 3.14)):
            with grup(don=(0, 0, i*.28*S(f, fz)), mer=(i*.3, y, .15)): e = -1 if y < 0 else .7; tup([(i*.25, y, .15), (i*.85, y+.12*e, .2), (i*1.1, y+.5*e, -.05), (i*1.2, y+.62*e, -.1)], [.24, .19, .14, .12], TEN('bc'), 0x86A024, nv=30, nu=16); pence((i*1.2, y+.66*e, -.1), (i*.35, e, -.1), m['dis'], 3, .4, .07, .15)
    zar = mat('zar', 'nokta', puruz=.35, kat=.4, isima=.22)
    for i in (-1, 1):
        with cirp(f, .3, .4, .5, .35): zarkanat(i, (.28, -.2, .4), (1.05, -.6, .7), [(2.12, -.1, .75), (2.0, .7, .6), (1.4, 1.2, .45)], (.32, .9, .35), zar, m['boynuz'], 0x8A5A08, 0xFFC030, .095, .3, 4, 1)
    p = g.al(0)[0]
    with grup(yer=p+A((0, .12, .02)), olc=1.75, don=(0, 0, .12*S(f, 1.6))):
        yaprak((0, .12, .12), (0, -1, -.2), (0, -.2, 1), 1.05, .33, zy, .5, .08, .55, .3, .06, .3); yaprak((0, .1, .2), (0, -1, -.2), (0, -.2, 1), .85, .1, al, .5, .08, .8, .4, .05, .5); yaprak((0, .05, -.1), (0, -1, -.6), (0, -.6, -1), .85, .25, m['kemik'], .4, 0, .6, .35, .05, 0)
        dl = mat('dil', 0xFF3A60, puruz=.3, kat=.6, isima=.35); w = .1*S(f*2); boynuz([(0, -.6, -.1), (0, -1.0, -.2), (w, -1.22, -.14)], .07, dl)
        for i in (-1, 1):
            k = A((i*.29, -.22, .17)); y = A((i*1, -.95, .75)); y /= np.linalg.norm(y); kure(k-y*.13, .2, zy)  # kule göz
            for h, R in ((-.06, .19), (.0, .165), (.05, .135)): halka(k+y*h, y, R, .035, al if h == 0 else zy)
            goz(k+y*.1, y, .1, 0xF07830, 0x6A7424, 1.3, 'yatay', .1, (1.1, 1), 1.3)
            boynuz([(w*.7, -1.06, -.18), (w+i*.1, -1.26, -.13), (w+i*.26, -1.42, -.04)], .042, dl); boynuz([(i*.18, .05, .14), (i*.36, .25, .34), (i*.42, .5, .5)], .09, m['boynuz'], halka=6)
            for j in range(4): boynuz([(i*(.25-.05*j), -.5-.13*j, .0), (i*(.25-.05*j), -.55-.13*j, -.17)], .038, m['dis'], uc=(0xF0E0B8, 0xFFFFFF), kenar=8)
AYAR['d_varan'] = dict(genis=5.7, kaydir=(0, .08), isik=((1, .8, .3), (.5, .8, 1)))

# ---- 8 Tatu · göz: miğfer yarığında tek ışık şeridi ----
def d_tatu(f):
    m = malzeme(); bk = zirh('bakir', 0xEC6A34, .95, .25, 0xFFD8B0); bk2 = zirh('bakir2', 0x1E6A72, .8, .26, 0xA0F0E8, None, 3, .8); nf = .5+.5*S(f); ke = m['kemik']; al = m['altin']
    def kabuk(y, r, h, en, mm, ac=1.75, kabar=.15):  # kemer bant: arkası bir sonrakinin üstüne biner
        v, fc = [], []; nu, nv = 48, 7
        for a in range(nv+1):
            for b in range(nu+1): w = (b/nu*2-1)*ac; t = a/nv; k = 1+kabar*t+.04*sin(math.pi*t); v.append((r*k*sin(w), y+en*t+.10*(1-cos(w)), .12+h*k*cos(w)))
        for a in range(nv):
            for b in range(nu): j = a*(nu+1)+b; fc.append((j, j+1, j+nu+2, j+nu+1))
        o = ag('bant', v, fc, mm); q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = .07; q.offset = 0; q = o.modifiers.new('b', 'BEVEL'); q.width = .025; q.segments = 2; q.limit_method = 'ANGLE'; q.angle_limit = .9
    with grup(don=(.05*S(f, 1), 0, 0), yer=(0, .12, .06*S(f, 2))):
        kure((0, .25, .12), 1, nur('ara', 0xFF7A10, .9), (.86, 1.08, .74)); G = 7
        for j in range(G):
            t = (j+.5)/G; y = -.85+2.05*t+(t-.5)*.28*nf; r = 1.05*sin(math.pi*(.17+.7*t))**.6; kabuk(y, r*.98, r*.86, .34, bk if j % 2 == 0 else bk2)
            for i in (-1, 1): yaprak((i*r*1.02, y+.14, .16+r*.06), (i*1, .5+.5*t, -.05), (0, -.1, 1), .46+.26*sin(math.pi*t), .19, ke, .4, .1, 1, .35, .05, .4, nu=8, nv=10)
            for e in (-.62, 0, .62) if j % 2 == 0 else (): yaprak((r*1.1*sin(e), y+.14, .12+r*.97*cos(e)), (sin(e)*.5, 1, cos(e)*.5), (sin(e), -.3, cos(e)), .46, .15, al, .5, -.05, .9, .35, .05, .5, nu=8, nv=10)
        for i in (-1, 1):
            for y, fz in ((-.75, 0), (.95, 3.1)):
                with grup(don=(0, 0, .3*S(f, fz+i)), mer=(i*.7, y, 0)): tup([(i*.6, y, -.05), (i*1.05, y-.15, -.05), (i*1.2, y-.45, -.2)], [.24, .22, .18], TEN('bc'), 0x1E6A72, nv=24, nu=16); pence((i*1.2, y-.5, -.2), (i*.05, -1, -.12), m['dis'], 3, .56 if y < 0 else .34, .1, .17)
        s = .35*S(f, 1.5); n = CubicSpline([0, .35, .7, 1], [(0, 1.2, .1), (s*.35, 1.6, .22), (s, 1.98, .42), (s*1.5+.02, 2.25, .75)])(np.linspace(0, 1, 7))  # kuyruk + topuz
        for j in range(6): silindir(n[j], n[j]+(n[j+1]-n[j])*.95, .28-.025*j, .21-.02*j, bk if j % 2 == 0 else bk2, 20, .02)
        kure(n[-1], .25, al); R = np.random.default_rng(2).normal(size=(14, 3)); R /= np.linalg.norm(R, axis=1)[:, None]; diken(list(A(n[-1])+R*.19), list(R), [.28]*14, [.08]*14, m['dis'], (0xE8C890, 0xFFFFFF), 7)
        with grup(olc=1.65, mer=(0, -.8, .2), yer=(0, .0, .1), don=(.1*S(f, .6), 0, 0)):
            kure((0, -.78, .3), .3, mat('oyuk', 0x07050A, puruz=.95), (1.05, .8, .75)); w = np.linspace(-1.25, 1.25, 9); tup(np.c_[.335*np.sin(w), -.78-.27*np.cos(w), .37+.05*np.abs(np.sin(w))], [.004, .028, .034, .034, .034, .028, .004], nur('serit', 0xFFC828, 1), 0, nv=40, nu=10)  # göz şeridi
            yaprak((0, -.45, .68), (0, -1, -.26), (0, -.4, 1), .72, .37, bk, .5, .12, .5, .4, .06, .3); yaprak((0, -.4, .76), (0, -1, -.26), (0, -.4, 1), .6, .1, al, .5, .12, .9, .4, .05, .5)  # miğfer siperi
            yaprak((0, -.9, .2), (0, -1, -.38), (0, -.4, 1), .85, .27, bk, .6, .1, .95, .2, .06, .35); yaprak((0, -.94, .27), (0, -1, -.36), (0, -.4, 1), .68, .1, al, .5, .1, 1, .25, .05, .5)
            for i in (-1, 1): yaprak((i*.22, -.6, .22), (i*.3, -1, -.35), (i*1, -.4, .2), .5, .17, bk2, .4, .1, .9, .35, .05, .2); yaprak((i*.2, -.55, .6), (i*.62, .3, .85), (i*.3, -1, .3), .7, .19, bk, -.5, -.1, .85, .45, .05, 0); yaprak((i*.21, -.59, .63), (i*.62, .3, .85), (i*.3, -1, .3), .52, .1, bk2, -.4, -.1, .85, .45, .03, 0)
AYAR['d_tatu'] = dict(genis=5.4, kaydir=(0, .3), isik=((1, .6, .35), (.4, .7, 1)))

# ---- 4 Sırtlan · göz: biri sağlam yeşil-sarı, öbürü yaralı/kapalı ----
def d_sirtlan(f):
    m = malzeme(); br = zirh('brz', 0xC47A30, .85, .28, 0xFFE0A0, None, 3, .6); kh = zirh('khv', 0x6E3C1E, .5, .28, 0xE8B070, None, 3, .7); K = 0xB47A40; ac = .12*S(f); ke = m['kemik']; dis = m['dis']; lek = lambda v, nn, c: np.where((np.sin(v[:, 0]*11+2*np.sin(v[:, 1]*5))*np.sin(v[:, 1]*10+1)*np.sin(v[:, 2]*9) > .33)[:, None], C(0x3A1E10), c)
    kum = mat('kum', 'nokta', puruz=.8, isima=.2)
    for s in range(6):  # kum girdabı: gövdenin altı
        t = np.linspace(0, 1, 40); a = TAU*(s/6+1.25*t+f/3); R = (1.4 if s % 2 else 1.1)*(1-t)**.75+.1; tup(np.c_[R*np.cos(a), .3+R*np.sin(a)*.9, .05-1.75*t+(.1 if s % 2 else 0)], np.r_[.01, np.linspace(.19, .02, 8)], kum, lambda T, W: kar(C(0xFFC460), C(0xB06A28), T+.3*np.sin(W)), nu=10, nv=70, yas=.5)
    q = np.random.default_rng(3)
    for j in range(7): a = TAU*(j/7+f); R = q.uniform(1.2, 1.5); kaya((R*cos(a), .3+R*sin(a), q.uniform(-.7, .1)), q.uniform(.07, .13), br, j)
    with grup(yer=(0, 0, .07*S(f, 1))):
        govde('sirtlan', lambda g: [g.elips((0, .35, .5), (.72, .72, .6), K, .2).elips((0, .5, .0), (.55, .55, .5), K, .2).boru((0, -.1, .75), (0, -.55, .75), .42, .36, K, .15)]+[g.boru((i*.62, .1, .35), (i*1.08, -.3, .1), .27, .18, K, .12).boru((i*1.08, -.3, .1), (i*1.1, -.78, -.12), .17, .14, 0x6A4224, .08).elips((i*1.1, -.9, -.14), (.22, .22, .14), 0x4A2A18, .06) for i in (-1, 1)] and g, TEN('deri'), ((-1.5, -1.3, -.6), (1.5, 1.3, 1.4)), 110, lek)
        for i in (-1, 1): pence((i*1.1, -1.02, -.16), (i*.1, -1, -.25), dis, 3, .4, .075, .17); yaprak((i*.5, .05, .85), (i*1, -.15, -.4), (i*.5, -.3, 1), .8, .4, br, .45, .3, .9, .35, .06, .3); yaprak((i*.52, .02, .93), (i*1, -.2, -.4), (i*.5, -.3, 1), .52, .24, ke, .4, .3, .9, .35, .05, .3)
        for s in range(3):  # yele: bıçak sıra
            for j in range(7-s): y = -.45+.2*j; h = 1.05+.28*sin(max(0, min(1, (y+.4)/1.3))*math.pi); e = (s-1)*.22; yaprak((e, y, h-.08*abs(s-1)-.1), (e*1.7+.05*S(f, j*.5), .62, 1.1), (0, -1, .55), (.85+.4*sin(j/6*math.pi))*(1-.12*abs(s-1)), .18, (kh, br, m['altin'])[(j+s) % 3], .4, -.18, 1, .35, .05, .4, nu=8, nv=12)
        with grup(olc=1.35, mer=(0, -.5, .7), yer=(0, .02, 0)):
            kure((0, -.6, .55), .42, mat('ic', 0x7A1418, puruz=.35, kat=.7), (.95, .9, .95))
            with grup(don=(-ac, 0, 0), mer=(0, -.5, .7)):
                yaprak((0, -.45, .95), (0, -1, .12), (0, -.1, 1), 1.12, .4, br, .5, .12, .55, .3, .07, .3); yaprak((0, -.4, 1.04), (0, -1, .12), (0, -.1, 1), .92, .12, ke, .5, .12, .8, .4, .05, .4); kure((0, -1.5, .98), .11, m['obsd'], (1.5, .8, .8))
                goz((.25, -.86, 1.12), (.35, -1, .9), .125, 0xC8F020, 0x5A3018, 1.3, 'yuvarlak', .4, (1.1, 1), 1.1); goz((-.25, -.86, 1.12), (-.35, -1, .9), .125, 0xC8F020, 0x5A3018, -.6, 'yok', .4, (1.1, 1), .55)  # soldaki kapalı
                yr = mat('yara', 0xF08A70, puruz=.45, kat=.4)
                for j in range(3): boynuz([(-.42+.09*j, -.64-.02*j, 1.28), (-.31+.09*j, -.95, 1.25-.02*j), (-.22+.09*j, -1.18, 1.1)], .032, yr, kenar=8, uc=(0, 0))
                for i in (-1, 1):
                    yaprak((i*.05, -.72, 1.25), (i*1, .35, .25), (0, -.7, 1), .5, .09, kh, .5, -.1, 1, .3, .05, .4); yaprak((i*.26, -.4, 1.05), (i*.75, .25, .8), (i*.2, -1, .3), .58, .26, kh, -.5, -.1, .55, .55, .05, 0); yaprak((i*.28, -.44, 1.08), (i*.75, .25, .8), (i*.2, -1, .3), .43, .16, br, -.5, -.1, .55, .55, .03, 0)
                    for j in range(5): boynuz([(i*(.36-.055*j), -.72-.17*j, .88), (i*(.35-.055*j), -.8-.17*j, .58-(.14 if j == 3 else 0))], .066, dis, uc=(0xF0E0B8, 0xFFFFFF), kenar=8)
            with grup(don=(ac*1.4, 0, 0), mer=(0, -.5, .4)):
                yaprak((0, -.5, .3), (0, -.78, -.62), (0, .5, -1), 1.0, .38, br, .5, .1, .6, .35, .07, .2); yaprak((0, -.55, .33), (0, -.78, -.58), (0, -.6, .8), .74, .2, mat('dl', 0xF0405A, puruz=.3, kat=.8, isima=.15), -.3, .2, .6, .5, .05, 0)
                for i in (-1, 1):
                    for j in range(5): p = A((i*(.35-.05*j), -.68-.14*j, .2-.115*j)); boynuz([p, p+A((0, -.12, .28+(.12 if j == 3 else 0)))], .062, dis, uc=(0xF0E0B8, 0xFFFFFF), kenar=8)
AYAR['d_sirtlan'] = dict(genis=4.8, kaydir=(0, .1), isik=((1, .5, .16), (.4, .6, 1)))

# ---- 9 Kobra · göz: yatık zümrüt, elmas bebek; yelpazede sahte göz ----
def d_kobra(f):
    m = malzeme(); z = zirh('zum', 0x12B070, .55, .25, 0x9AFFD8, None, 3, .9); al = m['altin']; zh = nur('zehir', 0x18F0A8, 1); K = 0x16A068; s = .1*S(f); g0, g1, yc = C(0x0A6048), C(0x1CC888), C(0xF4B83C)
    pul = mat('pl', 'nokta', metal=.3, puruz=.27, kat=.8, kabart=('pul', 13, 1)); t = np.linspace(0, 1, 60); a = t*4.7*math.pi/2+.35+.16*S(f, 1); R = 1.4-.42*t; g = tup(np.c_[R*np.cos(a), .75+R*np.sin(a)*.72, -.6+t*.5+.06*np.sin(a*2+TAU*f)], [.02, .14, .24, .31, .35, .36], pul, lambda T, W: np.where((np.sin(T*52) > .6)[..., None], yc, kar(g0, g1, .5+.5*np.sin(W))), nv=200)
    p, d = g.al(1)[:2]
    with grup(don=(.05*S(f, 1.5), 0, s*.7), mer=(0, .5, 0)):
        tup([p-d*.05, p+d*.3+A((0, 0, .05)), (.25, .75, .35), (.03, .45, .8), (0, .28, 1.3), (0, .0, 1.68)], [.36, .36, .34, .3, .27, .22], pul, K, nv=60)
        def sus(v, nn, c): k = (np.sin(v[:, 2]*36) > .5) & (np.abs(v[:, 0]) < .26) & (v[:, 1] < .5) & (v[:, 2] < 1.5); c = c.copy(); c[k] *= .35; return c
        govde('kobra', lambda g: g.elips((0, .3, 1.15), (.85, .1, .86), 0x12785A, .12, (-.35, 0, 0)).elips((0, .15, 1.05), (.29, .12, .85), 0xF4C454, .06, (-.35, 0, 0)), pul, ((-1.1, -.5, .1), (1.1, .9, 2.2)), 100, sus)
        ac = 1+.1*S(f, .8)
        for i in (-1, 1):
            for j in range(7): w = (-.62+j*.35)*(1+.05*S(f, .8)); yaprak((i*.42, .36-.02*j, .72+.1*j), (i*cos(w), -.12-.1*S(f, .8), sin(w)*1.05), (0, -1, .35), (1.0+.2*sin(j/6*3.1))*ac, .24, z if j % 2 else al, .3, .12, 1.0, .45, .04, .3)
            y = (i*.15, -1, .5); k = A((i*.6, .08, 1.08)); o = kure(k, .26, mat('lac', 0x101040, puruz=.2, kat=1), (1, 1, .35)); o.rotation_euler = Vector(y).to_track_quat('Z', 'Y').to_euler(); halka(k-A((0, .05, 0)), y, .26, .045, al); halka(k-A((0, .1, -.03)), y, .12, .03, zh)  # sahte göz
        with grup(olc=1.4, mer=(0, -.1, 1.75), don=(0, 0, 0)):
            govde('kobbas', lambda g: g.elips((0, -.28, 1.72), (.27, .42, .17), K, .08).elips((0, -.42, 1.42), (.2, .4, .08), 0xF4C454, .04), pul, ((-.5, -1, 1.2), (.5, .3, 2)), 80)
            for i in (-1, 1):
                goz((i*.225, -.4, 1.8), (i*.5, -1, .55), .115, 0x18E070, 0xC08A30, .9, 'elmas', .25, (1.35, .85), .8); yaprak((i*.02, -.2, 1.95), (i*.95, -.15, .22), (0, -.7, 1), .5, .09, al, .5, -.15, 1, .3, .045, .4); boynuz([(i*.16, .02, 1.85), (i*.34, .22, 2.08), (i*.4, .2, 2.32)], .08, m['boynuz'], halka=6); boynuz([(i*.13, -.64, 1.62), (i*.14, -.74, 1.4), (i*.12, -.68, 1.16)], .055, m['dis'], uc=(0xE8D8A8, 0xFFFFFF)); boynuz([(0, -.6, 1.45), (i*.02, -.85, 1.3), (i*.12, -1.0, 1.22+.04*S(f*2))], .03, D.materials.get('dil') or mat('dil', 0xFF3A60, puruz=.3, kat=.6, isima=.35))
            yaprak((0, .12, 1.98), (0, -1, -.24), (0, -.2, 1), .88, .2, z, .5, .1, .75, .3, .05, .4); yaprak((0, .1, 2.03), (0, -1, -.2), (0, -.2, 1), .5, .09, al, .5, .1, .9, .3, .04, .5)
        for j in range(5): yaprak((0, .42-.06*j, .3+.18*j), (0, -.6, -1), (0, -1, .4), .4, .3-.02*j, al, .4, .05, .7, .4, .035, .15)
AYAR['d_kobra'] = dict(genis=4.0, kaydir=(0, 1.0), isik=((.3, 1, .7), (.45, .6, 1)), ana=2.2)

# ---- 10 Devekuşu · göz: yanda kocaman, kirpik plakalı, mavi-gri ----
def d_devekusu(f):
    m = malzeme(); pe = zirh('pembe', 0xF44A8A, .3, .3, 0xFFD8E8, None, 3, .7); pk = zirh('pembek', 0x7A2A8A, .3, .3, 0xF0A0FF, None, 3, .7); ke = m['kemik']; bn = lambda n, r: boynuz(n, r, m['boynuz'], uc=(0xF0DDB8, 0xFFFAEC), kenar=12)
    def kem(a, b, r): a, b = A(a, float), A(b, float); silindir(a, b, r*.75, r*.6, ke, 14, .01); kure(a, r*1.2, ke); kure(b, r*1.1, ke)
    with grup(don=(-.36, 0, 0), yer=(0, .1, .08*S(f*2))):
        for kt, (n, L, e, mm) in enumerate(((11, 1.7, .25, pk), (10, 1.3, .24, pe), (7, .85, .2, m['altin']))):  # kuyruk yelpazesi
            for j in range(n): t = j/(n-1); a = -.32+(math.pi+.64)*t+.05*S(f, 3*t); yaprak((.22*cos(a), .42-.09*kt, -.05+.22*sin(a)), (cos(a), .28-.1*kt, sin(a)*.92), (0, -1, .15), L*(.93+.07*sin(t*9)), e, mm, .3, .06, .7, .62, .03, .35, nu=8, nv=16)
        kure((0, .05, .05), .3, mat('kalp', 0xFF2A80, puruz=.15, kat=1, isima=.6), (1, 1, 1.15))
        for j in range(5):
            z = .46-.2*j; R = .56*sin(math.pi*(.3+.13*j))
            for i in (-1, 1): bn([(0, .42, z+.1), (i*R*.85, .3, z+.06), (i*R*1.05, -.1, z-.04), (i*R*.55, -.42, z-.1), (i*.05, -.5, z-.08)], .095)
        yaprak((0, -.44, .5), (0, -.12, -1), (0, -1, 0), 1.05, .17, ke, .5, -.05, .8, .4, .06, .5); yaprak((0, .3, -.4), (0, .2, -1), (0, -1, 0), .4, .4, ke, .4, 0, .6, .3, .08, .2)
        s = .12*S(f, .7); N = CubicSpline(np.linspace(0, 1, 5), [(0, .05, .55), (-.18-s, -.2, .9), (.16+s*.3, -.12, 1.4), (.14+s, -.16, 1.85), (s*1.4, -.3, 2.25)])(np.linspace(0, 1, 13))
        for j in range(12):
            o = kure((N[j]+N[j+1])/2, .19-.006*j, ke, (1, 1, .66)); o.rotation_euler = Vector(N[j+1]-N[j]).to_track_quat('Z', 'Y').to_euler()
            if j % 2 == 0:
                for i in (-1, 1): yaprak(N[j], (i*1, .2, .35), (0, -1, .3), .36, .1, pe, .4, 0, 1, .4, .03, .3, nu=8, nv=8)
        with grup(yer=N[-1], olc=1.6, don=(.08*S(f, 1.4), 0, s*.8)):
            govde('dkafa', lambda g: g.elips((0, 0, .08), (.25, .27, .22), 0xF0DDB4, .1), TEN('kf'), ((-.4, -.4, -.3), (.4, .4, .4)), 60)
            yaprak((0, -.14, .14), (0, -1, -.28), (0, -.25, 1), .56, .19, m['altin'], .5, .1, .45, .45, .06, .4); yaprak((0, -.12, -.03), (0, -1, -.5), (0, -.3, -1), .48, .17, m['bronz'], .4, 0, .5, .45, .05, 0)
            for i in (-1, 1):
                k = A((i*.22, -.13, .14)); y = (i*.9, -1, .4); goz(k, y, .135, 0x7AA8D0, 0xB03A78, .8, 'yuvarlak', .32, (1.1, 1), 1.0, 1.0)
                for j in range(4): a = .35+j*.4; yaprak(k+A((i*.13*cos(a), -.03, .14*sin(a)+.02)), (i*cos(a)*1.0, -.25, sin(a)), (0, -1, .3), .26, .05, pk, .4, -.3, 1, .3, .025, .3, nu=8, nv=8)  # kirpik
            for j in range(5): a = (j-2)*.36; yaprak((.04*(j-2), .1, .26), (sin(a), .3, cos(a)), (0, -1, .3), .52-.05*abs(j-2), .09, pe if j % 2 else pk, .4, -.1, .9, .55, .03, .3, nu=8, nv=10)
        for i in (-1, 1):  # koşan bacaklar
            a = .55*S(f, 0 if i > 0 else math.pi); h = A((i*.3, .15, -.45)); dz = h+A((i*.2, -.42-.35*a, -.42)); tp = dz+A((i*.05, .3-.3*a, -.62+.1*a)); ay = tp+A((i*.05, -.34-.1*a, -.14-.05*a)); kem(h, dz, .16); kem(dz, tp, .115); yaprak(h+A((i*.05, -.05, .15)), dz-h, (i*.7, -1, .3), .8, .25, pk, .5, .1, .9, .4, .05, .3)
            for e in (-.12, .1): bn([tp, tp+(ay-tp)*.6+A((e, 0, .05)), ay+A((e*1.6, -.12, -.05))], .1)
AYAR['d_devekusu'] = dict(genis=5.9, kaydir=(0, .75), isik=((1, .5, .75), (.55, .6, 1)))

# ---- 11 Yarasa · göz: üst üste dört kara inci ----
def d_yarasa(f):
    m = malzeme(); mo = zirh('mor', 0x8A3AE8, .45, .26, 0xE0C0FF, None, 3, .8); mk = zirh('mork', 0x4A2098, .5, .26, 0xC090FF, None, 2.4, .9); K = 0x6430B8; isi = nur('mi', 0xC850FF, 1); zar = mat('zar', 'nokta', puruz=.35, kat=.5, isima=.28); inci = mat('inci', 0x0A0612, metal=.1, puruz=.05, kat=1); ac = zirh('leylak', 0xC8A0F0, .3, .35, 0xFFFFFF, None, 3, .5)
    with grup(yer=(0, 0, -.14*S(f, .3))):
        govde('yarasa', lambda g: g.elips((0, .4, .1), (.38, .62, .36), K, .15).elips((0, -.2, .32), (.36, .36, .33), 0x7A48C8, .15).elips((0, .95, 0), (.2, .3, .18), K, .1), TEN('deri'), ((-.9, -1, -.6), (.9, 1.5, 1)), 80)
        for i in (-1, 1):
            with cirp(f, .28, .3, .55, .42): zarkanat(i, (.26, -.05, .32), (1.12, -.42, .6), [(2.35, -.62, .6), (2.45, .35, .5), (1.85, 1.15, .4), (1.05, 1.3, .3)], (.2, .95, .1), zar, m['boynuz'], 0x4A18A0, 0xD868FF, .1, .34, 11+i, 2)
        for r in range(3):
            for j in range(7-r): a = (j/(6-r)-.5)*2.6; yaprak((.26*sin(a), -.02+.18*r, .38+.2*cos(a)), (sin(a), .55, cos(a)*.55), (sin(a)*.5, -.7, 1), .52, .14, mo if (j+r) % 2 else mk, .4, -.05, 1, .35, .03, .3, nu=8, nv=10)
        with grup(olc=1.6, mer=(0, -.2, .4), yer=(0, -.26, .1), don=(.08*S(f, 1.2), 0, 0)):
            govde('ybas', lambda g: g.elips((0, -.28, .42), (.3, .3, .3), 0x7A48C8, .1).elips((0, -.48, .3), (.2, .16, .14), 0x9A68E0, .1), TEN('deri2'), ((-.5, -.9, 0), (.5, .2, .9)), 60)
            yaprak((0, -.2, .76), (0, -1, -.75), (0, -.6, 1), .42, .13, mk, .55, .1, .6, .35, .05, .3); yaprak((0, -.62, .3), (0, -.12, 1), (0, -1, .3), .34, .1, mo, .4, -.05, 1, .3, .05, .5); kure((0, -.56, .2), .12, mat('ag', 0x5A0A2A, puruz=.3, kat=.7), (1.4, .8, .55))
            for i in (-1, 1):
                d = (i*(.95+.07*S(f, 1.8)), .42, 1); yaprak((i*.2, -.22, .6), d, (i*.35, -1, .3), 1.25, .36, mk, -.55, -.12, .75, .42, .05, 0); yaprak((i*.215, -.27, .63), d, (i*.35, -1, .3), 1.02, .25, mo, -.5, -.12, .75, .42, .03, 0)
                for j in range(3): yaprak((i*(.21+.04*j), -.34, .7+.02*j), (i*(.75+.2*j), .42, 1), (i*.35, -1, .3), .72-.08*j, .03, isi, -.3, -.12, 1, .4, .02, 0, nu=8, nv=10)
                yaprak((i*.12, -.54, .3), (i*.42, .16, 1), (i*.4, -1, .45), .52, .17, ac, .35, .1, .8, .45, .04, .1)  # açık yanak plakası: inciler buna gömülü
                for k, R in (((i*.185, -.6, .45), .088), ((i*.27, -.55, .61), .066)): kure(k, R, inci); halka(A(k)+A((0, .02, 0)), (i*.4, -1, .45), R*1.05, .02, mk)
                yaprak((i*.03, -.52, .62), (i*.75, .1, .65), (i*.3, -1, .6), .4, .06, mo, .5, -.1, 1, .3, .05, .4); boynuz([(i*.1, -.6, .24), (i*.11, -.7, .06), (i*.09, -.66, -.14)], .055, m['dis'], uc=(0xF0E8FF, 0xFFFFFF))
AYAR['d_yarasa'] = dict(genis=5.7, kaydir=(0, .45), isik=((1, .45, 1), (.4, .6, 1)), ana=2.3)

# ---- 12 Vatoz · göz: gövde ucunda halka bebekli camgöbeği ----
def d_vatoz(f):
    m = malzeme(); ku = zirh('kumz', 0xF4CC80, .5, .3, 0xFFFFFF, None, 3, .6); tk = zirh('tk', 0x149A9C, .6, .26, 0xA0FFF4, None, 3, .8); v, c, fc = [], [], []; nu, nv = 120, 70; c0, c1, c2, c3 = C(0xF2C678), C(0xB06C2C), C(0x18E8DC), C(0x105E68)
    dal = lambda x, y: .23*abs(x)**1.4*S(f, 1.35*abs(x)+.5*y)+.05*S(f, 2)
    for yz in (1, -1):
        for b in np.linspace(0, 1, nv+1):
            for a in np.linspace(-1, 1, nu+1):
                x = 2.05*a; e = abs(a); on = -1.0+.42*e+.38*e**3; ar = 1.15-1.25*e**.75+.55*e**2-.02; ar = on+(ar-on)*max(0, 1-e**3.5); y = on+(ar-on)*b+.3*e**4; kal = .42*max(0, 1-e**1.1)**1.2*sin(math.pi*min(1, .08+b*.92))**.6 if b < 1 else 0; z = dal(x, y)+yz*(kal+.012)*(1 if yz > 0 else .5)+.1; v.append((x, y, z))
                k = c0*(1-.55*e)+c1*.55*e; h = abs(b-.5)*2; r = math.hypot((e-.42)*2.0, y+.22)
                if e > .92 or b < .045 or b > .955: k = c3
                if .27 < r < .32 or r < .11: k = c2
                elif .32 <= r < .4 or .11 <= r < .17: k = c3
                elif .62 < e < .9 and .12 < b < .88 and abs((e*18+3*h) % 3-1.5) < .4: k = c2
                c.append(k if yz > 0 else c0)
    n1 = nu+1; o = n1*(nv+1)
    for s in (0, o):
        for a in range(nv):
            for b in range(nu): j = s+a*n1+b; fc.append((j, j+1, j+n1+1, j+n1) if s == 0 else (j, j+n1, j+n1+1, j+1))
    M = mat('vz', 'nokta', puruz=.36, kat=.7, kabart=('gurultu', 20, .4)); n = M.node_tree; p = n.nodes['Principled BSDF']; L = n.links.new; ay = n.nodes.new('ShaderNodeSeparateColor'); vc = [x for x in n.nodes if x.type == 'VERTEX_COLOR'][0]; L(vc.outputs[0], ay.inputs[0]); L(vc.outputs[0], p.inputs['Emission Color'])  # mavi-kırmızı farkı kadar ışır
    q = n.nodes.new('ShaderNodeMath'); q.operation = 'SUBTRACT'; q.use_clamp = True; L(ay.outputs[2], q.inputs[0]); L(ay.outputs[0], q.inputs[1]); w = n.nodes.new('ShaderNodeMath'); w.operation = 'MULTIPLY'; w.inputs[1].default_value = 1.1; L(q.outputs[0], w.inputs[0]); L(w.outputs[0], p.inputs['Emission Strength']); ag('vatoz', v, fc, M, renk=A(c))
    s = .45*S(f, 1.8); z = .12+.05*S(f, 2)
    g = tup([(0, .75, z+.1), (.1*s, 1.2, z+.12), (-.5*s, 1.75, z+.2), (.6*s, 2.25, z+.35), (1.2*s, 2.6, z+.75)], [.26, .2, .15, .12, .09, .06], TEN('ky'), lambda T, W: np.where((np.sin(T*44) > .5)[..., None], C(0x149A9C), c0), nv=120, nu=16)
    for j in range(7): p, d, u, xx, r = g.al(.04+.8*j/6); yaprak(p+u*r*.7, d+u*.7, u-d*.6, .4-.025*j, .14-.007*j, tk if j % 2 else ku, .5, -.1, 1, .35, .04, .4, nu=8, nv=8)
    p, d, u, xx, r = g.al(1); boynuz([p-d*.1, p+d*.35+u*.05, p+d*.75-u*.05], .15, nur('ig', 0x30F0E0, 1))
    for i in (-1, 1): boynuz([p, p+d*.2+xx*i*.16, p+d*.02+xx*i*.38], .08, m['dis'], uc=(0xF0E0B8, 0xFFFFFF))
    for j in range(6): yaprak((0, -.8+.3*j, z+.42-.014*(j-2)**2), (0, 1, .42), (0, -.5, 1), .54-.02*abs(j-2), .21-.012*abs(j-2), tk if j % 2 else ku, .5, -.05, .9, .35, .05, .5)
    with grup(olc=1.35, mer=(0, -.8, z+.15)):
        yaprak((0, -.6, z+.4), (0, -1, -.45), (0, -.4, 1), .62, .24, ku, .5, .15, .6, .35, .06, .4)
        for i in (-1, 1):
            boynuz([(i*.38, -.8, z+.05), (i*.62, -1.15, z+.05), (i*.5, -1.5, z+.0), (i*.26, -1.64, z+.02)], .15, m['boynuz'], uc=(0xE8B870, 0xFFF4DC), halka=7)
            k = A((i*.33, -.9, z+.24)); y = A((i*.35, -1, .75)); y /= np.linalg.norm(y); kure(k-y*.14, .2, ku); goz(k+y*.02, y, .125, 0x30F0E0, 0x1C6A72, 1.3, 'halka', .15, (1.1, 1), 1.2, 1.1); yaprak(k+A((-i*.2, .02, .17)), (i*1, .3, .02), (0, -.6, 1), .52, .09, tk, .5, 0, 1, .3, .05, .4)
    for i in (-1, 1):
        for j in range(3): X = .75+.38*j; yaprak((i*X, -.52+.22*j, dal(X, -.5)+.22-.05*j), (i*1, .35, .05), (0, -.2, 1), .5, .14, ku if j % 2 else tk, .4, .05, 1, .4, .04, .4, nu=8, nv=10)
AYAR['d_vatoz'] = dict(genis=5.7, kaydir=(0, .85), isik=((.3, 1, .95), (.6, .7, 1)))
