import Foundation
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(DeveloperToolsSupport)
import DeveloperToolsSupport
#endif

#if SWIFT_PACKAGE
private let resourceBundle = Foundation.Bundle.module
#else
private class ResourceBundleClass {}
private let resourceBundle = Foundation.Bundle(for: ResourceBundleClass.self)
#endif

// MARK: - Color Symbols -

@available(iOS 11.0, macOS 10.13, tvOS 11.0, *)
extension ColorResource {

}

// MARK: - Image Symbols -

@available(iOS 11.0, macOS 10.7, tvOS 11.0, *)
extension ImageResource {

    /// The "bunny_idle_0" asset catalog image resource.
    static let bunnyIdle0 = ImageResource(name: "bunny_idle_0", bundle: resourceBundle)

    /// The "bunny_idle_1" asset catalog image resource.
    static let bunnyIdle1 = ImageResource(name: "bunny_idle_1", bundle: resourceBundle)

    /// The "cat_idle_0" asset catalog image resource.
    static let catIdle0 = ImageResource(name: "cat_idle_0", bundle: resourceBundle)

    /// The "cat_idle_1" asset catalog image resource.
    static let catIdle1 = ImageResource(name: "cat_idle_1", bundle: resourceBundle)

    /// The "cat_sleep_0" asset catalog image resource.
    static let catSleep0 = ImageResource(name: "cat_sleep_0", bundle: resourceBundle)

    /// The "cat_sleep_1" asset catalog image resource.
    static let catSleep1 = ImageResource(name: "cat_sleep_1", bundle: resourceBundle)

    /// The "cat_walk_left_0" asset catalog image resource.
    static let catWalkLeft0 = ImageResource(name: "cat_walk_left_0", bundle: resourceBundle)

    /// The "cat_walk_left_1" asset catalog image resource.
    static let catWalkLeft1 = ImageResource(name: "cat_walk_left_1", bundle: resourceBundle)

    /// The "cat_walk_left_2" asset catalog image resource.
    static let catWalkLeft2 = ImageResource(name: "cat_walk_left_2", bundle: resourceBundle)

    /// The "cat_walk_left_3" asset catalog image resource.
    static let catWalkLeft3 = ImageResource(name: "cat_walk_left_3", bundle: resourceBundle)

    /// The "cat_walk_left_4" asset catalog image resource.
    static let catWalkLeft4 = ImageResource(name: "cat_walk_left_4", bundle: resourceBundle)

    /// The "cat_walk_left_5" asset catalog image resource.
    static let catWalkLeft5 = ImageResource(name: "cat_walk_left_5", bundle: resourceBundle)

    /// The "cat_walk_left_6" asset catalog image resource.
    static let catWalkLeft6 = ImageResource(name: "cat_walk_left_6", bundle: resourceBundle)

    /// The "cat_walk_right_0" asset catalog image resource.
    static let catWalkRight0 = ImageResource(name: "cat_walk_right_0", bundle: resourceBundle)

    /// The "cat_walk_right_1" asset catalog image resource.
    static let catWalkRight1 = ImageResource(name: "cat_walk_right_1", bundle: resourceBundle)

    /// The "cat_walk_right_2" asset catalog image resource.
    static let catWalkRight2 = ImageResource(name: "cat_walk_right_2", bundle: resourceBundle)

    /// The "cat_walk_right_3" asset catalog image resource.
    static let catWalkRight3 = ImageResource(name: "cat_walk_right_3", bundle: resourceBundle)

    /// The "cat_walk_right_4" asset catalog image resource.
    static let catWalkRight4 = ImageResource(name: "cat_walk_right_4", bundle: resourceBundle)

    /// The "cat_walk_right_5" asset catalog image resource.
    static let catWalkRight5 = ImageResource(name: "cat_walk_right_5", bundle: resourceBundle)

    /// The "cat_walk_right_6" asset catalog image resource.
    static let catWalkRight6 = ImageResource(name: "cat_walk_right_6", bundle: resourceBundle)

    /// The "chick_idle_0" asset catalog image resource.
    static let chickIdle0 = ImageResource(name: "chick_idle_0", bundle: resourceBundle)

    /// The "chick_idle_1" asset catalog image resource.
    static let chickIdle1 = ImageResource(name: "chick_idle_1", bundle: resourceBundle)

    /// The "dog_idle_0" asset catalog image resource.
    static let dogIdle0 = ImageResource(name: "dog_idle_0", bundle: resourceBundle)

    /// The "dog_idle_1" asset catalog image resource.
    static let dogIdle1 = ImageResource(name: "dog_idle_1", bundle: resourceBundle)

}

// MARK: - Backwards Deployment Support -

/// A color resource.
struct ColorResource: Swift.Hashable, Swift.Sendable {

    /// An asset catalog color resource name.
    fileprivate let name: Swift.String

    /// An asset catalog color resource bundle.
    fileprivate let bundle: Foundation.Bundle

    /// Initialize a `ColorResource` with `name` and `bundle`.
    init(name: Swift.String, bundle: Foundation.Bundle) {
        self.name = name
        self.bundle = bundle
    }

}

/// An image resource.
struct ImageResource: Swift.Hashable, Swift.Sendable {

    /// An asset catalog image resource name.
    fileprivate let name: Swift.String

    /// An asset catalog image resource bundle.
    fileprivate let bundle: Foundation.Bundle

    /// Initialize an `ImageResource` with `name` and `bundle`.
    init(name: Swift.String, bundle: Foundation.Bundle) {
        self.name = name
        self.bundle = bundle
    }

}

#if canImport(AppKit)
@available(macOS 10.13, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// Initialize a `NSColor` with a color resource.
    convenience init(resource: ColorResource) {
        self.init(named: NSColor.Name(resource.name), bundle: resource.bundle)!
    }

}

protocol _ACResourceInitProtocol {}
extension AppKit.NSImage: _ACResourceInitProtocol {}

@available(macOS 10.7, *)
@available(macCatalyst, unavailable)
extension _ACResourceInitProtocol {

    /// Initialize a `NSImage` with an image resource.
    init(resource: ImageResource) {
        self = resource.bundle.image(forResource: NSImage.Name(resource.name))! as! Self
    }

}
#endif

#if canImport(UIKit)
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    /// Initialize a `UIColor` with a color resource.
    convenience init(resource: ColorResource) {
#if !os(watchOS)
        self.init(named: resource.name, in: resource.bundle, compatibleWith: nil)!
#else
        self.init()
#endif
    }

}

@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// Initialize a `UIImage` with an image resource.
    convenience init(resource: ImageResource) {
#if !os(watchOS)
        self.init(named: resource.name, in: resource.bundle, compatibleWith: nil)!
#else
        self.init()
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Color {

    /// Initialize a `Color` with a color resource.
    init(_ resource: ColorResource) {
        self.init(resource.name, bundle: resource.bundle)
    }

}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Image {

    /// Initialize an `Image` with an image resource.
    init(_ resource: ImageResource) {
        self.init(resource.name, bundle: resource.bundle)
    }

}
#endif