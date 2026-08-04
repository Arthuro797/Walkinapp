import SwiftUI
import UIKit

// MARK: - Sync error banner (compact, shown on Home)

/// Gold warning banner surfaced on the dashboard when sync is stale (screen 1k).
/// The app is never blocked — the ranking stays visible with the last data.
struct SyncErrorBanner: View {
    let lastSync: String
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Palette.gold)
                Text("Pas de nouveaux pas depuis 6 h")
                    .font(AppFont.text(14, weight: .bold)).foregroundStyle(Palette.textPrimary)
            }
            Text("WalkIn n'a plus accès à Santé. Réactive « Pas » et « Entraînements » dans Réglages → Santé → Accès aux données.")
                .font(AppFont.text(12.5, weight: .regular)).foregroundStyle(Palette.textOnNavyLight).lineSpacing(2)
            HStack(spacing: 10) {
                Button("Ouvrir Réglages") { openHealthSettings() }
                    .font(AppFont.text(13, weight: .bold)).foregroundStyle(Palette.navy)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Palette.gold))
                Button("Réessayer") {}
                    .font(AppFont.text(13, weight: .bold)).foregroundStyle(Palette.textPrimary)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.cardBorder, lineWidth: 1))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.gold.opacity(0.09)))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Palette.gold.opacity(0.32), lineWidth: 1))
    }

    private func openHealthSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Empty league (1i)

struct EmptyLeagueState: View {
    var onJoin: () -> Void = {}
    var onCreate: () -> Void = {}

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            MiniGhostPodium().opacity(0.5)
            VStack(spacing: 12) {
                Text("Ton podium est vide")
                    .font(AppFont.score(24, weight: .bold)).foregroundStyle(Palette.textPrimary)
                Text("Tes 6 240 pas et tes 248 kcal d'aujourd'hui ne comptent nulle part. Une ligue et ça change.")
                    .font(AppFont.text(14.5, weight: .regular)).foregroundStyle(Palette.textSecondaryLight)
                    .multilineTextAlignment(.center).lineSpacing(3)
            }
            .padding(.horizontal, 8)
            Spacer()
            Button("Rejoindre une ligue", action: onJoin).buttonStyle(PrimaryButtonStyle())
            Button("Créer la mienne", action: onCreate).buttonStyle(SecondaryButtonStyle())
        }
        .padding(.horizontal, Layout.screenMargin)
        .padding(.bottom, 30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ScreenBackground())
    }

    private struct MiniGhostPodium: View {
        var body: some View {
            HStack(alignment: .bottom, spacing: 10) {
                bar(56); bar(88); bar(44)
            }
        }
        private func bar(_ h: CGFloat) -> some View {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Palette.navySteel)
                .frame(width: 64, height: h)
        }
    }
}

// MARK: - Lost streak (1j) — never guilt-tripping

struct LostStreakState: View {
    var onRestart: () -> Void = {}

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            StreakFlame(streak: 0)
            VStack(spacing: 12) {
                Text("Streak remis à zéro")
                    .font(AppFont.score(24, weight: .bold)).foregroundStyle(Palette.textPrimary)
                Text("14 jours d'affilée, c'était ton deuxième meilleur. Tes points de la semaine sont intacts.")
                    .font(AppFont.text(14.5, weight: .regular)).foregroundStyle(Palette.textSecondaryLight)
                    .multilineTextAlignment(.center).lineSpacing(3)
            }
            .padding(.horizontal, 8)

            HStack(spacing: 12) {
                Text("1").font(AppFont.score(30, weight: .bold)).foregroundStyle(Palette.flameOrange)
                Text("2 400 pas aujourd'hui et la flamme repart. Tu es à 62 % de ton objectif.")
                    .font(AppFont.text(13, weight: .regular)).foregroundStyle(Palette.textOnNavyLight)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.navySteel))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))

            Spacer()
            Button("Relancer aujourd'hui", action: onRestart).buttonStyle(PrimaryButtonStyle())
        }
        .padding(.horizontal, Layout.screenMargin)
        .padding(.bottom, 30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ScreenBackground())
    }
}

// MARK: - Week end / division change (1l)

struct WeekEndState: View {
    var onReview: () -> Void = {}
    var onContinue: () -> Void = {}

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("SEMAINE \(Fmt.weekNumber()) · TERMINÉE")
                .font(AppFont.text(11, weight: .bold)).tracking(1.4).foregroundStyle(Palette.textSecondary)

            HStack(spacing: 14) {
                DivisionBadge(division: .or, size: 54).opacity(0.45)
                Image(systemName: "arrow.right").foregroundStyle(Palette.electricBlue)
                DivisionBadge(division: .platine, size: 54)
            }

            VStack(spacing: 10) {
                Text("3e — tu montes")
                    .font(AppFont.score(30, weight: .bold)).foregroundStyle(Palette.textPrimary)
                Text("52 040 points, ta meilleure semaine depuis juin. Nouvelle ligue lundi 6 h.")
                    .font(AppFont.text(14.5, weight: .regular)).foregroundStyle(Palette.textSecondaryLight)
                    .multilineTextAlignment(.center).lineSpacing(3)
            }
            .padding(.horizontal, 8)

            VStack(spacing: 8) {
                movementRow(rank: 1, pseudo: "LouisElMejor", move: "▲ Platine")
                movementRow(rank: 2, pseudo: "Emilio", move: "▲ Platine")
                movementRow(rank: 3, pseudo: "Arthuro", move: "▲ Platine", isMe: true)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.navySteel))

            Spacer()
            Button("Revoir ma semaine", action: onReview).buttonStyle(PrimaryButtonStyle())
            Button("Continuer", action: onContinue).buttonStyle(SecondaryButtonStyle())
        }
        .padding(.horizontal, Layout.screenMargin)
        .padding(.bottom, 30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ScreenBackground())
    }

    private func movementRow(rank: Int, pseudo: String, move: String, isMe: Bool = false) -> some View {
        HStack(spacing: 10) {
            Text("\(rank)").font(AppFont.score(14, weight: .bold)).foregroundStyle(Palette.gold).frame(width: 18)
            Text(isMe ? "Toi" : pseudo)
                .font(AppFont.text(13.5, weight: isMe ? .heavy : .semibold)).foregroundStyle(Palette.textPrimary)
            Spacer()
            Text(move).font(AppFont.text(12, weight: .bold)).foregroundStyle(Palette.green)
        }
    }
}

// MARK: - Import celebration (1h — non-blocking card)

/// Non-blocking celebration card recommended for repeated daily imports (1h).
struct ImportCelebrationCard: View {
    let addedSteps: Int
    let kcal: Int
    var onRanking: () -> Void = {}
    var onDetail: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("MARCHE ENREGISTRÉE")
                .font(AppFont.text(11, weight: .bold)).tracking(1.4).foregroundStyle(Palette.textSecondary)
            Text("+\(Fmt.int(addedSteps))")
                .font(AppFont.score(46, weight: .bold)).foregroundStyle(Palette.textPrimary)
            Text("pas · \(Fmt.int(addedSteps)) points · \(kcal) kcal")
                .font(AppFont.text(13, weight: .medium)).foregroundStyle(Palette.textSecondary)
            HStack(spacing: 12) {
                Button("Classement", action: onRanking).buttonStyle(PrimaryButtonStyle())
                Button("Détail", action: onDetail)
                    .font(AppFont.text(15, weight: .bold)).foregroundStyle(Palette.textPrimary)
                    .frame(maxWidth: .infinity).frame(height: Layout.primaryButtonHeight)
                    .background(RoundedRectangle(cornerRadius: Layout.buttonRadius).strokeBorder(Palette.cardBorder, lineWidth: 1))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Palette.navySteel))
        .shadow(color: .black.opacity(0.45), radius: 20, x: 0, y: -14)
    }
}
