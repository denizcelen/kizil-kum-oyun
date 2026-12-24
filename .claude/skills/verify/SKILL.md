---
name: verify
description: Oyunun kodu, dengesi, görseli ya da derleme betiği değiştiğinde "bitti" demeden önce kullan. Oyunu gerçekten çalıştırır, bozmaya çalışır, görüleni raporlar.
---
# Çalıştır, bozmaya çalış, gördüğünü söyle
Yalnız değişeni dene, geçeni tekrarlama. En çok 3 düzelt-dene turu.

## 1. Burada (Mac dakikası harcamaz)
| Değişen | Komut |
|---|---|
| Her şey | `arac/kur.sh`; `arac/swiftc -frontend -parse <değişen dosyalar>`; aynı işlevde çift ad var mı bak |
| `Cekirdek/` | `test/calistir.sh`, sonra `chroot /opt/sw /yapi/bot/a vurus` (vuruş ve düşman kuralları) · `… kayit` · `… katman` (Cehennem katmanı, mühür) · `… yarim` (kapat-aç) · `… modlar` · `… sefer 0.4` ve `… sefer 0.75` (ikisini aynı anda) |
| Vektör çizim | `arac/kare.sh <png> <bölge 0-8> <sn> [dalga]` ya da `arac/onizle.sh`; PNG'yi Read ile aç |
| 3D görsel | `model/MODEL.md` tarifi, sonra `paketle.py`; oyun boyunda (60–80 nokta) tanınıyor mu |

## 2. Bozmaya çalış (uyanlardan en az 3)
İlk açılış (boş kayıt) · yarım kalan sefer · eski kayıtla açılış · en kalabalık dalga + 5 dolu silah · dalga ortasında duraklat/arkaya at · bölge sonunda ölmek · pencere açıkken dokunma · en uzun yazı küçük ekranda.

## 3. Mac'te (tek push)
`cekim.sh`'e değişen ekranı ekle → push → `./bekle.sh /tmp/mac` (çıkış 2 = sürüyor). `SONUC: PASS`, PNG'lere **bakıldı**, fps ≥ 55, `KizilKum.ipa` var.

## 4. Rapor
`DENENEN · GÖRÜLEN · BOZULAN (düzeldi/duruyor) · ❔ DENENMEYEN`. Gerçek telefon, ses ve titreşim burada denenemez; her seferinde yaz.
