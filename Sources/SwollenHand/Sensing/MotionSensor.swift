import Foundation
import IOKit
import IOKit.hid

/// The motion sensor built into M2 and later MacBooks, and the M1 Pro and Max ones. Needs no admin password.
final class MotionSensor {
    var onSample: (((Double, Double, Double)) -> Void)?
    private var device: IOHIDDevice?
    private var saved: [(io_registry_entry_t, String, CFTypeRef?)] = []
    private let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 256)

    func start() -> Bool {
        var it: io_iterator_t = 0
        IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("AppleSPUHIDDriver"), &it)
        while case let s = IOIteratorNext(it), s != 0 {
            func get(_ k: String) -> CFTypeRef? {
                IORegistryEntryCreateCFProperty(s, k as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
            }
            guard (get("PrimaryUsagePage") as? Int) == 0xFF00, (get("PrimaryUsage") as? Int) == 3 else { continue }
            for (k, v) in [
                ("SensorPropertyReportingState", 1), ("SensorPropertyPowerState", 1), ("ReportInterval", 5000),
            ] {
                saved.append((s, k, get(k)))
                IORegistryEntrySetCFProperty(s, k as CFString, v as CFNumber)
            }
        }
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, 0)
        let match = [kIOHIDDeviceUsagePageKey: 0xFF00, kIOHIDDeviceUsageKey: 3, kIOHIDVendorIDKey: 0x5ac]
        IOHIDManagerSetDeviceMatching(manager, match as CFDictionary)
        guard let d = (IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice>)?.first,
            IOHIDDeviceOpen(d, 0) == kIOReturnSuccess
        else { return false }
        device = d
        let me = Unmanaged.passUnretained(self).toOpaque()
        IOHIDDeviceRegisterInputReportCallback(
            d, buffer, 256,
            { ctx, _, _, _, _, b, len in
                guard let ctx, len >= 18 else { return }
                func axis(_ o: Int) -> Double {
                    let raw = UInt32(b[o]) | UInt32(b[o + 1]) << 8 | UInt32(b[o + 2]) << 16 | UInt32(b[o + 3]) << 24
                    return Double(Int32(bitPattern: raw)) / 65536
                }
                Unmanaged<MotionSensor>.fromOpaque(ctx).takeUnretainedValue().onSample?((axis(6), axis(10), axis(14)))
            }, me)
        IOHIDDeviceScheduleWithRunLoop(d, CFRunLoopGetCurrent(), CFRunLoopMode.defaultMode.rawValue)
        return true
    }

    func stop() {
        if let d = device { IOHIDDeviceClose(d, 0) }
        for (s, k, old) in saved { IORegistryEntrySetCFProperty(s, k as CFString, old ?? (0 as CFNumber)) }
        saved = []
    }
}
