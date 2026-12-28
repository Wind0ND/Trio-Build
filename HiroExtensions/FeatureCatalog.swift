import Foundation

/// The extension menu and Settings search share one list of routes.
enum HiroExtensionCatalog {
    static let navigationItems = [
        SettingItem(title: "Privacy Protection", view: .privacySettings,
                    searchContents: ["Color palette", "Waveform style", "PIN", "Viewing lock", "Reference lines"], path: ["Extensions"]),
        SettingItem(title: "Background protection", view: .backgroundProtection,
                    searchContents: ["Automatic protection", "Periodic audio (experimental)", "Continuous audio fallback"], path: ["Extensions"]),
        SettingItem(title: "Alarm settings", view: .hiroLowGlucoseAlarms,
                    searchContents: ["Stop", "15 minutes", "Urgent Low Glucose", "Glucose Rising Fast", "Glucose Falling Fast", "Rise threshold", "Fall threshold",
                                     "Pause high repeats while glucose is falling", "高血糖下降期间暂停重复报警",
                                     "Delay high glucose repeats after a bolus", "Bolus after alert", "Observe after bolus"], path: ["Extensions"]),
        SettingItem(title: "Emergency Quiet Mode", view: .hiroQuietMode,
                    searchContents: ["Exam", "Meeting", "Silence all alerts", "Mute critical alerts", "考试", "会议", "应急静音", "全部静音"], path: ["Extensions"]),
        SettingItem(title: "Alert History", view: .alertJournal, path: ["Extensions"]),
        SettingItem(title: "Dosing extensions", view: .hiroDosingExtensions,
                    searchContents: ["Basal-only Closed Loop", "Basal Pulse Closed Loop", "128 hours"], path: ["Extensions"]),
        SettingItem(title: "CGM extensions", view: .cgm,
                    searchContents: ["Ottai", "AiDEX X", "Sibionics", "Accepted readings"], path: ["Extensions"]),
        SettingItem(title: "Lifetime extensions", view: .deviceLifetimeExtensions, path: ["Extensions"]),
        SettingItem(title: "Emergency State Recovery", view: .emergencyRecovery,
                    searchContents: ["Clear abnormal state", "Bolus stuck", "Delivery uncertain", "Rebuild Live Activity", "紧急清除异常状态", "应急恢复"], path: ["Extensions"]),
        SettingItem(title: "App Icons", view: .iconConfig, path: ["Extensions"])
    ]

    static let searchItems = navigationItems + [
        SettingItem(title: "Loop timeout reminders", view: .hiroLowGlucoseAlarms, path: ["Extensions", "Alarm settings"]),
        SettingItem(title: "Export Diagnostics", view: .hiroExtensions, path: ["Extensions"])
    ]
}
