import Foundation

// Seviye kartları (yuvarlak madalyon) ve atölye geliştirmeleri (sekizgen levha): 56×56 ikonlar.

fileprivate func nk(_ s: [Double]) -> [V] { stride(from: 0, to: s.count - 1, by: 2).map { V(s[$0], s[$0 + 1]) } }
fileprivate func kose(_ s: Double...) -> Yol { Yol.cokgen(nk(s)) }
fileprivate func yum(_ s: Double...) -> Yol { Yol.egri(nk(s)) }
fileprivate func hat(_ s: Double...) -> Yol { Yol.egri(nk(s), kapali: false) }
fileprivate func kirik(_ s: Double...) -> Yol { Yol.cokgen(nk(s), kapali: false) }

fileprivate func hacim(_ y: Yol, _ r: Renk, _ k: Double = 1.5, acik: Double = 0.5, koyu: Double = 0.5) -> Katman {
    let (a, b) = y.sinir
    return Katman(y, .dogrusal(a, b, [(0, r.acik(acik)), (0.45, r), (1, r.koyu(koyu))]), cizgi: r.koyu(0.82), kalinlik: k)
}
fileprivate func kure(_ m: V, _ r: Double, _ c: Renk, _ k: Double = 1.5) -> Katman {
    Katman(Yol.daire(m, r), .radyal(m + V(-r * 0.35, -r * 0.4), r * 1.5, [(0, c.acik(0.6)), (0.4, c), (1, c.koyu(0.65))]), cizgi: c.koyu(0.82), kalinlik: k)
}
/// Katmanı degradesiyle birlikte çevirip taşır
fileprivate func cevir(_ l: [Katman], _ d: V = .sifir, don a: Double) -> [Katman] {
    l.map { k in
        var k = k; k.yol = k.yol.tasi(d, don: a)
        if case .dogrusal(let p, let q, let r)? = k.dolgu { // ışık yönü sabit kalsın: yeni sınıra göre yeniden kur
            let duzYon = abs(p.x - q.x) < 0.01
            let (m, n) = k.yol.sinir
            k.dolgu = duzYon ? .dogrusal(p.don(a * derece) + d, q.don(a * derece) + d, r) : .dogrusal(m, n, r)
        } else if case .radyal(let m, let u, let r)? = k.dolgu { k.dolgu = .radyal(m.don(a * derece) + d, u, r) }
        return k
    }
}
/// Dış çizgili kalın hat (ip, kol, ok gövdesi)
fileprivate func serit(_ y: Yol, _ r: Renk, _ k: Double) -> [Katman] { [Katman(cizgi: y, r.koyu(0.82), k + 2.4), Katman(cizgi: y, r, k)] }
fileprivate func cihar(_ m: V, _ b: Double, _ r: Renk = .beyaz) -> Katman { Katman(Yol.yildiz(m, b, b * 0.24, 4), r) }
fileprivate func kalp(_ m: V, _ s: Double, _ r: Renk) -> [Katman] {
    let y = Yol.egri(nk([0, -0.45, 0.45, -0.85, 0.95, -0.55, 0.9, 0.05, 0.45, 0.55, 0, 0.95, -0.45, 0.55, -0.9, 0.05, -0.95, -0.55, -0.45, -0.85])).tasi(m, olcek: V(s, s))
    return [hacim(y, r, 1.4), Katman(Yol.elips(m + V(-s * 0.48, -s * 0.38), s * 0.16, s * 0.26, don: 40), .beyaz, opaklik: 0.85)]
}
/// Yukarı bakan kalın ok başı + gövde; m = ok ucu
fileprivate func ok(_ m: V, _ s: Double, _ r: Renk, don a: Double = 0) -> Katman {
    hacim(kose(0, 0, 5, 5.4, 2, 5.4, 2, 10, -2, 10, -2, 5.4, -5, 5.4).tasi(m, olcek: V(s, s), don: a), r, 1.3)
}

fileprivate let altinR = Renk(0xF5B52E), turkuaz = Renk(0x2FC9C4), bronz = Renk(0xC07A3A), kizil = Renk(0xD8402E), celik = Renk(0xC4D0DA), krem = Renk(0xF6E4BE), ahsap = Renk(0x9A5530), koyuR = Renk(0x2A1420)

fileprivate extension Array where Element == Katman { func cv(_ a: Double) -> [Katman] { cevir(self, don: a) } }

/// Madalyon zemini. sekizgen = atölye levhası
fileprivate func zemin(_ r: Renk, sekizgen: Bool) -> Parca {
    func b(_ q: Double) -> Yol {
        sekizgen ? Yol.cokgen((0..<8).map { V.aci((22.5 + Double($0) * 45) * derece, q * 1.08) }) : Yol.daire(.sifir, q)
    }
    let halka = sekizgen ? Renk(0x8FA3AE) : altinR
    var l: [Katman] = [hacim(b(26.6), halka, 1.7, acik: 0.6, koyu: 0.6)]
    l.append(Katman(cizgi: b(24.9), halka.acik(0.75), 0.8, opaklik: 0.7))
    l.append(Katman(b(22.6), .radyal(V(-4, -6), 30, [(0, r.koyu(0.12)), (0.5, r.koyu(0.5)), (1, r.koyu(0.82))]), cizgi: halka.koyu(0.8), kalinlik: 1.6))
    // arkadan yayılan silik ışınlar
    for i in 0..<8 {
        let a = (Double(i) * 45 + 11) * derece
        l.append(Katman(Yol.cokgen([.sifir, V.aci(a - 0.16, 21.6), V.aci(a + 0.16, 21.6)]), r.acik(0.4), opaklik: 0.13))
    }
    for i in 0..<4 {
        let m = V.aci((45 + Double(i) * 90) * derece, sekizgen ? 25.4 : 24.7)
        l.append(Katman(Yol.daire(m, 1.9), .radyal(m + V(-0.6, -0.6), 2.6, [(0, Renk(0xC9FFF8)), (0.5, sekizgen ? altinR : turkuaz), (1, (sekizgen ? altinR : turkuaz).koyu(0.5))]), cizgi: halka.koyu(0.8), kalinlik: 1))
    }
    return Parca(l)
}
/// Sembolün altındaki yumuşak gölge + üst parlaklık
fileprivate func madalyon(_ ad: String, _ r: Renk, sekizgen: Bool = false, _ p: [Parca]) -> Resim {
    Resim(ad, [zemin(r, sekizgen: sekizgen), Parca([Katman(Yol.daire(.sifir, 19), .radyal(.sifir, 19, [(0, r.acik(0.5).saydam(0.5)), (1, r.saydam(0))]))])] + p)
}

fileprivate func alevKat(_ m: V, _ s: Double) -> [Katman] {
    let d = Yol.egri(nk([0, 10, -7, 7.4, -9, 1, -6.4, -4, -5.6, -9.4, -2.4, -6.4, 0.6, -15, 3.6, -7, 6.2, -9, 7, -3.4, 9, 1.4, 7, 7.4])).tasi(m, olcek: V(s, s))
    let i = Yol.egri(nk([0, 9, -4.6, 6.8, -5.4, 2, -3, -1.6, -1, -0.6, 0.8, -7.4, 3, -1.4, 5.2, 2, 4.4, 6.8])).tasi(m, olcek: V(s, s))
    let o = Yol.egri(nk([0, 8.4, -2.6, 6.6, -2.4, 3.4, 0.4, -0.6, 2.6, 3.6, 2.4, 6.8])).tasi(m, olcek: V(s, s))
    return [Katman(d, .dogrusal(m + V(0, -14 * s), m + V(0, 10 * s), [(0, Renk(0xFF9A2E)), (0.6, Renk(0xF04A1E)), (1, Renk(0xB81E1A))]), cizgi: Renk(0x4A0A10), kalinlik: 1.5), Katman(i, Renk(0xFFB52E)), Katman(o, Renk(0xFFF3B0))]
}
fileprivate func miknatisKat(_ s: Double, _ r: Renk) -> [Katman] {
    var y = Yol.egri(nk([-11, 11, -11, -1, -7.8, -8.6, 0, -12, 7.8, -8.6, 11, -1, 11, 11]), kapali: false)
    for a in Yol.egri(nk([4.6, 11, 4.6, -0.6, 3, -4.2, 0, -5.6, -3, -4.2, -4.6, -0.6, -4.6, 11]), kapali: false).adimlar { if case .git(let p) = a { y.adimlar.append(.cizgi(p)) } else { y.adimlar.append(a) } }
    y.kapat()
    var l = [hacim(y, r, 1.6)]
    for q in [-1.0, 1] { l.append(hacim(Yol.kutu(V(7.8 * q, 9), 6.4, 6), celik, 1.5)); l.append(Katman(Yol.kutu(V(7.8 * q, 4.9), 6.4, 2), altinR)) }
    l.append(Katman(cizgi: hat(-8.8, 2, -8.6, -2, -6.2, -7, -2, -9.8), Renk(0xFFD9CC), 1.5, opaklik: 0.9))
    return l
}
/// Namludan çıkmış iri mermi (uç yukarı)
fileprivate func mermiKat(_ m: V, _ s: Double, _ r: Renk) -> [Katman] {
    [hacim(Yol.egri(nk([0, -11, 3.4, -6, 4, 0, -4, 0, -3.4, -6]), gerginlik: 0.8).tasi(m, olcek: V(s, s)), r, 1.4, acik: 0.7),
     hacim(Yol.kutu(m + V(0, 4.2 * s), 8 * s, 8.6 * s, kose: 1), altinR, 1.4), Katman(Yol.kutu(m + V(0, 6.6 * s), 8 * s, 1.5 * s), altinR.koyu(0.6)),
     Katman(cizgi: Yol.cokgen([m + V(-1.8 * s, -5 * s), m + V(-2.1 * s, 4.6 * s)], kapali: false), .beyaz, 1, opaklik: 0.75)]
}

enum KartResim {
    static func ikon(_ k: Kart) -> Resim { var r = kartCiz(k); r.gorsel = "k_" + k.rawValue; return r }
    private static func kartCiz(_ k: Kart) -> Resim {
        func m(_ p: Parca...) -> Resim { madalyon(k.rawValue, k.renk, p) }
        switch k {
        case .hasar:
            let g = Renk(0x4B3350)
            return m(Parca(V(0, 1), hareket: [.nefes(oran: 0.05, hiz: 1.6)], alevKat(V(0, -4), 1.18)),
                Parca([kure(V(0, 8), 8.6, g, 1.7), Katman(cizgi: kirik(-6, 6, -2.4, 8, -3.4, 11.6, 0, 13.6), Renk(0xFF9A2E), 1.5, isima: (Renk(0xFF5A1E), 3)), Katman(cizgi: kirik(-2.4, 8, 1.6, 5.8, 5.6, 8.4), Renk(0xFF9A2E), 1.5), Katman(Yol.elips(V(-3.6, 3.4), 2.2, 1.3, don: -35), .beyaz, opaklik: 0.7)]))
        case .atis:
            return m(Parca(mermiKat(V(-9.6, 4), 0.95, Renk(0xE8653A)) + mermiKat(V(9.6, 4), 0.95, Renk(0xE8653A))),
                Parca(hareket: [.kay(dx: 0, dy: -1.6, hiz: 2)], [Katman(cizgi: kirik(-3, 12, -3, 17.5), Renk(0xFFF3B0), 1.7), Katman(cizgi: kirik(3, 12, 3, 17.5), Renk(0xFFF3B0), 1.7), Katman(cizgi: kirik(0, 13, 0, 19.5), Renk(0xFFF3B0), 1.7)] + mermiKat(V(0, -2.4), 1.3, Renk(0xFF7A3D))))
        case .kritik:
            let goz = yum(-17, 1.6, -9.6, -7, 0, -10, 9, -7.4, 17.4, -1.4, 10.4, 6, 1, 8.6, -8, 6.6)
            let iris = V(0.6, -0.8)
            var h: [Katman] = []
            for i in 0..<4 { let d = V.aci(Double(i) * .pi / 2); h += serit(Yol.cokgen([iris + d * 12.6, iris + d * 18.4], kapali: false), Renk(0xFFE98A), 1.7) }
            return m(Parca([hacim(goz, Renk(0xFFF2D8), 2, acik: 0.6, koyu: 0.18), kure(iris, 8, Renk(0xFFB020), 1.4), Katman(yum(0.6, -7.4, 2.8, -0.8, 0.6, 5.8, -1.6, -0.8), koyuR), Katman(Yol.daire(V(-2.6, -4), 1.8), .beyaz)]),
                Parca([hacim(yum(-18.6, -1.4, -10, -10.4, 0, -13.4, 10, -10.4, 18.6, -5.4, 9.6, -8, 0, -9.6, -9.6, -6.4), Renk(0x8A3A22), 1.4), Katman(cizgi: hat(-7, 9.4, -9.4, 13.4, -13.4, 14), Renk(0x4A1018), 2.6)]),
                Parca(iris, hareket: [.don(derece: 40)], h.map { var q = $0; q.yol = q.yol.tasi(iris * -1); return q } + [Katman(cizgi: Yol.daire(.sifir, 13.6), Renk(0xFFE98A), 1.3, opaklik: 0.8)]))
        case .can:
            let d = Renk(0xE2A45E)
            var g: [Katman] = []
            for x in [-9.4, 3.6] { g.append(hacim(kose(x, 4, x + 3.4, 4, x + 3, 16, x + 0.2, 16), d.koyu(0.25), 1.3)) }
            for x in [-13, 0.4] { g.append(hacim(kose(x, 4, x + 4, 4, x + 3.6, 16.6, x + 0.2, 16.6), d, 1.3)) }
            // hörgüçlü gövde + boyun + baş tek siluet (sağa bakar)
            g.append(hacim(yum(-15.4, 4, -14.6, -2, -10.6, -4.6, -8.2, -11.6, -4.4, -14.2, -0.6, -11.4, 1.8, -4.8, 6.2, -2.6, 8.4, -7.6, 8.8, -13, 12.4, -15, 17.6, -12.8, 18.2, -10, 13.2, -9, 12.6, -4, 10, 3.4, 5, 7.4, -4, 8.4, -12, 7.6), d, 1.7))
            g.append(hacim(yum(9.2, -13, 8.6, -16.8, 11.4, -14.6), d, 1.1))
            g.append(Katman(Yol.daire(V(12.8, -12.2), 1.2), koyuR))
            g.append(hacim(yum(-11.2, -4.4, -4.6, -6.6, 2, -4.6, 1, 0.8, -4.6, 2, -10.4, 1), kizil, 1.2))
            g.append(Katman(cizgi: kirik(-10.2, -0.6, -7.6, -3, -5, -0.6, -2.4, -3, 0.4, -0.8), altinR, 1.2))
            return m(Parca(g), Parca(V(8.6, 9.4), hareket: [.nefes(oran: 0.1, hiz: 1.2)], kalp(.sifir, 7, Renk(0xFF3F55))))
        case .zirh:
            let t = Renk(0xCDB48A), d = Yol.egri(nk([-13.6, -13, -6, -13.6, 0, -16.4, 6, -13.6, 13.6, -13, 13.6, 0, 9.6, 9, 0, 17, -9.6, 9, -13.6, 0]), gerginlik: 0.65)
            var l = [hacim(d, t, 2)]
            l.append(Katman(cizgi: d.tasi(.sifir, olcek: V(0.83, 0.84)), t.acik(0.5), 1.1, opaklik: 0.7))
            for y in [kirik(-12.8, -4.6, 12.8, -4.6), kirik(-11.6, 5, 11.6, 5), kirik(-4, -14, -4, -4.6), kirik(5, -13.6, 5, -4.6), kirik(0.6, -4.6, 0.6, 5), kirik(-5, 5, -5, 11.6), kirik(5.4, 5, 5.4, 11.4)] { l.append(Katman(cizgi: y, t.koyu(0.7), 1.5)) }
            l += [Katman(cizgi: kirik(-9, -8.6, -6.6, -7.4), t.acik(0.7), 1.1), Katman(cizgi: kirik(12, -9, 8.6, -6.6, 9.4, -2, 6.6, 1), Renk(0x2A1A14), 1.4)]
            l += [hacim(Yol.daire(V(0, 0), 5), altinR, 1.5), kure(.sifir, 2.7, turkuaz, 1)]
            return m(Parca(l))
        case .miknatis:
            return m(Parca(V(0, -2), hareket: [.sallan(derece: 5, hiz: 0.6)], miknatisKat(1, kizil)), Parca(hareket: [.yanip(alt: 0.2, hiz: 1.6)], isik: true, [Katman(cizgi: kirik(-10.6, 13, -7.6, 15.4, -4.6, 13, -1.6, 15.4, 1.4, 13, 4.4, 15.4, 7.4, 13, 10.4, 15.4), Renk(0xA8F4FF), 1.7), cihar(V(0, 7), 4)]))
        case .ceviklik:
            let kn = Renk(0xF4FFFA)
            var kanat: [Katman] = []
            for (i, u) in [(0, 15.5), (1, 13), (2, 10)] { let a = Double(i); kanat.append(hacim(yum(0, 1 + a * 1.6, -u * 0.5, -5.4 + a * 3.6, -u, -7.4 + a * 5, -u * 0.72, -1 + a * 3.6, -u * 0.3, 3.4 + a * 2), kn.karis(Renk(0x7FE0C8), a * 0.22), 1.3, acik: 0.6, koyu: 0.28)) }
            let c = Renk(0xC4693A)
            return m(Parca([hacim(yum(-6, -13, 3.6, -13.4, 4, -4, 6.4, 2, 13.4, 4.4, 16, 9, 14, 11.6, -5.6, 11.6, -7.6, 6, -6, -2), c, 1.8), hacim(Yol.kutu(V(4, 12.4), 21.6, 3.6, kose: 1.6), Renk(0x7A3A22), 1.4), hacim(Yol.kutu(V(-1.2, -13), 12.4, 4.4, kose: 1.8), altinR, 1.4), Katman(cizgi: kirik(1.4, -3, 5, -4.6), krem, 1.6), Katman(cizgi: kirik(3, 1.4, 6.6, -1), krem, 1.6), Katman(cizgi: hat(-4, -8, -4.2, -2, -5.6, 4), c.acik(0.7), 1.2, opaklik: 0.8)]),
                Parca(V(-2, 0), hareket: [.sallan(derece: 9, hiz: 1.8)], kanat),
                Parca(hareket: [.kay(dx: -1.6, dy: 0, hiz: 1.4)], [Katman(cizgi: kirik(-17.6, 8.4, -11, 8.4), .beyaz, 1.7, opaklik: 0.9), Katman(cizgi: kirik(-15, 12.4, -9.6, 12.4), .beyaz, 1.7, opaklik: 0.7)]))
        case .alan:
            var o: [Katman] = []
            for i in 0..<4 { o.append(ok(V.aci((-45 + Double(i) * 90) * derece, 20), 1.0, Renk(0xFFF0C4), don: 45 + Double(i) * 90)) }
            return m(Parca(hareket: [.nefes(oran: 0.06, hiz: 1.2)], [Katman(cizgi: Yol.daire(.sifir, 13.4), Renk(0xFFD27A), 2, opaklik: 0.8), Katman(Yol.yildiz(.sifir, 14, 7.4, 8), .radyal(.sifir, 14, [(0, Renk(0xFFE36A)), (0.55, Renk(0xFF8A2A)), (1, Renk(0xD93A1E))]), cizgi: Renk(0x5A1210), kalinlik: 1.7), Katman(Yol.yildiz(.sifir, 7.4, 4, 8, don: -67), Renk(0xFFF6C8))]),
                Parca(hareket: [.nefes(oran: 0.05, hiz: 1.2, faz: 0.2)], o))
        case .sure:
            let cam = Renk(0xBFEFF5)
            var l: [Katman] = [Katman(yum(-9, -12, 9, -12, 8.4, -6, 2.4, -0.6, 2.4, 0.6, 8.4, 6, 9, 12, -9, 12, -8.4, 6, -2.4, 0.6, -2.4, -0.6, -8.4, -6), .dogrusal(V(-9, -12), V(9, 12), [(0, cam.saydam(0.85)), (0.5, cam.koyu(0.3).saydam(0.7)), (1, cam.koyu(0.55).saydam(0.85))]), cizgi: Renk(0x2A2348), kalinlik: 1.6)]
            l.append(Katman(yum(-6.8, -7, 0, -6, 6.8, -7, 1.6, -0.8, 0, 0.6, -1.6, -0.8), Renk(0xFFC23C)))
            l.append(Katman(cizgi: kirik(0, 0, 0, 9), Renk(0xFFD25A), 1.5))
            l.append(Katman(yum(-7.6, 11, -4.4, 7.4, 0, 4.8, 4.4, 7.4, 7.6, 11), .dogrusal(V(-6, 5), V(6, 12), [(0, Renk(0xFFE08A)), (1, Renk(0xE0851E))])))
            l.append(Katman(cizgi: hat(-6.6, -9.4, -5.8, -6, -3, -3), .beyaz, 1.5, opaklik: 0.9))
            for s in [-1.0, 1] { l += serit(kirik(10.6 * s, -12, 10.6 * s, 12), altinR, 1.9); l.append(hacim(Yol.kutu(V(0, 14 * s), 25, 4.8, kose: 1.8), altinR, 1.5)); l.append(kure(V(0, 14 * s), 1.6, kizil, 0.8)) }
            return m(Parca(hareket: [.sallan(derece: 5, hiz: 0.4)], l))
        case .sans:
            let f = Renk(0xF7F0DF)
            var l: [Katman] = serit(hat(10, -2.4, 16, -3.4, 16.4, 3.4, 9.4, 6), f.koyu(0.08), 2.4)
            l.append(hacim(Yol.elips(V(0, 13), 15.6, 4), f, 1.5, koyu: 0.35))
            l.append(hacim(yum(-12, -4, 0, -2.6, 12, -4, 10.4, 6, 5.6, 12, 0, 13, -5.6, 12, -10.4, 6), f, 1.7, koyu: 0.38))
            l.append(Katman(Yol.elips(V(0, -4), 12, 4), .radyal(V(-2, -5), 13, [(0, Renk(0x8A4A22)), (1, Renk(0x3A180C))]), cizgi: f.koyu(0.75), kalinlik: 1.6))
            l.append(Katman(Yol.elips(V(-3.6, -4.8), 3.4, 0.8), Renk(0xE8B880), opaklik: 0.8))
            l.append(Katman(Yol.yildiz(V(-0.6, 4.6), 5, 2.1, 5), turkuaz, cizgi: turkuaz.koyu(0.6), kalinlik: 1))
            return m(Parca(l), Parca(V(0, -8), hareket: [.kay(dx: 0, dy: -1.2, hiz: 0.6), .yanip(alt: 0.6, hiz: 0.6)], [Katman(cizgi: hat(-4.6, 0, -7, -3.6, -3.4, -6.6, -5.6, -10.6), Renk(0xFFF6E0), 2.2, opaklik: 0.9), Katman(cizgi: hat(3.6, 0, 1, -3.6, 5, -6.6, 2.6, -10.6), Renk(0xFFF6E0), 2.2, opaklik: 0.9)]))
        case .bilgelik:
            let b = Renk(0xA9743F), y = Renk(0xF3DDB0)
            var l = [hacim(yum(0, -11, -6, -11.6, -13.6, -17, -13.6, -8, -14.8, 2, -11, 12, 0, 17, 11, 12, 14.8, 2, 13.6, -8, 13.6, -17, 6, -11.6), b, 1.9)]
            l.append(Katman(yum(0, 5, -6, 4, -8, 9, -4.4, 13.8, 0, 15, 4.4, 13.8, 8, 9, 6, 4), y))
            for p in [V(-3, 9), V(3, 9), V(0, 12.4)] { l.append(Katman(cizgi: Yol.egri([p + V(-1.8, -0.8), p + V(0, 0.9), p + V(1.8, -0.8)], kapali: false), b.koyu(0.35), 1.3)) }
            for s in [-1.0, 1] {
                l.append(hacim(Yol.daire(V(6.2 * s, -2.6), 7), y, 1.5, koyu: 0.3))
                l.append(kure(V(5.6 * s, -2.4), 4.5, Renk(0xFFB31F), 1.2)); l.append(Katman(Yol.daire(V(5.4 * s, -2.2), 2.5), koyuR)); l.append(Katman(Yol.daire(V(5.4 * s - 1, -3.4), 1.1), .beyaz))
                l.append(hacim(yum(0.6 * s, -7.4, 7 * s, -11.6, 13.6 * s, -15, 11.6 * s, -9.4, 6 * s, -7.4), b.koyu(0.3), 1.2))
            }
            l.append(hacim(kose(-2.8, 0.6, 2.8, 0.6, 0, 6.2), Renk(0xFF9A2E), 1.3))
            return m(Parca(l, hareket: [.sallan(derece: 4, hiz: 0.5)]))
        case .ozel:
            let y = Renk(0x5DBB4A)
            let govde: [Katman] = [hacim(yum(-15, 17, -7, 12.8, 0, 11.8, 8, 13, 15, 17, 0, 19.6), Renk(0xE8B45E), 1.3), hacim(yum(-3.6, 15, -2.2, 4, -1.4, -6, 2, -6, 2.4, 4, 3.4, 15), Renk(0xA9683A), 1.5)] + [-2.0, 3, 8].map { Katman(cizgi: kirik(-2.2, $0 + 1, 0.4, $0 + 2.6, 2.6, $0 + 1), Renk(0x5A2E1A), 1.2) }
            var yap: [Katman] = []
            let ac = yum(0, 1.6, 5.6, -5, 12, -4.8, 17.4, 3.4, 11, 1.2, 5.6, 1), ust = yum(0, 0, 2, -8, 8, -11.6, 14, -9.4, 9, -6, 4, 0)
            for s in [1.0, -1] { yap.append(hacim(ac.tasi(.sifir, olcek: V(s, 1)), y.koyu(0.15), 1.4)); yap.append(hacim(ust.tasi(.sifir, olcek: V(s, 1)), y, 1.4)) }
            yap.append(hacim(yum(-2.4, 0, -3, -6, 0, -12, 3, -6, 2.4, 0), y.acik(0.15), 1.4))
            for p in [V(-4.4, 3), V(4.6, 3), V(-1.6, 4.8), V(2, 5.4)] { yap.append(kure(p, 2.6, Renk(0xC4421E), 1.1)) }
            return m(Parca(govde), Parca(V(0.4, -6), hareket: [.sallan(derece: 4, hiz: 0.5)], yap))
        case .vampir:
            let a = Renk(0xC41F35)
            var l = [hacim(yum(-17, -6, -9, -11.6, -3, -10.6, 0, -8.8, 3, -10.6, 9, -11.6, 17, -6, 11, 3, 0, 7, -11, 3), a, 1.8)]
            l.append(Katman(yum(-13, -5, -6, -6.6, 0, -5.2, 6, -6.6, 13, -5, 8, 0.8, 0, 3, -8, 0.8), Renk(0x32040E)))
            l.append(hacim(yum(-10, -5.6, 0, -5, 10, -5.6, 9, -2.4, 0, -1.6, -9, -2.4), Renk(0xFFF6E6), 0.9, koyu: 0.15))
            for s in [-1.0, 1] { l.append(hacim(Yol.egri(nk([4.4 * s, -5, 10 * s, -5.4, 8.6 * s, 2, 6.8 * s, 7.4, 5.4 * s, 2]), gerginlik: 0.6), .beyaz, 1.2, koyu: 0.25)) }
            l.append(Katman(cizgi: hat(-13.6, -7, -8.6, -9.6, -4, -9), Renk(0xFFB3B8), 1.3, opaklik: 0.9))
            let dm = yum(0, -7, 2.6, -2.2, 4.6, 1.6, 3.2, 5, 0, 6.2, -3.2, 5, -4.6, 1.6, -2.6, -2.2)
            return m(Parca(l), Parca(V(0, 11), hareket: [.kay(dx: 0, dy: 1.2, hiz: 0.9)], [hacim(dm, Renk(0xFF2F46), 1.5), Katman(Yol.elips(V(-1.6, 1.4), 1, 2, don: 15), .beyaz, opaklik: 0.9)]))
        case .diken:
            let d = Renk(0x7E5138), t = Renk(0xF1C894)
            var l: [Katman] = []
            for (i, r) in [(0, 18.6), (1, 14.4)] {
                var n: [V] = []; for j in 0...12 { let a = (162 + Double(j) * 18 + Double(i) * 9) * derece; n.append(V(0, 5) + V.aci(a - 9 * derece, r - 6)); n.append(V(0, 5) + V.aci(a, r + (j % 2 == 0 ? 1.4 : 0))) }
                l.append(hacim(Yol.cokgen(n + [V(11, 12), V(-11, 12)]), i == 0 ? d : d.acik(0.28), 1.6))
            }
            l.append(hacim(yum(-10.6, 5, -6, -1.6, 0, 0.4, 6, -1.6, 10.6, 5, 7.4, 13, 0, 15.6, -7.4, 13), t, 1.6))
            for s in [-1.0, 1] { l.append(Katman(Yol.elips(V(4.4 * s, 5.6), 2.1, 2.7), koyuR)); l.append(Katman(Yol.daire(V(4.4 * s - 0.7, 4.6), 0.95), .beyaz)); l.append(Katman(cizgi: kirik(2.2 * s, 2.6, 6.8 * s, 1), koyuR, 1.5)); l.append(Katman(Yol.elips(V(7.6 * s, 9.4), 1.7, 1.1), Renk(0xF07A5A), opaklik: 0.7)) }
            l.append(Katman(Yol.elips(V(0, 9), 2.3, 1.8), koyuR)); l.append(Katman(cizgi: hat(-2.6, 12, 0, 12.8, 2.6, 12), koyuR, 1.2))
            return m(Parca(l, hareket: [.nefes(oran: 0.03, hiz: 0.8)]))
        case .ikizler:
            func kus(_ r: Renk) -> [Katman] { // kuyruklu yıldız gibi atış
                [Katman(yum(0, 18, -4.6, 8, -5.8, -1, 5.8, -1, 4.6, 8), .dogrusal(V(0, -2), V(0, 18), [(0, r.acik(0.35)), (1, r.saydam(0.15))])),
                 hacim(kose(0, -16.6, 8.2, -0.6, 3.2, 0.6, 0, 5.6, -3.2, 0.6, -8.2, -0.6), r, 1.7, acik: 0.7), Katman(kose(0, -12, 2.4, -2.4, 0, 1.4, -2.4, -2.4), .beyaz, opaklik: 0.9)]
            }
            return m(Parca(V(-8.6, 0), hareket: [.kay(dx: 0, dy: -1.2, hiz: 1.2)], kus(Renk(0x25D8CE))), Parca(V(8.6, 0), hareket: [.kay(dx: 0, dy: -1.2, hiz: 1.2, faz: 0.5)], kus(Renk(0xFFB02E))))
        case .simurg:
            // tek iri tüy: sola yatık, ucunda tavus gözü, dibinden alev
            let dis = yum(0, 17, -4.6, 13, -8, 6.4, -9.6, -1, -9.4, -8.6, -6.6, -15.4, 0, -21, 6.6, -15.4, 9.4, -8.6, 9.6, -1, 8, 6.4, 4.6, 13)
            var o = [Katman(dis, .dogrusal(V(0, -20), V(0, 16), [(0, Renk(0xFFE27A)), (0.35, Renk(0xFF8A2A)), (0.7, Renk(0xE8351F)), (1, Renk(0x9E1830))]), cizgi: Renk(0x4A0A10), kalinlik: 1.7)]
            // tüy telleri: açık damarlar + kenarda iki yarık
            for y in [1.0, 5.4, 9.8] { for q in [-1.0, 1] { o.append(Katman(cizgi: hat(0.4 * q, y + 2.4, 3.4 * q, y - 0.4, (7.4 - y * 0.32) * q, y - 4.6), Renk(0xFFC04A), 1.2, opaklik: 0.85)) } }
            for q in [-1.0, 1] { o.append(Katman(kose(10.6 * q, 0.6, 5 * q, 5, 9.4 * q, 3.6), Renk(0x4A0A10))) }
            o += serit(hat(0, -2, 0.5, 9, -0.6, 21), Renk(0xFFF0B0), 1.7)
            o += [hacim(yum(0, -17, -6, -11, -5.4, -5.4, 0, -1.6, 5.4, -5.4, 6, -11), Renk(0xFFC93C), 1.2), kure(V(0, -8.6), 4.6, turkuaz, 1.2), Katman(Yol.daire(V(0, -8), 2.5), Renk(0x23205A)), Katman(Yol.daire(V(-1.3, -9.8), 1.1), .beyaz)]
            return m(Parca(hareket: [.nefes(oran: 0.06, hiz: 0.8)], isik: true, [Katman(Yol.daire(.sifir, 20), .radyal(.sifir, 20, [(0, Renk(0xFF8A1E, 0.55)), (1, Renk(0xFF8A1E, 0))]))]),
                Parca(V(1, 1), hareket: [.sallan(derece: 4, hiz: 0.5)], cevir(o, V(1, 0), don: 28)),
                Parca(hareket: [.yanip(alt: 0.1, hiz: 1)], isik: true, [cihar(V(-12, -8), 4.6), cihar(V(12, 9), 3.6), cihar(V(-7, -14), 2.6)]))
        }
    }
}

enum GelistirmeResim {
    private static func renk(_ g: Gelistirme) -> Renk {
        switch g {
        case .govde: return Renk(0xD9553A); case .namlu: return Renk(0xE8843A); case .tetik: return Renk(0xD9A02E); case .pervane: return Renk(0x4FB5C9)
        case .zirh: return Renk(0x6F86A6); case .cekim: return Renk(0x9A5CE0); case .ogrenme: return Renk(0x4A8FD0); case .kese: return Renk(0x3FA070)
        case .guc: return Renk(0x7A55E0); case .kader: return Renk(0xC4508A); case .onarim: return Renk(0x5FAF5A); case .baslangic: return Renk(0xC9713A)
        }
    }
    static func ikon(_ g: Gelistirme) -> Resim {
        func m(_ p: Parca...) -> Resim { madalyon(g.rawValue, renk(g), sekizgen: true, p) }
        switch g {
        case .govde:
            let b = Renk(0xE9A23B)
            let kanat = Parca([hacim(yum(-3, -4, -10, 1, -17.4, 8.6, -16, 11.6, -9, 9.6, -3, 9), kizil, 1.6), Katman(cizgi: hat(-5, -0.6, -10, 3.4, -14.6, 8.4), Renk(0xFFC2A8), 1.2, opaklik: 0.8)])
            return m(kanat, kanat.ayna, Parca([hacim(yum(0, -18.4, 4.8, -10, 6.4, 0, 5.4, 11, 3, 15.4, -3, 15.4, -5.4, 11, -6.4, 0, -4.8, -10), b, 1.8), hacim(yum(0, -11.6, 2.8, -7, 2.4, -2.6, -2.4, -2.6, -2.8, -7), turkuaz, 1.2)]),
                Parca(V(0, 7), hareket: [.nefes(oran: 0.09, hiz: 1.1)], kalp(.sifir, 7.4, Renk(0xFF3F55))))
        case .namlu:
            let c = Renk(0x7E8C9C)
            return m(Parca([hacim(kose(-6, -10, 6, -10, 8, 9, -8, 9), c, 1.8), hacim(Yol.kutu(V(0, -10), 16, 6, kose: 2), altinR, 1.6), Katman(Yol.elips(V(0, -11.2), 5.4, 1.9), koyuR), hacim(Yol.kutu(V(0, 1), 16.4, 4, kose: 1.4), altinR, 1.4), Katman(cizgi: kirik(-3.8, -5, -4.6, 7), .beyaz, 1.7, opaklik: 0.6)]),
                Parca([hacim(yum(-11.6, 17.6, -10.6, 8, 0, 5, 10.6, 8, 11.6, 17.6), bronz, 1.7), kure(V(0, 12), 3.6, turkuaz, 1.3)]),
                Parca(V(0, -14), hareket: [.nefes(oran: 0.14, hiz: 1.5)], alevKat(V(0, -1), 0.4)))
        case .tetik:
            var l = [kure(.sifir, 15, Renk(0x8592A2), 1.8), Katman(cizgi: Yol.daire(.sifir, 12.8), Renk(0xDCE6EE), 0.9, opaklik: 0.6)]
            for i in 0..<6 { let p = V.aci(Double(i) * 60 * derece, 8.8); l.append(hacim(Yol.daire(p, 3.6), altinR, 1.2)); l.append(Katman(Yol.daire(p, 1.6), i == 0 ? kizil : Renk(0x5A3208))) }
            l.append(kure(.sifir, 3.2, kizil, 1.2))
            var o: [Katman] = []
            for s in [0.0, 180] { let y = Yol.egri((0...5).map { V.aci((s - 65 + Double($0) * 18) * derece, 18.4) }, kapali: false); o += serit(y, Renk(0xFFE98A), 1.8); let u = V.aci((s + 32) * derece, 18.4); o.append(hacim(kose(-4, -2.4, 4, -2.4, 0, 4.2).tasi(u, don: s + 32), Renk(0xFFE98A), 1.1)) }
            return m(Parca(hareket: [.don(derece: 90)], l), Parca(hareket: [.don(derece: 30)], o))
        case .pervane:
            var k: [Katman] = []
            for i in 0..<3 { let a = Double(i) * 120; let y = yum(-1.6, -2, -6.4, -8, -6, -15, 0, -18.4, 4.4, -14, 3, -7, 1.6, -2); k.append(hacim(y.tasi(.sifir, don: a), celik.karis(turkuaz, 0.3), 1.6, acik: 0.7)); k.append(Katman(cizgi: hat(-2.6, -8, -2.8, -12, -0.8, -15.4).tasi(.sifir, don: a), .beyaz, 1.3, opaklik: 0.8)) }
            return m(Parca([Katman(cizgi: Yol.daire(.sifir, 18.4), .beyaz, 1, opaklik: 0.35)]), Parca(hareket: [.don(derece: 240)], k), Parca([hacim(Yol.daire(.sifir, 5.4), altinR, 1.6), kure(.sifir, 2.7, kizil, 1)]))
        case .zirh:
            let c = Renk(0x93A9C4), d = Yol.egri(nk([-14, -12, -6, -12.8, 0, -16.6, 6, -12.8, 14, -12, 13.6, 1, 9.4, 10, 0, 17.4, -9.4, 10, -13.6, 1]), gerginlik: 0.6)
            var l = [hacim(d, altinR, 1.9), hacim(d.tasi(V(0, 0.2), olcek: V(0.79, 0.8)), c, 1.3, acik: 0.6)]
            l.append(Katman(Yol.cokgen(nk([0, -13, 10.6, -9, 10.4, 1, 7, 8, 0, 13.4])), Renk(0x16243C), opaklik: 0.25))
            l.append(hacim(kose(0, -9, 7, -4.4, 7, 0, 0, -4.4, -7, 0, -7, -4.4), Renk(0xFFD65A), 1.1)); l.append(hacim(kose(0, -1, 7, 3.6, 7, 8, 0, 3.6, -7, 8, -7, 3.6), Renk(0xFFD65A), 1.1))
            return m(Parca(l))
        case .cekim:
            var o: [Katman] = []
            for i in 0..<4 { let a = 45 + Double(i) * 90; o.append(ok(V.aci(a * derece, 9), 0.86, Renk(0xFFE58A), don: a - 90)) }
            let t = Renk(0x22D6D0), s = [V(0, -9.6), V(5.6, -3.4), V(5.6, 3.6), V(0, 9.6), V(-5.6, 3.6), V(-5.6, -3.4)]
            var c = [Katman(Yol.cokgen(s), t, cizgi: t.koyu(0.82), kalinlik: 3, isima: (t, 5))]
            let ton: [Double] = [0.05, -0.35, -0.6, -0.3, 0.35, 0.8]
            for i in 0..<6 { let j = (i + 1) % 6; c.append(Katman(Yol.cokgen([s[i], s[j], s[j] * 0.45, s[i] * 0.45]), ton[i] > 0 ? t.acik(ton[i]) : t.koyu(-ton[i]))) }
            c.append(Katman(Yol.cokgen(s.map { $0 * 0.45 }), t.acik(0.6)))
            return m(Parca([Katman(cizgi: Yol.daire(.sifir, 13), Renk(0xE9C8FF), 1.4, opaklik: 0.5)]), Parca(hareket: [.nefes(oran: 0.07, hiz: 1.3)], o), Parca(c, hareket: [.nefes(oran: 0.04, hiz: 1.3, faz: 0.5)]))
        case .ogrenme:
            let k = Renk(0xF8E9C6)
            var l = [hacim(yum(-18, -9, -9, -11, 0, -8.4, 9, -11, 18, -9, 18, 12, 9, 11, 0, 14, -9, 11, -18, 12), ahsap, 1.8)]
            for s in [1.0, -1] {
                l.append(hacim(Yol.egri(nk([0, -8, 5 * s, -12.4, 15.4 * s, -11.4, 15.4 * s, 8.4, 6 * s, 7.6, 0, 11]), gerginlik: 0.5), s < 0 ? k : k.koyu(0.08), 1.4, koyu: 0.22))
            }
            for y in [-6.4, -2.4, 1.6] { l.append(Katman(cizgi: hat(-12.6, y - 0.6, -7.6, y - 0.6, -3.2, y + 1.6), Renk(0x8A5A3A), 1.4)) }
            l += [Katman(cizgi: Yol.daire(V(8.4, -1.8), 5), Renk(0x2C6FA8), 1.3), Katman(Yol.yildiz(V(8.4, -1.8), 6.2, 1.7, 4), kizil), Katman(cizgi: kirik(0, -7.6, 0, 10.8), k.koyu(0.6), 1.4)]
            l.append(hacim(kose(-1.8, 9, 1.8, 9, 1.8, 18, 0, 15.8, -1.8, 18), kizil, 1.1))
            return m(Parca(l))
        case .kese:
            let c = Renk(0xB0693A)
            var ar: [Katman] = []
            for p in [V(-5.6, -10.4), V(5.6, -10.8), V(0, -13)] { ar.append(hacim(Yol.daire(p, 5), altinR, 1.3, acik: 0.65)); ar.append(Katman(Yol.yildiz(p, 3, 1.5, 8), Renk(0xFFF0A8))) }
            var l = [hacim(yum(-8.6, -6.6, 0, -4.8, 8.6, -6.6, 6.4, -2.6, 14, 6, 13, 14, 6, 17.4, -6, 17.4, -13, 14, -14, 6, -6.4, -2.6), c, 1.8)]
            l.append(Katman(cizgi: hat(-9.6, 3.6, -11.4, 8, -10.4, 12), c.acik(0.75), 1.5, opaklik: 0.7))
            l += serit(hat(-6.8, -2.6, 0, -1.2, 6.8, -2.6), altinR, 2.2)
            l += [hacim(Yol.daire(V(0, 7.6), 6), altinR, 1.4, acik: 0.65), Katman(Yol.yildiz(V(0, 7.6), 4.4, 2.2, 8), Renk(0xFFF0A8)), Katman(Yol.daire(V(0, 7.6), 1.5), kizil)]
            return m(Parca(ar, hareket: [.kay(dx: 0, dy: -1, hiz: 0.8)]), Parca(l))
        case .guc:
            let s = kose(4.4, -18, -10.4, 2.4, -2, 3, -5.4, 18, 10.6, -3.6, 2, -4.2)
            var n: [Katman] = []
            for i in 0..<8 { n.append(Katman(Yol.elips(V.aci(Double(i) * 45 * derece, 17.6), 1.5, 1.5), Renk(0xC9B0FF))) }
            return m(Parca(n, hareket: [.don(derece: 40)]), Parca([Katman(cizgi: Yol.daire(.sifir, 13.4), Renk(0xBFA2FF), 1.8, opaklik: 0.7)], hareket: [.nefes(oran: 0.06, hiz: 1)]), Parca([hacim(s, Renk(0xFFD23C), 2, acik: 0.7, koyu: 0.25), Katman(cizgi: kirik(2.6, -13, -6.6, 0.4), .beyaz, 1.4, opaklik: 0.85)], hareket: [.nefes(oran: 0.05, hiz: 2)]))
        case .kader:
            func zar(_ r: Renk, _ b: Renk, _ n: [V]) -> [Katman] { [hacim(Yol.kutu(.sifir, 17, 17, kose: 4), r, 1.8, koyu: 0.35), Katman(cizgi: hat(-6, -3.6, -5.6, -5.8, -3, -6.2), .beyaz, 1.3, opaklik: 0.8)] + n.map { Katman(Yol.daire($0, 1.9), b) } }
            return m(Parca(V(-6.6, 5.6), hareket: [.sallan(derece: 6, hiz: 0.6)], zar(krem, kizil, [V(-4, -3.6), V(4, 4), V(0, 0), V(4, -3.6), V(-4, 4)]).cv(-14)),
                Parca(V(7.4, -6), hareket: [.sallan(derece: 6, hiz: 0.6, faz: 0.5)], zar(turkuaz, .beyaz, [V(-4, -4), V(0, 0), V(4, 4)]).cv(18)),
                Parca(hareket: [.yanip(alt: 0.1, hiz: 1)], isik: true, [cihar(V(-11, -11), 4.6), cihar(V(13, 11), 3.6)]))
        case .onarim:
            // çekiç (sağa yatık) ve anahtar (sola yatık) çapraz
            let cekic = [hacim(Yol.kutu(V(0, 4), 5, 27, kose: 2), ahsap.acik(0.12), 1.6), hacim(kose(-9.6, -16, 5.6, -16, 11.6, -11.6, 5.6, -7, -9.6, -7), celik, 1.7, acik: 0.6), Katman(Yol.kutu(V(0, -11.5), 5.4, 9), altinR.koyu(0.1))]
            var an = serit(kirik(0, -6, 0, 13), Renk(0xF2A93B), 4.4)
            an.append(hacim(kose(-6.6, -17.6, -2.8, -14.4, -2.6, -10.4, 2.6, -10.4, 2.8, -14.4, 6.6, -17.6, 8, -10.6, 3.8, -5, -3.8, -5, -8, -10.6), Renk(0xF2A93B), 1.6))
            an.append(hacim(Yol.daire(V(0, 13.4), 4.8), Renk(0xF2A93B), 1.6)); an.append(Katman(Yol.daire(V(0, 13.4), 1.9), Renk(0x4A2A10)))
            return m(Parca(an.cv(42)), Parca(hareket: [.sallan(derece: 5, hiz: 1)], cekic.cv(-42)))
        case .baslangic:
            func kart(_ a: Double, _ x: Double, _ r: Renk) -> [Katman] { [hacim(Yol.kutu(V(0, -4), 15, 22, kose: 2.6).tasi(V(x, 3), don: a), krem, 1.7, koyu: 0.25), hacim(Yol.kutu(V(0, -4), 10.6, 17.4, kose: 1.6).tasi(V(x, 3), don: a), r, 0.8)] }
            return m(Parca(kart(-24, -6, turkuaz.koyu(0.15)) + kart(24, 6, Renk(0x7A55E0))), Parca(V(0, 1), hareket: [.kay(dx: 0, dy: -1, hiz: 0.8)], kart(0, 0, kizil).map { var k = $0; k.yol = k.yol.tasi(V(0, -2)); return k } + [Katman(Yol.yildiz(V(0, -3), 5.6, 2.6, 5), Renk(0xFFE07A), cizgi: Renk(0x5A1210), kalinlik: 1)]),
                Parca(V(11.4, 11.6), hareket: [.nefes(oran: 0.08, hiz: 1.1)], [hacim(Yol.daire(.sifir, 6), Renk(0x4CC25A), 1.6), Katman(cizgi: kirik(-3.2, 0, 3.2, 0), .beyaz, 2.3), Katman(cizgi: kirik(0, -3.2, 0, 3.2), .beyaz, 2.3)]))
        }
    }
}
