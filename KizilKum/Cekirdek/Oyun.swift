import Foundation

/// Oyunun tamamı: çizimden ve telefondan bağımsız. Sahne her karede adim(dt) çağırır, varlıkları ve olayları gösterir.
final class Oyun {
    enum Evre { case oynuyor, kart([KartSecenek]), bolge(BolgeOzeti), bitti }
    struct Oyuncu {
        var konum = V(Ekran.en / 2, Ekran.boy - 120), hedef = V(Ekran.en / 2, Ekran.boy - 120), can = 100.0, enCan = 100.0
        var dokunulmaz = 1.5, kalkan = 0, zirhli = 0.0, yavas = 0.0, itme = V.sifir, yatis = 0.0, atilim = 0.0, atilimYon = V(0, -1), hizli = 0.0
    }
    struct Guc { var hasar = 1.0, atis = 1.0, kritik = 0.05, kritikHasar = 1.7, zirh = 1.0, cekim = 72.0, hiz = 640.0, alan = 1.0, sure = 1.0, sans = 1.0, xp = 1.0, ozel = 1.0, vampir = 0.0, diken = 0.0, ikiz = 0.0, kacinma = 0.0, onarim = 0.0, altin = 1.0 }

    let ayar: KosuAyari
    var zar: Zar
    internal(set) var evre = Evre.oynuyor
    var bolge: Bolge
    /// 1...8 (8 = dev). sonsuzda toplam dalga ayrıca sayılır
    var dalga = 0, toplamDalga = 0, bolgeSayisi = 0
    static let dalgaSayisi = 8
    var o = Oyuncu(), g = Guc()
    var silahlar: [(tur: Silah, seviye: Int)] = [], kartlar: [Kart: Int] = [:]
    var soguma: [Silah: Double] = [:]
    var dusmanlar: [DusmanV] = [], mermiler: [Mermi] = [], dmermiler: [DMermi] = [], esyalar: [EsyaV] = [], tuzaklar: [TuzakV] = [], alanlar: [Alan] = [], isinlar: [Isin] = [], diziler: [Dizi] = []
    var testereler: [V] = [], sahinler: [V] = []
    var olaylar: [Olay] = [], silinen: [Varlik] = []
    /// Simurg vb. için kalan hak
    var simurg = 0, yeniden = 0
    var seviye = 1, xp = 0.0, bekleyenKart = 0
    /// Her yeni kart takımında artar: kart ekranı buna bakıp baştan kurulur
    private(set) var kartNo = 0
    var ozel = 0.0 { didSet { if ozel >= 100, oldValue < 100 { olay(.ses(.gucHazir)); olay(.titre(1)) } } }
    var puan = 0, altin = 0, kombo = 0, enKombo = 0, komboSure = 0.0
    var say: [String: Int] = [:]
    var zaman = 0.0, dalgaZaman = 0.0, ara = 1.6, kumSaati = 0.0
    var takvim: [(t: Double, is_: () -> Void)] = [], bossTakvim: [(t: Double, is_: () -> Void)] = []
    var dev: DusmanV?
    /// Duvar: dalga içinde alınan darbe, bölgede alınan hasar
    var dalgaDarbe = 0, bolgeHasar = 0.0, bolgeBas = (altin: 0, puan: 0, oldur: 0, zaman: 0.0)
    var bitisSayaci = -1.0, bolgeler: [String: Int] = [:], sonDesen = -1, ritim = 0
    private var bitti = false, kazandi = false
    /// Son kayıt noktası; her yenisinde noktaNo artar, Depo buna bakıp diske yazar
    private(set) var nokta: YarimKosu?, noktaNo = 0
    private var devBitti = false
    var testereAci = 0.0
    /// Kıl payı kaçılan mermi (yalnız ölçüm için) ve sonrakine kalan ara
    private(set) var siyirma = 0
    private var siyirmaAra = 0.0
    /// Vuruş durağı: sürerken düşman tarafı neredeyse durur
    private(set) var durus = 0.0
    private var durusAra = 0.0

    init(_ a: KosuAyari) {
        ayar = a; zar = Zar(a.tohum); bolge = a.bolge
        silahlar = [(a.silah, 1)]
        guncelleGuc(); o.can = o.enCan; yeniden = a.gel(.kader) + 1
        // İleri bölgeden başlayan, o bölgeye yetecek kadar kart alır: çoğu hazır, son üçünü oyuncu seçer
        let k = a.mod == .avcilar ? 4 : bolge.sira * 7
        for _ in 0..<max(0, k - 3) { if let s = kartUret().max(by: { deger($0) < deger($1) }) { uygula(s); seviye += 1 } }
        o.can = o.enCan
        bekleyenKart = min(k, 3) + a.gel(.baslangic); bolgeBasla()
        if bekleyenKart > 0 { evre = .kart(kartUret()) }
        noktaAl()
    }
    init(devam y: YarimKosu) {
        ayar = y.ayar; zar = Zar(y.ayar.tohum &+ UInt64(y.sonuc.puan) &+ 77); bolge = y.bolge
        silahlar = Silah.allCases.compactMap { s in y.silahlar[s.rawValue].map { (s, $0) } }
        if let i = silahlar.firstIndex(where: { $0.tur == y.ayar.silah }) { silahlar.insert(silahlar.remove(at: i), at: 0) }
        for (k, v) in y.kartlar { if let k = Kart(rawValue: k) { kartlar[k] = v } }
        seviye = y.seviye; xp = y.xp; puan = y.sonuc.puan; altin = y.sonuc.altin; say = y.sonuc.say; bolgeler = y.sonuc.bolgeler; enKombo = say["kombo"] ?? 0
        yeniden = y.yeniden; simurg = y.simurg; bolgeSayisi = y.sonuc.bolgeler.count; zaman = Double(say["sure"] ?? 0); toplamDalga = say["dalga"] ?? 0
        guncelleGuc(); o.can = max(y.can, 1); ozel = y.ozel; bolgeBasla()
        if let k = y.yer {
            dalga = k.dalga; bolgeSayisi = k.bolgeSayisi; bekleyenKart = k.bekleyenKart; o.kalkan = k.kalkan; kombo = k.kombo; komboSure = k.komboSure; zaman = k.zaman; bolgeHasar = k.bolgeHasar; bitisSayaci = k.bitisSayaci
            bolgeBas = (k.basAltin, k.basPuan, k.basOldur, k.basZaman); zar = k.zar
            for e in k.esyalar { let x = EsyaV(e.tur, e.konum, e.deger); x.cekiliyor = true; esyalar.append(x) }
            if let z = k.ozet { evre = .bolge(z) } else if let l = k.kartlar { kartNo += 1; evre = .kart(l) }
        }
        noktaAl()
    }
    /// Düşmansız an mı (dalga arası, dev sonrası, bölge sonu ekranı): koşu ancak burada kayıpsız saklanır
    private var sakin: Bool { if case .bitti = evre { return false }; if case .bolge = evre { return true }; return dev == nil && dusmanlar.isEmpty && (ara > 0 || bitisSayaci >= 0) }
    private func noktaAl() { nokta = yarim; noktaNo += 1 }
    /// Uygulama arkaya geçerken saklanacak hâl: sakinse şu an, dalga ortasıysa o dalganın başı
    var saklanacak: YarimKosu? { if case .bitti = evre { return nil }; return sakin ? yarim : nokta }
    private var yer: KosuYeri {
        var k = KosuYeri(dalga: dalga, bolgeSayisi: bolgeSayisi, bekleyenKart: bekleyenKart, kalkan: o.kalkan, kombo: kombo, komboSure: komboSure, zaman: zaman, bolgeHasar: bolgeHasar, bitisSayaci: bitisSayaci, basAltin: bolgeBas.altin, basPuan: bolgeBas.puan, basOldur: bolgeBas.oldur, basZaman: bolgeBas.zaman, zar: zar, esyalar: esyalar.filter { !$0.olu }.map { .init(tur: $0.tur, konum: $0.konum, deger: $0.deger) })
        if case .kart(let l) = evre { k.kartlar = l }; if case .bolge(let z) = evre { k.ozet = z }; return k
    }
    var yarim: YarimKosu {
        YarimKosu(ayar: ayar, bolge: bolge, silahlar: Dictionary(uniqueKeysWithValues: silahlar.map { ($0.tur.rawValue, $0.seviye) }), kartlar: Dictionary(uniqueKeysWithValues: kartlar.map { ($0.key.rawValue, $0.value) }), can: o.can, seviye: seviye, xp: xp, sonuc: sonuc, ozel: ozel, yeniden: yeniden, simurg: simurg, yer: yer)
    }
    var sonuc: KosuSonucu {
        var k = KosuSonucu(); k.mod = ayar.mod; k.gemi = ayar.gemi; k.zorluk = ayar.zorluk; k.puan = puan; k.altin = altin; k.bolgeler = bolgeler; k.kazandi = kazandi; k.katman = ayar.katman; k.evrimli = seviyesi(ayar.silah) >= 10 ? ayar.silah : nil
        k.say = say; k.say["kombo"] = enKombo; k.say["sure"] = Int(zaman); k.say["seviye"] = seviye; k.say["altin"] = altin; k.say["dalga"] = toplamDalga; return k
    }
    var muzik: Muzik { dev != nil && dev?.olu == false ? Self.muzikler(bolge).dev : Self.muzikler(bolge).yol }
    static func muzikler(_ b: Bolge) -> (yol: Muzik, dev: Muzik) { (Muzik(rawValue: b.rawValue)!, b == .firtina ? .sonBoss : .boss) }
    /// Müzik katmanı 0...2: gerilim
    var gerilim: Double { dev != nil ? 1 : kis(Double(dalga - 1) / 6, 0, 1) * 0.55 + (o.can < o.enCan * 0.3 ? 0.35 : 0) }
    var eldekiler: [KartSecenek] { silahlar.map { KartSecenek(tur: .silah($0.tur), seviye: $0.seviye) } + Kart.allCases.compactMap { k in kartlar[k].map { KartSecenek(tur: .pasif(k), seviye: $0) } } }
    func seviyesi(_ s: Silah) -> Int { silahlar.first { $0.tur == s }?.seviye ?? 0 }

    @inline(__always) func olay(_ x: Olay) { if olaylar.count < 400 { olaylar.append(x) } }

    // MARK: güç hesabı
    func guncelleGuc() {
        let z = { (k: Kart) in Double(self.kartlar[k] ?? 0) }, a = { (k: Gelistirme) in Double(self.ayar.gel(k)) }
        var n = Guc(); var can = 100.0
        switch ayar.gemi {
        case .sahin: break
        case .engerek: can = 85; n.hasar = 1.1
        case .tosbaga: can = 150; n.hiz = 500; n.zirh = 0.9
        case .ceylan: can = 85; n.hiz = 860; n.atis = 1.08
        case .firuze: can = 95; n.kritik += 0.08
        case .kor: can = 105; n.hasar = 1.08
        case .hayalet: can = 80; n.kacinma = 0.2; n.hiz = 700
        case .vaha: can = 110; n.onarim = 0.7
        case .gunes: can = 130; n.hasar = 1.12; n.hiz = 700; n.ozel = 1.15
        }
        can += a(.govde) * 8 + z(.can) * 20
        n.hasar *= (1 + a(.namlu) * 0.04) * (1 + z(.hasar) * 0.12); n.atis *= (1 + a(.tetik) * 0.03) * (1 + z(.atis) * 0.10)
        n.kritik += z(.kritik) * 0.06; n.kritikHasar += z(.kritik) * 0.15; n.zirh *= pow(0.92, z(.zirh)) * pow(0.98, a(.zirh))
        n.cekim *= (1 + z(.miknatis) * 0.35) * (1 + a(.cekim) * 0.1); n.hiz *= (1 + z(.ceviklik) * 0.08) * (1 + a(.pervane) * 0.03)
        n.alan += z(.alan) * 0.14; n.sure += z(.sure) * 0.18; n.sans += z(.sans) * 0.15; n.xp *= (1 + z(.bilgelik) * 0.1) * (1 + a(.ogrenme) * 0.04)
        n.ozel *= (1 + z(.ozel) * 0.15) * (1 + a(.guc) * 0.05); n.vampir = z(.vampir) * 0.03; n.diken = z(.diken) * 40; n.ikiz = z(.ikizler) * 0.08; n.altin = (1 + a(.kese) * 0.08) * ayar.zorluk.altinCarpani
        if ayar.kural == .camTop { n.hasar *= 2; can *= 0.5 }
        if ayar.kural == .hizli { n.xp *= 1.25 }
        if ayar.kural == .hurmaBolluk { n.ozel *= 2.5 }
        let oran = o.enCan > 0 ? can - o.enCan : 0; g = n; o.enCan = can; if oran > 0 { o.can += oran }; o.can = min(o.can, can)
    }
    /// Düşman gücünü belirleyen kademe: sonsuzda 9'dan sonra da artar
    var kademe: Int { ayar.mod == .sonsuz || ayar.mod == .avcilar ? bolgeSayisi : bolge.sira }
    var canCarpani: Double {
        let i = kademe, t = i < 9 ? Denge.bolgeCan[i] : Denge.bolgeCan[8] * pow(1.32, Double(i - 8))
        var c = t * (1 + 0.05 * Double(dalga - 1)) * Denge.zorCan[ayar.zorluk.rawValue] * pow(Denge.katmanCan, Double(ayar.katman ?? 0))
        if ayar.kural == .suru { c *= 0.6 }; if ayar.kural == .devler { c *= 1.7 }; return c
    }
    var hasarCarpani: Double { Denge.bolgeHasar(kademe) * Denge.zorHasar[ayar.zorluk.rawValue] * pow(Denge.katmanHasar, Double(ayar.katman ?? 0)) }
    var mermiHizi: Double { Denge.zorMermi[ayar.zorluk.rawValue] * (ayar.kural == .hizli ? 1.25 : 1) * (1 + Double(min(kademe, 12)) * 0.018) }

    // MARK: kartlar
    static let silahYuvasi = 5, kartYuvasi = 6
    func kartUret() -> [KartSecenek] {
        kartNo += 1
        var h: [(KartSecenek, Double)] = []
        for s in silahlar where s.seviye < 10 { h.append((KartSecenek(tur: .silah(s.tur), seviye: s.seviye + 1), s.seviye >= 6 ? 4.2 : 3.2)) }
        if silahlar.count < Self.silahYuvasi { let l = ayar.acikSilahlar.filter { s in !silahlar.contains { $0.tur == s } }, w = (silahlar.count < 3 ? 8.0 : 4.0) / Double(max(l.count, 1)); for s in l { h.append((KartSecenek(tur: .silah(s), seviye: 1), w)) } }
        let dolu = kartlar.count >= Self.kartYuvasi
        for k in Kart.allCases { let n = kartlar[k] ?? 0; if n < k.enCok, !(dolu && n == 0) { h.append((KartSecenek(tur: .pasif(k), seviye: n + 1), k == .simurg ? 0.35 : n > 0 ? 1.1 : 0.75)) } }
        var c: [KartSecenek] = []
        while c.count < 3, !h.isEmpty { let i = zar.agirlikli(h.map(\.1)); c.append(h.remove(at: i).0) }
        if c.count < 3 { c.append(KartSecenek(tur: .altin(40 + kademe * 15))) }
        if c.count < 3 { c.append(KartSecenek(tur: .can)) }
        return c
    }
    /// Hazır kart seçiminde ve botta kullanılan kaba değer
    func deger(_ s: KartSecenek) -> Double { switch s.tur { case .silah: s.seviye == 1 ? (silahlar.count < 3 ? 5 : 2.5) : 3 + Double(s.seviye) * 0.35; case .pasif(let k): [.hasar, .atis].contains(k) ? 4.4 : [.can, .zirh, .kritik].contains(k) ? 3.6 : 2; default: 0 } }
    private func uygula(_ s: KartSecenek) {
        switch s.tur {
        case .silah(let t):
            if let i = silahlar.firstIndex(where: { $0.tur == t }) { silahlar[i].seviye = s.seviye } else { silahlar.append((t, 1)) }
            if s.seviye >= 10 { say["evrim", default: 0] += 1; olay(.ses(.evrim)); olay(.pano(t.evrimAd, "\(t.ad) evrimleşti!")); olay(.beyaz(t.renk)) }
        case .pasif(let k): kartlar[k] = s.seviye; if k == .simurg { simurg += 1 }; guncelleGuc(); if k == .can { o.can = min(o.enCan, o.can + 20) }
        case .altin(let n): altin += n
        case .can: o.can = min(o.enCan, o.can + o.enCan * 0.3)
        }
    }
    func kartSec(_ i: Int) {
        guard case .kart(let l) = evre, l.indices.contains(i) else { return }
        uygula(l[i]); say["kart", default: 0] += 1; bekleyenKart -= 1; olay(.ses(.kartSec)); o.dokunulmaz = max(o.dokunulmaz, 1)
        evre = bekleyenKart > 0 ? .kart(kartUret()) : .oynuyor
    }
    func yenidenCek() { guard case .kart = evre, yeniden > 0 else { return }; yeniden -= 1; evre = .kart(kartUret()) }
    func xpVer(_ x: Double) {
        xp += x * g.xp
        while xp >= Denge.xpGerek(seviye) { xp -= Denge.xpGerek(seviye); seviye += 1; bekleyenKart += 1; olay(.ses(.seviye)); olay(.titre(2)); olay(.halka(o.konum, 90, Renk(0xFFC93C))) }
    }

    // MARK: bölge akışı
    private func bolgeBasla() {
        dalga = 0; ara = 1.4; bolgeHasar = 0; bolgeBas = (altin, puan, say["oldur"] ?? 0, zaman); bitisSayaci = -1; dev = nil
        olay(.bolge(bolge)); if ayar.mod == .avcilar { dalga = Self.dalgaSayisi - 1 }
    }
    /// Bu bölge bitince gelecek olan; sahne zeminini ve müziğini önceden hazırlar
    var gelecekBolge: Bolge? { sonraki(bolgeSayisi + 1) }
    private func sonraki(_ biten: Int) -> Bolge? {
        switch ayar.mod { case .sefer: return bolge.sira + 1 < Bolge.allCases.count ? Bolge.allCases[bolge.sira + 1] : nil
        case .sonsuz: return Bolge.allCases[(bolge.sira + 1) % 9]; case .gunluk: return nil; case .avcilar: return biten < 10 ? Bolge.allCases[min(biten, 8)] : nil }
    }
    func sonrakiBolge() {
        guard case .bolge(let z) = evre, let s = z.sonraki else { return }
        bolge = s; o.can = min(o.enCan, o.can + o.enCan * (0.25 + Double(ayar.gel(.onarim)) * 0.05)); evre = .oynuyor; bolgeBasla()
    }
    func birak() { if case .bolge = evre { kazandi = true }; evre = .bitti }
    private func bolgeBitti() {
        bolgeSayisi += 1; let oran = bolgeHasar / o.enCan, y = oran < 0.45 ? 3 : oran < 1.1 ? 2 : 1
        let odul = Int(Double(60 + kademe * 35 + y * 20) * g.altin); altin += odul
        if ayar.mod == .sefer { bolgeler[bolge.rawValue] = max(bolgeler[bolge.rawValue] ?? 0, y) }
        let s = sonraki(bolgeSayisi), z = BolgeOzeti(bolge: bolge, yildiz: y, altin: altin - bolgeBas.altin, puan: puan - bolgeBas.puan, oldur: (say["oldur"] ?? 0) - bolgeBas.oldur, enKombo: enKombo, sure: Int(zaman - bolgeBas.zaman), sonraki: s)
        if s == nil { kazandi = true; olay(.ses(.kazandi)); evre = .bitti; return }
        if ayar.mod == .sefer { olay(.ses(.kazandi)); evre = .bolge(z) }
        else { evre = .bolge(z); sonrakiBolge(); if ayar.mod == .avcilar { bekleyenKart += 3 } }
    }
    private func dalgaBasla() {
        noktaAl()
        dalga += 1; toplamDalga += 1; dalgaZaman = 0; dalgaDarbe = 0; takvim = []; diziler = []
        if dalga >= Self.dalgaSayisi { devGetir() } else { olay(.pano("Dalga \(dalga)", "")); olay(.ses(.dalga)); dalgaKur() }
    }

    // MARK: ana adım (sabit 1/60)
    func adim(_ dt: Double) {
        guard case .oynuyor = evre else { return }
        zaman += dt; dalgaZaman += dt
        // Silinenleri sahne almadıysa (test) biriktirme
        if silinen.count > 4000 { silinen.removeAll() }
        oyuncuAdim(dt)
        silahAdim(dt)
        kumSaati = max(0, kumSaati - dt); durusAra -= dt; let e = dt * (durus > 0 ? 0.06 : 1) * (kumSaati > 0 ? 0.35 : 1) * (ayar.kural == .hizli ? 1.15 : 1)
        durus = max(0, durus - dt); dalgaAdim(e); dusmanAdim(e); tuzakAdim(e); alanAdim(dt); isinAdim(e); mermiAdim(dt); dmermiAdim(e); esyaAdim(dt)
        temizle()
        if komboSure > 0 { komboSure -= dt; if komboSure <= 0 { kombo = 0 } }
        if o.can <= 0 { olum() }
        else if bekleyenKart > 0, bitisSayaci < 0 || bitisSayaci > 0.6 { olay(.ses(.kart)); evre = .kart(kartUret()) }
        if devBitti, sakin { devBitti = false; noktaAl() }
    }
    private func dalgaAdim(_ dt: Double) {
        if bitisSayaci >= 0 { bitisSayaci -= dt; if bitisSayaci < 0 { bitisSayaci = -1; bolgeBitti() }; return }
        if ara > 0 { ara -= dt; if ara <= 0 { dalgaBasla() }; return }
        while let i = takvim.firstIndex(where: { $0.t <= dalgaZaman }) { let x = takvim.remove(at: i); x.is_() }
        for d in diziler { d.yas += dt; d.aci += d.don * dt; d.merkez += (d.hedef - d.merkez) * min(1, dt * 1.6) }
        if takvim.isEmpty, dev == nil, dusmanlar.isEmpty, !tuzaklar.contains(where: { $0.tur == .goktasi || $0.tur == .sahte }), dalga > 0 {
            if dalgaDarbe == 0 { say["hasarsiz", default: 0] += 1; let b = Int(Double(4 + kademe * 2) * g.altin); altin += b; olay(.yazi("Tertemiz! +\(b)", o.konum - V(0, 40), Renk(0xFFD65A))) }
            for x in esyalar { x.cekiliyor = true }
            puan += 100 * (1 + kademe); ara = 1.7
        }
    }
    private func olum() {
        if simurg > 0 { simurg -= 1; o.can = o.enCan * 0.5; o.dokunulmaz = 3; olay(.ses(.simurg)); olay(.pano("Küllerinden doğdun", "Simurg Tüyü")); olay(.beyaz(Renk(0xFFB000))); olay(.halka(o.konum, 320, Renk(0xFFB000))); dmermiSil(); for d in dusmanlar { vur(d, 60 * canCarpani, nil) }; return }
        o.can = 0; olay(.patlama(o.konum, 90, ayar.gemi.renk)); olay(.sarsinti(14)); olay(.titre(3)); olay(.ses(.oldu)); evre = .bitti
    }
    func temizle() {
        func t<T: Varlik>(_ l: inout [T]) { if l.contains(where: { $0.olu }) { silinen.append(contentsOf: l.lazy.filter { $0.olu }.map { $0 as Varlik }); l.removeAll { $0.olu } } }
        t(&dusmanlar); t(&mermiler); t(&dmermiler); t(&esyalar); t(&tuzaklar); t(&alanlar); t(&isinlar)
    }
    func dmermiSil(altinla: Bool = false) { for m in dmermiler { m.olu = true; olay(.parca(m.tur.dagilma.0, m.konum, 1, m.tur.dagilma.1)) } }

    // MARK: oyuncu
    /// Parmağın hareketi kadar gemi hedefi kayar
    func surukle(_ d: V) { o.hedef = V(kis(o.hedef.x + d.x, 18, Ekran.en - 18), kis(o.hedef.y + d.y, 70, Ekran.boy - 34)) }
    private func oyuncuAdim(_ dt: Double) {
        o.dokunulmaz = max(0, o.dokunulmaz - dt); o.zirhli = max(0, o.zirhli - dt); o.yavas = max(0, o.yavas - dt); o.hizli = max(0, o.hizli - dt)
        if g.onarim > 0, o.can > 0 { o.can = min(o.enCan, o.can + g.onarim * dt) }
        let once = o.konum
        if o.atilim > 0 { o.atilim -= dt; o.konum += o.atilimYon * (1500 * dt); o.konum = V(kis(o.konum.x, 18, Ekran.en - 18), kis(o.konum.y, 70, Ekran.boy - 34)); o.hedef = o.konum
            for d in dusmanlar where d.degiyor(o.konum, 34) { if (d.testereSogu) <= 0 { d.testereSogu = 0.25; vur(d, 90 * guclu, nil) } }
        } else {
            let h = g.hiz * (o.yavas > 0 ? 0.5 : 1), f = o.hedef - o.konum, ad = f * min(1, dt * 22); o.konum += ad.boy > h * dt ? f.birim * (h * dt) : ad
        }
        if o.itme.boy2 > 1 { o.konum += o.itme * dt; o.hedef += o.itme * dt; o.itme *= max(0, 1 - 4 * dt); surukle(.sifir); o.konum = V(kis(o.konum.x, 18, Ekran.en - 18), kis(o.konum.y, 70, Ekran.boy - 34)) }
        o.yatis += (kis((o.konum.x - once.x) / dt / 500, -1, 1) - o.yatis) * min(1, dt * 12)
    }
    /// Silah hasarını koşunun ilerleyişine bağlayan ortak çarpan (özel güçler için)
    var guclu: Double { g.hasar * (1 + Double(seviye) * 0.09) }
    @discardableResult func yarala(_ h: Double, _ nereden: V) -> Bool {
        guard o.dokunulmaz <= 0, o.atilim <= 0, o.can > 0, case .oynuyor = evre else { return false }
        if o.zirhli > 0 { olay(.ses(.vurusZirh)); return false }
        if g.kacinma > 0, zar.sans(g.kacinma) { olay(.yazi("ıska", o.konum - V(0, 26), Renk(0xB9A6FF))); o.dokunulmaz = 0.3; return false }
        if o.kalkan > 0 { o.kalkan -= 1; o.dokunulmaz = 1; olay(.ses(.kalkanKirildi)); olay(.halka(o.konum, 60, Renk(0x7DE3FF))); olay(.titre(2)); return false }
        let x = h * hasarCarpani * g.zirh; o.can -= x; bolgeHasar += x; dalgaDarbe += 1; o.dokunulmaz = 0.75 * (1 + Double(kartlar[.ceviklik] ?? 0) * 0.15)
        kombo = 0; komboSure = 0; ozel = min(100, ozel + 4)
        durakla(Denge.durusHasar, hep: true); o.itme += (o.konum - nereden).birim * 60
        olay(.ses(.hasar)); olay(.sarsinti(7)); olay(.titre(3)); olay(.parca(.kivilcim, o.konum, 10, Renk(0xFF6A5A))); return true
    }

    // MARK: özel güç
    func gucKullan() {
        guard ozel >= 100, case .oynuyor = evre else { return }
        ozel = 0; say["guc", default: 0] += 1; olay(.ses(.guc)); olay(.titre(3)); olay(.pano(ayar.gemi.gucAd, "")); olay(.sarsinti(6)); o.dokunulmaz = max(o.dokunulmaz, 1)
        let G = guclu, R = ayar.gemi.renk
        switch ayar.gemi {
        case .sahin: for i in 0..<26 { let m = Mermi(.sahin, true, V(zar.ara(10, Ekran.en - 10), Ekran.boy + 20 + Double(i) * 26), V(zar.ara(-30, 30), -620), 26 * G, r: 14); m.delme = 3; m.sure = 4; m.tur = 9; mermiler.append(m) }
        case .engerek: for d in dusmanlar { d.zehir = 7; d.zehirHasar = max(d.zehirHasar, 26 * G); d.yavas = 4 }; olay(.beyaz(R)); dmermiSil()
        case .tosbaga: o.zirhli = 6
        case .ceylan: o.atilim = 0.32; o.atilimYon = (o.hedef - o.konum).boy > 6 ? (o.hedef - o.konum).birim : V(0, -1); o.dokunulmaz = 1.6; o.hizli = 6; ozel = 35; dmermiSil()
        case .firuze: for d in dusmanlar { olay(.simsek([V(d.konum.x + zar.ara(-30, 30), -10), d.konum], R)); vur(d, 120 * G, .simsek); d.donuk = max(d.donuk, d.boss == nil ? 0.8 : 0) }; olay(.beyaz(R))
        case .kor: for i in 0..<3 { let a = Alan(.dostAtes, o.konum, r: 40, sure: 0.9 + Double(i) * 0.12, hasar: 260 * G); a.vur = -Double(i) * 0.12; a.evrim = true; alanlar.append(a) }
        case .hayalet: kumSaati = 5; olay(.yavasla(5))
        case .vaha: o.can = min(o.enCan, o.can + o.enCan * 0.45); for d in dusmanlar { d.itme = (d.konum - o.konum).birim * 260; d.yavas = 3; vur(d, 40 * G, nil) }; olay(.halka(o.konum, 420, R)); dmermiSil(); olay(.ses(.can))
        case .gunes: for d in dusmanlar { vur(d, 170 * G, .gunes); d.yanik = 4; d.yanikHasar = max(d.yanikHasar, 16 * G) }; olay(.beyaz(R)); olay(.halka(o.konum, 600, R)); dmermiSil()
        }
    }

    // MARK: hasar
    /// hep: ara beklemeden. Olağan ölümlerde ara vardır, oyun kesik kesik akmasın
    func durakla(_ t: Double, hep: Bool = false) { guard hep || durusAra <= 0 else { return }; durus = max(durus, t); durusAra = Denge.durusAra }
    /// Düşman kısa süre donup kalır: dalışı ve sıradaki atışı bozulur
    func sersemlet(_ d: DusmanV, _ t: Double) {
        guard d.boss == nil, !d.olu, d.donuk <= 0 else { return }
        d.sersem = t; d.sersemAra = Denge.sersemAra; d.birikim = 0; d.atis = max(d.atis, 0.6); d.itme += d.darbeYon * (70 * 15 / d.r)
        switch d.gidis { case .gerilme, .dalis: d.gidis = .serbest; d.hiz = .sifir; d.sayac = 0; default: break }
        olay(.parca(.parilti, d.konum - V(0, d.r + 6), 3, Renk(0xFFE08A)))
    }
    /// yon: darbenin geldiği doğrultu (verilmezse gemiden düşmana)
    func vur(_ d: DusmanV, _ h0: Double, _ s: Silah?, _ yer: V? = nil, yon: V? = nil, sessiz: Bool = false) {
        guard !d.olu, !d.gizli, h0 > 0 else { return }
        var h = h0; let k = !sessiz && zar.sans(g.kritik); if k { h *= g.kritikHasar }
        if d.boss != nil, d.giris > 0 { h *= 0.15 }
        if d.tur == .yengec, d.evre == 1 { h *= 0.25; if !sessiz { olay(.ses(.vurusZirh)) } }
        if d.donuk > 0 { h *= 1.15 }
        if !sessiz { d.darbeYon = yon ?? (d.konum - o.konum).birim; d.darbe = min(1, max(d.darbe, k ? 0.8 : 0.3 + h / d.enCan * 2)) }
        if d.kalkan > 0 { d.kalkan -= h; if d.kalkan <= 0 { d.kalkan = 0; d.koruyan = nil; sersemlet(d, Denge.sersemKalkan); olay(.halka(d.konum, d.r * 1.8, Renk(0x9FE8FF))); olay(.parca(.cam, d.konum, 6, Renk(0xBFEFFF))) } else if !sessiz { olay(.ses(.vurusZirh)) }; d.parla = 0.06; return }
        d.can -= h; d.parla = 0.08
        if !sessiz { if h >= 1 { olay(.sayi((yer ?? d.konum) + V(zar.ara(-8, 8), -8), Int(h.rounded()), k)) }; if zar.sans(0.4) { olay(.ses(.vurus)) } }
        if k { olay(.ses(.vurusAgir)); olay(.isabet(yer ?? d.konum, d.darbeYon, Renk(0xFFD65A), true)) }
        if d.can <= 0 { oldur(d, s); return }
        if !sessiz, d.boss == nil { d.birikim += h / d.enCan; if d.sersemAra <= 0, d.birikim >= (d.elit != nil ? Denge.sersemEsikElit : Denge.sersemEsik) { sersemlet(d, Denge.sersemSure) } }
    }
    private func oldur(_ d: DusmanV, _ s: Silah?) {
        if d.tur == .mumya, !d.dirildi, d.yanik <= 0 { d.dirildi = true; d.gizli = true; d.sayac = 1.7; d.evre = 9; d.can = d.enCan * 0.55; olay(.parca(.toz, d.konum, 8, Renk(0xD8CBA6))); return }
        d.olu = true; kombo += 1; komboSure = 3.2; enKombo = max(enKombo, kombo)
        if kombo % 25 == 0 { olay(.ses(.kombo)); olay(.yazi("\(kombo) KOMBO!", o.konum - V(0, 60), Renk(0xFFC93C))); altin += Int(Double(kombo / 5) * g.altin) }
        puan += Int(Double(d.deger.puan) * (1 + Double(kademe) * 0.5) * (1 + min(Double(kombo), 100) * 0.01) * (d.elit != nil ? 4 : 1))
        ozel = min(100, ozel + (d.elit != nil ? 4 : 0.45) * g.ozel); if g.vampir > 0, zar.sans(g.vampir) { o.can = min(o.enCan, o.can + 2) }
        if let s { say["s.\(s.rawValue)", default: 0] += 1 }
        if let b = d.boss { devOldu(d, b); return }
        guard let t = d.tur else { return }
        say["oldur", default: 0] += 1; say["d.\(t.rawValue)", default: 0] += 1
        olay(.patlama(d.konum, d.r * (d.elit != nil ? 3.4 : 2.1), t.renk)); olay(.ses(d.r > 19 || d.elit != nil ? .patlamaBuyuk : .patlamaKucuk))
        olay(.savrul(d.konum, d.darbeYon, d.elit != nil ? 9 : d.r > 19 ? 6 : 4, t.renk))
        if d.elit != nil { durakla(Denge.durusOlum * 1.6, hep: true); olay(.sarsinti(6)); olay(.titre(2)) } else if d.deger.r >= 21 { durakla(Denge.durusOlum); olay(.sarsinti(2.5)); olay(.titre(1)) }
        if [.iskelet, .mumya].contains(t) { olay(.parca(.kemikParca, d.konum, 6, Renk(0xEDE6D2))) } else if [.golem, .sfenks, .testi].contains(t) { olay(.parca(.tasParca, d.konum, 8, t.renk)) } else if d.donuk > 0 { olay(.parca(.buzKirik, d.konum, 8, Renk(0xBFE8FF))) }
        dusur(d)
        switch t {
        case .kirpi: for i in 0..<6 { ates(.diken, d.konum, .aci(Double(i) * .pi / 3 + 0.3, 125), 8) }
        case .golem: for i in [-1.0, 1.0] { let y = ekle(.golemcik, d.konum + V(i * 16, 0)); y.gidis = .serbest; y.hiz = V(i * 60, -40) }
        case .sfenks: for x in dusmanlar where x.koruyan === d && x.kalkan > 0 && !x.olu { x.kalkan = 0; x.koruyan = nil; olay(.parca(.cam, x.konum, 6, Renk(0xBFEFFF))); sersemlet(x, Denge.sersemKalkan) }
        case .testi: for i in 0..<4 { let y = ekle(.yarasa, d.konum); y.gidis = .serbest; y.faz = Double(i) * 1.6 }
        default: break
        }
        if d.elit == .patlayan { for i in 0..<12 { ates(.kor, d.konum, .aci(Double(i) * .pi / 6, 140), 9) }; olay(.sarsinti(5)) }
        // Evrim ve gemi etkileri
        if d.donuk > 0, seviyesi(.ayaz) >= 10 { for x in yakin(d.konum, 78 * g.alan) where x !== d { x.donuk = max(x.donuk, x.boss == nil ? 1.2 : 0); vur(x, 26 * guclu, .ayaz) }; olay(.halka(d.konum, 78, Renk(0x9FD8FF))); olay(.ses(.buz)) }
        if d.zehir > 0, seviyesi(.zehir) >= 10 || ayar.gemi == .engerek { alan(.dostZehir, d.konum, r: 34 * g.alan, sure: 2.4 * g.sure, hasar: max(d.zehirHasar, 6 * guclu)) }
        if d.yanik > 0, ayar.gemi == .kor { for x in yakin(d.konum, 46) where x !== d { x.yanik = 2; x.yanikHasar = max(x.yanikHasar, d.yanikHasar) } }
    }
    private func dusur(_ d: DusmanV) {
        let n = d.deger.xp * (d.elit != nil ? 7 : 1)
        if n >= 10 { esya(.cevher3, d.konum, Double(n)) } else if n >= 3 { esya(.cevher2, d.konum, Double(n)) } else { esya(.cevher1, d.konum, Double(n)) }
        let S = g.sans * (d.tur == .yarasa || d.tur == .golemcik ? 0.4 : 1)
        if zar.sans(0.17 * S) { esya(.hurma, d.konum) }
        if zar.sans(0.13 * S) { esya(.altin, d.konum, Double(1 + kademe / 3)) }
        if zar.sans(0.012 * S * (o.can < o.enCan * 0.35 ? 2.4 : 1)) { esya(.matara, d.konum) }
        if zar.sans(0.005 * S) { esya(zar.sec([.miknatis, .bomba, .kalkan]), d.konum) }
        if d.elit != nil { for _ in 0..<4 { esya(.altin, d.konum, Double(2 + kademe / 2)) }; esya(zar.sec([.matara, .miknatis, .bomba, .kalkan, .hurma]), d.konum) }
    }
    private func devOldu(_ d: DusmanV, _ b: Boss) {
        say["boss", default: 0] += 1; say["b.\(b.rawValue)", default: 0] += 1; dev = nil; bossTakvim = []; takvim = []
        for x in dusmanlar where x !== d { x.can = 0; x.olu = true; olay(.patlama(x.konum, 40, x.tur?.renk ?? .beyaz)) }
        for x in isinlar where x.tur == .boss || x.tur == .cit || x.tur == .goz { x.olu = true }; for x in tuzaklar { x.olu = true }; dmermiSil()
        for i in 0..<9 { olay(.patlama(d.konum + V(zar.ara(-90, 90), zar.ara(-60, 60)), 60 + Double(i) * 8, b.renk)) }
        olay(.ses(.bossPatlama)); olay(.sarsinti(18)); olay(.titre(3)); olay(.yavasla(1.1)); olay(.beyaz(b.renk)); olay(.pano("\(b.ad) devrildi!", ""))
        for _ in 0..<14 { esya(.altin, d.konum + V(zar.ara(-70, 70), zar.ara(-40, 40)), Double(3 + kademe)) }
        for _ in 0..<6 { esya(.cevher2, d.konum + V(zar.ara(-70, 70), zar.ara(-40, 40)), 4) }
        for _ in 0..<3 { esya(.hurma, d.konum + V(zar.ara(-70, 70), 0)) }
        esya(.sandik, d.konum); bitisSayaci = 4.2; devBitti = true
    }
    func yakin(_ p: V, _ r: Double) -> [DusmanV] { dusmanlar.filter { !$0.olu && !$0.gizli && $0.aralik(p) < r } }
    func enYakin(_ p: V, _ r: Double = 9999, disi: [DusmanV] = []) -> DusmanV? {
        var e: DusmanV?, u = r
        for d in dusmanlar where !d.olu && !d.gizli && d.konum.y > -10 { let a = d.aralik(p); if a < u, !disi.contains(where: { $0 === d }) { u = a; e = d } }
        return e
    }
    @discardableResult func ates(_ t: DusmanMermi, _ k: V, _ h: V, _ hasar: Double) -> DMermi? {
        guard dmermiler.count < 150, k.y > -60 else { return nil }
        let m = DMermi(t, k, h * mermiHizi, hasar); dmermiler.append(m); return m
    }
    @discardableResult func alan(_ t: Alan.Tur, _ k: V, r: Double, sure: Double, hasar: Double) -> Alan { let a = Alan(t, k, r: r, sure: sure, hasar: hasar); if alanlar.count < 40 { alanlar.append(a) }; return a }
    func esya(_ t: Esya, _ k: V, _ d: Double = 1) {
        if esyalar.count > 90, let x = esyalar.first(where: { $0.tur == t && !$0.olu }) { x.deger += d; return }
        let e = EsyaV(t, V(kis(k.x, 14, Ekran.en - 14), max(k.y, 10)), d); e.hiz = V(zar.ara(-50, 50), zar.ara(-90, -20)); esyalar.append(e)
    }

    // MARK: eşya
    private func esyaAdim(_ dt: Double) {
        let r2 = g.cekim * g.cekim
        for e in esyalar {
            e.yas += dt
            if e.yas > 0.25, e.cekiliyor || bitisSayaci >= 0 && bitisSayaci < 3.2 || e.konum.uzak2(o.konum) < r2 { e.cekiliyor = true; let f = o.konum - e.konum; e.hiz += (f.birim * min(300 + e.yas * 60 + 500, 900) - e.hiz) * min(1, dt * 9) }
            else { e.hiz += V(-e.hiz.x * 1.5 * dt, (78 - e.hiz.y) * 1.8 * dt) }
            e.konum += e.hiz * dt; if e.konum.x < 10 || e.konum.x > Ekran.en - 10 { e.hiz.x *= -1; e.konum.x = kis(e.konum.x, 10, Ekran.en - 10) }
            if e.konum.uzak2(o.konum) < (e.r + 16) * (e.r + 16) { al(e) } else if e.konum.y > Ekran.boy + 20 { if e.tur == .sandik { e.cekiliyor = true } else { e.olu = true } }
        }
    }
    private func al(_ e: EsyaV) {
        e.olu = true
        switch e.tur {
        case .cevher1, .cevher2, .cevher3: xpVer(e.deger); olay(.ses(.cevher)); olay(.parca(.parilti, e.konum, 1, Renk(0x7DE3FF)))
        case .altin: altin += max(1, Int((e.deger * g.altin).rounded())); olay(.ses(.altin)); olay(.parca(.parilti, e.konum, 1, Renk(0xFFC93C)))
        case .hurma: say["hurma", default: 0] += 1; ozel = min(100, ozel + 4 * g.ozel); puan += 20; olay(.ses(.hurma))
        case .matara: o.can = min(o.enCan, o.can + o.enCan * 0.22); olay(.ses(.can)); olay(.yazi("+Can", o.konum - V(0, 30), Renk(0x7BE38B))); olay(.parca(.parilti, o.konum, 8, Renk(0x7BE38B)))
        case .miknatis: for x in esyalar { x.cekiliyor = true }; olay(.ses(.guclen))
        case .bomba: dmermiSil(); for d in dusmanlar { vur(d, 70 * guclu, nil) }; olay(.beyaz(Renk(0xFFB36B))); olay(.sarsinti(10)); olay(.ses(.bomba)); olay(.titre(3)); olay(.halka(o.konum, 420, Renk(0xFFB36B)))
        case .kalkan: o.kalkan = min(o.kalkan + 1, 3); olay(.ses(.guclen))
        case .sandik: bekleyenKart += 1; say["sandik", default: 0] += 1; altin += Int(Double(25 + kademe * 10) * g.altin); olay(.ses(.sandik)); olay(.parca(.parilti, o.konum, 16, Renk(0xFFC93C)))
        }
    }

    // MARK: düşman mermileri, alanlar, ışınlar
    private func dmermiAdim(_ dt: Double) {
        let zirh = o.zirhli > 0 || o.atilim > 0; siyirmaAra -= dt
        for m in dmermiler where !m.olu {
            m.yas += dt; if m.donus > 0, m.yas < 3 { let a = aciFarki(m.hiz.yon, (o.konum - m.konum).yon); m.hiz = m.hiz.don(kis(a, -m.donus * dt, m.donus * dt)) }
            m.hiz += m.ivme * dt; m.konum += m.hiz * (dt * m.tur.akis(m.yas)); m.aci = m.hiz.yon - .pi / 2
            if m.sekme > 0, m.konum.x < 6 || m.konum.x > Ekran.en - 6 { m.sekme -= 1; m.hiz.x *= -1; m.konum.x = kis(m.konum.x, 6, Ekran.en - 6) }
            if m.konum.x < -40 || m.konum.x > Ekran.en + 40 || m.konum.y > Ekran.boy + 30 || m.konum.y < -120 || m.yas > 14 { m.olu = true; continue }
            if m.konum.uzak2(o.konum) < (m.r + (zirh ? 34 : 8.5)) * (m.r + (zirh ? 34 : 8.5)) {
                m.olu = true; if zirh { olay(.parca(.kivilcim, m.konum, 2, Renk(0xFFE3A8))); continue }
                olay(.parca(m.tur.dagilma.0, m.konum, 5, m.tur.dagilma.1))
                if yarala(m.hasar, m.konum) { if m.tur == .buz { o.yavas = 1.3; olay(.ses(.buz)) } }
            } else if !m.siyirdi, !zirh { siyir(m) }
        }
    }
    /// Mermi gemiyi geçmeye başladığı anda hâlâ çok yakınsa kıl payı kaçılmıştır
    private func siyir(_ m: DMermi) {
        let f = o.konum - m.konum; guard f.boy2 < Denge.siyirmaUzaklik * Denge.siyirmaUzaklik, f.x * m.hiz.x + f.y * m.hiz.y <= 0 else { return }
        m.siyirdi = true; guard o.dokunulmaz <= 0, o.can > 0, siyirmaAra <= 0 else { return }
        siyirmaAra = Denge.siyirmaAra; siyirma += 1; ozel = min(100, ozel + Denge.siyirmaGuc * g.ozel); olay(.siyirma(m.konum, o.konum)); olay(.titre(1))
    }
    private func alanAdim(_ dt: Double) {
        for a in alanlar {
            a.yas += dt; a.sure -= dt; if a.sure <= 0 { a.olu = true; continue }
            switch a.tur {
            case .zehir, .ates: if a.yas > 0.35, a.konum.uzak(o.konum) < a.r * 0.85 { yarala(a.hasar, a.konum) }
            case .dostZehir, .dostAtes, .hortum:
                if a.tur == .dostAtes, a.evrim { a.konum = o.konum; a.vur += dt; guard a.vur > 0 else { continue }; a.r = 40 + a.vur * 420
                    for d in dusmanlar where d.testereSogu <= 0 && abs(d.aralik(a.konum) - a.r) < 34 { d.testereSogu = 0.1; vur(d, a.hasar * 0.33, .alev); d.yanik = 3; d.yanikHasar = max(d.yanikHasar, 14 * guclu) }
                    for m in dmermiler where abs(m.konum.uzak(a.konum) - a.r) < 24 { m.olu = true }; continue }
                if a.tur == .hortum { a.konum += a.hiz * dt; a.konum.x += sin(a.yas * 3) * 40 * dt; if a.konum.y < 60 { a.hiz.y = 0 }
                    for d in dusmanlar where d.boss == nil && !d.olu { let u = d.konum.uzak(a.konum); if u < a.r * 2.4, u > 6 { d.itme += (a.konum - d.konum).birim * (420 * dt) } }
                    if a.evrim { for m in dmermiler where m.konum.uzak2(a.konum) < a.r * a.r { m.olu = true } } }
                a.vur -= dt; if a.vur <= 0 { a.vur = 0.25; for d in yakin(a.konum, a.r) { vur(d, a.hasar * 0.25, a.tur == .hortum ? .hortum : a.tur == .dostZehir ? .zehir : .alev, sessiz: a.tur != .hortum); if a.tur == .dostAtes { d.yanik = 1.5; d.yanikHasar = max(d.yanikHasar, a.hasar * 0.4) } } }
            case .cekim: for d in dusmanlar where d.boss == nil { let u = d.konum.uzak(a.konum); if u < a.r { d.itme += (a.konum - d.konum).birim * (500 * dt) } }
            case .sok: break
            }
        }
    }
    private func isinAdim(_ dt: Double) {
        for i in isinlar where i.tur != .oyuncu && i.tur != .oyuncuEvrim {
            if i.sahipVar, i.sahip == nil || i.sahip!.olu || i.sahip!.donuk > 0 { i.olu = true; continue }
            if let s = i.sahip { let y = s.konum + i.kay; i.b += y - i.konum; i.konum = y }
            if i.tur == .ruh { guard let e = i.ikinci, !e.olu else { i.olu = true; continue }; i.b = e.konum }
            if i.donme != 0, i.acik { let y = (i.b - i.konum).don(i.donme * dt); i.b = i.konum + y } else if i.tur == .goz, i.uyari > 0.35 { i.b = i.konum + (o.konum - i.konum).birim * i.uzun }
            if i.uyari > 0 { i.uyari -= dt; if i.uyari <= 0 { olay(.ses(.lazer)); if i.tur == .boss { olay(.sarsinti(5)) } }; continue }
            i.sure -= dt; if i.sure <= 0 { i.olu = true; continue }
            if parcaUzak(o.konum, i.konum, i.b) < i.en / 2 + 7 { yarala(i.hasar, i.konum) }
        }
    }
}
