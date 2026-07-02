import SwiftUI

struct QuickCaptureView: View {
    var onCancel: () -> Void
    var onFinish: () -> Void

    @State private var coverage = 0.18
    @State private var showHint = false
    @State private var hasFinished = false

    private let timer = Timer.publish(every: 0.7, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            CameraPreview()
                .ignoresSafeArea()

            Color.black.opacity(0.08)
                .ignoresSafeArea()

            CoverageField(coverage: coverage)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack {
                HStack {
                    Button("new scan", action: onCancel)
                        .font(.appleText(13))
                        .foregroundStyle(.white.opacity(0.70))
                        .buttonStyle(.plain)

                    Spacer()

                    Text("Quick")
                        .font(.appleText(13))
                        .foregroundStyle(.white.opacity(0.50))
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)

                Spacer()

                VStack(spacing: 16) {
                    if showHint && coverage < 0.4 {
                        Text("try walking slowly around the room")
                            .font(.appleText(13))
                            .foregroundStyle(.white.opacity(0.60))
                            .transition(.opacity)
                    }

                    if coverage >= 0.85 {
                        Button(action: finish) {
                            FrostedPill {
                                HStack(spacing: 7) {
                                    Text("finished navigating?")
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(AppColor.mint)
                                }
                                .font(.appleText(15))
                                .foregroundStyle(AppColor.ink)
                            }
                        }
                        .buttonStyle(.plain)
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    }

                    ShutterButton(action: finish)
                }
                .padding(.bottom, 30)
            }
        }
        .onReceive(timer) { _ in
            guard !hasFinished else { return }
            if coverage < 0.92 {
                withAnimation(.easeInOut(duration: 1.1)) {
                    coverage += 0.045
                }
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(8))
            guard !hasFinished, coverage < 0.4 else { return }
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.6)) {
                    showHint = true
                }
            }
            try? await Task.sleep(for: .seconds(5))
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.6)) {
                    showHint = false
                }
            }
        }
    }

    private func finish() {
        guard !hasFinished else { return }
        hasFinished = true
        selectionHaptic()
        onFinish()
    }
}
