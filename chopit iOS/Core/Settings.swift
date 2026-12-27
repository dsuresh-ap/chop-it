import Foundation

/// The only thing the app ever stores, all of it on the device.
final class Settings {
    static let shared = Settings()
    static let didChange = Notification.Name("SettingsDidChange")

    private let store: UserDefaults

    init(store: UserDefaults = .standard) {
        self.store = store
        store.register(defaults: ["music": true, "sounds": true, "words": false, "sleepMinutes": 0, "difficulty": "easy"])
    }

    var music: Bool { get { store.bool(forKey: "music") } set { set(newValue, "music") } }
    var sounds: Bool { get { store.bool(forKey: "sounds") } set { set(newValue, "sounds") } }
    var words: Bool { get { store.bool(forKey: "words") } set { set(newValue, "words") } }
    /// 0 means the kitchen never goes to sleep.
    var sleepMinutes: Int { get { store.integer(forKey: "sleepMinutes") } set { set(newValue, "sleepMinutes") } }

    var difficulty: Difficulty {
        get { store.string(forKey: "difficulty").flatMap(Difficulty.init) ?? .easy }
        set { set(newValue.rawValue, "difficulty") }
    }

    private func set(_ value: Any, _ key: String) {
        store.set(value, forKey: key)
        NotificationCenter.default.post(name: Self.didChange, object: self)
    }
}
