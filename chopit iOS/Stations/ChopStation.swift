import SpriteKit

/// The signature mini game, and the example to copy for new stations.
/// Pull the knife down through the food, or tap the food. On easy it always cuts in the right place.
/// On medium and hard the knife swings, and only cuts near the dashed line.
final class ChopStation: StationNode {
    private var cuts: [CGFloat] { level.cuts }
    private let foodWidth: CGFloat = 380
    private let foodCentre = CGPoint(x: -60, y: -60)
    private let bowlCentre = CGPoint(x: 392, y: -80)

    private var queue: [Food] = []
    private(set) var cutsMade = 0
    private var strips: [SKSpriteNode] = []
    private var isBusy = true
    private var knife: Draggable!
    /// The knife only cuts again after it has been lifted back above the food.
    private var knifeIsRaised = true
    private var piecesInBowl = 0
    /// Shows where the next cut goes. Only when aiming matters.
    private var guide: SKShapeNode?
    /// A finger is carrying the knife, so it must not swing.
    private var isHeld = false

    override var surface: Surface { .tablecloth }
    override var watcherSpot: (point: CGPoint, width: CGFloat)? { (CGPoint(x: 400, y: 90), 170) }

    override func begin() {
        addShadow(under: foodCentre + CGPoint(x: 0, y: -20), size: CGSize(width: 620, height: 388), cornerRadius: 40)
        let board = Art.sprite("tool_board", width: 620)
        board.position = foodCentre + CGPoint(x: 0, y: -20)
        board.zPosition = 0
        addChild(board)

        addShadow(under: bowlCentre, size: CGSize(width: 226, height: 226), cornerRadius: 113)
        let bowl = Art.sprite("dish_bowl", width: 230)
        bowl.position = bowlCentre
        addChild(bowl)

        let knifeNode = Art.sprite("tool_knife", width: 110)
        knifeNode.zPosition = 50
        knife = add(Draggable(knifeNode, home: knifeHome, radius: 120), label: "Knife")
        knife.onTap = { [weak self] in self?.tapToCut() }
        knife.onMove = { [weak self] _, now in self?.knifeMoved(to: now) }
        knife.onDrop = { [weak self] _ in
            self?.knifeIsRaised = true
            self?.isHeld = false
            self?.swing()
            return false
        }
        if level.cutTolerance != nil { addGuide() }

        queue = meal.chosen
        nextFood()
    }

    /// Waits right above the next cut.
    private var knifeHome: CGPoint {
        CGPoint(x: cutX(min(cutsMade, cuts.count - 1)), y: foodCentre.y + 215)
    }

    /// The part that is still whole slides right by one gap at each cut.
    private let gap: CGFloat = 22
    private func cutX(_ index: Int) -> CGFloat {
        foodCentre.x + (cuts[index] - 0.5) * foodWidth + CGFloat(index) * gap
    }

    override var hintPoint: CGPoint? { isBusy ? nil : foodCentre }

    override func tapped(at point: CGPoint) {
        if point.distance(to: foodCentre) < 260 { tapToCut() }
    }

    // MARK: Aiming

    private func isOnLine(_ x: CGFloat) -> Bool {
        guard let tolerance = level.cutTolerance, cutsMade < cuts.count else { return true }
        return abs(x - cutX(cutsMade)) <= tolerance
    }

    private func tapToCut() {
        guard !isBusy else { return }
        isHeld = false
        if isOnLine(knife.node.position.x) { cut() } else { miss() }
    }

    private func miss() {
        if let node = current?.node { refuse(node) }
        // A touch on the knife stopped it. Otherwise it keeps going, or quick taps would hold it at one end.
        if knife.node.action(forKey: "glide") == nil { swing() }
    }

    /// The knife goes from side to side above the food, waiting for a tap.
    private func swing() {
        guard level.cutTolerance != nil, !Motion.isReduced, !isBusy, !isHeld, !isFinished else { return }
        let y = knifeHome.y, left = foodCentre.x - foodWidth / 2, right = foodCentre.x + foodWidth / 2 + CGFloat(cuts.count - 1) * gap
        let across = level.knifeSwing
        let first = across * abs(knife.node.position.x - left) / (right - left)
        // Uses the "glide" key, so picking the knife up stops it like any other movement.
        knife.node.run(.sequence([.move(to: CGPoint(x: left, y: y), duration: max(first, 0.2)),
                                  .repeatForever(.sequence([.move(to: CGPoint(x: right, y: y), duration: across),
                                                            .move(to: CGPoint(x: left, y: y), duration: across)]))]), withKey: "glide")
    }

    private func addGuide() {
        let line = CGMutablePath()
        line.move(to: CGPoint(x: 0, y: -135))
        line.addLine(to: CGPoint(x: 0, y: 135))
        let guide = SKShapeNode(path: line.copy(dashingWithPhase: 0, lengths: [16, 14]))
        guide.strokeColor = Palette.ink
        guide.lineWidth = 6
        guide.lineCap = .round
        guide.zPosition = 30
        guide.alpha = 0
        addChild(guide)
        self.guide = guide
    }

    /// Ready for the next cut.
    private func waitForCut() {
        isBusy = false
        guide?.position = CGPoint(x: cutX(cutsMade), y: foodCentre.y)
        guide?.run(.fadeAlpha(to: 0.75, duration: 0.2), withKey: "fade")
        swing()
    }

    private func knifeMoved(to point: CGPoint) {
        isHeld = true
        let height = point.y - foodCentre.y
        if height > 150 { knifeIsRaised = true }
        if height < 60, abs(point.x - foodCentre.x) < foodWidth * 0.7, knifeIsRaised {
            knifeIsRaised = false
            if isOnLine(point.x) { cut(byHand: true) } else if !isBusy { miss() }
        }
    }

    private func nextFood() {
        guard !queue.isEmpty else { return finish() }
        let food = queue.removeFirst()
        cutsMade = 0
        let whole = SKNode()
        whole.position = foodCentre + CGPoint(x: 0, y: 30)
        whole.zPosition = 10
        whole.name = "food"
        addChild(whole)

        let texture = meal.peeled.contains(food) ? Art.peeled(food, width: foodWidth) : Art.texture(food.wholeArt, width: foodWidth)
        let height = foodWidth * texture.size().height / texture.size().width
        strips = Slicing.strips(cuts: cuts).map { rect in
            let strip = SKSpriteNode(texture: Slicing.texture(rect, of: texture),
                                     size: CGSize(width: rect.width * foodWidth, height: height))
            strip.position.x = (rect.midX - 0.5) * foodWidth
            whole.addChild(strip)
            return strip
        }
        current = (food, whole)
        whole.fadeInSoftly()
        whole.glide(to: foodCentre)
        knife.node.glide(to: knifeHome)
        knife.home = knifeHome
        after(0.45) { [weak self] in self?.waitForCut() }
    }

    private var current: (food: Food, node: SKNode)?

    private func cut(byHand: Bool = false) {
        guard !isBusy, cutsMade < cuts.count, let current else { return }
        isBusy = true
        let index = cutsMade
        cutsMade += 1
        guide?.run(.fadeAlpha(to: 0, duration: 0.15), withKey: "fade")

        let separate = { [weak self] in
            guard let self else { return }
            context.sound.play(.chop)
            UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
            // Everything right of the cut slides over, so the gap is easy to see.
            for strip in strips[(index + 1)...] { strip.run(SKAction.moveBy(x: gap, y: 0, duration: 0.3).eased()) }
            for strip in strips[...index] { strip.run(SKAction.moveBy(x: -8, y: 0, duration: 0.3).eased()) }
            after(0.35) { [weak self] in
                guard let self else { return }
                if cutsMade == cuts.count { collect(current.food, from: current.node) } else { waitForCut() }
            }
        }

        if byHand {
            knife.home = knifeHome
            separate()
        } else {
            knife.isEnabled = false
            knife.node.glide(to: CGPoint(x: cutX(index), y: foodCentre.y + 40), duration: 0.22) { [weak self] in
                guard let self else { return }
                separate()
                knife.isEnabled = true
                knife.home = knifeHome
                knife.node.glide(to: knifeHome, duration: 0.35)
            }
        }
    }

    /// Strips fade into diced pieces, which hop into the bowl.
    private func collect(_ food: Food, from node: SKNode) {
        node.fadeOutAndRemove(0.35)
        for i in 0..<3 {
            let piece = Art.sprite(food.pieceArt, width: 105)
            piece.position = foodCentre + CGPoint(x: CGFloat(i - 1) * 120, y: 0)
            piece.zPosition = 20 + CGFloat(piecesInBowl)
            addChild(piece)
            piece.fadeInSoftly(0.3)
            let angle = CGFloat(piecesInBowl) * 2.4
            let spot = bowlCentre + CGPoint(x: cos(angle) * 48, y: sin(angle) * 40 + 8)
            piecesInBowl += 1
            piece.after(0.45 + Double(i) * 0.15) { [weak self, weak piece] in
                piece?.glide(to: spot, scale: 0.72, duration: 0.5) { self?.context.sound.play(.plop) }
            }
        }
        after(1.4) { [weak self] in self?.nextFood() }
    }
}
