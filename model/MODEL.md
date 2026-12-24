# Kızıl Kum — 3D model sözleşmesi
**Sanat dili (Deniz onaylı yön):** Diablo/Hades karanlığı + Chicken Invaders canlılığı. Kadim Mısır/çöl kalıntısı: obsidyen ve bronz/altın **zırh plakaları**, kemik maskeler, plaka aralarından sızan kor, dar parlayan gözler, bıçak gibi sivri silüet. KESİNLİKLE YOK: yuvarlak oyuncak gövde, boncuk göz, kalın kaş, hamur/kukla (Wallace & Gromit) havası, böcek.
- Sahne koyu mor-lacivert gece çölü: model **aydınlık, doygun, kenarı parlak** olmalı; siyah leke olarak kaybolmamalı. 60–80 noktalık küçücük boyutta bile silüetinden tanınmalı: büyük baş/maske, abartılı tek özellik, az ama iri ayrıntı.
- Her şey **havada**: yaratıklar uçar/süzülür (kanat, kum girdabı, kopuk süzülen parça, sarmal). Yere basan duruş yok.
- Telifli karakter kopyalanmaz; üsluptan esinlenilir. Erişilebilirlik: türler renkle değil silüet ve parlaklıkla da ayrılmalı.
## Teknik
- `kit.py` (yalnız oku/kullan, DEĞİŞTİRME): `Govde` (yumuşak birleşen elips/boru + renk; `kur(ad, malzeme, (alt, üst), n)`; n≤140), `yaprak` (asıl araç: kavisli sivri zırh plakası), `boynuz`, `diken`, `silindir`, `levha`, `govdele`, `kure`, `goz`, `nur` (ışıyan), `cam`, `zirh`, `malzeme()`, `kil`. Örnekler: `ornek2.py`, `ornek3.py` (kirpi, kobra, gemi, ucan = istenen kalite).
- Eksen: x sağ, y ekranın üstü, z yukarı. **Düşman/boss −y'ye bakar, gemi +y'ye.** Kamera yukarıdan `egim`° eğik (40).
- Kendi dosyan `modeller/<modül>.py`: `from kit import *`; her model `def ad(f):` (f = 0..1 döngü evresi; sin(2πf) ile kanat çırpma, nefes, süzülme, kuyruk; ilk ve son kare birleşmeli) + `AYAR = {'ad': dict(genis=4.7, kaydir=(0,0), kare=6, px=200, isik=((kenar ışığı rengi 1), (kenar ışığı 2)))}`. Sahne/ışık/kamera kurma, `bas` çağırma: onu `bas.py` yapar. Rastgelelik sabit tohumlu olsun (kareler titremesin). Model kadrajın %80'ini doldursun, x=0 ortada, kenara taşmasın.
- Dene: `cd model && /opt/b3d/v/bin/python bas.py <modül> <ad> --hizli` → `/opt/b3d/on/<ad>.png`; birkaçını birlikte gör: `./yan.sh <scratch.png> ad1 ad2…` sonra Read ile BAK. Kötüyse düzelt (model başına en çok 3 tur). İyi olunca `--hizli`sız çalıştır → `/opt/b3d/son/`.
- Makine 4 çekirdek ve paylaşılıyor: aynı anda en çok 2 basım süreci çalıştır, modelleri `xargs -P 2` ile paralelle. Uzun beklemeyi arka planda yap.
- Commit/push YAPMA, başka dosyaya dokunma. Rapor: biten adlar, bakıp beğenmediklerin, dürüst eksikler.

## Düşman mermileri (`dmermi.py`)
Blender değil, numpy: `python dmermi.py [ad…]` (numpy, pillow, scipy yeter) → `paketle.py --ek`. Mermi neyden yapıldıysa öyle görünür (taş, kristal, damla, kemik…); ortak pembe top yok. Baş net ve tam çapada durur (`gorsel.json` `capa`), çünkü vuran yer orasıdır; kuyruk yumuşak ve zararsızdır. Oyuncunun turuncu mermisinden ve birbirinden silüetle ayrılır.

## Gözler: her türün KENDİ gözü (Deniz'in açık isteği: "hepsine aynı gözü verme, yalnız renk değiştirme")
Araçlar: `goz(k, yon, r, renk, kapak, acik, bebek, egim, boy, alt, iri)` · `yanan_goz` (kafatası/maske oyuğunda kor) · `tas_goz` (altın çerçeveli Mısır kakması). Renk, bebek, kapak kesimi, boy, sayı ve yerleşim türe göre DEĞİŞİR; göz yüzün tasarımının parçasıdır (yüz plakası onu çerçeveler), sonradan yapıştırılmış durmaz.
| Tür | Göz |
|---|---|
| tilki | iri badem, dikey bebek, amber, altın sürme çizgili |
| cingirak | dar yarık, yalnız ince ışık çizgisi (acik .45, elmas bebek), sarı |
| akbaba | küçük yuvarlak, kapaksıza yakın (acik 2, nokta bebek), soluk sarı, kırmızı ten çerçeve |
| sirtlan | tek göz sağlam yuvarlak bebek yeşil-sarı, öbürü yara izi/kapalı |
| kirpi | kemik oyuğunda yanan_goz, turuncu |
| kaktus | totem: dikey yan dönük iki elmas oyuk, içinden ışık (yanan_goz, boy dar-uzun) |
| varan | yanlarda, yatay bebek, halkalı iri kapak (bukalemun gibi), bakır |
| tatu | zırh yarığından tek uzun ışık şeridi |
| kobra | yatık, elmas bebek, zümrüt; yelpazedeki sahte göz deseni ayrı |
| devekusu | başın iki yanında kocaman, uzun kirpik plakalı, yuvarlak bebek, mavi-gri |
| yarasa | üst üste 4 küçük kara inci göz (parlak, ışımasız) |
| vatoz | uzun saplı değil; gövde ucunda halka bebekli iki göz, camgöbeği |
| mumya | sargı aralığından biri yanan, biri taş kakma |
| iskelet | miğfer altında derin oyuk, soğuk mavi yanan_goz |
| golem | gözsüz; yüz yarığında lav çizgisi · golemcik: tek kocaman yuvarlak merak gözü |
| cin | bebeksiz bembeyaz-mavi (yok), dumanlı kenar, yatık |
| testi | testinin karnındaki çatlaktan bakan tek göz, yıldız bebek |
| sfenks | tas_goz, lapis |
| camgoz | gövdenin kendisi göz: katmanlı kristal iris, halka bebek |
| kurt | buz mavisi, minik nokta bebek, çok çatık |
| yengec | iki kısa kristal sap ucunda yatay bebekli |
| semender | alttan yukarı kapanan kapak, çatal bebek, lav |
| ruh | maske oyukları, biri büyük biri küçük, mor yanan_goz |
| ejder | dikey, iris içi lav, çift kaş boynuzu · kanat: yırtıcı kuş, altın halka, yuvarlak küçük bebek |
| uckobra | üç başta üç farklı (dikey, elmas, çatal) · mamut: dev boş oyuk, dibinde soluk kor |
| firavun | tas_goz, büyük, sürmeli · kale: kristaller arasında dört küçük göz |
| aykurdu | hilal biçimli ışık (dar, alttan kapaklı), gümüş, bebeksiz |
| obsidyen | T biçimli miğfer yarığında lav · tanri: kumdan oyulmuş iki alev çukuru, ortada üçüncü altın göz (kapalı kapak) · serap: gözsüz, kırık ayna kokpit |
