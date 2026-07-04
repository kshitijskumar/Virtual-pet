import AppKit

/// Hosts the sprite image view and handles the drag-to-irritate interaction.
final class PetView: NSView {

    let imageView: NSImageView
    let animator: SpriteAnimator

    private var dragStartScreenLocation: CGPoint = .zero
    private var dragStartWindowOrigin: CGPoint = .zero

    init(frame frameRect: NSRect, kind: PetKind) {
        imageView = NSImageView(frame: NSRect(origin: .zero, size: frameRect.size))
        imageView.imageScaling = .scaleProportionallyUpOrDown
        animator = SpriteAnimator(imageView: imageView, kind: kind)
        super.init(frame: frameRect)
        addSubview(imageView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Ensure this view (not the image subview) receives all mouse events,
    /// so drag handling can't be bypassed by hit-testing into a subview.
    override func hitTest(_ point: NSPoint) -> NSView? {
        return self
    }

    override func mouseDown(with event: NSEvent) {
        guard let window = window else { return }
        dragStartScreenLocation = NSEvent.mouseLocation
        dragStartWindowOrigin = window.frame.origin
        animator.setState(.irritated)
    }

    override func mouseDragged(with event: NSEvent) {
        guard let window = window else { return }
        let current = NSEvent.mouseLocation
        let delta = CGPoint(
            x: current.x - dragStartScreenLocation.x,
            y: current.y - dragStartScreenLocation.y
        )
        let proposedOrigin = CGPoint(
            x: dragStartWindowOrigin.x + delta.x,
            y: dragStartWindowOrigin.y + delta.y
        )
        let screen = PetPositionStore.screen(containing: current, fallback: window.screen)
        let clamped = PetPositionStore.clamp(proposedOrigin, windowSize: window.frame.size, screen: screen)
        window.setFrameOrigin(clamped)
    }

    override func mouseUp(with event: NSEvent) {
        guard let window = window else { return }
        animator.setState(.idle)
        PetPositionStore.save(origin: window.frame.origin, screen: window.screen)
    }
}
