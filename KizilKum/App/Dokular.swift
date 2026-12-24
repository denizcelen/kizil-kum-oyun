import SpriteKit

/// Resim → SpriteKit dokuları. Bir kez basılır, sonra saklanır.
final class Dokular: @unchecked Sendable {
    static let ortak = Dokular()
    struct Parcacik { let doku: SKTexture, boy: CGSize, capa: CGPoint, parca: Parca }
    private var parcali: [String: [Parcacik]] = [:], tekli: [String: (SKTexture, CGSize, CGPoint)] = [:]
    private let kilit = NSLock()
    let olcek = Double(UITraitCollection.current.displayScale > 2 ? 3 : 2)

    func parcalar(_ ad: String, _ r: () -> Resim) -> [Parcacik] {
        kilit.lock(); if let v = parcali[ad] { kilit.unlock(); return v }; kilit.unlock()
        let l = r().parcalar.compactMap { p -> Parcacik? in
            guard let (g, b, c) = Cizici.goruntu(p.katmanlar, sinir: p.sinir, olcek: olcek) else { return nil }; let t = SKTexture(cgImage: g); return Parcacik(doku: t, boy: b, capa: c, parca: p) }
        kilit.lock(); parcali[ad] = l; kilit.unlock(); return l
    }
    /// Bütün parçalar tek dokuda (mermi, efekt, zemin)
    func tek(_ ad: String, olcek k: Double? = nil, sinir s: (V, V)? = nil, _ r: () -> Resim) -> (SKTexture, CGSize, CGPoint) {
        kilit.lock(); if let v = tekli[ad] { kilit.unlock(); return v }; kilit.unlock()
        if s == nil, let a = Gorsel.ad(ad), let g = Gorsel.ortak.al(a) { let b = ad.hasSuffix(".true") && !a.hasSuffix("_2") ? 1.3 : 1, v = (g.orta, CGSize(width: g.boy.width * b, height: g.boy.height * b), CGPoint(x: 0.5, y: g.capa)); kilit.lock(); tekli[ad] = v; kilit.unlock(); return v }
        let r = r(), s = s ?? r.sinir, o = k ?? olcek, en = max(ceil((s.1.x - s.0.x) * o), 1), boy = max(ceil((s.1.y - s.0.y) * o), 1)
        guard let c = CGContext(data: nil, width: Int(en), height: Int(boy), bitsPerComponent: 8, bytesPerRow: 0, space: Cizici.uzay, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return (SKTexture(), .zero, .zero) }
        c.translateBy(x: 0, y: boy); c.scaleBy(x: o, y: -o); c.translateBy(x: -s.0.x, y: -s.0.y)
        for p in r.parcalar { let h = Cizici.hal(p, 0); c.saveGState(); c.translateBy(x: h.konum.x, y: h.konum.y); c.rotate(by: h.aci); c.scaleBy(x: h.olcek.x, y: h.olcek.y); if p.isik { c.setBlendMode(.plusLighter) }; for x in p.katmanlar { Cizici.ciz(x, c) }; c.restoreGState() }
        let v = (c.makeImage().map { SKTexture(cgImage: $0) } ?? SKTexture(), CGSize(width: en / o, height: boy / o), CGPoint(x: -s.0.x * o / en, y: 1 + s.0.y * o / boy))
        kilit.lock(); tekli[ad] = v; kilit.unlock(); return v
    }
    private var merkezler: [String: CGPoint] = [:]
    /// Vektör çizimin orta noktası: çarpma daireleri ve ışın uçları ona göre
    func merkez(_ ad: String, _ r: () -> Resim) -> CGPoint { kilit.lock(); if let v = merkezler[ad] { kilit.unlock(); return v }; kilit.unlock(); let (a, b) = r().sinir, m = CGPoint(x: (a.x + b.x) / 2, y: -(a.y + b.y) / 2); kilit.lock(); merkezler[ad] = m; kilit.unlock(); return m }
    func bosalt(_ on: String) { kilit.lock(); tekli = tekli.filter { !$0.key.hasPrefix(on) }; kilit.unlock() }

    /// Açılışta arka planda: ilk karşılaşmada takılma olmasın
    func hazirla() {
        Gorsel.ortak.hazirla(); func yok(_ a: String) -> Bool { Gorsel.ad(a) == nil }
        for e in Efekt.allCases { _ = tek("e." + e.rawValue) { EfektResim.al(e) } }
        for m in DusmanMermi.allCases { _ = tek("dm." + m.rawValue) { DusmanMermiResim.al(m) } }
        for e in Esya.allCases { _ = tek("y." + e.rawValue) { EsyaResim.al(e) } }
        for s in Silah.allCases { for e in [false, true] { _ = tek("m.\(s.rawValue).\(e)") { SilahResim.mermi(s, evrim: e) } } }
        for d in Dusman.allCases where yok("d." + d.rawValue) { _ = parcalar("d." + d.rawValue) { DusmanResim.al(d) }; _ = tek("dt." + d.rawValue) { DusmanResim.al(d) } }
        for t in Tuzak.allCases { if yok("t." + t.rawValue) { _ = parcalar("t." + t.rawValue) { TuzakResim.al(t) } }; if yok("te." + t.rawValue), let r = TuzakResim.ek(t) { _ = parcalar("te." + t.rawValue) { r } } }
        for g in Gemi.allCases where yok("g." + g.rawValue) { _ = parcalar("g." + g.rawValue) { GemiResim.al(g) } }
    }
    func devHazirla(_ b: Boss) { if let a = Gorsel.ad("b." + b.rawValue), let g = Gorsel.ortak.al(a) { SKTexture.preload(g.kareler) {}; return }; _ = parcalar("b." + b.rawValue) { BossResim.al(b) }; _ = tek("bt." + b.rawValue, olcek: 1) { BossResim.al(b) } }
}

/// Parçaları sürekli oynayan nesne
final class ResimDugum: SKNode {
    private(set) var parcalar: [(SKSpriteNode, Parca)] = []
    /// Vurulunca parlayan üst kopya
    private var parlak: SKSpriteNode?
    var gorunum = -1
    var golge: SKSpriteNode?
    /// 3D basım varsa: tek gövde, kare kare oynar
    private var govde: SKSpriteNode?, film: [SKTexture] = [], kare = -1
    var filmHizi = 9.0
    /// Zemine karışan türde gövdenin ardındaki koyu dış çizgi
    private var kontur: SKSpriteNode?, konturFilm: [SKTexture] = []
    /// Çok kareli basım mı
    var canli: Bool { film.count > 1 }
    var boy: CGSize { govde?.size ?? CGSize(width: 56, height: 56) }
    init(_ ad: String, tek: String? = nil, _ r: @escaping () -> Resim) {
        super.init()
        if let a = Gorsel.ad(ad), let g = Gorsel.ortak.al(a) {
            let s = SKSpriteNode(texture: g.orta, size: g.boy); addChild(s); govde = s; film = g.kareler; if ["b", "t"].contains(a.first.map(String.init) ?? "") { s.position = Dokular.ortak.merkez(ad, r) }; if a.hasPrefix("b_") { filmHizi = 6 }
            if tek != nil { let p = SKSpriteNode(texture: g.orta, size: g.boy); p.zPosition = 0.17; p.blendMode = .add; p.isHidden = true; p.position = s.position; addChild(p); parlak = p }
            return
        }
        for (i, p) in Dokular.ortak.parcalar(ad, r).enumerated() {
            let s = SKSpriteNode(texture: p.doku, size: p.boy); s.anchorPoint = p.capa; s.zPosition = CGFloat(i) * 0.004; s.blendMode = p.parca.isik ? .add : .alpha; addChild(s); parcalar.append((s, p.parca))
        }
        if let t = tek { let (d, b, c) = Dokular.ortak.tek(t, r), s = SKSpriteNode(texture: d, size: b); s.anchorPoint = c; s.zPosition = 0.19; s.blendMode = .add; s.isHidden = true; addChild(s); parlak = s }
    }
    required init?(coder: NSCoder) { fatalError() }
    /// egim: bakış açısı; üstteki parçalar alttakilere göre kayar, nesne hacimli görünür
    func oynat(_ t: Double, egim e: CGVector = .zero, yatis: Double? = nil) {
        if let g = govde {
            let n = film.count; var i = 0; if let y = yatis { i = min(max(Int(((y + 1) / 2 * Double(n - 1)).rounded()), 0), n - 1) } else if n > 1 { i = Int(t * filmHizi) % n; if i < 0 { i += n }; g.yScale = 1 + 0.018 * sin(t * 4.2); parlak?.yScale = g.yScale }
            if i != kare { kare = i; g.texture = film[i]; parlak?.texture = film[i]; kontur?.texture = konturFilm.isEmpty ? film[i] : konturFilm[min(i, konturFilm.count - 1)] }; return
        }
        let n = CGFloat(max(parcalar.count - 1, 1)); for (i, s) in katlar.enumerated() { let j = CGFloat(i + 1); s.position = CGPoint(x: -e.dx * 0.10 * j * min(katAdim, 1.5), y: -j * katAdim) }
        for (i, (s, p)) in parcalar.enumerated() { let d = CGFloat(i) / n - 0.35, h = Cizici.hal(p, t); s.position = CGPoint(x: h.konum.x + e.dx * d, y: -h.konum.y + e.dy * d); if p.hareket.isEmpty { continue }
            s.zRotation = -h.aci; s.xScale = h.olcek.x; s.yScale = h.olcek.y; if h.opaklik < 1 || s.alpha < 1 { s.alpha = h.opaklik } }
    }
    private var katlar: [SKSpriteNode] = [], katAdim: CGFloat = 0
    /// Alta koyu gövde dizerek kalınlık verir
    func yukselt(_ ad: String, kat: Int, adim: CGFloat, _ r: @escaping () -> Resim) {
        if govde != nil { return }
        let (d, b, c) = Dokular.ortak.tek("kat." + ad, olcek: 1.5) { r().govde }; katAdim = adim
        for i in 1...kat { let s = SKSpriteNode(texture: d, size: b); s.anchorPoint = c; s.zPosition = -CGFloat(i) * 0.012; s.position.y = -CGFloat(i) * adim; addChild(s); katlar.append(s) }
    }
    func yerlestir() { for (s, p) in parcalar { s.position = CGPoint(x: p.konum.x, y: -p.konum.y) } }
    func konturEkle() {
        guard let g = govde, kontur == nil else { return }
        let s = SKSpriteNode(texture: g.texture, size: CGSize(width: g.size.width * 1.18, height: g.size.height * 1.22)); s.color = UIColor(red: 0.06, green: 0.02, blue: 0.12, alpha: 1); s.colorBlendFactor = 1; s.alpha = 0.8; s.position = g.position; s.zPosition = -0.05; addChild(s); kontur = s
    }
    /// Katman 10 ödülü: gövdenin çevresinde altın çizgi
    func altinla(_ ad: String) {
        guard let g = govde, kontur == nil, let a = Gorsel.ad(ad) else { return }; guard let k = Gorsel.ortak.altinKareler(a), let t = k.kareler.first else { return }; konturFilm = k.kareler
        let s = SKSpriteNode(texture: t, size: k.boy); s.position = g.position; s.zPosition = -0.02; addChild(s); kontur = s; kare = -1
    }
    func parla(_ a: Double) { parlak?.isHidden = a <= 0; parlak?.alpha = a }
    func boya(_ r: UIColor?, _ k: CGFloat) { if let g = govde { g.color = r ?? .white; g.colorBlendFactor = r == nil ? 0 : k * 0.85 }
        for (s, p) in parcalar where !p.isik { s.color = r ?? .white; s.colorBlendFactor = r == nil ? 0 : k } }
}
