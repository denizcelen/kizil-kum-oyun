# 📍 DURUM (en yeni üstte; kısa tut)
**Şimdi:** oyun bitmiş ilk sürümde. Sıradaki adım Deniz'in telefonda oynaması; yeni özellik ondan önce eklenmez.

## Bekleyen
- [ ] Deniz telefonda dener: zorluk, ses, göz yorma, parmak hissi, ısınma.
- [ ] Bilinen kusur: ilk bölgede turuncu tilkiler kuma biraz karışıyor.
- [ ] Bilinen kusur: Çöl Alevi son seviyede ekranda çok yer kaplıyor.

## Hiç denenmedi
Gerçek telefon, müzik ve efektler kulakla, titreşim, pil.

## Çıkmaz yollar ve dersler
- SwiftUI: kapanırken solan pencere hemen yeniden açılırsa eski `@State` ile dirilir. Baştan kurulması gereken pencereye `.id(numara)` ver (kart ekranı: `kartNo`).
- `swiftc -frontend -parse` ad çakışmasını görmez; aynı işlevde iki kez `g` 7 dakikalık derlemeyi düşürdü. Son dakikada eklenen adı önce işlevde ara.
- "İlk açılış" görüntüsü dolu kayıtla çekiliyordu. İlk açılış = boş kayıt, `cekim.sh`'de en başta.
- Sağlam IPA yayımlanmadan son rötuş yapma.

## Geçmiş
- 2026-12-24 · **Boss sonrası kart ekranı kilidi düzeldi** (sürüm 102). Neden: ilk kart ekranı solarken (0,18 sn) ikinci seviye gelince eski ekran "seçilmiş" hâliyle geri geliyordu. Denendi: bot `kart` (12 sefer, 182 ekran, 10 hızlı açılma, hepsi boss sonrası), `kayit`, `modlar`, `sefer` 0.4 ve 0.75; Mac derlemesi PASS; benzetimde eski davranış kilitlendi, yenisi 6 üst üste kartı geçti (`24-ust-uste-kart`). Karşılaştırma için konan geçici kod sonra silindi, o silme yalnız sözdizimi denetiminden geçti. Denenmedi: gerçek telefon, parmakla dokunma. Sıradaki: Deniz telefonda dener.
- 2026-12-24 · Oyun `eski-repo/kizilkum`'dan bu repoya taşındı. Derleme numarası 100'den devam eder (telefondaki sürümün üstüne kurulabilsin). Bu repodaki ilk Mac derlemesi PASS (sürüm 101, 26 ekran görüntüsü; bir karede 54 fps, ötekinde 60).
- 2026-12-24 · İlk sürüm: 14 silah + evrim, 9 gemi, 9 bölge, 10 boss; 165 Blender görseli; benzetimde 58–60 fps; 108 kip × zorluk × bölge × gemi bot denemesi çökmeden geçti.
