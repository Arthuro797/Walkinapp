import SwiftUI

/// Full-screen navy background used on every view.
struct ScreenBackground: View {
    var body: some View {
        Palette.navy.ignoresSafeArea()
    }
}

extension View {
    /// Standard navy background + horizontal screen margin.
    func screenChrome(margin: CGFloat = Layout.screenMargin) -> some View {
        self
            .padding(.horizontal, margin)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(ScreenBackground())
    }
}

/// Circular back button used in detail headers (README §5.7).
struct CircleBackButton: View {
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.textPrimary)
                .frame(width: 36, height: 36)
                .background(Circle().fill(Palette.navySteel))
                .overlay(Circle().strokeBorder(Palette.cardBorder, lineWidth: 1))
        }
        .accessibilityLabel("Retour")
    }
}

/// The always-visible streak pill in the home header (README §5.6).
struct StreakPill: View {
    let streak: Int
    var body: some View {
        HStack(spacing: 6) {
            StreakFlame(streak: max(1, streak), scale: 0.55)
                .frame(width: 14, height: 18)
            Text("\(streak)")
                .font(AppFont.score(14.5, weight: .bold))
                .foregroundStyle(Palette.gold)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(Palette.flameOrange.opacity(0.13))
        )
        .overlay(
            Capsule().strokeBorder(Palette.flameOrange.opacity(0.3), lineWidth: 1)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Streak \(streak) jours")
    }
}

/// Division pill with the correct gradient (gold / platinum / flat).
struct DivisionBadge: View {
    let division: Division
    var size: CGFloat = 34

    var body: some View {
        RoundedRectangle(cornerRadius: 11, style: .continuous)
            .fill(fill)
            .frame(width: size, height: size)
            .overlay(Text(division.emoji).font(.system(size: size * 0.5)))
    }

    private var fill: AnyShapeStyle {
        switch division {
        case .or: return AnyShapeStyle(Palette.goldDivision)
        case .platine, .diamant: return AnyShapeStyle(Palette.platinumDivision)
        default: return AnyShapeStyle(Palette.avatarNeutral)
        }
    }
}

/// Section header row: uppercase micro-label with an optional trailing view.
struct SectionHeaderRow<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack {
            Text(title).sectionTitle()
            Spacer()
            trailing()
        }
    }
}

extension SectionHeaderRow where Trailing == EmptyView {
    init(_ title: String) {
        self.init(title: title) { EmptyView() }
    }
}

/// A dashed-border callout (README §5.8 "Deux ligues, c'est déjà bien").
struct DashedCallout<Content: View>: View {
    var tint: Color = Palette.electricBlue
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(Layout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous)
                    .fill(tint.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous)
                    .strokeBorder(tint.opacity(0.4),
                                  style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
            )
    }
}
