import AVFoundation

/// Says one gentle word at a time, on the device. Words never queue up; `always` is for messages
/// that matter, which interrupt a word and ignore the setting.
final class Speaker: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = Speaker()
    private nonisolated(unsafe) let voice = AVSpeechSynthesizer()

    private override init() {
        super.init()
        voice.delegate = self
    }

    func say(_ words: String, always: Bool = false) {
        guard always || Settings.shared.words else { return }
        if voice.isSpeaking {
            guard always else { return }
            voice.stopSpeaking(at: .word)
        }
        let utterance = AVSpeechUtterance(string: words)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.82
        utterance.pitchMultiplier = 1.08
        utterance.volume = 0.7
        SoundPlayer.shared.duckMusic(true)
        voice.speak(utterance)
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in SoundPlayer.shared.duckMusic(false) }
    }
}
