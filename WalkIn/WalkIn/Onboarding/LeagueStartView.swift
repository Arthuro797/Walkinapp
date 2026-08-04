import SwiftUI

/// Last onboarding step — join or create a first league (README §5.5).
struct LeagueStartView: View {
    var onFinish: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Dernière étape :\nune ligue")
                .font(AppFont.score(28, weight: .bold))
                .tracking(-0.7)
                .foregroundStyle(Palette.textPrimary)
                .lineSpacing(2)
                .padding(.top, 8)
            Text("C'est là que la marche devient un jeu. Tu peux en rejoindre plusieurs.")
                .font(AppFont.text(15, weight: .regular))
                .foregroundStyle(Palette.textSecondaryLight)
                .padding(.top, 12)

            VStack(spacing: 12) {
                bigCard(emoji: "🔍", title: "Rejoindre une ligue",
                        detail: "Avec un code d'invitation, ou parmi les ligues publiques.",
                        accent: true, action: onFinish)
                bigCard(emoji: "➕", title: "Créer ma ligue",
                        detail: "Tu invites qui tu veux avec un lien.",
                        accent: false, action: onFinish)
            }
            .padding(.top, 26)

            Spacer()

            Button("Explorer l'app d'abord", action: onFinish)
                .buttonStyle(SecondaryButtonStyle())
                .padding(.bottom, 30)
        }
        .padding(.horizontal, Layout.onboardingMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private func bigCard(emoji: String, title: String, detail: String,
                         accent: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                IconPill(size: 38, radius: 12,
                         fill: AnyShapeStyle(accent ? Palette.electricBlue.opacity(0.16) : Palette.innerSurface)) {
                    Text(emoji).font(.system(size: 19))
                }
                Text(title)
                    .font(AppFont.text(17, weight: .heavy))
                    .foregroundStyle(Palette.textPrimary)
                Text(detail)
                    .font(AppFont.text(13.5, weight: .regular))
                    .foregroundStyle(Palette.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.navySteel)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(accent ? Palette.electricBlue.opacity(0.55) : Palette.cardBorder,
                                  lineWidth: accent ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}
