import AppKit

/// Hosts the sprite image view and handles the drag interaction, switching
/// to a walk animation facing the drag direction while moving. Also displays
/// a sleep animation when told the battery is low and unplugged.
final class PetView: NSView {

    let imageView: NSImageView
    let animator: SpriteAnimator

    private var dragStartScreenLocation: CGPoint = .zero
    private var dragStartWindowOrigin: CGPoint = .zero
    private var lastDragLocation: CGPoint = .zero
    private var isDragging = false
    private var isLowBattery = false

    /// Below this horizontal movement per drag event, direction is treated as
    /// unchanged rather than flip-flopping on jitter or pure vertical movement.
    private let directionThreshold: CGFloat = 0.5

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

    /// Applies (or clears) the low-battery sleep display. While actively being
    /// dragged, the change is deferred until `mouseUp` so it doesn't fight the
    /// walk animation mid-gesture.
    func setLowBatteryMode(_ isLow: Bool) {
        isLowBattery = isLow
        guard !isDragging else { return }
        animator.setState(isLow ? .sleep : .idle)
    }

    override func mouseDown(with event: NSEvent) {
        guard let window = window else { return }
        isDragging = true
        dragStartScreenLocation = NSEvent.mouseLocation
        dragStartWindowOrigin = window.frame.origin
        lastDragLocation = dragStartScreenLocation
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

        let horizontalDelta = current.x - lastDragLocation.x
        if horizontalDelta > directionThreshold {
            animator.setState(.walkRight)
        } else if horizontalDelta < -directionThreshold {
            animator.setState(.walkLeft)
        }
        lastDragLocation = current
    }

    override func mouseUp(with event: NSEvent) {
        guard let window = window else { return }
        isDragging = false
        animator.setState(isLowBattery ? .sleep : .idle)
        PetPositionStore.save(origin: window.frame.origin, screen: window.screen)
    }
}
