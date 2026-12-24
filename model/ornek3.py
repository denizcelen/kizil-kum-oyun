import sys; sys.path.insert(0, '.'); from kit import *
import ornek2 as d2
O = '/opt/b3d/c/'; q = np.random.default_rng(8); PX = int(os.environ.get('PX', 420)); SN = int(os.environ.get('SN', 40)); A = np.array
P = 10.0; EG = 38
def donem(tohum, kac, oct=5, kes=1.6):  # y'de P dönemli gürültü
    w = np.random.default_rng(tohum); l = [(w.integers(-2*2**o, 2*2**o+1), w.uniform(-1, 1)*2**o*.7, w.uniform(0, 6.28), 1/kes**o) for o in range(oct) for _ in range(kac)]
    return lambda x, y: sum(a*np.sin(2*np.pi*(ky*y/P)+kx*x+f) for ky, kx, f, a in l)/math.sqrt(kac)
def zemin2():
    """Eğik bakışlı (izometrik RPG gibi), dikeyde kusursuz döşenen gece çölü: kanyon, kumul, piramit, harabe, meşaleler"""
    W = 5.6; H = P*math.cos(math.radians(EG)); s = sahne(1000, 1, EG, 48); s.render.resolution_y = round(1000*H/W); s.camera.data.ortho_scale = max(H, W); s.render.film_transparent = False; s.view_settings.exposure = 0
    for l in [o for o in D.objects if o.type == 'LIGHT']: D.objects.remove(l)
    def gun(yon, guc, renk, aci=.03): g = D.lights.new('g', 'SUN'); g.energy = guc; g.angle = aci; g.color = renk; o = D.objects.new('g', g); o.rotation_euler = Vector(yon).to_track_quat('-Z', 'Y').to_euler(); s.collection.objects.link(o)
    gun((1, -.7, -.62), 3.0, (.50, .62, 1)); gun((-1, .5, -.28), 1.5, (1, .36, .16)); s.world.node_tree.nodes['Background'].inputs[1].default_value = .10
    n1, n2, n3 = donem(3, 5, 5), donem(11, 6, 6, 1.5), donem(21, 4, 2); X, Y = np.meshgrid(np.linspace(-4, 4, 560), np.linspace(-11, 13, 1680), indexing='ij')
    def yuk(x, y):
        m = n1(x, y)+.25*n2(x, y); t = np.clip((m-.35)/.16, 0, 1); t = t*t*(3-2*t); u = np.clip((m-1.05)/.14, 0, 1); u = u*u*(3-2*u); k = np.sin(2*np.pi*4*y/P+1.7*np.sin(x*1.1+2*np.pi*y/P)+x*.8); kum = .13*np.abs(k)**.7*np.sign(k)
        return t*.62+u*.5+(1-t)*kum+.022*n2(x*2, y)*(t+.3), t
    Z, T = yuk(X, Y); renk = A(hx(0xB8743F))*(1-T[..., None])+A(hx(0x9A4A30))*T[..., None]; ser = (.8+.2*np.sin(Z*46+n3(X, Y)))[..., None]; renk = renk*np.where(T[..., None] > .02, ser, 1); i = np.arange(X.size).reshape(X.shape)
    def puslu(m, z0=-.2, z1=1.5, guc=.62, renk=0x241C52):
        n = m.node_tree; o = [x for x in n.nodes if x.type == 'OUTPUT_MATERIAL'][0]; b = o.inputs[0].links[0].from_socket; g = n.nodes.new('ShaderNodeNewGeometry'); s_ = n.nodes.new('ShaderNodeSeparateXYZ'); r = n.nodes.new('ShaderNodeMapRange'); r.inputs[1].default_value = z0; r.inputs[2].default_value = z1; r.inputs[3].default_value = guc; r.inputs[4].default_value = .0; e = n.nodes.new('ShaderNodeEmission'); e.inputs[0].default_value = (*hx(renk), 1); e.inputs[1].default_value = .8; x = n.nodes.new('ShaderNodeMixShader')
        n.links.new(g.outputs['Position'], s_.inputs[0]); n.links.new(s_.outputs[2], r.inputs[0]); n.links.new(r.outputs[0], x.inputs[0]); n.links.new(b, x.inputs[1]); n.links.new(e.outputs[0], x.inputs[2]); n.links.new(x.outputs[0], o.inputs[0]); return m
    def duz(m): # döşeme bozulmasın: malzeme lekesi kapalı
        for n in m.node_tree.nodes:
            if n.type == 'MIX' and n.blend_type == 'MULTIPLY' and n.inputs[0].default_value < 1: n.inputs[0].default_value = 0
        return m
    ag('yer', np.c_[X.ravel(), Y.ravel(), Z.ravel()], np.stack([i[:-1, :-1], i[1:, :-1], i[1:, 1:], i[:-1, 1:]], -1).reshape(-1, 4), puslu(duz(mat('yer', 'nokta', puruz=.85))), renk=renk.reshape(-1, 3))
    tas = puslu(duz(mat('tas', 0xC08A58, puruz=.8))); alt = mat('alt', 0xE0A030, 1, .3); mesale = nur('mes', 0xFF7A18, 1.25); w = np.random.default_rng(5)
    def h0(x, y): return float(yuk(A([[x]]), A([[y]]))[0][0, 0])
    def isik(x, y, z, g=9, r=(1, .42, .1)): l = D.lights.new('m', 'POINT'); l.energy = g; l.color = r; l.shadow_soft_size = .04; o = D.objects.new('m', l); o.location = (x, y, z); s.collection.objects.link(o)
    def kutu(x, y, z, a, b, h, m, don=0): bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, z+h/2), rotation=(0, 0, don)); o = bpy.context.object; o.scale = (a, b, h); o.data.materials.append(m)
    for dy in (-P, 0, P):
        for x, y, r in ((-1.45, 2.3, 1.05), (-.35, 3.5, .62), (1.75, -2.9, .95)):
            for k in range(9): f = 1-k/9.5; kutu(x, y+dy, -.05+k*r*.105, r*1.6*f, r*1.6*f, r*.115, tas, .5)
            bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=r*.17, depth=r*.2, location=(x, y+dy, -.05+9.7*r*.105), rotation=(0, 0, .5+math.pi/4)); bpy.context.object.data.materials.append(alt)
        w = np.random.default_rng(5)
        for x, y, n in ((.9, .6, 26), (-1.6, -3.4, 22)):
            for _ in range(n): a, b = x+w.normal(0, .55), y+w.normal(0, .5); kutu(a, b+dy, h0(a, b)-.12, w.uniform(.12, .34), w.uniform(.12, .3), w.uniform(.2, .55), tas, w.integers(0, 2)*.78+.2)
            for _ in range(6): a, b = x+w.normal(0, .5), y+w.normal(0, .45); z = h0(a, b)+.32; kure((a, b+dy, z), .022, mesale); isik(a, b+dy, z+.1, 5)
        for x, y in ((2.1, 3.6), (-2.2, .2)): z = h0(x, y); silindir((x, y+dy, z-.1), (x, y+dy, z+1.0), .1, .06, tas, 4, .005); silindir((x, y+dy, z+1), (x, y+dy, z+1.12), .07, .005, alt, 4, 0); isik(x+.18, y+dy-.18, z+.15, 6)
    bas(O+'zemin2.png')

def hacim(ad, tohum, yas, duman=0):
    """Hacimsel patlama karesi. yas 0..1; duman: 1 ise yalnız duman topağı"""
    s = sahne(288, 2.5, 25, 40); s.cycles.use_denoising = True; s.cycles.volume_step_rate = 2; s.cycles.max_bounces = 3; s.cycles.volume_bounces = 1; dramatik(); s.view_settings.view_transform = 'Standard'; s.view_settings.exposure = 0
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.22, segments=32, ring_count=16); o = bpy.context.object; m = D.materials.new('v'); m.use_nodes = True; o.data.materials.append(m); n = m.node_tree; N = n.nodes; L = n.links.new; N.clear(); out = N.new('ShaderNodeOutputMaterial'); v = N.new('ShaderNodeVolumePrincipled'); L(v.outputs[0], out.inputs['Volume'])
    t = N.new('ShaderNodeTexCoord'); a = N.new('ShaderNodeTexNoise'); a.noise_dimensions = '4D'; a.inputs['Scale'].default_value = 1.9; a.inputs['Detail'].default_value = 7; a.inputs['Roughness'].default_value = .62; a.inputs['Distortion'].default_value = .5; a.inputs['W'].default_value = tohum*3.1+yas*.5; L(t.outputs['Object'], a.inputs['Vector'])
    def M(op, x, y=None, c=None):
        z = N.new('ShaderNodeMath'); z.operation = op
        for i, k in enumerate((x, y, c)):
            if k is None: continue
            if isinstance(k, (int, float)): z.inputs[i].default_value = k
            else: L(k, z.inputs[i])
        return z.outputs[0]
    u = N.new('ShaderNodeVectorMath'); u.operation = 'LENGTH'; L(t.outputs['Object'], u.inputs[0]); r = u.outputs['Value']; R = .5+.42*yas**.5
    d = M('SUBTRACT', M('MULTIPLY', a.outputs[0], 2.1), M('ADD', M('DIVIDE', r, R), .12+.32*yas)); d = M('MAXIMUM', d, 0)
    L(M('MULTIPLY', M('POWER', d, .8), 9 if duman else 16-7*yas), v.inputs['Density']); g = .55 if duman else .12+.12*yas; v.inputs['Color'].default_value = (g, g*.9, g*.86, 1); v.inputs['Anisotropy'].default_value = .2
    if not duman:
        ic = M('SUBTRACT', M('MULTIPLY', d, 1.9), .16+.62*yas); c = N.new('ShaderNodeValToRGB'); e = c.color_ramp.elements; e[0].position = 0; e[0].color = (0, 0, 0, 1); e[1].position = 1; e[1].color = (1, .78, .34, 1)
        for p, k in ((.12, (.32, .02, .0, 1)), (.34, (1, .13, .008, 1)), (.62, (1, .38, .04, 1))): x = e.new(p); x.color = k
        L(ic, c.inputs[0]); L(c.outputs[0], v.inputs['Emission Color']); L(M('MULTIPLY', M('MAXIMUM', ic, 0), 26*(1-yas*.55)), v.inputs['Emission Strength'])
    bas(O+ad+'.png')
def pat(): hacim('pat1', 1, .12); hacim('pat2', 2, .45)
def pat3(): hacim('pat3', 5, .8); hacim('dum1', 7, .5, 1); hacim('dum2', 9, .7, 1)

def ucan():  # kanatlı çakal: toplu gövde, büyük maske, obsidyen kanat
    sahne(PX, 4.7, 40, SN, kaydir=(0, .35)); dramatik(ana=2.0); m = d2.ortak(); K = 0x3A2A30; g = Govde(); mv = nur('kr', 0xFF7A10, 1.25); bz = zirh('bz', 0xD08A38, 1, .26, 0xFFF0C0); ob = zirh('ob2', 0x3A3048, .5, .22, 0xD8C8E8, 0xFF5208, 2.6, 1)
    g.elips((0, .35, .2), (.46, .75, .42), K, .2).elips((0, 1.0, .1), (.3, .45, .28), K, .2).boru((0, -.1, .5), (0, -.5, .8), .33, .24, K, .16)
    for i in (-1, 1): g.boru((i*.32, .1, .0), (i*.42, -.45, -.3), .17, .1, K, .1).elips((i*.42, -.62, -.34), (.13, .18, .1), 0x1C161E, .06).boru((i*.22, 1.1, 0), (i*.3, 1.65, -.2), .15, .07, K, .1)
    g.kur('g', mat('deri', 'nokta', puruz=.5, kat=.2, kabart=('gurultu', 18, .6)), ((-1, -1.2, -.8), (1, 2.1, 1.5)), 130)
    S = 1.22; k = lambda x, y, z: (x*S, (y+.3)*S-.3, z*S-.2); YY = lambda *a, **b: yaprak(k(*a[0]), a[1], a[2], a[3]*S, a[4]*S, *a[5:], **b)
    YY((0, -.35, 1.2), (0, -1, -.42), (0, -.3, 1), 1.15, .32, ob, .55, .05, .8, .3, .05, .35); YY((0, -.3, 1.27), (0, -1, -.4), (0, -.3, 1), .95, .11, bz, .5, .02, 1, .3, .05, .5)
    for i in (-1, 1):
        YY((i*.1, -.42, 1.02), (i*.18, -1, -.42), (i*1, -.2, .35), .88, .24, ob, .4, .02, .9, .3, .045, .1); YY((i*.17, -.38, 1.24), (i*.55, .5, 1), (i*.3, -1, .3), .98, .23, ob, -.5, -.1, .9, .3, .05, 0); YY((i*.18, -.42, 1.26), (i*.55, .5, 1), (i*.3, -1, .3), .8, .12, bz, -.4, -.1, .9, .3, .03, 0); YY((i*.07, -.62, 1.2), (i*1, .35, .22), (0, -.7, 1), .42, .08, bz, .5, -.1, 1, .3, .04, .2); goz(k(i*.235, -.72, 1.09), (i*.6, -1, .45), .1)
        # kanat: üç kat tüy + altın kol
        for kat, (n, L0, w, mm) in enumerate(((9, 1.75, .17, ob), (8, 1.15, .16, m['obsd']), (7, .68, .14, bz))):
            for j in range(n): t = j/(n-1); a = -1.15+1.75*t; X = i*(.38+.72*min(t*1.5, 1)); Y0 = .15+.42*min(t*1.5, 1)+.05*kat; yaprak((X, Y0, .42+.07*kat+.25*t), (i*math.cos(a), math.sin(a), .22+.12*t), (0, -.2, 1), L0*(.72+.38*t), w, mm, .25, .1, 1.2, .5, .03, .35)
        for j in range(8): t = j/7; a = -1.05+1.6*t; X = i*(.38+.72*min(t*1.5, 1)); d = A((i*math.cos(a), math.sin(a), .22+.12*t)); yaprak(A((X, .17+.42*min(t*1.5, 1), .5+.25*t))+d*L0*1.2*(.72+.3*t), d, (0, -.2, 1), .55, .03, mv, .2, .05, 1, .4, .02, 0)
        boynuz([(i*.3, .05, .45), (i*.75, .38, .75), (i*1.15, .6, .85), (i*1.35, .95, .95)], .13, bz, halka=9, uc=(0xD08A38, 0xFFF0C0))
        for j in range(3): boynuz([(i*(.35+.07*j), -.72, -.34), (i*(.34+.08*j), -.92, -.42)], .035, m['dis'])
    for j in range(6): yaprak((0, .0+j*.24, .72-.07*j), (0, .8, .75), (0, -1, .8), .42, .13, ob if j % 2 else bz, .4, -.15, .8, .3, .04, .4)
    bas(O+'ucan.png')
def _parlak(ad, *a):
    e = d2.dramatik; d2.dramatik = lambda *b: dramatik(*b[:2], ana=2.1); getattr(d2, ad)(); d2.dramatik = e
def kirpi(): _parlak('kirpi')
def kobra(): _parlak('kobra')
def gemi(): _parlak('gemi')
def parca(): # enkaz: obsidyen kıymığı, kemik, altın
    for ad, mm in (('p1', lambda: zirh('o', 0x3A3048, .5, .2, 0xE0D0F0, 0xFF5208, 1.2)), ('p2', lambda: zirh('k', 0xE0CDA6, 0, .5, 0xFFFFFF)), ('p3', lambda: zirh('a', 0xE8A83A, 1, .2, 0xFFF4D0))):
        sahne(128, 2.4, 30, 24); dramatik(ana=2); x = mm(); yaprak((0, -.9, 0), (.3, 1, .3), (.4, -.3, 1), 1.9, .42, x, .6, .3, .7, .25, .16, .5, tirtik=4); bas(O+ad+'.png')
if __name__ == '__main__': globals()[sys.argv[1]]()
