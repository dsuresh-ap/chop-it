import SpriteKit

/// Drag anywhere on the pot to move the spoon, or tap for one slow turn.
final class StirStation: StationNode {
    var vessel = Vessel.pot

    private let centre = CGPoint(x: 0, y: -25)
    private let vesselWidth: CGFloat = 540
    private let openingRadius: CGFloat = 207
    /// How far from the middle the spoon can go.
    private let reach: CGFloat = 130
    /// Spoon travel for one round. Just under five of them finish the job.
    private var oneTurn: CGFloat { reach * 2 * .pi }

    private var spoon: Draggable!
    private var travelled: CGFloat = 0
    private var progress: CGFloat { min(travelled / (oneTurn * 4.9), 1) }
    private var isTurning = false
    private var swirl: CGFloat = 0
    /// The middle drifts further than the outside.
    private let rings: [(node: SKNode, speed: CGFloat)] = [(SKNode(), 0.45), (SKNode(), 0.75)]
    private let mixed = SKNode()
    private var yolks: [SKNode] = []

    override var surface: Surface { .tablecloth }

    override func begin() {
        let pot = Art.sprite(vessel == .pot ? "tool_pot" : "tool_mixbowl", width: vesselWidth)
        pot.position = centre
        addShadow(under: centre, size: CGSize(width: 520, height: 520), cornerRadius: 260)
        addChild(pot)

        switch vessel {
        case .pot: addLiquid(from: .blend([Palette.sky, Palette.cream, Palette.cream]), strength: 1)
        case .bowl: addLiquid(from: nil, strength: 0.5)
        case .batter: addLiquid(from: Palette.cream, strength: 1)
        }
        for ring in rings {
            ring.node.position = centre
            ring.node.zPosition = 10
            addChild(ring.node)
        }
        if vessel == .batter { addYolks() } else { addPieces() }

        let node = Art.sprite("tool_spoon", width: 115)
        node.anchorPoint = CGPoint(x: 0.5, y: 0.14)
        node.zRotation = -0.3
        node.zPosition = 50
        spoon = add(Draggable(node, home: centre + CGPoint(x: reach * 0.8, y: reach * 0.6), radius: 400), label: "Spoon")
        spoon.onTap = { [weak self] in self?.turn() }
        spoon.onMove = { [weak self] old, new in self?.dragged(from: old, to: new) }
        spoon.onDrop = { _ in true }
    }

    override var hintPoint: CGPoint? { isTurning || progress >= 1 ? nil : centre }

    // MARK: Stirring

    private func dragged(from old: CGPoint, to new: CGPoint) {
        removeAction(forKey: "turn")
        isTurning = false
        let offset = new - centre
        moveSpoon(from: old, to: offset.length > reach ? centre + offset * (reach / offset.length) : new)
    }

    private func turn() {
        guard !isTurning, progress < 1 else { return }
        isTurning = true
        let start = spoon.node.position - centre
        let angle = atan2(start.y, start.x), radius = start.length, before = travelled
        let seconds: CGFloat = 2.4
        let round = SKAction.customAction(withDuration: seconds) { [weak self] _, elapsed in
            guard let self, progress < 1 else { return }
            let t = min(elapsed / seconds, 1)
            let eased = t * t * (3 - 2 * t)
            if Motion.isReduced {
                stir(to: before + eased * oneTurn)
            } else {
                let r = radius + (reach - radius) * min(t * 3, 1)
                let a = angle + eased * 2 * .pi
                moveSpoon(from: spoon.node.position, to: centre + CGPoint(x: cos(a) * r, y: sin(a) * r))
            }
        }
        run(.sequence([round, .run { [weak self] in self?.isTurning = false }]), withKey: "turn")
    }

    private func moveSpoon(from old: CGPoint, to new: CGPoint) {
        spoon.node.position = new
        spoon.home = new
        let a = old - centre, b = new - centre
        swirl += min(max((a.x * b.y - a.y * b.x) / (reach * reach), -0.08), 0.08)
        for ring in rings {
            let drift = SKAction.rotate(toAngle: swirl * ring.speed, duration: 0.5)
            drift.timingMode = .easeOut
            ring.node.run(drift, withKey: "drift")
        }
        stir(to: travelled + min(old.distance(to: new), 40))
    }

    private func stir(to distance: CGFloat) {
        travelled = distance
        context.sound.play(.stir)
        mixed.alpha = progress
        for yolk in yolks { yolk.alpha = 1 - progress }
        if progress >= 1 {
            remove(spoon)
            finish()
        }
    }

    // MARK: What is in the pot

    /// The final colour lies over the first one and slowly fades in.
    private func addLiquid(from first: UIColor?, strength: CGFloat) {
        if let first { addChild(disc(first)) }
        let last = disc(meal.mixColor.withAlphaComponent(strength))
        last.position = .zero
        mixed.addChild(last)
        mixed.position = centre
        mixed.alpha = 0
        addChild(mixed)
    }

    private func disc(_ color: UIColor) -> SKShapeNode {
        let disc = SKShapeNode(circleOfRadius: openingRadius - 4)
        disc.fillColor = color
        disc.strokeColor = .clear
        disc.position = centre
        return disc
    }

    private func addPieces() {
        guard !meal.chosen.isEmpty else { return }
        let total = vessel == .pot ? 9 : 12
        for i in 0..<total {
            let piece = Art.sprite(meal.chosen[i % meal.chosen.count].pieceArt, width: vessel == .pot ? 92 : 108)
            let angle = CGFloat(i) * 2.4
            piece.position = CGPoint(x: cos(angle), y: sin(angle)) * (148 * sqrt((CGFloat(i) + 0.4) / CGFloat(total)))
            piece.zRotation = angle * 1.7
            piece.zPosition = CGFloat(i) * 0.01
            rings[i < total / 3 ? 1 : 0].node.addChild(piece)
        }
    }

    /// The eggs from the step before melt into the batter.
    private func addYolks() {
        yolks = [CGPoint(x: -75, y: 25), CGPoint(x: 70, y: -40)].map { spot in
            let yolk = Art.sprite("tool_yolk", width: 150)
            yolk.position = spot
            rings[1].node.addChild(yolk)
            return yolk
        }
    }
}
