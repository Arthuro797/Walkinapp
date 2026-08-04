import SwiftUI

/// Daily goal picker (README §5.4). The goal is personal — it never affects
/// the ranking. Default selection is 8 000 ("Le plus choisi").
struct GoalView: View {
    @Environment(AppState.self) private var app
    var onContinue: () -> Void
    @State private var selected = WalkInRules.defaultGoal

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Ton objectif\nquotidien")
                    .font(AppFont.score(28, weight: .bold))
                    .tracking(-0.7)
                    .foregroundStyle(Palette.textPrimary)
                    .lineSpacing(2)
                    .padding(.top, 8)
                Text("Il sert à toi seul. Le classement compte les points, pas l'objectif.")
                    .font(AppFont.text(15, weight: .regular))
                    .foregroundStyle(Palette.textSecondaryLight)
                    .padding(.top, 12)

                // No-location reassurance callout.
                HStack(alignment: .top, spacing: 12) {
                    Text("🔒").font(.system(size: 18))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Aucune localisation")
                            .font(AppFont.text(14, weight: .heavy))
                            .foregroundStyle(Palette.textPrimary)
                        Text("WalkIn lit tes pas, jamais tes trajets ni ta position.")
                            .font(AppFont.text(13, weight: .regular))
                            .foregroundStyle(Palette.textSecondary)
                    }
                }
                .card(radius: 16, padding: 15)
                .padding(.top, 20)

                VStack(spacing: 12) {
                    ForEach(DailyGoalOption.all) { option in
                        goalRow(option)
                    }
                }
                .padding(.top, 20)

                Text("Modifiable à tout moment dans ton profil.")
                    .font(AppFont.text(12.5, weight: .medium))
                    .foregroundStyle(Palette.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 18)

                Button("Continuer") {
                    app.dailyGoal = selected
                    onContinue()
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 18)
                .padding(.bottom, 30)
            }
        }
        .padding(.horizontal, Layout.onboardingMargin)
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private func goalRow(_ option: DailyGoalOption) -> some View {
        let isSelected = option.steps == selected
        Button {
            selected = option.steps
        } label: {
            HStack(spacing: 16) {
                Text(Fmt.int(option.steps))
                    .font(AppFont.score(22, weight: .bold))
                    .foregroundStyle(isSelected ? Palette.electricBlue : Palette.textPrimary)
                    .frame(minWidth: 66, alignment: .leading)
                VStack(alignment: .leading, spacing: 3) {
                    Text(option.title)
                        .font(AppFont.text(15, weight: .heavy))
                        .foregroundStyle(Palette.textPrimary)
                    Text(option.subtitle)
                        .font(AppFont.text(13, weight: .regular))
                        .foregroundStyle(Palette.textSecondary)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isSelected ? Palette.electricBlue.opacity(0.13) : Palette.navySteel)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(isSelected ? Palette.electricBlue : Color.white.opacity(0.09),
                                  lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
