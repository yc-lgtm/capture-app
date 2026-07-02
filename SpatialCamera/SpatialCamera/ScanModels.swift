import Foundation

enum CaptureMode: String, Identifiable {
    case quick = "Quick"
    case pro = "Pro"

    var id: String { rawValue }
}

enum ScanStatus: Equatable {
    case processing
    case ready
}

enum ProcessingStage: String, CaseIterable {
    case recovering = "recovering positions"
    case scene = "generating scene"
    case lighting = "estimating lighting"
}

struct Scan: Identifiable, Equatable {
    let id: UUID
    var roomName: String
    var capturedAt: Date
    var status: ScanStatus
    var progress: Double
    var mode: CaptureMode

    static func new(mode: CaptureMode) -> Scan {
        Scan(
            id: UUID(),
            roomName: "bedroom",
            capturedAt: Date(),
            status: .processing,
            progress: 0,
            mode: mode
        )
    }
}
