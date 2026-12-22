import Foundation

/// Builds one temporary sharing archive; log collection remains in the host writer.
enum HiroLogArchive {
    static func sanitizeArchiveName(_ raw: String) -> String {
        let forbidden = CharacterSet(charactersIn: "/\\:\0")
        let replaced = raw.unicodeScalars
            .map { forbidden.contains($0) ? "-" : String($0) }
            .joined()
            .trimmingCharacters(in: .whitespacesAndNewlines)
        var cleaned = replaced
        while cleaned.hasPrefix(".") {
            cleaned.removeFirst()
        }
        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "Trio-Logs" : cleaned
    }

    static func makeFile(write: (URL) async throws -> String) async throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let contents = directory.appendingPathComponent("contents", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: contents, withIntermediateDirectories: true)
            let rawName = try await write(contents)
            let name = sanitizeArchiveName(rawName)
            try Task.checkCancellation()
            let folder = directory.appendingPathComponent(name, isDirectory: true)
            try FileManager.default.moveItem(at: contents, to: folder)
            let archive = directory.appendingPathComponent("\(name).zip")
            try await coordinateZipArchive(from: folder, to: archive)
            try Task.checkCancellation()
            try FileManager.default.removeItem(at: folder)
            return archive
        } catch {
            try? FileManager.default.removeItem(at: directory)
            throw error
        }
    }

    private static func coordinateZipArchive(from folder: URL, to archive: URL) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            DispatchQueue.global(qos: .utility).async {
                var coordinationError: NSError?
                var copyError: Error?
                NSFileCoordinator().coordinate(readingItemAt: folder, options: .forUploading, error: &coordinationError) { zipped in
                    do {
                        try FileManager.default.copyItem(at: zipped, to: archive)
                    } catch {
                        copyError = error
                    }
                }
                if let error = coordinationError ?? copyError {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    static func discard(_ file: URL) {
        try? FileManager.default.removeItem(at: file.deletingLastPathComponent())
    }
}
