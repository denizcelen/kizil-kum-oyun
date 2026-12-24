import SwiftUI
import UIKit

extension Renk { var ui: UIColor { UIColor(red: r, green: g, blue: b, alpha: a) }; var cg: CGColor { let k = ayirt; return CGColor(colorSpace: Cizici.uzay, components: [k.r, k.g, k.b, k.a])! }; var su: Color { Color(uiColor: ui) } }
extension V { var p: CGPoint { CGPoint(x: x, y: y) } }

/// Vektör Resim → CoreGraphics
enum Cizici {
    static func yol(_ y: Yol) -> CGPath {
        let p = CGMutablePath()
        for a in y.adimlar { switch a { case .git(let v): p.move(to: v.p); case .cizgi(let v): p.addLine(to: v.p); case .kubik(let a, let b, let c): p.addCurve(to: c.p, control1: a.p, control2: b.p); case .kapat: p.closeSubpath() } }
        return p
    }
    static let uzay = CGColorSpaceCreateDeviceRGB()
    /// y aşağı bir bağlama çizer
    static func ciz(_ k: Katman, _ c: CGContext) {
        c.saveGState(); defer { c.restoreGState() }
        c.setAlpha(k.opaklik)
        if let (s, b) = k.yazi { yaz(s, b, k, c); return }
        let p = yol(k.yol)
        c.setLineJoin(.round); c.setLineCap(.round); c.setLineWidth(k.kalinlik)
        if let (r, b) = k.isima { // gölge = bulanık hale
            c.saveGState(); let olcek = c.ctm.a.magnitude; c.setShadow(offset: .zero, blur: b * max(olcek, 1), color: r.cg)
            if k.dolgu != nil { c.addPath(p); c.setFillColor(r.saydam(1).cg); c.fillPath() } else { c.addPath(p); c.setStrokeColor(r.saydam(1).cg); c.strokePath() }
            c.restoreGState()
        }
        func gecis(_ d: [(Double, Renk)]) -> CGGradient? { CGGradient(colorsSpace: uzay, colors: d.map { $0.1.cg } as CFArray, locations: d.map { CGFloat($0.0) }) }
        switch k.dolgu {
        case .duz(let r)?: c.addPath(p); c.setFillColor(r.cg); c.fillPath()
        case .dogrusal(let a, let b, let d)?: if let g = gecis(d) { c.saveGState(); c.addPath(p); c.clip(); c.drawLinearGradient(g, start: a.p, end: b.p, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]); c.restoreGState() }
        case .radyal(let m, let r, let d)?: if let g = gecis(d) { c.saveGState(); c.addPath(p); c.clip(); c.drawRadialGradient(g, startCenter: m.p, startRadius: 0, endCenter: m.p, endRadius: r, options: [.drawsAfterEndLocation]); c.restoreGState() }
        case nil: break
        }
        if let z = k.cizgi, k.kalinlik > 0 { c.addPath(p); c.setStrokeColor(z.cg); c.strokePath() }
    }
    private static func yaz(_ s: String, _ b: Double, _ k: Katman, _ c: CGContext) {
        guard case .duz(let r)? = k.dolgu else { return }
        UIGraphicsPushContext(c); defer { UIGraphicsPopContext() }
        let f = UIFont.systemFont(ofSize: b, weight: .black), a: [NSAttributedString.Key: Any] = [.font: UIFont(descriptor: f.fontDescriptor.withDesign(.rounded) ?? f.fontDescriptor, size: b), .foregroundColor: r.ui, .strokeColor: (k.cizgi ?? .siyah).ui, .strokeWidth: -12]
        let n = NSAttributedString(string: s, attributes: a), o = n.size(); n.draw(at: CGPoint(x: -o.width / 2, y: -o.height / 2))
    }
    /// Katmanları tek görüntüye basar. merkez: menteşenin görüntüdeki oranı (SpriteKit anchorPoint; y yukarı)
    static func goruntu(_ l: [Katman], sinir s: (V, V), olcek: Double) -> (CGImage, CGSize, CGPoint)? {
        let en = max(ceil((s.1.x - s.0.x) * olcek), 1), boy = max(ceil((s.1.y - s.0.y) * olcek), 1)
        guard let c = CGContext(data: nil, width: Int(en), height: Int(boy), bitsPerComponent: 8, bytesPerRow: 0, space: uzay, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.translateBy(x: 0, y: boy); c.scaleBy(x: olcek, y: -olcek); c.translateBy(x: -s.0.x, y: -s.0.y)
        for k in l { ciz(k, c) }
        guard let g = c.makeImage() else { return nil }
        return (g, CGSize(width: en / olcek, height: boy / olcek), CGPoint(x: -s.0.x * olcek / en, y: 1 - (-s.0.y * olcek / boy)))
    }
    /// Parçanın t anındaki dönüşümü
    static func hal(_ p: Parca, _ t: Double) -> (konum: V, aci: Double, olcek: V, opaklik: Double) {
        var x = p.konum, a = 0.0, s = V(1, 1), o = 1.0
        for h in p.hareket {
            switch h {
            case .sallan(let g, let z, let f): a += g * derece * sin((t * z + f) * 2 * .pi)
            case .cirpX(let q, let z, let f): s.x *= 1 - q * (0.5 + 0.5 * sin((t * z + f) * 2 * .pi))
            case .cirpY(let q, let z, let f): s.y *= 1 - q * (0.5 + 0.5 * sin((t * z + f) * 2 * .pi))
            case .nefes(let q, let z, let f): s *= 1 + q * sin((t * z + f) * 2 * .pi)
            case .don(let g): a += g * derece * t
            case .kay(let dx, let dy, let z, let f): x += V(dx, dy) * sin((t * z + f) * 2 * .pi)
            case .yanip(let l, let z, let f): o *= l + (1 - l) * (0.5 + 0.5 * sin((t * z + f) * 2 * .pi))
            }
        }
        return (x, a, s, o)
    }
}

/// Menülerde Resim gösterir. boy: kutunun kenarı (resim sığacak kadar büyür). canli: hareketli.
struct ResimGor: View {
    let resim: Resim
    var boy: CGFloat = 56
    var canli = false
    /// true: siyah siluet (kilitli)
    var siluet = false
    /// Çevresine altın çizgi (yalnız 3D basımda)
    var altin = false
    var body: some View {
        Group {
            if let a = resim.gorsel.flatMap({ Gorsel.ortak.tablo[$0] != nil ? $0 : Gorsel.ortak.tablo[$0.replacingOccurrences(of: "_2", with: "")] != nil ? $0.replacingOccurrences(of: "_2", with: "") : nil }) {
                if canli, !a.hasPrefix("g_"), (Gorsel.ortak.tablo[a]?.kare ?? 1) > 1 { TimelineView(.animation(minimumInterval: 1 / 9)) { z in basim(a, Int(z.date.timeIntervalSinceReferenceDate * 7) % (Gorsel.ortak.tablo[a]?.kare ?? 1)) } }
                else { basim(a, nil) }
            } else if canli { TimelineView(.animation(minimumInterval: 1 / 30)) { z in tuval(z.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1000)) } }
            else { tuval(0.2) }
        }.frame(width: boy, height: boy).accessibilityHidden(true)
    }
    @ViewBuilder private func basim(_ a: String, _ i: Int?) -> some View {
        if let g = Gorsel.ortak.resim(a, i) { 
            Image(uiImage: g).resizable().interpolation(.high).scaledToFit().colorMultiply(siluet ? Color(white: 0.1) : .white)
                .background { if altin, !siluet, let y = Gorsel.ortak.altinResim(a) { Image(uiImage: y.resim).resizable().interpolation(.high).scaleEffect(x: y.buyut.width, y: y.buyut.height) } }
        }
    }
    private func tuval(_ t: Double) -> some View {
        Canvas { c, o in
            let (a, b) = resim.sinir, k = min(o.width / max(b.x - a.x, 1), o.height / max(b.y - a.y, 1))
            c.withCGContext { g in
                g.translateBy(x: o.width / 2, y: o.height / 2); g.scaleBy(x: k, y: k); g.translateBy(x: -(a.x + b.x) / 2, y: -(a.y + b.y) / 2)
                for p in resim.parcalar {
                    let h = Cizici.hal(p, t); g.saveGState(); g.translateBy(x: h.konum.x, y: h.konum.y); g.rotate(by: h.aci); g.scaleBy(x: h.olcek.x, y: h.olcek.y); g.setAlpha(h.opaklik)
                    if p.isik { g.setBlendMode(.plusLighter) }
                    g.beginTransparencyLayer(auxiliaryInfo: nil); for x in p.katmanlar { Cizici.ciz(x, g) }; g.endTransparencyLayer(); g.restoreGState()
                }
                if siluet { g.setBlendMode(.sourceAtop); g.setFillColor(UIColor(white: 0.08, alpha: 0.92).cgColor); g.fill(CGRect(x: a.x - 50, y: a.y - 50, width: b.x - a.x + 100, height: b.y - a.y + 100)) }
            }
        }
    }
}
