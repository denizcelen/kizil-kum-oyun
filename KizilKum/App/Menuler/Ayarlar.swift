import SwiftUI

struct AyarSayfa: View {
    @Environment(Depo.self) private var depo
    @Environment(MenuDurum.self) private var durum
    var body: some View {
        @Bindable var depo = depo
        MSayfa(baslik: "Ayarlar", altinli: false) {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(spacing: 4) {
                        MSurgu(ad: "Ses", simge: "speaker.wave.2.fill", deger: $depo.p.ayar.ses)
                        MSurgu(ad: "Müzik", simge: "music.note", deger: $depo.p.ayar.muzik)
                        MSurgu(ad: "Parmak hassasiyeti", simge: "hand.draw.fill", deger: $depo.p.ayar.hassasiyet, aralik: 0.7...2)
                    }.pano()
                    VStack(spacing: 2) {
                        MAnahtar(ad: "Titreşim", acik: $depo.p.ayar.titresim)
                        MAnahtar(ad: "Ekran sarsıntısı", acik: $depo.p.ayar.sarsinti)
                        MAnahtar(ad: "Hasar sayıları", acik: $depo.p.ayar.sayilar)
                        MAnahtar(ad: "Sol el düzeni", acik: $depo.p.ayar.solEl)
                    }.pano()
                    MYaziDugme(yazi: "Kaydı sıfırla", simge: "trash.fill", renk: MR.koyuKizil, punto: 16, eylem: sifirlaSor)
                    Text("Kaydın yalnız bu telefonda durur.").metin(13, MR.soluk, .semibold)
                }.padding(.bottom, 14)
            }.scrollIndicators(.hidden)
        }
    }
    private func sifirlaSor() {
        durum.onay = MOnay(baslik: "Kaydı sıfırla", metin: "Altının, gemilerin, yıldızların ve başarımların silinir.", evet: "Devam et") {
            Task { await mBekle(0.25); durum.onay = MOnay(baslik: "Emin misin?", metin: "Bunun geri dönüşü yok. Her şey baştan başlar.", evet: "Evet, hepsini sil", yap: sifirla) }
        }
    }
    private func sifirla() {
        var y = Profil(); y.ayar = depo.p.ayar; y.gorevDoldur()
        depo.p = y; depo.yarim = nil; depo.sonBolge = .kumul
        // Depo yarım seferin dosyasını dışarı açmıyor; kalırsa açılışta geri gelir.
        try? FileManager.default.removeItem(at: URL.documentsDirectory.appending(path: "yarim.json"))
        depo.kaydet(); Titresim.orta(); depo.sayfa = .ana
    }
}

struct MSurgu: View {
    let ad: String, simge: String
    @Binding var deger: Double
    var aralik: ClosedRange<Double> = 0...1
    private var oran: Double { (deger - aralik.lowerBound) / (aralik.upperBound - aralik.lowerBound) }
    private var yuzde: Int { Int((aralik.lowerBound == 0 ? oran : deger) * 100 + 0.5) }
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 7) {
                Image(systemName: simge).metin(14, MR.altin).frame(width: 22)
                Text(ad).metin(16)
                Spacer()
                Text("%\(yuzde)").metin(14, MR.altin, .heavy).monospacedDigit()
            }
            GeometryReader { o in
                let en = max(o.size.width - 30, 1), x = en * CGFloat(min(max(oran, 0), 1))
                ZStack(alignment: .leading) {
                    MCubuk(oran: 0, boy: 12)
                    Capsule().fill(MR.turkuaz.su).frame(width: x + 15, height: 12)
                    Circle().fill(LinearGradient(colors: [MR.altin.acik(0.4).su, MR.altin.koyu(0.2).su], startPoint: .top, endPoint: .bottom))
                        .overlay(Circle().strokeBorder(MR.murekkep.su, lineWidth: 2)).frame(width: 30, height: 30).shadow(radius: 2, y: 2).offset(x: x)
                }
                .frame(height: 44).contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { v in ayarla(Double((v.location.x - 15) / en)) }
                    .onEnded { _ in Ses.ortak.cal(.dugme); Titresim.hafif() })
            }.frame(height: 44)
        }
        .accessibilityElement(children: .ignore).accessibilityLabel(ad).accessibilityValue("Yüzde \(yuzde)")
        .accessibilityAdjustableAction { y in ayarla(oran + (y == .increment ? 0.1 : -0.1)) }
    }
    private func ayarla(_ o: Double) {
        let y = aralik.lowerBound + min(max(o, 0), 1) * (aralik.upperBound - aralik.lowerBound)
        deger = (y * 100).rounded() / 100
    }
}

struct MAnahtar: View {
    let ad: String
    @Binding var acik: Bool
    var body: some View {
        Button { acik.toggle(); Ses.ortak.cal(.dugme) } label: {
            HStack {
                Text(ad).metin(16)
                Spacer()
                ZStack(alignment: acik ? .trailing : .leading) {
                    Capsule().fill(acik ? MR.turkuaz.su : Color.black.opacity(0.5)).overlay(Capsule().strokeBorder(MR.bronz.su, lineWidth: 1.5))
                    Circle().fill(acik ? MR.krem.su : MR.soluk.su).padding(4)
                }.frame(width: 56, height: 30).animation(.spring(response: 0.22, dampingFraction: 0.7), value: acik)
            }.frame(height: 48)
        }.buttonStyle(MCokStil()).accessibilityLabel(ad).accessibilityValue(acik ? "Açık" : "Kapalı")
    }
}
