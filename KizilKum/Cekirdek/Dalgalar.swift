import Foundation

// Dalga düzenleri: Chicken Invaders ruhu, sıra sıra gelen, salınan, dalan sürüler.
extension Oyun {
    @discardableResult func ekle(_ t: Dusman, _ k: V, elit: Bool = false) -> DusmanV {
        let c = Denge.dusman(t).can * canCarpani, d = DusmanV(t, k, can: c)
        d.atis = zar.ara(1.4, d.deger.atis + 1.4); d.faz = zar.ara(0, 6.28); d.sag = zar.isaret()
        if elit { d.elit = zar.sec(DusmanV.Ek.allCases); d.can *= 5.5; d.enCan = d.can; d.r *= 1.45; if d.elit == .kalkanli { d.kalkan = d.can * 0.4 } }
        if ayar.kural == .devler { d.r *= 1.15 }
        if t == .iskelet { d.kalkan = max(d.kalkan, d.can * 0.45) }
        dusmanlar.append(d); return d
    }
    private var havuz: [Dusman] { Denge.havuz[bolge]! }
    private func sec(kolay: Bool = false) -> Dusman { let h = havuz, n = min(h.count, 2 + dalga / 2 + (kademe > bolge.sira ? 5 : 0)); return h[zar.tam(kolay ? min(n, 3) : n)] }
    /// Dalganın toplam ağırlığı (ince düşmandan çok, iriden az)
    private var butce: Double { var b = 11 + Double(dalga) * 1.9 + Double(min(kademe, 14)) * 1.15; if ayar.kural == .suru { b *= 1.5 }; if ayar.kural == .devler { b *= 0.65 }; return b * [0.85, 1, 1.15][ayar.zorluk.rawValue] }
    private func agirlik(_ t: Dusman) -> Double { sqrt(Denge.dusman(t).can / 22) }
    private func adet(_ t: Dusman, _ pay: Double = 1) -> Int { max(2, Int(butce * pay / agirlik(t))) }
    private func sonra(_ t: Double, _ x: @escaping () -> Void) { takvim.append((t, x)) }

    func dalgaKur() {
        // Sıra her bölgede aynı ritimde: ısınma, akın, karışık, tuzak, halka, seçkin, kalabalık
        let bicim: Int = switch dalga { case 1: zar.tam(2); case 2: 2; case 3: zar.sec([3, 5, 7]); case 4: 4; case 5: zar.sec([5, 6, 7]); case 6: 8; default: zar.sec([0, 1, 6, 9]) }
        switch bicim {
        case 0: izgara(sec(kolay: true), sec())
        case 1: vDizi()
        case 2: akin()
        case 3: serbestDalga()
        case 4: tuzakDalgasi()
        case 5: halkaDizi()
        case 6: ikiKanat()
        case 7: kiskac()
        case 8: seckin()
        default: izgara(sec(), sec()); sonra(7) { [self] in akinTek(sec(kolay: true), 6, zar.tam(4)) }
        }
        if dalga >= 3, dalga != 4, zar.sans(0.62) { let t = zar.sec(Denge.tuzaklar[bolge]!); sonra(zar.ara(4, 8)) { [self] in tuzakKur(t) }; if kademe >= 3 { sonra(zar.ara(11, 16)) { [self] in tuzakKur(zar.sec(Denge.tuzaklar[bolge]!)) } } }
        if zar.sans(0.3) { sonra(zar.ara(3, 9)) { [self] in esya(.hurma, V(zar.ara(40, 335), 0)); esya(.hurma, V(zar.ara(40, 335), 0)) } }
    }
    private func diziyeKoy(_ d: Dizi, _ t: Dusman, _ yer: V, gec: Double = 0, elit: Bool = false) {
        sonra(gec) { [self] in let x = ekle(t, d.hedef + V(yer.x * 1.6, -d.hedef.y - 60 + yer.y), elit: elit); x.gidis = .dizi(d, yer) }
    }
    private func izgara(_ a: Dusman, _ b: Dusman) {
        let d = Dizi(V(187.5, 130), V(187.5, 130)); diziler.append(d); d.hiz = 0.9
        let n = min(adet(a, 0.55) + adet(b, 0.45), 24), sutun = n > 15 ? 6 : 5
        for i in 0..<n { let s = i / sutun, k = i % sutun; diziyeKoy(d, s % 2 == 0 ? b : a, V((Double(k) - Double(sutun - 1) / 2) * 50, Double(s) * 44 - 40), gec: Double(s) * 0.5 + Double(k) * 0.07) }
    }
    private func vDizi() {
        let t = sec(kolay: true), u = sec(), n = min(adet(t), 17), d = Dizi(V(187.5, 120), V(187.5, 120)); d.salin = 46; diziler.append(d)
        for i in 0..<n { let k = (i + 1) / 2, y = i % 2 == 0 ? 1.0 : -1.0, sat = k / 5; diziyeKoy(d, i == 0 ? u : t, V(y * Double(k % 5) * 34, 70 - Double(k % 5) * 26 - Double(sat) * 46), gec: Double(k) * 0.12) }
    }
    private func halkaDizi() {
        let a = sec(), b = sec(kolay: true), n = min(max(6, adet(b, 0.6)), 12), d = Dizi(V(187.5, 190), V(187.5, 190)); d.don = 0.55 * zar.isaret(); d.salin = 24; d.nefes = 0.16; diziler.append(d)
        for i in 0..<n { diziyeKoy(d, b, .aci(Double(i) / Double(n) * 2 * .pi, 112), gec: 0.05 * Double(i)) }
        let m = min(max(2, adet(a, 0.4)), 5); for i in 0..<m { diziyeKoy(d, a, .aci(Double(i) / Double(m) * 2 * .pi, 48), gec: 0.6) }
    }
    private func ikiKanat() {
        for y in [-1.0, 1.0] { let t = sec(), n = min(adet(t, 0.5), 9), d = Dizi(V(187.5 + y * 95, 150), V(187.5 + y * 95, 150)); d.salin = 14; d.hiz = 1.3; d.don = 0; d.nefes = 0.1; diziler.append(d)
            for i in 0..<n { diziyeKoy(d, t, V(Double(i % 3 - 1) * 46, Double(i / 3) * 46 - 40), gec: Double(i) * 0.12 + (y > 0 ? 1.5 : 0)) } }
    }
    static let yollar: [Yolak] = [
        Yolak(n: [V(-50, 60), V(120, 110), V(320, 190), V(250, 330), V(90, 300), V(70, 170), V(240, 120), V(430, 90)]),
        Yolak(n: [V(60, -50), V(90, 160), V(260, 260), V(320, 420), V(180, 480), V(50, 380), V(120, 180), V(300, -60)]),
        Yolak(n: [V(187, -50), V(187, 120), V(330, 200), V(187, 300), V(45, 200), V(187, 110), V(330, 260), V(430, 340)]),
        Yolak(n: [V(-40, 300), V(90, 220), V(187, 320), V(290, 220), V(340, 100), V(200, 70), V(60, 130), V(-60, 60)])]
    private func akinTek(_ t: Dusman, _ n: Int, _ yol: Int, _ gec: Double = 0, ayna: Bool? = nil) {
        var y = Self.yollar[yol % 4]; if ayna ?? zar.sans(0.5) { y.n = y.n.map { V(Ekran.en - $0.x, $0.y) } }; let boy = y.boy
        let bas = takvim.isEmpty && gec == 0 ? dalgaZaman : gec
        for i in 0..<n { sonra(bas + Double(i) * 0.38) { [self] in let d = ekle(t, y.n[0]); d.gidis = .yol(y, boy) } }
    }
    private func akin() { let a = sec(kolay: true), b = sec(), n = min(adet(a, 0.5), 12); akinTek(a, n, 0, 0.01, ayna: false); akinTek(b, min(adet(b, 0.35), 8), 0, 2.6, ayna: true); akinTek(a, max(3, n / 2), 1 + zar.tam(3), 7) }
    private func serbestDalga() {
        var b = butce * 1.05, t = 0.0
        while b > 0 { let x = sec(), k = [.sirtlan, .yarasa, .tilki, .kurt].contains(x) ? 3 : 1, y = zar.ara(50, 325)
            for i in 0..<k { let z = V(y + Double(i - k / 2) * 34, -30 - Double(i) * 14); sonra(t) { [self] in ekle(x, z) } }; b -= agirlik(x) * Double(k); t += zar.ara(0.5, 1.15) }
    }
    private func kiskac() {
        let a = sec(), b = sec(kolay: true), n = min(adet(b, 0.7), 14)
        for i in 0..<n { let y: Double = i % 2 == 0 ? 1 : -1; sonra(Double(i / 2) * 0.55) { [self] in let d = ekle(b, V(187.5 + y * 225, 90 + Double(i % 6) * 34)); d.sag = -y } }
        for i in 0..<max(1, adet(a, 0.3) / 1) { sonra(2.5 + Double(i) * 0.9) { [self] in ekle(a, V(zar.ara(60, 315), -30)) } }
    }
    private func seckin() {
        let e = zar.sec(havuz.filter { ![.yarasa, .testi].contains($0) }), n = kademe >= 4 ? 2 : 1
        for i in 0..<n { sonra(0.2 + Double(i) * 3) { [self] in let d = ekle(e, V(n == 1 ? 187.5 : 110 + Double(i) * 155, -40), elit: true); olay(.ses(.kukreKucuk)); olay(.yazi("SEÇKİN", V(d.konum.x, 60), Renk(0xFF6A5A))) } }
        let b = sec(kolay: true); for i in 0..<min(adet(b, 0.6), 12) { sonra(1.5 + Double(i) * 0.6) { [self] in ekle(b, V(zar.ara(40, 335), -30)) } }
    }
    private func tuzakDalgasi() {
        olay(.pano("Tuzak!", "Kaç ve hayatta kal")); olay(.ses(.uyari))
        let l = Denge.tuzaklar[bolge]!, n = 9 + kademe
        if l.contains(.goktasi) || l.contains(.kaya) { let t: Tuzak = l.contains(.goktasi) ? .goktasi : .kaya
            for i in 0..<(t == .goktasi ? n * 2 : n) { sonra(0.8 + Double(i) * (t == .goktasi ? 0.5 : 1.0)) { [self] in tek(t, V(i % 3 == 0 ? o.konum.x : zar.ara(20, 355), -40)) } } }
        for i in 0..<3 { let t = zar.sec(l.filter { $0 != .goktasi && $0 != .kaya }); sonra(2 + Double(i) * 3.4) { [self] in tuzakKur(t) } }
        let t = sec(kolay: true); for i in 0..<min(adet(t, 0.4), 9) { sonra(2 + Double(i) * 1.1) { [self] in ekle(t, V(zar.ara(40, 335), -30)) } }
        for i in 0..<4 { sonra(1.5 + Double(i) * 2.4) { [self] in esya(i % 2 == 0 ? .hurma : .altin, V(zar.ara(40, 335), 0), Double(1 + kademe / 3)) } }
    }

    // MARK: tuzaklar
    private func tek(_ t: Tuzak, _ k: V) { let x = TuzakV(t, k); x.can = 55 * canCarpani; x.donus = zar.ara(-2.5, 2.5)
        switch t { case .goktasi: x.r = 17; x.hiz = V(zar.ara(-25, 25), 235 * mermiHizi); case .kaya: x.r = 28; x.hiz = V(zar.ara(-45, 45), 130); case .mayin: x.r = 14; x.hiz = V(0, 26); case .sahte: x.r = 22; x.hiz = V(0, 58); case .girdap: x.r = 62; x.hiz = V(0, 34); case .hortum: x.r = 34; x.hiz = V(60 * zar.isaret(), 62); case .ayaz, .zehir: x.r = 56; x.hiz = V(zar.ara(-14, 14), 44); case .gayzer: x.r = 22; case .cit: x.r = 14; x.hiz = V(0, 62) }
        tuzaklar.append(x) }
    func tuzakKur(_ t: Tuzak) {
        switch t {
        case .goktasi: for i in 0..<5 { takvim.append((dalgaZaman + Double(i) * 0.45, { [self] in tek(.goktasi, V(i == 0 ? o.konum.x : zar.ara(20, 355), -40)) })) }
        case .mayin: for i in 0..<3 { tek(.mayin, V(70 + Double(i) * 118 + zar.ara(-25, 25), -30 - Double(i % 2) * 60)) }
        case .kaya: tek(.kaya, V(zar.ara(50, 325), -50))
        case .gayzer: for i in 0..<3 { let k = i == 0 ? o.konum : V(zar.ara(40, 335), zar.ara(Ekran.boy * 0.5, Ekran.boy - 70)); let x = TuzakV(.gayzer, k); x.r = 24; x.sayac = -Double(i) * 0.35; tuzaklar.append(x) }
        case .cit: let bos = zar.ara(95, 280), x = TuzakV(.cit, V(bos, -40)); x.es = V(58 - Double(min(kademe, 8)) * 1.5, 0); x.hiz = V(0, 74); tuzaklar.append(x)
        default: tek(t, V(zar.ara(60, 315), -70))
        }
    }
    func tuzakAdim(_ dt: Double) {
        for t in tuzaklar where !t.olu {
            t.yas += dt; t.sayac += dt; t.konum += t.hiz * dt; t.aci += t.donus * dt; let u = t.konum.uzak(o.konum)
            switch t.tur {
            case .goktasi: if u < t.r + 9 { if yarala(15, t.konum) { t.olu = true; olay(.patlama(t.konum, 40, Renk(0xFF8A3D))) } }
            case .kaya: if t.konum.x < 28 || t.konum.x > Ekran.en - 28 { t.hiz.x *= -1; t.konum.x = kis(t.konum.x, 28, Ekran.en - 28) }; if u < t.r + 8 { yarala(20, t.konum) }
                for d in dusmanlar where d.boss == nil && d.testereSogu <= 0 && d.degiyor(t.konum, t.r) { d.testereSogu = 0.5; vur(d, 60 * canCarpani, nil) }
            case .mayin: if t.evre == 0, u < 92 { t.evre = 1; t.sayac = 0; olay(.ses(.sayac)) }
                if t.evre == 1 { t.hiz = .sifir; if t.sayac > 0.95 { t.olu = true; patla(t.konum, 74, 20) } }
            case .sahte: if t.evre == 0, u < 105 { t.evre = 1; t.sayac = 0; olay(.ses(.kukreKucuk)) }
                if t.evre == 1 { let f = (o.konum - t.konum).birim; t.hiz += (f * 215 - t.hiz) * min(1, dt * 2.6); if u < t.r + 9 { yarala(18, t.konum) }; if t.sayac > 5 { t.hiz = V(0, 320) } }
            case .girdap: if u < 165, o.atilim <= 0, o.zirhli <= 0 { let c = (t.konum - o.konum).birim * ((1 - u / 165) * 175 * dt); o.konum += c; o.hedef += c }; if u < 21 { yarala(13, t.konum) }
            case .hortum: if t.konum.x < 30 || t.konum.x > Ekran.en - 30 { t.hiz.x *= -1; t.konum.x = kis(t.konum.x, 30, Ekran.en - 30) }; if u < t.r + 8, o.dokunulmaz <= 0 { if yarala(9, t.konum) { o.itme = V(zar.isaret() * 420, 160) } }
            case .ayaz: if u < t.r { o.yavas = max(o.yavas, 0.35) }
            case .zehir: if u < t.r * 0.85 { yarala(7, t.konum) }
            case .gayzer: if t.evre == 0, t.sayac > 1.25 { t.evre = 1; olay(.ses(.patlamaKucuk)); olay(.sarsinti(3)) }
                if t.evre == 1 { if t.sayac < 2.1, abs(o.konum.x - t.konum.x) < 25, o.konum.y < t.konum.y + 16, o.konum.y > t.konum.y - 165 { yarala(17, t.konum) }; if t.sayac > 2.3 { t.olu = true } }
            case .cit: if abs(o.konum.y - t.konum.y) < 13, abs(o.konum.x - t.konum.x) > t.es.x - 7 { yarala(16, V(o.konum.x, t.konum.y)) }
            }
            if t.konum.y > Ekran.boy + 80 { t.olu = true; say["tuzak", default: 0] += 1 }
        }
    }
    /// Oyuncuya zarar veren patlama
    func patla(_ k: V, _ r: Double, _ h: Double) {
        olay(.patlama(k, r, Renk(0xFF8A3D))); olay(.halka(k, r, Renk(0xFFC08A))); olay(.ses(.patlamaBuyuk)); olay(.sarsinti(5)); if k.uzak(o.konum) < r + 6 { yarala(h, k) }
        for d in yakin(k, r) where d.boss == nil { vur(d, 90 * canCarpani, nil) }
    }
    func tuzakVur(_ m: Mermi) {
        for t in tuzaklar where !t.olu && (t.tur == .goktasi || t.tur == .mayin || t.tur == .kaya || t.tur == .sahte) && t.konum.y > -20 && t.konum.uzak2(m.konum) < (t.r + m.r) * (t.r + m.r) {
            if t.tur == .kaya { if m.silah != .alev { olay(.parca(.kivilcim, m.konum, 1, Renk(0xE8D2B0))) }; if m.delme < 50 { m.olu = true }; return }
            if t.tur == .sahte, t.evre == 0 { t.evre = 1; t.sayac = 0; olay(.ses(.kukreKucuk)) }
            t.can -= m.hasar; if m.silah != .alev { olay(.parca(.kivilcim, m.konum, 1, .beyaz)) }; if m.delme <= 0 { m.olu = true } else { m.delme -= 1 }
            if t.can <= 0 { t.olu = true; puan += 25; say["tuzak", default: 0] += 1
                if t.tur == .mayin { patla(t.konum, 60, 12) } else { olay(.patlama(t.konum, 44, Renk(0xFF8A3D))); olay(.parca(.tasParca, t.konum, 7, Renk(0x9A6A4A))); olay(.ses(.patlamaKucuk)) }
                if t.tur == .sahte { for _ in 0..<5 { esya(.altin, t.konum, Double(1 + kademe / 2)) }; esya(.hurma, t.konum) } else if zar.sans(0.3) { esya(zar.sans(0.5) ? .altin : .cevher1, t.konum) } }
            return
        }
    }
}
