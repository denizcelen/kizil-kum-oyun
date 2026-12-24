import Foundation

/// 12 özgün parça. Notasyon Muzik.swift'te (Cumle, Bolum, Eser) anlatılır; her cümle 4 ölçü.
/// Vurmalılar: D/d düm, T/t tek, k ka, S tokat, B/b bendir, Z/z zil, s kum çıngırağı, X/x kemik, G/g davul, O/o tom, c çubuk.
extension Sentez {
    static func eser(_ m: Muzik) -> Eser {
        switch m {
        // MARK: Menü — hicaz, ağırbaşlı, davetkâr
        case .menu: return Eser(karar: 220, adim: 0.158, olcu: 16, cumle: [
            Cumle(.hicaz, "0:4 1:2 2:2 3:8 | 4:2 3:2 2:4 3c:6 -:2 | 4:4 5:2 4:2 3:4 2:4 | 1:2 2:2 1:2 0:2 0:6 -:2", [0, 0, 3, 0]),
            Cumle(.hicaz, "4:6 5:2 6:4 5:4 | 4:2 5:2 4:2 3:2 4:8 | 3:4 4:2 3:2 2:4 1:4 | 2:2 3:2 2:2 1:2 0:6 -:2", [3, 0, 3, 0]),
            Cumle(.hicaz, "7:6 6:2 7:4 8:4 | 7:2 8:2 7:2 6:2 5:4 4:4 | 5:4 6:2 5:2 4:6 3:2 | 4:3 3:3 2:2 3t:8", [0, -1, 3, 3])],
            form: [Bolum(0, [Ses1(.ud, 0, 0.9, -0.15)]), Bolum(0, [Ses1(.ud, 0, 0.7, -0.2), Ses1(.ney, 1, 0.42, 0.25)], 0.35, 0),
                   Bolum(1, [Ses1(.kanun, 1, 0.7, 0.3), Ses1(.ud, 0, 0.6, -0.25)], 0, 1), Bolum(2, [Ses1(.ney, 0, 0.62, 0.1)], 0, 0),
                   Bolum(0, [Ses1(.kanun, 1, 0.7, 0.25), Ses1(.koro, 0, 0.3, -0.1)], 0.6, 1), Bolum(1, [Ses1(.ney, 0, 0.5, 0.15), Ses1(.ud, 0, 0.75, -0.2)], 0.45, 1)],
            ped: 0.55, pedAcik: 1300, eslik: ["0...1...2...1...", "0...1...3...2..."], eslikSaz: Ses1(.ud, 0, 0.34, -0.45), bas: "r.......b...r...", basG: 0.7,
            ritim: [["B.......b...b...", "....s.......s..."], ["B.....b.B...b...", "..s...s...s...s.", "z.......z......."]], dolgu: ["B.....b.B.b.b.bb"],
            gDavul: ["G.......g...g...", "G.....g.G...g.gg"], gBas: "r...r...r...b...", gYay: "0...1...0...1...", oda: 2.3, islak: 0.6, ruzgar: 0.12)

        // MARK: Altın Kumullar — uşşak, güneşli yürüyüş (düyek)
        case .kumul: return Eser(karar: 220, adim: 0.139, olcu: 16, cumle: [
            Cumle(.ussak, "0:2 1:2 2:2 1:2 3:4 2:2 1:2 | 2:2 3:2 2:2 1:2 0:6 -:2 | 0:2 1:2 2:2 3:2 4:4 3:2 2:2 | 3c:3 2:3 1:2 0:6 -:2", [0, 0, -1, 0]),
            Cumle(.ussak, "3:3 4:1 3:2 2:2 3:4 4:4 | 5:2 4:2 3:2 4:2 3c:6 -:2 | 4:3 5:1 4:2 3:2 2:4 3:2 2:2 | 1:2 2:2 3:2 2:2 1t:8", [3, 3, -1, -1]),
            Cumle(.ussak, "7:4 6:2 5:2 6:4 5:2 4:2 | 5:2 6:2 5:2 4:2 3:6 -:2 | 4:2 5:2 4:2 3:2 2:2 3:2 2:2 1:2 | 2:3 1:3 1:2 0:6 -:2", [0, 3, -1, 0])],
            form: [Bolum(0, [Ses1(.ud, 0, 0.95, -0.1)]), Bolum(0, [Ses1(.ud, 0, 0.75, -0.2), Ses1(.kanun, 1, 0.5, 0.3)], 0.35, 1),
                   Bolum(1, [Ses1(.ney, 1, 0.5, 0.15), Ses1(.ud, 0, 0.5, -0.3)], 0, 0), Bolum(2, [Ses1(.kanun, 0, 0.85, 0.2)], 0.15, 1),
                   Bolum(0, [Ses1(.ney, 1, 0.5, 0.2), Ses1(.ud, 0, 0.75, -0.2)], 0.6, 1), Bolum(1, [Ses1(.kanun, 0, 0.7, 0.25), Ses1(.ud, 0, 0.6, -0.25)], 0.45, 0)],
            ped: 0.4, pedAcik: 1500, eslik: ["0.1.2.1.0.1.2.1.", "0.1.2.3.0.2.1.1."], eslikSaz: Ses1(.kanun, 0, 0.26, 0.45), bas: "r.....r.b...r...",
            ritim: [["D.T...T.D...T...", "s.s.s.s.s.s.s.s."], ["D.T.k.T.D.k.T.k.", "s.s.s.s.s.s.s.s.", "Z.......z......."]], dolgu: ["D.T.k.T.D.TkT.TT", "D.T.k.T.TkTkT.D."],
            gDavul: ["G..g..G...g.g...", "G..g..G.O.o.G.gg"], gBas: "r.r.r.n.r.r.b.r.", gYay: "0.0.1.0.0.0.1.0.", oda: 1.5, islak: 0.42)

        // MARK: Kızıl Kanyon — hicaz, oynak maksum
        case .kanyon: return Eser(karar: 196, adim: 0.129, olcu: 16, cumle: [
            Cumle(.hicaz, "3:2 2:1 3:1 4:2 3:2 2:2 1:2 2:4 | 3:2 2:1 1:1 2:2 1:2 0:6 -:2 | 3:2 2:1 3:1 4:2 5:2 4:2 3:2 4:4 | 3:2 2:1 1:1 2:1 1:1 0:2 0:4 -:4", [0, 0, 3, 0]),
            Cumle(.hicaz, "7:3 6:1 5:2 6:2 4:4 5:2 4:2 | 3:2 4:2 5:2 4:2 3m:8 | 6:3 5:1 4:2 5:2 3:4 4:2 3:2 | 2:2 3:2 4:2 3:2 2c:4 1:4", [0, 3, 3, 0]),
            Cumle(.hicaz, "0:1 1:1 2:1 3:1 4:4 4:2 5:1 4:1 3:4 | 2:1 3:1 4:1 3:1 2:2 1:2 2:4 -:4 | 0:1 1:1 2:1 3:1 4:4 6:2 5:1 4:1 5:4 | 4:2 3:2 2:2 1:2 0t:8", [0, 0, 3, 0])],
            form: [Bolum(0, [Ses1(.kanun, 1, 0.85, 0.15)]), Bolum(0, [Ses1(.kanun, 1, 0.7, 0.25), Ses1(.ud, 0, 0.7, -0.25)], 0.3, 1),
                   Bolum(1, [Ses1(.ney, 1, 0.5, 0.1), Ses1(.ud, 0, 0.45, -0.3)], 0, 1), Bolum(2, [Ses1(.ud, 1, 0.9, -0.1)], 0.1, 0),
                   Bolum(0, [Ses1(.keman, 1, 0.42, 0.2), Ses1(.kanun, 1, 0.6, -0.2)], 0.45, 1), Bolum(1, [Ses1(.kanun, 0, 0.8, 0.2), Ses1(.ney, 1, 0.4, -0.15)], 0.35, 1), Bolum(2, [Ses1(.ud, 1, 0.75, -0.2), Ses1(.kanun, 1, 0.6, 0.25)], 0.2, 1)],
            ped: 0.35, pedAcik: 1300, eslik: ["0..1..2.0..1..2.", "0..1..2.3.2.1.0."], eslikSaz: Ses1(.ud, 0, 0.36, -0.45), bas: "r..r..b.r...b.a.",
            ritim: [["D.T.k.T.D.k.T.kk", "s.s.s.s.s.s.s.s."], ["D.TkkkT.D.kkT.kT", "z.zsz.zsz.zsz.zs", "....S.......S..."]], dolgu: ["D.TkT.TkTkT.D.D.", "D.D.kkT.TkTkTTTT"],
            gDavul: ["G..G..G.G...O.o.", "G..G..G.GoOoGoOO"], gBas: "r.rrn.r.r.rrb.a.", gYay: "0.00n.0.0.001.n.", oda: 1.8, islak: 0.45)

        // MARK: Zehirli Vaha — hüzzam, 10/8 curcuna, gizemli
        case .vaha: return Eser(karar: 233, adim: 0.113, olcu: 20, cumle: [
            Cumle(.huzzam, "2:4 3:2 2:4 1:4 2:6 | 1:4 2:2 1:4 0:6 -:4 | 2:4 3:2 4:4 3:4 2:6 | 1:4 0:2 1:4 0:6 -:4", [0, 0, 2, 0]),
            Cumle(.huzzam, "4:4 5:2 4:4 3:4 4:6 | 7:4 6:2 5:4 4t:10 | 5:4 4:2 3:4 2:4 3:6 | 2:4 3:2 2:4 1:4 2:6", [0, 0, -2, 0]),
            Cumle(.huzzam, "7:6 8:4 7:4 5:6 | 6:4 5:2 4:4 3:4 2:6 | 4:6 3:4 2:4 1:6 | 2:4 1:2 0:4 0:10", [0, 2, 0, 0])],
            form: [Bolum(0, [Ses1(.ney, 0, 0.6, 0.1)]), Bolum(0, [Ses1(.ney, 0, 0.5, 0.2), Ses1(.santur, 1, 0.45, -0.2)], 0.4, 1), Bolum(1, [Ses1(.kanun, 0, 0.85, 0.15)], 0, 0),
                   Bolum(2, [Ses1(.koro, 0, 0.42, 0), Ses1(.santur, 1, 0.4, 0.2)], 0, 1), Bolum(0, [Ses1(.ud, 0, 0.9, -0.1)], 0.6, 0), Bolum(1, [Ses1(.ney, 0, 0.5, 0.15), Ses1(.kanun, 0, 0.6, -0.2)], 0.4, 1)],
            ped: 0.6, pedAcik: 1000, eslik: ["0...1.2...1...2.1...", "0...2.1...3...2.1..."], eslikSaz: Ses1(.santur, 1, 0.24, 0), bas: "r.........b...r.....", basG: 0.75,
            ritim: [["D...t.k.k.d...t.k.k.", "....s.....s...s....."], ["D...T.k.k.D...T.k.k.", "s.s.s.s.s.s.s.s.s.s.", "z.........z........."]], dolgu: ["D...T.k.k.D.T.T.TkTk"],
            gDavul: ["G...g.....G...g.....", "G...g...g.G...O.o.oo"], gBas: "r...r.n...r...b.r...", gYay: "0...n.0...1...n.0...", oda: 2.6, islak: 0.72, koyu: 0.45, ruzgar: 0.08)

        // MARK: Kemik Ovası — saba, 7/8, ıssız
        case .kemik: return Eser(karar: 220, adim: 0.15, olcu: 14, cumle: [
            Cumle(.saba, "0:4 1:2 2:8 | 3:4 2:2 1:4 2:4 | 1:4 2:2 1:4 0:4 | 0:10 -:4", [0, 2, 0, 0]),
            Cumle(.saba, "2:4 3:2 4:4 3:4 | 2:4 3:2 2:8 | 5:4 4:2 3:4 2:4 | 1:2 2:2 1:2 0:8", [2, 2, 0, 0]),
            Cumle(.saba, "7:6 5:4 4:4 | 3:4 2:2 3:4 2:4 | 4:2 3:2 2:2 1:4 2:4 | 1c:6 0:8", [0, 2, 2, 0])],
            form: [Bolum(0, [Ses1(.ney, 0, 0.62, -0.1)]), Bolum(1, [Ses1(.ud, 0, 0.9, 0.1)], 0.1, 1), Bolum(0, [Ses1(.ney, 0, 0.5, -0.2), Ses1(.kemik, 1, 0.5, 0.35)], 0.4, 0),
                   Bolum(2, [Ses1(.keman, 0, 0.5, 0.1)], 0, 1), Bolum(1, [Ses1(.ney, 0, 0.5, 0.1), Ses1(.kemik, 1, 0.45, -0.3)], 0.4, 1), Bolum(2, [Ses1(.ud, 0, 0.85, -0.1), Ses1(.koro, 0, 0.28, 0.1)], 0.35, 1)],
            ped: 0.55, pedAcik: 950, eslik: ["0.....2...1...", "0...1.2...2.1."], eslikSaz: Ses1(.kemik, 1, 0.34, 0.4), bas: "r.....b...r...", basG: 0.75,
            ritim: [["B.....b...b...", "..x.x...X...x."], ["B...b.B...b.b.", "x.X.x.X.x.X.xX", "....c...c....."]], dolgu: ["B...b.B.X.xXxX"],
            gDavul: ["G.....G...g...", "G...g.G.g.G.gg"], gBas: "r...r.r...n...", gYay: "0.0.n.0.0.1.0.", oda: 2.7, islak: 0.68, koyu: 0.5, ruzgar: 0.22)

        // MARK: Gömülü Şehir — nikriz, 9/8 aksak, görkemli
        case .harabe: return Eser(karar: 174.6, adim: 0.117, olcu: 18, cumle: [
            Cumle(.nikriz, "0:4 1:2 2:2 3:4 4:6 | 4:2 3:2 4:2 3:2 2:4 1:6 | 4:4 5:4 4:4 3:6 | 2:4 1:4 0:10", [0, -3, 0, 0]),
            Cumle(.nikriz, "7:4 6:2 5:2 4:4 5:6 | 4:2 5:2 4:2 3:2 4:4 4:6 | 6:4 5:2 4:2 3:4 4:6 | 3:2 4:2 3:2 2:2 1:4 1:6", [0, -3, -3, 1]),
            Cumle(.nikriz, "4:4 4:2 5:2 6:4 7:6 | 8:4 7:2 6:2 7:4 4:6 | 5:4 4:2 3:2 2:4 3:6 | 2:2 3:2 2:2 1:2 0:10", [-3, 0, 1, 0])],
            form: [Bolum(0, [Ses1(.kanun, 1, 0.8, 0.1), Ses1(.koro, 0, 0.22, 0)]), Bolum(0, [Ses1(.ud, 0, 0.8, -0.2), Ses1(.ney, 1, 0.45, 0.25)], 0.35, 1), Bolum(1, [Ses1(.kanun, 0, 0.85, 0.2)], 0, 0),
                   Bolum(2, [Ses1(.boru, 0, 0.42, 0), Ses1(.kanun, 1, 0.5, 0.3)], 0, 1), Bolum(0, [Ses1(.kanun, 1, 0.75, 0.2), Ses1(.ud, 0, 0.6, -0.25)], 0.6, 1), Bolum(1, [Ses1(.keman, 0, 0.45, -0.1), Ses1(.kanun, 0, 0.6, 0.25)], 0.35, 1)],
            ped: 0.5, pedAcik: 1200, eslik: ["0...1...2...1.2.1.", "0.1.2...0.1.2.3.2."], eslikSaz: Ses1(.ud, 0, 0.34, -0.45), bas: "r...b...r...b...r.",
            ritim: [["D...T...D...T.k.k.", "s...s...s...s.s.s."], ["D.k.T.k.D.k.T.kkT.", "z...z...z...z.z.z.", "............B....."]], dolgu: ["D.k.T.k.D.T.TkTkTT"],
            gDavul: ["G...g...G...O.o.o.", "G.g.G.g.G.O.O.oOoO"], gBas: "r.r.r.r.r.r.b.r.n.", gYay: "0.0.1.1.0.0.1.n.0.", oda: 2.8, islak: 0.6)

        // MARK: Tuz Çölü — kürdi, ışıl ışıl ve boş
        case .tuz: return Eser(karar: 246.9, adim: 0.146, olcu: 16, cumle: [
            Cumle(.kurdi, "4:6 3:2 4:4 7:4 | 6:4 5:4 4:8 | 3:6 4:2 5:4 4:4 | 3:2 2:2 1:4 0:8", [0, 0, 3, 0]),
            Cumle(.kurdi, "0:4 4:4 3:4 2:4 | 1:6 2:2 3:8 | 2:4 3:4 4:4 5:4 | 4c:12 -:4", [0, -1, -2, 0]),
            Cumle(.kurdi, "7:4 8:4 7:4 6:4 | 5:6 6:2 7:8 | 6:4 5:4 4:4 3:4 | 4:4 2:4 1:4 0:4", [0, -2, -1, 0])],
            form: [Bolum(0, [Ses1(.santur, 1, 0.7, 0)]), Bolum(1, [Ses1(.santur, 1, 0.55, 0), Ses1(.ney, 1, 0.42, 0.2)], 0.1, 0), Bolum(0, [Ses1(.kanun, 1, 0.75, 0.2), Ses1(.cam, 1, 0.3, -0.2)], 0.4, 1),
                   Bolum(2, [Ses1(.ney, 0, 0.55, 0.05)], 0, 1), Bolum(1, [Ses1(.kanun, 1, 0.75, -0.15), Ses1(.koro, 0, 0.26, 0.1)], 0.45, 1), Bolum(2, [Ses1(.santur, 0, 0.6, 0), Ses1(.ud, 0, 0.6, -0.2)], 0.3, 1)],
            ped: 0.6, pedAcik: 1900, eslik: ["0..1..2..1..2..1", "0..1..2..3..2.1."], eslikSaz: Ses1(.santur, 1, 0.2, 0), bas: "r.......r.....b.", basG: 0.7,
            ritim: [["d.....t.d...t...", "s...s...s...s.s."], ["D..k..T.D.k.T...", "s.sss.sss.sss.ss", "z...z...z...z..."]], dolgu: ["D..k..T.D.k.TkT."],
            gDavul: ["G.....g.G...g...", "G.....g.G.g.O.oo"], gBas: "r..r..r.r...n.r.", gYay: "0..0..1.0..0..n.", oda: 2.9, islak: 0.7, koyu: 0.22, ruzgar: 0.10)

        // MARK: Ayaz Gecesi — kürdi/nihavent, sakin ve soğuk
        case .gece: return Eser(karar: 207.7, adim: 0.186, olcu: 16, cumle: [
            Cumle(.kurdi, "0:8 2:4 1:4 | 0:12 -:4 | 4:8 3:4 2:4 | 1:4 2:4 1:8", [0, -2, 0, -1]),
            Cumle(.kurdi, "2:6 3:2 4:8 | 5:4 4:4 3:8 | 4:6 3:2 2:4 1:4 | 0:14 -:2", [0, 3, 0, 0]),
            Cumle(.nihavent, "7:8 6:4 5:4 | 4:12 -:4 | 5:6 4:2 3:4 4:4 | 2:4 1:4 0:8", [0, 0, 3, 0])],
            form: [Bolum(0, [Ses1(.ney, 0, 0.6, 0.05)]), Bolum(1, [Ses1(.cam, 1, 0.55, 0), Ses1(.ney, 0, 0.4, 0.15)], 0.15, 0), Bolum(0, [Ses1(.ud, 0, 0.85, -0.1), Ses1(.cam, 1, 0.3, 0.2)], 0.45, 1),
                   Bolum(2, [Ses1(.koro, 0, 0.42, 0), Ses1(.cam, 1, 0.35, 0)], 0, 0), Bolum(1, [Ses1(.ney, 0, 0.55, 0.1), Ses1(.ud, 0, 0.5, -0.25)], 0.5, 1)],
            ped: 0.75, pedAcik: 1100, eslik: ["0...1...2...3...", "0...2...1...2..."], eslikSaz: Ses1(.cam, 1, 0.19, 0), bas: "r.......b.......", basG: 0.65,
            ritim: [["B.......b.......", "......s.......s."], ["B.....b.b...b...", "..s...s...s...s.", "............c..."]], dolgu: ["B.....b.b...b.b."],
            gDavul: ["G.g.....g.......", "G.g.....G...g.gg"], gBas: "r...r...r...n...", gYay: "0...0...1...n...", oda: 3.4, islak: 0.8, koyu: 0.42, ruzgar: 0.2)

        // MARK: Obsidyen Tarlası — hicazkâr, 7/8, camsı ve tekinsiz
        case .cam: return Eser(karar: 185, adim: 0.119, olcu: 14, cumle: [
            Cumle(.hicazkar, "0:2 1:2 2:4 1:2 2:2 3:2 | 4:4 3:2 2:2 3c:6 | 4:2 5:2 4:4 3:2 2:2 1:2 | 2:2 1:2 1:4 0:6", [0, 0, 3, 0]),
            Cumle(.hicazkar, "7:4 6:2 5:2 6:4 5:2 | 4:2 5:2 4:4 4:6 | 6:4 5:2 4:2 5:4 4:2 | 3:2 4:2 3:2 2:2 1t:6", [0, 0, 0, 1]),
            Cumle(.hicazkar, "4:1 3:1 4:2 7:4 6:2 5:2 4:2 | 5:1 4:1 5:2 4:4 3:6 | 3:1 2:1 3:2 5:4 4:2 3:2 2:2 | 3:2 2:2 1:4 0:6", [0, 3, 3, 0])],
            form: [Bolum(0, [Ses1(.cam, 1, 0.65, 0), Ses1(.ud, 0, 0.6, -0.2)]), Bolum(0, [Ses1(.kanun, 1, 0.75, 0.2)], 0.35, 1), Bolum(1, [Ses1(.keman, 0, 0.45, 0.1), Ses1(.cam, 1, 0.35, 0)], 0, 1), Bolum(2, [Ses1(.kanun, 1, 0.8, 0.15)], 0.1, 0),
                   Bolum(0, [Ses1(.ud, 0, 0.85, -0.15), Ses1(.koro, 0, 0.3, 0)], 0.5, 1), Bolum(2, [Ses1(.cam, 1, 0.5, 0), Ses1(.ud, 1, 0.6, -0.25)], 0.3, 1), Bolum(1, [Ses1(.ney, 0, 0.5, 0.1), Ses1(.kanun, 0, 0.5, 0.25)], 0.3, 1), Bolum(2, [Ses1(.kanun, 1, 0.65, 0.2), Ses1(.keman, 0, 0.35, -0.1)], 0.45, 1)],
            ped: 0.5, pedAcik: 1000, eslik: ["0.1.2.1.0.2.1.", "0.2.1.2.0.1.2."], eslikSaz: Ses1(.cam, 1, 0.2, 0), bas: "r...r...b...n.",
            ritim: [["D...T...D.T.k.", "c.c.c.c.c.c.c."], ["D.k.T.k.D.T.kk", "s.sss.sss.sss.", "Z.......z....."]], dolgu: ["D.k.T.kkTkT.TT"],
            gDavul: ["G...G...G.O.o.", "G.g.G.g.GOoOoO"], gBas: "r.r.rnr.r.r.a.", gYay: "0.0.0.n.0.1.n.", oda: 2.4, islak: 0.6, koyu: 0.28)

        // MARK: Fırtınanın Gözü — hicaz/nikriz, hızlı ve destansı
        case .firtina: return Eser(karar: 220, adim: 0.107, olcu: 16, cumle: [
            Cumle(.hicaz, "0:2 0:1 1:1 2:2 3:2 4:4 3:2 4:2 | 5:2 4:1 3:1 4:2 3:2 2:4 3:4 | 4:2 4:1 5:1 6:2 5:2 4:4 3:2 2:2 | 3:1 2:1 1:2 2:1 1:1 0:2 0:6 -:2", [0, 3, 0, 0]),
            Cumle(.hicaz, "7:6 6:2 7:4 8:4 | 9:3 8:3 7:2 8:8 | 7:6 6:2 5:4 4:4 | 5:3 4:3 3:2 4t:8", [0, -1, 3, 0]),
            Cumle(.nikriz, "4:3 3:3 4:2 5:4 4:4 | 3:3 2:3 3:2 4:8 | 7:3 6:3 5:2 4:4 3:4 | 2:2 3:2 2:2 1:2 0:8", [-3, 1, 0, 0])],
            form: [Bolum(0, [Ses1(.ud, 0, 0.85, -0.2), Ses1(.zurna, 0, 0.32, 0.2)]), Bolum(0, [Ses1(.ud, 0, 0.8, -0.25), Ses1(.keman, 1, 0.4, 0.25)], 0.25, 1), Bolum(1, [Ses1(.koro, 0, 0.4, 0), Ses1(.boru, 0, 0.4, 0.1)], 0, 1), Bolum(2, [Ses1(.kanun, 1, 0.85, 0.2)], 0.1, 0),
                   Bolum(0, [Ses1(.zurna, 0, 0.42, 0.1), Ses1(.kanun, 1, 0.55, -0.25)], 0.4, 1), Bolum(1, [Ses1(.keman, 0, 0.5, 0.1), Ses1(.koro, 0, 0.3, -0.1)], 0.15, 1), Bolum(2, [Ses1(.zurna, 0, 0.4, 0.1), Ses1(.ud, 0, 0.6, -0.25)], 0.3, 1), Bolum(1, [Ses1(.boru, 0, 0.45, 0), Ses1(.keman, 1, 0.35, 0.25), Ses1(.kanun, 1, 0.4, -0.25)], 0.2, 1)],
            ped: 0.4, pedAcik: 1500, eslik: ["0.12.12.0.12.12.", "0.12.32.0.12.21."], eslikSaz: Ses1(.ud, 0, 0.36, -0.45), bas: "r.r.b.r.r.r.b.o.",
            ritim: [["D.kkT.kkD.D.T.kk", "s.s.s.s.s.s.s.s."], ["D.D.T.kkD.kkT.TT", "z.z.Z.z.z.z.Z.z.", "....S.......S..."]], dolgu: ["D.TkTkT.TkTkTTTT", "D.D.D.TkTkTkT.S."],
            gDavul: ["G.gGg.G.G.gGO.o.", "G.gGg.G.OoOoGGGG"], gBas: "r.rrr.rrr.rrb.n.", gYay: "0.0010000.001.n.", oda: 1.9, islak: 0.48, ruzgar: 0.25, titrek: 1.5)

        // MARK: Boss — hicazkâr, ağır zurna ve davul
        case .boss: return Eser(karar: 146.8, adim: 0.1, olcu: 16, cumle: [
            Cumle(.hicazkar, "0:2 0:1 0:1 1:2 0:2 2:2 1:2 0:4 | 0:2 0:1 0:1 1:2 2:2 3:4 2:2 1:2 | 4:2 4:1 4:1 5:2 4:2 3:2 2:2 3:4 | 2:2 1:2 2:2 1:2 0:8", [0, 0, 3, 0]),
            Cumle(.hicazkar, "7:8 8:4 7:4 | 6:3 7:3 6:2 5:4 4:4 | 5:8 6:4 5:4 | 4:3 5:3 4:2 3:2 2:2 1:4", [0, 0, 1, 0]),
            Cumle(.hicazkar, "4:1 5:1 4:1 3:1 4:4 4:1 5:1 4:1 3:1 2:4 | 3:1 4:1 3:1 2:1 3:4 3:1 4:1 3:1 2:1 1:4 | 2:1 3:1 2:1 1:1 2:4 7:4 6:4 | 5:2 4:2 3:2 2:2 1:4 0:4", [0, 3, 0, 0])],
            form: [Bolum(0, [Ses1(.ud, 0, 0.9, -0.2), Ses1(.boru, 0, 0.42, 0.1)]), Bolum(0, [Ses1(.zurna, 1, 0.34, 0.15), Ses1(.ud, 0, 0.8, -0.25)], 0.2, 1), Bolum(1, [Ses1(.zurna, 0, 0.45, 0.1), Ses1(.koro, 0, 0.3, -0.1)], 0, 1), Bolum(2, [Ses1(.kanun, 1, 0.8, 0.2), Ses1(.ud, 0, 0.6, -0.25)], 0, 0),
                   Bolum(0, [Ses1(.boru, 0, 0.5, 0), Ses1(.keman, 1, 0.38, 0.25)], 0.3, 1), Bolum(1, [Ses1(.koro, 1, 0.34, 0), Ses1(.boru, 0, 0.42, 0.1)], 0.15, 1), Bolum(2, [Ses1(.zurna, 1, 0.34, 0.15), Ses1(.kanun, 1, 0.55, -0.2)], 0.1, 1), Bolum(1, [Ses1(.zurna, 0, 0.42, 0.1), Ses1(.keman, 1, 0.34, 0.3), Ses1(.boru, 0, 0.3, -0.15)], 0.3, 1)],
            ped: 0.4, pedAcik: 900, eslik: ["0.0.1.0.2.0.1.0.", "0.0.1.0.2.1.0.1."], eslikSaz: Ses1(.ud, 0, 0.42, -0.4), bas: "r.r.n.r.r.r.b.a.", basG: 0.9,
            ritim: [["D.D.k.T.D.k.T.kk", "g.......g.......", "z.z.z.z.z.z.z.z."], ["D.DkkkT.D.kkTkTT", "G.....g.G.......", "z.z.Z.z.z.z.Z.z.", "....S.......S..."]], dolgu: ["D.TkTkTTD.TkTTTT", "D.D.TTTTD.D.SSSS"],
            gDavul: ["G.GgG.g.G.GgO.oo", "G.GgG.g.OOooGGGG"], gBas: "rrr.rrn.rrr.a.n.", gYay: "0.0n0.0.0.0n1.n.", oda: 1.7, islak: 0.42, titrek: 2)

        // MARK: Son Boss — kürdi/hicaz, 5/4, koro ve boru; en büyüğü
        case .sonBoss: return Eser(karar: 164.8, adim: 0.098, olcu: 20, cumle: [
            Cumle(.kurdi, "0:6 2:6 1:4 0:4 | -1:6 0:6 1:4 2:4 | 3:6 4:6 3:4 2:4 | 1:6 2:6 1:4 0:4", [0, -1, 3, -1]),
            Cumle(.hicaz, "7:6 8:6 7:4 5:4 | 4:6 5:6 4:4 3:4 | 4:3 3:3 4:3 5:3 4:4 3:4 | 2:6 1:6 1:8", [0, 0, 3, -1]),
            Cumle(.kurdi, "0:2 1:2 2:2 3:2 4:2 5:2 4:4 3:4 | 2:2 3:2 4:2 5:2 6:2 7:2 6:4 5:4 | 7:3 6:3 5:3 4:3 5:4 4:4 | 3:3 2:3 1:3 2:3 1:4 0:4", [0, -1, 1, 0])],
            form: [Bolum(0, [Ses1(.koro, 0, 0.42, 0), Ses1(.boru, 0, 0.4, 0.1)]), Bolum(0, [Ses1(.koro, 1, 0.34, 0), Ses1(.ud, 0, 0.7, -0.25), Ses1(.boru, 0, 0.32, 0.15)], 0.15, 1), Bolum(1, [Ses1(.zurna, 0, 0.44, 0.1), Ses1(.koro, 0, 0.3, -0.1)], 0, 1), Bolum(2, [Ses1(.kanun, 1, 0.75, 0.2), Ses1(.keman, 1, 0.36, -0.2)], 0, 0),
                   Bolum(0, [Ses1(.boru, 0, 0.5, 0), Ses1(.keman, 1, 0.36, 0.25), Ses1(.koro, 0, 0.26, -0.15)], 0.2, 1), Bolum(1, [Ses1(.koro, 0, 0.42, 0), Ses1(.zurna, 0, 0.32, 0.2)], 0.2, 1), Bolum(2, [Ses1(.zurna, 0, 0.42, 0.1), Ses1(.kanun, 1, 0.55, -0.25), Ses1(.boru, 0, 0.3, 0)], 0.15, 1)],
            ped: 0.5, pedAcik: 1100, eslik: ["0.1.2.0.1.2.0.1.2.1.", "0.1.2.0.1.2.3.2.1.0."], eslikSaz: Ses1(.ud, 0, 0.38, -0.4), bas: "r..r..b..r..r...b.n.", basG: 0.9,
            ritim: [["D..k..D..k..D.T.T.kk", "g.....g.....g...g...", "z.z.z.z.z.z.z.z.z.z."], ["D.kT..D.kT..D.T.TkTT", "G.....G.....G...G...", "Z..z..Z..z..Z.z.Z.z.", "................S..."]], dolgu: ["D.kT.kD.kT.kTTTTSSSS", "D..D..D..D..TkTkTTTT"],
            gDavul: ["G.gG.gG.gG.gG.G.O.oo", "G.gG.gOoOoOoGGG.GGGG"], gBas: "rr.rr.rr.rr.r.r.n.a.", gYay: "0.00.00.00.01.0.n.0.", oda: 2.5, islak: 0.55, titrek: 2)
        }
    }
}
