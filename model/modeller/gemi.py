"""Oyuncu gemileri. f döngü değil YATIŞ: kare i → (i-2)*14 derece. DUZ=1 ortam değişkeni önizlemede düz basar."""
from kit import *
A = np.array

# ---- ortak yardımcılar (esya.py ve tuzak.py de kullanır) ----
def tem(ad, renk, metal=.6, puruz=.26, kenar=0xFFE9B0, catlak=None, olcek=2.6, kat=.7, isi=.05, pury=.28, kir=.45, koyu=.6):
    """Temiz zırh: zirh'ın pürüzü ve kiri azaltılmış, koyu sahnede okunur hali"""
    r_ = [c*koyu for c in hx(renk)]; m = zirh(ad, renk, metal, puruz, kenar, catlak, olcek, kat)
    for n in m.node_tree.nodes:
        if n.type == 'RGB': n.outputs[0].default_value = (*r_, 1)
        if n.type == 'BUMP': n.inputs['Strength'].default_value = pury
        if n.type == 'MIX' and n.blend_type == 'MULTIPLY' and n.inputs[0].default_value < 1: n.inputs[0].default_value = kir
    if not catlak: p = m.node_tree.nodes['Principled BSDF']; p.inputs['Emission Color'].default_value = (*hx(renk), 1); p.inputs['Emission Strength'].default_value = isi*.6
    return m
def _ramp(n, renkler):
    r = n.nodes.new('ShaderNodeValToRGB'); e = r.color_ramp.elements; k = len(renkler)
    e[0].color = (*hx(renkler[0]), 1); e[1].color = (*hx(renkler[-1]), 1)
    for i in range(1, k-1): x = e.new(i/(k-1)); x.color = (*hx(renkler[i]), 1)
    return r
def oz(ad, *renkler, guc=1.0, us=1.0):
    """Işıyan öz: bakışa dik yer ilk renk (beyaz), kenar son renk"""
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; n.nodes.clear(); L = n.links.new; w = n.nodes.new('ShaderNodeLayerWeight'); w.inputs[0].default_value = .5; u = n.nodes.new('ShaderNodeMath'); u.operation = 'POWER'; u.inputs[1].default_value = us
    r = _ramp(n, renkler); e = n.nodes.new('ShaderNodeEmission'); e.inputs[1].default_value = guc; o = n.nodes.new('ShaderNodeOutputMaterial'); L(w.outputs['Facing'], u.inputs[0]); L(u.outputs[0], r.inputs[0]); L(r.outputs[0], e.inputs[0]); L(e.outputs[0], o.inputs[0]); return m
def alevm(ad, renkler, r0, r1, k=(0, 0, 0), guc=.8, puruz=.25):
    """k noktasından uzaklığa göre renk geçişli, ışıyan parlak yüzey"""
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; p = n.nodes['Principled BSDF']; L = n.links.new; t = n.nodes.new('ShaderNodeTexCoord'); v = n.nodes.new('ShaderNodeVectorMath'); v.operation = 'DISTANCE'; v.inputs[1].default_value = k; L(t.outputs['Object'], v.inputs[0])
    q = n.nodes.new('ShaderNodeMapRange'); q.inputs[1].default_value = r0; q.inputs[2].default_value = r1; L(v.outputs['Value'], q.inputs[0]); r = _ramp(n, renkler); L(q.outputs[0], r.inputs[0]); x = n.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.inputs[0].default_value = .8; x.inputs[7].default_value = (.05, .01, 0, 1); L(r.outputs[0], x.inputs[6]); L(x.outputs[2], p.inputs['Base Color']); L(r.outputs[0], p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = guc; p.inputs['Roughness'].default_value = puruz; p.inputs['Coat Weight'].default_value = .5; return m
def camsi(ad, renk, kenar, orta=.4, isi=.45, uc=.97, puruz=.08):
    """Yarı saydam cam: ortası geçirgen, kenarı opak ve parlak"""
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; p = n.nodes['Principled BSDF']; L = n.links.new; w = n.nodes.new('ShaderNodeLayerWeight'); w.inputs[0].default_value = .45; r = _ramp(n, (renk, renk, kenar)); L(w.outputs['Facing'], r.inputs[0]); L(r.outputs[0], p.inputs['Base Color']); L(r.outputs[0], p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = isi; p.inputs['Roughness'].default_value = puruz; p.inputs['Coat Weight'].default_value = 1
    q = n.nodes.new('ShaderNodeMapRange'); q.inputs[1].default_value = .1; q.inputs[2].default_value = .75; q.inputs[3].default_value = orta; q.inputs[4].default_value = uc; L(w.outputs['Facing'], q.inputs[0]); L(q.outputs[0], p.inputs['Alpha']); return m
def halka(k, R, r, m, don=(0, 0, 0), olc=(1, 1, 1), n=64):
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=n, minor_segments=14, location=k, rotation=don); o = bpy.context.object; o.scale = olc; o.data.materials.append(m); bpy.ops.object.shade_smooth(); return o
def kanat(kes, m, i=1, a=0, b=1, sis=0, u0=0, u1=1, alt=.45, ns=22, nc=12):
    """Pürüzsüz kanat. kes: (x, y_ön, y_arka, z, kalınlık). a..b: veter dilimi, u0..u1: açıklık dilimi, sis: yüzeyden kabarma (şerit/pano için)"""
    from scipy.interpolate import PchipInterpolator as S; k = A(kes, float); s = S(np.linspace(0, 1, len(k)), k); v, f = [], []; pr = lambda c: 2.6*math.sqrt(max(c, 0))*(1-c)
    for j in range(ns+1):
        x, yo, ya, z, h = s(u0+(u1-u0)*j/ns); C = [a+(b-a)*(.5-.5*math.cos(math.pi*q/nc)) for q in range(nc+1)]
        for ust in (1, 0):
            for c in (C if ust else C[::-1]): v.append((i*x, yo+(ya-yo)*c+(sis if c < .01 else 0), z+(h*pr(c)+sis if ust else -h*pr(c)*alt-sis)))
    K = 2*(nc+1)
    for j in range(ns): f += [(j*K+q, j*K+(q+1) % K, (j+1)*K+(q+1) % K, (j+1)*K+q)[::-i] for q in range(K)]
    f += [tuple(range(K))[::i], tuple(range(ns*K, ns*K+K))[::-i]]; return ag('kanat', v, f, m)
def lule(x, y, z, r, renk, mm, boy=.42, dis=None):
    """Egzoz: gövde + parlak halka + beyaz özlü ışıyan ağız (−y'ye bakar)"""
    silindir((x, y+boy, z), (x, y+.03, z), r*.8, r*1.05, dis or mm, 32, .02); halka((x, y, z), r*1.06, r*.17, mm, (math.pi/2, 0, 0)); halka((x, y+boy*.55, z), r*.97, r*.1, mm, (math.pi/2, 0, 0))
    ad = 'oz%x' % renk; return kure((x, y+.02, z), r*.95, D.materials.get(ad) or oz(ad, 0xFFFFFF, 0xFFFFFF, renk, renk, guc=1.0, us=.55), (1, .55, 1))
def tas(k, r, m, yuva, olc=(1, 1, .55)): # yuvalı değerli taş
    kure(k, r, m, olc); halka(k, r*1.05, r*.2, yuva, olc=(olc[0], olc[1], 1))
def yildirim(a, b, r, m, tohum=1, n=6, sap=.13):
    q = np.random.default_rng(tohum); a, b = A(a, float), A(b, float); P = [a+(b-a)*t+(q.normal(0, sap, 3)*(1, 1, .4) if 0 < t < 1 else 0) for t in np.linspace(0, 1, n)]
    for x, y in zip(P, P[1:]): silindir(x, y, r, r, m, 8, 0); kure(y, r, m)
def yat(f):
    i = 2 if os.environ.get('DUZ') else round(f*5); bpy.context.view_layer.update(); e = D.objects.new('yat', None); bpy.context.scene.collection.objects.link(e)
    for o in D.objects:
        if o.type not in ('CAMERA', 'LIGHT') and o is not e and o.parent is None: o.parent = e
    e.rotation_euler = (0, math.radians((i-2)*14), 0)
def ort():
    return dict(altin=tem('altin', 0xF2A92C, .85, .2, 0xFFF6D0, isi=.13), bronz=tem('bronz', 0xC8742C, .85, .28, 0xFFDDA0, isi=.1), kemik=tem('kemik', 0xF0E2C4, 0, .4, 0xFFFFFF, isi=.05), celik=tem('celik', 0x33507A, .7, .25, 0xCFE4FF, isi=.12), dis=mat('dis', 'nokta', puruz=.2, kat=.9))
SI = ((1, .5, .2), (.4, .7, 1))

# ---- gemiler ----
def g_sahin(f):
    m = ort(); kz = tem('kizil', 0xD0200E, .35, .25, 0xFFC08A, isi=.12, kat=1); lc = tem('lac', 0x1E3F8C, .5, .24, 0xBFD8FF, isi=.16, kat=1); mv = nur('mv', 0x12A0FF, .95)
    govdele([(-1.2, 0, .1, .08), (-1, .02, .24, .18), (-.4, .08, .3, .26), (.3, .09, .25, .25), (.85, .06, .19, .2), (1.2, .06, .22, .2), (1.5, .03, .15, .14), (1.7, .0, .05, .05)], lc, us=2)
    yaprak((0, 1.0, .16), (0, 1, -.16), (0, 0, 1), 1.12, .2, m['altin'], .7, .16, .8, .25, .05, .3)            # gaga
    yaprak((0, 1.52, .22), (0, -1, .1), (0, 0, 1), 2.35, .23, kz, .55, .08, .8, .22, .05, .25)                  # sırt
    yaprak((0, .72, .4), (0, -1, .0), (0, 0, 1), .95, .15, cam('kabin', 0x18B4FF, .5), .8, .06, .8, .35, .04, 0)
    K = [(.12, .72, -.42, .06, .13), (.75, .62, -.32, .16, .11), (1.4, .34, -.36, .17, .08), (1.95, -.1, -.5, .06, .05), (2.28, -.72, -.78, -.06, .02)]
    for i in (-1, 1):
        for j in range(8):
            X = .42+.225*j; t = j/7; b = 1.18-.42*t; y = -.05-.28*t*t; d = (i*(.08+.62*t), -1, -.02); z = .1+.07*math.sin(t*3)-.1*t
            yaprak((i*X, y, z), d, (0, 0, 1), b, .17, lc if j % 2 else kz, .25, .04, 1.1, .55, .035, .3); n = A(d)/np.linalg.norm(d); yaprak(A((i*X, y, z+.075))+n*b*.42, d, (0, 0, 1), b*.5, .035, mv, .3, .04, 1, .4, .012, 0)
        kanat(K, lc, i); kanat(K, kz, i, .2, .78, .022, .08, .8); kanat(K, m['altin'], i, 0, .17, .035); kanat(K, m['altin'], i, .44, .5, .035, .08, .72)
        goz((i*.17, 1.32, .2), (i*.7, .55, .8), .09, 0xFFB81A, 0xB88030, 1.2, 'yuvarlak'); yaprak((i*.08, 1.55, .26), (i*.55, -1, .1), (0, 0, 1), .5, .07, m['altin'], .5, .1, 1, .3, .04, .3)
        lule(i*.33, -1.08, .06, .19, 0x1E9CFF, m['altin'], .8, lc); yaprak((i*.2, -.7, .25), (i*.45, -1, .5), (i*1, 0, .5), .75, .15, kz, .2, .05, 1, .4, .04, .3)
        silindir((i*.8, .4, .05), (i*.8, 1.0, .03), .055, .045, m['celik'], 16); silindir((i*.8, .92, .03), (i*.8, 1.1, .03), .07, .075, m['altin'], 16)
    for j, a in enumerate((-.3, .3, 0)): yaprak((0, -.85, .05+.03*j), (math.sin(a), -1, 0), (0, 0, 1), .85, .13, m['altin'] if j == 2 else kz, .3, .04, 1, .6, .035, .3)
    yat(f)
def g_engerek(f):
    m = ort(); z = tem('zum', 0x0E9E62, .4, .22, 0xB8FFD8, isi=.14, kat=1); zk = tem('zumk', 0x0A4A48, .5, .24, 0x7AF0C8, isi=.14, kat=1); y = oz('y', 0xF4FFE0, 0x9CFF3A, 0x2ADA2A)
    govdele([(-1.9, 0, .1, .08), (-1.2, .05, .22, .2), (-.4, .08, .2, .2), (.4, .08, .15, .16), (1.0, .08, .13, .14), (1.25, .08, .3, .15), (1.5, .07, .34, .16), (1.85, .03, .2, .12), (2.2, .0, .1, .06), (2.28, 0, .03, .02)], zk, us=2)
    for j in range(8): yaprak((0, 1.0-.33*j, .25+.02*math.sin(j)), (0, -1, .12), (0, 0, 1), .7, .24+.025*j if j < 5 else .34-.04*(j-5), z if j % 2 == 0 else m['altin'], .42, .1, 1.1, .16, .045, .35)
    yaprak((0, 1.12, .27), (0, 1, -.16), (0, 0, 1), 1.15, .24, z, .4, .05, .7, .35, .04, .3); yaprak((0, 1.3, .33), (0, 1, -.17), (0, 0, 1), .75, .07, m['altin'], .5, .03, 1, .3, .03, .5)
    K = [(.12, .15, -1.0, .06, .12), (.55, .05, -.6, .12, .09), (1.0, .28, -.2, .12, .07), (1.3, .85, .5, .06, .05), (1.32, 1.5, 1.44, 0, .02)]
    for i in (-1, 1):
        yaprak((i*.12, 1.2, .2), (i*.75, -1, .05), (0, 0, 1), 1.05, .25, zk, .35, .05, 1, .4, .04, .3); yaprak((i*.12, 1.02, .24), (i*.95, -1, .05), (0, 0, 1), .85, .17, z, .35, .05, 1, .4, .04, .3); yaprak((i*.3, .92, .27), (i*.8, -1, .05), (0, 0, 1), .38, .035, y, .3, .05, 1, .4, .015, 0)
        goz((i*.235, 1.56, .235), (i*.55, .45, 1), .1, 0xE8FF30, 0x0E7E52, .9, 'dikey', .5, (1.35, .8))
        boynuz([(i*.13, 2.0, .02), (i*.2, 2.25, -.02), (i*.14, 2.55, -.06)], .06, m['dis'], uc=(0xE8D8B0, 0xFFFFFF))
        kanat(K, zk, i); kanat(K, z, i, .15, .75, .022, .1, .85); kanat(K, m['altin'], i, .82, 1, .03, 0, .97)
        lule(i*.27, -1.35, .06, .13, 0x4CFF3A, m['altin'], .6, zk); yaprak((i*.1, -1.2, .12), (i*.3, -1, .1), (0, 0, 1), .95, .12, z, .4, .05, 1, .4, .035, .3)
    yaprak((0, -1.3, .12), (0, -1, 0), (0, 0, 1), 1.2, .13, m['altin'], .5, 0, 1.1, .3, .035, .4); yat(f)
def g_tosbaga(f):
    m = ort(); kb = tem('kabuk', 0x5A2E14, .5, .35, 0xE0A060, isi=.1); br = tem('br', 0xE08A34, .75, .24, 0xFFE8B0, isi=.12); dr = tem('deri', 0x2F7F72, .15, .35, 0x9AE8D0, isi=.12); tu = oz('tu', 0xFFFFE8, 0xFFB030, 0xFF7A10)
    kure((0, -.15, 0), 1, kb, (1.22, 1.42, .58))
    def yuz(x, y): d = 1-(x/1.22)**2-((y+.15)/1.42)**2; z = .58*math.sqrt(max(d, .02)); n = A((x/1.22**2, (y+.15)/1.42**2, z/.58**2)); return A((x, y, z)), n/np.linalg.norm(n)
    def plaka(x, y, r, mm, h=.13):
        k, n = yuz(x, y); silindir(k-n*.05, k+n*h, r, r*.68, mm, 6, .025); silindir(k+n*(h-.01), k+n*(h+.05), r*.42, r*.3, m['altin'], 6, .015)
    for y in (.78, .06, -.68): plaka(0, y, .44, br, .16)
    for i in (-1, 1):
        for x, y, r in ((.68, .44, .4), (.7, -.32, .42), (.5, -1.0, .3)): plaka(i*x, y, r, br, .15)
        for j in range(7): a = -1.25+2.45*j/6; p = A((i*math.cos(a)*1.2, -.15+math.sin(a)*1.4, .02)); yaprak(p*(.86, .9, 1), (i*math.cos(a), math.sin(a), -.15), (0, 0, 1), .52, .27, br if j % 2 else m['altin'], .4, .1, .6, .4, .07, .25)
        K = [(.9, 1.1, .35, 0, .12), (1.4, 1.05, .3, .02, .11), (1.8, .62, .0, .02, .08), (2.08, -.1, -.4, 0, .03)]; kanat(K, dr, i); kanat(K, br, i, 0, .25, .035); kanat(K, br, i, .45, .62, .03, .15, .8)
        K = [(.7, -.9, -1.35, 0, .1), (1.15, -1.05, -1.5, .0, .09), (1.5, -1.45, -1.7, 0, .03)]; kanat(K, dr, i); kanat(K, br, i, 0, .3, .03)
        silindir((i*.62, .7, .1), (i*.62, 1.5, .08), .15, .13, m['celik'], 24); silindir((i*.62, 1.4, .08), (i*.62, 1.75, .08), .17, .19, br, 24); kure((i*.62, 1.76, .08), .12, tu, (1, .5, 1))
        goz((i*.23, 1.68, .18), (i*.65, .5, .8), .085, 0xFFA81A, 0x2F7F72, .8, 'yatay', .3, (1.2, .9)); lule(i*.5, -1.62, 0, .2, 0xFF8A1A, br, .5, kb)
    lule(0, -1.72, .05, .25, 0xFF8A1A, m['altin'], .5, kb)
    govdele([(1.0, .05, .3, .22), (1.4, .06, .3, .24), (1.75, .04, .26, .2), (1.98, .0, .14, .12), (2.05, -.02, .04, .04)], dr, us=2.2); yaprak((0, 1.2, .26), (0, 1, -.2), (0, 0, 1), .88, .2, br, .5, .12, .7, .4, .06, .3); yat(f)
def g_ceylan(f):
    m = ort(); fl = tem('fil', 0xFFE8C8, .1, .25, 0xFFFFFF, isi=.1, kat=1); kr = tem('kr', 0xE8703C, .3, .25, 0xFFD8B0, isi=.12, kat=1); ab = mat('ab', 'nokta', .85, .2, kat=.6)
    govdele([(-1.6, 0, .07, .07), (-1.2, .02, .16, .15), (-.6, .06, .15, .17), (.2, .06, .1, .12), (.9, .08, .09, .11), (1.2, .1, .15, .14), (1.5, .06, .13, .12), (1.95, .0, .06, .06), (2.1, -.02, .02, .02)], fl, us=2)
    yaprak((0, 1.15, .23), (0, -1, -.02), (0, 0, 1), 2.5, .1, kr, .5, .02, 1, .2, .035, .4); yaprak((0, 1.2, .24), (0, 1, -.2), (0, 0, 1), .85, .1, kr, .5, .03, .8, .3, .035, .4); yaprak((0, .55, .24), (0, -1, 0), (0, 0, 1), .6, .08, cam('kabin', 0x20D0E8, .5), .9, .02, .9, .35, .03, 0)
    U = (0xE88A1C, 0xFFE9A0)
    for i in (-1, 1):
        boynuz([(i*.09, 1.2, .2), (i*.5, 1.28, .34), (i*1.02, .85, .36), (i*1.38, .1, .28), (i*1.45, -.75, .16), (i*1.25, -1.85, .05)], .2, ab, halka=22, uc=U)
        boynuz([(i*.08, .1, .1), (i*.45, .05, .18), (i*.8, -.35, .16), (i*.88, -.9, .1), (i*.62, -1.65, .02)], .13, ab, halka=15, uc=U)
        K = [(.06, .5, -.75, .08, .07), (.4, .1, -.85, .1, .05), (.85, -.5, -1.15, .12, .04), (1.2, -1.2, -1.5, .1, .02)]; kanat(K, fl, i); kanat(K, kr, i, .25, .8, .015, .12, .9)
        yaprak((i*.1, 1.18, .2), (i*1, -.55, .3), (0, -.3, 1), .5, .1, fl, -.3, .1, .9, .4, .03, 0)
        yaprak((i*.06, -1.0, .12), (i*.42, -1, .1), (0, 0, 1), .8, .09, kr, .3, .04, 1, .4, .03, .3)
    lule(0, -1.55, .03, .17, 0xFF9A2A, m['altin'], .6, fl); yat(f)
def g_firuze(f):
    m = ort(); fr = tem('fr', 0x14B8B4, .1, .16, 0xC8FFF8, isi=.2, kat=1); lc = tem('lac', 0x20356E, .6, .24, 0xBFD8FF, isi=.16); s = oz('s', 0xD8FCFF, 0x58E4FF, 0x10A8F0); bk = tem('bakir', 0xF07A3A, .85, .22, 0xFFE0C0, isi=.12); ab = mat('ab', 'nokta', .85, .2, kat=.6)
    govdele([(-1.35, 0, .16, .14), (-.9, .05, .3, .28), (-.2, .1, .36, .34), (.5, .1, .28, .28), (1.1, .06, .16, .16), (1.7, .0, .07, .07), (2.05, 0, .015, .015)], lc, us=2)
    yaprak((0, .3, .4), (0, 1, -.2), (0, 0, 1), 1.75, .2, m['altin'], .5, .02, .9, .25, .04, .4); tas((0, -.12, .44), .27, fr, m['altin'], (1, 1.25, .7)); tas((0, -.72, .34), .15, fr, m['altin'])
    halka((0, -.1, .02), 1.42, .115, m['altin']); halka((0, -.1, .1), 1.42, .05, s); halka((0, -.1, .0), 1.62, .045, bk)
    for j in range(12): a = (j+.5)/12*6.2832; tas((math.cos(a)*1.42, -.1+math.sin(a)*1.42, .1), .15, fr, m['altin'], (1, 1, .8))
    for i in (-1, 1):
        for a in (.45, -.5): # sarmal bobinler
            d = A((i*math.cos(a), math.sin(a), 0)); b0 = A((0, -.1, .1))+d*.3; silindir(b0, b0+d*1.05, .07, .07, lc, 16)
            for h in range(6): c = b0+d*(.2+.13*h); halka(c, .13, .04, bk, Vector(d).to_track_quat('Z', 'Y').to_euler())
        boynuz([(i*1.45, .1, .05), (i*1.85, .45, .1), (i*1.8, 1.0, .1), (i*1.45, 1.5, .06)], .13, ab, halka=8, uc=(0xE88A1C, 0xFFE9A0)); kure((i*1.45, 1.5, .08), .13, s); yildirim((i*1.42, 1.5, .1), (i*.12, 1.45, .12), .022, s, 3+i)
        yaprak((i*1.5, -.35, .0), (i*.55, -1, 0), (0, 0, 1), 1.0, .2, fr, .35, .05, 1, .4, .05, .3); yildirim((i*.32, .3, .3), (i*1.2, .75, .15), .02, s, 8+i, 5, .08)
        lule(i*.26, -1.42, .05, .17, 0x28D8FF, m['altin'], .5, lc)
    yat(f)
def g_kor(f):
    m = ort(); ob = tem('ob', 0x5A4A70, .5, .2, 0xE8D8FF, 0xFF4A04, 2.0, 1); od = tem('od', 0x54466C, .5, .18, 0xD8C8F0, isi=.12, kat=1); al = alevm('al', (0xFFE070, 0xFFA010, 0xF84A02, 0xC01002), .6, 2.1, guc=.85); kr = oz('krr', 0xFFF0A0, 0xFFA818, 0xFF5A08)
    govdele([(-1.3, 0, .15, .1), (-.9, .03, .32, .24), (-.2, .08, .34, .3), (.5, .06, .25, .24), (1.1, .02, .16, .14), (1.9, -.04, .02, .02)], ob, us=1.3)
    for j, (y, b, e) in enumerate(((.35, 1.75, .25), (-.15, 1.0, .3), (-.6, .9, .28))): yaprak((0, y-.1, .26+.03*j), (0, 1, -.1+.12*j), (0, 0, 1), b, e, ob, .6, .02, .9, .3, .06, .4)
    yaprak((0, -.3, .52), (0, 1, -.1), (0, 0, 1), .6, .1, kr, .6, .02, 1, .4, .03, 0)
    for i in (-1, 1):
        for j in range(7): # alev dilleri
            t = j/6; a = .62-1.75*t; d = A((i*math.cos(a), math.sin(a), .02)); L = (2.0, 2.05, 1.95, 1.75, 1.5, 1.3, 1.1)[j]; k = (i*.18, .25-.75*t, .05)
            yaprak(k, d, (0, 0, 1), L, .2, al, .3, -.08, 1.1, .45, .035, .3); yaprak(A(k)+(0, 0, .1), d, (0, 0, 1), L*.7, .2, ob if j % 2 == 0 else od, .4, .02, 1.1, .4, .045, .35)
        boynuz([(i*.2, .7, .12), (i*.52, 1.05, .16), (i*.5, 1.5, .1), (i*.3, 1.95, .02)], .12, m['dis'], uc=(0x3A304C, 0xFF8A20))
        yaprak((i*.16, .5, .2), (i*.25, 1, -.1), (i*.6, 0, 1), .95, .17, od, .4, .05, .9, .3, .045, .3); lule(i*.3, -1.2, .03, .19, 0xFF5A08, od, .5, od)
    yaprak((0, -.95, .25), (0, -1, .25), (0, 0, 1), .85, .13, al, .4, -.1, 1, .4, .04, .3); yat(f)
def g_hayalet(f):
    m = ort(); c = camsi('cm', 0x6A20E0, 0xD090FF, .5, .35); c2 = camsi('cm2', 0xA038F8, 0xF0C0FF, .6, .4); k = tem('koy', 0x5A38A8, .5, .22, 0xE0C8FF, isi=.18, kat=1); g = tem('gum', 0xD8D0F4, .75, .2, 0xFFFFFF, isi=.12); s = nur('sm', 0xD060FF, .95)
    govdele([(-1.2, 0, .12, .09), (-.8, .04, .28, .18), (-.1, .08, .34, .24), (.5, .07, .28, .2), (.95, .03, .16, .13), (1.35, -.02, .04, .04)], k, us=1.7)
    K = [(.15, .85, -.75, .06, .14), (.7, .62, -.6, .14, .11), (1.3, .2, -.5, .16, .08), (1.85, -.35, -.72, .08, .05), (2.2, -1.15, -1.28, -.04, .03), (2.22, -1.95, -1.97, -.12, .01)]
    for i in (-1, 1):
        for j in range(5): t = j/4; X = .42+.36*j; yaprak((i*X, .1-.32*t, .02), (i*(.12+.1*t), -1, -.03), (0, 0, 1), 1.75-.3*abs(j-1), .27-.02*j, c2 if j % 2 else c, .25, .06, 1.1, .4, .03, .35); boynuz([(i*X, -.2-.3*t, .12), (i*(X+(.12+.1*t)*1.2), -1.25-.1*t, .06)], .03, s, uc=(0, 0))
        kanat(K, c, i); kanat(K, g, i, 0, .16, .03, 0, .99); kanat(K, k, i, .5, .58, .02, .02, .8)
        yaprak((i*.2, .55, .14), (i*.2, 1, -.12), (i*.5, 0, 1), 1.05, .2, g, .4, .04, .9, .35, .05, .3); yaprak((i*.16, .1, .25), (i*.3, -1, .1), (i*.4, 0, 1), 1.1, .15, g, .4, .05, 1, .25, .04, .35)
        lule(i*.27, -1.15, .03, .17, 0xB040FF, g, .45, k)
    yaprak((0, .1, .3), (0, 1, -.12), (0, 0, 1), 1.0, .2, cam('kabin', 0xC040FF, .5), .8, .04, .9, .4, .04, .2); yaprak((0, .15, .32), (0, -1, -.02), (0, 0, 1), 1.05, .16, g, .5, .02, 1, .2, .045, .5)
    for a in (-.22, .22, 0): yaprak((a*.4, -1.0, .06), (a, -1, .02), (0, 0, 1), 1.25 if a == 0 else .95, .13, c2, .3, .02, 1.2, .4, .03, .4)
    yat(f)
def g_vaha(f):
    m = ort(); y = tem('yes', 0x2FB858, .0, .2, 0xE8FFC8, isi=.14, kat=1, pury=.12); y2 = tem('yes2', 0x9AE040, 0, .2, 0xFFFFE0, isi=.14, kat=1, pury=.12); y3 = tem('yes3', 0x149078, .05, .2, 0xB0FFD8, isi=.15, kat=1, pury=.12); s = cam('su', 0x30D8FF, .6)
    govdele([(-1.35, 0, .12, .1), (-1, .03, .28, .24), (-.3, .08, .34, .32), (.4, .08, .27, .26), (1.0, .04, .2, .2), (1.3, .0, .1, .1)], y3, us=2)
    def yp(k, d, L, e, mm, kv=.12, uz=(0, 0, 1)): # altın damarlı geniş yaprak
        k, d = A(k, float), A(d, float); d /= np.linalg.norm(d); yaprak(k-A(uz)*.045, d, uz, L*1.05, e*1.12, m['altin'], .34, kv, .75, .42, .05, 0); yaprak(k, d, uz, L, e, mm, .34, kv, .75, .42, .05, .1); yan_ = np.cross(d, uz)
        P = [k+d*L*t+A(uz)*(.44*e+.02-kv*L*t*t) for t in (0, .33, .66, .97)]; boynuz(P, .042, m['altin'], uc=(0, 0))
        for t in (.25, .45, .63):
            for q in (-1, 1): a = k+d*L*t+A(uz)*(.44*e+.0-kv*L*t*t); b = k+d*L*(t+.17)+yan_*q*e*(.7-.6*(t-.2))+A(uz)*(.24*e+.03-kv*L*(t+.17)**2); boynuz([a, b], .022, m['altin'], uc=(0, 0))
    for i in (-1, 1):
        yp((i*.15, .05, .02), (i*1, .32, .05), 2.0, .46, y); yp((i*.15, -.45, .06), (i*1, -.55, .05), 1.75, .4, y3); yp((i*.12, -.75, .12), (i*.45, -1, .05), 1.3, .3, y2); yp((i*.12, .35, .14), (i*.75, 1, .05), 1.25, .29, y2)
        lule(i*.24, -1.3, .04, .17, 0x3AFFB0, m['altin'], .5, y3); yaprak((i*.1, .95, .1), (i*.28, 1, .02), (i*.5, 0, 1), .85, .17, m['altin'], .4, -.05, .8, .4, .04, .2)
    yaprak((0, .95, .15), (0, 1, .0), (0, 0, 1), 1.15, .19, y2, .6, .05, .8, .35, .05, .2); yaprak((0, -.2, .36), (0, -1, -.02), (0, 0, 1), 1.0, .17, m['altin'], .5, .02, 1, .3, .04, .4); tas((0, .22, .36), .23, s, m['altin'], (1, 1.4, .75)); yat(f)
def g_gunes(f):
    m = ort(); lc = tem('lap', 0x1C48C0, .3, .2, 0xBFD8FF, isi=.2, kat=1); kz = tem('kiz', 0xD8301A, .3, .24, 0xFFD0A0, isi=.13, kat=1); tq = tem('tq', 0x18B8B0, .2, .2, 0xD0FFF8, isi=.18, kat=1); g = alevm('gn', (0xFFF8C0, 0xFFD040, 0xFF8C08, 0xE84804), .0, .72, (0, 0, .62), guc=.85); sa = tem('sa', 0xFFC23A, .8, .16, 0xFFFBE0, isi=.24)
    govdele([(-1.75, .1, .03, .04), (-1.4, .02, .22, .16), (-.7, -.05, .36, .24), (.2, -.05, .4, .26), (.95, .0, .31, .22), (1.5, .1, .12, .12), (1.75, .16, .05, .06)], lc, us=2)
    boynuz([(0, 1.35, .08), (0, 1.75, .16), (0, 2.1, .42), (0, 2.1, .75)], .12, sa, uc=(0, 0))
    for i in (-1, 1): yaprak((0, 2.08, .5), (i*.6, .5, .9), (0, -1, .5), .45, .11, tq, .4, .1, .9, .4, .03, .2)
    yaprak((0, 2.08, .5), (0, .3, 1), (0, -1, .3), .5, .11, sa, .4, .1, .9, .4, .03, .2)
    for i in (-1, 1):
        for j in range(9): t = j/8; a = .30-1.35*t; d = A((i*math.cos(a), math.sin(a), .02)); yaprak((i*.3, .35-.6*t, -.02), d, (0, 0, 1), 2.02-.55*t, .17, lc if j % 2 else kz, .25, .04, .9, .7, .035, .3)
        for j in range(8): t = j/7; a = .33-1.3*t; d = A((i*math.cos(a), math.sin(a), .02)); yaprak((i*.3, .38-.55*t, .07), d, (0, 0, 1), 1.58-.4*t, .15, tq if j % 2 else sa, .25, .04, .9, .7, .035, .3)
        boynuz([(i*.25, .55, .12), (i*.9, .85, .2), (i*1.55, .78, .16), (i*2.1, .42, .06)], .13, sa, halka=12, uc=(0, 0))
        lule(i*.3, -1.55, .0, .18, 0xFFB01C, sa, .5, lc); boynuz([(i*.12, 1.2, .15), (i*.42, 1.45, .2), (i*.42, 1.85, .2)], .05, sa, uc=(0, 0))
    # dev güneş diski
    dk = []
    for j in range(24): a = j/24*6.2832; dk.append(yaprak((math.cos(a)*.8, math.sin(a)*.8, 0), (math.cos(a), math.sin(a), 0), (0, 0, 1), .62 if j % 2 else .42, .11, sa, .4, .02, 1, .25, .04, .4))
    dk += [silindir((0, 0, -.06), (0, 0, .07), .96, .92, sa, 64, .03), halka((0, 0, .08), .9, .07, sa), halka((0, 0, .09), .68, .035, kz), kure((0, 0, .05), .62, g, (1, 1, .38))]+[yaprak((math.cos(a)*.6, math.sin(a)*.6, .1), (-math.cos(a), -math.sin(a), .3), (0, 0, 1), .32, .06, sa, .5, .2, 1, .2, .03, .5) for a in np.arange(12)/12*6.2832]
    e = D.objects.new('disk', None); bpy.context.scene.collection.objects.link(e)
    for o in dk: o.parent = e
    e.scale = (.93,)*3; e.location = (0, -.45, .5); e.rotation_euler = (.3, 0, 0); yat(f)

_A = lambda genis, kay=(0, 0), isik=SI, ana=1.75: dict(egim=34, kare=5, px=300, genis=genis, kaydir=kay, isik=isik, ana=ana)
AYAR = {'g_sahin': _A(4.9, (0, .1)), 'g_engerek': _A(4.7, (0, .1)), 'g_tosbaga': _A(4.7), 'g_ceylan': _A(4.4, (0, .1)), 'g_firuze': _A(4.7, (0, .1)), 'g_kor': _A(4.7, (0, .1)), 'g_hayalet': _A(4.8), 'g_vaha': _A(4.7, (0, .1)), 'g_gunes': _A(5.0, (0, .15))}
