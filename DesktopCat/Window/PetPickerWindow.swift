import AppKit

/// Lets the user choose a `PetKind`. Shown mandatorily (no close button) on
/// first launch, or reopened later as a cancelable window via "Change Pet...".
final class PetPickerWindow: NSWindow, NSWindowDelegate {

    enum Mode {
        case mandatory
        case changeable
    }

    private let mode: Mode
    var onSelect: ((PetKind) -> Void)?

    init(mode: Mode) {
        self.mode = mode
        var styleMask: NSWindow.StyleMask = [.titled]
        if mode == .changeable {
            styleMask.insert(.closable)
        }

        super.init(
            contentRect: CGRect(x: 0, y: 0, width: 560, height: 220),
            styleMask: styleMask,
            backing: .buffered,
            defer: false
        )

        title = "Choose Your Pet"
        isReleasedWhenClosed = false
        center()
        delegate = self
        contentView = Self.makeContentView(onTileClicked: { [weak self] kind in
            self?.onSelect?(kind)
        })
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        mode == .changeable
    }

    private static func makeContentView(onTileClicked: @escaping (PetKind) -> Void) -> NSView {
        let stack = NSStackView()
        stack.orientation = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 16
        stack.edgeInsets = NSEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)

        for kind in PetKind.allCases {
            let button = PetTileButton(kind: kind, onClick: onTileClicked)
            stack.addArrangedSubview(button)
        }

        return stack
    }
}

/// A single clickable tile in the picker showing a pet's preview + name.
private final class PetTileButton: NSButton {
    private let kind: PetKind
    private let onClick: (PetKind) -> Void

    init(kind: PetKind, onClick: @escaping (PetKind) -> Void) {
        self.kind = kind
        self.onClick = onClick
        super.init(frame: .zero)
        image = kind.previewImage
        imagePosition = .imageAbove
        title = kind.displayName
        isBordered = false
        bezelStyle = .shadowlessSquare
        target = self
        action = #selector(tapped)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func tapped() {
        onClick(kind)
    }
}
