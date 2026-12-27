import SpriteKit

/// Maple syrup over the pancakes, or grated cheese over the pizza.
/// Move the bottle or the grater over the food until all of it is covered, or tap to cover one place at a time.
final class CoverStation: StationNode {
    enum Topping { case syrup, cheese }
    var topping = Topping.syrup

    private struct Spot {
        let place: CGPoint
        var left: CGFloat = 1
    }

    private var dish: DishNode!
    private var tool: Draggable!
    private var spots: [Spot] = []
    private let cover = SKNode()
    private var isBusy = false

    /// From the middle of the tool to where the syrup or the cheese comes out.
    private var tip: CGPoint { topping == .syrup ? CGPoint(x: -9, y: -157) : CGPoint(x: 0, y: -30) }

    override var surface: Surface { .tablecloth }
    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: 400, y: -345), 170) }

    override func begin() {
        dish = DishNode(meal: meal, diameter: 570)
        dish.position = CGPoint(x: -80, y: -60)
        addShadow(under: dish.position, size: CGSize(width: 566, height: 566), cornerRadius: 283)
        addChild(dish)
        cover.zPosition = 5
        addChild(cover)

        let isSyrup = topping == .syrup
        let count = max(isSyrup ? level.syrupSpots : level.cheeseSpots, 1)
        // The top pancake is an oval in the upper half of its picture.
        let centre = isSyrup ? CGPoint(x: 0, y: 0.45) : .zero
        let radii = isSyrup ? CGPoint(x: 0.75, y: 0.36) : CGPoint(x: 0.85, y: 0.85)
        spots = (0..<count).map { i in
            let angle = CGFloat(i) * 2.39996 + 2.4, r = sqrt((CGFloat(i) + 0.5) / CGFloat(count))
            let place = centre + CGPoint(x: cos(angle) * r * radii.x, y: sin(angle) * r * radii.y)
            return Spot(place: dish.position + place * dish.toppingRadius)
        }

        let node = Art.sprite(isSyrup ? "tool_syrup" : "tool_grater", width: isSyrup ? 150 : 200)
        node.zPosition = 50
        tool = add(Draggable(node, home: CGPoint(x: 390, y: 30), radius: 170), label: isSyrup ? "Maple syrup" : "Cheese grater")
        tool.onTap = { [weak self] in self?.coverNext() }
        tool.onMove = { [weak self] old, new in self?.moved(from: old, to: new) }
    }

    override var hintPoint: CGPoint? { isBusy || spots.allSatisfy { $0.left <= 0 } ? nil : dish.position }

    override func tapped(at point: CGPoint) { coverNext() }

    private func coverNext() {
        guard !isBusy, let index = spots.firstIndex(where: { $0.left > 0 }) else { return }
        isBusy = true
        tool.isEnabled = false
        tool.node.glide(to: spots[index].place - tip, duration: 0.4) { [weak self] in
            guard let self else { return }
            fill(index)
            if topping == .cheese, !Motion.isReduced {
                tool.node.run(.sequence([.moveBy(x: 0, y: 24, duration: 0.1), .moveBy(x: 0, y: -24, duration: 0.1)]))
            }
            after(0.3) { [weak self] in
                guard let self else { return }
                tool.isEnabled = true
                isBusy = false
                tool.node.glide(to: tool.home, duration: 0.5)
            }
        }
    }

    private func moved(from old: CGPoint, to new: CGPoint) {
        guard !isBusy else { return }
        let point = new + tip, travel = min(old.distance(to: new), 40)
        for index in spots.indices where spots[index].left > 0 && spots[index].place.distance(to: point) < (topping == .syrup ? 48 : 70) {
            spots[index].left -= travel / 90
            if spots[index].left <= 0 { fill(index) }
        }
    }

    private func fill(_ index: Int) {
        spots[index].left = 0
        context.sound.play(topping == .syrup ? .plop : .roll)
        if topping == .syrup { addPuddle(at: spots[index].place) } else { addShreds(at: spots[index].place) }
        if spots.allSatisfy({ $0.left <= 0 }) { settle() }
    }

    private func addPuddle(at place: CGPoint) {
        let width = 270 / sqrt(CGFloat(spots.count))
        let puddle = SKShapeNode(ellipseOf: CGSize(width: width, height: width * 0.62))
        puddle.fillColor = Palette.syrup
        puddle.strokeColor = .clear
        puddle.position = place
        cover.addChild(puddle)
        puddle.fadeInSoftly(0.2)
        guard !Motion.isReduced else { return }
        puddle.setScale(0.3)
        puddle.run(SKAction.scale(to: 1, duration: 0.6).eased())
    }

    private func addShreds(at place: CGPoint) {
        for i in 0..<9 {
            let shred = DishNode.cheeseShred(length: 34)
            let angle = CGFloat(i) * 2.4
            shred.position = place + CGPoint(x: cos(angle), y: sin(angle)) * (62 * sqrt(CGFloat(i) / 9))
            shred.zRotation = angle * 1.7 + place.x
            cover.addChild(shred)
            shred.fadeInSoftly(0.3)
        }
    }

    /// The syrup runs together and down the sides. From here on it belongs to the dish.
    private func settle() {
        isBusy = true
        remove(tool)
        after(0.7) { [weak self] in
            guard let self else { return }
            tool.node.glide(to: tool.home, duration: 0.5)
            if topping == .syrup { meal.hasSyrup = true } else { meal.hasCheese = true }
            let finished = DishNode(meal: meal, diameter: dish.diameter)
            finished.position = dish.position
            finished.zPosition = 4
            addChild(finished)
            finished.fadeInSoftly(0.8)
            cover.run(.sequence([.wait(forDuration: 0.5), .fadeAlpha(to: 0, duration: 0.6)]))
            finish(after: 1.8)
        }
    }
}
