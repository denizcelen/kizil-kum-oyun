"""Kızıl Kum bossları. Ekran çerçevesi: ek(u,v,d) → u sağ, v yukarı, d kameraya doğru. cer(...) içindeki parçalar birlikte taşınır/döner."""
from kit import *
from mathutils import Matrix, Euler
from scipy.interpolate import CubicSpline
from scipy.spatial import ConvexHull
A = np.array; TAU = 2*math.pi; EG = math.radians(40); CE, SE = math.cos(EG), math.sin(EG)
YON = A((0, -SE, CE))  # kameraya doğru
def ek(u, v, d=0): return A((u, v*CE-d*SE, v*SE+d*CE))
EKM = Matrix(((1, 0, 0, 0), (0, CE, -SE, 0), (0, SE, CE, 0), (0, 0, 0, 1)))
sn = lambda f, k=0., n=1: math.sin(TAU*(f*n+k))
class cer:
    """Parça grubu: önce ölçek, sonra dönüş, sonra taşıma. ekran=True: yerel eksenler ekran eksenleri olur"""
    def __init__(s, k=(0, 0, 0), don=(0, 0, 0), olc=1, ekran=False):
        o = (olc,)*3 if np.isscalar(olc) else olc; s.M = Matrix.Translation(Vector(k)) @ Euler(don).to_matrix().to_4x4() @ Matrix.Diagonal((*o, 1)); s.s = abs(o[0])
        if ekran: s.M = EKM @ s.M
    def __enter__(s): s.b = {o.name for o in D.objects}; return s
    def __exit__(s, *_):
        for o in D.objects:
            if o.name in s.b: continue
            if 'hale' in o: n = Vector(YON)*o['hale']; o.location = s.M @ (o.location-n)+n*s.s; o.scale = o.scale*s.s; o['hale'] *= s.s
            else: o.matrix_basis = s.M @ o.matrix_basis
def _gizle(o):
    for a in ('visible_shadow', 'visible_diffuse', 'visible_glossy'): setattr(o, a, False)
def hale(k, r, renk, guc=.8, on=.3, us=2.2):
    """Kameraya dönük yumuşak parıltı"""
    m = D.materials.new('hale'); m.use_nodes = True; n = m.node_tree; N, L = n.nodes, n.links.new; N.clear(); out = N.new('ShaderNodeOutputMaterial'); mx = N.new('ShaderNodeMixShader'); tr = N.new('ShaderNodeBsdfTransparent'); e = N.new('ShaderNodeEmission'); e.inputs[0].default_value = (*hx(renk), 1); e.inputs[1].default_value = 1.2
    t = N.new('ShaderNodeTexCoord'); u = N.new('ShaderNodeVectorMath'); u.operation = 'LENGTH'; L(t.outputs['Object'], u.inputs[0]); a = N.new('ShaderNodeMath'); a.operation = 'SUBTRACT'; a.inputs[0].default_value = 1; a.use_clamp = True; L(u.outputs['Value'], a.inputs[1]); p = N.new('ShaderNodeMath'); p.operation = 'POWER'; L(a.outputs[0], p.inputs[0]); p.inputs[1].default_value = us; q = N.new('ShaderNodeMath'); q.operation = 'MULTIPLY'; q.use_clamp = True; L(p.outputs[0], q.inputs[0]); q.inputs[1].default_value = guc
    L(q.outputs[0], mx.inputs[0]); L(tr.outputs[0], mx.inputs[1]); L(e.outputs[0], mx.inputs[2]); L(mx.outputs[0], out.inputs[0])
    w = np.linspace(0, TAU, 40, endpoint=False); o = ag('hale', np.c_[np.cos(w), np.sin(w), w*0], [tuple(range(40))], m); o.location = A(k)+YON*on; o.rotation_euler = (EG, 0, 0); o.scale = (r,)*3; o['hale'] = float(on); _gizle(o); return o
def lamba(k, guc, renk, r=.1): l = D.lights.new('l', 'POINT'); l.energy = guc; l.color = [c**.7 for c in hx(renk)]; l.shadow_soft_size = r; o = D.objects.new('l', l); o.location = k; bpy.context.scene.collection.objects.link(o); return o
def alevmat():
    """Köşe renkli, kenarı saydamlaşan alev"""
    m = D.materials.get('alev')
    if m: return m
    m = D.materials.new('alev'); m.use_nodes = True; n = m.node_tree; N, L = n.nodes, n.links.new; N.clear(); out = N.new('ShaderNodeOutputMaterial'); mx = N.new('ShaderNodeMixShader'); tr = N.new('ShaderNodeBsdfTransparent'); e = N.new('ShaderNodeEmission'); e.inputs[1].default_value = 1.25; c = N.new('ShaderNodeVertexColor'); c.layer_name = 'renk'; L(c.outputs[0], e.inputs[0]); w = N.new('ShaderNodeLayerWeight'); w.inputs[0].default_value = .5; r = N.new('ShaderNodeMapRange'); r.inputs[1].default_value = .35; r.inputs[2].default_value = .95; r.inputs[3].default_value = .95; r.inputs[4].default_value = 0; L(w.outputs['Facing'], r.inputs[0]); L(r.outputs[0], mx.inputs[0]); L(tr.outputs[0], mx.inputs[1]); L(e.outputs[0], mx.inputs[2]); L(mx.outputs[0], out.inputs[0]); return m
def alev(k, yon, boy, r, f=0, faz=0, renk=(0xFFE070, 0xFF6A08, 0xB81402), dal=.16):
    """Dalgalı alev dili; renk: kök, orta, uç"""
    k = A(k, float); y = A(yon, float); y /= np.linalg.norm(y); a = np.cross(y, (.2, .3, .9)); a /= np.linalg.norm(a); b = np.cross(y, a); t = np.linspace(0, 1, 26)[:, None]; w = np.linspace(0, TAU, 20, endpoint=False)
    c = k+y*boy*t+a*(dal*boy*t*np.sin(TAU*(t*1.1-f+faz)))+b*(dal*.6*boy*t*np.cos(TAU*(t*.9-f+faz*1.7))); q = r*np.sin(np.pi*np.minimum(t**.62, 1))**.8*(1-t*.35)+.002; v = (c[:, None]+(a*np.cos(w)[:, None]+b*np.sin(w)[:, None])[None]*q[:, None]).reshape(-1, 3)
    R = [A(hx(x)) for x in renk]; T = np.repeat(t, 20, 1).reshape(-1, 1); C = np.where(T < .4, R[0]+(R[1]-R[0])*T/.4, R[1]+(R[2]-R[1])*(T-.4)/.6); f_ = [(j*20+i, j*20+(i+1) % 20, (j+1)*20+(i+1) % 20, (j+1)*20+i) for j in range(25) for i in range(20)]; o = ag('alev', v, f_, alevmat(), renk=C); _gizle(o); return o
def izgara(nu, nv, kapali=False):
    i = np.arange(nv*nu).reshape(nv, nu); r = np.roll(i, -1, 1) if kapali else i[:, 1:]; l = i if kapali else i[:, :-1]; return np.stack([l[:-1], r[:-1], r[1:], l[1:]], -1).reshape(-1, 4)
def tup(n, r, m, sirt, renk=(0x8A4A20, 0xE8B050, 0xF0D090), K=110, J=700, pul=22, ara=.085, yuk=.1, bas_=1.0):
    """Pullu yılan gövdesi. sirt(c) → sırt yönleri. Döner: c, teğet, sırt, yan, yarıçap (J örnek)"""
    n = A(n, float); t = np.linspace(0, 1, J); c = CubicSpline(np.linspace(0, 1, len(n)), n)(t); R = np.interp(t, np.linspace(0, 1, len(r)), r); d = np.gradient(c, axis=0); L = np.linalg.norm(d, axis=1); d /= L[:, None]; s = sirt(c); s = s-(s*d).sum(1)[:, None]*d; s /= np.linalg.norm(s, axis=1)[:, None]; y = np.cross(d, s)
    w = np.linspace(0, TAU, K, endpoint=False)[None]; b = (np.cumsum(L)/(ara*(.35+.65*R/R.max())))[:, None]*np.ones_like(w); sat = np.floor(b); fy = b-sat; x = w/TAU*pul+.5*(sat % 2); fx = x-np.floor(x); kar = np.clip((-np.cos(w)-.55)/.12, 0, 1)*np.ones_like(b)
    h = (1-(2*fx-1)**2)*(.25+.75*fy)*(1-kar)+kar*(.2+.8*fy)*.8; q = R[:, None]*(1+yuk*h); v = c[:, None]+s[:, None]*(np.cos(w)*q*bas_)[..., None]+y[:, None]*(np.sin(w)*q)[..., None]
    a0, a1, a2 = (A(hx(z)) for z in renk); g = np.clip(h*1.25-.35, 0, 1)[..., None]; C = a0*(1-g)+a1*g; C = C*(1-kar[..., None])+a2*(.45+.55*h[..., None])*kar[..., None]; ag('tup', v.reshape(-1, 3), izgara(K, J, True), m, renk=C.reshape(-1, 3)); return c, d, s, y, R
def tuy(k, yon, ust, boy, en, m, renk, kivrim=.12, yan=0., uc=.5, nu=13, nv=30):
    """Renk geçişli zırh tüyü: renk = (kök, orta, uç, kenar)"""
    y = A(yon, float); y /= np.linalg.norm(y); z = A(ust, float); z -= (z@y)*y; z /= np.linalg.norm(z); x = np.cross(y, z); t = np.linspace(0, 1, nv)[:, None]; u = np.linspace(-1, 1, nu)[None]
    w = np.where(t < .25, .45+.55*np.sin(t/.25*math.pi/2), 1-.12*(t-.25)); w = w*np.clip((1-t)/(1-uc), 0, 1)**.62+.003; h = en*(.32*(1-u*u)+.16*np.clip(1-abs(u)*6, 0, 1))+en*.05*np.sin(t*46+abs(u)*7)*(abs(u) > .1)
    v = A(k)+y*(boy*t)[..., None]*np.ones_like(u)[..., None]+x*(en*w*u+yan*boy*t*t)[..., None]+z*(h*(.35+.65*w)-kivrim*boy*t*t)[..., None]; R = [A(hx(c)) for c in renk]; T = (t*np.ones_like(u))[..., None]; C = np.where(T < .5, R[0]+(R[1]-R[0])*T*2, R[1]+(R[2]-R[1])*(T*2-1)); e = (np.clip((abs(u)-.72)/.12, 0, 1)*np.ones_like(t))[..., None]; e = np.maximum(e, np.clip(1-abs(u)*7, 0, 1)[..., None]*.7); C = C*(1-e)+R[3]*e
    o = ag('tuy', v.reshape(-1, 3), izgara(nu, nv), m, renk=C.reshape(-1, 3)); q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = .02; return o
def yuz(w, z, renk, v0, v1, m, nu=200, nv=260, kalin=.12, orta=lambda v: 0*v):
    """Kabartma yüz: her v için yarı genişlik w(v), yükseklik z(u,v), renk(u,v,z) → (...,3). Yerel eksen: x sağ, y yukarı, z öne"""
    V = np.linspace(v0, v1, nv)[:, None]*np.ones((1, nu)); s = np.linspace(-1, 1, nu)[None]; s = np.sign(s)*abs(s)**.9; U = s*w(V)+orta(V); Z = z(U, V); o = ag('yuz', np.stack([U, V, Z], -1).reshape(-1, 3), izgara(nu, nv), m, renk=np.clip(renk(U, V, Z), 0, 1).reshape(-1, 3))
    if kalin: q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = kalin; q.offset = -1
    return o
def kaya(k, r, m, tohum=0, n=16, kose=.03, olc=(1, 1, 1), don=(0, 0, 0)):
    """Yontulmuş yüzeyli kaya bloğu"""
    w = np.random.default_rng(tohum); p = w.normal(size=(n, 3)); p /= np.linalg.norm(p, axis=1)[:, None]; p *= w.uniform(.82, 1, (n, 1))*r; p = p*A(olc); h = ConvexHull(p); f = []
    for a, e in zip(h.simplices, h.equations): a = list(a); q = np.cross(p[a[1]]-p[a[0]], p[a[2]]-p[a[0]]); f.append(a if q@e[:3] > 0 else a[::-1])
    o = ag('kaya', p, f, m, yumusak=False, kose=kose*r); o.location = k; o.rotation_euler = don; return o
def taneler(P, r, m, renk=None):
    """Küçük sekizyüzlü tanecikler tek örgüde"""
    P = A(P); r = np.broadcast_to(r, len(P)); q = A([(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]); v = (P[:, None]+q[None]*r[:, None, None]).reshape(-1, 3); t = A([(0, 2, 4), (2, 1, 4), (1, 3, 4), (3, 0, 4), (2, 0, 5), (1, 2, 5), (3, 1, 5), (0, 3, 5)]); f = (t[None]+np.arange(len(P))[:, None, None]*6).reshape(-1, 3); return ag('tane', v, f, m, yumusak=False, renk=None if renk is None else np.repeat(renk, 6, 0))

def ten(ad='ten2', metal=.0, puruz=.45, kat=.3): return mat(ad, 'nokta', metal=metal, puruz=puruz, kat=kat, kabart=('gurultu', 18, .5))
def uclu(a, b, t): return A(a)*(1-t)+A(b)*t

def rl(a, e=0, y=0): return tuple((Matrix.Rotation(a, 4, Vector(YON)) @ Euler((e, 0, y)).to_matrix().to_4x4()).to_euler())  # ekranda yatırma
def tas(k, r, renk, olc=(1, 1, .7), isima=.75, h=.5, don=(0, 0, 0)): kaya(k, r, D.materials.get('tas%x' % renk) or cam('tas%x' % renk, renk, isima), 5, 22, .03, olc, don); hale(k, r*2.6, renk, h, r*.9)

# ---------- 1. Kum Ejderi ----------
def b_ejder(f):
    m = malzeme(); s = sn(f); kum = zirh('kum', 0xE0A040, .85, .25, 0xFFF0C0, None, 3, .6); obs = zirh('obs3', 0x4A3A58, .5, .2, 0xF0D8FF, 0xFF5206, 2.2, 1); dal = lambda i, g=.12: g*sn(f, -i*.17)
    yol = [(0, -.35, .9), (.05, .75+.05*s, .55), (.62, 1.62+dal(1), .1), (1.55, 1.68+dal(2), -.2), (2.16+dal(3, .06), .85, -.4), (1.95, -.35+dal(4), -.5), (1.05, -1.02+dal(5), -.7), (0, -.75, -1.1), (-1.05, -.98+dal(6), -.8), (-1.98, -.3+dal(7), -.5), (-2.14+dal(8, .06), .95, -.4), (-1.5, 1.8+dal(9), -.2), (-.72, 1.9+dal(10), -.1), (-.25+dal(11, .2), 1.55+dal(12, .15), .1)]
    c, d, z, y, R = tup([ek(*p) for p in yol], [.4, .43, .42, .41, .39, .37, .35, .33, .31, .28, .24, .19, .12, .03], m['pul'], lambda c: (c-ek(0, .35, -.6))+YON*.35, (0x7A2E12, 0xF0A83C, 0xFFE0A0))
    for n, j in enumerate(range(40, 670, 15)):  # sırt bıçakları + yan plakalar
        b = R[j]; yaprak(c[j]+z[j]*b*.85, z[j]*1+d[j]*.75, -d[j]+YON*.3, b*(1.75 if n % 2 else 1.25), b*.5, obs if n % 2 else kum, .3, .15, 1, .35, .035, .3)
        if n % 2 == 0: h = YON-(YON@d[j])*d[j]; h /= np.linalg.norm(h); yaprak(c[j]+(h*.8+z[j]*.5)*b-d[j]*b*.5, d[j]+h*.12, h+z[j]*.4, b*1.25, b*.62, m['bronz'] if n % 4 else obs, .5, .1, .8, .35, .035, .3)
    for i in (-1, 1): yaprak(ek(-.25+.2*sn(f, -11*.17), 1.55+.15*sn(f, -12*.17), .1), ek(.8+.3*i, -.5+i*.5, .2), YON, .62, .16, kum, .3, .1, 1, .3, .03, .4)
    with cer(ek(0, -.18+.05*s, 1.35), (-.2+.06*s, 0, .05*sn(f, .25)), 1.4):
        g = Govde().elips((0, .12, .02), (.5, .55, .34), 0x8A3A16).boru((0, -.1, .06), (0, -1.15, -.02), .34, .15, 0x9A4418, .12)
        for i in (-1, 1): g.elips((i*.3, -.3, .22), (.2, .32, .12), 0xC07028, .08).elips((i*.12, -1.12, .1), (.07, .15, .06), 0xE09A40, .05).oy((i*.14, -1.2, .13), (.035, .07, .03), .02).elips((i*.4, .0, -.12), (.16, .35, .2), 0x8A3A16, .1)
        g.kur('b', m['pul'], ((-.8, -1.4, -.5), (.8, .8, .6)), 120)
        yaprak((0, .1, .42), (0, -1, -.1), (0, -.1, 1), 1.42, .25, obs, .5, .13, .8, .3, .05, .4); yaprak((0, .2, .5), (0, -1, -.06), (0, -.1, 1), 1.05, .1, kum, .6, .08, 1, .3, .05, .5); boynuz([(0, -.95, .15), (0, -1.12, .36), (0, -1.05, .62)], .075, m['boynuz'], uc=(0x4A2A18, 0xFFF0C8))
        for i in (-1, 1):
            yaprak((i*.06, -.6, .42), (i*1, .42, .34), (0, -.6, 1), .74, .13, kum, .5, -.12, 1, .3, .05, .35); goz((i*.31, -.62, .27), (i*.45, -1, .5), .11, 0xFF6A0A, 0x5A2414, .85, 'dikey', .5, (1.25, .9), .9, 1.25); [boynuz([(i*(.2+.17*j), -.55+.1*j, .44-.05*j), (i*(.3+.22*j), -.68+.08*j, .62-.06*j), (i*(.42+.24*j), -.55+.08*j, .8-.08*j)], .05, m['boynuz'], uc=(0x3A1C22, 0xFFD890)) for j in range(2)]
            boynuz([(i*.3, .1, .3), (i*.75, .35, .55), (i*1.12, .5, .95), (i*1.0, .3, 1.5)], .18, m['boynuz'], uc=(0x3A1C22, 0xFFD890)); boynuz([(i*.42, .1, .12), (i*.9, .2, .2), (i*1.25, .05, .42)], .11, m['boynuz'], uc=(0x3A1C22, 0xFFD890)); boynuz([(i*.42, .0, -.1), (i*.78, .0, -.15), (i*1.02, -.28, -.1)], .085, m['boynuz'], uc=(0x3A1C22, 0xFFD890))
            for j in range(4): yaprak((i*(.4+.03*j), -.05+.1*j, -.05+.09*j), (i*1, .35+.12*j, -.35+.32*j), (i*.3, -1, .5), .72, .15, (obs, kum)[j % 2], .3, .1, 1, .35, .04, .3)
            yaprak((i*.25, -.2, .02), (i*-.06, -1, -.06), (i*1, 0, .15), .85, .14, m['bronz'], .3, .02, .9, .3, .04, .3)
            diken([(i*(.29-.035*j), -.42-.155*j, -.1) for j in range(6)], [(i*.12, -.2, -1)]*6, [.2, .24, .2, .22, .34, .2], [.05]*6, m['dis'], (0xE0C890, 0xFFFFFF), 8)
        with cer((0, .02, -.16), (.62+.14*s, 0, 0)):
            g = Govde().boru((0, 0, -.08), (0, -1.08, -.1), .29, .14, 0x8A3A16)
            for i in (-1, 1): g.boru((i*.3, .05, 0), (i*.1, -1.1, -.05), .13, .09, 0xB06020, .08)
            g.oy((0, -.42, .1), (.2, .5, .13), .05).kur('c', m['pul'], ((-.6, -1.4, -.5), (.6, .4, .3)), 80)
            for i in (-1, 1): diken([(i*(.27-.035*j), -.4-.16*j, .02) for j in range(5)], [(i*.1, -.15, 1)]*5, [.16, .18, .2, .3, .16], [.045]*5, m['dis'], (0xE0C890, 0xFFFFFF), 8); yaprak((i*.24, .0, -.12), (i*-.1, -1, 0), (i*1, 0, -.2), .95, .12, obs, .3, .02, .9, .3, .04, .3)
            yaprak((0, -.95, -.2), (0, -.7, -.75), (0, -1, .3), .4, .1, kum, .4, .1, 1, .3, .04, .4)
        kure((0, -.32, -.24), .2, nur('ak', 0xFFE890, 1.25), (1, 1.2, .8))
        for j in range(5): a = (j-2)*.17; alev((a*.4, -.35, -.27), (a, -1, -.42), 1.25+.16*sn(f, j*.31), .15, f, j*.23)
        for j in range(3): a = (j-1)*.13; alev((a*.5, -.5, -.05), (a, -1, -.4), .95+.1*sn(f, j*.4), .1, f, j*.37+.1, (0xFFFFF0, 0xFFE880, 0xFFA020))
        hale((0, -.85, -.42), .75, 0xFF7A10, .6, .2); lamba((0, -.75, -.3), 30, 0xFF8A20)

# ---------- 2. Kızıl Kanat ----------
def b_kanat(f):
    m = malzeme(); s = sn(f); g2 = sn(f, -.18); al = zirh('al2', 0xF0B040, 1, .2, 0xFFF8DC); kz = zirh('kz', 0xA00C18, .6, .22, 0xFFC890, None, 3, 1); T = mat('tuy', 'nokta', metal=.4, puruz=.3, kat=.7); obs = zirh('obs4', 0x4A2844, .5, .2, 0xFFC8D8, 0xFF5A08, 2.4, 1); km = zirh('km', 0xE8D4A8, 0, .42, 0xFFFFFF, None, 3, .4)
    UZ = (0x90102A, 0x8A0418, 0x30041C, 0xE05A18); OR = (0x50040C, 0xB00A10, 0xE04008, 0xF09028); KS = (0x5A0810, 0xB86A10, 0xF0B838, 0xFFE8A0)
    for i in (-1, 1):
        with cer(ek(i*.34, .12+.05*s, .1), (0, -i*(.02+.26*s), 0), .84):
            def kol(t): return ek(i*(1.35*min(t*1.5, 1)+.62*max(t-.667, 0)*3), .95*math.sin(min(t*1.5, 1)*1.57)-.12*max(t-.667, 0)*3, .1+(.10+.22*g2)*t)  # omuz → dirsek → bilek
            for kat, (n, L0, w, r, o1) in enumerate(((13, 2.0, .2, UZ, 0), (12, 1.28, .18, OR, .09), (11, .68, .14, KS, .18))):
                for j in range(n):
                    t = j/(n-1); a = -1.75+2.45*t**1.25; L = L0*(.62+.38*math.sin(min(t*1.25, 1)*1.57)); d = ek(i*math.cos(a), math.sin(a), .10+(.3*g2)*t); tuy(kol(t)+YON*(o1-.012*j), d, YON+A((i*-.15, 0, 0)), L, w, T, r, .1, -i*.12)
                    if kat == 0 and j % 2 == 0: k = kol(t)+YON*(.07-.012*j)+d/np.linalg.norm(d)*L*.64; yaprak(k, d+A((-i*.12, 0, .02)), YON, L*.24, .024, nur('kt', 0xFF8A10), .2, .05, 1, .4, .02)
            boynuz([kol(t)+YON*.26 for t in (0, .33, .667, .85, 1)]+[kol(1)+ek(i*.42, .3, .2)], .18, m['boynuz'], uc=(0x8A2A18, 0xFFE0A0))
            for j in range(6): t = j/6; yaprak(kol(t)+YON*.3, kol(t+.17)-kol(t)+ek(0, .1, .05), YON+ek(0, .6, 0), .52, .19, (obs, al)[j % 2], .5, .1, .9, .35, .04, .3)
            boynuz([kol(.667)+YON*.3, kol(.667)+ek(i*.05, .36, .35), kol(.667)+ek(i*-.2, .78, .3)], .12, m['boynuz'], uc=(0x3A1420, 0xFFE0A0))
    for j in range(5):  # uzun kuyruk telekleri
        a = (j-2)*.34+.07*sn(f, .12*j); k, d = ek(math.sin(a)*.3, .5, -.5), ek(math.sin(a), math.cos(a), -.1); L = 1.95-.12*abs(j-2); tuy(k, d, YON, L, .2, T, UZ, .02); u = k+d/np.linalg.norm(d)*L*.72; yaprak(u+YON*.08, d, YON, L*.24, .1, al, .3, .02, 1, .4, .03, .4); yaprak(u+YON*.13, d, YON, L*.17, .045, nur('kt', 0xFF8A10), .3, .02, 1, .4, .02)
    with cer(ek(0, -.42+.05*s, .15), (-.25, 0, 0), 1.2):  # gövde + göğüs zırhı
        g = Govde().elips((0, .3, .1), (.5, .8, .5), 0x6A0A14).elips((0, -.25, .2), (.46, .45, .48), 0x7A0A14).boru((0, -.2, .4), (0, -.2, 1.0), .3, .24, 0x6A0A14, .15); g.kur('g', m['pul'], ((-.9, -1, -.6), (.9, 1.3, 1.4)), 100)
        for k in range(4):
            for i in (-1, 1): yaprak((i*.05, -.5+.06*k, .55-.17*k), (i*.8, -.35, -.55-.1*k), (i*.35, -1, .5), .78-.06*k, .22, (obs, al)[k % 2], .4, .2, .9, .35, .045, .3)
        for i in (-1, 1): # pençeler
            yaprak((i*.32, -.1, .0), (i*.75, -1, -.45), (i*.4, 0, 1), .8, .22, obs, .6, .1, .9, .4, .05, .3); yaprak((i*.3, -.1, .1), (i*.7, -1, -.4), (i*.4, 0, 1), .5, .13, al, .6, .1, .9, .4, .05, .3)
            with cer((i*.82, -.7, -.32), (0, 0, i*.35)):
                for j in range(4): a = (j-1.5)*.62+.0; boynuz([(0, 0, 0), (math.sin(a)*.3, -math.cos(a)*.3, .14), (math.sin(a)*.46, -math.cos(a)*.5, -.02), (math.sin(a)*.38, -math.cos(a)*.52, -.3+.05*s)], .1, m['dis'], uc=(0x2A1018, 0xFFE8C0))
        kure((0, -.74, .2), .19, nur('cek', 0xFFD860), (1, .7, 1.2)); hale((0, -.74, .2), .55, 0xFF7A10, .7, .2); lamba((0, -1.1, .3), 14, 0xFF9A30)
        for i in (-1, 1): yaprak((0, -.72, .48), (i*.75, -.1, -1), (0, -1, .3), .6, .09, al, .4, -.2, 1, .3, .05, .3)
    for j in range(15): a = (j-7)*.3; tuy(ek(math.sin(a)*.2, .38+math.cos(a)*.12, .85), ek(math.sin(a), math.cos(a)*.9, .25), YON, .92+.05*math.cos(a), .15, T, OR if j % 2 else UZ, .25+.05*g2)  # akbaba yakası
    with cer(ek(0, .52+.07*s, 1.45), (-.1+.08*s, 0, .07*g2), 1.4):  # baş: kemik maskeli akbaba-ejder
        g = Govde().elips((0, .05, .05), (.32, .4, .27), 0x6A1018).elips((0, -.25, .03), (.25, .3, .2), 0x8A1C1C); g.kur('b', m['pul'], ((-.6, -.8, -.5), (.6, .7, .6)), 80)
        yaprak((0, .12, .34), (0, -1, -.1), (0, -.1, 1), .95, .24, km, .55, .1, .8, .3, .05, .35); yaprak((0, -.42, .3), (0, -1, -.22), (0, -.1, 1), .74, .17, obs, 1.0, .5, .7, .25, .05, .5); yaprak((0, .1, .4), (0, -1, -.08), (0, -.1, 1), .75, .07, al, .6, .1, 1, .3, .04, .5)
        with cer((0, -.3, -.05), (.34+.2*max(0, g2), 0, 0)): yaprak((0, 0, 0), (0, -1, -.05), (0, .1, -1), .62, .14, obs, .6, .05, .8, .3, .05, .2)
        kure((0, -.45, -.02), .1, nur('ag', 0xFFC040), (1, 1.6, .8)); hale((0, -.65, -.06), .3, 0xFF6A10, .6, .05)
        for i in (-1, 1):
            yaprak((i*.03, -.42, .39), (i*1, .4, .22), (0, -.6, 1), .56, .1, km, .5, -.1, 1, .3, .05, .35); goz((i*.24, -.4, .2), (i*.55, -1, .5), .08, 0xFFD040, 0xD89020, 1.35, 'yuvarlak', .5, (1.1, 1), 1.2, .75); yaprak((i*.2, -.38, .06), (i*.1, -1, -.12), (i*1, 0, .3), .55, .12, km, .4, .05, 1, .3, .04, .2)
            boynuz([(i*.2, .1, .22), (i*.55, .42, .45), (i*.72, .55, .95), (i*.5, .45, 1.4)], .13, m['boynuz'], uc=(0x3A1420, 0xFFE0A0)); boynuz([(i*.28, .08, .08), (i*.62, .2, .15), (i*.85, .02, .42)], .08, m['boynuz'], uc=(0x3A1420, 0xFFE0A0))

# ---------- 3. Üç Başlı Kobra ----------
def b_uckobra(f):
    m = malzeme(); s = sn(f); ze = nur('ze', 0x18F0B0); al = m['altin']; P = mat('pul2', 'nokta', metal=.3, puruz=.28, kat=.8); zu = zirh('zu', 0x128070, .6, .22, 0xA0FFE0, None, 3, 1); mor = zirh('mor', 0x5A2A78, .6, .22, 0xF0C8FF, None, 3, 1)
    # ortak düğüm: iki halka kuyruk
    t = np.linspace(0, 1, 26); a = .6+t*TAU*1.75; X = 1.75-.75*t; tup([ek(x*math.cos(w), -1.25+.62*x*.55*math.sin(w)+.03*sn(f, w/TAU), -.7+.75*k-.5*math.sin(w)) for x, w, k in zip(X, a, t)], .04+.36*np.minimum(t*1.7, 1)**.8, P, lambda c: A((0, .15, 1))+0*c+(c-ek(0, -1.2, 0))*.25, (0x083834, 0x1CA890, 0xE8B858))
    HR = {0: 0x18F0B0, -1: 0xFF50B0, 1: 0x50D8FF}; GZ = {0: (0xFFC818, 0x0C3A36, .85, 'dikey', .45, (1.2, 1), 1, 1.1), -1: (0xFF4A90, 0x3A1454, .55, 'elmas', .62, (1.4, .85), .6, 1.2), 1: (0x70F0FF, 0x3A1454, 1.3, 'catal', .2, (1, 1.05), 1.2, 1)}
    def bas_(i, k0, k1, olc, don, faz, renk, zz):  # bir baş + boyun + yelpaze
        w = sn(f, faz); b = A(k1)+A((.07*sn(f, faz+.25), .07*w, 0)); n = [ek(*k0), ek(*uclu(k0, b, .35)+A((-i*.12, -.05, .1))), ek(*uclu(k0, b, .75)+A((i*.1, .0, -.1))), ek(b[0], b[1]-.1, b[2]-.2)]; tup(n, [.36, .34, .3*olc+.03, .24*olc], P, lambda c: 0*c+A((0, 1, .1)), (0x083834, renk, 0xE8B858), J=360)
        with cer(ek(*b), rl(don+.05*w, 0, don*.5)):
          with cer(olc=olc):
            # yelpaze: kabartma perde
            with cer(ek(0, -.42, -.18), (.12+.05*w, 0, 0), (1, 1, 1), False):
              with cer((0, 0, 0), (EG, 0, 0)):
                gen = 1+.07*w
                def PL(u, v): h = v*11+3*np.abs(u); s_ = np.floor(h); x = u*11+.5*(s_ % 2); x = x-np.floor(x); return (1-(2*x-1)**2)*(1-(h-s_))**.6
                def W(v): return gen*(.2+.8*np.sin(np.clip((v+1.0)/1.95, 0, 1)**1.35*np.pi)**.75)
                def Z(u, v): q = u/W(v); return .3-.55*np.abs(q)**1.6+.035*np.cos(np.abs(q)*22)*(np.abs(q) > .22)+.05*np.exp(-(q/.2)**2)*(1+.5*np.sin(v*42))+.03*PL(u, v)*(np.abs(q) > .22)*(np.abs(q) < .88)
                def R(u, v, z):
                    pl = PL(u, v)[..., None]
                    q = np.abs(u/W(v)); c = np.zeros(u.shape+(3,))+A(hx(renk)); sr = (.5+.5*np.cos(q*22))[..., None]; c = c*(.45+.35*sr)*(.45+.8*pl)+A(hx(0xF0C860))*.35*np.clip(pl*3-2, 0, 1); kn = (q > .86)[..., None]; c = np.where(kn, A(hx(0xF0B040)), c); o = (q < .22)[..., None]; c = np.where(o, A(hx(0xE0B060))*(.55+.45*np.sin(v*42))[..., None], c)
                    e = np.sqrt(((np.abs(u)-.5)/.2)**2+((v-.12-.35*np.abs(u))/.3)**2); return np.where((e < 1)[..., None], np.where((e < .42)[..., None], A(hx(0xFFF0A0)), np.where((e < .75)[..., None], A(hx(0x120820)), A(hx(0xF0B040)))), c)
                yuz(W, Z, R, -1.0, .95, mat('perde', 'nokta', metal=.45, puruz=.28, kat=.8), 160, 180, .05)
                for j in (-1, 1):
                    for h in range(9): v = -.62+h*.18; w_ = float(W(A(v))); yaprak((j*w_*.9, v, -.12), (j*1, -.35+h*.14, .1), (0, 0, 1), .34+.16*math.sin(h/8*3.1), .11, (zz, al)[h % 2], .35, .1, 1, .35, .035, .3)
                    tas((j*.5, .3, .2), .1, HR[i], (1, 1.4, .6), .8, .45)
            # baş
            with cer((0, 0, 0), (-.08+.06*w, 0, 0), 1.3):
                g = Govde().elips((0, .1, .02), (.33, .4, .2), 0x0C4A44).elips((0, -.3, .02), (.27, .42, .16), renk).elips((0, -.66, .0), (.17, .16, .12), renk)
                for j in (-1, 1): g.elips((j*.22, -.12, .1), (.13, .26, .09), renk, .07).oy((j*.09, -.8, .06), (.025, .03, .02), .02)
                g.kur('b', m['pul'], ((-.6, -1, -.4), (.6, .7, .45)), 95); yaprak((0, .2, .24), (0, -1, -.12), (0, -.1, 1), 1.02, .2, zz, .45, .08, .75, .3, .045, .4); yaprak((0, .3, .3), (0, -1, -.1), (0, -.1, 1), .72, .085, al, .6, .08, 1, .3, .04, .5)
                for j in (-1, 1):
                    yaprak((j*.03, -.36, .27), (j*1, .45, .2), (0, -.6, 1), .5, .1, al, .5, -.12, 1, .3, .045, .35); goz((j*.235, -.38, .13), (j*.55, -1, .55), .085, *GZ[i]); boynuz([(j*.22, .12, .18), (j*.45, .35, .32), (j*.5, .3, .72)], .085, m['boynuz'], uc=(0x14302E, 0xFFE8A8)); boynuz([(j*.13, -.62, -.04), (j*.14, -.72, -.2), (j*.12, -.62, -.44)], .05, m['dis'], uc=(0xE0C890, 0xFFFFFF))
                with cer((0, -.02, -.08), (.62+.2*sn(f, faz+.1), 0, 0)):
                    g = Govde().elips((0, -.35, -.06), (.2, .42, .09), 0x0C4A44).oy((0, -.35, .05), (.14, .34, .1), .03); g.kur('c', m['pul'], ((-.4, -1, -.3), (.4, .3, .2)), 60); diken([(j*.09, -.66, .0) for j in (-1, 1)], [(0, -.1, 1)]*2, [.18]*2, [.035]*2, m['dis'], (0xE0C890, 0xFFFFFF), 8); yaprak((0, .0, -.12), (0, -1, -.05), (0, 0, -1), .85, .15, zz, .4, .05, .9, .35, .04, .3)
                kure((0, -.3, -.17), .12, ze, (1.1, 1.5, .8)); hale((0, -.52, -.24), .42, 0x18F0B0, .75, .12); lamba((0, -.75, -.22), 7, 0x30FFC0)
                if i == 0:
                    for j in range(5): b_ = (j-2)*.42; yaprak((math.sin(b_)*.22, .22+.04*abs(j-2), .24), (math.sin(b_), .35, math.cos(b_)*1.1), (0, -1, .3), .62-.1*abs(j-2), .1, al, .4, .05, 1, .35, .04, .4)
                    tas((0, .02, .37), .09, 0x18F0B0, (.8, 1.4, .8))
    bas_(-1, (-.35, -1.0, -.2), (-1.62, .95, .3), .95, .3, .33, 0x7A3AA8, mor); bas_(1, (.35, -1.0, -.2), (1.62, .95, .3), .95, -.3, .66, 0x7A3AA8, mor); bas_(0, (0, -1.05, .1), (0, .0, 1.25), 1.12, 0, 0, 0x18A088, zu)

# ---------- 4. Kemik Mamut ----------
def b_mamut(f):
    m = malzeme(); s = sn(f); km = zirh('km', 0xC8AC7C, 0, .42, 0xFFF4D8, None, 3, .4); kk = zirh('kemikn', 'nokta', 0, .45, 0xFFF0D0, None, 3, .3); al = zirh('al2', 0xF0B040, 1, .2, 0xFFF8DC); obs = zirh('obs3', 0x4A3A58, .5, .2, 0xF0D8FF, 0xFF5206, 2.2, 1); q = np.random.default_rng(5)
    # omurga + kaburga gövde (arkada yükselir), içinde yanan yürek
    with cer(ek(0, .95+.03*s, -.7), (0, 0, 0), 1, False):
        for j in range(8):
            t = j/7; k = ek(0, .25+1.05*math.sin(t*1.9), .2-1.25*t); yaprak(k-ek(0, .1, 0), ek(0, 1, .55-.6*t), YON, .62-.03*j, .16, km, .6, .1, 1, .3, .05, .5); kaya(k, .2, km, 40+j, 18, .06)
        for i in (-1, 1):
            for j in range(6):
                t = j/5; k = ek(0, .1+.95*math.sin(t*1.7), .1-1.1*t); W = (1.15+.5*math.sin(t*2.6+.3))*(1+.05*sn(f, -.1*j)); boynuz([k, k+ek(i*W*.55, .32, .1), k+ek(i*W, -.1, .25), k+ek(i*W*1.02, -.62, .5), k+ek(i*W*.72, -1.0, .75)], .115-.006*j, m['boynuz'], uc=(0xF0DCB0, 0xD0A070))
        kure(ek(0, .2, -.35), .42+.03*s, nur('yu', 0xFF6A10)); hale(ek(0, .2, -.3), 1.15, 0xFF5A08, .7, .1); lamba(ek(0, .4, .2), 40, 0xFF7A20)
    for i in (-1, 1):  # havada duran ön ayak kemikleri
        with cer(ek(i*1.72, -.72+.1*sn(f, .25+.25*i), -.3), (0, i*(.12+.08*s), 0)):
            boynuz([ek(0, .95, -.1), ek(i*.12, .5, 0), ek(0, .1, .1)][::-1], .2, m['boynuz'], uc=(0xF0DCB0, 0xC89868)); kaya(ek(0, .0, .12), .3, km, 3, 26, .06, (1, .9, .8))
            for j in range(3): yaprak(ek((j-1)*.17, .02, .3), ek((j-1)*.35, -1, .12), YON, .5, .13, obs, .7, .12, .9, .35, .05, .3)
            silindir(ek(.02*i, .3, .05), ek(.04*i, .42, .04), .2, .18, al, 24)
    with cer(ek(0, .28+.06*s, .75), (.02+.05*s, 0, .05*sn(f, .25)), 1.42, False):
      with cer((0, 0, 0), (EG, 0, 0)):  # kafatası: yerel x sağ, y yukarı, z öne
        g = Govde().elips((0, .55, 0), (.72, .62, .6), 0xC4A06C, .1).elips((0, .85, .1), (.42, .4, .45), 0xD8B884, .2).elips((0, .05, .25), (.56, .5, .5), 0xBC9664, .2).boru((0, .0, .45), (0, -.55, .5), .32, .24, 0xB08A58, .15)
        for i in (-1, 1):
            g.boru((i*.3, -.05, .42), (i*.36, -.72, .55), .22, .19, 0xBC9664, .1).boru((i*.72, .18, .15), (i*.42, -.12, .5), .12, .13, 0xF0DCB0, .1).boru((i*.6, .62, .3), (i*.18, .36, .62), .13, .12, 0xD8B884, .12).elips((i*.7, .5, -.05), (.2, .35, .3), 0xB08A58, .12)
        for i in (-1, 1): g.oy((i*.42, .26, .62), (.21, .18, .32), .07)
        g.oy((0, .02, .85), (.17, .24, .34), .06).oy((0, -.42, .85), (.07, .3, .2), .06)
        def sus(v, n, c):
            c = c.copy(); d = np.minimum(np.linalg.norm((v-A((.42, .26, .62)))/A((.24, .21, .4)), axis=1), np.linalg.norm((v-A((-.42, .26, .62)))/A((.24, .21, .4)), axis=1)); d = np.minimum(d, np.linalg.norm((v-A((0, .02, .8)))/A((.2, .27, .4)), axis=1)); return c*np.clip((d-.8)/.4, .06, 1)[:, None]**1.6
        g.kur('kafa', kk, ((-1.1, -1.1, -.75), (1.1, 1.4, 1.05)), 135, sus)
        for i in (-1, 1): kure((i*.42, .2, .32), .05, nur('kg', 0xFFB040)); hale((i*.42, .2, .36), .2, 0xFF5A08, .55, .06); yaprak((i*.06, .4, .72), (i*1, .32, -.12), (0, .5, 1), .72, .12, km, .7, -.08, .9, .3, .06, .4)
        alev((0, -.12, .5), (0, 1, .25), .5, .09, f, 0); hale((0, .0, .62), .3, 0xFF5A08, .5, .1)
        # kırık altın başlık + mücevher
        for j in range(5): a = (j-2)*.4; yaprak((math.sin(a)*.42, .82-.04*abs(j-2), .56-.1*abs(j-2)), (math.sin(a)*1.1, 1, -.25), (math.sin(a)*.5, .1, 1), .8-.13*abs(j-2), .17, (obs, al)[j % 2 == 0], .5, .1, 1, .35, .05, .35)
        for i in (-1, 1): yaprak((0, .72, .66), (i*1, .12, -.32), (0, .1, 1), .85, .11, al, .5, .1, .9, .3, .05, .4); diken([(i*(.1+.09*j), -.3-.04*j, .74-.05*j) for j in range(3)], [(0, -1, .1)]*3, [.3, .26, .22], [.05]*3, m['dis'], (0xB08850, 0xFFF0D0), 8)
        tas((0, .72, .74), .14, 0xFF7A10, (.8, 1.2, .7), .9)
        with cer((0, -.4, .05), (.12+.13*s, 0, 0)):  # alt çene
            g = Govde()
            for i in (-1, 1): g.boru((i*.5, .1, .0), (i*.22, -.62, .42), .13, .12, 0xD8BC88, .1)
            g.elips((0, -.68, .48), (.2, .14, .14), 0xD8BC88, .12).kur('cene', kk, ((-.8, -1, -.3), (.8, .4, .8)), 60)
        for i in (-1, 1):  # dev dişler
            w = .06*sn(f, .1); boynuz([(i*.36, -.55, .5), (i*.62, -1.15, .78), (i*1.15, -1.38, 1.02+w), (i*1.62, -1.0, 1.15+w), (i*1.6, -.35, 1.1+w), (i*1.32, .02, 1.05+w)], .215, m['boynuz'], 20, uc=(0x6A3A1C, 0xF0DCB0))
            for a, b, r in (((.44, -.75, .58), (.5, -.9, .65), .235), ((.72, -1.24, .83), (.88, -1.31, .9), .225)): silindir((i*a[0], a[1], a[2]), (i*b[0], b[1], b[2]), r, r, al, 28)
            for j in range(3): yaprak((i*(.66+.05*j), .55-.2*j, .1), (i*1, .5-.4*j, -.15), (i*.3, 0, 1), .62-.08*j, .2, (obs, al, obs)[j], .4, .15, 1, .35, .05, .3)
    P = q.normal(0, 1, (260, 2))*A((.75, .22)); a = q.uniform(0, 1, 260); taneler([ek(x*(1+.3*k_), -1.45+y+.0, .3+.6*x*y) for (x, y), k_ in zip(P, a)], q.uniform(.008, .03, 260), km) if 0 else None

# ---------- 5. Unutulan Firavun ----------
def yumruk(m, al, kv, acik, renk=0xE0A038, tirnak=None, n=88):
    """Dev el: avuç yerel −z'ye, parmaklar +y'ye, sırtı +z'ye. acik: 1 açık, 0 yumruk. Sağ el (başparmak −x)"""
    g = Govde().elips((0, 0, 0), (.42, .4, .19), renk).boru((0, -.35, 0), (0, -.62, 0), .25, .22, renk, .1); uc = []
    for j in range(4):
        x = -.31+.205*j; L = (.36, .42, .4, .32)[j]; p = A((x, .32-.03*abs(j-1.4), .03)); a = .15+.1*(1-acik)
        for h in range(3):
            q = p+A(((x*.28)*acik*.6, math.cos(a), -math.sin(a)))*L*(1, .78, .62)[h]; g.boru(p, q, (.115, .1, .085)[h], (.1, .085, .055)[h], renk, .035); n_ = A((0, math.sin(a), math.cos(a))); yaprak(p+n_*.075-(q-p)*.08, q-p, n_, np.linalg.norm(q-p)*1.1, (.12, .105, .085)[h], al if h != 1 else kv, .6, .08, .8, .35, .03, .3); p = q; a += .2+1.25*(1-acik)
        uc.append((p, A((0, math.cos(a-.2-1.25*(1-acik)), -math.sin(a-.2-1.25*(1-acik))))))
    p = A((-.34, -.12, -.02)); b = p+A((-.3, .22, -.06-.1*(1-acik))); c = b+A((-.08+.18*(1-acik), .28, -.05-.12*(1-acik))); g.boru(p, b, .14, .11, renk, .06).boru(b, c, .1, .06, renk, .03); uc.append((c, c-b)); yaprak(b+A((0, -.02, .08)), c-b, (-.3, 0, 1), .34, .11, al, .6, .08, .8, .35, .03, .3)
    g.kur('el', m, ((-1.05, -.8, -.95), (.75, 1.5, .4)), n); 
    if tirnak:
        for p, d in uc: d = d/np.linalg.norm(d); boynuz([p-d*.03, p+d*.12+A((0, 0, .015)), p+d*.24-A((0, 0, .05))], .055, tirnak, uc=(0x3A1A10, 0xFFE8B0))
def b_firavun(f):
    m = malzeme(); s = sn(f); al = zirh('al2', 0xF4B840, 1, .2, 0xFFF8DC); lp = zirh('lapis', 0x1840B8, .5, .2, 0xB0D0FF, None, 3, 1); MN = mat('altinm', 'nokta', metal=.75, puruz=.24, kat=.6, kabart=('gurultu', 30, .12)); cy = nur('cy', 0x28E8FF); obs = zirh('obsd2', 0x3A2E58, .5, .22, 0xE0D0FF, None, 3, 1); AL, LA = A(hx(0xF2B038)), A(hx(0x1434A8))
    # kum/ruh kuyruğu: sarılan sargılar
    for j in range(7): t = j/6; a = sn(f, -.13*j)*.2*t; k = ek(a, -1.3-1.0*t, -.3-.2*t); w = .95*(1-t)**.8+.08; n = [k+ek(math.sin(h)*w, .13*math.sin(h*1+1)+.02*j, math.cos(h)*w*.6) for h in np.linspace(-2.3, 2.3, 9)]; tup(n, [.03, .1*(1-.5*t), .125*(1-.5*t), .1*(1-.5*t), .03], MN, lambda c: 0*c+YON, (0x8A6428, 0xE8C888, 0xFFF0C8) if j % 2 else (0x102468, 0x2858D0, 0xF0C050), 30, 140, 8, .05, .06)
    hale(ek(0, -1.35, -.6), .95, 0x18B8E8, .5, .1)
    with cer(ek(0, -1.2+.03*s, .1), (0, 0, 0)):  # geniş gerdanlık + göğüs çekirdeği
        for r_, (n, L, w, mm) in enumerate(((13, .98, .15, al), (13, .74, .13, lp), (11, .5, .11, al))):
            for j in range(n): a = (j/(n-1)-.5)*2.9; yaprak(ek(math.sin(a)*.42, .42-math.cos(a)*.12, .1+.09*r_), ek(math.sin(a)*1.25, -math.cos(a)*.85, .12-.1*r_), YON, L, w, mm, .4, .12, .7, .5, .035, .35)
        tas(ek(0, -.16, .52), .22, 0x20D8FF, (1, 1, 1), .9, .7); lamba(ek(0, -.2, .95), 12, 0x40E0FF); boynuz([ek(.1*0, .02, .5), ek(0, .04, .52)], .01, al)
        for i in (-1, 1): yaprak(ek(0, -.38, .5), ek(i*1, .62, -.1), YON, .62, .11, al, .5, -.1, 1, .3, .04, .4)
    with cer(ek(0, .3+.05*s, .55), (-.02+.03*s, .05*sn(f, .25), 0), 1.34):
      with cer((0, 0, 0), (EG-.06, 0, 0)):
        # nemes başlığı
        def W(v): return np.where(v > .1, .92*np.sqrt(np.clip(1-((v-.1)/1.0)**2, 0, 1))**.8, .92+.26*np.sin(np.clip((.1-v)/1.15, 0, 1)*2.4))+.004
        def Z(u, v): q = u/W(v); return .28*(1-np.abs(q)**2.4)-.12*np.clip(-v, 0, 2)+.022*np.sign(np.sin(v*30+np.abs(q)*4))*np.minimum(1, 3*np.abs(np.sin(v*30+np.abs(q)*4)))
        def R(u, v, z): k = (np.sin(v*30+np.abs(u/W(v))*4) > 0)[..., None]; c = np.where(k, AL, LA*1.1); return np.where((np.abs(u/W(v)) > .93)[..., None], AL, c)
        yuz(W, Z, R, -1.05, 1.1, MN, 200, 300, .2)
        # altın yüz
        G = lambda u, v, a, b, x, y: np.exp(-((u-a)/x)**2-((v-b)/y)**2); S2 = lambda x: 1/(1+np.exp(-x))
        def WF(v): return .56*np.clip(1-np.abs((v-.02)/.86)**3.2, 0, 1)**.42*(1-.16*np.clip(-v, 0, 1))+.003
        def ZF(u, v):
            a = np.abs(u); q = a/WF(v); z = .62*np.clip(1-q**2.6, 0, 1)**.5+.05; z += .24*G(a, v, 0, -.12, .085, .2)*(v < 5)+.12*np.exp(-(a/.06)**2)*S2((v+.28)*40)*S2((.42-v)*14)*(1-.6*np.clip(v+.1, 0, 1))+.05*G(a, v, .085, -.24, .05, .05)  # burun
            z += .13*np.exp(-((v-.29-.36*a)/.05)**2)*S2((a-.05)*40)*S2((.47-a)*30)  # kaş
            z -= .13*G(a, v, .235, .2, .15, .1)  # göz çukuru
            z += .06*G(a, v, .3, -.12, .15, .16)  # elmacık
            z += .10*G(a, v, 0, -.46, .16, .045)+.09*G(a, v, 0, -.55, .13, .04)-.11*np.exp(-((v+.47+.28*a**1.5)/.016)**2)*S2((.2-a)*40)+.09*G(a, v, 0, -.74, .15, .08); return z  # dudak, çene
        def RF(u, v, z): a = np.abs(u); c = np.zeros(u.shape+(3,))+AL*1.02; ks = (np.abs(v-.29-.36*a) < .045) & (a > .07) & (a < .46); c[ks] = LA*.6; k2 = (((a-.25)/.21)**2+((v-.19-.2*(a-.25))/.115)**2 < 1); c[k2] = A(hx(0x0A0E30)); return c
        yuz(WF, ZF, RF, -.83, .87, MN, 220, 280, 0)
        for i in (-1, 1): onde(tas_goz, (i*.235, .17, .53), (i*.28, -.02, 1), .095, 0x28D8F0, al, .4); yaprak((i*.5, -.05, .3), (i*.12, -1, 0), (i*.6, 0, 1), .8, .1, lp, .4, .05, .7, .4, .04, .3)
        # kaş bandı, uraeus kobrası, sorguç
        n = [(math.sin(a)*.72, .72+.06*math.cos(a), .16+.36*math.cos(a)) for a in np.linspace(-1.5, 1.5, 9)]; tup(n, [.075]*9, MN, lambda c: 0*c+A((0, 0, 1)), (0xB07818, 0xFFD060, 0xFFE8A0), 30, 200, 6, .06, .05)
        tup([(0, .72, .55), (0, .8, .72), (.04*s, 1.0, .66), (.03*s, 1.16, .74), (0, 1.2, .9)], [.085, .1, .09, .085, .06], MN, lambda c: 0*c+A((0, 1, -.6)), (0x0C2C90, 0x2A60E0, 0xFFD060), 40, 200, 9, .05, .08)
        for i in (-1, 1):
            for j in range(4): yaprak((0, .84+.05*j, .66), (i*1, .1+.4*j, .05), (0, 0, 1), .36-.04*j, .1, (al, lp)[j % 2], .3, .05, 1, .4, .03, .3)
            onde(goz, (i*.045, 1.22, .92), (i*.6, .2, 1), .022, 0xFF5020, 0x102468)
            for j in range(4): yaprak((i*(.16+.17*j), .82-.03*j, .42-.08*j), (i*(.12+.22*j), 1, -.12), (i*.2, 0, 1), .85-.12*j, .13, (lp, al)[j % 2], .4, .05, 1.1, .4, .035, .3)
        yaprak((0, .85, .4), (0, 1, -.12), (0, 0, 1), 1.0, .16, al, .4, .05, 1.1, .4, .035, .3)
        tup([(0, -.78, .55), (0, -1.05, .62), (0, -1.32, .7), (0, -1.45, .82)], [.1, .11, .12, .08], MN, lambda c: 0*c+A((0, 0, -1)), (0x0C2C90, 0x2A60E0, 0xFFD060), 40, 160, 8, .07, .1)
    # dev eller
    h = .1*sn(f, .2)
    with cer(ek(-1.98, -.62+h, .75), (EG+.35, .15, .3+.08*s), .95): yumruk(MN, al, lp, .66+.14*sn(f, .3), tirnak=m['boynuz'])
    hale(ek(-1.98, -.62+h, .3), .75, 0x18B8E8, .35, 0)
    with cer(ek(1.92, -.45-h, .7), (0, 0, 0)):
        with cer((0, 0, 0), (EG, 0, -.12+.05*s)):
            silindir((-.02, -1.55, -.2), (-.02, 1.55, -.2), .055, .055, MN if 0 else al, 24)
            for y_ in (-1.3, -.75, .6, .95, 1.25): silindir((-.02, y_, -.2), (-.02, y_+.12, -.2), .085, .085, lp, 20)
            boynuz([(-.02, 1.5, -.2), (-.02, 1.85, -.16), (-.3, 2.12, -.1), (-.62, 1.98, -.05), (-.6, 1.7, 0)], .12, m['boynuz'], uc=(0xF0B040, 0xFFF0B0)); tas((-.28, 1.78, -.08), .17, 0x20D8FF, (1, 1.2, 1), .9, .7)
            boynuz([(-.02, -1.5, -.2), (.12, -1.75, -.15), (.02, -1.95, -.1)], .07, m['boynuz'], uc=(0xF0B040, 0xFFF0B0))
            with cer((-.02, -.12, .1), (.1, 0, 1.45), (.84, -.84, .84) if 0 else .84): yumruk(MN, al, lp, .0)

# ---------- 6. Tuz Kalesi ----------
def onde(fn, k, y, *a, **b):  # yerel z'si öne bakan çerçevede göz
    with cer((0, 0, 0), (-math.pi/2, 0, 0)): fn((k[0], -k[2], k[1]), (y[0], -y[2], y[1]), *a, **b)
def kristal(k, yon, boy, r, m, sivri=.3):
    k = A(k, float); d = A(yon, float); d /= np.linalg.norm(d); silindir(k, k+d*boy*(1-sivri), r*.92, r, m, 6, r*.08); silindir(k+d*boy*(1-sivri), k+d*boy, r, r*.04, m, 6, r*.04)
def b_kale(f):
    m = malzeme(); s = sn(f); q = np.random.default_rng(12); pe = zirh('pe', 0xE8689C, .3, .24, 0xFFF0F8, None, 3, .9); be = zirh('be', 0xEBD8E4, .15, .25, 0xFFFFFF, None, 3, .8); ko = zirh('ko', 0x8A2A68, .4, .24, 0xFFB8DC, None, 3, 1); c1 = cam('c1', 0xFF5AA8, .55); c2 = cam('c2', 0xFFD0EC, .5); c3 = cam('c3', 0x9A70FF, .5); al = zirh('al2', 0xF4B840, 1, .2, 0xFFF8DC); pn = nur('pn', 0xFFD070)
    with cer(ek(0, -.25+.06*s, 0), (EG, 0, .03*sn(f, .25))):  # x sağ, y yukarı, z öne
        g = Govde().elips((0, .1, 0), (1.35, .78, .8), 0xD85A92).elips((0, -.35, .35), (.95, .42, .6), 0xB04078, .2); g.kur('g', zirh('gv', 'nokta', .25, .28, 0xFFE0F0, None, 3, .8), ((-1.6, -1, -1), (1.6, 1.1, 1.2)), 90)
        for r_ in range(3):  # kabuk plakaları
            n = 9-r_*2
            for j in range(n): a = (j/(n-1)-.5)*2.7; yaprak((math.sin(a)*(.85-.2*r_), .12+.22*r_+.18*math.cos(a), .5-.12*r_+.2*math.cos(a)), (math.sin(a)*1.2, -.62*math.cos(a)-.05, .3), (math.sin(a)*.5, .5, 1), .85-.1*r_, .27, (pe, be, ko)[(j+r_) % 3], .5, .3, .9, .4, .05, .3, tirtik=4)
        # kristal şehir
        K = [(0, 1.75, .27, c1), (-.42, 1.35, .2, c2), (.45, 1.45, .21, c3), (-.8, 1.05, .19, c3), (.86, .98, .19, c1), (-1.15, .7, .16, c1), (1.18, .72, .15, c2), (-.2, 1.0, .17, be), (.22, .95, .16, be), (-.62, .72, .15, be), (.66, .7, .15, pe), (0, .7, .19, pe), (-1.0, .45, .13, be), (1.02, .45, .13, be)]
        for j, (x, L, r, mm) in enumerate(K):
            z = .42 if j > 6 else -.05; k = A((x, .42-.16*x*x, z)); d = A((x*.38, 1, .0)); kristal(k, d, L, r, mm, .26); d = d/np.linalg.norm(d)
            for h in range(int(L*4)): w = k+d*(.22+h*.2); (kure(w+A((q.uniform(-.4, .4)*r, 0, r*.9)), .026, pn, (.7, 1.5, .5)) if .22+h*.2 < L*.66 else 0)
            if j in (0, 3, 4): silindir(k+d*L*.7, k+d*L*.76, r*1.25, r*1.25, al, 6, .01); boynuz([k+d*L*.97, k+d*(L+.24)], .03, m['boynuz'], uc=(0xF0B040, 0xFFF0B0))
        for j in range(16): x = q.uniform(-1.2, 1.2); kristal((x, .4-.2*x*x, q.uniform(.1, .6)), (x*.7+q.normal(0, .15), 1, q.uniform(0, .5)), q.uniform(.25, .5), .07, (c1, c2, c3)[j % 3], .5)
        # yüz: ağız çekirdeği, çene kristalleri, dört göz
        kure((0, -.5, .82), .2, nur('ck', 0xFF80C8), (1.3, .8, .5)); hale((0, -.5, .95), .62, 0xFF3A9A, .75, .2); lamba((0, -.55, 1.5), 12, 0xFF60B0)
        for i in (-1, 1):
            for j in range(3): yaprak((i*(.34-.1*j), -.28-.03*j, .9), (i*(-.25+.12*s-.1*j), -1, .1), (i*.4, .1, 1), .5-.07*j, .1, (ko, be, al)[j], .5, -.1, 1, .3, .04, .4)
            kure((i*.36, -.2, .92), .25, ko, (1.25, .8, .8)); kure((i*.78, -.08, .76), .17, ko, (1.2, .8, .8)); yaprak((i*.02, -.1, 1.2), (i*1, .36, -.3), (0, .35, 1), 1.05, .11, be, .6, .1, .9, .3, .05, .4)
            onde(goz, (i*.36, -.22, 1.12), (i*.22, -.12, 1), .125, 0xFFB030, 0x8A2A68, .9, 'yatay', .3, (1.35, .8), .9, 1.1); onde(goz, (i*.8, -.1, .9), (i*.4, -.05, 1), .08, 0xFFE080, 0x8A2A68, 1, 'yatay', .3, (1.2, .9), 1, 1.1)
            # kollar ve kıskaçlar
            w = .1*sn(f, .25*(i > 0)); boynuz([(i*.95, -.1, .2), (i*1.5, -.35, .4), (i*1.8, -.3+w, .55), (i*1.95, -.1+w, .6)], .24, m['boynuz'], uc=(0xD85A92, 0xD85A92))
            for j in range(3): yaprak((i*(1.05+.28*j), -.15-.1*j, .45+.08*j), (i*1, -.25+.35*j, .1), (i*.1, .4, 1), .55, .24, (be, pe, ko)[j], .6, .15, .8, .4, .05, .3)
            with cer((i*1.98, -.28+w, .6), (0, 0, -i*(.12+.06*s)), 1.05):
                yaprak((0, -.1, 0), (i*.12, 1, 0), (0, 0, 1), 1.55, .42, pe, .55, .1, .8, .32, .08, .35, tirtik=6); yaprak((i*.02, .0, .16), (i*.12, 1, 0), (0, 0, 1), 1.1, .2, be, .55, .1, .9, .32, .05, .5)
                with cer((-i*.3, .15, .05), (0, 0, i*(.28+.2*sn(f, .1)))): yaprak((0, 0, 0), (0, 1, 0), (0, 0, 1), 1.0, .24, ko, .5, .1, .8, .3, .07, .35, tirtik=6)
                for j in range(4): kristal((i*(.25+.06*j), .05+.22*j, .1), (i*1, .5+.2*j, .2), .42-.05*j, .08, (c1, c2, c3, c1)[j], .5)
            for j in range(4):  # bıçak bacaklar
                a = .1*sn(f, .2*j+.5*(i > 0)); k = A((i*(.95-.18*j), -.45, .1+.1*j)); d = A((i*(.95-.2*j), -.45-.15*j+a, .1)); d /= np.linalg.norm(d); p = k+d*.65; yaprak(k, d, (0, .5, 1), .8, .13, pe, .6, .1, .8, .4, .05, .4); yaprak(p, (i*(.35-.05*j), -1, -.1), (0, .1, 1), .85-.05*j, .11, be, .6, -.12, 1, .25, .05, .4)
        for j in range(12): a = j/12*TAU; kristal((math.cos(a)*1.1, -1.35+.18*math.sin(a)+.05*sn(f, j/12), .2*math.sin(a)), (q.normal(0, .3), 1, .2), .22, .055, (c1, c2)[j % 2], .5)

# ---------- 7. Ay Kurdu ----------
def b_aykurdu(f):
    m = malzeme(); s = sn(f); gu = zirh('gu', 0x9AB4D8, .9, .2, 0xFFFFFF, None, 3, .8); la = zirh('la', 0x2C4690, .6, .22, 0xC8E4FF, None, 3, 1); bu = mat('bu', 'nokta', .25, .08, kat=1); K = 0x3A5490; q = np.random.default_rng(9)
    # hilal: uçları yukarı
    with cer(ek(0, 1.92+.04*s, .95), (EG, 0, .05*sn(f, .25)), .56):
        a = np.linspace(-1.1*math.pi, .1*math.pi, 70); R = 1.75; o = np.c_[R*np.cos(a), R*np.sin(a)]; b = np.linspace(a[-1], a[0], 70); u = (b-a[0])/(a[-1]-a[0]); ic = np.c_[np.cos(b), np.sin(b)]*(R-.62*np.sin(u*np.pi)**.8-.01)[:, None]
        for l, z0, kl, mm in ((1, -.1, .16, gu), (.985, .075, .03, nur('ay', 0xBFE4FF))):
            P = o*l if l == 1 else o*.95; Q = ic if l == 1 else ic*(1+.09*np.sin(u*np.pi))[:, None]; v = [(*p, z0) for p in np.r_[P, Q]]+[(*p, z0+kl) for p in np.r_[P, Q]]; n = 140; k = lambda i: 139-i; F = []
            for i in range(69): F += [(n+i, n+i+1, n+k(i+1), n+k(i)), (k(i), k(i+1), i+1, i), (i, i+1, n+i+1, n+i), (k(i+1), k(i), n+k(i), n+k(i+1))]
            ag('ay', v, F, mm, yumusak=False)
        for j in range(9): w = -math.pi/2+(j-4)*.33; yaprak((math.cos(w)*1.66, math.sin(w)*1.66, 0), (math.cos(w), math.sin(w), 0), (0, 0, 1), .42, .12, (la, gu)[j % 2], .4, .05, 1, .4, .04, .3)
        hale((0, -.6, 0), 2.1, 0x4A90FF, .5, -.1)
    # buz yelesi
    Y, N, L = [], [], []
    for r_ in range(4):
        for j in range(21): w = -1.25+(j/20)*(math.pi+2.5); e = .5+.1*r_; Y.append(ek(math.cos(w)*e, .1+math.sin(w)*e, .75-.22*r_)); N.append(ek(math.cos(w), math.sin(w), .5-.28*r_)+q.normal(0, .07, 3)); L.append((.85+.17*r_+.07*sn(f, j*.15+r_*.2))*q.uniform(.85, 1.12))
    diken(Y, N, L, [.15]*len(Y), bu, (0x0A2A9A, 0x8ADCFF), 6)
    with cer(ek(0, -.75, -.2)):  # göğüs + pençeler
        for i in (-1, 1):
            w = .1*sn(f, .25+.5*(i > 0)); boynuz([ek(i*.4, .1, .0), ek(i*1.05, .0, .1), ek(i*1.4, -.45+w, .35)], .3, m['boynuz'], uc=(K, K)); yaprak(ek(i*.6, .2, .2), ek(i*1, -.45+w, .3), YON, .95, .3, la, .6, .1, .9, .4, .05, .3); yaprak(ek(i*.75, .12, .32), ek(i*1, -.55+w, .3), YON, .65, .17, gu, .6, .1, .9, .4, .05, .3)
            kaya(ek(i*1.42, -.42+w, .35), .27, la, 4, 26, .06, (1, 1, .9))
            for j in range(4): boynuz([ek(i*1.42+(j-1.5)*.13, -.45+w, .5), ek(i*1.42+(j-1.5)*.2, -.72+w, .62), ek(i*1.42+(j-1.5)*.2, -.98+w, .5)], .075, m['dis'], uc=(0x3A60B8, 0xF4FCFF))
        for k in range(3):
            for i in (-1, 1): yaprak(ek(0, .1-.2*k, .3-.12*k), ek(i*.6, -.8, .05), YON, .68-.08*k, .2, (gu, la)[k % 2], .5, .1, .9, .35, .045, .3)
    for j in range(5): alev(ek((j-2)*.22, -1.15, -.3), ek((j-2)*.22, -1, -.2), .8+.1*sn(f, j*.3), .15, f, j*.27, (0xC0F0FF, 0x3A90FF, 0x1838B0))
    with cer(ek(0, .02+.05*s, 1.2), (-.3-.1*s, 0, .05*sn(f, .25)), 1.42):
        g = Govde().elips((0, .1, .05), (.44, .45, .36), K).boru((0, -.1, .05), (0, -.85, -.06), .27, .15, 0x5A78B8, .12)
        for i in (-1, 1): g.elips((i*.34, -.05, -.06), (.17, .32, .22), K, .1).elips((i*.22, -.35, .18), (.13, .22, .1), 0x5A78B8, .08)
        g.kur('b', ten('kurt', .2, .35, .5), ((-.7, -1.2, -.5), (.7, .7, .6)), 100); kil(g, kilmat(), 9000, .16, .006, lambda v, n: v[:, 1] > -.3, (0, .9, .1), sert=.35)
        yaprak((0, .12, .4), (0, -1, -.18), (0, -.1, 1), 1.1, .17, gu, .6, .08, .85, .3, .05, .5); kaya((0, -.93, .06), .095, la, 2, 26, .06, (1.2, .8, .8)); tas((0, .02, .46), .1, 0x60C8FF, (.8, 1.4, .8), .9)
        for i in (-1, 1):
            yaprak((i*.04, -.36, .33), (i*1, .55, .3), (0, -.5, 1), .78, .15, la, .5, -.1, 1, .3, .05, .4); yaprak((i*.1, -.42, .16), (i*.05, -1, -.18), (i*1, 0, .5), .55, .13, gu, .4, .02, 1, .3, .04, .2)
            onde_ = goz((i*.235, -.4, .2), (i*.42, -1, .5), .105, 0xD8F2FF, 0x2C4690, 1.0, 'yok', .55, (1.45, .85), .2, 1.2)
            yaprak((i*.27, .15, .28), (i*.42, .35, 1), (i*.2, -1, .3), .95, .24, la, -.5, -.1, .9, .3, .05, 0); yaprak((i*.28, .11, .32), (i*.42, .35, 1), (i*.2, -1, .3), .72, .13, gu, -.4, -.1, .9, .3, .03, 0)
            for j in range(3): yaprak((i*(.34+.04*j), -.2+.12*j, -.02-.02*j), (i*1, .5, -.35+.35*j), (i*.2, -1, .5), .62, .14, (gu, la, gu)[j], .3, .1, 1, .3, .04, .3)
            diken([(i*(.17-.02*j), -.45-.13*j, -.1) for j in range(4)], [(i*.08, -.15, -1)]*4, [.14, .16, .3, .16], [.045]*4, m['dis'], (0xB8D8F8, 0xFFFFFF), 8)
        with cer((0, -.05, -.14), (.55+.16*sn(f, .1), 0, 0)):
            g = Govde().boru((0, 0, -.05), (0, -.72, -.05), .22, .11, K).oy((0, -.4, .09), (.13, .4, .1), .04); g.kur('c', ten('kurt', .2, .35, .5), ((-.5, -1, -.4), (.5, .4, .3)), 60); yaprak((0, .0, -.14), (0, -1, .02), (0, 0, -1), .9, .15, gu, .5, .05, .9, .3, .04, .3)
            for i in (-1, 1): diken([(i*(.15-.02*j), -.42-.12*j, .0) for j in range(3)], [(i*.08, -.1, 1)]*3, [.13, .15, .26], [.04]*3, m['dis'], (0xB8D8F8, 0xFFFFFF), 8)
        kure((0, -.35, -.2), .13, nur('bz', 0xA8ECFF), (1, 1.4, .8)); hale((0, -.6, -.28), .55, 0x38A0FF, .75, .15); lamba((0, -.75, -.25), 14, 0x60C0FF)

# ---------- 8. Obsidyen Dev ----------
def b_obsidyen(f):
    m = malzeme(); s = sn(f); ob = zirh('ob', 0x4A2C7C, .3, .24, 0x8A5CD0, 0xFF5206, 1.7, .8); ok = zirh('ok', 0x34205E, .3, .2, 0x7048B0, None, 3, .8); ce = zirh('ce', 0x7A1C04, .2, .4, 0xFFB030, 0xFFC030, 4.5, .2); al = zirh('al2', 0xE89838, 1, .22, 0xFFF0C8); kr = cam('kr', 0xA848FF, .6); lv = nur('lv', 0xFF6A10); q = np.random.default_rng(21); n = 0
    with cer((0, 0, 0), (EG, 0, 0)):
        with cer((0, .05*s, 0)):  # gövde
            for k, r, o in (((-.55, .55, 0), .62, (1.1, .9, .8)), ((.55, .55, 0), .62, (1.1, .9, .8)), ((0, .75, -.25), .7, (1.3, .8, .8)), ((-.42, -.3, .05), .42, (1, 1, .9)), ((.42, -.3, .05), .42, (1, 1, .9)), ((0, -.72, 0), .42, (1.1, .9, .9)), ((-.16, -1.12, 0), .24, (1, 1, 1)), ((.2, -1.3, 0), .18, (1, 1, 1)), ((0, -1.55+.06*s, 0), .13, (1, 1.3, 1))): n += 1; kaya(k, r, (ob, ok)[n % 2], n, 22, .05, o)
            c = .3+.035*s; kure((0, .16, .42), c, ce); hale((0, .16, .3), 1.1, 0xFF5208, .8, .0); hale((0, .16, .8), .3, 0xFFD060, .9, .1); lamba((0, .16, 1.4), 40, 0xFF7A20)
            for j in range(9): a = j/9*TAU+.17; d = A((math.cos(a), math.sin(a), .0)); yaprak(A((0, .16, .42))+d*.33, d+A((0, 0, .12)), (d[0]*-.2, d[1]*-.2, 1), .5+.05*s, .17, (al, ok, ob)[j % 3], .5, .15, .9, .35, .05, .4)
            for j in range(4): alev(((j-1.5)*.2, -.95-.15*(j % 2), -.15), ((j-1.5)*.15, -1, 0), 1.0+.12*sn(f, j*.3), .19, f, j*.27, (0xFFD060, 0xFF5A08, 0x8A1880))
        with cer((0, 1.18+.07*sn(f, -.1), .45), (0, .06*sn(f, .25), 0), 1.12):  # baş: T yarıklı miğfer
            kaya((0, .05, 0), .42, ok, 31, 26, .05, (.95, 1.15, .8)); levha([(-.27, .02), (.27, .02), (.27, .13), (-.27, .13)], .24, .1, lv, .005, ayna=False); levha([(-.055, -.36), (.055, -.36), (.055, .06), (-.055, .06)], .24, .1, lv, .005, ayna=False); hale((0, .02, .4), .42, 0xFF6A10, .55, .02); yaprak((0, .1, .4), (0, 1, -.25), (0, .1, 1), .85, .2, ob, .5, .1, 1, .3, .06, .5)
            for i in (-1, 1):
                yaprak((i*.02, .27, .38), (i*1, .32, -.2), (0, .1, 1), .68, .13, al, .5, .1, 1, .3, .05, .4); yaprak((i*.27, -.02, .28), (-i*.12, -1, .05), (i*.6, 0, 1), .56, .17, ob, .5, .05, .8, .35, .06, .3); boynuz([(i*.32, .28, .05), (i*.72, .42, .1), (i*.9, .8, .2), (i*.68, 1.1, .3)], .17, m['boynuz'], uc=(0x2A1C48, 0xFF9A40))
        for i in (-1, 1):  # omuz + kol parçaları + yumruk
            w = .12*sn(f, .25+.5*(i > 0))
            with cer((i*1.32, .78+.05*sn(f, -.12), .1), (0, 0, -i*.2)):
                kaya((0, 0, 0), .66, ob, 50+i, 24, .05, (1.05, .9, .9)); yaprak((-i*.35, .15, .45), (i*1, -.1, -.1), (0, .4, 1), 1.15, .4, al, .6, .3, .8, .35, .06, .35)
                for j in range(5): kristal((i*(-.25+.17*j), .25-.05*j, .05-.1*(j % 2)), (i*(-.25+.32*j), 1, .1), (.8, 1.05, .95, .75, .5)[j], .13, kr if j % 2 else ok, .55)
            kaya((i*1.72, .02+w*.4, .2), .27, ok, 61, 20, .06); kaya((i*1.85, -.35+w*.7, .3), .24, ob, 62, 20, .06); hale((i*1.75, -.15+w*.5, .1), .5, 0xFF5A08, .5, -.1)
            with cer((i*1.8, -.98+w, .55), (0, 0, i*(.1+.06*s)), 1.05):
                kaya((0, .05, 0), .5, ob, 70+i, 26, .05, (1.05, .9, .9)); yaprak((0, .5, .3), (0, -1, .1), (0, .2, 1), .72, .3, al, .6, .1, .8, .35, .05, .4)
                for j in range(4): kaya((-.36+.24*j, -.33, .28), .19, (ok, ob)[j % 2], 80+j, 20, .08, (.75, 1, 1.1)); kaya((-.36+.24*j, -.52, .1), .15, ok, 90+j, 20, .08, (.8, 1, 1)); yaprak((-.36+.24*j, -.2, .42), (0, -1, -.3), (0, 0, 1), .3, .07, lv, .5, .3, 1, .4, .02)
                kaya((-i*.48, -.12, .22), .19, ob, 95, 20, .08, (.8, 1.2, 1))
        for j in range(14): a = j/14*TAU; kaya((math.cos(a)*2.1, -1.5+.3*math.sin(a)+.08*sn(f, j*.21), -.3), .05+.03*(j % 3), (ob, kr)[j % 2], j, 14, .05)

# ---------- 9. Kum Tanrısı ----------
def b_tanri(f):
    m = malzeme(); s = sn(f); al = zirh('al2', 0xF4B840, 1, .2, 0xFFF8DC); KU = mat('kumt', 'nokta', puruz=.75, kabart=('gurultu', 60, .5)); tz = mat('toz', 'nokta', puruz=.7); q = np.random.default_rng(17); S1 = lambda x: 1/(1+np.exp(-x)); ob = zirh('ob', 0x5A3040, .5, .2, 0xFFD8A0, 0xFF6A08, 2, 1); AC, KY = A(hx(0xD8924A)), A(hx(0x7A3614)); YT = zirh('yuzt', 'nokta', .35, .34, 0xFFC890, 0xFF6A08, 2.6, .7); YA, YK = A(hx(0x9A5A48)), A(hx(0x2A1230)); obk = zirh('obk', 0x3A2048, .5, .2, 0xFFC890, 0xFF6A08, 2.2, 1)
    with cer(ek(0, .72+.03*s, -.7), (EG, 0, f*TAU/16), 1.2):  # altın hale: 16 ışın, döngüde bir aralık döner
        for R, r_, mm in ((1.55, .07, al), (1.28, .035, nur('hl', 0xFFC040))): bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r_, major_segments=96, minor_segments=16); o = bpy.context.object; o.data.materials.append(mm); bpy.ops.object.shade_smooth()
        for j in range(32): a = j/32*TAU; yaprak((math.cos(a)*1.58, math.sin(a)*1.58, 0), (math.cos(a), math.sin(a), 0), (0, 0, 1), .62 if j % 2 == 0 else .34, .1, al, .5, .02, 1, .3, .035, .5)
        hale((0, 0, -.1), 2.0, 0xFF9A28, .45, -.15)
    with cer(ek(0, .3+.06*s, .3), (.02+.04*s, 0, 0), 1.42):
      with cer((0, 0, 0), (EG-.05, 0, 0)):
        G = lambda a, v, x0, y0, x, y: np.exp(-((a-x0)/x)**2-((v-y0)/y)**2); ag_ = .1+.045*sn(f, .1)
        def W(v): return np.where(v > .15, .8*np.sqrt(np.clip(1-((v-.15)/.95)**2, 0, 1))**.75, .8-.42*np.clip((.15-v)/1.3, 0, 1)**1.4)*(1+.02*np.sin(v*34+3*np.sin(v*9)))+.003
        def Z(u, v):
            a = np.abs(u); z = .68*np.clip(1-(a/W(v))**2.5, 0, 1)**.55; z += .15*G(a, v, 0, -.1, .13, .2)+.15*np.exp(-(a/.09)**2)*S1((v+.18)*13)*S1((.5-v)*12)
            z += .2*np.exp(-((v-.3-.4*a)/.075)**2)*S1((a-.04)*30)*S1((.6-a)*18); z -= .5*G(a, v, .31, .14, .18, .12); z += .13*G(a, v, .42, -.12, .13, .14)-.12*G(a, v, .4, -.42, .13, .22)
            z -= .5*S1((1-np.sqrt((a/.36)**2+((v+.5+.55*a*a)/ag_)**2))*9); z += .04*np.exp(-((np.sqrt((a/.38)**2+((v+.5+.55*a*a)/(ag_+.05))**2)-1.1)/.2)**2)+.12*G(a, v, 0, -.82, .17, .1)
            z += .013*np.sin(v*62+6*np.sin(u*3+1)+3*np.sin(v*7)); return z-.02*G(a, v, 0, .6, .3, .2)
        def R(u, v, z): t = np.clip((z-.1)/.75, 0, 1)[..., None]; k = (.86+.14*np.sin(v*62+6*np.sin(u*3+1)+3*np.sin(v*7)))[..., None]; a = np.abs(u); d = np.maximum(G(a, v, .31, .14, .19, .13)*1.3, S1((1.12-np.sqrt((a/.36)**2+((v+.5+.55*a*a)/ag_)**2))*14)); d = np.clip(d*1.3-.15, 0, .96)[..., None]; return (YK*(1-t)+YA*t)*k*(1-d)+A(hx(0x1C0604))*d
        yuz(W, Z, R, -1.05, 1.08, YT, 240, 320, .25)
        for i in (-1, 1):  # alev çukurları
            kure((i*.31, .1, .3), .06, nur('az', 0xFFD050), (1.8, .8, .6)); [alev((i*(.25+.07*h), .07, .42), (i*(.25+.3*h), 1, .3), (.42, .6, .44)[h]+.07*sn(f, .2*i+.3*h), .06, f, .3*i+.37*h, (0xFFE060, 0xFF6A08, 0xC01802)) for h in range(3)]; hale((i*.31, .12, .4), .26, 0xFF5A08, .22, .08)
            for j in range(4): yaprak((i*(.72+.02*j), .5-.3*j, .1), (i*1, .5-.3*j, -.1), (i*.2, 0, 1), .62-.06*j, .19, (al, ob)[j % 2], .5, .1, 1, .35, .05, .4)
            yaprak((i*.03, .52, .72), (i*1, .38, -.35), (0, .3, 1), .8, .1, al, .5, .1, 1, .3, .04, .4)
        for i in (-1, 1):
            yaprak((i*.36, .02, .60), (i*.62, -1, -.02), (i*.55, .1, 1), .92, .20, al, .55, .10, 1, .35, .05, .5); yaprak((i*.60, .10, .40), (i*.30, -1, -.05), (i*1, .1, .7), .95, .20, obk, .55, .10, 1, .4, .05, .5)
            boynuz([(i*.55, .72, .25), (i*1.02, 1.02, .42), (i*1.36, 1.55, .48), (i*1.22, 2.12, .36), (i*.92, 2.40, .22)], .25, m['boynuz'], 20, 0, uc=(0x5A2A18, 0xFFE8B8)); silindir((i*.60, .75, .26), (i*.78, .86, .33), .29, .27, al, 32)
            boynuz([(i*.24, -.38, .74), (i*.27, -.55, .82), (i*.22, -.76, .80)], .062, m['dis'], uc=(0xE0B070, 0xFFF6DC)); boynuz([(i*.13, -.66, .72), (i*.14, -.55, .80), (i*.12, -.44, .80)], .045, m['dis'], uc=(0xE0B070, 0xFFF6DC))
        yaprak((0, .46, .80), (0, -1, .10), (0, .15, 1), .62, .10, al, .6, -.06, 1, .3, .05, .6)
        kure((0, -.52, .12), .1, nur('ag', 0xFF9A30), (1.6, .6, .5)); hale((0, -.5, .3), .3, 0xFF5A08, .45, .05); lamba((0, -.52, .5), .8, 0xFF7A18)
        with cer((0, .62, .66), (-.35, 0, 0)): kure((0, 0, 0), .15, al, (1.25, .75, .5)); [yaprak((0, -.03*j-.01, .07), (i*1, .1-.12*j, -.25), (0, 0, 1), .26, .035, al if j else ob, .5, .1, 1, .3, .025, .3) for i in (-1, 1) for j in range(2)]; hale((0, 0, 0), .3, 0xFFC040, .4, .12)  # kapalı üçüncü göz
        for j in range(7): a = (j-3)*.27; yaprak((math.sin(a)*.68, .78-.12*abs(j-3)*.7, .32-.05*abs(j-3)), (math.sin(a)*1.1, 1, -.15), (math.sin(a)*.4, 0, 1), 1.0-.14*abs(j-3), .17, (ob, al)[j % 2], .5, .08, 1, .35, .05, .4)
        P, C, r = [], [], []  # yüzden akan kum
        for j in range(1500): x = q.normal(0, .42); t = (q.uniform()+f) % 1; P.append((x*(1-.35*t)+.05*math.sin(TAU*(t*2)+x*5), -.75-1.25*t-.12*abs(x), .45*(1-t)+q.normal(0, .07))); C.append(AC*q.uniform(.55, 1.1)); r.append(q.uniform(.008, .026)*(1-.5*t))
        taneler(P, A(r), tz, np.clip(A(C), 0, 1))
        for kat, (n_, y0, L, z0) in enumerate(((5, -.80, .62, .40), (4, -1.02, .74, .48), (3, -1.20, .80, .56), (1, -1.30, 1.05, .66))):
            for j in range(n_): x = (j-(n_-1)/2)*.235; yaprak((x, y0+.05*abs(x), z0-.25*abs(x)), (x*.55+.05*sn(f, .1*j+.2*kat), -1, .02), (x*.6, .15, 1), L, .15, (al, obk)[(kat+j) % 2], .5, .10, 1, .4, .045, .5)
    for i in (-1, 1):  # kumdan eller
        w = .1*sn(f, .25+.25*i)
        with cer(ek(i*1.98, -.72+w, .8), (EG+.25+.1*s, 0, i*-.22)):
            with cer((0, 0, 0), (.25, 0, math.pi-i*.1), (-i*1.12, 1.12, 1.12)):
                yumruk(obk, al, al, .55+.2*sn(f, .15), 0x4A2A50, m['boynuz']); silindir((0, -.5, 0), (0, -.66, 0), .27, .27, al, 32)
            P = [(q.normal(0, .15)*(1+t)+.1*math.sin(TAU*t+3*i), .6+.9*t, q.normal(0, .1)-.2) for t in ((q.uniform()+f) % 1 for _ in range(500))]; taneler(P, q.uniform(.008, .028, 500), tz, np.clip(AC*q.uniform(.5, 1.1, (500, 1)), 0, 1))

# ---------- 10. Serap ----------
def b_serap(f):
    m = malzeme(); s = sn(f); c = mat('ayna', 0xC8B0FF, .75, .14, kat=1, asinma=0xFFFFFF); c2 = zirh('ayna2', 0x7A3AD0, .6, .16, 0xF0C8FF, 0xFF2050, 2.4, 1); kz = zirh('kz2', 0xD0184A, .5, .18, 0xFFB0C0, None, 3, 1); al = zirh('gm', 0xE8D8FF, 1, .12, 0xFFFFFF); mv = nur('mv', 0xFF2A70); q = np.random.default_rng(6)
    def saydam(renk, a):
        g = D.materials.new('hy'); g.use_nodes = True; n = g.node_tree; N, L = n.nodes, n.links.new; N.clear(); o = N.new('ShaderNodeOutputMaterial'); x = N.new('ShaderNodeMixShader'); t = N.new('ShaderNodeBsdfTransparent'); e = N.new('ShaderNodeEmission'); e.inputs[0].default_value = (*hx(renk), 1); w = N.new('ShaderNodeLayerWeight'); w.inputs[0].default_value = .35; r = N.new('ShaderNodeMapRange'); r.inputs[3].default_value = a*.45; r.inputs[4].default_value = min(1, a*1.8); L(w.outputs['Facing'], r.inputs[0]); L(r.outputs[0], x.inputs[0]); L(t.outputs[0], x.inputs[1]); L(e.outputs[0], x.inputs[2]); L(x.outputs[0], o.inputs[0]); return g
    yuk = lambda x, y: .16*math.sin(min(abs(x), 2.1)/2.1*2.4)-.06*abs(x)
    def kanat(i, M, tam):
        for j in range(10):
            b = 1.35-.07*j; X = .34+.185*j; Y0 = .02-.03*j; d = (i*(.12+.13*j), -1, -.04); yaprak((i*X, Y0, .02+yuk(X, 0)-.012*j), d, (0, 0, 1), b, .16, M[j % len(M)], .25, .03, 1.2, .5, .035, .3)
            if tam: yaprak((i*(X+.04+.018*j), Y0-.35*b, .085+yuk(X, 0)-.012*j), d, (0, 0, 1), b*.5, .024, mv, .2, .02, 1, .4, .012)
        if i > 0 and tam:
            for n, z, kl, mm in (([(.2, .72), (.62, .5), (1.2, .28), (1.75, -.02), (2.3, -.6), (1.72, -.36), (1.1, -.3), (.55, -.34), (.2, -.42)], .06, .1, c), ([(.34, .42), (.7, .3), (1.2, .1), (1.6, -.12), (1.2, -.16), (.7, -.14), (.34, -.16)], .15, .05, c2), ([(.2, .86), (.64, .62), (1.24, .38), (1.84, .06), (2.45, -.75), (1.78, -.12), (1.2, .2), (.62, .42), (.2, .6)], .1, .1, al)): levha(n, z, kl, mm, .03, yuk)
    def govde(M):
        govdele([(-1.15, 0, .12, .1), (-.95, .02, .26, .2), (-.4, .08, .3, .27), (.2, .08, .24, .24), (.8, .03, .15, .16), (1.4, -.03, .08, .09), (2.0, -.1, .012, .015)], M, us=1.5)
    for h, (dx, dy, dz, a) in enumerate(((.2, .3, -.3, .26), (-.2, .42, -.45, .2), (0, .8, -.6, .14))):  # hayalet kopyalar
        k = sn(f, h*.33); hy = saydam((0xFF3A90, 0x6A5AFF, 0xB040FF)[h], a*(1+.4*k))
        with cer((0, 0, 0), (.5, 0, 0)):
            with cer((dx*(1+.6*k), dy*.9, dz), (0, .05*k, math.pi), 1.0): govde(hy); [kanat(i, [hy], 0) for i in (-1, 1)]
    for o in D.objects:
        if o.type == 'MESH': _gizle(o)
    with cer((0, 0, 0), (.5, 0, 0)):
      with cer((0, .1, .1+.08*s), (0, .09*sn(f, .25), math.pi), 1.04):
          govde(c); yaprak((0, -.75, .3), (0, 1, -.1), (0, 0, 1), 2.6, .18, c2, .5, .02, .9, .3, .04, .5); yaprak((0, -.95, .3), (0, 1, .04), (0, 0, 1), .8, .11, al, .6, 0, .9, .4, .05, .6)
          # kırık ayna kokpit: iki yarım, arada sızan ışık
          kure((0, .3, .36), .15, mv, (.8, 2.4, .7)); hale((0, .32, .5), .6, 0xFF1A60, .65, .15); lamba((0, .4, .9), 8, 0xFF3A80)
          for j, (x, y, a) in enumerate(((-.07, -.1, .16), (.08, -.05, -.12), (-.05, .4, -.2), (.07, .48, .22))): yaprak((x*1.4, y, .47-.08*(j > 1)), (a+x, 1, -.12), (x*5, 0, 1), .52, .1, c, .5, .05, 1, .35, .03, .3)
          for i in (-1, 1):
              with cer((i*.1, 0, 0), (0, i*(-.05-.13*s), 0)): kanat(i, [c, c2, kz], 1)
              if i > 0: pass
              yaprak((i*.13, .2, .16), (i*.12, 1, -.1), (i*.7, 0, 1), 1.4, .16, al, .35, .02, .9, .25, .035, .3); silindir((i*.3, -1.12, .06), (i*.27, -.2, .1), .17, .12, c2, 24); silindir((i*.3, -1.2, .06), (i*.3, -1.02, .06), .185, .19, al, 24); alev((i*.3, -1.15, .06), (0, -1, 0), .75+.12*sn(f, i*.25), .15, f, i*.2, (0xFFC0E0, 0xFF2A80, 0x5A18C8), .08)
              boynuz([(i*.16, 1.15, .02), (i*.36, 1.5, .1), (i*.22, 2.0, .02), (i*.04, 2.28, -.1)], .1, m['boynuz'], uc=(0x2A0C60, 0xFF70B8)); boynuz([(i*.7, .3, .1), (i*.95, .8, .15), (i*.82, 1.35, .05)], .1, m['boynuz'], uc=(0x2A0C60, 0xFF70B8)); boynuz([(i*1.3, .1, .1), (i*1.55, .5, .15), (i*1.45, .95, .05)], .08, m['boynuz'], uc=(0x2A0C60, 0xFF70B8))
              yaprak((i*.12, -.85, .22), (i*.5, -1, .55), (i*1, 0, .4), .8, .16, kz, .2, .05, 1, .4, .04, .3)
    for j in range(18):  # havada ayna kırıkları
        a = j/18*TAU; r = q.uniform(1.5, 2.4); o = kaya(ek(math.cos(a)*r, math.sin(a)*r*.75+.06*sn(f, j*.19), -.3), q.uniform(.05, .13), (c, c2, kz)[j % 3], 200+j, 7, .03, (1, 1.6, .3), tuple(q.uniform(-1, 1, 3)+A((0, .25*sn(f, j*.11), 0))))

#EKLE
AYAR = {
 'b_serap': dict(genis=6.1, px=420, kaydir=(0, .05), isik=((1, .25, .5), (.55, .35, 1))),
 'b_tanri': dict(genis=7.5, px=420, kaydir=(0, .56), ana=1.8, isik=((1, .5, .16), (.5, .6, 1))),
 'b_obsidyen': dict(genis=5.9, px=420, kaydir=(0, .1), ana=1.7, isik=((1, .42, .12), (.6, .4, 1))),
 'b_aykurdu': dict(genis=5.7, px=420, kaydir=(0, .45), isik=((.55, .75, 1), (.35, .6, 1))),
 'b_kale': dict(genis=5.8, px=420, kaydir=(0, .15), ana=1.6, isik=((1, .45, .6), (.45, .7, 1))),
 'b_mamut': dict(genis=5.4, px=420, kaydir=(0, .1), ana=1.7, isik=((1, .5, .18), (.4, .55, 1))),
 'b_uckobra': dict(genis=6.0, px=420, kaydir=(0, .15), isik=((1, .5, .2), (.3, .9, .85))),
 'b_kanat': dict(genis=6.8, px=420, kaydir=(0, .3)),
 'b_firavun': dict(genis=6.0, px=420, kaydir=(0, .02), isik=((1, .6, .25), (.25, .8, 1))),
 'b_ejder': dict(genis=6.1, kaydir=(0, .1), px=420),
}
