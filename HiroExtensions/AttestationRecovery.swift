import Foundation

enum HiroAttestationRecovery {
    static func assertion<Value>(attempt: () async throws -> Value, invalidCredential: (Error) -> Bool,
                                 renew: () async throws -> Void) async throws -> Value {
        do {
            return try await attempt()
        } catch {
            guard invalidCredential(error) else { throw error }
            try await renew()
            // Outside the catch's do block: a second failure propagates without another renewal.
            return try await attempt()
        }
    }
}
