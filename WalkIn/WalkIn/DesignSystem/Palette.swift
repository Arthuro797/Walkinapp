import SwiftUI

/// WalkIn design tokens — colors.
///
/// Values are taken verbatim from the design handoff (README §3). Do not
/// invent new colors: everything the UI needs is here.
enum Palette {
    // Backgrounds & surfaces
    static let navy = Color(hex: 0x0B1F3F)          // app background
    static let navySteel = Color(hex: 0x122B54)     // cards, list rows, fields
    static let innerSurface = Color(hex: 0x0B1F3F)  // inset inside a card
    static let avatarNeutral = Color(hex: 0x1D3A6B) // other members' avatar bg

    // Brand / accents
    static let electricBlue = Color(hex: 0x3D7FFF)  // CTA, active, "me"
    static let lightBlue = Color(hex: 0x6FA0FF)     // progress gradient end
    static let flameOrange = Color(hex: 0xFF6B2C)   // streak, calories
    static let warmOrange = Color(hex: 0xFF3D00)    // flame gradient base
    static let gold = Color(hex: 0xFFC93C)          // rank 1, division, unlocked badge

    // Status
    static let green = Color(hex: 0x34D399)         // positive delta, promotion, sync ok
    static let red = Color(hex: 0xF87171)           // negative delta, relegation

    // Text
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: 0x8FA3C4) // labels, metadata
    static let textSecondaryLight = Color(hex: 0x94A9CA) // onboarding subtitles
    static let textTertiary = Color(hex: 0x6E82A3)  // legal, inactive tabs
    static let textOnNavyLight = Color(hex: 0xC3D0E4) // body inside insets

    // Ranking medals
    static let silver = Color(hex: 0xC0C9D8)
    static let bronze = Color(hex: 0xCD7F45)
    static let platinum = Color(hex: 0x9BE8FF)

    // Bars
    static let barInactive = Color(hex: 0x22406F)

    // Strokes
    static let cardBorder = Color.white.opacity(0.07)

    // Gradients
    static let userAvatar = LinearGradient(
        colors: [electricBlue, avatarNeutral],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    static let goldDivision = LinearGradient(
        colors: [gold, flameOrange],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    static let platinumDivision = LinearGradient(
        colors: [platinum, electricBlue],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    static let progressFill = LinearGradient(
        colors: [electricBlue, lightBlue],
        startPoint: .leading, endPoint: .trailing)
}

extension Color {
    /// Create a color from a 0xRRGGBB integer literal.
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
