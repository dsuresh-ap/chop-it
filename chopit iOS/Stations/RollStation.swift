import SpriteKit

/// Rub anywhere or tap: the pin rolls over the dough until it is flat and round, then the sauce goes on by itself.
/// On medium and hard the pin only rolls one way at a time, and turns when that way is done.
final class RollStation: StationNode {
    private let centre = CGPoint(x: 0, y: 0)
    private let pinHome = CGPoint(x: 0, y: -140)
    private let doughWidth: CGFloat = 430
    private var tapsNeeded: CGFloat { CGFloat(level.rolls) }
    /// Rubbing this far does as much as one tap.
    private let rubPerTap: CGFloat = 320

    private let dough = SKNode()
    /// The smooth, rolled-out look. It shows more and more as the lumps go away.
    private let flat = SKShapeNode(circleOfRadius: 210)
    private var pin: SKSpriteNode!
    private var progress: CGFloat = 0
    private var isBusy = false
    private var pinIsAcross = false

    /// Even legs roll up and down, odd legs roll from side to side.
    private var leg: Int { min(Int(progress * CGFloat(level.rollLegs) + 0.001), level.rollLegs - 1) }
    private var isAcross: Bool { leg % 2 == 1 }

    /// How far the dough is rolled out one way, from 0 to 1.
    private func rolled(across: Bool) -> CGFloat {
        guard level.rollLegs > 1 else { return progress }
        let done = stride(from: across ? 1 : 0, to: level.rollLegs, by: 2)
            .map { min(max(progress * CGFloat(level.rollLegs) - CGFloat($0), 0), 1) }
        return done.reduce(0, +) / CGFloat(done.count)
    }

    override var surface: Surface { .tablecloth }
    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: 250, y: 258), 112) }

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
        CGPoint(x: 0.62 + 0.38 * rolled(across: true), y: 0.48 + 0.52 * rolled(across: false))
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
            let far = pinIsAcross ? CGPoint(x: 140, y: 0) : CGPoint(x: 0, y: 140)
            pin.run(.sequence([SKAction.move(to: centre + far, duration: 0.45).eased(),
                               SKAction.move(to: centre - far, duration: 0.45).eased()]))
        }
        after(0.95) { [weak self] in self?.strokeEnded() }
    }

    override func rubbed(from: CGPoint, to: CGPoint) {
        guard !isBusy else { return }
        // The pin drifts to the finger instead of jumping.
        let along: CGFloat = 145, aside: CGFloat = level.rollLegs > 1 ? 0 : 70
        let limit = pinIsAcross ? CGPoint(x: along, y: aside) : CGPoint(x: aside, y: along)
        let target = CGPoint(x: min(max(to.x, -limit.x), limit.x), y: min(max(to.y, -limit.y), limit.y))
        pin.position = pin.position + (target - pin.position) * 0.35
        let moved = level.rollLegs == 1 ? from.distance(to: to) : abs(pinIsAcross ? to.x - from.x : to.y - from.y)
        let legEnd = CGFloat(leg + 1) / CGFloat(level.rollLegs)
        progress = min(progress + min(moved, 60) / (rubPerTap * tapsNeeded), legEnd)
        showProgress()
        context.sound.play(.roll)
        if progress >= legEnd { strokeEnded() }
    }

    /// The pin turns when the dough needs rolling the other way.
    private func turnPin() {
        guard isAcross != pinIsAcross else { return isBusy = false }
        isBusy = true
        pinIsAcross = isAcross
        pin.run(SKAction.rotate(toAngle: pinIsAcross ? .pi / 2 : 0, duration: Motion.isReduced ? 0 : 0.5).eased())
        pin.glide(to: pinIsAcross ? CGPoint(x: -140, y: 0) : pinHome, duration: 0.5) { [weak self] in self?.isBusy = false }
    }

    private func strokeEnded() {
        guard progress > 0.999 else { return turnPin() }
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
