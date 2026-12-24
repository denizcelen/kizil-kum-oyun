import SpriteKit

/// Parçacıklar, hasar sayıları, şimşekler. Düğümler yeniden kullanılır.
final class Efektler: SKNode {
    private struct P { var s: SKSpriteNode, h: CGVector, omur: Double, tam: Double, b0: CGFloat, b1: CGFloat, don: CGFloat, cek: CGFloat, surt: CGFloat, a: CGFloat, film: [SKTexture] = [] }
    private var l: [P] = [], bos: [SKSpriteNode] = [], sayilar: [(SKNode, [SKSpriteNode], Double, Bool)] = [], yazilar: [(SKLabelNode, Double)] = []
    private let sayiAcik: Bool
    static let serit: SKTexture = { // ortası parlak, kenarı yumuşak yatay şerit
        let c = CGContext(data: nil, width: 4, height: 32, bitsPerComponent: 8, bytesPerRow: 0, space: Cizici.uzay, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let g = CGGradient(colorsSpace: Cizici.uzay, colors: [UIColor(white: 1, alpha: 0).cgColor, UIColor.white.cgColor, UIColor.white.cgColor, UIColor(white: 1, alpha: 0).cgColor] as CFArray, locations: [0, 0.42, 0.58, 1])!
        c.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: 32), options: []); return SKTexture(cgImage: c.makeImage()!)
    }()
    private static let rakam: [SKTexture] = (0..<10).map { n in Dokular.ortak.tek("n.\(n)", sinir: (V(-9, -13), V(9, 13))) { Resim("n", tek: [Katman(yazi: "\(n)", boy: 20, .beyaz, kenar: Renk(0x2A1020))]) }.0 }
    init(sayilar: Bool) { sayiAcik = sayilar; super.init(); _ = Self.rakam }
    required init?(coder: NSCoder) { fatalError() }

    private func ekle(_ e: Efekt, _ k: CGPoint, _ h: CGVector, _ omur: Double, _ b0: CGFloat, _ b1: CGFloat, _ r: UIColor, don: CGFloat = 0, cek: CGFloat = 0, surt: CGFloat = 0, a: CGFloat = 1, isik: Bool = false, z: CGFloat = 0, ad: String? = nil, film: Bool = false) {
        guard l.count < 260 else { return }
        let ad = ad ?? "e." + e.rawValue, k3 = Gorsel.ad(ad).flatMap { Gorsel.ortak.al($0) }
        let (d, b, c) = Dokular.ortak.tek(ad) { EfektResim.al(e) }, s = bos.popLast() ?? { let s = SKSpriteNode(); addChild(s); return s }()
        s.texture = film ? k3?.kareler.first ?? d : k3?.kareler.randomElement() ?? d; s.xScale = 1; s.yScale = 1; s.size = b; s.anchorPoint = c; s.isHidden = false; s.position = k; s.color = r; s.colorBlendFactor = 1; s.blendMode = isik ? .add : .alpha; s.alpha = a; s.setScale(b0); s.zPosition = z
        s.zRotation = e == .kivilcim ? atan2(h.dy, h.dx) - .pi / 2 : e == .uyari || e == .parlama ? 0 : .random(in: 0...6.28)
        l.append(P(s: s, h: h, omur: omur, tam: omur, b0: b0, b1: b1, don: don, cek: cek, surt: surt, a: a, film: film ? k3?.kareler ?? [] : []))
    }
    private var filmSay: Int { l.reduce(0) { $0 + ($1.film.isEmpty ? 0 : 1) } }
    private func yon(_ h: ClosedRange<CGFloat>) -> CGVector { let a = CGFloat.random(in: 0...6.28), v = CGFloat.random(in: h); return CGVector(dx: cos(a) * v, dy: sin(a) * v) }
    /// Hacimli ateş topu + zemine vuran ışık + şok halkası + kıvılcım + savrulan taş parçaları. Renk türden gelir; beyazlık kısa ve küçük (göz almasın)
    func patlama(_ k: CGPoint, _ b: Double, _ r: UIColor) {
        let b = min(b, 100), o = CGFloat(b) / 40, buyuk = b > 48, dolu = filmSay > 16
        ekle(.parlama, k, .zero, 0.30, o * 2.6, o * 1.6, r, a: 0.34, isik: true, z: -18.5, ad: "e.yerisik")
        if !dolu { let n = buyuk ? 2 : 1; for i in 0..<n { let h = i == 0 ? CGPoint.zero : CGPoint(x: .random(in: -0.35...0.35) * b, y: .random(in: -0.35...0.35) * b); ekle(.duman, CGPoint(x: k.x + h.x, y: k.y + h.y), CGVector(dx: 0, dy: -14), .random(in: 0.44...0.56) + b * 0.0018, o * (i == 0 ? 0.92 : 0.62), o * (i == 0 ? 1.08 : 0.8), .white, don: .random(in: -0.5...0.5), a: 0.84, z: 0.5 - CGFloat(i) * 0.2, ad: Bool.random() ? "e.patlama" : "e.patlama2", film: true) } }
        ekle(.parlama, k, .zero, 0.13, o * 0.55, o * 1.05, .white, a: 0.62, isik: true, z: 2); ekle(.parlama, k, .zero, 0.24, o * 0.6, o * 1.25, r, a: 0.42, isik: true, z: 1)
        if b > 26 { ekle(.halka, k, .zero, 0.30, o * 0.35, o * 1.35, r, a: 0.5, isik: true, z: 1.5) }
        for _ in 0..<min(3 + Int(b / 11), 10) { ekle(.kivilcim, k, yon(110...(210 + b * 2.6)), .random(in: 0.25...0.55), 1, 0.25, Bool.random() ? r : UIColor(red: 1, green: 0.86, blue: 0.5, alpha: 1), surt: 3, isik: true, z: 3) }
        for _ in 0..<min(1 + Int(b / 18), 5) { ekle(Bool.random() ? .tasParca : .kemikParca, k, yon(70...(150 + b * 1.6)), .random(in: 0.5...0.95), .random(in: 0.7...1.15), 0.55, .white, don: .random(in: -11...11), cek: -240, surt: 0.8, z: 0.8) }
        if dolu { for _ in 0..<2 { ekle(.duman, k, yon(15...60), .random(in: 0.4...0.7), o * 0.4, o * 0.8, UIColor(red: 0.62, green: 0.45, blue: 0.68, alpha: 1), don: .random(in: -2...2), surt: 2, a: 0.5) } }
    }
    func halka(_ k: CGPoint, _ b: Double, _ r: UIColor) { let o = CGFloat(b) / 36; ekle(.halka, k, .zero, 0.45, o * 0.2, o, r, a: 0.85, isik: true, z: 2); ekle(.halka, k, .zero, 0.6, o * 0.1, o * 0.85, .white, a: 0.3, isik: true, z: 2); ekle(.parlama, k, .zero, 0.5, o * 0.6, o * 1.6, r, a: 0.25, isik: true, z: -18.5, ad: "e.yerisik") }
    func parca(_ e: Efekt, _ k: CGPoint, _ n: Int, _ r: UIColor) {
        for _ in 0..<n { switch e {
            case .kivilcim: ekle(e, k, yon(70...220), .random(in: 0.12...0.28), 0.8, 0.1, r, surt: 3, isik: true, z: 3)
            case .duman, .toz: ekle(e, k, yon(10...55), .random(in: 0.35...0.7), 0.5, 1.3, r, don: .random(in: -2...2), surt: 2, a: 0.7)
            case .parilti: ekle(e, k, yon(10...80), .random(in: 0.3...0.6), 0.9, 0.1, r, don: 3, surt: 2, isik: true, z: 3)
            case .uyari: ekle(e, k, .zero, 0.7, 1.1, 0.9, .white, z: 6)
            case .alevParca: ekle(e, k, CGVector(dx: .random(in: -16...16), dy: .random(in: 30...80)), 0.4, 0.6, 0.15, r, isik: true, z: 2)
            default: ekle(e, k, yon(60...210), .random(in: 0.4...0.8), 1, 0.6, e == .kum || e == .damla ? r : .white, don: .random(in: -10...10), cek: -320, z: 2) } }
    }
    /// Merminin değdiği yer: geldiği yana geri saçılan kıvılcım ve küçük, kısa bir parıltı (kritikte altın ve iri)
    func isabet(_ k: CGPoint, _ y: CGVector, _ r: UIColor, agir: Bool) {
        let n = agir ? 5 : l.count > 150 ? 1 : 2, a0 = atan2(-y.dy, -y.dx)
        for _ in 0..<n { let a = a0 + .random(in: -0.75...0.75), v = CGFloat.random(in: agir ? 150...300 : 80...210); ekle(.kivilcim, k, CGVector(dx: cos(a) * v, dy: sin(a) * v), .random(in: 0.12...(agir ? 0.34 : 0.24)), agir ? 1.05 : 0.8, 0.1, r, surt: 3, isik: true, z: 3) }
        if agir || l.count < 150 { ekle(.parlama, k, .zero, agir ? 0.14 : 0.08, agir ? 0.30 : 0.16, agir ? 0.60 : 0.30, r, a: agir ? 0.5 : 0.34, isik: true, z: 2.5) }
    }
    /// Ölen düşmanın parçaları son darbenin yönünde uçar
    func savrul(_ k: CGPoint, _ y: CGVector, _ n: Int, _ r: UIColor) {
        let a0 = atan2(y.dy, y.dx)
        for i in 0..<n { let a = a0 + .random(in: -0.6...0.6), v = CGFloat.random(in: 130...330), h = CGVector(dx: cos(a) * v, dy: sin(a) * v)
            if i % 2 == 0 { ekle(.kivilcim, k, h, .random(in: 0.22...0.42), 1.1, 0.2, r, surt: 2.2, isik: true, z: 3) } else { ekle(.tasParca, k, h, .random(in: 0.4...0.7), .random(in: 0.6...0.95), 0.4, .white, don: .random(in: -13...13), cek: -200, surt: 1.4, z: 1.2) } }
    }
    /// Kıl payı kaçış: merminin geçtiği yandan kopan kıvılcımlar ve gemiye çekilen parıltı
    func siyirma(_ m: CGPoint, _ g: CGPoint) {
        let u = max(hypot(m.x - g.x, m.y - g.y), 1), n = CGVector(dx: (m.x - g.x) / u, dy: (m.y - g.y) / u), k = CGPoint(x: g.x + n.dx * 17, y: g.y + n.dy * 17), r = UIColor(red: 0.75, green: 0.97, blue: 1, alpha: 1)
        for i in 0..<4 { let s = CGFloat(i) - 1.5; ekle(.kivilcim, k, CGVector(dx: n.dx * 60 - n.dy * s * 34, dy: n.dy * 60 + n.dx * s * 34 + 90), .random(in: 0.16...0.28), 0.75, 0.15, r, surt: 2, isik: true, z: 6) }
        ekle(.parilti, k, CGVector(dx: -n.dx * 55, dy: -n.dy * 55), 0.30, 0.8, 0.2, r, don: 4, a: 0.9, isik: true, z: 6)
    }
    /// Gemi izi (katman ödülü): kısa ömürlü, soluk, düşman mermilerinin altında kalır
    func iz(_ i: Iz, _ k: CGPoint) {
        guard l.count < 170 else { return }; let r = i.renk.ui, h = CGVector(dx: .random(in: -14...14), dy: .random(in: -120 ... -80))
        switch i {
        case .halka: ekle(.halka, k, CGVector(dx: 0, dy: -95), 0.75, 0.10, 0.42, r, a: 0.6, isik: true)
        case .yildiz: ekle(.parilti, k, h, 0.8, 0.95, 0.3, r, don: 2, a: 0.8, isik: true)
        case .cam: ekle(.cam, k, h, 0.75, 1.25, 0.6, r, don: .random(in: -6...6), a: 0.8)
        case .kor: ekle(.alevParca, k, h, 0.7, 0.9, 0.25, r, a: 0.75, isik: true)
        }
    }
    func simsek(_ n: [CGPoint], _ r: UIColor) {
        guard n.count > 1 else { return }
        for i in 1..<n.count { let a = n[i - 1], b = n[i], u = hypot(b.x - a.x, b.y - a.y), m = max(2, Int(u / 26)); var o = a
            for j in 1...m { let f = CGFloat(j) / CGFloat(m), s = j == m ? 0 : CGFloat.random(in: -11...11), q = CGPoint(x: a.x + (b.x - a.x) * f - (b.y - a.y) / max(u, 1) * s, y: a.y + (b.y - a.y) * f + (b.x - a.x) / max(u, 1) * s); cizgi(o, q, 13, r, 0.42); cizgi(o, q, 3.0, .white, 0.95)
                if j < m, Bool.random() { let y = CGFloat.random(in: -1...1), t = CGPoint(x: q.x + (q.x - o.x) * 0.5 - (q.y - o.y) * y, y: q.y + (q.y - o.y) * 0.5 + (q.x - o.x) * y); cizgi(q, t, 7, r, 0.4); cizgi(q, t, 1.5, .white, 0.8) }; o = q }
            ekle(.yildirimUc, b, .zero, 0.18, 0.9, 1.25, .white, z: 3.2) }
    }
    private func cizgi(_ a: CGPoint, _ b: CGPoint, _ en: CGFloat, _ r: UIColor, _ al: CGFloat) {
        guard l.count < 260 else { return }; let s = bos.popLast() ?? { let s = SKSpriteNode(); addChild(s); return s }(), u = hypot(b.x - a.x, b.y - a.y)
        s.texture = Self.serit; s.xScale = 1; s.yScale = 1; s.size = CGSize(width: u + 2, height: en); s.anchorPoint = CGPoint(x: 0.5, y: 0.5); s.isHidden = false; s.position = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2); s.zRotation = atan2(b.y - a.y, b.x - a.x); s.color = r; s.colorBlendFactor = 1; s.blendMode = .add; s.alpha = al; s.zPosition = 3
        l.append(P(s: s, h: .zero, omur: 0.16, tam: 0.16, b0: 1, b1: 1, don: 0, cek: 0, surt: 0, a: al))
    }
    func sayi(_ k: CGPoint, _ n: Int, _ kritik: Bool) {
        guard sayiAcik, sayilar.count < (kritik ? 26 : 16) else { return }
        let d = SKNode(), r = String(n).compactMap(\.wholeNumberValue), b: CGFloat = kritik ? 0.82 : 0.5; var h: [SKSpriteNode] = []
        for (i, x) in r.enumerated() { let s = SKSpriteNode(texture: Self.rakam[x], size: CGSize(width: 18, height: 26)); s.position.x = (CGFloat(i) - CGFloat(r.count - 1) / 2) * 12; s.color = kritik ? UIColor(red: 1, green: 0.8, blue: 0.2, alpha: 1) : .white; s.colorBlendFactor = 1; d.addChild(s); h.append(s) }
        d.position = k; d.setScale(b); d.zPosition = 8; addChild(d); sayilar.append((d, h, kritik ? 0.75 : 0.5, kritik))
    }
    func yazi(_ s: String, _ k: CGPoint, _ r: UIColor) {
        let y = SKLabelNode(attributedText: Hud.yazi(s, 17, r)); y.position = CGPoint(x: min(max(k.x, 70), Ekran.en - 70), y: k.y); y.zPosition = 9; addChild(y); yazilar.append((y, 1.1))
    }
    func adim(_ dt: Double) {
        var i = 0; let d = CGFloat(dt)
        while i < l.count {
            l[i].omur -= dt; if l[i].omur <= 0 { l[i].s.isHidden = true; bos.append(l[i].s); l.swapAt(i, l.count - 1); l.removeLast(); continue }
            let f = CGFloat(1 - l[i].omur / l[i].tam), s = l[i].s; l[i].h.dy += l[i].cek * d; if l[i].surt > 0 { let k = max(0, 1 - l[i].surt * d); l[i].h.dx *= k; l[i].h.dy *= k }
            s.position.x += l[i].h.dx * d; s.position.y += l[i].h.dy * d; s.zRotation += l[i].don * d; if l[i].b0 != l[i].b1 { s.setScale(l[i].b0 + (l[i].b1 - l[i].b0) * (1 - (1 - f) * (1 - f))) }; if !l[i].film.isEmpty { let n = l[i].film.count, d = l[i].film[min(Int(f * CGFloat(n)), n - 1)]; if s.texture !== d { s.texture = d }; s.alpha = l[i].a * min(1, (1 - f) * 4) } else { s.alpha = l[i].a * min(1, (1 - f) * 1.8) }; i += 1
        }
        for j in sayilar.indices.reversed() { sayilar[j].2 -= dt; let n = sayilar[j].0; n.position.y += 46 * d; n.alpha = min(1, sayilar[j].2 * 4); if sayilar[j].3 { n.setScale(0.82 + 0.6 * max(0, CGFloat(sayilar[j].2) - 0.62) / 0.13) } /* kritik büyük vurur, yerine oturur */; if sayilar[j].2 <= 0 { n.removeFromParent(); sayilar.remove(at: j) } }
        for j in yazilar.indices.reversed() { yazilar[j].1 -= dt; let n = yazilar[j].0; n.position.y += 26 * d; n.alpha = min(1, yazilar[j].1 * 3); if yazilar[j].1 <= 0 { n.removeFromParent(); yazilar.remove(at: j) } }
    }
}

/// Örgülü ışın: basım parçaları boydan döşenir, uçlarında parıltı olur. Uyarı anında yalnız ince çizgi.
final class IsinDugum: SKNode {
    private var dis: [SKSpriteNode] = [], ic: [SKSpriteNode] = []
    private let ince = SKSpriteNode(texture: Efektler.serit, size: CGSize(width: 10, height: 10)), kok = SKNode(), uc: [SKSpriteNode]
    override init() {
        uc = (0..<2).map { _ in let (d, b, _) = Dokular.ortak.tek("e.parlama") { EfektResim.al(.parlama) }; let s = SKSpriteNode(texture: d, size: b); s.blendMode = .add; s.colorBlendFactor = 1; s.zPosition = 0.3; return s }
        super.init(); addChild(kok); ince.blendMode = .add; ince.colorBlendFactor = 1; ince.anchorPoint = CGPoint(x: 0.5, y: 0.5); ince.zRotation = .pi / 2; kok.addChild(ince); uc.forEach { addChild($0) }
    }
    required init?(coder: NSCoder) { fatalError() }
    /// Işın namludan ince çıkıp açılır: ilk parçanın dibi daraltılır
    private static let agiz: SKWarpGeometryGrid = {
        let en: [Float] = [0.10, 0.48, 0.80, 0.96, 1], ay = en.indices.flatMap { i in [SIMD2<Float>(0, Float(i) / 4), SIMD2<Float>(1, Float(i) / 4)] }
        return SKWarpGeometryGrid(columns: 1, rows: 4, sourcePositions: ay, destinationPositions: en.indices.flatMap { i in [SIMD2<Float>(0.5 - en[i] / 2, Float(i) / 4), SIMD2<Float>(0.5 + en[i] / 2, Float(i) / 4)] })
    }()
    private func dose(_ l: inout [SKSpriteNode], _ g: Gorsel.Kayit, _ n: Int, _ boy: CGFloat, _ en: CGFloat, _ r: UIColor, _ t: Double, _ a: CGFloat, _ z: CGFloat) {
        while l.count < n { let s = SKSpriteNode(texture: g.orta); s.blendMode = .add; s.colorBlendFactor = 1; s.zPosition = z; if l.isEmpty { s.warpGeometry = Self.agiz; s.subdivisionLevels = 2 }; kok.addChild(s); l.append(s) }
        let d = g.kareler[abs(Int(t * 16)) % g.kareler.count]; for (i, s) in l.enumerated() { s.isHidden = i >= n; if i < n { s.texture = d; s.size = CGSize(width: en, height: boy + 0.5); s.position.y = (CGFloat(i) + 0.5) * boy; s.color = r; s.alpha = a } }
    }
    func guncelle(_ a: CGPoint, _ b: CGPoint, en: Double, _ r: UIColor, acik: Bool, _ t: Double, alfa: Double) {
        let u = max(hypot(b.x - a.x, b.y - a.y), 1); position = a; kok.zRotation = atan2(b.y - a.y, b.x - a.x) - .pi / 2
        let g = Gorsel.ortak.al("e_orgu"), h = Gorsel.ortak.al("e_orguIc"), w = CGFloat(en) * (1 + 0.10 * sin(t * 44))
        ince.position.y = u / 2; ince.size = CGSize(width: u, height: acik ? w * 1.5 : 3.2); ince.color = acik ? r : UIColor(red: 1, green: 0.62, blue: 0.3, alpha: 1); ince.alpha = acik ? alfa * 0.45 : alfa
        if acik, let g, let h { let k = max(w * 2.5 / g.boy.width, 0.35), n = max(1, Int((u / (g.boy.height * k)).rounded())), y = u / CGFloat(n); dose(&dis, g, n, y, g.boy.width * k, r, t, alfa * 0.8, 0.1); dose(&ic, h, n, y, h.boy.width * k * 0.72, .white, t * 1.3, alfa * 0.8, 0.2) } else { (dis + ic).forEach { $0.isHidden = true }; if acik { ince.size.height = w * 2.6; ince.alpha = alfa } }
        for (i, s) in uc.enumerated() { s.isHidden = !acik; s.position = i == 0 ? .zero : CGPoint(x: b.x - a.x, y: b.y - a.y); s.color = r; s.alpha = alfa * 0.7; s.setScale(w / 15 * (i == 0 ? 1 : 0.8)); s.zRotation = t * (i == 0 ? 2 : -3) }
    }
}
