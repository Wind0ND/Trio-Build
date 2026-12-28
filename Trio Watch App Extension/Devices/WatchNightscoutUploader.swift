import Foundation
import Security

actor WatchNightscoutUploader {
    static let shared = WatchNightscoutUploader()

    private static let timeout: TimeInterval = 8
    private static let sameReading: TimeInterval = 150
    // the phone, when online, uploads the same reading first
    private static let holdFor: TimeInterval = 2 * 60
    private static let keepFor: TimeInterval = 24 * 60 * 60
    private static let batchSize = 100

    private static let revokedKey = "WatchNightscoutUploader.revoked"
    private static let keychainService = "org.nightscout.trio.watch.nightscout"
    private static let keychainAccount = "credentials"

    private var credentials: WatchNightscoutCredentials?
    /// Before the watch's first unlock after a restart the keychain refuses the read; it is tried again at the next
    /// upload instead of leaving the watch without credentials until the phone sends them again.
    private var credentialsRead = false
    // nil identifies startup reads before the first phone state. Every change, including
    // A -> off -> A, invalidates both queued tasks and the current network transfer.
    private var transfers = WatchNightscoutTransfers()
    private var transfer: Task<(Data, URLResponse), Error>?

    private let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = WatchNightscoutUploader.timeout
        configuration.timeoutIntervalForResource = WatchNightscoutUploader.timeout
        configuration.waitsForConnectivity = false
        return URLSession(configuration: configuration)
    }()

    func setCredentials(_ new: WatchNightscoutCredentials?) -> UUID? {
        readCredentialsIfNeeded()
        guard !credentialsRead || new != credentials else { return transfers.generation }
        UserDefaults.standard.set(true, forKey: Self.revokedKey)
        transfers.revoke()
        transfer?.cancel()
        transfer = nil
        if let credentials {
            UserDefaults.standard.removeObject(forKey: credentials.pendingKey)
        }
        credentialsRead = true
        credentials = new
        Self.saveCredentials(new)
        WatchLogger.shared.info(
            .data,
            new == nil ? "Nightscout: the watch doesn't upload its readings" :
                "Nightscout: the watch uploads its readings while the phone's have stopped"
        )
        return transfers.generation
    }

    func upload(adding readings: [BloodGlucose], now: Date = Date(), generation expected: UUID?) async {
        readCredentialsIfNeeded()
        guard transfers.generation == expected, let credentials else { return }
        let key = credentials.pendingKey
        let pending = Self.merged(Self.loadPending(key), readings, now: now)
        Self.savePending(pending, key: key)
        let due = pending.filter { now.timeIntervalSince($0.dateString) >= Self.holdFor }.prefix(Self.batchSize)
        guard let first = due.first, let last = due.last, let token = transfers.begin(for: expected) else { return }
        defer { transfers.finish(token) }

        do {
            let existing = try await fetchEntryDates(
                from: first.dateString.addingTimeInterval(-Self.sameReading),
                to: last.dateString.addingTimeInterval(Self.sameReading),
                credentials: credentials
            )
            guard transfers.active == token else { return }
            let batch = due.filter { reading in
                !existing.contains { abs($0.timeIntervalSince(reading.dateString)) < Self.sameReading }
            }
            if !batch.isEmpty {
                try await post(batch, credentials: credentials)
            }
            guard transfers.active == token else { return }
            let done = Set(due.map(\.dateString))
            let left = Self.loadPending(key).filter { !done.contains($0.dateString) }
            Self.savePending(left, key: key)
            WatchLogger.shared.info(
                .data,
                "Nightscout: \(batch.count) watch reading(s) uploaded, \(due.count - batch.count) already there, \(left.count) waiting"
            )
        } catch {
            guard transfers.active == token else { return }
            WatchLogger.shared.warning(
                .data,
                "Nightscout: \(pending.count) watch reading(s) waiting",
                error: Self.redacted(error)
            )
        }
    }

    private func fetchEntryDates(from: Date, to: Date, credentials: WatchNightscoutCredentials) async throws -> [Date] {
        var components = Self.components(credentials, path: "/api/v1/entries/sgv.json")
        components.queryItems = [
            URLQueryItem(name: "count", value: "1000"),
            URLQueryItem(name: "find[date][$gte]", value: String(Int64(from.timeIntervalSince1970 * 1000))),
            URLQueryItem(name: "find[date][$lte]", value: String(Int64(to.timeIntervalSince1970 * 1000)))
        ]
        guard let url = components.url else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.addValue(credentials.secretHash, forHTTPHeaderField: "api-secret")
        let data = try await send(request)
        let entries = (try JSONSerialization.jsonObject(with: data) as? [[String: Any]]) ?? []
        return entries.compactMap { entry -> Date? in
            if let date = entry["date"] as? NSNumber { return Date(timeIntervalSince1970: date.doubleValue / 1000) }
            guard let string = entry["dateString"] as? String else { return nil }
            return Formatter.iso8601withFractionalSeconds.date(from: string) ?? Formatter.iso8601.date(from: string)
        }
    }

    private func post(_ readings: [BloodGlucose], credentials: WatchNightscoutCredentials) async throws {
        guard let url = Self.components(credentials, path: "/api/v1/entries.json").url else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue(credentials.secretHash, forHTTPHeaderField: "api-secret")
        request.httpBody = try JSONCoding.encoder.encode(readings)
        _ = try await send(request)
    }

    private func send(_ request: URLRequest) async throws -> Data {
        guard let token = transfers.active else { throw CancellationError() }
        let task = Task { [session] in
            try Task.checkCancellation()
            return try await session.data(for: request)
        }
        transfer = task
        defer {
            if transfers.active == token { transfer = nil }
        }
        let (data, response) = try await task.value
        guard transfers.active == token else { throw CancellationError() }
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200 ..< 300).contains(http.statusCode) else { throw UploadError.status(http.statusCode) }
        return data
    }

    private static func components(_ credentials: WatchNightscoutCredentials, path: String) -> URLComponents {
        var components = URLComponents()
        components.scheme = credentials.url.scheme
        components.host = credentials.url.host
        components.port = credentials.url.port
        components.path = path
        return components
    }

    private enum UploadError: LocalizedError, CustomNSError {
        case status(Int)

        var errorCode: Int {
            switch self {
            case let .status(code): return code
            }
        }

        var errorDescription: String? {
            "Nightscout answered \(errorCode)"
        }
    }

    // without the URL
    private static func redacted(_ error: Error) -> Error {
        (error as? URLError).map { URLError($0.code) } ?? error
    }

    private static func merged(_ pending: [BloodGlucose], _ new: [BloodGlucose], now: Date) -> [BloodGlucose] {
        let known = Set(pending.map(\.dateString))
        return (pending + new.filter { !known.contains($0.dateString) })
            .filter { now.timeIntervalSince($0.dateString) < keepFor }
            .sorted { $0.dateString < $1.dateString }
    }

    private static func loadPending(_ pendingKey: String) -> [BloodGlucose] {
        UserDefaults.standard.data(forKey: pendingKey)
            .flatMap { try? JSONCoding.decoder.decode([BloodGlucose].self, from: $0) } ?? []
    }

    private static func savePending(_ readings: [BloodGlucose], key pendingKey: String) {
        guard !readings.isEmpty, let data = try? JSONCoding.encoder.encode(readings) else {
            UserDefaults.standard.removeObject(forKey: pendingKey)
            return
        }
        UserDefaults.standard.set(data, forKey: pendingKey)
    }

    private static var query: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
    }

    private func readCredentialsIfNeeded() {
        guard !credentialsRead else { return }
        // A delete can fail before first unlock. Never resurrect the previous account.
        guard !UserDefaults.standard.bool(forKey: Self.revokedKey) else {
            credentialsRead = true
            return
        }
        switch Self.loadCredentials() {
        case let .read(saved):
            credentials = saved
            credentialsRead = true
        case .locked:
            WatchLogger.shared.info(.data, "Nightscout: the keychain is locked until the watch's first unlock, tried again later")
        }
    }

    private enum KeychainRead {
        case read(WatchNightscoutCredentials?)
        /// The watch hasn't been unlocked since it started.
        case locked
    }

    private static func loadCredentials() -> KeychainRead {
        var request = query
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &item)
        if status == errSecInteractionNotAllowed { return .locked }
        guard status == errSecSuccess, let data = item as? Data else { return .read(nil) }
        return .read(try? JSONDecoder().decode(WatchNightscoutCredentials.self, from: data))
    }

    private static func saveCredentials(_ credentials: WatchNightscoutCredentials?) {
        SecItemDelete(query as CFDictionary)
        guard let credentials, let data = try? JSONEncoder().encode(credentials) else { return }
        var item = query
        item[kSecValueData as String] = data
        // read during background sensor wakes, also while locked
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(item as CFDictionary, nil)
        if status == errSecSuccess {
            UserDefaults.standard.removeObject(forKey: Self.revokedKey)
        } else {
            // kept in memory for now; without the saved copy the watch waits for the phone after its next restart
            WatchLogger.shared.warning(.data, "Nightscout: the watch couldn't save its credentials (keychain status \(status))")
        }
    }
}
