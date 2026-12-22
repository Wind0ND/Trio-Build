import SwiftUI

struct HiroLogExportSettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(AppState.self) private var appState
    let logExport: LogExport?
    @Environment(\.scenePhase) private var scenePhase
    private let kinds: [LogExport.Kind] = [.diagnostics, .all, .pump, .cgm]
    @State private var selected: Set<LogExport.Kind> = [.diagnostics, .all]
    @State private var days = 1
    @State private var latest: Date
    @State private var start: Date
    @State private var end: Date
    @State private var isPreparing = false
    @State private var exportTask: Task<Void, Never>?
    @State private var file: URL?
    @State private var sharedFile: ExportFile?
    @State private var showError = false

    init(logExport: LogExport?) {
        self.logExport = logExport
        let now = Date()
        _latest = State(initialValue: now)
        _start = State(initialValue: now.addingTimeInterval(-24 * 60 * 60))
        _end = State(initialValue: now)
    }

    var body: some View {
        Form {
            Section {
                ForEach(kinds, id: \.self) { kind in
                    Toggle(isOn: Binding(get: { selected.contains(kind) }, set: { enabled in
                        if enabled { selected.insert(kind) } else { selected.remove(kind) }
                    })) {
                        Text(label(kind))
                    }
                }
            } header: {
                Text("Export contents")
            } footer: {
                Text("Trio logs include app, algorithm, pump and glucose logs. Separate pump and glucose files are optional.")
            }
            .disabled(isPreparing)
            Section {
                Picker("Time range", selection: $days) {
                    Text("Last 24 Hours").tag(1)
                    Text("Last 3 Days").tag(3)
                    Text("Last 7 Days").tag(7)
                    Text("Custom range").tag(0)
                }
                if days == 0 {
                    DatePicker("Start time", selection: $start, in: earliest ... latest)
                    DatePicker("End time", selection: $end, in: earliest ... latest)
                    if start >= end {
                        Text("End time must be after start time.").foregroundStyle(.red)
                    }
                }
            } footer: {
                Text("All selected files use the same time range, up to the last seven days. Only data still stored on this phone is available.")
            }
            .disabled(isPreparing)
            Section {
                Button(action: share) {
                    HStack {
                        Text("Export ZIP")
                        Spacer()
                        if isPreparing { ProgressView() }
                    }
                }
                .disabled(isPreparing || selected.isEmpty || logExport == nil || (days == 0 && start >= end))
            }
        }
        .scrollContentBackground(.hidden)
        .background(appState.trioBackgroundColor(for: colorScheme))
        .navigationTitle("Export Diagnostics")
        .sheet(item: $sharedFile, onDismiss: discardFile) { shared in
            ShareSheet(activityItems: [shared.url]).onAppear { isPreparing = false }
        }
        .alert("Could not prepare logs", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        }
        .onDisappear {
            if sharedFile == nil {
                exportTask?.cancel()
                if file != nil { discardFile() }
            }
        }
        .onChange(of: days) { _, value in
            if value == 0 { refreshWindowBounds() }
        }
        .onChange(of: scenePhase) { _, value in
            if value == .active, days == 0 { refreshWindowBounds() }
        }
    }

    private var earliest: Date { latest.addingTimeInterval(-7 * 24 * 60 * 60) }

    private func refreshWindowBounds() {
        let previousLatest = latest
        latest = Date()
        start = max(start, earliest)
        end = end == previousLatest ? latest : max(end, earliest)
    }

    private func label(_ kind: LogExport.Kind) -> LocalizedStringKey {
        switch kind {
        case .diagnostics: return "Diagnostic Events"
        case .all: return "Trio Logs"
        case .pump: return "Pump Logs"
        case .cgm: return "Glucose Logs"
        }
    }

    private func share() {
        guard let logExport, !selected.isEmpty, !isPreparing, days != 0 || start < end else { return }
        let now = Date()
        let window = days == 0 ? DateInterval(start: start, end: end)
            : DateInterval(start: now.addingTimeInterval(-Double(days) * 24 * 60 * 60), end: now)
        let selection = kinds.filter { selected.contains($0) }
        isPreparing = true
        exportTask = Task { @MainActor in
            do {
                let url = try await logExport.makeFile(selection, window: window)
                guard !Task.isCancelled else {
                    LogExport.discard(url)
                    isPreparing = false
                    return
                }
                file = url
                sharedFile = ExportFile(url: url)
            } catch {
                isPreparing = false
                if !(error is CancellationError) {
                    warning(.ui, "Preparing combined logs failed", error: error)
                    showError = true
                }
            }
        }
    }

    private func discardFile() {
        isPreparing = false
        guard let file else { return }
        self.file = nil
        Task.detached(priority: .utility) { LogExport.discard(file) }
    }

    private struct ExportFile: Identifiable {
        let url: URL
        var id: URL { url }
    }
}
