import Testing

@testable import SwollenHand

struct MotionSensorTests {
    @Test func aReportIsReadAsThreeNumbersInG() throws {
        // Six bytes of something else, then half a g, minus one g, and nothing.
        let report: [UInt8] = [1, 2, 3, 4, 5, 6, 0, 0x80, 0, 0, 0, 0, 0xFF, 0xFF, 0, 0, 0, 0]
        let sample = try #require(MotionSensor.sample(in: report, length: report.count))
        #expect(sample == (0.5, -1, 0))
        #expect(MotionSensor.sample(in: report, length: 17) == nil)
    }
}
