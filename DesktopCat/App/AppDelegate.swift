import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {

    private var panel: PetPanel!
    private var petView: PetView!
    private var statusItem: NSStatusItem!
    private var pickerWindow: PetPickerWindow?
    private var batteryMonitor: BatteryMonitor!
    private var isLowBattery = false

    private let contentSize = CGSize(width: 128, height: 128)

    func applicationDidFinishLaunching(_ notification: Notification) {
        setUpStatusItem()

        if let kind = PetSelectionStore.selectedKind {
            presentPet(kind: kind)
        } else {
            presentPicker(mode: .mandatory) { [weak self] kind in
                PetSelectionStore.selectedKind = kind
                self?.presentPet(kind: kind)
                self?.dismissPicker()
            }
        }

        observeScreenChanges()
        observeWake()
        batteryMonitor = BatteryMonitor { [weak self] isLow in
            self?.isLowBattery = isLow
            self?.petView?.setLowBatteryMode(isLow)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        guard let panel = panel else { return }
        PetPositionStore.save(origin: panel.frame.origin, screen: panel.screen)
    }

    private func presentPet(kind: PetKind) {
        let origin = PetPositionStore.restoreOrigin(windowSize: contentSize)
        panel = PetPanel(contentSize: contentSize, origin: origin)
        petView = PetView(frame: CGRect(origin: .zero, size: contentSize), kind: kind)
        panel.contentView = petView
        panel.orderFrontRegardless()
        petView.setLowBatteryMode(isLowBattery)
    }

    private func presentPicker(mode: PetPickerWindow.Mode, onSelect: @escaping (PetKind) -> Void) {
        if let existing = pickerWindow {
            existing.makeKeyAndOrderFront(nil)
            return
        }
        let window = PetPickerWindow(mode: mode)
        window.onSelect = onSelect
        pickerWindow = window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func dismissPicker() {
        pickerWindow?.close()
        pickerWindow = nil
    }

    private func setUpStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "cat.fill", accessibilityDescription: "Desktop Cat")

        let menu = NSMenu()
        menu.addItem(NSMenuItem(
            title: "Change Pet...",
            action: #selector(changePetTapped),
            keyEquivalent: ""
        ))
        menu.addItem(NSMenuItem(
            title: "Quit Desktop Cat",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        ))
        statusItem.menu = menu
    }

    @objc private func changePetTapped() {
        presentPicker(mode: .changeable) { [weak self] kind in
            guard let self = self else { return }
            PetSelectionStore.selectedKind = kind
            self.petView.animator.switchKind(to: kind)
            self.petView.setLowBatteryMode(self.isLowBattery)
            self.dismissPicker()
        }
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
        guard let panel = panel else { return }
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
        guard let panel = panel else { return }
        panel.orderFrontRegardless()
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.level = .floating
    }
}
