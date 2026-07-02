import PhotosUI
import SwiftUI

struct LaunchEmptyView: View {
    var onBeginScanning: () -> Void
    var onModeSelected: (CaptureMode) -> Void
    var onOpenGallery: () -> Void

    @EnvironmentObject private var store: SpatialCameraStore
    @State private var showModeSelection = false
    @State private var breathing = false
    @State private var showFirstLaunchHint = false
    @State private var selectedVideo: PhotosPickerItem?

    var body: some View {
        ZStack {
            AppColor.black.ignoresSafeArea()

            VStack(spacing: 26) {
                Spacer()

                Text("drop a video, or begin scanning")
                    .font(.instrument(24))
                    .foregroundStyle(.white.opacity(0.88))

                Circle()
                    .stroke(AppColor.mint.opacity(breathing ? 0.18 : 0.05), lineWidth: 1)
                    .frame(width: breathing ? 96 : 72, height: breathing ? 96 : 72)
                    .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: breathing)

                HStack(spacing: 18) {
                    Button("Begin Scanning") {
                        onBeginScanning()
                        showModeSelection = true
                    }
                    .font(.appleText(17))
                    .foregroundStyle(AppColor.mint)
                    .buttonStyle(.plain)

                    Text("or")
                        .font(.appleText(13))
                        .foregroundStyle(AppColor.dimText)

                    PhotosPicker(selection: $selectedVideo, matching: .videos) {
                        Text("Import Video")
                            .font(.appleText(17))
                            .foregroundStyle(AppColor.quietText)
                    }
                }

                if showFirstLaunchHint && store.scans.isEmpty {
                    Text("no spaces captured yet")
                        .font(.appleText(13))
                        .foregroundStyle(AppColor.dimText)
                        .transition(.opacity)
                }

                Spacer()

                if !store.scans.isEmpty {
                    Button("My Spaces", action: onOpenGallery)
                        .font(.appleText(15))
                        .foregroundStyle(.white.opacity(0.55))
                        .buttonStyle(.plain)
                        .padding(.bottom, 20)
                }
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            breathing = true
            Task {
                try? await Task.sleep(for: .seconds(8))
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 1.4)) {
                        showFirstLaunchHint = true
                    }
                }
                try? await Task.sleep(for: .seconds(6))
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 1.4)) {
                        showFirstLaunchHint = false
                    }
                }
            }
        }
        .onChange(of: selectedVideo) { _, item in
            guard item != nil else { return }
            let scan = store.createProcessingScan(mode: .quick)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                store.updateProgress(for: scan.id, progress: 1)
                onOpenGallery()
            }
        }
        .sheet(isPresented: $showModeSelection) {
            ModeSelectionSheet { mode in
                showModeSelection = false
                onModeSelected(mode)
            }
            .presentationDetents([.fraction(0.52)])
            .presentationDragIndicator(.hidden)
        }
    }
}
