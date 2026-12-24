import SwiftUI

// Menülerin ortak taş/bronz dili. Adlar M ile başlar (oyun koduyla çakışmasın).

enum MR {
    static let gece = Renk(0x1B1020), kumGece = Renk(0x3A1C22), altin = Renk(0xFFC93C), turkuaz = Renk(0x2FC7C9), kizil = Renk(0xE4502E), koyuKizil = Renk(0xB93A1C)
    static let tas = Renk(0x6B4A40), bronz = Renk(0xB67B45), krem = Renk(0xFFF1D6), soluk = Renk(0xDCC4A8), murekkep = Renk(0x2E1208)
}

private let trYer = Locale(identifier: "tr_TR")
func mSayi(_ n: Int) -> String { n.formatted(.number.locale(trYer)) }
func mSure(_ sn: Int) -> String { String(format: "%d:%02d", sn / 60, sn % 60) }
func mBekle(_ sn: Double) async { try? await Task.sleep(for: .milliseconds(Int(sn * 1000))) }

extension View {
    /// Oyunun tek yazı biçimi: yuvarlak, kalın, sığmazsa küçülür
    func metin(_ boy: CGFloat, _ renk: Renk = MR.krem, _ kalin: Font.Weight = .black, satir: Int = 1) -> some View {
        font(.system(size: boy, weight: kalin, design: .rounded)).foregroundStyle(renk.su).lineLimit(satir).minimumScaleFactor(0.65)
    }
    func pano(_ renk: Renk = MR.bronz, ic: CGFloat = 12) -> some View { padding(ic).frame(maxWidth: .infinity).background(MPano(renk: renk)) }
}

// MARK: menünün geçici durumu

struct MOnay { var baslik: String, metin: String, evet: String, yap: () -> Void }

@MainActor @Observable final class MenuDurum {
    var onay: MOnay?
    var defter: DefterGirdi?
}

extension Depo {
    private static let anahtar = "sonBolge"
    /// "Tekrar" için: son oynanan bölge (sonuç özeti bölgeyi taşımıyor)
    var sonBolge: Bolge {
        get { Bolge(rawValue: UserDefaults.standard.string(forKey: Self.anahtar) ?? "") ?? .kumul }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: Self.anahtar) }
    }
    /// Yarım koşu varsa önce sorar, sonra başlatır
    func baslat(_ mod: Mod, _ bolge: Bolge = .kumul, _ durum: MenuDurum) {
        let yap = { [self] in sonBolge = bolge; basla(mod, bolge: bolge) }
        guard let y = yarim else { yap(); return }
        let sefer = y.ayar.mod == .sefer
        durum.onay = MOnay(baslik: sefer ? "Yarım seferin var" : "Yarım koşun var", metin: sefer ? "\(y.bolge.ad) bölgesinde bekleyen seferin silinir." : "\(y.ayar.mod.ad): \(y.bolge.ad) bölgesinde bekleyen koşun silinir.", evet: "Yeni koşu başlat", yap: yap)
    }
    func surdurSefer() { if let y = yarim { sonBolge = y.bolge }; devamEt() }
    @discardableResult func harca(_ islem: (inout Profil) -> Bool) -> Bool {
        var y = p
        let oldu = islem(&y)
        if oldu { p = y; Ses.ortak.cal(.satinAl); Titresim.basari() } else { Ses.ortak.cal(.hata); Titresim.hata() }
        return oldu
    }
    var devYenildi: (Boss) -> Bool { let s = p.say; return { (s["b." + $0.rawValue] ?? 0) > 0 } }
    var hangardaVar: Bool {
        let a = p.altin
        if Gemi.allCases.contains(where: { !p.gemiler.contains($0) && $0.fiyat <= a }) { return true }
        return p.acikSilahlar.contains { p.ustalik($0) < 5 && Profil.ustalikFiyat(p.ustalik($0)) <= a }
    }
    var atolyedeVar: Bool { Gelistirme.allCases.contains { p.seviye($0) < $0.enCok && $0.fiyat(p.seviye($0)) <= p.altin } }
}

// MARK: levha

/// Köşeleri kesik eski çöl levhası
struct KesikKose: InsettableShape {
    var kose: CGFloat = 12
    var ic: CGFloat = 0
    func inset(by a: CGFloat) -> KesikKose { KesikKose(kose: kose, ic: ic + a) }
    func path(in alan: CGRect) -> Path {
        let r = alan.insetBy(dx: ic, dy: ic)
        guard r.width > 2, r.height > 2 else { return Path() }
        let k = max(min(kose - ic * 0.5, min(r.width, r.height) / 3), 1)
        let n: [CGPoint] = [
            CGPoint(x: r.minX + k, y: r.minY), CGPoint(x: r.maxX - k, y: r.minY), CGPoint(x: r.maxX, y: r.minY + k), CGPoint(x: r.maxX, y: r.maxY - k),
            CGPoint(x: r.maxX - k, y: r.maxY), CGPoint(x: r.minX + k, y: r.maxY), CGPoint(x: r.minX, y: r.maxY - k), CGPoint(x: r.minX, y: r.minY + k)]
        var p = Path()
        p.move(to: CGPoint(x: (n[7].x + n[0].x) / 2, y: (n[7].y + n[0].y) / 2))
        for i in 0..<8 { p.addArc(tangent1End: n[i], tangent2End: n[(i + 1) % 8], radius: k * 0.6) }
        p.closeSubpath()
        return p
    }
}

/// Kabartma düğme yüzü: alttaki kalın kenar + ışığı üstten alan yüz
struct MLevha: View {
    var renk = MR.tas
    var kose: CGFloat = 12
    var derin: CGFloat = 5
    var basili = false
    private var yuz: LinearGradient { LinearGradient(colors: [renk.acik(0.28).su, renk.su, renk.koyu(0.22).su], startPoint: .top, endPoint: .bottom) }
    private var kenar: LinearGradient { LinearGradient(colors: [Color.white.opacity(0.65), Color.white.opacity(0.12), Color.black.opacity(0.25)], startPoint: .top, endPoint: .bottom) }
    var body: some View {
        ZStack {
            KesikKose(kose: kose).fill(renk.koyu(0.62).su).offset(y: basili ? 0 : derin)
            KesikKose(kose: kose).fill(yuz)
            KesikKose(kose: kose).strokeBorder(renk.koyu(0.7).su, lineWidth: 1.5)
            KesikKose(kose: kose).inset(by: 2).strokeBorder(kenar, lineWidth: 1.5)
        }
    }
}

struct MPano: View {
    var renk = MR.bronz
    var kose: CGFloat = 14
    var body: some View {
        ZStack {
            KesikKose(kose: kose).fill(LinearGradient(colors: [Renk(0x44283A).su, Renk(0x27141F).su], startPoint: .top, endPoint: .bottom))
            KesikKose(kose: kose).strokeBorder(renk.koyu(0.15).su, lineWidth: 2)
            KesikKose(kose: kose).inset(by: 4).strokeBorder(renk.su.opacity(0.22), lineWidth: 1)
        }.shadow(color: .black.opacity(0.35), radius: 5, y: 3)
    }
}

struct MLevhaStil: ButtonStyle {
    var renk = MR.tas
    var kose: CGFloat = 12
    var derin: CGFloat = 5
    func makeBody(configuration c: Configuration) -> some View {
        c.label.contentShape(Rectangle())
            .background(MLevha(renk: renk, kose: kose, derin: derin, basili: c.isPressed))
            .offset(y: c.isPressed ? derin : 0)
            .padding(.bottom, derin)
            .animation(.spring(response: 0.18, dampingFraction: 0.65), value: c.isPressed)
            .onChange(of: c.isPressed) { _, b in if b { Titresim.hafif() } }
    }
}

/// Levhası olmayan (kart, satır) düğmeler: basınca küçülür
struct MCokStil: ButtonStyle {
    func makeBody(configuration c: Configuration) -> some View {
        c.label.contentShape(Rectangle()).scaleEffect(c.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: c.isPressed)
            .onChange(of: c.isPressed) { _, b in if b { Titresim.hafif() } }
    }
}

struct MDugme<I: View>: View {
    var renk = MR.tas
    var kose: CGFloat = 12
    var derin: CGFloat = 5
    /// nil: sesi eylem kendisi çalar
    var ses: SesTuru? = .dugme
    let eylem: () -> Void
    @ViewBuilder let icerik: () -> I
    var body: some View {
        Button { if let ses { Ses.ortak.cal(ses) }; eylem() } label: { icerik() }
            .buttonStyle(MLevhaStil(renk: renk, kose: kose, derin: derin))
    }
}

/// Tek satır yazılı, tam genişlik düğme
struct MYaziDugme: View {
    let yazi: String
    var simge: String?
    var renk = MR.tas
    var boy: CGFloat = 52
    var punto: CGFloat = 18
    var ses: SesTuru? = .dugme
    let eylem: () -> Void
    private var murekkep: Renk { renk == MR.altin || renk == MR.turkuaz ? MR.murekkep : MR.krem }
    var body: some View {
        MDugme(renk: renk, ses: ses, eylem: eylem) {
            HStack(spacing: 8) {
                if let simge { Image(systemName: simge).metin(punto - 1, murekkep) }
                Text(yazi).metin(punto, murekkep)
            }.padding(.horizontal, 12).frame(maxWidth: .infinity).frame(height: boy)
        }
    }
}

struct MSimgeDugme: View {
    let simge: String, ad: String
    var renk = MR.tas
    let eylem: () -> Void
    var body: some View {
        MDugme(renk: renk, derin: 4, eylem: eylem) { Image(systemName: simge).metin(19).frame(width: 44, height: 42) }.accessibilityLabel(ad)
    }
}

/// Fiyatlı düğme: paran yetmiyorsa sönük ve titrer
struct MFiyatDugme: View {
    @Environment(Depo.self) private var depo
    let on: String, fiyat: Int
    var boy: CGFloat = 52
    let islem: (inout Profil) -> Bool
    @State private var titre: CGFloat = 0
    private var yeter: Bool { depo.p.altin >= fiyat }
    private var yazi: Renk { yeter ? MR.murekkep : MR.krem }
    var body: some View {
        MDugme(renk: yeter ? MR.altin : MR.tas, ses: nil) {
            if !depo.harca(islem) { withAnimation(.linear(duration: 0.35)) { titre += 1 } }
        } icerik: {
            HStack(spacing: 6) {
                if !on.isEmpty { Text(on).metin(17, yazi) }
                ResimGor(resim: EsyaResim.al(.altin), boy: 22)
                Text(mSayi(fiyat)).metin(17, yazi)
            }.padding(.horizontal, 10).frame(maxWidth: .infinity).frame(height: boy)
        }
        .modifier(MTitre(n: titre))
        .accessibilityLabel("\(on) \(fiyat) altın").accessibilityHint(yeter ? "" : "Altının yetmiyor")
    }
}

struct MTitre: GeometryEffect {
    var n: CGFloat
    var animatableData: CGFloat { get { n } set { n = newValue } }
    func effectValue(size: CGSize) -> ProjectionTransform { ProjectionTransform(CGAffineTransform(translationX: sin(n * .pi * 6) * 6, y: 0)) }
}

// MARK: göstergeler

struct MAltin: View {
    let sayi: Int
    var boy: CGFloat = 16
    var body: some View {
        HStack(spacing: 5) {
            ResimGor(resim: EsyaResim.al(.altin), boy: boy * 1.35)
            Text(mSayi(sayi)).metin(boy, MR.altin).monospacedDigit().contentTransition(.numericText())
        }
        .animation(.snappy, value: sayi)
        .accessibilityElement(children: .ignore).accessibilityLabel("\(sayi) altın")
    }
}

struct MAltinRozet: View {
    let sayi: Int
    var body: some View { MAltin(sayi: sayi).padding(.horizontal, 10).frame(height: 34).background(Capsule().fill(MR.gece.su.opacity(0.75))).overlay(Capsule().strokeBorder(MR.bronz.su.opacity(0.7), lineWidth: 1.5)) }
}

struct MCubuk: View {
    let oran: Double
    var renk = MR.turkuaz
    var boy: CGFloat = 8
    var body: some View {
        GeometryReader { o in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.black.opacity(0.5))
                Capsule().fill(LinearGradient(colors: [renk.acik(0.35).su, renk.su], startPoint: .top, endPoint: .bottom))
                    .frame(width: oran <= 0 ? 0 : max(boy, o.size.width * CGFloat(min(oran, 1))))
            }
        }
        .frame(height: boy).animation(.easeOut(duration: 0.5), value: oran).accessibilityHidden(true)
    }
}

struct MNoktalar: View {
    let dolu: Int, toplam: Int
    var renk = MR.altin
    var boy: CGFloat = 8
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<toplam, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2.5).fill(i < dolu ? renk.su : Color.black.opacity(0.45))
                    .overlay(RoundedRectangle(cornerRadius: 2.5).strokeBorder(Color.white.opacity(i < dolu ? 0.45 : 0.16), lineWidth: 1))
                    .frame(maxWidth: boy * 2).frame(height: boy)
            }
        }.accessibilityElement(children: .ignore).accessibilityLabel("Seviye \(dolu), en çok \(toplam)")
    }
}

struct MYildizlar: View {
    let sayi: Int
    var boy: CGFloat = 14
    var body: some View {
        HStack(spacing: 2) { ForEach(0..<3, id: \.self) { i in Image(systemName: "star.fill").font(.system(size: boy, weight: .black)).foregroundStyle(i < sayi ? MR.altin.su : Color.black.opacity(0.55)) } }
            .shadow(color: .black.opacity(0.6), radius: 1, y: 1)
            .accessibilityElement(children: .ignore).accessibilityLabel("\(sayi) yıldız")
    }
}

/// Akarak artan sayı: değeri withAnimation içinde değiştir
struct MSayan: View, Animatable {
    var deger: Double
    var boy: CGFloat
    var renk = MR.krem
    var animatableData: Double { get { deger } set { deger = newValue } }
    var body: some View { Text(mSayi(Int(deger.rounded()))).metin(boy, renk).monospacedDigit() }
}

/// Mühür damgası: Cehennem seferini bitiren gemi ve silahlarda
struct MMuhur: View {
    var boy: CGFloat = 40
    var body: some View {
        ZStack {
            Image(systemName: "seal.fill").font(.system(size: boy)).foregroundStyle(MR.koyuKizil.su)
            Circle().strokeBorder(MR.altin.su, lineWidth: max(boy * 0.05, 1)).frame(width: boy * 0.7, height: boy * 0.7)
            Image(systemName: "flame.fill").font(.system(size: boy * 0.36, weight: .black)).foregroundStyle(MR.altin.su)
        }.rotationEffect(.degrees(-12)).shadow(color: .black.opacity(0.6), radius: 2, y: 2).accessibilityLabel("Cehennem mührü")
    }
}

struct MMadalyon: View {
    let resim: Resim
    var renk = MR.bronz
    var boy: CGFloat = 64
    var canli = false
    var siluet = false
    var body: some View {
        ZStack {
            KesikKose(kose: boy * 0.22).fill(RadialGradient(colors: [renk.koyu(0.35).su, renk.koyu(0.78).su], center: .center, startRadius: 2, endRadius: boy * 0.7))
            KesikKose(kose: boy * 0.22).strokeBorder(renk.su.opacity(0.85), lineWidth: 2)
            ResimGor(resim: resim, boy: boy * 0.8, canli: canli, siluet: siluet)
        }.frame(width: boy, height: boy)
    }
}

/// Sekme seçici
struct MSecici: View {
    let adlar: [String]
    @Binding var secili: Int
    var body: some View {
        HStack(spacing: 6) {
            ForEach(adlar.indices, id: \.self) { i in
                MDugme(renk: i == secili ? MR.turkuaz : MR.tas, kose: 10, derin: 4) { secili = i } icerik: {
                    Text(adlar[i]).metin(15, i == secili ? MR.murekkep : MR.krem).padding(.horizontal, 4).frame(maxWidth: .infinity).frame(height: 42)
                }.accessibilityAddTraits(i == secili ? .isSelected : [])
            }
        }
    }
}

struct MSayfa<I: View>: View {
    @Environment(Depo.self) private var depo
    let baslik: String
    var altinli = true
    @ViewBuilder let icerik: () -> I
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                MSimgeDugme(simge: "chevron.left", ad: "Geri") { depo.sayfa = .ana }
                Text(baslik).metin(26).shadow(color: .black.opacity(0.6), radius: 2, y: 2).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 4)
                if altinli { MAltinRozet(sayi: depo.p.altin).layoutPriority(1) }
            }
            icerik().frame(maxHeight: .infinity, alignment: .top)
        }.padding(.horizontal, 16).padding(.top, 6)
    }
}

// MARK: pencereler

/// Karartma + ortada pano
struct MPencere<I: View>: View {
    var renk = MR.bronz
    var kapat: (() -> Void)?
    @ViewBuilder let icerik: () -> I
    var body: some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea().onTapGesture { kapat?() }
            icerik().pano(renk, ic: 18).frame(maxWidth: 420).padding(.horizontal, 22)
        }.accessibilityAddTraits(.isModal)
    }
}

struct MOnayKati: View {
    @Bindable var durum: MenuDurum
    var body: some View {
        ZStack {
            if let o = durum.onay {
                MPencere(renk: MR.kizil, kapat: { durum.onay = nil }) {
                    VStack(spacing: 14) {
                        Text(o.baslik).metin(22, satir: 2).multilineTextAlignment(.center)
                        Text(o.metin).metin(15, MR.soluk, .semibold, satir: 5).multilineTextAlignment(.center)
                        MYaziDugme(yazi: "Vazgeç", renk: MR.turkuaz) { durum.onay = nil }
                        MYaziDugme(yazi: o.evet, renk: MR.koyuKizil) { durum.onay = nil; o.yap() }
                    }
                }.transition(.opacity.combined(with: .scale(scale: 0.94)))
            }
        }.animation(.easeOut(duration: 0.18), value: durum.onay != nil)
    }
}

// MARK: canlı çöl

enum MZemin {
    @MainActor static var kasa: [Bolge: UIImage] = [:]
    /// Döşemeyi bir kez görüntüye basar; her karede yalnız kaydırılır
    static func ciz(_ b: Bolge) -> UIImage {
        if let g = Gorsel.ortak.resim("z_" + b.rawValue) { return g.preparingForDisplay() ?? g }
        let r = ZeminResim.al(b).doseme, f = UIGraphicsImageRendererFormat()
        f.scale = 2; f.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: 375, height: 750), format: f).image { i in
            let g = i.cgContext
            g.translateBy(x: 187.5, y: 375)
            for p in r.parcalar {
                let h = Cizici.hal(p, 0)
                g.saveGState(); g.translateBy(x: h.konum.x, y: h.konum.y); g.rotate(by: h.aci); g.scaleBy(x: h.olcek.x, y: h.olcek.y)
                if p.isik { g.setBlendMode(.plusLighter) }
                for k in p.katmanlar { Cizici.ciz(k, g) }
                g.restoreGState()
            }
        }
    }
}

struct MColArkasi: View {
    let bolge: Bolge
    /// Zeminin görünürlüğü (iç sayfalarda sönük)
    var guc = 0.6
    @Environment(\.accessibilityReduceMotion) private var sade
    @State private var goruntu: UIImage?
    var body: some View {
        GeometryReader { o in
            ZStack {
                LinearGradient(colors: [MR.gece.su, MR.kumGece.su], startPoint: .top, endPoint: .bottom)
                if let goruntu {
                    TimelineView(.animation(minimumInterval: 1 / 60, paused: sade)) { z in
                        kare(goruntu, o.size, z.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10000))
                    }.opacity(guc).transition(.opacity)
                }
                LinearGradient(colors: [MR.gece.su.opacity(0.85), MR.gece.su.opacity(0.1), MR.kumGece.su.opacity(0.9)], startPoint: .top, endPoint: .bottom)
            }.frame(width: o.size.width, height: o.size.height)
        }
        .ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
        .animation(.easeInOut(duration: 0.4), value: guc)
        .task(id: bolge) {
            if let g = MZemin.kasa[bolge] { goruntu = g; return }
            let b = bolge, g = await Task.detached(priority: .userInitiated) { MZemin.ciz(b) }.value
            MZemin.kasa[b] = g
            withAnimation(.easeOut(duration: 0.5)) { goruntu = g }
        }
    }
    private func kare(_ g: UIImage, _ s: CGSize, _ t: Double) -> some View {
        let boy = s.width * g.size.height / max(g.size.width, 1), kay = CGFloat((t * 16).truncatingRemainder(dividingBy: Double(max(boy, 1))))
        let adet = Int((s.height / max(boy, 1)).rounded(.up)) + 1
        return ZStack(alignment: .top) {
            VStack(spacing: 0) { ForEach(0..<adet, id: \.self) { _ in Image(uiImage: g).resizable().frame(width: s.width, height: boy) } }.offset(y: kay - boy)
            MKum(t: t).frame(width: s.width, height: s.height)
        }.frame(width: s.width, height: s.height, alignment: .top).clipped()
    }
}

/// Rüzgârda uçuşan kum taneleri
private struct MKum: View {
    let t: Double
    var body: some View {
        Canvas { c, s in
            let en = Double(s.width) + 20, boy = Double(s.height) + 20
            for i in 0..<28 {
                let a = Double(i)
                let hiz: Double = 26 + (a * 37).truncatingRemainder(dividingBy: 50)
                let x: Double = (a * 71 + t * hiz * 0.7).truncatingRemainder(dividingBy: en) - 10
                let y: Double = (a * 113 + t * hiz).truncatingRemainder(dividingBy: boy) - 10 + sin(t + a) * 8
                let b: Double = 1.2 + (a * 0.37).truncatingRemainder(dividingBy: 1.6)
                let kutu = CGRect(x: x, y: y, width: b * 2, height: b)
                c.fill(Path(ellipseIn: kutu), with: .color(MR.krem.su.opacity(0.5)))
            }
        }
    }
}

/// Arkadan vuran dönen ışık huzmeleri
struct MHuzme: View {
    var renk = MR.altin
    var boy: CGFloat = 300
    @Environment(\.accessibilityReduceMotion) private var sade
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: sade)) { z in
            HuzmeSekli().fill(RadialGradient(colors: [renk.su.opacity(0.75), renk.su.opacity(0)], center: .center, startRadius: 4, endRadius: boy / 2))
                .rotationEffect(.degrees(z.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 360) * 12))
        }.frame(width: boy, height: boy).allowsHitTesting(false).accessibilityHidden(true)
    }
}

private struct HuzmeSekli: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let m = CGPoint(x: r.midX, y: r.midY), u = r.width / 2
        for i in 0..<12 {
            let a = Double(i) * .pi / 6
            p.move(to: m)
            p.addLine(to: CGPoint(x: m.x + u * CGFloat(cos(a - 0.12)), y: m.y + u * CGFloat(sin(a - 0.12))))
            p.addLine(to: CGPoint(x: m.x + u * CGFloat(cos(a + 0.12)), y: m.y + u * CGFloat(sin(a + 0.12))))
            p.closeSubpath()
        }
        return p
    }
}

func mResim(_ k: KartSecenek) -> Resim {
    switch k.tur {
    case .silah(let s): return SilahResim.ikon(s, evrim: k.evrim)
    case .pasif(let x): return KartResim.ikon(x)
    case .altin: return EsyaResim.al(.altin)
    case .can: return EsyaResim.al(.matara)
    }
}
