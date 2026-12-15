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
                                     "Sustained rise and meals", "Continued rise after meals", "Possible missed meal", "Silent detection", "UAM"], path: ["Extensions"]),
        SettingItem(title: "Alert History", view: .alertJournal, path: ["Extensions"]),
        SettingItem(title: "Dosing extensions", view: .hiroDosingExtensions,
                    searchContents: ["Basal-only Closed Loop", "Basal Pulse Closed Loop", "128 hours"], path: ["Extensions"]),
        SettingItem(title: "CGM extensions", view: .cgm,
                    searchContents: ["Ottai", "AiDEX X", "Sibionics", "Accepted readings"], path: ["Extensions"]),
        SettingItem(title: "Lifetime extensions", view: .deviceLifetimeExtensions, path: ["Extensions"]),
        SettingItem(title: "App Icons", view: .iconConfig, path: ["Extensions"])
    ]

    static let searchItems = navigationItems + [
        SettingItem(title: "Loop timeout reminders", view: .hiroLowGlucoseAlarms, path: ["Extensions", "Alarm settings"]),
        SettingItem(title: "Export Diagnostics", view: .hiroExtensions, path: ["Extensions"])
    ]
}
