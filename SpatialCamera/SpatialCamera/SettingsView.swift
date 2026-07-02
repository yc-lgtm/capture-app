import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var defaultMode: CaptureMode = .quick
    @State private var coverageTarget = 0.85
    @State private var keepRawFrames = false
    @State private var frameRate = 30
    @State private var reconstructionQuality = "Standard"
    @State private var lidarAssist = true
    @State private var localProcessingOnly = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    NavigationLink("Sign In") { Text("Sign In").font(.appleText(17)) }
                    LabeledContent("Paired Desktop", value: "paired · MacBook Pro")
                }

                Section("Capture") {
                    Picker("Default Mode", selection: $defaultMode) {
                        Text("Quick").tag(CaptureMode.quick)
                        Text("Pro").tag(CaptureMode.pro)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        LabeledContent("Coverage Target", value: "\(Int(coverageTarget * 100))%")
                        Slider(value: $coverageTarget, in: 0.70...0.95)
                    }

                    Toggle("Keep Raw Frames", isOn: $keepRawFrames)

                    Picker("Frame Rate", selection: $frameRate) {
                        Text("30fps").tag(30)
                        Text("60fps").tag(60)
                    }
                }

                Section("Quality") {
                    Picker("Reconstruction Quality", selection: $reconstructionQuality) {
                        Text("Standard").tag("Standard")
                        Text("High").tag("High")
                    }

                    Toggle("LiDAR Assist", isOn: $lidarAssist)
                }

                Section("Storage") {
                    LabeledContent("Scans", value: "1 scan · 4.2 GB used")
                    Button("Clear Cache", role: .destructive) { }
                }

                Section("Privacy") {
                    Toggle("Local Processing Only", isOn: $localProcessingOnly)
                    NavigationLink("Data & Privacy") {
                        Text("Frames and reconstruction data stay on this device or your paired desktop when local processing is on.")
                            .font(.appleText(15))
                            .foregroundStyle(AppColor.ink)
                            .padding()
                            .navigationTitle("Data & Privacy")
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0 (build 42)")
                    NavigationLink("Acknowledgements") {
                        Text("Built with Apple system frameworks.")
                            .font(.appleText(15))
                            .padding()
                            .navigationTitle("Acknowledgements")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .scrollContentBackground(.visible)
        }
    }
}
