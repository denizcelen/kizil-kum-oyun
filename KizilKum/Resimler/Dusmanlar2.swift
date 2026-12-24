import Foundation

// Düşman çizimleri, ikinci yarı: mumya … fırtına ruhu. Hepsi aşağıya (+y), oyuncuya bakar.

// MARK: - Ortak yardımcılar (bu dosyaya özel)

/// x,y,x,y… listesinden noktalar
private func n(_ a: Double...) -> [V] { stride(from: 0, to: a.count - 1, by: 2).map { V(a[$0], a[$0 + 1]) } }
private func kenar(_ r: Renk) -> Renk { r.karis(Renk(0x1E0A24), 0.76) }

/// Hacimli dolgu: ışık sol üstten, koyu sağ alt, kendi renginin koyusuyla dış çizgi
private func hacim(_ y: Yol, _ r: Renk, _ k: Double = 1.4, isik: Double = 0.42, golge: Double = 0.46, cizgi: Renk? = nil) -> Katman {
    let (a, b) = y.sinir, w = b.x - a.x, h = b.y - a.y
    let d: [(Double, Renk)] = [(0, r.acik(isik)), (0.42, r), (0.75, r.koyu(golge * 0.55)), (1, r.koyu(golge))]
    return Katman(y, .radyal(V(a.x + w * 0.3, a.y + h * 0.22), max(w, h) * 0.86, d), cizgi: k > 0 ? (cizgi ?? kenar(r)) : nil, kalinlik: k)
}
/// Yukarıdan aşağı degrade
private func dikey(_ y: Yol, _ r1: Renk, _ r2: Renk, _ k: Double = 0, _ c: Renk? = nil) -> Katman {
    let (a, b) = y.sinir
    return Katman(y, .dogrusal(V(a.x, a.y), V(a.x + (b.x - a.x) * 0.25, b.y), [(0, r1), (1, r2)]), cizgi: c, kalinlik: k)
}
/// Açık uçlu yumuşak çizgi
private func hat(_ p: [V], _ r: Renk, _ k: Double, _ o: Double = 1, isima: (Renk, Double)? = nil) -> Katman { Katman(cizgi: Yol.egri(p, kapali: false), r, k, opaklik: o, isima: isima) }
/// Köşeli çizgi (çatlak, şimşek)
private func kirik(_ p: [V], _ r: Renk, _ k: Double, _ o: Double = 1, isima: (Renk, Double)? = nil) -> Katman { Katman(cizgi: Yol.cokgen(p, kapali: false), r, k, opaklik: o, isima: isima) }
private func leke(_ m: V, _ rx: Double, _ ry: Double, _ r: Renk, _ o: Double = 1, don a: Double = 0) -> Katman { Katman(Yol.elips(m, rx, ry, don: a), r, opaklik: o) }
private func tas(_ p: [V]) -> Yol { Yol.egri(p, gerginlik: 0.38) }

private extension Katman {
    func kaydir(_ d: V) -> Katman {
        var k = self; k.yol = yol.tasi(d)
        switch dolgu {
        case .dogrusal(let a, let b, let l)?: k.dolgu = .dogrusal(a + d, b + d, l)
        case .radyal(let m, let r, let l)?: k.dolgu = .radyal(m + d, r, l)
        default: break }
        return k
    }
}
/// Katmanlar MUTLAK koordinatta yazılır, menteşe ayrıca verilir
private func par(_ m: V = .sifir, _ h: [Hareket] = [], isik: Bool = false, _ k: [Katman]) -> Parca {
    Parca(m, hareket: h, isik: isik, k.map { $0.kaydir(V(-m.x, -m.y)) })
}
private func par(_ k: [Katman]) -> Parca { Parca(k) }
/// Işıyan göz: koyu yuva, parlak iris, dikey gözbebeği, ışık noktası
private func korGoz(_ m: V, _ r: Double, _ c: Renk, bebek: Bool = true) -> [Katman] {
    var k = [Katman(Yol.daire(m, r), .radyal(m + V(0, r * 0.25), r * 1.05, [(0, Renk(0xFFFFFF)), (0.4, c.acik(0.45)), (1, c)]), isima: (c, r * 1.5))]
    if bebek { k.append(leke(m + V(0, r * 0.1), r * 0.26, r * 0.66, Renk(0x1A0820))) }
    k.append(leke(m + V(-r * 0.35, -r * 0.4), r * 0.27, r * 0.27, .beyaz))
    return k
}
/// İri canlı göz: ak, iris, bebek, iki ışık noktası
private func canliGoz(_ m: V, _ r: Double, _ iris: Renk, bak: V = V(0, 0.18), ak: Renk = Renk(0xFFFDF2), cizgi: Renk) -> [Katman] {
    let g = m + bak * r
    return [Katman(Yol.daire(m, r), .radyal(m + V(-r * 0.2, -r * 0.2), r * 1.2, [(0, ak), (0.7, ak), (1, ak.koyu(0.25))]), cizgi: cizgi, kalinlik: 1.1),
            Katman(Yol.daire(g, r * 0.68), .radyal(g + V(0, r * 0.3), r * 0.75, [(0, iris.acik(0.5)), (1, iris.koyu(0.2))])),
            leke(g, r * 0.4, r * 0.46, Renk(0x1A0820)),
            leke(m + V(-r * 0.3, -r * 0.3), r * 0.26, r * 0.26, .beyaz), leke(m + V(r * 0.3, r * 0.45), r * 0.13, r * 0.13, .beyaz, 0.85)]
}
/// Elips üstünde sargı/çizgi kuşakları: (sol y, sağ y) merkeze göre
private func kusak(_ m: V, _ rx: Double, _ ry: Double, _ l: [(Double, Double)], _ koyu: Renk, _ acik: Renk, sark: Double = 2.2) -> [Katman] {
    func x(_ y: Double) -> Double { rx * max(0, 1 - y * y / (ry * ry)).squareRoot() - 0.5 }
    var k: [Katman] = []
    for (a, b) in l {
        let p = [m + V(-x(a), a), m + V(0, (a + b) / 2 + sark), m + V(x(b), b)]
        k.append(hat(p.map { $0 + V(0.1, 1.05) }, acik, 0.9, 0.75)); k.append(hat(p, koyu, 1.0, 0.85))
    }
    return k
}

private let altin = Renk(0xF2B93B), bronz = Renk(0xB9722E), turkuaz = Renk(0x27B7B5), kizil = Renk(0xD23A32)

// MARK: - Dağıtım

enum DusmanResim2 {
    static func al(_ d: Dusman) -> Resim? {
        switch d {
        case .mumya: return mumya
        case .iskelet: return iskelet
        case .golem: return golem
        case .golemcik: return golemcik
        case .cin: return cin
        case .testi: return testi
        case .sfenks: return sfenks
        case .camgoz: return camgoz
        case .kurt: return kurt
        case .yengec: return yengec
        case .semender: return semender
        case .ruh: return ruh
        default: return nil
        }
    }

    // MARK: Mumya — uçuşan sargılar, tek parlak göz, öne uzanan eller
    private static var mumya: Resim {
        let r = Renk(0xE6D6A8), k = kenar(r), g = Renk(0x9A7B58), a = Renk(0xFFF8DE), nur = Renk(0x35F0C0)
        /// Kurdele: eşit kalın, ucu çatal kesik
        func serit(_ p: [V], _ w: Double) -> [Katman] {
            var sol: [V] = [], sag: [V] = []
            for i in p.indices { let d = (p[min(i + 1, p.count - 1)] - p[max(i - 1, 0)]).birim, q = V(-d.y, d.x) * (w / 2); sol.append(p[i] + q); sag.append(p[i] - q) }
            let d = (p[p.count - 1] - p[p.count - 2]).birim
            var y = Yol.egri(sol, kapali: false); y.cizgi(sol.last!.x + d.x * 1.6, sol.last!.y + d.y * 1.6); y.cizgi(p.last!.x - d.x * 1.2, p.last!.y - d.y * 1.2); y.cizgi(sag.last!.x + d.x * 1.6, sag.last!.y + d.y * 1.6)
            for a in Yol.egri(sag.reversed(), kapali: false).adimlar { if case .git(let q) = a { y.cizgi(q.x, q.y) } else { y.adimlar.append(a) } }
            y.kapat(); return [hacim(y, r.koyu(0.06), 1.2), hat(p, g, 0.7, 0.55)]
        }
        let s1 = par(V(6, -13), [.sallan(derece: 9, hiz: 1.1), .cirpX(oran: 0.14, hiz: 1.7)], serit(n(3, -12, 9, -16.4, 12.4, -20.4, 17.4, -20.6), 4.2))
        let s2 = par(V(8, -10), [.sallan(derece: 13, hiz: 1.3, faz: 0.35), .cirpX(oran: 0.18, hiz: 1.5)], serit(n(5, -10, 12, -11.6, 14.6, -8, 19, -9.4), 4))
        let s3 = par(V(-6, 10), [.sallan(derece: 15, hiz: 0.9, faz: 0.6)], serit(n(-4, 10, -8.6, 14, -8, 18, -12.4, 21), 3.8))
        let gv = Yol.egri(n(-8.5, -1, 0, -3, 8.5, -1, 8.5, 8, 6, 14, 6.5, 20, 3, 17.5, 0.5, 21.5, -2, 17, -6, 20.5, -6, 13, -8.5, 7))
        let govde = par(V(0, 0), [.sallan(derece: 4, hiz: 0.8)], [hacim(gv, r.koyu(0.1))]
            + kusak(V(0, 6), 8.6, 14, [(-2, 1.5), (3.5, 1), (6, 9.5)], g, a, sark: 1.6)
            + [Katman(Yol.cokgen(n(0, 2.6, 3, 5.6, 0, 9, -3, 5.6)), .dogrusal(V(-2, 3), V(2, 9), [(0, turkuaz.acik(0.6)), (1, turkuaz.koyu(0.2))]), cizgi: Renk(0x6E3D12), kalinlik: 1.1)])
        let kolYol = Yol.uzuv(n(-7.5, 1, -13, 4.5, -13.6, 11, -11.6, 14), [6, 6.4, 5.4, 5.8])
        var kolK: [Katman] = []
        for x in [-14.2, -11.7, -9.2] { kolK.append(hacim(Yol.uzuv([V(x, 13.5), V(x * 0.98, 18.4 - abs(x + 11.7) * 0.4)], [2.9, 2.2]), r, 1.0)) }
        kolK += [hacim(kolYol, r), hat(n(-15.6, 5.6, -13, 6.8, -10.6, 5.4), g, 0.9), hat(n(-16.2, 9.4, -13.8, 10.8, -11, 9.6), g, 0.9)]
        let kol = par(V(-8, 1), [.sallan(derece: 9, hiz: 0.8)], kolK)
        var kol2 = kol.ayna; kol2.hareket = [.sallan(derece: 9, hiz: 0.8, faz: 0.1)]
        let m = V(0, -7.5), rx = 12.0, ry = 11.4
        let bas = Yol.egri(n(-7, -17, 0, -19, 7, -17.2, 11.8, -10, 11, -2, 6.5, 3, 0, 4.4, -6.5, 3, -11, -2, -11.8, -10))
        let yarik = Yol.egri(n(-9.6, -7.6, -3, -10.8, 4, -12.6, 10, -11, 10.2, -5.4, 4, -3, -3, -3.6, -9, -4.6))
        let agiz = Yol.egri(n(-4.6, -0.4, 0, -1.2, 5, -1, 3.8, 2.2, 0, 2.6, -3.6, 1.8))
        var basK = [hacim(bas, r, 1.5)] + kusak(m, rx, ry, [(-8.6, -6.4), (-4.4, -7), (5, 3.2), (6.4, 7.4)], g, a)
        basK += [Katman(yarik, .dogrusal(V(0, -12), V(0, -3), [(0, Renk(0x1C0D22)), (1, Renk(0x4A2A3A))]), cizgi: g.koyu(0.35), kalinlik: 1),
                 Katman(agiz, Renk(0x2A1226), cizgi: g.koyu(0.3), kalinlik: 0.8),
                 Katman(Yol.cokgen(n(-2.6, -1, -0.8, -1.1, -1.6, 1.1)), a), Katman(Yol.cokgen(n(1.2, -1, 3.2, -0.9, 2.4, 0.9)), a),
                 leke(V(-5.6, -6.4), 1.1, 1.1, nur, 0.75),
                 hat(n(-10.6, -11.5, -6, -15.6, -1, -17.3), .beyaz, 1.1, 0.7)]
        let basP = par(V(0, 2), [.sallan(derece: 5, hiz: 0.8, faz: 0.25)], basK)
        let goz = par(V(4, -7.6), [.nefes(oran: 0.1, hiz: 1.2)], korGoz(V(4, -7.6), 3.9, nur))
        let kas = par(V(0, 2), [.sallan(derece: 5, hiz: 0.8, faz: 0.25)], [hacim(Yol.uzuv(n(-2, -13.6, 4, -12.8, 10.6, -9.4), [3, 3.6, 2.6]), r, 1.1, cizgi: k)])
        return Resim("mumya", [s1, s2, s3, govde, kol, kol2, basP, goz, kas])
    }

    // MARK: Kemik Muhafız — miğfer, kızıl sorguç, önünde koca kalkan
    private static var iskelet: Resim {
        let r = Renk(0xF1E9D2), k = Renk(0x3A2430), nur = Renk(0xFF7A2A)
        var sorguc: [Katman] = []
        sorguc.append(hacim(Yol.egri(n(-9, -14, -11.4, -18.6, -9.6, -21.6, -5, -23.6, 0, -24.4, 5, -23.6, 9.6, -21.6, 11.4, -18.6, 9, -14)), kizil, 1.4, isik: 0.3))
        for x in [-7.4, -4.4, -1.5, 1.5, 4.4, 7.4] { sorguc.append(hat([V(x * 0.9, -16), V(x * 1.08, -20), V(x * 1.14, -22.4 + abs(x) * 0.16)], kizil.koyu(0.45), 0.9)) }
        let sP = par(V(0, -15), [.sallan(derece: 8, hiz: 1.2)], sorguc)
        // kılıç: kemik saplı bronz
        let kilic = par(V(15, 4), [.sallan(derece: 7, hiz: 0.9)], [
            hacim(Yol.cokgen(n(13.4, -2, 13, -15, 16.4, -21, 18.4, -14.4, 17.4, -2)), Renk(0xD9DDE0), 1.2),
            hat(n(15.8, -17, 15.4, -4), Renk(0x7A8796), 0.9), hacim(Yol.kutu(V(15.4, -1), 9, 3, kose: 1.4), altin, 1.1),
            hacim(Yol.kutu(V(15.4, 3), 3, 6, kose: 1), bronz, 1)])
        var govK: [Katman] = [Katman(Yol.egri(n(-9, -4, 0, -5, 9, -4, 8, 8, -8, 8)), Renk(0x3A2030), cizgi: k, kalinlik: 1.2)]
        for y in [-1.0, 2.6] { govK.append(hat(n(-7.6, y, 0, y + 1.8, 7.6, y), r, 2.2)) }
        let omuz: [Katman] = [hacim(Yol.uzuv(n(-9, -1, -15, 1, -15.6, 7), [4, 4.4, 4]), r, 1.2), hacim(Yol.egri(n(-18.4, 1, -17.4, -5, -12, -6.6, -7.6, -3, -8.6, 1, -13, -0.4)), bronz, 1.3), hat(n(-16.6, -2.6, -13.6, -4.8, -10.4, -4), altin.acik(0.4), 1)]
        let om = par(V(-10, 0), [.sallan(derece: 4, hiz: 0.9)], omuz)
        // kafatası
        let kafa = Yol.egri(n(-9.4, -12, -6, -18, 0, -19, 6, -18, 9.4, -12, 8.6, -6, 5.4, -3.6, 5, 0.4, 0, 1.4, -5, 0.4, -5.4, -3.6, -8.6, -6))
        var ka: [Katman] = [hacim(kafa, r, 1.5, golge: 0.32)]
        for x in [-4.4, 4.4] { ka.append(Katman(Yol.elips(V(x, -8), 3.5, 3.7, don: x * 3), Renk(0x2A101E))) }
        ka.append(Katman(Yol.cokgen(n(0, -5.6, 1.5, -3, -1.5, -3)), Renk(0x2A101E)))
        ka.append(hat(n(-4.6, -1.8, 0, -1, 4.6, -1.8), k, 0.9)); for x in [-2.7, 0, 2.7] { ka.append(hat([V(x, -1.6), V(x, 0), V(x, 0.8)], k, 0.8)) }
        ka.append(hacim(Yol.egri(n(-10.6, -10.4, -9.6, -16.6, -4, -20, 0, -20.6, 4, -20, 9.6, -16.6, 10.6, -10.4, 5, -13, 0, -10.6, -5, -13), gerginlik: 0.8), bronz, 1.4))
        ka += [hat(n(-9.6, -12, -5, -14.4, 0, -12.2, 5, -14.4, 9.6, -12), altin, 1.3), hat(n(-7.6, -15.6, -4.4, -18.2, -1, -18.9), altin.acik(0.55), 1.1),
               Katman(Yol.daire(V(0, -14.8), 1.9), .radyal(V(-0.6, -15.4), 2.4, [(0, turkuaz.acik(0.7)), (1, turkuaz)]), cizgi: Renk(0x5A2E10), kalinlik: 0.8)]
        let kaP = par(V(0, 0), [.kay(dx: 0, dy: 0.8, hiz: 1.1), .sallan(derece: 3, hiz: 0.6)], ka)
        let gz = par(V(0, -7.8), [.kay(dx: 0, dy: 0.8, hiz: 1.1), .yanip(alt: 0.6, hiz: 1.4)], korGoz(V(-4.2, -7.6), 1.9, nur, bebek: false) + korGoz(V(4.2, -7.6), 1.9, nur, bebek: false))
        // kalkan
        let dis = Yol.egri(n(-19, 5, -12, 3, 0, 1.8, 12, 3, 19, 5, 18, 13, 11, 19.6, 0, 22.4, -11, 19.6, -18, 13), gerginlik: 0.85)
        let ic = dis.tasi(V(0, 2.2), olcek: V(0.83, 0.79)).tasi(V(0, 0.4))
        var kk: [Katman] = [hacim(dis, altin.karis(bronz, 0.4), 1.6), hacim(ic, turkuaz.koyu(0.12), 1.1, isik: 0.35)]
        for i in 0..<8 { let a = V.aci(Double(i) * .pi / 4 + .pi / 8); kk.append(Katman(Yol.cokgen([V(a.x * 12.6, 12 + a.y * 6.8), V(a.x * 5 - a.y * 2.4, 12 + a.y * 3.6 + a.x * 1.6), V(a.x * 5 + a.y * 2.4, 12 + a.y * 3.6 - a.x * 1.6)]), altin)) }
        kk += [hacim(Yol.elips(V(0, 11.8), 6, 5), altin, 1.2), Katman(Yol.cokgen(n(-4, 9.6, -0.8, 11.4, -1.6, 13, -3.6, 12)), kizil.koyu(0.2)), Katman(Yol.cokgen(n(4, 9.6, 0.8, 11.4, 1.6, 13, 3.6, 12)), kizil.koyu(0.2)), kirik(n(-2.6, 14.6, -1.3, 13.8, 0, 14.8, 1.3, 13.8, 2.6, 14.6), kizil.koyu(0.35), 0.9),
               hat(n(-17.4, 6.2, -11, 4.4, -2, 3.4), Renk(0xFFF3C4), 1.2, 0.9)]
        for (x, y) in [(-15.8, 10.4), (15.8, 10.4), (-9.6, 18), (9.6, 18)] { kk.append(leke(V(x, y), 1.2, 1.2, Renk(0xFFF0B8))) }
        for x in [-13.4, -11, 11, 13.4] { kk.append(hacim(Yol.uzuv([V(x, 1.4), V(x, 5.4)], [2.4, 2]), r, 0.9)) }
        let kalkan = par(V(0, 12), [.kay(dx: 0, dy: 0.9, hiz: 0.9, faz: 0.3), .sallan(derece: 2.5, hiz: 0.45)], kk)
        return Resim("iskelet", [sP, kilic, par(govK), om, om.ayna, kaP, gz, kalkan])
    }

    // MARK: Kum Golemi — üst üste kayalar, içinde kor
    private static var golem: Resim {
        let r = Renk(0xCF8E4C), nur = Renk(0xFFC23A), kor = Renk(0xFF7A1E)
        func faset(_ p: [V], _ o: Double = 0.35) -> Katman { Katman(tas(p), r.acik(0.6), opaklik: o) }
        func yarik(_ p: [V], _ w: Double = 1.7) -> [Katman] { [kirik(p, kor, w + 0.9, isima: (kor, 4)), kirik(p, Renk(0xFFE98A), w * 0.6)] }
        let bacak = par(V(-8, 12), [.kay(dx: 0, dy: 1, hiz: 0.7)], [hacim(tas(n(-14, 11, -4, 11, -2.6, 19, -5, 23, -13, 23, -15, 18)), r.koyu(0.18)), hat(n(-12, 20.4, -8.6, 21, -5, 20.2), kenar(r), 0.9, 0.6)])
        var b2 = bacak.ayna; b2.hareket = [.kay(dx: 0, dy: 1, hiz: 0.7, faz: 0.5)]
        let gv: [Katman] = [hacim(tas(n(-14, -18, -4, -23, 7, -22, 15, -16, 17.5, -3, 13, 11, 5, 15.5, -6, 15.5, -14, 10, -17.5, -3)), r, 1.7),
                            faset(n(-12, -16.5, -4, -21, 3, -20.4, -3, -15, -10, -11))]
            + [hat(n(11, 9.6, 4.6, 13, -5, 13.4), kenar(r), 0.8, 0.35)]
        let govde = par(V(0, 10), [.nefes(oran: 0.018, hiz: 0.7)], gv)
        let cat = par(V(0, 10), [.yanip(alt: 0.55, hiz: 0.8)], yarik(n(-13, 4, -8.6, 6.2, -7.4, 10.4, -3, 12)) + yarik(n(12.4, 3, 8.6, 6.6, 9.6, 10)) + yarik(n(5, -20.6, 7.4, -16.6, 5.6, -13.6, 9.6, -11)))
        // omuz kayası + önkol + yumruk
        var ko: [Katman] = [hacim(tas(n(-22, -2, -14.6, -4, -13, 6, -16, 11, -22, 9.6, -24, 4)), r.koyu(0.12))]
        ko += [hacim(tas(n(-24.4, 8, -18, 5.4, -11.8, 7, -10, 13, -11.6, 20, -17, 22.4, -23.4, 20.6, -25.4, 14)), r, 1.6), faset(n(-23, 9, -18, 7, -14, 8, -17, 11.4, -22, 12.4))]
        for x in [-20.6, -16.8, -13.2] { ko.append(hat([V(x, 16), V(x + 0.3, 19), V(x + 0.2, 21)], kenar(r), 1.1, 0.75)) }
        ko += [hacim(tas(n(-24.6, -8, -21, -16, -13, -18, -7.4, -13, -8, -5, -13, 0, -21, -0.6)), r.acik(0.06), 1.6), faset(n(-22, -9, -19.6, -14.6, -13.4, -16, -12, -12, -17, -8)), hat(n(-20, -3, -14.6, -2.4), r.acik(0.2), 0.1)]
        ko += yarik(n(-15, -9.6, -12.6, -6.6, -14.4, -3.8), 1.4)
        let kol = par(V(-15, -9), [.sallan(derece: 6, hiz: 0.7)], ko)
        var kol2 = kol.ayna; kol2.hareket = [.sallan(derece: 6, hiz: 0.7, faz: 0.05)]
        // baş
        let cene = par(V(0, 3), [.kay(dx: 0, dy: 1, hiz: 0.7)], [hacim(tas(n(-7.4, 1, 7.4, 1, 6.6, 8.6, 2.6, 10.6, -2.6, 10.6, -6.6, 8.6)), r.koyu(0.12), 1.4),
            Katman(Yol.kutu(V(-3.8, 2.4), 3, 4, kose: 0.8), r.acik(0.55), cizgi: kenar(r), kalinlik: 0.8), Katman(Yol.kutu(V(3.8, 2.4), 3, 4, kose: 0.8), r.acik(0.55), cizgi: kenar(r), kalinlik: 0.8)])
        var bs: [Katman] = [hacim(tas(n(-8.4, -13, -3, -15.6, 4, -15.2, 8.8, -12, 9.6, -4, 7.6, 2.4, -7.6, 2.4, -9.6, -4)), r.acik(0.1), 1.5)]
        bs += [Katman(tas(n(-8, -6.4, 8, -6.4, 7, -1.2, 1.6, -1.6, 0, -3.4, -1.6, -1.6, -7, -1.2)), Renk(0x4A1E1C))]
        let bas = par(V(0, 0), [.kay(dx: 0, dy: 0.5, hiz: 0.7)], bs)
        let gz = par(V(0, -4), [.kay(dx: 0, dy: 0.5, hiz: 0.7), .yanip(alt: 0.92, hiz: 0.8)], korGoz(V(-4.2, -3.8), 2.5, nur, bebek: false) + korGoz(V(4.2, -3.8), 2.5, nur, bebek: false))
        let kas = par(V(0, 0), [.kay(dx: 0, dy: 0.5, hiz: 0.7)], [hacim(tas(n(-10.8, -10.4, -4, -11, 0, -8.6, 4, -11, 10.8, -10.4, 10, -6.2, 4, -5, 0, -3.8, -4, -5, -10, -6.2)), r.acik(0.12), 1.3),
            Katman(Yol.cokgen(n(0, -15.4, 2.4, -12.4, 0, -9.4, -2.4, -12.4)), .dogrusal(V(-2, -15), V(2, -9), [(0, turkuaz.acik(0.7)), (1, turkuaz)]), cizgi: Renk(0x5A2E10), kalinlik: 1)])
        return Resim("golem", [bacak, b2, govde, cat, kol, kol2, cene, bas, gz, kas])
    }

    // MARK: Kum Yavrusu — kocaman gözlü çakıl, tepesinde filiz
    private static var golemcik: Resim {
        let r = Renk(0xEBBB74), k = kenar(r), kor = Renk(0xFF8A2A), yesil = Renk(0x6CBF4B)
        let ayak = par(V(-4, 8), [.kay(dx: 0, dy: 1, hiz: 1.8)], [hacim(tas(n(-8, 6.6, -2, 6.6, -1.4, 11, -3.4, 12.6, -7.6, 12.6, -9, 10.4)), r.koyu(0.2), 1.2)])
        var a2 = ayak.ayna; a2.hareket = [.kay(dx: 0, dy: 1, hiz: 1.8, faz: 0.5)]
        let filiz = par(V(0, -7), [.sallan(derece: 14, hiz: 1.5)], [hat(n(0, -6.6, 0.3, -8.6, 0, -10.6), yesil.koyu(0.4), 1.8), hacim(Yol.egri(n(0, -9.6, -3, -13, -6.6, -12.6, -5, -9.6)), yesil, 1), hacim(Yol.egri(n(0, -9.6, 2.4, -13.4, 6.2, -13.4, 5, -10)), yesil.acik(0.15), 1)])
        let gv = par(V(0, 9), [.cirpY(oran: 0.07, hiz: 1.8)], [hacim(tas(n(-7, -7, 0, -8.8, 7, -7, 10.4, -1, 10, 5, 6, 9.4, -6, 9.4, -10, 5, -10.4, -1)), r, 1.5, isik: 0.5),
            Katman(tas(n(-6.4, -6, -1, -7.4, 1, -5.8, -5, -3.6, -8, -1.4)), r.acik(0.7), opaklik: 0.5),
            kirik(n(4, -8, 5.4, -5.4, 3.8, -4.2), kor, 1.7, isima: (kor, 3)), kirik(n(4, -8, 5.4, -5.4, 3.8, -4.2), Renk(0xFFE98A), 0.7),
            Katman(Yol.egri(n(-3, 5, 0, 5.6, 3, 5, 2, 7.8, -2, 7.8)), Renk(0x5A2020), cizgi: k, kalinlik: 0.7), Katman(Yol.kutu(V(-0.9, 5.9), 1.7, 1.6, kose: 0.3), Renk(0xFFFBEA)),
            leke(V(-7.6, 4.8), 1.7, 1.1, Renk(0xFF7A5A), 0.6), leke(V(7.6, 4.8), 1.7, 1.1, Renk(0xFF7A5A), 0.6)])
        let gz = par(V(0, 1), [.cirpY(oran: 0.05, hiz: 1.8)], canliGoz(V(-4.3, 0.8), 3.5, Renk(0xF08A1E), cizgi: k) + canliGoz(V(4.3, 0.8), 3.5, Renk(0xF08A1E), cizgi: k) + [hat(n(-8, -3.8, -5, -4, -2, -2.4), k, 1.7), hat(n(8, -3.8, 5, -4, 2, -2.4), k, 1.7)])
        let el = par(V(-10, 2), [.sallan(derece: 22, hiz: 1.8)], [hacim(tas(n(-13, 1.6, -10, 0.6, -8.4, 3, -9, 6.4, -12, 7, -13.8, 5)), r.acik(0.08), 1.2)])
        var e2 = el.ayna; e2.hareket = [.sallan(derece: 22, hiz: 1.8, faz: 0.2)]
        return Resim("golemcik", [ayak, a2, filiz, gv, gz, el, e2])
    }

    // MARK: Duman Cini — sarıklı, sivri sakallı; belden aşağısı duman
    private static var cin: Resim {
        let r = Renk(0x6B7FE8), k = kenar(r), mor = Renk(0x9A6BFF), sarik = Renk(0xE8484A)
        let dr: [(Double, Renk)] = [(0, r), (0.45, Renk(0x8E7BFF)), (1, Renk(0xE3C6FF))]
        // tek kıvrımlı duman kuyruğu + belde bulut halkası
        let d1 = par(V(0, 10), [.sallan(derece: 11, hiz: 0.7)], [
            Katman(Yol.egri(n(-7, 8, 7, 8, 9.4, 12, 7.6, 16, 2.6, 18, 2, 19.6, 4.6, 20.4, 7.4, 18.6, 9.4, 19.4, 8, 22.4, 3, 23.6, -2.4, 21.6, -3, 17.8, -0.6, 15.2, -5, 13.6)), .dogrusal(V(-2, 8), V(3, 23), dr), cizgi: k, kalinlik: 1.4),
            hat(n(1.4, 15.6, -0.8, 17.6, -0.8, 20), Renk(0xF2ECFF), 1.3, 0.8)])
        let bulut = par(V(0, 10), [.nefes(oran: 0.05, hiz: 1.1), .sallan(derece: 4, hiz: 0.7)], [
            Katman(Yol.egri(n(-7, 8, 0, 9.4, 7, 8, 10, 8.4, 10.4, 11.2, 7.6, 12, 5, 13.6, 2, 12.4, -1, 13.8, -4, 12.4, -7, 13.2, -9.4, 11.4, -10, 8.8)), .dogrusal(V(-6, 7), V(4, 15), [(0, r.acik(0.35)), (0.5, Renk(0x8E7BFF)), (1, Renk(0x6A4AD0))]), cizgi: k, kalinlik: 1.3),
            hat(n(-8.4, 9.8, -6.6, 11, -4.4, 10.4), Renk(0xF2ECFF), 1.1, 0.7), hat(n(1, 11, 3, 11.4, 5, 10.8), Renk(0xF2ECFF), 1, 0.5)])
        let d3 = par(V(0, 16), [.kay(dx: 1, dy: 1.5, hiz: 0.8), .yanip(alt: 0.35, hiz: 0.8)], [leke(V(-9, 19), 2.2, 2, Renk(0xB9A2FF), 0.9), leke(V(-12.4, 16.6), 1.3, 1.2, Renk(0xE3C6FF), 0.9), leke(V(12, 17.4), 1.5, 1.4, Renk(0xE3C6FF), 0.9)])
        // avuçta mor alev
        let av = par(V(17, 8), [.sallan(derece: 9, hiz: 2.1), .cirpY(oran: 0.2, hiz: 2.7)], [
            Katman(Yol.egri(n(17, 9.6, 13.8, 7, 14.4, 3, 15.8, 4, 17, -1.4, 18.8, 3, 20.4, 2.2, 20.2, 7)), .dogrusal(V(17, 9), V(17, -1), [(0, Renk(0xFF7AE6)), (1, Renk(0x8A3CFF))]), isima: (Renk(0xB04CFF), 5)), Katman(Yol.egri(n(17, 9.2, 15.4, 6.6, 17, 2.8, 18.8, 6.6)), Renk(0xFFE6FF))])
        let gv = par(V(0, 7), [.nefes(oran: 0.025, hiz: 0.7)], [hacim(Yol.egri(n(-5, -5, 5, -5, 12.6, -2.6, 11, 4, 7, 9.6, 0, 11, -7, 9.6, -11, 4, -12.6, -2.6)), r, 1.5),
            hat(n(-7.6, 2.8, -3.6, 4.4, 0, 2.6, 3.6, 4.4, 7.6, 2.8), k, 1, 0.65), hat(n(0, 3, 0, 8), k, 0.8, 0.5),
            hat(n(-7.4, 6.4, 0, 8.4, 7.4, 6.4), altin.koyu(0.45), 3.4), hat(n(-7.4, 6.2, 0, 8.2, 7.4, 6.2), altin, 2.2), hacim(Yol.daire(V(0, 8), 2), sarik, 0.9)])
        let kk: [Katman] = [hacim(Yol.uzuv(n(-10, -1, -16, 0.6, -17.6, 6.6, -14.6, 10.4), [7.6, 7.2, 5.6, 4.6]), r, 1.4),
            hat(n(-19.4, 4.6, -17, 6, -13.8, 5), altin.koyu(0.45), 3.6), hat(n(-19.4, 4.5, -17, 5.9, -13.8, 4.9), altin, 2.4),
            hacim(Yol.egri(n(-18.2, 9.4, -15, 7.8, -11.8, 9.4, -11, 13.6, -12.8, 12.4, -13.4, 15.4, -15, 12.8, -16.8, 15.2, -17, 12.2, -19.4, 13)), r.acik(0.12), 1.2)]
        let kol = par(V(-11, -1), [.sallan(derece: 11, hiz: 0.7)], kk)
        // alev tutan kol: dirsekten yukarı
        let kol2 = par(V(11, -1), [.sallan(derece: 4, hiz: 0.7, faz: 0.2)], [hacim(Yol.uzuv(n(10, -1, 15.6, 0, 18, 4.6, 17, 8.6), [7.6, 7, 5.4, 4.6]), r, 1.4),
            hat(n(14, 5.4, 17.6, 6.4, 20.4, 5), altin.koyu(0.45), 3.6), hat(n(14, 5.3, 17.6, 6.3, 20.4, 4.9), altin, 2.4), hacim(Yol.egri(n(12.4, 7.4, 13.8, 6.8, 14.8, 9, 18.6, 9, 20, 6.8, 21.4, 7.6, 20.6, 11.4, 17, 13.4, 13.4, 11.8)), r.acik(0.12), 1.2)])
        // baş
        var b: [Katman] = []
        for s in [-1.0, 1.0] { b.append(hacim(Yol.egri(n(s * 7, -10, s * 13.4, -14, s * 11.4, -8.6, s * 7, -6)), r.acik(0.08), 1.2)); b.append(Katman(cizgi: Yol.daire(V(s * 10.8, -6.2), 1.7), altin, 1.2)) }
        b.append(hacim(Yol.egri(n(-8.4, -13, 0, -16, 8.4, -13, 8.4, -7, 5.4, -2.6, 0, -1, -5.4, -2.6, -8.4, -7)), r.acik(0.1), 1.5))
        b.append(hacim(Yol.egri(n(-3.4, -2.2, 0, -1.4, 3.4, -2.2, 2.4, 2, 3.4, 5.4, 0.6, 3.6, -1.8, 1.4)), Renk(0x2E1D66), 1))
        b.append(Katman(Yol.egri(n(-5.6, -5.4, 0, -4.4, 5.6, -5.4, 3.6, -2.4, 0, -1.7, -3.6, -2.4)), Renk(0x2A0D30), cizgi: k, kalinlik: 0.8))
        b.append(Katman(Yol.cokgen(n(-5, -5, 0, -4.1, 5, -5, 4, -3.6, 0, -2.8, -4, -3.6)), Renk(0xFFFBEA)))
        for x in [-2.4, 0, 2.4] { b.append(hat([V(x, -4.6), V(x, -3.8), V(x, -3)], k, 0.6, 0.6)) }
        b += [hacim(Yol.egri(n(-10, -13, -9, -19.6, -2, -23, 5, -22, 9.6, -18, 10, -13, 0, -15.6)), sarik, 1.5), hat(n(-9.4, -14.4, -3, -18.6, 7, -21), sarik.koyu(0.45), 1), hat(n(-6.6, -14.4, 1, -17, 9.4, -17), sarik.koyu(0.45), 1), hat(n(-7.4, -18, -4.6, -20.6, -1, -21.7), sarik.acik(0.7), 1.1, 0.85),
              Katman(Yol.daire(V(0, -16), 2.7), .radyal(V(-0.8, -17), 3.4, [(0, Renk(0xD8FFF6)), (1, turkuaz)]), cizgi: altin, kalinlik: 1.3)]
        let bas = par(V(0, -3), [.sallan(derece: 5, hiz: 0.7, faz: 0.25)], b)
        let gz = par(V(0, -3), [.sallan(derece: 5, hiz: 0.7, faz: 0.25)], korGoz(V(-3.8, -9), 2.3, Renk(0xFFE04A)) + korGoz(V(3.8, -9), 2.3, Renk(0xFFE04A)) + [hat(n(-7.6, -12.4, -4, -12, -1.2, -10.2), Renk(0x2E1D66), 1.8), hat(n(7.6, -12.4, 4, -12, 1.2, -10.2), Renk(0x2E1D66), 1.8)])
        return Resim("cin", [d3, d1, gv, bulut, kol, kol2, av, bas, gz])
    }

    // MARK: Lanetli Testi — kapağın altından yarasa gözleri
    private static var testi: Resim {
        let r = Renk(0x2F94AE), k = kenar(r), mor = Renk(0x7C4AB8), nur = Renk(0xFFE23A)
        let kulp = Yol.egri(n(-7, -9.6, -14, -11.4, -18, -6, -15.6, 0.6), kapali: false)
        let kp = [Katman(cizgi: kulp, k, 5.4), Katman(cizgi: kulp, altin.koyu(0.12), 3), Katman(cizgi: kulp.tasi(V(-0.4, -0.7)), altin.acik(0.55), 0.9)]
        let kulplar = par(kp + kp.map { var q = $0; q.yol = q.yol.ayna; return q })
        // içerisi
        let ic = par([Katman(Yol.egri(n(-8.8, -7, -9, -17, 0, -19, 9, -17, 8.8, -7, 0, -5)), .radyal(V(0, -12), 10, [(0, Renk(0x4A1E7A)), (1, Renk(0x160722))]), cizgi: Renk(0x160722), kalinlik: 1)])
        let gz = par(V(0, -12.4), [.kay(dx: 0.8, dy: 0.3, hiz: 0.6), .cirpY(oran: 0.3, hiz: 0.5)], korGoz(V(-3.6, -12.4), 3, nur) + korGoz(V(3.6, -12.4), 3, nur) + [Katman(Yol.cokgen(n(-7.6, -16.6, -0.4, -13.4, -0.6, -16.8)), Renk(0x2A0F44)), Katman(Yol.cokgen(n(7.6, -16.6, 0.4, -13.4, 0.6, -16.8)), Renk(0x2A0F44))])
        let gv = Yol.egri(n(-7.6, -8, -8, -4.6, -14.6, -0.6, -16, 5.4, -12, 13.4, -6, 18, -6.6, 21.4, 6.6, 21.4, 6, 18, 12, 13.4, 16, 5.4, 14.6, -0.6, 8, -4.6, 7.6, -8, 0, -6.6), gerginlik: 0.85)
        var g: [Katman] = [hacim(gv, r, 1.6, isik: 0.5)]
        g.append(Katman(Yol.egri(n(-15.6, 3, 0, 6.2, 15.6, 3, 14.6, 9.4, 0, 13, -14.6, 9.4), gerginlik: 0.7), .dogrusal(V(-15, 0), V(15, 6), [(0, altin.acik(0.35)), (0.5, altin), (1, altin.koyu(0.4))]), cizgi: k, kalinlik: 0.9))
        var z: [V] = []; for i in 0...10 { let x = -13.4 + Double(i) * 2.68; z.append(V(x, (i % 2 == 0 ? 5.6 : 10) + 2.8 * (1 - x * x / 190))) }
        g += [kirik(z, Renk(0x8E2F24), 1.7), hat(n(-13.4, 0.4, 0, 3.2, 13.4, 0.4), altin, 1.2, 0.9), hat(n(-9.6, 15.4, 0, 18, 9.6, 15.4), altin, 1.3, 0.9),
              Katman(Yol.egri(n(-12.6, 1.4, -10.4, -1.6, -7.4, -2.4, -9.6, 1)), .beyaz, opaklik: 0.55),
              hacim(Yol.egri(n(-10, -9, 0, -7.4, 10, -9, 9.6, -5.6, 0, -3.8, -9.6, -5.6), gerginlik: 0.8), altin, 1.3)]
        let govde = par(V(0, 20), [.sallan(derece: 2, hiz: 1.6)], g)
        let ct = n(6.6, -2.6, 9, 1.8, 6.4, 5.6, 9.6, 9.6, 7, 13.6)
        let catlak = par(V(0, 20), [.sallan(derece: 2, hiz: 1.6), .yanip(alt: 0.45, hiz: 1.3)], [kirik(ct, Renk(0x8A3CFF), 2.6, isima: (Renk(0xA04CFF), 5)), kirik(ct, Renk(0xF0D0FF), 1)])
        var pe: [Katman] = []
        for x in [-9.2, -7, 7, 9.2] { pe.append(hacim(Yol.uzuv([V(x, -9), V(x * 1.03, -6.4), V(x * 0.99, -3.4)], [2.4, 2.3, 0.6]), mor.acik(0.12), 0.9)) }
        let pence = par(V(0, -9), [.kay(dx: 0, dy: 0.5, hiz: 0.6)], pe)
        let kapak = par(V(7, -17), [.sallan(derece: 6, hiz: 1.6), .kay(dx: 0, dy: 0.8, hiz: 0.6)], [
            hacim(Yol.egri(n(-2.4, -20, -2.6, -22.6, 0, -24, 2.6, -22.6, 2.4, -20)), kizil, 1.2),
            hacim(Yol.egri(n(-11, -16.6, -8.6, -19.6, 0, -21.4, 8.6, -19.6, 11, -16.6, 0, -15), gerginlik: 0.85), r.acik(0.08), 1.5, isik: 0.5), hat(n(-9.4, -17.2, 0, -16.1, 9.4, -17.2), altin, 1.4), hat(n(-6.6, -19.1, -3, -20, 0, -20.2), .beyaz, 1, 0.7)])
        return Resim("testi", [kulplar, ic, gz, govde, catlak, pence, kapak])
    }

    // MARK: Taş Sfenks — turkuaz-altın başlık, taş pençeler, kırık burun
    private static var sfenks: Resim {
        let r = Renk(0xCDB488), k = kenar(r), nur = Renk(0x3FF4E6)
        let kuyruk = par(V(13, -10), [.sallan(derece: 14, hiz: 0.8)], [hacim(Yol.uzuv(n(11, -8, 18, -10, 19.6, -16, 17, -20), [4, 3.6, 3, 2.6]), r.koyu(0.12), 1.2), hacim(Yol.egri(n(15, -19, 16, -23, 19.4, -22, 19.4, -18.4)), turkuaz, 1.1)])
        let govde = par(V(0, 4), [.nefes(oran: 0.015, hiz: 0.6)], [hacim(Yol.egri(n(-15, -10, 0, -14, 15, -10, 21, 0, 21, 11, 14, 17, 0, 15, -14, 17, -21, 11, -21, 0)), r.koyu(0.14), 1.6),
            hat(n(-19, 2, -15.6, -2.4, -11, -2), k, 1, 0.5), hat(n(19, 2, 15.6, -2.4, 11, -2), k, 1, 0.5)])
        // gövde önü: geniş altın gerdanlık
        let gerdan = par([hacim(Yol.egri(n(-12, 4, 12, 4, 10, 13, 0, 17, -10, 13)), turkuaz.koyu(0.1), 1.2), hat(n(-10.4, 9, 0, 13.4, 10.4, 9), altin, 1.8), hat(n(-8, 13.4, 0, 16, 8, 13.4), kizil, 1.6)])
        var pk: [Katman] = [hacim(Yol.egri(n(-20, 7, -14, 5, -8.6, 7, -6.6, 14, -7, 20.6, -13.6, 22.6, -20.6, 20.6, -21.6, 14)), r.acik(0.08), 1.6),
            hat(n(-19.6, 11, -14, 12.4, -8, 11), altin.koyu(0.35), 3), hat(n(-19.6, 10.9, -14, 12.3, -8, 10.9), altin, 1.9)]
        for x in [-16, -11.6] { pk.append(hat([V(x, 16), V(x, 18.6), V(x, 21)], k, 1.1, 0.8)) }
        for x in [-18.4, -13.8, -9.4] { pk.append(Katman(Yol.cokgen([V(x - 1.3, 20.4), V(x + 1.3, 20.4), V(x, 23.4)]), Renk(0xFFF6DC), cizgi: k, kalinlik: 0.7)) }
        let pati = par(V(-14, 8), [.kay(dx: 0, dy: 1, hiz: 0.6)], pk)
        var p2 = pati.ayna; p2.hareket = [.kay(dx: 0, dy: 1, hiz: 0.6, faz: 0.5)]
        // başlık
        let bsl = Yol.egri(n(-9, -20, 0, -22.6, 9, -20, 13.6, -13, 17.6, -2, 16.6, 9, 9, 10.6, -9, 10.6, -16.6, 9, -17.6, -2, -13.6, -13), gerginlik: 0.75)
        var b: [Katman] = [hacim(bsl, altin, 1.6)]
        for i in 0..<5 { let y = -9.4 + Double(i) * 4.4, d = 12.6 + Double(i) * 1.05 + (i > 2 ? -0.4 : 0)
            for s in [-1.0, 1.0] { b.append(Katman(Yol.cokgen([V(s * 7, y - 2.4), V(s * d, y - 0.4), V(s * (d + 0.5), y + 1.9), V(s * 7, y + 0.2)]), .dogrusal(V(-16, y), V(16, y), [(0, turkuaz.acik(0.2)), (1, turkuaz.koyu(0.35))]))) } }
        for x in [-5.6, 0, 5.6] { b.append(hat([V(x, -21 + abs(x) * 0.2), V(x * 1.1, -17), V(x * 1.15, -13)], turkuaz.koyu(0.1), 2)) }
        let yuz = Yol.egri(n(-8.4, -11.6, 0, -13.2, 8.4, -11.6, 9.2, -4, 7, 3.6, 3.4, 7.6, -3.4, 7.6, -7, 3.6, -9.2, -4), gerginlik: 0.9)
        b += [hacim(yuz, r.acik(0.12), 1.4), hat(n(-9, -11.4, 0, -13.2, 9, -11.4), altin.koyu(0.4), 3.2), hat(n(-9, -11.6, 0, -13.4, 9, -11.6), altin.acik(0.2), 1.9),
              // kırık burun, ciddi ağız
              Katman(Yol.cokgen(n(-1.5, -4, 1, -4.4, 2.4, 0.2, 0.4, 1.4, -2.2, 0.6)), r.koyu(0.4), cizgi: k, kalinlik: 0.7),
              hat(n(-4, 4.4, -1.6, 3.4, 0, 4, 1.6, 3.4, 4, 4.4), k, 1.3), Katman(Yol.cokgen(n(-3.4, 4.2, -1.8, 3.8, -2.4, 6.2)), Renk(0xFFFBEA)), Katman(Yol.cokgen(n(3.4, 4.2, 1.8, 3.8, 2.4, 6.2)), Renk(0xFFFBEA)),
              kirik(n(7.4, 2.6, 5, 1, 5.4, -1.4), k, 0.8, 0.7)]
        b += [hacim(Yol.cokgen(n(-2.4, 7.4, 2.4, 7.4, 2.9, 14, 0, 16, -2.9, 14)), altin, 1.1), hat(n(-2.4, 10, 0, 10.7, 2.4, 10), turkuaz.koyu(0.3), 1.2), hat(n(-2.6, 12.8, 0, 13.5, 2.6, 12.8), turkuaz.koyu(0.3), 1.2),
              hacim(Yol.egri(n(-1.5, -12, -3, -16.6, 0, -20, 3, -16.6, 1.5, -12)), altin.acik(0.1), 1), leke(V(0, -16.6), 1.2, 1.6, kizil)]
        let bas = par(V(0, 6), [.sallan(derece: 2.2, hiz: 0.5)], b)
        var ge: [Katman] = []
        for s in [-1.0, 1.0] { ge += [Katman(Yol.egri(n(s * 1.6, -5, s * 4.6, -8, s * 8.6, -7.4, s * 7, -3.6, s * 3.6, -3.4)), Renk(0x23203A)), hat(n(s * 6.8, -4.6, s * 8.4, -3.2, s * 8.2, -1.2), Renk(0x23203A), 1.2)] }
        ge += korGoz(V(-4.8, -5.6), 1.9, nur, bebek: false) + korGoz(V(4.8, -5.6), 1.9, nur, bebek: false) + [hat(n(-8.4, -9.4, -4.6, -9.4, -1.6, -7), k, 1.5), hat(n(8.4, -9.4, 4.6, -9.4, 1.6, -7), k, 1.5)]
        let gz = par(V(0, 6), [.sallan(derece: 2.2, hiz: 0.5)], ge)
        return Resim("sfenks", [kuyruk, govde, gerdan, pati, p2, bas, gz])
    }

    // MARK: Cam Göz — camdan küre, kırık cam kanatlar, bronz kapak
    private static var camgoz: Resim {
        let r = Renk(0x7FE0E8), k = Renk(0x0F4458), iris = Renk(0xFF4FA0)
        func cam(_ p: [V]) -> [Katman] {
            let y = Yol.cokgen(p), (a, b) = y.sinir
            return [Katman(y, .dogrusal(a, b, [(0, Renk(0xF2FFFF)), (0.45, r), (1, Renk(0x2A8FB0))]), cizgi: k, kalinlik: 1.1), Katman(Yol.cokgen([p[0], p[1], (p[0] + p[2]) * 0.5]), .beyaz, opaklik: 0.5)]
        }
        let kn = par(V(-8, -2), [.sallan(derece: 12, hiz: 2.4), .cirpX(oran: 0.25, hiz: 2.4)], cam(n(-7, 2, -14.6, 6.4, -11.6, 8.6, -6, 6)) + cam(n(-7, -1, -16.4, 0, -14, 3.6, -7, 4)) + cam(n(-6, -5, -16, -9.6, -14.6, -2.8, -7, 0)))
        let tepe = par(V(0, -8), [.nefes(oran: 0.06, hiz: 1.2)], cam(n(-6, -8, -7.6, -14, -2, -10)) + cam(n(6, -8, 7.6, -14, 2, -10)) + cam(n(-3, -9, 0, -16.6, 3, -9)))
        let kure = par([Katman(Yol.daire(.sifir, 10.6), .radyal(V(-3, -4), 15, [(0, Renk(0xFFFFFF)), (0.45, Renk(0xDDFBFA)), (0.75, r), (1, Renk(0x2A8FB0))]), cizgi: k, kalinlik: 1.6),
            hat(n(-8.6, 3, -5.6, 7, -1, 9), .beyaz, 1, 0.8), kirik(n(8.6, -4, 6.4, -1, 8.4, 1.6), Renk(0x2A8FB0), 0.8, 0.9)])
        var irK: [Katman] = [Katman(Yol.daire(V(0, 2), 6.4), .radyal(V(0, 3.4), 6.8, [(0, Renk(0xFFE27A)), (0.45, iris), (1, Renk(0x7A1670))]), cizgi: Renk(0x4A0E4A), kalinlik: 1.1, isima: (iris, 4))]
        for i in 0..<8 { let a = V.aci(Double(i) * .pi / 4 + 0.4); irK.append(hat([V(0, 2) + a * 3.4, V(0, 2) + a * 4.6, V(0, 2) + a * 5.6], Renk(0xFFD0E8), 0.7, 0.7)) }
        irK += [Katman(Yol.egri(n(0, -3, 2, 2, 0, 7, -2, 2), gerginlik: 0.8), Renk(0x1E0624)), leke(V(-2.8, -0.6), 1.8, 1.8, .beyaz), leke(V(2.6, 4.8), 0.9, 0.9, .beyaz, 0.85)]
        let ir = par(V(0, 2), [.kay(dx: 1.2, dy: 0.5, hiz: 0.45)], irK)
        let alt = par(V(0, 12), [.cirpY(oran: 0.35, hiz: 0.55)], [hacim(Yol.egri(n(-10.8, 4, -6, 7.6, 0, 8.6, 6, 7.6, 10.8, 4, 8, 10, 0, 12.8, -8, 10), gerginlik: 0.9), bronz, 1.3)])
        let ust = par(V(0, -12), [.cirpY(oran: 0.22, hiz: 0.55)], [hacim(Yol.egri(n(-12, -1.4, -10, -8, -5, -11.6, 0, -12.6, 5, -11.6, 10, -8, 12, -1.4, 6, -2.8, 0, 0.2, -6, -2.8), gerginlik: 0.9), bronz, 1.5),
            hat(n(-10.6, -2.6, -6, -4.4, 0, -1.6, 6, -4.4, 10.6, -2.6), altin, 1.3), hat(n(-7.6, -8, -4, -10.4, 0, -11), altin.acik(0.5), 1.1, 0.9), Katman(Yol.cokgen(n(0, -9.6, 2, -7, 0, -4.4, -2, -7)), turkuaz.acik(0.3), cizgi: Renk(0x5A2E10), kalinlik: 0.8)])
        return Resim("camgoz", [kn, kn.ayna, tepe, kure, ir, alt, ust])
    }

    // MARK: Ayaz Kurdu — buz dikenli yele, açık çene, donmuş nefes
    private static var kurt: Resim {
        let r = Renk(0x7FAEEA), k = Renk(0x162650), kar = Renk(0xF2FAFF), buz = Renk(0x9BEBFF)
        func diken(_ a: Double, _ u: Double, _ w: Double, _ ic: Double = 5) -> [Katman] {
            let m = V(0, -4), d = V.aci(a * derece), q = V(-d.y, d.x), uc = m + d * u, s = m + d * ic
            return [Katman(Yol.cokgen([s + q * w, uc, s - q * w]), .dogrusal(uc, s, [(0, .beyaz), (0.35, buz), (1, Renk(0x3E7FD0))]), cizgi: k, kalinlik: 1.2), Katman(Yol.cokgen([s + q * (w * 0.6), uc, s]), .beyaz, opaklik: 0.4)]
        }
        let kuyruk = par(V(0, -12), [.sallan(derece: 16, hiz: 1.3)], [hacim(Yol.egri(n(-2, -11, -1, -17, 5, -21.4, 12, -20.6, 9, -16.6, 4, -11)), r, 1.3), Katman(Yol.egri(n(6, -20.4, 12, -20.6, 9.4, -17.2)), kar)])
        var y1: [Katman] = [], y2: [Katman] = []
        for (a, u) in [(-160.0, 20.0), (-20, 20), (-128, 19.6), (-52, 19.6), (170, 19), (10, 19), (142, 17.6), (38, 17.6), (-90, 17)] { y1 += diken(a, u, 4.6) }
        for (a, u) in [(-145.0, 16.4), (-35, 16.4), (-108, 16.4), (-72, 16.4), (155, 16), (25, 16), (185, 16), (-5, 16)] { y2 += diken(a, u, 4) }
        let yele1 = par(V(0, -4), [.nefes(oran: 0.045, hiz: 1.3)], y1)
        let yele2 = par(V(0, -4), [.nefes(oran: 0.05, hiz: 1.3, faz: 0.3)], y2)
        var pk = [hacim(Yol.egri(n(-15.6, 6, -11, 5, -8, 8, -7.4, 15, -10.6, 18.6, -15.6, 18, -17.4, 13)), r.koyu(0.12), 1.4), hacim(Yol.egri(n(-17, 14, -12, 12.4, -7.4, 14, -7, 18, -12, 19.8, -17.2, 18)), kar, 1.2, golge: 0.2)]
        for x in [-15.0, -12, -9] { pk.append(Katman(Yol.cokgen([V(x - 1, 18), V(x + 1, 18), V(x, 21)]), buz, cizgi: k, kalinlik: 0.7)) }
        let pati = par(V(-12, 6), [.sallan(derece: 8, hiz: 1.3), .kay(dx: 0, dy: 1.2, hiz: 1.3)], pk)
        var p2 = pati.ayna; p2.hareket = [.sallan(derece: 8, hiz: 1.3, faz: 0.5), .kay(dx: 0, dy: 1.2, hiz: 1.3, faz: 0.5)]
        let cene = par(V(0, 8), [.cirpY(oran: 0.22, hiz: 0.9)], [hacim(Yol.egri(n(-6.4, 7, 6.4, 7, 5.6, 15, 3, 19, 0, 20, -3, 19, -5.6, 15)), r.koyu(0.1), 1.5), Katman(Yol.egri(n(-4.8, 8, 4.8, 8, 4, 14.8, 0, 18, -4, 14.8)), Renk(0x3A0F38)), Katman(Yol.egri(n(-2.4, 12, 2.4, 12, 2.2, 15.6, 0, 17, -2.2, 15.6)), .dogrusal(V(0, 12), V(0, 17), [(0, Renk(0xA8335E)), (1, Renk(0xFF8FA8))])),
            Katman(Yol.cokgen(n(-4.6, 16, -3.8, 12.4, -2.2, 17.2)), kar), Katman(Yol.cokgen(n(4.6, 16, 3.8, 12.4, 2.2, 17.2)), kar)])
        var b: [Katman] = []
        for s in [-1.0, 1.0] { b.append(hacim(Yol.egri(n(s * 3, -11, s * 8.6, -20, s * 11.4, -14, s * 10.6, -6), gerginlik: 0.6), r, 1.4)); b.append(Katman(Yol.egri(n(s * 6, -11.6, s * 8.7, -16.6, s * 9.4, -10.6), gerginlik: 0.5), Renk(0x3E4FA0))) }
        b.append(hacim(Yol.egri(n(0, -13, 7, -12, 11.6, -5, 13, 0.6, 8.4, 3, 6, 6, 5.4, 10.6, 0, 13, -5.4, 10.6, -6, 6, -8.4, 3, -13, 0.6, -11.6, -5, -7, -12), gerginlik: 0.85), r, 1.6))
        // beyaz maske
        b.append(Katman(Yol.egri(n(0, -1, 3, 1, 7.4, 1.4, 11, 0.6, 8, 2.6, 5.4, 5.4, 4.8, 10, 0, 12, -4.8, 10, -5.4, 5.4, -8, 2.6, -11, 0.6, -7.4, 1.4, -3, 1), gerginlik: 0.9), .dogrusal(V(-4, 0), V(4, 12), [(0, .beyaz), (1, Renk(0xBFD8F4))])))
        b += [Katman(Yol.cokgen(n(0, -12, 2.2, -7.6, 0, -2, -2.2, -7.6)), .dogrusal(V(-2, -12), V(2, -2), [(0, .beyaz), (1, buz)]), cizgi: Renk(0x3E5FB0), kalinlik: 0.9),
              Katman(Yol.egri(n(-3.2, 6.6, 0, 5.6, 3.2, 6.6, 1.6, 9.4, 0, 10, -1.6, 9.4)), .radyal(V(-0.8, 6.8), 3.6, [(0, Renk(0x6A78B8)), (0.6, Renk(0x1A2048))])), leke(V(-1, 7), 0.8, 0.5, .beyaz, 0.9),
              Katman(Yol.cokgen(n(-4.8, 10, -2.4, 11.2, -3.8, 14.6)), .beyaz, cizgi: k, kalinlik: 0.7), Katman(Yol.cokgen(n(4.8, 10, 2.4, 11.2, 3.8, 14.6)), .beyaz, cizgi: k, kalinlik: 0.7)]
        for s in [-1.0, 1.0] { b.append(Katman(Yol.egri(n(s * 2.4, -1.4, s * 5, -5, s * 9.4, -6, s * 8.4, -1.6, s * 5, 0)), Renk(0x1C2A5C))) }
        let bas = par(V(0, -4), [.sallan(derece: 4, hiz: 0.65)], b)
        let gz = par(V(0, -4), [.sallan(derece: 4, hiz: 0.65)], korGoz(V(-5.8, -2.8), 2.1, Renk(0x4CF0FF)) + korGoz(V(5.8, -2.8), 2.1, Renk(0x4CF0FF)) + [Katman(Yol.cokgen(n(-10.4, -8, -2, -3.4, -2.8, -5.8, -8, -9)), k), Katman(Yol.cokgen(n(10.4, -8, 2, -3.4, 2.8, -5.8, 8, -9)), k)])
        let nefes = par(V(0, 19), [.nefes(oran: 0.3, hiz: 0.9), .yanip(alt: 0.3, hiz: 0.9)], [(-5.4, 20.6, 2.6), (5.6, 20.8, 2.2), (0.4, 21.6, 1.8)].map { Katman(Yol.yildiz(V($0.0, $0.1), $0.2, $0.2 * 0.38, 4), .beyaz, isima: (Renk(0x5ADCFF), 3)) })
        return Resim("kurt", [kuyruk, yele1, pati, p2, yele2, cene, bas, gz, nefes])
    }

    // MARK: Tuz Yengeci — sırtında pembe kristal bahçesi, koca kıskaçlar
    private static var yengec: Resim {
        let r = Renk(0xF0788C), k = Renk(0x5A1238), tuz = Renk(0xFFD0DC)
        var bc: [Katman] = []
        for (y, u, e) in [(-3.0, 19.0, -8.0), (1.4, 20.6, 0), (5, 18.6, 8)] { bc.append(hacim(Yol.uzuv([V(-9, y), V(-(u - 4), y + e * 0.3 - 2.6), V(-u, y + e * 0.7 + 3)], [4, 3.6, 1.2]), r.koyu(0.12), 1.2)) }
        let bacak = par(V(-9, 1), [.sallan(derece: 9, hiz: 2.2)], bc)
        var b2 = bacak.ayna; b2.hareket = [.sallan(derece: 9, hiz: 2.2, faz: 0.25)]
        func kristal(_ x: Double, _ y: Double, _ h: Double, _ w: Double, _ a: Double, _ c: Renk) -> [Katman] {
            func t(_ q: V) -> V { q.don(a * derece) + V(x, y) }
            let sol = [V(-w, 0), V(-w, -h * 0.68), V(-w * 0.1, -h), V(w * 0.05, 1)].map(t), sag = [V(w * 0.05, 1), V(-w * 0.1, -h), V(w, -h * 0.6), V(w, 0)].map(t), tum = [V(-w, 0), V(-w, -h * 0.68), V(-w * 0.1, -h), V(w, -h * 0.6), V(w, 0)].map(t)
            return [Katman(Yol.cokgen(sol), .dogrusal(sol[1], sol[3], [(0, .beyaz), (1, c)])), Katman(Yol.cokgen(sag), .dogrusal(sag[1], sag[3], [(0, c), (1, c.karis(Renk(0xC23C78), 0.6))])), Katman(cizgi: Yol.cokgen(tum), k, 1.2)]
        }
        let kr = par(V(0, -2), [.nefes(oran: 0.02, hiz: 0.8)], kristal(-10, -3, 9, 2.6, -38, tuz) + kristal(10.4, -3, 8.4, 2.6, 40, tuz) + kristal(-5.4, -4, 12.4, 3, -16, tuz.karis(Renk(0xFF9CC0), 0.3)) + kristal(6, -4, 11, 3, 20, tuz) + kristal(0.4, -3.4, 15, 3.6, 2, tuz.acik(0.2)))
        let kab = Yol.egri(n(-14, 0, -12, -5.4, -5, -8, 5, -8, 12, -5.4, 14, 0, 12, 6.4, 6, 10, -6, 10, -12, 6.4))
        var g: [Katman] = [hacim(kab, r, 1.6, isik: 0.5)]
        for (x, y, q) in [(-8.6, -2.8, 1.7), (-3.4, -5.4, 1.3), (3.6, -5.2, 1.5), (9, -2.4, 1.6), (0, -2.8, 1.1)] { g.append(leke(V(x, y), q, q * 0.8, tuz, 0.85)) }
        g += [hat(n(-11.4, -3.4, -7.6, -6, -3, -7), .beyaz, 1.1, 0.75), Katman(Yol.egri(n(-4.6, 5.6, 0, 6.4, 4.6, 5.6, 3.4, 8.8, 0, 9.4, -3.4, 8.8)), Renk(0x4A0F2E), cizgi: k, kalinlik: 0.9),
              Katman(Yol.cokgen(n(-3.4, 6, -1.4, 6.3, -2.4, 8)), .beyaz), Katman(Yol.cokgen(n(3.4, 6, 1.4, 6.3, 2.4, 8)), .beyaz)]
        let govde = par(V(0, 2), [.kay(dx: 0, dy: 0.6, hiz: 2.2)], g)
        let gz = par(V(0, 2), [.kay(dx: 0, dy: 1, hiz: 2.2, faz: 0.1)], canliGoz(V(-4.6, 0.8), 3.6, Renk(0x26B7C0), cizgi: k) + canliGoz(V(4.6, 0.8), 3.6, Renk(0x26B7C0), cizgi: k) + [hat(n(-9, -3.8, -5, -3.6, -1.4, -0.8), k, 2), hat(n(9, -3.8, 5, -3.6, 1.4, -0.8), k, 2)])
        // kıskaç: kol + sabit çene + oynar çene
        let kolK: [Katman] = [hacim(Yol.uzuv(n(-11, 3, -17, 2, -18.6, 6), [4.4, 4.6, 5]), r.koyu(0.08), 1.3)]
        let dis = [hacim(Yol.egri(n(-18, 3.6, -23, 6, -24, 11.4, -20.6, 17.6, -20.4, 13.4, -18, 11, -14.6, 9.6, -14, 5.4)), r.acik(0.06), 1.5, isik: 0.5), Katman(Yol.egri(n(-22.2, 8.4, -20, 5.8, -17.6, 5.4, -20, 8)), .beyaz, opaklik: 0.6), leke(V(-16.8, 8), 1, 0.9, tuz)]
        let icy = [hacim(Yol.egri(n(-18, 9.4, -14, 8.4, -11.8, 11.6, -13.4, 17, -17.6, 18, -15.6, 15.4, -16, 12.6)), r.koyu(0.05), 1.4)]
        let oynar = par(V(-15.6, 9), [.sallan(derece: 14, hiz: 1.4)], icy), kis = par(V(-12, 3), [.sallan(derece: 3, hiz: 1.1)], kolK + dis)
        return Resim("yengec", [bacak, b2, kr, govde, gz, oynar, oynar.ayna, kis, kis.ayna])
    }

    // MARK: Kor Semenderi — kömür sırt, kor benekler, alevli kuyruk
    private static var semender: Resim {
        let r = Renk(0xFF6428), k = Renk(0x54101A), komur = Renk(0x5A1A24), nur = Renk(0xFFE05A)
        func alev(_ m: V, _ w: Double, _ h: Double) -> [Katman] {
            func f(_ s: Double) -> Yol { Yol.egri([V(0, 2), V(-w * 0.9, -h * 0.12), V(-w * 0.62, -h * 0.5), V(-w * 0.5, -h * 0.8), V(-w * 0.12, -h * 0.62), V(w * 0.16, -h), V(w * 0.42, -h * 0.6), V(w * 0.95, -h * 0.45), V(w * 0.72, -h * 0.02)].map { m + V($0.x * s, $0.y * s) }) }
            return [Katman(f(1), .dogrusal(m, m + V(0, -h), [(0, Renk(0xFF7A1E)), (1, Renk(0xFF2E1E))]), isima: (Renk(0xFF4A1E), 5)), Katman(f(0.7), .dogrusal(m, m + V(0, -h * 0.7), [(0, Renk(0xFFD23A)), (1, Renk(0xFF8A1E))])), Katman(f(0.38), Renk(0xFFF8C8))]
        }
        let al = par(V(5, -13), [.cirpY(oran: 0.18, hiz: 3.1), .sallan(derece: 12, hiz: 1.7)], alev(V(5, -12), 5.6, 10.6))
        let kyP = n(0, -3, -5, -8, -1.6, -12.6, 5, -12)
        let kuyruk = par(V(0, -3), [.sallan(derece: 7, hiz: 1.7, faz: 0.8)], [hacim(Yol.uzuv(kyP, [9, 7, 5, 3]), r, 1.5), hat(n(-2.4, -6, -4.2, -8.4, -2, -11.4), komur, 2.2, 0.9)])
        func bacak(_ p: [V], _ w: [Double], _ h: Hareket) -> Parca {
            let u = p[p.count - 1]; var l = [hacim(Yol.uzuv(p, w), r.koyu(0.1), 1.3)]
            for a in [150.0, 100, 50] { l.insert(hacim(Yol.uzuv([u, u + V.aci(a * derece, 2.6), u + V.aci(a * derece, 4.4)], [2.4, 2.1, 2.3]), nur.karis(r, 0.35), 1), at: 0) }
            return par(p[0], [h], l) }
        let ab = bacak(n(-5, 0, -11.6, -3.4, -13.4, -0.4), [5, 4.4, 3.4], .sallan(derece: 13, hiz: 1.7))
        var ab2 = ab.ayna; ab2.hareket = [.sallan(derece: 13, hiz: 1.7)]
        let ob = bacak(n(-6, 7, -12.6, 7, -14, 12), [5.4, 4.8, 3.6], .sallan(derece: 14, hiz: 1.7, faz: 0.5))
        var ob2 = ob.ayna; ob2.hareket = [.sallan(derece: 14, hiz: 1.7, faz: 0.5)]
        var g: [Katman] = [hacim(Yol.egri(n(-4.6, -5, 0, -6.4, 4.6, -5, 7.6, 1, 7.4, 8, 4, 12, -4, 12, -7.4, 8, -7.6, 1)), r, 1.5),
            Katman(Yol.egri(n(-2.6, -5.4, 2.6, -5.4, 5, 0, 4.4, 8, -4.4, 8, -5, 0)), .dogrusal(V(-3, -5), V(3, 8), [(0, komur.acik(0.12)), (1, komur.koyu(0.2))]))]
        for (x, y, q) in [(0.0, -2.6, 1.7), (-2.4, 1.2, 1.5), (2.4, 1.6, 1.5), (0, 4.4, 1.6)] { g.append(Katman(Yol.elips(V(x, y), q, q * 1.15), .radyal(V(x, y), q * 1.2, [(0, Renk(0xFFFBD0)), (0.6, nur), (1, Renk(0xFF9A2A))]), isima: (Renk(0xFF8A1E), 3))) }
        let govde = par(V(0, 4), [.sallan(derece: 5, hiz: 1.7, faz: 0.25)], g)
        // baş: geniş, sırıtkan
        let bs = Yol.egri(n(-6, 6, 0, 4.6, 6, 6, 11.4, 10.6, 11, 16.4, 6, 20.6, 0, 22, -6, 20.6, -11, 16.4, -11.4, 10.6))
        var b: [Katman] = []
        for (x, y, w) in [(-9.4, 6.4, -1.0), (9.4, 6.4, 1.0)] { b.append(Katman(Yol.egri([V(x - w * 4, y + 1), V(x + w * 1, y - 5), V(x + w * 1.6, y), V(x + w * 5, y + 0.6), V(x + w * 2, y + 6)], gerginlik: 0.6), .dogrusal(V(x, y - 5), V(x - w * 3, y + 5), [(0, nur), (1, Renk(0xFF3A1E))]), cizgi: k, kalinlik: 1.1)) }
        b += [hacim(bs, r, 1.6, isik: 0.5), Katman(Yol.egri(n(-3.4, 5.6, 3.4, 5.6, 2, 10.6, 0, 13, -2, 10.6)), komur), Katman(Yol.elips(V(0, 8.6), 1.3, 1.9), nur, isima: (Renk(0xFF8A1E), 3)),
              Katman(Yol.egri(n(-8.6, 15.6, -4, 17.6, 0, 18, 4, 17.6, 8.6, 15.6, 5, 19.6, 0, 20.8, -5, 19.6)), .dogrusal(V(0, 16), V(0, 21), [(0, Renk(0x54101A)), (1, Renk(0xFFB02E))]), cizgi: k, kalinlik: 1),
              leke(V(-1.6, 15), 0.6, 0.5, k), leke(V(1.6, 15), 0.6, 0.5, k)]
        for x in [-5.6, 5.6] { b.append(Katman(Yol.cokgen([V(x - 1.2, 17), V(x + 1.2, 17.4), V(x, 19.6)]), .beyaz)) }
        let bas = par(V(0, 7), [.sallan(derece: 6, hiz: 1.7, faz: 0.6)], b)
        let gz = par(V(0, 7), [.sallan(derece: 6, hiz: 1.7, faz: 0.6)], [leke(V(-6.4, 11.8), 4.4, 4.3, k), leke(V(6.4, 11.8), 4.4, 4.3, k)] + korGoz(V(-6.4, 11.8), 3.4, Renk(0xFFD02E)) + korGoz(V(6.4, 11.8), 3.4, Renk(0xFFD02E)) + [hat(n(-10.6, 8, -6.4, 8, -2.6, 10.8), k, 1.8), hat(n(10.6, 8, 6.4, 8, 2.6, 10.8), k, 1.8)])
        return Resim("semender", [al, kuyruk, ab, ab2, ob, ob2, govde, bas, gz])
    }

    // MARK: Fırtına Ruhu — mor bulut, şimşek boynuz, çıtırdayan eller
    private static var ruh: Resim {
        let r = Renk(0x9A6CF5), k = Renk(0x2A1160), el = Renk(0xBFF4FF), mavi = Renk(0x5AC8FF)
        func bolt(_ p: [V], _ w: Double) -> [Katman] { [kirik(p, mavi, w + 1.1, isima: (Renk(0x7A8CFF), 5)), kirik(p, Renk(0xF6FFFF), w * 0.7)] }
        // hortum kuyruk: üst üste daralan halkalar
        func halka(_ y: Double, _ w: Double, _ f: Double, _ c: Renk) -> Parca {
            par(V(0, y), [.kay(dx: 1.5, dy: 0, hiz: 1.3, faz: f)], [hacim(Yol.elips(V(0, y), w, 2.9), c, 1.3), hat(n(-w * 0.72, y - 0.5, -w * 0.2, y + 1, w * 0.4, y + 0.8), Renk(0xE6D8FF), 1, 0.7)]) }
        let hr = [halka(17, 2.9, 0.3, r.koyu(0.05)), halka(13.8, 5, 0.18, r.koyu(0.18)), halka(10.4, 7.6, 0.06, r.koyu(0.08))]
        let hale = par(V(0, 1), [.nefes(oran: 0.08, hiz: 1.1), .yanip(alt: 0.5, hiz: 1.1)], isik: true, [Katman(Yol.daire(V(0, 1), 16), .radyal(V(0, 1), 16, [(0, Renk(0x9A6CFF, 0.55)), (0.6, Renk(0x7A4CFF, 0.3)), (1, Renk(0x7A4CFF, 0))]))])
        var by: [Katman] = []
        for s in [-1.0, 1.0] { by.append(Katman(Yol.cokgen(n(s * 4, -6, s * 8.6, -12, s * 7.2, -12.4, s * 13.4, -18, s * 11, -12.4, s * 12.8, -12, s * 8.6, -4)), .dogrusal(V(s * 13, -18), V(s * 6, -5), [(0, .beyaz), (0.5, Renk(0xFFE86A)), (1, Renk(0xFFA62A))]), cizgi: k, kalinlik: 1.2)) }
        let boynuz = par(V(0, -7), [.nefes(oran: 0.05, hiz: 2)], by.map { $0.kaydir(V(0, -2)) })
        let gvY = Yol.egri(n(-3.6, -12.4, 1, -14, 5, -12, 8.6, -11.6, 11.6, -8, 11.4, -5, 14.2, -1.6, 13.4, 3, 10.4, 5, 9, 8.6, 4.6, 9.4, 1, 11, -3.4, 9.6, -7.8, 9.4, -10, 5.6, -13.8, 3.8, -14.2, -1, -11.6, -4.4, -11.8, -8.6, -7.6, -11.4))
        let gv = par(V(0, 0), [.nefes(oran: 0.035, hiz: 1.1)], [hacim(gvY, r, 1.5, isik: 0.55), hat(n(-10, -5.6, -9.4, -8, -6.6, -9.2), .beyaz, 1.4, 0.7), hat(n(-2.6, -10.6, 0.8, -12, 3.6, -10.6), .beyaz, 1.1, 0.5), hat(n(12, -1, 11.6, 2, 9, 3), k, 0.9, 0.4), hat(n(-12, 1.6, -9.6, 3.4, -8.4, 2.6), k, 0.9, 0.35),
            Katman(Yol.cokgen(n(-6, 4, -3.4, 5.4, -1.4, 4.2, 0.6, 5.8, 2.8, 4.2, 6, 4, 4, 8.4, 2, 7.2, 0, 9.4, -2, 7.4, -4, 8.6)), .dogrusal(V(0, 4), V(0, 9), [(0, Renk(0x1A0838)), (1, Renk(0x2C1470))]), cizgi: mavi, kalinlik: 0.8)])
        let gz = par(V(0, -0.6), [.nefes(oran: 0.05, hiz: 1.1), .yanip(alt: 0.8, hiz: 3)], [Katman(Yol.egri(n(-9, -4, -5, -3.4, -1.2, 0, -3.4, 3, -7.4, 2.4), gerginlik: 0.8), .radyal(V(-5, 0), 5, [(0, .beyaz), (0.5, el), (1, mavi)]), cizgi: k, kalinlik: 1.1, isima: (mavi, 4)),
            Katman(Yol.egri(n(9, -4, 5, -3.4, 1.2, 0, 3.4, 3, 7.4, 2.4), gerginlik: 0.8), .radyal(V(5, 0), 5, [(0, .beyaz), (0.5, el), (1, mavi)]), cizgi: k, kalinlik: 1.1, isima: (mavi, 4)), leke(V(-4.4, 0.4), 1.1, 1.6, k), leke(V(4.4, 0.4), 1.1, 1.6, k)])
        let elP = par(V(-11, 4), [.kay(dx: 0.8, dy: 1.6, hiz: 1.1)], [hacim(Yol.egri(n(-17, 6, -14.6, 3.4, -11.4, 4.6, -10.8, 8, -11.6, 11.4, -13, 9.6, -14.4, 12, -15.4, 9.4, -17.4, 9.8)), r.acik(0.15), 1.3)])
        var e2 = elP.ayna; e2.hareket = [.kay(dx: -0.8, dy: 1.6, hiz: 1.1, faz: 0.4)]
        let s1 = par(V(0, 2), [.yanip(alt: 0, hiz: 3.7)], bolt(n(-14, 11, -11, 13.4, -9.4, 11.8, -5.6, 16.4), 1) + bolt(n(12, -8, 14.4, -4.6, 12.6, -2.6, 16, 1), 1))
        let s2 = par(V(0, 2), [.yanip(alt: 0, hiz: 2.9, faz: 0.5)], bolt(n(14, 11, 11.4, 14, 9.4, 12.6, 5.6, 17), 1) + bolt(n(-12, -9, -15, -5.4, -13, -3.4, -16.4, 0.6), 1))
        return Resim("ruh", [hale] + hr + [boynuz, gv, gz, elP, e2, s1, s2])
    }
}
