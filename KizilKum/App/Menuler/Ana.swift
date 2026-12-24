import SwiftUI

struct AnaSayfa: View {
    @Environment(Depo.self) private var depo
    @AppStorage("seciliMod") private var mod = Mod.sefer
    var body: some View {
        VStack(spacing: 8) {
            AnaUst()
            ResimGor(resim: LogoResim.logo, boy: 220).frame(height: 116).allowsHitTesting(false)
            AnaGemi(gemi: mod == .gunluk ? depo.gunun.gemi : depo.p.gemi, altin: depo.p.altinIsleme)
            ModSecici(mod: $mod)
            ModBilgi(mod: mod)
            OynaDugmesi(mod: mod)
            GorevOzeti()
        }.padding(.horizontal, 16).padding(.top, 6)
    }
}

private struct AnaUst: View {
    @Environment(Depo.self) private var depo
    var body: some View {
        let d = depo.p.rutbeDurumu
        HStack(spacing: 8) {
            HStack(spacing: 7) {
                Text("\(d.0)").metin(17, MR.murekkep).frame(width: 36, height: 36).background(MLevha(renk: MR.altin, kose: 10, derin: 2))
                VStack(alignment: .leading, spacing: 4) {
                    Text(depo.p.unvan).metin(14)
                    MCubuk(oran: Double(d.1) / Double(max(d.2, 1)))
                }
            }.accessibilityElement(children: .ignore).accessibilityLabel("Rütbe \(d.0), \(depo.p.unvan)").accessibilityValue("\(d.1) / \(d.2)")
            MAltinRozet(sayi: depo.p.altin).layoutPriority(1)
            MSimgeDugme(simge: "gearshape.fill", ad: "Ayarlar") { depo.sayfa = .ayarlar }
        }
    }
}

/// Kalan yüksekliği dolduran, süzülen gemi
private struct AnaGemi: View {
    let gemi: Gemi, altin: Bool
    @Environment(\.accessibilityReduceMotion) private var sade
    var body: some View {
        GeometryReader { o in
            let boy = max(min(o.size.height - 4, 190), 40)
            TimelineView(.animation(minimumInterval: 1 / 60, paused: sade)) { z in
                govde(boy, sade ? 0 : z.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1000))
            }.frame(width: o.size.width, height: o.size.height)
        }.frame(minHeight: 70).allowsHitTesting(false).accessibilityElement(children: .ignore).accessibilityLabel("Gemin: \(gemi.ad)")
    }
    private func govde(_ boy: CGFloat, _ t: Double) -> some View {
        ZStack {
            Ellipse().fill(Color.black.opacity(0.38)).frame(width: boy * 0.6, height: boy * 0.22).blur(radius: 7).offset(y: boy * 0.42).scaleEffect(1 - CGFloat(sin(t * 1.7)) * 0.06)
            CanliGemi(gemi: gemi, boy: boy, canli: !sade, altin: altin).equatable()
                .rotationEffect(.degrees(sin(t * 0.9) * 4)).offset(x: CGFloat(sin(t * 0.9)) * 10, y: CGFloat(sin(t * 1.7)) * 5)
        }
    }
}

/// Eşitse yeniden çizilmez: süzülme 60 karede akarken çizim kendi hızında kalır
private struct CanliGemi: View, Equatable {
    let gemi: Gemi, boy: CGFloat, canli: Bool, altin: Bool
    var body: some View { ResimGor(resim: GemiResim.al(gemi), boy: boy, canli: canli, altin: altin) }
    nonisolated static func == (a: CanliGemi, b: CanliGemi) -> Bool { a.gemi == b.gemi && a.boy == b.boy && a.canli == b.canli && a.altin == b.altin }
}

extension Mod {
    var simge: String { switch self { case .sefer: "map.fill"; case .sonsuz: "infinity"; case .gunluk: "calendar"; case .avcilar: "flame.fill" } }
}

private struct ModSecici: View {
    @Binding var mod: Mod
    @Environment(Depo.self) private var depo
    var body: some View {
        HStack(spacing: 6) { ForEach([Mod.sefer, .gunluk, .sonsuz, .avcilar], id: \.self) { m in dugme(m, depo.p.acik(m)) } }
    }
    private func dugme(_ m: Mod, _ acik: Bool) -> some View {
        let s = m == mod, yazi = s ? MR.murekkep : acik ? MR.krem : MR.soluk
        return MDugme(renk: s ? MR.turkuaz : acik ? MR.tas : Renk(0x43303A), kose: 10, derin: 4) { mod = m } icerik: {
            VStack(spacing: 2) {
                Image(systemName: acik ? m.simge : "lock.fill").metin(15, yazi).frame(height: 18)
                Text(m.ad).metin(12, yazi, .heavy, satir: 2).multilineTextAlignment(.center).frame(height: 30)
            }.padding(.horizontal, 5).frame(maxWidth: .infinity).frame(height: 58)
        }.accessibilityLabel(acik ? m.ad : "\(m.ad), kilitli").accessibilityAddTraits(s ? .isSelected : [])
    }
}

private struct ModBilgi: View {
    let mod: Mod
    @Environment(Depo.self) private var depo
    private var yazi: String {
        let p = depo.p, r = p.rekor[mod.rawValue] ?? 0
        if !p.acik(mod) { return "\(mod.kilit) bölge bitirince açılır. Şu an: \(p.bitenBolge)/\(mod.kilit)" }
        switch mod {
        case .sefer: return mod.aciklama
        case .gunluk:
            let k = depo.gunun.kural, seri = p.gunluk.seri > 0 ? " Serin: \(p.gunluk.seri) gün." : ""
            return (k.map { "\($0.ad): \($0.aciklama)" } ?? mod.aciklama) + seri
        default: return mod.aciklama + (r > 0 ? " Rekorun: \(mSayi(r))" : "")
        }
    }
    var body: some View { Text(yazi).metin(13, MR.krem, .bold, satir: 2).multilineTextAlignment(.center).shadow(color: .black, radius: 2).frame(maxWidth: .infinity).frame(height: 34) }
}

private struct OynaDugmesi: View {
    let mod: Mod
    @Environment(Depo.self) private var depo
    @Environment(MenuDurum.self) private var durum
    @Environment(\.accessibilityReduceMotion) private var sade
    @State private var nefes = false
    private var devam: YarimKosu? { depo.yarim?.ayar.mod == mod ? depo.yarim : nil }
    private var acik: Bool { depo.p.acik(mod) }
    private var alt: String? {
        if !acik { return nil }
        if let devam { return devam.bolge.ad }
        return mod == .gunluk && depo.p.gunluk.gun == Depo.gun() ? "Bugünkü en iyin: \(mSayi(depo.p.gunluk.enIyi))" : nil
    }
    var body: some View {
        HStack(spacing: 8) {
            MDugme(renk: acik ? MR.altin : MR.tas, kose: 16, derin: 6, ses: acik ? .dugme : .hata, eylem: oyna) { yuz }
                .scaleEffect(nefes ? 1.018 : 1).animation(sade ? nil : .easeInOut(duration: 0.95).repeatForever(autoreverses: true), value: nefes)
            if devam != nil {
                MDugme(renk: MR.tas, kose: 14, derin: 6) { if mod == .sefer { depo.sayfa = .sefer } else { depo.baslat(mod, .kumul, durum) } } icerik: { Text(mod == .sefer ? "Yeni\nsefer" : "Yeni\nkoşu").metin(15, satir: 2).multilineTextAlignment(.center).frame(width: 72, height: 62) }
            }
        }.onAppear { if !sade { nefes = true } }
    }
    private var yuz: some View {
        let r = acik ? MR.murekkep : MR.krem
        return HStack(spacing: 10) {
            Image(systemName: acik ? "play.fill" : "lock.fill").metin(24, r)
            VStack(spacing: 0) {
                Text(!acik ? "KİLİTLİ" : devam != nil ? "DEVAM ET" : "OYNA").metin(alt == nil ? 30 : 24, r)
                if let alt { Text(alt).metin(14, r, .heavy) }
            }
        }.padding(.horizontal, 12).frame(maxWidth: .infinity).frame(height: 62)
    }
    private func oyna() {
        guard acik else { Titresim.hata(); return }
        if devam != nil { depo.surdurSefer() }
        else if mod != .sefer { depo.baslat(mod, .kumul, durum) }
        else if depo.p.bitenBolge == 0 { depo.baslat(.sefer, .kumul, durum) } // ilk koşu: haritada oyalama yok
        else { depo.sayfa = .sefer }
    }
}

private struct GorevOzeti: View {
    @Environment(Depo.self) private var depo
    var body: some View {
        Button { Ses.ortak.cal(.dugme); depo.sayfa = .gorevler } label: {
            VStack(spacing: 5) { ForEach(depo.p.gorevler.prefix(3)) { satir($0) } }.pano(ic: 10)
        }.buttonStyle(MCokStil()).accessibilityHint("Görevleri açar")
    }
    private func satir(_ g: Gorev) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 8) {
                Text(g.ad).metin(13, MR.krem, .bold)
                Spacer(minLength: 4)
                Text("\(min(g.ilerleme, g.hedef))/\(g.hedef)").metin(12, MR.altin, .heavy).monospacedDigit().layoutPriority(1)
            }
            MCubuk(oran: Double(g.ilerleme) / Double(max(g.hedef, 1)), boy: 4)
        }
    }
}
