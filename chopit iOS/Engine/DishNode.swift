import SpriteKit

/// The finished (or half finished) meal, drawn from MealState. Used by Stir, Roll, Top, Bake, Stack and Serve.
/// The node's origin is the middle of the dish and `diameter` is the width of the plate or bowl.
final class DishNode: SKNode {
    let kind: DishKind
    let diameter: CGFloat
    private let meal: MealState
    private let contents = SKNode()
    private let crop = SKCropNode()
    private let mask: SKSpriteNode
    private var bites: [CGPoint] = []

    /// Radius of the area where toppings sit.
    var toppingRadius: CGFloat { diameter * (kind == .pancakes ? 0.27 : 0.33) }

    init(meal: MealState, diameter: CGFloat, plate: Bool = true) {
        self.meal = meal
        self.kind = meal.recipe.dish
        self.diameter = diameter
        mask = SKSpriteNode(color: .white, size: CGSize(width: diameter * 1.3, height: diameter * 1.3))
        super.init()
        if plate { addPlate() }
        crop.maskNode = mask
        crop.zPosition = 1
        crop.addChild(contents)
        addChild(crop)
        fill()
    }

    required init?(coder: NSCoder) { fatalError("Created in code") }

    /// Call after changing MealState.
    func refresh() {
        contents.removeAllChildren()
        fill()
    }

    private func addPlate() {
        switch kind {
        case .soup, .salad: addChild(Art.sprite("dish_bowl", width: diameter))
        case .smoothie: break                       // the glass is drawn over the drink
        default: addChild(Art.sprite("dish_plate", width: diameter))
        }
    }

    private func fill() {
        switch kind {
        case .soup:
            addLiquid(meal.mixColor)
            scatter(count: 7, size: 0.2)
        case .salad:
            scatter(count: 12, size: 0.27)
        case .pizza:
            contents.addChild(Art.sprite(meal.isBaked ? "dish_pizza_baked" : "dish_pizza_raw", width: diameter * 0.86))
            addToppings(size: 0.19)
            if meal.hasCheese { addCheese() }
        case .pancakes:
            contents.addChild(Art.sprite("dish_pancakes", width: diameter * 0.74))
            if meal.hasSyrup {
                let syrup = Art.sprite("dish_syrup", width: diameter * 0.74)
                syrup.zPosition = 0.1
                contents.addChild(syrup)
            }
            addToppings(size: 0.17)
        case .sandwich:
            contents.addChild(Self.sandwich(fillings: meal.chosen, width: diameter * 0.66, withLid: true))
        case .smoothie:
            let drink = SKShapeNode(rectOf: CGSize(width: diameter * 0.42, height: diameter * 0.62), cornerRadius: diameter * 0.06)
            drink.fillColor = meal.mixColor
            drink.strokeColor = .clear
            drink.position.y = -diameter * 0.06
            contents.addChild(drink)
            let glass = Art.sprite("dish_glass", width: diameter * 0.6)
            glass.zPosition = 3
            addChild(glass)
        }
    }

    private func addLiquid(_ color: UIColor) {
        let liquid = SKShapeNode(circleOfRadius: diameter * 0.38)
        liquid.fillColor = color
        liquid.strokeColor = .clear
        contents.addChild(liquid)
    }

    /// A golden-angle spiral: evenly spread, and the same every time.
    private func scatter(count: Int, size: CGFloat) {
        guard !meal.chosen.isEmpty else { return }
        for i in 0..<count {
            let piece = Art.sprite(meal.chosen[i % meal.chosen.count].pieceArt, width: diameter * size)
            let angle = CGFloat(i) * 2.39996
            let distance = diameter * 0.29 * sqrt((CGFloat(i) + 0.4) / CGFloat(count))
            piece.position = CGPoint(x: cos(angle) * distance, y: sin(angle) * distance)
            piece.zRotation = angle * 1.7
            piece.zPosition = 0.1 + CGFloat(i) * 0.01
            contents.addChild(piece)
        }
    }

    private func addToppings(size: CGFloat) {
        for (i, topping) in meal.toppings.enumerated() {
            let piece = Art.sprite(topping.food.pieceArt, width: diameter * size)
            piece.position = topping.position * toppingRadius
            piece.zRotation = topping.rotation
            piece.zPosition = 0.2 + CGFloat(i) * 0.01
            contents.addChild(piece)
        }
    }

    private func addCheese() {
        for i in 0..<46 {
            let shred = Self.cheeseShred(length: diameter * 0.06, melted: meal.isBaked)
            let angle = CGFloat(i) * 2.39996, distance = toppingRadius * 0.98 * sqrt((CGFloat(i) + 0.5) / 46)
            shred.position = CGPoint(x: cos(angle), y: sin(angle)) * distance
            shred.zRotation = angle * 2.3
            shred.zPosition = 0.5
            contents.addChild(shred)
        }
    }

    /// Also used by CoverStation.
    static func cheeseShred(length: CGFloat, melted: Bool = false) -> SKShapeNode {
        let shred = SKShapeNode(rectOf: CGSize(width: length, height: length * 0.3), cornerRadius: length * 0.15)
        shred.fillColor = melted ? UIColor(hex: 0xE3BC6A) : UIColor(hex: 0xF3DFA6)
        shred.strokeColor = .clear
        return shred
    }

    /// Side view: bread, fillings, lid. The origin is the middle of the finished stack. Also used by StackStation.
    static func sandwich(fillings: [Food], width: CGFloat, withLid: Bool) -> SKNode {
        let node = SKNode()
        let layer = width * 0.11
        let bread = Art.sprite("dish_bread_bottom", width: width)
        var y = -layer * CGFloat(fillings.count + 1) / 2
        bread.position.y = y
        node.addChild(bread)
        for (i, food) in fillings.enumerated() {
            y += layer
            for column in 0..<3 {
                let piece = Art.sprite(food.pieceArt, width: width * 0.36)
                piece.yScale = 0.42                  // seen from the side
                piece.position = CGPoint(x: (CGFloat(column) - 1) * width * 0.28, y: y)
                piece.zPosition = CGFloat(i) * 0.1 + 0.1
                node.addChild(piece)
            }
        }
        if withLid {
            let lid = Art.sprite("dish_bread_top", width: width)
            lid.position.y = y + layer * 1.3
            lid.zPosition = 1
            node.addChild(lid)
        }
        return node
    }

    /// Takes a bite. After `total` bites nothing is left.
    func bite(_ index: Int, of total: Int) {
        let left = 1 - CGFloat(index + 1) / CGFloat(total)
        switch kind {
        case .soup, .salad:
            contents.run(SKAction.scale(to: max(left, 0.001), duration: 0.5).eased())
        case .smoothie:
            contents.run(SKAction.moveBy(x: 0, y: -diameter * 0.62 / CGFloat(total), duration: 0.6).eased())
            clipSmoothie()
        default:
            if index + 1 >= total {
                contents.run(.fadeAlpha(to: 0, duration: 0.4))
            } else {
                let spots = [CGPoint(x: 0.36, y: 0.2), CGPoint(x: -0.3, y: 0.26), CGPoint(x: 0.12, y: -0.32), CGPoint(x: -0.34, y: -0.2)]
                bites.append(spots[index % spots.count])
                drawBites()
            }
        }
    }

    /// Keeps the sinking drink inside the glass.
    private func clipSmoothie() {
        mask.size = CGSize(width: diameter * 0.42, height: diameter * 0.62)
        mask.position.y = -diameter * 0.06
    }

    private func drawBites() {
        let side: CGFloat = 256
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
            context.cgContext.setBlendMode(.clear)
            for bite in bites {
                let centre = CGPoint(x: side * (0.5 + bite.x / 1.3), y: side * (0.5 - bite.y / 1.3))
                for bump in [CGPoint(x: 0, y: 0), CGPoint(x: 26, y: 14), CGPoint(x: -24, y: 18), CGPoint(x: 6, y: -24)] {
                    context.cgContext.fillEllipse(in: CGRect(x: centre.x + bump.x - 28, y: centre.y + bump.y - 28, width: 56, height: 56))
                }
            }
        }
        mask.texture = SKTexture(image: image)
    }
}
