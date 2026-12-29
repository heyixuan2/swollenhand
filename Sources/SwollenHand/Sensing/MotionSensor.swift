import Foundation
import IOKit
import IOKit.hid

/// In g, along the three axes of the Mac. At rest it is gravity.
typealias Acceleration = (x: Double, y: Double, z: Double)

/// The motion sensor built into M2 and later MacBooks, and the M1 Pro and Max ones. Needs no admin password.
final class MotionSensor {
    /// How the sensor is listed: on Apple's own page of device kinds, number 3.
    private static let page = 0xFF00, usage = 3, vendor = 0x5AC
    private static let reportSize = 256

    var onSample: ((Acceleration) -> Void)?
    private var device: IOHIDDevice?
    /// What the drivers were set to before, to be put back in the end.
    private var saved: [(driver: io_registry_entry_t, key: String, value: CFTypeRef?)] = []
    private var samples = 0
    private var watch: Timer?
    private let report = UnsafeMutablePointer<UInt8>.allocate(capacity: reportSize)

    /// False if this Mac has no such sensor.
    func start() -> Bool {
        wake()
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, 0)
        let match = [
            kIOHIDDeviceUsagePageKey: Self.page, kIOHIDDeviceUsageKey: Self.usage, kIOHIDVendorIDKey: Self.vendor,
        ]
        IOHIDManagerSetDeviceMatching(manager, match as CFDictionary)
        guard let found = (IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice>)?.first,
            IOHIDDeviceOpen(found, 0) == kIOReturnSuccess
        else { return false }
        device = found
        listen(to: found)
        watch = .scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.wakeIfSilent() }
        return true
    }

    func stop() {
        watch?.invalidate()
        watch = nil
        if let device { IOHIDDeviceClose(device, 0) }
        for (driver, key, value) in saved {
            IORegistryEntrySetCFProperty(driver, key as CFString, value ?? (0 as CFNumber))
        }
        saved = []
    }

    /// All apps share the one sensor, and any of them can put it to sleep, for example when it quits.
    func wakeIfSilent() {
        if samples == 0 { wake() }
        samples = 0
    }

    /// The sensor sleeps until its driver is told to report, here every 5 ms.
    private func wake() {
        let settings = [("SensorPropertyReportingState", 1), ("SensorPropertyPowerState", 1), ("ReportInterval", 5000)]
        var drivers: io_iterator_t = 0
        IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("AppleSPUHIDDriver"), &drivers)
        defer { IOObjectRelease(drivers) }
        let isFirstTime = saved.isEmpty
        while case let driver = IOIteratorNext(drivers), driver != 0 {
            func property(_ key: String) -> CFTypeRef? {
                IORegistryEntryCreateCFProperty(driver, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
            }
            guard property("PrimaryUsagePage") as? Int == Self.page, property("PrimaryUsage") as? Int == Self.usage
            else {
                IOObjectRelease(driver)
                continue
            }
            for (key, value) in settings {
                if isFirstTime { saved.append((driver, key, property(key))) }
                IORegistryEntrySetCFProperty(driver, key as CFString, value as CFNumber)
            }
        }
    }

    private func listen(to device: IOHIDDevice) {
        let me = Unmanaged.passUnretained(self).toOpaque()
        IOHIDDeviceRegisterInputReportCallback(
            device, report, Self.reportSize,
            { me, _, _, _, _, report, length in
                guard let me, let sample = MotionSensor.sample(in: report, length: length) else { return }
                let sensor = Unmanaged<MotionSensor>.fromOpaque(me).takeUnretainedValue()
                sensor.samples += 1
                sensor.onSample?(sample)
            }, me)
        IOHIDDeviceScheduleWithRunLoop(device, CFRunLoopGetCurrent(), CFRunLoopMode.defaultMode.rawValue)
    }

    /// Three little-endian numbers from the sixth byte on, in 1/65536 g.
    static func sample(in report: UnsafePointer<UInt8>, length: Int) -> Acceleration? {
        guard length >= 18 else { return nil }
        func axis(_ start: Int) -> Double {
            let bits = (0..<4).reduce(UInt32(0)) { $0 | UInt32(report[start + $1]) << (8 * $1) }
            return Double(Int32(bitPattern: bits)) / 65536
        }
        return (axis(6), axis(10), axis(14))
    }
}
