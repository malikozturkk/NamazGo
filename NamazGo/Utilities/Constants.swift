import SwiftUI

struct AppColors {
    static let primary = Color(hex: "#4CAF50")
    static let secondary = Color(hex: "#2196F3")
    static let accent = Color(hex: "#FF9800")
    static let purple = Color(hex: "#9C27B0")
    static let pink = Color(hex: "#E91E63")
    static let teal = Color(hex: "#00BCD4")
    static let amber = Color(hex: "#FFC107")
    static let indigo = Color(hex: "#3F51B5")
    
    static let background = Color(hex: "#F5F5F5")
    static let cardBackground = Color.white
    static let gradientStart = Color(hex: "#667EEA")
    static let gradientEnd = Color(hex: "#764BA2")
    
    static let textPrimary = Color(hex: "#212121")
    static let textSecondary = Color(hex: "#757575")
    
    static func prayerGradient(for type: PrayerType) -> LinearGradient {
        let colors: [Color]
        switch type {
        case .sabah:
            colors = [Color(hex: "#FF6B6B"), Color(hex: "#FFA07A")]
        case .ogle:
            colors = [Color(hex: "#4ECDC4"), Color(hex: "#44A08D")]
        case .ikindi:
            colors = [Color(hex: "#F093FB"), Color(hex: "#F5576C")]
        case .aksam:
            colors = [Color(hex: "#4FACFE"), Color(hex: "#00F2FE")]
        case .yatsi:
            colors = [Color(hex: "#667EEA"), Color(hex: "#764BA2")]
        case .cuma:
            colors = [Color(hex: "#F093FB"), Color(hex: "#F5576C")]
        case .bayram:
            colors = [Color(hex: "#FFD89B"), Color(hex: "#19547B")]
        case .teravih:
            colors = [Color(hex: "#A8EDEA"), Color(hex: "#FED6E3")]
        case .kadir:
            colors = [Color(hex: "#FFD700"), Color(hex: "#FFA500")]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct AppFonts {
    static let title = Font.system(size: 28, weight: .bold, design: .rounded)
    static let headline = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let body = Font.system(size: 16, weight: .regular, design: .rounded)
    static let caption = Font.system(size: 14, weight: .medium, design: .rounded)
}

struct GameConstants {
    static let streakFreezeCost = 100
}
