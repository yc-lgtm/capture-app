import SwiftUI

enum AppScreen: Equatable {
    case launch
    case quickCapture
    case proCapture
    case processing(UUID)
    case gallery
    case detail(UUID)
}

struct RootView: View {
    @EnvironmentObject private var store: SpatialCameraStore
    @State private var screen: AppScreen = .launch

    var body: some View {
        ZStack {
            switch screen {
            case .launch:
                LaunchEmptyView(
                    onBeginScanning: { screen = .launch },
                    onModeSelected: { mode in
                        withAnimation(.quietSpring) {
                            screen = mode == .quick ? .quickCapture : .proCapture
                        }
                    },
                    onOpenGallery: {
                        withAnimation(.quietSpring) {
                            screen = .gallery
                        }
                    }
                )
                .transition(.opacity)

            case .quickCapture:
                QuickCaptureView(
                    onCancel: { withAnimation(.quietSpring) { screen = .launch } },
                    onFinish: { finishCapture(mode: .quick) }
                )
                .transition(.opacity)

            case .proCapture:
                ProCaptureView(
                    onCancel: { withAnimation(.quietSpring) { screen = .launch } },
                    onFinish: { finishCapture(mode: .pro) }
                )
                .transition(.opacity)

            case .processing(let id):
                ProcessingView(scanID: id) {
                    withAnimation(.quietSpring) {
                        screen = .gallery
                    }
                }
                .transition(.opacity)

            case .gallery:
                GalleryView(
                    onNewScan: { withAnimation(.quietSpring) { screen = .launch } },
                    onOpenScan: { scan in
                        withAnimation(.quietSpring) {
                            screen = .detail(scan.id)
                        }
                    }
                )
                .transition(.opacity)

            case .detail(let id):
                ScanDetailView(
                    scanID: id,
                    onClose: { withAnimation(.quietSpring) { screen = .gallery } }
                )
                .transition(.opacity)
            }
        }
    }

    private func finishCapture(mode: CaptureMode) {
        let scan = store.createProcessingScan(mode: mode)
        withAnimation(.quietSpring) {
            screen = .processing(scan.id)
        }
    }
}
