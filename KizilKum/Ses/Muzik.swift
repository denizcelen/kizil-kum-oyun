import Foundation

/// Müzik motoru: Ezgiler.swift'teki notaları çalar. Her şey döngü uzunluğundaki dairesel tampona yazılır,
/// taşan kuyruk başa sarılır; bu yüzden döngü ek yeri yoktur.
extension Sentez {
    /// Makam dizileri: karardan uzaklık, koma (53 eşit parça = 1 oktav)
    enum Makam {
        case hicaz, ussak, kurdi, nikriz, huzzam, saba, hicazkar, nihavent
        var d: [Int] {
            switch self {
            case .hicaz: return [0, 5, 17, 22, 31, 35, 44]
            case .ussak: return [0, 7, 13, 22, 31, 35, 44]
            case .kurdi: return [0, 4, 13, 22, 31, 35, 44]
            case .nikriz: return [0, 9, 14, 26, 31, 40, 44]
            case .huzzam: return [0, 5, 14, 19, 31, 36, 45]
            case .saba: return [0, 8, 13, 18, 31, 35, 44]
            case .hicazkar: return [0, 5, 17, 22, 31, 36, 48]
            case .nihavent: return [0, 9, 13, 22, 31, 35, 44]
            }
        }
        func koma(_ i: Int) -> Int { let o = Int((Double(i) / 7).rounded(.down)); return 53 * o + d[i - 7 * o] }
    }

    enum Saz { case ud, kanun, santur, cam, kemik, ney, zurna, keman, koro, boru }

    /// Kim, kaç oktav yukarıda, ne kadar güçlü, nerede (−1 sol … 1 sağ)
    struct Ses1 { let saz: Saz; let oktav: Int; let g: Float; let yer: Float
        init(_ s: Saz, _ o: Int, _ g: Float, _ y: Float = 0) { saz = s; oktav = o; self.g = g; yer = y } }

    /// Bir cümle. ezgi: "derece[süs]:adım" (− = sus). Süs: c çarpma, m mordan, t tril, r mızrap tekrarı, k kaydırma. Dikey çizgi yalnız okumak için.
    struct Cumle { let makam: Makam; let ezgi: String; let kok: [Int]
        init(_ m: Makam, _ e: String, _ k: [Int]) { makam = m; ezgi = e; kok = k } }
    /// Cümlenin çalınışı: hangi cümle, hangi sazlar, ne kadar süslü (0…1), ritim çeşidi
    struct Bolum { let c: Int; let saz: [Ses1]; let sus: Double; let ritim: Int
        init(_ c: Int, _ s: [Ses1], _ u: Double = 0, _ r: Int = 0) { self.c = c; saz = s; sus = u; ritim = r } }

    struct Eser {
        var karar: Double            // Hz (derece 0)
        var adim: Double             // bir adım (onaltılık) kaç saniye
        var olcu: Int                // ölçüde kaç adım
        var cumle: [Cumle]           // hepsi 4 ölçü
        var form: [Bolum]
        var ped: Float = 0.5, pedAcik = 1400.0   // zemin yastığı: güç, parlaklık
        var eslik: [String] = [], eslikSaz = Ses1(.ud, 0, 0.3, -0.4)   // ölçü başına: 0-3 akor sesi, . boş
        var bas = "r", basG: Float = 0.8         // r kök, b beşli, o oktav, n üst komşu, a alt komşu, - sus, . uzat
        var ritim: [[String]]                    // çeşitler → satırlar
        var dolgu: [String]                      // her cümlenin son ölçüsü
        var gDavul: [String], gBas: String, gYay: String   // davul: olağan ölçü, cümle sonu; satırlar "/" ile ayrılır
        var oda = 1.9, islak: Float = 0.5, koyu: Float = 0.35
        var ruzgar: Float = 0                    // ortam rüzgârı
        var titrek: Double = 0.0                 // gerilim yaylısında titreme hızı (adım)
    }

    struct Nota { var bas: Int; var son: Int; var f: Double; var g: Float; var kay: Double? }

    static func muzik(_ m: Muzik, katman: Int) -> (sol: [Float], sag: [Float]) {
        let c = Calici(eser(m), tohum: UInt64(m.hashSira * 7 + 3))
        switch katman { case 0: c.ezgi(); case 1: c.ritim(); default: c.gerilim() }
        return c.bitir(katman)
    }
}

extension Muzik { fileprivate var hashSira: Int { Muzik.allCases.firstIndex(of: self)! } }

/// Dairesel tamponlara çalan orkestra
private final class Calici {
    typealias S = Sentez
    let e: S.Eser, n: Int, adimlar: Int, olcuSay: Int
    let sol: S.Uc, sag: S.Uc, yol: S.Uc    // yol: odaya giden
    var z: Zar, gur: UInt32 = 11
    let gecici: S.Uc, gecN = 44100 * 14

    init(_ e: S.Eser, tohum: UInt64) {
        self.e = e; z = Zar(tohum); olcuSay = e.form.count * 4; adimlar = olcuSay * e.olcu
        n = Int((Double(adimlar) * e.adim * S.hiz).rounded())
        func al(_ k: Int) -> S.Uc { let p = S.Uc.allocate(capacity: k); p.initialize(repeating: 0, count: k); return p }
        sol = al(n); sag = al(n); yol = al(n); gecici = al(gecN)
    }
    deinit { sol.deallocate(); sag.deallocate(); yol.deallocate(); gecici.deallocate() }

    func yer(_ adim: Double) -> Int { Int(adim * Double(n) / Double(adimlar)) }
    func frek(_ koma: Int, _ oktav: Int = 0) -> Double { e.karar * pow(2, Double(koma) / 53 + Double(oktav)) }

    /// Tek sesli parçayı dairesel karışıma ekler
    func ekle(_ p: S.Uc, _ uz: Int, _ bas: Int, _ g: Float, _ konum: Float, _ islak: Float) {
        let a = Double(konum + 1) * .pi / 4, gl = g * Float(cos(a)) * 1.414, gr = g * Float(sin(a)) * 1.414, gy = g * islak
        var w = ((bas % n) + n) % n, i = 0
        while i < uz {
            let k = min(uz - i, n - w)
            let l = sol + w, r = sag + w, y = yol + w, q = p + i
            for j in 0..<k { let x = q[j]; l[j] += x * gl; r[j] += x * gr; y[j] += x * gy }
            i += k; w = 0
        }
    }
    func temizle(_ k: Int) { gecici.update(repeating: 0, count: min(k, gecN)) }

    // MARK: ezgi notaları

    private struct Ham { var t: Double, u: Double, d: Int, sus: Character }

    private func coz(_ s: String) -> [Ham] {
        var t = 0.0, l: [Ham] = []
        for p in s.split(separator: " ") where p != "|" {
            let q = p.split(separator: ":"); let u = Double(q[1])!
            if q[0] != "-" {
                var ad = String(q[0]), su: Character = " "
                if let c = ad.last, c.isLetter { su = c; ad.removeLast() }
                l.append(Ham(t: t, u: u, d: Int(ad)!, sus: su))
            }
            t += u
        }
        precondition(Int(t) == 4 * e.olcu, "cümle uzunluğu \(t): \(s)")
        return l
    }

    /// Tekrarlarda ezgiyi süsler: uzun notayı komşusuyla böler, köprü kurar, vurguyu öne alır.
    private func cesitle(_ l: [Ham], _ m: Double) -> [Ham] {
        var c: [Ham] = []
        for (i, h) in l.enumerated() {
            let sonraki = i + 1 < l.count ? l[i + 1].d : h.d
            if h.u >= 4 && h.u <= 8 && h.sus == " " && z.sans(m) {
                let y = h.u / 2
                switch z.tam(4) {
                case 0: c += [Ham(t: h.t, u: y, d: h.d, sus: " "), Ham(t: h.t + y, u: y / 2, d: h.d + 1, sus: " "), Ham(t: h.t + y * 1.5, u: y / 2, d: h.d, sus: " ")]
                case 1 where abs(sonraki - h.d) >= 2: let o = h.d + (sonraki - h.d).signum(); c += [Ham(t: h.t, u: h.u - 2, d: h.d, sus: "c"), Ham(t: h.t + h.u - 2, u: 2, d: o, sus: " ")]
                case 2: c += [Ham(t: h.t, u: h.u, d: h.d, sus: "m")]
                default: c += [Ham(t: h.t, u: y * 1.5, d: h.d, sus: " "), Ham(t: h.t + y * 1.5, u: y / 2, d: h.d - (h.d > 0 ? 1 : 0), sus: " ")]
                }
            } else if h.u == 2 && h.sus == " " && z.sans(m * 0.3) {
                c += [Ham(t: h.t, u: 1, d: h.d, sus: " "), Ham(t: h.t + 1, u: 1, d: h.d + (z.sans(0.5) ? 1 : 0), sus: " ")]
            } else { c.append(h) }
        }
        return c
    }

    /// Süsleri küçük notalara açar, saniyeyi örneğe çevirir, insanca oynatır.
    private func notalar(_ l: [Ham], _ m: S.Makam, _ basAdim: Int, _ oktav: Int, telli: Bool) -> [S.Nota] {
        var c: [S.Nota] = [], onceki: Double?
        for h in l {
            let f = frek(m.koma(h.d), oktav), ust = frek(m.koma(h.d + 1), oktav)
            var a = yer(Double(basAdim) + h.t); let b = yer(Double(basAdim) + h.t + h.u)
            a += Int(z.ara(0, telli ? 260 : 120))
            let vurgu: Double = h.t.truncatingRemainder(dividingBy: Double(e.olcu)) == 0 ? 1 : h.t.truncatingRemainder(dividingBy: 4) == 0 ? 0.9 : 0.78
            let g = Float(vurgu * z.ara(0.9, 1.06)), kisa = Int(0.062 * S.hiz)
            switch h.sus {
            case "c": c.append(S.Nota(bas: a, son: a + kisa, f: ust, g: g * 0.7)); c.append(S.Nota(bas: a + kisa, son: b, f: f, g: g))
            case "m": c.append(S.Nota(bas: a, son: a + kisa, f: f, g: g)); c.append(S.Nota(bas: a + kisa, son: a + 2 * kisa, f: ust, g: g * 0.7)); c.append(S.Nota(bas: a + 2 * kisa, son: b, f: f, g: g * 0.95))
            case "t":
                let adet = max(4, Int(Double(b - a) / (0.085 * S.hiz)) / 2 * 2), bir = (b - a) / adet
                for i in 0..<adet - 1 { let s = i == adet - 2; c.append(S.Nota(bas: a + i * bir, son: s ? b : a + (i + 1) * bir, f: i % 2 == 0 ? f : ust, g: g * Float(0.7 + 0.25 * sin(.pi * Double(i) / Double(adet))))) }
            case "r":
                let adet = max(1, Int(h.u)), bir = (b - a) / adet
                for i in 0..<adet { c.append(S.Nota(bas: a + i * bir, son: a + (i + 1) * bir, f: f, g: g * (i == 0 ? 1 : 0.62))) }
            case "k": c.append(S.Nota(bas: a, son: b, f: f, g: g, kay: onceki))
            default:
                // telli sazda uzun nota arada bir mızrapla tazelenir
                if telli && h.u >= 6 && z.sans(0.55) { let o = (a + b) / 2; c.append(S.Nota(bas: a, son: o, f: f, g: g)); c.append(S.Nota(bas: o, son: b, f: f, g: g * 0.6)) }
                else { c.append(S.Nota(bas: a, son: b, f: f, g: g)) }
            }
            onceki = f
        }
        return c
    }

    // MARK: çalgılar

    func vurmali(_ s: S.Saz, _ l: [S.Nota], _ g: Float, _ konum: Float) {
        for o in l {
            gur &+= 1
            let t60: Double, birak: Double, islak: Float
            switch s {
            case .ud: t60 = min(2.4, 420 / o.f + 0.5); birak = 0.16; islak = 0.32
            case .kanun: t60 = min(2.6, 700 / o.f + 0.5); birak = 0.38; islak = 0.42
            case .kemik: t60 = 0.5; birak = 0.3; islak = 0.45
            case .cam: t60 = 2.2; birak = 0.7; islak = 0.6
            default: t60 = 2.0; birak = 0.55; islak = 0.5
            }
            let uz = min(gecN, min(Int(t60 * S.hiz), o.son - o.bas + Int(birak * 3 * S.hiz)))
            temizle(uz)
            let p = gecici
            switch s {
            case .ud:
                S.tel(p, uz, f: o.f, f0: o.kay, g: 0.62, t60: t60, parlak: 0.52, yer: 0.16, hisirti: 0.35, tohum: gur)
                S.tel(p, uz, f: o.f * 1.0018, f0: o.kay, g: 0.42, t60: t60 * 0.9, parlak: 0.46, yer: 0.21, hisirti: 0.35, tohum: gur &+ 900)
                var b1 = S.Suzgec(118, 2.2), b2 = S.Suzgec(265, 2.4), b3 = S.Suzgec(520, 1.6)
                for i in 0..<uz { let x = p[i]; p[i] = x * 0.62 + b1.bas(x).bant * 0.5 + b2.bas(x).bant * 0.75 + b3.bas(x).bant * 0.5 }
            case .kanun:
                S.tel(p, uz, f: o.f, f0: o.kay, g: 0.42, t60: t60, parlak: 0.86, yer: 0.11, hisirti: 0.12, tohum: gur)
                S.tel(p, uz, f: o.f * 1.0022, g: 0.34, t60: t60 * 0.85, parlak: 0.84, yer: 0.13, hisirti: 0.12, tohum: gur &+ 900)
                S.tel(p, uz, f: o.f * 0.9983, g: 0.3, t60: t60 * 0.92, parlak: 0.8, yer: 0.12, hisirti: 0.12, tohum: gur &+ 1800)
            case .santur: fm(p, uz, o.f, 0.34, 0.42, 3.0, 0.9); fm(p, uz, o.f * 1.003, 0.26, 0.5, 1.0, 0.6)
            case .cam: fm(p, uz, o.f, 0.36, 0.55, 3.53, 0.55); fm(p, uz, o.f * 2.004, 0.12, 0.3, 1.41, 0.8)
            default: S.kipler(p, uz, [(o.f, 0.62, 0.11), (o.f * 3.9, 0.2, 0.035), (o.f * 9.2, 0.07, 0.012)])   // kemik
            }
            // nota bitince yumuşak bırakış
            let bit = min(uz, o.son - o.bas), sn = Float(exp(-1 / (birak * S.hiz))); var k: Float = 1
            if bit < uz { for i in bit..<uz { k *= sn; p[i] *= k } }
            let u = min(uz, 700); for i in 0..<u { p[uz - 1 - i] *= Float(i) / Float(u) }
            for i in 0..<24 { p[i] *= Float(i) / 24 }
            ekle(p, uz, o.bas, g * o.g, konum + (s == .cam || s == .santur ? Float(z.ara(-0.35, 0.35)) : 0), islak)
        }
    }
    private func fm(_ p: S.Uc, _ n: Int, _ f: Double, _ g: Float, _ tau: Double, _ oran: Double, _ ind: Double) {
        let s = S.Dalga.sinus, a = S.adim(f), m = S.adim(f * oran), sn = Float(exp(-1 / (tau * S.hiz))), si = Float(exp(-1 / (tau * 0.3 * S.hiz)))
        var fa: UInt32 = 0, fb: UInt32 = 0, k = g; let kis: Double = f > 900 ? 900 / f : 1; var ix: Float = Float(ind * kis * 683565275.6)   // 2^32/2π
        for i in 0..<n { p[i] += S.oku(s, fa &+ UInt32(truncatingIfNeeded: Int64(ix * S.oku(s, fb)))) * k; fa &+= a; fb &+= m; k *= sn; ix *= si }
    }

    /// Üflemeli, yaylı, insan sesi: cümle tek nefeste çalınır; perde kayar, titreşim uzun notada açılır.
    func soluklu(_ s: S.Saz, _ l: [S.Nota], _ g: Float, _ konum: Float) {
        guard let ilk = l.first, let enSon = l.last else { return }
        let bas = ilk.bas - 441, uz = min(gecN, enSon.son - bas + Int(0.5 * S.hiz))
        temizle(uz)
        let ortF = l.map(\.f).max()!, tst = S.Dalga.testereSec(ortF)
        struct T { var a: S.Tablo, b: S.Tablo, nefes: Float, vibH: Double, vibD: Double, atak: Double, birak: Double, kay: Double, es: Double, kes: (Double, Double), sekil: [(Double, Double, Float)], dil: Float, islak: Float }
        let t: T
        switch s {
        case .ney: t = T(a: S.Dalga.ney1, b: S.Dalga.ney2, nefes: 0.17, vibH: 4.9, vibD: 0.011, atak: 0.05, birak: 0.09, kay: 0.028, es: 0, kes: (900, 3600), sekil: [], dil: 0.62, islak: 0.6)
        case .zurna: t = T(a: tst, b: tst, nefes: 0.05, vibH: 6.1, vibD: 0.009, atak: 0.018, birak: 0.05, kay: 0.016, es: 0.0015, kes: (1500, 3800), sekil: [(1150, 2.2, 0.55), (2600, 2.6, 0.3)], dil: 0.4, islak: 0.4)
        case .keman: t = T(a: tst, b: tst, nefes: 0.05, vibH: 5.6, vibD: 0.008, atak: 0.055, birak: 0.09, kay: 0.03, es: 0.0032, kes: (700, 3300), sekil: [(480, 1.6, 0.4), (1500, 2, 0.25)], dil: 0.7, islak: 0.5)
        case .koro: t = T(a: tst, b: tst, nefes: 0.10, vibH: 5.0, vibD: 0.009, atak: 0.13, birak: 0.18, kay: 0.05, es: 0.0065, kes: (500, 1700), sekil: [(680, 4, 1.0), (1120, 5, 0.7), (2600, 5, 0.18)], dil: 0.8, islak: 0.75)
        default: t = T(a: tst, b: tst, nefes: 0.03, vibH: 5.2, vibD: 0.004, atak: 0.045, birak: 0.09, kay: 0.014, es: 0.0028, kes: (320, 2600), sekil: [], dil: 0.45, islak: 0.5)   // boru
        }
        let K = 32, sn = Double(K) / S.hiz
        let kp = 1 - exp(-sn / t.kay), ka = Float(1 - exp(-sn / t.atak)), kb = Float(1 - exp(-sn / t.birak))
        gur &+= 1
        var r = S.Gur(gur &* 31), nf = S.Suzgec(ilk.f * 2, 1.4), kes = S.Suzgec(1000, 0.8), sk = t.sekil.map { S.Suzgec($0.0, $0.1) }
        let sg = t.sekil.map { $0.2 }
        var perde = log2(ilk.f) - (s == .ney ? 0.05 : 0.01), hedef = log2(ilk.f), gen: Float = 0, ni = 0, i = 0, vf = 0.0, f1: UInt32 = 0, f2: UInt32 = 1 << 30
        let p = gecici, ikili = t.es > 0
        while i < uz {
            let m = bas + i
            while ni + 1 < l.count && l[ni + 1].bas <= m { ni += 1 }
            let o = l[ni], icinde = m >= o.bas && m < o.son, gecen = Double(m - o.bas) / S.hiz
            if icinde { hedef = log2(o.f) }
            let kisalik = o.son - o.bas < 5000
            let kalan = o.son - m
            var hg: Float = icinde ? o.g : 0
            if icinde && !kisalik && kalan < 900 { hg *= t.dil }     // dil vuruşu: notalar arası küçük nefes
            gen += (hg - gen) * (hg > gen ? ka : kb)
            perde += (hedef - perde) * kp
            vf += sn * t.vibH; if vf > 1 { vf -= 1 }
            let vd = t.vibD * min(1, max(0, (gecen - 0.22) / 0.4)), f = pow(2, perde + vd * sin(2 * .pi * vf) * 1.44)
            let a1 = S.adim(f * (1 + t.es)), a2 = S.adim(f * (1 - t.es)), kr = min(1, gen * gen)
            kes.ayar(t.kes.0 + (t.kes.1 - t.kes.0) * Double(gen), 0.8); nf.ayar(min(f * 2.02, 6000), 1.6)
            let son = min(uz, i + K), g0 = gen
            if ikili {
                for k in i..<son {
                    var x = (S.oku(t.a, f1) + S.oku(t.b, f2)) * 0.5 * g0; f1 &+= a1; f2 &+= a2
                    x += nf.bas(r.al()).bant * t.nefes * g0
                    x = kes.bas(x).al
                    var y = x * (sk.isEmpty ? 1 : 0.45)
                    for q in 0..<sk.count { y += sk[q].bas(x).bant * sg[q] }
                    p[k] = y
                }
            } else {
                for k in i..<son {
                    let x = (S.oku(t.a, f1) * (1 - kr) + S.oku(t.b, f1) * kr) * g0; f1 &+= a1
                    p[k] = kes.bas(x + nf.bas(r.al()).bant * t.nefes * g0 * 2.2).al
                }
            }
            i = son
        }
        // 32'lik basamakları eriten hafif düzleştirme + kuyruk
        var y: Float = 0; for k in 0..<uz { y += (p[k] - y) * 0.75; p[k] = y }
        let u = min(uz, 3000); for k in 0..<u { p[uz - 1 - k] *= Float(k) / Float(u) }
        ekle(p, uz, bas, g * 0.55, konum, t.islak)
    }

    // MARK: katman 0 — ortam + ezgi

    /// Kökün üstündeki doğal ses: tam beşli varsa beşli, yoksa oktav
    func acik(_ m: S.Makam, _ k: Int) -> [Int] {
        let a = m.koma(k), b = m.koma(k + 4)
        return b - a >= 30 && b - a <= 32 ? [a, b, a + 53] : [a, a + 53]
    }
    /// Peş kökü duyulur bölgede tutar
    func kokOktav(_ koma: Int, _ enAz: Double) -> Double { var f = frek(koma); while f >= enAz * 2 { f /= 2 }; while f < enAz { f *= 2 }; return f }

    func yastik(_ g: Float, _ acikFc: Double) {
        let ol = e.olcu
        for (bi, b) in e.form.enumerated() {
            let c = e.cumle[b.c]
            var o = 0
            while o < 4 {
                var u = 1; while o + u < 4 && c.kok[o + u] == c.kok[o] { u += 1 }
                let bas = yer(Double((bi * 4 + o) * ol)), uz = min(gecN, yer(Double(u * ol)) + Int(0.9 * S.hiz)), kom = acik(c.makam, c.kok[o])
                let k0 = kokOktav(kom[0], 105)
                for taraf in 0..<2 {
                    temizle(uz)
                    for (si, k) in kom.enumerated() {
                        let f = k0 * pow(2, Double(k - kom[0]) / 53), t = S.Dalga.testere[f > 300 ? 0 : 1]
                        for x in 0..<2 {
                            let a = S.adim(f * (1 + (x == 0 ? 0.0021 : -0.0017) * (taraf == 0 ? 1 : -1.4))), gg = [0.3, 0.2, 0.13][min(2, si)] as Float
                            var faz = UInt32(truncatingIfNeeded: z.next())
                            for i in 0..<uz { gecici[i] += S.oku(t, faz) * gg; faz &+= a }
                        }
                    }
                    var s1 = S.Suzgec(acikFc, 0.7), i = 0
                    let at = Float(1 / (0.75 * S.hiz)), br = Float(1 / (0.9 * S.hiz)), p0 = z.bir()
                    while i < uz {
                        s1.ayar(acikFc * (0.75 + 0.35 * sin(2 * .pi * (p0 + Double(i) / S.hiz * 0.13))), 0.7)
                        for k in i..<min(uz, i + 64) { let a = min(1, Float(k) * at), b = min(1, Float(uz - k) * br); gecici[k] = s1.bas(gecici[k]).al * a * (2 - a) * b * (2 - b) }
                        i += 64
                    }
                    ekle(gecici, uz, bas, g, taraf == 0 ? -0.8 : 0.8, 0.35)
                }
                o += u
            }
        }
    }

    func ruzgar(_ g: Float) {
        // iki esinti, her biri döngüde tam sığar
        let parca = 5, uz0 = n / parca
        for i in 0..<parca * 2 {
            let uz = min(gecN, uz0 * 2 - 100), fc = z.ara(280, 620); gur &+= 1
            var r = S.Gur(gur &* 77), s = S.Suzgec(fc, 1.6), k = 0
            while k < uz {
                let q = Double(k) / Double(uz); s.ayar(fc * (1 + 0.8 * sin(.pi * q)), 1.6)
                let a = Float(pow(sin(.pi * q), 2)); let son = min(uz, k + 64)
                for j in k..<son { gecici[j] = s.bas(r.al()).bant * a }
                k = son
            }
            ekle(gecici, uz, i * uz0 / 2, g, Float(z.ara(-0.8, 0.8)), 0.3)
        }
    }

    func eslikCal() {
        if e.eslik.isEmpty { return }
        let sz = e.eslikSaz
        for (bi, b) in e.form.enumerated() {
            let c = e.cumle[b.c]
            for o in 0..<4 {
                let kal = Array(e.eslik[(bi + o) % e.eslik.count]), k = c.kok[o], a = c.makam.koma(k), ac = acik(c.makam, k)
                let ucl = c.makam.koma(k + 2) - a
                // akor sesleri: kök, beşli (ya da dörtlü yerine oktav), oktav, oktav+üçlü (temizse)
                let temiz = ucl == 13 || ucl == 14 || ucl == 17 || ucl == 18, ust: Int = a + 53 + (temiz ? ucl : 53)
                let akor: [Int] = [a, ac.count == 3 ? ac[1] : a + 53, a + 53, ust]
                var l: [S.Nota] = []
                for (j, h) in kal.enumerated() { guard let v = h.wholeNumberValue else { continue }
                    var u = 1; while j + u < kal.count && kal[j + u] == "." { u += 1 }
                    if z.sans(0.06) { continue }
                    let t = yer(Double((bi * 4 + o) * e.olcu + j)) + Int(z.ara(0, 300)); var f = frek(akor[v], sz.oktav)
                    while f < 130 { f *= 2 }
                    l.append(S.Nota(bas: t, son: t + yer(Double(min(u, 6))), f: f, g: Float((j % 4 == 0 ? 0.9 : 0.68) * z.ara(0.85, 1.1)))) }
                vurmali(sz.saz, l, sz.g, sz.yer)
            }
        }
    }

    func ezgi() {
        if e.ped > 0 { yastik(e.ped * 0.55, e.pedAcik) }
        if e.ruzgar > 0 { ruzgar(e.ruzgar) }
        eslikCal()
        for (bi, b) in e.form.enumerated() {
            let c = e.cumle[b.c]; var l = coz(c.ezgi)
            if b.sus > 0 { l = cesitle(l, b.sus) }
            for s in b.saz {
                let telli: Bool; switch s.saz { case .ud, .kanun, .santur, .cam, .kemik: telli = true; default: telli = false }
                let no = notalar(l, c.makam, bi * 4 * e.olcu, s.oktav, telli: telli)
                if telli { vurmali(s.saz, no, s.g, s.yer) } else { soluklu(s.saz, no, s.g, s.yer) }
            }
        }
    }

    // MARK: katman 1 — ritim + bas

    private var tk: [Character: ([Float], Float, Float, Float)] = [:]   // örnek, güç, yer, ıslaklık
    private func takim() {
        func yap(_ sure: Double, _ f: (S.Uc, Int) -> Void) -> [Float] {
            let u = Int(sure * S.hiz); var b = [Float](repeating: 0, count: u)
            b.withUnsafeMutableBufferPointer { f($0.baseAddress!, u) }
            for i in 0..<min(u, 600) { b[u - 1 - i] *= Float(i) / 600 }
            return b
        }
        func deri(_ p: S.Uc, _ u: Int, _ f0: Double, _ f1: Double, _ dus: Double, _ tau: Double, _ g: Float, _ doy: Float) {
            var faz: UInt32 = 0, a = g; let sn = Float(exp(-1 / (tau * S.hiz))), d = exp(-16 / (dus * S.hiz)); var x = f0 - f1, i = 0
            while i < u { let st = S.adim(f1 + x); for k in i..<min(u, i + 16) { let v: Float = S.oku(S.Dalga.yumusak, faz) * a * doy; p[k] += tanhf(v) * min(1, Float(k) * 0.03); faz &+= st; a *= sn }; x *= d; i += 16 }
        }
        func his(_ p: S.Uc, _ u: Int, _ fc: Double, _ q: Double, _ tau: Double, _ g: Float, _ atak: Float = 0.05, yuk: Bool = false) {
            gur &+= 1; var r = S.Gur(gur &* 53), s = S.Suzgec(fc, q), a = g; let sn = Float(exp(-1 / (tau * S.hiz)))
            for i in 0..<min(u, Int(tau * 9 * S.hiz)) { let v = s.bas(r.al()); p[i] += (yuk ? v.yuk : v.bant) * a * min(1, Float(i) * atak); a *= sn }
        }
        let dum = yap(0.55) { p, u in deri(p, u, 190, 92, 0.022, 0.12, 0.85, 1.7); S.kipler(p, u, [(212, 0.24, 0.05), (331, 0.18, 0.035), (478, 0.1, 0.025)]); his(p, u, 900, 0.7, 0.01, 0.7) }
        let tek = yap(0.22) { p, u in S.kipler(p, u, [(412, 0.22, 0.04), (905, 0.4, 0.034), (1480, 0.3, 0.026), (2260, 0.2, 0.018), (3350, 0.1, 0.012)]); his(p, u, 3400, 0.8, 0.012, 0.55, 0.2) }
        let ka = yap(0.16) { p, u in S.kipler(p, u, [(480, 0.18, 0.026), (1080, 0.3, 0.02), (1820, 0.2, 0.014)]); his(p, u, 2700, 0.8, 0.008, 0.4, 0.2) }
        let tokat = yap(0.2) { p, u in S.kipler(p, u, [(640, 0.3, 0.02), (1250, 0.25, 0.014)]); his(p, u, 1700, 0.7, 0.028, 0.95, 0.2) }
        let bendir = yap(0.7) { p, u in deri(p, u, 140, 88, 0.03, 0.18, 0.8, 1.6); S.kipler(p, u, [(196, 0.2, 0.08), (318, 0.14, 0.05)]); his(p, u, 1500, 0.8, 0.13, 0.4, 0.02); his(p, u, 600, 0.7, 0.01, 0.5) }
        let zil = yap(0.3) { p, u in S.kipler(p, u, [(4870, 0.12, 0.05), (6130, 0.1, 0.06), (7420, 0.08, 0.045), (8890, 0.05, 0.04)]); his(p, u, 6500, 0.7, 0.035, 0.32, 0.02, yuk: true) }
        let sis = yap(0.12) { p, u in his(p, u, 5200, 0.8, 0.022, 0.5, 0.004) }
        let kem = yap(0.16) { p, u in S.kipler(p, u, [(1190, 0.5, 0.028), (2950, 0.22, 0.014), (5100, 0.1, 0.008)]) }
        let kem2 = yap(0.16) { p, u in S.kipler(p, u, [(880, 0.5, 0.032), (2310, 0.2, 0.014)]) }
        let davul = yap(0.95) { p, u in deri(p, u, 165, 68, 0.035, 0.24, 1, 2.4); S.kipler(p, u, [(172, 0.25, 0.09), (287, 0.2, 0.06), (433, 0.14, 0.04)]); his(p, u, 480, 0.7, 0.045, 1.2); his(p, u, 2100, 0.8, 0.006, 0.5, 0.2) }
        let tom = yap(0.6) { p, u in deri(p, u, 190, 104, 0.03, 0.16, 0.9, 1.5); his(p, u, 700, 0.7, 0.02, 0.7) }
        let cubuk = yap(0.1) { p, u in S.kipler(p, u, [(1720, 0.3, 0.011), (2600, 0.22, 0.008)]); his(p, u, 3000, 0.8, 0.009, 0.5, 0.2) }
        tk = ["D": (dum, 0.9, 0, 0.12), "d": (dum, 0.5, 0, 0.12), "T": (tek, 1.7, 0.25, 0.22), "t": (tek, 1.0, 0.25, 0.22), "k": (ka, 1.05, -0.25, 0.2), "S": (tokat, 1.3, 0.1, 0.3),
              "B": (bendir, 0.9, -0.15, 0.25), "b": (bendir, 0.45, -0.15, 0.25), "Z": (zil, 0.8, 0.55, 0.3), "z": (zil, 0.42, 0.55, 0.3), "s": (sis, 0.75, -0.55, 0.12),
              "X": (kem, 0.8, 0.5, 0.4), "x": (kem2, 0.65, -0.5, 0.4), "G": (davul, 1, 0, 0.3), "g": (davul, 0.5, 0, 0.3), "O": (tom, 0.75, 0.35, 0.3), "o": (tom, 0.42, -0.35, 0.3), "c": (cubuk, 0.9, 0.4, 0.25)]
    }
    func vur(_ satir: String, _ olcu: Int, _ g: Float) {
        for (j, h) in satir.enumerated() { guard let v = tk[h] else { continue }
            let t = yer(Double(olcu * e.olcu + j)) + Int(z.ara(0, 170)), gg = g * v.1 * Float(z.ara(0.86, 1.08))
            v.0.withUnsafeBufferPointer { ekle(S.Uc(mutating: $0.baseAddress!), $0.count, t, gg, v.2, v.3) }
        }
    }

    /// Bas satırı; sert: dişli (gerilim), değilse yuvarlak telli bas
    func basCal(_ satir: String, _ g: Float, enAz: Double, sert: Bool) {
        let kal = Array(satir)
        for (bi, b) in e.form.enumerated() { let c = e.cumle[b.c]
            for o in 0..<4 { let k = c.kok[o], kok = c.makam.koma(k), f0 = kokOktav(kok, enAz)
                for (j, h) in kal.enumerated() where h != "." && h != "-" {
                    var u = 1; while j + u < kal.count && kal[j + u] == "." { u += 1 }
                    let kom: Int
                    switch h { case "b": let ac = acik(c.makam, k); kom = ac.count == 3 ? 31 : 0; case "o": kom = 53; case "n": kom = c.makam.koma(k + 1) - kok; case "a": kom = c.makam.koma(k - 1) - kok; default: kom = 0 }
                    let f = f0 * pow(2, Double(kom) / 53), t = yer(Double((bi * 4 + o) * e.olcu + j)), ic = yer(Double(u)), uz = min(gecN, ic + Int(0.09 * S.hiz))
                    let tb = sert ? S.Dalga.testere[3] : S.Dalga.testere[1], a1 = S.adim(f * (sert ? 1.004 : 1)), a2 = S.adim(f * (sert ? 0.996 : 2.0)), t2 = sert ? tb : S.Dalga.sinus
                    var s1 = S.Suzgec(800, 0.9), fa: UInt32 = 0, fb: UInt32 = sert ? 1 << 29 : 0, i = 0, a: Float = 1; let sn = Float(exp(-1 / ((sert ? 0.22 : 0.42) * S.hiz)))
                    let k2: Float = sert ? 0.6 : 0.35
                    while i < uz {
                        s1.ayar((sert ? 700 : 520) + (sert ? 2300 : 1700) * exp(-Double(i) / S.hiz / (sert ? 0.09 : 0.08)), sert ? 1.2 : 0.8)
                        for q in i..<min(uz, i + 32) {
                            let br = q < ic ? 1 : Float(uz - q) / Float(uz - ic)
                            gecici[q] = s1.bas(S.oku(tb, fa) + S.oku(t2, fb) * k2).al * a * br * min(1, Float(q) * 0.006); fa &+= a1; fb &+= a2; a *= sn
                        }
                        i += 32
                    }
                    ekle(gecici, uz, t, g * (j == 0 ? 1 : 0.84), 0, 0.06)
                }
            }
        }
    }

    func ritim() {
        takim()
        for (bi, b) in e.form.enumerated() { for o in 0..<4 {
            let r = e.ritim[b.ritim % e.ritim.count]
            for (si, s) in r.enumerated() {
                let dolgu = o == 3 && si == 0 && !e.dolgu.isEmpty
                vur(dolgu ? e.dolgu[bi % e.dolgu.count] : s, bi * 4 + o, 0.8)
            }
        } }
        if e.basG > 0 { basCal(e.bas, e.basG * 0.36, enAz: 78, sert: false) }
    }

    // MARK: katman 2 — gerilim

    func gerilim() {
        takim()
        let ol = e.olcu
        for (bi, b) in e.form.enumerated() {
            let c = e.cumle[b.c]
            for o in 0..<4 {
                for s in e.gDavul[o == 3 && e.gDavul.count > 1 ? 1 : 0].split(separator: "/") { vur(String(s), bi * 4 + o, 0.75) }
                // yaylı ostinato: kısa kesik yaylar, kök–oktav–beşli
                let k = c.kok[o], ac = acik(c.makam, k), kal = Array(e.gYay); var l: [S.Nota] = []
                for (j, h) in kal.enumerated() where h != "." {
                    let ko: Int
                    switch h { case "1": ko = ac.count == 3 ? ac[1] : ac[0]; case "2": ko = ac[0] + 53; case "n": ko = c.makam.koma(k + 1); case "u": ko = c.makam.koma(k + 1) + 53; default: ko = ac[0] }
                    var u = 1; while j + u < kal.count && kal[j + u] == "." { u += 1 }
                    let t = yer(Double((bi * 4 + o) * ol + j)); let f = kokOktav(ac[0], 196) * pow(2, Double(ko - ac[0]) / 53)
                    l.append(S.Nota(bas: t, son: t + Int(Double(yer(Double(u))) * 0.72), f: f, g: j % 4 == 0 ? 1 : 0.74))
                }
                if !l.isEmpty { soluklu(.keman, l, 1.45, o % 2 == 0 ? -0.35 : -0.3) }
            }
            // yükselen titrek yaylı: cümle boyunca gerilir, sonunda rüzgâr süpürür
            titrekYay(bi, c)
            supur(bi)
        }
        basCal(e.gBas, 0.36, enAz: 78, sert: true)
    }

    private func titrekYay(_ bi: Int, _ c: S.Cumle) {
        for o in 0..<4 {
            let ac = acik(c.makam, c.kok[o]), bas = yer(Double((bi * 4 + o) * e.olcu)), uz = min(gecN, yer(Double(e.olcu)) + Int(0.12 * S.hiz)), f0 = kokOktav(ac[0], 392)
            temizle(uz)
            let hiz = Double(adimlar) / Double(n) * (e.titrek > 0 ? e.titrek : 1)
            for (i, k) in ac.prefix(2).enumerated() { let f = f0 * pow(2, Double(k - ac[0]) / 53), t = S.Dalga.testereSec(f)
                for d in [0.997, 1.0034] { let a = S.adim(f * d); var faz = UInt32(truncatingIfNeeded: z.next()); let gg: Float = i == 0 ? 0.25 : 0.18; for q in 0..<uz { gecici[q] += S.oku(t, faz) * gg; faz &+= a } } }
            var s = S.Suzgec(1600, 0.7), faz: UInt32 = 0; let tt = UInt32(hiz * 4294967296), guc0 = 0.35 + 0.2 * Float(o), kn = Float(0.12 * S.hiz)
            s.ayar(1300 + 350 * Double(o), 0.7)
            for q in 0..<uz {
                let tr = 0.62 + 0.38 * S.oku(S.Dalga.sinus, faz &+ (1 << 30)); faz &+= tt
                let g = guc0 + 0.2 * Float(q) / Float(uz)
                gecici[q] = s.bas(gecici[q]).al * tr * g * min(1, Float(q) / kn) * min(1, Float(uz - q) / kn)
            }
            ekle(gecici, uz, bas, 1.15, 0.45, 0.5)
        }
    }
    private func supur(_ bi: Int) {
        let uz = yer(Double(e.olcu)), son = yer(Double((bi + 1) * 4 * e.olcu)); gur &+= 1
        var r = S.Gur(gur &* 91), s = S.Suzgec(400, 1.2), i = 0
        while i < uz { let q = Double(i) / Double(uz); s.ayar(350 * pow(9, q), 1.2); let a = Float(q * q * q) * min(1, Float(uz - i) / 900) * 0.3
            for k in i..<min(uz, i + 32) { gecici[k] = s.bas(r.al()).bant * a }; i += 32 }
        ekle(gecici, uz, son - uz, 1, bi % 2 == 0 ? -0.3 : 0.3, 0.4)
    }

    // MARK: karışım

    func bitir(_ katman: Int) -> (sol: [Float], sag: [Float]) {
        // yankı: iki yana sekizlik gecikme (dairesel) + oda (sondan ısıtılmış)
        if katman == 0 {
            for (k, g, sg) in [(3, 0.20, 0), (6, 0.11, 1), (9, 0.06, 0)] as [(Int, Float, Int)] {
                let d = yer(Double(k)), h = sg == 0 ? sol : sag
                for i in 0..<d { h[i] += yol[i + n - d] * g }
                for i in d..<n { h[i] += yol[i - d] * g }
            }
        }
        S.oda(yol, n, sol: sol, sag: sag, t60: katman == 1 ? min(1.1, e.oda * 0.6) : e.oda, boyut: katman == 1 ? 0.8 : 1, koyu: e.koyu, kazanc: e.islak * (katman == 1 ? 0.6 : 1), isit: Int(e.oda * 2 * S.hiz))
        // tavanların toplamı 0.95: üç katman hangi anda olursa olsun taşmaz
        let hedef: Float = [0.107, 0.088, 0.075][katman], tavan: Float = [0.36, 0.32, 0.27][katman]
        let altKis: Float = katman == 0 ? 0 : 0.78      // telefon hoparlörü veremediği en alt bandı boşuna taşımasın
        var kare: Float = 0
        for h in [sol, sag] {   // alt temizliği (dairesel ısıtmalı)
            var s = S.Suzgec(katman == 0 ? 85 : 55, 0.7), a = S.Suzgec(125, 0.6)
            for i in (n - 22050)..<n { _ = a.bas(s.bas(h[i]).yuk) }
            for i in 0..<n { var v = s.bas(h[i]).yuk; v -= a.bas(v).al * altKis; h[i] = v; kare += v * v }
        }
        let g = hedef / max(1e-6, (kare / Float(2 * n)).squareRoot())
        sinirla(g, tavan)
        func ver(_ p: S.Uc) -> [Float] { [Float](unsafeUninitializedCapacity: n) { b, c in b.baseAddress!.initialize(from: p, count: n); c = n } }
        return (ver(sol), ver(sag))
    }

    /// İleri bakışlı, dairesel tepe sınırlayıcı: ezmeden, ses rengi bozulmadan
    private func sinirla(_ g: Float, _ tavan: Float) {
        let B = 64, m = (n + B - 1) / B
        var ist = [Float](repeating: 1, count: m)
        for b in 0..<m { var t: Float = 0; for i in b * B..<min(n, (b + 1) * B) { t = max(t, max(abs(sol[i]), abs(sag[i]))) }; ist[b] = min(1, tavan / max(1e-9, t * g)) }
        var kaz = [Float](repeating: 1, count: m)      // kaz[b]: b bloğunun BAŞINDAKİ kazanç; iki komşunun en küçüğü
        for b in 0..<m { kaz[b] = min(ist[b], ist[(b + m - 1) % m]) }
        let bir: Float = 0.022, atak: Float = 0.25
        for i in 0..<2 * m { let b = i % m, o = (b + m - 1) % m; kaz[b] = min(kaz[b], kaz[o] + (1 - kaz[o]) * bir) }
        for i in stride(from: 2 * m - 1, through: 0, by: -1) { let b = i % m, o = (b + 1) % m; kaz[b] = min(kaz[b], kaz[o] + (1 - kaz[o]) * atak) }
        for b in 0..<m { let a = b * B, s = min(n, a + B), k0 = kaz[b] * g, dk = (kaz[(b + 1) % m] * g - k0) / Float(s - a)
            for i in a..<s { let k = k0 + dk * Float(i - a); sol[i] *= k; sag[i] *= k } }
    }
}
