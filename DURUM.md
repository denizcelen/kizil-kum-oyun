# 📍 DURUM (en yeni üstte; kısa tut)
**Şimdi:** oyun bitmiş ilk sürümde. Sıradaki adım Deniz'in telefonda oynaması; yeni özellik ondan önce eklenmez.

## Bekleyen
- [ ] Deniz telefonda dener: zorluk, ses, göz yorma, parmak hissi, ısınma.
- [ ] `10-kumul` bir derlemede 50 fps çıkmıştı; bda1ed7 derlemesinde 60,1. Nedeni bilinmiyor, yeniden düşerse bak.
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
- 2026-12-24 · **Sonsuz modda müzik bölgeyle birlikte değişiyor** (3d84ffe, 67389d6 derlemesinde). Eskiden yeni bölgenin müziği devi ölünce başlıyordu. Denendi: Mac derlemesi PASS; benzetimde 3 penceresiz geçişte doğru parça beklemeden başladı. Oynarken geciken kareler de arandı: geçişten 0,04 sn sonraki ~33 ms'lik zemin yükleme karesi önce 4 geçişin 4'ünde vardı, sonra hiçbirinde yok. Kalan tek tük 29–40 ms'lik kareler hazırlık kapalıyken de çıkıyor (33 ms, açılışta 48 ms); çoğu hazırlık bittikten sonra, nedeni bulunmadı. Denenmedi: gerçek telefon, kulakla dinleme, Dev Avı'nda müzik. Sıradaki: Deniz telefonda dener.
- 2026-12-24 · **Bölge geçişi: sıradakiler önceden hazır, pencere açıkken çizim durur** (bda1ed7). Bölge oynanırken sonraki zemin, dev müziği ve sonraki müzik arka planda hazırlanır; pencere 1 sn açık kalınca sahne durur. Ölçüm (Mac'te benzetim, 4 geçiş, önce → sonra): müziğin başlaması 479–672 ms → 0 ms; pencerede çizilen kare 1,5 sn'de ~92 → 0; geçişte 25 ms'yi aşan kare 4 geçişin 4'ünde → 2'sinde (en uzunu 33 → 34 ms). Yani benzetimde takılma zaten 1 kareydi, kazanç küçük; işlemci yükü pencerede düşmedi (%5–7 → %5–9). Oynarken en uzun kare 22–29 → 22–41 ms; hazırlıktan mı, gürültü mü belli değil (tek ölçüm). Bedeli: bellekte en çok 3 parça müzik (~170 MB, eskiden ~57); bellek uyarısında yalnız çalan kalır. Denendi: bot `kayit`, `kart`, `yarim`, `modlar` 108 (425 geçişte sonraki bölge doğru), `sefer` 0.4 ve 0.75; Mac derlemesi PASS; `45`–`46` durmuşken arkaya atıp dönme. Yeniden ölçmek: benzetimde `-olcum` ve `-olcum -eski`. Denenmedi: gerçek telefon, müziğin kulakla geçişi, bellek uyarısı, pil. Sıradaki: Deniz telefonda dener.
- 2026-12-24 · **8 saat sonrası için tasarım yazıldı**, oyun kodu değişmedi. Denendi: geçici kopyada bot; katman +%6 can/+%3 hasar ve mühürler 7–12 saat, yalnız mühür 6–8 saat, +%8/+%4 7–22 saat ek oyun verdi. Denenmedi: gerçek oyuncu, ödüllerin çekiciliği, menü. Deniz katman + mühür seçeneğini seçti. Sıradaki: ödül onayı, telefon denemesi, sonra yapım.
- 2026-12-24 · **Yarım koşu her modda korunur** (9421d87). Dalga başında, dev ölünce, bölge sonunda ve arkaya geçerken saklanır; dalga ortasında kapanırsa o dalganın başından sürer (dev dövüşü de). Tek yarım koşu saklanır; yenisi başlarsa oyun sorar. Ertesi gün biten Günün Koşusu başladığı güne sayılır. Ana sayfada DEVAM ET her modda. Denendi: bot `yarim` (4 mod, ~1.090 rastgele kapatma), 55d8e46 sürümünün yazdığı gerçek eski kayıt, `kayit`, `kart`, `modlar` 108, `sefer` 0.4 ve 0.75; Depo'nun diske yazıp okuması burada; Mac derlemesi PASS; benzetimde oynarken öldürme (`40`–`42`) ve arkaya atıp öldürme (`43`–`44`) sonrası koşu sürdü; `24-ust-uste-kart` temiz. Kayıt yazma burada ilk seferde 2,3 ms, sonra 1 ms altı, dalgada bir. Denenmedi: gerçek telefon, iOS'un kendiliğinden kapatması, bölge sonu ekranında kapanma (yalnız bot denedi). Sıradaki: Deniz telefonda dener.
- 2026-12-24 · **Boss sonrası kart ekranı kilidi düzeldi** (sürüm 102). Neden: ilk kart ekranı solarken (0,18 sn) ikinci seviye gelince eski ekran "seçilmiş" hâliyle geri geliyordu. Denendi: bot `kart` (12 sefer, 182 ekran, 10 hızlı açılma, hepsi boss sonrası), `kayit`, `modlar`, `sefer` 0.4 ve 0.75; Mac derlemesi PASS; benzetimde eski davranış kilitlendi, yenisi 6 üst üste kartı geçti (`24-ust-uste-kart`). Karşılaştırma için konan geçici kod sonra silindi, o silme yalnız sözdizimi denetiminden geçti. Denenmedi: gerçek telefon, parmakla dokunma. Sıradaki: Deniz telefonda dener.
- 2026-12-24 · Oyun `eski-repo/kizilkum`'dan bu repoya taşındı. Derleme numarası 100'den devam eder (telefondaki sürümün üstüne kurulabilsin). Bu repodaki ilk Mac derlemesi PASS (sürüm 101, 26 ekran görüntüsü; bir karede 54 fps, ötekinde 60).
- 2026-12-24 · İlk sürüm: 14 silah + evrim, 9 gemi, 9 bölge, 10 boss; 165 Blender görseli; benzetimde 58–60 fps; 108 kip × zorluk × bölge × gemi bot denemesi çökmeden geçti.
