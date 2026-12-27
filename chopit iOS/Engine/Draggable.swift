import SpriteKit

/// Something a child can pick up. Register it with `station.add(_:)`.
/// The station follows the finger, ignores extra fingers and glides the node home after a miss.
final class Draggable {
    let node: SKNode
    /// Where the node returns to, in the station's space.
    var home: CGPoint
    /// Generous touch radius around the node, in scene units.
    var radius: CGFloat
    var isEnabled = true

    /// A tap (or a wobbly touch) on the item. Every draggable must also work this way.
    var onTap: () -> Void = {}
    /// Called while dragging, with the previous and current positions.
    var onMove: (CGPoint, CGPoint) -> Void = { _, _ in }
    /// Called on release. Return true if the item was accepted, false to glide home.
    var onDrop: (CGPoint) -> Bool = { _ in false }

    init(_ node: SKNode, home: CGPoint, radius: CGFloat = 85) {
        self.node = node
        self.home = home
        self.radius = radius
        node.position = home
    }
}
