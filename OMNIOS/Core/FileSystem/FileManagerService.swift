import Foundation

public struct LocalFileEntry: Identifiable, Hashable {
    public let id: String
    public let url: URL
    public let name: String
    public let isDirectory: Bool
    public let sizeBytes: Int64
    public let modifiedAt: Date
    public let fileExtension: String

    public init(url: URL, isDirectory: Bool, sizeBytes: Int64, modifiedAt: Date) {
        self.id = url.path
        self.url = url
        self.name = url.lastPathComponent
        self.isDirectory = isDirectory
        self.sizeBytes = sizeBytes
        self.modifiedAt = modifiedAt
        self.fileExtension = url.pathExtension.uppercased()
    }

    public var formattedSize: String {
        isDirectory ? "Folder" : ByteCountFormatter.string(fromByteCount: sizeBytes, countStyle: .file)
    }
}

public enum FileManagerService {
    public static var documentsRoot: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    public static var vaultDirectory: URL {
        ensureSubdirectory("OMNIOSVault")
    }

    public static var exportsDirectory: URL {
        ensureSubdirectory("OMNIOSExports")
    }

    public static var audioDirectory: URL {
        ensureSubdirectory("OMNIOSAudio")
    }

    public static func ensureSubdirectory(_ name: String, parent: URL? = nil) -> URL {
        let base = parent ?? documentsRoot
        let target = base.appendingPathComponent(sanitizeFilename(name), isDirectory: true)
        if !FileManager.default.fileExists(atPath: target.path) {
            try? FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        }
        return target
    }

    public static func sanitizeFilename(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let stripped = trimmed
            .replacingOccurrences(of: "..", with: "")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "\\", with: "_")
            .replacingOccurrences(of: ":", with: "_")
        return stripped.isEmpty ? "untitled" : stripped
    }

    public static func listContents(of directory: URL) -> [LocalFileEntry] {
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey]
        guard let urls = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]) else {
            return []
        }
        return urls.compactMap { url in
            let vals = try? url.resourceValues(forKeys: Set(keys))
            return LocalFileEntry(
                url: url,
                isDirectory: vals?.isDirectory ?? false,
                sizeBytes: Int64(vals?.fileSize ?? 0),
                modifiedAt: vals?.contentModificationDate ?? Date()
            )
        }
        .sorted {
            if $0.isDirectory != $1.isDirectory { return $0.isDirectory }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    public static func createFolder(name: String, in parent: URL) throws -> URL {
        let target = parent.appendingPathComponent(sanitizeFilename(name), isDirectory: true)
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        return target
    }

    public static func writeData(_ data: Data, named filename: String, in directory: URL? = nil) throws -> URL {
        let dir = directory ?? exportsDirectory
        let target = dir.appendingPathComponent(sanitizeFilename(filename))
        try data.write(to: target, options: .atomic)
        return target
    }

    public static func deleteItem(at url: URL) throws {
        try FileManager.default.removeItem(at: url)
    }

    public static func sha256(of url: URL) throws -> String {
        let data = try Data(contentsOf: url, options: .mappedIfSafe)
        return CryptoEngine.hashHex(data, algorithm: .sha256)
    }

    public static func compareFiles(_ a: URL, _ b: URL) throws -> (identical: Bool, sizeA: Int, sizeB: Int, hashA: String, hashB: String) {
        let dataA = try Data(contentsOf: a, options: .mappedIfSafe)
        let dataB = try Data(contentsOf: b, options: .mappedIfSafe)
        let hashA = CryptoEngine.hashHex(dataA)
        let hashB = CryptoEngine.hashHex(dataB)
        return (dataA == dataB, dataA.count, dataB.count, hashA, hashB)
    }

    public static func appSandboxUsageBytes() -> Int64 {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: documentsRoot, includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles]) else {
            return 0
        }
        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            if let size = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                total += Int64(size)
            }
        }
        return total
    }
}
