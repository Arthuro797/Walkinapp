import SwiftUI

/// 4-column badge grid (README §5.11). Unlocked badges glow gold; locked ones
/// are dimmed. Badges reward regularity/effort, never places or routes.
struct BadgeGrid: View {
    let badges: [Badge]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(badges) { badge in
                VStack(spacing: 6) {
                    Text(badge.emoji)
                        .font(.system(size: 24))
                    Text(badge.title)
                        .font(AppFont.text(10, weight: .semibold))
                        .foregroundStyle(Palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(1, contentMode: .fit)
                .padding(6)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(badge.isUnlocked ? Palette.gold.opacity(0.12) : Palette.navySteel)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(badge.isUnlocked ? Palette.gold.opacity(0.35) : Palette.cardBorder,
                                      lineWidth: 1)
                )
                .opacity(badge.isUnlocked ? 1 : 0.32)
                .accessibilityLabel("\(badge.title), \(badge.isUnlocked ? "débloqué" : "verrouillé")")
            }
        }
    }
}
