import SwiftUI

struct HangarSayfa: View {
    @State private var sekme = 0
    var body: some View {
        MSayfa(baslik: "Hangar") {
            VStack(spacing: 8) {
                MSecici(adlar: ["Gemiler", "Silahlar"], secili: $sekme)
                if sekme == 0 { Gemiler() } else { Silahlar() }
            }
        }
    }
}

// MARK: gemiler

private struct Gemiler: View {
    @Environment(Depo.self) private var depo
    @State private var bakilan: Gemi?
    private var g: Gemi { bakilan ?? depo.p.gemi }
    var body: some View {
        VStack(spacing: 8) {
            vitrin
            HStack(spacing: 10) {
                MSimgeDugme(simge: "chevron.left", ad: "Önceki gemi") { git(-1) }.opacity(g.sira == 0 ? 0.35 : 1).disabled(g.sira == 0)
                noktalar.frame(maxWidth: .infinity)
                MSimgeDugme(simge: "chevron.right", ad: "Sonraki gemi") { git(1) }.opacity(g.sira == Gemi.allCases.count - 1 ? 0.35 : 1).disabled(g.sira == Gemi.allCases.count - 1)
            }
            if Iz.allCases.contains(where: depo.p.acik) { IzSecici() }
            GemiBilgi(gemi: g)
        }.onAppear { if bakilan == nil { bakilan = depo.p.gemi } }
    }
    private func git(_ k: Int) { let i = min(max(g.sira + k, 0), Gemi.allCases.count - 1); withAnimation(.snappy) { bakilan = Gemi.allCases[i] } }
    private var noktalar: some View {
        HStack(spacing: 6) { ForEach(Gemi.allCases, id: \.self) { x in Circle().fill(x == g ? MR.altin.su : depo.p.gemiler.contains(x) ? MR.turkuaz.su : MR.soluk.su.opacity(0.35)).frame(width: x == g ? 11 : 8, height: x == g ? 11 : 8) } }.accessibilityHidden(true)
    }
    private var vitrin: some View {
        GeometryReader { o in
            let en: CGFloat = 210, boy = min(o.size.height - 8, 200)
            ZStack {
                MHuzme(renk: g.renk, boy: min(o.size.height * 1.25, 300)).opacity(0.5)
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 0) {
                        ForEach(Gemi.allCases, id: \.self) { x in
                            GemiGosterim(gemi: x, bakilan: x == g, sahip: depo.p.gemiler.contains(x), muhurlu: depo.p.gemiMuhru.contains(x), altin: depo.p.altinIsleme, boy: boy)
                                .frame(width: en, height: o.size.height)
                                .scrollTransition { c, f in c.scaleEffect(f.isIdentity ? 1 : 0.62).opacity(f.isIdentity ? 1 : 0.55) }
                                .id(x)
                        }
                    }.scrollTargetLayout()
                }
                .contentMargins(.horizontal, max((o.size.width - en) / 2, 0), for: .scrollContent)
                .scrollTargetBehavior(.viewAligned).scrollPosition(id: $bakilan, anchor: .center).scrollIndicators(.hidden)
            }.frame(width: o.size.width, height: o.size.height)
        }.frame(minHeight: 100)
    }
}

private struct GemiGosterim: View {
    let gemi: Gemi, bakilan: Bool, sahip: Bool, muhurlu: Bool, altin: Bool, boy: CGFloat
    @Environment(\.accessibilityReduceMotion) private var sade
    var body: some View {
        ZStack(alignment: .bottom) {
            ResimGor(resim: GemiResim.al(gemi), boy: max(boy, 40), canli: bakilan && !sade, altin: altin && sahip).opacity(sahip ? 1 : 0.75)
                .overlay(alignment: .topTrailing) { if muhurlu { MMuhur(boy: min(46, boy * 0.34)) } }
            if !sahip { Image(systemName: "lock.fill").metin(18, MR.altin).padding(8).background(Circle().fill(MR.gece.su.opacity(0.85))) }
        }.accessibilityLabel(muhurlu ? "\(gemi.ad), mühürlü" : gemi.ad)
    }
}

/// Katman ödülü gemi izleri: kilitliler hangi katmanda açılacağını söyler
private struct IzSecici: View {
    @Environment(Depo.self) private var depo
    var body: some View { HStack(spacing: 6) { dugme(nil); ForEach(Iz.allCases, id: \.self) { dugme($0) } } }
    private func dugme(_ i: Iz?) -> some View {
        let acik = i.map(depo.p.acik) ?? true, secili = depo.p.iz == i
        return MDugme(renk: secili ? MR.turkuaz : MR.tas, kose: 9, derin: 3, ses: acik ? .dugme : .hata) { if acik { depo.p.iz = i } else { Titresim.hata() } } icerik: {
            HStack(spacing: 3) {
                if let i, acik { ResimGor(resim: EfektResim.al(i.efekt), boy: 18) } else if i != nil { Image(systemName: "lock.fill").metin(11, MR.soluk) }
                Text(i == nil ? "İz yok" : acik ? i!.ad : "Katman \(i!.katman)").metin(12, secili ? MR.murekkep : acik ? MR.krem : MR.soluk, .heavy)
            }.padding(.horizontal, 3).frame(maxWidth: .infinity).frame(height: 36)
        }.accessibilityLabel(i.map { acik ? "\($0.ad) izi" : "\($0.ad) izi, katman \($0.katman) bitince açılır" } ?? "İz yok").accessibilityAddTraits(secili ? .isSelected : [])
    }
}

private struct GemiBilgi: View {
    let gemi: Gemi
    @Environment(Depo.self) private var depo
    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: 1) {
                Text(gemi.ad).metin(23, gemi.renk.acik(0.3))
                Text(gemi.aciklama).metin(14, MR.soluk, .semibold)
            }
            satir(EsyaResim.al(.hurma), "Özel güç: \(gemi.gucAd)", gemi.gucAciklama)
            satir(SilahResim.ikon(gemi.silah, evrim: false), "Silahı: \(gemi.silah.ad)", gemi.silah.aciklama)
            dugme
        }.pano(gemi.renk)
    }
    private func satir(_ r: Resim, _ ust: String, _ alt: String) -> some View {
        HStack(spacing: 10) {
            MMadalyon(resim: r, renk: gemi.renk, boy: 42)
            VStack(alignment: .leading, spacing: 1) {
                Text(ust).metin(15)
                Text(alt).metin(13, MR.soluk, .semibold, satir: 2)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }.frame(height: 48).accessibilityElement(children: .combine)
    }
    @ViewBuilder private var dugme: some View {
        if depo.p.gemi == gemi { MYaziDugme(yazi: "Seçili gemin", simge: "checkmark") {}.disabled(true) }
        else if depo.p.gemiler.contains(gemi) { MYaziDugme(yazi: "Bununla uç", renk: MR.turkuaz) { depo.p.gemi = gemi; Titresim.orta() } }
        else { MFiyatDugme(on: "Satın al", fiyat: gemi.fiyat) { $0.al(gemi) } }
    }
}

// MARK: silahlar

private struct Silahlar: View {
    @Environment(Depo.self) private var depo
    @State private var bakilan: Silah?
    private var s: Silah { bakilan ?? depo.p.baslangicSilahi }
    var body: some View {
        VStack(spacing: 8) {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(Silah.allCases, id: \.self) { x in SilahKaresi(silah: x, secili: x == s) { bakilan = x } }
                }.padding(.vertical, 4).padding(.horizontal, 2)
            }.scrollIndicators(.hidden)
            SilahBilgi(silah: s)
        }
    }
}

private struct SilahKaresi: View {
    let silah: Silah, secili: Bool
    let sec: () -> Void
    @Environment(Depo.self) private var depo
    var body: some View {
        let acik = depo.p.acik(silah), kullanilan = depo.p.baslangicSilahi == silah
        Button { Ses.ortak.cal(.dugme); sec() } label: {
            VStack(spacing: 3) {
                ResimGor(resim: SilahResim.ikon(silah, evrim: false), boy: 46, siluet: !acik)
                Text(acik ? silah.ad : "Rütbe \(silah.rutbe)").metin(11, acik ? MR.krem : MR.soluk, .heavy)
                MNoktalar(dolu: depo.p.ustalik(silah), toplam: 5, boy: 5)
            }
            .padding(7).frame(maxWidth: .infinity)
            .background(KesikKose(kose: 10).fill(silah.renk.koyu(0.72).su))
            .overlay(KesikKose(kose: 10).strokeBorder(secili ? MR.altin.su : silah.renk.su.opacity(0.4), lineWidth: secili ? 3 : 1.5))
            .overlay(alignment: .topTrailing) { if kullanilan { Image(systemName: "checkmark").font(.system(size: 10, weight: .black)).foregroundStyle(MR.murekkep.su).padding(4).background(Circle().fill(MR.altin.su)).offset(x: 3, y: -3) } }
        }.buttonStyle(MCokStil()).accessibilityLabel(acik ? silah.ad : "\(silah.ad), rütbe \(silah.rutbe) olunca açılır").accessibilityAddTraits(secili ? .isSelected : [])
    }
}

private struct SilahBilgi: View {
    let silah: Silah
    @Environment(Depo.self) private var depo
    @Environment(\.accessibilityReduceMotion) private var sade
    private var acik: Bool { depo.p.acik(silah) }
    private var kademe: Int { depo.p.ustalik(silah) }
    var body: some View {
        VStack(spacing: 8) {
            satir(SilahResim.ikon(silah, evrim: false), silah.ad, silah.aciklama, silah.renk, 19)
            HStack(spacing: 6) {
                Image(systemName: "arrow.down").metin(12, MR.altin)
                Text("10. seviyede evrimleşir").metin(12, MR.altin, .heavy)
            }
            satir(SilahResim.ikon(silah, evrim: true), silah.evrimAd, silah.evrimAciklama, MR.altin, 17)
            HStack(spacing: 8) { secim; ustalik }
        }.pano(silah.renk)
    }
    private func satir(_ r: Resim, _ ad: String, _ alt: String, _ renk: Renk, _ punto: CGFloat) -> some View {
        HStack(spacing: 10) {
            MMadalyon(resim: r, renk: renk, boy: 52, canli: !sade, siluet: !acik)
            VStack(alignment: .leading, spacing: 1) {
                Text(ad).metin(punto, renk.acik(0.3))
                Text(alt).metin(13, MR.soluk, .semibold, satir: 2)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }.accessibilityElement(children: .combine)
    }
    @ViewBuilder private var secim: some View {
        if depo.p.baslangicSilahi == silah { MYaziDugme(yazi: "Takılı", simge: "checkmark", punto: 15) {}.disabled(true) }
        else if acik || silah == depo.p.gemi.silah { MYaziDugme(yazi: "Bununla başla", renk: MR.turkuaz, punto: 15) { depo.p.silah = silah == depo.p.gemi.silah ? nil : silah; Titresim.orta() } }
        else { MYaziDugme(yazi: "Rütbe \(silah.rutbe)", simge: "lock.fill", punto: 15, ses: .hata) { Titresim.hata() } }
    }
    @ViewBuilder private var ustalik: some View {
        if !acik { MYaziDugme(yazi: "Ustalık kapalı", punto: 15, ses: .hata) { Titresim.hata() } }
        else if kademe >= 5 { MYaziDugme(yazi: "Tam ustalık", simge: "star.fill", punto: 15) {}.disabled(true) }
        else { MFiyatDugme(on: "+%6", fiyat: Profil.ustalikFiyat(kademe)) { $0.ustalas(silah) }.id(silah) }
    }
}
