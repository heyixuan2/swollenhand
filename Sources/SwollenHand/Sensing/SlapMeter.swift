import AppKit

/// Turns raw acceleration into "how hard was the last jolt", in g, and picks out single hits.
struct SlapMeter {
    var threshold = Double.infinity
    var quietTime = 0.15  // shortest time between two hits, in seconds
    private var rest: (Double, Double, Double)?
    private var began = -Double.infinity  // when the last hit started
    private var lastLoud = -Double.infinity
    private var ringing = false
    private var peak = 0.0
    private var measuring = false  // the peak of a hit

    init(threshold: Double = .infinity, quietTime: Double = 0.15) {
        (self.threshold, self.quietTime) = (threshold, quietTime)
    }

    /// `slap` is the peak force of a hit. It comes 0.1 s after the hit began, once the peak has passed.
    mutating func feed(_ a: (Double, Double, Double), at time: Double) -> (jolt: Double, slap: Double?) {
        guard let r = rest else {
            rest = a
            return (0, nil)
        }
        let d = (a.0 - r.0, a.1 - r.1, a.2 - r.2)
        let k = 0.02  // follow gravity and slow tilting, not jolts
        rest = (r.0 + k * d.0, r.1 + k * d.1, r.2 + k * d.2)
        let jolt = (d.0 * d.0 + d.1 * d.1 + d.2 * d.2).squareRoot()
        if measuring {
            peak = max(peak, jolt)
            if jolt >= threshold / 2 { lastLoud = time }
            if time - began < 0.1 { return (jolt, nil) }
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
}
