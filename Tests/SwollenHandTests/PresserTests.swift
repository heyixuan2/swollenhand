import Foundation
import Testing

@testable import SwollenHand

@Suite struct PresserTests {
    @Test func aProblemStaysUntilItIsForgotten() throws {
        try withScratchDefaults { defaults in
            defaults.set(SlapSound.off.rawValue, forKey: "sound")
            let presser = Presser(sounds: SlapSounds(defaults))
            presser.refuse("No access")
            #expect(presser.problem == "No access")
            presser.forgetProblem()
            #expect(presser.problem == nil)
        }
    }
}
