import SpriteKit

/// The home screen: six meals on two kitchen shelves, a radio, chef's hats for the difficulty, and
/// on medium and hard a bell for the customer rush, and a quiet door for parents.
final class HomeNode: StationNode {
    var onPick: (Recipe) -> Void = { _ in }
    var onParents: () -> Void = {}
    var onRush: () -> Void = {}

    override var surface: Surface { .counter(top: -240) }

    private let shelfTops: [CGFloat] = [84, -168]
    private let radioCentre = CGPoint(x: 383, y: -288)
    private let parentsCentre = CGPoint(x: -450, y: -328)
    private let radio = Art.sprite("tool_radio", width: 150)
    private var meals: [(recipe: Recipe, picture: SKSpriteNode)] = []
    private var isPicked = false
    private let hatsCentre = CGPoint(x: 0, y: -300)
    private let hatPitch: CGFloat = 104
    private let hats = SKNode()
    /// Like the home button: the first tap wakes the hats, the next one picks a level.
    private var hatsAreAwake = false
    private let bell = Art.sprite("tool_bell", width: 112)
    private let bellCentre = CGPoint(x: -285, y: -300)

    override func begin() {
        for top in shelfTops { addShelf(top: top) }

        for (i, recipe) in Recipe.allCases.enumerated() {
            let picture = Art.sprite(recipe.cardArt, width: 260)
            picture.position = CGPoint(x: CGFloat(i % 3 - 1) * 290, y: shelfTops[i / 3] - 4 + picture.size.height / 2)
            picture.zPosition = 2
            picture.makeAccessible(recipe.word)
            addChild(picture)
            meals.append((recipe, picture))
        }

        radio.position = radioCentre
        radio.makeAccessible("Music")
        addChild(radio)
        addHats()
        bell.position = bellCentre
        bell.makeAccessible("Customer rush")
        addChild(bell)
        showSettings()
        NotificationCenter.default.addObserver(self, selector: #selector(showSettings),
                                               name: Settings.didChange, object: nil)

        let parents = Art.sprite("tool_parents", width: 60)
        parents.position = parentsCentre
        parents.alpha = 0.6
        parents.makeAccessible("Parents' corner")
        addChild(parents)
    }

    override var hintPoint: CGPoint? { isPicked ? nil : meals.first?.picture.position }

    override func tapped(at point: CGPoint) {
        guard !isPicked else { return }
        if let meal = meals.first(where: { Self.isPoint(point, in: CGSize(width: 270, height: 230), around: $0.picture.position) }) {
            pick(meal.recipe, meal.picture)
        } else if Self.isPoint(point, in: CGSize(width: 180, height: 160), around: radioCentre) {
            radio.nudge()
            Settings.shared.music.toggle()
        } else if Self.isPoint(point, in: CGSize(width: hatPitch * 3 + 20, height: 130), around: hatsCentre) {
            tapHats(at: point.x - hatsCentre.x)
        } else if !bell.isHidden, point.distance(to: bellCentre) < 75 {
            ringBell()
        } else if point.distance(to: parentsCentre) < 54 {
            onParents()
        }
    }

    private static func isPoint(_ point: CGPoint, in size: CGSize, around centre: CGPoint) -> Bool {
        abs(point.x - centre.x) <= size.width / 2 && abs(point.y - centre.y) <= size.height / 2
    }

    private func addShelf(top: CGFloat) {
        let size = CGSize(width: 880, height: 18)
        let shadow = SKShapeNode(rectOf: size, cornerRadius: 8)
        shadow.fillColor = Palette.ink.withAlphaComponent(0.08)
        shadow.strokeColor = .clear
        shadow.position.y = top - size.height / 2 - 8
        addChild(shadow)
        let shelf = SKShapeNode(rectOf: size, cornerRadius: 8)
        shelf.fillColor = Palette.counterEdge
        shelf.strokeColor = .clear
        shelf.position.y = top - size.height / 2
        shelf.zPosition = 1
        addChild(shelf)
    }

    private func pick(_ recipe: Recipe, _ picture: SKNode) {
        isPicked = true
        picture.nudge()
        context.sound.play(.pick)
        context.speaker.say(recipe.word)
        after(0.8) { [weak self] in self?.onPick(recipe) }
    }

    private func ringBell() {
        isPicked = true
        bell.nudge()
        context.sound.play(.ready)
        after(0.8) { [weak self] in self?.onRush() }
    }

    // MARK: Difficulty

    private func addHats() {
        for (i, level) in Difficulty.allCases.enumerated() {
            let hat = Art.sprite("tool_hat", width: 92)
            hat.position.x = CGFloat(i - 1) * hatPitch
            hat.makeAccessible(level.rawValue.capitalized)
            hats.addChild(hat)
        }
        hats.position = hatsCentre
        addChild(hats)
        wakeHats(false)
    }

    private func wakeHats(_ awake: Bool) {
        hatsAreAwake = awake
        hats.removeAllActions()
        hats.run(.group([.fadeAlpha(to: awake ? 1 : 0.85, duration: 0.25), SKAction.scale(to: awake ? 1 : 0.8, duration: 0.25).eased()]))
        if awake { hats.after(4) { [weak self] in self?.wakeHats(false) } }
    }

    private func tapHats(at x: CGFloat) {
        defer { wakeHats(true) }
        guard hatsAreAwake else { return }
        let index = min(max(Int((x / hatPitch).rounded()) + 1, 0), Difficulty.allCases.count - 1)
        let level = Difficulty.allCases[index]
        context.sound.play(.pick)
        context.speaker.say(level.rawValue)
        Settings.shared.difficulty = level
    }

    /// One hat is easy, two are medium, three are hard.
    private func showDifficulty() {
        let chosen = Difficulty.allCases.firstIndex(of: Settings.shared.difficulty) ?? 0
        for (i, hat) in hats.children.enumerated() {
            hat.run(.fadeAlpha(to: i <= chosen ? 1 : 0.25, duration: 0.3), withKey: "dim")
            hat.accessibilityValue = i == chosen ? "On" : "Off"
        }
        bell.isHidden = Settings.shared.difficulty.rushFriends == 0
        bell.isAccessibilityElement = !bell.isHidden
    }

    @objc private func showSettings() {
        showMusicSetting()
        showDifficulty()
    }

    private func showMusicSetting() {
        let isOn = Settings.shared.music
        radio.accessibilityValue = isOn ? "On" : "Off"
        radio.run(.fadeAlpha(to: isOn ? 1 : 0.4, duration: 0.35), withKey: "dim")
    }
}
