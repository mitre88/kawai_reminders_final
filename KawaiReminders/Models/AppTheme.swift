//
//  AppTheme.swift
//  KawaiReminders
//
//  Centralized app theming used by the main tabs and settings.
//

import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case kawaii
    case ocean
    case forest
    case sunset

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .kawaii: return "Kawaii Pink"
        case .ocean: return "Ocean Dream"
        case .forest: return "Forest Bloom"
        case .sunset: return "Sunset Glow"
        }
    }

    var iconName: String {
        switch self {
        case .kawaii: return "heart.fill"
        case .ocean: return "drop.fill"
        case .forest: return "leaf.fill"
        case .sunset: return "sun.horizon.fill"
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .kawaii:
            return [
                Color(red: 1.0, green: 0.82, blue: 0.9),
                Color(red: 0.92, green: 0.72, blue: 1.0),
                Color(red: 0.88, green: 0.78, blue: 1.0)
            ]
        case .ocean:
            return [
                Color(red: 0.78, green: 0.93, blue: 1.0),
                Color(red: 0.64, green: 0.83, blue: 1.0),
                Color(red: 0.69, green: 0.78, blue: 1.0)
            ]
        case .forest:
            return [
                Color(red: 0.86, green: 0.98, blue: 0.86),
                Color(red: 0.72, green: 0.93, blue: 0.76),
                Color(red: 0.84, green: 0.94, blue: 0.73)
            ]
        case .sunset:
            return [
                Color(red: 1.0, green: 0.86, blue: 0.67),
                Color(red: 1.0, green: 0.7, blue: 0.62),
                Color(red: 1.0, green: 0.62, blue: 0.72)
            ]
        }
    }

    var accentColor: Color {
        switch self {
        case .kawaii: return Color(red: 0.89, green: 0.0, blue: 0.49)
        case .ocean: return Color(red: 0.15, green: 0.54, blue: 0.86)
        case .forest: return Color(red: 0.2, green: 0.62, blue: 0.34)
        case .sunset: return Color(red: 0.94, green: 0.38, blue: 0.33)
        }
    }

    var supportingAccentColor: Color {
        switch self {
        case .kawaii: return Color(red: 0.7, green: 0.3, blue: 0.9)
        case .ocean: return Color(red: 0.31, green: 0.68, blue: 0.92)
        case .forest: return Color(red: 0.42, green: 0.73, blue: 0.42)
        case .sunset: return Color(red: 1.0, green: 0.56, blue: 0.35)
        }
    }
}
