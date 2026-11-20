import Foundation

/// Ok kıbleye hizalandı mı? Histerezisli: ±`enter`° içine girince hizalı sayılır,
/// ±`exit`° dışına çıkana kadar öyle kalır. Pusula titremesi sınırda sürekli
/// titreşim üretmesin diye giriş ve çıkış eşikleri farklı.
struct QiblaAlignment {
    static let enter: Double = 5
    static let exit: Double = 10

    private(set) var isAligned = false

    /// Ok ile kıble arasındaki işaretli fark, -180…180 (0 = tam hizalı).
    static func offset(bearing: Double, heading: Double) -> Double {
        let d = (bearing - heading).truncatingRemainder(dividingBy: 360)
        if d > 180 { return d - 360 }
        if d < -180 { return d + 360 }
        return d
    }

    /// Yeni pusula okumasıyla durumu günceller. Hizasızdan hizalıya GEÇİLDİYSE true
    /// döner (titreşim yalnızca o an verilir).
    mutating func update(bearing: Double, heading: Double) -> Bool {
        let distance = abs(Self.offset(bearing: bearing, heading: heading))
        if isAligned {
            if distance > Self.exit { isAligned = false }
            return false
        }
        if distance <= Self.enter {
            isAligned = true
            return true
        }
        return false
    }

    mutating func reset() { isAligned = false }
}
