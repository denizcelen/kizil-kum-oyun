import Foundation

/// 2.5B görünüm. Motor düz 375×boy alanda çalışır; ekrana buradan geçer. Her varlık aynı dönüşümden geçtiği için isabetler gözle de tutarlıdır.
enum Perspektif {
    /// Uçuş alanının üst sınırı (kuşbakışına yakın bakış, ufuk görünmez)
    static let ufuk = 0.0
    private static let uzak = 0.88, yakin = 1.04
    /// Uçuş düzleminde y'deki büyüklük (uzakta küçük, yakında büyük)
    static func k(_ y: Double) -> Double { let t = kis(y / Ekran.boy, -0.1, 1.05); return uzak + (yakin - uzak) * sin(min(t, 1) * .pi / 2) }
    private static let tablo: [Double] = { var l = [0.0], t = 0.0; for i in 0..<200 { t += pow(k((Double(i) + 0.5) / 200 * Ekran.boy), 1.6); l.append(t) }; return l.map { $0 / t } }()
    static func ekran(_ v: V) -> V {
        let q = v.y / Ekran.boy * 200, y: Double
        if q <= 0 { y = ufuk + v.y * 0.62 } else if q >= 200 { y = Ekran.boy + (v.y - Ekran.boy) } else { let i = Int(q), f = q - Double(i); y = ufuk + (Ekran.boy - ufuk) * (tablo[i] + (tablo[i + 1] - tablo[i]) * f) }
        return V(Ekran.en / 2 + (v.x - Ekran.en / 2) * k(v.y), y)
    }
    /// Yere yapışık süsler (kabartma verilmez); kalanı yükseltilir
    static let duzSus: Set<String> = ["zehir gözü", "kilim", "yuva", "balık kılçığı", "kanatlı güneş", "pembe gölet", "tuz plakası", "lav gözü", "şimşek yarası", "anafor"]
    // Zemin düzlemi: uçuş düzleminin altında, daha güçlü perspektif. Büyüklük ekranda doğrusal: 1 (ufuk) … 1+egim (alt)
    static let egim = 0.85, derin = 1080.0
    /// Zemindeki derinlik z (derin/k) → (ekran y, büyüklük); görünmüyorsa nil
    static func zemin(_ z: Double) -> (Double, Double) { let k = derin / max(z, 1); return (ufuk + (k - 1) / egim * (Ekran.boy - ufuk), k) }
}
