import Foundation

/// Builds one temporary sharing archive; log collection remains in the host writer.
enum HiroLogArchive {
    static func makeFile(write: (URL) async throws -> String) async throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let contents = directory.appendingPathComponent("contents", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: contents, withIntermediateDirectories: true)
            let name = try await write(contents)
            try Task.checkCancellation()
            let folder = directory.appendingPathComponent(name, isDirectory: true)
            try FileManager.default.moveItem(at: contents, to: folder)
            let archive = directory.appendingPathComponent("\(name).zip")
            var coordinationError: NSError?
            var copyError: Error?
            NSFileCoordinator().coordinate(readingItemAt: folder, options: .forUploading, error: &coordinationError) { zipped in
                do {
                    try FileManager.default.copyItem(at: zipped, to: archive)
                } catch {
                    copyError = error
                }
            }
            if let error = coordinationError ?? copyError { throw error }
            try Task.checkCancellation()
            try FileManager.default.removeItem(at: folder)
            return archive
        } catch {
            try? FileManager.default.removeItem(at: directory)
            throw error
        }
    }

    static func discard(_ file: URL) {
        try? FileManager.default.removeItem(at: file.deletingLastPathComponent())
    }
}
