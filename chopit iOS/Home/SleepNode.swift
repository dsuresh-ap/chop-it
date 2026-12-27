import SpriteKit

/// The kitchen asleep. Only the moon does anything: it is the way in for a grown-up.
final class SleepNode: StationNode {
    var onParents: () -> Void = {}

    private let tableTop: CGFloat = -72
    override var surface: Surface { .table(top: tableTop) }

    private let moonCentre = CGPoint(x: 300, y: 190)

    override func begin() {
        let bear = Art.sprite("guest_bear_asleep", width: 380)
        bear.position = CGPoint(x: -110, y: tableTop + bear.size.height / 2)
        addChild(bear)

        let window = SKShapeNode(circleOfRadius: 125)
        window.fillColor = Palette.berry
        window.strokeColor = Palette.cream
        window.lineWidth = 16
        window.position = moonCentre
        addChild(window)

        let dusk = SKSpriteNode(color: .blend([Palette.counterEdge, Palette.berry, Palette.wallShade]), size: CGSize(width: 6000, height: 6000))
        dusk.blendMode = .multiply
        dusk.zPosition = 10
        addChild(dusk)

        let moon = Art.sprite("tool_moon", width: 150)
        moon.position = moonCentre
        moon.zPosition = 20
        moon.makeAccessible("Parents' corner")
        addChild(moon)

        after(1) { [weak self] in self?.context.speaker.say("The kitchen is sleeping. See you later.") }
    }

    override var hintPoint: CGPoint? { nil }

    override func tapped(at point: CGPoint) {
        if point.distance(to: moonCentre) < 110 { onParents() }
    }
}
