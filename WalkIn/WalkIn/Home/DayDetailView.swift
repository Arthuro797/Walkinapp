import SwiftUI

/// Day detail (README §5.7), opened from a "Ma semaine" bar. All data comes
/// from HealthKit — the user never entered anything by hand.
struct DayDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var app
    let day: DayEntry
    let sessions: [WalkSession]

    private var goalRatio: Double {
        guard app.dailyGoal > 0 else { return 0 }
        return Double(day.steps) / Double(app.dailyGoal)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 14) {
                    CircleBackButton { dismiss() }
                    Text(Fmt.longDay(day.date))
                        .font(AppFont.score(21, weight: .bold))
                        .foregroundStyle(Palette.textPrimary)
                    Spacer()
                }

                heroCard

                sessionsCard

                HStack(spacing: 8) {
                    Circle().fill(Palette.green).frame(width: 7, height: 7)
                    Text("Tout vient d'Apple Santé — rien à enregistrer à la main.")
                        .font(AppFont.text(12, weight: .medium))
                        .foregroundStyle(Palette.textSecondary)
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.bottom, 40)
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Pas du jour = points")
                        .font(AppFont.text(12.5, weight: .semibold))
                        .foregroundStyle(Palette.textSecondary)
                    Text(Fmt.int(day.steps))
                        .font(AppFont.score(44, weight: .bold))
                        .foregroundStyle(Palette.textPrimary)
                }
                Spacer()
                Text("\(Int((goalRatio * 100).rounded())) % de ton objectif")
                    .font(AppFont.text(11.5, weight: .semibold))
                    .foregroundStyle(Palette.electricBlue)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Capsule().fill(Palette.electricBlue.opacity(0.14)))
            }

            ProgressBar(progress: goalRatio)

            HStack(spacing: 12) {
                metric(Fmt.distance(day.distanceMeters), "distance", Palette.textPrimary)
                metric(Fmt.duration(day.movingSeconds), "en mouvement", Palette.textPrimary)
                metric(Fmt.int(day.kcal), "kcal", Palette.flameOrange)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(radius: Layout.heroRadius, padding: 20)
    }

    private func metric(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value).font(AppFont.score(17, weight: .bold)).foregroundStyle(color)
            Text(label).font(AppFont.text(11.5, weight: .medium)).foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.innerSurface))
    }

    private var sessionsCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                HStack(spacing: 12) {
                    IconPill(size: 34) { Text(session.emoji).font(.system(size: 16)) }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(session.title)
                            .font(AppFont.text(14.5, weight: .bold))
                            .foregroundStyle(Palette.textPrimary)
                        Text(sessionMeta(session))
                            .font(AppFont.text(11.5, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    Spacer()
                    Text(Fmt.int(session.steps))
                        .font(AppFont.score(14.5, weight: .bold))
                        .foregroundStyle(Palette.textPrimary)
                }
                .padding(.vertical, 13)
                if index < sessions.count - 1 {
                    Divider().overlay(Palette.cardBorder)
                }
            }
        }
        .padding(.horizontal, 16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.navySteel))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))
    }

    private func sessionMeta(_ session: WalkSession) -> String {
        if session.isRemainder { return "Pas isolés" }
        return "\(Fmt.clock(session.start)) · \(session.durationMinutes) min"
    }
}
