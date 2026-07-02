import SwiftUI
import UIKit

struct ShutterButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(.white)
                .overlay(
                    Circle()
                        .stroke(.white.opacity(0.3), lineWidth: 0.5)
                        .padding(5)
                )
                .frame(width: 72, height: 72)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Finish capture")
    }
}

struct FrostedPill<Content: View>: View {
    var cornerRadius: CGFloat = 22
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct StatusBadge: View {
    var text: String
    var color: Color

    var body: some View {
        Text(text)
            .font(.appleText(11, weight: .medium))
            .foregroundStyle(AppColor.ink)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(color.opacity(0.88), in: Capsule())
    }
}

struct CoverageField: View {
    var coverage: Double

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    AppColor.mint.opacity(0.34 * confidence),
                    AppColor.mint.opacity(0.16 * confidence),
                    .clear
                ],
                center: .center,
                startRadius: 28,
                endRadius: 360
            )

            RadialGradient(
                colors: [
                    .clear,
                    AppColor.mint.opacity(0.18 * confidence),
                    .clear
                ],
                center: UnitPoint(x: 0.25, y: 0.35),
                startRadius: 40,
                endRadius: 280
            )
            .blendMode(.softLight)
        }
        .opacity(coverage <= 0.3 ? 0 : 1)
        .animation(.easeInOut(duration: 1.2), value: coverage)
    }

    private var confidence: Double {
        min(max((coverage - 0.3) / 0.7, 0), 1)
    }
}

func selectionHaptic() {
    UISelectionFeedbackGenerator().selectionChanged()
}
