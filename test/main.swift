import Foundation
// Bot koşuları: motor çökmüyor mu, denge doğru mu. Kullanım: test [bot becerisi 0-1] [koşu]
var gecis = 0 // önceden hazırlanan bölgenin doğru çıktığı geçiş sayısı
func kos(_ a: KosuAyari, _ b: Double, _ tohum: UInt64, enUzun: Double = 3600) -> (Oyun, [String]) {
    var a = a; a.tohum = tohum; let o = Oyun(a), bot = Bot(o, b, tohum &+ 9); var satir: [String] = [], enCokMermi = 0, enUzunDalga = 0.0
    while o.zaman < enUzun {
        if case .bitti = o.evre { break }
        if case .bolge(let z) = o.evre { satir.append("\(z.bolge.rawValue):\(z.yildiz)★ \(z.sure)sn sv\(o.seviye) can\(Int(o.o.can)) \(z.altin)a"); o.sonrakiBolge() }
        let n = o.bolgeSayisi, g = o.gelecekBolge; bot.adim(); o.adim(1 / 60.0)
        if o.bolgeSayisi != n { if case .bolge(let z) = o.evre { precondition(z.sonraki == g, "gelecek bölge") } else if case .bitti = o.evre {} else { precondition(o.bolge == g, "gelecek bölge") }; gecis += 1 }; o.olaylar.removeAll(keepingCapacity: true); o.silinen.removeAll(keepingCapacity: true)
        enCokMermi = max(enCokMermi, o.dmermiler.count); if o.dev == nil { enUzunDalga = max(enUzunDalga, o.dalgaZaman) }
        precondition(o.o.konum.x.isFinite && o.o.can.isFinite && o.o.konum.x >= 0 && o.o.konum.x <= 375, "oyuncu bozuk")
        precondition(o.dusmanlar.count < 200 && o.dmermiler.count <= 150, "taşma")
    }
    satir.append("SON \(o.bolge.rawValue) d\(o.dalga) sv\(o.seviye) \(Int(o.zaman))sn altın\(o.altin) puan\(o.puan) enMermi\(enCokMermi) sıyırma\(o.siyirma) uzunDalga\(Int(enUzunDalga)) " + o.eldekiler.map { "\($0.ad) \($0.seviye)" }.joined(separator: ", ")); return (o, satir)
}
let A = CommandLine.arguments, kip = A.count > 1 ? A[1] : "denge"
if kip == "sefer" { var a = KosuAyari(); a.acikSilahlar = Silah.allCases; if A.count > 3 { a.bolge = Bolge.allCases[Int(A[3])!] }; for s in 1...3 { print("—", s); kos(a, Double(A[2])!, UInt64(s)).1.forEach { print("  ", $0) } } }
if kip == "modlar" { // her kip × zorluk × bölge × gemi: çökme ve taşma denetimi
    var n = 0; for m in Mod.allCases { for z in Zorluk.allCases { for (i, b) in Bolge.allCases.enumerated() { var a = KosuAyari(); a.mod = m; a.zorluk = z; a.bolge = b; a.gemi = Gemi.allCases[(i + n) % 9]; a.silah = a.gemi.silah; a.acikSilahlar = Silah.allCases; a.atolye = ["govde": 10, "zirh": 10, "namlu": 6]; if m == .gunluk { a.kural = Kural.allCases[i % Kural.allCases.count] }; let (o, s) = kos(a, 0.8, UInt64(n + 1), enUzun: 420); n += 1; if i % 4 == 0 { print(m, z, b, s.last!.prefix(70)); _ = o } } } }; print("MODLAR GECTI", n, "geçiş", gecis) }
if kip == "kayit" {
    var p = Profil(); p.altin = 777; p.gorevDoldur(); p.gemiler = [.sahin, .kor]; p.gemi = .kor; p.atolye = ["namlu": 3]; let q = Profil.coz(p.veri)!; precondition(q.altin == 777 && q.gemi == .kor && q.atolye["namlu"] == 3, "profil")
    precondition(Profil.coz(Data("{\"altin\": 5}".utf8))?.altin == 5, "eksik alanlı kayıt"); precondition(Profil.coz(Data("bozuk".utf8)) == nil, "bozuk kayıt")
    var a = KosuAyari(); a.acikSilahlar = Silah.allCases; a.tohum = 3; let o = Oyun(a), bot = Bot(o, 0.95, 5); while o.zaman < 900 { if case .bolge = o.evre { break }; if case .bitti = o.evre { break }; bot.adim(); o.adim(1 / 60) }
    o.sonrakiBolge(); let y = try! JSONDecoder().decode(YarimKosu.self, from: JSONEncoder().encode(o.yarim)), d = Oyun(devam: y); precondition(d.seviye == o.seviye && d.silahlar.count == o.silahlar.count && d.bolge == o.bolge, "yarım koşu"); for _ in 0..<600 { d.adim(1 / 60) }; print("KAYIT GECTI", d.bolge, d.seviye)
}
if kip == "kart" { // kart ekranı: her yeni takım yeni numara almalı; kapanır kapanmaz (0,18 sn solma içinde) açılanları sayar
    var ac = 0, hizli = 0, bossSonrasi = 0
    for s in 1...12 { var a = KosuAyari(); a.acikSilahlar = Silah.allCases; a.tohum = UInt64(s); let o = Oyun(a), bot = Bot(o, 0.95, UInt64(s) &+ 9); var kapandi = -9.0, bossOldu = -99.0, no = o.kartNo, devVar = false
        while o.zaman < 700 { if case .bitti = o.evre { break }; if case .bolge = o.evre { o.sonrakiBolge() }
            let once: Bool; if case .kart = o.evre { once = true } else { once = false }
            if !once { bot.adim(); o.adim(1 / 60) }; if devVar, o.dev == nil { bossOldu = o.zaman }; devVar = o.dev != nil
            if case .kart(let l) = o.evre { precondition(o.kartNo != no, "yeni kartta numara değişmedi"); no = o.kartNo; ac += 1; if o.zaman - kapandi < 0.18 { hizli += 1; if o.zaman - bossOldu < 8 { bossSonrasi += 1 } }
                if o.yeniden > 0 { o.yenidenCek(); precondition(o.kartNo != no, "yeniden çekmede numara değişmedi"); no = o.kartNo }
                o.kartSec(s % l.count); if case .oynuyor = o.evre { kapandi = o.zaman } }
            o.olaylar.removeAll(keepingCapacity: true); o.silinen.removeAll(keepingCapacity: true) } }
    print("KART GECTI: \(ac) ekran, \(hizli) tanesi 0,18 sn içinde yeniden açıldı (\(bossSonrasi) tanesi boss sonrası)")
}
if kip == "yarim" { // kapat-aç: her modda rastgele anlarda "iOS kapattı", diskten okunan kayıtla sürer. Kullanım: yarim [mod]
    func ayni(_ a: YarimKosu, _ b: YarimKosu) -> Bool { // konum dışında birebir; can yuvarlaması için küçük pay
        let x = a.yer!, y = b.yer!
        return a.ayar.mod == b.ayar.mod && a.ayar.kural == b.ayar.kural && a.bolge == b.bolge && a.silahlar == b.silahlar && a.kartlar == b.kartlar && abs(a.can - b.can) < 0.01 && a.seviye == b.seviye && abs(a.xp - b.xp) < 1e-6 && abs(a.ozel - b.ozel) < 1e-6 && a.yeniden == b.yeniden && a.simurg == b.simurg
            && a.sonuc.altin == b.sonuc.altin && a.sonuc.puan == b.sonuc.puan && a.sonuc.bolgeler == b.sonuc.bolgeler && a.sonuc.say == b.sonuc.say
            && x.dalga == y.dalga && x.bolgeSayisi == y.bolgeSayisi && x.bekleyenKart == y.bekleyenKart && x.kalkan == y.kalkan && x.kombo == y.kombo && x.zaman == y.zaman && x.bitisSayaci == y.bitisSayaci && x.basAltin == y.basAltin && x.esyalar.count == y.esyalar.count && x.kartlar == y.kartlar && x.ozet?.bolge == y.ozet?.bolge
    }
    func diskten(_ y: YarimKosu) -> YarimKosu { try! JSONDecoder().decode(YarimKosu.self, from: JSONEncoder().encode(y)) }
    for m in Mod.allCases where A.count < 3 || A[2] == m.rawValue {
        var kapanma = 0, sakinde = 0, kartta = 0, ozette = 0, devSonrasi = 0, enIleri = 0, biten = 0
        for s in 1...16 {
            var a = KosuAyari(); a.mod = m; a.tohum = UInt64(s); a.acikSilahlar = Silah.allCases; a.atolye = ["govde": 10, "zirh": 10, "namlu": 6]; if m == .gunluk { a.kural = Kural.allCases[s % Kural.allCases.count] }
            var o = Oyun(a), bot = Bot(o, 0.95, UInt64(s) &+ 9), z = Zar(UInt64(s) &* 31), sonraki = z.ara(0, 20), gecen = 0.0, no = o.noktaNo
            while gecen < 1500 { gecen += 1 / 60
                if case .bitti = o.evre { biten += 1; precondition(o.saklanacak == nil, "biten koşu saklandı"); break }
                if gecen >= sonraki { sonraki = gecen + z.ara(3, 45); kapanma += 1
                    let y = o.saklanacak!, d = Oyun(devam: diskten(y)), k = y.yer!
                    precondition(ayni(y, d.yarim), "\(m) \(s): açılan koşu saklanandan farklı"); precondition(d.muzik == o.muzik || o.dev != nil, "müzik")
                    precondition(y.sonuc.altin <= o.altin && y.sonuc.puan <= o.puan && k.dalga >= o.dalga - 1 && k.bolgeSayisi == o.bolgeSayisi && d.kademe == o.kademe, "\(m) \(s): bir dalgadan çok kayıp ya da fazladan kazanç")
                    if o.dusmanlar.isEmpty, o.dev == nil, k.dalga == o.dalga { sakinde += 1; precondition(y.sonuc.puan == o.puan && y.sonuc.altin == o.altin, "sakin anda kayıp") }
                    if k.bitisSayaci >= 0 { devSonrasi += 1 }
                    if case .kart(let l) = d.evre { kartta += 1; if case .kart(let e) = o.evre, k.kartlar != nil { precondition(l == e, "kartlar değişti") } }
                    if case .bolge = d.evre { ozette += 1 }
                    o = d; bot = Bot(o, 0.95, UInt64(kapanma) &+ 9); no = o.noktaNo; continue }
                if case .bolge = o.evre { if z.sans(0.02) { o.sonrakiBolge() }; continue }
                if case .kart = o.evre, !z.sans(0.02) { continue } // ekran bir süre açık kalsın
                bot.adim(); o.adim(1 / 60); o.olaylar.removeAll(keepingCapacity: true); o.silinen.removeAll(keepingCapacity: true)
                if o.noktaNo != no { no = o.noktaNo; precondition(o.nokta!.yer != nil, "nokta") }
            }
            enIleri = max(enIleri, o.bolgeSayisi)
        }
        precondition(kapanma > 20 && sakinde > 0 && kartta > 0 && enIleri > 0, "\(m): deneme zayıf kaldı"); if m == .sefer { precondition(ozette > 0, "bölge sonu ekranında kapanma denenmedi") }
        print("YARIM GECTI \(m): \(kapanma) kapatma (\(sakinde) dalga arası, \(kartta) kart ekranı, \(devSonrasi) dev sonrası, \(ozette) bölge sonu), en ileri \(enIleri) bölge, \(biten)/16 koşu sona vardı")
    }
    // Önceki sürümün yazdığı gerçek kayıt (55d8e46): açılmalı, bölge başından sürmeli
    let eski = try! JSONDecoder().decode(YarimKosu.self, from: Data(#"""
{"ayar":{"acikSilahlar":["gunes","sacma","fuze","simsek","alev","hilal","testere","cam","ayaz","zehir","serap","hortum","sahin","mizrak"],"atolye":{"govde":10,"namlu":6,"zirh":10},"bolge":"kumul","gemi":"sahin","mod":"sefer","silah":"gunes","tohum":1,"ustalik":{},"zorluk":1},"bolge":"kanyon","can":180,"kartlar":{"hasar":1,"zirh":1},"ozel":96.70000000000007,"seviye":7,"silahlar":{"ayaz":1,"gunes":4,"sacma":1},"simurg":0,"sonuc":{"altin":235,"bolgeler":{"kumul":3},"gemi":"sahin","kazandi":false,"mod":"sefer","puan":4254,"say":{"altin":235,"b.ejder":1,"boss":1,"d.akbaba":9,"d.kirpi":38,"d.tilki":53,"dalga":8,"guc":1,"hasarsiz":2,"hurma":29,"kart":7,"kombo":28,"oldur":100,"s.ayaz":5,"s.gunes":82,"s.sacma":6,"s.sahin":8,"sandik":1,"seviye":7,"sure":125,"tuzak":25},"zorluk":1},"xp":21.644936122059104,"yeniden":1}
"""#.utf8)), e = Oyun(devam: eski)
    precondition(eski.yer == nil && e.bolge == eski.bolge && e.dalga == 0 && e.seviye == eski.seviye && e.altin == eski.sonuc.altin && e.silahlar.count == eski.silahlar.count && e.bolgeSayisi == 1, "eski kayıt")
    let bot = Bot(e, 0.95, 5); while e.zaman < Double(eski.sonuc.say["sure"]!) + 30, !{ if case .bitti = e.evre { return true }; return false }() { bot.adim(); e.adim(1 / 60) }; precondition(e.dalga > 0, "eski kayıt sürmedi"); print("ESKI KAYIT GECTI", e.bolge, "dalga", e.dalga)
}
if kip == "vurus" { // vuruş ve saldırı kuralları tek tek: sersemletme, kalkan, dalış işareti, tür davranışları, vuruş durağı
    func sahne() -> Oyun { var a = KosuAyari(); a.tohum = 7; let o = Oyun(a); if case .kart = o.evre { o.kartSec(0) }; o.bekleyenKart = 0; o.silahlar = []; o.g.kritik = 0; o.ara = 1e9; o.esyalar = []; return o }
    func kare(_ o: Oyun, _ sn: Double, _ x: () -> Void = {}) { for _ in 0..<Int(sn * 60) { o.adim(1 / 60); o.olaylar.removeAll(); o.silinen.removeAll(); x() } }
    func dalista(_ d: DusmanV) -> Bool { if case .dalis = d.gidis { return true }; return false }
    func geriliyor(_ d: DusmanV) -> Bool { if case .gerilme = d.gidis { return true }; return false }
    do { let o = sahne(), d = o.ekle(.golem, V(187, 200)); d.atis = 9; o.o.dokunulmaz = 99; kare(o, 0.1); o.vur(d, d.enCan * 0.3, nil); precondition(d.sersem <= 0, "az hasarda sersemledi"); o.vur(d, d.enCan * 0.25, nil); precondition(d.sersem > 0, "sersemlemedi")
        kare(o, Denge.sersemSure + 0.05); precondition(d.sersem <= 0, "sersemlik bitmedi"); d.can = d.enCan; o.vur(d, d.enCan * 0.6, nil); precondition(d.sersem <= 0, "ara beklemeden yeniden sersemledi") }
    do { let o = sahne(), d = o.ekle(.golem, V(187, 200)); for _ in 0..<40 { o.vur(d, d.enCan * 0.012, nil); kare(o, 0.1) }; precondition(d.sersemAra <= 0, "yavaş hasar sersemletti") }
    do { let o = sahne(), d = o.ekle(.tilki, V(187, 150)); o.o.dokunulmaz = 99; d.atis = 99; d.sayac = 99; var t = 0, enY = 0.0, bas = 0.0; kare(o, 0.02); precondition(geriliyor(d), "gerilmedi"); bas = d.konum.y
        while geriliyor(d) { kare(o, 0.017); t += 1; enY = max(enY, d.konum.y); precondition(t < 60, "gerilme bitmedi") }; precondition(t >= 22 && enY <= bas + 0.5 && dalista(d), "dalış işaretsiz: \(t) kare")
        kare(o, 0.2); precondition(dalista(d)); o.vur(d, d.enCan * 0.6, nil); precondition(!dalista(d) && d.sersem > 0, "vuruş dalışı bozmadı") }
    do { let o = sahne(), s = o.ekle(.sfenks, V(187, 150)), x = o.ekle(.golem, V(230, 170)); o.o.dokunulmaz = 99; x.atis = 99; s.atis = 0.01; kare(o, 0.1); precondition(x.kalkan > 0 && x.koruyan === s, "sfenks korumadı"); o.vur(s, 1e6, nil); precondition(x.kalkan == 0 && x.sersem > 0, "sfenks ölünce kalkan kaldı") }
    do { let o = sahne(), d = o.ekle(.iskelet, V(187, 150)); o.vur(d, d.kalkan + 1, nil); precondition(d.kalkan == 0 && d.sersem > 0.6, "kırılan kalkan sersemletmedi") }
    do { let o = sahne(), l = (0..<4).map { o.ekle(.sirtlan, V(100 + Double($0) * 40, 150)) }; o.o.dokunulmaz = 99; for d in l { d.atis = 99 }; l[1].sayac = 99; kare(o, 0.02); precondition(l.filter(geriliyor).count == 3, "sırtlan sürüsü \(l.filter(geriliyor).count)") }
    do { let o = sahne(); for i in 0..<14 { let d = o.ekle(.sirtlan, V(30 + Double(i) * 23, 150)); d.sayac = 99 }; var enCok = 0; for _ in 0..<600 { o.o.dokunulmaz = 99; kare(o, 0.017); enCok = max(enCok, o.dusmanlar.filter { geriliyor($0) || dalista($0) }.count) }; precondition(enCok == Denge.enCokDalan, "aynı anda \(enCok) dalış") }
    do { var enAz = 1e9, dalis = 0, buz = 0; for s in 0..<12 { let o = sahne(), d = o.ekle(.kurt, V(40 + Double(s) * 27, 130)); d.atis = 99; d.faz = 0; var once = false; for _ in 0..<1500 { o.o.dokunulmaz = 99; let n = o.dmermiler.count; kare(o, 0.017); if dalista(d) { enAz = min(enAz, d.aralik(o.o.konum)) }; if once, !dalista(d), o.dmermiler.count > n { buz += 1 }; if !once, dalista(d) { dalis += 1 }; once = dalista(d) } }
        precondition(dalis > 30 && buz >= dalis - 12 && enAz > 60, "kurt \(dalis) \(buz) \(enAz)") }
    do { let o = sahne(), d = o.ekle(.devekusu, V(300, 200)); d.sag = 1; d.atis = 99; var bekle = 0, enCok = 0; for _ in 0..<900 { o.o.dokunulmaz = 99; let x = d.konum.x; kare(o, 0.017); if (d.konum.x < -30 || d.konum.x > Ekran.en + 30), abs(d.konum.x - x) < 0.01 { bekle += 1; enCok = max(enCok, bekle) } else { bekle = 0 } }; precondition(enCok >= 40, "deve kuşu işaretsiz koştu \(enCok)") }
    do { let o = sahne(), d = o.ekle(.akbaba, V(40, 100)); d.sag = 1; d.sayac = -99; d.atis = 0.01; o.o.dokunulmaz = 99; kare(o, 0.1); precondition(o.dmermiler.isEmpty, "akbaba uzaktan bıraktı"); while o.dmermiler.isEmpty { kare(o, 0.017); precondition(d.atis > -1.7, "akbaba hiç bırakmadı") } }
    do { let o = sahne(); o.o.dokunulmaz = 0; let m = o.ates(.kum, V(187, 100), V(0, 200), 5)!; kare(o, 0.6); let a = m.konum.y; o.yarala(5, o.o.konum - V(0, 20)); let x = o.o.konum.x; o.surukle(V(60, 0)); kare(o, 0.06); precondition(o.durus > 0 && m.konum.y - a < 3, "durakta mermi yürüdü"); precondition(o.o.konum.x - x > 20, "durakta gemi dondu"); kare(o, 0.2); precondition(o.durus == 0 && m.konum.y - a > 10, "durak bitmedi") }
    print("VURUS GECTI")
}

if kip == "katman" { // Cehennem katmanları ve mühürler: kurallar, sonra bot tırmanışı. Kullanım: katman [beceri tohum]
    if A.count < 3 {
        var p = Profil(); p.gorevDoldur()
        func bitir(_ n: Int?, _ z: Zorluk = .cehennem, bolge: Int = 9, _ g: Gemi = .sahin, _ s: Silah? = nil, _ m: Mod = .sefer) -> [Kutlama] { var k = KosuSonucu(); k.mod = m; k.zorluk = z; k.gemi = g; k.kazandi = true; k.katman = n; k.evrimli = s; for b in Bolge.allCases.prefix(bolge) { k.bolgeler[b.rawValue] = 1 }; return p.isle(k, bugun: "", dun: "") }
        _ = bitir(nil, .dengeli); _ = bitir(nil, bolge: 8); _ = bitir(nil, .cehennem, .sahin, .gunes, .sonsuz); precondition(p.katmanAcik == 0 && p.gemiMuhru.isEmpty && p.silahMuhru.isEmpty, "hak edilmeden açıldı")
        var kut = bitir(nil); precondition(p.katmanAcik == 1 && p.katman == 1 && p.gemiMuhru == [.sahin] && p.silahMuhru.isEmpty && kut.contains { $0.tur == .katman }, "katman 1 açılmadı")
        _ = bitir(nil, .cehennem, .kor, .alev); precondition(p.katmanAcik == 1 && p.gemiMuhru == [.sahin, .kor] && p.silahMuhru == [.alev], "katmansız tekrar")
        for n in 1...10 { precondition(!p.altinIsleme && p.enUstKatman == n, "sıra \(n)"); _ = bitir(n); precondition(p.bitenKatman == n && Iz.allCases.filter(p.acik).count == min(n / 2, 4), "katman \(n)"); _ = bitir(max(n - 1, 1)); precondition(p.bitenKatman == n, "eski katman geri aldı") }
        kut = bitir(10); precondition(p.katmanAcik == 11 && p.enUstKatman == 10 && p.altinIsleme && !kut.contains { $0.tur == .katman || $0.tur == .muhur }, "son katman")
        p.iz = .cam; let q = Profil.coz(p.veri)!; precondition(q.katmanAcik == 11 && q.iz == .cam && q.gemiMuhru == p.gemiMuhru && q.silahMuhru == p.silahMuhru, "kayıt")
        // Önceki sürümün kaydı: yeni alanların hiçbiri yok
        var eski = try! JSONSerialization.jsonObject(with: Profil().veri) as! [String: Any]; for a in ["katmanAcik", "katman", "gemiMuhru", "silahMuhru", "iz"] { eski[a] = nil }; eski["altin"] = 4321
        let e = Profil.coz(try! JSONSerialization.data(withJSONObject: eski))!; precondition(e.altin == 4321 && e.katmanAcik == 0 && e.gemiMuhru.isEmpty && e.iz == nil, "eski kayıt")
        var a = KosuAyari(); a.zorluk = .cehennem; let d0 = Oyun(a); a.katman = 10; let d1 = Oyun(a), d2 = Oyun(devam: try! JSONDecoder().decode(YarimKosu.self, from: JSONEncoder().encode(d1.yarim)))
        precondition(abs(d1.canCarpani / d0.canCarpani - 1.7908) < 0.001 && abs(d1.hasarCarpani / d0.hasarCarpani - 1.3439) < 0.001 && d2.canCarpani == d1.canCarpani && d2.sonuc.katman == 10, "çarpan ya da yarım koşu")
        print("KATMAN GECTI")
    } else { // her şeyi alınmış oyuncu: mühürsüz gemi ve silahla sırayla dener, 10 katman ve 23 mühür bitene dek
        let bec = Double(A[2])!; var p = Profil(), t = UInt64(A[3])! * 7000 + 13, s = 0.0, n = 0, zk = 0.0, d = 0, yol = ""
        for g in Gelistirme.allCases { p.atolye[g.rawValue] = g.enCok }; for x in Silah.allCases { p.ustalik[x.rawValue] = 5 }; p.zorluk = .cehennem; p.gorevDoldur()
        while s < 60 * 3600, !p.altinIsleme || p.gemiMuhru.count < 9 || p.silahMuhru.count < 14 { t += 1; n += 1; d += 1
            var z = Zar(t), a = KosuAyari(); let g = Gemi.allCases.filter { !p.gemiMuhru.contains($0) }, w = Silah.allCases.filter { !p.silahMuhru.contains($0) }
            a.zorluk = .cehennem; a.gemi = z.sec(g.isEmpty ? Gemi.allCases : g); a.silah = z.sec(w.isEmpty ? Silah.allCases : w); a.acikSilahlar = Silah.allCases; a.atolye = p.atolye; a.ustalik = p.ustalik; if p.katman > 0, !p.altinIsleme { a.katman = p.katman }
            let o = kos(a, bec, t, enUzun: 5400).0, once = p.katmanAcik; s += o.zaman; _ = p.isle(o.sonuc, bugun: "", dun: ""); if p.katmanAcik > once { yol += " \(d)"; d = 0; if p.altinIsleme { zk = s } } }
        print("TIRMANIS beceri \(bec) t\(A[3]): katman \(p.bitenKatman)/10 \(String(format: "%.1f", zk / 3600)) sa, mühür \(p.gemiMuhru.count)+\(p.silahMuhru.count), toplam \(String(format: "%.1f", s / 3600)) sa, \(n) koşu, deneme (önce katmansız):\(yol)")
    }
}
