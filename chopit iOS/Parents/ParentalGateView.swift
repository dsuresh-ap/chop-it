import SwiftUI

/// "Type these numbers: four, nine, two."
struct ParentalGateView: View {
    let onPass: () -> Void
    let onLeave: () -> Void

    @State private var gate = ParentalGate()
    @State private var digits: [Int] = []
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 28))
            : AnyLayout(HStackLayout(spacing: 32))

        VStack(spacing: 0) {
            Button(action: onLeave) { Label("Back to the kitchen", systemImage: "chevron.left") }
                .font(.headline)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)

            GeometryReader { space in
                ScrollView {
                    layout {
                        question
                        NumberPad(onDigit: type, onDelete: { _ = digits.popLast() })
                            .layoutPriority(1)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                    .frame(maxWidth: .infinity, minHeight: space.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .foregroundStyle(Color(Palette.ink))
        .onAppear { Speaker.shared.say("Please ask a grown-up for help", always: true) }
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("For grown-ups").font(.headline)
            Text("Type these numbers:").font(.title3)
            Text(gate.words)
                .font(.title.bold())
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { i in
                    Text(i < digits.count ? "\(digits[i])" : " ")
                        .font(.title2.bold())
                        .frame(minWidth: 44, minHeight: 52)
                        .background(Color(Palette.cream), in: .rect(cornerRadius: 12))
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Typed so far")
            .accessibilityValue(digits.map(String.init).joined(separator: ", "))
        }
        .frame(maxWidth: 280, alignment: .leading)
    }

    private func type(_ digit: Int) {
        digits.append(digit)
        guard digits.count == 3 else { return }
        if gate.check(digits) {
            onPass()
        } else {
            digits = []
            AccessibilityNotification.Announcement("New numbers: \(gate.words)").post()
        }
    }
}

private struct NumberPad: View {
    let onDigit: (Int) -> Void
    let onDelete: () -> Void

    var body: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            ForEach([1, 4, 7], id: \.self) { first in
                GridRow { ForEach(first..<first + 3, id: \.self, content: key) }
            }
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                key(0)
                Button(action: onDelete) { face(Image(systemName: "delete.left")) }
                    .accessibilityLabel("Delete")
            }
        }
        .buttonStyle(.plain)
    }

    private func key(_ digit: Int) -> some View {
        Button { onDigit(digit) } label: { face(Text("\(digit)")) }
    }

    private func face(_ content: some View) -> some View {
        content
            .font(.title.weight(.medium))
            .frame(minWidth: 84, minHeight: 60)
            .background(Color(Palette.cream), in: .rect(cornerRadius: 18))
            .contentShape(.rect)
    }
}
