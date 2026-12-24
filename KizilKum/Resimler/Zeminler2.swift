import Foundation

// Bölge zeminleri 5-9 (fırçalar: Zeminler.swift içindeki ZF)
extension ZeminResim {
    // MARK: 5 Gömülü Şehir
    /// Hiyeroglifler: tek yol, çizgiyle
    static func glif(_ i: Int, _ m: V, _ s: Double) -> Yol {
        func v(_ x: Double, _ y: Double) -> V { m + V(x * s, y * s) }
        switch i % 7 {
        case 0: return ZF.topla([.egri([v(-6, 0), v(0, -4), v(6, 0), v(0, 3)]), .daire(v(0, -0.5), 1.6 * s), .cokgen([v(-1, 3), v(-3, 7)], kapali: false), .egri([v(2, 3), v(5, 6), v(7, 4)], kapali: false)])
        case 1: return ZF.topla([.elips(v(0, -4), 2.6 * s, 3.4 * s), .cokgen([v(0, -0.6), v(0, 7)], kapali: false), .cokgen([v(-4.5, 1.6), v(4.5, 1.6)], kapali: false)])
        case 2: return ZF.topla([-3.5, 0, 3.5].map { y in .cokgen((0...6).map { v(-6 + Double($0) * 2, y + ($0 % 2 == 0 ? 1.2 : -1.2)) }, kapali: false) })
        case 3: return ZF.topla([.daire(v(0, 0), 3 * s)] + (0..<8).map { let a = Double($0) * .pi / 4; return .cokgen([m + V.aci(a, 4.4 * s), m + V.aci(a, 6.8 * s)], kapali: false) })
        case 4: return ZF.topla([.egri([v(-6, 5), v(-3, 0), v(0, -4), v(4, -5), v(5, -2), v(2, 2), v(5, 6)], kapali: false), .cokgen([v(4, -5), v(7, -3.6)], kapali: false), .cokgen([v(-1, 2), v(-1, 7)], kapali: false)])
        case 5: return ZF.topla([.cokgen([v(-6, 5), v(0, -6), v(6, 5)]), .cokgen([v(-3, 1), v(3, 1)], kapali: false)])
        default: return ZF.topla([.egri([v(-6, 3), v(-3, -3), v(0, 2), v(3, -3), v(6, 2)], kapali: false), .cokgen([v(-6, 6), v(6, 6)], kapali: false)])
        }
    }
    /// Kuşbakışı sütun başı
    static func sutunUst(_ m: V, _ r: Double, _ c: Renk) -> [Katman] {
        let yiv = Yol.cokgen((0..<32).map { m + V.aci(Double($0) / 32 * 2 * .pi, $0 % 2 == 0 ? r : r * 0.9) })
        return [ZF.golge(.kutu(m, r * 2.5, r * 2.5, kose: 3), V(r * 0.35, r * 0.45), 0.3), Katman(.kutu(m, r * 2.5, r * 2.5, kose: 3), ZF.isikli(c.koyu(0.2), r * 1.4, m), cizgi: c.koyu(0.65), kalinlik: 1.3),
                Katman(yiv.tasi(V(r * 0.12, r * 0.16)), Renk(0x140818, 0.35)), Katman(yiv, ZF.isikli(c, r, m), cizgi: c.koyu(0.6), kalinlik: 1.2), Katman(.daire(m, r * 0.62), ZF.isikli(c.acik(0.08), r, m), cizgi: c.koyu(0.4), kalinlik: 1), Katman(.daire(m, r * 0.16), c.koyu(0.6))]
    }
    static func harabe() -> Zemin {
        var z = Zar(53)
        let kum = Renk(0x94713F), acik = Renk(0xB08A50), g = Renk(0x2A1826), tas = Renk(0x8A7350)
        let tq = Renk(0x3C7A78), kz = Renk(0x87402F), al = Renk(0xB88A40), fil = Renk(0xA8946C)
        var l = [ZF.taban(Renk(0x5A4636))]
        // döşeme taşları: 6 sütun × 12 sıra, altı ton
        var grup: [[Yol]] = Array(repeating: [], count: 5), kopuk: [Yol] = [], isik: [Yol] = [], gol: [Yol] = []
        for y in 0..<12 { for x in -3...3 {
            let m = V(Double(x) * 62.5 + (y % 2 == 0 ? 0 : 31.25), -375 + (Double(y) + 0.5) * 62.5)
            if z.sans(0.08) { continue }
            let a = z.ara(-1.6, 1.6), e = 59.0, k = V(z.ara(-1, 1), z.ara(-1, 1))
            grup[z.tam(5)].append(.kutu(m + k, e, e, kose: 3, don: a))
            isik.append(.cokgen([V(-27, 27), V(-27.5, -27.5), V(27, -27.5)].map { m + k + $0.don(a * derece) }, kapali: false))
            gol.append(.cokgen([V(-27, 28), V(28, 28), V(28, -27)].map { m + k + $0.don(a * derece) }, kapali: false))
            if z.sans(0.35) { kopuk += ZF.catlak(&z, m + V(z.isaret() * 29, z.ara(-24, 24)), z.ara(0, 6.28), 4, 12) }
        } }
        for (i, t) in grup.enumerated() { l.append(Katman(ZF.topla(t), tas.karis([Renk(0x6E5842), Renk(0x9A8258), Renk(0x7F6A50), Renk(0x8E7248), Renk(0x786458)][i], 0.75))) }
        l += [Katman(cizgi: ZF.topla(gol), g, 2, opaklik: 0.3), Katman(cizgi: ZF.topla(isik), acik.acik(0.3), 1.3, opaklik: 0.35), Katman(cizgi: ZF.topla(kopuk), g, 1.2, opaklik: 0.45)]
        // iki mozaik madalyon
        let bas0 = l.count
        for (m, R) in [(V(-22, -176), 118.0), (V(64, 182), 96.0)] {
            func halka(_ r: Double, _ c: Renk) -> Katman { Katman(.daire(m, r * R), c, cizgi: g.saydam(0.5), kalinlik: 1.2) }
            func dilim(_ n: Int, _ a: Double, _ b: Double, _ dol: Double) -> Yol { ZF.topla((0..<n).map { i in let t = Double(i) / Double(n) * 2 * .pi, w = .pi / Double(n) * dol; return .cokgen([m + V.aci(t - w, a * R), m + V.aci(t - w, b * R), m + V.aci(t + w, b * R), m + V.aci(t + w, a * R)]) }) }
            func ucgen(_ n: Int, _ a: Double, _ b: Double, _ f: Double) -> Yol { ZF.topla((0..<n).map { i in let t = (Double(i) + f) / Double(n) * 2 * .pi, w = .pi / Double(n); return .cokgen([m + V.aci(t - w, a * R), m + V.aci(t, b * R), m + V.aci(t + w, a * R)]) }) }
            func yaprak(_ n: Int, _ a: Double, _ b: Double, _ e: Double, _ f: Double) -> Yol { ZF.topla((0..<n).map { i in let t = (Double(i) + f) / Double(n) * 2 * .pi, u = V.aci(t), v = V(-u.y, u.x); return .egri([m + u * (a * R), m + u * ((a + b) / 2 * R) + v * (e * R), m + u * (b * R), m + u * ((a + b) / 2 * R) - v * (e * R)]) }) }
            l += [halka(1.04, tas.koyu(0.45)), halka(1, fil.koyu(0.12)), Katman(dilim(44, 0.91, 0.98, 0.72), kz), halka(0.88, tq.koyu(0.25)), Katman(ucgen(26, 0.87, 0.74, 0), al, opaklik: 0.85), halka(0.71, fil.koyu(0.2)), Katman(yaprak(16, 0.34, 0.69, 0.066, 0), tq, cizgi: tq.koyu(0.5), kalinlik: 1), Katman(yaprak(16, 0.42, 0.68, 0.035, 0.5), kz, opaklik: 0.9), halka(0.35, kz.koyu(0.15)), Katman(.yildiz(m, 0.33 * R, 0.16 * R, 8), al), Katman(.daire(m, 0.12 * R), tq, cizgi: g, kalinlik: 1)]
            // küçük karo derzleri
            l.append(Katman(cizgi: ZF.topla([0.95, 0.8, 0.62, 0.52, 0.43].map { .daire(m, $0 * R) } + (0..<44).map { let a = (Double($0) + 0.5) / 44 * 2 * .pi; return .cokgen([m + V.aci(a, 0.36 * R), m + V.aci(a, 0.99 * R)], kapali: false) }), Renk(0x4A3830), 0.8, opaklik: 0.4))
        }
        let solgun = ZF.sondur(Array(l[bas0...]), Renk(0x7A5F3E), 0.42); l.removeSubrange(bas0...); l += solgun
        // üstünü örten kum dilleri
        let ort: [(V, Double, Double)] = [(V(-150, -300), 88, 0.8), (V(120, -285), 74, 1.1), (V(-172, -60), 78, 1.5), (V(34, 2), 72, 0.62), (V(176, 80), 62, 1.7), (V(-120, 200), 94, 1.2), (V(150, 310), 82, 0.8), (V(-30, 330), 60, 0.6)]
        for (m, r, e) in ort {
            let b = ZF.Leke(m, r, &z, oran: 0.3, ez: e)
            var dal: [Yol] = []
            for i in -3...3 { let y = Double(i) * r * 0.24 * e, w = r * (0.78 - abs(Double(i)) * 0.13); dal.append(.egri((0...9).map { k in let x = -w + Double(k) / 9 * 2 * w; return m + V(x, y + 4 * sin(x * 0.055 + Double(i) * 0.8)) }, kapali: false)) }
            l += [Katman(b.yol(0), .dogrusal(m + V(-r, -r) * 0.8, m + V(r, r) * 0.8, [(0, acik), (0.6, kum), (1, kum.koyu(0.12))]), isima: (kum, 16)),
                  Katman(cizgi: ZF.topla(dal), g, 1, opaklik: 0.16), Katman(cizgi: ZF.topla(dal).tasi(V(0, -1.4)), acik.acik(0.2), 0.9, opaklik: 0.32)]
        }
        for m in [V(-150, -160), V(152, -120), V(-150, 60), V(-64, 290)] { l += Array(sutunUst(m, 15, Renk(0x9E8860))) }
        l += ZF.taneler(&z, 220, Renk(0xE0BC7A, 0.4), g.saydam(0.35))
        l += [ZF.leke(V(-60, -210), 160, 130, Renk(0xFFD890), 0.13), ZF.leke(V(150, 20), 140, 180, g, 0.22), ZF.leke(V(-140, 330), 150, 110, g, 0.2)]
        // süsler
        let mer = Renk(0xA8946E), kh = mer.koyu(0.68)
        var dev: [Katman] = []
        for (x, y, u) in [(-26.0, 6.0, 30.0), (8, -2, 26), (36, -9, 15)] {
            let k = Yol.kutu(V(x, y), u, 24, kose: 3, don: -12)
            dev += [ZF.golge(k, V(5, 9)), Katman(k, .dogrusal(V(x - 2, y - 12), V(x + 3, y + 12), [(0, mer.acik(0.3)), (0.45, mer), (1, mer.koyu(0.5))]), cizgi: kh, kalinlik: 1.4), Katman(cizgi: ZF.topla([-6.0, -1, 4, 8].map { d in .cokgen([V(-u / 2 + 3, d), V(u / 2 - 3, d)].map { V(x, y) + $0.don(-12 * derece) }, kapali: false) }), kh, 1, opaklik: 0.4), Katman(.elips(V(x, y) + V(-u / 2, 0).don(-12 * derece), 4.6, 12, don: -12), mer.acik(0.15), cizgi: kh, kalinlik: 1.2)]
        }
        dev += [ZF.leke(V(0, 22), 52, 9, kum, 1)]
        let lev = Yol.cokgen([V(-22, -36), V(14, -37), V(23, -28), V(22, 34), V(4, 37), V(-3, 33), V(-23, 36)])
        let tablet = Resim("glif taşı", tek: [ZF.golge(lev, V(7, 8), 0.32), Katman(lev.tasi(V(2, 3)), mer.koyu(0.55)), Katman(lev, ZF.isikli(mer, 38), cizgi: kh, kalinlik: 1.5), Katman(cizgi: .cokgen([V(-17, -30), V(12, -31), V(17, -25), V(17, 28), V(-17, 29)]), kh, 1, opaklik: 0.45),
            Katman(cizgi: ZF.topla((0..<6).map { glif($0, V($0 % 2 == 0 ? -8 : 8, -20 + Double($0 / 2) * 19), 1.05) }).tasi(V(0.8, 0.9)), mer.acik(0.5), 1.5, opaklik: 0.5), Katman(cizgi: ZF.topla((0..<6).map { glif($0, V($0 % 2 == 0 ? -8 : 8, -20 + Double($0 / 2) * 19), 1.05) }), Renk(0x3E3A3C), 1.6)])
        // gömülü firavun yüzü
        let bas = Yol.egri([V(-22, -26), V(0, -34), V(22, -26), V(33, 8), V(34, 34), V(-34, 34), V(-33, 8)]), yuz = Yol.egri([V(-15, -18), V(0, -21), V(15, -18), V(16, 4), V(10, 20), V(0, 26), V(-10, 20), V(-16, 4)])
        let goz = Yol.egri([V(3, -3), V(7.5, -6), V(13, -3), V(7.5, -0.5)]), kas = Yol.egri([V(2.5, -9), V(8, -11.5), V(14, -8)], kapali: false)
        let firavun = Resim("gömülü yüz", tek: [ZF.golge(bas, V(7, 6)), Katman(bas, ZF.isikli(mer.koyu(0.08), 34), cizgi: kh, kalinlik: 1.6), Katman(cizgi: ZF.topla((0..<6).flatMap { i -> [Yol] in let y = -20 + Double(i) * 9.5, a = Yol.egri([V(16 - Double(i == 0 ? 4 : 0), y), V(24 + Double(i) * 1, y + 2), V(27 + Double(i) * 1.4, y + 7)], kapali: false); return [a, a.ayna] }), tq, 2.6, opaklik: 0.65),
            Katman(yuz, .dogrusal(V(-14, -18), V(14, 22), [(0, mer.acik(0.32)), (0.5, mer), (1, mer.koyu(0.35))]), cizgi: kh, kalinlik: 1.2), Katman(ZF.topla([goz, goz.ayna]), Renk(0x3A2C30)), Katman(ZF.topla([.daire(V(8, -3.2), 1.7), .daire(V(-8, -3.2), 1.7)]), Renk(0x6FB0A4)), Katman(cizgi: ZF.topla([kas, kas.ayna, .egri([V(-6, 15), V(0, 17), V(6, 15)], kapali: false), .cokgen([V(-1, -5), V(-3, 8), V(3, 9)], kapali: false)]), Renk(0x3A2C30), 1.5, opaklik: 0.8),
            Katman(.egri([V(-4, -33), V(0, -41), V(4, -33), V(2, -24), V(-2, -24)]), al, cizgi: al.koyu(0.65), kalinlik: 1.1), Katman(cizgi: .cokgen([V(20, -28), V(14, -16), V(17, -8), V(12, 4)], kapali: false), kh, 1.4, opaklik: 0.7), ZF.leke(V(-8, 34), 44, 15, kum, 1), ZF.leke(V(20, 32), 30, 14, kum, 1)])
        // yıkık duvar köşesi
        var dv: [Yol] = []; for (x, y, w) in [(-30.0, -18.0, 26.0), (-4, -18, 22), (18, -18, 18), (-34, -2, 18), (-32, 14, 22), (-35, 29, 15), (38, -16, 14)] { dv.append(.kutu(V(x, y), w - 1.5, 14.5, kose: 2, don: w > 25 ? 0 : (w - 18) * 0.8)) }
        let duvar = Resim("duvar", tek: [ZF.golge(ZF.topla(dv), V(8, 10), 0.32), Katman(ZF.topla(dv).tasi(V(1.5, 3)), kh), Katman(ZF.topla(dv), ZF.isikli(mer.koyu(0.08), 40), cizgi: kh, kalinlik: 1.4), Katman(cizgi: ZF.topla([(-30.0, -24.0), (-4, -24), (18, -24), (-34, -8), (-32, 8), (-35, 23)].map { .cokgen([V($0.0 - 7, $0.1), V($0.0 + 7, $0.1)], kapali: false) }), mer.acik(0.55), 1.2, opaklik: 0.55)])
        // güneş diski
        let kanat = Yol.egri([V(12, -5), V(30, -15), V(50, -12), V(46, -3), V(38, 2), V(24, 5), V(12, 6)])
        let tuy = Yol.egri([V(16, 0), V(30, -6), V(46, -7)], kapali: false)
        let disk = Resim("kanatlı güneş", tek: [ZF.golge(ZF.topla([kanat, kanat.ayna, .daire(.sifir, 15)]), V(4, 6)), Katman(ZF.topla([kanat, kanat.ayna]), .dogrusal(V(0, -14), V(0, 7), [(0, tq.acik(0.2)), (1, tq.koyu(0.4))]), cizgi: tq.koyu(0.7), kalinlik: 1.4), Katman(cizgi: ZF.topla([tuy, tuy.ayna]), al, 1.6, opaklik: 0.7), Katman(.daire(.sifir, 15), ZF.isikli(al, 15), cizgi: al.koyu(0.68), kalinlik: 1.5), Katman(cizgi: .daire(.sifir, 10.5), al.koyu(0.5), 1.2), Katman(.yildiz(.sifir, 9, 4, 8), kz)])
        var ruz = Zar(19)
        return Zemin(doseme: ZF.doseme("harabe", l),
                     susler: ZF.sondur([Resim("devrik sütun", tek: dev), Resim("sütun başı", tek: sutunUst(.sifir, 19, mer)), firavun, Resim("küp", tek: ZF.kup(Renk(0x9A5A3C), tq, 1.15)), tablet, duvar, disk], kum, 0.14),
                     ruzgar: ZF.ruzgar("mezar tozu", &ruz, Renk(0xFFE0A0), adet: 18, boy: (60, 160), kalin: 1.7, aci: 70, a: 0.13),
                     sus: 4, golge: Renk(0x2A1826), isik: Renk(0xF0C060))
    }

    // MARK: 6 Tuz Çölü
    static func tuz() -> Zemin {
        var z = Zar(67)
        let g = Renk(0x3A3A56), tuz = Renk(0xA3A7B8), pembe = Renk(0xB07D92)
        var l = [ZF.taban(tuz)]
        // altıgene yakın tuz hücreleri
        var nokta: [V] = []
        let st = 7, sr = 14, gy = 750.0 / Double(sr), gx = 62.0
        for y in 0..<sr { for x in 0..<st + 1 { nokta.append(V((Double(x) - 3.5) * gx + (y % 2 == 0 ? 0 : gx / 2) + z.ara(-9, 9), -375 + (Double(y) + 0.5) * gy + z.ara(-8, 8))) } }
        let h = ZF.hucreler(nokta, bosluk: { _, _ in 0 })
        var ton: [[Yol]] = Array(repeating: [], count: 5), kabuk: [Yol] = [], ic: [Yol] = [], ince: [Yol] = []
        for (i, c) in h.enumerated() where c.count > 2 {
            ton[z.tam(5)].append(.cokgen(c)); kabuk.append(.cokgen(c)); ic.append(.egri(ZF.kucult(c, 0.8), gerginlik: 0.5))
            if i % 3 == 0 { ince += ZF.catlak(&z, nokta[i], z.ara(0, 6.28), 4, 8) }
        }
        let tl = [Renk(0x8E94AA), Renk(0x9DA0B2), Renk(0x868BA3), Renk(0x9A94A8), Renk(0x939BAE)]
        for i in 0..<5 { l.append(Katman(ZF.topla(ton[i]), tl[i])) }
        l += [ZF.leke(V(-110, -240), 180, 150, pembe, 0.35), ZF.leke(V(130, 250), 180, 150, Renk(0x7C86A8), 0.45), ZF.leke(V(-140, 130), 150, 150, Renk(0x7C86A8), 0.4), ZF.leke(V(60, -40), 150, 120, Renk(0xD2CCD2), 0.3)]
        let K = ZF.topla(kabuk)
        l += [Katman(cizgi: ZF.topla(ic), Renk(0xC4C4D0), 5, opaklik: 0.16), Katman(cizgi: ZF.topla(ince), g, 0.8, opaklik: 0.28),
              Katman(cizgi: K.tasi(V(2, 2.6)), g, 5, opaklik: 0.2), Katman(cizgi: K, Renk(0x8B8FA6), 4.6), Katman(cizgi: K.tasi(V(-0.6, -0.9)), Renk(0xBDBCCA), 2.4, opaklik: 0.8), Katman(cizgi: K.tasi(V(0.5, 0.4)), g, 0.9, opaklik: 0.5)]
        // pembe göller
        for p in [ZF.Leke(V(150, -160), 98, &z, oran: 0.26, ez: 1.25), ZF.Leke(V(-150, 300), 84, &z, oran: 0.28, ez: 1.05)] {
            l += [Katman(p.yol(16), Renk(0xBDB4C2), opaklik: 0.55), Katman(p.yol(10), Renk(0xC6BECA), cizgi: Renk(0x8E8AA2), kalinlik: 1.4), Katman(p.yol(4), Renk(0xB4909F)),
                  Katman(p.yol(0), .radyal(p.m + V(12, 14), p.r * 1.35, [(0, Renk(0x7E4868)), (0.55, Renk(0x9E6280)), (0.9, Renk(0xB87E92)), (1, Renk(0xC493A0))])),
                  Katman(cizgi: ZF.topla([p.yol(-9), p.yol(-21)]), Renk(0xD4A4B4), 1.1, opaklik: 0.35), Katman(cizgi: ZF.topla([p.yay(3.3, 4.8, -14), p.yay(3.6, 4.4, -28), p.yay(2.3, 2.9, -32)]), Renk(0xF0D4DC), 1.9, opaklik: 0.42)]
            var ada: [Yol] = []; for _ in 0..<9 { let m = p.nokta(z.ara(0, 6.28), -z.ara(8, 40)), r = z.ara(3, 8); ada.append(.cokgen((0..<6).map { m + V.aci(Double($0) * 1.047 + r, r) })) }
            l += [Katman(ZF.topla(ada).tasi(V(1.5, 2)), Renk(0x4A2A48, 0.35)), Katman(ZF.topla(ada), Renk(0xC4B4C0), cizgi: Renk(0x8E7890), kalinlik: 0.9)]
        }
        l += ZF.taneler(&z, 200, Renk(0xE2E0E6, 0.5), g.saydam(0.3))
        // süsler
        let kr = Renk(0xA9A8C0), pk = Renk(0xB98A9E)
        func yigin(_ m: V, _ r: Double) -> [Katman] {
            let y = Yol.egri([m + V(-r, r * 0.45), m + V(-r * 0.5, -r * 0.35), m + V(0, -r * 0.95), m + V(r * 0.5, -r * 0.3), m + V(r, r * 0.45), m + V(0, r * 0.72)], gerginlik: 0.8)
            return [ZF.golge(y, V(r * 0.3, r * 0.2), 0.25), Katman(y, .dogrusal(m + V(-r * 0.7, -r * 0.5), m + V(r * 0.7, r * 0.5), [(0, Renk(0xD6D4DE)), (0.5, Renk(0xB0B0C2)), (1, Renk(0x7A7C98))]), cizgi: Renk(0x565876), kalinlik: 1.3), Katman(cizgi: .egri([m + V(-r * 0.1, -r * 0.85), m + V(r * 0.05, -r * 0.2), m + V(-r * 0.12, r * 0.6)], kapali: false), Renk(0x6A6C8A), 1.1, opaklik: 0.5)]
        }
        // karaya oturmuş kayık iskeleti
        let ah = Renk(0x75655F), gov = Yol.egri([V(0, -48), V(15, -26), V(18, 6), V(12, 34), V(0, 42), V(-12, 34), V(-18, 6), V(-15, -26)])
        let kab = ZF.topla([-32.0, -19, -6, 7, 20, 31].map { y in let w = 17 * (1 - pow(abs(y - 2) / 52, 2)); return .egri([V(-w, y - 2), V(0, y + 4), V(w, y - 2)], kapali: false) } + [.cokgen([V(0, -46), V(0, 40)], kapali: false)])
        let kayik = Resim("kayık", tek: [ZF.golge(gov, V(8, 8), 0.3), Katman(gov, Renk(0x474256), cizgi: ah.koyu(0.65), kalinlik: 7), Katman(cizgi: gov, ah, 4.4), Katman(cizgi: gov.tasi(V(-0.9, -0.9)), ah.acik(0.4), 1, opaklik: 0.6), Katman(cizgi: kab, ah.koyu(0.55), 4.6), Katman(cizgi: kab, ah.acik(0.05), 2.6),  Katman(.kutu(V(24, 14), 4, 50, kose: 2, don: 24), ah, cizgi: ah.koyu(0.65), kalinlik: 1.2), Katman(.elips(V(14, 36), 5, 9, don: 24), ah, cizgi: ah.koyu(0.65), kalinlik: 1.2)])
        let kayikTuz = Resim("kayık", tek: kayik.parcalar[0].katmanlar + yigin(V(-3, 32), 15) + yigin(V(9, 38), 9))
        // kalkmış tuz plakaları
        var plaka: [Katman] = []
        for (m, r, a) in [(V(10, 9), 21.0, 0.2), (V(-15, 4), 18.0, 0.7), (V(3, -15), 16.0, 0.4)] { let y = Yol.cokgen((0..<6).map { m + V.aci(Double($0) * 1.047 + a, r) }); plaka += [ZF.golge(y, V(5, 7), 0.28), Katman(y.tasi(V(1.5, 3.5)), Renk(0x6C6E8C)), Katman(y, ZF.isikli(Renk(0xB2B2C2), r, m), cizgi: Renk(0x5E607E), kalinlik: 1.2), Katman(cizgi: .cokgen((0..<6).map { m + V.aci(Double($0) * 1.047 + a, r * 0.72) }), Renk(0xDCDAE4), 1.2, opaklik: 0.45)] }
        var zg = Zar(5); let gl = ZF.Leke(.sifir, 27, &zg, oran: 0.2, ez: 0.78)
        let golet = Resim("pembe gölet", [Parca([Katman(gl.yol(6), Renk(0xC2BAC8), cizgi: Renk(0x85819C), kalinlik: 1.2), Katman(gl.yol(0), .radyal(V(3, 4), 32, [(0, Renk(0x8A4E70)), (1, Renk(0xBC8498))]), cizgi: Renk(0x7C5068), kalinlik: 1), Katman(cizgi: gl.yay(3.4, 4.7, -7), Renk(0xF2D8E0), 1.8, opaklik: 0.55)]),
            Parca(V(4, 3), hareket: [.nefes(oran: 0.45, hiz: 0.25), .yanip(alt: 0.1, hiz: 0.25, faz: 0.25)], [Katman(cizgi: .elips(.sifir, 11, 8), Renk(0xF0D0DC), 1.1, opaklik: 0.7)])])
        var ruz = Zar(29)
        var r = ZF.ruzgar("tuz sisi", &ruz, .beyaz, adet: 16, boy: (90, 220), kalin: 1.5, aci: 94, a: 0.13)
        r.parcalar[0].katmanlar += ZF.doseme("", ZF.sis(&ruz, Renk(0xF6DCE8), adet: 5, a: 0.12)).parcalar[0].katmanlar
        return Zemin(doseme: ZF.doseme("tuz", l),
                     susler: ZF.sondur([ZF.kume("tuz kristali", kr, 25), Resim("tuz yığını", tek: yigin(V(-12, 4), 20) + yigin(V(15, 9), 14) + yigin(V(2, 18), 9)), kayikTuz, ZF.agac("tuzlu ağaç", Renk(0x8E8A9C), 24, 19), golet, Resim("tuz plakası", tek: plaka), ZF.kume("pembe kristal", pk, 18, isik: Renk(0xF0A0C0))], tuz, 0.15),
                     ruzgar: r, sus: 4, golge: Renk(0x3A3654), isik: Renk(0xF0C8D4))
    }

    // MARK: 7 Ayaz Gecesi
    static func gece() -> Zemin {
        var z = Zar(71)
        let acik = Renk(0x5672A8), orta = Renk(0x2E3F70), koyu = Renk(0x222E58), g = Renk(0x0B0E28), ay = Renk(0xC4D8FF)
        let s = ZF.sirtlar(&z, 6, genlik: 27, en: 62, egim: -0.14)
        var l = [ZF.taban(orta)] + ZF.kumul(&z, s, acik: acik.koyu(0.12), orta: orta, koyu: koyu, golge: g, guc: 1.1, dalga: 5)
        l += [ZF.leke(V(-120, -230), 190, 170, Renk(0x8CB0F0), 0.22), ZF.leke(V(140, 160), 160, 180, g, 0.32), ZF.leke(V(-90, 250), 170, 130, Renk(0x5A4A90), 0.28)]
        for (i, x0, x1, e) in [(0, 40.0, 120.0, 50.0), (2, 100, 40, 46), (3, -110, -60, 50), (5, -40, -110, 48)] { l += ZF.yanSirt(s, i, x0, x1, e, acik: acik, golge: g) }
        // yıldızları yansıtan durgun su
        let p = ZF.Leke(V(-62, -196), 70, &z, oran: 0.24, ez: 0.74), q = ZF.Leke(V(110, 285), 54, &z, oran: 0.26, ez: 0.8)
        for b in [p, q] {
            l += [Katman(b.yol(9), g, opaklik: 0.35), Katman(b.yol(4), Renk(0x7C98CC), opaklik: 0.5), Katman(b.yol(1.5), Renk(0x131A3E)), Katman(b.yol(0), .dogrusal(b.m + V(-b.r, -b.r * 0.7), b.m + V(b.r, b.r * 0.7), [(0, Renk(0x2C3F80)), (0.5, Renk(0x182252)), (1, Renk(0x231C50))])),
                  Katman(cizgi: ZF.topla([b.yay(3.3, 4.9, -7), b.yay(0.4, 1.3, -9)]), ay, 1.2, opaklik: 0.35)]
        }
        // ayın suya vuran hilali
        let am = p.m + V(12, 2)
        l += [ZF.leke(am, 40, 34, ay, 0.3), Katman(.egri([am + V(4, -15), am + V(-11, -9), am + V(-14, 4), am + V(-4, 14), am + V(9, 13), am + V(0, 8), am + V(-5, 0), am + V(-3, -9)]), Renk(0xC8D6F0), opaklik: 0.85), Katman(cizgi: ZF.topla([.cokgen([am + V(-10, 19), am + V(8, 19)], kapali: false), .cokgen([am + V(-5, 24), am + V(4, 24)], kapali: false)]), ay, 1.4, opaklik: 0.35)]
        // yıldız yansımaları: suda çok, kumda seyrek
        var ku: [Yol] = [], bu: [Yol] = []
        for i in 0..<54 { let b = i % 2 == 0 ? p : q, m = b.nokta(z.ara(0, 6.28), -z.ara(5, b.r * 0.8)); if i % 9 == 0 { bu.append(.yildiz(m, 4.4, 0.9, 4)) } else { ku.append(.daire(m, z.ara(0.5, 1.1))) } }
        for i in 0..<130 { let m = V(z.ara(-187, 187), z.ara(-375, 375)); if i % 11 == 0 { bu.append(.yildiz(m, z.ara(2.6, 4), 0.7, 4)) } else { ku.append(.daire(m, z.ara(0.4, 0.95))) } }
        l += [Katman(ZF.topla(ku), ay, opaklik: 0.6), Katman(ZF.topla(bu), Renk(0xE2ECFF), opaklik: 0.7, isima: (Renk(0x8CB4FF, 0.7), 4))]
        // avcı pençe izleri
        func iz(_ y: Double) -> Double { 62 + 40 * ZF.per(y, 1, 0.6) + 14 * ZF.per(y, 3, 0.2) }
        let n = 32; var pen: [Yol] = []
        for i in 0..<n { let y = -375 + (Double(i) + 0.5) * 750 / Double(n), t = V(iz(y + 1) - iz(y - 1), 2).birim, yan = V(-t.y, t.x), m = V(iz(y), y) + yan * (i % 2 == 0 ? 6 : -6)
            if [p, q].contains(where: { m.uzak($0.m) < $0.r * 1.25 || (m + V(0, 750)).uzak($0.m) < $0.r * 1.25 || (m - V(0, 750)).uzak($0.m) < $0.r * 1.25 }) { continue }
            pen.append(.elips(m, 3, 2.6)); for k in -1...1 { pen.append(.elips(m + t * (abs(Double(k)) > 0 ? 3.8 : 4.8) + yan * (Double(k) * 2.8), 1.1, 1.6, don: t.yon / derece - 90)) } }
        l += [Katman(ZF.topla(pen).tasi(V(0.8, 1)), acik.acik(0.2), opaklik: 0.4), Katman(ZF.topla(pen), g, opaklik: 0.55)]
        // süsler
        let tas = Renk(0x4A5786), od = Renk(0x5A3E4A)
        let odun = ZF.topla([18, 78, 138].map { .kutu(V(0, 5), 38, 7, kose: 3, don: $0) })
        func alev(_ s: Double) -> Yol { .egri([V(0, -26), V(5, -14), V(10, -6), V(7, 5), V(0, 8), V(-7, 5), V(-10, -5), V(-5, -11)].map { $0 * s }) }
        var ocak: [Katman] = [ZF.leke(V(0, 4), 58, 52, Renk(0xD07038), 0.42)]
        for i in 0..<9 { let a: Double = Double(i) * 0.698; ocak += ZF.tas(V.aci(a, 24) + V(0, 6), 6.4, tas, UInt64(i + 3)) }
        ocak += [Katman(.elips(V(0, 5), 19, 16), Renk(0x1A1026)), Katman(odun, od, cizgi: od.koyu(0.7), kalinlik: 1.4), ZF.leke(V(0, 5), 18, 14, Renk(0xFF7A30), 0.7)]
        let ates = Resim("kamp ateşi", [Parca(ocak),
            Parca(V(0, 6), hareket: [.cirpX(oran: 0.22, hiz: 1.7), .sallan(derece: 5, hiz: 1.1)], [Katman(alev(1), .dogrusal(V(0, -26), V(0, 8), [(0, Renk(0xC2422E, 0.7)), (0.6, Renk(0xE8772E)), (1, Renk(0xF0A040))]), isima: (Renk(0xFF7A30, 0.6), 7))]),
            Parca(V(1, 7), hareket: [.cirpY(oran: 0.3, hiz: 2.1), .sallan(derece: 7, hiz: 1.5, faz: 0.4)], [Katman(alev(0.55), .dogrusal(V(0, -14), V(0, 4), [(0, Renk(0xF6A83C)), (1, Renk(0xFFE09A))]))])])
        // çadır (üstten eğik)
        let bez = Renk(0x6E4A72), bez2 = Renk(0x4A4E86), tepe = V(0, -20), kc = [V(-42, 6), V(-22, 30), V(22, 32), V(42, 8), V(20, -14), V(-20, -15)]
        func ucg(_ a: V, _ b: V, _ d: Dolgu) -> Katman { Katman(.cokgen([tepe, a, b]), d) }
        let kapi = Yol.cokgen([V(0, 2), V(-8, 31), V(9, 31.5)]), dikme = Yol.cokgen([tepe, V(2, -32)], kapali: false), flama = Yol.cokgen([V(2, -32), V(14, -29), V(2.5, -25)])
        var iskele: [Yol] = [.cokgen(kc)]; for q in kc { iskele.append(.cokgen([tepe, q], kapali: false)) }
        var ck: [Katman] = [ZF.golge(.cokgen(kc), V(8, 8), 0.4)]
        ck.append(ucg(kc[5], kc[0], .duz(bez2.acik(0.12))))
        ck.append(ucg(kc[0], kc[1], .dogrusal(tepe, kc[0], [(0, bez.acik(0.3)), (1, bez)])))
        ck.append(ucg(kc[1], kc[2], .dogrusal(tepe, V(0, 32), [(0, bez2.acik(0.2)), (1, bez2.koyu(0.15))])))
        ck.append(ucg(kc[2], kc[3], .dogrusal(tepe, kc[3], [(0, bez), (1, bez.koyu(0.45))])))
        ck.append(ucg(kc[3], kc[4], .duz(bez2.koyu(0.45))))
        ck.append(Katman(kapi, Renk(0xC67A3C), cizgi: Renk(0x2A1830), kalinlik: 1.2, isima: (Renk(0xFF9A48, 0.5), 7)))
        ck.append(Katman(cizgi: ZF.topla(iskele), Renk(0x1E1636), 1.5))
        ck.append(Katman(cizgi: .egri([V(-36, 9), V(-18, 25), V(-8, 26)], kapali: false), Renk(0xC8A050), 1.8, opaklik: 0.6))
        ck.append(Katman(cizgi: dikme, Renk(0x9A7A5A), 2))
        ck.append(Katman(flama, Renk(0xA04844), cizgi: Renk(0x3A1830), kalinlik: 1))
        let cadir = Resim("çadır", tek: ck)
        // ay çiçeği
        let ta = Renk(0x7C9CE0), sap = Renk(0x35607A)
        let cicek = Resim("ay çiçeği", [Parca([ZF.leke(V(3, 4), 24, 18, g, 0.6), Katman(ZF.topla((0..<7).map { ZF.yaprak(Double($0) * 51 + 12, 21, 5) }), .radyal(.sifir, 22, [(0, sap.koyu(0.3)), (1, sap)]), cizgi: sap.koyu(0.65), kalinlik: 1.1)]),
            Parca(hareket: [.nefes(oran: 0.05, hiz: 0.3)], [Katman(ZF.topla((0..<6).map { let a = Double($0) * 1.047; return .egri([.sifir, V.aci(a - 0.42, 8), V.aci(a, 14), V.aci(a + 0.42, 8)]) }), .radyal(.sifir, 14, [(0, Renk(0xD8E6FF)), (0.6, ta), (1, ta.koyu(0.25))]), cizgi: Renk(0x2A3870), kalinlik: 1.2), Katman(.daire(.sifir, 3.6), Renk(0xE8C878), cizgi: Renk(0x6A5040), kalinlik: 1)]),
            Parca(hareket: [.yanip(alt: 0.25, hiz: 0.3)], isik: true, [ZF.leke(.sifir, 30, 30, Renk(0x7CA8FF), 0.34)])])
        // fener
        let pir = Renk(0x8E6A48), cam = Yol.egri([V(-9, -8), V(0, -11), V(9, -8), V(10, 8), V(0, 11), V(-10, 8)], gerginlik: 0.7)
        let fener = Resim("fener", [Parca([ZF.leke(V(0, 8), 46, 34, Renk(0xD08A40), 0.42), ZF.leke(V(3, 19), 16, 6, g, 0.7), Katman(cizgi: .egri([V(-7, -15), V(0, -29), V(7, -15)], kapali: false), pir.koyu(0.2), 2), Katman(cam, .radyal(V(0, 2), 13, [(0, Renk(0xFFE0A0)), (0.5, Renk(0xE89A48)), (1, Renk(0x9A5030))]), cizgi: pir.koyu(0.65), kalinlik: 1.2), Katman(cizgi: ZF.topla([.cokgen([V(-3.5, -10), V(-4, 10)], kapali: false), .cokgen([V(3.5, -10), V(4, 10)], kapali: false)]), pir.koyu(0.5), 1.5), Katman(ZF.topla([.cokgen([V(-10, -8), V(-6, -16), V(6, -16), V(10, -8)]), .kutu(V(0, 12), 23, 7, kose: 2)]), ZF.isikli(pir, 13), cizgi: pir.koyu(0.68), kalinlik: 1.3)]),
            Parca(hareket: [.yanip(alt: 0.4, hiz: 0.8)], isik: true, [ZF.leke(V(0, 1), 26, 26, Renk(0xFFA850), 0.3)])])
        var ruz = Zar(31)
        var r = ZF.ruzgar("ayaz", &ruz, Renk(0xC8DCFF), adet: 12, boy: (60, 160), kalin: 1.3, aci: 100, a: 0.13, tanecik: 0)
        var kar: [Yol] = []; for _ in 0..<70 { kar.append(.daire(V(ruz.ara(-187, 187), ruz.ara(-375, 375)), ruz.ara(0.6, 1.6))) }
        r.parcalar[0].katmanlar += ZF.doseme("", [Katman(ZF.topla(kar), Renk(0xE0ECFF, 0.35))]).parcalar[0].katmanlar
        return Zemin(doseme: ZF.doseme("gece", l),
                     susler: ZF.sondur([ates, ZF.kayalar("ayazlı kaya", tas, 81, 23), cadir, cicek, ZF.kaktus("gece kaktüsü", Renk(0x35607A), 1.1, cicek: Renk(0xB48CE0)), fener, ZF.kume("buz kristali", Renk(0x6488C8), 20, isik: Renk(0x78A8FF))], orta, 0.14),
                     ruzgar: r, sus: 4, golge: Renk(0x080A20), isik: Renk(0x9CBCFF))
    }

    // MARK: 8 Obsidyen Tarlası
    static func cam() -> Zemin {
        var z = Zar(83)
        let kor = Renk(0x9A3418), mor = Renk(0x33244E)
        var l = [ZF.taban(Renk(0x6E2418))]
        l += [ZF.leke(V(-70, -230), 170, 170, Renk(0xC85A24), 0.7), ZF.leke(V(110, 40), 150, 190, kor, 0.9), ZF.leke(V(-120, 190), 160, 150, Renk(0xC85A24), 0.55), ZF.leke(V(90, 330), 150, 130, kor, 0.8)]
        var n: [V] = []
        for y in 0..<10 { for x in 0..<5 {
            let kx: Double = (Double(x) - 2) * 88 + (y % 2 == 0 ? -20.0 : 24.0), ky: Double = (Double(y) + 0.5) * 75 - 375
            n.append(V(kx + z.ara(-33, 33), ky + z.ara(-28, 28)))
        } }
        func bos(_ a: Int, _ b: Int) -> Double {
            let t: Int = a * 97 + b * 13 + 5; var q = Zar(UInt64(t)); let r: Double = q.bir()
            if r < 0.45 { return 1.6 }
            return r < 0.8 ? 4 : 8
        }
        let h = ZF.hucreler(n, bosluk: bos)
        let damar = ZF.topla(ZF.hucreler(n, bosluk: { bos($0, $1) * 0.25 }).filter { $0.count > 2 }.map { .cokgen($0) })
        l.append(Katman(cizgi: damar, Renk(0xE08A3C), 1.4, opaklik: 0.28))
        let ton = [Renk(0x2A1E42), Renk(0x221A38), Renk(0x33244E), Renk(0x2B2348), Renk(0x3A2850), Renk(0x1F1A34)]
        var kenarI: [Yol] = [], kenarG: [Yol] = [], parla: [Yol] = [], cat: [Yol] = [], yuzey: [Yol] = [], koyuYuz: [Yol] = []
        for (i, c) in h.enumerated() where c.count > 2 {
            let m = c.reduce(V.sifir, +) * (1 / Double(c.count)), t = ton[z.tam(6)], a = z.ara(-1.0, 0.2), u = V.aci(a - 0.9, 52), e = z.ara(0.3, 0.55)
            l.append(Katman(.cokgen(c), .dogrusal(m + u, m - u, [(0, t.acik(0.13)), (e, t), (e + 0.02, t.koyu(0.22)), (1, t.karis(mor, 0.3))])))
            for k in c.indices { let p = c[k], q = c[(k + 1) % c.count], o = (p + q) * 0.5 - m; if o.x + o.y < -8 { kenarI.append(.cokgen([p, q], kapali: false)) } else if o.x + o.y > 8 { kenarG.append(.cokgen([p, q], kapali: false)) } }
            let ic = ZF.kucult(c, 0.66)
            if ic.count > 4 { let k = z.tam(ic.count); yuzey.append(.cokgen([c[k], c[(k + 1) % c.count], ic[(k + 1) % ic.count], ic[k]])); let j = (k + ic.count / 2) % ic.count; koyuYuz.append(.cokgen([c[j], c[(j + 1) % c.count], ic[(j + 1) % ic.count], ic[j]])) }
            if i % 2 == 0 { let w = z.ara(4, 9), d = V.aci(-0.95 + z.ara(-0.2, 0.2)), b = V(-d.y, d.x), R = 19.0; for (o, g) in [(0.0, w), (w + 3, w * 0.3)] { parla.append(.cokgen([m + d * R + b * o, m + d * R + b * (o + g), m - d * R + b * (o + g * 0.6), m - d * R + b * o])) } }
            if i % 3 == 0 { cat += ZF.catlak(&z, m, z.ara(0, 6.28), 4, 11) }
        }
        l += [Katman(ZF.topla(yuzey), Renk(0x8A78C8), opaklik: 0.13), Katman(ZF.topla(koyuYuz), Renk(0x0A0618), opaklik: 0.35), Katman(ZF.topla(parla), Renk(0xA898E8), opaklik: 0.12),
              Katman(cizgi: ZF.topla(cat), Renk(0x0A0618), 1.3, opaklik: 0.6), Katman(cizgi: ZF.topla(cat).tasi(V(-0.8, -0.8)), Renk(0x9484D0), 0.7, opaklik: 0.35),
              Katman(cizgi: ZF.topla(kenarI), Renk(0x9A88DC), 1.3, opaklik: 0.55), Katman(cizgi: ZF.topla(kenarG), Renk(0xC45630), 1.1, opaklik: 0.35)]
        l += [ZF.leke(V(-150, -50), 150, 170, Renk(0x0A0618), 0.4), ZF.leke(V(150, -280), 140, 130, Renk(0x0A0618), 0.35), ZF.leke(V(-20, 90), 130, 110, Renk(0x7A4BE0), 0.13), ZF.leke(V(40, -250), 120, 100, Renk(0x7A4BE0), 0.12)]
        l += ZF.taneler(&z, 120, Renk(0xB4A4F0, 0.4), Renk(0xE8824A, 0.35))
        // süsler
        let ob = Renk(0x3C2C60)
        var zl = Zar(12); let lv = ZF.Leke(.sifir, 27, &zl, oran: 0.22, ez: 0.8)
        let lav = Resim("lav gözü", [Parca([ZF.leke(.sifir, 56, 48, Renk(0xD8501E), 0.4), Katman(lv.yol(8), Renk(0x1E1630), cizgi: Renk(0x5A4688), kalinlik: 1.4), Katman(lv.yol(1), Renk(0x7A2418)), Katman(lv.yol(-2), .radyal(V(2, 2), 30, [(0, Renk(0xCE7630)), (0.6, Renk(0xAE441E)), (1, Renk(0x8A2A18))])), Katman(cizgi: lv.yay(3.2, 4.9, -8), Renk(0xFFC870), 1.6, opaklik: 0.5), Katman(cizgi: ZF.topla([.cokgen([V(-20, 3), V(-9, 5), V(-4, 12), V(-7, 18)], kapali: false), .cokgen([V(-9, 5), V(-3, -3), V(1, -14)], kapali: false), .cokgen([V(13, -13), V(12, -4), V(21, 2)], kapali: false)]), Renk(0x4A1A1A), 2.2, opaklik: 0.7)]),
            Parca(V(4, 5), hareket: [.nefes(oran: 0.3, hiz: 0.5), .yanip(alt: 0.25, hiz: 0.5)], [Katman(.daire(.sifir, 5.5), Renk(0xF0A048), cizgi: Renk(0xA03A1C), kalinlik: 1.2), Katman(.daire(V(-1.6, -1.8), 1.6), Renk(0xFFE0A0))])])
        // tüten baca
        let bc = Yol.egri([V(-26, 18), V(-13, -8), V(-9, -16), V(9, -16), V(13, -8), V(26, 18), V(0, 26)], gerginlik: 0.8)
        let baca = Resim("kor bacası", [Parca([ZF.golge(bc, V(7, 5), 0.4), Katman(bc, ZF.isikli(Renk(0x35284C), 24), cizgi: Renk(0x120C22), kalinlik: 1.5), Katman(cizgi: ZF.topla([.cokgen([V(-7, -10), V(-11, 2), V(-8, 9), V(-14, 19)], kapali: false), .cokgen([V(5, -10), V(7, 0), V(13, 8), V(12, 17)], kapali: false)]), Renk(0xD8602A), 1.7, opaklik: 0.8, isima: (Renk(0xFF6A20, 0.6), 4)), Katman(.elips(V(0, -16), 9.5, 4), Renk(0x8A2A18), cizgi: Renk(0x6A58A0), kalinlik: 1.6), Katman(.elips(V(0, -15.5), 6, 2.3), Renk(0xF0A048))]),
            Parca(V(0, -20), hareket: [.kay(dx: 2, dy: 7, hiz: 0.3), .yanip(alt: 0.2, hiz: 0.3)], [ZF.leke(V(0, -14), 15, 17, Renk(0x8A7AA8), 0.4), ZF.leke(V(5, -30), 12, 13, Renk(0x8A7AA8), 0.28)])])
        // cam küre
        let kure = Resim("cam küre", tek: [ZF.golge(.daire(.sifir, 20), V(7, 9), 0.45), Katman(.daire(.sifir, 20), .radyal(V(-6, -7), 28, [(0, Renk(0x7C64B4)), (0.45, Renk(0x3E2C66)), (1, Renk(0x170F2A))]), cizgi: Renk(0x100A1E), kalinlik: 1.5), Katman(cizgi: ZF.topla([.cokgen([V(4, -19), V(1, -8), V(7, -1), V(3, 9), V(8, 17)], kapali: false), .cokgen([V(7, -1), V(18, 3)], kapali: false), .cokgen([V(1, -8), V(-8, -3), V(-12, 5)], kapali: false)]), Renk(0xD8602A), 1.4, opaklik: 0.85), Katman(.elips(V(-8, -10), 5, 3, don: -40), Renk(0xCDBEF4), opaklik: 0.55), Katman(cizgi: .egri([V(-13, 12), V(0, 17), V(13, 11)], kapali: false), Renk(0x9A84E0), 1.4, opaklik: 0.5)])
        var ruz = Zar(6)
        var r = ZF.ruzgar("kül", &ruz, Renk(0xC0A8E8), adet: 12, boy: (60, 170), kalin: 1.5, aci: 95, a: 0.1, tanecik: 0)
        var kv: [Yol] = [], kul: [Yol] = []; for i in 0..<70 { let m = V(ruz.ara(-187, 187), ruz.ara(-375, 375)); if i % 3 == 0 { kv.append(.elips(m, ruz.ara(0.7, 1.5), ruz.ara(1, 2.2))) } else { kul.append(.elips(m, ruz.ara(0.8, 1.8), 0.8, don: ruz.ara(0, 180))) } }
        r.parcalar[0].katmanlar += ZF.doseme("", [Katman(ZF.topla(kul), Renk(0xB8AACC, 0.25)), Katman(ZF.topla(kv), Renk(0xFF9A50, 0.45))]).parcalar[0].katmanlar
        return Zemin(doseme: ZF.doseme("cam", l),
                     susler: ZF.sondur([ZF.kume("obsidyen", ob, 27, isik: Renk(0x7A4BE0)), lav, ZF.kayalar("volkanik kaya", Renk(0x3E3050), 91, 20), baca, ZF.agac("cam ağaç", Renk(0x5A4688), 25, 27, isik: Renk(0x9A78F0)), kure, ZF.kume("kor kristali", Renk(0x9A3E2A), 18, isik: Renk(0xFF6A30))], mor, 0.14),
                     ruzgar: r, sus: 4, golge: Renk(0x0A0618), isik: Renk(0xFF8A48))
    }

    // MARK: 9 Fırtınanın Gözü
    static func firtina() -> Zemin {
        var z = Zar(97)
        let g = Renk(0x1E1030)
        var l = [ZF.taban(Renk(0x6A3C46))]
        l += [ZF.leke(V(-140, -20), 170, 170, Renk(0xB8642E), 0.7), ZF.leke(V(150, -300), 180, 150, Renk(0xB8642E), 0.6), ZF.leke(V(160, 40), 140, 160, Renk(0x43265A), 0.75), ZF.leke(V(-130, 300), 170, 140, Renk(0x43265A), 0.7)]
        let goz: [(V, Double, Double)] = [(V(-48, -178), 1, 150), (V(66, 190), -1, 135)]
        func hiz(_ p: V) -> V {
            var v = V(0.1, 0.35)
            for (m, y, r) in goz { for k in -2...2 { let d = p - (m + V(0, Double(k) * 750)), u = d.boy, e = exp(-u * u / (r * r * 1.7)) * 2.4; let b = d.birim; v += V(-b.y, b.x) * (y * e * min(u / 14, 1)) + b * (-0.28 * e) } }
            return v.birim
        }
        // akış çizgileri: girdaba dolanan kum şeritleri
        let palet = [Renk(0xC06A30), Renk(0x54305E), Renk(0xD08A44), Renk(0x7E4250), Renk(0x3C2450), Renk(0xA85430), Renk(0x8A5470), Renk(0xB87A48)]
        var grup: [[Yol]] = Array(repeating: [], count: 24), telo: [Yol] = [], tekk: [Yol] = []
        for i in 0..<520 {
            let sut = i % 13, sat = i / 13
            var p = V(-205 + Double(sut) * 34 + z.ara(-15, 15), -375 + (Double(sat) + z.bir()) * 18.75)
            let adim = 9.0, n = 8 + z.tam(12); var h = [p]
            for _ in 0..<n { let a = hiz(p), b = hiz(p + a * (adim / 2)); p += b * adim; h.append(p) }
            let k = z.ara(4, 11), say = Double(h.count - 1)
            // renk bölgesel: komşu şeritler benzer tonda
            let yer = Int((sin(h[0].x * 0.021) + sin(ZF.per(h[0].y, 1, 0.1) * 2 + 1) + 2) * 1.9), ton = (yer + z.tam(3)) % 8
            grup[z.tam(3) * 8 + ton].append(.uzuv(h, h.indices.map { k * pow(sin(.pi * min(Double($0) / say * 0.96 + 0.02, 1)), 0.7) + 0.2 }))
            if i % 3 == 0 { telo.append(.egri(h, kapali: false)) } else if i % 3 == 1 { tekk.append(.egri(h, kapali: false)) }
        }
        for (i, y) in grup.enumerated() { let c = palet[i % 8]; l.append(Katman(ZF.topla(y), c.koyu(i < 8 ? 0.22 : (i < 16 ? 0.12 : 0.02)), cizgi: c.koyu(0.5).saydam(0.3), kalinlik: 0.8, opaklik: 0.8)) }
        l += [Katman(cizgi: ZF.topla(tekk), g, 1.1, opaklik: 0.28), Katman(cizgi: ZF.topla(telo), Renk(0xF0B878), 0.9, opaklik: 0.3)]
        // şeritleri birbirine yaklaştıran ince perde
        l.append(Katman(Yol.kutu(.sifir, 375, 750), Renk(0x643648), opaklik: 0.34))
        for (m, y, r) in goz {
            l.append(ZF.leke(m, r * 0.72, r * 0.72, g, 0.85))
            var kol: [Yol] = []
            for k in 0..<5 { kol.append(.uzuv((0...12).map { i in let t = Double(i) / 12, a = Double(k) * 1.2566 - y * t * 3.6; return m + V.aci(a, 7 + r * 0.46 * t) }, (0...12).map { 1 + 6 * sin(.pi * Double($0) / 12) })) }
            l += [Katman(ZF.topla(kol), Renk(0xB0683E), opaklik: 0.55), Katman(ZF.topla(kol).tasi(m * 0.3 + V(-1, -1.5) , olcek: V(0.7, 0.7)), Renk(0xE0A060), opaklik: 0.3), ZF.leke(m, 26, 26, Renk(0x120A20), 0.95)]
        }
        // kum altında donmuş şimşek
        var sm: [Yol] = []
        for (b, a) in [(V(140, -120), 1.9), (V(-150, 60), 0.7), (V(-40, 340), -0.5)] { sm += ZF.catlak(&z, b, a, 9, 15, dal: 0.45) }
        l += [ZF.leke(V(120, -70), 100, 90, Renk(0xA088F0), 0.3), ZF.leke(V(-110, 100), 90, 80, Renk(0xA088F0), 0.26), ZF.leke(V(0, 330), 100, 60, Renk(0xA088F0), 0.24),
              Katman(cizgi: ZF.topla(sm), Renk(0x9C84E8), 2.4, opaklik: 0.22, isima: (Renk(0xA890FF, 0.8), 9)), Katman(cizgi: ZF.topla(sm), Renk(0xDCD0F8), 0.9, opaklik: 0.28)]
        l += ZF.taneler(&z, 200, Renk(0xF0C08A, 0.4), g.saydam(0.4))
        // süsler
        let ah = Renk(0x7A4E3E), khh = ah.koyu(0.7)
        // parçalanmış gemi teknesi
        let tek = Yol.cokgen([V(-46, -4), V(-30, -22), V(0, -27), V(30, -20), V(38, -8), V(28, -4), V(34, 6), V(20, 8), V(24, 18), V(2, 23), V(-26, 18)])
        let tahta = ZF.topla([.egri([V(-40, -6), V(-10, -16), V(30, -13)], kapali: false), .egri([V(-42, -1), V(-10, -5), V(27, -4)], kapali: false), .egri([V(-38, 7), V(-10, 7), V(20, 8)], kapali: false), .egri([V(-30, 14), V(-8, 16), V(18, 14)], kapali: false)])
        let kabg = ZF.topla([(28.0, -16.0), (31, -2), (24, 12)].map { .uzuv([V($0.0 - 6, $0.1), V($0.0 + 7, $0.1 - 3), V($0.0 + 19, $0.1 + 1)], [5, 4, 1.5]) })
        let enkaz = Resim("enkaz", tek: [ZF.golge(ZF.topla([tek, kabg]), V(6, 9), 0.4), Katman(kabg, ah.acik(0.12), cizgi: khh, kalinlik: 1.2), Katman(tek, ZF.isikli(ah, 36), cizgi: khh, kalinlik: 1.5), Katman(cizgi: tahta, khh, 1.3, opaklik: 0.65), Katman(ZF.topla([.elips(V(-14, 1), 7, 6), .cokgen([V(8, -10), V(16, -12), V(14, -4), V(9, -3)])]), Renk(0x1E1024)), Katman(cizgi: .cokgen([V(-44, -5), V(-30, -20), V(0, -25), V(28, -18)], kapali: false), Renk(0xD09A6A), 1.4, opaklik: 0.6), Katman(.kutu(V(-4, -30), 5, 38, kose: 2, don: 38), ah.acik(0.05), cizgi: khh, kalinlik: 1.3), Katman(.egri([V(8, -44), V(28, -38), V(22, -30), V(30, -22), V(10, -27), V(1, -34)]), Renk(0x8E3E3A), cizgi: Renk(0x3A1424), kalinlik: 1.3), ZF.leke(V(-30, 17), 34, 12, Renk(0x9A5638), 0.95)])
        // yerden çıkan şimşek camı
        var zs = Zar(14); let sy = ZF.topla(ZF.catlak(&zs, V(0, -4), 1.4, 5, 10, dal: 0.6) + ZF.catlak(&zs, V(0, -4), 3.7, 5, 10, dal: 0.6) + ZF.catlak(&zs, V(0, -4), 5.6, 5, 10, dal: 0.6))
        let simsek = Resim("şimşek yarası", [Parca([ZF.leke(.sifir, 50, 46, g, 0.7), Katman(cizgi: sy, Renk(0x2A1840), 5), Katman(cizgi: sy, Renk(0x7E68C0), 2.2)]),
            Parca(hareket: [.yanip(alt: 0.05, hiz: 0.55)], isik: true, [ZF.leke(.sifir, 52, 46, Renk(0x8A70F0), 0.4), Katman(cizgi: sy, Renk(0xA894F0), 1.2, opaklik: 0.7, isima: (Renk(0xA890FF, 0.8), 6))])])
        // yüzen kaya
        let yuzen = Resim("yüzen kaya", [Parca([ZF.leke(V(12, 24), 32, 15, g, 0.7)]), Parca(hareket: [.kay(dx: 0, dy: 3, hiz: 0.25)], ZF.tas(.sifir, 24, Renk(0x7A4A52), 101) + [Katman(cizgi: glif(3, V(-3, -4), 1.1), Renk(0xB09AF0), 1.4, opaklik: 0.8)]), Parca(hareket: [.don(derece: 14)], ZF.tas(V(33, 0), 5, Renk(0x7A4A52), 5) + ZF.tas(V(-29, 15), 4, Renk(0x8A5A52), 6) + ZF.tas(V(-14, -31), 3.6, Renk(0x7A4A52), 7))])
        // küçük kum anaforu
        func sarm(_ r: Double, _ n: Int) -> Yol {
            var o: [Yol] = []
            for k in 0..<n {
                let a: Double = Double(k) * 6.283 / Double(n); var hat: [V] = [], kal: [Double] = []
                for i in 0...10 { let t = Double(i) / 10; hat.append(V.aci(a + t * 3.2, 3 + r * t)); kal.append(0.8 + r * 0.17 * sin(.pi * t)) }
                o.append(.uzuv(hat, kal))
            }
            return ZF.topla(o)
        }
        let anafor = Resim("anafor", [Parca([ZF.leke(V(3, 4), 38, 34, g, 0.8)]), Parca(hareket: [.don(derece: -50)], [Katman(sarm(28, 5), Renk(0xA8623C), cizgi: Renk(0x4A2438), kalinlik: 1.1, opaklik: 0.85)]), Parca(hareket: [.don(derece: -85)], [Katman(sarm(16, 4), Renk(0xD89A5C), opaklik: 0.75), Katman(.daire(.sifir, 4), g)])])
        // yırtık sancak
        let bay = Yol.egri([V(3, -40), V(18, -36), V(34, -40), V(30, -30), V(38, -21), V(20, -17), V(3, -20)], gerginlik: 0.7)
        let sancak = Resim("sancak", [Parca([ZF.golge(ZF.topla([.kutu(V(0, -8), 5, 72, kose: 2), bay]), V(11, 7), 0.3), Katman(.kutu(V(0, -8), 5, 72, kose: 2), .dogrusal(V(-3, 0), V(3, 0), [(0, ah.acik(0.3)), (1, ah.koyu(0.3))]), cizgi: khh, kalinlik: 1.3)]), Parca(V(2, -30), hareket: [.sallan(derece: 4, hiz: 0.9), .cirpX(oran: 0.1, hiz: 1.3)], [Katman(bay.tasi(V(-2, 30)), .dogrusal(V(0, -10), V(34, 12), [(0, Renk(0xB05040)), (0.5, Renk(0x8A3A3E)), (1, Renk(0x5A2440))]), cizgi: Renk(0x34142A), kalinlik: 1.4), Katman(cizgi: glif(3, V(15, 1.5), 0.85), Renk(0xD8A050), 1.4)]), Parca(ZF.tas(V(-6, 28), 11, Renk(0x7E4E48), 55) + ZF.tas(V(8, 30), 8, Renk(0x7E4E48), 56))])
        var ruz = Zar(44)
        var r = ZF.ruzgar("fırtına", &ruz, Renk(0xFFCFA0), adet: 34, boy: (110, 280), kalin: 2, aci: 62, a: 0.15, tanecik: 90)
        r.parcalar[0].katmanlar += ZF.doseme("", ZF.sis(&ruz, Renk(0x8A6AD0), adet: 4, a: 0.12)).parcalar[0].katmanlar
        return Zemin(doseme: ZF.doseme("firtina", l),
                     susler: ZF.sondur([enkaz, simsek, yuzen, ZF.kayalar("aşınmış kaya", Renk(0x84503F), 111, 22), anafor, sancak, ZF.kume("fulgurit", Renk(0x7A62B0), 20, isik: Renk(0xA890FF))], Renk(0x6A3C46), 0.14),
                     ruzgar: r, sus: 4, golge: Renk(0x1E1030), isik: Renk(0xFFB070))
    }
}
