import Foundation

// Oyun yazısı ve uygulama simgesi. Harfler font değil: her biri elle çizilmiş çokgen, kenarları taş gibi pahlı.

enum LogoResim {
    static let logo: Resim = logoYap()
    static let simge: Resim = simgeYap()
}

fileprivate typealias R = Renk
fileprivate func dog(_ a: V, _ b: V, _ r: [Renk]) -> Dolgu {
    let k = Double(max(1, r.count - 1))
    return .dogrusal(a, b, r.enumerated().map { (Double($0.offset) / k, $0.element) })
}
fileprivate func isi(_ m: V, _ yc: Double, _ r: [Renk]) -> Dolgu {
    let k = Double(max(1, r.count - 1))
    return .radyal(m, yc, r.enumerated().map { (Double($0.offset) / k, $0.element) })
}
/// Yumuşak kapalı eğri; `kose` sıralarındaki noktalar sivri kalır
fileprivate func sekil(_ n: [V], _ kose: Set<Int> = [], _ g: Double = 1) -> Yol {
    var y = Yol(); let k = n.count
    y.git(n[0].x, n[0].y)
    func teg(_ i: Int) -> V { kose.contains(i) ? .sifir : (n[(i + 1) % k] - n[(i - 1 + k) % k]) * (g / 6) }
    for i in 0..<k { let j = (i + 1) % k; y.kubik(n[i] + teg(i), n[j] - teg(j), n[j]) }
    y.kapat(); return y
}

// MARK: - Harfler (kutu: 0...en × 0...100, y aşağı, saat yönünde)

fileprivate struct Harf { var en: Double; var n: [V] }
fileprivate func harf(_ h: Character) -> Harf {
    func v(_ l: [(Double, Double)]) -> [V] { l.map { V($0.0, $0.1) } }
    switch h {
    case "K": return Harf(en: 78, n: v([(0, 0), (30, 4), (27, 36), (48, 2), (79, 0), (50, 46), (80, 100), (47, 97), (27, 62), (30, 97), (0, 100), (4, 50)]))
    case "I": return Harf(en: 32, n: v([(0, 0), (32, 0), (28.5, 50), (32, 100), (0, 100), (3.5, 50)]))
    case "Z": return Harf(en: 72, n: v([(0, 0), (72, 0), (70, 24), (38, 73), (72, 69), (70, 100), (0, 100), (2, 75), (34, 27), (1, 31)]))
    case "L": return Harf(en: 62, n: v([(0, 0), (31, 0), (28, 71), (62, 66), (60, 100), (0, 100), (4, 50)]))
    case "U": return Harf(en: 82, n: v([(0, 0), (31, 0), (28.5, 58), (34, 71), (48, 71), (53.5, 58), (51, 0), (82, 0), (79, 72), (64, 100), (18, 100), (3, 72)]))
    case "M": return Harf(en: 104, n: v([(4, 0), (32, 0), (52, 42), (72, 0), (100, 0), (104, 100), (74, 100), (74, 50), (52, 88), (30, 50), (30, 100), (0, 100)]))
    default: return Harf(en: 0, n: [])
    }
}
/// Çokgeni içeri kaydırır (pah kırma)
fileprivate func iceri(_ n: [V], _ d: Double) -> [V] {
    n.indices.map { i in
        let a = n[(i - 1 + n.count) % n.count], b = n[i], c = n[(i + 1) % n.count]
        let e = (b - a).birim, f = (c - b).birim, p = V(-e.y, e.x), q = V(-f.y, f.x)
        let o = p + q, u = max(0.35, (o.x * p.x + o.y * p.y))
        return b + o * (d / u)
    }
}
/// Taştan yontulmuş harf: derinlik, pahlı kenarlar, üst yüz, kum çizgileri, çatlak
fileprivate func yontma(_ n: [V], _ d: Double) -> (arka: [Katman], on: [Katman]) {
    let kon = R(0x3A0B14), (ust, altN) = Yol.cokgen(n).sinir, y0 = ust.y, y1 = altN.y
    var arka = [Katman(Yol.cokgen(n.map { $0 + V(0, 6) }), kon, cizgi: kon, kalinlik: 7)]
    for k in stride(from: 6.0, through: 1, by: -1) { arka.append(Katman(Yol.cokgen(n.map { $0 + V(0, k) }), R(0x7A1A1E).karis(R(0xA8301F), 1 - k / 6), cizgi: R(0x5E1219), kalinlik: 0.8)) }
    let ic = iceri(n, d), l = V(-0.5, -0.866)
    var on = [Katman(Yol.cokgen(n), R(0xE08A32), cizgi: kon, kalinlik: 1.6)]
    for i in n.indices {
        let j = (i + 1) % n.count, e = (n[j] - n[i]).birim, t = V(e.y, -e.x), g = t.x * l.x + t.y * l.y
        let r = g > 0 ? R(0xF0A040).karis(R(0xFFF6CF), g) : R(0xD0622A).karis(R(0x8A1C1C), -g)
        on.append(Katman(Yol.cokgen([n[i], n[j], ic[j], ic[i]]), r, cizgi: r, kalinlik: 0.35))
    }
    on.append(Katman(Yol.cokgen(ic), dog(V(0, y0), V(0, y1), [R(0xFFE98F), R(0xFFC247), R(0xF58A2A), R(0xDB3F22), R(0xA81E22)]), cizgi: R(0xFFD980, 0.55), kalinlik: 0.7))
    return (arka, on)
}
fileprivate func logoYap() -> Resim {
    // Güneş
    var isin: [Katman] = []
    for i in 0..<20 {
        let a = Double(i) * .pi / 10, u = i % 2 == 0 ? 67.0 : 61, w = 0.09
        isin.append(Katman(Yol.cokgen([V.aci(a - w, 53), V.aci(a, u), V.aci(a + w, 53)]), dog(V.aci(a, 53), V.aci(a, u), [R(0xFF9A2E), R(0xE23A1E)]), cizgi: R(0x5E1219), kalinlik: 1.3))
    }
    let hale = Parca(V(0, -17), hareket: [.nefes(oran: 0.05, hiz: 0.35)], isik: true, [Katman(Yol.daire(.sifir, 78), .radyal(.sifir, 78, [(0, R(0xFF7A2A, 0.8)), (0.6, R(0xFF5A1E, 0.5)), (1, R(0xFF5A1E, 0))]))])
    let gunes = Parca(V(0, -17), [
        Katman(Yol.daire(.sifir, 53), dog(V(-16, -46), V(12, 46), [R(0xFFD45A), R(0xFF8A2A), R(0xE2371F), R(0x9E1426)]), cizgi: R(0x5E1219), kalinlik: 2),
        Katman(cizgi: Yol.daire(.sifir, 47), R(0xFFE28A, 0.6), 1.2)])

    // Satır diz: ölçek, aralık → merkezlenmiş harfler
    func satir(_ yazi: String, _ en: Double, _ boy: Double, _ ustY: Double, _ ara: Double, kemer: Double) -> [[V]] {
        let l = yazi.map { harf($0) }, top = l.reduce(0) { $0 + $1.en }, sx = (en - ara * Double(l.count - 1)) / top
        var x = -en / 2, c: [[V]] = []
        for h in l {
            c.append(h.n.map { p in
                let px = x + p.x * sx, t = px / (en / 2)
                // üst kenar ortada alçak, uçlarda yüksek (taç gibi)
                let ustK = ustY - kemer * t * t
                return V(px, ustK + p.y / 100 * (ustY + boy - ustK))
            })
            x += h.en * sx + ara
        }
        return c
    }
    let s1 = satir("KIZIL", 286, 50, -51, 6, kemer: 7), s2 = satir("KUM", 204, 50, 5, 6, kemer: 0)
    var p: [Parca] = [hale, Parca(V(0, -17), hareket: [.don(derece: 6)], isin), gunes]
    var arka: [Katman] = [], on: [Katman] = []
    for n in s1 + s2 { let (a, o) = yontma(n, 3.6); arka += a; on += o }
    p.append(Parca(arka)); p.append(Parca(on))
    // Harf yüzünde yontma izleri: kısa çatlaklar
    func catlak(_ n: [V]) -> [Katman] { [Katman(cizgi: Yol.cokgen(n.map { $0 + V(0.7, 0.8) }, kapali: false), R(0xFFE9A0, 0.8), 0.9), Katman(cizgi: Yol.cokgen(n, kapali: false), R(0x6E1519, 0.95), 1.3)] }
    p.append(Parca(catlak([V(-139, -30), V(-133, -26), V(-135, -20), V(-128, -16)]) + catlak([V(-2, -22), V(3, -18), V(1, -13)]) + catlak([V(101, -40), V(107, -35), V(104, -30), V(109, -26)]) + catlak([V(-91, 36), V(-85, 32), V(-83, 26)]) + catlak([V(27, 48), V(22, 43), V(25, 38)]) + catlak([V(92, 14), V(87, 20), V(90, 25), V(86, 30)])))
    // Yan süs: kum dalgası + turkuaz taş
    let sus = Parca(V(124, 30), [
        Katman(sekil([V(-16, -10), V(4, -9), V(22, 0), V(6, 3), V(-14, 2)], [0, 2, 4]), dog(V(-14, -10), V(14, 4), [R(0xFFE08A), R(0xF08A2A), R(0xB02A20)]), cizgi: R(0x3A0B14), kalinlik: 1.8),
        Katman(sekil([V(-14, 6), V(0, 6), V(12, 11), V(0, 14), V(-13, 14)], [0, 2, 4]), dog(V(-14, 6), V(10, 14), [R(0xFFC04A), R(0xC93A20)]), cizgi: R(0x3A0B14), kalinlik: 1.6),
        Katman(Yol.cokgen([V(-10, -20), V(-3, -13), V(-10, -6), V(-17, -13)]).tasi(V(3, 1)), isi(V(-9, -15), 9, [R(0xE8FFFB), R(0x35C9BE), R(0x167585)]), cizgi: R(0x3A0B14), kalinlik: 1.6, isima: (R(0x35C9BE, 0.7), 4))])
    p += [sus, sus.ayna]
    let par = [(V(-120, -50), 0.0, 9.0), (V(118, -52), 0.35, 8), (V(-8, -44), 0.6, 7), (V(-62, 12), 0.8, 7), (V(64, 12), 0.2, 8)]
    for (m, f, b) in par { p.append(Parca(m, hareket: [.yanip(alt: 0, hiz: 0.4, faz: f)], isik: true, [Katman(Yol.yildiz(.sifir, b, b * 0.14, 4), R(0xFFFBE8), isima: (R(0xFFE08A, 0.8), 3))])) }
    return Resim("logo", p)
}

// MARK: - Simge

fileprivate func simgeYap() -> Resim {
    let kon = R(0x2A0716)
    var k: [Katman] = [
        Katman(Yol.kutu(.sifir, 1024, 1024), dog(V(0, -512), V(0, 512), [R(0x3B0A2A), R(0x8E1B2E), R(0xE2502A), R(0xFFA43C), R(0xFFC860)]))]
    // Güneş
    let g = V(0, -70)
    k.append(Katman(Yol.daire(g, 440), .radyal(g, 440, [(0, R(0xFFB040, 0.95)), (0.72, R(0xFF6A28, 0.65)), (1, R(0xFF6A28, 0))])))
    k.append(Katman(Yol.daire(g, 336), dog(V(-120, -400), V(80, 260), [R(0xFFF3B0), R(0xFFC542), R(0xFF6B26), R(0xDB2420)])))
    k.append(Katman(cizgi: Yol.daire(g, 322), R(0xFFF6CC, 0.55), 10))
    // Arka kumullar
    k.append(Katman(sekil([V(-512, 226), V(-360, 190), V(-160, 262), V(60, 214), V(280, 270), V(512, 196), V(512, 512), V(-512, 512)], [0, 5, 6, 7]), dog(V(0, 190), V(0, 420), [R(0xD2432A), R(0x8E1B2E)])))
    // Ejder gövdesi: kumdan çıkıp güneşin önünde kıvrılan boyun
    let hat = [V(-216, 445), V(-232, 390), V(-262, 260), V(-240, 90), V(-140, -50), V(-20, -140), V(96, -176)]
    let kal: [Double] = [330, 320, 290, 256, 226, 206, 200]
    // sırt dikenleri
    for (i, (m, a, b)) in [(V(-372, 372), -78.0, 90.0), (V(-388, 238), -68, 96), (V(-364, 92), -52, 135), (V(-276, -46), -34, 160), (V(-160, -158), -20, 150), (V(-40, -236), -8, 130)].enumerated() {
        func t(_ x: Double, _ y: Double) -> V { V(x, y).don(a * derece) + m }
        k.append(Katman(sekil([t(-62, 46), t(-34, -b * 0.35), t(-22 - Double(i) * 2, -b), t(36, -b * 0.3), t(66, 46)], [0, 2, 4]), dog(t(0, -b), t(0, 40), [R(0x7DFFF0), R(0x1FA79F), R(0x0E4E5C)]), cizgi: kon, kalinlik: 18))
    }
    k.append(Katman(Yol.uzuv(hat, kal), dog(V(-330, -100), V(20, 300), [R(0xB92A2C), R(0x7C1430), R(0x430B28)]), cizgi: kon, kalinlik: 20))
    // karın plakaları (sağ/iç kenar)
    let kar = [V(-62, 442), V(-96, 390), V(-142, 264), V(-134, 130), V(-66, 24), V(28, -50)]
    k.append(Katman(Yol.uzuv(kar, [120, 116, 104, 92, 78, 50]), dog(V(-200, 0), V(0, 400), [R(0xFFE08A), R(0xF08A2E), R(0xA82A26)]), cizgi: kon, kalinlik: 12))
    for i in 0..<5 { let a = kar[i + 1], o = kar[i], d = (a - o).birim, n = V(-d.y, d.x), m = (a + o) * 0.5; for (s, w) in [(a, 50.0 - Double(i) * 5), (m, 54.0 - Double(i) * 5)] { k.append(Katman(cizgi: Yol.cokgen([s + n * w, s - n * w], kapali: false), R(0x7C1430), 11)) } }
    // sırt ışığı
    k.append(Katman(cizgi: Yol.egri([V(-372, 400), V(-396, 250), V(-356, 60), V(-232, -114), V(-96, -214)], kapali: false), R(0xFF8A5A, 0.85), 14))

    // Baş (sağa ve hafif aşağı bakan profil), ağzı açık
    // alt çene
    k.append(Katman(sekil([V(36, -96), V(120, -20), V(222, 30), V(330, 62), V(300, 104), V(190, 104), V(76, 62), V(0, -10)], [3]), dog(V(100, -60), V(200, 110), [R(0xB92A2C), R(0x7C1430), R(0x430B28)]), cizgi: kon, kalinlik: 18))
    k.append(Katman(sekil([V(70, -110), V(322, -92), V(262, -44), V(250, 6), V(296, 66), V(190, 40), V(90, -30)], [1, 4]), isi(V(96, -50), 200, [R(0xFFE27A), R(0xFF8A2A), R(0xB01E24), R(0x4E0A20)])))
    for (x, y, b) in [(158.0, 8.0, 54.0), (214, 32, 56), (270, 52, 58)] { k.append(Katman(Yol.cokgen([V(x - 24, y), V(x + 10, y - b), V(x + 26, y + 10)]), dog(V(x, y - b), V(x, y), [.beyaz, R(0xFFE2A8)]), cizgi: kon, kalinlik: 9)) }
    // üst dişler
    for (x, y, b) in [(180.0, -104.0, 58.0), (246, -98, 62), (310, -96, 70)] { k.append(Katman(Yol.cokgen([V(x - 26, y), V(x + 26, y), V(x + 2, y + b)]), dog(V(x, y), V(x, y + b), [.beyaz, R(0xFFE2A8)]), cizgi: kon, kalinlik: 9)) }
    // boynuzlar
    for (dx, dy, r) in [(46.0, -22.0, R(0x9C5A2C)), (0.0, 0.0, R(0xFFD27A))] {
        k.append(Katman(sekil([V(20, -210), V(-60, -280), V(-168, -318), V(-296, -300), V(-190, -376), V(-50, -378), V(60, -318), V(104, -240)], [0, 3, 7]).tasi(V(dx, dy)), dog(V(-250, -360), V(60, -220), [r.acik(0.6), r, r.koyu(0.45)]), cizgi: kon, kalinlik: 17))
    }
    // kafa üstü
    k.append(Katman(sekil([V(-40, -150), V(6, -246), V(96, -286), V(176, -262), V(244, -214), V(330, -204), V(382, -168), V(386, -110), V(340, -86), V(240, -100), V(150, -104), V(110, -60), V(40, -30), V(-30, -60)], [8, 10]), dog(V(60, -290), V(180, -60), [R(0xFF7A4A), R(0xD2302A), R(0x8E1630), R(0x4E0C2A)]), cizgi: kon, kalinlik: 18))
    k.append(Katman(cizgi: Yol.egri([V(24, -232), V(98, -266), V(170, -242), V(240, -194), V(326, -184)], kapali: false), R(0xFFD0A0, 0.9), 12))
    k.append(Katman(Yol.elips(V(344, -152), 17, 10, don: 25), kon))
    // yanak yüzgeci
    k.append(Katman(sekil([V(40, -130), V(-30, -110), V(-128, -120), V(-64, -64), V(-120, -16), V(-30, -20), V(-20, 44), V(44, -30)], [0, 2, 3, 4, 5, 6]), dog(V(-120, -120), V(40, 20), [R(0x7DFFF0), R(0x1FA79F), R(0x0E4E5C)]), cizgi: kon, kalinlik: 15))
    // göz ve kaş
    k.append(Katman(sekil([V(100, -164), V(150, -206), V(226, -186), V(196, -150), V(142, -142)], [0, 2]), isi(V(160, -176), 66, [.beyaz, R(0xC8FFF6), R(0x3FE6D8), R(0x0E8E9A)]), cizgi: kon, kalinlik: 12, isima: (R(0x5CFFEE), 40)))
    k.append(Katman(Yol.elips(V(166, -174), 10, 28, don: 14), kon))
    k.append(Katman(sekil([V(66, -196), V(130, -250), V(250, -200), V(238, -178), V(150, -212)], [0, 2, 3]), dog(V(80, -240), V(200, -180), [R(0xFFA070), R(0xB92A2C), R(0x6E1230)]), cizgi: kon, kalinlik: 11))

    // Ön kumul: ejderin çıktığı kum
    let sirt = [V(-512, 396), V(-420, 372), V(-300, 408), V(-150, 372), V(10, 398), V(170, 344), V(350, 372), V(512, 312)]
    k.append(Katman(sekil(sirt + [V(512, 512), V(-512, 512)], [0, 7, 8, 9]), dog(V(0, 320), V(0, 512), [R(0xFFD87A), R(0xF59A38), R(0xD2502A)])))
    k.append(Katman(cizgi: Yol.egri([V(-505, 394)] + sirt[1...6] + [V(505, 314)], kapali: false), kon, 14))
    k.append(Katman(cizgi: Yol.egri([V(60, 440), V(220, 396), V(360, 414), V(450, 390)], kapali: false), R(0xFFF0B8, 0.8), 12))
    k.append(Katman(cizgi: Yol.egri([V(-450, 446), V(-340, 440), V(-200, 464), V(-60, 448)], kapali: false), R(0xB83A26, 0.6), 12))
    return Resim("simge", [Parca(k)])
}
