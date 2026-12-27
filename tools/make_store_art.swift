// Composes the App Store header and search pictures from the game's own art, with Apple's SVG renderer.
// swift tools/make_store_art.swift OUT_DIR [--guides]      (--guides outlines Apple's safe area, for checking only)
import AppKit

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let art = root.appendingPathComponent("chopit iOS/Art.xcassets")
let out = URL(fileURLWithPath: CommandLine.arguments[1])
let showsGuides = CommandLine.arguments.contains("--guides")

func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

/// Draws one picture. Positions count from the top left, as in Apple's templates.
func compose(_ name: String, _ width: CGFloat, _ height: CGFloat, safe: CGRect, _ draw: () -> Void) throws {
    let bitmap = CGContext(data: nil, width: Int(width), height: Int(height), bitsPerComponent: 8, bytesPerRow: 0,
                           space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    bitmap.translateBy(x: 0, y: height)
    bitmap.scaleBy(x: 1, y: -1)
    bitmap.interpolationQuality = .high
    NSGraphicsContext.current = NSGraphicsContext(cgContext: bitmap, flipped: true)
    draw()
    if showsGuides {
        NSColor.red.setStroke()
        let guide = NSBezierPath(rect: safe)
        guide.lineWidth = 8
        guide.stroke()
    }
    let png = NSBitmapImageRep(cgImage: bitmap.makeImage()!).representation(using: .png, properties: [:])!
    try png.write(to: out.appendingPathComponent("\(name).png"))
}

func fill(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: NSColor, radius: CGFloat = 0) {
    c.setFill()
    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: radius, yRadius: radius).fill()
}

/// `x` is the middle and `bottom` the lower edge.
func put(_ name: String, x: CGFloat, bottom: CGFloat, width: CGFloat, turn: CGFloat = 0) {
    guard let image = NSImage(contentsOf: art.appendingPathComponent("\(name).imageset/\(name).svg")) else { fatalError("No picture \(name)") }
    let height = width * image.size.height / image.size.width
    NSGraphicsContext.saveGraphicsState()
    let move = NSAffineTransform()
    move.translateX(by: x, yBy: bottom - height / 2)
    move.rotate(byDegrees: turn)
    move.concat()
    image.draw(in: NSRect(x: -width / 2, y: -height / 2, width: width, height: height), from: .zero, operation: .sourceOver,
               fraction: 1, respectFlipped: true, hints: nil)
    NSGraphicsContext.restoreGraphicsState()
}

func friend(_ name: String, _ mood: String, x: CGFloat, bottom: CGFloat, width: CGFloat) {
    put("guest_\(name)_body", x: x, bottom: bottom, width: width)
    put("guest_\(name)_\(mood)", x: x, bottom: bottom, width: width)
}

/// The kitchen wall, as in `Backdrop`.
func wall(_ width: CGFloat, _ height: CGFloat, scale k: CGFloat) {
    fill(0, 0, width, height, color(0xEFE6D8))
    for row in 0...Int(height / (80 * k)) {
        for column in -1...Int(width / (136 * k)) {
            let shift: CGFloat = row % 2 == 0 ? 4 : 72
            fill((CGFloat(column) * 136 + shift) * k, (CGFloat(row) * 80 + 4) * k, 128 * k, 72 * k, color(0xEBE1D1), radius: 10 * k)
        }
    }
}

func shelf(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat) {
    fill(x, y + 14, width, 30, color(0x5B4A42, 0.08), radius: 12)
    fill(x, y, width, 30, color(0xC2A27A), radius: 12)
}

try compose("header", 3840, 1646, safe: CGRect(x: 1097, y: 493, width: 1646, height: 661)) {
    wall(3840, 1646, scale: 2.4)
    for (x, foods) in [(120.0, ["food_tomato", "food_broccoli", "food_pepper"]), (2920.0, ["food_strawberry", "food_banana", "food_orange"])] {
        shelf(x, 560, 800)
        for (i, food) in foods.enumerated() { put(food, x: x + 150 + CGFloat(i) * 250, bottom: 566, width: 210) }
    }
    friend("bunny", "happy", x: 1400, bottom: 922, width: 400)
    friend("bear", "open", x: 1920, bottom: 922, width: 410)
    friend("cat", "happy", x: 2440, bottom: 922, width: 400)
    fill(0, 916, 3840, 730, color(0xD9BF9C))
    fill(0, 916, 3840, 30, color(0xC2A27A))
    put("card_soup", x: 1400, bottom: 1150, width: 320)
    put("card_pizza", x: 1920, bottom: 1152, width: 330)
    put("card_pancakes", x: 2440, bottom: 1150, width: 320)
    put("card_salad", x: 560, bottom: 1270, width: 520)
    put("card_smoothie", x: 3280, bottom: 1270, width: 520)
}

try compose("search", 3840, 2560, safe: CGRect(x: 836, y: 765, width: 2168, height: 1030)) {
    fill(0, 0, 3840, 2560, color(0xC9D2BD))
    for i in 0..<20 {
        let at = CGFloat(i) * 146 * 2.6 + 90
        fill(at, 0, 34 * 2.6, 2560, color(0xC1CBB3, 0.55))
        fill(0, at, 3840, 34 * 2.6, color(0xC1CBB3, 0.55))
    }
    put("tool_board", x: 1590, bottom: 1750, width: 1480)
    put("food_carrot", x: 1530, bottom: 1600, width: 760)
    put("tool_knife", x: 1690, bottom: 1330, width: 255)
    put("dish_bowl", x: 2690, bottom: 1790, width: 500)
    for (x, y) in [(2610.0, 1570.0), (2765.0, 1590.0), (2680.0, 1690.0)] { put("piece_carrot", x: x, bottom: y, width: 170) }
    friend("bear", "happy", x: 2690, bottom: 1206, width: 410)
    shelf(2430, 1200, 520)
    put("card_pizza", x: 480, bottom: 800, width: 760)
    put("food_tomato", x: 420, bottom: 1560, width: 420)
    put("food_mushroom", x: 640, bottom: 2330, width: 420, turn: -12)
    put("food_broccoli", x: 1640, bottom: 2470, width: 420)
    put("food_pepper", x: 2640, bottom: 2450, width: 420, turn: 10)
    put("food_strawberry", x: 3470, bottom: 2220, width: 400)
    put("food_cheese", x: 3480, bottom: 1450, width: 420)
    put("card_salad", x: 3300, bottom: 640, width: 700)
    put("food_banana", x: 1880, bottom: 560, width: 460)
}
