import Foundation
import SwiftUI
import WatchKit

// MARK: - Bolus Input View

struct BolusInputView: View {
    @Binding var navigationPath: NavigationPath
    @State private var steps = 0
    @State private var manuallyEdited = false

    let state: WatchState

    @FocusState private var isCrownFocused: Bool

    private var maxSteps: Int {
        WatchBolusSteps.count(for: state.maxBolus, step: state.bolusIncrement)
    }

    private func setSteps(_ value: Int) {
        guard value != steps else { return }
        manuallyEdited = true
        state.cancelRecommendation()
        steps = max(0, min(maxSteps, value))
        state.markEntryEdited()
    }

    var trioBackgroundColor = LinearGradient(
        gradient: Gradient(colors: [Color.bgDarkBlue, Color.bgDarkerDarkBlue]),
        startPoint: .top,
        endPoint: .bottom
    )

    var body: some View {
        let selected = WatchBolusSteps.units(for: steps, step: state.bolusIncrement)

        // In the "Meal & Bolus" flow the user can dial insulin down to zero (or the
        // recommendation itself is zero). In that case there is nothing to bolus, so
        // offer a plain "Log Carbs" action instead of a dead-end disabled button.
        let isCarbsOnly = state.carbsAmount > 0 && steps == 0
        let actionButtonLabel = isCarbsOnly
            ? String(localized: "No Bolus, Log Carbs", comment: "Button Label to Log Carbs on Watch")
            : String(localized: "Enact Bolus")

        VStack {
            if state.showBolusCalculationProgress {
                ProgressView(String(
                    localized: "Calculating Bolus...",
                    comment: "Progress view text on watch when calculating bolus"
                ))
                Spacer()
            } else {
                if maxSteps <= 0 {
                    VStack(spacing: 8) {
                        Text("Bolus limit cannot be fetched from phone!").font(.headline)
                        Text("Check device settings, connect to phone, and try again.").font(.caption)
                    }
                    .scenePadding()
                } else {
                    if state.carbsAmount > 0 {
                        // Display the current carb amount
                        HStack {
                            Text("Carbs:").bold().font(.subheadline).padding(.leading)
                            Text("\(state.carbsAmount) g").font(.subheadline).foregroundStyle(Color.orange)
                            Spacer()
                        }
                    }

                    Spacer()

                    HStack {
                        // "-" Button
                        Button(action: {
                            setSteps(steps - 1)
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.title3)
                                .tint(Color.insulin)
                        }
                        .buttonStyle(.borderless)
                        .disabled(steps <= 0)

                        Spacer()

                        Text(WatchBolusSteps.label(selected) + " " + String(localized: "U"))
                            .fontWeight(.bold)
                            .font(.system(.title2, design: .rounded))
                            .foregroundColor(steps >= maxSteps ? .loopRed : .primary)
                            .focusable(true)
                            .focused($isCrownFocused)
                            .digitalCrownRotation(
                                Binding<Double>(get: { Double(steps) }, set: { setSteps(Int($0.rounded())) }),
                                from: 0,
                                through: Double(maxSteps),
                                by: 1,
                                sensitivity: .medium,
                                isContinuous: false,
                                isHapticFeedbackEnabled: true
                            )

                        Spacer()

                        // "+" Button
                        Button(action: {
                            setSteps(steps + 1)
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .tint(Color.insulin)
                        }
                        .buttonStyle(.borderless)
                        .disabled(steps >= maxSteps)
                    }.padding(.horizontal)

                    Text("Insulin")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.bottom)

                    Spacer()

                    if steps >= maxSteps {
                        Text("Bolus Limit Reached!")
                            .font(.footnote)
                            .foregroundColor(.loopRed)
                    }

                    Button(actionButtonLabel) {
                        if isCarbsOnly {
                            state.sendCarbsEntry(state.carbsAmount)
                            navigationPath.append(NavigationDestinations.acknowledgmentPending)
                        } else {
                            state.bolusAmount = selected
                            state.confirmationProgress = 0
                            navigationPath.append(
                                NavigationDestinations.bolusConfirm(amount: selected, carbs: state.carbsAmount)
                            )
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.insulin)
                    .disabled(!isCarbsOnly && (steps <= 0 || steps > maxSteps))

                    Text(
                        String(localized: "Recommended:") + " " + WatchBolusSteps.label(state.recommendedBolus) +
                            " " + String(localized: "U")
                    )
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .background(trioBackgroundColor)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Image(systemName: "syringe.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 14, height: 14)
                    .padding()
                    .background(Color.insulin)
                    .foregroundStyle(.white)
                    .clipShape(Circle())
            }
        }
        .onAppear {
            state.markEntryEdited()
            if !manuallyEdited && steps == 0 {
                state.requestBolusRecommendation()
            }
        }
        .onDisappear { state.cancelRecommendation() }
        .onChange(of: state.bolusIncrement) { _, _ in
            state.cancelRecommendation()
            steps = 0
            manuallyEdited = true
        }
        .onChange(of: state.recommendedBolus) { _, value in
            guard !manuallyEdited else { return }
            steps = WatchBolusSteps.count(for: value, step: state.bolusIncrement)
            state.markEntryEdited()
        }
    }
}
