import AppKit
import CoreAudio

/// Tells which apps are recording. macOS keeps that list; no microphone is opened and nothing is heard.
enum Microphone {
    struct User: Equatable { var bundle: String, path: String }

    /// True if the app, or a helper that belongs to it, records right now: then a slap ends the dictation.
    static func isUsed(by app: String, among users: [User] = users(), at place: URL? = nil) -> Bool {
        let folder = (place ?? NSWorkspace.shared.urlForApplication(withBundleIdentifier: app)).map { $0.path + "/" }
        return users.contains { user in
            user.bundle == app || user.bundle.hasPrefix(app + ".") || folder.map(user.path.hasPrefix) == true
        }
    }

    static func users() -> [User] {
        processes().filter { value(of: $0, kAudioProcessPropertyIsRunningInput, UInt32(0)) == 1 }.map { process in
            let bundle = value(of: process, kAudioProcessPropertyBundleID, "" as CFString) as String?
            let pid = value(of: process, kAudioProcessPropertyPID, pid_t(0))
            return User(bundle: bundle ?? "", path: pid.map(path) ?? "")
        }
    }

    private static func path(of pid: pid_t) -> String {
        var text = [CChar](repeating: 0, count: Int(MAXPATHLEN))
        return proc_pidpath(pid, &text, UInt32(text.count)) > 0 ? String(cString: text) : ""
    }

    private static func processes() -> [AudioObjectID] {
        let system = AudioObjectID(kAudioObjectSystemObject)
        var address = address(kAudioHardwarePropertyProcessObjectList)
        var bytes: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &bytes) == noErr else { return [] }
        var all = [AudioObjectID](repeating: 0, count: Int(bytes) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(system, &address, 0, nil, &bytes, &all) == noErr else { return [] }
        return all
    }

    private static func value<T>(of object: AudioObjectID, _ selector: AudioObjectPropertySelector, _ empty: T) -> T? {
        var address = address(selector)
        var value = empty
        var bytes = UInt32(MemoryLayout<T>.size)
        let status = withUnsafeMutablePointer(to: &value) {
            AudioObjectGetPropertyData(object, &address, 0, nil, &bytes, $0)
        }
        return status == noErr ? value : nil
    }

    private static func address(_ selector: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
        .init(
            mSelector: selector, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
    }
}
