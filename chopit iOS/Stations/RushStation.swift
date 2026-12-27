import SpriteKit

/// Customer rush: friends sit down and order at the same time. Tap a dish on the menu to cook it, and tap it again
/// when it is ready to hand it over. On hard, friends may want two dishes, and dishes burn. Nobody ever leaves hungry.
final class RushStation: StationNode {
    private final class Friend {
        let name: String
        let x: CGFloat
        let node = SKNode()
        let guest: GuestNode
        var wants: [(recipe: Recipe, picture: SKNode, isServed: Bool)] = []

        init(name: String, x: CGFloat) {
            self.name = name
            self.x = x
            guest = GuestNode(name, width: 180)
        }

        func wants(_ recipe: Recipe) -> Bool { wants.contains { !$0.isServed && $0.recipe == recipe } }
        var isFed: Bool { wants.allSatisfy(\.isServed) }
    }

    private final class Dish {
        enum Stage { case cooking, ready, burnt }
        let recipe: Recipe
        let item: Draggable
        let picture: SKSpriteNode
        let bar: SKNode
        var stage = Stage.cooking

        init(recipe: Recipe, item: Draggable, picture: SKSpriteNode, bar: SKNode) {
            self.recipe = recipe
            self.item = item
            self.picture = picture
            self.bar = bar
        }
    }

    private static let tableTop: CGFloat = 20
    private let hobY: CGFloat = -82
    private let menuY: CGFloat = -290

    private var seats: [Friend?] = []
    private var hobs: [Dish?] = []
    private var menu: [(recipe: Recipe, home: CGPoint)] = []
    private var toCome = 0

    override var surface: Surface { .counter(top: Self.tableTop) }

    override func begin() {
        toCome = level.rushFriends
        seats = Array(repeating: nil, count: max(level.rushSeats, 1))
        hobs = Array(repeating: nil, count: seats.count)
        for i in hobs.indices { addHob(i) }
        addMenu()
        for i in seats.indices { after(0.4 + Double(i) * 1.6) { [weak self] in self?.sitDown(at: i) } }
    }

    private func column(_ index: Int) -> CGFloat {
        (CGFloat(index) - CGFloat(seats.count - 1) / 2) * (seats.count > 2 ? 310 : 400)
    }

    /// First what is in the way, then what is ready, then what nobody is cooking yet.
    override var hintPoint: CGPoint? {
        for case let dish? in hobs where dish.stage == .burnt { return dish.item.home }
        for case let dish? in hobs where dish.stage == .ready { return dish.item.home }
        guard hobs.contains(where: { $0 == nil }) else { return nil }
        var coming = hobs.compactMap { $0?.recipe }
        for want in seats.compactMap({ $0 }).flatMap(\.wants) where !want.isServed {
            if let index = coming.firstIndex(of: want.recipe) { coming.remove(at: index); continue }
            return menu.first { $0.recipe == want.recipe }?.home
        }
        return nil
    }

    // MARK: Friends

    private func sitDown(at index: Int) {
        guard toCome > 0, seats[index] == nil else { return }
        toCome -= 1
        let here = Set(seats.compactMap { $0?.name })
        let friend = Friend(name: ["bear", "bunny", "cat"].filter { !here.contains($0) }.randomElement() ?? "bear", x: column(index))
        seats[index] = friend

        friend.node.addChild(friend.guest)
        friend.node.position = CGPoint(x: friend.x, y: Self.tableTop)
        friend.node.zPosition = 3

        let dishes = Recipe.allCases.shuffled().prefix(.random(in: 1...max(level.rushDishes, 1)))
        let size = CGSize(width: CGFloat(dishes.count) * 118 + 22, height: 112)
        let bubble = SKShapeNode(rectOf: size, cornerRadius: 30)
        bubble.fillColor = Palette.cream
        bubble.strokeColor = Palette.counterEdge
        bubble.lineWidth = 6
        bubble.position.y = 252
        friend.node.addChild(bubble)
        for (i, recipe) in dishes.enumerated() {
            let picture = Art.sprite(recipe.cardArt, width: 106)
            picture.position.x = (CGFloat(i) - CGFloat(dishes.count - 1) / 2) * 118
            picture.zPosition = 1
            bubble.addChild(picture)
            friend.wants.append((recipe, picture, false))
        }
        friend.node.makeAccessible("Friend would like " + dishes.map(\.word).joined(separator: " and "))
        addChild(friend.node)
        friend.node.fadeInSoftly(0.5)
        context.sound.play(.ready)
    }

    private func leave(_ friend: Friend) {
        context.sound.play(.yum)
        after(0.7) { [weak self] in
            guard let self, let index = seats.firstIndex(where: { $0 === friend }) else { return }
            friend.node.fadeOutAndRemove(0.5)
            seats[index] = nil
            if toCome > 0 {
                after(0.8) { [weak self] in self?.sitDown(at: index) }
            } else if seats.allSatisfy({ $0 == nil }) {
                finish(after: 1.2)
            }
        }
    }

    // MARK: Cooking

    private func addHob(_ index: Int) {
        let plate = SKShapeNode(ellipseOf: CGSize(width: 214, height: 62))
        plate.fillColor = Palette.counterEdge
        plate.strokeColor = .clear
        plate.position = CGPoint(x: column(index), y: hobY - 62)
        addChild(plate)
        let top = SKShapeNode(ellipseOf: CGSize(width: 186, height: 48))
        top.fillColor = UIColor(hex: 0x7F6049)
        top.strokeColor = .clear
        top.position = plate.position + CGPoint(x: 0, y: 3)
        top.zPosition = 0.5
        addChild(top)
    }

    private func addMenu() {
        let tray = SKShapeNode(rectOf: CGSize(width: 986, height: 142), cornerRadius: 40)
        tray.fillColor = Palette.cream
        tray.strokeColor = Palette.counterEdge
        tray.lineWidth = 7
        tray.position.y = menuY
        addChild(tray)
        for (i, recipe) in Recipe.allCases.enumerated() {
            let home = CGPoint(x: (CGFloat(i) - 2.5) * 160, y: menuY)
            let stock = Art.sprite(recipe.cardArt, width: 138)
            stock.position = home
            stock.zPosition = 1
            addChild(stock)
            // One always stays on the menu; the child takes another.
            let node = Art.sprite(recipe.cardArt, width: 138)
            node.zPosition = 30
            let item = add(Draggable(node, home: home, radius: 80), label: recipe.word)
            item.onTap = { [weak self, weak node] in
                if let node { self?.cook(recipe, from: node) }
            }
            item.onDrop = { [weak self, weak node] point in
                guard let self, let node, point.y > menuY + 90 else { return false }
                cook(recipe, from: node)
                node.position = home
                return true
            }
            menu.append((recipe, home))
        }
    }

    private func cook(_ recipe: Recipe, from source: SKNode) {
        guard let index = hobs.firstIndex(where: { $0 == nil }) else { return refuse(source) }
        context.sound.play(.pick)
        let node = SKNode(), home = CGPoint(x: column(index), y: hobY)
        node.zPosition = 20
        let picture = Art.sprite(recipe.cardArt, width: 168)
        picture.alpha = 0.45
        node.addChild(picture)
        let bar = timeBar()
        node.addChild(bar)
        let dish = Dish(recipe: recipe, item: Draggable(node, home: home, radius: 105), picture: picture, bar: bar)
        hobs[index] = dish
        node.position = source.position
        addChild(node)
        node.glide(to: home, duration: 0.4)

        bar.children.last?.run(.scaleX(to: 1, duration: level.rushCooking))
        picture.run(.fadeAlpha(to: 0.8, duration: level.rushCooking))
        node.after(level.rushCooking) { [weak self, weak dish] in
            if let dish { self?.isReady(dish) }
        }
    }

    private func timeBar() -> SKNode {
        let bar = SKNode()
        bar.position.y = -84
        let back = SKSpriteNode(color: Palette.cream, size: CGSize(width: 140, height: 12))
        bar.addChild(back)
        let front = SKSpriteNode(color: Palette.leaf, size: CGSize(width: 140, height: 12))
        front.anchorPoint.x = 0
        front.position.x = -70
        front.zPosition = 1
        front.xScale = 0
        bar.addChild(front)
        return bar
    }

    private func isReady(_ dish: Dish) {
        dish.stage = .ready
        dish.bar.fadeOutAndRemove(0.2)
        dish.picture.run(.fadeAlpha(to: 1, duration: 0.2))
        dish.picture.nudge()
        context.sound.play(.sizzle)
        dish.item.onTap = { [weak self, weak dish] in
            if let dish { self?.hand(dish, to: nil) }
        }
        dish.item.onDrop = { [weak self, weak dish] point in
            guard let self, let dish, dish.stage == .ready, point.y > 0,
                  let friend = seats.compactMap({ $0 }).min(by: { abs($0.x - point.x) < abs($1.x - point.x) }) else { return false }
            guard friend.wants(dish.recipe) else { refuse(friend.node); return false }
            hand(dish, to: friend)
            return true
        }
        add(dish.item, label: dish.recipe.word)

        guard let patience = level.rushPatience else { return }
        dish.picture.run(.sequence([.colorize(with: Palette.ink, colorBlendFactor: 0.45, duration: patience), .run { [weak self, weak dish] in
            guard let self, let dish else { return }
            dish.stage = .burnt
            dish.picture.run(.colorize(with: Palette.ink, colorBlendFactor: 0.95, duration: 0.3))
            puffSmoke(at: dish.item.home)
        }]), withKey: "burn")
    }

    /// Without a friend named, it goes to the first one who wants it. If nobody does, or it is burnt, it is cleared away.
    private func hand(_ dish: Dish, to friend: Friend?) {
        guard let index = hobs.firstIndex(where: { $0 === dish }) else { return }
        remove(dish.item)
        hobs[index] = nil
        dish.picture.removeAction(forKey: "burn")
        context.sound.play(.pick)
        let eater = friend ?? seats.compactMap { $0 }.first { $0.wants(dish.recipe) }
        guard dish.stage == .ready, let eater, let want = eater.wants.firstIndex(where: { !$0.isServed && $0.recipe == dish.recipe }) else {
            dish.item.node.shakeHead()
            dish.item.node.fadeOutAndRemove(0.5)
            return
        }
        eater.wants[want].isServed = true
        eater.wants[want].picture.run(.fadeAlpha(to: 0.22, duration: 0.4))
        eater.guest.setMouth(open: true)
        dish.item.node.glide(to: CGPoint(x: eater.x, y: Self.tableTop + 92), scale: 0.35, duration: 0.55) { [weak self, weak eater] in
            dish.item.node.fadeOutAndRemove(0.2)
            guard let self, let eater else { return }
            context.sound.play(.munch)
            eater.guest.openMouth(for: 0.4)
            if eater.isFed { leave(eater) }
        }
    }
}
