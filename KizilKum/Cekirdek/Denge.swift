import Foundation

// Bütün sayısal denge burada. Değiştirince: test/calistir.sh (bot koşuları ölçer).

struct SilahDeger { var hasar: Double, aralik: Double, adet = 1, delme = 0, alan = 0.0, hiz = 0.0, sure = 0.0 }
struct DusmanDeger { var can: Double, hiz: Double, r: Double, xp: Int, puan: Int, atis: Double, temas = 16.0 }

enum Denge {
    static func silah(_ s: Silah, _ L: Int) -> SilahDeger {
        let e = L >= 10, k = 1 + 0.15 * Double(L - 1), E = e ? 1.35 : 1
        func n(_ b: Int, _ esik: Int...) -> Int { b + esik.filter { L >= $0 }.count }
        switch s {
        case .gunes: return SilahDeger(hasar: 9 * k * E, aralik: 0.21 - Double(L) * 0.004, adet: n(1, 3, 5, 8, 10), delme: e ? 1 : 0, hiz: 620)
        case .sacma: return SilahDeger(hasar: 6.4 * k, aralik: 0.66 - Double(L) * 0.012, adet: n(5, 2, 4, 5, 7, 9, 10, 10), delme: L >= 6 ? 1 : 0, hiz: 540, sure: e ? 0.9 : 0.36 + Double(L) * 0.012)
        case .fuze: return SilahDeger(hasar: 19 * k, aralik: 1.15 - Double(L) * 0.03, adet: n(1, 3, 5, 8, 10), alan: 30 + Double(L) * 2, hiz: 330)
        case .simsek: return SilahDeger(hasar: 14 * k * E, aralik: 0.95 - Double(L) * 0.03, adet: n(2, 2, 4, 5, 7, 9, 10), alan: 105 + Double(L) * 4)
        case .alev: return SilahDeger(hasar: 2.9 * k * E, aralik: 0.075, adet: e ? 3 : 1, delme: 3, alan: 13 + Double(L) * 0.9, hiz: 330, sure: 0.40 + Double(L) * 0.022)
        case .hilal: return SilahDeger(hasar: 13 * k * E, aralik: 1.35 - Double(L) * 0.035, adet: n(1, 4, 7, 10), delme: 99, alan: 15 + Double(L) * 0.7 + (e ? 8 : 0), hiz: 430)
        case .testere: return SilahDeger(hasar: 10 * k, aralik: 0.34, adet: n(2, 3, 6, 9) + (e ? 4 : 0), alan: 50 + Double(L) * 2, hiz: 3.6 + Double(L) * 0.12)
        case .cam: return SilahDeger(hasar: 27 * k, aralik: 1.55 - Double(L) * 0.045, adet: n(1, 5, 9), alan: 44 + Double(L) * 3, hiz: 340)
        case .ayaz: return SilahDeger(hasar: 9 * k * E, aralik: 0.52 - Double(L) * 0.014, adet: n(1, 4, 7, 10), delme: n(0, 6), hiz: 520, sure: 1.4 + Double(L) * 0.1)
        case .zehir: return SilahDeger(hasar: 5 * k * E, aralik: 0.55 - Double(L) * 0.015, adet: n(1, 3, 6, 9), hiz: 470, sure: 3.5)
        case .serap: return SilahDeger(hasar: 34 * k * (e ? 0.75 : 1), aralik: 0.1, adet: e ? 3 : 1, alan: 9 + Double(L) * 0.9)
        case .hortum: return SilahDeger(hasar: 24 * k * E, aralik: 3.4 - Double(L) * 0.11, adet: n(1, 6), alan: 40 + Double(L) * 2.4 + (e ? 22 : 0), hiz: 120, sure: 2.6 + Double(L) * 0.1)
        case .sahin: return SilahDeger(hasar: 11 * k, aralik: 0.62 - Double(L) * 0.014, adet: n(1, 4, 8, 10), hiz: 560)
        case .mizrak: return SilahDeger(hasar: 46 * k * E, aralik: 1.5 - Double(L) * 0.05, adet: n(1, 6), delme: 99, alan: 9, hiz: 900)
        }
    }
    static func seviyeMetni(_ s: Silah, _ L: Int) -> String {
        let a = silah(s, L - 1), b = silah(s, L); var m: [String] = []
        if b.adet > a.adet { m.append("+\(b.adet - a.adet) " + (s == .simsek ? "sıçrama" : s == .testere ? "testere" : s == .sahin ? "şahin" : s == .hortum ? "hortum" : "mermi")) }
        if b.delme > a.delme { m.append("+\(b.delme - a.delme) delme") }
        m.append("Hasar +\u{2060}%\(Int((b.hasar / a.hasar - 1) * 100 + 0.5))")
        if b.aralik < a.aralik * 0.985 { m.append("Hız +\u{2060}%\(Int((a.aralik / b.aralik - 1) * 100 + 0.5))") }
        if m.count < 3, b.alan > a.alan * 1.02 { m.append("Alan +\u{2060}%\(Int((b.alan / a.alan - 1) * 100 + 0.5))") }
        return m.prefix(3).map { $0.replacingOccurrences(of: " ", with: "\u{00A0}") }.joined(separator: "\u{00A0}· ")
    }

    static func dusman(_ d: Dusman) -> DusmanDeger {
        switch d {
        case .tilki: DusmanDeger(can: 20, hiz: 95, r: 15, xp: 1, puan: 10, atis: 5.5)
        case .cingirak: DusmanDeger(can: 30, hiz: 70, r: 16, xp: 1, puan: 15, atis: 4.2)
        case .akbaba: DusmanDeger(can: 32, hiz: 85, r: 18, xp: 1, puan: 15, atis: 3.4)
        case .sirtlan: DusmanDeger(can: 26, hiz: 130, r: 16, xp: 1, puan: 14, atis: 6.5)
        case .kirpi: DusmanDeger(can: 36, hiz: 55, r: 15, xp: 1, puan: 16, atis: 99)
        case .kaktus: DusmanDeger(can: 70, hiz: 38, r: 18, xp: 2, puan: 28, atis: 3.6)
        case .varan: DusmanDeger(can: 58, hiz: 60, r: 18, xp: 2, puan: 26, atis: 3.8)
        case .tatu: DusmanDeger(can: 64, hiz: 165, r: 16, xp: 2, puan: 26, atis: 99, temas: 20)
        case .kobra: DusmanDeger(can: 52, hiz: 50, r: 18, xp: 2, puan: 26, atis: 3.3)
        case .devekusu: DusmanDeger(can: 44, hiz: 185, r: 18, xp: 2, puan: 24, atis: 2.4)
        case .yarasa: DusmanDeger(can: 12, hiz: 120, r: 12, xp: 1, puan: 8, atis: 99, temas: 9)
        case .vatoz: DusmanDeger(can: 62, hiz: 75, r: 20, xp: 2, puan: 28, atis: 3.6)
        case .mumya: DusmanDeger(can: 54, hiz: 42, r: 18, xp: 2, puan: 28, atis: 3.8)
        case .iskelet: DusmanDeger(can: 60, hiz: 48, r: 19, xp: 2, puan: 30, atis: 4)
        case .golem: DusmanDeger(can: 120, hiz: 34, r: 23, xp: 3, puan: 42, atis: 4.6, temas: 22)
        case .golemcik: DusmanDeger(can: 26, hiz: 90, r: 13, xp: 1, puan: 12, atis: 99, temas: 10)
        case .cin: DusmanDeger(can: 56, hiz: 60, r: 18, xp: 2, puan: 32, atis: 2.7)
        case .testi: DusmanDeger(can: 80, hiz: 30, r: 19, xp: 2, puan: 34, atis: 99)
        case .sfenks: DusmanDeger(can: 130, hiz: 26, r: 22, xp: 3, puan: 46, atis: 4.4)
        case .camgoz: DusmanDeger(can: 60, hiz: 46, r: 16, xp: 2, puan: 36, atis: 4.4)
        case .kurt: DusmanDeger(can: 74, hiz: 120, r: 19, xp: 2, puan: 34, atis: 3.8)
        case .yengec: DusmanDeger(can: 96, hiz: 74, r: 21, xp: 3, puan: 38, atis: 3.4)
        case .semender: DusmanDeger(can: 78, hiz: 84, r: 18, xp: 2, puan: 36, atis: 3.2)
        case .ruh: DusmanDeger(can: 66, hiz: 82, r: 17, xp: 2, puan: 38, atis: 3.5)
        }
    }
    /// Bölge sırasına göre düşman canı çarpanı
    static let bolgeCan: [Double] = [1, 1.65, 2.6, 3.9, 5.5, 7.4, 9.8, 12.8, 16.5]
    static func bolgeHasar(_ i: Int) -> Double { 1 + Double(i) * 0.085 }
    static let bossCan: [Boss: Double] = [.ejder: 1500, .kanat: 1650, .uckobra: 1900, .mamut: 2100, .firavun: 2100, .kale: 2350, .aykurdu: 2200, .obsidyen: 2600, .tanri: 3300, .serap: 2400]
    static let zorCan = [0.72, 1.0, 1.5], zorHasar = [0.6, 1.0, 1.45], zorAtis = [1.3, 1.0, 0.8], zorMermi = [0.82, 1.0, 1.14]
    /// Sıyırma: mermi bu kadar yakından geçip vurmazsa özel güç dolar (hurma 4 verir); arka arkaya sayılmasın diye kısa ara
    static let siyirmaUzaklik = 30.0, siyirmaGuc = 2.0, siyirmaAra = 0.12
    /// Sersemletme: hasar birikimi (cana oranla, saniyede sersemSonum kadar söner) eşiği geçince düşman durur, dalışı ya da atışı bozulur. Kalkan kırılınca da olur.
    static let sersemEsik = 0.5, sersemEsikElit = 0.3, sersemSonum = 0.8, sersemSure = 0.40, sersemKalkan = 0.70, sersemAra = 2.6
    /// Dalış öncesi gerilme; atıştan önce şişmenin görünme süresi
    static let gerilme = 0.42, atisIsareti = 0.30, enCokDalan = 4
    /// Vuruş durağı: iri düşman ölünce, gemi vurulunca, dev öfkelenince düşman tarafı kısacık donar (gemi donmaz)
    static let durusOlum = 0.05, durusHasar = 0.09, durusDev = 0.14, durusAra = 0.5
    /// Cehennem katmanları (1...10): düşman canı ve hasarı her katmanda bu oranla büyür
    static let katmanSayisi = 10, katmanCan = 1.06, katmanHasar = 1.03
    /// L. seviyeden L+1'e gereken deneyim
    static func xpGerek(_ L: Int) -> Double { 7 + Double(L) * 2.5 + pow(Double(L), 1.55) * 0.30 }

    static let havuz: [Bolge: [Dusman]] = [
        .kumul: [.tilki, .kirpi, .akbaba, .sirtlan], .kanyon: [.akbaba, .sirtlan, .yarasa, .devekusu, .tatu], .vaha: [.cingirak, .kobra, .kaktus, .varan, .yarasa],
        .kemik: [.iskelet, .sirtlan, .mumya, .akbaba, .kirpi], .harabe: [.mumya, .testi, .cin, .golem, .sfenks, .iskelet], .tuz: [.yengec, .vatoz, .camgoz, .tatu, .golem],
        .gece: [.kurt, .yarasa, .cin, .kobra, .vatoz], .cam: [.semender, .camgoz, .golem, .varan, .tatu], .firtina: [.ruh, .cin, .semender, .kurt, .sfenks, .camgoz]]
    static let tuzaklar: [Bolge: [Tuzak]] = [
        .kumul: [.goktasi, .mayin, .sahte], .kanyon: [.kaya, .goktasi, .hortum], .vaha: [.zehir, .girdap, .mayin], .kemik: [.girdap, .kaya, .sahte, .goktasi], .harabe: [.cit, .mayin, .sahte],
        .tuz: [.gayzer, .cit, .girdap], .gece: [.ayaz, .goktasi, .hortum], .cam: [.gayzer, .cit, .goktasi, .mayin], .firtina: [.hortum, .cit, .goktasi, .girdap, .ayaz]]
}
