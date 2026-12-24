import Foundation

// Düşmanların hareketi ve saldırıları.
extension Oyun {
    private var nisan: V { o.konum }
    func dusmanAdim(_ dt0: Double) {
        let ofke = dalgaZaman > 42 && dev == nil ? min(1 + (dalgaZaman - 42) * 0.03, 2) : 1
        for d in dusmanlar where !d.olu {
            d.yas += dt0; d.parla = max(0, d.parla - dt0); d.isinBirik = max(0, d.isinBirik - dt0 * 0.25)
            d.darbe = max(0, d.darbe - dt0 * 7); d.birikim = max(0, d.birikim - dt0 * Denge.sersemSonum); d.sersemAra = max(0, d.sersemAra - dt0)
            if d.yanik > 0 { d.yanik -= dt0; vur(d, d.yanikHasar * dt0, .alev, sessiz: true); if d.yanik <= 0 { d.yanikHasar = 0 } }
            if d.zehir > 0 { d.zehir -= dt0; vur(d, d.zehirHasar * dt0, .zehir, sessiz: true); if d.zehir <= 0 { d.zehirHasar = 0 } }
            if d.olu { continue }
            d.soguk = max(0, d.soguk - dt0 * 0.12); d.yavas = max(0, d.yavas - dt0)
            if d.donuk > 0 { d.donuk -= dt0; continue }
            if d.elit == .sifaci, Int(d.yas * 2) != Int((d.yas - dt0) * 2) { for x in yakin(d.konum, 120) where x !== d && x.can < x.enCan { x.can = min(x.enCan, x.can + x.enCan * 0.05) }; if Int(d.yas * 2) % 3 == 0 { olay(.halka(d.konum, 110, Renk(0x7BE38B))) } }
            let dt = dt0 * (d.yavas > 0 ? d.yavasOran : 1) * (d.elit == .cabuk ? 1.45 : 1) * ofke
            if d.boss != nil { devAdim(d, dt) } else if d.sersem > 0 { d.sersem -= dt0 } else { hareket(d, dt); if case .gerilme = d.gidis {} else if !d.olu { atisAdim(d, dt) } }
            if d.itme.boy2 > 4 { if case .yol = d.gidis {} else { d.konum += d.itme * dt0 }; /* yoldaki düşman eğrisinden kopmaz, yalnız görüntüsü esner */ d.itme *= max(0, 1 - 6 * dt0) }
            if d.boss == nil, case .yol = d.gidis {} else if d.boss == nil { d.konum.x = kis(d.konum.x, -60, Ekran.en + 60) }
            if !d.gizli, d.konum.y > -10, d.degiyor(o.konum, 8) {
                if o.zirhli > 0 { if d.testereSogu <= 0 { d.testereSogu = 0.25; vur(d, 80 * guclu, nil); d.itme = (d.konum - o.konum).birim * 260 } }
                else if o.dokunulmaz <= 0 { let vurdu = yarala(d.deger.temas * (1 - Double(kartlar[.diken] ?? 0) * 0.1), d.konum); if d.boss == nil { vur(d, 30 * canCarpani + g.diken * guclu, nil); d.itme = (d.konum - o.konum).birim * 220 }; if vurdu, d.boss != nil { o.itme = V(0, 300) } }
            }
        }
    }
    private func hareket(_ d: DusmanV, _ dt: Double) {
        let once = d.konum
        if d.tur == .mumya, d.evre == 9 { d.sayac -= dt; if d.sayac <= 0 { d.evre = 0; d.gizli = false; olay(.parca(.toz, d.konum, 8, Renk(0xD8CBA6))); olay(.ses(.kukreKucuk)) }; return }
        switch d.gidis {
        case .dizi(let z, let y):
            d.giris = min(1, d.giris + dt * 0.75); let h = z.yer(y); d.konum += (h - d.konum) * min(1, dt * (1.5 + 5 * d.giris))
            // Düzende bekleyen ara sıra dalar
            if d.giris >= 1, z.yas > 3.5, zar.sans(dt * (0.045 + Double(min(kademe, 9)) * 0.005) * ([.tilki, .sirtlan, .kurt, .akbaba, .yarasa, .devekusu].contains(d.tur!) ? 1.9 : 0.5)) { dal(d) }
        case .yol(let y, let boy):
            d.giris += dt * d.deger.hiz * 1.7 / boy; if d.giris >= 1 { d.gidis = .serbest; d.giris = 1; if d.konum.x < 0 || d.konum.x > Ekran.en || d.konum.y < 0 { d.konum = V(kis(d.konum.x, 30, Ekran.en - 30), -30) } } else { d.konum = y.yer(d.giris) }
        case .gerilme: // geri çekilip nişan alır; yön gerilme bitince kilitlenir
            d.hazir -= dt; d.konum.y -= 36 * dt; if d.hazir <= 0 { d.gidis = .dalis(nisan - d.konum) }
        case .dalis(let h):
            d.hiz += (h.birim * d.deger.hiz * 2.6 - d.hiz) * min(1, dt * 5); d.konum += d.hiz * dt
            if d.tur == .tilki { d.konum.x += cos(d.yas * 7 + d.faz) * 70 * dt } // fennek zikzak dalar
            // Kurt çarpmaz: menzile girince soluğunu üfler ve çekilir
            if d.tur == .kurt, d.konum.y > 0 { let u = d.konum.uzak(nisan); if u < 175, u > 90, d.konum.y < nisan.y { let k = d.konum + V(0, d.r * 0.6), n = (nisan - k).birim; for i in -1...1 { ates(.buz, k, n.don(Double(i) * 0.26) * 165, 9) }; olay(.ses(.tukur)); d.gidis = .serbest; d.sayac = -1.2; d.atis = max(d.atis, 1.5) } }
            if d.konum.y > Ekran.boy + 34 { d.konum = V(zar.ara(50, 325), -34); d.gidis = .serbest; d.giris = 0; d.hiz = .sifir }
        case .serbest, .ucus: serbest(d, dt)
        }
        d.hiz = dt > 0 ? (d.konum - once) * (1 / dt) : .sifir; d.aci += (kis(-d.hiz.x / 420, -0.35, 0.35) - d.aci) * min(1, dt * 8)
        if d.tur == .tatu, case .serbest = d.gidis { d.aci = d.yas * 9 * d.sag }
    }
    private func dal(_ d: DusmanV) {
        // Aynı anda dalan sayısı sınırlı: sıra bir anda boşalmasın, işaretler üst üste binmesin
        var yer = Denge.enCokDalan - dusmanlar.lazy.filter { switch $0.gidis { case .gerilme, .dalis: $0.boss == nil && !$0.olu; default: false } }.count
        guard yer > 0 else { d.sayac = min(d.sayac, 1.6); return }
        geril(d, 0); olay(.parca(.uyari, d.konum - V(0, d.r + 12), 1, .beyaz)); yer -= 1; guard d.tur == .sirtlan else { return }
        var c = 0 // sırtlan tek dalmaz: yakındaki en çok iki sırtlan peşinden gelir
        for x in yakin(d.konum, 110) where x !== d && x.tur == .sirtlan && x.sersem <= 0 && x.donuk <= 0 && c < min(2, yer) { switch x.gidis { case .serbest: break; case .dizi where x.giris >= 1: break; default: continue }; c += 1; geril(x, Double(c) * 0.22) }
    }
    /// Sahne için saldırı işareti, 0…1: gerilen ya da ateş etmek üzere olan düşman şişer
    func hazirlik(_ d: DusmanV) -> Double {
        guard let t = d.tur, !d.gizli, d.donuk <= 0, d.sersem <= 0 else { return 0 }
        if case .gerilme = d.gidis { return kis(1.15 - d.hazir / Denge.gerilme, 0, 1) }
        guard d.deger.atis < 90, d.konum.y > 10, d.konum.y < Ekran.boy * 0.78 else { return 0 }
        if [.tilki, .sirtlan].contains(t), case .dizi = d.gidis { return 0 }
        return kis(1 - d.atis / Denge.atisIsareti, 0, 1)
    }
    private func geril(_ d: DusmanV, _ gec: Double) { d.gidis = .gerilme; d.hazir = Denge.gerilme + gec; d.sayac = 0 }
    private func serbest(_ d: DusmanV, _ dt: Double) {
        let v = d.deger.hiz; d.sayac += dt
        func in_(_ y: Double, _ k: Double = 1) { d.konum.y += (y - d.konum.y > 0 ? min(v * k, (y - d.konum.y) * 2) : max(-v * k, (y - d.konum.y) * 2)) * dt }
        func geriDon() { if d.konum.y > Ekran.boy + 34 { d.konum = V(zar.ara(40, 335), -34) } }
        switch d.tur! {
        case .tilki, .sirtlan, .kurt:
            in_(130 + sin(d.faz) * 60); d.konum.x += (nisan.x + sin(d.yas * 1.4 + d.faz) * 110 - d.konum.x) * dt * 0.8
            if d.sayac > 2.6 + d.faz * 0.3 { d.sayac = 0; dal(d) }
        case .yarasa: d.konum += V(cos(d.yas * 3.2 + d.faz) * 95 + (nisan.x - d.konum.x) * 0.35, v * 0.85 + sin(d.yas * 4 + d.faz) * 50) * dt; geriDon()
        case .cingirak: d.konum.y += v * 0.75 * dt; d.konum.x = kis(d.konum.x + cos(d.yas * 2.4 + d.faz) * 130 * dt, 20, Ekran.en - 20); geriDon()
        case .akbaba: in_(100 + sin(d.faz) * 40); d.konum.x += d.sag * v * 1.1 * dt; if d.konum.x < 28 || d.konum.x > Ekran.en - 28 { d.sag = d.konum.x < 100 ? 1 : -1 }; if d.sayac > 7 { d.sayac = 0; dal(d) }
        case .devekusu:
            if d.hazir > 0 { d.hazir -= dt; return } // kenarda işaret verir, sonra koşar
            d.konum.x += d.sag * v * 1.25 * dt; d.konum.y += sin(d.yas * 5) * 20 * dt; if d.konum.y < 70 { d.konum.y += 90 * dt }
            if d.sag > 0 ? d.konum.x > Ekran.en + 40 : d.konum.x < -40 { d.sag *= -1; d.konum.y = kis(nisan.y - zar.ara(60, 260), 80, Ekran.boy * 0.72); d.hazir = 0.7; olay(.parca(.uyari, V(d.sag > 0 ? 20 : Ekran.en - 20, d.konum.y), 1, .beyaz)) }
        case .tatu:
            if d.evre == 0 { d.evre = 1; d.hedef = V(d.sag * 0.7, 0.8).birim }; d.konum += d.hedef * (v * dt)
            if d.konum.x < 18 || d.konum.x > Ekran.en - 18 { d.hedef.x = abs(d.hedef.x) * (d.konum.x < 100 ? 1 : -1); d.konum.x = kis(d.konum.x, 18, Ekran.en - 18); olay(.parca(.toz, d.konum, 2, Renk(0xD8B48A))) }
            if d.konum.y > Ekran.boy - 30 { d.hedef.y = -abs(d.hedef.y) }; if d.konum.y < 40, d.yas > 2 { d.hedef.y = abs(d.hedef.y) }
        case .vatoz:
            switch d.evre { case 0: in_(150); d.konum.x += sin(d.yas + d.faz) * 40 * dt; if d.sayac > 3.2 { d.sayac = 0; d.evre = 1; d.gizli = true; olay(.parca(.kum, d.konum, 12, Renk(0xD8B070))) }
            default: d.konum += (V(nisan.x, kis(nisan.y - 190, 90, 420)) - d.konum).birim * (v * 1.9 * dt); if Int(d.yas * 8) % 2 == 0 { olay(.parca(.toz, d.konum, 1, Renk(0xD8B070))) }
                if d.sayac > 2 { d.sayac = 0; d.evre = 0; d.gizli = false; olay(.parca(.kum, d.konum, 14, Renk(0xD8B070))); for i in 0..<7 { ates(.kum, d.konum, .aci(Double(i) * 2 * .pi / 7, 120), 9) } } }
        case .yengec: in_(170 + sin(d.faz) * 90); d.konum.x += d.sag * v * (d.evre == 1 ? 0.3 : 1) * dt; if d.konum.x < 30 || d.konum.x > Ekran.en - 30 { d.sag = d.konum.x < 100 ? 1 : -1 }
            if d.sayac > (d.evre == 1 ? 1.5 : 3) { d.sayac = 0; d.evre = 1 - d.evre }
        case .cin: in_(140 + sin(d.faz) * 70); if d.sayac > 2.7 { d.sayac = 0; olay(.parca(.duman, d.konum, 7, Renk(0x6B7FE0))); d.konum = V(zar.ara(40, 335), zar.ara(70, 300)); olay(.parca(.duman, d.konum, 7, Renk(0x6B7FE0))) }
        case .semender: d.konum.y += v * 0.55 * dt; d.konum.x = kis(d.konum.x + cos(d.yas * 1.7 + d.faz) * 120 * dt, 24, Ekran.en - 24); if d.sayac > 0.5 { d.sayac = 0; if d.konum.y > 20 { alan(.ates, d.konum, r: 15, sure: 1.9, hasar: 8) } }; geriDon()
        case .ruh: in_(140 + sin(d.faz * 2) * 80); d.konum.x += cos(d.yas * 1.2 + d.faz) * v * dt
        case .camgoz: in_(110 + sin(d.faz) * 50); d.konum.x += (nisan.x + cos(d.faz) * 120 - d.konum.x) * dt * 0.5
        case .golemcik: d.konum += V((nisan.x - d.konum.x) * 0.6, v) * dt; d.konum += V(d.hiz.x * 0.0, 0); geriDon()
        case .golem, .mumya, .kaktus, .sfenks, .testi, .iskelet, .kobra, .varan, .kirpi:
            in_(kis(120 + d.yas * 9 + sin(d.faz) * 60, 60, Ekran.boy * 0.56), 0.9); d.konum.x += sin(d.yas * 0.9 + d.faz) * v * 0.9 * dt
        }
        if d.konum.y > 0 { d.konum.x = d.tur == .devekusu ? d.konum.x : kis(d.konum.x, 16, Ekran.en - 16) }
    }

    private func atisAdim(_ d: DusmanV, _ dt: Double) {
        guard d.konum.y > 10, d.konum.y < Ekran.boy * 0.78, !d.gizli, d.deger.atis < 90 else { return }
        d.atis -= dt; guard d.atis <= 0 else { return }
        if d.tur == .akbaba, abs(nisan.x - d.konum.x) > 46, d.atis > -1.6 { return } // taşı tam tependeyken bırakır
        // Kalabalıkta tek tek atış seyrekleşir; ekran mermiye boğulmaz
        d.atis = d.deger.atis * zar.ara(0.8, 1.35) * Denge.zorAtis[ayar.zorluk.rawValue] * (1 + Double(dusmanlar.count) * 0.035) / (d.elit != nil ? 1.7 : 1)
        let k = d.konum + V(0, d.r * 0.6), n = (nisan - k).birim
        func yelpaze(_ t: DusmanMermi, _ a: Int, _ ac: Double, _ h: Double, _ hs: Double) { let a = a + (d.elit != nil ? 2 : 0); for i in 0..<a { ates(t, k, n.don((Double(i) - Double(a - 1) / 2) * ac) * h, hs) } }
        switch d.tur! {
        case .tilki, .sirtlan: if case .dizi = d.gidis { dal(d) } else { yelpaze(.kum, 1, 0, 165, 8) }
        case .cingirak: yelpaze(.zehir, 1, 0, 175, 9)
        case .akbaba: ates(.kum, k, V(0, 190), 10)
        case .kaktus: let a = d.elit != nil ? 10 : 6, f = zar.bir(); for i in 0..<a { ates(.diken, k, .aci((Double(i) + f) * 2 * .pi / Double(a), 125), 8) }
        case .varan: for i in 0..<3 { let g0 = Double(i) * 0.13; takvim.append((dalgaZaman + g0, { [weak d, self] in if let d, !d.olu { ates(.zehir, d.konum + V(0, d.r * 0.6), n * 235, 8) } })) }
        case .kobra: yelpaze(.zehir, 3, 0.28, 155, 9); olay(.ses(.tukur))
        case .devekusu: ates(.kum, k, V(0, 160), 9)
        case .vatoz: yelpaze(.kum, 2, 0.22, 165, 9)
        case .mumya: ates(.sargi, k, n * 120, 9)?.donus = 1.1
        case .iskelet: yelpaze(.kemik, 2, 0.3, 170, 10)
        case .golem: yelpaze(.kum, 3, 0.4, 145, 11)
        case .cin: yelpaze(.kor, 2, 0.18, 190, 10)
        case .sfenks: var c = 0; for x in yakin(d.konum, 130) where x !== d && x.kalkan <= 0 && c < 3 { x.kalkan = x.enCan * 0.4; x.koruyan = d; c += 1; olay(.halka(x.konum, x.r * 1.6, Renk(0x2FC7C9))) }; yelpaze(.kor, 1, 0, 170, 10)
        case .camgoz: let x = Isin(.goz, d.konum, nisan, en: 9, uyari: 1.15, sure: 0.4, hasar: 15); x.sahip = d; x.sahipVar = true; x.b = d.konum + n * 900; isinlar.append(x); olay(.ses(.lazerHazir))
        case .kurt: yelpaze(.buz, 3, 0.24, 175, 9)
        case .yengec: for y in [-0.45, 0.45] { ates(.buz, k, V(0, 160).don(y), 9) }
        case .semender: yelpaze(.kor, 2, 0.3, 170, 10)
        case .ruh:
            if let e = dusmanlar.first(where: { $0 !== d && $0.tur == .ruh && !$0.olu && $0.konum.uzak(d.konum) < 230 && $0.konum.y > 20 }) { let x = Isin(.ruh, d.konum, e.konum, en: 7, uyari: 0.8, sure: 0.9, hasar: 12); x.sahipVar = true; x.sahip = d; x.hedefli(e); isinlar.append(x) }
            else { for i in 0..<5 { ates(.simsek, k, .aci(Double(i) * 2 * .pi / 5 + d.yas, 150), 9) } }
        default: break
        }
    }

    // MARK: devler
    func devGetir() {
        let b: Boss = ayar.mod == .avcilar ? Boss.allCases[min(bolgeSayisi, 9)] : ayar.mod == .sonsuz && bolgeSayisi % 5 == 4 ? .serap : bolge.boss
        let c = Denge.bossCan[b]! * canCarpani * (ayar.mod == .avcilar ? 0.8 : 1), d = DusmanV(boss: b, V(187.5, -140), can: c); d.giris = 1.9; dusmanlar.append(d); dev = d
        olay(.pano(b.ad, b.aciklama)); olay(.ses(.uyari)); olay(.ses(.bossKukreme)); olay(.sarsinti(8)); olay(.titre(3)); bossTakvim = []; sonDesen = -1; d.sayac = 2.6
        esya(.hurma, V(90, 0)); esya(.hurma, V(285, 0)); if o.can < o.enCan * 0.5 { esya(.matara, V(187, 0)) }
    }
    private func agizlar(_ d: DusmanV) -> [V] { let l = BossResim.nokta(d.boss!).agiz; return l.isEmpty ? [d.konum] : l.map { d.konum + $0 } }
    private func devAdim(_ d: DusmanV, _ dt: Double) {
        let ev = d.can < d.enCan * 0.33 ? 2 : d.can < d.enCan * 0.66 ? 1 : 0, ustY = min(165, Ekran.boy * 0.25)
        if ev > d.evre { d.evre = ev; bossTakvim = []; d.sayac = 1.5; d.gidis = .serbest; olay(.ses(.bossKukreme)); olay(.sarsinti(9)); olay(.pano(ev == 1 ? "Öfkelendi!" : "Son nefesi!", "")); olay(.halka(d.konum, 260, d.boss!.renk)); dmermiSil(); durakla(Denge.durusDev, hep: true); esya(.hurma, d.konum); esya(zar.sans(0.6) ? .matara : .kalkan, d.konum) }
        if d.giris > 0 { d.giris -= dt; d.konum += (V(187.5, ustY) - d.konum) * min(1, dt * 2.2); return }
        switch d.gidis {
        case .dalis(let h): d.konum += h * dt; if d.konum.y > Ekran.boy * 0.78 { d.gidis = .ucus; olay(.sarsinti(8)); for i in 0..<9 { ates(.kum, d.konum, .aci(-.pi * Double(i) / 8, 150), 10) } }
        case .ucus: d.konum += (V(187.5, ustY) - d.konum) * min(1, dt * 1.9); if d.konum.y < ustY + 14 { d.gidis = .serbest }
        default: let g0 = d.boss == .firavun || d.boss == .tanri ? 46.0 : 72; d.faz += dt * (0.7 + Double(d.evre) * 0.16); d.konum.x += (187.5 + sin(d.faz) * g0 - d.konum.x) * min(1, dt * 3); d.konum.y += (ustY + sin(d.faz * 1.7) * 13 - d.konum.y) * min(1, dt * 3)
        }
        d.hiz = V(cos(d.faz) * 50, 0)
        for i in bossTakvim.indices { bossTakvim[i].t -= dt }
        while let i = bossTakvim.firstIndex(where: { $0.t <= 0 }) { let x = bossTakvim.remove(at: i); x.is_(); if d.olu { return } }
        if bossTakvim.isEmpty { d.sayac -= dt; if d.sayac <= 0, case .serbest = d.gidis { desen(d) } }
    }
    private enum Desen { case yelpaze, halka, sarmal, nisan, yagmur, duvar, supurme, ikiIsin, cagir, hucum, tuzak, ciftHalka, hilal, izle }
    private static let desenler: [Boss: ([Desen], DusmanMermi, Dusman, [Tuzak])] = [
        .ejder: ([.yelpaze, .hucum, .yagmur, .halka, .cagir, .nisan], .kum, .tilki, [.girdap]), .kanat: ([.yelpaze, .hucum, .sarmal, .tuzak, .cagir, .nisan], .diken, .akbaba, [.hortum]),
        .uckobra: ([.nisan, .yelpaze, .sarmal, .tuzak, .cagir, .ciftHalka], .zehir, .cingirak, [.zehir]), .mamut: ([.duvar, .hucum, .halka, .supurme, .cagir, .nisan], .kemik, .iskelet, [.kaya]),
        .firavun: ([.supurme, .izle, .halka, .tuzak, .cagir, .sarmal], .sargi, .mumya, [.cit]), .kale: ([.duvar, .yagmur, .yelpaze, .tuzak, .cagir, .ciftHalka], .buz, .yengec, [.gayzer, .cit]),
        .aykurdu: ([.hilal, .hucum, .nisan, .tuzak, .cagir, .sarmal], .buz, .kurt, [.ayaz]), .obsidyen: ([.hucum, .ikiIsin, .ciftHalka, .tuzak, .cagir, .yagmur], .kor, .semender, [.gayzer]),
        .tanri: ([.sarmal, .supurme, .duvar, .tuzak, .ciftHalka, .cagir, .izle, .hilal, .hucum], .simsek, .ruh, [.cit, .girdap, .hortum]), .serap: ([.nisan, .hucum, .sarmal, .yelpaze, .hilal, .ikiIsin], .kor, .cin, [.ayaz])]
    private func desen(_ d: DusmanV) {
        let (l, t, yavru, tz) = Self.desenler[d.boss!]!; var i = zar.tam(l.count); while i == sonDesen || (l[i] == .cagir && dusmanlar.count > 7) { i = zar.tam(l.count) }; sonDesen = i
        let ev = d.evre, z = ayar.zorluk.rawValue, ek = ev + z - 1, h = 10 + Double(ev)
        func s(_ t: Double, _ x: @escaping () -> Void) { bossTakvim.append((t, x)) }
        var bitis = 1.0
        switch l[i] {
        case .yelpaze: for k in 0..<(3 + ev) { s(Double(k) * 0.55) { [self] in for a in agizlar(d).prefix(2) { let n = (nisan - a).birim, c = 5 + ek; for j in 0..<c { ates(t, a, n.don((Double(j) - Double(c - 1) / 2) * 0.23) * 175, h) } } } }; bitis = Double(3 + ev) * 0.55
        case .halka: for k in 0..<(2 + ev) { s(Double(k) * 0.8) { [self] in let c = 15 + ek * 3, f = zar.bir(); for j in 0..<c { ates(t, d.konum, .aci((Double(j) + f) * 2 * .pi / Double(c), 135), h) } } }; bitis = Double(2 + ev) * 0.8
        case .ciftHalka: for k in 0..<(2 + ev) { s(Double(k) * 1.0) { [self] in let c = 12 + ek * 2; for j in 0..<c { let a = Double(j) * 2 * .pi / Double(c); ates(t, d.konum, .aci(a, 125), h); ates(t, d.konum, .aci(a + .pi / Double(c), 178), h) } } }; bitis = Double(2 + ev)
        case .sarmal: let c = 26 + ev * 9, y = zar.isaret(); for k in 0..<c { s(Double(k) * 0.1) { [self] in let a = Double(k) * 0.37 * y; for q in 0..<(ev == 2 ? 3 : 2) { ates(t, d.konum + V(0, 20), .aci(a + Double(q) * 2 * .pi / (ev == 2 ? 3 : 2), 142), h) } } }; bitis = Double(c) * 0.1
        case .nisan: for k in 0..<(7 + ek * 2) { s(Double(k) * 0.23) { [self] in let l = agizlar(d), a = l[k % l.count]; ates(t, a, (nisan - a).birim * 235, h) } }; bitis = Double(7 + ek * 2) * 0.23
        case .izle: for k in 0..<(4 + ek) { s(Double(k) * 0.42) { [self] in let l = agizlar(d), a = l[k % l.count]; ates(.sargi, a, V(zar.ara(-90, 90), 90), h)?.donus = 1.5 } }; bitis = 2.2
        case .yagmur: for k in 0..<(16 + ek * 5) { s(Double(k) * 0.16) { [self] in ates(t, V(k % 5 == 0 ? nisan.x : zar.ara(12, 363), -12), V(zar.ara(-14, 14), 205), h) } }; bitis = 3
        case .duvar: for k in 0..<(2 + ev) { s(Double(k) * 1.35) { [self] in let bos = zar.ara(65, 310); for j in 0..<16 { let x = 12 + Double(j) * 23.4; if abs(x - bos) > 46 - Double(ev) * 3 { ates(t, V(x, -14), V(0, 150), h) } } } }; bitis = Double(2 + ev) * 1.35
        case .supurme: let y = zar.isaret(); olay(.ses(.lazerHazir)); let a = agizlar(d)[0], x = Isin(.boss, a, a + V(0, 900).don(0.95 * y), en: 21, uyari: 1.25, sure: 2.1, hasar: 18); x.sahip = d; x.sahipVar = true; x.kay = a - d.konum; x.donme = -0.9 * y; isinlar.append(x)
            if ev > 0 { s(1.4) { [self] in for j in 0..<8 { ates(t, d.konum, .aci(Double(j) * .pi / 7, 130), h) } } }; bitis = 3.1
        case .ikiIsin: olay(.ses(.lazerHazir)); for y in [-1.0, 1.0] { let a = d.konum + V(y * 60, 30), x = Isin(.boss, a, a + V(y * 60, 900), en: 17, uyari: 1.15, sure: 1.9, hasar: 17); x.sahip = d; x.sahipVar = true; x.kay = a - d.konum; x.donme = y * (ev > 0 ? 0.24 : 0.12); isinlar.append(x) }
            for k in 0..<(3 + ek) { s(1.2 + Double(k) * 0.4) { [self] in ates(t, d.konum, (nisan - d.konum).birim * 190, h) } }; bitis = 3
        case .cagir: olay(.ses(.kukreKucuk)); for k in 0..<(3 + ek) { s(Double(k) * 0.35) { [self] in let x = ekle(yavru, d.konum + V(Double(k % 3 - 1) * 60, 20)); x.can *= 0.6; x.enCan = x.can; x.gidis = .serbest } }; bitis = 1.8
        case .hucum: let c = ev == 2 ? 2 : 1; for k in 0..<c { s(Double(k) * 2.9) { [self] in olay(.parca(.uyari, d.konum + V(0, 90), 1, .beyaz)); olay(.ses(.uyari)) }; s(Double(k) * 2.9 + 0.75) { [self] in let y = V(kis(nisan.x, 90, 285), Ekran.boy) - d.konum; d.gidis = .dalis(y.birim * 560); olay(.ses(.kukreKucuk)) } }; bitis = Double(c) * 2.9
        case .tuzak: for k in 0..<(1 + min(ev, 1)) { s(Double(k) * 1.5) { [self] in tuzakKur(zar.sec(tz)) } }; for k in 0..<(3 + ek) { s(0.6 + Double(k) * 0.5) { [self] in let a = agizlar(d)[0]; ates(t, a, (nisan - a).birim * 180, h) } }; bitis = 2.4
        case .hilal: for k in 0..<(3 + ev) { s(Double(k) * 0.7) { [self] in let a = d.konum + V(0, 30), n = (nisan - a).yon, y = k % 2 == 0 ? 1.0 : -1.0; for j in 0..<(7 + ek) { let m = ates(t, a, .aci(n + (Double(j) - 3) * 0.2, 200 - abs(Double(j) - 3) * 14), h); m?.ivme = V.aci(n + y * .pi / 2, 42) } } }; bitis = Double(3 + ev) * 0.7
        }
        if bossTakvim.isEmpty { s(0.1) {} }
        d.sayac = (1.25 - Double(ev) * 0.25) * Denge.zorAtis[z] + (l[i] == .supurme || l[i] == .ikiIsin ? bitis : 0.3)
    }
}
extension Isin { func hedefli(_ e: DusmanV) { ikinci = e } }
