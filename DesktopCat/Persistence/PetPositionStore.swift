import AppKit

/// Persists the pet's last window origin and display across launches,
/// and provides the screen-bounds clamping helper used during drag.
enum PetPositionStore {

    private static let originXKey = "PetPositionStore.originX"
    private static let originYKey = "PetPositionStore.originY"
    private static let displayIDKey = "PetPositionStore.displayID"

    private static let defaultMargin: CGFloat = 40

    /// The display containing the menu bar — the true primary display,
    /// used as the fallback whenever there's no valid saved state.
    static var primaryScreen: NSScreen {
        NSScreen.screens.first ?? NSScreen.main!
    }

    static func displayID(for screen: NSScreen) -> CGDirectDisplayID? {
        screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
    }

    /// Determines where the pet window should be placed on launch:
    /// restores the saved origin/display if that display is still connected,
    /// otherwise falls back to a default position on the primary display.
    static func restoreOrigin(windowSize: CGSize) -> CGPoint {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: displayIDKey) != nil {
            let savedDisplayID = CGDirectDisplayID(defaults.integer(forKey: displayIDKey))
            if let screen = NSScreen.screens.first(where: { displayID(for: $0) == savedDisplayID }) {
                let saved = CGPoint(x: defaults.double(forKey: originXKey), y: defaults.double(forKey: originYKey))
                return clamp(saved, windowSize: windowSize, screen: screen)
            }
        }
        return defaultOrigin(windowSize: windowSize)
    }

    static func defaultOrigin(windowSize: CGSize) -> CGPoint {
        let screen = primaryScreen
        let visible = screen.visibleFrame
        let origin = CGPoint(
            x: visible.maxX - windowSize.width - defaultMargin,
            y: visible.minY + defaultMargin
        )
        return clamp(origin, windowSize: windowSize, screen: screen)
    }

    static func save(origin: CGPoint, screen: NSScreen?) {
        guard let screen = screen, let displayID = displayID(for: screen) else { return }
        let defaults = UserDefaults.standard
        defaults.set(Double(origin.x), forKey: originXKey)
        defaults.set(Double(origin.y), forKey: originYKey)
        defaults.set(Int(displayID), forKey: displayIDKey)
    }

    /// Clamps `origin` so a window of `windowSize` stays fully within
    /// the given screen's visible frame.
    static func clamp(_ origin: CGPoint, windowSize: CGSize, screen: NSScreen) -> CGPoint {
        let visible = screen.visibleFrame
        let minX = visible.minX
        let maxX = visible.maxX - windowSize.width
        let minY = visible.minY
        let maxY = visible.maxY - windowSize.height

        let x = maxX >= minX ? min(max(origin.x, minX), maxX) : visible.minX
        let y = maxY >= minY ? min(max(origin.y, minY), maxY) : visible.minY
        return CGPoint(x: x, y: y)
    }

    /// Best-effort screen lookup for a global screen-coordinate point,
    /// falling back to the given screen if the point isn't on any display.
    static func screen(containing point: CGPoint, fallback: NSScreen?) -> NSScreen {
        NSScreen.screens.first(where: { $0.frame.contains(point) }) ?? fallback ?? primaryScreen
    }
}
