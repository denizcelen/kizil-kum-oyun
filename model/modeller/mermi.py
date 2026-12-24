from kit import *
_e = dict(kare=1, px=150, egim=22, ana=2.4, ornek=48)
AYAR = {'m_fuze': dict(_e, genis=4.2), 'm_hilal': dict(_e, genis=3), 'm_testere': dict(_e, genis=2.7, egim=8), 'm_cam': dict(_e, genis=2.5), 'm_sahin': dict(_e, genis=3.4), 'e_tasParca': dict(_e, genis=2.3, kare=3, px=64), 'e_kemikParca': dict(_e, genis=2.3, kare=3, px=64), 'e_buzKirik': dict(_e, genis=2.3, kare=3, px=64), 'e_cam': dict(_e, genis=2.3, kare=3, px=64)}
def m_fuze(f):
    m = malzeme(); govdele([(-1.5, 0, .2, .2), (-1.2, 0, .34, .34), (.5, 0, .32, .32), (1.0, 0, .24, .24)], m['celik'], us=2); govdele([(.9, 0, .28, .28), (1.3, 0, .2, .2), (1.75, 0, .02, .02)], m['kizil'], us=2)
    for y in (-1.1, -.2, .75): silindir((0, y, 0), (0, y+.16, 0), .37, .37, m['altin'], 32)
    for a in (0, 1.57, 3.14, 4.71): yaprak((math.cos(a)*.2, -.7, math.sin(a)*.2), (math.cos(a)*.8, -1, math.sin(a)*.8), (math.sin(a), 0, -math.cos(a)), 1.15, .3, m['altin'], .1, 0, 1, .4, .06, .1)
    silindir((0, -1.6, 0), (0, -1.4, 0), .24, .2, m['bronz']); silindir((0, -1.62, 0), (0, -1.58, 0), .19, .19, nur('a', 0xFFB040))
def m_hilal(f):
    v = []; N = 40
    for r0, dy, z in ((1.25, 0, 0), (1.02, -.48, 0)):
        for i in range(N): a = math.radians(-8+196*i/(N-1)); v.append((r0*math.cos(a)*(1 if dy == 0 else 1.18), r0*math.sin(a)+dy, 0))
    for i in range(N): p, q = np.array(v[i]), np.array(v[N+i]); v.append(tuple((p+q)/2+np.array([0, 0, .22*math.sin(math.pi*i/(N-1))])))
    f2 = [(i, i+1, 2*N+i+1, 2*N+i) for i in range(N-1)]+[(2*N+i, 2*N+i+1, N+i+1, N+i) for i in range(N-1)]; o = ag('h', v, f2, malzeme()['altin']); q = o.modifiers.new('k', 'SOLIDIFY'); q.thickness = .08
def m_testere(f):
    m = malzeme()
    for i in range(12): a = i*math.pi/6; yaprak((math.cos(a)*.72, math.sin(a)*.72, 0), (math.cos(a+.75), math.sin(a+.75), 0), (0, 0, 1), .62, .2, m['celik'], .3, 0, 1, .3, .06, .3)
    silindir((0, 0, -.1), (0, 0, .1), .85, .85, m['bronz'], 48); silindir((0, 0, .1), (0, 0, .17), .55, .5, m['obs'], 32); silindir((0, 0, .1), (0, 0, .24), .22, .16, m['altin'], 24)
    for i in range(6): a = i*math.pi/3; kure((math.cos(a)*.69, math.sin(a)*.69, .12), .07, m['altin'])
def m_cam(f):
    kure((0, 0, 0), .8, cam('c', 0x10B8C8, .35)); kure((0, 0, 0), .42, nur('n', 0x20F0E0)); m = malzeme()
    for a in (0, 60, 120): bpy.ops.mesh.primitive_torus_add(major_radius=.86, minor_radius=.055, rotation=(math.pi/2, 0, math.radians(a))); bpy.context.object.data.materials.append(m['altin']); bpy.ops.object.shade_smooth()
    silindir((0, .8, 0), (0, 1.05, 0), .2, .16, m['altin'])
def m_sahin(f):
    m = malzeme(); govdele([(-.7, 0, .1, .08), (-.2, 0, .24, .2), (.4, 0, .2, .18), (.8, 0, .13, .13), (1.1, -.05, .02, .02)], m['altin'], us=2)
    for i in (-1, 1):
        for j in range(6): yaprak((i*(.12+.16*j), .3-.03*j, .05), (i*(.45+.16*j), -.75+.12*j, 0), (0, 0, 1), 1.05-.05*j, .14, m['altin'] if j % 2 else m['bronz'], .25, .05, 1.1, .5, .04, .3)
        yaprak((i*.1, .35, .1), (i*1, .12, .05), (0, 0, 1), 1.4, .17, m['altin'], .3, .05, 1.1, .3, .05, .3); yaprak((i*.04, -.5, .05), (i*.3, -1, 0), (0, 0, 1), .6, .12, m['bronz'], .2, 0, 1, .5, .03, .2)
def _p(f, mm, s): q = np.random.default_rng(int(f*3+.5)+s); a = f*6.28; yaprak((-.75*math.cos(a), -.75*math.sin(a), 0), (math.cos(a), math.sin(a), .3), (.4, -.3, 1), 1.6, .45+.15*q.random(), mm, .6, .25*q.random(), .6, .25, .2, .5, tirtik=3+int(3*q.random()))
def e_tasParca(f): _p(f, malzeme()['obs'], 1)
def e_kemikParca(f): _p(f, malzeme()['kemik'], 5)
def e_buzKirik(f): _p(f, cam('b', 0x60B8FF, .35), 9)
def e_cam(f): _p(f, cam('b', 0x20D8C8, .35), 13)
