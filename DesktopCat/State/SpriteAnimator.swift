import AppKit

/// Loads and cycles sprite frames for a `PetState`, driving an `NSImageView`.
///
/// Frames are looked up by naming convention in the asset catalog
/// (`"idle_0"`, `"idle_1"`, ... `"irritated_0"`, ...), so real sprite sheets
/// can later replace the placeholder art without any code changes here.
final class SpriteAnimator {

    private let imageView: NSImageView
    private var framesByState: [PetState: [NSImage]] = [:]
    private var currentState: PetState = .idle
    private var frameIndex = 0
    private var timer: Timer?
    private let frameInterval: TimeInterval = 1.0 / 8.0

    init(imageView: NSImageView) {
        self.imageView = imageView
        framesByState[.idle] = Self.loadFrames(for: .idle)
        framesByState[.irritated] = Self.loadFrames(for: .irritated)
        showCurrentFrame()
        startTimerIfNeeded()
    }

    private static func loadFrames(for state: PetState) -> [NSImage] {
        var frames: [NSImage] = []
        var index = 0
        while let image = NSImage(named: "\(state.rawValue)_\(index)") {
            frames.append(image)
            index += 1
        }
        return frames
    }

    func setState(_ state: PetState) {
        guard state != currentState else { return }
        currentState = state
        frameIndex = 0
        showCurrentFrame()
        startTimerIfNeeded()
    }

    private var currentFrames: [NSImage] {
        framesByState[currentState] ?? []
    }

    private func startTimerIfNeeded() {
        timer?.invalidate()
        timer = nil
        guard currentFrames.count > 1 else { return }
        timer = Timer.scheduledTimer(withTimeInterval: frameInterval, repeats: true) { [weak self] _ in
            self?.advanceFrame()
        }
    }

    private func advanceFrame() {
        let frames = currentFrames
        guard !frames.isEmpty else { return }
        frameIndex = (frameIndex + 1) % frames.count
        showCurrentFrame()
    }

    private func showCurrentFrame() {
        let frames = currentFrames
        guard !frames.isEmpty else { return }
        imageView.image = frames[frameIndex]
    }
}
