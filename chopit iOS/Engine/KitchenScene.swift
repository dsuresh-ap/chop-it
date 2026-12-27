import SpriteKit

/// The only SKScene. It draws the kitchen, routes touches and swaps screens with a slow fade.
final class KitchenScene: SKScene {
    var onParentsCorner: () -> Void = {}
    var safeInsets: UIEdgeInsets = .zero { didSet { layout() } }

    private let world = SKNode()
    private let homeButton = Art.sprite("tool_home", width: 84)
    private var homeButtonArmed = false
    private var screen: StationNode?
    private var backdrop: Backdrop?
    private var steps: [Step] = []
    private var meal: MealState?
    private var clock = PlayClock()

    override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .resizeFill
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        backgroundColor = Palette.wall
    }

    required init?(coder: NSCoder) { fatalError("Created in code") }

    // MARK: Layout

    override func didMove(to view: SKView) {
        addChild(world)
        homeButton.zPosition = 1000
        homeButton.makeAccessible("Home")
        homeButton.isHidden = true
        addChild(homeButton)
        layout()
        NotificationCenter.default.addObserver(self, selector: #selector(leave), name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(comeBack), name: UIApplication.willEnterForegroundNotification, object: nil)
        start()
    }

    @objc private func leave() { clock.leave() }
    @objc private func comeBack() { clock.comeBack() }

    override func didChangeSize(_ oldSize: CGSize) { layout() }

    private func layout() {
        guard size.width > 1, size.height > 1 else { return }
        let fit = Self.fit(in: size, leftInset: safeInsets.left)
        world.setScale(fit.scale)
        world.position.x = fit.shift
        Art.pixelsPerUnit = fit.scale * (view?.traitCollection.displayScale ?? 2)
        // Beside the camera, or under it when the camera has a strip of its own.
        let corner = fit.shift > 0 ? CGPoint(x: safeInsets.left / 2, y: safeInsets.left + 20) : CGPoint(x: safeInsets.left + 40, y: 40)
        homeButton.position = CGPoint(x: -size.width / 2 + corner.x, y: size.height / 2 - safeInsets.top - corner.y)
        homeButton.setScale(min(1, 52 / 84))
    }

    /// The play area sits in the middle, and the wall at its sides is wide enough for the camera and the home button.
    /// The outer screen of iPhone Duo has almost no wall, so there the play area moves aside and leaves them a strip.
    static func fit(in size: CGSize, leftInset: CGFloat) -> (scale: CGFloat, shift: CGFloat) {
        let area = StationNode.area
        let scale = min((size.width - leftInset) / area.width, size.height / area.height)
        let wall = (size.width - area.width * scale) / 2
        return (scale, max(0, leftInset - wall))
    }

    // MARK: Flow

    private func start() {
        #if DEBUG
        // -recipe soup opens a meal; add -station 2 to jump to its third step.
        let defaults = UserDefaults.standard
        if defaults.double(forKey: "speed") > 0 { speed = defaults.double(forKey: "speed") }      // everything, autoplay too
        if defaults.bool(forKey: "autoplay") { startAutoplay() }
        if defaults.bool(forKey: "asleep") { clock = PlayClock(startedAt: .distantPast) }     // with -sleepMinutes 10: bedtime now
        if defaults.string(forKey: "recipe") == "rush" { return startRush() }
        if let name = defaults.string(forKey: "recipe"), let recipe = Recipe(rawValue: name) {
            cook(recipe, from: defaults.integer(forKey: "station"))
            return
        }
        #endif
        showHome()
    }

    func showHome() {
        meal = nil
        steps = []
        let limit = Settings.shared.sleepMinutes
        if limit > 0, clock.minutesPlayed() > Double(limit) {
            let sleep = SleepNode(context: StationContext(meal: MealState(recipe: .soup)))
            sleep.onParents = { [weak self] in self?.onParentsCorner() }
            show(sleep)
            return
        }
        let home = HomeNode(context: StationContext(meal: MealState(recipe: .soup)))
        home.onPick = { [weak self] in self?.cook($0) }
        home.onRush = { [weak self] in self?.startRush() }
        home.onParents = { [weak self] in self?.onParentsCorner() }
        show(home)
    }

    /// A grown-up has been here, so the kitchen may wake up again.
    func parentsCornerClosed() {
        clock = PlayClock()
        if screen is SleepNode { showHome() }
    }

    private func cook(_ recipe: Recipe, from index: Int = 0) {
        let meal = MealState(recipe: recipe, level: Settings.shared.difficulty)
        self.meal = meal
        steps = Array(meal.steps.dropFirst(index))
        #if DEBUG
        if index > 0 { Station.pretendEarlierSteps(meal, before: index) }
        #endif
        nextStep()
    }

    private func startRush() {
        meal = MealState(recipe: .soup, level: Settings.shared.difficulty)      // only its level matters
        steps = [.rush]
        nextStep()
    }

    private func nextStep() {
        while let meal, let step = steps.first, !Station.isNeeded(step, for: meal) { steps.removeFirst() }
        guard let meal, !steps.isEmpty else { return showHome() }
        let station = Station.make(steps.removeFirst(), context: StationContext(meal: meal))
        station.onFinish = { [weak self] in self?.nextStep() }
        show(station)
    }

    private func show(_ next: StationNode) {
        touchTargets.removeAll()
        screen?.onFinish = {}       // a step left early must not move the next one along
        screen?.fadeOutAndRemove(0.45)
        screen = next
        world.addChild(next)
        setBackdrop(next.surface)
        next.fadeInSoftly(0.6)
        next.begin()
        next.addWatcher()
        next.restartHints()
        homeButton.isHidden = next is HomeNode || next is SleepNode
        homeButton.isAccessibilityElement = !homeButton.isHidden     // VoiceOver reads hidden nodes too
        SoundPlayer.shared.isAsleep = next is SleepNode
        armHomeButton(false)
    }

    /// The new picture fades in over the old one, so the screen never dips to a blank colour.
    private func setBackdrop(_ surface: Surface) {
        guard backdrop?.surface != surface else { return }
        let old = backdrop
        let new = Backdrop(surface)
        new.zPosition = -100
        old?.zPosition = -110
        world.addChild(new)
        backdrop = new
        if old != nil { new.fadeInSoftly(0.6) }
        old?.run(.sequence([.wait(forDuration: 0.7), .removeFromParent()]))
    }

    // MARK: Home button: the first tap wakes it, the second goes home

    private func armHomeButton(_ armed: Bool) {
        homeButtonArmed = armed
        homeButton.removeAllActions()
        homeButton.run(.group([.fadeAlpha(to: armed ? 1 : 0.45, duration: 0.25),
                               SKAction.scale(to: armed ? 0.85 : 0.62, duration: 0.25).eased()]))
        if armed { homeButton.after(3) { [weak self] in self?.armHomeButton(false) } }
    }

    // MARK: Touches

    private var touchTargets: [ObjectIdentifier: StationNode] = [:]

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            if !homeButton.isHidden, homeButton.position.distance(to: touch.location(in: self)) < 34 {
                if homeButtonArmed { showHome() } else { armHomeButton(true) }
                continue
            }
            guard let screen else { continue }
            touchTargets[ObjectIdentifier(touch)] = screen
            screen.touchDown(ObjectIdentifier(touch), touch.location(in: screen))
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            guard let target = touchTargets[ObjectIdentifier(touch)] else { continue }
            target.touchMoved(ObjectIdentifier(touch), touch.location(in: target))
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { release(touches, cancelled: false) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { release(touches, cancelled: true) }

    private func release(_ touches: Set<UITouch>, cancelled: Bool) {
        for touch in touches {
            guard let target = touchTargets.removeValue(forKey: ObjectIdentifier(touch)) else { continue }
            target.touchUp(ObjectIdentifier(touch), touch.location(in: target), cancelled: cancelled)
        }
    }

    #if DEBUG
    /// Taps hintPoint again and again. Proves a meal can be finished by tapping alone.
    private func startAutoplay() {
        let id = ObjectIdentifier(self)
        run(.repeatForever(.sequence([.wait(forDuration: 0.7), .run { [weak self] in
            guard let screen = self?.screen, let point = screen.hintPoint else { return }
            print("AUTOPLAY \(type(of: screen)) tap \(Int(point.x)),\(Int(point.y))")
            screen.touchDown(id, point)
            screen.touchUp(id, point)
        }])))
    }
    #endif
}
