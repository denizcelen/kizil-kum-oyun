import Foundation

// Devler (2): Tuz Kalesi, Ay Kurdu, Obsidyen Dev, Kum Tanrısı. Hepsi aşağı (+y), oyuncuya bakar.

enum BossResim2 {
    static func al(_ b: Boss) -> Resim? {
        switch b {
        case .kale: return kale()
        case .aykurdu: return aykurdu()
        case .obsidyen: return obsidyen()
        case .tanri: return tanri()
        default: return nil
        }
    }
    static func nokta(_ b: Boss) -> BossNokta? {
        switch b {
        case .kale: return BossNokta(carp: [(V(0, 26), 46), (V(-46, 26), 32), (V(46, 26), 32), (V(0, -40), 30), (V(-104, 58), 28), (V(104, 58), 28)], agiz: [V(0, 70), V(-94, 88), V(94, 88)])
        case .aykurdu: return BossNokta(carp: [(V(0, 22), 44), (V(-42, -6), 32), (V(42, -6), 32), (V(0, -34), 38), (V(-62, 66), 20), (V(62, 66), 20)], agiz: [V(0, 60), V(-64, 84), V(64, 84)])
        case .obsidyen: return BossNokta(carp: [(V(0, -14), 42), (V(-62, -40), 34), (V(62, -40), 34), (V(0, -64), 24), (V(0, 44), 24), (V(-98, 46), 28), (V(98, 46), 28)], agiz: [V(0, -4), V(-98, 74), V(98, 74), V(0, -44)])
        case .tanri: return BossNokta(carp: [(V(0, -28), 52), (V(0, 26), 46), (V(-40, 4), 34), (V(40, 4), 34), (V(0, 72), 26), (V(-108, 46), 32), (V(108, 46), 32)], agiz: [V(0, 48), V(-108, 88), V(108, 88), V(0, -64)])
        default: return nil
        }
    }
}

// MARK: - Yardımcılar

fileprivate typealias R = Renk
/// Eşit aralıklı doğrusal degrade
fileprivate func dog(_ a: V, _ b: V, _ r: [Renk]) -> Dolgu {
    let k = Double(max(1, r.count - 1))
    return .dogrusal(a, b, r.enumerated().map { (Double($0.offset) / k, $0.element) })
}
fileprivate func isi(_ m: V, _ yc: Double, _ r: [Renk]) -> Dolgu {
    let k = Double(max(1, r.count - 1))
    return .radyal(m, yc, r.enumerated().map { (Double($0.offset) / k, $0.element) })
}
/// Yumuşak eğri; `kose` sıralarındaki noktalar sivri kalır
fileprivate func sekil(_ n: [V], _ kose: Set<Int> = [], _ g: Double = 1) -> Yol {
    var y = Yol(); let k = n.count
    y.git(n[0].x, n[0].y)
    func teg(_ i: Int) -> V { kose.contains(i) ? .sifir : (n[(i + 1) % k] - n[(i - 1 + k) % k]) * (g / 6) }
    for i in 0..<k {
        let j = (i + 1) % k
        y.kubik(n[i] + teg(i), n[j] - teg(j), n[j])
    }
    y.kapat(); return y
}
/// Sağ yarıdan simetrik biçim; ilk ve son nokta eksende (x=0)
fileprivate func esli(_ n: [V], _ kose: Set<Int> = [], _ g: Double = 1) -> Yol {
    var t = n, s = kose; let k = n.count
    for i in stride(from: k - 2, through: 1, by: -1) { if kose.contains(i) { s.insert(t.count) }; t.append(V(-n[i].x, n[i].y)) }
    return sekil(t, s, g)
}
fileprivate func cizik(_ n: [V], _ r: Renk, _ k: Double, isima: (Renk, Double)? = nil) -> Katman {
    Katman(cizgi: n.count > 2 ? Yol.egri(n, kapali: false) : Yol.cokgen(n, kapali: false), r, k, isima: isima)
}
fileprivate func kucult(_ y: Yol, _ o: Double, _ d: V = .sifir) -> Yol {
    let (a, b) = y.sinir, m = (a + b) * 0.5
    return y.tasi(m - m * o + d, olcek: V(o, o))
}
/// Dolgun biçim: koyu kenar + üstte ışıklı iç
fileprivate func hacim(_ y: Yol, _ r: Renk, _ kontur: Renk, kal: Double = 1.6, ic: Double = 0.88) -> [Katman] {
    let (a, b) = y.sinir, d = b - a
    let k = kucult(y, ic, V(-d.x * 0.02, -d.y * 0.03))
    return [Katman(y, dog(a, b, [r.koyu(0.15), r.koyu(0.55)]), cizgi: kontur, kalinlik: kal),
            Katman(k, dog(a, V(a.x + d.x * 0.7, b.y), [r.acik(0.5), r, r.koyu(0.35)]))]
}
/// Işık sol üstten: yüzeyleri tepe noktasına giden kesme taş
fileprivate func kesme(_ n: [V], _ tepe: V, _ r: Renk, _ kontur: Renk, kal: Double = 1.6, ac: Double = 0.5, ko: Double = 0.6) -> [Katman] {
    var alan = 0.0; for i in n.indices { let p = n[i], q = n[(i + 1) % n.count]; alan += p.x * q.y - q.x * p.y }
    let yon = alan > 0 ? 1.0 : -1.0, l = V(-0.55, -0.835)
    var c = [Katman(Yol.cokgen(n), r, cizgi: kontur, kalinlik: kal * 2)]
    for i in n.indices {
        let p = n[i], q = n[(i + 1) % n.count], e = (q - p).birim
        let nn = V(e.y * yon, -e.x * yon), t = nn.x * l.x + nn.y * l.y
        let u = t > 0 ? r.acik(t * ac) : r.koyu(-t * ko)
        c.append(Katman(Yol.cokgen([p, q, tepe]), dog((p + q) * 0.5, tepe, [u, u.karis(r, 0.45)]), cizgi: u.karis(r, 0.2), kalinlik: 0.3))
    }
    return c
}
/// Çevresi kürk/alev püskülü olan halka biçim
fileprivate func puskul(_ m: V, _ rx: Double, _ ry: Double, _ n: Int, uzun: (Int) -> Double, savrul: Double = 0.25, a0: Double = 0) -> Yol {
    var y = Yol(); let ad = 2 * Double.pi / Double(n)
    func p(_ a: Double, _ u: Double) -> V { V(m.x + cos(a) * rx * u, m.y + sin(a) * ry * u) }
    for i in 0..<n {
        let a = a0 + Double(i) * ad, u = uzun(i), yan = cos(a + ad / 2) >= 0 ? 1.0 : -1.0
        let uc = p(a + ad * (0.5 + savrul * yan), 1 + u)
        if i == 0 { let b = p(a, 1); y.git(b.x, b.y) }
        y.kubik(p(a + ad * 0.05, 1 + u * 0.35), p(a + ad * (0.3 + savrul * yan), 1 + u * 0.7), uc)
        y.kubik(p(a + ad * (0.7 + savrul * yan), 1 + u * 0.6), p(a + ad * 0.95, 1 + u * 0.3), p(a + ad, 1))
    }
    y.kapat(); return y
}
/// Kenarı görünmeden sönen yuvarlak ışıma
fileprivate func parla(_ m: V, _ rx: Double, _ ry: Double, _ r: Renk, _ gucu: Double) -> Katman {
    let u = (rx + ry) / 2
    return Katman(Yol.daire(m, u), .radyal(m, u, [(0, r.saydam(gucu)), (0.35, r.saydam(gucu * 0.6)), (0.7, r.saydam(gucu * 0.18)), (1, r.saydam(0))]))
}

// MARK: - Tuz Kalesi

fileprivate func kale() -> Resim {
    let kon = R(0x43142F), kab = R(0xE4647F), tuz = R(0xF7DCE6), cam = R(0x6FE3DC), mor = R(0xB79AD6)

    func bacak(_ b: V, _ diz: V, _ uc: V, _ faz: Double) -> Parca {
        let k = diz - b, u = uc - b
        let ust = Yol.uzuv([.sifir, k * 0.5 + V(0, -3), k], [15, 14, 12])
        let alt = sekil([k + V(-3, -7), k + V(6, -4), k * 0.35 + u * 0.65 + V(5, -1), u, k * 0.4 + u * 0.6 + V(-5, 1), k + V(-6, 4)], [3])
        return Parca(b, hareket: [.sallan(derece: 5, hiz: 0.55, faz: faz)], [
            Katman(alt, dog(k, u, [kab.acik(0.1), kab.koyu(0.25), R(0x7E2A52)]), cizgi: kon, kalinlik: 1.6),
            cizik([k + V(1, -3), k * 0.4 + u * 0.6 + V(1, -2)], kab.acik(0.55).saydam(0.7), 1.6),
            Katman(ust, dog(V(0, -9), V(0, 9), [kab.acik(0.35), kab, kab.koyu(0.45)]), cizgi: kon, kalinlik: 1.6),
            Katman(Yol.elips(k, 7.5, 7), isi(k + V(-2, -3), 9, [tuz, kab.acik(0.2), kab.koyu(0.3)]), cizgi: kon, kalinlik: 1.4)])
    }
    // Tuz kristali kule: iki yüz, külah, mazgal, ışıklı pencere
    func kule(_ x: Double, _ t: Double, _ w: Double, _ h: Double, _ kul: Double, _ pen: Int, _ r: Renk) -> [Katman] {
        let u = t - h, s = x + w * 0.12
        var c: [Katman] = [
            Katman(Yol.cokgen([V(x - w / 2, u), V(x + w / 2, u), V(x + w * 0.58, t), V(x - w * 0.58, t)]), r, cizgi: kon, kalinlik: 2.4),
            Katman(Yol.cokgen([V(x - w / 2, u), V(s, u), V(s, t), V(x - w * 0.58, t)]), dog(V(x, u), V(x, t), [r.acik(0.75), r, r.karis(kab, 0.35)])),
            Katman(Yol.cokgen([V(s, u), V(x + w / 2, u), V(x + w * 0.58, t), V(s, t)]), dog(V(x, u), V(x, t), [r.karis(mor, 0.55), r.karis(mor, 0.8).koyu(0.12), R(0x9A5C93)])),
            Katman(Yol.cokgen([V(x - w * 0.62, u), V(x, u - kul), V(x + w * 0.62, u), V(x + w * 0.4, u + 4), V(x - w * 0.4, u + 4)]), kab, cizgi: kon, kalinlik: 2.4),
            Katman(Yol.cokgen([V(x - w * 0.62, u), V(x, u - kul), V(s, u + 4), V(x - w * 0.4, u + 4)]), dog(V(x, u - kul), V(x, u + 4), [.beyaz, cam.acik(0.35), cam.koyu(0.05)])),
            Katman(Yol.cokgen([V(x, u - kul), V(x + w * 0.62, u), V(x + w * 0.4, u + 4), V(s, u + 4)]), dog(V(x, u - kul), V(x, u + 4), [cam, R(0x2B93A8), R(0x255C86)]))]
        for i in 0..<pen {
            let y = u + 11 + Double(i) * 12
            c.append(Katman(sekil([V(x - w * 0.16, y - 4), V(x - w * 0.02, y), V(x - w * 0.02, y + 4), V(x - w * 0.3, y + 4), V(x - w * 0.3, y)], [0, 2, 3]), R(0xFFC95A), cizgi: R(0x9A4A3A), kalinlik: 0.7, isima: (R(0xFFB040, 0.8), 3)))
        }
        return c
    }
    func kristal(_ d: V, _ aci: Double, _ w: Double, _ h: Double, _ r: Renk) -> [Katman] {
        func t(_ x: Double, _ y: Double) -> V { V(x, y).don(aci * derece) + d }
        return kesme([t(-w / 2, 4), t(-w / 2, -h * 0.7), t(-w * 0.1, -h), t(w / 2, -h * 0.62), t(w / 2, 4)], t(-w * 0.08, -h * 0.55), r, kon, kal: 1.2, ac: 0.7, ko: 0.45)
    }
    let pembe = R(0xF2B3CC), lila = R(0xCDB2E8)
    let arkaKristal = Parca(V(0, -4), kristal(V(-52, 4), -38, 15, 44, lila) + kristal(V(52, 4), 38, 15, 44, lila) + kristal(V(-38, -2), -20, 15, 52, pembe) + kristal(V(38, -2), 20, 15, 52, pembe))
    let sehir = Parca(kule(-21, -14, 15, 46, 15, 2, tuz) + kule(21, -14, 15, 46, 15, 2, tuz) + kule(0, -8, 20, 62, 22, 3, tuz) + kule(-38, -6, 13, 26, 12, 1, tuz) + kule(38, -6, 13, 26, 12, 1, tuz))
    // Sur
    var surK: [Katman] = []
    let sur = Yol.cokgen([V(-52, -12), V(-52, -20), V(-46, -20), V(-46, -16), V(-38, -14), V(-38, -19), V(-30, -18), V(-30, -13), V(-20, -11), V(-20, -17), V(-12, -17), V(-12, -11), V(12, -11), V(12, -17), V(20, -17), V(20, -11), V(30, -13), V(30, -18), V(38, -19), V(38, -14), V(46, -16), V(46, -20), V(52, -20), V(52, -12), V(54, 4), V(0, 14), V(-54, 4)])
    surK.append(Katman(sur, dog(V(-50, -20), V(50, 12), [.beyaz, tuz, R(0xC99BC4), R(0x9C6BA6)]), cizgi: kon, kalinlik: 1.6))
    surK.append(Katman(sekil([V(0, -12), V(7, -4), V(7, 9), V(-7, 9), V(-7, -4)], [0, 2, 3]), dog(V(0, -12), V(0, 9), [R(0xFFE9A0), R(0xFF9A3C)]), cizgi: R(0x8B3A46), kalinlik: 1.6, isima: (R(0xFFB040, 0.7), 5)))
    for x in [-42.0, -28, 28, 42] { surK.append(Katman(Yol.kutu(V(x, -5), 4, 6, kose: 1.8), R(0xFFC95A), cizgi: R(0x9A4A3A), kalinlik: 0.8)) }

    // Kabuk
    let kabuk = esli([V(0, -16), V(34, -13), V(62, -4), V(80, 14), V(92, 20), V(79, 30), V(80, 43), V(65, 46), V(58, 58), V(42, 54), V(24, 58), V(0, 54)], [4, 6, 8])
    var kabukK = [Katman(kabuk, dog(V(-40, -16), V(30, 60), [kab.acik(0.45), kab, kab.koyu(0.35), R(0x7A2450)]), cizgi: kon, kalinlik: 2.2),
                  Katman(esli([V(0, -14), V(32, -11), V(58, -2), V(70, 14), V(62, 30), V(36, 40), V(0, 43)]), isi(V(-22, -4), 80, [kab.acik(0.55), kab.acik(0.12), kab.koyu(0.18)])),
                  cizik([V(-76, 13), V(-58, -4), V(-34, -12)], R(0xFFE3E6, 0.9), 2),
                  // tuz kabuğu: beyaz birikinti
                  Katman(esli([V(0, 20), V(9, 14), V(20, 17), V(34, 10), V(48, 13), V(60, 3), V(56, -8), V(30, -14), V(0, -16)]), dog(V(-40, -10), V(40, 20), [.beyaz, tuz, R(0xDDA6C6)]))]
    for (x, y, b) in [(-56.0, 24.0, 5.0), (-46, 33, 3.4), (57, 24, 5), (47, 33, 3.4), (-66, 33, 3), (66, 33, 3)] {
        kabukK.append(Katman(Yol.elips(V(x, y), b, b * 0.85), isi(V(x - 1, y - 1), b * 1.2, [tuz, kab.acik(0.3)]), cizgi: kab.koyu(0.35), kalinlik: 1))
    }
    // Yüz
    let yuz = Parca(V(0, 56), hareket: [.kay(dx: 0, dy: 1, hiz: 0.6)], [
        Katman(esli([V(0, -12), V(26, -10), V(36, 2), V(26, 16), V(12, 22), V(0, 23)]), dog(V(-20, -12), V(16, 24), [kab, R(0xA83A62), R(0x651D48)]), cizgi: kon, kalinlik: 1.8),
        Katman(esli([V(0, 2), V(13, 4), V(16, 11), V(8, 18), V(0, 19)]), isi(V(0, 12), 15, [R(0xFF9A5A), R(0xB32445), R(0x37081F)]), cizgi: kon, kalinlik: 1.4),
        Katman(Yol.cokgen([V(-11, 4), V(-7, 10), V(-4, 4), V(0, 10), V(4, 4), V(7, 10), V(11, 4)]), dog(V(0, 3), V(0, 10), [.beyaz, tuz]), cizgi: kon, kalinlik: 0.9)])
    let cene = Parca(V(19, 63), hareket: [.sallan(derece: 13, hiz: 1.1)], [
        Katman(sekil([V(-3, -6), V(7, -5), V(9, 6), V(2, 17), V(-13, 22), V(-5, 12), V(-4, 4)], [4]), dog(V(-4, -6), V(6, 20), [kab.acik(0.5), kab, kab.koyu(0.4)]), cizgi: kon, kalinlik: 1.5)])
    let goz = Parca(V(19, 50), hareket: [.sallan(derece: 6, hiz: 0.45)], [
        Katman(Yol.uzuv([V(0, 4), V(2, -6), V(3, -13)], [9, 8, 9]), dog(V(-4, 0), V(6, 0), [kab.acik(0.3), kab.koyu(0.3)]), cizgi: kon, kalinlik: 1.5),
        Katman(Yol.daire(V(3, -15), 11), isi(V(0, -19), 15, [.beyaz, R(0xFFF3C9), R(0xF2A93C)]), cizgi: kon, kalinlik: 1.8, isima: (R(0xFFC24D, 0.6), 5)),
        Katman(Yol.elips(V(1, -12), 4, 6), R(0x3A0A24)),
        Katman(Yol.daire(V(-1.5, -16), 2.2), .beyaz),
        Katman(sekil([V(-13, -11), V(-8, -23), V(6, -31), V(20, -27), V(12, -20), V(0, -16)], [0, 3]), dog(V(-6, -28), V(14, -14), [kab.acik(0.45), kab, kab.koyu(0.35)]), cizgi: kon, kalinlik: 1.5)])

    // Kıskaç
    let kol = Parca(V(66, 36), hareket: [.sallan(derece: 4, hiz: 0.4)], [
        Katman(Yol.uzuv([V(-6, 0), V(16, -12), V(37, -7)], [20, 20, 18]), dog(V(0, -20), V(8, 10), [kab.acik(0.4), kab, kab.koyu(0.45)]), cizgi: kon, kalinlik: 1.8),
        Katman(Yol.elips(V(12, -11), 5, 4), tuz, cizgi: kab.koyu(0.3), kalinlik: 1)])
    let kiskac = Parca(V(102, 30), hareket: [.sallan(derece: 4, hiz: 0.4)], [
        Katman(sekil([V(-16, 4), V(-10, -10), V(8, -13), V(23, -3), V(29, 16), V(25, 38), V(8, 60), V(-10, 66), V(4, 48), V(7, 40), V(2, 36), V(5, 27), V(-6, 24), V(-18, 18)], [7, 8, 9, 10, 11]), dog(V(-10, -10), V(26, 50), [kab.acik(0.45), kab, kab.koyu(0.2), R(0x8A2A58)]), cizgi: kon, kalinlik: 2.2),
        Katman(sekil([V(-10, 1), V(-5, -7), V(7, -9), V(17, -1), V(22, 14), V(10, 12), V(-4, 12)]), isi(V(0, -4), 26, [kab.acik(0.7), kab.acik(0.15).saydam(0)])),
        cizik([V(25, 14), V(21, 36), V(8, 54)], R(0xFFB3B8, 0.75), 2)]
        + kristal(V(14, -6), 22, 9, 17, tuz) + kristal(V(4, -9), -6, 10, 21, pembe) + kristal(V(22, 4), 48, 8, 14, lila))
    let parmak = Parca(V(91, 46), hareket: [.sallan(derece: 14, hiz: 0.8)], [
        Katman(sekil([V(-7, -8), V(5, -7), V(8, 4), V(3, 12), V(6, 18), V(0, 24), V(2, 40), V(-10, 26), V(-14, 8)], [3, 4, 5, 6]), dog(V(-12, -6), V(6, 30), [kab.acik(0.5), kab, kab.koyu(0.4)]), cizgi: kon, kalinlik: 1.9),
        cizik([V(-10, 6), V(-7, 23), V(-2, 32)], R(0xFFD5D8, 0.8), 1.8)])
    let isilti = Parca(V(0, -46), hareket: [.yanip(alt: 0.35, hiz: 0.5)], isik: true, [
        parla(V(0, 0), 62, 50, R(0xFFB27A), 0.35),
        Katman(Yol.yildiz(V(0, -46), 9, 1.4, 4), R(0xFFFFFF, 0.95)), Katman(Yol.yildiz(V(-45, -4), 6, 1, 4), R(0xD9FFFA, 0.9))])
    let isilti2 = Parca(V(0, -40), hareket: [.yanip(alt: 0, hiz: 0.7, faz: 0.5)], isik: true, [
        Katman(Yol.yildiz(V(22, -32), 7, 1.1, 4), R(0xFFFFFF, 0.95)), Katman(Yol.yildiz(V(-21, -34), 5, 0.9, 4), R(0xD9FFFA, 0.9)), Katman(Yol.yildiz(V(54, 2), 6, 1, 4), R(0xFFFFFF, 0.9))])
    let b1 = bacak(V(54, 2), V(94, -26), V(118, -4), 0), b2 = bacak(V(62, 14), V(106, -8), V(127, 18), 0.35), b3 = bacak(V(50, -6), V(78, -44), V(104, -34), 0.7)
    var p: [Parca] = [b3, b3.ayna, b1, b1.ayna, b2, b2.ayna, kol, kol.ayna, arkaKristal]
    p += [Parca(kabukK), sehir, Parca(surK), isilti, isilti2, yuz, cene, cene.ayna, goz, goz.ayna, parmak, parmak.ayna, kiskac, kiskac.ayna]
    return Resim("kale", p)
}

// MARK: - Ay Kurdu

fileprivate func aykurdu() -> Resim {
    let kon = R(0x0C1033), post = R(0x3A4FA3), koy = R(0x1E2867), ay = R(0xCFE4FF), mavi = R(0x7FB2FF)
    let hale = Parca(V(0, -20), hareket: [.nefes(oran: 0.025, hiz: 0.3)], [
        Katman(Yol.daire(.sifir, 66), isi(V(-16, -18), 95, [R(0xFFFFFF), R(0xE4EFFF), R(0x9DBDF5), R(0x6D8CE0)]), cizgi: R(0xF4F9FF), kalinlik: 2, isima: (R(0x86B4FF, 0.9), 9)),
        Katman(Yol.elips(V(-38, -30), 11, 9), R(0x8FAEE8, 0.55)), Katman(Yol.elips(V(34, -44), 8, 7), R(0x8FAEE8, 0.5)), Katman(Yol.elips(V(48, -14), 6, 6), R(0x8FAEE8, 0.45)), Katman(Yol.elips(V(-8, -56), 7, 5), R(0x8FAEE8, 0.45))])
    var halka: [Katman] = [Katman(cizgi: Yol.daire(.sifir, 75), R(0xA9C9FF, 0.75), 1.2)]
    for i in 0..<12 { let a = Double(i) * .pi / 6; halka.append(Katman(Yol.yildiz(V.aci(a, 75), i % 3 == 0 ? 5 : 3, 1, 4, don: a / derece), R(0xEAF4FF, 0.95))) }
    let hal = Parca(V(0, -20), hareket: [.don(derece: 8)], isik: true, halka)

    let kuyruk = Parca(V(52, -8), hareket: [.sallan(derece: 7, hiz: 0.45)], [
        Katman(sekil([V(-4, 6), V(12, -2), V(19, -16), V(16, -34), V(20, -52), V(34, -66), V(56, -76), V(51, -62), V(66, -58), V(58, -46), V(70, -36), V(59, -28), V(66, -14), V(52, -6), V(38, 14), V(16, 24), V(-2, 22)], [6, 8, 10, 12]), dog(V(20, 24), V(40, -70), [koy, post.koyu(0.1), post, mavi]), cizgi: kon, kalinlik: 2),
        Katman(sekil([V(19, -40), V(22, -52), V(35, -64), V(53, -73), V(48, -60), V(61, -56), V(52, -45), V(42, -38), V(40, -46), V(32, -34), V(28, -44)], [3, 5, 7, 8, 9, 10]), dog(V(20, -60), V(52, -40), [.beyaz, ay, mavi])),
        cizik([V(14, 6), V(30, -6), V(36, -24)], mavi.saydam(0.7), 2.4), cizik([V(28, 10), V(46, -6), V(52, -22)], mavi.saydam(0.5), 1.8)])
    let govde = Parca(hareket: [.nefes(oran: 0.015, hiz: 0.4)], [
        Katman(esli([V(0, -62), V(28, -58), V(56, -40), V(80, -22), V(84, 8), V(76, 34), V(44, 42), V(0, 44)]), dog(V(-50, -60), V(40, 44), [post.acik(0.25), post, koy, kon]), cizgi: kon, kalinlik: 2.2),
        cizik([V(-78, -18), V(-56, -38), V(-30, -56)], ay.saydam(0.75), 2.2)])
    let on = Parca(V(58, 0), hareket: [.sallan(derece: 2.5, hiz: 0.4)], [
        Katman(sekil([V(-18, -20), V(6, -28), V(26, -12), V(28, 14), V(36, 20), V(24, 32), V(26, 56), V(-12, 56), V(-14, 30), V(-24, 10)], [4]), dog(V(-14, -24), V(20, 56), [post.acik(0.35), post, koy]), cizgi: kon, kalinlik: 2),
        Katman(sekil([V(-14, 66), V(-15, 56), V(-4, 48), V(12, 46), V(26, 53), V(30, 66), V(24, 76), V(-10, 76)]), dog(V(-12, 46), V(20, 78), [post.acik(0.5), post, koy]), cizgi: kon, kalinlik: 2),
        Katman(sekil([V(-12, 70), V(-3, 70), V(-7, 90)], [0, 1, 2]), dog(V(0, 70), V(0, 90), [.beyaz, mavi]), cizgi: kon, kalinlik: 1.4),
        Katman(sekil([V(1, 72), V(12, 72), V(7, 94)], [0, 1, 2]), dog(V(0, 70), V(0, 92), [.beyaz, mavi]), cizgi: kon, kalinlik: 1.4),
        Katman(sekil([V(16, 71), V(26, 69), V(24, 89)], [0, 1, 2]), dog(V(0, 70), V(0, 90), [.beyaz, mavi]), cizgi: kon, kalinlik: 1.4),
        cizik([V(0, 58), V(-1, 66)], kon.saydam(0.8), 1.6), cizik([V(14, 57), V(15, 66)], kon.saydam(0.8), 1.6),
        cizik([V(4, -14), V(16, 0), V(16, 20)], mavi.saydam(0.7), 2)])
    func yele(_ rx: Double, _ ry: Double, _ n: Int, _ u: Double, _ r: [Renk], _ kal: Double, _ a0: Double) -> [Katman] {
        [Katman(puskul(.sifir, rx, ry, n, uzun: { u * ($0 % 2 == 0 ? 1 : 0.72) }, savrul: 0.18, a0: a0), isi(.sifir, rx * (1 + u), r), cizgi: kon, kalinlik: kal)]
    }
    let y1 = Parca(V(0, 4), hareket: [.nefes(oran: 0.025, hiz: 0.7), .sallan(derece: 1.5, hiz: 0.35)], yele(56, 50, 16, 0.42, [koy, koy, post, mavi, ay], 2, 0.1))
    let y2 = Parca(V(0, 8), hareket: [.nefes(oran: 0.03, hiz: 0.7, faz: 0.3), .sallan(derece: 1.5, hiz: 0.35, faz: 0.5)], yele(45, 41, 14, 0.38, [koy, koy, post.koyu(0.1), post.acik(0.15), mavi], 1.6, 0.3))
    let kulak = Parca(V(25, -14), hareket: [.sallan(derece: 5, hiz: 0.8)], [
        Katman(sekil([V(-13, 6), V(-6, -14), V(13, -38), V(17, -14), V(13, 10)], [2]), dog(V(-8, -30), V(14, 8), [post.acik(0.4), post, koy]), cizgi: kon, kalinlik: 2),
        Katman(sekil([V(-5, 4), V(1, -12), V(11, -27), V(11, -8), V(7, 6)], [2]), dog(V(4, -26), V(4, 6), [R(0xE9A9D8), R(0x7A4AA0), koy]))])
    let cene = Parca(V(0, 50), hareket: [.kay(dx: 0, dy: 3, hiz: 0.6)], [
        Katman(esli([V(0, -10), V(17, -8), V(18, 4), V(12, 17), V(0, 22)]), dog(V(-12, 0), V(10, 22), [post.acik(0.15), post.koyu(0.2), koy]), cizgi: kon, kalinlik: 1.9),
        Katman(esli([V(0, -8), V(13, -6), V(13, 4), V(8, 12), V(0, 14)]), dog(V(0, -8), V(0, 14), [R(0x2A0B3C), R(0x8E2A66)]), cizgi: kon, kalinlik: 1),
        Katman(esli([V(0, -2), V(7, 0), V(6, 9), V(0, 12)]), dog(V(0, -2), V(0, 12), [R(0xC24A86), R(0xFF8FB4)])),
        Katman(sekil([V(8, 11), V(13, 5), V(13, -7)], [0, 2]), .beyaz, cizgi: kon, kalinlik: 1), Katman(sekil([V(-8, 11), V(-13, 5), V(-13, -7)], [0, 2]), .beyaz, cizgi: kon, kalinlik: 1)])
    let bas = Parca(V(0, 14), [
        Katman(esli([V(0, -34), V(18, -34), V(36, -20), V(42, -2), V(54, 8), V(41, 13), V(46, 26), V(32, 24), V(22, 32), V(20, 42), V(10, 47), V(0, 45)], [4, 6]), dog(V(-26, -34), V(18, 46), [post.acik(0.35), post, post.koyu(0.25), koy]), cizgi: kon, kalinlik: 2.2),
        // açık yüz maskesi
        Katman(sekil([V(12, 4), V(24, 8), V(38, 0), V(48, 9), V(36, 12), V(39, 21), V(28, 20), V(19, 29), V(15, 18)], [3, 5]), dog(V(12, 0), V(36, 28), [ay, mavi, post])),
        Katman(sekil([V(-12, 4), V(-24, 8), V(-38, 0), V(-48, 9), V(-36, 12), V(-39, 21), V(-28, 20), V(-19, 29), V(-15, 18)], [3, 5]), dog(V(-40, 0), V(-10, 28), [.beyaz, ay, mavi])),
        // burun köprüsü ve namlu
        Katman(esli([V(0, -14), V(9, -8), V(10, 8), V(17, 24), V(17, 36), V(8, 41), V(0, 38)]), dog(V(-14, -10), V(14, 40), [ay, mavi, post, post.koyu(0.2)]), cizgi: koy, kalinlik: 1),
        Katman(sekil([V(5, 38), V(15, 35), V(12, 51)], [0, 1, 2]), dog(V(0, 36), V(0, 50), [.beyaz, ay]), cizgi: kon, kalinlik: 1.3),
        Katman(sekil([V(-5, 38), V(-15, 35), V(-12, 51)], [0, 1, 2]), dog(V(0, 36), V(0, 50), [.beyaz, ay]), cizgi: kon, kalinlik: 1.3),
        Katman(esli([V(0, 22), V(9, 23), V(8, 31), V(0, 35)]), isi(V(-3, 24), 13, [R(0x7C8AD0), R(0x1A1C48), kon]), cizgi: kon, kalinlik: 1.2),
        cizik([V(10, 26), V(16, 30)], koy.saydam(0.7), 1), cizik([V(-10, 26), V(-16, 30)], koy.saydam(0.7), 1)])
    let goz = Parca(V(22, 12), hareket: [.yanip(alt: 0.75, hiz: 0.7)], [
        Katman(sekil([V(-12, 6), V(-2, -4), V(14, -9), V(12, 2), V(2, 8)], [0, 2]), kon, cizgi: kon, kalinlik: 2),
        Katman(sekil([V(-10, 5), V(-1, -3), V(12, -7), V(10, 1), V(1, 6)], [0, 2]), isi(V(1, 0), 11, [R(0xFFFFE0), R(0xFFE45C), R(0xFF9D2E)]), isima: (R(0xFFD23C, 0.9), 6)),
        Katman(Yol.elips(V(1, 0.5), 1.7, 4.4, don: 20), kon)])
    let kas = Parca(V(22, 4), hareket: [.sallan(derece: 4, hiz: 0.6)], [
        Katman(sekil([V(-17, 10), V(-4, -3), V(18, -14), V(14, -4), V(0, 4)], [0, 2]), dog(V(-10, -8), V(8, 6), [post.acik(0.3), koy]), cizgi: kon, kalinlik: 1.4)])
    var hil = Yol(); hil.git(-11, -9); hil.kubik(V(-13, 12), V(13, 12), V(11, -9)); hil.kubik(V(8, 4), V(-8, 4), V(-11, -9)); hil.kapat()
    let hilal = Parca(V(0, -10), hareket: [.nefes(oran: 0.06, hiz: 0.7)], [
        Katman(hil, dog(V(-8, -8), V(6, 8), [.beyaz, R(0xDDF0FF), R(0x8EE3FF)]), cizgi: R(0x3B6AD8), kalinlik: 1, isima: (R(0x8FE0FF), 7))])
    let par = Parca(V(0, -14), hareket: [.yanip(alt: 0.2, hiz: 0.7)], isik: true, [parla(.sifir, 34, 34, R(0x7FC8FF), 0.6)])
    let toz = Parca(V(0, -24), hareket: [.yanip(alt: 0.1, hiz: 0.5, faz: 0.4)], isik: true, [
        Katman(Yol.yildiz(V(-96, 2), 8, 1.2, 4), R(0xEAF4FF)), Katman(Yol.yildiz(V(-70, -58), 6, 1, 4), R(0xEAF4FF)), Katman(Yol.yildiz(V(104, 34), 7, 1.1, 4), R(0xEAF4FF)), Katman(Yol.yildiz(V(-104, 46), 5, 1, 4), R(0xBFD9FF))])
    return Resim("aykurdu", [hal, hale, kuyruk, govde, on, on.ayna, y1, y2, kulak, kulak.ayna, cene, bas, goz, goz.ayna, kas, kas.ayna, hilal, par, toz])
}
// MARK: - Obsidyen Dev

fileprivate func obsidyen() -> Resim {
    let kon = R(0x150722), mor = R(0x5A3A9E), kara = R(0x36215F), acik = R(0x8D66E8), lav = R(0xFF7A1F), sari = R(0xFFE27A)
    func lavCat(_ n: [V], _ k: Double) -> [Katman] {
        let y = Yol.cokgen(n, kapali: false)
        return [Katman(cizgi: y, R(0xE8391C), k * 1.9, isima: (R(0xFF4A12, 0.9), 5)), Katman(cizgi: y, lav, k * 1.2), Katman(cizgi: y, sari, k * 0.5)]
    }
    let hale = Parca(V(0, -14), hareket: [.yanip(alt: 0.55, hiz: 0.5)], isik: true, [parla(.sifir, 92, 92, R(0xA050FF), 0.6), parla(V(0, 10), 60, 70, R(0xFF5A1E), 0.5)])

    // Çevrede dönen cam kırıkları
    var kir: [Katman] = []
    for i in 0..<7 {
        let a = Double(i) * 2 * .pi / 7 + 0.3, m = V.aci(a, 82 + Double(i % 3) * 4), b = 5.0 + Double(i % 3) * 2.2, q = a + 0.6
        kir += kesme([m + V.aci(q, b * 1.7), m + V.aci(q + 1.7, b * 0.8), m + V.aci(q + 3.2, b * 1.3), m + V.aci(q + 4.7, b * 0.75)], m, i % 2 == 0 ? acik : mor, kon, kal: 1)
    }
    let kirik = Parca(V(0, -4), hareket: [.don(derece: 16)], kir)

    // Omuz: sırt dikenleri + ana blok
    let omuz = Parca(V(66, -46), hareket: [.kay(dx: 1, dy: 2.5, hiz: 0.45)],
        kesme([V(-10, 0), V(-4, -30), V(2, -44), V(9, -24), V(12, 0)], V(2, -20), mor, kon) +
        kesme([V(8, 2), V(20, -26), V(32, -36), V(30, -14), V(24, 8)], V(23, -14), acik, kon) +
        kesme([V(-24, 6), V(-18, -14), V(2, -20), V(24, -12), V(34, 8), V(22, 24), V(-4, 28), V(-20, 20)], V(0, -2), mor, kon, kal: 1.9) +
        lavCat([V(-14, 15), V(-2, 9), V(4, 17), V(18, 10)], 1.7) + [cizik([V(-16, -10), V(2, -16)], R(0xE8D8FF, 0.95), 1.8)])
    let dirsek = Parca(V(92, -2), hareket: [.kay(dx: 1.5, dy: 4, hiz: 0.45, faz: 0.12)],
        kesme([V(-12, -10), V(4, -16), V(15, -6), V(12, 10), V(-2, 16), V(-13, 6)], V(-1, -3), kara.acik(0.1), kon) + lavCat([V(-7, 3), V(1, 0), V(7, 5)], 1.3))
    // Uçan yumruk
    let ates = Parca(V(98, 24), hareket: [.kay(dx: 2, dy: 6, hiz: 0.45, faz: 0.25), .cirpX(oran: 0.25, hiz: 2.2)], isik: true, [parla(V(0, 0), 30, 20, lav, 0.95), parla(V(0, -2), 15, 11, sari, 0.9)])
    var ym = kesme([V(-30, -8), V(-22, -24), V(4, -28), V(25, -20), V(31, 0), V(27, 16), V(-26, 16)], V(-2, -6), mor, kon, kal: 2)
    ym.append(cizik([V(-20, -21), V(4, -25), V(22, -18)], R(0xEADCFF, 0.95), 1.8))
    ym += lavCat([V(-20, -4), V(-8, -10), V(0, -2), V(12, -9), V(22, -2)], 2)
    for (i, x) in [-22.0, -7.5, 7.5, 21.5].enumerated() {
        let u = [30.0, 35, 34, 28][i]
        ym += kesme([V(x - 7.4, 9), V(x + 7.4, 9), V(x + 8, 20), V(x + 4.5, u), V(x - 4.5, u), V(x - 8, 20)], V(x - 1, 17), i % 2 == 0 ? acik.koyu(0.12) : mor.acik(0.08), kon, kal: 1.4)
    }
    ym += kesme([V(-33, 2), V(-24, -3), V(-16, 8), V(-18, 22), V(-28, 24)], V(-25, 8), acik, kon, kal: 1.5)
    let yumruk = Parca(V(98, 46), hareket: [.kay(dx: 2, dy: 6, hiz: 0.45, faz: 0.25), .sallan(derece: 5, hiz: 0.45)], ym)

    // Alt gövde: süzülen sivri parçalar
    let alt = Parca(V(0, 52), hareket: [.kay(dx: 0, dy: 3, hiz: 0.5, faz: 0.3)],
        kesme([V(-22, -10), V(0, -15), V(22, -10), V(15, 8), V(0, 14), V(-15, 8)], V(-3, -4), kara.acik(0.12), kon) + lavCat([V(-11, -2), V(-2, 2), V(5, -4), V(12, 1)], 1.5))
    let uc = Parca(V(0, 72), hareket: [.kay(dx: 0, dy: 4, hiz: 0.5, faz: 0.45)],
        kesme([V(-12, -3), V(0, -7), V(12, -3), V(5, 14), V(0, 25), V(-6, 12)], V(-1, 2), mor, kon))
    let yan = Parca(V(26, 48), hareket: [.kay(dx: 2, dy: 3, hiz: 0.5, faz: 0.6)],
        kesme([V(-6, -10), V(7, -13), V(9, 2), V(1, 19), V(-5, 6)], V(1, -3), acik, kon, kal: 1.4))

    // Gövde levhaları
    var gk: [Katman] = [Katman(Yol.cokgen([V(-56, -52), V(-22, -62), V(22, -62), V(56, -52), V(58, -22), V(38, 14), V(22, 40), V(-22, 40), V(-38, 14), V(-58, -22)]), dog(V(0, -60), V(0, 40), [kon, R(0x5A1230), kon]), cizgi: kon, kalinlik: 3)]
    let sag = [V(6, -50), V(24, -58), V(54, -48), V(55, -24), V(38, 0), V(20, -6), V(15, -26)]
    gk += kesme(sag.map { V(-$0.x, $0.y) }, V(-32, -34), mor.acik(0.05), kon, kal: 1.7)
    gk += kesme(sag, V(29, -34), mor, kon, kal: 1.7)
    let kar = [V(20, 6), V(37, 6), V(29, 24), V(20, 37), V(5, 38), V(8, 22)]
    gk += kesme(kar.map { V(-$0.x, $0.y) }, V(-20, 21), mor, kon, kal: 1.5) + kesme(kar, V(19, 21), kara.acik(0.1), kon, kal: 1.5)
    gk += [cizik([V(-50, -45), V(-24, -54), V(-9, -47)], R(0xF0E4FF, 0.95), 1.9), cizik([V(27, -54), V(50, -46)], R(0xC9A8FF, 0.9), 1.5),
           Katman(Yol.cokgen([V(-46, -40), V(-34, -44), V(-42, -26)]), R(0xFFFFFF, 0.4))]
    gk += lavCat([V(-19, -16), V(-30, -20), V(-37, -14), V(-49, -20)], 1.5) + lavCat([V(19, -16), V(30, -22), V(38, -15), V(49, -20)], 1.5)
    gk += lavCat([V(0, 14), V(-3, 23), V(3, 30), V(0, 38)], 1.8)
    let govde = Parca(hareket: [.kay(dx: 0, dy: 1.2, hiz: 0.45)], gk)
    let cek = Parca(V(0, -9), hareket: [.nefes(oran: 0.08, hiz: 0.9)], [
        Katman(Yol.cokgen([V(0, -25), V(19, -13), V(21, 9), V(0, 25), V(-21, 9), V(-19, -13)]), dog(V(0, -25), V(0, 25), [R(0x4A1030), R(0x2A0820)]), cizgi: kon, kalinlik: 2, isima: (R(0xFF5A1E, 0.8), 8)),
        Katman(Yol.cokgen([V(0, -19), V(14.5, -10), V(16, 7), V(0, 19), V(-16, 7), V(-14.5, -10)]), isi(V(-1, -2), 20, [R(0xFFFFE8), sari, lav, R(0xD42A18)]), cizgi: R(0xFFB04A), kalinlik: 1.4, isima: (R(0xFF7A1F), 6)),
        Katman(sekil([V(-9, 4), V(-5, -9), V(3, -6), V(9, -8), V(6, 4), V(0, 2)]), R(0xFFFFFF, 0.55))])
    let isilti = Parca(V(0, -9), hareket: [.yanip(alt: 0.2, hiz: 0.9)], isik: true, [parla(.sifir, 44, 44, lav, 0.75)])

    // Baş
    let boynuz = Parca(V(17, -78), hareket: [.sallan(derece: 2, hiz: 0.45)],
        kesme([V(-6, 6), V(-1, -7), V(18, -13), V(21, -26), V(29, -9), V(20, 3), V(6, 11)], V(13, -4), acik, kon, kal: 1.6))
    let cene = Parca(V(0, -50), hareket: [.kay(dx: 0, dy: 2.5, hiz: 0.6)],
        kesme([V(-17, -8), V(17, -8), V(13, 7), V(5, 12), V(-5, 12), V(-13, 7)], V(-1, 2), kara.acik(0.18), kon, kal: 1.6))
    var bk = [Katman(Yol.cokgen([V(-15, 14), V(15, 14), V(12, 21), V(-12, 21)]), dog(V(0, 13), V(0, 21), [sari, lav]), isima: (R(0xFF5A1E, 0.8), 4))]
    bk += kesme([V(-23, -8), V(-13, -19), V(0, -23), V(13, -19), V(23, -8), V(22, 9), V(13, 17), V(8, 13), V(4, 17), V(0, 13), V(-4, 17), V(-8, 13), V(-13, 17), V(-22, 9)], V(0, -7), mor, kon, kal: 1.9)
    bk += [Katman(Yol.cokgen([V(0, -29), V(6, -15), V(0, -3), V(-6, -15)]), dog(V(-4, -26), V(4, -4), [.beyaz, acik, mor]), cizgi: kon, kalinlik: 1.4), cizik([V(-20, -8), V(-11, -17)], R(0xF0E4FF, 0.95), 1.6)]
    for q in [-1.0, 1] {
        bk.append(Katman(Yol.cokgen([V(4 * q, 4), V(19 * q, -5), V(18 * q, 4), V(8 * q, 8)]), isi(V(11 * q, 3), 9, [R(0xFFFFE8), sari, lav]), cizgi: kon, kalinlik: 1.6, isima: (R(0xFF6A1F), 6)))
        bk.append(Katman(Yol.cokgen([V(2 * q, 3), V(5 * q, -4), V(22 * q, -12), V(20 * q, -4)]), q < 0 ? acik : mor.acik(0.1), cizgi: kon, kalinlik: 1.2))
    }
    let bas = Parca(V(0, -68), hareket: [.kay(dx: 0, dy: 1.2, hiz: 0.45)], bk)
    let kor = Parca(V(0, 0), hareket: [.kay(dx: 0, dy: 10, hiz: 0.3), .yanip(alt: 0, hiz: 0.6)], isik: true, [(-40.0, 40.0, 4.0), (34, 56, 5), (-58, 4, 3.4), (62, 30, 3.6), (-14, 84, 3)].map { parla(V($0.0, $0.1), $0.2, $0.2, sari, 1) })
    return Resim("obsidyen", [hale, kirik, omuz, omuz.ayna, uc, yan, yan.ayna, alt, dirsek, dirsek.ayna, govde, isilti, cek, boynuz, boynuz.ayna, cene, bas, ates, ates.ayna, yumruk, yumruk.ayna, kor])
}

// MARK: - Kum Tanrısı

fileprivate func tanri() -> Resim {
    let kon = R(0x3E1420), kum = R(0xE9A04C), acik = R(0xFFDD94), koyu = R(0xA6492E), bronz = R(0xC4812F), turk = R(0x35C9BE), alev = R(0xFFF2B0)

    // Dönen halkalar
    func halka(_ r: Double, _ w: Double, _ n: Int, _ a: Renk, _ b: Renk, _ sus: Renk) -> [Katman] {
        var k: [Katman] = [Katman(cizgi: Yol.daire(.sifir, r), kon, w + 3), Katman(cizgi: Yol.daire(.sifir, r), b, w), Katman(cizgi: Yol.daire(.sifir, r + w * 0.22), a, w * 0.42)]
        for i in 0..<n {
            let q = Double(i) * 2 * .pi / Double(n), m = V.aci(q, r), d = q / derece
            if i % 2 == 0 { k.append(Katman(Yol.cokgen([V(-w * 0.95, 0), V(0, -w * 0.62), V(w * 0.95, 0), V(0, w * 0.62)]).tasi(m, don: d), isi(m, w, [.beyaz, sus, sus.koyu(0.3)]), cizgi: kon, kalinlik: 1.4, isima: (sus.saydam(0.8), 4))) }
            else { k.append(Katman(Yol.kutu(m, w * 1.25, w * 0.6, kose: 1, don: d), a, cizgi: kon, kalinlik: 1.2)) }
        }
        return k
    }
    let aura = Parca(V(0, -20), hareket: [.nefes(oran: 0.05, hiz: 0.4)], isik: true, [parla(.sifir, 104, 104, R(0xFF8A2A), 0.8)])
    let h1 = Parca(V(0, -14), hareket: [.don(derece: 14)], halka(89, 6.5, 24, acik, bronz, turk))
    let h2 = Parca(V(0, -14), hareket: [.don(derece: -24)], halka(74, 4, 16, R(0xA8FFF2), turk.koyu(0.25), R(0xFFB23E)))

    // Taç: güneş ışını bıçakları
    var tk: [Katman] = []
    for i in [0, 6, 1, 5, 2, 4, 3] {
        let t = Double(i - 3), a = t * 21, l = 44.0 - abs(t) * 3.5
        func p(_ x: Double, _ y: Double) -> V { V(x, y).don(a * derece) + V(0, -26) }
        let ucu = p(0, -34 - l)
        tk.append(Katman(sekil([p(-11, -18), p(-9, -34 - l * 0.35), ucu, p(9, -34 - l * 0.35), p(11, -18)], [0, 2, 4]), dog(p(-10, 0), p(10, 0), [acik, kum, koyu]), cizgi: kon, kalinlik: 1.9))
        tk.append(Katman(sekil([p(-4.5, -26), p(-3.5, -36 - l * 0.2), p(0, -30 - l * 0.72), p(3.5, -36 - l * 0.2), p(4.5, -26)], [0, 2, 4]), dog(p(0, -60), p(0, -26), [R(0x9CFFF0), turk, R(0x1B6F82)]), cizgi: kon, kalinlik: 1))
    }
    let tac = Parca(V(0, 4), hareket: [.nefes(oran: 0.02, hiz: 0.4)], tk)

    // Kum sütunu: yüzün yükseldiği kabaran kumul
    func kumul(_ d: Double) -> Yol {
        esli([V(0, 34 + d), V(40, 36 + d), V(66, 24 + d), V(92, 34 + d), V(84, 50 + d), V(70, 56 + d), V(76, 68 + d), V(54, 72 + d), V(44, 84 + d), V(26, 82 + d), V(0, 98 + d)], [3, 6, 8])
    }
    let sac = Parca(V(0, 0), hareket: [.kay(dx: 2.5, dy: 1.5, hiz: 0.35)], [
        Katman(kumul(0), dog(V(-50, 24), V(40, 96), [kum, koyu, R(0x6E2430)]), cizgi: kon, kalinlik: 2),
        cizik([V(-82, 37), V(-64, 33), V(-44, 44)], acik.saydam(0.8), 2), cizik([V(-66, 60), V(-52, 60), V(-36, 72)], acik.saydam(0.6), 1.8), cizik([V(80, 40), V(62, 38), V(46, 50)], kum.saydam(0.9), 1.8), cizik([V(64, 62), V(50, 63), V(36, 73)], kum.saydam(0.8), 1.6)])

    // Çene + kum sakal (birlikte açılır)
    var sk: [Katman] = []
    for x in [-2, 2, -1, 1, 0] {
        let q = Double(x), l = 46.0 - abs(q) * 9, m = q * 13.5
        sk.append(Katman(sekil([V(m - 9, -2), V(m - 8.5 - q * 0.5, l * 0.5), V(m - q * 2, l), V(m + 8.5 - q * 0.5, l * 0.5), V(m + 9, -2)], [0, 2, 4]), dog(V(m - 9, 0), V(m + 9, l * 0.6), [acik, kum, koyu]), cizgi: kon, kalinlik: 1.8))
        for j in 0..<3 where Double(j) * 11 + 12 < l * 0.75 {
            let y = Double(j) * 11 + 11, w = 5.6 - Double(j)
            sk.append(cizik([V(m - w, y), V(m, y + 4.5), V(m + w, y)], koyu.koyu(0.15), 1.7))
        }
    }
    sk.append(Katman(esli([V(0, -7), V(16, -10), V(27, -22), V(39, -32), V(43, -22), V(34, 0), V(18, 10), V(0, 12)], [3]), dog(V(-24, -20), V(18, 12), [acik, kum, koyu]), cizgi: kon, kalinlik: 2))
    sk.append(Katman(Yol.cokgen([V(-14, 4), V(0, 6.5), V(14, 4), V(9, 9), V(0, 11), V(-9, 9)]), dog(V(-12, 4), V(12, 10), [R(0x9CFFF0), turk, R(0x1B6F82)]), cizgi: kon, kalinlik: 1.2))
    let cene = Parca(V(0, 63), hareket: [.kay(dx: 0, dy: 3.5, hiz: 0.45)], sk)
    var ak: [Katman] = [Katman(esli([V(0, -16), V(22, -12), V(29, 0), V(20, 14), V(0, 18)]), isi(V(0, 5), 28, [R(0xFFFFEA), R(0xFFD24A), R(0xFF6A1C), R(0x7A1420)]), cizgi: kon, kalinlik: 2, isima: (R(0xFF7A1F, 0.9), 6))]
    for x in [-18.0, -9, 0, 9, 18] { let b = abs(x) == 18 ? 10.0 : 7; ak.append(Katman(Yol.cokgen([V(x - 4.6, -12), V(x + 4.6, -12), V(x + 2.4, -4 + b * 0.4), V(x, -4 + b), V(x - 2.4, -4 + b * 0.4)]), dog(V(x - 4, -10), V(x + 4, 0), [.beyaz, R(0xF4D9A0), R(0xB9824E)]), cizgi: kon, kalinlik: 1.2)) }
    let agiz = Parca(V(0, 46), hareket: [.nefes(oran: 0.04, hiz: 0.45)], ak)

    // Yüz
    var yk: [Katman] = [
        Katman(esli([V(0, -60), V(30, -57), V(50, -40), V(57, -12), V(53, 14), V(43, 32), V(26, 36), V(14, 33), V(0, 33)]), dog(V(-44, -56), V(36, 40), [acik.acik(0.25), acik, kum, koyu, R(0x7C2C33)]), cizgi: kon, kalinlik: 2.4),
        // sağ taraf gölgesi
        Katman(sekil([V(30, -56), V(50, -40), V(56, -12), V(52, 14), V(42, 33), V(36, 20), V(43, -4), V(38, -32)], [0]), dog(V(34, 0), V(56, 0), [koyu.saydam(0.05), koyu.saydam(0.75)])),
        // elmacık kemiği: üstte ışık, altta çukur
        Katman(sekil([V(-47, 8), V(-30, 11), V(-17, 20), V(-27, 20), V(-41, 17)], [0, 2]), dog(V(-44, 6), V(-22, 20), [acik.acik(0.6), acik.saydam(0.35)])),
        Katman(sekil([V(47, 8), V(30, 11), V(17, 20), V(27, 20), V(41, 17)], [0, 2]), dog(V(20, 10), V(44, 18), [acik.saydam(0.85), kum.saydam(0.5)]))]
    // rüzgâr izleri (kum katmanları)
    for (i, n) in [[V(-50, -22), V(-42, -30), V(-30, -33)], [V(-53, -10), V(-49, -15), V(-44, -17)], [V(-48, 16), V(-36, 21), V(-28, 30)], [V(48, 16), V(37, 21), V(30, 30)], [V(-40, -44), V(-28, -50), V(-20, -51)], [V(50, -24), V(43, -31), V(32, -34)]].enumerated() {
        yk.append(cizik(n, i % 5 == 3 || i == 5 ? R(0x7C2C33, 0.6) : koyu.saydam(0.65), 1.6))
    }
    for q in [-1.0, 1] { // göz çukuru, alın bandı boyaları
        yk.append(Katman(sekil([V(7 * q, -4), V(20 * q, -17), V(46 * q, -20), V(45 * q, -4), V(30 * q, 7), V(14 * q, 5)], [2]), isi(V(26 * q, -6), 24, [R(0x5A1628), R(0x34101F)]), cizgi: kon, kalinlik: 1.4))
        yk.append(Katman(sekil([V(30 * q, 9), V(35 * q, 7), V(36 * q, 22), V(33 * q, 28)], [0, 1, 3]), dog(V(0, 8), V(0, 30), [turk.acik(0.3), turk.koyu(0.2)]), cizgi: kon, kalinlik: 1))
    }
    // burun
    yk.append(Katman(esli([V(0, -22), V(7, -16), V(8, 8), V(15, 18), V(9, 24), V(0, 25)]), dog(V(-12, -10), V(13, 10), [acik.acik(0.55), acik, kum, koyu]), cizgi: kon, kalinlik: 1.7))
    yk.append(Katman(Yol.elips(V(-6.5, 21), 2.6, 1.6), kon)); yk.append(Katman(Yol.elips(V(6.5, 21), 2.6, 1.6), kon))
    // kum bıyık
    yk.append(Katman(esli([V(0, 25), V(12, 24), V(26, 30), V(40, 30), V(55, 18), V(52, 38), V(38, 48), V(22, 45), V(10, 37), V(0, 38)], [4]), dog(V(-40, 22), V(34, 50), [acik.acik(0.35), acik, kum, koyu]), cizgi: kon, kalinlik: 1.9))
    for q in [-1.0, 1] { yk.append(cizik([V(8 * q, 31), V(24 * q, 38), V(44 * q, 35)], koyu.koyu(0.1).saydam(0.8), 1.5)); yk.append(cizik([V(3 * q, 29), V(3 * q, 35)], koyu.koyu(0.1).saydam(0.8), 1.3)) }
    yk += [
        Katman(esli([V(0, -50), V(30, -48), V(48, -36), V(54, -24), V(46, -27), V(28, -37), V(0, -40)], [3]), dog(V(-50, -46), V(50, -28), [R(0xFFE9A0), bronz, R(0x7A3A1E)]), cizgi: kon, kalinlik: 1.7)]
    yk += [(-39.0, -35.0), (-29, -41), (29, -41), (39, -35)].map { Katman(Yol.daire(V($0.0, $0.1), 2.9), isi(V($0.0 - 1, $0.1 - 1), 4, [.beyaz, turk, R(0x1B6F82)]), cizgi: kon, kalinlik: 1) }
    let yuz = Parca(hareket: [.nefes(oran: 0.008, hiz: 0.4)], yk)
    let goz = Parca(V(27, -6), hareket: [.yanip(alt: 0.75, hiz: 0.8)], [
        Katman(sekil([V(-15, 5), V(-5, -5), V(16, -10), V(13, 2), V(0, 9)], [0, 2]), isi(V(0, 0), 15, [.beyaz, R(0xB8FFF4), turk, R(0x0E8E9A)]), cizgi: R(0x0D4A5A), kalinlik: 1.2, isima: (R(0x4FFFEA), 8)),
        Katman(Yol.elips(V(1, 0), 2.4, 5.5), R(0x07323E)), Katman(Yol.daire(V(-2, -3), 1.7), .beyaz)])
    let kas = Parca(V(26, -20), hareket: [.sallan(derece: 4, hiz: 0.45)], [
        Katman(sekil([V(-23, 17), V(-20, 3), V(0, -6), V(28, -14), V(23, 0), V(2, 6)], [0, 3]), dog(V(-14, -8), V(8, 10), [acik.acik(0.3), kum, koyu]), cizgi: kon, kalinlik: 1.9)])
    // Alındaki güneş diski
    let isin = Parca(V(0, -52), hareket: [.don(derece: 30)], [Katman(Yol.yildiz(.sifir, 25, 15, 12), isi(.sifir, 25, [R(0xFFF7C4), R(0xFFB52E), R(0xE2541E)]), cizgi: kon, kalinlik: 1.7, isima: (R(0xFF9A2E, 0.9), 7))])
    let disk = Parca(V(0, -52), hareket: [.nefes(oran: 0.05, hiz: 0.8)], [
        Katman(Yol.daire(.sifir, 14), isi(V(-3, -4), 18, [.beyaz, R(0xFFF0A0), R(0xFFAE2B), R(0xE0481C)]), cizgi: kon, kalinlik: 1.7),
        Katman(cizgi: Yol.daire(.sifir, 9), R(0xC8461C, 0.75), 1.4)])
    let parlama = Parca(V(0, -52), hareket: [.yanip(alt: 0.3, hiz: 0.8)], isik: true, [parla(.sifir, 46, 46, R(0xFFC04A), 0.8)])

    // El: kum girdabı bilek, bronz bilezik, pençe gibi inen parmaklar
    let kolk = Parca(V(110, 22), hareket: [.kay(dx: 0, dy: 4, hiz: 0.4), .sallan(derece: 4, hiz: 0.3)], [
        Katman(sekil([V(-17, 6), V(-20, -14), V(-32, -30), V(-16, -26), V(-14, -44), V(0, -30), V(10, -50), V(14, -30), V(28, -34), V(20, -14), V(17, 6)], [2, 4, 6, 8]), dog(V(0, -48), V(0, 6), [acik.saydam(0.25), kum, koyu]), cizgi: kon.saydam(0.8), kalinlik: 1.6),
        cizik([V(-12, -4), V(-13, -18), V(-8, -28)], acik.saydam(0.8), 2), cizik([V(4, -4), V(6, -20), V(9, -34)], acik.saydam(0.6), 1.8)])
    func parmak(_ x: Double, _ y: Double, _ l: Double, _ a: Double, _ w: Double) -> [Katman] {
        func t(_ p: V) -> V { p.don(a * derece) + V(x, y) }
        return [Katman(sekil([V(-w, -4), V(-w * 1.05, l * 0.45), V(-w * 0.8, l * 0.72), V(0, l * 1.12), V(w * 0.8, l * 0.72), V(w * 1.05, l * 0.45), V(w, -4)].map(t), [0, 3, 6]), dog(t(V(-w, 0)), t(V(w, l * 0.5)), [acik.acik(0.2), kum, koyu]), cizgi: kon, kalinlik: 1.8),
                Katman(sekil([V(-w * 0.72, l * 0.66), V(0, l * 1.12), V(w * 0.72, l * 0.66), V(0, l * 0.58)].map(t), [1]), dog(t(V(0, l * 0.6)), t(V(0, l * 1.1)), [R(0xB8FFF4), turk, R(0x167585)]), cizgi: kon, kalinlik: 1.2),
                cizik([V(-w * 0.55, l * 0.36), V(0, l * 0.42), V(w * 0.55, l * 0.36)].map(t), koyu.koyu(0.2), 1.5)]
    }
    let elArka = Parca(V(110, 58), hareket: [.kay(dx: 0, dy: 4, hiz: 0.4), .sallan(derece: 5, hiz: 0.4, faz: 0.15)], parmak(-22, -18, 27, 34, 6.4) + parmak(20, -4, 32, -12, 6.6) + parmak(8, 0, 40, -4, 7))
    let elOn = Parca(V(110, 58), hareket: [.kay(dx: 0, dy: 4, hiz: 0.4), .sallan(derece: 6, hiz: 0.4, faz: 0.35)], parmak(-18, -4, 34, 12, 6.6) + parmak(-5.5, 0, 41, 4, 7))
    var ek: [Katman] = [
        Katman(sekil([V(-20, -6), V(18, -6), V(28, 6), V(29, 22), V(20, 30), V(8, 32), V(-6, 32), V(-19, 30), V(-28, 22), V(-27, 6)]), dog(V(-22, -4), V(20, 32), [acik.acik(0.35), kum, koyu]), cizgi: kon, kalinlik: 2.1)]
    for x in [-18.0, -5.5, 8, 20] { ek.append(Katman(Yol.elips(V(x, 24), 5.6, 4.4), isi(V(x - 2, 22), 7, [acik.acik(0.5), acik, kum]), cizgi: koyu.koyu(0.3), kalinlik: 1.1)) }
    ek += [Katman(Yol.daire(V(0, 9), 7.5), isi(V(-2, 7), 10, [.beyaz, R(0xFFE27A), R(0xFF8A22)]), cizgi: kon, kalinlik: 1.5, isima: (R(0xFF9A2E, 0.9), 5)),
        cizik([V(-22, 10), V(-19, 2), V(-12, 1)], R(0xFFFFFF, 0.6), 2),
        Katman(Yol.kutu(V(0, -9), 44, 12, kose: 4), dog(V(-20, -14), V(20, -4), [R(0xFFEFA8), bronz, R(0x7A3A1E)]), cizgi: kon, kalinlik: 1.8)]
    for (x, r) in [(-12.0, turk), (0, R(0xE0481C)), (12, turk)] { ek.append(Katman(Yol.kutu(V(x, -9), 8, 5.5, kose: 1.5), r, cizgi: kon, kalinlik: 1)) }
    let elAna = Parca(V(110, 34), hareket: [.kay(dx: 0, dy: 4, hiz: 0.4), .sallan(derece: 5, hiz: 0.3)], ek)

    // Şimşek
    func simsek(_ n: [V], _ faz: Double, _ hiz: Double) -> Parca {
        let y = Yol.cokgen(n, kapali: false)
        return Parca(hareket: [.yanip(alt: 0, hiz: hiz, faz: faz)], isik: true, [Katman(cizgi: y, R(0x37D8FF, 0.85), 3.4, isima: (R(0x2AB8FF), 7)), Katman(cizgi: y, R(0xF2FFFF), 1.5)])
    }
    let s1 = simsek([V(-104, 0), V(-94, -18), V(-101, -26), V(-84, -46), V(-91, -54), V(-70, -78)], 0, 1.7)
    let s2 = simsek([V(104, 0), V(97, -20), V(105, -30), V(88, -48), V(93, -58), V(72, -76)], 0.5, 1.7)
    let s3 = simsek([V(-122, -14), V(-133, -30), V(-125, -36), V(-134, -56), V(-127, -61), V(-131, -78)], 0.3, 2.3)
    let s4 = simsek([V(122, -14), V(133, -30), V(125, -36), V(134, -56), V(127, -61), V(131, -78)], 0.8, 2.3)
    // Yüzün iki yanından dökülen kum
    let akan = Parca(V(50, 4), hareket: [.cirpX(oran: 0.25, hiz: 0.7), .kay(dx: 0, dy: 2.5, hiz: 0.6)], [
        Katman(sekil([V(-4, -26), V(8, -30), V(16, -4), V(22, 26), V(18, 52), V(12, 40), V(8, 58), V(3, 42), V(-2, 48), V(0, 14)], [0, 1, 4, 5, 6, 7, 8]), dog(V(0, -28), V(10, 56), [acik, kum, koyu]), cizgi: kon, kalinlik: 1.6),
        cizik([V(4, -20), V(9, 6), V(11, 32)], acik.acik(0.4).saydam(0.85), 1.8), cizik([V(0, -10), V(3, 14), V(3, 36)], koyu.saydam(0.7), 1.4)])
    let toz = Parca(hareket: [.kay(dx: 0, dy: -9, hiz: 0.25), .yanip(alt: 0.1, hiz: 0.5)], isik: true, [(-74.0, 20.0, 3.4), (70, 10, 3), (-62, -60, 3), (60, -66, 3.4), (-30, 84, 3), (36, 88, 3.4)].map { parla(V($0.0, $0.1), $0.2, $0.2, alev, 1) })
    return Resim("tanri", [aura, h1, h2, tac, sac, s1, s2, akan, akan.ayna, kolk, kolk.ayna, agiz, cene, yuz, goz, goz.ayna, kas, kas.ayna, parlama, isin, disk, elArka, elArka.ayna, elOn, elOn.ayna, elAna, elAna.ayna, s3, s4, toz])
}
