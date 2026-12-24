
// Motoru botla oynatıp bir kareyi çizer (Sahne.swift'in kaba kopyası): arac/kare.sh <png> <bölge 0-8> <saniye> [dalga]
let B = Bolge.allCases[Int(ProcessInfo.processInfo.environment["KB"] ?? "0")!], SN = Double(ProcessInfo.processInfo.environment["KS"] ?? "20")!, DLG = Int(ProcessInfo.processInfo.environment["KD"] ?? "0")!
var ayr = KosuAyari(); ayr.bolge = B; ayr.tohum = UInt64(ProcessInfo.processInfo.environment["KT"] ?? "3")!; ayr.acikSilahlar = Silah.allCases; ayr.gemi = Gemi.allCases[(B.sira + 1) % 9]; ayr.silah = ayr.gemi.silah
let oy = Oyun(ayr), bt = Bot(oy, 0.8, 4); if DLG > 0 { oy.dalga = DLG - 1 }
var n0 = 0; while oy.zaman < SN, n0 < 200000 { bt.adim(); oy.adim(1 / 60.0); oy.o.can = oy.o.enCan; oy.silinen = []; n0 += 1; if oy.zaman < SN - 0.02 { oy.olaylar = [] } }
let en = 375.0, boy = 667.0; var govde = ""; let z = ZeminResim.al(B)
func s1(_ x: Double) -> String { String(format: "%.2f", x) }
func dug(_ r: Resim, _ e: V, _ a: Double, _ sx: Double, _ sy: Double, _ op: Double, kat: Int = 0, adim: Double = 0, egim: V = .sifir, golge: Double = 0) {
    let q = "rotate(\(s1(a / derece))) scale(\(s1(sx)) \(s1(sy)))"
    if golge > 0 { govde += "<g filter=\"url(#golge)\" opacity=\"0.32\" transform=\"translate(\(s1(e.x + golge * 0.35)) \(s1(e.y + golge))) rotate(\(s1(a / derece))) scale(\(s1(sx * 0.88)) \(s1(sy * 0.7)))\">\(ciz(r.govde, oy.zaman))</g>" }
    for i in stride(from: kat, to: 0, by: -1) { govde += "<g transform=\"translate(\(s1(e.x)) \(s1(e.y))) \(q) translate(\(s1(-egim.x * 0.1 * Double(i) * min(adim, 1.5))) \(s1(Double(i) * adim)))\">\(ciz(r.govde, 0))</g>" }
    var r = r; let n = Double(max(r.parcalar.count - 1, 1)); for i in r.parcalar.indices { let d = Double(i) / n - 0.35; r.parcalar[i].konum += V(egim.x * d, -egim.y * d) }
    govde += "<g transform=\"translate(\(s1(e.x)) \(s1(e.y))) \(q)\" opacity=\"\(op)\">\(ciz(r, oy.zaman))</g>" }
func koy(_ r: Resim, _ k: V, _ a: Double = 0, _ s: Double = 1, _ op: Double = 1, kat: Int = 0, adim: Double = 1.5, egim: V = .sifir, golge: Double = 0) { let q = Perspektif.k(k.y) * s; dug(r, Perspektif.ekran(k), a, q, q, op, kat: kat, adim: adim, egim: egim, golge: golge * q) }
tanim += "<filter id=\"golge\"><feColorMatrix values=\"0 0 0 0 0.05 0 0 0 0 0.01 0 0 0 0 0.08 0 0 0 1 0\"/><feGaussianBlur stdDeviation=\"1.4\"/></filter>"
let pus = z.isik.karis(B.renk, 0.5).koyu(B == .gece || B == .cam ? 0.55 : 0.15)
let doseme = ciz(z.doseme, 0), dtanim = tanim; tanim = "<filter id=\"golge\"><feColorMatrix values=\"0 0 0 0 0.05 0 0 0 0 0.01 0 0 0 0 0.08 0 0 0 1 0\"/><feGaussianBlur stdDeviation=\"1.4\"/></filter>"
for i in 0..<3 { govde += "<g transform=\"translate(187.5 \(Perspektif.ufuk))\">\(ciz(UfukResim.al(B, z, pus, i), 0))</g>" }
var zr = Zar(UInt64(SN)); let sn = Int(z.sus) + 2
for i in 0..<sn { let (y, k) = Perspektif.zemin(Perspektif.derin / 1.9 + Perspektif.derin * 0.47 * Double(sn - 1 - i) / Double(sn)); let r = z.susler[i % z.susler.count], x = 187.5 + zr.ara(-170, 170) * k; dug(r, V(x, y), 0, k * 0.85, k * 0.72, min(1, (k - 1) * 9), kat: Perspektif.duzSus.contains(r.ad) ? 0 : 7, adim: 2.2, egim: V((x - 187.5) * 0.05, 5)) }
for t in oy.tuzaklar { if t.tur == .cit { koy(TuzakResim.al(.cit), t.konum - t.es, kat: 4, adim: 1.8); koy(TuzakResim.al(.cit), t.konum + t.es, kat: 4, adim: 1.8) } else { koy(t.evre == 1 ? (TuzakResim.ek(t.tur) ?? TuzakResim.al(t.tur)) : TuzakResim.al(t.tur), t.konum, t.tur == .kaya ? t.aci : 0, kat: [.kaya, .sahte, .mayin].contains(t.tur) ? 4 : 0, adim: 1.8) } }
for e in oy.esyalar { koy(EsyaResim.al(e.tur), e.konum) }
for d in oy.dusmanlar { let r = d.boss.map(BossResim.al) ?? DusmanResim.al(d.tur!), be = d.boss != nil ? 9.0 : 4.5; koy(r, d.konum, d.aci, d.olcek, d.opaklik, kat: d.boss != nil ? 4 : 2, adim: d.boss != nil ? 2 : 1.5, egim: V((d.konum.x / 375 - 0.5) * be * 1.6, be * 0.35), golge: d.boss != nil ? 44 : 25) }
for m in oy.mermiler { koy(SilahResim.mermi(m.silah, evrim: m.evrim), m.konum, m.aci) }
for k in oy.testereler { koy(SilahResim.mermi(.testere, evrim: false), k) }; for k in oy.sahinler { koy(SilahResim.mermi(.sahin, evrim: false), k) }
koy(GemiResim.al(ayr.gemi), oy.o.konum, kat: 2, golge: 30)
for m in oy.dmermiler { koy(DusmanMermiResim.al(m.tur), m.konum, m.aci) }
for i in oy.isinlar { let a = Perspektif.ekran(i.konum), b = Perspektif.ekran(i.b); govde += "<line x1=\"\(a.x)\" y1=\"\(a.y)\" x2=\"\(b.x)\" y2=\"\(b.y)\" stroke=\"\(i.tur == .oyuncu ? "#ff9ae4" : "#ff7a3a")\" stroke-width=\"\(i.acik ? i.en : 2)\"/>" }
let kod = """
<html><body style="margin:0"><div id="k" style="position:relative;width:375px;height:667px;overflow:hidden"><canvas id="c" width="750" height="1334" style="position:absolute;width:375px;height:667px"></canvas>
<svg style="position:absolute;left:0;top:0" xmlns="http://www.w3.org/2000/svg" width="375" height="667" viewBox="0 0 375 667"><defs>\(tanim)</defs>\(govde)</svg></div>
<script type="text/plain" id="z"><svg xmlns="http://www.w3.org/2000/svg" width="750" height="1500" viewBox="-187.5 -375 375 750"><defs>\(dtanim)</defs>\(doseme)</svg></script>
<script>const im=new Image();im.onload=()=>{const x=c.getContext("2d"),U=\(Perspektif.ufuk)*2,B=1334-U;const t=document.createElement("canvas");t.width=750;t.height=1500;t.getContext("2d").drawImage(im,0,0);
for(let r=0;r<B;r++){const s=r/B,k=1+\(Perspektif.egim)*s;let v=(0.3+\(Perspektif.derin / 750)/k)%1;const w=750/k,sy=Math.min(1499,Math.floor((1-v)*1500));x.drawImage(t,(750-w)/2,sy,w,1,0,U+r,750,1);x.fillStyle=`rgba(\(Int(pus.r * 255)),\(Int(pus.g * 255)),\(Int(pus.b * 255)),${Math.pow(1-s,4)*0.8})`;x.fillRect(0,U+r,750,1)}document.title="ok"};im.src="data:image/svg+xml;charset=utf-8,"+encodeURIComponent(z.textContent)</script></body></html>
"""
try! kod.write(toFile: cikti, atomically: true, encoding: .utf8)
