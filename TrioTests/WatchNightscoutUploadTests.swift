import Foundation
import Testing
@testable import Trio

@Suite("Watch Nightscout upload") struct WatchNightscoutUploadTests {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    @Test("Credentials travel to the watch and back") func credentialsRoundTrip() throws {
        let credentials = WatchNightscoutCredentials(url: try #require(URL(string: "https://ns.example.org")), secretHash: "abc")
        var state = WatchState(date: now)
        state.watchNightscout = credentials
        let payload = BaseWatchManager.watchStateToDictionary(from: state)
        let sent = try #require(payload[WatchMessageKeys.watchNightscout] as? [String: String])
        #expect(WatchNightscoutCredentials(dictionary: sent) == credentials)
    }

    @Test("Without credentials the watch is told to forget them") func noCredentials() {
        let payload = BaseWatchManager.watchStateToDictionary(from: WatchState(date: now))
        let sent = payload[WatchMessageKeys.watchNightscout] as? [String: String]
        #expect(sent == [:])
        #expect(WatchNightscoutCredentials(dictionary: [:]) == nil)
    }

    @Test("The upload setting is off unless set") func settingDefault() throws {
        let settings = try JSONDecoder().decode(TrioSettings.self, from: Data("{}".utf8))
        #expect(!settings.uploadWatchReadingsToNightscout)
    }

    private func reading(at date: Date) -> BloodGlucose {
        BloodGlucose(
            sgv: 120,
            direction: .flat,
            date: Decimal(date.timeIntervalSince1970 * 1000),
            dateString: date,
            glucose: 120,
            type: "sgv"
        )
    }

    @Test("The phone leaves out a reading the watch uploaded a few seconds apart") func sameReadingLeftOut() {
        let phone = reading(at: now)
        let left = BaseNightscoutManager.readings([phone], notIn: [now.addingTimeInterval(-3)])
        #expect(left.isEmpty)
    }

    @Test("The next reading, 5 minutes later, still goes up") func nextReadingKept() {
        let next = reading(at: now.addingTimeInterval(5 * 60))
        let left = BaseNightscoutManager.readings([next], notIn: [now])
        #expect(left.map(\.dateString) == [next.dateString])
    }

    @Test("Only the readings Nightscout lacks are kept") func mixedBatch() {
        let batch = (0 ..< 4).map { reading(at: now.addingTimeInterval(Double($0) * 5 * 60)) }
        // the watch uploaded the second and the third, 4 s and 2 s off
        let existing = [now.addingTimeInterval(5 * 60 + 4), now.addingTimeInterval(10 * 60 - 2)]
        let left = BaseNightscoutManager.readings(batch, notIn: existing)
        #expect(left.map(\.dateString) == [batch[0].dateString, batch[3].dateString])
    }

    @Test("With nothing in Nightscout every reading goes up") func emptyNightscout() {
        let batch = (0 ..< 3).map { reading(at: now.addingTimeInterval(Double($0) * 5 * 60)) }
        #expect(BaseNightscoutManager.readings(batch, notIn: []).count == 3)
    }

    @Test("The watch queue is private to one Nightscout endpoint and account")
    func destinationScope() throws {
        let first = try #require(URL(string: "https://first.example.org"))
        let second = try #require(URL(string: "https://second.example.org"))
        let a = WatchNightscoutCredentials(url: first, secretHash: "first-test-hash")
        let rotated = WatchNightscoutCredentials(url: first, secretHash: "new-test-hash")
        let b = WatchNightscoutCredentials(url: second, secretHash: a.secretHash)
        #expect(a.pendingKey != rotated.pendingKey)
        #expect(a.pendingKey != b.pendingKey)
        #expect(a.pendingKey != "WatchNightscoutUploader.pending")
        #expect(!a.pendingKey.contains("example.org"))
        #expect(!a.pendingKey.contains(a.secretHash))
        #expect(WatchNightscoutCredentials(dictionary: a.dictionary)?.pendingKey == a.pendingKey)
    }

    @Test("Revocation invalidates a pending upload and its late callback cannot clear the new one")
    func revokedUpload() throws {
        var transfers = WatchNightscoutTransfers()
        let startup = transfers.generation
        let first = transfers.begin(for: startup)
        let old = try #require(first)
        let duplicate = transfers.begin(for: startup)
        #expect(duplicate == nil)
        transfers.revoke()
        #expect(transfers.active == nil)
        let stale = transfers.begin(for: startup)
        #expect(stale == nil)
        let generation = transfers.generation
        let second = transfers.begin(for: generation)
        let current = try #require(second)
        transfers.finish(old)
        #expect(transfers.active == current)
        transfers.finish(current)
        #expect(transfers.active == nil)
    }
}
