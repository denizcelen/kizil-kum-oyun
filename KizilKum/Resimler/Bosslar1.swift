import Foundation

// İlk beş dev: Kum Ejderi, Kızıl Kanat, Üç Başlı Kobra, Kemik Mamut, Unutulan Firavun.
// Baş hareketi `kay` ile verilir: aynı `kay`ı taşıyan parçalar kendi menteşelerinde dönse de birbirinden kopmaz.

enum BossResim1 {
    static func al(_ b: Boss) -> Resim? {
        switch b {
        case .ejder: return olcekle(ejder(), olcek(b))
        case .kanat: return olcekle(kanat(), olcek(b))
        case .uckobra: return olcekle(uckobra(), olcek(b))
        case .mamut: return olcekle(mamut(), olcek(b))
        case .firavun: return olcekle(firavun(), olcek(b))
        default: return nil
        }
    }
    /// Çizimler rahat koordinatta; hedef boya burada iner
    private static func olcek(_ b: Boss) -> Double { switch b { case .ejder: return 0.92; case .kanat, .firavun: return 0.95; default: return 1 } }
    static func nokta(_ b: Boss) -> BossNokta? {
        guard var n = ham(b) else { return nil }
        let o = olcek(b); n.carp = n.carp.map { ($0.0 * o, $0.1 * o) }; n.agiz = n.agiz.map { $0 * o }; return n
    }
    private static func ham(_ b: Boss) -> BossNokta? {
        switch b {
        case .ejder: return BossNokta(carp: [(V(0, -14), 40), (V(0, 36), 30), (V(72, -26), 32), (V(82, 30), 28), (V(-84, 20), 32)], agiz: [V(0, 66)])
        case .kanat: return BossNokta(carp: [(V(0, -8), 30), (V(0, 44), 28), (V(-52, -20), 28), (V(52, -20), 28), (V(-94, -38), 25), (V(94, -38), 25)], agiz: [V(0, 78), V(-76, 12), V(76, 12)])
        case .uckobra: return BossNokta(carp: [(V(0, -48), 36), (V(-82, -22), 30), (V(82, -22), 30), (V(0, 22), 30), (V(-46, 56), 32), (V(46, 56), 32)], agiz: [V(0, -32), V(-83, -8), V(83, -8)])
        case .mamut: return BossNokta(carp: [(V(0, -58), 38), (V(0, -6), 44), (V(0, 50), 26), (V(-74, 22), 32), (V(74, 22), 32)], agiz: [V(0, 64), V(-26, -8), V(26, -8)])
        case .firavun: return BossNokta(carp: [(V(0, -38), 42), (V(0, 26), 42), (V(0, 66), 32), (V(-60, 6), 24), (V(60, 6), 24)], agiz: [V(0, -8), V(-71, -46), V(71, -46)])
        default: return nil
        }
    }
}

// MARK: - Ortak araçlar

fileprivate typealias Nk = (Double, Double)
/// Sayı çiftlerinden nokta; s = -1 sol yan
fileprivate func nk(_ s: Double, _ l: [Nk]) -> [V] { l.map { V($0.0 * s, $0.1) } }
/// Sağ yarısı verilen (yukarıdan aşağı) bakışımlı biçim
fileprivate func es(_ l: [Nk]) -> [V] {
    let r = l.map { V($0.0, $0.1) }
    return r + r.reversed().filter { $0.x != 0 }.map { V(-$0.x, $0.y) }
}
/// Üç tonlu gövde: ışık sol üstten
fileprivate func kat(_ y: Yol, _ r: Renk, _ k: Double = 1.6, acik: Double = 0.4, koyu: Double = 0.45) -> Katman {
    let (a, b) = y.sinir
    return Katman(y, .dogrusal(a, V(a.x + (b.x - a.x) * 0.7, b.y), [(0, r.acik(acik)), (0.42, r), (1, r.koyu(koyu))]), cizgi: k > 0 ? r.koyu(0.8) : nil, kalinlik: k)
}
fileprivate func organik(_ n: [V], _ r: Renk, _ k: Double = 1.6, acik: Double = 0.4, koyu: Double = 0.45) -> Katman { kat(Yol.egri(n), r, k, acik: acik, koyu: koyu) }
fileprivate func keskin(_ n: [V], _ r: Renk, _ k: Double = 1.4, acik: Double = 0.4, koyu: Double = 0.45) -> Katman { kat(Yol.cokgen(n), r, k, acik: acik, koyu: koyu) }
fileprivate func hat(_ n: [V], _ r: Renk, _ k: Double, _ o: Double = 1) -> Katman { Katman(cizgi: Yol.egri(n, kapali: false), r, k, opaklik: o) }
fileprivate func lerp(_ a: V, _ b: V, _ t: Double) -> V { a + (b - a) * t }

/// Eğri boru: gövde, boyun, kuyruk, diş, boynuz. t = 0...1 boyunca nokta/normal/kalınlık verir.
fileprivate struct Boru {
    var h: [V], k: [Double]
    init(_ h: [V], _ k: [Double]) { self.h = h; self.k = k }
    func at(_ t: Double) -> (p: V, n: V, k: Double) {
        let u = kis(t, 0, 1) * Double(h.count - 1), i = min(Int(u), h.count - 2), f = u - Double(i)
        let a = h[max(i - 1, 0)], b = h[i], c = h[i + 1], d = h[min(i + 2, h.count - 1)]
        let m1 = (c - a) * 0.5, m2 = (d - b) * 0.5, f2 = f * f, f3 = f2 * f
        var p = b * (2 * f3 - 3 * f2 + 1); p += m1 * (f3 - 2 * f2 + f); p += c * (3 * f2 - 2 * f3); p += m2 * (f3 - f2)
        var q = b * (6 * f2 - 6 * f); q += m1 * (3 * f2 - 4 * f + 1); q += c * (6 * f - 6 * f2); q += m2 * (3 * f2 - 2 * f)
        let y = q.birim
        return (p, V(-y.y, y.x), karis(k[min(i, k.count - 1)], k[min(i + 1, k.count - 1)], f))
    }
    /// yan: merkezden kaç yarıçap yana; oran: kalınlık çarpanı; it: sabit kayma (kalınlık oranı)
    func yol(yan: Double = 0, oran: Double = 1, it: V = .sifir, _ t0: Double = 0, _ t1: Double = 1) -> Yol {
        let m = (h.count - 1) * 3
        var a: [V] = [], b: [Double] = []
        for i in 0...m { let q = at(karis(t0, t1, Double(i) / Double(m))); a.append(q.p + q.n * (yan * q.k / 2) + it * q.k); b.append(q.k * oran) }
        return Yol.uzuv(a, b)
    }
    func govde(_ r: Renk, _ kenar: Double = 1.7, parlak: Double = 0.55, uc: Double = 0.03) -> [Katman] {
        [kat(yol(), r, kenar, acik: 0.2, koyu: 0.5),
         Katman(yol(oran: 0.6, it: V(-0.1, -0.12), uc, 1 - uc), r.acik(0.22), opaklik: 0.5),
         Katman(yol(oran: 0.16, it: V(-0.2, -0.24), uc + 0.01, 0.99 - uc), r.acik(0.75), opaklik: parlak)]
    }
    /// Boruyu enine saran şerit (halka, karın pulu)
    func serit(_ t: Double, _ en: Double, _ a: Double = -1, _ b: Double = 1, sis: Double = 0.18) -> Yol {
        let q = at(t), w = at(min(t + en, 1))
        func p(_ z: (p: V, n: V, k: Double), _ x: Double) -> V { z.p + z.n * (x * z.k / 2) + V(z.n.y, -z.n.x) * (sis * z.k * (1 - x * x)) }
        let o = (a + b) / 2
        return Yol.egri([p(q, a), p(q, o), p(q, b), p(w, b), p(w, o), p(w, a)], gerginlik: 0.5)
    }
    func diken(_ t: Double, yan: Double, boy: Double, en: Double, egim: Double = 0) -> [V] {
        let q = at(t), n = q.n * yan, d = V(-q.n.y, q.n.x) * yan, k = q.p + n * (q.k / 2 - 2)
        return [k - d * (en / 2), k + n * boy + d * egim, k + d * (en / 2)]
    }
}
/// Işıldayan taş
fileprivate func tas(_ m: V, _ r: Double, _ c: Renk) -> [Katman] {
    [Katman(Yol.daire(m, r + 1.6), Renk(0x7A4A1C), cizgi: Renk(0x2A1108), kalinlik: 0.9),
     Katman(Yol.daire(m, r), .radyal(m + V(-r * 0.3, -r * 0.4), r * 1.5, [(0, c.acik(0.75)), (0.5, c), (1, c.koyu(0.5))]), isima: (c.saydam(0.7), r * 1.3)),
     Katman(Yol.elips(m + V(-r * 0.35, -r * 0.4), r * 0.3, r * 0.2, don: -35), Renk.beyaz, opaklik: 0.9)]
}
/// Öfkeli badem göz. s: hangi yan (iç köşe ortaya ve aşağı bakar)
fileprivate func goz(_ m: V, _ s: Double, _ rx: Double, _ ry: Double, _ c: Renk, bebek: Renk = Renk(0x1A0508), egim: Double = 22) -> [Katman] {
    let don = -egim * s
    func e(_ x: Double, _ y: Double) -> Yol { Yol.egri([V(-x, 0), V(-x * 0.2, -y), V(x, -y * 0.25), V(x * 0.35, y)].map { V($0.x * s, $0.y).don(don * derece) + m }, gerginlik: 0.9) }
    return [Katman(e(rx + 2.6, ry + 2.4), Renk(0x1E0A0C)),
            Katman(e(rx, ry), .radyal(m, rx * 1.1, [(0, c.acik(0.85)), (0.5, c.acik(0.2)), (1, c.koyu(0.2))]), isima: (c.saydam(0.95), 6)),
            Katman(Yol.elips(m + V(-0.4 * s, 0.2), rx * 0.17, ry * 0.86, don: don * 0.4), bebek),
            Katman(Yol.daire(m + V(-rx * 0.3, -ry * 0.35), ry * 0.24), Renk.beyaz)]
}
/// Sivri diş: kök ortası, uç
fileprivate func dis(_ k: V, _ u: V, _ en: Double, _ r: Renk = Renk(0xFFF4DC)) -> Katman {
    let d = (u - k).birim, n = V(-d.y, d.x) * (en / 2), orta = lerp(k, u, 0.5)
    return Katman(Yol.egri([k + n, orta + n * 0.75, u, orta - n * 0.75, k - n], gerginlik: 0.7), .dogrusal(k, u, [(0, r.koyu(0.25)), (0.4, r), (1, Renk.beyaz)]), cizgi: Renk(0x3A1712), kalinlik: 0.9)
}
/// Tüy: kökten uca
fileprivate func tuy(_ k: V, _ aci: Double, _ boy: Double, _ en: Double, _ r: Renk, _ uc: Renk, kenar: Double = 1.2) -> [Katman] {
    let y = Yol.egri([V(0, -en * 0.28), V(boy * 0.45, -en * 0.5), V(boy * 0.86, -en * 0.36), V(boy, 0), V(boy * 0.84, en * 0.38), V(boy * 0.4, en * 0.48), V(0, en * 0.28)], gerginlik: 0.85).tasi(k, don: aci)
    let u = k + V.aci(aci * derece, boy), c = r.koyu(0.78)
    return [Katman(y, .dogrusal(k, u, [(0, r.koyu(0.25)), (0.45, r), (0.72, r.acik(0.12)), (0.8, uc), (1, uc.koyu(0.25))]), cizgi: c, kalinlik: kenar),
            hat([k + V.aci(aci * derece, boy * 0.12), lerp(k, u, 0.5), lerp(k, u, 0.9)], r.acik(0.6), 0.9, 0.55)]
}
/// Zarlı yelpaze yüzgeç; kök (0,0). Işınlar açı+boy.
fileprivate func yelpaze(_ isin: [(Double, Double)], _ s: Double, _ zar: Renk, _ uc: Renk, _ kemik: Renk) -> [Katman] {
    let u = isin.map { V(cos($0.0 * derece) * $0.1 * s, sin($0.0 * derece) * $0.1) }, enUzun = isin.map { $0.1 }.max()!
    var y = Yol(); y.adimlar.append(.git(.sifir)); y.adimlar.append(.cizgi(u[0]))
    for i in 1..<u.count { let o = lerp(u[i - 1], u[i], 0.5) * 0.8; y.kubik(lerp(u[i - 1], o, 0.75), lerp(u[i], o, 0.75), u[i]) }
    y.kapat()
    var l = [Katman(y, .radyal(.sifir, enUzun, [(0, zar.koyu(0.55)), (0.4, zar), (0.62, zar.acik(0.3)), (0.76, uc.acik(0.1)), (1, uc.koyu(0.2))]), cizgi: zar.koyu(0.8), kalinlik: 1.6)]
    for (i, p) in u.enumerated() {
        if i > 0 { let q = lerp(u[i - 1], p, 0.5); l.append(Katman(cizgi: Yol.cokgen([q * 0.28, q * 0.68], kapali: false), zar.koyu(0.6), 1, opaklik: 0.5)) }
        l.append(Katman(Yol.uzuv([.sifir, p * 0.5, p * 1.05], [5.5, 3.6, 0.8]), .dogrusal(.sifir, p, [(0, kemik), (1, kemik.acik(0.5))]), cizgi: kemik.koyu(0.75), kalinlik: 1))
    }
    return l
}

fileprivate func tasiK(_ k: Katman, _ d: V, _ o: Double, _ a: Double = 0) -> Katman {
    var k = k; k.yol = k.yol.tasi(d, olcek: V(o, o), don: a); k.kalinlik *= o
    func t(_ p: V) -> V { (p * o).don(a * derece) + d }
    switch k.dolgu { case .dogrusal(let x, let y, let l): k.dolgu = .dogrusal(t(x), t(y), l); case .radyal(let m, let r, let l): k.dolgu = .radyal(t(m), r * o, l); default: break }
    if let i = k.isima { k.isima = (i.0, i.1 * o) }
    return k
}
/// Bütün resmi (hareket genlikleriyle) büyütür/küçültür
fileprivate func olcekle(_ r: Resim, _ o: Double) -> Resim {
    Resim(r.ad, r.parcalar.map { p in
        Parca(p.konum * o, hareket: p.hareket.map { if case .kay(let x, let y, let h, let f) = $0 { return .kay(dx: x * o, dy: y * o, hiz: h, faz: f) }; return $0 }, isik: p.isik, p.katmanlar.map { tasiK($0, .sifir, o) })
    })
}

// MARK: - Kum Ejderi

fileprivate func ejder() -> Resim {
    let altin = Boss.ejder.renk, krem = Renk(0xF8E2AE), zar = Renk(0x12938F), uc = Renk(0xF0532D), boynuz = Renk(0x7B4A3A), kum = Renk(0xF1CC85)
    let bas: [Hareket] = [.kay(dx: 4, dy: 0, hiz: 0.23), .kay(dx: 0, dy: 3, hiz: 0.41, faz: 0.2)]
    var p: [Parca] = []
    // yerdeki yarık
    p.append(Parca([Katman(Yol.elips(V(4, 62), 124, 24), .radyal(V(4, 62), 124, [(0, Renk(0x3A1A10, 0.95)), (0.6, Renk(0x5A2E18, 0.8)), (1, Renk(0x7A4A22, 0))]))]))
    // sırttan çıkan kıvrım (sol)
    let kivrim = Boru(nk(1, [(-50, 72), (-54, 22), (-78, -12), (-106, 14), (-112, 70)]), [34, 38, 38, 32, 26])
    var kv: [Katman] = []
    for i in 0..<7 { kv.append(keskin(kivrim.diken(0.2 + Double(i) * 0.1, yan: 1, boy: [10, 17, 22, 22, 19, 15, 10][i], en: 15, egim: 5), zar, 1.3)) }
    kv += kivrim.govde(altin)
    for i in 0..<9 { kv.append(Katman(kivrim.serit(0.12 + Double(i) * 0.085, 0.05, -0.98, 0.0), krem.karis(altin, 0.25), cizgi: altin.koyu(0.55), kalinlik: 0.9)) }
    for i in 0..<8 { let q = kivrim.at(0.15 + Double(i) * 0.09); kv.append(Katman(Yol.elips(q.p + q.n * (q.k * 0.24), 3.4, 2.4), altin.koyu(0.35), opaklik: 0.6)) }
    p.append(Parca(hareket: [.kay(dx: 0, dy: 3, hiz: 0.3)], kv))
    // boyun
    let boyun = Boru(nk(1, [(80, 74), (90, 24), (77, -34), (40, -64), (8, -52), (0, -14)]), [48, 52, 52, 50, 46, 44])
    var bk: [Katman] = []
    for i in 0..<10 { bk.append(keskin(boyun.diken(0.08 + Double(i) * 0.075, yan: 1, boy: [10, 15, 19, 22, 23, 23, 22, 19, 16, 12][i], en: 18, egim: 7), zar, 1.4)) }
    bk += boyun.govde(altin)
    for i in 0..<13 { bk.append(Katman(boyun.serit(0.05 + Double(i) * 0.062, 0.042, -0.98, -0.1), krem.karis(altin, 0.18), cizgi: altin.koyu(0.55), kalinlik: 1)) }
    for i in 0..<11 { let q = boyun.at(0.07 + Double(i) * 0.07); bk.append(Katman(Yol.elips(q.p + q.n * (q.k * 0.14), 4.4, 3), altin.koyu(0.4), opaklik: 0.55)); bk.append(Katman(Yol.elips(boyun.at(0.1 + Double(i) * 0.07).p + q.n * (q.k * 0.33), 3.4, 2.3), altin.koyu(0.4), opaklik: 0.55)) }
    p.append(Parca(bk))
    // bronz boyunduruk
    let g = boyun.at(0.33), g2 = boyun.at(0.6)
    p.append(Parca([kat(boyun.serit(0.29, 0.07, -1.1, 1.1), Renk(0xB8742C), 1.6), kat(boyun.serit(0.575, 0.05, -1.1, 1.1), Renk(0xB8742C), 1.6)] + tas(g.p - g.n * 4 + V(3, -7), 5, Renk(0x25D6CC)) + tas(g2.p + V(8, -4), 3.8, Renk(0x25D6CC))))
    // kum fışkırması (arka)
    for (i, z) in [(-108.0, 62.0, -2.0, 36.0), (-50, 64, 6, 34), (86, 66, 4, 44)].enumerated() { p.append(fiskiye(V(z.0, z.1), z.2, z.3, kum, Double(i) * 0.31)) }
    // yelpaze yüzgeçler: iki kat
    for s in [-1.0, 1] {
        p.append(Parca(V(24 * s, -22), hareket: bas + [.sallan(derece: 7 * s, hiz: 0.45, faz: 0.1)], yelpaze([(-62, 52), (-42, 64), (-20, 68), (4, 64), (28, 54), (50, 42)], s, zar, uc, altin)))
        p.append(Parca(V(26 * s, 8), hareket: bas + [.sallan(derece: 9 * s, hiz: 0.45, faz: 0.3)], yelpaze([(-8, 32), (18, 40), (44, 38), (68, 28)], s, zar.acik(0.1), uc, altin)))
    }
    // boynuzlar
    for s in [-1.0, 1] {
        let b = Boru(nk(s, [(0, 6), (12, -14), (30, -30), (42, -52), (38, -74)]), [21, 18, 14, 9, 1.5])
        var l = b.govde(boynuz, parlak: 0.7)
        for i in 0..<7 { l.append(Katman(b.serit(0.12 + Double(i) * 0.105, 0.028), Renk(0xE9C48A), opaklik: 0.7)) }
        let kucuk = Boru(nk(s, [(10, 16), (26, 10), (40, -4)]), [11, 8, 1])
        p.append(Parca(V(18 * s, -34), hareket: bas, kucuk.govde(boynuz.acik(0.1), 1.4) + l))
    }
    // alt çene
    let agizR = Renk(0xFF7A1E)
    p.append(Parca(V(0, 24), hareket: bas + [.kay(dx: 0, dy: 4.5, hiz: 0.7)], [
        keskin(nk(1, [(-7, 40), (-3, 58), (0, 50), (4, 60), (7, 40)]), zar, 1.2),
        organik(es([(0, 0), (24, 2), (22, 26), (13, 44), (0, 50)]), altin.koyu(0.18)),
        Katman(Yol.egri(es([(0, 4), (18, 6), (17, 25), (9, 39), (0, 43)])), .radyal(V(0, 18), 30, [(0, Renk(0xFFF1A8)), (0.35, agizR), (0.8, Renk(0x8A1410)), (1, Renk(0x3C0710))]), isima: (agizR.saydam(0.9), 9)),
        Katman(Yol.uzuv(nk(1, [(0, 10), (1, 26), (-1, 38)]), [13, 12, 4]), .dogrusal(V(0, 10), V(0, 38), [(0, Renk(0xB02A2A)), (1, Renk(0xFF8A70))])),
        dis(V(-15, 31), V(-17, 17), 6), dis(V(15, 31), V(17, 17), 6), dis(V(-8, 41), V(-9, 29), 5), dis(V(8, 41), V(9, 29), 5)]))
    // üst kafa
    let yuz = Yol.egri(es([(0, -46), (18, -46), (34, -34), (41, -14), (34, 6), (23, 16), (19, 32), (18, 45), (10, 54), (0, 55)]), gerginlik: 0.8)
    var kf: [Katman] = []
    for s in [-1.0, 1] { for (x, y, b) in [(16.0, 44.0, 17.0), (9, 50, 12), (19, 32, 11)] { kf.append(dis(V(x * s, y), V((x + 1) * s, y + b), 6.5)) } }
    kf.append(kat(yuz, altin, 1.9, acik: 0.5, koyu: 0.5))
    for s in [-1.0, 1] {
        kf.append(Katman(Yol.egri(nk(s, [(23, 14), (38, -8), (33, 8), (22, 22), (18, 44), (13, 47), (14, 26)])), altin.koyu(0.5), opaklik: 0.55))
        for (x, y) in [(31.0, -22.0), (24, -33), (34, -8)] { kf.append(Katman(Yol.elips(V(x * s, y), 4, 3, don: 40 * s), altin.koyu(0.4), opaklik: 0.5)) }
    }
    // burun sırtı ve alın plakası
    kf.append(organik(es([(0, -8), (8, -2), (7, 18), (11, 34), (8, 44), (0, 46)]), altin.acik(0.22), 0, acik: 0.5, koyu: 0.15))
    for i in 0..<4 { kf.append(hat(nk(1, [(-7, 4 + Double(i) * 8), (0, 8 + Double(i) * 8), (7, 4 + Double(i) * 8)]), altin.koyu(0.45), 1.2, 0.7)) }
    for s in [-1.0, 1] {
        kf.append(Katman(Yol.elips(V(8.5 * s, 43), 3.6, 2.3, don: -30 * s), Renk(0x4A1810), isima: (agizR.saydam(0.6), 3)))
        kf += goz(V(20 * s, -8), s, 10.5, 6.2, Renk(0xD8FF3A))
        kf.append(keskin(nk(s, [(3, -4), (12, -13), (36, -29), (43, -26), (33, -15), (17, -8), (8, 2)]), boynuz, 1.4, acik: 0.45))
    }
    kf.append(keskin(es([(0, -56), (11, -44), (15, -32), (8, -18), (0, -8)]), Renk(0xC98A34), 1.6, acik: 0.55))
    kf.append(hat(nk(1, [(-9, -32), (-1, -47)]), Renk(0xFFF1C0), 1.3, 0.8))
    kf += tas(V(0, -29), 6.4, Renk(0x25D6CC))
    p.append(Parca(hareket: bas, kf))
    // bıyıklar
    for s in [-1.0, 1] {
        let b = Boru(nk(s, [(0, 0), (20, 14), (42, 8), (58, 18), (74, 38), (92, 34)]), [6.5, 5.5, 4.5, 3.8, 2.6, 0.8])
        p.append(Parca(V(15 * s, 38), hareket: bas + [.sallan(derece: 9 * s, hiz: 0.38, faz: s > 0 ? 0 : 0.15)], b.govde(Renk(0xF6B84E), 1.3, parlak: 0.8)))
    }
    // göz ve ağız parıltısı
    p.append(Parca(hareket: bas + [.yanip(alt: 0.35, hiz: 0.8)], isik: true, [-1.0, 1].map { s in Katman(Yol.daire(V(20 * s, -8), 17), .radyal(V(20 * s, -8), 17, [(0, Renk(0xC8FF30, 0.5)), (1, Renk(0xC8FF30, 0))])) }
        + [Katman(Yol.daire(V(0, 64), 30), .radyal(V(0, 64), 30, [(0, Renk(0xFF8A20, 0.55)), (1, Renk(0xFF5010, 0))]))]))
    // öndeki kum tepeleri
    p.append(Parca(hareket: [.kay(dx: 2, dy: 1, hiz: 0.5)], tepe(-108, 74, 26, kum) + tepe(-52, 78, 24, kum) + tepe(82, 79, 38, kum)))
    return Resim("Kum Ejderi", p)
}
/// Yumuşak kum kümesi: iri toplar, altı zemine karışır
fileprivate func tepe(_ x: Double, _ y: Double, _ g: Double, _ r: Renk) -> [Katman] {
    let top: [(Double, Double, Double)] = [(-0.86, 0.1, 0.24), (0.88, 0.08, 0.26), (-0.55, -0.1, 0.34), (0.58, -0.12, 0.36), (-0.12, -0.2, 0.42), (0.24, -0.06, 0.4)]
    var l = top.map { Katman(Yol.daire(V(x + $0.0 * g, y + $0.1 * g), $0.2 * g + 1.3), r.koyu(0.6), opaklik: 0.85) }
    l += top.map { q in let m = V(x + q.0 * g, y + q.1 * g), c = q.2 * g; return Katman(Yol.daire(m, c), .radyal(m + V(-c * 0.35, -c * 0.45), c * 1.6, [(0, r.acik(0.6)), (0.5, r), (1, r.koyu(0.35))])) }
    l.append(Katman(Yol.elips(V(x, y + g * 0.2), g * 1.22, g * 0.24), .radyal(V(x, y + g * 0.2), g * 1.2, [(0, r.koyu(0.12)), (0.7, r.koyu(0.2).saydam(0.8)), (1, r.koyu(0.3).saydam(0))])))
    return l
}
/// Kavis çizip dökülen kum huzmeleri
fileprivate func fiskiye(_ m: V, _ egim: Double, _ boy: Double, _ r: Renk, _ faz: Double) -> Parca {
    var alt: [Katman] = [], ust: [Katman] = []
    for (i, z) in [(-30.0, 0.55), (28.0, 0.6), (-17, 0.9), (16, 0.95), (2, 1.15)].enumerated() {
        let x = z.0 + egim * 0.5, b = boy * z.1, n = [V(z.0 * 0.12, 8), V(x * 0.42, -b * 0.7), V(x * 0.8, -b), V(x * 1.25, -b * 0.72)]
        alt.append(Katman(Yol.uzuv(n, [13, 12, 9, 3.5]), r.koyu(0.55), opaklik: 0.7))
        ust.append(Katman(Yol.uzuv(n, [10.5, 9.5, 6.5, 1.5]), .dogrusal(.sifir, V(0, -b), [(0, r.koyu(0.18)), (0.55, r), (1, r.acik(0.65))])))
        for (k, d) in [(1.5, 0.45), (1.2, 1.18), (0.95, 1.3)].enumerated() { ust.append(Katman(Yol.daire(V(x * d.0 + Double(k), -b * d.1), 2.5 - Double((k + i) % 3) * 0.6), r.acik(0.45), cizgi: r.koyu(0.55), kalinlik: 0.8)) }
    }
    return Parca(m, hareket: [.cirpY(oran: 0.3, hiz: 0.9, faz: faz), .yanip(alt: 0.8, hiz: 1.1, faz: faz)], alt + ust)
}

// MARK: - Kızıl Kanat

fileprivate func kanat() -> Resim {
    let kizil = Boss.kanat.renk, bordo = Renk(0x7E1C2C), turuncu = Renk(0xF58A32), bronz = Renk(0xC88A38), gece = Renk(0x35101F), sari = Renk(0xFFD24A)
    let bas: [Hareket] = [.kay(dx: 0, dy: 3, hiz: 0.55, faz: 0.25)]
    var p: [Parca] = []
    // kuyruk yelpazesi
    var kl: [Katman] = []
    for (a, b) in [(-128.0, 50.0), (-52, 50), (-114, 60), (-66, 60), (-90, 68)] { kl += tuy(.sifir, a, b, 21, kizil, a == -90 ? sari : gece, kenar: 1.4) }
    for (a, b) in [(-112.0, 32.0), (-68, 32), (-90, 36)] { kl += tuy(.sifir, a, b, 15, turuncu, sari) }
    p.append(Parca(V(0, -28), hareket: [.sallan(derece: 5, hiz: 0.4)], kl))
    // kanatlar: aynı menteşe + aynı çırpma, katlar kopmaz
    for s in [-1.0, 1] {
        let m = V(14 * s, -4), kalk: ([Katman]) -> [Katman] = { $0.map { tasiK($0, .sifir, 1, -10 * s) } }, cirp: Hareket = .cirpX(oran: 0.13, hiz: 0.55), ac: (Double) -> Double = { s > 0 ? $0 : 180 - $0 }
        var birincil: [Katman] = []
        for i in 0..<9 { let t = Double(i) / 8
            birincil += tuy(lerp(V(72 * s, 2), V(54 * s, 4), t), ac(karis(-6, -84, t)), karis(50, 72, sin(t * 2.6)), 17, bordo.karis(kizil, t * 0.6), i % 2 == 0 ? gece : gece.karis(kizil, 0.2), kenar: 1.4) }
        p.append(Parca(m, hareket: [cirp, .sallan(derece: 4 * s, hiz: 0.55, faz: 0.8)], kalk(birincil)))
        var ikincil: [Katman] = []
        for i in 0..<6 { let t = Double(i) / 5; ikincil += tuy(lerp(V(54 * s, 4), V(4 * s, 2), t), ac(karis(-80, -100, t)), karis(62, 46, t), 17, kizil, gece, kenar: 1.4) }
        p.append(Parca(m, hareket: [cirp, .sallan(derece: 2.5 * s, hiz: 0.55, faz: 0.9)], kalk(ikincil)))
        var ortu: [Katman] = []
        for i in 0..<10 { let t = Double(i) / 9; ortu += tuy(lerp(V(76 * s, 4), V(4 * s, 4), t), ac(karis(-18, -98, min(1, t * 1.6))), 33, 14, turuncu.karis(kizil, 0.25), sari, kenar: 1.2) }
        for i in 0..<9 { let t = Double(i) / 8; ortu += tuy(lerp(V(74 * s, 7), V(4 * s, 7), t), ac(karis(-24, -98, min(1, t * 1.6))), 18, 12, kizil.acik(0.08), turuncu, kenar: 1.1) }
        p.append(Parca(m, hareket: [cirp], kalk(ortu)))
        // zırhlı hücum kenarı + pençe
        let k = Boru(nk(s, [(-4, 4), (22, 11), (50, 13), (72, 8), (86, -4)]), [17, 16, 15, 12, 4])
        var z = k.govde(bronz, 1.7, parlak: 0.8)
        for i in 0..<5 { z.append(Katman(k.serit(0.14 + Double(i) * 0.155, 0.03, sis: 0.1), Renk(0x4A2412), opaklik: 0.85)) }
        z.insert(organik(nk(s, [(54, 12), (62, 24), (60, 38), (68, 26), (68, 10)]), Renk(0xF5E3BE), 1.5), at: 0)
        z.insert(organik(nk(s, [(68, 8), (78, 17), (80, 29), (85, 16), (79, 4)]), Renk(0xF5E3BE), 1.4), at: 0)
        z += tas(V(37 * s, 12), 4.6, Renk(0x2FD9CF)) + tas(V(10 * s, 7), 3.6, Renk(0x2FD9CF))
        p.append(Parca(m, hareket: [cirp], kalk(z)))
    }
    // pençeler
    for s in [-1.0, 1] {
        var l = Boru(nk(s, [(0, -12), (5, 4), (4, 16)]), [15, 12, 9]).govde(Renk(0xE8A13C), 1.6)
        for (x, y, x2, y2) in [(-9.0, 26.0, -13.0, 40.0), (3, 30, 2, 46), (14, 25, 19, 38)] {
            l += Boru(nk(s, [(4, 13), (x, y)]), [8.5, 7]).govde(Renk(0xE8A13C), 1.4)
            l.append(dis(V(x * s, y - 2), V(x2 * s, y2), 8, Renk(0x4A3A48)))
        }
        p.append(Parca(V(36 * s, 15), hareket: [.sallan(derece: 9 * s, hiz: 0.55, faz: 0.4)], l))
    }
    // gövde
    var gv: [Katman] = [organik(es([(0, -46), (14, -38), (23, -14), (24, 10), (17, 32), (0, 42)]), kizil, 1.8)]
    for sira in 0..<6 { let y = -42 + Double(sira) * 11, n = [2, 3, 4, 4, 4, 3][sira]
        for i in 0..<n { let x = (Double(i) - Double(n - 1) / 2) * 10; gv += tuy(V(x, y + 9), -90 + x * 1.4, 16, 12, bordo.karis(kizil, Double(sira) * 0.17), kizil.acik(0.1), kenar: 1) } }
    // göğüs zırhı: kanatlı güneş
    gv.append(keskin(es([(0, 2), (13, -3), (25, 3), (21, 16), (9, 25), (0, 31)]), bronz, 1.6, acik: 0.55))
    gv += tas(V(0, 12), 6, Renk(0x2FD9CF))
    p.append(Parca(hareket: [.nefes(oran: 0.025, hiz: 0.55)], gv))
    // sorguç
    var sg: [Katman] = []
    for (a, b) in [(-142.0, 34.0), (-38, 34), (-122, 42), (-58, 42), (-104, 46), (-76, 46), (-90, 50)] { sg += tuy(.sifir, a, b, 11, turuncu, a == -90 ? sari : bordo, kenar: 1.2) }
    p.append(Parca(V(0, 40), hareket: bas + [.nefes(oran: 0.06, hiz: 0.55)], sg))
    // alt gaga
    p.append(Parca(V(0, 60), hareket: bas + [.kay(dx: 0, dy: 3.5, hiz: 0.8)], [
        organik(es([(0, -4), (13, -4), (10, 12), (0, 25)]), bronz.koyu(0.3)),
        Katman(Yol.egri(es([(0, -4), (9, -3), (7, 10), (0, 19)])), .radyal(V(0, 4), 18, [(0, Renk(0xFFE08A)), (0.4, Renk(0xFF6A2A)), (1, Renk(0x5A0A14))]), isima: (Renk(0xFF6A2A, 0.8), 6))]))
    // baş
    var b: [Katman] = [organik(es([(0, 22), (15, 24), (26, 36), (26, 50), (17, 62), (0, 66)]), kizil, 1.8, acik: 0.45)]
    for s in [-1.0, 1] { for i in 0..<3 { b += tuy(V((19 + Double(i) * 1.5) * s, 50 - Double(i) * 6), s > 0 ? -18 - Double(i) * 16 : 198 + Double(i) * 16, 19, 10, turuncu, sari, kenar: 1.1) }
        b += goz(V(14 * s, 47), s, 9, 5.4, sari) }
    // zırhlı gaga: kancalı üst
    b.append(organik(es([(0, 46), (9, 50), (15, 58), (13, 70), (7, 80), (0, 95)]), bronz, 1.8, acik: 0.6))
    b.append(Katman(Yol.egri(nk(1, [(-9, 56), (-4, 52), (-3, 70), (-1, 86), (-7, 74)])), Renk(0xFFF0C4), opaklik: 0.6))
    for s in [-1.0, 1] { b.append(Katman(Yol.elips(V(6.5 * s, 62), 2.6, 1.6, don: 50 * s), Renk(0x3A1810))); b.append(hat(nk(s, [(14, 60), (9, 70), (4, 78)]), Renk(0x4A2412), 1.2, 0.7)) }
    for s in [-1.0, 1] { b.append(keskin(nk(s, [(1, 50), (8, 43), (25, 33), (34, 26), (30, 38), (16, 45), (6, 54)]), bronz, 1.5, acik: 0.55)) }
    b.append(keskin(es([(0, 18), (8, 28), (10, 38), (6, 48), (0, 58)]), bronz.acik(0.1), 1.6, acik: 0.6))
    b += tas(V(0, 38), 4.6, Renk(0x2FD9CF))
    p.append(Parca(hareket: bas, b))
    p.append(Parca(hareket: bas + [.yanip(alt: 0.3, hiz: 0.9)], isik: true, [-1.0, 1].map { s in Katman(Yol.daire(V(14 * s, 47), 15), .radyal(V(14 * s, 47), 15, [(0, Renk(0xFFC030, 0.6)), (1, Renk(0xFF9010, 0))])) }))
    return Resim("Kızıl Kanat", p)
}

// MARK: - Üç Başlı Kobra

/// Birim kafa: merkez (0,0), yaklaşık 84 geniş başlık. Döner: başlık, alt çene, yüz, parıltı
fileprivate func kobraKafa(_ r: Renk, _ gz: Renk, tac: Int) -> (hud: [Katman], cene: [Katman], yuz: [Katman], isik: [Katman]) {
    let krem = Renk(0xF4E3A6), altin = Renk(0xE2AE3E), koyu = r.koyu(0.55)
    let dis0 = es([(0, -38), (17, -40), (34, -31), (44, -10), (41, 13), (29, 33), (17, 50), (0, 54)])
    var h: [Katman] = [organik(dis0, r, 1.9, acik: 0.45, koyu: 0.5)]
    h.append(Katman(Yol.egri(es([(0, -31), (15, -33), (29, -25), (37, -9), (34, 11), (23, 30), (13, 46), (0, 50)])), .radyal(V(0, 4), 46, [(0, koyu.koyu(0.3)), (0.6, r.koyu(0.4)), (1, r.koyu(0.15))])))
    for s in [-1.0, 1] {
        for i in 0..<5 { let a = (-58 + Double(i) * 26) * derece; h.append(Katman(Yol.uzuv([V(cos(a) * 17 * s, sin(a) * 17), V(cos(a) * 38 * s, sin(a) * 34)], [1.5, 3.4]), r.acik(0.2), opaklik: 0.5)) }
        // başlıktaki sahte göz
        h.append(Katman(Yol.elips(V(29.5 * s, -3), 7.6, 10.5, don: 14 * s), altin, cizgi: r.koyu(0.75), kalinlik: 1.2))
        h.append(Katman(Yol.elips(V(29.5 * s, -2), 4.8, 7, don: 14 * s), Renk(0x7A1626)))
        h.append(Katman(Yol.elips(V(29.5 * s, -1), 2, 4.4, don: 14 * s), Renk(0x1A0510)))
        h.append(Katman(Yol.daire(V(27.5 * s, -6), 1.5), krem))
    }
    for i in 0..<5 { let y = 18 + Double(i) * 7, w = 15 - Double(i) * 1.1
        h.append(kat(Yol.egri([V(-w, y), V(0, y + 3), V(w, y), V(w - 0.6, y + 6), V(0, y + 9), V(-w + 0.6, y + 6)], gerginlik: 0.6), krem, 1, acik: 0.3, koyu: 0.3)) }
    // alt çene
    var c: [Katman] = [organik(es([(0, 4), (15, 4), (13, 22), (7, 33), (0, 35)]), r.koyu(0.15), 1.6),
                       Katman(Yol.egri(es([(0, 5), (11, 6), (9.5, 21), (5, 28), (0, 29)])), .dogrusal(V(0, 5), V(0, 29), [(0, Renk(0x3A0514)), (0.6, Renk(0xA51F3A)), (1, Renk(0xF07A80))]))]
    for s in [-1.0, 1] { c.append(Katman(Yol.uzuv(nk(1, [(0, 14), (1, 28), (0, 36), (5 * s, 44)]), [4, 3.4, 2.6, 0.8]), Renk(0xFF4A5E), cizgi: Renk(0x5A0A1C), kalinlik: 0.8)) }
    // yüz
    var y: [Katman] = []
    for s in [-1.0, 1] { y.append(dis(V(8.5 * s, 11), V(9.5 * s, 31), 6.4)) ; y.append(Katman(Yol.daire(V(9.5 * s, 33), 1.9), Renk(0xC8FF4A), isima: (Renk(0xA6FF30, 0.9), 4))) }
    y.append(organik(es([(0, -32), (14, -31), (24, -20), (26, -6), (19, 6), (14, 15), (0, 19)]), r.acik(0.12), 1.9, acik: 0.5, koyu: 0.45))
    y.append(Katman(Yol.egri(es([(0, -27), (8, -24), (7, -8), (8, 6), (0, 12)])), r.acik(0.5), opaklik: 0.45))
    for s in [-1.0, 1] {
        y.append(Katman(Yol.elips(V(5.5 * s, 9), 1.9, 1.2, don: 40 * s), Renk(0x1A0510)))
        y.append(hat(nk(s, [(22, 4), (13, 12), (3, 15)]), r.koyu(0.7), 1.2, 0.7))
        y += goz(V(13.5 * s, -7), s, 8.2, 5, gz)
        y.append(keskin(nk(s, [(2, -5), (10, -12), (27, -22), (24, -13), (12, -6), (4, 1)]), r.koyu(0.3), 1.2, acik: 0.35))
    }
    if tac == 2 { // altın taç ve güneş
        y.append(keskin(es([(0, -40), (5, -31), (12, -42), (15, -30), (24, -36), (23, -20), (12, -24), (0, -21)]), altin, 1.6, acik: 0.65))
        y += tas(V(0, -28), 4.6, Renk(0xFF4A3A))
        for s in [-1.0, 1] { y += tas(V(13.5 * s, -28), 2.2, Renk(0x2FD9CF)) }
    } else {
        y.append(keskin(es([(0, -36), (6, -29), (8, -20), (0, -11)]), altin, 1.4, acik: 0.6)); y += tas(V(0, -23), 3.2, tac == 0 ? Renk(0xFF4A3A) : Renk(0x9B6BFF))
    }
    let isik = [-1.0, 1].map { s in Katman(Yol.daire(V(13.5 * s, -7), 13), .radyal(V(13.5 * s, -7), 13, [(0, gz.saydam(0.55)), (1, gz.saydam(0))])) }
    return (h, c, y, isik)
}
fileprivate func uckobra() -> Resim {
    let yesil = Boss.uckobra.renk, krem = Renk(0xF4E3A6), altin = Renk(0xE2AE3E)
    var p: [Parca] = []
    func desen(_ b: Boru, _ n: Int, _ r: Renk, bas: Double = 0) -> [Katman] {
        var l = b.govde(r, 1.9, uc: 0.12)
        for i in 0..<n { let t = karis(bas, 1 - bas, (Double(i) + 0.5) / Double(n)), q = b.at(t), d = V(-q.n.y, q.n.x), w = q.k
            func baklava(_ o: Double) -> Yol { Yol.cokgen([q.p + d * (-9 * o) + q.n * (w * 0.04), q.p + q.n * (-w * 0.24 * o), q.p + d * (9 * o), q.p + q.n * (w * 0.3 * o)]) }
            l.append(Katman(baklava(1), r.koyu(0.62), cizgi: r.koyu(0.7), kalinlik: 1)); l.append(Katman(baklava(0.6), altin)); l.append(Katman(baklava(0.26), Renk(0x7A1626))) }
        return l
    }
    p.append(Parca([Katman(Yol.elips(V(0, 72), 122, 26), .radyal(V(0, 72), 122, [(0, Renk(0x0C1A1A, 0.8)), (0.7, Renk(0x0C1A1A, 0.5)), (1, Renk(0x0C1A1A, 0))]))]))
    // kuyruk
    let kuyruk = Boru(nk(1, [(0, 0), (22, 12), (38, 2), (36, -18), (44, -32)]), [22, 17, 13, 9, 2])
    var kr = kuyruk.govde(yesil.koyu(0.1), 1.7)
    for t in [0.3, 0.5, 0.68] { kr.append(kat(kuyruk.serit(t, 0.07, -1.1, 1.1), altin, 1.1)) }
    p.append(Parca(V(82, 64), hareket: [.sallan(derece: 9, hiz: 0.5)], kr))
    // arka sarmallar
    p.append(Parca(desen(Boru(nk(1, [(-95, 58), (-64, 36), (0, 27), (64, 36), (95, 58)]), [24, 30, 31, 30, 24]), 8, yesil.koyu(0.3))))
    p.append(Parca(hareket: [.kay(dx: 0, dy: 1.2, hiz: 0.3)], desen(Boru(nk(1, [(-69, 38), (-40, 21), (0, 15), (40, 21), (69, 38)]), [22, 28, 29, 28, 22]), 6, yesil.koyu(0.18))))
    // üç kafa: yanlar arkada, orta önde
    let kafalar: [(kok: V, bas: V, o: Double, a: Double, r: Renk, g: Renk, faz: Double, tac: Int)] = [
        (V(-34, 44), V(-84, -28), 0.82, 9, Renk(0x1F8FA0), Renk(0xFFB52E), 0.0, 0), (V(34, 44), V(84, -28), 0.82, -9, Renk(0x86A83A), Renk(0xFF6BD0), 0.36, 1), (V(0, 48), V(0, -54), 1.02, 0, yesil, Renk(0xFFE23A), 0.68, 2)]
    for k in kafalar {
        let d = k.bas - k.kok, har: [Hareket] = [.sallan(derece: k.tac == 2 ? 5 : 6.5, hiz: 0.27, faz: k.faz), .kay(dx: 0, dy: 2.5, hiz: 0.43, faz: k.faz)]
        let yn = V(sin(k.a * derece), -cos(k.a * derece)) * -1
        let boyun = Boru([V(0, 8), V(d.x * 0.18, d.y * 0.2), V(d.x * 0.82, d.y * 0.3), d + yn * (34 * k.o)], [34, 32, 30, 32].map { $0 * (0.6 + 0.4 * k.o) })
        var b = boyun.govde(k.r, 1.8)
        for i in 0..<10 { b.append(Katman(boyun.serit(0.02 + Double(i) * 0.095, 0.075, -0.5, 0.5, sis: -0.12), krem.karis(k.r, 0.12), cizgi: k.r.koyu(0.55), kalinlik: 0.9)) }
        let f = kobraKafa(k.r, k.g, tac: k.tac)
        func yer(_ l: [Katman]) -> [Katman] { l.map { tasiK($0, d, k.o, k.a) } }
        p.append(Parca(k.kok, hareket: har, b + yer(f.hud)))
        p.append(Parca(k.kok, hareket: har + [.kay(dx: 0, dy: 3, hiz: 0.75, faz: k.faz)], yer(f.cene)))
        p.append(Parca(k.kok, hareket: har, yer(f.yuz)))
        p.append(Parca(k.kok, hareket: har + [.yanip(alt: 0.3, hiz: 0.8, faz: k.faz)], isik: true, yer(f.isik)))
    }
    // ön sarmallar
    p.append(Parca(hareket: [.kay(dx: 0, dy: 1.2, hiz: 0.3)], desen(Boru(nk(1, [(-75, 32), (-66, 43), (-40, 56), (0, 61), (40, 56), (66, 43), (75, 32)]), [15, 25, 30, 31, 30, 25, 15]), 7, yesil.acik(0.05), bas: 0.13)))
    p.append(Parca(desen(Boru(nk(1, [(-103, 50), (-92, 62), (-58, 76), (0, 81), (58, 76), (92, 62), (103, 50)]), [16, 26, 31, 32, 31, 26, 16]), 9, yesil, bas: 0.1)))
    return Resim("Üç Başlı Kobra", p)
}

// MARK: - Kemik Mamut

/// Alev dili: taban ortası (0,0), yukarı
fileprivate func alev(_ m: V, _ en: Double, _ boy: Double, _ c: Renk, _ e: Double = 0) -> [Katman] {
    func y(_ o: Double) -> Yol { Yol.egri([V(0, en * 0.42), V(-en * 0.5, 0), V(-en * 0.34, -boy * 0.42), V(e - en * 0.05, -boy), V(en * 0.2, -boy * 0.52), V(en * 0.5, -boy * 0.12)].map { m + $0 * o }, gerginlik: 0.9) }
    return [Katman(y(1), .dogrusal(m, m + V(0, -boy), [(0, c), (0.6, c.koyu(0.1).saydam(0.85)), (1, c.saydam(0.1))]), isima: (c.saydam(0.7), 7)), Katman(y(0.62), c.acik(0.55)), Katman(y(0.32), Renk.beyaz)]
}
/// Yırtık kürk: eğri boyunca sarkan tutamlar
fileprivate func kurk(_ ust: [V], _ alt: [V], _ n: Int, _ boy: Double, _ r: Renk) -> [Katman] {
    let a = Boru(alt, [1]); var d: [V] = ust
    for i in stride(from: n * 2, through: 0, by: -1) { let q = a.at(Double(i) / Double(n * 2)); d.append(i % 2 == 0 ? q.p + V(0, -boy * 0.2) : q.p + V((q.p.x > 0 ? 1 : -1) * boy * 0.22, boy * (i % 4 == 1 ? 1 : 0.7))) }
    var l = [Katman(Yol.egri(d, gerginlik: 0.45), .dogrusal(ust[0], alt[alt.count / 2] + V(0, boy), [(0, r.acik(0.28)), (0.5, r), (1, r.koyu(0.4))]), cizgi: r.koyu(0.75), kalinlik: 1.6)]
    for i in 0..<n { let q = a.at((Double(i) + 0.5) / Double(n)); l.append(hat([q.p + V(0, -boy * 1.1), q.p + V(1, -boy * 0.5), q.p + V(0, boy * 0.2)], i % 2 == 0 ? r.acik(0.35) : r.koyu(0.5), 1.6, 0.55)) }
    return l
}
fileprivate func mamut() -> Resim {
    let kemik = Boss.mamut.renk, mavi = Renk(0x38B6FF), post = Renk(0x6A3D2C), bronz = Renk(0xB8742C), bosluk = Renk(0x1C1226)
    let bas: [Hareket] = [.kay(dx: 0, dy: 2.5, hiz: 0.35), .kay(dx: 2.5, dy: 0, hiz: 0.17)]
    var p: [Parca] = []
    // göğüs boşluğu
    p.append(Parca([Katman(Yol.egri(es([(0, -84), (46, -74), (82, -38), (84, 4), (56, 38), (0, 44)])), .radyal(V(0, -14), 90, [(0, Renk(0x1D4A86)), (0.5, bosluk.karis(mavi, 0.12)), (1, bosluk)]), cizgi: bosluk.koyu(0.4), kalinlik: 1.5)]))
    // içeride yanan ruh
    for (i, z) in [(-58.0, 22.0, 24.0, 52.0), (58, 22, 24, 52), (-38, 6, 20, 46), (38, 6, 20, 46)].enumerated() { p.append(Parca(V(z.0, z.1), hareket: [.cirpY(oran: 0.32, hiz: 1.1, faz: Double(i) * 0.27), .sallan(derece: 6, hiz: 0.7, faz: Double(i) * 0.4)], isik: true, alev(.sifir, z.2, z.3, mavi, i % 2 == 0 ? -5 : 5))) }
    // bacaklar
    for s in [-1.0, 1] {
        let ust = Boru(nk(s, [(0, -8), (6, 14), (5, 34)]), [25, 16, 22]), alt = Boru(nk(s, [(5, 34), (7, 50), (6, 66)]), [21, 15, 25])
        var l = alt.govde(kemik.koyu(0.1), 1.8) + ust.govde(kemik, 1.8)
        l.append(kat(Yol.kutu(V(6 * s, 49), 21, 8, kose: 3), bronz, 1.4)); l += tas(V(6 * s, 49), 3, mavi)
        l.append(organik(nk(s, [(-9, 64), (6, 58), (21, 64), (24, 76), (6, 80), (-12, 76)]), kemik, 1.8))
        for x in [-6.0, 6, 18] { l.append(organik([V(x * s - 6, 73), V(x * s, 67), V(x * s + 6, 73), V(x * s, 81)], Renk(0x8A7A68), 1.2)) }
        p.append(Parca(V(74 * s, 12), hareket: [.sallan(derece: 5 * s, hiz: 0.35, faz: s > 0 ? 0 : 0.5), .kay(dx: 0, dy: 1.5, hiz: 0.35, faz: s > 0 ? 0 : 0.5)], l))
    }
    // kaburgalar
    for s in [-1.0, 1] {
        var l: [Katman] = []
        for i in stride(from: 3, through: 0, by: -1) { let d = Double(i)
            l += Boru(nk(s, [(14, -78 + d * 14), (58 - d * 2, -74 + d * 17), (92 - d * 5, -40 + d * 18), (86 - d * 8, -4 + d * 15), (60 - d * 6, 18 + d * 10)]), [11, 12, 12, 10, 3]).govde(kemik.koyu(0.06 * d), 1.7) }
        p.append(Parca(V(0, 0), hareket: [.cirpX(oran: 0.04, hiz: 0.35)], l))
    }
    // sırt postu ve omurga dikenleri
    var sirt: [Katman] = []
    for (x, y, b, e) in [(-58.0, -70.0, 18.0, -9.0), (58, -70, 18, 9), (-32, -82, 20, -5), (32, -82, 20, 5), (0, -84, 16, 0)] { sirt.append(kat(Yol.egri([V(x - 7, y + 8), V(x + e * 0.4 - 4, y - b * 0.4), V(x + e, y - b), V(x + e * 0.4 + 4, y - b * 0.4), V(x + 7, y + 8)], gerginlik: 0.6), kemik, 1.5)) }
    sirt += kurk(es([(0, -88), (34, -86), (66, -72), (90, -46)]).sorted { $0.x < $1.x }, nk(1, [(-92, -40), (-64, -54), (-30, -58), (0, -58), (30, -58), (64, -54), (92, -40)]), 15, 17, post)
    p.append(Parca(hareket: [.kay(dx: 0, dy: 1.2, hiz: 0.35)], sirt))
    // yırtık kulaklar
    for s in [-1.0, 1] {
        p.append(Parca(V(38 * s, -44), hareket: bas + [.sallan(derece: 8 * s, hiz: 0.4)], [
            organik(nk(s, [(-6, -8), (14, -18), (33, -12), (40, 6), (33, 14), (35, 28), (24, 24), (18, 36), (8, 24), (-4, 18)]), post.acik(0.08), 1.7, acik: 0.35),
            Katman(Yol.egri(nk(s, [(2, -4), (14, -10), (27, -6), (31, 6), (24, 14), (16, 22), (6, 14)])), Renk(0x9C5A48), opaklik: 0.8), Katman(Yol.elips(V(22 * s, 3), 3.5, 5, don: 20), bosluk)]))
    }
    // alt çene
    var cn: [Katman] = [organik(es([(0, -4), (22, -10), (24, 8), (14, 26), (0, 31)]), kemik.koyu(0.2), 1.7), Katman(Yol.egri(es([(0, -4), (16, -6), (15, 8), (8, 18), (0, 21)])), .radyal(V(0, 4), 22, [(0, mavi.acik(0.5)), (0.5, mavi), (1, bosluk)]))]
    for s in [-1.0, 1] { for (x, y) in [(17.0, 6.0), (12, 16), (4.5, 21)] { cn.append(dis(V(x * s, y), V(x * s * 0.92, y - 10), 6)) } }
    p.append(Parca(V(0, 34), hareket: bas + [.kay(dx: 0, dy: 4, hiz: 0.6)], cn))
    // dev dişler
    for s in [-1.0, 1] {
        let d = Boru(nk(s, [(0, -6), (10, 26), (40, 52), (76, 44), (94, 14), (84, -16)]), [21, 22, 20, 16, 10, 1.5])
        var l = d.govde(Renk(0xFFF1CF), 2, parlak: 0.95)
        for t in [0.15, 0.4] { l.append(kat(d.serit(t, 0.075, -1.12, 1.12, sis: 0.14), bronz, 1.5, acik: 0.55)) }
        l += tas(d.at(0.19).p, 3.8, mavi) + tas(d.at(0.437).p, 3.2, mavi)
        l.append(hat([d.at(0.6).p, d.at(0.64).p + V(3, 4), d.at(0.7).p + V(-2, 1)], post.koyu(0.2), 1.2, 0.7))
        p.append(Parca(V(24 * s, 26), hareket: bas + [.sallan(derece: 2.5 * s, hiz: 0.6)], l))
    }
    // kafatası
    var k: [Katman] = [organik(es([(0, -82), (15, -84), (33, -76), (43, -56), (40, -38), (49, -24), (45, -8), (33, 2), (34, 22), (25, 34), (12, 28), (0, 32)]), kemik, 2, acik: 0.6, koyu: 0.5)]
    k.append(Katman(Yol.egri(nk(1, [(-32, -66), (-16, -76), (-4, -72), (-12, -60), (-28, -50)])), Renk.beyaz, opaklik: 0.5))
    k.append(Katman(Yol.egri(es([(0, -36), (11, -38), (15, -30), (9, -22), (0, -20)])), .radyal(V(0, -28), 15, [(0, mavi.koyu(0.3)), (1, bosluk)]), cizgi: kemik.koyu(0.6), kalinlik: 1.5))
    for s in [-1.0, 1] {
        k.append(Katman(Yol.egri(nk(s, [(13, -22), (28, -30), (42, -20), (38, -4), (24, 0), (13, -8)])), .radyal(V(27 * s, -12), 17, [(0, Renk(0x123A6E)), (1, bosluk)]), cizgi: kemik.koyu(0.65), kalinlik: 1.6))
        k.append(keskin(nk(s, [(6, -17), (14, -27), (34, -39), (52, -34), (44, -24), (26, -21), (13, -12)]), kemik.acik(0.1), 1.6, acik: 0.6, koyu: 0.35))
        k.append(hat(nk(s, [(22, -72), (18, -62), (25, -56), (20, -46)]), kemik.koyu(0.65), 1.5, 0.8)); k.append(hat(nk(s, [(30, 6), (24, 12), (28, 20)]), kemik.koyu(0.6), 1.2, 0.7))
        k.append(Katman(Yol.elips(V(24 * s, 27), 11, 8, don: 20 * s), kemik.koyu(0.35), cizgi: kemik.koyu(0.75), kalinlik: 1.4))
    }
    k.append(keskin(es([(0, -72), (10, -62), (12, -50), (0, -40)]), bronz, 1.6, acik: 0.6)); k += tas(V(0, -56), 5.6, mavi)
    p.append(Parca(hareket: bas, k))
    // göz alevleri
    for s in [-1.0, 1] { p.append(Parca(V(26 * s, -9), hareket: bas + [.cirpY(oran: 0.3, hiz: 1.7, faz: s > 0 ? 0 : 0.4), .sallan(derece: 7, hiz: 1.1)], isik: true, alev(.sifir, 15, 34, mavi, 7 * s))) }
    // kemik hortum: içinde ruh alevi
    let ht = Boru(nk(1, [(0, -26), (0, 0), (5, 20), (-3, 40), (-13, 54)]), [21, 18, 15, 12, 9])
    var hk: [Katman] = [Katman(ht.yol(oran: 0.5), mavi.acik(0.3), isima: (mavi, 8))]
    for i in stride(from: 7, through: 0, by: -1) { hk.append(kat(ht.serit(0.03 + Double(i) * 0.12, 0.085, -1, 1, sis: 0.2), kemik, 1.5, acik: 0.6)) }
    p.append(Parca(V(0, 16), hareket: bas + [.sallan(derece: 10, hiz: 0.3)], hk))
    return Resim("Kemik Mamut", p)
}

// MARK: - Unutulan Firavun

fileprivate func firavun() -> Resim {
    let altin = Boss.firavun.renk, lacivert = Renk(0x1E3A8C), firuze = Renk(0x24D6D0), kizil = Renk(0xC93B2E), bez = Renk(0xDCCB9E), kor = Renk(0x7A4A18)
    let bas: [Hareket] = [.kay(dx: 0, dy: 2, hiz: 0.4), .kay(dx: 1.5, dy: 0, hiz: 0.21)]
    /// İki kenar arasında dönüşümlü renk şeritleri
    func seritler(_ a: [V], _ b: [V], _ n: Int, _ r1: Renk, _ r2: Renk) -> [Katman] {
        let x = Boru(a, [1]), y = Boru(b, [1])
        return (0..<n).map { i in let t = Double(i) / Double(n), u = Double(i + 1) / Double(n), r = i % 2 == 0 ? r1 : r2, m = y.at((t + u) / 2).p
            return Katman(Yol.cokgen([x.at(t).p, y.at(t).p, m, y.at(u).p, x.at(u).p]), .dogrusal(x.at(t).p, m, [(0, r.acik(0.18)), (0.55, r), (1, r.koyu(0.4))]), cizgi: Renk(0x3A1C08), kalinlik: 0.8) }
    }
    var p: [Parca] = []
    // süzülme alevi
    p.append(Parca(V(0, 78), hareket: [.nefes(oran: 0.1, hiz: 0.9), .yanip(alt: 0.6, hiz: 0.7)], isik: true, [Katman(Yol.elips(.sifir, 70, 20), .radyal(.sifir, 70, [(0, firuze.saydam(0.85)), (0.5, firuze.saydam(0.3)), (1, firuze.saydam(0))]))]))
    // yörüngedeki tabletler: arka yarıda gövdenin ardında, ön yarıda önünde (saydamlıkla yer değiştirir)
    func tablet(_ f: Double, on: Bool) -> Parca {
        var l: [Katman] = [kat(Yol.cokgen(es([(0, -23), (9, -20), (14, -11), (14, 19), (0, 21)])), Renk(0x9A6A3A), 1.8, acik: 0.45), Katman(Yol.cokgen(es([(0, -18), (7, -16), (10.5, -9), (10.5, 15), (0, 16)])), Renk(0x2A1A2E), cizgi: altin, kalinlik: 1)]
        l.append(Katman(Yol.egri([V(-7, -7), V(0, -11), V(7, -7), V(0, -4)]), nil, cizgi: firuze, kalinlik: 1.5, isima: (firuze, 5))); l.append(Katman(Yol.daire(V(0, -7.4), 1.9), firuze.acik(0.6)))
        for y in [1.0, 6, 11] { l.append(Katman(cizgi: Yol.cokgen([V(-7, y), V(-2, y), V(-0.5, y - 2), V(2, y + 1), V(7, y)], kapali: false), firuze, 1.4, isima: (firuze.saydam(0.8), 3))) }
        return Parca(V(0, 26), hareket: [.kay(dx: 112, dy: 0, hiz: 0.16, faz: f), .kay(dx: 0, dy: 20, hiz: 0.16, faz: f + 0.25), .sallan(derece: 8, hiz: 0.5, faz: f), .yanip(alt: 0, hiz: 0.16, faz: f + (on ? 0.25 : 0.75))], l)
    }
    p.append(tablet(0.1, on: false)); p.append(tablet(0.6, on: false))
    // kanatlı güneş: iki yanda tüy kanatlar
    for s in [-1.0, 1] {
        var l: [Katman] = []
        for i in 0..<8 { let t = Double(i) / 7, a = karis(-24, 58, t); l += tuy(V((22 - t * 14) * s, t * 12), s > 0 ? a : 180 - a, karis(96, 46, t), 17, i % 2 == 0 ? lacivert.acik(0.12) : Renk(0x1C8F96), i % 2 == 0 ? firuze : altin, kenar: 1.3) }
        for i in 0..<6 { let t = Double(i) / 5, a = karis(-24, 54, t); l += tuy(V((14 - t * 8) * s, t * 8), s > 0 ? a : 180 - a, karis(58, 32, t), 14, kizil, altin, kenar: 1.2) }
        l += Boru(nk(s, [(-2, 0), (30, -13), (64, -27), (84, -33)]), [14, 13, 9, 3]).govde(altin, 1.7, parlak: 0.8)
        p.append(Parca(V(22 * s, -46), hareket: [.sallan(derece: 5 * s, hiz: 0.4), .cirpX(oran: 0.06, hiz: 0.4)], l))
    }
    // taht arkalığı
    var th: [Katman] = [keskin(es([(0, -94), (22, -90), (38, -76), (46, -30), (52, 34), (0, 40)]), kor.acik(0.15), 2, acik: 0.45), keskin(es([(0, -88), (19, -84), (32, -72), (40, -28), (45, 30), (0, 34)]), lacivert.koyu(0.35), 1.2)]
    for s in [-1.0, 1] { for i in 0..<6 { let y = -64 + Double(i) * 16, x = 32.5 + Double(i) * 2.1; th.append(kat(Yol.kutu(V(x * s, y), 7, 10, kose: 1.5, don: -7 * s), i % 2 == 0 ? altin : firuze, 1)) } }
    p.append(Parca(th))
    p.append(Parca(V(0, -84), hareket: [.nefes(oran: 0.05, hiz: 0.6)], [Katman(Yol.yildiz(.sifir, 18, 12.5, 12), altin, cizgi: altin.koyu(0.7), kalinlik: 1.2)] + tas(.sifir, 9.5, Renk(0xFF5A2A))))
    // lahit
    var lh: [Katman] = [keskin(es([(0, 22), (50, 20), (62, 32), (56, 58), (42, 82), (20, 94), (0, 96)]), altin, 2, acik: 0.5, koyu: 0.5)]
    lh.append(keskin(es([(0, 40), (47, 38), (45, 54), (0, 58)]), lacivert, 1.2)); lh.append(keskin(es([(0, 62), (42, 59), (34, 76), (18, 85), (0, 87)]), lacivert.koyu(0.2), 1.2))
    for s in [-1.0, 1] {
        for i in 0..<3 { let x = 20 + Double(i) * 10; lh.append(kat(Yol.cokgen([V(x * s - 3.4, 43), V(x * s + 3.4, 43), V(x * s + 3.4, 53), V(x * s - 3.4, 54)]), [firuze, altin, kizil][i], 0.8)) }
        for i in 0..<4 { let t = Double(i) / 3; lh += tuy(V((5 + t * 6) * s, 65 + t), s > 0 ? karis(75, 12, t) : 180 - karis(75, 12, t), karis(18, 27, t), 7, altin, firuze, kenar: 0.8) }
        lh.append(kat(Yol.kutu(V(55 * s, 27), 19, 13, kose: 4), altin.acik(0.1), 1.6)); lh += tas(V(55 * s, 27), 3.8, kizil)
    }
    lh += tas(V(0, 49), 6, firuze) + tas(V(0, 72), 5, kizil)
    p.append(Parca(lh))
    // sargılı kollar: asa (sol) ve kırbaç (sağ)
    for s in [-1.0, 1] {
        var l: [Katman] = []
        let el = V(39 * s, 6)
        if s < 0 { // çoban asası
            let a = Boru([el + V(4, 52), el + V(1, 0), el + V(-2, -44), el + V(-6, -62), el + V(-20, -64), el + V(-24, -50), el + V(-15, -44)], [6, 6.5, 6.5, 7, 7, 6, 3])
            l += a.govde(altin, 1.6, parlak: 0.8); for i in 0..<9 where i % 2 == 0 { l.append(kat(a.serit(0.03 + Double(i) * 0.075, 0.055, -1.05, 1.05), lacivert, 0.9)) }
            l += tas(el + V(-1, -34), 4, firuze)
        } else { // üç kollu kırbaç
            for (x, y) in [(6.0, -8.0), (15, -14), (24, -22)] { let u = el + V(x + 2, y - 4); l += Boru([el + V(4, -54), el + V(8 + x * 0.6, -56 + x * 0.3), u + V(1, -16), u], [3.5, 3.5, 4, 5]).govde(altin, 1.2)
                l.append(kat(Yol.elips(u + V(0.5, -9), 3.6, 4), lacivert, 0.9)); l.append(kat(Yol.uzuv([u, u + V(1, 10)], [5, 8]), kizil, 1.1)) }
            let a = Boru([el + V(-4, 50), el, el + V(4, -58)], [6, 6.5, 6]); l += a.govde(altin, 1.6, parlak: 0.8); for i in 0..<6 { l.append(kat(a.serit(0.06 + Double(i) * 0.16, 0.07, -1.05, 1.05), lacivert, 0.9)) }
            l += tas(el + V(4, -57), 3.6, firuze)
        }
        let kol = Boru(nk(s, [(-2, -4), (14, 12), (24, 20), (38, 8)]), [17, 15, 14, 12]); l += kol.govde(bez, 1.7)
        for i in 0..<8 { l.append(Katman(cizgi: Yol.cokgen([kol.at(0.08 + Double(i) * 0.105).p + kol.at(0.08 + Double(i) * 0.105).n * 6, kol.at(0.12 + Double(i) * 0.105).p - kol.at(0.12 + Double(i) * 0.105).n * 6], kapali: false), bez.koyu(0.5), 1.1, opaklik: 0.8)) }
        l.append(kat(kol.serit(0.16, 0.1, -1.15, 1.15), altin, 1.3)); l.append(kat(kol.serit(0.76, 0.1, -1.15, 1.15), altin, 1.3))
        l.append(organik([el + V(-7, -6), el + V(0, -9), el + V(7, -5), el + V(8, 5), el + V(0, 9), el + V(-8, 5)], bez, 1.5)); for y in [-3.0, 1, 5] { l.append(hat([el + V(-6, y), el + V(0, y + 1), el + V(6, y)], bez.koyu(0.55), 1.1, 0.8)) }
        p.append(Parca(V(32 * s, 2), hareket: [.sallan(derece: 7 * s, hiz: 0.45, faz: s > 0 ? 0 : 0.3)], l))
    }
    // gövde + geniş gerdanlık
    var gv: [Katman] = [organik(es([(0, -12), (28, -8), (37, 4), (30, 22), (24, 38), (0, 42)]), bez, 1.7)]
    for (i, r) in [altin, lacivert, firuze, kizil, altin].enumerated() { let o = 1 - Double(i) * 0.15; gv.append(Katman(Yol.elips(V(0, -8), 37 * o, 33 * o), .dogrusal(V(-30, -30), V(26, 24), [(0, r.acik(0.4)), (0.5, r), (1, r.koyu(0.45))]), cizgi: Renk(0x3A1C08), kalinlik: 1)) }
    for i in 0..<9 { let a = (22 + Double(i) * 17) * derece; gv.append(Katman(Yol.elips(V(0, -8) + V(cos(a) * 34, sin(a) * 30.4), 2.3, 1.8), Renk(0xFFF2B8))) }
    p.append(Parca(gv))
    // nemes
    let ic = nk(1, [(0, -58), (17, -53), (25, -40), (23, -18), (15, -2), (13, 18)]), dis1 = nk(1, [(0, -80), (28, -74), (44, -50), (51, -20), (47, 4), (33, 24)])
    let sol = { (l: [V]) in l.map { V(-$0.x, $0.y) } }
    var nm: [Katman] = [Katman(Yol.egri(dis1 + ic.reversed(), gerginlik: 0.8), lacivert, cizgi: Renk(0x2A1208), kalinlik: 3.4), Katman(Yol.egri(sol(dis1) + sol(ic).reversed(), gerginlik: 0.8), lacivert, cizgi: Renk(0x2A1208), kalinlik: 3.4)]
    nm += seritler(ic, dis1, 13, altin, lacivert) + seritler(sol(ic), sol(dis1), 13, altin, lacivert)
    for s in [-1.0, 1] { nm.append(kat(Yol.kutu(V(23.5 * s, 22), 20, 7, kose: 2, don: -14 * s), firuze, 1.3)) }
    p.append(Parca(hareket: bas, nm))
    // çene + örgülü sakal
    var ck: [Katman] = [Katman(Yol.elips(V(0, -9), 14, 11), .radyal(V(0, -10), 14, [(0, firuze.acik(0.6)), (0.5, firuze), (1, Renk(0x0C2A4A))]), isima: (firuze.saydam(0.8), 7)), organik(es([(0, -5), (16, -13), (15, -2), (8, 5), (0, 7)]), altin.koyu(0.12), 1.6)]
    let sk = Boru(nk(1, [(0, 4), (0, 18), (0, 30), (3, 37)]), [10, 11, 9, 4]); ck += sk.govde(lacivert, 1.5); for i in 0..<5 { ck.append(kat(sk.serit(0.1 + Double(i) * 0.17, 0.07, -1.05, 1.05), altin, 0.9)) }
    p.append(Parca(hareket: bas + [.kay(dx: 0, dy: 3, hiz: 0.65)], ck))
    // altın ölüm maskesi
    var yz: [Katman] = [organik(es([(0, -61), (15, -58), (25, -44), (25, -26), (17, -12), (9, -9), (0, -11)]), altin, 1.9, acik: 0.6, koyu: 0.5)]
    for x in [-7.0, -2.4, 2.4, 7] { yz.append(dis(V(x, -11.5), V(x * 0.96, -4.5), 4.4)) }
    for s in [-1.0, 1] {
        yz.append(Katman(Yol.egri(nk(s, [(24, -30), (17, -22), (11, -12), (16, -12), (23, -24)])), altin.koyu(0.55), opaklik: 0.6))
        yz.append(Katman(Yol.uzuv(nk(s, [(12, -30), (22, -28), (28, -23)]), [5, 4, 1]), lacivert.koyu(0.4)))
        yz += goz(V(12 * s, -32), s, 8.8, 4.8, firuze, bebek: Renk(0xEFFFFF), egim: 14)
        yz.append(keskin(nk(s, [(2, -34), (9, -40), (25, -46), (24, -40), (11, -35), (3, -29)]), lacivert, 1.1, acik: 0.3))
        yz.append(Katman(Yol.elips(V(2.6 * s, -18.5), 1.7, 1.1), altin.koyu(0.8)))
    }
    yz.append(Katman(Yol.egri(nk(1, [(-1, -36), (2, -30), (4, -20), (0, -18), (-3, -20)])), altin.acik(0.55), opaklik: 0.75))
    yz.append(Katman(cizgi: Yol.cokgen(nk(1, [(20, -52), (14, -47), (16, -42), (19, -24), (15, -20), (18, -15)]), kapali: false), Renk(0x4A2408), 1.5)); yz.append(Katman(cizgi: Yol.cokgen(nk(1, [(19, -24), (22, -20)]), kapali: false), Renk(0x4A2408), 1.1))
    // alın bandı ve kobra
    yz.append(kat(Yol.egri(nk(1, [(-25, -47), (-13, -58), (0, -61), (13, -58), (25, -47), (24, -53), (13, -65), (0, -68), (-13, -65), (-24, -53)]), gerginlik: 0.8), firuze, 1.4))
    yz.append(organik(es([(0, -90), (6, -88), (10, -79), (6, -68), (4, -56), (0, -54)]), altin, 1.6, acik: 0.6)); yz.append(Katman(Yol.elips(V(0, -72), 3, 8), kizil, cizgi: altin.koyu(0.6), kalinlik: 0.8))
    for s in [-1.0, 1] { yz.append(Katman(Yol.daire(V(3 * s, -83), 1.5), firuze.acik(0.4), isima: (firuze, 4))) }
    p.append(Parca(hareket: bas, yz))
    p.append(Parca(hareket: bas + [.yanip(alt: 0.25, hiz: 0.75)], isik: true, [-1.0, 1].map { s in Katman(Yol.elips(V(12 * s, -32), 19, 12), .radyal(V(12 * s, -32), 19, [(0, firuze.saydam(0.75)), (1, firuze.saydam(0))])) }))
    p.append(tablet(0.1, on: true)); p.append(tablet(0.6, on: true))
    return Resim("Unutulan Firavun", p)
}
