import SpriteKit

/// Tap to turn the flame up or down and keep the soup in the green. Only on hard.
final class SimmerStation: StationNode {
    private let potCentre = CGPoint(x: -110, y: -10)
    private let meterCentre = CGPoint(x: 350, y: 70)
    private let meterSize = CGSize(width: 84, height: 470)
    private let flameCentre = CGPoint(x: 350, y: -270)

    private var isHigh = false
    /// From 0, cold, to 1, boiling over.
    private var heat: CGFloat = 0.12
    private var cooked: CGFloat = 0
    private var nextBubble: CGFloat = 0
    private var hasBoiledOver = false

    private let pot = SKNode()
    private let flame = Art.sprite("tool_flame", width: 120)
    private let glow = SKShapeNode(circleOfRadius: 292)
    private let mercury = SKSpriteNode(color: Palette.tomato, size: .zero)
    private let ring = SKShapeNode()

    override var surface: Surface { .tablecloth }
    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: -436, y: -365), 130) }

    override func begin() {
        glow.fillColor = Palette.carrot
        glow.strokeColor = .clear
        glow.position = potCentre
        glow.alpha = 0.15
        addChild(glow)
        addPot()
        addMeter()

        ring.position = potCentre
        ring.strokeColor = Palette.leaf
        ring.lineWidth = 16
        ring.lineCap = .round
        ring.zPosition = 20
        addChild(ring)

        let button = SKShapeNode(circleOfRadius: 92)
        button.fillColor = Palette.cream
        button.strokeColor = Palette.counterEdge
        button.lineWidth = 7
        button.position = flameCentre
        button.makeAccessible("Flame")
        addChild(button)
        flame.position = flameCentre
        flame.zPosition = 2
        flame.setScale(0.5)
        addChild(flame)
        everyFrame("cook") { [weak self] in self?.cook($0) }
    }

    /// Only when the flame is wrong for the heat. In between there is nothing to do but watch.
    override var hintPoint: CGPoint? {
        if isFinished { return nil }
        let zone = level.simmerZone
        return (isHigh && heat > zone.upperBound - 0.06) || (!isHigh && heat < zone.lowerBound + 0.06) ? flameCentre : nil
    }

    override func tapped(at point: CGPoint) {
        isHigh.toggle()
        context.sound.play(.pick)
        flame.run(SKAction.scale(to: isHigh ? 1 : 0.5, duration: 0.25).eased())
        glow.run(.fadeAlpha(to: isHigh ? 0.65 : 0.15, duration: 0.4))
    }

    private func cook(_ seconds: CGFloat) {
        guard !isFinished else { return }
        heat = min(max(heat + seconds * (isHigh ? 0.24 : -0.17), 0), 1)
        mercury.size.height = max(24, heat * (meterSize.height - 24))
        if heat >= 1, !hasBoiledOver {
            hasBoiledOver = true
            puffSmoke(at: potCentre)
            refuse(pot)
        } else if heat < 0.9 {
            hasBoiledOver = false
        }
        if heat > 0.3 { context.sound.play(.sizzle) }
        bubble(seconds)

        guard level.simmerZone.contains(heat) else { return }
        cooked += seconds
        let share = min(cooked / level.simmerTime, 1)
        ring.path = CGPath.arc(radius: 268, share: share)
        if share >= 1 {
            removeAction(forKey: "cook")
            glow.run(.fadeAlpha(to: 0, duration: 0.6))
            finish(after: 1.2)
        }
    }

    /// The hotter, the more.
    private func bubble(_ seconds: CGFloat) {
        nextBubble -= seconds
        guard heat > 0.25, nextBubble <= 0, !Motion.isReduced else { return }
        nextBubble = 0.75 - heat * 0.65
        let bubble = SKShapeNode(circleOfRadius: .random(in: 9...18))
        bubble.fillColor = Palette.cream.withAlphaComponent(0.4)
        bubble.strokeColor = Palette.cream.withAlphaComponent(0.7)
        bubble.lineWidth = 3
        let angle = CGFloat.random(in: 0...(2 * .pi)), r = CGFloat.random(in: 0...165)
        bubble.position = CGPoint(x: cos(angle) * r, y: sin(angle) * r)
        bubble.zPosition = 8
        bubble.setScale(0.3)
        pot.addChild(bubble)
        bubble.run(.sequence([.scale(to: 1, duration: 0.7), .fadeAlpha(to: 0, duration: 0.25), .removeFromParent()]))
    }

    // MARK: Scenery

    private func addPot() {
        pot.position = potCentre
        pot.zPosition = 5
        pot.addChild(Art.sprite("tool_pot", width: 520))
        pot.addSoup(of: meal, radius: 196)
        addChild(pot)
    }

    private func addMeter() {
        let tube = SKShapeNode(rectOf: meterSize, cornerRadius: 42)
        tube.fillColor = Palette.cream
        tube.strokeColor = Palette.counterEdge
        tube.lineWidth = 7
        tube.position = meterCentre
        addChild(tube)

        let zone = level.simmerZone, inside = meterSize.height - 24
        let bottom = meterCentre.y - inside / 2
        let good = SKShapeNode(rectOf: CGSize(width: 66, height: (zone.upperBound - zone.lowerBound) * inside), cornerRadius: 12)
        good.fillColor = Palette.leaf
        good.strokeColor = .clear
        good.position = CGPoint(x: meterCentre.x, y: bottom + (zone.lowerBound + zone.upperBound) / 2 * inside)
        good.zPosition = 1
        addChild(good)

        mercury.anchorPoint = CGPoint(x: 0.5, y: 0)
        mercury.size = CGSize(width: 26, height: 24)
        mercury.position = CGPoint(x: meterCentre.x, y: bottom)
        mercury.zPosition = 2
        addChild(mercury)
    }
}

extension CGPath {
    /// Part of a circle, clockwise from the top.
    static func arc(radius: CGFloat, share: CGFloat) -> CGPath {
        let path = CGMutablePath()
        path.addArc(center: .zero, radius: radius, startAngle: .pi / 2, endAngle: .pi / 2 - share * 2 * .pi, clockwise: true)
        return path
    }
}

extension SKNode {
    /// Finished soup with pieces in it, seen from above. Used by SimmerStation and SeasonStation.
    func addSoup(of meal: MealState, radius: CGFloat) {
        let soup = SKShapeNode(circleOfRadius: radius)
        soup.fillColor = meal.mixColor
        soup.strokeColor = .clear
        soup.zPosition = 1
        addChild(soup)
        guard !meal.chosen.isEmpty else { return }
        for i in 0..<9 {
            let piece = Art.sprite(meal.chosen[i % meal.chosen.count].pieceArt, width: radius * 0.42)
            let angle = CGFloat(i) * 2.4
            piece.position = CGPoint(x: cos(angle), y: sin(angle)) * (radius * 0.72 * sqrt((CGFloat(i) + 0.4) / 9))
            piece.zRotation = angle * 1.7
            piece.zPosition = 2 + CGFloat(i) * 0.01
            addChild(piece)
        }
    }
}
