import Foundation

/// Persists which `PetKind` the user has chosen, following the same
/// static-enum-over-UserDefaults pattern as `PetPositionStore`.
enum PetSelectionStore {

    private static let selectedKindKey = "PetSelectionStore.selectedKind"

    static var hasSelection: Bool {
        UserDefaults.standard.string(forKey: selectedKindKey) != nil
    }

    static var selectedKind: PetKind? {
        get {
            UserDefaults.standard.string(forKey: selectedKindKey).flatMap(PetKind.init(rawValue:))
        }
        set {
            UserDefaults.standard.set(newValue?.rawValue, forKey: selectedKindKey)
        }
    }
}
