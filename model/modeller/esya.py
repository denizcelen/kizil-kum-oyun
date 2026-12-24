"""Toplanan eşyalar (y_) ve düşman mermileri (dm_)."""
from gemi import *
from kit import *
B = math.pi/2
def don_(f, eks='z', egim=(0, 0), tur=1, k=(0, 0, 0), olc=1):
    """Kurulan her şeyi eksen etrafında çevirir, sonra eğer"""
    bpy.context.view_layer.update(); e = D.objects.new('don', None); u = D.objects.new('ust', None); [bpy.context.scene.collection.objects.link(x) for x in (e, u)]
    for o in D.objects:
        if o.type not in ('CAMERA', 'LIGHT') and o not in (e, u) and o.parent is None: o.parent = e
    e.parent = u; e.rotation_euler['xyz'.index(eks)] = tur*2*math.pi*f; u.rotation_euler = (*egim, 0); u.location = k; u.scale = (olc,)*3; return u
def tasma(ad, renk, ic, isi=.35):
    """Kesme taş: yüz yüz parlayan, içi ışıklı cevher"""
    m = D.materials.new(ad); m.use_nodes = True; n = m.node_tree; p = n.nodes['Principled BSDF']; L = n.links.new; w = n.nodes.new('ShaderNodeLayerWeight'); w.inputs[0].default_value = .55; r = _ramp2(n, (ic, renk, renk)); L(w.outputs['Facing'], r.inputs[0]); L(r.outputs[0], p.inputs['Base Color']); L(r.outputs[0], p.inputs['Emission Color'])
    p.inputs['Emission Strength'].default_value = isi; p.inputs['Metallic'].default_value = .35; p.inputs['Roughness'].default_value = .08; p.inputs['Coat Weight'].default_value = 1; return m
def _ramp2(n, renkler):
    r = n.nodes.new('ShaderNodeValToRGB'); e = r.color_ramp.elements; e[0].color = (*hx(renkler[0]), 1); e[1].color = (*hx(renkler[-1]), 1)
    for i in range(1, len(renkler)-1): x = e.new(i/(len(renkler)-1)); x.color = (*hx(renkler[i]), 1)
    return r
def cevher(k, r, h, m, kat=6, yon=(0, 0, 1), us=.32, bas=.55, kose=.02):
    """Kesme kristal: iki ucu sivri, üst yüzeyi basamaklı"""
    q = Vector(yon).to_track_quat('Z', 'Y'); V, F = [(0, 0, -h)], []; H = ((-h*bas*.35, 1, 0), (h*us*.6, 1, 0), (h*us*1.6, .72, .5))
    for z, a, d in H: V += [(math.cos((i+d)/kat*6.2832)*r*a, math.sin((i+d)/kat*6.2832)*r*a, z) for i in range(kat)]
    V.append((0, 0, h)); n = len(V)-1; F += [(0, 1+(i+1) % kat, 1+i) for i in range(kat)]+[(1+i, 1+(i+1) % kat, 1+kat+(i+1) % kat, 1+kat+i) for i in range(kat)]
    for i in range(kat): j = (i+1) % kat; a, b = 1+kat, 1+2*kat; F += [(a+i, a+j, b+i), (a+j, b+j, b+i), (b+i, b+j, n)]
    return ag('cevher', [tuple(Vector(k)+q @ Vector(v)) for v in V], F, m, yumusak=False, kose=kose)
def altn(isi=.1): return tem('altin', 0xFFB01C, .82, .17, 0xFFEDB0, isi=isi+.1, koyu=1, kat=1, pury=.08, kir=.15)
def tup(P, r, m, n=60, kapali=False):
    """Sabit kalınlıkta düzgün eğri boru"""
    from scipy.interpolate import CubicSpline as Cs; P = A(P, float); c = Cs(np.linspace(0, 1, len(P)), P)(np.linspace(0, 1, n)) if len(P) > 2 else P[0]+(P[1]-P[0])*np.linspace(0, 1, n)[:, None]; d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; v = []; a = np.cross(d[0], (.31, .2, .93))
    for j in range(n): a = a-(a@d[j])*d[j]; a /= np.linalg.norm(a); b = np.cross(d[j], a); v += [c[j]+(a*math.cos(w)+b*math.sin(w))*r for w in np.arange(14)/14*6.2832]
    ag('tup', v, [(j*14+i, j*14+(i+1) % 14, (j+1)*14+(i+1) % 14, (j+1)*14+i) for j in range(n-1) for i in range(14)], m); kure(c[0], r, m); kure(c[-1], r, m)
def donel(P, m, k=(0, 0, 0), kenar=48, olc=(1, 1, 1)):
    """(r, z) kesitini döndürerek kap yapar"""
    v = [(k[0]+r*math.cos(i/kenar*6.2832)*olc[0], k[1]+r*math.sin(i/kenar*6.2832)*olc[1], k[2]+z*olc[2]) for r, z in P for i in range(kenar)]; f = [(j*kenar+i, j*kenar+(i+1) % kenar, (j+1)*kenar+(i+1) % kenar, (j+1)*kenar+i) for j in range(len(P)-1) for i in range(kenar)]; return ag('donel', v, f, m, bol=1)

# ---- cevherler ----
def y_cevher1(f):
    c = tasma('c', 0x0494F0, 0x70F0FF); cevher((0, 0, 0), .62, 1.12, c, 6)
    for a, b in ((.6, .5), (2.9, .42), (4.4, .46)): cevher((math.cos(a)*.42, math.sin(a)*.42, -.42), .24, b, c, 5, (math.cos(a)*.8, math.sin(a)*.8, .8), kose=.012)
    don_(f, 'z', (-.62, .1))
def y_cevher2(f):
    c = tasma('c', 0xFF7A00, 0xFFE428); al = altn(); cevher((0, 0, .05), .8, 1.2, c, 8, us=.2)
    halka((0, 0, -.02), .84, .075, al)
    for i in range(4): a = i/4*6.2832; yaprak((math.cos(a)*.86, math.sin(a)*.86, -.05), (-math.cos(a)*.35, -math.sin(a)*.35, 1), (math.cos(a), math.sin(a), .2), .5, .13, al, .4, .0, 1, .3, .05, .4)
    don_(f, 'z', (-.62, .1))
def y_cevher3(f):
    c = tasma('c', 0x7A18E8, 0xF4B8FF); al = altn(); cevher((0, 0, 0), .86, 1.32, c, 6, us=.22)
    for i in range(6):
        a = i/6*6.2832; d = A((math.cos(a), math.sin(a), 0)); P = [d*.12+(0, 0, 1.38), d*.68+(0, 0, .62), d*.98+(0, 0, .12), d*.93+(0, 0, -.3), d*.12+(0, 0, -1.36)]
        for x, y in zip(P, P[1:]): tup([x, y], .055, al, 6)
        kure(d*.99+(0, 0, .1), .11, al); yaprak(d*1.0+(0, 0, .1), d*1+A((0, 0, .1)), (0, 0, 1), .42, .13, al, .5, 0, 1, .3, .05, .4)
    kure((0, 0, 1.42), .15, al); kure((0, 0, -1.4), .13, al); halka((0, 0, .1), .96, .055, al, n=48); don_(f, 'z', (-.62, .1))
def y_altin(f):
    al = altn(.14); ko = tem('ko', 0xC06A10, .7, .3, 0xFFC060, isi=.1, pury=.08, kir=.2); tq = tasma('tq', 0x0878D8, 0x80F0FF)
    silindir((0, 0, -.1), (0, 0, .1), 1.12, 1.12, al, 64, .04); silindir((0, 0, -.115), (0, 0, .115), .93, .93, ko, 64, .01)
    for s in (1, -1):
        halka((0, 0, s*.11), 1.03, .085, al)
        for i in range(24): a = i/24*6.2832; kure((math.cos(a)*1.03, math.sin(a)*1.03, s*.17), .045, al)
        b = lambda P, r: boynuz([(x*s, y, s*.14) for x, y in P], r, al, uc=(0, 0)); z = s*.13 # Göz işlemesi
        ust = [(-.68, .02), (-.35, .3), (.05, .36), (.42, .2), (.72, -.04)]; altc = [(-.68, .02), (-.3, -.17), (.08, -.2), (.42, -.08), (.72, -.04)]
        for P in (ust, altc):
            tup([(x*s, y, z) for x, y in P], .07, al)
        b([(-.7, .42), (-.3, .62), (.2, .62), (.72, .36)], .075); b([(-.12, -.2), (-.16, -.5), (-.3, -.72)], .075); b([(.12, -.2), (.3, -.55), (.62, -.62), (.6, -.4)], .075); kure((.0, .08, s*.12), .2, tq, (1, 1, .6)); halka((0, .08, s*.13), .21, .04, al, n=32)
    don_(f, 'y', (.62, 0))
def y_hurma(f):
    h = mat('h', 'nokta', puruz=.12, kat=1, ic=.25); y = tem('y', 0x38C048, 0, .3, 0xE0FFB0, isi=.14, koyu=.85); al = altn(); g = Govde(); u = nur('par', 0xFFD070, .8)
    for i, (x, yy, z) in enumerate(((-.48, .05, .0), (.48, .05, .0), (0, -.42, .3))): g.elips((x, yy, z), (.4, .66, .4), (0xE8640C, 0xF07810, 0xFF9A1C)[i], .02, (0, 0, (-.35, .35, 0)[i]))
    def sus(v, nn, c): c = c.copy(); t = np.clip((v[:, 1]+.75)/1.3, 0, 1)[:, None]; return c*(1.25*t+.38*(1-t))
    g.kur('g', h, ((-1.1, -1.3, -.6), (1.1, 1, .9)), 110, sus)
    for x, yy, z in ((-.42, .62, .12), (.42, .62, .12), (0, .22, .5)): halka((x, yy, z), .16, .07, al, (B*.8, 0, 0)); boynuz([(x, yy, z), (x*.6, .85, .4), (0, 1.0, .4)], .07, al, uc=(0, 0))
    for a, b in ((-1.0, .95), (-.5, 1.1), (0, 1.15), (.5, 1.1), (1.0, .95)): yaprak((0, .82, .42), (math.sin(a), math.cos(a)*.8, .3), (0, -.4, 1), b*.85, .15, y, .4, .35, 1.1, .4, .035, .35)
def y_matara(f):
    d = tem('d', 0xD8200E, 0, .3, 0xFFA070, isi=.12, kat=1, koyu=.85); al = altn(); mv = tasma('su', 0x0890F0, 0xA0F4FF); g = Govde().elips((0, -.35, 0), (.92, .82, .5), 0xFFFFFF, .3).boru((0, .2, 0), (.12, .72, .05), .42, .2, 0xFFFFFF, .3)
    g.kur('g', d, ((-1.2, -1.4, -.7), (1.2, 1.1, .7)), 110)
    for a in np.arange(26)/26*6.2832: # dikişler
        if not .9 < a < 2.2: kure((math.cos(a)*.93, -.35+math.sin(a)*.83, 0), .05, al, (1, 1, 1.5))
    silindir((.1, .62, .05), (.17, .95, .07), .25, .22, al, 32); halka((.17, .95, .07), .24, .06, al, (B, 0, -.2)); silindir((.17, .95, .07), (.2, 1.12, .08), .13, .15, mv, 24); halka((.09, .58, .05), .26, .055, al, (B, 0, -.2))
    boynuz([(-.75, .1, .15), (-1.05, .6, .2), (-.6, 1.05, .2), (-.02, .82, .12)], .085, al, uc=(0, 0))
    halka((0, -.35, .46), .4, .06, al, (-.1, 0, 0)); kure((0, -.35, .44), .33, mv, (1, 1, .55)); [yaprak((math.cos(a)*.42, -.35+math.sin(a)*.42, .44), (math.cos(a), math.sin(a), -.25), (0, 0, 1), .26, .08, al, .4, .1, 1, .3, .03, .3) for a in np.arange(8)/8*6.2832]
def y_miknatis(f):
    k = tem('k', 0xF01A18, .3, .2, 0xFFB090, isi=.14, kat=1, koyu=.85); al = altn(); g = tem('g', 0xD8E8FF, .8, .15, 0xFFFFFF, isi=.16, koyu=.9); s = oz('s', 0xF0FEFF, 0x60E8FF, 0x18A8FF); w = np.linspace(math.pi, 2*math.pi, 24); P = [(-.62, .35, 0)]+[(math.cos(a)*.62, -.25+math.sin(a)*.62, 0) for a in w]+[(.62, .35, 0)]
    v, F = [], []; P = A(P)
    for j, p in enumerate(P): # yuvarlatılmış kare kesit
        t = P[min(j+1, len(P)-1)]-P[max(j-1, 0)]; t /= np.linalg.norm(t); y = np.cross(t, (0, 0, 1))
        for i in range(24): a = i/24*6.2832; c, q = math.cos(a), math.sin(a); v.append(p+y*.3*abs(c)**.5*np.sign(c)+A((0, 0, .27*abs(q)**.5*np.sign(q))))
    F = [(j*24+i, j*24+(i+1) % 24, (j+1)*24+(i+1) % 24, (j+1)*24+i) for j in range(len(P)-1) for i in range(24)]+[tuple(range(24))[::-1], tuple(range(len(v)-24, len(v)))]; ag('u', v, F, k)
    for i in (-1, 1):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(i*.62, .58, 0)); o = bpy.context.object; o.scale = (.6, .5, .55); o.data.materials.append(g); b = o.modifiers.new('b', 'BEVEL'); b.width = .08; b.segments = 4; bpy.ops.object.transform_apply(scale=True, location=False, rotation=False)
        bpy.ops.mesh.primitive_cube_add(size=1, location=(i*.62, .3, 0)); o = bpy.context.object; o.scale = (.7, .14, .66); o.data.materials.append(al); b = o.modifiers.new('b', 'BEVEL'); b.width = .05; b.segments = 3; bpy.ops.object.transform_apply(scale=True, location=False, rotation=False)
        yildirim((i*.62, .85, .1), (i*.3, 1.22, .15), .04, s, 4+i, 4, .1); yildirim((i*.72, .85, .1), (i*1.0, 1.15, .15), .035, s, 9+i, 4, .08)
    tas((0, -.87, .24), .17, tasma('t', 0x0878D8, 0x80F0FF), al)
def y_bomba(f):
    k = tem('k', 0xC88A48, .2, .35, 0xFFE8B0, 0xFF7A10, 1.6, 1, koyu=.9); al = altn(); kr = oz('kr', 0xFFFFD8, 0xFFB818, 0xFF5A00); kure((0, -.12, 0), .92, k)
    for d in ((0, 0, 0), (B, 0, .0), (0, B, 0)): halka((0, -.12, 0), .93, .085, al, d)
    for i in (-1, 1): tas((i*.02*0, -.12, .9), .26, kr, al, (1, 1, .6)); yaprak((i*.3, -.12, .88), (i*1, 0, -.3), (0, 0, 1), .5, .14, al, .4, .3, 1, .3, .04, .4)
    for a in (.78, 2.36, 3.93, 5.5): d = A((math.cos(a), math.sin(a), .5)); diken([d*.75+(0, -.12, 0)], [d], [.5], [.16], tem('uc%d' % (a*10), 0xFFB428, .85, .17, 0xFFF6D0, koyu=.8), (0, 0), 8)
    silindir((0, .72, .1), (0, 1.0, .18), .28, .22, al, 32); boynuz([(0, 1.0, .18), (.12, 1.2, .3), (.36, 1.24, .3)], .08, mat('ip', 0x8A5A30, puruz=.7), halka=8, uc=(0, 0)); kure((.36, 1.24, .32), .15, kr); diken([(.36, 1.24, .32)]*7, [(math.cos(a), math.sin(a), .3) for a in np.arange(7)/7*6.28], [.36, .24]*3+[.3], [.05]*7, nur('kv', 0xFFC020, .95), (0, 0), 5)
def y_kalkan(f):
    al = altn(.12); lc = tem('lc', 0x1450E0, .4, .2, 0xBFD8FF, isi=.2, kat=1, koyu=.85); kz = tasma('kz', 0xE01808, 0xFFC080)
    S = [(0, 1.12), (.45, .98), (.95, 1.0), (.98, .3), (.82, -.35), (.45, -.9), (0, -1.28)]; yk = lambda x, y: .3*(1-(x*x+y*y*.7))
    def yuz(o, z, m, kl=.12):
        v, F = [], []; from scipy.interpolate import PchipInterpolator as Pc; k = A(S)*o; t = np.linspace(0, 1, len(k)); q = Pc(t, k)(np.linspace(0, 1, 40)); ol = np.r_[q, (q*(-1, 1))[::-1][1:-1]]; n = len(ol); Rn = np.linspace(0, 1, 14)
        for r in Rn: v += [(x*r, y*r, z+yk(x*r, y*r)) for x, y in ol]
        v += [(x, y, z+yk(x, y)-kl) for x, y in ol]; F = [(j*n+i, (j+1)*n+i, (j+1)*n+(i+1) % n, j*n+(i+1) % n) for j in range(14) for i in range(n)]; F.append(tuple(range(14*n, 15*n))); ag('k', v, F, m)
    yuz(1.0, 0, al, .16); yuz(.82, .045, lc); yuz(.34, .16, al)
    for i in range(12): a = i/12*6.2832; yaprak((math.cos(a)*.28, .05+math.sin(a)*.28, .42), (math.cos(a), math.sin(a), -.32), (0, 0, 1), .52 if i % 2 == 0 else .38, .1, al, .4, .15, 1, .3, .035, .5)
    tas((0, .05, .47), .24, kz, al, (1, 1, .7))
    for x, y in ((.8, .84), (.9, .25), (.66, -.5)): [kure((i*x, y, yk(x, y)+.03), .07, al) for i in (-1, 1)]
def y_sandik(f):
    od = tem('od', 0x9A3A14, .1, .35, 0xFFB070, isi=.14, koyu=.9); al = altn(.12); isk = nur('isk', 0xFFD040, .98); sc = tasma('sc', 0x0878D8, 0x80F0FF)
    def kutu(k, o, m, b=.04): bpy.ops.mesh.primitive_cube_add(size=1, location=k); q = bpy.context.object; q.scale = o; q.data.materials.append(m); bpy.ops.object.transform_apply(scale=True, location=False, rotation=False); w = q.modifiers.new('b', 'BEVEL'); w.width = b; w.segments = 3; return q
    kutu((0, 0, -.35), (2.0, 1.3, .8), od); kutu((0, 0, .08), (1.86, 1.16, .12), isk, .02)
    for x in (-.93, -.42, .42, .93): kutu((x, 0, -.35), (.2, 1.4, .88), al)
    kutu((0, 0, -.74), (2.12, 1.42, .12), al); kutu((0, 0, 0), (2.1, 1.4, .1), al)
    # kapak: yarım silindir, arkaya aralık
    e = D.objects.new('kap', None); bpy.context.scene.collection.objects.link(e); K = []
    def yarim(x0, x1, r, m): n = 24; v = [(x, -.0+r*1.0*math.cos(a), r*.8*math.sin(a)) for x in (x0, x1) for a in np.linspace(0, math.pi, n)]; F = [(i, i+1, n+i+1, n+i) for i in range(n-1)]+[tuple(range(n))[::-1], tuple(range(n, 2*n)), (0, n, 2*n-1, n-1)]; K.append(ag('y', v, F, m, kose=.03))
    yarim(-1.0, 1.0, .65, od); [yarim(x-.1, x+.1, .71, al) for x in (-.93, -.42, .42, .93)]
    for o in K: o.parent = e; o.location = (0, -.65, 0)
    e.location = (0, .65, .12); e.rotation_euler = (-.62, 0, 0)
    for x, y in ((-.62, -.35), (-.25, -.45), (.1, -.42), (.45, -.38), (.7, -.45), (-.8, -.5), (.28, -.5)): silindir((x, y-.12, .14), (x+.03, y-.12, .2), .17, .17, al, 20, .015)
    tas((0, -.73, -.1), .2, sc, al, (1, .6, 1)); yaprak((0, -.72, .08), (0, -.2, -1), (0, -1, 0), .62, .24, al, .3, 0, .8, .35, .06, .3); tas((0, -.8, -.14), .13, sc, al, (1, .6, 1))
    don_(0, 'z', (-.3, 0)); D.objects['don'].rotation_euler[2] = .3

# ---- düşman mermileri: koyu kenar + parlak pembe/beyaz öz, −y'ye gider ----
def _dm(): return dict(o=oz('dmo', 0xFFFFFF, 0xFFD0EC, 0xFF4AA4, 0xF01070, guc=1.0, us=.75), p=nur('dmp', 0xFF2E90, .95), b=nur('dmb', 0xFFF0F8, 1), k=tem('dmk', 0x7A1038, .3, .25, 0xFFA0C8, isi=.2, koyu=.8))
def _kontur(k, r, m, o=1.24): kure(A(k)-A((0, -.42, .91))*r*.7, r*o, m)  # kameraya göre arkada koyu çember
def _kab(L, r, m, n=6, y0=-.1, ac=.22, eks=0): # özü saran koyu kabuk plakaları
    for i in range(n): a = i/n*6.2832+eks; d = A((math.cos(a), 0, math.sin(a))); yaprak(d*r+(0, y0, 0), d*ac+A((0, 1, 0)), d, L, r*.62, m, .4, .12, 1, .3, .05, .3)
def dm_kum(f):
    m = _dm(); s = tem('s', 0xF0A038, .1, .35, 0xFFE8B0, isi=.25, koyu=.9); K = (0, -.45, 0); kure(K, .56, m['o']); _kontur(K, .56, m['k'])
    for i, (x, L) in enumerate(((-.42, 1.3), (0, 1.85), (.42, 1.45))): boynuz([(x, -.3, -.12), (x*1.35, .15, -.1), (x*.95, .45+L*.2, 0), (x*.3+.12, -.3+L, 0)], .27, s if i != 1 else m['k'], halka=3, uc=(0, 0)); boynuz([(x*.8, -.1, .25), (x*1.0, .3, .25), (x*.6, .2+L*.6, .2)], .12, s, uc=(0, 0))
    for x, y, r in ((-.72, .35, .11), (.75, .1, .13), (.5, 1.2, .1), (-.35, 1.25, .08)): cevher((x, y, 0), r, r*1.5, s, 5, (.4, 1, .3), kose=0)
def dm_diken(f):
    m = _dm(); al = tem('y', 0x3A8A48, 0, .35, 0xD8FFB0, isi=.12, koyu=.8); yaprak((0, 1.0, 0), (0, -1, 0), (0, 0, 1), 2.35, .3, m['k'], .5, 0, 1.1, .4, .08, .4); yaprak((0, .7, .16), (0, -1, 0), (0, 0, 1), 1.75, .17, m['p'], .5, 0, 1.1, .4, .05, 0); yaprak((0, .5, .24), (0, -1, 0), (0, 0, 1), 1.25, .08, m['b'], .5, 0, 1.1, .4, .04, 0)
    for i in (-1, 1):
        for y in (.1, .55, .95): yaprak((i*.18, y, 0), (i*1, .75, 0), (0, 0, 1), .62, .13, al if y > .3 else m['k'], .4, 0, 1, .3, .05, .4)
def dm_zehir(f):
    m = _dm(); ys = oz('ys', 0xFFFFFF, 0xD8FF70, 0x58E018, 0x1C8A10, guc=.95, us=.7); kd = tem('kd', 0x14502C, .2, .25, 0x90FFB0, isi=.3, kat=1); K = (0, -.42, 0); kure(K, .6, ys); _kontur(K, .6, kd); boynuz([(0, -.35, -.35), (.12, .5, -.2), (-.12, 1.4, 0)], .62, kd, uc=(0, 0)); boynuz([(0, -.1, .1), (.1, .5, .1), (-.08, 1.1, .1)], .4, ys, uc=(0, 0))
    kure((0, -.52, .46), .3, m['o'], (1, 1, .6))
    for x, y, r in ((.6, .5, .17), (-.6, .62, .14), (.38, 1.1, .11)): kure((x, y, .1), r, ys); _kontur((x, y, .1), r, kd, 1.35)
def dm_kor(f):
    m = _dm(); al = alevm('al', (0xFFF0A0, 0xFFA010, 0xFF4A00, 0xB01000), .3, 1.6, (0, -.4, 0), .85); kure((0, -.42, 0), .5, m['o']); _kontur((0, -.42, 0), .5, m['k']); ks = tem('ks', 0x5A3A50, .4, .25, 0xFFB0A0, 0xFF5A00, 2)
    for i in range(6): a = i/6*6.2832; d = A((math.cos(a), 0, math.sin(a))); yaprak(d*.3+(0, -.3, 0), d*.32+A((0, 1, 0)), d, 1.75-.35*(i % 2), .27, al, .4, .15, 1.1, .4, .04, .2)
    for i in range(5): a = i/5*6.2832+.3; d = A((math.cos(a), 0, math.sin(a))); yaprak(d*.42+(0, -.55, 0), d*.35+A((0, 1, 0)), d, .85, .24, ks, .5, .1, 1, .3, .06, .3)
def dm_buz(f):
    m = _dm(); b = tasma('b', 0x1070F0, 0xB0F0FF, .4); cevher((0, -.05, 0), .52, 1.35, b, 6, (0, -1, 0), us=.25); yaprak((0, .75, .36), (0, -1, -.06), (0, 0, 1), 1.75, .17, m['p'], .6, 0, 1.1, .4, .05, 0); yaprak((0, .5, .45), (0, -1, -.06), (0, 0, 1), 1.2, .08, m['b'], .6, 0, 1.1, .4, .05, 0)
    for i in (-1, 1): cevher((i*.45, .3, -.05), .23, .85, b, 5, (i*.4, -1, 0), kose=.012); cevher((i*.38, .95, -.05), .18, .6, b, 5, (i*.7, .7, 0), kose=.012); yaprak((i*.2, .9, -.2), (i*.45, -1, 0), (0, 0, 1), 1.7, .3, m['k'], .3, 0, 1, .4, .06, .3)
def dm_kemik(f):
    m = _dm(); k = tem('km', 0xF8E4BC, 0, .35, 0xFFFFFF, isi=.14, koyu=.9); g = Govde().boru((0, -.75, 0), (0, .75, 0), .2, .2, 0xFFFFFF, .15)
    for y in (-1, 1): [g.elips((i*.24, y*.9, 0), (.29, .3, .24), 0xFFFFFF, .1) for i in (-1, 1)]
    g.kur('g', k, ((-.7, -1.4, -.4), (.7, 1.4, .4)), 90)
    for y in (-.32, 0, .32): halka((0, y, 0), .25, .085, m['p'], (B, 0, 0), n=32)
    for i in (-1, 1): [yaprak((i*.18, y, 0), (i*1, -.8, 0), (0, 0, 1), .55, .14, m['k'], .4, 0, 1, .3, .06, .4) for y in (-.4, .35)]
    don_(0); D.objects['ust'].rotation_euler = (0, 0, .6)
def dm_simsek(f):
    m = _dm(); s = nur('s', 0xB050FF, .95); P = [(.15, 1.3), (-.35, .3), (.12, .3), (-.2, -1.35), (.42, -.02), (-.02, -.02), (.52, 1.05)]
    for o, z, mm, kl in ((1.42, -.12, m['k'], .1), (1.12, .0, m['p'], .08), (.66, .1, m['b'], .06)): c = A((.08, .1)); levha([tuple(c+(A(p)-c)*(o if o < 1 else 1)+(0, 0)) for p in P] if o <= 1 else [tuple(c+(A(p)-c)*(1+(o-1)*.55)+np.sign(A(p)-c)*(o-1)*.22) for p in P], z, kl, mm, .02, ayna=False)
    for i, (x, y) in enumerate(((-.62, .75), (.72, -.45), (-.6, -.55))): cevher((x, y, 0), .11, .24, m['p'], 4, (0, 1, 0), kose=0)
def dm_sargi(f):
    m = _dm(); k = tem('sr', 0xF4DCA8, 0, .6, 0xFFFFFF, isi=.2, koyu=.85); K = (0, -.5, 0); kure(K, .55, m['o']); _kontur(K, .55, m['k'], 1.32)
    for y, r, e in ((-.72, .5, .35), (-.3, .6, -.3), (.05, .48, .3)): halka((0, y, 0), r, .085, k, (B+e*.4, e, 0), (1, 1, 1.6))
    for j, (x, L, a) in enumerate(((-.28, 1.25, .02), (.02, 1.6, .02), (.3, 1.15, -.04))): P = A([(x+a*t*L+.11*math.sin(t*6+j*1.7), .05+t*L, .06*math.cos(t*5+j)) for t in np.linspace(0, 1, 9)]); [ag('serit', [tuple(p+(q*w*.17*(1-t**2.2)+q*.004, 0, z)) for p, t in zip(P, np.linspace(0, 1, 9)) for q, z in ((-1, 0), (1, 0), (1, .06), (-1, .06))], [(4*n+c, 4*n+(c+1) % 4, 4*n+4+(c+1) % 4, 4*n+4+c) for n in range(8) for c in range(4)]+[(3, 2, 1, 0), (32, 33, 34, 35)], mm).location.__setitem__(2, h) for w, mm, h in ((1, k, 0), (1.6, m['k'], -.08))]
_Y = lambda g=2.7, kare=1, egim=34, kay=(0, 0): dict(egim=egim, kare=kare, px=110, genis=g, kaydir=kay, ana=1.75, isik=((1, .6, .3), (.5, .7, 1)), ornek=48)
_M = lambda g=3.0, kay=(0, 0): dict(egim=25, kare=1, px=80, genis=g, kaydir=kay, ana=1.75, isik=((1, .5, .7), (.7, .5, 1)), ornek=48)
AYAR = {'y_cevher1': _Y(2.9, 8), 'y_cevher2': _Y(2.9, 8), 'y_cevher3': _Y(3.2, 8), 'y_altin': _Y(2.6, 8), 'y_hurma': _Y(2.8, kay=(0, .55)), 'y_matara': _Y(2.8), 'y_miknatis': _Y(2.8, kay=(0, .1)), 'y_bomba': _Y(3.0, kay=(0, .2)), 'y_kalkan': _Y(2.7), 'y_sandik': _Y(3.1, kay=(0, .1)),
        'dm_kum': _M(3.0, (0, .3)), 'dm_diken': _M(3.0, (0, -.05)), 'dm_zehir': _M(2.8, (0, .2)), 'dm_kor': _M(2.9, (0, .3)), 'dm_buz': _M(3.1), 'dm_kemik': _M(3.0), 'dm_simsek': _M(3.4), 'dm_sargi': _M(3.0, (0, .3))}
