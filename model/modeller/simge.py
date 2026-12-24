"""Menü simgeleri. Yerel düzlem: x sağ, y ekranın üstü, z bakana doğru; bitir() bunu kameraya çevirir."""
from kit import *
from scipy.interpolate import CubicSpline, PchipInterpolator
A = np.array; pi = math.pi; EG = 30
def yon(a, z=0): return A((math.cos(a), math.sin(a), z))

# ---- yardımcılar ----
def temiz(m, guc=.12, leke=.25):  # küçük boyda pürüz kir gibi durmasın
    for n in m.node_tree.nodes:
        if n.type == 'BUMP': n.inputs['Strength'].default_value = guc
        if n.type == 'MIX' and n.blend_type == 'MULTIPLY' and .5 < n.inputs[0].default_value < .6: n.inputs[0].default_value = leke
    return m
def alevmat(ad, ic, orta, dis, guc=1.2):  # ortası açık, kenarı koyu ışıyan
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; n.nodes.clear(); L = n.links.new; w = n.nodes.new('ShaderNodeLayerWeight'); w.inputs[0].default_value = .35; r = n.nodes.new('ShaderNodeValToRGB'); e = r.color_ramp.elements; e[0].position = .04; e[0].color = (*hx(ic), 1); e[1].position = .72; e[1].color = (*hx(dis), 1); x = e.new(.32); x.color = (*hx(orta), 1)
    L(w.outputs['Facing'], r.inputs[0]); s = n.nodes.new('ShaderNodeEmission'); s.inputs[1].default_value = guc; L(r.outputs[0], s.inputs[0]); o = n.nodes.new('ShaderNodeOutputMaterial'); L(s.outputs[0], o.inputs[0]); return m
def M():
    m = malzeme(); Z = lambda ad, *a, g=.12, **k: temiz(zirh(ad, *a, **k), g)
    m.update(al=Z('al', 0xF6A828, 1, .2, 0xFFF6D8), alk=Z('alk', 0xC87420, 1, .27, 0xFFD890, g=.2), cel=Z('cel', 0x98A8BC, 1, .2, 0xFFFFFF), ob=Z('ob', 0x4A3C66, .5, .2, 0xEADCFF, g=.2), obk=Z('obk', 0x44345A, .5, .2, 0xEADCFF, 0xFF5208, 2.2, 1, g=.25), kz=Z('kz', 0xB01C12, .6, .22, 0xFFC090, kat=.9), kem=Z('kem', 0xF0DDB4, 0, .4, 0xFFFFFF, g=.3),
             ates=alevmat('ates', 0xFFE070, 0xFF8A10, 0xE02A04), kan=cam('kan', 0xD00010, .28), nar=nur('nar', 0xFF7A08), sar=nur('sar', 0xFFC030), kara=mat('kara', 0x120A18, 0, .5))
    for ad, h, g in (('al', 0xFF9A10, .075), ('alk', 0xD86010, .05), ('cel', 0x90B0D8, .05)): p = m[ad].node_tree.nodes['Principled BSDF']; p.inputs['Metallic'].default_value = .9; p.inputs['Emission Color'].default_value = (*hx(h), 1); p.inputs['Emission Strength'].default_value = g  # altın karanlıkta zeytine dönmesin
    return m
def _son(o):
    import bmesh; b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(o.data); b.free(); return o
def grup(fn, *a, k=(0, 0, 0), don=(0, 0, 0), s=1, **kw):
    once = set(D.objects); fn(*a, **kw); e = D.objects.new('grup', None); bpy.context.scene.collection.objects.link(e)
    for o in set(D.objects)-once-{e}:
        if o.parent is None: o.parent = e
    e.location = k; e.rotation_euler = don; e.scale = (s,)*3 if np.isscalar(s) else s; return e
def bitir(don=(0, 0, 0), s=1, k=(0, 0, 0), eg=EG):
    e = D.objects.new('ic', None); d = D.objects.new('dis_', None)
    for o in list(D.objects):
        if o not in (e, d) and o.parent is None and not o.name.startswith('dis_') and o.type != 'CAMERA' and o.name.split('.')[0] != 'i': o.parent = e
    for o in (e, d): bpy.context.scene.collection.objects.link(o)
    e.parent = d; e.rotation_euler = don; e.scale = (s,)*3; e.location = k; d.rotation_euler = (math.radians(eg), 0, 0)
def gozy(k, d, r, *a, tur=goz, don=0, **kw):
    """kit gözünü simge düzlemine oturtur (üst = +y, bakan = +z); d'nin x işareti çatıklık yönü, don: düzlem içi dönüş"""
    return grup(lambda: grup(tur, (0, 0, 0), (d[0], -d[2], d[1]), r, *a, don=(-pi/2, 0, 0), **kw), k=k, don=(0, 0, don))
def lamba(k, guc, renk, r=.1):
    l = D.lights.new('lamba', 'POINT'); l.energy = guc; l.color = hx(renk); l.shadow_soft_size = r; o = D.objects.new('lamba', l); o.location = k; bpy.context.scene.collection.objects.link(o)
def halka(k, R, r, m, don=(0, 0, 0), olc=(1, 1, 1)):
    bpy.ops.mesh.primitive_torus_add(location=k, rotation=don, major_radius=R, minor_radius=r, major_segments=72, minor_segments=14); o = bpy.context.object; o.scale = olc; o.data.materials.append(m); bpy.ops.object.shade_smooth(); return o
def torna(p, m, kenar=64, yum=0, kose=0, k=(0, 0, 0)):
    """(yarıçap, y) kesitini y ekseninde döndür"""
    p = A(p, float)
    if yum: s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; p = PchipInterpolator(s, p)(np.linspace(0, s[-1], yum))
    v = [(k[0]+max(r, 1e-6)*math.cos(w), k[1]+y, k[2]+max(r, 1e-6)*math.sin(w)) for r, y in p for w in np.arange(kenar)/kenar*2*pi]; f = [(j*kenar+i, j*kenar+(i+1) % kenar, (j+1)*kenar+(i+1) % kenar, (j+1)*kenar+i) for j in range(len(p)-1) for i in range(kenar)]
    o = _son(ag('torna', v, f, m))
    if not yum: o.data.set_sharp_from_angle(angle=.6)
    if kose: b = o.modifiers.new('b', 'BEVEL'); b.width = kose; b.segments = 3; b.limit_method = 'ANGLE'
    return o
def tel(n, r, m, kenar=14, sik=0, basik=1, duz=False):
    """Noktalardan geçen boru; r sayı ya da dizi; basik: z kalınlığı oranı"""
    n = A(n, float); N = sik or max(len(n)*8, 24); s = np.linspace(0, 1, len(n)); t = np.linspace(0, 1, N)
    c = A([np.interp(t, s, n[:, i]) for i in range(3)]).T if duz else (CubicSpline(s, n)(t) if len(n) > 2 else n[0]+(n[1]-n[0])*t[:, None]); R = np.full(N, r) if np.isscalar(r) else np.interp(t, np.linspace(0, 1, len(r)), r)
    d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; a = np.cross(d[0], (.31, .2, .93)); a /= np.linalg.norm(a); v = []
    for j in range(N):
        a = a-(a@d[j])*d[j]; a /= np.linalg.norm(a); b = np.cross(d[j], a)
        for i in range(kenar): w = i/kenar*2*pi; q = (a*math.cos(w)+b*math.sin(w))*max(R[j], .002); q[2] *= basik; v.append(c[j]+q)
    f = [(j*kenar+i, j*kenar+(i+1) % kenar, (j+1)*kenar+(i+1) % kenar, (j+1)*kenar+i) for j in range(N-1) for i in range(kenar)]+[tuple(range(kenar)), tuple(range((N-1)*kenar, N*kenar))]; return _son(ag('tel', v, f, m))
def alev(k, a, boy, en, m, dal=.18, z=0, ters=1, basik=.6):
    k = A(k, float); d, y = yon(a, z), yon(a+pi/2)*ters; t = np.linspace(0, 1, 7); P = [k+d*boy*q+y*boy*dal*math.sin(q*5)*q for q in t]; return tel(P, [en*.35, en*.8, en, en*.86, en*.6, en*.32, .004], m, 16, 48, basik)
def plaka(n, z0, kal, m, kose=.03): levha(n, z0, kal, m, kose, ayna=False)
def ofs(n, d):  # çokgeni içeri kaydır
    n = A(n, float); alan = sum(a[0]*b[1]-b[0]*a[1] for a, b in zip(n, np.roll(n, -1, 0))); d = d if alan > 0 else -d; o = []
    for i in range(len(n)):
        a, b, c = n[i-1], n[i], n[(i+1) % len(n)]; u = (b-a)/np.linalg.norm(b-a); w = (c-b)/np.linalg.norm(c-b); p, q = A((-u[1], u[0])), A((-w[1], w[0])); h = p+q; h /= np.linalg.norm(h); o.append(b+h*d/max(h@p, .35))
    return [tuple(x) for x in o]
def kristal(k, y, boy, en, m, kenar=6, bel=(.22, .7), ince=.75, dondur=0):
    k, y = A(k, float), A(y, float); y = y/np.linalg.norm(y); a = np.cross(y, (0, 0, 1)); a /= np.linalg.norm(a); b = np.cross(a, y); v = [k]
    for t, q in ((bel[0], 1), (bel[1]+1e-3, ince)): v += [k+y*boy*t+(a*math.cos(w)+b*math.sin(w))*en*q for w in np.arange(kenar)/kenar*2*pi+dondur]
    v.append(k+y*boy); f = [(0, 1+(i+1) % kenar, 1+i) for i in range(kenar)]+[(1+i, 1+(i+1) % kenar, 1+kenar+(i+1) % kenar, 1+kenar+i) for i in range(kenar)]+[(1+kenar+i, 1+kenar+(i+1) % kenar, 1+2*kenar) for i in range(kenar)]; o = _son(ag('kristal', v, f, m, yumusak=False)); q = o.modifiers.new('b', 'BEVEL'); q.width = en*.07; q.segments = 2; return o
def hilal(R, W, kal, m, ac=2.35, mer=-pi/2, k=(0, 0, 0), sirt=.45):
    v = []; N = 80; k = A(k, float)
    for t in np.linspace(-1, 1, N+1): w = W*max(math.cos(t*pi/2), 0)**.75+.004; e = kal*(w/W); d = yon(mer+t*ac); v += [k+d*R, k+d*(R-w*sirt)+A((0, 0, e)), k+d*(R-w), k+d*(R-w*sirt)-A((0, 0, e))]
    f = [(j*4+i, j*4+(i+1) % 4, j*4+4+(i+1) % 4, j*4+4+i) for j in range(N) for i in range(4)]; o = _son(ag('hilal', v, f, m)); o.data.set_sharp_from_angle(angle=.5); return o
def kanat(i, kok, katlar, a0, a1, bx=.8, by=.45, z=.05):
    """katlar: (adet, boy, en, malzeme)"""
    for kat, (n, L, w, mm) in enumerate(katlar):
        for j in range(n): t = j/(n-1); a = a0+(a1-a0)*t; u = min(t*1.35, 1); yaprak((kok[0]+i*bx*u, kok[1]+by*u, kok[2]+z*(kat+1)+.1*kat+.012*j), (i*math.cos(a), math.sin(a), .1), (0, 0, 1), L*(.62+.45*math.sin(t*pi*.62+.25)), w, mm, .35, .06, 1.1, .5, .035, .35)
def maske(ob, bz, g):  # çakal maskesi (dünya ekseninde: burun -y, kulak +z); g(i): o yanın gözü
    yaprak((0, -.35, 1.2), (0, -1, -.42), (0, -.3, 1), 1.15, .34, ob, .55, .05, .8, .3, .05, .35); yaprak((0, -.3, 1.27), (0, -1, -.4), (0, -.3, 1), .95, .12, bz, .5, .02, 1, .3, .05, .5)
    for i in (-1, 1):
        yaprak((i*.1, -.42, 1.02), (i*.18, -1, -.42), (i*1, -.2, .35), .88, .25, ob, .4, .02, .9, .3, .045, .1); yaprak((i*.17, -.38, 1.24), (i*.5, .5, 1), (i*.3, -1, .3), 1.05, .25, ob, -.5, -.1, .9, .3, .05, 0); yaprak((i*.18, -.42, 1.26), (i*.5, .5, 1), (i*.3, -1, .3), .85, .13, bz, -.4, -.1, .9, .3, .03, 0)
        yaprak((i*.07, -.6, 1.24), (i*1, .35, .22), (0, -.7, 1), .48, .08, bz, .5, -.1, 1, .3, .04, .2); g(i)

# ---- A) silahlar ----
def si_gunes(f):
    m = M()
    for i in range(8): a = i*pi/4; yaprak(yon(a)*.6, yon(a), (0, 0, 1), 1.3, .3, m['al'], .45, .08, 1, .3, .06, .4); alev(yon(a+pi/8)*.7-A((0, 0, .1)), a+pi/8, 1.05, .2, m['ates'], .2)
    kure((0, 0, 0), .8, m['alk'], (1, 1, .5)); halka((0, 0, .12), .8, .13, m['al']); kure((0, 0, .22), .5, cam('cg', 0xFF7A08, .4), (1, 1, .7)); halka((0, 0, .38), .5, .06, m['al'])
    for i in range(16): kure(yon(i*pi/8)*.66+A((0, 0, .36)), .05, m['sar'])
    for a in (0, pi/2, pi, 1.5*pi): kristal(yon(a)*.02+A((0, 0, .56)), yon(a), .36, .08, m['sar'], 4, (.2, .3), .9)
    bitir((-.12, .16, 0), 1.0)
def si_sacma(f):
    m = M()
    def top():
        govdele([(-1.0, 0, .2, .2), (-.85, 0, .34, .3), (-.2, 0, .42, .36), (.05, 0, .5, .34), (.2, 0, .46, .3)], m['ob'], us=3); yaprak((0, -.95, .3), (0, 1, 0), (0, 0, 1), 1.25, .28, m['al'], .5, .02, .9, .35, .05, .5); kure((0, -.25, .5), .15, cam('t', 0xFF6A08, .4))
        tel([(0, -.9, -.05), (0, -1.25, -.1), (.18, -1.75, -.15)], [.2, .19, .26], m['kz']); halka((0, -.95, 0), .24, .07, m['al'], (pi/2, 0, 0)); halka((.2, -1.72, -.15), .22, .07, m['al'], (pi/2, .3, 0))
        for j, (x, z) in enumerate(((-2, 0), (2, 0), (-1, .22), (1, .22), (0, .34))):
            d = A((x*.27, 1, .30)); d /= np.linalg.norm(d); b = A((x*.16, .05, z*.8)); L = 1.3+.12*(2-abs(x)); silindir(b, b+d*L, .15, .2, m['cel']); u = b+d*L
            for t, r in ((.35, .185), (.66, .2)): silindir(b+d*L*(t-.04), b+d*L*(t+.04), r, r, m['al'])
            silindir(u-d*.14, u+d*.04, .25, .28, m['al']); silindir(u, u+d*.055, .2, .2, m['nar']); silindir(u+d*.05, u+d*.062, .12, .12, m['sar'])
    grup(top, don=(-.05, 0, -.62), k=(-.42, -.45, 0), s=1.12); bitir((0, 0, 0), .93)
def si_fuze(f):
    m = M()
    def r():
        torna([(0, -1.0), (.22, -1.0), (.26, -.9), (.4, -.3), (.42, .2), (.34, .5), (0, .55)], m['kz'], yum=40); torna([(.3, -1.12), (.3, -.9), (.24, -.86), (.2, -1.12)], m['al'], kose=.02)
        for y, R in ((-.45, .39), (.1, .43)): halka((0, y, 0), R, .055, m['al'], (pi/2, 0, 0))
        for w in range(4): a = w*pi/2+pi/4; d = A((math.cos(a), 0, math.sin(a))); yaprak(d*.3+A((0, -.35, 0)), d*.62+A((0, -1, 0)), np.cross(d, (0, 1, 0)), 1.0, .24, m['ob'], .1, 0, .9, .4, .06, .2); yaprak(d*.34+A((0, -.28, .03)), d*.62+A((0, -1, 0)), np.cross(d, (0, 1, 0)), .8, .08, m['al'], .5, 0, .9, .4, .09, .2)
        for w in range(12): a = w*pi/6; d = A((math.cos(a), 0, math.sin(a))); yaprak(d*.2+A((0, .62, 0)), d*.9+A((0, -.55, 0)), d*.4+A((0, 1, 0)), .55, .16, m['kem'], .4, .3, .9, .4, .04, .3)
        g = Govde().boru((0, .5, 0), (.02, .85, 0), .25, .22, 0xD86A4A, .1).elips((.04, 1.08, 0), (.31, .35, .3), 0xE07850, .1); g.kur('b', temiz(mat('b', 'nokta', puruz=.4, kat=.5, kabart=('gurultu', 12, .5)), .3), ((-.5, .3, -.5), (.6, 1.6, .5)), 90)
        boynuz([(.04, 1.22, .02), (.1, 1.5, .03), (.32, 1.7, .03), (.55, 1.55, .03), (.52, 1.32, .03)], .22, m['boynuz'], uc=(0xF0A030, 0x3A2010)); yaprak((-.14, .98, .27), (.45, 1, .0), (-.4, .3, 1), .5, .1, m['alk'], .5, 0, 1, .3, .05, .4); gozy((.06, 1.12, .3), (-.05, .1, 1), .12, 0xFFF0A8, 0x8A1810, acik=1.9, alt=1.6, bebek='nokta', egim=.15, don=pi/2)
        for a, L, w in ((-pi/2, .95, .2), (-pi/2-.35, .6, .13), (-pi/2+.35, .6, .13)): alev((0, -1.08, .0), a, L, w, m['ates'], .1)
    grup(r, don=(.0, 0, -.72), k=(-.12, -.05, 0), s=1.06); lamba((-1.2, -1.2, .8), 25, 0xFF7010); bitir((0, 0, 0), 1)
def si_simsek(f):
    m = M(); p = [(.95, 1.8), (-.05, 1.8), (-.85, -.12), (-.2, -.12), (-.62, -1.8), (.88, .42), (.2, .42)]; mv = alevmat('mv', 0xE8FFFF, 0x40D0FF, 0x0878F0); plaka(p, -.14, .28, m['al'], .06); plaka(ofs(p, .13), .1, .14, nur('sc', 0x18B8FF, 1.25), .05); plaka(ofs(p, .24), .2, .08, nur('sb', 0xC8F8FF, 1.25), .03)
    for y, R in ((.62, .98), (.16, 1.12), (-.3, .98)): halka((0, y, 0), R, .13, m['ob'] if y != .16 else m['al'], (pi/2+.42, .14, 0))
    for i in (-1, 1):
        for a in (.5, -.45): P = [A((i*(.95+.18*j), a+.22*(j+1)*np.sign(a)*.8+(.16 if j % 2 else -.14), .3)) for j in range(5)]; tel(P, [.07, .06, .05, .035, .01], mv, 8, 40, duz=True)
    lamba((0, .1, 1.1), 30, 0x40C0FF); bitir((0, .18, -.05), 1)
def si_alev(f):
    m = M(); K = m['obk']
    def bas_():
        for a, L, w, d in ((.02, 1.9, .3, .1), (.32, 1.45, .2, .16), (-.3, 1.45, .2, -.16), (.16, 1.7, .2, -.1), (-.14, 1.7, .2, .14)): alev((-.05, .02, 0), a, L, w, m['ates'], d)
        g = Govde().elips((-.75, .1, 0), (.55, .5, .42), 0, .15).boru((-.6, .28, 0), (.35, .42, 0), .36, .2, 0, .15).boru((-.6, -.2, 0), (.2, -.45, 0), .25, .12, 0, .1); g.kur('b', K, ((-1.6, -1, -.7), (.9, 1, .7)), 110)
        yaprak((-1.0, .5, .12), (1, .08, 0), (0, .9, .6), 1.55, .24, m['al'], .5, .12, .9, .35, .06, .5); yaprak((-.95, -.3, .2), (1, -.3, 0), (0, -.4, 1), 1.3, .16, m['al'], .4, .0, .9, .35, .05, .3); yaprak((-.65, .56, .36), (1, .02, -.1), (-.1, .4, 1), .75, .11, m['alk'], .5, .1, 1, .3, .06, .4); gozy((-.32, .33, .38), (-.06, .15, 1), .16, 0xFFC818, 0x3A2A48, acik=1.2, bebek='catal', egim=.5)
        kure((.4, .52, .1), .11, m['al'], (1, .8, 1)); boynuz([(-.75, .55, .2), (-1.1, .85, .3), (-1.45, 1.25, .25), (-1.35, 1.65, .2)], .19, m['boynuz'], halka=8, uc=(0xC07828, 0xFFF0C8)); boynuz([(-.95, .3, .35), (-1.4, .5, .45), (-1.75, .85, .4)], .13, m['boynuz'], halka=6, uc=(0xC07828, 0xFFF0C8))
        for j in range(4): boynuz([(-.05+.14*j, .2+.03*j, .22), (0+.14*j, -.02+.04*j, .24)], .055, m['dis'], uc=(0xF0DDB4, 0xFFFFFF)); boynuz([(-.15+.12*j, -.22-.045*j, .16), (-.1+.12*j, -.02-.05*j, .18)], .045, m['dis'], uc=(0xF0DDB4, 0xFFFFFF))
        for j in range(3): yaprak((-.95-.1*j, -.05-.2*j, .3-.05*j), (-1, .15-.35*j, .2), (0, 0, 1), .75, .2, m['kz'] if j % 2 == 0 else m['al'], .4, .1, 1, .4, .05, .4)
        silindir((-1.1, -.15, 0), (-1.55, -.75, 0), .4, .34, m['alk']); silindir((-1.42, -.58, 0), (-1.55, -.76, 0), .42, .42, m['al'])
    grup(bas_, don=(0, -.2, .5), k=(-.05, -.3, 0), s=1.0); lamba((.5, .2, 1.0), 25, 0xFF7010); bitir()
def si_hilal(f):
    m = M(); a = -.75*pi-.1; hilal(1.75, .95, .24, m['al'], 2.25, a); hilal(1.64, .5, .27, m['ob'], 1.55, a, sirt=.5); hilal(1.55, .16, .33, m['nar'], 1.35, a)
    kure(yon(a)*1.3+A((0, 0, .2)), .25, cam('t', 0xFF3010, .4), (1, 1, .7)); halka(yon(a)*1.3+A((0, 0, .2)), .25, .065, m['al'])
    for i in (-1, 1):
        for j in (1, 2): d = yon(a+i*(.42*j)); kure(d*1.32+A((0, 0, .24)), .1-.02*j, m['sar'])
        for j in range(3): d = yon(a+i*(.3+.35*j)); yaprak(d*1.68, d*.8+yon(a+i*(.3+.35*j)+i*pi/2)*.6, (0, 0, 1), .42-.06*j, .13, m['alk'], .4, 0, 1, .3, .05, .4)
    kristal((.42, -.32, 0), (0, 1, .0), 1.1, .16, m['sar'], 4, (.5, .5), 1); kristal((-.13, .23, 0), (1, 0, 0), 1.1, .16, m['sar'], 4, (.5, .5), 1); bitir((-.1, .12, 0), 1.02, (.1, .1, 0))
def si_testere(f):
    m = M(); n = 12; p = []
    for j in range(n): a = -j*2*pi/n; p += [tuple(yon(a)[:2]*1.28), tuple(yon(a-.04)[:2]*1.82), tuple(yon(a-.2)[:2]*1.6), tuple(yon(a-.38)[:2]*1.34)]
    plaka(p, -.07, .14, m['cel'], .045); halka((0, 0, 0), 1.18, .12, m['al'], olc=(1, 1, 1.3)); torna([(0, -.12), (1.12, -.12), (1.12, .12), (.5, .16), (0, .16)], m['ob'], kose=.02).rotation_euler = (pi/2, 0, 0)
    for j in range(6): a = j*pi/3; yaprak(yon(a)*.42+A((0, 0, .15)), yon(a+.35), (0, 0, 1), .74, .15, m['nar'], .15, 0, 1, .4, .04, 0); yaprak(yon(a+.5)*.42+A((0, 0, .15)), yon(a+.85), (0, 0, 1), .72, .12, m['al'], .5, 0, 1, .4, .06, .4)
    halka((0, 0, .2), .42, .1, m['al']); kure((0, 0, .22), .34, cam('t', 0xFFA020, .4), (1, 1, .75)); bitir((-.42, .42, 0), 1.03)
def si_cam(f):
    m = M(); C = 1.22; kure((0, 0, 0), C, cam('c', 0x08C8D0, .5))
    for w in (0, 1, 2): halka((0, 0, 0), C+.03, .075, m['al'], (0, pi/2+.3+w*pi/3, 0))
    halka((0, 0, 0), C+.03, .1, m['al'], (pi/2, 0, 0)); halka((0, .75, 0), .98, .06, m['al'], (pi/2, 0, 0)); halka((0, -.75, 0), .98, .06, m['al'], (pi/2, 0, 0))
    torna([(0, 1.05), (.5, 1.08), (.52, 1.22), (.34, 1.3), (.32, 1.55), (.4, 1.6), (.38, 1.72), (0, 1.72)], m['al'], kose=.025); tel([(0, 1.7, 0), (.08, 1.98, 0), (.36, 2.12, .05), (.6, 2.0, .1)], .055, m['kem'])
    for a in (0, .9, 1.9, -.9, -2, 3): alev((.6, 2.0, .12), a+.3, .42, .09, m['ates'], .1)
    kristal((0, -.42, C+.06), (0, 1, 0), .84, .2, nur('sb', 0xD0FFFF), 4, (.5, .5), 1); halka((0, 0, C+.02), .36, .06, m['al']); lamba((.6, 2, .7), 10, 0xFF8020); bitir((.28, .1, -.22), .93, (.0, -.35, 0))
def si_ayaz(f):
    m = M(); b = cam('buz', 0x58B8FF, .45); b2 = cam('buz2', 0xC8F0FF, .6); sb = nur('sb', 0xE0FAFF)
    for j in range(6):
        a = pi/2+j*pi/3; d = yon(a); kristal(d*.25, d, 1.58, .26, b, 6, (.5, .72), .8); kristal(d*.4+A((0, 0, .2)), d, 1.0, .1, sb, 4, (.5, .6), .8)
        for i in (-1, 1): kristal(d*.82, yon(a+i*.85), .72, .13, b2, 6, (.4, .7), .8)
        kristal(yon(a+pi/6)*.2, yon(a+pi/6), .75, .16, b2, 6, (.4, .7), .8)
    kristal((0, 0, -.5), (0, .001, 1), 1.2, .5, b2, 6, (.4, .6), .9); halka((0, 0, .12), .5, .07, m['al']); lamba((0, 0, 1.4), 25, 0x80D0FF); bitir((-.2, .25, .12), 1)
def si_zehir(f):
    m = M(); ye = cam('ye', 0x40E818, .6); z = temiz(zirh('zum', 0x16907C, .5, .22, 0xA0FFE0, None, 3, .9), .2)
    torna([(0, -1.8), (.45, -1.8), (.95, -1.45), (1.12, -.95), (.9, -.42), (.42, -.1), (.36, .12)], ye, yum=50); halka((0, -.02, 0), .42, .11, m['al'], (pi/2, 0, 0)); halka((0, -.95, 0), 1.12, .07, m['al'], (pi/2, 0, 0)); torna([(0, -1.86), (.6, -1.86), (.62, -1.7), (.45, -1.62)], m['al'], kose=.03)
    for w in range(6): a = w*pi/3+pi/6; d = A((math.cos(a), 0, math.sin(a))); tel([d*r+A((0, y, 0)) for r, y in ((.44, -.05), (.95, -.42), (1.15, -.95), (.98, -1.45), (.5, -1.8))], .045, m['al'])
    ys = nur('ys', 0xD8FF80); [kure((x, y, 1.02), r, ys, (1, 1, .5)) for x, y, r in ((-.25, -.62, .12), (.22, -.45, .08), (.1, -1.25, .13), (-.42, -1.2, .07), (.4, -.72, .06))]
    g = Govde().boru((0, -.1, 0), (0, .5, -.05), .28, .3, 0x14806E, .1).elips((0, .85, -.08), (.72, .72, .13), 0x14705E, .12).elips((0, .7, .04), (.25, .75, .14), 0xF0C060, .06).elips((0, 1.3, .2), (.34, .36, .28), 0x189078, .1).elips((0, 1.1, .42), (.25, .24, .22), 0x189078, .1)
    g.kur('k', mat('pul', 'nokta', metal=.3, puruz=.27, kat=.7, kabart=('pul', 9, .7)), ((-1, -.2, -.5), (1, 1.9, .9)), 130)
    for i in (-1, 1):
        for j in range(6): w = -.75+j*.4; yaprak((i*.4, .72+.07*j, -.06), (i*math.cos(w), math.sin(w), .05), (0, 0, 1), .78, .2, z if j % 2 else m['al'], .3, .05, 1.1, .45, .035, .3)
        yaprak((i*.03, 1.38, .56), (i*1, .42, -.1), (0, .3, 1), .52, .09, m['al'], .5, .1, 1, .3, .05, .4); gozy((i*.2, 1.24, .53), (i*.35, .1, 1), .115, 0x60FFB0, 0x0E4A40, acik=1.1, bebek='elmas', egim=.5, boy=(1.2, .9)); boynuz([(i*.13, .98, .6), (i*.14, .8, .66), (i*.12, .6, .62)], .06, m['dis'], uc=(0xF0DDB4, 0xFFFFFF))
    lamba((0, -.6, 1.6), 14, 0x60FF40); bitir((.1, .12, 0), 1, (0, 0, 0))
def si_serap(f):
    m = M(); pe = cam('pe', 0xFF38A8, .6); p = [(0, 1.25), (-1.3, -1.0), (1.3, -1.0)]; ag('prizma', [(0, 1.1, 0), (-1.12, -.9, 0), (1.12, -.9, 0), (0, -.2, .75)], [(0, 1, 3), (1, 2, 3), (2, 0, 3), (0, 2, 1)], pe, yumusak=False, kose=.03)
    P = [A((x, y, 0)) for x, y in p]; pn = nur('pn', 0xFF60C0)
    for j in range(3): a, b = P[j], P[(j+1) % 3]; silindir(a, b, .12, .12, m['al'], 6); c = (a+b)/2; silindir(c-(b-a)*.09, c+(b-a)*.09, .17, .17, m['alk'], 6); kure(a, .23, m['al']); kure(a+A((0, 0, .18)), .1, pn); tel([a*.95+A((0, 0, .1)), A((0, -.2, .78))], .035, m['al'])
    kure((0, -.2, .78), .13, nur('bb', 0xFFE8F8)); tel([(-1.95, -.75, .1), (-.55, -.05, .35)], [.05, .09], nur('bb2', 0xFFF0FF))
    for j, (h, r) in enumerate(((0xFFC0E8, .1), (0xFF48B8, .12), (0xB040FF, .12), (0x6040FF, .1))): a = .72-.3*j; tel([(.35, .0, .35), A((.35, .0, .35))+yon(a)*1.95], [.04, r*1.25], nur('r%d' % j, h))
    lamba((.8, .2, 1.2), 20, 0xFF40B0); bitir((-.1, -.1, .04), .92, (-.12, 0, 0))
def si_hortum(f):
    m = M(); q = np.random.default_rng(5); ku = [temiz(mat('ku%d' % j, h, 0, .6, kabart=('gurultu', 9, .6), isima=.12), .35) for j, h in enumerate((0xF0B050, 0xC87830, 0xFFDC90))]; X = lambda t: .28*np.sin(t*4.5)*(1-t*.6)
    torna([(.03, -1.75), (.12, -1.2), (.3, -.5), (.6, .3), (1.0, 1.05), (.6, 1.2), (0, .9)], temiz(mat('icku', 0x8A4A20, 0, .7, kabart=('gurultu', 6, .8)), .5), yum=40)
    for s in range(3):
        t = np.linspace(0, 1, 110); w = t*4.2*2*pi+s*2*pi/3; R = .06+1.28*t**1.35; tel(np.c_[X(t)+R*np.cos(w), -1.75+2.95*t+.1*np.sin(w), R*np.sin(w)*.75], .035+.17*t**.9, ku[s], 12, 420)
    for j in range(2): t = np.linspace(.35, 1, 60); w = t*6*pi+j*pi+1; R = .2+1.42*t**1.35; tel(np.c_[X(t)+R*np.cos(w), -1.62+2.95*t, R*np.sin(w)*.75], np.r_[.01, np.full(8, .045), .01], m['nar'], 8, 260)
    for j in range(11): a = q.uniform(0, 6.28); t = q.uniform(.25, 1); r = .35+1.4*t; k = A((r*math.cos(a), -1.6+2.9*t, abs(math.sin(a))*r*.7+.2)); kristal(k, q.normal(size=3), q.uniform(.22, .42), q.uniform(.07, .13), m['al'] if j % 2 else m['ob'], 5)
    lamba((-1, -1, 1.2), 10, 0xFF8020); bitir((.3, 0, -.12), 1.0, (0, .1, 0))
def si_sahin(f):
    m = M(); al, ak, ob = m['al'], m['alk'], m['ob']
    for i in (-1, 1): kanat(i, (i*.28, .3, -.1), ((9, 1.55, .17, ob), (8, 1.15, .17, al), (6, .7, .15, m['kz']), (5, .42, .13, al)), -1.05, 1.12, .62, .42)
    for j in range(5): a = -pi/2+(j-2)*.26; yaprak((0, -.45, -.05+.02*(2-abs(j-2))), yon(a), (0, 0, 1), 1.3-.1*abs(j-2), .17, al if j % 2 == 0 else ob, .35, .05, 1, .6, .04, .35)
    g = Govde().elips((0, -.05, .1), (.38, .72, .34), 0xE8A030, .1).elips((0, .75, .2), (.35, .35, .32), 0xF0A828, .15); g.kur('b', al, ((-.7, -1, -.5), (.7, 1.3, .8)), 100)
    for s in range(4):
        for j in range(-1, 2): yaprak((j*.2*(1-.12*s), .38-.26*s-.04*abs(j), .42-.03*abs(j)), (j*.25, -1, .1), (j*.4, .2, 1), .42, .15, al if (s+j) % 2 else ak, .4, .1, 1, .4, .035, .4)
    yaprak((0, 1.1, .3), (0, -1, .5), (0, .5, 1), .42, .14, ob, .5, .1, 1, .3, .05, .4); boynuz([(0, .78, .45), (0, .72, .74), (0, .54, .84), (0, .4, .74)], .15, m['boynuz'], uc=(0xFFC040, 0x2A1810))
    for i in (-1, 1): gozy((i*.21, .83, .5), (i*.5, .1, 1), .115, 0xFFB818, 0x3A2A48, acik=.95, bebek='yuvarlak', egim=.55, boy=(1.2, .95)); yaprak((i*.02, .90, .64), (i*1, .5, -.25), (0, .4, 1), .62, .1, al, .5, .1, 1, .3, .05, .4); yaprak((i*.24, .7, .46), (i*.35, -1, -.1), (i*.5, 0, 1), .42, .06, ob, .5, .1, 1, .3, .04, .4); yaprak((i*.2, 1.0, .1), (i*.7, 1, -.2), (0, 0, 1), .5, .12, ob, .4, .1, 1, .3, .05, .4)
    halka((0, 1.4, .05), .3, .06, al); kure((0, 1.4, .05), .27, cam('gu', 0xFF5008, .4), (1, 1, .5)); bitir((-.08, 0, 0), .87, (0, -.02, 0))
def si_mizrak(f):
    m = M(); ov = temiz(zirh('ov', 0x5A3C90, .5, .18, 0xF0DCFF, 0xC050FF, 2.0, 1), .2)
    def r():
        yaprak((0, -.35, .06), (0, 1, 0), (0, 0, 1), 2.35, .52, ov, .3, .02, .85, .28, .09, .4); yaprak((0, -.35, -.1), (0, 1, 0), (0, 0, -1), 2.3, .5, ov, .3, .02, .85, .28, .09, .4); yaprak((0, -.1, .3), (0, 1, 0), (0, 0, 1), 1.75, .085, nur('m2', 0xE8B0FF), .5, .06, 1, .3, .05, 0)
        for i in (-1, 1): yaprak((i*.16, -.4, .06), (i*1, .9, .05), (0, 0, 1), .85, .17, m['al'], .4, 0, 1, .3, .06, .4); yaprak((i*.16, -.5, .08), (i*1, -.35, .05), (0, 0, 1), .62, .14, m['al'], .4, 0, 1, .3, .06, .4)
        torna([(.1, -.95), (.2, -.9), (.17, -.7), (.3, -.45), (.2, -.2), (.08, -.05)], m['al'], yum=30); kure((0, -.45, .28), .15, nur('m3', 0xD070FF), (1, 1, .7)); halka((0, -.45, .26), .16, .045, m['al']); silindir((0, -2.1, 0), (0, -.85, 0), .1, .1, m['kz'])
        for y in (-1.05, -1.3, -1.55): halka((0, y, 0), .11, .045, m['al'], (pi/2, 0, 0))
        mm = alevmat('mm', 0xF0C0FF, 0xB040FF, 0x5010C0)
        for j in range(3): alev(((j-1)*.3, .3+.35*j, -.2), pi/2+(1-j)*.5, 1.0, .1, mm, .2)
    grup(r, don=(.05, .3, -.7), k=(.02, .0, 0), s=1.0); lamba((.6, .6, 1.3), 18, 0xB050FF); bitir()

# ---- B) pasif kartlar ----
def k_hasar(f):
    m = M(); od = temiz(zirh('od', 0xA04A20, .1, .4, 0xFFB070, None, 3, .6), .5); torna([(.86, -1.35), (.98, -1.1), (1.13, -.3), (1.13, .1), (1.0, .85), (.88, 1.15), (.74, 1.15), (.74, -1.35)], od, 84)
    for w in range(14): a = w*2*pi/14; d = A((math.cos(a), 0, math.sin(a))); tel([d*r+A((0, y, 0)) for r, y in ((.88, -1.33), (1.145, -.3), (1.145, .1), (.89, 1.13))], .022, m['kara'], 6)
    for y, R in ((-1.0, 1.02), (-.45, 1.13), (.38, 1.12), (.92, .98)): torna([(R-.03, y-.12), (R+.07, y-.12), (R+.07, y+.12), (R-.05, y+.12)], m['al'], kose=.02)
    kure((0, 1.0, 0), .75, m['nar'], (1, .3, 1)); q = np.random.default_rng(2)
    for j in range(14): a = q.uniform(0, 6.28); r = q.uniform(0, .6); kristal((r*math.cos(a), 1.12, r*math.sin(a)), q.normal(size=3)*.6+A((0, 1, 0)), .32, .12, m['obk'], 5)
    for x, L, w, z in ((0, 1.15, .26, 0), (-.38, .8, .18, .1), (.38, .85, .18, -.1), (.12, .7, .15, .4)): alev((x, 1.05, z), pi/2-x*.4, L, w, m['ates'], .16)
    kristal((0, -.6, 1.2), (0, 1, 0), 1.0, .3, m['kz'], 4, (.4, .4), 1); alev((0, -.42, 1.42), pi/2, .7, .17, m['ates'], .12, basik=.3); lamba((0, 1.7, .9), 14, 0xFF7010); bitir((.38, 0, -.16), .9, (.04, -.3, 0))
def k_atis(f):
    m = M()
    def r():
        silindir((-.3, .42, 0), (1.75, .42, 0), .2, .17, m['al']); silindir((-.2, .16, 0), (1.3, .16, 0), .11, .09, m['cel'])
        for x in (.35, .9, 1.35): silindir((x-.05, .42, 0), (x+.05, .42, 0), .24, .24, m['alk'])
        silindir((1.6, .42, 0), (1.82, .42, 0), .24, .29, m['al']); silindir((1.8, .42, 0), (1.835, .42, 0), .2, .2, m['nar'])
        plaka([(-.95, .72), (.35, .68), (.45, .1), (.2, -.12), (-.55, -.2), (-1.05, .1)], -.24, .48, m['ob'], .1); kure((-.2, .32, .24), .27, cam('t', 0xFF5A08, .4), (1, 1, .5)); halka((-.2, .32, .26), .28, .065, m['al'])
        tel([(-.75, .25, 0), (-1.1, -.25, 0), (-1.25, -.95, 0), (-1.55, -1.35, 0)], [.28, .27, .25, .3], m['kz'], 16, 40); halka((-.98, .02, 0), .29, .07, m['al'], (pi/2, 0, 0)); kure((-1.55, -1.32, 0), .33, m['al'], (1, .7, 1))
        tel([(-.7, -.15, 0), (-.62, -.62, 0), (-.1, -.72, 0), (.22, -.45, 0), (.25, -.05, 0)], .075, m['al']); boynuz([(-.25, -.1, 0), (-.18, -.35, 0), (-.32, -.58, 0)], .11, m['al'])
        boynuz([(-.8, .6, 0), (-.95, .95, 0), (-1.3, 1.1, 0)], .16, m['al']); yaprak((-.95, .74, .05), (1, -.0, 0), (0, 1, .5), 1.35, .15, m['al'], .4, 0, 1, .3, .05, .4)
    grup(r, don=(.1, -.35, .42), k=(-.05, .02, 0), s=.97); bitir()
def k_kritik(f):  # Horus gözü: taş kakma
    m = M(); al = m['al']; gozy((0, .1, .28), (0, 0, 1), .5, 0x18C0D0, al, .0, False, tur=tas_goz)
    tel([(-1.5, -.05, 0), (-.9, .5, .05), (0, .78, .1), (.9, .5, .05), (1.75, -.02, 0)], [.1, .16, .2, .17, .03], al, 16, 60); tel([(-1.5, -.05, 0), (-.8, -.32, .05), (0, -.48, .1), (.8, -.3, .05), (1.3, .15, 0)], [.1, .13, .15, .13, .08], al, 16, 60)
    tel([(-1.55, .75, 0), (-.9, 1.25, 0), (0, 1.45, .05), (1, 1.2, 0), (1.8, .65, 0)], [.1, .2, .23, .18, .03], m['alk'], 16, 60)
    tel([(-.3, -.5, .05), (-.36, -1.0, .05), (-.55, -1.6, .03)], [.17, .15, .02], al, 14, 40); w = np.linspace(0, 1, 40); a = -pi/2-.25+w*4.6*1.6; R = .42*(1-w*.72); S = [(.15, -.5, .08), (.45, -1.0, .08), (.85, -1.38, .05)]; c = A((1.2, -1.08, .05)); tel(S+[tuple(c+yon(u)*r) for u, r in zip(a, R)], [.12]+[.12]*3+[.11, .1, .09, .07], al, 14, 160)
    bitir((-.08, .12, 0), 1.0, (-.05, .08, 0))
def kalp(kal=.5, s=1.3, N=72, K=16):
    v = []; t = np.linspace(0, 2*pi, N, endpoint=False); X = np.sin(t)**3; Y = (13*np.cos(t)-5*np.cos(2*t)-2*np.cos(3*t)-np.cos(4*t))/16+.08
    for j in range(K+1): u = j/K*pi/2; r = max(math.cos(u), 0)**.8 if j < K else 0; v += [(x*r*s, y*r*s, math.sin(u)*kal) for x, y in zip(X, Y)]
    return A(v), [(j*N+i, j*N+(i+1) % N, (j+1)*N+(i+1) % N, (j+1)*N+i) for j in range(K) for i in range(N)], np.c_[X, Y]
def k_can(f):
    m = M(); v, F, C = kalp(.62); _son(ag('kalp', v, F, m['kan'])); c = np.r_[C, C[:1]]*1.36; tel(np.c_[c, c[:, :1]*0], .15, m['al'], 14, 220, duz=True); c2 = c*.86; tel(np.c_[c2, c2[:, :1]*0+.34], .04, m['al'], 10, 200, duz=True); plaka([tuple(x) for x in C*1.3], -.15, .12, m['alk'], .02)
    for j in range(20): i = int(j/20*len(C)); kure((*(C[i]*1.38), .14), .065, m['sar'])
    halka((0, 1.35, .0), .24, .08, m['al']); torna([(0, .55), (.16, .6), (.2, .85), (.12, 1.12), (0, 1.14)], m['al'], yum=20, k=(0, 0, .1))
    for i in (-1, 1): yaprak((i*.12, .8, .3), (i*1, .32, .1), (0, .2, 1), .85, .13, m['al'], .4, .25, 1, .3, .05, .4); yaprak((i*1.22, -.3, .1), (i*.5, -1, 0), (0, 0, 1), .9, .16, m['al'], .4, 0, 1, .3, .05, .4)
    kristal((0, -.62, .56), (0, 1, 0), .9, .2, nur('ka', 0xFF7060), 4, (.6, .6), 1); lamba((0, 0, 1.6), 14, 0xFF4030); bitir((-.12, .2, 0), .98, (0, -.02, 0))
def k_zirh(f):
    m = M(); al, ob = m['al'], m['ob']; t = temiz(zirh('tas', 0xB89A78, .1, .5, 0xFFF4DC, 0xFF6A08, 1.6, .3), .7, .5); g = Govde().elips((0, .45, 0), (1.08, .85, .48), 0, .2).elips((0, -.55, 0), (.8, .85, .42), 0, .25)
    g.oy((0, 1.5, .1), (.5, .55, 1.2), .05).oy((-1.5, .75, 0), (.45, .6, 1.2), .05).oy((1.5, .75, 0), (.45, .6, 1.2), .05); g.kur('g', ob, ((-1.5, -1.7, -.8), (1.5, 1.6, .9)), 100)
    for j in range(4): yaprak((0, .28-.33*j, .5-.03*j), (0, -1, .02), (0, .15, 1), .62, .74-.05*j, t if j % 2 == 0 else al, .32, .12, .55, .35, .08, .2)
    for i in (-1, 1):
        yaprak((i*.04, .62, .46), (i*1, .12, -.3), (i*.15, .05, 1), 1.08, .46, t, .5, .12, .7, .4, .09, .25); yaprak((i*.02, .22, .56), (i*1, .34, -.35), (i*.15, -.1, 1), 1.1, .12, al, .5, .12, .9, .4, .07, .4)
        for j in range(3): yaprak((i*(.58+.05*j), 1.08-.22*j, .24-.06*j), (i*1, .34-.42*j, -.15), (i*.2, .5, 1), 1.2-.08*j, .34, (al, ob, al)[j], .5, .22, .9, .4, .08, .35)
    tel([(-.62, 1.2, .2), (-.42, .98, .42), (0, .84, .54), (.42, .98, .42), (.62, 1.2, .2)], .1, al); kure((0, .6, .74), .24, cam('t', 0xFF4808, .5), (1, 1, .6)); halka((0, .6, .76), .24, .07, al)
    torna([(.84, -1.2), (.94, -1.2), (.94, -.98), (.84, -.98)], al, kose=.03).scale = (1, 1, .58)
    for j in range(-2, 3): yaprak((j*.32, -1.12, .5-.06*abs(j)), (j*.12, -1, 0), (j*.2, 0, 1), .66-.06*abs(j), .2, al if j % 2 == 0 else ob, .4, .05, .9, .5, .06, .3)
    bitir((.02, .22, 0), 1.0, (0, .06, 0))
def k_miknatis(f):
    m = M(); w = np.linspace(pi, 2*pi, 26); d, i_ = 1.35, .62; p = [(-d, .55)]+[(d*math.cos(a), d*math.sin(a)-.25) for a in w]+[(d, .55), (i_, .55)]+[(i_*math.cos(a), i_*math.sin(a)-.25) for a in w[::-1]]+[(-i_, .55)]; plaka(p, -.32, .64, m['kz'], .1)
    tel([((d+i_)/2*math.cos(a), (d+i_)/2*math.sin(a)-.25, .36) for a in w], .07, m['al'])
    for i in (-1, 1): x = i*(d+i_)/2; plaka([(x-.4, .5), (x+.4, .5), (x+.4, 1.15), (x-.4, 1.15)], -.36, .72, m['cel'], .08); plaka([(x-.45, .42), (x+.45, .42), (x+.45, .62), (x-.45, .62)], -.4, .8, m['al'], .05)
    mv = nur('mv', 0x40C8FF); q = np.random.default_rng(1)
    for s in range(2): X = np.linspace(-.85, .85, 9); tel(np.c_[X, 1.38+.3*s*np.cos(X*1.6)+q.uniform(-.13, .13, 9), X*0+.1+.15*s], .05-.012*s, mv, 8, 80, duz=True)
    for x, y, a in ((0, .55, .3), (-.2, .0, -.4), (.2, 1.0, .8)): o = torna([(0, -.05), (.24, -.05), (.27, 0), (.24, .05), (0, .05)], m['al'], 32, kose=.015); o.rotation_euler = (pi/2-.5, a, 0); o.location = (x, y, .2)
    kure((0, -1.28, .36), .17, cam('t', 0xFFA020, .4), (1, 1, .7)); halka((0, -1.28, .36), .18, .055, m['al']); bitir((.05, .3, .32), 1.02, (.05, .12, 0))
def k_ceviklik(f):
    m = M(); de = temiz(mat('de', 'nokta', puruz=.4, kat=.5, kabart=('gurultu', 12, .5)), .3); K = 0x7A3018
    g = Govde().boru((-.15, 1.2, 0), (-.2, -.5, 0), .44, .33, K, .1).boru((-.25, -.75, 0), (.6, -.95, 0), .38, .3, K, .2).elips((1.0, -1.05, 0), (.45, .24, .34), K, .15).elips((-.4, -.95, 0), (.34, .3, .33), K, .15).oy((-.15, 1.45, 0), (.36, .4, .36), .05); g.kur('g', de, ((-1, -1.5, -.7), (1.7, 1.6, .7)), 120)
    plaka([(-.85, -1.1), (-.8, -1.38), (.2, -1.4), (1.45, -1.42), (1.62, -1.25), (1.4, -1.12), (.3, -1.18)], -.42, .84, m['al'], .06)
    yaprak((.02, -.5, .3), (.06, 1, .02), (.5, 0, 1), 1.75, .36, m['al'], .6, .02, .8, .5, .06, .4); yaprak((-.12, -.62, .3), (1, -.3, 0), (.1, .5, 1), 1.75, .27, m['al'], .6, .12, .8, .4, .06, .4); yaprak((.25, -1.02, .32), (1, -.06, 0), (0, .3, 1), 1.3, .13, m['ob'], .5, .1, .8, .4, .05, .4); kure((.22, -.28, .4), .16, cam('t', 0x20B8FF, .4)); halka((.22, -.28, .4), .17, .05, m['al'], (0, .4, 0))
    for y, R, x in ((1.15, .47, -.15), (.55, .43, -.16), (.0, .39, -.18)): halka((x, y, 0), R, .07, m['alk'], (pi/2, 0, 0))
    ka = temiz(zirh('bey', 0xD8E8FF, .2, .3, 0xFFFFFF), .15)
    for kat, (n, L, w, mm) in enumerate(((6, 1.75, .19, ka), (5, 1.2, .17, m['al']), (4, .75, .15, ka))):
        for j in range(n): a = pi*.6+j*(.95/(n-1)); yaprak((-.35-.06*j, -.35-.05*j, .42+.09*kat+.012*j), (math.cos(a), math.sin(a), .12), (0, 0, 1), L*(1-.075*j), w, mm, .4, .08, 1.1, .5, .04, .4)
    kure((-.38, -.42, .62), .19, m['al']); bitir((.05, .1, .1), 1.0, (.02, .0, 0))
def k_alan(f):
    m = M(); al = m['al']; halka((0, 0, 0), 1.62, .13, al); halka((0, 0, 0), 1.36, .04, m['alk'])
    for j in range(24): d = yon(j*pi/12); silindir(d*1.36, d*(1.56), .035, .035, m['sar'] if j % 6 == 0 else al, 8, .005)
    for j in range(8): d = yon(j*pi/4); yaprak(d*1.62, d, (0, 0, 1), .38 if j % 2 == 0 else .24, .14, al, .5, 0, 1, .3, .06, .4)
    halka((0, 0, 0), 1.2, .075, m['cel'], (1.0, .35, 0)); halka((0, 0, 0), 1.16, .075, m['alk'], (-.95, .6, 0)); halka((0, 0, 0), 1.08, .06, al, (.2, 1.2, 0)); kure((0, 0, 0), .46, cam('g', 0x18A8FF, .4)); mv = nur('mv', 0x60D8FF)
    for a in (0, pi/2, pi, 1.5*pi): kristal(yon(a)*.42+A((0, 0, .1)), yon(a), .85, .1, mv, 4, (.2, .3), .9)
    for a in (pi/4, 3*pi/4, 5*pi/4, 7*pi/4): kristal(yon(a)*.4+A((0, 0, .1)), yon(a), .5, .08, al, 4, (.2, .3), .9)
    halka((0, 0, .1), .48, .05, al); lamba((0, 0, 1.4), 16, 0x40B0FF); bitir((-.2, .28, .1), .98)
def k_sure(f):
    m = M(); al = m['al']; ku = nur('kum', 0xFFB020); c = cam('cm', 0xE8F4FF, .02); c.node_tree.nodes['Principled BSDF'].inputs['Transmission Weight'].default_value = .93; c.node_tree.nodes['Principled BSDF'].inputs['IOR'].default_value = 1.08
    torna([(.82, 1.25), (.84, .8), (.6, .3), (.1, 0), (.6, -.3), (.84, -.8), (.82, -1.25)], c, yum=60); torna([(0, .72), (.7, .66), (.52, .28), (.05, 0), (0, 0)], ku, yum=30); torna([(0, -.45), (.3, -.65), (.72, -.98), (.72, -1.22), (0, -1.22)], ku, yum=30); silindir((0, .1, 0), (0, -.6, 0), .035, .035, ku, 10)
    for s in (-1, 1): torna([(0, s*1.22), (.98, s*1.22), (1.06, s*1.3), (.98, s*1.42), (1.12, s*1.48), (1.12, s*1.62), (.7, s*1.72), (0, s*1.76)], al, kose=.02); halka((0, s*1.36, 0), 1.0, .06, m['kz'], (pi/2, 0, 0)); kure((0, s*1.36, 1.02), .13, cam('t%d' % s, 0xFF4010, .4))
    halka((0, 0, 0), .16, .07, al, (pi/2, 0, 0))
    for w in range(4): a = w*pi/2+.62; x, z = .98*math.cos(a), .98*math.sin(a); torna([(.09, -1.25), (.07, -.9), (.12, -.75), (.07, -.6), (.06, -.15), (.13, 0), (.06, .15), (.07, .6), (.12, .75), (.07, .9), (.09, 1.25)], al if z > 0 else m['alk'], 16, 60, k=(x, 0, z))
    lamba((0, -.4, .0), 4, 0xFFA020); bitir((.22, 0, -.24), 1, (0, 0, 0))
def k_sans(f):
    m = M(); al = m['al']
    torna([(0, -1.35), (.6, -1.35), (.7, -1.28), (1.2, -1.2), (1.62, -.98), (1.66, -.92), (1.55, -.95), (1.1, -1.12), (0, -1.16)], al, yum=70); halka((0, -.95, 0), 1.62, .05, m['kz'], (pi/2, 0, 0))
    torna([(0, -1.1), (.42, -1.1), (.46, -1.0), (.62, -.85), (.86, -.45), (.96, .05), (1.02, .42), (.94, .42), (.86, 0), (.7, -.4), (0, -.6)], al, yum=80); torna([(0, .2), (.9, .2)], mat('kh', 0x5A2008, 0, .12, kat=1, isima=.2)); halka((0, .42, 0), .98, .055, m['alk'], (pi/2, 0, 0)); halka((0, -.12, 0), .955, .05, m['kz'], (pi/2, 0, 0)); halka((1.12, -.12, 0), .36, .09, al, (0, 0, 0), (1, 1.1, 1))
    for w in range(9): a = w*2*pi/9+.35; d = A((math.cos(a), 0, math.sin(a))); yaprak(d*.6+A((0, -.92, 0)), d*.42+A((0, 1, 0)), d, .72, .19, m['ob'] if w % 2 else m['kz'], .35, -.05, 1, .4, .05, .4)
    mo = alevmat('bu', 0xFFF4FF, 0xC890FF, 0x7838D8)
    for x, d in ((-.42, 1), (.42, -1)): tel([(x, .25, 0), (x+.2*d, .7, 0), (x-.16*d, 1.1, 0), (x*.7, 1.5, 0)], [.05, .13, .12, .01], mo, 12, 50)
    hilal(.52, .24, .1, m['sar'], 2.2, pi, k=(.02, 1.32, .15)); kristal((.0, 1.32-.24, .2), (0, 1, 0), .48, .07, m['sar'], 4, (.5, .5), 1); kristal((-.24, 1.32, .2), (1, 0, 0), .48, .07, m['sar'], 4, (.5, .5), 1); bitir((.42, 0, 0), .98, (-.03, -.12, 0))
def k_bilgelik(f):
    m = M(); al, ak, ob, ke = m['al'], m['alk'], m['ob'], m['kem']; g = Govde().elips((0, -.35, 0), (.82, 1.05, .55), 0, .2).elips((0, .7, .1), (.85, .62, .55), 0, .25); g.kur('g', ob, ((-1.2, -1.6, -.8), (1.2, 1.6, .9)), 100)
    for s in range(5):
        for j in range(-2, 3): yaprak((j*.29*(1-.07*s)+(.14 if s % 2 else 0)-.07, .1-.27*s, .6-.07*abs(j)-.03*s), (j*.16, -1, .05), (j*.35, .1, 1), .5, .19, (al, ke)[s % 2], .4, .1, 1, .4, .04, .4)
    for i in (-1, 1):
        for j in range(14): a = j*pi/7; yaprak((i*.43, .62, .55), (*yon(a)[:2], -.05), (0, 0, 1), .62, .14, ke if j % 2 else al, .3, .05, 1, .5, .035, .3)
        gozy((i*.42, .6, .8), (i*.1, 0, 1), .25, 0xFFA810, 0x5A4030, acik=1.9, alt=1.6, bebek='yuvarlak', egim=.12)
        yaprak((i*.02, .82, 1.0), (i*1, .72, -.12), (0, -.1, 1), 1.5, .16, ak, .5, .12, 1, .3, .07, .5); yaprak((i*.05, 1.0, .8), (i*.8, 1, -.05), (0, -.1, 1), 1.1, .16, ob, .5, .12, 1, .3, .07, .5)
        for j in range(5): yaprak((i*(.72+.03*j), .15-.1*j, .35-.07*j), (i*(.36-.13*j), -1, -.05), (i*.7, 0, 1), 1.5-.08*j, .25, (ob, ak)[j % 2], .4, .12, 1, .35, .05, .4)
        for j in range(3): boynuz([(i*(.2+.15*j), -1.35, .4), (i*(.2+.16*j), -1.5, .62), (i*(.2+.16*j), -1.72, .58)], .08, m['boynuz'], uc=(0xF0A830, 0x3A2010))
    boynuz([(0, .52, .8), (0, .4, 1.05), (0, .18, 1.05), (0, .04, .93)], .17, m['boynuz'], uc=(0xFFC040, 0x4A2810)); yaprak((0, 1.3, .65), (0, -1, .3), (0, .3, 1), .75, .13, al, .5, .1, 1, .35, .06, .5); bitir((0, .1, 0), .98, (0, -.02, 0))
def k_ozel(f):
    m = M(); al = m['al']; P = CubicSpline([0, .4, .75, 1], [(-1.15, -1.5, 0), (-.55, .1, .1), (.35, 1.05, .1), (1.3, 1.35, 0)]); tel([P(t) for t in np.linspace(0, 1, 9)], [.13, .11, .09, .06, .02], m['alk'], 14, 60); ye = temiz(zirh('ye', 0xB8C030, .8, .22, 0xFFFFC0), .12)
    for j in range(15):
        t = .22+.78*j/14; k = P(t); d = P(t, 1); d = d/np.linalg.norm(d); a = math.atan2(d[1], d[0]); L = 1.25*math.sin(min(t*1.25, 1)*pi*.62+.35)*(1.08-.45*t)
        for i in (-1, 1): yaprak(k+A((0, 0, .03*(j % 3))), (*yon(a+i*(1.0-.4*t))[:2], .18), (0, 0, 1), L, .125, al if (j+(i > 0)) % 2 else ye, .5, .22, 1, .4, .035, .5)
    h = cam('hu', 0xC84808, .45); c = A((.35, -.72, .35)); tel([P(.18), (-.35, -.35, .3), (.2, -.1, .35), c+A((0, .4, 0))], [.07, .06, .06, .05], m['alk'])
    for x, y, z in ((0, .28, .1), (-.34, .12, 0), (.34, .12, 0), (-.18, -.05, .3), (.2, -.08, .3), (-.42, -.3, .05), (.44, -.32, .05), (0, -.42, .35), (-.22, -.68, .1), (.24, -.7, .1), (0, -.98, .12)): p = c+A((x, y, z)); kure(p, .22, h, (.82, 1.25, .82), (0, 0, -x*.5)); torna([(0, .3), (.1, .27), (.13, .2), (.1, .19)], al, 12, k=p)
    bitir((0, 0, 0), .98, (-.02, 0, 0))
def damla(k, s, m): return torna([(0, 1.35*s), (.05*s, 1.15*s), (.28*s, .62*s), (.62*s, .0), (.72*s, -.38*s), (.55*s, -.82*s), (.25*s, -1.02*s), (0, -1.05*s)], m, yum=60, k=k)
def k_vampir(f):
    m = M(); al = m['al']; w = np.linspace(.12, pi-.12, 13)
    tel([(1.35*math.cos(a), .35+.95*math.sin(a), .1+.25*math.sin(a)) for a in w], [.2, .3, .34, .36, .34, .3, .2], al, 18, 80); tel([(1.2*math.cos(a), .28+.72*math.sin(a), .3+.25*math.sin(a)) for a in w], .15, m['kz'], 14, 80)
    for i in (-1, 1):
        boynuz([(i*.98, .62, .35), (i*1.08, -.1, .5), (i*.98, -.85, .45), (i*.72, -1.5, .3)], .32, m['dis'], uc=(0xF4DDB0, 0xFFFFFF)); halka((i*.99, .5, .36), .31, .09, al, (pi/2, 0, 0)); boynuz([(i*.55, .85, .5), (i*.55, .4, .55), (i*.5, .1, .5)], .19, m['dis'], uc=(0xF4DDB0, 0xFFFFFF)); boynuz([(i*.2, .95, .55), (i*.2, .6, .6), (i*.18, .38, .55)], .17, m['dis'], uc=(0xF4DDB0, 0xFFFFFF))
        boynuz([(i*1.15, .9, .1), (i*1.6, 1.15, .1), (i*1.65, 1.7, .1)], .2, m['boynuz'], uc=(0xD08028, 0xFFF0C0)); yaprak((i*.08, 1.25, .66), (i*1, .4, -.1), (0, .1, 1), .95, .15, m['ob'], .5, .1, 1, .3, .05, .4)
    damla((0, -.72, .45), .92, m['kan']); kure((-.24, -1.0, 1.0), .1, nur('pa', 0xFFC0B8), (.7, 1.5, .5), (0, 0, -.3)); kristal((0, .95, .62), (0, 1, .1), .95, .19, m['kan'], 4, (.5, .5), 1); lamba((0, -.6, 1.8), 14, 0xFF3020); bitir((-.02, .16, 0), .98, (0, .04, 0))
def k_diken(f):
    m = M(); al = m['al']; o = torna([(0, .5), (.5, .42), (1.0, .2), (1.28, 0), (1.28, -.1), (0, .1)], m['ob'], kose=.01); o.rotation_euler = (pi/2, 0, 0); halka((0, 0, .02), 1.28, .14, al); halka((0, 0, .32), .78, .07, al)
    P = [yon(j*pi/8)*1.32 for j in range(16)]; dm = mat('dk', 'nokta', metal=.6, puruz=.2, kat=1); diken(P, [yon(j*pi/8, .12) for j in range(16)], [.62 if j % 2 == 0 else .42 for j in range(16)], [.13]*16, dm, (0xC07828, 0xFFF8E0), 6)
    for j in range(8): a = j*pi/4+pi/8; yaprak(yon(a)*.72+A((0, 0, .34)), yon(a, -.35), yon(a, 2), .56, .17, m['kz'] if j % 2 else al, .4, .1, 1, .3, .05, .4); diken([yon(a+pi/8)*1.0+A((0, 0, .2))], [yon(a+pi/8, 1.4)], [.5], [.12], dm, (0xC07828, 0xFFF8E0), 6)
    kure((0, 0, .45), .4, al, (1, 1, .6)); diken([(0, 0, .6)]+[yon(j*pi/3)*.3+A((0, 0, .55)) for j in range(6)], [(0, 0, 1)]+[yon(j*pi/3, .9) for j in range(6)], [1.0]+[.55]*6, [.2]+[.11]*6, dm, (0xD88828, 0xFFFFF0), 6); halka((0, 0, .44), .45, .06, m['nar']); bitir((-.42, .4, 0), .98)
def k_ikizler(f):  # biri altın ve taş kakma gözlü, biri obsidyen ve yanan gözlü
    m = M(); oc = temiz(zirh('oc', 0x5A3C90, .5, .18, 0xF0DCFF, 0x40D0FF, 2.4, 1), .2); d = -math.radians(58)
    grup(lambda: grup(maske, oc, m['cel'], lambda i: yanan_goz((i*.25, -.74, 1.08), (i*.6, -1, .45), .13, 0x60D8FF, (1.15, .9), .4), don=(d, 0, 0), k=(0, -1.05, .2)), k=(.3, .72, -.35), don=(0, .3, -.3), s=1.9)
    grup(lambda: grup(maske, m['al'], m['kz'], lambda i: tas_goz((i*.24, -.73, 1.08), (i*.6, -1, .45), .105, 0x10B8D0, m['alk'], .15), don=(d, 0, 0), k=(0, -1.05, .2)), k=(-.2, .2, .5), don=(0, -.25, .24), s=1.95); bitir((0, 0, 0), .8, (-.05, 0, 0))
def k_simurg(f):
    m = M(); al = m['al']; P = CubicSpline([0, .35, .7, 1], [(-1.25, -1.75, 0), (-.7, -.5, .1), (.15, .55, .1), (1.0, 1.15, 0)]); tel([P(t) for t in np.linspace(0, 1, 9)], [.09, .09, .07, .04], al, 12, 60); tu = [temiz(zirh('t%d' % j, h, .7, .22, k), .12) for j, (h, k) in enumerate(((0xC01808, 0xFFA070), (0xF05808, 0xFFD090), (0xFFA818, 0xFFF8D0)))]
    for kat in range(2):
        for j in range(17):
            t = .2+.75*j/16; k = P(t); d = P(t, 1); a = math.atan2(d[1], d[0]); L = (1.25 if kat == 0 else .78)*(.45+.75*math.sin((j+1)/18*pi*.8+.15))
            for i in (-1, 1): yaprak(k+A((0, 0, -.06+.1*kat+.02*(j % 2))), (*yon(a+i*(.95-.35*t))[:2], .06), (0, 0, 1), L, .13, (m['ates'] if j % 4 == 1 and kat == 0 else tu[(j+(0 if i > 0 else 1)) % 2] if kat == 0 else tu[2] if j % 2 else tu[1]), .4, .1, 1, .5, .03, .4)
    e = P(.88)+A((.0, .0, .28)); kure(e, .52, tu[0], (1, 1, .3), (0, 0, .6)); halka(e, .5, .08, al); kure(e+A((0, 0, .1)), .36, cam('g', 0x10B0FF, .4), (1, 1, .5)); halka(e+A((0, 0, .15)), .3, .05, al); kristal(e+A((-.2, -.2, .32)), (1, 1, 0), .56, .1, m['sar'], 4, (.5, .5), 1)
    for a, L, w in ((.62, .9, .2), (1.15, .75, .16), (.1, .75, .16), (1.7, .6, .13), (-.45, .6, .13)): alev(P(.88)+yon(a)*.42-A((0, 0, .1)), a, L, w, m['ates'], .15)
    for j in range(3): alev(P(.12+.1*j), pi*.85-j*.1, .5, .1, m['ates'], .15); alev(P(.12+.1*j), -.35+j*.1, .5, .1, m['ates'], .15, ters=-1)
    lamba((.8, 1, 1.2), 14, 0xFF8020); bitir((0, 0, .12), .9, (-.05, -.08, 0))

# ---- C) evrimleşmiş silahlar: aynı silah + rengiyle yanan taçlı altın hâle ----
def evrim(ad, renk, koyu, n, tac):
    def yap(f):
        globals()[ad](f); [setattr(o, 'scale', (dict(gunes=.8, hilal=.84, serap=.86, testere=.8, zehir=.88).get(ad[3:], .94),)*3) for o in D.objects if o.name.startswith('dis_')]; al, alk, kz = D.materials['al'], D.materials['alk'], D.materials['kz']; y = alevmat('hale_ev', *(sum(int(((renk >> k) & 255)*.6+255*.4) << k for k in (0, 8, 16)), renk, koyu), 1.1); z = -1.0
        halka((0, 0, z), 1.42, .1, al); halka((0, 0, z-.05), 1.56, .05, y); halka((0, 0, z), 1.28, .035, alk); kure((0, 0, z-.25), 1.44, nur('zem_ev', sum(int(((koyu >> k) & 255)*.42+c*.3) << k for k, c in ((0, 70), (8, 14), (16, 36)))), (1, 1, .08))
        for j in range(n):
            a = pi/2+j*2*pi/n; b = a+pi/n; d = yon(a); e = yon(b)
            if tac == 'alev': alev(d*1.4+A((0, 0, z-.1)), a, .72, .16, y, .2); yaprak(e*1.4+A((0, 0, z)), e, (0, 0, 1), .5, .15, al, .5, .05, 1, .3, .06, .5)
            elif tac == 'kristal': kristal(d*1.35+A((0, 0, z)), d, .74, .15, y, 6, (.4, .6), .8); kristal(e*1.4+A((0, 0, z)), e, .42, .11, al, 4, (.4, .6), .8)
            elif tac == 'hilal': grup(hilal, .5, .24, .12, al if j % 2 else y, 2.1, a+pi, k=tuple(d*1.52+A((0, 0, z+.1))), s=.95)
            elif tac == 'dis': yaprak(d*1.4+A((0, 0, z)), yon(a+.6), (0, 0, 1), .72, .2, y if j % 2 else D.materials['cel'], .4, .05, 1, .3, .06, .4)
            else: yaprak(d*1.38+A((0, 0, z)), d, (0, 0, 1), .72, .19, al, .5, .05, 1, .3, .06, .5); yaprak(e*1.38+A((0, 0, z-.05)), e, (0, 0, 1), .6, .13, y, .4, .05, 1, .3, .05, .3)
            kure(e*1.42+A((0, 0, z+.1)), .06, y)
        bitir()
    return yap
for _a, *_p in (('gunes', 0xFFC020, 0xF04808, 10, 'alev'), ('sacma', 0xFFB860, 0xC05010, 12, 'tuy'), ('fuze', 0xFF7A20, 0xC81808, 12, 'tuy'), ('simsek', 0x50D8FF, 0x0860F0, 8, 'kristal'), ('alev', 0xFF6A10, 0xC01004, 14, 'alev'), ('hilal', 0xFFF0B0, 0xE08020, 12, 'tuy'), ('testere', 0xFFA030, 0xD04008, 16, 'dis'), ('cam', 0x60FFE8, 0x089898, 8, 'kristal'), ('ayaz', 0xA0E0FF, 0x2070F0, 12, 'kristal'), ('zehir', 0xB0FF30, 0x189010, 12, 'alev'), ('serap', 0xFF80D8, 0xA020D0, 9, 'kristal'), ('hortum', 0xFFD890, 0xC87020, 14, 'dis'), ('sahin', 0xFFA040, 0xD03010, 14, 'tuy'), ('mizrak', 0xC070FF, 0x4808B0, 10, 'kristal')): globals()[f'si_{_a}_2'] = evrim('si_'+_a, *_p)

_S = 'si_gunes si_sacma si_fuze si_simsek si_alev si_hilal si_testere si_cam si_ayaz si_zehir si_serap si_hortum si_sahin si_mizrak'.split(); _K = 'k_hasar k_atis k_kritik k_can k_zirh k_miknatis k_ceviklik k_alan k_sure k_sans k_bilgelik k_ozel k_vampir k_diken k_ikizler k_simurg'.split()
AYAR = {a: dict(genis=4.3, egim=EG, kare=1, px=200, ornek=128, ana=2.0) for a in _S+_K+[x+'_2' for x in _S]}
AYAR['si_zehir_2']['genis'] = 4.5
