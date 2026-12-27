import SpriteKit

/// Each pancake cooks for a moment, then a tap or a push turns it over and it slides to the plate.
final class FlipStation: StationNode {
    var count = 3

    private let hob = CGPoint(x: 110, y: 0)
    private let plateCentre = CGPoint(x: -335, y: 0)

    private var pancake: Draggable?
    private var stacked = 0
    private var isReady = false
    /// A tap that came a little early is remembered.
    private var wantsFlip = false

    override var surface: Surface { .tablecloth }

    override func begin() {
        addShadow(under: hob, size: CGSize(width: 450, height: 450), cornerRadius: 225)
        let pan = Art.sprite("tool_pan", width: 620)
        pan.position = hob + CGPoint(x: 80, y: 0)       // the round part of the pan is left of the picture's middle
        addChild(pan)

        addShadow(under: plateCentre, size: CGSize(width: 314, height: 314), cornerRadius: 157)
        let plate = Art.sprite("dish_plate", width: 320)
        plate.position = plateCentre
        addChild(plate)
        pour()
    }

    override var hintPoint: CGPoint? { isReady ? hob : nil }

    override func tapped(at point: CGPoint) { push(at: point) }
    override func rubbed(from: CGPoint, to: CGPoint) { push(at: to) }

    private func push(at point: CGPoint) {
        guard point.distance(to: hob) < 230 else { return }
        if isReady { flip() } else { wantsFlip = true }
    }

    private func pour() {
        let node = SKNode()
        node.addChild(Art.sprite("dish_pancake_raw", width: 300))
        node.position = hob
        node.zPosition = 10
        addChild(node)
        node.fadeInSoftly(0.6)
        if !Motion.isReduced {
            node.setScale(0.5)
            node.run(SKAction.scale(to: 1, duration: 0.7).eased())
        }
        let item = Draggable(node, home: hob, radius: 170)
        item.onTap = { [weak self] in self?.flip() }
        item.onDrop = { [weak self] _ in self?.flip(); return true }
        pancake = item
        wantsFlip = false
        context.sound.play(.sizzle)
        after(1.6) { [weak self] in
            guard let self else { return }
            isReady = true
            add(item, label: "Pancake")
            if wantsFlip { flip() } else { node.nudge() }
        }
    }

    private func flip() {
        guard isReady, let pancake else { return }
        isReady = false
        remove(pancake)
        let node = pancake.node
        node.removeAllActions()
        node.alpha = 1
        let cooked = Art.sprite("dish_pancake_cooked", width: 300)
        cooked.zPosition = 1

        if Motion.isReduced {
            node.setScale(1)
            node.addChild(cooked)
            cooked.fadeInSoftly(0.8)
            node.run(.move(to: hob, duration: 0))
        } else {
            let up = SKAction.group([.move(to: hob + CGPoint(x: 0, y: 110), duration: 0.45), .scaleX(to: 1, y: 0.08, duration: 0.45)])
            up.timingMode = .easeOut
            let turn = SKAction.run { [weak node] in
                node?.removeAllChildren()
                node?.addChild(cooked)
            }
            let down = SKAction.group([.move(to: hob, duration: 0.45), .scaleX(to: 1, y: 1, duration: 0.45)])
            down.timingMode = .easeIn
            node.run(.sequence([up, turn, down]))
        }
        after(0.9) { [weak self] in self?.context.sound.play(.sizzle) }
        after(1.7) { [weak self] in self?.serve(node) }
    }

    private func serve(_ node: SKNode) {
        node.zPosition = 10 + CGFloat(stacked)
        node.glide(to: plateCentre + CGPoint(x: 0, y: CGFloat(stacked) * 16), scale: 0.74, duration: 0.6)
        stacked += 1
        after(0.6) { [weak self] in
            guard let self else { return }
            context.sound.play(.place)
            if stacked >= count { finish() } else { pour() }
        }
    }
}
