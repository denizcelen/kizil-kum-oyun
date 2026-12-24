import Foundation

// Bölge zeminleri: 375×750 dikişsiz döşeme + süsler + rüzgâr. Oyun, döşemeyi ±187.5 × ±375 içine KIRPARAK basmalı
// (kenarı aşan biçimler ±750 kaydırılmış eşleriyle birlikte gelir; ZF.doseme bunu kendisi yapar).
enum ZeminResim {
    static func al(_ b: Bolge) -> Zemin {
        switch b {
        case .kumul: return kumul()
        case .kanyon: return kanyon()
        case .vaha: return vaha()
        case .kemik: return kemik()
        case .harabe: return harabe()
        case .tuz: return tuz()
        case .gece: return gece()
        case .cam: return cam()
        case .firtina: return firtina()
        }
    }
}

// MARK: - Zemin fırçaları
enum ZF {
    static let boy = 750.0
    static func per(_ y: Double, _ k: Double, _ f: Double) -> Double { sin(2 * .pi * (k * y / 750 + f)) }
    static func topla(_ l: [Yol]) -> Yol { var o = Yol(); for y in l { o.adimlar += y.adimlar }; return o }

    /// Yolu alt yollara ayırıp kenarı kesenlerin ±750 eşini ekler.
    private static func sarYol(_ y: Yol, _ pay: Double) -> Yol {
        var alt: [Yol] = []
        for a in y.adimlar { if case .git = a { alt.append(Yol()) }; if alt.isEmpty { alt.append(Yol()) }; alt[alt.count - 1].adimlar.append(a) }
        var o = Yol()
        for p in alt {
            let (a, b) = p.sinir
            o.adimlar += p.adimlar
            if b.y + pay > 375.01 { o.adimlar += p.tasi(V(0, -boy)).adimlar }
            if a.y - pay < -375.01 { o.adimlar += p.tasi(V(0, boy)).adimlar }
        }
        return o
    }
    static func doseme(_ ad: String, _ l: [Katman]) -> Resim {
        var o: [Katman] = []
        for k in ac(l) {
            let pay = k.kalinlik / 2 + (k.isima?.1 ?? 0) * 1.5
            var degrade = false
            if let d = k.dolgu { if case .duz = d {} else { degrade = true } }
            if !degrade { var y = k; y.yol = sarYol(k.yol, pay); o.append(y); continue }
            let (a, b) = k.yol.sinir
            o.append(k)
            if b.y + pay > 375.01 { o.append(kaydir(k, V(0, -boy))) }
            if a.y - pay < -375.01 { o.append(kaydir(k, V(0, boy))) }
        }
        return Resim(ad, tek: o)
    }
    static func kaydir(_ k: Katman, _ d: V) -> Katman {
        var y = k; y.yol = k.yol.tasi(d)
        switch k.dolgu {
        case .dogrusal(let a, let b, let l)?: y.dolgu = .dogrusal(a + d, b + d, l)
        case .radyal(let m, let r, let l)?: y.dolgu = .radyal(m + d, r, l)
        default: break
        }
        return y
    }
    static func taban(_ r: Renk) -> Katman { Katman(Yol.kutu(.sifir, 375, 750), r) }
    /// Kenarı yumuşak ışık/gölge lekesi
    static func leke(_ m: V, _ rx: Double, _ ry: Double, _ r: Renk, _ a: Double) -> Katman {
        // çembere yakınsa çember; basık elips tek degradeyle kenarda kesilir, onu `ac` halkalara böler
        let k = min(rx, ry) / max(rx, ry), R = k > 0.68 ? (rx * ry).squareRoot() : max(rx, ry), rx = k > 0.68 ? R : rx, ry = k > 0.68 ? R : ry
        return Katman(Yol.elips(m, rx, ry), .radyal(m, R, [(0, r.saydam(a)), (0.45, r.saydam(a * 0.62)), (0.78, r.saydam(a * 0.16)), (1, r.saydam(0))]))
    }
    /// Basık lekeleri iç içe saydam elipslere açar (yumuşak kenar)
    static func ac(_ l: [Katman]) -> [Katman] {
        l.flatMap { x -> [Katman] in
            guard case .radyal(let m, let R, let q)? = x.dolgu, q.count == 4, q[1].0 == 0.45, q[2].0 == 0.78 else { return [x] }
            let (a, b) = x.yol.sinir, rx = (b.x - a.x) / 2, ry = (b.y - a.y) / 2
            if abs(rx - ry) < 0.5 || R < 1 { return [x] }
            let n = 8, r = q[0].1, bir = 1 - pow(1 - min(r.a, 0.985), 1 / Double(n))
            return (0..<n).map { i in let t = 1 - Double(i) / Double(n) * 0.8; return Katman(.elips(m, rx * t, ry * t), r.saydam(bir), opaklik: x.opaklik) }
        }
    }
    /// Sol üstten ışıklı degrade
    static func isikli(_ r: Renk, _ R: Double, _ m: V = .sifir) -> Dolgu {
        .dogrusal(m + V(-R, -R) * 0.7, m + V(R, R) * 0.7, [(0, r.acik(0.26)), (0.45, r), (1, r.koyu(0.45))])
    }
    static func golge(_ y: Yol, _ d: V, _ a: Double = 0.28) -> Katman { Katman(y.tasi(d), Renk(0x140818, a)) }

    /// Kum taneleri: iki ton, iki katman
    static func taneler(_ z: inout Zar, _ n: Int, _ acik: Renk, _ koyu: Renk) -> [Katman] {
        func grup(_ z: inout Zar, _ k: Int) -> Yol {
            var l: [Yol] = []
            for _ in 0..<k {
                let m = V(z.ara(-187, 187), z.ara(-375, 375)), r = z.ara(0.4, 1.1)
                l.append(.cokgen([m + V(-r, 0), m + V(0, -r), m + V(r, 0), m + V(0, r)]))
            }
            return topla(l)
        }
        return [Katman(grup(&z, n), koyu), Katman(grup(&z, n), acik)]
    }

    struct Leke {
        var m: V, r: Double, oran: Double, ez: Double, f: [Double]
        init(_ m: V, _ r: Double, _ z: inout Zar, oran: Double = 0.2, ez: Double = 1) {
            self.m = m; self.r = r; self.oran = oran; self.ez = ez; f = (0..<4).map { _ in z.ara(0, 6.28) }
        }
        func nokta(_ a: Double, _ ek: Double = 0) -> V {
            let d = sin(2 * a + f[0]) * 0.5 + sin(3 * a + f[1]) * 0.45 + sin(5 * a + f[2]) * 0.22
            let k = r * (1 + oran * d) + ek
            return m + V(cos(a) * k, sin(a) * k * ez)
        }
        func yol(_ ek: Double = 0, n: Int = 22) -> Yol { .egri((0..<n).map { nokta(Double($0) / Double(n) * 2 * .pi, ek) }) }
        func yay(_ a: Double, _ b: Double, _ ek: Double) -> Yol { .egri((0...10).map { nokta(a + (b - a) * Double($0) / 10, ek) }, kapali: false) }
    }

    // MARK: kumul alanı
    struct Sirt {
        var y: Double, g: Double, f: [Double], egim: Double, en: Double
        func h(_ x: Double) -> Double { y + egim * x + g * (sin(x * 0.0125 + f[0]) + 0.42 * sin(x * 0.029 + f[1]) + 0.1 * sin(x * 0.071 + f[2])) }
        func w(_ x: Double) -> Double { let s = 0.5 + 0.5 * sin(x * 0.0165 + f[3]); return en * (0.12 + 0.88 * s * s) }
    }
    static let xler: [Double] = stride(from: -200.0, through: 200.0, by: 12.5).map { $0 }
    static func sirtlar(_ z: inout Zar, _ n: Int, genlik: Double, en: Double, egim: Double = 0) -> [Sirt] {
        let a = 750 / Double(n), f0 = z.ara(0, 6.28), f1 = z.ara(0, 6.28)
        return (0..<n).map { i in
            let faz = [f0 + z.ara(-0.55, 0.55), f1 + z.ara(-0.9, 0.9), z.ara(0, 6.28), z.ara(0, 6.28)]
            return Sirt(y: -375 + a * (Double(i) + 0.5) + z.ara(-0.13, 0.13) * a, g: genlik * z.ara(0.75, 1.15), f: faz, egim: egim, en: en * z.ara(0.8, 1.2))
        }
    }
    /// Güneş alan sırt, sırtın altında yumuşak gölge, rüzgâr dalgacıkları
    static func kumul(_ z: inout Zar, _ s: [Sirt], acik: Renk, orta: Renk, koyu: Renk, golge: Renk, guc: Double = 1, dalga: Int = 6) -> [Katman] {
        var l: [Katman] = [], n = s.count
        for i in 0..<n {
            var b = s[(i + 1) % n]; if i == n - 1 { b.y += 750 }
            let a = s[i], ust = xler.map { V($0, a.h($0)) }, alt = xler.reversed().map { V($0, b.h($0) + 0.6) }
            l.append(Katman(.cokgen(ust + alt), .dogrusal(V(-30, a.y - 10), V(30, b.y + 10), [(0, koyu), (0.38, orta), (0.8, orta.karis(acik, 0.55)), (1, acik)])))
        }
        for (k, o) in [(1.0, 0.13), (0.72, 0.15), (0.46, 0.17), (0.22, 0.2)] {
            l.append(Katman(topla(s.map { a in .cokgen(xler.map { V($0, a.h($0)) } + xler.reversed().map { V($0, a.h($0) + a.w($0) * k) }) }), golge.saydam(o * guc)))
        }
        // dalgacıklar: komşu iki sırt arasında, kopuk kopuk
        var ince: [Yol] = []
        for i in 0..<n {
            var b = s[(i + 1) % n]; if i == n - 1 { b.y += 750 }
            let a = s[i]
            for k in 1..<max(dalga, 2) {
                let t = Double(k) / Double(dalga) + z.ara(-0.03, 0.03); var x = z.ara(-230, -150)
                while x < 190 {
                    let u = z.ara(45, 150)
                    ince.append(.egri(stride(from: x, through: x + u, by: 15).map { V($0, karis(a.h($0), b.h($0), t) + 1.6 * sin($0 * 0.11 + Double(k))) }, kapali: false))
                    x += u + z.ara(14, 70)
                }
            }
        }
        n = ince.count
        let hepsi = topla(ince)
        l.append(Katman(cizgi: hepsi, golge, 0.9, opaklik: 0.2 * guc))
        l.append(Katman(cizgi: hepsi.tasi(V(0, -1.4)), acik, 0.8, opaklik: 0.3 * guc))
        l.append(Katman(cizgi: topla(s.map { a in .egri(xler.map { V($0, a.h($0) - 0.6) }, kapali: false) }), acik.acik(0.12), 1.3, opaklik: 0.55 * guc))
        return l
    }
    /// Renkleri zemine doğru çeker (saydamlık aynı kalır): zemin öne çıkmasın
    static func sondur(_ l: [Katman], _ c: Renk, _ t: Double) -> [Katman] {
        func k(_ r: Renk) -> Renk { r.karis(c, t).saydam(r.a) }
        func dur(_ l: [(Double, Renk)]) -> [(Double, Renk)] { l.map { ($0.0, k($0.1)) } }
        return l.map { x in
            var y = x
            switch x.dolgu {
            case .duz(let r)?: y.dolgu = .duz(k(r))
            case .dogrusal(let a, let b, let q)?: y.dolgu = .dogrusal(a, b, dur(q))
            case .radyal(let m, let r, let q)?: y.dolgu = .radyal(m, r, dur(q))
            default: break
            }
            if let z = x.cizgi { y.cizgi = k(z) }
            return y
        }
    }
    static func sondur(_ l: [Resim], _ c: Renk, _ t: Double) -> [Resim] {
        l.map { r in var y = r; y.parcalar = r.parcalar.map { p in var q = p; q.katmanlar = ac(p.isik ? p.katmanlar : sondur(p.katmanlar, c, t)); return q }; return y }
    }
    /// İki sırtı bağlayan yan sırt: sağında yumuşak gölge
    static func yanSirt(_ s: [Sirt], _ i: Int, _ x0: Double, _ x1: Double, _ en: Double, acik: Renk, golge: Renk) -> [Katman] {
        let a = s[i]; var b = s[(i + 1) % s.count]; if i == s.count - 1 { b.y += 750 }
        let n = 12, y0 = a.h(x0), y1 = b.h(x1)
        let hat: [V] = (0...n).map { k in let t = Double(k) / Double(n); return V(karis(x0, x1, t) + 13 * sin(t * 5.6), karis(y0, y1, t)) }
        var l: [Katman] = []
        for (k, o) in [(1.0, 0.1), (0.7, 0.11), (0.42, 0.13), (0.2, 0.15)] {
            let dis: [V] = hat.enumerated().map { j, p in let t = Double(j) / Double(n); return p + V(en * k * pow(sin(.pi * t), 0.8), 3 * k) }
            l.append(Katman(.egri(hat + dis.reversed(), gerginlik: 0.8), golge.saydam(o)))
        }
        l.append(Katman(.uzuv(hat.map { $0 + V(-1, 0) }, (0...n).map { 0.2 + 1.7 * sin(.pi * Double($0) / Double(n)) }), acik.acik(0.12), opaklik: 0.5))
        return l
    }
    /// Dikey giden iz: x = f(y), 750 periyotlu
    static func izler(_ f: (Double) -> Double, adim: Double, ayrik: Double, _ boyut: V) -> Yol {
        let n = Int((750 / adim / 2).rounded()) * 2, d = 750 / Double(n)
        return topla((0..<n).map { i in
            let y = -375 + (Double(i) + 0.5) * d, t = V(f(y + 1) - f(y - 1), 2).birim, s: Double = i % 2 == 0 ? 1 : -1
            return .elips(V(f(y), y) + V(-t.y, t.x) * (ayrik * s), boyut.x, boyut.y, don: t.yon / derece - 90)
        })
    }

    // MARK: Voronoi (y'de 750 periyotlu); boşluk her hücre çifti için ayrı
    static func hucreler(_ s: [V], bosluk: (Int, Int) -> Double) -> [[V]] {
        var hep: [(Int, V)] = []
        for (i, p) in s.enumerated() { for k in -1...1 { hep.append((i, p + V(0, Double(k) * 750))) } }
        return s.enumerated().map { i, p in
            var c = [V(-230, p.y - 200), V(230, p.y - 200), V(230, p.y + 200), V(-230, p.y + 200)]
            for (j, q) in hep where q != p && q.uzak(p) < 260 {
                let n = (q - p).birim, sinir = q.uzak(p) / 2 - bosluk(min(i, j), max(i, j)) / 2
                func d(_ v: V) -> Double { (v.x - p.x) * n.x + (v.y - p.y) * n.y - sinir }
                var o: [V] = []
                for k in c.indices {
                    let a = c[k], b = c[(k + 1) % c.count], da = d(a), db = d(b)
                    if da <= 0 { o.append(a) }
                    if (da < 0) != (db < 0) && da != db { o.append(a + (b - a) * (da / (da - db))) }
                }
                c = o; if c.count < 3 { break }
            }
            return c
        }
    }
    static func kucult(_ c: [V], _ k: Double) -> [V] {
        let m = c.reduce(V.sifir, +) * (1 / Double(max(c.count, 1))); return c.map { m + ($0 - m) * k }
    }
    static func catlak(_ z: inout Zar, _ bas: V, _ aci: Double, _ n: Int, _ adim: Double, dal: Double = 0.3) -> [Yol] {
        var p = bas, a = aci, l = [bas], o: [Yol] = []
        for i in 0..<n {
            a += z.ara(-0.65, 0.65); p += V.aci(a, adim * z.ara(0.6, 1.3)); l.append(p)
            if i > 0 && n > 2 && z.sans(dal) { o += catlak(&z, p, a + z.isaret() * z.ara(0.6, 1.2), n / 2, adim * 0.8, dal: 0) }
        }
        return [.cokgen(l, kapali: false)] + o
    }

    // MARK: rüzgâr
    static func ruzgar(_ ad: String, _ z: inout Zar, _ r: Renk, adet: Int, boy: (Double, Double), kalin: Double, aci: Double, a: Double, tanecik: Int = 60) -> Resim {
        var g: [[Yol]] = [[], [], []]
        for i in 0..<adet {
            let p = V(z.ara(-210, 210), z.ara(-375, 375)), u = z.ara(boy.0, boy.1), e = z.ara(-0.12, 0.12), k = kalin * z.ara(0.6, 1.3)
            let n = (0...5).map { j -> V in let t = Double(j) / 5; return p + V.aci(aci * derece + e * sin(t * 5), u * t) }
            g[i % 3].append(.uzuv(n, [0.1, k * 0.6, k, k * 0.8, k * 0.4, 0.1]))
        }
        var t: [Yol] = []
        for _ in 0..<tanecik { t.append(.elips(V(z.ara(-187, 187), z.ara(-375, 375)), z.ara(1.4, 3.2), 0.6, don: aci)) }
        return doseme(ad, [Katman(topla(g[0]), r.saydam(a)), Katman(topla(g[1]), r.saydam(a * 0.65)), Katman(topla(g[2]), r.saydam(a * 0.4)), Katman(topla(t), r.saydam(a * 1.6))])
    }
    static func sis(_ z: inout Zar, _ r: Renk, adet: Int, a: Double) -> [Katman] {
        (0..<adet).map { i in leke(V(z.ara(-170, 170), -375 + 750 * (Double(i) + z.bir()) / Double(adet)), z.ara(70, 125), z.ara(70, 125), r, a * z.ara(0.6, 1)) }
    }

    // MARK: - ortak süsler
    /// Yontulmuş kaya: gölge, gövde, ışıklı üst yüz, çatlak
    static func tas(_ m: V, _ r: Double, _ c: Renk, _ tohum: UInt64, ez: Double = 0.82) -> [Katman] {
        var z = Zar(tohum); let n = 8, b = z.ara(0, 1)
        let kok: [Double] = (0..<n).map { _ in z.ara(0.82, 1.08) }
        func halka(_ k: Double, _ d: V) -> [V] { (0..<n).map { i in let a = (Double(i) + b) / Double(n) * 2 * .pi; return m + d + V(cos(a) * r * kok[i] * k, sin(a) * r * kok[i] * k * ez) } }
        let dis = halka(1, .sifir), ust = halka(0.62, V(-r * 0.12, -r * 0.16)), g = Yol.cokgen(dis)
        var l = [golge(g, V(r * 0.22, r * 0.28), 0.3), Katman(g, isikli(c, r, m), cizgi: c.koyu(0.68), kalinlik: 1.3)]
        // yan yüzler
        var acikYuz: [Yol] = [], koyuYuz: [Yol] = []
        for i in 0..<n {
            let j = (i + 1) % n, yuz = Yol.cokgen([dis[i], dis[j], ust[j], ust[i]]), o = (dis[i] + dis[j]) * 0.5 - m
            if o.x + o.y > r * 0.5 { koyuYuz.append(yuz) } else if o.x + o.y < -r * 0.5 && i % 2 == 0 { acikYuz.append(yuz) }
        }
        l.append(Katman(topla(koyuYuz), c.koyu(0.6).saydam(0.4)))
        l.append(Katman(topla(acikYuz), c.acik(0.4).saydam(0.25)))
        l.append(Katman(.cokgen(ust), .dogrusal(m + V(-r, -r) * 0.5, m + V(r, r) * 0.4, [(0, c.acik(0.34)), (1, c.acik(0.04))])))
        l.append(Katman(cizgi: .cokgen([ust[1], m + V(-r * 0.05, r * 0.02), ust[5]], kapali: false), c.koyu(0.55), 0.9, opaklik: 0.55))
        return l
    }
    static func kayalar(_ ad: String, _ c: Renk, _ t: UInt64, _ r: Double) -> Resim {
        Resim(ad, tek: tas(V(-r * 0.35, -r * 0.2), r, c, t) + tas(V(r * 0.85, r * 0.35), r * 0.55, c.koyu(0.1), t + 1) + tas(V(-r * 0.95, r * 0.75), r * 0.32, c, t + 2) + tas(V(r * 0.2, r * 0.95), r * 0.2, c.acik(0.1), t + 3))
    }
    /// Sivri kristal
    static func kristal(_ m: V, _ u: Double, _ en: Double, _ a: Double, _ c: Renk) -> [Katman] {
        func t(_ x: Double, _ y: Double) -> V { m + V(x * en, -y * u).don(a * derece) }
        let g = Yol.cokgen([t(-0.5, 0), t(-0.5, 0.72), t(-0.05, 1), t(0.5, 0.66), t(0.5, 0), t(0, -0.1)])
        return [Katman(g, .dogrusal(t(0, 1), t(0, 0), [(0, c.acik(0.3)), (0.55, c), (1, c.koyu(0.4))]), cizgi: c.koyu(0.7), kalinlik: 1.2),
                Katman(.cokgen([t(0.08, 0.62), t(-0.05, 1), t(0.5, 0.66), t(0.5, 0), t(0, -0.1)]), c.koyu(0.75).saydam(0.38)),
                Katman(cizgi: .cokgen([t(-0.36, 0.12), t(-0.36, 0.66), t(-0.05, 0.93)], kapali: false), c.acik(0.6), 0.9, opaklik: 0.55)]
    }
    static func kume(_ ad: String, _ c: Renk, _ r: Double, isik: Renk? = nil) -> Resim {
        var l = [leke(V(r * 0.15, r * 0.25), r * 1.15, r * 0.6, Renk(0x140818), 0.5)]
        for (x, u, e, a) in [(-0.34, 0.85, 0.3, -30.0), (0.4, 0.8, 0.28, 34.0), (0.05, 1.3, 0.4, 4.0), (-0.52, 0.5, 0.24, -52.0), (0.22, 0.62, 0.26, 17.0), (-0.16, 0.56, 0.26, -13.0)] {
            l += kristal(V(x * r, r * (0.32 + (u < 0.7 ? 0.14 : 0))), u * r, e * r, a, c)
        }
        var p = [Parca(l)]
        if let i = isik { p.append(Parca([leke(.sifir, r, r * 0.8, i, 0.3)], hareket: [.yanip(alt: 0.3, hiz: 0.35)], isik: true)) }
        return Resim(ad, p)
    }
    /// Kuru ağaç / çalı
    static func dal(_ z: inout Zar, _ p: V, _ a: Double, _ u: Double, _ k: Double, _ kat: Int) -> [Yol] {
        let q = p + V.aci(a + z.ara(-0.12, 0.12), u * 0.55), s = p + V.aci(a + z.ara(-0.3, 0.3), u)
        var o: [Yol] = [.uzuv([p, q, s], [k, k * 0.8, k * 0.55])]
        if kat > 0 { o += dal(&z, s, a + z.ara(0.35, 0.8), u * 0.74, k * 0.6, kat - 1); o += dal(&z, s, a - z.ara(0.35, 0.8), u * 0.74, k * 0.6, kat - 1); if kat > 1 { o += dal(&z, q, a + z.isaret() * z.ara(0.7, 1.1), u * 0.55, k * 0.5, kat - 2) } }
        return o
    }
    static func agac(_ ad: String, _ c: Renk, _ u: Double, _ t: UInt64, isik: Renk? = nil) -> Resim {
        var z = Zar(t); let y = topla(dal(&z, V(0, u * 1.2), -.pi / 2, u, u * 0.24, 3))
        var l = [golge(y, V(u * 0.22, u * 0.18), 0.26), Katman(y, c, cizgi: c.koyu(0.65), kalinlik: 2.2), Katman(y, isikli(c, u * 1.6)), Katman(cizgi: y.tasi(V(-0.5, -0.5), olcek: V(0.99, 0.99)), c.acik(0.4), 0.5, opaklik: 0.3)]
        if let i = isik { l.append(leke(V(0, -u * 0.6), u * 1.4, u * 1.2, i, 0.16)) }
        return Resim(ad, tek: l)
    }
    static func cali(_ ad: String, _ c: Renk, _ r: Double, _ t: UInt64) -> Resim {
        var z = Zar(t); var y: [Yol] = []
        for i in 0..<9 { y += dal(&z, .sifir, Double(i) / 9 * 6.28 + z.ara(-0.2, 0.2), r * 0.46, r * 0.11, 1) }
        let g = topla(y)
        return Resim(ad, [Parca([leke(V(3, 4), r, r * 0.8, Renk(0x140818), 0.4), golge(g, V(3, 4), 0.25)]), Parca([Katman(g, c.koyu(0.6), cizgi: c.koyu(0.65), kalinlik: 1.8), Katman(g, isikli(c, r))], hareket: [.sallan(derece: 2.5, hiz: 0.3)])])
    }
    /// Boynuzlu iri kafatası, oyuncuya bakar
    static func kafatasi(_ c: Renk, _ s: Double, boynuz: Bool = true) -> [Katman] {
        func v(_ x: Double, _ y: Double) -> V { V(x * s, y * s) }
        let kh = c.koyu(0.72)
        let bas = Yol.egri([v(-10, -13), v(0, -16), v(10, -13), v(14, -4), v(9, 4), v(6.5, 15), v(3.5, 21), v(-3.5, 21), v(-6.5, 15), v(-9, 4), v(-14, -4)])
        let b = Yol.uzuv([v(10, -9), v(20, -13), v(28, -10), v(32, -1), v(29, 7)], [7 * s, 6 * s, 5 * s, 3.2 * s, 0.6 * s])
        var l: [Katman] = [golge(bas, v(4, 5), 0.3)]
        if boynuz {
            l.append(golge(topla([b, b.ayna]), v(4, 5), 0.3))
            l.append(Katman(topla([b, b.ayna]), .dogrusal(v(0, -14), v(0, 8), [(0, c.acik(0.1)), (1, c.koyu(0.45))]), cizgi: kh, kalinlik: 1.3))
        }
        l.append(Katman(bas, .dogrusal(v(-10, -14), v(8, 18), [(0, c.acik(0.3)), (0.5, c), (1, c.koyu(0.35))]), cizgi: kh, kalinlik: 1.4))
        let goz = Yol.egri([v(3, -3), v(8, -6), v(11, -2), v(7.5, 2.5), v(4, 1)]), burun = Yol.egri([v(1, 9), v(3.6, 12), v(2.4, 16), v(1, 14)])
        l.append(Katman(topla([goz, goz.ayna, burun, burun.ayna]), kh))
        l.append(Katman(cizgi: topla([.cokgen([v(0, -14), v(-0.8, -8), v(0.8, -4)], kapali: false), .cokgen([v(-3, 18), v(-3, 21)], kapali: false), .cokgen([v(0, 18), v(0, 21)], kapali: false), .cokgen([v(3, 18), v(3, 21)], kapali: false)]), kh, 0.8, opaklik: 0.6))
        return l
    }
    /// Yana açılan kaburga çiftleri. egri noktaları = omurga
    static func kaburga(_ omurga: [V], uzun: (Double) -> Double, kalin: Double, atla: Int = 1, _ c: Renk, kum: Renk, gol: V) -> [Katman] {
        var k: [Yol] = [], om: [Yol] = []
        let n = omurga.count
        for i in 0..<n {
            let t = Double(i) / Double(n - 1), d = (omurga[min(i + 1, n - 1)] - omurga[max(i - 1, 0)]).birim, yan = V(-d.y, d.x), u = uzun(t)
            if u > 4 && i % atla == 0 { for s in [-1.0, 1.0] {
                func q(_ a: Double, _ b: Double) -> V { omurga[i] + yan * (s * u * a) + d * (u * b) }
                k.append(.uzuv([q(0.03, 0), q(0.42, -0.1), q(0.82, 0.02), q(1, 0.26), q(0.96, 0.52)], [kalin * 0.8, kalin * 1.1, kalin, kalin * 0.8, kalin * 0.25]))
            } }
            om.append(.kutu(omurga[i], kalin * 2.3, kalin * 1.5, kose: kalin * 0.5, don: d.yon / derece - 90))
        }
        let K = topla(k), O = topla(om), kh = c.koyu(0.6)
        return [golge(K, gol, 0.2), golge(O, gol, 0.22), Katman(K, c, cizgi: kh, kalinlik: 1.8), Katman(cizgi: K.tasi(V(-kalin * 0.12, -kalin * 0.16)), c.acik(0.3), kalin * 0.16, opaklik: 0.45),
                Katman(O, c.karis(kum, 0.1), cizgi: kh, kalinlik: 1.6), Katman(topla(omurga.map { .elips($0 + V(-kalin * 0.2, -kalin * 0.2), kalin * 0.7, kalin * 0.32) }), c.acik(0.3), opaklik: 0.6)]
    }
    static func kup(_ c: Renk, _ desen: Renk, _ s: Double) -> [Katman] {
        func v(_ x: Double, _ y: Double) -> V { V(x * s, y * s) }
        let g = Yol.egri([v(-5, -17), v(5, -17), v(6, -12), v(14, -3), v(11, 10), v(5, 17), v(-5, 17), v(-11, 10), v(-14, -3), v(-6, -12)], gerginlik: 0.9), kh = c.koyu(0.68)
        let kulp = Yol.egri([v(6, -13), v(14, -15), v(13, -5)], kapali: false)
        let kulplar = topla([kulp, kulp.ayna])
        let arka: [Katman] = [golge(g, v(5, 6)), Katman(cizgi: kulplar, kh, 4 * s), Katman(cizgi: kulplar, c, 2 * s)]
        return arka + [Katman(g, isikli(c, 15 * s), cizgi: kh, kalinlik: 1.4),
                Katman(cizgi: topla([.egri([v(-13, -2), v(0, 2), v(13, -2)], kapali: false), .egri([v(-12, 6), v(0, 10), v(12, 6)], kapali: false)]), desen, 1.6 * s, opaklik: 0.7),
                Katman(cizgi: .cokgen((0...8).map { v(-11 + Double($0) * 2.75, $0 % 2 == 0 ? 2 : 6.5) }, kapali: false), desen, 1.2 * s, opaklik: 0.6),
                Katman(.elips(v(0, -17), 6 * s, 2.6 * s), c.koyu(0.75), cizgi: c.acik(0.15), kalinlik: 1.3 * s)]
    }
    static func kaktus(_ ad: String, _ c: Renk, _ s: Double, cicek: Renk) -> Resim {
        func v(_ x: Double, _ y: Double) -> V { V(x * s, y * s) }
        let kol = Yol.uzuv([v(3, 6), v(12, 6), v(15, 1), v(15, -9)], [6 * s, 6.5 * s, 6.5 * s, 6 * s]), kol2 = Yol.uzuv([v(-3, 0), v(-11, 0), v(-14, -5), v(-14, -13)], [6 * s, 6 * s, 6 * s, 5.5 * s]), g = Yol.kutu(v(0, -2), 11 * s, 46 * s, kose: 5.5 * s)
        let hep = topla([kol, kol2, g]), kh = c.koyu(0.68)
        let cizgi = topla([-3, 0, 3].map { .cokgen([v($0, -20), v($0, 18)], kapali: false) } + [.cokgen([v(15, -8), v(15, 1)], kapali: false), .cokgen([v(-14, -12), v(-14, -5)], kapali: false)])
        return Resim(ad, tek: [leke(v(3, 20), 17 * s, 7 * s, Renk(0x140818), 0.5), golge(hep, v(6, 5), 0.24), Katman(hep, c, cizgi: kh, kalinlik: 2.6), Katman(hep, .dogrusal(v(-16, 0), v(18, 4), [(0, c.acik(0.2)), (0.5, c), (1, c.koyu(0.4))])),
                               Katman(cizgi: cizgi, kh, 0.9, opaklik: 0.5), Katman(topla([.yildiz(v(0, -25), 5 * s, 2 * s, 6), .yildiz(v(-14, -17), 3.6 * s, 1.5 * s, 6)]), cicek, cizgi: cicek.koyu(0.6), kalinlik: 0.8)])
    }
    /// Kuşbakışı palmiye yaprağı (menteşe = gövde)
    static func yaprak(_ a: Double, _ u: Double, _ e: Double) -> Yol {
        func om(_ t: Double) -> V { V(u * t, u * 0.2 * t * t) }
        var ust: [V] = [], alt: [V] = []
        for i in 0..<9 {
            let t = 0.1 + Double(i) / 9 * 0.86, w = e * pow(sin(.pi * pow(t, 0.75)), 0.8), p = om(t)
            ust.append(p + V(u * 0.02, -w * 0.45)); ust.append(p + V(u * 0.085, -w))
            alt.append(p + V(u * 0.02, w * 0.45)); alt.append(p + V(u * 0.085, w))
        }
        return Yol.cokgen([.sifir] + ust + [om(1.06)] + alt.reversed()).tasi(.sifir, don: a)
    }
    static func palmiye(_ ad: String, _ c: Renk, _ u: Double, govde: Renk, isik: Renk? = nil) -> Resim {
        func kat(_ n: Int, _ f: Double, _ u: Double, _ c: Renk) -> [Katman] {
            let y = topla((0..<n).map { yaprak(f + Double($0) * 360 / Double(n), u, u * 0.17) })
            let d = topla((0..<n).map { i in let a = f + Double(i) * 360 / Double(n); return Yol.egri([.sifir, V(u * 0.5, u * 0.05), V(u * 0.95, u * 0.18)], kapali: false).tasi(.sifir, don: a) })
            return [Katman(y, .dogrusal(V(-u, -u) * 0.8, V(u, u) * 0.8, [(0, c.acik(0.2)), (0.5, c), (1, c.koyu(0.45))]), cizgi: c.koyu(0.7), kalinlik: 1.2), Katman(cizgi: d, c.acik(0.4), 1, opaklik: 0.45)]
        }
        let g = topla((0..<8).map { yaprak(Double($0) * 45, u, u * 0.17) })
        let hurma = topla((0..<5).map { .daire(V.aci(Double($0) * 1.256, u * 0.09), u * 0.055) })
        return Resim(ad, [Parca([golge(g, V(u * 0.24, u * 0.3), 0.3), Katman(.uzuv([V(u * 0.16, u * 0.2), .sifir], [u * 0.16, u * 0.12]), govde, cizgi: govde.koyu(0.6), kalinlik: 1.2)]),
                          Parca(kat(8, 0, u, c.koyu(0.28)), hareket: [.sallan(derece: 2.2, hiz: 0.22)]),
                          Parca(kat(6, 20, u * 0.74, c) + [Katman(hurma, isik ?? Renk(0xA5652F), cizgi: Renk(0x3A1A16), kalinlik: 1)], hareket: [.sallan(derece: 3, hiz: 0.22, faz: 0.2)])])
    }
}

// MARK: - 1 Altın Kumullar
extension ZeminResim {
    static func kumul() -> Zemin {
        var z = Zar(11)
        let acik = Renk(0xBE8942), orta = Renk(0xA06C34), koyu = Renk(0x82532F), g = Renk(0x4A2430)
        let s = ZF.sirtlar(&z, 7, genlik: 24, en: 46, egim: 0.1)
        var l = [ZF.taban(orta)] + ZF.kumul(&z, s, acik: acik, orta: orta, koyu: koyu, golge: g)
        for (i, x0, x1, e) in [(0, -130.0, -52.0, 44.0), (2, 92, 142, 38), (3, -96, -150, 40), (4, 60, 128, 46), (6, -60, -120, 42)] { l += ZF.yanSirt(s, i, x0, x1, e, acik: acik, golge: g) }
        l += [ZF.leke(V(-90, -300), 190, 130, Renk(0xFFD27A), 0.14), ZF.leke(V(120, -60), 170, 150, Renk(0xFFD27A), 0.1), ZF.leke(V(-120, 170), 170, 130, g, 0.2), ZF.leke(V(150, 320), 150, 120, g, 0.17)]
        // kervan izi: tekerlek + deve adımları
        func iz(_ y: Double) -> Double { 38 + 46 * ZF.per(y, 1, 0.1) + 17 * ZF.per(y, 2, 0.45) }
        let ys = stride(from: -375.0, through: 375.0, by: 15).map { $0 }
        for d in [-13.0, 13.0] {
            let y = Yol.egri(ys.map { V(iz($0) + d, $0) }, kapali: false)
            l += [Katman(cizgi: y, g, 2.6, opaklik: 0.22), Katman(cizgi: y.tasi(V(1.7, 0.8)), acik.acik(0.2), 0.9, opaklik: 0.4)]
        }
        let adim = ZF.izler(iz, adim: 13, ayrik: 4.2, V(2.5, 3.4)), adim2 = ZF.izler({ iz($0) - 34 + 5 * ZF.per($0, 3, 0) }, adim: 15, ayrik: 3.4, V(2.1, 3))
        l += [Katman(ZF.topla([adim, adim2]).tasi(V(0.9, 1.1)), acik.acik(0.25), opaklik: 0.5), Katman(ZF.topla([adim, adim2]), g, opaklik: 0.42)]
        l += ZF.taneler(&z, 240, acik.acik(0.3).saydam(0.5), g.saydam(0.35))
        // süsler
        let tas = Renk(0xA87443), ahsap = Renk(0x7D5133)
        let tek = Yol.daire(.sifir, 21), kol = ZF.topla((0..<8).map { i in .cokgen([V.aci(Double(i) * .pi / 4, 4), V.aci(Double(i) * .pi / 4, 21)], kapali: false) })
        let teker = Resim("tekerlek", tek: [Katman(cizgi: ZF.topla([tek, kol]).tasi(V(5, 6)), Renk(0x140818, 0.28), 5), Katman(cizgi: tek, ahsap.koyu(0.65), 7.5), Katman(cizgi: kol, ahsap.koyu(0.65), 5), Katman(cizgi: tek, ahsap, 4.6), Katman(cizgi: kol, ahsap.acik(0.1), 2.4), Katman(cizgi: Yol.daire(V(-0.7, -0.7), 22), ahsap.acik(0.4), 0.9, opaklik: 0.6), Katman(.daire(.sifir, 5.5), Renk(0xB07B3E), cizgi: ahsap.koyu(0.7), kalinlik: 1.4), ZF.leke(V(13, 16), 20, 12, orta, 1), ZF.leke(V(9, 18), 18, 9, orta, 1)])
        // kuma gömülü kilim
        let kr = Renk(0x8E3B30), tq = Renk(0x3F8280), al = Renk(0xC2914A)
        let zemin = Yol.kutu(.sifir, 54, 78, kose: 2)
        var kilim: [Katman] = [ZF.golge(zemin, V(4, 5), 0.28), Katman(cizgi: ZF.topla((0..<12).flatMap { i -> [Yol] in let x = -25 + Double(i) * 4.55; return [.cokgen([V(x, -39), V(x, -44)], kapali: false), .cokgen([V(x, 39), V(x, 44)], kapali: false)] }), al.koyu(0.2), 1.4), Katman(zemin, ZF.isikli(kr, 40), cizgi: kr.koyu(0.65), kalinlik: 1.4), Katman(cizgi: .kutu(.sifir, 46, 70), al, 1.8, opaklik: 0.75), Katman(cizgi: .kutu(.sifir, 40, 64), tq, 2.2, opaklik: 0.8)]
        for (i, y) in [-21.0, 0, 21].enumerated() { func b(_ k: Double) -> Yol { .cokgen([V(0, y - 10 * k), V(15 * k, y), V(0, y + 10 * k), V(-15 * k, y)]) }; kilim += [Katman(b(1), i == 1 ? al : tq, opaklik: 0.85), Katman(b(0.62), kr.koyu(0.35)), Katman(b(0.28), al)] }
        kilim += [Katman(.egri([V(-32, 14), V(-8, 24), V(6, 18), V(34, 34), V(32, 50), V(-32, 50)]), .dogrusal(V(0, 14), V(0, 48), [(0, orta.acik(0.15)), (0.5, orta), (1, orta.saydam(0))])), Katman(cizgi: .egri([V(-31, 14), V(-8, 24), V(6, 18), V(32, 33)], kapali: false), acik.acik(0.2), 1.1, opaklik: 0.6)]
        let deve = Resim("kafatası", tek: ZF.kafatasi(Renk(0xC9AE80), 0.95) + [ZF.leke(V(4, 22), 20, 8, orta, 0.95)])
        var ruz = Zar(3)
        return Zemin(doseme: ZF.doseme("kumul", l),
                     susler: ZF.sondur([ZF.kayalar("kumtaşı", tas, 21, 24), ZF.kaktus("kaktüs", Renk(0x6E7F45), 1.15, cicek: Renk(0xC4553F)), teker, ZF.cali("çalı", Renk(0x86613A), 24, 8), Resim("kilim", tek: kilim), deve, Resim("küp", tek: ZF.kup(Renk(0xA85F3A), Renk(0x3B2030), 1.1) + [ZF.leke(V(3, 19), 19, 7, orta, 0.95)]), ZF.kayalar("taş", tas.koyu(0.12), 45, 13)], orta, 0.14),
                     ruzgar: ZF.ruzgar("kum rüzgârı", &ruz, Renk(0xFFE2A8), adet: 26, boy: (70, 190), kalin: 1.8, aci: 74, a: 0.16),
                     sus: 5, golge: Renk(0x4A2430), isik: Renk(0xFFD27A))
    }

    // MARK: 2 Kızıl Kanyon
    static func kanyon() -> Zemin {
        var z = Zar(23)
        let dip = Renk(0x7A3B2E), g = Renk(0x2B0E1C)
        var l = [ZF.taban(dip)]
        l += [ZF.leke(V(-20, -230), 150, 170, Renk(0xB86444), 0.35), ZF.leke(V(30, 60), 140, 160, Renk(0xB86444), 0.3), ZF.leke(V(-10, 300), 150, 120, Renk(0x4E1F28), 0.35)]
        // kuru nehir yatağı
        func nehir(_ y: Double) -> Double { 26 * ZF.per(y, 1, 0.3) + 12 * ZF.per(y, 3, 0.7) }
        let ys = stride(from: -375.0, through: 375.0, by: 10).map { $0 }
        func serit(_ e: Double) -> Yol { .cokgen(ys.map { V(nehir($0) - e * (1 + 0.25 * ZF.per($0, 2, 0.2)), $0) } + ys.reversed().map { V(nehir($0) + e * (1 + 0.25 * ZF.per($0, 3, 0.5)), $0) }) }
        l += [Katman(serit(46), g.saydam(0.14)), Katman(serit(41), Renk(0x96523A)), Katman(serit(28), Renk(0xA4603F), opaklik: 0.7), Katman(serit(13), Renk(0xB06C46), opaklik: 0.55)]
        l.append(Katman(cizgi: ZF.topla([-34.0, -23, -17, -6, 5, 16, 24, 33].map { d in .egri(ys.map { V(nehir($0) + d * (1 + 0.22 * ZF.per($0, 2, 0.3 + d * 0.01)), $0) }, kapali: false) }), g, 0.9, opaklik: 0.2))
        // zemin çatlakları
        var c: [Yol] = []; for _ in 0..<16 { c += ZF.catlak(&z, V(z.ara(-90, 90), z.ara(-375, 375)), z.ara(0, 6.28), 5, 12) }
        l += [Katman(cizgi: ZF.topla(c).tasi(V(0.8, 1)), Renk(0xC98058), 0.9, opaklik: 0.3), Katman(cizgi: ZF.topla(c), g, 1.1, opaklik: 0.4)]
        // iki yanda basamak basamak kaya katmanları (içten dışa yükselir)
        let ton: [UInt32] = [0x8B4030, 0xA35238, 0x94422F, 0xB5653F, 0x9E4A34, 0xBE7146, 0xA65638]
        for s in [-1.0, 1.0] {
            let f1 = z.bir(), f2 = z.bir(), f3 = z.bir()
            let n = 75, puruz: [Double] = (0..<n).map { _ in z.ara(-1, 1) }
            for j in 0..<7 {
                let derin = [94.0, 84, 64, 56, 36, 26, 9][j], kay = Double(j) * 0.022
                let kendi: [Double] = (0..<n).map { _ in z.ara(-2.6, 2.6) }
                func x(_ i: Int) -> V {
                    let y = -375 + Double(i) * 10, k = i % n
                    let d = derin + 17 * ZF.per(y, 1, f1 + kay) + 13 * ZF.per(y, 2, f2 - kay) + 6 * ZF.per(y, 5, f3 + kay) + puruz[k] * 3.6 + kendi[k]
                    return V(s * (187.5 - max(d, -20)), y)
                }
                let kenar = (0...n).map(x), kt = Renk(ton[j]), dis = [V(s * 215, 375), V(s * 215, -375)]
                func govde(_ d: Double) -> Yol { .cokgen(kenar.map { $0 + V(d, 0) } + dis) }
                if s < 0 { l += [Katman(govde(13 - Double(j)), g.saydam(0.16)), Katman(govde(6), g.saydam(0.26))] } else { l.append(Katman(govde(-3.5), g.saydam(0.3))) }
                l.append(Katman(govde(0), .dogrusal(V(s * 187, 0), V(s * 90, 0), s < 0 ? [(0, kt.koyu(0.12)), (1, kt.acik(0.05))] : [(0, kt.koyu(0.22)), (1, kt.koyu(0.04))])))
                l.append(Katman(cizgi: .cokgen(kenar.map { $0 + V(s * 0.8, 0) }, kapali: false), kt.acik(0.3), s < 0 ? 1 : 1.3, opaklik: s < 0 ? 0.25 : 0.38))
            }
        }
        l += ZF.taneler(&z, 200, Renk(0xE09A6A, 0.35), g.saydam(0.4))
        // ortada küçük mesa
        for (m, r) in [(V(-52, -120), 30.0), (V(58, 222), 24.0)] {
            let b = ZF.Leke(m, r, &z, oran: 0.22, ez: 0.8)
            l += [Katman(b.yol(1).tasi(V(8, 9)), g.saydam(0.3)), Katman(b.yol(1).tasi(V(4, 4)), g.saydam(0.35))]
            for (i, e) in [0.0, -6, -12, -17].enumerated() { l.append(Katman(b.yol(e).tasi(V(-Double(i) * 0.8, -Double(i) * 1.1)), Renk(ton[i + 1]).koyu(0.05), cizgi: Renk(ton[i + 1]).acik(0.22), kalinlik: 0.9)) }
        }
        let tas = Renk(0x9C4C36)
        // yuva
        var zy = Zar(9); let cop = ZF.topla((0..<34).map { _ in let a = zy.ara(0, 6.28), r = zy.ara(13, 20), p = V.aci(a, r), t = V.aci(a + 1.57 + zy.ara(-0.4, 0.4), 9); return .cokgen([p - t, p + t], kapali: false) })
        let yum = [V(-5, -2), V(5, -3), V(0, 5)]
        let yuva = Resim("yuva", tek: [ZF.leke(V(4, 5), 30, 27, g, 0.55), Katman(.daire(.sifir, 18), Renk(0x4A2A22)), Katman(cizgi: cop, Renk(0x3A1C1C), 3.4), Katman(cizgi: cop, Renk(0x96683F), 1.8), Katman(cizgi: cop.tasi(V(-0.6, -0.6)), Renk(0xC49A62), 0.6, opaklik: 0.6)] + yum.map { Katman(.elips($0, 4.6, 6, don: $0.x * 4), .radyal($0 + V(-1.5, -2), 7, [(0, Renk(0xD6C09A)), (1, Renk(0x7F6A5A))]), cizgi: Renk(0x3A2424), kalinlik: 1.1) })
        // kaya kemer (üstten eğik)
        let kd = [V(-54, 34), V(-56, 12), V(-47, -12), V(-30, -30), V(-6, -37), V(20, -32), V(42, -17), V(53, 6), V(55, 33)], ki = [V(33, 35), V(30, 13), V(21, -4), V(2, -12), V(-16, -7), V(-27, 9), V(-30, 36)]
        let kem = Yol.cokgen(kd + ki)
        func ara(_ t: Double) -> Yol { .cokgen((0..<7).map { i in ki[6 - i] * (1 - t) + kd[[0, 1, 2, 4, 6, 7, 8][i]] * t }, kapali: false) }
        let kemer = Resim("kemer", tek: [ZF.golge(kem, V(11, 14), 0.3), Katman(kem, .dogrusal(V(-30, -40), V(26, 36), [(0, tas.acik(0.22)), (0.5, tas), (1, tas.koyu(0.5))]), cizgi: tas.koyu(0.7), kalinlik: 1.5),
            Katman(.cokgen([V(-47, -12), V(-30, -30), V(-6, -37), V(20, -32), V(11, -24), V(-7, -27), V(-24, -20), V(-37, -6)]), tas.acik(0.4), opaklik: 0.45), Katman(cizgi: ZF.topla([ara(0.3), ara(0.62)]), g, 1.2, opaklik: 0.4), Katman(cizgi: ZF.topla([.cokgen([V(-6, -37), V(-2, -24), V(-5, -11)], kapali: false), .cokgen([V(42, -17), V(34, -8), V(28, 6)], kapali: false)]), g, 1.2, opaklik: 0.55)])
        var ruz = Zar(8)
        return Zemin(doseme: ZF.doseme("kanyon", l),
                     susler: ZF.sondur([ZF.kayalar("kızıl kaya", tas, 31, 26), ZF.agac("kuru ağaç", Renk(0x6B4438), 26, 14), kemer, ZF.kayalar("moloz", Renk(0xB26744), 52, 15), yuva, ZF.kume("bakır kristal", Renk(0x4C8A80), 22), ZF.cali("diken çalı", Renk(0x7C5240), 20, 33)], dip, 0.12),
                     ruzgar: ZF.ruzgar("kızıl toz", &ruz, Renk(0xFFB48A), adet: 22, boy: (90, 230), kalin: 1.6, aci: 87, a: 0.13),
                     sus: 4, golge: Renk(0x2B0E1C), isik: Renk(0xFF9A66))
    }

    // MARK: 3 Zehirli Vaha
    static func vaha() -> Zemin {
        var z = Zar(37)
        let kum = Renk(0x7C7446), g = Renk(0x122420), ot = Renk(0x4A6A3C)
        let s = ZF.sirtlar(&z, 6, genlik: 18, en: 34, egim: -0.06)
        var l = [ZF.taban(kum)] + ZF.kumul(&z, s, acik: Renk(0x958A52), orta: Renk(0x7C7446), koyu: Renk(0x656240), golge: g, guc: 0.7, dalga: 5)
        let gol = [ZF.Leke(V(-118, -168), 84, &z, oran: 0.24, ez: 1.12), ZF.Leke(V(126, 98), 92, &z, oran: 0.22, ez: 1.2), ZF.Leke(V(-92, 268), 50, &z, oran: 0.26), ZF.Leke(V(104, -330), 44, &z, oran: 0.24)]
        for p in gol { l.append(ZF.leke(p.m, p.r * 1.9, p.r * 2, Renk(0x2F5A3E), 0.6)) }
        l.append(ZF.leke(V(0, -20), 120, 90, Renk(0xC9B565), 0.22))
        // çim öbekleri
        var kotu: [Yol] = [], iyi: [Yol] = []
        for i in 0..<110 {
            let p = gol[i % 4], a = z.ara(0, 6.28), m = p.nokta(a, z.ara(9, 46)), u = z.ara(5, 11)
            for k in -2...2 { let y = Yol.uzuv([m + V(Double(k) * 1.3, 0), m + V(Double(k) * 2.2, -u * 0.6), m + V(Double(k) * 3.6, -u + abs(Double(k)) * 1.6)], [1.8, 1.4, 0.3]); if (i + k) % 2 == 0 { iyi.append(y) } else { kotu.append(y) } }
        }
        l += [Katman(ZF.topla(kotu), Renk(0x2C4A34), opaklik: 0.85), Katman(ZF.topla(iyi), ot.acik(0.12), opaklik: 0.85)]
        let zehir = Renk(0x9FD26A), su = Renk(0x287A72), der = Renk(0x0F4A52)
        for p in gol {
            l += [Katman(p.yol(13), Renk(0x39422C), opaklik: 0.55), Katman(p.yol(7), Renk(0x2A3426), opaklik: 0.75), Katman(p.yol(2.5), zehir.koyu(0.2), opaklik: 0.75),
                  Katman(p.yol(0), .radyal(p.m + V(p.r * 0.15, p.r * 0.2), p.r * 1.25, [(0, der), (0.5, Renk(0x1C6B6A)), (0.85, su), (1, Renk(0x43907A))])),
                  Katman(cizgi: ZF.topla([p.yay(3.4, 5.0, -9), p.yay(3.7, 4.6, -16)]), Renk(0xC8F2C8), 1.8, opaklik: 0.3),
                  Katman(cizgi: ZF.topla([p.yay(0.2, 1.6, -11), p.yay(5.6, 6.3, -20), p.yay(2.1, 2.9, -24)]), Renk(0x8FE0B8), 1.1, opaklik: 0.32)]
        }
        // yağ gibi zehir desenleri, köpük, nilüfer
        var kop: [Yol] = [], ber: [Yol] = [], nilu: [Yol] = [], dil: [Yol] = []
        for p in gol {
            for _ in 0..<Int(p.r / 4) { let r = z.ara(1.4, 4), q = p.nokta(z.ara(0, 6.28), -z.ara(8, p.r * 0.7)); kop.append(.daire(q, r)); ber.append(.daire(q + V(-r * 0.3, -r * 0.35), r * 0.3)) }
            for _ in 0..<Int(p.r / 20) { let r = z.ara(6, 10), a = z.ara(0, 6.28), q = p.nokta(z.ara(0, 6.28), -z.ara(16, 26)); 
                let cember: [V] = (0...14).map { (i: Int) -> V in q + V.aci(a + 0.35 + Double(i) * 0.4, r) }
                nilu.append(.cokgen([q] + cember)); dil.append(ZF.topla((0..<4).map { .cokgen([q, q + V.aci(a + 1 + Double($0) * 1.35, r * 0.8)], kapali: false) })) }
        }
        l += [Katman(ZF.topla(kop), zehir.saydam(0.28), cizgi: zehir.saydam(0.55), kalinlik: 0.8), Katman(ZF.topla(ber), Renk(0xEAFFD0, 0.55)),
              Katman(ZF.topla(nilu).tasi(V(1.5, 2)), Renk(0x0A2A2C, 0.4)), Katman(ZF.topla(nilu), Renk(0x4F7F45), cizgi: Renk(0x24452F), kalinlik: 1), Katman(cizgi: ZF.topla(dil), Renk(0x8DB56A), 0.8, opaklik: 0.5)]
        l += ZF.taneler(&z, 150, Renk(0xC9BC7A, 0.35), g.saydam(0.4))
        // süsler
        func saz() -> Resim {
            var zs = Zar(6); var y: [Yol] = [], bas: [Yol] = []
            for i in 0..<11 { let x = -14 + Double(i) * 2.8, u = zs.ara(24, 44), e = x * 0.5; y.append(.uzuv([V(x, 16), V(x + e * 0.4, 16 - u * 0.5), V(x + e, 16 - u)], [2.8, 2.2, 0.8])); if i % 3 == 1 { bas.append(.elips(V(x + e, 14 - u), 2.3, 6, don: x)) } }
            return Resim("sazlık", [Parca([ZF.leke(V(3, 17), 28, 10, g, 0.55)]), Parca(V(0, 16), hareket: [.sallan(derece: 3, hiz: 0.25)], [Katman(ZF.topla(y).tasi(V(0, -16)), ot, cizgi: ot.koyu(0.65), kalinlik: 1.6), Katman(ZF.topla(y).tasi(V(0, -16)), .dogrusal(V(0, -44), V(0, 0), [(0, Renk(0x93AA5C)), (1, ot.koyu(0.2))])), Katman(ZF.topla(bas).tasi(V(0, -16)), Renk(0x7A4C34), cizgi: Renk(0x35201E), kalinlik: 1)])])
        }
        func mantar(_ m: V, _ r: Double) -> [Katman] {
            let sap = Renk(0xA9A07A), c = Renk(0x7E4A86), ust = Yol.egri([m + V(-r, 0), m + V(-r * 0.75, -r * 0.6), m + V(0, -r * 0.9), m + V(r * 0.75, -r * 0.6), m + V(r, 0), m + V(0, r * 0.28)])
            return [ZF.golge(ust, V(r * 0.35, r * 1.0), 0.28), Katman(.uzuv([m, m + V(r * 0.05, r * 1.1)], [r * 0.5, r * 0.65]), sap, cizgi: sap.koyu(0.65), kalinlik: 1.1), Katman(ust, ZF.isikli(c, r, m + V(0, -r * 0.3)), cizgi: c.koyu(0.65), kalinlik: 1.3), Katman(ZF.topla([.elips(m + V(-r * 0.4, -r * 0.4), r * 0.17, r * 0.13), .elips(m + V(r * 0.15, -r * 0.58), r * 0.2, r * 0.13), .elips(m + V(r * 0.52, -r * 0.2), r * 0.15, r * 0.13), .elips(m + V(-r * 0.05, -r * 0.1), r * 0.15, r * 0.1)]), Renk(0xBFD98A), opaklik: 0.85)]
        }
        var zb = Zar(77); let bir = ZF.Leke(.sifir, 28, &zb, oran: 0.2, ez: 0.8)
        let kabar = Resim("zehir gözü", [Parca([Katman(bir.yol(7), Renk(0x2A3426), opaklik: 0.7), Katman(bir.yol(2), zehir.koyu(0.25)), Katman(bir.yol(0), .radyal(V(2, 3), 32, [(0, Renk(0x2E6B3A)), (0.7, Renk(0x5E9A4A)), (1, Renk(0x8DBB5A))]), cizgi: Renk(0x20402C), kalinlik: 1)]),
            Parca(V(-7, -3), hareket: [.nefes(oran: 0.3, hiz: 0.45), .yanip(alt: 0.35, hiz: 0.45)], [Katman(.daire(.sifir, 6), zehir.saydam(0.5), cizgi: Renk(0xD8F2A0, 0.8), kalinlik: 1), Katman(.daire(V(-2, -2), 1.6), Renk(0xF0FFD8, 0.8))]),
            Parca(V(10, 5), hareket: [.nefes(oran: 0.35, hiz: 0.6, faz: 0.4), .yanip(alt: 0.3, hiz: 0.6, faz: 0.4)], [Katman(.daire(.sifir, 4), zehir.saydam(0.5), cizgi: Renk(0xD8F2A0, 0.8), kalinlik: 0.9)])])
        let kb = Renk(0xB9B48C), kil = ZF.topla((0..<7).flatMap { i -> [Yol] in let x = -12 + Double(i) * 5, h = 10 * sin(Double(i + 2) / 9 * .pi); return [.egri([V(x, 0), V(x + 1.5, -h * 0.6), V(x + 4, -h)], kapali: false), .egri([V(x, 0), V(x + 1.5, h * 0.6), V(x + 4, h)], kapali: false)] } + [.cokgen([V(-16, 0), V(26, 0)], kapali: false), .cokgen([V(26, 0), V(35, -8)], kapali: false), .cokgen([V(26, 0), V(35, 8)], kapali: false)])
        let kafa = Yol.egri([V(-31, 0), V(-23, -8), V(-14, -6), V(-13, 0), V(-14, 6), V(-23, 8)])
        let balik = Resim("balık kılçığı", tek: [Katman(cizgi: kil.tasi(V(3, 4)), g.saydam(0.4), 3), Katman(cizgi: kil, kb.koyu(0.65), 4), Katman(cizgi: kil, kb, 2), ZF.golge(kafa, V(3, 4)), Katman(kafa, ZF.isikli(kb, 12, V(-22, 0)), cizgi: kb.koyu(0.65), kalinlik: 1.2), Katman(.daire(V(-22, -2), 2.2), kb.koyu(0.75))])
        var ruz = Zar(4)
        var ruzgar = ZF.ruzgar("zehir sisi", &ruz, Renk(0xD6F0B0), adet: 12, boy: (60, 130), kalin: 1.4, aci: 80, a: 0.1, tanecik: 40)
        ruzgar.parcalar[0].katmanlar += ZF.doseme("", ZF.sis(&ruz, Renk(0xA8E07A), adet: 7, a: 0.1)).parcalar[0].katmanlar
        return Zemin(doseme: ZF.doseme("vaha", l),
                     susler: ZF.sondur([ZF.palmiye("palmiye", Renk(0x5C8242), 56, govde: Renk(0x7A5A3A)), saz(), ZF.kayalar("yosunlu kaya", Renk(0x6E7A55), 61, 21), ZF.palmiye("genç palmiye", Renk(0x6F9148), 36, govde: Renk(0x7A5A3A), isik: Renk(0x8E4C8E)), Resim("mantar", tek: mantar(V(-9, -4), 14) + mantar(V(12, 6), 10) + mantar(V(-2, 15), 7)), kabar, balik], kum, 0.1),
                     ruzgar: ruzgar, sus: 5, golge: Renk(0x0E2622), isik: Renk(0xA8E07A))
    }

    // MARK: 4 Kemik Ovası
    static func kemik() -> Zemin {
        var z = Zar(41)
        let kum = Renk(0x968A76), acik = Renk(0xAEA18A), g = Renk(0x33283A), kc = Renk(0xBDAF94)
        let s = ZF.sirtlar(&z, 6, genlik: 16, en: 40, egim: -0.12)
        var l = [ZF.taban(kum)] + ZF.kumul(&z, s, acik: acik, orta: kum, koyu: Renk(0x7C7168), golge: g, guc: 0.75, dalga: 6)
        l += [ZF.leke(V(-110, -80), 170, 150, Renk(0x5E5266), 0.32), ZF.leke(V(130, 200), 170, 150, Renk(0x5E5266), 0.3), ZF.leke(V(60, -260), 150, 110, Renk(0xD8C8A4), 0.2)]
        // zemine gömülü dev iskelet: kıvrılan omurga + kaburgalar
        let omur = (0..<17).map { i -> V in let t = Double(i) / 16; return V(-46 + 42 * sin(t * 3.4 + 0.3) + 26 * t, -308 + 356 * t) }
        l += ZF.kaburga(omur, uzun: { t in 112 * pow(sin(.pi * min(max(t * 0.94 + 0.09, 0), 1)), 0.75) }, kalin: 10.5, atla: 2, kc, kum: kum, gol: V(9, 11))
        // kaburga uçlarını kum örter; iskelet zemine karışsın
        let ilk = ZF.sondur(Array(l.suffix(6)), kum, 0.42); l.removeLast(6); l += ilk
        for i in stride(from: 2, to: 16, by: 2) { let u = 112 * sin(.pi * Double(i) / 17); for q in [-1.0, 1] { l.append(ZF.leke(omur[i] + V(q * u, u * 0.45), 34, 26, q < 0 ? kum : acik.karis(kum, 0.5), 0.85)) } }
        // kuyruk
        let bas0 = l.count
        let kuy = (0..<11).map { i -> V in let t = Double(i) / 10; return V(-14 + 74 * t * t, 74 + 150 * t - 22 * t * t) }
        l += [Katman(ZF.topla(kuy.enumerated().map { .kutu($1 + V(5, 6), 17 - Double($0) * 1.2, 9 - Double($0) * 0.4, kose: 3, don: -Double($0) * 4) }), g.saydam(0.25)), Katman(ZF.topla(kuy.enumerated().map { .kutu($1, 17 - Double($0) * 1.2, 9 - Double($0) * 0.4, kose: 3, don: -Double($0) * 4) }), kc.koyu(0.05), cizgi: kc.koyu(0.6), kalinlik: 1.4)]
        // sağ alttan çıkan ikinci dev: yalnız kaburga uçları
        var uc: [Yol] = []
        for i in 0..<6 { let y = 196 + Double(i) * 30, k = 1 - abs(Double(i) - 2.5) * 0.12; uc.append(.uzuv([V(196, y - 20), V(196 - 52 * k, y - 26), V(196 - 92 * k, y - 4), V(196 - 104 * k, y + 26)], [13, 12, 9, 1.5])) }
        l += [ZF.golge(ZF.topla(uc), V(8, 12), 0.2), Katman(ZF.topla(uc), kc, cizgi: kc.koyu(0.6), kalinlik: 1.7), Katman(cizgi: ZF.topla(uc).tasi(V(-0.8, -1.4)), kc.acik(0.35), 1.1, opaklik: 0.4)]
        // sol altta gömülü kafatasları
        for (m, k, a) in [(V(-120, 262), 2.1, -18.0), (V(-52, 330), 0.9, 24.0), (V(128, -190), 1.15, 20.0)] {
            for var q in ZF.kafatasi(kc, k, boynuz: k > 1) { if case .dogrusal(let a1, let b1, let d)? = q.dolgu { q.dolgu = .dogrusal(a1.don(a * derece) + m, b1.don(a * derece) + m, d) }; q.yol = q.yol.tasi(m, don: a); l.append(q) }
            l.append(ZF.leke(m + V(6 * k, 21 * k), 30 * k, 14 * k, kum, 0.95))
        }
        let gomulu = ZF.sondur(Array(l[bas0...]), kum, 0.34); l.removeSubrange(bas0...); l += gomulu
        // kırıntılar
        var kir: [Yol] = []; for _ in 0..<46 { let p = V(z.ara(-187, 187), z.ara(-375, 375)), a = z.ara(0, 180), u = z.ara(3, 8); let d = V.aci(a * derece, u); kir.append(ZF.topla([.uzuv([p - d, p, p + d], [2.6, 1.5, 2.6]), .daire(p - d, 1.5), .daire(p + d, 1.5)])) }
        l += [Katman(ZF.topla(kir).tasi(V(1.2, 1.6)), g.saydam(0.35)), Katman(ZF.topla(kir), kc, opaklik: 0.6)]
        l += ZF.taneler(&z, 200, Renk(0xD8CBB0, 0.4), g.saydam(0.35))
        func kemikYol(_ u: Double, _ k: Double, _ a: Double) -> Yol { ZF.topla([.uzuv([V(0, -u), .sifir, V(0, u)], [k * 1.3, k * 0.9, k * 1.3]), .daire(V(-k * 0.6, -u - k * 0.3), k * 0.8), .daire(V(k * 0.6, -u - k * 0.3), k * 0.8), .daire(V(-k * 0.6, u + k * 0.3), k * 0.8), .daire(V(k * 0.6, u + k * 0.3), k * 0.8)]).tasi(.sifir, don: a) }
        func kemikK(_ y: Yol) -> [Katman] { [ZF.golge(y, V(5, 6)), Katman(y, kc, cizgi: kc.koyu(0.65), kalinlik: 2.6), Katman(y, ZF.isikli(kc, 26))] }
        let capraz = Resim("uyluk kemikleri", tek: kemikK(kemikYol(24, 7, 58)) + kemikK(kemikYol(22, 6.5, -47)))
        let kab = Resim("kaburga", tek: ZF.kaburga((0..<5).map { V(3 * sin(Double($0)), -28 + Double($0) * 13.5) }, uzun: { t in 36 - 13 * t }, kalin: 5.6, kc, kum: kum, gol: V(5, 7)) + [ZF.leke(V(0, 34), 44, 14, kum, 0.9)])
        func dis(_ m: V, _ u: Double, _ a: Double) -> [Katman] { let y = Yol.uzuv([V(0, u * 0.5), V(-u * 0.06, 0), V(u * 0.1, -u * 0.5)], [u * 0.42, u * 0.34, 1]).tasi(m, don: a); return [ZF.golge(y, V(u * 0.13, u * 0.14)), Katman(y, .dogrusal(m + V(-u * 0.2, 0), m + V(u * 0.2, 0), [(0, kc.acik(0.25)), (0.5, kc), (1, kc.koyu(0.45))]), cizgi: kc.koyu(0.65), kalinlik: 1.4), Katman(cizgi: .egri([V(-u * 0.12, u * 0.3), V(-u * 0.13, 0), V(0, -u * 0.32)], kapali: false).tasi(m, don: a), kc.acik(0.55), 1.2, opaklik: 0.6)] }
        let disler = Resim("dev diş", tek: dis(V(8, -4), 52, 14) + dis(V(-16, 6), 36, -20) + [ZF.leke(V(4, 23), 30, 11, g, 0.45)])
        let omg = ZF.topla((0..<6).map { i in let p = V(-30 + Double(i) * 12, 8 * sin(Double(i) * 0.9)); return ZF.topla([.kutu(p, 9, 13, kose: 3), .uzuv([p + V(0, -5), p + V(2, -15)], [5, 1.5]), .uzuv([p + V(0, 5), p + V(2, 15)], [5, 1.5])]) })
        var ruz = Zar(15)
        return Zemin(doseme: ZF.doseme("kemik", l),
                     susler: ZF.sondur([Resim("boynuzlu kafatası", tek: ZF.kafatasi(kc, 1.35) + [ZF.leke(V(5, 30), 26, 9, kum, 0.95)]), capraz, kab, ZF.kayalar("boz kaya", Renk(0x857A70), 71, 20), disler, Resim("omurga", tek: kemikK(omg)), ZF.cali("ölü çalı", Renk(0x6E5C56), 21, 12)], kum, 0.2),
                     ruzgar: ZF.ruzgar("kemik tozu", &ruz, Renk(0xF4EAD4), adet: 20, boy: (60, 170), kalin: 1.7, aci: 104, a: 0.14),
                     sus: 4, golge: Renk(0x2E2536), isik: Renk(0xE6D9B8))
    }
}
