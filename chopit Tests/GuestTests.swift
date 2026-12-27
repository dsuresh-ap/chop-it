import SpriteKit
import Testing
@testable import chopit

@MainActor
@Suite(.serialized)
struct GuestTests {
    @Test func aFriendBlinksAndBreathesAndHoldsStillToEat() async throws {
        let window = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).first)
        let view = SKView(frame: CGRect(x: 0, y: 0, width: 512, height: 384))
        window.addSubview(view)
        defer { view.removeFromSuperview() }
        let scene = SKScene(size: StationNode.area.size)
        view.presentScene(scene)
        let friend = GuestNode("cat", width: 400)
        scene.addChild(friend)
        #expect(friend.pose.eyesShut == 0)

        var mostShut: CGFloat = 0, deepest: CGFloat = 0
        for _ in 0..<800 where mostShut < 0.9 || (deepest < 1.01 && !Motion.isReduced) {
            try await Task.sleep(for: .milliseconds(10))
            mostShut = max(mostShut, friend.pose.eyesShut)
            deepest = max(deepest, friend.pose.breath)
        }
        #expect(mostShut >= 0.9)
        #expect(deepest >= 1.01 || Motion.isReduced)

        friend.setMouth(open: true)
        try await Task.sleep(for: .seconds(0.6))
        #expect(friend.pose.mouthOpen == 1)
        #expect(abs(friend.pose.tilt) < 0.001)
        friend.setMouth(open: false)
        try await Task.sleep(for: .seconds(0.6))
        #expect(friend.pose.mouthOpen == 0)
    }

    @Test func tappingTheFriendSaysHelloAndLeavesTheCookingAlone() async throws {
        let window = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).first)
        let view = SKView(frame: CGRect(x: 0, y: 0, width: 512, height: 384))
        window.addSubview(view)
        defer { view.removeFromSuperview() }
        let scene = SKScene(size: StationNode.area.size)
        view.presentScene(scene)
        // Here a tap anywhere else starts to pour.
        let station = MeasureStation(context: StationContext(meal: MealState(recipe: .soup, level: .medium)))
        station.things = [.water]
        scene.addChild(station)
        station.begin()
        station.addWatcher()
        try await Task.sleep(for: .seconds(1))
        let before = try #require(station.hintPoint)

        let watcher = try #require(station.watcher)
        let finger = ObjectIdentifier(scene), nose = watcher.position + CGPoint(x: 0, y: watcher.size.height / 2)
        station.touchDown(finger, nose)
        station.touchUp(finger, nose)
        try await Task.sleep(for: .seconds(0.45))
        #expect(watcher.pose.mouthOpen > 0.9)
        #expect(station.hintPoint == before)        // still waiting, not pouring
    }

    /// Every step has a friend: one who watches, or one who is part of the step.
    @Test(arguments: Difficulty.allCases)
    func aFriendWatchesEveryStepWithoutBeingInTheWay(_ level: Difficulty) throws {
        for recipe in Recipe.allCases {
            let steps = recipe.steps(level)
            for (index, step) in steps.enumerated() {
                let meal = MealState(recipe: recipe, level: level)
                Station.pretendEarlierSteps(meal, before: index)
                let station = Station.make(step, context: StationContext(meal: meal))
                station.begin()
                station.addWatcher()
                let hasOwnFriend = switch step {
                case .serve, .season, .rush: true
                case .choose, .top, .stack: level.hasOrders
                default: false
                }
                #expect((station.watcher == nil) == hasOwnFriend, "\(recipe) \(step)")
                guard let watcher = station.watcher else { continue }
                let frame = CGRect(x: watcher.position.x - watcher.size.width / 2, y: watcher.position.y,
                                   width: watcher.size.width, height: watcher.size.height)
                #expect(StationNode.area.contains(frame), "\(recipe) \(step)")
                if let hint = station.hintPoint { #expect(!frame.contains(hint), "\(recipe) \(step)") }
            }
        }
    }
}
