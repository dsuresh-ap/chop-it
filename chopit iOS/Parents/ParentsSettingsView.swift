import SwiftUI

struct ParentsSettingsView: View {
    let onDone: () -> Void

    @State private var music = Settings.shared.music
    @State private var sounds = Settings.shared.sounds
    @State private var words = Settings.shared.words
    @State private var sleepMinutes = Settings.shared.sleepMinutes

    var body: some View {
        VStack(spacing: 0) {
            header
            Form {
                Group {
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
            Text(PrivacyText.effective).font(.footnote)
        } header: { title("Privacy policy") }
    }

    private var creditsSection: some View {
        Section {
            Text("The pictures, music and sounds were made for this game. Words are spoken by the device's own voice.")
            Text("Chop It is free and open source under the MIT License. Copyright © 2026 Chop It contributors.")
        } header: { title("Credits") }
    }

    private func title(_ text: String) -> some View {
        Text(text).foregroundStyle(Color(Palette.ink))
    }
}
