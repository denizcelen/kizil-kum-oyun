import SwiftUI

struct SonucSayfa: View {
    @Environment(Depo.self) private var depo
    var body: some View { if let s = depo.sonuc { SonucGovde(k: s.kosu, kutlamalar: s.kutlamalar) } else { Color.clear.onAppear { depo.sayfa = .ana } } }
}

private struct SonucGovde: View {
    let k: KosuSonucu, kutlamalar: [Kutlama]
    @Environment(Depo.self) private var depo
    @Environment(MenuDurum.self) private var durum
    @Environment(\.accessibilityReduceMotion) private var sade
    @State private var akis = 0.0
    @State private var gorunen = 0
    @State private var girdi = false
    private var toplam: Int { k.altin + kutlamalar.reduce(0) { $0 + $1.altin } }
    private var hepsi: Bool { k.mod != .sefer || k.bolgeler[Bolge.firtina.rawValue] != nil }
    private var altYazi: String {
        if !k.kazandi { return "\(k.mod.ad) bitti. Çöl bekler, sen yine gel." }
        return hepsi ? "\(k.mod.ad) tamamlandı. Kervanlar bunu anlatacak." : "\(k.bolgeler.count) bölge geride kaldı. Çöl adını duydu."
    }
    private func say(_ a: String) -> Int { k.say[a] ?? 0 }
    var body: some View {
        VStack(spacing: 10) {
            baslik
            ScrollViewReader { r in
                ScrollView {
                    VStack(spacing: 8) {
                        puan
                        ozet
                        ForEach(Array(kutlamalar.enumerated()), id: \.offset) { i, x in
                            if i < gorunen { KutlamaSatiri(k: x).id(i).transition(sade ? .opacity : .move(edge: .trailing).combined(with: .opacity)) }
                        }
                    }.padding(.bottom, 8)
                }.scrollIndicators(.hidden)
                .onChange(of: gorunen) { _, n in withAnimation { r.scrollTo(n - 1, anchor: .bottom) } }
            }
            HStack(spacing: 10) {
                MYaziDugme(yazi: "Ana menü", simge: "house.fill", boy: 58, punto: 17) { depo.sayfa = .ana }
                MYaziDugme(yazi: "Tekrar", simge: "arrow.clockwise", renk: MR.altin, boy: 58, punto: 22) { depo.baslat(k.mod, k.mod == .sefer ? depo.sonBolge : .kumul, durum) }
            }
        }
        .padding(.horizontal, 16).padding(.top, 14)
        .task { await akit() }
    }
    private var baslik: some View {
        ZStack {
            if k.kazandi { MHuzme(boy: 330).frame(height: 90).opacity(0.8) }
            VStack(spacing: 2) {
                Text(k.kazandi ? (hepsi ? "ÇÖL SENİN!" : "ZAFER!") : "KUMA GÖMÜLDÜN").metin(34, k.kazandi ? MR.altin : Renk(0xFF8A66)).shadow(color: .black.opacity(0.7), radius: 0, y: 3)
                Text(altYazi).metin(14, MR.krem, .bold)
            }.scaleEffect(girdi || sade ? 1 : 1.5).opacity(girdi ? 1 : 0)
        }.frame(height: 72)
    }
    private var puan: some View {
        VStack(spacing: 4) {
            Text("PUAN").metin(14, MR.soluk)
            MSayan(deger: Double(k.puan) * akis, boy: 46)
            HStack(spacing: 8) {
                ResimGor(resim: EsyaResim.al(.altin), boy: 30)
                HStack(spacing: 0) { Text("+").metin(26, MR.altin); MSayan(deger: Double(toplam) * akis, boy: 26, renk: MR.altin) }
            }
        }.pano(k.kazandi ? MR.altin : MR.bronz).accessibilityElement(children: .ignore).accessibilityLabel("Puan \(k.puan), kazanılan altın \(toplam)")
    }
    private var ozet: some View {
        HStack(spacing: 6) {
            MOzet(ad: "Av", deger: mSayi(say("oldur")))
            MOzet(ad: "Kombo", deger: mSayi(say("kombo")))
            MOzet(ad: "Dalga", deger: mSayi(say("dalga")))
            MOzet(ad: "Süre", deger: mSure(say("sure")))
        }
    }
    private func akit() async {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { girdi = true }
        await mBekle(0.35)
        withAnimation(.easeOut(duration: sade ? 0.1 : 1.2)) { akis = 1 }
        if !sade { for _ in 0..<8 { if Task.isCancelled { return }; Ses.ortak.cal(.sayac); await mBekle(0.13) } }
        await mBekle(0.2)
        for i in kutlamalar.indices {
            if Task.isCancelled { return }
            withAnimation(.spring(response: 0.38, dampingFraction: 0.75)) { gorunen = i + 1 }
            Ses.ortak.cal(kutlamalar[i].tur == .rutbe ? .seviye : .altin); Titresim.basari()
            await mBekle(0.42)
        }
    }
}

struct MOzet: View {
    let ad: String, deger: String
    var body: some View {
        VStack(spacing: 1) { Text(deger).metin(19).monospacedDigit(); Text(ad).metin(12, MR.soluk, .bold) }
            .padding(.horizontal, 4).frame(maxWidth: .infinity).frame(height: 50).background(KesikKose(kose: 9).fill(MR.gece.su.opacity(0.75))).overlay(KesikKose(kose: 9).strokeBorder(MR.bronz.su.opacity(0.5), lineWidth: 1))
            .accessibilityElement(children: .combine)
    }
}

private struct KutlamaSatiri: View {
    let k: Kutlama
    private var simge: String {
        switch k.tur { case .rekor: "trophy.fill"; case .rutbe: "shield.fill"; case .silah: "bolt.fill"; case .gorev: "checkmark.seal.fill"; case .basarim: "medal.fill"; case .mod: "map.fill"; case .seri: "flame.fill"; case .katman: "square.stack.3d.up.fill"; case .muhur: "seal.fill" }
    }
    private var renk: Renk { switch k.tur { case .rutbe, .rekor, .katman, .muhur: MR.altin; case .silah, .mod: MR.turkuaz; default: MR.bronz } }
    var body: some View {
        HStack(spacing: 11) {
            if let s = k.silah { MMadalyon(resim: SilahResim.ikon(s, evrim: false), renk: s.renk, boy: 44) }
            else { Image(systemName: simge).metin(20, MR.murekkep).frame(width: 44, height: 44).background(MLevha(renk: renk == MR.bronz ? MR.altin : renk, kose: 10, derin: 2)) }
            VStack(alignment: .leading, spacing: 1) {
                Text(k.ad).metin(16, satir: 2)
                Text(k.alt).metin(13, MR.soluk, .semibold, satir: 2)
            }.frame(maxWidth: .infinity, alignment: .leading)
            if k.altin > 0 { MAltin(sayi: k.altin).layoutPriority(1) }
        }.pano(renk, ic: 10).accessibilityElement(children: .combine)
    }
}
