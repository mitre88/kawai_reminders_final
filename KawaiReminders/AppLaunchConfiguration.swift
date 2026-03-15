//
//  AppLaunchConfiguration.swift
//  KawaiReminders
//
//  Launch arguments used for demo seeding, deterministic screenshots, and QA routes.
//

import Foundation

enum AppLaunchArgument {
    static let uiTestMode = "UITestMode"
    static let seedDemoData = "UITestSeedDemo"
    static let skipLaunchScreen = "UITestSkipLaunchScreen"
    static let tab = "UITestTab"
    static let settingsDestination = "UITestSettingsDestination"
}

enum AppScreenTab: String {
    case home
    case calendar
    case chat
    case settings

    var selection: Int {
        switch self {
        case .home: return 0
        case .calendar: return 1
        case .chat: return 2
        case .settings: return 3
        }
    }

    init?(routeValue: String) {
        switch routeValue.lowercased() {
        case "home":
            self = .home
        case "calendar":
            self = .calendar
        case "chat":
            self = .chat
        case "settings":
            self = .settings
        default:
            return nil
        }
    }
}

enum SettingsDestination: Hashable {
    case notifications
    case appleIntelligence
    case theme
    case language

    init?(routeValue: String) {
        switch routeValue.lowercased() {
        case "notifications":
            self = .notifications
        case "apple-intelligence", "apple_intelligence", "appleintelligence", "ai":
            self = .appleIntelligence
        case "theme":
            self = .theme
        case "language":
            self = .language
        default:
            return nil
        }
    }
}

struct AppLaunchConfiguration {
    static let current = AppLaunchConfiguration()

    let tab: AppScreenTab?
    let settingsDestination: SettingsDestination?

    init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        tab = Self.value(after: AppLaunchArgument.tab, in: arguments).flatMap(AppScreenTab.init(routeValue:))
        settingsDestination = Self.value(after: AppLaunchArgument.settingsDestination, in: arguments).flatMap(SettingsDestination.init(routeValue:))
    }

    private static func value(after flag: String, in arguments: [String]) -> String? {
        guard let flagIndex = arguments.firstIndex(of: flag) else {
            return nil
        }

        let valueIndex = arguments.index(after: flagIndex)
        guard arguments.indices.contains(valueIndex) else {
            return nil
        }

        return arguments[valueIndex]
    }
}
