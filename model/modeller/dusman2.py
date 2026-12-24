"""Kızıl Kum düşmanları 2: mumya, iskelet, golem, golemcik, cin, testi, sfenks, camgöz, kurt, yengeç, semender, ruh.
Modeller yerel eksende kurulur (−y ön, z yukarı); bitir(e) hepsini kameraya doğru e° yatırır."""
from kit import *
import bmesh
from mathutils import Matrix
from scipy.interpolate import CubicSpline, PchipInterpolator
A = np.array; PI2 = 2*math.pi
def sn(f, k=0): return math.sin(PI2*(f+k))
# ---- yardımcılar ----
def TT(x, y, z): return Matrix.Translation((x, y, z))
def RR(e, a): return Matrix.Rotation(a, 4, e)
def PV(p, *m):  # p noktası çevresinde
    r = Matrix.Translation(p)
    for x in m: r = r @ x
    return r @ Matrix.Translation(-Vector(p))
def SS(k): return Matrix.Diagonal((k, k, k, 1)) if np.isscalar(k) else Matrix.Diagonal((*k, 1))
class G:
    """with G(M…): içeride kurulan parçaları birlikte taşı/döndür"""
    def __init__(s, *m): s.m = m
    def __enter__(s): s.o = {o.name for o in D.objects}; return s
    def __exit__(s, *_):
        M = Matrix.Identity(4)
        for m in s.m: M = M @ m
        for o in D.objects:
            if o.name not in s.o and o.type not in ('LIGHT', 'CAMERA'): o.matrix_basis = M @ o.matrix_basis
def bazalt(ad, renk, kenar, olcek):  # koyu taş, ince lav çatlağı (ışıma 1'i aşmaz)
    m = zirh(ad, renk, .1, .45, kenar, 0xFF5A00, olcek, .45)
    for n in m.node_tree.nodes:
        if n.type == 'MATH' and abs(n.inputs[1].default_value-1.7) < .01: n.inputs[1].default_value = 1
    return m
def bitir(e=32, olc=1, kay=(0, 0), don=0, yat=0):
    """kay: ekranda (x, yukarı) kaydırma; don: kendi ekseninde; yat: ekranda yana yatma"""
    M = TT(kay[0], kay[1]*.766, kay[1]*.643) @ RR('X', -math.radians(e)) @ RR('Y', yat) @ RR('Z', don) @ SS(olc)
    for o in D.objects:
        if o.type != 'CAMERA' and not (o.type == 'LIGHT' and o.data.type == 'AREA'): o.matrix_basis = M @ o.matrix_basis
def ara(uc, t): t = np.clip(A(t, float), 0, 1)[..., None]; return A(hx(uc[0]))*(1-t)+A(hx(uc[1]))*t
def ara3(uc, t): t = np.clip(A(t, float), 0, 1); return np.where((t < .5)[..., None], ara(uc[:2], t*2), ara(uc[1:], t*2-1))
def nurn(ad='nurn', guc=1.25):  # köşe renkli ışıma
    if ad in D.materials: return D.materials[ad]
    m = nur(ad, 0xFFFFFF, guc); n = m.node_tree; a = n.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'renk'; n.links.new(a.outputs[0], [x for x in n.nodes if x.type == 'EMISSION'][0].inputs[0]); return m
def isik(k, guc, renk, r=.1):  # model içi nokta ışık
    l = D.lights.new('n', 'POINT'); l.energy = guc; l.color = hx(renk); l.shadow_soft_size = r; o = D.objects.new('n', l); o.location = k; bpy.context.scene.collection.objects.link(o); return o
def egri(p, n): p = A(p, float); return CubicSpline(np.linspace(0, 1, len(p)), p)(np.linspace(0, 1, n)) if len(p) > 2 else p[0]+(p[1]-p[0])*np.linspace(0, 1, n)[:, None]
def serit(p, en, yan, m, uc=None, n=48, sivri=.6, burk=0, kalin=.014, kivir=.12, yirtik=1):
    """Savrulan kumaş şeridi: boyuna pileli, kenarı ve ucu yırtık"""
    c = egri(p, n); d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; v, R = [], []; K = 9; q = np.random.default_rng(int(abs(p[-1][0])*7+en*900)); y0 = q.uniform(-.13, .13, (n, 2))*yirtik; uz = q.uniform(-.55, .5, K)*yirtik
    for j in range(n):
        t = j/(n-1); y = A(yan, float); y = y-(y@d[j])*d[j]; y /= np.linalg.norm(y); z = np.cross(d[j], y); a = burk*t+.35*math.sin(t*5)*yirtik; y, z = y*math.cos(a)+z*math.sin(a), z*math.cos(a)-y*math.sin(a); w = en*(1-sivri*t**2)
        for h in range(K): u = h/(K-1)*2-1; e = 1+(y0[j, 0] if h == 0 else y0[j, 1] if h == K-1 else 0); v.append(c[j]+y*w*u*e+z*en*(kivir*(1-u*u)+.09*math.sin(u*7+t*3))+d[j]*max(0, t-.85)/.15*uz[h]*en*2.2); R.append(t)
    f = [(j*K+i, j*K+i+1, j*K+i+K+1, j*K+i+K) for j in range(n-1) for i in range(K-1)]; o = ag('serit', v, f, m, renk=ara(uc, R) if uc else None); q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = kalin; q.offset = 0; return o
def kusak(k, rx, ry, w, m, eg=(0, 0), eksen=(0, 0, 1), kabar=.25, kalin=.02, n=44):
    """Gövdeyi saran halka bant"""
    z = A(eksen, float); z /= np.linalg.norm(z); x = np.cross((0, 1, 0), z) if abs(z[1]) < .9 else A((1., 0, 0)); x /= np.linalg.norm(x); y = np.cross(z, x); v = []
    for i in range(n):
        a = i/n*PI2; c, s = math.cos(a), math.sin(a)
        for u in (-1, -.5, 0, .5, 1): v.append(A(k)+x*c*(rx+kabar*w*(1-u*u))+y*s*(ry+kabar*w*(1-u*u))+z*(u*w+eg[0]*c*rx+eg[1]*s*ry))
    f = [(i*5+j, (i+1) % n*5+j, (i+1) % n*5+j+1, i*5+j+1) for i in range(n) for j in range(4)]; o = ag('kusak', v, f, m); q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = kalin; q.offset = 1; return o
def sarili(a, b, r1, r2, n, m, m2, tohum=0):
    """Uzuv boyunca çapraz sargı"""
    q = np.random.default_rng(tohum); a, b = A(a, float), A(b, float)
    for j in range(n): t = (j+.5)/n; r = r1+(r2-r1)*t; kusak(a+(b-a)*t, r*1.04, r*1.04, np.linalg.norm(b-a)/n*.72, m if q.random() < .72 else m2, q.uniform(-.45, .45, 2), b-a, .2, .018, 28)
def helis(z0, z1, r0, r1, tur, faz, en, m, uc=None, us=1., eks=None, kalin=.025, basik=1., n=56, bas=.5, son=.5):
    """Girdap şeridi: z0'dan z1'e daralan/genişleyen sarmal bıçak"""
    v, R = [], []; eg = (r1-r0)/(z1-z0)
    for j in range(n+1):
        t = j/n; a = faz+tur*PI2*t; r = r0+(r1-r0)*t**us; z = z0+(z1-z0)*t; w = en*max(min(1, t/bas), .02)**.7*max(min(1, (1-t)/son), .02)**.7; o = eks(z) if eks else (0, 0)
        for u in (-1, -.5, 0, .5, 1): q = r+u*w*eg*.8+.25*w*(1-u*u); v.append((o[0]+q*math.cos(a), o[1]+q*math.sin(a)*basik, z+u*w)); R.append(t)
    f = [(j*5+i, j*5+i+1, j*5+i+6, j*5+i+5) for j in range(n) for i in range(4)]; o = ag('helis', v, f, m, renk=(ara3 if len(uc) == 3 else ara)(uc, R) if uc else None); q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = kalin; q.offset = 0; return o
def torna(p, m, n=64, renk=None, sec=None, kalin=0, nz=90):
    """Profil (r, z) döndürme; sec(açı, z) doğruysa yüzey kesilir. açı 0 = ön"""
    p = A(p, float); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; t /= t[-1]; q = PchipInterpolator(t, p)(np.linspace(0, 1, nz)); a = np.linspace(-math.pi, math.pi, n, endpoint=False); v = [(r*math.sin(w), -r*math.cos(w), z) for r, z in q for w in a]
    f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(nz-1) for i in range(n) if not (sec and sec(a[i]+math.pi/n, (q[j, 1]+q[j+1, 1])/2))]
    o = ag('torna', v, f, m, renk=renk(A(v), np.repeat(np.linspace(0, 1, nz), n)) if renk else None)
    if kalin: x = o.modifiers.new('k', 'SOLIDIFY'); x.thickness = kalin; x.offset = 1
    return o
def kaya(k, r, m, tohum, n=26, kose=.05, don=(0, 0, 0), kos=.55):
    """Köşeli kaya kütlesi"""
    q = np.random.default_rng(tohum); r = A([r]*3 if np.isscalar(r) else r, float); d = q.normal(0, 1, (n, 3)); d /= np.linalg.norm(d, axis=1)[:, None]; d = np.sign(d)*np.abs(d)**kos*q.uniform(.86, 1.06, (n, 1)); b = bmesh.new()
    for p in d*r: b.verts.new(p)
    h = bmesh.ops.convex_hull(b, input=b.verts); bmesh.ops.delete(b, geom=[x for x in set(h['geom_interior']+h['geom_unused']) if isinstance(x, bmesh.types.BMVert)], context='VERTS'); bmesh.ops.dissolve_limit(b, angle_limit=.22, verts=b.verts, edges=b.edges); me = D.meshes.new('kaya'); b.to_mesh(me); b.free()
    o = D.objects.new('kaya', me); bpy.context.scene.collection.objects.link(o); me.materials.append(m); o.location = k; o.rotation_euler = don; x = o.modifiers.new('b', 'BEVEL'); x.width = kose; x.segments = 2; x.limit_method = 'ANGLE'; x.angle_limit = .3; return o
def kris(k, yon, boy, r, m, uc, tohum=0, kenar=6, kok=.7):
    """Kristal: altıgen, eğik uçlu, köşeli"""
    q = np.random.default_rng(tohum); n = A(yon, float); n /= np.linalg.norm(n); a = np.cross(n, (.31, .22, .92)); a /= np.linalg.norm(a); b = np.cross(n, a); w0 = q.uniform(0, 6); v, c = [], []; k = A(k, float); g = q.uniform(.72, 1.15, kenar); T = q.uniform(.58, .76, kenar)
    for t, s in ((0, kok), (1, 1)):
        for i in range(kenar): w = w0+i/kenar*PI2; tt = T[i] if t else 0; v.append(k+n*boy*tt+(a*math.cos(w)+b*math.sin(w))*r*s*g[i]); c.append(tt)
    v.append(k+n*boy+(a*q.uniform(-.3, .3)+b*q.uniform(-.3, .3))*r); c.append(1); f = [(i, (i+1) % kenar, kenar+(i+1) % kenar, kenar+i) for i in range(kenar)]+[(kenar+i, kenar+(i+1) % kenar, 2*kenar) for i in range(kenar)]+[tuple(range(kenar))[::-1]]
    return ag('kris', v, f, m, yumusak=False, renk=ara(uc, c), kose=r*.07)
def plaka(n, kalin, m, kose=.02):
    """Önden (x, z) çizilmiş düz levha"""
    k = len(n); v = [(x, -kalin/2, z) for x, z in n]+[(x, kalin/2, z) for x, z in n]; return ag('plaka', v, [tuple(range(k)), tuple(range(k, 2*k))[::-1]]+[(j, j+k, (j+1) % k+k, (j+1) % k) for j in range(k)], m, yumusak=False, kose=kose)
def alev(k, yon, boy, en, uc, faz=0, dal=.25, m=None, n=22, bas=.25, yan=(1, 0, 0)):
    """Alev/ruh dili: kökte açık, uçta koyu"""
    y = A(yon, float); y /= np.linalg.norm(y); x = A(yan, float); x -= (x@y)*y; x /= np.linalg.norm(x); z = np.cross(x, y); v, R = [], []
    for j in range(n+1):
        t = j/n; w = en*(math.sin(min(t/bas, 1)*math.pi/2)*.6+.4)*(1-t**1.5)**.9+.001; o = dal*boy*t*math.sin(PI2*(t*.9-faz)); c = A(k)+y*boy*t+x*o+z*o*.3
        for i in range(8): a = i/8*PI2; v.append(c+x*w*math.cos(a)+z*w*.45*math.sin(a)); R.append(t)
    f = [(j*8+i, j*8+(i+1) % 8, (j+1)*8+(i+1) % 8, (j+1)*8+i) for j in range(n) for i in range(8)]; o = ag('alev', v, f, m or nurn(), renk=(ara3 if len(uc) == 3 else ara)(uc, R)); o.visible_shadow = False; return o
def simsek(a, b, r, m, tohum, n=9, sap=.16, dal=1):
    """Zikzak şimşek"""
    q = np.random.default_rng(tohum); a, b = A(a, float), A(b, float); L = np.linalg.norm(b-a); p = a+(b-a)*np.linspace(0, 1, n)[:, None]; p[1:-1] += q.normal(0, sap*L*.5, (n-2, 3))*(1, .4, 1); v, f = [], []
    for j in range(n):
        w = r*(1-.75*j/(n-1))
        for i in range(5): h = i/5*PI2; v.append(p[j]+(w*math.cos(h), w*math.sin(h), w*math.cos(h)*.3))
    f = [(j*5+i, j*5+(i+1) % 5, (j+1)*5+(i+1) % 5, (j+1)*5+i) for j in range(n-1) for i in range(5)]; ag('simsek', v, f, m, yumusak=False)
    if dal: simsek(p[n//2], p[n//2]+(b-a)*.35+q.normal(0, .22*L, 3)*(1, .3, 1), r*.6, m, tohum+77, 5, sap, 0)
def yuz(k, en, boy, m, kizgin=.5, burun=1., agiz=1., dolgu=.75, cene=.5, renk=None, elmacik=1., nu=60, nv=80):
    """Kabartma insan/maske yüzü, −y'ye bakar. Döner: P(u, v) → nokta (v: çene 0, alın 1)"""
    W = PchipInterpolator([0, .06, .15, .32, .6, .84, 1], [cene*.45, cene*.75, cene, .84, 1, .96, .62])
    def H(u, v):
        g = lambda a, b, c, d: np.exp(-((u-a)/c)**2-((v-b)/d)**2); au = np.abs(u); ky = .7+kizgin*.13*(au-.35)
        h = dolgu*np.clip(1-np.abs(u)**2.4, 0, 1)**.6*(.72+.28*np.sin(np.pi*np.clip(v*.92+.06, 0, 1)))
        n = np.clip((.72-v)/.3, 0, 1); h = h+burun*.3*np.exp(-(u/(.085+.09*n))**2)*n**.7*(v > .36)*np.clip((v-.36)/.05, 0, 1)
        h = h+.17*np.exp(-((v-ky)/.045)**2)*(au < .95)*np.exp(-((au-.4)/.42)**4)-.2*(g(.42, .6, .2, .055)+g(-.42, .6, .2, .055))+elmacik*.13*(g(.56, .47, .2, .08)+g(-.56, .47, .2, .08))-.1*(g(.5, .28, .18, .12)+g(-.5, .28, .18, .12))
        return h+agiz*(.1*g(0, .265, .24, .025)+.12*g(0, .205, .2, .028)-.09*g(0, .235, .3, .012))+.14*g(0, .08, .22, .06)
    def P(u, v, on=0): return A((k[0]+en*float(W(np.clip(v, 0, 1)))*u, k[1]-en*(float(H(A(u, float), A(v, float)))+on), k[2]+boy*(v-.5)))
    U, V = np.meshgrid(np.linspace(-1, 1, nu), np.linspace(0, 1, nv)); h = H(U*.999, V); v = np.stack([k[0]+en*W(V)*U, k[1]-en*h, k[2]+boy*(V-.5)], -1).reshape(-1, 3); f = [(j*nu+i, j*nu+i+1, (j+1)*nu+i+1, (j+1)*nu+i) for j in range(nv-1) for i in range(nu-1)]
    o = ag('yuz', v, f, m, renk=renk(U.ravel(), V.ravel()) if callable(renk) else (np.tile(hx(renk), (len(v), 1)) if renk is not None else None)); q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = .04; q.offset = -1; return P
def gz(k, r, renk, i, kapak=0x2A2230, acik=1., yon=(.35, -1, .12)): return goz(k, (i*yon[0], yon[1], yon[2]), r, renk, kapak, acik)
def el(k, yon, ust, r, m, i, n=4, uc=(0x2A1C16, 0xE8D3A2), ac=.5, boy=1.):
    """Pençeli el: kıvrık parmaklar"""
    y = A(yon, float); y /= np.linalg.norm(y); z = A(ust, float); z -= (z@y)*y; z /= np.linalg.norm(z); x = np.cross(y, z); k = A(k, float)
    for j in range(n): a = ((j/(n-1))-.5)*2*ac; d = y*math.cos(a)+x*math.sin(a); b = k+d*r*.6; boynuz([b, b+d*r*.9*boy+z*r*.35, b+d*r*1.9*boy-z*r*.1, b+d*r*2.3*boy-z*r*.75], r*.3, m, 10, uc=uc)
    d = -x*i*.9+y*.45; b = k+d*r*.4; boynuz([b, b+d*r*.8+z*r*.2, b+d*r*1.3+y*r*.4-z*r*.4], r*.28, m, 10, uc=uc)

# ==== 1 · Mumya ====
def d_mumya(f):
    s = sn(f); m = malzeme(); bz = zirh('bez', 0xE4CF9C, 0, .8, 0xFFF8E0, None, 3, 0); b2 = zirh('bez2', 0xB08C58, 0, .85, 0xE8CF9A, None, 3, 0); lp = zirh('lap', 0x1C62B8, .4, .22, 0x9AD8FF, None, 3, 1); IS = 0x20FFD0; q = np.random.default_rng(3)
    g = Govde().elips((0, .02, .5), (.5, .32, .5), 0x4A3524, .15).boru((0, .05, .2), (0, .1, -.55), .3, .16, 0x4A3524, .15).elips((0, .02, 1.45), (.42, .4, .5), 0x4A3524, .1)
    K = lambda i: [(i*.52, 0, .78), (i*(1.0+.03*s), -.12, .42), (i*(1.12+.04*s), -.72, .72+.07*sn(f, .1*i))]
    for i in (-1, 1): a = K(i); g.yol(a, [.17, .125, .09], 0x4A3524, .05)
    g.kur('g', mat('koyu', 'nokta', puruz=.7), ((-1.4, -1, -.8), (1.4, .6, 2.1)), 90)
    for j in range(9): z = .95-.17*j; r = np.interp(z, [-.6, -.1, .3, .75, 1], [.17, .27, .43, .52, .3]); kusak((0, .03, z), r*1.03, r*.7+.03, .105, bz if j % 3 else b2, (q.uniform(-.28, .28), q.uniform(-.2, .2)), kabar=.35)
    for j in range(7): z = 1.95-.14*j; r = math.sqrt(max(.05, 1-((z-1.45)/.56)**2)); kusak((0, .04, z), .45*r, .42*r, .09, bz if j % 3 != 1 else b2, (q.uniform(-.2, .2), q.uniform(.1, .5)), kabar=.35)
    for i in (-1, 1):
        a = K(i); sarili(a[0], a[1], .19, .145, 5, bz, b2, 5+i); sarili(a[1], a[2], .145, .11, 6, bz, b2, 9+i); el(a[2], (i*.12, -.55, .75), (0, -.8, .5), .15, m['dis'], i, 4, (0x7A5A34, 0xFFF0C8), .55)
        # sırttan savrulan uzun şeritler
        for j, (x, z, w) in enumerate(((1.75, 1.8, .2), (2.0, 1.0, .17), (1.8, .05, .19))):
            h = lambda t: .17*math.sin(PI2*(t*1.1-f+j*.27+(.5 if i < 0 else 0))); serit([(i*.25, .3, .75-.12*j), (i*x*.4, .45, .75+(z-.75)*.3+h(.3)), (i*x*.72, .4, .75+(z-.75)*.75+h(.62)), (i*x, .3, z+h(1.))], w, (0, .35, 1), bz if j != 1 else b2, burk=i*.7, sivri=.5)
    for j in range(7):  # kuyruk şeritleri
        x = (j-3)/3; h = lambda t: .2*t*math.sin(PI2*(t*1.0-f+j*.21)); serit([(x*.18, .08-.03*(j % 2), -.38), (x*.36+h(.35), .1, -.85), (x*.6+h(.7), .12, -1.3), (x*.72+h(1)*1.4, .1, -1.95+.35*abs(x))], .17, (1, .25, 0), bz if j % 2 else b2, burk=1.3*x, sivri=.55)
    for j in range(11): a = (j/10-.5)*2.7; yaprak((math.sin(a)*.3, -.13-.1*math.cos(a), 1.02), (math.sin(a)*1.15, -.35*math.cos(a), -.75*math.cos(a)-.12), (math.sin(a)*.4, -1, .5), .52, .1, m['altin'] if j % 2 else lp, .3, .1, .8, .6, .035, .3)
    with G(PV((0, 0, 1.2), RR('X', .05*s), RR('Z', .1*sn(f, .25)))):
        P = yuz((0, -.18, 1.4), .47, 1.2, m['altin'], .9, 1., 1., .7, .5)
        for i in (-1, 1): yaprak(P(i*.12, .69, .03), (i, 0, .42), (0, -1, .1), .42, .05, lp, .5, .1, .9, .4, .03, 0); yaprak(P(i*.95, .82), (i*.42, .1, -1), (i*.7, -1, 0), 1.0, .13, m['altin'], .4, .05, .9, .3, .04, .4); yaprak(P(i*.62, .9), (i*.45, .3, 1), (i*.3, -1, .2), .42, .13, lp, .4, .2, .9, .35, .035, .3)
        tas_goz(P(.4, .6, -.05), (.4, -1, .1), .1, 0x1C78E0, m['altin'], .22)
        # maskenin kırık yanı: çapraz sargılar, aralığında yanan göz
        yanan_goz(P(-.42, .59, .0), (-.4, -1, .1), .125, IS, (1.25, .85), .3)
        for j, (v0, v1, w, on) in enumerate(((.86, .7, .06, .1), (.42, .56, .065, .12), (.3, .38, .06, .08), (.98, .86, .06, .06))): serit([P(-1.02, v0, -.1), P(-.72, v0*.7+v1*.3, on*.7), P(-.35, v0*.35+v1*.65, on), P(.02, v1, on+.1 if v1 < .7 else on), P(.14, v1+.02, -.1)], w, (0, 0, 1), bz if j % 2 else b2, sivri=.1, kivir=.4, n=24)
        yaprak(P(0, .8, -.02), (0, .25, 1), (0, -1, .3), .62, .17, m['altin'], .5, .25, .9, .35, .04, .5); boynuz([P(0, .82, .05), P(0, .92, .3), P(0, 1.08, .32), P(0, 1.12, .55)], .07, m['altin']); yaprak(P(0, .06, -.02), (0, -.15, -1), (0, -1, 0), .5, .085, lp, .6, -.1, 1.3, .6, .04, .3)
    bitir(30, .98, (0, .02))

# ==== 2 · Kemik Muhafız ====
def d_iskelet(f):
    s = sn(f); m = malzeme(); KE = (0xF6E6C0, 0xD8BE8C); q = np.random.default_rng(5); kd = zirh('kem', 0xF0DDB4, 0, .45, 0xFFFFFF, None, 3, .3); kz = zirh('kzl', 0xC01C1C, .15, .5, 0xFF9A80, None, 3, .5); kum = zirh('kum', 0xE8A850, 0, .8, 0xFFE0A0, None, 3, 0); KN = mat('kn', 'nokta', puruz=.45, kat=.3, kabart=('gurultu', 14, .4))
    # göğüs kafesi + omurga
    for j in range(5):
        z = .88-.17*j; w = .5-.035*abs(j-1.4)
        for i in (-1, 1): boynuz([(0, .28, z+.05), (i*w*.85, .2, z+.04), (i*w, -.12, z-.05), (i*.1, -.42, z-.12)], .068, KN, 10, uc=(0xD8BE8C, 0xFFF2D0))
    for j in range(11): z = .95-.17*j; o = (.03*sn(f, j*.09)*j*.35, .24-.012*j); kaya((o[0], o[1], z), (.12-.006*j, .1, .065), kd, j, kose=.02); boynuz([(o[0], o[1], z), (o[0], o[1]-.2 if j > 5 else o[1]+.2, z-.05)], .05, KN, 8, uc=KE)
    yaprak((0, -.36, .95), (0, -.12, -1), (0, -1, .2), .75, .1, kd, .4, .05, .8, .3, .04, .3); kure((0, .02, .55), .13, nur('yur', 0x70D0FF))
    for i in (-1, 1):
        boynuz([(0, -.28, 1.0), (i*.35, -.25, 1.06), (i*.68, -.02, 1.0)], .06, KN, 10, uc=KE)
        for j in range(3): yaprak((i*(.5+.05*j), -.02, 1.12-.13*j), (i*1, -.15, .15-.42*j), (i*.4, -.6, 1), .56, .26, m['bronz'] if j != 1 else kz, .5, .35, .8, .4, .045, .25)
    # miğferli kafatası
    with G(PV((0, 0, 1.1), RR('X', .06*s), RR('Z', .12*sn(f, .2))), TT(0, -.14, -.08), PV((0, 0, 1.4), SS(1.22))):
        g = Govde().elips((0, .05, 1.52), (.36, .38, .36), 0xF4E4BE, .06).elips((0, -.18, 1.3), (.25, .2, .2), 0xF0DCB0, .08).elips((0, -.22, 1.04), (.17, .15, .09), 0xE4CC9A, .05)
        for i in (-1, 1): g.elips((i*.22, -.2, 1.3), (.11, .13, .07), 0xF6E8C6, .05).boru((i*.27, -.02, 1.3), (i*.17, -.2, 1.02), .06, .06, 0xE4CC9A, .05)
        for i in (-1, 1): g.oy((i*.145, -.35, 1.43), (.105, .2, .085), .03)
        g.oy((0, -.42, 1.28), (.05, .12, .06), .03).oy((0, -.4, 1.115), (.16, .1, .022), .02); yk = lambda v, nn, c: np.where((((np.abs(v[:, 0])-.145)/.11)**2+((v[:, 2]-1.43)/.09)**2 < 1)[:, None] & (v[:, 1] < 0)[:, None], A(hx(0x140806)), c); g.kur('kafa', KN, ((-.6, -.6, .8), (.6, .6, 2)), 100, yk)
        diken([(x*.052, -.375+.6*(x*.052)**2, z) for z in (1.165, 1.075) for x in (-2.5, -1.5, -.5, .5, 1.5, 2.5)], [(0, -.15, -1)]*6+[(0, -.15, 1)]*6, [.085]*12, [.028]*12, m['dis'], (0xE8D8B0, 0xFFFFFF))
        for i in (-1, 1): yanan_goz((i*.145, -.25, 1.425), (i*.25, -1, .1), .085, 0x58C8FF, (1, .85), .4); yaprak((i*.3, -.16, 1.62), (i*.02, -.25, -1), (i*1, -.65, 0), .72, .15, m['bronz'], .3, .06, .7, .5, .04, .2)
        torna([(.41, 1.5), (.43, 1.6), (.4, 1.75), (.28, 1.93), (.1, 2.03), (.02, 2.12)], m['bronz'], 40, kalin=.03, nz=30); kusak((0, 0, 1.55), .43, .43, .055, m['altin'], (0, .06), kabar=.4); yaprak((0, -.41, 1.68), (0, -.16, -1), (0, -1, .1), .44, .055, m['altin'], .6, 0, .8, .3, .04, .6)
        for j in range(13): a = (j/12-.5)*2.9; yaprak((math.sin(a)*.27, .06, 1.72+.24*math.cos(a)), (math.sin(a), .12+.12*sn(f, .06*j), math.cos(a)+.1), (0, -1, .15), .62+.16*math.cos(a), .085, kz, .35, .15, 1, .55, .035, .3)
        for i in (-1, 1): boynuz([(i*.38, -.08, 1.62), (i*.7, -.18, 1.6), (i*.88, -.3, 1.85)], .085, KN, uc=(0x9A7040, 0xFFF4D4), halka=6)
    # kılıç kolu (sağ) ve kopeş
    sv = .16*s
    with G(PV((.7, 0, .98), RR('Y', -sv))):
        g = Govde().yol([(.7, 0, .98), (1.1, -.12, .62)], [.07, .055], 0xF0DCB0, .04).elips((.7, 0, .98), (.11, .11, .11), 0xF6E8C6, .05).elips((1.1, -.12, .62), (.1, .1, .1), 0xF6E8C6, .05).boru((1.1, -.12, .62), (1.3, -.5, .95), .06, .05, 0xF0DCB0, .04).elips((1.32, -.54, .98), (.12, .12, .12), 0xF0DCB0, .04); g.kur('kol', KN, ((.5, -.8, .4), (1.6, .3, 1.3)), 80); kusak((1.24, -.4, .86), .085, .085, .09, m['altin'], eksen=(.2, -.38, .33))
        with G(TT(1.33, -.58, .98), RR('Y', .22), SS(1.08)):
            t = np.linspace(0, 1, 26); a = -.95+2.75*t; cx, cz, R = .02, 1.02, .42; dis = [(cx+R*math.cos(w-.75), cz+R*1.1*math.sin(w-.75)) for w in a]; ic = [(cx+(R-.2*math.sin(math.pi*min(1, u*.92+.08))**.7)*math.cos(w-.75), cz+(R-.2*math.sin(math.pi*min(1, u*.92+.08))**.7)*1.1*math.sin(w-.75)) for u, w in zip(t, a)][::-1]
            cl = zirh('cl', 0xB8C4D0, 1, .16, 0xFFFFFF); plaka([(-.05, .1), (.05, .1), (.06, .62)]+dis+ic+[(-.06, .62)], .05, cl, .016); silindir((0, 0, -.32), (0, 0, .16), .045, .045, kz, 12); silindir((0, 0, .1), (0, 0, .2), .11, .08, m['altin'], 12); kaya((0, 0, -.36), .075, m['altin'], 2, kose=.01)
    # kalkan kolu (sol)
    g = Govde().yol([(-.7, 0, .98), (-1.02, -.1, .55), (-1.0, -.5, .35)], [.07, .055, .05], 0xF0DCB0, .04).elips((-.7, 0, .98), (.11, .11, .11), 0xF6E8C6, .05).elips((-1.02, -.1, .55), (.1, .1, .1), 0xF6E8C6, .05); g.kur('kol2', KN, ((-1.3, -.8, .1), (-.4, .3, 1.3)), 70)
    with G(TT(-1.08, -.72, .28+.05*sn(f, .3)), RR('Z', -.22), RR('Y', .08)):
        n = 40; plaka([(.5*math.sin(w)*(1-.12*math.cos(w)), .78*math.cos(w)) for w in np.linspace(0, PI2, n, endpoint=False)][::-1], .06, kz, .02)
        for j in range(14): w = j/14*PI2; d = (math.sin(w), math.cos(w)); yaprak((d[0]*.12, -.06, d[1]*.2), (d[0]*.62, -.0, d[1]*.95), (0, -1, 0), .62 if abs(d[1]) < .5 else .85, .1, kd, .4, .06, 1, .55, .035, .25)
        g = Govde().elips((0, -.12, .08), (.2, .14, .2), 0xF4E4BE, .05).elips((0, -.14, -.12), (.12, .1, .12), 0xF0DCB0, .05).oy((.08, -.25, .08), (.06, .11, .05), .02).oy((-.08, -.25, .08), (.06, .11, .05), .02); g.kur('kk', KN, ((-.35, -.35, -.35), (.35, .1, .35)), 50, lambda v, nn, c: np.where((((np.abs(v[:, 0])-.08)/.06)**2+((v[:, 2]-.08)/.05)**2 < 1)[:, None], A(hx(0x140806)), c))
        for i in (-1, 1): boynuz([(i*.16, -.12, .18), (i*.36, -.2, .28), (i*.36, -.28, .52)], .06, KN, uc=(0x9A7040, 0xFFF4D4))
    # kum girdabı
    ek = lambda z: (.1*math.sin(z*2.2-PI2*f)*max(0, -z-.3), .1)
    for j in range(7): helis(-1.95, -.28, .05, .74, 1.15, PI2*(j/7+f*2/7), .15, kum, us=1.25, eks=ek, bas=.4, son=.35)
    torna([(.02, -1.9), (.12, -1.5), (.3, -.95), (.42, -.6), (.3, -.45)], zirh('kum2', 0xB06A28, 0, .8, 0xE8B060, None, 3, 0), 32, nz=30)
    for j in range(26): a = q.uniform(0, PI2)+PI2*f*(1 if j % 2 else 2); z = q.uniform(-1.7, -.3); r = .2+.75*(z+1.9)/1.6*q.uniform(.9, 1.25); kaya((r*math.cos(a), r*math.sin(a)*.8, z), q.uniform(.02, .05), kum, j, 10, .004)
    bitir(28, .96, (-.05, -.03))

# ==== 3 · Kum Golemi ====
def d_golem(f):
    s = sn(f); m = malzeme(); ts = bazalt('tas', 0x3A2A34, 0x7A5A68, 1.7); tk = zirh('tas2', 0x34242F, .1, .55, 0x644A58, None, 3, .3); kor = nur('kr', 0xFF5A00, 1); b = lambda k: .05*sn(f, k)
    kaya((0, .1, .42), (.4, .2, .4), tk, 98, 20, .03); kure((0, -.02, .42), .24, kor); isik((0, -.3, .45), 9, 0xFF5A00)
    for i in (-1, 1):
        kaya((i*(.465+.02*s), -.05, .72+b(.1)), (.5, .42, .42), ts, 11+i, 30, .06, (0, i*.12, i*.1)); kaya((i*(.27+.015*s), -.02, .1+b(.3)), (.3, .34, .2), tk, 21+i, 22, .05)
        yaprak((i*.2, -.5, .98+b(.1)), (i, -.02, .08), (0, -1, .6), .62, .13, m['bronz'], .3, .1, .9, .4, .04, .3)
        kaya((i*1.12, .05, 1.12+b(.25)), (.44, .42, .38), ts, 31+i, 28, .06, (0, i*.35, 0)); kure((i*1.2, -.02, .62), .15, kor)
        kaya((i*1.26, -.05, .5+b(.4)), (.24, .26, .24), tk, 41+i, 20, .04)
        with G(TT(i*(1.36+.03*s), -.5, -.14+.13*sn(f, .5 if i > 0 else 0)), RR('Y', i*.1)):
            kaya((0, .1, 0), (.48, .42, .42), ts, 51+i, 28, .06)
            for j in range(4): kaya(((j-1.5)*.24, -.38, -.1+.02*(j % 2)), (.125, .19, .24), tk, 61+j, 16, .035)
            kaya((-i*.46, -.18, .02), (.13, .22, .15), tk, 70, 16, .035); t3 = mat('tas3', 'nokta', puruz=.4, kat=.4)
            for j in range(4): kris(((j-1.5)*.23, -.42, .16), (0, -.9, .45), .24, .085, t3, (0x8A5A30, 0xFFE0A0), j, 5)
    kaya((0, .0, -.38+b(.55)), (.34, .3, .2), ts, 81, 22, .05); kure((0, 0, -.12), .16, kor); kaya((.05*s, 0, -.82+b(.7)), (.22, .2, .17), tk, 82, 20, .04); kaya((.09*sn(f, .1), 0, -1.2+b(.85)), (.13, .12, .13), ts, 83, 18, .03); kaya((.13*sn(f, .2), 0, -1.48+b(1)), (.07, .07, .09), tk, 84, 16, .02)
    with G(TT(0, -.38, 1.32+b(.05)), RR('X', .05*s), SS(1.12)):
        kure((0, .12, .0), .2, kor); kaya((0, .02, .3), (.38, .34, .2), ts, 91, 28, .045); kaya((0, -.02, -.19), (.31, .32, .13), ts, 92, 24, .04); kaya((0, .06, .06), (.32, .26, .14), tk, 97, 24, .03)
        for i in (-1, 1): yaprak((i*.02, -.35, .17), (i, .1, .34), (0, -1, .5), .48, .12, m['bronz'], .4, .1, .9, .35, .045, .4); boynuz([(i*.3, .05, .4), (i*.52, .02, .55), (i*.58, -.05, .85)], .11, m['boynuz'], 6, uc=(0x4A2C30, 0xFFD890))
        v = [(-.36, .09), (-.2, .03), (-.1, .075), (0, -.03), (.1, .075), (.2, .03), (.36, .09)]; g = Govde()
        g.yol([(x, -.24+.35*x*x, z) for x, z in v], [.02, .05, .035, .055, .035, .05, .02], 0xFFC040, .02).yol([(0, -.24, -.03), (.03, -.26, -.12)], [.04, .012], 0xFF7010, .02); g.kur('yarik', nurn(), ((-.45, -.4, -.2), (.45, 0, .2)), 60)
        for j in range(5): kris(((j-2)*.1, -.3+.02*abs(j-2), -.13), (0, -.2, 1), .13, .045, D.materials['tas3'], (0xE0A860, 0xFFF0C8), j, 5)
        yaprak((0, -.32, .28), (0, .15, 1), (0, -1, .3), .42, .12, m['bronz'], .5, .2, .9, .3, .04, .4)
    q = np.random.default_rng(6)
    for j in range(12): a = PI2*(j/12+f/12); kaya((1.0*math.cos(a), .75*math.sin(a), -.55+.2*math.sin(3*a)), .07, ts if j % 2 else tk, 100, 12, .012, (a, 2*a, 0))
    bitir(30, .98, (0, -.02))

# ==== 4 · Kum Yavrusu ====
def d_golemcik(f):
    s = sn(f); m = malzeme(); ts = bazalt('tasy', 0x3E2C40, 0x7E6088, 2.2); tk = zirh('tasy2', 0x34263A, .1, .5, 0x665070, None, 3, .3); IS = 0xFF5A00
    kure((0, .12, .1), .7, nur('ic', 0xFF5A00, 1)); no = 1+.035*s
    for j in range(9): a = j/9*PI2+.17; R = .8*no; x, z = math.cos(a), math.sin(a); kaya((x*R*1.05, -.1, .1+z*R*.95), (.34, .42, .35), ts if j % 2 else tk, 200+j, 24, .05, (0, -a, 0))
    kaya((0, .5, .1), (.8, .4, .75), tk, 230, 30, .06)
    with G(PV((0, -.2, .1), RR('Z', .2*sn(f, .1)), RR('X', .08*sn(f, .35)))): goz((0, -.5, .1), (0, -1, .1), .42, 0xFFC020, 0x8A5A40, 2.3, 'yuvarlak', 0, (1, 1), 1.7, 1.15)
    for i in (-1, 1): yaprak((i*.8, -.5, .66+.05*s), (-i, -.12, .02), (0, -1, .5), .84, .22, ts, .6, -.05, .7, .3, .1, .3)
    for i in (-1, 1):
        boynuz([(i*.42, .05, .82), (i*.72, 0, 1.12), (i*.7, -.12, 1.55)], .19, m['boynuz'], 6, uc=(0x4A3040, 0xFFE0A0))
        with G(TT(i*(1.3+.05*s), -.42, -.3+.2*sn(f, 0 if i > 0 else .5)), RR('Y', i*.25*s)):
            kaya((0, 0, 0), (.27, .26, .25), ts, 240+i, 22, .04)
            for j in range(3): kaya(((j-1)*.17, -.25, -.06), (.09, .13, .15), tk, 245+j, 14, .025)
    t3 = mat('tas3', 'nokta', puruz=.4, kat=.4)
    for j in range(3): kris(((j-1)*.24, .15, .92-.05*abs(j-1)), ((j-1)*.35, .1, 1), .5-.12*abs(j-1), .12, t3, (0x8A4A20, 0xFFD070), 3+j, 5)
    for j, (r, z) in enumerate(((.2, -1.0), (.14, -1.3), (.085, -1.52))): kaya((.1*sn(f, .12*j)*(j+1)*.6, .05, z+.04*sn(f, .2*j)), r, ts if j % 2 else tk, 250+j, 18, .03)
    for j in range(7): a = PI2*(j/7+f/7); kaya((1.18*math.cos(a), .9*math.sin(a), .2+.2*math.sin(a*2)), .07, ts, 260, 12, .012, (a, a, 0))
    bitir(26, 1.12, (0, -.03))

# ==== 5 · Duman Cini ====
def d_cin(f):
    s = sn(f); m = malzeme(); T0, T1, T2 = 0x3E6CF0, 0x5A8CFF, 0x7A3CE8; ten = mat('cinten', 'nokta', puruz=.34, kat=.5, isima=.18, kabart=('gurultu', 9, .25)); al = m['altin']; dm = mat('duman', 'nokta', puruz=.6, isima=.45, kabart=('gurultu', 4, .8)); nf = 1+.03*s
    g = Govde().elips((0, .05, .78), (.6*nf, .33*nf, .42), T1, .15).elips((0, .05, .3), (.4, .28, .34), T0, .15).elips((0, .05, 1.2), (.2, .19, .2), T0, .1)
    for i in (-1, 1): g.elips((i*.24, -.2*nf, .86), (.28, .17, .2), T1, .07).elips((i*.68, .02, .95), (.27, .25, .26), T1, .1); [g.elips((i*.1, -.24, .42-.15*j), (.1, .05, .075), T1, .05) for j in range(3)]
    g.kur('g', ten, ((-1.1, -.7, -.2), (1.1, .5, 1.5)), 110)
    # kavuşmuş kollar
    for i, (z, y, ez) in ((1, (.5, -.52, .34)), (-1, (.36, -.4, .3))):
        g = Govde().yol([(i*.76, .0, .9), (i*.84, -.24, .55), (i*.76, -.42, ez)], [.21, .2, .17], T1, .08).yol([(i*.76, -.42, ez), (i*.2, y-.08, z-.04), (-i*.38, y+.02, z+.06)], [.18, .17, .115], T1, .08).elips((-i*.52, y+.02, z+.1), (.17, .11, .12), T1, .05)
        for j in range(4): g.boru((-i*.56, y-.06, z+.2-.07*j), (-i*.74, y+.06, z+.19-.07*j), .045, .035, T1, .03)
        g.kur('kol%d' % i, ten, ((-1.2, -.9, 0), (1.2, .4, 1.25)), 110); e = A((-i*.58, .1, .1)); kusak((-i*.24, y-.02, z+.03), .15, .15, .11, al, eksen=e, kabar=.3, kalin=.04); kusak((i*.8, -.1, .74), .21, .21, .07, al, eksen=(i*.1, -.25, -.35), kabar=.3, kalin=.04)
        kure((i*.84, -.32, .76), .05, cam('yakut', 0xFF3A90, .5))
    for j in range(9): a = (j/8-.5)*2.5; yaprak((math.sin(a)*.24, -.1-.12*math.cos(a), 1.16), (math.sin(a)*1.2, -.4*math.cos(a), -.55*math.cos(a)-.15), (math.sin(a)*.4, -1, .6), .42, .1, al, .3, .15, .8, .5, .035, .3)
    kure((0, -.42, .9), .085, cam('yakut2', 0xFF3A90, .5), (1, .6, 1.3)); kusak((0, .05, .12), .4, .29, .09, al, (0, -.12), kabar=.35, kalin=.04); kaya((0, -.27, .06), (.13, .05, .13), al, 3, 14, .02)
    # baş
    with G(PV((0, 0, 1.2), RR('X', .05*s), RR('Z', .1*sn(f, .2))), PV((0, 0, 1.3), SS(1.12))):
        g = Govde().elips((0, .03, 1.62), (.35, .36, .42), T1, .08).elips((0, -.05, 1.35), (.24, .24, .2), T1, .1); g.kur('kafa', ten, ((-.6, -.6, 1), (.6, .6, 2.2)), 70)
        P = yuz((0, -.13, 1.58), .37, .92, ten, 1., 1.1, 1.1, .72, .42, lambda u, v: ara((T0, 0x7AB0FF), .35+.65*v))
        for i in (-1, 1):
            goz(P(i*.42, .6, -.05), (i*.35, -1, .1), .1, 0xCDEBFF, 0x2A3AA8, .95, 'yok', .55, (1.45, .75), .9); alev(P(i*.72, .63, .03), (i*1, -.1, .5+.1*s), .42, .06, (0xE8F8FF, 0x60B0FF, 0x7A3CE8), f+i*.2, .15)
            yaprak(P(i*.1, .69, .05), (i, -.05, .5), (0, -1, .2), .4, .055, zirh('kas', 0x2A1C70, .2, .4, 0x8A90FF, None, 3, .5), .7, .15, .9, .35, .05, 0); yaprak((i*.33, .0, 1.55), (i*1, .2, .55), (i*.2, -1, .2), .55, .12, ten2 if 0 else zirh('kulak', 0x5A8CFF, .1, .4, 0xA0C8FF, None, 3, .5), -.3, .1, 1, .3, .04, 0); kusak((i*.42, -.06, 1.36), .085, .085, .022, al, eksen=(1, .3, 0), kabar=.8, n=24)
            boynuz([(i*.2, -.12, 1.92), (i*.42, -.18, 2.12), (i*.4, -.28, 2.4)], .1, al, halka=7); yaprak(P(i*.12, .33, .03), (i*1, .0, -.45), (0, -1, 0), .3, .035, zirh('biyik', 0x2A1C70, .2, .4, 0x8A90FF, None, 3, .5), .8, -.35, 1, .3, .03, 0)
        boynuz([P(0, .06, -.05), P(0, -.08, .12), P(0, -.3, .1), P(0, -.42, .35)], .11, zirh('biyik', 0x2A1C70, .2, .4, 0x8A90FF, None, 3, .5)); kusak(P(0, -.12, .1), .09, .09, .03, al, n=20)
        kusak((0, .06, 2.0), .13, .13, .06, al, kabar=.6, kalin=.03); w = lambda t: .16*math.sin(PI2*(t-f)); serit([(0, .06, 2.0), (.08+w(.3), .1, 2.32), (.36+w(.6), .15, 2.5), (.72+w(1), .2, 2.32)], .13, (0, 1, .3), zirh('biyik', 0x2A1C70, .2, .4, 0x8A90FF, None, 3, .5), sivri=.95, kalin=.12, kivir=.6, yirtik=0)
    # duman sarmalı
    t = np.linspace(0, 1, 34); X = .62*t**.8*np.sin(t*7.2-PI2*f*0+.5*np.sin(PI2*(f-t)))*(1-.25*t); n = np.c_[X, .06-.35*np.sin(t*5)*t, .12-2.0*t]; r = (.4*(1-t)**.75+.02)*(1+.12*np.sin(PI2*(t*3-f*1))); g = Govde()
    for j in range(33): g.p.append(None); g.p.pop(); g.boru(n[j], n[j+1], r[j], r[j+1], [0x3E6CF0, 0x4A5CF0, 0x6A48EC, 0x8A3CE0, 0xB04CE8, 0xE070F0][min(5, int(t[j]*6))], .05)
    def sus(v, nn, c):
        j = np.argmin(((v[:, None, 2]-n[None, :, 2])**2+(v[:, None, 0]-n[None, :, 0])**2), 1); a = np.arctan2(v[:, 1]-n[j, 1], v[:, 0]-n[j, 0]); k = np.sin(a*2+v[:, 2]*9+PI2*f*2)[:, None]; return np.clip(c*(1+.45*k)+.12*np.maximum(k, 0), 0, 1)
    g.kur('kuyruk', dm, ((-1.1, -.8, -2.1), (1.1, .8, .5)), 130, sus)
    for j in range(9):
        k = 3+j*3; yn = 1 if j % 2 else -1; boynuz([n[k]+(yn*r[k]*.6, -.1, 0), n[k]+(yn*(r[k]+.28), -.12, .06+.05*sn(f, j*.2)), n[k]+(yn*(r[k]+.4), -.1, .3), n[k]+(yn*(r[k]+.22), -.12, .4+.05*sn(f, j*.2))], .11-.006*j, dm, uc=(0x5A50F0, 0xE8A0FF))
    bitir(26, .93, (0, -.05))

# ==== 6 · Lanetli Testi ====
def d_testi(f):
    s = sn(f); m = malzeme(); RU = 0x30FF9A; tr = mat('testi', 'nokta', puruz=.42, kat=.35, kabart=('gurultu', 16, .35)); q = np.random.default_rng(4); pr = [(.02, -1.42), (.2, -1.38), (.17, -1.22), (.3, -1.05), (.72, -.45), (.95, .12), (.9, .5), (.62, .86), (.36, 1.02), (.3, 1.25), (.42, 1.42)]
    di = [.12*abs(((k*.5) % 1)*2-1)+.05*math.sin(k*2.3) for k in range(40)]
    def agiz(a, z):  # dişli ağız çatlağı + üstünde göz çatlağı
        x = a/.98
        if abs(x) < 1 and -.62+.16*x*x*2.2-.09*abs((x*4.5) % 1*2-1) < z < -.18+.34*x*x+.09*abs((x*4.5+.4) % 1*2-1)-.05: return True
        u = a/.5; return abs(u) < 1 and abs(z-.42-.1*u) < .3*(1-abs(u)**1.3)+.03*math.sin(a*31)
    def boya(v, t):
        z = v[:, 2]; a = np.arctan2(v[:, 0], -v[:, 1]); c = np.tile(A(hx(0xD8602C)), (len(v), 1)); K, S, B = A(hx(0x2A1218)), A(hx(0xF8D890)), A(hx(0x18908C))
        for z0, z1, r in ((.74, .8, K), (-.84, -.78, K), (-1.0, -.94, S), (1.0, 1.06, S), (1.34, 1.5, K), (-1.5, -1.2, K), (.86, .92, S)): c[(z > z0) & (z < z1)] = r
        k = (z > .66) & (z < .74) & ((a*6/math.pi) % 1 < .5); c[k] = K; u = (a*9/math.pi) % 1; k = (z < -.8) & (z > -1.2) & (z+1.2 < .4*(1-abs(u*2-1))); c[k] = K; k = (z > 1.06) & (z < 1.34) & ((a*7/math.pi) % 1 < .5); c[k] = B; return c
    with G(RR('Y', .09*s), RR('Z', .12*sn(f, .25))):
        torna(pr, tr, 220, boya, agiz, .07, 200); torna([(max(r-.13, .02), z) for r, z in pr[:-1]]+[(.3, 1.36)], mat('icis', 0x08241C, puruz=.9), 48, nz=40)
        isik((0, -1.15, -.3), 22, RU); isik((0, -.2, 1.75), 25, RU)
        # dişler
        for ust in (0, 1):
            for j in range(9):
                x = (j-4)/4.6; a = x*.98; z = (-.2+.34*x*x) if ust else (-.6+.35*x*x); R = np.interp(z, [-1.05, -.45, .12], [.3, .72, .95])-.02; L = (.3-.13*abs(x))*(1.15 if j % 2 == ust else .8); k = A((R*math.sin(a), -R*math.cos(a), z+(.05 if ust else -.05))); n = (math.sin(a)*.3, -math.cos(a)*.3, -1 if ust else 1); boynuz([k, k+A(n)*L*.5+(0, -.03, 0), k+A(n)*L*A((.2, .2, 1))], .075, m['dis'], 10, uc=(0xC8B070, 0xFFFFF0))
        goz((.0, -.79, .43), (0, -1, .16), .3, RU, 0x5A2418, 1.7, 'yildiz', 0, (1.15, .92), 1.4, 1.2)
        # çatlak ışığı
        for j, (a, z, b, w) in enumerate(((.52, .5, 1.0, .72), (-.5, .36, -.95, .6), (.9, -.25, 1.35, -.02), (-.9, -.25, -1.3, -.5), (.1, .7, .22, .98), (-.5, -.62, -.62, -1.0), (.45, -.6, .7, -.95))):
            p = []
            for k in range(7): t = k/6; aa = a+(b-a)*t+(.05 if k % 2 else -.05); z_ = z+(w-z)*t; R = float(PchipInterpolator([-1.05, -.45, .12, .5, .86, 1.02], [.3, .72, .95, .9, .62, .36])(z_))+.065; p.append((R*math.sin(aa), -R*math.cos(aa), z_))
            Govde().yol(p, np.linspace(.035, .008, 7), RU, .01).kur('ct', nur('ru', 0x60FFB0), (A(p).min(0)-.08, A(p).max(0)+.08), 40)
        for i in (-1, 1):  # kulplar + altın halka
            g = Govde().yol(egri([(i*.36, .02, 1.2), (i*.78, .02, 1.36), (i*1.08, .02, 1.0), (i*.84, .02, .58)], 12), [.085]*12, 0x2A1218, .02); g.kur('kulp', tr, ((-1.3, -.2, .4), (1.3, .25, 1.6)), 90); kusak((i*1.0, .02, 1.2), .1, .1, .05, m['altin'], eksen=(i*.5, 0, -.7), kabar=.4, kalin=.03, n=24)
        torna([(.4, 1.36), (.5, 1.42), (.48, 1.5), (.36, 1.5)], m['altin'], 48, nz=12)
        # ağızdan taşan ruh
        for j in range(7): x = (j-3)/3; alev((x*.24, .05*(j % 2)-.02, 1.32), (x*.75, 0, 1), .95-.35*abs(x)+.1*sn(f, j*.3), .17, (0xF0FFE0, 0x40FFA0, 0x0A9C8C), f+j*.23, .2)
    for j in range(8): a = PI2*(j/8+f/8); k = (1.28*math.cos(a), .9*math.sin(a), -.75+.22*math.sin(a*2)); kaya(k, (.13, .05, .11), zirh('kirik', 0xD8602C, 0, .5, 0xFFB080, None, 3, .3), 300, 9, .012, (a*2, a, 0))
    for i in (-1, 1): boynuz([(i*.12, .0, -1.35), (i*.25+.1*s, 0, -1.6), (i*.05-.1*s, 0, -1.85), (i*.2, 0, -2.0)], .08, nurn(), uc=(0x60FFB0, 0x0A8C80))
    bitir(24, .93, (0, .0))

# ==== 7 · Taş Sfenks ====
def d_sfenks(f):
    s = sn(f); m = malzeme(); ts = zirh('ktas', 0xD8D2C4, .02, .6, 0xFFFFFF, None, 3, .15); td = zirh('ktas2', 0x9A9488, .02, .7, 0xE8E4D8, None, 3, .1); lp = zirh('lap', 0x1450C8, .4, .2, 0x8AC8FF, None, 3, 1); al = m['altin']; gv = mat('sfg', 'nokta', puruz=.6, kabart=('gurultu', 12, .5)); C, C2 = 0xD8D2C4, 0xB0A898
    g = Govde().elips((0, .1, .25), (.55, .5, .55), C, .15).elips((0, .9, .1), (.44, .75, .42), C2, .2).elips((0, 1.45, .1), (.5, .42, .45), C, .15)
    for i in (-1, 1):
        w = .06*sn(f, .25*i); g.elips((i*.42, .0, .1), (.27, .32, .4), C, .1).yol([(i*.46, -.05, -.05), (i*.55, -.35, -.35), (i*.52, -.85+w, -.5)], [.23, .18, .155], C, .08).elips((i*.52, -1.0+w, -.52), (.22, .27, .15), C, .06)
        for j in range(3): g.elips((i*.52+(j-1)*.13, -1.2+w+.03*abs(j-1), -.54), (.075, .12, .1), C, .03)
        g.yol([(i*.45, 1.4, 0), (i*.72, 1.2, -.4), (i*.72, .9-w, -.62)], [.28, .2, .13], C2, .08).elips((i*.74, .72-w, -.64), (.17, .24, .12), C2, .05)
    g.kur('g', gv, ((-1.2, -1.5, -.9), (1.2, 2, 1)), 130)
    for i in (-1, 1):
        w = .06*sn(f, .25*i)
        for j in range(3): boynuz([(i*.52+(j-1)*.13, -1.27+w, -.52), (i*.52+(j-1)*.135, -1.42+w, -.55), (i*.52+(j-1)*.135, -1.44+w, -.66)], .05, al)
        kusak((i*.535, -.6+w*.6, -.44), .19, .19, .08, al, eksen=(0, -1, -.25), kabar=.3, kalin=.035); kusak((i*.535, -.45+w*.4, -.4), .195, .195, .04, lp, eksen=(0, -1, -.3), kabar=.3, kalin=.03)
        # kanat: üç kat taş tüy
        with G(PV((i*.42, .35, .5), RR('Y', -i*(.12+.3*s)))):
            for kat, (n, L0, en, mm, mu) in enumerate(((9, 1.62, .17, ts, lp), (8, 1.05, .16, lp, al), (6, .62, .15, al, None))):
                for j in range(n):
                    t = j/(n-1); a = -.55+1.75*t; k = A((i*(.4+.62*min(1, t*1.4)), .4-.09*kat, .5+.42*min(1, t*1.4)-.02*kat)); d = A((i*math.cos(a), .1, math.sin(a))); yaprak(k, d, (0, -1, .35), L0*(.66+.42*t), en, mm if (j % 2 or kat) else td, .25, .12, 1.1, .55, .045, .3)
                    if kat == 0: yaprak(k+d*L0*(.66+.42*t)*.6+(0, -.045, .015), d, (0, -1, .35), L0*(.66+.42*t)*.42, en*.62, lp, .25, .12, 1.1, .4, .03, .3)
            boynuz([(i*.35, .3, .45), (i*.75, .3, .78), (i*1.1, .3, 1.05), (i*1.32, .28, 1.35)], .14, al, halka=8)
    boynuz([(0, 1.75, .1), (-.5, 2.0, .3), (-.8+.12*s, 1.9, .85), (-.55+.2*s, 1.8, 1.3)], .1, gv, uc=(0xB0A898, 0xD8D2C4))
    for j in range(9): a = (j/8-.5)*2.4; yaprak((math.sin(a)*.32, -.28-.14*math.cos(a), .72), (math.sin(a)*1.15, -.5*math.cos(a), -.8*math.cos(a)-.1), (math.sin(a)*.4, -1, .4), .6, .125, al if j % 2 else lp, .3, .12, .8, .6, .04, .3)
    # firavun başı
    with G(PV((0, 0, .8), RR('X', .05*s), RR('Z', .1*sn(f, .2))), PV((0, -.2, 1.0), SS(1.18))):
        P = yuz((0, -.38, 1.28), .37, .94, ts, .45, 1., 1., .72, .52)
        def bas_(v, t): return np.where((np.sin(v[:, 2]*34+np.abs(v[:, 0])*9) > 0)[:, None], A(hx(0xF0B030)), A(hx(0x1450C8)))
        nm = mat('nemes', 'nokta', metal=.75, puruz=.26, kat=.6); g = Govde().elips((0, -.02, 1.5), (.45, .42, .42), 0xF0B030, .08)
        for i in (-1, 1): g.yol([(i*.36, -.06, 1.55), (i*.6, -.08, 1.2), (i*.52, -.24, .78), (i*.4, -.42, .42)], [.2, .19, .17, .09], 0xF0B030, .08)
        g.boru((0, .3, 1.4), (0, .45, .8), .22, .12, 0xF0B030, .1); g.kur('nemes', nm, ((-.95, -.7, .2), (.95, .7, 2.05)), 130, lambda v, nn, c: np.where((np.sin((v[:, 2]*1.0-np.abs(v[:, 0])*.35)*40) > .1)[:, None], A(hx(0xF4B83A)), A(hx(0x1244B8))))
        kusak((0, -.1, 1.68), .41, .41, .06, al, (0, .12), kabar=.4, kalin=.04)
        for i in (-1, 1): tas_goz(P(i*.42, .6, -.05), (i*.35, -1, .1), .092, 0x1C6CF0, al, .16)
        boynuz([(0, -.5, 1.62), (0, -.72, 1.72), (0, -.6, 1.92), (0, -.78, 2.1)], .085, al); yaprak((0, -.6, 1.78), (0, .0, 1), (0, -1, .1), .34, .12, lp, .5, .1, .8, .45, .04, .3); yaprak(P(0, .06, -.03), (0, -.25, -1), (0, -1, 0), .5, .09, al, .7, -.12, 1.4, .7, .05, .3)
    bitir(28, .93, (0, -.12))

# ==== 8 · Cam Göz ====
def d_camgoz(f):
    s = sn(f); m = malzeme(); B = mat('cg', 'nokta', puruz=.06, kat=1, isima=.3); B2 = mat('cg2', 'nokta', puruz=.04, kat=1, isima=.5); UC = (0x6A7A08, 0xF8FF9A); q = np.random.default_rng(7)
    
    # arkadan fışkıran kristal taç
    for kat, (n, L0, r, y, R) in enumerate(((11, 1.15, .17, .35, .62), (9, .8, .16, .12, .68))):
        for j in range(n): a = j/n*PI2+.28*kat+.3; L = L0*q.uniform(.75, 1.15)*(1+.06*sn(f, j*.37)); d = (math.cos(a), .25-.3*kat, math.sin(a)); kris((d[0]*R, y, d[2]*R), d, L, r*q.uniform(.8, 1.15), B, UC, 20*kat+j)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=.98, location=(0, .12, 0)); o = bpy.context.object; o.data.materials.append(mat('cgk', 0xB8C828, puruz=.08, kat=1, isima=.12)); x = o.modifiers.new('b', 'BEVEL'); x.width = .02; x.segments = 2
    # katmanlı kristal iris (hep oyuncuya bakar, hafif gezinir)
    with G(RR('Z', .16*sn(f, .1)), RR('X', .1*sn(f, .35))):
        torna_ = lambda r0, y0, r1, y1, n, c0, c1, w, boy: [kris((r0*math.cos(a), y0, r0*math.sin(a)), ((r1-r0)*math.cos(a), y1-y0, (r1-r0)*math.sin(a)), boy, w, B2, (c0, c1), j+n, 4, .8) for j in range(n) for a in (j/n*PI2+w,)]
        kure((0, -.55, 0), .64, mat('cgkara', 0x140E02, puruz=.15, kat=1), (1, .5, 1))
        torna_(.7, -.62, .2, -.95, 18, 0x5A5A04, 0xF0F040, .085, .42); torna_(.46, -.82, .1, -1.0, 13, 0xC86A08, 0xFFE060, .06, .3)
        goz((0, -.93, 0), (0, -1, .03), .25, 0xFFC21A, 0xC8D030, 5, 'halka', 0, (1, 1), 3.4, 1.15)
        for j in range(16): a = j/16*PI2; yaprak((.93*math.cos(a), -.42, .93*math.sin(a)), (-math.cos(a), -.55, -math.sin(a)), (math.cos(a)*.3, -1, math.sin(a)*.3), .42, .19, m['altin'] if j % 2 else zirh('cgp', 0xD8E040, .3, .12, 0xFFFFE0, None, 3, 1), .3, .1, .9, .3, .05, .3)
    for i in (1, -1): yaprak((i*.98, -.5, .72), (-i, -.35, -.3+.06*s), (0, -1, .7), 1.05, .3, zirh('cgp', 0xD8E040, .3, .12, 0xFFFFE0, None, 3, 1), .5, .05, .8, .3, .07, .4)
    # çevrede dönen cam kıymıkları: iki eğik halka
    for h, (n, R, eg, yon) in enumerate(((8, 1.72, .42, 1), (7, 1.5, -.55, -1))):
        with G(RR('Y', eg), RR('X', .5)):
            for j in range(n): a = yon*PI2*(j/n+f/n); k = (R*math.cos(a), R*math.sin(a), 0); kris(k, (-math.sin(a)*yon, math.cos(a)*yon, .25), .56, .1, B2, (0xE8F060, 0xFFFFE8), 5, 4, .3)
    bitir(36, .98, (0, 0))

# ==== 9 · Ayaz Kurdu ====
def d_kurt(f):
    s = sn(f); m = malzeme(); B = mat('buz', 'nokta', puruz=.07, kat=1, isima=.28); UC = (0x1858C8, 0xE8FAFF); K0, K1, K2 = 0x5C86C8, 0xA8D0F8, 0xF4FBFF; q = np.random.default_rng(8); km = kilmat(); po = mat('post', 'nokta', puruz=.5, kat=.2, isima=.08); zb = zirh('zb', 0x88C0F8, .3, .15, 0xFFFFFF, None, 3, 1)
    with G(RR('Z', -.5)):  # gövde yana savrulur, baş oyuncuya bakar
        g = Govde().elips((0, .35, .1), (.45, .62, .48), K1, .2).elips((0, 1.05, .05), (.3, .5, .32), K0, .2).elips((0, 1.55, .08), (.34, .36, .36), K1, .15); st = .16*s
        for i in (-1, 1):
            k = st*i; g.yol([(i*.32, .1, .0), (i*.44, -.35-k, -.3), (i*.4, -.75-k, -.25), (i*.4, -.98-k, -.5)], [.2, .13, .095, .085], K1, .08).elips((i*.4, -1.08-k, -.56), (.13, .17, .09), K2, .05); g.yol([(i*.27, 1.55, 0), (i*.46, 1.45+k, -.42), (i*.4, 1.95+k, -.62), (i*.4, 2.05+k, -.9)], [.23, .14, .08, .065], K0, .08).elips((i*.4, 1.98+k, -.98), (.1, .14, .07), K2, .05)
        g.kur('g', po, ((-.9, -1.5, -1.2), (.9, 2.4, .8)), 130); kil(g, km, 9000, .13, .007, lambda v, n: v[:, 2] > -.4, (0, .9, -.1), sert=.3)
        for i in (-1, 1):
            for j in range(3): boynuz([(i*.4+(j-1)*.08, -1.2-st*i, -.56), (i*.4+(j-1)*.085, -1.38-st*i, -.6), (i*.4+(j-1)*.085, -1.42-st*i, -.7)], .035, B, uc=UC)
            for j in range(3): kris((i*.42, .1+.16*j, .15), (i*1, .5, .2+.2*j), .55-.1*j, .1, B, UC, 40+j)
        for j in range(9): kris((q.normal(0, .06), .25+j*.19, .55-.03*j), (q.normal(0, .25), .75, .9), .62-.035*j, .115-.004*j, B, UC, 60+j)
        # kristal kuyruk
        tk = egri([(0, 1.8, .15), (.1+.15*s, 2.15, .45), (.3+.3*s, 2.25, .95), (.15+.45*s, 2.1, 1.45)], 12)
        for j in range(12):
            for h in range(3): a = h*2.1+j; d = tk[min(j+1, 11)]-tk[max(j-1, 0)]; kris(tk[j], d/np.linalg.norm(d)+A((math.cos(a), math.sin(a), 0))*.45, .5*(.7+.5*math.sin(j/11*2.8)), .1, B, UC, j*3+h)
    with G(TT(0, -.55, .55), RR('X', .07*s), RR('Z', .1*sn(f, .2)), SS(1.16)):
        # yele: üç kat iri buz kıymığı
        for kat, (n, L0, r, y, R) in enumerate(((13, 1.12, .15, .5, .38), (12, .85, .14, .3, .4), (11, .55, .12, .1, .4))):
            for j in range(n):
                a = -.75+(math.pi+1.5)*j/(n-1); d = (math.cos(a), .75-.12*kat, math.sin(a)*.95+.12); kris((math.cos(a)*R, y, math.sin(a)*R), d, L0*q.uniform(.82, 1.18)*(1+.05*sn(f, j*.21)), r*q.uniform(.85, 1.15), B, UC if kat else (0x1040A8, 0x90D8FF), 80+20*kat+j)
        g = Govde().elips((0, .05, .08), (.4, .42, .38), K1, .1).elips((0, -.38, .0), (.23, .42, .19), K2, .12).elips((0, -.74, .02), (.13, .13, .11), K2, .06).boru((0, -.1, -.22), (0, -.62, -.34), .14, .085, K1, .06)
        for i in (-1, 1): g.elips((i*.27, -.12, -.08), (.16, .22, .17), K2, .1).elips((i*.17, -.3, .22), (.12, .14, .07), K1, .06)
        g.oy((0, -.6, -.17), (.13, .4, .055), .04); g.kur('kafa', po, ((-.7, -1, -.6), (.7, .6, .7)), 110); kil(g, km, 7000, .1, .006, lambda v, n: v[:, 1] > -.35, (0, .9, .15), sert=.3); kure((0, -.86, .07), .07, mat('burun', 0x101830, puruz=.15, kat=1), (1.25, .8, .8))
        diken([(i*x, y, -.1) for i in (-1, 1) for x, y in ((.09, -.74), (.13, -.62), (.15, -.5), (.16, -.38))], [(0, -.05, -1)]*8, [.24, .12, .12, .1]*2, [.036, .026, .026, .024]*2, m['dis'], (0xE8F4FF, 0xFFFFFF)); diken([(i*x, y, -.25) for i in (-1, 1) for x, y in ((.06, -.64), (.09, -.52), (.1, -.4))], [(0, -.05, 1)]*6, [.16, .1, .09]*2, [.03, .024, .022]*2, m['dis'], (0xE8F4FF, 0xFFFFFF))
        yaprak((0, .02, .42), (0, -1, -.42), (0, -.4, 1), .68, .1, zb, .5, .05, .9, .3, .05, .4)
        for i in (-1, 1):
            goz((i*.2, -.36, .17), (i*.55, -1, .3), .085, 0x58C0FF, 0x5078B8, .8, 'nokta', .75, (1.25, .9), .9, 1.1); yaprak((i*.05, -.42, .27), (i, .3, .5), (0, -.8, 1), .42, .085, zb, .5, .05, .9, .35, .05, .3)
            yaprak((i*.2, -.02, .34), (i*.42, .15, 1), (i*.25, -1, .2), .56, .17, zirh('kk', 0x5C86C8, .1, .4, 0xE0F4FF, None, 3, .4), -.4, -.05, .9, .3, .05, 0); yaprak((i*.21, -.07, .38), (i*.42, .15, 1), (i*.25, -1, .2), .42, .09, zirh('kk2', 0x2A3C88, .1, .5, 0x88A8E8, None, 3, .4), -.3, -.05, .9, .3, .03, 0)
    bitir(33, .93, (0, .0))

# ==== 10 · Tuz Yengeci ====
def d_yengec(f):
    s = sn(f); m = malzeme(); B = mat('tuz', 'nokta', puruz=.12, kat=1, isima=.22); UC = (0xE85A6A, 0xFFF4F0); kb = zirh('kabuk', 0xF07868, .15, .28, 0xFFF0E8, None, 3, .8); kd = zirh('kabuk2', 0xA02C48, .3, .28, 0xFFB0A8, None, 3, .8); q = np.random.default_rng(12); bz = m['bronz']; TN = mat('tn', 'nokta', puruz=.3, kat=.7, kabart=('gurultu', 16, .4))
    g = Govde().elips((0, .2, .05), (1.0, .68, .38), 0xD84C5C, .15).elips((0, -.3, -.05), (.62, .34, .28), 0xA83048, .15); g.kur('g', TN, ((-1.3, -.9, -.6), (1.3, 1.1, .7)), 80)
    # kabuk plakaları: geniş yelpaze
    for kat, (n, L0, en, z, mm) in enumerate(((9, .95, .3, .2, kd), (7, .75, .27, .34, kb))):
        for j in range(n): a = (j/(n-1)-.5)*3.5; yaprak((math.sin(a)*.32, .25+.12*math.cos(a), z), (math.sin(a)*1.2, math.cos(a)*.8, -.12), (math.sin(a)*.3, 0, 1), L0*(1+.12*abs(math.sin(a))), en, mm, .35, .22, .7, .6, .06, .3)
    for i in (-1, 0, 1): yaprak((i*.3, -.05, .42), (i*.55, -1, -.32), (0, -.2, 1), .72, .28, kb if i else bz, .45, .25, .75, .45, .06, .3)
    for i in (-1, 1): boynuz([(i*.72, -.2, .22), (i*1.0, -.5, .28), (i*1.05, -.8, .5)], .1, TN, uc=(0xD84C5C, 0xFFF4F0), halka=4)
    # sırtta tuz kristali kümesi
    for j in range(24):
        a = q.uniform(0, PI2); r = .62*q.uniform(0, 1)**.6; x, y = r*math.cos(a)*1.15, .38+r*math.sin(a)*.7; h = (1.25-1.05*r)*q.uniform(.8, 1.15)*(1+.04*sn(f, j*.17)); kris((x, y, .38), (x*.85, (y-.1)*.5, 1), h, .16*q.uniform(.7, 1.1), B, UC, 400+j)
    # yüz: çene plakaları, kısa kristal sap ucunda gözler
    for i in (-1, 1):
        k = A((i*(.27+.02*s), -.66, .5+.03*sn(f, .2*i))); kris((i*.2, -.38, .24), k-A((i*.2, -.38, .24)), .5, .13, B, UC, 470+i, 6, 1.0); goz(k+A((0, -.12, .06)), (i*.25, -1, .2), .125, 0xFFD848, 0xA02C48, 1.1, 'yatay', .3, (1.25, .85), 1.0, 1.15); yaprak(k+A((-i*.12, -.06, .18)), (i, .1, .35), (0, -.6, 1), .42, .1, kb, .6, .15, .9, .4, .05, .2)
        boynuz([(i*.24, -.58, .05), (i*.34, -.84, -.12), (i*.12, -.98, -.28)], .11, TN, uc=(0xA83048, 0xFFF0E0)); boynuz([(i*.1, -.6, .0), (i*.13, -.8, -.16), (i*.03, -.88, -.32)], .07, TN, uc=(0xA83048, 0xFFF0E0))
        # arkaya savrulan zırhlı yüzgeç bacaklar (böcek bacağı değil)
        for j in range(3): w = .12*sn(f, .16*j+(.5 if i > 0 else 0)); yaprak((i*(.72-.08*j), .15+.32*j, -.08), (i*1, .12+.45*j, -.42+w), (0, -.35, 1), .98-.1*j, .17, kd if j % 2 else kb, .5, .45, .9, .35, .06, .3); kris((i*(1.42-.12*j), .28+.62*j, -.42+w*.8), (i*.8, .25+.4*j, -.7), .4, .07, B, UC, 480+j, 5)
        # dev kıskaç
        ac = .16+.16*sn(f, 0 if i > 0 else .5)
        g = Govde().yol([(i*.75, -.25, .05), (i*1.25, -.35, -.05), (i*1.48, -.62, .12)], [.2, .17, .2], 0xD84C5C, .1); g.kur('kol', TN, ((-1.8, -1, -.4), (1.8, .1, .5)), 90); kusak((i*1.2, -.34, -.03), .2, .2, .07, bz, eksen=(1, -.2*i, 0), kabar=.4, kalin=.04)
        with G(TT(i*1.48, -.66, .2), RR('Y', i*.12), SS(1.1)):
            g = Govde().elips((0, 0, .22), (.36, .24, .36), 0xE8606C, .1); g.kur('el', TN, ((-.5, -.4, -.3), (.5, .4, .7)), 50); yaprak((0, -.22, -.12), (0, -.05, 1), (0, -1, .15), .78, .3, kb, .5, .2, .7, .5, .06, .3)
            for yn, ag_ in ((i, ac), (-i, ac*.6)):  # dış çene büyük, iç çene küçük
                b_ = 1 if yn == i else .82
                with G(PV((yn*.18, 0, .42), RR('Y', yn*ag_))):
                    boynuz([(yn*.18, 0, .35), (yn*.46*b_, -.05, .72*b_), (yn*.38*b_, -.1, 1.18*b_), (-yn*.02, -.12, 1.42*b_)], .24*b_, TN, 18, uc=(0xE8606C, 0xFFF6F0)); yaprak((yn*.3, -.2, .42), (yn*.32, -.05, 1), (yn*.5, -1, .1), .82*b_, .17, kd, .5, .1, 1, .35, .05, .3)
                    for j in range(4): t = j/4; kris((yn*(.3-.02*j)*b_, -.08, (.62+.17*j)*b_), (-yn, -.05, .25), .24-.03*j, .065, B, UC, 500+j, 5)
    bitir(40, .88, (0, -.06))

# ==== 11 · Kor Semenderi ====
def d_semender(f):
    s = sn(f); m = malzeme(); K0, K1 = 0x6A1010, 0xA81C10; ALV = (0xFFF080, 0xFF8A10, 0xE02000); dr = zirh('kabuklav', 'nokta', .25, .35, 0xFFA060, 0xFFA020, 2.6, .5) if 0 else zirh('lavderi', 0x9A1A10, .25, .35, 0xFF9050, 0xFFB020, 3.0, .6); ob = zirh('ob', 0x2E1A20, .5, .22, 0xFFB890, None, 3, 1); al = m['bronz']
    t = np.linspace(0, 1, 30); X = lambda t: (.12+.62*t)*math.sin(t*7.0-PI2*f)*min(1, t*2.5); n = A([(X(u), -.55+2.7*u-.0*u, .1-.12*u+.35*max(0, u-.6)) for u in t]); r = np.interp(t, [0, .1, .28, .45, .6, .8, 1], [.24, .33, .4, .32, .2, .11, .02]); g = Govde().yol(n, r, K1, .03)
    ay = []
    for i in (-1, 1):
        for h, (u, L) in enumerate(((.12, 1.0), (.42, .92))):
            k = n[int(u*29)]; w = .2*sn(f, (0 if (i > 0) == (h == 0) else .5)); d = A((i*.86, -.32+w if h == 0 else .22+w, -.05)); a = k+A((i*.2, 0, 0)); b = a+A((i*.45, (.18 if h == 0 else -.1)+w*.4, .08))*L; c = b+A((i*.28, -.42+w, -.16))*L; g.yol([a, b, c], [.19, .135, .1], K1, .07).elips(c, (.13, .14, .08), K0, .05); ay.append((c, i, h))
    g.kur('g', dr, ((-1.6, -1.2, -.6), (1.6, 2.4, .8)), 150)
    for c, i, h in ay:
        for j in range(4): a = -math.pi/2+(j-1.5)*.5+i*.35; d = A((math.cos(a), math.sin(a), 0)); boynuz([c+d*.06, c+d*.22+(0, 0, .05), c+d*.36-(0, 0, .08)], .05, m['dis'], uc=(0x3A1010, 0xFFD890))
    # sırt plakaları + alev yelesi
    for j in range(1, 24):
        u = j/29; k = n[j]; d = n[j+1]-n[j-1]; d = d/np.linalg.norm(d); R = r[j]; yaprak(k+A((0, 0, R*.8)), d+A((0, 0, .3)), (0, -.2, 1), .34*(1-.4*u), R*.62, ob if j % 2 else al, .4, .1, .8, .4, .04, .35)
    for j in range(1, 27):
        k = n[j]; R = r[j]; L = (.95 if j < 14 else .8)*math.sin(min(1, (j+3)/12)*math.pi/2)*(1-.45*(j/27)**2)*(1+.18*sn(f, j*.31))
        for yn in ((-1, 1) if j < 13 else (0,)): alev(k+A((yn*R*.45, .03*yn, R*.72)), (yn*.38+.1*math.sin(j), .55, 1), L*(1 if j % 2 else .74), .115, ALV, f+j*.23+yn*.1, .22)
    for j in range(5): alev(n[29], ((j-2)*.4, .8, .6), .62-.08*abs(j-2), .1, ALV, f+j*.2, .2)
    # baş: yassı, geniş, lav ağızlı
    with G(TT(*(n[0]+A((0, -.12, .12)))), RR('Z', .14*sn(f, .1)), SS(1.28)):
        g = Govde().elips((0, -.1, .02), (.42, .4, .2), K1, .1).elips((0, -.46, -.02), (.29, .32, .13), K1, .12); g.kur('kafa', dr, ((-.7, -1, -.4), (.7, .5, .5)), 80); g = Govde().elips((0, -.3, -.2), (.34, .44, .09), K0, .08); g.kur('cene', dr, ((-.6, -.9, -.4), (.6, .3, 0)), 50); kure((0, -.42, -.12), .3, nur('lavag', 0xFF8A18), (.95, 1.1, .16))
        yaprak((0, .12, .22), (0, -1, -.22), (0, -.1, 1), .88, .13, ob, .5, .08, .8, .35, .05, .4); diken([(x*.3, -.76+.62*(x*1.02)**2*.6, -.05) for x in np.linspace(-1, 1, 10)], [(x*.2, -.35, -1) for x in np.linspace(-1, 1, 10)], [.14]*10, [.03]*10, m['dis'], (0xFFD890, 0xFFFFF0))
        for i in (-1, 1):
            goz((i*.27, -.27, .19), (i*.6, -1, .75), .125, 0xFF6A08, 0x7A1410, 1.7, 'catal', .25, (1.15, 1), .18, 1.25); yaprak((i*.12, -.42, .2), (i*.62, .8, .3), (i*.2, -.2, 1), .62, .1, ob, .6, .1, .9, .35, .05, .3)
            for j in range(3): boynuz([(i*(.34-.03*j), .02+.1*j, .06+.06*j), (i*(.66-.08*j), .18+.12*j, .14+.1*j), (i*(.8-.1*j), .48+.12*j, .24+.14*j)], .085, m['boynuz'], uc=(0x3A1010, 0xFFC060), halka=4)
            boynuz([(i*.06, -.74, .04), (i*.08, -.86, .1), (i*.1, -.86, .2)], .04, m['boynuz'], uc=(0x3A1010, 0xFFC060))
    bitir(6, .93, (0, -.68))

# ==== 12 · Fırtına Ruhu ====
def d_ruh(f):
    s = sn(f); m = malzeme(); q = np.random.default_rng(3); kare = int(round(f*6)) % 6; mo = mat('firt', 'nokta', puruz=.35, kat=.6, isima=.3); SI = nur('sim', 0x8CF6FF); mk = zirh('rmaske', 0x4A3A78, .6, .2, 0xC8B0FF, None, 3, 1); ka = zirh('rkemik', 0xD8D0F0, .1, .35, 0xFFFFFF, None, 3, .6)
    ek = lambda z: (.16*math.sin(z*2.0+PI2*f)*max(0, .6-z)*.6, .1)
    p = [(.02, -2.0), (.1, -1.6), (.24, -1.0), (.42, -.4), (.66, .15), (.8, .5), (.5, .8), (.1, .9)]
    o = torna(p, mo, 60, lambda v, t: ara3((0x18C8E0, 0x5A28C8, 0x3A1890), np.clip((v[:, 2]+2)/2.8, 0, 1))*(1+.5*np.sin(np.arctan2(v[:, 1], v[:, 0])*3+v[:, 2]*9-PI2*f*3))[:, None]*.8, nz=80); v = A([x.co[:] for x in o.data.vertices]); c = A([ek(z) for z in v[:, 2]]); v[:, :2] += c*A((1, .3)); o.data.vertices.foreach_set('co', v.astype('f').ravel())
    for j in range(8): helis(-1.95, .75, .06, .98, 1.5, PI2*(j/8+f*2/8), .19, mo, (0x50F0FF, 0x8A48F0, 0xD0A0FF), 1.15, ek, bas=.35, son=.3, n=70)
    for j in range(5): helis(.0, .95, .75, 1.25, .55, PI2*(j/5+f/5)+.4, .16, mo, (0x6A38E0, 0xC890FF, 0xF0E0FF), 1, basik=.75, bas=.5, son=.5)
    # omuz bulutundan çıkan girdap kollar + pençe
    for i in (-1, 1):
        a = egri([(i*.72, .0, .55), (i*1.2, -.1, .25+.06*s*i), (i*1.52, -.4, .5+.1*s*i)], 20); g = Govde()
        for j in range(19): g.boru(a[j], a[j+1], .26*(1-j/19)**.6+.07+.035*math.sin(j*1.4-PI2*f*2), .26*(1-(j+1)/19)**.6+.07+.035*math.sin((j+1)*1.4-PI2*f*2), 0x5A2CD0 if j < 9 else 0x7A60F0, .04)
        g.kur('kol', mo, ((-1.9, -.8, -.2), (1.9, .4, 1.1)), 120, lambda v, nn, c: np.clip(c*(1+.5*np.sin(np.abs(v[:, 0])*22+v[:, 2]*8-PI2*f*2))[:, None], 0, 1)); el(a[-1], (i*.25, -.35, .9), (0, -1, .3), .17, m['dis'], i, 4, (0x5A40C0, 0xA0FFFF), .6, 1.1)
        for j in range(3): yaprak((i*(.42+.12*j), -.05, .92-.12*j), (i*1, -.05, .75-.5*j), (0, -.8, 1), .62-.06*j, .22, mk, .4, .2, .9, .4, .05, .3)
        simsek(a[-1]+A((0, -.1, .3)), (i*.75, -.55, 1.15), .03, SI, 700+kare*7+i, 8, .2); simsek((i*.6, -.7, .25), (i*.15+.3*math.sin(kare*2.1), -.4, -1.5), .035, SI, 740+kare*5+i, 10, .13)
    isik((0, -1.2, .1), 30, 0x60E0FF)
    # boynuzlu maske
    with G(TT(0, -.42, 1.12+.05*s), RR('X', .06*s), RR('Z', .1*sn(f, .2)), SS(1.1)):
        P = yuz((0, -.02, .12), .44, 1.15, ka, 1.1, .6, 0, .7, .22, elmacik=1.4)
        yanan_goz(P(.42, .6, -.03), (.4, -1, .1), .165, 0xA850FF, (1.2, 1.0), .5, mk); yanan_goz(P(-.42, .585, .0), (-.4, -1, .1), .1, 0xA850FF, (1.2, .9), .5, mk)
        for i in (-1, 1):
            boynuz([(i*.3, .08, .5), (i*.72, .05, .62), (i*.98, -.05, 1.0), (i*.72, -.15, 1.42)], .17, m['boynuz'], 18, uc=(0x3A2470, 0x9AF4FF), halka=9); yaprak(P(i*.1, .72, .02), (i, .05, .5), (0, -1, .3), .55, .11, mk, .5, .1, .9, .35, .05, .3); yaprak(P(i*.75, .45, .02), (-i*.35, -.1, -1), (i*.6, -1, 0), .6, .1, mk, .4, .05, 1, .3, .04, .2)
            for j in range(2): boynuz([P(i*(.2+.3*j), .22, -.03), P(i*(.2+.3*j), .1, .16), P(i*(.18+.3*j), -.1+.05*j, .1)], .05, m['dis'], uc=(0xB0A0E0, 0xFFFFFF))
        yaprak(P(0, .66, .05), (0, .1, 1), (0, -1, .3), .72, .15, mk, .5, .15, .9, .35, .05, .5); kure(P(0, .84, .12), .075, cam('sm', 0x40F0FF, .9), (.8, .6, 1.5))
        simsek((-.8, -.15, 1.36), (.8, -.15, 1.36), .032, SI, 780+kare, 11, .13)
    for j in range(12): a = PI2*(j/12+f/12); kris((1.05*math.cos(a), .8*math.sin(a), -.75+.25*math.sin(2*a)), (-math.sin(a), math.cos(a), .3), .22, .05, mo, (0x5A28C8, 0x90F0FF), 1, 4, .3)
    bitir(26, .92, (0, -.08))

AYAR = {
    'd_mumya': dict(genis=4.7, isik=((1, .62, .25), (.2, .95, .85))),
    'd_iskelet': dict(genis=4.7, isik=((1, .5, .2), (.5, .65, 1))),
    'd_golem': dict(genis=4.7, isik=((1, .55, .2), (.55, .6, 1))),
    'd_golemcik': dict(genis=4.7, isik=((1, .6, .25), (.45, .65, 1))),
    'd_cin': dict(genis=4.7, isik=((1, .45, .75), (.3, .75, 1))),
    'd_testi': dict(genis=4.7, isik=((1, .6, .25), (.25, 1, .65))),
    'd_sfenks': dict(genis=4.7, isik=((1, .7, .35), (.35, .6, 1))),
    'd_camgoz': dict(genis=4.7, isik=((1, .75, .2), (.7, 1, .4))),
    'd_kurt': dict(genis=4.7, isik=((.75, .8, 1), (.2, .6, 1))),
    'd_yengec': dict(genis=4.7, isik=((1, .6, .5), (.7, .55, 1))),
    'd_semender': dict(genis=4.7, isik=((1, .5, .12), (1, .35, .3))),
    'd_ruh': dict(genis=4.7, isik=((.85, .4, 1), (.2, .85, 1))),
}
