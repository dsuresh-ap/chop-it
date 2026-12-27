import SpriteKit

/// Pour batter from the jug into the pan. It cooks for a moment, then the spatula turns the pancake
/// over and carries it to the plate. On medium and hard a pancake that waits too long burns and has to be
/// made again; on hard the second side needs watching as well.
final class FlipStation: StationNode {
    var count = 3

    /// `pour`, `ready` and `burnt` wait for the child, the others play by themselves.
    private enum Stage { case pour, pouring, cooking, ready, burnt, flipping }

    private let hob = CGPoint(x: 110, y: -30)
    private let plateCentre = CGPoint(x: -335, y: -140)

    private let jugHome = CGPoint(x: -330, y: 185)
    private let jugWidth: CGFloat = 290
    private let jugTilt: CGFloat = -0.35
    /// Where the batter leaves the spout.
    private var spoutTip: CGPoint { hob + CGPoint(x: -5, y: 75) }
    /// Middle of the jug while it pours.
    private var pourSpot: CGPoint {
        spoutTip - CGPoint(x: cos(jugTilt), y: sin(jugTilt)) * (jugWidth * 140 / 320)
    }

    private let spatulaHome = CGPoint(x: 432, y: 196)
    private let spatulaWidth: CGFloat = 112
    /// From the middle of the spatula to the middle of its blade.
    private var bladeReach: CGFloat { spatulaWidth }
    /// While it works, the handle points up and to the right.
    private let workingTilt: CGFloat = -0.7
    private var alongHandle: CGPoint { CGPoint(x: -sin(workingTilt), y: cos(workingTilt)) }

    private let batterColor = UIColor.blend([Palette.dough, Palette.dough, Palette.cream])

    private var stage = Stage.pouring
    private var jug: Draggable!
    private var batter: SKShapeNode!
    private var spatula: Draggable!
    private var pancake = SKNode()
    private var stacked = 0
    /// A tap that came a little early is remembered.
    private var wantsFlip = false
    /// The pancake in the pan lies on its second side.
    private var isTurned = false

    override var surface: Surface { .tablecloth }
    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: 410, y: -345), 170) }

    override func begin() {
        addShadow(under: hob, size: CGSize(width: 450, height: 450), cornerRadius: 225)
        let pan = Art.sprite("tool_pan", width: 620)
        pan.position = hob + CGPoint(x: 80, y: 0)       // the round part of the pan is left of the picture's middle
        addChild(pan)

        addShadow(under: plateCentre, size: CGSize(width: 314, height: 314), cornerRadius: 157)
        let plate = Art.sprite("dish_plate", width: 320)
        plate.position = plateCentre
        addChild(plate)

        makeJug()
        makeSpatula()
        waitForBatter()
    }

    override var hintPoint: CGPoint? {
        switch stage {
        case .pour: jugHome
        case .ready, .burnt: spatulaHome
        case .pouring, .cooking, .flipping: nil
        }
    }

    override func tapped(at point: CGPoint) {
        guard isOverPan(point) else { return }
        if stage == .pour { pour() } else { useSpatula() }
    }

    /// Pushing the pancake turns it too. Only when it is ready: the finger may still be there from pouring.
    override func rubbed(from: CGPoint, to: CGPoint) {
        if stage == .ready || stage == .burnt, isOverPan(to) { useSpatula() }
    }

    private func isOverPan(_ point: CGPoint) -> Bool { point.distance(to: hob) < 230 }

    // MARK: Tools

    private func makeJug() {
        let node = SKNode()
        node.zPosition = 40
        node.addChild(Art.sprite("tool_jug", width: jugWidth))
        batter = SKShapeNode(circleOfRadius: jugWidth * 78 / 320)
        batter.fillColor = batterColor
        batter.strokeColor = .clear
        batter.position = CGPoint(x: jugWidth * 5 / 320, y: 0)
        batter.zPosition = 1
        node.addChild(batter)

        jug = Draggable(node, home: jugHome, radius: 145)
        jug.onTap = { [weak self] in self?.pour() }
        jug.onMove = { [weak self] _, new in
            guard let self, new.distance(to: pourSpot) < 170 else { return }
            pour()
        }
        jug.onDrop = { [weak self] point in
            guard let self, isOverPan(point) else { return false }
            pour()
            return true
        }
        addChild(node)
    }

    private func makeSpatula() {
        let node = Art.sprite("tool_spatula", width: spatulaWidth)
        node.zPosition = 45
        spatula = Draggable(node, home: spatulaHome, radius: 175)
        spatula.onTap = { [weak self] in self?.useSpatula() }
        spatula.onMove = { [weak self] _, new in
            guard let self, isOverPan(new) || isOverPan(new - CGPoint(x: 0, y: bladeReach)), stage != .pour else { return }
            useSpatula()
        }
        add(spatula, label: "Spatula")
    }

    // MARK: Pouring

    private func waitForBatter() {
        stage = .pour
        wantsFlip = false
        isTurned = false
        add(jug, label: "Batter")
    }

    private func pour() {
        guard stage == .pour else { return }
        stage = .pouring
        remove(jug)
        context.sound.play(.pick)
        turn(jug.node, to: jugTilt)
        jug.node.glide(to: pourSpot, duration: 0.6)
        after(0.65) { [weak self] in self?.letBatterFlow() }
    }

    private func letBatterFlow() {
        let seconds: TimeInterval = 1.4
        context.sound.play(.plop)

        let stream = SKShapeNode(rectOf: CGSize(width: 26, height: spoutTip.y - hob.y + 26), cornerRadius: 13)
        stream.fillColor = batterColor
        stream.strokeColor = .clear
        stream.position = CGPoint(x: spoutTip.x, y: (spoutTip.y + hob.y) / 2)
        stream.zPosition = 39
        addChild(stream)
        stream.fadeInSoftly(0.2)

        pancake = SKNode()
        pancake.addChild(Art.sprite("dish_pancake_raw", width: 300))
        pancake.position = hob
        pancake.zPosition = 10 + CGFloat(stacked) * 2
        addChild(pancake)
        pancake.fadeInSoftly(Motion.isReduced ? seconds : 0.3)
        if !Motion.isReduced {
            pancake.setScale(0.2)
            pancake.run(SKAction.scale(to: 1, duration: seconds).eased())
        }
        let left = 1 - 0.6 * CGFloat(stacked + 1) / CGFloat(count)
        batter.run(SKAction.scale(to: left, duration: Motion.isReduced ? 0 : seconds).eased())

        after(0.5) { [weak self] in self?.context.sound.play(.sizzle) }
        after(seconds) { [weak self] in
            guard let self else { return }
            stream.fadeOutAndRemove(0.25)
            turn(jug.node, to: 0)
            jug.node.glide(to: jugHome, duration: 0.6)
            cook()
        }
    }

    private func cook() {
        stage = .cooking
        after(1.6) { [weak self] in
            guard let self else { return }
            stage = .ready
            if wantsFlip { return flip() }
            spatula.node.nudge()
            guard let patience = level.pancakePatience else { return }
            context.sound.play(.sizzle)
            startBrowning(pancake, radius: 143, patience: patience) { [weak self] in
                guard let self else { return }
                stage = .burnt
                puffSmoke(at: hob)
            }
        }
    }

    // MARK: Flipping

    private func useSpatula() {
        switch stage {
        case .ready: if isTurned { lift() } else { flip() }
        case .burnt: throwAway()
        case .cooking:
            // Where timing matters, a tap that comes early does not count.
            if level.pancakePatience == nil { wantsFlip = true } else { refuse(spatula.node) }
        case .pour: jug.node.nudge()        // batter first
        case .pouring, .flipping: break
        }
    }

    private func flip() {
        guard stage == .ready else { return }
        slideIn()
        after(0.55) { [weak self] in self?.turnOver() }
        after(1.5) { [weak self] in self?.context.sound.play(.sizzle) }
        if level.cooksBothSides {
            after(1.6) { [weak self] in
                self?.putSpatulaBack()
                self?.isTurned = true
                self?.cook()
            }
            return
        }
        after(2.4) { [weak self] in
            guard let self else { return }
            slideSpatulaUnder(pancake)
        }
        after(2.95) { [weak self] in self?.serve() }
    }

    private func slideIn() {
        stage = .flipping
        stopBrowning()
        remove(spatula)
        context.sound.play(.pick)
        slideSpatulaUnder(pancake)
    }

    /// The second side is done too.
    private func lift() {
        slideIn()
        after(0.55) { [weak self] in self?.serve() }
    }

    /// Burnt: it leaves the pan, and there is batter for another.
    private func throwAway() {
        slideIn()
        after(0.55) { [weak self] in
            guard let self else { return }
            pancake.fadeOutAndRemove(0.5)
            putSpatulaBack()
            waitForBatter()
        }
    }

    private func putSpatulaBack() {
        spatula.node.zPosition = 45
        turn(spatula.node, to: 0)
        spatula.node.glide(to: spatulaHome, duration: 0.6)
        add(spatula, label: "Spatula")
    }

    private func turnOver() {
        let node = pancake
        let cooked = Art.sprite("dish_pancake_cooked", width: 300)
        cooked.zPosition = 1

        if Motion.isReduced {
            node.children.dropFirst().forEach { $0.fadeOutAndRemove() }       // what browned while it waited
            node.addChild(cooked)
            cooked.fadeInSoftly(0.8)
            return
        }
        let up = SKAction.group([.move(to: hob + CGPoint(x: 0, y: 110), duration: 0.45), .scaleX(to: 1, y: 0.08, duration: 0.45)])
        up.timingMode = .easeOut
        let swap = SKAction.run { [weak node] in
            node?.removeAllChildren()
            node?.addChild(cooked)
        }
        let down = SKAction.group([.move(to: hob, duration: 0.45), .scaleX(to: 1, y: 1, duration: 0.45)])
        down.timingMode = .easeIn
        node.run(.sequence([up, swap, down]))

        // The spatula lifts with the pancake, then draws back to let it land.
        let blade = bladeRest
        let lift = SKAction.move(to: spatulaCentre(blade: blade + CGPoint(x: 0, y: 70)), duration: 0.4)
        lift.timingMode = .easeOut
        let back = SKAction.move(to: spatulaCentre(blade: blade + alongHandle * 150), duration: 0.5).eased()
        spatula.node.run(.sequence([lift, back]), withKey: "glide")
    }

    /// The spatula carries the pancake to the plate and goes back to its place.
    private func serve() {
        let spot = plateCentre + CGPoint(x: 0, y: CGFloat(stacked) * 16)
        let trip = spot - hob
        pancake.glide(to: spot, scale: 0.74, duration: 0.8)
        spatula.node.glide(to: spatula.node.position + trip, duration: 0.8)
        stacked += 1
        after(0.85) { [weak self] in
            guard let self else { return }
            context.sound.play(.place)
            turn(spatula.node, to: 0)
            spatula.node.glide(to: spatulaHome, duration: 0.7)
            if stacked >= count {
                finish(after: 1.1)
            } else {
                add(spatula, label: "Spatula")
                waitForBatter()
            }
            after(0.7) { [weak self] in self?.spatula.node.zPosition = 45 }
        }
    }

    // MARK: Moving the spatula

    /// Middle of the blade when it is under a pancake in the pan.
    private var bladeRest: CGPoint { hob + alongHandle * 70 }

    private func spatulaCentre(blade: CGPoint) -> CGPoint { blade + alongHandle * bladeReach }

    private func slideSpatulaUnder(_ pancake: SKNode) {
        let node = spatula.node
        node.zPosition = pancake.zPosition - 0.5        // above the pancakes on the plate, below this one
        turn(node, to: workingTilt)
        node.glide(to: spatulaCentre(blade: bladeRest), duration: 0.5)
    }

    private func turn(_ node: SKNode, to angle: CGFloat) {
        let turn = Motion.isReduced
            ? SKAction.sequence([.wait(forDuration: 0.2), .rotate(toAngle: angle, duration: 0)])     // while `glide` has it faded out
            : SKAction.rotate(toAngle: angle, duration: 0.5).eased()
        node.run(turn, withKey: "turn")
    }
}
