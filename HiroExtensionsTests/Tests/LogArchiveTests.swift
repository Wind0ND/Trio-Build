import Foundation
import Testing
@testable import HiroExtensionPolicy

@Suite("hiro shared log archive") struct LogArchiveTests {
    private enum FixtureError: Error { case writer }

    @Test("one ZIP contains all written files with their exact contents") func combinedArchive() async throws {
        let archive = try await HiroLogArchive.makeFile { directory in
            try Data("diagnostic fixture".utf8).write(to: directory.appendingPathComponent("diagnostics.txt"))
            try Data("pump fixture".utf8).write(to: directory.appendingPathComponent("pump.txt"))
            return "Trio Support Logs fixture"
        }
        defer { HiroLogArchive.discard(archive) }
        #expect(archive.lastPathComponent == "Trio Support Logs fixture.zip")
        let bytes = try Data(contentsOf: archive, options: .mappedIfSafe)
        try #require(Array(bytes.prefix(4)) == [0x50, 0x4B, 0x03, 0x04])
        for (name, expected) in [("diagnostics.txt", "diagnostic fixture"), ("pump.txt", "pump fixture")] {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
            process.arguments = ["-p", archive.path, "*/\(name)"]
            let output = Pipe()
            process.standardOutput = output
            try process.run()
            let data = output.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            #expect(process.terminationStatus == 0)
            #expect(String(decoding: data, as: UTF8.self) == expected)
        }
    }

    @Test("writer failure removes its partial export and propagates the error") func failedWriter() async throws {
        var folder: URL?
        await #expect(throws: FixtureError.writer) {
            _ = try await HiroLogArchive.makeFile { directory in
                folder = directory.deletingLastPathComponent()
                try Data("partial".utf8).write(to: directory.appendingPathComponent("partial.txt"))
                throw FixtureError.writer
            }
        }
        let root = try #require(folder)
        #expect(!FileManager.default.fileExists(atPath: root.path))
    }
}
