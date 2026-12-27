import Foundation

/// The same policy as PRIVACY.md. Change both together.
enum PrivacyText {
    static let effective = "Effective December 27, 2026"
    static let summary = "Chop It collects nothing."
    static let points = [
        "No personal information, device information or usage data is collected, stored elsewhere or shared.",
        "The app works fully offline. It has no ads, analytics, accounts or purchases. Its only links are here in the parents' corner. They open the project's GitHub page outside the app, where GitHub's own privacy policy applies.",
        "Spoken words are produced on the device. The app never uses the microphone, camera or location.",
        "The choices made in the game and the parents' corner (difficulty, music, sounds, spoken words, sleep time) are saved only on the device and in your own backups of it. Deleting the app deletes them from the device.",
        "Where the law requires it, the app asks the device for the player's age range when it opens. The device may ask you before it answers. The app does not use, keep or send the answer.",
    ]
    static let changes = "If this ever changes, the policy on the project's GitHub page and this copy inside the app will change first."
    static let contact = "Questions: write to apps@dhananjaysuresh.com."
    /// Links leave the app, so they may only be shown behind the parental gate.
    static let policyPage = URL(string: "https://github.com/dsuresh-ap/chop-it/blob/main/PRIVACY.md")!
    static let issuesPage = URL(string: "https://github.com/dsuresh-ap/chop-it/issues")!
}
