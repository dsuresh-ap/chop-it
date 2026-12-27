import SpriteKit

/// Fillings go on the bread in any order, then the lid lowers itself.
/// On medium and hard the friend's card shows the order, with the bottom filling at the bottom.
final class StackStation: StationNode {
    private let centre = CGPoint(x: -110, y: -130)
    private let sandwichWidth: CGFloat = 460

    /// Where DishNode puts each filling, three pieces a layer, from the bottom up.
    private var slots: [SKSpriteNode] = []
    private var lid = SKNode()
    private var waiting: [(food: Food, item: Draggable)] = []
    private var order: [Food] = []
    /// From the bottom up. Empty when any order will do.
    private var wanted: [Food] = []
    private var card: OrderCard?
    private var isMoving = false

    override var watcherSpot: (point: CGPoint, width: CGFloat)? { level.hasOrders ? nil : (CGPoint(x: -330, y: Self.counterTop), 180) }

    override func begin() {
        // Borrow the finished sandwich: keep its bread, use the rest as a plan.
        let plan = DishNode.sandwich(fillings: meal.chosen, width: sandwichWidth, withLid: true)
        var parts = plan.children.compactMap { $0 as? SKSpriteNode }
        plan.removeAllChildren()
        let bread = parts.removeFirst()
        lid = parts.removeLast()
        slots = parts

        let plate = Art.sprite("dish_plate", width: 620)
        plate.yScale = 0.26                             // seen from the side
        plate.position = centre + CGPoint(x: 0, y: bread.position.y - 50)
        addChild(plate)
        bread.position = centre + bread.position
        bread.zPosition = 2
        addChild(bread)

        for (food, home) in zip(meal.chosen, addTray(x: 380, y: -80, slots: meal.chosen.count)) {
            let node = SKNode()
            for i in 0..<3 {
                let piece = Art.sprite(food.pieceArt, width: slots[0].size.width)
                piece.setScale(0.68)
                piece.position = CGPoint(x: CGFloat(i - 1) * 13, y: CGFloat(1 - i) * 13)
                piece.zPosition = CGFloat(i) * 0.01
                node.addChild(piece)
            }
            node.zPosition = 30
            let item = add(Draggable(node, home: home, radius: 95), label: food.word)
            item.onTap = { [weak self, weak item] in
                guard let self, let item else { return }
                if isNext(food) { place(item, food) } else { refuse(item.node) }
            }
            item.onDrop = { [weak self, weak item] point in
                guard let self, let item, abs(point.x - centre.x) < 320 else { return false }
                guard isNext(food) else { refuse(item.node); return false }
                place(item, food)
                return true
            }
            waiting.append((food, item))
        }
        if waiting.isEmpty { return close() }

        guard level.hasOrders else { return }
        wanted = meal.chosen.shuffled()
        let card = OrderCard(wanted.reversed(), columns: 1, guest: meal.recipe.guest, shownFor: level.orderShownFor)
        card.position = CGPoint(x: -330, y: 115)
        addChild(card)
        self.card = card
    }

    override func tapped(at point: CGPoint) {
        if let card, card.contains(tap: point) { card.peek() }
    }

    private func isNext(_ food: Food) -> Bool { wanted.isEmpty || wanted[order.count] == food }

    override var hintPoint: CGPoint? { isMoving ? nil : waiting.first { isNext($0.food) }?.item.home }

    /// The three pieces spread out over the bread while they travel.
    private func place(_ item: Draggable, _ food: Food) {
        remove(item)
        waiting.removeAll { $0.item === item }
        let layer = order.count
        order.append(food)
        card?.tick(meal.chosen.count - 1 - layer)
        isMoving = true
        context.sound.play(.pick)

        let row = slots[(layer * 3)..<(layer * 3 + 3)]
        item.node.zPosition = 5 + CGFloat(layer) * 0.1
        item.node.glide(to: centre + CGPoint(x: 0, y: row[row.startIndex].position.y), duration: 0.55)
        for (piece, slot) in zip(item.node.children, row) {
            let spread = SKAction.group([.move(to: CGPoint(x: slot.position.x, y: 0), duration: 0.55),
                                         .scaleX(to: slot.xScale, y: slot.yScale, duration: 0.55)])
            piece.run(spread.eased())
        }
        after(0.6) { [weak self] in
            guard let self else { return }
            context.sound.play(.place)
            guard order.count == layer + 1 else { return }       // another one is on its way
            isMoving = false
            if waiting.isEmpty { close() }
        }
    }

    private func close() {
        isMoving = true
        meal.chosen = order                             // eaten the way it was stacked
        childNode(withName: "tray")?.fadeOutAndRemove()
        let end = centre + lid.position
        lid.position = Motion.isReduced ? end : end + CGPoint(x: 0, y: 170)
        lid.zPosition = 8
        addChild(lid)
        lid.fadeInSoftly(0.5)
        if !Motion.isReduced { lid.run(.sequence([.wait(forDuration: 0.4), SKAction.move(to: end, duration: 0.8).eased()])) }
        after(1.25) { [weak self] in
            self?.context.sound.play(.place)
            self?.finish(after: 1.3)
        }
    }
}
