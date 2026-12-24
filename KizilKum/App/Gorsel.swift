import SpriteKit

/// Paketteki 3D basımlar: Gorsel/<ad>.webp (kareler yan yana) + gorsel.json. Adı olmayan görselde çağıran vektör çizime döner.
final class Gorsel: @unchecked Sendable {
    struct Bilgi: Decodable { let kare: Int, w: Double, h: Double, isik: Bool?, capa: Double? }
    struct Kayit { let kareler: [SKTexture], boy: CGSize, isik: Bool, capa: CGFloat; var orta: SKTexture { kareler[kareler.count / 2] } }
    static let ortak = Gorsel()
    let tablo: [String: Bilgi]
    private var dokular: [String: Kayit] = [:], resimler: [String: UIImage] = [:]
    private let kilit = NSLock()
    private init() { tablo = Bundle.main.url(forResource: "gorsel", withExtension: "json").flatMap { try? Data(contentsOf: $0) }.flatMap { try? JSONDecoder().decode([String: Bilgi].self, from: $0) } ?? [:] }

    /// Oyun içi ad ("d.tilki", "m.gunes.true", "golge.b.ejder"…) → basım adı
    static func ad(_ s: String) -> String? {
        var p = s.split(separator: ".").map(String.init); if p.first == "golge" { p.removeFirst() }; guard p.count > 1 else { return nil }
        let on = ["dt": "d", "bt": "b", "guc": "g"][p[0]] ?? p[0]; guard ["d", "b", "g", "y", "dm", "t", "te", "m", "e"].contains(on) else { return nil }
        let a = on + "_" + p[1], t = ortak.tablo; if p.last == "true", t[a + "_2"] != nil { return a + "_2" }; return t[a] != nil ? a : nil
    }
    private func dosya(_ ad: String) -> CGImage? { (Bundle.main.url(forResource: ad, withExtension: "webp") ?? Bundle.main.url(forResource: ad, withExtension: "jpg")).flatMap { UIImage(contentsOfFile: $0.path) }.flatMap { ($0.preparingForDisplay() ?? $0).cgImage } }
    func al(_ ad: String) -> Kayit? {
        kilit.lock(); if let v = dokular[ad] { kilit.unlock(); return v }; kilit.unlock()
        guard let b = tablo[ad], let g = dosya(ad) else { return nil }
        let t = SKTexture(cgImage: g), n = max(b.kare, 1), l = n == 1 ? [t] : (0..<n).map { SKTexture(rect: CGRect(x: Double($0) / Double(n), y: 0, width: 1 / Double(n), height: 1), in: t) }
        let v = Kayit(kareler: l, boy: CGSize(width: b.w, height: b.h), isik: b.isik ?? false, capa: b.capa ?? 0.5); kilit.lock(); dokular[ad] = v; kilit.unlock(); return v
    }
    /// Menüler için tek kare
    func resim(_ ad: String, _ i: Int? = nil) -> UIImage? {
        guard let b = tablo[ad] else { return nil }; let n = max(b.kare, 1), i = min(i ?? n / 2, n - 1), k = "\(ad)#\(i)"
        kilit.lock(); if let v = resimler[k] { kilit.unlock(); return v }; kilit.unlock()
        guard let g = dosya(ad), let c = g.cropping(to: CGRect(x: g.width / n * i, y: 0, width: g.width / n, height: g.height)) else { return nil }
        let v = UIImage(cgImage: c, scale: 2, orientation: .up); kilit.lock(); resimler[k] = v; kilit.unlock(); return v
    }
    /// Verilenlerin dışındaki zeminleri bellekten atar
    func zeminTut(_ l: [Bolge]) { let ad = Set(l.map { "z_" + $0.rawValue }); kilit.lock(); dokular = dokular.filter { !$0.key.hasPrefix("z_") || ad.contains($0.key) }; kilit.unlock() }
    /// Arka planda çağrılır: resmi açar ve ekran kartına yollar
    func zeminHazirla(_ b: Bolge) { if let g = al("z_" + b.rawValue) { SKTexture.preload(g.kareler) {} } }
    /// Açılışta: ilk karşılaşmada takılma olmasın (boss ve zemin sırası gelince)
    func hazirla() { let l = tablo.keys.filter { a in !["b_", "z_", "si_", "k_"].contains { a.hasPrefix($0) } }.sorted().compactMap { al($0)?.kareler.first }; SKTexture.preload(l) {} }
}
