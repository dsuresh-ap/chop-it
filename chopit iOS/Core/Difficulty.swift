import CoreGraphics
import Foundation

/// How much the mini games ask for. Easy is the calm game for ages 2 to 4: no timing, no wrong answers.
/// Medium and hard add orders to follow, things to time and extra work, but a meal can always be finished.
/// Every number that depends on the level lives here.
enum Difficulty: String, CaseIterable {
    case easy, medium, hard

    private func pick<T>(_ easy: T, _ medium: T, _ hard: T) -> T {
        switch self {
        case .easy: easy
        case .medium: medium
        case .hard: hard
        }
    }

    /// Seconds without a touch before the hand shows what to do.
    var hintDelay: TimeInterval { pick(7, 9, 14) }

    // MARK: Orders (Choose, Stack, Top)

    /// The friend asks for certain foods, shown on a card.
    var hasOrders: Bool { self != .easy }
    /// The card turns blank after this long and has to be remembered. A tap shows it again.
    var orderShownFor: TimeInterval? { pick(nil, nil, 4) }
    /// Toppings the friend asks for.
    var toppingsOrdered: Int { pick(0, 5, 8) }
    /// The toppings must go on one after the other, as on the card.
    var toppingsInSequence: Bool { self == .hard }

    /// One food on the card is crossed out, and one place on it is free: anything but that food will do.
    var hasAllergies: Bool { self == .hard }

    // MARK: Preparing

    /// Mud taken off by one tap, where 1 is a whole spot.
    var mudPerTap: CGFloat { pick(1, 0.5, 0.34) }
    /// Share of the mud that may be left. The last bit fades by itself.
    var mudAllowed: CGFloat { pick(0.201, 0.1, 0.02) }

    /// Where the knife goes through the food, from 0 to 1.
    var cuts: [CGFloat] { pick([0.28, 0.5, 0.72], [0.24, 0.41, 0.59, 0.76], [0.2, 0.35, 0.5, 0.65, 0.8]) }
    /// How far from the line the knife may be. Nil means anywhere.
    var cutTolerance: CGFloat? { pick(nil, 48, 34) }
    /// Seconds the knife takes to swing from one end of the food to the other.
    var knifeSwing: TimeInterval { pick(0, 2, 1.3) }

    /// Pieces of skin to take off each fruit or vegetable. Easy does not peel.
    var peelStrips: Int { pick(0, 3, 5) }

    /// Milk, flour and water are poured up to a line. Easy does not measure.
    var measures: Bool { self != .easy }
    /// Part of the jug that fills in a second.
    var pourSpeed: CGFloat { pick(0, 0.17, 0.26) }
    /// Height of the good part around the line, where 1 is the whole jug.
    var pourBand: CGFloat { pick(1, 0.14, 0.09) }

    var eggs: Int { pick(2, 3, 4) }
    /// Bits of shell that fall into the bowl have to be picked out.
    func dropsShell(egg index: Int) -> Bool { pick(false, index == eggs - 1, true) }

    /// Rounds of the spoon. Just under a whole number, so that taps are enough.
    var stirRounds: CGFloat { pick(4.9, 5.9, 7.9) }
    /// How often the spoon has to change direction. Nil means that either way will do.
    var stirChanges: Int? { pick(nil, 1, 3) }

    /// The dough is rolled up and down, then side to side, and so on. 1 means that any way will do.
    var rollLegs: Int { pick(1, 2, 4) }
    /// Rolls in all, shared by the legs.
    var rolls: Int { pick(5, 6, 8) }

    // MARK: Cooking

    /// Places to cover with syrup, or with grated cheese.
    var syrupSpots: Int { pick(3, 5, 7) }
    var cheeseSpots: Int { pick(0, 5, 8) }

    /// The soup has to be kept at the right heat.
    var simmers: Bool { self == .hard }
    /// Seconds at the right heat, all together.
    var simmerTime: CGFloat { 8 }
    /// The right heat, from 0 (cold) to 1 (boiling over).
    var simmerZone: ClosedRange<CGFloat> { 0.52...0.82 }

    /// What the friend likes in the soup, and how many shakes of it.
    var seasonings: [Seasoning: ClosedRange<Int>] { pick([:], [.herbs: 2...4], [.salt: 1...3, .herbs: 2...3]) }

    var pancakes: Int { pick(3, 3, 4) }
    /// Seconds a pancake stays good after it is ready. Nil means that it never burns.
    var pancakePatience: TimeInterval? { pick(nil, 5, 3) }
    /// The second side needs watching too.
    var cooksBothSides: Bool { self == .hard }
    /// Seconds the pizza stays good after it is golden. Nil means that it never burns.
    var pizzaPatience: TimeInterval? { pick(nil, 6, 3.5) }

    var blends: Int { pick(3, 4, 5) }
    /// Width of the good part of the blender's dial, from 0 to 1. Nil means that there is no dial.
    var dialZone: CGFloat? { pick(nil, 0.36, 0.24) }
    /// Seconds the dial's marker takes from one end to the other.
    var dialSwing: TimeInterval { pick(0, 1.6, 1.1) }

    // MARK: Customer rush

    /// Friends to feed in all. None on easy, where the bell is put away.
    var rushFriends: Int { pick(0, 5, 8) }
    /// Friends at the table together. Each has a place to cook as well.
    var rushSeats: Int { pick(0, 2, 3) }
    /// The most dishes one friend asks for.
    var rushDishes: Int { pick(0, 1, 2) }
    var rushCooking: TimeInterval { pick(0, 4, 5) }
    /// Seconds a dish stays good. Nil means that it never burns.
    var rushPatience: TimeInterval? { pick(nil, nil, 8) }
}

enum Seasoning: String, CaseIterable {
    case salt, herbs
    var art: String { "tool_\(rawValue)" }
}

/// What a friend asks for.
enum Order {
    /// Whether a food may go in the basket: wanted, or any other one that is not off limits while a free place is left.
    static func allows(_ food: Food, wanted: [Food], avoid: Food?, freeLeft: Int) -> Bool {
        wanted.contains(food) || (freeLeft > 0 && food != avoid)
    }

    /// `count` pieces, with every food in it at least once.
    static func toppings(from foods: [Food], count: Int) -> [Food] {
        guard !foods.isEmpty, count > 0 else { return [] }
        let extra = (0..<max(0, count - foods.count)).map { _ in foods.randomElement()! }
        return Array((foods + extra).prefix(count)).shuffled()
    }

    /// The card entry that placing `food` fulfils, or nil if it is not wanted now.
    static func match(_ food: Food, in order: [Food], done: Set<Int>, inSequence: Bool) -> Int? {
        let open = order.indices.filter { !done.contains($0) }
        if inSequence { return open.first.flatMap { order[$0] == food ? $0 : nil } }
        return open.first { order[$0] == food }
    }
}
