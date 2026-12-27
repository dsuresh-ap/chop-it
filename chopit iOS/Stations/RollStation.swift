import SpriteKit

/// Rub anywhere or tap: the pin rolls over the dough until it is flat and round, then the sauce goes on by itself.
final class RollStation: StationNode {
    private let centre = CGPoint(x: 0, y: 0)
    private let pinHome = CGPoint(x: 0, y: -140)
    private let doughWidth: CGFloat = 430
    private let tapsNeeded: CGFloat = 5
    /// Rubbing this far does as much as one tap.
    private let rubPerTap: CGFloat = 320

    private let dough = SKNode()
    /// The smooth, rolled-out look. It shows more and more as the lumps go away.
    private let flat = SKShapeNode(circleOfRadius: 210)
    private var pin: SKSpriteNode!
    private var progress: CGFloat = 0
    private var isBusy = false

    override var surface: Surface { .tablecloth }

    override func begin() {
        addShadow(under: centre, size: CGSize(width: 820, height: 512), cornerRadius: 50)
        let board = Art.sprite("tool_board", width: 820)
        board.position = centre
        addChild(board)

        dough.position = centre
        dough.zPosition = 1
        dough.addChild(Art.sprite("tool_dough", width: doughWidth))
        flat.fillColor = Palette.dough
        flat.strokeColor = .clear
        flat.zPosition = 1
        dough.addChild(flat)
        showProgress()
        dough.makeAccessible("Dough")
        addChild(dough)

        pin = Art.sprite("tool_rollingpin", width: 640)
        pin.position = pinHome
        pin.zPosition = 10
        addChild(pin)
    }

    /// Starts as a small oval lump and grows into a round base.
    private var doughScale: CGPoint {
        CGPoint(x: 0.62 + 0.38 * progress, y: 0.48 + 0.52 * progress)
    }

    private func showProgress(over duration: TimeInterval = 0) {
        dough.run(SKAction.scaleX(to: doughScale.x, y: doughScale.y, duration: duration).eased())
        flat.run(.fadeAlpha(to: progress * 0.85, duration: duration))
    }

    override var hintPoint: CGPoint? { isBusy ? nil : centre }

    override func tapped(at point: CGPoint) {
        guard !isBusy else { return }
        isBusy = true
        progress = min(progress + 1 / tapsNeeded, 1)
        context.sound.play(.roll)
        showProgress(over: 0.8)
        if !Motion.isReduced {
            pin.run(.sequence([SKAction.move(to: centre + CGPoint(x: 0, y: 140), duration: 0.45).eased(),
                               SKAction.move(to: pinHome, duration: 0.45).eased()]))
        }
        after(0.95) { [weak self] in self?.strokeEnded() }
    }

    override func rubbed(from: CGPoint, to: CGPoint) {
        guard !isBusy else { return }
        // The pin drifts to the finger instead of jumping.
        let target = CGPoint(x: min(max(to.x, -70), 70), y: min(max(to.y, pinHome.y), centre.y + 150))
        pin.position = pin.position + (target - pin.position) * 0.35
        progress = min(progress + min(from.distance(to: to), 60) / (rubPerTap * tapsNeeded), 1)
        showProgress()
        context.sound.play(.roll)
        if progress >= 1 { strokeEnded() }
    }

    private func strokeEnded() {
        guard progress > 0.999 else { return isBusy = false }
        isBusy = true
        let pizza = Art.sprite("dish_pizza_raw", width: doughWidth)
        pizza.position = centre
        pizza.zPosition = 2
        addChild(pizza)
        pin.fadeOutAndRemove(0.5)
        pizza.fadeInSoftly(1)
        after(0.4) { [weak self] in self?.context.sound.play(.plop) }
        after(1) { [weak self] in
            self?.dough.removeFromParent()
            self?.finish(after: 1.2)
        }
    }
}
