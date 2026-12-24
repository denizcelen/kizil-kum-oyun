# 📍 DURUM (en yeni üstte; kısa tut)
**Şimdi:** oyun bitmiş ilk sürümde. Sıradaki adım Deniz'in telefonda oynaması; yeni özellik ondan önce eklenmez.

## Bekleyen
- [ ] Deniz telefonda dener: zorluk, ses, göz yorma, parmak hissi, ısınma.
- [ ] `10-kumul` karesinde 50 fps (ölçüt ≥ 55; öteki üç karede 59,9). Nedeni bilinmiyor; sonraki Mac derlemesinde yeniden bak.
- [ ] Bilinen kusur: ilk bölgede turuncu tilkiler kuma biraz karışıyor.
- [ ] Bilinen kusur: Çöl Alevi son seviyede ekranda çok yer kaplıyor.
- [ ] 8 saat sonrası hedefler: Deniz seçti: 10 Cehennem katmanı (+%6 can, +%3 hasar) + gemi/silah mühürleri. Ödül listesi onay bekliyor. Yapımı telefon denemesinden sonra. Belge: https://claude.ai/artifact/5YFEQwPXB9B6gAaZLTpREs

## Hiç denenmedi
Gerçek telefon, müzik ve efektler kulakla, titreşim, pil.

## Çıkmaz yollar ve dersler
- SwiftUI: kapanırken solan pencere hemen yeniden açılırsa eski `@State` ile dirilir. Baştan kurulması gereken pencereye `.id(numara)` ver (kart ekranı: `kartNo`).
- `swiftc -frontend -parse` ad çakışmasını görmez; aynı işlevde iki kez `g` 7 dakikalık derlemeyi düşürdü. Son dakikada eklenen adı önce işlevde ara.
- "İlk açılış" görüntüsü dolu kayıtla çekiliyordu. İlk açılış = boş kayıt, `cekim.sh`'de en başta.
- Sağlam IPA yayımlanmadan son rötuş yapma.

## Geçmiş
- 2026-12-24 · **8 saat sonrası için tasarım yazıldı**, oyun kodu değişmedi. Denendi: geçici kopyada bot; katman +%6 can/+%3 hasar ve mühürler 7–12 saat, yalnız mühür 6–8 saat, +%8/+%4 7–22 saat ek oyun verdi. Denenmedi: gerçek oyuncu, ödüllerin çekiciliği, menü. Deniz katman + mühür seçeneğini seçti. Sıradaki: ödül onayı, telefon denemesi, sonra yapım.
- 2026-12-24 · **Yarım koşu her modda korunur** (9421d87). Dalga başında, dev ölünce, bölge sonunda ve arkaya geçerken saklanır; dalga ortasında kapanırsa o dalganın başından sürer (dev dövüşü de). Tek yarım koşu saklanır; yenisi başlarsa oyun sorar. Ertesi gün biten Günün Koşusu başladığı güne sayılır. Ana sayfada DEVAM ET her modda. Denendi: bot `yarim` (4 mod, ~1.090 rastgele kapatma), 55d8e46 sürümünün yazdığı gerçek eski kayıt, `kayit`, `kart`, `modlar` 108, `sefer` 0.4 ve 0.75; Depo'nun diske yazıp okuması burada; Mac derlemesi PASS; benzetimde oynarken öldürme (`40`–`42`) ve arkaya atıp öldürme (`43`–`44`) sonrası koşu sürdü; `24-ust-uste-kart` temiz. Kayıt yazma burada ilk seferde 2,3 ms, sonra 1 ms altı, dalgada bir. Denenmedi: gerçek telefon, iOS'un kendiliğinden kapatması, bölge sonu ekranında kapanma (yalnız bot denedi). Sıradaki: Deniz telefonda dener.
- 2026-12-24 · **Boss sonrası kart ekranı kilidi düzeldi** (sürüm 102). Neden: ilk kart ekranı solarken (0,18 sn) ikinci seviye gelince eski ekran "seçilmiş" hâliyle geri geliyordu. Denendi: bot `kart` (12 sefer, 182 ekran, 10 hızlı açılma, hepsi boss sonrası), `kayit`, `modlar`, `sefer` 0.4 ve 0.75; Mac derlemesi PASS; benzetimde eski davranış kilitlendi, yenisi 6 üst üste kartı geçti (`24-ust-uste-kart`). Karşılaştırma için konan geçici kod sonra silindi, o silme yalnız sözdizimi denetiminden geçti. Denenmedi: gerçek telefon, parmakla dokunma. Sıradaki: Deniz telefonda dener.
- 2026-12-24 · Oyun `eski-repo/kizilkum`'dan bu repoya taşındı. Derleme numarası 100'den devam eder (telefondaki sürümün üstüne kurulabilsin). Bu repodaki ilk Mac derlemesi PASS (sürüm 101, 26 ekran görüntüsü; bir karede 54 fps, ötekinde 60).
- 2026-12-24 · İlk sürüm: 14 silah + evrim, 9 gemi, 9 bölge, 10 boss; 165 Blender görseli; benzetimde 58–60 fps; 108 kip × zorluk × bölge × gemi bot denemesi çökmeden geçti.
