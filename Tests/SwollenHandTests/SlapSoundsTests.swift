import AppKit
import Testing

@testable import SwollenHand

@Suite struct SlapSoundsTests {
    private static let resources = URL(filePath: #filePath).deletingLastPathComponent()
        .appending(path: "../../Resources/Sounds").standardizedFileURL

    @Test(arguments: SlapSound.builtIn) func everyBuiltInSoundIsThereAndShort(sound: SlapSound) throws {
        let file = Self.resources.appending(path: "\(sound.rawValue).wav")
        let length = try #require(NSSound(contentsOf: file, byReference: true)).duration
        #expect(length > 0.2 && length < 1.2)
    }

    @Test func theChoiceSurvivesARestart() throws {
        try withScratchDefaults { defaults in
            let sounds = SlapSounds(defaults)
            #expect(sounds.choice == .scifi)
            sounds.choose(.off)
            #expect(!sounds.isPlaying)
            #expect(SlapSounds(defaults).choice == .off)
        }
    }

    @Test func anOwnFileIsCopiedAndABadOneIsTurnedDown() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "swollenhand-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        try withScratchDefaults { defaults in
            let sounds = SlapSounds(defaults, folder: folder)
            sounds.use(URL(filePath: #filePath))
            #expect(sounds.choice == .scifi && !sounds.problem.isEmpty)

            let silence = folder.appending(path: "mine.wav")
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try Self.silentWav.write(to: silence)
            sounds.use(silence)
            #expect(sounds.choice == .custom && sounds.problem.isEmpty && sounds.isPlaying)
            #expect(SlapSounds(defaults, folder: folder).fileName == "mine.wav")
            #expect(try Data(contentsOf: folder.appending(path: "sound.wav")) == Self.silentWav)
        }
    }

    /// A tenth of a second of nothing, so that the test makes no noise.
    private static let silentWav: Data = {
        func bytes<T: FixedWidthInteger>(_ n: T) -> Data { withUnsafeBytes(of: n.littleEndian) { Data($0) } }
        let samples = Data(count: 1600)
        var wav = Data("RIFF".utf8) + bytes(UInt32(36 + samples.count)) + Data("WAVEfmt ".utf8) + bytes(UInt32(16))
        wav += bytes(UInt16(1)) + bytes(UInt16(1)) + bytes(UInt32(8000)) + bytes(UInt32(16000))
        wav += bytes(UInt16(2)) + bytes(UInt16(16)) + Data("data".utf8) + bytes(UInt32(samples.count))
        return wav + samples
    }()
}
