/// Çizim dosyalarını tek kapıdan verir.
enum DusmanResim { static func al(_ d: Dusman) -> Resim { var r = DusmanResim1.al(d) ?? DusmanResim2.al(d) ?? EsyaResim.al(.sandik); r.gorsel = "d_" + d.rawValue; return r } }
enum BossResim {
    static func al(_ b: Boss) -> Resim { var r = BossResim1.al(b) ?? BossResim2.al(b) ?? serap; r.gorsel = "b_" + b.rawValue; return r }
    private static let noktalar: [Boss: BossNokta] = Dictionary(uniqueKeysWithValues: Boss.allCases.map { ($0, BossResim1.nokta($0) ?? BossResim2.nokta($0) ?? BossNokta(carp: [(.sifir, 58)], agiz: [V(-34, 30), V(34, 30)])) })
    static func nokta(_ b: Boss) -> BossNokta { noktalar[b]! }
    /// Serap: oyuncunun gemisinin dev, ters, mor yansıması
    static var serap: Resim {
        var r = GemiResim.al(.hayalet); r.ad = "serap"
        r.parcalar = r.parcalar.map { p in var p = p; p.konum = V(-p.konum.x, -p.konum.y) * 2.9; p.katmanlar = p.katmanlar.map { k in var k = k; k.yol = k.yol.tasi(.sifir, olcek: V(2.9, 2.9), don: 180); k.kalinlik *= 2; if let (r, b) = k.isima { k.isima = (r, b * 2) }
            func t(_ q: V) -> V { V(-q.x, -q.y) * 2.9 }
            switch k.dolgu { case .dogrusal(let a, let b, let d): k.dolgu = .dogrusal(t(a), t(b), d.map { ($0.0, $0.1.karis(Renk(0x7A3BFF, $0.1.a), 0.45)) }); case .radyal(let m, let r, let d): k.dolgu = .radyal(t(m), r * 2.9, d.map { ($0.0, $0.1.karis(Renk(0x7A3BFF, $0.1.a), 0.45)) }); case .duz(let c): k.dolgu = .duz(c.karis(Renk(0x7A3BFF, c.a), 0.45)); default: break }; return k }; return p }
        return r
    }
}
