import SpriteKit

/// Pull the peeler down over the skin, or tap for one stroke. Only foods with a skin come by. Not on easy.
final class PeelStation: StationNode {
    private struct Skin {
        let node: SKSpriteNode
        let x: CGFloat
        var amount: CGFloat = 1
    }

    private let foodWidth: CGFloat = 470
    private let foodCentre = CGPoint(x: -40, y: -50)
    private let heap = CGPoint(x: 420, y: -270)
    private let peelerWidth: CGFloat = 122
    /// From the middle of the peeler down to its blade.
    private var bladeDrop: CGFloat { peelerWidth * 103 / 120 }
    private var foodHeight: CGFloat { foodWidth * 0.75 }

    private var queue: [Food] = []
    private var food: Food?
    private var whole = SKNode()
    private var skins: [Skin] = []
    private var skinWidth: CGFloat = 100
    private var peeler: Draggable!
    private var isBusy = true

    override var surface: Surface { .tablecloth }
    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: -250, y: 190), 150) }

    override func begin() {
        let boardCentre = foodCentre - CGPoint(x: 0, y: 10)
        addShadow(under: boardCentre, size: CGSize(width: 700, height: 438), cornerRadius: 44)
        let board = Art.sprite("tool_board", width: 700)
        board.position = boardCentre
        addChild(board)

        let node = Art.sprite("tool_peeler", width: peelerWidth)
        node.zPosition = 50
        peeler = add(Draggable(node, home: CGPoint(x: 400, y: 120), radius: 130), label: "Peeler")
        peeler.onTap = { [weak self] in self?.stroke() }
        peeler.onMove = { [weak self] old, new in self?.scrape(from: old, to: new) }

        queue = meal.chosen.filter { $0.flesh != nil }
        nextFood()
    }

    override var hintPoint: CGPoint? { isBusy ? nil : foodCentre }

    override func tapped(at point: CGPoint) {
        if point.distance(to: foodCentre) < 330 { stroke() }
    }

    private func nextFood() {
        guard !queue.isEmpty else { return finish() }
        let next = queue.removeFirst()
        food = next
        whole = SKNode()
        whole.position = foodCentre
        whole.zPosition = 10
        addChild(whole)
        whole.addChild(SKSpriteNode(texture: Art.peeled(next, width: foodWidth), size: CGSize(width: foodWidth, height: foodHeight)))

        // Only the part of the picture with food in it is divided, so every stroke takes something off.
        let extent = Art.extent(next.wholeArt), count = level.peelStrips
        let share = (extent.upperBound - extent.lowerBound) / CGFloat(count)
        skinWidth = share * foodWidth
        let texture = Art.texture(next.wholeArt, width: foodWidth)
        skins = (0..<count).map { i in
            let left = extent.lowerBound + CGFloat(i) * share
            let strip = SKSpriteNode(texture: Slicing.texture(CGRect(x: left, y: 0, width: share, height: 1), of: texture),
                                     size: CGSize(width: skinWidth + 0.5, height: foodHeight))
            strip.position.x = (left + share / 2 - 0.5) * foodWidth
            strip.zPosition = 1
            whole.addChild(strip)
            return Skin(node: strip, x: strip.position.x)
        }
        whole.fadeInSoftly()
        after(0.45) { [weak self] in self?.isBusy = false }
    }

    /// The peeler does one strip by itself.
    private func stroke() {
        guard !isBusy, let index = skins.firstIndex(where: { $0.amount > 0 }) else { return }
        isBusy = true
        peeler.isEnabled = false
        let x = foodCentre.x + skins[index].x, reach = foodHeight * 0.38
        peeler.node.glide(to: CGPoint(x: x, y: foodCentre.y + reach + bladeDrop), duration: 0.25) { [weak self] in
            guard let self else { return }
            peeler.node.glide(to: CGPoint(x: x, y: foodCentre.y - reach + bladeDrop), duration: 0.35) { [weak self] in
                guard let self else { return }
                peeler.isEnabled = true
                peeler.node.glide(to: peeler.home)
                isBusy = false
                takeOff(index)
            }
        }
    }

    /// Only downward pulls peel, like the real thing.
    private func scrape(from old: CGPoint, to new: CGPoint) {
        guard !isBusy, new.y < old.y else { return }
        let blade = new - foodCentre - CGPoint(x: 0, y: bladeDrop)
        guard abs(blade.y) < foodHeight * 0.55,
              let index = skins.indices.filter({ skins[$0].amount > 0 }).min(by: { abs(skins[$0].x - blade.x) < abs(skins[$1].x - blade.x) }),
              abs(skins[index].x - blade.x) < skinWidth * 0.6 else { return }
        skins[index].amount -= min(old.y - new.y, 60) / (foodHeight * 0.55)
        if skins[index].amount <= 0 { takeOff(index) }
    }

    private func takeOff(_ index: Int) {
        skins[index].amount = 0
        context.sound.play(.roll)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.4)
        let strip = skins[index].node
        strip.zPosition = 30
        strip.glide(to: heap - foodCentre, scale: 0.3, duration: 0.6) { [weak strip] in strip?.fadeOutAndRemove(0.3) }
        if skins.allSatisfy({ $0.amount <= 0 }) { peeled() }
    }

    private func peeled() {
        guard let food else { return }
        isBusy = true
        meal.peeled.insert(food)
        let done = whole
        after(0.8) { [weak self] in
            self?.context.sound.play(.place)
            done.fadeOutAndRemove(0.4)
            self?.after(0.3) { [weak self] in self?.nextFood() }
        }
    }
}
