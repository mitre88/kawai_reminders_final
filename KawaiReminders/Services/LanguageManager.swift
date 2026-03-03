//
//  LanguageManager.swift
//  KawaiReminders
//
//  In-app language switching with runtime bundle loading
//

import Foundation
import SwiftUI

@MainActor @Observable
final class LanguageManager {
    static let shared = LanguageManager()

    var currentLanguage: String {
        didSet {
            UserDefaults.standard.set(currentLanguage, forKey: "app_language")
            loadBundle()
        }
    }

    private var bundle: Bundle = .main

    private init() {
        let systemLang = Locale.current.language.languageCode?.identifier ?? "en"
        let supportedLangs = ["es", "en", "fr"]
        let defaultLang = supportedLangs.contains(systemLang) ? systemLang : "en"
        currentLanguage = UserDefaults.standard.string(forKey: "app_language") ?? defaultLang
        loadBundle()
    }

    private func loadBundle() {
        guard let path = Bundle.main.path(forResource: currentLanguage, ofType: "lproj"),
              let langBundle = Bundle(path: path) else {
            bundle = .main
            return
        }
        bundle = langBundle
    }

    func localized(_ key: String) -> String {
        bundle.localizedString(forKey: key, value: nil, table: nil)
    }

    var displayName: String {
        switch currentLanguage {
        case "en": return "English"
        case "fr": return "Français"
        default: return "Español"
        }
    }

    static let availableLanguages: [(code: String, name: String, flag: String)] = [
        ("es", "Español", "🇲🇽"),
        ("en", "English", "🇺🇸"),
        ("fr", "Français", "🇫🇷"),
    ]
}
