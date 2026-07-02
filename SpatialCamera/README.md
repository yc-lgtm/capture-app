# SpatialCamera

Native iOS SwiftUI prototype for the spatial camera app.

Open `SpatialCamera.xcodeproj` in Xcode on macOS and run the `SpatialCamera` target on an iPhone or simulator. Camera preview requires camera permission and works best on device.

Apple-native boundaries:

- SwiftUI app structure, sheets, buttons, forms, navigation, context menus, progress, and materials.
- PhotosUI for video import.
- AVFoundation for live camera preview.
- UIKit haptics and deep-link opening where SwiftUI delegates to system APIs.
- SceneKit for the lightweight room viewer.

No web UI, no third-party UI toolkit, and no non-Apple component framework.
