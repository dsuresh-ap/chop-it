import SpriteKit

/// Tap to pour, tap again to stop at the green line. Too much is tipped out again. Not on easy.
final class MeasureStation: StationNode {
    var things: [Pourable] = [.milk]

    private enum Stage { case waiting, moving, pouring }

    private let jugCentre = CGPoint(x: 50, y: -185)
    private let jugWidth: CGFloat = 310
    private var unit: CGFloat { jugWidth / 320 }
    /// Inside of the jug picture (320 x 360, from the top left).
    private var insideLeft: CGFloat { jugCentre.x + (46 - 160) * unit }
    private var insideWidth: CGFloat { 198 * unit }
    private var bottom: CGFloat { jugCentre.y + (180 - 337) * unit }
    private var insideHeight: CGFloat { 280 * unit }
    private let streamX: CGFloat = -8
    private let packHome = CGPoint(x: -340, y: -180)
    /// Held up and tilted, so that the opening is over the jug.
    private let packPouring = CGPoint(x: -130, y: 185)

    private var stage = Stage.moving
    private var index = 0
    private var amount: CGFloat = 0
    private var target: CGFloat = 0.6
    private var pack: Draggable?
    private let jug = SKNode()
    private let liquid = SKSpriteNode(color: Palette.cream, size: .zero)
    private let stream = SKSpriteNode(color: Palette.cream, size: .zero)
    private let line = SKNode()

    private var thing: Pourable { things[index] }

    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: 385, y: Self.counterTop), 170) }

    override func begin() {
        let picture = Art.sprite("tool_measure", width: jugWidth)
        picture.position = jugCentre
        picture.zPosition = 10
        jug.addChild(picture)
        liquid.anchorPoint = CGPoint(x: 0, y: 0)
        liquid.position = CGPoint(x: insideLeft, y: bottom)
        liquid.zPosition = 5
        jug.addChild(liquid)
        jug.makeAccessible("Measuring jug")
        addChild(jug)

        stream.anchorPoint = CGPoint(x: 0.5, y: 1)
        stream.zPosition = 6
        stream.isHidden = true
        addChild(stream)

        let band = SKShapeNode(rectOf: CGSize(width: insideWidth, height: insideHeight * level.pourBand), cornerRadius: 6)
        band.fillColor = Palette.leaf.withAlphaComponent(0.6)
        band.strokeColor = .clear
        line.addChild(band)
        let arrow = CGMutablePath()
        arrow.addLines(between: [CGPoint(x: 0, y: 0), CGPoint(x: 46, y: 26), CGPoint(x: 46, y: -26)])
        arrow.closeSubpath()
        let pointer = SKShapeNode(path: arrow)
        pointer.fillColor = Palette.leaf
        pointer.strokeColor = Palette.leaf
        pointer.lineWidth = 8
        pointer.lineJoin = .round
        pointer.position.x = 184        // past the handle
        line.addChild(pointer)
        line.zPosition = 12
        addChild(line)
        nextThing()
    }

    override var hintPoint: CGPoint? {
        switch stage {
        case .waiting: pack?.home ?? jugCentre
        case .moving: nil
        case .pouring: isRight ? jugCentre : nil
        }
    }

    override func tapped(at point: CGPoint) {
        switch stage {
        case .waiting: startPouring()
        case .moving: break
        case .pouring: stopPouring()
        }
    }

    private var isRight: Bool { abs(amount - target) <= level.pourBand / 2 }

    // MARK: One thing after the other

    private func nextThing() {
        let color = switch thing {
        case .water: UIColor.blend([Palette.sky, Palette.sky, Palette.berry]).withAlphaComponent(0.75)
        case .milk: UIColor(hex: 0xFAF4E8)
        case .flour: UIColor.blend([Palette.cream, Palette.dough])
        }
        liquid.color = color
        stream.color = color
        target = .random(in: 0.45...0.8)
        show(0)
        line.position = CGPoint(x: insideLeft + insideWidth / 2, y: bottom + target * insideHeight)
        line.fadeInSoftly()
        addSource()
        after(0.45) { [weak self] in self?.stage = .waiting }
    }

    /// Water comes from the tap, the rest from its pack.
    private func addSource() {
        if thing == .water {
            let tap = Art.sprite("tool_tap", width: 220)
            tap.position = CGPoint(x: streamX, y: Self.area.maxY - tap.size.height / 2)
            tap.zPosition = 20
            tap.makeAccessible("Water")
            addChild(tap)
            return
        }
        let node = Art.sprite("tool_\(thing.rawValue)", width: thing == .milk ? 155 : 175)
        node.zPosition = 30
        let item = add(Draggable(node, home: packHome, radius: 150), label: thing.rawValue.capitalized)
        item.onTap = { [weak self] in self?.tapped(at: .zero) }
        item.onDrop = { [weak self] point in
            guard let self, stage == .waiting, point.x > -240 else { return false }
            startPouring()
            return true
        }
        node.fadeInSoftly()
        pack = item
    }

    private func finishThing() {
        stage = .moving
        context.sound.play(.place)
        line.run(.fadeAlpha(to: 0, duration: 0.4), withKey: "fade")
        guard index + 1 < things.count else { return finish(after: 1.1) }
        let used = pack
        pack = nil
        after(0.8) { [weak self] in
            guard let self else { return }
            used?.node.fadeOutAndRemove()
            context.sound.play(.plop)       // into the bowl
            index += 1
            everyFrame("empty") { [weak self] seconds in
                guard let self else { return }
                show(max(0, amount - seconds * 1.2))
                if amount == 0 { removeAction(forKey: "empty"); nextThing() }
            }
        }
    }

    // MARK: Pouring

    private func startPouring() {
        guard stage == .waiting else { return }
        stage = .moving
        var wait = 0.1
        if let pack {
            remove(pack)
            context.sound.play(.pick)
            pack.node.glide(to: packPouring, duration: 0.45)
            tilt(to: -1.9)
            wait = 0.5
        }
        after(wait) { [weak self] in
            guard let self else { return }
            stage = .pouring
            stream.isHidden = false
            everyFrame("pour") { [weak self] seconds in self?.pour(seconds) }
        }
    }

    private func pour(_ seconds: CGFloat) {
        context.sound.play(thing == .flour ? .stir : .splash)
        show(min(1, amount + seconds * level.pourSpeed))
        if amount >= 1 { stopPouring() }
    }

    private func stopPouring() {
        guard stage == .pouring else { return }
        stage = .moving
        removeAction(forKey: "pour")
        stream.isHidden = true
        if let pack {
            tilt(to: 0)
            pack.node.glide(to: pack.home, duration: 0.45)
        }
        after(0.5) { [weak self] in self?.check() }
    }

    private func check() {
        if isRight { return finishThing() }
        if amount > target { return tipOut() }
        if let pack { add(pack) }
        stage = .waiting
    }

    private func tipOut() {
        refuse(jug)
        let left = max(0, target - level.pourBand / 2 - .random(in: 0.12...0.35))
        everyFrame("tip") { [weak self] seconds in
            guard let self else { return }
            show(max(left, amount - seconds * 0.7))
            guard amount <= left else { return }
            removeAction(forKey: "tip")
            check()
        }
    }

    private func tilt(to angle: CGFloat) {
        pack?.node.run(Motion.isReduced ? .sequence([.wait(forDuration: 0.2), .rotate(toAngle: angle, duration: 0)])
                                        : SKAction.rotate(toAngle: angle, duration: 0.45).eased(), withKey: "turn")
    }

    private func show(_ now: CGFloat) {
        amount = now
        liquid.size = CGSize(width: insideWidth, height: now * insideHeight)
        let top: CGFloat = 135, surface = bottom + now * insideHeight
        stream.position = CGPoint(x: streamX, y: top)
        stream.size = CGSize(width: thing == .flour ? 34 : 20, height: max(0, top - surface))
    }
}
