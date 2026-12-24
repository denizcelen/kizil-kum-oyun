import Foundation

/// Bir koşunun başlangıç ayarı
struct KosuAyari: Codable {
    var mod = Mod.sefer
    var bolge = Bolge.kumul
    var gemi = Gemi.sahin
    var silah = Silah.gunes
    var zorluk = Zorluk.dengeli
    var tohum: UInt64 = 1
    var atolye: [String: Int] = [:]
    var ustalik: [String: Int] = [:]
    /// Kartlarda çıkabilecek silahlar
    var acikSilahlar: [Silah] = [.gunes, .sacma, .fuze, .alev]
    /// Günün Koşusu'nun kuralı (nil = yok)
    var kural: Kural?
    /// Cehennem katmanı 1...10 (nil = katmansız). Eski yarım koşuda yoktur, hep seçmeli kalmalı
    var katman: Int?
    func gel(_ g: Gelistirme) -> Int { atolye[g.rawValue] ?? 0 }
}

/// Günün Koşusu kuralları
enum Kural: String, CaseIterable, Codable { case hizli, camTop, suru, hurmaBolluk, karanlik, devler
    var ad: String { switch self { case .hizli: "Hızlı Çöl"; case .camTop: "Camdan Top"; case .suru: "Sürü Zamanı"; case .hurmaBolluk: "Hurma Bolluğu"; case .karanlik: "Gece Uçuşu"; case .devler: "Devler Ülkesi" } }
    var aciklama: String { switch self { case .hizli: "Her şey %25 hızlı, deneyim bol."; case .camTop: "Hasarın iki katı, canın yarısı."; case .suru: "Daha çok ama daha zayıf düşman."; case .hurmaBolluk: "Özel güç çok daha çabuk dolar."; case .karanlik: "Yalnız geminin çevresi aydınlık."; case .devler: "Az ama iri ve inatçı düşman." } }
}

/// Seviye atlayınca gösterilen seçenek
struct KartSecenek: Codable, Equatable, Identifiable {
    enum Tur: Codable, Equatable { case silah(Silah), pasif(Kart), altin(Int), can }
    var tur: Tur
    /// Seçilince ulaşılacak seviye (silah 1...10, pasif 1...5)
    var seviye = 1
    var id: String { switch tur { case .silah(let s): "s" + s.rawValue; case .pasif(let k): "k" + k.rawValue; case .altin: "altin"; case .can: "can" } }
    var evrim: Bool { if case .silah = tur { return seviye >= 10 }; return false }
    var ad: String { switch tur { case .silah(let s): evrim ? s.evrimAd : s.ad; case .pasif(let k): k.ad; case .altin: "Altın Kese"; case .can: "Su Molası" } }
    var aciklama: String { switch tur { case .silah(let s): evrim ? s.evrimAciklama : seviye == 1 ? s.aciklama : Denge.seviyeMetni(s, seviye); case .pasif(let k): k.aciklama; case .altin(let n): "\(n) altın kazan"; case .can: "%30 can doldur" } }
    var etiket: String { switch tur { case .silah: evrim ? "EVRİM" : seviye == 1 ? "YENİ SİLAH" : "SEVİYE \(seviye)"; case .pasif: seviye == 1 ? "YENİ" : "SEVİYE \(seviye)"; default: "ÖDÜL" } }
    var renk: Renk { switch tur { case .silah(let s): s.renk; case .pasif(let k): k.renk; case .altin: Renk(0xFFC93C); case .can: Renk(0x4FB5E6) } }
}

struct BolgeOzeti: Codable { var bolge: Bolge, yildiz: Int, altin: Int, puan: Int, oldur: Int, enKombo: Int, sure: Int, sonraki: Bolge? }

/// Saklanan yarım koşu ("Kaldığın yerden devam"). Her modda, düşmansız anlarda alınır.
struct YarimKosu: Codable { var ayar: KosuAyari, bolge: Bolge, silahlar: [String: Int], kartlar: [String: Int], can: Double, seviye: Int, xp: Double, sonuc: KosuSonucu, ozel: Double, yeniden: Int, simurg: Int
    /// Bölge içindeki yer. Eski kayıtta yoktur (nil): koşu bölgenin başından sürer
    var yer: KosuYeri? }

/// Koşunun bölge içindeki yeri: biten dalga, bekleyen kartlar, yerde kalan eşyalar, zarın durumu
struct KosuYeri: Codable {
    struct EsyaKaydi: Codable { var tur: Esya, konum: V, deger: Double }
    var dalga: Int, bolgeSayisi: Int, bekleyenKart: Int, kalkan: Int, kombo: Int, komboSure: Double, zaman: Double, bolgeHasar: Double, bitisSayaci: Double
    var basAltin: Int, basPuan: Int, basOldur: Int, basZaman: Double
    var zar: Zar, esyalar: [EsyaKaydi]
    /// Açık kart ekranı (nil = kapalı): kapatıp açmak kartları değiştirmez
    var kartlar: [KartSecenek]?
    /// Açık bölge sonu ekranı
    var ozet: BolgeOzeti?
}
