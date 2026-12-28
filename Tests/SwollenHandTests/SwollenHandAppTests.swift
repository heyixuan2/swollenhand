import Foundation
import Testing

@testable import SwollenHand

struct SwollenHandAppTests {
    @Test func slapsOnlyTryThingsOutWhileTheWindowIsInFront() {
        #expect(SwollenHandApp.isOnlyTrying(windowOpen: true, inFront: true, calibrating: false))
        #expect(!SwollenHandApp.isOnlyTrying(windowOpen: true, inFront: false, calibrating: false))
        #expect(SwollenHandApp.isOnlyTrying(windowOpen: true, inFront: false, calibrating: true))
        #expect(!SwollenHandApp.isOnlyTrying(windowOpen: false, inFront: true, calibrating: true))
    }

    @Test func thePanelOpensUnderAnIconThatCanBeSeen() {
        let screen = CGRect(x: 0, y: 0, width: 1728, height: 1117)
        let sides = [CGRect(x: 0, y: 1085, width: 771, height: 32), CGRect(x: 957, y: 1085, width: 771, height: 32)]
        func top(_ x: Double, _ y: Double, _ height: Double) -> CGPoint? {
            SwollenHandApp.panelTop(
                icon: CGRect(x: x, y: y, width: 16, height: height), screen: screen, besideNotch: sides)
        }
        #expect(top(1200, 1085, 32) == CGPoint(x: 1208, y: 1079))
        #expect(top(850, 1085, 32) == nil)  // behind the notch
        #expect(top(0, 0, 0) == nil)  // what the system says of an icon it has no room for
        #expect(top(1200, 0, 32) == nil)
    }
}
