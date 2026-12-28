/// Turns raw acceleration into "how hard was the last jolt", in g, and picks out single hits.
struct SlapMeter {
    /// How much of a change is taken for gravity and slow tilting, with every sample, rather than for a jolt.
    private static let settling = 0.02
    /// A hit is measured for this long, in seconds. By then its peak has passed.
    private static let measuringTime = 0.1

    var threshold: Double
    /// The shortest time between two hits, in seconds.
    var quietTime: Double
    private var rest: Acceleration?
    private var began = -Double.infinity  // when the last hit started
    private var lastLoud = -Double.infinity
    private var ringing = false
    private var measuring = false
    private var peak = 0.0

    init(threshold: Double = .infinity, quietTime: Double = 0.15) {
        (self.threshold, self.quietTime) = (threshold, quietTime)
    }

    /// `slap` is the peak force of a hit, told once it has been measured.
    mutating func feed(_ sample: Acceleration, at time: Double) -> (jolt: Double, slap: Double?) {
        let jolt = jolt(sample)
        if measuring {
            peak = max(peak, jolt)
            if jolt >= threshold / 2 { lastLoud = time }
            if time - began < Self.measuringTime { return (jolt, nil) }
            measuring = false
            return (jolt, peak)
        }
        // The desk rings after a slap. The next one counts only once that has died down, however long it takes.
        if ringing {
            if jolt >= threshold / 2 { lastLoud = time }
            ringing = time - lastLoud < 0.05 || time - began < quietTime
        } else if jolt >= threshold {
            (measuring, ringing, began, lastLoud, peak) = (true, true, time, time, jolt)
        }
        return (jolt, nil)
    }

    /// How far the sample is from rest, which slowly follows it.
    private mutating func jolt(_ sample: Acceleration) -> Double {
        guard let old = rest else {
            rest = sample
            return 0
        }
        let (x, y, z) = (sample.x - old.x, sample.y - old.y, sample.z - old.z)
        rest = (old.x + Self.settling * x, old.y + Self.settling * y, old.z + Self.settling * z)
        return (x * x + y * y + z * z).squareRoot()
    }
}
