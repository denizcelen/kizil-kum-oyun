import Foundation

// Parçacık dokuları. Boyanacak olanlar beyaz/gri tonlu; hepsi tek parça.

fileprivate func nk(_ s: [Double]) -> [V] { stride(from: 0, to: s.count - 1, by: 2).map { V(s[$0], s[$0 + 1]) } }
fileprivate func kose(_ s: Double...) -> Yol { Yol.cokgen(nk(s)) }
fileprivate func yum(_ s: Double...) -> Yol { Yol.egri(nk(s)) }
fileprivate func hat(_ s: Double...) -> Yol { Yol.egri(nk(s), kapali: false) }
fileprivate func gri(_ x: Double, _ a: Double = 1) -> Renk { Renk(r: x, g: x, b: x, a: a) }
fileprivate func benek(_ m: V, _ r: Double, _ c: Renk, _ d: [(Double, Double)]) -> Katman { Katman(Yol.daire(m, r), .radyal(m, r, d.map { ($0.0, c.saydam($0.1)) })) }

enum EfektResim {
    static func al(_ e: Efekt) -> Resim {
        func t(_ l: Katman...) -> Resim { Resim(e.rawValue, tek: l) }
        let w = Renk.beyaz
        switch e {
        case .parlama:
            return t(benek(.sifir, 32, w, [(0, 1), (0.12, 0.92), (0.3, 0.5), (0.55, 0.18), (0.8, 0.045), (1, 0)]))
        case .halka:
            return t(Katman(Yol.daire(.sifir, 31), .radyal(.sifir, 31, [(0, w.saydam(0)), (0.7, w.saydam(0)), (0.92, w.saydam(0.3)), (1, w.saydam(0.05))])), Katman(cizgi: Yol.daire(.sifir, 29.4), w, 2.2))
        case .kivilcim:
            let y = yum(0, -7, 1.3, -2.4, 1.9, 3, 0, 7, -1.9, 3, -1.3, -2.4)
            return t(Katman(y, .dogrusal(V(0, -7), V(0, 7), [(0, w.saydam(0.05)), (0.5, w.saydam(0.85)), (1, w)])), Katman(Yol.elips(V(0, 3), 1, 2.6), w))
        case .duman:
            var l: [Katman] = []
            for (x, y, r) in [(-5.0, 3.0, 9.6), (5.4, 3.6, 9.4), (0.0, -5.4, 9.6), (-5.6, -3.4, 8.0), (6.0, -3.0, 8.4)] { l.append(benek(V(x, y), r, gri(0.86), [(0, 0.6), (0.5, 0.36), (1, 0)])) }
            l.append(benek(V(3, 5), 10, gri(0.6), [(0, 0.25), (1, 0)])); l.append(benek(V(-4, -5), 8, w, [(0, 0.6), (1, 0)]))
            return Resim(e.rawValue, tek: l)
        case .toz:
            return t(benek(V(-2.6, 1.4), 8.6, gri(0.92), [(0, 0.6), (0.5, 0.3), (1, 0)]), benek(V(3, -1), 8.6, w, [(0, 0.55), (0.5, 0.26), (1, 0)]), benek(V(1, 3), 8, gri(0.8), [(0, 0.35), (1, 0)]))
        case .parilti:
            return t(benek(.sifir, 6.4, w, [(0, 0.8), (1, 0)]), Katman(Yol.yildiz(.sifir, 10, 1.7, 4), w), Katman(Yol.yildiz(.sifir, 4.4, 1.3, 4, don: -45), w))
        case .buzKirik:
            return t(Katman(kose(-1, -5, 3, -2.4, 2.2, 2, -0.6, 5, -3.2, 1), gri(0.78), cizgi: gri(0.45), kalinlik: 0.8), Katman(kose(-1, -4.4, 0.2, -0.6, -0.6, 4.2, -2.7, 0.9), w), Katman(kose(-1, -4.4, 2.4, -2.2, 0.2, -0.6), gri(0.93)))
        case .damla:
            return t(Katman(yum(0, -4, 1.7, -0.6, 2.4, 1.6, 0, 3.8, -2.4, 1.6, -1.7, -0.6), .radyal(V(-0.8, 0.6), 4.4, [(0, w), (0.55, gri(0.88)), (1, gri(0.6))])), Katman(Yol.daire(V(-0.8, 0.9), 0.75), w))
        case .kemikParca:
            return t(Katman(yum(-1, -2.2, -2.6, -3, -2.4, -5.2, 0, -4.4, 2.4, -5.2, 2.6, -3, 1.1, -2.2, 1.3, 3.4, 0.4, 2.8, -0.2, 5.4, -1.2, 3), .dogrusal(V(-2, -4), V(2, 4), [(0, w), (0.6, gri(0.88)), (1, gri(0.62))]), cizgi: gri(0.35), kalinlik: 0.9))
        case .tasParca:
            return t(Katman(kose(-1.4, -4.6, 3, -3.2, 4.4, 1, 1.4, 4.4, -3.4, 3.2, -4.4, -1), gri(0.68), cizgi: gri(0.32), kalinlik: 0.9), Katman(kose(-1.4, -4, 2.6, -2.8, 0.4, -0.4, -3.8, -0.8), w), Katman(kose(0.4, -0.4, 3.9, 0.9, 1.2, 3.9, -0.6, 3.4), gri(0.5)))
        case .cam:
            return t(Katman(kose(-3.4, -4.6, 4.4, -0.8, -1.4, 4.8), .dogrusal(V(-4, -4), V(4, 4), [(0, w.saydam(0.95)), (0.5, gri(0.85, 0.5)), (1, w.saydam(0.85))]), cizgi: w, kalinlik: 0.7), Katman(kose(-2.4, -3.2, -0.6, -2.4, -1.4, 2.4), w, opaklik: 0.9))
        case .kalkan: return Resim(e.rawValue, tek: kalkan())
        case .golge:
            // elips radyal yok: iç içe elipslerle yumuşak kenar
            return Resim(e.rawValue, tek: (0..<9).map { i in let q = 1 - Double(i) * 0.085; return Katman(Yol.elips(.sifir, 23.4 * q, 8.6 * q), Renk(0x0A0308, 0.085)) })
        case .uyari:
            let u = kose(0, -11.6, 12.4, 10.8, -12.4, 10.8), kr = Renk(0x3E0410), renk = Dolgu.dogrusal(V(-6, -14), V(6, 14), [(0, Renk(0xFF8468)), (0.45, Renk(0xF5301F)), (1, Renk(0xA80E1C))])
            return t(Katman(cizgi: u, kr, 9), Katman(cizgi: u, Renk(0xFFE9C4), 5.4), Katman(u, renk, cizgi: Renk(0xD9241C), kalinlik: 3),
                Katman(yum(-2.6, -6.6, 0, -7.6, 2.6, -6.6, 1.5, 4, 0, 4.8, -1.5, 4), Renk(0xFFF6DC), cizgi: Renk(0x3E0410), kalinlik: 1), Katman(Yol.daire(V(0, 8.2), 2.1), Renk(0xFFF6DC), cizgi: Renk(0x3E0410), kalinlik: 1))
        case .hedef:
            let k = Renk(0xFF3322)
            var l = [Katman(Yol.daire(.sifir, 27), .radyal(.sifir, 27, [(0, k.saydam(0.05)), (0.7, k.saydam(0.12)), (1, k.saydam(0.32))])), Katman(cizgi: Yol.daire(.sifir, 25), Renk(0x4A0612), 4, opaklik: 0.7), Katman(cizgi: Yol.daire(.sifir, 25), k, 2.4)]
            for i in 0..<4 {
                let a = Double(i) * 90 * derece, b = a + .pi / 4
                l.append(Katman(Yol.cokgen([V.aci(a, 14.6), V.aci(a - 0.12, 28.6), V.aci(a + 0.12, 28.6)]), Renk(0xFF6A4A), cizgi: Renk(0x4A0612), kalinlik: 1.1))
                l.append(Katman(cizgi: Yol.egri((-2...2).map { V.aci(b + Double($0) * 0.2, 17) }, kapali: false), k.acik(0.35), 1.8))
            }
            l.append(Katman(Yol.daire(.sifir, 2.6), k.acik(0.4), cizgi: Renk(0x4A0612), kalinlik: 1))
            return Resim(e.rawValue, tek: l)
        case .yildirimUc:
            return t(benek(.sifir, 8, w, [(0, 0.9), (0.4, 0.4), (1, 0)]), Katman(kose(0.6, -7.8, 1.5, -2.2, 6.4, -4.4, 2.6, 0, 7.6, 2.4, 1.8, 2, 0.4, 7.6, -1.4, 2.4, -6.2, 4.8, -2.4, 0.2, -7.4, -2.8, -1.8, -1.9), w))
        case .alevParca:
            return t(Katman(yum(0, 8.4, -4.6, 6, -6, 1.4, -3.4, -2.6, -2.2, -5, -0.8, -3.6, 1.2, -8.8, 3.4, -3.4, 6, 1.4, 4.6, 6), .radyal(V(0, 3.4), 12, [(0, w), (0.45, w.saydam(0.85)), (1, gri(0.7, 0.15))])), Katman(yum(0, 7, -2.6, 4.8, -2, 1.4, 0.6, -2.6, 2.6, 2, 2.4, 5), w, opaklik: 0.9))
        case .kum: return t(benek(.sifir, 2, w, [(0, 1), (0.6, 0.95), (1, 0.35)]))
        }
    }

    private static func kalkan() -> [Katman] {
        let t = Renk(0x3FE3E0)
        var l = [Katman(Yol.daire(.sifir, 36.6), .radyal(V(3, 4), 41, [(0, t.saydam(0.03)), (0.55, t.saydam(0.1)), (0.8, t.saydam(0.32)), (0.95, t.acik(0.4).saydam(0.65)), (1, t.acik(0.5).saydam(0.7))]), cizgi: Renk(0xB8FFFA, 0.95), kalinlik: 1.7)]
        // küreye sarılan güneş motifi: kenarda kısa ışınlar
        for i in 0..<16 { let a = Double(i) * 22.5 * derece; l.append(Katman(Yol.cokgen([V.aci(a - 0.085, 34.4), V.aci(a, 28.4), V.aci(a + 0.085, 34.4)]), Renk(0xD8FFFC), opaklik: 0.45)) }
        l.append(Katman(cizgi: Yol.daire(.sifir, 26.4), Renk(0xB8FFFA), 0.8, opaklik: 0.3))
        l.append(Katman(yum(-28.6, -7, -23, -18.6, -11, -26.4, -6, -26.8, -14, -20, -21.6, -9.6, -25, -3), .beyaz, opaklik: 0.6))
        l.append(Katman(Yol.elips(V(-26, 5), 1.7, 3.2, don: -12), .beyaz, opaklik: 0.55))
        l.append(Katman(cizgi: hat(28, 12, 21, 22, 11, 28), .beyaz, 2, opaklik: 0.35))
        return l
    }
}
