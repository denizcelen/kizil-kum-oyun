"""Hacimli ama boyanmış patlama/duman: 3B yoğunluk + sıcaklık alanı, ışık gölgesi, önden arkaya birleştirme. patlama.py <ad…>"""
import numpy as np, json, sys; from PIL import Image; from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc, zoom
N = 150; L = 1.5; e = np.linspace(-L, L, N, dtype='f'); Z, Y, X = np.meshgrid(e, e, e, indexing='ij')  # z: bize doğru, y: aşağı
hx = lambda h: np.array([(h>>16&255)/255, (h>>8&255)/255, (h&255)/255])
ISI = [(0, 0x35204A), (.14, 0x5A2440), (.28, 0xB01A28), (.44, 0xF2400C), (.62, 0xFF8C10), (.80, 0xFFD23C), (1, 0xFFF9DC)]
sm = lambda x, a, b: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
def dok(t):  # dikişsiz 3B gürültü
    w = np.random.default_rng(t); z = 0
    for s, g in ((1.6, .5), (3.2, .3), (6.4, .2)): a = gf(w.normal(size=(96,)*3).astype('f'), 9.6/s*1.2, mode='wrap'); z = z+a/a.std()*g
    return z/z.std()
def al(G, k, kay): return mc(G, [(Z*k*16+kay[0]) % 96, (Y*k*16+kay[1]) % 96, (X*k*16+kay[2]) % 96], order=1, mode='wrap')
def kare(t, tohum, duman=False):
    w = np.random.default_rng(tohum); G = GUR[tohum]; M = 22; i = np.arange(M)+.5; q = 1-2*i/M; f = i*2.39996+w.uniform(0, 6.28); r = np.sqrt(1-q*q); D = np.c_[q*.7, r*np.sin(f), r*np.cos(f)]+w.normal(0, .14, (M, 3)); b = w.uniform(.7, 1.3, M); hz = w.uniform(.65, 1.2, M)
    g = 1-(1-t)**3; C = D*((.16+.82*g)*hz)[:, None]; C[:, 1] -= .10*t; R = b*(.20+.25*g)
    d = np.linalg.norm(np.stack([Z, Y, X], -1), axis=-1)-(.34+.42*g) if not duman else np.full(X.shape, 9., 'f')
    for c, q in zip(C, R): a = np.sqrt((Z-c[0])**2+(Y-c[1])**2+(X-c[2])**2)-q; h = np.clip(.5+.5*(a-d)/.10, 0, 1); d = a*(1-h)+d*h-.10*h*(1-h)
    n1 = al(G, 1.0, (0, 30*t, 0)); n2 = al(G, 2.3, (40, 60*t, 9)); d = d+.085*n1*(.6+g)+.045*n2
    if t > .3: u = (t-.3)/.7; d = np.maximum(d, .16*(al(G, .8, (11, 40*t, 70))+.35*n2-2.4+3.9*u**.8))
    ro = sm(-d, -.012, .075)*(1 if t < .5 else 1-.75*((t-.5)/.5)**1.5)
    rr = np.sqrt(X*X+Y*Y+Z*Z); T = 1.30-1.75*t**.8-.34*rr/(.5+.6*g)+.20*n1+.12*n2+.9*np.clip(-d, 0, .3)*(1-t)*1.6-.10*Y if not duman else np.zeros(X.shape)
    T = np.clip(T, 0, 1); T = np.where(T > .1, .55*T+.45*np.round(T*5)/5, T)  # hafif kademeli boya
    # ışık: sol-üst-önden; eğik birikim
    S = np.zeros(ro.shape, 'f'); A = np.zeros((N, N), 'f'); dx = e[1]-e[0]
    for k in range(N-1, -1, -1): S[k] = A; A = np.roll(np.roll(A+ro[k]*dx*4.2, 1, 0), 1, 1)*.995
    isik = np.exp(-S); kenar = np.exp(-np.cumsum(ro, axis=1)[:, ::1]*dx*3.0); x = [i[0] for i in ISI]; cc = np.array([hx(i[1]) for i in ISI]); renk = np.stack([np.interp(T, x, cc[:, i]) for i in range(3)], -1)
    if duman: renk = np.ones(X.shape+(3,))*hx(0xCFC4D8)
    yan = sm(T, .12, .42); C3 = renk*((.34+.95*isik+.25*kenar)[..., None]*(1-yan[..., None])+yan[..., None]*(1.02+.12*isik[..., None])); C3 = C3+(1-yan)[..., None]*kenar[..., None]*isik[..., None]*np.array([.16, .10, .20])
    al_ = 1-np.exp(-ro*dx*30); im = np.zeros((N, N, 3)); gec = np.ones((N, N))
    for k in range(N-1, -1, -1): im += (gec*al_[k])[..., None]*C3[k]; gec *= 1-al_[k]
    a = 1-gec; im = im/np.maximum(a, 1e-3)[..., None]
    par = gf(a*np.clip(T.max(0)-.35, 0, 1), 7)*.55*(not duman); o = a+par*(1-a); im = (im*a[..., None]+hx(0xFF5A10)*(par*(1-a))[..., None])/np.maximum(o, 1e-3)[..., None]
    c = np.clip((1.5-np.hypot(X[0], Y[0]))*8, 0, 1); return np.dstack([np.clip(im, 0, 1), np.clip(o, 0, 1)*c])
AD = {'e_patlama': (4, 13, 230, 132), 'e_patlama2': (21, 13, 230, 132), 'e_duman': (40, 4, 130, 66)}
for ad in sys.argv[1:] or AD:
    th, n, px, pt = AD[ad]; K = []
    for i in range(n):
        if ad == 'e_duman': GUR = {th+i: dok(th+i)}; k = kare(.34, th+i, True)
        else: GUR = {th: globals().get('GUR', {}).get(th) if i else dok(th)}; k = kare(.02+.98*(i/(n-1))**1.15*.97, th)
        K.append(np.asarray(Image.fromarray((k*255).astype('u1')).resize((px, px), Image.LANCZOS)))
    Image.fromarray(np.hstack(K)).save(f'/opt/b3d/son/{ad}.png', optimize=True); json.dump(dict(kare=n, w=px, h=px, pt=[pt, pt], isik=False), open(f'/opt/b3d/son/{ad}.json', 'w')); print(ad, 'son')
