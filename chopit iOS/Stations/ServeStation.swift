import SpriteKit

/// A friend eats the meal in four bites, and is happy.
final class ServeStation: StationNode {
    private let bites = 4
    private let guestWidth: CGFloat = 400
    private let tableTop: CGFloat = -72
    /// In the 400 x 420 guest pictures, measured from the bottom.
    private var mouth: CGPoint { CGPoint(x: 0, y: tableTop + 205) }
    private let dishHome = CGPoint(x: 0, y: -232)
    private let spoonHome = CGPoint(x: 215, y: -290)
    private let spoonTilt: CGFloat = -0.35

    private let guest = SKNode()
    private var openMouth: SKSpriteNode!
    /// Only soup and fruit salad are eaten with a spoon. The origin is the bowl of the spoon.
    private var spoon: SKNode?
    private var dish: DishNode!
    /// What the child can pick up: the dish, and the spoon if there is one.
    private var items: [Draggable] = []
    private var eaten = 0
    private var isBusy = false

    override var surface: Surface { .table(top: tableTop) }

    override func begin() {
        let name = meal.recipe.guest
        let happy = Art.sprite("guest_\(name)_happy", width: guestWidth)
        happy.anchorPoint.y = 0
        guest.addChild(happy)
        openMouth = Art.sprite("guest_\(name)_open", width: guestWidth)
        openMouth.anchorPoint.y = 0
        openMouth.zPosition = 1
        openMouth.alpha = 0
        guest.addChild(openMouth)
        guest.position.y = tableTop
        guest.makeAccessible("Friend")
        addChild(guest)

        dish = DishNode(meal: meal, diameter: 280)
        dish.zPosition = 10
        if dish.kind != .smoothie {
            let shadow = SKShapeNode(circleOfRadius: 138)
            shadow.fillColor = Palette.ink.withAlphaComponent(0.1)
            shadow.strokeColor = .clear
            shadow.position = CGPoint(x: 10, y: -18)
            shadow.zPosition = -1
            dish.addChild(shadow)
        }
        if dish.kind == .soup || dish.kind == .salad { addSpoon() }
        offer(dish, home: dishHome, radius: 180, label: meal.recipe.word)
    }

    /// A tap feeds the guest, and so does carrying the item towards the mouth.
    private func offer(_ node: SKNode, home: CGPoint, radius: CGFloat, label: String) {
        let item = add(Draggable(node, home: home, radius: radius), label: label)
        item.onTap = { [weak self] in self?.feed() }
        item.onMove = { [weak self] _, now in self?.setMouth(open: self?.isNear(now) == true) }
        item.onDrop = { [weak self] point in
            guard let self else { return false }
            guard isNear(point) else { setMouth(open: false); return false }
            feed()
            return true
        }
        items.append(item)
    }

    override var hintPoint: CGPoint? { isBusy ? nil : dishHome }

    override func tapped(at point: CGPoint) {
        if point.distance(to: CGPoint(x: 0, y: tableTop + 200)) < 270 { feed() }
    }

    private func isNear(_ point: CGPoint) -> Bool { point.y > dishHome.y + 70 }

    private func setMouth(open: Bool) {
        openMouth.run(.fadeAlpha(to: open ? 1 : 0, duration: 0.2), withKey: "mouth")
    }

    private func feed() {
        guard !isBusy, eaten < bites else { return }
        isBusy = true
        items.forEach(remove)                           // lets go of any finger until the bite is eaten
        context.sound.play(.pick)
        setMouth(open: true)

        switch dish.kind {
        case .smoothie:
            // The tip of the straw goes to the mouth.
            dish.glide(to: mouth + CGPoint(x: -25, y: 20 - dish.diameter / 2), duration: 0.8)
        case .soup, .salad:
            useSpoon()
        case .pizza, .pancakes, .sandwich:
            let food = mouthful()
            food.position = dish.position
            food.zPosition = 40
            addChild(food)
            food.fadeInSoftly(0.25)
            food.after(0.25) { [weak self, weak food] in
                guard let self else { return }
                food?.glide(to: mouth, scale: 0.7, duration: 0.65) { [weak food] in food?.fadeOutAndRemove(0.2) }
            }
        }
        after(1) { [weak self] in self?.munch() }
    }

    private func munch() {
        context.sound.play(.munch)
        dish.bite(eaten, of: bites)
        eaten += 1
        after(0.3) { [weak self] in self?.setMouth(open: false) }
        after(0.65) { [weak self] in
            guard let self else { return }
            if dish.position != dishHome { dish.glide(to: dishHome) }
        }
        after(1.15) { [weak self] in
            guard let self else { return }
            if eaten == bites { return thank() }
            for item in items { add(item) }
            isBusy = false
        }
    }

    private func thank() {
        context.sound.play(.yum)
        if !Motion.isReduced {
            guest.run(.sequence([SKAction.scaleY(to: 0.965, duration: 0.6).eased(),
                                 SKAction.scaleY(to: 1, duration: 0.6).eased()]))
        }
        after(1.5) { [weak self] in self?.finish(after: 1.4) }
    }

    private func addSpoon() {
        let picture = Art.sprite("tool_spoon", width: 66)
        picture.anchorPoint = CGPoint(x: 0.5, y: 0.14)
        picture.zRotation = spoonTilt
        let node = SKNode()
        node.addChild(picture)
        node.zPosition = 40
        offer(node, home: spoonHome, radius: 110, label: "Spoon")
        spoon = node
    }

    /// Dips into the bowl, brings a piece to the mouth and goes back to its place.
    private func useSpoon() {
        guard let spoon, let picture = spoon.children.first else { return }
        let food = meal.chosen.isEmpty ? nil : meal.chosen[eaten % meal.chosen.count]
        spoon.glide(to: dish.position, duration: 0.42)
        spoon.after(0.45) { [weak self, weak spoon] in
            guard let self, let spoon else { return }
            if let food { addPiece(food, width: 54, to: spoon) }
            // The handle swings aside so the guest's face stays visible.
            turn(picture, to: -1.9)
            spoon.glide(to: mouth, duration: 0.5)
        }
        spoon.after(1.1) { [weak self, weak spoon, weak picture] in
            guard let self, let spoon, let picture else { return }
            spoon.children.last { $0 !== picture }?.fadeOutAndRemove(0.2)
            turn(picture, to: spoonTilt)
            spoon.glide(to: spoonHome, duration: 0.6)
        }
    }

    private func turn(_ picture: SKNode, to angle: CGFloat) {
        if Motion.isReduced {
            // Happens while the glide has it faded out.
            picture.run(.sequence([.wait(forDuration: 0.2), .rotate(toAngle: angle, duration: 0)]))
        } else {
            picture.run(SKAction.rotate(toAngle: angle, duration: 0.55).eased())
        }
    }

    /// A tiny version of the meal.
    private func mouthful() -> SKNode {
        if dish.kind == .sandwich { return DishNode.sandwich(fillings: meal.chosen, width: 120, withLid: true) }
        let node = SKNode()
        node.addChild(Art.sprite(dish.kind == .pizza ? "dish_pizza_baked" : "dish_pancake_cooked", width: 104))
        if !meal.toppings.isEmpty { addPiece(meal.toppings[eaten % meal.toppings.count].food, width: 58, to: node) }
        return node
    }

    private func addPiece(_ food: Food, width: CGFloat, to node: SKNode) {
        let piece = Art.sprite(food.pieceArt, width: width)
        piece.zPosition = 1
        node.addChild(piece)
    }
}

extension Recipe {
    /// Each meal has its own familiar friend.
    var guest: String {
        switch self {
        case .soup, .pancakes: "bear"
        case .salad, .sandwich: "bunny"
        case .pizza, .smoothie: "cat"
        }
    }
}
