import SpriteKit

/// What the child is looking at. Things drawn from above belong on the tablecloth,
/// things drawn from the front stand on the counter, and guests sit across the table.
enum Surface: Equatable {
    case counter(top: CGFloat)
    case tablecloth
    case table(top: CGFloat)
}

/// The still picture behind a station, larger than any window.
final class Backdrop: SKNode {
    let surface: Surface
    private let reach: CGFloat = 1300

    init(_ surface: Surface) {
        self.surface = surface
        super.init()
        switch surface {
        case let .counter(top):
            fill(Self.tiles, below: reach)
            addSurface(top: top, edge: Palette.counterEdge) { $0.addChild(SKSpriteNode(color: Palette.counter, size: $1)) }
        case .tablecloth:
            fill(Self.gingham, below: reach)
        case let .table(top):
            fill(Self.tiles, below: reach)
            fill(Self.gingham, below: top, z: 1)
            addEdge(top: top, color: Palette.clothEdge)
        }
    }

    required init?(coder: NSCoder) { fatalError("Created in code") }

    private func addSurface(top: CGFloat, edge: UIColor, _ make: (SKNode, CGSize) -> Void) {
        let holder = SKNode()
        holder.zPosition = 1
        holder.position.y = top - reach
        make(holder, CGSize(width: reach * 2, height: reach * 2))
        addChild(holder)
        addEdge(top: top, color: edge)
    }

    private func addEdge(top: CGFloat, color: UIColor) {
        let edge = SKSpriteNode(color: color, size: CGSize(width: reach * 2, height: 14))
        edge.position.y = top - 7
        edge.zPosition = 2
        addChild(edge)
    }

    /// Repeats a pattern from `top` downwards. The half unit of overlap hides seams.
    private func fill(_ image: UIImage, below top: CGFloat, z: CGFloat = 0) {
        let texture = SKTexture(image: image)
        let step = image.size
        for x in stride(from: -reach, to: reach, by: step.width) {
            for y in stride(from: top, to: -reach, by: -step.height) {
                let tile = SKSpriteNode(texture: texture, size: CGSize(width: step.width + 0.5, height: step.height + 0.5))
                tile.anchorPoint = CGPoint(x: 0, y: 1)
                tile.position = CGPoint(x: x, y: y)
                tile.zPosition = z
                addChild(tile)
            }
        }
    }

    private static func pattern(_ size: CGSize, _ draw: @escaping (CGContext) -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext) }
    }

    /// Kitchen tiles, barely darker than the wall.
    private static let tiles = pattern(CGSize(width: 272, height: 160)) { context in
        Palette.wall.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 272, height: 160))
        Palette.tile.setFill()
        for (x, y) in [(4, 4), (140, 4), (-64, 84), (72, 84), (208, 84)] {
            UIBezierPath(roundedRect: CGRect(x: x, y: y, width: 128, height: 72), cornerRadius: 10).fill()
        }
    }

    private static let gingham = pattern(CGSize(width: 292, height: 292)) { context in
        Palette.cloth.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 292, height: 292))
        Palette.clothStripe.withAlphaComponent(0.55).setFill()
        for offset in [40, 186] {
            context.fill(CGRect(x: offset, y: 0, width: 34, height: 292))
            context.fill(CGRect(x: 0, y: offset, width: 292, height: 34))
        }
    }
}
