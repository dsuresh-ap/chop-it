import SwiftUI

/// The gate, then the settings.
struct ParentsCornerView: View {
    let onDone: () -> Void
    /// Leaving without passing the gate. Same as `onDone` when not set.
    var onLeaveGate: (() -> Void)?

    @State private var isOpen = false

    var body: some View {
        ZStack {
            Color(Palette.wall).ignoresSafeArea()
            if isOpen {
                ParentsSettingsView(onDone: onDone)
            } else {
                ParentalGateView(onPass: { isOpen = true }, onLeave: onLeaveGate ?? onDone)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: isOpen)
        .preferredColorScheme(.light)
    }
}
