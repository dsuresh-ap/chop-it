import SpriteKit

/// A friend who is alive: breathes, blinks, and tilts the head now and then. The origin is the bottom middle.
/// With Reduce Motion on, only the blinking is left.
final class GuestNode: SKNode {
    private let body: SKSpriteNode
    /// Everything that moves with the head. The origin is the neck.
    private let head = SKNode()
    private let face: SKSpriteNode
    private let shutEyes: SKSpriteNode
    private let openMouth: SKSpriteNode
    private var isMouthOpen = false
    /// Where the cooking is, so that the head leans that way more often. Nil when it is straight ahead.
    var looksLeft: Bool?

    let size: CGSize

    init(_ name: String, width: CGFloat) {
        body = Art.sprite("guest_\(name)_body", width: width)
        face = Art.sprite("guest_\(name)_happy", width: width)
        shutEyes = Art.sprite("guest_\(name)_blink", width: width)
        openMouth = Art.sprite("guest_\(name)_open", width: width)
        size = body.size
        super.init()

        body.anchorPoint.y = 0
        addChild(body)
        let neck = size.height * 0.29
        head.position.y = neck
        head.zPosition = 0.1
        addChild(head)
        for (i, picture) in [face, shutEyes, openMouth].enumerated() {
            picture.anchorPoint.y = 0
            picture.position.y = -neck
            picture.zPosition = CGFloat(i) * 0.1
            picture.alpha = i == 0 ? 1 : 0
            head.addChild(picture)
        }
        breathe()
        run(.repeatForever(.sequence([.wait(forDuration: 3.2, withRange: 2.8), .run { [weak self] in self?.fidget() }])), withKey: "idle")
    }

    required init?(coder: NSCoder) { fatalError("Created in code") }

    // MARK: On its own

    private func breathe() {
        guard !Motion.isReduced else { return }
        let time = TimeInterval.random(in: 1.6...2)     // friends side by side do not breathe in step
        let deep: CGFloat = 0.025
        body.run(.repeatForever(.sequence([SKAction.scaleY(to: 1 + deep, duration: time).eased(),
                                           SKAction.scaleY(to: 1, duration: time).eased()])))
        let neck = head.position.y
        head.run(.repeatForever(.sequence([SKAction.moveTo(y: neck * (1 + deep), duration: time).eased(),
                                           SKAction.moveTo(y: neck, duration: time).eased()])))
    }

    private func fidget() {
        let blink = SKAction.sequence([.fadeAlpha(to: 1, duration: 0.07), .wait(forDuration: 0.1), .fadeAlpha(to: 0, duration: 0.09)])
        shutEyes.run(Int.random(in: 0..<4) == 0 ? .sequence([blink, .wait(forDuration: 0.12), blink]) : blink, withKey: "blink")

        guard !Motion.isReduced, !isMouthOpen, Int.random(in: 0..<2) == 0 else { return }
        let goesLeft = Int.random(in: 0..<4) > 0 ? looksLeft ?? .random() : .random()
        let angle = CGFloat.random(in: 0.045...0.08) * (goesLeft ? 1 : -1)
        head.run(.sequence([SKAction.rotate(toAngle: angle, duration: 0.6).eased(), .wait(forDuration: 1, withRange: 0.6),
                            SKAction.rotate(toAngle: 0, duration: 0.6).eased()]), withKey: "tilt")
    }

    /// Something to stand on, for a friend who is not behind a counter or a table.
    func addShelf() {
        let shelf = SKShapeNode(rectOf: CGSize(width: size.width + 22, height: 18), cornerRadius: 9)
        shelf.fillColor = Palette.counterEdge
        shelf.strokeColor = .clear
        shelf.position.y = -6
        shelf.zPosition = 1
        addChild(shelf)
    }

    /// Delighted: well done, or hello.
    func cheer() {
        openMouth(for: 0.7)
        nudge()
    }

    // MARK: Eating

    /// The head is held straight while the mouth is open, so that food finds it.
    func setMouth(open: Bool) {
        openMouth.run(.fadeAlpha(to: open ? 1 : 0, duration: 0.2), withKey: "mouth")
        guard open != isMouthOpen else { return }
        isMouthOpen = open
        if open { head.run(SKAction.rotate(toAngle: 0, duration: 0.2).eased(), withKey: "tilt") }
    }

    func openMouth(for seconds: TimeInterval) {
        setMouth(open: true)
        after(seconds) { [weak self] in self?.setMouth(open: false) }
    }

    /// Too much salt.
    func turnRed() {
        for picture in [face, shutEyes, openMouth] {
            picture.run(.sequence([.colorize(with: Palette.tomato, colorBlendFactor: 0.7, duration: 0.3), .wait(forDuration: 0.8),
                                   .colorize(withColorBlendFactor: 0, duration: 0.4)]))
        }
    }

    #if DEBUG
    /// For the tests.
    var pose: (eyesShut: CGFloat, mouthOpen: CGFloat, tilt: CGFloat, breath: CGFloat) {
        (shutEyes.alpha, openMouth.alpha, head.zRotation, body.yScale)
    }
    #endif
}
