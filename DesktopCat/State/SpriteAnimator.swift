import AppKit

/// Loads and cycles sprite frames for a `PetState`, driving an `NSImageView`.
///
/// Frames are looked up by naming convention in the asset catalog
/// (`"idle_0"`, `"idle_1"`, ... `"irritated_0"`, ...), so real sprite sheets
/// can later replace the placeholder art without any code changes here.
final class SpriteAnimator {

    private let imageView: NSImageView
    private var kind: PetKind
    private var framesByState: [PetState: [NSImage]] = [:]
    private var currentState: PetState = .idle
    private var frameIndex = 0
    private var timer: Timer?
    private let frameInterval: TimeInterval = 1.0 / 8.0

    init(imageView: NSImageView, kind: PetKind) {
        self.imageView = imageView
        self.kind = kind
        loadFramesForCurrentKind()
        showCurrentFrame()
        startTimerIfNeeded()
    }

    /// Swaps the entire sprite set in place (e.g. "Change Pet"), resetting
    /// to .idle and restarting the frame timer.
    func switchKind(to newKind: PetKind) {
        guard newKind != kind else { return }
        kind = newKind
        loadFramesForCurrentKind()
        currentState = .idle
        frameIndex = 0
        showCurrentFrame()
        startTimerIfNeeded()
    }

    private func loadFramesForCurrentKind() {
        framesByState[.idle] = Self.loadFrames(kind: kind, state: .idle)
        framesByState[.irritated] = Self.loadFrames(kind: kind, state: .irritated)
    }

    private static func loadFrames(kind: PetKind, state: PetState) -> [NSImage] {
        var frames: [NSImage] = []
        var index = 0
        while let image = NSImage(named: "\(kind.assetPrefix)_\(state.rawValue)_\(index)") {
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
