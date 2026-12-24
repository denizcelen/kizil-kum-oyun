"""Kızıl Kum model takımı: 3D modeller burada kurulur, Cycles ile saydam PNG'ye basılır.
Eksenler: x sağ, y ekranın üstü (uzak), z yukarı. Düşman -y'ye, gemi +y'ye bakar."""
import bpy, math, numpy as np, sys, os
from mathutils import Vector
from skimage.measure import marching_cubes
D = bpy.data
def hx(h): return tuple(((c/255+0.055)/1.055)**2.4 if c/255 > 0.04045 else c/255/12.92 for c in ((h>>16)&255, (h>>8)&255, h&255))

def sahne(px=512, genis=4.0, egim=36, ornek=96, zemin=False, kaydir=(0, 0)):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene; s.render.engine = 'CYCLES'; s.cycles.samples = ornek; s.cycles.use_denoising = True; s.cycles.max_bounces = 6
    s.render.resolution_x = s.render.resolution_y = px; s.render.film_transparent = True; s.render.image_settings.color_mode = 'RGBA'
    s.view_settings.view_transform = 'Khronos PBR Neutral'; s.view_settings.exposure = 0.1
    c = D.objects.new('kam', D.cameras.new('kam')); s.collection.objects.link(c); s.camera = c; c.data.type = 'ORTHO'; c.data.ortho_scale = genis
    e = math.radians(egim); c.location = (kaydir[0], -30*math.sin(e)+kaydir[1], 30*math.cos(e)); c.rotation_euler = (e, 0, 0)
    w = D.worlds.new('w'); s.world = w; w.use_nodes = True; n = w.node_tree; n.nodes.clear()
    o = n.nodes.new('ShaderNodeOutputWorld'); b = n.nodes.new('ShaderNodeBackground'); r = n.nodes.new('ShaderNodeValToRGB'); g = n.nodes.new('ShaderNodeSeparateXYZ'); t = n.nodes.new('ShaderNodeTexCoord'); m = n.nodes.new('ShaderNodeMapRange'); m.inputs[1].default_value = -1
    n.links.new(t.outputs['Generated'], g.inputs[0]); n.links.new(g.outputs[2], m.inputs[0]); n.links.new(m.outputs[0], r.inputs[0]); n.links.new(r.outputs[0], b.inputs[0]); n.links.new(b.outputs[0], o.inputs[0]); b.inputs[1].default_value = 0.75
    el = r.color_ramp.elements; el[0].color = (*hx(0x5A3018), 1); el[1].color = (*hx(0x3C78C8), 1)
    for p, h in ((0.46, 0xB06A34), (0.52, 0xFFD9A0), (0.62, 0x8FB4DC)): x = el.new(p); x.color = (*hx(h), 1)
    def isik(ad, k, guc, boy, renk):
        l = D.lights.new(ad, 'AREA'); l.energy = guc; l.size = boy; l.color = renk; q = D.objects.new(ad, l); q.location = k; q.rotation_euler = (Vector((0, 0, 0))-Vector(k)).to_track_quat('-Z', 'Y').to_euler(); s.collection.objects.link(q)
    isik('ana', (-7, -2, 9), 1500, 2.5, (1, 0.86, 0.66)); isik('arka', (4, 9, 5), 1300, 2.5, (1, 0.62, 0.32)); isik('dolgu', (8, -6, 4), 260, 6, (0.45, 0.7, 1))
    return s

def mat(ad, renk=0x888888, metal=0, puruz=0.5, isima=0, kat=0, ic=0, tepe=None, kabart=None, asinma=None, kosesi=0):
    """renk: hex ya da 'nokta' (köşe rengi). kabart: (tür, ölçek, güç). asinma: kenarlarda çıkan renk"""
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; p = n.nodes['Principled BSDF']; L = n.links.new
    def I(a): return p.inputs[a]
    I('Metallic').default_value = metal; I('Roughness').default_value = puruz; I('Coat Weight').default_value = kat; I('Coat Roughness').default_value = 0.08; I('Subsurface Weight').default_value = ic; I('Subsurface Radius').default_value = (0.12, 0.05, 0.03)
    if renk == 'nokta': a = n.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'renk'; son = a.outputs[0]
    else: a = n.nodes.new('ShaderNodeRGB'); a.outputs[0].default_value = (*hx(renk), 1); son = a.outputs[0]
    t = n.nodes.new('ShaderNodeTexCoord'); g = n.nodes.new('ShaderNodeTexNoise'); g.inputs['Scale'].default_value = 5; g.inputs['Detail'].default_value = 8; L(t.outputs['Object'], g.inputs[0])
    x = n.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 0.55; r = n.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position = 0.3; r.color_ramp.elements[0].color = (0.45, 0.4, 0.38, 1); r.color_ramp.elements[1].position = 0.6
    L(g.outputs[0], r.inputs[0]); L(son, x.inputs[6]); L(r.outputs[0], x.inputs[7]); son = x.outputs[2]
    if asinma is not None:
        e = n.nodes.new('ShaderNodeNewGeometry'); q = n.nodes.new('ShaderNodeValToRGB'); q.color_ramp.elements[0].position = 0.52; q.color_ramp.elements[1].position = 0.6; L(e.outputs['Pointiness'], q.inputs[0]); y = n.nodes.new('ShaderNodeMix'); y.data_type = 'RGBA'; y.inputs[7].default_value = (*hx(asinma), 1); L(q.outputs[0], y.inputs[0]); L(son, y.inputs[6]); son = y.outputs[2]
    L(son, I('Base Color'))
    if isima: I('Emission Strength').default_value = isima; L(a.outputs[0], I('Emission Color'))
    if kabart:
        tur, o, guc = kabart; b = n.nodes.new('ShaderNodeBump'); b.inputs['Strength'].default_value = guc; b.inputs['Distance'].default_value = 0.05
        if tur == 'pul': v = n.nodes.new('ShaderNodeTexVoronoi'); v.inputs['Scale'].default_value = o; L(t.outputs['Object'], v.inputs['Vector']); b.invert = True; L(v.outputs['Distance'], b.inputs['Height'])
        elif tur == 'panel': v = n.nodes.new('ShaderNodeTexBrick'); v.inputs['Scale'].default_value = o; v.inputs['Mortar Size'].default_value = 0.012; v.inputs['Mortar Smooth'].default_value = 0.2; v.inputs['Color1'].default_value = v.inputs['Color2'].default_value = (1, 1, 1, 1); v.inputs['Mortar'].default_value = (0, 0, 0, 1); L(t.outputs['Object'], v.inputs['Vector']); L(v.outputs['Color'], b.inputs['Height'])
        else: v = n.nodes.new('ShaderNodeTexNoise'); v.inputs['Scale'].default_value = o; v.inputs['Detail'].default_value = 10; L(t.outputs['Object'], v.inputs['Vector']); L(v.outputs[0], b.inputs['Height'])
        L(b.outputs[0], I('Normal'))
    return m
def cam(ad, renk, isima=0.6):
    m = mat(ad, renk, puruz=0.03, kat=1, isima=isima); p = m.node_tree.nodes['Principled BSDF']; p.inputs['Transmission Weight'].default_value = 0.35; p.inputs['IOR'].default_value = 1.7; return m
def nur(ad, renk, guc=12):
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; n.nodes.clear(); e = n.nodes.new('ShaderNodeEmission'); e.inputs[0].default_value = (*hx(renk), 1); e.inputs[1].default_value = min(guc, 1.25); o = n.nodes.new('ShaderNodeOutputMaterial'); n.links.new(e.outputs[0], o.inputs[0]); return m

def ag(ad, v, f, m, yumusak=True, renk=None, kose=0, bol=0):
    me = D.meshes.new(ad); me.from_pydata([tuple(x) for x in v], [], [tuple(int(i) for i in x) for x in f]); me.validate(); me.update()
    if renk is not None: a = me.color_attributes.new('renk', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.c_[renk, np.ones(len(renk))].astype('f').ravel())
    if yumusak: me.polygons.foreach_set('use_smooth', [True]*len(me.polygons))
    o = D.objects.new(ad, me); bpy.context.scene.collection.objects.link(o); me.materials.append(m)
    if kose: b = o.modifiers.new('b', 'BEVEL'); b.width = kose; b.segments = 3; b.limit_method = 'ANGLE'; b.angle_limit = 0.6; b.harden_normals = True
    if bol: b = o.modifiers.new('s', 'SUBSURF'); b.levels = b.render_levels = bol
    return o

# ---- organik gövde: yumuşak birleşen parçalar ----
class Govde:
    def __init__(s): s.p = []
    def elips(s, k, r, renk, y=0.15, don=None):
        k, r = np.array(k, float), np.array(r, float); M = np.eye(3) if don is None else np.array(__import__('mathutils').Euler(don).to_matrix()).T
        def f(P): q = (P-k)@M.T; a = np.linalg.norm(q/r, axis=-1); b = np.linalg.norm(q/(r*r), axis=-1); return a*(a-1)/np.maximum(b, 1e-9)
        s.p.append((f, np.array(hx(renk)), y)); return s
    def boru(s, a, b, r1, r2, renk, y=0.12):
        a, b = np.array(a, float), np.array(b, float); ba = b-a; d = max(ba@ba, 1e-9)
        def f(P): h = np.clip((P-a)@ba/d, 0, 1); return np.linalg.norm(P-a-h[..., None]*ba, axis=-1)-(r1+(r2-r1)*h)
        s.p.append((f, np.array(hx(renk)), y)); return s
    def yol(s, n, r, renk, y=0.12, renk2=None):
        for i in range(len(n)-1): s.boru(n[i], n[i+1], r[i], r[i+1], renk2 if renk2 and i % 2 else renk, y)
        return s
    def oy(s, k, r, y=0.05): # içeri oyuk
        k = np.array(k, float); r = np.array(r, float)
        def f(P): q = P-k; a = np.linalg.norm(q/r, axis=-1); b = np.linalg.norm(q/(r*r), axis=-1); return a*(a-1)/np.maximum(b, 1e-9)
        s.p.append((f, None, y)); return s
    def olc(s, P):
        d = np.full(P.shape[:-1], 9.0); c = np.zeros(P.shape, 'f')
        for f, r, k in s.p:
            e = f(P)
            if r is None: h = np.clip(0.5-0.5*(d+e)/k, 0, 1); d = d*(1-h)-e*h+k*h*(1-h); continue
            h = np.clip(0.5+0.5*(d-e)/k, 0, 1); d = d*(1-h)+e*h-k*h*(1-h); c = c*(1-h[..., None])+r*h[..., None]
        return d, c
    def kur(s, ad, m, sinir=(-2, 2), n=150, sus=None):
        lo, hi = (np.array([x]*3 if np.isscalar(x) else x, float) for x in sinir); ad_ = (hi-lo).max()/n; ks = [np.arange(l, h, ad_) for l, h in zip(lo, hi)]
        d = np.stack([s.olc(np.stack(np.meshgrid([x], ks[1], ks[2], indexing='ij'), -1).astype('f'))[0][0] for x in ks[0]])
        v, t, nn, _ = marching_cubes(d, 0, spacing=(ad_,)*3); v += lo; _, c = s.olc(v[None]); c = c[0]
        if sus: c = sus(v, nn, c)
        s.v, s.n = v, -nn if (nn*(v-v.mean(0))).sum() < 0 else nn; s.o = ag(ad, v, t[:, ::-1] if (nn*(v-v.mean(0))).sum() < 0 else t, m, renk=c); s.renkler = c; return s

def kil(g, m, adet, boy, kalin=0.006, sec=None, yat=(0, 0.6, -0.3), tohum=1, sert=0.55):
    """Yüzeyden tüy/kıl"""
    q = np.random.default_rng(tohum); i = q.choice(len(g.v), adet*3); i = i[sec(g.v[i], g.n[i])][:adet] if sec else i[:adet]
    p, n, k = g.v[i], g.n[i], 5; L = boy*q.uniform(0.6, 1.15, len(i)); Y = np.array(yat)+q.normal(0, 0.16, (len(i), 3)); Y -= (Y*n).sum(1, keepdims=True)*n
    P = np.stack([p+n*(L*sert*(t-0.35*t*t))[:, None]+Y*(L*t*t if np.isscalar(t) else 0)[:, None] for t in np.linspace(0, 1, k)], 1)
    c = D.hair_curves.new('kil'); c.add_curves([k]*len(i)); c.position_data.foreach_set('vector', P.astype('f').ravel()); r = np.tile(np.linspace(1, 0.12, k)*kalin, len(i)); c.attributes.new('radius', 'FLOAT', 'POINT') if 'radius' not in c.attributes else 0; c.attributes['radius'].data.foreach_set('value', r.astype('f'))
    a = c.attributes.new('renk', 'FLOAT_COLOR', 'POINT'); f = q.uniform(0.75, 1.25, (len(i), 1)); R = np.repeat(np.c_[np.clip(g.renkler[i]*f, 0, 1), np.ones(len(i))], k, 0); a.data.foreach_set('color', R.astype('f').ravel()); c.materials.append(m); o = D.objects.new('kil', c); bpy.context.scene.collection.objects.link(o); return o
def kilmat():
    m = D.materials.new('kil'); m.use_nodes = True; n = m.node_tree; p = n.nodes['Principled BSDF']; a = n.nodes.new('ShaderNodeAttribute'); a.attribute_name = 'renk'; n.links.new(a.outputs[0], p.inputs['Base Color']); p.inputs['Roughness'].default_value = 0.55; p.inputs['Sheen Weight'].default_value = 0.3; return m
def diken(yer, yon, boy, r, m, uc=None, kenar=7):
    v, f, c = [], [], []
    for p, n, L, R in zip(yer, yon, boy, r):
        n = np.array(n)/np.linalg.norm(n); a = np.cross(n, (0.3, 0.2, 0.9)); a /= np.linalg.norm(a); b = np.cross(n, a); s = len(v)
        for t, q in ((-0.08, 0.8), (0.12, 1), (0.6, 0.62), (0.9, 0.22)):
            for i in range(kenar): w = i/kenar*2*math.pi; v.append(np.array(p)+n*L*t+(a*math.cos(w)+b*math.sin(w))*R*q); c.append(t)
        v.append(np.array(p)+n*L); c.append(1); 
        for j in range(3):
            for i in range(kenar): k = (i+1) % kenar; f.append((s+j*kenar+i, s+j*kenar+k, s+(j+1)*kenar+k, s+(j+1)*kenar+i))
        for i in range(kenar): f.append((s+3*kenar+i, s+3*kenar+(i+1) % kenar, s+4*kenar))
    a, b = np.array(hx(uc[0])), np.array(hx(uc[1])); c = np.clip(np.array(c), 0, 1)[:, None]; return ag('diken', v, f, m, renk=a*(1-c)+b*c)
def kure(k, r, m, olc=(1, 1, 1), don=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=24, radius=r, location=k, rotation=don); o = bpy.context.object; o.scale = olc; o.data.materials.append(m); bpy.ops.object.shade_smooth(); return o
def silindir(a, b, r1, r2, m, kenar=32, kose=0.02):
    a, b = Vector(a), Vector(b); bpy.ops.mesh.primitive_cone_add(vertices=kenar, radius1=r1, radius2=r2, depth=(b-a).length, location=(a+b)/2); o = bpy.context.object; o.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler(); o.data.materials.append(m)
    q = o.modifiers.new('b', 'BEVEL'); q.width = kose; q.segments = 3; q.limit_method = 'ANGLE'; bpy.ops.object.shade_smooth_by_angle(angle=0.6); return o
def levha(n, z0, kalin, m, kose=0.02, yuk=None, ayna=True):
    """Üstten çizilmiş çokgen levha; yuk(x,y) yükseklik ekler; ayna: x simetrisi"""
    for i in ((1, -1) if ayna else (1,)):
        p = [(x*i, y) for x, y in n]; p = p[::-1] if i < 0 else p; h = [(yuk(x, y) if yuk else 0)+z0 for x, y in p]; k = len(p)
        v = [(x, y, z) for (x, y), z in zip(p, h)]+[(x, y, z+kalin) for (x, y), z in zip(p, h)]; f = [tuple(range(k))[::-1], tuple(range(k, 2*k))]+[(j, (j+1) % k, (j+1) % k+k, j+k) for j in range(k)]
        ag('levha', v, f, m, yumusak=False, kose=kose)
def govdele(kesit, m, kenar=40, us=2.6, bol=1):
    """kesit: (y, z, en, boy) dizisi → uçak gövdesi"""
    v, f = [], []; K = len(kesit)
    for y, z, a, b in kesit:
        for i in range(kenar): w = i/kenar*2*math.pi; c, s = math.cos(w), math.sin(w); v.append((a*abs(c)**(2/us)*np.sign(c), y, z+b*abs(s)**(2/us)*np.sign(s)))
    for j in range(K-1):
        for i in range(kenar): k = (i+1) % kenar; f.append((j*kenar+i, j*kenar+k, (j+1)*kenar+k, (j+1)*kenar+i))
    f += [tuple(range(kenar))[::-1], tuple(range((K-1)*kenar, K*kenar))]; o = ag('govde', v, f, m, bol=bol); return o
def bas(yol): bpy.context.scene.render.filepath = os.path.abspath(yol); bpy.ops.render.render(write_still=True)

# ==== Kızıl Kum sanat dili: obsidyen + bronz zırh, kemik, kor çatlakları ====
def dramatik(kor=(1, .42, .12), soguk=(.35, .62, 1), ana=1.0):
    """Sert tek ana ışık, iki yandan kenar ışığı, az dolgu"""
    s = bpy.context.scene
    for l in [o for o in D.objects if o.type == 'LIGHT']: D.objects.remove(l)
    s.world.node_tree.nodes['Background'].inputs[1].default_value = .34; s.view_settings.exposure = .05
    def isik(k, guc, boy, renk):
        l = D.lights.new('i', 'AREA'); l.energy = guc; l.size = boy; l.color = renk; q = D.objects.new('i', l); q.location = k; q.rotation_euler = (-Vector(k)).to_track_quat('-Z', 'Y').to_euler(); s.collection.objects.link(q)
    isik((-5, -4, 9), 1500*ana, 1.6, (1, .84, .66)); isik((6, 7, 4), 2300, 1.6, kor); isik((-8, 5, 3), 1300, 1.8, soguk); isik((2, -9, 2), 130, 5, soguk)

def zirh(ad, renk, metal=.6, puruz=.32, kenar=0xD9B070, catlak=None, olcek=3.2, kat=.4):
    """Yıpranmış plaka: kenarları açılmış, çukurları kirli, istenirse kor çatlaklı"""
    m = mat(ad, renk, metal, puruz, kat=kat, asinma=kenar, kabart=('gurultu', 14, .55)); n = m.node_tree; p = n.nodes['Principled BSDF']; L = n.links.new
    ao = n.nodes.new('ShaderNodeAmbientOcclusion'); ao.inputs['Distance'].default_value = .35; g = n.nodes.new('ShaderNodeGamma'); g.inputs[1].default_value = 1.8; x = n.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1
    e = p.inputs['Base Color'].links[0].from_socket; L(ao.outputs['Color'], g.inputs[0]); L(e, x.inputs[6]); L(g.outputs[0], x.inputs[7]); L(x.outputs[2], p.inputs['Base Color'])
    if catlak:
        t = n.nodes.new('ShaderNodeTexCoord'); w = n.nodes.new('ShaderNodeTexNoise'); w.inputs['Scale'].default_value = 3; a = n.nodes.new('ShaderNodeMix'); a.data_type = 'VECTOR'; a.inputs[0].default_value = .18; v = n.nodes.new('ShaderNodeTexVoronoi'); v.feature = 'DISTANCE_TO_EDGE'; v.inputs['Scale'].default_value = olcek
        L(t.outputs['Object'], w.inputs[0]); L(t.outputs['Object'], a.inputs[4]); L(w.outputs[1], a.inputs[5]); L(a.outputs[1], v.inputs['Vector']); r = n.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].color = (1, 1, 1, 1); r.color_ramp.elements[1].color = (0, 0, 0, 1); r.color_ramp.elements[1].position = .045; L(v.outputs['Distance'], r.inputs[0])
        k = n.nodes.new('ShaderNodeTexNoise'); k.inputs['Scale'].default_value = 1.6; L(t.outputs['Object'], k.inputs[0]); q = n.nodes.new('ShaderNodeValToRGB'); q.color_ramp.elements[0].position = .46; q.color_ramp.elements[1].position = .6; L(k.outputs[0], q.inputs[0]); u = n.nodes.new('ShaderNodeMath'); u.operation = 'MULTIPLY'; L(r.outputs[0], u.inputs[0]); L(q.outputs[0], u.inputs[1]); f = n.nodes.new('ShaderNodeMath'); f.operation = 'MULTIPLY'; f.inputs[1].default_value = 1.7; L(u.outputs[0], f.inputs[0]); L(f.outputs[0], p.inputs['Emission Strength']); p.inputs['Emission Color'].default_value = (*hx(catlak), 1)
    return m

def yaprak(k, yon, ust, boy, en, m, kubbe=.35, kivrim=.25, sivri=1.0, omuz=.35, kalin=.035, sirt=.12, tirtik=0, nu=14, nv=18):
    """Kavisli, sivri uçlu zırh plakası. k: kök, yon: ucun yönü, ust: dış yüz. kubbe: enine kavis, kivrim: boyuna kavis, omuz: en geniş yer, tirtik: kenar dişi"""
    y = np.array(yon, float); y /= np.linalg.norm(y); z = np.array(ust, float); z -= (z@y)*y; z /= np.linalg.norm(z); x = np.cross(y, z); v = []
    for j in range(nv+1):
        t = j/nv; w = (t/omuz)**.55 if t < omuz else (1-((t-omuz)/(1-omuz))**(1.25*sivri))**.9; w = max(w*(.62+.38*min(1, t/omuz)) if t < omuz else w, .001)
        if t < omuz: w = .62+.38*math.sin(t/omuz*math.pi/2)
        if tirtik and t > omuz: w *= 1+.22*((t*tirtik) % 1-.5)
        for i in range(nu+1): u = i/nu*2-1; h = kubbe*en*(1-u*u)+sirt*en*max(0, 1-abs(u)*4)*(1-t*.6); v.append(np.array(k)+y*boy*t+x*en*w*u+z*(h*(.4+.6*w)-kivrim*boy*t*t))
    f = [(j*(nu+1)+i, j*(nu+1)+i+1, (j+1)*(nu+1)+i+1, (j+1)*(nu+1)+i) for j in range(nv) for i in range(nu)]; o = ag('yaprak', v, f, m); q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = kalin; q.offset = 0; b = o.modifiers.new('b', 'BEVEL'); b.width = kalin*.3; b.segments = 2; b.limit_method = 'ANGLE'; b.angle_limit = .9; return o
def boynuz(n, r, m, kenar=14, halka=0, uc=(0x2A1C16, 0xE8D3A2)):
    """Eğri boyunca sivrilen boynuz/diş/kuyruk"""
    n = np.array(n, float); t = np.linspace(0, 1, 40); s = np.linspace(0, 1, len(n)); from scipy.interpolate import CubicSpline; c = CubicSpline(s, n)(t) if len(n) > 2 else n[0]+(n[1]-n[0])*t[:, None]; d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; v, f, R = [], [], []; a = np.cross(d[0], (.31, .2, .93)); a /= np.linalg.norm(a)
    for j in range(40):
        a -= (a@d[j])*d[j]; a /= np.linalg.norm(a); b = np.cross(d[j], a); q = r*(1-t[j]**1.6)*(1+(.1*(math.sin(t[j]*halka*6.283)) if halka else 0))+.002
        for i in range(kenar): w = i/kenar*6.2832; v.append(c[j]+(a*math.cos(w)+b*math.sin(w))*q); R.append(t[j])
    f = [(j*kenar+i, j*kenar+(i+1) % kenar, (j+1)*kenar+(i+1) % kenar, (j+1)*kenar+i) for j in range(39) for i in range(kenar)]; R = np.array(R)[:, None]**.8; return ag('boynuz', v, f, m, renk=np.array(hx(uc[0]))*(1-R)+np.array(hx(uc[1]))*R)

def malzeme():
    """Ortak malzemeler; her karede yeniden çağrılır"""
    return dict(obs=zirh('obs', 0x3A3048, .5, .22, 0xD8C8E8, 0xFF4806, 2.6, 1), obsd=zirh('obsd', 0x2C2638, .4, .22, 0xB8A8C0, None, 3, .9), bronz=zirh('bronz', 0xC07C34, 1, .28, 0xFFE4A8), altin=zirh('altin', 0xE8A83A, 1, .21, 0xFFF4D0), celik=zirh('celik', 0x3A4654, .95, .26, 0xD8E4F0), kemik=zirh('kemik', 0xE0CDA6, 0, .5, 0xFFFFFF, None, 3, .25), kizil=zirh('kizil', 0x8E1810, .7, .24, 0xFFB27A, None, 3, .9), boynuz=mat('boynuz', 'nokta', puruz=.28, kat=.6, kabart=('gurultu', 22, .3)), dis=mat('dis', 'nokta', puruz=.22, kat=.8), kor=nur('kor', 0xFF4806), ten=mat('ten', 'nokta', puruz=.5, kat=.2, kabart=('gurultu', 18, .6)), pul=mat('pul', 'nokta', metal=.35, puruz=.27, kat=.7, kabart=('pul', 15, 1)))
def iris(renk, bebek='dikey', buyuk=1.0):
    ad = 'iris%x%s%.2f' % (renk, bebek, buyuk); m = D.materials.get(ad)
    if m: return m
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; N = n.nodes; L = n.links.new; p = N['Principled BSDF']; p.inputs['Roughness'].default_value = .04; p.inputs['Coat Weight'].default_value = 1; p.inputs['Coat Roughness'].default_value = .02
    t = N.new('ShaderNodeTexCoord'); x = N.new('ShaderNodeSeparateXYZ'); L(t.outputs['Object'], x.inputs[0])
    def M(op, a, b=None):
        z = N.new('ShaderNodeMath'); z.operation = op
        for i, k in enumerate((a, b)):
            if k is not None:
                if isinstance(k, (int, float)): z.inputs[i].default_value = k
                else: L(k, z.inputs[i])
        return z.outputs[0]
    def uz(kx, kz): return M('SQRT', M('ADD', M('POWER', M('ABSOLUTE', M('MULTIPLY', x.outputs[0], kx)), 2), M('POWER', M('ABSOLUTE', M('MULTIPLY', x.outputs[2], kz)), 2)))
    g = N.new('ShaderNodeTexNoise'); g.inputs['Scale'].default_value = 7; g.inputs['Detail'].default_value = 5; L(t.outputs['Object'], g.inputs[0]); c = N.new('ShaderNodeValToRGB'); e = c.color_ramp.elements; r = A3(hx(renk)); e[0].position = 0; e[0].color = (*np.clip(r*1.25+.12, 0, 1), 1); e[1].position = 1; e[1].color = (.012, .006, .01, 1)
    for q, k in ((.42, r), (.72, r*[.55, .3, .3]), (.86, r*.06)): y = e.new(q); y.color = (*k, 1)
    L(M('ADD', uz(1.15/buyuk, 1.15/buyuk), M('MULTIPLY', M('SUBTRACT', g.outputs[0], .5), .22)), c.inputs[0]); s = N.new('ShaderNodeValToRGB'); s.color_ramp.elements[0].position = .4; s.color_ramp.elements[0].color = (0, 0, 0, 1); s.color_ramp.elements[1].position = .5; 
    if bebek == 'catal': bd = M('MINIMUM', M('SQRT', M('ADD', M('POWER', M('MULTIPLY', M('SUBTRACT', M('ABSOLUTE', x.outputs[0]), .2), 5), 2), M('POWER', M('ABSOLUTE', M('MULTIPLY', x.outputs[2], .85)), 2))), 9)
    elif bebek == 'yildiz': bd = M('MULTIPLY', M('POWER', M('ADD', M('POWER', M('ABSOLUTE', x.outputs[0]), .6), M('POWER', M('ABSOLUTE', x.outputs[2]), .6)), 1.667), .62)
    elif bebek == 'halka': bd = M('ADD', M('MULTIPLY', M('ABSOLUTE', M('SUBTRACT', uz(1, 1), .4)), 4.5), .22)
    elif bebek == 'yok': bd = 9.0
    else: bd = uz(*{'dikey': (2.7, .72), 'yatay': (.68, 2.6), 'yuvarlak': (1.45, 1.45), 'nokta': (3.2, 3.2), 'elmas': (1.9, 1.0)}[bebek])
    if bebek == 'elmas': bd = M('ADD', M('MULTIPLY', M('ABSOLUTE', x.outputs[0]), 1.9), M('MULTIPLY', M('ABSOLUTE', x.outputs[2]), .8))
    if bebek == 'yok': s.inputs[0].default_value = 1
    else: L(bd, s.inputs[0])
    w = N.new('ShaderNodeMix'); w.data_type = 'RGBA'; w.blend_type = 'MULTIPLY'; w.inputs[0].default_value = 1; L(c.outputs[0], w.inputs[6]); L(s.outputs[0], w.inputs[7]); L(w.outputs[2], p.inputs['Base Color']); L(w.outputs[2], p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = .75; return m
A3 = lambda v: np.array(v, float)
def goz(k, yon, r, renk=0xFFB010, kapak=0x2A2230, acik=1.0, bebek='dikey', egim=.42, boy=(1, 1), alt=1.0, iri=1.0):
    """bebek: dikey|yatay|yuvarlak|nokta|elmas|catal|yildiz|halka|yok · egim: çatıklık (eksi = üzgün/uğursuz) · boy: (en, yükseklik) · alt: alt kapak aralığı · iri: iris büyüklüğü. Yüze oturan göz: koyu yuva, irisli parlak küre, dikey bebek, çatık üst ve alt kapak. acik: aralık"""
    Y = A3(yon); Y /= np.linalg.norm(Y); k = A3(k); X = np.cross((0, 0, 1), Y); X /= np.linalg.norm(X); Z = np.cross(Y, X); Z = Z if Z[2] > 0 else -Z; s = np.sign(Y[0]) if abs(Y[0]) > .02 else 0; X = X if X[0] > 0 else -X; a = egim*s; X, Z = X*math.cos(a)+Z*math.sin(a), Z*math.cos(a)-X*math.sin(a); R = r*1.25; k = k-Y*R*.38
    from mathutils import Matrix
    M4 = Matrix([[*(X[i], -Y[i], Z[i]), k[i]] for i in range(3)]+[[0, 0, 0, 1]]) if False else Matrix([[X[i]*R*boy[0], Y[i]*R, Z[i]*R*boy[1], k[i]] for i in range(3)]+[[0, 0, 0, 1]])
    ko = D.materials.get('yuva') or mat('yuva', 0x07050A, puruz=.9); o = kure((0, 0, 0), 1, ko); o.matrix_world = M4 @ Matrix.Translation((0, -.42, 0)) @ Matrix.Diagonal((1.5, .95, 1.12, 1)); o = kure((0, 0, 0), 1, iris(renk, bebek, iri)); o.matrix_world = M4 @ Matrix.Diagonal((1.0, .92, .92, 1))
    km = D.materials.get('kapak%x' % kapak) or zirh('kapak%x' % kapak, kapak, .35, .34, 0xC8A878, None, 3, .6)
    for f0, f1, q in ((math.radians(17*acik), math.radians(125), 1.16), (math.radians(-27*alt), math.radians(-115), 1.1)):
        v = []; 
        for i in range(25):
            t = (i/24-.5)*math.radians(176)
            for j in range(9): f = f0+(f1-f0)*j/8; e = q+(.07 if j == 0 else .03 if j == 1 else 0); v.append((M4 @ Vector((math.sin(t)*e*1.12, math.cos(t)*math.cos(f)*e, math.cos(t)*math.sin(f)*e)))[:])
        b = ag('kapak', v, [(i*9+j, i*9+j+1, i*9+j+10, i*9+j+9) for i in range(24) for j in range(8)], km); w = b.modifiers.new('k', 'SOLIDIFY'); w.thickness = R*.12; w.offset = 0
    return o

def yanan_goz(k, yon, r, renk=0xFF7A10, boy=(1, 1), egim=.35, kenar=None):
    """Kafatası/maske için: derin kara oyuk, dibinde küçük yanan çekirdek ve sönük hale. kenar: malzeme verilirse oyuğun çevresinde kemik/altın çerçeve"""
    Y = A3(yon); Y /= np.linalg.norm(Y); k = A3(k); X = np.cross((0, 0, 1), Y); X /= np.linalg.norm(X); X = X if X[0] > 0 else -X; Z = np.cross(Y, X); Z = Z if Z[2] > 0 else -Z; s = np.sign(Y[0]) if abs(Y[0]) > .02 else 0; a = egim*s; X, Z = X*math.cos(a)+Z*math.sin(a), Z*math.cos(a)-X*math.sin(a); from mathutils import Matrix
    M4 = Matrix([[X[i]*r*boy[0], Y[i]*r, Z[i]*r*boy[1], k[i]] for i in range(3)]+[[0, 0, 0, 1]]); o = kure((0, 0, 0), 1, D.materials.get('yuva') or mat('yuva', 0x07050A, puruz=.95)); o.matrix_world = M4 @ Matrix.Diagonal((1.25, .35, 1.1, 1))
    c = np.clip(A3(hx(renk))*.35, 0, 1); h = D.materials.get('hale%x' % renk) or nur('hale%x' % renk, renk, .28); o = kure((0, 0, 0), 1, h); o.matrix_world = M4 @ Matrix.Translation((0, .24, 0)) @ Matrix.Diagonal((.62, .2, .5, 1)); o = kure((0, 0, 0), 1, D.materials.get('cek%x' % renk) or nur('cek%x' % renk, renk, 1.25)); o.matrix_world = M4 @ Matrix.Translation((0, .36, 0)) @ Matrix.Diagonal((.3, .16, .24, 1))
    if kenar: bpy.ops.mesh.primitive_torus_add(major_radius=1.16, minor_radius=.16, major_segments=40); o = bpy.context.object; o.data.materials.append(kenar); bpy.ops.object.shade_smooth(); o.matrix_world = M4 @ Matrix.Diagonal((1.08, 1, 1, 1)) @ Matrix.Rotation(math.pi/2, 4, 'X')
def tas_goz(k, yon, r, renk=0x18B8C8, cerceve=None, egim=.12, kuyruk=True):
    """Mısır kakması: badem biçimli cilalı taş, altın çerçeve, dışa uzanan sürme çizgisi (Horus). Heykel/altın maske için"""
    al = cerceve or D.materials.get('altin') or malzeme()['altin']; goz(k, yon, r, renk, 0xC08A30, 1.25, 'yuvarlak', egim, (1.35, .8), 1.15, .8); Y = A3(yon)/np.linalg.norm(yon); s = np.sign(Y[0]) or 1; X = np.cross((0, 0, 1), Y); X /= np.linalg.norm(X); X = X*(1 if X[0]*s > 0 else -1); k = A3(k)
    if kuyruk: yaprak(k+X*r*1.35, X*1+Y*(-.35)+A3((0, 0, -.12)), Y, r*2.6, r*.26, al, .5, .1, 1, .2, r*.12, .2); yaprak(k+X*r*.3-A3((0, 0, r*1.1)), X*.5-A3((0, 0, 1)), Y, r*2.0, r*.24, al, .5, .1, 1, .2, r*.12, .2)
