import SwiftUI
import SpriteKit

@main
struct KizilKumApp: App {
    @State private var depo = Depo()
    @Environment(\.scenePhase) private var evre
    init() { Ses.ortak.basla(); Task.detached(priority: .userInitiated) { Dokular.ortak.hazirla() } }
    var body: some Scene {
        WindowGroup {
            Kok().environment(depo).preferredColorScheme(.dark).statusBarHidden().persistentSystemOverlays(.hidden).dynamicTypeSize(.large)
                .onAppear { uygula(); Ses.ortak.muzik(.menu)
                    #if targetEnvironment(simulator)
                    Deneme.kur(depo)
                    #endif
                }
                .onChange(of: depo.p.ayar) { _, _ in uygula() }
        }
        .onChange(of: evre) { _, y in if y != .active { depo.duraklat(); depo.yarimSakla(); depo.kaydet() } }
    }
    private func uygula() { Ses.ortak.ayarla(depo.p.ayar); Titresim.acik = depo.p.ayar.titresim }
}

struct Kok: View {
    @Environment(Depo.self) private var depo
    var body: some View {
        GeometryReader { g in
            let u = g.safeAreaInsets, en = g.size.width + u.leading + u.trailing, boy = g.size.height + u.top + u.bottom, k = Ekran.en / max(en, 1)
            ZStack {
                Color.black
                if depo.sayfa == .oyun, let o = depo.oyun { OyunGor(oyun: o, ust: u.top * k, alt: u.bottom * k, pencere: depo.pencere, kartNo: depo.kartNo).id(ObjectIdentifier(o)); OyunPencereleri().padding(.top, u.top).padding(.bottom, u.bottom) }
                else { MenuKok().padding(.top, u.top).padding(.bottom, u.bottom) }
            }
            .frame(width: en, height: boy).ignoresSafeArea()
            .onAppear { Ekran.boy = max(boy * k, 600) }
        }
    }
}

/// SpriteKit görünümü
struct OyunGor: UIViewRepresentable {
    let oyun: Oyun, ust: Double, alt: Double, pencere: Depo.Pencere, kartNo: Int
    @Environment(Depo.self) private var depo
    func makeUIView(context: Context) -> SKView {
        let v = SKView(); v.ignoresSiblingOrder = true; v.preferredFramesPerSecond = 60; v.isAsynchronous = true; v.backgroundColor = .black
        #if targetEnvironment(simulator)
        v.showsFPS = CommandLine.arguments.contains("-fps"); v.showsDrawCount = v.showsFPS; v.showsNodeCount = v.showsFPS
        #endif
        let s = Sahne(depo, oyun, ust: ust, alt: alt); v.presentScene(s)
        #if targetEnvironment(simulator)
        if CommandLine.arguments.contains("-bot") { s.bot = Bot(oyun, 0.85, 4) }
        #endif
        return v
    }
    func updateUIView(_ v: SKView, context: Context) { (v.scene as? Sahne)?.uyandir() }
}
