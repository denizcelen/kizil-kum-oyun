#if os(Linux) || targetEnvironment(simulator)
import Foundation
// Bot: tehlikeden kaçar (beceriyle), düşmanın altına girer, eşya toplar, kart seçer.
final class Bot {
    let o: Oyun, beceri: Double; var zar: Zar, hedef = V(187, 540), t = 0.0
    init(_ o: Oyun, _ b: Double, _ s: UInt64) { self.o = o; beceri = b; zar = Zar(s) }
    func tehlike(_ p: V) -> Double {
        var c = 0.0; let ufuk = 0.25 + beceri * 0.45
        for m in o.dmermiler { let r = m.konum - p, vv = m.hiz.boy2, tt = kis(-(r.x * m.hiz.x + r.y * m.hiz.y) / max(vv, 1), 0, ufuk), u = (r + m.hiz * tt).boy; if u < 26 { c += (26 - u) * 1.2 } }
        for d in o.dusmanlar where !d.gizli { let u = d.aralik(p + d.hiz * -0.15); if u < 46 { c += (46 - u) * 1.4 } }
        for t in o.tuzaklar { let u = (t.konum + t.hiz * 0.25).uzak(p)
            switch t.tur { case .cit: if abs(t.konum.y - p.y) < 70 { c += max(0, abs(p.x - t.konum.x) - t.es.x + 22) * 1.5 }; case .gayzer: if abs(p.x - t.konum.x) < 34, p.y < t.konum.y + 24 { c += 40 }; default: if u < t.r + 34 { c += (t.r + 34 - u) * 1.3 } } }
        for i in o.isinlar where i.tur != .oyuncu && i.tur != .oyuncuEvrim { let u = parcaUzak(p, i.konum, i.b); if u < 36 { c += (36 - u) * 2 } }
        for a in o.alanlar where a.tur == .zehir || a.tur == .ates { let u = a.konum.uzak(p); if u < a.r + 14 { c += 25 } }
        return c }
    func adim() {
        if case .kart(let l) = o.evre { o.kartSec(l.indices.max { o.deger(l[$0]) + zar.bir() < o.deger(l[$1]) + zar.bir() }!); return }
        t -= 1 / 60; if t <= 0 { t = 0.05 + (1 - beceri) * 0.22 // tepki süresi
            var en = o.o.konum, c = 1e9
            for k in 0..<22 { let p = k == 0 ? o.o.konum : V(kis(o.o.konum.x + zar.ara(-110, 110), 20, 355), kis(o.o.konum.y + zar.ara(-90, 90), 260, 632)); var s = tehlike(p) * (0.4 + beceri)
                if let d = o.enYakin(V(p.x, 200)) { s += abs(d.konum.x - p.x) * 0.10 }; if let e = o.esyalar.min(by: { $0.konum.uzak(p) < $1.konum.uzak(p) }) { s += min(e.konum.uzak(p), 200) * 0.06 }
                s += abs(p.y - 520) * 0.03 + zar.ara(0, 6 * (1 - beceri)); if s < c { c = s; en = p } }
            hedef = en }
        let f = hedef - o.o.hedef, hiz = 14.0; o.surukle(f.boy > hiz ? f.birim * hiz : f)
        if o.ozel >= 100, o.dusmanlar.count > 6 || o.dev != nil || o.o.can < o.o.enCan * 0.4 { o.gucKullan() }
    }
}
#endif
