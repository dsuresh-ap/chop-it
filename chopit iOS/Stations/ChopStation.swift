import SpriteKit

/// The signature mini game, and the example to copy for new stations.
/// Pull the knife down through the food, or tap the food. Three cuts, any order of strokes.
final class ChopStation: StationNode {
    private let cuts: [CGFloat] = [0.28, 0.5, 0.72]
    private let foodWidth: CGFloat = 380
    private let foodCentre = CGPoint(x: -60, y: -60)
    private let bowlCentre = CGPoint(x: 392, y: -80)

    private var queue: [Food] = []
    private var cutsMade = 0
    private var strips: [SKSpriteNode] = []
    private var isBusy = true
    private var knife: Draggable!
    /// The knife only cuts again after it has been lifted back above the food.
    private var knifeIsRaised = true
    private var piecesInBowl = 0

    override var surface: Surface { .tablecloth }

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
        knife.onTap = { [weak self] in self?.cut() }
        knife.onMove = { [weak self] _, now in self?.knifeMoved(to: now) }
        knife.onDrop = { [weak self] _ in self?.knifeIsRaised = true; return false }

        queue = meal.chosen
        nextFood()
    }

    /// Waits right above the next cut.
    private var knifeHome: CGPoint {
        let x = cuts[min(cutsMade, cuts.count - 1)]
        return foodCentre + CGPoint(x: (x - 0.5) * foodWidth, y: 215)
    }

    override var hintPoint: CGPoint? { isBusy ? nil : foodCentre }

    override func tapped(at point: CGPoint) {
        if point.distance(to: foodCentre) < 260 { cut() }
    }

    private func knifeMoved(to point: CGPoint) {
        let height = point.y - foodCentre.y
        if height > 150 { knifeIsRaised = true }
        if height < 60, abs(point.x - foodCentre.x) < foodWidth * 0.7, knifeIsRaised {
            knifeIsRaised = false
            cut(byHand: true)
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

        let texture = Art.texture(food.wholeArt, width: foodWidth)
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
        after(0.45) { [weak self] in self?.isBusy = false }
    }

    private var current: (food: Food, node: SKNode)?

    private func cut(byHand: Bool = false) {
        guard !isBusy, cutsMade < cuts.count, let current else { return }
        isBusy = true
        let index = cutsMade
        cutsMade += 1

        let separate = { [weak self] in
            guard let self else { return }
            context.sound.play(.chop)
            UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
            // Everything right of the cut slides over, so the gap is easy to see.
            for strip in strips[(index + 1)...] { strip.run(SKAction.moveBy(x: 22, y: 0, duration: 0.3).eased()) }
            for strip in strips[...index] { strip.run(SKAction.moveBy(x: -8, y: 0, duration: 0.3).eased()) }
            after(0.35) { [weak self] in
                guard let self else { return }
                if cutsMade == cuts.count { collect(current.food, from: current.node) } else { isBusy = false }
            }
        }

        if byHand {
            knife.home = knifeHome
            separate()
        } else {
            let x = foodCentre.x + (cuts[index] - 0.5) * foodWidth
            knife.isEnabled = false
            knife.node.glide(to: CGPoint(x: x, y: foodCentre.y + 40), duration: 0.22) { [weak self] in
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
