import Foundation

// Vektör çizim dili. Aynı tanım iPhone'da CoreGraphics ile dokuya, bu makinede SVG'ye dönüşür.
// Koordinat: (0,0) = parçanın MENTEŞESİ, y AŞAĞI. Birim = ekran noktası (oyundaki gerçek boy).

struct Renk: Equatable {
    var r: Double, g: Double, b: Double, a: Double
    init(_ h: UInt32, _ a: Double = 1) { r = Double(h >> 16 & 255) / 255; g = Double(h >> 8 & 255) / 255; b = Double(h & 255) / 255; self.a = a }
    init(r: Double, g: Double, b: Double, a: Double = 1) { self.r = r; self.g = g; self.b = b; self.a = a }
    func saydam(_ x: Double) -> Renk { Renk(r: r, g: g, b: b, a: x) }
    func karis(_ o: Renk, _ t: Double) -> Renk { Renk(r: r + (o.r - r) * t, g: g + (o.g - g) * t, b: b + (o.b - b) * t, a: a + (o.a - a) * t) }
    func koyu(_ t: Double = 0.25) -> Renk { karis(Renk(r: 0.07, g: 0.02, b: 0.08, a: a), t) }
    func acik(_ t: Double = 0.25) -> Renk { karis(Renk(r: 1, g: 0.98, b: 0.92, a: a), t) }
    /// Hafif kırmızı-yeşil ayrım güçlüğü için: kaybolan farkın bir kısmını maviye ve parlaklığa taşır (bütün çizimlere uygulanır)
    static let destek = 0.42
    var ayirt: Renk {
        let R = 0.367322 * r + 0.860646 * g - 0.227968 * b, G = 0.280085 * r + 0.672501 * g + 0.047413 * b, er = (r - R) * Renk.destek, eg = (g - G) * Renk.destek
        return Renk(r: min(max(r, 0), 1), g: min(max(g + er * 0.35 + eg * 0.2, 0), 1), b: min(max(b + er * 0.75, 0), 1), a: a)
    }
    static let beyaz = Renk(0xFFFFFF), siyah = Renk(0x000000), bos = Renk(0, 0)
}

enum Dolgu {
    case duz(Renk)
    /// a noktasından b noktasına; duraklar 0...1
    case dogrusal(V, V, [(Double, Renk)])
    case radyal(V, Double, [(Double, Renk)])
}

enum YolAdim { case git(V), cizgi(V), kubik(V, V, V), kapat }

struct Yol {
    var adimlar: [YolAdim] = []
    init() {}
    mutating func git(_ x: Double, _ y: Double) { adimlar.append(.git(V(x, y))) }
    mutating func cizgi(_ x: Double, _ y: Double) { adimlar.append(.cizgi(V(x, y))) }
    mutating func kubik(_ a: V, _ b: V, _ c: V) { adimlar.append(.kubik(a, b, c)) }
    mutating func kapat() { adimlar.append(.kapat) }

    static func cokgen(_ n: [V], kapali: Bool = true) -> Yol {
        var y = Yol(); for (i, p) in n.enumerated() { y.adimlar.append(i == 0 ? .git(p) : .cizgi(p)) }; if kapali { y.kapat() }; return y
    }
    /// Noktalardan geçen yumuşak eğri (organik biçimler için). gerginlik 0 = köşeli, 1 = çok yumuşak
    static func egri(_ n: [V], kapali: Bool = true, gerginlik: Double = 1) -> Yol {
        guard n.count > 2 else { return cokgen(n, kapali: kapali) }
        var y = Yol(); let k = n.count; y.adimlar.append(.git(n[0]))
        func p(_ i: Int) -> V { kapali ? n[(i % k + k) % k] : n[min(max(i, 0), k - 1)] }
        for i in 0..<(kapali ? k : k - 1) {
            let a = p(i - 1), b = p(i), c = p(i + 1), d = p(i + 2)
            y.kubik(b + (c - a) * (gerginlik / 6), c - (d - b) * (gerginlik / 6), c)
        }
        if kapali { y.kapat() }; return y
    }
    static func elips(_ m: V, _ rx: Double, _ ry: Double, don a: Double = 0) -> Yol {
        let k = 0.5522847498; var y = Yol()
        func t(_ x: Double, _ z: Double) -> V { m + V(x * rx, z * ry).don(a * derece) }
        y.adimlar = [.git(t(1, 0)), .kubik(t(1, k), t(k, 1), t(0, 1)), .kubik(t(-k, 1), t(-1, k), t(-1, 0)), .kubik(t(-1, -k), t(-k, -1), t(0, -1)), .kubik(t(k, -1), t(1, -k), t(1, 0)), .kapat]
        return y
    }
    static func daire(_ m: V, _ r: Double) -> Yol { elips(m, r, r) }
    /// Merkezi m olan yuvarlak köşeli dikdörtgen
    static func kutu(_ m: V, _ en: Double, _ boy: Double, kose r0: Double = 0, don a: Double = 0) -> Yol {
        let w = en / 2, h = boy / 2, r = min(r0, w, h), k = r * 0.4477; var y = Yol()
        func t(_ x: Double, _ z: Double) -> V { m + V(x, z).don(a * derece) }
        y.adimlar = [.git(t(-w + r, -h)), .cizgi(t(w - r, -h)), .kubik(t(w - k, -h), t(w, -h + k), t(w, -h + r)), .cizgi(t(w, h - r)), .kubik(t(w, h - k), t(w - k, h), t(w - r, h)),
                     .cizgi(t(-w + r, h)), .kubik(t(-w + k, h), t(-w, h - k), t(-w, h - r)), .cizgi(t(-w, -h + r)), .kubik(t(-w, -h + k), t(-w + k, -h), t(-w + r, -h)), .kapat]
        return y
    }
    static func yildiz(_ m: V, _ dis: Double, _ ic: Double, _ kol: Int, don a: Double = -90) -> Yol {
        cokgen((0..<kol * 2).map { m + V.aci(a * derece + Double($0) * .pi / Double(kol), $0 % 2 == 0 ? dis : ic) })
    }
    /// Uçları farklı kalınlıkta, eğri boyunca giden uzuv (kuyruk, boyun, dokunaç)
    static func uzuv(_ hat: [V], _ kalin: [Double]) -> Yol {
        guard hat.count > 1 else { return Yol() }
        var sol: [V] = [], sag: [V] = []
        for i in hat.indices {
            let d = (hat[min(i + 1, hat.count - 1)] - hat[max(i - 1, 0)]).birim, n = V(-d.y, d.x)
            let k = kalin[min(i, kalin.count - 1)] / 2
            sol.append(hat[i] + n * k); sag.append(hat[i] - n * k)
        }
        return egri(sol + sag.reversed())
    }
    func tasi(_ d: V, olcek s: V = V(1, 1), don a: Double = 0) -> Yol {
        func t(_ p: V) -> V { V(p.x * s.x, p.y * s.y).don(a * derece) + d }
        var y = Yol(); y.adimlar = adimlar.map { switch $0 { case .git(let p): return .git(t(p)); case .cizgi(let p): return .cizgi(t(p)); case .kubik(let a, let b, let c): return .kubik(t(a), t(b), t(c)); case .kapat: return .kapat } }
        return y
    }
    /// x ekseninde ayna
    var ayna: Yol { tasi(.sifir, olcek: V(-1, 1)) }
    var sinir: (V, V) {
        var a = V(1e9, 1e9), b = V(-1e9, -1e9)
        func k(_ p: V) { a.x = min(a.x, p.x); a.y = min(a.y, p.y); b.x = max(b.x, p.x); b.y = max(b.y, p.y) }
        for s in adimlar { switch s { case .git(let p), .cizgi(let p): k(p); case .kubik(let p, let q, let r): k(p); k(q); k(r); case .kapat: break } }
        return a.x > b.x ? (.sifir, .sifir) : (a, b)
    }
}

/// Tek bir boyalı biçim. Sıra = üst üste binme sırası.
struct Katman {
    var yol: Yol
    var dolgu: Dolgu?
    var cizgi: Renk?
    var kalinlik = 0.0
    var opaklik = 1.0
    /// Işıma: biçimin çevresinde bu renkte bulanık hale
    var isima: (Renk, Double)?
    /// Biçim yerine yazı (yalnız sayı/etiket dokuları)
    var yazi: (String, Double)?
    init(_ y: Yol, _ d: Dolgu?, cizgi: Renk? = nil, kalinlik: Double = 0, opaklik: Double = 1, isima: (Renk, Double)? = nil) {
        yol = y; dolgu = d; self.cizgi = cizgi; self.kalinlik = kalinlik; self.opaklik = opaklik; self.isima = isima
    }
    init(_ y: Yol, _ r: Renk, cizgi: Renk? = nil, kalinlik: Double = 0, opaklik: Double = 1, isima: (Renk, Double)? = nil) {
        self.init(y, .duz(r), cizgi: cizgi, kalinlik: kalinlik, opaklik: opaklik, isima: isima)
    }
    /// Yalnız çizgi
    init(cizgi y: Yol, _ r: Renk, _ k: Double, opaklik: Double = 1, isima: (Renk, Double)? = nil) { self.init(y, nil, cizgi: r, kalinlik: k, opaklik: opaklik, isima: isima) }
    init(yazi s: String, boy: Double, _ r: Renk, kenar: Renk) { self.init(Yol.kutu(.sifir, boy * 0.72 * Double(s.count), boy * 1.1), .duz(r), cizgi: kenar, kalinlik: boy * 0.16); yazi = (s, boy) }
}

/// Parçanın sürekli hareketi (oyun her karede hesaplar). hız = saniyede tur; faz 0...1
enum Hareket {
    case sallan(derece: Double, hiz: Double, faz: Double = 0)
    /// Genişliği daralıp açılır (kanat çırpma): 1 ... 1-oran
    case cirpX(oran: Double, hiz: Double, faz: Double = 0)
    case cirpY(oran: Double, hiz: Double, faz: Double = 0)
    case nefes(oran: Double, hiz: Double, faz: Double = 0)
    /// Sürekli dönme: derece/saniye
    case don(derece: Double)
    case kay(dx: Double, dy: Double, hiz: Double, faz: Double = 0)
    /// Saydamlık alt...1 arasında gidip gelir
    case yanip(alt: Double, hiz: Double, faz: Double = 0)
}

struct Parca {
    var konum: V
    var katmanlar: [Katman]
    var hareket: [Hareket]
    /// Işık gibi toplanarak çizilir (alev, parıltı)
    var isik: Bool
    /// Menteşe (konum) çevresinde hareket eder; katmanlar menteşeye göredir.
    init(_ konum: V = .sifir, hareket: [Hareket] = [], isik: Bool = false, _ katmanlar: [Katman]) { self.konum = konum; self.katmanlar = katmanlar; self.hareket = hareket; self.isik = isik }
    init(_ katmanlar: [Katman], hareket: [Hareket] = [], isik: Bool = false) { self.init(.sifir, hareket: hareket, isik: isik, katmanlar) }
    /// Karşı yandaki eş parça (kanat, kol, bacak)
    var ayna: Parca {
        var p = self; p.konum.x *= -1
        p.katmanlar = katmanlar.map { k in var k = k; k.yol = k.yol.ayna
            switch k.dolgu { case .dogrusal(let a, let b, let d): k.dolgu = .dogrusal(V(-a.x, a.y), V(-b.x, b.y), d); case .radyal(let m, let r, let d): k.dolgu = .radyal(V(-m.x, m.y), r, d); default: break }
            return k }
        p.hareket = hareket.map { switch $0 { case .sallan(let d, let h, let f): return .sallan(derece: -d, hiz: h, faz: f); case .don(let d): return .don(derece: -d); case .kay(let x, let y, let h, let f): return .kay(dx: -x, dy: y, hiz: h, faz: f); default: return $0 } }
        return p
    }
    var sinir: (V, V) {
        var a = V(1e9, 1e9), b = V(-1e9, -1e9)
        for k in katmanlar { let (p, q) = k.yol.sinir, m = k.kalinlik / 2 + (k.isima?.1 ?? 0) * 1.6 + 1; a = V(min(a.x, p.x - m), min(a.y, p.y - m)); b = V(max(b.x, q.x + m), max(b.y, q.y + m)) }
        return (a, b)
    }
}

/// Oyunda tek nesne: arkadan öne parçalar. Merkez (0,0).
struct Resim {
    var ad: String
    var parcalar: [Parca]
    /// 3D basımın adı; varsa menüler vektör yerine onu gösterir
    var gorsel: String?
    init(_ ad: String, _ parcalar: [Parca]) { self.ad = ad; self.parcalar = parcalar }
    init(_ ad: String, tek katmanlar: [Katman], isik: Bool = false) { self.init(ad, [Parca(katmanlar, isik: isik)]) }
    var sinir: (V, V) {
        var a = V(1e9, 1e9), b = V(-1e9, -1e9)
        for p in parcalar { let (x, y) = p.sinir; a = V(min(a.x, p.konum.x + x.x), min(a.y, p.konum.y + x.y)); b = V(max(b.x, p.konum.x + y.x), max(b.y, p.konum.y + y.y)) }
        return (a, b)
    }
}

/// Bölüm zemini. Kuşbakışı çöl; aşağı doğru akar.
struct Zemin {
    /// 375 x 750 noktalık, DİKEY olarak dikişsiz tekrar eden zemin (üst kenar = alt kenar). Merkez (0,0): x -187.5...187.5, y -375...375
    var doseme: Resim
    /// Zemine serpilen süsler (kaya, kemik, harabe…): 5-8 adet, her biri en çok 150 nokta
    var susler: [Resim]
    /// Üstten hızlı akan ince katman (kum rüzgârı, sis): 375 x 750, dikişsiz, saydam
    var ruzgar: Resim
    /// Süs sıklığı (ekran başına adet)
    var sus = 5.0
    /// Ortam rengi: ekran kenarı karartması ve parıltılar için
    var golge: Renk
    var isik: Renk
}

extension Resim {
    /// Yan yüz: nesnenin koyu tek renk gövdesi. Alta kaydırılıp üst üste dizilince kalınlık verir (2.5B).
    var govde: Resim {
        var x = self; x.parcalar.removeAll { $0.isik }
        for i in x.parcalar.indices { x.parcalar[i].hareket = []; for j in x.parcalar[i].katmanlar.indices { var k = x.parcalar[i].katmanlar[j]; k.isima = nil
            func t(_ r: Renk) -> Renk { r.karis(Renk(r: 0.16, g: 0.06, b: 0.13, a: r.a), 0.62) }
            switch k.dolgu { case .duz(let r): k.dolgu = .duz(t(r)); case .dogrusal(let a, let b, let d): k.dolgu = .dogrusal(a, b, d.map { ($0.0, t($0.1)) }); case .radyal(let m, let r, let d): k.dolgu = .radyal(m, r, d.map { ($0.0, t($0.1)) }); case nil: break }
            k.cizgi = k.cizgi.map(t); x.parcalar[i].katmanlar[j] = k } }
        return x
    }
}
