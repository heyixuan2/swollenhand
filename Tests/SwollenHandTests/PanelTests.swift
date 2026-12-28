import Foundation
import SwiftUI
import Testing

@testable import SwollenHand

@Suite struct PanelTests {
    private let wood = Strength(typing: 0.1, slaps: [0.6, 0.7, 0.8], line: 0.5)

    @Test func sendsOnlyIfToldToAndRemembersIt() throws {
        try withScratchDefaults { defaults in
            let model = PanelModel(defaults)
            #expect(!model.sends)
            model.sends = true
            #expect(PanelModel(defaults).sends)
        }
        #expect(Action.chatGPT.canSend && Action.claude.canSend && !Action.skydive.canSend)
    }

    @Test func tellsHowToGetRidOfAnOldEntryOnlyWhenAskingDidNotHelp() throws {
        try withScratchDefaults { defaults in
            let model = PanelModel(defaults)
            model.trusted = false
            #expect(model.permissionHint == nil)
            model.askedPermission = true
            #expect(model.permissionHint != nil)
            model.trusted = true
            #expect(model.permissionHint == nil)
        }
    }

    @Test func theDraggedForceIsKeptOnceTheDragEnds() throws {
        try withScratchDefaults { defaults in
            let model = PanelModel(defaults)
            var told = 0
            model.onNewLine = { told += 1 }
            model.save(wood)
            model.line = 0.33
            #expect(told == 2 && model.line == 0.33)
            #expect(PanelModel(defaults).line == 0.5)
            model.keepLine()
            #expect(PanelModel(defaults).line == 0.33)
        }
    }

    @Test func theMostPressingThingIsShownFirst() throws {
        try withScratchDefaults { defaults in
            let model = PanelModel(defaults)
            model.save(wood)
            #expect(model.status == .waiting)
            model.tried(0.7)
            #expect(model.status == .tried(0.7))
            model.paused = true
            #expect(model.status == .paused)
            model.trusted = false
            #expect(model.status == .noPermission)
        }
    }

    @Test func onlyAGoodTryCountsForToday() throws {
        try withScratchDefaults { defaults in
            let model = PanelModel(defaults)
            model.save(wood)
            model.tried(0.3)
            #expect(model.lastTry == 0.3 && model.tries == 0 && model.stats.day().slaps == 0)
            model.tried(0.7)
            #expect(model.tries == 1 && model.stats.day().slaps == 1)
            #expect(PanelModel(defaults).stats.day().slaps == 1)
            model.forgetTries()
            #expect(model.status == .waiting && model.stats.day().slaps == 1)
        }
    }

    @Test func draggingGoesOnFromWhereTheRedEnds() {
        let start = ForceScale.position(0.44)
        func by(_ distance: Double) -> Double {
            RedBar<EmptyView>.dragged(from: start, by: distance, of: PanelView.width)
        }
        #expect(abs(by(0) - 0.44) < 1e-9 && by(40) > 0.44 && by(-40) < 0.44)
        #expect(by(9999) == ForceScale.range.upperBound && by(-9999) == ForceScale.range.lowerBound)
    }

    @Test func lightSlapsAndTypingAreFeltWhileTryingOut() {
        #expect(Strength.trialThreshold(line: 0.5, typing: 0.1) < 0.12)
        #expect(Strength.trialThreshold(line: 0.08, typing: 0.1) < 0.08)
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
