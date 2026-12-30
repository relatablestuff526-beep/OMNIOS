import Foundation

/// Zero-dependency PKZIP archive builder & reader (STORE method with IEEE CRC-32).
/// Used natively for user ZIP archives and genuine OpenXML (.xlsx) spreadsheet exports.
public enum ArchiveEngine {
    public struct ZipEntry {
        public let name: String
        public let data: Data
        public init(name: String, data: Data) {
            self.name = name
            self.data = data
        }
    }

    public static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for byte in data {
            crc ^= UInt32(byte)
            for _ in 0..<8 {
                if crc & 1 == 1 {
                    crc = (crc >> 1) ^ 0xEDB88320
                } else {
                    crc >>= 1
                }
            }
        }
        return ~crc
    }

    public static func createZip(entries: [ZipEntry]) -> Data {
        var output = Data()
        var centralDirectory = Data()

        for entry in entries {
            let nameData = Data(entry.name.utf8)
            let checksum = crc32(entry.data)
            let size = UInt32(entry.data.count)
            let localOffset = UInt32(output.count)

            // Local file header (30 bytes + name)
            output.appendUInt32LE(0x04034B50) // signature
            output.appendUInt16LE(20)         // version needed
            output.appendUInt16LE(0x0800)     // UTF-8 flag
            output.appendUInt16LE(0)          // method: STORE
            output.appendUInt16LE(0)          // mod time
            output.appendUInt16LE(0)          // mod date
            output.appendUInt32LE(checksum)
            output.appendUInt32LE(size)       // compressed size
            output.appendUInt32LE(size)       // uncompressed size
            output.appendUInt16LE(UInt16(nameData.count))
            output.appendUInt16LE(0)          // extra len
            output.append(nameData)
            output.append(entry.data)

            // Central directory header (46 bytes + name)
            centralDirectory.appendUInt32LE(0x02014B50)
            centralDirectory.appendUInt16LE(20)     // version made by
            centralDirectory.appendUInt16LE(20)     // version needed
            centralDirectory.appendUInt16LE(0x0800) // UTF-8
            centralDirectory.appendUInt16LE(0)      // STORE
            centralDirectory.appendUInt16LE(0)
            centralDirectory.appendUInt16LE(0)
            centralDirectory.appendUInt32LE(checksum)
            centralDirectory.appendUInt32LE(size)
            centralDirectory.appendUInt32LE(size)
            centralDirectory.appendUInt16LE(UInt16(nameData.count))
            centralDirectory.appendUInt16LE(0) // extra len
            centralDirectory.appendUInt16LE(0) // comment len
            centralDirectory.appendUInt16LE(0) // disk number
            centralDirectory.appendUInt16LE(0) // internal attrs
            centralDirectory.appendUInt32LE(0) // external attrs
            centralDirectory.appendUInt32LE(localOffset)
            centralDirectory.append(nameData)
        }

        let cdOffset = UInt32(output.count)
        output.append(centralDirectory)
        let cdSize = UInt32(centralDirectory.count)
        let count = UInt16(entries.count)

        // End of Central Directory Record (22 bytes)
        output.appendUInt32LE(0x06054B50)
        output.appendUInt16LE(0)
        output.appendUInt16LE(0)
        output.appendUInt16LE(count)
        output.appendUInt16LE(count)
        output.appendUInt32LE(cdSize)
        output.appendUInt32LE(cdOffset)
        output.appendUInt16LE(0)

        return output
    }

    /// Reads stored entries from a PKZIP archive built by OMNIOS or compatible tools.
    public static func listEntries(in zipData: Data) -> [(name: String, size: Int, crc: UInt32)] {
        var results: [(String, Int, UInt32)] = []
        var offset = 0
        while offset + 30 <= zipData.count {
            let sig = zipData.readUInt32LE(at: offset)
            guard sig == 0x04034B50 else { break }
            let crc = zipData.readUInt32LE(at: offset + 14)
            let compSize = Int(zipData.readUInt32LE(at: offset + 18))
            let uncompSize = Int(zipData.readUInt32LE(at: offset + 22))
            let nameLen = Int(zipData.readUInt16LE(at: offset + 26))
            let extraLen = Int(zipData.readUInt16LE(at: offset + 28))
            let nameStart = offset + 30
            let nameEnd = nameStart + nameLen
            guard nameEnd <= zipData.count else { break }
            let name = String(data: zipData.subdata(in: nameStart..<nameEnd), encoding: .utf8) ?? "entry"
            results.append((name, uncompSize, crc))
            offset = nameEnd + extraLen + compSize
        }
        return results
    }
}

private extension Data {
    mutating func appendUInt16LE(_ value: UInt16) {
        var le = value.littleEndian
        Swift.withUnsafeBytes(of: &le) { append(contentsOf: $0) }
    }

    mutating func appendUInt32LE(_ value: UInt32) {
        var le = value.littleEndian
        Swift.withUnsafeBytes(of: &le) { append(contentsOf: $0) }
    }

    func readUInt16LE(at offset: Int) -> UInt16 {
        guard offset + 2 <= count else { return 0 }
        return UInt16(self[self.startIndex + offset]) | (UInt16(self[self.startIndex + offset + 1]) << 8)
    }

    func readUInt32LE(at offset: Int) -> UInt32 {
        guard offset + 4 <= count else { return 0 }
        let s = self.startIndex + offset
        return UInt32(self[s]) |
            (UInt32(self[s + 1]) << 8) |
            (UInt32(self[s + 2]) << 16) |
            (UInt32(self[s + 3]) << 24)
    }
}
