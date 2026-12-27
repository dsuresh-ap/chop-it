import SpriteKit

/// Fruit goes into the jug, then each press of the round button blends for a moment.
/// On medium and hard the button only works while the marker on the dial is in the green part.
final class BlendStation: StationNode {
    private let blenderCentre = CGPoint(x: 225, y: -40)
    private let blenderWidth: CGFloat = 380
    private let boardCentre = CGPoint(x: -265, y: -215)
    private let pieceWidth: CGFloat = 118
    private var pressesNeeded: Int { level.blends }

    private var waiting: [Draggable] = []
    private var inJug: [SKNode] = []
    private var travelling = 0
    private var presses = 0
    private var isBlending = false
    private let halo = SKShapeNode(circleOfRadius: 62)
    private let liquid = SKNode()

    private let dialCentre = CGPoint(x: -265, y: 130)
    private let dialWidth: CGFloat = 400
    private var dial: SKNode?
    private let zone = SKNode()
    private let marker = SKShapeNode(rectOf: CGSize(width: 18, height: 92), cornerRadius: 9)

    /// Turns a point in the blender picture (360 x 600, from the top left) into a place in the station.
    private func inBlender(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        blenderCentre + CGPoint(x: x - 180, y: 300 - y) * (blenderWidth / 360)
    }

    private var button: CGPoint { inBlender(180, 510) }

    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: -320, y: Self.counterTop), 180) }

    override func begin() {
        guard !meal.chosen.isEmpty else { return finish() }
        let board = Art.sprite("tool_board", width: 480)
        board.position = boardCentre
        addChild(board)

        addLiquid()
        let blender = Art.sprite("tool_blender", width: blenderWidth)
        blender.position = blenderCentre
        blender.zPosition = 20
        addChild(blender)

        halo.position = button
        halo.zPosition = 21
        halo.fillColor = .clear
        halo.strokeColor = Palette.cream
        halo.lineWidth = 10
        halo.alpha = 0
        halo.makeAccessible("Blend")
        addChild(halo)

        for i in 0..<6 { addPiece(meal.chosen[i * meal.chosen.count / 6], at: i) }
    }

    override var hintPoint: CGPoint? {
        if travelling > 0 || isBlending || presses == pressesNeeded { return nil }
        return waiting.first?.home ?? button
    }

    /// The whole blender counts as the button. While fruit is left, it takes the next piece.
    override func tapped(at point: CGPoint) {
        guard point.x > blenderCentre.x - 200 else { return }
        if let next = waiting.first { drop(next, fromAbove: true) } else { blend() }
    }

    private func addPiece(_ food: Food, at index: Int) {
        let node = Art.sprite(food.pieceArt, width: pieceWidth)
        let home = boardCentre + CGPoint(x: CGFloat(index % 3 - 1) * 150, y: index < 3 ? 74 : -74)
        let piece = add(Draggable(node, home: home, radius: 85), label: food.word)
        node.zPosition = 10
        piece.onTap = { [weak self, weak piece] in
            if let piece { self?.drop(piece, fromAbove: true) }
        }
        piece.onMove = { [weak node] _, _ in node?.zPosition = 30 }
        piece.onDrop = { [weak self, weak piece] point in
            guard let self, let piece, abs(point.x - blenderCentre.x) < 210 else { return false }
            drop(piece, fromAbove: false)
            return true
        }
        waiting.append(piece)
    }

    private func drop(_ piece: Draggable, fromAbove: Bool) {
        remove(piece)
        waiting.removeAll { $0 === piece }
        let node = piece.node, spot = jugSpot(inJug.count)
        inJug.append(node)
        travelling += 1
        context.sound.play(.pick)
        let fall = { [weak self, weak node] in
            node?.zPosition = 10
            node?.glide(to: spot, scale: 0.75) { self?.landed() }
        }
        if fromAbove {
            node.zPosition = 30
            node.glide(to: inBlender(180, 30), scale: 0.75, duration: 0.55, then: fall)
        } else {
            fall()
        }
    }

    private func landed() {
        travelling -= 1
        context.sound.play(.plop)
        if travelling == 0, waiting.isEmpty { halo.run(.fadeAlpha(to: 0.8, duration: 0.4)); startDial() }
    }

    // MARK: The dial

    /// Appears when the jug is full. The green part moves after each press.
    private func startDial() {
        guard let share = level.dialZone, !Motion.isReduced else { return }
        if dial == nil { addDial(zoneWidth: dialWidth * share) }
        let room = (dialWidth - dialWidth * share) / 2 - 10
        zone.run(SKAction.moveTo(x: .random(in: -room...room), duration: 0.4).eased())
        let end = dialWidth / 2 - 14
        marker.run(.repeatForever(.sequence([.moveTo(x: end, duration: level.dialSwing), .moveTo(x: -end, duration: level.dialSwing)])),
                   withKey: "swing")
    }

    private func addDial(zoneWidth: CGFloat) {
        let node = SKNode()
        node.position = dialCentre
        let bar = SKShapeNode(rectOf: CGSize(width: dialWidth, height: 60), cornerRadius: 30)
        bar.fillColor = Palette.cream
        bar.strokeColor = Palette.counterEdge
        bar.lineWidth = 6
        node.addChild(bar)
        let green = SKShapeNode(rectOf: CGSize(width: zoneWidth, height: 44), cornerRadius: 20)
        green.fillColor = Palette.leaf
        green.strokeColor = .clear
        zone.addChild(green)
        zone.zPosition = 1
        node.addChild(zone)
        marker.fillColor = Palette.ink
        marker.strokeColor = .clear
        marker.zPosition = 2
        marker.position.x = -dialWidth / 2 + 14
        node.addChild(marker)
        addChild(node)
        node.fadeInSoftly()
        dial = node
    }

    private var isInZone: Bool {
        guard dial != nil, let share = level.dialZone else { return true }
        return abs(marker.position.x - zone.position.x) <= dialWidth * share / 2 + 9
    }

    /// Fills the jug from the bottom, two side by side.
    private func jugSpot(_ index: Int) -> CGPoint {
        inBlender(index % 2 == 0 ? 138 : 222, 340 - CGFloat(index / 2) * 72)
    }

    private func blend() {
        guard travelling == 0, !isBlending, presses < pressesNeeded else { return }
        if let dial, !isInZone { return refuse(dial) }
        marker.removeAction(forKey: "swing")
        isBlending = true
        presses += 1
        context.sound.play(.blend)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
        halo.run(.fadeAlpha(to: 0.25, duration: 0.3))

        // The fruit changes places slowly while it gets smaller.
        let left = 1 - CGFloat(presses) / CGFloat(pressesNeeded)
        for (i, piece) in inJug.enumerated() {
            piece.glide(to: jugSpot((i + presses * 3) % inJug.count), scale: max(0.75 * left, 0.01), duration: 1.3)
        }
        liquid.run(.group([.fadeAlpha(to: 1 - left * 0.4, duration: 1.3),
                           SKAction.scaleY(to: 1 - left * 0.5, duration: 1.3).eased()]))
        after(1.35) { [weak self] in
            guard let self else { return }
            isBlending = false
            if presses == pressesNeeded {
                inJug.forEach { $0.removeFromParent() }
                halo.run(.fadeAlpha(to: 0, duration: 0.4))
                dial?.fadeOutAndRemove()
                finish()
            } else {
                halo.run(.fadeAlpha(to: 0.8, duration: 0.4))
                startDial()
            }
        }
    }

    private func addLiquid() {
        let bottom = inBlender(180, 388), top = inBlender(180, 140)
        let width = 200 * blenderWidth / 360
        let shape = SKShapeNode(rect: CGRect(x: -width / 2, y: 0, width: width, height: top.y - bottom.y), cornerRadius: 24)
        shape.fillColor = meal.mixColor
        shape.strokeColor = .clear
        liquid.addChild(shape)
        liquid.position = bottom
        liquid.zPosition = 5
        liquid.yScale = 0.2
        liquid.alpha = 0
        addChild(liquid)
    }
}
