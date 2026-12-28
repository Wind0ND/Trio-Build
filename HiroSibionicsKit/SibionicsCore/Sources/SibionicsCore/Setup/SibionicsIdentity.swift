import Foundation

public struct SibionicsIdentity: Codable, Equatable, Sendable {
    public let serial: String
    public let batch: String
    public let shortCode: String
    public let probeCode: String?
    public let variant: SibionicsVariant

    public init(
        serial: String,
        batch: String,
        shortCode: String,
        probeCode: String?,
        variant: SibionicsVariant
    ) {
        self.serial = serial
        self.batch = batch
        self.shortCode = shortCode
        self.probeCode = probeCode
        self.variant = variant
    }
}
