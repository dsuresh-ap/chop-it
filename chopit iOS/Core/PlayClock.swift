import Foundation

/// How long the child has been playing. Time while the app is in the background does not count.
struct PlayClock {
    private var startedAt: Date
    private var leftAt: Date?

    init(startedAt: Date = Date()) { self.startedAt = startedAt }

    mutating func leave(at now: Date = Date()) { leftAt = leftAt ?? now }

    mutating func comeBack(at now: Date = Date()) {
        guard let leftAt else { return }
        startedAt += now.timeIntervalSince(leftAt)
        self.leftAt = nil
    }

    func minutesPlayed(at now: Date = Date()) -> Double { now.timeIntervalSince(startedAt) / 60 }
}
