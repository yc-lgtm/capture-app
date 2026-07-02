import SwiftUI

private enum ProPhase {
    case markers
    case lights
}

private struct LightTap: Identifiable, Equatable {
    let id = UUID()
    let point: CGPoint
}

struct ProCaptureView: View {
    var onCancel: () -> Void
    var onFinish: () -> Void

    @State private var phase: ProPhase = .markers
    @State private var completedMarkers = 0
    @State private var lightTaps: [LightTap] = []
    @State private var showContinue = false

    private let targetMarkers = 12
    private let markerPositions: [CGPoint] = [
        CGPoint(x: 0.30, y: 0.30), CGPoint(x: 0.68, y: 0.25), CGPoint(x: 0.52, y: 0.42),
        CGPoint(x: 0.22, y: 0.55), CGPoint(x: 0.78, y: 0.55), CGPoint(x: 0.42, y: 0.66),
        CGPoint(x: 0.62, y: 0.73), CGPoint(x: 0.33, y: 0.43), CGPoint(x: 0.70, y: 0.38),
        CGPoint(x: 0.48, y: 0.24), CGPoint(x: 0.18, y: 0.70), CGPoint(x: 0.82, y: 0.70)
    ]

    var body: some View {
        ZStack {
            CameraPreview()
                .ignoresSafeArea()

            Color.black.opacity(0.08)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Button("pro scan", action: onCancel)
                        .font(.appleText(13))
                        .foregroundStyle(.white.opacity(0.70))
                        .buttonStyle(.plain)

                    Spacer()

                    Text("\(completedMarkers) / \(targetMarkers)")
                        .font(.appleText(13))
                        .foregroundStyle(.white.opacity(0.50))
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)

                Spacer()
            }

            GeometryReader { proxy in
                if phase == .markers {
                    ForEach(0..<targetMarkers, id: \.self) { index in
                        marker(at: index)
                            .position(
                                x: markerPositions[index].x * proxy.size.width,
                                y: markerPositions[index].y * proxy.size.height
                            )
                    }
                } else {
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { value in
                                    addLight(at: value.location)
                                }
                        )

                    ForEach(lightTaps) { tap in
                        LightTapView()
                            .position(tap.point)
                    }
                }
            }
            .ignoresSafeArea()

            VStack {
                Spacer()
                bottomPanel
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .task(id: phase) {
            guard phase == .lights else { return }
            try? await Task.sleep(for: .seconds(8))
            await MainActor.run {
                withAnimation(.softFade) {
                    showContinue = true
                }
            }
        }
    }

    private var bottomPanel: some View {
        VStack(alignment: .leading, spacing: phase == .markers ? 0 : 7) {
            if phase == .markers {
                Text(panelText)
                    .font(.instrument(20))
                    .foregroundStyle(AppColor.ink)
            } else {
                Text("tap the lights in your room")
                    .font(.instrument(24))
                    .foregroundStyle(AppColor.ink)

                Text("tap each ceiling light, lamp, or bright window you can see")
                    .font(.appleText(13))
                    .foregroundStyle(AppColor.quietText)

                HStack {
                    Spacer()
                    if showContinue || !lightTaps.isEmpty {
                        Button("continue", action: onFinish)
                            .font(.appleText(17))
                            .foregroundStyle(AppColor.mint)
                            .buttonStyle(.plain)
                            .transition(.opacity)
                    }
                }
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: phase == .markers ? 80 : 132)
        .padding(.horizontal, 22)
        .padding(.bottom, phase == .markers ? 0 : 14)
        .background(.regularMaterial)
    }

    private var panelText: String {
        completedMarkers == 0 ? "walk to the first marker" : "done · next marker"
    }

    private func marker(at index: Int) -> some View {
        Button {
            guard index == completedMarkers else { return }
            selectionHaptic()
            withAnimation(.quietSpring) {
                completedMarkers += 1
                if completedMarkers == targetMarkers {
                    phase = .lights
                }
            }
        } label: {
            ZStack {
                if index < completedMarkers {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppColor.mint)
                } else {
                    Circle()
                        .fill(.white.opacity(index == completedMarkers ? 0.58 : 0.28))
                        .frame(width: 18, height: 18)
                        .shadow(color: .white.opacity(index == completedMarkers ? 0.25 : 0), radius: 8)

                    Circle()
                        .fill(.white)
                        .frame(width: 4, height: 4)
                        .opacity(index == completedMarkers ? 1 : 0.4)
                }
            }
            .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
    }

    private func addLight(at point: CGPoint) {
        lightTaps.append(LightTap(point: point))
        selectionHaptic()
        withAnimation(.softFade) {
            showContinue = true
        }
    }
}

private struct LightTapView: View {
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColor.mint.opacity(pulse ? 0 : 0.75), lineWidth: 1)
                .frame(width: pulse ? 40 : 6, height: pulse ? 40 : 6)

            Circle()
                .fill(AppColor.mint)
                .frame(width: 6, height: 6)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                pulse = true
            }
        }
    }
}
