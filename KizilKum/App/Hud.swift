import SpriteKit

/// Oyun içi göstergeler
final class Hud: SKNode {
    private let ust: Double, gucYer: CGPoint, gucHalka = SKShapeNode(), gucIkon: SKSpriteNode, gucParlak: SKSpriteNode
    private let can = Cubuk(150, 11, UIColor(red: 0.95, green: 0.27, blue: 0.24, alpha: 1)), xp = Cubuk(Ekran.en, 4, UIColor(red: 0.2, green: 0.8, blue: 0.85, alpha: 1)), dev = Cubuk(270, 11, UIColor(red: 1, green: 0.45, blue: 0.15, alpha: 1))
    private let puan = SKLabelNode(), sv = SKLabelNode(), altin = SKLabelNode(), kombo = SKLabelNode(), devAd = SKLabelNode(), canYazi = SKLabelNode()
    private let flas = SKSpriteNode(color: .white, size: CGSize(width: Ekran.en + 60, height: Ekran.boy + 60)), kizil: SKSpriteNode
    private var onceki: [ObjectIdentifier: String] = [:], halkaOran = -1.0, sonKombo = 0, t = 0.0, panolar: [(String, String, Bolge?)] = [], panoAcik = false
    private let durdur = SKNode()

    final class Cubuk: SKNode { private let ic: SKSpriteNode, geri: SKSpriteNode, en: CGFloat; private var g: CGFloat = 1
        init(_ en: Double, _ boy: Double, _ r: UIColor) {
            self.en = en; let z = SKShapeNode(rect: CGRect(x: -2, y: -boy / 2 - 2, width: en + 4, height: boy + 4), cornerRadius: boy / 2); z.fillColor = UIColor(red: 0.1, green: 0.05, blue: 0.08, alpha: 0.72); z.strokeColor = UIColor(red: 0.79, green: 0.58, blue: 0.3, alpha: boy > 6 ? 0.9 : 0); z.lineWidth = 1.2
            geri = SKSpriteNode(color: .white, size: CGSize(width: en, height: boy - 2)); ic = SKSpriteNode(color: r, size: CGSize(width: en, height: boy - 2)); super.init(); addChild(z)
            for (i, s) in [geri, ic].enumerated() { s.anchorPoint = CGPoint(x: 0, y: 0.5); s.zPosition = CGFloat(i) * 0.1 + 0.1; addChild(s) }
            let p = SKSpriteNode(color: UIColor(white: 1, alpha: 0.28), size: CGSize(width: en, height: (boy - 2) * 0.32)); p.anchorPoint = CGPoint(x: 0, y: 0.5); p.position.y = boy * 0.2; p.zPosition = 0.05; ic.addChild(p) }
        required init?(coder: NSCoder) { fatalError() }
        func oran(_ x: Double, _ dt: Double) { let k = CGFloat(kis(x, 0, 1)); ic.xScale = max(k, 0.0001); g += (k - g) * min(1, dt * 4); if g < k { g = k }; geri.xScale = max(g, 0.0001) } }

    static func yazi(_ s: String, _ b: CGFloat, _ r: UIColor) -> NSAttributedString {
        let f = UIFont.systemFont(ofSize: b, weight: .black); return NSAttributedString(string: s, attributes: [.font: UIFont(descriptor: f.fontDescriptor.withDesign(.rounded) ?? f.fontDescriptor, size: b), .foregroundColor: r, .strokeColor: UIColor(red: 0.14, green: 0.05, blue: 0.09, alpha: 1), .strokeWidth: -4.5])
    }
    init(ust: Double, alt: Double, solEl: Bool, gemi: Gemi) {
        self.ust = ust; gucYer = CGPoint(x: solEl ? 44 : Ekran.en - 44, y: alt + 46)
        let (d, b, c) = Dokular.ortak.tek("guc." + gemi.rawValue) { GemiResim.al(gemi) }; gucIkon = SKSpriteNode(texture: d, size: b); gucIkon.anchorPoint = c
        let (e, _, _) = Dokular.ortak.tek("e.parlama") { EfektResim.al(.parlama) }; gucParlak = SKSpriteNode(texture: e, size: CGSize(width: 120, height: 120))
        let n = 128, x = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0, space: Cizici.uzay, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        x.drawRadialGradient(CGGradient(colorsSpace: Cizici.uzay, colors: [UIColor(red: 1, green: 0, blue: 0, alpha: 0).cgColor, UIColor(red: 0.9, green: 0.05, blue: 0.05, alpha: 0.75).cgColor] as CFArray, locations: [0.55, 1])!, startCenter: CGPoint(x: 64, y: 64), startRadius: 0, endCenter: CGPoint(x: 64, y: 64), endRadius: 88, options: .drawsAfterEndLocation)
        kizil = SKSpriteNode(texture: SKTexture(cgImage: x.makeImage()!), size: CGSize(width: Ekran.en, height: Ekran.boy)); super.init()
        let U = Ekran.boy - ust
        let ustCizim = CGContext(data: nil, width: 4, height: 96, bitsPerComponent: 8, bytesPerRow: 0, space: Cizici.uzay, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ustCizim.drawLinearGradient(CGGradient(colorsSpace: Cizici.uzay, colors: [UIColor(red: 0.05, green: 0.02, blue: 0.08, alpha: 0).cgColor, UIColor(red: 0.05, green: 0.02, blue: 0.08, alpha: 0.72).cgColor] as CFArray, locations: [0, 0.75])!, start: .zero, end: CGPoint(x: 0, y: 96), options: .drawsAfterEndLocation)
        let ustGolge = SKSpriteNode(texture: SKTexture(cgImage: ustCizim.makeImage()!), size: CGSize(width: Ekran.en, height: 78 + ust)); ustGolge.anchorPoint = .zero; ustGolge.position.y = U - 78; ustGolge.zPosition = -3; addChild(ustGolge)  // üst göstergeler parlak devin önünde de okunsun
        xp.position = CGPoint(x: 0, y: U - 3); can.position = CGPoint(x: 14, y: U - 21); dev.position = CGPoint(x: 52, y: U - 64); dev.isHidden = true; [xp, can, dev].forEach(addChild)
        koy(sv, 14, U - 47, .left); koy(altin, 62, U - 47, .left); koy(puan, 318, U - 28, .right); koy(kombo, 318, U - 48, .right); koy(devAd, 187.5, U - 50, .center); koy(canYazi, 89, U - 25, .center); canYazi.zPosition = 1
        durdur.position = CGPoint(x: Ekran.en - 27, y: U - 28); let z = SKShapeNode(circleOfRadius: 17); z.fillColor = UIColor(red: 0.1, green: 0.05, blue: 0.08, alpha: 0.65); z.strokeColor = UIColor(red: 0.79, green: 0.58, blue: 0.3, alpha: 0.9); durdur.addChild(z)
        for i in [-4.0, 4] { let s = SKSpriteNode(color: UIColor(red: 1, green: 0.88, blue: 0.65, alpha: 1), size: CGSize(width: 4, height: 13)); s.position.x = i; s.zPosition = 0.1; durdur.addChild(s) }; addChild(durdur)
        let g = SKShapeNode(circleOfRadius: 29); g.fillColor = UIColor(red: 0.1, green: 0.05, blue: 0.08, alpha: 0.6); g.strokeColor = UIColor(red: 0.79, green: 0.58, blue: 0.3, alpha: 0.7); g.lineWidth = 2; g.position = gucYer; addChild(g)
        gucHalka.position = gucYer; gucHalka.strokeColor = gemi.renk.ui; gucHalka.lineWidth = 5; gucHalka.lineCap = .round; gucHalka.zPosition = 0.2; addChild(gucHalka)
        gucIkon.setScale(0.62); gucIkon.position = gucYer; gucIkon.zPosition = 0.3; addChild(gucIkon); gucParlak.position = gucYer; gucParlak.blendMode = .add; gucParlak.color = gemi.renk.ui; gucParlak.colorBlendFactor = 1; gucParlak.zPosition = 0.1; addChild(gucParlak)
        for (s, k) in [(kizil, -2.0), (flas, -1)] { s.position = CGPoint(x: Ekran.en / 2, y: Ekran.boy / 2); s.zPosition = k; s.alpha = 0; addChild(s) }; flas.blendMode = .add
    }
    required init?(coder: NSCoder) { fatalError() }
    private func koy(_ l: SKLabelNode, _ x: Double, _ y: Double, _ h: SKLabelHorizontalAlignmentMode) { l.position = CGPoint(x: x, y: y); l.horizontalAlignmentMode = h; addChild(l) }
    private func yaz(_ l: SKLabelNode, _ s: String, _ b: CGFloat, _ r: UIColor) { let k = ObjectIdentifier(l); if onceki[k] != s { onceki[k] = s; l.attributedText = Self.yazi(s, b, r) } }

    func guncelle(_ o: Oyun, _ dt: Double) {
        t += dt; can.oran(o.o.can / o.o.enCan, dt); xp.oran(o.xp / Denge.xpGerek(o.seviye), 9); yaz(canYazi, "\(Int(ceil(max(o.o.can, 0))))", 10, .white)
        yaz(sv, "Sv \(o.seviye)", 14, UIColor(red: 0.55, green: 0.95, blue: 1, alpha: 1)); yaz(altin, "\(o.altin) altın", 13, UIColor(red: 1, green: 0.79, blue: 0.24, alpha: 1)); yaz(puan, "\(o.puan)", 19, .white)
        if o.kombo >= 5 { yaz(kombo, "x\(o.kombo)", 15, UIColor(red: 1, green: 0.55, blue: 0.2, alpha: 1)); if o.kombo > sonKombo { kombo.removeAllActions(); kombo.setScale(1.3); kombo.run(.scale(to: 1, duration: 0.15)) }; kombo.alpha = min(1, o.komboSure) } else { kombo.alpha = 0 }; sonKombo = o.kombo
        if let d = o.dev { if dev.isHidden { dev.isHidden = false; devAd.isHidden = false; yaz(devAd, d.boss!.ad, 13, UIColor(red: 1, green: 0.85, blue: 0.6, alpha: 1)) }; dev.oran(d.can / d.enCan, dt) } else if !dev.isHidden { dev.isHidden = true; devAd.isHidden = true }
        let g = o.ozel / 100; if abs(g - halkaOran) > 0.008 || g == 1 && halkaOran != 1 { halkaOran = g; let p = CGMutablePath(); if g > 0.01 { p.addArc(center: .zero, radius: 29, startAngle: .pi / 2, endAngle: .pi / 2 - .pi * 2 * g, clockwise: true) }; gucHalka.path = p }
        let hazir = g >= 1; gucIkon.alpha = hazir ? 1 : 0.45; gucIkon.setScale(hazir ? 0.68 + 0.05 * sin(t * 7) : 0.6); gucParlak.alpha = hazir ? 0.55 + 0.25 * sin(t * 7) : 0
        let k = o.o.can / o.o.enCan; kizil.alpha = k < 0.3 && o.o.can > 0 ? (0.3 - k) * 2.2 * (0.7 + 0.3 * sin(t * 6)) : max(0, kizil.alpha - dt * 2.5); if flas.alpha > 0 { flas.alpha = max(0, flas.alpha - dt * 1.9) }
    }
    func isik(_ r: UIColor) { flas.color = r; flas.alpha = 0.22 }
    func durdurMu(_ k: CGPoint) -> Bool { hypot(k.x - durdur.position.x, k.y - durdur.position.y) < 30 }
    func gucMu(_ k: CGPoint) -> Bool { hypot(k.x - gucYer.x, k.y - gucYer.y) < 40 }

    func pano(_ a: String, _ b: String) { panolar.append((a, b, nil)); if panolar.count > 3 { panolar.removeFirst() }; siradaki() }
    func bolge(_ b: Bolge) { panolar.append((b.ad, b.aciklama, b)); siradaki() }
    private func siradaki() {
        guard !panoAcik, !panolar.isEmpty else { return }; panoAcik = true; let (a, b, c) = panolar.removeFirst(), n = SKNode()
        let s = SKSpriteNode(texture: Efektler.serit, size: CGSize(width: Ekran.en, height: b.isEmpty ? 74 : 104)); s.color = UIColor(red: 0.12, green: 0.04, blue: 0.07, alpha: 1); s.colorBlendFactor = 1; s.alpha = 0.72; n.addChild(s)
        let l = SKLabelNode(attributedText: Self.yazi(a, c != nil ? 31 : 27, c?.renk.ui ?? UIColor(red: 1, green: 0.79, blue: 0.24, alpha: 1))); l.position.y = b.isEmpty ? -9 : 0; l.zPosition = 0.1; if l.frame.width > 350 { l.setScale(350 / l.frame.width) }; n.addChild(l)
        if !b.isEmpty { let m = SKLabelNode(attributedText: Self.yazi(b, 14, .white)); m.position.y = -23; m.zPosition = 0.1; if m.frame.width > 350 { m.setScale(350 / m.frame.width) }; n.addChild(m) }
        n.position = CGPoint(x: Ekran.en / 2 - 60, y: Ekran.boy * 0.6); n.alpha = 0; addChild(n)
        let g = SKAction.group([.fadeIn(withDuration: 0.16), .moveBy(x: 60, y: 0, duration: 0.2)]), q = SKAction.group([.fadeOut(withDuration: 0.2), .moveBy(x: 60, y: 0, duration: 0.2)]); g.timingMode = .easeOut
        n.run(.sequence([g, .wait(forDuration: b.isEmpty ? 0.75 : 1.7), q, .removeFromParent()])) { [weak self] in self?.panoAcik = false; self?.siradaki() }
    }
}
