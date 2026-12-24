import SwiftUI

struct MenuKok: View {
    @Environment(Depo.self) private var depo
    var body: some View { if depo.sayfa == .oyun { EmptyView() } else { MenuGovde() } }
}

private struct MenuGovde: View {
    @Environment(Depo.self) private var depo
    @Environment(\.accessibilityReduceMotion) private var sade
    @State private var durum = MenuDurum()
    private var zemin: Bolge { Bolge.allCases[min(depo.p.bitenBolge, Bolge.allCases.count - 1)] }
    private var altVar: Bool { ![.sefer, .ayarlar, .sonuc].contains(depo.sayfa) }
    private var gecis: AnyTransition { sade ? .opacity : .asymmetric(insertion: .opacity.combined(with: .offset(y: 22)), removal: .opacity.combined(with: .scale(scale: 0.97))) }
    var body: some View {
        ZStack {
            MColArkasi(bolge: zemin, guc: depo.sayfa == .ana ? 0.75 : 0.3)
            VStack(spacing: 6) {
                ZStack { sayfa.id(depo.sayfa).transition(gecis) }.frame(maxWidth: .infinity, maxHeight: .infinity)
                if altVar { AltSira() }
            }.frame(maxWidth: 480).padding(.bottom, 6)
            DefterKati(durum: durum)
            MOnayKati(durum: durum)
        }
        .animation(.easeOut(duration: sade ? 0.15 : 0.26), value: depo.sayfa)
        .environment(durum)
        .dynamicTypeSize(.large)
    }
    @ViewBuilder private var sayfa: some View {
        switch depo.sayfa {
        case .ana: AnaSayfa()
        case .sefer: SeferSayfa()
        case .hangar: HangarSayfa()
        case .atolye: AtolyeSayfa()
        case .gorevler: GorevSayfa()
        case .defter: DefterSayfa()
        case .ayarlar: AyarSayfa()
        case .sonuc: SonucSayfa()
        case .oyun: EmptyView()
        }
    }
}

private struct AltSira: View {
    @Environment(Depo.self) private var depo
    var body: some View {
        HStack(spacing: 5) {
            AltDugme(sayfa: .hangar, ad: "Hangar", simge: "airplane", nokta: depo.hangardaVar)
            AltDugme(sayfa: .atolye, ad: "Atölye", simge: "hammer.fill", nokta: depo.atolyedeVar)
            AltDugme(sayfa: .ana, ad: "Üs", simge: "house.fill", nokta: false)
            AltDugme(sayfa: .defter, ad: "Defter", simge: "book.fill", nokta: false)
            AltDugme(sayfa: .gorevler, ad: "Görevler", simge: "scroll.fill", nokta: false)
        }.padding(.horizontal, 12)
    }
}

private struct AltDugme: View {
    @Environment(Depo.self) private var depo
    let sayfa: Sayfa, ad: String, simge: String, nokta: Bool
    private var secili: Bool { depo.sayfa == sayfa }
    var body: some View {
        MDugme(renk: secili ? MR.altin : MR.tas, derin: 4) { depo.sayfa = sayfa } icerik: {
            VStack(spacing: 2) {
                Image(systemName: simge).metin(19, secili ? MR.murekkep : MR.altin).frame(height: 24)
                Text(ad).metin(12, secili ? MR.murekkep : MR.krem, .heavy)
            }.padding(.horizontal, 3).frame(maxWidth: .infinity).frame(height: 52)
        }
        .overlay(alignment: .topTrailing) { if nokta { MNokta().offset(x: 2, y: -4) } }
        .accessibilityLabel(nokta ? "\(ad), alınabilecek bir şey var" : ad)
        .accessibilityAddTraits(secili ? .isSelected : [])
    }
}

struct MNokta: View {
    var body: some View { Circle().fill(MR.kizil.su).frame(width: 14, height: 14).overlay(Circle().strokeBorder(.white, lineWidth: 2)).shadow(radius: 2).accessibilityHidden(true) }
}
