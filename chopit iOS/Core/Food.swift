import UIKit

enum Food: String, CaseIterable, Hashable {
    case tomato, carrot, potato, mushroom, pepper, broccoli, cucumber, lettuce, cheese
    case strawberry, banana, apple, orange, blueberry, kiwi

    /// The one word that may be spoken when a child picks this food.
    var word: String {
        switch self {
        case .blueberry: "blueberries"
        default: rawValue
        }
    }

    /// Colour this food gives to soup, smoothies and juice.
    var color: UIColor {
        switch self {
        case .tomato: UIColor(hex: 0xC9675A)
        case .carrot: UIColor(hex: 0xDB9A5E)
        case .potato: UIColor(hex: 0xDEC48F)
        case .mushroom: UIColor(hex: 0xCDB79E)
        case .pepper: UIColor(hex: 0xD8B45C)
        case .broccoli: UIColor(hex: 0x8FA77A)
        case .cucumber: UIColor(hex: 0xA9BF90)
        case .lettuce: UIColor(hex: 0xA8BE83)
        case .cheese: UIColor(hex: 0xE8CB85)
        case .strawberry: UIColor(hex: 0xCF7B78)
        case .banana: UIColor(hex: 0xEAD492)
        case .apple: UIColor(hex: 0xC7796B)
        case .orange: UIColor(hex: 0xE0A868)
        case .blueberry: UIColor(hex: 0x7E88AD)
        case .kiwi: UIColor(hex: 0xA3B574)
        }
    }

    /// Colour under the skin. Nil for foods that are not peeled.
    var flesh: UIColor? {
        switch self {
        case .carrot: UIColor(hex: 0xF0BE8C)
        case .potato: UIColor(hex: 0xF3E6BE)
        case .cucumber: UIColor(hex: 0xDFE8C4)
        case .banana: UIColor(hex: 0xF7EDCF)
        case .apple: UIColor(hex: 0xF5EACB)
        case .orange: UIColor(hex: 0xEFC592)
        case .kiwi: UIColor(hex: 0xB7CB7E)
        default: nil
        }
    }

    var wholeArt: String { "food_\(rawValue)" }
    var pieceArt: String { "piece_\(rawValue)" }
}
