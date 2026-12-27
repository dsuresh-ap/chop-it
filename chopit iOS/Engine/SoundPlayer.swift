import AVFoundation
import UIKit

enum Sound: String, CaseIterable {
    case pick, place, plop, chop, splash, stir, crack, roll, sizzle, blend, munch, yum
    /// Two soft notes for "this step is done". Played by StationNode, not by stations.
    case ready
}

/// Quiet effects and one slow tune. Uses the ambient session, so the silent switch works
/// and other apps' audio keeps playing.
final class SoundPlayer: NSObject {
    static let shared = SoundPlayer()

    private var effects: [Sound: AVAudioPlayer] = [:]
    private var lastPlayed: [Sound: TimeInterval] = [:]
    private var music: AVAudioPlayer?
    private let musicVolume: Float = 0.55
    /// The tune fades away while the kitchen sleeps.
    var isAsleep = false { didSet { if oldValue != isAsleep { resume() } } }
    private var wantsMusic: Bool { Settings.shared.music && !isAsleep }

    private override init() {
        super.init()
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for sound in Sound.allCases {
            effects[sound] = Self.player("sfx_\(sound.rawValue)")
        }
        music = Self.player("music_kitchen")
        music?.numberOfLoops = -1
        NotificationCenter.default.addObserver(self, selector: #selector(resume), name: Settings.didChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(interrupted),
                                               name: AVAudioSession.interruptionNotification, object: nil)
    }

    private static func player(_ file: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: file, withExtension: "m4a") else {
            assertionFailure("Missing sound \(file)")
            return nil
        }
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        return player
    }

    /// Safe to call on every touch move: a sound never restarts until most of it has played.
    func play(_ sound: Sound) {
        guard Settings.shared.sounds, let player = effects[sound] else { return }
        let now = CACurrentMediaTime()
        guard now - (lastPlayed[sound] ?? 0) > min(player.duration * 0.8, 1.4) else { return }
        lastPlayed[sound] = now
        player.currentTime = 0
        player.play()
    }

    /// Starts or stops the music to match the settings. Always fades.
    @objc func resume() {
        DispatchQueue.main.async { [self] in
            guard let music else { return }
            if wantsMusic {
                if !music.isPlaying { music.volume = 0; music.play() }
                music.setVolume(musicVolume, fadeDuration: 2)
            } else {
                let fade = isAsleep ? 5.0 : 0.6
                music.setVolume(0, fadeDuration: fade)
                DispatchQueue.main.asyncAfter(deadline: .now() + fade + 0.1) { [self] in
                    if !wantsMusic { music.pause() }
                }
            }
        }
    }

    func pause() { music?.pause() }

    /// After a call or an alarm. Going to the background and back is handled by SceneDelegate.
    @objc private func interrupted(_ note: Notification) {
        guard note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.ended.rawValue else { return }
        DispatchQueue.main.async { if UIApplication.shared.applicationState == .active { self.resume() } }
    }

    func duckMusic(_ ducked: Bool) {
        guard wantsMusic else { return }
        music?.setVolume(ducked ? musicVolume * 0.35 : musicVolume, fadeDuration: 0.4)
    }
}
