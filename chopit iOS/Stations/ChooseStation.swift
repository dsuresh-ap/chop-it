import SpriteKit

/// Tap a food, or drag it down to the basket. Any `count` foods will do.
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
    }

    override var hintPoint: CGPoint? { travelling > 0 ? nil : onShelf.first?.item.home }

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
        item.onTap = { [weak self] in self?.pick(food) }
        item.onMove = { [weak node] _, _ in node?.zPosition = 20 }
        item.onDrop = { [weak self] point in
            guard point.y < -70 else { return false }
            self?.pick(food)
            return true
        }
        onShelf.append((food, item))
    }

    private func pick(_ food: Food) {
        guard meal.chosen.count < count, let index = onShelf.firstIndex(where: { $0.food == food }) else { return }
        let item = onShelf.remove(at: index).item
        remove(item)
        meal.chosen.append(food)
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
