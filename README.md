# 🏜️ Kızıl Kum: iPhone için dikey atış oyunu (Swift, SpriteKit + SwiftUI)
**IPA:** GitHub sürümü `kizilkum-son` (her Mac derlemesinde yenilenir; imzasız, Sideloadly ile kurulur). `gunluk.txt` = derleme sonucu, `NN-*.png` = iPhone SE 3 benzetim görüntüleri.

| Nerede | Ne |
|---|---|
| `KizilKum/Cekirdek/` | Oyun motoru, saf Swift (ekransız da çalışır). Denge sayıları `Denge.swift` |
| `KizilKum/App/` | Görüntü ve menüler. `Sahne` (oyun), `Parcaciklar` (patlama, ışın), `Gorsel` (3D basım yükleyici), `Menuler/` |
| `KizilKum/Gorsel/` | 3D basımlar (WebP) + `gorsel.json` (kare sayısı, nokta boyu). Elle düzenlenmez |
| `KizilKum/Resimler/` | Eski vektör çizimler: basımı olmayan nesnede yedek; çarpma daireleri de buradan |
| `KizilKum/Ses/` | Müzik ve efektler, telefonda üretilir (dosya yok) |
| `model/` | Blender (bpy) modelleri. `MODEL.md` sanat dili ve göz tablosu, `kit.py` araçlar, `fx.py`/`patlama.py` efektler, `dmermi.py` düşman mermileri |
| `arac/kur.sh` | Yeni makinede Swift'i kurar (~2,5 dk; `--model` Blender'ı da). Makine yenilenince yine çalıştır |
| `CLAUDE.md` · `DURUM.md` · `docs/DESIGN.md` · `.claude/skills/verify` | Çalışma kuralları · son hâl · Deniz'in gözü · deneme tarifi |
| `test/` | Bot: `test/calistir.sh`, sonra `chroot /opt/sw /yapi/bot/a sefer 0.75` |

**Görsel değiştirmek:** `model/modeller/*.py` → `bas.py <modül> <ad>` (`--hizli` önizleme) → `paketle.py --ek` → push. Düşman mermisi: `dmermi.py <ad>` (Blender açılmaz, saniyeler sürer) → `paketle.py --ek`. 
**Mac derlemesi:** `KizilKum/**` push'lanınca başlar (~7 dk). Ara kayıtta commit mesajına `[skip ci]` koy. Repo açık olduğu için ücretsiz. Sonucu almak: `./bekle.sh /tmp/mac`.
**Kurallar:** böcek yok · kırmızı-yeşil ayrımına dayanma (tür silüet ve parlaklıkla da ayrılsın) · ekran küçük, ışık göz almasın · her yaratığın gözü kendine ait.
