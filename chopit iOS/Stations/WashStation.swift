import SpriteKit

/// Rub the mud off each food, or tap to clear one spot at a time.
final class WashStation: StationNode {
    private struct Mud {
        let node: SKSpriteNode
        var amount: CGFloat = 1
    }

    private let foodWidth: CGFloat = 360
    private let smallScale: CGFloat = 0.42
    private let sinkCentre = CGPoint(x: 0, y: -205)
    private let spots = [CGPoint(x: -72, y: -42), CGPoint(x: -20, y: -12), CGPoint(x: -8, y: 42),
                         CGPoint(x: 52, y: 20), CGPoint(x: 22, y: -50)]
    /// Moves the mud up or down for foods that do not fill the middle of their picture.
    private let mudShift: [Food: CGFloat] = [.banana: -42, .mushroom: 28]

    private var queue: [SKSpriteNode] = []
    private var cleaned = 0
    private var food: SKSpriteNode?
    private var mud: [Mud] = []
    private var isBusy = true
    private let water = SKNode()

    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: -400, y: Self.counterTop), 170) }

    override func begin() {
        addSink()
        addWater()
        let tap = Art.sprite("tool_tap", width: 240)
        tap.position = CGPoint(x: 0, y: Self.area.maxY - tap.size.height / 2)
        tap.zPosition = 40
        addChild(tap)

        for (index, food) in meal.chosen.enumerated() {
            let node = Art.sprite(food.wholeArt, width: foodWidth)
            node.position = sideSpot(index, x: -410)
            node.zPosition = 10
            node.setScale(smallScale)
            node.makeAccessible(food.word)
            for (i, spot) in spots.enumerated() {
                let splodge = Art.sprite("tool_mud", width: 74)
                splodge.position = spot + CGPoint(x: 0, y: mudShift[food] ?? 0)
                splodge.zRotation = CGFloat(i) * 1.3
                splodge.zPosition = 0.1
                node.addChild(splodge)
            }
            addChild(node)
            queue.append(node)
        }
        after(0.5) { [weak self] in self?.nextFood() }
    }

    override var hintPoint: CGPoint? {
        guard !isBusy, water.action(forKey: "flow") == nil, let food,
              let spot = mud.first(where: { $0.amount > 0 }) else { return nil }
        return food.position + spot.node.position
    }

    override func tapped(at point: CGPoint) {
        guard !isBusy, let food, abs(point.x) < 330 else { return }
        let place = point - food.position
        let nearest = mud.indices.filter { mud[$0].amount > 0 }
            .min { mud[$0].node.position.distance(to: place) < mud[$1].node.position.distance(to: place) }
        if let nearest { wash([nearest], by: level.mudPerTap) }
    }

    override func rubbed(from: CGPoint, to: CGPoint) {
        guard !isBusy, let food else { return }
        let near = mud.indices.filter {
            mud[$0].amount > 0 && distance(from: food.position + mud[$0].node.position, toLine: from, to) < 85
        }
        if !near.isEmpty { wash(near, by: min(from.distance(to: to), 60) / 280 * level.mudPerTap) }
    }

    private func wash(_ indices: [Int], by amount: CGFloat) {
        runWater()
        context.sound.play(.splash)
        for index in indices {
            mud[index].amount = max(0, mud[index].amount - amount)
            mud[index].node.run(.fadeAlpha(to: mud[index].amount, duration: 0.35), withKey: "fade")
        }
        let left = mud.map(\.amount).reduce(0, +) / CGFloat(mud.count)
        if left <= level.mudAllowed { finishFood() }
    }

    private func finishFood() {
        guard let food else { return }
        isBusy = true
        for spot in mud { spot.node.fadeOutAndRemove(0.7) }
        after(1.1) { [weak self] in
            guard let self else { return }
            food.glide(to: sideSpot(cleaned, x: 410), scale: smallScale, duration: 0.6)
            cleaned += 1
            nextFood()
        }
    }

    private func nextFood() {
        guard !queue.isEmpty else { return finish() }
        let next = queue.removeFirst()
        food = next
        mud = next.children.compactMap { $0 as? SKSpriteNode }.map { Mud(node: $0) }
        next.glide(to: sinkCentre, scale: 1, duration: 0.6) { [weak self] in
            self?.context.sound.play(.place)
            self?.isBusy = false
        }
    }

    /// Muddy foods wait on the left, clean ones rest on the right.
    private func sideSpot(_ index: Int, x: CGFloat) -> CGPoint {
        CGPoint(x: x, y: -210 + (CGFloat(meal.chosen.count - 1) / 2 - CGFloat(index)) * 112)
    }

    private func distance(from point: CGPoint, toLine a: CGPoint, _ b: CGPoint) -> CGFloat {
        let line = b - a, offset = point - a
        guard line.length > 0 else { return offset.length }
        let along = (offset.x * line.x + offset.y * line.y) / (line.length * line.length)
        return point.distance(to: a + line * min(max(along, 0), 1))
    }

    // MARK: Scenery

    private func addSink() {
        let rim = SKShapeNode(rectOf: CGSize(width: 610, height: 330), cornerRadius: 70)
        rim.fillColor = Palette.cream
        let inside = SKShapeNode(rectOf: CGSize(width: 566, height: 286), cornerRadius: 54)
        inside.fillColor = .blend([Palette.sky, Palette.cream])
        for shape in [rim, inside] {
            shape.position = sinkCentre
            shape.strokeColor = .clear
            addChild(shape)
        }
    }

    private func addWater() {
        let stream = SKShapeNode(rect: CGRect(x: -25, y: -150, width: 50, height: 290), cornerRadius: 25)
        let shine = SKShapeNode(rect: CGRect(x: -12, y: -120, width: 10, height: 230), cornerRadius: 5)
        let color = UIColor.blend([Palette.sky, Palette.sky, Palette.berry])
        let pool = SKShapeNode(ellipseOf: CGSize(width: 250, height: 90))
        pool.position.y = -150
        for (shape, fill, alpha) in [(pool, color, 0.35), (stream, color, 0.6), (shine, Palette.cream, 0.5)] {
            shape.fillColor = fill.withAlphaComponent(alpha)
            shape.strokeColor = .clear
            water.addChild(shape)
        }
        water.zPosition = 30
        water.alpha = 0
        addChild(water)
    }

    private func runWater() {
        water.run(.sequence([.fadeAlpha(to: 1, duration: 0.25), .wait(forDuration: 0.6),
                             .fadeAlpha(to: 0, duration: 0.4)]), withKey: "flow")
    }
}
