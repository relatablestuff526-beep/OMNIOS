import SwiftUI
import SceneKit

private struct STLScenePreview: UIViewRepresentable {
    let triangles: [STLTriangle]

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true
        view.scene = buildScene()
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.scene = buildScene()
    }

    private func buildScene() -> SCNScene {
        let scene = SCNScene()
        var vertices: [SCNVector3] = []
        vertices.reserveCapacity(triangles.count * 3)
        for t in triangles.prefix(10_000) {
            vertices.append(SCNVector3(t.v0.0, t.v0.1, t.v0.2))
            vertices.append(SCNVector3(t.v1.0, t.v1.1, t.v1.2))
            vertices.append(SCNVector3(t.v2.0, t.v2.1, t.v2.2))
        }
        guard !vertices.isEmpty else { return scene }
        let indices = (0..<Int32(vertices.count)).map { $0 }
        let src = SCNGeometrySource(vertices: vertices)
        let elem = SCNGeometryElement(indices: indices, primitiveType: .triangles)
        let geo = SCNGeometry(sources: [src], elements: [elem])
        let mat = SCNMaterial()
        mat.diffuse.contents = UIColor(red: 0.08, green: 0.85, blue: 0.59, alpha: 0.92)
        mat.isDoubleSided = true
        geo.materials = [mat]

        let node = SCNNode(geometry: geo)
        let (minB, maxB) = node.boundingBox
        node.pivot = SCNMatrix4MakeTranslation((minB.x + maxB.x)/2, (minB.y + maxB.y)/2, (minB.z + maxB.z)/2)
        scene.rootNode.addChildNode(node)
        return scene
    }
}

public struct CADWorkshopView: View {
    @State private var stlText = STLParser.sampleCubeASCII(edgeMM: 20)
    @State private var densityGCC: Double = 1.24 // PLA
    @State private var costPerKG: Double = 22.0
    @State private var infillRatio: Double = 0.20

    public init() {}

    public var body: some View {
        let parsed = STLParser.parse(Data(stlText.utf8))
        let effectiveVolCM3 = (parsed?.stats.volumeCM3 ?? 0) * (0.35 + 0.65 * infillRatio)
        let massG = effectiveVolCM3 * densityGCC
        let cost = (massG / 1000.0) * costPerKG
        let filamentM = (effectiveVolCM3 / (Double.pi * pow(0.0875, 2))) / 100.0 // 1.75mm filament

        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "CAD & 3D Printing Workshop",
                    subtitle: "Interactive SceneKit STL mesh inspector, volume/area math & filament mass/cost estimator.",
                    icon: "cube.transparent.fill",
                    personality: DivisionSector.scienceMath.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 31"
                )
                if let p = parsed {
                    OMNIOSCard(accent: OMNIOSColors.accent) {
                        VStack(spacing: 8) {
                            STLScenePreview(triangles: p.triangles)
                                .frame(height: 210)
                                .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 12))
                            Text("Orbit mesh with touch gestures · \(p.stats.format) · \(p.stats.triangleCount) tris")
                                .font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                        }
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        OMNIOSMetricTile(label: "Bounding Box", value: String(format: "%.0f×%.0f×%.0f mm", p.stats.sizeX, p.stats.sizeY, p.stats.sizeZ), accent: OMNIOSColors.cyan)
                        OMNIOSMetricTile(label: "Mesh Volume", value: String(format: "%.2f cm³", p.stats.volumeCM3), detail: String(format: "%.0f mm² area", p.stats.surfaceAreaMM2), accent: OMNIOSColors.violet)
                        OMNIOSMetricTile(label: "Filament Mass", value: String(format: "%.1f g", massG), detail: String(format: "~%.2f m (1.75mm)", filamentM), accent: OMNIOSColors.accent)
                        OMNIOSMetricTile(label: "Est. Cost", value: String(format: "$%.2f", cost), accent: OMNIOSColors.amber)
                    }
                }
                OMNIOSCard {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Print Parameters")
                        OMNIOSSliderRow("Infill", value: $infillRatio, in: 0.05...1.0, step: 0.05, format: "%.2f", unit: "")
                        OMNIOSSliderRow("Density (g/cm³)", value: $densityGCC, in: 0.9...1.5, step: 0.01, format: "%.2f", unit: "")
                        OMNIOSSliderRow("Spool $/kg", value: $costPerKG, in: 10...80, step: 1, format: "%.0f", unit: " $")
                        TextField("Paste ASCII STL...", text: $stlText, axis: .vertical).lineLimit(3...6).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
