"""Kızıl Kum: dikeyde dikişsiz kayan 3D arka plan zeminleri.
Kullanım: python modeller/zemin.py <ad> [--on]   → /opt/b3d/son/z_<ad>.jpg  (--on: 400 px önizleme → /opt/b3d/on/z_<ad>.jpg)
          python modeller/zemin.py bulut | hepsi | boya <ad> (basımı tekrarlamadan yalnız renk ayarı)"""
import sys, os, time; K_ = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, K_)
from kit import *
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.spatial import cKDTree
from PIL import Image
A = np.array; P = 10.0; LX = 8.0; EG = 38; W = 5.6; ON = '--on' in sys.argv; TAU = 2*math.pi
NX, NY = 1000, 1250; PAY = .3  # gürültü ızgarası (x: -4..4, y: 0..10), dikiş payı (birim)
XX, YY = np.meshgrid(np.arange(NX)/NX*LX-LX/2, np.arange(NY)/NY*P-P/2, indexing='ij')

# ---------- dönemli gürültü takımı ----------
def fbm(tohum, us=1.8, k0=.12, k1=30, sx=1, sy=1):
    """Tayfsal, iki eksende dönemli gürültü; std=1. us: pürüz azalması, k0/k1: çevrim/birim"""
    g = np.random.default_rng(tohum).normal(size=(NX, NY)); f = np.fft.rfft2(g); kx = np.fft.fftfreq(NX, LX/NX)[:, None]*sx; ky = np.fft.rfftfreq(NY, P/NY)[None]*sy
    k = np.hypot(kx, ky); a = np.where(k > 0, np.maximum(k, k0)**-us, 0)*np.exp(-(k/k1)**2)*(1-np.exp(-(k/k0)**2)); r = np.fft.irfft2(f*a, s=(NX, NY)); return (r-r.mean())/r.std()
def kay(h, dx, dy): i, j = np.meshgrid(np.arange(NX), np.arange(NY), indexing='ij'); return map_coordinates(h, [i+dx*NX/LX, j+dy*NY/P], order=1, mode='grid-wrap')
def bul(h, s): return gaussian_filter(h, s*NX/LX, mode='wrap')
def yum(a, b, t): t = np.clip((t-a)/(b-a), 0, 1); return t*t*(3-2*t)
def kar(a, b, t): t = np.asarray(t)[..., None]; return a*(1-t)+b*t
def R(h): return A(hx(h))
def vor(n, tohum, ezx=0, ezy=0, relax=3):
    """Dönemli Voronoi: (kenara uzaklık, hücre no, hücre merkezine göre dx, dy)"""
    q = np.random.default_rng(tohum); p = q.uniform(0, 1, (n, 2))*(LX, P); kut = np.stack([(XX+LX/2+ezx) % LX, (YY+P/2+ezy) % P], -1).reshape(-1, 2) % (LX, P)
    s = np.random.default_rng(1).uniform(0, 1, (n*60, 2))*(LX, P)
    for _ in range(relax):
        i = cKDTree(p, boxsize=(LX, P)).query(s)[1]; d = (s-p[i]+A((LX, P))/2) % (LX, P)-A((LX, P))/2; c = np.maximum(np.bincount(i, minlength=n), 1); p = (p+np.stack([np.bincount(i, d[:, k], n)/c for k in (0, 1)], -1)*.8) % (LX, P)
    _, i = cKDTree(p, boxsize=(LX, P)).query(kut, k=3); far = lambda a: (a+A((LX, P))/2) % (LX, P)-A((LX, P))/2
    a = far(kut-p[i[:, 0]]); e = np.full(len(kut), 9.)
    for k in (1, 2): b = far(p[i[:, k]]-p[i[:, 0]]); L = np.linalg.norm(b, axis=1)+1e-9; e = np.minimum(e, L/2-(a*b).sum(1)/L)
    return e.reshape(NX, NY), i[:, 0].reshape(NX, NY), a[:, 0].reshape(NX, NY), a[:, 1].reshape(NX, NY)
def kumul(sira, tohum, ez=.5, egik=.35, a=.72):
    """Keskin sırtlı, bir yanı yatık bir yanı dik kumul dalgası 0..1"""
    f = sira*YY/P+egik*XX+ez*fbm(tohum, 2.6, .12, 1.2)+.014*fbm(tohum+1, 1.8, .6, 5); s = f % 1; u = np.where(s < a, s/a, (1-s)/(1-a)); return np.where(s < a, u**1.35, u**1.1)
def dalgacik(tohum, sira=130): return np.sin(TAU*sira*YY/P+1.8*TAU*fbm(tohum, 2.2, .3, 3)+XX*9)
def alan(x, y, r): dy = (YY-y+P/2) % P-P/2; return np.exp(-(((XX-x)**2+dy**2)/r**2)**1.6)
def fark(y): return (YY-y+P/2) % P-P/2

# ---------- sahne ----------
class S: pass
def kur(ana, dolgu, sis, z=(-.2, 1.5), sisg=.62, gok=.12, gokr=(0x1A2350, 0x384C90), ornek=14, sisp=.8):
    """ana/dolgu: (yön, güç, renk, açı) güneş/ay"""
    S.sis = sis; S.z = z; S.sisg = sisg; S.sisp = sisp; S.m = {}; S.yig = {}; S.q = np.random.default_rng(4); S.isiklar = []
    px = 400 if ON else 720; H = (P+PAY)*math.cos(math.radians(EG)); s = sahne(px, 1, EG, 20 if ON else ornek); s.render.resolution_y = round(px*H/W); s.camera.data.ortho_scale = max(H, W); s.camera.data.clip_end = 200
    s.render.film_transparent = False; s.view_settings.exposure = 0; s.render.threads_mode = 'FIXED'; s.render.threads = 2; s.cycles.max_bounces = 3; s.cycles.adaptive_threshold = .03; s.render.image_settings.color_depth = '16'; s.render.image_settings.color_mode = 'RGB'; s.cycles.sample_clamp_indirect = 3
    for l in [o for o in D.objects if o.type == 'LIGHT']: D.objects.remove(l)
    for yon, guc, renk, aci in (ana, dolgu): g = D.lights.new('g', 'SUN'); g.energy = guc; g.angle = aci; g.color = hx(renk); o = D.objects.new('g', g); o.rotation_euler = Vector(yon).to_track_quat('-Z', 'Y').to_euler(); s.collection.objects.link(o)
    n = s.world.node_tree; n.nodes['Background'].inputs[1].default_value = gok; e = [x for x in n.nodes if x.type == 'VALTORGB'][0].color_ramp.elements
    for i, x in enumerate(e): x.color = (*(R(gokr[0])*(1-i/4)+R(gokr[1])*i/4), 1)
def malz(ad, puruz=.85, metal=0, isi=0, sis=1, kat=0, noktaisi=False, puruzlu=True, gecir=0):
    """Köşe renkli malzeme; renk.a = pürüz çarpanı; 'isi' özniteliği ışıma; yüksekliğe göre sis"""
    if ad in S.m: return S.m[ad]
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; N = n.nodes; L = n.links.new; p = N['Principled BSDF']; a = N.new('ShaderNodeAttribute'); a.attribute_name = 'renk'
    L(a.outputs['Color'], p.inputs['Base Color']); p.inputs['Metallic'].default_value = metal; p.inputs['Coat Weight'].default_value = kat; p.inputs['Transmission Weight'].default_value = gecir
    M = N.new('ShaderNodeMath'); M.operation = 'MULTIPLY'; M.inputs[1].default_value = puruz; L(a.outputs['Alpha'], M.inputs[0]); L(M.outputs[0], p.inputs['Roughness'])
    if isi: L(a.outputs['Color'], p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = isi
    if noktaisi: b = N.new('ShaderNodeAttribute'); b.attribute_name = 'isi'; L(b.outputs['Color'], p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = 1
    elif puruzlu and not isi: # taş dokusu: nesne içi olduğundan döşemeyi bozmaz
        t = N.new('ShaderNodeTexCoord'); g = N.new('ShaderNodeTexNoise'); g.inputs['Scale'].default_value = 14; g.inputs['Detail'].default_value = 6; L(t.outputs['Object'], g.inputs[0]); r = N.new('ShaderNodeMapRange'); r.inputs[1].default_value = .3; r.inputs[2].default_value = .7; r.inputs[3].default_value = .6; r.inputs[4].default_value = 1.2; L(g.outputs[0], r.inputs[0])
        x = N.new('ShaderNodeVectorMath'); x.operation = 'SCALE'; L(a.outputs['Color'], x.inputs[0]); L(r.outputs[0], x.inputs['Scale']); L(x.outputs[0], p.inputs['Base Color']); b = N.new('ShaderNodeBump'); b.inputs['Strength'].default_value = .35; b.inputs['Distance'].default_value = .02; L(g.outputs[0], b.inputs['Height']); L(b.outputs[0], p.inputs['Normal'])
    if sis:
        o = [x for x in N if x.type == 'OUTPUT_MATERIAL'][0]; g = N.new('ShaderNodeNewGeometry'); z = N.new('ShaderNodeSeparateXYZ'); r = N.new('ShaderNodeMapRange'); r.inputs[1].default_value = S.z[0]; r.inputs[2].default_value = S.z[1]; r.inputs[3].default_value = S.sisg*sis; r.inputs[4].default_value = 0
        e = N.new('ShaderNodeEmission'); e.inputs[0].default_value = (*hx(S.sis), 1); e.inputs[1].default_value = S.sisp; x = N.new('ShaderNodeMixShader'); L(g.outputs['Position'], z.inputs[0]); L(z.outputs[2], r.inputs[0]); L(r.outputs[0], x.inputs[0]); L(p.outputs[0], x.inputs[1]); L(e.outputs[0], x.inputs[2]); L(x.outputs[0], o.inputs[0])
    S.m[ad] = m; return m
def yer(Z, renk, isi=None, puruz=None, kat=0, girinti=.5):
    """Dönemli yükseklik haritasından zemin; girinti: çukur karartma/sırt aydınlatma"""
    S.Z = Z; k = sum(np.clip((Z-bul(Z, s))/s*g, -.45, .4) for s, g in ((.02, .5), (.08, .55), (.3, .5))); renk = np.clip(renk*(1+girinti*k)[..., None], 0, 1)
    b = 2 if ON else 1; j = np.arange(-int(NY*.27), int(NY*1.27), b); i = np.arange(NX//16, NX-NX//16, b); al = lambda h: h[np.ix_(i, j % NY)]
    x, y = np.meshgrid(i/NX*LX-LX/2, j/NY*P-P/2, indexing='ij'); v = np.stack([x, y, al(Z)], -1).reshape(-1, 3).astype('f'); a, c = x.shape; q = np.arange(a*c).reshape(a, c); f = np.stack([q[:-1, :-1], q[1:, :-1], q[1:, 1:], q[:-1, 1:]], -1).reshape(-1, 4)
    me = D.meshes.new('yer'); me.vertices.add(len(v)); me.vertices.foreach_set('co', v.ravel()); me.loops.add(f.size); me.loops.foreach_set('vertex_index', f.ravel().astype('i')); me.polygons.add(len(f)); me.polygons.foreach_set('loop_start', np.arange(0, f.size, 4, dtype='i')); me.polygons.foreach_set('use_smooth', np.ones(len(f), bool)); me.update()
    def oz(ad, r, s=None): r = np.stack([al(r[..., k]) for k in range(3)]+[al(s) if s is not None else np.ones(x.shape)], -1); q = me.color_attributes.new(ad, 'FLOAT_COLOR', 'POINT'); q.data.foreach_set('color', r.astype('f').ravel())
    oz('renk', renk, puruz)
    if isi is not None: oz('isi', isi)
    me.materials.append(malz('yer', 1 if puruz is not None else .9, kat=kat, noktaisi=isi is not None, puruzlu=False)); o = D.objects.new('yer', me); bpy.context.scene.collection.objects.link(o)
def h0(x, y): return float(map_coordinates(S.Z, [[(x+LX/2)/LX*NX], [(y+P/2)/P*NY]], order=1, mode='grid-wrap')[0])

# ---------- toplu ağ kurucu ----------
def don3(z=0, x=0, y=0): c = lambda a: (math.cos(a), math.sin(a)); (a, b), (d, e), (g, h) = c(z), c(x), c(y); return A([[a, -b, 0], [b, a, 0], [0, 0, 1]])@A([[1, 0, 0], [0, d, -e], [0, e, d]])@A([[g, 0, h], [0, 1, 0], [-h, 0, g]])
def ekle(m, v, f, renk, yer=(0, 0, 0), M=None, olc=1, duz=True, oyna=.12):
    v = np.asarray(v, float)*olc; v = v if M is None else v@M.T; v = v+A(yer); k = S.yig.setdefault(m, [[], [], [], [], 0]); c = np.asarray(R(renk) if np.isscalar(renk) else renk, float)*(1+S.q.uniform(-oyna, oyna)); c = np.broadcast_to(c, v.shape); k[0].append(v); k[1] += [tuple(int(i)+k[4] for i in x) for x in f]; k[2].append(c); k[3] += [not duz]*len(f); k[4] += len(v)
KF = [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
def kutu(m, x, y, z, a, b, h, renk, don=0, uc=1, M=None, oyna=.12): v = [(i*a/2*u, j*b/2*u, k) for k, u in ((0, 1), (h, uc)) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; ekle(m, v, KF, renk, (x, y, z), don3(don) if M is None else M, oyna=oyna)
def torna(m, pr, renk, yer=(0, 0, 0), M=None, n=14, duz=False, olc=1):
    v = [(r*math.cos(i/n*TAU), r*math.sin(i/n*TAU), z) for r, z in pr for i in range(n)]; f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(len(pr)-1) for i in range(n)]+[tuple(range(n))[::-1], tuple(range((len(pr)-1)*n, len(pr)*n))]; ekle(m, v, f, renk, yer, M, olc, duz)
def boru(m, n, r, renk, yer=(0, 0, 0), M=None, olc=1, kenar=9, uc=None, ince=24):
    n = A(n, float); t = np.linspace(0, 1, ince); s = np.linspace(0, 1, len(n)); from scipy.interpolate import CubicSpline; c = CubicSpline(s, n)(t) if len(n) > 2 else n[0]+(n[-1]-n[0])*t[:, None]; r = np.interp(t, np.linspace(0, 1, len(r)), r); d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]+1e-9; a = np.cross(d[0], (.31, .2, .93)); v = []
    for j in range(ince): a = a-(a@d[j])*d[j]; a /= np.linalg.norm(a); b = np.cross(d[j], a); v += [c[j]+(a*math.cos(i/kenar*TAU)+b*math.sin(i/kenar*TAU))*r[j] for i in range(kenar)]
    f = [(j*kenar+i, j*kenar+(i+1) % kenar, (j+1)*kenar+(i+1) % kenar, (j+1)*kenar+i) for j in range(ince-1) for i in range(kenar)]+[tuple(range(kenar))[::-1], tuple(range((ince-1)*kenar, ince*kenar))]
    c = R(renk) if uc is None else kar(R(renk), R(uc), np.repeat(t, kenar)); ekle(m, v, f, c, yer, M, olc, False)
_ic = {}
def kaya(m, x, y, z, r, renk, tohum=0, ez=(1, 1, .8), duz=True, bol=3):
    if bol not in _ic: bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=bol, radius=1); o = bpy.context.object; _ic[bol] = (A([v.co[:] for v in o.data.vertices]), [tuple(p.vertices) for p in o.data.polygons]); D.objects.remove(o)
    v, f = _ic[bol]; q = np.random.default_rng(tohum); k = q.normal(size=(14, 3)); k /= np.linalg.norm(k, axis=1)[:, None]; d = q.uniform(.62, .95, 14); s = np.min(d/np.maximum(v@k.T, .05), 1); ekle(m, v*np.minimum(s, 1.05)[:, None]*A(ez), f, renk, (x, y, z), don3(q.uniform(0, 6)), r, duz)
def lamba(x, y, z, g, renk=0xFF8A30, r=.05): S.isiklar.append((x, y, z, g, renk, r))
def alev(x, y, z, g=4, renk=0xFF8428, r=.022, uz=.05): kaya('alev', x, y, z, r, renk, 1, (1, 1, 1.5), False, 2); lamba(x, y-uz*.5, z+uz, g, renk)
def mesale(x, y, h=.2, g=4, renk=0xFF8428): z = h0(x, y); boru('tas', [(x, y, z-.05), (x, y, z+h)], [.012, .012], 0x4A3020, kenar=5, ince=2); alev(x, y, z+h+.02, g, renk)
def bitir(ad):
    for m in S.yig:
        v, f, c, d, _ = S.yig[m]; v = np.concatenate(v); c = np.concatenate(c); me = D.meshes.new(m); me.from_pydata(v.tolist(), [], f); me.polygons.foreach_set('use_smooth', d); a = me.color_attributes.new('renk', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.c_[c, np.ones(len(c))].astype('f').ravel()); me.materials.append(MAL[m](m))
        for dy in (-P, 0, P): o = D.objects.new(m, me); o.location.y = dy; bpy.context.scene.collection.objects.link(o)
    for x, y, z, g, r, b in S.isiklar:
        l = D.lights.new('m', 'POINT'); l.energy = g; l.color = tuple(c**.62 for c in hx(r)); l.shadow_soft_size = b
        for dy in (-P, 0, P):
            if abs(y+dy) < 7: o = D.objects.new('m', l); o.location = (x, y+dy, z); bpy.context.scene.collection.objects.link(o)
    for m in [x for x in D.materials if x.name == 'alev']: m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1)
    t = time.time(); bas(ham(ad)); print('BASIM %.0f sn' % (time.time()-t)); boya(ad)
MAL = dict(tas=lambda a: malz(a, .85), altin=lambda a: malz(a, .3, 1, sis=.5), alev=lambda a: malz(a, 1, isi=1.3, sis=0), cam=lambda a: malz(a, .08, 0, sis=.4, kat=1, isi=.35), parlak=lambda a: malz(a, .1, 0, kat=1, sis=.4, puruzlu=False), kemik=lambda a: malz(a, .6), bitki=lambda a: malz(a, .5, puruzlu=False), igne=lambda a: malz(a, 1, isi=.3, sis=0))

# ---------- renk ayarı ----------
def ham(ad): return '/opt/b3d/on/ham_%s%s.png' % (ad, '_on' if ON else '')
def boya(ad):
    b = D.images.load(ham(ad)); b.colorspace_settings.name = 'Non-Color'; w, h = b.size; g = np.empty(w*h*4, 'f'); b.pixels.foreach_get(g); g = g.reshape(h, w, 4)[::-1, :, :3].astype(float); D.images.remove(b); h, w = g.shape[:2]; T = round(h*P/(P+PAY)); py = h-T; u = np.linspace(0, 1, py)[:, None, None]
    r = g[:T].copy(); r[:py] = g[T:]*(1-u)+g[:py]*u  # üst ve alt pay birbirine karışır: dikiş yok
    if not ON and w < 1000: # küçük basım 1000 px'e dönemli büyütülür
        hh = round(1000*T/w); i, j = np.meshgrid((np.arange(hh)+.5)*T/hh-.5, np.clip((np.arange(1000)+.5)*w/1000-.5, 0, w-1), indexing='ij'); r = np.clip(np.stack([map_coordinates(r[..., k], [i, j], order=3, mode='grid-wrap') for k in range(3)], -1), 0, 1); w = 1000
    a = dict(ort=48, golge=0x0A0A22, sis=0x40407A, sisk=.10, doy=1.0, bulan=.6, parla=.5, gama=1.15); a.update(BOYA.get(ad, {})); o = w/1000; B = lambda x, s: np.stack([gaussian_filter(x[..., k], s, mode=('wrap', 'nearest')) for k in range(3)], -1)
    ek = a.get('ek'); r = ek(r) if ek else r
    r = B(r, a['bulan']*o) if a['bulan']*o > .3 else r; L = r@A((.3, .59, .11)); r = np.clip(L[..., None]+(r-L[..., None])*a['doy'], 0, 1)
    hh, ww = r.shape[:2]; m = A(Image.fromarray(np.clip(.5+.35*kay(fbm(77, 2.4, .15, 4), .3*fbm(78, 2.4, .15, 2), 0), 0, 1).T[::-1, 150:850].astype('f')).resize((ww, hh), Image.BILINEAR))[..., None]*a['sisk']
    s, k = A([(a['sis']>>i)&255 for i in (16, 8, 0)])/255, A([(a['golge']>>i)&255 for i in (16, 8, 0)])/255
    def son(G): x = r**a['gama']; e = yum(.72, 1, r.max(-1, keepdims=True)); x = x*(G*(1-e)+max(G, .95)*e); x = x*(1-m)+s*m; x = k+x*(1-k); p = np.clip(x.max(-1, keepdims=True)-.5, 0, 1)*x; x = x+a['parla']*(B(p, 5*o)+.8*B(p, 18*o)+.6*B(p, 50*o)); return 1-(1-np.clip(x, 0, 1))
    lo, hi = .1, 2.5
    for _ in range(9): G = (lo+hi)/2; q = (son(G)@A((.3, .59, .11))).mean()*255; lo, hi = (lo, G) if q > a['ort'] else (G, hi)
    x = np.clip(son(G)*255+np.random.default_rng(1).normal(0, .8, r.shape), 0, 255).astype('u1'); y = ('/opt/b3d/on/' if ON else '/opt/b3d/son/')+'z_%s.jpg' % ad; Image.fromarray(x).save(y, quality=88)
    d = x.astype('f'); print('%s %s ort=%.1f kazanc=%.2f dikis=%.2f komsu=%.2f' % (y, x.shape, (d@A((.3, .59, .11))).mean(), G, np.abs(d[0]-d[-1]).mean(), np.abs(d[1:]-d[:-1]).mean()))
BOYA = {}

# ---------- yapılar ----------
def piramit(x, y, r, n=22, don=.5, renk=0xE0B468, tepe=0xFFC040, z=None):
    z = (h0(x, y) if z is None else z)-.12; M = don3(don); h = r*1.25/n
    for k in range(n):
        a = r*(1-k/(n+.6)); b = max(3, int(a*9)); kutu('tas', x, y, z+k*h, 2*a-.06, 2*a-.06, h, renk, don)
        for s in range(4):
            Q = M@don3(s*math.pi/2)
            for i in range(b):
                if S.q.random() < .05: continue
                g = 2*a/b; p = Q@A((-a+g*(i+.5), -a+.05-S.q.uniform(0, .012), 0)); kutu('tas', x+p[0], y+p[1], z+k*h, g*.96, .1, h*S.q.uniform(.9, 1.02), renk, M=Q, oyna=.2)
    kutu('altin', x, y, z+n*h, r*.13, r*.13, r*.14, tepe, don, .02)
def dikilitas(x, y, h=.9, r=.085, renk=0xC89058): z = h0(x, y)-.05; kutu('tas', x, y, z, r*3, r*3, .12, renk, .3); kutu('tas', x, y, z+.12, r*2, r*2, h, renk, .3, .6); kutu('altin', x, y, z+.12+h, r*1.2, r*1.2, r*1.5, 0xFFC850, .3, .02)
def ev(x, y, a, b, h, don, renk, isik=.6, kub=.2, cam=0xFFA040):
    z = min(h0(x+i*a*.4, y+j*b*.4) for i in (-1, 1) for j in (-1, 1))-.03; M = don3(don); k = lambda *p: (M@A(p))+A((x, y, z)); kutu('tas', x, y, z, a, b, h, renk, don, .94); t = .018; q = S.q
    for i, j, u, v in ((0, 1, a, t), (0, -1, a, t), (1, 0, t, b), (-1, 0, t, b)): p = k(i*(a*.94-t)/2, j*(b*.94-t)/2, h-.001); kutu('tas', *p, u*.94, v*.94 if v != t else t, .035, renk, don)
    if q.random() < kub: torna('tas', [(min(a, b)*.36*math.cos(u), min(a, b)*.36*math.sin(u)) for u in np.linspace(0, 1.5, 7)], renk, k(0, 0, h))
    elif q.random() < .5: p = k(a*.18, b*.15, h); kutu('tas', *p, a*.45, b*.5, h*.45, renk, don, .95)
    p = k(q.uniform(-.2, .2)*a, -b*.485, 0); kutu('alev' if q.random() < isik*.5 else 'tas', *p, .045, .02, .085, cam if q.random() < 2 else 0, don)
    for i in range(3):
        if q.random() < isik: p = k((i-1)*a*.28, -b*.478, h*.6); kutu('alev', *p, .024, .012, .034, cam, don)
        if q.random() < isik*.5: s = 1 if i % 2 else -1; p = k(s*a*.478, (i-1)*b*.25, h*.6); kutu('alev', *p, .012, .024, .034, cam, don)
def kasaba(cx, cy, n, yay, don=.35, renk=0xB07A48, isik=.6, mes=6, boy=(.16, .32), kub=.2, g=3.5, kule=1):
    q = S.q; k = []; d = 0
    while len(k) < n and d < n*60:
        d += 1; x, y = cx+q.normal(0, yay), cy+q.normal(0, yay*.95); a, b = q.uniform(*boy, 2)
        if abs(x) > 3.2 or any(abs(x-u)+abs(y-v) < (a+c)*.86+.03 for u, v, c in k): continue
        k.append((x, y, max(a, b))); ev(x, y, a, b, q.uniform(.13, .3), don+q.choice((0, math.pi/2))+q.normal(0, .06), renk, isik, kub)
    d = 0
    while mes and d < 200:
        d += 1; x, y = cx+q.normal(0, yay*1.15), cy+q.normal(0, yay*1.1)
        if all(abs(x-u)+abs(y-v) > c*.75 for u, v, c in k): mesale(x, y, q.uniform(.1, .2), g); mes -= 1
    for _ in range(kule): x, y = cx+q.normal(0, yay*.4), cy+yay*.9; z = h0(x, y)-.05; kutu('tas', x, y, z, .2, .2, .62, renk, don, .8); kutu('tas', x, y, z+.62, .2, .2, .05, renk, don); alev(x, y, z+.72, 5)
def palmiye(x, y, h=.5, renk=0x2E7A50, govde=0x5A4030, uc=0x58C080):
    q = S.q; z = h0(x, y)-.03; e = q.uniform(-.16, .16, 2); t = A((x+e[0], y+e[1], z+h)); boru('bitki', [(x, y, z), (x+e[0]*.3, y+e[1]*.3, z+h*.55), t], [.026, .018, .014], govde, kenar=6, ince=9); v, f, c = [], [], []; n = q.integers(8, 11)
    for i in range(n):
        a = i/n*TAU+q.uniform(-.2, .2); L = h*q.uniform(.55, .75); d = A((math.cos(a), math.sin(a), 0)); s = A((-d[1], d[0], 0)); kk = q.uniform(.25, .6)
        o = lambda u: t+d*L*u*(1-.12*u)+A((0, 0, L*(kk*u-1.05*u*u)))
        for j in range(9):
            u = (j+.3)/9; w = L*.3*math.sin(math.pi*min(1, u*.85+.14))**.7
            for g in (-1, 1): b = len(v); v += [o(u-.045), o(u+.05), o(u+.13)+s*g*w-A((0, 0, w*.35))]; f.append((b, b+1, b+2)); c += [u*.6, u*.6, 1]
    ekle('bitki', v, f, kar(R(renk), R(uc), A(c)), duz=True)
def sutun(x, y, h, r=.07, renk=0xC09868, kirik=False, don=0, yat=None):
    z = h0(x, y)-.05; pr = [(r*1.5, 0), (r*1.5, .05), (r*1.1, .07), (r, .1), (r*.88, h)]; pr += [] if kirik else [(r*.9, h), (r*1.45, h+.1), (r*1.5, h+.13)]
    if yat is not None: M = don3(yat)@don3(0, math.pi/2-.06); torna('tas', pr, renk, (x, y, z+r*.8), M, 12); return
    torna('tas', pr, renk, (x, y, z), don3(S.q.uniform(0, 6), S.q.uniform(-.05, .05) if kirik else 0), 12, duz=False)
    if not kirik: kutu('tas', x, y, z+h+.13, r*2.6, r*2.6, .04, renk, don)
_kafa = {}
def yogur(ad, g, sinir, n=80):
    """Govde → tekrar kullanılabilir (v, f, renk)"""
    if ad not in _kafa: m = D.materials.new('x'); g.kur(ad, m, sinir, n); o = g.o; _kafa[ad] = (A([v.co[:] for v in o.data.vertices]), [tuple(p.vertices) for p in o.data.polygons], g.renkler.copy()); D.objects.remove(o)
    return _kafa[ad]
def kafatasi(x, y, olc=.5, don=0, renk=0xB8C4D4, boy=1, egim=-.35):
    K = 0xFFFFFF; g = Govde(); g.elips((0, .35, .3), (.52, .62, .46), K, .1).boru((0, 0, .22), (0, -.95, .02), .36, .2, K, .22).elips((0, -1.02, 0), (.25, .2, .15), K, .1)
    for i in (-1, 1): g.elips((i*.42, .02, .42), (.2, .3, .13), K, .12).elips((i*.42, -.15, .05), (.16, .45, .12), K, .12).boru((i*.4, .4, .4), (i*.72, .5, .55), .15, .13, K, .1)
    for i in (-1, 1): g.oy((i*.36, -.1, .34), (.17, .21, .22), .06).oy((i*.1, -1.05, .13), (.06, .13, .1), .04).oy((i*.42, .55, .0), (.12, .2, .16), .08)
    v, f, _ = yogur('kafa', g, ((-1, -1.4, -.4), (1, 1.1, 1)), 90); M = don3(don)@don3(0, egim); z = h0(x, y)+.1*olc; q = A((x, y, z)); k = np.clip(.5+v[:, 2]*.9, .22, 1.05); ekle('kemik', v, f, R(renk)*k[:, None], q, M, olc, False)
    for i in (-1, 1):
        boru('kemik', [(i*.68, .48, .53), (i*1.25, .62, .8), (i*1.75, .2, 1.1), (i*1.8, -.35, 1.55)], [.14, .13, .08, .01], renk, q, M, olc*boy, 10, 0xE8F0F8)
        for j in range(6): t = j/5; boru('kemik', [(i*(.27-.06*t), -.45-.5*t, -.02), (i*(.28-.06*t), -.48-.5*t, -.24)], [.04, .006], 0xE0E8F0, q, M, olc, 6, ince=3)
def kaburga(x, y, olc=1, n=9, don=0, renk=0xA8B6C8, egri=.3, yuk=.9):
    M = don3(don); z = h0(x, y); q = A((x, y, z)); om = lambda t: A((egri*math.sin(t*2.6), (t-.5)*2.6, .12+.18*math.sin(t*3)))
    for j in range(n*2): t = j/(n*2-1); p = om(t); kaya('kemik', *(M@p*olc+q), .085*olc*(1.1-.5*abs(t-.4)), renk, j, (1, .7, 1), False, 2); boru('kemik', [p, p+A((0, .05, .2))], [.04, .008], renk, q, M, olc, 5, ince=3)
    for j in range(n):
        t = (j+.6)/(n+.4); p = om(t); b = math.sin(math.pi*(.12+.8*t))**.8*S.q.uniform(.92, 1.06); kir = S.q.random()
        for i in (-1, 1):
            N = [p, p+A((i*.42*b, .03, .42*b*yuk)), p+A((i*.72*b, -.03, .5*b*yuk+.12)), p+A((i*.78*b, -.12, 1.0*b*yuk)), p+A((i*.4*b, -.2, 1.45*b*yuk))]
            boru('kemik', N[:4] if kir < .14 else N, [.055, .06, .055, .045, .012], renk, q, M, olc, 8, 0xDCE8F4)
def kristal(x, y, n, boy, renk, uc, m='cam', yay=.12, yat=.5, ince=.2):
    q = S.q; z = h0(x, y)-.03
    for _ in range(n): L = boy*q.uniform(.35, 1); r = L*ince*q.uniform(.7, 1.2); a = q.uniform(0, TAU); e = q.uniform(0, yat); d = yay*e*2; pr = [(r*.8, 0), (r, L*.72), (r*.03, L)]; k = 6; v = [(u*math.cos(i/k*TAU), u*math.sin(i/k*TAU), w) for u, w in pr for i in range(k)]; f = [(j*k+i, j*k+(i+1) % k, (j+1)*k+(i+1) % k, (j+1)*k+i) for j in range(2) for i in range(k)]; ekle(m, v, f, np.repeat(kar(R(renk), R(uc), A((0, .6, 1))), k, 0), (x+math.sin(a)*d, y-math.cos(a)*d, z), don3(a, e), oyna=.2)
def tapinak(x, y, olc=1, don=0, renk=0xB88A5C, sut=5, mes=True):
    """Kapı kuleli, sütunlu avlulu Mısır tapınağı"""
    z = h0(x, y)-.04; M = don3(don); k = lambda *p: M@(A(p)*olc)+A((x, y, z)); K = lambda px, py, pz, a, b, h, uc=1, m='tas', r=renk: kutu(m, *k(px, py, pz), a*olc, b*olc, h*olc, r, don, uc)
    K(0, .55, 0, 1.75, 2.2, .1); K(0, -.62, 0, .5, .3, .06)
    for i in (-1, 1): K(i*.5, -.42, .1, .66, .3, .82, .84); K(i*.5, -.42, .92, .62, .3, .06); K(i*.5, -.585, .3, .05, .03, .42, 1, 'altin', 0xE0A040); K(i*.82, .6, .1, .08, 1.9, .42)
    K(0, -.42, .55, .42, .22, .16); K(0, -.35, .1, .26, .1, .42, 1, 'alev', 0xFF9A40); K(0, 1.4, .1, 1.5, .5, .62, .97); K(0, 1.4, .72, 1.6, .58, .06); K(0, 1.13, .1, .24, .06, .4, 1, 'alev', 0xFF8A30)
    for i in (-1, 1):
        for j in range(sut):
            p = k(i*.52, -.05+j*.25, .1); torna('tas', [(.085, 0), (.085, .03), (.055, .05), (.05, .38), (.09, .46), (.09, .5)], renk, p, None, 10, olc=olc)
        if S.q.random() < .7: K(i*.52, .45, .6, .17, 1.2, .06)
        if mes: alev(*k(i*.2, -.72, .22), 3.5); alev(*k(i*.3, .5, .2), 3)
def heykel(x, y, olc=1, don=0, renk=0xB08858):
    """Oturan dev firavun (yontma taş, köşeli)"""
    z = h0(x, y)-.05; M = don3(don); k = lambda *p: M@(A(p)*olc)+A((x, y, z)); K = lambda px, py, pz, a, b, h, uc=1, m='tas', r=renk: kutu(m, *k(px, py, pz), a*olc, b*olc, h*olc, r, don, uc, oyna=.05); koyu = 0x8A6A78
    K(0, -.1, 0, 1.15, 1.5, .13); K(0, .2, .13, .95, .6, .55, .97); K(0, .47, .13, .95, .16, 1.15, .95, r=koyu); K(0, .18, .68, .46, .3, .62, 1.3); K(0, .18, 1.28, .82, .32, .12, .8)
    for i in (-1, 1): K(i*.17, -.42, .13, .22, .24, .5, 1.05); K(i*.17, -.58, .13, .22, .3, .08); K(i*.17, -.2, .6, .25, .72, .19, .95); K(i*.4, .12, .82, .15, .2, .48, 1.1); K(i*.37, -.12, .77, .14, .5, .12); K(i*.21, .1, 1.3, .13, .16, .34, 1.1, r=koyu)
    K(0, .14, 1.36, .58, .32, .46, .72, r=koyu); K(0, -.03, 1.42, .3, .18, .34, 1.05); K(0, -.14, 1.27, .07, .07, .18, 1.2, 'altin', 0xE0A040); K(0, -.06, 1.75, .38, .24, .06, 1, 'altin', 0xF0B040); torna('altin', [(.15, 0), (.19, .12), (.10, .3), (.03, .38)], 0xF0B040, k(0, .1, 1.8), M, 12, olc=olc)
def moloz(x, y, n, yay, renk, boy=(.03, .1), m='tas'):
    for _ in range(n):
        a, b = x+S.q.normal(0, yay), y+S.q.normal(0, yay)
        if abs(a) < 3.3: r = S.q.uniform(*boy); kaya(m, a, b, h0(a, b)+r*.2, r, renk, int(S.q.integers(99)), bol=2)

# ---------- bölgeler ----------
def kumul_():
    kur(((1, -.35, -.42), 3.8, 0xFFD48C, .03), ((-.6, -1, -.8), 1.3, 0x6078F0, .1), 0x141A4A, (-.35, 1.1), .6, .22, (0x101A58, 0x3048B0))
    k1 = kumul(3, 3, .55, .22); k2 = kumul(8, 9, .8, -.3); b = fbm(5, 2.6, .12, 1.5); Z = .62*k1*(1+.25*b)+.13*k2*(1-.5*k1)+.05*b; s = 0
    for x, y, r in ((-1.25, 2.6, 1.5), (1.55, 3.4, .9), (1.5, -.9, 1.15), (-1.35, -2.9, 1.0)): m = alan(x, y, r); Z = Z*(1-m)+m*(.12+.25*bul(Z, .8)); s = np.maximum(s, m)
    Z += .0032*dalgacik(31, 170)*(1-.7*s); r = kar(R(0xC89048), R(0xF0CC78), yum(.05, .75, Z))*(1+.06*fbm(6, 1.2, 1, 30))[..., None]; yer(Z, r)
    piramit(-1.3, 2.95, 1.05, 26); piramit(-2.35, 1.75, .5, 14); piramit(1.6, 3.55, .62, 16); piramit(-.1, 2.0, .3, 9)
    kasaba(1.5, -.9, 30, .52, renk=0xC89858, mes=7); kasaba(-1.35, -2.95, 18, .42, .1, renk=0xC09050, mes=5)
    for x, y in ((-.45, 1.45), (-1.75, 1.3), (2.35, -2.6)): dikilitas(x, y, .75); mesale(x+.15, y-.12, .1, 4)
    for x, y in ((.75, -1.5), (2.2, -1.5), (.8, -.35), (-.75, -3.4), (-2.05, -3.3), (-.8, -2.4), (1.0, -.1)): [palmiye(x+S.q.normal(0, .1), y+S.q.normal(0, .1), S.q.uniform(.26, .4), 0x3A6A3A, uc=0x88A850) for _ in range(2)]
    for i in range(11): t = i/10; x, y = .55-1.2*t+.22*math.sin(t*6), -1.35-1.35*t; mesale(x, y, .06, .9)
    bitir('kumul')
BOYA['kumul'] = dict(ort=52, golge=0x080C2A, sis=0x3A4A98, sisk=.10, doy=1.22)

def katman(Z, renkler, sik=9, tohum=60):
    """Kaya katmanı renkleri (yüksekliğe göre bant)"""
    t = (Z*sik+.5*fbm(tohum, 2.4, .15, 3)); i = np.floor(t).astype(int); q = np.random.default_rng(tohum).integers(0, len(renkler), 400); a = np.stack([R(h) for h in renkler]); f = yum(.75, 1, t-i); return kar(a[q[(i+200) % 400]], a[q[(i+201) % 400]], f)*(.86+.14*np.sin(t*TAU*2.7))[..., None]
def basamak(h, L, dik=.72): t = h*L; i = np.floor(t); return (i+yum(dik, 1, t-i))/L
def fener_kopru(a, b, sark=.12, n=17, renk=0x8A5A38):
    a, b = A(a, float), A(b, float); d = b-a; e = A((-d[1], d[0], 0)); e = e/np.linalg.norm(e)*.05; an = math.atan2(d[1], d[0]); p = lambda t: a+d*t-A((0, 0, sark*4*t*(1-t)))
    for i in range(n): kutu('tas', *p((i+.5)/n), np.linalg.norm(d)/n*.8, .12, .014, renk, an, oyna=.3)
    for s in (-1, 1): boru('tas', [p(t)+e*s*1.15+A((0, 0, .08)) for t in np.linspace(0, 1, 7)], [.006]*2, 0x5A3A28, kenar=4); [boru('tas', [p(t)+e*s*1.15-A((0, 0, .02)), p(t)+e*s*1.15+A((0, 0, .1))], [.007]*2, 0x5A3A28, kenar=4, ince=2) for t in np.linspace(0, 1, 7)]
    for t in (0, .33, .67, 1): alev(*(p(t)+e*1.2+A((0, 0, .13))), 1.6, r=.015)
def kanyon_():
    kur(((.95, -.55, -.62), 3.6, 0xFF9C74, .03), ((-1, -.3, -.5), 1.5, 0x9060F0, .1), 0x3A1450, (-2.3, .5), .86, .2, (0x2A1048, 0x603080), sisp=.75)
    dx, dy = .32*fbm(41, 2.4, .2, 2.5), .32*fbm(42, 2.4, .2, 2.5); x, y = XX+dx, YY+dy; c = 1.35*np.sin(TAU*y/P)+.35*np.sin(2*TAU*y/P+1); ce = 1.35*TAU/P*np.cos(TAU*y/P)+.7*TAU/P*np.cos(2*TAU*y/P+1); d = np.abs(x-c)/np.sqrt(1+ce**2); d = d*(1+.16*fbm(43, 2, .3, 6))
    oluk = .05*np.abs(fbm(44, 1.6, .8, 9)); t = np.clip((d-.28+oluk)/1.45, 0, 1); de = -2.2+2.2*basamak(t**.85, 6, .62); n = fbm(45, 2.3, .16, 5); ms = basamak(np.clip((n-.15)/2.2, 0, 1), 5, .6)*yum(1.5, 2.1, d); Z = de+1.25*ms+.02*fbm(46, 1.4, 1, 20)
    ka = [(-2.35, -.55, .42), (2.25, 1.7, .5)]
    for a, b, r in ka: m = alan(a, b, r*1.35); Z = Z*(1-m)+m*np.median(Z[m > .5])
    r = katman(Z, (0xB04830, 0x8A3028, 0xC86840, 0x7A2A34, 0xD88858, 0x9A3C30)); ust = yum(.985, 1, gaussian_filter(np.gradient(Z, LX/NX, axis=0)**2+np.gradient(Z, P/NY, axis=1)**2, 1, mode='wrap')*-1+1.4)
    r = kar(r, R(0xB85A3C)*(1+.1*fbm(47, 1.4, .5, 25))[..., None], .55*ust); su = yum(-2.13, -2.17, Z); r = kar(r, R(0x300818), su); isi = (su*(.35+.65*yum(-.4, 1.4, kay(fbm(48, 1.8, .4, 8), 0, 0))))[..., None]*R(0xE02848)*.9; yer(Z, r, isi)
    for a, b, k in ((-2.35, -.55, 12), (2.25, 1.7, 13)): kasaba(a, b, k, .3, .2, 0xA05A3C, mes=4, boy=(.14, .26), g=3)
    for yb in (-3.7, .2, 3.6): # köprüler: iki kıyı arasında en dar yer
        cx = 1.35*math.sin(TAU*yb/P)+.35*math.sin(2*TAU*yb/P+1); L = 1; yk = None
        for L in np.arange(.6, 2.2, .05):
            if h0(cx-L, yb) > -.5 and h0(cx+L, yb) > -.5: break
        za = max(h0(cx-L, yb), h0(cx+L, yb))+.05; fener_kopru((cx-L-.1, yb, za), (cx+L+.1, yb+.1, za), .14, int(L*20))
    q = np.random.default_rng(3)
    for _ in range(26): a, b = q.uniform(-2.9, 2.9), q.uniform(-5, 5); moloz(a, b, 4, .12, 0x9A4434, (.03, .09))
    for _ in range(16): # uçurum mağaraları: yamaçta küçük ışıklar
        b = q.uniform(-5, 5); cx = 1.35*math.sin(TAU*b/P)+.35*math.sin(2*TAU*b/P+1); a = cx+q.choice((-1, 1))*q.uniform(.5, 1.2); alev(a, b, h0(a, b)+.05, .8, 0xFF7A40, .012)
    for a, b in ((-2.2, -3.2), (2.4, -1.6), (-1.1, 1.0)): dikilitas(a, b, .6, .07, 0xA05A40); mesale(a+.14, b-.12, .1, 3)
    bitir('kanyon')
BOYA['kanyon'] = dict(ort=30, golge=0x14061E, sis=0x7A3070, sisk=.09, doy=.75)

def vaha_():
    kur(((.9, -.5, -.6), 2.0, 0xB8E8C0, .04), ((-1, -.4, -.4), 1.0, 0x3FA0A0, .1), 0x082A2C, (-.2, 1.0), .5, .2, (0x04201E, 0x1C5A58))
    n = fbm(51, 2.8, .16, 2.2)+.12*fbm(52, 1.8, .8, 6); ka = 0
    for x, y, r in ((.7, 2.6, 1.15), (-1.7, -.2, .85), (1.3, -2.6, 1.05), (-1.4, -4.1, .7), (-2.3, 3.4, .6), (2.5, .2, .5)): ka = np.maximum(ka, np.exp(-((XX-x)**2+fark(y)**2*1.2)/r**2))
    h = .16*n+.3-1.05*ka*(1+.18*n); Z = np.where(h > 0, .55*h**.8, .7*h); Z += .10*yum(.2, .6, h)*kumul(7, 55, .6, .3); Z += .012*fbm(53, 1.5, 1, 20); su = yum(.002, -.004, h); kiyi = yum(.09, .0, h)*(1-su)
    der = np.clip(-h/.6, 0, 1); r = kar(R(0x4A5A34), R(0x7A7444), yum(.05, .4, Z)); r = kar(r, R(0x2A5A3A), .7*yum(.2, .02, h)*yum(-.5, .8, fbm(54, 1.6, .5, 12))); r = kar(r, R(0x9AD070), kiyi*.6); r = kar(r, R(0x02201E), su)
    kost = np.abs(kay(fbm(56, 1.6, .7, 6), .1*fbm(57, 2, .4, 3), .1*fbm(58, 2, .4, 3))); agk = yum(.16, .0, kost); g = (np.exp(-der*5)*.55+.10+.35*agk*np.exp(-der*2.5))
    isi = (su*g)[..., None]*kar(R(0x48FFB0), R(0x0AA0A0), yum(0, .5, der))*1.05+(kiyi*.12)[..., None]*R(0x50FF90); Z = np.where(h > 0, Z, .0-.02*der+.002*fbm(59, 1.2, 1.5, 12)); yer(Z, r, isi, np.where(su > .5, .12, 1))
    q = np.random.default_rng(12); p = []; d = 0
    while len(p) < 74 and d < 9000:
        d += 1; x, y = q.uniform(-3, 3), q.uniform(-5, 5); v = float(map_coordinates(h, [[(x+4)/8*NX], [(y+5)/10*NY]], order=1, mode='grid-wrap')[0])
        if .03 < v < (.16 if len(p) < 54 else .5) and all((x-a)**2+(y-b)**2 > .035 for a, b in p): p.append((x, y)); palmiye(x, y, q.uniform(.28, .62), int(q.choice((0x1E6A50, 0x2A7A48, 0x1C5C5A))), uc=0x70D090)
    k = 0
    while k < 90: # sazlar, ışıyan mantarlar
        x, y = q.uniform(-3, 3), q.uniform(-5, 5); v = float(map_coordinates(h, [[(x+4)/8*NX], [(y+5)/10*NY]], order=1, mode='grid-wrap')[0])
        if not .0 < v < .1: continue
        k += 1; z = h0(x, y)
        if k % 6 == 0:
            for _ in range(3): a, b = x+q.normal(0, .04), y+q.normal(0, .04); u = q.uniform(.04, .1); boru('bitki', [(a, b, z), (a, b, z+u)], [.007, .005], 0x80B090, kenar=5, ince=2); torna('alev', [(.032, 0), (.026, .012), (.012, .022)], 0x7CFFC0, (a, b, z+u), None, 8)
            lamba(x, y-.05, z+.16, 1.1, 0x50FFB0)
        else:
            for _ in range(9): a = q.normal(0, .045, 2); e = q.normal(0, .05, 2); boru('bitki', [(x+a[0], y+a[1], z-.02), (x+a[0]+e[0], y+a[1]+e[1], z+q.uniform(.12, .26))], [.007, .002], 0x3A8A58, uc=0xA0E8A0, kenar=4, ince=2)
    for x, y, r in ((.7, 2.6, 4), (-1.7, -.2, 3), (1.3, -2.6, 4), (-1.4, -4.1, 2), (-2.3, 3.4, 2), (2.5, .2, 1.5)): lamba(x, y, .45, r*1.6, 0x30E8B0, .3)
    k = 0
    while k < 46: # nilüfer yaprakları
        x, y = q.uniform(-3, 3), q.uniform(-5, 5); v = float(map_coordinates(h, [[(x+4)/8*NX], [(y+5)/10*NY]], order=1, mode='grid-wrap')[0])
        if v < -.08: k += 1; r = q.uniform(.03, .075); a = q.uniform(0, 6); ekle('bitki', [(0, 0, 0)]+[(r*math.cos(t), r*math.sin(t), 0) for t in np.linspace(a, a+5.7, 14)], [(0, i, i+1) for i in range(1, 14)], 0x2A7A50, (x, y, .02))
    for x, y, r in ((-.35, .95, 0), (-.05, 1.2, 1), (-.65, 1.25, 1)): sutun(x, y, .5, .06, 0x7A9A80, kirik=bool(r))
    dikilitas(2.3, -4.2, .7, .08, 0x80A088); dikilitas(-2.6, 1.6, .6, .07, 0x80A088); moloz(-.3, 1.0, 14, .25, 0x7A9A80); [moloz(q.uniform(-3, 3), q.uniform(-5, 5), 4, .15, 0x54684C, (.03, .1)) for _ in range(14)]
    bitir('vaha')
MAL['bitki'] = lambda a: malz(a, .5, puruzlu=False)
BOYA['vaha'] = dict(ort=46, golge=0x031414, sis=0x1C6A60, sisk=.09, doy=1.1)

def kemik_():
    kur(((.95, -.45, -.55), 3.0, 0xC4DCFF, .03), ((-1, -.6, -.5), .9, 0x5A78B0, .1), 0x1A2838, (-.3, 1.0), .5, .2, (0x101A28, 0x405870))
    k1 = kumul(3, 71, .7, -.35); n = fbm(72, 2.6, .15, 2); ova = yum(-.3, .7, n); e, no, _, _ = vor(1100, 73, .06*fbm(74, 2, .5, 6), .06*fbm(75, 2, .5, 6)); cat = yum(.016, .004, e)
    Z = (1-ova)*(.42*k1)+ova*(.05-.05*cat+.012*np.random.default_rng(2).normal(size=1100)[no])+.03*n+.006*fbm(76, 1.3, 1, 25)+.0035*dalgacik(77)*(1-ova); r = kar(R(0x8494A8), R(0x6A7888)*(1+.12*np.random.default_rng(3).normal(size=1100)[no])[..., None], ova); r = kar(r, R(0x1C2430), cat*ova); yer(Z, r)
    kaburga(.75, 2.1, 1.25, 10, -.35); kafatasi(1.65, .15, .62, .35); kaburga(-1.6, -1.6, .95, 9, .5, egri=-.3); kafatasi(-1.15, -3.15, .48, .25); kaburga(1.75, -3.6, .75, 8, -.9); kafatasi(-1.75, 3.55, .82, -.3); kafatasi(.55, -2.1, .24, -.6); kafatasi(2.35, 4.2, .28, .8); kafatasi(-2.5, .9, .26, .5); kafatasi(-.2, -4.4, .3, 0)
    q = np.random.default_rng(9)
    for _ in range(70): # saçılmış kemikler
        x, y = q.uniform(-3, 3), q.uniform(-5, 5); a = q.uniform(0, 6); L = q.uniform(.08, .2); z = h0(x, y)+.02; d = A((math.cos(a), math.sin(a), q.uniform(-.05, .35)))*L; boru('kemik', [A((x, y, z))-d, A((x, y, z)), A((x, y, z))+d], [.026, .013, .013, .026], 0xB4C2D4, kenar=7, ince=7)
    for _ in range(18): moloz(q.uniform(-3, 3), q.uniform(-5, 5), 4, .15, 0x667488, (.03, .12))
    for x, y in ((1.3, -.2), (1.95, -.15), (-1.45, 2.75), (-1.0, -3.6), (.2, 1.2), (-2.1, -.7), (.9, -2.4), (2.2, 2.7), (-.6, .3), (-2.5, -4.3), (.4, 4.3), (2.5, -1.4)): # ruh ateşleri
        for _ in range(3): alev(x+q.normal(0, .07), y+q.normal(0, .07), h0(x, y)+q.uniform(.06, .22), 1.6, 0x70D0FF, q.uniform(.01, .02))
    for x, y in ((1.42, .28), (1.8, .12)): lamba(x, y, .3, 1.2, 0x50C0FF)
    bitir('kemik')
BOYA['kemik'] = dict(ort=45, golge=0x0A1018, sis=0x506C88, sisk=.10, doy=.95)

def harabe_():
    kur(((.95, -.5, -.6), 2.7, 0xD0A8FF, .03), ((-.9, -.7, -.5), 1.3, 0xFF9C58, .1), 0x241046, (-.2, 1.2), .5, .2, (0x180C38, 0x4A3080))
    n = fbm(81, 2.6, .14, 2); kum = yum(-.35, .55, n+.15*fbm(82, 1.8, .8, 8)); gx, gy = XX/.26, YY/P*40; ix, iy = np.floor(gx+.5*(np.floor(gy) % 2)), np.floor(gy); fx, fy = (gx+.5*(iy % 2)) % 1, gy % 1; der = np.minimum(np.minimum(fx, 1-fx), np.minimum(fy, 1-fy)); rg = np.random.default_rng(5).normal(size=(64, 40)); hu = rg[(ix.astype(int)) % 64, iy.astype(int) % 40]; tas = .05+.012*hu-.03*yum(.07, .02, der); k1 = kumul(5, 83, .6, .3)
    Z = np.maximum(tas*(1-0*kum), 0)*(1-kum)+kum*(.07+.20*np.clip(n, 0, 2)*(.35+.65*k1))+.004*fbm(84, 1.3, 1, 25)+.003*dalgacik(85)*kum
    for x, y, r in ((.95, 2.9, 1.5), (-1.5, -1.9, 1.3)): m = alan(x, y, r); Z = Z*(1-m)+m*np.maximum(.4*tas, 0)
    r = kar(R(0x9A7898)*(1+.14*hu)[..., None], R(0xC09478), kum); yer(Z, r)
    tapinak(1.0, 2.55, 1.15, .12, 0xC49668); tapinak(-1.65, -2.2, .85, -.2, 0xB88C68, 4); heykel(-1.35, 1.35, .72, .15, 0xB88C68); heykel(-.45, 1.2, .72, .1, 0xB88C68); heykel(1.9, -4.35, .55, -.2, 0xB08468)
    for i in range(6): # sütunlu yol
        for s in (-1, 1): x, y = .75+s*.36-.05*i, .95-.52*i; kr = S.q.random() < .45; sutun(x, y, S.q.uniform(.2, .5) if kr else .62, .062, 0xC49A74, kr, .1)
        if i % 2 == 0: mesale(.75-.22-.05*i, .75-.52*i, .14, 3.2); mesale(.75+.22-.05*i, .75-.52*i, .14, 3.2)
    for x, y, a in ((1.9, .3, .4), (-.6, -.3, 1.9), (-.4, 4.0, 2.6), (2.2, -1.2, 1.2), (-2.4, 3.6, .9), (-.35, -4.0, .3)): sutun(x, y, .6, .075, 0xC09470, yat=a); sutun(x+.3, y+.25, .3, .075, 0xC09470, True); sutun(x-.35, y+.3, .55, .075, 0xC09470); moloz(x, y, 10, .22, 0xB08870); mesale(x+.1, y-.25, .12, 3)
    kasaba(1.9, -2.35, 9, .33, .2, 0xA88068, .25, 3, (.18, .34)); piramit(-2.3, 4.6, .8, 18, .3, 0xB89070); piramit(2.45, 1.0, .35, 9, .6, 0xB89070); dikilitas(-2.5, .35, .95); dikilitas(.05, -4.6, .8); dikilitas(2.55, 4.4, .9)
    q = np.random.default_rng(6); [moloz(q.uniform(-3, 3), q.uniform(-5, 5), 5, .16, 0xA88470, (.02, .07)) for _ in range(26)]
    bitir('harabe')
BOYA['harabe'] = dict(ort=43, golge=0x0E0820, sis=0x5A3C90, sisk=.09, doy=.78)

def golyer(x, y, r, n=0): return np.exp(-((XX-x)**2+fark(y)**2*1.25)/r**2)
def rast(tohum, n, a=3.0): q = np.random.default_rng(tohum); return [(q.uniform(-a, a), q.uniform(-5, 5)) for _ in range(n)]
def tuz_():
    kur(((.95, -.5, -.5), 2.9, 0xFFC8D8, .03), ((-1, -.5, -.5), 1.1, 0x8A78FF, .1), 0x2C1C48, (-.25, .8), .45, .2, (0x201838, 0x604880))
    w1, w2 = .05*fbm(91, 2, .5, 6), .05*fbm(92, 2, .5, 6); e, no, dx, dy = vor(360, 93, w1, w2); e2, n2, _, _ = vor(3200, 94, w1, w2, 1); q = np.random.default_rng(4); eg = q.normal(0, .10, (2, 360)); yk = q.normal(0, .035, 360); gol = golyer(-1.2, 2.2, .8)+golyer(1.35, -.9, .95)+golyer(-1.0, -3.6, .75)+golyer(2.2, 4.0, .6)+.12*fbm(95, 2.4, .2, 3); hg = np.bincount(no.ravel(), gol.ravel(), 360)/np.maximum(np.bincount(no.ravel(), minlength=360), 1); g = yum(.38, .40, hg[no])
    kab = np.exp(-((e-.035)/.022)**2); cat = yum(.014, .003, e); Z = (1-g)*(.12+yk[no]+eg[0][no]*dx+eg[1][no]*dy+.045*kab-.02*yum(.008, .002, e2))-.14*cat*(1-g)+.008*fbm(96, 1.4, 1, 25)*(1-g)+g*(-.0+.05*yum(.05, .01, e)); 
    ton = q.normal(0, .1, 360)[no]; r = kar(R(0xC890B0), R(0xA088C8), yum(-1, 1, fbm(97, 2.6, .15, 2)))*(1+ton)[..., None]; r = kar(r, R(0xFFE4F0), .75*kab*(1-g)); r = r*(1-.45*yum(.01, .002, e2)*(1-g))[..., None]; r = kar(r, R(0x30143C), cat); r = kar(r, R(0x3A1840), g*(1-yum(.05, .01, e)))
    isi = (g*(1-yum(.05, .0, e))*(.30+.10*fbm(98, 1.8, .4, 5)))[..., None]*R(0xD078E0)*.55+(cat*(1-g)*yum(.1, 1.2, fbm(99, 2.2, .2, 2)))[..., None]*R(0xFF50B0)*.5; yer(Z, r, np.clip(isi, 0, 1), np.where(g > .5, .1, .9))
    for i, (x, y, n, b) in enumerate(((-2.2, 1.3, 13, .75), (.25, 3.3, 9, .5), (2.35, -.1, 12, .7), (.35, -1.9, 10, .55), (-2.1, -2.9, 12, .65), (2.4, 2.6, 8, .45), (-.1, .6, 7, .36), (1.7, -3.9, 11, .7), (-2.6, 4.4, 8, .55), (-.2, -4.6, 6, .35))): kristal(x, y, n, b, 0x7A4AB0 if i % 2 else 0xB04A98, 0xFFC0F0 if i % 2 else 0xD8C8FF); lamba(x, y-.18, .22, 3.2, 0xFF80D0 if i % 2 else 0xB090FF)
    for x, y in rast(5, 46): kristal(x, y, 4, .16, 0x9060C0, 0xFFD8F8, yay=.05)
    for x, y in rast(8, 26): moloz(x, y, 4, .12, 0xC8A0C8, (.02, .07))
    for x, y in ((-.9, 4.3), (1.1, 1.2), (-1.0, -1.0)): # tuz konileri
        for k in range(5): a, b = x+S.q.normal(0, .25), y+S.q.normal(0, .25); torna('tas', [(.16, 0), (.10, .1), (.02, .19)], 0xE8C8DC, (a, b, h0(a, b)-.02), None, 14)
        mesale(x+.3, y-.1, .14, 2.2, 0xFFA070)
    bitir('tuz')
BOYA['tuz'] = dict(ort=50, golge=0x120C22, sis=0xB06090, sisk=.17, doy=.85)

def agac(x, y, h, renk): # donmuş kuru ağaç
    z = h0(x, y)-.03; q = S.q
    def dal(p, d, L, r, k):
        u = p+d*L; boru('kemik', [p, (p+u)/2+q.normal(0, .06*L, 3), u], [r, r*.6], renk, kenar=5, ince=5)
        if k:
            for _ in range(3): e = d+q.normal(0, .55, 3); e[2] = abs(e[2])*.8+.1; e /= np.linalg.norm(e); dal(p+(u-p)*q.uniform(.6, 1), e, L*q.uniform(.5, .75), r*.55, k-1)
    dal(A((x, y, z)), A((q.normal(0, .15), q.normal(0, .15), 1)), h*.5, .022, 3)
def gece_():
    kur(((.95, -.42, -.45), 3.3, 0xA8CCFF, .03), ((-1, -.6, -.6), .9, 0x4060D0, .1), 0x0C2048, (-.25, .9), .5, .24, (0x081838, 0x2850A0))
    gol = sum(golyer(*k) for k in ((1.1, 2.5, 1.05), (-1.5, -.6, 1.0), (1.4, -3.1, .9), (-2.3, 3.9, .6), (-1.2, -4.3, .5)))+.05*fbm(101, 2.2, .3, 4); k1, k2 = kumul(4, 103, .75, .3), kumul(9, 104, .9, -.4); g = yum(.40, .415, gol); kn = yum(.7, .2, gol); Z = kn*(.10+.46*k1+.10*k2)+(1-g)*.05+.02*fbm(105, 1.9, .6, 12)*kn+.0025*dalgacik(106, 150)*kn; Z = Z*(1-g)
    e, no, _, _ = vor(150, 107, .10*fbm(108, 1.7, .6, 8), .10*fbm(109, 1.7, .6, 8), 1); e2 = vor(700, 110, .08*fbm(108, 1.7, .6, 8), .08*fbm(109, 1.7, .6, 8), 0)[0]; ct = np.maximum(yum(.014, .002, e), .5*yum(.008, .001, e2)); der = yum(.4, 1.0, gol); kar_ = yum(.25, .7, fbm(111, 2, .5, 9))
    r = kar(R(0x7898C8), R(0xD0E4FF), yum(.05, .5, Z)); buz = kar(R(0x3A78B0), R(0x0A2858), der); buz = kar(buz, R(0xC8ECFF), ct*.8); buz = kar(buz, R(0x90B0D8), .55*kar_*(1-der)); r = kar(r, buz, g); isi = (g*(.10+.20*(1-der)+.35*ct*(1-.4*der)))[..., None]*R(0x48B8FF)*.55; yer(Z, r, isi, np.where(g > .5, .12+.4*kar_*(1-der), .7))
    for i, (x, y, n, b) in enumerate(((2.35, 2.0, 11, .7), (-.3, 3.2, 9, .5), (-2.6, .5, 9, .6), (-.25, -1.2, 9, .42), (2.5, -2.3, 10, .65), (.2, -3.9, 8, .5), (-2.5, -3.5, 9, .55), (.6, .6, 7, .4))): kristal(x, y, n, b, 0x3A78C8, 0xD8F4FF, ince=.16); lamba(x, y-.15, .2, 2.4, 0x60B8FF)
    for x, y in rast(15, 26): agac(x, y, S.q.uniform(.3, .55), 0x6A80A8) if h0(x, y) > .05 else 0
    for x, y in rast(18, 40): moloz(x, y, 3, .1, 0x88A4D0, (.02, .08)) if h0(x, y) > .02 else 0
    for cx, cy, n in ((-.9, 1.5, 6), (.5, -1.9, 5), (2.2, 4.4, 4)): # çadır obası: tek sıcak ışık
        for k in range(n): a = k/n*TAU; x, y = cx+.36*math.cos(a), cy+.3*math.sin(a); z = h0(x, y)-.03; torna('tas', [(.14, 0), (.12, .06), (.01, .22)], 0x7080B0, (x, y, z), None, 8, duz=True); kutu('alev', x, y-.115, z+.03, .04, .02, .07, 0xFFA850)
        alev(cx, cy, h0(cx, cy)+.05, 4.5, 0xFF9A40, .03)
    piramit(2.1, -.4, .75, 18, .4, 0x90A8D0, 0x80D8FF); piramit(-1.9, 2.4, .5, 13, .7, 0x90A8D0, 0x80D8FF); dikilitas(-.6, -2.9, .8, .08, 0x88A0C8)
    bitir('gece')
BOYA['gece'] = dict(ort=45, golge=0x050C20, sis=0x30589C, sisk=.10, doy=1.1)

def cam_():
    kur(((.95, -.5, -.5), 2.6, 0x9CB4E8, .05), ((-1, .5, -.4), 1.4, 0xFF6A3A, .1), 0x2A0A10, (-.25, .9), .4, .5, (0x100C1C, 0x506090))
    w1, w2 = .05*fbm(121, 2, .5, 7), .05*fbm(122, 2, .5, 7); N = 230; e, no, dx, dy = vor(N, 123, w1, w2, 2); q = np.random.default_rng(7); eg = q.normal(0, .34, (2, N)); yk = np.abs(q.normal(0, .12, N)); neh = np.abs(kay(fbm(124, 2.8, .14, 1.6), .25*fbm(125, 2, .4, 4), .25*fbm(126, 2, .4, 4))); hn = np.bincount(no.ravel(), neh.ravel(), N)/np.maximum(np.bincount(no.ravel(), minlength=N), 1); ne = yum(.13, .11, hn)[no]; gen = .008+.028*yum(.6, .1, neh)
    pl = yum(gen*.8, gen*1.25+.004, e)*(1-ne); say = np.sin((dx*np.cos(no)+dy*np.sin(no))*70+2*fbm(127, 1.8, .6, 6)); Z = pl*(.10+yk[no]*1.4+eg[0][no]*dx+eg[1][no]*dy+.006*say+.004*fbm(128, 1.4, 1, 20)); Z = np.maximum(Z, .0)
    r = kar(R(0x181420), R(0x342C48), q.uniform(0, 1, N)[no])*(1+.25*say)[..., None]; r = kar(R(0x100404), r, pl); ak = kay(fbm(129, 1.7, .5, 10), .25*fbm(125, 2, .4, 4), .25*fbm(126, 2, .4, 4)); sic = np.clip((1-pl)*(.55+.38*ak+.35*ne), 0, 1.15); isi = (kar(R(0x500400), R(0xFF3A08), yum(.05, .6, sic))+(yum(.75, 1.15, sic))[..., None]*A((.2, .42, .06)))*yum(.0, .35, sic)[..., None]*(1-pl)[..., None]*(.10+.55*yum(.4, .03, neh))[..., None]
    yer(Z, r, np.clip(isi, 0, 1), np.where(pl > .5, .16, 1), kat=.4, girinti=.3)
    iyi = [(x, y) for x, y in rast(31, 900, 2.8) if float(map_coordinates(ne*(1.-0), [[(x+4)/8*NX], [(y+5)/10*NY]], order=1, mode='grid-wrap')[0]) > .9]; sec = []
    for x, y in iyi:
        if all((x-a)**2+(y-b)**2 > .2 for a, b in sec): sec.append((x, y))
    for x, y in sec[:34]: lamba(x, y, .22, 1.8, 0xFF5A18, .15)
    for i, (x, y, n, b) in enumerate(((-2.2, 2.6, 12, 1.0), (1.9, 3.4, 11, .85), (.5, .6, 9, .7), (2.3, -1.3, 12, 1.0), (-1.7, -1.5, 10, .8), (.6, -3.5, 11, .85), (-2.4, -4.2, 9, .7), (-.6, 4.4, 8, .6))): kristal(x, y, n, b, 0x1A1424, 0x6A5C88, 'parlak', yay=.16, ince=.17); lamba(x+.1, y-.25, .1, 3, 0xFF5018)
    for x, y in rast(33, 60): kristal(x, y, 4, .24, 0x1C1626, 0x5C5078, 'parlak', yay=.05)
    for x, y in ((-.7, 1.8), (1.2, -1.9), (-.9, -3.1)): dikilitas(x, y, .8, .085, 0x3A3046)
    for x, y in rast(35, 60): alev(x, y, h0(x, y)+S.q.uniform(.1, .5), .15, 0xFF8030, .008)
    bitir('cam')
def sondur(r): # cam: beyaz pırıltı (mermi sanılmasın) ve patlak lav kısılır
    from scipy.ndimage import median_filter; m = np.stack([median_filter(r[..., k], 25, mode='wrap') for k in range(3)], -1); mavi = yum(-.05, .1, r[..., 2]-.6*r[..., 0])[..., None]; r = r*(1-mavi)+np.minimum(r, m+.04)*mavi; return np.where(r > .22, .22+.2*(1-np.exp(-(r-.22)/.2)), r)
BOYA['cam'] = dict(ek=sondur, ort=29, golge=0x0C0810, sis=0x503048, sisk=.08, doy=.85, parla=.35)

FM = (.2, .4)
def firtina_():
    kur(((.95, -.45, -.5), 2.6, 0xC0A0FF, .04), ((-1, -.6, -.5), 1.1, 0xB07848, .1), 0x1C1038, (-.25, 1.1), .55, .22, (0x140C2C, 0x483878))
    x, y = XX-FM[0], fark(FM[1])*1.05; ro = np.hypot(x, y); th = np.arctan2(y, x); m = yum(3.9, 2.0, ro); f = 5*th/TAU+3.3*np.log(ro+.22)+.22*fbm(131, 2.4, .2, 3); s = f % 1; sp = np.where(s < .7, (s/.7)**1.3, (1-s)/.3); f2 = 3*f+.3*fbm(132, 2, .5, 6); s2 = f2 % 1; sp2 = np.where(s2 < .7, s2/.7, (1-s2)/.3)
    cuk = -1.5*np.exp(-(ro/.95)**2); Z = m*(.40*sp*yum(.1, 1.2, ro)+.06*sp2)+(1-m)*.42*kumul(4, 133, .6, .3)+cuk+.012*fbm(134, 1.5, 1, 22)+.003*np.sin(TAU*f*22)*m
    H = ((-1.7, 2.1, .75), (1.95, 2.5, .8), (2.0, -1.75, .75), (-1.6, -2.1, .8), (.2, 4.35, .7), (.3, -3.2, .6))
    for a, b, c in H: k = alan(a, b, c); Z = Z*(1-k)+k*(.12+.3*bul(Z, .4))
    r = kar(R(0x8C6888), R(0xD0A078), yum(-.1, .5, Z)); r = kar(r, R(0x2A1440), yum(1.0, .1, ro)); isi = (np.exp(-(ro/.42)**2)*(.55+.45*sp2))[..., None]*R(0xA060FF); yer(Z, r, np.clip(isi, 0, 1))
    tapinak(-1.7, 1.75, .75, .25, 0xB08C90, 4, False); tapinak(2.0, -2.1, .7, -.2, 0xB08C90, 4, False); kasaba(1.95, 2.5, 13, .34, .3, 0xA08088, .5, 4); kasaba(-1.6, -2.1, 12, .34, -.2, 0xA08088, .5, 4); piramit(.2, 4.4, .72, 17, .4, 0xB09098, 0xE0C0FF); heykel(.3, -3.25, .6, .1, 0xA88890)
    q = np.random.default_rng(11)
    for i in range(15): a = i/15*TAU+.2; d = q.uniform(1.35, 1.75); sutun(FM[0]+d*math.cos(a), FM[1]+d*math.sin(a), q.uniform(.2, .6), .07, 0xB09090, q.random() < .6)
    for i in range(130): a = q.uniform(0, TAU); d = q.uniform(.5, 2.2); kaya('tas', FM[0]+d*math.cos(a), FM[1]+d*math.sin(a), q.uniform(.1, 1.2), q.uniform(.012, .07), 0x8A7088, i, bol=2)
    for (a, b, zt), k in zip(((-1.45, 2.35, .9), (2.35, -1.5, .8), (.2, 4.4, 1.0), (-2.4, -1.2, .3), (1.0, .9, .3)), range(5)): # şimşek
        def simsek(p0, p1, r, k):
            n = [p0, p1]; g = .22
            for _ in range(5): n = [w for u, v in zip(n[:-1], n[1:]) for w in (u, (u+v)/2+q.normal(0, g, 3)*np.linalg.norm(v-u)*.5)]+[n[-1]]
            for u, v in zip(n[:-1], n[1:]): boru('igne', [u, v], [r, r], 0xE0D0FF, kenar=4, ince=2)
            if k: [simsek(n[i], n[i]+A((q.normal(0, .5), q.normal(0, .3), -q.uniform(.3, .8))), r*.5, 0) for i in q.integers(6, 22, 3)]
        t = A((a, b, h0(a, b)+zt)); simsek(t+A((q.normal(0, .4), .9, 1.6)), t, .011, 1); lamba(a, b-.25, t[2]+.35, 26, 0xB090FF, .1)
    bitir('firtina')
def bulutlu(r): # girdaplı mor bulut: ortası açık
    h, w = r.shape[:2]; al = lambda a: A(Image.fromarray(a.T[::-1, 150:850].astype('f')).resize((w, h), Image.BILINEAR)); x, y = XX-FM[0], fark(FM[1])*1.05; ro = np.hypot(x, y); don = 2.6*np.exp(-(ro/1.9)**2)*yum(4.6, 2.5, ro); c, s = np.cos(don), np.sin(don); dx, dy = x*c-y*s-x, x*s+y*c-y; n = kay(fbm(141, 2.0, .16, 14), dx, dy); n2 = kay(fbm(142, 2.4, .16, 4), dx, dy); d = .6*n+.6*n2; m = yum(.15, 2.0, d)*yum(.9, 2.2, ro)*.62
    isk = np.clip(.55+.35*(d-kay(d, .06, -.06))*3, .15, 1.3); par = sum(np.exp(-((XX-a)**2+fark(b)**2)/.55) for a, b in ((-1.45, 3.2), (2.35, -.6), (-2.4, -.6))); g = kar(R(0x2A1A50), R(0x7A5CB8), isk)+par[..., None]*R(0x9070E0)*.5; g = np.clip(g, 0, 1)**(1/2.2); g = np.stack([al(g[..., k]) for k in range(3)], -1); m = al(m)[..., None]; return r*(1-m)+g*m*.8
BOYA['firtina'] = dict(ort=44, golge=0x0C0820, sis=0x4A3888, sisk=.07, doy=1.1, ek=bulutlu)

BOLGE = {k[:-1]: v for k, v in list(globals().items()) if k in ('kumul_', 'kanyon_', 'vaha_', 'kemik_', 'harabe_', 'tuz_', 'gece_', 'cam_', 'firtina_')}
def bulut():
    a = fbm(201, 2.1, .14, 14); b = kay(a, .5*fbm(202, 2.4, .14, 3), .35*fbm(203, 2.4, .14, 3)); c = kay(fbm(204, 1.9, .2, 25), .3*fbm(202, 2.4, .14, 3), .2*fbm(203, 2.4, .14, 3)); d = .75*b+.35*c; al = yum(-.2, 2.6, d); al = al**1.2*.42; ton = np.clip(.86+.1*bul(d, .05)-.12*(bul(d, .12)-d), .6, 1)
    im = np.stack([ton*.98, ton*.985, ton, al], -1).transpose(1, 0, 2)[::-1]; m = Image.fromarray((np.clip(im, 0, 1)*255+.5).astype('u1'), 'RGBA'); m = m.crop((0, 0, NX, NY)); m.save('/opt/b3d/son/bulut.png', optimize=True); x = A(m).astype('f')[..., 3]; print('bulut', m.size, 'saydamlik ort %.1f en cok %.0f dikis %.2f komsu %.2f' % (x.mean(), x.max(), np.abs(x[0]-x[-1]).mean(), np.abs(x[1:]-x[:-1]).mean()))
if __name__ == '__main__':
    a = [x for x in sys.argv[1:] if not x.startswith('--')]
    if a[0] == 'bulut': bulut()
    elif a[0] == 'boya': [boya(x) for x in a[1:]]
    else: [BOLGE[x]() for x in (BOLGE if a[0] == 'hepsi' else a)]
