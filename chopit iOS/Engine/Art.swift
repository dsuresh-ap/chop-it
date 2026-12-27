import SpriteKit

/// Loads SVG art from Art.xcassets, drawn once at exactly the pixel size needed.
/// Missing art shows a labelled placeholder, so stations can be built before the pictures.
enum Art {
    /// Screen pixels per scene unit. KitchenScene keeps this up to date.
    static var pixelsPerUnit: CGFloat = 2 { didSet { if oldValue != pixelsPerUnit { cache.removeAllObjects() } } }

    private static let cache: NSCache<NSString, SKTexture> = {
        let cache = NSCache<NSString, SKTexture>()
        cache.totalCostLimit = 120_000_000
        return cache
    }()

    static func exists(_ name: String) -> Bool { UIImage(named: name) != nil }

    /// A sprite `width` scene units wide, keeping the picture's proportions.
    static func sprite(_ name: String, width: CGFloat) -> SKSpriteNode {
        let texture = texture(name, width: width)
        let size = texture.size()
        let node = SKSpriteNode(texture: texture, size: CGSize(width: width, height: width * size.height / size.width))
        node.name = name
        return node
    }

    static func texture(_ name: String, width: CGFloat) -> SKTexture {
        let pixels = min((width * pixelsPerUnit).rounded(.up), 2048)
        let key = "\(name)@\(Int(pixels))" as NSString
        if let hit = cache.object(forKey: key) { return hit }

        let image = UIImage(named: name) ?? placeholder(name)
        let size = CGSize(width: pixels, height: (pixels * image.size.height / image.size.width).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let drawn = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        let texture = SKTexture(image: drawn)
        cache.setObject(texture, forKey: key, cost: Int(size.width * size.height * 4))
        return texture
    }

    // MARK: Peeled food

    /// The same picture without its skin: everything but the leaves takes on the colour of the flesh.
    static func peeled(_ food: Food, width: CGFloat) -> SKTexture {
        guard let flesh = food.flesh else { return texture(food.wholeArt, width: width) }
        let pixels = min((width * pixelsPerUnit).rounded(.up), 2048)
        let key = "peeled_\(food.rawValue)@\(Int(pixels))" as NSString
        if let hit = cache.object(forKey: key) { return hit }

        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
        flesh.getRed(&r, green: &g, blue: &b, alpha: nil)
        let target = [r, g, b].map { Int($0 * 255) }
        let texture = withPixels(of: food.wholeArt, width: Int(pixels)) { data, count, context in
            for i in stride(from: 0, to: count, by: 4) where data[i + 3] > 0 {
                let isLeaf = food != .cucumber && Int(data[i + 1]) > Int(data[i]) + 4
                if isLeaf { continue }
                let alpha = Int(data[i + 3])
                for c in 0..<3 { data[i + c] = UInt8((Int(data[i + c]) * 28 + target[c] * alpha / 255 * 72) / 100) }
            }
            return context.makeImage().map { SKTexture(cgImage: $0) }
        } ?? texture(food.wholeArt, width: width)
        cache.setObject(texture, forKey: key, cost: Int(pixels * pixels * 3))
        return texture
    }

    /// The part of a picture that is not empty, from 0 to 1, left to right.
    static func extent(_ name: String) -> ClosedRange<CGFloat> {
        let width = 100
        return withPixels(of: name, width: width) { data, count, _ in
            var low = width, high = 0
            for i in stride(from: 0, to: count, by: 4) where data[i + 3] > 60 {
                let x = (i / 4) % width
                low = min(low, x)
                high = max(high, x + 1)
            }
            return low < high ? CGFloat(low) / 100...CGFloat(high) / 100 : nil
        } ?? 0...1
    }

    /// Draws a picture into plain RGBA bytes (premultiplied) and hands them over.
    private static func withPixels<T>(of name: String, width: Int,
                                      _ use: (UnsafeMutablePointer<UInt8>, Int, CGContext) -> T?) -> T? {
        let image = UIImage(named: name) ?? placeholder(name)
        let height = Int((CGFloat(width) * image.size.height / image.size.width).rounded())
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        UIGraphicsPushContext(context)
        image.draw(in: CGRect(x: 0, y: 0, width: width, height: height))
        UIGraphicsPopContext()
        return use(data.assumingMemoryBound(to: UInt8.self), width * height * 4, context)
    }

    private static func placeholder(_ name: String) -> UIImage {
        let size = CGSize(width: 300, height: 300)
        return UIGraphicsImageRenderer(size: size).image { _ in
            Palette.butter.setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size).insetBy(dx: 15, dy: 15), cornerRadius: 50).fill()
            (name as NSString).draw(in: CGRect(x: 30, y: 125, width: 240, height: 120),
                                    withAttributes: [.font: UIFont.systemFont(ofSize: 34), .foregroundColor: Palette.ink])
        }
    }
}
