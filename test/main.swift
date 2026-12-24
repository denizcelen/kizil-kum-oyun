import Foundation
// Bot koşuları: motor çökmüyor mu, denge doğru mu. Kullanım: test [bot becerisi 0-1] [koşu]
func kos(_ a: KosuAyari, _ b: Double, _ tohum: UInt64, enUzun: Double = 3600) -> (Oyun, [String]) {
    var a = a; a.tohum = tohum; let o = Oyun(a), bot = Bot(o, b, tohum &+ 9); var satir: [String] = [], enCokMermi = 0, enUzunDalga = 0.0
    while o.zaman < enUzun {
        if case .bitti = o.evre { break }
        if case .bolge(let z) = o.evre { satir.append("\(z.bolge.rawValue):\(z.yildiz)★ \(z.sure)sn sv\(o.seviye) can\(Int(o.o.can)) \(z.altin)a"); o.sonrakiBolge() }
        bot.adim(); o.adim(1 / 60.0); o.olaylar.removeAll(keepingCapacity: true); o.silinen.removeAll(keepingCapacity: true)
        enCokMermi = max(enCokMermi, o.dmermiler.count); if o.dev == nil { enUzunDalga = max(enUzunDalga, o.dalgaZaman) }
        precondition(o.o.konum.x.isFinite && o.o.can.isFinite && o.o.konum.x >= 0 && o.o.konum.x <= 375, "oyuncu bozuk")
        precondition(o.dusmanlar.count < 200 && o.dmermiler.count <= 150, "taşma")
    }
    satir.append("SON \(o.bolge.rawValue) d\(o.dalga) sv\(o.seviye) \(Int(o.zaman))sn altın\(o.altin) puan\(o.puan) enMermi\(enCokMermi) uzunDalga\(Int(enUzunDalga)) " + o.eldekiler.map { "\($0.ad) \($0.seviye)" }.joined(separator: ", ")); return (o, satir)
}
let A = CommandLine.arguments, kip = A.count > 1 ? A[1] : "denge"
if kip == "sefer" { var a = KosuAyari(); a.acikSilahlar = Silah.allCases; if A.count > 3 { a.bolge = Bolge.allCases[Int(A[3])!] }; for s in 1...3 { print("—", s); kos(a, Double(A[2])!, UInt64(s)).1.forEach { print("  ", $0) } } }
if kip == "modlar" { // her kip × zorluk × bölge × gemi: çökme ve taşma denetimi
    var n = 0; for m in Mod.allCases { for z in Zorluk.allCases { for (i, b) in Bolge.allCases.enumerated() { var a = KosuAyari(); a.mod = m; a.zorluk = z; a.bolge = b; a.gemi = Gemi.allCases[(i + n) % 9]; a.silah = a.gemi.silah; a.acikSilahlar = Silah.allCases; a.atolye = ["govde": 10, "zirh": 10, "namlu": 6]; if m == .gunluk { a.kural = Kural.allCases[i % Kural.allCases.count] }; let (o, s) = kos(a, 0.8, UInt64(n + 1), enUzun: 420); n += 1; if i % 4 == 0 { print(m, z, b, s.last!.prefix(70)); _ = o } } } }; print("MODLAR GECTI", n) }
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
