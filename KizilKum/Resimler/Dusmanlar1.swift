import Foundation

// Çöl yaratıkları (ilk 12). Hepsi aşağıya, oyuncuya bakar; ışık sol üstten.

/// Koyulaşırken doygunlaşan gölge (baskın renk kanalı daha az düşer): çamurlaşmaz. k = parlaklık çarpanı
private func golge(_ r: Renk, _ k: Double) -> Renk {
    let m = max(r.r, r.g, r.b, 0.01), a = k * 0.62, b = k * 0.38
    return Renk(r: r.r * (a + b * r.r / m), g: r.g * (a + b * r.g / m), b: r.b * (a + b * r.b / m), a: r.a)
}
/// Zeminden ayrılsın diye ana rengi canlandırır
private func canli(_ r: Renk, _ k: Double = 1.4) -> Renk {
    let o = (r.r + r.g + r.b) / 3, p = 1.12
    return Renk(r: kis((o + (r.r - o) * k) * p, 0, 1), g: kis((o + (r.g - o) * k) * p, 0, 1), b: kis((o + (r.b - o) * k) * p, 0, 1), a: r.a)
}
/// Kendi renginin çok koyusu: dış çizgi
private func kenar(_ r: Renk) -> Renk { golge(r, 0.36).karis(Renk(0x2A0E22), 0.35) }

/// Üç ton gölgeli, dış çizgili biçim + sol üstte ince ışık
private func hacim(_ y: Yol, _ r: Renk, _ k: Double = 1.4, isik: Double = 0.55, koyu: Double = 0.36) -> [Katman] {
    let (a, b) = y.sinir, w = b.x - a.x, h = b.y - a.y, o = V((a.x + b.x) / 2, (a.y + b.y) / 2)
    let ic = y.tasi(V(o.x * 0.2 - w * 0.03, o.y * 0.2 - h * 0.035), olcek: V(0.8, 0.8))
    return [Katman(y, .dogrusal(V(a.x + w * 0.2, a.y), V(b.x - w * 0.2, b.y), [(0, r.acik(0.32)), (0.48, r), (1, golge(r, 1 - koyu))]), cizgi: kenar(r), kalinlik: k),
            Katman(ic, .dogrusal(V(a.x + w * 0.2, a.y + h * 0.05), V(o.x + w * 0.05, o.y + h * 0.08), [(0, r.acik(0.75).saydam(isik)), (1, r.acik(0.6).saydam(0))]))]
}
/// Katmanları alt alta yazdırır (uzun `+` zinciri derleyiciyi boğuyor)
@resultBuilder private enum Ustuste {
    static func buildExpression(_ k: Katman) -> [Katman] { [k] }
    static func buildExpression(_ k: [Katman]) -> [Katman] { k }
    static func buildArray(_ k: [[Katman]]) -> [Katman] { k.flatMap { $0 } }
    static func buildBlock(_ k: [Katman]...) -> [Katman] { k.flatMap { $0 } }
}
private func parca(_ k: V, _ h: [Hareket], @Ustuste _ c: () -> [Katman]) -> Parca { Parca(k, hareket: h, c()) }
/// Sol + sağ eş parça; ışık yönü iki yanda da sol üst kalır
private func cift(_ k: V, _ h: [Hareket], @Ustuste _ c: ((Yol) -> Yol) -> [Katman]) -> [Parca] {
    [Parca(k, hareket: h, c { $0 }), Parca(V(-k.x, k.y), hareket: Parca(k, hareket: h, []).ayna.hareket, c { $0.ayna })]
}
/// İki yanı birden isteyen süs (aynı parça içinde)
private func iki(@Ustuste _ f: (Double) -> [Katman]) -> [Katman] { f(-1) + f(1) }

/// İri parlak göz. yan: -1 sol, 1 sağ. kapak: göz kapağının indiği oran; egim: kızgınlık (eksi = saf/şaşkın); bebek: göz bebeği
private func goz(_ m: V, _ r: Double, _ yan: Double, iris: Renk, deri: Renk, ak: Renk = Renk(0xFFF8E4), kapak: Double = 0.42, egim: Double = 24, dikey: Bool = false, bebek: Double = 0.36, kas: Double = 1.5) -> [Katman] {
    let c = kenar(deri), p = m + V(-yan * r * 0.16, r * 0.2)
    var l = [Katman(.daire(m, r), .dogrusal(m + V(0, -r), m + V(0, r), [(0, ak.koyu(0.3)), (0.5, ak), (1, ak)]), cizgi: c, kalinlik: 1.1),
             Katman(.daire(p, r * 0.66), .radyal(p + V(0, r * 0.3), r * 0.8, [(0, iris.acik(0.45)), (0.6, iris), (1, iris.koyu(0.4))])),
             Katman(dikey ? .elips(p, r * 0.2, r * 0.58) : .daire(p, r * bebek), Renk(0x1A0A14))]
    // kapak: dairenin üstü, içe doğru inen eğik kesim
    let e = V.aci(yan < 0 ? egim * derece : -egim * derece), n = V(-e.y, e.x), t = 1 - 2 * kapak, h = (1 - t * t).squareRoot()
    let a0 = atan2(-t, -h), a1 = atan2(-t, h)
    let yay = (0...8).map { i -> V in let a = a0 + (a1 - a0) * Double(i) / 8; return m + (e * cos(a) + n * sin(a)) * (r * 1.04) }
    l.append(Katman(.cokgen(yay), golge(deri, 0.88)))
    l.append(Katman(cizgi: .cokgen([yay[0], yay[8]], kapali: false), c, kas))
    l.append(Katman(.daire(p + V(-r * 0.24, -r * 0.16), r * 0.23), .beyaz))
    return l
}
/// Aşağı sarkan diş
private func dis(_ p: V, _ en: Double, _ boy: Double, _ c: Renk = Renk(0xFFF6DC)) -> Katman {
    Katman(.egri([p + V(-en / 2, 0), p + V(en / 2, 0), p + V(en * 0.12, boy)], gerginlik: 0.35), c, cizgi: Renk(0x4A2030), kalinlik: 0.5)
}
private func cizgi(_ n: [V], _ r: Renk, _ k: Double, _ o: Double = 1) -> Katman { Katman(cizgi: .egri(n, kapali: false), r, k, opaklik: o) }
private let agiz = Renk(0x4A1226), dil = Renk(0xF2607A), firuze = Renk(0x35C9BE)

enum DusmanResim1 {
    static func al(_ d: Dusman) -> Resim? {
        let r = canli(d.renk)
        switch d {
        case .tilki: return Resim(d.ad, tilki(r.karis(Renk(0xFF8A2E), 0.5)))
        case .cingirak: return Resim(d.ad, cingirak(r))
        case .akbaba: return Resim(d.ad, akbaba(r))
        case .sirtlan: return Resim(d.ad, sirtlan(r.karis(Renk(0xE8B04E), 0.6)))
        case .kirpi: return Resim(d.ad, kirpi(r.karis(Renk(0xD0642E), 0.45)))
        case .kaktus: return Resim(d.ad, kaktus(r))
        case .varan: return Resim(d.ad, varan(r))
        case .tatu: return Resim(d.ad, tatu(r))
        case .kobra: return Resim(d.ad, kobra(r))
        case .devekusu: return Resim(d.ad, devekusu(r))
        case .yarasa: return Resim(d.ad, yarasa(r))
        case .vatoz: return Resim(d.ad, vatoz(r))
        default: return nil
        }
    }

    // MARK: Fennek — yüzünden büyük kulaklar, kabarık kuyruk
    private static func tilki(_ r: Renk) -> [Parca] {
        let krem = Renk(0xFFEFD0), uc = Renk(0x6B3524)
        let kuyruk = parca(V(0, -1), [.sallan(derece: 16, hiz: 1.1)]) {
            hacim(.egri([V(-2, 0), V(-5, -6), V(-3.6, -12.6), V(1, -16.4), V(5, -11), V(4, -4), V(2, 0)]), r)
            Katman(.egri([V(-3.4, -12.2), V(-1.4, -14.6), V(1, -15.8), V(4.2, -12), V(2.2, -10.8), V(0.4, -12.4), V(-1.4, -10.6)], gerginlik: 0.7), uc)
        }
        let kulak = cift(V(-5, 1), [.sallan(derece: 5, hiz: 0.9)]) { y in
            hacim(y(.egri([V(4, -1), V(1, -8), V(-6.4, -15.6), V(-11, -12), V(-10.4, -4.6), V(-4, 3)], gerginlik: 0.8)), r)
            Katman(y(.egri([V(1.4, -2), V(-1, -7), V(-6.4, -12.6), V(-8.6, -10), V(-7.8, -4.6), V(-3.2, 0.6)], gerginlik: 0.8)), .dogrusal(V(0, -12), V(0, 1), [(0, Renk(0xF79A8C)), (1, Renk(0xA8434E))]))
            Katman(y(.egri([V(1.4, -2), V(-1, -7), V(-3.2, -9.2), V(-2.2, -4), V(-0.8, -0.6)], gerginlik: 0.8)), krem.saydam(0.85))
        }
        let pati = cift(V(-4.4, 9), [.kay(dx: 0, dy: 1.3, hiz: 2.2)]) { y in
            hacim(y(.elips(V(0, 3), 2.5, 3.2)), uc.acik(0.12), 1.2)
        }
        let kafa = parca(V(0, 4), [.sallan(derece: 4, hiz: 0.55)]) {
            hacim(.egri([V(0, -6.4), V(6.4, -5), V(10.6, 0.4), V(7.2, 4.8), V(2.6, 8.8), V(0, 9.6), V(-2.6, 8.8), V(-7.2, 4.8), V(-10.6, 0.4), V(-6.4, -5)], gerginlik: 0.85), r)
            iki { s in
                [Katman(.egri([V(s * 10, 0.8), V(s * 5.4, 1.6), V(s * 1.2, 5), V(s * 0.2, 9), V(s * 2.6, 8.2), V(s * 7, 4.4)], gerginlik: 0.7), krem)]
            }
            Katman(.egri([V(0, -5.4), V(1.5, -2), V(0, 3), V(-1.5, -2)]), r.koyu(0.3).saydam(0.55))
            iki { s in
                goz(V(s * 4.7, 0.2), 3.6, s, iris: Renk(0x7A3A12), deri: r, kapak: 0.2, egim: 20, bebek: 0.44)
            }
            cizgi([V(-2.6, 7), V(0, 8), V(2.6, 7)], uc, 0.8)
            dis(V(-1.8, 7.3), 1.2, 2)
            dis(V(1.8, 7.3), 1.2, 2)
            Katman(.egri([V(-1.8, 4.4), V(1.8, 4.4), V(0, 6.6)], gerginlik: 0.7), Renk(0x32141C))
            Katman(.daire(V(-0.5, 4.9), 0.45), .beyaz)
        }
        return [kuyruk] + pati + kulak + [kafa]
    }

    // MARK: Çıngıraklı — S gövde sıkışıp açılır, çıngırak titrer
    private static func cingirak(_ r: Renk) -> [Parca] {
        let desen = Renk(0x5B2E22), krem = Renk(0xF4DDA8)
        let hat = [V(0, -14), V(7, -13), V(10.5, -9.4), V(5, -6.4), V(-4, -5), V(-10.5, -1.6), V(-6, 2.4), V(0, 5), V(1, 9)]
        let govde = parca(.sifir, [.cirpX(oran: 0.3, hiz: 0.9)]) {
            hacim(.uzuv(hat, [3.6, 5.4, 6.4, 7.2, 7.8, 7.8, 7.4, 6.4, 5.4]), r, isik: 0)
            cizgi([V(5.6, -14), V(9.4, -12.4), V(11, -10)], r.acik(0.6), 1.1, 0.8)
            cizgi([V(-4, -7.2), V(-9, -5.4), V(-12.2, -2)], r.acik(0.6), 1.1, 0.8)
            [V(8.6, -11.4), V(6.6, -6.9), V(0.4, -5.7), V(-6.4, -4), V(-8.4, 0.5), V(-3, 3.8)].enumerated().flatMap { i, p -> [Katman] in
                let a = [40.0, -20, 8, 25, 40, 24][i], o = Yol.yildiz(.sifir, 2.5, 1.5, 2, don: 0)
                return [Katman(o.tasi(p, olcek: V(1.15, 1.15), don: a), krem), Katman(o.tasi(p, olcek: V(0.78, 0.78), don: a), desen)] }
        }
        let zil = parca(V(0, -13.6), [.sallan(derece: 24, hiz: 7)]) {
            [0, 1, 2].flatMap { i -> [Katman] in let k = Double(i); return hacim(.kutu(V(-0.5 * k, 0.4 - 2.3 * k), 7.4 - k * 1.5, 3.3, kose: 1.5), Renk(0xF2C14E), 1.1) }
        }
        let dilP = parca(V(0, 17), [.cirpY(oran: 0.85, hiz: 1.7)]) {
            Katman(cizgi: .cokgen([V(0, -1), V(0, 2.4), V(-1.5, 4.6)], kapali: false), dil.koyu(0.15), 1.1)
            Katman(cizgi: .cokgen([V(0, 2.4), V(1.5, 4.6)], kapali: false), dil.koyu(0.15), 1.1)
        }
        let kafa = parca(V(0, 8), [.sallan(derece: 9, hiz: 0.9, faz: 0.2)]) {
            hacim(.egri([V(0, -3.6), V(4, -2.4), V(8, 2), V(6.6, 5.6), V(3.4, 9.4), V(0, 10.2), V(-3.4, 9.4), V(-6.6, 5.6), V(-8, 2), V(-4, -2.4)]), r.acik(0.08))
            Katman(.egri([V(0, -2.6), V(2.6, 0), V(0, 4), V(-2.6, 0)], gerginlik: 0.6), desen.saydam(0.9))
            Katman(.egri([V(0, -1.4), V(1.2, 0), V(0, 2), V(-1.2, 0)], gerginlik: 0.6), krem)
            iki { s in
                goz(V(s * 4.2, 2.6), 2.6, s, iris: Renk(0xD6E62B), deri: r, kapak: 0.38, egim: 28, dikey: true)
            }
            cizgi([V(-5, 6.4), V(-2, 7.6), V(0, 7.2), V(2, 7.6), V(5, 6.4)], desen.koyu(0.4), 0.9)
            dis(V(-2.4, 7.4), 1.3, 3)
            dis(V(2.4, 7.4), 1.3, 3)
        }
        return [zil, govde, dilP, kafa]
    }

    // MARK: Leş Akbabası — geniş parmaklı kanat, beyaz yaka, kel kafa
    private static func akbaba(_ r: Renk) -> [Parca] {
        let ten = Renk(0xFF7F6E), gaga = Renk(0xFFC23D), yaka = Renk(0xFFEBCB)
        let kuyruk = parca(V(0, -6), [.sallan(derece: 5, hiz: 1.3)]) {
            hacim(.cokgen([V(-3, 2), V(-6, -7), V(-3, -6.4), V(0, -9), V(3, -6.4), V(6, -7), V(3, 2)]), r.koyu(0.15))
        }
        let kanat = cift(V(-5, -3), [.sallan(derece: 13, hiz: 1.3), .cirpX(oran: 0.16, hiz: 1.3, faz: 0.25)]) { y in
            hacim(y(.egri([V(3, -3), V(-5, -8), V(-12, -8), V(-19, -3.6), V(-16.6, -2.6), V(-18.6, 1.6), V(-15, 0.8), V(-15.6, 5.4), V(-11.6, 3.4), V(-11, 8), V(-7.4, 5), V(-5, 8.6), V(2, 6)], gerginlik: 0.55)), r.koyu(0.22))
            hacim(y(.egri([V(3, -3), V(-5, -7.6), V(-11.6, -7.6), V(-15.4, -4), V(-11, -1.4), V(-6, 1.8), V(2, 4)], gerginlik: 0.7)), r.acik(0.08), 0.9)
            Katman(cizgi: y(.egri([V(-13, -5), V(-8.4, -2.6), V(-3, 0.4)], kapali: false)), yaka.saydam(0.55), 1.1)
        }
        let govde = parca(V(0, -2), [.nefes(oran: 0.03, hiz: 1.3)]) {
            hacim(.elips(V(0, 0), 7, 8.4), r)
        }
        let yakaP = parca(V(0, 4), [.sallan(derece: 5, hiz: 0.65)]) {
            hacim(.egri((0..<22).map { i in let u = i % 2 == 0 ? 10.0 : 8; return V(cos(Double(i) * .pi / 11) * u, sin(Double(i) * .pi / 11) * u * 0.8 - 1.4) }, gerginlik: 0.7), yaka, 1.2, koyu: 0.24)
        }
        let kafa = parca(V(0, 4), [.sallan(derece: 8, hiz: 0.65), .kay(dx: 0, dy: 0.8, hiz: 1.3)]) {
            Katman(.egri([V(-1.4, -4.6), V(-3.4, -7.4), V(-0.6, -5.8), V(0.4, -8.4), V(1, -5.6), V(3.2, -7), V(1.4, -4.4)], gerginlik: 0.3), Renk(0x3A1B28))
            hacim(.egri([V(0, -5.4), V(5, -3.6), V(6.2, 0.6), V(3.6, 4.6), V(0, 5.6), V(-3.6, 4.6), V(-6.2, 0.6), V(-5, -3.6)]), ten)
            iki { s in
                goz(V(s * 3.1, -0.4), 2.7, s, iris: Renk(0xF2C200), deri: ten, kapak: 0.44, egim: 26)
            }
            hacim(.egri([V(-2.6, 2.4), V(0, 1), V(2.6, 2.4), V(2.4, 6), V(0.6, 10.6), V(-0.8, 10.4), V(-0.6, 8.4), V(-2.2, 6.4)], gerginlik: 0.7), gaga, 1.2)
            Katman(.elips(V(-0.9, 3.8), 0.5, 0.8), kenar(gaga))
            Katman(.elips(V(1, 3.8), 0.5, 0.8), kenar(gaga))
        }
        return [kuyruk] + kanat + [govde, yakaP, kafa]
    }

    // MARK: Sırtlan — sırıtır; çenesi gülmekten durmaz
    private static func sirtlan(_ r: Renk) -> [Parca] {
        let koyuR = Renk(0x4A3032), burun = Renk(0x8A5548)
        let bacak = cift(V(-7, -3), [.kay(dx: 0, dy: 1.6, hiz: 2.4)]) { y in
            hacim(y(.uzuv([V(1, -3), V(-1.6, 3), V(-1, 8)], [6, 5, 4.4])), koyuR.acik(0.1), 1.2)
        }
        let govde = parca(V(0, -7), [.nefes(oran: 0.03, hiz: 1.2)]) {
            hacim(.egri([V(0, -9), V(6, -7), V(9.4, 0), V(8, 7), V(-8, 7), V(-9.4, 0), V(-6, -7)]), r)
            [V(-5.6, -3.4), V(5.8, -2.6), V(-6.6, 1.4), V(6.8, 2), V(4.4, -6)].map { Katman(.elips($0, 1.6, 1.2), koyuR.saydam(0.8)) }
        }
        let yele = parca(V(0, -7), [.cirpX(oran: 0.1, hiz: 1.2)]) {
            hacim(.egri([V(-4.6, 6), V(-6, 0), V(-3.4, -2.4), V(-4.4, -7), V(-1.4, -5.8), V(0, -10.4), V(1.4, -5.8), V(4.4, -7), V(3.4, -2.4), V(6, 0), V(4.6, 6)], gerginlik: 0.35), koyuR, 1.1)
        }
        let kulak = cift(V(-6.6, -1), [.sallan(derece: 9, hiz: 2.4)]) { y in
            hacim(y(.egri([V(3.4, 1), V(2.6, -6), V(-1.6, -9.4), V(-6.6, -7), V(-6.8, -1), V(-1.6, 4)])), r.koyu(0.08))
            Katman(y(.egri([V(1, -0.6), V(0.8, -4.6), V(-1.8, -7), V(-4.8, -5.2), V(-4.6, -1), V(-1.2, 1.6)])), .dogrusal(V(0, -7), V(0, 2), [(0, Renk(0xD9766E)), (1, Renk(0x6E2F3C))]))
        }
        let cene = parca(V(0, 7), [.kay(dx: 0, dy: 0.8, hiz: 2.4), .cirpY(oran: 0.24, hiz: 2.4)]) {
            hacim(.egri([V(-8.6, -2), V(8.6, -2), V(7.4, 4), V(3.6, 8.4), V(0, 9.4), V(-3.6, 8.4), V(-7.4, 4)]), burun)
            Katman(.egri([V(-7.6, -2), V(7.6, -2), V(6, 3.4), V(2.8, 6.8), V(0, 7.4), V(-2.8, 6.8), V(-6, 3.4)]), agiz)
            Katman(.elips(V(0, 4.8), 3.2, 2.2), dil)
            for (x, y) in [(-5, 4.4), (-2.6, 6.8), (2.6, 6.8), (5, 4.4)] { Katman(.cokgen([V(x - 1.2, y), V(x + 1.2, y), V(x, y - 2.8)]), Renk(0xFFF6DC)) }
        }
        let kafa = parca(V(0, 2), [.sallan(derece: 5, hiz: 0.6)]) {
            hacim(.egri([V(0, -8), V(6, -6.4), V(9.6, -1.4), V(10.6, 3), V(8, 5.4), V(0, 7), V(-8, 5.4), V(-10.6, 3), V(-9.6, -1.4), V(-6, -6.4)]), r.acik(0.12))
            Katman(.egri([V(-2.8, -7.4), V(0, -8), V(2.8, -7.4), V(1.6, -3.6), V(0, -0.6), V(-1.6, -3.6)], gerginlik: 0.6), koyuR)
            iki { s in
                Katman(.elips(V(s * 8.4, 0.6), 1.1, 0.9), koyuR.saydam(0.8))
                Katman(.elips(V(s * 7.4, -3.6), 1, 0.8), koyuR.saydam(0.8))
            }
            for (x, y, b) in [(-7.4, 4.6, 2.2), (-5, 5.8, 3.8), (-2.5, 6.4, 2.5), (0, 6.6, 2.3), (2.5, 6.4, 2.5), (5, 5.8, 3.8), (7.4, 4.6, 2.2)] { dis(V(x, y), 2.5, b) }
            hacim(.egri([V(0, -1.4), V(3, 0.2), V(6, 2.6), V(10, 2.4), V(8.4, 5.6), V(4.4, 6.6), V(0, 6.4), V(-4.4, 6.6), V(-8.4, 5.6), V(-10, 2.4), V(-6, 2.6), V(-3, 0.2)], gerginlik: 0.85), burun, 1)
            iki { s in
                goz(V(s * 4.6, -2), 3.3, s, iris: Renk(0xF6C81E), deri: r, kapak: 0.2, egim: 26, bebek: 0.24)
            }
            Katman(.egri([V(-3, 0.6), V(3, 0.6), V(1.4, 3.8), V(-1.4, 3.8)], gerginlik: 0.9), Renk(0x241018))
            Katman(.elips(V(-0.9, 1.3), 1, 0.55), Renk.beyaz.saydam(0.85))
        }
        return bacak + [govde, yele] + kulak + [cene, kafa]
    }

    // MARK: Çöl Kirpisi — dikenli top, sivri burun
    private static func kirpi(_ r: Renk) -> [Parca] {
        func tac(_ n: Int, _ d: Double, _ i: Double, _ kay: Double, _ y0: Double = 0) -> Yol {
            .cokgen((0..<n * 2).map { k in V.aci((Double(k) * 180 / Double(n) + kay) * derece, k % 2 == 0 ? d : i) + V(0, y0) })
        }
        func uclar(_ n: Int, _ d: Double, _ kay: Double, _ y0: Double = 0) -> [Katman] {
            (0..<n).map { k in let a = (Double(k) * 360 / Double(n) + kay) * derece, e = V.aci(a), t = V(-e.y, e.x), c = e * d + V(0, y0)
                return Katman(.cokgen([c, c - e * 2.7 + t * 0.7, c - e * 2.7 - t * 0.7]), Renk(0xFFE9BE)) }
        }
        let ayak = cift(V(-5, 9.6), [.kay(dx: 0.6, dy: 1.2, hiz: 2.6)]) { y in
            hacim(y(.elips(V(0, 2), 2.4, 2.6)), Renk(0xD8A078), 1.1)
        }
        let arkaD = parca(V(0, -0.4), [.sallan(derece: 5, hiz: 1), .nefes(oran: 0.04, hiz: 1)]) {
            hacim(tac(15, 14.4, 9.6, 6), r.koyu(0.35), 1.3)
            uclar(15, 14, 6)
        }
        let onD = parca(V(0, -0.8), [.sallan(derece: -5, hiz: 1), .nefes(oran: 0.05, hiz: 1, faz: 0.3)]) {
            hacim(tac(13, 11.4, 7.4, 0), r, 1.1)
            uclar(13, 11, 0)
            hacim(tac(9, 7.4, 4.4, 10, -2), r.acik(0.14), 1)
            uclar(9, 7, 10, -2)
        }
        let yuz = parca(V(0, 4), [.kay(dx: 0, dy: 0.6, hiz: 1.4), .sallan(derece: 5, hiz: 0.7)]) {
            iki { s in
                hacim(.elips(V(s * 6.2, -4), 2.3, 2.3), Renk(0xD8A078), 1.1)
            }
            hacim(.egri([V(0, -4), V(2.4, -5.4), V(6.6, -3.4), V(7.4, 1.4), V(3.8, 5.6), V(0, 8.6), V(-3.8, 5.6), V(-7.4, 1.4), V(-6.6, -3.4), V(-2.4, -5.4)], gerginlik: 0.9), Renk(0xFFDFB0), 1.3, koyu: 0.22)
            iki { s in
                goz(V(s * 3.5, -0.6), 3.1, s, iris: Renk(0xD0402A), deri: Renk(0xC98A5C), kapak: 0.3, egim: 28)
            }
            iki { s in
                [Katman(.elips(V(s * 5, 3), 1.4, 0.8), Renk(0xF08A78, 0.7))]
            }
            cizgi([V(-3, 4.8), V(-1, 5.6), V(0, 5), V(1, 5.6), V(3, 4.8)], Renk(0x5E2B2A), 0.8)
            dis(V(-1.5, 5.4), 1.1, 1.7)
            dis(V(1.5, 5.4), 1.1, 1.7)
            Katman(.elips(V(0, 7.4), 1.9, 1.6), Renk(0x32141C))
            Katman(.daire(V(-0.6, 6.9), 0.5), .beyaz)
        }
        return ayak + [arkaD, onD, yuz]
    }

    // MARK: Yürüyen Kaktüs — kollar havada, tepesinde çiçek
    private static func kaktus(_ r: Renk) -> [Parca] {
        let diken = Renk(0xFFF3C4), acikY = r.acik(0.35)
        func dikenler(_ l: [V]) -> [Katman] { l.map { p in Katman(.yildiz(p, 1.5, 0.42, 4, don: 20), diken) } }
        let bacak = [0.0, 0.5].enumerated().map { i, f -> Parca in
            let s = i == 0 ? -1.0 : 1.0
            return parca(V(s * 4, 13), [.kay(dx: 0, dy: 1.5, hiz: 1.4, faz: f), .sallan(derece: 9, hiz: 1.4, faz: f)]) {
            hacim(.egri([V(-2, -3), V(2, -3), V(2.2, 3), V(s > 0 ? 5 : 2.6, 6), V(1, 7.4), V(-1, 7.4), V(s < 0 ? -5 : -2.6, 6), V(-2.2, 3)], gerginlik: 0.8), r.koyu(0.18), 1.3)
        }
        }
        let sol = parca(V(-8, 2), [.sallan(derece: 11, hiz: 1.4)]) {
            hacim(.uzuv([V(3, 1.6), V(-3, 1.4), V(-6, -2), V(-6.4, -8)], [5, 6, 6, 5]), r.koyu(0.06))
            dikenler([V(-6.6, -6), V(-5, -0.4)])
        }
        let sag = parca(V(8, -1), [.sallan(derece: -11, hiz: 1.4, faz: 0.15)]) {
            hacim(.uzuv([V(-3, 1.6), V(3, 1.4), V(6, -1.4), V(6, -6.6)], [5, 6, 6, 5]), r.koyu(0.1))
            dikenler([V(6, -5), V(4.6, 0.4)])
        }
        let govde = parca(V(0, 14), [.cirpY(oran: 0.05, hiz: 2.8)]) {
            hacim(.egri([V(0, -30), V(6, -28.4), V(9, -22), V(9.6, -10), V(8.4, -2), V(4, 1), V(-4, 1), V(-8.4, -2), V(-9.6, -10), V(-9, -22), V(-6, -28.4)], gerginlik: 0.95), r)
            iki { s in
                [cizgi([V(s * 3, -28), V(s * 5, -20), V(s * 5.4, -9), V(s * 4, -1)], r.koyu(0.45), 1, 0.6)]
            }
            cizgi([V(-7.2, -23), V(-7.8, -14), V(-7.4, -7)], acikY, 1.1, 0.8)
            dikenler([V(0, -25), V(-7, -19.6), V(7.2, -20), V(-7.6, -5), V(7.8, -6), V(0, -0.8)])
        }
        let yuz = parca(V(0, 1), [.kay(dx: 0, dy: 0.7, hiz: 2.8)]) {
            iki { s in
                goz(V(s * 4, -4), 3.5, s, iris: Renk(0xE84A2A), deri: r, kapak: 0.42, egim: 26, kas: 2.2)
            }
            Katman(.egri([V(-5.4, 3), V(0, 1.8), V(5.4, 3), V(4.4, 7), V(0, 8), V(-4.4, 7)], gerginlik: 0.8), agiz, cizgi: kenar(r), kalinlik: 1.2)
            Katman(.elips(V(0, 6.6), 2.6, 1.1), dil)
            [-3.4, -1.1, 1.1, 3.4].map { dis(V($0, 2.3 + abs($0) * 0.1), 2, 2.4) }
            [-2.2, 2.2].map { x in Katman(.cokgen([V(x - 1, 7.5), V(x + 1, 7.5), V(x, 5.4)]), Renk(0xFFF6DC)) }
        }
        let cicek = parca(V(0, -16), [.sallan(derece: 14, hiz: 1.4), .nefes(oran: 0.06, hiz: 1.4)]) {
            (0..<5).flatMap { i in hacim(Yol.elips(V(3, 0), 2.6, 1.8).tasi(.sifir, don: Double(i) * 72 - 90), Renk(0xFF5C93), 0.9) }
            Katman(.daire(.sifir, 1.7), Renk(0xFFD23E), cizgi: Renk(0x8A2A2A), kalinlik: 0.7)
        }
        return bacak + [sol, sag, govde, cicek, yuz]
    }

    // MARK: Varan — yayvan kertenkele, çatal dilli
    private static func varan(_ r: Renk) -> [Parca] {
        let bant = Renk(0x3C3A26), sari = Renk(0xF0D672)
        func bacak(_ k: V, _ f: Double, _ on: Bool) -> [Parca] {
            cift(k, [.sallan(derece: 15, hiz: 1.5, faz: f)]) { y in
            let d = on ? 1.0 : -0.7
            [V(-11.6, d * 5.4), V(-12.6, d * 2.6), V(-9.4, d * 7)].map { Katman(cizgi: y(.cokgen([V(-8.4, d * 3), $0], kapali: false)), kenar(r), 2) }
            hacim(y(.uzuv([V(1, 0), V(-4.6, -d * 1.4), V(-8.6, d * 3)], [5, 4.6, 3.8])), golge(r, 0.85), 1.2)
        }
        }
        let kuyruk = parca(V(0, -7), [.sallan(derece: 13, hiz: 0.75)]) {
            hacim(.uzuv([V(0, 3), V(-0.6, -3), V(2.4, -8), V(1, -14.4)], [7.4, 6, 3.8, 1.2]), r, isik: 0)
            for (p, w) in [(V(-0.4, -2), 2.3), (V(1, -5.6), 1.7), (V(2.2, -8.8), 1.1)] { cizgi([p + V(-w, 0.6), p + V(0, -0.4), p + V(w, 0.2)], bant, 1.5, 0.85) }
        }
        let govde = parca(V(0, -2), [.sallan(derece: -5, hiz: 0.75)]) {
            hacim(.egri([V(0, -8), V(4.4, -6), V(6.6, 0), V(5, 6), V(3.6, 9), V(-3.6, 9), V(-5, 6), V(-6.6, 0), V(-4.4, -6)]), r)
            for y in [-4.6, -0.6, 3.4] {
                cizgi([V(-4.4, y + 1), V(0, y - 1), V(4.4, y + 1)], bant, 2, 0.85)
                Katman(.daire(V(-2.8, y + 1.6), 0.75), sari)
                Katman(.daire(V(0, y + 0.7), 0.75), sari)
                Katman(.daire(V(2.8, y + 1.6), 0.75), sari)
            }
        }
        let dilP = parca(V(0, 17), [.cirpY(oran: 0.9, hiz: 1.2), .sallan(derece: 14, hiz: 2.4)]) {
            Katman(cizgi: .egri([V(0, -2), V(0.4, 2), V(0, 4), V(-2, 7)], kapali: false), Renk(0x7A1238), 2.2)
            Katman(cizgi: .cokgen([V(0, 4), V(2, 7)], kapali: false), Renk(0x7A1238), 2.2)
            Katman(cizgi: .egri([V(0, -2), V(0.4, 2), V(0, 4), V(-2, 7)], kapali: false), dil, 1.2)
            Katman(cizgi: .cokgen([V(0, 4), V(2, 7)], kapali: false), dil, 1.2)
        }
        let kafa = parca(V(0, 7), [.sallan(derece: 8, hiz: 0.75, faz: 0.3)]) {
            hacim(.egri([V(0, -3.4), V(4.6, -2.4), V(7.8, 2), V(6.6, 6), V(4.6, 9.6), V(0, 11.6), V(-4.6, 9.6), V(-6.6, 6), V(-7.8, 2), V(-4.6, -2.4)]), r.acik(0.1))
            Katman(.egri([V(0, -2.4), V(1.8, 0), V(0, 5), V(-1.8, 0)], gerginlik: 0.7), bant.saydam(0.75))
            Katman(.elips(V(-1.3, 8), 0.5, 0.8), bant)
            Katman(.elips(V(1.3, 8), 0.5, 0.8), bant)
            cizgi([V(-6, 6.6), V(-3, 9.6), V(0, 10.2), V(3, 9.6), V(6, 6.6)], kenar(r), 0.9)
            [-4, 4].map { dis(V($0, 8.6), 1.3, 2) }
            iki { s in
                goz(V(s * 4.6, 2.4), 3, s, iris: Renk(0xF59A1B), deri: r, ak: Renk(0xFFE98A), kapak: 0.36, egim: 24, dikey: true)
            }
        }
        return [kuyruk] + bacak(V(-4, -6), 0, false) + bacak(V(-4, 3), 0.5, true) + [govde, dilP, kafa]
    }

    // MARK: Tatu — yuvarlak bantlı zırh; dönerken de top
    private static func tatu(_ r: Renk) -> [Parca] {
        let ten = Renk(0xF0B89A), bronz = Renk(0xE8A24A)
        let ayak = cift(V(-9, 8), [.kay(dx: 0.8, dy: 1.2, hiz: 2.6)]) { y in
            hacim(y(.egri([V(2, -3), V(-3, -1.6), V(-3.4, 3), V(0, 4.4), V(2.4, 2)])), ten.koyu(0.15), 1.2)
        }
        let kuyruk = parca(V(0, -11), [.sallan(derece: 18, hiz: 1.3)]) {
            hacim(.uzuv([V(0, 2), V(0.6, -2), V(-0.6, -5)], [4.4, 3, 1.2]), ten.koyu(0.12), 1.2)
        }
        let kabuk = parca(V(0, -1), [.nefes(oran: 0.025, hiz: 1.3)]) {
            hacim(.daire(.sifir, 13.6), r, 1.6)
            [-7.4, -3, 1.4, 5.8].flatMap { y -> [Katman] in let w = (12.4 * 12.4 - y * y).squareRoot()
                return [cizgi([V(-w, y - 1.2), V(0, y + 2), V(w, y - 1.2)], r.koyu(0.6), 1.5), cizgi([V(-w + 1, y + 0.2), V(0, y + 3.4), V(w - 5, y + 1)], r.acik(0.5), 0.8, 0.7)] }
            [V(-7, -4.8), V(0, -3.2), V(7, -4.8), V(-3.8, 0.8), V(3.8, 0.8)].flatMap { p in
                [Katman(.yildiz(p, 2.3, 1.5, 2, don: -90), bronz, cizgi: r.koyu(0.6), kalinlik: 0.7), Katman(.daire(p, 0.75), firuze.acik(0.3))] }
            Katman(cizgi: .egri([V(-12, -3), V(-9, -8.6), V(-3, -12)], kapali: false), Renk(0xFFE9CC, 0.8), 1.3)
        }
        let kulak = cift(V(-3.6, 5), [.sallan(derece: 12, hiz: 1.3)]) { y in
            hacim(y(.egri([V(2, 1), V(0.6, -4), V(-3, -6), V(-4.6, -2), V(-2, 2.4)])), ten, 1.2)
            Katman(y(.egri([V(0.4, 0), V(-0.4, -3), V(-2.4, -4), V(-3, -1.4), V(-1.4, 1)])), Renk(0xC45C62))
        }
        let kafa = parca(V(0, 7), [.sallan(derece: 6, hiz: 0.65), .kay(dx: 0, dy: 0.5, hiz: 1.3)]) {
            hacim(.egri([V(0, -4.4), V(4.6, -3.4), V(6.6, 0.6), V(4, 4.8), V(2, 8.4), V(0, 9.2), V(-2, 8.4), V(-4, 4.8), V(-6.6, 0.6), V(-4.6, -3.4)]), ten, 1.3)
            hacim(.egri([V(0, -5), V(5, -3.8), V(4, -0.6), V(0, 2.4), V(-4, -0.6), V(-5, -3.8)], gerginlik: 0.7), r.acik(0.12), 1.1)
            iki { s in
                goz(V(s * 3.7, 1), 3, s, iris: Renk(0x2C9FB5), deri: r, kapak: 0.34, egim: 10)
            }
            Katman(.elips(V(0, 7.6), 1.7, 1.3), Renk(0xB0454F))
            Katman(.daire(V(-0.5, 7.2), 0.4), .beyaz)
        }
        return [kuyruk] + ayak + [kabuk] + kulak + [kafa]
    }

    // MARK: Tüküren Kobra — açık başlık, ense gözleri
    private static func kobra(_ r: Renk) -> [Parca] {
        let altin = Renk(0xF7CF52), karin = Renk(0xE6F2B0)
        let govde = parca(V(0, -5), [.sallan(derece: 7, hiz: 0.8), .cirpX(oran: 0.25, hiz: 0.8)]) {
            hacim(.uzuv([V(0, 6), V(1, 1), V(-6, -3), V(-3, -7.6), V(5, -8), V(8, -13)], [9, 8, 7, 6, 4.4, 1.4]), r.koyu(0.06), isik: 0)
            for (p, a) in [(V(-3.4, -1.2), 60.0), (V(-5, -5.4), -30), (V(1, -8.2), -80)] { Katman(cizgi: Yol.egri([V(-2.4, 0.6), V(0, -0.2), V(2.4, 0.6)], kapali: false).tasi(p, don: a), altin, 1.4) }
        }
        let baslik = parca(V(0, -4), [.cirpX(oran: 0.13, hiz: 0.8), .sallan(derece: 4, hiz: 0.8, faz: 0.25)]) {
            hacim(.egri([V(0, -7), V(3.6, -6), V(7, -1), V(14, 3.4), V(17.4, 9.6), V(15, 15.6), V(8, 17.4), V(0, 16), V(-8, 17.4), V(-15, 15.6), V(-17.4, 9.6), V(-14, 3.4), V(-7, -1), V(-3.6, -6)]), r, 1.7)
            Katman(.egri([V(0, -4), V(2, -2.6), V(5, 2), V(11.4, 5.6), V(14.2, 10), V(12, 13.8), V(6, 14.6), V(-6, 14.6), V(-12, 13.8), V(-14.2, 10), V(-11.4, 5.6), V(-5, 2), V(-2, -2.6)]), .radyal(V(0, 7), 15, [(0, karin), (0.5, karin.karis(r, 0.4)), (1, golge(r, 0.8))]))
            for (y, w) in [(-1.4, 1.8), (1.2, 3.2), (3.8, 5)] { cizgi([V(-w, y), V(0, y + 1.1), V(w, y)], golge(r, 0.6), 1, 0.7) }
            iki { s in
                Katman(.egri([V(s * 11, 5.6), V(s * 14, 10), V(s * 11, 14), V(s * 8.4, 10)]), Renk(0x17333A), cizgi: altin, kalinlik: 1.2)
                Katman(.elips(V(s * 11, 10.2), 1.2, 1.9), Renk(0xFF6B3A))
            }
        }
        let dilP = parca(V(0, 19), [.cirpY(oran: 0.85, hiz: 1.5)]) {
            Katman(cizgi: .cokgen([V(0, -2), V(0, 1.4), V(-1.5, 3.4)], kapali: false), Renk(0xC8234F), 1.2)
            Katman(cizgi: .cokgen([V(0, 1.4), V(1.5, 3.4)], kapali: false), Renk(0xC8234F), 1.2)
        }
        let kafa = parca(V(0, 9), [.sallan(derece: 8, hiz: 0.8, faz: 0.25), .kay(dx: 0, dy: 0.7, hiz: 1.6)]) {
            hacim(.egri([V(0, -6.4), V(5, -5), V(7.6, 0), V(6.4, 5), V(3.6, 8), V(-3.6, 8), V(-6.4, 5), V(-7.6, 0), V(-5, -5)]), r.acik(0.12))
            Katman(.egri([V(0, -5.8), V(1.8, -3.4), V(0, -0.4), V(-1.8, -3.4)], gerginlik: 0.5), altin, cizgi: kenar(r), kalinlik: 0.6)
            Katman(.egri([V(-5, 4), V(0, 3), V(5, 4), V(3.6, 8.2), V(0, 9.4), V(-3.6, 8.2)], gerginlik: 0.9), agiz, cizgi: kenar(r), kalinlik: 1.1)
            Katman(.elips(V(0, 7.8), 2, 1), dil)
            [dis(V(-3, 3.8), 1.8, 4), dis(V(3, 3.8), 1.8, 4), Katman(.elips(V(-2.7, 8.6), 0.8, 1.1), Renk(0xC8FF3E), isima: (Renk(0xA6E22E), 1.5)), Katman(.elips(V(2.7, 8.6), 0.8, 1.1), Renk(0xC8FF3E), isima: (Renk(0xA6E22E), 1.5))]
            iki { s in
                goz(V(s * 4.2, 0), 2.9, s, iris: Renk(0xFF3D2E), deri: r, ak: Renk(0xFFE45C), kapak: 0.4, egim: 28, dikey: true)
            }
        }
        return [govde, baslik, dilP, kafa]
    }

    // MARK: Kum Deve Kuşu — upuzun bacak ve boyun, tüy yumağı
    private static func devekusu(_ r: Renk) -> [Parca] {
        let ten = Renk(0xF6A48E), tuy = Renk(0x96426E), beyaz = Renk(0xFFE9D2), gaga = Renk(0xFFB437)
        let bacak = [0.0, 0.5].enumerated().map { i, f -> Parca in
            let s = i == 0 ? -1.0 : 1.0
            return parca(V(s * 4, 7), [.cirpY(oran: 0.42, hiz: 2.4, faz: f), .sallan(derece: 14, hiz: 2.4, faz: f + 0.25)]) {
            hacim(.uzuv([V(0, -2), V(s * 1.6, 5), V(s * 0.4, 13)], [5, 3, 2.4]), ten, 1.2)
            hacim(.egri([V(-1.4, 12), V(1.4, 12), V(3.4, 15.4), V(1, 14.8), V(0, 16.4), V(-1, 14.8), V(-3.4, 15.4)], gerginlik: 0.5), ten.koyu(0.3), 1.1)
        }
        }
        let kuyruk = parca(V(0, -3), [.sallan(derece: 10, hiz: 2.4)]) {
            [-34.0, 34, 0].flatMap { a in hacim(Yol.egri([V(-2.4, 0), V(-3.4, -6), V(0, -9), V(3.4, -6), V(2.4, 0)]).tasi(.sifir, don: a), beyaz, 1.1, koyu: 0.25) }
        }
        let kanat = cift(V(-7, 0), [.sallan(derece: 17, hiz: 2.4)]) { y in
            hacim(y(.egri([V(3, -4), V(-3, -5), V(-8, -1), V(-6.6, 0.8), V(-8.4, 4), V(-5.4, 4), V(-5.4, 7.6), V(-1, 6), V(3, 5)], gerginlik: 0.6)), tuy)
            Katman(y(.egri([V(-5, 0), V(-8, -1), V(-6.6, 0.8), V(-8.4, 4), V(-5.4, 4), V(-5.4, 7.6), V(-3, 6.4), V(-3.6, 3)], gerginlik: 0.6)), beyaz)
        }
        let govde = parca(V(0, 2), [.kay(dx: 0, dy: 1, hiz: 4.8)]) {
            hacim(.egri((0..<20).map { i in let k = i % 2 == 0 ? 1.0 : 0.86; return V(cos(Double(i) * 18 * derece) * 9.8 * k, sin(Double(i) * 18 * derece) * 8.4 * k) }, gerginlik: 0.8), tuy.acik(0.08))
            hacim(.egri([V(-5, -4), V(0, -6), V(5, -4), V(4, 1), V(2, 1), V(0, 4), V(-2, 1), V(-4, 1)], gerginlik: 0.6), beyaz, 0.9, koyu: 0.2)
        }
        let boyun = parca(V(0, -1), [.sallan(derece: 7, hiz: 1.2)]) {
            hacim(.uzuv([V(0, 2), V(1.2, -4), V(0, -11)], [6, 4.4, 4]), r)
            cizgi([V(-1.4, -4), V(1, -3), V(3, -4)], firuze, 1.6)
            cizgi([V(-1.4, -4), V(1, -3), V(3, -4)], firuze.acik(0.5), 0.6)
            Katman(.egri([V(-2, -18.6), V(-4.6, -22), V(-1, -20.4), V(0, -23), V(1.2, -20.4), V(4.4, -21.6), V(2, -18.6)], gerginlik: 0.4), tuy, cizgi: kenar(tuy), kalinlik: 0.8)
            hacim(.egri([V(0, -21), V(5, -19.6), V(7.6, -15.4), V(5, -11), V(0, -9), V(-5, -11), V(-7.6, -15.4), V(-5, -19.6)]), r.acik(0.12), 1.3, koyu: 0.2)
            iki { s in
                goz(V(s * 3.9, -15.8 - s * 0.3), 3.3 + s * 0.4, s, iris: Renk(0x7A3FB0), deri: r, kapak: 0.16, egim: 16, bebek: 0.24, kas: 1.1)
            }
            hacim(.egri([V(-3.2, -13.4), V(0, -14.6), V(3.2, -13.4), V(3, -10.4), V(0, -6.4), V(-3, -10.4)], gerginlik: 0.8), gaga, 1.2)
            cizgi([V(-2.8, -11), V(0, -9.8), V(2.8, -11)], kenar(gaga), 0.8)
        }
        return bacak + [kuyruk] + kanat + [govde, boyun]
    }

    // MARK: Alaca Yarasa — zar kanat, dev kulak
    private static func yarasa(_ r: Renk) -> [Parca] {
        let zar = Renk(0xC25BA8)
        let kanat = cift(V(-3, 0), [.sallan(derece: 22, hiz: 3), .cirpX(oran: 0.22, hiz: 3, faz: 0.25)]) { y in
            hacim(y(.egri([V(2, -2), V(-3, -4), V(-6, -8), V(-11, -4), V(-11.6, 3.6), V(-8.6, 1.4), V(-6.6, 5), V(-4, 2.6), V(-1, 6), V(2, 3)], gerginlik: 0.45)), zar, 1.3)
            [V(-11.2, 2.6), V(-6.6, 4.4)].map { Katman(cizgi: y(.cokgen([V(-6, -7.4), $0], kapali: false)), r.koyu(0.45), 1.1) }
            Katman(cizgi: y(.egri([V(1, -2), V(-3, -3.8), V(-6, -7.6), V(-10.8, -4)], kapali: false)), r.acik(0.1), 1.5)
        }
        let kafa = parca(V(0, 1), [.kay(dx: 0, dy: 1.1, hiz: 3)]) {
            iki { s in
                hacim(.egri([V(s * 0.6, -4), V(s * 3.2, -10.4), V(s * 6, -7), V(s * 5.6, -1)], gerginlik: 0.6), r, 1.2)
                [Katman(.egri([V(s * 2, -4.4), V(s * 3.5, -8.2), V(s * 4.8, -6), V(s * 4.4, -2.6)], gerginlik: 0.6), zar.acik(0.25))]
            }
            hacim(.egri([V(0, -5.4), V(4.4, -4.4), V(6.6, 0), V(5, 4.8), V(0, 7.4), V(-5, 4.8), V(-6.6, 0), V(-4.4, -4.4)]), r)
            iki { s in
                goz(V(s * 3, -0.4), 2.9, s, iris: Renk(0xFFB300), deri: r, ak: Renk(0xFFF3A8), kapak: 0.22, egim: 22, bebek: 0.4)
            }
            Katman(.egri([V(-3, 3.4), V(0, 3), V(3, 3.4), V(0, 6)], gerginlik: 0.8), agiz)
            dis(V(-1.6, 3.4), 1.4, 2.6)
            dis(V(1.6, 3.4), 1.4, 2.6)
            Katman(.elips(V(0, 2.2), 1, 0.7), kenar(r))
        }
        return kanat + [kafa]
    }

    // MARK: Kum Vatozu — dalgalanan yüzgeç, iğneli kuyruk
    private static func vatoz(_ r: Renk) -> [Parca] {
        let krem = Renk(0xFFEBC2), leke = Renk(0xA04A2C)
        let kuyruk = parca(V(0, -9), [.sallan(derece: 17, hiz: 0.8)]) {
            hacim(.uzuv([V(0, 3), V(-1.4, -2), V(1.6, -6), V(0, -11)], [5, 3.6, 2.8, 1.4]), r, 1.2, isik: 0)
            Katman(.cokgen([V(0.6, -3.4), V(4, -8), V(2.2, -3)]), krem, cizgi: kenar(r), kalinlik: 0.9)
        }
        let yuzgec = cift(V(-3, 0), [.sallan(derece: 8, hiz: 1.1), .cirpX(oran: 0.16, hiz: 1.1, faz: 0.3)]) { y in
            hacim(y(.egri([V(4, -13), V(0, -12.4), V(-6, -8), V(-13, -3), V(-19.4, 3), V(-14.6, 4), V(-12.4, 8), V(-7.8, 7.6), V(-5, 12), V(4, 12)], gerginlik: 0.8)), r, 1.5)
            Katman(y(.egri([V(-19, 3), V(-15, 1.6), V(-11.6, 5.2), V(-7, 5), V(-3.4, 9.6), V(-5, 12), V(-7.8, 7.6), V(-12.4, 8), V(-14.6, 4)], gerginlik: 0.8)), krem.saydam(0.9))
            for (p, c) in [(V(-10.4, -1), 2.2), (V(-5.6, -5.2), 1.7), (V(-14.2, 1), 1.2)] {
                Katman(y(.daire(p, c)), leke)
                Katman(y(.daire(p, c * 0.58)), firuze.acik(0.15))
            }
        }
        let govde = parca(V(0, 1), [.nefes(oran: 0.03, hiz: 1.1), .kay(dx: 0, dy: 0.8, hiz: 1.1)]) {
            Katman(.egri([V(0, -13.4), V(3.6, -9), V(6.4, -2), V(9.8, 4), V(9, 9), V(5, 13), V(0, 14.4), V(-5, 13), V(-9, 9), V(-9.8, 4), V(-6.4, -2), V(-3.6, -9)]), .dogrusal(V(-5, -12), V(6, 14), [(0, r.acik(0.4)), (0.5, r.acik(0.12)), (1, golge(r, 0.8))]), cizgi: golge(r, 0.6), kalinlik: 0.9)
            Katman(cizgi: .egri([V(-9.4, 7.6), V(-5, 13), V(0, 14.4), V(5, 13), V(9.4, 7.6)], kapali: false), kenar(r), 1.5)
            for (y, w) in [(-8.6, 1.5), (-4.4, 2), (0, 1.5)] {
                Katman(.egri([V(0, y - 2.2), V(w, y), V(0, y + 2.2), V(-w, y)], gerginlik: 0.5), leke)
                Katman(.egri([V(0, y - 1), V(w * 0.5, y), V(0, y + 1), V(-w * 0.5, y)], gerginlik: 0.5), firuze.acik(0.15))
            }
            iki { s in
                goz(V(s * 5.2, 3.8), 3.4, s, iris: Renk(0x1FA79C), deri: r, kapak: 0.36, egim: 22)
            }
            Katman(.egri([V(-6, 8.2), V(0, 9.4), V(6, 8.2), V(3.6, 12), V(0, 12.8), V(-3.6, 12)], gerginlik: 0.8), agiz, cizgi: kenar(r), kalinlik: 1)
            for (x, y) in [(-3.8, 8.6), (-1.3, 9.1), (1.3, 9.1), (3.8, 8.6)] { dis(V(x, y), 2, 2.1) }
        }
        return [kuyruk] + yuzgec + [govde]
    }
}
