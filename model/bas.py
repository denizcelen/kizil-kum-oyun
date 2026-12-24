"""bas.py <modül> <ad…> [--hizli]
--hizli: tek kare 480 px → /opt/b3d/on/<ad>.png (koyu zeminli). Yoksa bütün kareler → /opt/b3d/son/<ad>.png (yan yana) + <ad>.json"""
import sys, os, json, fcntl, time, importlib; sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.abspath(__file__))+'/modeller']
from kit import *; from PIL import Image
def sira():  # makinede en çok 3 basım aynı anda
    while True:
        for i in range(3):
            f = open(f'/tmp/basim{i}.lock', 'w')
            try: fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB); return f
            except OSError: f.close()
        time.sleep(.4)
hizli = '--hizli' in sys.argv; hizli and os.nice(6); mod = importlib.import_module(sys.argv[1]); os.makedirs('/opt/b3d/on', exist_ok=True); os.makedirs('/opt/b3d/son', exist_ok=True)
for ad in [a for a in sys.argv[2:] if a[0] != '-'] or list(mod.AYAR):
    a = dict(genis=4.7, egim=40, kaydir=(0, 0), kare=6, px=200, ana=2.0, isik=((1, .42, .12), (.35, .62, 1)), ornek=36); a.update(mod.AYAR[ad]); a.update(dict(px=620, kare=4, ornek=20) if ad[:2] == 'b_' else dict(px=min(a['px'], 175), ornek=min(a['ornek'], 24), kare=min(a['kare'], 4 if ad[0] == 'd' else 5)) if ad[:2] in ('d_', 'g_') else dict(ornek=min(a['ornek'], 32))); n = 1 if hizli else a['kare']; px = 340 if hizli else a['px']; K = []
    i = 0; dar = 0
    while i < n:
        s = sahne(px, a['genis'], a['egim'], 14 if hizli else a['ornek'], kaydir=a['kaydir']); s.render.threads_mode = 'FIXED'; s.render.threads = 2 if hizli else int(os.environ.get('IP', 1)); dramatik(*a['isik'], ana=a['ana']); getattr(mod, ad)(i/a['kare']); L = sira() if hizli else None; y = f'/tmp/b_{os.getpid()}.png'; bas(y); L and L.close(); k = Image.open(y).convert('RGBA').copy()
        t = k.getchannel('A').point(lambda v: 255 if v > 25 else 0).getbbox() or (9, 9, 10, 10)
        if not hizli and dar < 3 and min(t[0], t[1], px-t[2], px-t[3]) < 1: a['genis'] *= 1.1; dar += 1; K = []; i = 0; continue  # kadraja sığmadı: geri çekil, baştan
        K.append(k); i += 1
    if hizli: z = Image.new('RGBA', K[0].size, (38, 24, 58, 255)); z.alpha_composite(K[0]); z.convert('RGB').save(f'/opt/b3d/on/{ad}.png'); k = K[0].getbbox(); print(ad, 'tamam', 'KENARA TASIYOR' if min(k[0], k[1], px-k[2], px-k[3]) < 2 else ''); continue
    b = [k.getbbox() or (0, 0, 1, 1) for k in K]; b = (min(x[0] for x in b), min(x[1] for x in b), max(x[2] for x in b), max(x[3] for x in b)); c = px/2; g = max(c-b[0], b[2]-c)+2; k0 = (max(int(c-g), 0), max(b[1]-2, 0), min(int(c+g), px), min(b[3]+2, px)); w, h = k0[2]-k0[0], k0[3]-k0[1]; im = Image.new('RGBA', (w*n, h))
    for i, k in enumerate(K): im.paste(k.crop(k0), (i*w, 0))
    im.save(f'/opt/b3d/son/{ad}.png', optimize=True); json.dump(dict(kare=n, w=w, h=h, px=px, genis=a['genis']), open(f'/opt/b3d/son/{ad}.json', 'w')); print(ad, 'son', n, w, h)
