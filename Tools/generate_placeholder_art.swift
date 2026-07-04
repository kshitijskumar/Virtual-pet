import AppKit

// Regenerates the placeholder sprite PNGs for every PetKind directly into
// Assets.xcassets. Dev-only tool, not part of the Xcode target.
// Run with: swift Tools/generate_placeholder_art.swift <path-to-Assets.xcassets>

let size = CGSize(width: 128, height: 128)

enum Kind: String, CaseIterable {
    case cat, dog, bunny, chick
}

func idleColor(for kind: Kind) -> NSColor {
    switch kind {
    case .cat: return NSColor(calibratedRed: 0.55, green: 0.45, blue: 0.75, alpha: 1.0)
    case .dog: return NSColor(calibratedRed: 0.78, green: 0.60, blue: 0.36, alpha: 1.0)
    case .bunny: return NSColor(calibratedRed: 0.93, green: 0.85, blue: 0.88, alpha: 1.0)
    case .chick: return NSColor(calibratedRed: 0.98, green: 0.85, blue: 0.20, alpha: 1.0)
    }
}

let irritatedColor = NSColor(calibratedRed: 0.85, green: 0.35, blue: 0.30, alpha: 1.0)

func drawEars(kind: Kind, bodyRect: CGRect, bob: CGFloat, color: NSColor, outline: NSColor) {
    switch kind {
    case .cat:
        let earL = NSBezierPath()
        earL.move(to: CGPoint(x: 32, y: 84 - bob))
        earL.line(to: CGPoint(x: 40, y: 112 - bob))
        earL.line(to: CGPoint(x: 56, y: 88 - bob))
        earL.close()
        let earR = NSBezierPath()
        earR.move(to: CGPoint(x: 96, y: 84 - bob))
        earR.line(to: CGPoint(x: 88, y: 112 - bob))
        earR.line(to: CGPoint(x: 72, y: 88 - bob))
        earR.close()
        color.setFill(); outline.setStroke()
        earL.lineWidth = 3; earR.lineWidth = 3
        earL.fill(); earL.stroke()
        earR.fill(); earR.stroke()

    case .dog:
        // Floppy oval ears hanging down the sides.
        let earL = NSBezierPath(ovalIn: CGRect(x: 14, y: 50 - bob, width: 26, height: 44))
        let earR = NSBezierPath(ovalIn: CGRect(x: 88, y: 50 - bob, width: 26, height: 44))
        color.blended(withFraction: 0.2, of: .black)?.setFill() ?? color.setFill()
        outline.setStroke()
        earL.lineWidth = 3; earR.lineWidth = 3
        earL.fill(); earL.stroke()
        earR.fill(); earR.stroke()

    case .bunny:
        // Tall rounded ears sticking straight up.
        let earL = NSBezierPath(roundedRect: CGRect(x: 40, y: 96 - bob, width: 14, height: 40), xRadius: 7, yRadius: 7)
        let earR = NSBezierPath(roundedRect: CGRect(x: 74, y: 96 - bob, width: 14, height: 40), xRadius: 7, yRadius: 7)
        color.setFill(); outline.setStroke()
        earL.lineWidth = 3; earR.lineWidth = 3
        earL.fill(); earL.stroke()
        earR.fill(); earR.stroke()

    case .chick:
        // No ears — small wing nub instead, drawn after body separately.
        break
    }
}

func drawExtras(kind: Kind, bob: CGFloat) {
    switch kind {
    case .chick:
        // Beak
        let beak = NSBezierPath()
        beak.move(to: CGPoint(x: 58, y: 62 - bob))
        beak.line(to: CGPoint(x: 70, y: 62 - bob))
        beak.line(to: CGPoint(x: 64, y: 54 - bob))
        beak.close()
        NSColor(calibratedRed: 0.90, green: 0.55, blue: 0.10, alpha: 1.0).setFill()
        beak.fill()

        // Wing nub
        let wing = NSBezierPath(ovalIn: CGRect(x: 84, y: 48 - bob, width: 18, height: 24))
        idleColor(for: .chick).blended(withFraction: 0.15, of: .black)?.setFill()
        wing.fill()
    default:
        break
    }
}

func drawPet(kind: Kind, irritated: Bool, bob: CGFloat) -> NSImage {
    let image = NSImage(size: size)
    image.lockFocus()
    defer { image.unlockFocus() }
    guard let ctx = NSGraphicsContext.current?.cgContext else { return image }
    ctx.clear(CGRect(origin: .zero, size: size))

    let bodyColor = irritated ? irritatedColor : idleColor(for: kind)
    let outline = NSColor.black.withAlphaComponent(0.7)
    let bodyRect = CGRect(x: 20, y: 20 - bob, width: 88, height: 88)

    drawEars(kind: kind, bodyRect: bodyRect, bob: bob, color: bodyColor, outline: outline)

    let bodyPath = NSBezierPath(ovalIn: bodyRect)
    bodyPath.lineWidth = 3
    bodyColor.setFill()
    bodyPath.fill()
    outline.setStroke()
    bodyPath.stroke()

    drawExtras(kind: kind, bob: bob)

    // Eyes
    let eyeY: CGFloat = 68 - bob
    if irritated {
        NSColor.black.setStroke()
        let lEye = NSBezierPath()
        lEye.lineWidth = 4
        lEye.move(to: CGPoint(x: 44, y: eyeY - 4))
        lEye.line(to: CGPoint(x: 56, y: eyeY + 4))
        lEye.stroke()
        let rEye = NSBezierPath()
        rEye.lineWidth = 4
        rEye.move(to: CGPoint(x: 84, y: eyeY - 4))
        rEye.line(to: CGPoint(x: 72, y: eyeY + 4))
        rEye.stroke()
    } else {
        NSColor.black.setFill()
        NSBezierPath(ovalIn: CGRect(x: 46, y: eyeY - 4, width: 10, height: 10)).fill()
        NSBezierPath(ovalIn: CGRect(x: 72, y: eyeY - 4, width: 10, height: 10)).fill()
    }

    // Mouth
    let mouthY: CGFloat = 48 - bob
    let mouth = NSBezierPath()
    mouth.lineWidth = 3
    NSColor.black.setStroke()
    if irritated {
        mouth.move(to: CGPoint(x: 50, y: mouthY))
        mouth.line(to: CGPoint(x: 56, y: mouthY + 6))
        mouth.line(to: CGPoint(x: 62, y: mouthY))
        mouth.line(to: CGPoint(x: 68, y: mouthY + 6))
        mouth.line(to: CGPoint(x: 74, y: mouthY))
    } else {
        mouth.move(to: CGPoint(x: 52, y: mouthY + 4))
        mouth.curve(to: CGPoint(x: 76, y: mouthY + 4), controlPoint1: CGPoint(x: 60, y: mouthY - 4), controlPoint2: CGPoint(x: 68, y: mouthY - 4))
    }
    mouth.stroke()

    // Whiskers (skip for chick, keep for others for visual consistency)
    if kind != .chick {
        NSColor.black.withAlphaComponent(0.5).setStroke()
        let whiskerY = mouthY + 10
        for dy: CGFloat in [-6, 0, 6] {
            let left = NSBezierPath()
            left.lineWidth = 1.5
            left.move(to: CGPoint(x: 22, y: whiskerY + dy))
            left.line(to: CGPoint(x: 44, y: whiskerY + dy * 0.5))
            left.stroke()
            let right = NSBezierPath()
            right.lineWidth = 1.5
            right.move(to: CGPoint(x: 106, y: whiskerY + dy))
            right.line(to: CGPoint(x: 84, y: whiskerY + dy * 0.5))
            right.stroke()
        }
    }

    return image
}

func savePNG(_ image: NSImage, to path: String) {
    guard let tiff = image.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let pngData = rep.representation(using: .png, properties: [:]) else {
        fatalError("Failed to encode PNG for \(path)")
    }
    do {
        try pngData.write(to: URL(fileURLWithPath: path))
        print("Wrote \(path)")
    } catch {
        fatalError("Failed to write \(path): \(error)")
    }
}

func writeImageset(assetsDir: String, name: String, image: NSImage) {
    let fm = FileManager.default
    let dir = "\(assetsDir)/\(name).imageset"
    try? fm.createDirectory(atPath: dir, withIntermediateDirectories: true)
    savePNG(image, to: "\(dir)/\(name).png")

    let contents = """
    {
      "images" : [
        {
          "filename" : "\(name).png",
          "idiom" : "universal",
          "scale" : "1x"
        },
        {
          "idiom" : "universal",
          "scale" : "2x"
        },
        {
          "idiom" : "universal",
          "scale" : "3x"
        }
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }
    """
    try? contents.write(toFile: "\(dir)/Contents.json", atomically: true, encoding: .utf8)
}

guard CommandLine.arguments.count > 1 else {
    fatalError("Usage: swift generate_placeholder_art.swift <path-to-Assets.xcassets>")
}
let assetsDir = CommandLine.arguments[1]

// Only generate the new kinds by default (cat already exists and is hand-tuned).
let kindsToGenerate: [Kind] = [.dog, .bunny, .chick]

for kind in kindsToGenerate {
    let idle0 = drawPet(kind: kind, irritated: false, bob: 0)
    let idle1 = drawPet(kind: kind, irritated: false, bob: 4)
    let irritated0 = drawPet(kind: kind, irritated: true, bob: 0)
    let irritated1 = drawPet(kind: kind, irritated: true, bob: -3)

    writeImageset(assetsDir: assetsDir, name: "\(kind.rawValue)_idle_0", image: idle0)
    writeImageset(assetsDir: assetsDir, name: "\(kind.rawValue)_idle_1", image: idle1)
    writeImageset(assetsDir: assetsDir, name: "\(kind.rawValue)_irritated_0", image: irritated0)
    writeImageset(assetsDir: assetsDir, name: "\(kind.rawValue)_irritated_1", image: irritated1)
}
