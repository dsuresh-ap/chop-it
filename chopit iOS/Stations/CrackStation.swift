import SpriteKit

/// Tap an egg: it wobbles to the bowl and cracks. Tap again: it opens.
/// Dragging an egg to the bowl does both. On medium and hard, bits of shell that fall in have to come out again.
final class CrackStation: StationNode {
    var eggs = 2

    private let bowlCentre = CGPoint(x: 90, y: -50)
    private var crackPoint: CGPoint { bowlCentre + CGPoint(x: 0, y: 165) }

    private var waiting: [Draggable] = []
    /// An egg over the bowl, cracked and ready to open.
    private var cracked: SKSpriteNode?
    private var opened = 0
    /// Shell in the batter.
    private var bits: [Draggable] = []
    private var isBusy = false

    override var surface: Surface { .tablecloth }
    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: -340, y: 60), 170) }

    override func begin() {
        let bowl = Art.sprite("tool_mixbowl", width: 480)
        bowl.position = bowlCentre
        addShadow(under: bowlCentre, size: CGSize(width: 470, height: 470), cornerRadius: 235)
        addChild(bowl)
        let flour = SKShapeNode(circleOfRadius: 180)
        flour.fillColor = Palette.cream
        flour.strokeColor = .clear
        flour.position = bowlCentre
        addChild(flour)

        for i in 0..<eggs { addEgg(i) }
    }

    override var hintPoint: CGPoint? { isBusy ? nil : cracked?.position ?? bits.first?.home ?? waiting.first?.home }

    /// Once an egg is over the bowl, a tap anywhere opens it.
    override func tapped(at point: CGPoint) { open() }

    private func addEgg(_ index: Int) {
        let node = Art.sprite("tool_egg", width: 125)
        node.zPosition = 20
        let home = CGPoint(x: -425 + CGFloat(index % 2) * 165, y: -90 - CGFloat(index / 2) * 165)
        let egg = add(Draggable(node, home: home, radius: 95), label: "Egg")
        egg.onTap = { [weak self, weak egg] in
            guard let self, let egg else { return }
            if isBusy || cracked != nil {
                egg.node.glide(to: egg.home)
                open()
            } else {
                bring(egg, thenOpen: false)
            }
        }
        egg.onDrop = { [weak self, weak egg] point in
            guard let self, let egg, !isBusy, point.distance(to: bowlCentre) < 300 else { return false }
            guard cracked == nil else { open(); return false }
            bring(egg, thenOpen: true)
            return true
        }
        waiting.append(egg)
    }

    private func bring(_ egg: Draggable, thenOpen: Bool) {
        guard let node = egg.node as? SKSpriteNode else { return }
        isBusy = true
        remove(egg)
        waiting.removeAll { $0 === egg }
        node.zPosition = 30
        context.sound.play(.pick)
        if !Motion.isReduced {
            node.run(.sequence([(0.14, 0.2), (-0.14, 0.3), (0, 0.2)].map { angle, seconds in
                SKAction.rotate(toAngle: angle, duration: seconds).eased()
            }))
        }
        node.glide(to: crackPoint, duration: 0.7) { [weak self, weak node] in
            guard let self, let node else { return }
            node.texture = Art.texture("tool_egg_cracked", width: 125)
            context.sound.play(.crack)
            cracked = node
            after(0.45) { [weak self] in
                self?.isBusy = false
                if thenOpen { self?.open() }
            }
        }
    }

    private func open() {
        guard !isBusy, let egg = cracked else { return }
        isBusy = true
        cracked = nil
        egg.fadeOutAndRemove(0.3)
        context.sound.play(.crack)

        let side: CGFloat = opened % 2 == 0 ? -1 : 1
        let row = CGFloat(opened / 2)
        let yolk = Art.sprite("tool_yolk", width: 135)
        yolk.position = crackPoint
        yolk.zPosition = 10
        addChild(yolk)
        yolk.fadeInSoftly(0.3)

        let shells = Art.sprite("tool_eggshell", width: 185)
        shells.position = crackPoint
        shells.zPosition = 31
        addChild(shells)
        shells.fadeInSoftly(0.3)

        let shellSpot = CGPoint(x: 428, y: -110 + CGFloat(eggs - 2) * 52 - CGFloat(opened) * 105)
        let bitSpot = level.dropsShell(egg: opened) ? bowlCentre + CGPoint(x: -side * 95, y: 60 - row * 110) : nil
        opened += 1
        after(0.4) { [weak self] in
            guard let self else { return }
            yolk.glide(to: bowlCentre + CGPoint(x: side * 65, y: side * -30 - row * 70), duration: 0.6) { [weak self] in
                self?.context.sound.play(.plop)
            }
            shells.glide(to: shellSpot, scale: 0.72, duration: 0.7) { [weak self] in
                guard let self else { return }
                isBusy = false
                finishIfClean()
            }
            if let bitSpot { dropBit(at: bitSpot) }
        }
    }

    private func finishIfClean() {
        if waiting.isEmpty, bits.isEmpty, cracked == nil, !isBusy { finish() }
    }

    private func dropBit(at spot: CGPoint) {
        let node = Art.sprite("tool_eggshell", width: 72)
        node.zPosition = 12
        node.zRotation = spot.x * 0.02
        let bit = add(Draggable(node, home: spot, radius: 80), label: "Shell")
        node.fadeInSoftly(0.4)
        bit.onTap = { [weak self, weak bit] in
            if let bit { self?.takeOut(bit) }
        }
        bit.onDrop = { [weak self, weak bit] point in
            guard let self, let bit, point.distance(to: bowlCentre) > 200 else { return false }
            takeOut(bit)
            return true
        }
        bits.append(bit)
    }

    private func takeOut(_ bit: Draggable) {
        remove(bit)
        bits.removeAll { $0 === bit }
        context.sound.play(.pick)
        bit.node.zPosition = 32
        bit.node.glide(to: CGPoint(x: 428, y: 90), duration: 0.5) { [weak self, weak bit] in
            bit?.node.fadeOutAndRemove(0.3)
            self?.finishIfClean()
        }
    }
}
