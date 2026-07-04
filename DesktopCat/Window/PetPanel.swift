import AppKit

/// Borderless, transparent, always-on-top panel that hosts the cat sprite.
/// Non-activating so clicking/dragging it never steals focus from the
/// frontmost app.
final class PetPanel: NSPanel {

    init(contentSize: CGSize, origin: CGPoint) {
        let frame = CGRect(origin: origin, size: contentSize)
        super.init(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isMovableByWindowBackground = false
        isReleasedWhenClosed = false
        ignoresMouseEvents = false
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
