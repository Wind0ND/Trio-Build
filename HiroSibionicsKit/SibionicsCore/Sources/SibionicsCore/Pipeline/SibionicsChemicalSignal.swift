// Hand-written, not generated.
// Source: Common/src/main/java/tk/glucodata/drivers/sibionics/SibionicsAlgorithm.kt
// (the `SibionicsChemicalSignal` and `SibionicsSensorObservation` data classes).
//
// Minimal Swift equivalents of the two same-package value types the generated
// vendor cores use. Kotlin `Int` maps to `Int32` under the translation numeric
// contract; `isUsable` mirrors the Kotlin getter exactly.

struct SibionicsChemicalSignal: Equatable {
    let mmol: Float
    let qualityFlags: Int32
}

struct SibionicsSensorObservation: Equatable {
    let calibratedMmol: Float
    let chemicalMmol: Float
    let sensorStateCompensationMmol: Float
    let qualityFlags: Int32
    let factorySensitivity: Float
    let activeSensitivity: Float
    let sensorAgeMinutes: Int32
    let family: Int32

    var isUsable: Bool {
        calibratedMmol.isFinite && calibratedMmol > 0
            && activeSensitivity.isFinite && activeSensitivity > 0
    }
}
