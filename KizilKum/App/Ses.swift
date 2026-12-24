import AVFoundation
import UIKit

/// Bütün sesler telefonda üretilir (Sentez). Ses hattı bir kez kurulur, müzik üç katman olarak birlikte döner.
final class Ses: @unchecked Sendable {
    static let ortak = Ses()
    private let motor = AVAudioEngine(), efektler = AVAudioMixerNode(), muzikler = AVAudioMixerNode(), kuyruk = DispatchQueue(label: "ses", qos: .userInitiated)
    private var calarlar: [AVAudioPlayerNode] = [], sira = 0, kat: [AVAudioPlayerNode] = []
    private let mono = AVAudioFormat(standardFormatWithSampleRate: Sentez.hiz, channels: 1)!, stereo = AVAudioFormat(standardFormatWithSampleRate: Sentez.hiz, channels: 2)!
    private var tampon: [String: [AVAudioPCMBuffer]] = [:], sonCalma: [String: Double] = [:], simdiki: Muzik?, istenen: Muzik?, hedefKat: [Float] = [1, 0, 0], kisik = false, zincir = 0, zincirZaman = 0.0
    /// Müzik hazırlığı: üretilmiş parçalar, bellekte tutulacaklar, şu an üretilenler, üretimi bitince çalacak olan
    private let uretim = DispatchQueue(label: "muzik-uretim", qos: .utility)
    private var hazirMuzik: [Muzik: [AVAudioPCMBuffer]] = [:], tutulan: [Muzik] = [], uretilen: Set<Muzik> = [], bekleyenMuzik: Muzik?, istekZamani = 0.0
    private var sesSeviye: Float = 0.8, muzikSeviye: Float = 0.6, calisiyor = false

    func basla() {
        kuyruk.async { [self] in
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers); try? AVAudioSession.sharedInstance().setActive(true)
            motor.attach(efektler); motor.attach(muzikler); motor.connect(efektler, to: motor.mainMixerNode, format: stereo); motor.connect(muzikler, to: motor.mainMixerNode, format: stereo)
            for _ in 0..<18 { let c = AVAudioPlayerNode(); motor.attach(c); motor.connect(c, to: efektler, format: mono); calarlar.append(c) }
            for _ in 0..<3 { let c = AVAudioPlayerNode(); motor.attach(c); motor.connect(c, to: muzikler, format: stereo); kat.append(c) }
            seviye(); ac()
            for b in [AVAudioSession.interruptionNotification, .AVAudioEngineConfigurationChange, UIApplication.didBecomeActiveNotification] { NotificationCenter.default.addObserver(forName: b, object: nil, queue: nil) { [weak self] _ in self?.kuyruk.asyncAfter(deadline: .now() + 0.2) { self?.ac() } } }
            NotificationCenter.default.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification, object: nil, queue: nil) { [weak self] _ in self?.kuyruk.async { if let s = self { s.hazirMuzik = s.hazirMuzik.filter { $0.key == s.istenen } } } }
            for s in SesTuru.allCases { hazirla(s.rawValue, Sentez.ses(s)) }
            for s in Silah.allCases { for e in [false, true] { hazirla("a.\(s.rawValue).\(e)", Sentez.atis(s, evrim: e)) } }
            // Cevher toplarken yükselen beş sesli dizi
            let c = Sentez.ses(.cevher); tampon["cevher"] = [1.0, 1.122, 1.26, 1.498, 1.682, 2.0, 2.245].map { doldur(Self.hizla(c, $0)) }
        }
    }
    private func ac() { if !motor.isRunning { try? AVAudioSession.sharedInstance().setActive(true); motor.prepare(); do { try motor.start(); calisiyor = true; let m = simdiki; simdiki = nil; if let m { muzikCal(m) } } catch { calisiyor = false } } }
    private func hazirla(_ ad: String, _ v: [Float]) { tampon[ad] = [1.0, 0.94, 1.06].map { doldur($0 == 1 ? v : Self.hizla(v, $0)) } }
    private static func hizla(_ v: [Float], _ h: Double) -> [Float] { let n = max(Int(Double(v.count) / h), 1); return (0..<n).map { let x = Double($0) * h, i = Int(x); guard i + 1 < v.count else { return 0 }; let f = Float(x - Double(i)); return v[i] * (1 - f) + v[i + 1] * f } }
    private func doldur(_ v: [Float]) -> AVAudioPCMBuffer { let b = AVAudioPCMBuffer(pcmFormat: mono, frameCapacity: AVAudioFrameCount(max(v.count, 1)))!; b.frameLength = AVAudioFrameCount(v.count); v.withUnsafeBufferPointer { if let a = $0.baseAddress { b.floatChannelData![0].update(from: a, count: v.count) } }; return b }

    private func oynat(_ ad: String, _ g: Float, enAz: Double, _ no: Int? = nil) {
        kuyruk.async { [self] in
            guard calisiyor, motor.isRunning, sesSeviye > 0.01, let l = tampon[ad] else { return }
            let t = CACurrentMediaTime(); guard t - (sonCalma[ad] ?? 0) >= enAz else { return }; sonCalma[ad] = t
            let c = calarlar[sira]; sira = (sira + 1) % calarlar.count; c.stop(); c.volume = g; c.scheduleBuffer(l[no.map { min($0, l.count - 1) } ?? Int.random(in: 0..<l.count)]); c.play()
        }
    }
    func cal(_ s: SesTuru) {
        switch s {
        case .cevher: let t = CACurrentMediaTime(); zincir = t - zincirZaman < 0.6 ? zincir + 1 : 0; zincirZaman = t; oynat("cevher", 0.34, enAz: 0.045, zincir % 7)
        case .vurus: oynat(s.rawValue, 0.16, enAz: 0.05)
        case .vurusAgir: oynat(s.rawValue, 0.36, enAz: 0.09)
        case .vurusZirh, .altin: oynat(s.rawValue, 0.32, enAz: 0.06)
        case .patlamaKucuk: oynat(s.rawValue, 0.46, enAz: 0.05)
        case .patlamaBuyuk, .hurma, .tukur, .buz, .lazer, .lazerHazir, .sayac: oynat(s.rawValue, 0.55, enAz: 0.09)
        default: oynat(s.rawValue, 0.85, enAz: 0.08)
        }
    }
    func atis(_ s: Silah, _ e: Bool) { oynat("a.\(s.rawValue).\(e)", [.gunes, .alev, .serap, .sahin].contains(s) ? 0.13 : 0.24, enAz: s == .alev ? 0.12 : 0.06) }

    func ayarla(_ a: Ayar) { kuyruk.async { [self] in sesSeviye = Float(a.ses); muzikSeviye = Float(a.muzik); seviye() } }
    private func seviye() { efektler.outputVolume = sesSeviye; muzikler.outputVolume = muzikSeviye * (kisik ? 0.35 : 0.8) }
    /// Pencere açıkken müzik geri çekilir
    func kis(_ x: Bool) { kuyruk.async { [self] in kisik = x; seviye() } }
    func gerilim(_ g: Double) {
        let h: [Float] = [1, Float(kis01(g * 3 + 0.25)), Float(kis01((g - 0.45) * 2.2))]; guard zip(h, hedefKat).contains(where: { abs($0 - $1) > 0.02 }) else { return }
        for i in 0..<3 { hedefKat[i] += (h[i] - hedefKat[i]) * 0.06 }; let v = hedefKat; kuyruk.async { [self] in for (c, x) in zip(kat, v) { c.volume = x } }
    }
    private func kis01(_ x: Double) -> Double { min(max(x, 0), 1) }
    func muzik(_ m: Muzik) {
        let t = CACurrentMediaTime()
        kuyruk.async { [self] in istenen = m; if simdiki != m { istekZamani = t }; if m == .menu { hedefKat = [1, 0.7, 0] }; if !tutulan.contains(m) { tut([m]) }; if simdiki != m { muzikCal(m) } }
    }
    /// Birazdan çalacak parçaları oynarken düşük öncelikle üretir; listede olmayanlar bellekten atılır (parça başına ~57 MB)
    func muzikHazirla(_ l: [Muzik]) {
        if Olcum.eski { return }
        kuyruk.async { [self] in tut(l); guard muzikSeviye > 0 else { return }; for m in l where hazirMuzik[m] == nil && bekleyenMuzik != m { uret(m, acil: false) } }
    }
    private func tut(_ l: [Muzik]) { tutulan = l; hazirMuzik = hazirMuzik.filter { l.contains($0.key) } }
    private func muzikCal(_ m: Muzik) {
        guard calisiyor, muzikSeviye > 0 || simdiki == nil else { simdiki = m; return }
        simdiki = m; bekleyenMuzik = m
        if let l = hazirMuzik[m] { baslat(m, l) } else { uret(m, acil: true) }
    }
    /// Üretim ses sırasının dışında yapılır: efektler takılmasın
    private func uret(_ m: Muzik, acil: Bool) {
        (acil ? DispatchQueue.global(qos: .userInitiated) : uretim).async { [self] in
            guard kuyruk.sync(execute: { hazirMuzik[m] == nil && (acil || tutulan.contains(m)) && uretilen.insert(m).inserted }) else { return }
            Olcum.olay(m.rawValue + "+"); defer { Olcum.olay(m.rawValue + "-") }
            let l = (0..<3).map { k -> AVAudioPCMBuffer in let (a, b) = Sentez.muzik(m, katman: k), t = AVAudioPCMBuffer(pcmFormat: stereo, frameCapacity: AVAudioFrameCount(a.count))!; t.frameLength = AVAudioFrameCount(a.count); a.withUnsafeBufferPointer { t.floatChannelData![0].update(from: $0.baseAddress!, count: a.count) }; b.withUnsafeBufferPointer { t.floatChannelData![1].update(from: $0.baseAddress!, count: a.count) }; return t }
            kuyruk.async { [self] in uretilen.remove(m); if tutulan.contains(m), !Olcum.eski { hazirMuzik[m] = l }; if bekleyenMuzik == m { baslat(m, l) } }
        }
    }
    private func baslat(_ m: Muzik, _ l: [AVAudioPCMBuffer]) {
        guard istenen == m, motor.isRunning else { return }
        bekleyenMuzik = nil; Olcum.muzik(m.rawValue, CACurrentMediaTime() - istekZamani)
        for c in kat { c.stop() }; for (i, c) in kat.enumerated() { c.volume = hedefKat[i]; c.scheduleBuffer(l[i], at: nil, options: .loops) }
        let z = AVAudioTime(hostTime: mach_absolute_time() + AVAudioTime.hostTime(forSeconds: 0.08)); for c in kat { c.play(at: z) }
    }
}

@MainActor enum Titresim {
    static var acik = true
    private static let h = UIImpactFeedbackGenerator(style: .light), o = UIImpactFeedbackGenerator(style: .medium), a = UIImpactFeedbackGenerator(style: .heavy), b = UINotificationFeedbackGenerator()
    static func hafif() { if acik { h.impactOccurred() } }
    static func orta() { if acik { o.impactOccurred() } }
    static func agir() { if acik { a.impactOccurred() } }
    static func basari() { if acik { b.notificationOccurred(.success) } }
    static func hata() { if acik { b.notificationOccurred(.error) } }
}
