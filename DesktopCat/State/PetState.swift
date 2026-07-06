import Foundation

enum PetState: String, CaseIterable {
    case idle
    case walkLeft = "walk_left"
    case walkRight = "walk_right"
    case sleep
}
