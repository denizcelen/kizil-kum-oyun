import SwiftUI

struct AtolyeSayfa: View {
    var body: some View {
        MSayfa(baslik: "Atölye") {
            ScrollView {
                VStack(spacing: 10) {
                    Text("Buradaki güçlendirmeler kalıcıdır, her koşuda işler.").metin(13, MR.soluk, .bold, satir: 2)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                        ForEach(Gelistirme.allCases, id: \.self) { GelistirmeKarti(g: $0) }
                    }
                }.padding(.bottom, 14)
            }.scrollIndicators(.hidden)
        }
    }
}

private struct GelistirmeKarti: View {
    let g: Gelistirme
    @Environment(Depo.self) private var depo
    @State private var parla = false
    var body: some View {
        let s = depo.p.seviye(g), tam = s >= g.enCok
        VStack(spacing: 7) {
            HStack(spacing: 8) {
                MMadalyon(resim: GelistirmeResim.ikon(g), renk: tam ? MR.altin : MR.turkuaz, boy: 46).scaleEffect(parla ? 1.18 : 1)
                VStack(alignment: .leading, spacing: 1) {
                    Text(g.ad).metin(15)
                    Text("\(s)/\(g.enCok)").metin(12, MR.altin, .heavy).monospacedDigit()
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            Text(g.aciklama).metin(12, MR.soluk, .semibold, satir: 2).multilineTextAlignment(.center).frame(height: 31)
            MNoktalar(dolu: s, toplam: g.enCok, boy: 7)
            if tam { MYaziDugme(yazi: "En üst seviye", boy: 42, punto: 14) {}.disabled(true) }
            else { MFiyatDugme(on: "", fiyat: g.fiyat(s), boy: 42) { $0.gelistir(g) }.accessibilityLabel("\(g.ad) geliştir, \(g.fiyat(s)) altın") }
        }
        .pano(tam ? MR.altin : MR.bronz, ic: 10)
        .onChange(of: s) { _, _ in
            withAnimation(.spring(response: 0.18, dampingFraction: 0.5)) { parla = true }
            Task { await mBekle(0.16); withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) { parla = false } }
        }
    }
}
