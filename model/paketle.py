"""/opt/b3d/son basımlarını kırpar, ekrandaki boyuna indirir, KizilKum/Gorsel/ içine WebP + gorsel.json yazar. Boylar: eski vektör ölçüleri (olcu.txt) × kat."""
import json, glob, os, sys, math; from PIL import Image, ImageFilter, ImageEnhance
B = os.path.dirname(os.path.abspath(__file__)); H = B+'/../KizilKum/Gorsel/'; S = '/opt/b3d/son/'; os.makedirs(H, exist_ok=True)
eski = {l.split()[0]: tuple(map(float, l.split()[1:3])) for l in open(B+'/olcu.txt') if l[0] != 'r' and l[:2] != 'n '}
KAT = {'d': 1.42, 'g': 1.22, 'y': 1.22, 'dm': 1.02, 't': 1.18, 'te': 1.18, 'b': 1.04}
OZEL = {'e_halka': 78, 'e_parlama': 84, 'e_kivilcim': 7, 'e_parilti': 26, 'e_alevParca': 19, 'e_damla': 9, 'e_kum': 7, 'e_yildirimUc': 34, 'e_duman': 46, 'e_tasParca': 15, 'e_kemikParca': 14, 'e_buzKirik': 13, 'e_cam': 14, 'm_fuze': 22, 'm_hilal': 58, 'm_testere': 46, 'm_cam': 34, 'm_sahin': 40, 'dm_kum': 26, 'dm_diken': 22, 'dm_kemik': 28, 'dm_sargi': 28, 'y_altin': 20, 't_cit': 40}
tablo = {}; top = 0
if os.path.exists(H+'gorsel.json') and '--ek' in sys.argv: tablo = json.load(open(H+'gorsel.json'))
def yaz(ad, im, kal): global top; im.save(H+ad+'.webp', quality=kal, alpha_quality=92, method=4); top += os.path.getsize(H+ad+'.webp')
for f in sorted(glob.glob(S+'*.png')):
    ad = os.path.basename(f)[:-4]; on = ad.split('_')[0]
    if ad == 'simge' or not os.path.exists(S+ad+'.json'): continue
    j = json.load(open(S+ad+'.json')); im = Image.open(f).convert('RGBA'); n = j['kare']; w = im.width//n; h = im.height; K = [im.crop((i*w, 0, i*w+w, h)) for i in range(n)]
    if ad == 'd_iskelet':  # külah gibi duran hortum aşağı doğru toza erir
        r = Image.new('L', (w, h)); r.putdata([int(255*min(max((.93-y/h)/.36, 0), 1)**.8) for y in range(h) for _ in range(w)]); K = [Image.composite(x, Image.new('RGBA', x.size, (214, 160, 98, 0)), r) for x in K]
    if 'pt' in j: pw, ph = j['pt']
    else:  # görünür alana kırp (yatayda ortalı)
        k = [x.getchannel('A').point(lambda v: 255 if v > 10 else 0).getbbox() or (0, 0, w, h) for x in K]; g = max(max(w/2-b[0], b[2]-w/2) for b in k); k0 = (int(max(w/2-g-1, 0)), max(min(b[1] for b in k)-1, 0), int(min(w/2+g+1, w)), min(max(b[3] for b in k)+1, h)); K = [x.crop(k0) for x in K]; w, h = K[0].size; pw, ph = w, h
        if on in KAT and ad in eski: e = eski[ad]; o = KAT[on]*math.sqrt(e[0]*e[1]/(w*h)) if on != 'b' else KAT[on]*min(e[0]/w, 250/h); pw, ph = w*o, h*o
        elif on in ('si', 'k'): pw, ph = w/2, h/2
    if ad in OZEL: ph *= OZEL[ad]/pw; pw = OZEL[ad]
    ek = 2.0 if on not in ('si', 'k') else 2.2; W = min(round(pw*ek), w) if 'pt' not in j or ad in OZEL else min(round(pw*2), w); Hh = max(round(W*h/w), 1)
    if (W, Hh) != (w, h): K = [x.resize((W, Hh), Image.LANCZOS) for x in K]
    y = Image.new('RGBA', (W*n, Hh)); [y.paste(x, (i*W, 0)) for i, x in enumerate(K)]; yaz(ad, y, 88 if on in ('b', 'd', 'g', 'si', 'k') else 84); tablo[ad] = dict(kare=n, w=round(pw, 1), h=round(ph, 1), **({'isik': True} if j.get('isik') else {}))
KIS = {'kanyon': (.95, 1.05), 'vaha': (.85, .85), 'cam': (.85, .92), 'firtina': (.85, .78), 'gece': (.85, .80)}  # doygunluk, parlaklık: yaratıklar öne çıksın
TEPE = [int(v if v < 105 else 105 + (v - 105) * .45) for v in range(256)] * 3  # parlak noktalar mermi sanılmasın
for f in sorted(glob.glob(S+'z_*.jpg')):
    ad = os.path.basename(f)[:-4]; im = Image.open(f).convert('RGB'); d, p = KIS.get(ad[2:], (.88, .82))
    if im.width > 1000: im = im.resize((1000, round(im.height*1000/im.width)), Image.LANCZOS)
    im = ImageEnhance.Brightness(ImageEnhance.Color(im).enhance(d)).enhance(p); g = Image.new('RGB', (im.width, im.height+16)); g.paste(im.crop((0, im.height-8, im.width, im.height)), (0, 0)); g.paste(im, (0, 8)); g.paste(im.crop((0, 0, im.width, 8)), (0, im.height+8)); im = g.point(TEPE).filter(ImageFilter.GaussianBlur(.7)).crop((0, 8, im.width, im.height+8))
    im.save(H+ad+'.jpg', quality=86); top += os.path.getsize(H+ad+'.jpg'); tablo[ad] = dict(kare=1, w=428, h=round(428*im.height/im.width, 1))
if os.path.exists(S+'bulut.png'): im = Image.open(S+'bulut.png').convert('RGBA'); im = im.resize((460, round(460*im.height/im.width))); yaz('bulut', im, 80); tablo['bulut'] = dict(kare=1, w=460, h=im.height)
json.dump(tablo, open(H+'gorsel.json', 'w'), sort_keys=True, separators=(',', ':')); print(len(tablo), 'görsel', top//1024, 'KB', sorted(set(eski)-set(tablo)))
