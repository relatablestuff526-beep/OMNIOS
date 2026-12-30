import Foundation

public struct STLMeshStats {
    public let format: String
    public let triangleCount: Int
    public let minX: Float
    public let maxX: Float
    public let minY: Float
    public let maxY: Float
    public let minZ: Float
    public let maxZ: Float
    public let surfaceAreaMM2: Double
    public let volumeMM3: Double

    public var sizeX: Float { maxX - minX }
    public var sizeY: Float { maxY - minY }
    public var sizeZ: Float { maxZ - minZ }
    public var volumeCM3: Double { abs(volumeMM3) / 1000.0 }
}

public struct STLTriangle {
    public let v0: (Float, Float, Float)
    public let v1: (Float, Float, Float)
    public let v2: (Float, Float, Float)
}

public enum STLParser {
    public static func parse(_ data: Data) -> (stats: STLMeshStats, triangles: [STLTriangle])? {
        guard data.count >= 15 else { return nil }

        // Distinguish binary vs ASCII STL reliably
        if data.count >= 84 {
            let triCount = Int(readUInt32LE(data, offset: 80))
            if 84 + triCount * 50 == data.count && triCount > 0 {
                return parseBinary(data, triangleCount: triCount)
            }
        }
        if let text = String(data: data, encoding: .utf8), text.lowercased().contains("facet") {
            return parseASCII(text)
        }
        return nil
    }

    private static func parseBinary(_ data: Data, triangleCount: Int) -> (STLMeshStats, [STLTriangle]) {
        var tris: [STLTriangle] = []
        tris.reserveCapacity(min(triangleCount, 200_000))
        var offset = 84
        for _ in 0..<triangleCount {
            let v0 = (readFloatLE(data, offset: offset + 12), readFloatLE(data, offset: offset + 16), readFloatLE(data, offset: offset + 20))
            let v1 = (readFloatLE(data, offset: offset + 24), readFloatLE(data, offset: offset + 28), readFloatLE(data, offset: offset + 32))
            let v2 = (readFloatLE(data, offset: offset + 36), readFloatLE(data, offset: offset + 40), readFloatLE(data, offset: offset + 44))
            tris.append(STLTriangle(v0: v0, v1: v1, v2: v2))
            offset += 50
        }
        return (computeStats(format: "Binary STL", triangles: tris), tris)
    }

    private static func parseASCII(_ text: String) -> (STLMeshStats, [STLTriangle])? {
        var verts: [(Float, Float, Float)] = []
        var tris: [STLTriangle] = []
        for rawLine in text.split(whereSeparator: \.isNewline) {
            let parts = rawLine.trimmingCharacters(in: .whitespaces).split(whereSeparator: \.isWhitespace)
            if parts.count >= 4 && parts[0].lowercased() == "vertex",
               let x = Float(parts[1]), let y = Float(parts[2]), let z = Float(parts[3]) {
                verts.append((x, y, z))
                if verts.count == 3 {
                    tris.append(STLTriangle(v0: verts[0], v1: verts[1], v2: verts[2]))
                    verts.removeAll(keepingCapacity: true)
                }
            }
        }
        guard !tris.isEmpty else { return nil }
        return (computeStats(format: "ASCII STL", triangles: tris), tris)
    }

    private static func computeStats(format: String, triangles: [STLTriangle]) -> STLMeshStats {
        var minX: Float = .infinity, maxX: Float = -.infinity
        var minY: Float = .infinity, maxY: Float = -.infinity
        var minZ: Float = .infinity, maxZ: Float = -.infinity
        var area: Double = 0
        var signedVol: Double = 0

        for t in triangles {
            for v in [t.v0, t.v1, t.v2] {
                minX = min(minX, v.0); maxX = max(maxX, v.0)
                minY = min(minY, v.1); maxY = max(maxY, v.1)
                minZ = min(minZ, v.2); maxZ = max(maxZ, v.2)
            }
            let ax = Double(t.v1.0 - t.v0.0), ay = Double(t.v1.1 - t.v0.1), az = Double(t.v1.2 - t.v0.2)
            let bx = Double(t.v2.0 - t.v0.0), by = Double(t.v2.1 - t.v0.1), bz = Double(t.v2.2 - t.v0.2)
            let cx = ay * bz - az * by, cy = az * bx - ax * bz, cz = ax * by - ay * bx
            area += 0.5 * sqrt(cx * cx + cy * cy + cz * cz)

            // Signed tetrahedron volume
            let p0x = Double(t.v0.0), p0y = Double(t.v0.1), p0z = Double(t.v0.2)
            let p1x = Double(t.v1.0), p1y = Double(t.v1.1), p1z = Double(t.v1.2)
            let p2x = Double(t.v2.0), p2y = Double(t.v2.1), p2z = Double(t.v2.2)
            signedVol += (p0x * (p1y * p2z - p1z * p2y) - p0y * (p1x * p2z - p1z * p2x) + p0z * (p1x * p2y - p1y * p2x)) / 6.0
        }

        return STLMeshStats(
            format: format,
            triangleCount: triangles.count,
            minX: minX, maxX: maxX,
            minY: minY, maxY: maxY,
            minZ: minZ, maxZ: maxZ,
            surfaceAreaMM2: area,
            volumeMM3: abs(signedVol)
        )
    }

    /// Generates a real 20mm calibration cube ASCII STL sample for instant inspection.
    public static func sampleCubeASCII(edgeMM: Double = 20.0) -> String {
        let s = edgeMM
        let p: [(Double, Double, Double)] = [
            (0,0,0), (s,0,0), (s,s,0), (0,s,0),
            (0,0,s), (s,0,s), (s,s,s), (0,s,s)
        ]
        let faces: [(Int, Int, Int)] = [
            (0,2,1),(0,3,2), (4,5,6),(4,6,7),
            (0,1,5),(0,5,4), (2,3,7),(2,7,6),
            (0,4,7),(0,7,3), (1,2,6),(1,6,5)
        ]
        var out = "solid omnios_cube_20mm\n"
        for (a, b, c) in faces {
            out += "  facet normal 0 0 0\n    outer loop\n"
            for i in [a, b, c] {
                out += "      vertex \(p[i].0) \(p[i].1) \(p[i].2)\n"
            }
            out += "    endloop\n  endfacet\n"
        }
        out += "endsolid omnios_cube_20mm\n"
        return out
    }

    private static func readUInt32LE(_ data: Data, offset: Int) -> UInt32 {
        let s = data.startIndex + offset
        return UInt32(data[s]) | (UInt32(data[s+1]) << 8) | (UInt32(data[s+2]) << 16) | (UInt32(data[s+3]) << 24)
    }

    private static func readFloatLE(_ data: Data, offset: Int) -> Float {
        Float(bitPattern: readUInt32LE(data, offset: offset))
    }
}
