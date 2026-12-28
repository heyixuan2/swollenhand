import Foundation
import Testing

@testable import SwollenHand

struct PresserTests {
    @Test func aProblemStaysUntilItIsForgotten() throws {
        try withScratchDefaults { defaults in
            defaults.set(SoundSet.off.rawValue, forKey: "sound")
            let presser = Presser(sounds: SoundPlayer(defaults))
            presser.refuse("No access")
            #expect(presser.problem == "No access")
            presser.forgetProblem()
            #expect(presser.problem == nil)
        }
    }
}
