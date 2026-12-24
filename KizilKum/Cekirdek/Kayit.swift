import Foundation

/// Bir koşunun bitince verdiği özet. say: sayaçlar (aşağıdaki anahtarlar)
/// oldur, boss, altin, hurma, kombo(en yüksek), dalga, seviye(en yüksek), evrim, kart, tuzak(kaçılan), hasarsiz(dalga), sure(sn), guc, sandik,
/// d.<dusman>, b.<boss>, s.<silah>(o silahla öldürme)
struct KosuSonucu: Codable {
    var mod = Mod.sefer, gemi = Gemi.sahin, zorluk = Zorluk.dengeli
    var puan = 0
    var altin = 0
    /// Bu koşuda bitirilen bölgeler ve alınan yıldız (1...3)
    var bolgeler: [String: Int] = [:]
    var kazandi = false
    var say: [String: Int] = [:]
    /// Oynanan Cehennem katmanı ve koşuya başlanıp evrimleştirilen silah (nil = yok)
    var katman: Int?, evrimli: Silah?
    /// Dokuz bölge aynı seferde bitti mi. kazandi yetmez: bölge sonunda bırakılan sefer de kazanmış sayılır
    var tamSefer: Bool { mod == .sefer && Bolge.allCases.allSatisfy { bolgeler[$0.rawValue] != nil } }
}

struct Gorev: Codable, Identifiable, Equatable {
    var id: String { sayac + "\(hedef)" }
    var ad: String, sayac: String, hedef: Int, odul: Int
    var ilerleme = 0
    var tamam: Bool { ilerleme >= hedef }
}

struct Basarim: Identifiable { var id: String, ad: String, aciklama: String, sayac: String, hedef: Int, odul: Int }

/// Koşu sonunda gösterilecek kutlama satırı
struct Kutlama: Identifiable, Equatable { enum Tur { case rekor, rutbe, silah, gorev, basarim, mod, seri, katman, muhur }; var id: String { "\(tur)" + ad }; var tur: Tur, ad: String, alt: String, altin = 0; var silah: Silah? = nil }

struct Ayar: Codable, Equatable { var ses = 0.8, muzik = 0.6, titresim = true, sarsinti = true, hassasiyet = 1.15, solEl = false, sayilar = true }

/// Kalıcı oyuncu kaydı. Yalnız telefonda durur.
struct Profil: Codable {
    var altin = 0
    var gemi = Gemi.sahin
    var gemiler: [Gemi] = [.sahin]
    /// nil = geminin kendi silahı
    var silah: Silah?
    var zorluk = Zorluk.dengeli
    var atolye: [String: Int] = [:]
    /// Silah ustalığı 0...5: kalıcı +%6 hasar/kademe
    var ustalik: [String: Int] = [:]
    /// "kumul.1" (bölge.zorluk) → yıldız
    var yildiz: [String: Int] = [:]
    var rutbeXp = 0
    /// Ömür boyu sayaçlar
    var say: [String: Int] = [:]
    /// "sonsuz" → en iyi puan, "sonsuz.dalga" …
    var rekor: [String: Int] = [:]
    var gorevler: [Gorev] = []
    var gorevNo = 0
    var basarim: [String] = []
    var gunluk = Gunluk()
    var ayar = Ayar()
    var egitimBitti = false
    /// Açılan en yüksek katman: 0 = kapalı, 11 = onu da bitti
    var katmanAcik = 0
    /// Cehennem'de oynanacak katman (0 = katmansız)
    var katman = 0
    /// Cehennem seferini bitiren gemiler ve silahlar
    var gemiMuhru: [Gemi] = [], silahMuhru: [Silah] = []
    /// Seçili gemi izi (nil = yok)
    var iz: Iz?
    struct Gunluk: Codable { var gun = "", enIyi = 0, seri = 0, enUzunSeri = 0 }

    // MARK: okuma
    func seviye(_ g: Gelistirme) -> Int { atolye[g.rawValue] ?? 0 }
    func ustalik(_ s: Silah) -> Int { ustalik[s.rawValue] ?? 0 }
    func yildiz(_ b: Bolge, _ z: Zorluk) -> Int { yildiz["\(b.rawValue).\(z.rawValue)"] ?? 0 }
    var toplamYildiz: Int { yildiz.values.reduce(0, +) }
    /// Herhangi bir zorlukta bitirilen bölge sayısı
    var bitenBolge: Int { Bolge.allCases.filter { b in Zorluk.allCases.contains { yildiz(b, $0) > 0 } }.count }
    func acik(_ b: Bolge) -> Bool { b.sira <= bitenBolge }
    func acik(_ m: Mod) -> Bool { bitenBolge >= m.kilit }
    func acik(_ s: Silah) -> Bool { rutbe >= s.rutbe }
    var acikSilahlar: [Silah] { Silah.allCases.filter(acik) }
    var baslangicSilahi: Silah { silah ?? gemi.silah }

    // MARK: katman ve mühür
    var bitenKatman: Int { max(katmanAcik - 1, 0) }
    /// Seçilebilen en yüksek katman
    var enUstKatman: Int { min(katmanAcik, Denge.katmanSayisi) }
    func acik(_ i: Iz) -> Bool { bitenKatman >= i.katman }
    var altinIsleme: Bool { bitenKatman >= 10 }
    static func katmanUnvani(_ k: Int) -> String? { k >= 10 ? "Kum Hükümdarı" : k >= 5 ? "Kor Yürekli" : nil }
    var unvan: String { Self.katmanUnvani(bitenKatman) ?? Self.rutbeAdi(rutbe) }
    static func katmanOdulu(_ k: Int) -> String? { if let i = Iz.allCases.first(where: { $0.katman == k }) { return "\(i.ad) izi" }; return k == 5 ? "Unvan: Kor Yürekli" : k == 10 ? "Unvan: Kum Hükümdarı, gemilere altın işleme" : nil }
    private mutating func seferBitti(_ k: KosuSonucu) -> [Kutlama] {
        guard k.tamSefer, k.zorluk == .cehennem else { return [] }
        var kut: [Kutlama] = []; let n = k.katman ?? 0
        if n >= katmanAcik, n <= Denge.katmanSayisi {
            katmanAcik = n + 1; katman = enUstKatman
            kut.append(Kutlama(tur: .katman, ad: n == 0 ? "Cehennem katmanları açıldı" : "Katman \(n) bitti", alt: n == 0 ? "Sefer sayfasında Katman 1 seni bekliyor" : Self.katmanOdulu(n).map { "Ödül: " + $0 } ?? "Katman \(n + 1) açıldı"))
        }
        if !gemiMuhru.contains(k.gemi) { gemiMuhru.append(k.gemi); kut.append(Kutlama(tur: .muhur, ad: "\(k.gemi.ad) mührü", alt: "Gemi mühürleri \(gemiMuhru.count)/\(Gemi.allCases.count)")) }
        if let s = k.evrimli, !silahMuhru.contains(s) { silahMuhru.append(s); kut.append(Kutlama(tur: .muhur, ad: "\(s.ad) mührü", alt: "Silah mühürleri \(silahMuhru.count)/\(Silah.allCases.count)")) }
        return kut
    }

    // MARK: rütbe
    static func rutbeGerek(_ r: Int) -> Int { 400 + (r - 1) * 260 + (r - 1) * (r - 1) * 18 }
    /// (rütbe, bu rütbedeki xp, gereken)
    var rutbeDurumu: (Int, Int, Int) { var r = 1, x = rutbeXp; while x >= Self.rutbeGerek(r) { x -= Self.rutbeGerek(r); r += 1 }; return (r, x, Self.rutbeGerek(r)) }
    var rutbe: Int { rutbeDurumu.0 }
    static func rutbeAdi(_ r: Int) -> String { ["Çaylak", "Kum Yolcusu", "Kervancı", "İz Süren", "Kumul Avcısı", "Fırtına Binicisi", "Çöl Kurdu", "Dev Avcısı", "Kum Ustası", "Çölün Efendisi", "Efsane"][min((r - 1) / 3, 10)] }

    // MARK: harcama
    static func ustalikFiyat(_ k: Int) -> Int { [150, 350, 800, 1800, 4000][min(k, 4)] }
    mutating func al(_ g: Gemi) -> Bool { guard !gemiler.contains(g), altin >= g.fiyat else { return false }; altin -= g.fiyat; gemiler.append(g); gemi = g; return true }
    mutating func gelistir(_ g: Gelistirme) -> Bool { let s = seviye(g); guard s < g.enCok, altin >= g.fiyat(s) else { return false }; altin -= g.fiyat(s); atolye[g.rawValue] = s + 1; return true }
    mutating func ustalas(_ s: Silah) -> Bool { let k = ustalik(s); guard k < 5, acik(s), altin >= Self.ustalikFiyat(k) else { return false }; altin -= Self.ustalikFiyat(k); ustalik[s.rawValue] = k + 1; return true }

    // MARK: görevler
    private static let gorevHavuzu: [(String, String, Int, Int)] = [
        ("%d yaratık avla", "oldur", 150, 80), ("%d hurma topla", "hurma", 40, 70), ("%d altın topla", "altin", 150, 70), ("%d dev devir", "boss", 2, 120), ("%d dalga geç", "dalga", 12, 80),
        ("Bir koşuda %d kombo yap", "kombo", 40, 90), ("%d dalgayı hasarsız geç", "hasarsiz", 3, 100), ("%d kez özel güç kullan", "guc", 6, 70), ("%d kart seç", "kart", 15, 70), ("%d silahı evrimleştir", "evrim", 1, 150), ("%d dakika uç", "dakika", 15, 80),
        ("%d Fennek avla", "d.tilki", 40, 70), ("%d Sırtlan avla", "d.sirtlan", 40, 70), ("%d Leş Akbabası avla", "d.akbaba", 30, 70), ("%d yaratığı Güneş Topu ile avla", "s.gunes", 80, 80), ("%d yaratığı Akbaba Füzesi ile avla", "s.fuze", 60, 80), ("%d yaratığı Çöl Alevi ile avla", "s.alev", 60, 80), ("%d yaratığı Kum Saçması ile avla", "s.sacma", 60, 80)]
    /// Üç görevi hep dolu tutar. Zorluk, tamamlanan görev sayısıyla artar.
    mutating func gorevDoldur() {
        gorevler.removeAll { $0.tamam }
        while gorevler.count < 3 {
            var z = Zar(UInt64(gorevNo) &* 7919 &+ 17); gorevNo += 1
            let g = Self.gorevHavuzu[z.tam(Self.gorevHavuzu.count)], k = min(1 + Double(gorevNo) * 0.05, 4)
            if gorevler.contains(where: { $0.sayac == g.1 }) { continue }
            let buyur = !["evrim", "kombo"].contains(g.1), h = buyur ? max(1, Int(Double(g.2) * k)) : g.2, yuvar = h > 50 ? h / 10 * 10 : h
            gorevler.append(Gorev(ad: String(format: g.0, yuvar), sayac: g.1, hedef: yuvar, odul: Int(Double(g.3) * k) / 5 * 5))
        }
    }

    static let basarimlar: [Basarim] = {
        var l: [Basarim] = []
        func k(_ kok: String, _ sayac: String, _ x: [(Int, String, Int)], _ a: String) { for (h, ad, o) in x { l.append(Basarim(id: kok + "\(h)", ad: ad, aciklama: String(format: a, h), sayac: sayac, hedef: h, odul: o)) } }
        k("av", "oldur", [(100, "İlk Kan", 50), (1000, "Avcı", 150), (5000, "Kasırga", 400), (25000, "Çölün Azabı", 1500)], "%d yaratık avla")
        k("dev", "boss", [(1, "Dev Deviren", 100), (10, "Tanrı Katili", 400), (50, "Devlerin Korkusu", 1500)], "%d dev devir")
        k("kombo", "kombo", [(25, "Isınma", 60), (75, "Akış", 250), (150, "Durdurulamaz", 800)], "Bir koşuda %d kombo yap")
        k("hasarsiz", "hasarsiz", [(5, "Tüy Gibi", 100), (50, "Dokunulmaz", 700)], "%d dalgayı hasarsız geç")
        k("evrim", "evrim", [(1, "Evrim", 150), (15, "Darwin", 800)], "%d silahı evrimleştir")
        k("hurma", "hurma", [(200, "Hurma Sever", 120), (2000, "Hurma Kralı", 700)], "%d hurma topla")
        k("altin", "altin", [(1000, "Kese Dolusu", 100), (20000, "Karun", 1000)], "%d altın topla")
        k("sonsuz", "sonsuzDalga", [(15, "Ufka Doğru", 200), (30, "Ufkun Ötesi", 600), (50, "Sonsuzluk", 2000)], "Sonsuz Çöl'de %d. dalgaya ulaş")
        k("seri", "seri", [(3, "Alışkanlık", 150), (7, "Bir Hafta", 500)], "Günün Koşusu'nu %d gün üst üste yap")
        for b in Bolge.allCases { l.append(Basarim(id: "bolge." + b.rawValue, ad: b.ad, aciklama: "\(b.boss.ad) adlı devi yen", sayac: "b." + b.boss.rawValue, hedef: 1, odul: 100 + b.sira * 50)) }
        return l
    }()
    func ilerleme(_ b: Basarim) -> Int { min(say[b.sayac] ?? 0, b.hedef) }

    // MARK: koşu sonu
    private static let enYuksek: Set<String> = ["kombo", "seviye", "sonsuzDalga", "seri"]
    /// Koşuyu kayda işler, kutlanacakları döndürür. bugun: "2026-12-24"
    mutating func isle(_ k: KosuSonucu, bugun: String, dun: String) -> [Kutlama] {
        var kut: [Kutlama] = []
        let eskiRutbe = rutbe, eskiBiten = bitenBolge
        altin += k.altin; rutbeXp += k.puan / 40 + k.bolgeler.count * 120
        var s = k.say; s["dakika"] = (s["sure"] ?? 0) / 60; s["kosu"] = 1
        if k.mod == .sonsuz { s["sonsuzDalga"] = s["dalga"] ?? 0 }
        for (b, y) in k.bolgeler { let a = "\(b).\(k.zorluk.rawValue)"; yildiz[a] = max(yildiz[a] ?? 0, y) }
        if k.puan > (rekor[k.mod.rawValue] ?? 0) { if (rekor[k.mod.rawValue] ?? 0) > 0 { kut.append(Kutlama(tur: .rekor, ad: "Yeni rekor!", alt: "\(k.mod.ad): \(k.puan)")) }; rekor[k.mod.rawValue] = k.puan }
        if k.mod == .gunluk {
            if gunluk.gun != bugun { gunluk.seri = gunluk.gun == dun ? gunluk.seri + 1 : 1; gunluk.gun = bugun; gunluk.enIyi = 0; gunluk.enUzunSeri = max(gunluk.seri, gunluk.enUzunSeri)
                let o = 50 + min(gunluk.seri, 7) * 30; altin += o; kut.append(Kutlama(tur: .seri, ad: "\(gunluk.seri) günlük seri", alt: "Günün Koşusu ödülü", altin: o)) }
            gunluk.enIyi = max(gunluk.enIyi, k.puan); s["seri"] = gunluk.seri
        }
        for (a, x) in s { say[a] = Self.enYuksek.contains(a) ? max(say[a] ?? 0, x) : (say[a] ?? 0) + x }
        for i in gorevler.indices where !gorevler[i].tamam {
            let x = s[gorevler[i].sayac] ?? 0
            gorevler[i].ilerleme = Self.enYuksek.contains(gorevler[i].sayac) ? max(gorevler[i].ilerleme, x) : gorevler[i].ilerleme + x
            if gorevler[i].tamam { altin += gorevler[i].odul; say["gorev", default: 0] += 1; kut.append(Kutlama(tur: .gorev, ad: gorevler[i].ad, alt: "Görev tamam", altin: gorevler[i].odul)) }
        }
        for b in Self.basarimlar where !basarim.contains(b.id) && (say[b.sayac] ?? 0) >= b.hedef { basarim.append(b.id); altin += b.odul; kut.append(Kutlama(tur: .basarim, ad: b.ad, alt: b.aciklama, altin: b.odul)) }
        let r = rutbe
        if r > eskiRutbe {
            let o = (eskiRutbe + 1...r).reduce(0) { $0 + 40 + $1 * 20 }; altin += o
            kut.insert(Kutlama(tur: .rutbe, ad: "Rütbe \(r): \(Self.rutbeAdi(r))", alt: "Rütbe atladın", altin: o), at: 0)
            for x in Silah.allCases where x.rutbe > eskiRutbe && x.rutbe <= r { kut.append(Kutlama(tur: .silah, ad: x.ad, alt: "Yeni silah açıldı", silah: x)) }
        }
        for m in Mod.allCases where m.kilit > eskiBiten && m.kilit <= bitenBolge { kut.append(Kutlama(tur: .mod, ad: m.ad, alt: "Yeni mod açıldı")) }
        kut += seferBitti(k) // en sonda: sonuç ekranı aşağı kayarken görünür kalır
        gorevDoldur(); return kut
    }

    // MARK: saklama
    /// Eski kayıtta eksik alan varsa varsayılanla tamamlar; hiçbir güncelleme kaydı silmez.
    static func coz(_ v: Data) -> Profil? {
        guard let eski = try? JSONSerialization.jsonObject(with: v) as? [String: Any], let bos = try? JSONEncoder().encode(Profil()), let taban = try? JSONSerialization.jsonObject(with: bos) as? [String: Any] else { return nil }
        func birles(_ a: [String: Any], _ b: [String: Any]) -> [String: Any] { a.merging(b) { x, y in if let p = x as? [String: Any], let q = y as? [String: Any] { return birles(p, q) }; return y } }
        guard let d = try? JSONSerialization.data(withJSONObject: birles(taban, eski)) else { return nil }
        return try? JSONDecoder().decode(Profil.self, from: d)
    }
    var veri: Data { (try? JSONEncoder().encode(self)) ?? Data() }
}
