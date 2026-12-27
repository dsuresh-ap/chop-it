import SpriteKit

/// Everything a station may use.
struct StationContext {
    let meal: MealState
    let sound = SoundPlayer.shared
    let speaker = Speaker.shared
}

/// Base class for every mini game. Lay out inside x -512...512, y -384...384, origin in the centre.
///
/// Subclasses override `begin()`, `hintPoint`, and whichever of `tapped(at:)` and `rubbed(from:to:)`
/// they need, and call `finish()` when the step is done.
/// `hintPoint` must always be the next place to tap, or nil while an animation is playing.
/// Tapping `hintPoint` over and over must complete the station.
class StationNode: SKNode {
    static let area = CGRect(x: -512, y: -384, width: 1024, height: 768)
    /// Top edge of the kitchen counter. Things that stand on the counter sit below this line.
    static let counterTop: CGFloat = -40

    let context: StationContext
    var meal: MealState { context.meal }
    var level: Difficulty { context.meal.level }
    var onFinish: () -> Void = {}
    private(set) var isFinished = false

    private var draggables: [Draggable] = []
    private weak var crust: SKNode?
    private struct Press {
        var start: CGPoint, last: CGPoint, travel: CGFloat = 0, item: Draggable?, grab: CGPoint
        /// Where and when the finger last really moved, so that a trembling palm counts as resting.
        var anchor: CGPoint, movedAt: TimeInterval = 0
        var isMoving: Bool { CACurrentMediaTime() - movedAt < 0.6 }
    }
    private var presses: [ObjectIdentifier: Press] = [:]
    private let wobble: CGFloat = 30

    required init(context: StationContext) {
        self.context = context
        super.init()
    }

    required init?(coder: NSCoder) { fatalError("Stations are created in code") }

    // MARK: For subclasses

    func begin() {}
    /// Choose `.tablecloth` when the tools are drawn from above.
    var surface: Surface { .counter(top: Self.counterTop) }
    var hintPoint: CGPoint? { nil }
    /// Where a friend stands and watches (bottom middle, and width). Nil when a friend is there for another reason.
    /// Keep it clear of everything that is tapped. A tap on the friend is answered by the friend, not by the station.
    var watcherSpot: (point: CGPoint, width: CGFloat)? { nil }
    /// A tap that did not land on an enabled draggable.
    func tapped(at point: CGPoint) {}
    /// A finger moving that is not carrying a draggable.
    func rubbed(from: CGPoint, to: CGPoint) {}

    private(set) var watcher: GuestNode?

    /// Called by KitchenScene after `begin()`.
    func addWatcher() {
        guard let spot = watcherSpot else { return }
        let friend = GuestNode(meal.recipe.guest, width: spot.width)
        friend.position = spot.point
        friend.zPosition = -0.5         // behind everything on the counter
        friend.looksLeft = spot.point.x > 0
        if case .counter = surface {} else { friend.addShelf() }
        addChild(friend)
        watcher = friend
    }

    private func isOnWatcher(_ point: CGPoint) -> Bool {
        guard let watcher, watcher.parent === self else { return false }
        return abs(point.x - watcher.position.x) < watcher.size.width / 2
            && (0...watcher.size.height).contains(point.y - watcher.position.y)
    }

    @discardableResult
    func add(_ item: Draggable, label: String? = nil) -> Draggable {
        if item.node.parent == nil { addChild(item.node) }
        if let label { item.node.makeAccessible(label) }
        draggables.append(item)
        return item
    }

    func remove(_ item: Draggable) {
        draggables.removeAll { $0 === item }
        for key in presses.keys where presses[key]?.item === item { presses[key]?.item = nil }
    }

    /// Ends the step: two soft notes, a short rest, then the next station. Later calls do nothing.
    func finish(after rest: TimeInterval = 0.9) {
        guard !isFinished else { return }
        isFinished = true
        stopHints()
        context.sound.play(.ready)
        watcher?.cheer()
        after(rest) { [weak self] in self?.onFinish() }
    }

    /// A flat, soft shadow for something seen from above.
    func addShadow(under centre: CGPoint, size: CGSize, cornerRadius: CGFloat) {
        let shadow = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        shadow.fillColor = Palette.ink.withAlphaComponent(0.1)
        shadow.strokeColor = .clear
        shadow.position = centre + CGPoint(x: 10, y: -18)
        shadow.zPosition = -1
        addChild(shadow)
    }

    /// Calls `tick` on every frame with the seconds since the last one, until the key is removed.
    func everyFrame(_ key: String, _ tick: @escaping (CGFloat) -> Void) {
        var last: CGFloat = 0
        run(.customAction(withDuration: 3600) { _, now in
            tick(now - last)
            last = now
        }, withKey: key)
    }

    /// Not that one, or not now. The same soft answer everywhere: no buzzer, nothing is lost.
    func refuse(_ node: SKNode) {
        guard node.action(forKey: "shake") == nil else { return }
        node.shakeHead()
        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.3)
    }

    /// Food that waits in the heat gets darker, and burns if nobody comes.
    func startBrowning(_ food: SKNode, radius: CGFloat, patience: TimeInterval, burnt: @escaping () -> Void) {
        let crust = SKShapeNode(circleOfRadius: radius)
        crust.fillColor = Palette.ink
        crust.strokeColor = .clear
        crust.zPosition = 5
        crust.alpha = 0
        food.addChild(crust)
        self.crust = crust
        crust.run(.fadeAlpha(to: 0.35, duration: patience), withKey: "fade")
        run(.sequence([.wait(forDuration: patience), .run { [weak self] in
            self?.crust?.run(.fadeAlpha(to: 0.8, duration: 0.5), withKey: "fade")
            burnt()
        }]), withKey: "burn")
    }

    /// Someone came in time.
    func stopBrowning() {
        removeAction(forKey: "burn")
        crust?.removeAction(forKey: "fade")
    }

    /// A little smoke from something that cooked too long.
    func puffSmoke(at point: CGPoint) {
        for i in 0..<3 {
            let puff = SKShapeNode(circleOfRadius: 34 + CGFloat(i) * 8)
            puff.fillColor = Palette.cream.withAlphaComponent(0.55)
            puff.strokeColor = .clear
            puff.position = point + CGPoint(x: CGFloat(i - 1) * 52, y: CGFloat(i % 2) * 24)
            puff.zPosition = 60
            puff.alpha = 0
            addChild(puff)
            if !Motion.isReduced { puff.run(SKAction.moveBy(x: 0, y: 130, duration: 1.8).eased()) }
            puff.run(.sequence([.fadeAlpha(to: 1, duration: 0.4), .fadeAlpha(to: 0, duration: 1.4), .removeFromParent()]))
        }
    }

    // MARK: Touch routing (called by KitchenScene, points in station space)

    func touchDown(_ id: ObjectIdentifier, _ point: CGPoint) {
        guard !isFinished else { return }
        restartHints()
        // A resting palm holds nothing: only a finger that is moving an item keeps others off it.
        let held = presses.values.filter(\.isMoving).compactMap(\.item)
        let item = draggables
            .filter { item in item.isEnabled && !held.contains { $0 === item } }
            .map { ($0, $0.node.position.distance(to: point)) }
            .filter { $0.1 <= $0.0.radius }
            .min { $0.1 < $1.1 }?.0
        presses[id] = Press(start: point, last: point, item: item, grab: (item?.node.position ?? point) - point, anchor: point)
        item?.node.removeAction(forKey: "glide")
        if Motion.isReduced { item?.node.alpha = 1 }     // a cut-off fade must not leave it see-through
    }

    func touchMoved(_ id: ObjectIdentifier, _ point: CGPoint) {
        guard var press = presses[id], !isFinished else { return }
        let from = press.last
        press.travel = max(press.travel, press.start.distance(to: point))
        press.last = point
        if press.travel > wobble, press.anchor.distance(to: point) > 10 {
            press.anchor = point
            press.movedAt = CACurrentMediaTime()
            restartHints()
            if let item = press.item {      // whoever moves it has it; fingers resting on it let go
                for other in presses.keys where other != id && presses[other]?.item === item { presses[other] = nil }
            }
        }
        presses[id] = press
        if let item = press.item {
            guard item.isEnabled, press.travel > wobble else { return }
            let old = item.node.position
            let x = min(max(point.x + press.grab.x, Self.area.minX), Self.area.maxX)
            let y = min(max(point.y + press.grab.y, Self.area.minY), Self.area.maxY)
            item.node.position = CGPoint(x: x, y: y)
            item.onMove(old, item.node.position)
        } else {
            rubbed(from: from, to: point)
        }
    }

    func touchUp(_ id: ObjectIdentifier, _ point: CGPoint, cancelled: Bool = false) {
        guard let press = presses.removeValue(forKey: id), !isFinished else { return }
        restartHints()
        if let item = press.item {
            if cancelled || !item.isEnabled {
                sendHome(item)
            } else if press.travel <= wobble {
                item.onTap()
                sendHome(item)
            } else if !item.onDrop(item.node.position) {
                sendHome(item)
            }
        } else if !cancelled, press.travel <= wobble {
            if isOnWatcher(point) {
                context.sound.play(.pick)
                watcher?.cheer()
            } else {
                tapped(at: point)
            }
        }
    }

    /// Nothing is ever left stranded: an item nobody else is moving goes back to its `home`.
    private func sendHome(_ item: Draggable) {
        guard draggables.contains(where: { $0 === item }), item.node.action(forKey: "glide") == nil,
              item.node.position.distance(to: item.home) > 1 else { return }
        item.node.glide(to: item.home)
    }

    // MARK: Hints

    private var hintWait: TimeInterval = 0
    private weak var hintHand: SKNode?

    func restartHints() {
        hintWait = level.hintDelay
        hintHand?.fadeOutAndRemove(0.2)
        scheduleHint()
    }

    private func scheduleHint() {
        guard !isFinished else { return }
        run(.sequence([.wait(forDuration: hintWait), .run { [weak self] in self?.showHint() }]), withKey: "hint")
    }

    private func stopHints() {
        removeAction(forKey: "hint")
        hintHand?.fadeOutAndRemove(0.2)
    }

    /// One translucent hand, one slow tap, then a longer wait before the next.
    private func showHint() {
        hintWait = min(hintWait * 2, 40)
        defer { scheduleHint() }
        guard let point = hintPoint else { return }
        let hand = Art.sprite("tool_hand", width: 130)
        hand.anchorPoint = CGPoint(x: 0.4, y: 0.95)      // fingertip
        hand.position = point + CGPoint(x: 0, y: Motion.isReduced ? 0 : -30)
        hand.zPosition = 900
        hand.alpha = 0
        addChild(hand)
        hintHand = hand
        var steps: [SKAction] = [.fadeAlpha(to: 0.8, duration: 0.5)]
        if !Motion.isReduced {
            steps += [SKAction.moveBy(x: 0, y: 30, duration: 0.5).eased(), .wait(forDuration: 0.3),
                      SKAction.moveBy(x: 0, y: -30, duration: 0.5).eased()]
        } else {
            steps.append(.wait(forDuration: 1.2))
        }
        steps += [.fadeAlpha(to: 0, duration: 0.5), .removeFromParent()]
        hand.run(.sequence(steps))
    }
}
