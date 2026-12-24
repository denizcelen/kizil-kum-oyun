import SwiftUI

private let satirBoy: CGFloat = 124
private func yolKay(_ i: Int, _ en: CGFloat) -> CGFloat { CGFloat(sin(Double(i) * 1.35 + 0.4)) * en * 0.26 }

struct SeferSayfa: View {
    @Environment(Depo.self) private var depo
    @State private var secili: Bolge?
    private var simdiki: Bolge { secili ?? (depo.p.zorluk == .cehennem && depo.p.katmanAcik > 0 ? .kumul : Bolge.allCases[min(depo.p.bitenBolge, Bolge.allCases.count - 1)]) } // katman ilk bölgeden başlar
    var body: some View {
        MSayfa(baslik: "Sefer") {
            VStack(spacing: 8) {
                harita
                BolgeKarti(bolge: simdiki)
            }
        }
    }
    private var harita: some View {
        ScrollViewReader { r in
            ScrollView(.vertical) {
                VStack(spacing: 0) {
                    ForEach(Array(Bolge.allCases.reversed()), id: \.self) { b in
                        GeometryReader { o in
                            SeferDugumu(bolge: b, secili: b == simdiki) { secili = b }
                                .frame(width: o.size.width, height: satirBoy).offset(x: yolKay(b.sira, o.size.width))
                        }.frame(height: satirBoy).id(b)
                    }
                }.background { SeferYolu(biten: depo.p.bitenBolge) }.padding(.vertical, 6)
            }
            .scrollIndicators(.hidden)
            .onAppear { r.scrollTo(simdiki, anchor: .center) }
            .onChange(of: simdiki) { _, y in if secili == nil { withAnimation { r.scrollTo(y, anchor: .center) } } }
        }
        .background(MPano()).clipShape(KesikKose(kose: 14))
    }
}

/// Düğümleri birleştiren ayak izi yolu
private struct SeferYolu: View {
    let biten: Int
    var body: some View {
        ZStack {
            YolParcasi(bas: 0, son: 8).stroke(Color.black.opacity(0.4), style: StrokeStyle(lineWidth: 9, lineCap: .round, dash: [0.1, 17]))
            YolParcasi(bas: 0, son: min(biten, 8)).stroke(MR.altin.su, style: StrokeStyle(lineWidth: 7, lineCap: .round, dash: [0.1, 17]))
        }.accessibilityHidden(true)
    }
}

private struct YolParcasi: Shape {
    let bas: Int, son: Int
    func path(in r: CGRect) -> Path {
        func n(_ i: Int) -> CGPoint { CGPoint(x: r.midX + yolKay(i, r.width), y: r.maxY - satirBoy * (CGFloat(i) + 0.6)) }
        var p = Path()
        guard son > bas else { return p }
        p.move(to: n(bas))
        for i in bas..<son {
            let a = n(i), b = n(i + 1), y = (a.y + b.y) / 2
            p.addCurve(to: b, control1: CGPoint(x: a.x, y: y), control2: CGPoint(x: b.x, y: y))
        }
        return p
    }
}

private struct SeferDugumu: View {
    let bolge: Bolge, secili: Bool
    let sec: () -> Void
    @Environment(Depo.self) private var depo
    private var acik: Bool { depo.p.acik(bolge) }
    var body: some View {
        Button { Ses.ortak.cal(.dugme); sec() } label: {
            VStack(spacing: 2) {
                madalyon
                Text(bolge.ad).metin(13, acik ? MR.krem : MR.soluk).padding(.horizontal, 8).frame(height: 20).background(Capsule().fill(MR.gece.su.opacity(0.85))).fixedSize()
                MYildizlar(sayi: depo.p.yildiz(bolge, depo.p.zorluk), boy: 13)
            }
        }.buttonStyle(MCokStil()).accessibilityLabel(acik ? bolge.ad : "\(bolge.ad), kilitli").accessibilityAddTraits(secili ? .isSelected : [])
    }
    private var madalyon: some View {
        let r = acik ? bolge.renk : Renk(0x5B4650)
        return ZStack {
            Circle().fill(r.koyu(0.65).su).offset(y: 4)
            Circle().fill(LinearGradient(colors: [r.acik(0.25).su, r.koyu(0.3).su], startPoint: .top, endPoint: .bottom))
            Circle().strokeBorder(secili ? MR.altin.su : r.koyu(0.55).su, lineWidth: secili ? 4 : 2)
            if acik { ResimGor(resim: BossResim.al(bolge.boss), boy: 52, siluet: !depo.devYenildi(bolge.boss)) }
            else { Image(systemName: "lock.fill").metin(24, MR.soluk) }
        }
        .frame(width: 70, height: 70).shadow(color: secili ? MR.altin.su.opacity(0.8) : .clear, radius: 9)
        .scaleEffect(secili ? 1.08 : 1).animation(.spring(response: 0.3, dampingFraction: 0.6), value: secili)
    }
}

private struct BolgeKarti: View {
    let bolge: Bolge
    @Environment(Depo.self) private var depo
    @Environment(MenuDurum.self) private var durum
    private var yenildi: Bool { depo.devYenildi(bolge.boss) }
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                MMadalyon(resim: BossResim.al(bolge.boss), renk: bolge.renk, boy: 76, siluet: !yenildi)
                VStack(alignment: .leading, spacing: 3) {
                    Text(bolge.ad).metin(20)
                    Text(bolge.aciklama).metin(13, MR.soluk, .semibold, satir: 2)
                    Text("Dev: \(bolge.boss.ad)").metin(14, bolge.renk.acik(0.35))
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            ZorlukSecici()
            if depo.p.zorluk == .cehennem { KatmanSecici(bolge: bolge) }
            if depo.p.acik(bolge) { MYaziDugme(yazi: "BAŞLA", simge: "play.fill", renk: MR.altin, punto: 24) { depo.baslat(.sefer, bolge, durum) } }
            else { MYaziDugme(yazi: "Önce \(Bolge.allCases[max(depo.p.bitenBolge, 0)].ad) bölgesini bitir", simge: "lock.fill", punto: 15, ses: .hata) { Titresim.hata() } }
        }.pano(bolge.renk)
    }
}

/// Cehennem seçiliyken: katman seçimi, etkisi ve ödülü
private struct KatmanSecici: View {
    let bolge: Bolge
    @Environment(Depo.self) private var depo
    private var n: Int { min(depo.p.katman, depo.p.enUstKatman) }
    private var alt: String {
        if depo.p.katmanAcik == 0 { return "Dokuz bölgeyi tek seferde bitir: gemin mühürlenir, katmanlar açılır." }
        if bolge != .kumul { return "Katman ve mühür için \(Bolge.kumul.ad)'dan başla." }
        if n == 0 { return "Katmansız. Tam sefer gemini ve evrimleşen ilk silahını mühürler." }
        func yuzde(_ k: Double) -> Int { Int(((pow(k, Double(n)) - 1) * 100).rounded()) }
        let guc = "Düşman canı +\u{2060}%\(yuzde(Denge.katmanCan)), hasarı +\u{2060}%\(yuzde(Denge.katmanHasar))."
        if depo.p.bitenKatman >= n { return guc + " Bitirdin." }
        if let o = Profil.katmanOdulu(n) { return guc + " Ödül: \(o)" }
        return guc + " Sonraki ödül katman \(n + 1)'de."
    }
    var body: some View {
        VStack(spacing: 4) {
            if depo.p.katmanAcik > 0 {
                HStack(spacing: 10) {
                    MSimgeDugme(simge: "minus", ad: "Önceki katman") { depo.p.katman = max(n - 1, 0) }.opacity(n == 0 ? 0.35 : 1).disabled(n == 0)
                    VStack(spacing: 3) { Text(n == 0 ? "Katmansız" : "Katman \(n)").metin(17, MR.altin); MNoktalar(dolu: depo.p.bitenKatman, toplam: Denge.katmanSayisi, boy: 6) }.frame(maxWidth: .infinity)
                    MSimgeDugme(simge: "plus", ad: "Sonraki katman") { depo.p.katman = min(n + 1, depo.p.enUstKatman) }.opacity(n == depo.p.enUstKatman ? 0.35 : 1).disabled(n == depo.p.enUstKatman)
                }
            }
            Text(alt).metin(13, MR.krem, .bold, satir: 2).multilineTextAlignment(.center).frame(maxWidth: .infinity)
        }
    }
}

private struct ZorlukSecici: View {
    @Environment(Depo.self) private var depo
    var body: some View {
        @Bindable var depo = depo
        let z = depo.p.zorluk
        VStack(spacing: 2) {
            MSecici(adlar: Zorluk.allCases.map(\.ad), secili: Binding(get: { depo.p.zorluk.rawValue }, set: { depo.p.zorluk = Zorluk(rawValue: $0) ?? .dengeli }))
            Text("\(z.aciklama) Altın %\(Int(z.altinCarpani * 100))").metin(13, MR.soluk, .bold)
        }
    }
}
