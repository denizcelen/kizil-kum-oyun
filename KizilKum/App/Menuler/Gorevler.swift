import SwiftUI

struct GorevSayfa: View {
    @Environment(Depo.self) private var depo
    /// Bitmeye en yakın olan üstte, alınmışlar altta
    private var sirali: [Basarim] {
        let p = depo.p, alinan = Set(p.basarim)
        var puan: [String: Double] = [:]
        for b in Profil.basarimlar { puan[b.id] = alinan.contains(b.id) ? -1 : Double(p.ilerleme(b)) / Double(max(b.hedef, 1)) }
        let l: [(sira: Int, b: Basarim)] = Profil.basarimlar.enumerated().map { (sira: $0.offset, b: $0.element) }
        let s = l.sorted { x, y in
            let m: Double = puan[x.b.id] ?? 0, n: Double = puan[y.b.id] ?? 0
            return m == n ? x.sira < y.sira : m > n
        }
        return s.map(\.b)
    }
    private var siradakiOdul: String {
        if depo.p.katmanAcik == 0 { return "Cehennem'de tam sefer bitir, katmanlar açılsın" }
        var n = depo.p.bitenKatman + 1
        while n <= Denge.katmanSayisi { if let o = Profil.katmanOdulu(n) { return "Katman \(n): \(o)" }; n += 1 }
        return "Bütün katmanlar bitti"
    }
    var body: some View {
        MSayfa(baslik: "Görevler") {
            ScrollView {
                LazyVStack(spacing: 8) {
                    bolum("Şimdiki görevler", "Bitince yenisi gelir")
                    ForEach(depo.p.gorevler) { g in
                        HedefSatiri(ad: g.ad, alt: nil, simge: "scroll.fill", ilerleme: g.ilerleme, hedef: g.hedef, odul: g.odul, bitti: g.tamam)
                    }
                    if depo.p.katmanAcik > 0 || depo.p.bitenBolge >= Bolge.allCases.count {
                        let p = depo.p, k = p.bitenKatman
                        bolum("Cehennem", "Dokuz bölge, tek sefer").padding(.top, 6)
                        HedefSatiri(ad: "Katmanlar", alt: siradakiOdul, simge: "square.stack.3d.up.fill", ilerleme: k, hedef: Denge.katmanSayisi, odul: 0, bitti: k >= Denge.katmanSayisi)
                        HedefSatiri(ad: "Gemi mühürleri", alt: "Her gemiyle Cehennem seferini bitir", simge: "airplane", ilerleme: p.gemiMuhru.count, hedef: Gemi.allCases.count, odul: 0, bitti: p.gemiMuhru.count == Gemi.allCases.count)
                        HedefSatiri(ad: "Silah mühürleri", alt: "Başladığın silahı evrimleştir ve Cehennem seferini bitir", simge: "bolt.fill", ilerleme: p.silahMuhru.count, hedef: Silah.allCases.count, odul: 0, bitti: p.silahMuhru.count == Silah.allCases.count)
                    }
                    bolum("Başarımlar", "\(depo.p.basarim.count)/\(Profil.basarimlar.count)").padding(.top, 6)
                    ForEach(sirali) { b in
                        HedefSatiri(ad: b.ad, alt: b.aciklama, simge: "medal.fill", ilerleme: depo.p.ilerleme(b), hedef: b.hedef, odul: b.odul, bitti: depo.p.basarim.contains(b.id))
                    }
                }.padding(.bottom, 14)
            }.scrollIndicators(.hidden)
        }
    }
    private func bolum(_ a: String, _ b: String) -> some View {
        HStack { Text(a).metin(18, MR.altin); Spacer(); Text(b).metin(13, MR.soluk, .bold) }.accessibilityElement(children: .combine).accessibilityAddTraits(.isHeader)
    }
}

private struct HedefSatiri: View {
    let ad: String, alt: String?, simge: String
    let ilerleme: Int, hedef: Int, odul: Int, bitti: Bool
    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: bitti ? "checkmark" : simge).metin(18, bitti ? MR.murekkep : MR.altin).frame(width: 42, height: 42).background(MLevha(renk: bitti ? MR.altin : MR.tas, kose: 10, derin: 2))
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(ad).metin(15, satir: 2).frame(maxWidth: .infinity, alignment: .leading)
                    if bitti { Text(odul == 0 ? "Bitti" : "Alındı").metin(13, MR.altin, .heavy) } else if odul > 0 { MAltin(sayi: odul, boy: 14).layoutPriority(1) }
                }
                if let alt { Text(alt).metin(13, MR.soluk, .semibold, satir: 2) }
                if !bitti {
                    HStack(spacing: 8) {
                        MCubuk(oran: Double(ilerleme) / Double(max(hedef, 1)))
                        Text("\(mSayi(min(ilerleme, hedef)))/\(mSayi(hedef))").metin(12, MR.krem, .heavy).monospacedDigit().layoutPriority(1)
                    }
                }
            }
        }.pano(bitti ? MR.altin : MR.bronz, ic: 11).opacity(bitti ? 0.8 : 1).accessibilityElement(children: .combine)
    }
}
