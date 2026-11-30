import Testing
@testable import Trio

struct HiroMealReminderPrivacyTests {
    @Test func privateMetadataHasNoTreatmentValues() {
        let privateValues = HiroMealReminderPrivacy.values(carbs: 45, bolusAmount: 2.4, privateDisplay: true)
        #expect(privateValues.carbs == 0 && privateValues.bolusAmount == 0)
        let ordinary = HiroMealReminderPrivacy.values(carbs: 45, bolusAmount: 2.4, privateDisplay: false)
        #expect(ordinary.carbs == 45 && ordinary.bolusAmount == 2.4)
    }
}
