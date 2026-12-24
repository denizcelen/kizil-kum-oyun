import Foundation

// Yerden toplanan eşyalar, sandık ve düşman mermileri.

fileprivate func nk(_ s: [Double]) -> [V] { stride(from: 0, to: s.count - 1, by: 2).map { V(s[$0], s[$0 + 1]) } }
fileprivate func kose(_ s: Double...) -> Yol { Yol.cokgen(nk(s)) }
fileprivate func yum(_ s: Double...) -> Yol { Yol.egri(nk(s)) }
fileprivate func hat(_ s: Double...) -> Yol { Yol.egri(nk(s), kapali: false) }

/// Üç tonlu hacim: ışık sol üstten, dış çizgi kendi renginin çok koyusu
fileprivate func hacim(_ y: Yol, _ r: Renk, _ k: Double = 1.4, acik: Double = 0.5, koyu: Double = 0.5) -> Katman {
    let (a, b) = y.sinir
    return Katman(y, .dogrusal(a, b, [(0, r.acik(acik)), (0.45, r), (1, r.koyu(koyu))]), cizgi: r.koyu(0.78), kalinlik: k)
}
/// Yontulmuş taş: dış ve iç çokgen arası yüzler ışığa göre tonlanır
fileprivate func yontma(_ dis: [V], _ ic: [V], _ r: Renk, _ k: Double, isima: Double = 0) -> [Katman] {
    var l = [Katman(Yol.cokgen(dis), r, cizgi: r.koyu(0.8), kalinlik: k * 2, isima: isima > 0 ? (r.acik(0.2), isima) : nil)]
    let m = dis.reduce(V.sifir, +) * (1 / Double(dis.count))
    for i in dis.indices {
        let j = (i + 1) % dis.count
        let n = ((dis[i] + dis[j]) * 0.5 - m).birim, t = -(n.x * 0.6 + n.y * 0.8)
        l.append(Katman(Yol.cokgen([dis[i], dis[j], ic[j], ic[i]]), t > 0 ? r.acik(t * 0.8) : r.koyu(-t * 0.6)))
    }
    let y = Yol.cokgen(ic), (a, b) = y.sinir
    l.append(Katman(y, .dogrusal(a, b, [(0, r.acik(0.85)), (0.5, r.acik(0.25)), (1, r)])))
    return l
}
fileprivate func cihar(_ m: V, _ b: Double, _ r: Renk = .beyaz) -> Katman { Katman(Yol.yildiz(m, b, b * 0.24, 4), r) }
/// Güçlendirme eşyasının arkasındaki yumuşak ışık
fileprivate func hale(_ r: Renk, _ b: Double) -> Parca {
    Parca(hareket: [.yanip(alt: 0.55, hiz: 0.9)], isik: true, [Katman(Yol.daire(.sifir, b), .radyal(.sifir, b, [(0, r.saydam(0.4)), (0.55, r.saydam(0.3)), (1, r.saydam(0))]))])
}

fileprivate let altinR = Renk(0xF5B52E), turkuaz = Renk(0x2FC9C4), bronz = Renk(0xB87333), kizil = Renk(0xC23B2A), deri = Renk(0x9A5A34), celik = Renk(0xC9D3DA)

enum EsyaResim {
    static func al(_ e: Esya) -> Resim { var r = esyaCiz(e); r.gorsel = "y_" + e.rawValue; return r }
    private static func esyaCiz(_ e: Esya) -> Resim {
        switch e {
        case .cevher1:
            let d = nk([0, -5, 3.9, -0.8, 0, 5, -3.9, -0.8]), i = nk([0, -2.4, 1.5, -0.6, 0, 1.6, -1.5, -0.6])
            return Resim(e.rawValue, [Parca(yontma(d, i, Renk(0x1FD6D2), 0.8, isima: 3)),
                Parca(V(-1.3, -1.8), hareket: [.yanip(alt: 0.2, hiz: 1.1)], isik: true, [cihar(.sifir, 2.4)])])
        case .cevher2:
            let d = nk([0, -6.8, 4.4, -3.4, 4.4, 3, 0, 6.8, -4.4, 3, -4.4, -3.4]), i = nk([0, -3.6, 1.9, -2, 1.9, 1.8, 0, 3.4, -1.9, 1.8, -1.9, -2])
            return Resim(e.rawValue, [Parca(yontma(d, i, Renk(0xB45CFF), 0.9, isima: 4)),
                Parca(V(-1.8, -2.8), hareket: [.yanip(alt: 0.2, hiz: 1)], isik: true, [cihar(.sifir, 3.3)])])
        case .cevher3:
            let d = nk([-4.6, -7.4, 4.6, -7.4, 8.4, -2.6, 0, 8.6, -8.4, -2.6]), i = nk([-2.6, -4.4, 2.6, -4.4, 4.2, -2, 0, 3.6, -4.2, -2])
            return Resim(e.rawValue, [hale(Renk(0xFFC93C), 14),
                Parca(yontma(d, i, Renk(0xFFB01F), 1, isima: 5)),
                Parca(V(-3.6, -4.2), hareket: [.yanip(alt: 0.15, hiz: 0.9), .nefes(oran: 0.25, hiz: 0.9)], isik: true, [cihar(.sifir, 5)]),
                Parca(V(3.8, 1.2), hareket: [.yanip(alt: 0, hiz: 0.9, faz: 0.5)], isik: true, [cihar(.sifir, 3)])])
        case .altin:
            var l = [hacim(Yol.daire(.sifir, 6), altinR, 1.2, acik: 0.6, koyu: 0.4)]
            l.append(Katman(Yol.daire(.sifir, 4.3), .dogrusal(V(-3, -3), V(3, 3), [(0, altinR.koyu(0.35)), (1, altinR.acik(0.35))])))
            l.append(Katman(Yol.yildiz(.sifir, 3.9, 2, 8), Renk(0xFFF0A8)))
            l.append(Katman(Yol.daire(.sifir, 1.3), kizil))
            l.append(Katman(cizgi: hat(-4.4, -2, -2.9, -3.9, -0.6, -4.8), .beyaz, 0.9, opaklik: 0.9))
            return Resim(e.rawValue, [Parca(l, hareket: [.cirpX(oran: 0.66, hiz: 0.8)])])
        case .hurma:
            let h = Renk(0xB4471C)
            func tane(_ m: V, _ a: Double) -> [Katman] {
                [Katman(Yol.elips(m, 3.5, 5.2, don: a), .radyal(m + V(-1.2, -2), 7, [(0, h.acik(0.5)), (0.4, h), (1, h.koyu(0.6))]), cizgi: h.koyu(0.82), kalinlik: 1.1),
                 Katman(Yol.elips(m + V(-1.2, -1.2), 0.75, 2.2, don: a + 6), Renk(0xFFE3B0), opaklik: 0.9)]
            }
            let y = Renk(0x7CC242)
            let yaprak: [Katman] = [hacim(yum(0, -3.2, -2.6, -6.6, -6.4, -6.8, -4.2, -3.8), y, 0.9), hacim(yum(0, -3.2, 2.2, -7, 6.2, -7.2, 4.2, -3.8), y, 0.9)]
            return Resim(e.rawValue, [hale(Renk(0xFF9A3C), 12), Parca(tane(V(2.7, 1.8), -18) + tane(V(-2.5, 2.2), 16) + yaprak)])
        case .matara: return matara(e.rawValue)
        case .miknatis: return miknatis(e.rawValue)
        case .bomba: return bomba(e.rawValue)
        case .kalkan: return kalkan(e.rawValue)
        case .sandik:
            return Resim(e.rawValue, [hale(Renk(0xFFD15A), 34)] + sandikParca(mucevher: turkuaz) + [
                Parca(V(-14, -13), hareket: [.yanip(alt: 0, hiz: 0.7), .nefes(oran: 0.3, hiz: 0.7)], isik: true, [cihar(.sifir, 6)]),
                Parca(V(15, 2), hareket: [.yanip(alt: 0, hiz: 0.7, faz: 0.5), .nefes(oran: 0.3, hiz: 0.7, faz: 0.5)], isik: true, [cihar(.sifir, 4.5)])])
        }
    }

    private static func matara(_ ad: String) -> Resim {
        var l: [Katman] = []
        l.append(Katman(cizgi: hat(-6.5, -4.5, -9.6, -9.5, -3, -11.6), deri.koyu(0.75), 3))
        l.append(Katman(cizgi: hat(-6.5, -4.5, -9.6, -9.5, -3, -11.6), deri.acik(0.25), 1.4))
        l.append(hacim(Yol.kutu(V(0, -8), 5.4, 5, kose: 1), altinR, 1.2))
        l.append(hacim(Yol.kutu(V(0, -10.8), 7, 3, kose: 1.4), kizil, 1.2))
        l.append(hacim(Yol.elips(V(0, 2.2), 9.6, 9), deri, 1.5, acik: 0.55, koyu: 0.6))
        l.append(Katman(cizgi: Yol.elips(V(0, 2.2), 7.4, 6.9), altinR, 1.3))
        l.append(Katman(yum(0, -3.8, 3, 0.6, 4.2, 4, 2.4, 7, 0, 7.8, -2.4, 7, -4.2, 4, -3, 0.6), .radyal(V(-1.4, 2), 8, [(0, Renk(0xD8FFFB)), (0.45, Renk(0x35D3E8)), (1, Renk(0x0B7FA8))]), cizgi: Renk(0x07405A), kalinlik: 1))
        l.append(Katman(Yol.elips(V(-1.7, 3.4), 0.8, 1.9, don: 14), .beyaz, opaklik: 0.95))
        l.append(Katman(cizgi: hat(-8, -0.6, -6.3, -3.4, -3.8, -5), Renk(0xFFE4C2), 1.1, opaklik: 0.8))
        return Resim(ad, [hale(Renk(0x39E0FF), 18), Parca(l, hareket: [.sallan(derece: 5, hiz: 0.6)])])
    }

    private static func miknatis(_ ad: String) -> Resim {
        let u = yum2([(-9, 9), (-9, -1), (-6.4, -7.6), (0, -10.4), (6.4, -7.6), (9, -1), (9, 9)], [(3.7, 9), (3.7, -0.6), (2.4, -3.8), (0, -5), (-2.4, -3.8), (-3.7, -0.6), (-3.7, 9)])
        let r = Renk(0xE8402F)
        var l = [hacim(u, r, 1.5, acik: 0.45, koyu: 0.5)]
        for s in [-1.0, 1.0] {
            l.append(hacim(Yol.kutu(V(6.35 * s, 7.4), 5.3, 5), celik, 1.3))
            l.append(Katman(Yol.kutu(V(6.35 * s, 3.9), 5.3, 1.7), altinR))
        }
        l.append(Katman(cizgi: hat(-7.3, 1.6, -7.1, -2.2, -5, -6.4, -1.4, -8.6), Renk(0xFFD3C4), 1.3, opaklik: 0.9))
        let sim: [Katman] = [Katman(cizgi: hat(-6.3, 13, -3, 15, 0, 13, 3, 15, 6.3, 13), Renk(0x8CF6FF), 1.3, isima: (turkuaz, 3)), cihar(V(0, 7), 3, Renk(0xC9FFFF))]
        return Resim(ad, [hale(Renk(0x6FD8FF), 18), Parca(l, hareket: [.sallan(derece: 6, hiz: 0.8)]), Parca(sim, hareket: [.yanip(alt: 0.1, hiz: 2)], isik: true)])
    }
    /// Köşeli uçlu kalın U
    private static func yum2(_ dis: [(Double, Double)], _ ic: [(Double, Double)]) -> Yol {
        var y = Yol.egri(dis.map { V($0.0, $0.1) }, kapali: false)
        let i = Yol.egri(ic.map { V($0.0, $0.1) }, kapali: false)
        for a in i.adimlar { if case .git(let p) = a { y.adimlar.append(.cizgi(p)) } else { y.adimlar.append(a) } }
        y.kapat(); return y
    }

    private static func bomba(_ ad: String) -> Resim {
        let g = Renk(0x5B3A6E)
        var l: [Katman] = [Katman(cizgi: hat(0, -6, 1.6, -9.4, 5.4, -9.8), Renk(0x3A2418), 3), Katman(cizgi: hat(0, -6, 1.6, -9.4, 5.4, -9.8), Renk(0xF1D9A4), 1.5)]
        l.append(Katman(Yol.daire(V(0, 2.4), 9), .radyal(V(-3, -1.4), 14, [(0, g.acik(0.5)), (0.35, g), (1, g.koyu(0.75))]), cizgi: g.koyu(0.85), kalinlik: 1.5))
        l.append(hacim(Yol.kutu(V(0, -6), 7, 3.6, kose: 1.2), altinR, 1.2))
        let bant = Yol.egri(nk([-8.9, 1, -4, 3.6, 0, 4.2, 4, 3.6, 8.9, 1, 8.4, 5.4, 4, 7.8, 0, 8.4, -4, 7.8, -8.4, 5.4]))
        l.append(hacim(bant, Renk(0xFF7A2E), 1))
        l.append(Katman(Yol.cokgen(nk([-5.6, 4.6, -3.6, 6.6, -1.8, 5.2, 0, 7.2, 1.8, 5.2, 3.6, 6.6, 5.6, 4.6]), kapali: false), nil, cizgi: Renk(0x5A1410), kalinlik: 1.2))
        l.append(Katman(Yol.elips(V(-4.2, -1.6), 1.5, 2.6, don: 35), .beyaz, opaklik: 0.75))
        let kiv: [Katman] = [Katman(Yol.yildiz(.sifir, 5, 1.9, 7), Renk(0xFF8A1E), isima: (Renk(0xFF6A00), 4)), Katman(Yol.yildiz(.sifir, 3, 1.3, 7, don: -60), Renk(0xFFF6B8))]
        return Resim(ad, [hale(Renk(0xFF7A2E), 18), Parca(l), Parca(V(6.2, -9.8), hareket: [.don(derece: 200), .nefes(oran: 0.25, hiz: 3)], kiv)])
    }

    private static func kalkan(_ ad: String) -> Resim {
        let d = Yol.egri(nk([-9.6, -8.4, -5, -8.8, 0, -11.4, 5, -8.8, 9.6, -8.4, 9.6, 0, 6.6, 6.6, 0, 11.8, -6.6, 6.6, -9.6, 0]), gerginlik: 0.7)
        let i = d.tasi(V(0, -0.1), olcek: V(0.72, 0.74))
        var l = [hacim(d, altinR, 1.5, acik: 0.55, koyu: 0.55)]
        l.append(Katman(i, .dogrusal(V(-6, -8), V(6, 8), [(0, Renk(0x7FF3EA)), (0.45, Renk(0x1FA9B5)), (1, Renk(0x0B4F6B))]), cizgi: Renk(0x5A3208), kalinlik: 1))
        l.append(Katman(Yol.cokgen(nk([0, -8.2, 6.8, -6.2, 6.6, 0, 4.4, 4.8, 0, 8.4])), Renk(0x063C58), opaklik: 0.28))
        l.append(Katman(Yol.yildiz(V(0, -0.8), 5, 2.5, 8), Renk(0xFFD65A), cizgi: Renk(0x5A3208), kalinlik: 0.8))
        l.append(Katman(Yol.daire(V(0, -0.8), 1.9), kizil.acik(0.15)))
        l.append(Katman(cizgi: hat(-8.1, -6.7, -8.2, -0.6, -5.8, 5.2), Renk(0xFFF6CF), 1, opaklik: 0.9))
        return Resim(ad, [hale(turkuaz, 18), Parca(l, hareket: [.cirpX(oran: 0.12, hiz: 0.7)])])
    }

    /// Kapalı antik sandık (46×40). Sahte sandık da aynı gövdeyi kullanır: tek ipucu mücevherin rengi.
    static func sandikParca(mucevher: Renk) -> [Parca] {
        let ahsap = Renk(0x9E3F2A)
        var g: [Katman] = []
        g.append(hacim(Yol.kutu(V(-16, 17.5), 7, 4, kose: 1.4), altinR.koyu(0.15), 1.3))
        g.append(hacim(Yol.kutu(V(16, 17.5), 7, 4, kose: 1.4), altinR.koyu(0.15), 1.3))
        g.append(hacim(kose(-20, -3, 20, -3, 18.6, 17, -18.6, 17), ahsap, 1.7, acik: 0.25, koyu: 0.6))
        for x in [-8.0, 0, 8] { g.append(Katman(cizgi: hat(x, 0, x * 0.97, 8, x * 0.94, 14), ahsap.koyu(0.55), 1)) }
        g.append(hacim(kose(-19.2, 12, 19.2, 12, 18.6, 17, -18.6, 17), altinR, 1.2))
        for s in [-1.0, 1] {
            g.append(hacim(kose(20 * s, -3, 13.4 * s, -3, 12.6 * s, 17, 18.6 * s, 17), altinR, 1.2))
            g.append(Katman(Yol.daire(V(16.4 * s, 2), 1.5), turkuaz, cizgi: Renk(0x5A2F08), kalinlik: 0.8))
            g.append(Katman(Yol.daire(V(15.7 * s, 13), 1.5), turkuaz, cizgi: Renk(0x5A2F08), kalinlik: 0.8))
        }
        var k: [Katman] = []
        let kapak = Yol.egri(nk([-19.8, -4, -19.8, -9, -17.6, -15, -11, -18.6, 0, -19.6, 11, -18.6, 17.6, -15, 19.8, -9, 19.8, -4]), gerginlik: 0.6)
        k.append(hacim(kapak, ahsap.acik(0.08), 1.7, acik: 0.4, koyu: 0.45))
        k.append(Katman(cizgi: hat(-12, -13.8, 0, -15, 12, -13.8), ahsap.koyu(0.5), 1))
        // yarım güneş arması
        for i in 0..<7 {
            let a = (-165 + Double(i) * 25) * derece
            k.append(Katman(Yol.cokgen([V(0, -6) + V.aci(a - 0.13, 6.4), V(0, -6) + V.aci(a, 11.2), V(0, -6) + V.aci(a + 0.13, 6.4)]), Renk(0xFFD25A)))
        }
        for s in [-1.0, 1] {
            k.append(hacim(Yol.egri(nk([19.8 * s, -4, 19.8 * s, -9, 17.6 * s, -15, 13.2 * s, -18, 14 * s, -10, 14.2 * s, -4]), gerginlik: 0.6), altinR, 1.2))
            k.append(Katman(Yol.daire(V(17.6 * s, -10.6), 1.5), turkuaz, cizgi: Renk(0x5A2F08), kalinlik: 0.8))
        }
        k.append(hacim(Yol.kutu(V(0, -3.4), 45, 5, kose: 1.4), altinR, 1.4))
        k.append(Katman(cizgi: hat(-20.5, -4.8, 0, -4.8, 20.5, -4.8), Renk(0xFFF3BE), 0.9))
        k.append(hacim(Yol.egri(nk([-6.4, -7.4, 0, -9.4, 6.4, -7.4, 6, 1, 0, 6.6, -6, 1]), gerginlik: 0.7), altinR.acik(0.15), 1.4))
        let m = V(0, -1.8)
        k += yontma([V(0, -5), V(3.6, -1.6), V(0, 3.8), V(-3.6, -1.6)].map { $0 + m + V(0, 0.6) }, [V(0, -2.4), V(1.6, -1.2), V(0, 1.2), V(-1.6, -1.2)].map { $0 + m + V(0, 0.6) }, mucevher, 0.7)
        return [Parca(V(0, 0), g), Parca(k)]
    }
}

enum DusmanMermiResim {
    /// Koyu çekirdek + kızgın parlak kenar + en dışta ince koyu çizgi: açık tuzda da karanlık gecede de seçilir.
    private static func tehlike(_ y: Yol, _ ic: Renk, _ kenar: Renk) -> [Katman] {
        [Katman(cizgi: y, Renk(0x24041C), 6.4, isima: (Renk(0xFF1F8F), 6)), // pembe-beyaz kenar: kırmızı-yeşil ayrımı zayıf gözde de altın/yeşil/kumdan ayrılır
         Katman(cizgi: y, kenar.karis(Renk(0xFF2E93), 0.7), 4.3),
         Katman(cizgi: y, Renk(0xFFF0F8), 2),
         Katman(y, .radyal(.sifir, 7, [(0, ic.koyu(0.1)), (0.8, ic.koyu(0.6)), (1, ic.koyu(0.75))]))]
    }
    static func al(_ m: DusmanMermi) -> Resim {
        var r = ham(m); let s = [DusmanMermi.kum, .sargi].contains(m) ? 1.14 : 1.02
        for i in r.parcalar.indices { for j in r.parcalar[i].katmanlar.indices {
            r.parcalar[i].katmanlar[j].yol = r.parcalar[i].katmanlar[j].yol.tasi(.sifir, olcek: V(s, s)); r.parcalar[i].katmanlar[j].kalinlik *= s } }
        return r
    }
    private static func ham(_ m: DusmanMermi) -> Resim {
        let kirmizi = Renk(0xFF3B2B), turuncu = Renk(0xFF6A1A), pembe = Renk(0xFF2F6E)
        switch m {
        case .kum:
            return Resim(m.rawValue, [Parca(tehlike(kose(-3.4, -3.2, 0.4, -4.4, 3.8, -2, 4.2, 1.6, 0.8, 4.4, -3.2, 3.2, -4.4, 0.2), Renk(0x7A3A12), turuncu)
                + [Katman(Yol.daire(V(-1.3, -1.2), 1.1), Renk(0xFFC27A)), Katman(Yol.daire(V(1.6, 1.3), 0.8), Renk(0xFFC27A), opaklik: 0.7)], hareket: [.don(derece: 260)])])
        case .diken:
            return Resim(m.rawValue, [Parca(tehlike(kose(0, 6.2, -2.3, -3.6, 0, -5, 2.3, -3.6), Renk(0x4A2A1A), kirmizi) + [Katman(kose(0, 4, -1, -3, 0, -3.6), Renk(0xFFB08A), opaklik: 0.8)])])
        case .zehir:
            return Resim(m.rawValue, [Parca(tehlike(yum(0, -6, 2.2, -2.2, 3.9, 1.2, 2.8, 4.2, 0, 5.2, -2.8, 4.2, -3.9, 1.2, -2.2, -2.2), Renk(0x1E4A12), pembe)
                + [Katman(Yol.daire(V(-0.9, 1.4), 1.7), Renk(0xB6FF3A)), Katman(Yol.daire(V(1.5, 3), 0.8), Renk(0xB6FF3A))], hareket: [.nefes(oran: 0.07, hiz: 2.5)])])
        case .kor:
            let k = yum(0, 5.6, -3.6, 4, -4.4, 0.6, -2.6, -2.4, -2.2, -5.4, -0.2, -3.6, 1.6, -6.6, 2.6, -2.8, 4.4, 0.6, 3.6, 4)
            return Resim(m.rawValue, [Parca(tehlike(k, Renk(0x5A0E08), turuncu) + [Katman(cizgi: hat(-2, 0.2, -0.4, 2, -0.8, 4), Renk(0xFFD23C), 1), Katman(cizgi: hat(1, -1, 1.2, 1.4, 2.6, 2.4), Renk(0xFFD23C), 0.9)], hareket: [.nefes(oran: 0.09, hiz: 4)])])
        case .buz:
            return Resim(m.rawValue, [Parca(tehlike(kose(0, 6.4, -3.4, 0.4, -2, -4.4, 0.6, -5.8, 3.2, -2.6, 2.8, 1), Renk(0x123A6E), pembe) + [Katman(kose(-0.2, 4, -2, 0.4, -0.8, -3.4, 0.2, -0.4), Renk(0x9FE4FF)), Katman(kose(1.4, -2.6, 2, 0, 1, 1.4), Renk(0x5FB4F0))])])
        case .kemik:
            let y = yum(-1.2, -2, -3, -3.2, -2.4, -5.6, 0, -4.8, 2.4, -5.6, 3, -3.2, 1.2, -2, 1.2, 2, 3, 3.2, 2.4, 5.6, 0, 4.8, -2.4, 5.6, -3, 3.2, -1.2, 2)
            return Resim(m.rawValue, [Parca(tehlike(y, Renk(0x5A3A2E), kirmizi) + [Katman(cizgi: hat(-0.2, -3.4, -0.2, 0, -0.2, 3.4), Renk(0xFFE9C8), 1.3)], hareket: [.don(derece: 420)])])
        case .simsek:
            return Resim(m.rawValue, [Parca(tehlike(kose(1.8, -6.2, -3.4, 0.6, -0.4, 0.8, -1.8, 6.4, 3.6, -0.9, 0.5, -1.2), Renk(0x3A1466), pembe) + [Katman(cizgi: Yol.cokgen(nk([0.6, -3, -1.4, -0.2, 1.4, 0, -0.4, 3]), kapali: false), Renk(0xE9C8FF), 1)], hareket: [.nefes(oran: 0.1, hiz: 5)])])
        case .sargi:
            return Resim(m.rawValue, [Parca(tehlike(Yol.elips(.sifir, 4.6, 4.2), Renk(0x4A2E22), kirmizi)
                + [Katman(cizgi: hat(-3.6, -1.4, 0, -2.6, 3.4, -1.8), Renk(0xF3DDB0), 1.4), Katman(cizgi: hat(-3.9, 1, 0, 0.2, 3.9, 0.6), Renk(0xE2C48E), 1.4), Katman(cizgi: hat(-2.8, 3, 0.4, 2.6, 3, 2.7), Renk(0xC79C64), 1.2)], hareket: [.don(derece: -300)])])
        }
    }
}
