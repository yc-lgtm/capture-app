import SwiftUI

struct ProcessingView: View {
    @EnvironmentObject private var store: SpatialCameraStore
    var scanID: UUID
    var onComplete: () -> Void

    @State private var progress = 0.0
    @State private var didComplete = false

    private let timer = Timer.publish(every: 0.09, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            AppColor.black.ignoresSafeArea()

            VStack(spacing: 10) {
                Text(store.scan(with: scanID)?.roomName ?? "bedroom")
                    .font(.instrument(22))
                    .foregroundStyle(AppColor.ink)

                Text(stage.rawValue)
                    .font(.appleText(12))
                    .foregroundStyle(AppColor.quietText)

                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .tint(AppColor.mint)
                    .frame(width: 200)
            }
            .padding(.horizontal, 24)
            .frame(width: 248, height: 148)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: AppColor.mint.opacity(0.15), radius: 24, y: 4)
            .scaleEffect(didComplete ? 1.08 : 1)
            .animation(.quietSpring, value: didComplete)
        }
        .onReceive(timer) { _ in
            guard !didComplete else { return }
            progress = min(progress + 0.018, 1)
            store.updateProgress(for: scanID, progress: progress)
            if progress >= 1 {
                didComplete = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.34) {
                    onComplete()
                }
            }
        }
    }

    private var stage: ProcessingStage {
        if progress < 0.42 { return .recovering }
        if progress < 0.76 { return .scene }
        return .lighting
    }
}
