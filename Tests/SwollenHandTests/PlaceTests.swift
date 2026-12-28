import Testing

@testable import SwollenHand

@Suite struct PlaceTests {
    @Test func thereIsAUsableDefaultBeforeCalibration() {
        #expect(Places().active == .uncalibrated)
    }

    @Test func placesSurviveARestartAndRecalibratingReplaces() throws {
        try withScratchDefaults { defaults in
            var places = Places()
            places.save(Place(name: "木桌", typing: 0.07, slaps: [0.7], line: 0.85))
            places.save(Place(name: "沙发", typing: 0.09, slaps: [1.62, 1.89]))
            places.save(Place(name: "木桌", typing: 0.05, slaps: [0.5]))
            places.store(defaults)
            let back = Places.load(defaults)
            #expect(back.all.map(\.name) == ["木桌", "沙发"])
            #expect(abs(back.active.line - 0.3875) < 1e-9)
        }
    }

    @Test func theUsualSlapIsTheMiddleOne() {
        #expect(Place(name: "", typing: 0.1, slaps: [1.9, 1.6, 1.7]).usualSlap == 1.7)
        #expect(Place.uncalibrated.usualSlap == 0.25)
    }
}
