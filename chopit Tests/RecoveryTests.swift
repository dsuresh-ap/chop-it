import SpriteKit
import Testing
@testable import chopit

/// Getting it wrong first must never leave a station that cannot be finished.
/// These run the real stations, faster than real time, and then follow the hints.
@MainActor
@Suite(.serialized)
struct RecoveryTests {
    private let view = SKView(frame: CGRect(x: 0, y: 0, width: 512, height: 384))
    private let finger = NSObject()

    private func open(_ station: StationNode) throws {
        let window = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).first)
        window.addSubview(view)
        let scene = SKScene(size: StationNode.area.size)
        scene.speed = 6
        view.presentScene(scene)
        scene.addChild(station)
        station.begin()
    }

    private func meal(_ recipe: Recipe, _ level: Difficulty) -> MealState {
        let meal = MealState(recipe: recipe, level: level)
        meal.chosen = [.carrot, .potato, .tomato]
        return meal
    }

    private func tap(_ station: StationNode, _ point: CGPoint) {
        station.touchDown(ObjectIdentifier(finger), point)
        station.touchUp(ObjectIdentifier(finger), point)
    }

    private func wait(_ seconds: Double) async throws { try await Task.sleep(for: .seconds(seconds / 6)) }

    private func followHints(_ station: StationNode) async throws {
        for _ in 0..<600 where !station.isFinished {
            if let point = station.hintPoint { tap(station, point) }
            try await wait(0.45)
        }
        #expect(station.isFinished)
        view.removeFromSuperview()
    }

    @Test func tooMuchSeasoningCanBeTakenOutAgain() async throws {
        let station = SeasonStation(context: StationContext(meal: meal(.soup, .medium)))
        try open(station)
        try await wait(0.6)
        let herbs = try #require(station.hintPoint)
        for _ in 0..<6 {                            // four is the most a friend asks for
            tap(station, herbs)
            try await wait(1.6)
        }
        tap(station, try #require(station.hintPoint))       // now the friend
        try await wait(4)
        #expect(!station.isFinished)
        #expect(station.hintPoint == herbs)         // the pot is plain again
        try await followHints(station)
    }

    @Test func aFullJugIsTippedOut() async throws {
        let station = MeasureStation(context: StationContext(meal: meal(.pancakes, .hard)))
        station.things = [.flour, .milk]
        try open(station)
        try await wait(1)
        tap(station, .zero)
        try await wait(8)                           // it stops by itself when it is full
        #expect(!station.isFinished)
        try await followHints(station)
    }

    @Test(arguments: [Difficulty.medium, .hard])
    func theRushSurvivesWrongDishes(_ level: Difficulty) async throws {
        let station = RushStation(context: StationContext(meal: meal(.soup, level)))
        try open(station)
        try await wait(1)
        for _ in 0..<4 {                            // more soup than there is room for, left to burn
            tap(station, CGPoint(x: -400, y: -290))
            try await wait(0.5)
        }
        try await wait(16)
        #expect(!station.isFinished)
        try await followHints(station)
    }
}
