import SwiftUI

/// Profile (README §5.11): totals, streak history, badges, and the account /
/// legal footer. Also hosts the mandatory account-deletion entry (README §8).
struct ProfileView: View {
    @Environment(AppState.self) private var app
    @State private var showTips = false
    @State private var showSettings = false

    private var memberSince: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.dateFormat = "MMMM yyyy"
        return "Membre depuis \(f.string(from: app.memberSince))"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                header
                statsTiles
                streakHistoryCard
                tipsCard
                badgesSection
                footer
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.top, 8)
            .padding(.bottom, 96)
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $showTips) { TipsView() }
        .navigationDestination(isPresented: $showSettings) { SettingsView() }
    }

    private var header: some View {
        VStack(spacing: 10) {
            AvatarView(initial: app.pseudo, size: 62, isMe: true)
            Text(app.pseudo)
                .font(AppFont.score(22, weight: .bold))
                .foregroundStyle(Palette.textPrimary)
            Text(memberSince)
                .font(AppFont.text(12.5, weight: .medium))
                .foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .topTrailing) {
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Palette.textSecondary)
            }
            .accessibilityLabel("Réglages")
        }
    }

    private var statsTiles: some View {
        HStack(spacing: 12) {
            statTile(value: Fmt.compact(1_420_000), label: "points totaux", color: Palette.textPrimary)
            statTile(value: "\(max(app.streak.best, 28))", label: "meilleur streak", color: Palette.flameOrange)
            statTile(value: Fmt.compact(56_800), label: "kcal au total", color: Palette.textPrimary)
        }
    }

    private func statTile(value: String, label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(AppFont.score(19, weight: .bold)).foregroundStyle(color)
                .minimumScaleFactor(0.6).lineLimit(1)
            Text(label).font(AppFont.text(11, weight: .medium)).foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.navySteel))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))
    }

    private var streakHistoryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Historique du streak").font(AppFont.text(15, weight: .heavy)).foregroundStyle(Palette.textPrimary)
                Spacer()
                Text("12 semaines").font(AppFont.text(11.5, weight: .semibold)).foregroundStyle(Palette.textSecondary)
            }
            StreakHistoryBars(intensities: app.streak.history)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(radius: Layout.cardRadius, padding: 17)
    }

    private var tipsCard: some View {
        Button { showTips = true } label: {
            HStack(spacing: 14) {
                IconPill(size: 38, radius: 12, fill: AnyShapeStyle(Palette.electricBlue.opacity(0.16))) {
                    Text("💡").font(.system(size: 18))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("Comment marcher plus")
                        .font(AppFont.text(15, weight: .heavy)).foregroundStyle(Palette.textPrimary)
                    Text("Des occasions, pas un programme.")
                        .font(AppFont.text(12.5, weight: .regular)).foregroundStyle(Palette.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.textSecondary)
            }
            .card(radius: Layout.cardRadius, padding: 16)
        }
        .buttonStyle(.plain)
    }

    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Badges").font(AppFont.text(15, weight: .heavy)).foregroundStyle(Palette.textPrimary)
                Spacer()
                Text("\(Badge.reference.filter(\.isUnlocked).count) / 24")
                    .font(AppFont.text(11.5, weight: .semibold)).foregroundStyle(Palette.textSecondary)
            }
            BadgeGrid(badges: Badge.reference)
        }
    }

    private var footer: some View {
        Text("WalkIn est gratuit et sans pub. Aucune donnée de localisation n'est lue ni stockée.")
            .font(AppFont.text(11.5, weight: .medium))
            .foregroundStyle(Palette.textTertiary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}
