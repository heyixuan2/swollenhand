import AppKit
import Testing

@testable import SwollenHand

struct SoundPlayerTests {
    private static let resources = URL(filePath: #filePath).deletingLastPathComponent()
        .appending(path: "../../Resources/Sounds").standardizedFileURL

    @Test(arguments: SoundSet.builtIn, SoundPlayer.Moment.allCases)
    func everyBuiltInSoundIsThereAndShort(sound: SoundSet, moment: SoundPlayer.Moment) throws {
        let file = Self.resources.appending(path: "\(sound.rawValue)-\(moment.rawValue).wav")
        let length = try #require(NSSound(contentsOf: file, byReference: true)).duration
        #expect(length > 0.5 && length < 1.3)
    }

    @Test func aSoundThatIsGoneFallsBackToTheFirst() throws {
        try withScratchDefaults { defaults in
            defaults.set("gong", forKey: "sound")
            #expect(SoundPlayer(defaults).choice == .touch)
        }
    }

    @Test func theChoiceSurvivesARestart() throws {
        try withScratchDefaults { defaults in
            let sounds = SoundPlayer(defaults)
            #expect(sounds.choice == .touch)
            sounds.choose(.off)
            #expect(!sounds.isPlaying)
            #expect(SoundPlayer(defaults).choice == .off)
        }
    }

    @Test func anOwnFileIsCopiedAndABadOneIsTurnedDown() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "swollenhand-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        try withScratchDefaults { defaults in
            let sounds = SoundPlayer(defaults, folder: folder)
            sounds.use(URL(filePath: #filePath), for: .start)
            #expect(sounds.choice == .touch && !sounds.problem.isEmpty)

            let silence = folder.appending(path: "mine.wav")
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try Self.silentWav.write(to: silence)
            sounds.use(silence, for: .start)
            #expect(sounds.choice == .custom && sounds.problem.isEmpty && sounds.isPlaying)
            #expect(SoundPlayer(defaults, folder: folder).ownName == "mine.wav")
            #expect(try Data(contentsOf: folder.appending(path: "sound.wav")) == Self.silentWav)

            sounds.use(silence, for: .end)
            #expect(SoundPlayer(defaults, folder: folder).ownName == "mine.wav / mine.wav")
            #expect(try Data(contentsOf: folder.appending(path: "sound-end.wav")) == Self.silentWav)

            sounds.use(silence, for: .send)
            #expect(SoundPlayer(defaults, folder: folder).files[.send] == "mine.wav")
            #expect(try Data(contentsOf: folder.appending(path: "sound-send.wav")) == Self.silentWav)
        }
    }

    /// A tenth of a second of nothing, so that the test makes no noise.
    private static let silentWav: Data = {
        func bytes(_ number: some FixedWidthInteger) -> Data { withUnsafeBytes(of: number.littleEndian) { Data($0) } }
        let samples = Data(count: 1600)
        var wav = Data("RIFF".utf8) + bytes(UInt32(36 + samples.count)) + Data("WAVEfmt ".utf8) + bytes(UInt32(16))
        wav += bytes(UInt16(1)) + bytes(UInt16(1)) + bytes(UInt32(8000)) + bytes(UInt32(16000))
        wav += bytes(UInt16(2)) + bytes(UInt16(16)) + Data("data".utf8) + bytes(UInt32(samples.count))
        return wav + samples
    }()
}
