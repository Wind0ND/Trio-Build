import Foundation

enum HiroAttestationRecovery {
    static func assertion<Value>(attempt: () async throws -> Value, invalidCredential: (Error) -> Bool,
                                 renew: () async throws -> Void) async throws -> Value {
        try await attempt()
    }
}
