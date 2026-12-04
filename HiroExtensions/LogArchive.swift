import Foundation

/// Builds one temporary sharing archive; log collection remains in the host writer.
enum HiroLogArchive {
    static func makeFile(write: (URL) async throws -> String) async throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let contents = directory.appendingPathComponent("contents", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: contents, withIntermediateDirectories: true)
            _ = try await write(contents)
            return contents
        } catch {
            try? FileManager.default.removeItem(at: directory)
            throw error
        }
    }

    static func discard(_ file: URL) {
        try? FileManager.default.removeItem(at: file.deletingLastPathComponent())
    }
}
