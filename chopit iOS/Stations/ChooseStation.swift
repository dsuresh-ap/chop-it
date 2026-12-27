import SpriteKit

/// Tap a food, or drag it down to the basket. On easy any `count` foods will do; otherwise the friend's card says which.
final class ChooseStation: StationNode {
    var foods: [Food] = []
    var count = 3

    private let foodWidth: CGFloat = 200
    private let columns = 3
    /// What each row stands on: a shelf on the wall, then the counter.
    private let rowBases: [CGFloat] = [165, -62]
    private let basketCentre = CGPoint(x: 0, y: -250)
    private let frontShare: CGFloat = 0.76

    private var onShelf: [(food: Food, item: Draggable)] = []
    private var travelling = 0
    /// Empty when anything goes.
    private var order: [Food] = []
    /// On hard: a food the friend must not have, and a place on the card for any other one.
    private var avoid: Food?
    private var freeLeft = 0
    private var card: OrderCard?

    override var watcherSpot: (point: CGPoint, width: CGFloat)? { level.hasOrders ? nil : (CGPoint(x: -446, y: Self.counterTop), 124) }

    override func begin() {
        meal.chosen = []
        addShelf(top: rowBases[0])
        let basket = Art.sprite("tool_basket", width: 400)
        basket.position = basketCentre
        addChild(basket)
        // The front of the basket again, over the food, so the food sits inside.
        let front = SKSpriteNode(texture: Slicing.texture(CGRect(x: 0, y: 0, width: 1, height: frontShare), of: basket.texture!),
                                 size: CGSize(width: basket.size.width, height: basket.size.height * frontShare))
        front.anchorPoint = CGPoint(x: 0.5, y: 0)
        front.position = basketCentre - CGPoint(x: 0, y: basket.size.height / 2)
        front.zPosition = 10
        addChild(front)

        for (index, food) in foods.prefix(columns * rowBases.count).enumerated() { place(food, at: index) }

        guard level.hasOrders else { return }
        let mixed = foods.shuffled()
        let card: OrderCard
        if level.hasAllergies {
            order = Array(mixed.prefix(count - 1))
            freeLeft = 1
            let never = mixed[count - 1]
            avoid = never
            card = OrderCard(order.map { .picture($0.pieceArt) } + [.anything, .never(never.pieceArt)],
                             label: "Friend would like \(order.map(\.word).joined(separator: ", ")) and one more, but no \(never.word)",
                             columns: count + 1, guest: meal.recipe.guest, shownFor: level.orderShownFor, cell: 68)
        } else {
            order = Array(mixed.prefix(count))
            card = OrderCard(order, columns: count, guest: meal.recipe.guest, shownFor: level.orderShownFor)
        }
        card.position = CGPoint(x: -362, y: -300)
        card.zPosition = 4
        addChild(card)
        self.card = card
    }

    override func tapped(at point: CGPoint) {
        if let card, card.contains(tap: point) { card.peek() }
    }

    private func isWanted(_ food: Food) -> Bool { order.isEmpty || Order.allows(food, wanted: order, avoid: avoid, freeLeft: freeLeft) }

    override var hintPoint: CGPoint? { travelling > 0 ? nil : onShelf.first { isWanted($0.food) }?.item.home }

    private func addShelf(top: CGFloat) {
        let shade = SKShapeNode(rectOf: CGSize(width: 790, height: 16), cornerRadius: 8)
        shade.position.y = top - 22
        shade.fillColor = Palette.wallShade
        let board = SKShapeNode(rectOf: CGSize(width: 820, height: 20), cornerRadius: 10)
        board.position.y = top - 10
        board.fillColor = Palette.counter
        for shape in [shade, board] {
            shape.strokeColor = .clear
            addChild(shape)
        }
    }

    private func place(_ food: Food, at index: Int) {
        let row = index / columns
        let inRow = min(columns, foods.count - row * columns)
        let node = Art.sprite(food.wholeArt, width: foodWidth)
        let home = CGPoint(x: (CGFloat(index % columns) - CGFloat(inRow - 1) / 2) * 260,
                           y: rowBases[row] + node.size.height / 2 - 4)
        let item = add(Draggable(node, home: home, radius: 95), label: food.word)
        node.zPosition = 5
        item.onTap = { [weak self, weak node] in
            guard let self, let node else { return }
            if isWanted(food) { pick(food) } else { refuse(node) }
        }
        item.onMove = { [weak node] _, _ in node?.zPosition = 20 }
        item.onDrop = { [weak self, weak node] point in
            guard let self, let node, point.y < -70 else { return false }
            guard isWanted(food) else { refuse(node); return false }
            pick(food)
            return true
        }
        onShelf.append((food, item))
    }

    private func pick(_ food: Food) {
        guard meal.chosen.count < count, let index = onShelf.firstIndex(where: { $0.food == food }) else { return }
        let item = onShelf.remove(at: index).item
        remove(item)
        meal.chosen.append(food)
        if let wanted = order.firstIndex(of: food) {
            card?.tick(wanted)
        } else if freeLeft > 0 {
            freeLeft -= 1
            card?.tick(order.count)
        }
        context.sound.play(.pick)
        context.speaker.say(food.word)
        if meal.chosen.count == count { leaveTheRest() }

        let slot = CGFloat(meal.chosen.count - 1) - CGFloat(count - 1) / 2
        travelling += 1
        item.node.zPosition = 5
        item.node.glide(to: basketCentre + CGPoint(x: slot * 95, y: 95), scale: 0.66, duration: 0.6) { [weak self] in
            guard let self else { return }
            travelling -= 1
            context.sound.play(.plop)
            if travelling == 0, meal.chosen.count == count { finish() }
        }
    }

    /// Enough is picked. A food still held by another finger goes back to its shelf.
    private func leaveTheRest() {
        for (_, item) in onShelf {
            remove(item)
            item.node.glide(to: item.home)
        }
        onShelf = []
    }
}
