import SpriteKit

/// Shared, slow, eased movement. Use these instead of raw SKActions for anything that travels.
enum Motion {
    static var isReduced: Bool { UIAccessibility.isReduceMotionEnabled }
}

extension SKAction {
    func eased() -> SKAction { timingMode = .easeInEaseOut; return self }
}

extension SKNode {
    /// Slides to a point, or fades across when Reduce Motion is on. Position is in the parent's space.
    func glide(to point: CGPoint, scale: CGFloat? = nil, duration: TimeInterval = 0.45, then: (() -> Void)? = nil) {
        removeAction(forKey: "glide")
        var steps: [SKAction]
        if Motion.isReduced {
            steps = [.fadeAlpha(to: 0, duration: 0.2), .move(to: point, duration: 0)]
            if let scale { steps.append(.scale(to: scale, duration: 0)) }
            steps.append(.fadeAlpha(to: 1, duration: 0.2))
        } else {
            var moves = [SKAction.move(to: point, duration: duration).eased()]
            if let scale { moves.append(SKAction.scale(to: scale, duration: duration).eased()) }
            steps = [.group(moves)]
        }
        if let then { steps.append(.run(then)) }
        run(.sequence(steps), withKey: "glide")
    }

    func fadeInSoftly(_ duration: TimeInterval = 0.4) {
        alpha = 0
        run(.fadeAlpha(to: 1, duration: duration), withKey: "fade")
    }

    func fadeOutAndRemove(_ duration: TimeInterval = 0.4) {
        run(.sequence([.fadeAlpha(to: 0, duration: duration), .removeFromParent()]), withKey: "fade")
    }

    /// One small, soft squash to acknowledge a touch.
    func nudge() {
        guard !Motion.isReduced, action(forKey: "nudge") == nil else { return }
        run(.sequence([SKAction.scale(by: 0.94, duration: 0.12).eased(),
                       SKAction.scale(by: 1 / 0.94, duration: 0.2).eased()]), withKey: "nudge")
    }

    /// A small, slow "no".
    func shakeHead() {
        let steps: [SKAction] = Motion.isReduced
            ? [.fadeAlpha(to: 0.5, duration: 0.2), .fadeAlpha(to: 1, duration: 0.2)]
            : [(0.09, 0.1), (-0.18, 0.16), (0.09, 0.1)].map { SKAction.rotate(byAngle: $0, duration: $1).eased() }
        run(.sequence(steps), withKey: "shake")
    }

    /// Runs a block later, tied to this node: if the node goes away, so does the block.
    func after(_ seconds: TimeInterval, _ block: @escaping () -> Void) {
        run(.sequence([.wait(forDuration: seconds), .run(block)]))
    }

    /// Makes a node reachable by VoiceOver and Switch Control.
    func makeAccessible(_ label: String) {
        isAccessibilityElement = true
        accessibilityLabel = label
        accessibilityTraits = .button
    }
}

extension CGPoint {
    static func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
    static func - (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x - b.x, y: a.y - b.y) }
    static func * (a: CGPoint, k: CGFloat) -> CGPoint { CGPoint(x: a.x * k, y: a.y * k) }
    var length: CGFloat { hypot(x, y) }
    func distance(to other: CGPoint) -> CGFloat { (self - other).length }
}
