import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {

    private var panel: PetPanel!
    private var petView: PetView!
    private var statusItem: NSStatusItem!

    private let contentSize = CGSize(width: 128, height: 128)

    func applicationDidFinishLaunching(_ notification: Notification) {
        let origin = PetPositionStore.restoreOrigin(windowSize: contentSize)

        panel = PetPanel(contentSize: contentSize, origin: origin)
        petView = PetView(frame: CGRect(origin: .zero, size: contentSize))
        panel.contentView = petView
        panel.orderFrontRegardless()

        setUpStatusItem()
        observeScreenChanges()
        observeWake()
    }

    func applicationWillTerminate(_ notification: Notification) {
        PetPositionStore.save(origin: panel.frame.origin, screen: panel.screen)
    }

    private func setUpStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "cat.fill", accessibilityDescription: "Desktop Cat")

        let menu = NSMenu()
        menu.addItem(NSMenuItem(
            title: "Quit Desktop Cat",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        ))
        statusItem.menu = menu
    }

    /// Reposition onto a remaining display if the pet's current screen
    /// is disconnected (e.g. an external monitor unplugged).
    private func observeScreenChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersDidChange),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    @objc private func screenParametersDidChange() {
        guard let currentScreen = panel.screen, NSScreen.screens.contains(currentScreen) else {
            let origin = PetPositionStore.defaultOrigin(windowSize: contentSize)
            panel.setFrameOrigin(origin)
            PetPositionStore.save(origin: origin, screen: panel.screen)
            return
        }
    }

    /// Guard against AppKit window-ordering quirks where floating,
    /// non-activating panels can lose window-server ordering after sleep.
    private func observeWake() {
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(screensDidWake),
            name: NSWorkspace.screensDidWakeNotification,
            object: nil
        )
    }

    @objc private func screensDidWake() {
        panel.orderFrontRegardless()
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.level = .floating
    }
}
