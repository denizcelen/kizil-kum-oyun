import Foundation

// Bölge tuzakları. al = sıradan hal, ek = ikinci hal (patlamak üzere, açılmış, fışkıran, gölge).

fileprivate func nk(_ s: [Double]) -> [V] { stride(from: 0, to: s.count - 1, by: 2).map { V(s[$0], s[$0 + 1]) } }
fileprivate func kose(_ s: Double...) -> Yol { Yol.cokgen(nk(s)) }
fileprivate func yum(_ s: Double...) -> Yol { Yol.egri(nk(s)) }
fileprivate func hat(_ s: Double...) -> Yol { Yol.egri(nk(s), kapali: false) }
fileprivate func kirik(_ s: Double...) -> Yol { Yol.cokgen(nk(s), kapali: false) }
fileprivate func hacim(_ y: Yol, _ r: Renk, _ k: Double = 1.5, acik: Double = 0.45, koyu: Double = 0.5) -> Katman {
    let (a, b) = y.sinir
    return Katman(y, .dogrusal(a, b, [(0, r.acik(acik)), (0.45, r), (1, r.koyu(koyu))]), cizgi: r.koyu(0.8), kalinlik: k)
}
fileprivate func kure(_ m: V, _ r: Double, _ c: Renk, _ k: Double = 1.5) -> Katman {
    Katman(Yol.daire(m, r), .radyal(m + V(-r * 0.35, -r * 0.4), r * 1.5, [(0, c.acik(0.6)), (0.4, c), (1, c.koyu(0.65))]), cizgi: c.koyu(0.8), kalinlik: k)
}
fileprivate func isikli(_ m: V, _ r: Double, _ c: Renk, _ a: Double) -> Katman { Katman(Yol.daire(m, r), .radyal(m, r, [(0, c.saydam(a)), (0.5, c.saydam(a * 0.45)), (1, c.saydam(0))])) }
fileprivate func yerGolge(_ m: V, _ rx: Double, _ ry: Double) -> [Katman] { (0..<4).map { let q = 1 - Double($0) * 0.13; return Katman(Yol.elips(m, rx * q, ry * q), Renk(0x1A0810, 0.13)) } }
fileprivate func cihar(_ m: V, _ b: Double, _ r: Renk = .beyaz) -> Katman { Katman(Yol.yildiz(m, b, b * 0.24, 4), r) }

fileprivate let altinR = Renk(0xF5B52E), turkuaz = Renk(0x2FC9C4), kizil = Renk(0xD8402E), bronz = Renk(0xB9753A)

enum TuzakResim {
    static func al(_ t: Tuzak) -> Resim { var r = tuzakCiz(t); r.gorsel = "t_" + t.rawValue; return r }
    private static func tuzakCiz(_ t: Tuzak) -> Resim {
        switch t {
        case .goktasi: return goktasi()
        case .mayin: return mayin(sicak: false)
        case .cit: return dikilitas()
        case .sahte:
            // gerçek sandıktan farkı: kızıl mücevher, ışıltı yok, ara sıra kıpırdanma
            let p = EsyaResim.sandikParca(mucevher: Renk(0xFF3B2F))
            var k = p[1]; k.hareket = [.kay(dx: 0, dy: -0.7, hiz: 0.8)]
            return Resim(t.rawValue, [Parca(yerGolge(V(0, 18), 24, 5)), Parca([Katman(Yol.kutu(V(0, -4), 36, 6), Renk(0x2A0610))]), p[0], k])
        case .girdap: return girdap()
        case .hortum: return hortum()
        case .ayaz: return ayaz()
        case .kaya: return kaya()
        case .gayzer: return gayzer()
        case .zehir: return zehir()
        }
    }
    static func ek(_ t: Tuzak) -> Resim? {
        switch t {
        case .goktasi: return golge()
        case .mayin: return mayin(sicak: true)
        case .sahte: return canavar()
        case .gayzer: return sutun()
        default: return nil
        }
    }

    // MARK: göktaşı
    private static func goktasi() -> Resim {
        let dis = yum(0, 17.6, -12, 13.6, -17.4, 3, -15.4, -8, -13.6, -18, -9, -14, -7.6, -28, -2, -20, 2.6, -39, 5.4, -22, 10.6, -29, 11.6, -14, 15.6, -18, 16.4, -6, 17.4, 3, 12, 13.6)
        let ic = yum(0, 15.4, -10.6, 10, -13.6, 1, -10.6, -9, -7, -11, -4.6, -19, -0.6, -14, 2.4, -27, 5, -15, 8.4, -19, 10, -9, 13.6, 1, 10.6, 10)
        let r = Renk(0x6E4038), tas = kose(-10.6, -4.6, -5.4, -10.4, 3.4, -11, 10, -6, 12.4, 2, 8.6, 9.6, 1, 12.6, -7.6, 10.4, -12, 3.4)
        var k = [Katman(tas, .radyal(V(-3, -1), 17, [(0, r.acik(0.3)), (0.5, r), (1, r.koyu(0.7))]), cizgi: Renk(0x2A0A10), kalinlik: 1.8)]
        for y in [kirik(-10, 3.6, -5, 1.4, -2.4, 5.4, 2, 4, 4.4, 9), kirik(-2.4, 5.4, -4.6, 9.6), kirik(2, 4, 5, -1.4, 10.6, -0.8), kirik(5, -1.4, 2.4, -6.6)] { k.append(Katman(cizgi: y, Renk(0xFF8A1E), 1.7, isima: (Renk(0xFF4A00), 3))) }
        k.append(Katman(yum(-6.8, -6, -2.6, -7.6, -1, -5, -4.6, -3), r.koyu(0.5))); k.append(Katman(cizgi: kirik(-9.4, -4.2, -4.8, -9), Renk(0xFFD0A8), 1.3, opaklik: 0.8))
        k.append(Katman(cizgi: hat(-8.6, 9, 0, 12.2, 8, 8.8), Renk(0xFFE79A), 1.8, isima: (Renk(0xFF7A1E), 4)))
        return Resim("goktasi", [Parca([isikli(V(0, 1), 22, Renk(0xFF6A1E), 0.5)], isik: true),
            Parca(V(0, 6), hareket: [.cirpX(oran: 0.09, hiz: 5), .cirpY(oran: 0.08, hiz: 4)], [
                Katman(dis.tasi(V(0, -6)), .dogrusal(V(0, -44), V(0, 12), [(0, Renk(0xFF5A1E, 0.75)), (0.45, Renk(0xF23A1A)), (1, Renk(0xC01E1A))]), cizgi: Renk(0x5A0A12), kalinlik: 1.5),
                Katman(ic.tasi(V(0, -6)), .dogrusal(V(0, -32), V(0, 8), [(0, Renk(0xFFC43A)), (1, Renk(0xFF8A1E))]))]),
            Parca(k),
            Parca(V(0, -20), hareket: [.kay(dx: 1.6, dy: -4, hiz: 2.6), .yanip(alt: 0.3, hiz: 3)], isik: true, [Katman(Yol.daire(V(-6, -4), 1.5), Renk(0xFFD25A)), Katman(Yol.daire(V(7, -7), 1.2), Renk(0xFFD25A)), Katman(Yol.daire(V(1, 0), 1.6), Renk(0xFFF3B0))])])
    }
    /// Düşeceği yer: koyu gölge + daralan kızıl halka
    private static func golge() -> Resim {
        let k = Renk(0xFF3A22)
        var c: [Katman] = [Katman(cizgi: Yol.daire(.sifir, 26.4), Renk(0x4A0612), 4.4, opaklik: 0.6)]
        for i in 0..<8 { let a = Double(i) * 45 * derece; c.append(Katman(cizgi: Yol.egri((0...4).map { V.aci(a + Double($0) * 0.13, 26.4) }, kapali: false), k, 2.8)) }
        for i in 0..<4 { let a = (45 + Double(i) * 90) * derece; c.append(Katman(Yol.cokgen([V.aci(a, 15.4), V.aci(a - 0.16, 23), V.aci(a + 0.16, 23)]), Renk(0xFFB03A), cizgi: Renk(0x4A0612), kalinlik: 1)) }
        return Resim("goktasiGolge", [Parca([Katman(Yol.daire(.sifir, 26), .radyal(.sifir, 26, [(0, Renk(0x1A0408, 0.8)), (0.5, Renk(0x2A0608, 0.55)), (1, Renk(0x7A1410, 0.18))]))], hareket: [.nefes(oran: 0.06, hiz: 1.8)]),
            Parca(c, hareket: [.don(derece: 50), .yanip(alt: 0.55, hiz: 3)])])
    }

    // MARK: mayın
    private static func mayin(sicak: Bool) -> Resim {
        let g = sicak ? Renk(0xC8402A) : bronz
        var diken: [Katman] = []
        for i in 0..<8 { let a = (Double(i) * 45 + 22.5) * derece; diken.append(hacim(Yol.cokgen([V.aci(a - 0.3, 9.6), V.aci(a, 14.8), V.aci(a + 0.3, 9.6)]), sicak ? Renk(0xFFB03A) : Renk(0xC8B79A), 1.2)) }
        var l = [Katman(Yol.daire(.sifir, 11.2), .radyal(V(-4, -4.6), 18, [(0, g.acik(0.55)), (0.4, g), (1, g.koyu(0.7))]), cizgi: g.koyu(0.82), kalinlik: 1.7), Katman(cizgi: Yol.daire(.sifir, 8.8), g.koyu(0.6), 1.2)]
        for i in 0..<8 { l.append(Katman(Yol.daire(V.aci(Double(i) * 45 * derece, 8.8), 1), altinR.acik(0.3))) }
        l.append(Katman(cizgi: hat(-9.4, -3, -7.2, -6.8, -3, -9.4), .beyaz, 1.3, opaklik: 0.7))
        let c = sicak ? Renk(0xFF2A1A) : turkuaz
        let goz = [Katman(Yol.daire(.sifir, 5.6), .radyal(V(-1.4, -1.6), 7.4, [(0, sicak ? Renk(0xFFF6C8) : c.acik(0.7)), (0.4, c), (1, c.koyu(0.55))]), cizgi: Renk(0x2A0A14), kalinlik: 1.5), Katman(yum(0, -4.4, 1.3, 0, 0, 4.4, -1.3, 0), Renk(0x1E0610)), Katman(Yol.daire(V(-2, -2.2), 1.1), .beyaz)]
        var p = [Parca(yerGolge(V(1, 2), 16, 14.6)), Parca(diken + l)]
        if sicak {
            p.insert(Parca([isikli(.sifir, 25, Renk(0xFF1E10), 0.8)], hareket: [.yanip(alt: 0.05, hiz: 4), .nefes(oran: 0.15, hiz: 4)], isik: true), at: 1)
            p.append(Parca(goz, hareket: [.nefes(oran: 0.16, hiz: 4)]))
            p.append(Parca([isikli(.sifir, 13, Renk(0xFF4A2A), 0.4)], hareket: [.yanip(alt: 0, hiz: 4)], isik: true))
        } else { p.append(Parca(goz, hareket: [.nefes(oran: 0.05, hiz: 0.8)])) }
        return Resim(sicak ? "mayinSicak" : "mayin", p)
    }

    // MARK: güneş çiti (tek dikilitaş). Işın (0,-21)'deki güneş küresinden çıkar.
    private static func dikilitas() -> Resim {
        let t = Renk(0xD9A869)
        var l: [Katman] = [hacim(Yol.kutu(V(0, 25.4), 27, 8, kose: 1.6), t.koyu(0.15), 1.6), hacim(Yol.kutu(V(0, 20), 21, 6, kose: 1.4), t, 1.5)]
        l.append(Katman(kose(-7.6, 17.4, -5.4, -11, 1.6, -11, 2.2, 17.4), .dogrusal(V(-7, 0), V(2, 4), [(0, t.acik(0.55)), (1, t)]), cizgi: t.koyu(0.8), kalinlik: 1.6))
        l.append(Katman(kose(2.2, 17.4, 1.6, -11, 5.4, -11, 7.6, 17.4), t.koyu(0.45), cizgi: t.koyu(0.8), kalinlik: 1.4))
        // oyma işaretler: göz, dalga, üçgen
        l.append(Katman(yum(-5, -5, -2.2, -7, 0.6, -5, -2.2, -3.4), Renk(0x1B8F93), cizgi: t.koyu(0.75), kalinlik: 0.9)); l.append(Katman(Yol.daire(V(-2.2, -5.2), 1), Renk(0x2A1010)))
        l.append(Katman(cizgi: kirik(-5.2, 2, -3.8, 0.2, -2.4, 2, -1, 0.2, 0.6, 2), kizil, 1.4)); l.append(Katman(kose(-2.4, 5.4, 0.2, 9.6, -5.2, 9.6), Renk(0x1B8F93), cizgi: t.koyu(0.75), kalinlik: 0.8)); l.append(Katman(cizgi: kirik(-5.6, 13, 1, 13), kizil, 1.4))
        l.append(hacim(Yol.kutu(V(0, -12.4), 14.4, 4.4, kose: 1.2), altinR, 1.4))
        var isin: [Katman] = []
        for i in 0..<8 { let a = Double(i) * 45 * derece; isin.append(Katman(Yol.cokgen([V.aci(a - 0.3, 5.8), V.aci(a, 9.4), V.aci(a + 0.3, 5.8)]), Renk(0xFFB52E), cizgi: Renk(0x7A2A08), kalinlik: 0.9)) }
        return Resim("cit", [Parca(yerGolge(V(1, 27), 17, 4.6)), Parca(l),
            Parca(V(0, -21), hareket: [.yanip(alt: 0.55, hiz: 1.4), .nefes(oran: 0.1, hiz: 1.4)], isik: true, [isikli(.sifir, 17, Renk(0xFFA52E), 0.9)]),
            Parca(V(0, -21), hareket: [.don(derece: 45)], isin),
            Parca(V(0, -21), hareket: [.nefes(oran: 0.06, hiz: 1.4)], [Katman(Yol.daire(.sifir, 5.8), .radyal(V(-1.4, -1.6), 8, [(0, .beyaz), (0.35, Renk(0xFFE36A)), (1, Renk(0xF07A1E))]), cizgi: Renk(0x7A2A08), kalinlik: 1.4)])])
    }

    // MARK: sahte sandığın gerçek yüzü (aşağı, oyuncuya bakar)
    private static func canavar() -> Resim {
        let ah = Renk(0x8E3226), dis = Renk(0xFFF4DA)
        // açık ağız boşluğu
        let agiz = Parca([Katman(yum(-19, -13, 0, -17, 19, -13, 20, 0, 18, 9, 0, 11, -18, 9, -20, 0), .radyal(V(0, -2), 21, [(0, Renk(0xB01A2A)), (0.55, Renk(0x5A0A1C)), (1, Renk(0x22040E))]), cizgi: Renk(0x22040E), kalinlik: 1.8)])
        // alt çene = sandık gövdesi
        var a: [Katman] = []
        for i in 0..<6 { let x = -15 + Double(i) * 6; a.append(hacim(Yol.egri(nk([x - 2.9, 7, x - 1.6, 1, x, -3.4 - (i % 5 == 0 ? 2.4 : 0), x + 1.6, 1, x + 2.9, 7]), gerginlik: 0.5), dis, 1.2, koyu: 0.25)) }
        a.append(hacim(kose(-21, 5, 21, 5, 19, 21, -19, 21), ah, 1.8, acik: 0.25, koyu: 0.6))
        for x in [-7.0, 0, 7] { a.append(Katman(cizgi: kirik(x, 10, x * 0.95, 20), ah.koyu(0.55), 1.1)) }
        for s in [-1.0, 1] { a.append(hacim(kose(21 * s, 5, 14 * s, 5, 13 * s, 21, 19 * s, 21), altinR, 1.3)); a.append(Katman(Yol.daire(V(16.8 * s, 14), 1.6), Renk(0xFF3B2F), cizgi: Renk(0x5A2F08), kalinlik: 0.8)) }
        a.append(hacim(Yol.kutu(V(0, 7), 45, 5.4, kose: 1.6), altinR, 1.5))
        // dil
        let dl = Renk(0xF0506A)
        let dil = Parca(V(0, 1), hareket: [.sallan(derece: 8, hiz: 1.3), .cirpY(oran: 0.12, hiz: 2)], [hacim(yum(-6, 0, 0, -3, 6, 0, 6.6, 9, 5, 18, 0.6, 23, -3.6, 18, -5.4, 9), dl, 1.5), Katman(cizgi: hat(0, 2, 0.8, 10, 0.6, 18), dl.koyu(0.45), 1.4), Katman(cizgi: hat(-3.6, 3, -3.8, 9, -2.8, 14), .beyaz, 1.2, opaklik: 0.6)])
        // kapak = üst çene
        var k: [Katman] = []
        for i in 0..<7 { let x = -16.8 + Double(i) * 5.6, u = i == 1 || i == 5 ? 9.6 : 5.6; k.append(hacim(Yol.egri(nk([x - 2.8, 0, x - 1.6, u * 0.6, x, u + 1.4, x + 1.6, u * 0.6, x + 2.8, 0]), gerginlik: 0.5), dis, 1.2, koyu: 0.25)) }
        k.append(hacim(Yol.egri(nk([-21.4, 0, -21.8, -5, -18.6, -10.6, -10, -13.4, 0, -14.2, 10, -13.4, 18.6, -10.6, 21.8, -5, 21.4, 0]), gerginlik: 0.7), ah.acik(0.08), 1.8))
        for s in [-1.0, 1] { k.append(hacim(Yol.egri(nk([21 * s, 0, 21.4 * s, -5, 18.4 * s, -10.6, 15.4 * s, -12, 15.8 * s, -5, 15.6 * s, 0]), gerginlik: 0.6), altinR, 1.3)) }
        k.append(hacim(Yol.kutu(V(0, -0.4), 46, 5, kose: 1.6), altinR, 1.5))
        for s in [-1.0, 1] {
            k.append(Katman(Yol.elips(V(7.6 * s, -8.4), 5, 4.6), .radyal(V(7.6 * s - 1, -9.4), 6.4, [(0, Renk(0xFFFBD0)), (0.5, Renk(0xFFD21E)), (1, Renk(0xFF7A1E))]), cizgi: Renk(0x3A0A10), kalinlik: 1.6, isima: (Renk(0xFFB01E), 4)))
            k.append(Katman(Yol.elips(V(7 * s, -7.6), 1.2, 3), Renk(0x2A0610)))
            k.append(hacim(yum(1.6 * s, -9.6, 7 * s, -13, 14.6 * s, -17, 13.4 * s, -11.8, 7.6 * s, -9.8), ah.koyu(0.35), 1.3))
        }
        return Resim("sahteAcik", [Parca(yerGolge(V(0, 20), 26, 6)), agiz, dil, Parca(V(0, 0), hareket: [.kay(dx: 0, dy: 1.2, hiz: 2.2)], a), Parca(V(0, -13), hareket: [.kay(dx: 0, dy: -1.6, hiz: 2.2), .sallan(derece: 2.5, hiz: 1.1)], k)])
            .sirala([0, 1, 3, 2, 4])
    }

    // MARK: yutan kum
    private static func girdap() -> Resim {
        let k = Renk(0xD9A052)
        func kollar(_ n: Int, _ r0: Double, _ r1: Double, _ tur: Double, _ kal: Double, _ c: Renk, _ op: Double) -> [Katman] {
            (0..<n).map { i in
                let b = Double(i) / Double(n) * 2 * .pi
                let h = (0...12).map { j -> V in let t = Double(j) / 12; return V.aci(b + t * tur, r1 + (r0 - r1) * pow(t, 0.8)) }
                return Katman(Yol.uzuv(h, (0...12).map { j in let t = Double(j) / 12; return kal * sin(.pi * min(1, t * 0.92 + 0.06)) * (1.15 - t * 0.6) }), c, opaklik: op)
            }
        }
        return Resim("girdap", [
            Parca([Katman(Yol.daire(.sifir, 64), .radyal(.sifir, 64, [(0, Renk(0x1E0A0C)), (0.2, Renk(0x4A2214)), (0.5, Renk(0x9A5E2C, 0.95)), (0.78, k.saydam(0.75)), (0.92, k.acik(0.35).saydam(0.5)), (1, k.acik(0.3).saydam(0))]))]),
            Parca(kollar(6, 9, 60, 3.6, 13, Renk(0x6E3A1C), 0.65), hareket: [.don(derece: 70)]),
            Parca(kollar(6, 10, 61, 3.4, 6.5, Renk(0xFFE0A0), 0.8), hareket: [.don(derece: 95)]),
            Parca([Katman(Yol.daire(.sifir, 17), .radyal(.sifir, 17, [(0, Renk(0x0E0408)), (0.62, Renk(0x1E0A0C)), (1, Renk(0x3A1810, 0))])), Katman(cizgi: Yol.daire(.sifir, 60), Renk(0xFFE9B8), 1.6, opaklik: 0.35)], hareket: [.nefes(oran: 0.05, hiz: 0.8)]),
            Parca([V(-38, 14), V(22, -40), V(44, 18), V(-12, 46), V(-28, -30)].enumerated().map { i, m in hacim(kose(-3, -1.6, 0, -3.2, 3.2, -0.8, 1.8, 2.8, -2.4, 2.2).tasi(m, don: Double(i) * 50), Renk(0x9A6A42), 1) }, hareket: [.don(derece: 80)])])
    }

    // MARK: hortum
    private static func hortum() -> Resim {
        let k = Renk(0xDDAE6C)
        // (y, yarıçap x, yarıçap y): tepeden tabana daralan halkalar
        let h: [(Double, Double, Double)] = [(33, 7, 3), (21, 11, 4.4), (8, 16, 6), (-6, 22.5, 7.6), (-21, 30, 9.4), (-36, 37, 11.4)]
        var p: [Parca] = [Parca([Katman(Yol.elips(V(0, 42), 25, 7), .radyal(V(0, 42), 25, [(0, k.koyu(0.35).saydam(0.75)), (1, k.saydam(0))])), Katman(Yol.elips(V(-14, 42), 7, 4), k.acik(0.3), opaklik: 0.55), Katman(Yol.elips(V(14, 43), 8, 4), k.acik(0.2), opaklik: 0.5)], hareket: [.cirpX(oran: 0.2, hiz: 1.6)])]
        for (i, (y, rx, ry)) in h.enumerated() {
            let alt = i == 0 ? 3.0 : h[i - 1].1, d = 13.5
            // dilim: üst elips + aşağıya daralan etek
            let etek = Yol.egri([V(-rx, 0), V(-(rx + alt) / 2 - 0.6, d * 0.55), V(-alt * 0.8, d), V(0, d + ry * 0.55), V(alt * 0.8, d), V((rx + alt) / 2 + 0.6, d * 0.55), V(rx, 0), V(0, -ry)])
            var l = [Katman(etek, .dogrusal(V(-rx, 0), V(rx, 5), [(0, k.koyu(0.25)), (0.22, k.acik(0.6)), (0.55, k), (1, k.koyu(0.55))]), cizgi: k.koyu(0.68), kalinlik: 1.5)]
            l.append(Katman(cizgi: Yol.egri([V(-rx * 0.86, 3.6), V(-rx * 0.3, ry + 3.4), V(rx * 0.35, ry + 3), V(rx * 0.8, 3.4)], kapali: false), k.acik(0.75), 1.7, opaklik: 0.8))
            l.append(Katman(cizgi: Yol.egri([V(-rx * 0.5, ry + 5.4), V(0, ry + 7.4), V(rx * 0.5, ry + 5.4)], kapali: false), k.koyu(0.5), 1.4, opaklik: 0.7))
            l.append(Katman(Yol.elips(.sifir, rx, ry), .dogrusal(V(-rx, 0), V(rx, 0), [(0, k.koyu(0.62)), (0.6, k.koyu(0.4)), (1, k.koyu(0.15))]), cizgi: k.acik(0.55), kalinlik: 1.5))
            if i == h.count - 1 { l += [Katman(Yol.elips(V(1, 1), rx * 0.66, ry * 0.62), k.koyu(0.66)), Katman(cizgi: Yol.egri([V(-rx * 0.62, 2.6), V(-rx * 0.1, 6), V(rx * 0.5, 4)], kapali: false), k.acik(0.4), 1.5, opaklik: 0.6), Katman(Yol.elips(V(2, 1.6), rx * 0.3, ry * 0.3), Renk(0x2A120E))] }
            p.append(Parca(V(0, y), hareket: [.kay(dx: 1.2 + Double(i) * 0.55, dy: 0, hiz: 1.1, faz: Double(i) * 0.13)], l))
        }
        p.append(Parca(V(0, 0), hareket: [.kay(dx: 30, dy: 2, hiz: 1.3)], [hacim(kose(-3, -2, 1, -3, 3, 0.6, 0, 3), Renk(0x8A5A3A), 1.1), Katman(Yol.elips(V(-6, 16), 1.6, 1.6), k.koyu(0.5))]))
        return Resim("hortum", p)
    }

    // MARK: bulutlar
    private static func lob(_ l: [(Double, Double, Double)], _ c: Renk, _ a: Double) -> [Katman] {
        l.flatMap { x, y, r in
            [Katman(Yol.daire(V(x, y), r), .radyal(V(x, y), r, [(0, c.saydam(a)), (0.68, c.saydam(a * 0.8)), (0.9, c.koyu(0.15).saydam(a * 0.42)), (1, c.saydam(0))])),
             Katman(Yol.daire(V(x - r * 0.24, y - r * 0.28), r * 0.6), .radyal(V(x - r * 0.24, y - r * 0.28), r * 0.6, [(0, c.acik(0.65).saydam(a * 0.8)), (1, c.acik(0.5).saydam(0))]))]
        }
    }
    private static func ayaz() -> Resim {
        let b = Renk(0x7FC4F4)
        func kar(_ s: Double) -> [Katman] {
            var y = Yol(); for i in 0..<6 { let a = Double(i) * 60 * derece, u = V.aci(a, s); y.git(0, 0); y.cizgi(u.x, u.y); let o = V.aci(a, s * 0.55), p = V.aci(a + 0.42, s * 0.88), q = V.aci(a - 0.42, s * 0.88); y.git(p.x, p.y); y.cizgi(o.x, o.y); y.cizgi(q.x, q.y) }
            return [Katman(cizgi: y, Renk(0x1E5A9A), s * 0.2 + 1.6, opaklik: 0.55), Katman(cizgi: y, Renk(0xF2FCFF), s * 0.2)]
        }
        return Resim("ayaz", [
            Parca([Katman(Yol.daire(.sifir, 58), .radyal(.sifir, 58, [(0, b.koyu(0.25).saydam(0.55)), (0.7, b.koyu(0.15).saydam(0.4)), (1, b.saydam(0))]))]),
            Parca(lob([(-28, 12, 26), (26, 16, 28), (0, 30, 26), (30, -16, 24), (-30, -16, 24)], b, 0.46), hareket: [.sallan(derece: 7, hiz: 0.2), .nefes(oran: 0.03, hiz: 0.4)]),
            Parca(lob([(-10, -26, 26), (14, -4, 25), (-14, 6, 24)], b.acik(0.35), 0.45), hareket: [.kay(dx: 3, dy: 1.5, hiz: 0.3)]),
            Parca(V(-20, -14), hareket: [.don(derece: 35)], kar(13)), Parca(V(22, 6), hareket: [.don(derece: -30)], kar(16)), Parca(V(-14, 28), hareket: [.don(derece: 45)], kar(9)),
            Parca([cihar(V(8, -34), 6), cihar(V(-38, 8), 4.6), cihar(V(38, -22), 4), cihar(V(16, 38), 4.6)], hareket: [.yanip(alt: 0.1, hiz: 0.9)], isik: true)])
    }
    private static func zehir() -> Resim {
        let g = Renk(0x86C92C)
        func kabar(_ m: V, _ r: Double) -> [Katman] { [Katman(Yol.daire(m, r), .radyal(m + V(-r * 0.3, -r * 0.35), r * 1.4, [(0, Renk(0xF2FFC0, 0.95)), (0.5, Renk(0xB4F03C, 0.75)), (1, Renk(0x3E7A14, 0.85))]), cizgi: Renk(0x21480E), kalinlik: 1.2), Katman(Yol.daire(m + V(-r * 0.35, -r * 0.4), r * 0.24), .beyaz)] }
        let kafa = Renk(0xE6FFB0), oy = Renk(0x24420E)
        let kuru = [Katman(yum(0, -17, -11, -13.6, -14.4, -4, -11.6, 4, -7, 6.6, -6.4, 12.6, 0, 14, 6.4, 12.6, 7, 6.6, 11.6, 4, 14.4, -4, 11, -13.6), .dogrusal(V(-8, -16), V(8, 14), [(0, kafa), (1, g)]), cizgi: oy, kalinlik: 2),
            Katman(yum(-9.6, -3.6, -5, -5.4, -1.8, -1.2, -4, 2.8, -8.4, 2), oy), Katman(yum(9.6, -3.6, 5, -5.4, 1.8, -1.2, 4, 2.8, 8.4, 2), oy), Katman(kose(0, 2.6, 1.9, 6.2, -1.9, 6.2), oy), Katman(cizgi: kirik(-2.6, 9, -2.6, 13), oy, 1.4), Katman(cizgi: kirik(0.2, 9, 0.2, 13.4), oy, 1.4), Katman(cizgi: kirik(3, 9, 3, 13), oy, 1.4)].map { var k = $0; k.opaklik = 0.8; return k }
        return Resim("zehir", [
            Parca([Katman(Yol.daire(.sifir, 58), .radyal(.sifir, 58, [(0, Renk(0x2E5A12, 0.7)), (0.7, Renk(0x3E7A16, 0.48)), (1, g.saydam(0))]))]),
            Parca(lob([(-28, 14, 27), (27, 14, 27), (0, 30, 27), (30, -18, 24), (-30, -18, 24), (0, -32, 25)], g, 0.48), hareket: [.sallan(derece: -7, hiz: 0.2), .nefes(oran: 0.03, hiz: 0.5)]),
            Parca(lob([(-14, -10, 25), (16, 4, 25), (-8, 16, 22)], g.acik(0.15), 0.4), hareket: [.kay(dx: -3, dy: 1.5, hiz: 0.3)]),
            Parca(V(0, -3), hareket: [.nefes(oran: 0.05, hiz: 0.6), .yanip(alt: 0.7, hiz: 0.6)], kuru),
            Parca(kabar(V(-30, 14), 6) + kabar(V(26, 26), 4.4) + kabar(V(-8, 36), 3.4), hareket: [.kay(dx: 0, dy: -3, hiz: 0.6)]),
            Parca(kabar(V(31, -10), 5.4) + kabar(V(-24, -26), 4) + kabar(V(12, -34), 3.4), hareket: [.kay(dx: 0, dy: -3, hiz: 0.6, faz: 0.5)])])
    }

    // MARK: kaya
    private static func kaya() -> Resim {
        let r = Renk(0xB4764A)
        let d = Yol.egri(nk([-9, -28.6, 7, -30, 20, -23, 29, -10, 30, 6, 23.6, 20, 11, 28.6, -5, 30, -19.6, 23.4, -28.6, 11, -30, -4, -23, -20]), gerginlik: 0.6)
        var l = [Katman(d, .radyal(.sifir, 31, [(0, r.acik(0.12)), (0.75, r), (1, r.koyu(0.25))]), cizgi: Renk(0x32140F), kalinlik: 2.4)]
        // dönünce belli olan oyma güneş + çatlak + çukurlar
        l.append(Katman(cizgi: Yol.daire(V(-3, 1), 12.4), r.koyu(0.6), 2.4)); l.append(Katman(cizgi: Yol.daire(V(-2.6, 1.6), 12.4), r.acik(0.5), 0.9, opaklik: 0.7))
        l.append(Katman(Yol.yildiz(V(-3, 1), 9.4, 4.6, 8), r.koyu(0.55))); l.append(Katman(Yol.daire(V(-3, 1), 3), r.acik(0.35)))
        for y in [kirik(29, -8, 20, -5, 15, -9, 10.4, -6), kirik(20, -5, 18.6, 2), kirik(-16, 24.4, -12, 17, -14.6, 12), kirik(-20, -22, -14, -17.6, -14, -12)] { l.append(Katman(cizgi: y, Renk(0x4A2218), 2.2)); l.append(Katman(cizgi: y.tasi(V(0.6, 1.3)), r.acik(0.5), 0.8, opaklik: 0.6)) }
        for (m, q) in [(V(13, 17), 4.0), (V(6, -20.6), 3.4), (V(-22.6, 4), 2.8), (V(22, 9), 2.4)] { l.append(Katman(Yol.elips(m, q * 1.2, q), .dogrusal(m + V(-q, -q), m + V(q, q), [(0, r.koyu(0.65)), (1, r.koyu(0.2))]))) }
        // ışık dönmesin diye gölge ayrı ve sabit
        let g = [Katman(Yol.daire(.sifir, 30), .radyal(V(-11, -13), 47, [(0, Renk(0xFFF0CC, 0.5)), (0.3, Renk(0xFFF0CC, 0.1)), (0.5, Renk(0x2A0A14, 0)), (1, Renk(0x2A0A14, 0.72))])), Katman(cizgi: hat(-26, -9, -20, -19.4, -9.6, -26), Renk(0xFFF3D6), 2.2, opaklik: 0.7)]
        return Resim("kaya", [Parca(yerGolge(V(4, 6), 33, 31)), Parca(l, hareket: [.don(derece: 110)]), Parca(g)])
    }

    // MARK: gayzer
    private static func gayzer() -> Resim {
        let r = Renk(0x8A4A34)
        let cat = kose(-22, 1.4, -13, -3.4, -8, -1.4, -3.4, -8, 2, -4.6, 8.4, -7.6, 12, -2, 22.4, -0.6, 13.4, 4, 8, 3, 4, 9.4, -1.6, 6, -8.4, 8.4, -11, 3.6)
        let lav: [Katman] = [Katman(cat, .radyal(.sifir, 21, [(0, Renk(0xFFF6B8)), (0.35, Renk(0xFFB02E)), (0.75, Renk(0xF0401A)), (1, Renk(0x8A1414))]), cizgi: Renk(0x3A0C10), kalinlik: 2.2, isima: (Renk(0xFF5A1E), 5))]
        var kol: [Katman] = []
        for y in [kirik(-8, -5, -13, -11, -12, -15.4), kirik(9.6, -6, 14, -12, 19, -12.6), kirik(5.4, 8, 9, 14, 7.4, 18), kirik(-9.4, 7, -15, 12.6, -20, 13)] { kol.append(Katman(cizgi: y, Renk(0x3A0C10), 3.6)); kol.append(Katman(cizgi: y, Renk(0xFF7A2A), 1.4)) }
        var tas: [Katman] = []
        for (m, s, a) in [(V(-18, -5.4), 1.0, 10.0), (V(-5, -12.4), 1.2, 60.0), (V(17.4, -6), 1.0, 130.0), (V(16, 8.6), 1.2, 200.0), (V(-1, 13), 1.05, 260.0), (V(-17, 7), 0.9, 300.0)] { tas.append(hacim(kose(-4, -1.6, -0.6, -3.8, 3.8, -1.8, 3.2, 2.4, -2.4, 3).tasi(m, olcek: V(s, s), don: a), r, 1.4)) }
        return Resim("gayzer", [Parca([Katman(Yol.daire(.sifir, 25), .radyal(.sifir, 25, [(0, Renk(0x4A1610, 0.9)), (0.65, Renk(0x6A2A1A, 0.6)), (1, Renk(0x6A2A1A, 0))]))]), Parca(kol), Parca(lav), Parca(tas),
            Parca([isikli(.sifir, 20, Renk(0xFF8A2A), 0.75)], hareket: [.yanip(alt: 0.25, hiz: 1.6), .nefes(oran: 0.1, hiz: 1.6)], isik: true)])
    }
    /// Ateş sütunu: taban (0,0), tepe y ≈ −158
    private static func sutun() -> Resim {
        let dis = yum(-13, 0, -17, -16, -13, -34, -18.6, -54, -14, -74, -20, -96, -16.4, -118, -23, -134, -13, -131, -13, -150, -5, -141, 1.6, -159, 6.6, -141, 14, -149, 13.4, -130, 23, -132, 16.6, -114, 20, -94, 14, -76, 18.6, -52, 13, -32, 17, -15, 13, 0, 0, 5)
        let ort = yum(-8.4, 0, -11, -20, -8, -42, -12.4, -64, -9, -88, -13, -110, -7, -116, -5, -132, 1, -124, 6, -136, 8, -117, 13, -112, 9.4, -88, 12.4, -62, 8, -40, 11, -18, 8.4, 0, 0, 3.6)
        let ic = yum(-4.4, 0, -5.6, -30, -3.6, -58, -6.4, -88, 0, -118, 6.4, -88, 3.6, -56, 5.6, -28, 4.4, 0, 0, 2.4)
        return Resim("gayzerAtes", [
            Parca([Katman(Yol.elips(V(0, -76), 25, 80), .dogrusal(V(-25, 0), V(25, 0), [(0, Renk(0xFF5A1E, 0)), (0.5, Renk(0xFF5A1E, 0.55)), (1, Renk(0xFF5A1E, 0))]))], hareket: [.yanip(alt: 0.5, hiz: 5)], isik: true),
            Parca([Katman(dis, .dogrusal(V(0, 0), V(0, -158), [(0, Renk(0xD9281A)), (0.6, Renk(0xF2461C)), (1, Renk(0xFF7A2A, 0.9))]), cizgi: Renk(0x5A0A12), kalinlik: 1.8)], hareket: [.cirpX(oran: 0.14, hiz: 5), .cirpY(oran: 0.05, hiz: 3.4)]),
            Parca([Katman(ort, .dogrusal(V(0, 0), V(0, -134), [(0, Renk(0xFF8A1E)), (1, Renk(0xFFC23A))]))], hareket: [.cirpX(oran: 0.2, hiz: 6.4, faz: 0.3), .cirpY(oran: 0.07, hiz: 4.4, faz: 0.4)]),
            Parca([Katman(ic, .dogrusal(V(0, 0), V(0, -118), [(0, Renk(0xFFFBE0)), (1, Renk(0xFFEE9A))]))], hareket: [.cirpX(oran: 0.25, hiz: 7, faz: 0.6), .cirpY(oran: 0.1, hiz: 5)]),
            Parca([hacim(kose(-3, -2, 0, -4, 3.6, -1, 2, 3, -2.4, 2.4).tasi(V(-17, -108)), Renk(0x5A2A20), 1.3), hacim(kose(-3, -2, 0, -4, 3.6, -1, 2, 3, -2.4, 2.4).tasi(V(17.6, -70), don: 80), Renk(0x5A2A20), 1.3), Katman(Yol.daire(V(19, -122), 1.8), Renk(0xFFE07A)), Katman(Yol.daire(V(-18.6, -72), 1.6), Renk(0xFFE07A))], hareket: [.kay(dx: 1, dy: -6, hiz: 2.4)]),
            Parca([Katman(yum(-21, 2, -18, -8, -12, -5, -7, -13, 0, -7, 7, -13, 12, -5, 18, -8, 21, 2, 10, 6, 0, 7, -10, 6), .dogrusal(V(0, -12), V(0, 7), [(0, Renk(0xFFE07A)), (0.5, Renk(0xFF8A1E)), (1, Renk(0xD92A18))]), cizgi: Renk(0x5A0A12), kalinlik: 1.6)], hareket: [.cirpY(oran: 0.25, hiz: 6)])])
    }
}

fileprivate extension Resim { func sirala(_ i: [Int]) -> Resim { Resim(ad, i.map { parcalar[$0] }) } }
