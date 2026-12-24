import SwiftUI

struct DefterGirdi: Identifiable {
    var id: String, ad: String, aciklama: String, renk: Renk
    /// Karede ve büyük kartta altta görünen bilgi
    var bilgi: String
    /// false: siluet
    var acik = true
    var ipucu = ""
    /// Silah mührü: altın çerçeve
    var muhurlu = false
    var resim: () -> Resim
}

struct DefterSayfa: View {
    @Environment(Depo.self) private var depo
    @Environment(MenuDurum.self) private var durum
    @State private var sekme = 0
    private func say(_ a: String) -> Int { depo.p.say[a] ?? 0 }
    private var girdiler: [DefterGirdi] {
        switch sekme {
        case 0: return Dusman.allCases.map { d in
            let n = say("d." + d.rawValue)
            return DefterGirdi(id: "d." + d.rawValue, ad: d.ad, aciklama: d.aciklama, renk: d.renk, bilgi: "\(mSayi(n)) kez avlandı", acik: n > 0, ipucu: "Bir tane avla, sayfası açılsın.") { DusmanResim.al(d) } }
        case 1: return Bolge.allCases.map { ($0.boss, $0.ad) }.withSerap.map { b, yer in
            let n = say("b." + b.rawValue)
            return DefterGirdi(id: "b." + b.rawValue, ad: b.ad, aciklama: b.aciklama, renk: b.renk, bilgi: "\(mSayi(n)) kez devrildi", acik: n > 0, ipucu: yer.isEmpty ? "Nerede olduğunu kimse bilmiyor." : "\(yer) bölgesinde bekliyor.") { BossResim.al(b) } }
        case 2: return Tuzak.allCases.map { t in DefterGirdi(id: "t." + t.rawValue, ad: t.ad, aciklama: t.aciklama, renk: MR.kizil, bilgi: "Tuzak") { TuzakResim.al(t) } }
        default: return Silah.allCases.map { s in
            DefterGirdi(id: "s." + s.rawValue, ad: s.ad, aciklama: s.aciklama, renk: s.renk, bilgi: "\(mSayi(say("s." + s.rawValue))) av" + (depo.p.silahMuhru.contains(s) ? ", mühürlü" : ""), acik: depo.p.acik(s) || depo.p.silahMuhru.contains(s), ipucu: "Rütbe \(s.rutbe) olunca açılır.", muhurlu: depo.p.silahMuhru.contains(s)) { SilahResim.ikon(s, evrim: false) } }
        }
    }
    var body: some View {
        let l = girdiler
        MSayfa(baslik: "Defter", altinli: false) {
            VStack(spacing: 8) {
                MSecici(adlar: ["Yaratık", "Dev", "Tuzak", "Silah"], secili: $sekme)
                HStack(spacing: 10) {
                    MCubuk(oran: Double(l.filter(\.acik).count) / Double(max(l.count, 1)), renk: MR.altin)
                    Text("\(l.filter(\.acik).count)/\(l.count)").metin(14, MR.altin).monospacedDigit()
                }
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        ForEach(l) { g in DefterKaresi(g: g) { durum.defter = g } }
                    }.padding(.bottom, 14).padding(.horizontal, 2)
                }.scrollIndicators(.hidden).id(sekme)
            }
        }
        #if targetEnvironment(simulator)
        .onAppear { if let s = Deneme.arg("-sekme").flatMap(Int.init) { sekme = s } }
        #endif
    }
}

private extension Array where Element == (Boss, String) {
    /// Bölgesi olmayan devler (Serap) sona eklenir
    var withSerap: [(Boss, String)] { let bilinen = Set(map { $0.0 }); return self + Boss.allCases.filter { !bilinen.contains($0) }.map { ($0, "") } }
}

private struct DefterKaresi: View {
    let g: DefterGirdi
    let sec: () -> Void
    var body: some View {
        Button { Ses.ortak.cal(.dugme); sec() } label: {
            VStack(spacing: 4) {
                ResimGor(resim: g.resim(), boy: 68, siluet: !g.acik)
                Text(g.acik ? g.ad : "???").metin(13, g.acik ? MR.krem : MR.soluk)
                Text(g.acik ? g.bilgi : "Bilinmiyor").metin(11, MR.soluk, .bold)
            }
            .padding(8).frame(maxWidth: .infinity)
            .background(KesikKose(kose: 12).fill(LinearGradient(colors: [g.renk.koyu(g.acik ? 0.5 : 0.75).su, g.renk.koyu(0.82).su], startPoint: .top, endPoint: .bottom)))
            .overlay(KesikKose(kose: 12).strokeBorder(g.muhurlu ? MR.altin.su : g.renk.su.opacity(g.acik ? 0.75 : 0.25), lineWidth: g.muhurlu ? 4 : 1.5))
            .overlay(alignment: .topTrailing) { if g.muhurlu { MMuhur(boy: 26).offset(x: 3, y: -3) } }
        }.buttonStyle(MCokStil())
    }
}

/// Defterden seçilenin canlı büyük kartı (MenuKok üstünde)
struct DefterKati: View {
    @Bindable var durum: MenuDurum
    @Environment(\.accessibilityReduceMotion) private var sade
    var body: some View {
        ZStack {
            if let g = durum.defter {
                MPencere(renk: g.renk, kapat: { durum.defter = nil }) {
                    VStack(spacing: 12) {
                        ZStack {
                            if g.acik { MHuzme(renk: g.renk, boy: 230).opacity(0.7) }
                            ResimGor(resim: g.resim(), boy: 200, canli: !sade, siluet: !g.acik)
                        }.frame(height: 210)
                        Text(g.acik ? g.ad : "???").metin(26, g.renk.acik(0.35))
                        Text(g.acik ? g.aciklama : g.ipucu).metin(16, MR.krem, .semibold, satir: 3).multilineTextAlignment(.center)
                        if g.acik { Text(g.bilgi).metin(14, MR.altin, .heavy) }
                        MYaziDugme(yazi: "Kapat", renk: MR.turkuaz) { durum.defter = nil }
                    }
                }.transition(sade ? .opacity : .scale(scale: 0.8).combined(with: .opacity))
            }
        }.animation(.spring(response: 0.3, dampingFraction: 0.75), value: durum.defter?.id)
    }
}
