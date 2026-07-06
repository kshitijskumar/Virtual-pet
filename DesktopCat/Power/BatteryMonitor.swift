import IOKit.ps
import Foundation

/// Watches for low-battery-and-unplugged using IOKit's power source
/// notifications, not a polling timer — the run loop source only fires
/// when macOS itself reports a power source change (plug/unplug, percentage
/// tick, etc.), so there's no periodic wakeup or battery cost of our own.
final class BatteryMonitor {

    private static let lowBatteryThreshold = 10

    private var runLoopSource: CFRunLoopSource?
    private let onLowBatteryChanged: (Bool) -> Void
    private var lastIsLow: Bool?

    init(onLowBatteryChanged: @escaping (Bool) -> Void) {
        self.onLowBatteryChanged = onLowBatteryChanged

        let context = Unmanaged.passUnretained(self).toOpaque()
        guard let source = IOPSNotificationCreateRunLoopSource({ context in
            guard let context = context else { return }
            Unmanaged<BatteryMonitor>.fromOpaque(context).takeUnretainedValue().checkAndNotify()
        }, context)?.takeRetainedValue() else {
            checkAndNotify()
            return
        }

        runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .defaultMode)
        checkAndNotify()
    }

    deinit {
        if let runLoopSource = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .defaultMode)
        }
    }

    private func checkAndNotify() {
        let isLow = Self.isBatteryLowAndUnplugged()
        guard isLow != lastIsLow else { return }
        lastIsLow = isLow
        onLowBatteryChanged(isLow)
    }

    private static func isBatteryLowAndUnplugged() -> Bool {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef] else {
            return false
        }

        for source in sources {
            guard let description = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: AnyObject] else {
                continue
            }
            guard let type = description[kIOPSTypeKey as String] as? String, type == kIOPSInternalBatteryType else {
                continue
            }
            guard let capacity = description[kIOPSCurrentCapacityKey as String] as? Int,
                  let maxCapacity = description[kIOPSMaxCapacityKey as String] as? Int,
                  maxCapacity > 0 else {
                continue
            }

            let percentage = Int((Double(capacity) / Double(maxCapacity)) * 100.0)
            let isOnACPower = (description[kIOPSPowerSourceStateKey as String] as? String) == kIOPSACPowerValue
            return percentage < lowBatteryThreshold && !isOnACPower
        }
        return false
    }
}
