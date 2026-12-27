import SpriteKit

/// The pizza goes into the oven, glows for a while, turns golden and comes out again.
/// On medium and hard it burns if it stays in too long. Then a fresh one is ready to try again.
final class BakeStation: StationNode {
    private enum Stage { case raw, baking, golden, burnt, out }

    private let ovenCentre = CGPoint(x: 160, y: -20)
    /// Middle of the oven window.
    private let inside = CGPoint(x: 160, y: -45)
    private let plateCentre = CGPoint(x: -325, y: -190)
    private let plateWidth: CGFloat = 350
    /// Everything here is seen from the front, so round things look flatter.
    private let flatness: CGFloat = 0.5

    private var stage = Stage.raw
    private var pizza: Draggable!
    private var rawDish: DishNode!
    private var glow: SKShapeNode!

    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: -330, y: Self.counterTop), 180) }

    override func begin() {
        let oven = Art.sprite("tool_oven", width: 560)
        oven.position = ovenCentre
        oven.makeAccessible("Oven")
        addChild(oven)

        glow = SKShapeNode(rectOf: CGSize(width: 380, height: 270), cornerRadius: 18)
        glow.fillColor = Palette.carrot
        glow.strokeColor = .clear
        glow.position = inside
        glow.zPosition = 20
        glow.alpha = 0
        addChild(glow)

        let plate = Art.sprite("dish_plate", width: plateWidth)
        plate.yScale = flatness
        plate.position = plateCentre
        addChild(plate)

        rawDish = DishNode(meal: meal, diameter: plateWidth, plate: false)
        let node = SKNode()
        node.addChild(rawDish)
        node.yScale = flatness
        node.zPosition = 10
        pizza = add(Draggable(node, home: plateCentre, radius: 170), label: "Pizza")
        pizza.onTap = { [weak self] in self?.moveOn() }
        pizza.onDrop = { [weak self] point in
            guard let self, stage == .golden || stage == .burnt || point.distance(to: ovenCentre) < 330 else { return false }
            moveOn()
            return true
        }
    }

    override var hintPoint: CGPoint? {
        switch stage {
        case .raw: plateCentre
        case .golden, .burnt: inside
        case .baking, .out: nil
        }
    }

    override func tapped(at point: CGPoint) {
        if point.distance(to: ovenCentre) < 330 { moveOn() }
    }

    private func moveOn() {
        switch stage {
        case .raw: putIn()
        case .golden: takeOut()
        case .burnt: startAgain()
        case .baking, .out: break
        }
    }

    private func putIn() {
        stage = .baking
        remove(pizza)
        context.sound.play(.pick)
        pizza.node.glide(to: inside, duration: 0.7)
        after(0.7) { [weak self] in self?.bake() }
    }

    private func bake() {
        context.sound.play(.place)
        glow.run(SKAction.fadeAlpha(to: 0.38, duration: 2).eased())
        run(.repeat(.sequence([.run { [weak self] in self?.context.sound.play(.sizzle) }, .wait(forDuration: 1.65)]), count: 3))
        after(2.2) { [weak self] in
            guard let self else { return }
            meal.isBaked = true
            let baked = DishNode(meal: meal, diameter: plateWidth, plate: false)
            baked.zPosition = 3
            pizza.node.addChild(baked)
            baked.fadeInSoftly(2.2)
        }
        after(4.2) { [weak self] in self?.glow.run(SKAction.fadeAlpha(to: 0.1, duration: 0.6).eased()) }
        after(4.8) { [weak self] in
            guard let self else { return }
            rawDish.removeFromParent()
            pizza.node.zPosition = 30                   // in front of the glass from now on
            pizza.home = inside
            add(pizza)
            stage = .golden
            guard let patience = level.pizzaPatience else { return }
            pizza.node.nudge()
            startBrowning(pizza.node, radius: plateWidth * 0.43, patience: patience) { [weak self] in
                guard let self else { return }
                stage = .burnt
                puffSmoke(at: inside)
            }
        }
    }

    /// The burnt pizza comes out, and turns into a new one with the same toppings.
    private func startAgain() {
        stage = .baking
        remove(pizza)
        context.sound.play(.pick)
        glow.run(.fadeAlpha(to: 0, duration: 0.6))
        pizza.node.glide(to: plateCentre, duration: 0.7)
        after(1) { [weak self] in self?.pizza.node.run(.fadeAlpha(to: 0, duration: 0.5)) }
        after(1.6) { [weak self] in
            guard let self else { return }
            meal.isBaked = false
            pizza.node.removeAllChildren()
            rawDish = DishNode(meal: meal, diameter: plateWidth, plate: false)
            pizza.node.addChild(rawDish)
            pizza.node.zPosition = 10
            pizza.node.fadeInSoftly(0.5)
            context.sound.play(.place)
            pizza.home = plateCentre
            add(pizza)
            stage = .raw
        }
    }

    private func takeOut() {
        stage = .out
        stopBrowning()
        remove(pizza)
        context.sound.play(.pick)
        glow.run(.fadeAlpha(to: 0, duration: 0.6))
        pizza.node.glide(to: plateCentre, duration: 0.7)
        after(0.75) { [weak self] in
            self?.context.sound.play(.place)
            self?.finish(after: 1.2)
        }
    }
}
