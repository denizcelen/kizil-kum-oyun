"""Uygulama simgesi: kızıl-mor gece, güneş önünde kameraya süzülen kanatlı Anubis. python modeller/uygulama.py [px] [örnek] → /opt/b3d/son/simge.png"""
import sys, os; sys.path[:0] = [os.path.dirname(os.path.dirname(os.path.abspath(__file__))), os.path.dirname(os.path.abspath(__file__))]
from simge import *; from PIL import Image; from scipy.ndimage import gaussian_filter as gf
PX = int(sys.argv[1]) if len(sys.argv) > 1 else 1024; SN = int(sys.argv[2]) if len(sys.argv) > 2 else 64; HAM = f'/tmp/uyg_{os.getpid()}.png'
s = sahne(PX, 4.6, EG, SN); s.render.threads_mode = 'FIXED'; s.render.threads = 3; dramatik((1, .40, .10), (.55, .42, 1), ana=2.0); m = M(); q = np.random.default_rng(6)
ob = temiz(zirh('ub', 0x40305E, .5, .2, 0xF0DCFF, 0xFF5A08, 1.7, 1), .2); al, ak = temiz(zirh('ual', 0xFF9C1C, 1, .24, 0xFFF0B8), .1), temiz(zirh('uak', 0xE0701C, 1, .28, 0xFFD890), .15); gu = nur('tuy', 0xFF7A10)
def kafa():  # iri çakal maskesi, yerel düzlemde, bize bakar
    yaprak((0, .62, .3), (0, -1, .30), (0, .35, 1), 2.02, .5, ob, .6, .10, .8, .28, .07, .3)                       # alın-burun
    yaprak((0, .74, .43), (0, -1, .30), (0, .35, 1), 1.72, .15, al, .55, .10, 1, .28, .06, .5)
    yaprak((0, -.98, .86), (0, -1, -.12), (0, -.2, 1), .34, .2, m['ob'], .7, .2, .8, .35, .07, .2)                   # burun ucu
    yaprak((0, -.55, .3), (0, -1, .02), (0, -.1, 1), 1.0, .24, ak, .5, .0, .8, .3, .06, .4)                          # çene
    for i in (-1, 1):
        yaprak((i*.36, .42, .18), (i*-.10, -1, .22), (i*.75, .1, 1), 1.62, .34, ob, .45, .06, .9, .25, .06, .15)      # yanak
        yaprak((i*.62, .35, .02), (i*.22, -1, .05), (i*.8, 0, 1), 1.45, .24, al, .45, .05, 1, .3, .06, .4); yaprak((i*.78, .35, -.1), (i*.42, -1, .0), (i*.8, 0, 1), 1.2, .22, ob, .45, .05, 1, .3, .06, .3)
        yaprak((i*.36, .62, .12), (i*.30, 1, .02), (i*.12, -.1, 1), 1.72, .40, ob, -.35, -.02, .9, .3, .08, 0); yaprak((i*.37, .66, .17), (i*.30, 1, .02), (i*.12, -.1, 1), 1.4, .22, al, -.25, -.02, .9, .3, .05, 0); yaprak((i*.375, .72, .24), (i*.30, 1, .02), (i*.12, -.1, 1), 1.1, .1, gu, -.2, -.02, .9, .3, .03, 0)
        yaprak((i*.09, .31, .88), (i*1, .56, -.22), (0, .1, 1), 1.12, .15, al, .55, .12, 1, .3, .08, .4)              # kaş
        gozy((i*.40, .17, .60), (i*.30, -.02, 1), .215, 0xE88A00, 0x8A4A18, acik=1.55, bebek='dikey', egim=.42, boy=(1.3, .95), alt=1.15)
        yaprak((i*.66, .22, .50), (i*1, .10, -.45), (i*.4, 0, 1), .62, .07, al, .5, .1, 1, .25, .05, .3); yaprak((i*.42, -.06, .66), (i*.42, -1, .02), (i*.4, 0, 1), .62, .065, al, .5, .1, 1, .25, .05, .3)  # sürme
        for j in range(2): boynuz([(i*(.13+.13*j), -.98+.14*j, .74-.1*j), (i*(.14+.13*j), -1.2+.14*j, .78-.1*j), (i*(.12+.12*j), -1.38+.2*j, .74-.1*j)], .055, m['dis'], uc=(0xF0DDB4, 0xFFFFFF))
    kristal((0, .72, .66), (0, 1, -.1), .52, .14, nur('tas', 0xFF5010), 4, (.45, .5), 1); halka((0, .98, .60), .2, .05, al, olc=(.85, 1.35, 1))
def kanatlar():
    for i in (-1, 1):
        kanat(i, (i*.5, -.1, -.9), ((9, 2.0, .24, ob), (8, 1.45, .23, m['ob']), (7, .98, .2, al), (6, .6, .18, m['ob'])), -.95, 1.02, .85, .55, .05)
        for j in range(8): t = j/7; a = -.9+1.85*t; u = min(t*1.35, 1); d = A((i*math.cos(a), math.sin(a), .1)); yaprak(A((i*.5+i*.85*u, -.1+.55*u, -.66))+d*(.55+.62*math.sin(t*pi*.62+.25)), d, (0, 0, 1), .6, .05, gu, .2, .05, 1, .4, .03, 0)
        boynuz([(i*.5, -.15, -.35), (i*1.0, .32, -.2), (i*1.5, .62, -.2), (i*1.85, 1.15, -.25)], .17, m['boynuz'], halka=9, uc=(0xD08A38, 0xFFF0C0))
grup(kafa, k=(0, -.22, .5), s=1.03); grup(kanatlar, k=(0, -.15, 0), s=.93)
lamba((0, 1.1, 2.4), 26, 0xFFB060, .5); lamba((-1.2, -1.6, 1.8), 18, 0xFF5020, .3); lamba((1.4, -1.5, 1.8), 12, 0xB060FF, .3); bitir((0, 0, 0), 1, (0, 0, 0)); bas(HAM)
# ---- gök, güneş, kumullar, kor (doğrusal ışıkta birleştir) ----
im = np.asarray(Image.open(HAM).convert('RGBA')).astype('f')/255; os.remove(HAM); a = im[..., 3:]; f = im[..., :3]**2.2; y, x = np.mgrid[0:PX, 0:PX]/PX; H = lambda h: A(hx(h))[None, None]
t = y[..., None]; durak = [(0, 0x1A0A3C), (.35, 0x4A1258), (.62, 0xA81E3C), (.8, 0xF0581C), (1, 0xFF9A30)]; g = np.stack([np.interp(y, [p for p, _ in durak], [hx(h)[c] for _, h in durak]) for c in range(3)], -1)
cx, cy, R = .5, .43, .335; r = np.hypot(x-cx, y-cy); ac = np.arctan2(y-cy, x-cx); isin = (.5+.5*np.sin(ac*18+.4*np.sin(ac*5)))**3
g += H(0xFF5A18)*(1.1*np.exp(-np.maximum(r-R, 0)/.10)+.42*isin*np.exp(-np.maximum(r-R, 0)/.22))[..., None]
di = np.clip((R-r)*PX/2, 0, 1)[..., None]; gun = H(0xFFE48A)*(1-np.clip((y-cy+R)/(2*R), 0, 1))[..., None]+H(0xFF5410)*np.clip((y-cy+R)/(2*R), 0, 1)[..., None]; g = g*(1-di)+gun*1.05*di
yl = q.uniform(0, 1, (90, 3)); 
for u, v, w in yl:
    if v < .5 and np.hypot(u-cx, v-cy) > R+.05: g += (H(0xFFE8FF)*(.9*w)*np.exp(-((x-u)**2+(y-v)**2)/(.0012+.0014*w)**2)[..., None])
for j, (y0, h, k) in enumerate(((.80, .05, 0x8A1E3A), (.87, .045, 0x4E1040), (.945, .03, 0x220828))):
    s_ = y0+h*np.sin(x*(5+j*2)+j*2.1)+h*.4*np.sin(x*13+j); d = y-s_; z = np.clip(d*PX/1.5, 0, 1)[..., None]; kn = np.exp(-np.maximum(d, 0)/.012)[..., None]*z; g = g*(1-z)+H(k)*z+H(0xFF9A40)*kn*(.9-.25*j)
golge = gf(a[..., 0], PX*.02)[..., None]; g = g*(1-.42*golge*(1-a)); o = g*(1-a)+f*a/np.maximum(1, 1)
kor = np.zeros((PX, PX), 'f')
for _ in range(60):
    u, v, w = q.uniform(0, 1), q.uniform(.05, 1), q.uniform(.0015, .0055)
    if abs(u-.5) < .24 and v < .85: continue
    kor += np.exp(-(((x-u)*1.0+(y-v)*.5)**2+((y-v)*.55)**2)/w**2)
o += H(0xFFA030)*(kor*1.6)[..., None]; par = np.clip(o-.62, 0, 2); o += sum(k*np.stack([gf(par[..., c], PX*b) for c in range(3)], -1) for b, k in ((.006, .35), (.02, .35), (.06, .30)))
o *= (1-.38*np.clip((np.hypot(x-.5, y-.5)-.42)/.3, 0, 1)**1.5)[..., None]; lum = o.max(-1, keepdims=True); o = o/np.maximum(1, lum**.55); o = np.clip(o, 0, 1)**(1/2.2); o = np.clip(o+(o-o.mean(-1, keepdims=True))*.10, 0, 1)
Image.fromarray((o*255+.5).astype('u1'), 'RGB').save('/opt/b3d/son/simge.png' if PX == 1024 else '/opt/b3d/on/simge_on.png'); print('simge', PX)
