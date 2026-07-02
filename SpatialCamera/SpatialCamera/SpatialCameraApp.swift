import SwiftUI

@main
struct SpatialCameraApp: App {
    @StateObject private var store = SpatialCameraStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
