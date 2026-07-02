import SceneKit
import SwiftUI

struct ScanDetailView: View {
    @EnvironmentObject private var store: SpatialCameraStore
    var scanID: UUID
    var onClose: () -> Void

    @State private var showActions = false
    @State private var showObjectLabel = false

    var body: some View {
        ZStack {
            RoomSceneView(showObjectLabel: $showObjectLabel)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: onClose) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .frame(width: 36, height: 36)
                            .background(.regularMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                Spacer()
            }

            if showObjectLabel {
                FrostedPill(cornerRadius: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(AppColor.mint)
                                .frame(width: 6, height: 6)
                            Text("stool · 71%")
                                .font(.appleText(13))
                                .foregroundStyle(AppColor.ink)
                        }

                        Button("Open on Desktop to edit") {
                            openOnDesktop()
                        }
                        .font(.appleText(11))
                        .foregroundStyle(AppColor.quietText)
                        .buttonStyle(.plain)
                    }
                }
                .position(x: 150, y: 260)
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }

            VStack {
                Spacer()

                if showActions {
                    FrostedPill(cornerRadius: 22) {
                        HStack(spacing: 24) {
                            Button("Walkthrough") { }
                            Button("Share") { }
                            Button("Open on Desktop") {
                                openOnDesktop()
                            }
                        }
                        .font(.appleText(13))
                        .foregroundStyle(AppColor.ink)
                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, 28)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    Text("···")
                        .font(.appleText(18))
                        .foregroundStyle(.white.opacity(0.30))
                        .padding(.bottom, 32)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.softFade) {
                showActions.toggle()
            }
        }
    }

    private func openOnDesktop() {
        guard let url = URL(string: "spatialcamera-desktop://scan/\(scanID.uuidString)") else { return }
        UIApplication.shared.open(url)
    }
}

struct RoomSceneView: UIViewRepresentable {
    @Binding var showObjectLabel: Bool

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = makeScene()
        view.backgroundColor = UIColor.black
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true
        view.antialiasingMode = .multisampling4X

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.didTapScene(_:)))
        view.addGestureRecognizer(tap)
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) { }

    func makeCoordinator() -> Coordinator {
        Coordinator(showObjectLabel: $showObjectLabel)
    }

    private func makeScene() -> SCNScene {
        let scene = SCNScene()

        let camera = SCNCamera()
        camera.fieldOfView = 55
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 1.7, 4.2)
        cameraNode.eulerAngles = SCNVector3(-0.26, 0, 0)
        scene.rootNode.addChildNode(cameraNode)

        let floor = SCNFloor()
        floor.reflectivity = 0.02
        floor.firstMaterial?.diffuse.contents = UIColor(red: 0.38, green: 0.35, blue: 0.31, alpha: 1)
        let floorNode = SCNNode(geometry: floor)
        scene.rootNode.addChildNode(floorNode)

        addWall(to: scene, position: SCNVector3(0, 1.5, -2.2), rotation: SCNVector3(0, 0, 0), color: UIColor(red: 0.70, green: 0.70, blue: 0.66, alpha: 1))
        addWall(to: scene, position: SCNVector3(-2.2, 1.5, 0), rotation: SCNVector3(0, Float.pi / 2, 0), color: UIColor(red: 0.58, green: 0.59, blue: 0.56, alpha: 1))
        addWall(to: scene, position: SCNVector3(2.2, 1.5, 0), rotation: SCNVector3(0, -Float.pi / 2, 0), color: UIColor(red: 0.52, green: 0.50, blue: 0.47, alpha: 1))

        let table = SCNBox(width: 1.2, height: 0.12, length: 0.7, chamferRadius: 0.025)
        table.firstMaterial?.diffuse.contents = UIColor(red: 0.32, green: 0.24, blue: 0.18, alpha: 1)
        let tableNode = SCNNode(geometry: table)
        tableNode.name = "stool"
        tableNode.position = SCNVector3(-0.45, 0.64, -0.55)
        scene.rootNode.addChildNode(tableNode)

        let light = SCNLight()
        light.type = .omni
        light.intensity = 650
        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(0, 2.6, 1.4)
        scene.rootNode.addChildNode(lightNode)

        return scene
    }

    private func addWall(to scene: SCNScene, position: SCNVector3, rotation: SCNVector3, color: UIColor) {
        let plane = SCNPlane(width: 4.4, height: 3.0)
        plane.firstMaterial?.diffuse.contents = color
        let node = SCNNode(geometry: plane)
        node.position = position
        node.eulerAngles = rotation
        scene.rootNode.addChildNode(node)
    }

    final class Coordinator: NSObject {
        @Binding var showObjectLabel: Bool

        init(showObjectLabel: Binding<Bool>) {
            _showObjectLabel = showObjectLabel
        }

        @objc func didTapScene(_ recognizer: UITapGestureRecognizer) {
            guard let view = recognizer.view as? SCNView else { return }
            let location = recognizer.location(in: view)
            let hits = view.hitTest(location)
            withAnimation(.softFade) {
                showObjectLabel = hits.contains { $0.node.name == "stool" || $0.node.parent?.name == "stool" }
            }
        }
    }
}
