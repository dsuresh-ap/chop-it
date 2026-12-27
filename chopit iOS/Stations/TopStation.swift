import SpriteKit

/// Put toppings on the pizza or pancakes, anywhere. After four, the oven appears, or the watching friend
/// gets hungry, and may be tapped.
/// On medium and hard the friend's card says which toppings, and it is done when they are all on.
final class TopStation: StationNode {
    var options: [Food] = []

    private let enough = 4
    private var most: Int { order.isEmpty ? 10 : order.count }
    private let pieceWidth: CGFloat = 140
    private let nextCentre = CGPoint(x: 402, y: 0)

    private var dish: DishNode!
    private var sources: [Draggable] = []
    private var nextObject: SKNode?
    /// Spots already used, including those of pieces still on their way. In units of `toppingArea`.
    private var taken: [CGPoint] = []
    private var flying = 0
    /// Empty when anything goes.
    private var order: [Food] = []
    /// Entries of `order` that are on the dish, or on their way to it.
    private var done: Set<Int> = []
    private var card: OrderCard?

    /// Where toppings may lie, in DishNode units. The top pancake is an oval in the upper half of its picture.
    private var toppingArea: (centre: CGPoint, radii: CGPoint) {
        dish.kind == .pancakes ? (CGPoint(x: 0, y: 0.45), CGPoint(x: 0.95, y: 0.45)) : (.zero, CGPoint(x: 0.95, y: 0.95))
    }

    /// Spots for tapped pieces: a ring of seven around three.
    private let spots: [CGPoint] = (0..<10).map { i in
        let angle = i < 7 ? CGFloat(i) * 2 * .pi / 7 : CGFloat(i) * 2 * .pi / 3 + 0.5
        return CGPoint(x: cos(angle), y: sin(angle)) * (i < 7 ? 0.76 : 0.32)
    }

    override var surface: Surface { .tablecloth }
    /// Above the place of the oven, or, for pancakes, right where the friend will be served.
    override var watcherSpot: (point: CGPoint, width: CGFloat)? {
        if level.hasOrders { return nil }
        return meal.recipe.dish == .pizza ? (CGPoint(x: 402, y: 150), 170) : (nextCentre - CGPoint(x: 0, y: 100), 190)
    }

    override func begin() {
        dish = DishNode(meal: meal, diameter: 570)
        dish.position = CGPoint(x: 0, y: 0)
        addShadow(under: dish.position, size: CGSize(width: 566, height: 566), cornerRadius: 283)
        addChild(dish)

        for (food, home) in zip(options, addTray(x: -402, slots: options.count)) {
            // One piece always stays in the tray; the child peels off another.
            let stock = Art.sprite(food.pieceArt, width: pieceWidth)
            stock.position = home
            stock.zPosition = 2
            addChild(stock)

            let node = Art.sprite(food.pieceArt, width: pieceWidth)
            node.zPosition = 30
            let source = add(Draggable(node, home: home, radius: 95), label: food.word)
            source.onTap = { [weak self, weak source] in
                guard let self, let source else { return }
                guard accept(food) else { return refuse(source.node) }
                place(food, from: source.node.position, at: freeSpot())
                source.node.position = home
            }
            source.onDrop = { [weak self, weak source] point in
                guard let self, let source else { return false }
                guard point.distance(to: dish.position) < dish.diameter * 0.55, taken.count < most else { return false }
                guard accept(food) else { refuse(source.node); return false }
                place(food, from: point, at: nearestSpot(to: point))
                source.node.position = home
                return true
            }
            sources.append(source)
        }

        guard level.hasOrders else { return }
        order = Order.toppings(from: options, count: level.toppingsOrdered)
        let card = OrderCard(order, columns: 2, guest: meal.recipe.guest, shownFor: nil)
        card.position = CGPoint(x: 402, y: -40)
        addChild(card)
        if level.toppingsInSequence { card.highlight(0) }
        self.card = card
    }

    /// Crosses the food off the card. False if the friend does not want it now.
    private func accept(_ food: Food) -> Bool {
        guard !order.isEmpty else { return true }
        guard let index = Order.match(food, in: order, done: done, inSequence: level.toppingsInSequence) else { return false }
        done.insert(index)
        card?.tick(index)
        if level.toppingsInSequence { card?.highlight(index + 1) }
        return true
    }

    override var hintPoint: CGPoint? {
        if flying > 0 || taken.count >= most || isFinished { return nil }
        if nextObject != nil { return nextCentre }
        if let next = order.indices.first(where: { !done.contains($0) }), let source = options.firstIndex(of: order[next]) {
            return sources[source].home
        }
        return sources.isEmpty ? nil : sources[taken.count % sources.count].home
    }

    /// The spot furthest from everything already on the dish.
    private func freeSpot() -> CGPoint {
        func room(_ spot: CGPoint) -> CGFloat { taken.map { $0.distance(to: spot) }.min() ?? 0 }
        return spots.max { room($0) < room($1) } ?? .zero
    }

    private func nearestSpot(to point: CGPoint) -> CGPoint {
        let offset = (point - dish.position) * (1 / dish.toppingRadius) - toppingArea.centre
        let spot = CGPoint(x: offset.x / toppingArea.radii.x, y: offset.y / toppingArea.radii.y)
        return spot * min(1, 1 / max(spot.length, 0.01))
    }

    private func place(_ food: Food, from start: CGPoint, at spot: CGPoint) {
        guard taken.count < most else { return }
        let position = toppingArea.centre + CGPoint(x: spot.x * toppingArea.radii.x, y: spot.y * toppingArea.radii.y)
        let topping = MealState.Topping(food: food, position: position, rotation: sin(CGFloat(taken.count) * 2) * 0.5)
        taken.append(spot)
        flying += 1
        context.sound.play(.pick)

        let piece = Art.sprite(food.pieceArt, width: pieceWidth)
        piece.position = start
        piece.zPosition = 40
        addChild(piece)
        piece.run(SKAction.rotate(toAngle: topping.rotation, duration: 0.45).eased())
        piece.glide(to: dish.position + position * dish.toppingRadius, scale: dish.toppingWidth / pieceWidth) { [weak self, weak piece] in
            guard let self else { return }
            meal.toppings.append(topping)
            dish.refresh()
            piece?.removeFromParent()
            context.sound.play(.place)
            flying -= 1
            landed()
        }
    }

    private func landed() {
        if meal.toppings.count >= most {
            finish()
        } else if order.isEmpty, meal.toppings.count >= enough, nextObject == nil {
            showNext()
        }
    }

    /// The pizza goes into the oven next. Pancakes go to the friend who has been watching, and who is now hungry.
    private func showNext() {
        let isPizza = meal.recipe.dish == .pizza
        let node = SKNode()
        if let watcher, !isPizza {
            watcher.removeFromParent()
            watcher.position = CGPoint(x: 0, y: -watcher.size.height / 2)
            node.addChild(watcher)
            watcher.cheer()
        } else {
            let oven = Art.sprite("tool_oven", width: 190)
            let shelf = SKShapeNode(rectOf: CGSize(width: 212, height: 18), cornerRadius: 9)
            shelf.fillColor = Palette.counterEdge
            shelf.strokeColor = .clear
            shelf.position.y = -oven.size.height / 2 - 6
            shelf.zPosition = 1
            node.addChild(oven)
            node.addChild(shelf)
            node.fadeInSoftly(0.8)
        }
        let item = add(Draggable(node, home: nextCentre, radius: 130), label: isPizza ? "Oven" : "Friend")
        item.onTap = { [weak self] in self?.finish() }
        // A clumsy tap that slides also counts.
        item.onDrop = { [weak self] _ in self?.finish(); return false }
        nextObject = node
    }
}

private extension DishNode {
    /// Matches the topping size DishNode draws.
    var toppingWidth: CGFloat { diameter * (kind == .pancakes ? 0.17 : 0.19) }
}

extension StationNode {
    /// A simple tray at the side. Returns the middle of each slot, top to bottom. Also used by StackStation.
    func addTray(x: CGFloat, y: CGFloat = 0, slots: Int) -> [CGPoint] {
        let pitch: CGFloat = 185
        let centre = CGPoint(x: x, y: y)
        let size = CGSize(width: 184, height: pitch * CGFloat(slots) + 14)
        let tray = SKShapeNode(rectOf: size, cornerRadius: 46)
        tray.fillColor = Palette.cream
        tray.strokeColor = Palette.counterEdge
        tray.lineWidth = 8
        tray.name = "tray"
        tray.position = centre
        tray.zPosition = 1
        addChild(tray)
        if surface == .tablecloth { addShadow(under: centre, size: size, cornerRadius: 46) }
        return (0..<slots).map { centre + CGPoint(x: 0, y: (CGFloat(slots - 1) / 2 - CGFloat($0)) * pitch) }
    }
}
