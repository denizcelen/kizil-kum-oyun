"""Tuzaklar (t_) ve tetiklenmiş halleri (te_)."""
from esya import *
from gemi import *
from kit import *
def kutu(k, o, m, b=.05, don=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=k, rotation=don); q = bpy.context.object; q.scale = o; q.data.materials.append(m); bpy.ops.object.transform_apply(scale=True, location=False, rotation=False); w = q.modifiers.new('b', 'BEVEL'); w.width = b; w.segments = 3; return q
def tasyuzey(R, m, tohum, n=70, olc=(1, 1, 1), kose=.03, ez=.12):
    """Rastgele noktaların dışbükey örtüsü: keskin yüzlü kaya"""
    from scipy.spatial import ConvexHull; q = np.random.default_rng(tohum); P = q.normal(size=(n, 3)); P /= np.linalg.norm(P, axis=1)[:, None]; P *= R*(1-ez*q.uniform(0, 1, (n, 1)))*A(olc); h = ConvexHull(P); F = []
    for t in h.simplices: a, b, c = P[t]; F.append(t if np.cross(b-a, c-a)@(a+b+c) > 0 else t[::-1])
    return ag('kaya', P, F, m, yumusak=False, kose=kose)
def t_kaya(f):
    k = tem('ky', 0xA85A34, .05, .5, 0xFFD090, isi=.1, koyu=.42, kat=.1, pury=.6); k2 = tem('ky2', 0x7A3C34, .05, .55, 0xF0A070, isi=.1, koyu=.55, kat=.1, pury=.6); al = altn()
    tasyuzey(1.75, k, 5, 44, ez=.13, kose=.045); q = np.random.default_rng(2)
    for i in range(9): # yüzeye gömülü iri kırıklar
        d = q.normal(size=3); d[2] = abs(d[2])*.7; d /= np.linalg.norm(d); o = tasyuzey(.85*q.uniform(.75, 1.1), k2 if i % 2 else k, 20+i, 22, ez=.15, kose=.035); o.location = d*1.08
    for i in range(3): o = tasyuzey(.17+.05*i, k2, 40+i, 14, ez=.2); a = .7+i*2.1; o.location = (math.cos(a)*2.0, math.sin(a)*2.05, 0)
def t_goktasi(f):
    k = tem('gk', 0x6A4458, .3, .35, 0xFFC0A0, 0xFF5A00, 1.5, .5, koyu=.9, pury=.5); al = alevm('al', (0xFFF0A0, 0xFFA810, 0xFF5000, 0xB81000), .7, 3.6, (0, -1.0, 0), .85); sy = nur('sy', 0xFFC030, .95)
    o = tasyuzey(1.15, k, 9, 34, ez=.18, kose=.04); o.location = (0, -.95, 0); w = 2*math.pi*f; o.rotation_euler = (0, 0, 0); q = np.random.default_rng(6)
    for i in range(16):
        a = i/16*6.2832; ic = i % 2; d = A((math.cos(a), 0, math.sin(a))); L = (3.3 if ic else 2.5)*q.uniform(.75, 1.1)*(1+.13*math.sin(w+i*2.4)); yaprak(d*(.55 if ic else .95)+(0, -.95 if not ic else -.5, 0), d*(.02 if ic else .12)+A((.05*math.sin(w+i), 1, 0)), d, L, .42, al, .45, .12*math.sin(w+i*1.3), 1.2, .3, .05, .2)
    for i in range(7): t = (q.uniform()+f) % 1; kure((q.uniform(-1, 1)*(1-t*.5), .2+t*2.4, q.uniform(0, .6)), .09*(1-t)+.02, sy)
    for i in range(7): a = i/7*6.2832; o = tasyuzey(.3, k, 60+i, 12, ez=.2); o.location = (math.cos(a)*.98, -.95+math.sin(a)*.98, .35)
def _mayin(kiz, f=0):
    g = tem('mg', 0xD89050 if not kiz else 0x8A3020, .3, .3, 0xFFE8B0, 0xFF4A00 if kiz else None, 1.7, 1, isi=.2, koyu=.9); al = altn() if not kiz else tem('ak', 0xF07A20, .8, .2, 0xFFE090, isi=.25, koyu=.9); o_ = oz('mo', 0xFFFFFF, 0xFFE860, 0xFF5A00, 0xE01000, guc=1.0) if kiz else tasma('mt', 0x0878D8, 0x80F0FF); u = alevm('mu', (0xFFF080, 0xFFB010, 0xFF5000, 0xC01800), 1.1, 2.5, guc=.85)
    kure((0, 0, 0), 1.25, g, (1, 1, .72))
    for R, z in ((1.27, 0), (.86, .62)): halka((0, 0, z), R, .1, al)
    for i in range(8):
        a = i/8*6.2832+.39; d = A((math.cos(a), math.sin(a), 0)); s = 1.32 if kiz else 1; yaprak(d*.62+(0, 0, .66), d+A((0, 0, -.62)), d*.5+A((0, 0, 1)), .8, .2, al, .4, .1, 1, .3, .05, .4)
        diken([d*1.2], [d+A((0, 0, .1))], [.8*s], [.21], al if not kiz else mat('dk%d' % i, 'nokta', .3, .2, kat=1), None or ((0xF2A92C, 0xFFF0C0) if not kiz else (0x7A1808, 0xFFC020)), 8)
    kure((0, 0, .82), .5, o_, (1, 1, .55)); halka((0, 0, .84), .52, .09, al)
    for i in range(4): a = i/4*6.2832; yaprak((math.cos(a)*.55, math.sin(a)*.55, .92), (-math.cos(a), -math.sin(a), .25 if not kiz else 1.2), (0, 0, 1), .36 if not kiz else .5, .1, al, .4, .1, 1, .3, .04, .3)
    if kiz: diken([(math.cos(a)*1.05, math.sin(a)*1.05, .5) for a in np.arange(8)/8*6.2832], [(math.cos(a), math.sin(a), .5) for a in np.arange(8)/8*6.2832], [1.25, .85]*4, [.12]*8, u, (0, 0), 6)
def t_mayin(f): _mayin(False)
def te_mayin(f): _mayin(True)
def t_cit(f):
    ts = tem('ts', 0xE0A468, .1, .4, 0xFFF0C8, isi=.16, koyu=.85, kat=.3, pury=.35); al = altn(); lc = tem('lc', 0x1450E0, .4, .2, 0xBFD8FF, isi=.2, kat=1, koyu=.85); g = alevm('g', (0xFFFFE0, 0xFFE050, 0xFFA008, 0xF86000), 0, .75, (0, 0, .55), .9); isk = nur('ik', 0xFFC028, .95)
    def kd(y0, y1, r0, r1, m): silindir((0, y0, 0), (0, y1, 0), r0*1.414, r1*1.414, m, 4, .04).rotation_euler.rotate_axis('Z', 0)
    kd(-2.0, 1.0, .5, .32, ts); kd(1.0, 1.45, .36, .04, al)
    for y, r in ((-1.95, .62), (-1.6, .56), (.9, .42)): kd(y-.1, y+.1, r, r*.97, al)
    kd(-2.35, -2.0, .2, .6, al); 
    for y, h in ((-1.1, .22), (-.55, .2), (0, .18), (.5, .15)): tas((0, y, .52-.06*(y+1.1)), h, lc, al, (1, 1, .5)) if h != .2 else kure((0, y, .5), h, isk, (.5, 1.3, .4))
    kure((0, 1.75, 0), .55, g); halka((0, 1.75, 0), .72, .08, al)
    for i in range(12): a = i/12*6.2832; yaprak((math.cos(a)*.74, 1.75+math.sin(a)*.74, 0), (math.cos(a), math.sin(a), 0), (0, 0, 1), .55 if i % 2 else .36, .13, al, .4, 0, 1, .25, .05, .4)
    for i in (-1, 1): yaprak((i*.4, -1.5, .1), (i*.7, 1, 0), (0, 0, 1), 1.5, .24, lc, .4, -.15, 1, .4, .05, .3); yaprak((i*.4, -1.65, .16), (i*1, .7, 0), (0, 0, 1), 1.2, .2, al, .4, -.1, 1, .4, .05, .3)
def t_sahte(f): y_sandik(f)
def te_sahte(f):
    od = tem('od', 0x8A2A14, .1, .35, 0xFFB070, isi=.14, koyu=.9); al = altn(.12); ag_ = tem('ag', 0xB01030, 0, .2, 0xFF7090, isi=.25, kat=1); kr = mat('ky', 0x240410, puruz=.6); ds = mat('dis', 'nokta', puruz=.2, kat=.9); isk = nur('isk', 0xFF3A10, .85)
    kutu((0, 0, -.45), (2.3, 1.5, .9), od); kutu((0, .0, .02), (2.1, 1.3, .1), kr, .02)
    for x in (-1.07, -.48, .48, 1.07): kutu((x, 0, -.45), (.22, 1.6, .98), al)
    kutu((0, 0, -.9), (2.44, 1.62, .13), al); kutu((0, -.72, 0), (2.4, .14, .14), al); [kutu((i*1.12, 0, 0), (.14, 1.55, .14), al) for i in (-1, 1)]
    q = np.random.default_rng(4)
    for i in range(9): x = -1.0+i*.25; L = .62-.12*(i % 2)+(.2 if i in (1, 7) else 0); boynuz([(x, -.72, .02), (x*1.02, -.86, L*.55), (x*.98, -.72, L)], .125, ds, uc=(0xE8C890, 0xFFFFFF))
    # dil
    boynuz([(0, .35, .05), (.05, -.45, .35), (-.12, -1.05, .2), (.25, -1.6, -.15), (.6, -1.7, .1)], .3, ag_, halka=9, uc=(0, 0))
    # açılmış kapak
    e = D.objects.new('kap', None); bpy.context.scene.collection.objects.link(e); K = []
    def yarim(x0, x1, r, m): n = 24; v = [(x, r*math.cos(a), r*.85*math.sin(a)) for x in (x0, x1) for a in np.linspace(0, math.pi, n)]; K.append(ag('y', v, [(i, i+1, n+i+1, n+i) for i in range(n-1)]+[tuple(range(n))[::-1], tuple(range(n, 2*n)), (0, n, 2*n-1, n-1)], m, kose=.03))
    yarim(-1.15, 1.15, .75, od); [yarim(x-.11, x+.11, .82, al) for x in (-1.07, -.48, .48, 1.07)]; K.append(kutu((0, 0, -.03), (2.1, 1.3, .08), kr, .02)); K.append(kutu((0, .1, -.06), (1.5, .7, .06), isk, .02))
    for i in range(8): x = -.93+i*.265; L = .6+.18*(i % 2); K.append(boynuz([(x, -.68, .0), (x, -.8, -L*.5), (x, -.68, -L)], .12, ds, uc=(0xE8C890, 0xFFFFFF)))
    for o in K: o.parent = e; o.location = A(o.location)+(0, -.75, 0)
    e.location = (0, .75, .2); e.rotation_euler = (-1.15, 0, 0)
    # kapağın üstünden bakan gözler: elmas bebekli, kızgın, altın kapaklı
    bpy.context.view_layer.update()
    for i in (-1, 1): goz((i*.52, .36, 1.76), (i*.15, -.6, 1), .27 if i < 0 else .22, 0xFFD820, 0xC07A20, 1.0, 'elmas', .4, (1.25, .95)); yaprak((i*.14, .5, 1.95), (i*1, .38, .22), (0, -.4, 1), .95, .15, al, .4, .05, 1, .3, .05, .4)
    don_(0, 'z', (-.12, 0))
_T = lambda g=4.7, kare=1, kay=(0, 0), egim=34: dict(egim=egim, kare=kare, px=260, genis=g, kaydir=kay, ana=1.75, isik=((1, .5, .2), (.4, .65, 1)), ornek=40)
AYAR = {'t_goktasi': _T(5.0, 6, (0, .55)), 't_mayin': _T(4.9, kay=(0, .1)), 'te_mayin': _T(5.6, kay=(0, .15)), 't_cit': _T(5.4, kay=(0, .1)), 't_sahte': _T(3.4, kay=(0, .1)), 'te_sahte': _T(4.4, kay=(0, .1)), 't_kaya': _T(5.0)}
