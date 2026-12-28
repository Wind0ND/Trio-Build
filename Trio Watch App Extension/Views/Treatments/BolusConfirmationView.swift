import Foundation
import SwiftUI
import WatchKit

struct BolusConfirmationView: View {
    @Binding var navigationPath: NavigationPath
    let state: WatchState
    let bolusAmount: Decimal
    let carbsAmount: Int
    @Binding var confirmationProgress: Double

    @FocusState private var isCrownFocused: Bool

    var trioBackgroundColor = LinearGradient(
        gradient: Gradient(colors: [Color.bgDarkBlue, Color.bgDarkerDarkBlue]),
        startPoint: .top,
        endPoint: .bottom
    )

    var body: some View {
        VStack(spacing: 10) {
            Spacer()

            VStack {
                if carbsAmount > 0 {
                    HStack {
                        Text("Carbs:")
                        Spacer()
                        Text("\(carbsAmount) g")
                            .bold()
                            .foregroundStyle(.orange)
                    }.padding(.horizontal)
                }

                HStack {
                    Text("Bolus")
                    Spacer()
                    Text(WatchBolusSteps.label(bolusAmount) + " " + String(localized: "U"))
                        .bold()
                        .foregroundStyle(Color.insulin)
                }.padding(.horizontal)
            }

            ProgressView(value: confirmationProgress, total: 1.0)
                .tint(confirmationProgress >= 1.0 ? .loopGreen : .gray)
                .padding(.horizontal)

            Text("To confirm, dial crown.").font(.footnote)

            Spacer()

            Button("Cancel") {
                state.clearEntry()
                navigationPath.removeLast(navigationPath.count)
            }
            .buttonStyle(.bordered)
        }
        .focusable(true)
        .focused($isCrownFocused)
        .digitalCrownRotation(
            $confirmationProgress,
            from: 0.0,
            through: 1.0,
            by: state.confirmBolusFaster ? 0.5 : 0.05,
            sensitivity: .medium,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .onAppear {
            isCrownFocused = true
        }
        .onChange(of: confirmationProgress) { _, newValue in
            if newValue >= 1.0 {
                guard state.bolusAmount == bolusAmount, state.carbsAmount == carbsAmount, bolusAmount > 0 else { return }
                WKInterfaceDevice.current().play(.success)
                state.sendConfirmedEntry(bolusAmount: bolusAmount, confirmedCarbs: carbsAmount)
                navigationPath.append(NavigationDestinations.acknowledgmentPending)
            } else if newValue > 0 {
                WKInterfaceDevice.current().play(.click)
            }
        }
        .navigationTitle("Confirm")
        .background(trioBackgroundColor)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Image(
                    systemName: Self.crownHintSymbolName(
                        wristLocation: WKInterfaceDevice.current().wristLocation,
                        crownOrientation: WKInterfaceDevice.current().crownOrientation
                    )
                )
                .symbolRenderingMode(.palette)
                .foregroundStyle(Color.insulin, Color.primary)
                .symbolEffect(
                    .variableColor.reversing,
                    options: .speed(100).repeating
                )
            }
        }
    }
}

extension BolusConfirmationView {
    /// SF Symbol shown in the toolbar to hint which way to turn the Digital Crown to confirm the bolus.
    ///
    /// watchOS measures crown turns relative to the screen, so the turn that fills the confirmation bar depends only on
    /// which side of the screen the crown is on, not on the wrist. Both settings are taken so tests can check every
    /// combination of how the watch is worn.
    static func crownHintSymbolName(
        wristLocation _: WKInterfaceDeviceWristLocation,
        crownOrientation: WKInterfaceDeviceCrownOrientation
    ) -> String {
        crownOrientation == .right ? "digitalcrown.arrow.clockwise.fill" : "digitalcrown.arrow.counterclockwise.fill"
    }
}
