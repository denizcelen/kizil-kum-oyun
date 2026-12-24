import Foundation

/// 2B vektör. Koordinat: 375 genişlik, y AŞAĞI büyür, (0,0) sol üst.
struct V: Equatable, Codable {
    var x: Double, y: Double
    init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
    static let sifir = V(0, 0)
    static func aci(_ a: Double, _ u: Double = 1) -> V { V(cos(a) * u, sin(a) * u) }
    static func + (a: V, b: V) -> V { V(a.x + b.x, a.y + b.y) }
    static func - (a: V, b: V) -> V { V(a.x - b.x, a.y - b.y) }
    static func * (a: V, k: Double) -> V { V(a.x * k, a.y * k) }
    static func += (a: inout V, b: V) { a.x += b.x; a.y += b.y }
    static func -= (a: inout V, b: V) { a.x -= b.x; a.y -= b.y }
    static func *= (a: inout V, k: Double) { a.x *= k; a.y *= k }
    var boy: Double { (x * x + y * y).squareRoot() }
    var boy2: Double { x * x + y * y }
    var yon: Double { atan2(y, x) }
    var birim: V { let b = boy; return b < 1e-9 ? V(0, 1) : V(x / b, y / b) }
    func don(_ a: Double) -> V { let c = cos(a), s = sin(a); return V(x * c - y * s, x * s + y * c) }
    func uzak(_ b: V) -> Double { (self - b).boy }
    func uzak2(_ b: V) -> Double { (self - b).boy2 }
}

/// Tohumlu rastgele (aynı tohum = aynı koşu; günlük koşu ve testler için).
struct Zar: RandomNumberGenerator, Codable {
    private var s: UInt64
    init(_ tohum: UInt64) { s = tohum &* 0x9E3779B97F4A7C15 | 1 }
    mutating func next() -> UInt64 {
        s &+= 0x9E3779B97F4A7C15
        var z = s
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
    mutating func bir() -> Double { Double(next() >> 11) / 9007199254740992 }
    mutating func ara(_ a: Double, _ b: Double) -> Double { a + (b - a) * bir() }
    mutating func tam(_ n: Int) -> Int { n <= 1 ? 0 : Int(next() % UInt64(n)) }
    mutating func sans(_ p: Double) -> Bool { bir() < p }
    mutating func sec<T>(_ l: [T]) -> T { l[tam(l.count)] }
    mutating func isaret() -> Double { next() & 1 == 0 ? 1 : -1 }
    /// Ağırlıklı seçim: indeks döner.
    mutating func agirlikli(_ a: [Double]) -> Int {
        var r = bir() * a.reduce(0, +)
        for (i, x) in a.enumerated() { r -= x; if r <= 0 { return i } }
        return a.count - 1
    }
}

enum Ekran {
    static let en = 375.0
    /// Oyun alanı yüksekliği. SE 3'te 667; uzun telefonda büyür (App açılışta bir kez yazar).
    nonisolated(unsafe) static var boy = 667.0
}

@inline(__always) func kis(_ x: Double, _ a: Double, _ b: Double) -> Double { min(max(x, a), b) }
@inline(__always) func karis(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }
func yumusak(_ t: Double) -> Double { let k = kis(t, 0, 1); return k * k * (3 - 2 * k) }
func aciFarki(_ a: Double, _ b: Double) -> Double { var d = (b - a).truncatingRemainder(dividingBy: 2 * .pi); if d > .pi { d -= 2 * .pi }; if d < -.pi { d += 2 * .pi }; return d }
/// p noktasının a-b doğru parçasına uzaklığı
func parcaUzak(_ p: V, _ a: V, _ b: V) -> Double {
    let d = b - a, k = d.boy2 < 1e-9 ? 0 : kis(((p.x - a.x) * d.x + (p.y - a.y) * d.y) / d.boy2, 0, 1)
    return p.uzak(a + d * k)
}
let derece = Double.pi / 180
