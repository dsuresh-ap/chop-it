import SwiftUI

struct ParentsSettingsView: View {
    let onDone: () -> Void

    @State private var music = Settings.shared.music
    @State private var sounds = Settings.shared.sounds
    @State private var words = Settings.shared.words
    @State private var difficulty = Settings.shared.difficulty
    @State private var sleepMinutes = Settings.shared.sleepMinutes

    var body: some View {
        VStack(spacing: 0) {
            header
            Form {
                Group {
                    difficultySection
                    soundSection
                    sleepSection
                    guidedAccessSection
                    privacySection
                    creditsSection
                }
                .listRowBackground(Color(Palette.cream))
            }
            .scrollContentBackground(.hidden)
            .frame(maxWidth: 720)
        }
        .foregroundStyle(Color(Palette.ink))
        .tint(Color(Palette.berry))
        .onChange(of: music) { Settings.shared.music = music }
        .onChange(of: sounds) { Settings.shared.sounds = sounds }
        .onChange(of: words) { Settings.shared.words = words }
        .onChange(of: difficulty) { Settings.shared.difficulty = difficulty }
        .onChange(of: sleepMinutes) { Settings.shared.sleepMinutes = sleepMinutes }
    }

    private var header: some View {
        HStack {
            Text("Parents' corner")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(action: onDone) {
                Text("Done").font(.headline).padding(.horizontal, 20).padding(.vertical, 12)
            }
            .foregroundStyle(Color(Palette.cream))
            .background(Color(Palette.ink), in: .capsule)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .frame(maxWidth: 720)
    }

    private var difficultySection: some View {
        Section {
            Picker("Difficulty", selection: $difficulty) {
                Text("Easy").tag(Difficulty.easy)
                Text("Medium").tag(Difficulty.medium)
                Text("Hard").tag(Difficulty.hard)
            }
            .tint(Color(Palette.ink))
        } header: { title("Difficulty") } footer: {
            Text(difficultyText).foregroundStyle(Color(Palette.ink))
        }
    }

    private var difficultyText: String {
        let what = switch difficulty {
        case .easy: "For ages 2 to 4. No timing and no wrong answers."
        case .medium: "Friends ask for what they would like, the knife needs aiming, food can burn, and there is peeling, grating and measuring. Ring the bell for a customer rush."
        case .hard: "Orders to remember, foods a friend must not have, a flame to watch, quicker timing, and a busier customer rush."
        }
        return what + " It also changes with the chef's hats on the home screen: tap once to wake them, then pick one, two or three."
    }

    private var soundSection: some View {
        Section {
            Toggle("Music", isOn: $music)
            Toggle("Sounds", isOn: $sounds)
            Toggle("Spoken words", isOn: $words)
        } header: { title("Sound") }
    }

    private var sleepSection: some View {
        Section {
            Picker("Kitchen goes to sleep", selection: $sleepMinutes) {
                Text("Never").tag(0)
                Text("After 10 minutes").tag(10)
                Text("After 20 minutes").tag(20)
            }
            .tint(Color(Palette.ink))
        } header: { title("A gentle ending") } footer: {
            Text("The kitchen always waits for the meal to be finished and eaten. To wake it, tap the moon and come back here.")
                .foregroundStyle(Color(Palette.ink))
        }
    }

    private var guidedAccessSection: some View {
        Section {
            Text("Guided Access keeps your child in the game. Turn it on in the Settings app under Accessibility, then triple-click the side, top or Home button while playing. It can also set a time limit.")
        } header: { title("Staying in the game") }
    }

    private var privacySection: some View {
        Section {
            Text(PrivacyText.summary).font(.headline)
            ForEach(PrivacyText.points, id: \.self) { Text($0) }
            Text(PrivacyText.changes)
            Text(PrivacyText.contact)
            link("Read this policy on GitHub", to: PrivacyText.policyPage)
            link("Report a problem on GitHub", to: PrivacyText.issuesPage)
            Text(PrivacyText.effective).font(.footnote)
        } header: { title("Privacy policy") }
    }

    private var creditsSection: some View {
        Section {
            Text("The pictures, music and sounds were made for this game. Words are spoken by the device's own voice.")
            Text("Chop It is free and open source under the MIT License. Copyright © 2026 Dhananjay Suresh.")
        } header: { title("Credits") }
    }

    private func link(_ text: String, to page: URL) -> some View {
        Link(destination: page) {
            HStack {
                Text(text).underline()
                Spacer()
                Image(systemName: "arrow.up.forward").accessibilityHidden(true)
            }
        }
        .foregroundStyle(Color(Palette.ink))
        .accessibilityHint("Opens outside the app")
    }

    private func title(_ text: String) -> some View {
        Text(text).foregroundStyle(Color(Palette.ink))
    }
}
