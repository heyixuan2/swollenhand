import Foundation

typealias Hit = (at: Double, size: Double)

/// Made-up motion: gravity plus one fading ring per hit. A lower `fade` rings longer.
func motion(_ hits: [Hit], at t: Double, tilt: Double = 0, fade: Double = 25) -> (Double, Double, Double) {
    var z = -1.0 + tilt * t
    for h in hits where t >= h.at && t < h.at + 1.5 {
        z += h.size * exp(-(t - h.at) * fade) * cos((t - h.at) * 180)
    }
    return (0, 0, z)
}
