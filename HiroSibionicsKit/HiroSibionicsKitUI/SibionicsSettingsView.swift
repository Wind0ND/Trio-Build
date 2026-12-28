import HiroSibionicsKit
import SwiftUI

/// The paired sensor's settings screen.
///
/// Every fact comes from ``SibionicsSettingsViewModel``; this view owns layout
/// and the two confirmations only. A field the kit cannot read is shown as
/// "Not available" and an unconfirmed start as "Unknown" - the screen never
/// fills a gap with a plausible-looking value (R66/R67).
struct SibionicsSettingsView: View {
    @ObservedObject var viewModel: SibionicsSettingsViewModel
    let didFinish: () -> Void

    @State private var showsResetConfirmation = false
    @State private var showsDeleteConfirmation = false
    @State private var showsSensitivityConfirmation = false
    @State private var showsReferenceSheet = false
    @State private var referenceDate = Date()
    @State private var referenceText = ""
    @State private var showsClearReferencesConfirmation = false
    @State private var showingPlacementGuide = false

    var body: some View {
        List {
            sensorSection
            statusSection
            sensitivitySection
            referenceSection
            historySection
            resetSection
            diagnosticsSection
            deleteSection
            Section {
                disclaimer
            }
        }
        .navigationTitle(SibionicsUILocalized.string("settings.title", fallback: "Sensor"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(
                    SibionicsUILocalized.string("settings.done", fallback: "Done"),
                    action: didFinish
                )
            }
        }
        .alert(
            SibionicsUILocalized.string("onboarding.upgrade.title", fallback: "Restore sensor history"),
            isPresented: upgradeNoticeBinding
        ) {
            Button(SibionicsUILocalized.string(
                "onboarding.upgrade.button",
                fallback: "Restore history"
            )) {
                viewModel.acknowledgeUpgradeNotice()
            }
        } message: {
            Text(SibionicsUILocalized.string(
                "onboarding.upgrade.message",
                fallback: "This sensor was paired with the previous SiBionics driver. Its old calibration entries are not kept: they were taken against another pipeline, so readings resume from the sensor's factory pipeline until you add a reference reading. The sensor's stored history is downloaded so readings can continue without a gap; that can take a few minutes."
            ))
        }
        .onAppear { viewModel.refresh() }
        .confirmationDialog(
            resetTitle,
            isPresented: $showsResetConfirmation,
            titleVisibility: .visible
        ) {
            if let action = viewModel.resetAction {
                Button(action.buttonTitle, role: .destructive) {
                    viewModel.performReset()
                }
            }
            Button(
                SibionicsUILocalized.string("onboarding.cancel", fallback: "Cancel"),
                role: .cancel
            ) {}
        } message: {
            Text(resetExplanation)
        }
        .confirmationDialog(
            deleteTitle,
            isPresented: $showsDeleteConfirmation,
            titleVisibility: .visible
        ) {
            if viewModel.canDelete {
                Button(
                    deleteButtonTitle,
                    role: .destructive
                ) {
                    Task { await viewModel.performDelete() }
                }
            }
            Button(
                SibionicsUILocalized.string("onboarding.cancel", fallback: "Cancel"),
                role: .cancel
            ) {}
        } message: {
            Text(deleteExplanation)
        }
        .confirmationDialog(
            sensitivityTitle,
            isPresented: $showsSensitivityConfirmation,
            titleVisibility: .visible
        ) {
            if let editor = viewModel.sensitivityEditor {
                Button(editor.applyTitle) {
                    viewModel.applySensitivityDraft()
                }
            }
            Button(
                SibionicsUILocalized.string("onboarding.cancel", fallback: "Cancel"),
                role: .cancel
            ) {}
        } message: {
            Text(sensitivityExplanation)
        }
        .confirmationDialog(
            SibionicsUILocalized.string(
                "settings.reference.clearTitle",
                fallback: "Remove all references?"
            ),
            isPresented: $showsClearReferencesConfirmation,
            titleVisibility: .visible
        ) {
            Button(
                SibionicsUILocalized.string(
                    "settings.reference.clear",
                    fallback: "Remove all references"
                ),
                role: .destructive
            ) {
                viewModel.clearReferences()
            }
            Button(
                SibionicsUILocalized.string("onboarding.cancel", fallback: "Cancel"),
                role: .cancel
            ) {}
        } message: {
            Text(SibionicsUILocalized.string(
                "settings.reference.clearMessage",
                fallback: "The published value returns to the sensor's factory pipeline."
            ))
        }
        .sheet(isPresented: $showsReferenceSheet) {
            referenceSheet
        }
        .sheet(isPresented: $showingPlacementGuide) {
            SibionicsPlacementGuideView()
        }
        .task {
            // Replay progress is not a status change; keep the history rows
            // fresh while the screen is visible. A deleted sensor has nothing
            // left to refresh.
            while !Task.isCancelled && !viewModel.didDelete {
                viewModel.refresh()
                try? await Task.sleep(nanoseconds: 5_000_000_000)
            }
        }
    }

    // MARK: - Sections

    private var sensorSection: some View {
        Section(SibionicsUILocalized.string("settings.section.sensor", fallback: "Sensor")) {
            ForEach(viewModel.sensorRows) { row in
                valueRow(row)
            }
            Button {
                showingPlacementGuide = true
            } label: {
                Label(
                    SibionicsUILocalized.string(
                        "onboarding.variant.placementGuide",
                        fallback: "Placement Guide"
                    ),
                    systemImage: "book.pages"
                )
            }
        }
    }

    private var statusSection: some View {
        Section(SibionicsUILocalized.string("settings.section.status", fallback: "Status")) {
            ForEach(viewModel.statusRows) { row in
                valueRow(row)
            }
        }
    }

    @ViewBuilder
    private var sensitivitySection: some View {
        if let editor = viewModel.sensitivityEditor {
            Section {
                ForEach(viewModel.sensitivityRows) { row in
                    valueRow(row)
                }
                HStack(alignment: .firstTextBaseline) {
                    Text(SibionicsUILocalized.string(
                        "settings.sensitivity.draft",
                        fallback: "New value"
                    ))
                    .foregroundStyle(.secondary)
                    Spacer()
                    Text(viewModel.sensitivityDraftText)
                        .monospacedDigit()
                }
                Slider(
                    value: sensitivityBinding,
                    in: editor.minimum...editor.maximum,
                    step: editor.step
                ) {
                    Text(SibionicsUILocalized.string(
                        "settings.sensitivity.editor",
                        fallback: "Sensitivity"
                    ))
                } minimumValueLabel: {
                    Text(String(format: "%.2f", editor.minimum))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } maximumValueLabel: {
                    Text(String(format: "%.2f", editor.maximum))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Button {
                    showsSensitivityConfirmation = true
                } label: {
                    Label(editor.changeTitle, systemImage: "slider.horizontal.3")
                }
                if let message = viewModel.sensitivityMessage {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            } header: {
                Text(SibionicsUILocalized.string(
                    "settings.section.sensitivity",
                    fallback: "Sensitivity"
                ))
            } footer: {
                Text(SibionicsUILocalized.string(
                    "settings.sensitivity.footer",
                    fallback: "Sensitivity seeds the vendor core's sensor-signal scaling; the core then keeps its own running estimate, shown above as Active sensitivity. The vendor rounds the seed into steps, so a small change can do nothing. The value read from the sensor label is the accurate one. A reference reading is what corrects the published value to a fingerstick."
                ))
            }
        }
    }

    private var sensitivityBinding: Binding<Float> {
        Binding(
            get: { viewModel.sensitivityDraft },
            set: { viewModel.setSensitivityDraft($0) }
        )
    }

    private var sensitivityTitle: String {
        viewModel.sensitivityEditor?.confirmationTitle
            ?? SibionicsUILocalized.string(
                "settings.sensitivity.confirmationTitle",
                fallback: "Change sensitivity?"
            )
    }

    private var sensitivityExplanation: String {
        viewModel.sensitivityEditor?.confirmationMessage
            ?? SibionicsUILocalized.string(
                "settings.sensitivity.confirmationMessage",
                fallback: "Readings are recalculated from the sensor history stored on this phone using the new value. Change it only when you know the sensor's real sensitivity: a wrong value makes every reading wrong."
            )
    }

    @ViewBuilder
    private var referenceSection: some View {
        if let editor = viewModel.referenceEditor {
            Section {
                ForEach(viewModel.referenceEntries) { entry in
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(String(format: "%.0f mg/dL", Double(entry.referenceMgdl)))
                                .monospacedDigit()
                            Text(referenceDetail(entry))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            viewModel.removeReference(at: entry.date)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(SibionicsUILocalized.string(
                            "settings.reference.remove",
                            fallback: "Remove reference"
                        ))
                    }
                }
                if let offset = viewModel.referenceOffsetText {
                    HStack(alignment: .firstTextBaseline) {
                        Text(SibionicsUILocalized.string(
                            "settings.reference.correction",
                            fallback: "Current correction"
                        ))
                        .foregroundStyle(.secondary)
                        Spacer()
                        Text(offset)
                            .monospacedDigit()
                    }
                }
                Button {
                    referenceDate = editor.suggestedDate
                    referenceText = String(
                        format: "%.0f",
                        Double(editor.suggestedMgdl)
                    )
                    showsReferenceSheet = true
                } label: {
                    Label(
                        SibionicsUILocalized.string(
                            "settings.reference.add",
                            fallback: "Add reference"
                        ),
                        systemImage: "plus.circle"
                    )
                }
                if !viewModel.referenceEntries.isEmpty {
                    Button(role: .destructive) {
                        showsClearReferencesConfirmation = true
                    } label: {
                        Text(SibionicsUILocalized.string(
                            "settings.reference.clear",
                            fallback: "Remove all references"
                        ))
                    }
                }
                if let message = viewModel.referenceMessage {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            } header: {
                Text(SibionicsUILocalized.string(
                    "settings.section.reference",
                    fallback: "Reference readings"
                ))
            } footer: {
                Text(SibionicsUILocalized.string(
                    "settings.reference.footer",
                    fallback: "A reference is a fingerstick or the vendor app's own value. The correction is applied to the sensor's displayed value, which is the stage the vendor app calibrates, and the stored history is replayed through it. With no references the factory value is published unchanged."
                ))
            }
        }
    }

    private func referenceDetail(_ entry: SibionicsSettingsViewModel.ReferenceEntry) -> String {
        let format = SibionicsUILocalized.string(
            "settings.reference.detail",
            fallback: "%@ · sensor %.0f mg/dL"
        )
        return String(
            format: format,
            Self.referenceDateText(entry.date),
            Double(entry.sensorMgdl)
        )
    }

    private static func referenceDateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private var referenceSheet: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(
                        SibionicsUILocalized.string(
                            "settings.reference.date",
                            fallback: "Taken at"
                        ),
                        selection: $referenceDate,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    HStack {
                        Text(SibionicsUILocalized.string(
                            "settings.reference.value",
                            fallback: "Reference mg/dL"
                        ))
                        Spacer()
                        TextField("mg/dL", text: $referenceText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 120)
                    }
                } footer: {
                    Text(SibionicsUILocalized.string(
                        "settings.reference.sheetFooter",
                        fallback: "The sensor value is taken from the reading nearest this time. The correction takes effect from that minute on."
                    ))
                }
            }
            .navigationTitle(SibionicsUILocalized.string(
                "settings.reference.sheetTitle",
                fallback: "Add reference"
            ))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(SibionicsUILocalized.string(
                        "onboarding.cancel",
                        fallback: "Cancel"
                    )) {
                        showsReferenceSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(SibionicsUILocalized.string(
                        "settings.reference.save",
                        fallback: "Save"
                    )) {
                        guard let value = referenceValue else { return }
                        viewModel.addReference(date: referenceDate, mgdl: value)
                        showsReferenceSheet = false
                    }
                    .disabled(referenceValue == nil)
                }
            }
        }
    }

    private var referenceValue: Float? {
        let trimmed = referenceText
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Float(trimmed), value.isFinite else { return nil }
        return value >= 18 && value <= 630 ? value : nil
    }

    @ViewBuilder
    private var historySection: some View {
        if !viewModel.historyRows.isEmpty || viewModel.canRestoreHistory {
            Section {
                ForEach(viewModel.historyRows) { row in
                    valueRow(row)
                }
                if viewModel.canRestoreHistory {
                    Button {
                        viewModel.restoreHistory()
                    } label: {
                        Label(
                            SibionicsUILocalized.string(
                                "settings.history.restore",
                                fallback: "Restore history"
                            ),
                            systemImage: "arrow.clockwise"
                        )
                    }
                }
            } header: {
                Text(SibionicsUILocalized.string("settings.section.history", fallback: "History"))
            } footer: {
                Text(SibionicsUILocalized.string(
                    "settings.history.footer",
                    fallback: "Stored history is replayed without publishing readings. You can close this screen; the restore continues."
                ))
            }
        }
    }

    @ViewBuilder
    private var resetSection: some View {
        if viewModel.isResetSettingsVisible {
            Section {
                Toggle(isOn: automaticResetBinding) {
                    Text(SibionicsUILocalized.string(
                        "settings.reset.automatic",
                        fallback: "Automatic maintenance reset"
                    ))
                }
                if viewModel.isResetReminderDue {
                    Label {
                        Text(SibionicsUILocalized.string(
                            "settings.reset.due",
                            fallback: "The maintenance reset is due."
                        ))
                    } icon: {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .foregroundStyle(.orange)
                    }
                    Button {
                        viewModel.postponeResetReminder()
                    } label: {
                        Text(SibionicsUILocalized.string(
                            "settings.reset.postpone",
                            fallback: "Remind me in 2 hours"
                        ))
                    }
                }
                if let action = viewModel.resetAction {
                    Button(role: .destructive) {
                        showsResetConfirmation = true
                    } label: {
                        Label(action.buttonTitle, systemImage: "arrow.triangle.2.circlepath")
                    }
                    if let lastReset = action.lastResetText {
                        Text(lastReset)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    if let message = viewModel.resetMessage {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
            } header: {
                Text(SibionicsUILocalized.string("settings.section.reset", fallback: "Maintenance reset"))
            } footer: {
                Text(SibionicsUILocalized.string(
                    "settings.reset.footer",
                    fallback: "Off by default. When on, this is the same maintenance reset the vendor app performs: it restarts the sensor's wear cycle, and wearing the sensor past its official lifetime is unofficial and not supported by the manufacturer. The reset is only sent automatically when your glucose is steady and in range; if the wear runs past its expected end the kit shows a warning instead of writing on its own."
                ))
            }
        }
    }

    private var diagnosticsSection: some View {
        Section {
            if viewModel.diagnosticsLines.isEmpty {
                Text(SibionicsUILocalized.string(
                    "settings.diagnostics.empty",
                    fallback: "No diagnostic lines yet."
                ))
                .foregroundStyle(.secondary)
            } else {
                ScrollView(.vertical) {
                    LazyVStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(viewModel.diagnosticsLines.enumerated()), id: \.offset) { _, line in
                            Text(line)
                                .font(.caption2.monospaced())
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .frame(maxHeight: 260)

                ShareLink(item: viewModel.diagnosticsText) {
                    Label(
                        SibionicsUILocalized.string(
                            "settings.diagnostics.share",
                            fallback: "Share diagnostics"
                        ),
                        systemImage: "square.and.arrow.up"
                    )
                }
            }
        } header: {
            Text(SibionicsUILocalized.string("settings.section.diagnostics", fallback: "Diagnostics"))
        } footer: {
            Text(SibionicsUILocalized.string(
                "settings.diagnostics.explainer",
                fallback: "The last 200 log lines. Sensor serials and Bluetooth addresses are replaced by hashed identifiers."
            ))
        }
    }

    // MARK: - Pieces

    @ViewBuilder
    private var deleteSection: some View {
        if viewModel.deleteAction != nil {
            Section {
                Button(role: .destructive) {
                    showsDeleteConfirmation = true
                } label: {
                    Label(deleteButtonTitle, systemImage: "trash")
                }
                .disabled(!viewModel.canDelete)
            } footer: {
                Text(deleteExplanation)
            }
        }
    }

    private func valueRow(_ row: SibionicsSettingsViewModel.SettingsRow) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline) {
                Text(row.title)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(row.value.displayText)
                    .multilineTextAlignment(.trailing)
                    .textSelection(.enabled)
                    .foregroundStyle(isAbsent(row.value) ? .secondary : .primary)
            }
            if let footnote = row.footnote {
                Text(footnote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func isAbsent(_ value: SibionicsSettingsViewModel.SettingsValue) -> Bool {
        value == .unavailable || value == .unknown
    }

    private var resetTitle: String {
        viewModel.resetAction?.confirmationTitle
            ?? SibionicsUILocalized.string("settings.reset.title", fallback: "Reset the sensor?")
    }

    private var automaticResetBinding: Binding<Bool> {
        Binding(
            get: { viewModel.isAutomaticResetEnabled },
            set: { viewModel.setAutomaticResetEnabled($0) }
        )
    }

    private var resetExplanation: String {
        viewModel.resetAction?.explanation
            ?? SibionicsUILocalized.string(
                "settings.reset.explanation",
                fallback: "This is the same maintenance reset the vendor app performs: it restarts the sensor's wear cycle, and wearing the sensor past its official lifetime is unofficial and not supported by the manufacturer."
            )
    }

    private var deleteButtonTitle: String {
        viewModel.deleteAction?.buttonTitle
            ?? SibionicsUILocalized.string("settings.delete.action", fallback: "Delete CGM")
    }

    private var deleteTitle: String {
        viewModel.deleteAction?.confirmationTitle
            ?? SibionicsUILocalized.string("settings.delete.title", fallback: "Delete this sensor?")
    }

    private var deleteExplanation: String {
        viewModel.deleteAction?.explanation
            ?? SibionicsUILocalized.string(
                "settings.delete.explanation",
                fallback: "This removes the sensor from the app and stops its Bluetooth connection. The sensor itself is not reset and keeps running until its wear ends."
            )
    }

    private var disclaimer: some View {
        Text(SibionicsUILocalized.string(
            "onboarding.disclaimer",
            fallback: "HiroSibionicsKit is unofficial and is not affiliated with SiBionics. It makes no accuracy claim. Readings feed an automated insulin delivery system, so keep a working alternative available."
        ))
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private var upgradeNoticeBinding: Binding<Bool> {
        // Only the explicit "Restore history" button acknowledges, exactly as
        // the onboarding screen does.
        Binding(get: { viewModel.needsUpgradeNotice }, set: { _ in })
    }
}
