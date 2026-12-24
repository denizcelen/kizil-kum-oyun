# Kızıl Kum — sanat ve ekip sözleşmesi
iPhone SE 3 (375×667 nokta, dikey) için tamamen Swift + SpriteKit atış oyunu. Çöl yaratıkları; **böcek/akrep/örümcek YOK**. Özgün çizim; başka oyundan bir şey kopyalanmaz.
## Çizim dili (`KizilKum/Cekirdek/Cizim.swift` oku; içerik listesi `Icerik.swift`)
- Her şey koddan vektör: `Resim` = arkadan öne `Parca`lar; parça menteşesinde (`konum`) `Hareket` ile sürekli oynar (kanat, kuyruk, çene, nefes, göz parıltısı). Resim dosyası, dış paket yok. Yalnız `Foundation`.
- Boy birimi oyundaki gerçek noktadır. (0,0) nesnenin ortası, y aşağı. **Gemi yukarı (−y), düşman ve boss aşağı (+y, oyuncuya) bakar.** Hafif üstten bakış, gövde + yüz net okunur.
- Üslup: kalın, okunur siluet; 3 ton gölgeleme (ışık SOL ÜSTTEN: açık kenar, ana renk, koyu alt), ince parlak kenar ışığı, siyah değil kendi renginin çok koyusuyla 1.2–1.8 nokta dış çizgi. Degrade kullan, düz doldurma. Yüzde karakter: iri parlak göz, kaş, diş. Bronz/turkuaz/kızıl eski çöl uygarlığı motifleri. Zemin sönük, oyuncu ve tehlike canlı.
- 28 noktalık düşman telefonda ~5 mm: ince ayrıntı değil iri biçim. Parça sayısı: küçük düşman 5–9, boss 14–30. Işık/alev parçaları `isik: true`.
- Uzuvda `Yol.uzuv`, organik biçimde `Yol.egri`, eş uzuvda `.ayna`. Ortak yardımcıları kendi dosyanda `private`/`fileprivate` tut (ad çakışması olmasın).
## Görerek çalış (zorunlu)
`arac/onizle.sh <png> '<ifade>' <kaynak.swift…>` derler ve PNG üretir; sonra Read ile PNG'ye BAK. `T=0.7` başka hareket anı, `ARKA=#5b3a2e` zemin, `OLCEK=2`. PNG'leri scratchpad'ine yaz. Çirkinse yeniden çiz: hedef mağazadaki iyi bir oyunun kalitesi. Küçük boyda (OLCEK=1) da tanınıyor mu bak.
## Kurallar
Yalnız sana verilen dosyalara yaz; Cekirdek'i değiştirme (eksik varsa raporda söyle). Git commit/push yapma. Sonunda 5 satırdan kısa rapor: dosyalar, gerçek boylar, eksik.
