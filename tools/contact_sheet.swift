// Renders installed art on the wall colour with Apple's own SVG renderer.
// swift tools/contact_sheet.swift OUT.png [name prefix ...]
import AppKit

let arguments = Array(CommandLine.arguments.dropFirst())
let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let art = root.appendingPathComponent("chopit iOS/Art.xcassets")
let prefixes = arguments.dropFirst()
let names = try FileManager.default.contentsOfDirectory(atPath: art.path)
    .filter { $0.hasSuffix(".imageset") }.map { String($0.dropLast(9)) }
    .filter { name in prefixes.isEmpty || prefixes.contains { name.hasPrefix($0) } }.sorted()
let cell: CGFloat = names.count > 12 ? 230 : 320
let columns = min(6, max(1, names.count)), rows = (names.count + columns - 1) / columns
let size = NSSize(width: CGFloat(columns) * cell, height: CGFloat(rows) * (cell + 22))
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: Int(size.height), bitsPerSample: 8,
                              samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
NSColor(red: 0xEF / 255, green: 0xE6 / 255, blue: 0xD8 / 255, alpha: 1).setFill()
NSRect(origin: .zero, size: size).fill()
for (i, name) in names.enumerated() {
    guard let image = NSImage(contentsOf: art.appendingPathComponent("\(name).imageset/\(name).svg")) else { print("cannot render", name); continue }
    let x = CGFloat(i % columns) * cell, y = size.height - CGFloat(i / columns + 1) * (cell + 22)
    let k = min((cell - 16) / image.size.width, (cell - 16) / image.size.height)
    image.draw(in: NSRect(x: x + (cell - image.size.width * k) / 2, y: y + 22 + (cell - image.size.height * k) / 2,
                          width: image.size.width * k, height: image.size.height * k))
    (name as NSString).draw(at: NSPoint(x: x + 8, y: y + 4), withAttributes: [.font: NSFont.systemFont(ofSize: 12)])
}
try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: arguments[0]))
print(names.count, "pictures")
