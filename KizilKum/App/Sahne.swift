import SpriteKit

/// Oyunun görüntüsü: motoru (Oyun) her karede ilerletir, varlıkları çizer.
final class Sahne: SKScene {
    let depo: Depo, oyun: Oyun
    private let kamera = SKNode(), dunya = SKNode(), hud: Hud, efekt: Efektler
    private var son = 0.0, t = 0.0, yavas = 0.0, sarsinti = 0.0
    private var gemi: ResimDugum!, gemiGolge: SKSpriteNode!, kalkan: SKSpriteNode!, isiNode: [ObjectIdentifier: IsinDugum] = [:], motorlar: [SKSpriteNode] = [], filmler: [String: [SKTexture]] = [:]
    private var zemin: [SKSpriteNode] = [], bulutAlt: [SKSpriteNode] = [], bulutUst: [SKSpriteNode] = [], zeminBoy = 750.0, zeminBolge: Bolge?, zeminKay = 0.0
    private var testereler: [SKSpriteNode] = [], sahinler: [SKSpriteNode] = [], havuz: [String: [SKSpriteNode]] = [:]
    private var izSure = 0.0, karanlik: SKSpriteNode?, no = 0, hazir = false, sonMuzik: Muzik?, pencereSure = 0.0
    private var surukleyen: UITouch?, sonYer = CGPoint.zero
    #if targetEnvironment(simulator)
    var bot: Bot?
    #endif

    init(_ depo: Depo, _ oyun: Oyun, ust: Double, alt: Double) {
        self.depo = depo; self.oyun = oyun; hud = Hud(ust: ust, alt: alt, solEl: depo.p.ayar.solEl, gemi: oyun.ayar.gemi); efekt = Efektler(sayilar: depo.p.ayar.sayilar)
        super.init(size: CGSize(width: Ekran.en, height: Ekran.boy)); scaleMode = .aspectFit; backgroundColor = UIColor(red: 0.1, green: 0.06, blue: 0.08, alpha: 1)
    }
    required init?(coder: NSCoder) { fatalError() }
    @inline(__always) private func p(_ v: V) -> CGPoint { let e = Perspektif.ekran(v); return CGPoint(x: e.x, y: Ekran.boy - e.y) }
    @inline(__always) private func k(_ v: V) -> CGFloat { Perspektif.k(v.y) }

    override func didMove(to view: SKView) {
        guard !hazir else { return }; hazir = true
        view.isMultipleTouchEnabled = true; addChild(dunya); addChild(hud); hud.zPosition = 200; dunya.addChild(efekt); efekt.zPosition = 22
        gemi = ResimDugum("g." + oyun.ayar.gemi.rawValue) { [g = oyun.ayar.gemi] in GemiResim.al(g) }; gemi.yukselt("g." + oyun.ayar.gemi.rawValue, kat: 2, adim: 1.5) { [g = oyun.ayar.gemi] in GemiResim.al(g) }; gemi.yerlestir(); if depo.p.altinIsleme { gemi.altinla("g." + oyun.ayar.gemi.rawValue) }; gemi.zPosition = 25; dunya.addChild(gemi); gemiGolge = golge("g." + oyun.ayar.gemi.rawValue) { [g = oyun.ayar.gemi] in GemiResim.al(g) }; dunya.addChild(gemiGolge)
        if Gorsel.ad("g." + oyun.ayar.gemi.rawValue) != nil, let d = Gorsel.ortak.al("e_motor"), let ic = Gorsel.ortak.al("e_motorIc") {
            filmler["motor0"] = d.kareler; filmler["motor1"] = ic.kareler
            for (i, k) in [d, ic].enumerated() { let m = SKSpriteNode(texture: k.orta, size: k.boy); m.anchorPoint = CGPoint(x: 0.5, y: 0.94); m.blendMode = i == 0 ? .alpha : .add; m.isHidden = i == 1; m.position.y = -gemi.boy.height * 0.36; m.zPosition = -0.05 + CGFloat(i) * 0.01; m.color = .white; m.colorBlendFactor = 1; m.name = "motor\(i)"; gemi.addChild(m); motorlar.append(m) }
        }
        kararti()
        kalkan = efektDugum(.kalkan); kalkan.zPosition = 26; kalkan.isHidden = true; dunya.addChild(kalkan)
        if oyun.ayar.kural == .karanlik { karanlikKur() }
        olaylar()
    }
    private func efektDugum(_ e: Efekt) -> SKSpriteNode { let (d, b, c) = Dokular.ortak.tek("e." + e.rawValue) { EfektResim.al(e) }; let s = SKSpriteNode(texture: d, size: b); s.anchorPoint = c; return s }
    /// Yumuşak yer gölgesi: nesneyi zeminden kaldırır, derinlik verir
    private func golge(_ ad: String, _ r: @escaping () -> Resim) -> SKSpriteNode {
        let (d, b, c) = Dokular.ortak.tek("golge." + ad, olcek: 0.75) { var x = r(); x.parcalar.removeAll { $0.isik }; for i in x.parcalar.indices { for j in x.parcalar[i].katmanlar.indices { x.parcalar[i].katmanlar[j].isima = nil } }; return x }
        let s = SKSpriteNode(texture: d, size: b); s.anchorPoint = c; s.color = UIColor(red: 0.07, green: 0.02, blue: 0.1, alpha: 1); s.colorBlendFactor = 1; s.alpha = 0.3; s.zPosition = 2; s.setScale(0.7); return s
    }
    private func karanlikKur() {
        let n = 256, c = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0, space: Cizici.uzay, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let g = CGGradient(colorsSpace: Cizici.uzay, colors: [UIColor.clear.cgColor, UIColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 0.9).cgColor] as CFArray, locations: [0.12, 0.42])!
        c.drawRadialGradient(g, startCenter: CGPoint(x: 128, y: 128), startRadius: 0, endCenter: CGPoint(x: 128, y: 128), endRadius: 128, options: .drawsAfterEndLocation)
        let s = SKSpriteNode(texture: SKTexture(cgImage: c.makeImage()!), size: CGSize(width: 1500, height: 1500)); s.zPosition = 50; dunya.addChild(s); karanlik = s
    }

    // MARK: zemin (3D basılmış, kuşbakışı akar; altında sis, üstünde ince bulut)
    /// Zeminin kenarlarını karartır: nesneler zeminden ayrışır, üstteki göstergeler okunur
    private func kararti() {
        let n = 128, c = CGContext(data: nil, width: n, height: n * 2, bitsPerComponent: 8, bytesPerRow: 0, space: Cizici.uzay, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        func g(_ l: [(CGFloat, CGFloat)]) -> CGGradient { CGGradient(colorsSpace: Cizici.uzay, colors: l.map { UIColor(red: 0.05, green: 0.02, blue: 0.10, alpha: $0.1).cgColor } as CFArray, locations: l.map(\.0))! }
        c.saveGState(); c.scaleBy(x: 1, y: 2); c.drawRadialGradient(g([(0, 0), (0.55, 0.06), (1, 0.55)]), startCenter: CGPoint(x: 64, y: 58), startRadius: 0, endCenter: CGPoint(x: 64, y: 58), endRadius: 92, options: .drawsAfterEndLocation); c.restoreGState()
        c.drawLinearGradient(g([(0, 0.6), (1, 0)]), start: CGPoint(x: 0, y: 256), end: CGPoint(x: 0, y: 200), options: [])
        let s = SKSpriteNode(texture: SKTexture(cgImage: c.makeImage()!), size: CGSize(width: Ekran.en + 30, height: Ekran.boy + 30)); s.position = CGPoint(x: Ekran.en / 2, y: Ekran.boy / 2); s.zPosition = 1; dunya.addChild(s)
    }
    private func zeminKur(_ b: Bolge) {
        guard zeminBolge != b else { return }; zeminBolge = b; let sonraki = oyun.gelecekBolge; Gorsel.ortak.zeminTut([b] + (sonraki.map { [$0] } ?? []))
        (zemin + bulutAlt + bulutUst).forEach { $0.removeFromParent() }; zemin = []; bulutAlt = []; bulutUst = []; Dokular.ortak.bosalt("z.")
        let en = 428.0, d: SKTexture; var soluk = 0.0
        if let g = Gorsel.ortak.al("z_" + b.rawValue) { d = g.orta; zeminBoy = en * g.boy.height / g.boy.width } else { d = Dokular.ortak.tek("z.d", sinir: (V(-187.5, -375), V(187.5, 375))) { ZeminResim.al(b).doseme }.0; zeminBoy = en * 2; soluk = 0.55 }
        for _ in 0..<(Int(Ekran.boy / zeminBoy) + 2) { let n = SKSpriteNode(texture: d, size: CGSize(width: en, height: zeminBoy + 0.6)); n.zPosition = -100; n.blendMode = .replace; n.color = UIColor(red: 0.12, green: 0.06, blue: 0.2, alpha: 1); n.colorBlendFactor = soluk; dunya.addChild(n); zemin.append(n) }
        if let g = Gorsel.ortak.al("bulut") {
            let sis = b.renk.karis(Renk(0xB8A8E0), 0.55).ui
            for (z, al, ust) in [(-80.0, 0.34, false), (45, 0.10, true)] { for _ in 0..<(Int(Ekran.boy / 640) + 2) { let n = SKSpriteNode(texture: g.orta, size: CGSize(width: 460, height: 640.6)); n.zPosition = z; n.alpha = al; n.color = sis; n.colorBlendFactor = 1; dunya.addChild(n); if ust { bulutUst.append(n) } else { bulutAlt.append(n) } } }
        }
        // Bölge oynanırken sıradakiler hazırlanır: dev, sonraki zemin, dev müziği ve sonraki müzik
        Task.detached(priority: .utility) { Dokular.ortak.devHazirla(b.boss); if let s = sonraki, !Olcum.eski { Olcum.olay("zemin+"); Gorsel.ortak.zeminHazirla(s); Olcum.olay("zemin-") } }
        let m = Oyun.muzikler(b); Ses.ortak.muzikHazirla([m.yol, m.dev] + (sonraki.map { [Oyun.muzikler($0).yol] } ?? []))
    }
    private func zeminAdim(_ dt: Double) {
        let h = oyun.dev != nil ? 26.0 : 48, yan = (oyun.o.konum.x / Ekran.en - 0.5); zeminKay += h * dt
        func akit(_ l: [SKSpriteNode], _ boy: Double, _ hiz: Double, _ g: Double) { let r = (zeminKay * hiz).truncatingRemainder(dividingBy: boy); for (i, n) in l.enumerated() { n.position = CGPoint(x: Ekran.en / 2 - yan * g, y: (Double(i) + 0.5) * boy - r) } }
        akit(zemin, zeminBoy, 1, 34); akit(bulutAlt, 640, 1.7, 52); akit(bulutUst, 640, 6.5, 80)
    }

    // MARK: kare
    /// Pencere değişince çağrılır: duran çizim yeniden başlar
    func uyandir() { pencereSure = 0; view?.isPaused = false }
    override func update(_ simdi: TimeInterval) {
        Olcum.kare()
        var dt = son == 0 ? 1 / 60 : min(simdi - son, 0.05); son = simdi; if abs(dt - 1 / 60) < 0.004 { dt = 1 / 60 }
        #if targetEnvironment(simulator)
        if bot != nil, depo.pencere == .kart { depo.kartSec(0) }
        #endif
        guard case .yok = depo.pencere else { // son patlamalar 1 sn daha oynar, sonra çizim durur (pil, ısı)
            olaylar(); pencereSure += dt; if pencereSure > 1, !Olcum.eski { son = 0; view?.isPaused = true }; return }
        pencereSure = 0
        #if targetEnvironment(simulator)
        bot?.adim()
        #endif
        if yavas > 0 { yavas -= dt; dt *= 0.32 }
        t += dt; let n = dt > 0.024 ? 2 : 1; for _ in 0..<n { oyun.adim(dt / Double(n)) }
        olaylar(); zeminAdim(dt); esle(dt); efekt.adim(dt); hud.guncelle(oyun, dt)
        if sarsinti > 0.2 { sarsinti *= pow(0.02, dt * 2.2); if depo.p.ayar.sarsinti { dunya.position = CGPoint(x: .random(in: -1...1) * sarsinti, y: .random(in: -1...1) * sarsinti) } } else { dunya.position = .zero }
        Ses.ortak.gerilim(oyun.gerilim)
        let m = oyun.muzik; if m != sonMuzik { sonMuzik = m; Ses.ortak.muzik(m) } // dev gelince, ölünce ve pencere açılmadan bölge değişince (Sonsuz, Dev Avı)
        depo.guncelle()
    }

    private func al(_ ad: String, _ z: CGFloat, _ r: () -> Resim) -> SKSpriteNode {
        if let s = havuz[ad]?.popLast() { s.isHidden = false; s.alpha = 1; s.setScale(1); return s }
        let (d, b, c) = Dokular.ortak.tek(ad, r), s = SKSpriteNode(texture: d, size: b); s.anchorPoint = c; s.name = ad; s.zPosition = z + CGFloat(no % 40) * 0.01; no += 1; if let a = Gorsel.ad(ad), let g = Gorsel.ortak.al(a) { if g.isik { s.blendMode = .add }; if g.kareler.count > 1 { filmler[ad] = g.kareler } }; dunya.addChild(s); return s
    }
    /// Çok kareli basımı oynatır; tek kareliyse false
    @discardableResult private func oynat(_ s: SKSpriteNode, _ t: Double, _ hiz: Double = 14) -> Bool { guard let a = s.name, let l = filmler[a] else { return false }; let d = l[abs(Int(t * hiz)) % l.count]; if s.texture !== d { s.texture = d }; return true }
    private func esle(_ dt: Double) {
        for v in oyun.silinen { if let s = v.gorsel as? SKSpriteNode, let ad = s.name { s.isHidden = true; havuz[ad, default: []].append(s) } else if let n = v.gorsel as? SKNode { (n as? ResimDugum)?.golge?.removeFromParent(); if let d = v as? DusmanV, d.boss == nil, !d.gizli { dusur(n, d.darbeYon) } else { n.removeFromParent() } }; v.gorsel = nil
            if v is Isin { let k = ObjectIdentifier(v); isiNode.removeValue(forKey: k)?.removeFromParent() } }
        oyun.silinen.removeAll(keepingCapacity: true)
        // Gemi
        let o = oyun.o; gemi.position = p(o.konum); gemi.oynat(t, egim: CGVector(dx: o.yatis * 7, dy: 2.5), yatis: o.yatis); gemi.zRotation = -o.yatis * 0.14; gemi.xScale = k(o.konum); gemi.yScale = k(o.konum); for m in motorlar { oynat(m, t, 16); m.yScale = 0.62 + 0.10 * sin(t * 31); m.xScale = 0.8 }; gemiGolge.position = CGPoint(x: gemi.position.x + 20, y: gemi.position.y - 46); gemiGolge.xScale = gemi.xScale * 0.66; gemiGolge.yScale = gemi.yScale * 0.6; gemiGolge.zRotation = gemi.zRotation; gemiGolge.isHidden = o.can <= 0
        if let i = depo.p.iz, depo.p.acik(i), o.can > 0 { izSure -= dt; if izSure <= 0 { izSure = i == .halka ? 0.16 : 0.08; efekt.iz(i, CGPoint(x: gemi.position.x + .random(in: -7...7) * (i == .halka ? 0 : 1), y: gemi.position.y - 30 * gemi.yScale)) } }
        gemi.alpha = o.can <= 0 ? 0 : o.dokunulmaz > 0 && oyun.zaman > 2 ? (sin(t * 40) > 0 ? 1 : 0.45) : 1
        kalkan.isHidden = o.kalkan == 0 && o.zirhli <= 0; if !kalkan.isHidden { kalkan.position = gemi.position; kalkan.zRotation = t * 0.4; kalkan.setScale(o.zirhli > 0 ? 1.15 + sin(t * 9) * 0.05 : 0.9); kalkan.alpha = o.zirhli > 0 ? 1 : 0.55 + Double(o.kalkan) * 0.12 }
        karanlik?.position = gemi.position
        diz(oyun.testereler, &testereler, "m.testere.\(oyun.seviyesi(.testere) >= 10)", 24) { SilahResim.mermi(.testere, evrim: self.oyun.seviyesi(.testere) >= 10) }; for s in testereler { s.zRotation = t * 14 }
        diz(oyun.sahinler, &sahinler, "m.sahin.\(oyun.seviyesi(.sahin) >= 10)", 24) { SilahResim.mermi(.sahin, evrim: self.oyun.seviyesi(.sahin) >= 10) }; for (i, s) in sahinler.enumerated() { s.xScale = s.yScale * (1 - 0.25 * (0.5 + 0.5 * sin(t * 16 + Double(i)))) }
        // Oyuncu mermileri
        for m in oyun.mermiler {
            let s: SKSpriteNode; if let g = m.gorsel as? SKSpriteNode { s = g } else { s = al("m.\(m.silah.rawValue).\(m.evrim)", 18) { SilahResim.mermi(m.silah, evrim: m.evrim) }; m.gorsel = s }
            let q = k(m.konum); oynat(s, m.yas + m.konum.x * 0.01); s.position = p(m.konum); s.zRotation = -m.aci; s.setScale(q)
            switch m.silah { case .alev: s.setScale(m.r / 13 * (m.evrim ? 0.40 : 0.66) * q); s.alpha = min(m.evrim ? 0.34 : 0.42, m.sure * 3) /* evrimde üç kol üst üste biniyor: yalnız görüntü küçük, vuruş alanı aynı */; s.zRotation = m.yas * 5 + m.konum.x; case .hilal: s.setScale(m.r / 15 * 0.9 * q); case .cam: s.setScale(m.olcek * q); case .sahin: s.setScale((m.tur == 9 ? 1.2 : 0.55) * q); case .fuze: s.setScale(m.olcek * q); default: break }
        }
        for m in oyun.dmermiler {
            let s: SKSpriteNode; if let g = m.gorsel as? SKSpriteNode { s = g } else { s = al("dm." + m.tur.rawValue, 34) { DusmanMermiResim.al(m.tur) }; if s.children.isEmpty { s.addChild(yerIzi(m.tur)) }; m.gorsel = s }
            // Çapa merminin başıdır: vuran yer görünen yerdir. Namludan küçük çıkıp büyür.
            let a = m.tur == .kemik ? m.yas * 7 + m.konum.x * 0.03 : -m.aci; s.position = p(m.konum); s.zRotation = a; oynat(s, m.yas + m.konum.x * 0.01); s.setScale((0.45 + 0.55 * min(m.yas / 0.16, 1)) * k(m.konum))
            if let g = s.children.first { g.position = CGPoint(x: 9 * cos(a) - 26 * sin(a), y: -9 * sin(a) - 26 * cos(a)) }
        }
        for e in oyun.esyalar {
            let s: SKSpriteNode; if let g = e.gorsel as? SKSpriteNode { s = g } else { s = al("y." + e.tur.rawValue, 12) { EsyaResim.al(e.tur) }; e.gorsel = s }
            let q = k(e.konum); s.position = p(e.konum); if oynat(s, e.yas + e.konum.x * 0.01, 10) { s.setScale(q); s.zRotation = sin(e.yas * 3) * 0.1 } else if e.tur == .altin { s.xScale = max(abs(cos(e.yas * 5)), 0.15) * q; s.yScale = q } else { s.setScale((1 + 0.08 * sin(e.yas * 6)) * q); s.zRotation = sin(e.yas * 3) * 0.16 }
        }
        for d in oyun.dusmanlar { dusman(d) }
        for x in oyun.tuzaklar { tuzak(x) }
        for a in oyun.alanlar { alan(a) }
        for i in oyun.isinlar { isin(i) }
    }
    /// Ölen düşman bir an darbenin yönünde savrulur, patlamanın içinde kaybolur
    private func dusur(_ n: SKNode, _ y: V) {
        n.run(.sequence([.group([.moveBy(x: y.x * 24, y: -y.y * 24, duration: 0.15), .scale(by: 0.7, duration: 0.15), .rotate(byAngle: y.x < 0 ? 0.5 : -0.5, duration: 0.15), .fadeOut(withDuration: 0.15)]), .removeFromParent()]))
    }
    /// Merminin zemindeki izi: ışıyan türler yere ışık vurur, katılar gölge düşürür
    private func yerIzi(_ m: DusmanMermi) -> SKSpriteNode {
        let (d, _, _) = Dokular.ortak.tek("e.yerisik") { EfektResim.al(.parlama) }, s = SKSpriteNode(texture: d), isik = [.kor, .simsek, .zehir, .buz].contains(m)
        s.size = isik ? CGSize(width: 54, height: 42) : CGSize(width: 30, height: 22); s.blendMode = isik ? .add : .alpha; s.color = isik ? m.dagilma.1.ui : UIColor(red: 0.07, green: 0.02, blue: 0.1, alpha: 1); s.colorBlendFactor = 1; s.alpha = isik ? 0.30 : 0.55; s.zPosition = -32; return s
    }
    private func diz(_ l: [V], _ n: inout [SKSpriteNode], _ ad: String, _ z: CGFloat, _ r: () -> Resim) {
        if let f = n.first, f.name != ad { n.forEach { $0.removeFromParent() }; n = [] }
        while n.count < l.count { n.append(al(ad, z, r)) }; for (i, s) in n.enumerated() { s.isHidden = i >= l.count; if i < l.count { s.position = p(l[i]); s.setScale(k(l[i])) } }
    }
    private func dusman(_ d: DusmanV) {
        let s: ResimDugum
        if let g = d.gorsel as? ResimDugum { s = g } else {
            if let b = d.boss { s = ResimDugum("b." + b.rawValue, tek: "bt." + b.rawValue) { BossResim.al(b) }; s.zPosition = 10 } else { let u = d.tur!; s = ResimDugum("d." + u.rawValue, tek: "dt." + u.rawValue) { DusmanResim.al(u) }; s.zPosition = 14 + CGFloat(no % 18) * 0.2; no += 1 }
            if let b = d.boss { s.yukselt("b." + b.rawValue, kat: 4, adim: 2) { BossResim.al(b) } } else { let u = d.tur!; s.yukselt("d." + u.rawValue, kat: 2, adim: 1.5) { DusmanResim.al(u) } }
            if d.tur == .tilki { s.konturEkle() } // turuncu kürk kuma karışıyordu
            s.yerlestir(); d.gorsel = s; dunya.addChild(s); let g = d.boss.map { b in golge("b." + b.rawValue) { BossResim.al(b) } } ?? golge("d." + d.tur!.rawValue) { DusmanResim.al(d.tur!) }; s.golge = g; dunya.addChild(g)
            if d.elit != nil { let a = efektDugum(.parlama); a.blendMode = .add; a.color = elitRenk(d.elit!); a.colorBlendFactor = 1; a.zPosition = -0.1; a.setScale(1.35); a.alpha = 0.7; a.name = "elit"; s.addChild(a)
                let c = SKSpriteNode(color: UIColor(white: 0, alpha: 0.6), size: CGSize(width: 34, height: 5)), i = SKSpriteNode(color: elitRenk(d.elit!), size: CGSize(width: 32, height: 3)); i.anchorPoint.x = 0; i.position.x = -16; i.name = "can"; c.addChild(i); c.position.y = 34; c.zPosition = 0.195; c.name = "cubuk"; i.zPosition = 0.001; s.addChild(c) }
        }
        let q = k(d.konum), be = d.boss != nil ? 9.0 : 4.5; s.position = p(d.konum); s.oynat(d.donuk > 0 ? 0 : t + d.faz, egim: CGVector(dx: (d.konum.x / Ekran.en - 0.5) * be * 1.6 + d.hiz.x * 0.012, dy: be * 0.35)); s.zRotation = -d.aci + (d.sersem > 0 ? sin(t * 24) * 0.17 : 0)
        // Darbe: gövde geri esner. Hazırlık: saldırmadan önce basılıp şişer (renge bağlı olmayan işaret)
        let b0: CGFloat = q * CGFloat(d.olcek * (oyun.ayar.kural == .devler && d.boss == nil ? 1.15 : 1)), db = CGFloat(d.darbe * d.darbe), hz = CGFloat(oyun.hazirlik(d)), es: CGFloat = d.boss != nil ? 0.012 : 0.10, kay: CGFloat = (d.boss != nil ? 2.5 : 6) * db * q
        s.position.x += CGFloat(d.darbeYon.x) * kay + CGFloat(sin(t * 60)) * 1.1 * hz; s.position.y -= CGFloat(d.darbeYon.y) * kay
        s.xScale = b0 * (1 + es * db + 0.15 * hz); s.yScale = b0 * (1 - es * db - 0.10 * hz)
        s.alpha = (d.tur == .mumya && d.evre == 9 ? 0.35 : d.opaklik) * (d.boss != nil ? 1 : kis((d.konum.y + 45) / 45, 0, 1))
        if let g = s.golge { let u = (d.boss != nil ? 74.0 : 42) * q; g.position = CGPoint(x: s.position.x + u * 0.35, y: s.position.y - u); g.zRotation = s.zRotation; g.xScale = s.xScale * 0.68; g.yScale = s.yScale * 0.62; g.alpha = 0.30 * s.alpha }
        let g = d.donuk > 0 ? 1 : d.yanik > 0 ? 2 : d.zehir > 0 ? 3 : d.yavas > 0 ? 4 : d.kalkan > 0 ? 5 : d.tur == .yengec && d.evre == 1 ? 6 : 0
        s.parla(d.parla > 0 ? (d.boss != nil ? 0.32 : 0.75) : d.tur == .tilki && (g == 0 || g == 5) ? 0.3 : 0)
        if g != s.gorunum { s.gorunum = g; switch g { case 1: s.boya(UIColor(red: 0.45, green: 0.75, blue: 1, alpha: 1), 0.75); case 2: s.boya(UIColor(red: 1, green: 0.55, blue: 0.3, alpha: 1), 0.5); case 3: s.boya(UIColor(red: 0.6, green: 1, blue: 0.35, alpha: 1), 0.55); case 4: s.boya(UIColor(red: 0.6, green: 0.85, blue: 1, alpha: 1), 0.45); case 6: s.boya(UIColor(red: 0.34, green: 0.34, blue: 0.46, alpha: 1), 0.7) /* kapanmış yengeç: koyu kabuk */; default: s.boya(nil, 0) }
            if g == 5, s.childNode(withName: "kalkan") == nil { let k = efektDugum(.kalkan); k.setScale(d.r / 30); k.name = "kalkan"; k.zPosition = 0.18; s.addChild(k) } else if d.kalkan <= 0 { s.childNode(withName: "kalkan")?.removeFromParent() } }
        if d.elit != nil { s.childNode(withName: "cubuk")?.zRotation = d.aci; (s.childNode(withName: "cubuk/can") as? SKSpriteNode)?.xScale = max(d.can / d.enCan, 0) }
        if d.yanik > 0, d.boss == nil, Int.random(in: 0..<9) == 0 { efekt.parca(.alevParca, p(d.konum), 1, UIColor(red: 1, green: 0.6, blue: 0.2, alpha: 1)) }
    }
    private func elitRenk(_ e: DusmanV.Ek) -> UIColor { switch e { case .kalkanli: UIColor(red: 0.2, green: 0.8, blue: 0.9, alpha: 1); case .cabuk: UIColor(red: 1, green: 0.9, blue: 0.2, alpha: 1); case .patlayan: UIColor(red: 1, green: 0.35, blue: 0.2, alpha: 1); case .sifaci: UIColor(red: 0.4, green: 1, blue: 0.5, alpha: 1) } }
    private func tuzak(_ x: TuzakV) {
        let ek = x.evre == 1 && [.mayin, .sahte, .gayzer].contains(x.tur), s: ResimDugum
        if let g = x.gorsel as? ResimDugum, g.gorunum == (ek ? 1 : 0) { s = g } else {
            (x.gorsel as? SKNode)?.removeFromParent(); s = ResimDugum((ek ? "te." : "t.") + x.tur.rawValue) { ek ? TuzakResim.ek(x.tur)! : TuzakResim.al(x.tur) }; s.gorunum = ek ? 1 : 0; if [.kaya, .sahte, .cit, .mayin].contains(x.tur) { s.yukselt((ek ? "te." : "t.") + x.tur.rawValue, kat: 4, adim: 1.8) { ek ? TuzakResim.ek(x.tur)! : TuzakResim.al(x.tur) } }; s.yerlestir(); x.gorsel = s; dunya.addChild(s)
            switch x.tur { case .girdap, .gayzer: s.zPosition = ek ? 16 : -30; case .zehir, .ayaz: s.zPosition = 6; s.alpha = 0.85; default: s.zPosition = 16 }
            if x.tur == .cit { // ikinci dikilitaş + ışınlar
                let y = ResimDugum("t.cit") { TuzakResim.al(.cit) }; y.yerlestir(); y.position.x = x.es.x; s.addChild(y); for c in s.children where c !== y { c.position.x -= x.es.x }
                for (a, w) in [(-187.5 - x.es.x / 2 - 20, 375.0), (187.5 + x.es.x / 2 + 20, 375.0)] { for (h, r, bl) in [(16.0, UIColor(red: 1, green: 0.45, blue: 0.15, alpha: 0.55), 0.0), (6, UIColor(red: 1, green: 0.92, blue: 0.6, alpha: 1), 0.01)] { let i = SKSpriteNode(texture: Efektler.serit, size: CGSize(width: w, height: h)); i.color = r; i.colorBlendFactor = 1; i.blendMode = .add; i.position = CGPoint(x: a + (a < 0 ? -x.es.x / 2 + 20 : x.es.x / 2 - 20), y: 21); i.zPosition = 0.1 + bl; i.name = "isin"; s.addChild(i) } }
            }
        }
        let q = k(x.konum); s.position = p(x.konum); s.setScale(q); if [.girdap, .gayzer].contains(x.tur), !ek { s.yScale = q * 0.78 }; if x.tur == .kaya, !s.canli { s.zRotation = -x.aci } else if x.tur != .cit { s.oynat(t + x.yas, egim: CGVector(dx: (x.konum.x / Ekran.en - 0.5) * 9, dy: 3)) }
        if x.tur == .cit { for c in s.children where c.name == "isin" { c.yScale = 1 + 0.25 * sin(t * 30) } }
        if x.tur == .gayzer { s.alpha = ek ? min(1, (2.3 - x.sayac) * 5) : x.sayac < 0 ? 0 : 0.6 + 0.4 * sin(x.sayac * 18); if ek { s.yScale = min(1, (x.sayac - 1.2) * 9) * q } }
        if x.tur == .goktasi, Int.random(in: 0..<3) == 0 { efekt.parca(.duman, p(x.konum - V(0, 20)), 1, UIColor(white: 0.4, alpha: 1)) }
    }
    private func alan(_ a: Alan) {
        let s: SKSpriteNode
        if let g = a.gorsel as? SKSpriteNode { s = g } else {
            switch a.tur { case .hortum: s = al("m.hortum.\(a.evrim)", 9) { SilahResim.mermi(.hortum, evrim: a.evrim) }
            case .dostAtes where a.evrim: s = al("e.halka", 22) { EfektResim.al(.halka) }; s.color = UIColor(red: 1, green: 0.5, blue: 0.15, alpha: 1); s.colorBlendFactor = 1; s.blendMode = .add
            case .ates, .dostAtes: s = al("m.alev.false", 5) { SilahResim.mermi(.alev, evrim: false) }
            default: s = al("e.duman", 5) { EfektResim.al(.duman) }; s.color = a.tur == .zehir ? UIColor(red: 0.8, green: 0.9, blue: 0.1, alpha: 1) : UIColor(red: 0.45, green: 0.95, blue: 0.3, alpha: 1); s.colorBlendFactor = 1 }
            a.gorsel = s }
        oynat(s, a.yas, 12); s.position = p(a.konum); let en = max(s.size.width / max(abs(s.xScale), 0.001), 1); s.setScale(a.r * 2 / en * (a.tur == .hortum ? 1 : 1.1) * k(a.konum)); s.zRotation = t * (a.tur == .hortum ? -9 : 1.5); s.alpha = min(1, a.sure * 3) * (a.tur == .hortum ? 0.85 : a.tur == .zehir || a.tur == .dostZehir ? 0.5 : 0.75)
    }
    private func isin(_ i: Isin) {
        let k = ObjectIdentifier(i), c = isiNode[k] ?? { let c = IsinDugum(); c.zPosition = 32; dunya.addChild(c); isiNode[k] = c; return c }()
        let r: UIColor = switch i.tur { case .oyuncu: Silah.serap.renk.ui; case .oyuncuEvrim: UIColor(hue: CGFloat((t * 0.6 + i.b.x / 400).truncatingRemainder(dividingBy: 1)).magnitude, saturation: 0.65, brightness: 1, alpha: 1); case .goz: UIColor(red: 0.3, green: 1, blue: 1, alpha: 1); case .ruh: UIColor(red: 0.75, green: 0.5, blue: 1, alpha: 1); default: UIColor(red: 1, green: 0.4, blue: 0.2, alpha: 1) }
        c.guncelle(p(i.konum), p(i.b), en: i.en, r, acik: i.acik, t, alfa: i.acik ? min(1, max(i.sure, 0.1) * 8) : 0.45 + 0.55 * abs(sin(t * 14)))
    }

    // MARK: olaylar
    private func olaylar() {
        for x in oyun.olaylar {
            switch x {
            case .ses(let s): Ses.ortak.cal(s)
            case .atis(let s, let e): Ses.ortak.atis(s, e)
            case .patlama(let k, let b, let r): efekt.patlama(p(k), b, r.ui)
            case .parca(let e, let k, let n, let r): efekt.parca(e, p(k), n, r.ui)
            case .halka(let k, let b, let r): efekt.halka(p(k), b, r.ui)
            case .sayi(let k, let n, let kr): efekt.sayi(p(k), n, kr)
            case .yazi(let s, let k, let r): efekt.yazi(s, p(k), r.ui)
            case .simsek(let l, let r): efekt.simsek(l.map(p), r.ui)
            case .siyirma(let m, let g): efekt.siyirma(p(m), p(g))
            case .isabet(let m, let y, let r, let a): efekt.isabet(p(m), CGVector(dx: y.x, dy: -y.y), r.ui, agir: a)
            case .savrul(let k, let y, let n, let r): efekt.savrul(p(k), CGVector(dx: y.x, dy: -y.y), n, r.ui)
            case .sarsinti(let g): sarsinti = max(sarsinti, g * 0.55)
            case .titre(let n): if depo.p.ayar.titresim { n >= 3 ? Titresim.agir() : n == 2 ? Titresim.orta() : Titresim.hafif() }
            case .pano(let a, let b): hud.pano(a, b)
            case .bolge(let b): zeminKur(b); hud.bolge(b)
            case .beyaz(let r): hud.isik(r.ui)
            case .yavasla(let s): yavas = max(yavas, min(s, 1.3))
            }
        }
        oyun.olaylar.removeAll(keepingCapacity: true)
    }

    // MARK: dokunma
    override func touchesBegan(_ d: Set<UITouch>, with e: UIEvent?) {
        for x in d { let k = x.location(in: self)
            if hud.durdurMu(k) { Titresim.hafif(); depo.duraklat() } else if hud.gucMu(k) || surukleyen != nil { oyun.gucKullan() } else { surukleyen = x; sonYer = k } }
    }
    override func touchesMoved(_ d: Set<UITouch>, with e: UIEvent?) {
        guard let x = surukleyen, d.contains(x), case .yok = depo.pencere else { return }; let k = x.location(in: self), h = depo.p.ayar.hassasiyet
        oyun.surukle(V((k.x - sonYer.x) * h, -(k.y - sonYer.y) * h)); sonYer = k
    }
    override func touchesEnded(_ d: Set<UITouch>, with e: UIEvent?) { if let x = surukleyen, d.contains(x) { surukleyen = nil } }
    override func touchesCancelled(_ d: Set<UITouch>, with e: UIEvent?) { surukleyen = nil }
}
