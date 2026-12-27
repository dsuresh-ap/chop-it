import SpriteKit

/// The home screen: six meals on two kitchen shelves, a radio, and a quiet door for parents.
final class HomeNode: StationNode {
    var onPick: (Recipe) -> Void = { _ in }
    var onParents: () -> Void = {}

    override var surface: Surface { .counter(top: -240) }

    private let shelfTops: [CGFloat] = [84, -168]
    private let radioCentre = CGPoint(x: 383, y: -288)
    private let parentsCentre = CGPoint(x: -450, y: -328)
    private let radio = Art.sprite("tool_radio", width: 150)
    private var meals: [(recipe: Recipe, picture: SKSpriteNode)] = []
    private var isPicked = false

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
        showMusicSetting()
        NotificationCenter.default.addObserver(self, selector: #selector(showMusicSetting),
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

    @objc private func showMusicSetting() {
        let isOn = Settings.shared.music
        radio.accessibilityValue = isOn ? "On" : "Off"
        radio.run(.fadeAlpha(to: isOn ? 1 : 0.4, duration: 0.35), withKey: "dim")
    }
}
