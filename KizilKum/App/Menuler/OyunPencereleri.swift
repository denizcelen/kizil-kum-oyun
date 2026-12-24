import SwiftUI

struct OyunPencereleri: View {
    @Environment(Depo.self) private var depo
    @State private var durum = MenuDurum()
    var body: some View {
        ZStack {
            switch depo.pencere {
            case .yok: EmptyView()
            case .duraklat: DuraklatPenceresi().transition(.opacity)
            case .kart: KartEkrani().id(depo.kartNo).transition(.opacity) // id şart: solarken yeni kart gelirse eski ekran "seçilmiş" hâliyle dirilip kilitleniyordu
            case .bolge: if let z = depo.ozet { BolgeSonu(z: z).transition(.opacity) }
            }
            MOnayKati(durum: durum)
        }
        .animation(.easeOut(duration: 0.18), value: depo.pencere)
        .environment(durum)
        .dynamicTypeSize(.large)
    }
}

// MARK: duraklat

private struct DuraklatPenceresi: View {
    @Environment(Depo.self) private var depo
    @Environment(MenuDurum.self) private var durum
    @State private var secili: KartSecenek?
    var body: some View {
        @Bindable var depo = depo
        MPencere {
            VStack(spacing: 12) {
                Text("DURAKLADI").metin(28, MR.altin)
                eldekiler
                VStack(spacing: 0) {
                    MSurgu(ad: "Ses", simge: "speaker.wave.2.fill", deger: $depo.p.ayar.ses)
                    MSurgu(ad: "Müzik", simge: "music.note", deger: $depo.p.ayar.muzik)
                }
                MYaziDugme(yazi: "SÜRDÜR", simge: "play.fill", renk: MR.altin, boy: 60, punto: 24) { depo.surdur() }
                MYaziDugme(yazi: "Koşuyu bitir", simge: "flag.fill", boy: 46, punto: 16) {
                    durum.onay = MOnay(baslik: "Koşuyu bitir", metin: "Topladığın altın ve puan sana kalır, koşu burada sona erer.", evet: "Bitir") { depo.birak() }
                }
            }
        }
    }
    private var eldekiler: some View {
        let l = depo.oyun?.eldekiler ?? []
        return VStack(spacing: 6) {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 6), spacing: 6) {
                    ForEach(l) { k in
                        Button { secili = k; Ses.ortak.cal(.dugme) } label: { EldekiKare(k: k, secili: secili?.id == k.id) }.buttonStyle(MCokStil()).accessibilityLabel("\(k.ad), seviye \(k.seviye)")
                    }
                }.padding(2)
            }.scrollIndicators(.hidden).frame(height: min(CGFloat((l.count + 5) / 6) * 54 + 4, 170))
            Text(secili.map { "\($0.ad): \(eldekiMetni($0))" } ?? (l.isEmpty ? "Henüz kart almadın." : "Ne işe yaradığını görmek için dokun.")).metin(13, MR.soluk, .semibold, satir: 2).multilineTextAlignment(.center).frame(height: 34)
        }
    }
    private func eldekiMetni(_ k: KartSecenek) -> String { if case .silah(let s) = k.tur { return k.evrim ? s.evrimAciklama : s.aciklama }; return k.aciklama }
}

private struct EldekiKare: View {
    let k: KartSecenek, secili: Bool
    var body: some View {
        ResimGor(resim: mResim(k), boy: 34).frame(maxWidth: .infinity).frame(height: 46)
            .background(KesikKose(kose: 8).fill(k.renk.koyu(0.7).su))
            .overlay(KesikKose(kose: 8).strokeBorder(secili || k.evrim ? MR.altin.su : k.renk.su.opacity(0.5), lineWidth: secili ? 2.5 : 1.5))
            .overlay(alignment: .bottomTrailing) { Text("\(k.seviye)").metin(11, MR.murekkep).padding(.horizontal, 4).frame(minWidth: 16).background(Capsule().fill(MR.altin.su)).offset(x: 2, y: 3) }
            .frame(height: 48)
    }
}

// MARK: kart seçimi

private struct KartEkrani: View {
    @Environment(Depo.self) private var depo
    @Environment(\.accessibilityReduceMotion) private var sade
    @State private var girdi = false
    @State private var hazir = false
    @State private var secilen: Int?
    private var evrimVar: Bool { depo.kartlar.contains(where: \.evrim) }
    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: 13) {
                VStack(spacing: 2) {
                    Text(evrimVar ? "EVRİM ZAMANI!" : "SEVİYE ATLADIN!").metin(32, MR.altin).shadow(color: .black, radius: 0, y: 3)
                    Text("Birini seç").metin(16, MR.krem, .bold)
                }.scaleEffect(girdi || sade ? 1 : 0.6)
                ForEach(Array(depo.kartlar.enumerated()), id: \.offset) { i, k in kart(i, k) }
                if depo.yenidenHakki > 0 {
                    MYaziDugme(yazi: "Yeniden çek (\(depo.yenidenHakki))", simge: "arrow.clockwise", boy: 48, punto: 16, eylem: yeniden).frame(width: 230)
                }
            }.frame(maxWidth: 420).padding(.horizontal, 18).opacity(girdi ? 1 : 0)
        }
        .accessibilityAddTraits(.isModal)
        .task { await gir() }
    }
    private func kart(_ i: Int, _ k: KartSecenek) -> some View {
        let gecikme = sade ? 0 : Double(i) * 0.06
        return Button { sec(i) } label: { KartYuzu(k: k) }
            .buttonStyle(MCokStil())
            .scaleEffect(secilen == i ? 1.07 : secilen != nil ? 0.9 : 1).opacity(secilen == nil || secilen == i ? 1 : 0.25)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: secilen)
            .rotation3DEffect(.degrees(girdi || sade ? 0 : 65), axis: (x: 1, y: 0, z: 0))
            .offset(y: girdi || sade ? 0 : 140)
            .animation(.spring(response: 0.36, dampingFraction: 0.72).delay(gecikme), value: girdi)
    }
    private func gir() async {
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t) { girdi = false; hazir = false; secilen = nil }
        await mBekle(0.02)
        withAnimation(.easeOut(duration: 0.15)) { girdi = true }
        if evrimVar { Ses.ortak.cal(.gucHazir) }
        await mBekle(0.35) // yanlış dokunuş kilidi
        if !Task.isCancelled { hazir = true }
        #if targetEnvironment(simulator)
        if hazir, Deneme.arg("-pencere") == "ustuste" { sec(0) }
        #endif
    }
    private func sec(_ i: Int) {
        guard hazir, secilen == nil, depo.kartlar.indices.contains(i) else { return }
        secilen = i; Ses.ortak.cal(.dugme) // seçim sesini motor çalar
        if depo.kartlar[i].evrim { Titresim.basari() } else { Titresim.orta() }
        Task { await mBekle(0.17); depo.kartSec(i) }
    }
    private func yeniden() { guard hazir, secilen == nil else { return }; hazir = false; Ses.ortak.cal(.kart); depo.yenidenCek() }
}

private struct KartYuzu: View {
    let k: KartSecenek
    @Environment(\.accessibilityReduceMotion) private var sade
    private var renk: Renk { k.evrim ? MR.altin : k.renk }
    private var enCok: Int { switch k.tur { case .silah: 10; case .pasif(let x): x.enCok; default: 0 } }
    var body: some View {
        HStack(spacing: 13) {
            MMadalyon(resim: mResim(k), renk: renk, boy: 84, canli: !sade)
            VStack(alignment: .leading, spacing: 4) {
                Text(k.etiket).metin(12, MR.murekkep).padding(.horizontal, 8).frame(height: 19).background(Capsule().fill(renk.acik(0.2).su))
                Text(k.ad).metin(20)
                Text(k.aciklama).metin(14, MR.krem, .semibold, satir: 3).fixedSize(horizontal: false, vertical: true)
                if enCok > 0 { MNoktalar(dolu: k.seviye, toplam: enCok, renk: renk, boy: 6).padding(.top, 1) }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12).frame(maxWidth: .infinity, minHeight: 122)
        .background(zemin)
        .shadow(color: k.evrim ? MR.altin.su.opacity(0.9) : .black.opacity(0.4), radius: k.evrim ? 16 : 5, y: k.evrim ? 0 : 4)
        .accessibilityElement(children: .ignore).accessibilityLabel("\(k.etiket). \(k.ad). \(k.aciklama)").accessibilityAddTraits(.isButton)
    }
    private var zemin: some View {
        ZStack {
            KesikKose(kose: 16).fill(LinearGradient(colors: [renk.koyu(0.55).su, renk.koyu(0.8).su], startPoint: .topLeading, endPoint: .bottomTrailing))
            if k.evrim { MHuzme(boy: 460).opacity(0.55).frame(width: 10, height: 10).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading).offset(x: 48).clipShape(KesikKose(kose: 16)) }
            KesikKose(kose: 16).strokeBorder(renk.su, lineWidth: k.evrim ? 4 : 2.5)
            KesikKose(kose: 16).inset(by: 5).strokeBorder(renk.acik(0.5).su.opacity(0.25), lineWidth: 1)
        }
    }
}

// MARK: bölge sonu

private struct BolgeSonu: View {
    let z: BolgeOzeti
    @Environment(Depo.self) private var depo
    @Environment(MenuDurum.self) private var durum
    @Environment(\.accessibilityReduceMotion) private var sade
    @State private var yildiz = 0
    @State private var akis = 0.0
    @State private var hazir = false
    var body: some View {
        MPencere(renk: MR.altin) {
            VStack(spacing: 12) {
                ZStack {
                    MHuzme(boy: 260).opacity(0.7)
                    ResimGor(resim: BossResim.al(z.bolge.boss), boy: 96, canli: false).opacity(0.9)
                }.frame(height: 92)
                VStack(spacing: 1) {
                    Text("DEV DEVRİLDİ").metin(29, MR.altin).shadow(color: .black, radius: 0, y: 2)
                    Text("\(z.bolge.boss.ad), \(z.bolge.ad)").metin(14, MR.krem, .bold)
                }
                yildizlar
                sayilar
                dugmeler
            }
        }.task { await akit() }
    }
    private var yildizlar: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<3, id: \.self) { i in
                let b: CGFloat = i == 1 ? 58 : 46
                ZStack {
                    Image(systemName: "star.fill").font(.system(size: b, weight: .black)).foregroundStyle(Color.black.opacity(0.5))
                    if i < yildiz {
                        Image(systemName: "star.fill").font(.system(size: b, weight: .black))
                            .foregroundStyle(LinearGradient(colors: [MR.altin.acik(0.6).su, MR.altin.su, Renk(0xE8912A).su], startPoint: .top, endPoint: .bottom))
                            .shadow(color: MR.altin.su.opacity(0.8), radius: 8)
                            .transition(sade ? .opacity : .scale(scale: 3.4).combined(with: .opacity).combined(with: .offset(y: -90)))
                    }
                }
            }
        }.frame(height: 66).accessibilityElement(children: .ignore).accessibilityLabel("\(z.yildiz) yıldız")
    }
    private var sayilar: some View {
        VStack(spacing: 7) {
            HStack(spacing: 14) {
                VStack(spacing: 0) { Text("Puan").metin(12, MR.soluk, .bold); MSayan(deger: Double(z.puan) * akis, boy: 27) }.frame(maxWidth: .infinity)
                VStack(spacing: 0) { Text("Altın").metin(12, MR.soluk, .bold); MSayan(deger: Double(z.altin) * akis, boy: 27, renk: MR.altin) }.frame(maxWidth: .infinity)
            }
            HStack(spacing: 6) {
                MOzet(ad: "Av", deger: mSayi(z.oldur))
                MOzet(ad: "En iyi kombo", deger: mSayi(z.enKombo))
                MOzet(ad: "Süre", deger: mSure(z.sure))
            }
        }
    }
    @ViewBuilder private var dugmeler: some View {
        if let s = z.sonraki {
            MYaziDugme(yazi: "Sonraki bölge: \(s.ad)", simge: "play.fill", renk: MR.altin, boy: 60, punto: 18) { yap { depo.sonBolge = s; depo.sonrakiBolge() } }
            HStack(spacing: 8) {
                MYaziDugme(yazi: "Sakla ve çık", boy: 46, punto: 15) { yap { depo.sonBolge = s; depo.saklaCik() } }
                MYaziDugme(yazi: "Bitir", boy: 46, punto: 15) {
                    durum.onay = MOnay(baslik: "Seferi bitir", metin: "Kazandıkların kaydedilir ama silahların ve kartların gider. Devam etmek istersen “Sakla ve çık”.", evet: "Bitir") { depo.birak() }
                }
            }
        } else { MYaziDugme(yazi: "Zaferi kutla", simge: "trophy.fill", renk: MR.altin, boy: 60, punto: 22) { yap { depo.birak() } } }
    }
    private func yap(_ e: () -> Void) { if hazir { e() } }
    private func akit() async {
        await mBekle(0.4)
        hazir = true
        withAnimation(.easeOut(duration: sade ? 0.1 : 1.3)) { akis = 1 }
        for i in 0..<min(max(z.yildiz, 0), 3) {
            if Task.isCancelled { return }
            withAnimation(.spring(response: 0.34, dampingFraction: 0.58)) { yildiz = i + 1 }
            await mBekle(0.16)
            Ses.ortak.cal(i == 2 ? .kazandi : .kartSec); Titresim.orta()
            await mBekle(0.24)
        }
    }
}
