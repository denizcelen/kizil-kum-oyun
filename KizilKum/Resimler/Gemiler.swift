import Foundation

// 9 gemi. ~48×54 nokta, burnu YUKARI (−y). Eski çöl uygarlığı + uçan makine.

/// Kabartma dolgu: koyu dış çizgi, sol üstten ışık kenarı, üç ton gövde
private func kab(_ y: Yol, _ r: Renk, kenar: Double = 1.3, parlak: Double = 0.55) -> [Katman] {
    let (a, b) = y.sinir, m = (a + b) * 0.5, w = max(b.x - a.x, 1), h = max(b.y - a.y, 1)
    let sx = max(0.6, 1 - 1.5 / w), sy = max(0.6, 1 - 1.5 / h), sx2 = max(0.5, 1 - 2.6 / w), sy2 = max(0.5, 1 - 2.6 / h)
    func ic(_ x: Double, _ z: Double, _ k: V) -> Yol { y.tasi(V(m.x * (1 - x) + k.x, m.y * (1 - z) + k.y), olcek: V(x, z)) }
    let ana: [(Double, Renk)] = [(0, r.acik(0.28)), (0.45, r), (1, r.koyu(0.42))]
    let isi: [(Double, Renk)] = [(0, r.acik(parlak + 0.25)), (0.5, r.acik(parlak * 0.6)), (0.85, r.koyu(0.2))]
    return [Katman(y, .duz(r.koyu(0.5)), cizgi: r.koyu(0.78), kalinlik: kenar),
            Katman(ic(sx, sy, .sifir), .dogrusal(a, b, isi)),
            Katman(ic(sx2, sy2, V(0.45, 0.55)), .dogrusal(a, b, ana))]
}
/// Sağ yarısı verilen (üstten alta) simetrik biçim
private func sim(_ sag: [V], _ g: Double = 1) -> Yol {
    var l = sag; for p in sag.reversed() where p.x > 0.01 { l.append(V(-p.x, p.y)) }
    return Yol.egri(l, gerginlik: g)
}
private func cift(_ y: Yol, _ r: Renk, cizgi: Renk? = nil, _ k: Double = 0) -> [Katman] { [Katman(y, r, cizgi: cizgi, kalinlik: k), Katman(y.ayna, r, cizgi: cizgi, kalinlik: k)] }
/// İtki alevi: menteşe üstte, aşağı uzar
private func itki(_ x: Double, _ y: Double, _ en: Double, _ boy: Double, _ r: Renk, faz: Double = 0) -> Parca {
    func damla(_ w: Double, _ h: Double) -> Yol { sim([V(0, -1.5), V(w * 0.42, 0), V(w * 0.5, h * 0.28), V(w * 0.2, h * 0.68), V(0, h)], 0.9) }
    return Parca(V(x, y), hareket: [.cirpY(oran: 0.32, hiz: 7, faz: faz), .yanip(alt: 0.8, hiz: 11, faz: faz)], isik: true, [
        Katman(damla(en, boy), .dogrusal(V(0, 0), V(0, boy), [(0, r), (0.55, r.saydam(0.8)), (1, r.saydam(0))]), isima: (r.saydam(0.7), 3)),
        Katman(damla(en * 0.55, boy * 0.62), .dogrusal(V(0, 0), V(0, boy * 0.62), [(0, Renk(0xFFFFFF)), (0.5, Renk(0xFFF1B0)), (1, Renk(0xFFE070, 0))]))])
}
private func motor(_ x: Double, _ y: Double, _ en: Double, _ r: Renk) -> [Katman] {
    kab(Yol.kutu(V(x, y), en, 4.6, kose: 1.3), r, kenar: 1.1) + [Katman(Yol.elips(V(x, y + 1.9), en * 0.32, 0.8), Renk(0xFFE9A0))]
}
/// Parlayan cam/mücevher
private func cam(_ m: V, _ rx: Double, _ ry: Double, _ r: Renk, cerceve: Renk = Renk(0xF3C25B)) -> [Katman] {
    [Katman(Yol.elips(m, rx + 1.5, ry + 1.5), .dogrusal(m + V(-rx, -ry), m + V(rx, ry), [(0, cerceve.acik(0.5)), (0.5, cerceve), (1, cerceve.koyu(0.5))]), cizgi: cerceve.koyu(0.75), kalinlik: 0.9),
     Katman(Yol.elips(m, rx, ry), .radyal(m + V(-rx * 0.1, ry * 0.45), max(rx, ry) * 1.25, [(0, r.acik(0.75)), (0.45, r), (1, r.koyu(0.6))]), isima: (r.saydam(0.8), 3)),
     Katman(Yol.elips(m + V(-rx * 0.3, -ry * 0.45), rx * 0.36, ry * 0.22, don: -25), Renk(0xFFFFFF, 0.92))]
}
private func parilti(_ m: V, _ r: Double, _ k: Renk, hiz: Double = 0.8) -> Parca {
    Parca(m, hareket: [.yanip(alt: 0.15, hiz: hiz)], isik: true, [Katman(Yol.daire(.sifir, r), .radyal(.sifir, r, [(0, k.saydam(0.75)), (0.4, k.saydam(0.3)), (1, k.saydam(0))]))])
}
/// Kök noktasından açı yönünde giden tüy
private func tuy(_ kok: V, _ aci: Double, _ boy: Double, _ en: Double) -> Yol {
    Yol.egri([V(0, 0), V(boy * 0.3, -en * 0.5), V(boy * 0.78, -en * 0.5), V(boy, en * 0.12), V(boy * 0.75, en * 0.5), V(boy * 0.25, en * 0.4)], gerginlik: 0.8).tasi(kok, don: aci)
}
private func hat(_ n: [V], _ r: Renk, _ k: Double, isima: (Renk, Double)? = nil) -> Katman { Katman(cizgi: Yol.egri(n, kapali: false), r, k, isima: isima) }

/// Parçayı (menteşesiyle birlikte) büyütür/küçültür
private func olcekle(_ p: Parca, _ s: Double) -> Parca {
    if s == 1 { return p }
    var p = p; p.konum *= s
    p.katmanlar = p.katmanlar.map { k in var k = k; k.yol = k.yol.tasi(.sifir, olcek: V(s, s)); k.kalinlik *= max(s, 0.94); if let i = k.isima { k.isima = (i.0, i.1 * s) }
        switch k.dolgu { case .dogrusal(let a, let b, let d): k.dolgu = .dogrusal(a * s, b * s, d); case .radyal(let m, let r, let d): k.dolgu = .radyal(m * s, r * s, d); default: break }
        return k }
    return p
}

private let altin = Renk(0xF6BE4A), firuzeR = Renk(0x25C9C4), fildisi = Renk(0xFFEFCB), kizil = Renk(0xC8402A), lacivert = Renk(0x2B57B8)

enum GemiResim {
    static func al(_ g: Gemi) -> Resim { var r = gemiCiz(g); r.gorsel = "g_" + g.rawValue; return r }
    private static func gemiCiz(_ g: Gemi) -> Resim {
        let p: [Parca]
        switch g {
        case .sahin: p = sahin(g.renk)
        case .engerek: p = engerek(g.renk)
        case .tosbaga: p = tosbaga(g.renk)
        case .ceylan: p = ceylan(g.renk)
        case .firuze: p = firuze(g.renk)
        case .kor: p = kor(g.renk)
        case .hayalet: p = hayalet(g.renk)
        case .vaha: p = vaha(g.renk)
        case .gunes: p = gunes(g.renk)
        }
        return Resim(g.ad, p.map { olcekle($0, g == .sahin ? 0.88 : g == .kor ? 0.94 : g == .firuze || g == .vaha ? 0.95 : g == .gunes ? 0.94 : 1) })
    }

    // MARK: Kum Şahini — şahin kanatları, kancalı gaga
    private static func sahin(_ r: Renk) -> [Parca] {
        let koyu = Renk(0xC4582A)
        var kan: [Katman] = []
        for (a, b, k) in [(76.0, 12.0, V(2.5, 3)), (60, 15.5, V(4.5, 1)), (45, 19.5, V(6, -2)), (31, 23, V(7, -5))] { kan += kab(tuy(k, a, b, 6.2), koyu, kenar: 1.1) }
        kan += kab(Yol.egri([V(-3, -7), V(5, -10.5), V(13, -7.5), V(20, 1), V(13, 1.6), V(9, 6), V(4, 7), V(-3, 9)], gerginlik: 0.8), r)
        kan += [hat([V(1, 4.5), V(6, 3), V(10, -0.5), V(12.5, -3)], koyu.koyu(0.25), 2.6), hat([V(1, 4.5), V(6, 3), V(10, -0.5), V(12.5, -3)], firuzeR, 1.5)]
        let kanat = Parca(V(4, -1), hareket: [.sallan(derece: 4, hiz: 0.9)], kan)
        var ky: [Katman] = []
        for a in [62.0, 118, 90] { ky += kab(tuy(V(0, 0), a, a == 90 ? 11.5 : 10.5, 5), a == 90 ? r : koyu, kenar: 1.1) }
        var gv = kab(sim([V(0, -21), V(3.6, -19.5), V(5.3, -15), V(4.6, -10), V(6.4, -3), V(6, 6), V(3.5, 13), V(0, 14.5)]), r)
        gv += [Katman(sim([V(0, -6), V(2.6, -7), V(4, -1), V(3, 9), V(0, 12)]), .dogrusal(V(-3, -8), V(3, 12), [(0, fildisi), (1, Renk(0xD9A565))]))]
        gv += kab(sim([V(0, -27.5), V(1.7, -24.5), V(3, -20.5), V(1.6, -18.6), V(0, -18)], 0.8), Renk(0x55483F), kenar: 1.1)
        gv += cift(Yol.egri([V(1.6, -17.6), V(5.2, -16.4), V(4.9, -13), V(2.6, -12.8)]), Renk(0x3A1A16))
        gv += cift(Yol.elips(V(3.5, -14.6), 1.35, 1.6), Renk(0xFFE35A)) + cift(Yol.daire(V(3.2, -14.9), 0.65), Renk(0x1A0808)) + cift(Yol.uzuv([V(0.9, -14.2), V(3, -15.9), V(6, -17.4)], [1, 2.1, 0.9]), Renk(0x4A1E16))
        gv += cam(V(0, -4), 2.5, 4.2, firuzeR, cerceve: altin)
        return [itki(-5, 13, 5, 16, Renk(0xFF7A22)), itki(5, 13, 5, 16, Renk(0xFF7A22), faz: 0.4), Parca(V(0, 11), hareket: [.sallan(derece: 5, hiz: 0.7)], ky), kanat, kanat.ayna, Parca(gv), parilti(V(0, -4), 7, firuzeR)]
    }

    // MARK: Engerek — üçgen yılan başı, kıvrılan kuyruk
    private static func engerek(_ r: Renk) -> [Parca] {
        let zehir = Renk(0xE8F04A), ky = r.koyu(0.18)
        var kuyruk = kab(Yol.uzuv([V(0, -4), V(1.5, 4), V(-2.5, 10), V(2, 16), V(0, 23)], [9, 8.5, 7, 4.6, 1.2]), ky)
        for (a, b, w) in [(V(1.2, 2), 0.0, 3.0), (V(-1.4, 7.4), 0, 2.7), (V(-1.2, 12), 0, 2.2), (V(1.2, 16), 0, 1.6)] { kuyruk.append(Katman(Yol.cokgen([V(0, -2), V(w, 0), V(0, 2), V(-w, 0)]).tasi(a, don: b), Renk(0x3B5A1C))) }
        let yel = Yol.egri([V(-3, -8), V(8, -8.5), V(17, 0), V(20, 12), V(14, 8.5), V(12, 14), V(8, 9.5), V(5, 14), V(-3, 8)], gerginlik: 0.6)
        var ka = kab(yel, Renk(0x4E7F2C))
        ka += [Katman(Yol.egri([V(-1, -5.5), V(7, -6), V(13.5, 0), V(15.5, 5.5), V(9, 5.5), V(5, 8.5), V(-1, 5)], gerginlik: 0.7), .dogrusal(V(0, -6), V(14, 8), [(0, zehir), (1, r)]))]
        ka += [hat([V(0, -3), V(9, -2), V(17.5, 9)], Renk(0x3B5A1C), 1.3), hat([V(0, 0), V(7, 3), V(11.5, 11.5)], Renk(0x3B5A1C), 1.3), hat([V(0, 3), V(3, 6), V(5, 11.5)], Renk(0x3B5A1C), 1.2)]
        let kanat = Parca(V(4, 2), hareket: [.cirpX(oran: 0.13, hiz: 1.1)], ka)
        var bas = cift(Yol.egri([V(1.6, -21), V(4.8, -21), V(3.4, -28)], gerginlik: 0.5), Renk(0xFFFBE8), cizgi: Renk(0x33401A), 0.9)
        bas += kab(sim([V(0, -24.5), V(4, -23.5), V(6.5, -18), V(11, -9), V(10.5, -2), V(5.5, 3), V(0, 5)]), r)
        bas += [Katman(sim([V(0, -20), V(2.4, -15), V(1.8, -9), V(4.6, -3), V(0, 2.5)], 0.6), .dogrusal(V(0, -20), V(0, 3), [(0, zehir), (1, r.koyu(0.35))]))]
        bas += cift(Yol.egri([V(3.6, -14.5), V(8.2, -10.8), V(9.2, -6.6), V(5.6, -7.6)], gerginlik: 0.8), Renk(0xFFD23A), cizgi: Renk(0x2A3510), 1.1)
        bas += cift(Yol.elips(V(6.7, -9.6), 0.85, 2.5, don: -32), Renk(0x7A1010)) + cift(Yol.daire(V(5.4, -10.9), 0.55), Renk(0xFFFFFF))
        bas += cift(Yol.uzuv([V(2.6, -16.6), V(6.5, -14.2), V(10, -8.6)], [1.6, 2.4, 1]), r.acik(0.35), cizgi: r.koyu(0.7), 0.7) + cift(Yol.elips(V(1.7, -21.6), 0.55, 0.95, don: 20), Renk(0x2A3510))
        bas += cam(V(0, -4.5), 1.9, 2.9, Renk(0xB45CFF), cerceve: altin)
        let dil = Parca(V(0, -23), hareket: [.cirpY(oran: 0.8, hiz: 1.3)], [Katman(cizgi: { var y = Yol(); y.git(0, 1); y.cizgi(0, -3.5); y.cizgi(-1.7, -6); y.git(0, -3.5); y.cizgi(1.7, -6); return y }(), Renk(0xE0315A), 1.1)])
        return [itki(-6, 8, 4.6, 14, Renk(0x7FE021)), itki(6, 8, 4.6, 14, Renk(0x7FE021), faz: 0.5), Parca(V(0, 4), hareket: [.sallan(derece: 13, hiz: 0.8)], kuyruk), kanat, kanat.ayna, dil, Parca(bas), parilti(V(0, -4.5), 6, Renk(0xB45CFF))]
    }

    // MARK: Tosbağa — ağır taş kabuk, dört yüzgeç
    private static func tosbaga(_ r: Renk) -> [Parca] {
        let deri = Renk(0x7FA65A), tas = r
        let on = Parca(V(11, -9), hareket: [.sallan(derece: 11, hiz: 0.6)], kab(Yol.egri([V(-3, -4), V(6, -9), V(12, -8), V(13, -3), V(8, 3), V(-2, 6)]), deri) + [hat([V(1, -1), V(6, -4), V(10, -5)], deri.koyu(0.4), 1.2), Katman(Yol.daire(V(5, 0.4), 0.9), deri.koyu(0.35)), Katman(Yol.daire(V(9, -2.4), 0.8), deri.koyu(0.35))])
        let ark = Parca(V(11, 11), hareket: [.sallan(derece: 10, hiz: 0.6, faz: 0.5)], kab(Yol.egri([V(-4, -3), V(4, -2), V(9, 4), V(8, 9), V(3, 7), V(-4, 3)]), deri))
        var bas = kab(sim([V(0, -27), V(4.6, -25.5), V(6.4, -20.5), V(5, -14), V(0, -12)]), deri)
        bas += cift(Yol.egri([V(1.3, -22), V(5.4, -22.4), V(5.6, -18.8), V(1.8, -18.2)]), Renk(0xFFF6D8), cizgi: deri.koyu(0.75), 0.9) + cift(Yol.daire(V(3.5, -20.5), 1.15), Renk(0x2A1810))
        bas += cift(Yol.uzuv([V(0.7, -21.4), V(3.6, -23), V(6, -22.6)], [1.4, 2, 1]), deri.koyu(0.45)) + cift(Yol.daire(V(1, -25), 0.4), deri.koyu(0.7))
        let m = V(0, 1)
        var kb = kab(Yol.elips(m, 17.6, 18.4), Renk(0x8A5A33), kenar: 1.6)
        for i in 0..<12 { let a = (Double(i) + 0.5) * 30 * derece; kb.append(Katman(cizgi: Yol.cokgen([m + V(cos(a) * 14, sin(a) * 14.6), m + V(cos(a) * 17, sin(a) * 17.8)], kapali: false), Renk(0x4A2A1C), 1.2)) }
        kb.append(Katman(Yol.elips(m, 14.2, 15), Renk(0x3C2A22)))
        for i in 0..<6 {
            let a = Double(i) * 60 + 30
            func n(_ u: Double, _ d: Double) -> V { let q = V.aci((a + d) * derece, u); return V(q.x, q.y * 1.06) + m }
            let ton = tas.karis(Renk(0xD9A860), 0.55).karis(i == 3 || i == 4 || i == 2 ? fildisi : Renk(0x7A4A34), i == 3 ? 0.4 : 0.25)
            kb += kab(Yol.cokgen([n(6.9, -26), n(13, -26), n(14, 0), n(13, 26), n(6.9, 26)]), ton, kenar: 0.9)
        }
        kb += kab(Yol.cokgen((0..<6).map { m + V.aci(Double($0) * 60 * derece, 6.3) }), altin, kenar: 1)
        kb += cam(m, 3.2, 3.2, firuzeR, cerceve: altin)
        let mt = motor(-6.5, 18.5, 6.4, Renk(0x9A5C34)) + motor(6.5, 18.5, 6.4, Renk(0x9A5C34))
        return [itki(-6.5, 20.5, 6, 10, Renk(0xFF8A2A)), itki(6.5, 20.5, 6, 10, Renk(0xFF8A2A), faz: 0.5), ark, ark.ayna, on, on.ayna, Parca(bas, hareket: [.kay(dx: 0, dy: 0.7, hiz: 0.6)]), Parca(mt + kb), parilti(m, 8, firuzeR)]
    }

    // MARK: Ceylan — lir boynuz, ince uzun
    private static func ceylan(_ r: Renk) -> [Parca] {
        let kahve = Renk(0xB5652E), koyuK = Renk(0x4B2718)
        let bh: [V] = [V(3, -13), V(8.6, -16), V(10.8, -21), V(7.4, -28)]
        var by = kab(Yol.uzuv(bh, [3.4, 3.4, 2.8, 0.8]), Renk(0x6B4030), kenar: 1.1)
        for (q, a) in [(V(7.2, -15), -30.0), (V(9.4, -17.2), -58), (V(10.5, -20), -82), (V(9.9, -23), -108)] { by.append(Katman(cizgi: Yol.cokgen([V(0, -1.5), V(0, 1.5)], kapali: false).tasi(q, don: a), altin, 1)) }
        let boynuz = Parca(by)
        let kulak = Parca(V(3.5, -9.5), hareket: [.sallan(derece: 9, hiz: 1.4)], kab(Yol.egri([V(0, -2), V(5, -3.6), V(11, -1.4), V(6, 2.4), V(0, 2.2)]), kahve) + [Katman(Yol.egri([V(2, -0.8), V(5, -2), V(8.4, -0.8), V(5, 0.8)]), Renk(0xFFB59C))])
        var ka = kab(Yol.egri([V(-3, -9), V(5, -3), V(14, 9), V(19.5, 22), V(11, 15), V(5, 12), V(-3, 9)], gerginlik: 0.7), r)
        ka += [Katman(Yol.egri([V(5.5, 1), V(13, 10.5), V(17.2, 19), V(10.5, 13), V(5, 7)], gerginlik: 0.6), .dogrusal(V(5, 1), V(17, 19), [(0, kahve.acik(0.1)), (1, kahve.koyu(0.45))])), hat([V(3, -1), V(10.5, 8.5), V(15.5, 16.5)], firuzeR, 1.3)]
        let kanat = Parca(V(3.5, 2), hareket: [.sallan(derece: 3.5, hiz: 1.3)], ka)
        var g = kab(sim([V(0, -22.5), V(2.6, -21.2), V(3.7, -17.5), V(6.2, -12.5), V(4, -6.4), V(5.8, 2), V(5, 11), V(2.6, 17), V(0, 18.5)]), r)
        g += cift(Yol.uzuv([V(4, -1), V(4.6, 4), V(2.8, 13)], [0.8, 2.2, 0.8]), koyuK)
        g += [Katman(sim([V(0, -17), V(1.3, -14), V(1.8, -8), V(0, -5.5)]), Renk(0xFFFDF2)), Katman(sim([V(0, -22), V(1.7, -21), V(1.5, -19.4), V(0, -18.6)]), koyuK)]
        g += cift(Yol.elips(V(3.7, -12.4), 1.5, 2.2, don: -22), koyuK) + cift(Yol.daire(V(3.3, -13.2), 0.75), Renk(0xFFFFFF))
        g += cam(V(0, 2.5), 2.2, 4.6, Renk(0x4FC3FF), cerceve: altin)
        return [itki(0, 17, 5.4, 15, Renk(0xFF9D2E)), itki(-5.8, 14, 3, 9, Renk(0xFFC04A), faz: 0.3), itki(5.8, 14, 3, 9, Renk(0xFFC04A), faz: 0.7), kanat, kanat.ayna, kulak, kulak.ayna, boynuz, boynuz.ayna, Parca(g), parilti(V(0, 2.5), 7, Renk(0x4FC3FF))]
    }

    // MARK: Firuze — yontulmuş mücevher, havada duran kristal kanatlar
    private static func firuze(_ r: Renk) -> [Parca] {
        func kristal(_ m: V, _ boy: Double, _ en: Double, _ a: Double) -> [Katman] {
            let u = V(0, -boy * 0.62), d = V(0, boy * 0.38), l = V(-en / 2, 0), s = V(en / 2, 0), o = V(-en * 0.06, -boy * 0.03)
            func y(_ n: [V]) -> Yol { Yol.cokgen(n).tasi(m, don: a) }
            return [Katman(y([u, s, d, l]), r.koyu(0.4), cizgi: r.koyu(0.8), kalinlik: 1.5), Katman(y([u, o, l]), r.acik(0.62)), Katman(y([u, s, o]), r), Katman(y([l, o, d]), r.koyu(0.12)), Katman(y([o, s, d]), r.koyu(0.5))]
        }
        func pr(_ m: V, _ boy: Double, _ en: Double, _ a: Double, _ f: Double) -> Parca { Parca(m, hareket: [.kay(dx: 1.1, dy: 0.5, hiz: 0.6, faz: f), .sallan(derece: 3, hiz: 0.5, faz: f)], kristal(.sifir, boy, en, a)) }
        let k1 = pr(V(15.5, -1), 25, 9, 24, 0), k2 = pr(V(16.5, 12), 17, 7, 58, 0.25), k3 = pr(V(9, 16), 13, 6, 160, 0.5)
        // altın pençeler
        var yuva = kab(Yol.egri([V(3, -6), V(11, -7), V(13.5, -1), V(12.5, 5), V(13, 11), V(6, 13), V(3, 9)], gerginlik: 0.7), altin)
        yuva += [Katman(Yol.daire(V(10, 0.5), 1.4), kizil, cizgi: altin.koyu(0.7), kalinlik: 0.7)]
        let a = V(0, -26.5), b = V(5, -18), c = V(9, -7), d = V(7.6, 6), e = V(0, 16)
        func x(_ p: V) -> V { V(-p.x, p.y) }
        let i1 = V(3.2, -13), i2 = V(4.4, -4), i3 = V(3.4, 4)
        var g: [Katman] = [Katman(Yol.cokgen([a, b, c, d, e, x(d), x(c), x(b)]), r, cizgi: r.koyu(0.82), kalinlik: 1.7)]
        func f(_ n: [V], _ k: Renk) { g.append(Katman(Yol.cokgen(n), k, cizgi: k, kalinlik: 0.25)) }
        f([a, x(b), x(i1)], r.acik(0.85)); f([a, x(i1), i1], r.acik(0.6)); f([a, i1, b], r.acik(0.15))
        f([x(b), x(c), x(i2), x(i1)], r.acik(0.5)); f([b, c, i2, i1], r.koyu(0.18))
        f([x(c), x(d), x(i3), x(i2)], r.acik(0.12)); f([c, d, i3, i2], r.koyu(0.45))
        f([x(d), e, x(i3)], r.koyu(0.3)); f([d, e, i3], r.koyu(0.62)); f([x(i3), i3, e], r.koyu(0.4))
        g.append(Katman(Yol.cokgen([x(i1), i1, i2, i3, x(i3), x(i2)]), .dogrusal(V(-4, -13), V(4, 4), [(0, Renk(0xE9FFFB)), (0.4, r.acik(0.35)), (1, r.koyu(0.2))])))
        g.append(Katman(Yol.yildiz(V(-1.4, -9), 3, 0.7, 4), Renk(0xFFFFFF)))
        g += kab(sim([V(0, 5.5), V(4.6, 3.6), V(9.6, 1.5), V(9, 6), V(5.4, 11), V(0, 13.6)], 0.6), altin, kenar: 1.1) + cam(V(0, 8.8), 1.8, 1.8, Renk(0xFFF27A), cerceve: altin)
        let ark = Parca(hareket: [.yanip(alt: 0, hiz: 3.1)], isik: true, [Katman(cizgi: Yol.cokgen([V(8, -10), V(11, -12), V(11, -8.5), V(16, -11)], kapali: false), Renk(0xDFFFFF), 1.1, isima: (r, 3)), Katman(cizgi: Yol.cokgen([V(-8, -4), V(-11, -7), V(-12, -3), V(-16.5, -6)], kapali: false), Renk(0xDFFFFF), 1.1, isima: (r, 3))])
        return [itki(0, 15, 7, 13, Renk(0x22C8FF)), k3, k3.ayna, k2, k2.ayna, k1, k1.ayna, Parca(yuva), Parca(yuva).ayna, Parca(g), ark, parilti(V(0, -9), 6, Renk(0x7FFFF2))]
    }

    // MARK: Kor — demir ocak, çatlaklarından lav sızar
    private static func kor(_ r: Renk) -> [Parca] {
        let demir = Renk(0x5E3A3C), lav = Renk(0xFFB02E), sicak = Renk(0xFF5A1E)
        var ka: [Katman] = [Katman(Yol.cokgen([V(-2, -7), V(7, -11), V(16, -6), V(20.5, 7), V(14.5, 6), V(14, 14), V(8, 10), V(4, 15), V(-2, 11)]), sicak, cizgi: Renk(0x5A1210), kalinlik: 1.6, isima: (sicak.saydam(0.6), 3))]
        ka += kab(Yol.cokgen([V(-2, -6.5), V(7, -10), V(14.4, -5.4), V(16.6, 2.4), V(11.4, 2.6), V(10.6, 8), V(6, 6), V(3, 10), V(-2, 8)]), demir, kenar: 0.8)
        let ct = Yol.cokgen([V(1, -3), V(5, -5.5), V(7, -2), V(11.5, -4), V(13.5, 0)], kapali: false), ct2 = Yol.cokgen([V(7, -2), V(6.4, 2), V(3, 4)], kapali: false)
        ka += [Katman(cizgi: ct, sicak, 2), Katman(cizgi: ct2, sicak, 2), Katman(cizgi: ct, Renk(0xFFE27A), 0.9), Katman(cizgi: ct2, Renk(0xFFE27A), 0.9)]
        let kanat = Parca(V(5, 1), hareket: [.sallan(derece: 3, hiz: 0.8)], ka)
        let baca = kab(Yol.kutu(V(6.4, 13), 5.6, 9, kose: 1), demir.koyu(0.2)) + [Katman(Yol.kutu(V(6.4, 16.6), 6.6, 2.4, kose: 0.9), .dogrusal(V(3, 15), V(10, 18), [(0, Renk(0xE8A05A)), (1, Renk(0x7A3A1E))]), cizgi: Renk(0x3A1512), kalinlik: 0.9)]
        var g = kab(Yol.egri([V(2.2, -17), V(6.8, -18), V(7.6, -27), V(10, -18), V(8, -11)], gerginlik: 0.5), Renk(0xE0A25C), kenar: 1.1)
        g += g.map { var k = $0; k.yol = k.yol.ayna; return k }
        g += kab(sim([V(0, -23), V(4.4, -20), V(8.6, -10), V(10.6, 1), V(9, 11), V(4.6, 15.5), V(0, 16.5)], 0.45), demir, kenar: 1.6)
        g += cift(Yol.cokgen([V(1.2, -13.6), V(6.2, -16.6), V(6.6, -13.6), V(3, -11.8)]), Renk(0xFFE46A), cizgi: Renk(0x3A0D0A), 0.9)
        g += [Katman(cizgi: Yol.cokgen([V(0, -21), V(-1.2, -18), V(0.8, -16), V(0, -13.5)], kapali: false), sicak, 1.4)]
        g += [Katman(Yol.daire(V(0, 1), 8), .dogrusal(V(-6, -6), V(6, 8), [(0, Renk(0xF7C07A)), (0.5, Renk(0xB0632F)), (1, Renk(0x552417))]), cizgi: Renk(0x2E0E0E), kalinlik: 1.2),
              Katman(Yol.daire(V(0, 1), 5.9), .radyal(V(0, 2.4), 6.4, [(0, Renk(0xFFFBD8)), (0.4, lav), (0.8, sicak), (1, Renk(0x8E1A10))]), isima: (sicak, 4))]
        for x in [-2.9, 0, 2.9] { let h = (31 - x * x).squareRoot(); g.append(Katman(cizgi: Yol.cokgen([V(x, 1 - h), V(x, 1 + h)], kapali: false), Renk(0x3A1614), 1.3)) }
        for i in 0..<6 { g.append(Katman(Yol.daire(V(0, 1) + V.aci(Double(i) * 60 * derece, 7), 0.65), Renk(0xFFE2A8))) }
        return [itki(-6.4, 17.5, 6, 13, Renk(0xFF4A12)), itki(6.4, 17.5, 6, 13, Renk(0xFF4A12), faz: 0.5), kanat, kanat.ayna, Parca(baca), Parca(baca).ayna, Parca(g), parilti(V(0, 1), 12, Renk(0xFF8A2A), hiz: 1.2)]
    }

    // MARK: Hayalet — yırtık yelken, kukuleta, kum saati
    private static func hayalet(_ r: Renk) -> [Parca] {
        let gece = Renk(0x3A2A6B), buz = Renk(0xE9E2FF)
        let ye = Yol.egri([V(-2, -7), V(8, -11), V(17, -4), V(21, 9), V(17, 7.5), V(16, 16), V(11.5, 11), V(9, 21), V(5, 14), V(1, 19), V(-2, 9)], gerginlik: 0.65)
        let ka: [Katman] = [Katman(ye, .dogrusal(V(0, -10), V(12, 20), [(0, buz.saydam(0.95)), (0.45, r.saydam(0.85)), (1, Renk(0x6A4FD0, 0.35))]), cizgi: gece.saydam(0.85), kalinlik: 1.3, isima: (r.saydam(0.7), 4)),
            hat([V(0, -5), V(9, -6), V(16, 0), V(19.5, 7)], Renk(0xFFFFFF, 0.9), 1.1), hat([V(0, -3), V(8, 0), V(15.4, 13)], gece.saydam(0.6), 1), hat([V(0, 0), V(5, 5), V(9, 18)], gece.saydam(0.6), 1)]
        let kanat = Parca(V(3, -4), hareket: [.cirpX(oran: 0.16, hiz: 0.55), .sallan(derece: 3, hiz: 0.55, faz: 0.2)], ka)
        let tul = Parca(V(0, 6), hareket: [.sallan(derece: 8, hiz: 0.5)], [Katman(Yol.egri([V(-4.5, -4), V(4.5, -4), V(4.6, 8), V(2.6, 14), V(1.4, 10), V(-0.4, 20), V(-1.8, 11), V(-4, 15), V(-4.6, 7)], gerginlik: 0.7), .dogrusal(V(0, -4), V(0, 19), [(0, r), (0.6, r.saydam(0.7)), (1, r.saydam(0.08))]), isima: (r.saydam(0.5), 3))])
        var g = kab(sim([V(0, -27.5), V(3, -23.5), V(6.8, -17.5), V(7, -11), V(5.4, -5), V(6, 3), V(4, 10), V(0, 13)]), r, parlak: 0.8)
        g += [Katman(sim([V(0, -21.5), V(3.4, -18), V(4.6, -13.5), V(3, -10), V(0, -8.6)]), .radyal(V(0, -13), 8, [(0, Renk(0x1A1040)), (1, gece)]))]
        g += cift(Yol.egri([V(0.8, -14), V(3.6, -16.2), V(3.8, -13.4), V(2, -12.4)], gerginlik: 0.8), Renk(0xCFFBFF), cizgi: nil, 0).map { var k = $0; k.isima = (Renk(0x5CF0FF), 3); return k }
        let ks = Yol.cokgen([V(-2.8, -4), V(2.8, -4), V(0.5, 0.6), V(2.8, 5.2), V(-2.8, 5.2), V(-0.5, 0.6)])
        g += [Katman(ks, Renk(0x9DEBFF), cizgi: Renk(0x2A1D50), kalinlik: 2.6), Katman(ks, .dogrusal(V(0, -4), V(0, 5), [(0, Renk(0xDDFBFF)), (0.5, Renk(0x7AD5F5)), (0.72, Renk(0x7AD5F5)), (0.73, Renk(0xFFD257)), (1, Renk(0xFFB02E))]), cizgi: altin, kalinlik: 1.1)]
        g += [Katman(cizgi: Yol.cokgen([V(-3.6, -4.4), V(3.6, -4.4)], kapali: false), altin.acik(0.3), 1.6), Katman(cizgi: Yol.cokgen([V(-3.6, 5.6), V(3.6, 5.6)], kapali: false), altin, 1.6)]
        return [itki(-4, 11, 4, 13, Renk(0x7A5CFF)), itki(4, 11, 4, 13, Renk(0x7A5CFF), faz: 0.5), tul, kanat, kanat.ayna, Parca(g), parilti(V(0, -14), 8, Renk(0x5CF0FF), hiz: 0.5)]
    }

    // MARK: Vaha — palmiye yaprağı kanatlar, içinde pınar
    private static func vaha(_ r: Renk) -> [Parca] {
        func dal(_ boy: Double, _ en: Double, _ a: Double, _ k: Renk) -> [Katman] {
            var ust: [V] = [V(0, 0)], alt: [V] = []; let n = 5
            for i in 1...n { let t = Double(i) / Double(n), x = t * boy, w = en * (0.55 + 0.45 * sin(t * 2.6)) * (i == n ? 0.35 : 1), bk = t * t * boy * 0.14
                ust += [V(x - boy * 0.13, -w * 0.42 + bk), V(x + boy * 0.02, -w * 0.55 + bk)]; alt += [V(x + boy * 0.02, w * 0.55 + bk), V(x - boy * 0.13, w * 0.42 + bk)]
                if i < n { ust.append(V(x - boy * 0.02, -w * 0.2 + bk)); alt.append(V(x - boy * 0.02, w * 0.2 + bk)) } }
            var l = ust; l.append(V(boy * 1.1, boy * 0.17))
            var i = alt.count; while i > 0 { i -= 1; _ = i }
            // alt kenarı uçtan köke doğru
            var ters: [V] = []; for j in stride(from: n, through: 1, by: -1) { let bas = (j - 1) * 3; if j < n { ters.append(alt[bas + 2]) }; ters += [alt[bas], alt[bas + 1]] }
            l += ters
            let y = Yol.cokgen(l).tasi(.sifir, don: a), orta = Yol.egri([V(0, 0), V(boy * 0.5, boy * 0.035), V(boy, boy * 0.14)], kapali: false).tasi(.sifir, don: a)
            return kab(y, k, kenar: 1.1) + [Katman(cizgi: orta, k.acik(0.55), 1)]
        }
        let d1 = Parca(V(4, -5), hareket: [.sallan(derece: 4, hiz: 0.6)], dal(19, 8.5, -8, r)), d2 = Parca(V(4, 0), hareket: [.sallan(derece: 5, hiz: 0.6, faz: 0.15)], dal(20.5, 9, 24, r.koyu(0.14))), d3 = Parca(V(3, 5), hareket: [.sallan(derece: 6, hiz: 0.6, faz: 0.3)], dal(18, 8, 56, r.koyu(0.28)))
        let agac = Renk(0xC98645), su = Renk(0x2FC4F2)
        var g = kab(sim([V(0, -27), V(3.2, -22), V(7.2, -12), V(9.4, -1), V(8, 9), V(4.6, 15.5), V(0, 17.5)]), agac, kenar: 1.5)
        for y in [-17.0, -13.2] { let w = (y + 27) * 0.42; g.append(hat([V(-w, y + 1.4), V(0, y - 0.8), V(w, y + 1.4)], agac.koyu(0.5), 1.1)) }
        g += [hat([V(-5, 12.6), V(0, 14.6), V(5, 12.6)], agac.koyu(0.5), 1.1)]
        g += kab(sim([V(0, -28), V(2.2, -24), V(1.6, -20), V(0, -18.4)]), r)
        g += [Katman(Yol.elips(V(0, 1), 7.6, 9.2), .dogrusal(V(-6, -8), V(6, 10), [(0, Renk(0xFFF0C0)), (0.5, altin), (1, Renk(0x8A4E20))]), cizgi: agac.koyu(0.75), kalinlik: 1),
              Katman(Yol.elips(V(0, 1), 5.9, 7.5), .radyal(V(1, 4), 9, [(0, Renk(0xC9FFF4)), (0.45, su), (1, Renk(0x0E5C9A))]), isima: (su.saydam(0.7), 3)),
              Katman(Yol.elips(V(-2, -2.4), 2, 1.3, don: -30), Renk(0xFFFFFF, 0.9))]
        for (x, y) in [(3.6, 9.4), (6.4, 8), (5.2, 11.2)] { g += cift(Yol.elips(V(x, y), 1.5, 1.8), Renk(0xF0702A), cizgi: Renk(0x6A2010), 0.7) + cift(Yol.daire(V(x - 0.4, y - 0.6), 0.45), Renk(0xFFE0B0)) }
        for a in 0..<5 { g.append(Katman(Yol.elips(V(0, -11) + V.aci((Double(a) * 72 - 90) * derece, 1.9), 1.5, 1.2, don: Double(a) * 72 - 90), Renk(0xFF7FA8), cizgi: Renk(0x8A2548), kalinlik: 0.5)) }
        g.append(Katman(Yol.daire(V(0, -11), 1.1), Renk(0xFFE86A)))
        let halka = Parca(V(0, 2), hareket: [.nefes(oran: 0.35, hiz: 0.7), .yanip(alt: 0.2, hiz: 0.7, faz: 0.5)], [Katman(cizgi: Yol.elips(.sifir, 2.9, 3.6), Renk(0xE8FFFF, 0.9), 0.9)])
        return [itki(0, 16.5, 7.5, 12, Renk(0x2FD0B0)), d3, d3.ayna, d2, d2.ayna, d1, d1.ayna, Parca(g), halka]
    }

    // MARK: Güneş Kayığı — firavun kayığı: göğe kalkmış üç kat tüylü kanat, boynuzlar arasında dönen güneş
    private static func gunes(_ r: Renk) -> [Parca] {
        var ka: [Katman] = []
        for i in 0..<7 { let t = Double(i) / 6; ka += kab(tuy(V(2 + t * 6, 6 - t * 9), 72 - t * 116, 12.5 + t * 8.5, 5.6), i % 2 == 0 ? lacivert : Renk(0x2F78CF), kenar: 1) }
        for i in 0..<6 { let t = Double(i) / 5; ka += kab(tuy(V(1 + t * 6, 4 - t * 7), 68 - t * 110, 8.5 + t * 6, 4.8), i % 2 == 0 ? kizil : Renk(0xE8623E), kenar: 0.8) }
        ka += kab(Yol.egri([V(-3, -6), V(3, -8.5), V(9, -13), V(15, -15.5), V(13, -9), V(10.5, -3), V(6.5, 3), V(3, 6), V(-3, 8)], gerginlik: 0.85), r)
        ka += [hat([V(0, 4), V(4.4, -0.5), V(8, -6), V(12, -11.8)], r.koyu(0.5), 1), Katman(Yol.daire(V(4.6, -4.8), 1.9), firuzeR, cizgi: r.koyu(0.7), kalinlik: 0.8), Katman(Yol.daire(V(4.1, -5.4), 0.6), Renk(0xE8FFFF))]
        let kanat = Parca(V(5, 1), hareket: [.sallan(derece: 4, hiz: 0.6)], ka)
        // kıç: lotus
        var ky: [Katman] = []
        for a in [48.0, 132, 70, 110, 90] { ky += kab(tuy(V(0, 12), a, a == 90 ? 12 : 10, 5), a == 90 ? Renk(0xFFE9B0) : (a == 70 || a == 110 ? firuzeR : lacivert), kenar: 1) }
        // tekne: iki ucu sivri, lacivert güverte, altın küpeşte
        var g = kab(sim([V(0, -27), V(2.6, -21), V(6, -12), V(8.2, -1), V(6.8, 9), V(3.2, 16), V(0, 19)], 0.8), r, kenar: 1.6, parlak: 0.8)
        g += [Katman(sim([V(0, -20.5), V(2.6, -15), V(5.4, -4), V(4.8, 7), V(2, 13), V(0, 15)], 0.8), .dogrusal(V(-4, -18), V(5, 12), [(0, Renk(0x5B9BF2)), (0.5, lacivert), (1, Renk(0x14235E))]), cizgi: r.koyu(0.65), kalinlik: 0.8)]
        for y in [-15.6, -12.6, -9.6] { let w = (y + 21) * 0.42; g.append(hat([V(-w, y + 0.8), V(0, y - 0.5), V(w, y + 0.8)], altin.acik(0.3), 1.2)) }
        g += [hat([V(-3, 9.6), V(0, 10.6), V(3, 9.6)], altin.acik(0.2), 1.1), hat([V(-1.8, 12.2), V(0, 12.9), V(1.8, 12.2)], altin.acik(0.2), 1)]
        g += [Katman(Yol.cokgen([V(0, -25.6), V(1.5, -22.4), V(0, -19), V(-1.5, -22.4)]), .dogrusal(V(-1.5, -25), V(1.5, -19), [(0, Renk(0xFFB0A0)), (0.5, Renk(0xE8302E)), (1, Renk(0x7A0F1E))]), cizgi: r.koyu(0.7), kalinlik: 0.7)]
        // güneşi taşıyan hilal boynuzlar
let by = Yol.egri([V(1, 9.6), V(6.4, 7.6), V(9.6, 1), V(9.4, -5), V(6.6, -11)], kapali: false)
        for (k, w) in [(Renk(0x5A2A12), 4.2), (altin.koyu(0.12), 2.7), (Renk(0xFFE9A8), 1.1)] { g += [hat([V(1, 9.6), V(6.4, 7.6), V(9.6, 1), V(9.4, -5), V(6.6, -11)], k, w), Katman(cizgi: by.ayna, k, w)] }
        g += [Katman(Yol.daire(V(0, 10), 1.8), firuzeR, cizgi: r.koyu(0.7), kalinlik: 0.8)]
        let isin = Parca(V(0, 0), hareket: [.don(derece: 40)], [Katman(Yol.yildiz(.sifir, 8.6, 5.6, 12), .radyal(.sifir, 8.6, [(0, Renk(0xFFF3B0)), (0.6, Renk(0xFFC93C)), (1, Renk(0xF27A1E))]), cizgi: Renk(0x9A3A10), kalinlik: 0.9)])
        let disk = Parca(V(0, 0), [Katman(Yol.daire(.sifir, 5.4), .radyal(V(-1, -1.2), 6.6, [(0, Renk(0xFFFFFF)), (0.35, Renk(0xFFF2A0)), (0.75, Renk(0xFFB52E)), (1, Renk(0xE8601C))]), cizgi: Renk(0xA8401A), kalinlik: 0.9, isima: (Renk(0xFFC040), 4))])
        return [itki(-6, 11, 4, 14, Renk(0xFF8A1E)), itki(6, 11, 4, 14, Renk(0xFF8A1E), faz: 0.4), itki(0, 20, 6, 11, Renk(0xFFB02E), faz: 0.7), Parca(ky), kanat, kanat.ayna, Parca(g), isin, disk, parilti(V(0, 0), 13, Renk(0xFFD060), hiz: 0.6)]
    }
}
