import SwiftUI
import UIKit

/// WalkIn typography (README §3).
///
/// Two families are specified in the handoff and meant to be embedded as OFL
/// `.ttf` files under `Resources/Fonts`:
///   • **Space Grotesk** (500/600/700) — numbers, screen titles, anything "score".
///   • **Inter** (400/500/600/700/800) — everything else.
///
/// The fonts are not committed (they are third-party binaries). Until they are
/// dropped in and declared in Info.plist (`UIAppFonts`), every call falls back
/// to a close system equivalent so the app builds and looks right out of the
/// box: SF Pro Rounded for "score" numerals, SF Pro for text. See
/// `Resources/Fonts/README.md`.
enum AppFont {
    // Registered PostScript names once the .ttf files are added.
    private static let grotesk = "SpaceGrotesk"        // e.g. "SpaceGrotesk-Bold"
    private static let inter = "Inter"                  // e.g. "Inter-SemiBold"

    /// True once at least one weight of Space Grotesk is registered with the system.
    static let hasCustomFonts: Bool = {
        UIFont(name: "\(grotesk)-Bold", size: 12) != nil
    }()

    // MARK: Space Grotesk (scores, titles, numerals)

    /// Space Grotesk with graceful fallback to SF Pro Rounded.
    static func score(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        if hasCustomFonts {
            return .custom("\(grotesk)-\(groteskFace(weight))", fixedSize: size)
        }
        return .system(size: size, weight: weight, design: .rounded)
    }

    // MARK: Inter (body, labels)

    /// Inter with graceful fallback to the system (SF Pro) face.
    static func text(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        if hasCustomFonts, UIFont(name: "\(inter)-\(interFace(weight))", size: size) != nil {
            return .custom("\(inter)-\(interFace(weight))", fixedSize: size)
        }
        return .system(size: size, weight: weight, design: .default)
    }

    // MARK: Face name mapping

    private static func groteskFace(_ weight: Font.Weight) -> String {
        switch weight {
        case .medium: return "Medium"
        case .semibold: return "SemiBold"
        default: return "Bold"
        }
    }

    private static func interFace(_ weight: Font.Weight) -> String {
        switch weight {
        case .regular: return "Regular"
        case .medium: return "Medium"
        case .semibold: return "SemiBold"
        case .bold: return "Bold"
        case .heavy, .black: return "ExtraBold"
        default: return "Regular"
        }
    }
}

// MARK: - Semantic text styles

extension View {
    /// Apply a semantic style. `fixedSize` fonts opt out of Dynamic Type scaling
    /// for the tightly-designed score numerals; text styles keep scaling on.
    func screenTitle() -> some View {
        font(AppFont.score(24, weight: .bold))
            .tracking(-0.48)
            .foregroundStyle(Palette.textPrimary)
    }

    func sectionTitle() -> some View {
        font(AppFont.text(15.5, weight: .heavy))
            .foregroundStyle(Palette.textPrimary)
    }

    func microLabel() -> some View {
        font(AppFont.text(11, weight: .bold))
            .tracking(1.4)
            .textCase(.uppercase)
    }
}
