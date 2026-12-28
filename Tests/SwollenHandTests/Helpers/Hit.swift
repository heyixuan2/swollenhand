import Foundation

@testable import SwollenHand

typealias Hit = (at: Double, size: Double)

/// Made-up motion: gravity plus one fading ring per hit. A lower `fade` rings longer.
func motion(_ hits: [Hit], at time: Double, tilt: Double = 0, fade: Double = 25) -> Acceleration {
    var z = -1.0 + tilt * time
    for hit in hits where time >= hit.at && time < hit.at + 1.5 {
        z += hit.size * exp(-(time - hit.at) * fade) * cos((time - hit.at) * 180)
    }
    return (0, 0, z)
}
