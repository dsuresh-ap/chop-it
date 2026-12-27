import Foundation

/// One hands-on step. Each case maps to one station in `Station.make`.
enum Step: Hashable {
    case choose(from: [Food], count: Int)
    case wash
    case peel
    case chop
    case measure([Pourable])
    case stir(Vessel)
    case simmer
    case season
    case crack(eggs: Int)
    case roll
    /// `options` nil means "use the foods the child chose earlier".
    case top(options: [Food]?)
    case grate
    case bake
    case flip(count: Int)
    case syrup
    case blend
    case stack
    case serve
    /// Not part of a meal: several friends order at once.
    case rush
}

enum Vessel: String { case pot, bowl, batter }

/// Something that is measured in the jug.
enum Pourable: String { case water, milk, flour }

enum DishKind: String { case soup, salad, pizza, sandwich, smoothie, pancakes }

/// A meal is plain data. Adding one means a case here, its steps and a `card_` picture.
enum Recipe: String, CaseIterable {
    case soup, pizza, salad, sandwich, pancakes, smoothie

    var word: String { self == .salad ? "fruit salad" : rawValue }
    var cardArt: String { "card_\(rawValue)" }
    var dish: DishKind { DishKind(rawValue: rawValue)! }

    func steps(_ level: Difficulty) -> [Step] {
        let isPlain = level == .easy
        let peel: [Step] = isPlain ? [] : [.peel]
        switch self {
        case .soup:
            return [.choose(from: [.carrot, .potato, .tomato, .mushroom, .broccoli, .pepper], count: 3), .wash]
                + peel + [.chop]
                + (level.measures ? [.measure([.water])] : []) + [.stir(.pot)]
                + (level.simmers ? [.simmer] : []) + (isPlain ? [] : [.season]) + [.serve]
        case .pizza:
            return [.choose(from: [.tomato, .mushroom, .pepper, .broccoli, .cheese], count: 2),
                    .chop, .roll, .top(options: nil)] + (isPlain ? [] : [.grate]) + [.bake, .serve]
        case .salad:
            return [.choose(from: [.strawberry, .banana, .apple, .orange, .blueberry, .kiwi], count: 3), .wash]
                + peel + [.chop, .stir(.bowl), .serve]
        case .sandwich:
            return [.choose(from: [.tomato, .cucumber, .cheese, .lettuce, .carrot], count: 3)]
                + peel + [.chop, .stack, .serve]
        case .pancakes:
            let dry: [Step] = level.measures ? [.measure(level == .hard ? [.flour, .milk] : [.milk])] : []
            return dry + [.crack(eggs: level.eggs), .stir(.batter), .flip(count: level.pancakes), .syrup,
                          .top(options: [.blueberry, .strawberry, .banana]), .serve]
        case .smoothie:
            return [.choose(from: [.strawberry, .banana, .blueberry, .kiwi, .orange], count: 2)]
                + peel + [.chop] + (level.measures ? [.measure([.milk])] : []) + [.blend, .serve]
        }
    }
}
