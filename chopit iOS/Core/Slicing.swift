import SpriteKit

enum Slicing {
    /// Splits 0...1 at each cut, left to right.
    static func strips(cuts: [CGFloat]) -> [CGRect] {
        let edges = [0] + cuts.filter { $0 > 0 && $0 < 1 }.sorted() + [1]
        return zip(edges, edges.dropFirst()).map { CGRect(x: $0, y: 0, width: $1 - $0, height: 1) }
    }

    /// `SKTexture(rect:in:)` measures from the root texture, not the parent. Going through
    /// the parent's own rect keeps this right for slices of slices and packed textures.
    static func texture(_ unit: CGRect, of parent: SKTexture) -> SKTexture {
        let base = parent.textureRect()
        return SKTexture(rect: CGRect(x: base.minX + unit.minX * base.width,
                                      y: base.minY + unit.minY * base.height,
                                      width: unit.width * base.width,
                                      height: unit.height * base.height), in: parent)
    }
}
