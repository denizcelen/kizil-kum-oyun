import Foundation

class Varlik {
    var konum: V, hiz = V.sifir, r = 10.0, aci = 0.0, yas = 0.0, olu = false
    /// Sahnedeki düğüm (yalnız App kullanır)
    var gorsel: AnyObject?
    init(_ k: V) { konum = k }
}

final class Mermi: Varlik {
    let silah: Silah, evrim: Bool
    var hasar: Double, delme = 0, sure = 9.0, alan = 0.0, tur = 0
    var hedef: DusmanV?, yer = V.sifir, donus = 0.0, don = false, vurulan: [ObjectIdentifier: Double] = [:]
    var olcek = 1.0
    init(_ s: Silah, _ e: Bool, _ k: V, _ v: V, _ h: Double, r: Double) { silah = s; evrim = e; hasar = h; super.init(k); hiz = v; self.r = r; aci = v.yon + .pi / 2 }
}

final class DMermi: Varlik {
    let tur: DusmanMermi; var hasar: Double, ivme = V.sifir, donus = 0.0, sekme = 0, siyirdi = false
    init(_ t: DusmanMermi, _ k: V, _ v: V, _ h: Double) { tur = t; hasar = h; super.init(k); hiz = v; r = 5; aci = v.yon - .pi / 2 }
}

final class DusmanV: Varlik {
    enum Gidis { case dizi(Dizi, V), yol(Yolak, Double), serbest, gerilme, dalis(V), ucus }
    enum Ek: CaseIterable { case kalkanli, cabuk, patlayan, sifaci }
    let tur: Dusman?, boss: Boss?
    var can: Double, enCan: Double, deger: DusmanDeger
    var gidis = Gidis.serbest, giris = 0.0
    var atis = 0.0, sayac = 0.0, evre = 0, hedef = V.sifir, faz = 0.0
    var elit: Ek?, sag = 1.0, kalkan = 0.0, dirildi = false
    // durumlar
    var yavas = 0.0, yavasOran = 0.6, donuk = 0.0, soguk = 0.0, yanik = 0.0, yanikHasar = 0.0, zehir = 0.0, zehirHasar = 0.0
    var parla = 0.0, itme = V.sifir, testereSogu = 0.0, isinBirik = 0.0
    /// Son darbenin şiddeti (0…1) ve yönü: yalnız görüntüde esneme ve ölünce savrulma
    var darbe = 0.0, darbeYon = V(0, -1)
    /// Kısa sürede yenen hasarın cana oranı; eşiği aşınca düşman sersemler. sersemAra: yeniden sersemleyebilmesine kalan
    var birikim = 0.0, sersem = 0.0, sersemAra = 0.0
    /// Dalıştan önceki gerilmeden (deve kuşunda koşudan önceki beklemeden) kalan
    var hazir = 0.0
    /// Kalkanı veren sfenks: o ölünce kalkan da kırılır
    weak var koruyan: DusmanV?
    /// kuma dalmış / görünmez: vurulmaz, çarpmaz
    var gizli = false
    var opaklik: Double { gizli ? 0.22 : 1 }
    var olcek: Double { elit != nil ? 1.45 : 1 }
    init(_ t: Dusman, _ k: V, can c: Double) { tur = t; boss = nil; deger = Denge.dusman(t); can = c; enCan = c; super.init(k); r = deger.r * 1.15 }
    init(boss b: Boss, _ k: V, can c: Double) { tur = nil; boss = b; deger = DusmanDeger(can: c, hiz: 60, r: 80, xp: 0, puan: 1500, atis: 0, temas: 26); can = c; enCan = c; super.init(k); r = 80 }
    /// Çarpma daireleri (dünya)
    lazy var daireler: [(V, Double)] = boss.flatMap { BossResim.nokta($0).carp } ?? [(V.sifir, r)]
    func degiyor(_ p: V, _ pr: Double) -> Bool {
        if boss == nil { return konum.uzak2(p) < (r + pr) * (r + pr) }
        return daireler.contains { let m = konum + $0.0; return m.uzak2(p) < ($0.1 + pr) * ($0.1 + pr) }
    }
    /// Geri tepme: iri düşman az, küçük düşman çok itilir; üst sınır ekrandan fırlatmasın diye
    func it(_ v: V) { itme += v * (15 / r); let b = itme.boy; if b > 220 { itme *= 220 / b } }
    /// p'ye en yakın yüzey noktası uzaklığı
    func aralik(_ p: V) -> Double { boss == nil ? konum.uzak(p) - r : daireler.map { (konum + $0.0).uzak(p) - $0.1 }.min()! }
}

/// Birlikte duran, salınan düzen (sıra, halka, V…)
final class Dizi { var merkez: V, hedef: V, salin = 30.0, hiz = 0.8, don = 0.0, aci = 0.0, yas = 0.0, in_ = 0.0, nefes = 0.0
    init(_ m: V, _ h: V) { merkez = m; hedef = h }
    func yer(_ o: V) -> V { let q = o.don(aci) * (1 + nefes * sin(yas * 1.7)); return merkez + q + V(sin(yas * hiz) * salin, 0) } }

/// Düşmanların peş peşe izlediği eğri
struct Yolak { var n: [V]
    func yer(_ t: Double) -> V { // Catmull-Rom, t: 0...1
        let k = Double(n.count - 1), x = kis(t, 0, 0.99999) * k, i = Int(x), f = x - Double(i)
        func p(_ j: Int) -> V { n[min(max(j, 0), n.count - 1)] }
        let a = p(i - 1), b = p(i), c = p(i + 1), d = p(i + 2)
        func h(_ a: Double, _ b: Double, _ c: Double, _ d: Double) -> Double { 0.5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f * f * f) }
        return V(h(a.x, b.x, c.x, d.x), h(a.y, b.y, c.y, d.y))
    }
    var boy: Double { (0..<40).reduce(0) { $0 + yer(Double($1) / 40).uzak(yer(Double($1 + 1) / 40)) } }
}

final class EsyaV: Varlik { let tur: Esya; var deger: Double, cekiliyor = false
    init(_ t: Esya, _ k: V, _ d: Double = 1) { tur = t; deger = d; super.init(k); r = t == .sandik ? 24 : 11 } }

final class TuzakV: Varlik { let tur: Tuzak; var evre = 0, sayac = 0.0, can = 60.0, es = V.sifir, vurdu = false, donus = 0.0
    init(_ t: Tuzak, _ k: V) { tur = t; super.init(k) } }

/// Yerde kalan alan: zehir bulutu, ateş izi, girdap…
final class Alan: Varlik { enum Tur { case zehir, ates, dostZehir, dostAtes, hortum, cekim, sok }; let tur: Tur; var sure: Double, hasar: Double, evrim = false, vur = 0.0
    init(_ t: Tur, _ k: V, r: Double, sure: Double, hasar: Double) { tur = t; self.sure = sure; self.hasar = hasar; super.init(k); self.r = r } }

/// Işın: a → b. uyari > 0 iken yalnız ince çizgi, zararsız.
final class Isin: Varlik { enum Tur { case oyuncu, oyuncuEvrim, boss, goz, cit, ruh }; let tur: Tur; var b: V, en: Double, uyari: Double, sure: Double, hasar: Double; weak var sahip: DusmanV?; var sahipVar = false, kay = V.sifir, donme = 0.0, uzun = 900.0; weak var ikinci: DusmanV?
    init(_ t: Tur, _ a: V, _ b: V, en: Double, uyari: Double, sure: Double, hasar: Double) { tur = t; self.b = b; self.en = en; self.uyari = uyari; self.sure = sure; self.hasar = hasar; super.init(a) }
    var acik: Bool { uyari <= 0 } }

/// Sahnenin göstereceği anlık olaylar
enum Olay {
    case ses(SesTuru), atis(Silah, Bool)
    case patlama(V, Double, Renk), parca(Efekt, V, Int, Renk), halka(V, Double, Renk)
    case sayi(V, Int, Bool), yazi(String, V, Renk)
    case simsek([V], Renk), siyirma(V, V), isabet(V, V, Renk, Bool), savrul(V, V, Int, Renk), sarsinti(Double), titre(Int), pano(String, String), bolge(Bolge), beyaz(Renk), yavasla(Double)
}
