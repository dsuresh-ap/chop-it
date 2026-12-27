import Foundation

/// One hands-on step. Each case maps to one station in `Station.make`.
enum Step: Hashable {
    case choose(from: [Food], count: Int)
    case wash
    case chop
    case stir(Vessel)
    case crack(eggs: Int)
    case roll
    /// `options` nil means "use the foods the child chose earlier".
    case top(options: [Food]?)
    case bake
    case flip(count: Int)
    case blend
    case stack
    case serve
}

enum Vessel: String { case pot, bowl, batter }

enum DishKind: String { case soup, salad, pizza, sandwich, smoothie, pancakes }

/// A meal is plain data. Adding one means a case here, its steps and a `card_` picture.
enum Recipe: String, CaseIterable {
    case soup, pizza, salad, sandwich, pancakes, smoothie

    var word: String { self == .salad ? "fruit salad" : rawValue }
    var cardArt: String { "card_\(rawValue)" }
    var dish: DishKind { DishKind(rawValue: rawValue)! }

    var steps: [Step] {
        switch self {
        case .soup:
            [.choose(from: [.carrot, .potato, .tomato, .mushroom, .broccoli, .pepper], count: 3),
             .wash, .chop, .stir(.pot), .serve]
        case .pizza:
            [.choose(from: [.tomato, .mushroom, .pepper, .broccoli, .cheese], count: 2),
             .chop, .roll, .top(options: nil), .bake, .serve]
        case .salad:
            [.choose(from: [.strawberry, .banana, .apple, .orange, .blueberry, .kiwi], count: 3),
             .wash, .chop, .stir(.bowl), .serve]
        case .sandwich:
            [.choose(from: [.tomato, .cucumber, .cheese, .lettuce, .carrot], count: 3),
             .chop, .stack, .serve]
        case .pancakes:
            [.crack(eggs: 2), .stir(.batter), .flip(count: 3),
             .top(options: [.blueberry, .strawberry, .banana]), .serve]
        case .smoothie:
            [.choose(from: [.strawberry, .banana, .blueberry, .kiwi, .orange], count: 2),
             .chop, .blend, .serve]
        }
    }
}
