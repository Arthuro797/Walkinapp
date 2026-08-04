import SwiftUI

/// Spacing, radii and shared surface styles (README §3).
enum Layout {
    // Margins
    static let screenMargin: CGFloat = 20
    static let onboardingMargin: CGFloat = 26

    // Gaps
    static let cardGutter: CGFloat = 12
    static let sectionGap: CGFloat = 18

    // Padding
    static let cardPadding: CGFloat = 17

    // Radii
    static let buttonRadius: CGFloat = 16
    static let cardRadius: CGFloat = 20
    static let heroRadius: CGFloat = 24
    static let insetRadius: CGFloat = 14
    static let iconPillRadius: CGFloat = 12

    // Sizes
    static let primaryButtonHeight: CGFloat = 53
    static let secondaryButtonHeight: CGFloat = 46
    static let progressBarHeight: CGFloat = 8
}

// MARK: - Card surface

struct CardBackground: ViewModifier {
    var radius: CGFloat = Layout.cardRadius
    var fill: Color = Palette.navySteel
    var padding: CGFloat? = Layout.cardPadding

    func body(content: Content) -> some View {
        content
            .padding(padding.map { EdgeInsets(top: $0, leading: $0, bottom: $0, trailing: $0) } ?? EdgeInsets())
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Palette.cardBorder, lineWidth: 1)
            )
    }
}

extension View {
    func card(radius: CGFloat = Layout.cardRadius,
              fill: Color = Palette.navySteel,
              padding: CGFloat? = Layout.cardPadding) -> some View {
        modifier(CardBackground(radius: radius, fill: fill, padding: padding))
    }
}

// MARK: - Primary / secondary buttons

struct PrimaryButtonStyle: ButtonStyle {
    var fill: AnyShapeStyle = AnyShapeStyle(Palette.electricBlue)
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.text(16, weight: .bold))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: Layout.primaryButtonHeight)
            .background(
                RoundedRectangle(cornerRadius: Layout.buttonRadius, style: .continuous)
                    .fill(fill)
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.text(15, weight: .semibold))
            .foregroundStyle(Palette.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: Layout.secondaryButtonHeight)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

// MARK: - Icon pill

/// A rounded square that holds an emoji or SF Symbol, used throughout the UI.
struct IconPill<Content: View>: View {
    var size: CGFloat = 34
    var radius: CGFloat = 11
    var fill: AnyShapeStyle = AnyShapeStyle(Palette.innerSurface)
    @ViewBuilder var content: () -> Content

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(fill)
            .frame(width: size, height: size)
            .overlay(content())
    }
}
