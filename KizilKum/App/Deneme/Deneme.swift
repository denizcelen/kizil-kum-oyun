#if targetEnvironment(simulator)
import SwiftUI

/// Yalnız benzetimde: ekran görüntüsü için uygulamayı istenen duruma getirir (telefona giden pakette yoktur).
/// -sayfa hangar | -kosu 3 (bölge) -mod sonsuz -dalga 5 -bot | -pencere kart | -zengin | -devam (diskteki yarım koşuyu açar) | -olcum [-eski] (bölge geçişini ölçer)
@MainActor enum Deneme {
    static func arg(_ a: String) -> String? { let l = CommandLine.arguments; return l.firstIndex(of: a).flatMap { $0 + 1 < l.count ? l[$0 + 1] : nil } }
    static func kur(_ d: Depo) {
        if CommandLine.arguments.contains("-zengin") {
            var p = Profil(); p.altin = 2480; p.rutbeXp = 9000; p.gemiler = [.sahin, .engerek, .tosbaga, .firuze]; p.gemi = .firuze; p.egitimBitti = true
            for b in Bolge.allCases.prefix(5) { p.yildiz["\(b.rawValue).1"] = 1 + b.sira % 3; p.say["b.\(b.boss.rawValue)"] = 2 }
            for x in Dusman.allCases.prefix(17) { p.say["d.\(x.rawValue)"] = 30 + x.sira * 7 }; p.say["oldur"] = 1240; p.say["boss"] = 7; p.atolye = ["govde": 3, "namlu": 4, "cekim": 2]; p.ustalik = ["gunes": 2]; p.rekor = ["sefer": 84210, "sonsuz": 51200]; p.gorevDoldur(); p.gorevler[0].ilerleme = p.gorevler[0].hedef / 2; d.p = p
        }
        if let k = arg("-katman").flatMap(Int.init) { // k katman bitmiş, mühürler yarım, hepsi alınmış
            for b in Bolge.allCases { d.p.yildiz["\(b.rawValue).2"] = 2; d.p.say["b.\(b.boss.rawValue)"] = 3 }; d.p.zorluk = .cehennem; d.p.katmanAcik = k + 1; d.p.katman = d.p.enUstKatman; d.p.rutbeXp = 90000; d.p.gemiler = Gemi.allCases
            d.p.gemiMuhru = [.sahin, .firuze, .kor]; d.p.silahMuhru = [.gunes, .alev, .simsek]; d.p.iz = arg("-iz").flatMap { Iz(rawValue: $0) }; if let g = arg("-gemi").flatMap({ Gemi(rawValue: $0) }) { d.p.gemi = g }
        }
        if let s = arg("-sayfa") { d.sayfa = ["sefer": .sefer, "hangar": .hangar, "atolye": .atolye, "gorevler": .gorevler, "defter": .defter, "ayarlar": .ayarlar][s] ?? .ana }
        if let k = arg("-kosu"), let n = Int(k) {
            d.basla(arg("-mod").flatMap { Mod(rawValue: $0) } ?? .sefer, bolge: Bolge.allCases[n]); if let o = d.oyun { while case .kart(let l) = o.evre { o.kartSec(l.count - 1) }
                if let s = arg("-silahlar") { o.silahlar = s.split(separator: ",").compactMap { let y = $0.split(separator: ":"); return Silah(rawValue: String(y[0])).map { ($0, Int(y[1]) ?? 1) } } }
                if let w = arg("-dalga"), let w = Int(w) { o.dalga = w - 1 }; o.o.can = o.o.enCan }
        }
        if CommandLine.arguments.contains("-devam") { d.devamEt() }
        if CommandLine.arguments.contains("-olcum") { Task { await Olcum.gecisler(d) } }
        if arg("-pencere") == "hemen" { d.duraklat() } // dalga başlamadan durur: arkaya geçiş kaydı bununla denenir
        if arg("-pencere") == "kart" { d.kartlar = [KartSecenek(tur: .silah(.gunes), seviye: 10), KartSecenek(tur: .silah(.sacma), seviye: 2), KartSecenek(tur: .pasif(.kritik), seviye: 2)]; Task { try? await Task.sleep(for: .seconds(2)); d.oyun?.evre = .kart(d.kartlar) } }
        // Boss sonrası gibi: kart ekranı kapanır kapanmaz yenisi gelir, 6 kez. Sonunda oyun sürüyor olmalı
        if arg("-pencere") == "ustuste" { Task { try? await Task.sleep(for: .seconds(2)); var n = 0; while n < 6, let o = d.oyun { if case .oynuyor = o.evre, o.bekleyenKart == 0 { o.bekleyenKart = 1; n += 1 }; try? await Task.sleep(for: .milliseconds(30)) } } }
        if arg("-pencere") == "bolge" { Task { try? await Task.sleep(for: .seconds(2)); d.oyun?.evre = .bolge(BolgeOzeti(bolge: .kanyon, yildiz: 3, altin: 312, puan: 18450, oldur: 143, enKombo: 61, sure: 168, sonraki: .vaha)) } }
        // Tam sefer bitmiş gibi: katman ve mühür kutlamaları
        if arg("-pencere") == "tamsefer" { Task { try? await Task.sleep(for: .seconds(2)); for b in Bolge.allCases { d.oyun?.bolgeler[b.rawValue] = 2 }; d.oyun?.silahlar = [(d.p.baslangicSilahi, 10)]; d.oyun?.evre = .bolge(BolgeOzeti(bolge: .firtina, yildiz: 2, altin: 900, puan: 98450, oldur: 943, enKombo: 61, sure: 968, sonraki: nil)); d.birak() } }
        if arg("-pencere") == "duraklat" { Task { try? await Task.sleep(for: .seconds(2)); d.duraklat() } }
        if arg("-pencere") == "sonuc" { Task { try? await Task.sleep(for: .seconds(2)); d.birak() } }
    }
}
#endif
