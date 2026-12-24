import Foundation

// 14 silah × 2 hal: mermi (yukarı uçar, beyaz-sarı parlak çekirdek) ve 56×56 madalyon ikon.

private let altin = Renk(0xF6BE4A), cekirdek = Renk(0xFFFBE0), sari = Renk(0xFFE98A), firuzeR = Renk(0x25C9C4)

private func kab(_ y: Yol, _ r: Renk, kenar: Double = 1.1) -> [Katman] {
    let (a, b) = y.sinir, m = (a + b) * 0.5, w = max(b.x - a.x, 1), h = max(b.y - a.y, 1), sx = max(0.55, 1 - 1.7 / w), sy = max(0.55, 1 - 1.7 / h)
    return [Katman(y, .dogrusal(a, b, [(0, r.acik(0.8)), (0.5, r.acik(0.25)), (1, r.koyu(0.35))]), cizgi: r.koyu(0.75), kalinlik: kenar),
            Katman(y.tasi(V(m.x * (1 - sx) + 0.4, m.y * (1 - sy) + 0.5), olcek: V(sx, sy)), .dogrusal(a, b, [(0, r.acik(0.3)), (0.45, r), (1, r.koyu(0.4))]))]
}
private func sim(_ sag: [V], _ g: Double = 1) -> Yol {
    var l = sag; for p in sag.reversed() where p.x > 0.01 { l.append(V(-p.x, p.y)) }
    return Yol.egri(l, gerginlik: g)
}
private func cift(_ y: Yol, _ r: Renk, cizgi: Renk? = nil, _ k: Double = 0) -> [Katman] { [Katman(y, r, cizgi: cizgi, kalinlik: k), Katman(y.ayna, r, cizgi: cizgi, kalinlik: k)] }
private func ayna(_ l: [Katman]) -> [Katman] { Parca(l).ayna.katmanlar }
private func hat(_ n: [V], _ r: Renk, _ k: Double) -> Katman { Katman(cizgi: Yol.egri(n, kapali: false), r, k) }
private func kirik(_ n: [V], _ r: Renk, _ k: Double) -> Katman { Katman(cizgi: Yol.cokgen(n, kapali: false), r, k) }

/// Katmanları taşı + ölçekle + döndür (degradeler dahil)
private func yerles(_ l: [Katman], _ d: V = .sifir, _ s: Double = 1, don a: Double = 0) -> [Katman] {
    func t(_ p: V) -> V { (p * s).don(a * derece) + d }
    return l.map { k in var k = k; k.yol = k.yol.tasi(d, olcek: V(s, s), don: a); k.kalinlik *= s; if let i = k.isima { k.isima = (i.0, i.1 * s) }
        switch k.dolgu { case .dogrusal(let p, let q, let l): k.dolgu = .dogrusal(t(p), t(q), l); case .radyal(let m, let r, let l): k.dolgu = .radyal(t(m), r * s, l); default: break }
        return k }
}
private func duzle(_ r: Resim) -> [Katman] { r.parcalar.flatMap { yerles($0.katmanlar, $0.konum) } }

/// Yontulmuş dört yüzlü kristal (burnu yukarı)
private func kristal(_ boy: Double, _ en: Double, _ r: Renk, omuz: Double = 0.36) -> [Katman] {
    let u = V(0, -boy / 2), d = V(0, boy / 2), y = -boy / 2 + boy * omuz, l = V(-en / 2, y), s = V(en / 2, y), o = V(-en * 0.06, y + boy * 0.05)
    func f(_ n: [V], _ k: Renk) -> Katman { Katman(Yol.cokgen(n), k, cizgi: k, kalinlik: 0.2) }
    return [Katman(Yol.cokgen([u, s, d, l]), r, cizgi: r.koyu(0.72), kalinlik: 1.3), f([u, o, l], r.acik(0.8)), f([u, s, o], r.acik(0.3)), f([l, o, d], r.acik(0.1)), f([o, s, d], r.koyu(0.3)),
            Katman(Yol.cokgen([V(0, -boy * 0.36), V(en * 0.15, y), V(0, boy * 0.3), V(-en * 0.19, y)]), cekirdek)]
}
/// Uzun ışık damlası: önü yuvarlak, kuyruğu sivri
private func damla(_ en: Double, _ boy: Double) -> Yol { sim([V(0, -boy / 2), V(en * 0.36, -boy * 0.41), V(en / 2, -boy * 0.22), V(en * 0.36, boy * 0.1), V(0, boy / 2)], 0.95) }
private func isikDamla(_ en: Double, _ boy: Double, _ r: Renk, kenar: Renk) -> [Katman] {
    [Katman(damla(en, boy), .dogrusal(V(0, -boy / 2), V(0, boy / 2), [(0, r.acik(0.35)), (0.5, r), (1, kenar.saydam(0.75))]), cizgi: kenar, kalinlik: 1, isima: (r.saydam(0.8), 3)),
     Katman(damla(en * 0.52, boy * 0.66).tasi(V(0, -boy * 0.09)), .dogrusal(V(0, -boy * 0.4), V(0, boy * 0.24), [(0, Renk(0xFFFFFF)), (0.5, cekirdek), (1, sari)]))]
}
private func hilalYol(_ w: Double, _ h: Double, _ kal: Double) -> Yol {
    Yol.egri([V(-w, h), V(-w * 0.84, h * 0.05), V(-w * 0.45, -h * 0.72), V(0, -h), V(w * 0.45, -h * 0.72), V(w * 0.84, h * 0.05), V(w, h), V(w * 0.5, h * 0.12 + kal * 0.1), V(0, -h + kal), V(-w * 0.5, h * 0.12 + kal * 0.1)], gerginlik: 0.9)
}
private func simsekYol(_ b: Double) -> Yol { Yol.cokgen([V(0.16, -1), V(-0.55, 0.14), V(-0.08, 0.14), V(-0.3, 1), V(0.56, -0.24), V(0.08, -0.24), V(0.46, -1)].map { $0 * b }) }
private func sarmal(_ r0: Double, _ r1: Double, _ tur: Double, _ a0: Double) -> [V] { (0...9).map { let t = Double($0) / 9; return V.aci((a0 + tur * t) * derece, r0 + (r1 - r0) * t) } }
private func alevYol(_ s: Double) -> Yol {
    Yol.egri([V(0, 1), V(-0.6, 0.78), V(-0.78, 0.2), V(-0.52, -0.3), V(-0.36, 0.02), V(-0.22, -0.5), V(0.1, -1.06), V(0.18, -0.5), V(0.42, -0.14), V(0.56, -0.5), V(0.8, 0.18), V(0.6, 0.78)].map { $0 * s }, gerginlik: 0.9)
}

enum SilahResim {
    // MARK: - Mermiler
    static func mermi(_ s: Silah, evrim e: Bool) -> Resim {
        let r = s.renk, ad = e ? s.evrimAd : s.ad
        var p: [Parca]
        switch s {
        case .gunes:
            if e {
                p = [Parca(isikDamla(9, 28, Renk(0xFF9A1E), kenar: Renk(0xB8380E))),
                     Parca(V(0, -7), hareket: [.don(derece: 240)], [Katman(Yol.yildiz(.sifir, 7, 4, 8), .radyal(.sifir, 7, [(0, .beyaz), (0.5, sari), (1, Renk(0xFFA51E))]), cizgi: Renk(0xC04A10), kalinlik: 1, isima: (Renk(0xFFC93C), 4))]),
                     Parca(V(0, -7), [Katman(Yol.daire(.sifir, 3), .beyaz)])]
            } else { p = [Parca(isikDamla(7.4, 21.5, r, kenar: Renk(0xC65A10)))] }

        case .sacma:
            let k = e ? 1.35 : 1.0, t = e ? Renk(0xFFA03A) : r
            var l = [Katman(Yol.cokgen([V(0, -4.6), V(3, -1.6), V(2.4, 2.4), V(0, 4.8), V(-2.6, 2.2), V(-3, -1.8)]), .dogrusal(V(-3, -4), V(3, 4), [(0, t.acik(0.7)), (0.5, t), (1, Renk(0xB0521C))]), cizgi: Renk(0x7A2E14), kalinlik: 1, isima: (t.saydam(0.7), 2)),
                     Katman(Yol.cokgen([V(-0.2, -3.2), V(1.5, -1), V(0, 2), V(-1.7, -0.9)]), cekirdek)]
            if e { l.insert(hat(sarmal(5, 3, 200, 60), Renk(0xFFF0C0, 0.9), 1.1), at: 0); l.insert(hat(sarmal(5, 3, 200, 240), Renk(0xFFF0C0, 0.9), 1.1), at: 0) }
            p = [Parca(yerles(l, .sifir, k), hareket: e ? [.don(derece: 540)] : [])]

        case .fuze:
            let govde = e ? Renk(0xB03A2A) : Renk(0x6E4A46), kanat = e ? altin : Renk(0x8A5A4A)
            var l = kab(Yol.egri([V(1.5, -1), V(5.4, 3), V(6, 8.6), V(3.6, 6.8), V(1.5, 7.6)], gerginlik: 0.6), kanat, kenar: 1); l += ayna(l)
            l += kab(sim([V(0, -5), V(2.7, -3.4), V(3, 3), V(2, 8), V(0, 8.8)]), govde, kenar: 1)
            l += [Katman(Yol.elips(V(0, -4.2), 3.3, 1.9), Renk(0xFFF4DC), cizgi: Renk(0x5A2A26), kalinlik: 0.8)]
            l += kab(sim([V(0, -10), V(2.3, -9), V(2.6, -6.6), V(1.6, -4.4), V(0, -4)]), Renk(0xFF9C86), kenar: 1)
            l += [Katman(sim([V(0, -13), V(1.2, -10.8), V(1.4, -9), V(0, -8.4)], 0.8), .dogrusal(V(-1, -13), V(1, -8), [(0, cekirdek), (1, Renk(0xFFB52E))]), cizgi: Renk(0x6A2A14), kalinlik: 0.8)]
            l += cift(Yol.daire(V(1.35, -7.2), 0.75), Renk(0xFFF36A), cizgi: Renk(0x3A1010), 0.5)
            l += [Katman(sim([V(0, -1.4), V(1.2, 1), V(0, 5)]), e ? firuzeR.acik(0.4) : r.acik(0.3))] + cift(Yol.uzuv([V(0.4, -7.3), V(1.4, -8.1), V(2.6, -8.9)], [0.5, 1, 0.5]), Renk(0x4A1A18))
            let k = e ? 1.3 : 1.0
            p = [Parca(V(0, 7.6 * k), hareket: [.cirpY(oran: 0.35, hiz: 9)], isik: true, yerles([Katman(sim([V(0, -1), V(2.2, 0.4), V(1.2, 4), V(0, 7.5)]), .dogrusal(V(0, 0), V(0, 7.5), [(0, .beyaz), (0.35, sari), (1, r.saydam(0.1))]), isima: (r, 3))], .sifir, k)), Parca(yerles(l, .sifir, k))]

        case .simsek:
            let R = e ? 6.4 : 4.9
            var ark: [Katman] = []
            for i in 0..<(e ? 4 : 3) { let a = Double(i) * (e ? 90 : 120); let n = [(0.0, 0.9), (16, 1.36), (34, 1.1), (52, 1.5), (68, 1.24)].map { V.aci((a + $0.0) * derece, R * $0.1) }; ark += [kirik(n, Renk(0x1D5FC4), 2), kirik(n, Renk(0xEFFFFF), 0.95)] }
            p = [Parca(ark, hareket: [.don(derece: 420)]),
                 Parca([Katman(Yol.daire(.sifir, R), .radyal(V(-0.6, -0.8), R * 1.05, [(0, .beyaz), (0.38, cekirdek), (0.7, r), (1, Renk(0x2A7BE8))]), cizgi: Renk(0x1B4FA8), kalinlik: 1, isima: (r, 4))], hareket: [.nefes(oran: 0.1, hiz: 6)])]
            if e { p.append(Parca([Katman(cizgi: Yol.daire(.sifir, 9), Renk(0xBFF4FF, 0.9), 1)], hareket: [.nefes(oran: 0.12, hiz: 3), .yanip(alt: 0.3, hiz: 5)])) }

        case .alev:
            let k = e ? 1.3 : 1.0, dis = e ? Renk(0xFF2E5E) : r, ort = e ? Renk(0xFF8A1E) : Renk(0xFF9A2A)
            var kol: [Katman] = [Katman(Yol.daire(.sifir, 15), .radyal(.sifir, 15, [(0, dis.saydam(0.85)), (0.55, dis.saydam(0.55)), (1, dis.saydam(0))]))]
            for i in 0..<5 { let a = Double(i) * 72; kol.append(Katman(Yol.egri([V(3, -5), V(10, -5.5), V(13.6, 1), V(9.5, -0.5), V(5, 4)]).tasi(.sifir, don: a), .radyal(.sifir, 14, [(0, sari), (0.6, ort), (1, dis.saydam(0.35))]))) }
            p = [Parca(yerles(kol, .sifir, k), hareket: [.don(derece: 200)], isik: true),
                 Parca(yerles([Katman(Yol.daire(.sifir, 7.6), .radyal(.sifir, 7.6, [(0, .beyaz), (0.45, Renk(0xFFF2A0)), (0.8, ort.saydam(0.7)), (1, ort.saydam(0))]))], .sifir, k), hareket: [.nefes(oran: 0.14, hiz: 5)], isik: true)]

        case .hilal:
            let w = e ? 19.0 : 14.4, h = e ? 10.4 : 7.6, dis = e ? Renk(0x8FC8FF) : Renk(0xE8D27A)
            var l = [Katman(hilalYol(w, h, e ? 9.6 : 7), .dogrusal(V(0, -h), V(0, h), [(0, .beyaz), (0.4, r), (1, dis)]), cizgi: e ? Renk(0x3A4FA8) : Renk(0x8A6420), kalinlik: 1.2, isima: ((e ? dis : sari).saydam(0.9), 4)),
                     Katman(hilalYol(w * 0.82, h * 0.72, e ? 3.6 : 2.6).tasi(V(0, -h * 0.13)), .beyaz)]
            if e { l += [Katman(Yol.daire(V(0, 5), 4.6), .radyal(V(-1.2, 3.6), 5.4, [(0, .beyaz), (0.6, Renk(0xFFF6CF)), (1, dis)]), cizgi: Renk(0x3A4FA8), kalinlik: 1, isima: (dis, 3)), Katman(Yol.daire(V(1.4, 6), 1), dis.saydam(0.7)), Katman(Yol.daire(V(-1.4, 5.4), 0.7), dis.saydam(0.7))] }
            p = [Parca(l)]

        case .testere:
            func carkYol(_ R: Double, _ n: Int) -> Yol { Yol.cokgen((0..<n).flatMap { i -> [V] in let a = Double(i) * 360 / Double(n), d = 360 / Double(n); return [V.aci(a * derece, R * 0.76), V.aci((a + d * 0.62) * derece, R), V.aci((a + d * 0.78) * derece, R * 0.8)] }) }
            func cark(_ R: Double, _ n: Int, _ m: Renk, _ k: Renk) -> [Katman] {
                [Katman(carkYol(R, n), .dogrusal(V(-R, -R) * 0.7, V(R, R) * 0.7, [(0, .beyaz), (0.45, m), (1, m.koyu(0.35))]), cizgi: k, kalinlik: 1.2, isima: (sari.saydam(0.6), 2.5))]
            }
            var l = cark(e ? 17.6 : 13.6, e ? 12 : 10, e ? altin : Renk(0xF2D9AE), Renk(0x6A3418))
            let q = e ? 11.0 : 9.0
            l += [Katman(cizgi: Yol.daire(.sifir, q), Renk(0x8A4E26), 1.1)]
            for i in 0..<5 { l.append(Katman(Yol.elips(V(q * 0.68, 0), 1.9, 1.3).tasi(.sifir, don: Double(i) * 72), Renk(0x7A4322))) }
            let gobek = [Katman(Yol.daire(.sifir, 3.9), .radyal(V(-0.8, -1), 4.4, [(0, .beyaz), (0.35, e ? Renk(0xFFD24A) : cekirdek), (1, e ? Renk(0xE8301E) : firuzeR)]), cizgi: Renk(0x5A2A18), kalinlik: 1.1)]
            if e { p = [Parca(l, hareket: [.don(derece: 480)]), Parca(cark(10.4, 8, Renk(0xFF7A4A), Renk(0x6A1A14)) + gobek, hareket: [.don(derece: -620)])] } else { p = [Parca(l + gobek, hareket: [.don(derece: 520)])] }

        case .cam:
            let k = e ? 1.3 : 1.0
            var l: [Katman] = []
            if e { l.append(Katman(Yol.yildiz(V(0, 1), 9.6, 6.6, 8), .dogrusal(V(-7, -7), V(7, 9), [(0, .beyaz), (0.5, r), (1, Renk(0x1E9A96))]), cizgi: Renk(0x0E5560), kalinlik: 1.1, isima: (r, 3))) }
            else { l += [Katman(Yol.kutu(V(0, -7.2), 4.6, 3.4, kose: 1), .dogrusal(V(-2, -8), V(2, -6), [(0, Renk(0xFFD98A)), (1, Renk(0xB0662A))]), cizgi: Renk(0x5A2A18), kalinlik: 0.9)] }
            l += [Katman(Yol.daire(V(0, 1), e ? 6.4 : 7.3), .radyal(V(0.6, 2.6), 8, [(0, .beyaz), (0.22, sari), (0.42, Renk(0xB8FFE8)), (0.72, r.koyu(0.05)), (1, Renk(0x1E9A96))]), cizgi: Renk(0x0E5560), kalinlik: 1.2, isima: (r.saydam(0.9), 3)),
                  Katman(Yol.elips(V(-2.8, -2), 2.3, 1.3, don: -40), Renk(0xFFFFFF, 0.95)), hat([V(4.6, 2.6), V(3.4, 4.8), V(1.2, 6)], Renk(0xFFFFFF, 0.75), 0.9)]
            p = [Parca(yerles(l, .sifir, k), hareket: [.sallan(derece: 16, hiz: 1.6)])]

        case .ayaz:
            var l: [Katman] = []
            let b = Renk(0x6FC0FF)
            if e {
                for a in [-62.0, 62, -118, 118] { l += yerles(kristal(9, 4, b), V(0, 1) + V(0, -7).don(a * derece), 1, don: a) }
                l += yerles(kristal(26, 9.4, b), .sifir)
                l[0].isima = (r, 4)
            } else { l += yerles(kristal(9, 3.6, b), V(-3.8, 3.4), 1, don: -20) + yerles(kristal(9, 3.6, b), V(3.8, 3.4), 1, don: 20) + kristal(19, 6.6, b); l[0].isima = (r, 3) }
            p = [Parca(l)]

        case .zehir:
            let koyu = Renk(0x2E6A12)
            if e {
                var l = [Katman(sim([V(0, -9.6), V(3.2, -8.4), V(6.6, -2), V(5.4, 2.4), V(2, 5), V(1.4, 8), V(0, 11)]), .dogrusal(V(-5, -9), V(5, 9), [(0, Renk(0xEFFF9A)), (0.45, r), (1, Renk(0x4C9A1A))]), cizgi: koyu, kalinlik: 1.2, isima: (r, 4)),
                         Katman(sim([V(0, -7), V(1.8, -3), V(1.4, 1.6), V(0, 5)]), .dogrusal(V(0, -7), V(0, 5), [(0, .beyaz), (1, Renk(0xFFF27A))]))]
                l += cift(Yol.elips(V(3.7, -2), 1.2, 1.9, don: -30), Renk(0xB03AE8), cizgi: Renk(0x3A1050), 0.7) + cift(Yol.daire(V(3.4, -2.8), 0.5), .beyaz)
                p = [Parca(l)]
            } else {
                p = [Parca([Katman(damla(9.6, 15).tasi(V(0, 0)), .radyal(V(0, -2.6), 9, [(0, Renk(0xF4FFB0)), (0.45, r), (1, Renk(0x4C9A1A))]), cizgi: koyu, kalinlik: 1.2, isima: (r.saydam(0.9), 3)),
                            Katman(Yol.elips(V(-0.4, -2.8), 2.5, 3.1), .radyal(V(-0.6, -3.4), 3.2, [(0, .beyaz), (0.6, cekirdek), (1, Renk(0xF2FF8A))])), Katman(Yol.daire(V(2.1, 1), 0.8), Renk(0xF4FFC0))])]
            }

        case .serap:
            // 64 noktalık dikişsiz dilim: üst kenar = alt kenar. Işıma yok (dikişte iz bırakır).
            func serit(_ w: Double, _ dal: Double, _ kac: Double, _ kay: Double = 0, faz: Double = 0) -> Yol {
                let ys = stride(from: -32.0, through: 32.0, by: 2)
                func a(_ y: Double) -> Double { (y / 64 * kac + faz) * 2 * .pi }
                return Yol.cokgen(ys.map { V(-w + kay * sin(a($0)) - dal * cos(a($0) * 2), $0) } + ys.reversed().map { V(w + kay * sin(a($0)) + dal * cos(a($0) * 2), $0) })
            }
            func yan(_ w: Double, _ d: [(Double, Renk)]) -> Dolgu { .dogrusal(V(-w, 0), V(w, 0), d + d.reversed().map { (1 - $0.0, $0.1) }) }
            if e {
                var l = [Katman(serit(14.4, 0, 1), yan(14.4, [(0, Renk(0xB060FF, 0)), (0.3, Renk(0xD070FF, 0.6))]))]
                for (i, k) in [Renk(0x38E0FF), Renk(0xFF4FC8), Renk(0xFFC93C)].enumerated() { let f = Double(i) / 3; l += [Katman(serit(3.4, 0, 1, 8, faz: f), k.koyu(0.45)), Katman(serit(2.5, 0, 1, 8, faz: f), k), Katman(serit(0.8, 0, 1, 8, faz: f), k.acik(0.8))] }
                l += [Katman(serit(3.3, 0.4, 2), Renk(0xFFF0A0, 0.95)), Katman(serit(2, 0.3, 2), .beyaz)]
                p = [Parca(l)]
            } else {
                p = [Parca([Katman(serit(10.6, 0, 1), yan(10.6, [(0, r.saydam(0)), (0.32, r.saydam(0.75))])),
                            Katman(serit(1.5, 0, 1, 6.2), Renk(0xC22E9A)), Katman(serit(1.5, 0, 1, 6.2, faz: 0.5), Renk(0xC22E9A)), Katman(serit(0.7, 0, 1, 6.2), Renk(0xFFD0F2)), Katman(serit(0.7, 0, 1, 6.2, faz: 0.5), Renk(0xFFD0F2)),
                            Katman(serit(4, 0.5, 2), yan(4.5, [(0, r), (0.25, Renk(0xFFF0B8)), (0.5, .beyaz)]))])]
            }

        case .hortum:
            let R = e ? 34.0 : 26.0, kum = e ? Renk(0xF0A878) : Renk(0xF3DDB4), kn = e ? Renk(0x7A2A4A) : Renk(0x8A5A34)
            var dis = [Katman(Yol.daire(.sifir, R), .radyal(.sifir, R, [(0, kn.saydam(0.75)), (0.6, kn.saydam(0.45)), (1, kn.saydam(0))]))]
            let kol = e ? 5 : 4
            for i in 0..<kol { let a = Double(i) * 360 / Double(kol), n = sarmal(R * 0.96, R * 0.34, 175, a)
                dis += [Katman(Yol.uzuv(n, [0.6, 2, 3.6, 5, 6, 6.4, 6.2, 5.6, 5, 4].map { $0 * R / 27 }), .radyal(.sifir, R, [(0, .beyaz), (0.5, kum), (1, kum.saydam(0.7))]), cizgi: kn.saydam(0.8), kalinlik: 1)]
                dis.append(Katman(Yol.daire(V.aci((a + 30) * derece, R * 0.82), i % 2 == 0 ? 1.6 : 1.1), Renk(0xB0744A), cizgi: Renk(0x4A2A1C), kalinlik: 0.6)) }
            var ic = [Katman(Yol.daire(.sifir, R * 0.42), .radyal(.sifir, R * 0.42, [(0, .beyaz), (0.3, sari), (0.6, e ? Renk(0xFF7A4A) : Renk(0xFFC76A)), (1, kn)]), cizgi: kn, kalinlik: 1)]
            for i in 0..<3 { ic.append(Katman(Yol.uzuv(sarmal(R * 0.4, R * 0.08, 210, Double(i) * 120), [0.5, 1.6, 2.4, 2.8, 2.6, 2.2, 1.8, 1.4, 1, 0.6].map { $0 * R / 27 }), .radyal(.sifir, R * 0.42, [(0, .beyaz), (1, kum.acik(0.4))]), cizgi: kn.saydam(0.6), kalinlik: 0.7)) }
            p = [Parca(dis, hareket: [.don(derece: e ? 330 : 260)]), Parca(ic, hareket: [.don(derece: e ? 620 : 520)])]
            if e { var s: [Katman] = []; for a in [20.0, 200] { let n = [V(9, 0), V(15, 5), V(17, -2), V(25, 3), V(29, -3)].map { $0.don(a * derece) }; s += [kirik(n, Renk(0x6A3AE8), 2.6), kirik(n, .beyaz, 1.2)] }; p.append(Parca(s, hareket: [.don(derece: 90), .yanip(alt: 0, hiz: 4)])) }

        case .sahin:
            let k = e ? 1.3 : 1.0, tuyR = e ? altin : r, uc = e ? Renk(0xD8432A) : Renk(0xB0542A)
            var kn = kab(Yol.egri([V(-1, -3), V(5, -6), V(10.6, -2), V(12.4, 4.6), V(9, 2.8), V(8.4, 6.4), V(5.4, 4), V(4, 7), V(-1, 4)], gerginlik: 0.6), uc, kenar: 1.1)
            kn += kab(Yol.egri([V(-1, -2.6), V(4.8, -5), V(9.4, -2), V(7, 1), V(3, 3), V(-1, 3)], gerginlik: 0.8), tuyR, kenar: 0.5)
            let kanat = Parca(V(1, 0), hareket: [.cirpX(oran: 0.38, hiz: 2.6)], yerles(kn, .sifir, k))
            var g = kab(Yol.cokgen([V(-1, 4), V(1, 4), V(3.6, 10), V(0, 8.8), V(-3.6, 10)]), uc, kenar: 1)
            g += kab(sim([V(0, -8.6), V(2.5, -7), V(2.9, -4), V(3, 0), V(1.8, 5), V(0, 6.4)]), tuyR, kenar: 1.1) + [Katman(sim([V(0, -3), V(1.4, 0), V(0, 4.4)]), cekirdek)]
            g += [Katman(sim([V(0, -11), V(1, -9), V(1.2, -7.4), V(0, -6.8)], 0.8), e ? Renk(0xFFF2B0) : Renk(0x4A3A36), cizgi: Renk(0x3A1A16), kalinlik: 0.7)] + cift(Yol.daire(V(1.6, -5.6), 0.85), e ? Renk(0x7AF6FF) : Renk(0xFFF36A), cizgi: Renk(0x3A1010), 0.6) + cift(Yol.uzuv([V(0.4, -5.6), V(1.5, -6.5), V(3, -7.3)], [0.5, 1.2, 0.5]), Renk(0x3A1010))
            if e { g += [Katman(Yol.cokgen([V(0, -1.6), V(1.5, 0.6), V(0, 3), V(-1.5, 0.6)]), firuzeR, cizgi: Renk(0x7A3A10), kalinlik: 0.6)] }
            p = [kanat, kanat.ayna, Parca(yerles(g, .sifir, k))]

        case .mizrak:
            let k = e ? 1.28 : 1.0, mor = e ? Renk(0xC23AFF) : r, tas = Renk(0x35205E)
            func f(_ n: [V], _ c: Renk) -> Katman { Katman(Yol.cokgen(n), c) }
            let dis = [V(0, -23), V(5.6, -8), V(3, 0), V(2, 14), V(0, 23), V(-2, 14), V(-3, 0), V(-5.6, -8)]
            var l = [Katman(Yol.cokgen(dis), tas, cizgi: mor.acik(0.25), kalinlik: 1.5, isima: (mor, 4)),
                     f([V(0, -21), V(0, -4), V(-4.6, -8)], Renk(0xA58CF0)), f([V(0, -21), V(4.6, -8), V(0, -4)], Renk(0x5A3AA0)), f([V(-4.6, -8), V(0, -4), V(-2.4, 0)], Renk(0x6B4AB8)),
                     Katman(Yol.cokgen([V(0, -19), V(1.1, -7), V(0.9, 10), V(0, 19), V(-0.9, 10), V(-1.1, -7)]), .dogrusal(V(0, -19), V(0, 19), [(0, .beyaz), (0.6, cekirdek), (1, mor.acik(0.4).saydam(0.4))]))]
            l += [Katman(Yol.kutu(.sifir, 7, 2.6, kose: 1), .dogrusal(V(-3, -1), V(3, 1), [(0, Renk(0xFFF0B0)), (1, Renk(0xC07A22))]), cizgi: Renk(0x4A2410), kalinlik: 0.8)]
            p = [Parca(yerles(l, .sifir, k))]
            if e { p.append(Parca(V(0, -9), hareket: [.don(derece: 160)], [Katman(Yol.yildiz(.sifir, 9, 2.4, 4), .radyal(.sifir, 9, [(0, .beyaz), (0.3, Renk(0xF0B0FF)), (1, mor)]), cizgi: Renk(0x3A0E66), kalinlik: 0.9, isima: (mor, 3)), Katman(Yol.daire(.sifir, 2.6), Renk(0x1A0832), cizgi: .beyaz, kalinlik: 0.8)])) }
        }
        return Resim(ad, p)
    }

    // MARK: - İkonlar
    private static func madalyon(_ r: Renk, _ e: Bool) -> [Katman] {
        var l: [Katman] = []
        let R = e ? 25.0 : 26.6
        if e { l.append(Katman(Yol.yildiz(.sifir, 27.4, 24, 16), .dogrusal(V(-18, -20), V(18, 20), [(0, Renk(0xFFF6C8)), (0.5, Renk(0xFFB52E)), (1, Renk(0xB8501A))]), cizgi: Renk(0x5E2410), kalinlik: 1.2)) }
        let m = e ? altin : Renk(0xB87440)
        l += [Katman(Yol.daire(.sifir, R), .dogrusal(V(-17, -20), V(17, 20), [(0, m.acik(0.75)), (0.4, m), (1, m.koyu(0.55))]), cizgi: m.koyu(0.78), kalinlik: 1.5),
              Katman(Yol.daire(.sifir, R - 2.2), .dogrusal(V(-17, -20), V(17, 20), [(0, m.koyu(0.45)), (0.6, m.koyu(0.1)), (1, m.acik(0.5))])),
              Katman(Yol.daire(.sifir, R - 4.2), .radyal(V(0, -2), R, [(0, r.koyu(e ? 0.32 : 0.45)), (0.5, r.koyu(0.68)), (0.85, r.koyu(0.88))]), cizgi: m.koyu(0.8), kalinlik: 1)]
        if e { l.append(Katman(Yol.yildiz(.sifir, 20.4, 5, 12), .radyal(.sifir, 20.4, [(0, r.acik(0.4).saydam(0.6)), (1, r.saydam(0.08))]))) }
        for i in 0..<8 { let q = V.aci((Double(i) * 45 + (e ? 0 : 22.5)) * derece, R - 2.1)
            if e && i % 2 == 0 { l += [Katman(Yol.cokgen([V(0, -3.6), V(3, 0), V(0, 3.6), V(-3, 0)]).tasi(q, don: Double(i) * 45 + 90), .dogrusal(q + V(-2, -2), q + V(2, 2), [(0, Renk(0xC8FFF8)), (0.5, firuzeR), (1, Renk(0x0E6E78))]), cizgi: Renk(0x6A3410), kalinlik: 0.9)] }
            else { l += [Katman(Yol.daire(q, 1.15), m.acik(0.6), cizgi: m.koyu(0.65), kalinlik: 0.6)] } }
        return l
    }

    static func ikon(_ s: Silah, evrim e: Bool) -> Resim { var r = ikonCiz(s, evrim: e); r.gorsel = "si_" + s.rawValue + (e ? "_2" : ""); return r }
    private static func ikonCiz(_ s: Silah, evrim e: Bool) -> Resim {
        let r = s.renk, m = duzle(mermi(s, evrim: false)), b = duzle(mermi(s, evrim: true))
        var l: [Katman] = []
        /// Aşağıdaki odaktan yelpaze
        func yelpaze(_ k: [Katman], _ acilar: [Double], _ u: Double, _ s: Double, _ o: V) { for a in acilar { l += yerles(k, o + V(0, -u).don(a * derece), s, don: a) } }
        switch s {
        case .gunes:
            if e { yelpaze(m, [-74, 74, -37, 37, 0], 14.6, 0.78, V(0, 6)); l += [Katman(Yol.yildiz(V(0, 8), 9.4, 6.4, 12), .radyal(V(0, 8), 9.4, [(0, .beyaz), (0.5, sari), (1, Renk(0xFF9A1E))]), cizgi: Renk(0xB8480E), kalinlik: 1.1), Katman(Yol.daire(V(0, 8), 4.4), .beyaz)] }
            else { l = yerles(m, .sifir, 1.65, don: 32) }
        case .sacma:
            yelpaze(m, [-44, 44, -22, 22, 0], 21, e ? 1.15 : 1.3, V(0, 12)); if e { yelpaze(b, [-32, 32, 0], 9, 0.9, V(0, 12)) } else { yelpaze(m, [-20, 20], 9, 1, V(0, 12)) }
        case .fuze:
            if e { l = yerles(b, V(-10, 4), 0.72, don: -26) + yerles(b, V(10, 4), 0.72, don: 26) + yerles(b, V(0, -2), 0.92) } else { l = yerles(m, V(-0.5, 1), 1.4, don: 32) }
        case .simsek:
            let y = simsekYol(17)
            if e { l = yerles(b, V(0, 0), 1.5); for (d, k, a) in [(V(-9.5, 0), 0.72, 14.0), (V(9.5, 0), 0.72, -4.0)] { l += [Katman(y.tasi(d, olcek: V(k, k), don: a), .dogrusal(V(0, -14), V(0, 14), [(0, .beyaz), (0.5, r), (1, Renk(0x2A7BE8))]), cizgi: Renk(0x0E2E7A), kalinlik: 1.4)] } }
            l += [Katman(y, .dogrusal(V(-4, -16), V(4, 16), [(0, .beyaz), (0.45, Renk(0xFFF27A)), (1, e ? Renk(0xFF9A1E) : r)]), cizgi: Renk(0x0E2E7A), kalinlik: 1.7, isima: (r, 5))]
        case .alev:
            let d = e ? Renk(0xC81E5A) : Renk(0xD8301A)
            l = [Katman(alevYol(17.4), .dogrusal(V(0, -17), V(0, 17), [(0, Renk(0xFF7A2A)), (0.6, d), (1, d.koyu(0.3))]), cizgi: Renk(0x5A0E14), kalinlik: 1.5, isima: (r, 5)),
                 Katman(alevYol(12.4).tasi(V(0, 4), olcek: V(1, 1)), .dogrusal(V(0, -8), V(0, 16), [(0, Renk(0xFFC93C)), (1, Renk(0xFF7A1E))])),
                 Katman(alevYol(7.2).tasi(V(0, 8.4), olcek: V(-1, 1)), .dogrusal(V(0, 1), V(0, 16), [(0, .beyaz), (1, sari)]))]
            if e { l += cift(Yol.egri([V(2, 3), V(9.4, -2), V(8.6, 4.4), V(4.6, 6.2)], gerginlik: 0.7), Renk(0xEFFF6A), cizgi: Renk(0x4A0A18), 1.3) + cift(Yol.elips(V(6.4, 2.6), 0.9, 2.3, don: 12), Renk(0x4A0A18)) }
        case .hilal:
            if e { for a in [0.0, 120, 240] { l += yerles(m, V(0, -12.2).don(a * derece), 0.86, don: a) }; l += [Katman(Yol.daire(.sifir, 6.8), .radyal(V(-1.6, -2), 8, [(0, .beyaz), (0.6, Renk(0xFFF6CF)), (1, Renk(0x8FC8FF))]), cizgi: Renk(0x3A4FA8), kalinlik: 1.2, isima: (Renk(0x8FC8FF), 4)), Katman(Yol.daire(V(2, 1.6), 1.5), Renk(0xB8D4F0)), Katman(Yol.daire(V(-1.8, 2.4), 1), Renk(0xB8D4F0))] }
            else { l = yerles(m, V(-1.5, -1.5), 1.25, don: -45) }
        case .testere: l = yerles(e ? b : m, .sifir, e ? 1.08 : 1.35, don: 8)
        case .cam:
            if e { l = yerles(b, V(0, -2), 1.12) + yerles(m, V(-12, 9), 0.62, don: -20) + yerles(m, V(12, 9), 0.62, don: 20) + yerles(m, V(0, 15), 0.55) } else { l = yerles(m, .sifir, 1.85, don: 18) }
        case .ayaz:
            if e { for i in 0..<6 { let a = Double(i) * 60; l += yerles(kristal(16, 5.4, Renk(0x6FC0FF)), V(0, -10.6).don(a * derece), 1, don: a) }; l += [Katman(Yol.yildiz(.sifir, 7, 3.6, 6, don: -60), .radyal(.sifir, 7, [(0, .beyaz), (1, r)]), cizgi: Renk(0x1E4A8A), kalinlik: 1.1, isima: (r, 4))] }
            else { l = yerles(m, V(0, -0.5), 1.65, don: 22) }
        case .zehir:
            if e { l = yerles(b, V(-10.5, 4.5), 0.85, don: -30) + yerles(b, V(10.5, 4.5), 0.85, don: 30) + yerles(b, V(0, -1), 1.3) } else { l = yerles(m, V(-2, -2), 1.75, don: 25) + yerles(m, V(10, 9), 0.7, don: 25) }
        case .serap:
            func isin(_ k: Renk, _ a: Double, _ w: Double) -> [Katman] {
                yerles([Katman(Yol.kutu(V(0, -13), w, 28, kose: w / 2), .dogrusal(V(0, -27), V(0, 0), [(0, k.acik(0.3)), (1, k)]), cizgi: k.koyu(0.65), kalinlik: 1.2, isima: (k, 4)), Katman(Yol.kutu(V(0, -12.6), w * 0.45, 25, kose: w * 0.22), .dogrusal(V(0, -26), V(0, 0), [(0, .beyaz), (1, Renk(0xFFF6C0))]))], V(0, 11), 1, don: a)
            }
            if e { l = isin(Renk(0x38E0FF), -34, 7) + isin(Renk(0xFFC93C), 34, 7) + isin(Renk(0xFF4FC8), 0, 8) } else { l = isin(r, 0, 10) + [hat([V(-9.6, -14), V(-7.6, -9), V(-9.6, -4), V(-7.6, 1)], r, 1.6), hat([V(9.6, -14), V(7.6, -9), V(9.6, -4), V(7.6, 1)], r, 1.6)] }
            l += [Katman(Yol.yildiz(V(0, 11), 9, 3.2, e ? 8 : 6), .radyal(V(0, 11), 9, [(0, .beyaz), (0.4, cekirdek), (1, r)]), cizgi: Renk(0x7A1E62), kalinlik: 1.1)]
        case .hortum:
            let k = e ? Renk(0xF09A6A) : r, n = 6
            for i in (0..<n).reversed() { let t = Double(i) / Double(n - 1), y = 14 - t * 26, w = 3.4 + t * t * 7 + t * 5.6, x = sin(t * 5.2) * 2.4
                l += [Katman(Yol.elips(V(x, y), w, 2.9 + t * 1.6, don: -7), .dogrusal(V(x - w, y), V(x + w, y), [(0, .beyaz), (0.4, k), (1, k.koyu(0.5))]), cizgi: Renk(e ? 0x5A1A2E : 0x5E3A20), kalinlik: 1.3)]
                if i == n - 1 { l += [Katman(Yol.elips(V(x, y - 0.4), w * 0.7, 2.6, don: -7), .radyal(V(x, y), w * 0.7, [(0, Renk(0x3A1A1A)), (1, k.koyu(0.45))]))] } else { l.append(hat([V(x - w * 0.7, y + 0.5), V(x - w * 0.1, y + 1.7 + t), V(x + w * 0.5, y + 1)], cekirdek, 1)) } }
            for (q, u) in [(V(-13, 5), 2.0), (V(12, 8), 1.7), (V(-9, 14), 1.4)] { l.append(Katman(Yol.cokgen([V(-1, -0.6), V(0.3, -1), V(1, 0.2), V(0, 1), V(-0.9, 0.6)]).tasi(q, olcek: V(u, u)), k, cizgi: Renk(0x4A2A1C), kalinlik: 0.8)) }
            if e { for d in [V(-13, -1), V(13.5, 0)] { l.append(Katman(simsekYol(8).tasi(d), .dogrusal(d + V(0, -8), d + V(0, 8), [(0, .beyaz), (1, Renk(0xB08AFF))]), cizgi: Renk(0x3A1A7A), kalinlik: 1.1, isima: (Renk(0x9B7BFF), 3))) } }
        case .sahin:
            if e { l = yerles(m, V(-11, 7.5), 0.72, don: -14) + yerles(m, V(11, 7.5), 0.72, don: 14) + yerles(m, V(0, 14), 0.52) + yerles(b, V(0, -5), 0.98) } else { l = yerles(m, .sifir, 1.5, don: 14) }
        case .mizrak:
            if e { l = yerles(b, V(0, 1.4), 0.66, don: 0); l = yerles(m, V(-9, 4), 0.58, don: -24) + yerles(m, V(9, 4), 0.58, don: 24) + l } else { l = yerles(m, .sifir, 0.9, don: 38) }
        }
        return Resim(e ? s.evrimAd : s.ad, [Parca(yerles(madalyon(r, e), .sifir, e ? 0.965 : 1)), Parca(l, hareket: [.nefes(oran: 0.03, hiz: 0.5)])])
    }
}
