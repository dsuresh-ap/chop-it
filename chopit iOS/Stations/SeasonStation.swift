import SpriteKit

/// Shake salt and herbs into the soup as the card says, then tap the friend to let them taste it.
/// Too little gets a shake of the head. Too much gets a hot face, and water takes it out again. Not on easy.
final class SeasonStation: StationNode {
    private let potCentre = CGPoint(x: -40, y: -20)
    private let friendCentre = CGPoint(x: 385, y: -210)

    private var kinds: [Seasoning] = []
    private var wanted: [Seasoning: Int] = [:]
    private var shaken: [Seasoning: Int] = [:]
    private var grains: [Seasoning: [SKNode]] = [:]
    private var shakers: [Seasoning: Draggable] = [:]
    private var card: OrderCard!
    private let pot = SKNode()
    private let friend = SKNode()
    private var guest: GuestNode!
    private var isBusy = false

    override var surface: Surface { .tablecloth }

    override func begin() {
        addShadow(under: potCentre, size: CGSize(width: 480, height: 480), cornerRadius: 240)
        pot.position = potCentre
        pot.addChild(Art.sprite("tool_pot", width: 500))
        pot.addSoup(of: meal, radius: 188)
        addChild(pot)

        kinds = Seasoning.allCases.filter { level.seasonings[$0] != nil }
        for (kind, home) in zip(kinds, addTray(x: -402, slots: kinds.count)) {
            wanted[kind] = level.seasonings[kind].map { .random(in: $0) }
            addShaker(kind, home: home)
        }
        addFriend()

        let entries = kinds.flatMap { kind in Array(repeating: kind, count: wanted[kind] ?? 0) }
        card = OrderCard(entries.map { .picture($0.art) },
                         label: "Friend would like " + kinds.map { "\(wanted[$0] ?? 0) \($0.rawValue)" }.joined(separator: ", "),
                         columns: min(entries.count, 3), guest: nil, shownFor: level.orderShownFor, cell: 68)
        card.position = CGPoint(x: 385, y: 130)
        addChild(card)
    }

    override var hintPoint: CGPoint? {
        if isBusy { return nil }
        if let kind = kinds.first(where: { count($0) < wanted[$0] ?? 0 }) { return shakers[kind]?.home }
        return friendCentre
    }

    override func tapped(at point: CGPoint) {
        if card.contains(tap: point) {
            card.peek()
        } else if abs(point.x - friendCentre.x) < 130, point.y < -80 {
            taste()
        }
    }

    private func count(_ kind: Seasoning) -> Int { shaken[kind] ?? 0 }

    // MARK: Shaking

    private func addShaker(_ kind: Seasoning, home: CGPoint) {
        let node = Art.sprite(kind.art, width: 104)
        node.zPosition = 40
        let item = add(Draggable(node, home: home, radius: 92), label: kind.rawValue.capitalized)
        item.onTap = { [weak self] in self?.shake(kind) }
        item.onDrop = { [weak self] point in
            guard let self, point.distance(to: potCentre) < 290 else { return false }
            shake(kind)
            return true
        }
        shakers[kind] = item
    }

    private func shake(_ kind: Seasoning) {
        guard !isBusy, let item = shakers[kind] else { return }
        isBusy = true
        shaken[kind, default: 0] += 1
        let node = item.node
        node.run(SKAction.rotate(toAngle: .pi * 0.8, duration: Motion.isReduced ? 0 : 0.3).eased())
        node.glide(to: potCentre + CGPoint(x: 20, y: 150), duration: 0.35) { [weak self, weak node] in
            guard let self, let node else { return }
            context.sound.play(.stir)
            sprinkle(kind)
            if !Motion.isReduced {
                node.run(.sequence([.moveBy(x: 0, y: -26, duration: 0.1), .moveBy(x: 0, y: 26, duration: 0.1)]))
            }
            node.after(0.3) { [weak self, weak node] in
                node?.run(SKAction.rotate(toAngle: 0, duration: Motion.isReduced ? 0 : 0.3).eased())
                node?.glide(to: item.home, duration: 0.4) { self?.isBusy = false }
            }
        }
    }

    private func sprinkle(_ kind: Seasoning) {
        for _ in 0..<12 {
            let grain = SKShapeNode(ellipseOf: kind == .salt ? CGSize(width: 9, height: 9) : CGSize(width: 18, height: 8))
            grain.fillColor = kind == .salt ? Palette.cream : UIColor(hex: 0x5F7750)
            grain.strokeColor = .clear
            let angle = CGFloat.random(in: 0...(2 * .pi)), r = 160 * sqrt(CGFloat.random(in: 0...1))
            grain.position = CGPoint(x: cos(angle) * r, y: sin(angle) * r)
            grain.zRotation = angle
            grain.zPosition = 5
            pot.addChild(grain)
            grain.fadeInSoftly(0.25)
            grains[kind, default: []].append(grain)
        }
    }

    // MARK: Tasting

    private func addFriend() {
        guest = GuestNode(meal.recipe.guest, width: 210)
        guest.position.y = -guest.size.height / 2
        friend.addChild(guest)
        friend.position = friendCentre
        friend.zPosition = 3
        friend.makeAccessible("Friend, taste")
        addChild(friend)
    }

    private func taste() {
        guard !isBusy else { return }
        isBusy = true
        context.sound.play(.munch)
        guest.openMouth(for: 0.7)
        after(1) { [weak self] in self?.react() }
    }

    private func react() {
        let tooMuch = kinds.filter { count($0) > wanted[$0] ?? 0 }
        if !tooMuch.isEmpty {
            refuse(friend)
            guest.turnRed()
            guest.openMouth(for: 1.1)
            after(1.2) { [weak self] in
                guard let self else { return }
                context.sound.play(.splash)
                for kind in tooMuch {
                    grains[kind]?.forEach { $0.fadeOutAndRemove(0.6) }
                    grains[kind] = []
                    shaken[kind] = 0
                }
                card.peek()
                isBusy = false
            }
        } else if kinds.contains(where: { count($0) < wanted[$0] ?? 0 }) {
            refuse(friend)
            card.peek()
            isBusy = false
        } else {
            context.sound.play(.yum)
            friend.nudge()
            finish(after: 1.2)
        }
    }
}
