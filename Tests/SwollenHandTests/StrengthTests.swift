import Foundation
import Testing

@testable import SwollenHand

@Suite struct StrengthTests {
    @Test func thereIsAUsableDefaultBeforeCalibration() throws {
        try withScratchDefaults { #expect(Strength.load($0) == .uncalibrated) }
    }

    @Test func survivesARestart() throws {
        try withScratchDefaults { defaults in
            let mine = Strength(typing: 0.07, slaps: [0.7, 0.8], line: 0.5)
            mine.store(defaults)
            #expect(Strength.load(defaults) == mine)
        }
    }

    /// Settings from when each desk had its own.
    @Test(arguments: [("wood", 0.25), ("gone", 0.4)]) func keepsTheForceOfThePlaceThatWasInUse(
        used: String, line: Double
    ) throws {
        try withScratchDefaults { defaults in
            let places = """
                [{"name":"wood","typing":0.09,"slaps":[0.31,0.4],"line":0.25},
                 {"name":"sofa","typing":0.1,"slaps":[1.6],"line":0.4}]
                """
            defaults.set(Data(places.utf8), forKey: "places")
            defaults.set(used, forKey: "place")
            #expect(Strength.load(defaults).line == line)
        }
    }

    @Test func theUsualSlapIsTheMiddleOne() {
        #expect(Strength(typing: 0.1, slaps: [1.9, 1.6, 1.7], line: 1).usualSlap == 1.7)
        #expect(Strength.uncalibrated.usualSlap == 0.25)
    }
}
