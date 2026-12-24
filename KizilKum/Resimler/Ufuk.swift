/// Ufuk çizgisi: gök (0), uzak tepeler (1), yakın tepeler (2). (0,0) ufkun ortası; gök yukarı doğru.
enum UfukResim {
    static func al(_ b: Bolge, _ z: Zemin, _ pus: Renk, _ i: Int) -> Resim {
        let gece = b == .gece || b == .cam || b == .firtina
        if i == 0 {
            let ust = gece ? b.renk.koyu(0.82) : b.renk.karis(Renk(0x5A3A6A), 0.55).koyu(0.25)
            var l = [Katman(Yol.kutu(V(0, -31), 440, 80), .dogrusal(V(0, -72), V(0, 6), [(0, ust), (0.6, ust.karis(pus, 0.55)), (1, pus.acik(0.12))]))]
            let m = V(b.sira % 2 == 0 ? 96 : -104, -26), r = b == .gece ? 15.0 : 19, g = b == .gece ? Renk(0xDCE8FF) : b == .cam ? Renk(0xFF6A3A) : Renk(0xFFE2A0)
            l.append(Katman(Yol.daire(m, 58), .radyal(m, 58, [(0, g.saydam(0.5)), (0.4, g.saydam(0.18)), (1, g.saydam(0))])))
            l.append(Katman(Yol.daire(m, r), .radyal(m + V(-4, -5), r * 1.5, [(0, g.acik(0.6)), (1, g)])))
            if b == .gece { l.append(Katman(Yol.daire(m + V(6, -3), 13), ust.karis(pus, 0.3))) }
            if gece { var q = Zar(UInt64(b.sira) + 5); for _ in 0..<34 { l.append(Katman(Yol.daire(V(q.ara(-210, 210), q.ara(-68, -16)), q.ara(0.4, 1.1)), Renk(0xFFFFFF, q.ara(0.25, 0.9)))) } }
            return Resim("ufuk", tek: l)
        }
        var q = Zar(UInt64(b.sira * 7 + i)); let renk = i == 1 ? pus.koyu(gece ? 0.15 : 0.2) : pus.koyu(gece ? 0.4 : 0.38), boy = i == 1 ? 21.0 : 13
        var n: [V] = [V(-220, 8)]; var x = -220.0; let kose = [.kanyon, .cam, .tuz].contains(b)
        while x < 220 { let g = q.ara(kose ? 16 : 34, kose ? 34 : 62), h = q.ara(0.35, 1) * boy
            if b == .kanyon { n += [V(x + 3, -h), V(x + g * 0.8, -h)] } else if kose { n += [V(x, -h * 0.3), V(x + g / 2, -h * 1.2)] } else { n += [V(x + g / 2, -h)] }; x += g; if !kose { n.append(V(x, -h * 0.25)) } }
        n.append(V(220, 8)); let y = kose ? Yol.cokgen(n) : Yol.egri(n, gerginlik: 0.9)
        var l = [Katman(y, .dogrusal(V(0, -boy * 1.2), V(0, 6), [(0, renk.acik(0.12)), (1, pus)]), cizgi: renk.acik(0.35).saydam(0.45), kalinlik: 0.8)]
        // Bölgenin simgesi ufukta: piramit, palmiye, kaburga, sütun
        if i == 2 { for k in 0..<3 { let x = [-128.0, 34, 150][k] + q.ara(-18, 18), s = q.ara(0.8, 1.2), r = renk.koyu(0.12)
            switch b { case .kumul, .harabe, .firtina: let h = V(x, 2); l.append(Katman(Yol.cokgen([h + V(-19 * s, 0), h + V(0, -25 * s), h + V(19 * s, 0)]), r)); l.append(Katman(Yol.cokgen([h + V(0, -25 * s), h + V(19 * s, 0), h + V(5 * s, 0)]), r.koyu(0.25)))
            case .vaha: l.append(Katman(cizgi: Yol.egri([V(x, 2), V(x + 2, -9 * s), V(x + 5, -19 * s)], kapali: false), r, 2.2)); for a in stride(from: -200.0, through: 20, by: 36) { let u = V(x + 5, -19 * s); l.append(Katman(cizgi: Yol.egri([u, u + .aci(a * derece, 6), u + .aci(a * derece, 11) + V(0, 4)], kapali: false), r, 1.8)) }
            case .kemik: for j in 0..<4 { let u = V(x + Double(j) * 8, 2); l.append(Katman(cizgi: Yol.egri([u, u + V(-5, -13 * s), u + V(3, -23 * s + Double(j) * 2)], kapali: false), r.acik(0.25), 2.4)) }
            default: break } } }
        return Resim("ufuk", tek: l)
    }
}
