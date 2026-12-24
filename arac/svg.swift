// Resim → SVG. onizle.sh bunu ajanın dosyasıyla derler; <<IFADE>> yerine [Resim] ya da Zemin ifadesi gelir.
import Foundation
let T = Double(CommandLine.arguments[1])!, cikti = CommandLine.arguments[2], arka = CommandLine.arguments[3], olcek = Double(CommandLine.arguments[4])!
func s(_ x: Double) -> String { String(format: "%.2f", x) }
var tanim = "", no = 0
func rgb(_ r0: Renk) -> String { let r = r0.ayirt; return "rgb(\(Int(kis(r.r, 0, 1) * 255)),\(Int(kis(r.g, 0, 1) * 255)),\(Int(kis(r.b, 0, 1) * 255)))" }
func dur(_ l: [(Double, Renk)]) -> String { l.map { "<stop offset=\"\($0.0)\" stop-color=\"\(rgb($0.1))\" stop-opacity=\"\($0.1.a)\"/>" }.joined() }
func yol(_ y: Yol) -> String { y.adimlar.map { switch $0 { case .git(let p): return "M\(s(p.x)) \(s(p.y))"; case .cizgi(let p): return "L\(s(p.x)) \(s(p.y))"; case .kubik(let a, let b, let c): return "C\(s(a.x)) \(s(a.y)) \(s(b.x)) \(s(b.y)) \(s(c.x)) \(s(c.y))"; case .kapat: return "Z" } }.joined() }
func katman(_ k: Katman) -> String {
    var o = "", d = "none"; no += 1
    switch k.dolgu {
    case .duz(let r)?: d = "\(rgb(r))\" fill-opacity=\"\(r.a)"
    case .dogrusal(let a, let b, let l)?: tanim += "<linearGradient id=\"g\(no)\" gradientUnits=\"userSpaceOnUse\" x1=\"\(a.x)\" y1=\"\(a.y)\" x2=\"\(b.x)\" y2=\"\(b.y)\">\(dur(l))</linearGradient>"; d = "url(#g\(no))"
    case .radyal(let m, let r, let l)?: tanim += "<radialGradient id=\"g\(no)\" gradientUnits=\"userSpaceOnUse\" cx=\"\(m.x)\" cy=\"\(m.y)\" r=\"\(r)\">\(dur(l))</radialGradient>"; d = "url(#g\(no))"
    case nil: break }
    var c = ""; if let z = k.cizgi { c = " stroke=\"\(rgb(z))\" stroke-opacity=\"\(z.a)\" stroke-width=\"\(k.kalinlik)\" stroke-linejoin=\"round\" stroke-linecap=\"round\"" }
    let p = yol(k.yol)
    if let (r, b) = k.isima { tanim += "<filter id=\"f\(no)\" x=\"-100%\" y=\"-100%\" width=\"300%\" height=\"300%\"><feGaussianBlur stdDeviation=\"\(b / 2)\"/></filter>"
        o += "<path d=\"\(p)\" fill=\"\(k.dolgu == nil ? "none" : rgb(r))\" \(k.cizgi != nil ? "stroke=\"\(rgb(r))\" stroke-width=\"\(k.kalinlik)\"" : "") opacity=\"\(r.a * k.opaklik)\" filter=\"url(#f\(no))\"/>" }
    if let (y, b) = k.yazi { return "<text text-anchor=\"middle\" dy=\"\(b * 0.35)\" font-size=\"\(b)\" font-weight=\"900\" font-family=\"sans-serif\" paint-order=\"stroke\" fill=\"\(d)\"\(c)>\(y)</text>" }
    return o + "<path d=\"\(p)\" fill=\"\(d)\"\(c) opacity=\"\(k.opaklik)\"/>"
}
func parca(_ p: Parca, _ t: Double) -> String {
    var x = p.konum, a = 0.0, sx = 1.0, sy = 1.0, op = 1.0
    func d(_ h: Double, _ f: Double) -> Double { sin((t * h + f) * 2 * .pi) }
    for h in p.hareket { switch h { case .sallan(let g, let z, let f): a += g * d(z, f); case .cirpX(let o, let z, let f): sx *= 1 - o * (0.5 + 0.5 * d(z, f)); case .cirpY(let o, let z, let f): sy *= 1 - o * (0.5 + 0.5 * d(z, f)); case .nefes(let o, let z, let f): let q = 1 + o * d(z, f); sx *= q; sy *= q; case .don(let g): a += g * t; case .kay(let dx, let dy, let z, let f): x += V(dx, dy) * d(z, f); case .yanip(let l, let z, let f): op *= l + (1 - l) * (0.5 + 0.5 * d(z, f)) } }
    return "<g transform=\"translate(\(s(x.x)) \(s(x.y))) rotate(\(s(a))) scale(\(s(sx)) \(s(sy)))\" opacity=\"\(op)\"\(p.isik ? " style=\"mix-blend-mode:plus-lighter\"" : "")>\(p.katmanlar.map(katman).joined())</g>"
}
func ciz(_ r: Resim, _ t: Double) -> String { r.parcalar.map { parca($0, t) }.joined() }
