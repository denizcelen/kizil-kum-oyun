// Resim listesi ya da Zemin → tek sayfa. svg.swift'in ardına eklenir.
let ifade: Any = <<IFADE>>
var govde = "", en = 0.0, boy = 0.0
if let z = ifade as? Zemin { // 375x667 ekran: döşeme + süsler + rüzgâr
    en = 375; boy = 667
    for k in 0..<2 { govde += "<g transform=\"translate(187.5 \(375.0 + Double(k) * 750 - 400))\">\(ciz(z.doseme, T))</g>" }
    var zr = Zar(5); for i in 0..<Int(z.sus) { govde += "<g transform=\"translate(\(s(zr.ara(10, 365))) \(s((Double(i) + zr.bir()) * 667 / z.sus))) rotate(\(s(zr.ara(-25, 25))))\">\(ciz(z.susler[i % z.susler.count], T))</g>" }
    govde += "<g transform=\"translate(187.5 200)\">\(ciz(z.ruzgar, T))</g>"
} else if let l = ifade as? [Resim] {
    let g = l.map { r -> (Double, Double) in let (a, b) = r.sinir; return (max(-a.x, b.x) * 2 + 8, max(-a.y, b.y) * 2 + 20) }
    let sutun = max(1, Int((Double(l.count) * 1.4).squareRoot().rounded(.up)))
    var i = 0; while i < l.count { let sat = i..<min(i + sutun, l.count), h = sat.map { g[$0].1 }.max()!; var x = 0.0
        for j in sat { govde += "<g transform=\"translate(\(x + g[j].0 / 2) \(boy + h / 2 - 5))\">\(ciz(l[j], T))</g><text x=\"\(x + g[j].0 / 2)\" y=\"\(boy + h - 3)\" font-size=\"7\" text-anchor=\"middle\" fill=\"#888\">\(l[j].ad) \(Int(g[j].0 - 8))×\(Int(g[j].1 - 20))</text>"; x += g[j].0 }
        en = max(en, x); boy += h; i += sutun }
}
try! "<html><body style=\"margin:0;background:\(arka)\"><svg xmlns=\"http://www.w3.org/2000/svg\" width=\"\(en * olcek)\" height=\"\(boy * olcek)\" viewBox=\"0 0 \(en) \(boy)\"><defs>\(tanim)</defs>\(govde)</svg></body></html>".write(toFile: cikti, atomically: true, encoding: .utf8)
