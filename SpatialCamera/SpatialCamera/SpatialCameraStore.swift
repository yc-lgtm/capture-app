import Foundation
import SwiftUI

@MainActor
final class SpatialCameraStore: ObservableObject {
    @Published var scans: [Scan] = []

    func createProcessingScan(mode: CaptureMode) -> Scan {
        let scan = Scan.new(mode: mode)
        scans.insert(scan, at: 0)
        return scan
    }

    func updateProgress(for scanID: UUID, progress: Double) {
        guard let index = scans.firstIndex(where: { $0.id == scanID }) else { return }
        scans[index].progress = min(max(progress, 0), 1)
        if progress >= 1 {
            scans[index].status = .ready
        }
    }

    func scan(with id: UUID) -> Scan? {
        scans.first(where: { $0.id == id })
    }

    func duplicate(_ scan: Scan) {
        var copy = scan
        copy = Scan(id: UUID(), roomName: "\(scan.roomName) copy", capturedAt: Date(), status: scan.status, progress: scan.progress, mode: scan.mode)
        scans.insert(copy, at: 0)
    }

    func delete(_ scan: Scan) {
        scans.removeAll { $0.id == scan.id }
    }
}
