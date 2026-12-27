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
