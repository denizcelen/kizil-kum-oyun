import SwiftUI
import Observation

enum Sayfa: Hashable { case ana, sefer, hangar, atolye, gorevler, defter, ayarlar, oyun, sonuc }

/// Uygulamanın tek durumu: kayıt + hangi sayfa + süren koşu.
@MainActor @Observable final class Depo {
    var p: Profil { didSet { if !yukleniyor { kaydetSonra() } } }
    var sayfa = Sayfa.ana
    /// Süren koşu (yalnız .oyun sayfasında)
    var oyun: Oyun?
    /// Oyunun üstündeki pencere
    var pencere = Pencere.yok
    var yarim: YarimKosu?
    var sonuc: (kosu: KosuSonucu, kutlamalar: [Kutlama])?
    enum Pencere: Equatable { case yok, duraklat, kart, bolge
        static func == (a: Pencere, b: Pencere) -> Bool { "\(a)" == "\(b)" } }
    /// Kart ekranında gösterilenler
    var kartlar: [KartSecenek] = []
    private(set) var kartNo = 0
    var ozet: BolgeOzeti?
    private var yukleniyor = false
    private var bekleyen: Task<Void, Never>?
    private static let dosya = URL.documentsDirectory.appending(path: "kayit.json"), yarimDosya = URL.documentsDirectory.appending(path: "yarim.json")

    init() {
        p = (try? Data(contentsOf: Self.dosya)).flatMap(Profil.coz) ?? Profil()
        yarim = (try? Data(contentsOf: Self.yarimDosya)).flatMap { try? JSONDecoder().decode(YarimKosu.self, from: $0) }
        p.gorevDoldur()
    }
    private func kaydetSonra() { bekleyen?.cancel(); bekleyen = Task { try? await Task.sleep(for: .milliseconds(300)); if !Task.isCancelled { kaydet() } } }
    func kaydet() { try? p.veri.write(to: Self.dosya, options: .atomic) }
    private func yarimYaz() { if let y = yarim, let d = try? JSONEncoder().encode(y) { try? d.write(to: Self.yarimDosya, options: .atomic) } else { try? FileManager.default.removeItem(at: Self.yarimDosya) } }

    // MARK: koşu
    static func gun(_ kay: Int = 0) -> String { let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"; return f.string(from: Calendar.current.date(byAdding: .day, value: kay, to: Date())!) }
    /// Günün Koşusu herkes için aynı: tarih → tohum, gemi, kural
    var gunun: KosuAyari {
        var a = KosuAyari(); a.mod = .gunluk; a.tohum = UInt64(Self.gun().filter(\.isNumber)) ?? 1; var z = Zar(a.tohum)
        a.gemi = z.sec(Gemi.allCases); a.silah = a.gemi.silah; a.kural = z.sec(Kural.allCases); a.bolge = z.sec(Array(Bolge.allCases.prefix(6))); a.acikSilahlar = Silah.allCases; return a
    }
    func basla(_ mod: Mod, bolge: Bolge = .kumul) {
        var a = mod == .gunluk ? gunun : KosuAyari()
        if mod != .gunluk { a.mod = mod; a.bolge = bolge; a.gemi = p.gemi; a.silah = p.baslangicSilahi; a.zorluk = p.zorluk; a.tohum = .random(in: 1...UInt64.max / 2); a.atolye = p.atolye; a.ustalik = p.ustalik; a.acikSilahlar = p.acikSilahlar }
        yarim = nil; yarimYaz(); ac(Oyun(a))
    }
    func devamEt() { if let y = yarim { ac(Oyun(devam: y)) } }
    private func ac(_ o: Oyun) { oyun = o; pencere = .yok; ozet = nil; sayfa = .oyun; Ses.ortak.muzik(o.muzik) }
    func duraklat() { if sayfa == .oyun, pencere == .yok { pencere = .duraklat; Ses.ortak.kis(true) } }
    func surdur() { pencere = .yok; Ses.ortak.kis(false) }
    func kartSec(_ i: Int) { guard pencere == .kart, let o = oyun, kartlar.indices.contains(i) else { return }; o.kartSec(i); guncelle() }
    var yenidenHakki: Int { oyun?.yeniden ?? 0 }
    func yenidenCek() { guard pencere == .kart, let o = oyun else { return }; o.yenidenCek(); guncelle() }
    /// Bölge bitince: sonraki bölgeye geç
    func sonrakiBolge() { guard pencere == .bolge, let o = oyun else { return }; o.sonrakiBolge(); yarim = o.yarim; yarimYaz(); pencere = .yok; ozet = nil; Ses.ortak.muzik(o.muzik); Ses.ortak.kis(false) }
    /// Koşuyu bırak (duraklatmadan ya da bölge arasından)
    func birak() { oyun?.birak(); guncelle() }
    /// Bölge arasında çık, sefer saklansın
    func saklaCik() { guard let o = oyun, pencere == .bolge else { return }; o.sonrakiBolge(); yarim = o.yarim; yarimYaz(); kapat() }
    private func kapat() { oyun = nil; pencere = .yok; ozet = nil; sayfa = .ana; Ses.ortak.kis(false); Ses.ortak.muzik(.menu) }
    /// Sahne her kare sonunda çağırır: motor durumunu pencerelere yansıtır
    func guncelle() {
        guard let o = oyun else { return }
        switch o.evre {
        case .oynuyor: if pencere == .kart { pencere = .yok; Ses.ortak.kis(false) }
        case .kart(let l): if kartNo != o.kartNo || pencere != .kart { kartlar = l; kartNo = o.kartNo; pencere = .kart; Ses.ortak.kis(true) }
            #if targetEnvironment(simulator)
            if CommandLine.arguments.contains("-eskikart") { kartNo = 0 } // GEÇİCİ: düzeltmeden önceki davranış, karşılaştırma için
            #endif
        case .bolge(let z): if pencere != .bolge { ozet = z; pencere = .bolge; Ses.ortak.kis(true) }
        case .bitti:
            let k = o.sonuc; let kut = p.isle(k, bugun: Self.gun(), dun: Self.gun(-1)); kaydet()
            yarim = nil; yarimYaz(); sonuc = (k, kut); oyun = nil; pencere = .yok; sayfa = .sonuc; Ses.ortak.kis(false); Ses.ortak.muzik(.menu)
        }
    }
}
