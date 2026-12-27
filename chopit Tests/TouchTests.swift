import SpriteKit
import Testing
@testable import chopit

/// Little hands rest on the screen. That must never stop the game.
@MainActor
struct TouchTests {
    private final class Finger {}
    private let palm = Finger(), finger = Finger()
    private let station = StationNode(context: StationContext(meal: MealState(recipe: .soup)))
    private let spoon = Draggable(SKNode(), home: .zero, radius: 400)

    init() { station.add(spoon) }

    @Test func aTapWorksWhileAPalmRests() {
        var taps = 0
        spoon.onTap = { taps += 1 }
        station.touchDown(ObjectIdentifier(palm), CGPoint(x: 200, y: 0))
        station.touchDown(ObjectIdentifier(finger), .zero)
        station.touchUp(ObjectIdentifier(finger), .zero)
        #expect(taps == 1)
    }

    @Test func theMovingFingerTakesTheItemFromAPalm() {
        station.touchDown(ObjectIdentifier(palm), CGPoint(x: 200, y: 0))
        station.touchDown(ObjectIdentifier(finger), .zero)
        station.touchMoved(ObjectIdentifier(finger), CGPoint(x: 100, y: 0))
        #expect(spoon.node.position == CGPoint(x: 100, y: 0))
        station.touchMoved(ObjectIdentifier(palm), CGPoint(x: 300, y: 200))
        #expect(spoon.node.position == CGPoint(x: 100, y: 0))
    }

    @Test func aSecondFingerCannotGrabWhatIsMoving() {
        station.touchDown(ObjectIdentifier(finger), .zero)
        station.touchMoved(ObjectIdentifier(finger), CGPoint(x: 100, y: 0))
        station.touchDown(ObjectIdentifier(palm), CGPoint(x: 120, y: 0))
        station.touchMoved(ObjectIdentifier(palm), CGPoint(x: 120, y: 200))
        #expect(spoon.node.position == CGPoint(x: 100, y: 0))
    }

    @Test func aHandThatSlidAndThenRestedLetsGo() async throws {
        station.touchDown(ObjectIdentifier(palm), CGPoint(x: 200, y: 0))
        station.touchMoved(ObjectIdentifier(palm), CGPoint(x: 260, y: 0))
        try await Task.sleep(for: .seconds(0.8))
        station.touchDown(ObjectIdentifier(finger), CGPoint(x: 60, y: 0))
        station.touchMoved(ObjectIdentifier(finger), CGPoint(x: 60, y: 100))
        #expect(spoon.node.position == CGPoint(x: 60, y: 100))
    }

    @Test func timeAwayDoesNotBringBedtimeCloser() {
        let start = Date(timeIntervalSince1970: 0)
        var clock = PlayClock(startedAt: start)
        clock.leave(at: start + 180)
        clock.comeBack(at: start + 36_000)
        #expect(clock.minutesPlayed(at: start + 36_060) == 4)
    }
}
