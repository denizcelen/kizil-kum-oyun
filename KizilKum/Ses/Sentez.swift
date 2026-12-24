import Foundation

/// Oyunun bütün sesleri koddan üretilir (ses dosyası yok). Efektler mono, müzik stereo; hepsi 44.1 kHz.
/// Aynı girdi hep aynı sesi verir; bütün işlevler ayrı iş parçacıklarından güvenle çağrılabilir.
enum Sentez {
    static let hiz: Double = 44100
}

// MARK: - Yapı taşları

extension Sentez {
    typealias Uc = UnsafeMutablePointer<Float>
    typealias Tablo = UnsafePointer<Float>

    /// Hızlı beyaz gürültü (−1…1)
    struct Gur {
        var s: UInt32
        init(_ t: UInt32) { s = (t &* 2654435769) | 1 }
        @inline(__always) mutating func al() -> Float {
            s ^= s << 13; s ^= s >> 17; s ^= s << 5
            return Float(Int32(bitPattern: s)) * (1 / 2147483648)
        }
    }

    /// Durum değişkenli süzgeç: alçak, bant, yüksek geçiren aynı anda.
    struct Suzgec {
        var a1: Float = 1, a2: Float = 0, a3: Float = 0, k: Float = 1, i1: Float = 0, i2: Float = 0
        init(_ fc: Double, _ q: Double) { ayar(fc, q) }
        mutating func ayar(_ fc: Double, _ q: Double) {
            let g = Float(tan(.pi * min(max(fc, 10), 19000) / Sentez.hiz)); k = Float(1 / q)
            a1 = 1 / (1 + g * (g + k)); a2 = g * a1; a3 = g * a2
        }
        @inline(__always) mutating func bas(_ x: Float) -> (al: Float, bant: Float, yuk: Float) {
            let v3 = x - i2, v1 = a1 * i1 + a2 * v3, v2 = i2 + a2 * i1 + a3 * v3
            i1 = 2 * v1 - i1; i2 = 2 * v2 - i2
            return (v2, k * v1, x - k * v1 - v2)
        }
    }

    /// Dalga tabloları (2048 örnek + 1 koruma). Bir kez kurulur, sonra yalnız okunur.
    enum Dalga {
        static let sinus = kur { $0 == 1 ? 1 : 0 }
        static let yumusak = kur { [0, 1, 0.12, 0.14, 0.03, 0.04][safe: $0] }
        static let ney1 = kur { [0, 1, 0.38, 0.10, 0.03][safe: $0] }
        static let ney2 = kur { [0, 0.75, 0.62, 0.42, 0.20, 0.11, 0.05][safe: $0] }
        static let kare = kur { $0 % 2 == 1 && $0 < 16 ? 1 / Double($0) * exp(-Double($0) / 9) : 0 }
        static let testere: [Tablo] = [5, 10, 20, 40, 80].map { h in kur { (j: Int) -> Double in let x = Double(j); return j <= h ? 0.62 / x * (1 - 0.6 * x / Double(h)) : 0 } }
        /// Frekansa göre katlanma yapmayan testere
        static func testereSec(_ f: Double) -> Tablo { testere[f > 1600 ? 0 : f > 800 ? 1 : f > 400 ? 2 : f > 200 ? 3 : 4] }

        private static func kur(_ g: (Int) -> Double) -> Tablo {
            let p = UnsafeMutablePointer<Float>.allocate(capacity: 2049)
            var t = [Double](repeating: 0, count: 2048)
            for h in 1...80 {
                let a = g(h); if a == 0 { continue }
                for i in 0..<2048 { t[i] += a * sin(2 * .pi * Double((i * h) & 2047) / 2048) }
            }
            for i in 0..<2048 { p[i] = Float(t[i]) }
            p[2048] = p[0]
            return UnsafePointer(p)
        }
    }

    /// 32 bitlik faz: taşma kendiliğinden sarar.
    @inline(__always) static func oku(_ t: Tablo, _ f: UInt32) -> Float {
        let i = Int(f >> 21), k = Float(f & 0x1FFFFF) * (1 / 2097152)
        return t[i] + (t[i + 1] - t[i]) * k
    }
    @inline(__always) static func adim(_ f: Double) -> UInt32 { UInt32(min(max(f, 0), 20000) / hiz * 4294967296) }

    /// Telli çalgı (Karplus-Strong): uyarım bir periyot, sonra tel kendi kendine söner. `o`ya EKLER.
    /// f0 → f kayması `kay` saniyede; parlak 0…1; yer = mızrabın teldeki yeri.
    static func tel(_ o: Uc, _ n: Int, f: Double, f0: Double? = nil, kay: Double = 0.05, g: Float, t60: Double, parlak: Double, yer: Double = 0.18, hisirti: Double = 0.3, tohum: UInt32) {
        let halka = Uc.allocate(capacity: 4096); halka.initialize(repeating: 0, count: 4096); defer { halka.deallocate() }
        let s = 0.03 + 0.42 * (1 - parlak), per = hiz / f, L = max(8, Int(per))
        // uyarım: yumuşak darbe + süzülmüş gürültü, mızrap yerine göre tarak
        let u = Uc.allocate(capacity: L); defer { u.deallocate() }
        var r = Gur(tohum), y: Float = 0
        let en = max(3, Int(per * (0.10 + 0.22 * (1 - parlak)))), kat = Float(0.25 + 0.7 * parlak)
        for i in 0..<L {
            y += (r.al() - y) * kat
            u[i] = (i < en ? Float(0.5 - 0.5 * cos(2 * .pi * Double(i) / Double(en))) * 3 : 0) + y * Float(hisirti) * 2
        }
        let d = max(1, Int(per * yer))
        var j = L - 1; while j >= d { u[j] -= u[j - d]; j -= 1 }
        var ort: Float = 0; for i in 0..<L { ort += u[i] }; ort /= Float(L)
        var en2: Float = 0; for i in 0..<L { u[i] -= ort; en2 += u[i] * u[i] }
        let olc = g * 0.25 / max(1e-6, (en2 / Float(L)).squareRoot())
        for i in 0..<L { u[i] *= olc }

        let don = Float(pow(10, -3 / (f * t60))), sf = Float(s), kayN = f0 == nil ? 0 : Int(kay * hiz)
        var x1: Float = 0, w = 0, di = 0, h0: Float = 0, h1: Float = 0, h2: Float = 0, h3: Float = 0, i = 0
        func ayar(_ fr: Double) {
            let om = 2 * .pi * fr / hiz, gec = atan2(s * sin(om), 1 - s + s * cos(om)) / om
            let dd = hiz / fr - gec; di = Int(dd); let q = Float(dd - Double(di))
            h0 = -q * (q - 1) * (q - 2) / 6; h1 = (q + 1) * (q - 1) * (q - 2) / 2
            h2 = -(q + 1) * q * (q - 2) / 2; h3 = (q + 1) * q * (q - 1) / 6
        }
        ayar(f0 ?? f)
        while i < n {
            let son = min(n, i + (i < kayN + 64 ? 32 : 1 << 30))
            if i > 0 && i < kayN + 64 { let t = min(1, Double(i) / Double(max(1, kayN))); ayar((f0 ?? f) * pow(f / (f0 ?? f), t)) }
            let a = w &- di
            var ra = a
            for k in i..<son {
                let x = h0 * halka[(ra + 1) & 4095] + h1 * halka[ra & 4095] + h2 * halka[(ra - 1) & 4095] + h3 * halka[(ra - 2) & 4095]
                var v = don * ((1 - sf) * x + sf * x1); x1 = x
                if k < L { v += u[k] }
                halka[w & 4095] = v; o[k] += v; w += 1; ra += 1
            }
            i = son
        }
    }

    /// Tınlayan kipler (davul derisi, çan, kemik): her kip kendi sönümüyle. sin çağrısı yok.
    static func kipler(_ o: Uc, _ n: Int, _ k: [(f: Double, g: Double, tau: Double)]) {
        for m in k where m.f < 18000 {
            let r = exp(-1 / (m.tau * hiz)), w = 2 * .pi * m.f / hiz
            let c1 = Float(2 * r * cos(w)), c2 = Float(-r * r)
            var y1 = Float(m.g * sin(w)), y2: Float = 0
            for i in 0..<min(n, Int(m.tau * hiz * 8)) { o[i] += y2; let y = c1 * y1 + c2 * y2; y2 = y1; y1 = y }
        }
    }

    /// Yankı odası: 8 hatlı geri beslemeli ağ. Müzikte `don` örnek kadar sondan ısıtılır, böylece kuyruk başa sarılır.
    static func oda(_ giris: Tablo, _ n: Int, sol: Uc, sag: Uc, t60: Double, boyut: Double, koyu: Float, kazanc: Float, isit: Int) {
        let uz = [1433, 1601, 1867, 2053, 2251, 2399, 2617, 2797].map { min(4095, Int(Double($0) * boyut)) }
        let b = UnsafeMutablePointer<SIMD8<Float>>.allocate(capacity: 4096); b.initialize(repeating: .zero, count: 4096); defer { b.deallocate() }
        var g = SIMD8<Float>.zero, z = SIMD8<Float>.zero
        for i in 0..<8 { g[i] = Float(pow(10, -3 * Double(uz[i]) / (hiz * t60))) }
        let (u0, u1, u2, u3, u4, u5, u6, u7) = (uz[0], uz[1], uz[2], uz[3], uz[4], uz[5], uz[6], uz[7])
        let isaret = SIMD8<Float>(1, 1, -1, -1, 1, 1, -1, -1), yeni = SIMD8<Float>(repeating: 1 - koyu)
        var w = 4096 * 4, i = -min(isit, n)
        while i < n {
            let x = SIMD8<Float>(b[(w - u0) & 4095][0], b[(w - u1) & 4095][1], b[(w - u2) & 4095][2], b[(w - u3) & 4095][3],
                                 b[(w - u4) & 4095][4], b[(w - u5) & 4095][5], b[(w - u6) & 4095][6], b[(w - u7) & 4095][7])
            z += (x * g - z) * yeni
            let t = (z[0] + z[1] + z[2] + z[3] + z[4] + z[5] + z[6] + z[7]) * 0.25
            let e = giris[i < 0 ? i + n : i] * 0.35 + 1e-15
            b[w & 4095] = z - t + isaret * e
            if i >= 0 {
                sol[i] += (x[0] - x[2] + x[4] - x[6]) * kazanc
                sag[i] += (x[1] - x[3] + x[5] - x[7]) * kazanc
            }
            w += 1; i += 1
        }
    }
}

extension Array where Element == Double { fileprivate subscript(safe i: Int) -> Double { i < count ? self[i] : 0 } }

// MARK: - Efekt kabı

private final class Kap {
    var b: [Float]
    private var tohum: UInt32 = 7
    init(_ sure: Double) { b = [Float](repeating: 0, count: Int(sure * Sentez.hiz)) }

    /// Bir parçayı geçici olarak dışarı verir: (uç, uzunluk)
    private func parca(_ t: Double, _ sure: Double, _ is_: (Sentez.Uc, Int) -> Void) {
        let a = Int(t * Sentez.hiz), n = min(b.count - a, Int(sure * Sentez.hiz)); if n <= 16 { return }
        b.withUnsafeMutableBufferPointer { is_($0.baseAddress! + a, n) }
    }
    private func yeniTohum() -> UInt32 { tohum &+= 13; return tohum }

    /// Kayan ton. tau: sönüm; atak saniye; vib: (hız, derinlik)
    @discardableResult func ton(_ t: Double, _ sure: Double, _ f0: Double, _ f1: Double, _ g: Double, tau: Double = 9, atak: Double = 0.002, _ d: Sentez.Tablo = Sentez.Dalga.sinus, vib: (Double, Double) = (0, 0), birak: Double = 0.006) -> Kap {
        parca(t, sure) { o, n in
            let bir = 32, r = pow(f1 / f0, Double(bir) / Double(n)), sn = Float(exp(-1 / (tau * Sentez.hiz)))
            let at = Float(1 / (atak * Sentez.hiz)), br = Float(1 / (birak * Sentez.hiz))
            var f = f0, faz: UInt32 = 0, z = Float(g), i = 0
            while i < n {
                let w = vib.0 == 0 ? f : f * (1 + vib.1 * sin(2 * .pi * vib.0 * Double(i) / Sentez.hiz)), a = Sentez.adim(w)
                for k in i..<min(n, i + bir) {
                    o[k] += Sentez.oku(d, faz) * z * min(1, Float(k) * at) * min(1, Float(n - k) * br); faz &+= a; z *= sn
                }
                i += bir; f *= r
            }
        }
        return self
    }

    @discardableResult func ton(_ sure: Double, _ f0: Double, _ f1: Double, _ g: Double, tau: Double = 9, atak: Double = 0.002, _ d: Sentez.Tablo = Sentez.Dalga.sinus, vib: (Double, Double) = (0, 0), birak: Double = 0.006) -> Kap {
        ton(0, sure, f0, f1, g, tau: tau, atak: atak, d, vib: vib, birak: birak)
    }

    enum Tip { case al, bant, yuk }
    /// Süzülmüş gürültü; merkez fc0 → fc1 kayar.
    @discardableResult func gur(_ t: Double, _ sure: Double, _ tip: Tip, _ fc0: Double, _ fc1: Double, _ g: Double, q: Double = 0.8, tau: Double = 9, atak: Double = 0.002, birak: Double = 0.01) -> Kap {
        let to = yeniTohum()
        parca(t, sure) { o, n in
            var r = Sentez.Gur(to), s = Sentez.Suzgec(fc0, q), f = fc0, z = Float(g), i = 0
            let k0 = pow(fc1 / fc0, 32 / Double(n)), sn = Float(exp(-1 / (tau * Sentez.hiz)))
            let at = Float(1 / (atak * Sentez.hiz)), br = Float(1 / (birak * Sentez.hiz)), telafi: Float = tip == .bant ? 2 : 1
            while i < n {
                s.ayar(f, q)
                for k in i..<min(n, i + 32) {
                    let v = s.bas(r.al()), x = tip == .al ? v.al : tip == .bant ? v.bant : v.yuk
                    o[k] += x * z * telafi * min(1, Float(k) * at) * min(1, Float(n - k) * br); z *= sn
                }
                i += 32; f *= k0
            }
        }
        return self
    }
    @discardableResult func gur(_ sure: Double, _ tip: Tip, _ fc0: Double, _ fc1: Double, _ g: Double, q: Double = 0.8, tau: Double = 9, atak: Double = 0.002, birak: Double = 0.01) -> Kap {
        gur(0, sure, tip, fc0, fc1, g, q: q, tau: tau, atak: atak, birak: birak)
    }
    @discardableResult func kip(_ t: Double, _ k: [(f: Double, g: Double, tau: Double)]) -> Kap { parca(t, 60) { Sentez.kipler($0, $1, k) }; return self }
    @discardableResult func tel(_ t: Double, _ f: Double, _ g: Double, t60: Double = 0.9, parlak: Double = 0.75) -> Kap {
        let to = yeniTohum(); parca(t, 60) { Sentez.tel($0, $1, f: f, g: Float(g), t60: t60, parlak: parlak, hisirti: 0.15, tohum: to) }; return self
    }
    /// İki işleçli FM çan
    @discardableResult func can(_ t: Double, _ f: Double, _ g: Double, tau: Double = 0.2, oran: Double = 3.5, indeks: Double = 1.2) -> Kap {
        parca(t, tau * 7) { o, n in
            let s = Sentez.Dalga.sinus, a = Sentez.adim(f), m = Sentez.adim(f * oran), sn = Float(exp(-1 / (tau * Sentez.hiz))), si = Float(exp(-1 / (tau * 0.4 * Sentez.hiz)))
            var fa: UInt32 = 0, fm: UInt32 = 0, z = Float(g), ix = Float(indeks / (2 * .pi) * 4294967296)
            for k in 0..<n {
                let kay = UInt32(truncatingIfNeeded: Int64(ix * Sentez.oku(s, fm)))
                o[k] += Sentez.oku(s, fa &+ kay) * z * min(1, Float(k) * 0.02) * min(1, Float(n - k) * 0.004)
                fa &+= a; fm &+= m; z *= sn; ix *= si
            }
        }
        return self
    }
    /// Yumuşak doyum (tok ve dolgun)
    @discardableResult func doy(_ k: Float) -> Kap { for i in 0..<b.count { b[i] = tanhf(b[i] * k) }; return self }
    /// Genlik titremesi (hırıltı)
    @discardableResult func titret(_ f0: Double, _ f1: Double, _ d: Float) -> Kap {
        var faz: UInt32 = 0; let n = b.count
        for i in 0..<n { b[i] *= 1 - d * (0.5 + 0.5 * Sentez.oku(Sentez.Dalga.sinus, faz)); faz &+= Sentez.adim(f0 + (f1 - f0) * Double(i) / Double(n)) }
        return self
    }
    /// Gırtlak: bantları toplayan rezonans
    @discardableResult func girtlak(_ f: [(Double, Double, Float)], kuru: Float = 0.2) -> Kap {
        var s = f.map { Sentez.Suzgec($0.0, $0.1) }
        for i in 0..<b.count { let x = b[i]; var y = x * kuru; for j in 0..<s.count { y += s[j].bas(x).bant * f[j].2 }; b[i] = y }
        return self
    }
    @discardableResult func alcak(_ fc: Double) -> Kap { var s = Sentez.Suzgec(fc, 0.7); for i in 0..<b.count { b[i] = s.bas(b[i]).al }; return self }
    @discardableResult func oda(_ t60: Double, _ islak: Float) -> Kap {
        let n = b.count, g = b; var sag = b
        g.withUnsafeBufferPointer { gp in b.withUnsafeMutableBufferPointer { l in sag.withUnsafeMutableBufferPointer { r in
            Sentez.oda(gp.baseAddress!, n, sol: l.baseAddress!, sag: r.baseAddress!, t60: t60, boyut: 0.55, koyu: 0.35, kazanc: islak, isit: 0)
        } } }
        return self
    }
    /// Doğru akımı at, tepeyi (ve istenirse RMS'i) ayarla, iki ucu yumuşat.
    func bitir(_ tepe: Double, rms: Double = 1, son: Double = 0.012) -> [Float] {
        // telefon hoparlörü: en alt bant kısılır ki tepe payı duyulan gövdeye kalsın
        var s = Sentez.Suzgec(48, 0.7), a = Sentez.Suzgec(140, 0.6), m: Float = 1e-9, e: Float = 0
        for i in 0..<b.count { let x = s.bas(b[i]).yuk; b[i] = x - a.bas(x).al * 0.5 }
        let n = b.count, sn = min(n / 3, Int(son * Sentez.hiz)), bn = 40
        for i in 0..<bn { b[i] *= Float(i) / Float(bn) }
        for i in 0..<sn { let x = Float(i) / Float(sn); b[n - 1 - i] *= x * x * (3 - 2 * x) }
        for x in b { m = max(m, abs(x)); e += x * x }
        let g = min(Float(tepe) / m, Float(rms) / max(1e-9, (e / Float(n)).squareRoot()))
        for i in 0..<n { b[i] *= g }
        return b
    }
}

// MARK: - Atışlar

extension Sentez {
    /// Silah atışı: 60–180 ms, yumuşak; saniyede 8 kez çalınca yormaz.
    static func atis(_ s: Silah, evrim e: Bool) -> [Float] {
        let u: Double = e ? 1.25 : 1, p: Double = e ? 0.84 : 1   // evrim: daha uzun, daha pes ve bir beşli eklenir
        let k: Kap, y = Dalga.yumusak
        switch s {
        case .gunes:
            k = Kap(0.09 * u).ton(0.09 * u, 760 * p, 390 * p, 0.5, tau: 0.03 * u, y).ton(0.06 * u, 210, 95, 0.6, tau: 0.022)
            if e { k.ton(0.11, 1140 * p, 585 * p, 0.25, tau: 0.03, y) }
        case .sacma:
            k = Kap(0.12 * u).gur(0.12 * u, .al, 2500 * p, 520, 1.5, tau: 0.028 * u).gur(0.08 * u, .bant, 850 * p, 420, 0.8, q: 0.8, tau: 0.025).ton(0.09 * u, 240 * p, 90, 0.5, tau: 0.025, y)
            if e { k.gur(0.035, 0.1, .al, 1800, 380, 0.7, tau: 0.025) }
        case .fuze:
            k = Kap(0.144 * u).gur(0.144 * u, .bant, 380 * p, 1500 * p, 0.7, q: 1.3, tau: 0.06, atak: 0.018, birak: 0.03).ton(0.1 * u, 150 * p, 250 * p, 0.45, tau: 0.04, atak: 0.006, y)
            if e { k.ton(0.03, 0.12, 225 * p, 380 * p, 0.3, tau: 0.04, y) }
        case .simsek:
            k = Kap(0.085 * u)
            let fs: [Double] = e ? [1500, 980, 1240, 700, 860] : [1450, 930, 1180, 720]
            for (i, f) in fs.enumerated() { k.ton(Double(i) * 0.016, 0.022, f * p, f * p * 0.62, 0.4 / (1 + Double(i) * 0.35), Dalga.kare, birak: 0.004) }
            k.gur(0.05 * u, .bant, 3000, 1300, 0.35, q: 1, tau: 0.014).alcak(5200)
        case .alev:
            k = Kap(0.144 * u).gur(0.144 * u, .al, 1100 * p, 360, 0.9, tau: 0.07, atak: 0.022, birak: 0.045).gur(0.144 * u, .bant, 380, 240, 0.6, q: 1.2, atak: 0.02, birak: 0.05)
            if e { k.ton(0.17, 165, 110, 0.22, tau: 0.07, atak: 0.015, y).gur(0.17, .bant, 640, 330, 0.5, q: 1, tau: 0.08, atak: 0.02, birak: 0.05) }
        case .hilal:
            k = Kap(0.13 * u).gur(0.12 * u, .bant, 800 * p, 2300 * p, 0.5, q: 2.2, tau: 0.05, atak: 0.02, birak: 0.03).ton(0.13 * u, 494 * p, 740 * p, 0.32, tau: 0.045, atak: 0.008, y)
            if e { k.ton(0.02, 0.14, 740 * p, 1110 * p, 0.18, tau: 0.045, atak: 0.008) }
        case .testere:
            k = Kap(0.11 * u).ton(0.11 * u, 215 * p, 285 * p, 0.35, tau: 0.045, atak: 0.008, Dalga.kare, vib: (62, 0.12)).kip(0, [(1310 * p, 0.10, 0.03), (2060 * p, 0.06, 0.02)]).alcak(3600)
            if e { k.ton(0.13, 161, 213, 0.3, tau: 0.05, atak: 0.008, y) }
        case .cam:
            k = Kap(0.144 * u).ton(0.05, 300 * p, 130, 0.6, tau: 0.02).can(0.004, 1175 * p, 0.35, tau: 0.032 * u, oran: 2.76, indeks: 0.9)
            if e { k.can(0.03, 1760 * p, 0.22, tau: 0.03, oran: 2.76, indeks: 0.8) }
        case .ayaz:
            k = Kap(0.136 * u).can(0, 1320 * p, 0.32, tau: 0.03 * u, oran: 1.5, indeks: 0.5).can(0.022, 1980 * p, 0.18, tau: 0.026, oran: 2, indeks: 0.4).gur(0.07, .bant, 3600, 2200, 0.16, q: 0.9, tau: 0.02)
            if e { k.ton(0.12, 330, 220, 0.3, tau: 0.04, y) }
        case .zehir:
            k = Kap(0.115 * u).ton(0.06, 250 * p, 640 * p, 0.55, tau: 0.03, atak: 0.004, y).ton(0.045, 0.06, 330 * p, 820 * p, 0.4, tau: 0.025, atak: 0.004, y)
            if e { k.ton(0.08, 0.06, 210, 560, 0.45, tau: 0.03, atak: 0.004, y) }
        case .serap:
            k = Kap(0.144 * u).ton(0.144 * u, 587 * p, 599 * p, 0.3, atak: 0.03, y, vib: (24, 0.012), birak: 0.05).ton(0.144 * u, 883 * p, 877 * p, 0.17, atak: 0.03, vib: (31, 0.01), birak: 0.05)
            if e { k.ton(0.18, 392 * p, 396 * p, 0.25, atak: 0.03, y, birak: 0.05) }
        case .hortum:
            k = Kap(0.144 * u).gur(0.144 * u, .bant, 340 * p, 820 * p, 0.9, q: 2.4, atak: 0.045, birak: 0.055).ton(0.144 * u, 200 * p, 290 * p, 0.2, atak: 0.04, y, vib: (28, 0.05), birak: 0.05)
            if e { k.gur(0.02, 0.15, .bant, 900, 420, 0.4, q: 2, atak: 0.04, birak: 0.05) }
        case .sahin:
            k = Kap(0.09 * u).ton(0.045, 1250 * p, 1720 * p, 0.3, tau: 0.04, atak: 0.006, y).ton(0.042, 0.045 * u, 1700 * p, 1100 * p, 0.3, tau: 0.03, atak: 0.003, y).gur(0.07, .bant, 1500, 800, 0.22, q: 0.9, tau: 0.03)
            if e { k.ton(0.055, 0.055, 1270 * p, 840 * p, 0.25, tau: 0.03, y) }
        case .mizrak:
            k = Kap(0.144 * u).ton(0.144 * u, 290 * p, 105, 0.6, tau: 0.05, y).kip(0, [(690 * p, 0.24, 0.05), (1010 * p, 0.15, 0.035), (1570 * p, 0.08, 0.02)]).gur(0.07, .al, 1900, 400, 0.8, tau: 0.02)
            if e { k.ton(0.02, 0.15, 190, 82, 0.5, tau: 0.05, y).kip(0.02, [(520, 0.16, 0.05)]) }
        }
        return k.alcak(6500).bitir(0.5, rms: e ? 0.12 : 0.105, son: 0.014)
    }

    // MARK: - Olay sesleri

    /// Hicaz ailesinden perde: karar Hz + koma (53 eşit parça)
    private static func p(_ koma: Double, _ karar: Double = 440) -> Double { karar * pow(2, koma / 53) }

    static func ses(_ s: SesTuru) -> [Float] {
        let y = Dalga.yumusak
        switch s {
        case .vurus: return Kap(0.055).ton(0.05, 330, 150, 0.6, tau: 0.016, y).gur(0.03, .bant, 1500, 800, 0.4, q: 0.8, tau: 0.008).bitir(0.4, rms: 0.09)
        case .vurusAgir: return Kap(0.13).ton(0.12, 215, 68, 0.9, tau: 0.034, y).gur(0.045, .bant, 1100, 480, 0.6, q: 0.8, tau: 0.012).bitir(0.55, rms: 0.12)
        case .vurusZirh: return Kap(0.12).kip(0, [(1480, 0.4, 0.028), (2230, 0.28, 0.02), (3410, 0.14, 0.012)]).ton(0.04, 260, 150, 0.35, tau: 0.012, y).bitir(0.42, rms: 0.075)
        case .patlamaKucuk: return Kap(0.3).gur(0.3, .al, 2400, 320, 1.7, tau: 0.055).gur(0.2, .bant, 620, 300, 1.3, q: 0.8, tau: 0.05).ton(0.22, 235, 62, 0.75, tau: 0.06, y).doy(1.7).bitir(0.62)
        case .patlamaBuyuk: return Kap(0.85).gur(0.85, .al, 2200, 220, 2.1, tau: 0.15).ton(0.7, 190, 46, 0.9, tau: 0.17, y).gur(0.02, 0.6, .bant, 560, 240, 1.7, q: 0.7, tau: 0.15).doy(1.9).bitir(0.82, son: 0.1)
        case .bossPatlama:
            let k = Kap(2.6)
            for (i, t) in [0.0, 0.16, 0.3, 0.52].enumerated() { k.gur(t, 0.9, .al, 2100 + 300 * Double(i % 3), 220, 1.3, tau: 0.15).gur(t, 0.6, .bant, 640 - 60 * Double(i), 260, 1.1, q: 0.8, tau: 0.12).ton(t, 0.7, 200 - 16 * Double(i), 48, 0.55, tau: 0.15, y) }
            k.gur(0.62, 1.9, .al, 1900, 160, 2.2, tau: 0.42).gur(0.62, 1.7, .bant, 480, 190, 1.7, q: 0.7, tau: 0.45).ton(0.62, 1.7, 140, 36, 0.95, tau: 0.45, y).doy(1.7)
            for (i, d) in [0.0, 17, 31, 53, 70].enumerated() { k.can(0.95 + 0.11 * Double(i), p(d, 587), 0.05, tau: 0.22) }
            return k.oda(1.6, 0.35).bitir(0.9, son: 0.5)
        case .bossKukreme:
            return Kap(1.9).ton(1.75, 58, 47, 0.75, atak: 0.12, Dalga.testere[4], vib: (5.5, 0.05), birak: 0.6)
                .ton(0.05, 1.55, 87, 61, 0.55, atak: 0.18, Dalga.testere[4], vib: (7.3, 0.07), birak: 0.6)
                .ton(0.1, 1.3, 123, 78, 0.4, atak: 0.2, Dalga.testere[3], vib: (9.1, 0.09), birak: 0.5)
                .gur(1.7, .bant, 260, 170, 0.9, q: 0.7, atak: 0.15, birak: 0.7).titret(34, 21, 0.75)
                .girtlak([(300, 3, 1.2), (640, 4, 1.5), (1350, 4, 1.0), (2400, 3, 0.45)], kuru: 0.35).doy(1.8)
                .ton(1.5, 82, 66, 0.2, atak: 0.1, y, birak: 0.6).oda(1.4, 0.3).bitir(0.9, son: 0.35)
        case .kukreKucuk:
            return Kap(0.5).ton(0.45, 128, 82, 0.8, atak: 0.03, Dalga.testere[3], vib: (13, 0.08), birak: 0.2).gur(0.42, .bant, 520, 280, 0.6, q: 0.8, atak: 0.03, birak: 0.2)
                .titret(42, 27, 0.7).girtlak([(480, 3, 1.2), (1150, 4, 0.7), (2300, 4, 0.25)]).doy(1.6).bitir(0.6, son: 0.08)
        case .hasar: return Kap(0.32).ton(0.3, 185, 58, 0.9, tau: 0.08, Dalga.kare).ton(0.24, 262, 87, 0.45, tau: 0.07, Dalga.kare).gur(0.14, .al, 3000, 500, 1.6, tau: 0.04).doy(1.7).alcak(3800).bitir(0.78)
        case .oldu:
            let k = Kap(1.9).gur(0.7, .al, 2100, 240, 1.7, tau: 0.13).gur(0.5, .bant, 520, 240, 1.2, q: 0.8, tau: 0.13).ton(0.8, 180, 46, 0.65, tau: 0.17, y).doy(1.5)
            for (i, d) in [31.0, 22, 18, 8, 0].enumerated() { k.tel(0.18 + 0.2 * Double(i), p(d, 196), 0.55 - 0.05 * Double(i), t60: 1.1, parlak: 0.5) }
            return k.ton(0.2, 1.6, 98, 58, 0.25, atak: 0.2, y, vib: (4, 0.02), birak: 0.7).oda(1.6, 0.4).bitir(0.8, son: 0.3)
        case .cevher: return Kap(0.16).can(0, p(0, 1175), 0.4, tau: 0.03, oran: 2, indeks: 0.6).can(0.028, p(31, 1175), 0.32, tau: 0.032, oran: 2, indeks: 0.5).bitir(0.4, rms: 0.08, son: 0.03)
        case .altin: return Kap(0.3).kip(0, [(1976, 0.3, 0.035), (2637, 0.12, 0.03)]).kip(0.055, [(2637, 0.4, 0.075), (3951, 0.14, 0.05), (5274, 0.07, 0.03)]).bitir(0.45, rms: 0.085, son: 0.05)
        case .hurma: return Kap(0.24).ton(0.07, 290, 720, 0.6, tau: 0.04, atak: 0.004, y).ton(0.07, 0.15, 587, 880, 0.45, tau: 0.045, atak: 0.004, y).can(0.075, 880, 0.2, tau: 0.04, oran: 1, indeks: 0.8).bitir(0.5, rms: 0.11, son: 0.03)
        case .can:
            let k = Kap(0.75); for (i, d) in [0.0, 13, 31, 53].enumerated() { k.ton(0.075 * Double(i), 0.4, p(d, 440), p(d, 440), 0.32, tau: 0.13, atak: 0.012, y).can(0.075 * Double(i), p(d, 880), 0.09, tau: 0.09, oran: 2, indeks: 0.5) }
            return k.oda(0.8, 0.3).bitir(0.55, son: 0.12)
        case .guclen:
            let k = Kap(0.65).gur(0.45, .bant, 400, 2600, 0.3, q: 1.4, atak: 0.2, birak: 0.15)
            for (i, d) in [0.0, 5, 17, 31, 53].enumerated() { k.tel(0.05 * Double(i), p(d, 440), 0.6, t60: 0.7) }
            return k.oda(0.7, 0.25).bitir(0.62, son: 0.12)
        case .bomba: return Kap(1.5).gur(0.24, .bant, 300, 2200, 0.6, q: 1.2, atak: 0.2, birak: 0.03).gur(0.22, 1.25, .al, 2600, 200, 2.4, tau: 0.24).gur(0.22, 1.0, .bant, 600, 230, 2, q: 0.7, tau: 0.24).ton(0.22, 1.1, 200, 42, 1.0, tau: 0.26, y).doy(2).oda(1, 0.25).bitir(0.9, son: 0.25)
        case .kart: return Kap(0.16).gur(0.13, .bant, 900, 3000, 0.7, q: 1, tau: 0.05, atak: 0.03, birak: 0.04).kip(0.1, [(1250, 0.35, 0.012), (2300, 0.15, 0.008)]).bitir(0.42)
        case .kartSec:
            let k = Kap(0.7).ton(0.08, 220, 110, 0.5, tau: 0.03, y); for (i, d) in [0.0, 17, 31, 53].enumerated() { k.tel(0.016 * Double(i), p(d, 440), 0.55, t60: 0.9, parlak: 0.8) }
            return k.can(0.06, p(53, 880), 0.12, tau: 0.12).oda(0.9, 0.3).bitir(0.62, son: 0.15)
        case .seviye:
            let k = Kap(1.25), zaman: [Double] = [0, 0.085, 0.17, 0.255, 0.34, 0.47], koma: [Double] = [0, 5, 17, 22, 31, 53]
            for (i, d) in koma.enumerated() { let t = zaman[i]; k.tel(t, p(d, 440), 0.65, t60: 1, parlak: 0.85).tel(t, p(d, 880), 0.3, t60: 0.7, parlak: 0.8).can(t, p(d, 880), 0.12, tau: 0.12) }
            return k.ton(0.47, 0.5, p(31), p(31), 0.2, tau: 0.2, atak: 0.02, y).oda(1.1, 0.35).bitir(0.72, son: 0.25)
        case .evrim:
            let k = Kap(2.5).gur(0.75, .bant, 250, 3200, 0.5, q: 1.3, atak: 0.7, birak: 0.04)
            for (i, d) in [0.0, 5, 17, 22, 31, 35, 48, 53].enumerated() { k.tel(0.09 * Double(i), p(d, 294), 0.4 + 0.03 * Double(i), t60: 0.9, parlak: 0.8) }
            for d in [0.0, 31, 53, 70, 84] { k.ton(0.76, 1.5, p(d, 294), p(d, 294), 0.2, tau: 0.6, atak: 0.02, Dalga.testere[1], vib: (5, 0.004), birak: 0.4) }
            for (i, d) in [84.0, 70, 84, 106].enumerated() { k.can(0.78 + 0.1 * Double(i), p(d, 294), 0.22, tau: 0.3) }
            return k.ton(0.76, 0.6, 160, 62, 0.45, tau: 0.13, y).gur(0.76, 0.4, .al, 1500, 300, 0.7, tau: 0.09).oda(1.6, 0.4).bitir(0.85, son: 0.5)
        case .gucHazir: return Kap(0.85).can(0, p(0, 659), 0.4, tau: 0.13).can(0.1, p(31, 659), 0.4, tau: 0.16).can(0.2, p(53, 659), 0.42, tau: 0.2).ton(0.7, 165, 330, 0.25, atak: 0.15, y, birak: 0.3).oda(1, 0.35).bitir(0.6, son: 0.2)
        case .guc: return Kap(1.05).gur(0.8, .bant, 320, 2200, 1.7, q: 0.9, tau: 0.32, atak: 0.05, birak: 0.3).ton(0.6, 110, 260, 0.6, tau: 0.3, atak: 0.01, y).ton(0.02, 0.85, 220, 660, 0.25, tau: 0.35, atak: 0.03, Dalga.testere[1], vib: (9, 0.02), birak: 0.3).ton(0.25, 210, 62, 0.7, tau: 0.08, y).doy(1.4).oda(0.9, 0.3).bitir(0.82, son: 0.2)
        case .uyari:
            let k = Kap(1.0); for i in 0..<3 { let t = 0.31 * Double(i); k.ton(t, 0.15, p(5, 311), p(5, 311), 0.5, atak: 0.008, Dalga.kare, birak: 0.03).ton(t + 0.15, 0.14, p(0, 311), p(0, 311), 0.5, atak: 0.008, Dalga.kare, birak: 0.04).ton(t, 0.2, 95, 55, 0.7, tau: 0.07) }
            return k.alcak(3200).bitir(0.62)
        case .dalga: return Kap(1.0).ton(0.5, 120, 46, 1.1, tau: 0.13).gur(0.09, .al, 1300, 200, 0.8, tau: 0.025).ton(0.17, 0.5, 105, 44, 1.0, tau: 0.14).ton(0.17, 0.65, p(0, 220), p(0, 220), 0.3, atak: 0.05, Dalga.testere[2], vib: (5, 0.006), birak: 0.35).ton(0.17, 0.65, p(31, 220), p(31, 220), 0.25, atak: 0.05, Dalga.testere[2], birak: 0.35).alcak(2600).oda(1, 0.3).bitir(0.72, son: 0.2)
        case .kazandi:
            let k = Kap(3.1), n: [(Double, Double)] = [(0, 0), (0.15, 0), (0.3, 17), (0.45, 22), (0.6, 31), (0.9, 22), (1.05, 31), (1.2, 53)]
            for (t, d) in n { k.tel(t, p(d, 294), 0.6, t60: 1.2, parlak: 0.85).ton(t, 0.32, p(d, 294), p(d, 294), 0.26, tau: 0.3, atak: 0.012, Dalga.testere[2], birak: 0.08).ton(t, 0.2, 110, 52, 0.45, tau: 0.06) }
            for d in [0.0, 17, 31, 53, 70] { k.ton(1.2, 1.7, p(d, 294), p(d, 294), 0.16, tau: 0.8, atak: 0.02, Dalga.testere[1], vib: (5.2, 0.005), birak: 0.6) }
            for (i, d) in [53.0, 70, 84, 106].enumerated() { k.can(1.25 + 0.12 * Double(i), p(d, 587), 0.14, tau: 0.3) }
            return k.oda(1.7, 0.35).bitir(0.86, son: 0.5)
        case .kaybetti:
            let k = Kap(3.0); for (t, d, u) in [(0.0, 31.0, 0.42), (0.42, 18, 0.36), (0.78, 13, 0.36), (1.14, 8, 0.4), (1.54, 0, 1.2)] {
                k.tel(t, p(d, 220), 0.7, t60: 1.5, parlak: 0.55).ton(t, u, p(d, 440), p(d, 440), 0.16, atak: 0.07, Dalga.ney1, vib: (5, 0.008), birak: min(0.5, u * 0.4)) }
            return k.ton(1.54, 1.3, 73, 55, 0.5, tau: 0.5, y).oda(1.9, 0.45).bitir(0.72, son: 0.5)
        case .dugme: return Kap(0.06).kip(0, [(820, 0.5, 0.011), (1640, 0.22, 0.007)]).ton(0.03, 240, 170, 0.35, tau: 0.01).bitir(0.4)
        case .satinAl:
            let k = Kap(0.75); for i in 0..<5 { let t = [0, 0.05, 0.09, 0.15, 0.24][i], f = [2093.0, 2637, 2349, 2794, 3136][i]; k.kip(t, [(f, 0.3, i == 4 ? 0.14 : 0.04), (f * 1.5, 0.1, 0.03), (f * 2.01, 0.05, 0.02)]) }
            return k.tel(0.24, 784, 0.3, t60: 0.7).ton(0.06, 190, 90, 0.5, tau: 0.02).oda(0.7, 0.25).bitir(0.58, son: 0.15)
        case .hata: return Kap(0.26).ton(0.1, 175, 165, 0.6, atak: 0.004, Dalga.kare, birak: 0.02).ton(0.125, 0.13, 131, 122, 0.6, atak: 0.004, Dalga.kare, birak: 0.03).alcak(1700).bitir(0.46)
        case .sandik:
            let k = Kap(1.35).ton(0.3, 92, 150, 0.45, atak: 0.05, Dalga.testere[3], vib: (23, 0.14), birak: 0.05).girtlak([(700, 5, 1), (1300, 5, 0.5)]).ton(0.3, 0.12, 150, 60, 0.9, tau: 0.04)
            for (i, d) in [0.0, 17, 31, 53, 70, 84].enumerated() { k.can(0.33 + 0.06 * Double(i), p(d, 587), 0.26, tau: 0.17).tel(0.33 + 0.06 * Double(i), p(d, 587), 0.2, t60: 0.8) }
            return k.oda(1.3, 0.35).bitir(0.7, son: 0.3)
        case .sayac: return Kap(0.075).kip(0, [(1046, 0.5, 0.016), (2790, 0.15, 0.006)]).bitir(0.45)
        case .kalkanKirildi:
            let k = Kap(0.7).gur(0.1, .yuk, 2600, 1800, 0.5, tau: 0.03).ton(0.2, 240, 70, 0.8, tau: 0.06)
            for i in 0..<9 { let t = 0.012 * Double(i * i) * 0.6, f = 1300 + 377 * Double((i * 5) % 9); k.kip(t, [(f, 0.2, 0.06), (f * 1.62, 0.1, 0.035)]) }
            return k.oda(0.6, 0.25).bitir(0.68, son: 0.15)
        case .simurg:
            let k = Kap(2.2).ton(0.38, 880, 1660, 0.4, atak: 0.05, Dalga.ney2, vib: (28, 0.02), birak: 0.08).ton(0.34, 0.8, 1600, 700, 0.42, tau: 0.5, atak: 0.03, Dalga.ney2, vib: (17, 0.035), birak: 0.4)
                .gur(1.5, .al, 500, 1500, 0.4, atak: 0.7, birak: 0.6).ton(1.5, 98, 196, 0.35, atak: 0.4, y, birak: 0.6)
            for (i, d) in [0.0, 17, 22, 31, 53, 70, 84].enumerated() { k.can(0.55 + 0.08 * Double(i), p(d, 440), 0.17, tau: 0.3) }
            return k.oda(1.8, 0.45).bitir(0.8, son: 0.4)
        case .kombo: return Kap(0.13).ton(0.12, 587, 880, 0.5, tau: 0.045, atak: 0.003, y).can(0.02, 1760, 0.14, tau: 0.03).bitir(0.44, rms: 0.1, son: 0.03)
        case .buz:
            let k = Kap(0.42); for i in 0..<7 { k.kip([0, 0.018, 0.03, 0.062, 0.08, 0.13, 0.19][i], [(1500 + 311 * Double((i * 3) % 7), 0.25, 0.035), (3300 + 420 * Double((i * 5) % 7), 0.1, 0.02)]) }
            return k.gur(0.25, .bant, 3400, 1500, 0.3, q: 0.9, tau: 0.06).oda(0.6, 0.25).bitir(0.5, son: 0.08)
        case .lazerHazir: return Kap(0.8).ton(0.78, 130, 780, 0.4, atak: 0.5, Dalga.testere[1], vib: (19, 0.02), birak: 0.03).ton(0.78, 196, 1170, 0.25, atak: 0.6, y, birak: 0.03).gur(0.78, .bant, 500, 2800, 0.3, q: 2, atak: 0.7, birak: 0.03).alcak(4500).bitir(0.6, son: 0.03)
        case .lazer: return Kap(0.85).ton(0.83, 98, 82, 0.6, tau: 0.6, atak: 0.006, Dalga.testere[3], vib: (31, 0.03), birak: 0.25).ton(0.83, 392, 294, 0.3, tau: 0.5, atak: 0.006, Dalga.testere[1], vib: (43, 0.025), birak: 0.25).gur(0.8, .bant, 1900, 700, 0.6, q: 0.8, tau: 0.35, birak: 0.25).ton(0.25, 170, 50, 1, tau: 0.08).doy(1.5).alcak(4800).bitir(0.76, son: 0.1)
        case .tukur: return Kap(0.17).gur(0.08, .bant, 2200, 900, 0.8, q: 1, tau: 0.022).ton(0.015, 0.14, 520, 170, 0.6, tau: 0.045, atak: 0.004, y, vib: (38, 0.08)).bitir(0.44, son: 0.03)
        }
    }
}
