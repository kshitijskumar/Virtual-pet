import AppKit

enum PetKind: String, CaseIterable {
    case cat, dog, bunny, chick

    var assetPrefix: String { rawValue }

    var displayName: String {
        switch self {
        case .cat: return "Cat"
        case .dog: return "Dog"
        case .bunny: return "Bunny"
        case .chick: return "Chick"
        }
    }

    var previewImage: NSImage? {
        NSImage(named: "\(assetPrefix)_idle_0")
    }
}
