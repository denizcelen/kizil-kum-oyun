import Foundation
import QuartzCore

/// Akıcılık ölçümü, yalnız benzetimde: `-olcum` dört bölge geçişini ölçüp Documents/olcum.txt'ye yazar.
/// `-mod sonsuz` ile penceresiz geçişte müziği dener.
/// `-eski` önceden hazırlığı ve pencerede durmayı kapatır (önce/sonra karşılaştırması). Telefonda hepsi boştur.
enum Olcum {
    #if targetEnvironment(simulator)
    static let eski = CommandLine.arguments.contains("-eski")
    private static let kilit = NSLock()
    nonisolated(unsafe) private static var son = 0.0, araliklar: [Double] = [], muzikler: [String] = [], sifir = 0.0, gunluk: [String] = []
    static func kare() { let t = CACurrentMediaTime(); kilit.withLock { if son > 0 { araliklar.append((t - son) * 1000); if t - son > 0.025 { gunluk.append(String(format: "[%.0f ms kare @%.2f]", (t - son) * 1000, t - sifir)) } }; son = t } }
    /// Hazırlık işlerinin başı (+) ve sonu (-): geciken kareyle aynı ana denk geliyor mu
    static func olay(_ ad: String) { let t = CACurrentMediaTime(); kilit.withLock { gunluk.append(String(format: "%@ @%.2f", ad, t - sifir)) } }
    private static func gunlukAl() -> String { kilit.withLock { defer { gunluk = []; sifir = CACurrentMediaTime() }; return gunluk.joined(separator: " ") } }
    static func muzik(_ ad: String, _ s: Double) { kilit.withLock { muzikler.append("\(ad) \(Int(s * 1000)) ms") } }
    /// Biriken kare aralıklarını (ms) ve müzik gecikmelerini verir, sıfırdan başlar
    private static func al(sifirla: Bool = false) -> (kareler: [Double], muzikler: [String]) { kilit.withLock { defer { araliklar = []; muzikler = []; if sifirla { son = 0 } }; return (araliklar, muzikler) } }
    private static var islemci: Double { var u = rusage(); getrusage(RUSAGE_SELF, &u); return Double(u.ru_utime.tv_sec + u.ru_stime.tv_sec) + Double(u.ru_utime.tv_usec + u.ru_stime.tv_usec) / 1e6 }

    @MainActor static func gecisler(_ d: Depo) async {
        var satir = ["ÖLÇÜM \(eski ? "ÖNCE" : "SONRA")"]
        func bekle(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
        if let o = d.oyun, o.ayar.mod == .sonsuz {
            for _ in 0..<3 { await bekle(4); o.o.can = o.o.enCan; _ = al(); o.bitisSayaci = 0.05; await bekle(2); satir.append("sonsuz, bölge \(o.bolge.rawValue): çalan \(al().muzikler.joined(separator: ", "))") }
        } else { for _ in 0..<4 {
            await bekle(5); guard let o = d.oyun, let s = o.gelecekBolge else { break }
            o.o.can = o.o.enCan; let oynarken = al().kareler; satir.append("  oynarken (sn): " + gunlukAl())
            o.evre = .bolge(BolgeOzeti(bolge: o.bolge, yildiz: 3, altin: 312, puan: 18450, oldur: 143, enKombo: 61, sure: 168, sonraki: s))
            await bekle(1.8); _ = al(); let c = islemci; await bekle(1.5); let pencerede = al(sifirla: true).kareler.count, yuk = (islemci - c) / 1.5 * 100
            _ = gunlukAl(); kare(); d.sonrakiBolge(); await bekle(2); let g = al()
            satir.append("\(s.rawValue): en uzun kare \(yaz(g.kareler.max())) ms, 25 ms üstü \(g.kareler.filter { $0 > 25 }.count) kare (oynarken en uzun \(yaz(oynarken.max()))) | müzik \(g.muzikler.isEmpty ? "2 sn içinde başlamadı" : g.muzikler.joined(separator: ", ")) | pencerede \(pencerede) kare, işlemci %\(Int(yuk))")
        } }
        satir.append("BİTTİ"); try? satir.joined(separator: "\n").write(to: .documentsDirectory.appending(path: "olcum.txt"), atomically: true, encoding: .utf8)
    }
    private static func yaz(_ x: Double?) -> String { x.map { String(format: "%.1f", $0) } ?? "yok" }
    #else
    static let eski = false
    @inline(__always) static func kare() {}
    @inline(__always) static func olay(_ ad: String) {}
    @inline(__always) static func muzik(_ ad: String, _ s: Double) {}
    #endif
}
