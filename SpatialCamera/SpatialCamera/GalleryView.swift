import SwiftUI
import UIKit

struct GalleryView: View {
    @EnvironmentObject private var store: SpatialCameraStore
    var onNewScan: () -> Void
    var onOpenScan: (Scan) -> Void

    @State private var showSettings = false
    @State private var pendingDelete: Scan?

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.paper.ignoresSafeArea()

                if store.scans.isEmpty {
                    VStack(spacing: 22) {
                        Text("no spaces captured yet")
                            .font(.instrument(24))
                            .foregroundStyle(AppColor.ink)

                        Button("Begin Scanning", action: onNewScan)
                            .font(.appleText(17))
                            .foregroundStyle(AppColor.mint)
                            .buttonStyle(.plain)
                    }
                } else {
                    ScrollView(.horizontal) {
                        LazyHStack(spacing: 12) {
                            ForEach(store.scans) { scan in
                                ScanPanel(scan: scan)
                                    .frame(width: UIScreen.main.bounds.width * 0.85)
                                    .containerRelativeFrame(.vertical)
                                    .onTapGesture {
                                        onOpenScan(scan)
                                    }
                                    .contextMenu {
                                        ShareLink(item: URL(string: "spatialcamera://scan/\(scan.id.uuidString)")!) {
                                            Label("Share", systemImage: "square.and.arrow.up")
                                        }

                                        Button {
                                            store.duplicate(scan)
                                        } label: {
                                            Label("Duplicate", systemImage: "doc.on.doc")
                                        }

                                        Button {
                                            openOnDesktop(scan)
                                        } label: {
                                            Label("Open on Desktop", systemImage: "macbook.and.iphone")
                                        }

                                        Button(role: .destructive) {
                                            pendingDelete = scan
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .scrollTargetLayout()
                        .padding(.horizontal, 18)
                        .padding(.vertical, 20)
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .scrollIndicators(.hidden)
                }
            }
            .navigationTitle("My Spaces")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("YC")
                        .font(.appleText(12, weight: .medium))
                        .foregroundStyle(AppColor.ink)
                        .frame(width: 28, height: 28)
                        .background(.thinMaterial, in: Circle())
                        .onLongPressGesture {
                            showSettings = true
                        }
                        .accessibilityLabel("Settings")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onNewScan) {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(AppColor.mint)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .confirmationDialog(
                "Delete this scan?",
                isPresented: Binding(
                    get: { pendingDelete != nil },
                    set: { if !$0 { pendingDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let pendingDelete {
                        store.delete(pendingDelete)
                    }
                    pendingDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    pendingDelete = nil
                }
            }
        }
    }

    private func openOnDesktop(_ scan: Scan) {
        guard let url = URL(string: "spatialcamera-desktop://scan/\(scan.id.uuidString)") else { return }
        UIApplication.shared.open(url)
    }
}

private struct ScanPanel: View {
    var scan: Scan

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoomThumbnail(mode: scan.mode)

            LinearGradient(
                colors: [.clear, .black.opacity(0.55)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 120)
            .frame(maxHeight: .infinity, alignment: .bottom)

            VStack(alignment: .leading, spacing: 4) {
                Text(scan.roomName)
                    .font(.instrument(24))
                    .foregroundStyle(.white)

                Text(relativeCaptureText)
                    .font(.appleText(11))
                    .foregroundStyle(.white.opacity(0.65))
            }
            .padding(18)

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    StatusBadge(
                        text: scan.status == .ready ? "ready" : "processing",
                        color: scan.status == .ready ? AppColor.mint : AppColor.peach
                    )
                    .padding(16)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var relativeCaptureText: String {
        if Calendar.current.isDateInToday(scan.capturedAt) {
            return "captured today"
        }
        return "captured recently"
    }
}

private struct RoomThumbnail: View {
    var mode: CaptureMode

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.19, green: 0.21, blue: 0.23),
                    Color(red: 0.47, green: 0.48, blue: 0.46),
                    Color(red: 0.22, green: 0.18, blue: 0.16)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Rectangle().fill(.white.opacity(0.16))
                    Rectangle().fill(.black.opacity(0.12))
                    Rectangle().fill(.white.opacity(0.10))
                }
                .frame(height: 180)

                Rectangle()
                    .fill(Color(red: 0.38, green: 0.34, blue: 0.30))
            }

            Path { path in
                path.move(to: CGPoint(x: 50, y: 190))
                path.addLine(to: CGPoint(x: 260, y: 118))
                path.addLine(to: CGPoint(x: 360, y: 280))
                path.addLine(to: CGPoint(x: 80, y: 350))
                path.closeSubpath()
            }
            .fill(AppColor.mint.opacity(mode == .pro ? 0.24 : 0.16))
            .blendMode(.screen)
        }
    }
}
