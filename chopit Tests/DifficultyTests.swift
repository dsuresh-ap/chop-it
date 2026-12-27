import SpriteKit
import Testing
@testable import chopit

@MainActor
struct DifficultyTests {
    /// Easy is the promise made to parents of two-year-olds.
    @Test func easyHasNoOrdersNoTimingAndNoWrongAnswers() {
        let easy = Difficulty.easy
        #expect(!easy.hasOrders && !easy.toppingsInSequence && !easy.cooksBothSides)
        #expect(easy.cutTolerance == nil && easy.dialZone == nil && easy.stirChanges == nil && easy.rollLegs == 1)
        #expect(easy.pancakePatience == nil && easy.pizzaPatience == nil)
        #expect(!easy.measures && !easy.simmers && !easy.hasAllergies && easy.seasonings.isEmpty && easy.rushFriends == 0)
        #expect(!(0..<easy.eggs).contains { easy.dropsShell(egg: $0) })
    }

    @Test func pancakesAlwaysGetMapleSyrupBeforeTheirToppings() throws {
        for level in Difficulty.allCases {
            let steps = Recipe.pancakes.steps(level)
            let syrup = try #require(steps.firstIndex(of: .syrup))
            let flip = try #require(steps.firstIndex(of: .flip(count: level.pancakes)))
            #expect(syrup == flip + 1)
        }
    }

    @Test func easyMealsHaveOnlyTheCalmSteps() {
        let extra: [Step] = [.peel, .simmer, .season, .grate, .rush]
        for recipe in Recipe.allCases {
            #expect(!recipe.steps(.easy).contains { extra.contains($0) })
        }
    }

    @Test func peelingIsSkippedWhenNothingHasASkin() {
        let meal = MealState(recipe: .soup, level: .hard)
        meal.chosen = [.tomato, .mushroom]
        #expect(!Station.isNeeded(.peel, for: meal))
        meal.chosen = [.tomato, .carrot]
        #expect(Station.isNeeded(.peel, for: meal))
        #expect(Station.isNeeded(.chop, for: meal))
    }

    @Test func anAllergyIsNeverAllowed() {
        let wanted: [Food] = [.carrot, .potato]
        #expect(Order.allows(.carrot, wanted: wanted, avoid: .tomato, freeLeft: 0))
        #expect(Order.allows(.pepper, wanted: wanted, avoid: .tomato, freeLeft: 1))
        #expect(!Order.allows(.pepper, wanted: wanted, avoid: .tomato, freeLeft: 0))
        #expect(!Order.allows(.tomato, wanted: wanted, avoid: .tomato, freeLeft: 1))
    }

    @Test(arguments: Difficulty.allCases)
    func rollingLegsEndOnAWholeTap(_ level: Difficulty) {
        #expect(level.rolls % level.rollLegs == 0)
    }

    @Test(arguments: [Difficulty.medium, .hard])
    func onlyOneCutLineIsInReachAtATime(_ level: Difficulty) throws {
        let tolerance = try #require(level.cutTolerance)
        let gaps = zip(level.cuts, level.cuts.dropFirst()).map { ($1 - $0) * 380 + 22 }
        #expect(gaps.allSatisfy { $0 > tolerance })
    }

    /// Runs the real station, since the knife waits for animations.
    @Test func aDraggedKnifeOnlyCutsNearTheLine() async throws {
        let meal = MealState(recipe: .soup, level: .hard)
        meal.chosen = [.carrot]
        let station = ChopStation(context: StationContext(meal: meal))
        let scene = SKScene(size: StationNode.area.size)
        let view = SKView(frame: CGRect(x: 0, y: 0, width: 512, height: 384))
        let window = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).first)
        window.addSubview(view)
        defer { view.removeFromSuperview() }
        view.presentScene(scene)
        scene.addChild(station)
        station.begin()
        try await Task.sleep(for: .seconds(1.2))

        let knife = try #require(station.children.first { $0.accessibilityLabel == "Knife" })
        let finger = NSObject()
        let line = -60 + (Difficulty.hard.cuts[0] - 0.5) * 380
        func drag(to x: CGFloat) {
            let id = ObjectIdentifier(finger), start = knife.position
            station.touchDown(id, start)
            station.touchMoved(id, CGPoint(x: x, y: 160))
            station.touchMoved(id, CGPoint(x: x, y: -60))
            station.touchUp(id, CGPoint(x: x, y: -60))
        }
        drag(to: line + 80)
        #expect(station.cutsMade == 0)
        drag(to: line + 20)
        #expect(station.cutsMade == 1)
    }

    @Test func aToppingOrderUsesEveryFood() {
        let foods: [Food] = [.blueberry, .strawberry, .banana]
        for _ in 0..<50 {
            let order = Order.toppings(from: foods, count: 5)
            #expect(order.count == 5)
            #expect(Set(order) == Set(foods))
        }
        #expect(Order.toppings(from: [], count: 5).isEmpty)
    }

    @Test func ordersAreMatchedInAnyOrderOrInSequence() {
        let order: [Food] = [.tomato, .cheese, .tomato]
        #expect(Order.match(.cheese, in: order, done: [], inSequence: false) == 1)
        #expect(Order.match(.cheese, in: order, done: [], inSequence: true) == nil)
        #expect(Order.match(.tomato, in: order, done: [0], inSequence: false) == 2)
        #expect(Order.match(.tomato, in: order, done: [0, 2], inSequence: false) == nil)
        #expect(Order.match(.cheese, in: order, done: [0], inSequence: true) == 1)
    }
}
