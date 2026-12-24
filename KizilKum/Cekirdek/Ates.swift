import Foundation

// Oyuncunun silahları: ateş etme ve mermilerin hareketi.
extension Oyun {
    func silahDeger(_ s: Silah, _ L: Int) -> SilahDeger {
        var d = Denge.silah(s, L); d.hasar *= g.hasar * (1 + Double(ayar.ustalik[s.rawValue] ?? 0) * 0.06); d.aralik /= g.atis
        if [.fuze, .cam, .hilal, .testere, .hortum, .alev, .serap].contains(s) { d.alan *= g.alan }
        if [.hortum, .ayaz, .zehir].contains(s) { d.sure *= g.sure }; return d
    }
    private var burun: V { o.konum - V(0, 24) }
    private func at(_ s: Silah, _ L: Int, _ k: V, _ aci: Double, _ d: SilahDeger, r: Double) -> Mermi {
        let m = Mermi(s, L >= 10, k, V.aci(aci - .pi / 2, d.hiz), d.hasar, r: r); m.delme = d.delme; m.alan = d.alan; if mermiler.count < 260 { mermiler.append(m) }; return m
    }

    func silahAdim(_ dt: Double) {
        let atesli = !dusmanlar.isEmpty || !tuzaklar.isEmpty
        testereler.removeAll(keepingCapacity: true)
        for d in dusmanlar { d.testereSogu -= dt }
        for (s, L) in silahlar {
            let e = L >= 10, d = silahDeger(s, L); soguma[s, default: 0] -= dt
            switch s {
            case .testere: testereAdim(d, e, dt); continue
            case .serap: serapAdim(d, e, dt, atesli); continue
            case .sahin: sahinAdim(d, L, dt, atesli); continue
            default: break
            }
            guard atesli, soguma[s]! <= 0 else { continue }
            let kez = g.ikiz > 0 && zar.sans(g.ikiz) ? 2 : 1; soguma[s] = d.aralik
            for q in 0..<kez { ates(s, L, e, d, Double(q)) }
            olay(.atis(s, e))
        }
    }
    private func ates(_ s: Silah, _ L: Int, _ e: Bool, _ d: SilahDeger, _ q: Double) {
        let b = burun + V(q * 8, q * 6), n = d.adet, orta = Double(n - 1) / 2
        switch s {
        case .gunes: for i in 0..<n { let k = Double(i) - orta; _ = at(s, L, b + V(k * 9, abs(k) * 5), k * (e ? 0.09 : 0.035), d, r: e ? 8 : 6) }
        case .sacma: for i in 0..<n { let m = at(s, L, b, (Double(i) - orta) / Double(n) * (e ? 1.25 : 0.95) + zar.ara(-0.05, 0.05), d, r: 5); m.hiz *= zar.ara(0.85, 1.1); m.sure = d.sure; m.tur = e ? 1 : 0 }
        case .fuze: for i in 0..<n { let k = Double(i) - orta, m = at(s, L, b + V(k * 12, 12), k * 0.5 + (n == 1 ? zar.isaret() * 0.3 : 0), d, r: 8); m.donus = 5.5; m.sure = 3 }
        case .simsek:
            guard let ilk = enYakin(o.konum, 330 * g.alan) else { soguma[s] = 0.15; return }
            var yol = [burun], vurulan: [DusmanV] = [], x: DusmanV? = ilk, h = d.hasar
            while let y = x, vurulan.count < n { vurulan.append(y); yol.append(y.konum); x = enYakin(y.konum, d.alan, disi: vurulan) }
            olay(.simsek(yol, Silah.simsek.renk)); var once = burun
            for y in vurulan { vur(y, h, s, yon: (y.konum - once).birim); once = y.konum; h *= 0.92; olay(.parca(.kivilcim, y.konum, 3, s.renk)); if e { olay(.simsek([V(y.konum.x + zar.ara(-20, 20), -20), y.konum], .beyaz)); for z in yakin(y.konum, 42 * g.alan) where z !== y { vur(z, d.hasar * 0.5, s) } } }
        case .alev: for i in 0..<n { let k = (Double(i) - orta) * 0.42, m = at(s, L, b, k + zar.ara(-0.13, 0.13), d, r: d.alan); m.sure = d.sure * (e ? 1.25 : 1); m.hiz *= zar.ara(0.85, 1.1) }
        case .hilal: for i in 0..<n { let k = Double(i) - orta, m = at(s, L, b, k * 0.36, d, r: d.alan); m.sure = 4; m.donus = 14 }
        case .cam: for i in 0..<n { let h = dusmanlar.isEmpty ? V(o.konum.x, 200) : kalabalik(d.alan, i), u = max(b.uzak(h), 40), m = at(s, L, b, 0, d, r: 9); m.yer = h; m.hiz = (h - b).birim * max(d.hiz, u / 0.9); m.sure = u / m.hiz.boy; m.donus = 8 }
        case .ayaz: for i in 0..<n { let k = Double(i) - orta, m = at(s, L, b + V(k * 10, 0), k * 0.13, d, r: e ? 8 : 6); m.sure = 3 }
        case .zehir: for i in 0..<n { let k = Double(i) - orta, m = at(s, L, b + V(k * 9, 0), k * 0.2, d, r: e ? 8 : 6); m.sure = 3 }
        case .hortum: for i in 0..<n { let a = alan(.hortum, b + V((Double(i) - orta) * 90, -20), r: d.alan, sure: d.sure, hasar: d.hasar); a.hiz = V(0, -d.hiz); a.evrim = e }
        case .mizrak: for i in 0..<n { let k = Double(i) - orta; _ = at(s, L, b + V(k * 26, 0), 0, d, r: d.alan + (e ? 4 : 0)) }
        case .testere, .serap, .sahin: break
        }
    }
    /// Bombanın düşeceği en kalabalık yer
    private func kalabalik(_ r: Double, _ kacinci: Int) -> V {
        var en = V(o.konum.x, 200), n = -1.0
        for _ in 0..<min(8, dusmanlar.count) { let d = zar.sec(dusmanlar); if d.gizli { continue }; let k = Double(yakin(d.konum, r).count) + (d.boss != nil ? 3 : 0) + zar.bir() * 0.5 + (kacinci > 0 ? zar.bir() * 2 : 0); if k > n { n = k; en = d.konum + d.hiz * 0.4 } }
        return V(kis(en.x, 10, Ekran.en - 10), max(en.y, 20))
    }
    private func testereAdim(_ d: SilahDeger, _ e: Bool, _ dt: Double) {
        testereAci += d.hiz * dt; let ic = e ? d.adet / 2 : d.adet
        for i in 0..<d.adet { let dis = i >= ic, n = dis ? d.adet - ic : ic, a = (dis ? -testereAci * 0.8 : testereAci) + Double(dis ? i - ic : i) * 2 * .pi / Double(n); testereler.append(o.konum + V.aci(a, dis ? d.alan * 1.6 : d.alan)) }
        for x in dusmanlar where x.testereSogu <= 0 && !x.gizli { if testereler.contains(where: { x.degiyor($0, 15) }) { x.testereSogu = d.aralik; vur(x, d.hasar, .testere); if x.boss == nil { x.it((x.konum - o.konum).birim * 70) } } }
    }
    private func serapAdim(_ d: SilahDeger, _ e: Bool, _ dt: Double, _ atesli: Bool) {
        let var_ = isinlar.filter { $0.tur == .oyuncu || $0.tur == .oyuncuEvrim }
        guard atesli else { for i in var_ { i.olu = true }; return }
        while isinlar.lazy.filter({ !$0.olu && ($0.tur == .oyuncu || $0.tur == .oyuncuEvrim) }).count < d.adet { isinlar.append(Isin(e ? .oyuncuEvrim : .oyuncu, burun, burun, en: d.alan, uyari: 0, sure: 9, hasar: 0)) }
        let vurma = soguma[.serap]! <= 0; if vurma { soguma[.serap] = d.aralik; if ritim % 3 == 0 { olay(.atis(.serap, e)) }; ritim += 1 }
        var no = 0
        for i in isinlar where !i.olu && (i.tur == .oyuncu || i.tur == .oyuncuEvrim) {
            let y = V.aci(-.pi / 2 + (Double(no) - Double(d.adet - 1) / 2) * 0.3); no += 1
            i.konum = burun; i.en = d.alan; var son = i.konum + y * 900; var hedef: DusmanV?, u = 900.0
            for x in dusmanlar where !x.gizli && !x.olu { for (m, r) in x.daireler { let f = x.konum + m - i.konum, boyuna = f.x * y.x + f.y * y.y, enine = abs(f.x * y.y - f.y * y.x); if boyuna > 0, enine < r + d.alan / 2, boyuna - r < u, x.konum.y > -20 { u = max(boyuna - r * 0.5, 4); hedef = x } } }
            if let x = hedef { son = i.konum + y * u; if vurma { x.isinBirik = min(x.isinBirik + 0.06, 1); vur(x, d.hasar * d.aralik * g.atis * (1 + x.isinBirik), .serap, son); if ritim % 2 == 0 { olay(.parca(.kivilcim, son, 1, Silah.serap.renk)) }
                if e, let z = enYakin(x.konum, 130, disi: [x]) { vur(z, d.hasar * d.aralik * 0.6, .serap, sessiz: true); if ritim % 4 == 0 { olay(.simsek([x.konum, z.konum], Silah.serap.renk)) } } } }
            i.b = son
        }
    }
    private func sahinAdim(_ d: SilahDeger, _ L: Int, _ dt: Double, _ atesli: Bool) {
        while sahinler.count < d.adet { sahinler.append(o.konum) }
        for i in 0..<sahinler.count { let k = Double(i / 2 + 1) * 34 * (i % 2 == 0 ? 1 : -1), h = o.konum + V(k, 14 + sin(zaman * 3 + Double(i)) * 6 + abs(k) * 0.2); sahinler[i] += (h - sahinler[i]) * min(1, dt * 8) }
        guard atesli, soguma[.sahin]! <= 0 else { return }; soguma[.sahin] = d.aralik; var disi: [DusmanV] = []
        for k in sahinler { guard let x = enYakin(k, 480, disi: disi) ?? enYakin(k, 480) else { continue }; if L >= 10 { disi.append(x) }
            let m = Mermi(.sahin, L >= 10, k, (x.konum + x.hiz * 0.15 - k).birim * d.hiz, d.hasar, r: 6); m.sure = 1.6; m.hedef = x; m.donus = 4; if mermiler.count < 260 { mermiler.append(m) } }
        olay(.atis(.sahin, L >= 10))
    }

    // MARK: mermi hareketi
    func mermiAdim(_ dt: Double) {
        for m in mermiler where !m.olu {
            m.yas += dt; m.sure -= dt
            switch m.silah {
            case .fuze, .sahin where m.donus > 0:
                if m.hedef == nil || m.hedef!.olu || m.hedef!.gizli { m.hedef = enYakin(m.konum, 420) }
                if let h = m.hedef { m.hiz = m.hiz.don(kis(aciFarki(m.hiz.yon, (h.konum - m.konum).yon), -m.donus * dt, m.donus * dt)) }
                if m.silah == .fuze { m.hiz = m.hiz.birim * min(m.hiz.boy + 260 * dt, 520) }; m.aci = m.hiz.yon + .pi / 2
            case .hilal:
                m.aci += m.donus * dt
                if !m.don { m.hiz *= max(0, 1 - 1.75 * dt); if m.yas > 0.72 { m.don = true; m.vurulan.removeAll() } }
                else { let f = o.konum - m.konum; m.hiz += (f.birim * 560 - m.hiz) * min(1, dt * 5); if f.boy < 26 { m.olu = true } }
            case .cam: m.aci += m.donus * dt; m.olcek = 1 + sin(kis(m.yas / max(m.yas + m.sure, 0.01), 0, 1) * .pi) * 0.7
                if m.sure <= 0 { patlat(m); continue }
            case .alev: m.r = m.alan * (0.6 + min(m.yas * 3, 1.1)); m.hiz *= max(0, 1 - 1.4 * dt)
            case .mizrak where m.evrim: for d in dusmanlar where d.boss == nil && abs(d.konum.y - m.konum.y) < 46 && abs(d.konum.x - m.konum.x) < 92 { d.itme.x += (m.konum.x - d.konum.x) * 9 * dt * 10 }
            default: break
            }
            m.konum += m.hiz * dt
            if m.sure <= 0 { m.olu = true; continue }
            if m.silah == .sacma, m.tur > 0, m.konum.x < 4 || m.konum.x > Ekran.en - 4 { m.hiz.x *= -1; m.konum.x = kis(m.konum.x, 4, Ekran.en - 4); m.aci = m.hiz.yon + .pi / 2 }
            if m.konum.y < -30 || m.konum.x < -40 || m.konum.x > Ekran.en + 40 || (m.konum.y > Ekran.boy + 40 && m.hiz.y > 0) { if m.silah != .hilal { m.olu = true; continue } }
            if m.silah == .cam { continue }
            for d in dusmanlar where !d.olu && !d.gizli && d.konum.y > -30 && d.degiyor(m.konum, m.r) {
                let k = ObjectIdentifier(d); if let t = m.vurulan[k], m.yas - t < 0.45 || m.silah != .hilal && m.silah != .mizrak { continue }; if m.silah == .mizrak, m.vurulan[k] != nil { continue }
                m.vurulan[k] = m.yas; carp(m, d); if m.olu { break }
            }
            if !m.olu { tuzakVur(m) }
        }
    }
    private func carp(_ m: Mermi, _ d: DusmanV) {
        switch m.silah {
        case .fuze: patlat(m); return
        case .ayaz: d.yavas = m.evrim ? 2.5 : 1.8 * g.sure; d.yavasOran = d.boss == nil ? 0.5 : 0.8; d.soguk += d.boss == nil ? 0.24 : 0; if d.soguk >= 1 { d.soguk = 0; d.donuk = (m.evrim ? 2.2 : 1.4) * g.sure; olay(.ses(.buz)); olay(.parca(.buzKirik, d.konum, 5, Renk(0xBFE8FF))) }
        case .zehir: d.zehir = 3.5 * g.sure; d.zehirHasar = min(d.zehirHasar + m.hasar * 0.7, m.hasar * 4.5)
        case .alev: d.yanik = 1.6 * g.sure; d.yanikHasar = max(d.yanikHasar, m.hasar * 2)
        case .mizrak: olay(.parca(.kivilcim, m.konum, 4, m.silah.renk))
        default: break
        }
        if ayar.gemi == .kor, m.silah != .alev { d.yanik = max(d.yanik, 1); d.yanikHasar = max(d.yanikHasar, m.hasar * 0.35) }
        if ayar.gemi == .engerek, m.silah != .zehir { d.zehir = max(d.zehir, 1.5); d.zehirHasar = max(d.zehirHasar, m.hasar * 0.3) }
        let yon = m.hiz.birim
        if m.silah != .alev { olay(.isabet(m.konum, yon, m.silah.renk, false)) }
        if d.boss == nil, m.silah != .alev { d.it(yon * (m.silah == .sacma ? 34 : m.silah == .mizrak ? 90 : 20)) }
        vur(d, m.hasar, m.silah, m.konum, yon: yon); if m.delme <= 0 { m.olu = true } else { m.delme -= 1 }
    }
    private func patlat(_ m: Mermi) {
        m.olu = true; olay(.patlama(m.konum, m.alan * 1.1, m.silah.renk)); if m.alan > 40 { olay(.halka(m.konum, m.alan, m.silah.renk)) }; olay(.ses(.patlamaKucuk))
        if m.silah == .cam { olay(.parca(.cam, m.konum, 7, m.silah.renk)) }
        for d in yakin(m.konum, m.alan) { let y = (d.konum - m.konum).birim; if d.boss == nil { d.it(y * 80) }; vur(d, m.hasar, m.silah, yon: y) }
        guard m.evrim, m.tur == 0 else { return }
        for i in 0..<3 {
            if m.silah == .fuze { let y = Mermi(.fuze, true, m.konum, .aci(Double(i) * 2.1 + zar.bir(), 260), m.hasar * 0.45, r: 6); y.alan = m.alan * 0.6; y.donus = 7; y.sure = 1.4; y.tur = 1; y.olcek = 0.6; if mermiler.count < 260 { mermiler.append(y) } }
            else { let h = m.konum + .aci(Double(i) * 2.1 + zar.bir(), 62), y = Mermi(.cam, true, m.konum, (h - m.konum) * 2.6, m.hasar * 0.5, r: 6); y.alan = m.alan * 0.62; y.yer = h; y.sure = 0.38; y.tur = 1; y.donus = 9; if mermiler.count < 260 { mermiler.append(y) } }
        }
    }
}
